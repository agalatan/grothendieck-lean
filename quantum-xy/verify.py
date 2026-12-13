#!/usr/bin/env python3
"""Exact scalar certificate for the XY approximation note. codex-c71e.
Run with standard Python 3. No solver, numerical quadrature or files required.
Coefficients in all arrays are in increasing order of degree.
"""
from fractions import Fraction as Q
from math import comb

alpha, c, A = Q(9349, 10000), Q(171, 1000), Q(3, 5)
L = rho = Q(71651, 100000)
target = Q(7165, 10000)
boost, loss = Q(60, 229), Q(8, 229)
mid, slope = Q(79, 125), Q(23, 1000)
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

def endpoints():
    # Replay the four hand calculations from Section 6, independently of
    # subdivision. Each polynomial in m has degree at most two.
    J = 4*(1-c)
    for x, b, center, leading in [
        (Q(-1), Q(0), Q(0), Q(0)),
        (mid, (1+mid)/2, Q(2786,10000), Q(6697728,10**7)),
        (Q(1), Q(1), Q(414,1000), A),
        (Q(49,50), Q(1), Q(41,100), A)]:
        e = slope*max(0,x-mid)
        kappa = Q(7,11)*(1+Q(31,50)*(2*x-Q(31,50))/3)
        R = boost*kappa + loss*(1+x)
        H = 4*c+J*e-A
        constant = 2*H-J*loss
        linear = -(3-2*b)*H-2*A*b+J*(R-loss*b)
        if x == 1:
            linear -= J*slope*(1-mid)**2
        require(A*b*(3-2*b)==leading)
        require(constant-leading*center**2>=0 and linear+2*leading*center>=0)
    print("All four endpoint square decompositions passed")

def verify():
    endpoints()
    # Machin's formula. Even length is lower, odd length is upper.
    require(0 < pi0 < 16*arctan_partial(5, 8) - 4*arctan_partial(239, 3))
    require(16*arctan_partial(5, 9) - 4*arctan_partial(239, 2) < Q(22, 7))
    require(0 < c < 1 and 0 < A < L == rho and 0 < alpha < 1)
    require(0 < loss < 1 and 0 < boost and (1-loss)**2 + boost**2 == 1)
    require(rho > target > Q(5, 7))

    x = [Q(0), Q(1)]
    a = pi0/4
    h = []
    for k in range(8):
        h.extend([Q(0), a])
        a *= Q((2*k+1)**2, 4*(k+1)*(k+2))
    E = add(1, h, mul(-alpha, add(1, x)))
    check("Gaussian surplus", E, Q(0), Q(1), Q(1, 20000))
    check("Gaussian surplus minus line", add(E, mul(-slope, add(x, -mid))),
          mid, Q(1), Q(1, 100000))

    # The tangent to 7/11 (1+t²/3) at 31/50 lies below the absolute moment.
    r = Q(31, 50)
    kappa = [Q(7, 11)*(1-r*r/3), Q(7, 11)*2*r/3]
    require(add(kappa, mul(Q(7, 33), add(x, -r), add(x, -r))) ==
            [Q(7, 11), Q(0), Q(7, 33)])
    reward = add(mul(boost, kappa), mul(loss, add(1, x)))
    J = 4*(1-c)

    # Check the whole rectangle directly, independently of Lean's endpoint proof.
    # Columns in m are polynomial coefficients in t. Convert both coordinates
    # to the Bernstein basis on each leaf and split either variable as needed.
    for name, lo, hi, surplus, beta in [
        ("lower angles", Q(-1), mid, [Q(0)], [Q(1, 2), Q(1, 2)]),
        ("upper angles", mid, Q(49, 50), [-slope*mid, slope], [Q(1, 2), Q(1, 2)]),
        ("near endpoint", Q(49, 50), Q(1), [-slope*mid, slope], [Q(1)])]:
        H = add(4*c-A, mul(J, surplus))
        d = add(3, mul(-2, beta))
        coeff = [add(mul(2, H), -J*loss),
                 add(mul(-1, d, H), mul(-2*A, beta), mul(J, reward), mul(-J*loss, beta)),
                 mul(A, beta, d)]
        rectangle(name, coeff, lo, hi, Q(1, 10000))

    C = [(1-c)*alpha-rho, rho-L, L]
    D = [2*c-2*rho+L, -2*L]
    disc = add(mul(4*(L+A), C), mul(-1, D, D))
    check("Vertex discriminant", disc, Q(0), Q(1, 2), Q(1, 2500))
    require(2*Q(1, 10**22) < Q(3, 2*10**11)**2)
    require((1-c)*alpha*Q(1, 10**22)+1402*Q(3, 2*10**11)+Q(1, 10**6) < rho-target)
    print("PASS  exact ideal ratio >=", rho, " finite-precision target", target)

def transpose(rows):
    return [list(col) for col in zip(*rows)]

def rectangle(name, coeff, lo, hi, floor):
    # Bi-degree at most (2,2), including cases of lower degree.
    def bern2(p):
        a, b, d = (p + [Q(0)]*2)[:3]
        require(len(p) <= 3)
        return [a, a+b/2, a+b+d]
    mt = [bern2(compose(p, [lo, hi-lo])) for p in coeff]
    stack = [([bern2(row) for row in transpose(mt)], 0)]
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
    print(f"{name} >= {floor} on [{lo},{hi}] x [0,1]  ({count} pieces, depth {depth})")

if __name__ == "__main__":
    verify()
