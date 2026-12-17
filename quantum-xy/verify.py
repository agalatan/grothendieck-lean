#!/usr/bin/env python3
"""Exact scalar checks for the 0.7224 XY theorem. Standard Python 3 only.

The edge table is replayed by refinement.py. Polynomials are represented
in increasing order of degree. All interval endpoints are rational.
"""
from fractions import Fraction as Q
from math import comb

alpha, c, A = Q(9349, 10000), Q(156, 1000), Q(6337, 10000)
L, rho, target = Q(746, 1000), Q(72241, 100000), Q(7224, 10000)
boost, loss = Q(96, 265), Q(18, 265)
small_boost, small_loss = Q(145, 433), Q(25, 433)
J, retain = 4*(1-c), 1-2*loss
intercept, gradient = 2*alpha-2+loss/2, 2-loss
small_intercept, small_gradient = 2*alpha-2+small_loss/2, 2-small_loss
fixed = small_loss*(small_intercept+small_gradient/2)
pad = Q(1, 1000)
pi0 = Q(31415926, 10000000)
abs_scale = Q(6366, 10000)
roof = [Q(70237, 100000), Q(-193, 1000)]

def require(cond):
    if not cond:
        raise ArithmeticError("failed certificate")

def arctan_partial(q, n):
    return sum(Q((-1)**j, (2*j+1)*q**(2*j+1)) for j in range(n))

def poly(a):
    return a if isinstance(a, list) else [Q(a)]

def add(*args):
    ps = [poly(a) for a in args]
    out = [Q(0)] * max(map(len, ps))
    for p in ps:
        for i, x in enumerate(p):
            out[i] += x
    return out

def mul(*args):
    out = [Q(1)]
    for p in map(poly, args):
        old = out
        out = [Q(0)] * (len(old) + len(p) - 1)
        for i, x in enumerate(old):
            for j, y in enumerate(p):
                out[i+j] += x*y
    return out

def compose(p, q):
    out = [p[-1]]
    for x in reversed(p[:-1]):
        out = add(x, mul(q, out))
    return out

def split(bs):
    # de Casteljau subdivision at one half.
    a, b = [bs[0]], [bs[-1]]
    while len(bs) > 1:
        bs = [(x+y)/2 for x, y in zip(bs, bs[1:])]
        a.append(bs[0])
        b.append(bs[-1])
    return a, b[::-1]

def check(label, p, left, right, floor, *, quiet=False):
    # Represent p(left+(right-left)*x) in the degree-n Bernstein basis.
    coeff = compose(p, [left, right-left])
    n = len(coeff)-1
    bs = [sum(coeff[k]*Q(comb(i,k),comb(n,k)) for k in range(i+1))
          for i in range(n+1)]
    stack = [(bs, 0)]
    count, depth = 0, 0
    while stack:
        b, d = stack.pop()
        if min(b) >= floor:
            count += 1
            depth = max(depth, d)
        else:
            require(d < 24)
            stack.extend((v, d+1) for v in split(b))
    if not quiet:
        print(f"{label} >= {floor} on [{left},{right}]  ({count} pieces, depth {depth})")

def charge(t, attenuation=loss):
    return alpha*(1+t)-1+attenuation*(1-t)/4

# Numerator and positive denominator of the untruncated price plus L.
P = mul(4, [(1-c)*alpha-rho, rho-L, L])
B2 = mul([2*c-2*rho+L, -2*L], [2*c-2*rho+L, -2*L])

def price(u):
    d = (1-c)*alpha-rho*(1-u)-L*u*(1-u)
    return max(0, (2*c-2*rho+L*(1-2*u))**2/(4*d)-L)

def series():
    a, h = pi0/4, []
    for k in range(8):
        h.extend([Q(0), a])
        a *= Q((2*k+1)**2, 4*(k+1)*(k+2))
    return add(1, h, mul(-alpha, [1, 1]))

def verify():
    # Machin's formula. Even length is lower, odd length is upper.
    require(0 < pi0 < 16*arctan_partial(5, 8) - 4*arctan_partial(239, 3))
    require((16*arctan_partial(5, 9) - 4*arctan_partial(239, 2))*abs_scale < 2)
    require(0 < c < 1 and 0 < A < L and 0 < retain < 1)
    require(0 < small_loss < loss)
    for attenuation, gain in ((loss, boost), (small_loss, small_boost)):
        require(0 < gain and (1-attenuation)**2 + gain**2 == 1)
    require(rho > target > Q(7220, 10000) > Q(7210, 10000) > Q(5, 7))
    require(target-Q(5, 7) == Q(71, 8750))
    require(target-Q(6851, 10000) == Q(373, 10000))
    check("Gaussian surplus", series(), Q(0), Q(1), Q(0))
    increment = Q(1)
    for k, expected in enumerate((Q(1, 3), Q(4, 45), Q(64, 1575))):
        diff = increment/((2*k+1)*(2*k+3))
        require(diff == expected)
        increment += diff
    check("Vertex denominator", P, Q(0), Q(1, 2), Q(1, 4))
    check("Uniform price", add(mul(P, A+L), mul(-1, B2)), Q(0), Q(1, 2), Q(0))
    check("Affine price", add(mul(P, add(roof, L)), mul(-1, B2)), Q(0), Q(1, 2), Q(0))
    require(roof[0] + roof[1]/2 > 0)
    require(2*Q(1, 10**22) < Q(3, 2*10**11)**2)
    require((1-c)*alpha*Q(1, 10**22)+30000*Q(3, 2*10**11)+Q(1, 10**6) < rho-target)
    prob = Q(2617246, 2**24)
    require(0 <= prob-c < Q(1, 2**24))
    require(3*(prob-c) + (1-c)*Q(2, 10**7) < Q(5, 10**7))
    require(3*(1+target)/10**8 < Q(5, 10**7))
    print("PASS  Gaussian moments, vertex bounds and finite error budget")

if __name__ == "__main__":
    verify()
    from refinement import verify_refinement
    verify_refinement()
