#!/usr/bin/env python3
"""Replay the eight-projection estimate. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("chords", HERE / "chords.py")
chords = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chords)


def price():
    """Coordinate zero is q. Only the clipped terms need interpolation."""
    src = (HERE / "chords.cpp").read_text()
    i = src.index("Tri tilted_price(")
    j = src.index("  I ferr =")
    k = src.index("  constexpr int J0")
    end = src.index('#include "chords_solver.inc"')
    return chords.base.replace(src[i:j] + """  I err = scale*I(sq_j(phi).c[2].abs_hi());
  I aa = q.psi_map(I(lo)), bb = q.psi_map(I(hi));
  a[0] = tau;

""" + src[k:end], [
        ("double hi, int k)", "double hi, int k, I capOmega)"),
        ("in omega^2 on [0,1]", "in omega^2 on [0,capOmega^2]"),
        ("sqrti(sq(b)+I(1))", "sqrti(sq(b)+sq(capOmega))"),
        ("// Degree-three Bernstein controls for f, its square, and both clipped terms.",
         "// Degree-three Bernstein controls for the two clipped terms."),
        ("= t*h[i]/I(2);", "= h[i]/I(2);"),
    ])


def check(lines):
    expected = ["RANK 8", "CERT local 0 1"] + [f"CERT global {j} {j+2}" for j in range(0, 30, 2)]
    if [line.strip() for line in lines] != expected:
        raise ArithmeticError("incomplete or unexpected slabs")


def main():
    chords.check_tail()
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        (work / "core_gram.inc").write_text(chords.gram())
        (work / "core_price.inc").write_text(price())
        (work / "core.cpp").write_bytes((HERE / "core.cpp").read_bytes())
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "core.cpp", "-o", "core",
        ], cwd=work, check=True)
        result = subprocess.run([work / "core"], cwd=work, text=True, capture_output=True)
        if result.returncode:
            raise ArithmeticError(result.stdout + result.stderr)
        check(result.stdout.splitlines())
        print(result.stdout, end="")
    print("Eight projections: 1 local and 15 global slabs, 64 price matrices and 1 rank check")


if __name__ == "__main__":
    main()
