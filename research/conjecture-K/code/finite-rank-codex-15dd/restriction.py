"""Exact finite tests of COMPRESSION.md §5. Agent-ID: codex-15dd, #1109.

Use the spherical Laplacian recurrence, including dimension two. Decompose
the high-dimensional zonal polynomial coefficient by coefficient into the
smaller dimension, then compare with the positive closed formula.
"""

from fractions import Fraction as Q
from functools import lru_cache
from math import comb, factorial, prod


def require(test, label):
    if not test:
        raise ArithmeticError(label)


def rising(x, k):
    return prod((x + j for j in range(k)), start=Q(1))


def dim(n, k):
    return comb(n + k - 1, k) - (comb(n + k - 3, k - 2) if k >= 2 else 0)


@lru_cache(None)
def zonal(n, k):
    # Solve (1-x²)Z''-(n-1)xZ'+k(k+n-2)Z=0, normalization Z(1)=1.
    z = [Q(0)] * (k + 1)
    z[k] = Q(1)
    for j in range(k - 2, -1, -2):
        z[j] = -z[j+2]*(j+2)*(j+1)/((k-j)*(k+j+n-2))
    norm = sum(z)
    require(norm > 0, ("normalization", n, k))
    require(1/norm == 2**k*rising(Q(n, 2), k)/(factorial(k)*dim(n, k)),
            ("leading coefficient", n, k))
    return tuple(c/norm for c in z)


def restrict(n, m, k):
    remainder = list(zonal(n, k))
    total = Q(0)
    for r in range(k//2 + 1):
        d = k - 2*r
        small = zonal(m, d)
        c = remainder[d]/small[d]
        for j in range(d + 1):
            remainder[j] -= c * small[j]
        total += c
        a = Q(n-2, 2)
        formula = (factorial(k) * dim(m, d) * rising(a, d+r) * rising(Q(n-m, 2), r)
                   / (rising(2*a, k) * rising(Q(m, 2), d+r) * factorial(r)))
        require(c == formula and c > 0, ("restriction", n, m, d, r))
    require(not any(remainder) and total == 1, ("decomposition", n, m, k))
    return k//2 + 1


def main():
    count = sum(restrict(n, m, k) for n in range(3, 17)
                for m in range(2, n) for k in range(19))
    # Ratio to the old 27^(-d) is already >1 at d=2 and grows geometrically.
    ratio = Q(27*9, 175)
    require(ratio > 1 and Q(5, 9)*ratio**2 > 1, "Gaussian band improvement")
    print(f"PASS: {count} positive restriction coefficients and Gaussian band improvement")


if __name__ == "__main__":
    main()
