"""Exact checks for GROWING_BLOCKS.md. Agent-ID: codex-a6e3, #1136."""

from fractions import Fraction as Q
from itertools import combinations
from math import comb


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def transition():
    # Integral x^4(1-x)^4/(1+x^2) on [0,1] = rational part - pi.
    coeff = [0]*4 + [1, -4, 6, -4, 1]
    integral = Q(0)
    for k in range(8, 1, -1):
        integral += Q(coeff[k], k-1)
        coeff[k-2] -= coeff[k]
    require(coeff[:2] == [-4, 0] and integral == Q(22, 7), "pi upper bound")
    # 3/c < 1+sqrt(8), equivalently q_* > 1/2.
    excess = 9*integral/2 - 9
    require(0 < excess and excess**2 < 32 and integral < 4, "half mass")
    require(3**4 == 81 and 6 <= 2*9, "fourth moment induction")
    print("PASS: pi bound and half-mass transition")


def example(n):
    edges = list(combinations(range(n), 2))
    stars = [sum(1 << j for j, e in enumerate(edges) if i in e) for i in range(n)]
    rows = [stars[i] ^ stars[j] for i, j in edges]
    require(len(set(rows)) == len(edges), "distinct supports")
    require(all(x.bit_count() == 2*(n-2) for x in rows), "orders")
    # Each Gaussian sign change toggles the two endpoint signs.
    attainable = {0}
    for i, j in edges:
        attainable |= {x ^ (1 << i) ^ (1 << j) for x in attainable}
    require(attainable == {x for x in range(1 << n) if x.bit_count() % 2 == 0},
            "even vertex patterns")
    def products(x):
        return tuple(((x >> i) ^ (x >> j)) & 1 for i, j in edges)
    law = {products(x) for x in attainable}
    require(len(law) == len(attainable) and law == {products(x) for x in range(1 << n)},
            "pair-product law")
    connected = {0}
    triangles = []
    for i, j, k in combinations(range(n), 3):
        a, b, c = (edges.index(e) for e in ((i, j), (i, k), (j, k)))
        require(rows[a] ^ rows[b] ^ rows[c] == 0, "triangle")
        triangles.append({a, b, c})
    for tri in triangles:
        if connected & tri:
            connected |= tri
    require(len(connected) == len(edges), "single forced block")
    print("PASS: complete graph", n, "vertices,", len(edges), "forced terms")


def overlap():
    for d in range(2, 65):
        for k in range(d+1):
            # Multiply by d to keep the sum integral.
            total = 3*sum((d-r)*comb(k, r)*2**r for r in range(1, k+1))
            delta = total - d*(3**k-1)
            require(delta == 2*((d-k)*3**k-d), (d, k, "coefficient"))
            require(delta == -2*d if k == d else delta >= 0, (d, k, "sign"))
        require(Q(3**d-3, 3*(3**d-1)) == Q(3**(d-1)-1, 3**d-1),
                (d, "disjoint limit"))
    print("PASS: all overlap coefficients and disjoint limits through degree 64")


if __name__ == "__main__":
    transition()
    example(7)
    overlap()
