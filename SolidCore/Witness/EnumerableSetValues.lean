/-
OpenZeppelin `EnumerableSet` typed `values` getters
(`AsmIdiom.memoryArrayRetype`, `docs/assembly-idioms.md`), pinned by the
Forge lane `tests/forge-harness/openzeppelin-enumerable-set-values`.

`AddressSet.values`, `UintSet.values` and `Bytes32Set.values` copy the
underlying `bytes32[]` to memory and reinterpret it with
`assembly { result := store }` right before `return result;`. The expansion
builds `result` element by element from `store`, converting each `bytes32`
back to the element type (the inverse of how the set stored it); as neither
array is used after the block, the copy and the alias cannot be told apart.
The lane uses verbatim OpenZeppelin Contracts v5.7.0 `EnumerableSet` (with the
libraries it imports, pruned to what is reached): adds, duplicate adds,
swap-and-pop removals, the maximal address and `uint256`, and a memory loop
over a returned list. The witness replays the Forge test's steps and compares
success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace EnumerableSetValuesPinned

def importedSourceName : String := "tests/forge-harness/openzeppelin-enumerable-set-values/src/EnumerableSetValues.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "EnumerableSet"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "_values", ty := Ty.array (Ty.bytesN 32) (none) }, { name := "_positions", ty := Ty.mapping (Ty.bytesN 32) (Ty.uint 256) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_add",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_contains") [Arg.positional (Expr.ident "set"), Arg.positional (Expr.ident "value")])) (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "set") "_values") "push") [Arg.positional (Expr.ident "value")]), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "_positions") (Expr.ident "value")) AssignOp.assign (Expr.member (Expr.member (Expr.ident "set") "_values") "length")), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) (some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.bool false)))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_remove",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "position", ty := Ty.uint 256, location := none }] (some (Expr.index (Expr.member (Expr.ident "set") "_positions") (Expr.ident "value"))), Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.ident "position") (Expr.literal (Literal.number "0"))) (Stmt.block [Stmt.varDecl [{ name := some "valueIndex", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.sub (Expr.ident "position") (Expr.literal (Literal.number "1")))), Stmt.varDecl [{ name := some "lastIndex", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.sub (Expr.member (Expr.member (Expr.ident "set") "_values") "length") (Expr.literal (Literal.number "1")))), Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.ident "valueIndex") (Expr.ident "lastIndex")) (Stmt.block [Stmt.varDecl [{ name := some "lastValue", ty := Ty.bytesN 32, location := none }] (some (Expr.index (Expr.member (Expr.ident "set") "_values") (Expr.ident "lastIndex"))), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "_values") (Expr.ident "valueIndex")) AssignOp.assign (Expr.ident "lastValue")), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "_positions") (Expr.ident "lastValue")) AssignOp.assign (Expr.ident "position"))]) none, Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "set") "_values") "pop") []), Stmt.expr (Expr.unary UnaryOp.delete (Expr.index (Expr.member (Expr.ident "set") "_positions") (Expr.ident "value"))), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) (some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.bool false)))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_contains",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.ne (Expr.index (Expr.member (Expr.ident "set") "_positions") (Expr.ident "value")) (Expr.literal (Literal.number "0"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_values",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.ident "set") "_values"))]) }), (ContractItem.structDecl
  { name := "Bytes32Set",
    fields := [{ name := "_inner", ty := Ty.user ({ segments := ["Set"] }) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Bytes32Set"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_add") [Arg.positional (Expr.member (Expr.ident "set") "_inner"), Arg.positional (Expr.ident "value")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "values",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Bytes32Set"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "store", ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }] (some (Expr.call (Expr.ident "_values") [Arg.positional (Expr.member (Expr.ident "set") "_inner")])), Stmt.varDecl [{ name := some "result", ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }] none, Stmt.asmIdiom (AsmIdiom.memoryArrayRetype "result" "store" (Ty.bytesN 32)), Stmt.returnValues (some (Expr.ident "result"))]) }), (ContractItem.structDecl
  { name := "Bytes4Set",
    fields := [{ name := "_inner", ty := Ty.user ({ segments := ["Set"] }) }] }), (ContractItem.structDecl
  { name := "AddressSet",
    fields := [{ name := "_inner", ty := Ty.user ({ segments := ["Set"] }) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["AddressSet"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_add") [Arg.positional (Expr.member (Expr.ident "set") "_inner"), Arg.positional (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 160)) [Arg.positional (Expr.ident "value")])])])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "remove",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["AddressSet"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_remove") [Arg.positional (Expr.member (Expr.ident "set") "_inner"), Arg.positional (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 160)) [Arg.positional (Expr.ident "value")])])])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "values",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["AddressSet"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.array (Ty.address false) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "store", ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }] (some (Expr.call (Expr.ident "_values") [Arg.positional (Expr.member (Expr.ident "set") "_inner")])), Stmt.varDecl [{ name := some "result", ty := Ty.array (Ty.address false) (none), location := some DataLocation.memory }] none, Stmt.asmIdiom (AsmIdiom.memoryArrayRetype "result" "store" (Ty.address false)), Stmt.returnValues (some (Expr.ident "result"))]) }), (ContractItem.structDecl
  { name := "UintSet",
    fields := [{ name := "_inner", ty := Ty.user ({ segments := ["Set"] }) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["UintSet"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_add") [Arg.positional (Expr.member (Expr.ident "set") "_inner"), Arg.positional (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "remove",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["UintSet"] }), location := some DataLocation.storage }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_remove") [Arg.positional (Expr.member (Expr.ident "set") "_inner"), Arg.positional (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "values",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["UintSet"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "store", ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }] (some (Expr.call (Expr.ident "_values") [Arg.positional (Expr.member (Expr.ident "set") "_inner")])), Stmt.varDecl [{ name := some "result", ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.memory }] none, Stmt.asmIdiom (AsmIdiom.memoryArrayRetype "result" "store" (Ty.uint 256)), Stmt.returnValues (some (Expr.ident "result"))]) }), (ContractItem.structDecl
  { name := "StringSet",
    fields := [{ name := "_values", ty := Ty.array (Ty.string) (none) }, { name := "_positions", ty := Ty.mapping (Ty.string) (Ty.uint 256) }] }), (ContractItem.structDecl
  { name := "BytesSet",
    fields := [{ name := "_values", ty := Ty.array (Ty.bytes) (none) }, { name := "_positions", ty := Ty.mapping (Ty.bytes) (Ty.uint 256) }] })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "MemberRegistry"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["EnumerableSet"] },
    functions := [],
    target := some (Ty.user ({ segments := ["EnumerableSet", "AddressSet"] })),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["EnumerableSet"] },
    functions := [],
    target := some (Ty.user ({ segments := ["EnumerableSet", "UintSet"] })),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["EnumerableSet"] },
    functions := [],
    target := some (Ty.user ({ segments := ["EnumerableSet", "Bytes32Set"] })),
    global := false }), (ContractItem.stateVar
  { name := "members",
    ty := Ty.user ({ segments := ["EnumerableSet", "AddressSet"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "ids",
    ty := Ty.user ({ segments := ["EnumerableSet", "UintSet"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "tags",
    ty := Ty.user ({ segments := ["EnumerableSet", "Bytes32Set"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addMember",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "members") "add") [Arg.positional (Expr.ident "a")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "removeMember",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "members") "remove") [Arg.positional (Expr.ident "a")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "memberList",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.array (Ty.address false) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "members") "values") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addId",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "ids") "add") [Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "removeId",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "ids") "remove") [Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "idList",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "ids") "values") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addTag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "tag", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "tags") "add") [Arg.positional (Expr.ident "tag")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tagList",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.array (Ty.bytesN 32) (none), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "tags") "values") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "memberSum",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := some "total", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "list", ty := Ty.array (Ty.address false) (none), location := some DataLocation.memory }] (some (Expr.call (Expr.member (Expr.ident "members") "values") [])), Stmt.forLoop (some (Stmt.varDecl [{ name := some "i", ty := Ty.uint 256, location := none }] (some (Expr.literal (Literal.number "0"))))) (some (Expr.binary BinaryOp.lt (Expr.ident "i") (Expr.member (Expr.ident "list") "length"))) (some (Expr.unary UnaryOp.postIncrement (Expr.ident "i"))) (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "total") AssignOp.addAssign (Expr.call (Expr.typeName (Ty.uint 160)) [Arg.positional (Expr.index (Expr.ident "list") (Expr.ident "i"))]))])]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end EnumerableSetValuesPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.EnumerableSetValues
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

/-- Accounts with code seen by the contract (a high-level call checks the
    target's code size first, as solc does). -/
def calleeCodes : List (Nat × List Nat) := []

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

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
  let c ← CheckedProgram.contract p "MemberRegistry"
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

def steps : List Step :=
  [ (cd "memberList()" [], true, (w 32 ++ w 0), [])
  , (cd "addMember(address)" [161], true, (w 1), [])
  , (cd "addMember(address)" [178], true, (w 1), [])
  , (cd "addMember(address)" [161], true, (w 0), [])
  , (cd "addMember(address)" [1461501637330902918203684832716283019655932542975], true, (w 1), [])
  , (cd "addMember(address)" [195], true, (w 1), [])
  , (cd "memberList()" [], true, (w 32 ++ w 4 ++ w 161 ++ w 178 ++ w 1461501637330902918203684832716283019655932542975 ++ w 195), [])
  , (cd "memberSum()" [], true, (w 1461501637330902918203684832716283019655932543509), [])
  , (cd "removeMember(address)" [161], true, (w 1), [])
  , (cd "memberList()" [], true, (w 32 ++ w 3 ++ w 195 ++ w 178 ++ w 1461501637330902918203684832716283019655932542975), [])
  , (cd "removeMember(address)" [161], true, (w 0), [])
  , (cd "memberList()" [], true, (w 32 ++ w 3 ++ w 195 ++ w 178 ++ w 1461501637330902918203684832716283019655932542975), [])
  , (cd "removeMember(address)" [195], true, (w 1), [])
  , (cd "memberList()" [], true, (w 32 ++ w 2 ++ w 1461501637330902918203684832716283019655932542975 ++ w 178), [])
  , (cd "memberSum()" [], true, (w 1461501637330902918203684832716283019655932543153), [])
  , (cd "addId(uint256)" [7], true, (w 1), [])
  , (cd "addId(uint256)" [0], true, (w 1), [])
  , (cd "addId(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 1), [])
  , (cd "addId(uint256)" [7], true, (w 0), [])
  , (cd "addId(uint256)" [42], true, (w 1), [])
  , (cd "idList()" [], true, (w 32 ++ w 4 ++ w 7 ++ w 0 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 42), [])
  , (cd "removeId(uint256)" [0], true, (w 1), [])
  , (cd "idList()" [], true, (w 32 ++ w 3 ++ w 7 ++ w 42 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "addTag(bytes32)" [100719116927691798707895874029850069994745719541394658707722161504685790330880], true, (w 1), [])
  , (cd "addTag(bytes32)" [1], true, (w 1), [])
  , (cd "addTag(bytes32)" [100719116927691798707895874029850069994745719541394658707722161504685790330880], true, (w 0), [])
  , (cd "tagList()" [], true, (w 32 ++ w 2 ++ w 100719116927691798707895874029850069994745719541394658707722161504685790330880 ++ w 1), []) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.EnumerableSetValuesPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.EnumerableSetValuesPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.EnumerableSetValues

