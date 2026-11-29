/-
A `using`-bound call, inside a library, on a member of the struct returned by
another library's storage getter (pinned by the Forge lane
`tests/forge-harness/using-on-library-getter-path`).

`require(Layout.get().members.add(v), AlreadyRegistered(v));` failed to lower.
When a library's own `using` directives are expanded (the library becomes an
inlined helper, ContractDecl.libraryHelperFunctions), `Layout.get()` is first
rewritten to its helper name, and the receiver typing then found no function
of that name, so `.add` was never attached. That expansion's function scope
now also lists the inline library functions under their helper names,
signatures only (ContractDecls.libraryHelperSignatures). The witness replays
the Forge test's sequence.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace UsingOnLibraryGetterPathPinned

def importedSourceName : String := "tests/forge-harness/using-on-library-getter-path/src/UsingOnLibraryGetterPath.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Bag"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Items",
    fields := [{ name := "values", ty := Ty.array (Ty.uint 256) (none) }, { name := "seen", ty := Ty.mapping (Ty.uint 256) (Ty.bool) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Items"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.index (Expr.member (Expr.ident "s") "seen") (Expr.ident "v")) (Stmt.returnValues (some (Expr.literal (Literal.bool false)))) none, Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "s") "seen") (Expr.ident "v")) AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.ident "s") "values") "push") [Arg.positional (Expr.ident "v")]), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "size",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "s", ty := Ty.user ({ segments := ["Items"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.ident "s") "values") "length"))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "Layout"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Main",
    fields := [{ name := "members", ty := Ty.user ({ segments := ["Bag", "Items"] }) }, { name := "count", ty := Ty.uint 256 }] }), (ContractItem.stateVar
  { name := "MAIN_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x8e5e6b1ad6c8a7fb7d7eacb0a55d42d7e4a5d5a1c8f0b3a6d5f2e1c0b9a8f700")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["Main"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 64395247333350090794455100076315700731365570413785143081369140518906378123008)]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.library
  name := "Registry"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Bag"] },
    functions := [],
    target := some (Ty.user ({ segments := ["Bag", "Items"] })),
    global := false }), (ContractItem.errorDecl
  { name := "AlreadyRegistered",
    params := [{ name := some "v", ty := Ty.uint 256, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "register",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.call (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Layout"] }))) "get") []) "members") "add") [Arg.positional (Expr.ident "v")]), Arg.positional (Expr.call (Expr.ident "AlreadyRegistered") [Arg.positional (Expr.ident "v")])]), Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Layout"] }))) "get") []) "count") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryRegister",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Layout"] }))) "get") []) "members") "add") [Arg.positional (Expr.ident "v")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "size",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Layout"] }))) "get") []) "members") "size") []))]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "GetterPathTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "register",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "register") [Arg.positional (Expr.ident "v")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "size") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryRegister",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "added", ty := Ty.bool, location := none }] (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Registry"] }))) "tryRegister") [Arg.positional (Expr.ident "v")])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "added"), TupleItem.value (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Layout"] }))) "get") []) "count")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end UsingOnLibraryGetterPathPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.UsingOnLibraryGetterPath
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
  let c ← CheckedProgram.contract p "GetterPathTarget"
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
  [ (cd "register(uint256)" [5], true, w 1)
  , (cd "register(uint256)" [6], true, w 2)
  , (cd "register(uint256)" [5], false, sel "AlreadyRegistered(uint256)" ++ w 5)
  , (cd "tryRegister(uint256)" [7], true, w 1 ++ w 2)
  , (cd "tryRegister(uint256)" [7], true, w 0 ++ w 2) ]

def getterPathMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.UsingOnLibraryGetterPathPinned.importedSourceUnit
def getterPathMatch : Except TypeError Bool := getterPathMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.UsingOnLibraryGetterPathPinned.importedContractAccepted
#guard isOkTrue getterPathMatch

end SolidCore.Solidity.Witness.UsingOnLibraryGetterPath
