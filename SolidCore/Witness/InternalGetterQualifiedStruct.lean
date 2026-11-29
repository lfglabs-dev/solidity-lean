/-
A library's private getter called unqualified whose return type is another
library's struct written qualified (`Store.Set storage`), while two other
libraries also declare a `struct Set` (pinned by the Forge lane
`tests/forge-harness/internal-getter-qualified-struct`).

`require(IdList.add({s: _entry({id: id}).members, v: v}), Duplicate(v));`
failed to lower: the unqualified-call case of
`Expr.callSingleStorageStructReturnDecl?` (which recovers the field order of a
call's single struct return, to turn `.members` into a field index) looked the
return type's struct up by its bare last segment file-wide, so `Store.Set`
resolved to the first library's `Set`, which has no `members`. It now goes
through `ContractDecls.findStructDeclWithScope?`, which honours the qualifier
(and falls back to the file-wide search as before). The witness replays the
Forge test's sequence.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace InternalGetterQualifiedStructPinned

def importedSourceName : String := "tests/forge-harness/internal-getter-qualified-struct/src/InternalGetterQualifiedStruct.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Ranges"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "low", ty := Ty.uint 256 }, { name := "high", ty := Ty.uint 256 }] })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "IdList"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "items", ty := Ty.array (Ty.uint 32) (none) }, { name := "position", ty := Ty.mapping (Ty.uint 32) (Ty.uint 256) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.index (Expr.member (Expr.ident "s") "position") (Expr.ident "v")) (Expr.literal (Literal.number "0"))) (Stmt.returnValues (some (Expr.literal (Literal.bool false)))) none, Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "s") "items") "push") [Arg.positional (Expr.ident "v")]), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "s") "position") (Expr.ident "v")) AssignOp.assign (Expr.member (Expr.member (Expr.ident "s") "items") "length")), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "length",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.ident "s") "items") "length"))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.library
  name := "Store"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "members", ty := Ty.user ({ segments := ["IdList", "Set"] }) }, { name := "count", ty := Ty.uint 256 }, { name := "range", ty := Ty.user ({ segments := ["Ranges", "Set"] }) }] }), (ContractItem.structDecl
  { name := "Main",
    fields := [{ name := "entries", ty := Ty.mapping (Ty.uint 32) (Ty.user ({ segments := ["Set"] })) }] }), (ContractItem.stateVar
  { name := "MAIN_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x6a1e0b3c5d7f9e8a2b4c6d8e0f1a3b5c7d9e1f2a4b6c8d0e2f4a6b8c0d2e4f00")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["Main"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 47998244908422746081083385701383777496070651791221682564828680577147168771840)]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.library
  name := "Registry"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "Duplicate",
    params := [{ name := some "v", ty := Ty.uint 32, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["IdList"] }))) "add") [Arg.named "s" (Expr.member (Expr.call (Expr.ident "_entry") [Arg.named "id" (Expr.ident "id")]) "members"), Arg.named "v" (Expr.ident "v")]), Arg.positional (Expr.call (Expr.ident "Duplicate") [Arg.positional (Expr.ident "v")])]), Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "count") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setRange",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "low", ty := Ty.uint 256, location := none }, { name := some "high", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "range") "low") AssignOp.assign (Expr.ident "low")), Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "range") "high") AssignOp.assign (Expr.ident "high"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "read",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["IdList"] }))) "length") [Arg.positional (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "members")]), TupleItem.value (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "count"), TupleItem.value (Expr.binary BinaryOp.sub (Expr.member (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "range") "high") (Expr.member (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "id")]) "range") "low"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_entry",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Store", "Set"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "entries") (Expr.ident "id")))]) })] }

def importedContractDecl4 : ContractDecl :=
{ kind := ContractKind.contract
  name := "QualifiedStructTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "add") [Arg.positional (Expr.ident "id"), Arg.positional (Expr.ident "v")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "read") [Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setRange",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 32, location := none }, { name := some "low", ty := Ty.uint 256, location := none }, { name := some "high", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "setRange") [Arg.positional (Expr.ident "id"), Arg.positional (Expr.ident "low"), Arg.positional (Expr.ident "high")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "read") [Arg.positional (Expr.ident "id")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl4

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3, importedContractDecl4]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3, SourceItem.contract importedContractDecl4] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end InternalGetterQualifiedStructPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.InternalGetterQualifiedStruct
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
  let c ← CheckedProgram.contract p "QualifiedStructTarget"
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
  [ (cd "add(uint32,uint32)" [3, 7], true, w 1 ++ w 1 ++ w 0)
  , (cd "add(uint32,uint32)" [3, 8], true, w 2 ++ w 2 ++ w 0)
  , (cd "add(uint32,uint32)" [3, 7], false, sel "Duplicate(uint32)" ++ w 7)
  , (cd "add(uint32,uint32)" [5, 7], true, w 1 ++ w 1 ++ w 0)
  , (cd "setRange(uint32,uint256,uint256)" [3, 4, 10], true, w 2 ++ w 2 ++ w 6) ]

def qualifiedStructMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.InternalGetterQualifiedStructPinned.importedSourceUnit
def qualifiedStructMatch : Except TypeError Bool := qualifiedStructMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.InternalGetterQualifiedStructPinned.importedContractAccepted
#guard isOkTrue qualifiedStructMatch

end SolidCore.Solidity.Witness.InternalGetterQualifiedStruct
