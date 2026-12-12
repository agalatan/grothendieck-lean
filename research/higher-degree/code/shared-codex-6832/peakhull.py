# research/higher-degree/code/shared-codex-6832/peakhull.py
"""Conditional peak prices for the same remote cubic. codex-6832, #1357."""

from functools import lru_cache
from multiprocessing import get_context
from flint import arb as R, fmpq as Q
from inputs import prism, require

p = prism.peaks
E = prism.E
rice = p.rice
c = Q(315, 1000)


def rice_jet(y):
    x = R(c * c) * y / 2
    i, j = (x.bessel_i(k, scaled=True) for k in (0, 1))
    mu = R.pi().sqrt() / 2
    return mu * ((1 + 2 * x) * i + 2 * x * j), mu * R(c * c) * (i + j) / 2


def third(x):
    return 6 + 9 * x + R(4045313) / 100000 * x * x.sqrt()


@lru_cache(None)
def radius(lo, hi):
    # The nodes merely choose a cubic Hermite majorant.
    k = R(lo + hi) / 2
    m = (third(k) - 3 * (2 + k) + 2) / (1 + k)
    r = (m * m + 4 * (1 + k)).sqrt()
    a, b = 1 + (m - r) / 2, 1 + (m + r) / 2
    require(0 < a < b)
    y, l = rice_jet(a)
    z, h = rice_jet(b)
    sec = (z - y) / (b - a)
    B = (3 * sec - 2 * l - h) / (b - a)
    D = (l + h - 2 * sec) / (b - a) ** 2
    require(D > 0)

    def cost(x):
        return (
            y
            + l * (1 - a)
            + B * (2 + x - 2 * a + a * a)
            + D * (third(x) - 3 * a * (2 + x) + 3 * a * a - a**3)
        )

    return rice.upper(cost(R(lo)).max(cost(R(hi))))


def tighter(args):
    cell, trial = args
    m, L, b, e0, rad, price = trial
    _, i, _, k = cell
    # Rational cutoffs for the normalized variance. Monotonicity to each
    # cutoff follows from the sign of a right secant and concavity.
    from math import isqrt

    approx = Q(isqrt(k * 10**9), 10**9) * m / E
    result = []
    for gap in (15, 28, 45, 65):
        u = approx - Q(gap, 10000)
        v = (E * u / m) ** 2
        require(u > 0 and 0 < v < rad)

        def obj(x):
            return rice.rice(i, x) - R(m * x / E)

        y = obj(v)
        require(y < obj(v + Q(1, 10**5)))
        result.append((u, rice.upper(y)))
    return result


def profiles(x, y, values, shift, limits):
    g = p.scaled_game()
    scale = 1 + max(Q(0), Q(3 * (x + y - 1680000), 4000000) + shift)
    require(1 <= scale <= Q(107, 100))
    r, e = R(scale), R(scale - 1)
    ends = [R(z) / 10**6 for z in (x, y)]
    prev = None
    bands = [None] * len(limits)
    for n in sorted(values):
        require(0 <= n <= 260)
        s = Q(n, 1000)
        cur = []
        for t in ends:
            margin, (a, b, d) = g.saddle(values[n], R(s), t, r, 0)
            require(abs(a + 16 - 260 * e) < 2)
            require(abs(b - R(735) / 100 - 8 * e) < R(7) / 10)
            require(abs(d - R(86) / 10 + 2 * e) < R(53) / 100)
            cur.append(g.V.target - margin / 10**6)
        if prev is None:
            require(n == 0)
            running = [[R(0), R(0)] for _ in limits]
        else:
            loss = g.V.kq * r * r * R((s - prior) ** 2) / 4
            for index, (chi, u) in enumerate(limits):
                if bands[index] is not None:
                    continue
                charge = r * chi * R(s**4) / 16000
                for j in (0, 1):
                    running[index][j] = running[index][j].max(
                        prev[j].max(cur[j]) + loss + charge
                    )
                if scale * s >= prism.gates.eps * u:
                    bands[index] = tuple(map(rice.upper, running[index]))
        prev, prior = cur, s
        if all(v is not None for v in bands):
            break
    require(all(v is not None for v in bands))
    return bands


def fine_gauss(n):
    # Keep midpoint digits when passing intervals to the joint calculation.
    values = p.scaled_game().D.gaussian(p.grid(), R(n) / 1000)
    return tuple(x.str(25, radius=True, more=True) for x in values)


def run(path, w, cap, *, joint=None):
    cells = [tuple(map(int, row.split())) for row in path.read_text().splitlines()]
    cuts = [row[0] for row in cells] + [887000]
    require(cuts[0] == 810000 and Q(cuts[-1], 10**6) ** 2 > p.PI4 > Q(0))
    require(R.pi() / 4 < R(p.PI4) and all(t in cuts for t in (835000, 860000)))
    require(p.G80 == Q(1000, 1403) - Q(4, 10**7))
    focus = [i for i, x in enumerate(cuts[:-1]) if 843000 <= x < 852000]
    with get_context("fork").Pool(4) as pool:
        trials = pool.starmap(p.support, [(cell, E) for cell in cells])
        extra = dict(
            zip(
                focus,
                pool.map(tighter, [(cells[i], trials[i]) for i in focus]),
                strict=True,
            )
        )
    print("Cubic supports", len(trials), "refined intervals", len(extra), flush=True)
    p.scaled_game().prices()
    ns = sorted(
        set([*range(0, 110, 5), *range(110, 239)] + [Q(i, 4) for i in range(760, 865)])
    )
    with get_context("fork").Pool(4) as pool:
        gauss = p.gauss if joint is None else fine_gauss
        values = {
            n: tuple(map(R, v)) for n, v in zip(ns, pool.map(gauss, ns), strict=True)
        }
    print("Gaussian values", len(values), flush=True)
    return verify(w, cap, cuts, trials, extra, values, joint=joint)


def verify(w, cap, cuts, trials, extra, values, *, joint=None):
    logs = []
    for i, (x, y, trial) in enumerate(zip(cuts, cuts[1:], trials)):
        require(x < y)
        m, L, b, _, _, price = trial
        shift = Q(2, 10000) if 845000 <= x < 849500 else Q(0)
        if i in extra:
            t = Q(x, 10**6)
            # Round the physical radius up. The fourth-moment cutoff is linear.
            phys = rice.upper(R(p.PI4 - t * t).sqrt())
            limits = [
                (chi, min(phys, (radius(chi - 1, chi) - t) / c)) for chi in range(1, 43)
            ]
            require(all(u > 0 for _, u in limits))
            if joint is not None and 847000 <= x < 851500:
                logs.append(joint(w, x, y, trial, values, shift, limits))
                continue
            bands = profiles(x, y, values, shift, limits)
            prices = [
                min([price] + [val for top, val in extra[i] if u <= top])
                for _, u in limits
            ]
        else:
            limits = [(42, None)]
            bands = [
                (
                    p.margins(x, y, values, shift)
                    if 835000 <= x < 860000
                    else [p.G80, p.G80]
                )
            ]
            prices = [price]
        for (chi, _), pair, cub in zip(limits, bands, prices, strict=True):
            for z, cost in zip((x, y), pair, strict=True):
                t = Q(z, 10**6)
                cheap = t * t - 2 * m * L * t + 2 * (m * b) ** 2 / E + m * cub
                logs.append(((1 - w) * cheap + w * cost, z, chi))
    worst, z, chi = max(logs)
    print("Peak", prism.show(worst), z, "excess at most", chi, flush=True)
    require(worst < cap)
    return worst
