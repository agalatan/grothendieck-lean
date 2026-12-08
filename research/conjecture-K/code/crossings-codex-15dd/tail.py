"""Exact scalar checks for janson-chaos/SIGN_TAIL.md, #1101, codex-15dd.

Run with python3 -IB -O. All inequalities use rational arithmetic.
The rotation, limit and nodal arguments are paper proofs.
"""

from fractions import Fraction as Q
from math import factorial


def check(ok, claim):
    if not ok:
        raise ArithmeticError(claim)


def main():
    q = Q(5, 6)
    # Both choices of cos(theta) are bigger than cos(pi/4).
    check(q**2 > Q(1, 2) and Q(1, 2)**2 > Q(1, 2)**3, "angle range")
    # Concavity gives h >= 0 between a and 1. Compare radicals by powering.
    a = Q(5, 9)
    check(a**6 < Q(1, 2)**5, "a < 2^(-5/6)")
    check(2*a - a**4 - 1 > 0, "h(a) > 0")
    gain = Q(19, 100)
    check((1 + gain)**3 < Q(27, 16), "3*2^(-4/3) - 1 > 19/100")

    # For q <= x <= 1, h(x) >= 1-x by monotonicity of the quotient.
    check(q + q**2 + q**3 >= 2, "h(x)/(1-x) >= 1")
    # Integrating 1/x on [1,1/q] bounds log(1/q) between lo and hi.
    lo, hi = 1 - q, 1/q - 1
    check((lo, hi) == (Q(1, 6), Q(1, 5)), "log endpoints")
    check(3**2 * hi < Q(3, 2)**2, "k theta < 3/2 for d >= 2")
    # pi/4 is bounded below by the even partial sum for arctan(1).
    check(sum(Q((-1)**i, 2*i + 1) for i in range(8)) > Q(3, 4), "pi > 3")
    check(2 * lo * 2**2 > 1, "concavity of 1-q^(y^2) for 2 <= y <= 3")
    for y in (2, 3):
        check(1 - q**(y*y) > Q(y, 4), f"chord endpoint {y}")

    # Truncate exp(9/8) from below. At N=625d the tail costs at most 9/100.
    check(sum(Q(9, 8)**i / factorial(i) for i in range(5)) > 3, "exp(9/8)")
    cost = Q(3, 2) / (1 - Q(1, 3))
    check(cost == Q(9, 4) and 25**2 == 625, "upper tail coefficient")
    check(gain - cost/25 == Q(1, 10), "finite band")
    print("PASS: lower tail 1/8, upper tail 9/4, band (5d/2, 625d] > W_d/10")


if __name__ == "__main__":
    main()
