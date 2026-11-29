/-
`try` statements whose external call has internal calls in its receiver or
arguments (pinned by the Forge lane `tests/forge-harness/try-call-internal-args`).

`try IFeed(_feed()).push({who: _who(), amount: _amt(v)}) {} catch {}` failed to
lower: the external-call lowering inside `try` cannot express an internal
call, and the ANF preprocessing never looked at a `try`'s call. solc evaluates
the receiver, the options and the arguments before the call, and a revert while
evaluating them is not caught; so they are now hoisted into statements before
the `try` (`Stmt.anfHoistTryCall`). Named arguments of a high-level external
call are evaluated in the callee's parameter order, inside and outside `try`
(`Expr.reorderNamedExternalCallArgs`); they used to be hoisted in written
order. The witness replays the Forge test's transaction sequence under
fail-closed scripted responders (one per step) and compares success and the
exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace TryCallInternalArgsPinned

def importedSourceName : String := "tests/forge-harness/try-call-internal-args/src/TryCallInternalArgs.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IFeed"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "push",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }, { name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quote",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "TryHoistTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "feedAddr",
    ty := Ty.address false,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "trace",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "last",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "caught",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setFeed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "feedAddr") AssignOp.assign (Expr.ident "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_feed",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.ident "feedAddr"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_who",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "2")))), Stmt.returnValues (some (Expr.member (Expr.ident "msg") "sender"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_amt",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "3")))), Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "v") (Expr.literal (Literal.number "99"))) (Stmt.expr (Expr.call (Expr.ident "revert") [Arg.positional (Expr.literal (Literal.string "bad arg"))])) none, Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "feed",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "feedAddr"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.tryCatchReturns (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "_feed") [])]) "push") [Arg.named "who" (Expr.call (Expr.ident "_who") []), Arg.named "amount" (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")])]) [] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "last") AssignOp.assign (Expr.ident "v"))]) [CatchClause.clause none [] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "caught") AssignOp.addAssign (Expr.literal (Literal.number "1")))])], Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushNamedSwapped",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.tryCatchReturns (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "_feed") [])]) "push") [Arg.named "amount" (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")]), Arg.named "who" (Expr.call (Expr.ident "_who") [])]) [] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "last") AssignOp.assign (Expr.ident "v"))]) [CatchClause.clause none [] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "caught") AssignOp.addAssign (Expr.literal (Literal.number "1")))])], Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushPositional",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.tryCatchReturns (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "feed") [])]) "push") [Arg.positional (Expr.call (Expr.ident "_who") []), Arg.positional (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")])]) [] (Stmt.block []) [CatchClause.clause none [] (Stmt.block [])], Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quoteReturns",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.tryCatchReturns (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "_feed") [])]) "quote") [Arg.positional (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")])]) [{ name := some "r", ty := Ty.uint 256, location := none }] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "last") AssignOp.assign (Expr.ident "r"))]) [CatchClause.clause (some "Error") [{ name := none, ty := Ty.string, location := some DataLocation.memory }] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "caught") AssignOp.addAssign (Expr.literal (Literal.number "10")))]), CatchClause.clause none [] (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "caught") AssignOp.addAssign (Expr.literal (Literal.number "1")))])], Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "1000"))) (Expr.ident "last")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "stmtSwapped",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "_feed") [])]) "push") [Arg.named "amount" (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")]), Arg.named "who" (Expr.call (Expr.ident "_who") [])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "localSwapped",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "f", ty := Ty.user ({ segments := ["IFeed"] }), location := none }] (some (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.ident "feedAddr")])), Stmt.expr (Expr.call (Expr.member (Expr.ident "f") "push") [Arg.named "amount" (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")]), Arg.named "who" (Expr.call (Expr.ident "_who") [])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "selfNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.tryCatchReturns (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.call (Expr.ident "_feed") [])]) "push") [Arg.named "who" (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "this")]), Arg.named "amount" (Expr.binary BinaryOp.add (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "v")]) (Expr.literal (Literal.number "1")))]) [] (Stmt.block []) [CatchClause.clause none [] (Stmt.block [])], Stmt.returnValues (some (Expr.ident "trace"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end TryCallInternalArgsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.TryCallInternalArgs
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def errorString (text : List Nat) : List Nat :=
  sel "Error(string)" ++ w 32 ++ w text.length ++ text ++
    List.replicate ((32 - text.length % 32) % 32) 0
/-- `"no"` and `"bad arg"` as bytes. -/
private def errorNo : List Nat := errorString [0x6e, 0x6f]
private def errorBadArg : List Nat :=
  errorString [0x62, 0x61, 0x64, 0x20, 0x61, 0x72, 0x67]
private def row (target : Nat) (calldata : List Nat) (success : Bool)
    (output : List Nat) : Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.call, target := target, calldata := calldata
    value := 0, success := success, output := output }

def feedAddr : Nat := 12639745

/-- `(calldata, expected success, expected returndata, scripted external calls
    given the contract's own address)` -/
abbrev Step := List Nat × Bool × List Nat × (Nat -> List Source.LowLevelCallResult)

/-- The scripted callee is an account with code (a high-level call first
    checks the target's code size, as solc does). -/
def calleeCodes : List (Nat × List Nat) := [(feedAddr, [1])]

/-- One transaction from sender 0, value 0, under a fail-closed responder
    answering exactly `rows`. -/
def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "TryHoistTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let self := c.core.context.self
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output, rows) := step
      let r ← callStep c acc.1 calldata (rows self)
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

private def push (who amount : Nat) : List Nat := cd "push(address,uint256)" [who, amount]
private def quote (v : Nat) : List Nat := cd "quote(uint256)" [v]

/-- The Forge test's sequence. The sender is 0, so `_who()` is 0. -/
def steps : List Step :=
  [ (cd "setFeed(address)" [feedAddr], true, [], fun _ => [])
  , (cd "pushNamed(uint256)" [5], true, w 123, fun _ => [row feedAddr (push 0 5) true []])
  , (cd "pushNamedSwapped(uint256)" [6], true, w 123, fun _ => [row feedAddr (push 0 6) true []])
  , (cd "pushNamed(uint256)" [13], true, w 123, fun _ => [row feedAddr (push 0 13) false errorNo])
  , (cd "pushNamed(uint256)" [99], false, errorBadArg, fun _ => [])
  , (cd "pushPositional(uint256)" [8], true, w 23, fun _ => [row feedAddr (push 0 8) true []])
  , (cd "quoteReturns(uint256)" [9], true, w 13016, fun _ => [row feedAddr (quote 9) true (w 16)])
  , (cd "quoteReturns(uint256)" [13], true, w 13016, fun _ => [row feedAddr (quote 13) false errorNo])
  , (cd "quoteReturns(uint256)" [14], true, w 13016, fun _ => [row feedAddr (quote 14) false []])
  , (cd "stmtSwapped(uint256)" [10], true, w 123, fun _ => [row feedAddr (push 0 10) true []])
  , (cd "localSwapped(uint256)" [11], true, w 23, fun _ => [row feedAddr (push 0 11) true []])
  , (cd "selfNamed(uint256)" [3], true, w 13, fun self => [row feedAddr (push self 4) true []])
  , (cd "caught()" [], true, w 12, fun _ => [])
  , (cd "last()" [], true, w 16, fun _ => []) ]

def tryMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.TryCallInternalArgsPinned.importedSourceUnit
def tryMatch : Except TypeError Bool := tryMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.TryCallInternalArgsPinned.importedContractAccepted
#guard isOkTrue tryMatch

end SolidCore.Solidity.Witness.TryCallInternalArgs
