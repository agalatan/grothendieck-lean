#!/usr/bin/env python3
"""Exact scalar certificate for the XY approximation note. codex-c71e.
Run with standard Python 3. No solver, numerical quadrature or files required.
Coefficients in all arrays are in increasing order of degree.
"""
from fractions import Fraction as Q
from math import comb

alpha, c, L = Q(9349, 10000), Q(201, 1000), Q(65, 100)
A, B, rho = Q(7952, 10000), Q(645, 1000), Q(709005, 1000000)
pi0 = Q(31415926, 10000000)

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

def check(label, p, left, right, floor):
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
    print(f"{label} >= {floor} on [{left},{right}]  ({count} pieces, depth {depth})")

def verify():
    # Machin's formula. Even length is a lower bound, odd length is upper.
    require(0 < pi0 < 16*arctan_partial(5, 8) - 4*arctan_partial(239, 3))
    require(0 < c < 1 and 0 < alpha < 1 and 0 < B < A < 4*c)
    require(3*A/4 <= B and L > 0 and A-B/2 > 0)
    require(rho > Q(709, 1000))

    # x is t, v, or u respectively, as indicated by the proof.
    x = [Q(0), Q(1)]
    one_plus_x = add(1, x)
    a = pi0/4
    h = []
    for k in range(8):
        h.extend([Q(0), a])
        a *= Q((2*k+1)**2, 4*(k+1)*(k+2))
    E = add(1, h, mul(-alpha, one_plus_x))
    check("Gaussian surplus", E, Q(0), Q(1), Q(1, 20000))
    beta = add(1, mul(-1, x, x))
    E_v = compose(E, add(mul(2, beta), -1))
    edge = add(mul(add(4*c-A, mul(4*(1-c), E_v)), one_plus_x, one_plus_x),
               mul(-A, beta), B)
    check("Edge", edge, Q(0), Q(1,2), Q(1, 1000))
    near = add(4*c-2*A+B, mul(4*(1-c), E))
    check("Near endpoint", near, Q(19,20), Q(1), Q(1,20))

    C = [(1-c)*alpha-rho, rho-L, L]
    D = [2*c-2*rho+L, -2*L]
    for name, K, low in [("constant", L, Q(1,1000)),
                         ("affine", [A,-B], Q(1,50000))]:
        disc = add(mul(4, add(L,K), C), mul(-1, D, D))
        check("Vertex "+name, disc, Q(0), Q(1,2), low)
    print("PASS  exact ideal ratio >=",rho,"  target 709/1000")

if __name__ == "__main__":
    verify()
