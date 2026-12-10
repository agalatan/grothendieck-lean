#!/usr/bin/env python3
"""Wick counts, sharp skewness constant and P14 deficit. #1273, codex-4db8."""
from collections import Counter
from fractions import Fraction as Q
from itertools import permutations, product
from math import factorial, prod


def need(ok, what):
    if not ok:
        raise ArithmeticError(what)


def kind(p, q):
    """Cycle lengths classify a pair on at most three copies, up to slot swap."""
    a, b = sorted(sum(i != j for i, j in enumerate(r)) for r in (p, q))
    if not a:
        return {0: "one", 2: "X2", 3: "X3"}[b]
    if p == q:
        return {2: "Y2", 3: "Y3"}[a]
    return {(2, 2): "XX", (2, 3): "XY", (3, 3): "K"}[a, b]


def wick(n):
    # Each source copy has two labeled X slots. Split the resulting
    # 2-regular bipartite multigraph into two perfect matchings.
    ps = list(permutations(range(n)))
    counts = Counter()
    for pairing in permutations(range(2*n)):
        edges = [sorted((pairing[2*i]//2, pairing[2*i+1]//2)) for i in range(n)]
        names = {kind(p, q) for p in ps for q in ps
                 if all(sorted((p[i], q[i])) == edges[i] for i in range(n))}
        need(len(names) == 1, "ambiguous or missing decomposition")
        counts[names.pop()] += Q(1, 2**n)
    return counts


def derivative(a, b, c, d, e):
    # Sign numerator for (a+b*x^2+c*x^3)/(d+e*x^2)^(3/2).
    return (2*b*d-3*a*e, 3*c*d, -b*e)


def check_constants():
    m2, m3 = wick(2), wick(3)
    need(m2 == dict(one=1, Y2=1, X2=4), "second moment")
    need(m3 == dict(one=1, Y2=3, Y3=2, X2=12, X3=16, XY=24, XX=24, K=8),
         "third moment")
    for term in m2:
        m3[term] -= 3*m2[term]
    m3["one"] += 2
    need(all(m3[t] == 0 for t in m2), "centering")
    x3, y3 = m3["X3"]+m3["XX"], m3["Y3"]
    for a, b, c, d, e, expected in [
            (x3, m3["XY"], y3+m3["K"], 4, 1, (72, 120, -24)),
            (y3, m3["XY"], x3+m3["K"], 1, 4, (24, 144, -96))]:
        r, s, t = derivative(a, b, c, d, e)
        need((r, s, t) == expected and r > 0 and s+t >= 0 and t <= 0, "monotonicity")
        need(Q((a+b+c)**2, (d+e)**3) == Q(74**2, 125), "sharp constant")
    need(1+Q(74, 5) == Q(79, 5) and 1+Q(74, 15) == Q(89, 15), "deficit")
    print("All 24 and 720 labeled Wick pairings and both monotonicity checks pass.")


def mul(p, q):
    # Sparse holomorphic polynomials with Gaussian-integer coefficients.
    out = {}
    for i, (a, b) in p.items():
        for j, (c, d) in q.items():
            k = tuple(x+y for x, y in zip(i, j))
            r, s = out.get(k, (0, 0))
            out[k] = r+a*c-b*d, s+a*d+b*c
    return out


def moments(forms):
    # Directly integrate the powers of the squared vector norm by
    # orthogonality of monomials. The arbitrary scale cancels.
    def mass(p):
        return sum((a*a+b*b)*prod(map(factorial, i)) for i, (a, b) in p.items())

    u = sum(map(mass, forms))
    m2 = sum(mass(mul(p, q)) for p, q in product(forms, repeat=2))
    m3 = sum(mass(mul(mul(p, q), r)) for p, q, r in product(forms, repeat=3))
    j, m = m2-u*u, m3-3*u*m2+2*u**3
    need(0 < j <= 5*u*u, "variance")
    need(125*m*m <= 74**2*j**3, "skewness")
    return Q(j, u*u), Q(m, u**3)


def contraction_check(forms, j, m):
    """Check all contraction types separately on the complex pair."""
    def coefficient(i, k, f):
        # The symmetric coefficient array represents twice the input polynomial.
        a, b = forms[f].get((2-i-k, i+k), (0, 0))
        return (2*a, 2*b) if i == k else (a, b)

    def contraction(p, q):
        n = len(p)
        re, im = 0, 0
        for indices in product(range(2), repeat=3*n):
            i, k, f = indices[:n], indices[n:2*n], indices[2*n:]
            r, s = 1, 0
            for z in range(n):
                a, b = coefficient(i[z], k[z], f[z])
                c, d = coefficient(i[p[z]], k[q[z]], f[z])
                ac, bc = a*c+b*d, b*c-a*d
                r, s = r*ac-s*bc, r*bc+s*ac
            re, im = re+r, im+s
        need(im == 0, "nonreal contraction")
        return re

    u = contraction((0,), (0,))
    values = {}
    for p, q in product(permutations(range(3)), repeat=2):
        v = contraction(p, q)
        need(values.setdefault(kind(p, q), v) == v, "permutation symmetry")
    need(Q(4*values["X2"]+values["Y2"], u**3) == j, "tensor variance")
    raw = sum(weight*values[name] for name, weight in wick(3).items())
    need(raw/u**3-3*j-1 == m, "tensor third moment")


if __name__ == "__main__":
    check_constants()
    # Pure square, product, diffuse sums and a nonorthogonal complex family.
    square, product_xy = {(2, 0): (1, 0)}, {(1, 1): (1, 0)}
    need(moments([square]) == (5, 74), "sharp example")
    need(moments([product_xy]) == (3, 26), "product")
    need(moments([square, {(0, 2): (1, 0)}]) == (Q(5, 2), Q(74, 4)), "sum")
    a = {(2, 0): (1, 0), (1, 1): (1, 2), (0, 2): (0, 1)}
    b = {(1, 1): (2, -1), (0, 2): (-1, 1)}
    j, m = moments([a, b])
    contraction_check([a, b], j, m)
    need(125*m*m < 74**2*j**3, "strict overlap check")
    print("Overlapping example: variance / u^2 =", j, "and centered moment / u^3 =", m)
