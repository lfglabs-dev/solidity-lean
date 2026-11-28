/-
OpenZeppelin Contracts Upgradeable v5.1.0 on ERC-7201 namespaced storage
(pinned by the Forge lane
`tests/forge-harness/openzeppelin-upgradeable-erc20-ownable`; mechanism in
`docs/assembly-idioms.md`).

Initializable, ContextUpgradeable, OwnableUpgradeable and ERC20Upgradeable keep
ALL their state behind `_get…Storage()` getters whose body is the assembly idiom
`assembly { $.slot := <constant> }`; with the idiom registry the verbatim
sources import, typecheck and run. The witness replays the Forge test's
transaction sequence from the same senders, compares success and the exact
returndata bytes per step, then compares the COMPLETE final storage map with
the non-zero set the EVM produced (collected with `vm.accesses`).
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace OpenZeppelinUpgradeableErc20OwnablePinned

def importedSourceName : String := "tests/forge-harness/openzeppelin-upgradeable-erc20-ownable/src/OpenZeppelinUpgradeableErc20Ownable.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IERC20"
  abstract := false
  bases := []
  items := [(ContractItem.eventDecl
  { name := "Transfer",
    params := [{ name := some "from", ty := Ty.address false, indexed := true }, { name := some "to", ty := Ty.address false, indexed := true }, { name := some "value", ty := Ty.uint 256, indexed := false }],
    anonymous := false }), (ContractItem.eventDecl
  { name := "Approval",
    params := [{ name := some "owner", ty := Ty.address false, indexed := true }, { name := some "spender", ty := Ty.address false, indexed := true }, { name := some "value", ty := Ty.uint 256, indexed := false }],
    anonymous := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "totalSupply",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "balanceOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "account", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transfer",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "allowance",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "owner", ty := Ty.address false, location := none }, { name := some "spender", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "approve",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transferFrom",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IERC20Metadata"
  abstract := false
  bases := [{ base := { segments := ["IERC20"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "name",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.string, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "symbol",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.string, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "decimals",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IERC20Errors"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "ERC20InsufficientBalance",
    params := [{ name := some "sender", ty := Ty.address false, location := none }, { name := some "balance", ty := Ty.uint 256, location := none }, { name := some "needed", ty := Ty.uint 256, location := none }] }), (ContractItem.errorDecl
  { name := "ERC20InvalidSender",
    params := [{ name := some "sender", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "ERC20InvalidReceiver",
    params := [{ name := some "receiver", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "ERC20InsufficientAllowance",
    params := [{ name := some "spender", ty := Ty.address false, location := none }, { name := some "allowance", ty := Ty.uint 256, location := none }, { name := some "needed", ty := Ty.uint 256, location := none }] }), (ContractItem.errorDecl
  { name := "ERC20InvalidApprover",
    params := [{ name := some "approver", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "ERC20InvalidSpender",
    params := [{ name := some "spender", ty := Ty.address false, location := none }] })] }

def importedContractDecl3 : ContractDecl :=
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
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getInitializableStorage") [])), Stmt.ifElse (Expr.binary BinaryOp.boolOr (Expr.member (Expr.ident "$") "_initializing") (Expr.binary BinaryOp.ge (Expr.member (Expr.ident "$") "_initialized") (Expr.ident "version"))) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "InvalidInitialization") [])]) none, Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initialized") AssignOp.assign (Expr.ident "version")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.modifierPlaceholder, Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initializing") AssignOp.assign (Expr.literal (Literal.bool false))), Stmt.emitEvent (Expr.call (Expr.ident "Initialized") [Arg.positional (Expr.ident "version")])]) }, ContractItem.modifierDecl
  { name := "onlyInitializing"
    params := []
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_checkInitializing") []), Stmt.modifierPlaceholder]) }, (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_checkInitializing",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_isInitializing") [])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "NotInitializing") [])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_disableInitializers",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getInitializableStorage") [])), Stmt.ifElse (Expr.member (Expr.ident "$") "_initializing") (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "InvalidInitialization") [])]) none, Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.member (Expr.ident "$") "_initialized") (Expr.member (Expr.typeName (Ty.uint 64)) "max")) (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_initialized") AssignOp.assign (Expr.member (Expr.typeName (Ty.uint 64)) "max")), Stmt.emitEvent (Expr.call (Expr.ident "Initialized") [Arg.positional (Expr.member (Expr.typeName (Ty.uint 64)) "max")])]) none]) }), (ContractItem.function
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
    name := some "_isInitializing",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_getInitializableStorage") []) "_initializing"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getInitializableStorage",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["InitializableStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 108904022758810753673719992590105913556127789646572562039383141376366747609600)]) })] }

def importedContractDecl4 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ContextUpgradeable"
  abstract := true
  bases := [{ base := { segments := ["Initializable"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "__Context_init",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block []) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "__Context_init_unchained",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block []) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_msgSender",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.ident "msg") "sender"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_msgData",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.calldata }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.ident "msg") "data"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_contextSuffixLength",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "0")))]) })] }

def importedContractDecl5 : ContractDecl :=
{ kind := ContractKind.contract
  name := "OwnableUpgradeable"
  abstract := true
  bases := [{ base := { segments := ["Initializable"] }, args := [] }, { base := { segments := ["ContextUpgradeable"] }, args := [] }]
  items := [(ContractItem.structDecl
  { name := "OwnableStorage",
    fields := [{ name := "_owner", ty := Ty.address false }] }), (ContractItem.stateVar
  { name := "OwnableStorageLocation",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x9016d09d72d40fdae2fd8ceac6b6234c7706214fd39c1cd1e609a0528c199300")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getOwnableStorage",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["OwnableStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 65173360639460082030725920392146925864023520599682862633725751242436743107328)]) }), (ContractItem.errorDecl
  { name := "OwnableUnauthorizedAccount",
    params := [{ name := some "account", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "OwnableInvalidOwner",
    params := [{ name := some "owner", ty := Ty.address false, location := none }] }), (ContractItem.eventDecl
  { name := "OwnershipTransferred",
    params := [{ name := some "previousOwner", ty := Ty.address false, indexed := true }, { name := some "newOwner", ty := Ty.address false, indexed := true }],
    anonymous := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "__Ownable_init",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "initialOwner", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "__Ownable_init_unchained") [Arg.positional (Expr.ident "initialOwner")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "__Ownable_init_unchained",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "initialOwner", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "initialOwner") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "OwnableInvalidOwner") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.call (Expr.ident "_transferOwnership") [Arg.positional (Expr.ident "initialOwner")])]) }), ContractItem.modifierDecl
  { name := "onlyOwner"
    params := []
    virtual := false
    override? := none
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_checkOwner") []), Stmt.modifierPlaceholder]) }, (ContractItem.function
  { kind := FunctionKind.function,
    name := some "owner",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["OwnableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getOwnableStorage") [])), Stmt.returnValues (some (Expr.member (Expr.ident "$") "_owner"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_checkOwner",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.call (Expr.ident "owner") []) (Expr.call (Expr.ident "_msgSender") [])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "OwnableUnauthorizedAccount") [Arg.positional (Expr.call (Expr.ident "_msgSender") [])])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "renounceOwnership",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [{ target := { segments := ["onlyOwner"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_transferOwnership") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transferOwnership",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "newOwner", ty := Ty.address false, location := none }],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [{ target := { segments := ["onlyOwner"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "newOwner") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "OwnableInvalidOwner") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.call (Expr.ident "_transferOwnership") [Arg.positional (Expr.ident "newOwner")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_transferOwnership",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "newOwner", ty := Ty.address false, location := none }],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["OwnableStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getOwnableStorage") [])), Stmt.varDecl [{ name := some "oldOwner", ty := Ty.address false, location := none }] (some (Expr.member (Expr.ident "$") "_owner")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_owner") AssignOp.assign (Expr.ident "newOwner")), Stmt.emitEvent (Expr.call (Expr.ident "OwnershipTransferred") [Arg.positional (Expr.ident "oldOwner"), Arg.positional (Expr.ident "newOwner")])]) })] }

def importedContractDecl6 : ContractDecl :=
{ kind := ContractKind.contract
  name := "ERC20Upgradeable"
  abstract := true
  bases := [{ base := { segments := ["Initializable"] }, args := [] }, { base := { segments := ["ContextUpgradeable"] }, args := [] }, { base := { segments := ["IERC20"] }, args := [] }, { base := { segments := ["IERC20Metadata"] }, args := [] }, { base := { segments := ["IERC20Errors"] }, args := [] }]
  items := [(ContractItem.structDecl
  { name := "ERC20Storage",
    fields := [{ name := "_balances", ty := Ty.mapping (Ty.address false) (Ty.uint 256) }, { name := "_allowances", ty := Ty.mapping (Ty.address false) (Ty.mapping (Ty.address false) (Ty.uint 256)) }, { name := "_totalSupply", ty := Ty.uint 256 }, { name := "_name", ty := Ty.string }, { name := "_symbol", ty := Ty.string }] }), (ContractItem.stateVar
  { name := "ERC20StorageLocation",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace00")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getERC20Storage",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 37439836327923360225337895871394760624280537466773280374265222508165906222592)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "__ERC20_init",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "name_", ty := Ty.string, location := some DataLocation.memory }, { name := some "symbol_", ty := Ty.string, location := some DataLocation.memory }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "__ERC20_init_unchained") [Arg.positional (Expr.ident "name_"), Arg.positional (Expr.ident "symbol_")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "__ERC20_init_unchained",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "name_", ty := Ty.string, location := some DataLocation.memory }, { name := some "symbol_", ty := Ty.string, location := some DataLocation.memory }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyInitializing"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_name") AssignOp.assign (Expr.ident "name_")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_symbol") AssignOp.assign (Expr.ident "symbol_"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "name",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.string, location := some DataLocation.memory }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.returnValues (some (Expr.member (Expr.ident "$") "_name"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "symbol",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.string, location := some DataLocation.memory }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.returnValues (some (Expr.member (Expr.ident "$") "_symbol"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "decimals",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 8, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "18")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "totalSupply",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.returnValues (some (Expr.member (Expr.ident "$") "_totalSupply"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "balanceOf",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [{ name := some "account", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.returnValues (some (Expr.index (Expr.member (Expr.ident "$") "_balances") (Expr.ident "account")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transfer",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "owner", ty := Ty.address false, location := none }] (some (Expr.call (Expr.ident "_msgSender") [])), Stmt.expr (Expr.call (Expr.ident "_transfer") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")]), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "allowance",
    visibility := some Visibility.public_,
    mutability := StateMutability.view,
    params := [{ name := some "owner", ty := Ty.address false, location := none }, { name := some "spender", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.returnValues (some (Expr.index (Expr.index (Expr.member (Expr.ident "$") "_allowances") (Expr.ident "owner")) (Expr.ident "spender")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "approve",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "owner", ty := Ty.address false, location := none }] (some (Expr.call (Expr.ident "_msgSender") [])), Stmt.expr (Expr.call (Expr.ident "_approve") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value")]), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transferFrom",
    visibility := some Visibility.public_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "spender", ty := Ty.address false, location := none }] (some (Expr.call (Expr.ident "_msgSender") [])), Stmt.expr (Expr.call (Expr.ident "_spendAllowance") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value")]), Stmt.expr (Expr.call (Expr.ident "_transfer") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")]), Stmt.returnValues (some (Expr.literal (Literal.bool true)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_transfer",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "from") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidSender") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "to") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidReceiver") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.call (Expr.ident "_update") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_update",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "from") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_totalSupply") AssignOp.addAssign (Expr.ident "value"))]) (some (Stmt.block [Stmt.varDecl [{ name := some "fromBalance", ty := Ty.uint 256, location := none }] (some (Expr.index (Expr.member (Expr.ident "$") "_balances") (Expr.ident "from"))), Stmt.ifElse (Expr.binary BinaryOp.lt (Expr.ident "fromBalance") (Expr.ident "value")) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InsufficientBalance") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "fromBalance"), Arg.positional (Expr.ident "value")])]) none, Stmt.unchecked (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "$") "_balances") (Expr.ident "from")) AssignOp.assign (Expr.binary BinaryOp.sub (Expr.ident "fromBalance") (Expr.ident "value")))])])), Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "to") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "_totalSupply") AssignOp.subAssign (Expr.ident "value"))])]) (some (Stmt.block [Stmt.unchecked (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "$") "_balances") (Expr.ident "to")) AssignOp.addAssign (Expr.ident "value"))])])), Stmt.emitEvent (Expr.call (Expr.ident "Transfer") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_mint",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "account", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "account") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidReceiver") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.call (Expr.ident "_update") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))]), Arg.positional (Expr.ident "account"), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_burn",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "account", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "account") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidSender") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.call (Expr.ident "_update") [Arg.positional (Expr.ident "account"), Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))]), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_approve",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "owner", ty := Ty.address false, location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_approve") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool true))])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_approve",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "owner", ty := Ty.address false, location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }, { name := some "emitEvent", ty := Ty.bool, location := none }],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["ERC20Storage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getERC20Storage") [])), Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "owner") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidApprover") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "spender") (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InvalidSpender") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0"))])])]) none, Stmt.expr (Expr.assign (Expr.index (Expr.index (Expr.member (Expr.ident "$") "_allowances") (Expr.ident "owner")) (Expr.ident "spender")) AssignOp.assign (Expr.ident "value")), Stmt.ifElse (Expr.ident "emitEvent") (Stmt.block [Stmt.emitEvent (Expr.call (Expr.ident "Approval") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value")])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_spendAllowance",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "owner", ty := Ty.address false, location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := true,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "currentAllowance", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.ident "allowance") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "spender")])), Stmt.ifElse (Expr.binary BinaryOp.ne (Expr.ident "currentAllowance") (Expr.member (Expr.typeName (Ty.uint 256)) "max")) (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.lt (Expr.ident "currentAllowance") (Expr.ident "value")) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "ERC20InsufficientAllowance") [Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "currentAllowance"), Arg.positional (Expr.ident "value")])]) none, Stmt.unchecked (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_approve") [Arg.positional (Expr.ident "owner"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.binary BinaryOp.sub (Expr.ident "currentAllowance") (Expr.ident "value")), Arg.positional (Expr.literal (Literal.bool false))])])]) none]) })] }

def importedContractDecl7 : ContractDecl :=
{ kind := ContractKind.contract
  name := "UpgradeableTokenTarget"
  abstract := false
  bases := [{ base := { segments := ["Initializable"] }, args := [] }, { base := { segments := ["ERC20Upgradeable"] }, args := [] }, { base := { segments := ["OwnableUpgradeable"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "initialize",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "name_", ty := Ty.string, location := some DataLocation.calldata }, { name := some "symbol_", ty := Ty.string, location := some DataLocation.calldata }, { name := some "initialOwner", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["initializer"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "__ERC20_init") [Arg.positional (Expr.ident "name_"), Arg.positional (Expr.ident "symbol_")]), Stmt.expr (Expr.call (Expr.ident "__Ownable_init") [Arg.positional (Expr.ident "initialOwner")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "reinitialize",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "version", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["reinitializer"] }, args := [Arg.positional (Expr.ident "version")], hasArgList := true }],
    body := some (Stmt.block []) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "mint",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "to", ty := Ty.address false, location := none }, { name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyOwner"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_mint") [Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "amount")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "burn",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [{ target := { segments := ["onlyOwner"] }, args := [], hasArgList := false }],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.ident "_burn") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "amount")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "initializedVersion",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_getInitializedVersion") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "initializing",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_isInitializing") []))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl7

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3, importedContractDecl4, importedContractDecl5, importedContractDecl6, importedContractDecl7]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3, SourceItem.contract importedContractDecl4, SourceItem.contract importedContractDecl5, SourceItem.contract importedContractDecl6, SourceItem.contract importedContractDecl7] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end OpenZeppelinUpgradeableErc20OwnablePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.OpenZeppelinUpgradeableErc20Ownable
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n

/-- An ABI argument: a static word or a dynamic `string`. -/
inductive Arg where
  | n : Nat -> Arg
  | s : String -> Arg

/-- ABI tail of one dynamic `string`: length word, then the bytes padded. -/
private def strTail (str : String) : List Nat :=
  let bytes := str.toUTF8.toList.map (·.toNat)
  let pad := (32 - bytes.length % 32) % 32
  w bytes.length ++ bytes ++ List.replicate pad 0

private def Arg.tail : Arg -> List Nat
  | .n _ => []
  | .s str => strTail str

/-- Head/tail ABI encoding of a flat argument list. -/
private def encArgs (args : List Arg) : List Nat :=
  let tails := args.map Arg.tail
  let heads :=
    ((args.zip tails).foldl
      (fun (acc : List Nat × Nat) (p : Arg × List Nat) =>
        match p.1 with
        | .n v => (acc.1 ++ w v, acc.2)
        | .s _ => (acc.1 ++ w acc.2, acc.2 + p.2.length))
      ([], 32 * args.length)).1
  heads ++ tails.flatten

private def cd (sig : String) (args : List Arg) : List Nat := sel sig ++ encArgs args
private def err (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def retStr (str : String) : List Nat := w 32 ++ strTail str

private def k1 : Nat := 0xA1
private def k2 : Nat := 0xB2
private def k3 : Nat := 0xC3

/-- `(sender, calldata, expected success, expected returndata)` -/
abbrev Step := Nat × List Nat × Bool × List Nat

/-- The target's own address in the replay. -/
def selfAddress : Nat := 0x5E1F

/-- Replay as a DEPLOYED contract: the self account has (non-empty) code, as
    on the EVM. Initializable's `initializer` reads `address(this).code.length`
    (a second `initialize` is allowed only while the code is still empty, i.e.
    during construction), so an account without code would wrongly accept it. -/
def replay (source : SourceUnit) (steps : List Step) :
    Except TypeError (Source.State × Bool) := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "UpgradeableTokenTarget"
  let context := { c.core.context with accountCodes := [(selfAddress, [0x60])] }
  steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (sender, calldata, success, output) := step
      let r ← CheckedContract.callCalldataAtFromWithContext 20000 c context acc.1
        selfAddress sender 0 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (Source.State.empty, true)

/-- The final storage map equals `expected` exactly: same non-zero slots,
    same words. -/
def storageIs (state : Source.State) (expected : List (Nat × Nat)) : Bool :=
  let nonzero := state.storage.toList.filter (fun p => p.2 != 0)
  nonzero.length == expected.length &&
    expected.all (fun e => nonzero.any (fun p => p.1 == e.1 && p.2 == e.2))

def steps : List Step :=
  [ (k1, cd "initializedVersion()" [], true, w 0)
  , (k1, cd "initializing()" [], true, w 0)
  , (k1, cd "mint(address,uint256)" [.n k2, .n 1], false,
      err "OwnableUnauthorizedAccount(address)" [k1])
  , (k2, cd "initialize(string,string,address)" [.s "Token", .s "TOK", .n k1], true, [])
  , (k2, cd "initialize(string,string,address)" [.s "Again", .s "AGN", .n k2], false,
      err "InvalidInitialization()" [])
  , (k3, cd "name()" [], true, retStr "Token")
  , (k3, cd "symbol()" [], true, retStr "TOK")
  , (k3, cd "decimals()" [], true, w 18)
  , (k3, cd "owner()" [], true, w k1)
  , (k3, cd "initializedVersion()" [], true, w 1)
  , (k2, cd "mint(address,uint256)" [.n k2, .n 100], false,
      err "OwnableUnauthorizedAccount(address)" [k2])
  , (k1, cd "mint(address,uint256)" [.n k2, .n 100], true, [])
  , (k3, cd "balanceOf(address)" [.n k2], true, w 100)
  , (k3, cd "totalSupply()" [], true, w 100)
  , (k2, cd "transfer(address,uint256)" [.n k3, .n 30], true, w 1)
  , (k2, cd "transfer(address,uint256)" [.n k3, .n 1000], false,
      err "ERC20InsufficientBalance(address,uint256,uint256)" [k2, 70, 1000])
  , (k2, cd "transfer(address,uint256)" [.n 0, .n 1], false,
      err "ERC20InvalidReceiver(address)" [0])
  , (k2, cd "approve(address,uint256)" [.n k1, .n 50], true, w 1)
  , (k3, cd "allowance(address,address)" [.n k2, .n k1], true, w 50)
  , (k1, cd "transferFrom(address,address,uint256)" [.n k2, .n k3, .n 20], true, w 1)
  , (k3, cd "allowance(address,address)" [.n k2, .n k1], true, w 30)
  , (k1, cd "transferFrom(address,address,uint256)" [.n k2, .n k3, .n 31], false,
      err "ERC20InsufficientAllowance(address,uint256,uint256)" [k1, 30, 31])
  , (k1, cd "burn(address,uint256)" [.n k3, .n 10], true, [])
  , (k3, cd "balanceOf(address)" [.n k3], true, w 40)
  , (k3, cd "balanceOf(address)" [.n k2], true, w 50)
  , (k3, cd "totalSupply()" [], true, w 90)
  , (k1, cd "transferOwnership(address)" [.n k3], true, [])
  , (k3, cd "owner()" [], true, w k3)
  , (k1, cd "reinitialize(uint64)" [.n 1], false, err "InvalidInitialization()" [])
  , (k1, cd "reinitialize(uint64)" [.n 2], true, [])
  , (k1, cd "initializedVersion()" [], true, w 2)
  , (k3, cd "renounceOwnership()" [], true, [])
  , (k3, cd "owner()" [], true, w 0) ]

/-- Final non-zero storage, as observed on the EVM: Initializable version 2,
    ERC20 name/symbol/supply, balances of K2 and K3, the K2→K1 allowance (the
    owner slot was renounced to 0). -/
def finalStorage : List (Nat × Nat) :=
  [ (0xf0c57e16840df040f15088dc2f81fe391c3923bec73e23a9662efc9c229c6a00,
     0x0000000000000000000000000000000000000000000000000000000000000002)
  , (0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace03,
     0x546f6b656e00000000000000000000000000000000000000000000000000000a)
  , (0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace04,
     0x544f4b0000000000000000000000000000000000000000000000000000000006)
  , (0x52c63247e1f47db19d5ce0460030c497f067ca4cebf71ba98eeadabe20bace02,
     0x000000000000000000000000000000000000000000000000000000000000005a)
  , (0xeda5c5bd70d2e6b72fa4318c5ed1307e1dc8d8365e797b56f890e365f5f8c2b9,
     0x0000000000000000000000000000000000000000000000000000000000000032)
  , (0xd5b0e68461ae82845d4ca68bd12c29f88e87fb193bc6b490982b3d7ebf98180d,
     0x0000000000000000000000000000000000000000000000000000000000000028)
  , (0x57c05f5ab709a59d8dc4feaf8e6f6f925f00d4d808a93e5b5edce88a1cacf038,
     0x000000000000000000000000000000000000000000000000000000000000001e) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool := do
  let (state, ok) ← replay source steps
  pure (ok && storageIs state finalStorage)

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.OpenZeppelinUpgradeableErc20OwnablePinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.OpenZeppelinUpgradeableErc20OwnablePinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.OpenZeppelinUpgradeableErc20Ownable
