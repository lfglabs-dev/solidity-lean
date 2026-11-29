"""`scripts/lowering_diagnostic.py` end to end (tests/README.md, "Locating a
lowering failure"): import, typecheck and lowering of one contract, run natively
through the `specHuntNative` plugin by default and in Lean's interpreter with
`--interpreted`. The failure search itself is pinned by the Lean witnesses
`SolidCore.Witness.LoweringDiagnostic` and
`SolidCore.Witness.LoweringDiagnosticSignature`. Needs the pinned solc 0.8.35
and a built tree (`lake build SolidCore`).
"""
import os
from pathlib import Path
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
SOLC = os.environ.get(
    'SOLC', str(Path.home() / '.local/share/svm/0.8.35/solc-0.8.35'))
BUILT = ROOT / '.lake/build/lib/lean/SolidCore/Solidity/Checked.olean'
pytestmark = [
    pytest.mark.skipif(not Path(SOLC).exists(), reason='pinned solc 0.8.35 not available'),
    pytest.mark.skipif(not BUILT.exists(), reason='SolidCore not built'),
]

UNIT = '''// SPDX-License-Identifier: MIT
pragma solidity 0.8.35;

contract Vault {
    uint256 public total;

    function _amount(uint256 x) internal pure returns (uint256) { return 2 * x; }

    function deposit(uint256 x) external {
        total += _amount(x);
    }
}
'''


def run(tmp_path, *flags):
    source = tmp_path / 'Vault.sol'
    source.write_text(UNIT)
    return subprocess.run(
        [sys.executable, str(ROOT / 'scripts' / 'lowering_diagnostic.py'), str(source),
         '--contract', 'Vault', '--solc', SOLC, *flags],
        cwd=ROOT, text=True, capture_output=True, timeout=1800)


def test_native_run_reports_every_stage(tmp_path):
    result = run(tmp_path)
    assert result.returncode == 0, result.stdout + result.stderr
    assert result.stdout.splitlines() == ['import: ok', 'typecheck: ok', 'lowering: ok']
    assert 'native plugin unavailable' not in result.stderr


def test_interpreted_run_agrees(tmp_path):
    result = run(tmp_path, '--interpreted')
    assert result.returncode == 0, result.stdout + result.stderr
    assert result.stdout.splitlines() == ['import: ok', 'typecheck: ok', 'lowering: ok']


def test_unknown_contract_fails(tmp_path):
    source = tmp_path / 'Vault.sol'
    source.write_text(UNIT)
    result = subprocess.run(
        [sys.executable, str(ROOT / 'scripts' / 'lowering_diagnostic.py'), str(source),
         '--contract', 'Ledger', '--solc', SOLC],
        cwd=ROOT, text=True, capture_output=True, timeout=1800)
    assert result.returncode == 1
