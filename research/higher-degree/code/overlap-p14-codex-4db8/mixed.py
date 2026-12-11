#!/usr/bin/env python3
"""Exact checks for the all-amplitude 17-mode P14 estimate. #1273, codex-4db8."""
from fractions import Fraction as Q
from hashlib import sha256
from math import comb, factorial
from pathlib import Path


def need(statement, name):
    if not statement:
        raise ArithmeticError(name)


def prices():
    p, P = Q(5, 4), Q(2500, 341)
    f = Q(19, 20)
    # Check the six-dimensional visible price minus f I by rational elimination.
    A = [[(P-Q("2.039")-f)*int(i == j) for j in range(6)] for i in range(6)]
    for i, j, k in [(0, 2, "-2.4"), (1, 3, "-2.4"), (0, 5, "1.45"), (2, 5, "-2.5")]:
        A[i][j] = A[j][i] = Q(k)
    for i in range(6):
        need(A[i][i] > 0, "odd quintic price")
        for j in range(i+1, 6):
            for l in range(i+1, 6):
                A[j][l] -= A[j][i]*A[i][l]/A[i][i]
    need(min(p-Q(".35")**2-P/100, p-P/400, 1-Q(".045")) > f, "other prices")
    net1 = p-P*Q(".075")**2
    net3 = p-Q(".45")**2-P*Q(".07")**2
    need(net1 > 1 and net3 > 1, "normalization")
    gram = (1+Q(".075")**2)/net1 + (1+Q(".45")**2+Q(".07")**2)/net3
    need(max(gram, 1+Q(".35")**2+Q(".10")**2, 1+Q(".05")**2) < Q("2.1"),
         "unweighted Gram")
    need(Q(4, 5)**2/500 == Q(".00128"), "mixed saving")


def tails():
    # For T >= 25 each absolute visible factor divided by T^(5/2)
    # is bounded using |f| <= T, |f5|, |L2| <= T^2 and the net prices above.
    a = Q(1, 25)
    bounds = [a*a, a, 1, a**2+Q(".075")*a, a+Q(".45")*a*a+Q(".07"),
              a*a, a, a+a*a, 1, a+Q(".65")*a*a+Q(".10"), a+Q(".05")]
    need(max(bounds) <= 2, "large T basis")

    def tail(x):
        # Split |z+R| < 1 and its complement. The Taylor sum bounds exp(x) from below.
        exp_lo = sum(Q(x**j, factorial(j)) for j in range(101))
        gamma = sum(Q(factorial(5)*x**j, factorial(j)) for j in range(6))
        return 68*(2*x**5+gamma)/(Q(".57")*exp_lo)

    need(tail(64) < Q(1, 2**28), "shifted radial truncation")
    need(tail(25) < Q(".06"), "far root exterior")
    need(Q(".70")**2 < 4*Q(".15"), "monotonicity on [0,5]")
    core = Q(".57")*(1+Q(".05")*25)*2
    need(Q("2.1")/core+tail(25)+Q(".002") < Q(".95"), "far root price")


def check():
    source = Path(__file__).resolve().parents[1]/"h8-general-g80-gemini-41f5"/"certify_h8_general.cpp"
    need(sha256(source.read_bytes()).hexdigest() ==
         "82a1dbedd911cc86c93aaea1105934424223ef4fc0d6ec5449de8d173a0f13a1", "H8GEN source")
    # Remote bidegrees of the dual variables, including defenders and visible scalars.
    deg = [[(2, 2), (1, 1), (0, 0)], [(3, 1), (2, 0)], [(1, 1), (0, 0)],
           [(2, 0)], [(0, 2)], [(0, 0)], [(1, 0)], [(0, 1)], [(1, 1)],
           [(2, 0)], [(0, 0)], [(3, 2)], [(1, 2)], [(2, 1)], [(0, 1)], [(3, 0)], [(1, 0)]]
    need([min(p-2*q for p, q in d) for d in deg] ==
         [-2, 1, -1, 2, -4, 0, 1, -2, -1, 2, 0, -1, -3, 0, -2, 3, 1], "lower weights")
    need([max(2*p-q for p, q in d) for d in deg] ==
         [2, 5, 1, 4, -2, 0, 2, -1, 1, 4, 0, 4, 0, 3, -1, 6, 2], "upper weights")
    need(9*comb(8, 4)**2 == 44100, "four-node Gauss remainder")
    for i in range(4):
        def f(y):
            return comb(3, i)*y**i*(1-y)**(3-i)
        for flip in (False, True):
            def at(x):
                return f(1-x if flip else x)
            need((24*at(Q(1, 4))-8*at(Q(3, 4))-10*at(0)+3*at(1))/9 == int(i == (2 if flip else 1)),
                 "Bernstein conversion")
    prices()
    tails()
    print("P14 charges, prices, interpolation and exterior estimates pass.")


if __name__ == "__main__":
    check()
