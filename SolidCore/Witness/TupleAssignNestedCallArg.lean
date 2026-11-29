/-
Tuple assignment to existing variables from an internal or library call whose
argument is itself an internal call, `(v, ok) = f(g(x));` (pinned by the Forge
lane `tests/forge-harness/tuple-assign-nested-call-arg`).

The internal-call tuple-assignment arm of `Stmt.lowerCore?`
(`FunctionDecl.internalTupleAssignReturnCallCore?`) lowered only call-free
arguments, so the assignment did not lower (the declaration form
`(uint v, bool ok) = f(g(x));` did). When that arm declines, the nested
argument calls are now hoisted into temps in solc's left-to-right order
(`Stmt.argPositionHoist?`, as for `return f(g(x));`) and the residual
assignment is lowered by the same arm. The witness replays the Forge test's
sequence: a using-for call advancing a memory cursor as a named argument in a
loop, observable argument order, a nested argument call, and a checked
overflow inside an argument call.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace TupleAssignNestedCallArgPinned

def importedSourceName : String := "tests/forge-harness/tuple-assign-nested-call-arg/src/TupleAssignNestedCallArg.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Ring"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "List",
    fields := [{ name := "items", ty := Ty.array (Ty.uint 32) (none) }] }), (ContractItem.structDecl
  { name := "Walk",
    fields := [{ name := "i", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "start",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := none, ty := Ty.user ({ segments := ["List"] }), location := some DataLocation.storage }],
    returns := [{ name := some "c", ty := Ty.user ({ segments := ["Walk"] }), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "i") AssignOp.assign (Expr.literal (Literal.number "0")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "more",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "l", ty := Ty.user ({ segments := ["List"] }), location := some DataLocation.storage }, { name := some "c", ty := Ty.user ({ segments := ["Walk"] }), location := some DataLocation.memory }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.lt (Expr.member (Expr.ident "c") "i") (Expr.member (Expr.member (Expr.ident "l") "items") "length")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "take",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "l", ty := Ty.user ({ segments := ["List"] }), location := some DataLocation.storage }, { name := some "c", ty := Ty.user ({ segments := ["Walk"] }), location := some DataLocation.memory }],
    returns := [{ name := some "v", ty := Ty.uint 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "v") AssignOp.assign (Expr.index (Expr.member (Expr.ident "l") "items") (Expr.member (Expr.ident "c") "i"))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "i") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Score"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "score",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "x", ty := Ty.uint 32, location := none }, { name := some "high", ty := Ty.bool, location := none }],
    returns := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "ok", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "v") AssignOp.assign (Expr.ternary (Expr.ident "high") (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.ident "x")]) (Expr.literal (Literal.number "2"))) (Expr.ident "id")) (Expr.binary BinaryOp.add (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.ident "x")]) (Expr.ident "id")))), Stmt.expr (Expr.assign (Expr.ident "ok") AssignOp.assign (Expr.binary BinaryOp.eq (Expr.binary BinaryOp.mod (Expr.ident "x") (Expr.literal (Literal.number "2"))) (Expr.literal (Literal.number "0"))))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "TupleAssignTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Ring"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Ring", "List"] })),
    global := false }), (ContractItem.stateVar
  { name := "list",
    ty := Ty.user ({ segments := ["Ring", "List"] }),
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
    name := some "push",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 32, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "list") "items") "push") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "total",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "high", ty := Ty.bool, location := none }],
    returns := [{ name := some "t", ty := Ty.uint 256, location := none }, { name := some "allOk", ty := Ty.bool, location := none }, { name := some "n", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "allOk") AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.varDecl [{ name := some "v", ty := Ty.uint 256, location := none }] none, Stmt.varDecl [{ name := some "ok", ty := Ty.bool, location := none }] none, Stmt.varDecl [{ name := some "l", ty := Ty.user ({ segments := ["Ring", "List"] }), location := some DataLocation.storage }] (some (Expr.ident "list")), Stmt.varDecl [{ name := some "c", ty := Ty.user ({ segments := ["Ring", "Walk"] }), location := some DataLocation.memory }] (some (Expr.call (Expr.member (Expr.ident "l") "start") [])), Stmt.whileLoop (Expr.call (Expr.member (Expr.ident "l") "more") [Arg.positional (Expr.ident "c")]) (Stmt.block [Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "v"), TupleItem.value (Expr.ident "ok")]) AssignOp.assign (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Score"] }))) "score") [Arg.named "id" (Expr.ident "id"), Arg.named "x" (Expr.call (Expr.member (Expr.ident "l") "take") [Arg.positional (Expr.ident "c")]), Arg.named "high" (Expr.ident "high")])), Stmt.expr (Expr.assign (Expr.ident "t") AssignOp.addAssign (Expr.ident "v")), Stmt.expr (Expr.assign (Expr.ident "n") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.ident "ok")) (Stmt.expr (Expr.assign (Expr.ident "allOk") AssignOp.assign (Expr.literal (Literal.bool false)))) none])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_tick",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "digit", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.ident "digit"))), Stmt.returnValues (some (Expr.ident "digit"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_pair",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "a") (Expr.literal (Literal.number "100"))) (Expr.ident "b")), TupleItem.value (Expr.ident "trace")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ordered",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "x"), TupleItem.value (Expr.ident "y")]) AssignOp.assign (Expr.call (Expr.ident "_pair") [Arg.positional (Expr.call (Expr.ident "_tick") [Arg.positional (Expr.literal (Literal.number "1"))]), Arg.positional (Expr.call (Expr.ident "_tick") [Arg.positional (Expr.literal (Literal.number "2"))])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "nested",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "x"), TupleItem.value (Expr.ident "y")]) AssignOp.assign (Expr.call (Expr.ident "_pair") [Arg.positional (Expr.call (Expr.ident "_tick") [Arg.positional (Expr.binary BinaryOp.add (Expr.call (Expr.ident "_tick") [Arg.positional (Expr.ident "a")]) (Expr.literal (Literal.number "1")))]), Arg.positional (Expr.literal (Literal.number "7"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "checked",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.uint 8, location := none }],
    returns := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.tuple [TupleItem.value (Expr.ident "x"), TupleItem.value (Expr.ident "y")]) AssignOp.assign (Expr.call (Expr.ident "_pair") [Arg.positional (Expr.call (Expr.ident "_narrow") [Arg.positional (Expr.ident "a")]), Arg.positional (Expr.literal (Literal.number "0"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_narrow",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "a") (Expr.literal (Literal.number "200"))))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end TupleAssignNestedCallArgPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.TupleAssignNestedCallArg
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
  let c ← CheckedProgram.contract p "TupleAssignTarget"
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
  [ (cd "total(uint32,bool)" [1, 1], true, w 0 ++ w 1 ++ w 0, [])
  , (cd "push(uint32)" [4], true, [], [])
  , (cd "push(uint32)" [7], true, [], [])
  , (cd "push(uint32)" [10], true, [], [])
  , (cd "total(uint32,bool)" [1, 1], true, w 45 ++ w 0 ++ w 3, [])
  , (cd "total(uint32,bool)" [2, 0], true, w 27 ++ w 0 ++ w 3, [])
  , (cd "ordered()" [], true, w 102 ++ w 12, [])
  , (cd "nested(uint256)" [3], true, w 407 ++ w 34, [])
  , (cd "checked(uint8)" [50], true, w 25000 ++ w 34, [])
  , (cd "checked(uint8)" [56], false, sel "Panic(uint256)" ++ w 17, [])
  , (cd "trace()" [], true, w 34, []) ]

def tupleAssignMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.TupleAssignNestedCallArgPinned.importedSourceUnit
def tupleAssignMatch : Except TypeError Bool := tupleAssignMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.TupleAssignNestedCallArgPinned.importedContractAccepted
#guard isOkTrue tupleAssignMatch

end SolidCore.Solidity.Witness.TupleAssignNestedCallArg
