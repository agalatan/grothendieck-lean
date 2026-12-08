"""Rational bounds for DIRECTIONS.md, 'Two small coefficients'.

Agent-ID: codex-8dc2 · #1165. Run with Python 3, standard library only.
"""
from fractions import Fraction as Q
from math import comb, factorial


def require(test, name):
    if not test:
        raise ArithmeticError(name)


def atan_bounds(x):
    lo = sum((-1)**k * x**(2*k+1) / (2*k+1) for k in range(4))
    return lo, lo + x**9/9


def clipped():
    # Bound C_0 by integrating the upper Taylor polynomials on [0,a]
    # and [a,sqrt(8)], then bounding the exponential tail.
    a = Q(1, 4)
    log2 = Q(69315, 100000)
    require(sum(log2**j / factorial(j) for j in range(10)) > 2, "log 2")
    require(sum(Q(4**j, factorial(j)) for j in range(12)) > 54, "exp 4")
    r = a*a/2
    c0 = sum((-r)**j / ((2*j+1) * factorial(j)) for j in range(3))
    c0 += (7*log2 + sum(((-4)**j - (-r)**j) / (j * factorial(j))
                        for j in range(1, 15))) / 2 + Q(1, 432)
    require(c0 < Q(49, 20), "clipped order zero")
    c0 = Q(49, 20)
    c2 = (c0 + a*a/3) / 2
    c4 = (3*c2 + a*a/2) / 4
    require(a*a/3 < Q(1, 2) < c4, "interval recurrence")
    require((2 + Q(1, 2))/3 == Q(5, 6), "clipped odd recurrence")
    require(c4 == Q(3, 8)*c0 + Q(1, 64) < 1, "clipped order four")

    def tilt(j):
        return Q(2, 3)**(j-1) * sum(Q(comb(j, 2*k)*comb(2*k, k), 16**k)
                                   for k in range(j//2+1))

    b = Q(73, 100)
    require((c0 + tilt(0))/2 <= Q(79, 40), "order zero")
    require((c2 + tilt(2))/2 < 1, "order two")
    require((Q(5, 6) + tilt(3))/2 < b, "higher odd")
    require((c4 + tilt(4))/2 < b, "higher even")
    require(1 - (1-r)*a*a/12 < Q(199, 200), "order one clipping gain")


def weight_mass():
    l, h = atan_bounds(Q(1, 5))
    u, v = atan_bounds(Q(1, 239))
    lo, hi = Q(31415, 10000), Q(31416, 10000)
    require(lo < 16*l - 4*v and 16*h - 4*u < hi, "Machin bounds")
    root = Q(7745, 10000)
    require(root**2 < Q(3, 5), "square root")
    m2, m3, m4 = 27/(8*lo), 243*root/(50*hi), 27/(2*lo**2)
    b0 = 1 + (m4 - 5*m3 + 11*m2 - 7)/8
    alpha = Q(9, 25)
    require(27/(4*hi) * Q(63, 64)**2 / 16 > alpha**2, "clipping denominator")
    inc = Q(1, 16)/(1+alpha) * (1 - alpha/3 + alpha**2/6)
    require(b0 + inc < Q(5329, 5000), "weight mass")


def comparison():
    b, d, u, mass = Q(73, 100), Q(199, 200), Q(5407, 6561), Q(5329, 5000)
    require(b < d and Q(79, 40) - b <= 5*(1-b), "coefficient prices")
    base = b*mass + (1-b/d)*u
    require(base < Q(499, 500), "two vanishing coefficients")
    upper = base * (1 + (1-b)/(150*b))
    require(upper < 1, "perturbation")
    print("Squared ratio relative to 2/pi below", base, "at zero and", upper, "on the range")


if __name__ == "__main__":
    clipped()
    weight_mass()
    comparison()
