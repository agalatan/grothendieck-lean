#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["sympy==1.14.0"]
# ///
"""Exact algebra in GRAM, SPECTRAL, CROSSING, KYFAN and MELLIN. Agent-ID: codex-a6e3."""

from math import factorial

from sympy import Rational as R, cancel, diff, exp, expand, integrate, symbols


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def gram():
    a, b, x, y, u = symbols("a b x y u")
    # x=exp(a*t), y=exp(b*t), u=exp(-t). Keep the columns ordered.
    def column(a, b, x, y):
        return (3*(x*y-u**2)/(2+a+b) -
                (1-2*b)*(x*y-u*y)/(1+a))/(8*(1+b))

    def dt(h):
        return a*x*diff(h, x) + b*y*diff(h, y) - u*diff(h, u)

    p = (x-u)/(1+a)
    pq = p*(y-u)/(1+b)
    require(cancel(dt(p)-a*p-u) == 0, "mode evolution")
    require(cancel(u*(2*dt(p)-p)/4 -
                   (3*u**2+(2*a-1)*u*x)/(4*(1+a))) == 0, "first kernel")
    require(cancel((column(a, b, x, y)+column(b, a, y, x))/2 -
                   (pq+2*dt(pq))/16) == 0, "symmetrized second kernel")
    f = 1-(1-2*y)*exp(-y)

    def curvature(h):
        return diff(h, y)+2*y*diff(h, y, 2)

    require(expand(curvature(f)-(3-12*y+4*y*y)*exp(-y)) == 0, "curvature")
    g = 1-(1+y)*exp(-y)
    require(expand(curvature(g)-(3*y-2*y*y)*exp(-y)) == 0, "profile")
    require(expand(3*g+2*y*diff(g, y)+curvature(g)-3*(1-exp(-y))) == 0,
            "profile evolution")
    for h in (g, f-3*y*exp(-2*y)):
        require(h.subs(y, 0) == 0 and diff(h, y).subs(y, 0) == 0, "tail order")


def ranges():
    x = symbols("x")
    # Classical positive integral for 22/7 - pi, via polynomial division.
    h = cancel((x**4*(1-x)**4+4)/(1+x*x))
    require(integrate(h, (x, 0, 1)) == R(22, 7), "pi upper bound")
    require(4*sum((-1)**k*R(1, 2*k+1) for k in range(8)) > 3, "pi lower bound")
    require(1-R(4, 9) > R(1, 2), "five factors")
    e_lo = sum(R(1, factorial(k)) for k in range(4))
    require(e_lo > R(3, 2), "positive residual coefficient")
    for m, eta, cost in [(3, R(1, 20), R(9, 25)), (15, R(1, 240), R(4, 5))]:
        require(cost**2 * 9 * e_lo >= m, "square root upper bound")
        gap = R(2, m*m+10*m+15)-eta*((R(22, 7)-R(4, 3))/6+cost)
        require(gap > 0, "central spectrum range")
        print(f"m <= {m}, eta <= {eta}: relative deficit / V > {gap}")

    # Normalized centered chi-square on one and two coordinates.
    for n, moment in [(1, 15), (2, 9)]:
        s = 12//n
        require(3+s == moment and moment-1-2 == s, "mixed cumulant")
    require(7*12 == 84, "old sufficient cutoff")


def subspaces_and_ratios():
    require(3*R(3, 5)*R(5, 4)**3 == R(15, 8)**2, "one direction")
    require((R(65, 64)*R(25, 16))**2*8 < R(9, 2)**2, "radial estimate")
    require(1+R(8, 64)+R(1, 8) == R(5, 4), "recurrence error")
    p, u = symbols("p u")
    v = p*(1-p)
    terms = [4*(13-2*u)/(6+u)**2, 18/(20+u), 2*(41-2*u)/(20+u)**2,
             -2*(5-2*u)/(2+u)**2]
    h = sum(4/(2+s)**2+2/(4+s)+2/(4+s)**2-2/(2-s)**2 for s in (p, 1-p))
    require(cancel(h-sum(terms).subs(u, v)) == 0, "trigamma reduction")
    require(sum(terms).subs(u, 0) == R(89, 1800), "endpoint")
    numerators = [-152+8*u, -18, -244+4*u, 4*(7-u)]
    denominators = [(6+u)**3, (20+u)**2, (20+u)**3, (2+u)**3]
    for term, num, den in zip(terms, numerators, denominators):
        require(cancel(diff(term, u)-num/den) == 0, "trigamma derivative")
    require(R(152, 216)+R(18, 400)+R(244, 8000) < 1, "negative derivatives")
    require(4*(7-R(1, 4)) > 2*(2+R(1, 4))**3, "positive derivative")


if __name__ == "__main__":
    gram()
    ranges()
    subspaces_and_ratios()
    print("Round 11 algebra and rational comparisons passed.")
