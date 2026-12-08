#!/usr/bin/env python3
"""Signed slots and fifth-order constants. Agent-ID: codex-a6e3, #1147."""
from fractions import Fraction as Q
from math import comb as C
from itertools import combinations

def check(ok):
    if not ok:
        raise ArithmeticError

def add(*p):
    return [sum(a[i] for a in p if i < len(a)) for i in range(max(map(len, p)))]

def mul(*p):
    b = [1]
    for a in p:
        if isinstance(a, (int, Q)):
            a = [a]
        b = [sum(x*a[k-i] for i, x in enumerate(b) if 0 <= k-i < len(a))
             for k in range(len(b)+len(a)-1)]
    return b

def shift(a, t):
    return [sum(x*C(j, i)*t**(j-i) for j, x in enumerate(a) if j >= i)
            for i in range(len(a))]

def data(u, v, x, y):
    a = [1, 50*u, 200*v+400*x, 200*v+1800*y, 50*u+800*x+900*y, 2+50*u+200*v]
    s = Q(3,5)*sum((5-i)*a[i] for i in range(1,5))
    V = Q(1,25)*sum((5-i)**2*a[i] for i in range(1,5))
    B = Q(2,5)*a[1]+Q(1,10)*a[2]
    E = Q(16,25)*a[1]+Q(9,25)*a[2]
    J = u+2*x-3*y
    X2 = 50*u+200*v
    check(s == sum(a)-3 == 150*u+600*v+1200*x+2700*y)
    check(2325*V-319*s == 1200*(26*J+30*(v-x)+12*(v-y)))
    check(465*B-8*s == 900*(8*J+(u-x)+5*(v-x)))
    check(825*E-32*s == 21600*J+18600*(v+2*x)+21600*(v-y))
    check(93*X2-5*s == 3900*(u-x)+2100*(v-x)+13500*(v-y))
    check(3*s+8*X2-25*V == 800*(v-x))
    return a, s, V, B, E, X2

for i in range(4):
    data(*(int(i == j) for j in range(4)))
check(data(1,1,1,1)[1:] == (4650,638,80,248,250))
u, v, x, y = Q(1,10), Q(1,10), Q(1,10), 0
a, s, V, B, E, X2 = data(u,v,x,y)
check(u-4*x+3*y < 0 and min(u,v) >= max(abs(x),abs(y)))
check(s*s <= 9*V*(s-X2) and 4*X2 <= 9*V and 3*X2 <= 2*s)
c = [1,u,v,v,u,1]
for i in range(1,6):
    for j in range(i,6):
        slack = sum(C(i,k)*C(j,k)*(Q(a[k],C(5,k)**2)-c[k])
                    for k in range(1,i+1))-C(j,i)*c[i]
        slack -= sum(C(i,k)*C(j,k)*C(i+j-2*k,i-k)
                     *Q(a[5-k],C(5,k)**2*C(10-2*k,5-k)) for k in range(1,i))
        check(slack >= 0)
        if (i,j) == (2,5):
            check(slack == Q(60,7)*(u+2*x-3*y))

# Extreme rays of the homogeneous relaxation, one null line per
# independent triple of active inequalities.
cuts = [(1,0,0,0),(0,1,0,0),(0,1,2,0),(0,1,0,9),(1,0,16,18),
        (0,1,-1,0),(0,1,0,-1),(1,0,2,-3),(1,0,-4,3)]
def det(a):
    if not a:
        return 1
    return sum((-1)**i*x*det([b[:i]+b[i+1:] for b in a[1:]])
               for i,x in enumerate(a[0]))
rays = set()
for M in combinations(cuts,3):
    w = [(-1)**i*det([r[:i]+r[i+1:] for r in M]) for i in range(4)]
    if not any(w):
        continue
    for z in [1,-1]:
        t = [z*h for h in w]
        if all(sum(x*y for x,y in zip(t,c)) >= 0 for c in cuts):
            s = data(*t)[1]
            check(s > 0)
            rays.add(tuple(Q(h,s) for h in t))
check(len(rays) == 8)
vals = [data(*r) for r in rays]
check(min(v[2] for v in vals) == Q(319,2325))
check(max(v[2] for v in vals) == Q(4,15))
check(min(v[3] for v in vals) == Q(8,465))
check(min(v[4] for v in vals) == Q(32,825))
check(min(v[5] for v in vals) == Q(5,93))

D = [1,0,1]
U = [Q(9,75),0,Q(25,75)]
T = mul(Q(1,1000),[665,550,313,110])
e = Q(437,1228500)
h = Q(643,2000)-Q(2,15)-e
b, r = Q(2,45), Q(29,100)
check(0 < h < r)
f = add(mul(h,U),mul(b,D))
L = add(mul(f,f),mul(-r*r,U,U))
check(min(L[::2]) > 0 and all(x == 0 for x in L[1::2]))
P = add(mul(L,L,D),mul(-r**4*Q(4096,25)**2*Q(8,27*93000),U,U,T,T))
t = Q(23,20)
left = shift(list(reversed([x*t**i for i,x in enumerate(P)])),1)
right = shift(P,t)
check(len(P) == 11 and min(left+right) > 0)
check(Q(1,93000) > Q(29,10)*Q(63,32768)**2)
check(Q(5,93*93000) == Q(1,1729800))
print("Eight rays, all identities, relaxation witness and both polynomial intervals verified.")

def choose(n, j):
    return C(n, j) if 0 <= j <= n else 0


def slots(m, r):
    return [sum((-1)**i*C(r, i)*choose(m-r, j-i)**2 for i in range(r+1))
            for j in range(m+1)]


def all_orders():
    # Finite cross-checks of the general algebra proved in the note.
    for d in range(2, 81):
        beta = Q(d*d, 2*d-1)
        p = slots(d, 2)
        for j in range(d+1):
            check(p[j]*(d*d-beta) == C(d,j)**2*((2*j-d)**2-beta))
        z = 1+Q(1,d)-Q(3,4*d*d)
        check(4*d*d*z*z-(4*d*d-2*d)*z-6*d-3 == -Q(15,2*d)+Q(9,4*d*d) < 0)
        a = [C(d,m)**2*C(2*m,m) for m in range(d+1)]
        s = sum(a)-3
        V = sum(Q((d-m)**2,d*d)*a[m] for m in range(1,d))
        check(z < 9*V/s <= 1+Q(1,d)+Q(3,2*d*d))
    check(slots(4,2) == [1,2,-6,2,1] and slots(4,4) == [1,-4,6,-4,1])
    print("PASS: signed rows and Hermite comparisons, orders 2 through 80")


def fifth_modes():
    types = [(0,1,4), (0,2,3), (1,1,3), (1,2,2)]
    for i, t in enumerate(types):
        a = data(*(int(k == i) for k in range(4)))[0]
        for m in range(1,6):
            row = sum(C(m,j)**2 for j in range(m+1)
                      if tuple(sorted((5-m,m-j,j))) == t)
            check(C(5,m)**2*row == a[m]-(2 if m == 5 else 0))
    check(Q(797,1000)*Q(437,1228500)/27 > Q(1,100000))
    check(Q(797,1000)*Q(437,1228500)*Q(319,6975) > Q(1296,10**8))
    check(Q(797,1000)**2 < Q(7,11))
    print("PASS: fifth-order diagrams and conversion to absolute deficit")


all_orders()
fifth_modes()
