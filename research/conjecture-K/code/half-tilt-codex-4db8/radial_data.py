"""Propose the signed Row 6 boxes and correction values. Agent-ID: codex-4db8.

The Lean checker verifies the exact joins, endpoint and scalar inequalities.
tools/gen_half_tilt.py turns this integer table into the Lean module.
Run with -IB and --check to reproduce the data without writing.
"""

import argparse
from fractions import Fraction as Q
from math import ceil, floor
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from extended import ROWS, SLABS, radial_boxes, slab

OUT = Path(__file__).resolve().parents[4] / "data/half-tilt/radial.txt"
DEN = 10**12


def exact(x):
    y = x * DEN
    assert y.denominator == 1
    return y.numerator


def scaled(box):
    return [(ceil if i % 2 else floor)(x * DEN) for i, x in enumerate(box)]


def generate():
    a, b, rho = ROWS[2]
    edges, data = radial_boxes(Q(a, 10**7), Q(b, 10**7), rho)
    # Round signed intervals outwards before computing the correction.
    rows = [(exact(l), exact(h), floor(p*DEN), *scaled(k), *scaled(K))
            for l, h, (p, k, K) in zip(edges[:-1], edges[1:], data, strict=True)]
    rounded = [(Q(r[2], DEN), tuple(Q(x, DEN) for x in r[3:7]),
                tuple(Q(x, DEN) for x in r[7:11])) for r in rows]
    columns = [slab(edges, rounded, u, v) for u, v in zip(SLABS, SLABS[1:])]
    assert len(rows) == 861 and len(columns) == 5
    lines = [" ".join(map(str, (*row, *(exact(h) for h in hs))))
             for row, hs in zip(rows, zip(*columns, strict=True), strict=True)]
    return "\n".join(lines) + "\n"


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    result = generate()
    if args.check:
        if result != OUT.read_text(encoding="utf-8"):
            raise SystemExit(f"stale data in {OUT}")
        print("reproduced", OUT.name)
    else:
        OUT.write_text(result, encoding="utf-8")
        print("wrote", OUT.name)
