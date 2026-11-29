/-
Expansion of inline-assembly idioms into ordinary Solidity
(`docs/assembly-idioms.md`, "Expanded idioms").

Most recognised idioms mean something Solidity itself can say: a word
computation, an external call with a particular returndata rule, a revert.
Their meaning is given here, once, as surface Solidity statements, and
`SourceUnit.expandAsmIdioms` replaces each such `Stmt.asmIdiom` by its
expansion before typechecking. Every later stage (typing, lowering,
evaluation) then handles only constructs it already has, so an expanded idiom
needs no typing rule, lowering case or interpreter arm of its own.

Idioms whose meaning has no Solidity spelling (`storageSlotBind`: re-pointing
a storage pointer at a slot) are leaves: `AsmIdiom.expand?` returns `none`
and they keep their own typing and lowering rules.

Names introduced by an expansion start with `__solidcore_yul_`, which no
accepted program uses for a visible declaration in practice; they are scoped
to the block that replaces the assembly statement.
-/
import SolidCore.Solidity.Ast

namespace SolidCore
namespace Solidity

namespace AsmIdiomExpand

def u256 : Ty := Ty.uint 256

def ident (name : Name) : Expr := Expr.ident name

/-- `uint256(n)`: every word literal of an expansion is typed `uint256`. -/
def num (n : Nat) : Expr :=
  Expr.call (Expr.typeName u256) [Arg.positional (Expr.literal (Literal.number (toString n)))]

def conv (ty : Ty) (e : Expr) : Expr :=
  Expr.call (Expr.typeName ty) [Arg.positional e]

def bin (op : BinaryOp) (a b : Expr) : Expr := Expr.binary op a b

def isZero (e : Expr) : Expr := bin BinaryOp.eq e (num 0)

/-- A Yul truth value (`1` / `0`) of a Solidity `bool`. -/
def flag (c : Expr) : Expr := Expr.ternary c (num 1) (num 0)

def builtinCall (name : Name) (args : List Expr) : Expr :=
  Expr.call (Expr.ident name) (args.map Arg.positional)

def yulLocalName (index : Nat) : Name :=
  "__solidcore_yul_" ++ toString index

def assignStmt (target : Expr) (value : Expr) : Stmt :=
  Stmt.expr (Expr.assign target AssignOp.assign value)

def declU256 (name : Name) (value : Expr) : Stmt :=
  Stmt.varDecl [{ name := some name, ty := some u256, location := none }] (some value)

end AsmIdiomExpand

open AsmIdiomExpand

/-- The Yul word of a Solidity variable (`YulWordView`). -/
def YulWordView.read (name : Name) : YulWordView -> Expr
  | YulWordView.uint => conv u256 (ident name)
  | YulWordView.int => conv u256 (conv (Ty.int 256) (ident name))
  | YulWordView.bool => flag (ident name)
  | YulWordView.address =>
      conv u256 (conv (Ty.uint 160) (conv (Ty.address false) (ident name)))
  | YulWordView.fixedBytes => conv u256 (conv (Ty.bytesN 32) (ident name))

/-- The Solidity value a Yul word is stored as (`YulTarget`). -/
def YulTarget.write (word : Expr) : YulTarget -> Expr
  | YulTarget.uint256 => word
  | YulTarget.int256 => conv (Ty.int 256) word
  | YulTarget.bytes32 => conv (Ty.bytesN 32) word
  | YulTarget.bool => bin BinaryOp.ne word (num 0)

/-- Each builtin as an `unchecked` `uint256` Solidity expression with the
    Yul result for EVERY argument: `div`/`mod`/`addmod`/`mulmod` by zero give
    `0` (Solidity would panic), shifts by 256 or more give `0`, comparisons
    give `1`/`0`. Arguments are side-effect free, so Yul's right-to-left
    argument order is not observable and an argument may be repeated. -/
def YulBuiltin.apply : YulBuiltin -> List Expr -> Option Expr
  | YulBuiltin.add, [a, b] => some (bin BinaryOp.add a b)
  | YulBuiltin.sub, [a, b] => some (bin BinaryOp.sub a b)
  | YulBuiltin.mul, [a, b] => some (bin BinaryOp.mul a b)
  | YulBuiltin.div, [a, b] => some (Expr.ternary (isZero b) (num 0) (bin BinaryOp.div a b))
  | YulBuiltin.mod, [a, b] => some (Expr.ternary (isZero b) (num 0) (bin BinaryOp.mod a b))
  | YulBuiltin.addmod, [a, b, m] =>
      some (Expr.ternary (isZero m) (num 0) (builtinCall "addmod" [a, b, m]))
  | YulBuiltin.mulmod, [a, b, m] =>
      some (Expr.ternary (isZero m) (num 0) (builtinCall "mulmod" [a, b, m]))
  | YulBuiltin.lt, [a, b] => some (flag (bin BinaryOp.lt a b))
  | YulBuiltin.gt, [a, b] => some (flag (bin BinaryOp.gt a b))
  | YulBuiltin.eq, [a, b] => some (flag (bin BinaryOp.eq a b))
  | YulBuiltin.iszero, [a] => some (flag (isZero a))
  | YulBuiltin.and, [a, b] => some (bin BinaryOp.bitAnd a b)
  | YulBuiltin.or, [a, b] => some (bin BinaryOp.bitOr a b)
  | YulBuiltin.xor, [a, b] => some (bin BinaryOp.bitXor a b)
  | YulBuiltin.not, [a] => some (Expr.unary UnaryOp.bitNot a)
  | YulBuiltin.shl, [s, v] =>
      some (Expr.ternary (bin BinaryOp.lt s (num 256)) (bin BinaryOp.shl v s) (num 0))
  | YulBuiltin.shr, [s, v] =>
      some (Expr.ternary (bin BinaryOp.lt s (num 256)) (bin BinaryOp.shr v s) (num 0))
  | _, _ => none

def YulExpr.toSolidityFuel : Nat -> YulExpr -> Option Expr
  | 0, _ => none
  | _ + 1, YulExpr.lit word => some (num word)
  | _ + 1, YulExpr.var index => some (ident (yulLocalName index))
  | _ + 1, YulExpr.ext name view => some (view.read name)
  | fuel + 1, YulExpr.call builtin args => do
      let args ← args.mapM (YulExpr.toSolidityFuel fuel)
      builtin.apply args

def YulStmt.toSolidityFuel : Nat -> YulStmt -> Option Stmt
  | 0, _ => none
  | fuel + 1, YulStmt.letVar index value? => do
      let value ← match value? with
        | some value => YulExpr.toSolidityFuel fuel value
        | none => some (num 0)
      some (declU256 (yulLocalName index) value)
  | fuel + 1, YulStmt.assignVar index value => do
      let value ← YulExpr.toSolidityFuel fuel value
      some (assignStmt (ident (yulLocalName index)) value)
  | fuel + 1, YulStmt.assignExt name target value => do
      let value ← YulExpr.toSolidityFuel fuel value
      some (assignStmt (ident name) (target.write value))
  | fuel + 1, YulStmt.ifThen cond body => do
      let cond ← YulExpr.toSolidityFuel fuel cond
      let body ← body.mapM (YulStmt.toSolidityFuel fuel)
      some (Stmt.ifElse (bin BinaryOp.ne cond (num 0)) (Stmt.block body) none)
  | fuel + 1, YulStmt.block body => do
      let body ← body.mapM (YulStmt.toSolidityFuel fuel)
      some (Stmt.block body)

def asmIdiomExpandFuel : Nat := 1024

/-- Wrap arithmetic in `unchecked` unless the idiom already sits in an
    `unchecked` block (solc rejects nested `unchecked` blocks). -/
def AsmIdiomExpand.wrapUnchecked (inUnchecked : Bool) (body : List Stmt) : Stmt :=
  if inUnchecked then Stmt.block body else Stmt.unchecked (Stmt.block body)

/-- The Solidity meaning of an expandable idiom; `none` for a leaf idiom
    (kept as `Stmt.asmIdiom`, with its own typing and lowering rules) and for
    a malformed payload (also kept, and then rejected by the typechecker). -/
def AsmIdiom.expand? (inUnchecked : Bool) : AsmIdiom -> Option Stmt
  | AsmIdiom.storageSlotBind _ _ => none
  | AsmIdiom.storageSlotBindVar _ _ => none
  | AsmIdiom.pureYul body => do
      let body ← body.mapM (YulStmt.toSolidityFuel asmIdiomExpandFuel)
      some (AsmIdiomExpand.wrapUnchecked inUnchecked body)

mutual

def Stmt.expandAsmIdiomsFuel : Nat -> Bool -> Stmt -> Stmt
  | 0, _, stmt => stmt
  | fuel + 1, inUnchecked, stmt =>
      match stmt with
      | Stmt.asmIdiom idiom =>
          match idiom.expand? inUnchecked with
          | some expanded => expanded
          | none => Stmt.asmIdiom idiom
      | Stmt.block stmts =>
          Stmt.block (stmts.map (Stmt.expandAsmIdiomsFuel fuel inUnchecked))
      | Stmt.ifElse cond thenStmt elseStmt? =>
          Stmt.ifElse cond (Stmt.expandAsmIdiomsFuel fuel inUnchecked thenStmt)
            (elseStmt?.map (Stmt.expandAsmIdiomsFuel fuel inUnchecked))
      | Stmt.whileLoop cond body =>
          Stmt.whileLoop cond (Stmt.expandAsmIdiomsFuel fuel inUnchecked body)
      | Stmt.doWhile body cond =>
          Stmt.doWhile (Stmt.expandAsmIdiomsFuel fuel inUnchecked body) cond
      | Stmt.forLoop init? cond? post? body =>
          Stmt.forLoop (init?.map (Stmt.expandAsmIdiomsFuel fuel inUnchecked)) cond? post?
            (Stmt.expandAsmIdiomsFuel fuel inUnchecked body)
      | Stmt.tryCatch call clauses =>
          Stmt.tryCatch call (clauses.map (CatchClause.expandAsmIdiomsFuel fuel inUnchecked))
      | Stmt.tryCatchReturns call returns success clauses =>
          Stmt.tryCatchReturns call returns
            (Stmt.expandAsmIdiomsFuel fuel inUnchecked success)
            (clauses.map (CatchClause.expandAsmIdiomsFuel fuel inUnchecked))
      | Stmt.unchecked body =>
          Stmt.unchecked (Stmt.expandAsmIdiomsFuel fuel true body)
      | other => other

def CatchClause.expandAsmIdiomsFuel : Nat -> Bool -> CatchClause -> CatchClause
  | 0, _, clause => clause
  | fuel + 1, inUnchecked, CatchClause.clause name params body =>
      CatchClause.clause name params (Stmt.expandAsmIdiomsFuel fuel inUnchecked body)

end

def Stmt.expandAsmIdioms (stmt : Stmt) : Stmt :=
  Stmt.expandAsmIdiomsFuel asmIdiomExpandFuel false stmt

def FunctionDecl.expandAsmIdioms (decl : FunctionDecl) : FunctionDecl :=
  { decl with body := decl.body.map Stmt.expandAsmIdioms }

def ModifierDecl.expandAsmIdioms (decl : ModifierDecl) : ModifierDecl :=
  { decl with body := decl.body.map Stmt.expandAsmIdioms }

def ContractItem.expandAsmIdioms : ContractItem -> ContractItem
  | ContractItem.function decl => ContractItem.function decl.expandAsmIdioms
  | ContractItem.modifierDecl decl => ContractItem.modifierDecl decl.expandAsmIdioms
  | item => item

def ContractDecl.expandAsmIdioms (decl : ContractDecl) : ContractDecl :=
  { decl with items := decl.items.map ContractItem.expandAsmIdioms }

def SourceItem.expandAsmIdioms : SourceItem -> SourceItem
  | SourceItem.contract decl => SourceItem.contract decl.expandAsmIdioms
  | SourceItem.freeFunction decl => SourceItem.freeFunction decl.expandAsmIdioms
  | item => item

/-- Replace every expandable `Stmt.asmIdiom` of the unit by its Solidity
    meaning (`AsmIdiom.expand?`). Applied by `SourceUnit.checkWithEvmVersion`
    before any check, so the checked source (and everything lowered from it)
    carries the expansion. -/
def SourceUnit.expandAsmIdioms (source : SourceUnit) : SourceUnit :=
  { source with items := source.items.map SourceItem.expandAsmIdioms }

end Solidity
end SolidCore
