#!/usr/bin/env python3
"""Agent-ID: codex-4db8, task #1289. Lower mass of a bounded cubic projection."""
from fractions import Fraction as F
from math import factorial

def require(cond, msg):
    if not cond:
        raise ArithmeticError(msg)

def atan(q,m):
    return sum((-1)**i*q**(2*i+1)/(2*i+1) for i in range(m))

def check():
    # The alternating series for the Machin identity gives a lower bound.
    pi0=16*atan(F(1,5),12)-4*atan(F(1,239),5)
    c=F("0.797884561")
    require(c**2*pi0>2,"half-normal density at zero")
    a,s=F(".54"),F("1.09")
    v=F(".5663806")
    require(v>0 and v*v <= s*s*a/2,"minimum Gaussian scale")
    # Integrate the even Taylor upper bound on exp(-x²/2).
    y=1/v
    p=sum((-y*y/2)**j/factorial(j)*y/(2*j+1) for j in range(21))
    e=sum((-y*y/2)**j/factorial(j) for j in range(21))
    require(p>=0 and e>=0,"signs")
    clip=(1+v*v)*(1-c*p)-v*c*e
    gain=2*clip-(s-1)**2*a
    require(gain>F(".0100744"),"mass gain")
    print("K - A exceeds",int(10**8*gain),"/ 10^8 for A >= .54")

def combine():
    eps,eta,B=F(".8"),F(".1364"),F(1000,1403)
    r=F(".00015")
    lo,hi=F(".408"),F(".502")
    require(eta+(1-eta)*hi**2+(eps-eta)*F(".54") < B,"low energy")
    def bound(t):
        return eta+(1-eta)*t*t+(eps-eta)*(F(355,452)+F(".25")+F(".0091")+r-t)-eta*F(".0100744")
    peak=max(map(bound,(lo,hi)))
    require(peak<B,"width cap")
    print("V5 strictly below", (10**12*peak).__ceil__(), "/ 10^12")

if __name__=="__main__":
    check()
    combine()
