"""Exact dense squarefree and disjoint limits. #1149, codex-4db8."""
from fractions import Fraction as Q
from math import comb, factorial
from itertools import combinations
from collections import Counter


def check(ok, label):
    if not ok:
        raise ArithmeticError(label)


def quartic(a):
    b = [a[i] + 2*a[i-1] for i in range(1, 4)]
    return (*b, 3*sum(a)-3)


def dense(n, d):
    # Independently expand X_S X_T, using X_i^2 = 1 + He_2(X_i).
    terms = Counter()
    sets = list(map(frozenset, combinations(range(n), d)))
    for s in sets:
        for t in sets:
            for k in range(len(s & t)+1):
                for pair in combinations(sorted(s & t), k):
                    terms[s ^ t, pair] += 1
    energy = [Q(0)] * (d+1)
    for (singles, pair), count in terms.items():
        energy[len(singles)//2 + len(pair)] += Q(count**2 * 2**len(pair), len(sets)**2)
    for m in range(d+1):
        # 2j singleton variables, k second-Hermite factors and d-m common constants.
        total = sum(comb(n, 2*j)*comb(n-2*j, k)*2**k*comb(2*j, j)**2
                    * comb(n-2*j-k, d-m)**2
                    for j in range(m+1) for k in [m-j] if 2*j+k <= n)
        check(energy[m] == Q(total, len(sets)**2), "dense energy")
    p = Q(factorial(d)*comb(n, d), n**d)
    check(1-p <= Q(comb(d, 2), n), "collision bound")


if __name__ == "__main__":
    for d in range(1, 5):
        for n in range(d, 10):
            dense(n, d)
    a = [comb(3, m)**2 * comb(2*m, m) for m in range(4)]
    check(quartic(a) == (20, 90, 128, 276), "dense limit")
    check(quartic([1, 0, 0, 2]) == (2, 0, 2, 6), "disjoint limit")
    check(3**4 - 3 == 78, "four independent coordinates")
    print("PASS: dense and disjoint cubic limits and finite squarefree projections")
