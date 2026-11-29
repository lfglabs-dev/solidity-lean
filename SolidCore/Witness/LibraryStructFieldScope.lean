/-
A struct field naming, unqualified, a struct of the same library, while
another library declares a different struct of that name earlier in the file
(pinned by the Forge lane `tests/forge-harness/library-struct-field-scope`).

`struct AddressSet { Set _inner; }` in library `Members`: wherever
`AddressSet` was used (here from a third library), its field type `Set` was
resolved with the file-wide unqualified entry, i.e. the earlier library's
`Set`, and `set._inner.positions[a]` did not lower. The structs of a contract
or library now enter the struct environment with such fields already resolved
against that scope's own structs (`ContractDecl.scopedStructs`), keeping the
written path. The witness replays the Forge test's sequence.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace LibraryStructFieldScopePinned

def importedSourceName : String := "tests/forge-harness/library-struct-field-scope/src/LibraryStructFieldScope.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Slots"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "head", ty := Ty.uint 256 }, { name := "tail", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "width",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.sub (Expr.member (Expr.ident "s") "tail") (Expr.member (Expr.ident "s") "head")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Members"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "values", ty := Ty.array (Ty.address false) (none) }, { name := "positions", ty := Ty.mapping (Ty.address false) (Ty.uint 256) }] }), (ContractItem.structDecl
  { name := "AddressSet",
    fields := [{ name := "_inner", ty := Ty.user ({ segments := ["Set"] }) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["AddressSet"] }), location := some DataLocation.storage }, { name := some "a", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.index (Expr.member (Expr.member (Expr.ident "set") "_inner") "positions") (Expr.ident "a")) (Expr.literal (Literal.number "0"))) (Stmt.returnValues (some (Expr.literal (Literal.bool false)))) none, Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.member (Expr.ident "set") "_inner") "values") "push") [Arg.positional (Expr.ident "a")]), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.member (Expr.ident "set") "_inner") "positions") (Expr.ident "a")) AssignOp.assign (Expr.member (Expr.member (Expr.member (Expr.ident "set") "_inner") "values") "length")), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "length",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["AddressSet"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.member (Expr.ident "set") "_inner") "values") "length"))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.library
  name := "Registry"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Storage",
    fields := [{ name := "members", ty := Ty.user ({ segments := ["Members", "AddressSet"] }) }, { name := "count", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "enable",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "$", ty := Ty.user ({ segments := ["Storage"] }), location := some DataLocation.storage }, { name := some "a", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "added", ty := Ty.bool, location := none }] (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Members"] }))) "add") [Arg.positional (Expr.member (Expr.ident "$") "members"), Arg.positional (Expr.ident "a")])), Stmt.ifElse (Expr.ident "added") (Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "count") AssignOp.addAssign (Expr.literal (Literal.number "1")))) none, Stmt.returnValues (some (Expr.ident "added"))]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "FieldScopeTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Slots"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Slots", "Set"] })),
    global := false }), (ContractItem.stateVar
  { name := "range",
    ty := Ty.user ({ segments := ["Slots", "Set"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "registry",
    ty := Ty.user ({ segments := ["Registry", "Storage"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setRange",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "head", ty := Ty.uint 256, location := none }, { name := some "tail", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "range") "head") AssignOp.assign (Expr.ident "head")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "range") "tail") AssignOp.assign (Expr.ident "tail")), Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "range") "width") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "enable",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "enable") [Arg.positional (Expr.ident "registry"), Arg.positional (Expr.ident "a")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "stats",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Members"] }))) "length") [Arg.positional (Expr.member (Expr.ident "registry") "members")]), TupleItem.value (Expr.member (Expr.ident "registry") "count"), TupleItem.value (Expr.ternary (Expr.binary BinaryOp.eq (Expr.member (Expr.member (Expr.member (Expr.member (Expr.ident "registry") "members") "_inner") "values") "length") (Expr.literal (Literal.number "0"))) (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))]) (Expr.index (Expr.member (Expr.member (Expr.member (Expr.ident "registry") "members") "_inner") "values") (Expr.literal (Literal.number "0"))))]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end LibraryStructFieldScopePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.LibraryStructFieldScope
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "FieldScopeTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldataAtFromWithContextResponder 20000 c
        c.core.context acc.1 c.core.context.self 0 0 calldata (Source.responderOfResults [] [])
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

def steps : List Step :=
  [ (cd "setRange(uint256,uint256)" [3, 10], true, w 7)
  , (cd "enable(address)" [0xA1], true, w 1)
  , (cd "enable(address)" [0xB2], true, w 1)
  , (cd "enable(address)" [0xA1], true, w 0)
  , (cd "stats()" [], true, w 2 ++ w 2 ++ w 0xA1) ]

def fieldScopeMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.LibraryStructFieldScopePinned.importedSourceUnit
def fieldScopeMatch : Except TypeError Bool := fieldScopeMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.LibraryStructFieldScopePinned.importedContractAccepted
#guard isOkTrue fieldScopeMatch

end SolidCore.Solidity.Witness.LibraryStructFieldScope
