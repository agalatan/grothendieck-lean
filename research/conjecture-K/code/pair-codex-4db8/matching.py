"""Exact replay of PAIR_ANGLE.md matching bounds. Agent-ID: codex-4db8."""
from fractions import Fraction as Q
from math import factorial as fact


def need(test):
    if not test:
        raise ArithmeticError("matching comparison failed")


def arc(n, N):
    return sum(Q((-1)**i, (2*i+1)*n**(2*i+1)) for i in range(N))


pi0, pi1 = Q("3.14159"), Q("3.14160")
need(pi0 < 16*arc(5, 10)-4*arc(239, 5))
need(pi1 > 16*arc(5, 11)-4*arc(239, 4))
cl, ch = Q(".7978"), Q(".797885")
need(cl**2*pi1 < 2 < ch**2*pi0)
need(sum(Q(18**i,fact(i)) for i in range(49)) > 65000000)


def upper(j):
    q = Q(2*j,j+1)
    lo, hi = 0, 216000000
    while lo+1 < hi:
        mid = (lo+hi)//2
        if mid**(j+1) >= 6**(3*j+1)*10**(6*(j+1)):
            hi = mid
        else:
            lo = mid
    need(hi**(j+1) >= 6**(3*j+1)*10**(6*(j+1)))
    M = sum(Q((-18)**i,fact(i))/(q+2*i+1) for i in range(101))
    need(M > 0)
    mu = ch*(Q(hi,10**6)*M+Q(37,6*65000000))
    value = mu**(j+1)*10**6
    return Q(-(-value.numerator // value.denominator),10**6)


need(8 < pi0**2*Q(".901")**2)
need(Q(3,5) < Q(".775")**2)
need(Q(".901")*ch < Q(".72"))
need(Q(".901")*(1+Q(".018")+Q(".0013"))*Q(".775") < Q(".72"))
need(Q(".72")**2+Q(".0275") < cl**2)

rows = [(37,1000,1),(40,1033,1),(45,1074,1),(50,1108,1),
        (60,1164,1),(75,1235,2),(100,1331,2),(150,1440,2),
        (200,1511,3),(500,1693,4),(700,1746,5),(1000,1793,6),
        (2000,1868,9),(5000,1938,14),(10000,1975,19),(18631,2000,25)]
for d,n,j in rows:
    m = upper(j)
    a = Q(n,1000)*m
    need(16*Q(200,11)**j*d**(2+j)*a**d < 1)
    need(Q(d+1,d)**(2+j)*a < 1)
    print(d,Q(n,1000),j,m)
