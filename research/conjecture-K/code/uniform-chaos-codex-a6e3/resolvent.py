"""Exact certificate for the resolvent bound. Agent-ID: codex-a6e3, #1087.

Run python3 -IB research/conjecture-K/code/uniform-chaos-codex-a6e3/resolvent.py
from the repository root. Uses only Python's standard library and uniform.py.
"""

from fractions import Fraction as Q
from math import factorial
from pathlib import Path
from runpy import run_path

base = run_path(str(Path(__file__).with_name("uniform.py")))
add, mul, scale, check = (base[k] for k in ("add", "mul", "scale", "require"))
a = Q(41, 100)
C = Q(90743, 100000)**2


def profile():
    # Odd Chebyshev coefficients for h, rounded after numerical exploration.
    coeff = [41157749089, 1459175388, 360887818, 133359103, 58439330,
             27453623, 12977963, 5819152, 2261194, 602103]
    polys = [[Q(1)], [0, Q(1)]]
    for _ in range(2, 2*len(coeff)):
        polys.append(add([0]+scale(2, polys[-1]), scale(-1, polys[-2])))
    h = add(*(scale(Q(n, 10**11), T) for n, T in zip(coeff, polys[1::2])))
    check(not any(h[::2]), "odd")
    p = h[1::2]
    dp = [(2*j+1)*v for j, v in enumerate(p)]
    w, pi_hi = base["profile_upper"]()
    diff = add([1], scale(-1, p))
    lower = sum((-a)**i/factorial(i) for i in range(12))
    slack = add([C*lower], [0]+scale(-1/(1-a), mul(diff, diff)),
                scale(-1/a**2, mul(w, mul(dp, dp))))
    lo, hi = Q(".0000081541118"), Q(".0000081541123")
    base["positive_on_unit"](add(slack, [-lo]), "resolvent margin")
    t = Q(59077, 65536)
    check(sum(v*t**j for j, v in enumerate(slack)) < hi, "margin witness")
    check(sum(slack) + C*a**12/factorial(12) < Q(".000009130422"), "analytic endpoint")
    exp_lo = sum(a**j/factorial(j) for j in range(10))
    check(C - lo*exp_lo < Q(".9074233")**2, "uniform margin")
    check(C < Q(5407, 6561), "strict improvement")
    print("PASS uniform norm ratio <", Q(".9074233"))
    return pi_hi


def tilt(pi_hi):
    # z=exp(2a/(d+2)), d>=5. Use Taylor through the linear term
    # and bound the remaining series by a geometric progression.
    t = 2*a/7
    check(1+t+t*t/(2*(1-t/3)) < Q(9, 8), "tilt mgf domain")
    mean = Q(21, 20)
    growth = mean*Q(24, 23)
    xmax = growth*Q(9, 8)
    y = (growth-Q(8, 9))/8
    check(0 < y < 1 and 1/(1-y) < Q(1027, 1000), "shifted mgf")
    moment = max(1, 1+xmax*xmax+(Q(32, 23)-2)*xmax)
    check(4*a*Q(1027, 1000)*moment < 3, "tilt error")
    for d, h in [(5, ".34"), (7, ".304"), (10, ".2821"), (12, ".2751"),
                 (20, ".2642"), (30, ".2605"), (50, ".2585"), (100, ".2576"),
                 (200, ".2574"), (500, ".25732"), (2500, ".257306")]:
        h = Q(h)
        lower = sum(h**j/factorial(j) for j in range(10))
        check(pi_hi*C*(1+Q(3, d*(d+2))) < 2*lower, "tilt threshold")
        print("PASS d >=", d, "H >=", h)


if __name__ == "__main__":
    tilt(profile())
