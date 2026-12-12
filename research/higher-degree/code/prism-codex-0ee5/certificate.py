# research/higher-degree/code/prism-codex-0ee5/certificate.py
"""Cubic penalty 0.7564 with a fixed 46.4 percent share of the quintic game."""

from pathlib import Path
from multiprocessing import get_context
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "bridge-codex-0ee5"))
from replay import gates, peaks, cover, old, visible, require, show, Q, five

E = Q(7564, 10000)
weight = Q(464, 1000)
cap = Q(71293866, 10**8)
bound = Q(1402645214947, 10**12)
switch = Q(3, 4)
mixed = Q(71301, 10**5)
pure = Q(71310, 10**5)


def middle(weight=weight, cap=cap):
    require(gates.end == Q(69, 100) and cover.stop == Q(765, 1000))
    share = (weight - Q(1, 4)) / Q(3, 4)
    require(0 <= share <= 1 and (1 - share) / 4 + share == weight)
    require((1 - share) * mixed + share * five < cap)
    require((1 - weight) * pure + weight * five < cap)
    data = [
        tuple(map(int, row.split()))
        for row in (cover.HERE / "supports.txt").read_text().splitlines()
    ]
    with get_context("fork").Pool(4) as pool:
        trials = pool.map(visible.verify, data)
    joint, cubic = [], []
    cover.middle(
        trials,
        cover.frozen(),
        joint,
        left=gates.end,
        right=switch,
        limit=mixed,
        cubic=E,
        weight=Q(1, 4),
    )
    old.middle(E, Q(0), pure, switch, Q(81, 100), cubic)
    for i in range(len(old.supports.DATA)):
        if any(
            isinstance(z, tuple) and z[5:11] == old.supports.profile(i) for z in cubic
        ):
            old.supports.check(i)
    return joint, cubic


def run():
    require(gates.coefficients(weight, E)[:2] == (Q(7766304, 10**7), Q(632896, 10**7)))
    low = gates.run(cubic=E, weight=weight, cap=cap)
    mid = middle()
    high = peaks.run(
        path=HERE / "peaks.txt",
        rate=E,
        weight=weight,
        cap_limit=cap,
        start=835000,
        last=238,
    )
    require(1 / cap > bound)
    print("PASS  K > 1.402645214947", show(1 / cap), flush=True)
    return low, mid, high


if __name__ == "__main__":
    run()
