import SolidCore.Solidity.Ast

/-!
# Locating a lowering failure

The source-to-core lowering (`SolidCore.Solidity.Interface.*`) is a family of
`Option`-returning translators: when a construct has no lowering the whole
contract translation is `none`, and the checked entry points used to report only
`checked executable checked contract <Name>`.

This module locates the failure *after the fact* without touching the lowering
itself. It treats the lowering as a black-box predicate `lowers : SourceUnit →
Bool` and re-runs it on edited copies of the source unit:

1. every function/modifier body of the unit is replaced by an empty stub
   (`{}` for a function, `{ _; }` for a modifier). If the stubbed unit still
   fails, the failure lies outside bodies (state variables, inheritance,
   layout, getters, the environment tables). Functions are then removed
   whole, in source order from the end: when the unit lowers without them,
   the first function whose declaration makes it fail is named (its
   signature, modifier invocations or base-constructor arguments);
2. otherwise bodies are restored cumulatively in source order; the first body
   whose restoration makes the unit fail is the failing function/modifier
   (cumulative, so a construct that only fails once an internal callee is
   inlined is still attributed to the body that holds it);
3. inside that body the failing statement is found by prefix truncation (a
   prefix keeps every declaration a kept statement can see), descending into
   blocks, `unchecked`, branches and loop bodies down to the innermost
   statement whose presence makes lowering fail.

Restoration search is a binary search over a predicate that is monotone in
practice (adding source never repairs a lowering); the final answer is checked
directly, so a non-monotone corner only makes the location coarser, never
wrong about which re-run fails.

The pass only runs once lowering has already failed, so it cannot change the
behaviour of anything that lowers today.
-/

namespace SolidCore
namespace Solidity
namespace LoweringDiagnostic

/-- One body-bearing declaration, in source order. -/
structure BodyUnit where
  contract? : Option Name
  kind : String
  name : String
  deriving Repr

def functionKindLabel : FunctionKind -> String
  | FunctionKind.function => "function"
  | FunctionKind.constructor => "constructor"
  | FunctionKind.receive => "receive"
  | FunctionKind.fallback => "fallback"

def BodyUnit.describe (unit : BodyUnit) : String :=
  let scope :=
    match unit.contract? with
    | some contractName => "contract " ++ contractName ++ ", "
    | none => "file level, "
  scope ++ unit.kind ++ (if unit.name.isEmpty then "" else " " ++ unit.name)

/-- The body-bearing declarations of a unit, in the traversal order used by
    `SourceUnit.mapBodies`. -/
def SourceUnit.bodyUnits (source : SourceUnit) : List BodyUnit :=
  source.items.foldr
    (fun item acc =>
      match item with
      | SourceItem.contract decl =>
          decl.items.foldr
            (fun citem acc =>
              match citem with
              | ContractItem.function fn =>
                  if fn.body.isSome then
                    { contract? := some decl.name
                      kind := functionKindLabel fn.kind
                      name := fn.name.getD "" } :: acc
                  else acc
              | ContractItem.modifierDecl m =>
                  if m.body.isSome then
                    { contract? := some decl.name, kind := "modifier"
                      name := m.name } :: acc
                  else acc
              | _ => acc)
            acc
      | SourceItem.freeFunction fn =>
          if fn.body.isSome then
            { contract? := none, kind := "free function"
              name := fn.name.getD "" } :: acc
          else acc
      | _ => acc)
    []

/-- Rewrite the `index`-th body (in `bodyUnits` order) with `f index isModifier
    body`, for every body. -/
def SourceUnit.mapBodies (f : Nat -> Bool -> Stmt -> Stmt)
    (source : SourceUnit) : SourceUnit :=
  let step (counter : Nat) (isModifier : Bool) (body : Option Stmt) :
      Option Stmt × Nat :=
    match body with
    | some stmt => (some (f counter isModifier stmt), counter + 1)
    | none => (none, counter)
  let (items, _) :=
    source.items.foldl
      (fun (acc : List SourceItem × Nat) item =>
        let (done, counter) := acc
        match item with
        | SourceItem.contract decl =>
            let (citems, counter) :=
              decl.items.foldl
                (fun (cacc : List ContractItem × Nat) citem =>
                  let (cdone, counter) := cacc
                  match citem with
                  | ContractItem.function fn =>
                      let (body, counter) := step counter false fn.body
                      (cdone ++ [ContractItem.function { fn with body := body }],
                        counter)
                  | ContractItem.modifierDecl m =>
                      let (body, counter) := step counter true m.body
                      (cdone ++ [ContractItem.modifierDecl { m with body := body }],
                        counter)
                  | other => (cdone ++ [other], counter))
                ([], counter)
            (done ++ [SourceItem.contract { decl with items := citems }], counter)
        | SourceItem.freeFunction fn =>
            let (body, counter) := step counter false fn.body
            (done ++ [SourceItem.freeFunction { fn with body := body }], counter)
        | other => (done ++ [other], counter))
      ([], 0)
  { source with items := items }

def stubBody (isModifier : Bool) : Stmt :=
  if isModifier then Stmt.block [Stmt.modifierPlaceholder] else Stmt.block []

/-- Keep the first `keep` bodies, stub the rest. -/
def SourceUnit.restoreFirst (source : SourceUnit) (keep : Nat) : SourceUnit :=
  SourceUnit.mapBodies
    (fun index isModifier body => if index < keep then body else stubBody isModifier)
    source

/-- Keep the first `keep` bodies, replace body `target` by `replacement`, stub
    the rest. -/
def SourceUnit.withBody (source : SourceUnit) (keep target : Nat)
    (replacement : Stmt) : SourceUnit :=
  SourceUnit.mapBodies
    (fun index isModifier body =>
      if index == target then replacement
      else if index < keep then body else stubBody isModifier)
    source

/-- Keep the body-bearing declarations of index `< keep` (in `bodyUnits`
    order) with stubbed bodies, and remove the functions of index `≥ keep`
    altogether (modifiers are kept, stubbed, since kept signatures may invoke
    them). -/
def SourceUnit.keepFirstSignatures (source : SourceUnit) (keep : Nat) : SourceUnit :=
  let keepFn (counter : Nat) (fn : FunctionDecl) : Bool :=
    fn.body.isNone || counter < keep
  let bump (counter : Nat) (body : Option Stmt) : Nat :=
    if body.isSome then counter + 1 else counter
  let (items, _) :=
    source.items.foldl
      (fun (acc : List SourceItem × Nat) item =>
        let (done, counter) := acc
        match item with
        | SourceItem.contract decl =>
            let (citems, counter) :=
              decl.items.foldl
                (fun (cacc : List ContractItem × Nat) citem =>
                  let (cdone, counter) := cacc
                  match citem with
                  | ContractItem.function fn =>
                      if keepFn counter fn then
                        (cdone ++ [ContractItem.function
                          { fn with body := fn.body.map (fun _ => stubBody false) }],
                          bump counter fn.body)
                      else (cdone, bump counter fn.body)
                  | ContractItem.modifierDecl m =>
                      (cdone ++ [ContractItem.modifierDecl
                        { m with body := m.body.map (fun _ => stubBody true) }],
                        bump counter m.body)
                  | other => (cdone ++ [other], counter))
                ([], counter)
            (done ++ [SourceItem.contract { decl with items := citems }], counter)
        | SourceItem.freeFunction fn =>
            if keepFn counter fn then
              (done ++ [SourceItem.freeFunction
                { fn with body := fn.body.map (fun _ => stubBody false) }],
                bump counter fn.body)
            else (done, bump counter fn.body)
        | other => (done ++ [other], counter))
      ([], 0)
  { source with items := items }

/-- Smallest `n ∈ [lo, hi]` with `bad n`, assuming `bad hi` and `bad`
    monotone; `fuel` bounds the halving steps. -/
def firstBad (bad : Nat -> Bool) : Nat -> Nat -> Nat -> Nat
  | 0, _, hi => hi
  | fuel + 1, lo, hi =>
      if lo >= hi then hi
      else
        let mid := (lo + hi) / 2
        if bad mid then firstBad bad fuel lo mid
        else firstBad bad fuel (mid + 1) hi

def clip (limit : Nat) (text : String) : String :=
  if text.length <= limit then text else (text.take limit).toString ++ " …"

def Expr.kindLabel : Expr -> String
  | Expr.literal _ => "literal"
  | Expr.ident _ => "identifier"
  | Expr.typeName _ => "type name"
  | Expr.member _ name => "member access ." ++ name
  | Expr.index _ _ => "index access"
  | Expr.slice _ _ _ => "slice"
  | Expr.call _ _ => "call"
  | Expr.callWithOptions _ _ _ => "call with options"
  | Expr.newExpr _ _ => "new expression"
  | Expr.tuple _ => "tuple"
  | Expr.array _ => "inline array"
  | Expr.enumFromUInt _ _ => "enum conversion"
  | Expr.unary _ _ => "unary operation"
  | Expr.binary _ _ _ => "binary operation"
  | Expr.ternary _ _ _ => "conditional"
  | Expr.assign _ _ _ => "assignment"
  | Expr.payableConversion _ => "payable conversion"

def Stmt.kindLabel : Stmt -> String
  | Stmt.empty => "empty statement"
  | Stmt.block _ => "block"
  | Stmt.varDecl _ (some e) => "variable declaration (initializer: " ++ Expr.kindLabel e ++ ")"
  | Stmt.varDecl _ none => "variable declaration"
  | Stmt.expr (Expr.assign _ _ rhs) =>
      "assignment statement (right-hand side: " ++ Expr.kindLabel rhs ++ ")"
  | Stmt.expr e => "expression statement (" ++ Expr.kindLabel e ++ ")"
  | Stmt.ifElse _ _ _ => "if statement"
  | Stmt.whileLoop _ _ => "while loop"
  | Stmt.doWhile _ _ => "do-while loop"
  | Stmt.forLoop _ _ _ _ => "for loop"
  | Stmt.tryCatch _ _ => "try/catch"
  | Stmt.tryCatchReturns _ _ _ _ => "try/catch"
  | Stmt.emitEvent _ => "emit"
  | Stmt.revertCall _ => "revert"
  | Stmt.returnValues (some e) => "return (" ++ Expr.kindLabel e ++ ")"
  | Stmt.returnValues none => "return"
  | Stmt.break => "break"
  | Stmt.continue => "continue"
  | Stmt.unchecked _ => "unchecked block"
  | Stmt.inlineAssembly _ => "inline assembly"
  | Stmt.asmIdiom _ => "assembly idiom"
  | Stmt.modifierPlaceholder => "modifier placeholder"

/-- `reprStr` on one line, without the `SolidCore.Solidity.` prefixes. -/
def compactRepr (text : String) : String :=
  let text := text.replace "SolidCore.Solidity." ""
  let (chars, _) :=
    text.toList.foldl
      (fun (acc : List Char × Bool) c =>
        let (out, lastSpace) := acc
        if c.isWhitespace then
          if lastSpace then (out, true) else (' ' :: out, true)
        else (c :: out, false))
      ([], false)
  String.ofList chars.reverse

def Stmt.describe (stmt : Stmt) : String :=
  Stmt.kindLabel stmt ++ ": " ++ clip 300 (compactRepr (reprStr stmt))

def emptyBlock : Stmt := Stmt.block []

/-- Locate the innermost failing statement of `stmt`, given `ok s` = "lowering
    succeeds with `stmt` replaced by `s`" and knowing `ok stmt = false`.
    Returns the path of the failing position and its description. -/
def Stmt.locate (ok : Stmt -> Bool) : Nat -> Stmt -> List String × String
  | 0, stmt => ([], Stmt.describe stmt)
  | fuel + 1, stmt =>
      let here := ([], Stmt.describe stmt)
      let descend (label : String) (rebuild : Stmt -> Stmt) (child : Stmt) :=
        let (path, what) := Stmt.locate (fun s => ok (rebuild s)) fuel child
        (label :: path, what)
      match stmt with
      | Stmt.block stmts =>
          let okPrefix := fun (n : Nat) => ok (Stmt.block (stmts.take n))
          if !okPrefix 0 then here
          else
            let n := firstBad (fun n => !okPrefix n) (stmts.length + 1) 1 stmts.length
            if okPrefix n then here
            else
              match stmts[n - 1]? with
              | some culprit =>
                  let rebuild := fun s => Stmt.block (stmts.take (n - 1) ++ [s])
                  if !ok (rebuild culprit) then
                    descend ("statement " ++ toString n) rebuild culprit
                  else here
              | none => here
      | Stmt.unchecked body =>
          if !ok (Stmt.unchecked emptyBlock) then here
          else descend "unchecked" Stmt.unchecked body
      | Stmt.ifElse cond thenS elseS? =>
          let elseEmpty := elseS?.map (fun _ => emptyBlock)
          if !ok (Stmt.ifElse cond emptyBlock elseEmpty) then
            (["condition"], Stmt.describe stmt)
          else if !ok (Stmt.ifElse cond thenS elseEmpty) then
            descend "then-branch" (fun s => Stmt.ifElse cond s elseEmpty) thenS
          else
            match elseS? with
            | some elseS =>
                descend "else-branch" (fun s => Stmt.ifElse cond thenS (some s)) elseS
            | none => here
      | Stmt.whileLoop cond body =>
          if !ok (Stmt.whileLoop cond emptyBlock) then (["condition"], Stmt.describe stmt)
          else descend "loop body" (Stmt.whileLoop cond) body
      | Stmt.doWhile body cond =>
          if !ok (Stmt.doWhile emptyBlock cond) then (["condition"], Stmt.describe stmt)
          else descend "loop body" (fun s => Stmt.doWhile s cond) body
      | Stmt.forLoop init cond post body =>
          if !ok (Stmt.forLoop init cond post emptyBlock) then
            (["loop header"], Stmt.describe stmt)
          else descend "loop body" (Stmt.forLoop init cond post) body
      | _ => here

/-- Human-readable location of the lowering failure of `source`, where `lowers`
    re-runs the (failing) lowering on an edited unit. -/
def locateFailure (lowers : SourceUnit -> Bool) (source : SourceUnit) : String :=
  let units := SourceUnit.bodyUnits source
  if !lowers (SourceUnit.restoreFirst source 0) then
    let outside :=
      "outside function and modifier bodies (signatures, state variables, " ++
        "inheritance, storage layout, getters or contract-level tables)"
    -- Bodies are not to blame. Remove whole functions (all bodies stubbed):
    -- if the unit lowers without them, the first function whose presence
    -- makes it fail has a signature that does not lower.
    let keep := fun n => SourceUnit.keepFirstSignatures source n
    if !lowers (keep 0) then outside
    else
      let k := firstBad (fun n => !lowers (keep n)) (units.length + 1) 1 units.length
      match units[k - 1]? with
      | some unit =>
          if lowers (keep k) then outside
          else
            outside ++ ": in " ++ unit.describe ++
              " (its signature, modifier invocations or base-constructor arguments)"
      | none => outside
  else if lowers source then
    "not attributable to a single body (the unit lowers when re-run)"
  else
    let bad := fun n => !lowers (SourceUnit.restoreFirst source n)
    let k := firstBad bad (units.length + 1) 1 units.length
    match units[k - 1]? with
    | none => "not attributable to a single body"
    | some unit =>
        let target := k - 1
        -- the original bodies, in `bodyUnits` order
        let bodies :=
          source.items.foldl
            (fun acc item =>
              match item with
              | SourceItem.contract decl =>
                  acc ++ decl.items.filterMap (fun citem =>
                    match citem with
                    | ContractItem.function fn => fn.body
                    | ContractItem.modifierDecl m => m.body
                    | _ => none)
              | SourceItem.freeFunction fn => acc ++ fn.body.toList
              | _ => acc)
            []
        match bodies[target]? with
        | none => "in " ++ unit.describe
        | some body =>
            let ok := fun s => lowers (SourceUnit.withBody source target target s)
            if ok body then
              "in " ++ unit.describe ++
                " (together with the bodies declared before it)"
            else if !ok (stubBody (unit.kind == "modifier")) then
              "in " ++ unit.describe ++
                " (its signature, modifiers or base-constructor arguments)"
            else
              let (path, what) := Stmt.locate ok 64 body
              let pathText :=
                if path.isEmpty then "body"
                else "body " ++ String.intercalate " > " path
              "in " ++ unit.describe ++ ", " ++ pathText ++ ": " ++ what

end LoweringDiagnostic
end Solidity
end SolidCore
