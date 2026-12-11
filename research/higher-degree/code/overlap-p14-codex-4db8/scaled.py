#!/usr/bin/env python3
"""Degree-five game above P14. Agent-ID: codex-4db8, #1287."""
from fractions import Fraction as Q
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parents[1] / "coupled-p14-codex-4db8" / "diffuse.py"
spec = importlib.util.spec_from_file_location("d", src)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
V, R, rt2 = D.V, D.R, D.rt2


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
    G = [[410, -83], [90, 94], [95, -16]]
    q = [[2060, 1715], [1715, 2870]]
    A = [
        [
            p * int(i == j)
            - sum(co * f[i] * f[j] for co, f in zip([Q(1), P, P], G)) / 1000000
            - gain * q[i][j] / 10000
            for j in range(2)
        ]
        for i in range(2)
    ]
    D.need(A[0][0] > 0 and A[0][0] * A[1][1] > A[0][1] ** 2, "mixed price")
    print("All seven price comparisons pass.", flush=True)


p, P = V.p, V.P
k, h, j = -R(1), R(3) / 5, -R(29) / 20


def saddle(vals, sigma, t, r, chi):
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
    charge = chi * u * u / 16000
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


def cover(z):
    """Cover both t endpoints of each interval and the entire allowed sigma interval."""
    floor = R(1_000_000)
    rows = [834936] + list(range(835000, 886227, 500)) + [886227]
    count = 0
    for x, y in zip(rows, rows[1:]):
        t0, t1 = R(x) / 10**6, R(y) / 10**6
        lam = R(1) if x < 840000 else 1 + R(3) * (x + y - 1680000) / 4000000
        D.need(lam >= 1 and lam < R(107) / 100, "scale")
        upper = R(16) / 25 * (V.pi / 4 - t0 * t0) / (lam * lam)
        prior = None
        for i in sorted(z):
            sigma = R(i) / 1000
            D.need(0 <= i <= 260, "variance budget")
            current = [saddle(z[i], sigma, t, lam, 42) for t in (t0, t1)]
            for gap, (a, b, c) in current:
                e = lam - 1
                D.need(abs(a + 16 - 260 * e) < 2, "visible offset")
                D.need(abs(b - R(735) / 100 - 8 * e) < R(7) / 10, "cubic offset")
                D.need(abs(c - R(86) / 10 + 2 * e) < R(53) / 100, "quintic offset")
            if prior is not None:
                D.need(sigma > s0, "positive mesh")
                count += 1
                for gap, _ in prior + current:
                    lower = gap - V.kq * lam * lam * (sigma - s0) ** 2 * 250000
                    D.need(lower > R(4) / 10, f"margin at {x},{i}: {lower}")
                    floor = floor.min(lower.lower())
            else:
                D.need(i == 0, "missing zero")
            s0, prior = sigma, current
            if sigma * sigma > upper:
                break
        D.need(prior is not None and s0 * s0 > upper, "incomplete sigma cover")
    print(
        len(rows) - 1,
        "intervals,",
        count,
        "rectangles, lower margin in ppm",
        floor.str(7),
    )


def main():
    prices()
    grid = [
        (z.exp() / rt2, a0, a2, a5, g, rt2 * w)
        for z, a0, a2, a5, g, w in V.visible_grid()
    ]
    nodes = [
        0,
        8,
        16,
        25,
        32,
        40,
        48,
        55,
        60,
        65,
        70,
        75,
        78,
        82,
        85,
        88,
        91,
        94,
        97,
        100,
    ]
    nodes += list(range(102, 117, 2)) + [115, 118, 119]
    nodes += list(range(120, 136, 2)) + list(range(136, 181)) + list(range(182, 204, 2))
    nodes += list(range(204, 222, 3)) + [222, 226, 230, 234, 238, 240]
    values = {i: D.gaussian(grid, R(i) / 1000) for i in sorted(nodes)}
    # At t=.86 the old scale fails even with no entropy error.
    t, s = R(86) / 100, R(16) / 100
    D.need(s * s < R(16) / 25 * (V.pi / 4 - t * t), "control amplitude")
    D.need(saddle(values[160], s, t, R(1), 0)[0] < -69, "unscaled control")
    cover(values)


if __name__ == "__main__":
    main()
