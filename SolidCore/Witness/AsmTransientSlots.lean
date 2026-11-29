/-
Transient storage at computed slots (`AsmIdiom.transientYul`,
`docs/assembly-idioms.md`), pinned by the Forge lane
`tests/forge-harness/asm-transient-slots`.

`tstore(slot, value)` and `x := tload(slot)` inside an otherwise memory-free
Yul block expand to fresh `uint256` locals and the leaves `transientStore` /
`transientLoad`, lowered to the core statements `transientStoreWord` /
`transientLoadWord` over the same transient map Solidity `transient` state
variables use. The lane uses verbatim OpenZeppelin Contracts v5.7.0
`TransientSlot` (boolean and address slots, typed through user-defined value
types) and `ReentrancyGuardTransient` (a nested
`nonReentrant` call reverts, the flag is cleared after each call), and a
made-up queue at `base + i` next to a `transient` length, written and read
back within each call. The witness replays the Forge test's steps and compares
success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace AsmTransientSlotsPinned

def importedSourceName : String := "tests/forge-harness/asm-transient-slots/src/AsmTransientSlots.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "TransientSlot"
  abstract := false
  bases := []
  items := [(ContractItem.userValueTypeDecl
  { name := "AddressSlot",
    underlying := Ty.bytesN 32 }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "asAddress",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["AddressSlot"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["AddressSlot"] }))) "wrap") [Arg.positional (Expr.ident "slot")]))]) }), (ContractItem.userValueTypeDecl
  { name := "BooleanSlot",
    underlying := Ty.bytesN 32 }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "asBoolean",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["BooleanSlot"] }), location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["BooleanSlot"] }))) "wrap") [Arg.positional (Expr.ident "slot")]))]) }), (ContractItem.userValueTypeDecl
  { name := "Bytes32Slot",
    underlying := Ty.bytesN 32 }), (ContractItem.userValueTypeDecl
  { name := "Uint256Slot",
    underlying := Ty.bytesN 32 }), (ContractItem.userValueTypeDecl
  { name := "Int256Slot",
    underlying := Ty.bytesN 32 }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tload",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "slot", ty := Ty.user ({ segments := ["AddressSlot"] }), location := none }],
    returns := [{ name := some "value", ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.assignExtTload "value" YulTarget.address (YulExpr.ext "slot" (YulWordView.udvt ["AddressSlot"] YulWordView.fixedBytes)))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tstore",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.user ({ segments := ["AddressSlot"] }), location := none }, { name := some "value", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.tstore (YulExpr.ext "slot" (YulWordView.udvt ["AddressSlot"] YulWordView.fixedBytes)) (YulExpr.ext "value" YulWordView.address))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tload",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "slot", ty := Ty.user ({ segments := ["BooleanSlot"] }), location := none }],
    returns := [{ name := some "value", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.assignExtTload "value" YulTarget.bool (YulExpr.ext "slot" (YulWordView.udvt ["BooleanSlot"] YulWordView.fixedBytes)))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tstore",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.user ({ segments := ["BooleanSlot"] }), location := none }, { name := some "value", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.tstore (YulExpr.ext "slot" (YulWordView.udvt ["BooleanSlot"] YulWordView.fixedBytes)) (YulExpr.ext "value" YulWordView.bool))])]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ReentrancyGuardTransient"
  abstract := true
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["TransientSlot"] },
    functions := [],
    target := none,
    global := false }), (ContractItem.stateVar
  { name := "REENTRANCY_GUARD_STORAGE",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x9b779b17422d0df92223018b32b4d1fa46e071723d6817e2486d003becc55f00")) }), (ContractItem.errorDecl
  { name := "ReentrancyGuardReentrantCall",
    params := [] }), ContractItem.modifierDecl
  { name := "nonReentrant"
    params := []
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_nonReentrantBefore") []), Stmt.modifierPlaceholder, Stmt.expr (Expr.call (Expr.ident "_nonReentrantAfter") [])]) }, (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_nonReentrantBeforeView",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.call (Expr.ident "_reentrancyGuardEntered") []) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ReentrancyGuardReentrantCall") [])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_nonReentrantBefore",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_nonReentrantBeforeView") []), Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.ident "_reentrancyGuardStorageSlot") []) "asBoolean") []) "tstore") [Arg.positional (Expr.literal (Literal.bool true))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_nonReentrantAfter",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.ident "_reentrancyGuardStorageSlot") []) "asBoolean") []) "tstore") [Arg.positional (Expr.literal (Literal.bool false))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_reentrancyGuardEntered",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.call (Expr.ident "_reentrancyGuardStorageSlot") []) "asBoolean") []) "tload") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_reentrancyGuardStorageSlot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "REENTRANCY_GUARD_STORAGE"))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "BatchQueue"
  abstract := false
  bases := [{ base := { segments := ["ReentrancyGuardTransient"] }, args := [] }]
  items := [(ContractItem.usingDecl
  { library := { segments := ["TransientSlot"] },
    functions := [],
    target := none,
    global := false }), (ContractItem.stateVar
  { name := "QUEUE_BASE",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.literal (Literal.string "example.queue.base"))]) }), (ContractItem.stateVar
  { name := "FLAG_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.literal (Literal.string "example.queue.flag"))]) }), (ContractItem.stateVar
  { name := "OWNER_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.literal (Literal.string "example.queue.owner"))]) }), (ContractItem.stateVar
  { name := "size",
    ty := Ty.uint 256,
    visibility := some Visibility.private_,
    mutability := VarMutability.transient,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "stored",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_append",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "item", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "n", ty := Ty.uint 256, location := none }] (some (Expr.ident "size")), Stmt.varDecl [{ name := some "base", ty := Ty.bytesN 32, location := none }] (some (Expr.ident "QUEUE_BASE")), Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.tstore (YulExpr.call YulBuiltin.add [(YulExpr.ext "base" YulWordView.fixedBytes), (YulExpr.ext "n" YulWordView.uint)]) (YulExpr.ext "item" YulWordView.uint))]), Stmt.expr (Expr.assign (Expr.ident "size") AssignOp.assign (Expr.binary BinaryOp.add (Expr.ident "n") (Expr.literal (Literal.number "1"))))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_item",
    visibility := some Visibility.private_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "item", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "base", ty := Ty.bytesN 32, location := none }] (some (Expr.ident "QUEUE_BASE")), Stmt.asmIdiom (AsmIdiom.transientYul [(YulStmt.assignExtTload "item" YulTarget.uint256 (YulExpr.call YulBuiltin.add [(YulExpr.ext "base" YulWordView.fixedBytes), (YulExpr.ext "i" YulWordView.uint)]))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "run",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "values", ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.calldata }],
    returns := [{ name := some "total", ty := Ty.uint 256, location := none }, { name := some "length", ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["nonReentrant"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "size") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.forLoop (some (Stmt.varDecl [{ name := some "i", ty := Ty.uint 256, location := none }] (some (Expr.literal (Literal.number "0"))))) (some (Expr.binary BinaryOp.lt (Expr.ident "i") (Expr.member (Expr.ident "values") "length"))) (some (Expr.unary UnaryOp.preIncrement (Expr.ident "i"))) (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_append") [Arg.positional (Expr.index (Expr.ident "values") (Expr.ident "i"))])]), Stmt.expr (Expr.assign (Expr.ident "length") AssignOp.assign (Expr.ident "size")), Stmt.forLoop (some (Stmt.varDecl [{ name := some "i", ty := Ty.uint 256, location := none }] (some (Expr.ident "length")))) (some (Expr.binary BinaryOp.gt (Expr.ident "i") (Expr.literal (Literal.number "0")))) (some (Expr.unary UnaryOp.preDecrement (Expr.ident "i"))) (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "total") AssignOp.addAssign (Expr.binary BinaryOp.mul (Expr.call (Expr.ident "_item") [Arg.positional (Expr.binary BinaryOp.sub (Expr.ident "i") (Expr.literal (Literal.number "1")))]) (Expr.ident "i")))]), Stmt.expr (Expr.assign (Expr.ident "stored") AssignOp.assign (Expr.ident "total"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flagRoundTrip",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "b", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "FLAG_SLOT") "asBoolean") []) "tstore") [Arg.positional (Expr.ident "b")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "FLAG_SLOT") "asBoolean") []) "tload") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ownerRoundTrip",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "OWNER_SLOT") "asAddress") []) "tstore") [Arg.positional (Expr.ident "who")]), Stmt.returnValues (some (Expr.call (Expr.member (Expr.call (Expr.member (Expr.ident "OWNER_SLOT") "asAddress") []) "tload") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "entered",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_reentrancyGuardEntered") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "nested",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["nonReentrant"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "guardedInner") [])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "guardedInner",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["nonReentrant"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "stored") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.24", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end AsmTransientSlotsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.AsmTransientSlots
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
  let c ← CheckedProgram.contract p "BatchQueue"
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
  [ (cd "entered()" [], true, (w 0), [])
  , (sel "run(uint256[])" ++ w 32 ++ w 0 ++ ([]), true, (w 0 ++ w 0), [])
  , (cd "stored()" [], true, (w 0), [])
  , (sel "run(uint256[])" ++ w 32 ++ w 1 ++ (w 5), true, (w 5 ++ w 1), [])
  , (cd "stored()" [], true, (w 5), [])
  , (sel "run(uint256[])" ++ w 32 ++ w 3 ++ (w 1 ++ w 2 ++ w 3), true, (w 14 ++ w 3), [])
  , (cd "stored()" [], true, (w 14), [])
  , (sel "run(uint256[])" ++ w 32 ++ w 2 ++ (w 115792089237316195423570985008687907853269984665640564039457584007913129639935 ++ w 2), false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "stored()" [], true, (w 14), [])
  , (sel "run(uint256[])" ++ w 32 ++ w 6 ++ (w 7 ++ w 7 ++ w 7 ++ w 7 ++ w 7 ++ w 7), true, (w 147 ++ w 6), [])
  , (cd "stored()" [], true, (w 147), [])
  , (cd "flagRoundTrip(bool)" [1], true, (w 1), [])
  , (cd "flagRoundTrip(bool)" [0], true, (w 0), [])
  , (cd "ownerRoundTrip(address)" [48879], true, (w 48879), [])
  , (cd "ownerRoundTrip(address)" [0], true, (w 0), [])
  , (cd "ownerRoundTrip(address)" [1461501637330902918203684832716283019655932542975], true, (w 1461501637330902918203684832716283019655932542975), [])
  , (cd "nested()" [], false, (sel "ReentrancyGuardReentrantCall()"), [])
  , (cd "guardedInner()" [], true, [], [])
  , (cd "stored()" [], true, (w 148), [])
  , (cd "entered()" [], true, (w 0), []) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.AsmTransientSlotsPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.AsmTransientSlotsPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.AsmTransientSlots

