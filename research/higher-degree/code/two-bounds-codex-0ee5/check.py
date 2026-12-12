# research/higher-degree/code/two-bounds-codex-0ee5/check.py
"""Exact and ball arithmetic replay for the mixed witness. Agent-ID: codex-0ee5."""

from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import json
from functools import lru_cache
import re
from flint import fmpq as Q, arb
import supports, stein, rice
from stein import HERE, H, C, PAD, require
from rice import E, ROW, PI4, CAP

G80 = Q(1000, 1403) - Q(4, 10**7)
l, b, e6, _ = ROW[6]


def show(x):
    return f"{int(x.p)/int(x.q):.14f}"


def low(e, h, cap):
    require(arb.pi() / 4 < arb(PI4) and arb.pi().sqrt() / 2 < arb(stein.MU))
    require(h + (1 - h) * Q(26, 100) ** 2 + e * PI4 < cap)
    A = e / H
    delta = A * C - h
    require(0 < A < 1 and 0 < delta < 1 - h)
    for i, lo, hi in [(1, 260, 500), (2, 500, 630), (3, 630, 705)]:
        path = stein.G / f"RowData{i:02}.lean"
        line = path.read_text().split(": Row :=")[1].splitlines()[1]
        L, B, _, _, _, R = [
            Q(int(x), int(y)) for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)
        ]
        for t in (Q(lo, 1000), Q(hi, 1000)):
            cost = (
                h
                + delta
                + (1 - h - delta) * t * t
                + A * (R + PAD - 2 * L * t)
                + 2 * (A * B) ** 2 / (e + h + delta)
            )
            require(cost < cap, (i, t, show(cost)))
    print("Low interval verified")


def high():
    cells = json.loads((HERE / "high.json").read_text())
    cuts = [Q(a, 10**10) for a, *_ in cells] + [Q(887, 1000)]
    require(cuts[0] == Q(81, 100) and cuts[-1] ** 2 > PI4)
    for (_, i, d, v), t, u in zip(cells, cuts, cuts[1:]):
        m = Q(d, 10**8)
        L, B, _, rad = ROW[i]
        require(t < u and E**2 * (PI4 - t * t) <= m * m * rad)
        price = rice.support(i, m, Q(v, 10**9))
        worst = (
            max(x * x - 2 * m * L * x for x in (t, u))
            + 2 * (m * B) ** 2 / E
            + m * price
        )
        require(worst <= CAP, (i, show(worst)))
    print("Peak intervals verified", len(cells))


@lru_cache(None)
def prices():
    records = json.loads((HERE / "tests.json").read_text())
    costs = {i: [(Q(0), stein.source(i)[6][0] + PAD)] for i in [3, 4]}
    for i, s, p in stein.prices(records):
        require(s >= 0)
        costs[i].append((s, p))
    spheres = [(Q(j, 1000), rice.sphere(Q(j, 1000))) for j in [*range(25, 311, 5), 313]]
    return costs, spheres


@lru_cache(None)
def choices(u):
    costs, spheres = prices()
    w, P = min(spheres, key=lambda z: z[1] - 2 * z[0] * u)
    options = []
    for i in (3, 4):
        L, B, _, R, *_ = stein.source(i)
        s, p = min(costs[i], key=lambda z: z[1] - 2 * z[0] * u)
        options.append(
            (
                L,
                B,
                *min(
                    [(s, p, H), (Q(0), R + PAD, Q(0))],
                    key=lambda a: a[1] + a[2] * u * u - 2 * a[0] * u,
                ),
            )
        )
    return w, P, options


def middle(e, h, cap, left, right, log=None):
    require(0 <= h < C and 0 < e < H and left**2 + Q(54, 100) ** 2 > PI4)
    stats = []
    ort = [(Q(0),) * 6 + (Q(1), -1)]
    for i in range(len(supports.DATA)):
        T, F, a, d, c, J = supports.profile(i)
        if h or d == c == 0:
            ort.append((T, F, a, d, c, J, Q(0), i))

    def cover(t0, t1, u0, u1, depth=0):
        if t0 * t0 + u0 * u0 > PI4:
            if log is not None:
                log.append("outside")
            return
        t, u = (t0 + t1) / 2, (u0 + u1) / 2
        w, P, options = choices(u)
        best = None
        for L, B, s, p, h0 in options:
            for T, F, a, d, c, J, r, i in ort:
                extra = (d * d + 2 * c * c) / h if h else 0
                for gamma in (e6, e):
                    lo = max(h / C, (e - gamma) / (H - gamma))
                    hi = e / H
                    if lo > hi:
                        continue

                    def quadratic(A):
                        delta = A * C - h
                        y = (e - A * H) / gamma
                        m = max(
                            gamma / e6,
                            (1 / e6 - Q(315, 1000)) / (1 / gamma - Q(315, 1000)),
                        )
                        require(
                            0 <= A and 0 <= y and A + y <= 1 and delta >= 0 and m > 0
                        )
                        require(m / gamma >= 1 / e6 + Q(315, 1000) * max(m - 1, 0))
                        beta = A * B + y * m * b + delta * F
                        D = e + h + delta * r
                        k = (
                            h
                            + A * p
                            + y * m * P
                            + delta * (1 + J)
                            + delta**2 * extra
                            + 2 * beta**2 / D
                        )
                        return (
                            k,
                            1 - h - delta * r,
                            A * L + y * m * l + delta * T,
                            A * h0 + y * gamma,
                            A * s + y * m * w + delta * a,
                        )

                    def value(A):
                        k, tt, x, uu, z = quadratic(A)
                        return k + t * (tt * t - 2 * x) + u * (uu * u - 2 * z)

                    mid = (lo + hi) / 2
                    f, g, j = map(value, (lo, mid, hi))
                    curv = f + j - 2 * g
                    if curv > 0:
                        opt = max(lo, min(hi, mid + (hi - lo) * (f - j) / (4 * curv)))
                    else:
                        opt = lo if f < j else hi
                    k, tt, x, uu, z = quadratic(opt)
                    require(tt >= 0 and uu >= 0)
                    mx = (
                        k
                        + max(v * (tt * v - 2 * x) for v in (t0, t1))
                        + max(v * (uu * v - 2 * z) for v in (u0, u1))
                    )
                    if mx <= cap:
                        if log is not None:
                            log.append(
                                (L, B, s, p, h0, T, F, a, d, c, J, r, w, P, opt, gamma)
                            )
                        stats.append((mx, i))
                        return
                    best = mx if best is None else min(mx, best)
        require(depth < 38, (show(t), show(u), show(best), show(cap)))
        if (t1 - t0) * 3 > u1 - u0:
            if log is not None:
                log.append("t")
            cover(t0, t, u0, u1, depth + 1)
            cover(t, t1, u0, u1, depth + 1)
        else:
            if log is not None:
                log.append("u")
            cover(t0, t1, u0, u, depth + 1)
            cover(t0, t1, u, u1, depth + 1)

    cover(left, right, Q(0), Q(54, 100))
    print(
        "Middle",
        left,
        right,
        "rectangles",
        len(stats),
        "worst",
        show(max(stats)[0]),
        "tests",
        sorted(set(i for _, i in stats)),
        flush=True,
    )


def mixed(weight, split, logs=(None, None)):
    cap = (1 - weight) * CAP + weight * G80
    e = (1 - weight) * E + weight * Q(4, 5)
    h = weight * Q(1364, 10000)
    require(0 < weight < 1 and Q(705, 1000) < split < Q(81, 100))
    print(
        "Mixed", weight, split, show(e), show(h), show(cap), show(1 / cap), flush=True
    )
    low(e, h, cap)
    middle(e, h, cap, Q(705, 1000), split, logs[0])
    middle(E, Q(0), CAP, split, Q(81, 100), logs[1])
    return cap


def main():
    high()
    for i in range(len(supports.DATA)):
        supports.check(i)
    fallback = mixed(Q(80, 1000), Q(790, 1000))
    require(
        fallback == Q(250124264791, 350750000000)
        and 1 / fallback > Q(1402302972456, 10**12)
    )
    print("PASS  K > 1.402302972456 using g80 on t >= .79", flush=True)
    full = mixed(Q(132, 1000), Q(765, 1000))
    require(
        full == Q(2501172331989, 3507500000000) and 1 / full > Q(1402342395660, 10**12)
    )
    print("PASS  K > 1.402342395660 using g80 on t >= .765 (PR #1297)")


if __name__ == "__main__":
    main()
