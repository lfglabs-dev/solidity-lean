/-
OpenZeppelin `AuthorityUtils.canCallWithDelay` (`AsmIdiom.staticcallBoolUint32`,
`docs/assembly-idioms.md`), pinned by the Forge lane
`tests/forge-harness/openzeppelin-authority-utils`.

The block zeroes scratch memory, staticcalls the authority with the
`abi.encodeCall(IAuthority.canCall, ...)` bytes and a 64-byte output area,
and on success reads `immediate` (a raw word into a `bool`) and `delay`
(zeroed unless it fits in 32 bits). The expansion issues the same request
through Solidity's low-level `staticcall`, decodes the first two words of the
returndata zero-padded to 64 bytes, sets `immediate` to "word is non-zero" and
clamps `delay`; on a failed call both keep their values. The lane covers
authorities answering (true, 0), (false, 5), (false, 0), the dirty word 2 for
`immediate`, a delay of 2^32 and of 2^32 - 1, a single word, nothing, a
revert, three words, and an account without code, read back directly and
through a branch on `!immediate`. The witness replays the Forge test's steps
under fail-closed scripted responders answering exactly each step's
staticcall and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace AuthorityUtilsCallsPinned

def importedSourceName : String := "tests/forge-harness/openzeppelin-authority-utils/src/AuthorityUtilsCalls.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IAuthority"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "canCall",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "caller", ty := Ty.address false, location := none }, { name := some "target", ty := Ty.address false, location := none }, { name := some "selector", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := some "allowed", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "AuthorityUtils"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "canCallWithDelay",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "authority", ty := Ty.address false, location := none }, { name := some "caller", ty := Ty.address false, location := none }, { name := some "target", ty := Ty.address false, location := none }, { name := some "selector", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := some "immediate", ty := Ty.bool, location := none }, { name := some "delay", ty := Ty.uint 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "data", ty := Ty.bytes, location := some DataLocation.memory }] (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["IAuthority"] }))) "canCall"), Arg.positional (Expr.tuple [TupleItem.value (Expr.ident "caller"), TupleItem.value (Expr.ident "target"), TupleItem.value (Expr.ident "selector")])])), Stmt.asmIdiom (AsmIdiom.staticcallBoolUint32 "authority" "data" "immediate" "delay")]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "GateKeeper"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "Denied",
    params := [{ name := some "delay", ty := Ty.uint 32, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "query",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "authority", ty := Ty.address false, location := none }, { name := some "caller", ty := Ty.address false, location := none }, { name := some "target", ty := Ty.address false, location := none }, { name := some "selector", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := some "immediate", ty := Ty.bool, location := none }, { name := some "delay", ty := Ty.uint 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["AuthorityUtils"] }))) "canCallWithDelay") [Arg.positional (Expr.ident "authority"), Arg.positional (Expr.ident "caller"), Arg.positional (Expr.ident "target"), Arg.positional (Expr.ident "selector")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "gate",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "authority", ty := Ty.address false, location := none }, { name := some "caller", ty := Ty.address false, location := none }, { name := some "target", ty := Ty.address false, location := none }, { name := some "selector", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "immediate", ty := Ty.bool, location := none }, { name := some "delay", ty := Ty.uint 32, location := none }] (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["AuthorityUtils"] }))) "canCallWithDelay") [Arg.positional (Expr.ident "authority"), Arg.positional (Expr.ident "caller"), Arg.positional (Expr.ident "target"), Arg.positional (Expr.ident "selector")])), Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.ident "immediate")) (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "delay") (Expr.literal (Literal.number "0"))) (Stmt.revertCall (Expr.call (Expr.ident "Denied") [Arg.positional (Expr.ident "delay")])) none, Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.ident "delay")]) (Expr.literal (Literal.number "1000"))))]) none, Stmt.returnValues (some (Expr.ternary (Expr.ident "immediate") (Expr.literal (Literal.number "1")) (Expr.literal (Literal.number "2"))))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end AuthorityUtilsCallsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.AuthorityUtilsCalls
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

private def row (target : Nat) (calldata : List Nat) (success : Bool) (output : List Nat) :
    Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.staticcall, target := target, calldata := calldata, value := 0
    success := success, output := output }

/-- Accounts with code seen by the contract (a high-level call checks the
    target's code size first, as solc does). -/
def calleeCodes : List (Nat × List Nat) := (List.range 10).map (fun m => (12288 + m, [1]))

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order, each under a fail-closed responder
    answering exactly its scripted calls; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "GateKeeper"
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

def steps : List Step :=
  [ (cd "query(address,address,address,bytes4)" [12288, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1 ++ w 0),[row 12288 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1 ++ w 0)])
  , (cd "gate(address,address,address,bytes4)" [12288, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1),[row 12288 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1 ++ w 0)])
  , (cd "query(address,address,address,bytes4)" [12289, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 5),[row 12289 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 5)])
  , (cd "gate(address,address,address,bytes4)" [12289, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1005),[row 12289 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 5)])
  , (cd "query(address,address,address,bytes4)" [12290, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 0),[row 12290 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 0)])
  , (cd "gate(address,address,address,bytes4)" [12290, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], false, (sel "Denied(uint32)" ++ w 0),[row 12290 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 0)])
  , (cd "query(address,address,address,bytes4)" [12291, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1 ++ w 7),[row 12291 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 2 ++ w 7)])
  , (cd "gate(address,address,address,bytes4)" [12291, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1),[row 12291 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 2 ++ w 7)])
  , (cd "query(address,address,address,bytes4)" [12292, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 0),[row 12292 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 4294967296)])
  , (cd "gate(address,address,address,bytes4)" [12292, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], false, (sel "Denied(uint32)" ++ w 0),[row 12292 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 4294967296)])
  , (cd "query(address,address,address,bytes4)" [12293, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1 ++ w 0),[row 12293 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1)])
  , (cd "gate(address,address,address,bytes4)" [12293, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1),[row 12293 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1)])
  , (cd "query(address,address,address,bytes4)" [12294, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 0),[row 12294 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true []])
  , (cd "gate(address,address,address,bytes4)" [12294, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], false, (sel "Denied(uint32)" ++ w 0),[row 12294 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true []])
  , (cd "query(address,address,address,bytes4)" [12295, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 0),[row 12295 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "gate(address,address,address,bytes4)" [12295, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], false, (sel "Denied(uint32)" ++ w 0),[row 12295 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "query(address,address,address,bytes4)" [12296, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1 ++ w 9),[row 12296 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1 ++ w 9 ++ w 5)])
  , (cd "gate(address,address,address,bytes4)" [12296, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 1),[row 12296 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 1 ++ w 9 ++ w 5)])
  , (cd "query(address,address,address,bytes4)" [12297, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 4294967295),[row 12297 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 4294967295)])
  , (cd "gate(address,address,address,bytes4)" [12297, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 4294968295),[row 12297 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true (w 0 ++ w 4294967295)])
  , (cd "query(address,address,address,bytes4)" [8194, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], true, (w 0 ++ w 0),[row 8194 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true []])
  , (cd "gate(address,address,address,bytes4)" [8194, 659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536], false, (sel "Denied(uint32)" ++ w 0),[row 8194 (cd "canCall(address,address,bytes4)" [659918, 8005351, 8234104107246695022420661102507966550300666591269321702959126607540084801536]) true []]) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.AuthorityUtilsCallsPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.AuthorityUtilsCallsPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.AuthorityUtilsCalls

