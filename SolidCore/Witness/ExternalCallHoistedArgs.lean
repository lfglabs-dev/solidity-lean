/-
A high-level external call whose arguments contain internal calls, inside a
larger expression (pinned by the Forge lane
`tests/forge-harness/external-call-hoisted-args`).

`require(h.check(_who(), x) == TAG, Rejected(address(h)))` failed to lower. The
ANF hoister moved `_who()` into a temp but then decided whether to bind the
external call itself to a temp by typing the call with its ORIGINAL
arguments, which it cannot do while an argument is an internal call; the call
stayed inline, and the custom-error `require` lowering has no form for an
external call in its condition. The hoister now retries the typing on the
rebuilt call, with the prelude's temps in scope, and binds the external call to
a temp at that point, right after its arguments, as solc evaluates it. The
witness replays the Forge test's transaction sequence under fail-closed
scripted responders (one per step) and compares success and the exact
returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ExternalCallHoistedArgsPinned

def importedSourceName : String := "tests/forge-harness/external-call-hoisted-args/src/ExternalCallHoistedArgs.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IHook"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "check",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "who", ty := Ty.address false, location := none }, { name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 32, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "peek",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "HoistedArgsTarget"
  abstract := false
  bases := []
  items := [(ContractItem.stateVar
  { name := "TAG",
    ty := Ty.bytesN 32,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.ident "keccak256") [Arg.positional (Expr.literal (Literal.string "tag"))]) }), (ContractItem.errorDecl
  { name := "Rejected",
    params := [{ name := some "hook", ty := Ty.address false, location := none }] }), (ContractItem.errorDecl
  { name := "TooSmall",
    params := [{ name := some "got", ty := Ty.uint 256, location := none }, { name := some "min", ty := Ty.uint 256, location := none }] }), (ContractItem.stateVar
  { name := "trace",
    ty := Ty.uint 256,
    visibility := some Visibility.public_,
    mutability := VarMutability.mutable,
    override? := none,
    init := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_who",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.address false, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "1")))), Stmt.returnValues (some (Expr.member (Expr.ident "msg") "sender"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_amt",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "v", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "2")))), Stmt.returnValues (some (Expr.ident "v"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_min",
    visibility := some Visibility.internal_,
    mutability := StateMutability.nonpayable,
    params := [],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "10"))) (Expr.literal (Literal.number "3")))), Stmt.returnValues (some (Expr.literal (Literal.number "10")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "_sum",
    visibility := some Visibility.internal_,
    mutability := StateMutability.pure,
    params := [{ name := some "a", ty := Ty.uint 256, location := none }, { name := some "b", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.ident "a") (Expr.ident "b")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "requireCustom",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "h", ty := Ty.user ({ segments := ["IHook"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.binary BinaryOp.eq (Expr.call (Expr.member (Expr.ident "h") "check") [Arg.positional (Expr.call (Expr.ident "_who") []), Arg.positional (Expr.ident "x")]) (Expr.ident "TAG")), Arg.positional (Expr.call (Expr.ident "Rejected") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "h")])])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "requireCustomNamed",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "h", ty := Ty.user ({ segments := ["IHook"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.binary BinaryOp.eq (Expr.call (Expr.member (Expr.ident "h") "check") [Arg.named "amount" (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "x")]), Arg.named "who" (Expr.call (Expr.ident "_who") [])]) (Expr.ident "TAG")), Arg.positional (Expr.call (Expr.ident "Rejected") [Arg.named "hook" (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.ident "h")])])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "requireTwoCalls",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "h", ty := Ty.user ({ segments := ["IHook"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.expr (Expr.call (Expr.ident "require") [Arg.positional (Expr.binary BinaryOp.ge (Expr.call (Expr.member (Expr.ident "h") "peek") [Arg.positional (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "x")])]) (Expr.call (Expr.ident "_min") [])), Arg.positional (Expr.call (Expr.ident "TooSmall") [Arg.positional (Expr.ident "x"), Arg.positional (Expr.literal (Literal.number "10"))])]), Stmt.returnValues (some (Expr.ident "trace"))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "argOrder",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "h", ty := Ty.user ({ segments := ["IHook"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.varDecl [{ name := some "r", ty := Ty.uint 256, location := none }] (some (Expr.call (Expr.ident "_sum") [Arg.positional (Expr.call (Expr.member (Expr.ident "h") "peek") [Arg.positional (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "x")])]), Arg.positional (Expr.call (Expr.ident "_min") [])])), Stmt.returnValues (some (Expr.binary BinaryOp.add (Expr.binary BinaryOp.mul (Expr.ident "trace") (Expr.literal (Literal.number "1000"))) (Expr.ident "r")))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "ifCondition",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "h", ty := Ty.user ({ segments := ["IHook"] }), location := none }, { name := some "x", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.expr (Expr.assign (Expr.ident "trace") AssignOp.assign (Expr.literal (Literal.number "0"))), Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.call (Expr.member (Expr.ident "h") "peek") [Arg.positional (Expr.call (Expr.ident "_amt") [Arg.positional (Expr.ident "x")])]) (Expr.literal (Literal.number "5"))) (Stmt.block [Stmt.returnValues (some (Expr.ident "trace"))]) none, Stmt.returnValues (some (Expr.literal (Literal.number "0")))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ExternalCallHoistedArgsPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ExternalCallHoistedArgs
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def row (target : Nat) (calldata : List Nat) (output : List Nat) :
    Source.LowLevelCallResult :=
  { kind := Source.LowLevelCallKind.call, target := target, calldata := calldata
    value := 0, success := true, output := output }

def hookAddr : Nat := 12639745

/-- `keccak256("tag")`, the hook's accepting answer. -/
def tag : List Nat := Source.Keccak.keccak256String "tag"

/-- `(calldata, expected success, expected returndata, scripted external calls)` -/
abbrev Step := List Nat × Bool × List Nat × List Source.LowLevelCallResult

def calleeCodes : List (Nat × List Nat) := [(hookAddr, [1])]

/-- One transaction from sender 0, value 0, under a fail-closed responder
    answering exactly `rows`. -/
def callStep (c : CheckedContract) (state : Source.State) (calldata : List Nat)
    (rows : List Source.LowLevelCallResult) :
    Except TypeError Source.ABI.AbiCallResult :=
  CheckedContract.callCalldataAtFromWithContextResponder 20000 c
    { c.core.context with accountCodes := calleeCodes } state c.core.context.self 0 0
    calldata (Source.responderOfResults rows [])

/-- Deploy, then run the steps in order; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "HoistedArgsTarget"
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

private def check (amount : Nat) : List Nat := cd "check(address,uint256)" [0, amount]
private def peek (v : Nat) : List Nat := cd "peek(uint256)" [v]
private def rejected : List Nat := sel "Rejected(address)" ++ w hookAddr

/-- The Forge test's sequence. The sender is 0, so `_who()` is 0. -/
def steps : List Step :=
  [ (cd "requireCustom(address,uint256)" [hookAddr, 5], true, w 1, [row hookAddr (check 5) tag])
  , (cd "requireCustom(address,uint256)" [hookAddr, 13], false, rejected, [row hookAddr (check 13) (w 0)])
  , (cd "requireCustomNamed(address,uint256)" [hookAddr, 5], true, w 12, [row hookAddr (check 5) tag])
  , (cd "requireCustomNamed(address,uint256)" [hookAddr, 13], false, rejected, [row hookAddr (check 13) (w 0)])
  , (cd "requireTwoCalls(address,uint256)" [hookAddr, 6], true, w 32, [row hookAddr (peek 6) (w 12)])
  , (cd "requireTwoCalls(address,uint256)" [hookAddr, 4], false,
      sel "TooSmall(uint256,uint256)" ++ w 4 ++ w 10, [row hookAddr (peek 4) (w 8)])
  , (cd "argOrder(address,uint256)" [hookAddr, 7], true, w 23024, [row hookAddr (peek 7) (w 14)])
  , (cd "ifCondition(address,uint256)" [hookAddr, 3], true, w 2, [row hookAddr (peek 3) (w 6)])
  , (cd "ifCondition(address,uint256)" [hookAddr, 2], true, w 0, [row hookAddr (peek 2) (w 4)]) ]

def hoistMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source steps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ExternalCallHoistedArgsPinned.importedSourceUnit
def hoistMatch : Except TypeError Bool := hoistMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ExternalCallHoistedArgsPinned.importedContractAccepted
#guard isOkTrue hoistMatch

end SolidCore.Solidity.Witness.ExternalCallHoistedArgs
