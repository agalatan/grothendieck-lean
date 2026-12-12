#!/usr/bin/env python3
"""Row .7400. Check displacement, interpolation and prices. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction as Q
from functools import lru_cache
import importlib.util
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


pr = load("adaptive_prices")
pc = load("projected_prices")
base = load("adaptive_saddle")
row = base.row
V, D, R, need = row.V, row.D, row.R, row.D.need
G = [[291, -53], [126, -22], [25, 84]]
CLIP = [[671, 3088], [1037, 2678], [1842, 2651], [2140, 1968], [1438, 895]]
S = [38, 42, 48, 54, 60]
N_BANDS, N_ANGLES = 13, 11
RETAINED = Q(96, 100)
REBATE = Q(50, 10000)


def select(V, R, need):
    params = [692094, 98761, -65846, -37758, 9488]
    need(V.ROWS[0]["ints"] == params, "row .7400")
    V.ell, V.beta, V.a, V.b, V.nu = (R(n) / 10**6 for n in params)
    V.A, V.B, V.D = 1 + V.a, -V.a + V.b / V.rt2, -V.a - V.b / V.rt2
    V.c0 = V.ell - 2 * V.beta + V.rt3 * V.nu
    V.c1 = V.beta - V.rt3 * V.nu
    V.c2 = V.nu / (2 * V.rt3)
    V.kq = V.p - V.P * (V.a**2 + V.b**2)
    need(V.kq > 0 and 0 < V.B < V.D < 1 and 4 * V.D < V.A < 1, "tilt")
    need(
        V.c0 > R(51) / 100 and 0 < V.c1 and 0 < V.c2 and V.c0 + V.c1 + V.c2 < 1,
        "positive g",
    )
    need(V.c1 > 8 * V.c2 and V.c0 - 4 * V.c1 + 16 * V.c2 > 0, "translation of g")
    need(2 * V.D * (V.A - 4 * V.B) > 4 * (V.D - V.B) ** 2, "translation R")
    need(V.A * V.c1 > V.c0 * V.D and V.B > V.A / 25, "support")
    print("Selected displaced row 0.7400", flush=True)


@lru_cache(None)
def projections():
    polys = [
        (1,),
        (0, 1),
        (0, 0, Q(1, 2)),
        (1, -2, 1),
        (0, 2, -2, Q(1, 2)),
        (0, 0, 0, Q(1, 6)),
    ]
    rows = []
    for n in (
        2350,
        2400,
        2500,
        2610,
        2650,
        2720,
        2800,
        2900,
        3000,
        3200,
        3384,
        3500,
        3700,
        4000,
        4300,
        4600,
    ):
        a = Q(n, 1000)
        el, eh = pc.exp_negative(a)
        rows.append(((1 + a) * eh, max(pc.truncated(a, p, el, eh) for p in polys)))
    return rows


p, P = Q(5, 4), Q(2500, 341)
m = [Q(i, 100) for i in [460, 305, 275, 275, 265, 305]]
A, C = P - m[0], p + P - m[2]
b0, b2 = Q(3, 5), -Q(29, 20)
h0, h2 = (-(C * b0 + b2) / (A * C - 1), -(b0 + A * b2) / (A * C - 1))
need(A * h0 - h2 == -b0 and -h0 + C * h2 == -b2 and A * C > 1, "original slope")
alpha = Q(67, 100)
M = m.copy()
M[2] += 2 * alpha - alpha**2 * (p + P - m[0])
M[3] += Q(12, 5) * alpha - alpha**2 * (p + P - m[1])
M[5] -= b0 * h0 + b2 * h2
slopes = [P, P, P - p * alpha**2, P - p * alpha**2, P, P - p * h2**2]


need(min(slopes) > 0, "positive slopes")


def verify(head, offsets):
    lo, hi, scale, K, m0, m1, m2, eo, ee = head
    need(0 <= lo < hi <= 385 and (hi - lo) % 5 == 0 and 1105 <= scale <= 1200, "domain")
    e, K = Q(scale - 1000, 1000), Q(K, 100000)
    need(
        K > 0 and min(M) > 0 and all(x + e * y >= K * x for x, y in zip(M, slopes)),
        "even prices",
    )
    new = [Q(t, 10**6) for t in (m0, m1, m2)]
    pr.pos(new, "mixed price")
    U = Q(hi, 1000) ** 2
    costs = [min(1, min(v + 100 * U * w / s for v, w in projections())) for s in S]
    bound = []
    for (i, j), z in zip([(0, 0), (0, 1), (1, 1)], [1909, 1935, 3463]):
        q = p * (i == j) - sum(t * g[i] * g[j] for t, g in zip([1, P, P], G)) / 10**6
        bound.append(
            Q(z, 10000)
            + e * q
            - sum(t * d[i] * d[j] for t, d in zip(costs, CLIP)) / 10**8
        )
    pr.pos([v - w for v, w in zip(bound, new)], "clipped charge")
    # On a subset of the support slabs we return a rank-one part of M.
    # This leaves at least RETAINED * J for the two mixed linear tests.
    pr.pos([(1 - RETAINED) * x - REBATE for x in new], "rank-one reserve")
    factor = 1 + 2 * max(0, U / Q(100489, 10**6) - 1)
    need(ee > 0 and K * ee**2 >= (31 * factor) ** 2, "even residual")
    need(eo > 0, "odd error")
    pr.pos(
        [
            eo**2 * x - (460 * factor) ** 2 * Q(y, 10000)
            for x, y in zip(new, [2033, 1744, 2947])
        ],
        "odd residual",
    )
    for eta, loss, *s in offsets:
        need(len(s) == 9 and min(s[6:]) > 0 and eta > loss > 0, "offsets")
        for z in [U, Q(lo, 1000) ** 2]:
            errors = sum(
                (abs(s[i] + z * s[i + 3]) + s[i + 6]) / 100000 for i in range(3)
            )
            need(11 * factor + Q(11, 10) * errors < loss, "scalar error")


def displacement(scale, u, v):
    """First two offsets in units 1e-8. Choose the third to keep the attack stationary."""
    e = Q(scale - 1000, 1000)
    u, v = Q(u, 10**8), Q(v, 10**8)
    w = e * p * h2 * v / (M[5] + e * P)
    c = C + e * p
    m5 = m[5] + e * P
    need((m5 - b0 * h0 - b2 * h2) * w == e * p * h2 * v, "stationarity")
    # Positive definite in the defender coordinates after imposing stationarity.
    q = A * u * u - 2 * u * v + c * v * v + 2 * w * (b0 * u + b2 * v) - m5 * w * w
    need(q >= 0, "shift price")
    return [R(z.numerator) / z.denominator for z in (u, v, w, q)]


def main():
    select(V, R, need)
    grid = [
        (z.exp() / V.rt2, a0, a2, a5, g, V.rt2 * w)
        for z, a0, a2, a5, g, w in V.visible_grid()
    ]
    cache = {}
    points = set()
    floor = R(10**6)
    with (HERE / "displaced_bands.txt").open(encoding="ascii") as f, (
        HERE / "displaced_lines.txt"
    ).open(encoding="ascii") as g, (HERE / "displaced_shifts.txt").open(
        encoding="ascii"
    ) as shifts:
        for i in range(N_BANDS):
            head = pr.integers(f)
            offsets = [pr.integers(f) for _ in range(2)]
            verify(head, offsets)
            lo, hi, scale, *weights = pr.integers(g)
            need([lo, hi, scale] == head[:3], "synchronization")
            table = []
            for _ in range(N_ANGLES):
                r, n, *data = pr.integers(g)
                need(
                    2 <= n <= 18
                    and len(data) == 2 * n
                    and data[n - 1] == 0
                    and min(data[n:]) > 0
                    and data[-1] >= 1000,
                    "line data",
                )
                mm, bb = data[:n], data[n:]
                need(all(x > y for x, y in zip(mm, mm[1:])), "slopes")
                cross = [Q(v - w, j - k) for j, k, w, v in zip(mm, mm[1:], bb, bb[1:])]
                need(
                    cross[0] > 0
                    and cross[-1] < 2048
                    and all(x < y for x, y in zip(cross, cross[1:])),
                    "line order",
                )
                table.append((r, mm, bb))
            costs = pr.angular.price(table, Q(hi, 1000), weights)
            need(max(costs) < RETAINED, "angular budget")
            print("through", hi, "upper ppm", 1 + int(max(costs) * 10**6), flush=True)
            lam = R(scale) / 1000
            for t, (eta, loss, *rest) in zip([690, 765], offsets):
                for n in range(lo, hi + 1, 5):
                    s = R(n) / 1000
                    if n not in cache:
                        cache[n] = D.gaussian(grid, s)
                    gap, y = row.saddle(cache[n], s, R(t) / 1000, lam, R(eta) / 10**6)
                    a, b, l, d0, d2 = pr.integers(shifts)
                    need([a, b, l] == [n, t, scale], "shift table")
                    u, v, w, cost = displacement(scale, d0, d2)
                    margin = (
                        gap
                        + (R(1000) / 1403 - V.target - lam * cost) * 10**6
                        - V.kq * (R(6) / 1000) ** 2 * 250000
                    )
                    need(margin > 10, f"margin {n} {t} {margin}")
                    for j, (offset, unit, x) in enumerate(
                        zip([-270, 82, 111], [86, 19, 20], [u, v, w])
                    ):
                        z = (10 * y[j] + 10000 * x - offset) / unit
                        residual = 100000 * z - rest[j] - s * s * rest[j + 3]
                        need(
                            abs(residual) < rest[j + 6],
                            f"offset {n} {t} {j} {residual} {rest[j+6]}",
                        )
                    points.add(scale * n)
                    floor = floor.min(margin.lower())
        need(not any(file.read().strip() for file in (f, g, shifts)), "end of data")
    nodes = sorted(points)
    need(
        nodes[0] == 0 and max(y - x for x, y in zip(nodes, nodes[1:])) <= 6000,
        "spacing",
    )
    need(
        (R(690) / 1000) ** 2 + (R(5) * nodes[-1] / 4000000) ** 2 > V.pi / 4, "endpoint"
    )
    print("amplitude nodes", len(nodes), "minimum margin in ppm", floor.str(8))


if __name__ == "__main__":
    main()
