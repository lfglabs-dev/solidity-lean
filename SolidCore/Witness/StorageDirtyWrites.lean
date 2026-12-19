/-
Writes over storage words Solidity itself never produces (pinned by the Forge
lane `tests/forge-harness/storage-dirty-writes`).

Three faults, all invisible on storage written by Solidity alone:
* A value narrower than 32 bytes alone in its slot (`mapping(k => bool)`,
  `address[]`, ...) overwrote the whole word; solc replaces only the value's own
  bytes. Narrow `uintN` mapping values and `uint136`..`uint248` array elements
  were also read without a mask, their lowered layout having lost the width.
* Assigning `bytes`/`string` over a malformed length header treated the old
  value as empty; solc reads the header first and reverts with Panic(0x22).
* A whole-array copy or delete kept the unused bytes of packed slots; solc
  writes whole words there.

Each row plants its storage words, makes one call and checks the outcome and one
storage word; the Forge test runs the same calls and expects the same words.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace StorageDirtyWritesPinned

def importedSourceName : String := "tests/forge-harness/storage-dirty-writes/src/StorageDirtyWrites.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "DirtyToken"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "ping",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "StorageDirtyWritesTarget"
  abstract := false
  bases := []
  items := [(ContractItem.enumDecl
  { name := "Mode",
    cases := ["Off", "Slow", "Fast"] }), (ContractItem.structDecl
  { name := "Flagged",
    fields := [{ name := "on", ty := Ty.bool }, { name := "n", ty := Ty.uint 256 }] }), (ContractItem.structDecl
  { name := "Named",
    fields := [{ name := "name", ty := Ty.string }, { name := "n", ty := Ty.uint 256 }] }), (ContractItem.stateVar
  { name := "flags",
    ty := Ty.mapping (Ty.uint 256) (Ty.bool),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "small",
    ty := Ty.mapping (Ty.uint 256) (Ty.uint 8),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "owners",
    ty := Ty.mapping (Ty.uint 256) (Ty.address false),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "tags",
    ty := Ty.mapping (Ty.uint 256) (Ty.bytesN 4),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "modes",
    ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Mode"] })),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "tokens",
    ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["DirtyToken"] })),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "accounts",
    ty := Ty.array (Ty.address false) (none),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "ids",
    ty := Ty.array (Ty.uint 160) (none),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "triple",
    ty := Ty.array (Ty.uint 8) (some 3),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "list",
    ty := Ty.array (Ty.user ({ segments := ["Flagged"] })) (none),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "shorter",
    ty := Ty.array (Ty.user ({ segments := ["Flagged"] })) (none),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "text",
    ty := Ty.string,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "texts",
    ty := Ty.mapping (Ty.uint 256) (Ty.string),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "named",
    ty := Ty.user ({ segments := ["Named"] }),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "names",
    ty := Ty.array (Ty.string) (none),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "data",
    ty := Ty.bytes,
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setFlag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.bool, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "flags") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "clearFlag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.index (Expr.ident "flags") (Expr.ident "k")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setSmall",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 8, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "small") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "addSmall",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 8, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "small") (Expr.ident "k")) AssignOp.addAssign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setOwner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "owners") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setTag",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.bytesN 4, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "tags") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setMode",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.user ({ segments := ["Mode"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "modes") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setToken",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.user ({ segments := ["DirtyToken"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "tokens") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setAccount",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "accounts") (Expr.ident "i")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushAccount",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.address false, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "accounts") "push") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "popAccount",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "accounts") "pop") [])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "clearAccounts",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.ident "accounts"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setId",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 160, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "ids") (Expr.ident "i")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setTripleAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.uint 8, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "triple") (Expr.ident "i")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setTriple",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.array (Ty.uint 8) (some 3), location := some DataLocation.memory }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "triple") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "clearTriple",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.unary UnaryOp.delete (Expr.ident "triple"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "popFlagged",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "list") "pop") [])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "shrinkFlagged",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "list") AssignOp.assign (Expr.ident "shorter"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setText",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "text") AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setTexts",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "texts") (Expr.ident "k")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "named") AssignOp.assign (Expr.call (Expr.typeName (Ty.user ({ segments := ["Named"] }))) [Arg.positional (Expr.ident "v"), Arg.positional (Expr.literal (Literal.number "1"))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setName",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }, { name := some "v", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "names") (Expr.ident "i")) AssignOp.assign (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushName",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.string, location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "names") "push") [Arg.positional (Expr.ident "v")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pushEmpty",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "data") "push") [])]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end StorageDirtyWritesPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.StorageDirtyWrites
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig) ++ (args.map w).flatten
private def valueSlot (key slot : Nat) : Nat := Source.mappingStorageSlot slot key
private def dataSlot (slot : Nat) : Nat := Source.dynamicArrayDataSlot slot

def dirt : Nat := 0x8182838485868788898a8b8c8d8e8f909192939495969798999a9b9c9d9e9fa0
private def low (bits value : Nat) : Nat := dirt / 2 ^ bits * 2 ^ bits + value

/-- `"abc"` as a calldata tail and as a short storage string. -/
private def abcTail : Nat := 0x616263 * 2 ^ 232
private def abcSlot : Nat := abcTail + 6

/-- `(calldata, planted (slot, word) pairs, observed slot, expected word)`;
    `none` expects Panic(0x22). -/
abbrev Row := List Nat × List (Nat × Nat) × Nat × Option Nat

def mappingValueRows : List Row :=
  [ (cd "setFlag(uint256,bool)" [7, 1], [(valueSlot 7 0, 256)], valueSlot 7 0, some 257)
  , (cd "setFlag(uint256,bool)" [7, 0], [(valueSlot 7 0, dirt)], valueSlot 7 0, some (low 8 0))
  , (cd "clearFlag(uint256)" [7], [(valueSlot 7 0, 257)], valueSlot 7 0, some 256)
  , (cd "setSmall(uint256,uint8)" [7, 5], [(valueSlot 7 1, dirt)], valueSlot 7 1, some (low 8 5))
  , (cd "addSmall(uint256,uint8)" [7, 5], [(valueSlot 7 1, 256 + 9)], valueSlot 7 1, some (256 + 14))
  , (cd "setOwner(uint256,address)" [7, 0xabcd], [(valueSlot 7 2, dirt)], valueSlot 7 2,
      some (low 160 0xabcd))
  , (cd "setTag(uint256,bytes4)" [7, 0x11223344 * 2 ^ 224], [(valueSlot 7 3, dirt)], valueSlot 7 3,
      some (low 32 0x11223344))
  , (cd "setMode(uint256,uint8)" [7, 2], [(valueSlot 7 4, dirt)], valueSlot 7 4, some (low 8 2))
  , (cd "setToken(uint256,address)" [7, 0xabcd], [(valueSlot 7 5, dirt)], valueSlot 7 5,
      some (low 160 0xabcd)) ]

def arrayElementRows : List Row :=
  [ (cd "setAccount(uint256,address)" [1, 0xabcd], [(6, 2), (dataSlot 6 + 1, dirt)], dataSlot 6 + 1,
      some (low 160 0xabcd))
  , (cd "pushAccount(address)" [0xabcd], [(6, 2), (dataSlot 6 + 2, dirt)], dataSlot 6 + 2,
      some (low 160 0xabcd))
  , (cd "popAccount()" [], [(6, 3), (dataSlot 6 + 2, dirt)], dataSlot 6 + 2, some (low 160 0))
  , (cd "clearAccounts()" [], [(6, 2), (dataSlot 6 + 1, dirt)], dataSlot 6 + 1, some 0)
  , (cd "setId(uint256,uint160)" [1, 5], [(7, 2), (dataSlot 7 + 1, dirt)], dataSlot 7 + 1,
      some (low 160 5))
  , (cd "setTripleAt(uint256,uint8)" [0, 5], [(8, dirt)], 8, some (low 8 5)) ]

def wholeArrayRows : List Row :=
  [ (cd "setTriple(uint8[3])" [1, 2, 3], [(8, dirt)], 8, some 0x030201)
  , (cd "clearTriple()" [], [(8, dirt)], 8, some 0)
  , (cd "shrinkFlagged()" [], [(9, 2), (10, 1), (dataSlot 9 + 2, dirt)], dataSlot 9 + 2, some 0)
  , (cd "popFlagged()" [], [(9, 2), (dataSlot 9 + 2, dirt)], dataSlot 9 + 2, some (low 8 0)) ]

def byteArrayHeaderRows : List Row :=
  [ (cd "setText(string)" [32, 3, abcTail], [(11, 11)], 11, none)
  , (cd "setText(string)" [32, 3, abcTail], [(11, 64)], 11, none)
  , (cd "setText(string)" [32, 0], [(11, 63)], 11, none)
  , (cd "setTexts(uint256,string)" [7, 64, 3, abcTail], [(valueSlot 7 12, 11)], valueSlot 7 12, none)
  , (cd "setNamed(string)" [32, 3, abcTail], [(13, 11)], 13, none)
  , (cd "setName(uint256,string)" [0, 64, 3, abcTail], [(15, 1), (dataSlot 15, 11)], dataSlot 15, none)
  , (cd "pushName(string)" [32, 3, abcTail], [(15, 1), (dataSlot 15 + 1, 11)], dataSlot 15 + 1, none)
  , (cd "setText(string)" [32, 3, abcTail], [(11, low 8 10)], 11, some abcSlot)
  , (cd "setText(string)" [32, 3, abcTail], [(11, 65), (dataSlot 11, dirt)], dataSlot 11, some 0)
  , (cd "setText(string)" [32, 3, abcTail], [(11, 65), (dataSlot 11, dirt)], 11, some abcSlot)
  , (cd "pushEmpty()" [], [(16, low 8 10)], 16, some (low 8 12)) ]

private def panic22 : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature "Panic(uint256)") ++ w 0x22

def rowsMatchOn (source : SourceUnit) (rows : List Row) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "StorageDirtyWritesTarget"
  rows.allM fun (calldata, plants, slot, expected) => do
    let state := plants.foldl (fun s plant => s.storeSlot plant.1 plant.2) Source.State.empty
    let r ← CheckedContract.callCalldataAt 2000 c state c.core.context.self calldata
    pure <|
      match expected with
      | some word => r.success && r.state.loadSlot slot == word
      | none => !r.success && r.output == panic22

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.StorageDirtyWritesPinned.importedSourceUnit

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.StorageDirtyWritesPinned.importedContractAccepted
#guard isOkTrue (rowsMatchOn pinnedSource mappingValueRows)
#guard isOkTrue (rowsMatchOn pinnedSource arrayElementRows)
#guard isOkTrue (rowsMatchOn pinnedSource wholeArrayRows)
#guard isOkTrue (rowsMatchOn pinnedSource byteArrayHeaderRows)

end SolidCore.Solidity.Witness.StorageDirtyWrites
