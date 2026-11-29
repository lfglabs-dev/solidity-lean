/-
Two libraries each declaring `struct Set` (pinned by the Forge lane
`tests/forge-harness/library-struct-name-scope`).

Inside a library, an unqualified struct name must denote that library's own
struct. The struct environment's unqualified entries were file-wide, and the
earliest declaration won: in the second library `Set` resolved to the FIRST
library's `Set`, so `set.map[v]` did not lower and a field present in both
(`data`, a mapping in one and a static array in the other) would have been
laid out as the wrong one. ContractDecl.resolveStructsInHierarchy now puts the
structs of the contract's own linearization in front. The witness replays the
Forge test's sequence and checks the packed set's storage words.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace LibraryStructNameScopePinned

def importedSourceName : String := "tests/forge-harness/library-struct-name-scope/src/LibraryStructNameScope.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "HashSet"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "data", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) }, { name := "size", ty := Ty.uint 256 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "put",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "self", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.index (Expr.member (Expr.ident "self") "data") (Expr.ident "k")) (Expr.literal (Literal.number "0"))) (Stmt.expr (Expr.assign (Expr.member (Expr.ident "self") "size") AssignOp.addAssign (Expr.literal (Literal.number "1")))) none, Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "self") "data") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "self", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.ident "self") "data") (Expr.ident "k")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "PackedSet"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Set",
    fields := [{ name := "data", ty := Ty.array (Ty.uint 256) (some 4) }, { name := "map", ty := Ty.mapping (Ty.uint 32) (Ty.uint 256) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.index (Expr.member (Expr.ident "set") "map") (Expr.ident "v")) (Expr.literal (Literal.number "0"))) (Stmt.returnValues (some (Expr.literal (Literal.bool false)))) none, Stmt.varDecl [{ name := some "len", ty := Ty.uint 256, location := none }] (some (Expr.index (Expr.member (Expr.ident "set") "data") (Expr.literal (Literal.number "0")))), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "data") (Expr.binary BinaryOp.add (Expr.ident "len") (Expr.literal (Literal.number "1")))) AssignOp.assign (Expr.ident "v")), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "data") (Expr.literal (Literal.number "0"))) AssignOp.assign (Expr.binary BinaryOp.add (Expr.ident "len") (Expr.literal (Literal.number "1")))), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "set") "map") (Expr.ident "v")) AssignOp.assign (Expr.binary BinaryOp.add (Expr.ident "len") (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "at",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.ident "set") "data") (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "contains",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "set", ty := Ty.user ({ segments := ["Set"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.ne (Expr.index (Expr.member (Expr.ident "set") "map") (Expr.ident "v")) (Expr.literal (Literal.number "0"))))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "StructScopeTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["HashSet"] },
    functions := [],
    target := some (Ty.user ({ segments := ["HashSet", "Set"] })),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["PackedSet"] },
    functions := [],
    target := some (Ty.user ({ segments := ["PackedSet", "Set"] })),
    global := false }), (ContractItem.stateVar
  { name := "hashed",
    ty := Ty.user ({ segments := ["HashSet", "Set"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "packed",
    ty := Ty.user ({ segments := ["PackedSet", "Set"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "put",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "hashed") "put") [Arg.positional (Expr.ident "k"), Arg.positional (Expr.ident "v")]), Stmt.returnValues (some (Expr.member (Expr.ident "hashed") "size"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "hashed") "get") [Arg.positional (Expr.ident "k")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "add",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "packed") "add") [Arg.positional (Expr.ident "v")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "at",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "packed") "at") [Arg.positional (Expr.ident "i")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "contains",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "packed") "contains") [Arg.positional (Expr.ident "v")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end LibraryStructNameScopePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.LibraryStructNameScope
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

/-- Run the steps; `true` iff every step matches and the final storage words
    at slots 1..4 are the Forge test's. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "StructScopeTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let (final, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldataAtFromWithContextResponder 20000 c
        c.core.context acc.1 c.core.context.self 0 0 calldata (Source.responderOfResults [] [])
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure (ok && final.loadSlot 1 == 1 && final.loadSlot 2 == 2 &&
    final.loadSlot 3 == 7 && final.loadSlot 4 == 9)

def steps : List Step :=
  [ (cd "put(uint256,uint256)" [3, 30], true, w 1)
  , (cd "put(uint256,uint256)" [3, 31], true, w 1)
  , (cd "get(uint256)" [3], true, w 31)
  , (cd "add(uint32)" [7], true, w 1)
  , (cd "add(uint32)" [9], true, w 1)
  , (cd "add(uint32)" [7], true, w 0)
  , (cd "at(uint256)" [0], true, w 2)
  , (cd "at(uint256)" [2], true, w 9)
  , (cd "contains(uint32)" [9], true, w 1)
  , (cd "contains(uint32)" [8], true, w 0) ]

def scopeMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.LibraryStructNameScopePinned.importedSourceUnit
def scopeMatch : Except TypeError Bool := scopeMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.LibraryStructNameScopePinned.importedContractAccepted
#guard isOkTrue scopeMatch

end SolidCore.Solidity.Witness.LibraryStructNameScope
