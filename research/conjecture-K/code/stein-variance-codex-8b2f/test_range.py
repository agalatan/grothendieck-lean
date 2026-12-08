"""Polynomial Stein test in odd orders. Exact arithmetic, codex-8b2f, #1148."""
from fractions import Fraction as F
from math import comb


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def D(a):
    return a*a + 10*a + 15


def block(p, n):
    """Fourth and sixth moments, E[U² tau_U²], and square-mode norms."""
    m4 = F(3**p + 3*(n-1), n)
    m6 = F(15**p + 15*(n-1)*3**p + 15*(n-1)*(n-2), n*n)
    g2 = F(3**p + (p-1)*3**(p-1), 3*p)
    w2g2 = F(15**p + (p-1)*9*15**(p-1), 15*p)
    b = (w2g2 + (n-1)*(2*3**(p-1) + g2 + n-2)) / (n*n)
    modes = [F(1)] + [F(comb(p, j)*2**j, n) for j in range(1, p+1)]
    modes[p] += F(2*(n-1), n)
    require(sum(modes) == m4, "fourth moment")
    require(sum(F(p-j, p)*x for j, x in enumerate(modes)) == m4/3, "Stein recurrence")
    return m4, m6, b, modes


def witness(d, n):
    """F is one half the sum of four independent copies of U_p U_q."""
    p, q = d//2, d-d//2
    u4, u6, bu, x = block(p, n)
    v4, v6, bv, y = block(q, n)
    v = r2v = F(0)
    for i, xi in enumerate(x):
        for j, yj in enumerate(y):
            if i+j:
                energy = xi*yj*F(d-i-j, d)**2
                v += energy
                r2v += energy*F(d-2*i-2*j, d)**2
    mixed = (p*p*bu*v6 + q*q*bv*u6 + 2*p*q*(u6/5)*(v6/5))/(d*d)
    b = mixed - 2*u4*v4/3 + 1
    return v/4, r2v/4, (b+3*v)/16


def atan_bounds(n):
    # Consecutive odd and even truncations of atan(1/n).
    lo = sum(F((-1)**k, (2*k+1)*n**(2*k+1)) for k in range(6))
    return lo, lo + F(1, 13*n**13)


def main():
    a, b = atan_bounds(5)
    x, y = atan_bounds(239)
    lo, hi = F(31, 10), F(22, 7)
    require(lo < 16*a-4*y < 16*b-4*x < hi, "Machin bounds")
    require(9*2/lo < 4*150*F(1, 100), "r/(1+r) < 1/10")
    require(4*15*F(95, 4) == 1425 and 6*1425 == 8550, "tangent")
    gap = 8550*F(19, 362)**2 - 72/lo
    require(gap > 0, "no weighted quadratic witness at 19 or below")
    # The single-pair mixed moment minus its gradient variance is quadratic
    # in the imbalance. Three distinct values determine its coefficients.
    for e in (F(0), F(1, 2), F(1)):
        p, q = (1-e)/2, (1+e)/2
        v = 2*(p*p+q*q)
        b = (15-2*3+1)*(p*p+q*q) + 2*(3-1)**2*p*q
        require(v == 1+e*e and b-v == 6+2*e*e, "pair moments")
    limit_gap = 9*(2/hi)*(21**2+1) - D(F(5, 2))**2
    require(limit_gap > 0, "balanced products at 21 and above")
    print("PASS squared comparison margins at 19 and 21:", gap, limit_gap)

    # A finite squarefree witness at the first successful odd order.
    v, r2v, b = witness(21, 2**26)
    cap = F(251, 100)
    require(b < cap*v, "finite witness mixed moment")
    ratio = (72/hi)*v*v/(r2v*D(cap)**2)
    require(ratio > F(26, 25), "finite witness residual")
    print("PASS d=21, N=2^26: B/V < 251/100 and squared slack factor > 26/25")


if __name__ == "__main__":
    main()
