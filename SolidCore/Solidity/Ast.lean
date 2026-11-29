/-
Surface Solidity AST (Phase 3, sub-step b split out of Interface.lean).

Pure pre-validity AST types (expressions, statements, declarations, source
units). Elaboration to the executable core and the (Phase 4) observation layer
live in Interface.lean, which imports this module.
-/
import SolidCore.Solidity.Shared.Precompile
import SolidCore.Solidity.Shared.Word

namespace SolidCore
namespace Solidity

abbrev Word := SolidCore.Solidity.Shared.Word
abbrev Byte := Nat
abbrev Name := String

def internalFunctionPointerPanicName : Name :=
  "__solidcore_internal_function_pointer_panic"

def internalFunctionPointerPanicCode : Word := 0x51

structure SourceSpan where
  file : Option String := none
  startByte : Nat := 0
  stopByte : Nat := 0
  deriving Repr

inductive Visibility where
  | public_
  | private_
  | internal_
  | external_
  deriving Repr, BEq

inductive StateMutability where
  | pure
  | view
  | nonpayable
  | payable
  deriving Repr, BEq

inductive DataLocation where
  | storage
  | memory
  | calldata
  deriving Repr, BEq

inductive ContractKind where
  | contract
  | interface
  | library
  deriving Repr, BEq

inductive FunctionKind where
  | function
  | constructor
  | receive
  | fallback
  deriving Repr, BEq

inductive VarMutability where
  | mutable
  | transient
  | constant
  | immutable
  deriving Repr, BEq

structure Path where
  segments : List Name
  deriving Repr, BEq

inductive Ty where
  | bool
  | address : Bool -> Ty
  | uint : Nat -> Ty
  | int : Nat -> Ty
  | fixed : Nat -> Nat -> Ty
  | ufixed : Nat -> Nat -> Ty
  | bytesN : Nat -> Ty
  | bytes
  | string
  | fixedBytes : Nat -> Ty
  | array : Ty -> Option Nat -> Ty
  | mapping : Ty -> Ty -> Ty
  | tuple : List Ty -> Ty
  | struct : Path -> List Ty -> Ty
  | user : Path -> Ty
  -- BUG#6 (library-qualified signatures): the resolved enum type carries its
  -- CANONICAL (declaring-scope-qualified) source path alongside the member
  -- bound. solc renders enum params in public/external LIBRARY signatures by
  -- canonical name (`isOff(Lib.Mode)`), not by the external-ABI `uint8` form.
  | enum : Path -> Nat -> Ty
  | functionWithLocations :
      List Ty -> List (Option DataLocation) ->
      List Ty -> List (Option DataLocation) ->
      StateMutability -> Visibility -> Ty
  deriving Repr, BEq

def Ty.function (params returns : List Ty)
    (mutability : StateMutability) (visibility : Visibility) : Ty :=
  Ty.functionWithLocations params (List.replicate params.length none)
    returns (List.replicate returns.length none) mutability visibility

def Ty.validFixedPointShape (bits decimals : Nat) : Bool :=
  8 <= bits && bits <= 256 && bits % 8 == 0 && decimals <= 80

def Ty.fixedPointImplicitlyConvertible
    (actualSigned : Bool) (actualBits actualDecimals : Nat)
    (expectedSigned : Bool) (expectedBits expectedDecimals : Nat) : Bool :=
  actualDecimals <= expectedDecimals &&
    if actualSigned == expectedSigned then
      actualBits <= expectedBits
    else
      !actualSigned && expectedSigned && actualBits < expectedBits

def Ty.commonFixedPoint?
    (leftSigned : Bool) (leftBits leftDecimals : Nat)
    (rightSigned : Bool) (rightBits rightDecimals : Nat) : Option Ty :=
  let decimals := max leftDecimals rightDecimals
  if leftSigned == rightSigned then
    let bits := max leftBits rightBits
    if Ty.validFixedPointShape bits decimals then
      if leftSigned then some (Ty.fixed bits decimals)
      else some (Ty.ufixed bits decimals)
    else
      none
  else
    let signedBits := if leftSigned then leftBits else rightBits
    let unsignedBits := if leftSigned then rightBits else leftBits
    let bits := max signedBits (unsignedBits + 8)
    if Ty.validFixedPointShape bits decimals then
      some (Ty.fixed bits decimals)
    else
      none

structure Parameter where
  name : Option Name := none
  ty : Ty
  location : Option DataLocation := none
  deriving Repr

inductive UnitDenomination where
  | wei
  | gwei
  | ether
  | seconds
  | minutes
  | hours
  | days
  | weeks
  deriving Repr, BEq

namespace UnitDenomination

def factor : UnitDenomination -> Nat
  | UnitDenomination.wei => 1
  | UnitDenomination.gwei => 1000000000
  | UnitDenomination.ether => 1000000000000000000
  | UnitDenomination.seconds => 1
  | UnitDenomination.minutes => 60
  | UnitDenomination.hours => 3600
  | UnitDenomination.days => 86400
  | UnitDenomination.weeks => 604800

end UnitDenomination

inductive Literal where
  | bool : Bool -> Literal
  | number : String -> Literal
  | unitNumber : String -> UnitDenomination -> Literal
  | string : String -> Literal
  | hexString : String -> Literal
  | unicodeString : String -> Literal
  | address : Word -> Literal
  | bytes : List Byte -> Literal
  deriving Repr

inductive UnaryOp where
  | logicalNot
  | bitNot
  | neg
  | delete
  | preIncrement
  | preDecrement
  | postIncrement
  | postDecrement
  deriving Repr, BEq

inductive BinaryOp where
  | add
  | sub
  | mul
  | div
  | mod
  | exp
  | bitAnd
  | bitOr
  | bitXor
  | shl
  | shr
  | sar
  | lt
  | gt
  | le
  | ge
  | eq
  | ne
  | boolAnd
  | boolOr
  deriving Repr, BEq

inductive UsingOperator where
  | unary : UnaryOp -> UsingOperator
  | binary : BinaryOp -> UsingOperator
  deriving Repr, BEq

inductive AssignOp where
  | assign
  | addAssign
  | subAssign
  | mulAssign
  | divAssign
  | modAssign
  | bitAndAssign
  | bitOrAssign
  | bitXorAssign
  | shlAssign
  | shrAssign
  | sarAssign
  deriving Repr

mutual

inductive Expr where
  | literal : Literal -> Expr
  | ident : Name -> Expr
  | typeName : Ty -> Expr
  | member : Expr -> Name -> Expr
  | index : Expr -> Expr -> Expr
  | slice : Expr -> Option Expr -> Option Expr -> Expr
  | call : Expr -> List Arg -> Expr
  | callWithOptions : Expr -> List CallOption -> List Arg -> Expr
  | newExpr : Ty -> List Arg -> Expr
  | tuple : List TupleItem -> Expr
  | array : List Expr -> Expr
  | enumFromUInt : Word -> Expr -> Expr
  | unary : UnaryOp -> Expr -> Expr
  | binary : BinaryOp -> Expr -> Expr -> Expr
  | ternary : Expr -> Expr -> Expr -> Expr
  | assign : Expr -> AssignOp -> Expr -> Expr
  | payableConversion : Expr -> Expr
  deriving Repr

inductive Arg where
  | positional : Expr -> Arg
  | named : Name -> Expr -> Arg
  deriving Repr

inductive CallOption where
  | named : Name -> Expr -> CallOption
  deriving Repr

inductive TupleItem where
  | hole
  | value : Expr -> TupleItem
  deriving Repr

end

/-- How a memory-free Yul block (`AsmIdiom.pureYul`) sees a Solidity
    value-typed variable on the Yul stack: `uintN` zero-extended, `intN`
    sign-extended, `bool` as 0/1, `address` in the low 160 bits, `bytesN`
    left-aligned. -/
inductive YulWordView where
  | uint
  | int
  | bool
  | address
  | fixedBytes
  /-- A user-defined value type (its canonical name's segments), read
      through its underlying type. -/
  | udvt : List Name -> YulWordView -> YulWordView
  deriving Repr, BEq

/-- How a Yul word is stored back into a Solidity variable by a memory-free
    Yul block. Only targets that hold every word a block may assign are
    allowed: `uint256`, `int256`, `bytes32`, and `bool` (the importer admits a
    `bool` target only for an expression whose value is always 0 or 1). -/
inductive YulTarget where
  | uint256
  | int256
  | bytes32
  | bool
  /-- Only for a word read with `tload` (`AsmIdiom.transientYul`): stored as
      `address(uint160(word))`. -/
  | address
  deriving Repr, BEq

/-- The Yul builtins of the memory-free subset (`docs/assembly-idioms.md`):
    pure 256-bit word functions with no memory, storage, call or environment
    effect. -/
inductive YulBuiltin where
  | add
  | sub
  | mul
  | div
  | mod
  | addmod
  | mulmod
  | lt
  | gt
  | eq
  | iszero
  | and
  | or
  | xor
  | not
  | shl
  | shr
  deriving Repr, BEq

/-- A Yul expression of the memory-free subset: a number literal, a Yul
    local (numbered by declaration order inside the block), a Solidity
    variable read through its `YulWordView`, or a builtin call. -/
inductive YulExpr where
  | lit : Word -> YulExpr
  | var : Nat -> YulExpr
  | ext : Name -> YulWordView -> YulExpr
  | call : YulBuiltin -> List YulExpr -> YulExpr
  deriving Repr, BEq

/-- A Yul statement of the memory-free subset. -/
inductive YulStmt where
  | letVar : Nat -> Option YulExpr -> YulStmt
  | assignVar : Nat -> YulExpr -> YulStmt
  | assignExt : Name -> YulTarget -> YulExpr -> YulStmt
  | ifThen : YulExpr -> List YulStmt -> YulStmt
  | block : List YulStmt -> YulStmt
  /-- `tstore(slot, value)` (only in `AsmIdiom.transientYul`). -/
  | tstore : YulExpr -> YulExpr -> YulStmt
  /-- `x := tload(slot)` for a Solidity variable (only in
      `AsmIdiom.transientYul`). -/
  | assignExtTload : Name -> YulTarget -> YulExpr -> YulStmt
  deriving Repr, BEq

/-- A recognised inline-assembly IDIOM (`docs/assembly-idioms.md`). General
    inline assembly stays out of scope (`Stmt.inlineAssembly` is rejected by
    the typechecker); the importer replaces an `InlineAssembly` node by one of
    these only when its Yul AST structurally matches an entry of the closed
    idiom registry (`ASSEMBLY_IDIOMS` in `scripts/solc_ast_to_lean_source.py`).
    Each constructor carries the idiom's MEANING, not its Yul text. -/
inductive AsmIdiom where
  /-- `assembly { r.slot := C }` where `r` is a `T storage` local (in the
      registry entry: the sole return of a parameterless getter) and `C` is a
      number literal or a reference to a number-literal constant (resolved by
      the importer, as solc inlines it). Meaning: re-point the storage
      pointer `r` to the `T` located at slot `C` (ERC-7201 namespaced
      storage). -/
  | storageSlotBind : Name -> Word -> AsmIdiom
  /-- A memory-free Yul block (only word arithmetic, comparisons and bit
      operations on Yul locals and value-typed Solidity variables). Meaning:
      the same computation written as `unchecked` `uint256` Solidity, with
      each builtin's Yul result for every input (division and modulo by zero
      give 0, shifts by 256 or more give 0); expanded before typechecking by
      `AsmIdiom.expand?`. -/
  | pureYul : List YulStmt -> AsmIdiom
  /-- `assembly { r.slot := v }` where `r` is a `T storage` local (in the
      registry entry: the sole return of a getter, the block its last
      statement) and `v` a `bytes32`/`uint256` local or parameter
      (OpenZeppelin >= 5.3 `Initializable`, `StorageSlot.getXSlot`). Meaning:
      re-point `r` to the `T` at the slot `v` holds when the block runs. -/
  | storageSlotBindVar : Name -> Name -> AsmIdiom
  /-- Revert with the bytes held by the `bytes memory` local (Yul
      `revert(p, n)` of exactly those bytes). Produced by the expansion of
      other idioms; lowered to the core statement `revertBytes`. -/
  | revertBytes : Name -> AsmIdiom
  /-- OpenZeppelin `Panic.panic(code)` (`mstore(0, 0x4e487b71) mstore(0x20,
      code) revert(0x1c, 0x24)`, `code` a `uint256` local). Meaning: revert
      with `Panic(code)`. -/
  | panicRevert : Name -> AsmIdiom
  /-- OpenZeppelin v5.7 SafeERC20 `_safeTransfer`/`_safeApprove`/
      `_safeTransferFrom` (`token selector args success bubble`): call `token`
      with `selector` and the arguments; `success` holds iff the call
      succeeded and either its first returned word, read over the scratch
      word the calldata left in memory, is 1, or nothing was returned and
      `token` has code; a failed call with `bubble` set reverts with the
      callee's returndata. -/
  | optionalReturnCall : Name -> Name -> List Name -> Name -> Name -> AsmIdiom
  /-- OpenZeppelin `AuthorityUtils.canCallWithDelay`
      (`target data flag delay`): staticcall `target` with the `bytes memory`
      calldata `data`; on success `flag` is the first returned word
      (returndata zero-padded to 64 bytes) as a bool (any non-zero word is
      true) and `delay` the second word if it fits in 32 bits, else 0; on
      failure both keep their values. -/
  | staticcallBoolUint32 : Name -> Name -> Name -> Name -> AsmIdiom
  /-- OpenZeppelin `EnumerableSet.values` (`assembly { result := store }`,
      `store` a `bytes32[] memory` local, `result` a memory array of the
      element type given, the block followed by `return result;`). Meaning:
      `result` holds `store`'s elements converted to that type. -/
  | memoryArrayRetype : Name -> Name -> Ty -> AsmIdiom
  /-- OpenZeppelin v5.7 `SafeERC20.tryGetDecimals`
      (`token selector success value`): staticcall `token` with the 4-byte
      `selector`; `success` iff the call succeeded, returned at least 32
      bytes and the first word is below 256; `value` is that word if so,
      else 0. -/
  | staticcallUint8 : Name -> Name -> Name -> Name -> AsmIdiom
  /-- OpenZeppelin `MessageHashUtils.toTypedDataHash`
      (`digest domainSeparator structHash`): `digest` is the keccak256 of
      `0x1901 ‖ domainSeparator ‖ structHash`. -/
  | typedDataHash : Name -> Name -> Name -> AsmIdiom
  /-- A Yul block of the `pureYul` subset that may also `tstore(slot, value)`
      and assign `x := tload(slot)` to a Solidity variable, slots and values
      computed by memory-free Yul (OpenZeppelin `TransientSlot`, offset
      addressing `tstore(add(base, i), v)`). Meaning: the `pureYul`
      expansion, with each transient access through the leaves
      `transientStore` / `transientLoad`. -/
  | transientYul : List YulStmt -> AsmIdiom
  /-- `tstore(slot, value)` of two `uint256` locals; produced by expansion,
      lowered to the core statement `transientStoreWord`. -/
  | transientStore : Name -> Name -> AsmIdiom
  /-- `target := tload(slot)` of two `uint256` locals; produced by
      expansion, lowered to the core statement `transientLoadWord`. -/
  | transientLoad : Name -> Name -> AsmIdiom
  /-- `size := returndatasize()` (OpenZeppelin `LowLevelCall.returnDataSize`,
      `size` a `uint256` local): the length of the returndata of the last
      external call. Lowered to the core statement `returnDataSizeTo`. -/
  | returnDataSize : Name -> AsmIdiom
  /-- OpenZeppelin `LowLevelCall.returnData` (`result` a `bytes memory`
      local): a copy of the returndata of the last external call. Lowered to
      the core statement `returnDataTo`. -/
  | returnDataCopy : Name -> AsmIdiom
  /-- OpenZeppelin `LowLevelCall.callNoReturn(target, value, data)` and
      `staticcallNoReturn(target, data)` (`success target value? data`):
      the call with no output area. Meaning: the Solidity low-level call
      (`staticcall` when there is no value), keeping only its success flag;
      the returndata buffer it leaves is what `returnDataSize`/
      `returnDataCopy` read. -/
  | callNoOutput : Name -> Name -> Option Name -> Name -> AsmIdiom
  /-- OpenZeppelin `LowLevelCall.bubbleRevert()`: revert with the returndata
      of the last external call. -/
  | bubbleReturnData : AsmIdiom
  deriving Repr, BEq

structure VarBinding where
  name : Option Name := none
  ty : Option Ty := none
  location : Option DataLocation := none
  deriving Repr

mutual

inductive Stmt where
  | empty
  | block : List Stmt -> Stmt
  | varDecl : List VarBinding -> Option Expr -> Stmt
  | expr : Expr -> Stmt
  | ifElse : Expr -> Stmt -> Option Stmt -> Stmt
  | whileLoop : Expr -> Stmt -> Stmt
  | doWhile : Stmt -> Expr -> Stmt
  | forLoop : Option Stmt -> Option Expr -> Option Expr -> Stmt -> Stmt
  | tryCatch : Expr -> List CatchClause -> Stmt
  | tryCatchReturns : Expr -> List Parameter -> Stmt -> List CatchClause -> Stmt
  | emitEvent : Expr -> Stmt
  | revertCall : Expr -> Stmt
  | returnValues : Option Expr -> Stmt
  | break
  | continue
  | unchecked : Stmt -> Stmt
  | inlineAssembly : String -> Stmt
  | asmIdiom : AsmIdiom -> Stmt
  | modifierPlaceholder
  deriving Repr

inductive CatchClause where
  | clause : Option Name -> List Parameter -> Stmt -> CatchClause
  deriving Repr

end

structure ModifierInvocation where
  target : Path
  args : List Arg := []
  -- Whether the source wrote an argument list at all. solc's AST distinguishes
  -- `arguments == null` (bare modifier-style name, e.g. base `B`) from
  -- `arguments == []` (empty parens, `B()`). A bare modifier-style
  -- base-constructor call is a declaration error (solc 1563); `B()` is fine.
  -- Defaults to `true` so hand-built ASTs behave like an explicit arg list.
  hasArgList : Bool := true
  deriving Repr

structure OverrideSpecifier where
  bases : List Path := []
  deriving Repr

structure StateVarDecl where
  name : Name
  ty : Ty
  visibility : Option Visibility := none
  mutability : VarMutability := VarMutability.mutable
  override? : Option OverrideSpecifier := none
  init : Option Expr := none
  deriving Repr

structure FunctionDecl where
  kind : FunctionKind := FunctionKind.function
  name : Option Name := none
  params : List Parameter := []
  returns : List Parameter := []
  visibility : Option Visibility := none
  mutability : StateMutability := StateMutability.nonpayable
  virtual : Bool := false
  override? : Option OverrideSpecifier := none
  modifiers : List ModifierInvocation := []
  body : Option Stmt := none
  deriving Repr

structure ModifierDecl where
  name : Name
  params : List Parameter := []
  virtual : Bool := false
  override? : Option OverrideSpecifier := none
  body : Option Stmt := none
  -- Set during whole-contract elaboration to the contract that DECLARES this
  -- modifier (its position in the C3 linearization). Used to resolve a
  -- statically QUALIFIED modifier invocation `Base.m` (solc
  -- `VirtualLookup::Static`) to the named base's own modifier, rather than the
  -- most-derived override that name-first lookup would pick. `none` on
  -- freshly-imported/hand-built decls; stamped by
  -- `ContractDecl.directModifiersStamped`.
  declaringContract : Option Name := none
  deriving Repr

structure EventParam where
  name : Option Name := none
  ty : Ty
  indexed : Bool := false
  deriving Repr

structure EventDecl where
  name : Name
  params : List EventParam := []
  anonymous : Bool := false
  deriving Repr

structure ErrorDecl where
  name : Name
  params : List Parameter := []
  deriving Repr

structure StructField where
  name : Name
  ty : Ty
  deriving Repr

structure StructDecl where
  name : Name
  fields : List StructField := []
  -- Declaring contract/library scope, stamped when the decl enters a
  -- `StructEnv` (BUG#6): recovers solc's canonical name (`Lib.S`) for
  -- library-qualified signature rendering. `none` for file-level structs.
  declScope? : Option Name := none
  deriving Repr

structure EnumDecl where
  name : Name
  cases : List Name := []
  -- Declaring contract/library scope, stamped when the decl enters an
  -- `EnumEnv` (BUG#6): recovers solc's canonical name (`Lib.Mode`) for
  -- library-qualified signature rendering. `none` for file-level enums.
  declScope? : Option Name := none
  deriving Repr

structure UserValueTypeDecl where
  name : Name
  underlying : Ty
  deriving Repr

structure UsingFunction where
  function : Path
  operator? : Option UsingOperator := none
  deriving Repr

structure UsingDecl where
  library : Path
  functions : List UsingFunction := []
  target : Option Ty := none
  global : Bool := false
  deriving Repr

structure BaseSpecifier where
  base : Path
  args : List Arg := []
  deriving Repr

inductive ContractItem where
  | stateVar : StateVarDecl -> ContractItem
  | function : FunctionDecl -> ContractItem
  | modifierDecl : ModifierDecl -> ContractItem
  | eventDecl : EventDecl -> ContractItem
  | errorDecl : ErrorDecl -> ContractItem
  | structDecl : StructDecl -> ContractItem
  | enumDecl : EnumDecl -> ContractItem
  | userValueTypeDecl : UserValueTypeDecl -> ContractItem
  | usingDecl : UsingDecl -> ContractItem
  deriving Repr

structure ContractDecl where
  kind : ContractKind := ContractKind.contract
  name : Name
  abstract : Bool := false
  layoutBase : Option Expr := none
  bases : List BaseSpecifier := []
  items : List ContractItem := []
  deriving Repr

inductive SourceItem where
  | pragma : Name -> String -> SourceItem
  | importPath : String -> Option Name -> SourceItem
  | contract : ContractDecl -> SourceItem
  | freeFunction : FunctionDecl -> SourceItem
  | freeConstant : StateVarDecl -> SourceItem
  | freeEvent : EventDecl -> SourceItem
  | freeError : ErrorDecl -> SourceItem
  | freeStruct : StructDecl -> SourceItem
  | freeEnum : EnumDecl -> SourceItem
  | freeUserValueType : UserValueTypeDecl -> SourceItem
  | usingDecl : UsingDecl -> SourceItem
  deriving Repr

structure SourceUnit where
  items : List SourceItem := []
  deriving Repr

inductive Behavior where
  | stopped
  | returnedWord : Word -> Behavior
  deriving Repr

end Solidity
end SolidCore
