#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["sympy==1.14.0"]
# ///
"""Exact replay of the cubic diagonal and signed sum. Agent-ID: codex-a6e3.

From the repository root run
uv run --script research/conjecture-K/code/uniform-chaos-codex-a6e3/spread.py
"""
import sympy as sp

x = sp.Symbol("x")
Q = sp.Rational
r = Q(10, 7)
a, b, c = Q(11, 100), Q(6, 25), Q(13, 400)
margin = Q(1, 10000)


def mills_bound(M):
    W0 = 2 * (1 - x * M)
    W1 = Q(251, 100) * M
    triple = 2 * (x**2 + 2 - (x**3 + 3*x)*M)
    return (3*triple - r**2 * W0 / 3 - 2*W1/(3*r))/16 + c - a/(x**2 + b) - margin


def require(condition, label):
    if not condition:
        raise ArithmeticError(label)


def check():
    # The envelope derivative, Fourier cases and the full signed-sum cutoff.
    require(1 + Q(3,8) + Q(3,8)**2/2 > r, "log r")
    require(r**2 > 2 and r**3 < 3, "powers of r")
    require(sum(1/sp.factorial(i) for i in range(6)) + Q(7,6)/sp.factorial(6) < Q(68,25), "e upper bound")
    require(Q(251,100)**2 > Q(44,7), "Gaussian integral")
    require(Q(16,5) / (Q(22,7)*Q(68,25)) > Q(61,100)**2, "large quadratic coefficient")
    require(Q(7,11) * (4 - Q(28,25)) / 3 > Q(61,100), "Fourier bound")
    require(Q(28,25)**2 > Q(5,4), "chord endpoint")
    gain = a * Q(61, 100)**2 / (1 + b) - c + margin
    require(gain == Q(151, 248000) > Q(3, 5000), "diagonal gain")
    require(257**2 < 4*15*1255, "positive quadratic discriminant test")
    gap = Q(5,66)*Q(61,100)**2 - Q(1,170) - Q(1,800)
    require(gap > 0 and gap**2 > Q(5,64)*Q(3,40)**2, "full-sum gain")
    # M(0)<1.2536 from pi<22/7. Taylor upper bound on [0,1].
    m0 = Q(1567,1250)
    require(m0**2 > Q(11,7), "Mills moment")
    mom = [m0, sp.Integer(1)]
    for j in range(2, 17):
        mom.append((j-1)*mom[-2])
    M = sum((-x)**j * v / sp.factorial(j) for j, v in enumerate(mom))
    P = sp.cancel(mills_bound(M)*(x**2+b))
    require(sp.Poly(P,x).count_roots(0,1)==0 and P.subs(x,0)>0, "Taylor envelope on [0,1]")
    # Mills continued fraction via I_n=A_n-B_n M.
    A, B = [0,1], [-1,x]
    for j in range(1, 25):
        A.append(sp.expand(j*A[-2] - x*A[-1]))
        B.append(sp.expand(j*B[-2] - x*B[-1]))
    P = sp.cancel(mills_bound(A[-1]/B[-1])*(x**2+b)*B[-1])
    require(all(v > 0 for v in sp.Poly(B[-1], x).coeffs()), "continued fraction denominator")
    require(sp.Poly(P,x).count_roots(1,sp.oo)==0 and P.subs(x,1)>0, "continued fraction on [1,infinity)")
    print("Cubic diagonal and signed-sum checks passed")


if __name__ == "__main__":
    check()
