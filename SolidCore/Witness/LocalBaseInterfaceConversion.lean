/-
A local of a base interface type initialised from a value of a derived type,
the implicit derived-to-base conversion `IBase b = derived;` (pinned by the
Forge lane `tests/forge-harness/local-base-interface-conversion`).

The typechecker accepts it (it checks the inheritance graph), but the local
declaration's lowering (`varDeclCoreWithEnv?`) coerced the initialiser to the
declared type with `Expr.coreAsFromTy?`, which has no inheritance information
and rejects two different contract types, so the contract did not lower (an
assignment, argument or return of the same value did). A contract-typed local
initialised from another contract type now lowers the value as is: both are
the same address word. The witness replays the Forge test's sequence under
scripted responders for the external calls.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace LocalBaseInterfaceConversionPinned

def importedSourceName : String := "tests/forge-harness/local-base-interface-conversion/src/LocalBaseInterfaceConversion.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IBase"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "value",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IMiddle"
  abstract := false
  bases := [{ base := { segments := ["IBase"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "middle",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IDerived"
  abstract := false
  bases := [{ base := { segments := ["IMiddle"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "derived",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "BaseConversionTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "stored",
    ty := Ty.user ({ segments := ["IDerived"] }),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "other",
    ty := Ty.user ({ segments := ["IMiddle"] }),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setStored",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "d", ty := Ty.user ({ segments := ["IDerived"] }), location := none }, { name := some "m", ty := Ty.user ({ segments := ["IMiddle"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "stored") AssignOp.assign (Expr.ident "d")), Stmt.expr (Expr.assign (Expr.ident "other") AssignOp.assign (Expr.ident "m"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "fromState",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "b", ty := Ty.user ({ segments := ["IBase"] }), location := none }] (some (Expr.ident "stored")), Stmt.varDecl [{ name := some "v", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.ident "b") "value") [])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "v"), TupleItem.value (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "b")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "fromParam",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "d", ty := Ty.user ({ segments := ["IDerived"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["IMiddle"] }), location := none }] (some (Expr.ident "d")), Stmt.varDecl [{ name := some "b", ty := Ty.user ({ segments := ["IBase"] }), location := none }] (some (Expr.ident "m")), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.call (Expr.member (Expr.ident "b") "value") []) (Expr.call (Expr.member (Expr.ident "m") "middle") [])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_get",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["IDerived"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "stored"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "fromCall",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "b", ty := Ty.user ({ segments := ["IBase"] }), location := none }] (some (Expr.call (Expr.ident "_get") [])), Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pick",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "first", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "b", ty := Ty.user ({ segments := ["IBase"] }), location := none }] (some (Expr.ternary (Expr.ident "first") (Expr.call (Expr.typeName (Ty.user ({ segments := ["IBase"] }))) [Arg.positional (Expr.ident "stored")]) (Expr.call (Expr.typeName (Ty.user ({ segments := ["IBase"] }))) [Arg.positional (Expr.ident "other")]))), Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["IMiddle"] }), location := none }] (some (Expr.ident "other")), Stmt.returnValues (some (Expr.ternary (Expr.ident "first") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "b")]) (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "m")])))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end LocalBaseInterfaceConversionPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.LocalBaseInterfaceConversion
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

def dAddr : Nat := 11259375
def mAddr : Nat := 11259376
def calleeCodes : List (Nat × List Nat) := [(dAddr, [1]), (mAddr, [1])]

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
  let c ← CheckedProgram.contract p "BaseConversionTarget"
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
  [ (cd "setStored(address,address)" [dAddr, mAddr], true, [], [])
  , (cd "fromState()" [], true, w 3 ++ w dAddr, [row view dAddr (cd "value()" []) true (w 3)])
  , (cd "fromParam(address)" [mAddr], true, w 55,
      [row view mAddr (cd "value()" []) true (w 5), row view mAddr (cd "middle()" []) true (w 50)])
  , (cd "fromCall()" [], true, w dAddr, [])
  , (cd "pick(bool)" [1], true, w dAddr, [])
  , (cd "pick(bool)" [0], true, w mAddr, []) ]

def baseConversionMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.LocalBaseInterfaceConversionPinned.importedSourceUnit
def baseConversionMatch : Except TypeError Bool := baseConversionMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.LocalBaseInterfaceConversionPinned.importedContractAccepted
#guard isOkTrue baseConversionMatch

end SolidCore.Solidity.Witness.LocalBaseInterfaceConversion
