/-
Memory-free Yul blocks (`AsmIdiom.pureYul`, `docs/assembly-idioms.md`), pinned by
the Forge lane `tests/forge-harness/asm-pure-yul-math`.

The importer rewrites a block made only of single-variable `let`, assignment,
`if` and nested blocks over number literals, Yul locals, value-typed Solidity
locals and the pure word builtins into `AsmIdiom.pureYul`; before typechecking
it is expanded into the same computation in `unchecked` `uint256` Solidity
with Yul's results (division/modulo by zero and `addmod`/`mulmod` by zero give
0, shifts by 256 or more give 0). The lane reaches verbatim OpenZeppelin
Contracts v5.7.0 `SafeCast.toUint(bool)`, `Math.tryMul` and `Math.mul512`
(through `min`, `max`, `ternary`, `saturatingMul`) and made-up blocks covering
every builtin, zero divisors, large shifts, nested scopes, an `if`, reads of
narrow and signed values, `int256`/`bytes32`/`bool` targets, a block inside
`unchecked` and a `let` without a value. The witness replays the Forge test's
steps and compares success and the exact returndata bytes, and pins the
expansion of `SafeCast.toUint`.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace AsmPureYulMathPinned

def importedSourceName : String := "tests/forge-harness/asm-pure-yul-math/src/AsmPureYulMath.sol"

def importedContractDecl0 : ContractDecl :=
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

def importedContractDecl1 : ContractDecl :=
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
    name := some "tryMul",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "success", ty := Ty.bool, location := none }, { name := some "result", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.varDecl [{ name := some "c", ty := Ty.uint 256, location := none }] (some (Expr.binary BinaryOp.mul (Expr.ident "a") (Expr.ident "b"))), Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "success" YulTarget.bool (YulExpr.call YulBuiltin.or [(YulExpr.call YulBuiltin.eq [(YulExpr.call YulBuiltin.div [(YulExpr.ext "c" YulWordView.uint), (YulExpr.ext "a" YulWordView.uint)]), (YulExpr.ext "b" YulWordView.uint)]), (YulExpr.call YulBuiltin.iszero [(YulExpr.ext "a" YulWordView.uint)])]))]), Stmt.expr (Expr.assign (Expr.ident "result") AssignOp.assign (Expr.binary BinaryOp.mul (Expr.ident "c") (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeCast"] }))) "toUint") [Arg.positional (Expr.ident "success")])))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "saturatingMul",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "success", ty := Ty.bool, location := none }, { name := some "result", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.ident "tryMul") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")])), Stmt.returnValues (some (Expr.call (Expr.ident "ternary") [Arg.positional (Expr.ident "success"), Arg.positional (Expr.ident "result"), Arg.positional (Expr.member (Expr.typeName (Ty.uint 256)) "max")]))]) }), (ContractItem.function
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
    name := some "max",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "ternary") [Arg.positional (Expr.binary BinaryOp.gt (Expr.ident "a") (Expr.ident "b")), Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "min",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "ternary") [Arg.positional (Expr.binary BinaryOp.lt (Expr.ident "a") (Expr.ident "b")), Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "WordMathTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "toUintOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "b", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeCast"] }))) "toUint") [Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "minOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "min") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "maxOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "max") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ternaryOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "c", ty := Ty.bool, location := none }, { name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "ternary") [Arg.positional (Expr.ident "c"), Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryMulOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "tryMul") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mul512Of",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "high", ty := Ty.uint 256, location := none }, { name := some "low", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "mul512") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "saturatingMulOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["Math"] }))) "saturatingMul") [Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "b")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ops",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }, { name := some "m", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "q", ty := Ty.uint 256, location := none }, { name := some "r", ty := Ty.uint 256, location := none }, { name := some "am", ty := Ty.uint 256, location := none }, { name := some "mm", ty := Ty.uint 256, location := none }, { name := some "bits", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "q" YulTarget.uint256 (YulExpr.call YulBuiltin.div [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "r" YulTarget.uint256 (YulExpr.call YulBuiltin.mod [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "am" YulTarget.uint256 (YulExpr.call YulBuiltin.addmod [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint), (YulExpr.ext "m" YulWordView.uint)])), (YulStmt.assignExt "mm" YulTarget.uint256 (YulExpr.call YulBuiltin.mulmod [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint), (YulExpr.ext "m" YulWordView.uint)])), (YulStmt.assignExt "bits" YulTarget.uint256 (YulExpr.call YulBuiltin.xor [(YulExpr.call YulBuiltin.and [(YulExpr.ext "a" YulWordView.uint), (YulExpr.call YulBuiltin.not [(YulExpr.ext "b" YulWordView.uint)])]), (YulExpr.call YulBuiltin.or [(YulExpr.call YulBuiltin.shl [(YulExpr.ext "m" YulWordView.uint), (YulExpr.ext "a" YulWordView.uint)]), (YulExpr.call YulBuiltin.shr [(YulExpr.ext "m" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])])]))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "arith",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "s", ty := Ty.uint 256, location := none }, { name := some "d", ty := Ty.uint 256, location := none }, { name := some "p", ty := Ty.uint 256, location := none }, { name := some "c", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "s" YulTarget.uint256 (YulExpr.call YulBuiltin.add [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "d" YulTarget.uint256 (YulExpr.call YulBuiltin.sub [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "p" YulTarget.uint256 (YulExpr.call YulBuiltin.mul [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])), (YulStmt.assignExt "c" YulTarget.uint256 (YulExpr.call YulBuiltin.add [(YulExpr.call YulBuiltin.add [(YulExpr.call YulBuiltin.lt [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)]), (YulExpr.call YulBuiltin.shl [(YulExpr.lit 1), (YulExpr.call YulBuiltin.gt [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])])]), (YulExpr.call YulBuiltin.shl [(YulExpr.lit 2), (YulExpr.call YulBuiltin.eq [(YulExpr.ext "a" YulWordView.uint), (YulExpr.ext "b" YulWordView.uint)])])]))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "branch",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.letVar 0 (some (YulExpr.lit 1))), (YulStmt.ifThen (YulExpr.call YulBuiltin.gt [(YulExpr.ext "x" YulWordView.uint), (YulExpr.lit 10)]) [(YulStmt.letVar 1 (some (YulExpr.call YulBuiltin.mul [(YulExpr.ext "x" YulWordView.uint), (YulExpr.lit 2)]))), (YulStmt.assignVar 0 (YulExpr.call YulBuiltin.add [(YulExpr.var 0), (YulExpr.var 1)]))]), (YulStmt.block [(YulStmt.letVar 2 (some (YulExpr.lit 7))), (YulStmt.assignVar 0 (YulExpr.call YulBuiltin.add [(YulExpr.var 0), (YulExpr.var 2)]))]), (YulStmt.ifThen (YulExpr.call YulBuiltin.iszero [(YulExpr.ext "x" YulWordView.uint)]) [(YulStmt.assignVar 0 (YulExpr.lit 0))]), (YulStmt.assignExt "y" YulTarget.uint256 (YulExpr.var 0))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "views",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 8, location := none }, { name := some "b", ty := Ty.int 16, location := none }, { name := some "c", ty := Ty.address false, location := none }, { name := some "d", ty := Ty.bytesN 4, location := none }, { name := some "e", ty := Ty.bool, location := none }],
    returns := [{ name := some "wa", ty := Ty.uint 256, location := none }, { name := some "wb", ty := Ty.uint 256, location := none }, { name := some "wc", ty := Ty.uint 256, location := none }, { name := some "wd", ty := Ty.uint 256, location := none }, { name := some "we", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "wa" YulTarget.uint256 (YulExpr.ext "a" YulWordView.uint)), (YulStmt.assignExt "wb" YulTarget.uint256 (YulExpr.ext "b" YulWordView.int)), (YulStmt.assignExt "wc" YulTarget.uint256 (YulExpr.ext "c" YulWordView.address)), (YulStmt.assignExt "wd" YulTarget.uint256 (YulExpr.ext "d" YulWordView.fixedBytes)), (YulStmt.assignExt "we" YulTarget.uint256 (YulExpr.ext "e" YulWordView.bool))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "targets",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "i", ty := Ty.int 256, location := none }, { name := some "h", ty := Ty.bytesN 32, location := none }, { name := some "z", ty := Ty.bool, location := none }, { name := some "p", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "i" YulTarget.int256 (YulExpr.call YulBuiltin.not [(YulExpr.ext "x" YulWordView.uint)])), (YulStmt.assignExt "h" YulTarget.bytes32 (YulExpr.call YulBuiltin.shl [(YulExpr.lit 8), (YulExpr.ext "x" YulWordView.uint)])), (YulStmt.assignExt "z" YulTarget.bool (YulExpr.call YulBuiltin.iszero [(YulExpr.ext "x" YulWordView.uint)])), (YulStmt.assignExt "p" YulTarget.bool (YulExpr.call YulBuiltin.and [(YulExpr.call YulBuiltin.gt [(YulExpr.ext "x" YulWordView.uint), (YulExpr.lit 5)]), (YulExpr.call YulBuiltin.lt [(YulExpr.ext "x" YulWordView.uint), (YulExpr.lit 100)])]))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "inUnchecked",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "y") AssignOp.assign (Expr.binary BinaryOp.add (Expr.ident "x") (Expr.literal (Literal.number "1")))), Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.assignExt "y" YulTarget.uint256 (YulExpr.call YulBuiltin.mul [(YulExpr.ext "y" YulWordView.uint), (YulExpr.lit 3)]))])])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "letNoInit",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "y", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.pureYul [(YulStmt.letVar 0 none), (YulStmt.assignExt "y" YulTarget.uint256 (YulExpr.call YulBuiltin.add [(YulExpr.var 0), (YulExpr.ext "x" YulWordView.uint)]))])]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end AsmPureYulMathPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.AsmPureYulMath
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    c.core.context state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "WordMathTarget"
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
  [ (cd "toUintOf(bool)" [0], true, (w 0), [])
  , (cd "toUintOf(bool)" [1], true, (w 1), [])
  , (cd "minOf(uint256,uint256)" [3, 9], true, (w 3), [])
  , (cd "maxOf(uint256,uint256)" [3, 9], true, (w 9), [])
  , (cd "minOf(uint256,uint256)" [9, 3], true, (w 3), [])
  , (cd "maxOf(uint256,uint256)" [9, 3], true, (w 9), [])
  , (cd "minOf(uint256,uint256)" [5, 5], true, (w 5), [])
  , (cd "maxOf(uint256,uint256)" [5, 5], true, (w 5), [])
  , (cd "minOf(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 0), [])
  , (cd "maxOf(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "ternaryOf(bool,uint256,uint256)" [1, 11, 22], true, (w 11), [])
  , (cd "ternaryOf(bool,uint256,uint256)" [0, 11, 22], true, (w 22), [])
  , (cd "ternaryOf(bool,uint256,uint256)" [1, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 0], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "tryMulOf(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 1 ++ w 0), [])
  , (cd "mul512Of(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 0 ++ w 0), [])
  , (cd "saturatingMulOf(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 0), [])
  , (cd "tryMulOf(uint256,uint256)" [7, 6], true, (w 1 ++ w 42), [])
  , (cd "mul512Of(uint256,uint256)" [7, 6], true, (w 0 ++ w 42), [])
  , (cd "saturatingMulOf(uint256,uint256)" [7, 6], true, (w 42), [])
  , (cd "tryMulOf(uint256,uint256)" [340282366920938463463374607431768211456, 340282366920938463463374607431768211456], true, (w 0 ++ w 0), [])
  , (cd "mul512Of(uint256,uint256)" [340282366920938463463374607431768211456, 340282366920938463463374607431768211456], true, (w 1 ++ w 0), [])
  , (cd "saturatingMulOf(uint256,uint256)" [340282366920938463463374607431768211456, 340282366920938463463374607431768211456], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "tryMulOf(uint256,uint256)" [57896044618658097711785492504343953926634992332820282019728792003956564819968, 2], true, (w 0 ++ w 0), [])
  , (cd "mul512Of(uint256,uint256)" [57896044618658097711785492504343953926634992332820282019728792003956564819968, 2], true, (w 1 ++ w 0), [])
  , (cd "saturatingMulOf(uint256,uint256)" [57896044618658097711785492504343953926634992332820282019728792003956564819968, 2], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "tryMulOf(uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 1], true, (w 1 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "mul512Of(uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 1], true, (w 0 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "saturatingMulOf(uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 1], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), [])
  , (cd "ops(uint256,uint256,uint256)" [100, 7, 9], true, (w 14 ++ w 2 ++ w 8 ++ w 7 ++ w 51296), [])
  , (cd "ops(uint256,uint256,uint256)" [100, 0, 0], true, (w 0 ++ w 0 ++ w 0 ++ w 0 ++ w 0), [])
  , (cd "ops(uint256,uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 255], true, (w 1 ++ w 0 ++ w 0 ++ w 0 ++ w 57896044618658097711785492504343953926634992332820282019728792003956564819969), [])
  , (cd "ops(uint256,uint256,uint256)" [5, 3, 256], true, (w 1 ++ w 2 ++ w 8 ++ w 15 ++ w 4), [])
  , (cd "ops(uint256,uint256,uint256)" [1606938044258990275541962092341162602522202993782792835301379, 803469022129495137770981046170581301261101496891396417650688, 300], true, (w 2 ++ w 3 ++ w 267 ++ w 152 ++ w 1606938044258990275541962092341162602522202993782792835301379), [])
  , (cd "ops(uint256,uint256,uint256)" [1, 2, 0], true, (w 0 ++ w 1 ++ w 0 ++ w 0 ++ w 2), [])
  , (cd "arith(uint256,uint256)" [1, 2], true, (w 3 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 2 ++ w 1), [])
  , (cd "arith(uint256,uint256)" [2, 1], true, (w 3 ++ w 1 ++ w 2 ++ w 2), [])
  , (cd "arith(uint256,uint256)" [4, 4], true, (w 8 ++ w 0 ++ w 16 ++ w 4), [])
  , (cd "arith(uint256,uint256)" [0, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 1 ++ w 0 ++ w 1), [])
  , (cd "arith(uint256,uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639934 ++ w 0 ++ w 1 ++ w 4), [])
  , (cd "branch(uint256)" [0], true, (w 0), [])
  , (cd "branch(uint256)" [1], true, (w 8), [])
  , (cd "branch(uint256)" [10], true, (w 8), [])
  , (cd "branch(uint256)" [11], true, (w 30), [])
  , (cd "branch(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 6), [])
  , (cd "views(uint8,int16,address,bytes4,bool)" [0, 0, 0, 0, 0], true, (w 0 ++ w 0 ++ w 0 ++ w 0 ++ w 0), [])
  , (cd "views(uint8,int16,address,bytes4,bool)" [255, 115792089237316195423570985008687907853269984665640564039457584007913129639935, 12648430, 8234104107246695022420661102507966550300666591269321702959126607540084801536, 1], true, (w 255 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 12648430 ++ w 8234104107246695022420661102507966550300666591269321702959126607540084801536 ++ w 1), [])
  , (cd "views(uint8,int16,address,bytes4,bool)" [7, 115792089237316195423570985008687907853269984665640564039457584007913129607168, 1461501637330902918203684832716283019655932542975, 115792089210356248756420345214020892766250353992003419616917011526809519390720, 0], true, (w 7 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129607168 ++ w 1461501637330902918203684832716283019655932542975 ++ w 115792089210356248756420345214020892766250353992003419616917011526809519390720 ++ w 0), [])
  , (cd "views(uint8,int16,address,bytes4,bool)" [1, 32767, 1, 26959946667150639794667015087019630673637144422540572481103610249216, 1], true, (w 1 ++ w 32767 ++ w 1 ++ w 26959946667150639794667015087019630673637144422540572481103610249216 ++ w 1), [])
  , (cd "targets(uint256)" [0], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 0 ++ w 1 ++ w 0), [])
  , (cd "targets(uint256)" [5], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639930 ++ w 1280 ++ w 0 ++ w 0), [])
  , (cd "targets(uint256)" [6], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639929 ++ w 1536 ++ w 0 ++ w 1), [])
  , (cd "targets(uint256)" [99], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639836 ++ w 25344 ++ w 0 ++ w 1), [])
  , (cd "targets(uint256)" [100], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639835 ++ w 25600 ++ w 0 ++ w 0), [])
  , (cd "targets(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 0 ++ w 115792089237316195423570985008687907853269984665640564039457584007913129639680 ++ w 0 ++ w 0), [])
  , (cd "inUnchecked(uint256)" [0], true, (w 3), [])
  , (cd "inUnchecked(uint256)" [4], true, (w 15), [])
  , (cd "inUnchecked(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 0), [])
  , (cd "letNoInit(uint256)" [0], true, (w 0), [])
  , (cd "letNoInit(uint256)" [9], true, (w 9), [])
  , (cd "letNoInit(uint256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639935), []) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.AsmPureYulMathPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

/-- `SafeCast.toUint`'s block `u := iszero(iszero(b))` expands to one
    assignment of `u`, wrapped in `unchecked` unless it already sits in an
    `unchecked` block (solc rejects nested `unchecked`). -/
def toUintIdiom : AsmIdiom :=
  AsmIdiom.pureYul [YulStmt.assignExt "u" YulTarget.uint256
    (YulExpr.call YulBuiltin.iszero
      [YulExpr.call YulBuiltin.iszero [YulExpr.ext "b" YulWordView.bool]])]

def expansionShape : Option Stmt -> Bool
  | some (Stmt.unchecked (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "u") AssignOp.assign _)])) => true
  | _ => false

def expansionInUncheckedShape : Option Stmt -> Bool
  | some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "u") AssignOp.assign _)]) => true
  | _ => false

#guard expansionShape (toUintIdiom.expand? false)
#guard expansionInUncheckedShape (toUintIdiom.expand? true)
-- a builtin with the wrong arity does not expand (and is then rejected)
#guard (AsmIdiom.pureYul [YulStmt.assignExt "u" YulTarget.uint256
    (YulExpr.call YulBuiltin.add [YulExpr.lit 1])]).expand? false |>.isNone
#guard SolidCore.Solidity.SolcAstImport.AsmPureYulMathPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.AsmPureYulMath

