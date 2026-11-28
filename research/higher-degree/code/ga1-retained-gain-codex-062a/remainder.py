"""Uniform Taylor and defender-gradient errors at the fixed gA1 trial."""

from itertools import pairwise
from math import factorial

from flint import arb, arb_poly


def weights(order, lo, hi):
    """Integrals of the cardinal polynomials on [lo, hi] against exp(-t)."""

    def tail(j, t):
        if t is None:
            return arb(0)
        return (-arb(t)).exp() * sum(
            arb(t**k) * factorial(j) / factorial(k) for k in range(j + 1)
        )

    raw = [tail(j, lo) - tail(j, hi) for j in range(order + 1)]
    result = []
    for i in range(order + 1):
        p = arb_poly([1])
        for j in range(order + 1):
            if j != i:
                p = p * arb_poly([-j, 1]) * (arb(1) / (i - j))
        result.append(sum(p[j] * raw[j] for j in range(order + 1)))
    return result


def radial_moments(row, x):
    pi = row.pi
    a, b, c, d, e, f, g = x

    def values(t, s):
        k = (t - 2) / row.sqrt2
        u = a * (s * s - 4 * s + 2) / 2 + (b * k + f) * (s - 1)
        v = c * s * (s - 3) / arb(6).sqrt() + (d * k + g) * s / row.sqrt2
        w = e * t * s / row.sqrt12
        norm = u * u + v * v + w * w
        return (
            pi * t * norm / 2,
            3
            * pi
            * t
            * t
            * (norm * norm + 2 * u * u * (v + w) * (v + w) + 2 * v * v * w * w)
            / 8,
        )

    cells = [0, 1, 2, 3, 4, 5, 6, 8, 10, 13, 17, 22, 30, None]
    grid = [[values(arb(t), arb(s)) for s in range(9)] for t in range(7)]
    radial = [weights(6, lo, hi) for lo, hi in pairwise(cells)]
    remote = [weights(8, lo, hi) for lo, hi in pairwise(cells)]
    cubic, quartic = arb(0), arb(0)
    for lo, wt in zip(cells, radial):
        lower = 1 + row.a + (-row.a + row.b / row.sqrt2) * lo
        for ws in remote:
            u2, u4 = (
                sum(wt[i] * ws[j] * grid[i][j][k] for i in range(7) for j in range(9))
                / lower ** (1 + 2 * k)
                for k in (0, 1)
            )
            cubic += (u2.upper() * u4.upper()).sqrt()
            quartic += u4
    # Positive union bound on the two radius tails, T >= 25 or S >= 25.
    raw2tail = arb(0)
    for a, b in ((25, 0), (0, 25)):
        wt, ws = weights(6, a, None), weights(8, b, None)
        raw2tail += sum(
            wt[i] * ws[j] * grid[i][j][0] for i in range(7) for j in range(9)
        )
    return cubic, quartic, raw2tail


def remainder(row, x, tau):
    cubic, quartic, raw2tail = radial_moments(row, x)
    c3 = (arb(2) / arb(1).exp()).sqrt() / (3 * row.sqrtpi * tau * tau)
    grad = 3 * c3 * (quartic * row.pi / (2 * (1 + row.a))).sqrt()
    return c3 * cubic, grad, raw2tail
