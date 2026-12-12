# research/higher-degree/code/two-bounds-codex-0ee5/stein.py
"""Exact polynomial and Schur tests for identity rows."""

import json, re
from math import comb
from pathlib import Path
from functools import lru_cache
from bisect import bisect_right
from flint import fmpq as Q

HERE = Path(__file__).parent
G = HERE.resolve().parents[3] / "Grothe/Lower"
H = Q(25, 31)
C = Q(94, 1953)
PAD = Q(1, 10**11)
MU = Q(886226926, 10**9)
SCALE = 10**14


def require(test, info=None):
    if not test:
        raise ArithmeticError(info)


@lru_cache(None)
def row(i):
    raw = (G / f"RowData{i:02}.lean").read_text().split(": Row :=")[1].splitlines()
    data = [
        Q(int(x), int(y))
        for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", "".join(raw[1:4]))
    ]

    return data, raw[4]


@lru_cache(None)
def source(i):
    if i == 0:
        # Chords majorize the capped quadratic on [0,1], then the slope is 2.
        # This is a scalar law test only. It has no row or Schur discount.
        knots = [Q(k, 100) for k in range(101)]
        return Q(0), Q(0), Q(2), Q(0), Q(0), knots, [v**2 for v in knots]
    data, nodes = row(i)
    l, b, _, _, lip, cap, a, c, d, e, f, g, x, y, z = data
    # E - bb^t / discount is positive definite, by Sylvester.
    disc = {
        1: Q(50659, 10**6),
        2: Q(27129, 10**6),
        3: Q(183, 10000),
        4: Q(12678, 100000),
    }[i]
    a, c, d, e, f, g = [
        v - w / disc
        for v, w in zip([a, c, d, e, f, g], [x * x, x * y, x * z, y * y, y * z, z * z])
    ]
    require(
        min(
            a,
            a * e - c * c,
            a * e * g + 2 * c * d * f - d * d * e - c * c * g - a * f * f,
        )
        > 0
    )
    X, Y = zip(*(tuple(map(Q, p.split(":"))) for p in nodes.split('"')[1].split(";")))
    require(X[0] == 0 and all(p < q for p, q in zip(X, X[1:])))
    return l, b, lip, cap, disc, X, Y


def bern(poly, a, b):
    # Coefficients in x = a+(b-a)*t. At infinity use x=a+t.
    n = len(poly) - 1
    v = poly[:]
    for j in range(n):
        for k in range(n - 1, j - 1, -1):
            v[k] += a * v[k + 1]
    if b is None:
        return v
    w = [x * (b - a) ** j / comb(n, j) for j, x in enumerate(v)]
    return [sum(comb(i, j) * w[j] for j in range(i + 1)) for i in range(n + 1)]


def positive(v, depth=0):
    if min(v) >= 0:
        return True
    if v[0] < 0 or v[-1] < 0 or depth >= 20:
        return False
    l, r = [v[0]], [v[-1]]
    while len(v) > 1:
        v = [(a + b) / 2 for a, b in zip(v, v[1:])]
        l.append(v[0])
        r.append(v[-1])
    return positive(l, depth + 1) and positive(r[::-1], depth + 1)


def validate(i, s, rec, generate=False, *, row_source=source):
    a0, a1, a2, a4, a6, d = map(lambda z: Q(z, SCALE), rec["poly"])
    t = [Q(z, 10**6) ** 2 for z in rec["knots"]]
    vals = [Q(z, SCALE) for z in rec["values"]]
    require(len(t) == len(vals) and t[0] == 0 and all(a < b for a, b in zip(t, t[1:])))
    require(d > 0 and min(a1, a6) >= 0 and s > 0)
    _, _, lip, _, _, X, Y = row_source(i)
    mesh = sorted(set([v / s for v in X] + [Q(z, 10**6) for z in rec["knots"]]))
    pieces = []
    I = Q(0)
    for k, u in enumerate(t):
        B = (vals[k + 1] - vals[k]) / (t[k + 1] - u) if k + 1 < len(t) else Q(0)
        A = vals[k] - B * u
        E = I - A * u - B * u * u / 2
        pieces.append((A, B, E))
        if k + 1 < len(t):
            I += (vals[k + 1] + vals[k]) * (t[k + 1] - u) / 2
    extra = 0
    extra6 = 0
    for lo, hi in zip(mesh, mesh[1:] + [None]):
        A, B, F = pieces[bisect_right(t, lo * lo) - 1]
        j = bisect_right(X, s * lo) - 1
        slope = lip if j + 1 == len(X) else (Y[j + 1] - Y[j]) / (X[j + 1] - X[j])
        c = Y[j] - slope * X[j]
        p = [
            -2 * F * F / d,
            Q(0),
            Q(0),
            Q(0),
            a0 - c - 2 * (F - A) - (A * A - 2 * B * F) / d,
            a1 - slope * s,
            a2 - 2 * (A - B) - 2 * A * B / d,
            Q(0),
            a4 - B - 3 * B * B / (2 * d),
            Q(0),
            a6,
        ]
        while True:
            co = bern(p, lo, hi)
            if min(co) >= 0 if hi is None else positive(co):
                break
            require(
                generate and extra < 10**11 and extra6 < 10**9,
                (i, s, lo, hi, extra, extra6),
            )
            if lo >= 3:
                delta = max(extra6, 1)
                extra6 += delta
                p[10] += Q(delta, SCALE)
                a6 += Q(delta, SCALE)
                continue
            delta = max(extra, 10**6)
            extra += delta
            p[4] += Q(delta, SCALE)
            a0 += Q(delta, SCALE)
    if generate:
        rec["poly"][0] += extra
        rec["poly"][4] += extra6

    def cost(x):
        return (
            a0
            + MU * a1
            + a2
            + (2 + x * x) * a4
            + (6 + 9 * x * x + Q(4045313, 100000) * x**3) * a6
            + d * x * x / 3
        )

    return max(cost(Q(x, 1000)) for x in rec["cell"])


def prices(records):
    out = []
    for group in records:
        i = group["row"]
        l, b, lip, cap, disc, X, Y = source(i)
        s = Q(group["sigma"], 1000)
        last = 0
        costs = []
        for rec in group["tests"]:
            u, v = rec["cell"]
            require(last == u < v)
            last = v
            costs.append(validate(i, s, rec))
        require(last == 7750)
        out.append((i, s, max(costs) + disc * s * s + PAD))
    return out


if __name__ == "__main__":
    for i, s, p in prices(json.loads((HERE / "tests.json").read_text())):
        print(i, s, p)
