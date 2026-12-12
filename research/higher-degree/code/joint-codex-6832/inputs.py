# research/higher-degree/code/joint-codex-6832/inputs.py
"""Inputs to the lower cover. Agent-ID: codex-6832, #1351."""

from fractions import Fraction
from pathlib import Path
import sys

from flint import arb, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "prism-codex-0ee5"))
sys.path.insert(0, str(HERE.parent / "overlap-p14-codex-4db8"))
import certificate as prism
import smoothed as sm

require = prism.require
ELLIPSE = Q(579158, 10**6)
KAPPA = Q(177, 1000)
BETA = Q(438, 1000)
CUBIC = Q(85, 10000)
ABS = Q(71022, 100000)


def elliptic():
    # Reuse the polygon, folded-normal and pointwise maximization routines.
    sm.ell, sm.d, sm.a = Fraction(432, 1000), Fraction(19, 100), Fraction(889, 1000)
    sm.gamma, sm.lam = Fraction(1631, 1000), Fraction(953, 1000)
    sm.alpha = Fraction(4, 5) + sm.gamma * sm.lam / 2
    sm.beta, sm.c = Fraction(438, 1000), Fraction(85, 10000)
    sm.eta = sm.scale(Fraction(177, 1000))
    M, n, rat = sm.M, sm.ZDEN, sm.rat
    require(M == 10**10 and n == 50 and sm.N == 128)
    require(sm.alpha < sm.gamma and 8 * sm.alpha > 2 * Fraction(sm.eta, M))
    require(sm.beta >= 2 * sm.c >= 0 and Fraction(1, 2) <= sm.a**2 < 1)
    require(sm.d > 0 and sm.lam > 0 and sm.ell > 0)
    require(Q(sm.eta, M) == KAPPA and Q(sm.scale(sm.beta), M) == BETA)
    require(Q(sm.scale(sm.c), M) == CUBIC)
    tab, edges = sm.p.normal_support(), list(sm.edges())
    require(len(tab) == 4 * sm.p.Z_DEN + 1 and len(edges) == sm.N)
    pi = arb.pi()
    require(arb(25) / 8 < pi < arb(355) / 113)
    width = rat(sm.gamma * (Fraction(1, 10000) + (sm.ell / n) ** 2) / 8)
    prev = sm.vertices(0, edges, tab, range(801))
    integral = arb(0)
    for i in range(1, 4 * n + 1):
        nxt = sm.vertices(i, edges, tab, range(801))
        x, y = arb(i - 1) / n, arb(i) / n
        avg = (y.erf() - x.erf()) * pi.sqrt() * n / 2
        a, b = (-x * x).exp() - avg, avg - (-y * y).exp()
        require(a > 0 and b > 0)
        var = rat(sm.d**2) + rat(sm.ell**2 * (1 - sm.a**2)) * x * x
        integral += (a * prev + b * nxt) / M + (a + b) * width * (pi / 8 / var).sqrt()
        prev = nxt
    tail = (
        rat(((sm.beta - 2 * sm.c) * 17 + sm.c * (16**2 + 32 + 2)) / 4) * arb(-16).exp()
    )
    price = (
        integral
        + tail
        + rat(sm.gamma / 2)
        * (pi / 4 / rat(sm.lam) + rat(sm.lam * (sm.ell**2 + 2 * sm.d**2)))
    )
    require(price < arb(ELLIPSE))
    print("Elliptic price", price, flush=True)


def visible():
    # Integral of |E5 - (3/4)Z + (1/4)H_Z|, with T=|Z|^2 exponential.
    r = arb(12).sqrt()
    a, b, c = 1 / r, -6 / r + arb(1) / 4, 6 / r - arb(5) / 4
    s = (b * b - 4 * a * c).sqrt()
    x, y = (-b - s) / (2 * a), (-b + s) / (2 * a)
    require(a > 0 and 0 < x < y)
    val = arb(0)
    for i, z in enumerate([c, b, a]):
        k = arb(3) / 2 + i
        val += z * (k.gamma() - 2 * (y.gamma_lower(k) - x.gamma_lower(k)))
    require(0 < val < arb(ABS))
    print("Visible absolute integral", val, flush=True)


def displaced(trials=None, *, unit=10**6):
    import displaced as d

    V, D, R = d.V, d.D, d.R
    d.select(V, R, d.need)
    grid = [
        (z.exp() / V.rt2, f, a, b, h, V.rt2 * w)
        for z, f, a, b, h, w in V.visible_grid()
    ]
    bands = (d.HERE / "displaced_bands.txt").read_text().splitlines()
    shifts = (d.HERE / "displaced_shifts.txt").read_text().splitlines()
    nodes = []
    # band, node, scale, allowance, shifts, upper G and b, lower c, upper a5
    if trials is None:
        require(unit == 10**6)
        trials = [
            (7, 360, 1118, 1844, -1126336, 533527, 712691, 731936, 155446, 9059),
            (9, 370, 1133, 1190, -1119014, 530059, 712666, 743834, 156377, 8686),
        ]
    for i, n, m, fee, j, k, G, b, c, a5 in trials:
        head, left, right = [
            list(map(int, line.split())) for line in bands[3 * i : 3 * i + 3]
        ]
        d.verify(head, [left, right])
        lo, hi, scale = head[:3]
        require(lo <= n <= hi and (n - lo) % 5 == 0 and scale == m)
        require(left[0] == fee)
        require(f"{n} 690 {m} {j} {k}" in shifts)
        s, r = R(n) / 1000, R(m) / 1000
        u, v, w, cost = d.displacement(m, j, k)
        gap, y = d.row.saddle(D.gaussian(grid, s), s, R(69) / 100, r, R(fee) / 10**6)
        # Recheck the entropy offsets against the shifted saddle at t0.
        rest = left[2:]
        for index, (offset, width, shift) in enumerate(
            zip([-270, 82, 111], [86, 19, 20], [u, v, w], strict=True)
        ):
            z = (10 * y[index] + 10000 * shift - offset) / width
            require(
                abs(100000 * z - rest[index] - s * s * rest[index + 3])
                < rest[index + 6]
            )
        require(V.target - gap / 10**6 + r * cost < R(G) / unit)
        require(r * (V.ell + y[0] / 1000 + R(28) / 100 * s * s + u) < R(b) / unit)
        require(
            r * (V.rt2 * V.beta + y[1] / 1000 - R(14) / 100 * s * s + v) > R(c) / unit
        )
        require(r * (V.nu + y[2] / 1000 - R(17) / 100 * s * s + w) < R(a5) / unit)
        nodes.append(
            (Q(n * m, 10**6) / prism.gates.eps, *[Q(z, unit) for z in (G, b, c, a5)])
        )
    require(V.ROWS[0]["ints"][2:4] == [-65846, -37758])
    for h, val in [(d.h0, prism.cover.h0), (d.h2, prism.cover.h2)]:
        require(Q(h.numerator, h.denominator) == val)
    print("Displaced nodes verified", len(nodes), flush=True)
    return nodes


if __name__ == "__main__":
    visible()
    displaced()
    elliptic()
