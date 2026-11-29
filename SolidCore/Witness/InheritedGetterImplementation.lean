/-
Interface functions implemented by public state variables of an intermediate
base (pinned by the Forge lane `tests/forge-harness/inherited-getter-implementation`).

`interface IFeeds { function RATE() external view returns (uint256); }
abstract contract FeedsBase is IFeeds { uint256 public constant RATE = 5; }
contract FeedsTarget is ... FeedsBase` is valid: the getter of `RATE` overrides
the interface function, so in `FeedsTarget` there is one declaration named
`RATE`. The sibling-identifier check counted the overridden interface function
and the inherited state variable as two inherited declarations of the same
name and rejected the contract ("inherited identifier already declared"). It
now leaves out inherited functions implemented by an inherited public state
variable of a more-derived base. Covers constant, immutable and ordinary
variables, with and without `override`, one and two levels below the
interface. The witness deploys the contract and replays the Forge test's two
transaction sequences, comparing success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace InheritedGetterImplementationPinned

def importedSourceName : String := "tests/forge-harness/inherited-getter-implementation/src/InheritedGetterImplementation.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IFeeds"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "RATE",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "LIMIT",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "cap",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "floor",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "owner",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "total",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "FeedsBase"
  abstract := true
  bases := [{ base := { segments := ["IFeeds"] }, args := [] }]
  items := [(ContractItem.stateVar
  { name := "RATE",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "5")) }), (ContractItem.stateVar
  { name := "LIMIT",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.constant,
    override? := some { bases := [] },
    init := some (Expr.literal (Literal.number "9")) }), (ContractItem.stateVar
  { name := "cap",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.immutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "floor",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.immutable,
    override? := some { bases := [] },
    init := none }), (ContractItem.stateVar
  { name := "owner",
    ty := Ty.address false,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := some { bases := [] },
    init := none }), (ContractItem.stateVar
  { name := "total",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.constructor,
    name := none,
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "c", ty := Ty.uint 256, location := none }, { name := some "f", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "cap") AssignOp.assign (Expr.ident "c")), Stmt.expr (Expr.assign (Expr.ident "floor") AssignOp.assign (Expr.ident "f")), Stmt.expr (Expr.assign (Expr.ident "owner") AssignOp.assign (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0xA11CE"))]))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "FeedsMiddle"
  abstract := true
  bases := [{ base := { segments := ["FeedsBase"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaled",
    visibility := some Visibility.public_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.ident "RATE")))]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "FeedsTarget"
  abstract := false
  bases := [{ base := { segments := ["FeedsMiddle"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.constructor,
    name := none,
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["FeedsBase"] }, args := [Arg.positional (Expr.literal (Literal.number "77")), Arg.positional (Expr.literal (Literal.number "3"))], hasArgList := true }],
    body := some (Stmt.block []) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bump",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "total") AssignOp.addAssign (Expr.call (Expr.ident "scaled") [Arg.positional (Expr.ident "v")])), Stmt.returnValues (some (Expr.ident "total"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "summary",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "RATE"), TupleItem.value (Expr.ident "LIMIT"), TupleItem.value (Expr.ident "cap"), TupleItem.value (Expr.ident "floor"), TupleItem.value (Expr.ident "total")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "clamp",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.binary BinaryOp.mul (Expr.ident "LIMIT") (Expr.ident "cap"))) (Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "LIMIT") (Expr.ident "cap")))) none, Stmt.ifElse (Expr.binary BinaryOp.lt (Expr.ident "v") (Expr.ident "floor")) (Stmt.returnValues (some (Expr.ident "floor"))) none, Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setOwner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "o", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "owner") AssignOp.assign (Expr.ident "o"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end InheritedGetterImplementationPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.InheritedGetterImplementation
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def panic (code : Nat) : List Nat := sel "Panic(uint256)" ++ w code

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

/-- Deploy, then run the steps in order; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "FeedsTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldata 20000 c acc.1 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

def getterSteps : List Step :=
  [ (cd "RATE()" [], true, w 5)
  , (cd "LIMIT()" [], true, w 9)
  , (cd "cap()" [], true, w 77)
  , (cd "floor()" [], true, w 3)
  , (cd "owner()" [], true, w 659918)
  , (cd "total()" [], true, w 0)
  , (cd "summary()" [], true, w 5 ++ w 9 ++ w 77 ++ w 3 ++ w 0)
  , (cd "setOwner(address)" [2827], true, [])
  , (cd "owner()" [], true, w 2827) ]

def useSteps : List Step :=
  [ (cd "scaled(uint256)" [4], true, w 20)
  , (cd "bump(uint256)" [4], true, w 20)
  , (cd "bump(uint256)" [3], true, w 35)
  , (cd "total()" [], true, w 35)
  , (cd "bump(uint256)" [23158417847463239084714197001737581570653996933128112807891516801582625927987], false, panic 0x11)
  , (cd "summary()" [], true, w 5 ++ w 9 ++ w 77 ++ w 3 ++ w 35)
  , (cd "clamp(uint256)" [1000000], true, w 693)
  , (cd "clamp(uint256)" [1], true, w 3)
  , (cd "clamp(uint256)" [100], true, w 100) ]

def gettersMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source getterSteps
def usesMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source useSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.InheritedGetterImplementationPinned.importedSourceUnit
def gettersMatch : Except TypeError Bool := gettersMatchOn pinnedSource
def usesMatch : Except TypeError Bool := usesMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.InheritedGetterImplementationPinned.importedContractAccepted
#guard isOkTrue gettersMatch
#guard isOkTrue usesMatch

end SolidCore.Solidity.Witness.InheritedGetterImplementation
