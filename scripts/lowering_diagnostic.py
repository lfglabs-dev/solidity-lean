#!/usr/bin/env python3
"""Report whether one contract of a `.sol` file typechecks and lowers, and if
lowering fails, where.

    python3 scripts/lowering_diagnostic.py path/to/File.sol --contract Name \\
        [--solc ~/.local/share/svm/0.8.35/solc-0.8.35] \\
        [--prune-unreachable [--drop-function NAME ...]]

The file is imported with `scripts/solc_ast_to_lean_source.py` (exactly as the
Forge harness and the contest bridge import it) and run through the checked
entry point `CheckedProgram.fromSource` / `CheckedProgram.contract`. A lowering
failure carries the location found by
`SolidCore.Solidity.LoweringDiagnostic.locateFailure`: the contract, the
function or modifier, the statement path inside its body and the innermost
statement that does not lower, e.g.

    lowering fails in contract Vault, function pay, body statement 2 >
    then-branch: expression statement (call): Stmt.expr (Expr.call ...)

Prints one line per stage (`import`, `typecheck`, `lowering`) and exits 0 when
the contract lowers, 1 otherwise. Needs a built tree (`lake build
SolidCore.Solidity.Checked`).
"""
from __future__ import annotations

import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
NAMESPACE = "SolidCore.Solidity.SolcAstImport.LoweringDiagnosticInput"

LEAN_TAIL = """
open SolidCore.Solidity
open SolidCore.Solidity.TypeCheck

def oneLine (text : String) : String :=
  String.intercalate " " ((text.splitOn "\\n").map String.trimAscii |>.map toString)

def diagnosticProgram := CheckedProgram.fromSource {ns}.importedSourceUnit

#eval IO.println (match diagnosticProgram with
  | .ok _ => "typecheck: ok"
  | .error e => "typecheck: rejected: " ++ oneLine (reprStr e))

#eval IO.println (match (do
    let p ← diagnosticProgram
    CheckedProgram.contract p "{contract}") with
  | .ok _ => "lowering: ok"
  | .error (TypeError.unsupported message) => "lowering: failed: " ++ message
  | .error e => "lowering: failed: " ++ oneLine (reprStr e))
"""


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("source", type=Path)
    parser.add_argument("--contract", required=True)
    parser.add_argument("--solc", default=os.environ.get("SOLC", "solc"))
    parser.add_argument("--lake", default=os.environ.get("LAKE", "lake"))
    parser.add_argument("--timeout", type=int, default=1800)
    parser.add_argument("--prune-unreachable", action="store_true",
                        help="passed to the importer (docs/entry-point-pruning.md)")
    parser.add_argument("--drop-function", action="append", default=[], metavar="NAME",
                        help="passed to the importer (repeatable)")
    args = parser.parse_args(argv)
    prune_flags = (["--prune-unreachable"] if args.prune_unreachable else []) + [
        flag for name in args.drop_function for flag in ("--drop-function", name)]

    imported = subprocess.run(
        [sys.executable, str(ROOT / "scripts" / "solc_ast_to_lean_source.py"),
         str(args.source.resolve()), "--contract", args.contract,
         "--solc", args.solc, "--namespace", NAMESPACE, *prune_flags],
        cwd=ROOT, text=True, capture_output=True)
    if imported.returncode != 0:
        print("import: failed: " + imported.stderr.strip())
        return 1
    print("import: ok")
    lean = ("import SolidCore.Solidity.Checked\n" + imported.stdout +
            LEAN_TAIL.format(ns=NAMESPACE, contract=args.contract))
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "LoweringDiagnosticInput.lean"
        path.write_text(lean, encoding="utf-8")
        run = subprocess.run([args.lake, "env", "lean", str(path)], cwd=ROOT,
                             text=True, capture_output=True, timeout=args.timeout)
    lines = [line for line in run.stdout.splitlines()
             if line.startswith(("typecheck:", "lowering:"))]
    if run.returncode != 0 or len(lines) != 2:
        print("lean: failed (exit %d)\n%s%s" % (run.returncode, run.stdout, run.stderr))
        return 1
    print("\n".join(lines))
    return 0 if lines[1] == "lowering: ok" else 1


if __name__ == "__main__":
    raise SystemExit(main())
