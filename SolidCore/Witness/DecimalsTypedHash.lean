/-
OpenZeppelin v5.7 `SafeERC20.tryGetDecimals` (`AsmIdiom.staticcallUint8`) and
`MessageHashUtils.toTypedDataHash` (`AsmIdiom.typedDataHash`),
`docs/assembly-idioms.md`, pinned by the Forge lane
`tests/forge-harness/openzeppelin-decimals-typed-hash`.

`tryGetDecimals` staticcalls the token with the `decimals()` selector and a
32-byte output area and accepts a word below 256 from returndata of at least
32 bytes. The expansion issues the same request through Solidity's low-level
`staticcall` and applies the same three conditions. `toTypedDataHash` hashes
`0x1901 ‖ domainSeparator ‖ structHash` built at the free memory pointer; the
expansion is `keccak256(abi.encodePacked(uint16(0x1901), domainSeparator,
structHash))`. The lane covers tokens answering 18, 255, 256, nothing, 31
bytes, a revert, two words, 0, and an account without code (directly and
through `10 ** decimals`, which overflows for 255), and four digests. The
witness replays the Forge test's steps under fail-closed scripted responders
and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace DecimalsTypedHashPinned

def importedSourceName : String := "tests/forge-harness/openzeppelin-decimals-typed-hash/src/DecimalsTypedHash.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.library
  name := "MessageHashUtils"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "ERC5267ExtensionsNotSupported",
    params := [] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "toTypedDataHash",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "domainSeparator", ty := Ty.bytesN 32, location := none }, { name := some "structHash", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := some "digest", ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.asmIdiom (AsmIdiom.typedDataHash "digest" "domainSeparator" "structHash")]) })] }

def importedContractDecl1 : ContractDecl :=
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

def importedContractDecl2 : ContractDecl :=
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

def importedContractDecl3 : ContractDecl :=
{ kind := ContractKind.library
  name := "SafeERC20"
  abstract := false
  bases := []
  items := [(ContractItem.errorDecl
  { name := "SafeERC20FailedOperation",
    params := [{ name := some "token", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "SafeERC20FailedDecreaseAllowance",
    params := [{ name := some "spender", ty := Ty.address false, location := none }, { name := some "currentAllowance", ty := Ty.uint 256, location := none }, { name := some "requestedDecrease", ty := Ty.uint 256, location := none }] }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryGetDecimals",
    visibility := some Visibility.internal_,
    mutability := StateMutability.view,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }],
    returns := [{ name := some "success", ty := Ty.bool, location := none }, { name := some "decimals", ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "selector", ty := Ty.bytesN 4, location := none }] (some (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IERC20Metadata"] }))) "decimals") "selector")), Stmt.asmIdiom (AsmIdiom.staticcallUint8 "token" "selector" "success" "decimals")]) })] }

def importedContractDecl4 : ContractDecl :=
{ kind := ContractKind.contract
  name := "MetadataReader"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "decimalsOf",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }, { name := none, ty := Ty.uint 8, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeERC20"] }))) "tryGetDecimals") [Arg.positional (Expr.ident "token")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "scaled",
    visibility := some Visibility.external_,
    mutability := StateMutability.view,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "ok", ty := Ty.bool, location := none }, { name := some "d", ty := Ty.uint 8, location := none }] (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["SafeERC20"] }))) "tryGetDecimals") [Arg.positional (Expr.ident "token")])), Stmt.returnValues (some (Expr.ternary (Expr.ident "ok") (Expr.binary BinaryOp.mul (Expr.ident "amount") (Expr.binary BinaryOp.exp (Expr.literal (Literal.number "10")) (Expr.ident "d"))) (Expr.ident "amount")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "digest",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "domainSeparator", ty := Ty.bytesN 32, location := none }, { name := some "structHash", ty := Ty.bytesN 32, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.typeName (Ty.user ({ segments := ["MessageHashUtils"] }))) "toTypedDataHash") [Arg.positional (Expr.ident "domainSeparator"), Arg.positional (Expr.ident "structHash")]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl4

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2, importedContractDecl3, importedContractDecl4]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2, SourceItem.contract importedContractDecl3, SourceItem.contract importedContractDecl4] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end DecimalsTypedHashPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.DecimalsTypedHash
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

private def row (target : Nat) (calldata : List Nat) (success : Bool) (output : List Nat) :
    Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.staticcall, target := target, calldata := calldata, value := 0
    success := success, output := output }

/-- Accounts with code seen by the contract (a high-level call checks the
    target's code size first, as solc does). -/
def calleeCodes : List (Nat × List Nat) := (List.range 8).map (fun m => (16384 + m, [1]))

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
  let c ← CheckedProgram.contract p "MetadataReader"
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
  [ (cd "decimalsOf(address)" [16384], true, (w 1 ++ w 18),[row 16384 (cd "decimals()" []) true (w 18)])
  , (cd "scaled(address,uint256)" [16384, 3], true, (w 3000000000000000000),[row 16384 (cd "decimals()" []) true (w 18)])
  , (cd "decimalsOf(address)" [16385], true, (w 1 ++ w 255),[row 16385 (cd "decimals()" []) true (w 255)])
  , (cd "scaled(address,uint256)" [16385, 3], false, (sel "Panic(uint256)" ++ w 17),[row 16385 (cd "decimals()" []) true (w 255)])
  , (cd "decimalsOf(address)" [16386], true, (w 0 ++ w 0),[row 16386 (cd "decimals()" []) true (w 256)])
  , (cd "scaled(address,uint256)" [16386, 3], true, (w 3),[row 16386 (cd "decimals()" []) true (w 256)])
  , (cd "decimalsOf(address)" [16387], true, (w 0 ++ w 0),[row 16387 (cd "decimals()" []) true []])
  , (cd "scaled(address,uint256)" [16387, 3], true, (w 3),[row 16387 (cd "decimals()" []) true []])
  , (cd "decimalsOf(address)" [16388], true, (w 0 ++ w 0),[row 16388 (cd "decimals()" []) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "scaled(address,uint256)" [16388, 3], true, (w 3),[row 16388 (cd "decimals()" []) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "decimalsOf(address)" [16389], true, (w 0 ++ w 0),[row 16389 (cd "decimals()" []) false (w 18)])
  , (cd "scaled(address,uint256)" [16389, 3], true, (w 3),[row 16389 (cd "decimals()" []) false (w 18)])
  , (cd "decimalsOf(address)" [16390], true, (w 1 ++ w 6),[row 16390 (cd "decimals()" []) true (w 6 ++ w 7)])
  , (cd "scaled(address,uint256)" [16390, 3], true, (w 3000000),[row 16390 (cd "decimals()" []) true (w 6 ++ w 7)])
  , (cd "decimalsOf(address)" [16391], true, (w 1 ++ w 0),[row 16391 (cd "decimals()" []) true (w 0)])
  , (cd "scaled(address,uint256)" [16391, 3], true, (w 3),[row 16391 (cd "decimals()" []) true (w 0)])
  , (cd "decimalsOf(address)" [8194], true, (w 0 ++ w 0),[row 8194 (cd "decimals()" []) true []])
  , (cd "scaled(address,uint256)" [8194, 3], true, (w 3),[row 8194 (cd "decimals()" []) true []])
  , (cd "digest(bytes32,bytes32)" [0, 0], true, (w 5012663179788774674242634715020422839762968816791583209322355659003944577232),[])
  , (cd "digest(bytes32,bytes32)" [1, 2], true, (w 108969428564323735274620787104747584902591494045760586067238048222146870263518),[])
  , (cd "digest(bytes32,bytes32)" [89479720942761481168941971879089104630289866623799044501175884070252272313117, 75297813855247550488443810285563372895806266994887235314725939209854158764450], true, (w 34599258556503105186323863973741361177195689228620830253918736029732620968277),[])
  , (cd "digest(bytes32,bytes32)" [115792089237316195423570985008687907853269984665640564039457584007913129639935, 115792089237316195423570985008687907853269984665640564039457584007913129639935], true, (w 92962757152805032794476519555203644842571939921070711703009782902725632290181),[]) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.DecimalsTypedHashPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.DecimalsTypedHashPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.DecimalsTypedHash

