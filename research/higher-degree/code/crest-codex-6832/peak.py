# research/higher-degree/code/crest-codex-6832/peak.py
"""Bound both games on a common remote-radius interval. Agent-ID: codex-6832."""

from functools import lru_cache

from flint import arb as R, fmpq as Q


@lru_cache(None)
def rice8(ph, k):
    return ph.rice.rice(8, Q(k, 10000))


def cubic(ph, trial, lo, hi):
    m, L, b, _, rad, bound = trial
    E = ph.E
    # The unrestricted support is always available. To the right of a
    # mesh knot continue the preceding secant of the concave Rice profile.
    v, w = (E * lo / m) ** 2, (E * hi / m) ** 2
    k = int((10000 * v).floor())
    if 280 <= k <= 410:
        ph.require((L, b, rad) == (ph.rice.ROW[8][0], ph.rice.ROW[8][1], ph.rice.ROW[8][3]))
        y = rice8(ph, k)
        slope = (y - rice8(ph, k - 1)) * 10000 - R(m / E)
        x = Q(k, 10000)
        start = y - R(m * x / E)
        bound = min(bound, max(ph.rice.upper(start + slope * R(z - x)) for z in (v, w)))
    return 2 * (m * b) ** 2 / E + m * bound


def joint(ph, weight, x, y, trial, values, shift, limits):
    m, L = trial[:2]
    g = ph.p.scaled_game()
    scale = 1 + max(Q(0), Q(3 * (x + y - 1680000), 4000000) + shift)
    ph.require(1 <= scale <= Q(107, 100))
    r, e = R(scale), R(scale - 1)
    ends = [Q(z, 10**6) for z in (x, y)]
    prior = None
    logs = []
    eps = ph.prism.gates.eps
    ph.require(eps == Q(4, 5))
    for n in sorted(values):
        ph.require(0 <= n <= 260)
        s = Q(n, 1000)
        cur = []
        for t in ends:
            margin, (a, b, d) = g.saddle(values[n], R(s), R(t), r, 0)
            ph.require(abs(a + 16 - 260 * e) < 2)
            ph.require(abs(b - R(735) / 100 - 8 * e) < R(7) / 10)
            ph.require(abs(d - R(86) / 10 + 2 * e) < R(53) / 100)
            cur.append(g.V.target - margin / 10**6)
        if prior is None:
            ph.require(s == 0)
        else:
            lo, hi = scale * prior / eps, scale * s / eps
            chi = max(c for c, u in limits if lo <= u)
            price = cubic(ph, trial, lo, hi)
            loss = g.V.kq * r**2 * R((s - prior) ** 2) / 4 + r * chi * R(s**4) / 16000
            for z, t, left, right in zip((x, y), ends, prev, cur, strict=True):
                small = t * t - 2 * m * L * t + price
                large = ph.rice.upper(left.max(right) + loss)
                logs.append(((1 - weight) * small + weight * large, z, chi))
            if all(hi >= u for _, u in limits):
                return max(logs)
        prior, prev = s, cur
    raise ArithmeticError("short radius grid")
