#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Sharp Stein variance by a reversible chain. Agent-ID: codex-a6e3, #1164.

FLINT finds a candidate potential. Python integer arithmetic checks all
equations and every even difference, independently of the linear solver.
"""

from fractions import Fraction as Q
from itertools import pairwise, permutations
from math import comb, lcm

from flint import fmpz_mat


def check(ok, *info):
    if not ok:
        raise ArithmeticError(info)


def potential(d, q, p):
    """Solve -L f = q H - p on unordered triples, fixing one additive constant."""
    cells = [(i, j, d-i-j) for i in range(d)
             for j in range(max(1, i), (d-i)//2+1)]
    idx = {c: n for n, c in enumerate(cells)}
    n = len(cells)
    mat = fmpz_mat(n, n)
    rhs = fmpz_mat(n, 1)
    for row, y in enumerate(cells[:-1]):
        rhs[row, 0] = sum(t*t for t in y)*q - p
        for a, b, c in permutations(range(3)):
            i, j, k = y[a], y[b], y[c]
            if i*j:
                dest = tuple(sorted((i, j-1, k+1)))
                mat[row, row] += i*j*j
                mat[row, idx[dest]] -= i*j*j
    mat[n-1, n-1] = 1
    vec = mat.solve(rhs).entries()
    den = lcm(*(int(x.denominator) for x in vec))
    return dict(zip(cells, (int(x*den) for x in vec))), den


def certify(d):
    q = hermite_fourth(d)-3
    p = 3*d*d*(hermite_fourth(d-1)-1)
    f, den = potential(d, q, p)
    check(den > 0 and q > 0, 'denominators', d)

    def at(i, j, k):
        return f[tuple(sorted((i, j, k)))]

    # Reconstruct the action from the three one-dimensional differences.
    # This includes the equation dropped at the most balanced triple.
    mass = moment = 0
    for i in range(d):
        for j in range(d-i+1):
            k = d-i-j
            if max(i, j, k) == d:
                continue
            h = i*i+j*j+k*k
            mult = (comb(d, i)*comb(d-i, j))**2
            mass += mult
            moment += mult*h
            v = at(i, j, k)
            score = 0
            for a, b, c in ((i, j, k), (j, k, i), (k, i, j)):
                if a and b:
                    score += a*b*b*(v-at(a, b-1, c+1))
                if a and c:
                    score += a*c*c*(v-at(a, b+1, c-1))
            check(score == den*(q*h-p), 'Poisson equation', d, i, j, k)
    check((mass, moment) == (q, p), 'reference law', d)
    for m in range(2, d):
        u = [at(d-m, j, m-j) for j in range(m+1)]
        for r in range(1, m+1):
            u = [b-a for a, b in pairwise(u)]
            if r % 2 == 0:
                check(min(u) >= 0, 'pointwise difference', d, m, r)
    return Q(3*moment, d*d*mass)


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


def dot(a, b):
    check(len(a) == len(b), "length")
    return sum(x*y for x, y in zip(a, b) if x)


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
    floors = [certify(d) for d in range(2, 101)]
    check(floors[3] == Q(9*319,2325) and floors[6] == Q(409251,359626), "examples")
    for d, xi in enumerate(floors, 2):
        check_ratio(d, xi)
    row_moments()
    algebra()
    obstruction()
    print("Explicit errors, cyclic identities and reference moments verified.")
    print("Sharp signed-row certificates verified in orders 2 through 100.")
    print("Order-eight obstruction to the weaker relaxation verified.")
