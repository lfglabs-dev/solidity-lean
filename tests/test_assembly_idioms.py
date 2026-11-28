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
    'parameter-slot': (
        'function _get() private view returns (S storage $) { $ = _at(plain); }\n'
        '    function _at(uint256 p) private pure returns (S storage $) '
        '{ assembly { $.slot := p } }'),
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
