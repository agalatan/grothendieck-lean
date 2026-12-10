# Tail validation, P14. Agent-ID: codex-4db8, #1273.
from fractions import Fraction as Q
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parents[1] / "coupled-p14-codex-4db8" / "diffuse.py"
spec = importlib.util.spec_from_file_location("diffuse", src)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
R, V, need, Poly, rt2, rt3 = D.R, D.V, D.need, D.Poly, D.rt2, D.rt3

X, Y = Poly({(1,0):R(1)}), Poly({(0,1):R(1)})
T = X+Y
g = V.c0+V.c1*T+V.c2*T*T
a = V.A+V.D*X+V.B*Y
d = V.D-V.B
r = a*a+d*d*X*Y
H = g*((g+2*X*g.dx())*r-X*g*r.dx())
H.positive("Jacobian")
m = a*a-d*d*X*Y
l = (T-2)/rt2
n1 = m+2*d*Y*a
n4 = (X-3*Y)*m+2*d*Y*(3*X-Y)*a
U=(X-Y)*a+2*d*X*Y
cols=[r,n1,r*l,n1*l,n4/(rt2*rt3),r*(T*T-6*T+6)/(2*rt3),r*g,
      g*a*(T-1),g*U/rt2,g*a,g*a*(T*T-4*T+2)/2,g*U*(T-3)/(rt2*rt3)]
e=term=Poly(1)
for j in range(1,19):
    term=term*T/(2*j)
    e=e+term
rs=r*r
common=(r+X*g*g)*(r+X*g*g)
hs=[Poly(1)]
for j in range(7):
    hs.append(hs[-1]*H)
major=10**14*(e*rs*hs[-1])
for k, n in enumerate(cols):
    f=r*n
    for j in range(4):
        z=common*f*hs[6-2*j]
        (major-z).positive(f"upper {k}/{j}")
        (major+z).positive(f"lower {k}/{j}")
        if j<3: f=rs*((f.dx()-f)*H-(2*j+1)*H.dx()*f)
need(V.A > 0 and V.D > V.B and V.B > 0, "positive denominator")
need(V.c0<20*V.A and V.c1+144*V.c2<20*V.B, "inverse tail")
need(10**14*R(-64).exp()*(R(18)*R.pi()).sqrt()<R("1e-12"),"tail")
print("48 weighted derivatives passed.")



def upper_exp_neg(x):
    need(x >= 0, "budget")
    s = t = Q(1)
    for k in range(1, 41):
        t *= x / k
        s += t
    return 1 / s

def payout(b, u, t):
    m = [Q(31), Q(10), Q(4), Q(58, 100), Q(0)]
    b = [Q(v, 1000) for v in b]
    x = [Q(0)] + [(y-z)/(i-j) for i,j,z,y in zip(m,m[1:],b,b[1:])]
    need(all(v > u0 for u0,v in zip(x,x[1:])), "budget")
    return b[0] + t*3*u/4 + sum(i*(v-w)*upper_exp_neg(t/i)
        for w,v,i in zip(x,x[1:],m))

u = Q(676, 10000)
a = payout([310,600,760,940,5000], Q(4,100), Q(47,10))
b = payout([165,490,695,895,5000], u, Q(36,10))
c = payout([210,560,780,980,5000], u, Q(36,10))
need(a < Q(933,1000) and b < Q(953,1000) and c < Q(1036,1000), "budget")
need((16*b + 9*c)/25 < Q(983,1000), "budget")
for k, n in [(48,4170), (60,3590), (80,2934)]:
    w = u / Q(k,100)
    need(upper_exp_neg(Q(n,10000)/w - 1) < w, "budget")
print("Budgets and three matrix prices checked.")
