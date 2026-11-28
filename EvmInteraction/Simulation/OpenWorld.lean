import EvmYul.SharedState
import EvmYul.StateOps

namespace EvmCompiler
namespace Simulation

abbrev OpenWord := EvmYul.UInt256
abbrev OpenAddress := EvmYul.AccountAddress

/--
The account data observable across the compiler's open external boundary.

External code is deliberately represented only by bytes. In particular, an
external account does not carry a Yul AST or any compiler provenance.
-/
structure OpenAccount where
  nonce : OpenWord
  balance : OpenWord
  storage : EvmYul.Storage
  transientStorage : EvmYul.Storage
  codeBytes : ByteArray
  deriving Inhabited

namespace OpenAccount

def ofAccount {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) : OpenAccount where
  nonce := account.nonce
  balance := account.balance
  storage := account.storage
  transientStorage := account.tstorage
  codeBytes := EvmYul.State.accountCodeImage account

def empty (account : OpenAccount) : Bool :=
  account.codeBytes.isEmpty &&
    (decide (account.nonce = ⟨0⟩) &&
      decide (account.balance = ⟨0⟩))

def ofYul (account : EvmYul.Account .Yul) : OpenAccount where
  nonce := account.nonce
  balance := account.balance
  storage := account.storage
  transientStorage := account.tstorage
  codeBytes := account.codeBytes

def ofEVM (account : EvmYul.Account .EVM) : OpenAccount where
  nonce := account.nonce
  balance := account.balance
  storage := account.storage
  transientStorage := account.tstorage
  codeBytes := account.code

@[simp] theorem ofAccount_yul (account : EvmYul.Account .Yul) :
    ofAccount account = ofYul account := rfl

@[simp] theorem ofAccount_evm (account : EvmYul.Account .EVM) :
    ofAccount account = ofEVM account := rfl

@[simp] theorem ofAccount_default {τ : EvmYul.OperationType} :
    ofAccount (default : EvmYul.Account τ) = (default : OpenAccount) := by
  cases τ <;> rfl

@[simp] theorem ofAccount_balance {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) :
    (ofAccount account).balance = account.balance := rfl

@[simp] theorem ofAccount_withBalance {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) (balance : OpenWord) :
    ofAccount { account with balance := balance } =
      { ofAccount account with balance := balance } := by
  cases τ <;> rfl

@[simp] theorem ofAccount_defaultWithBalance
    {τ : EvmYul.OperationType} (balance : OpenWord) :
    ofAccount ({ (default : EvmYul.Account τ) with balance := balance }) =
      { (default : OpenAccount) with balance := balance } := by
  cases τ <;> rfl

theorem ofAccount_updateStorage {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) (key value : EvmYul.UInt256) :
    ofAccount (account.updateStorage key value) =
      { ofAccount account with
        storage :=
          if value == (default : EvmYul.UInt256) then
            account.storage.erase key
          else account.storage.insert key value } := by
  cases τ <;>
    by_cases hZero : value == (default : EvmYul.UInt256) <;>
    simp [EvmYul.Account.updateStorage, hZero, ofAccount,
      EvmYul.State.accountCodeImage]

theorem ofAccount_updateTransientStorage {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) (key value : EvmYul.UInt256) :
    ofAccount (account.updateTransientStorage key value) =
      { ofAccount account with
        transientStorage :=
          if value == (default : EvmYul.UInt256) then
            account.tstorage.erase key
          else account.tstorage.insert key value } := by
  cases τ <;>
    by_cases hZero : value == (default : EvmYul.UInt256) <;>
    simp [EvmYul.Account.updateTransientStorage, hZero, ofAccount,
      EvmYul.State.accountCodeImage]

/--
Install code-erased account data into a legacy Yul account while retaining an
explicit compatibility AST. Canonical open semantics must not inspect that AST.
-/
def toYul (account : OpenAccount)
    (compatibilityCode : EvmYul.Yul.Ast.YulContract) :
    EvmYul.Account .Yul where
  nonce := account.nonce
  balance := account.balance
  storage := account.storage
  code := compatibilityCode
  codeBytes := account.codeBytes
  tstorage := account.transientStorage

def toEVM (account : OpenAccount) : EvmYul.Account .EVM where
  nonce := account.nonce
  balance := account.balance
  storage := account.storage
  code := account.codeBytes
  codeBytes := account.codeBytes
  tstorage := account.transientStorage

@[simp] theorem ofYul_toYul (account : OpenAccount)
    (compatibilityCode : EvmYul.Yul.Ast.YulContract) :
    ofYul (account.toYul compatibilityCode) = account := by
  cases account
  rfl

@[simp] theorem ofEVM_toEVM (account : OpenAccount) :
    ofEVM account.toEVM = account := by
  cases account
  rfl

end OpenAccount

namespace CodeErasedState

/-- Account emptiness observable through the open-world boundary. Unlike the
legacy Yul predicate, this inspects the executable byte image, not a retained
compatibility AST. -/
def emptyAccount {τ : EvmYul.OperationType}
    (account : EvmYul.Account τ) : Bool :=
  (OpenAccount.ofAccount account).empty

def dead {τ : EvmYul.OperationType}
    (accounts : EvmYul.AccountMap τ)
    (address : EvmYul.AccountAddress) : Bool :=
  (accounts.get? address).option true emptyAccount

/-- `EXTCODEHASH` over the code-erased account view shared by Yul and EVM. -/
def extCodeHash {τ : EvmYul.OperationType}
    (state : EvmYul.State τ) (value : EvmYul.UInt256) :
    EvmYul.State τ × EvmYul.UInt256 :=
  let address := EvmYul.AccountAddress.ofUInt256 value
  let next := state.addAccessedAccount address
  if dead state.accountMap address then
    (next, ⟨0⟩)
  else
    let result :=
      state.lookupAccount address |>.option ⟨0⟩
        (fun account =>
          .ofNat <| EvmYul.fromByteArrayBigEndian
            (ffi.KEC (EvmYul.State.accountCodeImage account)))
    (next, result)

theorem extCodeHash_evm (state : EvmYul.State .EVM) (value : EvmYul.UInt256) :
    extCodeHash state value = EvmYul.State.extCodeHash state value := by
  have hEmpty :
      (fun account : EvmYul.Account .EVM => emptyAccount account) =
        EvmYul.Account.emptyAccount := by
    funext account
    simp only [emptyAccount, EvmYul.Account.emptyAccount, OpenAccount.empty,
      OpenAccount.ofAccount_evm, OpenAccount.ofEVM, Bool.decide_and]
    congr
    simp
  -- The pinned package hashes through `Account.codeHash`, which is the same
  -- Keccak of the EVM byte image.
  have hHash :
      (fun account : EvmYul.Account .EVM =>
        EvmYul.UInt256.ofNat
          (EvmYul.fromByteArrayBigEndian (ffi.KEC (EvmYul.State.accountCodeImage account)))) =
        EvmYul.Account.codeHash := rfl
  simp only [extCodeHash, dead, EvmYul.State.extCodeHash,
    EvmYul.State.dead, hEmpty, hHash, decide_true]

def currentStorageValue {τ : EvmYul.OperationType}
    (state : EvmYul.State τ) (owner : EvmYul.AccountAddress)
    (key : EvmYul.UInt256) : EvmYul.UInt256 :=
  (state.accountMap.get! owner).1.storage.getD key ⟨0⟩

def initialStorageValue {τ : EvmYul.OperationType}
    (state : EvmYul.State τ) (owner : EvmYul.AccountAddress)
    (key : EvmYul.UInt256) : EvmYul.UInt256 :=
  (state.σ₀.get? owner).option ⟨0⟩
    (fun account => account.storage.getD key ⟨0⟩)

def sstoreRefundBalance
    (initial current new refundBalance : EvmYul.UInt256) :
    EvmYul.UInt256 :=
  let dirtyClear : ℤ :=
    if initial ≠ .ofNat 0 && current = .ofNat 0 then
      -GasConstants.Rsclear
    else if initial ≠ .ofNat 0 && new = .ofNat 0 then
      GasConstants.Rsclear
    else 0
  let dirtyReset : ℤ :=
    if initial = new && initial = .ofNat 0 then
      GasConstants.Gsset - GasConstants.Gwarmaccess
    else if initial = new && initial ≠ .ofNat 0 then
      GasConstants.Gsreset - GasConstants.Gwarmaccess
    else 0
  let refundDelta : ℤ :=
    if current ≠ new && initial = current && new = .ofNat 0 then
      GasConstants.Rsclear
    else if current ≠ new && initial ≠ current then
      dirtyClear + dirtyReset
    else 0
  match refundDelta with
  | .ofNat n => refundBalance + .ofNat n
  | .negSucc n => refundBalance - .ofNat n - ⟨1⟩

theorem sstore_eq {τ : EvmYul.OperationType}
    (state : EvmYul.State τ) (key value : EvmYul.UInt256) :
    state.sstore key value =
      let owner := state.executionEnv.codeOwner
      state.lookupAccount owner |>.option state fun account =>
        let state' :=
          state.setAccount owner (account.updateStorage key value)
            |>.addAccessedStorageKey (owner, key)
        { state' with
          substate.refundBalance :=
            sstoreRefundBalance
              (initialStorageValue state owner key)
              (currentStorageValue state owner key)
              value state.substate.refundBalance } := by
  unfold EvmYul.State.sstore
  dsimp only
  congr 1
  funext account
  congr 1
  simp [sstoreRefundBalance, initialStorageValue,
    currentStorageValue]
  have hStorage :
      state.accountMap[state.executionEnv.codeOwner]!.1.storage =
        state.accountMap[state.executionEnv.codeOwner]!.storage := by
    rfl
  rw [hStorage]
  cases hInitial : state.σ₀[state.executionEnv.codeOwner]? <;>
    simp [Option.option] <;> rfl

end CodeErasedState

/--
The mutable, code-erased world shared exactly by source and target semantics.

Transaction snapshots, block history, active code, frame-local data, and gas
counters are intentionally excluded.
-/
structure OpenWorld where
  accounts : EvmYul.AddrMap OpenAccount
  substate : EvmYul.Substate
  createdAccounts : Std.TreeSet OpenAddress compare
  deriving Inhabited

namespace OpenWorld

theorem ext_of_fields
    {left right : OpenWorld}
    (hAccounts : left.accounts = right.accounts)
    (hSubstate : left.substate = right.substate)
    (hCreated : left.createdAccounts = right.createdAccounts) :
    left = right := by
  cases left
  cases right
  simp_all

-- The account maps are `Std.TreeMap`s on the pinned package (the original
-- statements were over `Batteries.RBMap`); the lemmas below are the same
-- statements re-proved against `Std.DTreeMap.Internal.Impl`. `map` preserves
-- the tree shape, so the equalities are structural, not merely extensional.
section MapInsert
open Std.DTreeMap.Internal Std.DTreeMap.Internal.Impl

private theorem implConstGet?_map {α β γ : Type} [Ord α] (f : β → γ) (key : α) :
    ∀ t : Std.DTreeMap.Internal.Impl α (fun _ => β),
      Impl.Const.get? (t.map fun _ value => f value) key = (Impl.Const.get? t key).map f
  | .leaf => rfl
  | .inner _ k v l r => by
      simp only [Impl.map, Impl.Const.get?]
      split
      · exact implConstGet?_map f key l
      · exact implConstGet?_map f key r
      · rfl

theorem find?_mapVal_const {α β γ : Type} {cmp : α → α → Ordering}
    (map : Std.TreeMap α β cmp) (f : β → γ) (key : α) :
    (map.map fun _ value => f value).get? key = (map.get? key).map f := by
  rcases map with ⟨⟨impl, wf⟩⟩
  letI : Ord α := ⟨cmp⟩
  exact implConstGet?_map f key impl

private theorem implSize_map {α β γ : Type} [Ord α] (f : α → β → γ) :
    ∀ t : Std.DTreeMap.Internal.Impl α (fun _ => β), (t.map f).size = t.size
  | .leaf => rfl
  | .inner _ _ _ _ _ => rfl

private theorem impl_map_balanceL {α β γ : Type} [Ord α] (f : α → β → γ) (k : α) (v : β)
    (l r : Std.DTreeMap.Internal.Impl α (fun _ => β)) :
    (balanceL! k v l r).map f = balanceL! k (f k v) (l.map f) (r.map f) := by
  cases r with
  | leaf =>
    cases l with
    | leaf => rfl
    | inner _ _ _ ll lr =>
      cases ll with
      | leaf => cases lr <;> rfl
      | inner => cases lr <;> rfl
  | inner rs rk rv rl rr =>
    cases l with
    | leaf => rfl
    | inner ls lk lv ll lr =>
      simp only [balanceL!, map]
      split
      · cases ll with
        | leaf => rfl
        | inner =>
          cases lr with
          | leaf => rfl
          | inner => simp only [map, implSize_map]; split <;> rfl
      · rfl

private theorem impl_map_balanceR {α β γ : Type} [Ord α] (f : α → β → γ) (k : α) (v : β)
    (l r : Std.DTreeMap.Internal.Impl α (fun _ => β)) :
    (balanceR! k v l r).map f = balanceR! k (f k v) (l.map f) (r.map f) := by
  cases l with
  | leaf =>
    cases r with
    | leaf => rfl
    | inner _ _ _ rl rr =>
      cases rl with
      | leaf => cases rr <;> rfl
      | inner => cases rr <;> rfl
  | inner ls lk lv ll lr =>
    cases r with
    | leaf => rfl
    | inner rs rk rv rl rr =>
      simp only [balanceR!, map]
      split
      · cases rl with
        | leaf => cases rr <;> rfl
        | inner =>
          cases rr with
          | leaf => rfl
          | inner => simp only [map, implSize_map]; split <;> rfl
      · rfl

private theorem impl_map_insert {α β γ : Type} [Ord α] (f : α → β → γ) (k : α) (v : β) :
    ∀ t : Std.DTreeMap.Internal.Impl α (fun _ => β),
      (t.insert! k v).map f = (t.map f).insert! k (f k v)
  | .leaf => rfl
  | .inner sz k' v' l r => by
      simp only [insert!, map]
      split
      · rw [impl_map_balanceL, impl_map_insert f k v l]
      · rw [impl_map_balanceR, impl_map_insert f k v r]
      · rfl

theorem mapVal_insert {α β γ : Type} {cmp : α → α → Ordering}
    (map : Std.TreeMap α β cmp) (f : α → β → γ) (key : α) (value : β) :
    (map.insert key value).map f = (map.map f).insert key (f key value) := by
  rcases map with ⟨⟨impl, wf⟩⟩
  letI : Ord α := ⟨cmp⟩
  simp only [Std.TreeMap.insert, Std.TreeMap.map, Std.DTreeMap.insert, Std.DTreeMap.map]
  congr 2
  rw [insert_eq_insert!, insert_eq_insert!]
  exact impl_map_insert f key value impl

end MapInsert

private theorem implMap_leftInverse {α β γ : Type} [Ord α]
    (f : α → β → γ) (g : α → γ → β) (h : ∀ k v, g k (f k v) = v) :
    ∀ t : Std.DTreeMap.Internal.Impl α (fun _ => β),
      (t.map f).map g = t
  | .leaf => rfl
  | .inner sz k v l r => by
      simp [Std.DTreeMap.Internal.Impl.map, h, implMap_leftInverse f g h l, implMap_leftInverse f g h r]

private theorem mapVal_leftInverse {α β γ : Type} {cmp : α → α → Ordering}
    (f : α → β → γ) (g : α → γ → β) (h : ∀ key value, g key (f key value) = value)
    (map : Std.TreeMap α β cmp) : (map.map f).map g = map := by
  rcases map with ⟨⟨impl, wf⟩⟩
  simp only [Std.TreeMap.map, Std.DTreeMap.map]
  letI : Ord α := ⟨cmp⟩
  congr 2
  exact implMap_leftInverse f g h impl

def selfdestructAccounts (accounts : EvmYul.AddrMap OpenAccount)
    (source target : OpenAddress) (created : Bool) :
    EvmYul.AddrMap OpenAccount :=
  match accounts.get? source with
  | none => accounts
  | some sourceAccount =>
      match accounts.get? target with
      | none =>
          if sourceAccount.balance == (EvmYul.UInt256.ofNat 0) then
            accounts
          else
            accounts.insert target
                { (default : OpenAccount) with
                  balance := sourceAccount.balance }
              |>.insert source
                { sourceAccount with
                  balance := EvmYul.UInt256.ofNat 0 }
      | some targetAccount =>
          if target ≠ source then
            accounts.insert target
                { targetAccount with
                  balance := targetAccount.balance + sourceAccount.balance }
              |>.insert source
                { sourceAccount with
                  balance := EvmYul.UInt256.ofNat 0 }
          else if created then
            accounts.insert target
                { targetAccount with balance := EvmYul.UInt256.ofNat 0 }
              |>.insert source
                { sourceAccount with balance := EvmYul.UInt256.ofNat 0 }
          else accounts

def ofYulState (state : EvmYul.State .Yul) : OpenWorld where
  accounts := state.accountMap.map fun _ account => OpenAccount.ofYul account
  substate := state.substate
  createdAccounts := state.createdAccounts

def ofEVMState (state : EvmYul.State .EVM) : OpenWorld where
  accounts := state.accountMap.map fun _ account => OpenAccount.ofEVM account
  substate := state.substate
  createdAccounts := state.createdAccounts

def ofYulShared (state : EvmYul.SharedState .Yul) : OpenWorld :=
  ofYulState state.toState

def ofEVMShared (state : EvmYul.SharedState .EVM) : OpenWorld :=
  ofEVMState state.toState

def installYulAccounts
    (base : EvmYul.AccountMap .Yul)
    (accounts : EvmYul.AddrMap OpenAccount) :
    EvmYul.AccountMap .Yul :=
  accounts.map fun address account =>
    let compatibilityCode :=
      match base.get? address with
      | some existing => existing.code
      | none => default
    account.toYul compatibilityCode

def installEVMAccounts
    (accounts : EvmYul.AddrMap OpenAccount) :
    EvmYul.AccountMap .EVM :=
  accounts.map fun _ account => account.toEVM

/--
Install an open world into a legacy source state. All transaction, block, and
protected execution-frame fields are preserved from `base`.
-/
def installYul (base : EvmYul.State .Yul) (world : OpenWorld) :
    EvmYul.State .Yul :=
  { base with
    accountMap := installYulAccounts base.accountMap world.accounts
    substate := world.substate
    createdAccounts := world.createdAccounts }

/--
Install an open world into a legacy target state. Active bytecode remains in
the protected execution environment, not in this world replacement.
-/
def installEVM (base : EvmYul.State .EVM) (world : OpenWorld) :
    EvmYul.State .EVM :=
  { base with
    accountMap := installEVMAccounts world.accounts
    substate := world.substate
    createdAccounts := world.createdAccounts }

def installYulShared
    (base : EvmYul.SharedState .Yul) (world : OpenWorld) :
    EvmYul.SharedState .Yul :=
  { base with toState := installYul base.toState world }

def installEVMShared
    (base : EvmYul.SharedState .EVM) (world : OpenWorld) :
    EvmYul.SharedState .EVM :=
  { base with toState := installEVM base.toState world }

@[simp] theorem ofYulState_installYul
    (base : EvmYul.State .Yul) (world : OpenWorld) :
    ofYulState (installYul base world) = world := by
  cases world with
  | mk accounts substate createdAccounts =>
      change OpenWorld.mk
          ((accounts.map fun address account =>
              let compatibilityCode :=
                match base.accountMap.get? address with
                | some existing => existing.code
                | none => default
              account.toYul compatibilityCode).map
            fun _ account => OpenAccount.ofYul account)
          substate createdAccounts =
        OpenWorld.mk accounts substate createdAccounts
      rw [mapVal_leftInverse
          (fun address account =>
            let compatibilityCode :=
              match base.accountMap.get? address with
              | some existing => existing.code
              | none => default
            account.toYul compatibilityCode)
          (fun _ account => OpenAccount.ofYul account)
          (by intro address account; simp)
          accounts]

@[simp] theorem ofEVMState_installEVM
    (base : EvmYul.State .EVM) (world : OpenWorld) :
    ofEVMState (installEVM base world) = world := by
  cases world with
  | mk accounts substate createdAccounts =>
      change OpenWorld.mk
          ((accounts.map fun _ account => account.toEVM).map
            fun _ account => OpenAccount.ofEVM account)
          substate createdAccounts =
        OpenWorld.mk accounts substate createdAccounts
      rw [mapVal_leftInverse
          (fun _ account => account.toEVM)
          (fun _ account => OpenAccount.ofEVM account)
          (by intro address account; simp)
          accounts]

@[simp] theorem ofYulShared_installYulShared
    (base : EvmYul.SharedState .Yul) (world : OpenWorld) :
    ofYulShared (installYulShared base world) = world := by
  exact ofYulState_installYul base.toState world

@[simp] theorem ofEVMShared_installEVMShared
    (base : EvmYul.SharedState .EVM) (world : OpenWorld) :
    ofEVMShared (installEVMShared base world) = world := by
  exact ofEVMState_installEVM base.toState world

@[simp] theorem installYul_executionEnv
    (base : EvmYul.State .Yul) (world : OpenWorld) :
    (installYul base world).executionEnv = base.executionEnv := rfl

@[simp] theorem installEVM_executionEnv
    (base : EvmYul.State .EVM) (world : OpenWorld) :
    (installEVM base world).executionEnv = base.executionEnv := rfl

@[simp] theorem installYul_substate
    (base : EvmYul.State .Yul) (world : OpenWorld) :
    (installYul base world).substate = world.substate := rfl

@[simp] theorem installEVM_substate
    (base : EvmYul.State .EVM) (world : OpenWorld) :
    (installEVM base world).substate = world.substate := rfl

@[simp] theorem installYul_createdAccounts
    (base : EvmYul.State .Yul) (world : OpenWorld) :
    (installYul base world).createdAccounts = world.createdAccounts := rfl

@[simp] theorem installEVM_createdAccounts
    (base : EvmYul.State .EVM) (world : OpenWorld) :
    (installEVM base world).createdAccounts = world.createdAccounts := rfl

@[simp] theorem installYulShared_machine
    (base : EvmYul.SharedState .Yul) (world : OpenWorld) :
    (installYulShared base world).toMachineState =
      base.toMachineState := rfl

@[simp] theorem installEVMShared_machine
    (base : EvmYul.SharedState .EVM) (world : OpenWorld) :
    (installEVMShared base world).toMachineState =
      base.toMachineState := rfl

end OpenWorld

end Simulation
end EvmCompiler
