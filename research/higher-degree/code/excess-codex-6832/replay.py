# research/higher-degree/code/excess-codex-6832/replay.py
"""Conditional slope estimate and two retained Gram forms. Agent-ID: codex-6832, #1378."""

from functools import lru_cache
import json
from pathlib import Path
import re
import runpy
import sys
from types import SimpleNamespace

from flint import arb as R, ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
import radial_game as radial

law = SimpleNamespace(**runpy.run_path(str(HERE.parent / "law-codex-6832/replay.py")))
require = radial.require
W = Q(3, 5)
CAP = Q(7128826, 10**7)
LOWER = Q(1402755516827, 10**12)
A = Q(326025, 10**6)


def constants():
    # Bound D(1)/mu by 23/(27 exp(1)) and complete the square on y >= 1.
    euler = R(1).exp()
    require(23 / (27 * euler) < 1 - euler / 4)
    require(R.pi().sqrt() / (2 * euler) < R(A))
    require((radial.H, radial.C) == (Q(25, 31), Q(94, 1953)))
    require((radial.old.E, radial.EPS, radial.ETA) == (Q(7564, 10000), Q(4, 5), Q(341, 2500)))
    require(radial.game(W) == (Q(78256, 100000), Q(8184, 100000)))
    require(0 < LOWER < 1 / CAP and CAP < Q(7128963, 10**7))


@lru_cache(None)
def odd_gate(i):
    # Read the same row of the two tables, including the three shared scalars.
    stein = radial.g.stein
    line = (stein.G / "RowGateData.lean").read_text().split(" := [")[1].splitlines()[i]
    values = [Q(int(x), int(y)) for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)]
    require(len(values) == 6 and values[:3] == stein.row(i)[0][:3])
    a, b, c = values[3:]
    for x, y in ((a + 1, c - radial.H), (a - radial.H, c)):
        require(x > 0 and x * y >= b**2)
    return a, b, c


def odd_sum(rows):
    return [
        sum((Q(a, radial.SCALE) * odd_gate(i)[k] for i, _, a in rows), Q(0))
        for k in range(3)
    ]


def low(costs, nodes):
    plan = json.loads((HERE / "cover.json").read_text())
    polys = []
    with ctx.workprec(160):
        for index, ref, rows, params in plan:
            require(type(index) is int and 0 <= index < len(nodes))
            lam = Q(ref, 10**6)
            # Replace lam + 2*penalty by 2*A. The fee is zero.
            polys.append(radial.radial(
                (ref, rows, params), costs, nodes[index], weight=W,
                penalty=A - lam / 2, fee=Q(0), odd=odd_sum
            ))
    print("Radial trials", len(polys), flush=True)
    radial.cover(polys + list(radial.ordinary(costs, weight=W)), weight=W, cap=CAP)


def main():
    require(__debug__, "enable assertions in inherited checks")
    constants()
    low(law.prices(), law.nodes())
    # Same tests as the Shared proof, stopping at tighter targets.
    law.shared.middle(w=W, cap=CAP, pure=Q(713083, 10**6), mixed=Q(713000, 10**6))
    peak = law.shared.peakhull.run(law.shared.joint.orbit / "peaks.txt", W, CAP)
    require(peak < CAP)
    print("PASS  K >", radial.old.prism.show(LOWER), "reciprocal", radial.old.prism.show(1 / CAP))


if __name__ == "__main__":
    main()
