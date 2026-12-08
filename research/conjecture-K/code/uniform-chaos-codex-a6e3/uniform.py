#!/usr/bin/env python3
"""Exact certificate for the uniform 908/1000 chaos bound. Agent-ID: codex-a6e3."""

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
    n = 20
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
    return w + [-sum(w)], pi_hi


def even(p):
    """Substitute x^2 for the polynomial variable."""
    out = [Q(0)] * (2*len(p) - 1)
    out[::2] = p
    return out


def main():
    q, K, A = Q("0.81"), Q("2.37281"), Q("0.5407")
    lam, mu, nu, eta = map(Q, ("0.3964", "0.01538", "0.0098", "0.059965"))
    b = 1 - nu/q
    # log(100/81) = 2 atanh(19/181).
    alpha = 2 * sum(Q(19, 181)**(2*i+1) / (2*i+1) for i in range(5))
    require(2*K*alpha > 1, "gradient factor")

    # P(x) = x p(x^2).
    p = scale(Q(1, 10**9), [
        356749994, 20650718, 278577279, -2335945674, 13464050194,
        -49271600478, 116499790636, -176663740146, 165743768942,
        -87503302408, 19883890103,
    ])
    dp = [(2*i + 1)*a for i, a in enumerate(p)]
    positive_on_unit(dp, "P' positive")
    w, pi_hi = profile_upper()
    base = even(add([A, -b], [0] + p, scale(-K, mul(w, dp))))
    for sign in (-1, 1):
        h = [-sign*mu] + even(add(p, [-lam]))
        slack = add(base, [0, -sign*nu], scale(-1/(4*eta), mul(h, h)))
        positive_on_unit(slack, f"profile inequality for sign {sign}")

    # M(u) / q^(2u) on [0,1], then u = 1 + v on [1,infinity).
    require(b - lam - eta - mu/q > 0, "spectral inequality on [0,1]")
    exp_lower = [alpha**j / factorial(j) for j in range(13)]
    f = add([b, lam, -eta], mul([nu/q, mu/q], exp_lower))
    n = len(f) - 1
    # Multiply f(t/(1-t)) by (1-t)^n.
    compact = add(*([0]*j + [a * (-1)**k * comb(n-j, k) for k in range(n-j+1)]
                    for j, a in enumerate(f)))
    positive_on_unit(compact, "spectral inequality on [1,infinity)")
    C = Q(908, 1000)
    require(b*q*q + nu*q == q*q and A < q*q*C*C, "projection bound")

    # High influence. Divide by sqrt(2/pi) and square twice.
    r = Q("0.954")
    k = pi_hi / 2
    require(r*(1-C*C) > k*(1-r)*C*C, "maximum at the join")
    a1, a2 = r*C*C, k*(1-r)*(1-C*C)
    require(a1 + a2 < 1 and (1-a1-a2)**2 > 4*a1*a2, "high influence")
    print("PASS: profile, spectral multiplier, strict 908/1000 bound, high influence")


if __name__ == "__main__":
    main()
