"""Entry-point closure pruning in the importer (docs/entry-point-pruning.md):
`--prune-unreachable` keeps only what the selected contract can reach and
`--drop-function NAME` removes named public/external entry points first.
Needs the pinned solc 0.8.35 (``SOLC`` or the svm default path); no Lean
build required.
"""
import importlib.util
import os
from pathlib import Path
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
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

UNIT = '''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

library MathLib {
    function twice(uint256 x) internal pure returns (uint256) { return 2 * x; }
    function raw(uint256 x) internal pure returns (uint256 r) {
        assembly { r := add(x, 1) }
    }
}

library CallLib {
    function forward(address target, bytes memory data) internal returns (bytes memory out) {
        assembly { pop(call(gas(), target, 0, add(data, 32), mload(data), 0, 0)) }
        out = data;
    }
}

interface IVault { function deposit(uint256 amount) external returns (uint256); }

abstract contract Base {
    uint256 internal total;
    modifier counted() { total += 1; _; }
    function _hook(uint256 x) internal virtual returns (uint256) { return x; }
    function _onlyFromAdmin() internal pure returns (uint256) { return 7; }
}

contract Helper {
    function ping() external pure returns (uint256) { return 1; }
}

contract Vault is Base, IVault {
    using MathLib for uint256;

    function deposit(uint256 amount) external counted returns (uint256) {
        return _hook(amount.twice());
    }

    function _hook(uint256 x) internal override returns (uint256) {
        return super._hook(x) + total;
    }

    function admin(address target, bytes calldata data) external returns (uint256) {
        CallLib.forward(target, data);
        return _onlyFromAdmin();
    }
}
'''


def import_unit(tmp_path, *flags):
    path = tmp_path / 'Unit.sol'
    path.write_text(UNIT)
    return subprocess.run(
        [sys.executable, str(ROOT / 'scripts' / 'solc_ast_to_lean_source.py'), str(path),
         '--contract', 'Vault', '--solc', SOLC, *flags],
        cwd=ROOT, text=True, capture_output=True)


def pruned_names(tmp_path, drops=()):
    path = tmp_path / 'Unit.sol'
    path.write_text(UNIT)
    _name, ast = IMPORTER.run_solc_ast(SOLC, path)
    IMPORTER.prune_unreachable(ast, 'Vault', list(drops))
    names = {}
    for node in ast['nodes']:
        if node.get('nodeType') == 'ContractDefinition':
            names[node['name']] = sorted(
                m.get('name') for m in node['nodes']
                if m.get('nodeType') in ('FunctionDefinition', 'ModifierDefinition'))
    return names


def test_without_pruning_unreachable_assembly_rejects(tmp_path):
    result = import_unit(tmp_path)
    assert result.returncode == 1
    assert 'InlineAssembly' in result.stderr


def test_pruning_alone_keeps_every_entry_point(tmp_path):
    # `admin` is an entry point, so CallLib.forward (unmatched assembly) stays.
    names = pruned_names(tmp_path)
    assert names['CallLib'] == ['forward']
    result = import_unit(tmp_path, '--prune-unreachable')
    assert result.returncode == 1
    assert 'InlineAssembly' in result.stderr


def test_drop_removes_code_reachable_only_from_the_dropped_function(tmp_path):
    names = pruned_names(tmp_path, ['admin'])
    assert names == {
        # library: only the reached function survives
        'MathLib': ['twice'],
        # interface functions are always kept
        'IVault': ['deposit'],
        # base: the modifier, the virtual function reached through the
        # override's `super` call; `_onlyFromAdmin` was reachable only from
        # the dropped `admin`
        'Base': ['_hook', 'counted'],
        'Vault': ['_hook', 'deposit'],
    }
    # a library or contract nobody reaches any more is removed whole
    assert 'CallLib' not in names and 'Helper' not in names
    result = import_unit(tmp_path, '--prune-unreachable', '--drop-function', 'admin')
    assert result.returncode == 0, result.stderr
    assert 'MathLib' in result.stdout and '"raw"' not in result.stdout
    assert '"admin"' not in result.stdout and '"_onlyFromAdmin"' not in result.stdout


def test_virtual_dispatch_keeps_overrides(tmp_path):
    # Base._hook is reached directly (super) and Vault._hook as its override.
    names = pruned_names(tmp_path, ['admin'])
    assert '_hook' in names['Base'] and '_hook' in names['Vault']


def test_drop_requires_an_existing_entry_point(tmp_path):
    result = import_unit(tmp_path, '--prune-unreachable', '--drop-function', 'missing')
    assert result.returncode == 1
    assert "--drop-function 'missing'" in result.stderr
    result = import_unit(tmp_path, '--prune-unreachable', '--drop-function', '_hook')
    assert result.returncode == 1


def test_drop_requires_pruning(tmp_path):
    result = import_unit(tmp_path, '--drop-function', 'admin')
    assert result.returncode == 1
    assert '--drop-function requires --prune-unreachable' in result.stderr


def test_kept_declarations_render_as_without_pruning(tmp_path):
    """Pruning removes whole declarations and never rewrites a kept one: the
    rendering of every kept function is byte-identical to the unpruned one."""
    path = tmp_path / 'Unit.sol'
    path.write_text(UNIT.replace('assembly { r := add(x, 1) }', 'r = x + 1;')
                    .replace('assembly { pop(call(gas(), target, 0, add(data, 32), mload(data), 0, 0)) }',
                             '(bool ok, ) = target.call(data); ok;'))
    _name, full = IMPORTER.run_solc_ast(SOLC, path)
    _name, pruned = IMPORTER.run_solc_ast(SOLC, path)
    IMPORTER.prune_unreachable(pruned, 'Vault', ['admin'])

    def functions(ast):
        out = {}
        for node in ast['nodes']:
            if node.get('nodeType') == 'ContractDefinition':
                for m in node['nodes']:
                    if m.get('nodeType') == 'FunctionDefinition':
                        out[(node['name'], m['name'])] = IMPORTER.function_decl_from_node(m)
        return out

    kept = functions(pruned)
    everything = functions(full)
    assert kept and all(everything[key] == text for key, text in kept.items())


INTERFACE_UNIT = '''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

interface IGate {
    function open(uint256 id) external returns (uint256);
    function batch(bytes[] calldata calls) external;
}

library Raw {
    function run(address target) internal returns (bool ok) {
        assembly { ok := call(gas(), target, 0, 0, 0, 0, 0) }
    }
}

contract Gate is IGate {
    function open(uint256 id) external pure returns (uint256) { return id + 1; }
    function batch(bytes[] calldata calls) external {
        for (uint256 i = 0; i < calls.length; ++i) Raw.run(address(uint160(i)));
    }
    function batchSelector() external pure returns (bytes4) { return 0x12345678; }
}
'''


def test_drop_removes_the_interface_declarations_it_implements(tmp_path):
    """Dropping `batch` also drops `IGate.batch` (which only it implements),
    so the contract does not become abstract; `IGate.open` stays."""
    path = tmp_path / 'Gate.sol'
    path.write_text(INTERFACE_UNIT)
    _name, ast = IMPORTER.run_solc_ast(SOLC, path)
    IMPORTER.prune_unreachable(ast, 'Gate', ['batch'])
    names = {node['name']: sorted(m.get('name') for m in node['nodes']
                                  if m.get('nodeType') == 'FunctionDefinition')
             for node in ast['nodes'] if node.get('nodeType') == 'ContractDefinition'}
    assert names == {'IGate': ['open'], 'Gate': ['batchSelector', 'open']}


def test_drop_keeps_an_interface_declaration_still_referenced(tmp_path):
    path = tmp_path / 'Gate.sol'
    path.write_text(INTERFACE_UNIT.replace('return 0x12345678;', 'return IGate.batch.selector;'))
    _name, ast = IMPORTER.run_solc_ast(SOLC, path)
    IMPORTER.prune_unreachable(ast, 'Gate', ['batch'])
    iface = [node for node in ast['nodes'] if node.get('name') == 'IGate'][0]
    assert sorted(m['name'] for m in iface['nodes']) == ['batch', 'open']
