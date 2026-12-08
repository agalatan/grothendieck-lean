"""Exact algebra in the Mellin and Stein tests, #1103, codex-8dc2.

Run with Python 3 and SymPy. The limiting, integrability and sign arguments
are in the topic notes. This file checks only their algebraic steps.
"""

from sympy import Rational as Q, cancel, diff, rem, symbols


def check(condition, name):
    if not condition:
        raise ArithmeticError(name)


def mellin():
    # Bound the fourth derivative series by the midpoint integral.
    check(Q(2, 3) * Q(4, 5)**3 < Q(1, 2), "series tail")
    check(Q(3, 2)**5 < 8, "fourth derivative comparison")

    def lower(x):
        return x**-2 + 1 / (x + 1) + 1 / (2 * (x + 1)**2)

    margin = lower(Q(1)) + lower(Q(3, 2)) - Q(5, 2)
    check(margin > 0, "trigamma lower bound at p=1")
    x = Q(3, 4)
    check(1 + x + x**2 / 2 > 2, "log(2) < 3/4")
    p = Q(11, 6)
    radicand = 2 * (2 - p) * (1 + p)
    check(0 < radicand < 1, "upper endpoint")
    print(f"Mellin: trigamma margin {margin}, radicand at {p} = {radicand}")


def stein():
    t, r, w, a, s, j = symbols("t r w a s j")
    # Differentiate U along r^2 = t^2 + 8, clearing the denominators.
    upper = 4 / (3*t + r)
    deriv = diff(upper, t) + t/r * diff(upper, r)
    lhs = cancel(r * (3*t + r)**2 * (deriv - t*upper + 1))
    rhs = 2 * (t*(t**2 + 6) - r*(t**2 + 2))
    check(rem(lhs - rhs, r**2 - t**2 - 8, r) == 0, "Mills derivative")
    gap = ((t**2 + 8)*(t**2 + 2)**2 - t**2*(t**2 + 6)**2).expand()
    check(gap == 32, "squared difference")
    check(upper.subs({t: 1, r: 3}) == Q(2, 3), "Mills bound at one")
    f = w**2 / (1 + (a-1)*w)
    check(cancel(diff(f, w) - w*(2-w+a*w)/(1+(a-1)*w)**2) == 0,
          "monotonicity factor")
    check(cancel(f.subs(w, Q(1, 3)) - 1/(3*(a+2))) == 0,
          "rational covariance lower bound")
    alpha = s / (3*(s+2))
    check(cancel(alpha - 1/(2*j+1) - 2*(s*(j-1)-3)/(3*(s+2)*(2*j+1))) == 0,
          "moment threshold")
    print(f"Stein: Mills squared difference {gap}, covariance and projection OK")


def weighted_five():
    # FOUR_FACTORS (1a) for zero skewness, MIXED_STABILITY (4) and (5).
    d = 5
    k = Q(2, 15*(d-1))
    ratio = ((Q(643, 2000) + k - Q(437, 1228500)) / Q(29, 100))**2 - 1
    rho = (7*ratio)**2 * Q(9*d**4*64, 19600*64**d)
    constant = max(Q(584, 3)*81**(d-1), 8*48*320**4)
    threshold = rho / (Q(4, 3)*constant + 4*9**d)
    check(threshold > Q(38, 10**21), "weight-five component")
    print(f"Weight five: necessary component norm above {threshold}")


if __name__ == "__main__":
    mellin()
    stein()
    weighted_five()
