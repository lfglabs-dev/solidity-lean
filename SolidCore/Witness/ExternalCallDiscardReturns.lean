/-
High-level external calls used as statements with their return values
discarded (pinned by the Forge lane
`tests/forge-harness/external-call-discard-returns`).

`v.redeem({shares: s, receiver: r, owner: address(this)});` failed to lower,
as did any `v.f(x);` whose callee declares return values: the discard lowering
(`Expr.externalCallDiscardCoreWithKindEnv?`) asked for zero return values and
then rejected the callee's declared ones. solc still decodes the declared
returns of a discarded call (too-short return data reverts) and, since the
callee declares return values, performs no code-size check before the call; so
the call is now lowered against the declared return types, bound to unused
temps. The witness replays the Forge test's sequence under fail-closed
scripted responders and compares success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ExternalCallDiscardReturnsPinned

def importedSourceName : String := "tests/forge-harness/external-call-discard-returns/src/ExternalCallDiscardReturns.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IPoolBase"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "redeem",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "shares", ty := Ty.uint 256, location := none }, { name := some "receiver", ty := Ty.address false, location := none }, { name := some "owner", ty := Ty.address false, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quote",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IPool"
  abstract := false
  bases := [{ base := { segments := ["IPoolBase"] }, args := [] }]
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "touch",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl2 : ContractDecl :=
{ kind := ContractKind.contract
  name := "DiscardTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "pool",
    ty := Ty.user ({ segments := ["IPool"] }),
    visibility := some Visibility.internal_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.stateVar
  { name := "steps",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "setPool",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "p", ty := Ty.user ({ segments := ["IPool"] }), location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "pool") AssignOp.assign (Expr.ident "p"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "redeemNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.user ({ segments := ["IPool"] }), location := none }, { name := some "r", ty := Ty.address false, location := none }, { name := some "s", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "v") "redeem") [Arg.named "shares" (Expr.ident "s"), Arg.named "receiver" (Expr.ident "r"), Arg.named "owner" (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "this")])]), Stmt.expr (Expr.assign (Expr.ident "steps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "steps"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "redeemState",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "s", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "pool") "redeem") [Arg.positional (Expr.ident "s"), Arg.positional (Expr.member (Expr.ident "msg") "sender"), Arg.positional (Expr.member (Expr.ident "msg") "sender")]), Stmt.expr (Expr.assign (Expr.ident "steps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "steps"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "redeemLocal",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "s", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.varDecl [{ name := some "local", ty := Ty.user ({ segments := ["IPool"] }), location := none }] (some (Expr.ident "pool")), Stmt.expr (Expr.call (Expr.member (Expr.ident "local") "redeem") [Arg.positional (Expr.ident "s"), Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "this")]), Arg.positional (Expr.member (Expr.ident "msg") "sender")]), Stmt.expr (Expr.assign (Expr.ident "steps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "steps"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "redeemAt",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "a", ty := Ty.address false, location := none }, { name := some "s", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.call (Expr.typeName (Ty.user ({ segments := ["IPool"] }))) [Arg.positional (Expr.ident "a")]) "redeem") [Arg.positional (Expr.ident "s"), Arg.positional (Expr.ident "a"), Arg.positional (Expr.ident "a")]), Stmt.expr (Expr.assign (Expr.ident "steps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "steps"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "quoteTwo",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.call (Expr.member (Expr.ident "pool") "quote") [Arg.positional (Expr.ident "v")]), Stmt.expr (Expr.call (Expr.member (Expr.ident "pool") "touch") [Arg.positional (Expr.ident "v")]), Stmt.expr (Expr.assign (Expr.ident "steps") AssignOp.addAssign (Expr.literal (Literal.number "1"))), Stmt.returnValues (some (Expr.ident "steps"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl2

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1, importedContractDecl2]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1, SourceItem.contract importedContractDecl2] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ExternalCallDiscardReturnsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ExternalCallDiscardReturns
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (target : Nat) (calldata : List Nat) (success : Bool)
    (output : List Nat) : Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.call, target := target, calldata := calldata
    value := 0, success := success, output := output }
private def errorNo : List Nat :=
  sel "Error(string)" ++ w 32 ++ w 2 ++ [0x6e, 0x6f] ++ List.replicate 30 0

def poolAddr : Nat := 12639745
def shortAddr : Nat := 12639746
/-- An account without code. -/
def emptyAddr : Nat := 0x5151

/-- `(calldata, expected success, expected returndata, scripted external calls
    given the contract's own address)` -/
abbrev Step := List Nat × Bool × List Nat × (Nat -> List Source.LowLevelCallResult)

def calleeCodes : List (Nat × List Nat) := [(poolAddr, [1]), (shortAddr, [1])]

def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "DiscardTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let self := c.core.context.self
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output, rows) := step
      let r ← callStep c acc.1 calldata (rows self)
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

private def redeem (shares receiver owner : Nat) : List Nat :=
  cd "redeem(uint256,address,address)" [shares, receiver, owner]

/-- The Forge test's sequence (sender 0). A call to an account without code
    succeeds with empty return data on the EVM; the responder answers it so. -/
def steps : List Step :=
  [ (cd "setPool(address)" [poolAddr], true, [], fun _ => [])
  , (cd "redeemNamed(address,address,uint256)" [poolAddr, 0x77, 5], true, w 1,
      fun self => [row poolAddr (redeem 5 0x77 self) true (w 10)])
  , (cd "redeemNamed(address,address,uint256)" [poolAddr, 0x77, 13], false, errorNo,
      fun self => [row poolAddr (redeem 13 0x77 self) false errorNo])
  , (cd "redeemState(uint256)" [6], true, w 2, fun _ => [row poolAddr (redeem 6 0 0) true (w 12)])
  , (cd "redeemLocal(uint256)" [7], true, w 3, fun self => [row poolAddr (redeem 7 self 0) true (w 14)])
  , (cd "redeemAt(address,uint256)" [shortAddr, 8], false, [],
      fun _ => [row shortAddr (redeem 8 shortAddr shortAddr) true (List.replicate 31 0)])
  , (cd "redeemAt(address,uint256)" [emptyAddr, 8], false, [],
      fun _ => [row emptyAddr (redeem 8 emptyAddr emptyAddr) true []])
  , (cd "quoteTwo(uint256)" [9], true, w 4,
      fun _ => [ row poolAddr (cd "quote(uint256)" [9]) true
                   (w 9 ++ w 64 ++ w 2 ++ [0xab, 0xcd] ++ List.replicate 30 0)
               , row poolAddr (cd "touch(uint256)" [9]) true [] ]) ]

def discardMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ExternalCallDiscardReturnsPinned.importedSourceUnit
def discardMatch : Except TypeError Bool := discardMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ExternalCallDiscardReturnsPinned.importedContractAccepted
#guard isOkTrue discardMatch

end SolidCore.Solidity.Witness.ExternalCallDiscardReturns
