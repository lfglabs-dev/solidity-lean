/-
A `using`-bound library function applied to the result of a high-level
external call (pinned by the Forge lane
`tests/forge-harness/using-for-external-call-result`).

`uint104 s = v.preview({assets: x}).toU104();` failed to lower: attaching a
`using` function needs the receiver's type, and the receiver typing
(`Expr.abiTyWithInternalFunctionsEnv?`) knows internal-call results but not
external ones, so the member call was never rewritten into the library call.
The `using` matchers now type such a receiver from the external-call entries
of the type environment (`Expr.usingReceiverTy?`,
`Expr.externalCallSingleReturnTyFromEnv?`): the callee's single declared return
type. Inside an internal library function the library's own `using`
directives are expanded when the function becomes an inlined helper
(`ContractDecl.libraryHelperFunctions`), which now gets those entries too. The witness replays the Forge test's sequence under fail-closed scripted
responders and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace UsingForExternalCallResultPinned

def importedSourceName : String := "tests/forge-harness/using-for-external-call-result/src/UsingForExternalCallResult.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "NarrowLib"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "TooWide",
    params := [{ name := some "value", ty := Ty.uint 256, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "toU104",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "v") (Expr.member (Expr.typeName (Ty.uint 104)) "max")) (Stmt.revertCall (Expr.call (Expr.ident "TooWide") [Arg.positional (Expr.ident "v")])) none, Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 104)) [Arg.positional (Expr.ident "v")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "half",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.div (Expr.ident "v") (Expr.literal (Literal.number "2"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "neg",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.int 256, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.unary UnaryOp.neg (Expr.ident "v")))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IOracleBase"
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
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IOracle"
  abstract := false
  bases := [{ base := { segments := ["IOracleBase"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "signed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.library
  name := "OracleHandler"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["NarrowLib"] },
    functions := [],
    target := none,
    global := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "previewNarrow",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.user ({ segments := ["IOracle"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "s", ty := Ty.uint 104, location := none }] (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "v") "preview") [Arg.named "assets" (Expr.ident "x")]) "toU104") [])), Stmt.returnValues (some (Expr.ident "s"))]) })] }

def importedContractDecl4 : ContractDecl :=
{ kind := ContractKind.contract
  name := "UsingResultTarget"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["NarrowLib"] },
    functions := [],
    target := some (Ty.uint 256),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["NarrowLib"] },
    functions := [],
    target := some (Ty.int 256),
    global := false }), (ContractItem.usingDecl
  { library := { segments := ["OracleHandler"] },
    functions := [],
    target := some (Ty.user ({ segments := ["IOracle"] })),
    global := false }), (ContractItem.stateVar
  { name := "oracle",
    ty := Ty.user ({ segments := ["IOracle"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setOracle",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "o", ty := Ty.user ({ segments := ["IOracle"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "oracle") AssignOp.assign (Expr.ident "o"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.user ({ segments := ["IOracle"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "s", ty := Ty.uint 104, location := none }] (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "v") "preview") [Arg.named "assets" (Expr.ident "x")]) "toU104") [])), Stmt.returnValues (some (Expr.ident "s"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowState",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "oracle") "preview") [Arg.positional (Expr.ident "x")]) "toU104") []) (Expr.literal (Literal.number "1"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "halfAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.address false, location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IOracle"] }))) [Arg.positional (Expr.ident "a")]) "preview") [Arg.positional (Expr.ident "x")]) "half") []) "half") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaLibrary",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "v", ty := Ty.user ({ segments := ["IOracle"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 104, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "v") "previewNarrow") [Arg.positional (Expr.ident "x")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "negated",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "oracle") "signed") [Arg.positional (Expr.ident "x")]) "neg") []))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl4

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3, importedContractDecl4]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3, SourceItem.contract importedContractDecl4] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end UsingForExternalCallResultPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.UsingForExternalCallResult
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (target : Nat) (calldata : List Nat) (output : List Nat) :
    Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.staticcall, target := target, calldata := calldata
    value := 0, success := true, output := output }

def oracleAddr : Nat := 12639745
def maxWord : Nat := 2 ^ 256 - 1

abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def calleeCodes : List (Nat × List Nat) := [(oracleAddr, [1])]

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "UsingResultTarget"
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

def steps : List Step :=
  [ (cd "setOracle(address)" [oracleAddr], true, [], [])
  , (cd "narrowNamed(address,uint256)" [oracleAddr, 5], true, w 15, [row oracleAddr (preview 5) (w 15)])
  , (cd "narrowNamed(address,uint256)" [oracleAddr, 7], false,
      sel "TooWide(uint256)" ++ w maxWord, [row oracleAddr (preview 7) (w maxWord)])
  , (cd "narrowState(uint256)" [4], true, w 13, [row oracleAddr (preview 4) (w 12)])
  , (cd "halfAt(address,uint256)" [oracleAddr, 8], true, w 6, [row oracleAddr (preview 8) (w 24)])
  , (cd "viaLibrary(address,uint256)" [oracleAddr, 6], true, w 18, [row oracleAddr (preview 6) (w 18)])
  , (cd "viaLibrary(address,uint256)" [oracleAddr, 7], false,
      sel "TooWide(uint256)" ++ w maxWord, [row oracleAddr (preview 7) (w maxWord)])
  , (cd "negated(uint256)" [3], true, w 7,
      [row oracleAddr (cd "signed(uint256)" [3]) (w (2 ^ 256 - 7))]) ]

def usingMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.UsingForExternalCallResultPinned.importedSourceUnit
def usingMatch : Except TypeError Bool := usingMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.UsingForExternalCallResultPinned.importedContractAccepted
#guard isOkTrue usingMatch

end SolidCore.Solidity.Witness.UsingForExternalCallResult
