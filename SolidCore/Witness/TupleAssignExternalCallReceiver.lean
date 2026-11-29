/-
Tuple assignment to existing targets from a high-level external call whose
receiver is an internal or library call,
`(r.a, r.b) = Registry.target({id: id}).pair({x: x, o: o});` (pinned by the
Forge lane `tests/forge-harness/tuple-assign-external-call-receiver`).

The external-call tuple-assignment arm of `Stmt.lowerCore?` types the call
from its receiver; a receiver that is itself an internal call is not typed
there, so the assignment did not lower (the declaration form did). When that
arm declines, the internal calls in the receiver and the arguments are now
hoisted into temps in solc's order (receiver first, then arguments left to
right; `Stmt.argPositionHoist?`) and the residual assignment is lowered by the
same arm. The witness replays the Forge test's sequence under scripted
responders for the external calls.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace TupleAssignExternalCallReceiverPinned

def importedSourceName : String := "tests/forge-harness/tuple-assign-external-call-receiver/src/TupleAssignExternalCallReceiver.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IPair"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "pair",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "one",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Registry"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Layout",
    fields := [{ name := "targets", ty := Ty.mapping (Ty.uint 32) (Ty.user ({ segments := ["IPair"] })) }] }), (ContractItem.stateVar
  { name := "SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x3b8e5a1c2d4f6e7a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f00")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "layout",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 26937972266432694692670933732656407037122614213701129449710545070478056103680)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "target",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["IPair"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "layout") []) "targets") (Expr.ident "id")))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ReceiverCallTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Result",
    fields := [{ name := "a", ty := Ty.uint 256 }, { name := "b", ty := Ty.uint 256 }, { name := "set", ty := Ty.bool }] }), (ContractItem.stateVar
  { name := "trace",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "register",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "p", ty := Ty.user ({ segments := ["IPair"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "layout") []) "targets") (Expr.ident "id")) AssignOp.assign (Expr.ident "p"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaLibrary",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "x", ty := Ty.uint 32, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["Result"] }), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "r") "a"), TupleItem.value (Expr.member (Expr.ident "r") "b")]) AssignOp.assign (Expr.call (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "target") [Arg.named "id" (Expr.ident "id")]) "pair") [Arg.named "x" (Expr.ident "x"), Arg.named "o" (Expr.ident "o")])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "r") "set") AssignOp.assign (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_pick",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["IPair"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "target") [Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_arg",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "2")))), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "x") (Expr.literal (Literal.number "1"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaInternal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "x", ty := Ty.uint 256, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }, { name := some "t", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "a"), TupleItem.value (Expr.ident "b")]) AssignOp.assign (Expr.call (Expr.member (Expr.call (Expr.ident "_pick") [Arg.positional (Expr.ident "id")]) "pair") [Arg.positional (Expr.call (Expr.ident "_arg") [Arg.positional (Expr.ident "x")]), Arg.positional (Expr.ident "o")])), Stmt.expr (Expr.assign (Expr.ident "t") AssignOp.assign (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "singleInternal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "t", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "u", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.call (Expr.ident "_pick") [Arg.positional (Expr.ident "id")]) "one") [Arg.positional (Expr.call (Expr.ident "_arg") [Arg.positional (Expr.ident "x")])])), Stmt.expr (Expr.assign (Expr.ident "v") AssignOp.assign (Expr.ident "u")), Stmt.expr (Expr.assign (Expr.ident "t") AssignOp.assign (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "declInternal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "x", ty := Ty.uint 256, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.call (Expr.ident "_pick") [Arg.positional (Expr.ident "id")]) "pair") [Arg.positional (Expr.call (Expr.ident "_arg") [Arg.positional (Expr.ident "x")]), Arg.positional (Expr.ident "o")])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "a"), TupleItem.value (Expr.ident "b"), TupleItem.value (Expr.ident "trace")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end TupleAssignExternalCallReceiverPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.TupleAssignExternalCallReceiver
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

def pairAddr : Nat := 13369344
def calleeCodes : List (Nat × List Nat) := [(pairAddr, [1])]
private def o : Nat := 80
private def pairCall (x : Nat) : List Nat := cd "pair(uint256,address)" [x, o]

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
  let c ← CheckedProgram.contract p "ReceiverCallTarget"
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
  [ (cd "register(uint32,address)" [7, pairAddr], true, [], [])
  , (cd "viaLibrary(uint32,uint32,address)" [7, 4, o], true, w 12 ++ w 84 ++ w 1,
      [row view pairAddr (pairCall 4) true (w 12 ++ w 84)])
  , (cd "viaLibrary(uint32,uint32,address)" [7, 99, o], false, sel "Refused(uint256)" ++ w 99,
      [row view pairAddr (pairCall 99) false (sel "Refused(uint256)" ++ w 99)])
  , (cd "viaInternal(uint32,uint256,address)" [7, 5, o], true, w 18 ++ w 86 ++ w 12,
      [row view pairAddr (pairCall 6) true (w 18 ++ w 86)])
  , (cd "trace()" [], true, w 12, [])
  , (cd "singleInternal(uint32,uint256)" [7, 2], true, w 15 ++ w 12,
      [row view pairAddr (cd "one(uint256)" [3]) true (w 15)])
  , (cd "declInternal(uint32,uint256,address)" [7, 1, o], true, w 6 ++ w 82 ++ w 12,
      [row view pairAddr (pairCall 2) true (w 6 ++ w 82)]) ]

def receiverCallMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.TupleAssignExternalCallReceiverPinned.importedSourceUnit
def receiverCallMatch : Except TypeError Bool := receiverCallMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.TupleAssignExternalCallReceiverPinned.importedContractAccepted
#guard isOkTrue receiverCallMatch

end SolidCore.Solidity.Witness.TupleAssignExternalCallReceiver
