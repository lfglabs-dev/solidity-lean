/-
OpenZeppelin v5.7 SafeERC20 calls (`AsmIdiom.optionalReturnCall`,
`docs/assembly-idioms.md`), pinned by the Forge lane
`tests/forge-harness/openzeppelin-safe-erc20-calls`.

`_safeTransfer`, `_safeTransferFrom` and `_safeApprove` build the calldata in
scratch memory, call the token with all gas and a 32-byte output area, accept
when the call succeeded and the first word now in memory is 1, and otherwise
bubble a failed call's returndata (when asked) or accept an empty return from
an account with code. The expansion issues the same request through Solidity's
low-level `call`, reads the first returned word over the scratch word the
calldata left in memory (the selector and the first argument's word: with
31 returned zero bytes the last byte is the first argument's byte 15),
bubbles with the leaf `revertBytes`, and checks `code.length`. The lane covers
tokens returning true, nothing, false, a revert with data, 31 zero bytes (for
two recipients: one where that makes the word 1), two words, the word 2, an
empty revert and one byte, plus an account without code, through verbatim
OpenZeppelin Contracts v5.7.0 `safeTransfer`, `trySafeTransfer`,
`safeTransferFrom`, `trySafeTransferFrom` and `forceApprove` (including its
approve-zero retry). The witness replays the Forge test's steps under
fail-closed scripted responders answering exactly each step's token calls and
compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace SafeErc20CallsPinned

def importedSourceName : String := "tests/forge-harness/openzeppelin-safe-erc20-calls/src/SafeErc20Calls.sol"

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
    name := some "safeTransfer",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_safeTransfer") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool true))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "SafeERC20FailedOperation") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "token")])])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "safeTransferFrom",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_safeTransferFrom") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool true))])) (Stmt.block [Stmt.revertCall (Expr.call (Expr.ident "SafeERC20FailedOperation") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "token")])])]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "trySafeTransfer",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_safeTransfer") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool false))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "trySafeTransferFrom",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.ident "_safeTransferFrom") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool false))]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "forceApprove",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_safeApprove") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool false))])) (Stmt.block [Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_safeApprove") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.literal (Literal.number "0")), Arg.positional (Expr.literal (Literal.bool true))])) (Stmt.revertCall (Expr.call (Expr.ident "SafeERC20FailedOperation") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "token")])])) none, Stmt.ifElse (Expr.unary UnaryOp.logicalNot (Expr.call (Expr.ident "_safeApprove") [Arg.positional (Expr.ident "token"), Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value"), Arg.positional (Expr.literal (Literal.bool true))])) (Stmt.revertCall (Expr.call (Expr.ident "SafeERC20FailedOperation") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "token")])])) none]) none]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_safeTransfer",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }, { name := some "bubble", ty := Ty.bool, location := none }],
    returns := [{ name := some "success", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "selector", ty := Ty.bytesN 4, location := none }] (some (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IERC20"] }))) "transfer") "selector")), Stmt.asmIdiom (AsmIdiom.optionalReturnCall "token" "selector" ["to", "value"] "success" "bubble")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_safeTransferFrom",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }, { name := some "bubble", ty := Ty.bool, location := none }],
    returns := [{ name := some "success", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "selector", ty := Ty.bytesN 4, location := none }] (some (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IERC20"] }))) "transferFrom") "selector")), Stmt.asmIdiom (AsmIdiom.optionalReturnCall "token" "selector" ["from", "to", "value"] "success" "bubble")]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_safeApprove",
    visibility := some Visibility.private_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }, { name := some "bubble", ty := Ty.bool, location := none }],
    returns := [{ name := some "success", ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "selector", ty := Ty.bytesN 4, location := none }] (some (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IERC20"] }))) "approve") "selector")), Stmt.asmIdiom (AsmIdiom.optionalReturnCall "token" "selector" ["spender", "value"] "success" "bubble")]) })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "PaymentRouter"
  abstract := false
  bases := []
  items := [(ContractItem.usingDecl
  { library := { segments := ["SafeERC20"] },
    functions := [],
    target := some (Ty.user ({ segments := ["IERC20"] })),
    global := false }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pay",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "token") "safeTransfer") [Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryPay",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "token") "trySafeTransfer") [Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pull",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "token") "safeTransferFrom") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")])]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "tryPull",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "token") "trySafeTransferFrom") [Arg.positional (Expr.ident "from"), Arg.positional (Expr.ident "to"), Arg.positional (Expr.ident "value")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "approveExact",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IERC20"] }), location := none }, { name := some "spender", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "token") "forceApprove") [Arg.positional (Expr.ident "spender"), Arg.positional (Expr.ident "value")])]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.20", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end SafeErc20CallsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.SafeErc20Calls
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten

private def row (target : Nat) (calldata : List Nat) (success : Bool) (output : List Nat) :
    Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.call, target := target, calldata := calldata, value := 0
    success := success, output := output }

/-- Accounts with code seen by the contract (a high-level call checks the
    target's code size first, as solc does). -/
def calleeCodes : List (Nat × List Nat) := (List.range 10).map (fun m => (4096 + m, [1]))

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
  let c ← CheckedProgram.contract p "PaymentRouter"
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
  [ (cd "pay(address,address,uint256)" [4096, 48879, 5], true, [],[row 4096 (cd "transfer(address,uint256)" [48879, 5]) true (w 1)])
  , (cd "tryPay(address,address,uint256)" [4096, 48879, 5], true, (w 1),[row 4096 (cd "transfer(address,uint256)" [48879, 5]) true (w 1)])
  , (cd "pay(address,address,uint256)" [4096, 4294967296, 5], true, [],[row 4096 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 1)])
  , (cd "tryPay(address,address,uint256)" [4096, 4294967296, 5], true, (w 1),[row 4096 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 1)])
  , (cd "pay(address,address,uint256)" [4097, 48879, 5], true, [],[row 4097 (cd "transfer(address,uint256)" [48879, 5]) true []])
  , (cd "tryPay(address,address,uint256)" [4097, 48879, 5], true, (w 1),[row 4097 (cd "transfer(address,uint256)" [48879, 5]) true []])
  , (cd "pay(address,address,uint256)" [4097, 4294967296, 5], true, [],[row 4097 (cd "transfer(address,uint256)" [4294967296, 5]) true []])
  , (cd "tryPay(address,address,uint256)" [4097, 4294967296, 5], true, (w 1),[row 4097 (cd "transfer(address,uint256)" [4294967296, 5]) true []])
  , (cd "pay(address,address,uint256)" [4098, 48879, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "transfer(address,uint256)" [48879, 5]) true (w 0)])
  , (cd "tryPay(address,address,uint256)" [4098, 48879, 5], true, (w 0),[row 4098 (cd "transfer(address,uint256)" [48879, 5]) true (w 0)])
  , (cd "pay(address,address,uint256)" [4098, 4294967296, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 0)])
  , (cd "tryPay(address,address,uint256)" [4098, 4294967296, 5], true, (w 0),[row 4098 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 0)])
  , (cd "pay(address,address,uint256)" [4099, 48879, 5], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "transfer(address,uint256)" [48879, 5]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "tryPay(address,address,uint256)" [4099, 48879, 5], true, (w 0),[row 4099 (cd "transfer(address,uint256)" [48879, 5]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "pay(address,address,uint256)" [4099, 4294967296, 5], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "transfer(address,uint256)" [4294967296, 5]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "tryPay(address,address,uint256)" [4099, 4294967296, 5], true, (w 0),[row 4099 (cd "transfer(address,uint256)" [4294967296, 5]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "pay(address,address,uint256)" [4100, 48879, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4100),[row 4100 (cd "transfer(address,uint256)" [48879, 5]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "tryPay(address,address,uint256)" [4100, 48879, 5], true, (w 0),[row 4100 (cd "transfer(address,uint256)" [48879, 5]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "pay(address,address,uint256)" [4100, 4294967296, 5], true, [],[row 4100 (cd "transfer(address,uint256)" [4294967296, 5]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "tryPay(address,address,uint256)" [4100, 4294967296, 5], true, (w 1),[row 4100 (cd "transfer(address,uint256)" [4294967296, 5]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "pay(address,address,uint256)" [4101, 48879, 5], true, [],[row 4101 (cd "transfer(address,uint256)" [48879, 5]) true (w 1 ++ w 99)])
  , (cd "tryPay(address,address,uint256)" [4101, 48879, 5], true, (w 1),[row 4101 (cd "transfer(address,uint256)" [48879, 5]) true (w 1 ++ w 99)])
  , (cd "pay(address,address,uint256)" [4101, 4294967296, 5], true, [],[row 4101 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 1 ++ w 99)])
  , (cd "tryPay(address,address,uint256)" [4101, 4294967296, 5], true, (w 1),[row 4101 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 1 ++ w 99)])
  , (cd "pay(address,address,uint256)" [4102, 48879, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4102),[row 4102 (cd "transfer(address,uint256)" [48879, 5]) true (w 2)])
  , (cd "tryPay(address,address,uint256)" [4102, 48879, 5], true, (w 0),[row 4102 (cd "transfer(address,uint256)" [48879, 5]) true (w 2)])
  , (cd "pay(address,address,uint256)" [4102, 4294967296, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4102),[row 4102 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 2)])
  , (cd "tryPay(address,address,uint256)" [4102, 4294967296, 5], true, (w 0),[row 4102 (cd "transfer(address,uint256)" [4294967296, 5]) true (w 2)])
  , (cd "pay(address,address,uint256)" [4103, 48879, 5], false, [],[row 4103 (cd "transfer(address,uint256)" [48879, 5]) false []])
  , (cd "tryPay(address,address,uint256)" [4103, 48879, 5], true, (w 0),[row 4103 (cd "transfer(address,uint256)" [48879, 5]) false []])
  , (cd "pay(address,address,uint256)" [4103, 4294967296, 5], false, [],[row 4103 (cd "transfer(address,uint256)" [4294967296, 5]) false []])
  , (cd "tryPay(address,address,uint256)" [4103, 4294967296, 5], true, (w 0),[row 4103 (cd "transfer(address,uint256)" [4294967296, 5]) false []])
  , (cd "pay(address,address,uint256)" [4104, 48879, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4104),[row 4104 (cd "transfer(address,uint256)" [48879, 5]) true [1]])
  , (cd "tryPay(address,address,uint256)" [4104, 48879, 5], true, (w 0),[row 4104 (cd "transfer(address,uint256)" [48879, 5]) true [1]])
  , (cd "pay(address,address,uint256)" [4104, 4294967296, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 4104),[row 4104 (cd "transfer(address,uint256)" [4294967296, 5]) true [1]])
  , (cd "tryPay(address,address,uint256)" [4104, 4294967296, 5], true, (w 0),[row 4104 (cd "transfer(address,uint256)" [4294967296, 5]) true [1]])
  , (cd "pay(address,address,uint256)" [8194, 48879, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 8194),[row 8194 (cd "transfer(address,uint256)" [48879, 5]) true []])
  , (cd "tryPay(address,address,uint256)" [8194, 48879, 5], true, (w 0),[row 8194 (cd "transfer(address,uint256)" [48879, 5]) true []])
  , (cd "pay(address,address,uint256)" [8194, 4294967296, 5], false, (sel "SafeERC20FailedOperation(address)" ++ w 8194),[row 8194 (cd "transfer(address,uint256)" [4294967296, 5]) true []])
  , (cd "tryPay(address,address,uint256)" [8194, 4294967296, 5], true, (w 0),[row 8194 (cd "transfer(address,uint256)" [4294967296, 5]) true []])
  , (cd "pull(address,address,address,uint256)" [4096, 3840, 48879, 9], true, [],[row 4096 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true (w 1)])
  , (cd "tryPull(address,address,address,uint256)" [4096, 3840, 48879, 9], true, (w 1),[row 4096 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true (w 1)])
  , (cd "pull(address,address,address,uint256)" [4096, 4294967296, 48879, 9], true, [],[row 4096 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true (w 1)])
  , (cd "tryPull(address,address,address,uint256)" [4096, 4294967296, 48879, 9], true, (w 1),[row 4096 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true (w 1)])
  , (cd "pull(address,address,address,uint256)" [4097, 3840, 48879, 9], true, [],[row 4097 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true []])
  , (cd "tryPull(address,address,address,uint256)" [4097, 3840, 48879, 9], true, (w 1),[row 4097 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true []])
  , (cd "pull(address,address,address,uint256)" [4097, 4294967296, 48879, 9], true, [],[row 4097 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true []])
  , (cd "tryPull(address,address,address,uint256)" [4097, 4294967296, 48879, 9], true, (w 1),[row 4097 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true []])
  , (cd "pull(address,address,address,uint256)" [4098, 3840, 48879, 9], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true (w 0)])
  , (cd "tryPull(address,address,address,uint256)" [4098, 3840, 48879, 9], true, (w 0),[row 4098 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true (w 0)])
  , (cd "pull(address,address,address,uint256)" [4098, 4294967296, 48879, 9], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true (w 0)])
  , (cd "tryPull(address,address,address,uint256)" [4098, 4294967296, 48879, 9], true, (w 0),[row 4098 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true (w 0)])
  , (cd "pull(address,address,address,uint256)" [4099, 3840, 48879, 9], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "tryPull(address,address,address,uint256)" [4099, 3840, 48879, 9], true, (w 0),[row 4099 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "pull(address,address,address,uint256)" [4099, 4294967296, 48879, 9], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "tryPull(address,address,address,uint256)" [4099, 4294967296, 48879, 9], true, (w 0),[row 4099 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "pull(address,address,address,uint256)" [4100, 3840, 48879, 9], false, (sel "SafeERC20FailedOperation(address)" ++ w 4100),[row 4100 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "tryPull(address,address,address,uint256)" [4100, 3840, 48879, 9], true, (w 0),[row 4100 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "pull(address,address,address,uint256)" [4100, 4294967296, 48879, 9], true, [],[row 4100 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "tryPull(address,address,address,uint256)" [4100, 4294967296, 48879, 9], true, (w 1),[row 4100 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) true [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]])
  , (cd "pull(address,address,address,uint256)" [4103, 3840, 48879, 9], false, [],[row 4103 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) false []])
  , (cd "tryPull(address,address,address,uint256)" [4103, 3840, 48879, 9], true, (w 0),[row 4103 (cd "transferFrom(address,address,uint256)" [3840, 48879, 9]) false []])
  , (cd "pull(address,address,address,uint256)" [4103, 4294967296, 48879, 9], false, [],[row 4103 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) false []])
  , (cd "tryPull(address,address,address,uint256)" [4103, 4294967296, 48879, 9], true, (w 0),[row 4103 (cd "transferFrom(address,address,uint256)" [4294967296, 48879, 9]) false []])
  , (cd "approveExact(address,address,uint256)" [4096, 51966, 0], true, [],[row 4096 (cd "approve(address,uint256)" [51966, 0]) true (w 1)])
  , (cd "approveExact(address,address,uint256)" [4096, 51966, 77], true, [],[row 4096 (cd "approve(address,uint256)" [51966, 77]) true (w 1)])
  , (cd "approveExact(address,address,uint256)" [4097, 51966, 0], true, [],[row 4097 (cd "approve(address,uint256)" [51966, 0]) true []])
  , (cd "approveExact(address,address,uint256)" [4097, 51966, 77], true, [],[row 4097 (cd "approve(address,uint256)" [51966, 77]) true []])
  , (cd "approveExact(address,address,uint256)" [4098, 51966, 0], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "approve(address,uint256)" [51966, 0]) true (w 0), row 4098 (cd "approve(address,uint256)" [51966, 0]) true (w 0)])
  , (cd "approveExact(address,address,uint256)" [4098, 51966, 77], false, (sel "SafeERC20FailedOperation(address)" ++ w 4098),[row 4098 (cd "approve(address,uint256)" [51966, 77]) true (w 0), row 4098 (cd "approve(address,uint256)" [51966, 0]) true (w 0)])
  , (cd "approveExact(address,address,uint256)" [4099, 51966, 0], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "approve(address,uint256)" [51966, 0]) false (sel "Nope(uint256)" ++ w 7), row 4099 (cd "approve(address,uint256)" [51966, 0]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "approveExact(address,address,uint256)" [4099, 51966, 77], false, (sel "Nope(uint256)" ++ w 7),[row 4099 (cd "approve(address,uint256)" [51966, 77]) false (sel "Nope(uint256)" ++ w 7), row 4099 (cd "approve(address,uint256)" [51966, 0]) false (sel "Nope(uint256)" ++ w 7)])
  , (cd "approveExact(address,address,uint256)" [4105, 51966, 0], true, [],[row 4105 (cd "approve(address,uint256)" [51966, 0]) true (w 1)])
  , (cd "approveExact(address,address,uint256)" [4105, 51966, 77], false, (sel "SafeERC20FailedOperation(address)" ++ w 4105),[row 4105 (cd "approve(address,uint256)" [51966, 77]) true (w 0), row 4105 (cd "approve(address,uint256)" [51966, 0]) true (w 1)]) ]

def sequenceMatchesOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.SafeErc20CallsPinned.importedSourceUnit
def sequenceMatches : Except TypeError Bool := sequenceMatchesOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.SafeErc20CallsPinned.importedContractAccepted
#guard isOkTrue sequenceMatches

end SolidCore.Solidity.Witness.SafeErc20Calls

