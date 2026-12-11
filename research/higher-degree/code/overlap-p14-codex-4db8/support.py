#!/usr/bin/env python3
"""Replay the compact P14 support cover in order. Agent-ID: codex-4db8, #1273."""
from fractions import Fraction as Q
from math import factorial
from pathlib import Path
import os
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
UNIT = 4096


def check_tail():
    # Bound exp(-64) by (2/5)^64, since 1+1+1/2+1/6 > 5/2.
    integral = 120 * Q(2, 5)**64 * sum(Q(64**i, factorial(i)) for i in range(6))
    if Q(13600, 57) * integral >= Q(1, 2**28):
        raise ArithmeticError("Tail exceeds the reserved charge")


def verify(binary, start, width, depth=0):
    """Return the number of certified leaves. Bisections use exact integer endpoints."""
    fine = min(3, max(0, depth - 2))
    args = [str(x) for x in (start, width, fine)]
    proc = subprocess.run([binary, *args], text=True, capture_output=True)
    lines = proc.stdout.splitlines()
    if proc.returncode == 0:
        fields = lines[-1].split() if lines else []
        if len(fields) != 6 or fields[:4] != ["CERT", *args]:
            raise RuntimeError(f"Missing certificate for {args}")
        print(lines[-1], flush=True)
        return int(fields[4])
    if proc.returncode == 1 and depth < 5 and width % 2 == 0:
        half = width // 2
        left = verify(binary, start, half, depth + 1)
        return left + verify(binary, start + half, half, depth + 1)
    raise RuntimeError(f"Slab {args} failed\n{proc.stdout}\n{proc.stderr}")


def cover(binary):
    count = 0
    start = 0
    for end, width in [(UNIT // 4, 256), (9 * UNIT // 4, 128), (3 * UNIT, 256)]:
        if start >= end or (end - start) % width:
            raise ArithmeticError("Invalid partition")
        while start < end:
            count += verify(binary, start, width)
            start += width
    if start != 3 * UNIT:
        raise ArithmeticError("Incomplete partition")
    print(f"Compact support verified on [0,3] with {count} box certificates.")


def main():
    check_tail()
    with tempfile.TemporaryDirectory() as folder:
        binary = Path(folder) / "support"
        subprocess.run(
            [os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
             "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
             str(HERE / "support.cpp"), "-o", binary],
            check=True,
        )
        cover(binary)


if __name__ == "__main__":
    main()
