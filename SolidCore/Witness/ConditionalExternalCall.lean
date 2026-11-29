/-
Conditionals with external calls in their branches (pinned by the Forge lane
`tests/forge-harness/conditional-external-call`).

`c ? q.a() : q.b()` failed to lower: the ANF hoister moves each branch's call
into a branch-local prelude, but then needs the conditional's type and the
surface typer cannot type an external call, so it kept the unhoisted form. The
type is now taken from the hoisted branch temps. A tuple form
`(p, ok) = c ? q.pa() : q.pb();` (multi-value calls are not hoisted) is
rewritten to `if (c) (p, ok) = q.pa(); else (p, ok) = q.pb();`, a declaration
`(uint p, bool ok) = c ? ... : ...;` to zero-initialised declarations plus the
same `if`. Only the taken branch's call runs: the witness replays the Forge
test's sequences under fail-closed responders answering exactly that call.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ConditionalExternalCallPinned

def importedSourceName : String := "tests/forge-harness/conditional-external-call/src/ConditionalExternalCall.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IQuotes"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "a",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "b",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pa",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pb",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bump",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ConditionalCallTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "q",
    ty := Ty.user ({ segments := ["IQuotes"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "qAddr",
    ty := Ty.address false,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setQuotes",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "q") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IQuotes"] }))) [Arg.positional (Expr.ident "a")])), Stmt.expr (Expr.assign (Expr.ident "qAddr") AssignOp.assign (Expr.ident "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pick",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.call (Expr.member (Expr.ident "q") "b") [])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickLocal",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.literal (Literal.number "100"))) (Stmt.block [Stmt.varDecl [{ name := some "x", ty := Ty.user ({ segments := ["IQuotes"] }), location := none }] (some (Expr.call (Expr.typeName (Ty.user ({ segments := ["IQuotes"] }))) [Arg.positional (Expr.ident "qAddr")])), Stmt.returnValues (some (Expr.ternary (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.literal (Literal.number "200"))) (Expr.call (Expr.member (Expr.ident "x") "a") []) (Expr.call (Expr.member (Expr.ident "x") "b") [])))]) none, Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickSum",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "v") (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.call (Expr.member (Expr.ident "q") "b") []))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickAssign",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := some "r", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "r") AssignOp.assign (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.call (Expr.member (Expr.ident "q") "b") [])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickDecl",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.call (Expr.member (Expr.ident "q") "b") []))), Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "r") (Expr.literal (Literal.number "2"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickMixed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.ident "v")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickNested",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.literal (Literal.number "10"))) (Expr.ternary (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.literal (Literal.number "20"))) (Expr.call (Expr.member (Expr.ident "q") "a") []) (Expr.call (Expr.member (Expr.ident "q") "b") [])) (Expr.ident "v")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_pair",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "l", ty := Ty.bool, location := none }],
    returns := [{ name := some "p", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "p"), TupleItem.value (Expr.ident "ok")]) AssignOp.assign (Expr.ternary (Expr.ident "l") (Expr.call (Expr.member (Expr.ident "q") "pa") []) (Expr.call (Expr.member (Expr.ident "q") "pb") [])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickTuple",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_pair") [Arg.positional (Expr.ident "c")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickTupleDecl",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "p", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }] (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "pa") []) (Expr.call (Expr.member (Expr.ident "q") "pb") []))), Stmt.returnValues (some (Expr.ternary (Expr.ident "ok") (Expr.ident "p") (Expr.literal (Literal.number "0"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickTupleHole",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "p", ty := Ty.uint 256, location := none }, { name := none, ty := none, location := none }] (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "pa") []) (Expr.call (Expr.member (Expr.ident "q") "pb") []))), Stmt.returnValues (some (Expr.ident "p"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickState",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "c", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.ident "c") (Expr.call (Expr.member (Expr.ident "q") "bump") []) (Expr.literal (Literal.number "0"))))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ConditionalExternalCallPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ConditionalExternalCall
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (kind : Source.LowLevelCallKind) (target : Nat) (calldata : List Nat)
    (value : Nat) (success : Bool) (output : List Nat) : Source.LowLevelCallResult :=
  { kind := kind, target := target, calldata := calldata, value := value
    success := success, output := output }

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

/-- The scripted callees are accounts with code (a high-level call first
    checks the target's code size, as solc does). -/
def calleeCodes : List (Nat × List Nat) := [(12648430, [1])]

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
  let c ← CheckedProgram.contract p "ConditionalCallTarget"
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

def scalarSteps : List Step :=
  [ (cd "setQuotes(address)" [12648430], true, [], [])
  , (cd "pick(bool)" [1], true, w 11, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pick(bool)" [0], true, w 22, [row Source.LowLevelCallKind.staticcall 12648430 (sel "b()") 0 true (w 22)])
  , (cd "pickLocal(uint256)" [250], true, w 11, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pickLocal(uint256)" [150], true, w 22, [row Source.LowLevelCallKind.staticcall 12648430 (sel "b()") 0 true (w 22)])
  , (cd "pickLocal(uint256)" [50], true, w 50, [])
  , (cd "pickSum(bool,uint256)" [1, 5], true, w 16, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pickSum(bool,uint256)" [0, 5], true, w 27, [row Source.LowLevelCallKind.staticcall 12648430 (sel "b()") 0 true (w 22)])
  , (cd "pickAssign(bool)" [0], true, w 22, [row Source.LowLevelCallKind.staticcall 12648430 (sel "b()") 0 true (w 22)])
  , (cd "pickDecl(bool)" [1], true, w 22, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pickMixed(bool,uint256)" [1, 9], true, w 11, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pickMixed(bool,uint256)" [0, 9], true, w 9, [])
  , (cd "pickNested(uint256)" [25], true, w 11, [row Source.LowLevelCallKind.staticcall 12648430 (sel "a()") 0 true (w 11)])
  , (cd "pickNested(uint256)" [15], true, w 22, [row Source.LowLevelCallKind.staticcall 12648430 (sel "b()") 0 true (w 22)])
  , (cd "pickNested(uint256)" [5], true, w 5, []) ]

def tupleSteps : List Step :=
  [ (cd "setQuotes(address)" [12648430], true, [], [])
  , (cd "pickTuple(bool)" [1], true, w 33 ++ w 1, [row Source.LowLevelCallKind.staticcall 12648430 (sel "pa()") 0 true (w 33 ++ w 1)])
  , (cd "pickTuple(bool)" [0], true, w 44 ++ w 0, [row Source.LowLevelCallKind.staticcall 12648430 (sel "pb()") 0 true (w 44 ++ w 0)])
  , (cd "pickTupleDecl(bool)" [1], true, w 33, [row Source.LowLevelCallKind.staticcall 12648430 (sel "pa()") 0 true (w 33 ++ w 1)])
  , (cd "pickTupleDecl(bool)" [0], true, w 0, [row Source.LowLevelCallKind.staticcall 12648430 (sel "pb()") 0 true (w 44 ++ w 0)])
  , (cd "pickTupleHole(bool)" [0], true, w 44, [row Source.LowLevelCallKind.staticcall 12648430 (sel "pb()") 0 true (w 44 ++ w 0)])
  , (cd "pickState(bool)" [0], true, w 0, [])
  , (cd "pickState(bool)" [1], true, w 1, [row Source.LowLevelCallKind.call 12648430 (sel "bump()") 0 true (w 1)])
  , (cd "pickState(bool)" [1], true, w 2, [row Source.LowLevelCallKind.call 12648430 (sel "bump()") 0 true (w 2)]) ]

def scalarMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source scalarSteps
def tupleMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source tupleSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ConditionalExternalCallPinned.importedSourceUnit
def scalarMatch : Except TypeError Bool := scalarMatchOn pinnedSource
def tupleMatch : Except TypeError Bool := tupleMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ConditionalExternalCallPinned.importedContractAccepted
#guard isOkTrue scalarMatch
#guard isOkTrue tupleMatch

end SolidCore.Solidity.Witness.ConditionalExternalCall
