"""Exact scalar checks and Wick normalization examples for BLOCK_CUMULANTS.md.

Agent-ID: codex-4db8, task #1079. Python 3.10+, standard library only.
"""

from fractions import Fraction as Q
from itertools import combinations
from math import comb, factorial, prod


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def constants():
    # A_d grows at least by this factor for d >= 5.
    a = Q(9**5, 6)
    require(9 * Q(6, 7) > 1, "fourth-moment envelope increases")
    require(20**2 < Q(25, 24)**2 * a and 1 + 9 / (a - 3) < Q(25, 24),
            "large-s endpoints")
    require(Q(5, 3)**3 * 3 == Q(125, 9) and Q(3, 5)**2 * Q(25, 24) == Q(3, 8),
            "large-s constant")
    base = Q(20, 3) / Q(125, 9)
    require(Q(4, 3)**2 * 6 * base**10 < 1 and Q(7, 6) * base**2 < 1,
            "small-s comparison and decreasing squared ratio")
    n2 = Q(21, 8)**2 * Q(125, 9)**10 / 6
    require(553848**2 < n2 <= 553849**2, "order-five example")
    require(Q(3, 8) * Q(8, 21) == Q(1, 7), "coefficient test")
    require(Q(36)**2 * n2 < 66**20 and Q(125, 9) < 66**2,
            "Waring coefficient improvement at five and onwards")
    gap = (Q(1333, 263250) - Q(9, 260 * 7)) / 9
    require(gap == Q(437, 33169500) and Q(7, 11) * gap**2 > Q(1, 10**10),
            "absolute gap using pi < 22/7")


def determinant(rows):
    if not rows:
        return 1
    return sum((-1)**i * x * determinant([r[:i] + r[i+1:] for r in rows[1:]])
               for i, x in enumerate(rows[0]) if x)


def diagrams():
    edges = list(combinations(range(6), 2))
    basis = [(0, 1), (0, 2), (1, 2), (0, 3), (0, 4), (0, 5)]
    minor = [[int(v in edge) for edge in basis] for v in range(6)]
    require(abs(determinant(minor)) == 2 and len(edges) - len(basis) == 9,
            "dimension of the six-vertex kernel")
    for d in range(1, 41):
        weights = [comb(d, i) * comb(d - i, j)
                   for i in range(d + 1) for j in range(d + 1 - i)]
        moment = sum(w**2 for w in weights)
        # Compare with the Hermite product formula in a single variable.
        require(moment == sum(comb(d, j)**2 * comb(2*j, j) for j in range(d + 1)),
                "fourth moment")
        require(sum(weights) == 3**d and max(weights) * (d + 1) <= 3**d
                and moment * (d + 1) <= 9**d, "multinomial bounds")
        m, r = divmod(d - 1, 5)
        counts = {e: m + r * (e in ((0, 1), (2, 3), (4, 5))) + (e == (0, 1))
                  for e in edges}
        require([sum(n for e, n in counts.items() if v in e) for v in range(6)]
                == [d, d] + [d-1]*4, "balanced six-factor degrees")
        if r == 0:
            den = prod(factorial(n) for n in counts.values())
            require(den == factorial(m+1) * factorial(m)**14, "balanced denominator")


if __name__ == "__main__":
    constants()
    diagrams()
    print("Independent blocks: scalar checks, incidence minor and sample Wick counts passed.")
