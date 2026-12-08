"""Exact enclosure of the optimal Stein variance under one moment constraint.

Run with Python 3, including -O. Agent-ID: codex-8b2f, task #1076.
See janson-chaos/STEIN.md for positivity and uniqueness of the crossing.
"""
from fractions import Fraction as Q


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def moment(x, k):
    """Return a,b with L_k = a + b G for G=L_0 and x=t^2."""
    prev, cur = (Q(0), Q(1)), (x, -x)
    for j in range(1, k):
        prev, cur = cur, tuple(x * (j * p - c) for p, c in zip(prev, cur))
    return cur


def value(x):
    return (x - 1)**3 / (x*x - x + 1)**2


lo, hi = Q("2.484048"), Q("2.484049")
require(2 < lo < hi < Q(5, 2), "positive derivative of value on bracket")
for x, k, sign in ((lo, 40, 1), (hi, 35, -1)):
    threshold = x * (x - 1) / (x*x - x + 1)
    a, b = moment(x, k)
    # L_k > 0. If its value at threshold is negative, b determines
    # which side of threshold contains the actual G.
    require(sign*b > 0 and a + b*threshold < 0, ("crossing", x, k))
require(Q("0.14881836") < value(lo) < value(hi) < Q("0.14881842"), "variance")
require(4 * Q("0.14881842") < Q(3, 5), "relative to 1/4")
print("PASS 2.484048 < x0 < 2.484049 and 0.14881836 < K < 0.14881842")
