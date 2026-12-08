"""Exact tests of the quadratic projections and Hermite cumulant, #1076.

Agent-ID: codex-8b2f. Standard library only, runs with or without -O.
Use the binary Hermite product arithmetic already in the repository.
"""
from fractions import Fraction as Q
from math import comb, factorial, prod
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "uniform-chaos-codex-a6e3"))
from contractions import dot, square


def check(ok, *label):
    if not ok:
        raise ArithmeticError(label)


def example(d, t):
    # Unnormalized binary Hermite polynomial and its two partial derivatives.
    f = {(a, d-a): comb(d, a)*t[a] for a in range(d+1)}
    norm = dot(f, f)
    grad = [{(a, d-1-a): d*comb(d-1, a)*t[a+j] for a in range(d)} for j in (0, 1)]
    p = sum(Q(dot(u, v), d*norm)**2 for u in grad for v in grad)
    centered = {k: Q(v, norm) for k, v in square(f).items() if sum(k)}
    tau = {}
    for u in grad:
        for k, v in square(u).items():
            tau[k] = tau.get(k, 0) + Q(v, d*norm)
    check(tau.pop((0, 0)) == 1, "mean")
    s, V = dot(centered, centered)-2, dot(tau, tau)
    m2 = Q(dot(f, centered)**2, norm)
    check(all(isinstance(x, Q) for x in (s, V, m2, p)), "exact inputs", d)
    C = dot(centered, square(tau)) - m2/2
    if d > 2:
        a = {j: dot({k: v for k, v in centered.items() if sum(k) == 2*j},
                    centered) for j in range(1, d+1)}
        check(a[1] == 2*d*d*p, "quadratic mode", d)
        B = sum(a[j] for j in range(2, d)) - m2
        S = s/3 - 2*d*(d-1)*p - m2/2
        W = V - 2*(d-1)**2*p - m2/4
        check(B/d <= S <= (d-2)*B/d, "first moment", d)
        check(S*S <= B*W and W <= Q(d-1, d)*S - Q(d-2, d*d)*B, "secant", d)
        for j in range(1, d-2):
            check(W >= Q(2*j+1, d)*S - Q(j*(j+1), d*d)*B, "grid", d, j)
    return C, p


def graphs(d):
    # Enumerate upper triangles of symmetric, zero-diagonal matrices of row sum d.
    deg, edges = [d]*6, {}
    def go(i, j):
        if i == 5:
            if deg[5] == 0:
                yield edges
            return
        if j == 6:
            if deg[i] == 0 and max(deg) * 2 <= sum(deg):
                yield from go(i+1, i+2)
            return
        low = 1 if (i, j) in ((2, 3), (4, 5)) else 0
        if j == 5:
            low = max(low, deg[i])
        for r in range(low, min(deg[i], deg[j])+1):
            edges[i, j] = r
            deg[i] -= r
            deg[j] -= r
            yield from go(i, j+1)
            deg[i] += r
            deg[j] += r
    yield from go(0, 1)


def marked(d):
    total = Q(0)
    for r in graphs(d):
        nbr = [set() for _ in range(6)]
        for (i, j), n in r.items():
            if n:
                nbr[i].add(j)
                nbr[j].add(i)
        seen = {0}
        for _ in range(5):
            seen |= set().union(*(nbr[i] for i in seen))
        if len(seen) < 6:
            continue
        def match(left):
            if not left:
                return True
            i = min(left)
            return any(match(left-{i, j}) for j in nbr[i] & left)
        check(match(seen), "matching", d, r)
        total += Q(factorial(d)**3*r[2, 3]*r[4, 5],
                   d*d*prod(factorial(n) for n in r.values()))
    return total


for d in range(2, 11):
    maximum, purity = example(d, [1]+[0]*d)
    check(purity == 1 and maximum > 0, "Hermite", d)
    if d <= 5:
        check(marked(d) == maximum, "connected diagram count", d)
    for row in ([1]+[0]*(d-1)+[1], [0, 1]+[0]*(d-1),
                [((a*a+7*a+d) % 13)-6 for a in range(d+1)]):
        C, p = example(d, row)
        check(C**4 <= maximum**4*((1+p)/2)**3, "purity gap", d)
# For the radial order-four limit T=Z²−1, F=T/√2.
# Evaluate Gaussian moments via the same Hermite multiplication routine.
T = {(2, 0): 1}
T2 = square(T)
check(Q(dot(T2, T2), 2) - dot(T, T) - dot(T, T)**2 == 24, "radial limit")
check(Q(9, 25)**4*Q(5, 8)**10*Q(4, 3)**9 == Q(25, 3*8**4), "leading constant")
check(125**2 == 25**3 and Q(125, 9**2) > 1, "sixth moment squeeze")
print("PASS binary examples d=2..10, marked Wick diagrams d=2..5 and leading constant")
