#!/usr/bin/env python3
"""Degree-five game, intermediate amplitudes. Agent-ID: codex-4db8, #1289."""
from fractions import Fraction as Q
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parents[1] / "coupled-p14-codex-4db8" / "diffuse.py"
spec = importlib.util.spec_from_file_location("d", src)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
V, R, rt2 = D.V, D.R, D.rt2


def select(V, R, need):
    """Use only the five visible parameters. The old H8GEN curvature is not assumed."""
    row = [804967, 138013, -81155, -45661, 17043]
    need(V.ROWS[6]["ints"] == row, "base row parameters")
    V.ell, V.beta, V.a, V.b, V.nu = (R(n) / 10**6 for n in row)
    V.A, V.B, V.D = 1 + V.a, -V.a + V.b / V.rt2, -V.a - V.b / V.rt2
    V.c0 = V.ell - 2*V.beta + V.rt3*V.nu
    V.c1 = V.beta - V.rt3*V.nu
    V.c2 = V.nu / (2*V.rt3)
    V.kq = V.p - V.P * (V.a**2 + V.b**2)
    need(V.kq > 0 and 0 < V.B < V.D < 1 and 4*V.D < V.A < 1, "tilt")
    need(V.c0 > R(55)/100 and V.c1 > 0 and V.c2 > 0 and V.c0+V.c1+V.c2 < 1, "positive g")
    need(V.c1 > 8*V.c2 and V.c0 - 4*V.c1 + 16*V.c2 > 0, "translation of g")
    need(2*V.D*(V.A - 4*V.B) > 4*(V.D - V.B)**2, "translation of R")
    need(V.A*V.c1 > V.c0*V.D and V.B > V.A/20, "support growth")


select(D.V, D.R, D.need)
print("Selected intermediate row 0.8200", flush=True)


def prices():
    """Compute each slope in the scale increment, relative to its original price."""
    p, P = Q(5, 4), Q(2500, 341)
    m = [Q(i, 100) for i in [460, 305, 275, 275, 265, 305]]
    a, c = P - m[0], p + P - m[2]
    k, h, j = -1, Q(3, 5), -Q(29, 20)
    det = a * c - k * k
    h0, h2 = (k * j - c * h) / det, (k * h - a * j) / det
    z = Q(67, 100)
    M = m[:]
    M[2] += 2 * z - z * z * (p + P - m[0])
    M[3] += Q(12, 5) * z - z * z * (p + P - m[1])
    M[5] -= h * h0 + j * h2
    sl = [P, P, P - p * z * z, P - p * z * z, P, P - p * h2 * h2]
    gain = Q(159, 100)
    D.need(min(M) > 0 and min(x / y for x, y in zip(sl, M)) > gain, "six even prices")
    G = [[412, -122], [128, 1], [15, 127]]
    q = [[1890, 1739], [1739, 2780]]
    m_lower = [[2033, 1744], [1744, 2947]]
    A = [
        [
            (p * int(i == j)
             - sum(co * f[i] * f[j] for co, f in zip([Q(1), P, P], G)) / 1000000
            ) * Q(15, 1000) + Q(q[i][j] - m_lower[i][j], 10000)
            for j in range(2)
        ]
        for i in range(2)
    ]
    D.need(A[0][0] > 0 and A[0][0] * A[1][1] > A[0][1] ** 2, "mixed price")
    print("All seven price comparisons pass.", flush=True)


p, P = V.p, V.P
k, h, j = -R(1), R(3) / 5, -R(29) / 20


def saddle(vals, sigma, t, r, eta):
    psi, a0, a2, a5 = vals
    u = sigma * sigma
    a, c = P - R(460) / 100, p * r + P - R(275) / 100
    m5 = R(305) / 100 + (r - 1) * P
    g5 = a5 - 2 * r * P * V.nu
    b0, b2 = a0 - 2 * t + h * g5 / m5, a2 + 2 * r * p * rt2 * V.beta + j * g5 / m5
    b00, b02, b22 = a + h * h / m5, k + h * j / m5, c + j * j / m5
    delta = b00 * b22 - b02 * b02
    D.need(delta > r * b22 and b22 > 0, "t convexity")
    d0, d2 = (b02 * b2 - b22 * b0) / (2 * delta), (b02 * b0 - b00 * b2) / (2 * delta)
    x5 = (g5 + 2 * h * d0 + 2 * j * d2) / (2 * m5)
    scalar = g5 * g5 / (4 * m5) + (d0 * b0 + d2 * b2) / 2
    charge = 42 * eta * u * u / 16
    base = (
        t * t / r
        - 2 * V.ell * t
        + r * (2 * p * V.beta**2 - P * V.nu**2 - V.kq * u)
        + psi
    )
    return (V.target - r * (base + scalar + charge)) * 10**6, (
        (d0 - R(28) / 100 * u) * 1000,
        (d2 + R(14) / 100 * u) * 1000,
        (x5 + R(17) / 100 * u) * 1000,
    )


BANDS = [
    (0, 200, 824892, 300),
    (200, 250, 824892, 300),
    (250, 270, 824892, 300),
    (270, 285, 818000, 300),
    (285, 300, 810000, 300),
    (300, 317, 801000, 250),
]


def main():
    prices()
    r = R(1015) / 1000
    D.need(R(16) / 25 * (V.pi / 4 - (R(79) / 100)**2) < (r * 317 / 1000)**2,
           "maximum radius")
    floor = R(10**6)
    count = 0
    grid = [(z.exp() / rt2, a0, a2, a5, g, rt2*w)
            for z, a0, a2, a5, g, w in V.visible_grid()]
    cache = {}
    last = 0
    for lo, hi, tn, eps in BANDS:
        D.need(lo == last and 0 <= lo < hi <= 317, "band")
        D.need(tn == 824892 or (R(tn) / 10**6)**2 + (R(5)/4*r*lo/1000)**2 > V.pi/4,
               "upper amplitude")
        last = hi
        prev = None
        for i in [*range(lo, hi, 5), hi]:
            s = R(i)/1000
            u = s*s
            if i not in cache:
                cache[i] = D.gaussian(grid, s)
            gaps = []
            for t, eta in [(790000, 95), (tn, eps)]:
                gap, (a, b, c) = saddle(cache[i], s, R(t)/10**6, r, R(eta)/10000)
                y = R(t - 790000)/34892
                D.need(abs(a + R(339)/10 - 23*u - R(1344)/100*y) < R(81)/100, "offset 0")
                D.need(abs(b - R(723)/100 - R(5)/2*u - R(263)/100*y) < R(72)/100, "offset 2")
                D.need(abs(c - R(95)/10 - 24*u - R(1345)/1000*y) < 1, "offset 5")
                gaps.append(gap)
            if prev is not None:
                count += 1
                for gap in prev + gaps:
                    margin = gap - V.kq * r**2 * (s-prior)**2 * 250000
                    D.need(margin > 10, f"margin at {i}: {margin}")
                    floor = floor.min(margin.lower())
            prev, prior = gaps, s
        print("Through", hi, "minimum margin in ppm", floor.str(8), flush=True)
    D.need(last == 317, "last endpoint")
    print(count, "rectangles and", len(cache), "nodes")


if __name__ == "__main__":
    main()
