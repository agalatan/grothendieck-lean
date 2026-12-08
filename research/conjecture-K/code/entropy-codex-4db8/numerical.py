# /// script
# requires-python = ">=3.10"
# dependencies = ["numpy", "scipy"]
# ///
"""Numerical diagnostics only for ENTROPY and SQUARED_TAILS. codex-4db8, #1196.

The example is F = sqrt(1-a²) He_d(X)/sqrt(d!) + a G with weight d for G.
This compares two independent integrals and does not certify their errors.
"""
from math import factorial, pi, sqrt

import numpy as np
from scipy.integrate import quad
from scipy.special import erf, eval_hermitenorm, roots_hermitenorm, roots_legendre

C = sqrt(2 / pi)


def wick(z, r, d):
    last, now = 1, z
    for j in range(1, d):
        last, now = now, z * now - j * r * last
    return now, last


def disk(d, v, n):
    # Formula (3) for the unnormalized single-coordinate example, then
    # divide by the standard deviation to return the relative deficit.
    grid, weights = roots_hermitenorm(n)
    nodes, coeff = roots_legendre(64)
    x = grid[:, None]
    y = grid[None, :]
    prob = np.outer(weights, weights) / (2 * pi)
    acc = 0.0
    for node, w in zip(nodes, coeff):
        # Flatten the integrable singularity at r = 1.
        t = (1 + node) / 2
        r = 1 - t*t
        z = sqrt((1+r)/2) * x + 1j * sqrt((1-r)/2) * y
        value, prev = wick(z, r, d)
        f = value / sqrt(factorial(d))
        a = d * (prev**2 / factorial(d-1) - r**(d-1))
        lo, hi = 1 + 2*v*v - r**d, 1 + 2*v*v + r**d
        q = f.real**2 / lo + f.imag**2 / hi
        acc += t*w*r*np.sum(prob*abs(a)**2*np.exp(-q))/sqrt(lo*hi)
    return acc / (2*d*(1+v*v))


def real(d, v):
    def integrand(x):
        f = eval_hermitenorm(d, x) / sqrt(factorial(d))
        val = abs(f) if not v else C*v*np.exp(-f*f/(2*v*v)) + f*erf(f/(sqrt(2)*v))
        return C*np.exp(-x*x/2)*val

    knots = roots_hermitenorm(d)[0]
    m = quad(integrand, 0, 15, points=knots[knots > 0], epsabs=1e-12)[0]
    return 1 - m / (C*sqrt(1+v*v))


print("N only: d, noise v, relative deficit by real integral, disk n=96, disk n=256")
for degree, noise in [(2, 0), (3, 0.75), (5, 2), (6, 8), (9, 20)]:
    print(degree, noise, *(f"{a:.10g}" for a in
          (real(degree, noise), disk(degree, noise, 96), disk(degree, noise, 256))))
