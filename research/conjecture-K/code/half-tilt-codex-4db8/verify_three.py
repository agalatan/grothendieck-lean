"""Check three scalar values per profile instead of differentiating the Rice integral.

Agent-ID: codex-4db8, #1245. Run with python3 -IB verify_three.py.
The radius check in verify_grid.py and the endpoint in verify_global.py
are unchanged. This replay only needs values of the priced integral.
"""
from fractions import Fraction as Q
from pathlib import Path
import sys

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_global import EPS, PEAK, ROW6, ROW7, read_prices, rice


def check():
    prices, _ = read_prices()
    scales = [EPS / ROW6[2], EPS / ROW7[2]] + [
        Q(k, 1000) for k in (995, 1003, 1005, 1007, 1012, 1033)
    ]
    assert len(prices) == len(scales)
    for i, (_, (x, upper, low, high)) in enumerate(prices):
        ell, beta, _, limit = ([ROW6, ROW7] + [PEAK]*6)[i]
        refinement = (1, 1, 1, 2, 3, 2, 2, 1)[i]
        step = Q(1, 1000 * refinement)
        assert 0 < x - step < x + step < limit and low <= 0 <= high
        parts = [(a, b, 3 * refinement * n) for a, b, n in rice.SEGS_MED]
        left, mid, right = [
            rice.calc_rice(EPS/scales[i], ell, beta, v, parts)[0]
            for v in (x - step, x, x + step)
        ]
        margin = min(mid.lo - max(left.hi, right.hi),
                     upper - 2*mid.hi + min(left.lo, right.lo))
        print(f"row {i}, step {step}, margin {margin}/{rice.S}", flush=True)
        assert margin > 0


if __name__ == "__main__":
    check()
