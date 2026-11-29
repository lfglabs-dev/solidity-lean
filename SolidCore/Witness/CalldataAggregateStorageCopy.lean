/-
A calldata struct or array assigned straight into storage (`m[k] = p;`,
`s = p;`, `arr = xs;`) (pinned by the Forge lane
`tests/forge-harness/calldata-aggregate-storage-copy`).

Such an assignment reverted with `Panic(0)` where solc copies. A calldata
parameter's value carries `abiLazy` validators (checked on use, as solc's
calldata validators), and the storage write materialises its value with
`derefMemoryValueWithFuel` under a budget of `nextMemory + 1`; every
`abiLazy` wrapper consumes one unit as well, so with no memory allocated the
budget ran out (`typeMismatch`). The budget now also counts the value's
`abiLazy` wrappers (`Runtime.storageMaterializedValue`). The witness replays
the Forge test's sequence: packed fields, a mapping value, a dynamic array
(grow and shrink, the tail cleared), a struct with a dynamic member and a
nested struct, a nested struct member alone, a fixed array, and a dirty
narrow field that reverts the copy.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace CalldataAggregateStorageCopyPinned

def importedSourceName : String := "tests/forge-harness/calldata-aggregate-storage-copy/src/CalldataAggregateStorageCopy.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "CalldataCopyTarget"
  abstract := false
  bases := []
  items := [(ContractItem.structDecl
  { name := "Packed",
    fields := [{ name := "a", ty := Ty.uint 256 }, { name := "b", ty := Ty.address false }, { name := "c", ty := Ty.uint 16 }, { name := "d", ty := Ty.bool }] }), (ContractItem.structDecl
  { name := "Inner",
    fields := [{ name := "x", ty := Ty.uint 64 }, { name := "y", ty := Ty.uint 64 }] }), (ContractItem.structDecl
  { name := "WithArray",
    fields := [{ name := "head", ty := Ty.uint 256 }, { name := "items", ty := Ty.array (Ty.uint 256) (none) }, { name := "inner", ty := Ty.user ({ segments := ["Inner"] }) }] }), (ContractItem.stateVar
  { name := "packedOf",
    ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["Packed"] })),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "single",
    ty := Ty.user ({ segments := ["Packed"] }),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "list",
    ty := Ty.array (Ty.uint 256) (none),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "withArrayOf",
    ty := Ty.mapping (Ty.uint 256) (Ty.user ({ segments := ["WithArray"] })),
    visibility := some Visibility.private_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "fixedTriple",
    ty := Ty.array (Ty.uint 32) (some 3),
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setPacked",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "p", ty := Ty.user ({ segments := ["Packed"] }), location := some DataLocation.calldata }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "packedOf") (Expr.ident "k")) AssignOp.assign (Expr.ident "p"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setSingle",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "p", ty := Ty.user ({ segments := ["Packed"] }), location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 16, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "single") AssignOp.assign (Expr.ident "p")), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "single") "a"), TupleItem.value (Expr.member (Expr.ident "single") "c")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setList",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "xs", ty := Ty.array (Ty.uint 256) (none), location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "list") AssignOp.assign (Expr.ident "xs")), Stmt.returnValues (some (Expr.member (Expr.ident "list") "length"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "listAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.ident "list") (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setWithArray",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "w", ty := Ty.user ({ segments := ["WithArray"] }), location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.index (Expr.ident "withArrayOf") (Expr.ident "k")) AssignOp.assign (Expr.ident "w")), Stmt.varDecl [{ name := some "s", ty := Ty.user ({ segments := ["WithArray"] }), location := some DataLocation.storage }] (some (Expr.index (Expr.ident "withArrayOf") (Expr.ident "k"))), Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.member (Expr.ident "s") "head"), TupleItem.value (Expr.member (Expr.member (Expr.ident "s") "items") "length"), TupleItem.value (Expr.member (Expr.member (Expr.ident "s") "inner") "y")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "withArrayItem",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.index (Expr.member (Expr.index (Expr.ident "withArrayOf") (Expr.ident "k")) "items") (Expr.ident "i")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setInner",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "k", ty := Ty.uint 256, location := none }, { name := some "inner", ty := Ty.user ({ segments := ["Inner"] }), location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 64, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.member (Expr.index (Expr.ident "withArrayOf") (Expr.ident "k")) "inner") AssignOp.assign (Expr.ident "inner")), Stmt.returnValues (some (Expr.member (Expr.member (Expr.index (Expr.ident "withArrayOf") (Expr.ident "k")) "inner") "x"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setTriple",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "t", ty := Ty.array (Ty.uint 32) (some 3), location := some DataLocation.calldata }],
    returns := [{ name := none, ty := Ty.uint 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "fixedTriple") AssignOp.assign (Expr.ident "t")), Stmt.returnValues (some (Expr.index (Expr.ident "fixedTriple") (Expr.literal (Literal.number "2"))))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl0

def importedContracts : List ContractDecl :=
  [importedContractDecl0]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end CalldataAggregateStorageCopyPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.CalldataAggregateStorageCopy
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (kind : Source.LowLevelCallKind) (target : Nat) (calldata : List Nat)
    (success : Bool) (output : List Nat) : Source.LowLevelCallResult :=
  { kind := kind, target := target, calldata := calldata, value := 0
    success := success, output := output }
private def view := Source.LowLevelCallKind.staticcall

def calleeCodes : List (Nat × List Nat) := []

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "CalldataCopyTarget"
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

/-- The Forge test's sequence. -/
def steps : List Step :=
  [ (cd "setPacked(uint256,(uint256,address,uint16,bool))" [5, 7, 66, 300, 1], true, [], [])
  , (cd "packedOf(uint256)" [5], true, w 7 ++ w 66 ++ w 300 ++ w 1, [])
  , (cd "setSingle((uint256,address,uint16,bool))" [9, 67, 301, 0], true, w 9 ++ w 301, [])
  , (cd "single()" [], true, w 9 ++ w 67 ++ w 301 ++ w 0, [])
  , (cd "setPacked(uint256,(uint256,address,uint16,bool))" [6, 7, 66, 65536, 1], false, [], [])
  , (cd "packedOf(uint256)" [6], true, w 0 ++ w 0 ++ w 0 ++ w 0, [])
  , (cd "setList(uint256[])" [32, 3, 5, 6, 7], true, w 3, [])
  , (cd "list(uint256)" [2], true, w 7, [])
  , (cd "setList(uint256[])" [32, 2, 1, 2], true, w 2, [])
  , (cd "listAt(uint256)" [2], false, sel "Panic(uint256)" ++ w 50, [])
  , (cd "setWithArray(uint256,(uint256,uint256[],(uint64,uint64)))" [1, 64, 11, 128, 3, 4, 3, 5, 6, 7], true,
      w 11 ++ w 3 ++ w 4, [])
  , (cd "withArrayItem(uint256,uint256)" [1, 1], true, w 6, [])
  , (cd "setInner(uint256,(uint64,uint64))" [1, 8, 9], true, w 8, [])
  , (cd "setTriple(uint32[3])" [1, 2, 3], true, w 3, [])
  , (cd "fixedTriple(uint256)" [1], true, w 2, []) ]

def calldataCopyMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.CalldataAggregateStorageCopyPinned.importedSourceUnit
def calldataCopyMatch : Except TypeError Bool := calldataCopyMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.CalldataAggregateStorageCopyPinned.importedContractAccepted
#guard isOkTrue calldataCopyMatch

end SolidCore.Solidity.Witness.CalldataAggregateStorageCopy
