"""Replay the middle-amplitude table in HalfTiltGrid.lean. Agent-ID: codex-4db8, #1245.

Run with python3 -IB verify_grid.py. This replays both covers and all
corner bounds with exact fractions, then checks the 14 distinct Rice
prices. GLOBAL.txt Appendix A derives the supporting planes needed by
the Lean grid checker. For the Row 6 kernel run check.py and extended.py.
"""

from fractions import Fraction as Q
import json
from pathlib import Path
import re
import sys

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")

HERE = Path(__file__).resolve().parent
LOWER = HERE.parents[3] / "Grothe" / "Lower"
sys.path.insert(0, str(HERE.parent / "exterior-94-125-gemini-9a4e"))
import verify_central_94_125 as rice

EPS = Q(".7519")
E0 = Q(".752")
EHAT = Q(25, 31)
C = Q(94, 1953)
ELL = Q(".8129036")
BETA = Q(".1346442")
PAD = Q(1, 10**11)
TARGET = Q(".713164237")


def row(number):
    source = (LOWER / f"RowData{number:02d}.lean").read_text()
    line = source.split(": Row :=")[1].splitlines()[1]
    ell, beta, _, _, _, cap = (
        Q(int(a), int(b)) for a, b in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)
    )
    return ell, beta, cap


def table():
    source = (LOWER / "HalfTiltGrid.lean").read_text()
    literal = source.split("private def grid : List Strip := ")[1].split("\n]\n")[0] + "\n]"
    return json.loads(literal.replace("⟨", "[").replace("⟩", "]"), parse_float=Q)


def check_rice(prices):
    for w, bound in sorted(prices.items()):
        v = w * w
        assert 0 < v <= Q(".098")
        value, _ = rice.calc_rice(E0, ELL, BETA, v, rice.SEGS_MED)
        upper = Q(value.hi, rice.S) + v / E0
        # The table stores the first millionth at or above the enclosure.
        assert bound == -((-upper * 10**6) // 1) / Q(10**6), (w, upper, bound)
        print(f"  w={w}, B(w²) ≤ {bound}", flush=True)


def check_grid():
    r3, r4 = row(3), row(4)
    previous = Q(0)
    minimum = TARGET
    prices = {}
    count = 0
    for lo, hi, cells in table():
        assert lo == previous < hi
        previous = hi
        end = Q(".7588")
        for a, b, use3, (w, bound), y in cells:
            assert a == end < b and type(use3) is bool
            assert not use3 or lo >= Q(".22")
            assert 0 <= y <= 1
            assert prices.setdefault(w, bound) == bound
            end = b
            count += 1
            ell, beta, cap = r3 if use3 else r4
            A = (1 - y) * EPS / EHAT
            M = y * EPS / E0
            assert 1 - A * C >= 0 and A >= 0 and M >= 0
            # The two unmixed quadratics are convex, so four corners suffice.
            for t in (a, b):
                for tau in (lo, hi):
                    raw = Q("1.161927") - Q(".48") * tau + EHAT * tau**2 if use3 else cap
                    value = (
                        (1 - A * C) * t**2 - 2 * (A * ell + M * ELL) * t
                        + A * (raw + PAD + C) + M * (bound - 2 * w * tau + E0 * tau**2)
                        + 2 * (A * beta + M * BETA) ** 2 / (EPS + A * C)
                    )
                    minimum = min(minimum, TARGET - value)
        assert end == Q(".7963")
    assert previous == Q(".458")
    assert minimum > Q(1, 100000)
    print(f"{count} rectangles, least slack {minimum} > 1/100000", flush=True)
    check_rice(prices)


if __name__ == "__main__":
    check_grid()
