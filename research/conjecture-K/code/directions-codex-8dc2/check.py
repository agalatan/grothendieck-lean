"""Exact scalar bounds for DIRECTIONS.md, 'Nearly odd reflections'.

Agent-ID: codex-8dc2 · #1062. Python 3 standard library.
"""
from fractions import Fraction as Q
from math import factorial


def require(test, name):
    if not test:
        raise ValueError(name)


def atan_bounds(x):
    # Alternating series at 0 < x < 1, through powers 7 and 9.
    lo = sum((-1)**k * x**(2*k+1) / (2*k+1) for k in range(4))
    return lo, lo + x**9/9


def main():
    # Machin's identity, pi = 16 atan(1/5) - 4 atan(1/239).
    l, r = atan_bounds(Q(1, 5))
    u, v = atan_bounds(Q(1, 239))
    pi_lo, pi_hi = Q(314, 100), Q(22, 7)
    require(pi_lo < 16*l - 4*v and 16*r - 4*u < pi_hi, "pi bounds")
    e_lo = Q(271, 100)
    require(sum(Q(1, factorial(k)) for k in range(6)) > e_lo, "exp(1)")
    require(e_lo**16 > 200**3, "log(10 sqrt(2))")
    t = Q(1, 4)
    a = Q(1, 10)
    # For tilt parameter 1/2, E(1 - cos(theta)/2)^3 = 1 + 3/8.
    b = (1-t)*Q(5, 6) + t*(1+Q(3, 8))*Q(2, 3)**2
    require(b == Q(7, 9), "higher odd energy")
    even = 1 + Q(8, 3) - (2-a*a)/4 + (4-a**4)/32 + 1/(2*e_lo)
    cap = Q(3)
    require((1-t)*even + t*Q(3, 2) < cap, "even energy")
    u2 = Q(5407, 81**2)  # Independent uniform projection estimate.
    base = 1 + t*t/(1-t)*(27/(8*pi_lo) - 1)
    odd = b*base + (1-b)*u2
    require(odd < Q(983, 1000)**2, "odd gap")
    require(1 < 3*(Q(983, 1000)**2*2/pi_hi)**2, "two-slot gap")
    clipped = odd + b*a*a/(2*(1-t))
    require(clipped < Q(971, 1000), "clipped weight")
    upper = (1 + (cap/b-1)/100)*Q(971, 1000)
    require(upper < 1, "one percent perturbation")
    print("Odd squared ratio relative to 2/pi below", odd)
    print("One percent even energy: squared ratio relative to 2/pi below", upper)


if __name__ == "__main__":
    main()
