/-
`.selector` inside constant initializers (pinned by the Forge lane
`tests/forge-harness/constant-selector-packing`).

solc treats `I.f.selector`, `this.f.selector` and `E.selector` (event or
error) as compile-time constants, so they may initialize a `constant`, also
under conversions, shifts and bitwise operators (packing several selectors
into one `bytes8`/`bytes16`/`bytes32`). The typechecker's compile-time-constant
predicate rejected every member access other than one taken directly on a type
name ("constant variable initializer is not compile-time constant"). It now
accepts `.selector` of a function member whose receiver is `this` or itself
compile-time constant, and of a bare event or error name; a function-typed
variable (`fp.selector`) or a runtime receiver stays rejected, as in solc. The
witness deploys the contract and replays the Forge test's two transaction
sequences, comparing success and the exact returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace ConstantSelectorPackingPinned

def importedSourceName : String := "tests/forge-harness/constant-selector-packing/src/ConstantSelectorPacking.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IVault"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "deposit",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "withdraw",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "amount", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "sweep",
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
  name := "SelectorTableTarget"
  abstract := false
  bases := []
  items := [(ContractItem.eventDecl
  { name := "Moved",
    params := [{ name := some "from", ty := Ty.address false, indexed := true }, { name := some "amount", ty := Ty.uint 256, indexed := false }],
    anonymous := false }), (ContractItem.errorDecl
  { name := "Denied",
    params := [{ name := some "who", ty := Ty.address false, location := none }] }), (ContractItem.stateVar
  { name := "DEPOSIT",
    ty := Ty.bytesN 4,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "deposit") "selector") }), (ContractItem.stateVar
  { name := "PAIR",
    ty := Ty.bytesN 8,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.call (Expr.typeName (Ty.bytesN 8)) [Arg.positional (Expr.binary BinaryOp.bitOr (Expr.binary BinaryOp.shl (Expr.call (Expr.typeName (Ty.uint 64)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "deposit") "selector")])]) (Expr.literal (Literal.number "32"))) (Expr.call (Expr.typeName (Ty.uint 64)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "withdraw") "selector")])]))]) }), (ContractItem.stateVar
  { name := "TABLE",
    ty := Ty.bytesN 16,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.binary BinaryOp.bitOr (Expr.binary BinaryOp.bitOr (Expr.binary BinaryOp.bitOr (Expr.call (Expr.typeName (Ty.bytesN 16)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "deposit") "selector")]) (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.bytesN 16)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "withdraw") "selector")]) (Expr.literal (Literal.number "32")))) (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.bytesN 16)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "sweep") "selector")]) (Expr.literal (Literal.number "64")))) (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.bytesN 16)) [Arg.positional (Expr.member (Expr.member (Expr.ident "this") "lookup") "selector")]) (Expr.literal (Literal.number "96")))) }), (ContractItem.stateVar
  { name := "MIXED",
    ty := Ty.bytesN 32,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.binary BinaryOp.bitOr (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "sweep") "selector")]) (Expr.call (Expr.typeName (Ty.bytesN 32)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.member (Expr.ident "Denied") "selector")])])])) }), (ContractItem.stateVar
  { name := "TOPIC",
    ty := Ty.bytesN 32,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.member (Expr.ident "Moved") "selector") }), (ContractItem.stateVar
  { name := "SHIFTED",
    ty := Ty.uint 256,
    visibility := some Visibility.internal_,
    mutability := VarMutability.constant,
    override? := none,
    init := some (Expr.binary BinaryOp.shl (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.member (Expr.member (Expr.typeName (Ty.user ({ segments := ["IVault"] }))) "withdraw") "selector")])]) (Expr.literal (Literal.number "8"))) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "lookup",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "i", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.gt (Expr.ident "i") (Expr.literal (Literal.number "3"))) (Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.literal (Literal.number "0"))]))) none, Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.uint 128)) [Arg.positional (Expr.ident "TABLE")]) (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "96")) (Expr.binary BinaryOp.mul (Expr.literal (Literal.number "32")) (Expr.ident "i"))))])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "pair",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 8, location := none }, { name := none, ty := Ty.bytesN 4, location := none }, { name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "PAIR"), TupleItem.value (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.ident "PAIR")]), TupleItem.value (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 64)) [Arg.positional (Expr.ident "PAIR")])])])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "isKnown",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "s", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.forLoop (some (Stmt.varDecl [{ name := some "i", ty := Ty.uint 256, location := none }] (some (Expr.literal (Literal.number "0"))))) (some (Expr.binary BinaryOp.lt (Expr.ident "i") (Expr.literal (Literal.number "4")))) (some (Expr.unary UnaryOp.postIncrement (Expr.ident "i"))) (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.call (Expr.typeName (Ty.bytesN 4)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.binary BinaryOp.shr (Expr.call (Expr.typeName (Ty.uint 128)) [Arg.positional (Expr.ident "TABLE")]) (Expr.binary BinaryOp.sub (Expr.literal (Literal.number "96")) (Expr.binary BinaryOp.mul (Expr.literal (Literal.number "32")) (Expr.ident "i"))))])]) (Expr.ident "s")) (Stmt.returnValues (some (Expr.literal (Literal.bool true)))) none]), Stmt.returnValues (some (Expr.literal (Literal.bool false)))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "constants",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }, { name := none, ty := Ty.bytesN 16, location := none }, { name := none, ty := Ty.bytesN 32, location := none }, { name := none, ty := Ty.bytesN 32, location := none }, { name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.tuple [TupleItem.value (Expr.ident "DEPOSIT"), TupleItem.value (Expr.ident "TABLE"), TupleItem.value (Expr.ident "MIXED"), TupleItem.value (Expr.ident "TOPIC"), TupleItem.value (Expr.ident "SHIFTED")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "denyIfDeposit",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "s", ty := Ty.bytesN 4, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.ifElse (Expr.binary BinaryOp.eq (Expr.ident "s") (Expr.ident "DEPOSIT")) (Stmt.revertCall (Expr.call (Expr.ident "Denied") [Arg.positional (Expr.call (Expr.typeName (Ty.address false)) [Arg.positional (Expr.literal (Literal.number "0xD0"))])])) none, Stmt.returnValues (some (Expr.call (Expr.typeName (Ty.uint 256)) [Arg.positional (Expr.call (Expr.typeName (Ty.uint 32)) [Arg.positional (Expr.ident "s")])]))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end ConstantSelectorPackingPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.ConstantSelectorPacking
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def sel (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  sel sig ++ (args.map w).flatten
private def panic (code : Nat) : List Nat := sel "Panic(uint256)" ++ w code

/-- `(calldata, expected success, expected returndata)` -/
abbrev Step := List Nat × Bool × List Nat

/-- Deploy, then run the steps in order; `true` iff every step's success flag
    and returndata bytes match. -/
def replay (source : SourceUnit) (steps : List Step) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "SelectorTableTarget"
  let deployed ← CheckedContract.construct 20000 c Source.State.empty []
  let start ←
    match deployed with
    | Source.CallResult.returned st _ => pure st
    | _ => throw (TypeError.unsupported "constructor reverted")
  let (_, ok) ← steps.foldlM
    (fun (acc : Source.State × Bool) (step : Step) => do
      let (calldata, success, output) := step
      let r ← CheckedContract.callCalldata 20000 c acc.1 calldata
      let next := if r.success then r.state else acc.1
      pure (next, acc.2 && r.success == success && r.output == output))
    (start, true)
  pure ok

def tableSteps : List Step :=
  [ (cd "lookup(uint256)" [0], true, w 82641394424300342035733052706735002277943222088490025348945809093694544936960)
  , (cd "lookup(uint256)" [1], true, w 20853193852723734048814770637610870652489083209607696777694672748161462697984)
  , (cd "lookup(uint256)" [2], true, w 24415425220627414995957219647901393398310249288915916002611995727713548632064)
  , (cd "lookup(uint256)" [3], true, w 4762190906193328760696008728789272137944053552208178156883306578336964149248)
  , (cd "lookup(uint256)" [4], true, w 0)
  , (cd "lookup(uint256)" [9], true, w 0)
  , (cd "pair()" [], true, w 82641394429155604582701637132672100411696012985757216835753278553339686027264 ++ w 82641394424300342035733052706735002277943222088490025348945809093694544936960 ++ w 20853193852723734048814770637610870652489083209607696777694672748161462697984)
  , (cd "constants()" [], true, w 82641394424300342035733052706735002277943222088490025348945809093694544936960 ++ w 82641394429155604584025199986050288698569241538521278247415738252326481166336 ++ w 24415425220627414995957219647901393398310249288915916002611995727717437824551 ++ w 43217427298394446889227060933730333919698758543937287471254889841672600004327 ++ w 198012914944) ]

def useSteps : List Step :=
  [ (cd "isKnown(bytes4)" [24415425220627414995957219647901393398310249288915916002611995727713548632064], true, w 1)
  , (cd "isKnown(bytes4)" [4762190906193328760696008728789272137944053552208178156883306578336964149248], true, w 1)
  , (cd "isKnown(bytes4)" [8234104107246695022420661102507966550300666591269321702959126607540084801536], true, w 0)
  , (cd "denyIfDeposit(bytes4)" [20853193852723734048814770637610870652489083209607696777694672748161462697984], true, w 773487949)
  , (cd "denyIfDeposit(bytes4)" [82641394424300342035733052706735002277943222088490025348945809093694544936960], false, (sel "Denied(address)" ++ w 0xD0)) ]

def tableMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source tableSteps
def useMatchOn (source : SourceUnit) : Except TypeError Bool :=
  replay source useSteps

def pinnedSource : SourceUnit :=
  SolidCore.Solidity.SolcAstImport.ConstantSelectorPackingPinned.importedSourceUnit
def tableMatch : Except TypeError Bool := tableMatchOn pinnedSource
def useMatch : Except TypeError Bool := useMatchOn pinnedSource

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.ConstantSelectorPackingPinned.importedContractAccepted
#guard isOkTrue tableMatch
#guard isOkTrue useMatch

end SolidCore.Solidity.Witness.ConstantSelectorPacking
