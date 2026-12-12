# research/higher-degree/code/orbit-codex-0ee5/orbit.py
"""Exact replay of the bounded cubic mass estimate and the two Schur prices."""

import json
from pathlib import Path
import sys
from flint import arb

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "prism-codex-0ee5"))
from certificate import E, peaks, gates as g, Q, show, require, middle

stein = g.stein
weight = Q(476, 1000)
cap = Q(712933629, 10**9)
bound = Q(1402655113075, 10**12)
slope = Q(119, 100)
intercept = Q(844, 10000)


def load(name):
    return json.loads((HERE / (name + ".json")).read_text())


def mass():
    # The Stein prices upper bound E Phi(c|U|) for a unit cubic U.
    require(arb.pi().sqrt() / 2 < arb(stein.MU) and arb.pi() / 4 < arb(g.PI4))
    records = load("mass")
    require([r["row"] for r in records] == [0, 0, 0])
    prices = stein.prices(records)
    nodes = [Q(n, 1000) for n in (666, 759, 800, 887)]
    require(nodes[-1] ** 2 > g.PI4 and (slope - 1) * nodes[0] ** 2 <= intercept)
    for (i, c, p), lo, hi, num, fee in zip(
        prices,
        nodes[:-1],
        nodes[1:],
        [850, 925, 1025],
        [68870, 80278, 96264],
        strict=True,
    ):
        require(i == 0 and c == Q(num, 1000) and p < Q(fee, 10**5))
        for x in (lo, hi):
            require(slope * x * x - intercept <= 2 * c * x - Q(fee, 10**5))
        print("Clipped cubic", c, show(p), flush=True)


def low():
    mass()
    left, upper = Q(666, 1000), Q(58, 100)
    g.displaced(left, upper)
    light = Q(35, 100)
    share = Q(63, 325)
    require((1 - share) * light + share == weight and g.local == Q(722, 1000))
    require((1 - weight) * (g.split**2 + E * g.PI4) + weight * g.glo < cap)
    require(g.split**2 + Q(82, 100) ** 2 > g.PI4)
    require(g.split == Q(34, 100) and g.end == Q(69, 100))
    records = json.loads((g.HERE / "tests.json").read_text()) + load("tests")
    records.extend(
        x for x in json.loads((stein.HERE / "tests.json").read_text()) if x["row"] == 3
    )
    costs = {i: dict(rows) for i, rows in g.trials(records).items()}
    boxes = [
        (340, 666, 0, 820, weight),
        (666, 690, 0, 420, weight),
        (666, 690, 420, 580, light),
        (666, 690, 580, 820, weight),
    ]
    logs = []
    stats = []
    for (t0, t1, u0, u1, l), plan in zip(boxes, load("plan"), strict=True):
        e, j, A0, r0 = g.coefficients(l, E)
        limit = cap if l == weight else (cap - share * g.local) / (1 - share)
        stream = iter(plan)
        log = []
        logs.append(log)

        def visit(a, b, c, d):
            item = next(stream)
            if isinstance(item, str):
                log.append(item)
                if item == "outside":
                    require(a * a + c * c > g.PI4)
                elif item == "u":
                    visit(a, b, c, (c + d) / 2)
                    visit(a, b, (c + d) / 2, d)
                else:
                    require(item == "t")
                    visit(a, (a + b) / 2, c, d)
                    visit((a + b) / 2, b, c, d)
                return
            i, s, h, z, n, m, clip = item
            require(1 <= i <= 3 and 1 <= h <= 3 and clip in (0, 1))
            s, z, x = Q(s, 1000), Q(z, 1000), Q(n, m)
            require(s >= 0 and z >= 0 and 0 <= x <= 1)
            p, q = costs[i][s], costs[h][z]
            if clip:
                A = (e - slope * j) / (g.H - slope * g.C)
                delta = j - A * g.C
                require(0 < A <= 1 and delta >= 0 and e - A * g.H == slope * delta)
                r = j / A
                fee = delta * intercept
            else:
                A, r, fee = A0, r0, Q(0)
            mix = [x * y + (1 - x) * v for y, v in zip(g.gate(i, s), g.gate(h, z))]
            L, B, k, v, C0 = g.schur(mix, r)
            value = (
                j
                + fee
                + A * (x * p + (1 - x) * q + C0)
                + 2 * (A * B) ** 2 / (e + j)
                + max((1 - j) * t * t - 2 * A * L * t for t in (a, b))
                + A * max(k * u * u - 2 * v * u for u in (c, d))
            )
            require(value < limit, (item, show(value), show(limit)))
            log.append((i, s, p, h, z, q, x, clip))
            stats.append((limit - value, clip))

        visit(*(Q(t, 1000) for t in (t0, t1, u0, u1)))
        require(next(stream, None) is None)
    print(
        "Schur rectangles",
        len(stats),
        "clipped",
        sum(c for v, c in stats),
        "minimum slack",
        show(min(stats)[0]),
        flush=True,
    )
    return logs


def run():
    require(g.coefficients(weight, E)[:2] == (Q(7771536, 10**7), Q(649264, 10**7)))
    logs = low()
    mid = middle(weight, cap)
    high = peaks.run(
        path=HERE / "peaks.txt",
        rate=E,
        weight=weight,
        cap_limit=cap,
        start=835000,
        last=238,
        refine=True,
    )
    require(1 / cap > bound)
    print("PASS  K >", show(bound), "reciprocal", show(1 / cap), flush=True)
    return logs, mid, high


if __name__ == "__main__":
    run()
