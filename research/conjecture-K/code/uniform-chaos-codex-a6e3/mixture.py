#!/usr/bin/env python3
"""Rational checks for MIXTURE.md and ABSORPTION.md. Agent-ID: codex-a6e3."""

from fractions import Fraction as Q
from math import factorial, isqrt
from pathlib import Path
from runpy import run_path

# Reuse the exact polynomial operations from the uniform multiplier certificate.
lib = run_path(str(Path(__file__).with_name("uniform.py")))
add, mul, scale, positive, require, atan_sum = (
    lib[k] for k in ("add", "mul", "scale", "positive_on_unit", "require", "atan_sum")
)
C, B = Q(5407, 6561), Q(27, 250)


def check_multiplier():
    q = Q(81, 100)
    lam, mu, nu, eta = map(Q, ("0.3964", "0.01538", "0.0098", "0.059965"))
    x = Q(19, 181)
    lo = 2*sum(x**(2*i+1)/(2*i+1) for i in range(12))
    hi = lo + 2*x**25/(25*(1-x*x))
    for length in (1/B, Q(-1)):
        # v = length*t, 0 <= t <= 1. Multiply by exp(2*alpha*v).
        # Uniform error for e^(a*t), with t factored out to retain equality at zero.
        def approx(factor):
            a = factor*length*lo
            cap = factor*abs(length)*hi
            deg = 24
            require(cap < 4, "argument bound")
            err = 81*factor*abs(length)*(hi-lo)
            err += cap**(deg+1)/factorial(deg+1)/(1-cap/(deg+2))
            return [a**i/factorial(i) for i in range(deg+1)], err

        exp1, err1 = approx(1)
        exp2, err2 = approx(2)
        b = 1-nu/q
        p = add([b, lam*length, -eta*length**2],
                mul([nu/q, mu*length/q], exp1),
                scale(-1, mul([1, -2*B*abs(length), B**2*length**2], exp2)),
                [0, -err1*(nu+mu*abs(length))/q-err2])
        require(p[0] == 0, "contact at v=0")
        positive(p[1:], f"spectral cone on v={length}*t")
    print("PASS: normalized multiplier dominates the squared cone on both sides")


def sqrt_up(x):
    den = 10**14
    return Q(isqrt((x.numerator*den**2)//x.denominator)+1, den)


def check_ranges():
    pi_hi = 16*atan_sum(5, 5)-4*atan_sum(239, 2)
    require(pi_hi < Q(355, 113), "Machin upper bound")
    rows = [
        (21, ".75", "1"),
        (29, "1", "1"),
        (47, "1.2", "1"),
        (116, "1.4", "1"),
        (272, "1.5", "1"),
        (2500, "1.6", "1"),
        (100, ".5", ".88"),
        (100, ".75", ".90"),
        (100, "1", ".94"),
        (500, ".5", ".84"),
        (500, ".75", ".86"),
        (500, "1", ".90"),
        (500, "1.2", ".93"),
        (500, "1.4", ".98"),
        (2000, ".5", ".83"),
        (2000, "1", ".88"),
        (2000, "1.5", ".98"),
    ]
    for d, r, mass in rows:
        r, loss = Q(r), 1-Q(mass)
        l = 2/(r*d)
        require(l < 1 and r*d*d >= 3, "padded dimension")
        eps = (sqrt_up(2*(r+Q(1, d))/d)/r + 2*l*sqrt_up(loss)
               + (Q(21, 10)+Q(283, 200)/r+2*l)/d)/(1-l)
        u = 1/(r+Q(4, 3*d))
        exp_lo = sum(u**j/factorial(j) for j in range(18))
        z = (1+1/exp_lo)/2
        upper = z*(sqrt_up(C*(1+d*l*l/12+loss/r))+B*eps)**2
        require(upper < Q(226, 355), (d, r))
        print(f"d >= {d}, r/d^2 <= {r}, T >= {mass}: squared ratio < {Q(int(upper*10**10)+1,10**10)}")
    e_lo = sum(Q(1, factorial(j)) for j in range(6))
    require(8 < (Q(21, 10)*e_lo/2)**2 and 2 < Q(283, 200)**2, "residual constants")
    require(4 < e_lo**2, "logistic derivative estimate")


def check_obstruction():
    # Normalized He_2 from a single Gaussian.
    from math import comb, prod
    for m, target in [(2, 1), (4, 15), (6, 755)]:
        moment = sum(comb(m, i)*(-1)**(m-i)*prod(range(1, 2*i, 2)) for i in range(m+1))
        require(moment == target*2**(m//2), "quadratic moment")
    require(6*15 < 755, "negative late time")
    require(Q(7, 5)**2 < 2 < Q(10, 7)**2 < Q(3, 2)**2, "sqrt 2")
    require(Q(8, 5)*2/16 >= Q(1, 5), "large argument")
    require(2*Q(22, 7)*3**4 < 27**2, "normal density at two")
    require(Q(4, 27)-Q(2, 15) == Q(2, 135), "integrated margin")
    require(Q(4, 7)**2 < Q(1, 3) and 1-Q(10, 7)+Q(4, 7) > Q(1, 8), "profile mean")
    require(1-Q(3**5-2, 96) < Q(-3, 2), "terminal integral")
    print("PASS: absorption example arithmetic")


if __name__ == "__main__":
    check_multiplier()
    check_ranges()
    check_obstruction()
