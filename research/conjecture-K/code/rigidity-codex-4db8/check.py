"""Exact secondary checks for ANGLE_RIGIDITY.md (#1171, codex-4db8).

Run with python3 -IB -O. These finite checks do not prove the limiting laws.
"""

from fractions import Fraction as Q
from math import comb, factorial


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def chebyshev():
    # Coefficients in increasing order for P_m(z) = T_m(3 - 4z).
    previous, current = [1], [3, -4]
    b_prev, b = 1, 2
    for m in range(1, 81):
        check(sum(c * Q(1, 4)**j for j, c in enumerate(current)) == b, "P(1/4)")
        check(sum(map(abs, current)) == 2*b*b-1, "coefficient cost")
        check(6*b*b_prev >= (b+b_prev)**2, "interpolation")
        nxt = [0] * (m+2)
        for j, c in enumerate(current):
            nxt[j] += 6*c
            nxt[j+1] -= 8*c
        for j, c in enumerate(previous):
            nxt[j] -= c
        previous, current = current, nxt
        b_prev, b = b, 4*b-b_prev


def hermite():
    # Compare monomials X^i Z^j on both sides of the conditional
    # expansion He_m(r X + s Z), including all contraction terms.
    def coeff(m, i):
        if i > m or (m-i) % 2:
            return Q(0)
        k = (m-i)//2
        return Q((-1)**k * factorial(m), 2**k * factorial(k) * factorial(i))

    r, s = Q(3, 5), Q(4, 5)
    for m in range(21):
        for i in range(m+1):
            for j in range(m-i+1):
                left = coeff(m, i+j)*comb(i+j, j)*r**i*s**j
                right = sum(comb(m, k)*r**(m-k)*s**k*coeff(m-k, i)*coeff(k, j)
                            for k in range(j, m-i+1))
                check(left == right, "conditional expansion")


def constants():
    # Remove the displayed powers of pi, 1+T and exp(pi*T/2) in §6.
    g_sq, tg_sq = 8**2*Q(1, 4)/2, 8**2*Q(1, 16)/2
    check((g_sq + 4*tg_sq)/4 == 4, "weighted Cauchy")
    half_m4 = Q(8*4, (2+4)**2)/2
    check((half_m4/2)**3 == Q(8, 729), "Laplace constant")
    check(Q(2**4, 6**2 * 16) == Q(1, 36), "fourth moment loss")
    # After substituting exp(pi*T/6)=b/(eps*sqrt(L)), the first term
    # has powers (eps, L, b) = (5/2, 1, -2) before squaring.
    powers = tuple(2*(p-2*q) for p, q in zip((Q(1, 2), 0, 0), (-1, Q(-1, 2), 1)))
    check(powers == (5, 2, -4), "clipping exponents")
    for d in (4, 5, 10, 100, 10000):
        for l in (1, d, d**2, 11*d**2):
            t = Q(l, d*d)
            c = 1 + t/(1-Q(2, d)) + 2*(t+2)/(3*d)
            for share in (Q(1, 20), Q(1, 2), Q(1)):
                a = (1-Q(1, 2*d))*share
                b = 2*a/c
                check(b/d <= Q(1, 2), "slope")
                z = b-t*b*b/(4*(1-Q(2, d)))
                check(0 <= z <= b, "logarithm bound")
                cost = b*(1-share)/2+b*share/(4*d)+(t+Q(2, d))*b**3/(24*d)
                check(cost-z/2+b*b/8 <= -a*a/(2*c), "subspace loss")


if __name__ == "__main__":
    chebyshev()
    hermite()
    constants()
    print("PASS: Chebyshev through 80, Hermite through 20, scalar and subspace checks")
