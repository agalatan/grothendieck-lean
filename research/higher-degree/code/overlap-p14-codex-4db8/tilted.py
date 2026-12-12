#!/usr/bin/env python3
"""Conditional tilted comparison for .60 <= t <= .69. Agent-ID: codex-4db8 (#1289).

The pointwise joint support inequality remains a hypothesis.
"""
from fractions import Fraction as Q
from functools import lru_cache
import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("displaced", HERE / "displaced.py")
d = importlib.util.module_from_spec(spec)
spec.loader.exec_module(d)
V, R, need = d.V, d.R, d.need
p, P = d.p, d.P
LAM, MU = Q("1.065"), Q(".02")
T0, T1 = 600, 690
BANDS, ANGLES = 16, 15
ROW = [635202, 64727, -42775, -25520, 4240]
G = [[207, 44], [104, 5], [8, 106]]
CLIP = [[1213, -3512], [787, -3221]]


def select(V, R, need):
    """Check all the row-specific hypotheses for the Gaussian quadrature."""
    V.ell, V.beta, V.a, V.b, V.nu = (R(n) / 10**6 for n in ROW)
    V.A, V.B, V.D = 1 + V.a, -V.a + V.b / V.rt2, -V.a - V.b / V.rt2
    V.c0 = V.ell - 2 * V.beta + V.rt3 * V.nu
    V.c1 = V.beta - V.rt3 * V.nu
    V.c2 = V.nu / (2 * V.rt3)
    V.kq = V.p - V.P * (V.a**2 + V.b**2)
    need(V.kq > 0 and 0 < V.B < V.D < 1 and 4 * V.D < V.A < 1, "tilt")
    need(V.c0 > 0 and V.c1 > 0 and V.c2 > 0 and V.c0 + V.c1 + V.c2 < 1, "g")
    need(V.c1 > 8 * V.c2 and V.c0 - 4 * V.c1 + 16 * V.c2 > 0, "translation of g")
    need(2 * V.D * (V.A - 4 * V.B) > 4 * (V.D - V.B) ** 2, "translation of R")
    print("Selected tilted row .6000", flush=True)


def exterior():
    """Lipschitz constant of the shifted imaginary column compared to D*' at 1."""
    n3 = p - Q(".45") ** 2 - Q(".07") ** 2 * P
    b = Q(".0527") / Q("1.04")
    need(n3 > 0 and Q(".004") > b * Q(".0527"), "residual square")
    lo, hi = Q(".05"), Q(".051")
    need(lo**2 * n3 < b**2 < hi**2 * n3 and Q(".45") * hi < 1, "shift")
    need(4 * Q(".887") ** 2 > Q(22, 7), "mean radius")
    upper = (1 - Q(".45") * lo) * Q(".887") + (hi - lo) + Q(".07") * hi
    need(1 + Q(".683") ** 2 < Q("1.212") ** 2, "first denominator")
    need(1 + Q(".789") ** 2 < Q("1.274") ** 2, "second denominator")
    lower = Q(".88802") / Q("1.212") + Q("1.29406") / Q("1.274")
    need(lower - 2 * upper > Q(".005"), "exterior gap")


def penalty():
    """Tangent to E D*(sqrt(v) N), with a nonpositive slope after payment."""
    v = R(4481238) / 10**8
    slope = R(0)
    intercept = R(0)
    for b, k in [(683, 88802), (789, 129406)]:
        a, t = R(b) / 1000, R(k) / 100000
        z = a**2 / (4 * v)
        f = t * a**2 * z.exp() / (4 * (2 * V.pi * v).sqrt())
        k0, k1 = z.bessel_k(0), z.bessel_k(1)
        slope += f * (k1 - k0) / v
        intercept += f * (3 * k0 + k1) - t * a
    c = LAM * (p - Q(".05") ** 2 * P) + MU - Q(".004")
    need(slope < R(c.numerator) / c.denominator, "slope payment")
    cap = R(2943717) / 10**9
    need(0 < intercept < cap, "Gaussian price")
    return cap


@lru_cache(None)
def projections():
    """Five conditional polynomials for a (2,1) remote cubic."""
    polys = [(1,), (0, 1), (0, 0, Q(1, 2)), (1, -2, 1), (0, 2, -2, Q(1, 2))]
    rows = []
    for n in range(18, 115):
        a = Q(n, 20)
        lo, hi = d.pc.exp_negative(a, 40)
        rows.append(((1 + a) * hi, max(d.pc.truncated(a, f, lo, hi) for f in polys)))
    return rows


def verify(head, offsets):
    lo, hi, scale, K, m0, m1, m2, eo, ee = head
    need(0 <= lo < hi <= 490 and (hi - lo) % 5 == 0 and scale == 1000 * LAM, "domain")
    gain = Q(K, 100000)
    need(
        gain > 0
        and min(d.M) > 0
        and all(x + (LAM - 1) * y >= gain * x for x, y in zip(d.M, d.slopes)),
        "even prices",
    )
    new = [Q(t, 10**6) for t in (m0, m1, m2)]
    d.pr.pos(new, "mixed price")
    U = Q(hi, 1000) ** 2
    costs = [min(1, min(v + 100 * U * w / s for v, w in projections())) for s in (28, 135)]
    delta = [Q(n, 10000) - c for n, c in zip((8393, 3362), costs)]
    bound = []
    for (i, j), z in zip([(0, 0), (0, 1), (1, 1)], [286, 151, 177]):
        e = p * (i == j) - sum(t * g[i] * g[j] for t, g in zip([1, P, P], G)) / 10**6
        bound.append(
            Q(z, 1000)
            + (LAM - Q("1.04")) * e
            + sum(t * v[i] * v[j] for t, v in zip(delta, CLIP)) / 10**8
        )
    d.pr.pos([v - w for v, w in zip(bound, new)], "clipped charge")
    factor = 1 + 2 * max(0, U / Q(100489, 10**6) - 1)
    need(ee > 0 and gain * ee**2 >= (31 * factor) ** 2, "even residual")
    need(eo > 0, "odd error")
    d.pr.pos(
        [eo**2 * x - (460 * factor) ** 2 * Q(y, 10000) for x, y in zip(new, [2033, 1744, 2947])],
        "odd residual",
    )
    for eta, loss, *s in offsets:
        need(len(s) == 9 and min(s[6:]) > 0 and eta > loss > 0, "offsets")
        for z in [U, Q(lo, 1000) ** 2]:
            errors = sum((abs(s[i] + z * s[i + 3]) + s[i + 6]) / 100000 for i in range(3))
            need(11 * factor + Q(11, 10) * errors < loss, "scalar error")


def angular(g, head):
    lo, hi, scale, *weights = d.pr.integers(g)
    need([lo, hi, scale] == head[:3], "synchronization")
    table = []
    for _ in range(ANGLES):
        r, n, *data = d.pr.integers(g)
        need(
            2 <= n <= 18
            and len(data) == 2 * n
            and data[n - 1] == 0
            and min(data[n:]) > 0
            and data[-1] >= 1000,
            "line data",
        )
        m, b = data[:n], data[n:]
        need(all(x > y for x, y in zip(m, m[1:])), "slopes")
        cross = [Q(v - w, j - k) for j, k, w, v in zip(m, m[1:], b, b[1:])]
        need(
            0 < cross[0] and cross[-1] < 2048 and all(x < y for x, y in zip(cross, cross[1:])),
            "line order",
        )
        table.append((r, m, b))
    return max(d.pr.angular.price(table, Q(hi, 1000), weights))


def main():
    select(V, R, need)
    exterior()
    cap = penalty()
    # The positive Schur correction in the saddle only decreases the inverse.
    need(1 - LAM * d.C / (d.A * d.C - 1) - Q(".64") * MU / LAM > 0, "convexity")
    lam, mult = R(LAM.numerator) / LAM.denominator, R(MU.numerator) / MU.denominator
    curvature = V.kq + mult / lam
    grid = [(z.exp() / V.rt2, a0, a2, a5, g, V.rt2 * w) for z, a0, a2, a5, g, w in V.visible_grid()]
    cache = {}
    top = Q(0)
    floor = R(10**6)
    last = 0
    with (HERE / "tilted_bands.txt").open() as f, (HERE / "tilted_lines.txt").open() as g, (
        HERE / "tilted_shifts.txt"
    ).open() as shifts:
        for _ in range(BANDS):
            head = d.pr.integers(f)
            offsets = [d.pr.integers(f) for _ in range(2)]
            verify(head, offsets)
            lo, hi, scale = head[:3]
            need(lo == last, "contiguous bands")
            last = hi
            top = max(top, angular(g, head))
            need(top < 1, "angular budget")
            for t, (eta, loss, *rest) in zip([T0, T1], offsets):
                tv = R(t) / 1000
                for n in range(lo, hi + 1, 5):
                    s = R(n) / 1000
                    if n not in cache:
                        cache[n] = d.D.gaussian(grid, s)
                    gap, y = d.row.saddle(cache[n], s, tv, lam, R(eta) / 10**6)
                    a, b, l, d0, d2 = d.pr.integers(shifts)
                    need([a, b, l] == [n, t, scale], "shift table")
                    u, v, w, cost = d.displacement(scale, d0, d2)
                    extra = (
                        cap
                        + R(19) / 1000 * s**2
                        + mult * (R(64) / 100 * (V.pi / 4 - tv**2) / lam**2 - s**2)
                    )
                    margin = (
                        gap
                        + (
                            R(1000) / 1403
                            - V.target
                            - lam * (cost + extra)
                            - curvature * (lam / 200) ** 2 / 4
                        )
                        * 10**6
                    )
                    need(margin > 10, f"margin {n} {t} {margin}")
                    for j, (offset, unit, x) in enumerate(
                        zip([-270, 82, 111], [86, 19, 20], [u, v, w])
                    ):
                        z = (10 * y[j] + 10000 * x - offset) / unit
                        residual = 100000 * z - rest[j] - s**2 * rest[j + 3]
                        need(abs(residual) < rest[j + 6], f"offset {n} {t} {j}")
                    floor = floor.min(margin.lower())
            print("through", hi, "angular max ppm", 1 + int(top * 10**6), flush=True)
        need(not any(file.read().strip() for file in (f, g, shifts)), "end of data")
    need((R(T0) / 1000) ** 2 + (5 * lam * last / 4000) ** 2 > V.pi / 4, "endpoint")
    print("amplitude nodes", len(cache), "minimum margin in ppm", floor.str(8))


if __name__ == "__main__":
    main()
