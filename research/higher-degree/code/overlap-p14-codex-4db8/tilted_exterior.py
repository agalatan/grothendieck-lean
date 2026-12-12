#!/usr/bin/env python3
"""Exterior of the tilted .60 row following SUPPORT §2. Agent-ID: codex-4db8 (#1289)."""
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("tilted", Path(__file__).with_name("tilted.py"))
tilt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tilt)
V, R, need = tilt.V, tilt.R, tilt.need
p, P, rt2, rt3 = V.p, V.P, V.rt2, V.rt3
m0, m1, m2, m4, m5 = (R(n) / 100 for n in (460, 305, 275, 265, 305))
k, h, j = -R(1), R(60) / 100, -R(145) / 100


def exterior():
    tilt.select(V, R, need)
    tilt.exterior()
    G, d = tilt.G, tilt.CLIP
    B, r0, grid = R(53) / 16, R(13) / 4, 1024
    ir = 3328
    n1 = p - P * R("0.05") ** 2
    need(n1 > 1 and V.D >= V.B > 0 and V.c0 > 0 and V.c2 > 0, "tilt constants")
    n2 = p - P * R("0.075") ** 2
    n3 = p - R("0.45") ** 2 - P * R("0.07") ** 2
    need(min(n2, n3) > 1, "minus norms")
    need(V.A * V.c1 > V.c0 * V.D, "monotone quotient")

    def f(r):
        return r * (V.c0 + V.c1 * r * r + V.c2 * r**4) / (V.A + V.D * r * r)

    def columns(r):
        # The two mixed forms have separate frequency-zero and frequency-two parts.
        # Complex conjugation flips only the latter for imaginary coefficients.
        t = r * r
        l = (t - 2) / rt2
        l5 = (t * t - 6 * t + 6) / (2 * rt3)
        w = r * (1 + R("0.075") * l) / n2.sqrt()
        A = [r, r, r * l, r * l, r**3 / R(6).sqrt(), r * l5]
        L2 = (t * t - 4 * t + 2) / 2
        B0 = [
            t - 1 + R(G[0][0]) / 1000 + R(G[1][0]) / 1000 * L2,
            R(G[0][1]) / 1000 + R(G[1][1]) / 1000 * L2,
        ]
        B2 = [
            R(G[2][0]) / 1000 * t * (t - 3) / R(6).sqrt(),
            t / rt2 + R(G[2][1]) / 1000 * t * (t - 3) / R(6).sqrt(),
        ]
        F = [w, r * (l + R("0.45") + R("0.07") * l5) / n3.sqrt()] + [
            x / P.sqrt() for x in (R(1), t / rt2, t - 1, t * (t - 3) / R(6).sqrt(), t / rt2, L2)
        ]
        Z = r * (1 + R(5) / 100 * l)
        return (A + B0 + B2, A + B0 + [-x for x in B2], [Z / n1.sqrt()] + F, [Z] + F)

    freq = [[1, -1, 1, -1, 3, 1, 0, 0, 2, 2]] * 2 + [[1, -1, 1, 0, 2, 0, 2, -2, 0]] * 2
    diag = [[P - x for x in (m0, m1, m2, m2, m4, m5)] + [p, p]] * 2 + [[R("1.04")] * 9] * 2
    cost = [
        [[z if i == j else R(0) for j in range(len(row))] for i, z in enumerate(row)]
        for row in diag
    ]
    for i, j0, v in [(2, 0, k), (3, 1, -R("1.2")), (5, 0, h), (5, 2, j)]:
        cost[0][i][j0] = cost[1][i][j0] = v

    cost[2][2][0] = R(".1237")
    cost[3][2][0] = R(".0527")
    cost[2][0][0] += R(".02") / (R("1.8") * n1)
    for K in cost[2:]:
        K[1][1] += R(".02") / (R("1.4") * n2)
    om = R(1)
    cost[3][0][0] = R(".004") + sum(
        R(z) / ((R(a) ** 2 + om**2).sqrt() + R(a))
        for z, a in [(".88802", ".683"), ("1.29406", ".789")]
    )
    for i, j0, v, sgn in [
        (3, 5, 318, 1),
        (3, 8, -907, 1),
        (5, 8, -1265, 1),
        (4, 6, -1800, 1),
        (3, 4, 660, -1),
        (3, 6, -278, -1),
        (5, 6, -1793, -1),
        (4, 8, -733, -1),
    ]:
        cost[2][j0][i] = R(v) / 10000
        cost[3][j0][i] = R(v * sgn) / 10000
    need(f(B) ** 2 > R("1.35"), "clipped prices saturated")

    M = [[286, 151], [151, 177]]

    rr = [R(1), -rt2]
    hh = [R(".0826"), R(".097")]
    for i in range(2):
        for j0 in range(i + 1):
            v = (
                R("1.04")
                * (
                    int(i == j0) * p
                    - sum(a0 * g[i] * g[j0] / 10**6 for g, a0 in zip(G, [R(1), P, P]))
                )
                - R(M[i][j0]) / 1000
                + R(".02") * 60 / 76 * rr[i] * rr[j0] / 3
            )
            v += sum((1 - R(c0) / 10000) * z[i] * z[j0] / 10**8 for z, c0 in zip(d, [8393, 3362]))
            cost[0][6 + i][6 + j0] = v - hh[i] * hh[j0] / (4 * R(".019"))
            cost[1][6 + i][6 + j0] = v
    # For arbitrary q the clipping increment is smallest at q=0.
    # After completing the q-square, both plus blocks and both minus
    # blocks then dominate I/2 by strict diagonal dominance.
    for block, price in enumerate(cost):
        for i in range(len(price)):
            row = []
            for j0 in range(len(price)):
                a = price[max(i, j0)][min(i, j0)]
                if block < 2 and i >= 6 and j0 >= 6:
                    a -= R(sum(z[i - 6] * z[j0 - 6] for z in d)) / 10**8
                row.append(a)
            need(
                row[i] > R(1) / 2 + sum(abs(z) for j0, z in enumerate(row) if i != j0),
                "coefficient cutoff",
            )
    need(sum(z * z for g in G for z in g) < 10**6, "mixed column norm")
    need(
        1 + R(".05") ** 2 < 2 and 1 + R(".075") ** 2 < 2 and 1 + R(".45") ** 2 + R(".07") ** 2 < 2,
        "three minus columns",
    )
    need(2 * R(6).sqrt() + 2 * rt2 < 8, "norm cutoff at 16")
    L = (V.A + V.B * r0 * r0) * f(r0) / r0
    mass, peak = [R(0)] * 4, [R(0)] * 4
    need(r0 * grid == ir and 0 < r0 < B, "aligned split")
    # Fourier expansion of the Poisson majorant inside the radial split.
    # The outer integral uses weighted Cauchy and a separate supremum.
    for i in range(5 * grid):
        r = (R(i) + R(1) / 2 + R(0, R(1) / 2)) / grid
        density = (-(r * r)).exp()
        cols = columns(r)
        if i < ir:
            ratio = f(r) / f(B)
            need(ratio < 1, "Poisson parameter")
            w = r * density / (grid * (V.A + V.B * r * r) * f(B))
            fourier = [
                w * (int(d == 0) + (-ratio) ** d) / (1 - ratio * ratio).sqrt() for d in range(7)
            ]
            for m, (v, deg) in enumerate(zip(cols, freq)):
                for a0, x in enumerate(v):
                    for b0, y in enumerate(v):
                        # Both parts charge the same coordinate, even on the diagonal.
                        i0 = a0 - 2 if m < 2 and a0 >= 8 else a0
                        j0 = b0 - 2 if m < 2 and b0 >= 8 else b0
                        if i0 >= j0:
                            cost[m][i0][j0] -= x * y * fourier[abs(deg[a0] - deg[b0])]
        else:
            for m, v in enumerate(cols):
                if m < 2:
                    v = v[:6] + [abs(v[a]) + abs(v[a + 2]) for a in [6, 7]]
                val = (
                    density
                    * sum(x * x / (9 if m < 2 and k0 < 6 else 1) for k0, x in enumerate(v))
                    / L
                )
                peak[m] = peak[m].max(val)
                mass[m] += 2 * r * val / grid

    # Beyond T=25, each merged column has modulus at most 2 T^(5/2).
    tail = R(40) / L * R(-25).exp()
    for m, M in enumerate(cost):
        cap = (
            peak[m].max(tail * 25**5)
            + mass[m]
            + tail * 120 * sum(R(25) ** i / z for i, z in enumerate([1, 1, 2, 6, 24, 120]))
        )
        for i in range(len(M)):
            M[i][i] -= cap * (9 if m < 2 and i < 6 else 1)
            need(M[i][i] > 0, f"exterior pivot {m}, {i}")
            for a0 in range(i + 1, len(M)):
                for b0 in range(i + 1, a0 + 1):
                    M[a0][b0] -= M[a0][i] * M[b0][i] / M[i][i]
    print("Four exterior Gram bounds pass.", B, r0, flush=True)


if __name__ == "__main__":
    exterior()
