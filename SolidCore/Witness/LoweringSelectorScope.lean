/-
Lowering a contract hashes the selector of every function in scope once
(`ContractDecl.toCoreFromOrders?` passes the table to each
`FunctionDecl.toCore?` as `scopeSelectorEnv?`) instead of once per function
lowered, which made whole-contract lowering quadratic in the number of
functions, each step a pure Keccak. The shortcut is exact: given the table of
`functions ++ freeFunctions`, `toCore?` builds the same selector environment
and so the same core function as when it hashes the scope itself.
-/
import SolidCore.Solidity.Checked

namespace SolidCore.Solidity.Witness.LoweringSelectorScope
open SolidCore.Solidity
open SolidCore.Solidity.Executable

theorem selectorEntries_cons_append (decl : FunctionDecl)
    (functions freeFunctions : List FunctionDecl) :
    FunctionDecls.selectorEntries (decl :: functions ++ freeFunctions) =
      FunctionDecls.selectorEntries [decl] ++
        FunctionDecls.selectorEntries (functions ++ freeFunctions) := by
  simp [FunctionDecls.selectorEntries, List.filterMap_cons]
  cases FunctionDecl.selectorEntry? decl <;> rfl

theorem toCore_scopeSelectorEnv
    (storageNames : List Name) (constants : ConstantEnv) (extraEnv : TypeEnv)
    (contracts : List ContractDecl) (usingDecls : List UsingDecl)
    (modifiers : List SourceModifierDecl) (functions freeFunctions : List FunctionDecl)
    (decl : FunctionDecl) (superFunctions : List FunctionDecl)
    (contractName? : Option Name) (baseNames : List Name)
    (externalCallKindEnv : ExternalCallKindEnv)
    (eventArgEnv errorArgEnv : NamedArgParamEnv)
    (internalFnIds : List (Name × Nat)) (structEnv : StructEnv)
    (eventIndexedEnv : EventIndexedEnv) (overloadEvents : List EventDecl) :
    FunctionDecl.toCore? storageNames constants extraEnv contracts usingDecls
        modifiers functions freeFunctions decl superFunctions contractName?
        baseNames externalCallKindEnv eventArgEnv errorArgEnv internalFnIds
        structEnv eventIndexedEnv overloadEvents
        (some (FunctionDecls.selectorEntries (functions ++ freeFunctions))) =
      FunctionDecl.toCore? storageNames constants extraEnv contracts usingDecls
        modifiers functions freeFunctions decl superFunctions contractName?
        baseNames externalCallKindEnv eventArgEnv errorArgEnv internalFnIds
        structEnv eventIndexedEnv overloadEvents none := by
  unfold FunctionDecl.toCore?
  simp only [← selectorEntries_cons_append]

end SolidCore.Solidity.Witness.LoweringSelectorScope
