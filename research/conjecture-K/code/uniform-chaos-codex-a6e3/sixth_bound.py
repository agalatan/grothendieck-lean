#!/usr/bin/env python3
"""Scalar proof and small-order combinatorics in SIXTH_BOUND.md.

Agent-ID: codex-a6e3, #1169. Standard library only.
"""

from fractions import Fraction as Q
from math import comb as C, factorial as f

A, B, Z = Q(25, 16), Q(412, 225), Q(9, 16)
START = 47
D = Q(59, 10)


def check(test, why):
    if not test:
        raise ArithmeticError(why)


def scalar():
    d = START
    # Correlated Gaussian copies. A B^(9/5) Z^(-5/12) < D.
    a, b = Q(3, 4), Q(1, 3)
    check(1+a*a == A and (1-a*b)**2 == Z and 1+b*b+2*Z/A == B,
          'rotation')
    t = Q(5, 12)
    l = Q(15, 8)
    check((1-t)*(l-t) == t*(1+l-2*t) and Q(9, 5)+Q(1, d) <= l,
          'intersection threshold')
    check((2/B)**2 <= A and (3/B)**12 * Z**5 < A**12 and
          A**60*B**108 < Q(59, 10)**60*Z**25, 'rotation budget')
    # Positive coefficient P(k). y = 1+9d/5-k > 0, spaced by 2.
    z = 1/B**2
    for i in [1, 3, 5, 7, 9]:
        y = Q(i, 5)
        s0 = 1/(1-z)
        s1 = y*s0 + 2*z*s0**2
        s2 = y*y*s0 + 4*y*z*s0**2 + 4*z*(1+z)*s0**3
        cost = 9*(s1/25 + s1/(15*d) + (s2+s0)/(36*d*d))
        check(cost**5 * B**(5-i) < 1, ('residue', i))
    check(90**2 < 18**2*27 and 26 < Q(51, 10)**2 and
          32 < Q(5657, 1000)**2, 'cross estimates')
    ell = ((d+1)**4 * 4**d + Q(9, 4)*4**d + Q(225, 2)*d*Q(13, 4)**d
           + 18*Q(51, 10)**d + 3*Q(5657, 1000)**d)
    step = Q(d+1, d)
    check(d*ell < 24*D**d and step**5*4 < D and step**2*Q(13, 4) < D
          and step*Q(5657, 1000) < D, 'error tail')
    check(Q(1, 4) + Q(9*d, 125) <= Q(d, 12) and
          1 + Q(9*d, 5) <= 2*d, 'degree factors')
    check(3 + Q(24, 12) == 5 and 25*3 + 48 < 125, 'totals')

    def gain2(n):
        c = Q(5, 12) if n == 5 else Q(3, 8) if n <= 7 else Q(1, 3)
        return (c/5)**4 * (8/D)**(4*n) / (n**8*(3*n+1)**3)
    check(all(gain2(n) <= 1 for n in range(5, d)), 'small orders')
    check(1 < gain2(d) < gain2(d+1), 'crossover and monotonicity')
    check(gain2(60) > 1000**2 and gain2(100) > (2*10**12)**2,
          'cutoff gains')


def cross_counts():
    for d in range(2, 16):
        for m in range(2, d):
            for a in range(1, m):
                r = m-a
                for v in range(r, min(d, a+m)+1):
                    coef2 = Q(f(d)**2*f(2*a)*f(2*m),
                              (f(r)*f(d-v)*f(v)*f(v-r)*f(a+m-v))**2)
                    t = C(2*m, 2*r)*C(2*r, r)*C(2*a, v-r)**2
                    check(coef2 == C(d, v)**2*t, ('cross', d, m, a, v))
                    if v < d:
                        j = v-r
                        den = C(d, d-v)*C(d-j, d-v)*C(v+r, r)
                        check(coef2 == den*C(2*m, j+2*r)*C(2*a, j)*C(d, j),
                              ('partial symmetrization', d, m, a, v))
                    if v == d:
                        check(2*m > d and coef2 == C(2*m, d)*C(d, r)
                              * C(2*a, d-r)*C(2*m-d, r), 'endpoint')


def hermite_replay():
    # For rank one, the Wick product formula determines every mode exactly.
    for d in range(2, 14):
        sq = [C(d, m)**2*C(2*m, m) for m in range(d+1)]
        x2 = sq[-1]-2
        s = sum(sq)-3
        m3sq = 0 if d%2 else sq[d//2]
        var = sum(Q(d-m, d)**2*sq[m] for m in range(1, d))
        total = first = second = sixth = mixed = Q(0)
        for k in range(d%2, 3*d+1, 2):
            def term(m):
                t = (d+2*m-k)//2
                if not 0 <= t <= min(d, 2*m):
                    return 0
                return C(d, m)*C(2*m, m)*f(m)*C(d, t)*C(2*m, t)*f(t)
            # Convert J_m from normalized order 2m to raw He_(2m):
            # binom(d,m) / m!. The product F J_m has another 1/sqrt(d!).
            coeff = [Q(term(m), f(2*m)) for m in range(d+1)]
            norm = Q(f(k), f(d))
            sixth += norm*sum(coeff)**2
            q = Q(3*d-k, 6*d)
            rc = sum(coeff) - 3*(k == d)
            ft = sum(Q(d-m, d)*coeff[m] for m in range(1, d))
            check(q*rc == ft, ('cubic identity', d, k))
            mixed += norm*ft**2
            disc = ((6+9*x2)*(k == 3*d) + m3sq*((k == 0)+9*(k == 2*d)))
            if d < k < 3*d:
                disc += 9*sq[(k-d)//2]
            mass = norm*rc**2 - disc
            total += mass
            first += q*mass
            second += q**2*mass
        check(total == sixth-15*s-15-10*m3sq and 5*first == total and
              second == mixed-var-Q(m3sq, 2), ('spectral moments', d))


if __name__ == '__main__':
    scalar()
    cross_counts()
    hermite_replay()
    print('PASS spectral tail, cutoff gains, small cross counts and Hermite modes')
