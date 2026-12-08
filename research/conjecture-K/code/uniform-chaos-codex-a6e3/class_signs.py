#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Scalar and finite checks in the class-sign notes. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from itertools import product

from flint import arb as A, ctx


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def reflection():
    triples = list(product((-1, 1), repeat=3))
    total = 0
    for y in triples:
        # 3 H y, where H is the Householder reflection.
        hy = tuple(3 * z - 2 * sum(y) for z in y)
        values = sorted(abs(sum(xi * yi for xi, yi in zip(x, hy))) for x in triples)
        same = abs(sum(y)) == 3
        target = (3, 3, 3, 9) if same else (3, 5, 5, 7)
        require(values == sorted(2 * target), "conditional reflection law")
        require(sum(y) ** 2 - 3 == (6 if same else -2), "energy derivative")
        total += sum(values)
    require(Q(total, 64 * 3) == Q(13, 8), "mean times sqrt(3)")
    for signs in product((-1, 1), repeat=4):
        x, y, z, w = signs
        require(abs(x * (z + w) + y * (z - w)) == 2, "Boolean substitution")
    c = (2 / A.pi()).sqrt()
    for a in (A(1) / 10, A(1) / 3):
        value = 13 * a / (16 * A(3).sqrt()) + ((1 - a * a) / 2).sqrt()
        require(2 * (1 - a * a) > 12 * a * a, "offset range")
        if a < A(1) / 5:
            require(value < A("0.76") < c, "left endpoint")
        else:
            require(value > A("0.82") > c, "right endpoint")
        print("reflection endpoint", value)


def scalar():
    require(Q(8, 12) == Q(2, 3), "small sign cost")
    # In the variable x = 3^(m-1), the numerator is 3x-1-2x.
    require(3 - 2 == 1 and Q(3 - 1, 9 - 1) == Q(1, 4), "relative deficit")
    t, z = A(82) / 100, A(3) / 2
    log_mgf = t * A(2).log() + (z + t).lgamma() - z.lgamma()
    ell = A(2).log() + (z + t).digamma()
    require(ell - A(".0005") > A("1.301"), "tilted threshold")
    require(t * (ell + A(".0005")) - log_mgf < A(".215"), "tilted rate")
    require(Q(1301, 1000) - Q(13005, 10000) > Q(3, 10000), "discard")
    require(Q(215, 1000) + Q(3, 10000) < Q(2155, 10000), "mass exponent")
    require((A.pi() / 2).log() - 2 * A(".2155") > A(".02"), "sign exponent")
    require(A(".77") * 5407 / 6561 < 2 / A.pi(), "conditional cutoff")
    print("tilted mean", ell, "rate", t * ell - log_mgf)


if __name__ == "__main__":
    ctx.prec = 160
    reflection()
    scalar()
    print("PASS class-sign scalar and finite checks")
