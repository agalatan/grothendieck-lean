# research/higher-degree/code/beyond-codex-0ee5/cover.py
"""Frozen remote trials for the mixed operator. Run with python -IB."""

from functools import lru_cache
from multiprocessing import get_context
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import visible
import check as old
from check import Q, arb, H, C, E, CAP, G80, PAD, PI4, stein, require, show

lam = Q(19, 50)
eps, eta = Q(4, 5), Q(341, 2500)
rate = (1 - lam) * E + lam * eps
price = lam * eta
limit = (1 - lam) * CAP + lam * G80
start, stop = Q(67, 100), Q(765, 1000)
bA, bB = Q(-81155, 10**6), Q(-45661, 10**6)
p = 1 / eps
a0, a2 = 1 / eta - Q(46, 10), p + 1 / eta - Q(275, 100)
h0, h2 = (Q(145, 100) - a2 * Q(6, 10)) / (a0 * a2 - 1), (
    a0 * Q(145, 100) - Q(6, 10)
) / (a0 * a2 - 1)
rt = (Q(14142135623, 10**10), Q(14142135624, 10**10))


def low():
    require(arb.pi() / 4 < arb(PI4) and arb.pi().sqrt() / 2 < arb(stein.MU))
    A = (rate - price) / (H - C)
    require(0 < A <= 1 and A * C <= price and 0 < price < rate < 1)
    require(price + (1 - price) * Q(31, 100) ** 2 + (rate - price) * PI4 < limit)
    tests = []
    for i, l, u in [(1, 310, 476), (2, 476, 628), (3, 628, 670)]:
        line = (
            (stein.G / f"RowData{i:02}.lean")
            .read_text()
            .split(": Row :=")[1]
            .splitlines()[1]
        )
        L, B, _, _, _, R = [
            Q(int(x), int(y)) for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)
        ]
        tests.append((Q(l, 1000), Q(u, 1000), L, B, R + PAD))
        for t in tests[-1][:2]:
            val = (
                price
                + (1 - price) * t * t
                + A * (R + PAD - 2 * L * t)
                + 2 * (A * B) ** 2 / (rate + price)
            )
            require(val < limit, (i, show(t), show(val), show(limit)))
    require(tests[-1][1] == start)
    print("Small amplitudes verified", flush=True)
    return tests


def upper(z):
    return Q(int((z * 10**10).upper().ceil().unique_fmpz()), 10**10)


@lru_cache(None)
def frozen():
    sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
    import adaptive_saddle as m

    V, D = m.V, m.D
    # The node centres below use the same two signed quintic defenders.
    require(V.ROWS[6]["ints"][2:4] == [-81155, -45661])
    require([10**6 * bA, 10**6 * bB] == V.ROWS[6]["ints"][2:4])
    bands = (m.HERE / "adaptive_bands.txt").read_text().splitlines()
    grid = [
        (z.exp() / m.rt2, f, g, j, k, m.rt2 * w)
        for z, f, g, j, k, w in V.visible_grid()
    ]
    trials = []
    for i, n in [
        (10, 355),
        (9, 350),
        (8, 340),
        (7, 330),
        (6, 320),
        (3, 275),
        (2, 250),
        (1, 200),
    ]:
        lo, hi, scale, *_ = map(int, bands[3 * i].split())
        allowance = int(bands[3 * i + 1].split()[0])
        require(lo <= n <= hi and (n - lo) % 5 == 0)
        r, s = Q(scale, 1000), Q(n, 1000)
        gap, y = m.row.saddle(
            D.gaussian(grid, arb(s)),
            arb(s),
            arb(stop),
            arb(r),
            arb(Q(allowance, 10**6)),
        )
        G = V.target - gap / 10**6
        b = r * (V.ell + y[0] / 1000 + Q(28, 100) * s**2)
        c = r * (m.rt2 * V.beta + y[1] / 1000 - Q(14, 100) * s**2)
        d = r * (V.nu + y[2] / 1000 - Q(17, 100) * s**2)
        trials.append((r * s / eps, upper(G), upper(b), -upper(-c), upper(c), upper(d)))
    print("Frozen nodes", len(trials), flush=True)
    return trials


def cost(o, cubic=E, weight=lam):
    e = (1 - weight) * cubic + (weight - o) * eps
    h = (weight - o) * eta
    A = e / H
    return A, A * C - h, e + h, h


def candidate(node, trial, o, rows, A3, tt, uu, cubic=E, weight=lam):
    v, G, b0, clo, chi, a5 = node
    T, F, a, d, c, R, J = trial
    A, delta, D, h = cost(o, cubic, weight)
    require(
        0 < o <= weight and 0 <= A3 <= A <= 1 - o and delta >= 0 and D > 0 and R <= 0
    )
    L, B, s, P, k = [A3 * x + (A - A3) * y for x, y in zip(*rows)]
    require(k >= 0 and 1 - h >= 0)
    beta = B + delta * F
    fixed = h + P + delta * (1 + J) - 2 * delta * R * a5 / eta + o * G
    # Complete the square on both real quintic coordinates.
    fixed -= o * (eps * v) ** 2 * (bA * bA + bB * bB) / eta
    fixed += (
        (o * eps * v * bA - delta * d) ** 2
        + (o * eps * v * bB - delta * rt[1] * c) ** 2
    ) / (weight * eta)

    # Maximize over the sixth attack first, then the visible cubic.
    def visible_part(t):
        S = (o * h0 * (t - stop) + delta * R / eta) / h2
        return (
            (1 - h) * t * t
            - 2 * (L + delta * T) * t
            - o * (stop**2 + 2 * b0 * (t - stop))
            + 2 * max(S * clo, S * chi)
            + S * S / (p * o)
            + 2 * max((beta - eps * x * S / 2) ** 2 for x in rt) / D
        )

    def remote_part(u):
        return k * u * u - 2 * (s + delta * a) * u + o * eps * (u - v) ** 2

    return fixed + max(map(visible_part, tt)) + max(map(remote_part, uu))


def proposal(node, trial, o, rows, t, u, cubic=E, weight=lam):
    # Minimize the centre quadratic over row weights. Only selects a rational trial.
    A, d, D, _ = cost(o, cubic, weight)
    _, F, _, _, _, R, _ = trial
    L, B, s, P, k = [x - y for x, y in zip(*rows)]
    S = (o * h0 * (t - stop) + d * R / eta) / h2
    beta = A * rows[1][1] + d * F - eps * rt[0] * S / 2
    x = -(D * (P - 2 * L * t + k * u * u - 2 * s * u) + 4 * B * beta) / (4 * B**2)
    return min(A, max(Q(0), Q(round(x * 10000), 10000)))


def middle(
    trials, nodes, log, *, left=start, right=stop, limit=limit, cubic=E, weight=lam
):
    require(0 < rt[0] and rt[0] ** 2 < 2 < rt[1] ** 2 and bB < 0)
    require(
        0 <= left < right <= stop and 0 < weight < 1 and left**2 + Q(60, 100) ** 2 > PI4
    )
    stats = []

    def cover(tl, th, ul, uh, depth):
        if tl * tl + ul * ul > PI4:
            log.append("outside")
            return
        t, u = (tl + th) / 2, (ul + uh) / 2
        rows = old.choices(u)[2]
        node = min(
            nodes, key=lambda n: n[1] - 2 * n[2] * (t - stop) + eps * (u - n[0]) ** 2
        )
        best = None
        for j in (380, 300, 250, 200, 150, 125, 225, 175):
            o = Q(j, 1000)
            if o > weight or cost(o, cubic, weight)[1] < 0:
                continue
            for i, trial in enumerate(trials):
                x = proposal(node, trial, o, rows, t, u, cubic, weight)
                mx = candidate(
                    node, trial, o, rows, x, (tl, th), (ul, uh), cubic, weight
                )
                if mx <= limit:
                    stats.append((mx, i, nodes.index(node), j))
                    log.append((*node, *trial, o, *rows[0], *rows[1], x))
                    return
                best = mx if best is None else min(best, mx)
        require(depth < 38, (show(t), show(u), show(best), show(limit)))
        if (th - tl) * 3 > uh - ul:
            log.append("t")
            cover(tl, t, ul, uh, depth + 1)
            cover(t, th, ul, uh, depth + 1)
        else:
            log.append("u")
            cover(tl, th, ul, u, depth + 1)
            cover(tl, th, u, uh, depth + 1)

    cover(left, right, Q(0), Q(6, 10), 0)
    print("Frozen cover", len(stats), "worst", show(max(stats)[0]), flush=True)
    for i, tag in [(1, "supports"), (2, "nodes"), (3, "weights")]:
        print(tag, sorted(set(x[i] for x in stats)), flush=True)


def run():
    tests = low()
    old.high()
    pure = []
    old.middle(E, Q(0), CAP, stop, Q(81, 100), pure)
    for i in range(len(old.supports.DATA)):
        if any(
            isinstance(z, tuple) and z[5:11] == old.supports.profile(i) for z in pure
        ):
            old.supports.check(i)
    data = [
        tuple(map(int, line.split()))
        for line in (HERE / "supports.txt").read_text().splitlines()
    ]
    with get_context("fork").Pool(4) as pool:
        trials = pool.map(visible.verify, data)
    print("Visible quintic supports verified", len(trials), flush=True)
    log = []
    middle(trials, frozen(), log)
    require(
        limit == Q(500167395827, 701500000000) and 1 / limit > Q(1402530444512, 10**12)
    )
    print("PASS  K > 1.402530444512")
    return tests, log


if __name__ == "__main__":
    run()
