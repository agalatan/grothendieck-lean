# research/higher-degree/code/bridge-codex-0ee5/gates.py
"""Keep the remote cubic coefficient fixed when eliminating the two quintics."""

from functools import lru_cache
from pathlib import Path
import sys
import json

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from peaks import lam, limit
from check import Q, E, PI4, C, H, PAD, stein, require, show
from flint import arb

eta = Q(341, 2500)
eps = Q(4, 5)
glo = Q(1000, 1403) - Q(3, 10**5)
split = Q(34, 100)
end = Q(69, 100)
local = Q(722, 1000)


def displaced(left=Q(67, 100), upper=Q(56, 100)):
    sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
    import displaced as d

    V, D, R = d.V, d.D, d.R
    d.select(V, R, d.need)
    lines = (d.HERE / "displaced_bands.txt").read_text().splitlines()
    require(list(map(int, lines[21].split()))[:3] == [355, 360, 1118])
    require(int(lines[22].split()[0]) == 1844)
    require(
        "360 690 1118 -1126336 533527"
        in (d.HERE / "displaced_shifts.txt").read_text().splitlines()
    )
    grid = [
        (z.exp() / V.rt2, f, g, j, k, V.rt2 * w)
        for z, f, g, j, k, w in V.visible_grid()
    ]
    s, r, t = R(360) / 1000, R(1118) / 1000, R(end)
    u, v, w, cost = d.displacement(1118, -1126336, 533527)
    gap, y = d.row.saddle(D.gaussian(grid, s), s, t, r, R(1844) / 10**6)
    G = V.target - gap / 10**6 + r * cost
    b = r * (V.ell + y[0] / 1000 + R(28) / 100 * s**2 + u)
    a = r * (V.nu + y[2] / 1000 - R(17) / 100 * s**2 + w)
    require(G < R(7127) / 10000 and b < R(733) / 1000 and abs(a) < R(1) / 100)
    require(abs(d.h0) < d.Q(15, 100))
    frozen = Q(1118, 1000) * Q(360, 1000) / eps
    shift = Q(733, 1000) + Q(15, 100) * (eta + Q(1, 100))
    require(0 < left <= end and Q(42, 100) < upper)
    val = (
        Q(7127, 10000)
        + (end - left) * (2 * shift - end - left)
        + eps * max((z - frozen) ** 2 for z in [Q(42, 100), upper])
    )
    require(val < local, show(val))
    print("Displaced trial verified", show(val), flush=True)


def coefficients(l, cubic=E):
    rate = (1 - l) * cubic + l * eps
    price = l * eta
    weight = (rate - price) / (H - C)
    loss = price - weight * C
    require(0 < weight <= 1 and 0 <= loss and 0 < price < rate < 1)
    return rate, price, weight, (price + loss) / weight


@lru_cache(None)
def gate(i, sigma):
    data, _ = stein.row(i)
    return (
        *data[:2],
        *data[6:12],
        *[sigma * t for t in (1 + data[12], data[13], data[14])],
    )


def schur(coeffs, reserve):
    L, B, a, c, d, e, f, g, x, y, z = coeffs
    e += reserve
    g += reserve
    det = e * g - f * f
    require(e > 0 and det > 0)

    def pairing(p, q, r, s):
        return (g * p * r + e * q * s - f * (p * s + q * r)) / det

    k = H - a + pairing(c, d, c, d)
    require(k >= 0)
    return L, B, k, x - pairing(c, d, y, z), pairing(y, z, y, z)


def trials(raw):
    prices = {i: [(Q(0), stein.source(i)[6][0] + PAD)] for i in [1, 2, 3]}
    for i, s, p in stein.prices(raw):
        prices[i].append((s, p - stein.source(i)[4] * s**2))
    return prices


def cover(prices, *, cubic=E, weight=lam, cap=limit):
    require(arb.pi() / 4 < arb(PI4) and arb.pi().sqrt() / 2 < arb(stein.MU))
    require((1 - weight) * (split**2 + cubic * PI4) + weight * glo < cap)
    require(split**2 + Q(82, 100) ** 2 > PI4)
    require(split == Q(34, 100) and end == Q(69, 100))
    lighter = Q(35, 100)
    share = (weight - lighter) / (1 - lighter)
    require(0 < share < 1 and (1 - share) * lighter + share == weight)
    # The standalone Lean checker verifies these same four ranges.
    boxes = [
        (340, 670, 0, 820, weight),
        (670, 690, 0, 420, weight),
        (670, 690, 420, 560, lighter),
        (670, 690, 560, 820, weight),
    ]
    used = set()
    stats = []
    logs = []
    for tl, th, ul, uh, l in boxes:
        e, j, A, reserve = coefficients(l, cubic)
        bound = cap if l == weight else (cap - share * local) / (1 - share)
        log = []
        logs.append(log)

        def select(i, u):
            L, B, k, v, c = schur(gate(i, Q(1)), reserve)
            s, P = min(
                prices[i],
                key=lambda pair: pair[1] + c * pair[0] ** 2 - 2 * v * pair[0] * u,
            )
            return L, B, k, v * s, P + c * s * s, (i, s, P)

        def visit(t0, t1, u0, u1, depth):
            if t0**2 + u0**2 > PI4:
                log.append("outside")
                return
            t, u = (t0 + t1) / 2, (u0 + u1) / 2
            opts = [select(i, u) for i in [1, 2, 3]]
            best = None
            for row, other in zip(opts, opts[1:]):
                L, B, k, v, P = [x - y for x, y in zip(row[:5], other[:5])]
                offset = P - 2 * L * t + k * u**2 - 2 * v * u
                x = -((e + j) * offset + 4 * A * other[1] * B) / (4 * B**2)
                x = min(Q(1), max(Q(0), x / A))
                i, s1, p1 = row[5]
                h, s2, p2 = other[5]
                one, two = gate(i, s1), gate(h, s2)
                for step in (0, -1, 1, -2, 2, -3, 3, -4, 4, -5, 5, -6, 6, -7, 7, -8, 8):
                    # Search only. The Schur complement below always uses this same weight.
                    a = min(Q(1), max(Q(0), Q(round(x * 20) + step, 20)))
                    if step and not 0 < a < 1:
                        continue
                    mix = [a * r + (1 - a) * v for r, v in zip(one, two)]
                    L, B, k, v, C0 = schur(mix, reserve)
                    P = a * p1 + (1 - a) * p2 + C0
                    mx = (
                        j
                        + A * P
                        + 2 * (A * B) ** 2 / (e + j)
                        + max((1 - j) * t * t - 2 * A * L * t for t in (t0, t1))
                        + A * max(k * u * u - 2 * v * u for u in (u0, u1))
                    )
                    if mx < bound:
                        if a == 0:
                            row = other
                        if a == 1:
                            other = row
                        for r in [row, other]:
                            used.add((r[5][0], int(1000 * r[5][1])))
                        log.append((*row[5], *other[5], a))
                        stats.append((mx - bound, t, u))
                        return
                    best = mx if best is None else min(best, mx)
            require(depth < 40, (show(t), show(u), show(best), show(bound)))
            if t1 - t0 > u1 - u0:
                log.append("t")
                visit(t0, t, u0, u1, depth + 1)
                visit(t, t1, u0, u1, depth + 1)
            else:
                log.append("u")
                visit(t0, t1, u0, u, depth + 1)
                visit(t0, t1, u, u1, depth + 1)

        visit(*[Q(z, 1000) for z in [tl, th, ul, uh]], 0)
    print(
        "Schur rectangles", len(stats), "worst slack", show(-max(stats)[0]), flush=True
    )
    print("Scales", sorted(used), flush=True)
    return logs


def run(*, cubic=E, weight=lam, cap=limit):
    displaced()
    records = json.loads((HERE / "tests.json").read_text())
    records.extend(
        x for x in json.loads((stein.HERE / "tests.json").read_text()) if x["row"] == 3
    )
    return cover(trials(records), cubic=cubic, weight=weight, cap=cap)


if __name__ == "__main__":
    run()
