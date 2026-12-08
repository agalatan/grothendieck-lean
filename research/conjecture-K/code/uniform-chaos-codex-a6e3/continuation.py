#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Checks for PARTS_11_14, BALANCED, SCALE_TANGENT and MIXED_STABILITY. Agent-ID: codex-a6e3.

From the repository root run
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py
"""

from fractions import Fraction as Q
from math import factorial

from flint import arb, ctx


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def mixed_gap():
    # Error table in MIXED_STABILITY, in units rho^2. The Gaussian tail
    # constants use c > 3/4, also verified by the pi enclosure below.
    require(arb(2)/arb.pi() > arb(9)/16, "c > 3/4")
    require(Q(5, 4)*Q(4, 3) < 2 and Q(5, 4)*2 == Q(5, 2), "Stein norms")
    require(3*Q(1, 4) == Q(3, 4) and 15*(Q(1, 4)-Q(2, 5)+Q(1, 6)) == Q(1, 4), "Gaussian h moments")
    first = 6**3*Q(5, 2)
    second = 2*3*7*2
    third = 2*3*8*Q(5, 2)
    fourth = 2*3**2*4*Q(5, 2)*3
    fifth = Q(5, 2)*3
    sixth = 2*4*(1+2)
    require((first, second, third, fourth, fifth, sixth)
            == (540, 84, 120, 540, Q(15, 2), 24), "six errors")
    require(second+third+sixth == 228 and first+fourth+fifth <= 1088, "sum")
    require(Q(228, 320)+Q(1088, 320**2) < Q(3, 4), "local margin")
    require(Q(1, 24)*(1-Q(3, 4)) == Q(1, 96), "sharp asymptotic")
    require((6-Q(9, 2)-Q(3, 4))/(3*48) == Q(1, 192), "local slope")
    require(Q(48, 320**4)/(192*12) == Q(1, 48*320**4), "global slope")
    require(8*(3+12*Q(16, 9)) == Q(584, 3), "conditional transfer")
    print("PASS mixed stability and sharp limiting slope")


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


def dispersion():
    # Keep the individual factors in the mixed quadratic projection.
    rho, a = Q(7, 10), Q(4, 3)
    require(Q(1, 4) <= rho < 1 and a > 1, "weight domain")
    for d, h, cap in [(20, ".283", ".030"), (50, ".269", ".039"),
                      (100, ".264", ".042"), (500, ".26", ".045"),
                      (2500, ".2584", ".046")]:
        h, cap = Q(h), Q(cap)
        z = 2*h-Q(1, 2)+(1+2*rho)*cap
        require(0 < z < Q(1, 2) and 8*a**3*z < 27*(a-1)**2, "cover average")
        bracket = 1+(1/rho-1)*a*z
        require(bracket < 2*(1/rho-1)*a, "increasing in H")
        lower = sum(h**k/factorial(k) for k in range(7))
        require((rho+(1-rho)/lower)*bracket < 1, "dispersion bound")
        print("PASS d >=", d, "aggregate tilt <=", cap)
    lines = 2*(17**2+17+1)
    n = 5000
    require(lines == 614 and 18+3 >= 20 and 37**2 < 4*lines, "incidence obstruction")
    require(max(Q(18, lines), Q(3, n)) < Q(1, 6), "largest marginal")
    require(lines*Q(18, lines)**3+Q(1, 216)+Q(27, n**2) < Q(".030"),
            "example aggregate tilt")
    require(Q(1, 288)+(Q(324, lines)+Q(1, 36)+Q(9, n))/2 < Q(".283"),
            "example cost")
    require(Q(1, 6) > Q(".08"), "example exceeds the old cap")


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
    mixed_gap()
    covers()
    dispersion()
    cubic()
    quintic()
