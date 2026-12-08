#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Arb verification of the radial Fourier test in all orders d >= 5. Agent-ID: codex-a6e3."""

from flint import arb, ctx

ctx.prec = 100
C = arb(18) / 25
L = arb(6) / 5
R = arb(17) / 20
HALF_PI = arb.pi() / 2
SPLIT = 20000


def verify(r, terms, label, factor):
    # terms gives (negative log modulus, phase) for k = 1,...,m+1.
    # The last modulus bounds all omitted ones. Use the geometric tail.
    total = arb(1)
    power = arb(1)
    for decay, phase in terms[:-1]:
        power *= -r
        total += 2 * power * (-decay).exp() * phase.cos()
    tail = 2 * abs(power) * r * (-terms[-1][0]).exp() / (1 - r)
    bound = (1 + r*r) / (1 - r*r) * (total + tail)
    if not factor * bound < arb(6363)/10000 < arb(6366)/10000 < 2 / arb.pi():
        raise ArithmeticError(f"{label}: inconclusive upper bound {bound}")


def finite(d, projected):
    n = d*d // 5 if projected else (18*d*d - 30*d) // 25
    x = arb(1) / d
    angle = (arb(n)/2 + d) * x.atan()
    terms = []
    m = 100 if d < 20 else 20
    for k in range(1, m + 2):
        t = k*x
        decay = (arb(n)/4) * (1 + t*t).log()
        phase = k * (HALF_PI - angle) + (arb(n)/2) * t.atan()
        terms.append((decay, phase))
    verify(R if projected else R - x/2, terms, d, arb(11)/10 if projected else 1)


def infinite(projected):
    # Bound x=1/d and beta=floor(C*d^2-L*d)/d^2 without dividing by a ball at zero.
    h = arb(1) / SPLIT
    unit = arb("0.5 +/- 0.5")
    cap = arb(1)/5 if projected else C
    beta = cap - ((0 if projected else L)*h + h*h)*unit
    terms = []
    for k in range(1, 22):
        # y-y^2/2 <= log(1+y) <= y, 0 <= t-atan(t) <= t^3/3.
        decay = beta * k*k/4 * (1 - (k*h)**2/2 * unit)
        phase = (k*(HALF_PI - 1) + k*h*h/3 * unit
                 - cap*k**3*h/6 * unit)
        terms.append((decay, phase))
    verify(R if projected else R - h/2 * unit, terms, f"d >= {SPLIT}",
           arb(11)/10 if projected else 1)


if __name__ == "__main__":
    for projected in (False, True):
        infinite(projected)
        for degree in range(5, SPLIT):
            finite(degree, projected)
        print("PASS:", "projected" if projected else "full",
              "radial bound < 6363/10000 < 2/pi for all d >= 5")
