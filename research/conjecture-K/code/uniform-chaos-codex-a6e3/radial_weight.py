"""Exact constants in the Janson research guides. Agent-ID: codex-a6e3.

From the repository root run python3 -IB -O
research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py
"""

from fractions import Fraction as Q
from math import factorial


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def exp_sum(x, degree):
    return sum(x**j / factorial(j) for j in range(degree + 1))


def weight():
    # N = floor(3d^2/4 - 4d/3). Then N/2 + d >= 3d^2/8 + d/3 - 1/2.
    d_min = 90
    require(Q(d_min, 3) >= Q(1, 2), "rounding")
    correction = 1 / (12 * Q(3, 8)**2 * d_min)
    lower = exp_sum(Q(4, 3), 6)
    require(lower == Q(124393, 32805) > Q(125, 33), "exponential")
    bound = (1 + correction) * (1 + Q(33, 125)) / 2
    require(bound == Q(96617, 151875) < Q(7, 11), "radial bound")
    # x^4(1-x)^4 = (1+x^2)(x^6-4x^5+5x^4-4x^2+4) - 4.
    coeff = [4, 0, -4, 0, 5, -4, 1]
    result = coeff + [0, 0]
    for i, a in enumerate(coeff):
        result[i + 2] += a
    result[0] -= 4
    require(result == [0, 0, 0, 0, 1, -4, 6, -4, 1], "division")
    require(sum(Q(a, i + 1) for i, a in enumerate(coeff)) == Q(22, 7), "integral")
    print("PASS: squared bound", bound, "slack below 7/11", Q(7, 11) - bound)


def examples():
    # Cubic zero-density comparison and the multilinear triangle variation.
    lower = exp_sum(Q(3, 2), 7)
    require(lower > 2 and (lower - 2)**2 > 6, "cubic")
    triangle = 2 * Q(4, 27) * 3 * Q(1, 3)**2  # angular second moment is one
    require(triangle == Q(8, 81) < Q(2, 3)**2 / 3 == Q(4, 27), "triangle")
    require(2 * 2 > Q(2, 3) * (2 * 3 - 2) == Q(8, 3), "full Hessian")

    # Sparse polynomials in x,y. The factors multiply to A^2 - 2 B^2.
    def square(poly):
        out = {}
        for (i, j), a in poly.items():
            for (k, l), b in poly.items():
                key = (i + k, j + l)
                out[key] = out.get(key, 0) + a * b
        return out

    p = square({(2, 0): 1, (1, 1): 2, (0, 2): 2, (0, 0): -3})
    for key, value in square({(1, 1): 2, (0, 2): 1}).items():
        p[key] -= 2 * value
    require({k: v for k, v in p.items() if v} == {
        (4, 0): 1, (3, 1): 4, (0, 4): 2, (2, 0): -6,
        (1, 1): -12, (0, 2): -12, (0, 0): 9,
    }, "quartic factorization")
    norm = factorial(4) + 16 * factorial(3) + 4 * factorial(4)
    require(norm == 216 and Q(24**2, 24 * norm) == Q(1, 9), "normalization")
    for xx, xy, yy in [(3, 0, 0), (Q(3, 5), -Q(6, 5), Q(12, 5))]:
        require(xx + 2 * xy + 2 * yy == 3 and 2 * xy + yy == 0, "crossing")
        require((4 * xx + 2 * xy + 5 * yy) * Q(1, 9) == Q(4, 3), "energy")
    print("PASS: cubic, triangle and quartic examples")


if __name__ == "__main__":
    weight()
    examples()
