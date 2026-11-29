/-
High-level external calls whose receiver contains an internal call (pinned by
the Forge lane `tests/forge-harness/external-call-receiver-call`).

`IOracle(_oracle()).ping(v)`, `_typed().peek(v)` and OpenZeppelin's
`AccessManaged._checkCanCall` shape `IAuthority(authority()).consumeScheduledOp
(caller, data)` failed to lower: the ANF hoister never descended into the
callee of a call, so the receiver kept an internal call that the env-less
target lowering cannot express. The hoister now hoists calls inside the
receiver of a high-level external call first and, when the call options or
arguments have a prelude of their own, captures the receiver (and option
values) before it, reproducing solc's order receiver, `{value:}`, arguments;
a state-variable receiver is captured too, since an argument call may assign
it. The witness replays the Forge test's two transaction sequences under
fail-closed scripted responders (one per step) and compares success and the
exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ExternalCallReceiverCallPinned

def importedSourceName : String := "tests/forge-harness/external-call-receiver-call/src/ExternalCallReceiverCall.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IOracle"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "ping",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "peek",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quote",
    visibility := some Visibility.external_,
    mutability := StateMutability.payable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IAuthority"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "consumeScheduledOp",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "caller", ty := Ty.address false, location := none }, { name := some "data", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ReceiverCallTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Config",
    fields := [{ name := "authority", ty := Ty.address false }, { name := "consuming", ty := Ty.bool }] }), (ContractItem.stateVar
  { name := "oracleAddr",
    ty := Ty.address false,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "spareAddr",
    ty := Ty.address false,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "oracleTyped",
    ty := Ty.user ({ segments := ["IOracle"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "config",
    ty := Ty.user ({ segments := ["Config"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "trace",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setOracle",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }, { name := some "spare", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "oracleAddr") AssignOp.assign (Expr.ident "a")), Stmt.expr (Expr.assign (Expr.ident "spareAddr") AssignOp.assign (Expr.ident "spare")), Stmt.expr (Expr.assign (Expr.ident "oracleTyped") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.ident "a")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setAuthority",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "config") "authority") AssignOp.assign (Expr.ident "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_oracle",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "oracleAddr"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "oracle",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "oracleAddr"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_typed",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["IOracle"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "oracleTyped"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_config",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := some "c", ty := Ty.user ({ segments := ["Config"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "c") AssignOp.assign (Expr.ident "config"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "authority",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "c", ty := Ty.user ({ segments := ["Config"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_config") [])), Stmt.returnValues (some (Expr.member (Expr.ident "c") "authority"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pingPrivate",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.literal (Literal.number "100"))) (Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "_oracle") [])]) "ping") [Arg.positional (Expr.ident "v")])) none, Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pingPublic",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "oracle") [])]) "ping") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pingTyped",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.ident "_typed") []) "ping") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "peekPrivate",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "_oracle") [])]) "peek") [Arg.positional (Expr.ident "v")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "peekSum",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "v") (Expr.binary BinaryOp.mul (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "_oracle") [])]) "peek") [Arg.positional (Expr.ident "v")]) (Expr.literal (Literal.number "2")))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "peekTyped",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.call (Expr.ident "_typed") []) "peek") [Arg.positional (Expr.ident "v")])), Stmt.returnValues (some (Expr.ident "r"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_tracedTarget",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.ident "oracleAddr"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_tracedArg",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "2")))), Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_tracedValue",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "3")))), Stmt.returnValues (some (Expr.literal (Literal.number "0")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_swapOracle",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "4")))), Stmt.expr (Expr.assign (Expr.ident "oracleTyped") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.ident "spareAddr")])), Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "orderTarget",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "_tracedTarget") [])]) "ping") [Arg.positional (Expr.call (Expr.ident "_tracedArg") [Arg.positional (Expr.ident "v")])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "orderValue",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.callWithOptions (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.call (Expr.ident "_tracedTarget") [])]) "quote") [CallOption.named "value" (Expr.call (Expr.ident "_tracedValue") [])] [Arg.positional (Expr.call (Expr.ident "_tracedArg") [Arg.positional (Expr.ident "v")])])), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "1000"))) (Expr.ident "r")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "orderStateReceiver",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.assign (Expr.ident "oracleTyped") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.ident "oracleAddr")])), Stmt.expr (Expr.call (Expr.member (Expr.ident "oracleTyped") "ping") [Arg.positional (Expr.call (Expr.ident "_swapOracle") [Arg.positional (Expr.ident "v")])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_checkCanCall",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "caller", ty := Ty.address false, location := none }, { name := some "data", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "c", ty := Ty.user ({ segments := ["Config"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_config") [])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "consuming") AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IAuthority"] }))) [Arg.positional (Expr.call (Expr.ident "authority") [])]) "consumeScheduledOp") [Arg.positional (Expr.ident "caller"), Arg.positional (Expr.ident "data")]), Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "consuming") AssignOp.assign (Expr.literal (Literal.bool false)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "guarded",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_checkCanCall") [Arg.positional (Expr.member (Expr.ident "msg") "sender"), Arg.positional (Expr.member (Expr.ident "msg") "data")]), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "v") (Expr.literal (Literal.number "1"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "consuming",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.ident "config") "consuming"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ExternalCallReceiverCallPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ExternalCallReceiverCall
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def errorNo : List Nat :=
  sel "Error(string)" ++ w 32 ++ w 2 ++ [0x6e, 0x6f] ++ List.replicate 30 0
/-- `consumeScheduledOp(address caller, bytes data)` calldata with caller 0
    (the replay's `msg.sender`) and `data` = the entry calldata. -/
private def consumeCd (data : List Nat) : List Nat :=
  let padded := data ++ List.replicate ((32 - data.length % 32) % 32) 0
  sel "consumeScheduledOp(address,bytes)" ++ w 0 ++ w 64 ++ w data.length ++ padded
private def row (kind : Source.LowLevelCallKind) (target : Nat) (calldata : List Nat)
    (value : Nat) (success : Bool) (output : List Nat) : Source.LowLevelCallResult :=
  { kind := kind, target := target, calldata := calldata, value := value
    success := success, output := output }

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

/-- The scripted callees are accounts with code (a high-level call first
    checks the target's code size, as solc does). -/
def calleeCodes : List (Nat × List Nat) := [(12639745, [1]), (12639746, [1]), (41120, [1])]

/-- One transaction from the contract's own address, sender 0, value 0, under a
    fail-closed responder answering exactly `rows`. -/
def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order, each under a fail-closed responder
    answering exactly its scripted calls; `true` iff every step's success flag
    and returndata bytes match. -/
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

def receiverSteps : List Step :=
  [ (cd "setOracle(address,address)" [12639745, 12639746], true, [], [])
  , (cd "setAuthority(address)" [41120], true, [], [])
  , (cd "pingPrivate(uint256)" [7], true, w 7, [])
  , (cd "pingPrivate(uint256)" [150], true, w 150, [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [150]) 0 true ([])])
  , (cd "pingPrivate(uint256)" [113], false, errorNo, [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [113]) 0 false (errorNo)])
  , (cd "pingPublic(uint256)" [5], true, [], [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [5]) 0 true ([])])
  , (cd "pingTyped(uint256)" [6], true, [], [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [6]) 0 true ([])])
  , (cd "peekPrivate(uint256)" [10], true, w 21, [row Source.LowLevelCallKind.staticcall 12639745 (cd "peek(uint256)" [10]) 0 true (w 21)])
  , (cd "peekSum(uint256)" [10], true, w 52, [row Source.LowLevelCallKind.staticcall 12639745 (cd "peek(uint256)" [10]) 0 true (w 21)])
  , (cd "peekTyped(uint256)" [4], true, w 9, [row Source.LowLevelCallKind.staticcall 12639745 (cd "peek(uint256)" [4]) 0 true (w 9)]) ]

def orderSteps : List Step :=
  [ (cd "setOracle(address,address)" [12639745, 12639746], true, [], [])
  , (cd "setAuthority(address)" [41120], true, [], [])
  , (cd "orderTarget(uint256)" [9], true, w 12, [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [9]) 0 true ([])])
  , (cd "orderValue(uint256)" [9], true, w 132016, [row Source.LowLevelCallKind.call 12639745 (cd "quote(uint256)" [9]) 0 true (w 16)])
  , (cd "trace()" [], true, w 132, [])
  , (cd "orderStateReceiver(uint256)" [8], true, w 4, [row Source.LowLevelCallKind.call 12639745 (cd "ping(uint256)" [8]) 0 true ([])])
  , (cd "guarded(uint256)" [5], true, w 6, [row Source.LowLevelCallKind.call 41120 (consumeCd (cd "guarded(uint256)" [5])) 0 true ([])])
  , (cd "consuming()" [], true, w 0, []) ]

def receiverMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source receiverSteps
def orderMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source orderSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ExternalCallReceiverCallPinned.importedSourceUnit
def receiverMatch : Except TypeError Bool := receiverMatchOn pinnedSource
def orderMatch : Except TypeError Bool := orderMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ExternalCallReceiverCallPinned.importedContractAccepted
#guard isOkTrue receiverMatch
#guard isOkTrue orderMatch

end SolidCore.Solidity.Witness.ExternalCallReceiverCall
