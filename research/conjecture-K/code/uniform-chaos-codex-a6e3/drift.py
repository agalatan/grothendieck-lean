#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["sympy==1.14.0"]
# ///
"""Rational certificates for janson-chaos/DRIFT.md. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb

from sympy import Poly, Rational as R, expand, symbols, cancel


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def limits(beta, start=24, terms=24):
    """Enclose the signed exact drift by accelerated, telescoping rational sums."""
    def central(r):
        return Q(comb(2*r, r), 4**r)

    def shifted(a):
        s = sum(central(r)/(r+a) for r in range(1, start))
        t = central(start)
        for k in range(1, terms+1):
            s += t/(k-Q(1, 2))
            t *= (k-a)/(start+k)
        err = t/(terms+Q(1, 2))*(start+terms+1)/(start+a)
        require(err >= 0, "tail numerator")
        return s, s+err

    lo = hi = Q(0)
    for shift, scale in ((Q(2), -6), (1-beta/2, 4*(1-beta)), (-beta, 2*(2*beta+1))):
        x, y = shifted(shift)
        lo += min(scale*x, scale*y)
        hi += max(scale*x, scale*y)

    def drift(z):
        return (1/(2-beta)-beta*z/(beta+2)**2)/4

    return drift(hi), drift(lo)


def exact():
    r, b = symbols("r b")
    f = (2*r+1)/((r+2)*(r+1-b/2)*(r-b))
    require(cancel((b+2)**2*f + 6/(r+2) - 4*(1-b)/(r+1-b/2)
                   - 2*(2*b+1)/(r-b)) == 0, "partial fractions")
    require(cancel((3/(r+2)+(b-1)/(r+1-b/2))/(r-b) - (b+2)*f/2) == 0,
            "integrated power")
    require(limits(Q(653796995327, 10**12))[0] > 0 >
            limits(Q(653796995328, 10**12))[1], "drift bracket")
    beta = Q(2, 3)
    terms = [beta/4 * Q(comb(2*k, k), 4**k) * (2*k+1)
             / ((k+2)*(k+1-beta/2)*(k-beta)) for k in range(1, 4)]
    require(terms == [Q(3, 20), Q(45, 2048), Q(3, 352)], "cubic summands")
    low, high = limits(beta)
    require(Q(-8369924554, 10**12) < low <= high < Q(-8369924553, 10**12),
            "cubic drift")
    print("PASS: -0.008369924554 < D(2/3) < -0.008369924553")
    print("PASS: the unique exact drift zero lies in (0.653796995327, 0.653796995328)")


def diagonal():
    require(Q(251, 100)**2 > Q(44, 7), "sqrt(2 pi)")
    require(Q(7, 4)**2 > 3 and Q(57, 25)**4 > 27, "chord heights")
    require(Q(7, 4) + Q(53, 25)/4 == Q(57, 25) == 3-Q(72, 25)/4, "joins")
    require(Q(7, 5)**2 < 2 < Q(3, 2)**2 and 6 < Q(5, 2)**2, "intervals")
    # e <= 1 + 1 + 1/2 + (1/6)/(1-1/4) < 3, hence exp(-5/6) > 1/3.
    require(2+Q(1, 2)+Q(2, 9) < 3 and Q(1, 1200) > Q(1, 2000), "upper modes")
    x = symbols("x")
    a, A, b, B = 0, 1, -1, x
    for n in range(1, 17):
        a, A = A, expand(n*a-x*A)
        b, B = B, expand(n*b-x*B)
    require(min(Poly(B, x).all_coeffs()) >= 0 and Poly(B, x).degree() == 17, "Mills denominator")
    for left, right in [(1, R(3, 2)), (R(7, 5), 2), (2, R(5, 2))]:
        v = 1-1/x**2 if left != 2 else R(3, 2)-3/x**2
        if left == 1:
            C = 1+3*v/2
        elif right == 2:
            C = R(7, 4)+R(53, 25)*(v-R(1, 2))
        else:
            C = R(57, 25)+R(72, 25)*(v-R(3, 4))
        cleared = Poly(expand(x**6*(
            2*((x**2+2)*B-(x**3+3*x)*A)
            -(1-v)*C*(2*(1-v)*(B-x*A)+R(251, 300)*v*A)
            -(4+2*v)*B/2000)), x)
        n = cleared.degree()
        shifted = cleared.shift(left)
        transformed = Poly(sum(shifted.nth(j)*(right-left)**j*x**j*(1+x)**(n-j)
                               for j in range(n+1)), x)
        require(transformed.degree() == n and min(transformed.all_coeffs()) > 0,
                ("interval coefficient", left, right))
    print("PASS: three polynomial intervals and the upper-mode estimate give drift >= 1/2000")


if __name__ == "__main__":
    exact()
    diagonal()
