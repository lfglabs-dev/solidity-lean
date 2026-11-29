/-
High-level external calls whose arguments are narrower than the declared
parameters (pinned by the Forge lane `tests/forge-harness/external-call-widened-args`).

`g.preview(x)` with `x : uint104` for `preview(uint256)` matched no declared
signature: `Expr.toAbiEncodeArgAgainst?` accepted only an argument of exactly
the parameter type (or a bytes literal for `bytesN`). The positional form then
fell back to encoding with the argument types, so the model called selector
`preview(uint104)`, by CALL rather than STATICCALL; the named form and calls
nested in larger expressions did not lower. An argument of a narrower
elementary type of the same kind (unsigned, signed, `bytesN`, address) is now
encoded as the explicit conversion to the parameter type, which is solc's
implicit conversion. The witness replays the Forge test's sequence under
fail-closed scripted responders keyed by call kind, callee and calldata.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ExternalCallWidenedArgsPinned

def importedSourceName : String := "tests/forge-harness/external-call-widened-args/src/ExternalCallWidenedArgs.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Narrow"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "to104",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.binary BinaryOp.le (Expr.ident "v") (Expr.member (Expr.typeName (Ty.uint 104)) "max")), Arg.positional (Expr.literal (Literal.string "wide"))]), Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 104)) [Arg.positional (Expr.ident "v")]))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IGauge"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "preview",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "assets", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "signedMix",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.int 256, location := none }, { name := some "b", ty := Ty.int 16, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tag",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "t", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "owner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "WidenTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["Narrow"] },
    functions := [],
    target := some (Ty.uint 256),
    global := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "previewPositional",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "x", ty := Ty.uint 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "g") "preview") [Arg.positional (Expr.ident "x")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "previewNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "x", ty := Ty.uint 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.member (Expr.ident "g") "preview") [Arg.named "assets" (Expr.ident "x")])), Stmt.returnValues (some (Expr.ident "r"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "previewNarrowed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "x", ty := Ty.uint 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "g") "preview") [Arg.named "assets" (Expr.ident "x")]) "to104") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "previewWrapped",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "x", ty := Ty.uint 104, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Narrow"] }))) "to104") [Arg.positional (Expr.call (Expr.member (Expr.ident "g") "preview") [Arg.positional (Expr.ident "x")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "signed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "a", ty := Ty.int 8, location := none }, { name := some "b", ty := Ty.int 8, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "g") "signedMix") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tagged",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }, { name := some "t", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "g") "tag") [Arg.positional (Expr.ident "t")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "owned",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "g", ty := Ty.user ({ segments := ["IGauge"] }), location := none }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "g") "owner") [Arg.positional (Expr.payableConversion (Expr.member (Expr.ident "msg") "sender"))]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ExternalCallWidenedArgsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ExternalCallWidenedArgs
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
private def errorWide : List Nat :=
  sel "Error(string)" ++ w 32 ++ w 4 ++ [0x77, 0x69, 0x64, 0x65] ++ List.replicate 28 0

def gaugeAddr : Nat := 12639745
def neg (n : Nat) : Nat := 2 ^ 256 - n

abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def calleeCodes : List (Nat × List Nat) := [(gaugeAddr, [1])]

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "WidenTarget"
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

private def preview (v : Nat) : List Nat := cd "preview(uint256)" [v]

/-- The Forge test's sequence (sender 0). -/
def steps : List Step :=
  [ (cd "previewPositional(address,uint104)" [gaugeAddr, 5], true, w 15,
      [row view gaugeAddr (preview 5) true (w 15)])
  , (cd "previewNamed(address,uint104)" [gaugeAddr, 6], true, w 18,
      [row view gaugeAddr (preview 6) true (w 18)])
  , (cd "previewNarrowed(address,uint104)" [gaugeAddr, 7], true, w 21,
      [row view gaugeAddr (preview 7) true (w 21)])
  , (cd "previewNarrowed(address,uint104)" [gaugeAddr, 9], false, errorWide,
      [row view gaugeAddr (preview 9) true (w (2 ^ 256 - 1))])
  , (cd "previewWrapped(address,uint104)" [gaugeAddr, 8], true, w 24,
      [row view gaugeAddr (preview 8) true (w 24)])
  , (cd "signed(address,int8,int8)" [gaugeAddr, neg 3, neg 7], true, w (neg 307),
      [row view gaugeAddr (cd "signedMix(int256,int16)" [neg 3, neg 7]) true (w (neg 307))])
  , (cd "tagged(address,bytes4)" [gaugeAddr, 0xdeadbeef * 2 ^ 224], true, w (0xdeadbeef * 2 ^ 224),
      [row view gaugeAddr (cd "tag(bytes32)" [0xdeadbeef * 2 ^ 224]) true (w (0xdeadbeef * 2 ^ 224))])
  , (cd "owned(address)" [gaugeAddr], true, w 0,
      [row Source.LowLevelCallKind.call gaugeAddr (cd "owner(address)" [0]) true (w 0)]) ]

def widenMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ExternalCallWidenedArgsPinned.importedSourceUnit
def widenMatch : Except TypeError Bool := widenMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ExternalCallWidenedArgsPinned.importedContractAccepted
#guard isOkTrue widenMatch

end SolidCore.Solidity.Witness.ExternalCallWidenedArgs
