#!/usr/bin/env python3
"""Agent-ID: codex-4db8. Refs #1289. Uniform Rice variance comparison.
Run with python3 -IB rice_variance.py. Standard library only.
"""
from fractions import Fraction as F
from math import isqrt


def require(cond, msg):
    if not cond:
        raise ArithmeticError(msg)


def root(x, scale=10**12):
    return F(isqrt(x.numerator*scale*scale//x.denominator), scale)


def bessel(x):
    """Enclose B = exp(-x) I0(x) and B' by two finite Taylor polynomials.

    The constant term of B is 1. Successive absolute terms have ratio
    x*(2k-1)/k^2 for k=1,2,... . We enclose them by scaled integers.
    """
    require(0 < x <= 16, "Bessel interval")
    den = 10**22
    a = b = den
    lo = hi = den
    dlo = dhi = 0
    for k in range(1, 123):
        n = x.numerator*(2*k-1)
        d = x.denominator*k*k
        a, b = a*n//d, -((-b*n)//d)
        if k % 2:
            lo -= b
            hi -= a
            dlo -= k*b
            dhi -= k*a
        else:
            lo += a
            hi += b
            dlo += k*a
            dhi += k*b
    # Lower B uses order 121, upper order 122.
    # B'=-E[S exp(-x S)]; lower uses even 120, upper uses odd 121.
    return F(lo-b, den), F(hi, den), F(dlo-122*b, den)/x, F(dhi, den)/x


def W(x):
    l, h, _, _ = bessel(x)
    s = root(x)
    require(l > 0 and h-l < F(1, 10**9), "Bessel width")
    return l*s, h*(s+F(1,10**12))


pi = F(355, 113)
rho = F(88623,100000)
u0 = F(35,100)
rate = F(83,1000)
price = F(37,1000)
tail = F(3989,10000)
peak = F(469,1000)


def analytic():
    # Machin's formula with alternating upper and lower bounds.
    def atan(q, m):
        return sum((-1)**j*q**(2*j+1)/(2*j+1) for j in range(m))
    require(16*atan(F(1,5), 11)-4*atan(F(1,239), 4) < pi, "pi")
    require(pi < 4*rho*rho and 2*pi*tail*tail < 1, "radial constants")

    # F = -B/2 - x B'. At its unique maximum F = B/(8x-2).
    x = F(145,100)
    low, high, dl, _ = bessel(x)
    require(low+(2*x-F(1,2))*dl > 0, "F' positive at 1.45")
    maxF = F(391,10000)
    require(high/(8*x-2) < maxF, "curvature bound")
    avg = (root(1-u0)+root(1+u0))/2
    require(8*rho*maxF*(1-avg) < price*u0**2, "small variance shift")
    require(rho*rate/2 <= price, "large variance shift")

    # Maximum of W lies between .78 and .8, with W' decreasing while positive.
    left, right = F(78,100), F(8,10)
    l, h, dl, dh = bessel(left)
    require(l+2*left*dl > 0, "W' positive at .78")
    require(W(left)[1]+(right-left)*(h+2*left*dh)/(2*root(left)) < peak, "W ceiling")
    _, h, _, dh = bessel(right)
    require(h+2*right*dh < 0, "W' negative at .8")
    require(F(15,100) < tail*tail, "left tail")
    require(W(F(4))[1]-tail < rate*u0*2, "right tail")


def derivative():
    # Mesh .15 to 16. All endpoints are rationals with denominator 10^6.
    grid = [150000]
    while grid[-1] < 16000000:
        grid.append(min(16000000, grid[-1]*102//100))
    xs = [F(i, 10**6) for i in grid]
    w = [W(x) for x in xs]
    count = 0
    for i, (l, h) in enumerate(zip(xs, xs[1:])):
        if l >= 4:
            break
        upper = w[i+1][1] if h <= F(78,100) else w[i][1] if l >= F(8,10) else peak
        for j in range(i, len(xs)):
            if j+1 < len(xs):
                end = xs[j+1]
                if (end-l)/(end+l) < u0:
                    continue
                lower = w[j+1][0]
            else:
                lower = tail
            u = max(u0, (xs[j]-h)/(xs[j]+h))
            excess = max(F(0), upper-lower)
            require(excess**2 <= rate**2*u**2*l*(1+u), f"derivative at {i},{j}")
            count += 1
    print(len(xs)-1, "intervals,", count, "rectangle tests")


def payoff():
    eps, eta, t = F(4,5), F(341,2500), F(48,100)
    slack = 2*price*2*t/(3*root(F(3)))
    cap = eta+(1-eps)*t*t+(eps-eta)*(pi/4+slack)
    require(cap < F(1000,1403), "g80 through .48")
    print("Payoff below", (cap*10**9).__ceil__(), "/ 10^9")


if __name__ == "__main__":
    analytic()
    derivative()
    payoff()
