/-
An internal call whose storage-pointer argument is followed by an argument
that is an internal call (pinned by the Forge lane
`tests/forge-harness/internal-call-storage-arg-capture`).

`_find(set, _count(w))` failed to lower. When a later argument has a hoisted
prelude, `Args.anfHoist` captures each earlier argument into a temp so that it
is evaluated first; a reference argument got a `memory` temp, i.e. a COPY:
impossible for a struct holding a mapping, and for a copyable struct the callee
would write to the copy instead of storage. A reference argument rooted at a
state variable is now captured as a `storage` temp, and a bare local reference
is left in place (a later call cannot re-point the caller's local). The witness
replays the Forge test's sequence (write-through via state, indexed, local and
mapping arguments; evaluation order pinned through a trace).
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace InternalCallStorageArgCapturePinned

def importedSourceName : String := "tests/forge-harness/internal-call-storage-arg-capture/src/InternalCallStorageArgCapture.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "SetLib"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "data", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) }, { name := "size", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_count",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [{ name := some "header", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.bitAnd (Expr.ident "header") (Expr.literal (Literal.number "0xff"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_find",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [{ name := some "self", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "to", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.forLoop (some (Stmt.varDecl [{ name := some "i", ty := Ty.uint 256, location := none }] (some (Expr.literal (Literal.number "0"))))) (some (Expr.binary BinaryOp.lt (Expr.ident "i") (Expr.ident "to"))) (some (Expr.unary UnaryOp.preIncrement (Expr.ident "i"))) (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.index (Expr.member (Expr.ident "self") "data") (Expr.ident "i")) (Expr.ident "id")) (Stmt.returnValues (some (Expr.ident "i"))) none]), Stmt.returnValues (some (Expr.member (Expr.typeName (Ty.uint 256)) "max"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "contains",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "self", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "header", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.ne (Expr.call (Expr.ident "_find") [Arg.named "self" (Expr.ident "self"), Arg.named "to" (Expr.call (Expr.ident "_count") [Arg.named "header" (Expr.ident "header")]), Arg.named "id" (Expr.ident "id")]) (Expr.member (Expr.typeName (Ty.uint 256)) "max")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "self", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "self") "data") (Expr.member (Expr.ident "self") "size")) AssignOp.assign (Expr.ident "id")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "self") "size") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "StorageArgTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["SetLib"] },
    functions := [],
    target := some (Ty.user ({ segments := ["SetLib", "Set"] })),
    global := false }), (ContractItem.structDecl
  { name := "Item",
    fields := [{ name := "amount", ty := Ty.uint 256 }, { name := "hits", ty := Ty.uint 256 }] }), (ContractItem.stateVar
  { name := "set",
    ty := Ty.user ({ segments := ["SetLib", "Set"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "items",
    ty := Ty.array (Ty.user ({ segments := ["Item"] })) (none),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "balances",
    ty := Ty.mapping (Ty.address false) (Ty.uint 256),
    visibility := some Visibility.internal_,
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
    name := some "_next",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "2")))), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_idx",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_bump",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "it", ty := Ty.user ({ segments := ["Item"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "it") "amount") AssignOp.addAssign (Expr.ident "v")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "it") "hits") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_put",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "m", ty := Ty.mapping (Ty.address false) (Ty.uint 256), location := some DataLocation.storage }, { name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "m") (Expr.ident "k")) AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setup",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "set") "add") [Arg.positional (Expr.literal (Literal.number "5"))]), Stmt.expr (Expr.call (Expr.member (Expr.ident "set") "add") [Arg.positional (Expr.literal (Literal.number "9"))]), Stmt.expr (Expr.call (Expr.member (Expr.ident "items") "push") [Arg.positional (Expr.call (Expr.typeName (Ty.user ({ segments := ["Item"] }))) [Arg.positional (Expr.literal (Literal.number "1")), Arg.positional (Expr.literal (Literal.number "0"))])]), Stmt.expr (Expr.call (Expr.member (Expr.ident "items") "push") [Arg.positional (Expr.call (Expr.typeName (Ty.user ({ segments := ["Item"] }))) [Arg.positional (Expr.literal (Literal.number "2")), Arg.positional (Expr.literal (Literal.number "0"))])])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "has",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "header", ty := Ty.uint 256, location := none }, { name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "set") "contains") [Arg.positional (Expr.ident "header"), Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpState",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "_bump") [Arg.positional (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "0"))), Arg.positional (Expr.call (Expr.ident "_next") [])]), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "0"))) "amount"), TupleItem.value (Expr.member (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "0"))) "hits")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpIndexed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "_bump") [Arg.positional (Expr.index (Expr.ident "items") (Expr.call (Expr.ident "_idx") [])), Arg.positional (Expr.call (Expr.ident "_next") [])]), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "1"))) "amount"), TupleItem.value (Expr.member (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "1"))) "hits"), TupleItem.value (Expr.ident "trace")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpLocal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "it", ty := Ty.user ({ segments := ["Item"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.ident "items") (Expr.literal (Literal.number "1")))), Stmt.expr (Expr.call (Expr.ident "_bump") [Arg.positional (Expr.ident "it"), Arg.positional (Expr.call (Expr.ident "_next") [])]), Stmt.returnValues (some (Expr.member (Expr.ident "it") "amount"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "putMapping",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "_put") [Arg.positional (Expr.ident "balances"), Arg.positional (Expr.member (Expr.ident "msg") "sender"), Arg.positional (Expr.call (Expr.ident "_next") [])]), Stmt.returnValues (some (Expr.index (Expr.ident "balances") (Expr.member (Expr.ident "msg") "sender")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end InternalCallStorageArgCapturePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.InternalCallStorageArgCapture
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
  let c ← CheckedProgram.contract p "StorageArgTarget"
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
  [ (cd "setup()" [], true, [])
  , (cd "has(uint256,uint256)" [0x102, 9], true, w 1)
  , (cd "has(uint256,uint256)" [0x101, 9], true, w 0)
  , (cd "bumpState()" [], true, w 3 ++ w 1)
  , (cd "bumpIndexed()" [], true, w 14 ++ w 1 ++ w 12)
  , (cd "bumpLocal()" [], true, w 16)
  , (cd "putMapping()" [], true, w 2)
  , (cd "putMapping()" [], true, w 4) ]

def storageArgMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.InternalCallStorageArgCapturePinned.importedSourceUnit
def storageArgMatch : Except TypeError Bool := storageArgMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.InternalCallStorageArgCapturePinned.importedContractAccepted
#guard isOkTrue storageArgMatch

end SolidCore.Solidity.Witness.InternalCallStorageArgCapture
