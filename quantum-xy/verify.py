#!/usr/bin/env python3
"""Exact scalar checks for the XY paper. Standard Python 3 only.

Running this file checks two certificates:
1. the earlier, coarser certificate (L = rho = 0.72021, A = 0.6151), kept
   because its constants and polynomial helpers are shared by refinement.py
   and audit.py. It is not the certificate of the paper;
2. the current certificate of the 0.7210 theorem (gamma = 0.72101, L = 0.75,
   A = 0.628 and the H table of Section 6), by calling refinement.py.
No solver, numerical quadrature or files required.
Coefficients in all arrays are in increasing order of degree.
"""
from fractions import Fraction as Q
from math import comb

alpha, c, A = Q(9349, 10000), Q(4, 25), Q(6151, 10000)
L = rho = Q(72021, 100000)
target = Q(7202, 10000)
boost, loss = Q(12, 37), Q(2, 37)
J, retain, D = 4*(1-c), 1-2*loss, Q(761, 1000)
intercept, gradient = 2*alpha-2+loss/2, 2-loss
fixed = loss*(intercept+gradient/2)
pad = Q(1, 1000)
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

def charge(t):
    return alpha*(1+t)-1+loss*(1-t)/4

def price(u):
    return max(0, (rho-2*c+2*rho*u)**2/(4*((1-c)*alpha-rho+rho*u*u))-rho)

def verify():
    # Machin's formula. Even length is lower, odd length is upper.
    require(0 < pi0 < 16*arctan_partial(5, 8) - 4*arctan_partial(239, 3))
    require(16*arctan_partial(5, 9) - 4*arctan_partial(239, 2) < Q(22, 7))
    require(0 < c < 1 and 0 < A < L == rho and Q(1, 2) < alpha < 1)
    require(0 < retain < 1 and 0 < boost and (1-loss)**2 + boost**2 == 1)
    require(rho > target > Q(18, 25) > Q(5, 7))

    x = [Q(0), Q(1)]
    a = pi0/4
    h = []
    for k in range(8):
        h.extend([Q(0), a])
        a *= Q((2*k+1)**2, 4*(k+1)*(k+2))
    E = add(1, h, mul(-alpha, add(1, x)))
    check("Gaussian surplus", E, Q(0), Q(1), Q(1, 20000))
    U = mul(J*retain, E)
    for i, j, center, offset, slope in [
            (0, 45, 45, 220, -240), (65, 78, 70, 77, 194), (78, 100, 80, 435, 554)]:
        line = add(Q(offset, 10000), mul(Q(slope, 1000), add(x, Q(-center, 100))))
        check(f"Retained surplus minus line at {center}/100", add(U, mul(-1, line)),
              Q(i, 100), Q(j, 100), Q(1, 100000))

    # The least nonnegative vertex price is bounded by A. The three
    # endpoint caps use the same numerator and positive denominator.
    P = mul(4, [(1-c)*alpha-rho, Q(0), rho])
    require(P[0] > 0)
    W = [rho-2*c, 2*rho]
    num = add(mul(W, W), mul(-rho, P))
    check("Vertex price ceiling", add(mul(A, P), mul(-1, num)), 0, Q(1, 2), Q(1, 10**6))
    for t, cap in [(Q(45,100), Q(498,1000)), (Q(65,100), Q(505,1000)),
                   (Q(78,100), Q(536,1000))]:
        rem = add(mul(cap, [1,-1-t], P), mul([-1,2], num))
        check(f"Endpoint cap at {t}", rem, 0, Q(1,2), Q(1,10000))
    require(A*A <= D*Q(498,1000))
    # Piecewise linear majorant for the endpoint cap. Each interval
    # interpolates endpoint inequalities by concavity in t.
    for i, cap, extra in [(45, 498, 0), (65, 505, -20), (78, 536, 232),
                          (78, 536, 324), (90, 0, 989)]:
        require((A if i == 90 else Q(cap,1000)) <=
                Q(498,1000) + Q(48,1000)*Q(i-45,100) + Q(extra,10000))

    # Check both polynomial inequalities on rectangles directly. Each
    # entry is a coefficient in m, itself a polynomial in t.
    B = [Q(1,2)+pad, Q(1,2)]
    width = [Q(1,2)+pad, Q(-1,2)]
    h = [charge(Q(0)), charge(Q(1))-charge(Q(0))]
    r = Q(31,50)
    for lo, hi, center in [(-1,-r/2,-r), (-r/2,r/2,Q(0)), (r/2,1,r)]:
        kappa = [Q(7,11)*(1-center**2/3), Q(7,11)*2*center/3]
        require(add(kappa, mul(Q(7,33), add(x,-center), add(x,-center))) ==
                [Q(7,11), Q(0), Q(7,33)])
        R = add(mul(boost,kappa), mul(2*loss,h))
        H = 4*c-A
        d = add(mul(2,B), -3)
        first = [[2*H-J*loss*intercept],
                 add(mul(H,d), mul(-2*A,B), mul(J,add(R,-loss*gradient)),
                     mul(-J*loss*intercept,B)), mul(-A,B,d)]
        rectangle("First endpoint", first, lo, hi, Q(1,1000))
        N = add(R, mul(loss*gradient,[Q(1,2),Q(-1,2)]), mul(-fixed,B))
        second = [[H-J*fixed], add(mul(H,width),mul(-A,B),mul(J,N)), mul(-A,B,width)]
        rectangle("Second endpoint", second, lo, hi, Q(1,1000), Q(2,5))
        if center == r:
            under = [Q(20335,100000), Q(1088,10000)]
            check("Net gain minus line", add(N,mul(-1,under)), 0, 1, Q(1,100000))

    # Small products. The negative t case only needs F(t) >= t.
    require(J*retain*(1-alpha) >= A*Q(1,5) and 4*c-A > A*pad)
    lo = Q(45,100)
    band = add(Q(498,1000), mul(Q(48,1000), add(x,-lo)))
    check("Gain slope", add(mul(J,under), mul(-D,add(1,mul(Q(2,5),width)))),
          lo, 1, Q(1,1000))
    check("Gain intercept", add(mul(under,add(4*c,mul(-1,band))), -D*fixed),
          lo, 1, Q(1,100000))
    # For 0 <= t <= .45, replace width by 1.21 and use the surplus line.
    # The result is bilinear, so it suffices to check its four corners.
    for t in (0,lo):
        for m in (0,Q(2,5)):
            g = ((under[0]+t*under[1])*m-fixed)/Q(121,100)
            require(Q(498,1000)+D*m <= 4*c+Q(22,1000)+Q(24,100)*(lo-t)+J*g)
    require(2*Q(1,10**22) < Q(3,2*10**11)**2)
    require((1-c)*alpha*Q(1,10**22)+30000*Q(3,2*10**11)+Q(1,10**6) < rho-target)
    print("PASS  earlier coarser certificate (not the paper's): exact ideal ratio >=", rho,
          " finite-precision target", target)

def transpose(rows):
    return [list(col) for col in zip(*rows)]

def rectangle(name, coeff, lo, hi, floor, mlo=Q(0)):
    # Bi-degree at most (2,2), including cases of lower degree.
    def bern2(p):
        a, b, d = (p + [Q(0)]*2)[:3]
        require(len(p) <= 3)
        return [a, a+b/2, a+b+d]
    mt = [bern2(compose(p, [lo, hi-lo])) for p in coeff]
    stack = [([bern2(compose(row, [mlo,1-mlo])) for row in transpose(mt)], 0)]
    count, depth = 0, 0
    while stack:
        table, k = stack.pop()
        if min(map(min, table)) >= floor:
            count += 1
            depth = max(depth, k)
        else:
            require(k < 40)
            # Transpose after splitting, alternating the coordinate each level.
            for child in zip(*(split(row) for row in table)):
                stack.append((transpose(child), k+1))
    print(f"{name} >= {floor} on [{lo},{hi}] x [{mlo},1]  ({count} pieces, depth {depth})")

if __name__ == "__main__":
    verify()
    from refinement import verify_refinement
    verify_refinement()
