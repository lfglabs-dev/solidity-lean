/-
Call-rooted storage access paths (pinned by the Forge lane
`tests/forge-harness/storage-call-rooted-path`).

An access path whose ROOT is an internal call returning a storage pointer
(`_book().entries[k].a`) used to fail in two ways:

  * a member further down the path (`.a` after `_book().entries[k]`) was never
    rewritten to its field ordinal, because `expandUsing` only handled a member
    taken directly on the call and `resolveStructs` cannot type a call result;
    every read/write/compound/delete through such a path made the whole
    contract fail to lower;
  * `Entry storage e = _book().entries[k];` lowered to a VALUE assignment into
    an uninitialised alias, so a later `e.a` reverted with `Panic(0)`.

The witness below replays the Forge test's two transaction sequences (fresh
state each) and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace StorageCallRootedPathPinned

def importedSourceName : String := "tests/forge-harness/storage-call-rooted-path/src/StorageCallRootedPath.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "StorageCallRootedPathTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Entry",
    fields := [{ name := "a", ty := Ty.uint 128 }, { name := "b", ty := Ty.uint 104 }, { name := "c", ty := Ty.uint 24 }] }), (ContractItem.structDecl
  { name := "Inner",
    fields := [{ name := "x", ty := Ty.uint 64 }, { name := "y", ty := Ty.uint 64 }] }), (ContractItem.structDecl
  { name := "Book",
    fields := [{ name := "entries", ty := Ty.mapping (Ty.address false) (Ty.user ({ segments := ["Entry"] })) }, { name := "list", ty := Ty.array (Ty.user ({ segments := ["Entry"] })) (none) }, { name := "inner", ty := Ty.user ({ segments := ["Inner"] }) }, { name := "nested", ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Inner"] })) }, { name := "total", ty := Ty.uint 256 }] }), (ContractItem.stateVar
  { name := "book",
    ty := Ty.user ({ segments := ["Book"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_book",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := some "b", ty := Ty.user ({ segments := ["Book"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "b") AssignOp.assign (Expr.ident "book"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_same",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.user ({ segments := ["Book"] }), location := some DataLocation.storage }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Book"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "b"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_entry",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setA",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 128, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "a") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bindA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k"))), Stmt.returnValues (some (Expr.member (Expr.ident "e") "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bindWriteB",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 104, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k"))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "b") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "rebindA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k1", ty := Ty.address false, location := none }, { name := some "k2", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k1"))), Stmt.expr (Expr.assign (Expr.ident "e") AssignOp.assign (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k2"))), Stmt.returnValues (some (Expr.member (Expr.ident "e") "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setC",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 24, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "c") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getAll",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "a"), TupleItem.value (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "b"), TupleItem.value (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "c")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addA",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 128, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "a") AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "incC",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.unary UnaryOp.preIncrement (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "c")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "deleteB",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")) "b"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "deleteEntry",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "entries") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushEntry",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.call (Expr.ident "_book") []) "list") "push") [])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setListA",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 128, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "list") (Expr.ident "i")) "a") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getListA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "list") (Expr.ident "i")) "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bindListA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "list") (Expr.ident "i"))), Stmt.returnValues (some (Expr.member (Expr.ident "e") "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setInnerY",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.call (Expr.ident "_book") []) "inner") "y") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getInnerY",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.call (Expr.ident "_book") []) "inner") "y"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setNestedX",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "nested") (Expr.ident "i")) "x") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getNestedX",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "n", ty := Ty.user ({ segments := ["Inner"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_book") []) "nested") (Expr.ident "i"))), Stmt.returnValues (some (Expr.member (Expr.ident "n") "x"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaTwoCallsA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "k")]) "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setViaTwoCallsB",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 104, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "k")]) "b") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaSameA",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_same") [Arg.positional (Expr.call (Expr.ident "_book") [])]) "entries") (Expr.ident "k")) "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addTotal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_book") []) "total") AssignOp.addAssign (Expr.ident "v")), Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_book") []) "total"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl0

def importedContracts : List ContractDecl :=
  [importedContractDecl0]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end StorageCallRootedPathPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.StorageCallRootedPath
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def panic (code : Nat) : List Nat := sel "Panic(uint256)" ++ w code

private def k1 : Nat := 0xA1
private def k2 : Nat := 0xB2
private def u128max : Nat := 2 ^ 128 - 1
private def u24max : Nat := 2 ^ 24 - 1

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

/-- Run the steps in order from the empty state; `true` iff every step's
    success flag and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "StorageCallRootedPathTarget"
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldata 20000 c acc.1 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (Source.State.empty, true)
  pure ok

def mappingElementSteps : List Step :=
  [ (cd "setA(address,uint128)" [k1, 42], true, [])
  , (cd "getA(address)" [k1], true, w 42)
  , (cd "bindA(address)" [k1], true, w 42)
  , (cd "bindWriteB(address,uint104)" [k1, 7], true, [])
  , (cd "getAll(address)" [k1], true, w 42 ++ w 7 ++ w 0)
  , (cd "setC(address,uint24)" [k1, 9], true, [])
  , (cd "getAll(address)" [k1], true, w 42 ++ w 7 ++ w 9)
  , (cd "rebindA(address,address)" [k2, k1], true, w 42)
  , (cd "rebindA(address,address)" [k1, k2], true, w 0)
  , (cd "addA(address,uint128)" [k1, 8], true, [])
  , (cd "getA(address)" [k1], true, w 50)
  , (cd "addA(address,uint128)" [k1, u128max], false, panic 0x11)
  , (cd "incC(address)" [k1], true, w 10)
  , (cd "setC(address,uint24)" [k1, u24max], true, [])
  , (cd "incC(address)" [k1], false, panic 0x11)
  , (cd "deleteB(address)" [k1], true, [])
  , (cd "getAll(address)" [k1], true, w 50 ++ w 0 ++ w u24max)
  , (cd "deleteEntry(address)" [k1], true, [])
  , (cd "getAll(address)" [k1], true, w 0 ++ w 0 ++ w 0) ]

def arrayNestedTwoCallSteps : List Step :=
  [ (cd "getListA(uint256)" [0], false, panic 0x32)
  , (cd "bindListA(uint256)" [0], false, panic 0x32)
  , (cd "setListA(uint256,uint128)" [0, 1], false, panic 0x32)
  , (cd "pushEntry()" [], true, [])
  , (cd "setListA(uint256,uint128)" [0, 33], true, [])
  , (cd "getListA(uint256)" [0], true, w 33)
  , (cd "bindListA(uint256)" [0], true, w 33)
  , (cd "setInnerY(uint64)" [5], true, [])
  , (cd "getInnerY()" [], true, w 5)
  , (cd "setNestedX(uint256,uint64)" [3, 11], true, [])
  , (cd "getNestedX(uint256)" [3], true, w 11)
  , (cd "setA(address,uint128)" [k2, 77], true, [])
  , (cd "viaTwoCallsA(address)" [k2], true, w 77)
  , (cd "viaSameA(address)" [k2], true, w 77)
  , (cd "setViaTwoCallsB(address,uint104)" [k2, 6], true, [])
  , (cd "getAll(address)" [k2], true, w 77 ++ w 6 ++ w 0)
  , (cd "addTotal(uint256)" [5], true, w 5)
  , (cd "addTotal(uint256)" [6], true, w 11) ]

def mappingElementPathsMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source mappingElementSteps
def arrayNestedTwoCallPathsMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source arrayNestedTwoCallSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.StorageCallRootedPathPinned.importedSourceUnit
def mappingElementPathsMatch : Except TypeError Bool :=
  mappingElementPathsMatchOn pinnedSource
def arrayNestedTwoCallPathsMatch : Except TypeError Bool :=
  arrayNestedTwoCallPathsMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.StorageCallRootedPathPinned.importedContractAccepted
#guard isOkTrue mappingElementPathsMatch
#guard isOkTrue arrayNestedTwoCallPathsMatch

end SolidCore.Solidity.Witness.StorageCallRootedPath
