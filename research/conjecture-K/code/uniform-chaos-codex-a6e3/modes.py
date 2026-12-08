#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""A negative upper-mode correction for normalized He_7. Agent-ID: codex-a6e3."""

from math import factorial

from flint import arb, ctx


def main():
    ctx.prec = 128
    mesh = 4096
    sqrt_two = arb(2).sqrt()
    scale = (arb.pi() / 2).sqrt()
    norm_f = arb(factorial(7)).sqrt()
    norm_y = arb(factorial(12)).sqrt()

    def jets(t):
        w = 1 - scale*t*(t*t/2).exp()*(t/sqrt_two).erfc()
        return w, (3 + t*t)*w - 1

    total = arb(0)
    for i in range(7*mesh):
        # The ball contains the entire closed subinterval [i/mesh,(i+1)/mesh].
        x = arb(2*i+1, 1) / (2*mesh)
        h = [arb(1), x]
        for j in range(2, 13):
            h.append(x*h[-1] - (j-1)*h[-2])
        t = abs(h[7]) / norm_f
        lo, lo2 = jets(t.lower())
        hi, hi2 = jets(t.upper())
        w = lo.union(hi)
        w2 = lo2.union(hi2)
        u = h[6]**2 / factorial(6) - 1
        total += h[12]*(-x*x/2).exp()*(3*w + u*w2)
    result = total / (scale*mesh*norm_y)
    if not result > arb(7)/100:
        raise ArithmeticError(f"inconclusive lower bound: {result}")
    print("PASS: normalized integral on |X| <= 7 exceeds 7/100")


if __name__ == "__main__":
    main()
