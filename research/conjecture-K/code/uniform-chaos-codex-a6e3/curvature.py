#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Enclose the transition in SLICES (6). Agent-ID: codex-a6e3.

From the repository root run
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/curvature.py
"""

from flint import arb, ctx


def require(condition, label):
    # Arb strict comparisons require certainty. Overlapping balls fail the check.
    if not condition:
        raise ArithmeticError(label)


def integral(beta, z, k):
    """Return (-d/dz)^k J_beta(z) for k = 0 or 1."""
    terms = ((1 - beta, 2*beta**2 - arb(1)/2),
             (2 - beta/2, -(1 - beta)*(3 - beta)),
             (arb(3), arb(15)/2))
    return sum(c * (a + k).gamma() * z.hypgeom_u(a + k, arb(1)/2 + k)
               for a, c in terms)


def check():
    ctx.prec = 220
    lo = arb("0.507281733028")
    hi = arb("0.507281733029")
    z = arb("8.337550280397393")
    require(arb(1)/2 < lo < hi < arb(21)/40, "parameter range")
    require(integral(lo, z, 0) < 0, "negative witness")
    value = integral(hi, z, 0)
    slope = integral(hi, z, 1)
    require(value > 0, "positive witness")
    require(value/19 < slope < value/15, "logarithmic derivative")
    for n in (19, 15):
        # s = 1/n, t = s/(1+s), u = t^(1+beta/2).
        u = (arb(1)/(n+1))**(1 + hi/2)
        q = 2*hi**2 - arb(1)/2 - (1-hi)*(3-hi)*u + arb(15)/2*u**2
        require(q < 0, "both test points between the two crossings")
    print("PASS 0.507281733028 < beta_c < 0.507281733029")


if __name__ == "__main__":
    check()
