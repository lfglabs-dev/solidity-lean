/-
`abi.encodeCall` / `.selector` on contract-typed members whose names coincide
with `address` builtins (pinned by the Forge lane
`tests/forge-harness/encodecall-builtin-member-names`).

`Expr.functionPointerSelectorCore?` refused any member spelled `transfer`,
`send`, `call`, `staticcall` or `delegatecall`, so
`abi.encodeCall(token.transfer, (to, value))` failed to lower although the
typechecker had already resolved `transfer` as the interface's external
function. The witness replays the Forge calldata and compares the exact
returndata bytes.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace EncodeCallBuiltinMemberNamesPinned

def importedSourceName : String := "tests/forge-harness/encodecall-builtin-member-names/src/EncodeCallBuiltinMemberNames.sol"

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.interface
  name := "IToken"
  abstract := false
  bases := []
  items := [(ContractItem.function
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
    name := some "transferFrom",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bool, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "send",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "call",
    visibility := some Visibility.external_,
    mutability := StateMutability.nonpayable,
    params := [{ name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.uint 256, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := none })] }

def importedContractDecl1 : ContractDecl :=
{ kind := ContractKind.contract
  name := "EncodeCallBuiltinMemberNamesTarget"
  abstract := false
  bases := []
  items := [(ContractItem.function
  { kind := FunctionKind.function,
    name := some "encodeTransfer",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IToken"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.ident "token") "transfer"), Arg.positional (Expr.tuple [TupleItem.value (Expr.ident "to"), TupleItem.value (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "encodeTransferByType",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.typeName (Ty.user ({ segments := ["IToken"] }))) "transfer"), Arg.positional (Expr.tuple [TupleItem.value (Expr.ident "to"), TupleItem.value (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "encodeTransferFrom",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IToken"] }), location := none }, { name := some "from", ty := Ty.address false, location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.ident "token") "transferFrom"), Arg.positional (Expr.tuple [TupleItem.value (Expr.ident "from"), TupleItem.value (Expr.ident "to"), TupleItem.value (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "encodeSend",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IToken"] }), location := none }, { name := some "to", ty := Ty.address false, location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.ident "token") "send"), Arg.positional (Expr.tuple [TupleItem.value (Expr.ident "to"), TupleItem.value (Expr.ident "value")])]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "encodeCallMember",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IToken"] }), location := none }, { name := some "value", ty := Ty.uint 256, location := none }],
    returns := [{ name := none, ty := Ty.bytes, location := some DataLocation.memory }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.call (Expr.member (Expr.ident "abi") "encodeCall") [Arg.positional (Expr.member (Expr.ident "token") "call"), Arg.positional (Expr.ident "value")]))]) }), (ContractItem.function
  { kind := FunctionKind.function,
    name := some "transferSelector",
    visibility := some Visibility.external_,
    mutability := StateMutability.pure,
    params := [{ name := some "token", ty := Ty.user ({ segments := ["IToken"] }), location := none }],
    returns := [{ name := none, ty := Ty.bytesN 4, location := none }],
    virtual := false,
    override? := none,
    modifiers := [],
    body := some (Stmt.block [Stmt.returnValues (some (Expr.member (Expr.member (Expr.ident "token") "transfer") "selector"))]) })] }

def importedContract : ContractDecl :=
  importedContractDecl1

def importedContracts : List ContractDecl :=
  [importedContractDecl0, importedContractDecl1]

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "0.8.35", SourceItem.contract importedContractDecl0, SourceItem.contract importedContractDecl1] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end EncodeCallBuiltinMemberNamesPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.EncodeCallBuiltinMemberNames
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

private def selBytes (sig : String) : List Nat :=
  Source.ABI.encodeSelector (Source.ABI.selectorFromSignature sig)
private def w (n : Nat) : List Nat := Source.ABI.encodeWord n
private def cd (sig : String) (args : List Nat) : List Nat :=
  selBytes sig ++ (args.map w).flatten
/-- ABI encoding of a single dynamic `bytes` return value. -/
private def bytesReturn (payload : List Nat) : List Nat :=
  let padded := payload ++ List.replicate ((32 - payload.length % 32) % 32) 0
  w 32 ++ w payload.length ++ padded

private def token : Nat := 0x7070
private def recipient : Nat := 0xB0B
private def sender : Nat := 0xA11CE

/-- `(calldata, expected returndata)`; every step must succeed. -/
abbrev Step := List Nat × List Nat

def steps : List Step :=
  [ (cd "encodeTransfer(address,address,uint256)" [token, recipient, 5],
      bytesReturn (cd "transfer(address,uint256)" [recipient, 5]))
  , (cd "encodeTransferByType(address,uint256)" [recipient, 6],
      bytesReturn (cd "transfer(address,uint256)" [recipient, 6]))
  , (cd "encodeTransferFrom(address,address,address,uint256)" [token, sender, recipient, 7],
      bytesReturn (cd "transferFrom(address,address,uint256)" [sender, recipient, 7]))
  , (cd "encodeSend(address,address,uint256)" [token, recipient, 8],
      bytesReturn (cd "send(address,uint256)" [recipient, 8]))
  , (cd "encodeCallMember(address,uint256)" [token, 9],
      bytesReturn (cd "call(uint256)" [9]))
  , (cd "transferSelector(address)" [token],
      selBytes "transfer(address,uint256)" ++ List.replicate 28 0) ]

def builtinNamedMembersMatchOn (source : SourceUnit) : Except TypeError Bool := do
  let p ← CheckedProgram.fromSource source
  let c ← CheckedProgram.contract p "EncodeCallBuiltinMemberNamesTarget"
  steps.foldlM
    (fun ok (step : Step) => do
      let r ← CheckedContract.callCalldata 4096 c Source.State.empty step.1
      pure (ok && r.success && r.output == step.2))
    true

def builtinNamedMembersMatch : Except TypeError Bool :=
  builtinNamedMembersMatchOn
    SolidCore.Solidity.SolcAstImport.EncodeCallBuiltinMemberNamesPinned.importedSourceUnit

private def isOkTrue : Except TypeError Bool -> Bool
  | .ok true => true
  | _ => false

#guard SolidCore.Solidity.SolcAstImport.EncodeCallBuiltinMemberNamesPinned.importedContractAccepted
#guard isOkTrue builtinNamedMembersMatch

end SolidCore.Solidity.Witness.EncodeCallBuiltinMemberNames
