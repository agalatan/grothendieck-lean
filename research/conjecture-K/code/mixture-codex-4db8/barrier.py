"""Rational endpoint checks for janson-chaos/MIXTURE_BARRIER.md, #1079.

Agent-ID: codex-4db8. Only the Python standard library is needed.
"""

from fractions import Fraction as Q


def main():
    # Bound the loss in (5) for both signs of the tilt. Each term in
    # this upper bound decreases in d and is nondecreasing in K.
    d, k = 200, 3
    b = (1 + Q(1, 2 * (d - 1))) ** 2
    loss = Q(1, 4) + Q(1, 4 * d) + b * Q(k - 1, 2 * d) + Q(3, 4) * (b - 1) ** 2
    x = Q(257, 1000)
    if not loss < x:
        raise ArithmeticError("The exponent bound fails")

    # Machin's identity with alternating lower and upper arctan bounds.
    pi_lower = 16 * (Q(1, 5) - Q(1, 3 * 5**3)) - Q(4, 239)
    if not pi_lower > Q(314, 100):
        raise ArithmeticError("The lower bound for pi fails")

    # Third Taylor polynomial at -x bounds exp(-x) from below.
    c = Q(5407, 6561)
    margin = Q(314, 100) * c * (1 - x + x**2 / 2 - x**3 / 6) - 2
    if not margin > Q(1, 1250):
        raise ArithmeticError("The projection margin fails")
    print(f"d >= {d}, K <= {k}: exponent > -{x}, pi*C*mean(A) - 2 > {margin}")


if __name__ == "__main__":
    main()
