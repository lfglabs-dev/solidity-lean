/-
Interface-scoped struct and enum types used unqualified in an implementing
contract (pinned by the Forge lane `tests/forge-harness/interface-scoped-types`).

A struct/enum declared in an interface is in the scope of every contract that
derives from it, so `function setMode(uint256, Mode)` in `contract RegistryTarget
is IRegistry` implements `IRegistry.setMode(uint256, IRegistry.Mode)`. The
typechecker qualified only a contract's OWN type names when it built function
signatures and override members, so the implementation's `Mode` and the
interface's `IRegistry.Mode` were different signatures: the contract was
rejected (`duplicateSignature`, or "non-abstract contract inherits unimplemented
function" through an intermediate interface and abstract base). Signatures and
override members are now qualified through the contract's whole type scope (own
types, then inherited ones in linearization order). The witness deploys the
contract and replays the Forge test's two transaction sequences, comparing
success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace InterfaceScopedTypesPinned

def importedSourceName : String := "tests/forge-harness/interface-scoped-types/src/InterfaceScopedTypes.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IRegistry"
  abstract := false
  bases := []
  items := [(ContractItem.enumDecl
  { name := "Mode",
    cases := ["Off", "On", "Paused"] }), (ContractItem.structDecl
  { name := "Entry",
    fields := [{ name := "id", ty := Ty.uint 256 }, { name := "mode", ty := Ty.user ({ segments := ["Mode"] }) }, { name := "owner", ty := Ty.address false }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setMode",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }, { name := some "m", ty := Ty.user ({ segments := ["Mode"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "put",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "modeOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Mode"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "ILevels"
  abstract := false
  bases := []
  items := [(ContractItem.enumDecl
  { name := "Level",
    cases := ["Low", "Mid", "High"] })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.interface
  name := "ILeveled"
  abstract := false
  bases := [{ base := { segments := ["ILevels"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "setLevel",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "l", ty := Ty.user ({ segments := ["Level"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "level",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Level"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "LeveledBase"
  abstract := true
  bases := [{ base := { segments := ["ILeveled"] }, args := [] }]
  items := [(ContractItem.stateVar
  { name := "current",
    ty := Ty.user ({ segments := ["Level"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpLevel",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Level"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "current") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["Level"] }))) [Arg.positional (Expr.binary BinaryOp.add (Expr.call (Expr.typeName (Ty.uint 8)) [Arg.positional (Expr.ident "current")]) (Expr.literal (Literal.number "1")))])), Stmt.returnValues (some (Expr.ident "current"))]) })] }

def importedContractDecl4 : ContractDecl :=
{ kind := ContractKind.contract
  name := "RegistryTarget"
  abstract := false
  bases := [{ base := { segments := ["IRegistry"] }, args := [] }, { base := { segments := ["LeveledBase"] }, args := [] }]
  items := [(ContractItem.stateVar
  { name := "entries",
    ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Entry"] })),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setMode",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }, { name := some "m", ty := Ty.user ({ segments := ["Mode"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.ident "entries") (Expr.ident "id")) "mode") AssignOp.assign (Expr.ident "m"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "put",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "slot", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.ident "entries") (Expr.member (Expr.ident "e") "id"))), Stmt.expr (Expr.assign (Expr.member (Expr.ident "slot") "id") AssignOp.assign (Expr.member (Expr.ident "e") "id")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "slot") "mode") AssignOp.assign (Expr.member (Expr.ident "e") "mode")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "slot") "owner") AssignOp.assign (Expr.member (Expr.ident "e") "owner"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "get",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.ident "entries") (Expr.ident "id")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "modeOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["IRegistry", "Mode"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.index (Expr.ident "entries") (Expr.ident "id")) "mode"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setLevel",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "l", ty := Ty.user ({ segments := ["Level"] }), location := none }],
    returns := [],
    virtual := false,
    override? := some { bases := [] },
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "current") AssignOp.assign (Expr.ident "l"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "level",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["ILevels", "Level"] }), location := none }],
    virtual := false,
    override? := some { bases := [] },
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "current"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_rank",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "m", ty := Ty.user ({ segments := ["Mode"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.ident "m")]) (Expr.literal (Literal.number "10"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "rankOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "raw", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_rank") [Arg.positional (Expr.call (Expr.typeName (Ty.user ({ segments := ["Mode"] }))) [Arg.positional (Expr.ident "raw")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "isPaused",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.eq (Expr.member (Expr.index (Expr.ident "entries") (Expr.ident "id")) "mode") (Expr.member (Expr.typeName (Ty.user ({ segments := ["Mode"] }))) "Paused")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl4

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3, importedContractDecl4]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3, SourceItem.contract importedContractDecl4] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end InterfaceScopedTypesPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.InterfaceScopedTypes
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
  let c ← CheckedProgram.contract p "RegistryTarget"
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

def registrySteps : List Step :=
  [ (cd "setMode(uint256,uint8)" [1, 2], true, [])
  , (cd "modeOf(uint256)" [1], true, w 2)
  , (cd "isPaused(uint256)" [1], true, w 1)
  , (cd "setMode(uint256,uint8)" [1, 3], false, [])
  , (cd "put((uint256,uint8,address))" [7, 1, 659918], true, [])
  , (cd "get(uint256)" [7], true, w 7 ++ w 1 ++ w 659918)
  , (cd "modeOf(uint256)" [7], true, w 1)
  , (cd "put((uint256,uint8,address))" [8, 5, 0], false, [])
  , (cd "get(uint256)" [8], true, w 0 ++ w 0 ++ w 0)
  , (cd "rankOf(uint8)" [2], true, w 20)
  , (cd "rankOf(uint8)" [3], false, panic 0x21) ]

def levelSteps : List Step :=
  [ (cd "level()" [], true, w 0)
  , (cd "setLevel(uint8)" [2], true, [])
  , (cd "level()" [], true, w 2)
  , (cd "bumpLevel()" [], false, panic 0x21)
  , (cd "setLevel(uint8)" [0], true, [])
  , (cd "bumpLevel()" [], true, w 1)
  , (cd "level()" [], true, w 1)
  , (cd "setLevel(uint8)" [3], false, []) ]

def registryMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source registrySteps
def levelMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source levelSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.InterfaceScopedTypesPinned.importedSourceUnit
def registryMatch : Except TypeError Bool := registryMatchOn pinnedSource
def levelMatch : Except TypeError Bool := levelMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.InterfaceScopedTypesPinned.importedContractAccepted
#guard isOkTrue registryMatch
#guard isOkTrue levelMatch

end SolidCore.Solidity.Witness.InterfaceScopedTypes
