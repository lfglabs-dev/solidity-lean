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

def member (base : Expr) (name : Name) : Expr := Expr.member base name

def callMember (base : Expr) (name : Name) (args : List Expr) : Expr :=
  Expr.call (Expr.member base name) (args.map Arg.positional)

def asAddress (name : Name) : Expr := conv (Ty.address false) (ident name)

def lengthOf (name : Name) : Expr := member (ident name) "length"

def bytesBinding (name : Name) : VarBinding :=
  { name := some name, ty := some Ty.bytes, location := some DataLocation.memory }

/-- `(bool ok, bytes memory ret) = call;` -/
def declCallResult (ok ret : Name) (call : Expr) : Stmt :=
  Stmt.varDecl
    [ { name := some ok, ty := some Ty.bool, location := none }, bytesBinding ret ]
    (some call)

/-- `abi.decode(bytes.concat(ret, new bytes(32 * n)), (uint256, ...))`: the
    first `n` words of the returndata, zero-padded, as Yul reads them after a
    call whose output area (zeroed before the call) is `32 * n` bytes. -/
def paddedWords (ret : Name) (n : Nat) : Expr :=
  callMember (ident "abi") "decode"
    [ callMember (Expr.typeName Ty.bytes) "concat"
        [ident ret, Expr.newExpr Ty.bytes [Arg.positional (num (32 * n))]]
    , Expr.tuple ((List.replicate n u256).map (fun ty => TupleItem.value (Expr.typeName ty))) ]

def okName : Name := "__solidcore_yul_ok"
def retName : Name := "__solidcore_yul_ret"
def wordName (i : Nat) : Name := "__solidcore_yul_w" ++ toString i
def payloadName : Name := "__solidcore_yul_payload"

end AsmIdiomExpand

open AsmIdiomExpand

/-- The user-defined type at `path`, as the importer names it. -/
def pathExpr : List Name -> Option Expr
  | [] => none
  | path => some (Expr.typeName (Ty.user { segments := path }))

/-- The Yul word of a Solidity value (`YulWordView`). -/
def YulWordView.readExpr (value : Expr) : YulWordView -> Option Expr
  | YulWordView.uint => some (conv u256 value)
  | YulWordView.int => some (conv u256 (conv (Ty.int 256) value))
  | YulWordView.bool => some (flag value)
  | YulWordView.address =>
      some (conv u256 (conv (Ty.uint 160) (conv (Ty.address false) value)))
  | YulWordView.fixedBytes => some (conv u256 (conv (Ty.bytesN 32) value))
  | YulWordView.udvt path inner => do
      let typeExpr ← pathExpr path
      YulWordView.readExpr (Expr.call (Expr.member typeExpr "unwrap") [Arg.positional value]) inner

def YulWordView.read (name : Name) (view : YulWordView) : Option Expr :=
  view.readExpr (ident name)

/-- The Solidity value a Yul word is stored as (`YulTarget`). -/
def YulTarget.write (word : Expr) : YulTarget -> Expr
  | YulTarget.uint256 => word
  | YulTarget.int256 => conv (Ty.int 256) word
  | YulTarget.bytes32 => conv (Ty.bytesN 32) word
  | YulTarget.bool => bin BinaryOp.ne word (num 0)
  | YulTarget.address => conv (Ty.address false) (conv (Ty.uint 160) word)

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
  | _ + 1, YulExpr.ext name view => view.read name
  | fuel + 1, YulExpr.call builtin args => do
      let args ← args.mapM (YulExpr.toSolidityFuel fuel)
      builtin.apply args

def tSlotName (i : Nat) : Name := "__solidcore_yul_tslot" ++ toString i
def tValueName (i : Nat) : Name := "__solidcore_yul_tvalue" ++ toString i

/-- `YulTarget.write` for a word read from transient storage: a `bool`
    target gets `word != 0` (any non-zero word is true, as solc's cleanup of a
    `bool` at each use reads it). -/
def YulTarget.writeLoaded (word : Expr) (target : YulTarget) : Expr :=
  target.write word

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
  -- Transient accesses: compute the operands into fresh `uint256` locals
  -- (Yul evaluates `tstore`'s arguments right to left; they are side-effect
  -- free), then the leaf. The names are unique per nesting depth (`fuel`).
  | fuel + 1, YulStmt.tstore slot value => do
      let slot ← YulExpr.toSolidityFuel fuel slot
      let value ← YulExpr.toSolidityFuel fuel value
      some (Stmt.block
        [ declU256 (tValueName fuel) value
        , declU256 (tSlotName fuel) slot
        , Stmt.asmIdiom (AsmIdiom.transientStore (tSlotName fuel) (tValueName fuel)) ])
  | fuel + 1, YulStmt.assignExtTload name target slot => do
      let slot ← YulExpr.toSolidityFuel fuel slot
      some (Stmt.block
        [ declU256 (tSlotName fuel) slot
        , declU256 (tValueName fuel) (num 0)
        , Stmt.asmIdiom (AsmIdiom.transientLoad (tValueName fuel) (tSlotName fuel))
        , assignStmt (ident name) (target.writeLoaded (ident (tValueName fuel))) ])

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
  | AsmIdiom.revertBytes _ => none
  | AsmIdiom.transientStore _ _ => none
  | AsmIdiom.returnDataSize _ => none
  | AsmIdiom.returnDataCopy _ => none
  | AsmIdiom.callNoOutput success target value? data =>
      let call :=
        match value? with
        | some value =>
            Expr.callWithOptions (Expr.member (asAddress target) "call")
              [CallOption.named "value" (ident value)] [Arg.positional (ident data)]
        | none => callMember (asAddress target) "staticcall" [ident data]
      some (Stmt.block
        [ declCallResult okName retName call
        , assignStmt (ident success) (ident okName) ])
  | AsmIdiom.bubbleReturnData =>
      some (Stmt.block
        [ Stmt.varDecl [bytesBinding payloadName] none
        , Stmt.asmIdiom (AsmIdiom.returnDataCopy payloadName)
        , Stmt.asmIdiom (AsmIdiom.revertBytes payloadName) ])
  | AsmIdiom.transientLoad _ _ => none
  | AsmIdiom.transientYul body => do
      let body ← body.mapM (YulStmt.toSolidityFuel asmIdiomExpandFuel)
      some (AsmIdiomExpand.wrapUnchecked inUnchecked body)
  | AsmIdiom.memoryArrayRetype result store element => do
      -- `bytes32` word to the element type: the inverse of how a set of that
      -- type stores its values (`bytes32(uint256(uint160(a)))`, `bytes32(u)`,
      -- `bytes32(b)`).
      let convert : Expr -> Option Expr := fun word =>
        match element with
        | Ty.bytesN 32 => some word
        | Ty.uint 256 => some (conv u256 word)
        | Ty.address _ => some (conv (Ty.address false) (conv (Ty.uint 160) (conv u256 word)))
        | Ty.bytesN n => if n < 32 && 0 < n then some (conv (Ty.bytesN n) word) else none
        | _ => none
      let i := ident (wordName 0)
      let elementOf ← convert (Expr.index (ident store) i)
      some (Stmt.block
        [ assignStmt (ident result)
            (Expr.newExpr (Ty.array element none) [Arg.positional (lengthOf store)])
        , Stmt.forLoop (some (declU256 (wordName 0) (num 0)))
            (some (bin BinaryOp.lt i (lengthOf store)))
            (some (Expr.unary UnaryOp.preIncrement i))
            (Stmt.block [assignStmt (Expr.index (ident result) i) elementOf]) ])
  | AsmIdiom.panicRevert code =>
      -- `Panic(uint256)` selector (0x4e487b71) followed by the code word.
      some (Stmt.block
        [ Stmt.varDecl [bytesBinding payloadName]
            (some (callMember (ident "abi") "encodeWithSignature"
              [Expr.literal (Literal.string "Panic(uint256)"), conv u256 (ident code)]))
        , Stmt.asmIdiom (AsmIdiom.revertBytes payloadName) ])
  | AsmIdiom.optionalReturnCall token selector args success bubble => do
      let first ← args.head?
      let ok := ident okName
      let w := ident (wordName 0)
      -- The memory word at 0 before the call: the selector in its first 4
      -- bytes, then the first argument's word (an address) from byte 4.
      let prior := bin BinaryOp.bitOr (conv u256 (conv (Ty.bytesN 32) (ident selector)))
        (bin BinaryOp.shr (conv u256 (conv (Ty.uint 160) (asAddress first))) (num 32))
      -- The bytes of that word the returndata did not overwrite.
      let mask := Expr.ternary (isZero (lengthOf retName)) (Expr.unary UnaryOp.bitNot (num 0))
        (bin BinaryOp.sub
          (bin BinaryOp.shl (num 1)
            (bin BinaryOp.mul (num 8) (bin BinaryOp.sub (num 32) (lengthOf retName))))
          (num 1))
      some (Stmt.block
        [ declCallResult okName retName
            (callMember (asAddress token) "call"
              [callMember (ident "abi") "encodeWithSelector" ((selector :: args).map ident)])
        , declU256 (wordName 0) (paddedWords retName 1)
        , Stmt.ifElse (bin BinaryOp.lt (lengthOf retName) (num 32))
            (Stmt.block [assignStmt w (bin BinaryOp.bitOr w (bin BinaryOp.bitAnd prior mask))])
            none
        , assignStmt (ident success) ok
        , Stmt.ifElse
            (Expr.unary UnaryOp.logicalNot (bin BinaryOp.boolAnd ok (bin BinaryOp.eq w (num 1))))
            (Stmt.block
              [ Stmt.ifElse (bin BinaryOp.boolAnd (Expr.unary UnaryOp.logicalNot ok) (ident bubble))
                  (Stmt.block [Stmt.asmIdiom (AsmIdiom.revertBytes retName)]) none
              , assignStmt (ident success)
                  (bin BinaryOp.boolAnd
                    (bin BinaryOp.boolAnd ok (isZero (lengthOf retName)))
                    (bin BinaryOp.gt (member (member (asAddress token) "code") "length") (num 0))) ])
            none ])
  | AsmIdiom.staticcallUint8 token selector success value =>
      let w := ident (wordName 0)
      some (Stmt.block
        [ declCallResult okName retName
            (callMember (asAddress token) "staticcall"
              [callMember (ident "abi") "encodeWithSelector" [ident selector]])
        , declU256 (wordName 0) (paddedWords retName 1)
        , assignStmt (ident success)
            (bin BinaryOp.boolAnd
              (bin BinaryOp.boolAnd (ident okName)
                (bin BinaryOp.ge (lengthOf retName) (num 32)))
              (bin BinaryOp.lt w (num 256)))
        , assignStmt (ident value)
            (Expr.ternary (ident success) (conv (Ty.uint 8) w) (conv (Ty.uint 8) (num 0))) ])
  | AsmIdiom.typedDataHash digest domainSeparator structHash =>
      some (assignStmt (ident digest)
        (builtinCall "keccak256"
          [callMember (ident "abi") "encodePacked"
            [conv (Ty.uint 16) (num 0x1901), ident domainSeparator, ident structHash]]))
  | AsmIdiom.staticcallBoolUint32 target data flag delay =>
      some (Stmt.block
        [ declCallResult okName retName
            (callMember (asAddress target) "staticcall" [ident data])
        , Stmt.ifElse (ident okName)
            (Stmt.block
              [ Stmt.varDecl
                  [ { name := some (wordName 0), ty := some u256, location := none }
                  , { name := some (wordName 1), ty := some u256, location := none } ]
                  (some (paddedWords retName 2))
              , assignStmt (ident flag) (bin BinaryOp.ne (ident (wordName 0)) (num 0))
              , assignStmt (ident delay)
                  (Expr.ternary (isZero (bin BinaryOp.shr (ident (wordName 1)) (num 32)))
                    (conv (Ty.uint 32) (ident (wordName 1)))
                    (conv (Ty.uint 32) (num 0))) ])
            none ])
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
