# research/higher-degree/code/two-bounds-codex-0ee5/supports.py
"""Quintic tests for the mass of the half-difference. Agent-ID: codex-0ee5, #1298."""

from math import sqrt, isqrt
from flint import fmpq as Q, arb, ctx
from stein import require, MU
from functools import lru_cache

ctx.prec = 144
D = 10**12
N = 90
K = 14
M = 12
LIMIT = 7
# T, F, a, d, c in thousandths. B,C in millionths. J in millionths.
DATA = [
    (1057, -107, 211, 122, 61, 28019, 51823, 1149573),
    (1176, -93, 273, 137, 70, 34986, 72093, 1366217),
    (1127, -55, 283, 143, 75, 37508, 84315, 1279324),
    (1051, -111, 183, 97, 50, 35869, 36631, 1129797),
    (1105, -124, 193, 112, 44, 36428, 37264, 1226257),
    (1120, -105, 306, 59, 38, 134109, 69573, 1354044),
    (980, -170, 94, 0, 0, 47721, 12322, 1034589),
    (1200, -180, 250, 0, 0, 108508, 52757, 1501719),
]


def profile(i):
    t, d, a, u, v, _, _, j = DATA[i]
    return (*[Q(x, 1000) for x in (t, d, a, u, v)], Q(j, 10**6))


def up(x):
    return int((D * x).upper().ceil().unique_fmpz())


def ceil(x):
    return int(-((-x.p) // x.q))


@lru_cache(None)
def tables():
    pi = arb.pi()
    y = [(pi * j / K).sin() for j in range(K + 1)]
    angles = []
    for i, (l, r) in enumerate(zip(y, y[1:])):
        m = arb(1) / 2 - K * (r - l) / (2 * pi)
        m2 = (
            arb(3) / 8
            - K * (r - l) / (2 * pi)
            + K * ((2 * pi * (i + 1) / K).sin() - (2 * pi * i / K).sin()) / (16 * pi)
        )
        angles.append((-up(-m), up(m), up(m2 - m * m)))
    x = [(arb(j) / N).erf() for j in range(N * 5 + 1)]
    m = (
        [arb(1)]
        + [(r - l) * N * pi.sqrt() / 2 for l, r in zip(x, x[1:])]
        + [arb(-25).exp()]
    )
    g = [up(a - b) for a, b in zip(m, m[1:])]
    require(min(g) >= 0 and all(0 <= a <= b <= D and u > 0 for a, b, u in angles))
    return angles, g


def trial(v, p, n, s):
    # A binary64 proposal for j. Every positive rational gives a valid bound.
    u = (p / D) ** 2 * (1 - s / D) + (n / D) ** 2 * (s / D)
    a = (v / D) ** 2 - u
    b = (v / D) * (n / D) * sqrt(s / D)
    l, h = 0.0, 1.0
    for _ in range(19):
        x = (l + h) / 2
        g = sqrt(x * (1 - x))
        j = sqrt(max(0, u + a * x + 2 * b * g))
        if a * g + b * (1 - 2 * x) > j * g:
            l = x
        else:
            h = x
    return max(1, round(j * D))


def bound(v, p, n, angles):
    if p == n == 0:
        return (v * v + D - 1) // D if v <= D else 2 * v - D
    l, s, var = angles
    j = trial(v, p, n, s)
    require(j > 0)
    x = v * v
    gap = p * p - n * n
    require(gap >= 0 and n >= 0)
    lo = p * p - (gap * s + D - 1) // D
    hi = p * p - gap * l // D
    rad = max((x - lo - j * D) ** 2, (x - hi - j * D) ** 2)
    rad += (gap**2 * var + 4 * x * n * n * s + D - 1) // D
    root = isqrt(rad) + 1
    return j + (x + hi - j * D + root + 2 * j - 1) // (2 * j)


def knots(i):
    T, F, A, u, v, J = profile(i)
    require(0 < T <= Q(13, 10) and abs(F) <= Q(1, 5) and 0 <= v <= u <= A <= Q(1, 2))
    angles, g = tables()
    vals = []
    for k in range(len(g)):
        r = Q(k, N)
        h = abs(r * (T + F * (r * r - 2))) + 3 * abs(F) * (r + Q(1, N)) / (4 * N * N)
        vals.append((ceil(D * h), A - u + (u + v) * r * r, A - u + (u - v) * r * r))
    for k in range(M * LIMIT + 1):
        y = Q(k, M)
        z = sum(
            weight * sum(bound(h, ceil(D * y * p), ceil(D * y * q), s) for s in angles)
            for (h, p, q), weight in zip(vals, g)
        )
        yield y, Q(z, K * D**2) + (u + v) * y / (2 * N * N) + Q(3, 10**8)


def check(i):
    *_, br, cr, j = DATA[i]
    B, C = Q(br, 10**6), Q(cr, 10**6)
    T, F, A, u, v, J = profile(i)
    require(B >= 0 and C >= 0 and B + 2 * C * LIMIT >= 2 * (A + v))
    cap = max(z - B * y - C * y * y for y, z in knots(i)) + C / (4 * M * M) + MU * B + C
    require(cap < J, (i, cap))
    print("support", i, "<", J, flush=True)


if __name__ == "__main__":
    for i in range(len(DATA)):
        check(i)
