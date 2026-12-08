"""Exact checks for the two-block mixture in TWO_BLOCKS.md, #1079.

Agent-ID: codex-4db8. Python 3.10+ and the standard library.
"""
from fractions import Fraction as Q
from math import comb, factorial, isqrt

C, B, Y = Q(5407, 6561), Q(27, 250), Q(9, 10)


def root(x):
    """Upper bound for a nonnegative rational square root."""
    return Q(isqrt(x.numerator * 10**16 // x.denominator) + 1, 10**8)


def moments(s, delta):
    """Coefficients in z of the raw moments of orders zero through ten."""
    m = [[Q(1)], [Q(0), Q(1)]]
    for k in range(1, 10):
        row = [Q(0)] + m[k]
        for j, a in enumerate(m[k-1]):
            row[j] += k * (s + (k-1)*delta) * a
        m.append(row)
    return m


def certificate(d, r, w):
    e = Q(1, d)
    t = Y*e
    u = r/2 + e
    ell = 3*r*Y**2/8 + r*Y**3*e/(6*(1-t)) - Y/2 + Y**2*e/8
    if not -1 < ell < 0:
        raise ArithmeticError("log normalization")
    z_upper = sum(ell**k / factorial(k) for k in range(7))
    gen = 2*Y/(1-t) * (root(2*u) + root(Q(5, 4))*Y*u)
    # 1 - 2P + P^2 (2/y + 5/6 + y/72), P = a*y - b*y^2.
    a, b = Q(4, 9), Q(2, 25)
    poly = [1, -2*a, 2*b, 0, 0, 0]
    for j, v in enumerate([a*a, -2*a*b, b*b]):
        for k, c in enumerate([2, Q(5, 6), Q(1, 72)]):
            poly[1+j+k] += v*c
    lo = moments(r-e**2, 0)
    hi = moments(r+e, e**2)
    q = [Q(0)] * 6
    for j, c in enumerate(poly):
        m, scale = (lo, Y/(2+t)) if c < 0 else (hi, Y/2)
        for k, v in enumerate(m[2*j][::2]):
            q[k] += c*scale**(2*j)*v
    # Degree-five Bernstein coefficients of Q(x) on [0,1].
    bern = [sum(q[j]*Q(comb(k, j), comb(5, j)) for j in range(k+1))
            for k in range(6)]
    slope = bern[5] - bern[0]
    if 10*slope > -Q(4, 7) or any(v > bern[0] + k*slope/5 for k, v in enumerate(bern)):
        raise ArithmeticError("decreasing chord majorant")
    if z_upper*(1 + Q(4, 7)/20) > 1:
        raise ArithmeticError("average normalization")
    lead = z_upper*(bern[0] + slope*w)
    total = root(C * lead) + B*e*gen
    return total

def main():
    # Bound exp(Y/2) by summing to order four with a geometric tail.
    x = Y/2
    if sum(x**k / factorial(k) for k in range(5)) + x**5/(120*(1-x/6)) > Q(11, 7):
        raise ArithmeticError("outside degree loss")
    target = Q(7977, 10000)
    if not target**2 < Q(7, 11):
        raise ArithmeticError("Gaussian comparison")
    # r and w in hundredths. Each d is the lower endpoint of an infinite range.
    for d, r, w in [(35, 100, 95), (40, 100, 90), (100, 100, 60), (150, 100, 50),
                    (100, 105, 75), (100, 110, 95), (150, 110, 85), (250, 110, 80),
                    (180, 115, 100), (350, 115, 95)]:
        total = certificate(d, Q(r, 100), Q(w, 100))
        if total >= target:
            raise ArithmeticError((d, r, w, total))
        print(f"d >= {d}, r = {Q(r, 100)}, w >= {Q(w, 100)}: bound {total} < {target}")


if __name__ == "__main__":
    main()
