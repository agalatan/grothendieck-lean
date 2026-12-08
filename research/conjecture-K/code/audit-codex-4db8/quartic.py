#!/usr/bin/env python3
"""Exact local contractions for QUARTIC_FACET.md.  #1149, codex-4db8."""

from collections import defaultdict
from fractions import Fraction as F
from itertools import product


def check(actual, expected):
    if actual != expected:
        raise ArithmeticError(f"{actual!r} != {expected!r}")


def kron(a, b):
    return [[x * y for x in row for y in line] for row in a for line in b]


def matmul(a, b):
    cols = list(zip(*b))
    return [[sum(x * y for x, y in zip(row, col)) for col in cols] for row in a]


def clifford():
    # J = XZ.  Each word acts on four copies of R^2.
    letters = dict(I=[[1, 0], [0, 1]], X=[[0, 1], [1, 0]],
                   Z=[[1, 0], [0, -1]], J=[[0, -1], [1, 0]])
    words = ["XIII", "ZIII"] + ["J" + s for s in
                               "JII ZJI ZZJ ZXJ XIJ XJX XJZ".split()]
    matrices = []
    for word in words:
        p = [[1]]
        for letter in word:
            p = kron(p, letters[letter])
        check(p, list(map(list, zip(*p))))
        matrices.append(p)
    check(len(matrices), 9)
    for i, p in enumerate(matrices):
        for j, q in enumerate(matrices):
            pq, qp = matmul(p, q), matmul(q, p)
            for u, v in product(range(16), repeat=2):
                check(pq[u][v] + qp[u][v], 2 * int(i == j and u == v))
            check(sum(pq[u][u] for u in range(16)), 16 * int(i == j))
    return matrices


def square(t):
    # Sparse pair matrix product. Indices of each ordered pair stay separate.
    rows = defaultdict(list)
    for (a, b, c, d), x in t.items():
        rows[a, b].append((c, d, x))
    result = defaultdict(int)
    for (a, b, u, v), x in t.items():
        for c, d, y in rows[u, v]:
            result[a, b, c, d] += x * y
    return {k: v for k, v in result.items() if v}


def contractions(b):
    h1 = sum(x * b.get((a, c, j, d), 0) for (a, j, c, d), x in b.items())
    h2 = sum(x * x for x in b.values())
    return F(h1, 16**4), F(h2, 16**4)


def main():
    n = 32
    # The unnormalized Walsh matrix has Gram matrix n I.
    w = [[(-1)**bin(a & b).count("1") for b in range(n)] for a in range(n)]
    check(matmul(w, w), [[n * int(i == j) for j in range(n)] for i in range(n)])

    # Build the local tensor without the scalar H_ab / 16.
    q = defaultdict(int)
    for p in clifford():
        support = [(a, b, p[a][b]) for a, b in product(range(16), repeat=2)
                   if p[a][b]]
        for (u, v, x), (s, t, y) in product(support, repeat=2):
            q[u, v, s, t] += x * y
    q = {k: v for k, v in q.items() if v}
    check(sum(v * v for v in q.values()), 9 * 16**2)
    pure = square(q)
    check(pure, {k: 16 * v for k, v in q.items()})
    p1, p2 = contractions(pure)
    check((p1, p2), (F(-63, 16), 9))

    # Mixed ordered pairs in one U,V block. Codes 0..15 and 16..31
    # distinguish the two spaces. Compute both swaps and all four orientations
    # explicitly, without using the partial-transpose evaluation in the proof.
    mixed = {}
    for (u, v, s, t), x in q.items():
        for left in [(u, s + 16), (s + 16, u)]:
            for right in [(v, t + 16), (t + 16, v)]:
                mixed[left + right] = x
    check(sum(v * v for v in mixed.values()), 36 * 16**2)
    # The n^2 blocks cancel the common (1/sqrt(n))^4 in the contractions.
    m1, m2 = contractions(square(mixed))
    check((m1, m2), (F(-63, 32), F(225, 16)))

    h1, h2 = 2 * n * p1 + m1, 2 * n * p2 + m2
    test = 3 * h2 + 7 * h1
    check(3 * p2 + 7 * p1, F(-9, 16))
    check(3 * m2 + 7 * m1, F(909, 32))
    check(test, F(-243, 32))
    norm_sq = 6 * n * F(sum(x * x for x in q.values()), 16**2)
    check(norm_sq, 54 * n)
    defect = (288 * h1 + 12 * (72 * h2 + 144 * h1)) / norm_sq**2
    check(defect, F(-3, 4096))
    check(-4 * p1 / (p2 + 2 * p1), 14)
    check(3 * 1296 + 7 * 1296 - F(9 * 2**14, 8) < 0, True)
    print(f"pure H1,H2 per block = {p1}, {p2}")
    print(f"mixed H1,H2 total = {m1}, {m2}")
    print(f"dimension = {32*n}, 3 H2 + 7 H1 = {test}, normalized defect = {defect}")
    print("Necessary coefficient in a1 <= a3 + C a2: C >= 14")


if __name__ == "__main__":
    main()
