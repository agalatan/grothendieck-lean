"""Full second variation at the algebraic dimension-three spherical witness."""

from fractions import Fraction
from functools import cache
from itertools import combinations_with_replacement, product
from math import comb, prod

from sympy import QQ, CRootOf, symbols
from sympy.polys.matrices import DomainMatrix

t = symbols("t")
field = QQ.algebraic_field(CRootOf(2 * t**3 + t**2 - 2, 0))
a = field.unit
zero, one = field.zero, field.one
basis = [
    tuple(-v if i == side else v for i, v in enumerate(coords))
    for side in range(3)
    for coords in product(range(1, 4), repeat=3)
]
index = {v: i for i, v in enumerate(basis)}
witness = {
    (-1, 1, 1): a,
    (-1, 2, 2): one,
    (-1, 3, 3): one,
    (2, -1, 2): one,
    (2, -2, 1): -one,
    (3, 1, -3): one,
    (3, 3, -1): -one,
}


@cache
def cluster_moment(i, j, k, l):
    """E[z_i z_j conjugate(z_k z_l)] with negative indices denoting conjugates."""
    factors = (i, j, -k, -l)
    positive = sorted(v for v in factors if v > 0)
    negative = sorted(-v for v in factors if v < 0)
    if positive != negative:
        return 0
    return 2 if positive[0] == positive[1] else 1


def wick(u, v, s, h):
    return prod(cluster_moment(*cluster) for cluster in zip(u, v, s, h))


def matrix(entries, shape):
    rows = {}
    for (i, j), value in entries.items():
        if value:
            rows.setdefault(i, {})[j] = value
    return DomainMatrix(rows, shape, field)


def variation_matrices():
    dim = len(basis)
    energy = sum((v * v for v in witness.values()), zero)
    pairs = [(s, h, b * d) for s, b in witness.items() for h, d in witness.items()]
    gram, bilinear = {}, {}
    for i, j in combinations_with_replacement(range(dim), 2):
        u, v = basis[i], basis[j]
        g = b = zero
        for s, h, coeff in pairs:
            m = wick(s, u, h, v)
            if m:
                g += m * coeff
            m = wick(s, h, u, v)
            if m:
                b += m * coeff
        gram[i, j] = gram[j, i] = g
        bilinear[i, j] = bilinear[j, i] = b

    # grad_i F/4 = <R^2, R e_i>. Its contraction with R is F.
    first = [
        sum((bilinear[i, index[s]] * v for s, v in witness.items()), zero)
        for i in range(dim)
    ]
    fourth = sum((first[index[s]] * v for s, v in witness.items()), zero)
    mu = fourth / energy**2
    if fourth != 8 * (a**4 + 6 * a**2 - 2 * a + 18):
        raise ValueError("Gaussian quartic differs from the witness formula")
    if any(b != mu * energy * witness.get(u, zero) for u, b in zip(basis, first)):
        raise ValueError("nonzero first variation")

    real, imag = {}, {}
    for i, u in enumerate(basis):
        for j, v in enumerate(basis):
            common = 4 * gram[i, j] - (2 * mu * energy if i == j else zero)
            real[i, j] = (
                common
                + 2 * bilinear[i, j]
                - 4 * mu * witness.get(u, zero) * witness.get(v, zero)
            )
            imag[i, j] = common - 2 * bilinear[i, j]
    return matrix(real, (dim, dim)), matrix(imag, (dim, dim))


def tangents(imaginary):
    # First column is scaling (real sector) or overall phase (imaginary sector).
    cols = [{index[s]: v for s, v in witness.items()}]
    for cluster in range(3):
        for i in range(1, 4):
            for j in range(i if imaginary else i + 1, 4):
                col = {}
                for s, v in witness.items():
                    k = s[cluster]
                    if abs(k) not in (i, j):
                        continue
                    sign = 1 if k > 0 else -1
                    new = list(s)
                    new[cluster] = sign * (j if abs(k) == i else i)
                    pos = index[tuple(new)]
                    coeff = sign if imaginary else (1 if abs(k) == i else -1)
                    col[pos] = col.get(pos, zero) + coeff * v
                cols.append(col)
    entries = {(i, j): v for j, col in enumerate(cols) for i, v in col.items()}
    return matrix(entries, (len(basis), len(cols)))


def isolate_root():
    lo, hi = Fraction(4, 5), Fraction(9, 10)

    def polynomial(x):
        return 2 * x**3 + x**2 - 2

    if not polynomial(lo) < 0 < polynomial(hi):
        raise ValueError("incorrect initial root bracket")
    for _ in range(128):
        mid = (lo + hi) / 2
        if polynomial(mid) > 0:
            hi = mid
        else:
            lo = mid
    return lo, hi


def positive_at_root(value, bracket):
    # ANP coefficients are given from the leading term to the constant term.
    lo, hi = bracket
    lower = Fraction(0)
    for power, q in enumerate(reversed(value.to_list())):
        coeff = Fraction(int(q.numerator), int(q.denominator))
        lower += coeff * (lo if coeff >= 0 else hi) ** power
    return lower > 0


def check_spectrum(hessian, tangent, bracket):
    if not (hessian * tangent).is_zero_matrix:
        raise ValueError("group tangent is outside the Hessian kernel")
    nullity = 0
    gap = field.convert(QQ(12, 25))
    for descending, multiplicity in hessian.neg().charpoly_factor_blocks():
        coeffs = list(reversed(descending))  # det(xI + H), in ascending order
        while coeffs[0] == zero:
            nullity += multiplicity
            coeffs.pop(0)
        # Remove exact zero eigenvalues. A positive constant and all positive
        # coefficients after the shift rule out any eigenvalue <= gap.
        for k in range(len(coeffs)):
            shifted = sum(
                (
                    comb(j, k) * coeffs[j] * (-gap) ** (j - k)
                    for j in range(k, len(coeffs))
                ),
                zero,
            )
            if not positive_at_root(shifted, bracket):
                raise ValueError("shifted spectral coefficient not proved positive")
    if nullity != tangent.rank():
        raise ValueError("flat directions beyond the group orbit")
    return nullity


def main():
    real, imag = variation_matrices()
    bracket = isolate_root()
    dims = tuple(
        check_spectrum(h, tangents(k), bracket)
        for h, k in [(real, False), (imag, True)]
    )
    if dims != (10, 14):
        raise ValueError(f"unexpected orbit dimensions: {dims}")
    radius = Fraction(1, 512)
    local_growth = Fraction(12, 25) * (1 - radius**2 / 24) - 192 * radius
    if 27**3 >= 12**4 or local_growth <= Fraction(1, 10):
        raise ValueError("finite-radius bound failed")
    print("Stationary in 162 real coefficient directions. Kernel dimensions: 10 + 14.")
    print("All 138 transverse quadratic eigenvalues exceed 12/25.")


if __name__ == "__main__":
    main()
