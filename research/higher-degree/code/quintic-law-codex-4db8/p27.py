#!/usr/bin/env python3
"""Coefficientwise proof for P27 of g80. Agent-ID: codex-4db8, #1263.

Use python3 -IB p27.py. All interval endpoints are integers in units 2^-512.
The x and y exponents of a monomial are separate dictionary keys.
"""
from fractions import Fraction as Q
from math import isqrt
from pathlib import Path
import runpy

V = runpy.run_path(str(Path(__file__).with_name("verify.py")))
check, dy = V["check"], V["dy"]
BITS = 512
S = 1 << BITS


def enclose(a):
    t = Q(a) * S
    return t.numerator // t.denominator, -((-t.numerator) // t.denominator)


class Poly:
    def __init__(self, value):
        self.terms = value if isinstance(value, dict) else {(0, 0): enclose(value)}

    def __add__(self, other):
        result = self.terms.copy()
        for key, (a, b) in poly(other).terms.items():
            l, h = result.get(key, (0, 0))
            result[key] = (l+a, h+b)
        return Poly(result)

    __radd__ = __add__

    def __neg__(self):
        return Poly({key: (-h, -l) for key, (l, h) in self.terms.items()})

    def __sub__(self, other):
        return self + (-poly(other))

    def __rsub__(self, other):
        return poly(other) + (-self)

    def __mul__(self, other):
        result = {}
        terms = poly(other).terms
        for (i, j), (a, b) in self.terms.items():
            if a == b == 0:
                continue
            for (p, q), (c, d) in terms.items():
                key = (i+p, j+q)
                l, h = result.get(key, (0, 0))
                if a >= 0 and c >= 0:
                    low, high = a*c, b*d
                else:
                    corners = (a*c, a*d, b*c, b*d)
                    low, high = min(corners), max(corners)
                result[key] = (l+low, h+high)
        return Poly({k: (l >> BITS, -((-h) >> BITS)) for k, (l, h) in result.items()})

    __rmul__ = __mul__

    def __truediv__(self, n):
        return self * Q(1, n)

    def dx(self):
        return Poly({(i-1, j): (i*l, i*h) for (i, j), (l, h) in self.terms.items() if i})


def poly(x):
    return x if isinstance(x, Poly) else Poly(x)


def root(n):
    v = isqrt(n*S*S)
    return Poly({(0, 0): (v, v+1)})


def square(p):
    return p*p


def polynomial_check(row):
    l, beta, ba, bb, nu = [Q(n, 10**6) for n in row]
    A = 1+ba
    B = -ba+bb*root(2)/2
    D = -ba-bb*root(2)/2
    X, Y = Poly({(1, 0): (S, S)}), Poly({(0, 1): (S, S)})
    T = X+Y
    g = l-2*beta+nu*root(3) + (beta-nu*root(3))*T + nu*root(3)*T*T/6
    a = A+D*X+B*Y
    h = D-B
    R = square(a)+square(h)*X*Y
    P = (g+2*X*g.dx())*R-X*g*R.dx()
    H = g*P
    H2, R2 = square(H), square(R)
    H4 = square(H2)
    H10 = square(H4)*H2
    m = square(a)-square(h)*X*Y
    c1 = m+2*h*Y*a
    c4 = (X-3*Y)*m+2*h*Y*(3*X-Y)*a
    numerators = [R, c1*root(2)/2, R*(T-2)/2,
                  c1*(T-2)*root(2)/4, c4*root(6)/12]
    base, slope = [], []
    for c in numerators:
        n = R*c
        d1 = (n.dx()-n)*H-n*H.dx()
        n1 = R2*d1
        d2 = (n1.dx()-n1)*H-3*n1*H.dx()
        base.append(n*H4 + X*g*g*R*d1*H2/2)
        slope.append(-3*n1*H2/4 - X*g*g*R*d2/2)

    rho = [Q(3, 4), -Q(4, 5), -Q(293, 500), -Q(253, 1000)]
    ab = 1-rho[2]**2-rho[3]**2
    gaps = [1-rho[0]**2, 1-rho[1]**2, ab, ab]
    check(min(gaps) > 0, "block contraction")
    majorant = square(Q(8, 5)+Q(3, 10)*Y)*square(1+X+X*X/2)*H10
    for u in (Q(0), Q(3666, 10**6)):
        w = [a0+u*a1 for a0, a1 in zip(base, slope)]
        cost = square(w[0])
        for z, r, gap in zip(w[1:], rho, gaps):
            cost += square(z-r*w[0])/gap
        # A smaller constant 3/2 in place of 8/5 must already fail at X=Y=0.
        control = Q(9, 4)*H10 - 3*cost/8
        check(control.terms[0, 0][1] < 0, "negative control unexpectedly passed")
        difference = majorant - 3*cost/8
        bad = sorted(k for k, (low, _) in difference.terms.items() if low < 0)
        check(not bad, f"negative coefficient at u={u}: {bad[:8]}")
        check(difference.terms[0, 0][0] > 0, "constant term")
        print("u =", u, "all coefficients nonnegative,", len(difference.terms), "terms")


def main():
    data, rows = V["load"]()
    row = rows["0.8860"]
    V["margins"](row)
    polynomial_check(row)
    rec = data["theorem3_ms_rows"][-1]
    check(rec["tag"] == "0.8860", "wrong row")
    C, mu = dy(rec["C_star_g80lc_dy"]), dy(rec["mu5_lo_h8gen_dy"])
    check(mu == Q(2491153132398589, 1125899906842624), "P27 curvature")
    ell = Q(row[0], 10**6)
    a, b = Q(882990, 10**6), Q(886227, 10**6)
    room = Q(1000, 1403) + ell**2 - max((a-ell)**2, (b-ell)**2) - C
    pi_hi = Q(31415927, 10**7)
    u = Q(3666, 10**6)
    old = data["theorem3_p27_full_cover"]
    check(Q(16, 25)*(pi_hi/4 - a*a) < dy(old["u_cap_hi_dy"]) < u, "remote energy")
    check(room >= dy(old["room_27_lo_dy"]), "stored room")
    gamma = (Q(8, 5)+Q(3, 20))**2*pi_hi
    check(gamma < Q(963, 100), "Gaussian integral")
    check(mu > Q(221, 100) and room > Q(701, 10**6), "P27 inputs")
    slack = room - 42*gamma*u*u/(4*mu)
    check(slack > Q(87, 10**6), "quadratic budget")
    print("P27 slack exceeds", (slack*10**6).__floor__(), "ppm with zero deficit allocation.")


if __name__ == "__main__":
    main()
