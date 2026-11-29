"""Inline-assembly idiom registry (docs/assembly-idioms.md): accepted forms and
near misses. Needs the pinned solc 0.8.35 (``SOLC`` or the svm default path);
no Lean build required.

Every near miss below is a program pinned solc ACCEPTS. The importer must
reject it with exactly the message it gives today for any inline assembly
(computed here from the raw, un-rewritten solc AST), and the contest gate must
still flag it as out of scope (X-ASM).
"""
import importlib.util
import os
from pathlib import Path
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

SOLC = os.environ.get(
    'SOLC', str(Path.home() / '.local/share/svm/0.8.35/solc-0.8.35'))
pytestmark = pytest.mark.skipif(
    not Path(SOLC).exists(), reason='pinned solc 0.8.35 not available')


def load(name):
    spec = importlib.util.spec_from_file_location(name, ROOT / 'scripts' / (name + '.py'))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


IMPORTER = load('solc_ast_to_lean_source')

LOCATION = '0x183a6125c38840424c4a85fa12bab2ab606c4b6d0e7cc73c0c06ba5300eab500'


def unit(getter: str) -> str:
    return f'''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;
contract Probe {{
    struct S {{ uint256 a; mapping(uint256 => uint256) m; }}
    bytes32 private constant LOC = {LOCATION};
    uint256 private constant LOC_UINT = 7;
    bytes4 private constant SHORT = 0x12345678;
    uint256 private plain;
    {getter}
    function read() external returns (uint256) {{ return _get().a; }}
}}
'''


def getter(asm: str, header: str = 'private pure returns (S storage $)') -> str:
    return f'function _get() {header} {{ {asm} }}'


ACCEPTED = {
    'named-constant': getter('assembly { $.slot := LOC }'),
    'uint-constant': getter('assembly { $.slot := LOC_UINT }'),
    'hex-literal': getter(f'assembly {{ $.slot := {LOCATION} }}'),
    'decimal-literal': getter('assembly { $.slot := 12345 }'),
    'memory-safe-flag': getter('assembly ("memory-safe") { $.slot := LOC }'),
    'memory-safe-natspec': getter(
        '/// @solidity memory-safe-assembly\n        assembly { $.slot := LOC }'),
    'renamed-return': getter('assembly { store.slot := LOC }',
                             'internal view returns (S storage store)'),
}

NEAR_MISSES = {
    'offset-read': getter('assembly { $.slot := LOC let o := $.offset }'),
    'non-constant-expression': getter('assembly { $.slot := add(LOC, 1) }'),
    'extra-statement': getter('assembly { $.slot := LOC let y := 1 }'),
    'sstore-in-block': getter('assembly { $.slot := LOC sstore(0, 1) }',
                              'private returns (S storage $)'),
    'narrow-bytes-constant': getter('assembly { $.slot := SHORT }'),
    'string-literal': getter('assembly { $.slot := "ab" }'),
    'statement-after-block': getter('assembly { $.slot := LOC } $.a;',
                                    'private view returns (S storage $)'),
    'other-local-target': getter(
        'S storage p; assembly { p.slot := LOC } $ = p;',
        'private pure returns (S storage $)'),
    'two-returns': (
        'function _get() private view returns (S storage $) { ($, ) = _two(); }\n'
        '    function _two() private pure returns (S storage $, uint256 extra) '
        '{ assembly { $.slot := LOC } }'),
}

# ONE unmatched block next to a matched getter: the matched block is rewritten,
# the other still fails the whole unit, with today's reason; the listed Yul node
# kinds are those of the unmatched block only.
MIXED = (
    'function _get() private returns (S storage $) { $ = _s(); '
    'assembly { sstore(0, 1) } }\n'
    '    function _s() private pure returns (S storage $) '
    '{ assembly { $.slot := LOC } }')
MIXED_MESSAGE = (
    'excluded Solidity AST nodes present: '
    'InlineAssembly (inline assembly/Yul is intentionally out of scope); '
    'YulBlock (Yul AST nodes are intentionally out of scope); '
    'YulExpressionStatement (Yul AST nodes are intentionally out of scope); '
    'YulFunctionCall (Yul AST nodes are intentionally out of scope); '
    'YulIdentifier (Yul AST nodes are intentionally out of scope); '
    'YulLiteral (Yul AST nodes are intentionally out of scope)')


def write(tmp_path: Path, name: str, getter_src: str) -> Path:
    path = tmp_path / f'{name}.sol'
    path.write_text(unit(getter_src))
    return path


def raw_exclusion_message(path: Path) -> str:
    """The importer's failure on the RAW solc AST (no idiom rewriting)."""
    request = IMPORTER.standard_json_input(path)
    output = IMPORTER._compile_solc_request(SOLC, request)
    ast = output['sources'][IMPORTER.source_key(path)]['ast']
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.guard_no_unsupported_nodes(ast)
    return str(exc.value)


@pytest.mark.parametrize('name', sorted(ACCEPTED))
def test_registry_accepts_canonical_forms(tmp_path, name):
    path = write(tmp_path, name, ACCEPTED[name])
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count('Stmt.asmIdiom (AsmIdiom.storageSlotBind') == 1
    assert 'InlineAssembly' not in str(ast)
    coverage = IMPORTER.frontend_coverage(ast)
    assert coverage['excluded'] == {}


@pytest.mark.parametrize('name', sorted(NEAR_MISSES))
def test_near_misses_keep_todays_rejection(tmp_path, name):
    path = write(tmp_path, name, NEAR_MISSES[name])
    expected = raw_exclusion_message(path)
    assert expected.startswith('excluded Solidity AST nodes present: InlineAssembly '
                               '(inline assembly/Yul is intentionally out of scope)')
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected


@pytest.mark.parametrize('name', sorted(NEAR_MISSES))
def test_contest_gate_still_excludes_near_misses(tmp_path, name):
    from contest import reject_gate as gate
    from contest import exclusion_register as reg
    path = write(tmp_path, name, NEAR_MISSES[name])
    _source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    entry = reg.entry_by_id('X-ASM')
    src = gate.SourceAst(source=str(path), ast=ast)
    assert gate.detect_inline_assembly(entry, src)


def test_contest_gate_does_not_flag_matched_idiom(tmp_path):
    from contest import reject_gate as gate
    from contest import exclusion_register as reg
    path = write(tmp_path, 'matched', ACCEPTED['named-constant'])
    _source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    entry = reg.entry_by_id('X-ASM')
    src = gate.SourceAst(source=str(path), ast=ast)
    assert gate.detect_inline_assembly(entry, src) == []
    # Replaying a submission under a pre-1.7.0 register keeps it out of scope.
    assert gate.detect_inline_assembly(entry, src, at_version='1.6.0')


def test_mixed_unit_rejects_only_the_unmatched_block(tmp_path):
    path = write(tmp_path, 'mixed', MIXED)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    assert sum(1 for t in IMPORTER.iter_node_types(ast) if t == 'AssemblyIdiom') == 1
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == MIXED_MESSAGE


def test_offset_assignment_is_a_solc_rejection(tmp_path):
    """Assigning `.offset` never reaches the importer: solc rejects it
    ("Only .slot can be assigned to.")."""
    path = write(tmp_path, 'offset', getter('assembly { $.offset := 0 }'))
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.run_solc_ast(SOLC, path)
    assert 'Only .slot can be assigned to.' in str(exc.value)


# --- memory-free Yul (`pureYul`) ---------------------------------------------

def pure_unit(body: str, params: str = 'uint256 a, uint256 b',
              returns: str = 'uint256 r', mutability: str = 'pure') -> str:
    return f'''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;
contract Probe {{
    uint256 private stored;
    uint256 private constant K = 7;
    function f({params}) external {mutability} returns ({returns}) {{
        {body}
    }}
}}
'''


PURE_ACCEPTED = {
    'to-uint': ('assembly ("memory-safe") { r := iszero(iszero(c)) }', 'bool c'),
    'mul512': ('assembly { let mm := mulmod(a, b, not(0)) r := sub(sub(mm, mul(a, b)), lt(mm, mul(a, b))) }',),
    'if-and-scopes': ('assembly { let t := 1 if gt(a, b) { let u := 2 t := add(t, u) } { let u := 3 t := mul(t, u) } r := t }',),
    'bool-target': ('assembly { ok := or(eq(div(a, b), 1), iszero(b)) }', 'uint256 a, uint256 b', 'bool ok'),
    'int-target': ('assembly { r := not(a) }', 'uint256 a', 'int256 r'),
    'bytes32-target': ('assembly { r := shl(8, a) }', 'uint256 a', 'bytes32 r'),
    'narrow-reads': ('assembly { r := add(add(x, y), add(z, add(v, c))) }',
                     'uint8 x, int16 y, address z, bytes4 v, bool c'),
    'local-variable': ('uint256 t = a; assembly { t := add(t, b) } r = t;',),
    'let-without-value': ('assembly { let v r := add(v, a) }',),
    'in-unchecked': ('unchecked { assembly { r := sub(a, b) } }',),
}

PURE_NEAR_MISSES = {
    'mload': 'assembly { r := mload(0x40) }',
    'sstore': ('assembly { sstore(0, a) }', 'uint256 a, uint256 b', 'uint256 r', ''),
    'expression-statement': 'assembly { pop(add(a, b)) }',
    'for-loop': 'assembly { for { let i := 0 } lt(i, a) { i := add(i, 1) } { r := add(r, b) } }',
    'switch': 'assembly { switch a case 0 { r := 1 } default { r := 2 } }',
    'yul-function': 'assembly { function g(x) -> y { y := x } r := g(a) }',
    'unsupported-builtin': 'assembly { r := exp(a, b) }',
    'signed-builtin': 'assembly { r := sar(a, b) }',
    'environment-read': ('assembly { r := caller() }', 'uint256 a, uint256 b', 'uint256 r', 'view'),
    'narrow-target': ('assembly { r := add(a, b) }', 'uint256 a, uint256 b', 'uint8 r'),
    'address-target': ('assembly { r := a }', 'uint256 a, uint256 b', 'address r'),
    'bool-target-not-boolean': ('assembly { r := add(a, b) }', 'uint256 a, uint256 b', 'bool r'),
    'multi-variable-let': 'assembly { let x, y r := add(a, y) }',
    'state-variable-slot': ('assembly { r := sload(stored.slot) }', 'uint256 a, uint256 b', 'uint256 r', 'view'),
    'constant-reference': 'assembly { r := add(a, K) }',
    'string-literal': 'assembly { r := "ab" }',
}


def _pure_args(spec):
    if isinstance(spec, str):
        return (spec,)
    return spec


@pytest.mark.parametrize('name', sorted(PURE_ACCEPTED))
def test_pure_yul_accepts(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(pure_unit(*PURE_ACCEPTED[name]))
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count('Stmt.asmIdiom (AsmIdiom.pureYul') == 1
    assert IMPORTER.frontend_coverage(ast)['excluded'] == {}


@pytest.mark.parametrize('name', sorted(PURE_NEAR_MISSES))
def test_pure_yul_near_misses_keep_todays_rejection(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(pure_unit(*_pure_args(PURE_NEAR_MISSES[name])))
    expected = raw_exclusion_message(path)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected
    from contest import reject_gate as gate
    from contest import exclusion_register as reg
    src = gate.SourceAst(source=str(path), ast=ast)
    assert gate.detect_inline_assembly(reg.entry_by_id('X-ASM'), src)


# --- ERC-7201 getter with the slot in a variable (`storageSlotBindVar`) --------

# `parameter-slot` was a near miss of `storageSlotBind`; it is the accepted
# parameter form of `storageSlotBindVar` (OpenZeppelin `StorageSlot`).
SLOT_VAR_ACCEPTED = {
    'parameter-slot': (
        'function _get() private view returns (S storage $) { $ = _at(plain); }\n'
        '    function _at(uint256 p) private pure returns (S storage $) '
        '{ assembly { $.slot := p } }'),
    'local-slot': (
        'function _loc() internal pure virtual returns (bytes32) { return LOC; }\n'
        '    function _get() private pure returns (S storage $) '
        '{ bytes32 slot = _loc(); assembly { $.slot := slot } }'),
    'memory-safe-parameter': (
        'function _get() private view returns (S storage $) { $ = _at(LOC); }\n'
        '    function _at(bytes32 slot) private pure returns (S storage r) '
        '{ assembly ("memory-safe") { r.slot := slot } }'),
}

SLOT_VAR_NEAR_MISSES = {
    'narrow-local': (
        'function _get() private pure returns (S storage $) '
        '{ uint128 slot = 5; assembly { $.slot := slot } }'),
    'bytes4-local': (
        'function _get() private pure returns (S storage $) '
        '{ bytes4 slot = SHORT; assembly { $.slot := slot } }'),
    'computed-from-local': (
        'function _get() private pure returns (S storage $) '
        '{ bytes32 slot = LOC; assembly { $.slot := add(slot, 1) } }'),
    'block-not-last': (
        'function _get() private view returns (S storage $) '
        '{ bytes32 slot = LOC; assembly { $.slot := slot } $.a; }'),
    'local-target': (
        'function _get() private pure returns (S storage $) '
        '{ bytes32 slot = LOC; S storage p; assembly { p.slot := slot } $ = p; }'),
    'extra-yul': (
        'function _get() private pure returns (S storage $) '
        '{ bytes32 slot = LOC; assembly { $.slot := slot let y := 1 } }'),
}


@pytest.mark.parametrize('name', sorted(SLOT_VAR_ACCEPTED))
def test_slot_var_accepts(tmp_path, name):
    path = write(tmp_path, name, SLOT_VAR_ACCEPTED[name])
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count('Stmt.asmIdiom (AsmIdiom.storageSlotBindVar') == 1
    assert IMPORTER.frontend_coverage(ast)['excluded'] == {}


@pytest.mark.parametrize('name', sorted(SLOT_VAR_NEAR_MISSES))
def test_slot_var_near_misses_keep_todays_rejection(tmp_path, name):
    path = write(tmp_path, name, SLOT_VAR_NEAR_MISSES[name])
    expected = raw_exclusion_message(path)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected


# --- template idioms (OpenZeppelin blocks matched exactly) -------------------

def lib_unit(body: str) -> str:
    return f'''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;
interface IToken {{ function transfer(address, uint256) external returns (bool); }}
contract Probe {{
{body}
}}
'''


PANIC = ('function panic(uint256 code) internal pure {{ assembly ("memory-safe") {{ '
         'mstore(0x00, {sel}) mstore(0x20, code) revert(0x1c, {len}) }} }}\n'
         'function run(uint256 c) external pure {{ panic(c); }}')
SAFE = ('function _safe(IToken token, address to, uint256 value, bool bubble) private returns (bool success) {{\n'
        '  bytes4 selector = IToken.transfer.selector;\n'
        '  assembly ("memory-safe") {{\n'
        '    let fmp := mload(0x40) mstore(0x00, selector) mstore(0x04, and(to, shr(96, not(0)))) mstore(0x24, value)\n'
        '    success := call({gas}, token, 0, 0x00, 0x44, 0x00, 0x20)\n'
        '    if iszero(and(success, eq(mload(0x00), 1))) {{\n'
        '      if and(iszero(success), bubble) {{ returndatacopy(fmp, 0x00, returndatasize()) revert(fmp, returndatasize()) }}\n'
        '      success := and(success, and(iszero(returndatasize()), gt(extcodesize(token), 0)))\n'
        '    }}\n'
        '    mstore(0x40, fmp) {extra}\n'
        '  }}\n'
        '}}\n'
        'function run(IToken t, address to) external returns (bool) {{ return _safe(t, to, 1, true); }}')
CANCALL = ('function q(address a, bytes memory data) internal view returns (bool immediate, uint32 delay) {{\n'
           '  assembly ("memory-safe") {{ mstore(0x00, 0x00) mstore(0x20, 0x00)\n'
           '    if staticcall(gas(), a, add(data, 0x20), mload(data), 0x00, {out}) {{\n'
           '      immediate := mload(0x00) delay := mload(0x20) delay := mul(delay, iszero(shr(32, delay))) }} }}\n'
           '}}\n'
           'function run(address a) external view returns (bool, uint32) {{ return q(a, hex"01"); }}')
VALUES = ('function vals(bytes32[] memory store) internal pure returns (address[] memory) {{\n'
          '  address[] memory result;\n'
          '  assembly ("memory-safe") {{ result := store }}\n'
          '  {tail}\n'
          '}}\n'
          'function run(bytes32[] memory s) external pure returns (address[] memory) {{ return vals(s); }}')

DECIMALS = ('function dec(IToken token) internal view returns (bool success, uint8 decimals) {{\n'
            '  bytes4 selector = 0x313ce567;\n'
            '  assembly ("memory-safe") {{ mstore(0x00, selector)\n'
            '    success := staticcall(gas(), token, 0x00, 4, 0x00, 0x20)\n'
            '    success := and(and(success, gt(returndatasize(), {min})), lt(mload(0x00), 0x100))\n'
            '    decimals := mul(success, mload(0x00)) }}\n'
            '}}\n'
            'function run(IToken t) external view returns (bool, uint8) {{ return dec(t); }}')
TYPED = ('function th(bytes32 d, bytes32 s) internal pure returns (bytes32 digest) {{\n'
         '  assembly ("memory-safe") {{ let ptr := mload(0x40) mstore(ptr, {prefix})\n'
         '    mstore(add(ptr, 0x02), d) mstore(add(ptr, 0x22), s) digest := keccak256(ptr, 0x42) }}\n'
         '}}\n'
         'function run(bytes32 d, bytes32 s) external pure returns (bytes32) {{ return th(d, s); }}')

TEMPLATE_ACCEPTED = {
    'decimals': (DECIMALS.format(min='0x1f'), 'staticcallUint8'),
    'typed-data-hash': (TYPED.format(prefix='hex"19_01"'), 'typedDataHash'),
    'panic': (PANIC.format(sel='0x4e487b71', len='0x24'), 'panicRevert'),
    'optional-return': (SAFE.format(gas='gas()', extra=''), 'optionalReturnCall'),
    'staticcall-two-words': (CANCALL.format(out='0x40'), 'staticcallBoolUint32'),
    'values': (VALUES.format(tail='return result;'), 'memoryArrayRetype'),
}

TEMPLATE_NEAR_MISSES = {
    'decimals-other-bound': DECIMALS.format(min='0x1e'),
    'typed-data-other-prefix': TYPED.format(prefix='hex"19_00"'),
    'panic-other-selector': PANIC.format(sel='0x08c379a0', len='0x24'),
    'panic-short-revert': PANIC.format(sel='0x4e487b71', len='0x20'),
    'optional-return-fixed-gas': SAFE.format(gas='5000', extra=''),
    'optional-return-extra-store': SAFE.format(gas='gas()', extra='mstore(0x60, 0)'),
    'staticcall-one-word-output': CANCALL.format(out='0x20'),
    'values-used-after': VALUES.format(tail='store[0] = bytes32(0); return result;'),
}


@pytest.mark.parametrize('name', sorted(TEMPLATE_ACCEPTED))
def test_template_idioms_accept(tmp_path, name):
    body, idiom = TEMPLATE_ACCEPTED[name]
    path = tmp_path / f'{name}.sol'
    path.write_text(lib_unit(body))
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count(f'Stmt.asmIdiom (AsmIdiom.{idiom}') == 1
    assert IMPORTER.frontend_coverage(ast)['excluded'] == {}


@pytest.mark.parametrize('name', sorted(TEMPLATE_NEAR_MISSES))
def test_template_near_misses_keep_todays_rejection(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(lib_unit(TEMPLATE_NEAR_MISSES[name]))
    expected = raw_exclusion_message(path)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected
    from contest import reject_gate as gate
    from contest import exclusion_register as reg
    src = gate.SourceAst(source=str(path), ast=ast)
    assert gate.detect_inline_assembly(reg.entry_by_id('X-ASM'), src)


# --- transient storage (`transientYul`) and returndata (`LowLevelCall`) --------

TRANSIENT_ACCEPTED = {
    'offset-store': ('bytes32 base = LOC; assembly { tstore(add(base, a), b) }', 'uint256 a, uint256 b', 'uint256 r', ''),
    'offset-load': ('bytes32 base = LOC; assembly { r := tload(add(base, a)) }', 'uint256 a, uint256 b', 'uint256 r', 'view'),
    'bool-load': ('assembly { r := tload(a) }', 'uint256 a, uint256 b', 'bool r', 'view'),
    'address-load': ('assembly { r := tload(a) }', 'uint256 a, uint256 b', 'address r', 'view'),
    'udvt-slot': ('assembly { tstore(s, b) }', 'Slot s, uint256 b', 'uint256 r', ''),
}
TRANSIENT_NEAR_MISSES = {
    'tload-in-expression': ('assembly { r := add(tload(a), 1) }', 'uint256 a, uint256 b', 'uint256 r', 'view'),
    'tstore-three-args': ('assembly { tstore(a, b) sstore(a, b) }', 'uint256 a, uint256 b', 'uint256 r', ''),
    'narrow-load': ('assembly { r := tload(a) }', 'uint256 a, uint256 b', 'uint8 r', 'view'),
    'tload-into-yul-local': ('assembly { let x := tload(a) r := x }', 'uint256 a, uint256 b', 'uint256 r', 'view'),
}


def transient_unit(body, params, returns, mutability):
    return pure_unit(body, params, returns, mutability).replace(
        'contract Probe {', 'type Slot is bytes32;\ncontract Probe {\n    bytes32 private constant LOC = bytes32(uint256(5));')


@pytest.mark.parametrize('name', sorted(TRANSIENT_ACCEPTED))
def test_transient_yul_accepts(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(transient_unit(*TRANSIENT_ACCEPTED[name]))
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count('Stmt.asmIdiom (AsmIdiom.transientYul') == 1


@pytest.mark.parametrize('name', sorted(TRANSIENT_NEAR_MISSES))
def test_transient_yul_near_misses_keep_todays_rejection(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(transient_unit(*TRANSIENT_NEAR_MISSES[name]))
    expected = raw_exclusion_message(path)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected


LLC = {
    'call': ('function c(address t, uint256 v, bytes memory d) internal returns (bool s) '
             '{{ assembly ("memory-safe") {{ s := call(gas(), t, v, add(d, 0x20), mload(d), 0x00, {out}) }} }}\n'
             'function run(address t) external returns (bool) {{ return c(t, 0, hex"01"); }}'),
    'size': ('function z() internal view returns (uint256 n) {{ assembly ("memory-safe") {{ n := {expr} }} }}\n'
             'function run() external view returns (uint256) {{ return z(); }}'),
    'bubble': ('function b() internal pure {{ assembly ("memory-safe") {{ let p := mload(0x40) '
               'returndatacopy(p, 0x00, returndatasize()) revert(p, {len}) }} }}\n'
               'function run() external pure {{ b(); }}'),
    'bubble-bytes': ('function b(bytes memory r) internal pure {{ assembly ("memory-safe") {{ revert(add(r, 0x20), {len}) }} }}\n'
                     'function run() external pure {{ b(hex"01"); }}'),
}
LLC_ACCEPTED = {
    'call-no-output': (LLC['call'].format(out='0x00'), 'callNoOutput'),
    'returndatasize': (LLC['size'].format(expr='returndatasize()'), 'returnDataSize'),
    'bubble-returndata': (LLC['bubble'].format(len='returndatasize()'), 'bubbleReturnData'),
    'bubble-bytes': (LLC['bubble-bytes'].format(len='mload(r)'), 'revertBytes'),
}
LLC_NEAR_MISSES = {
    'call-with-output': LLC['call'].format(out='0x20'),
    'size-plus-one': LLC['size'].format(expr='add(returndatasize(), 1)'),
    'bubble-fixed-length': LLC['bubble'].format(len='0x20'),
    'bubble-bytes-fixed-length': LLC['bubble-bytes'].format(len='0x20'),
}


@pytest.mark.parametrize('name', sorted(LLC_ACCEPTED))
def test_low_level_call_idioms_accept(tmp_path, name):
    body, idiom = LLC_ACCEPTED[name]
    path = tmp_path / f'{name}.sol'
    path.write_text(lib_unit(body))
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    lean = IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert lean.count(f'Stmt.asmIdiom (AsmIdiom.{idiom}') == 1


@pytest.mark.parametrize('name', sorted(LLC_NEAR_MISSES))
def test_low_level_call_near_misses_keep_todays_rejection(tmp_path, name):
    path = tmp_path / f'{name}.sol'
    path.write_text(lib_unit(LLC_NEAR_MISSES[name]))
    expected = raw_exclusion_message(path)
    source_name, ast = IMPORTER.run_solc_ast(SOLC, path)
    with pytest.raises(IMPORTER.ImportError) as exc:
        IMPORTER.render_module(ast, source_name, 'Probe', 'Probe.Generated', True)
    assert str(exc.value) == expected
