"""Exact checks for PAIR_SLICE.md and PAIR_ANGLE.md (codex-4db8, #1180).

Run python3 -IB -O check.py. Standard library only, no floating point.
The analytic inequalities and reductions to endpoints are in the notes.
"""
from fractions import Fraction as Q
from math import factorial


def require(test, name):
    if not test:
        raise ArithmeticError(name)


def atan_bounds(x):
    # For 0 < x < 1 the alternating series brackets arctan(x).
    lower = sum((-1)**i * x**(2*i+1) / (2*i+1) for i in range(10))
    return lower, lower + x**21 / 21


a, b = atan_bounds(Q(1, 5))
u, v = atan_bounds(Q(1, 239))
lo, hi = 16*a - 4*v, 16*b - 4*u  # Machin's identity
c0, c1 = Q(".7978"), Q(".798")
g0, g1 = Q(".04438"), Q(".045")
require(c0**2 < 2/hi < 2/lo < c1**2, "c")
require(g0 < (12-hi**2)/48 < (12-lo**2)/48 < g1, "g")
require(2*g1 + g1**2 < 1 and c0*(1-c1**2)*g0 > Q(1, 78), "slice gap")

# Part 21. Bound the Taylor tail starting with 1/5! geometrically.
e_max = Q(11, 4)
require(sum(Q(1, factorial(i)) for i in range(5)) + Q(6, 5*120) < e_max, "e")
require(e_max**9 < 7**5 and Q(3, 4)**3 > Q(3, 5)**2, "tail numerator")
require(Q(5, 3)**2 < 3 and Q(9, 80)*Q(5, 3)/e_max == Q(3, 44), "head")
require(Q(9, 5)**2/12 == Q(27, 100) and 3*Q(27, 100) < 1, "D decreases")
require(Q(1, 4)+Q(27, 100)*Q(3, 4)**3 < Q(3, 8), "denominator")
r = Q(3, 13)
require(Q(9, 4)**2/5 > 1 and Q(8, 3)*(Q(3, 44)+Q(3, 140)) > r, "B")
require((1-r**2)**2 < 18*r**2, "sqrt(11/2)-sqrt(9/2) < 3/13")
print("Slice gap 1/(78d) and failed Part 21 subdivision verified")

# Centering and the two affine majorants of P/alpha.
G = Q(".134")
require(Q(3, 4)-lo**2/16 < G and G*Q(9, 8) < Q(".151"), "G,q")
require(lo/2-1-Q(".151") > Q(".41") and Q(".151") < Q(".16"), "lower")
require(1+G*hi/8 < Q("1.053") and hi/2*(1+g1/4)-Q(4, 3) < Q(".256"), "upper")
cross = Q(".256")/(Q("1.053")-Q(1, 3))
require((Q("1.053")-Q(".58"))*cross < Q(".17"), "centered majorants")
require((Q(".58")**2+Q(".08")**2*Q(5, 4))/2 < Q(".173"), "square")
require(Q("1.119")**2 > Q(5, 4), "root")
require(c1*(Q(".17")+Q(".08")*Q("1.119")) < Q(".208"), "U")
require(c1**3/4 < Q(".128"), "H")
require(Q(1, 8)-Q(3, 8)*Q(".253")/16 > Q(".119"), "quadratic loss")
gap = Q(".035")
require(Q(".128")**2/(4*Q(".119")) < gap, "completed square")
require(c0*(g0-gap/4)*5 > gap*(4+g1) and c0*g0 > gap, "exact cover")
for k, x in [(4, 32), (10, 51), (20, 62), (50, 71), (100, 76), (200, 80), (1000, 84)]:
    x = Q(x, 1000)
    left = g0 - (Q(".5")+Q(".26")/k**2)*x - gap/k
    require(left > 0 and left**2 > Q(".208")**2*x/k, f"pair table k={k}")
print("Centered tests, gap .035/d and seven approximate-cover thresholds verified")

# Narrow bands and the graph reduction. See two_matching.py for the .877 bound.
require(Q("1.049")**2 > Q("1.1"), "band root")
require((Q(".17")+Q(".08")*Q("1.049"))**2 < 2*Q(".18")**2, "band linear")
require(Q(".253")/2 < Q(".13"), "band quadratic")
require(Q(".867")**2 > Q(3, 4), "six vertices")
for b, t in [(Q(2, 31), Q(".867")), (Q(3, 65), Q(".877"))]:
    require(b <= Q(".1"), "band width")
    require(8*(1+Q(".18")*b+Q(".13")*b**2)**2*t**2 < lo**2*(c0-gap/35)**2,
            f"graph bound b={b}")
require(2*c0*gap-gap**2/35 > Q(".055"), "residual allowance")
print("Narrow bands and both graph bounds at d=35 verified")
