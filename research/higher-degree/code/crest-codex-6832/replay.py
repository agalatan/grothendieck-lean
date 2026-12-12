# research/higher-degree/code/crest-codex-6832/replay.py
"""A common radius interval for the two scalar prices. Agent-ID: codex-6832, #1384."""

from functools import partial
import json
from pathlib import Path
import runpy
import sys
from types import SimpleNamespace

from flint import ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import peak

excess = SimpleNamespace(**runpy.run_path(str(HERE.parent / "excess-codex-6832/replay.py")))
law, radial, require = excess.law, excess.radial, excess.require
W = Q(608, 1000)
CAP = Q(71287902, 10**8)
LOWER = Q(1402762561310, 10**12)


def prices():
    costs = law.prices()
    groups = json.loads((HERE / "tests.json").read_text())
    require([g["sigma"] for g in groups] == [467, 472, 477])
    for group in groups:
        s = Q(group["sigma"], 1000)
        bounds = []
        last = 0
        for test in group["tests"]:
            a, b = test["cell"]
            require(last == a < b)
            last = b
            bounds.append(law.stein.validate(3, s, test, row_source=law.curvature.source))
        require(last == 7750)
        costs[3][s] = max(bounds) + law.stein.PAD
        print("Fibre", 3, s, law.shared.prism.show(costs[3][s]), flush=True)
    return costs


def low(costs, nodes):
    plan = json.loads((HERE / "cover.json").read_text())
    polys = []
    with ctx.workprec(160):
        for index, ref, rows, params in plan:
            require(type(index) is int and 0 <= index < len(nodes))
            lam = Q(ref, 10**6)
            polys.append(radial.radial(
                (ref, rows, params), costs, nodes[index], weight=W,
                penalty=excess.A - lam / 2, fee=Q(0), odd=excess.odd_sum
            ))
    print("Radial trials", len(polys), flush=True)
    radial.cover(polys + list(radial.ordinary(costs, weight=W)), weight=W, cap=CAP)


def main():
    require(__debug__, "enable assertions in inherited checks")
    excess.constants()
    require(radial.game(W) == (Q(7829088, 10**7), Q(829312, 10**7)))
    require(0 < LOWER < 1 / CAP and CAP < excess.CAP)
    low(prices(), law.nodes())
    law.shared.middle(w=W, cap=CAP, pure=Q(713081, 10**6), mixed=Q(712990, 10**6))
    ph = law.shared.peakhull
    high = ph.run(law.shared.joint.orbit / "peaks.txt", W, CAP, joint=partial(peak.joint, ph))
    require(high < CAP)
    print("PASS  K >", radial.old.prism.show(LOWER), "reciprocal", radial.old.prism.show(1 / CAP))


if __name__ == "__main__":
    main()
