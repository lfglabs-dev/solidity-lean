/-
ERC-7201 getters whose slot is a variable (`AsmIdiom.storageSlotBindVar`,
`docs/assembly-idioms.md`), pinned by the Forge lane
`tests/forge-harness/erc7201-slot-variable`.

OpenZeppelin Contracts from v5.3 bind the `Initializable` namespace from a
local (`bytes32 slot = _initializableStorageSlot(); assembly { $.slot := slot }`),
and `StorageSlot.getXSlot(bytes32 slot)` binds its typed slot struct from the
parameter (`assembly { r.slot := slot }`). The importer rewrites such a block
(the last statement of a getter returning one struct storage pointer, the
value a `bytes32`/`uint256` parameter or local) into
`AsmIdiom.storageSlotBindVar`, lowered to the core statement
`storageAliasAssignSlotOf`, which evaluates the variable and re-points the
pointer at that slot with the layout of its declared type. The lane uses
verbatim OpenZeppelin Contracts v5.7.0 `Initializable` and `StorageSlot`
(initializer and reinitializer guards, address/uint256/bool/bytes32/int256
slots, a checked-overflow compound assignment through a slot) and a made-up
getter binding a packed struct with a mapping from a computed `uint256`
local. The witness replays the Forge test's steps (raw slot reads included)
and compares success and the exact returndata bytes; the contract's own
account has code, as on the EVM (`initializer` reads `address(this).code`).
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace Erc7201SlotVariablePinned

def importedSourceName : String := "tests/forge-harness/erc7201-slot-variable/src/Erc7201SlotVariable.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "Initializable"
  abstract := true
  bases := []
  items := [(ContractItem.structDecl
  { name := "InitializableStorage",
    fields := [{ name := "_initialized", ty := Ty.uint 64 }, { name := "_initializing", ty := Ty.bool }] }), (ContractItem.stateVar
  { name := "INITIALIZABLE_STORAGE",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0xf0c57e16840df040f15088dc2f81fe391c3923bec73e23a9662efc9c229c6a00")) }), (ContractItem.errorDecl
  { name := "InvalidInitialization",
    params := [] }), (ContractItem.errorDecl
  { name := "NotInitializing",
    params := [] }), (ContractItem.eventDecl
  { name := "Initialized",
    params := [{ name := some "version", ty := Ty.uint 64, indexed := false }],
    anonymous := false }), ContractItem.modifierDecl
  { name := "initializer"
    params := []
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getInitializableStorage") [])), Stmt.varDecl [{ name := some "isTopLevelCall", ty := Ty.bool, location := none }] (some (Expr.unary UnaryOp.logicalNot (Expr.member (Expr.ident "$") "_initializing"))), Stmt.varDecl [{ name := some "initialized", ty := Ty.uint 64, location := none }] (some (Expr.member (Expr.ident "$") "_initialized")), Stmt.varDecl [{ name := some "initialSetup", ty := Ty.bool, location := none }] (some (Expr.binary BinaryOp.boolAnd (Expr.binary BinaryOp.eq (Expr.ident "initialized") (Expr.literal (Literal.number "0"))) (Expr.ident "isTopLevelCall"))), Stmt.varDecl [{ name := some "construction", ty := Ty.bool, location := none }] (some (Expr.binary BinaryOp.boolAnd (Expr.binary BinaryOp.eq (Expr.ident "initialized") (Expr.literal (Literal.number "1"))) (Expr.binary BinaryOp.eq (Expr.member (Expr.member (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "this")]) "code") "length") (Expr.literal (Literal.number "0"))))), Stmt.ifElse (Expr.binary BinaryOp.boolAnd (Expr.unary UnaryOp.logicalNot (Expr.ident "initialSetup")) (Expr.unary UnaryOp.logicalNot (Expr.ident "construction"))) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "InvalidInitialization") [])]) none, Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initialized") AssignOp.assign (Expr.literal (Literal.number "1"))), Stmt.ifElse (Expr.ident "isTopLevelCall") (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool true)))]) none, Stmt.modifierPlaceholder, Stmt.ifElse (Expr.ident "isTopLevelCall") (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool false))), Stmt.emitEvent (Expr.call (Expr.ident "Initialized") [Arg.positional (Expr.literal (Literal.number "1"))])]) none]) }, ContractItem.modifierDecl
  { name := "reinitializer"
    params := [{ name := some "version", ty := Ty.uint 64, location := none }]
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getInitializableStorage") [])), Stmt.ifElse (Expr.binary BinaryOp.boolOr (Expr.member (Expr.ident "$") "_initializing") (Expr.binary BinaryOp.ge (Expr.member (Expr.ident "$") "_initialized") (Expr.ident "version"))) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "InvalidInitialization") [])]) none, Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initialized") AssignOp.assign (Expr.ident "version")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.modifierPlaceholder, Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool false))), Stmt.emitEvent (Expr.call (Expr.ident "Initialized") [Arg.positional (Expr.ident "version")])]) }, (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getInitializedVersion",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_getInitializableStorage") []) "_initialized"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_initializableStorageSlot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "INITIALIZABLE_STORAGE"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getInitializableStorage",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "slot", ty := Ty.bytesN 32, location := none }] (some (Expr.call (Expr.ident "_initializableStorageSlot") [])), Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "$" "slot")]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.library
  name := "StorageSlot"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "AddressSlot",
    fields := [{ name := "value", ty := Ty.address false }] }), (ContractItem.structDecl
  { name := "BooleanSlot",
    fields := [{ name := "value", ty := Ty.bool }] }), (ContractItem.structDecl
  { name := "Bytes32Slot",
    fields := [{ name := "value", ty := Ty.bytesN 32 }] }), (ContractItem.structDecl
  { name := "Uint256Slot",
    fields := [{ name := "value", ty := Ty.uint 256 }] }), (ContractItem.structDecl
  { name := "Int256Slot",
    fields := [{ name := "value", ty := Ty.int 256 }] }), (ContractItem.structDecl
  { name := "StringSlot",
    fields := [{ name := "value", ty := Ty.string }] }), (ContractItem.structDecl
  { name := "BytesSlot",
    fields := [{ name := "value", ty := Ty.bytes }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getAddressSlot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["AddressSlot"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "r" "slot")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getBooleanSlot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["BooleanSlot"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "r" "slot")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getBytes32Slot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["Bytes32Slot"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "r" "slot")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getUint256Slot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["Uint256Slot"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "r" "slot")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "getInt256Slot",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "r", ty := Ty.user ({ segments := ["Int256Slot"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "r" "slot")]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "SlotRegistry"
  abstract := false
  bases := [{ base := { segments := ["Initializable"] }, args := [] }]
  items := [(ContractItem.structDecl
  { name := "Entry",
    fields := [{ name := "low", ty := Ty.uint 128 }, { name := "high", ty := Ty.uint 128 }, { name := "extra", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) }] }), (ContractItem.stateVar
  { name := "OWNER_SLOT",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.literal (Literal.string "example.registry.owner"))]) }), (ContractItem.stateVar
  { name := "plain",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "initialize",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "owner_", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["initializer"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getAddressSlot") [Arg.positional (Expr.ident "OWNER_SLOT")]) "value") AssignOp.assign (Expr.ident "owner_")), Stmt.expr (Expr.assign (Expr.ident "plain") AssignOp.assign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "upgradeTo",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "next", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["reinitializer"] }, args := [Arg.positional (Expr.ident "next")], hasArgList := true }],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "plain") AssignOp.assign (Expr.ident "next"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "version",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_getInitializedVersion") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "owner",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getAddressSlot") [Arg.positional (Expr.ident "OWNER_SLOT")]) "value"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bump",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }, { name := some "by", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getUint256Slot") [Arg.positional (Expr.ident "slot")]) "value") AssignOp.addAssign (Expr.ident "by")), Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getUint256Slot") [Arg.positional (Expr.ident "slot")]) "value"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "readUint",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getUint256Slot") [Arg.positional (Expr.ident "slot")]) "value"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setFlag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }, { name := some "v", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getBooleanSlot") [Arg.positional (Expr.ident "slot")]) "value") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flag",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getBooleanSlot") [Arg.positional (Expr.ident "slot")]) "value"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setWord",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }, { name := some "v", ty := Ty.bytesN 32, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getBytes32Slot") [Arg.positional (Expr.ident "slot")]) "value") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setSigned",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }, { name := some "v", ty := Ty.int 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getInt256Slot") [Arg.positional (Expr.ident "slot")]) "value") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "signed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "slot", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.int 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["StorageSlot"] }))) "getInt256Slot") [Arg.positional (Expr.ident "slot")]) "value"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_entry",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [{ name := some "key", ty := Ty.uint 256, location := none }],
    returns := [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "loc", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.call (Expr.member (Expr.ident "abi") "encode") [Arg.positional (Expr.ident "key"), Arg.positional (Expr.literal (Literal.string "example.registry.entry"))])])])), Stmt.asmIdiom (AsmIdiom.storageSlotBindVar "e" "loc")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setEntry",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "key", ty := Ty.uint 256, location := none }, { name := some "low", ty := Ty.uint 128, location := none }, { name := some "high", ty := Ty.uint 128, location := none }, { name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "key")])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "low") AssignOp.assign (Expr.ident "low")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "e") "high") AssignOp.assign (Expr.ident "high")), Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "e") "extra") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "entry",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "key", ty := Ty.uint 256, location := none }, { name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 128, location := none }, { name := none, ty := Ty.uint 128, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "e", ty := Ty.user ({ segments := ["Entry"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_entry") [Arg.positional (Expr.ident "key")])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "e") "low"), TupleItem.value (Expr.member (Expr.ident "e") "high"), TupleItem.value (Expr.index (Expr.member (Expr.ident "e") "extra") (Expr.ident "k"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "entrySlot",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "key", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.call (Expr.member (Expr.ident "abi") "encode") [Arg.positional (Expr.ident "key"), Arg.positional (Expr.literal (Literal.string "example.registry.entry"))])]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end Erc7201SlotVariablePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.Erc7201SlotVariable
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
    { c.core.context with accountCodes := (c.core.context.self, [1]) :: calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order, each under a fail-closed responder
    answering exactly its scripted calls; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "SlotRegistry"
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
  [ (cd "version()" [], true, (w 0), [])
  , (cd "owner()" [], true, (w 0), [])
  , (cd "initialize(address)" [659918], true, [], [])
  , (cd "initialize(address)" [2827], false, (sel "InvalidInitialization()"), [])
  , (cd "version()" [], true, (w 1), [])
  , (cd "owner()" [], true, (w 659918), [])
  , (cd "plain()" [], true, (w 1), [])
  , (cd "readUint(bytes32)" [108904022758810753673719992590105913556127789646572562039383141376366747609600], true, (w 1), [])
  , (cd "readUint(bytes32)" [3143199072492325120442500317897271826370153966839104567881838828047398283366], true, (w 659918), [])
  , (cd "upgradeTo(uint64)" [3], true, [], [])
  , (cd "version()" [], true, (w 3), [])
  , (cd "plain()" [], true, (w 3), [])
  , (cd "readUint(bytes32)" [108904022758810753673719992590105913556127789646572562039383141376366747609600], true, (w 3), [])
  , (cd "upgradeTo(uint64)" [2], false, (sel "InvalidInitialization()"), [])
  , (cd "readUint(bytes32)" [0], true, (w 3), [])
  , (cd "bump(bytes32,uint256)" [11, 5], true, (w 5), [])
  , (cd "bump(bytes32,uint256)" [11, 7], true, (w 12), [])
  , (cd "readUint(bytes32)" [11], true, (w 12), [])
  , (cd "bump(bytes32,uint256)" [11, 115792089237316195423570985008687907853269984665640564039457584007913129639935], false, (sel "Panic(uint256)" ++ w 17), [])
  , (cd "readUint(bytes32)" [11], true, (w 12), [])
  , (cd "flag(bytes32)" [1606938044258990275541962092341162602522202993782792835301381], true, (w 0), [])
  , (cd "setFlag(bytes32,bool)" [1606938044258990275541962092341162602522202993782792835301381, 1], true, [], [])
  , (cd "flag(bytes32)" [1606938044258990275541962092341162602522202993782792835301381], true, (w 1), [])
  , (cd "readUint(bytes32)" [1606938044258990275541962092341162602522202993782792835301381], true, (w 1), [])
  , (cd "setWord(bytes32,bytes32)" [115044039587249950010538736001932588404685797116355278882978762416530910711325, 100720434702924942364018397558880508427273416251376888068364465368051161759744], true, [], [])
  , (cd "readUint(bytes32)" [115044039587249950010538736001932588404685797116355278882978762416530910711325], true, (w 100720434702924942364018397558880508427273416251376888068364465368051161759744), [])
  , (cd "setSigned(bytes32,int256)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639931], true, [], [])
  , (cd "signed(bytes32)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639931), [])
  , (cd "readUint(bytes32)" [115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 115792089237316195423570985008687907853269984665640564039457584007913129639931), [])
  , (cd "entrySlot(uint256)" [7], true, (w 72821666354658704414449006316026592587134660192175131534484900049607387507398), [])
  , (cd "setEntry(uint256,uint128,uint128,uint256,uint256)" [7, 3, 4, 9, 99], true, [], [])
  , (cd "entry(uint256,uint256)" [7, 9], true, (w 3 ++ w 4 ++ w 99), [])
  , (cd "entry(uint256,uint256)" [7, 8], true, (w 3 ++ w 4 ++ w 0), [])
  , (cd "readUint(bytes32)" [72821666354658704414449006316026592587134660192175131534484900049607387507398], true, (w 1361129467683753853853498429727072845827), [])
  , (cd "readUint(bytes32)" [85935694934745025299741017376933775626537141433091289986260612624113907505701], true, (w 99), [])
  , (cd "entry(uint256,uint256)" [8, 9], true, (w 0 ++ w 0 ++ w 0), []) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.Erc7201SlotVariablePinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.Erc7201SlotVariablePinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.Erc7201SlotVariable

