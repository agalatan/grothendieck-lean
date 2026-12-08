#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["sympy==1.14.0"]
# ///
"""Check all orders in the scalar comparison for the conditional variance lift.

Agent-ID: codex-a6e3. Refs #1164. Requires SymPy, uses exact arithmetic.
The interval for zeta and the sign of b are separate inputs.
"""

from variance_lift import coefficients

import sympy as sp
from math import comb

n, h, X, Y, Z = sp.symbols("n h X Y Z")
VARS = (n, h, X, Y, Z)


def check(test, why):
    if not test:
        raise ArithmeticError(why)


def pol(v):
    return sp.Poly(v, *VARS, domain=sp.QQ)


def lift(d, x, y):
    """Return a/b, eta, [P(h)/b, Q(h)/b] with free count h.

    x = zeta_(d-2), y = zeta_(d-1), zeta_j = 3 mu_j - j(j+1).
    """
    w = ((d-1)*(d-2)+x)/3
    q = (d*(d-1)+y)/3
    J = 3*q-d**2+4*d-3
    K = -5*d**3+48*d**2+15*d*w-106*d-18*w+66
    a = -2*(d-2)*(d-1)*K/(9*J)
    # eta/(1+eta) = -(d-1)^2 (d-2) alpha_(d-2)/(alpha_(d-1) (a/b)).
    odds = -(d-1)**2*(d-2)*((d-2)**2-w)/(((d-1)**2-q)*a)
    eta = sp.cancel(odds/(1-odds))
    (p1, p2, p3, p4, p5), (q1, q2) = coefficients(d, w, a, sp.Integer(1))
    i = d-h
    P = i*(p1+i*(p2+i*(p3+i*(p4+i*p5))))
    Q = i*(q1+i*q2)
    return a, eta, P, Q


def birth(z):
    return (z-2)*(3*z-1)/(2*z*(2*z-3))


def coeffs():
    """Scalar surplus divided by (-b_n/alpha_n) binom(n,h)^2 (n-h)(h-1)h^2."""
    _, eta, P, Q = lift(n, X, Y)
    _, eta1, _, Q1 = lift(n+1, Y, Z)
    alpha2 = (2*(n-2)**2-(n-2)-X)/3
    alpha1 = (2*(n-1)**2-(n-1)-Y)/3
    # (b_(n+1)/alpha_(n+1)) / ((b_n/alpha_n)*g_(n+1)).
    ratio = sp.cancel((n-1)**2*(n-2)*alpha2*eta1 /
                      (n*(n+1)**2*alpha1*eta*(eta1+1/(n+1))))

    def incoming(d, z, q):
        # H_(d-1,z-1) divided by (b_d/alpha_d) binom(d,z)^2.
        return sp.cancel(-4*z**2*(z-1)**2*(z-2)*(z-3)*(d-1)
                         * q.subs(h, z)/((z-1)*birth(z-1)))

    theta = 1/(h*(h-1))
    common = (n-h)*(h-1)*h**2
    raw = 2*h**2*(h-1)*P
    frozen = (n-h-1)*((n-h)/(h+1))**2*incoming(n, h+1, Q)/(n-1)
    debit = ((n+1)/(h+1))**2*incoming(n+1, h+1, Q1)*ratio
    free = ((h-1)*(1-birth(h-1))-1)*incoming(n, h, Q)/(n-1)
    # At h=2 there is no H. At h=3 the incoming H of free count 2 is zero.
    ps = sp.cancel(-raw/common)
    pf = sp.cancel(-(1-theta)*frozen/common) + sp.cancel((1-theta)*debit/common)
    pg = sp.cancel(-free/common)
    return ps, sp.cancel(ps+pf), sp.cancel(ps+pf+pg)


def transform(p, var, a, b=1):
    """The polynomial b^r p(var=a/b), r=degree in var."""
    j = VARS.index(var)
    r = p.degree(var)
    check(r >= 0, 'zero input polynomial')
    a, b = pol(a), pol(b)
    parts = [{} for _ in range(r+1)]
    for key, value in p.terms():
        k = key[j]
        parts[k][key[:j]+(0,)+key[j+1:]] = value
    return sum((sp.Poly.from_dict(c, *VARS, domain=sp.QQ)*a**k*b**(r-k)
                for k, c in enumerate(parts)), pol(0))


def box(p):
    # zeta_j = 3/4 + x/((1+x)j), x>=0. Continuity covers the upper
    # endpoint. Positivity there is checked by the leading coefficients.
    for var, j in [(X, n-2), (Y, n-1), (Z, n)]:
        deg = p.degree(var)
        p = transform(p, var, 3*j*(1+var)+4*var, 4*j*(1+var))
        check(p.degree(var) == deg, ('endpoint degree', var))
    return p


def certify(p, row, name):
    """Check n>=6, 2<=h<n on one of the four pieces."""
    if row < 5:
        r = transform(transform(p, h, row), n, n+6)
    else:
        # Simultaneous h=5+u, n=6+u+v. Use h,n as fresh u,v.
        r = transform(transform(p, h, 5+h), n, 6+h+n)
    bad = [(k, v) for k, v in r.terms() if v < 0]
    check(not bad, (row, name, bad[:2]))
    # At any choice of three endpoints take degrees 0 or the full
    # degree in the projective coordinates. The n=h=0 coefficient
    # is strictly positive in every case, also at the upper endpoints.
    for x in {0, p.degree(X)}:
        for y in {0, p.degree(Y)}:
            for z in {0, p.degree(Z)}:
                check(r.nth(0, 0, x, y, z) > 0, ('corner', row, name, x, y, z))


def zeta(j):
    def A(d):
        return sum(comb(d, i)**2*comb(2*(d-i), d-i) for i in range(d+1))
    return sp.Rational(9*j*j*(A(j-1)-1), A(j)-3)-j*(j+1)


def main():
    surpluses = coeffs()
    for d in (4, 5):
        for m in range(2, d):
            v = surpluses[min(m-2, 2)]
            point = {n: d, h: m, X: zeta(d-2), Y: zeta(d-1), Z: zeta(d)}
            check(v.subs(point) > 0, ('small', d, m))
    for j, v in enumerate(surpluses):
        a, b = sp.fraction(v)
        point = {n: 6, h: 2+j, X: 1, Y: 1, Z: 1}
        sign = sp.sign(b.subs(point))
        check(sign in (-1, 1), ('denominator orientation', j))
        for name, expr in [('numerator', a), ('denominator', b)]:
            p = box(pol(sign*expr))
            for row in ([2+j] if j < 2 else [4, 5]):
                certify(p, row, name)
    print('PASS scalar conditional-lift surplus, all n>=4 and 2<=h<n')


if __name__ == '__main__':
    main()
