# Inline-assembly idioms: a closed registry

Inline assembly stays **out of scope**. Its meaning is the Yul semantics, and
this repository models the Solidity source language, with memory abstract
(`ARCHITECTURE.md`). One family of assembly blocks is an exception. A handful
of well-known library idioms do not use Yul for computation: they use it as
a type-system escape hatch to say something Solidity can say about storage
but not spell. The main example is OpenZeppelin Contracts 5.x's ERC-7201
namespaced-storage getter:

```solidity
bytes32 private constant STORAGE_LOCATION = 0x...;
function _getStorage() private pure returns (MyStorage storage $) {
    assembly { $.slot := STORAGE_LOCATION }
}
```

All it means is "the returned storage pointer refers to the `MyStorage` at slot
`STORAGE_LOCATION`". Storage layout is in scope, so that meaning fits
SolidCore's existing notions. This note describes how such idioms are
accepted. They are accepted one by one, from a closed list, and nothing else
is.

## The registry

`ASSEMBLY_IDIOMS` in `scripts/solc_ast_to_lean_source.py` maps an idiom name
to a structural matcher. A matcher sees one `InlineAssembly` node, its
enclosing `FunctionDefinition`, and the source's declarations by id. It returns
the idiom's payload (its meaning, no Yul) or `None`.

`apply_assembly_idioms` runs inside `run_solc_ast`, right after solc's AST is
loaded. It rewrites every matched node **in place** into a synthetic
`AssemblyIdiom` node (`idiom`, plus payload fields; no Yul children). The
renderer, the coverage audit (`scripts/audit_solc_ast_frontend.py`) and the
contest gate (`contest/`) therefore all see the same tree:

* A matched block is an ordinary supported node (`SUPPORTED_NODE_TYPES`, its
  scalar fields classified, `idiom` with a closed value domain).
* An unmatched block is left exactly as solc produced it. It hits
  `EXCLUDED_NODE_TYPES['InlineAssembly']` plus the Yul* rule and fails with
  the unchanged message. The contest's `X-ASM` detector still flags it as out
  of scope.

### Matching rules

Matching is on **structure**: node types, solc's analysed types
(`typeDescriptions.typeIdentifier`) and declaration ids
(`externalReferences[].declaration`). It never looks at source text, and it
never depends on identifier spelling where the idiom does not. The return
variable may be called `$`, `s` or anything else, and the constant may have
any name. A matcher must pin down the **whole** block and the parts of the
enclosing function the meaning depends on. Anything not explicitly allowed is
a non-match.

`storageSlotBind` (the ERC-7201 getter) matches only when all of these hold:

* The function is a `function` or a free function with no parameters, no
  modifiers, mutability `pure` or `view`, exactly one return parameter, and a
  body that consists of exactly this block.
* That return parameter is named and is a `storage` struct pointer
  (`t_struct$…_storage_ptr`).
* The block carries no flags, or only `"memory-safe"`. Its documentation is
  absent or exactly `@solidity memory-safe-assembly`.
* The Yul body is exactly one `YulAssignment` to one `YulIdentifier`. Its
  external reference resolves to the return parameter, with `isSlot`,
  `suffix == "slot"` and not `isOffset`.
* The assigned value is one of:
  * a number `YulLiteral` below 2^256, or
  * a `YulIdentifier` whose external reference (no suffix) resolves to a
    `constant` of type `bytes32` or `uint256` initialised by a plain decimal
    or hex number literal. Yul only accepts constants with a number-literal
    value, and solc inlines them by value. The importer does the same, so the
    payload carries the slot as a number. Narrower `bytesN` constants are
    excluded because they sit left-aligned on the Yul stack.
* The block has no other external references.

Near misses, all accepted by pinned solc and all rejected here with today's
message, are pinned in `tests/test_assembly_idioms.py`: reading `.offset`, an
`add(LOC, 1)` slot, a parameter or local slot, an extra Yul statement,
`sstore` in the block, a `bytes4` constant, a string literal, a statement
after the block, a target other than the return, and a two-value return.
Assigning `.offset` is already a solc error ("Only .slot can be assigned
to.").

## How an idiom flows through the pipeline

| Stage | `storageSlotBind r C` |
| --- | --- |
| Importer | `AssemblyIdiom{idiom: storageSlotBind, target: r, slot: C}` → `Stmt.asmIdiom (AsmIdiom.storageSlotBind "r" C)` |
| Surface AST (`Ast.lean`) | `inductive AsmIdiom` (one constructor per idiom); `Stmt.asmIdiom : AsmIdiom → Stmt` |
| Typing (`TypeCheck.checkAsmIdiom`) | `r` is a local `storage` pointer of struct type; `C < 2^256`. The idiom ASSIGNS `r`, so `Stmt.pointerReturnFlowFuel` / `Stmt.pointerLocalFlowFuel` mark `r` assigned (definite assignment of a storage-pointer return, solc 3464). |
| Lowering (`Interface/Statements.lean`, `AsmIdiom.lowerCore?`) | `Source.Stmt.storageAliasAssignSlot r C (Ty.toCoreStorageLayout? ty(r))`, the layout a state variable of the same type gets |
| Evaluation (`Interpreter.lean`) | re-point the existing pointer binding: `assignStorageRefValue? r (Value.storageSlotRef C layout)` |

Surface passes that rewrite statements treat `Stmt.asmIdiom` as a leaf. The
identifier-renaming pass (`Stmt.renameIdentsFuel`) also renames the target.
No raw memory model is introduced, and the general `Stmt.inlineAssembly`
stays rejected by the typechecker.

### Why no new storage-reference form was needed

`Value.storageSlotRef : Word → StorageLayout → Value` (early binding,
`STORAGE_REF_DESIGN.md`) is already "a struct (or any storage value) at an
arbitrary captured slot". `S storage p = s.inner;` produces exactly such a
value. Field offsets, packing, mapping and array slot derivation, delete,
compound assignment, rebinding, pointer arguments and returns, and library
receivers all resolve from the captured slot. The idiom therefore lowers to
one more way of creating that value, from a constant instead of a resolved
path. The rejected alternative was a hidden state variable placed at the
constant slot. It would need a layout exception for one variable and would
show up in every state-variable enumeration. It buys nothing, because the
direct form is the one the EVM implements.

The interpreter's new arm does not recurse into `Stmt.eval`, so
`FuelMonotonicity` and `AdoptionLaws` close unchanged.

## Evidence

* `tests/forge-harness/erc7201-namespaced-storage` with
  `SolidCore.Witness.Erc7201NamespacedStorage`. A made-up contract covers
  three namespaces (two in the derived contract, using a named constant and a
  literal, and one in the base) next to a slot-0 state variable. It exercises
  every use listed above. Forge pins the exact returndata per step and the
  **complete** final storage map (every slot written, via `vm.accesses`). The
  witness compares the same bytes and the same non-zero storage set, and pins
  the intrinsic's typing rule on hand-built units.
* `tests/forge-harness/openzeppelin-upgradeable-erc20-ownable` with
  `SolidCore.Witness.OpenZeppelinUpgradeableErc20Ownable`. It uses verbatim
  OpenZeppelin Contracts Upgradeable v5.1.0 Initializable,
  ContextUpgradeable, OwnableUpgradeable and ERC20Upgradeable, whose only
  assembly is this idiom, under the same byte and storage comparison.
* `tests/test_assembly_idioms.py` covers the accepted forms, the near misses
  with an unchanged message and unchanged contest exclusion, and a mixed unit
  with one matched and one unmatched block.

## Adding the next idiom: checklist

1. **Matcher**: a `match_<idiom>` function plus one `ASSEMBLY_IDIOMS` entry.
   Pin the whole Yul body and the parts of the enclosing function its meaning
   depends on. Add the idiom name to the `('AssemblyIdiom', 'idiom')` value
   domain, and classify any new payload field in `SOURCE_SCALAR_FIELDS`.
   Render it in `asm_idiom_stmt`.
2. **Intrinsic**: one `AsmIdiom` constructor carrying the meaning, not Yul.
3. **Typing**: one case of `checkAsmIdiom`. If the idiom assigns a pointer,
   add one case to each pointer-flow function.
4. **Lowering**: one case of `AsmIdiom.lowerCore?` onto an existing core
   statement or expression. Add a core constructor only when no existing one
   expresses the meaning, and then give it one `Stmt.eval` arm.
5. **Renaming**: if the payload names identifiers, rename them in
   `Stmt.renameIdentsFuel`.
6. **Evidence**: one paired Forge lane with a witness module registered in
   `SolidCore.lean` and the manifest. Add the near misses to
   `tests/test_assembly_idioms.py`.

## Deliberately not supported

* Any block not matched by a registry entry: general Yul, memory, `mload` and
  `mstore`, `returndatacopy`, `sstore` and `sload`, `tstore` and `tload`,
  control flow, and Yul functions.
* `.offset` (a solc error for assignment; reading it is a non-match) and
  slots computed in Yul (`add(LOC, 1)`) or taken from a parameter or local
  (`bytes32 slot = f(); assembly { $.slot := slot }`, the form of OpenZeppelin
  Initializable from v5.3 onward).
* Getters that do anything besides the single assignment, and getters for
  non-struct storage types (a mapping or array pointer). The meaning would be
  the same, but no corpus pins it yet.
* `StorageSlot`-style typed slot casts (`function getAddressSlot(bytes32 slot)
  returns (AddressSlot storage r) { assembly { r.slot := slot } }`). The slot
  is a parameter, so this needs a slot-valued intrinsic *expression*, not this
  statement.
