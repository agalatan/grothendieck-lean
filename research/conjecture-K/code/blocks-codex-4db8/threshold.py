"""Exact checks for janson-chaos/BLOCK_THRESHOLD.md.

Agent-ID: codex-4db8, task #1143. Python 3.10+, standard library only.
"""

from fractions import Fraction as Q
from itertools import product
from math import comb, factorial


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def scalar_checks():
    slope, intercept = Q(29, 100), Q(331, 1000)
    ell = Q(5, 2)
    start = Q(3, 16) * (-Q(11, 2) / ell**2 + Q(11, 15)
                        - (125 + 534 * ell) / 1000)
    require(start > intercept - slope * ell and Q(3, 8) < slope * ell,
            "logarithmic extension at the join and in log(x/ell)")
    # For p in (0,1], a^3 - b^2 = p^2/12 + p^3/27.
    require(3 * Q(1, 3)**2 - Q(1, 2)**2 == Q(1, 12), "fractional powers")
    # At d>=5, bound both ratios on the left at five.
    require((3 + 30*5) * 6 <= 729 * 2**2 and Q(183, 153) * Q(7, 6) < 2,
            "small cumulant induction")
    # e < 3 by summing 1/k! <= 2^(1-k) for k>=1, strict from k=3.
    require(3**4 < Q(9, 2)**3 and sum(Q(4, 3)**k / factorial(k)
            for k in range(4)) > 3, "3 < exp(4/3) < 9/2")
    require(Q(1, 4) <= Q(5, 6) and Q(5, 6) / Q(10, 3) == Q(1, 4),
            "large cumulant bound")
    require(2 * Q(7, 10) * Q(5, 14) == Q(1, 2)
            and Q(7, 10) + Q(5, 14) == Q(37, 35), "quadratic majorant")
    require(Q(27, 130) - slope * Q(5, 7) > 0, "middle projection gain")
    # Delta <= p/128, so delta/p and delta are both bounded by x.
    x = Q(1, 128)
    cost = Q(37, 35) + Q(5, 14) * (6*x + 4*x**2 + 3*x**4) + ell * (x + x**2)
    margin = intercept - Q(19, 2000) - slope * cost
    require(margin > Q(1, 250) and Q(79, 100)**2 < Q(7, 11)
            and Q(79, 100) / (250 * 27) > Q(1, 10000), "absolute gap")
    base = 3 * Q(4, 3)**5
    ratio = Q(125, 9) / base
    require(base == Q(1024, 81) and ratio > 1
            and ratio**92 < 128**2 * Q(8, 21) < ratio**93, "crossover")
    # B = B_0 exp(-40w), epsilon=t=w. Allow w^2/2 from Taylor.
    require(1 - Q(40, 2) + Q(1, 2) <= -18 and 18 - 2 == 16,
            "transition exponent after variance normalization")
    require(Q(1, 2) / 3 == Q(1, 6), "small-scale decay from exp(-w) <= 1-w/2")
    print("Lower bound for 3*deficit/(c*V):", margin)


def truncation():
    # Three independent skew pairs (X_i,U_i), each centered. The variables
    # within each pair are dependent. Both signs occur beyond the cutoff.
    laws = [
        [(Q(1, 3), 2, 4), (Q(2, 3), -1, -2)],
        [(Q(1, 4), -3, 6), (Q(3, 4), 1, -2)],
        [(Q(1, 3), -1, 3), (Q(1, 3), 0, -5), (Q(1, 3), 1, 2)],
    ]

    def moment(law, i, j, mean=0):
        return sum(w * (x * (abs(x) <= 1) - mean)**i * u**j for w, x, u in law)

    means = [moment(law, 1, 0) for law in laws]
    mu = sum(means)
    var = sum(moment(law, 2, 0, m) for law, m in zip(laws, means))
    v = [moment(law, 0, 2) for law in laws]
    cov = [moment(law, 1, 1) for law in laws]
    centered = var * sum(v) + 2 * sum(cov)**2
    tail = linear = 0
    for law, m, vi, ci in zip(laws, means, v, cov):
        require(sum(w*x for w, x, _ in law) == moment(law, 0, 1) == 0, "centering")
        centered += moment(law, 2, 2, m) - vi * moment(law, 2, 0, m) - 2*ci**2
        linear += moment(law, 1, 2, m)
        tail += sum(w*abs(x)*(u**2 + sum(v) - vi) for w, x, u in law if abs(x) > 1)
    direct = mixed = dropped = 0
    for row in product(*laws):
        prob = row[0][0]*row[1][0]*row[2][0]
        s = sum(x for _, x, _ in row if abs(x) <= 1)
        t = sum(u for _, _, u in row)
        direct += prob * (s-mu)**2 * t**2
        mixed += prob * (s-mu) * t**2
        dropped += prob * t**2 * sum(abs(x) for _, x, _ in row if abs(x) > 1)
    require((direct, mixed, dropped) == (centered, linear, tail), "truncated expansion")


def hermite():
    for n in range(4, 65):
        # Squared normalized coefficients from Wick pairings of four copies.
        wick = sum((comb(n, i)*comb(n-i, j))**2
                   for i in range(n+1) for j in range(n-i+1))
        modes = [comb(n, m)**2 * comb(2*m, m) for m in range(n+1)]
        require(sum(modes) == wick and modes[0] == 1, "Hermite square")
        require(wick * comb(n+2, 2) >= 9**n, "lower variance envelope")
        # A rational value of exp(-epsilon) for the small-u sum.
        x = Q(9, 10)
        require(sum(comb(n, m)*2**m*x**(n+1-m) for m in range(n+1))
                == x*(2+x)**n, "summed multiplier bound")


if __name__ == "__main__":
    scalar_checks()
    truncation()
    hermite()
    print("PASS: scalar bounds, skew-pair truncation and Hermite projections")
