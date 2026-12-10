/-
Argument-hoisting evaluation order and fail-closed fresh-temp alias avoidance
in `Args.anfHoist`.

1. Compound earlier arguments referencing freshly hoisted sub-call temps (for
   example `readState() + readOne()` before `failSecond()`) must be typed in
   `Stmts.anfTempTypeEnv p1 ++ env` so `Args.anfHoist` materializes them before
   later argument preludes run. Checked arithmetic overflow in the first
   argument then reverts with `Panic(0x11)` before the second argument runs.
2. A bare compiler-generated scalar temp freshly declared by `p1` in `[c, c1)`,
   absent from `storageNames` and `env`, and untouched by `p2` is left in place
   instead of emitting a redundant local alias, while ordinary user locals,
   locals named `_sol_hoist_0`, storage variables, storage field paths, and
   storage/memory references preserve their exact capture and aliasing behavior.
-/
import SolidCore.Solidity.Checked
import SolidCore.Witness.Checked

namespace SolidCore
namespace Solidity
namespace SolcAstImport
namespace AnfArgHoistEvalOrderPinned

def importedContractDecl0 : ContractDecl :=
{ kind := ContractKind.contract
  name := "AnfArgHoistTarget"
  abstract := false
  bases := []
  items :=
    [ ContractItem.errorDecl
        { name := "SecondArgReverted"
          params := [{ name := some "code", ty := Ty.uint 256, location := none }] }
    , ContractItem.structDecl
        { name := "Box"
          fields := [{ name := "val", ty := Ty.uint 256 }] }
    , ContractItem.structDecl
        { name := "BoxWithMap"
          fields :=
            [ { name := "items", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) }
            , { name := "val", ty := Ty.uint 256 } ] }
    , ContractItem.structDecl
        { name := "Outer"
          fields :=
            [ { name := "sub", ty := Ty.user ({ segments := ["Box"] }) }
            , { name := "subMap", ty := Ty.user ({ segments := ["BoxWithMap"] }) }
            , { name := "mp", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256) } ] }
    , ContractItem.structDecl
        { name := "MemOuter"
          fields := [{ name := "sub", ty := Ty.user ({ segments := ["Box"] }) }] }
    , ContractItem.stateVar
        { name := "stateVal"
          ty := Ty.uint 256
          visibility := some Visibility.internal_
          mutability := VarMutability.mutable
          override? := none
          init := none }
    , ContractItem.stateVar
        { name := "box"
          ty := Ty.user ({ segments := ["Box"] })
          visibility := some Visibility.internal_
          mutability := VarMutability.mutable
          override? := none
          init := none }
    , ContractItem.stateVar
        { name := "outer"
          ty := Ty.user ({ segments := ["Outer"] })
          visibility := some Visibility.internal_
          mutability := VarMutability.mutable
          override? := none
          init := none }
    , ContractItem.function
        { kind := FunctionKind.constructor
          name := none
          visibility := some Visibility.public_
          mutability := StateMutability.nonpayable
          params := [{ name := some "initialVal", ty := Ty.uint 256, location := none }]
          returns := []
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.ident "stateVal") AssignOp.assign (Expr.ident "initialVal"))
            , Stmt.expr (Expr.assign (Expr.member (Expr.ident "box") "val") AssignOp.assign (Expr.ident "initialVal"))
            , Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.ident "outer") "sub") "val") AssignOp.assign (Expr.ident "initialVal"))
            , Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.ident "outer") "subMap") "val") AssignOp.assign (Expr.ident "initialVal"))
            , Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.member (Expr.ident "outer") "subMap") "items") (Expr.literal (Literal.number "0"))) AssignOp.assign (Expr.ident "initialVal"))
            , Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "outer") "mp") (Expr.literal (Literal.number "0"))) AssignOp.assign (Expr.ident "initialVal")) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "readState"
          visibility := some Visibility.internal_
          mutability := StateMutability.view
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "stateVal"))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "readOne"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.literal (Literal.number "1")))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "failSecond"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.revertCall (Expr.call (Expr.ident "SecondArgReverted")
                [Arg.positional (Expr.literal (Literal.number "42"))]) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "echo"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := [{ name := some "v", ty := Ty.uint 256, location := none }]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "v"))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateState"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.ident "stateVal") AssignOp.assign (Expr.literal (Literal.number "99")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "99"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateBox"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.member (Expr.ident "box") "val") AssignOp.assign (Expr.literal (Literal.number "77")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "getBoxRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.view
          params := []
          returns := [{ name := none, ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.storage }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "box"))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateMemBox"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := [{ name := some "m", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.memory }]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.member (Expr.ident "m") "val") AssignOp.assign (Expr.literal (Literal.number "55")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "pack"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params :=
            [ { name := some "a", ty := Ty.uint 256, location := none }
            , { name := some "b", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.ident "a") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "b"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "useStorageRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.view
          params :=
            [ { name := some "s", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.storage }
            , { name := some "k", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.member (Expr.ident "s") "val") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "k"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "useMemRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params :=
            [ { name := some "m", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.memory }
            , { name := some "k", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.member (Expr.ident "m") "val") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "k"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testEvalOrderOverflow"
          visibility := some Visibility.external_
          mutability := StateMutability.view
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.binary BinaryOp.add
                      (Expr.call (Expr.ident "readState") [])
                      (Expr.call (Expr.ident "readOne") []))
                  , Arg.positional (Expr.call (Expr.ident "failSecond") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testFreshValueTempNoAlias"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.call (Expr.ident "readState") [])
                  , Arg.positional (Expr.call (Expr.ident "mutateState") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testUserLocalClobber"
          visibility := some Visibility.external_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "x", ty := Ty.uint 256, location := none }]
                (some (Expr.literal (Literal.number "10")))
            , Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.ident "x")
                  , Arg.positional (Expr.call (Expr.ident "echo")
                      [Arg.positional (Expr.assign (Expr.ident "x") AssignOp.assign (Expr.literal (Literal.number "99")))]) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testUserHoistNameCollision"
          visibility := some Visibility.external_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "_sol_hoist_0", ty := Ty.uint 256, location := none }]
                (some (Expr.literal (Literal.number "10")))
            , Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.ident "_sol_hoist_0")
                  , Arg.positional (Expr.call (Expr.ident "echo")
                      [Arg.positional (Expr.assign (Expr.ident "_sol_hoist_0") AssignOp.assign (Expr.literal (Literal.number "99")))]) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testStorageClobber"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.ident "stateVal")
                  , Arg.positional (Expr.call (Expr.ident "mutateState") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testStorageFieldClobber"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.member (Expr.ident "box") "val")
                  , Arg.positional (Expr.call (Expr.ident "mutateBox") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testStorageRefAlias"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "r", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.storage }]
                (some (Expr.ident "box"))
            , Stmt.returnValues (some
                (Expr.call (Expr.ident "useStorageRef")
                  [ Arg.positional (Expr.ident "r")
                  , Arg.positional (Expr.call (Expr.ident "mutateBox") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testStorageRefCallAlias"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "useStorageRef")
                  [ Arg.positional (Expr.call (Expr.ident "getBoxRef") [])
                  , Arg.positional (Expr.call (Expr.ident "mutateBox") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testMemoryRefAlias"
          visibility := some Visibility.external_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.memory }]
                (some (Expr.call (Expr.typeName (Ty.user ({ segments := ["Box"] })))
                  [Arg.positional (Expr.literal (Literal.number "10"))]))
            , Stmt.returnValues (some
                (Expr.call (Expr.ident "useMemRef")
                  [ Arg.positional (Expr.ident "m")
                  , Arg.positional (Expr.call (Expr.ident "mutateMemBox") [Arg.positional (Expr.ident "m")]) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "getOuterRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.view
          params := []
          returns := [{ name := none, ty := Ty.user ({ segments := ["Outer"] }), location := some DataLocation.storage }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "outer"))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "idMemOuter"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := [{ name := some "m", ty := Ty.user ({ segments := ["MemOuter"] }), location := some DataLocation.memory }]
          returns := [{ name := none, ty := Ty.user ({ segments := ["MemOuter"] }), location := some DataLocation.memory }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block [Stmt.returnValues (some (Expr.ident "m"))]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateOuterSub"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.ident "outer") "sub") "val") AssignOp.assign (Expr.literal (Literal.number "77")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateOuterSubMap"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.member (Expr.ident "outer") "subMap") "items") (Expr.literal (Literal.number "0"))) AssignOp.assign (Expr.literal (Literal.number "88")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateOuterMap"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "outer") "mp") (Expr.literal (Literal.number "0"))) AssignOp.assign (Expr.literal (Literal.number "77")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "mutateMemOuter"
          visibility := some Visibility.internal_
          mutability := StateMutability.pure
          params := [{ name := some "m", ty := Ty.user ({ segments := ["MemOuter"] }), location := some DataLocation.memory }]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.expr (Expr.assign (Expr.member (Expr.member (Expr.ident "m") "sub") "val") AssignOp.assign (Expr.literal (Literal.number "55")))
            , Stmt.returnValues (some (Expr.literal (Literal.number "1"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "bumpStorageRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params :=
            [ { name := some "s", ty := Ty.user ({ segments := ["Box"] }), location := some DataLocation.storage }
            , { name := some "k", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "before", ty := some (Ty.uint 256), location := none }]
                (some (Expr.member (Expr.ident "s") "val"))
            , Stmt.expr (Expr.assign (Expr.member (Expr.ident "s") "val") AssignOp.assign
                (Expr.binary BinaryOp.add (Expr.ident "before") (Expr.literal (Literal.number "100"))))
            , Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.ident "before") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "k"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "bumpBoxWithMapRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params :=
            [ { name := some "s", ty := Ty.user ({ segments := ["BoxWithMap"] }), location := some DataLocation.storage }
            , { name := some "k", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "before", ty := some (Ty.uint 256), location := none }]
                (some (Expr.index (Expr.member (Expr.ident "s") "items") (Expr.literal (Literal.number "0"))))
            , Stmt.expr (Expr.assign (Expr.index (Expr.member (Expr.ident "s") "items") (Expr.literal (Literal.number "0"))) AssignOp.assign
                (Expr.binary BinaryOp.add (Expr.ident "before") (Expr.literal (Literal.number "100"))))
            , Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.ident "before") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "k"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "bumpMapRef"
          visibility := some Visibility.internal_
          mutability := StateMutability.nonpayable
          params :=
            [ { name := some "m", ty := Ty.mapping (Ty.uint 256) (Ty.uint 256), location := some DataLocation.storage }
            , { name := some "k", ty := Ty.uint 256, location := none } ]
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "before", ty := some (Ty.uint 256), location := none }]
                (some (Expr.index (Expr.ident "m") (Expr.literal (Literal.number "0"))))
            , Stmt.expr (Expr.assign (Expr.index (Expr.ident "m") (Expr.literal (Literal.number "0"))) AssignOp.assign
                (Expr.binary BinaryOp.add (Expr.ident "before") (Expr.literal (Literal.number "100"))))
            , Stmt.returnValues (some
                (Expr.binary BinaryOp.add
                  (Expr.binary BinaryOp.mul (Expr.ident "before") (Expr.literal (Literal.number "1000")))
                  (Expr.ident "k"))) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedStorageReadWrite"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "r", ty := some (Ty.uint 256), location := none }]
                (some (Expr.call (Expr.ident "bumpStorageRef")
                  [ Arg.positional (Expr.member (Expr.call (Expr.ident "getOuterRef") []) "sub")
                  , Arg.positional (Expr.call (Expr.ident "mutateOuterSub") []) ]))
            , Stmt.returnValues (some (Expr.tuple
                [ TupleItem.value (Expr.ident "r")
                , TupleItem.value (Expr.member (Expr.member (Expr.ident "outer") "sub") "val") ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedStorageWithMap"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "r", ty := some (Ty.uint 256), location := none }]
                (some (Expr.call (Expr.ident "bumpBoxWithMapRef")
                  [ Arg.positional (Expr.member (Expr.call (Expr.ident "getOuterRef") []) "subMap")
                  , Arg.positional (Expr.call (Expr.ident "mutateOuterSubMap") []) ]))
            , Stmt.returnValues (some (Expr.tuple
                [ TupleItem.value (Expr.ident "r")
                , TupleItem.value (Expr.index (Expr.member (Expr.member (Expr.ident "outer") "subMap") "items") (Expr.literal (Literal.number "0"))) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedMapping"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }, { name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "r", ty := some (Ty.uint 256), location := none }]
                (some (Expr.call (Expr.ident "bumpMapRef")
                  [ Arg.positional (Expr.member (Expr.call (Expr.ident "getOuterRef") []) "mp")
                  , Arg.positional (Expr.call (Expr.ident "mutateOuterMap") []) ]))
            , Stmt.returnValues (some (Expr.tuple
                [ TupleItem.value (Expr.ident "r")
                , TupleItem.value (Expr.index (Expr.member (Expr.ident "outer") "mp") (Expr.literal (Literal.number "0"))) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedStorageToMemory"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "useMemRef")
                  [ Arg.positional (Expr.member (Expr.call (Expr.ident "getOuterRef") []) "sub")
                  , Arg.positional (Expr.call (Expr.ident "mutateOuterSub") []) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedMemoryAlias"
          visibility := some Visibility.external_
          mutability := StateMutability.pure
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.varDecl [{ name := some "m", ty := Ty.user ({ segments := ["MemOuter"] }), location := some DataLocation.memory }]
                (some (Expr.call (Expr.typeName (Ty.user ({ segments := ["MemOuter"] })))
                  [ Arg.positional (Expr.call (Expr.typeName (Ty.user ({ segments := ["Box"] })))
                      [Arg.positional (Expr.literal (Literal.number "10"))]) ]))
            , Stmt.returnValues (some
                (Expr.call (Expr.ident "useMemRef")
                  [ Arg.positional (Expr.member (Expr.call (Expr.ident "idMemOuter") [Arg.positional (Expr.ident "m")]) "sub")
                  , Arg.positional (Expr.call (Expr.ident "mutateMemOuter") [Arg.positional (Expr.ident "m")]) ])) ]) }
    , ContractItem.function
        { kind := FunctionKind.function
          name := some "testCallNestedScalarField"
          visibility := some Visibility.external_
          mutability := StateMutability.nonpayable
          params := []
          returns := [{ name := none, ty := Ty.uint 256, location := none }]
          virtual := false
          override? := none
          modifiers := []
          body := some (Stmt.block
            [ Stmt.returnValues (some
                (Expr.call (Expr.ident "pack")
                  [ Arg.positional (Expr.member (Expr.member (Expr.call (Expr.ident "getOuterRef") []) "sub") "val")
                  , Arg.positional (Expr.call (Expr.ident "mutateOuterSub") []) ])) ]) }
    ] }

def importedSourceUnit : SourceUnit :=
  { items := [SourceItem.pragma "solidity" "^0.8.30", SourceItem.contract importedContractDecl0] }

def importedContractAccepted : Bool :=
  TypeCheck.Result.isOk (TypeCheck.TypecheckedInput.checkedSourceUnit importedSourceUnit)

end AnfArgHoistEvalOrderPinned
end SolcAstImport
end Solidity
end SolidCore

namespace SolidCore.Solidity.Witness.AnfArgHoistEvalOrder
open SolidCore.Solidity
open SolidCore.Solidity.Executable
open SolidCore.Solidity.TypeCheck
open SolidCore.Solidity.Source

private def targetProg : Except TypeError CheckedProgram :=
  CheckedProgram.fromSource SolidCore.Solidity.SolcAstImport.AnfArgHoistEvalOrderPinned.importedSourceUnit

private def runTarget (initVal : Nat) (fnName : String) : Except TypeError TypeCheck.CoreCallResult := do
  let p ← targetProg
  let ctorRes ← CheckedProgram.constructContractFrom 256 p "AnfArgHoistTarget" State.empty 0 0 [Value.word initVal]
  match ctorRes with
  | CallResult.returned st _ =>
      CheckedProgram.callContract 256 p "AnfArgHoistTarget" (CallTarget.name fnName) st []
  | other => Except.ok other

private def isWord (expected : Nat) : Except TypeError TypeCheck.CoreCallResult -> Bool
  | .ok (CallResult.returned _ [Value.word w]) => w == expected
  | _ => false

private def isWordPair (a b : Nat) : Except TypeError TypeCheck.CoreCallResult -> Bool
  | .ok (CallResult.returned _ [Value.word w1, Value.word w2]) => w1 == a && w2 == b
  | _ => false

private def isPanic (code : Nat) : Except TypeError TypeCheck.CoreCallResult -> Bool
  | .ok (CallResult.reverted _ (RevertData.panic c)) => c == code
  | _ => false

private def isCustom (name : String) (arg : Nat) : Except TypeError TypeCheck.CoreCallResult -> Bool
  | .ok (CallResult.reverted _ (RevertData.custom n [Value.word w])) => n == name && w == arg
  | _ => false

private def freshTempHasNoRedundantAlias : Bool :=
  match targetProg with
  | .ok p =>
      match CheckedProgram.contract p "AnfArgHoistTarget" with
      | .ok cc =>
          match cc.core.functions.find? (fun f => f.name == "testFreshValueTempNoAlias") with
          | some fn =>
              let s := reprStr fn.body
              (s.splitOn "Stmt.varDecl (SolidCore.Solidity.Source.Ty.uint256) \"_sol_hoist_2\" (some (SolidCore.Solidity.Source.Expr.var \"_sol_hoist_0\"))").length == 1
          | none => false
      | .error _ => false
  | .error _ => false

#guard SolidCore.Solidity.SolcAstImport.AnfArgHoistEvalOrderPinned.importedContractAccepted
#guard isPanic 17 (runTarget (2 ^ 256 - 1) "testEvalOrderOverflow")
#guard isCustom "SecondArgReverted" 42 (runTarget 5 "testEvalOrderOverflow")
#guard isWord 10099 (runTarget 10 "testFreshValueTempNoAlias")
#guard freshTempHasNoRedundantAlias
#guard isWord 10099 (runTarget 10 "testUserLocalClobber")
#guard isWord 10099 (runTarget 10 "testUserHoistNameCollision")
#guard isWord 10099 (runTarget 10 "testStorageClobber")
#guard isWord 10001 (runTarget 10 "testStorageFieldClobber")
#guard isWord 77001 (runTarget 10 "testStorageRefAlias")
#guard isWord 77001 (runTarget 10 "testStorageRefCallAlias")
#guard isWord 55001 (runTarget 10 "testMemoryRefAlias")
#guard isWordPair 77001 177 (runTarget 10 "testCallNestedStorageReadWrite")
#guard isWordPair 88001 188 (runTarget 10 "testCallNestedStorageWithMap")
#guard isWordPair 77001 177 (runTarget 10 "testCallNestedMapping")
#guard isWord 77001 (runTarget 10 "testCallNestedStorageToMemory")
#guard isWord 55001 (runTarget 10 "testCallNestedMemoryAlias")
#guard isWord 10001 (runTarget 10 "testCallNestedScalarField")

-- Kernel-checked unit theorems for the fail-closed predicate helpers.
private theorem scalarValue_uint256 :
    Ty.isAnfScalarValue (Ty.uint 256) = true := rfl

private theorem scalarValue_address :
    Ty.isAnfScalarValue (Ty.address false) = true := rfl

private theorem scalarValue_rejects_struct :
    Ty.isAnfScalarValue (Ty.struct { segments := ["Box"] } [Ty.uint 256]) = false := rfl

private theorem scalarValue_rejects_array :
    Ty.isAnfScalarValue (Ty.array (Ty.uint 256) none) = false := rfl

private theorem scalarValue_rejects_mapping :
    Ty.isAnfScalarValue (Ty.mapping (Ty.uint 256) (Ty.uint 256)) = false := rfl

private theorem scalarValue_rejects_bytes :
    Ty.isAnfScalarValue Ty.bytes = false := rfl

private theorem scalarValue_rejects_user :
    Ty.isAnfScalarValue (Ty.user { segments := ["Iface"] }) = false := rfl

private theorem argEnvFallback_accepts_uint256 :
    Ty.anfArgEnvFallback? (Ty.uint 256) = some (Ty.uint 256) := rfl

private theorem argEnvFallback_rejects_struct :
    Ty.anfArgEnvFallback? (Ty.struct { segments := ["Box"] } [Ty.uint 256]) = none := rfl

private theorem argEnvFallback_rejects_mapping :
    Ty.anfArgEnvFallback? (Ty.mapping (Ty.uint 256) (Ty.uint 256)) = none := rfl

private theorem argEnvFallback_rejects_array :
    Ty.anfArgEnvFallback? (Ty.array (Ty.uint 256) none) = none := rfl

private theorem argEnvFallback_rejects_user :
    Ty.anfArgEnvFallback? (Ty.user { segments := ["Iface"] }) = none := rfl

private theorem freshRange_accepts_in_bounds :
    isFreshAnfNameInRange 0 1 "_sol_hoist_0" = true := rfl

private theorem freshRange_rejects_below :
    isFreshAnfNameInRange 1 2 "_sol_hoist_0" = false := rfl

private theorem freshRange_rejects_empty :
    isFreshAnfNameInRange 0 0 "_sol_hoist_0" = false := rfl

private theorem declaresFresh_rejects_storage_location :
    Stmts.declaresFreshAnfValueTemp "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.varDecl
        [{ name := some "_sol_hoist_0", ty := some (Ty.uint 256), location := some DataLocation.storage }]
        none] = false := rfl

private theorem declaresFresh_rejects_memory_location :
    Stmts.declaresFreshAnfValueTemp "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.varDecl
        [{ name := some "_sol_hoist_0", ty := some (Ty.uint 256), location := some DataLocation.memory }]
        none] = false := rfl

private theorem mayTouch_catches_assign :
    Stmts.mayTouchIdent "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.expr
        (SolidCore.Solidity.Expr.assign
          (SolidCore.Solidity.Expr.ident "_sol_hoist_0")
          AssignOp.assign
          (SolidCore.Solidity.Expr.literal (Literal.number "99")))] = true := rfl

private theorem mayTouch_catches_redecl :
    Stmts.mayTouchIdent "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.varDecl
        [{ name := some "_sol_hoist_0", ty := some (Ty.uint 256), location := none }]
        none] = true := rfl

private theorem mayTouch_fails_closed_on_inlineAssembly :
    Stmts.mayTouchIdent "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.inlineAssembly "{ let x := 1 }"] = true := rfl

private theorem mayTouch_allows_disjoint_temp :
    Stmts.mayTouchIdent "_sol_hoist_0"
      [SolidCore.Solidity.Stmt.varDecl
        [{ name := some "_sol_hoist_1", ty := some (Ty.uint 256), location := none }]
        (some (SolidCore.Solidity.Expr.literal (Literal.number "1")))] = false := rfl

end SolidCore.Solidity.Witness.AnfArgHoistEvalOrder
