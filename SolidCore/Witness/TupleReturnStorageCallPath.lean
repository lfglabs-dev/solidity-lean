/-
A tuple `return` whose component contains a member read on an internal call
returning a storage struct with a mapping (pinned by the Forge lane
`tests/forge-harness/tuple-return-storage-call-path`).

`return (Calc.ceilDiv(d, 10 ** _market(s, i).decimals), ok);` failed to lower.
Stmt.anfPreprocess sends a tuple return through the general ANF (which binds
such a call to a storage-pointer temp) only when a component IS a
call-rooted storage path; when the path sits inside a call argument or an
operand, the dedicated tuple lowering copied the call result into a value
temp, which a struct holding a mapping cannot be. The check now looks at any
depth (`Expr.containsStorageCallRootedPathFuel`). The witness replays the
Forge test's sequence and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace TupleReturnStorageCallPathPinned

def importedSourceName : String := "tests/forge-harness/tuple-return-storage-call-path/src/TupleReturnStorageCallPath.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Calc"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "ceilDiv",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "b") (Expr.literal (Literal.number "0"))) (Stmt.expr (Expr.call (Expr.ident "revert") [Arg.positional (Expr.literal (Literal.string "div"))])) none, Stmt.returnValues (some (Expr.ternary (Expr.binary BinaryOp.eq (Expr.ident "a") (Expr.literal (Literal.number "0"))) (Expr.literal (Literal.number "0")) (Expr.binary BinaryOp.add (Expr.binary BinaryOp.div (Expr.binary BinaryOp.sub (Expr.ident "a") (Expr.literal (Literal.number "1"))) (Expr.ident "b")) (Expr.literal (Literal.number "1")))))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "TuplePathTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Market",
    fields := [{ name := "positions", ty := Ty.mapping (Ty.address false) (Ty.uint 256) }, { name := "index", ty := Ty.uint 72 }, { name := "decimals", ty := Ty.uint 8 }, { name := "total", ty := Ty.uint 104 }] }), (ContractItem.stateVar
  { name := "markets",
    ty := Ty.mapping (Ty.uint 256) (Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Market"] }))),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "reads",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_market",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Market"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "reads") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.index (Expr.index (Expr.ident "markets") (Expr.ident "setId")) (Expr.ident "id")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setMarket",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }, { name := some "decimals", ty := Ty.uint 8, location := none }, { name := some "total", ty := Ty.uint 104, location := none }, { name := some "index", ty := Ty.uint 72, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["Market"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.index (Expr.ident "markets") (Expr.ident "setId")) (Expr.ident "id"))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "decimals") AssignOp.assign (Expr.ident "decimals")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "total") AssignOp.assign (Expr.ident "total")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "index") AssignOp.assign (Expr.ident "index")), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "m") "positions") (Expr.member (Expr.ident "msg") "sender")) AssignOp.assign (Expr.ident "total"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaled",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Calc"] }))) "ceilDiv") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.member (Expr.call (Expr.ident "_market") [Arg.named "setId" (Expr.ident "setId"), Arg.named "id" (Expr.ident "id")]) "decimals"))]), TupleItem.value (Expr.ident "ok")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mixed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 72, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.add (Expr.ident "d") (Expr.binary BinaryOp.mul (Expr.member (Expr.call (Expr.ident "_market") [Arg.positional (Expr.ident "setId"), Arg.positional (Expr.ident "id")]) "total") (Expr.literal (Literal.number "2")))), TupleItem.value (Expr.member (Expr.call (Expr.ident "_market") [Arg.positional (Expr.ident "setId"), Arg.positional (Expr.ident "id")]) "index"), TupleItem.value (Expr.ident "reads")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "position",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Calc"] }))) "ceilDiv") [Arg.positional (Expr.index (Expr.member (Expr.call (Expr.ident "_market") [Arg.positional (Expr.ident "setId"), Arg.positional (Expr.ident "id")]) "positions") (Expr.member (Expr.ident "msg") "sender")), Arg.positional (Expr.literal (Literal.number "3"))]), TupleItem.value (Expr.ident "reads")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end TupleReturnStorageCallPathPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.TupleReturnStorageCallPath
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
  let c ← CheckedProgram.contract p "TuplePathTarget"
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
  [ (cd "setMarket(uint256,uint256,uint8,uint104,uint72)" [1, 2, 3, 40, 7], true, [])
  , (cd "scaled(uint256,uint256,uint256,bool)" [1, 2, 12345, 1], true, w 13 ++ w 1)
  , (cd "scaled(uint256,uint256,uint256,bool)" [9, 9, 5, 0], true, w 5 ++ w 0)
  , (cd "mixed(uint256,uint256,uint256)" [1, 2, 1], true, w 81 ++ w 7 ++ w 4)
  , (cd "position(uint256,uint256)" [1, 2], true, w 14 ++ w 5) ]

def tupleMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.TupleReturnStorageCallPathPinned.importedSourceUnit
def tupleMatch : Except TypeError Bool := tupleMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.TupleReturnStorageCallPathPinned.importedContractAccepted
#guard isOkTrue tupleMatch

end SolidCore.Solidity.Witness.TupleReturnStorageCallPath
