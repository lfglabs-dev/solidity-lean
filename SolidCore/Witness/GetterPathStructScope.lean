/-
An access path rooted at another library's storage getter, through a struct
whose field type names a struct of the getter's library that another library
also declares (pinned by the Forge lane `tests/forge-harness/getter-path-struct-scope`).

`_mark(Store.get().sets[setId].flags, id, bit, on)` failed to lower: the
call-rooted path walk (`Expr.callRootedPathDeclTy?`, used to turn `.field` on
a call result into a field index) looked every struct name up file-wide by
bare name, so `sets[setId]`'s `Set` was the earlier library's `Set`, which has
no `flags`. The walk now carries the scope a type is written in
(`Expr.callRootedPathDeclTyScoped?`: the getter's library for `L.f()`, then
the declaring scope of each struct) and looks struct names up there first
(`ContractDecls.findStructDeclWithScope?`). The witness replays the Forge
test's sequence.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace GetterPathStructScopePinned

def importedSourceName : String := "tests/forge-harness/getter-path-struct-scope/src/GetterPathStructScope.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Ranges"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "low", ty := Ty.uint 256 }, { name := "high", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "span",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.sub (Expr.member (Expr.ident "s") "high") (Expr.member (Expr.ident "s") "low")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Store"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "flags", ty := Ty.mapping (Ty.uint 32) (Ty.user ({ segments := ["Flags"] })) }, { name := "marks", ty := Ty.uint 256 }] }), (ContractItem.structDecl
  { name := "Main",
    fields := [{ name := "sets", ty := Ty.mapping (Ty.uint 32) (Ty.user ({ segments := ["Set"] })) }, { name := "range", ty := Ty.user ({ segments := ["Ranges", "Set"] }) }] }), (ContractItem.stateVar
  { name := "MAIN_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x1f3c9a3d2b4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5061728394a5b6c7d00")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["Main"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 14128773648022782687475291694169822973945933801412260610969965241982826347776)]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.library
  name := "FlagBook"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "_mark",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "self", ty := Ty.mapping (Ty.uint 32) (Ty.user ({ segments := ["Flags"] })), location := some DataLocation.storage }, { name := some "id", ty := Ty.uint 32, location := none }, { name := some "bitNo", ty := Ty.uint 8, location := none }, { name := some "on", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "data", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Flags"] }))) "unwrap") [Arg.positional (Expr.index (Expr.ident "self") (Expr.ident "id"))])), Stmt.varDecl [{ name := some "bit", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.shl (Expr.literal (Literal.number "1")) (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.ident "bitNo")]))), Stmt.expr (Expr.assign (Expr.index (Expr.ident "self") (Expr.ident "id")) AssignOp.assign (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Flags"] }))) "wrap") [Arg.positional (Expr.ternary (Expr.ident "on") (Expr.binary BinaryOp.bitOr (Expr.ident "data") (Expr.ident "bit")) (Expr.binary BinaryOp.bitAnd (Expr.ident "data") (Expr.unary UnaryOp.bitNot (Expr.ident "bit"))))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mark",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 32, location := none }, { name := some "id", ty := Ty.uint 32, location := none }, { name := some "bitNo", ty := Ty.uint 8, location := none }, { name := some "on", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_mark") [Arg.named "self" (Expr.member (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "sets") (Expr.ident "setId")) "flags"), Arg.named "id" (Expr.ident "id"), Arg.named "bitNo" (Expr.ident "bitNo"), Arg.named "on" (Expr.ident "on")]), Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "sets") (Expr.ident "setId")) "marks") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "read",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "setId", ty := Ty.uint 32, location := none }, { name := some "id", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Flags"] }))) "unwrap") [Arg.positional (Expr.index (Expr.member (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "sets") (Expr.ident "setId")) "flags") (Expr.ident "id"))]), TupleItem.value (Expr.member (Expr.index (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "sets") (Expr.ident "setId")) "marks")]))]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "PathScopeTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Ranges"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Ranges", "Set"] })),
    global := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mark",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "setId", ty := Ty.uint 32, location := none }, { name := some "id", ty := Ty.uint 32, location := none }, { name := some "bitNo", ty := Ty.uint 8, location := none }, { name := some "on", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["FlagBook"] }))) "mark") [Arg.positional (Expr.ident "setId"), Arg.positional (Expr.ident "id"), Arg.positional (Expr.ident "bitNo"), Arg.positional (Expr.ident "on")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["FlagBook"] }))) "read") [Arg.positional (Expr.ident "setId"), Arg.positional (Expr.ident "id")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setRange",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "low", ty := Ty.uint 256, location := none }, { name := some "high", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "range") "low") AssignOp.assign (Expr.ident "low")), Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "range") "high") AssignOp.assign (Expr.ident "high")), Stmt.returnValues (some (Expr.call (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Store"] }))) "get") []) "range") "span") []))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.freeUserValueType
  { name := "Flags",
    underlying := Ty.uint 256 }, SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end GetterPathStructScopePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.GetterPathStructScope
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
  let c ← CheckedProgram.contract p "PathScopeTarget"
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
  [ (cd "mark(uint32,uint32,uint8,bool)" [2, 9, 3, 1], true, w 8 ++ w 1)
  , (cd "mark(uint32,uint32,uint8,bool)" [2, 9, 0, 1], true, w 9 ++ w 2)
  , (cd "mark(uint32,uint32,uint8,bool)" [2, 9, 3, 0], true, w 1 ++ w 3)
  , (cd "mark(uint32,uint32,uint8,bool)" [4, 9, 1, 1], true, w 2 ++ w 1)
  , (cd "setRange(uint256,uint256)" [5, 12], true, w 7) ]

def pathScopeMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.GetterPathStructScopePinned.importedSourceUnit
def pathScopeMatch : Except TypeError Bool := pathScopeMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.GetterPathStructScopePinned.importedContractAccepted
#guard isOkTrue pathScopeMatch

end SolidCore.Solidity.Witness.GetterPathStructScope
