#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Checks for PARTS_11_14, BALANCED and SCALE_TANGENT. Agent-ID: codex-a6e3.

From the repository root run
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py
"""

from fractions import Fraction as Q
from math import factorial

from flint import arb, ctx


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def covers():
    # The pairs (d, h) are certified separately in overlap.py.
    for d, h, x, a, rho in [
        (12, ".30", ".05", "1.29", ".715"),
        (20, ".283", ".08", "1.26", ".72"),
        (50, ".269", ".11", "1.234", ".72"),
        (100, ".264", ".12", "1.225", ".72"),
        (500, ".26", ".125", "1.22", ".72"),
        (2500, ".2584", ".13", "1.215", ".72"),
    ]:
        h, x, a, rho = map(Q, (h, x, a, rho))
        require(0 < rho < 1 and 0 < x < 1 and a > 1, "domain")
        delta = 2*(1+x)*h-Q(1, 2)
        require(0 < delta < Q(1, 2), "intersection range")
        require(8*a**3*delta < 27*(a-1)**2, "disjoint-pair ratio")
        factor = 1+(1/rho-1)*a*delta
        require(2*(1+x)*(1/rho-1)*a > factor, "increasing in H")
        lower = sum(h**k/factorial(k) for k in range(7))
        require(rho*factor < 1 and (rho*lower+(1-rho)*(1+x/(1+x)))*factor < lower,
                "dual bound")
        z = 2*h
        require(1+z+z**2/(2*(1-z/3)) < 2, "ordinary to tilted marginals")
        print("PASS d >=", d, "tilted marginal <=", x)


def tail_coefficients(poly):
    # Integral from s to infinity of exp(-x)*poly(x) = exp(-s)*H(s).
    result = []
    carry = arb(0)
    for k in reversed(range(len(poly))):
        carry = poly[k]+(k+1)*carry
        result.append(carry)
    return result[::-1]


def evaluate(coeffs, x):
    result = arb(0)
    for c in reversed(coeffs):
        result = result*x+c
    return result


def cubic():
    """Bracket the tangency and crossing for arbitrary independent noise."""
    root = arb(2).sqrt()
    scale = (arb.pi()/2).sqrt()

    def terms(x):
        integral = scale*(x/root).erf()
        a = x**3-3*x
        k = (x**2-1)*(-x**2/2).exp()
        base = 1+4*(-arb(3)/2).exp()
        return (a*integral/2+k-base, a*integral+k-(6+a*a).sqrt(), 6/(6+a*a))

    require(scale*(2/root).erf() > 1, "tail monotonicity")
    require(1+4*(-arb(3)/2).exp() < arb(6).sqrt(), "cubic alone")
    j, left, high = terms(arb("2.07541515101991"))
    _, right, low = terms(arb("2.07541515101992"))
    require(j > 0 and left < 0 and right > 0, "contact precedes crossing")
    require(arb(".4490365131583") < low and high < arb(".4490365131584"),
            "cubic threshold")
    print("PASS cubic threshold", low.str(18), high.str(18))


def quintic():
    # Each nonnegative radial polynomial has expectation one under Exp(1).
    polys = [[0, 0, 0, 0, arb(1)/24],
             [0, 0, 0, arb(16)/24, -arb(8)/24, arb(1)/24],
             [0, 3, -6, 4, -1, arb(1)/12]]
    tails = list(map(tail_coefficients, polys))
    require(all(abs(row[0]-1) < arb("1e-30") for row in tails), "normalizations")
    lower = [arb(0) for _ in tails]
    upper = [arb(0) for _ in tails]
    old = [arb(1) for _ in tails]
    prev = arb(1)
    steps = 100
    for i in range(1, 30*steps+1):
        x = arb(i)/steps
        negexp = (-x).exp()
        new = [negexp*evaluate(row, x) for row in tails]
        # e^(-v) I_0(v), v = alpha*x^5/240, decreases by angular averaging.
        v = 21*x**5/24000
        current = v.bessel_i(0, scaled=True)
        for j in range(3):
            mass = old[j]-new[j]
            require(mass > 0, "positive cell mass")
            lower[j] += mass*current
            upper[j] += mass*prev
        old, prev = new, current
    for j in range(3):
        upper[j] += prev*old[j]
    # All order comparisons below must be certain in Arb.
    require(lower[0]-upper[1] > 0, "matrix test passes")
    require(upper[0]-lower[2] < 0, "second split fails")
    for j in [1, 2]:
        print("Z*(lambda-beta_%d) bounds" % j,
              (lower[0]-upper[j]).str(9), (upper[0]-lower[j]).str(9))


if __name__ == "__main__":
    ctx.prec = 180
    covers()
    cubic()
    quintic()
