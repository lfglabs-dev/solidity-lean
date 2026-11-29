/-
`return c ? f(..) : g(..);` where both branches are calls returning several
values (pinned by the Forge lane `tests/forge-harness/return-conditional-tuple-call`).

The conditional-return arm of `Stmt.lowerCore?` lowered each branch only as a
plain value (`returnValuesCoreWithReturnTys?`), so a branch that is an
internal or external call returning a tuple did not lower, and the whole
contract was rejected. A branch that is not a plain value is now lowered as
its own `return branch;` statement under the condition (`if (c) return f(..);
else return g(..);`), which is how solc evaluates it: the condition once,
then only the chosen branch. The witness replays the Forge test's sequence
under scripted responders for the external calls.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ReturnConditionalTupleCallPinned

def importedSourceName : String := "tests/forge-harness/return-conditional-tuple-call/src/ReturnConditionalTupleCall.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IPricer"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "high",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "low",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "o", ty := Ty.address false, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Quote"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "pick",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "p", ty := Ty.user ({ segments := ["IPricer"] }), location := none }, { name := some "x", ty := Ty.uint 32, location := none }, { name := some "o", ty := Ty.address false, location := none }, { name := some "hi", ty := Ty.bool, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.ident "hi") (Expr.call (Expr.member (Expr.ident "p") "high") [Arg.named "x" (Expr.ident "x"), Arg.named "o" (Expr.ident "o")]) (Expr.call (Expr.member (Expr.ident "p") "low") [Arg.named "o" (Expr.ident "o"), Arg.named "x" (Expr.ident "x")])))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ConditionalTupleTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "bumps",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pick",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "p", ty := Ty.user ({ segments := ["IPricer"] }), location := none }, { name := some "x", ty := Ty.uint 32, location := none }, { name := some "o", ty := Ty.address false, location := none }, { name := some "hi", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Quote"] }))) "pick") [Arg.positional (Expr.ident "p"), Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "o"), Arg.positional (Expr.ident "hi")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_a",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.add (Expr.ident "x") (Expr.literal (Literal.number "1"))), TupleItem.value (Expr.literal (Literal.bool true))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_b",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "bumps") AssignOp.addAssign (Expr.literal (Literal.number "10"))), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.mul (Expr.ident "x") (Expr.literal (Literal.number "3"))), TupleItem.value (Expr.literal (Literal.bool false))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_c",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.sub (Expr.ident "x") (Expr.literal (Literal.number "1"))), TupleItem.value (Expr.binary BinaryOp.eq (Expr.binary BinaryOp.mod (Expr.ident "x") (Expr.literal (Literal.number "2"))) (Expr.literal (Literal.number "0")))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_bump",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "bumps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.binary BinaryOp.gt (Expr.ident "x") (Expr.literal (Literal.number "5"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "internalPick",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "first", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.ident "first") (Expr.call (Expr.ident "_a") [Arg.positional (Expr.ident "x")]) (Expr.call (Expr.ident "_b") [Arg.positional (Expr.ident "x")])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "nestedPick",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.binary BinaryOp.eq (Expr.ident "k") (Expr.literal (Literal.number "0"))) (Expr.call (Expr.ident "_a") [Arg.positional (Expr.ident "x")]) (Expr.ternary (Expr.binary BinaryOp.eq (Expr.ident "k") (Expr.literal (Literal.number "1"))) (Expr.call (Expr.ident "_b") [Arg.positional (Expr.ident "x")]) (Expr.call (Expr.ident "_c") [Arg.positional (Expr.ident "x")]))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpPick",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }] (some (Expr.call (Expr.ident "_pickByBump") [Arg.positional (Expr.ident "x")])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "v"), TupleItem.value (Expr.ident "ok"), TupleItem.value (Expr.ident "bumps")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_pickByBump",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ternary (Expr.call (Expr.ident "_bump") [Arg.positional (Expr.ident "x")]) (Expr.call (Expr.ident "_b") [Arg.positional (Expr.ident "x")]) (Expr.call (Expr.ident "_a") [Arg.positional (Expr.ident "x")])))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ReturnConditionalTupleCallPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ReturnConditionalTupleCall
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

def pricerAddr : Nat := 12648430
def calleeCodes : List (Nat × List Nat) := [(pricerAddr, [1])]
private def owner : Nat := 64
private def high (x : Nat) : List Nat := cd "high(uint256,address)" [x, owner]
private def low (x : Nat) : List Nat := cd "low(uint256,address)" [x, owner]
private def pick (x hi : Nat) : List Nat :=
  cd "pick(address,uint32,address,bool)" [pricerAddr, x, owner, hi]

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
  let c ← CheckedProgram.contract p "ConditionalTupleTarget"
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
  [ (pick 5 1, true, w 74 ++ w 1, [row view pricerAddr (high 5) true (w 74 ++ w 1)])
  , (pick 5 0, true, w 70 ++ w 0, [row view pricerAddr (low 5) true (w 70 ++ w 0)])
  , (pick 13 1, false, sel "Unpriced(uint256)" ++ w 13,
      [row view pricerAddr (high 13) false (sel "Unpriced(uint256)" ++ w 13)])
  , (pick 13 0, true, w 78 ++ w 0, [row view pricerAddr (low 13) true (w 78 ++ w 0)])
  , (cd "internalPick(uint256,bool)" [7, 1], true, w 8 ++ w 1, [])
  , (cd "internalPick(uint256,bool)" [7, 0], true, w 21 ++ w 0, [])
  , (cd "bumps()" [], true, w 10, [])
  , (cd "nestedPick(uint256,uint8)" [4, 0], true, w 5 ++ w 1, [])
  , (cd "nestedPick(uint256,uint8)" [4, 1], true, w 12 ++ w 0, [])
  , (cd "nestedPick(uint256,uint8)" [4, 2], true, w 3 ++ w 1, [])
  , (cd "nestedPick(uint256,uint8)" [0, 2], false, sel "Panic(uint256)" ++ w 17, [])
  , (cd "bumpPick(uint256)" [9], true, w 27 ++ w 0 ++ w 31, [])
  , (cd "bumpPick(uint256)" [2], true, w 3 ++ w 1 ++ w 32, []) ]

def conditionalTupleMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ReturnConditionalTupleCallPinned.importedSourceUnit
def conditionalTupleMatch : Except TypeError Bool := conditionalTupleMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ReturnConditionalTupleCallPinned.importedContractAccepted
#guard isOkTrue conditionalTupleMatch

end SolidCore.Solidity.Witness.ReturnConditionalTupleCall
