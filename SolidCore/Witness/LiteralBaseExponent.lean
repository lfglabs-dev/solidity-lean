/-
`**` and `<<`/`>>` with a literal left operand (pinned by the Forge lane
`tests/forge-harness/literal-base-exponent`).

solc (>= 0.7) types `<literal> ** e` and `<literal> << e` with a non-literal
right operand as `uint256` (`int256` for a negative literal), whatever the
right operand's type. `Stmt.annotateAbi` made a literal operand of every binary
operator adopt the other operand's type, so `10 ** e` with `e : uint8` was
computed at `uint8` (spurious `Panic(0x11)` from `e = 3`) and `1 << e` was
truncated to `uint8` (0 from `e = 8`). The witness replays the Forge test's two
transaction sequences (fresh state each) and compares success and the exact
returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace LiteralBaseExponentPinned

def importedSourceName : String := "tests/forge-harness/literal-base-exponent/src/LiteralBaseExponent.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "LiteralBaseExponentTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "digits",
    ty := Ty.mapping (Ty.uint 256) (Ty.uint 8),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "lastScale",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), ContractItem.modifierDecl
  { name := "scaled"
    params := [{ name := some "d", ty := Ty.uint 8, location := none }]
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "lastScale") AssignOp.assign (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "d"))), Stmt.modifierPlaceholder]) }, (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_decimals",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "18")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "precision",
    visibility := some Visibility.public_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.uint 16, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "6")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "powU8",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "powU16",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 16, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "powU64",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 64, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "powLocal",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.uint 8, location := none }] (some (Expr.literal (Literal.number "6"))), Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "e"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scale",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "d"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaleBind",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.div (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "d"))) (Expr.literal (Literal.number "3")))), Stmt.returnValues (some (Expr.ident "r"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setDigits",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 8, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "digits") (Expr.ident "k")) AssignOp.assign (Expr.ident "d"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaleStored",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.div (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.index (Expr.ident "digits") (Expr.ident "k")))) (Expr.literal (Literal.number "3"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaleInternalCall",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.call (Expr.ident "_decimals") []))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scalePublicCall",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.div (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.call (Expr.ident "precision") []))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "powUnchecked",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "e")))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaleUnchecked",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "d"))))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "negPow",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.exp (Expr.unary UnaryOp.neg (Expr.literal (Literal.number "10"))) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "negScale",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.int 256, location := none }, { name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.mul (Expr.ident "v") (Expr.binary BinaryOp.exp (Expr.unary UnaryOp.neg (Expr.literal (Literal.number "2"))) (Expr.ident "e"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "folded",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "small", ty := Ty.uint 8, location := none }] (some (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "2")) (Expr.literal (Literal.number "7")))), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.literal (Literal.number "18"))), TupleItem.value (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "2")) (Expr.literal (Literal.number "255"))), TupleItem.value (Expr.ident "small")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shl",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.shl (Expr.literal (Literal.number "1")) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shlSum",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }, { name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "v") (Expr.binary BinaryOp.shl (Expr.literal (Literal.number "1")) (Expr.ident "e"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shlNarrowCast",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 8)) [Arg.positional (Expr.binary BinaryOp.shl (Expr.literal (Literal.number "1")) (Expr.ident "e"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shrLiteral",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "e", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.shr (Expr.literal (Literal.number "255")) (Expr.ident "e")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "viaModifier",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "d", ty := Ty.uint 8, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["scaled"] }, args := [Arg.positional (Expr.ident "d")], hasArgList := true }],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "lastScale"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl0

def importedContracts : List ContractDecl :=
  [importedContractDecl0]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end LiteralBaseExponentPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.LiteralBaseExponent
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

/-- Run the steps in order from the empty state; `true` iff every step's
    success flag and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "LiteralBaseExponentTarget"
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldata 20000 c acc.1 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (Source.State.empty, true)
  pure ok

def exponentSteps : List Step :=
  [ (cd "powU8(uint8)" [0], true, w 1)
  , (cd "powU8(uint8)" [3], true, w 1000)
  , (cd "powU8(uint8)" [18], true, w 1000000000000000000)
  , (cd "powU8(uint8)" [77], true, w 100000000000000000000000000000000000000000000000000000000000000000000000000000)
  , (cd "powU8(uint8)" [78], false, panic 0x11)
  , (cd "powU8(uint8)" [255], false, panic 0x11)
  , (cd "powU16(uint16)" [77], true, w 100000000000000000000000000000000000000000000000000000000000000000000000000000)
  , (cd "powU16(uint16)" [300], false, panic 0x11)
  , (cd "powU64(uint64)" [2], true, w 100)
  , (cd "powLocal(uint256)" [7], true, w 7000000)
  , (cd "scale(uint256,uint8)" [7, 2], true, w 700)
  , (cd "scale(uint256,uint8)" [5, 18], true, w 5000000000000000000)
  , (cd "scale(uint256,uint8)" [1606938044258990275541962092341162602522202993782792835301376, 18], false, panic 0x11)
  , (cd "scaleBind(uint256,uint8)" [10, 6], true, w 3333333)
  , (cd "setDigits(uint256,uint8)" [1, 6], true, [])
  , (cd "scaleStored(uint256,uint256)" [1, 9], true, w 3000000)
  , (cd "scaleStored(uint256,uint256)" [2, 9], true, w 3)
  , (cd "scaleInternalCall(uint256)" [3], true, w 3000000000000000000)
  , (cd "scalePublicCall(uint256)" [5000000], true, w 5)
  , (cd "powUnchecked(uint8)" [3], true, w 1000)
  , (cd "powUnchecked(uint8)" [78], true, w 73663286101470436611432119930496737173840122674875487684339327936694962880512)
  , (cd "scaleUnchecked(uint256,uint8)" [1606938044258990275541962092341162602522202993782792835301376, 18], true, w 101640884173879735035539287228219800429693193129465502788427407897129314680832)
  , (cd "negPow(uint8)" [3], true, w 115792089237316195423570985008687907853269984665640564039457584007913129638936)
  , (cd "negPow(uint8)" [76], true, w 10000000000000000000000000000000000000000000000000000000000000000000000000000)
  , (cd "negPow(uint8)" [77], false, panic 0x11)
  , (cd "negScale(int256,uint8)" [7, 9], true, w 115792089237316195423570985008687907853269984665640564039457584007913129636352)
  , (cd "negScale(int256,uint8)" [1, 255], true, w 57896044618658097711785492504343953926634992332820282019728792003956564819968)
  , (cd "negScale(int256,uint8)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 255], false, panic 0x11)
  , (cd "folded()" [], true, w 1000000000000000000 ++ w 57896044618658097711785492504343953926634992332820282019728792003956564819968 ++ w 128) ]

def shiftModifierSteps : List Step :=
  [ (cd "shl(uint8)" [0], true, w 1)
  , (cd "shl(uint8)" [9], true, w 512)
  , (cd "shl(uint8)" [255], true, w 57896044618658097711785492504343953926634992332820282019728792003956564819968)
  , (cd "shlSum(uint256,uint8)" [7, 9], true, w 519)
  , (cd "shlSum(uint256,uint8)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 8], false, panic 0x11)
  , (cd "shlNarrowCast(uint8)" [9], true, w 0)
  , (cd "shlNarrowCast(uint8)" [7], true, w 128)
  , (cd "shrLiteral(uint8)" [1], true, w 127)
  , (cd "viaModifier(uint8)" [18], true, w 1000000000000000000)
  , (cd "viaModifier(uint8)" [78], false, panic 0x11)
  , (cd "lastScale()" [], true, w 1000000000000000000) ]

def exponentMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source exponentSteps
def shiftModifierMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source shiftModifierSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.LiteralBaseExponentPinned.importedSourceUnit
def exponentMatch : Except TypeError Bool := exponentMatchOn pinnedSource
def shiftModifierMatch : Except TypeError Bool := shiftModifierMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.LiteralBaseExponentPinned.importedContractAccepted
#guard isOkTrue exponentMatch
#guard isOkTrue shiftModifierMatch

end SolidCore.Solidity.Witness.LiteralBaseExponent
