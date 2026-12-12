# research/higher-degree/code/bridge-codex-0ee5/replay.py
"""Assemble the four intervals for one fixed multiplier. Run with python -IB."""

from multiprocessing import get_context
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import gates, peaks
from peaks import lam, limit, require, Q, show

sys.path.insert(0, str(HERE.parent / "beyond-codex-0ee5"))
import cover
from cover import old, visible

mixed = Q(71294, 10**5)
pure = Q(71305, 10**5)
five = Q(1000, 1403) - Q(1, 10**5)


def middle():
    require(gates.end == Q(69, 100) and cover.stop == Q(765, 1000))
    require(cover.lam == Q(38, 100) and gates.E == cover.E == Q(754, 1000))
    share = (1 - lam) / (1 - cover.lam)
    require(0 < share < 1 and share * mixed + (1 - share) * five < limit)
    require((1 - lam) * pure + lam * five < limit)
    data = [
        tuple(map(int, s.split()))
        for s in (cover.HERE / "supports.txt").read_text().splitlines()
    ]
    with get_context("fork").Pool(4) as pool:
        trials = pool.map(visible.verify, data)
    logs, earlier = [], []
    cover.middle(trials, cover.frozen(), logs, left=gates.end, limit=mixed)
    old.middle(cover.E, Q(0), pure, cover.stop, Q(81, 100), earlier)
    for i in range(len(old.supports.DATA)):
        if any(
            isinstance(z, tuple) and z[5:11] == old.supports.profile(i) for z in earlier
        ):
            old.supports.check(i)
    return logs, earlier


def run():
    low = gates.run()
    mid = middle()
    high = peaks.run()
    require(1 / limit > Q(1402635027753, 10**12))
    print("PASS  K > 1.402635027753", show(1 / limit), flush=True)
    return low, mid, high


if __name__ == "__main__":
    run()
