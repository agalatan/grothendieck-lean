# research/higher-degree/code/two-bounds-codex-0ee5/rice.py
"""Interval Rice integrals. The analytic error bound is in the accompanying note."""

from functools import lru_cache
from flint import fmpq as Q, arb, ctx
from stein import require

ctx.prec = 144
E = Q(754, 1000)
CAP = Q(7131435, 10**7)
PI4 = Q(314159265358979323847, 4 * 10**20)
ROW = {
    6: (Q(8129036, 10**7), Q(1346442, 10**7), Q(752, 1000), Q(98, 1000)),
    7: (Q(8305981, 10**7), Q(1395547, 10**7), Q(752, 1000), Q(64, 1000)),
    8: (Q(8456, 10000), Q(1432, 10000), Q(7564, 10000), Q(64, 1000)),
}


def valid(i, m, rate=E):
    return m > 0 and m / rate >= 1 / ROW[i][2] + Q(315, 1000) * max(m - 1, 0)


@lru_cache(None)
def grid(i, small):
    l, b, _, _ = ROW[i]
    nodes = [arb.legendre_p_root(42, k, weight=True) for k in range(42)]
    lo = Q(0)
    out = []
    while lo < 48:
        hi = min(Q(48), lo * 5 / 4 if lo else Q(1, 512 if small else 8))
        for u, w in nodes:
            t = arb((lo + hi) / 2) + arb((hi - lo) / 2) * u
            out.append(
                (
                    t * (arb(l - 2 * b) + arb(b) * t) ** 2 / 2,
                    w * arb((hi - lo) / 2) * (-t).exp(),
                )
            )
        lo = hi
    return out


@lru_cache(None)
def rice(i, v):
    require(Q(1, 1600) <= v <= Q(1, 10), v)
    val = arb(0)
    for y, w in grid(i, v < Q(1, 100)):
        z = y / arb(v)
        val += w * (
            (1 + 2 * z) * z.bessel_i(0, scaled=True)
            + 2 * z * z.bessel_i(1, scaled=True)
        )
    return (arb.pi() * arb(v)).sqrt() * val + arb(0, "1e-13")


def upper(x):
    return Q(int((x * 10**14).upper().ceil().unique_fmpz()), 10**14)


def support(i, m, x, rate=E):
    require(valid(i, m, rate))

    def f(t):
        return rice(i, t) - arb(m / rate * t)

    l, c, r = [f(x + Q(j, 100000)) for j in [-1, 0, 1]]
    require(l < c and r < c, (i, m, x, l, c, r))
    return max(upper(2 * c - l), upper(2 * c - r))


def sphere(w):
    require(w >= 0 and w * w <= ROW[6][-1])
    return upper(rice(6, w * w))
