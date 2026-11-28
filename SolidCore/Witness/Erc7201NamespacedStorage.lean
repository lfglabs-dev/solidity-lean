/-
ERC-7201 namespaced storage through the assembly getter idiom (pinned by the
Forge lane `tests/forge-harness/erc7201-namespaced-storage`; mechanism in
`docs/assembly-idioms.md`).

`function _getS() private pure returns (S storage $) { assembly { $.slot := LOC } }`
is the only inline assembly the importer accepts for this idiom: a matched
block becomes `Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" LOC)`, lowered to
`Source.Stmt.storageAliasAssignSlot`, which re-points the return pointer to
`Value.storageSlotRef LOC layout(S)`. Every later use (fields, packing,
mapping/array derivation, delete, compound assignment, local binding,
internal-call arguments and returns, library receivers) is the existing
early-bound storage-pointer machinery rooted at that slot.

The witness replays the Forge test's two transaction sequences (fresh state
each), compares success and the exact returndata bytes per step, and then
compares the COMPLETE final storage map (every non-zero slot) with the set the
EVM produced (the Forge test collects every written slot with `vm.accesses`).
It also pins the typing rule of the intrinsic on small hand-built units.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace Erc7201NamespacedStoragePinned

def importedSourceName : String := "tests/forge-harness/erc7201-namespaced-storage/src/Erc7201NamespacedStorage.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "CounterLib"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Counter",
    fields := [{ name := "value", ty := Ty.uint 128 }, { name := "bumps", ty := Ty.uint 128 }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bump",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "c", ty := Ty.user ({ segments := ["Counter"] }), location := some DataLocation.storage }, { name := some "by", ty := Ty.uint 128, location := none }],
    returns := [{ name := none, ty := Ty.uint 128, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "value") AssignOp.addAssign (Expr.ident "by")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "c") "bumps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.member (Expr.ident "c") "value"))]) })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "NamespacedBase"
  abstract := true
  bases := []
  items := [(ContractItem.structDecl
  { name := "BaseStorage",
    fields := [{ name := "owner", ty := Ty.address false }, { name := "nonce", ty := Ty.uint 32 }, { name := "paused", ty := Ty.bool }, { name := "credits", ty := Ty.mapping (Ty.address false) (Ty.uint 256) }] }), (ContractItem.stateVar
  { name := "BASE_STORAGE_LOCATION",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x2660457b0956f021f4bdfced65d68d57be691404dbfc3e57e1a5a4192a415200")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_getBaseStorage",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["BaseStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 17357985101937791113531802251577790375540293659059686467609789880628714492416)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setOwner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["BaseStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getBaseStorage") [])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "owner") AssignOp.assign (Expr.ident "who")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "$") "nonce") AssignOp.addAssign (Expr.literal (Literal.number "1")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pause",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "p", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_getBaseStorage") []) "paused") AssignOp.assign (Expr.ident "p"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "baseInfo",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }, { name := none, ty := Ty.uint 32, location := none }, { name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "$", ty := Ty.user ({ segments := ["BaseStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_getBaseStorage") [])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "$") "owner"), TupleItem.value (Expr.member (Expr.ident "$") "nonce"), TupleItem.value (Expr.member (Expr.ident "$") "paused")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "credit",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.call (Expr.ident "_getBaseStorage") []) "credits") (Expr.ident "who")) AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "creditOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "who", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "_getBaseStorage") []) "credits") (Expr.ident "who")))]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "NamespacedStorageTarget"
  abstract := false
  bases := [{ base := { segments := ["NamespacedBase"] }, args := [] }]
  items := [(ContractItem.usingDecl
  { library := { segments := ["CounterLib"] },
    functions := [],
    target := some (Ty.user ({ segments := ["CounterLib", "Counter"] })),
    global := false }), (ContractItem.structDecl
  { name := "Pair",
    fields := [{ name := "left", ty := Ty.uint 64 }, { name := "right", ty := Ty.uint 64 }] }), (ContractItem.structDecl
  { name := "Record",
    fields := [{ name := "amount", ty := Ty.uint 128 }, { name := "stamp", ty := Ty.uint 64 }, { name := "live", ty := Ty.bool }, { name := "pair", ty := Ty.user ({ segments := ["Pair"] }) }] }), (ContractItem.structDecl
  { name := "MainStorage",
    fields := [{ name := "total", ty := Ty.uint 256 }, { name := "tiny", ty := Ty.uint 8 }, { name := "signedSmall", ty := Ty.int 16 }, { name := "tag", ty := Ty.bytesN 4 }, { name := "account", ty := Ty.address false }, { name := "pair", ty := Ty.user ({ segments := ["Pair"] }) }, { name := "records", ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Record"] })) }, { name := "list", ty := Ty.array (Ty.uint 256) (none) }, { name := "fixedList", ty := Ty.array (Ty.uint 32) (some 3) }, { name := "flags", ty := Ty.mapping (Ty.address false) (Ty.mapping (Ty.uint 256) (Ty.bool)) }, { name := "counter", ty := Ty.user ({ segments := ["CounterLib", "Counter"] }) }, { name := "label", ty := Ty.string }] }), (ContractItem.structDecl
  { name := "AuxStorage",
    fields := [{ name := "x", ty := Ty.uint 256 }, { name := "buckets", ty := Ty.mapping (Ty.uint 256) (Ty.array (Ty.uint 256) (none)) }] }), (ContractItem.stateVar
  { name := "plain",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "MAIN_STORAGE_LOCATION",
    ty := Ty.bytesN 32,
    visibility := some Visibility.private_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.literal (Literal.number "0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab500")) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_main",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "s", ty := Ty.user ({ segments := ["MainStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "s" 10958655983261152271848436692291137275443024275653522991983264966744321209600)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_aux",
    visibility := some Visibility.private_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := some "$", ty := Ty.user ({ segments := ["AuxStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.storageSlotBind "$" 42320920615987373693064061808995057524147672285169195475631647293269224962304)]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_mainAgain",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.user ({ segments := ["MainStorage"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_main") []))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_record",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.user ({ segments := ["Record"] }), location := some DataLocation.storage }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_addTotal",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "m", ty := Ty.user ({ segments := ["MainStorage"] }), location := some DataLocation.storage }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "total") AssignOp.addAssign (Expr.ident "v")), Stmt.returnValues (some (Expr.member (Expr.ident "m") "total"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setPlain",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "plain") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addTotal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_addTotal") [Arg.positional (Expr.call (Expr.ident "_main") []), Arg.positional (Expr.ident "v")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "total",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_mainAgain") []) "total"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setPacked",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "tiny", ty := Ty.uint 8, location := none }, { name := some "signedSmall", ty := Ty.int 16, location := none }, { name := some "tag", ty := Ty.bytesN 4, location := none }, { name := some "account", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["MainStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_main") [])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "tiny") AssignOp.assign (Expr.ident "tiny")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "signedSmall") AssignOp.assign (Expr.ident "signedSmall")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "tag") AssignOp.assign (Expr.ident "tag")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "account") AssignOp.assign (Expr.ident "account"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "packed",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 8, location := none }, { name := none, ty := Ty.int 16, location := none }, { name := none, ty := Ty.bytesN 4, location := none }, { name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["MainStorage"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_mainAgain") [])), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "m") "tiny"), TupleItem.value (Expr.member (Expr.ident "m") "signedSmall"), TupleItem.value (Expr.member (Expr.ident "m") "tag"), TupleItem.value (Expr.member (Expr.ident "m") "account")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tinyAdd",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 8, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_main") []) "tiny") AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setPair",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "left", ty := Ty.uint 64, location := none }, { name := some "right", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_main") []) "pair") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["Pair"] }))) [Arg.positional (Expr.ident "left"), Arg.positional (Expr.ident "right")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pairSum",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "p", ty := Ty.user ({ segments := ["Pair"] }), location := some DataLocation.storage }] (some (Expr.member (Expr.call (Expr.ident "_main") []) "pair")), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.member (Expr.ident "p") "left")]) (Expr.member (Expr.ident "p") "right")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setRecord",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "amount", ty := Ty.uint 128, location := none }, { name := some "stamp", ty := Ty.uint 64, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.user ({ segments := ["Record"] }), location := some DataLocation.storage }] (some (Expr.call (Expr.ident "_record") [Arg.positional (Expr.ident "k")])), Stmt.expr (Expr.assign (Expr.member (Expr.ident "r") "amount") AssignOp.assign (Expr.ident "amount")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "r") "stamp") AssignOp.assign (Expr.ident "stamp")), Stmt.expr (Expr.assign (Expr.member (Expr.ident "r") "live") AssignOp.assign (Expr.literal (Literal.bool true))), Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.ident "r") "pair") "right") AssignOp.assign (Expr.call (Expr.typeName (Ty.uint 64)) [Arg.positional (Expr.ident "k")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "record",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 128, location := none }, { name := none, ty := Ty.uint 64, location := none }, { name := none, ty := Ty.bool, location := none }, { name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.user ({ segments := ["Record"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "k"))), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "r") "amount"), TupleItem.value (Expr.member (Expr.ident "r") "stamp"), TupleItem.value (Expr.member (Expr.ident "r") "live"), TupleItem.value (Expr.member (Expr.member (Expr.ident "r") "pair") "right")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "recordAmountAdd",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 128, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "k")) "amount") AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "deleteRecordPair",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "k")) "pair"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "deleteRecord",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pickAmount",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }, { name := some "second", ty := Ty.bool, location := none }],
    returns := [{ name := none, ty := Ty.uint 128, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "r", ty := Ty.user ({ segments := ["Record"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "a"))), Stmt.ifElse (Expr.ident "second") (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "r") AssignOp.assign (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "records") (Expr.ident "b")))]) none, Stmt.returnValues (some (Expr.member (Expr.ident "r") "amount"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "push",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.call (Expr.ident "_main") []) "list") "push") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pop",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.member (Expr.call (Expr.ident "_main") []) "list") "pop") [])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "listAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "list") (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "listLength",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.call (Expr.ident "_mainAgain") []) "list") "length"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "deleteList",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.member (Expr.call (Expr.ident "_main") []) "list"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setFixed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 32, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "fixedList") (Expr.ident "i")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "fixedAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "fixedList") (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setFlag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }, { name := some "k", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "flags") (Expr.ident "a")) (Expr.ident "k")) AssignOp.assign (Expr.ident "b"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "flag",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "a", ty := Ty.address false, location := none }, { name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.index (Expr.member (Expr.call (Expr.ident "_main") []) "flags") (Expr.ident "a")) (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "bumpCounter",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "by", ty := Ty.uint 128, location := none }],
    returns := [{ name := none, ty := Ty.uint 128, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.member (Expr.call (Expr.ident "_main") []) "counter") "bump") [Arg.positional (Expr.ident "by")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "counterInfo",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 128, location := none }, { name := none, ty := Ty.uint 128, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "c", ty := Ty.user ({ segments := ["CounterLib", "Counter"] }), location := some DataLocation.storage }] (some (Expr.member (Expr.call (Expr.ident "_main") []) "counter")), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "c") "value"), TupleItem.value (Expr.member (Expr.ident "c") "bumps")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setLabel",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "text", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_main") []) "label") AssignOp.assign (Expr.ident "text"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "label",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.string, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_main") []) "label"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "auxSet",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "x", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.call (Expr.ident "_aux") []) "x") AssignOp.assign (Expr.ident "x"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "auxGet",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.call (Expr.ident "_aux") []) "x"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "auxPush",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_aux") []) "buckets") (Expr.ident "k")) "push") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "auxAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.index (Expr.member (Expr.call (Expr.ident "_aux") []) "buckets") (Expr.ident "k")) (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "auxLength",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.index (Expr.member (Expr.call (Expr.ident "_aux") []) "buckets") (Expr.ident "k")) "length"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end Erc7201NamespacedStoragePinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.Erc7201NamespacedStorage
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def panic (code : Nat) : List Nat := sel "Panic(uint256)" ++ w code

/-- ABI tail of one dynamic `string`: length word, then the bytes padded. -/
private def strTail (s : String) : List Nat :=
  let bytes := s.toUTF8.toList.map (·.toNat)
  let pad := (32 - bytes.length % 32) % 32
  w bytes.length ++ bytes ++ List.replicate pad 0
/-- Calldata of a function whose single argument is a `string`. -/
private def cdStr (sig : String) (s : String) : List Nat :=
  sel sig ++ w 32 ++ strTail s
/-- Returndata of a single `string`. -/
private def retStr (s : String) : List Nat := w 32 ++ strTail s

private def k1 : Nat := 0xA1
private def k2 : Nat := 0xB2
private def k3 : Nat := 0xC3
private def u128max : Nat := 2 ^ 128 - 1
private def u256max : Nat := 2 ^ 256 - 1
private def neg (n : Nat) : Nat := 2 ^ 256 - n
private def tag : Nat := 0xdeadbeef * 2 ^ 224
private def long : String := "a label that is longer than thirty-one bytes"

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

/-- Run the steps in order from the empty state; the final state and `true`
    iff every step's success flag and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) :
    Except TypeError (Source.State × Bool) := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "NamespacedStorageTarget"
  steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldata 20000 c acc.1 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (Source.State.empty, true)

/-- The final storage map equals `expected` exactly: same non-zero slots,
    same words. -/
def storageIs (state : Source.State) (expected : List (Nat × Nat)) : Bool :=
  let nonzero := state.storage.toList.filter (fun p => p.2 != 0)
  nonzero.length == expected.length &&
    expected.all (fun e => nonzero.any (fun p => p.1 == e.1 && p.2 == e.2))

def mainSteps : List Step :=
  [ (cd "total()" [], true, w 0)
  , (cd "addTotal(uint256)" [5], true, w 5)
  , (cd "addTotal(uint256)" [7], true, w 12)
  , (cd "addTotal(uint256)" [u256max], false, panic 0x11)
  , (cd "total()" [], true, w 12)
  , (cd "setPacked(uint8,int16,bytes4,address)" [200, neg 3, tag, k3], true, [])
  , (cd "packed()" [], true, w 200 ++ w (neg 3) ++ w tag ++ w k3)
  , (cd "tinyAdd(uint8)" [55], true, [])
  , (cd "tinyAdd(uint8)" [1], false, panic 0x11)
  , (cd "packed()" [], true, w 255 ++ w (neg 3) ++ w tag ++ w k3)
  , (cd "setPair(uint64,uint64)" [3, 4], true, [])
  , (cd "pairSum()" [], true, w 7)
  , (cd "setRecord(uint256,uint128,uint64)" [1, 100, 9], true, [])
  , (cd "record(uint256)" [1], true, w 100 ++ w 9 ++ w 1 ++ w 1)
  , (cd "setRecord(uint256,uint128,uint64)" [2, 200, 8], true, [])
  , (cd "recordAmountAdd(uint256,uint128)" [1, 5], true, [])
  , (cd "record(uint256)" [1], true, w 105 ++ w 9 ++ w 1 ++ w 1)
  , (cd "recordAmountAdd(uint256,uint128)" [1, u128max], false, panic 0x11)
  , (cd "pickAmount(uint256,uint256,bool)" [1, 2, 0], true, w 105)
  , (cd "pickAmount(uint256,uint256,bool)" [1, 2, 1], true, w 200)
  , (cd "deleteRecordPair(uint256)" [1], true, [])
  , (cd "record(uint256)" [1], true, w 105 ++ w 9 ++ w 1 ++ w 0)
  , (cd "deleteRecord(uint256)" [2], true, [])
  , (cd "record(uint256)" [2], true, w 0 ++ w 0 ++ w 0 ++ w 0)
  , (cd "listAt(uint256)" [0], false, panic 0x32)
  , (cd "push(uint256)" [11], true, [])
  , (cd "push(uint256)" [22], true, [])
  , (cd "push(uint256)" [33], true, [])
  , (cd "listLength()" [], true, w 3)
  , (cd "listAt(uint256)" [1], true, w 22)
  , (cd "pop()" [], true, [])
  , (cd "listLength()" [], true, w 2)
  , (cd "listAt(uint256)" [2], false, panic 0x32)
  , (cd "setFixed(uint256,uint32)" [2, 77], true, [])
  , (cd "fixedAt(uint256)" [2], true, w 77)
  , (cd "setFixed(uint256,uint32)" [3, 1], false, panic 0x32)
  , (cd "setFlag(address,uint256,bool)" [k1, 5, 1], true, [])
  , (cd "flag(address,uint256)" [k1, 5], true, w 1)
  , (cd "flag(address,uint256)" [k1, 6], true, w 0)
  , (cd "bumpCounter(uint128)" [10], true, w 10)
  , (cd "bumpCounter(uint128)" [5], true, w 15)
  , (cd "counterInfo()" [], true, w 15 ++ w 2)
  , (cdStr "setLabel(string)" "short", true, [])
  , (cd "label()" [], true, retStr "short")
  , (cdStr "setLabel(string)" long, true, [])
  , (cd "label()" [], true, retStr long) ]

/-- Final non-zero storage after `mainSteps`, as observed on the EVM. -/
def mainStorage : List (Nat × Nat) :=
  [ (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab500,
     0x000000000000000000000000000000000000000000000000000000000000000c)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab501,
     0x000000000000000000000000000000000000000000000000c3deadbeeffffdff)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab502,
     0x0000000000000000000000000000000000000000000000040000000000000003)
  , (0xc073dbb8204603677eaa4d3c770f75e57e5e875a1dab880f2ebfa458f16a6fdc,
     0x0000000000000001000000000000000900000000000000000000000000000069)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab504,
     0x0000000000000000000000000000000000000000000000000000000000000002)
  , (0x584fc993980b1510997d7f4fb8a4aa25474929b9cf5d3f01cfd50f1e8248d36b,
     0x000000000000000000000000000000000000000000000000000000000000000b)
  , (0x584fc993980b1510997d7f4fb8a4aa25474929b9cf5d3f01cfd50f1e8248d36c,
     0x0000000000000000000000000000000000000000000000000000000000000016)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab505,
     0x00000000000000000000000000000000000000000000004d0000000000000000)
  , (0xd340443284350d5ac05f0bf5a95a0827ca3b1132530be0c43d28642859532639,
     0x0000000000000000000000000000000000000000000000000000000000000001)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab507,
     0x000000000000000000000000000000020000000000000000000000000000000f)
  , (0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab508,
     0x0000000000000000000000000000000000000000000000000000000000000059)
  , (0x00d62e98da69c98ef8e43b4c365bd71af5c5dfebfd87d7d18c32a305dc75d02b,
     0x61206c6162656c2074686174206973206c6f6e676572207468616e2074686972)
  , (0x00d62e98da69c98ef8e43b4c365bd71af5c5dfebfd87d7d18c32a305dc75d02c,
     0x74792d6f6e652062797465730000000000000000000000000000000000000000) ]

def auxSteps : List Step :=
  [ (cd "setPlain(uint256)" [9], true, [])
  , (cd "plain()" [], true, w 9)
  , (cd "auxSet(uint256)" [41], true, [])
  , (cd "auxGet()" [], true, w 41)
  , (cd "auxPush(uint256,uint256)" [7, 1], true, [])
  , (cd "auxPush(uint256,uint256)" [7, 2], true, [])
  , (cd "auxLength(uint256)" [7], true, w 2)
  , (cd "auxAt(uint256,uint256)" [7, 1], true, w 2)
  , (cd "auxAt(uint256,uint256)" [7, 2], false, panic 0x32)
  , (cd "auxAt(uint256,uint256)" [8, 0], false, panic 0x32)
  , (cd "setOwner(address)" [k2], true, [])
  , (cd "setOwner(address)" [k2], true, [])
  , (cd "baseInfo()" [], true, w k2 ++ w 2 ++ w 0)
  , (cd "pause(bool)" [1], true, [])
  , (cd "baseInfo()" [], true, w k2 ++ w 2 ++ w 1)
  , (cd "credit(address,uint256)" [k1, 10], true, [])
  , (cd "credit(address,uint256)" [k1, 5], true, [])
  , (cd "creditOf(address)" [k1], true, w 15)
  , (cd "push(uint256)" [1], true, [])
  , (cd "push(uint256)" [2], true, [])
  , (cd "deleteList()" [], true, [])
  , (cd "listLength()" [], true, w 0)
  , (cdStr "setLabel(string)" long, true, [])
  , (cdStr "setLabel(string)" "", true, [])
  , (cd "label()" [], true, retStr "") ]

/-- Final non-zero storage after `auxSteps`: `plain` at slot 0 plus the aux
    and base namespaces; the deleted list and cleared label leave nothing. -/
def auxStorage : List (Nat × Nat) :=
  [ (0x0000000000000000000000000000000000000000000000000000000000000000,
     0x0000000000000000000000000000000000000000000000000000000000000009)
  , (0x5d90cace8407d6ad029316b012b3dd74d13178a65d28fac8b05b0a323703b900,
     0x0000000000000000000000000000000000000000000000000000000000000029)
  , (0x41d965762f3338e180962ab80ef3f2dc10cd55d61e9f12ffd21afddf2f931203,
     0x0000000000000000000000000000000000000000000000000000000000000002)
  , (0xbca96539ea1f6df589bec57a41eff5046ab34c2dfebb4fe1bc753859878bdb50,
     0x0000000000000000000000000000000000000000000000000000000000000001)
  , (0xbca96539ea1f6df589bec57a41eff5046ab34c2dfebb4fe1bc753859878bdb51,
     0x0000000000000000000000000000000000000000000000000000000000000002)
  , (0x2660457b0956f021f4bdfced65d68d57be691404dbfc3e57e1a5a4192a415200,
     0x00000000000000010000000200000000000000000000000000000000000000b2)
  , (0x07ae91f37e949d6ba6698a943478a890b1b5e272433ab5e84477a3696ad364b2,
     0x000000000000000000000000000000000000000000000000000000000000000f) ]

def sequenceMatchesOn (source : SourceUnit) (steps : List Step)
    (expected : List (Nat × Nat)) : Except TypeError Bool := do
  let (state, ok) ← replay source steps
  pure (ok && storageIs state expected)

def mainNamespaceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  sequenceMatchesOn source mainSteps mainStorage
def auxBaseAndClearsMatchOn (source : SourceUnit) : Except TypeError Bool :=
  sequenceMatchesOn source auxSteps auxStorage

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.Erc7201NamespacedStoragePinned.importedSourceUnit
def mainNamespaceMatches : Except TypeError Bool :=
  mainNamespaceMatchesOn pinnedSource
def auxBaseAndClearsMatch : Except TypeError Bool :=
  auxBaseAndClearsMatchOn pinnedSource

/-! ### Typing rule of the intrinsic

A one-function unit whose getter body is exactly the intrinsic. Only a local
`storage` pointer of struct type with a 256-bit slot is accepted; the intrinsic
also discharges storage-pointer-return definite assignment (without it the
same getter is rejected, as solc 3464 does). -/

def probeUnit (retTy : Ty) (loc : Option DataLocation) (body : List Stmt) :
    SourceUnit :=
  { items :=
    [ SourceItem.pragma "solidity" "0.8.35"
    , SourceItem.contract
      { kind := ContractKind.contract
        name := "IdiomProbe"
        abstract := false
        bases := []
        items :=
          [ ContractItem.structDecl
              { name := "S", fields := [{ name := "a", ty := Ty.uint 256 }] }
          , ContractItem.function
              { kind := FunctionKind.function
                name := some "_get"
                visibility := some Visibility.private_
                mutability := StateMutability.pure
                params := []
                returns := [{ name := some "r", ty := retTy, location := loc }]
                virtual := false
                override? := none
                modifiers := []
                body := some (Stmt.block body) } ] } ] }

private def sTy : Ty := Ty.user { segments := ["S"] }
private def bind (target : Name) (slot : Nat) : Stmt :=
  Stmt.asmIdiom (AsmIdiom.storageSlotBind target slot)
private def accepted (u : SourceUnit) : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit u)

def intrinsicTypingMatches : Bool :=
  accepted (probeUnit sTy (some DataLocation.storage) [bind "r" 5]) &&
  accepted (probeUnit sTy (some DataLocation.storage) [bind "r" (2 ^ 256 - 1)]) &&
  -- definite assignment: the bare getter is rejected without the intrinsic
  !accepted (probeUnit sTy (some DataLocation.storage) []) &&
  -- slot wider than 256 bits
  !accepted (probeUnit sTy (some DataLocation.storage) [bind "r" (2 ^ 256)]) &&
  -- target is not the storage pointer in scope
  !accepted (probeUnit sTy (some DataLocation.storage) [bind "q" 5]) &&
  -- target is a memory struct, not a storage pointer
  !accepted (probeUnit sTy (some DataLocation.memory) [bind "r" 5]) &&
  -- target is a value type
  !accepted (probeUnit (Ty.uint 256) none [bind "r" 5]) &&
  -- target is a storage pointer, but not to a struct
  !accepted (probeUnit (Ty.mapping (Ty.uint 256) (Ty.uint 256))
    (some DataLocation.storage) [bind "r" 5]) &&
  -- general inline assembly stays rejected
  !accepted (probeUnit sTy (some DataLocation.storage)
    [Stmt.inlineAssembly "r.slot := 5"])

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.Erc7201NamespacedStoragePinned.importedContractAccepted
#guard isOkTrue mainNamespaceMatches
#guard isOkTrue auxBaseAndClearsMatch
#guard intrinsicTypingMatches

end SolidCore.Solidity.Witness.Erc7201NamespacedStorage
