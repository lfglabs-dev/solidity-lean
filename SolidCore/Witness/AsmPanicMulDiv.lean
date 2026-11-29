/-
OpenZeppelin `Panic.panic(code)` (`AsmIdiom.panicRevert`,
`docs/assembly-idioms.md`), pinned by the Forge lane
`tests/forge-harness/asm-panic-muldiv`.

The block `mstore(0x00, 0x4e487b71) mstore(0x20, code) revert(0x1c, 0x24)`
(with `code` a `uint256` local) expands to
`bytes memory p = abi.encodeWithSignature("Panic(uint256)", code);` followed
by the leaf `AsmIdiom.revertBytes p`, lowered to the core statement
`revertBytes`, which reverts with exactly those bytes. The lane reaches it
directly (codes 0, 1, 0x32, 0x99, 2^256-1, and a library constant) and through
verbatim OpenZeppelin Contracts v5.7.0 `Math.mulDiv` (division by zero,
result overflow), whose 512-bit path also runs the `pureYul` blocks inside
`unchecked`. The witness replays the Forge test's steps and compares success
and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace AsmPanicMulDivPinned

def importedSourceName : String := "tests/forge-harness/asm-panic-muldiv/src/AsmPanicMulDiv.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "Panic"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "GENERIC",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x00")) }), (ContractItem.stateVar
  { name := "ASSERT",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x01")) }), (ContractItem.stateVar
  { name := "UNDER_OVERFLOW",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x11")) }), (ContractItem.stateVar
  { name := "DIVISION_BY_ZERO",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x12")) }), (ContractItem.stateVar
  { name := "ENUM_CONVERSION_ERROR",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x21")) }), (ContractItem.stateVar
  { name := "STORAGE_ENCODING_ERROR",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x22")) }), (ContractItem.stateVar
  { name := "EMPTY_ARRAY_POP",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x31")) }), (ContractItem.stateVar
  { name := "ARRAY_OUT_OF_BOUNDS",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x32")) }), (ContractItem.stateVar
  { name := "RESOURCE_ERROR",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x41")) }), (ContractItem.stateVar
  { name := "INVALID_INTERNAL_FUNCTION",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x51")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "panic",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "code", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.panicRevert "code")]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "SafeCast"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "SafeCastOverflowedUintDowncast",
    params := [{ name := some "bits", ty := Ty.uint 8, location := none }, { name := some "value", ty := Ty.uint 256, location := none }] }), (ContractItem.errorDecl
  { name := "SafeCastOverflowedIntToUint",
    params := [{ name := some "value", ty := Ty.int 256, location := none }] }), (ContractItem.errorDecl
  { name := "SafeCastOverflowedIntDowncast",
    params := [{ name := some "bits", ty := Ty.uint 8, location := none }, { name := some "value", ty := Ty.int 256, location := none }] }), (ContractItem.errorDecl
  { name := "SafeCastOverflowedUintToInt",
    params := [{ name := some "value", ty := Ty.uint 256, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "toUint",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bool, location := none }],
    returns := [{ name := some "u", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "u" YulTarget.uint256 (YulExpr.call YulBuiltin.iszero [(YulExpr.call YulBuiltin.iszero [(YulExpr.ext "b" YulWordView.bool)])]))])]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.library
  name := "Math"
  abstract := false
  bases := []
  items := [(ContractItem.enumDecl
  { name := "Rounding",
    cases := ["Floor", "Ceil", "Trunc", "Expand"] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mul512",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "high", ty := Ty.uint 256, location := none }, { name := some "low", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.letVar 0 (some (YulExpr.call YulBuiltin.mulmod [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint), (YulExpr.call YulBuiltin.not [(YulExpr.lit 0)])]))), (YulStmt.assignExt "low" YulTarget.uint256 (YulExpr.call YulBuiltin.mul [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "high" YulTarget.uint256 (YulExpr.call YulBuiltin.sub [(YulExpr.call YulBuiltin.sub [(YulExpr.var 0), (YulExpr.ext "low" YulWordView.uint)]), (YulExpr.call YulBuiltin.lt [(YulExpr.var 0), (YulExpr.ext "low" YulWordView.uint)])]))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ternary",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "condition", ty := Ty.bool, location := none }, { name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.bitXor (Expr.ident "b") (Expr.binary BinaryOp.mul (Expr.binary BinaryOp.bitXor (Expr.ident "a") (Expr.ident "b")) (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeCast"] }))) "toUint") [Arg.positional (Expr.ident "condition")]))))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mulDiv",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }, { name := some "denominator", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "result", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.varDecl [{ name := some "high", ty := Ty.uint 256, location := none }, { name := some "low", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.ident "mul512") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "y")])), Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "high") (Expr.literal (Literal.number "0"))) (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.div (Expr.ident "low") (Expr.ident "denominator")))]) none, Stmt.ifElse (Expr.binary BinaryOp.le (Expr.ident "denominator") (Expr.ident "high")) (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "panic") [Arg.positional (Expr.call (Expr.ident "ternary") [Arg.positional (Expr.binary BinaryOp.eq (Expr.ident "denominator") (Expr.literal (Literal.number "0"))), Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "DIVISION_BY_ZERO"), Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "UNDER_OVERFLOW")])])]) none, Stmt.varDecl [{ name := some "remainder", ty := Ty.uint 256, location := none }] none, Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "remainder" YulTarget.uint256 (YulExpr.call YulBuiltin.mulmod [(YulExpr.ext "x" YulWordView.uint), (YulExpr.ext "y" YulWordView.uint), (YulExpr.ext "denominator" YulWordView.uint)])), (YulStmt.assignExt "high" YulTarget.uint256 (YulExpr.call YulBuiltin.sub [(YulExpr.ext "high" YulWordView.uint), (YulExpr.call YulBuiltin.gt [(YulExpr.ext "remainder" YulWordView.uint), (YulExpr.ext "low" YulWordView.uint)])])), (YulStmt.assignExt "low" YulTarget.uint256 (YulExpr.call YulBuiltin.sub [(YulExpr.ext "low" YulWordView.uint), (YulExpr.ext "remainder" YulWordView.uint)]))]), Stmt.varDecl [{ name := some "twos", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.bitAnd (Expr.ident "denominator") (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "0")) (Expr.ident "denominator")))), Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "denominator" YulTarget.uint256 (YulExpr.call YulBuiltin.div [(YulExpr.ext "denominator" YulWordView.uint), (YulExpr.ext "twos" YulWordView.uint)])), (YulStmt.assignExt "low" YulTarget.uint256 (YulExpr.call YulBuiltin.div [(YulExpr.ext "low" YulWordView.uint), (YulExpr.ext "twos" YulWordView.uint)])), (YulStmt.assignExt "twos" YulTarget.uint256 (YulExpr.call YulBuiltin.add [(YulExpr.call YulBuiltin.div [(YulExpr.call YulBuiltin.sub [(YulExpr.lit 0), (YulExpr.ext "twos" YulWordView.uint)]), (YulExpr.ext "twos" YulWordView.uint)]), (YulExpr.lit 1)]))]), Stmt.expr (Expr.assign (Expr.ident "low") AssignOp.bitOrAssign (Expr.binary BinaryOp.mul (Expr.ident "high") (Expr.ident "twos"))), Stmt.varDecl [{ name := some "inverse", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.bitXor (Expr.binary BinaryOp.mul (Expr.literal (Literal.number "3")) (Expr.ident "denominator")) (Expr.literal (Literal.number "2")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "inverse") AssignOp.mulAssign (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "2")) (Expr.binary BinaryOp.mul (Expr.ident "denominator") (Expr.ident "inverse")))), Stmt.expr (Expr.assign (Expr.ident "result") AssignOp.assign (Expr.binary BinaryOp.mul (Expr.ident "low") (Expr.ident "inverse"))), Stmt.returnValues (some (Expr.ident "result"))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mulDiv",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }, { name := some "denominator", ty := Ty.uint 256, location := none }, { name := some "rounding", ty := Ty.user ({ segments := ["Rounding"] }), location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.call (Expr.ident "mulDiv") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "y"), Arg.positional (Expr.ident "denominator")]) (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeCast"] }))) "toUint") [Arg.positional (Expr.binary BinaryOp.boolAnd (Expr.call (Expr.ident "unsignedRoundsUp") [Arg.positional (Expr.ident "rounding")]) (Expr.binary BinaryOp.gt (Expr.call (Expr.ident "mulmod") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "y"), Arg.positional (Expr.ident "denominator")]) (Expr.literal (Literal.number "0"))))])))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "unsignedRoundsUp",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "rounding", ty := Ty.user ({ segments := ["Rounding"] }), location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.eq (Expr.binary BinaryOp.mod (Expr.call (Expr.typeName (Ty.uint 8)) [Arg.positional (Expr.ident "rounding")]) (Expr.literal (Literal.number "2"))) (Expr.literal (Literal.number "1"))))]) })] }

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.contract
  name := "RatioTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "mulDivOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "mulDiv") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "y"), Arg.positional (Expr.ident "d")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mulDivUp",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }, { name := some "y", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "mulDiv") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.ident "y"), Arg.positional (Expr.ident "d"), Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math", "Rounding"] }))) "Ceil")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "panicOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "code", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "panic") [Arg.positional (Expr.ident "code")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "guarded",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "x") (Expr.literal (Literal.number "0"))) (Stmt.expr (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "panic") [Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["Panic"] }))) "EMPTY_ARRAY_POP")])) none, Stmt.returnValues (some (Expr.binary BinaryOp.sub (Expr.ident "x") (Expr.literal (Literal.number "1"))))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl3

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end AsmPanicMulDivPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.AsmPanicMulDiv
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

/-- Accounts with code seen by the contract (a high-level call checks the
    target's code size first, as solc does). -/
def calleeCodes : List (Nat × List Nat) := []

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
  let c ← CheckedProgram.contract p "RatioTarget"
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
  [ (cd "mulDivOf(uint256,uint256,uint256)" [6, 7, 4], true, (w 10), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [6, 7, 4], true, (w 11), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 2, 3], true, (w 77194726158210796949047323339125271902179989777093709359638389338608753093290), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 2, 3], true, (w 77194726158210796949047323339125271902179989777093709359638389338608753093290), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [1606938044258990275541962092341162602522202993782792835301376, 1267650600228229401496703205376, 1152921504606846977], true, (w 1766847064778384328050801959877029658798364865510225646253752634782515200), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [1606938044258990275541962092341162602522202993782792835301376, 1267650600228229401496703205376, 1152921504606846977], true, (w 1766847064778384328050801959877029658798364865510225646253752634782515201), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [12345, 0, 7], true, (w 0), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [12345, 0, 7], true, (w 0), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [5, 5, 0], false, (sel "Panic(uint256)" ++ w 18), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [5, 5, 0], false, (sel "Panic(uint256)" ++ w 18), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 1], false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 1], false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [340282366920938463463374607431768211456, 340282366920938463463374607431768211456, 2], true, (w 57896044618658097711785492504343953926634992332820282019728792003956564819968), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [340282366920938463463374607431768211456, 340282366920938463463374607431768211456, 2], true, (w 57896044618658097711785492504343953926634992332820282019728792003956564819968), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639934], false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639934], false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "mulDivOf(uint256,uint256,uint256)" [3, 3, 1], true, (w 9), [])
  , (cd "mulDivUp(uint256,uint256,uint256)" [3, 3, 1], true, (w 9), [])
  , (cd "panicOf(uint256)" [0], false, (sel "Panic(uint256)" ++ w 0), [])
  , (cd "panicOf(uint256)" [1], false, (sel "Panic(uint256)" ++ w 1), [])
  , (cd "panicOf(uint256)" [50], false, (sel "Panic(uint256)" ++ w 50), [])
  , (cd "panicOf(uint256)" [153], false, (sel "Panic(uint256)" ++ w 153), [])
  , (cd "panicOf(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], false, (sel "Panic(uint256)" ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "guarded(uint256)" [0], false, (sel "Panic(uint256)" ++ w 49), [])
  , (cd "guarded(uint256)" [9], true, (w 8), []) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.AsmPanicMulDivPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.AsmPanicMulDivPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.AsmPanicMulDiv

