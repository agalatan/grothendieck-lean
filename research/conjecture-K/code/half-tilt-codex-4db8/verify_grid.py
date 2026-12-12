"""Replay the middle-amplitude table in HalfTiltGrid.lean. Agent-ID: codex-4db8, #1245, #1262.

The 94/125 tables are archived in tables_0752.txt (codex-c71e, #1296).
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

EPS = Q(94, 125)
PI4 = Q(314159265358979323847, 4 * 10**20)
EHAT = Q(25, 31)
C = Q(94, 1953)
ELL = Q(".8129036")
BETA = Q(".1346442")
PAD = Q(1, 10**11)
TARGET = Q(891453589, 1250000000)


def row(number):
    source = (LOWER / f"RowData{number:02d}.lean").read_text()
    line = source.split(": Row :=")[1].splitlines()[1]
    ell, beta, _, _, _, cap = (
        Q(int(a), int(b)) for a, b in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)
    )
    return ell, beta, cap


def table():
    source = (HERE / "tables_0752.txt").read_text()
    literal = source.split("private def grid : List Strip := ")[1].split("\n]\n")[0] + "\n]"
    return json.loads(literal.replace("⟨", "[").replace("⟩", "]"), parse_float=Q)


def check_rice(prices):
    for w, bound in sorted(prices.items()):
        v = w * w
        assert 0 < v <= Q(".098")
        value, _ = rice.calc_rice(EPS, ELL, BETA, v, rice.SEGS_MED)
        upper = Q(value.hi, rice.S) + v / EPS
        # The table stores the first millionth at or above the enclosure.
        assert bound == -((-upper * 10**6) // 1) / Q(10**6), (w, upper, bound)
        print(f"  w={w}, B(w²) ≤ {bound}", flush=True)


def check_low():
    """Reconstruct the five retuned envelope quadratics used in Lean."""
    source = (LOWER / "EnvelopeTight.lean").read_text()
    table = source.split("def envRowsTight : List EnvRow := [", 1)[1].split("]", 1)[0]
    mass = (LOWER / "MassNodes.lean").read_text().split("def massS : ℚ := ", 1)[1]
    mass = Q(mass.splitlines()[0].replace(" ", ""))
    rows = [(Q(1, 8), Q(0), Q(1, 2) + mass + Q(1, 32))]
    rows += [tuple(map(Q, line.replace(" ", "").split(",")))
             for line in re.findall(r"⟨([-0-9/, ]+)⟩", table)]
    source = (HERE / "tables_0752.txt").read_text()
    cells = source.split("private def cells : List Cell :=", 1)[1].split("]", 1)[0]
    left = Q(0)
    ratio = EPS / EHAT
    items = re.findall(r"⟨([-0-9/, ]+)⟩", cells)
    assert len(items) == 5
    for line in items:
        lo, hi, index = line.split(", ")
        lo, hi = Q(lo), Q(hi)
        assert left == lo < hi
        ell, beta, c = rows[int(index)]
        a = 1 - ratio*C
        b = -2*ratio*ell
        d = ratio*(c + C - 2*beta**2*C/(EHAT*(EHAT+C)))
        assert a > 0 and max(d + t*(b+a*t) for t in (lo, hi)) < TARGET
        left = hi
    assert left == Q(".7584")


def check_grid():
    r3, r4 = row(3), row(4)
    previous = Q(0)
    minimum = TARGET
    prices = {}
    count = 0
    for lo, hi, cells in table():
        assert lo == previous < hi
        previous = hi
        end = Q(".7584")
        for a, b, use3, (w, bound), y in cells:
            assert a == end < b and type(use3) is bool
            assert not use3 or lo >= Q(".22")
            assert 0 <= y <= 1
            assert prices.setdefault(w, bound) == bound
            end = b
            count += 1
            ell, beta, cap = r3 if use3 else r4
            A = (1 - y) * EPS / EHAT
            assert 1 - A * C >= 0 and A >= 0
            # The two unmixed quadratics are convex, so four corners suffice.
            for t in (a, b):
                for tau in (lo, hi):
                    raw = Q("1.161927") - Q(".48") * tau + EHAT * tau**2 if use3 else cap
                    value = (
                        (1 - A * C) * t**2 - 2 * (A * ell + y * ELL) * t
                        + A * (raw + PAD + C) + y * (bound - 2 * w * tau + EPS * tau**2)
                        + 2 * (A * beta + y * BETA) ** 2 / (EPS + A * C)
                    )
                    minimum = min(minimum, TARGET - value)
        if lo >= Q(".457"):
            assert end == Q(".7594") and end**2 + lo**2 > PI4
        else:
            assert end == Q(".789")
    assert previous == Q(".459") and previous**2 + Q(".7584")**2 > PI4
    assert minimum > Q(1, 1000000)
    print(f"{count} rectangles, least slack {minimum} > 1/1000000", flush=True)
    check_rice(prices)


if __name__ == "__main__":
    check_low()
    check_grid()
