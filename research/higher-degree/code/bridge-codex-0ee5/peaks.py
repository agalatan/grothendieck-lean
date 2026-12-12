# research/higher-degree/code/bridge-codex-0ee5/peaks.py
"""Bound both games on the same visible-amplitude intervals."""

from functools import lru_cache
from multiprocessing import get_context
from pathlib import Path
import sys
from flint import fmpq as Q, arb

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "two-bounds-codex-0ee5"))
import rice
from rice import E, PI4, ROW, require
from check import G80, show

lam = Q(48, 100)
limit = Q(712943838, 10**9)


def support(cell, rate=E):
    x, i, n, k = cell
    m = Q(n, 10**8)
    L, B, _, rad = ROW[i]
    left = Q(x, 10**6)
    require(rate**2 * (PI4 - left**2) <= m**2 * rad)
    price = rice.support(i, m, Q(k, 10**9), rate)
    return m, L, B, ROW[i][2], rad, price


@lru_cache(None)
def scaled_game():
    sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
    import scaled as game

    return game


@lru_cache(None)
def grid():
    g = scaled_game()
    return [
        (z.exp() / g.rt2, f, a, b, j, g.rt2 * w)
        for z, f, a, b, j, w in g.V.visible_grid()
    ]


def gauss(n):
    v = scaled_game().D.gaussian(grid(), arb(n) / 1000)
    # Pass enclosures, not binary floats, between processes.
    return tuple(x.str(25, radius=True) for x in v)


def margins(x, y, vals, shift=Q(0)):
    g = scaled_game()
    scale = 1 + max(Q(0), Q(3 * (x + y - 1680000), 4000000) + shift)
    require(1 <= scale <= Q(107, 100))
    r, e = arb(scale), arb(scale - 1)
    ends = [arb(z) / 10**6 for z in (x, y)]
    budget = arb(Q(16, 25)) * (arb(PI4) - ends[0] ** 2) / r**2
    best = [arb(10**6), arb(10**6)]
    prev = None
    for n in sorted(vals):
        require(0 <= n <= 260)
        s = arb(n) / 1000
        now = []
        for t in ends:
            gap, (a, b, c) = g.saddle(vals[n], s, t, r, 42)
            require(abs(a + 16 - 260 * e) < 2)
            require(abs(b - arb(735) / 100 - 8 * e) < arb(7) / 10)
            require(abs(c - arb(86) / 10 + 2 * e) < arb(53) / 100)
            now.append(gap)
        if prev is None:
            require(n == 0)
        else:
            loss = g.V.kq * r**2 * (s - prior) ** 2 * 250000
            for j in (0, 1):
                best[j] = best[j].min(prev[j].min(now[j]) - loss)
        prev, prior = now, s
        if s * s > budget:
            break
    require(s * s > budget)
    return [
        Q(1000, 1403) - Q(int((v * 1000).lower().floor().unique_fmpz()), 10**9)
        for v in best
    ]


def run(
    *,
    path=HERE / "peaks.txt",
    rate=E,
    weight=lam,
    cap_limit=limit,
    start=840000,
    last=234,
    refine=False,
):
    cells = [tuple(map(int, row.split())) for row in path.read_text().splitlines()]
    cuts = [cell[0] for cell in cells] + [887000]
    require(cuts[0] == 810000 and Q(cuts[-1], 10**6) ** 2 > PI4)
    require(834936 <= start <= 840000 and last <= 260)
    require(start in cuts and 860000 in cuts and arb.pi() / 4 < arb(PI4))
    with get_context("fork").Pool(4) as pool:
        trials = pool.starmap(support, [(cell, rate) for cell in cells])
    print("Cubic supports verified", len(cells), flush=True)
    scaled_game().prices()
    ns = [*range(0, 110, 5), *range(110, last + 1)]
    if refine:
        ns = sorted(set(ns + [Q(i, 4) for i in range(760, 865)]))
    with get_context("fork").Pool(4) as pool:
        values = {n: tuple(map(arb, v)) for n, v in zip(ns, pool.map(gauss, ns))}
    print("Gaussian values verified", len(ns), flush=True)
    log = []
    stats = []
    for x, y, trial in zip(cuts, cuts[1:], trials):
        require(x < y)
        m, L, B, e0, rad, price = trial
        shift = Q(2, 10000) if refine and 845000 <= x < 849500 else Q(0)
        caps = margins(x, y, values, shift) if start <= x < 860000 else [G80, G80]
        for z, cap in zip((x, y), caps):
            t = Q(z, 10**6)
            cubic = t**2 - 2 * m * L * t + 2 * (m * B) ** 2 / rate + m * price
            total = (1 - weight) * cubic + weight * cap
            stats.append((total, z, cubic, cap))
        log.append((Q(x, 10**6), Q(y, 10**6), m, L, B, e0, rad, price, *caps))
    worst, z, c, g = max(stats)
    print("Joint peak", show(worst), z, show(c), show(g), flush=True)
    require(worst < cap_limit)
    return log


if __name__ == "__main__":
    run()
