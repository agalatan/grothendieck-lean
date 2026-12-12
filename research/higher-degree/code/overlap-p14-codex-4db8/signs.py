#!/usr/bin/env python3
"""Replay the five-direction estimate. Agent-ID: codex-4db8 (#1289)."""
import argparse
from fractions import Fraction
import importlib.util
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("core", HERE / "core.py")
core = importlib.util.module_from_spec(spec)
spec.loader.exec_module(core)


def prepare(work):
    h8 = "h8-general-g80-gemini-41f5"
    work.mkdir()
    (work.parent / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
    (work / "core_gram.inc").write_text(core.chords.gram())
    (work / "core_price.inc").write_text(core.price())
    for name in ("signs.cpp", "signs_fit.inc"):
        (work / name).write_bytes((HERE / name).read_bytes())


def check_map(rows):
    if len(rows) != 5 or any(len(row) != 34 for row in rows):
        raise ArithmeticError("matrix shape")
    for i, (row, lo, hi) in enumerate(zip(rows, [0, 0, 8, 16, 25], [8, 8, 16, 25, 34])):
        if any(row[:lo] + row[hi:]):
            raise ArithmeticError("mixed sign characters")
        diag = sum(x*x for x in row)
        off = sum(abs(sum(x*y for x, y in zip(row, v)))
                  for j, v in enumerate(rows) if j != i)
        if diag-off <= Fraction(97, 100) or diag+off >= 1:
            raise ArithmeticError("map spectrum")


def check(lines):
    last = 0
    if len(lines) != 34*6:
        raise ArithmeticError("unexpected number of maps")
    for start in range(0, len(lines), 6):
        label, left, right = lines[start].split()
        step = 1 if 38 <= last < 46 else 2
        if label != "FIVE" or int(left) != last or int(right) != last+step:
            raise ArithmeticError("slab endpoints")
        check_map([[Fraction(float.fromhex(x)) for x in line.split()]
                   for line in lines[start+1:start+6]])
        last += step
    if last != 60:
        raise ArithmeticError("incomplete cover")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--rows", action="store_true", help="print all verified dyadic rows")
    args = parser.parse_args()
    core.chords.check_tail()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp) / "row"
        prepare(work)
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "signs.cpp", "-o", "signs",
        ], cwd=work, check=True)
        with subprocess.Popen([work / "signs"], cwd=work, stdout=subprocess.PIPE,
                              text=True) as proc:
            lines = []
            for line in proc.stdout:
                if not args.rows and line.startswith("FIVE "):
                    print(line, end="", flush=True)
                lines.append(line)
            if proc.wait():
                raise ArithmeticError("bin check failed")
        check(lines)
    if args.rows:
        print("".join(lines), end="")
    else:
        print("Five directions per interval, 34 maps and 136 price matrices checked")


if __name__ == "__main__":
    main()
