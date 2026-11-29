/-
Tuple returns with a high-level external call as a component (pinned by the
Forge lane `tests/forge-harness/tuple-return-external-call`).

`return (q.v(), x);` did not lower: the dedicated tuple-return lowering hoists
internal calls only. Each component is now hoisted in source order, and every
component before the last one that hoists a call is materialised into a value
temp right after its own prelude (a literal or a plain local stays in place),
so solc's left-to-right component evaluation is kept: a checked operation in
an earlier component reverts before a later call, a state read happens before
a later call or internal write, and two calls run in source order. The witness
replays the Forge test's sequences under fail-closed responders answering
exactly the calls solc makes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace TupleReturnExternalCallPinned

def importedSourceName : String := "tests/forge-harness/tuple-return-external-call/src/TupleReturnExternalCall.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IFeed"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "value",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quote",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flag",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pull",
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
  name := "TupleCallTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "feed",
    ty := Ty.user ({ segments := ["IFeed"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "counter",
    ty := Ty.uint 256,
    visibility := some Visibility.private_,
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
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "feed") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IFeed"] }))) [Arg.positional (Expr.ident "a")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "first",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "value") []), TupleItem.value (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "feed")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "withLiteral",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "value") []), TupleItem.value (Expr.literal (Literal.number "4"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "localReceiver",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IFeed"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "h", ty := Ty.user ({ segments := ["IFeed"] }), location := none }] (some (Expr.ident "g")), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "h") "value") []), TupleItem.value (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "h")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "named",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "f", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.literal (Literal.number "3"))]), TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "flag") [])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "stateFirst",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "counter"), TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "x")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "checkedFirst",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.sub (Expr.ident "a") (Expr.ident "b")), TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "a")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "twoCalls",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "a")]), TupleItem.value (Expr.binary BinaryOp.add (Expr.ident "a") (Expr.ident "b")), TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "b")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_bump",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "counter") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "counter"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpThenCall",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.ident "_bump") []), TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "counter")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "callThenBump",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "counter")]), TupleItem.value (Expr.call (Expr.ident "_bump") [])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "stateful",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "pull") []), TupleItem.value (Expr.ident "counter")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_inner",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.ident "feed") "quote") [Arg.positional (Expr.ident "x")]), TupleItem.value (Expr.ident "x")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaInternal",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "a"), TupleItem.value (Expr.ident "b")]) AssignOp.assign (Expr.call (Expr.ident "_inner") [Arg.positional (Expr.ident "x")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end TupleReturnExternalCallPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.TupleReturnExternalCall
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

/-- The scripted feed. -/
def feed : Nat := 12648430

private def view (calldata output : List Nat) : Source.LowLevelCallResult :=
  row Source.LowLevelCallKind.staticcall feed calldata 0 true output
private def viewFails (calldata output : List Nat) : Source.LowLevelCallResult :=
  row Source.LowLevelCallKind.staticcall feed calldata 0 false output
private def tooLarge (x : Nat) : List Nat := sel "TooLarge(uint256)" ++ w x
private def panic11 : List Nat := sel "Panic(uint256)" ++ w 0x11

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

/-- The scripted callee is an account with code (a high-level call first
    checks the target's code size, as solc does). -/
def calleeCodes : List (Nat × List Nat) := [(feed, [1])]

/-- One transaction from the contract's own address, sender 0, value 0, under a
    fail-closed responder answering exactly `rows`. -/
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
  let c ← CheckedProgram.contract p "TupleCallTarget"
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

def shapeSteps : List Step :=
  [ (cd "setFeed(address)" [feed], true, [], [])
  , (cd "first()" [], true, w 5 ++ w feed, [view (sel "value()") (w 5)])
  , (cd "withLiteral()" [], true, w 5 ++ w 4, [view (sel "value()") (w 5)])
  , (cd "localReceiver(address)" [feed], true, w 5 ++ w feed, [view (sel "value()") (w 5)])
  , (cd "named()" [], true, w 30 ++ w 1,
      [view (cd "quote(uint256)" [3]) (w 30), view (sel "flag()") (w 1)])
  , (cd "stateFirst(uint256)" [7], true, w 0 ++ w 70, [view (cd "quote(uint256)" [7]) (w 70)])
  , (cd "viaInternal(uint256)" [9], true, w 90 ++ w 9, [view (cd "quote(uint256)" [9]) (w 90)])
  , (cd "viaInternal(uint256)" [100], false, tooLarge 100,
      [viewFails (cd "quote(uint256)" [100]) (tooLarge 100)]) ]

def orderSteps : List Step :=
  [ (cd "setFeed(address)" [feed], true, [], [])
  , (cd "checkedFirst(uint256,uint256)" [150, 1], false, tooLarge 150,
      [viewFails (cd "quote(uint256)" [150]) (tooLarge 150)])
    -- the subtraction panics before the call: no call is scripted
  , (cd "checkedFirst(uint256,uint256)" [150, 151], false, panic11, [])
  , (cd "checkedFirst(uint256,uint256)" [8, 3], true, w 5 ++ w 80,
      [view (cd "quote(uint256)" [8]) (w 80)])
  , (cd "twoCalls(uint256,uint256)" [2, 3], true, w 20 ++ w 5 ++ w 30,
      [view (cd "quote(uint256)" [2]) (w 20), view (cd "quote(uint256)" [3]) (w 30)])
    -- only the first call is scripted: it reverts and its error is the result
  , (cd "twoCalls(uint256,uint256)" [101, 102], false, tooLarge 101,
      [viewFails (cd "quote(uint256)" [101]) (tooLarge 101)])
  , (cd "twoCalls(uint256,uint256)" [1, 2 ^ 256 - 1], false, panic11,
      [view (cd "quote(uint256)" [1]) (w 10)])
  , (cd "bumpThenCall()" [], true, w 1 ++ w 10, [view (cd "quote(uint256)" [1]) (w 10)])
  , (cd "callThenBump()" [], true, w 10 ++ w 2, [view (cd "quote(uint256)" [1]) (w 10)])
  , (cd "stateFirst(uint256)" [4], true, w 2 ++ w 40, [view (cd "quote(uint256)" [4]) (w 40)])
  , (cd "stateful()" [], true, w 71 ++ w 2,
      [row Source.LowLevelCallKind.call feed (sel "pull()") 0 true (w 71)])
  , (cd "stateful()" [], true, w 72 ++ w 2,
      [row Source.LowLevelCallKind.call feed (sel "pull()") 0 true (w 72)]) ]

def shapeMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source shapeSteps
def orderMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source orderSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.TupleReturnExternalCallPinned.importedSourceUnit
def shapeMatch : Except TypeError Bool := shapeMatchOn pinnedSource
def orderMatch : Except TypeError Bool := orderMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.TupleReturnExternalCallPinned.importedContractAccepted
#guard isOkTrue shapeMatch
#guard isOkTrue orderMatch

end SolidCore.Solidity.Witness.TupleReturnExternalCall
