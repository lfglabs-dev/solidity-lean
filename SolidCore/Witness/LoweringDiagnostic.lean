/-
Lowering-failure location (`SolidCore.Solidity.LoweringDiagnostic`).

`locateFailure` treats the lowering as a black-box predicate on source units.
These checks drive it with a synthetic predicate ("lowers iff no identifier
`poison` is left"), so they pin the search itself — stubbing, cumulative body
restoration, prefix truncation and descent into branches/loops — independently
of which constructs the real lowering supports today. The last check runs the
real pipeline (`CheckedProgram.contract`) on a contract that lowers.
-/
import SolidCore.Solidity.Checked

namespace SolidCore.Solidity.Witness.LoweringDiagnostic
open SolidCore.Solidity
open SolidCore.Solidity.LoweringDiagnostic

private def hasPoison (source : SourceUnit) : Bool :=
  ((reprStr source).splitOn "\"poison\"").length > 1

private def poisonLowers (source : SourceUnit) : Bool := !hasPoison source

private def call (name : Name) : Expr := Expr.call (Expr.ident name) []
private def u256 : Ty := Ty.uint 256
private def lit (n : String) : Expr := Expr.literal (Literal.number n)

private def fn (name : Name) (body : List Stmt)
    (params : List Parameter := []) : ContractItem :=
  ContractItem.function
    { name := some name, visibility := some Visibility.external_
      params := params, body := some (Stmt.block body) }

private def unitOf (items : List ContractItem) : SourceUnit :=
  { items := [SourceItem.contract { name := "Vault", items := items }] }

private def startsWith (text prefix_ : String) : Bool :=
  (text.splitOn prefix_).head? == some ""

/-- A failing call nested in a then-branch, after a declaration it can see. -/
def nestedUnit : SourceUnit :=
  unitOf
    [ fn "deposit" [Stmt.expr (call "ok")]
    , fn "pay"
        [ Stmt.varDecl [{ name := some "x", ty := u256 }] (some (lit "1"))
        , Stmt.ifElse (Expr.ident "x")
            (Stmt.block [Stmt.expr (call "ok"), Stmt.expr (call "poison")])
            (some (Stmt.block []))
        , Stmt.returnValues none ] ]

#guard startsWith (locateFailure poisonLowers nestedUnit)
  "in contract Vault, function pay, body statement 2 > then-branch > statement 2: expression statement (call)"

/-- The failing construct is a loop condition. -/
def loopConditionUnit : SourceUnit :=
  unitOf
    [ fn "sweep"
        [ Stmt.unchecked (Stmt.block
            [ Stmt.whileLoop (call "poison") (Stmt.block [Stmt.break]) ]) ] ]

#guard startsWith (locateFailure poisonLowers loopConditionUnit)
  "in contract Vault, function sweep, body statement 1 > unchecked > statement 1 > condition: while loop"

/-- A failing modifier body is attributed to the modifier. -/
def modifierUnit : SourceUnit :=
  unitOf
    [ ContractItem.modifierDecl
        { name := "guarded"
          body := some (Stmt.block [Stmt.expr (call "poison"), Stmt.modifierPlaceholder]) }
    , fn "pay" [Stmt.returnValues none] ]

#guard startsWith (locateFailure poisonLowers modifierUnit)
  "in contract Vault, modifier guarded, body statement 1: expression statement (call)"

/-- A failure in a signature is reported outside the bodies (stubbing keeps
    signatures). -/
def signatureUnit : SourceUnit :=
  unitOf [ fn "pay" [] (params := [{ name := some "poison", ty := u256 }]) ]

#guard startsWith (locateFailure poisonLowers signatureUnit)
  "outside function and modifier bodies (signatures,"

/-- A failure outside every body. -/
def stateUnit : SourceUnit :=
  unitOf
    [ ContractItem.stateVar { name := "total", ty := u256, init := some (call "poison") }
    , fn "pay" [] ]

#guard startsWith (locateFailure poisonLowers stateUnit) "outside function and modifier bodies"

/-- End to end through the checked entry point: a contract that lowers is
    returned unchanged, and the location helper reports an unknown name. -/
def realUnit : SourceUnit :=
  unitOf [ fn "pay" [ Stmt.returnValues none ] ]

#guard
  match TypeCheck.CheckedProgram.fromSource realUnit with
  | .ok program =>
      (TypeCheck.CheckedProgram.contract program "Vault").toOption.isSome &&
      TypeCheck.CheckedProgram.loweringFailureLocation program "Ledger" ==
        "no contract named Ledger"
  | .error _ => false

end SolidCore.Solidity.Witness.LoweringDiagnostic
