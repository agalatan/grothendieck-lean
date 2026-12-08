#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["sympy==1.14.0"]
# ///
"""Polynomial identities for VARIANCE_LIFT.md, #1164. Agent-ID: codex-a6e3."""

from math import comb

import sympy as s


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def positive(expr, d, start, label):
    num, den = s.cancel(expr).as_numer_denom()
    for part in (num, den):
        coeffs = s.Poly(part.subs(d, d + start), d).all_coeffs()
        check(min(coeffs) >= 0 and coeffs[-1] > 0, label)


def moments():
    d, k, x, y = s.symbols('d k x y')
    diff = (2*(2*k+1)*(d-k)**2*(3*k+3-4*d) - k**3*(3*k-4*d))
    check(s.expand(diff-d**4+(10*d**2-10*d+3)*(d-k)**2
                   -9*(d-k)**2*(d-k-1)**2) == 0, 'telescoping')
    # x, y are A_(d-1), A_(d-2).
    ad = ((10*d**2-10*d+3)*x - 9*(d-1)**2*y)/d**2
    z = 9*(d-1)**2*(y-1)/(x-3)-(d-1)*d
    delta = 2*(3*d+z-3)/(x-1)
    check(s.cancel(9*d**2*(x-1)/(ad-3)
                   -9*d**4/(9*d**2-9*d+3-z+delta)) == 0, 'centered')

    def A(j):
        return s.Integer(sum(comb(j, k)**2*comb(2*k, k) for k in range(j+1)))

    def zeta(j):
        return 9*j**2*(A(j-1)-1)/(A(j)-3)-j*(j+1)

    lo = s.Rational(3, 4)
    for n in range(4, 14):
        check(lo <= zeta(n) <= lo+s.Rational(1, n), ('zeta', n))
    check(3**13-1 >= 14**4 and 15**4 < 3*14**4, 'growth')
    positive(9*d**4-(d**2+d+lo)*(9*d**2-9*d+3-lo+6/d**3),
             d, 14, 'lower zeta')
    positive((d**2+d+lo+1/d)*(9*d**2-9*d+3-lo-1/(d-1))-9*d**4,
             d, 14, 'upper zeta')

    def lift_gap(n, x, y):
        j = 3*n-3+x
        k = 27*n**2-78*n+54+(5*n-6)*y
        e = 9*(n-1)*j*(2*(n-2)**2-(n-2)-y)
        f = 2*k*(2*(n-1)**2-(n-1)-x)
        return (n-2)*(f-e)-n*e

    for n in (4, 5):
        check(lift_gap(n, zeta(n-1), zeta(n-2)) > 0, ('eta', n))
    positive(lift_gap(d, lo+1/(d-1), lo), d, 6, 'eta')


def coefficients(d, w, a, b):
    """P and Q, in ascending order with the constant term suppressed."""
    z = 36*(2*d-5)
    p1 = -(d-1)*(a*(180-72*d)+b*(-119*d**4+897*d**3+87*d*d*w
          -2498*d*d-351*d*w+3036*d+336*w-1352))/z
    p2 = (a*(180-72*d)+b*(-179*d**4+1249*d**3+105*d*d*w
          -3135*d*d-462*d*w+3455*d+411*w-1282))/z
    p3 = 3*b*(29*d**3-161*d*d+21*d*w+208*d+6*w-157)/z
    p4 = -27*b*(-d*d+d+3*w-6)/z
    p5 = -3*b/4
    q1 = b*(19*d*d-66*d-3*w+56)/(24*(2*d-5))
    q2 = -3*b/8
    return (p1, p2, p3, p4, p5), (q1, q2)


def row_polys(j, k):
    m, v = j+k, j-k
    return ((2*m-1)*v**2-m**2,
            3*m**2*(m-2)**2+(-12*m**3+50*m**2-56*m+12)*v**2
            +(4*m**2-16*m+15)*v**4)


def algebra():
    d, i, j, k, q, w = s.symbols('d i j k q w')
    m = j+k
    for r, scale, result in zip((2, 4), ((m-1)/2, (m-2)*(m-3)/4),
                                row_polys(j, k)):
        raw = sum((-1)**l*comb(r, l)*s.ff(j, l)**2*s.ff(k, r-l)**2
                  for l in range(r+1))
        check(s.expand(raw-scale*result) == 0, ('row', r))
        for h in range(r):
            for l in range(h+1):
                check(result.subs({j: l, k: h-l}) == 0, ('short', h, l))
    # Coefficient in the free operator on C_p times (Y-Z)^(2t).
    p, t = s.symbols('p t')
    k = p+1-j
    u = p*(3*p+1+4*t)/(2*(2*p+1))
    v = (j**2*(j-1+2*t)+k**2*(k-1+2*t))/(p+1)**2
    check(s.cancel(v-(p+2*t-u)-u*row_polys(j, k)[0]/(2*(p+1)**2*p))
          == 0, 'free operator')

    # Common scaling leaves the degree test unchanged.
    J = 3*q-d**2+4*d-3
    K = -5*d**3+48*d**2+15*d*w-106*d-18*w+66
    a, b = 2*(d-2)*(d-1)*K, -9*J
    P, Q = coefficients(d, w, a, b)

    def evaluate(poly, x):
        return sum(c*x**r for r, c in enumerate(poly, 1))

    def lift(x, y, z, center):
        H = x*x+y*y+z*z
        return sum(r*r*(r-1)*(H-2*r+1-center) for r in (x, y, z))

    k = d-i-j
    rhs = a*lift(i, j, k, q)
    for x, y, z in ((i, j, k), (j, k, i), (k, i, j)):
        rhs += b*x*x*(x-1)*lift(x-1, y, z, w)
        B, B4 = row_polys(y, z)
        rhs += evaluate(P, x)*B + evaluate(Q, x)*B4
    check(s.Poly(s.cancel(rhs), i, j).total_degree() == 2, 'quadratic')


if __name__ == '__main__':
    moments()
    algebra()
    print('PASS centered recurrence, bounds, signed rows and two-step identity')
