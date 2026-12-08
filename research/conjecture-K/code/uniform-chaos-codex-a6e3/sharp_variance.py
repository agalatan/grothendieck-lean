#!/usr/bin/env python3
"""Sharp Stein variance by signed contraction squares, orders 2 through 40.

Agent-ID: codex-a6e3, #1164. Replay with python3 -IB -O.
The masks select columns only. No numerical solution or residual is trusted.
"""

from fractions import Fraction as Q
from itertools import permutations
from math import comb, gcd


# Rows ordered lexicographically by (m, r), 2 <= m < d, 2 <= r <= m even.
# Bit zero selects the first such row. The order-two objective is zero.
MASKS = [
    0,  # 2
    0x1,  # 3
    0x3,  # 4
    0x7,  # 5
    0x3e,  # 6
    0x1d5,  # 7
    0xed6,  # 8
    0xb7d4,  # 9
    0xb3f54,  # 10
    0x1f33654,  # 11
    0x1f733354,  # 12
    0x6de33b254,  # 13
    0x334c67b3255,  # 14
    0xcdb0ce33d651,  # 15
    0xb67c70c6bb1650,  # 16
    0xb76e1c30e6f112d0,  # 17
    0x47470e0c37de711751,  # 18
    0x858707068df7ce311751,  # 19
    0x24ac70707069f77ce111e50,  # 20
    0x9158e0707038efcf3c6117650,  # 21
    0x24581e0e0703c37efcf1c6113251,  # 22
    0x111707c3c0e0383177efcf0c6117240,  # 23
    0x81b83c0f01c068337777e7c7046131a91,  # 24
    0x40d81e03c0f01e068f67371e3c7042735a91,  # 25
    0x80b80f03e03c0740c0eef7f1f3e1c1042335991,  # 26
    0x80b80f01f01e01e0300dce777f3f1e1c3042735891,  # 27
    0x201300f83f00f00e00c03d9dee7f3f1f1e0410465198d3,  # 28
    0x802601f02f00f00f00e00e6f19dee3f3f0f0e04114631d8d3,  # 29
    0x2009803e05e00f00f007007c5d673bcfe1f3f0f060450c651d893,  # 30
    0x1002601f80bc01e00f007003c16dbd673fc7e3f1707020451c611f8c3,  # 31
    0x8027007c01f007c01e00780320b7de69d772fc3e3f0f01061411c259d8d1,  # 32
    0x8013803e005c01f003c00f00710b6cf6ce7dcff0fc7e1f0701021430c259d8d1,  # 33
    0x80138017016e00fc00f001c00e21370f3e77de1fc7f07c7e0f01010a1c30c25bc8d1,  # 34
    0x10013801f0197007e003e00f001c066e0b7671e73fe1fc3f07c3e0d01030a1c30c21bc8d1,  # 35
    0x20023001d0197001f001e003c007415cc067777af3ef1de1fc1f07c3e0503050e0c30c25bc8d3,  # 36
    0x8004e003b0097003f001f001e801e067602dcae6e77770ff0be0fc1f07c1e0503050a0c30c35988d3,  # 37
    0x200138007e01ee003f001f000f000e811c40b766dece7e737f0ff0be07c1f07c1a010105060c30475988d3,  # 38
    0x10008e0037001dc007e001f000f000f800e418cc1b7b3ceae5e71ff0df07e07c1f07c0a0305070e0c30433b8ad3,  # 39
    0x80047000dc00f7000fc003e000f000f0007018ee06df1f1d3cfce1ff0df05f07e07c1f034060b0507060c704b1e8ad3,  # 40
]


def check(ok, *info):
    if not ok:
        raise ArithmeticError(info)


def setup(d):
    keys = [(a, b, d-a-b) for a in range(d) for b in range(a+1)
            if b >= d-a-b >= 0]
    index = {t: i for i, t in enumerate(keys)}
    mult = [len(set(permutations(t))) * (comb(d, t[0])*comb(d-t[0], t[1]))**2
            for t in keys]
    score = [sum(i*i for i in t) for t in keys]
    s0 = sum(mult)
    z0 = sum(h*m for h, m in zip(score, mult))
    target = [m*(s0*h-z0) for h, m in zip(score, mult)]
    rows = {}
    for m in range(2, d):
        for r in range(2, m+1, 2):
            row = [0]*len(keys)
            for j in range(m+1):
                u = tuple(sorted((d-m, j, m-j), reverse=True))
                row[index[u]] += sum((-1)**k*comb(r, k)*comb(m-r, j-k)**2
                                     for k in range(r+1) if 0 <= j-k <= m-r)
            check(sum(row) == 0, d, m, r)
            rows[m, r] = row
    return keys, mult, score, target, rows


def solve(rows, rhs):
    """Integer elimination and rational back substitution on a square subsystem."""
    n = len(rows)
    A = [list(row)+[r] for row, r in zip(rows, rhs)]
    for i in range(n):
        k = next(k for k in range(i, n) if A[k][i])
        A[k], A[i] = A[i], A[k]
        B = A[i]
        for j in range(i+1, n):
            R = A[j]
            if not R[i]:
                continue
            g = gcd(B[i], R[i])
            a, b = B[i]//g, R[i]//g
            tail = [a*x-b*y for x, y in zip(R[i+1:], B[i+1:])]
            h = gcd(*tail)
            R[i:] = [0] + [x//h for x in tail]
    x = [0]*n
    for i in range(n-1, -1, -1):
        R = A[i]
        x[i] = Q(R[-1]-sum(c*q for c, q in zip(R[i+1:], x[i+1:]) if c), R[i])
    return x


def dot(a, b):
    check(len(a) == len(b), "length")
    return sum(x*y for x, y in zip(a, b) if x)


def certify(d, mask):
    keys, mult, score, target, rows = setup(d)
    cols = [row for i, row in enumerate(rows.values()) if (mask >> i) & 1]
    check(mask >> len(rows) == 0 and len(cols) == len(keys)-1, d, "support")
    A = list(zip(*cols)) if cols else [()]
    check(len(A) == len(keys), d, "size")
    coef = solve(A[1:], target[1:])
    check(all(q > 0 for q in coef), d, "sign")
    check(all(dot(row, coef) == val for row, val in zip(A, target)), d, "identity")
    return Q(3*dot(mult, score), d*d*sum(mult))


def hermite_fourth(d):
    return sum(comb(d, m)**2 * comb(2*m, m) for m in range(d+1))


def check_ratio(d, xi):
    exact = Q(9*(hermite_fourth(d-1)-1), hermite_fourth(d)-3)
    check(xi == exact, "Hermite identity", d)
    check(abs(xi-1-Q(1, d)-Q(3, 4*d*d)) <= Q(3, d**3), "explicit error", d)


def row_moments():
    # The independent coefficient extraction uses
    # (2(cosh u - 1))^a = (exp(u/2) - exp(-u/2))^(2a).
    for m in range(41):
        weights = [comb(m, j)**2 for j in range(m+1)]
        for r in range(1, 9):
            direct = sum(w*(2*j-m)**(2*r) for j, w in enumerate(weights))
            expanded = 0
            for a in range(min(m, r)+1):
                moment = sum((-1)**k*comb(2*a, k)*(a-k)**(2*r)
                             for k in range(2*a+1))
                expanded += comb(m, a)*comb(2*m-2*a, m-a)*moment
            check(direct == expanded, "conditional generating function", m, r)


def algebra():
    # Difference in the last rational comparison in Section 2, in u=1/d.
    rhs = [1, Q(3, 4), -3]
    denominator = [1, 0, Q(3, 2), Q(9, 4), Q(27, 16)]
    difference = [1, Q(3, 4), Q(-9, 8), 0, 0, 0, 0]
    for i, a in enumerate(rhs):
        for j, b in enumerate(denominator):
            difference[i+j] -= a*b
    check(difference == [0, 0, Q(3, 8), Q(-27, 8), Q(9, 8),
                         Q(351, 64), Q(81, 16)], "rational comparison")
    # Centered identities after averaging a cyclic orbit. Each is a
    # homogeneous polynomial in x and y of degree at most four.
    for y in range(5):
        x, z = 1, -1-y
        triples = [(x, y, z), (y, z, x), (z, x, y)]
        for p, k in enumerate([3, -3, 1]):
            check(sum(a**p*(b-c)**2-k*a**(p+2) for a, b, c in triples) == 0,
                  "cyclic identity", y, p)


def obstruction():
    d = 8
    keys, mult, score, target, rows = setup(d)
    W = {(3,3,2): 24, (4,2,2): 80, (4,3,1): 24, (4,4,0): 192,
         (5,2,1): 0, (5,3,0): 24, (6,1,1): 75, (6,2,0): 80, (7,1,0): 75}
    w = [Q(W[t], 192) for t in keys]
    check(0 <= min(w) <= max(w) <= 1, "range")
    for t in keys:
        for i in t:
            if i:
                endpoint = tuple(sorted((i, d-i, 0), reverse=True))
                check(W[t] <= W[endpoint], t, i)
    check(all(dot(row, w) >= 0 for (_, r), row in rows.items() if r == 2),
          "order-two row")
    check([(ij, dot(row, w)) for ij, row in rows.items() if dot(row, w) < 0]
          == [((6,4), Q(-14,3)), ((7,6), Q(-35,8))], "higher rows")
    xi = Q(3*dot([a*b for a, b in zip(mult, score)], w), d*d*dot(mult, w))
    check(xi == Q(15275877,13431584) < Q(409251,359626), xi)
    check(dot(target, w) < 0, "relaxation")


if __name__ == "__main__":
    check(len(MASKS) == 39, "range")
    floors = [certify(d, mask) for d, mask in enumerate(MASKS, 2)]
    check(floors[3] == Q(9*319,2325) and floors[6] == Q(409251,359626), "examples")
    for d, xi in enumerate(floors, 2):
        check_ratio(d, xi)
    row_moments()
    algebra()
    obstruction()
    print("Explicit errors, cyclic identities and reference moments verified.")
    print("Sharp signed-row certificates verified in orders 2 through 40.")
    print("Order-eight obstruction to the weaker relaxation verified.")
