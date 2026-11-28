"""Exact checks for the zero-bulk angular test and a missed linear profile."""

from math import comb

import sympy as sp


def check_angular_coefficients():
    zeta, a, abar = sp.symbols("zeta a abar", nonzero=True)
    projection = (a / zeta + abar * zeta) / 2
    for degree in range(12):
        actual = sp.expand(zeta * projection**degree).coeff(zeta, 0)
        expected = 0
        if degree % 2:
            n = degree // 2
            expected = sp.Rational(comb(degree, n), 2**degree) * a ** (n + 1) * abar**n
        if sp.expand(actual - expected) != 0:
            raise ValueError(f"incorrect first angular coefficient at degree {degree}")


def check_real_control():
    c, b = sp.symbols("c b")
    # S1 + S2 and S3 have gamma shapes 2c and c respectively.
    def centered_moment(shape, order):
        return sum(
            comb(order, j) * (-shape) ** (order - j) * sp.rf(shape, j)
            for j in range(order + 1)
        )

    for degree, expected in [(3, 0), (5, 48 * c * (1 - b**2))]:
        moment = sum(
            comb(degree, j) * (-b)**j * centered_moment(c, j)
            * centered_moment(2 * c, degree - j)
            for j in range(degree + 1)
        )
        if sp.rem(sp.expand(moment - expected), b**3 - 2, b) != 0:
            raise ValueError(f"incorrect centered gamma moment at degree {degree}")


if __name__ == "__main__":
    check_angular_coefficients()
    check_real_control()
    print("Angular coefficients 0–11 and centered gamma moments 3 and 5 passed.")
