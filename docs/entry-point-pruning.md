# Entry-point closure pruning (importer option)

A flattened source (`forge flatten`) carries every library and base contract
its imports pull in. Most of that code is unreachable from the contract one
wants to model: proxy helpers, the unused half of a utility library,
contracts that only appear because a sibling imports them. When such code
contains inline assembly the importer rejects the whole unit, even though
the selected contract can never execute it.

`scripts/solc_ast_to_lean_source.py` therefore has two opt-in flags:

* `--prune-unreachable` keeps only the declarations reachable from the
  selected contract's entry points.
* `--drop-function NAME` (repeatable, requires `--prune-unreachable`) first
  removes the selected contract's public or external functions called `NAME`,
  so code reachable only from them goes too. It is meant for entry points a
  model deliberately leaves out of scope, for example an upgrade entry point
  that only performs a `delegatecall`. Naming a function that is not a
  public/external function of the contract's linearization is an error.

`scripts/lowering_diagnostic.py` forwards both flags. Without them nothing
changes: the whole source unit is imported and checked as before.

## What is kept

Pruning works on solc's analysed AST, by declaration ids, before rendering.

Roots, all in the selected contract's C3 linearization `L`:

* every function that is `public`, `external`, a constructor, `receive` or
  `fallback`, except the dropped ones;
* every state variable (with its initialiser), every base-constructor
  specifier, every `using` directive, and every file-level `using` directive.

Closure:

* every declaration a kept node references (`referencedDeclaration` of
  identifiers, member accesses, identifier paths and type names, and the
  operator function of a user-defined operator);
* for a kept function or modifier, every function or modifier it overrides
  (so `override` still resolves), and every override of it inside `L`
  (virtual dispatch);
* the contract or library declaring any kept declaration.

Removed:

* functions and modifiers of `L` and of libraries that are not kept;
* file-level functions that are not kept;
* whole contracts, libraries and interfaces that nothing kept references.

With `--drop-function`, the declarations a dropped function implements (its
`baseFunctions` closure) that have no body, such as an interface function
only it implements, are removed too, unless a kept node references them (for
example through `I.f.selector`). Otherwise the contract would no longer
implement its interfaces and would be rejected as abstract. Such an interface
then lacks the dropped function, so its `type(I).interfaceId` in the model
differs from solc's; a model that reads that value should not drop the
function.

Kept whole: interfaces (no bodies, apart from the case above), and any referenced contract outside `L`
that is not a library (with its bases). Such a contract's code may run (`new
C`) or define the ABI seen by an external call, so the importer does not
guess what part of it matters.

## Why this is sound

A declaration is either kept verbatim or removed whole. No body, signature or
expression is rewritten, so every kept function is rendered, typechecked,
lowered and executed exactly as without pruning
(`tests/test_entry_point_pruning.py` checks that the rendering of every kept
function is identical). Removed code cannot run: nothing kept refers to it,
and dynamic dispatch inside the contract only targets functions of `L` that
override a kept function, which are kept. External calls into the contract
itself go through its entry points, which are roots.

The reachability is a syntactic over-approximation. It keeps every override of
a reached virtual function and every function a reached body mentions, even
on dead branches. It never removes reachable code.

What pruning does change is the scope of the check: a removed declaration is
not typechecked by SolidCore (solc has already accepted it), and a dropped
entry point is absent from the model's ABI, so calling its selector hits the
fallback path as for any unknown selector. A model built with
`--drop-function` covers the remaining entry points only.

## Evidence

`tests/test_entry_point_pruning.py`, on a made-up unit with a library holding
an unmatched assembly block, an unused library, an interface, an abstract
base with a modifier and a virtual function called through `super`, and an
unrelated contract:

* without pruning the unit is rejected for its assembly;
* pruning alone keeps every entry point, so the assembly reached from one
  of them still rejects;
* dropping that entry point removes it, the library function only it reached
  (and the library, now unreferenced), and the base helper only it called,
  while the modifier, the virtual function and its override, the interface
  and the used library function stay;
* dropping a function also drops the interface declaration only it
  implements, but keeps it when a kept function still uses its selector;
* unknown or non-public `--drop-function` names and `--drop-function` without
  `--prune-unreachable` are errors;
* every kept function renders exactly as it does without pruning.
