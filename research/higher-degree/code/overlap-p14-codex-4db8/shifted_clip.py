#!/usr/bin/env python3
"""Agent-ID: codex-4db8. Refs #1289. Shifted real clipping with a quartic correction."""
from fractions import Fraction as F
from math import comb, factorial
from pathlib import Path
from importlib.util import module_from_spec, spec_from_file_location

spec = spec_from_file_location(
    "conditional_cubic", Path(__file__).with_name("conditional_cubic.py")
)
p = module_from_spec(spec)
spec.loader.exec_module(p)

# lambda, a, c, e, d in the two scalar inequalities.
RULES = (
    ("1.164", ".88", "2.3972", ".00502367", ".007699"),
    ("1.148", ".855", "2.2032", ".0010774", ".018429"),
)


def positive(poly, a, b):
    # Convert via t=a+(b-a)u and subdivide in the Bernstein basis.
    n = len(poly) - 1

    def shift(a, b):
        return [
            sum(c * comb(k, j) * a ** (k - j) for k, c in enumerate(poly) if k >= j) * (b - a) ** j
            for j in range(n + 1)
        ]

    coeff = shift(a, b)
    row = [sum(coeff[k] * F(comb(j, k), comb(n, k)) for k in range(j + 1)) for j in range(n + 1)]

    def test(xs, dep):
        if min(xs) >= 0:
            return True
        if not dep or xs[0] < 0 or xs[-1] < 0:
            return False
        lo, hi = xs[:1], xs[-1:]
        while len(xs) > 1:
            xs = [(x + y) / 2 for x, y in zip(xs, xs[1:])]
            lo.append(xs[0])
            hi.append(xs[-1])
        return test(lo, dep - 1) and test(hi[::-1], dep - 1)

    return test(row, 18)


def rule(params, h, pi_lo, pi_hi):
    l, a, c, e, d = map(F, params)
    h.require(0 < a < 1 and min(l, c, e, d) > 0, "shifted clipping parameters")
    n = 12
    poly = [F(0)] * (2 * n + 4)
    poly[0] = e * a * a
    poly[2] = d - c / 2
    poly[3] = 4 * c / pi_hi
    poly[4] = -c
    for j in range(n):
        poly[2 * j + 5] = (
            4 * c * comb(2 * j, j) / (pi_hi * 4**j * (2 * j + 1) * (2 * j + 2) * (2 * j + 3))
        )
    h.require(positive(poly, a, F(1)), "inactive clipping polynomial")
    poly[2] += 1
    poly[3] -= 2 / a
    poly[4] += 1 / a**2
    h.require(positive(poly, F(0), a), "active clipping polynomial")
    y = a / l
    I = sum((-y * y) ** k * y / (factorial(k) * (2 * k + 1)) for k in range(13))
    E = sum((-y * y) ** k / factorial(k) for k in range(13))
    h.require(I > 0 and E > 0, "normal signs")
    den = h.v.sqrt_lo(pi_lo)
    H = (a * a + l * l / 2) * (1 - 2 * I / den) - a * l * E / den
    return l, (1 + d) * l * l - c * H, e * l**4


def main():
    h = p.load_remainder()
    v = h.v
    h.require(
        (h.eps, h.eta, h.target, h.c, h.a, h.p.C, h.p.A, p.T_END)
        == tuple(map(F, (".8", ".1364", "1000/1403", ".862", ".895", ".862", ".895", ".411"))),
        "game and elliptic parameters",
    )
    h.compact()
    h.tail()
    p.cross_floor(h)
    pi_lo, pi = v.machin_pi_bracket()
    p.variance_price(v, pi)
    bs = v.make_b_sharp_fn(v.check_lean_bindings(), pi, v.sqrt_lo(F(2)), v.sqrt_hi(pi / 4))
    cap = p.refined_radius(h, pi, bs)
    rules = [rule(r, h, pi_lo, pi) for r in RULES]
    print("clipping rules verified")
    t0 = p.T_END
    t = F(".4135")
    A0 = (h.target - h.eta - (1 - h.eta) * t * t) / (h.eps - h.eta)
    K1 = (h.eta + (1 - h.eta) * t * t + h.eps * (pi / 4 - h.c**2 * t * t) - h.target) / h.eta
    for u in (t0, t):
        y = h.c**2 * u * u
        x = h.V2 / y
        w = h.d * y + h.M - (h.C + h.d) * y * (1 - sum((-x) ** k / factorial(k) for k in range(13)))
        h.require(w <= h.W_UB, "remainder expectation")
    g = (h.ALPHA - h.GAMMA) * A0 - h.BETA * K1 - h.W_UB
    wl = h.c**2 * t0 * t0 / (pi / 4)
    wh = h.c**2 * t * t / (A0 + h.c**2 * t * t)
    cross = p.CROSS_PRICE * (A0 + t0 * t0 - pi / 4) / A0
    H = 2 * (1 + (2 * h.a * h.a - 1) ** 2)
    h.require(A0 >= F(".64601884") and K1 <= F(".71834721"), "A/K under a violation")
    h.require(g >= F(".00038017609") and cross >= F(".32833292"), "gain and cross term")
    h.require(0 < t0 < t and t0 * t0 < pi / 4 and 1 - h.eta > h.eps * h.c**2, "monotonicity in t")
    h.require(all(h.eps**2 * A0 >= h.eta**2 * l * l for l, j, e in rules), "monotonicity in A")
    h.require(min(g, cross, wl, wh - wl, 1 - wh) > 0, "parameter signs")
    worst = F(0)
    nodes = list(map(F, "0 .076 .153 .22 .355 .51 .66 1.08 3 6 60".split()))
    for left, right in zip(nodes, nodes[1:]):
        w = min(wh, max(wl, left / (left + H)))
        x = (1 - w) ** 2 * left + H * w * w + cross * wl * (1 - wh)
        A = cap(x) ** 2 - h.c**2 * t * t - 2 * g
        h.require(A > 0 and left < right, "positive endpoint and ordered nodes")
        K = max([A] + [2 * l * v.sqrt_lo(A, 10**12) - j - e * (2 + right) for l, j, e in rules])
        V = h.eta + (1 - h.eta) * t * t + h.eps * A - h.eta * K
        worst = max(worst, V)
    h.require(nodes[0] == 0 and nodes[-1] == 60 and len(nodes) == 11, "coverage")
    h.require(worst <= F(".712727643633") < F(".712728") < h.target, "shifted clipping payoff")
    print("10 slabs, g80 through .4135, largest upper bound <=", v.fmt_dec_up(worst, 12))


if __name__ == "__main__":
    main()
