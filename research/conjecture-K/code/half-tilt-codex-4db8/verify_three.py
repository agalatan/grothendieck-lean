"""Check three scalar values per profile instead of differentiating the Rice integral.

Agent-ID: codex-4db8, #1245, #1260. Run with python3 -IB verify_three.py.
The radius check in verify_grid.py and the endpoint in verify_global.py
are unchanged. This replay only needs values of the priced integral.
"""
from fractions import Fraction as Q
from pathlib import Path
import sys

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")

sys.path.insert(0, str(Path(__file__).resolve().parent))
from verify_global import TRIALS, peak, read_prices


def check():
    prices, _ = read_prices()
    assert len(prices) == len(TRIALS)
    for i, (profile, scale, at, refinement, _) in enumerate(TRIALS):
        bound = peak(profile, scale, Q(at), refinement, prices[i][1])
        print(f"row {i}, step {Q(1, 1000 * refinement)}, upper bound {bound}", flush=True)


if __name__ == "__main__":
    check()
