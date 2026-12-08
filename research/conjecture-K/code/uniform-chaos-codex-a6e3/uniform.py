#!/usr/bin/env python3
"""Exact certificate for the uniform 909/1000 chaos bound. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import comb, factorial


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


# Polynomials in ascending powers.
def add(*polys):
    out = [Q(0)] * max(map(len, polys))
    for p in polys:
        for i, a in enumerate(p):
            out[i] += a
    return out


def mul(p, q):
    out = [Q(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            out[i + j] += a * b
    return out


def scale(k, p):
    return [k * c for c in p]


def positive_on_unit(p, label):
    """Power to Bernstein, then exact de Casteljau bisection on [0,1]."""
    n = len(p) - 1
    coeff = [sum(p[j] * Q(comb(i, j), comb(n, j)) for j in range(i + 1))
             for i in range(n + 1)]
    stack = [(coeff, 0)]
    while stack:
        b, depth = stack.pop()
        if min(b) > 0:
            continue
        require(depth < 16 and b[0] > 0 and b[-1] > 0, label)
        left, right = [b[0]], [b[-1]]
        while len(b) > 1:
            b = [(x + y) / 2 for x, y in zip(b, b[1:])]
            left.append(b[0])
            right.append(b[-1])
        stack.extend([(left, depth + 1), (right[::-1], depth + 1)])


def atan_sum(q, count):
    return sum(Q((-1)**i, (2*i + 1) * q**(2*i + 1)) for i in range(count))


def profile_upper():
    # Machin's identity, with alternating Taylor bounds.
    pi_lo, pi_hi = Q("3.14159265"), Q("3.14159266")
    require(pi_lo < 16*atan_sum(5, 8) - 4*atan_sum(239, 3), "pi lower")
    require(pi_hi > 16*atan_sum(5, 9) - 4*atan_sum(239, 4), "pi upper")

    # z = inverse normal quantile divided by sqrt(pi/2).
    # z'' = (pi/2) z (z')^2. All Taylor coefficients increase with pi.
    n = 13
    z = [Q(0), Q(1)]
    for j in range(2, 2*n - 1):
        dz = [i*a for i, a in enumerate(z) if i]
        z.append(pi_hi * mul(z, mul(dz, dz))[j-2] / (2*j*(j-1)))
    zz = mul(z, z)
    w = [2/pi_lo, Q(-1)]
    for j in range(2, n):
        w.append(pi_hi * zz[2*j - 2] / (2*j*(2*j-1)))
    # Round up the coefficients multiplying t^j - t^n, then pin W(1)=0.
    w = [Q(-((-a * 10**10) // 1), 10**10) for a in w]
    return w + [-sum(w)]


def main():
    K, L, A, B = Q("2.24072"), Q("0.44"), Q("0.52815"), Q("0.0035")
    # log(5/4) = 2 atanh(1/9).
    alpha = 4 * sum(Q(1, (2*i+1)*9**(2*i+1)) for i in range(4))
    require(K * alpha > 1, "gradient factor")

    # P(x) = x p(x^2).
    p = scale(Q(1, 10**9), [370062745, 44827121, -44049123, 432878879,
                            -1450108682, 2666898173, -2457487192, 916828633])
    dp = [(2*i + 1)*a for i, a in enumerate(p)]
    positive_on_unit(dp, "P' positive")
    h = add(p, [-L])
    margin = add([A, -1], [0] + p, scale(-K, mul(profile_upper(), dp)),
                 [0] + scale(-5, mul(h, h)))
    positive_on_unit(margin, "profile inequality")

    # B exp(alpha u) > (1-u)^2/20 + L(1-u) - 1 for u >= 0.
    n = 16
    f = add([B * alpha**j / factorial(j) for j in range(n+1)],
            [1 - L - Q(1, 20), L + Q(1, 10), -Q(1, 20)])
    # Multiply f(t/(1-t)) by (1-t)^n.
    compact = add(*([0]*j + [a * (-1)**k * comb(n-j, k) for k in range(n-j+1)]
                    for j, a in enumerate(f)))
    positive_on_unit(compact, "spectral inequality")
    require(A + B < (Q(16, 25) + B) * Q(909, 1000)**2, "final comparison")
    print("PASS: profile, spectral multiplier, and strict 909/1000 bound (exact rationals)")


if __name__ == "__main__":
    main()
