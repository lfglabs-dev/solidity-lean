/-
An explicit `bytesN` conversion of a shift or bitwise expression of another
`bytes` width (pinned by the Forge lane
`tests/forge-harness/fixed-bytes-cast-of-bit-op`).

`bytes4(bytes8(x) << k)` converted first and shifted after: the bytesN bit-op
lowering (`Expr.toCoreFixedBytesBitOpWithEnvFuel?`) looks through a
conversion to the target width and lowered the inner `bytes8(x) << k` at 4
bytes, so its operand was narrowed before the shift. solc evaluates the inner
expression at its own type, then converts. A conversion whose operand is a
bit-op subtree of another `bytes` width now lowers that subtree at its own
width (with its lane cleanup) and converts the result. The witness replays
the Forge test's sequence: narrowing after `<<`, `>>`, `~` and `&`, widening
after `<<`, a nested pair of conversions, an implicit widening of the
converted value, and a comparison.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace FixedBytesCastOfBitOpPinned

def importedSourceName : String := "tests/forge-harness/fixed-bytes-cast-of-bit-op/src/FixedBytesCastOfBitOp.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "CastOfBitOpTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowShl",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 64, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.call (Expr.typeName (Ty.bytesN 8)) [Arg.positional (Expr.ident "x")]) (Expr.ident "k"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowShr",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 2, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 2)) [Arg.positional (Expr.binary BinaryOp.shr (Expr.ident "b") (Expr.ident "k"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowNot",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 2, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 2)) [Arg.positional (Expr.unary UnaryOp.bitNot (Expr.ident "b"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "narrowAnd",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }, { name := some "m", ty := Ty.bytesN 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.bitAnd (Expr.ident "b") (Expr.ident "m"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "widenShl",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 4, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 8)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.ident "b") (Expr.ident "k"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "nested",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 1, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 1)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.ident "b") (Expr.ident "k"))]) (Expr.literal (Literal.number "4")))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "intoWide",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }, { name := some "k", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.bytesN 32, location := none }] (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.ident "b") (Expr.ident "k"))])), Stmt.returnValues (some (Expr.ident "r"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "compare",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bytesN 8, location := none }, { name := some "k", ty := Ty.uint 8, location := none }, { name := some "expected", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.eq (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.ident "b") (Expr.ident "k"))]) (Expr.ident "expected")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl0

def importedContracts : List ContractDecl :=
  [importedContractDecl0]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end FixedBytesCastOfBitOpPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.FixedBytesCastOfBitOp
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
private def b8 : Nat := bs 0x1122334455667788 8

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
  let c ← CheckedProgram.contract p "CastOfBitOpTarget"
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
  [ (cd "narrowShl(uint64,uint8)" [0x1122334455667788, 8], true, w (bs 0x22334455 4), [])
  , (cd "narrowShl(uint64,uint8)" [0x1122334455667788, 40], true, w (bs 0x66778800 4), [])
  , (cd "narrowShl(uint64,uint8)" [0x1122334455667788, 64], true, w 0, [])
  , (cd "narrowShr(bytes8,uint8)" [b8, 12], true, w (bs 0x0001 2), [])
  , (cd "narrowNot(bytes8)" [b8], true, w (bs 0xeedd 2), [])
  , (cd "narrowAnd(bytes8,bytes8)" [b8, bs 0x00ff00ff00ff00ff 8], true, w (bs 0x00220044 4), [])
  , (cd "widenShl(bytes4,uint8)" [bs 0xaabbccdd 4, 8], true, w (bs 0xbbccdd0000000000 8), [])
  , (cd "nested(bytes8,uint8)" [b8, 8], true, w (bs 0x23 1), [])
  , (cd "intoWide(bytes8,uint8)" [b8, 16], true, w (bs 0x33445566 4), [])
  , (cd "compare(bytes8,uint8,bytes4)" [b8, 8, bs 0x22334455 4], true, w 1, []) ]

def castOfBitOpMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.FixedBytesCastOfBitOpPinned.importedSourceUnit
def castOfBitOpMatch : Except TypeError Bool := castOfBitOpMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.FixedBytesCastOfBitOpPinned.importedContractAccepted
#guard isOkTrue castOfBitOpMatch

end SolidCore.Solidity.Witness.FixedBytesCastOfBitOp
