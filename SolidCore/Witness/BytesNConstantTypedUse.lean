/-
A `bytesN` constant initialised by a number literal keeps its `bytesN` type at
every use (pinned by the Forge lane
`tests/forge-harness/bytesn-constant-typed-use`).

Constants are inlined at their uses (`Expr.inlineConstants`), and
`Expr.constantUse` kept the declared type only for integer constants: a
`bytes4 constant K = 0xaabbccdd` became the bare, untyped number literal, so
`K << k` at another width, `(K << k) == bytes8(0)`, `bytes8(K)` and
`bytes32 r = K << k` acted on a right-aligned number (wrong values) and
`bytes4(K8 << k)` did not lower. A `bytesN` constant whose initialiser is a
number literal is now inlined as the explicit conversion `bytesN(literal)`.
The witness replays the Forge test's sequence: shifts, a comparison,
explicit and implicit widening, masks, file-level and library constants, a
constant-only expression and indexing.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace BytesNConstantTypedUsePinned

def importedSourceName : String := "tests/forge-harness/bytesn-constant-typed-use/src/BytesNConstantTypedUse.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Tags"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "LIB_TAG",
    ty := Ty.bytesN 2,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0xbeef")) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "BytesConstantTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "K8",
    ty := Ty.bytesN 8,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x1122334455667788")) }), (ContractItem.stateVar
  { name := "K4",
    ty := Ty.bytesN 4,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0xaabbccdd")) }), (ContractItem.stateVar
  { name := "K1",
    ty := Ty.bytesN 1,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x80")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shl8",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.shl (Expr.ident "K8") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "castShl",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.ident "K8") (Expr.ident "k"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shr4",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.shr (Expr.ident "K4") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shiftedOut",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.eq (Expr.binary BinaryOp.shl (Expr.ident "K8") (Expr.ident "k")) (Expr.call (Expr.typeName (Ty.bytesN 8)) [Arg.positional (Expr.literal (Literal.number "0"))])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "widenLocal",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.bytesN 32, location := none }] (some (Expr.binary BinaryOp.shl (Expr.ident "K4") (Expr.ident "k"))), Stmt.returnValues (some (Expr.ident "r"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "widenCast",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 8, location := none }, { name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.bytesN 8)) [Arg.positional (Expr.ident "K4")]) (Expr.literal (Literal.number "4"))), TupleItem.value (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.ident "K1")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mask",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.bitAnd (Expr.ident "x") (Expr.ident "K4")), TupleItem.value (Expr.binary BinaryOp.eq (Expr.ident "x") (Expr.ident "K4"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "fileAndLibrary",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }, { name := none, ty := Ty.bytesN 2, location := none }, { name := none, ty := Ty.bytesN 1, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.shl (Expr.ident "FILE_TAG") (Expr.ident "k")), TupleItem.value (Expr.binary BinaryOp.shr (Expr.member (Expr.typeName (Ty.user ({ segments := ["Tags"] }))) "LIB_TAG") (Expr.ident "k")), TupleItem.value (Expr.call (Expr.typeName (Ty.bytesN 1)) [Arg.positional (Expr.ident "FILE_TAG")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "constantOnly",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.shl (Expr.ident "K4") (Expr.literal (Literal.number "8"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "index",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 1, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.ident "K8") (Expr.ident "i")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.freeConstant
  { name := "FILE_TAG",
    ty := Ty.bytesN 4,
    visibility := none,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0xdeadbeef")) }, SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end BytesNConstantTypedUsePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.BytesNConstantTypedUse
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

def calleeCodes : List (Nat × List Nat) := []
private def bs (n size : Nat) : Nat := n * 2 ^ (8 * (32 - size))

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
  let c ← CheckedProgram.contract p "BytesConstantTarget"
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
  [ (cd "shl8(uint8)" [8], true, w (bs 0x2233445566778800 8), [])
  , (cd "castShl(uint8)" [16], true, w (bs 0x33445566 4), [])
  , (cd "shr4(uint8)" [4], true, w (bs 0x0aabbccd 4), [])
  , (cd "shiftedOut(uint8)" [64], true, w 1, [])
  , (cd "shiftedOut(uint8)" [56], true, w 0, [])
  , (cd "widenLocal(uint8)" [8], true, w (bs 0xbbccdd00 4), [])
  , (cd "widenCast()" [], true, w (bs 0x0aabbccdd0000000 8) ++ w (bs 0x80 1), [])
  , (cd "mask(bytes4)" [bs 0xf0f0f0f0 4], true, w (bs 0xa0b0c0d0 4) ++ w 0, [])
  , (cd "mask(bytes4)" [bs 0xaabbccdd 4], true, w (bs 0xaabbccdd 4) ++ w 1, [])
  , (cd "fileAndLibrary(uint8)" [4], true, w (bs 0xeadbeef0 4) ++ w (bs 0x0bee 2) ++ w (bs 0xde 1), [])
  , (cd "constantOnly()" [], true, w (bs 0xbbccdd00 4), [])
  , (cd "index(uint256)" [2], true, w (bs 0x33 1), [])
  , (cd "index(uint256)" [8], false, sel "Panic(uint256)" ++ w 50, []) ]

def bytesConstantMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.BytesNConstantTypedUsePinned.importedSourceUnit
def bytesConstantMatch : Except TypeError Bool := bytesConstantMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.BytesNConstantTypedUsePinned.importedContractAccepted
#guard isOkTrue bytesConstantMatch

end SolidCore.Solidity.Witness.BytesNConstantTypedUse
