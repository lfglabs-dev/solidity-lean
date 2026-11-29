/-
A using-for function overloaded on two user-defined value types over the same
underlying type, attached to a call result (pinned by the Forge lane
`tests/forge-harness/using-overload-call-receiver`).

Two root causes, both general:
* `k.asWide().read()` silently called the FIRST overload `read(Narrow)` (a
  wrong value: the result masked to 160 bits). The using-for expansion of
  contract code rewrites `k.asWide()` to its helper name first, and the
  receiver typing of the outer `.read()` found no function of that name, so
  the outer call was left to a later by-name attachment. The expansion's
  function scope now also lists the inline library functions under their
  helper names (`ContractDecls.libraryHelperSignatures`), as the expansion of
  a library's own code already did, so the overload is chosen by the declared
  return type.
* With overloads of different return types the typechecker rejected the
  program as ambiguous, which solc accepts: `pathIsAdjacentAliasIn` took ANY
  two adjacent single-name entries for a (short, qualified) alias pair, so
  the file-level `Narrow` declared just before `Wide` counted as implicitly
  convertible to it. An alias pair now needs the second path to be longer and
  to end in the first one's name. The same check stops accepting an implicit
  conversion between two such types (`Wide n = Narrow.wrap(k);`), which solc
  rejects (`invalid/AdjacentValueTypes.sol`, `adjacentValueTypesRejected`).

The witness replays the Forge test's sequence.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace UsingOverloadCallReceiverPinned

def importedSourceName : String := "tests/forge-harness/using-overload-call-receiver/src/UsingOverloadCallReceiver.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Views"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "asNarrow",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Narrow"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "wrap") [Arg.positional (Expr.ident "k")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "asWide",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Wide"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Wide"] }))) "wrap") [Arg.positional (Expr.ident "k")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "read",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "n", ty := Ty.user ({ segments := ["Narrow"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 160)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "unwrap") [Arg.positional (Expr.ident "n")])])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "read",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "w", ty := Ty.user ({ segments := ["Wide"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Wide"] }))) "unwrap") [Arg.positional (Expr.ident "w")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tag",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := none, ty := Ty.user ({ segments := ["Narrow"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tag",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := none, ty := Ty.user ({ segments := ["Wide"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "2")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flip",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "n", ty := Ty.user ({ segments := ["Narrow"] }), location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Wide"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Wide"] }))) "wrap") [Arg.positional (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "unwrap") [Arg.positional (Expr.ident "n")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flip",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "w", ty := Ty.user ({ segments := ["Wide"] }), location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Narrow"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "wrap") [Arg.positional (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Wide"] }))) "unwrap") [Arg.positional (Expr.ident "w")])]))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "OverloadReceiverTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Views"] },
    functions := [],
    target := some (Ty.bytesN 32),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["Views"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Narrow"] })),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["Views"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Wide"] })),
    global := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "reads",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asNarrow") []) "read") []), TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asWide") []) "read") [])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "readWide",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asWide") []) "read") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "qualified",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Views"] }))) "asWide") [Arg.positional (Expr.ident "k")]) "read") []), TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Views"] }))) "asNarrow") [Arg.positional (Expr.ident "k")]) "tag") [])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "chained",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asNarrow") []) "flip") []) "read") []), TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asWide") []) "flip") []) "read") []), TupleItem.value (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "k") "asWide") []) "flip") []) "flip") []) "tag") [])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "locals",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "n", ty := Ty.user ({ segments := ["Narrow"] }), location := none }] (some (Expr.call (Expr.member (Expr.ident "k") "asNarrow") [])), Stmt.varDecl [{ name := some "w", ty := Ty.user ({ segments := ["Wide"] }), location := none }] (some (Expr.call (Expr.member (Expr.ident "k") "asWide") [])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "n") "read") []), TupleItem.value (Expr.call (Expr.member (Expr.ident "w") "read") [])]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.freeUserValueType
  { name := "Narrow",
    underlying := Ty.bytesN 32 }, SourceItem.freeUserValueType
  { name := "Wide",
    underlying := Ty.bytesN 32 }, SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end UsingOverloadCallReceiverPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.UsingOverloadCallReceiver
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (kind : Source.LowLevelCallKind) (target : Nat) (calldata : List Nat)
    (success : Bool) (output : List Nat) : Source.LowLevelCallResult :=
  { kind := kind, target := target, calldata := calldata, value := 0
    success := success, output := output }
private def view := Source.LowLevelCallKind.staticcall

def calleeCodes : List (Nat × List Nat) := []

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "OverloadReceiverTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output, rows) := step
      let r ← callStep c acc.1 calldata rows
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

/-- The Forge test's sequence. -/
def steps : List Step :=
  let k := 2 ^ 256 - 1 - 254
  let low := k % 2 ^ 160
  [ (cd "reads(bytes32)" [k], true, w low ++ w k, [])
  , (cd "readWide(bytes32)" [k], true, w k, [])
  , (cd "qualified(bytes32)" [k], true, w k ++ w 1, [])
  , (cd "chained(bytes32)" [k], true, w k ++ w low ++ w 2, [])
  , (cd "locals(bytes32)" [k], true, w low ++ w k, []) ]

def overloadReceiverMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.UsingOverloadCallReceiverPinned.importedSourceUnit
def overloadReceiverMatch : Except TypeError Bool := overloadReceiverMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.UsingOverloadCallReceiverPinned.importedContractAccepted
#guard isOkTrue overloadReceiverMatch

/-- `invalid/AdjacentValueTypes.sol` (solc: "Type Narrow is not implicitly
    convertible to expected type Wide"), as the importer would produce it. -/
def adjacentValueTypesSource : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35",
    SourceItem.freeUserValueType { name := "Narrow", underlying := Ty.bytesN 32 },
    SourceItem.freeUserValueType { name := "Wide", underlying := Ty.bytesN 32 },
    SourceItem.contract
      { kind := ContractKind.contract
        name := "AdjacentValueTypes"
        abstract := false
        bases := []
        items := [ContractItem.function
          { kind := FunctionKind.function,
            name := some "f",
            visibility := some Visibility.external_,
            mutability := StateMutability.pure,
            params := [{ name := some "k", ty := Ty.bytesN 32, location := none }],
            returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
            virtual := false,
            override? := none,
            modifiers := [],
            body := some (Stmt.block
              [ Stmt.varDecl [{ name := some "n", ty := Ty.user ({ segments := ["Wide"] }), location := none }]
                  (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "wrap")
                    [Arg.positional (Expr.ident "k")]))
              , Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Wide"] }))) "unwrap")
                  [Arg.positional (Expr.ident "n")])) ]) }] }] }

/-- The checked entry point rejects it. -/
def adjacentValueTypesRejected : Bool :=
  !(TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit adjacentValueTypesSource))

#guard adjacentValueTypesRejected

end SolidCore.Solidity.Witness.UsingOverloadCallReceiver
