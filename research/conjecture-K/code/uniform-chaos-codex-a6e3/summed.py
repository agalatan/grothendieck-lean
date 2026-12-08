#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""Rational verification for the summed Stein estimate. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial, isqrt, lcm


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def spectral_excess():
    # Rectangles for v in [0,1/4], beta in [0,1]. Bound v^(1/N) from above.
    check(sum(Q(45, 32)**j/factorial(j) for j in range(7)) > 4, "log 4")
    n, scale = 256, 10**12
    total = Q(0)
    for i in range(1, n+1):
        v, w = Q(i-1, 4*n), Q(i, 4*n)
        lo, hi = 0, scale
        threshold = i * scale**n
        while hi-lo > 1:
            mid = (lo+hi)//2
            if 4*n*mid**n >= threshold:
                hi = mid
            else:
                lo = mid
        check(4*n*hi**n >= threshold, "root bound")
        power, best = scale, Q(0)
        for j in reversed(range(n)):
            cap = Q(n-j, 2*n+j) * (Q(power, scale)-v**3) - (v-w**3)/2
            best = max(best, cap)
            power = (power*hi + scale-1)//scale
        total += best
    bound = 3 * Q(31, 30) * Q(961, 960) * total / (4*n)
    check(Q(31, 30)**2 > Q(16, 15), "Jacobian")
    check(bound < Q(19, 2000), "integrated spectral excess")
    print("PASS: excess <", Q(19, 2000))


def atan(q, n):
    return sum(Q((-1)**i, (2*i+1)*q**(2*i+1)) for i in range(n))


def constants():
    pi_lo = 16*atan(5, 28)-4*atan(239, 9)
    pi_hi = 16*atan(5, 29)-4*atan(239, 10)
    def roots(x):
        scale = 10**35
        k = isqrt(x.numerator*scale**2 // x.denominator)
        return Q(k, scale), Q(k+1, scale)
    return (roots(pi_lo/2)[0], roots(pi_hi/2)[1]), roots(Q(2))


def positive(p, label):
    # Bernstein coefficients on [0,5/2], scaled to integers.
    n = len(p)-1
    a = [c*Q(5, 2)**j/comb(n,j) for j,c in enumerate(p)]
    den = lcm(*(x.denominator for x in a))
    b = [int(x*den) for x in a]
    coeff = [sum(comb(i,j)*b[j] for j in range(i+1)) for i in range(n+1)]
    stack = [(coeff, 0)]
    while stack:
        b, depth = stack.pop()
        if min(b)>0:
            continue
        check(depth<14 and min(b[0], b[-1])>0, label)
        left, right = [b[0]<<n], [b[-1]<<n]
        for j in range(1,n+1):
            b = [x+y for x,y in zip(b,b[1:])]
            left.append(b[0]<<(n-j))
            right.append(b[-1]<<(n-j))
        stack.extend([(left,depth+1),(right[::-1],depth+1)])


def tangent():
    a, r = constants()
    # Coefficient in M_j(t x) from Taylor expansion of exp(-t x s).
    def term(j, k, scaled, upper):
        index = int(upper) if k%2 == 0 else int(not upper)
        moments = [a[index], Q(1)]
        for m in range(2,j+k+1):
            moments.append((m-1)*moments[-2])
        amp = 1 if not scaled else 2**(k//2)*(r[index] if k%2 else 1)
        return (-1)**k*moments[j+k]*amp/factorial(k)

    z = Q(11,10)
    # J(x) = 2 int_0^x M_0 - int_0^(sqrt(2)x) M_0.
    def jets(upper):
        n = 48 if upper else 47
        m = 47 if upper else 48
        p = [2*term(0,k,False,upper) if k<=n else Q(0) for k in range(49)]
        for k in range(m+1):
            idx = int(not upper) if k%2 == 0 else int(upper)
            p[k] -= r[idx]*term(0,k,True,not upper)
        return (sum(c*z**(k+1)/(k+1) for k,c in enumerate(p)),
                sum(c*z**k for k,c in enumerate(p)))
    value, slope = jets(True)
    check(slope < Q(534,1000) and value-z*jets(False)[1] < Q(125,1000),
          "concave tangent")

    # H(x) - (.331 - .29 x), using the affine bound on J.
    def line(x):
        return Q(3,16)*(Q(11,15)-Q(125,1000)-Q(534,1000)*x)-Q(331,1000)+Q(29,100)*x

    p = [Q(3,16)*(6*(term(3,k,False,False) if k<80 else 0)
                   -4*term(1,k,False,True)-3*term(1,k,True,True)) for k in range(81)]
    p[0] += line(0)
    p[1] += line(1)-line(0)
    positive(p, "profile")
    x = Q(5,2)
    check(line(x) > Q(3,16)*Q(11,2)/x**2 and line(1)>line(0), "profile tail")
    print("PASS: profile > 331/1000 - 29 x/100")


def assembly():
    a, b, c = Q(643, 2000), Q(29, 100), Q(27, 130)
    check(a == Q(331, 1000)-Q(19, 2000), "net intercept")
    check(c == Q(3, 10)*Q(9, 13), "middle-mode gain")
    k = a-b*b/(2*c)-c/2
    check(k == Q(1333, 87750) and 2*k/c == Q(2666, 18225), "signed estimate")
    check(k-c/14 == Q(437, 1228500) > 0, "mixed cumulant test")
    check(constants()[0][0] > Q(5, 4), "pi > 25/8")
    check(sum(Q(13, 8)**j/factorial(j) for j in range(6)) == Q(19839493, 3932160) > 5,
          "log 5")
    check(Q(21, 16)*Q(3, 5)-Q(9, 8)*Q(2, 5)-Q(3, 16)*Q(13, 8)-Q(19, 2000)
          == Q(373, 16000) > 0, "product margin")
    print("PASS: signed estimate, mixed cumulant threshold and product margin")


if __name__ == "__main__":
    spectral_excess()
    tangent()
    assembly()
