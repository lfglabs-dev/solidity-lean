/-
Lowering-failure location when every body is stubbed and lowering still fails
(`SolidCore.Solidity.LoweringDiagnostic.locateFailure`, step 1): functions are
removed whole and the first one whose declaration makes the unit fail is named.
Same synthetic predicate as `SolidCore.Witness.LoweringDiagnostic` ("lowers iff
no identifier `poison` is left").
-/
import SolidCore.Solidity.Checked

namespace SolidCore.Solidity.Witness.LoweringDiagnosticSignature
open SolidCore.Solidity
open SolidCore.Solidity.LoweringDiagnostic

private def hasPoison (source : SourceUnit) : Bool :=
  ((reprStr source).splitOn "\"poison\"").length > 1

private def poisonLowers (source : SourceUnit) : Bool := !hasPoison source

private def u256 : Ty := Ty.uint 256

private def fn (name : Name) (params : List Parameter := [])
    (modifiers : List ModifierInvocation := []) : ContractItem :=
  ContractItem.function
    { name := some name, visibility := some Visibility.external_
      params := params, modifiers := modifiers, body := some (Stmt.block []) }

private def unitOf (items : List ContractItem) : SourceUnit :=
  { items := [SourceItem.contract { name := "Vault", items := items }] }

private def startsWith (text prefix_ : String) : Bool :=
  (text.splitOn prefix_).head? == some ""

/-- A parameter that does not lower is attributed to its function. -/
def parameterUnit : SourceUnit :=
  unitOf
    [ fn "deposit" [{ name := some "amount", ty := u256 }]
    , fn "pay" [{ name := some "poison", ty := u256 }]
    , fn "sweep" ]

#guard locateFailure poisonLowers parameterUnit ==
  "outside function and modifier bodies (signatures, state variables, " ++
    "inheritance, storage layout, getters or contract-level tables): " ++
    "in contract Vault, function pay (its signature, modifier invocations " ++
    "or base-constructor arguments)"

/-- A modifier invocation argument that does not lower is attributed to the
    function that carries it. -/
def invocationUnit : SourceUnit :=
  unitOf
    [ ContractItem.modifierDecl
        { name := "guarded", params := [{ name := some "x", ty := u256 }]
          body := some (Stmt.block [Stmt.modifierPlaceholder]) }
    , fn "deposit"
    , fn "pay" (modifiers :=
        [{ target := { segments := ["guarded"] }, args := [Arg.positional (Expr.ident "poison")] }]) ]

#guard startsWith (locateFailure poisonLowers invocationUnit)
  "outside function and modifier bodies (signatures, state variables, inheritance, storage layout, getters or contract-level tables): in contract Vault, function pay ("

/-- A failure that remains without any function (a state variable) keeps the
    unattributed message. -/
def stateUnit : SourceUnit :=
  unitOf
    [ ContractItem.stateVar { name := "total", ty := u256, init := some (Expr.ident "poison") }
    , fn "pay" ]

#guard locateFailure poisonLowers stateUnit ==
  "outside function and modifier bodies (signatures, state variables, " ++
    "inheritance, storage layout, getters or contract-level tables)"

end SolidCore.Solidity.Witness.LoweringDiagnosticSignature
