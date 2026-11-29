/-
A storage pointer declared from a path rooted at another storage-pointer
local whose mapping key is an internal call,
`Entry storage e = $.entries[_key()];` (pinned by the Forge lane
`tests/forge-harness/storage-pointer-call-key-path`).

Such a declaration lowered, but wrongly: writes through `e` reverted with
`Panic(0)`. The call-free form re-points the new pointer from the local
(`storageAliasDeclFromRefPathCore?`); with a call in the key, the
declaration's call-hoisting fallback (`storageVarDeclArgPositionHoistPieces?`)
re-lowered the residual path only with the state-rooted helper, which rejects
a local root, so a later generic arm bound `e` to nothing and assigned it a
value. The fallback now re-lowers the residual path rooted at a pointer local
the same way as the call-free form. The witness replays the Forge test's
sequence: field writes and named-argument read-modify-writes through the
pointer (with a checked underflow), a nested mapping written through it with
an internal-call key, and an array element through a pointer local with an
internal-call index (with an out-of-range Panic).
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace StoragePointerCallKeyPathPinned

def importedSourceName : String := "tests/forge-harness/storage-pointer-call-key-path/src/StoragePointerCallKeyPath.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "PointerCallKeyTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Entry",
    fields := [{ name := "a", ty := Ty.uint 104 }, { name := "b", ty := Ty.uint 104 }, { name := "inner", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) }] }), (ContractItem.structDecl
  { name := "Layout",
    fields := [{ name := "head", ty := Ty.uint 256 }, { name := "entries", ty := Ty.mapping (Ty.address false) (Ty.user ({ segments := ["Entry"] })) }, { name := "list", ty := Ty.array (Ty.uint 256) (none) }] }), (ContractItem.stateVar
  { name := "SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x5d1f3a2b4c6e8f0a1b3c5d7e9f2a4b6c8d0e1f3a5b7c9d2e4f6a8b0c1d3e5f00")) }), (ContractItem.stateVar
  { name := "trace",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_layout",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 42120268645866939970829257163830508885626986518805691652634552217740498591488)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_key",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.ident "msg") "sender"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_idx",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.ident "i"))), Stmt.returnValues (some (Expr.ident "i"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_shift",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 104, location := none }, { name := some "d", ty := Ty.int 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.lt (Expr.ident "d") (Expr.literal (Literal.number "0"))) (Stmt.returnValues (some (Expr.binary BinaryOp.sub (Expr.ident "x") (Expr.call (Expr.typeName (Ty.uint 104)) [Arg.positional (Expr.unary UnaryOp.neg (Expr.ident "d"))])))) none, Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "x") (Expr.call (Expr.typeName (Ty.uint 104)) [Arg.positional (Expr.ident "d")])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setA",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.ident "$") "entries") (Expr.call (Expr.ident "_key") []))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "a") AssignOp.assign (Expr.ident "v")), Stmt.returnValues (some (Expr.member (Expr.index (Expr.member (Expr.ident "$") "entries") (Expr.member (Expr.ident "msg") "sender")) "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "adjust",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "da", ty := Ty.int 104, location := none }, { name := some "db", ty := Ty.int 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }, { name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.ident "$") "entries") (Expr.call (Expr.ident "_key") []))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "a") AssignOp.assign (Expr.call (Expr.ident "_shift") [Arg.named "x" (Expr.member (Expr.ident "e") "a"), Arg.named "d" (Expr.ident "da")])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "b") AssignOp.assign (Expr.call (Expr.ident "_shift") [Arg.named "x" (Expr.member (Expr.ident "e") "b"), Arg.named "d" (Expr.ident "db")])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "e") "a"), TupleItem.value (Expr.member (Expr.ident "e") "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setInner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.ident "$") "entries") (Expr.call (Expr.ident "_key") []))), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "e") "inner") (Expr.call (Expr.ident "_idx") [Arg.positional (Expr.ident "k")])) AssignOp.assign (Expr.ident "v")), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.index (Expr.member (Expr.ident "e") "inner") (Expr.ident "k")), TupleItem.value (Expr.ident "trace")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "push",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "$") "list") "push") [Arg.positional (Expr.ident "v")]), Stmt.returnValues (some (Expr.member (Expr.member (Expr.ident "$") "list") "length"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "by", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.varDecl [{ name := some "l", ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.storage }] (some (Expr.member (Expr.ident "$") "list")), Stmt.expr (Expr.assign (Expr.index (Expr.ident "l") (Expr.call (Expr.ident "_idx") [Arg.positional (Expr.ident "i")])) AssignOp.addAssign (Expr.ident "by")), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.index (Expr.ident "l") (Expr.ident "i")), TupleItem.value (Expr.ident "trace")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "read",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 104, location := none }, { name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["Layout"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_layout") [])), Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.ident "$") "entries") (Expr.member (Expr.ident "msg") "sender"))), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "e") "a"), TupleItem.value (Expr.member (Expr.ident "e") "b")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl0

def importedContracts : List ContractDecl :=
  [importedContractDecl0]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end StoragePointerCallKeyPathPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.StoragePointerCallKeyPath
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
  let c ← CheckedProgram.contract p "PointerCallKeyTarget"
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
  let big := 5 * 10 ^ 27
  let one := 10 ^ 27
  let neg (n : Nat) : Nat := 2 ^ 256 - n
  [ (cd "setA(uint104)" [7], true, w 7, [])
  , (cd "adjust(int104,int104)" [big, one], true, w (big + 7) ++ w one, [])
  , (cd "adjust(int104,int104)" [neg 5, 3], true, w (big + 2) ++ w (one + 3), [])
  , (cd "adjust(int104,int104)" [0, neg (2 * one)], false, sel "Panic(uint256)" ++ w 17, [])
  , (cd "setInner(uint256,uint256)" [4, 99], true, w 99 ++ w 4, [])
  , (cd "push(uint256)" [10], true, w 1, [])
  , (cd "push(uint256)" [20], true, w 2, [])
  , (cd "bumpAt(uint256,uint256)" [1, 5], true, w 25 ++ w 1, [])
  , (cd "bumpAt(uint256,uint256)" [2, 5], false, sel "Panic(uint256)" ++ w 50, [])
  , (cd "read()" [], true, w (big + 2) ++ w (one + 3), []) ]

def pointerCallKeyMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.StoragePointerCallKeyPathPinned.importedSourceUnit
def pointerCallKeyMatch : Except TypeError Bool := pointerCallKeyMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.StoragePointerCallKeyPathPinned.importedContractAccepted
#guard isOkTrue pointerCallKeyMatch

end SolidCore.Solidity.Witness.StoragePointerCallKeyPath
