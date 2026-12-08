#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Seventh-chaos terminal integral in ABSORPTION.md. Agent-ID: codex-a6e3."""

from math import factorial

from flint import arb, ctx


def hermites(x):
    h = [arb(1), x]
    for j in range(2, 13):
        h.append(x * h[-1] - (j - 1) * h[-2])
    return h


def main():
    ctx.prec = 100
    mesh = 8192
    u = arb(1) / 4**7
    coeff = [
        arb(factorial(7)) * (7 - m) * (4**m - u)
        / ((7 + m) * factorial(7 - m) * factorial(m)**2)
        for m in range(1, 7)
    ]
    total = arb(0)
    for i in range(8 * mesh):
        # This ball contains the whole closed cell [i/mesh,(i+1)/mesh].
        x = arb(2 * i + 1, 1) / (2 * mesh)
        h = hermites(x)
        a = sum(c * z for c, z in zip(coeff, h[2::2], strict=True))
        y = u * h[7]**2 / (2 * (1 - u) * factorial(7))
        total += a * (-y).expm1() * (-x * x / 2).exp()
    # Integral of A against the unnormalized Gaussian on [0,8].
    boundary = (-arb(32)).exp() * sum(
        c * z for c, z in zip(coeff, hermites(arb(8))[1::2], strict=True)
    )
    result = (total / mesh - boundary) * (2 / arb.pi() / (1 - u)).sqrt()
    if not result > 15:
        raise ArithmeticError(f"inconclusive lower bound: {result}")
    print("PASS: E[D A on |X| <= 8] > 15")


if __name__ == "__main__":
    main()
