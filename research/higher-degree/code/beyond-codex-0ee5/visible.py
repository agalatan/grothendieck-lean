# research/higher-degree/code/beyond-codex-0ee5/visible.py
"""Bound the support of a trial with a visible fifth-order term."""

from pathlib import Path
import sys
from flint import fmpq as Q, arb

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "two-bounds-codex-0ee5"))
from supports import N, K, M, D, LIMIT, tables, require, ceil, up, bound, MU


def profile(row):
    t, f, a, d, c, r = row[:6]
    return (*[Q(x, 1000) for x in (t, f, a, d, c)], Q(r, 100000))


def knots(row):
    T, F, A, d, c, R = profile(row)
    require(
        0 < T <= 2
        and abs(F) <= Q(3, 10)
        and abs(R) <= Q(1, 10)
        and 0 <= c <= d <= A <= 1
    )
    # On r > 5 use r <= r²/5, then integrate powers of x = r².
    require(LIMIT == 7 and len(tables()[1]) == 5 * N + 1)
    mass = [arb(-25).exp()]
    for k in (1, 2, 3):
        mass.append(25**k * mass[0] + k * mass[-1])
    tail = 2 * (
        7 * mass[0] + (14 + Q(3, 5)) * mass[1] + mass[2] / 10 + 3 * mass[3] / 500
    )
    require(tail < arb(Q(1, 10**7)))
    angles, g = tables()
    vals = []
    coeff = arb(R) / arb(12).sqrt()
    for k in range(len(g)):
        r = Q(k, N)
        b = r + Q(1, N)
        val = r * (T + F * (r * r - 2) + coeff * (r**4 - 6 * r * r + 6))
        err = (6 * abs(F) * b + abs(coeff) * (20 * b**3 + 36 * b)) / (8 * N * N)
        vals.append(
            (up(abs(val) + err), A - d + (d + c) * r * r, A - d + (d - c) * r * r)
        )
    for k in range(M * LIMIT + 1):
        y = Q(k, M)
        z = sum(
            weight * sum(bound(h, ceil(D * y * p), ceil(D * y * q), s) for s in angles)
            for (h, p, q), weight in zip(vals, g)
        )
        yield y, Q(z, K * D**2) + Q(1, 10**7)


def verify(row):
    *_, B, C, j = row
    B, C, J = map(lambda x: Q(x, 10**6), (B, C, j))
    T, F, a, d, c, R = profile(row)
    require(B >= 0 and C >= 0 and B + 2 * C * LIMIT >= 2 * (a + c))
    cap = (
        max(z - B * y - C * y * y for y, z in knots(row)) + C / (4 * M * M) + MU * B + C
    )
    require(cap < J, (row, cap))
    return T, F, a, d, c, R, J
