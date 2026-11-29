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

## Expanded idioms

Most idioms mean something Solidity itself can say: a word computation, an
external call with a particular returndata rule, a revert. For those the
meaning is written once, in Lean, as ordinary surface Solidity statements
(`AsmIdiom.expand?` in `SolidCore/Solidity/AsmIdiomExpand.lean`).
`SourceUnit.checkWithEvmVersion` first replaces every expandable
`Stmt.asmIdiom` by its expansion (`SourceUnit.expandAsmIdioms`), so typing,
lowering and evaluation only ever see constructs they already have, and the
checked source carries the expansion. An expanded idiom therefore needs no
typing rule, lowering case or interpreter arm, and `FuelMonotonicity` and
`AdoptionLaws` are untouched by it.

The design choice, against one intrinsic per idiom with its own typing,
lowering and evaluation: the expansion reuses SolidCore's existing,
Forge-validated semantics of Solidity (checked/unchecked arithmetic, external
calls and their requests, `abi.decode`, reverts) instead of adding a second
definition of each. The price is that the meaning is stated in Solidity terms,
so it can only use what Solidity can express; idioms that need more
(`storageSlotBind`: re-pointing a storage pointer) stay leaves with their own
rules.

Rules every expansion follows:

* It is a block, so names it introduces are scoped to the replaced assembly
  statement. They start with `__solidcore_yul_`.
* Arithmetic runs `unchecked`. The expansion is wrapped in `unchecked { }`
  unless the idiom already sits inside an `unchecked` block (the pass tracks
  this; solc rejects nested `unchecked`).
* Every builtin is total, with Yul's result for every input: operations that
  would revert in Solidity (division or modulo by zero, `addmod`/`mulmod` by
  zero) are guarded, and shifts by 256 or more give 0.
* A Solidity variable is read through its Yul stack form (`YulWordView`:
  `uintN` zero-extended, `intN` sign-extended, `bool` as 0/1, `address` in the
  low 160 bits, `bytesN` left-aligned) and written back only when the target
  type holds every word the block can assign (`YulTarget`).

A malformed payload does not expand, stays a `Stmt.asmIdiom`, and is rejected
by the typechecker ("not expanded").

### `pureYul`: memory-free Yul

OpenZeppelin's small arithmetic helpers (`SafeCast.toUint(bool)`,
`Math.mul512`, the two `Math.mulDiv` steps, `Math.tryMul`) use assembly only
to compute words. Rather than one idiom per helper, the registry has one
entry for the **memory-free Yul subset**, translated into a Lean `YulStmt`
tree and expanded into Solidity. The rejected alternative was a small Yul
evaluator inside the interpreter. It would be exact by construction, but it
would add an interpreter arm, a second notion of local variables and fresh
proof obligations for a fragment that maps one-to-one onto unchecked
`uint256` Solidity.

`pureYul` (`match_pure_yul`) matches when all of these hold:

* The block carries no flags or only `"memory-safe"` (as for
  `storageSlotBind`).
* Statements are single-variable `let` (with or without a value),
  single-target assignment, `if`, and nested blocks. No expression
  statements, `for`, `switch`, function definitions, `leave`, `break` or
  `continue`.
* Expressions are number literals below 2^256, Yul locals, and calls of
  `add sub mul div mod addmod mulmod lt gt eq iszero and or xor not shl shr`
  with their arity. No other builtin: nothing touching memory, storage,
  transient storage, calls, logs, the environment or gas, and none of the
  signed or byte builtins (`sdiv smod slt sgt sar signextend byte exp`)
  until a corpus needs them.
* Every external reference is a plain read or write (no `.slot`/`.offset`)
  of a parameter, return or local of the enclosing function with a value type
  (`uintN`, `intN`, `bool`, `address`, `bytesN`). No state variables or
  constants, and the number of external references equals the number of
  references the translation used.
* An assigned Solidity variable is `uint256`, `int256` or `bytes32`, or a
  `bool` given an expression that is always 0 or 1 (`lt gt eq iszero`, or
  `and or xor` of such values, or a literal 0/1, or a `bool` read). Narrower
  targets, `address` and non-boolean `bool` targets are rejected: Yul would
  leave a dirty value there, and SolidCore has no dirty values.

| Stage | `pureYul body` |
| --- | --- |
| Importer | `AssemblyIdiom{idiom: pureYul, lean: "AsmIdiom.pureYul [...]"}` |
| Surface AST | `AsmIdiom.pureYul : List YulStmt → AsmIdiom` (`YulExpr`, `YulBuiltin`, `YulWordView`, `YulTarget`) |
| Expansion | `uint256 __solidcore_yul_i = …;` per `let`, assignments, `if (c != 0) { … }`, blocks, inside `unchecked` |

Near misses (all accepted by solc, all rejected with today's message and still
flagged `X-ASM` by the contest gate) are in `tests/test_assembly_idioms.py`:
`mload`, `sstore`, an expression statement, `for`, `switch`, a Yul function,
`exp`, `sar`, `caller()`, a `uint8`, `address` or non-boolean `bool`
target, a two-variable `let`, `sload(x.slot)` and a constant reference.

Evidence: `tests/forge-harness/asm-pure-yul-math` with
`SolidCore.Witness.AsmPureYulMath`. Verbatim OpenZeppelin Contracts v5.7.0
`Panic`, `SafeCast` and `Math` (the lane imports with entry-point pruning,
`docs/entry-point-pruning.md`) are reached through `toUint`, `min`, `max`,
`ternary`, `tryMul`, `mul512` and `saturatingMul`. Made-up blocks cover every
builtin with zero divisors and large shifts, nested scopes, `if`, narrow,
signed, address, `bytes4` and `bool` reads, the three target types, a block
inside `unchecked` and a `let` without a value. Forge pins the exact
returndata of 60 steps; the witness compares the same bytes and pins the
`unchecked` wrapping of the expansion.

### `transientYul`: transient storage at computed slots

`transientYul` (`match_transient_yul`) is `pureYul` plus two statements:
`tstore(slot, value)` as an expression statement and `x := tload(slot)`
assigning a Solidity variable, with `slot` and `value` in the `pureYul`
expression subset. It covers OpenZeppelin `TransientSlot.tload`/`tstore`
(whose slot is a user-defined value type over `bytes32`, read through
`T.unwrap`) and offset addressing such as `tstore(add(base, i), v)` /
`x := tload(add(base, i))`. A block needs at least one transient access
(otherwise it is `pureYul`). A `tload` target may be `uint256`, `int256`,
`bytes32`, `bool` (stored as `word != 0`) or `address` (stored as
`address(uint160(word))`): solc cleans a `bool` or `address` at each use, so
the dirty word Yul would leave and the cleaned value SolidCore stores behave
the same.

Each access expands to fresh `uint256` locals for its operands and a leaf:
`transientStore slot value` lowers to the core statement
`transientStoreWord` (write the word to the transient slot),
`transientLoad target slot` to `transientLoadWord` (read the transient slot
into a `uint256` local). Both read and write `State.transient`, the map that
Solidity `transient` state variables already use, so the two kinds of access
see the same slots. Neither arm recurses into `Stmt.eval`.

### Template idioms: fixed OpenZeppelin blocks

The remaining entries match one fixed OpenZeppelin block each. A block is
compared with a closed template on a **canonical rendering** of its Yul AST
(`_canonical_yul`): statements joined by `;`, `{…}` for blocks, number
literals in decimal, string literals as `hex:<hexValue>`, Yul locals as
`%0, %1, …` by declaration order, and external references as roles `@0, @1,
…` in order of first occurrence (one role per Solidity declaration, no
`.slot`/`.offset`). The rendering must equal the template exactly, and each
role must be a function-local declaration whose type satisfies the role's
rule (`ROLE_RULES`). Spelling, comments and layout never matter; any other
statement, argument, constant or builtin is a non-match.

| Idiom | OpenZeppelin source | Roles | Meaning (expansion) |
| --- | --- | --- | --- |
| `panicRevert code` | `Panic.panic` | `code: uint256` | `revert` with `abi.encodeWithSignature("Panic(uint256)", code)` (through `revertBytes`) |
| `optionalReturnCall token selector args success bubble` | SafeERC20 v5.7 `_safeTransfer`, `_safeApprove` (`address, uint256`), `_safeTransferFrom` (`address, address, uint256`) | `selector: bytes4`, args, `success: bool`, `token` address or contract, `bubble: bool` | see below |
| `staticcallBoolUint32 target data flag delay` | `AuthorityUtils.canCallWithDelay` | `target` address, `data: bytes memory`, `flag: bool`, `delay: uint32` | see below |
| `staticcallUint8 token selector success value` | SafeERC20 v5.7 `tryGetDecimals` | `selector: bytes4`, `success: bool`, `token` address or contract, `value: uint8` | `(ok, ret) = address(token).staticcall(abi.encodeWithSelector(selector))`; `success = ok && ret.length >= 32 && w0 < 256`; `value = success ? uint8(w0) : 0` |
| `typedDataHash digest domainSeparator structHash` | `MessageHashUtils.toTypedDataHash` | three `bytes32` | `digest = keccak256(abi.encodePacked(uint16(0x1901), domainSeparator, structHash))` |
| `memoryArrayRetype result store T` | `EnumerableSet.values` (`AddressSet`, `UintSet`, `Bytes32Set`, `Bytes4Set`) | `result: T[] memory`, `store: bytes32[] memory`; the block must be followed by `return result;` as the last statement | `result = new T[](store.length)` filled with each `bytes32` converted back to `T` |

`optionalReturnCall`. The block writes the selector and arguments to scratch
memory, calls `token` with all gas, value 0 and a 32-byte output area, and
reads the word at memory 0. The expansion:

```solidity
(bool ok, bytes memory ret) = address(token).call(abi.encodeWithSelector(selector, args...));
uint256 w = abi.decode(bytes.concat(ret, new bytes(32)), (uint256));
if (ret.length < 32) w |= prior & mask;   // bytes the returndata did not overwrite
success = ok;
if (!(ok && w == 1)) {
    if (!ok && bubble) revertBytes(ret);  // revert(fmp, returndatasize()) of the copy
    success = ok && ret.length == 0 && address(token).code.length > 0;
}
```

where `prior` is the word the calldata left at memory 0 (the selector in its
first 4 bytes, then the first argument's word from byte 4, so its bytes 16 to
31 are the first 16 bytes of that address) and `mask` keeps the last
`32 - ret.length` bytes. So a token returning 31 zero bytes "returns true"
exactly when byte 15 of the first argument is `0x01`, as on the EVM. The
`mstore(0x40, fmp)` / `mstore(0x60, 0)` restorations only undo scratch writes
and have no Solidity-visible effect. Solidity's low-level `call` issues the
same request as the block's `call` (same target, calldata, value and gas
forwarding).

`staticcallBoolUint32`. The expansion:

```solidity
(bool ok, bytes memory ret) = address(target).staticcall(data);
if (ok) {
    (uint256 w0, uint256 w1) = abi.decode(bytes.concat(ret, new bytes(64)), (uint256, uint256));
    flag = w0 != 0;
    delay = (w1 >> 32) == 0 ? uint32(w1) : 0;
}
```

The block zeroes the 64-byte output area first, so short returndata reads as
zero-padded, and longer returndata is truncated to 64 bytes; `abi.decode` of
the padded bytes gives the same two words. The block assigns the raw word to
the `bool` `flag`. SolidCore has no dirty values, so the expansion stores
`w0 != 0`; this equals solc's behaviour because solc cleans a `bool` (to
`iszero(iszero(x))`) at every use (conditions, `!`, ABI encoding, storage),
which the lane checks with an authority returning the word 2.

`revertBytes payload` is the one new leaf: it is produced only by expansions,
types `payload` as a `bytes memory` local and lowers to the core statement
`revertBytes`, which reverts with exactly those bytes (`RevertData.raw`).

Evidence (each a paired Forge lane with its witness):

* `asm-panic-muldiv` / `SolidCore.Witness.AsmPanicMulDiv`: `Panic.panic`
  directly and through verbatim v5.7.0 `Math.mulDiv` (division by zero,
  overflow, both roundings, the 512-bit path).
* `openzeppelin-safe-erc20-calls` / `SolidCore.Witness.SafeErc20Calls`:
  verbatim v5.7.0 `safeTransfer`, `trySafeTransfer`, `safeTransferFrom`,
  `trySafeTransferFrom` and `forceApprove` against tokens returning true,
  nothing, false, revert data, 31 zero bytes (two recipients), two words, 2,
  an empty revert and one byte, and an account without code, under
  fail-closed scripted responders.
* `openzeppelin-authority-utils` / `SolidCore.Witness.AuthorityUtilsCalls`:
  verbatim v5.7.0 `canCallWithDelay` against authorities answering two words,
  the dirty word 2, delays of 2^32 and 2^32 - 1, one word, nothing, three
  words, a revert, and an account without code.
* `openzeppelin-decimals-typed-hash` / `SolidCore.Witness.DecimalsTypedHash`:
  verbatim v5.7.0 `tryGetDecimals` against tokens answering 18, 255, 256,
  nothing, 31 bytes, a revert, two words and 0, and an account without code;
  `toTypedDataHash` on four inputs.
* `openzeppelin-enumerable-set-values` /
  `SolidCore.Witness.EnumerableSetValues`: verbatim v5.7.0 `EnumerableSet`
  address, `uint256` and `bytes32` sets through adds, removals and `values`.

Near misses are in `tests/test_assembly_idioms.py`: another selector or
revert length for `Panic`, a fixed gas amount or an extra store in the
SafeERC20 block, a 32-byte output area for the staticcall, another length
bound for `tryGetDecimals`, another prefix for the typed-data hash, and a
`values` block whose arrays are used afterwards.

### `LowLevelCall`: calls and the returndata buffer

OpenZeppelin v5.6+ `LowLevelCall` separates a call from the reads of its
returndata: `callNoReturn`/`staticcallNoReturn` call with no output area,
and `returnDataSize`, `returnData` and `bubbleRevert()` read the EVM
returndata buffer later, in another function (`Address.functionCall` and
friends). Their meaning depends on the last call made, so SolidCore keeps
that buffer: `Runtime.returnData` is the output of the last recorded external
interaction (any call kind; a failed creation's revert data; empty after a
successful creation). A frame's runtime is built fresh at each external entry,
so the buffer starts empty there, as an EVM frame's does; internal calls keep
it.

| Idiom | Block | Meaning |
| --- | --- | --- |
| `callNoOutput success target (some value) data` | `success := call(gas(), target, value, add(data, 0x20), mload(data), 0x00, 0x00)` | `(bool ok, bytes memory ret) = address(target).call{value: value}(data); success = ok;` |
| `callNoOutput success target none data` | the same with `staticcall` | `address(target).staticcall(data)` |
| `returnDataSize size` (leaf) | `size := returndatasize()` | core `returnDataSizeTo`: `size = State.returnData.length` |
| `returnDataCopy result` (leaf) | `result := mload(0x40)`, length and `returndatacopy` into it, bump the free pointer | core `returnDataTo`: `result` = a fresh copy of `State.returnData` |
| `bubbleReturnData` | `returndatacopy(fmp, 0, returndatasize()) revert(fmp, returndatasize())` | `bytes memory p; returnDataCopy p; revertBytes p` |
| `revertBytes r` | `revert(add(r, 0x20), mload(r))` | revert with exactly `r` |

The Solidity low-level call records its interaction and so sets the buffer,
like the block's `call`. Precompile answers that SolidCore computes without a
recorded interaction do not set the buffer; no corpus reads the buffer after
one. Evidence: `openzeppelin-address-low-level-calls` /
`SolidCore.Witness.AddressLowLevelCalls` (verbatim v5.7.0 `Address`
`functionCall`, `functionCallWithValue`, `functionStaticCall`, `sendValue`,
`verifyCallResultFromTarget`; the buffer at entry and after a high-level
call); near misses (an output area, `returndatasize()` plus one, a fixed
revert length) in `tests/test_assembly_idioms.py`.

### `storageSlotBindVar`: the slot in a variable

OpenZeppelin Contracts from v5.3 read the `Initializable` namespace slot from
an overridable function (`bytes32 slot = _initializableStorageSlot();
assembly { $.slot := slot }`), and `StorageSlot.getXSlot(bytes32 slot)` binds
its typed slot struct from the parameter (`assembly { r.slot := slot }`).
`match_storage_slot_bind_var` accepts the same getter shape as
`storageSlotBind` except that the value is a `YulIdentifier` naming a
`bytes32` or `uint256` parameter or local of the function, the function may
have parameters, and other statements may precede the block, which must be
the **last** statement of the body. It is a leaf:

| Stage | `storageSlotBindVar r v` |
| --- | --- |
| Typing | as `storageSlotBind`, plus `v` a `bytes32`/`uint256` local that is not a storage pointer; also marks `r` assigned |
| Lowering | `Source.Stmt.storageAliasAssignSlotOf r (var v) (layout of r's type)` |
| Evaluation | evaluate `v` to a word, then re-point `r` exactly like `storageAliasAssignSlot` |

The interpreter arm evaluates one expression and does not recurse into
`Stmt.eval`, like `revertBytes`; `FuelMonotonicity` and `AdoptionLaws` close
unchanged. Evidence: `erc7201-slot-variable` /
`SolidCore.Witness.Erc7201SlotVariable` with verbatim v5.7.0 `Initializable`
and `StorageSlot` and a made-up getter binding a packed struct with a mapping
from a computed `uint256` local; near misses (a `uint128` or `bytes4` local,
`add(slot, 1)`, a statement after the block, a local target, an extra Yul
statement) in `tests/test_assembly_idioms.py`. The former `storageSlotBind`
near miss "parameter slot" is now an accepted form of this entry.

## Adding the next idiom: checklist

0. **Expand or leaf?** If Solidity can say what the block means, write the
   meaning as an expansion (`AsmIdiom.expand?`); steps 3 to 5 are then not
   needed. A payload that is not a plain name or number is rendered by the
   matcher as a Lean term in the `lean` field.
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
  loops and `switch`, and Yul functions (memory-free `if` and blocks are
  `pureYul`).
* `.offset` (a solc error for assignment; reading it is a non-match) and
  slots computed in Yul (`add(LOC, 1)`). A slot taken from a `bytes32` or
  `uint256` parameter or local is `storageSlotBindVar`.
* Getters that do anything besides the single assignment, and getters for
  non-struct storage types (a mapping or array pointer). The meaning would be
  the same, but no corpus pins it yet.
* `StorageSlot`'s `string storage`/`bytes storage` overloads
  (`r.slot := store.slot`), which alias another storage variable's slot.
* Other uses of the returndata buffer (`returndatacopy` at an offset, reads
  of a partial buffer) and `delegatecall` (`LowLevelCall.delegatecallNoReturn`).
