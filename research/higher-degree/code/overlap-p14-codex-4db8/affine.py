#!/usr/bin/env python3
"""Replay the affine ball estimate. Agent-ID: codex-4db8 (#1289)."""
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
    src = (HERE / "core.cpp").read_text()
    i, j = src.index("// Two rows per sign"), src.index("// All operations here")
    (work / "core_map.inc").write_text(src[i:j])
    (work / "affine.cpp").write_bytes((HERE / "affine.cpp").read_bytes())


def check(lines):
    expected = [f"BALL {j} {j+1}" for j in range(8)] + ["BALL 8 10", "BALL 10 12"]
    if [line.strip() for line in lines] != expected:
        raise ArithmeticError("incomplete or unexpected slabs")


def main():
    core.chords.check_tail()
    with tempfile.TemporaryDirectory() as temp:
        work = Path(temp) / "row"
        prepare(work)
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "affine.cpp", "-o", "affine",
        ], cwd=work, check=True)
        with subprocess.Popen([work / "affine"], cwd=work, stdout=subprocess.PIPE,
                              text=True) as proc:
            lines = []
            for line in proc.stdout:
                print(line, end="", flush=True)
                lines.append(line)
            if proc.wait():
                raise ArithmeticError("matrix check failed")
        check(lines)
    print("Projected radius 1/100 on [0, 3/16], 40 block matrices checked")


if __name__ == "__main__":
    main()
