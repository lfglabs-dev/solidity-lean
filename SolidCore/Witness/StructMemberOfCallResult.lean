/-
Member access on a memory struct returned by `abi.decode` or by an external
call (pinned by the Forge lane `tests/forge-harness/struct-member-of-call-result`).

`abi.decode(d, (Packet)).flag` and `src.position(id).size` failed to lower:
`resolveStructs` cannot type a call result, so the member was never rewritten
to its field ordinal. The surface `expandUsing` pass now types such a path from
the decoded type or from the callee's declared single return
(`Expr.callValuePathStructDecl?`), including an interface-declared struct and a
nested member. The witness replays the Forge test's two sequences (the second
under fail-closed scripted responders) and compares success and the exact
returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace StructMemberOfCallResultPinned

def importedSourceName : String := "tests/forge-harness/struct-member-of-call-result/src/StructMemberOfCallResult.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "ITypes"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Packet",
    fields := [{ name := "to", ty := Ty.address false }, { name := "flag", ty := Ty.bool }, { name := "amount", ty := Ty.uint 256 }] })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IPositions"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Inner",
    fields := [{ name := "lo", ty := Ty.uint 64 }, { name := "hi", ty := Ty.uint 64 }] }), (ContractItem.structDecl
  { name := "Position",
    fields := [{ name := "owner", ty := Ty.address false }, { name := "size", ty := Ty.uint 256 }, { name := "open", ty := Ty.bool }, { name := "range", ty := Ty.user ({ segments := ["Inner"] }) }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "position",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Position"] }), location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "MemberOfResultTarget"
  abstract := false
  bases := [{ base := { segments := ["ITypes"] }, args := [] }]
  items := [(ContractItem.structDecl
  { name := "Local",
    fields := [{ name := "a", ty := Ty.uint 128 }, { name := "b", ty := Ty.uint 128 }] }), (ContractItem.stateVar
  { name := "src",
    ty := Ty.user ({ segments := ["IPositions"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "srcAddr",
    ty := Ty.address false,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setSource",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "src") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["IPositions"] }))) [Arg.positional (Expr.ident "a")])), Stmt.expr (Expr.assign (Expr.ident "srcAddr") AssignOp.assign (Expr.ident "a"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_check",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "o", ty := Ty.address false, location := none }, { name := some "approved", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.boolAnd (Expr.ident "approved") (Expr.binary BinaryOp.ne (Expr.ident "o") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))]))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flagOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "d", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.ident "abi") "decode") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.tuple [TupleItem.value (Expr.typeName (Ty.user ({ segments := ["Packet"] })))])]) "flag"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "amountPlus",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "d", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.member (Expr.call (Expr.member (Expr.ident "abi") "decode") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.tuple [TupleItem.value (Expr.typeName (Ty.user ({ segments := ["Packet"] })))])]) "amount") (Expr.literal (Literal.number "1"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "toOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "d", ty := Ty.bytes, location := some DataLocation.memory }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.ident "abi") "decode") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.tuple [TupleItem.value (Expr.typeName (Ty.user ({ segments := ["ITypes", "Packet"] })))])]) "to"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "namedArg",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "d", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_check") [Arg.named "o" (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "1"))]), Arg.named "approved" (Expr.member (Expr.call (Expr.member (Expr.ident "abi") "decode") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.tuple [TupleItem.value (Expr.typeName (Ty.user ({ segments := ["Packet"] })))])]) "flag")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "localB",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "d", ty := Ty.bytes, location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.ident "abi") "decode") [Arg.positional (Expr.ident "d"), Arg.positional (Expr.tuple [TupleItem.value (Expr.typeName (Ty.user ({ segments := ["Local"] })))])]) "b"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "sizeOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.ident "src") "position") [Arg.positional (Expr.ident "id")]) "size"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ownerOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IPositions"] }))) [Arg.positional (Expr.ident "srcAddr")]) "position") [Arg.positional (Expr.ident "id")]) "owner"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "isOpen",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.boolAnd (Expr.member (Expr.call (Expr.member (Expr.ident "src") "position") [Arg.positional (Expr.ident "id")]) "open") (Expr.binary BinaryOp.gt (Expr.ident "id") (Expr.literal (Literal.number "0")))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "hiOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.call (Expr.member (Expr.ident "src") "position") [Arg.positional (Expr.ident "id")]) "range") "hi"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "guardedSize",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "id", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "id") (Expr.literal (Literal.number "100"))) (Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IPositions"] }))) [Arg.positional (Expr.ident "srcAddr")]) "position") [Arg.positional (Expr.ident "id")]) "size"))) none, Stmt.returnValues (some (Expr.ident "id"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end StructMemberOfCallResultPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.StructMemberOfCallResult
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def panic (code : Nat) : List Nat := sel "Panic(uint256)" ++ w code
/-- Calldata of a one-`bytes`-parameter function. -/
private def cdBytes (sig : String) (payload : List Nat) : List Nat :=
  let padded := payload ++ List.replicate ((32 - payload.length % 32) % 32) 0
  sel sig ++ w 32 ++ w payload.length ++ padded
private def row (kind : Source.LowLevelCallKind) (target : Nat) (calldata : List Nat)
    (value : Nat) (success : Bool) (output : List Nat) : Source.LowLevelCallResult :=
  { kind := kind, target := target, calldata := calldata, value := value
    success := success, output := output }

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

/-- The scripted callees are accounts with code (a high-level call first
    checks the target's code size, as solc does). -/
def calleeCodes : List (Nat × List Nat) := [(45232, [1])]

/-- One transaction from the contract's own address, sender 0, value 0, under a
    fail-closed responder answering exactly `rows`. -/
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
  let c ← CheckedProgram.contract p "MemberOfResultTarget"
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

def decodeSteps : List Step :=
  [ (cdBytes "flagOf(bytes)" (w 161 ++ w 1 ++ w 5), true, w 1, [])
  , (cdBytes "flagOf(bytes)" (w 161 ++ w 0 ++ w 5), true, w 0, [])
  , (cdBytes "flagOf(bytes)" (w 161 ++ w 2 ++ w 5), false, [], [])
  , (cdBytes "amountPlus(bytes)" (w 161 ++ w 1 ++ w 41), true, w 42, [])
  , (cdBytes "amountPlus(bytes)" (w 161 ++ w 1 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935), false, panic 0x11, [])
  , (cdBytes "toOf(bytes)" (w 161 ++ w 1 ++ w 5), true, w 161, [])
  , (cdBytes "namedArg(bytes)" (w 161 ++ w 1 ++ w 5), true, w 1, [])
  , (cdBytes "namedArg(bytes)" (w 161 ++ w 0 ++ w 5), true, w 0, [])
  , (cdBytes "localB(bytes)" (w 7 ++ w 9), true, w 9, []) ]

def callSteps : List Step :=
  [ (cd "setSource(address)" [45232], true, [], [])
  , (cd "sizeOf(uint256)" [7], true, w 21, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [7]) 0 true (w 4103 ++ w 21 ++ w 1 ++ w 7 ++ w 8)])
  , (cd "ownerOf(uint256)" [7], true, w 4103, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [7]) 0 true (w 4103 ++ w 21 ++ w 1 ++ w 7 ++ w 8)])
  , (cd "isOpen(uint256)" [7], true, w 1, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [7]) 0 true (w 4103 ++ w 21 ++ w 1 ++ w 7 ++ w 8)])
  , (cd "isOpen(uint256)" [8], true, w 0, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [8]) 0 true (w 4104 ++ w 24 ++ w 0 ++ w 8 ++ w 9)])
  , (cd "hiOf(uint256)" [9], true, w 10, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [9]) 0 true (w 4105 ++ w 27 ++ w 1 ++ w 9 ++ w 10)])
  , (cd "guardedSize(uint256)" [150], true, w 450, [row Source.LowLevelCallKind.staticcall 45232 (cd "position(uint256)" [150]) 0 true (w 4246 ++ w 450 ++ w 0 ++ w 150 ++ w 151)])
  , (cd "guardedSize(uint256)" [5], true, w 5, []) ]

def decodeMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source decodeSteps
def callMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source callSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.StructMemberOfCallResultPinned.importedSourceUnit
def decodeMatch : Except TypeError Bool := decodeMatchOn pinnedSource
def callMatch : Except TypeError Bool := callMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.StructMemberOfCallResultPinned.importedContractAccepted
#guard isOkTrue decodeMatch
#guard isOkTrue callMatch

end SolidCore.Solidity.Witness.StructMemberOfCallResult
