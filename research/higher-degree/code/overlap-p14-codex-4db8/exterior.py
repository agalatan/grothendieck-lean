#!/usr/bin/env python3
"""Exterior for all seventeen P14 features. Agent-ID: codex-4db8, #1273."""
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parents[1]/"coupled-p14-codex-4db8"/"diffuse.py"
spec = importlib.util.spec_from_file_location("diffuse", src)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
R, V, need = D.R, D.V, D.need
p, P, rt2, rt3 = V.p, V.P, V.rt2, V.rt3
m0, m1, m2, m4, m5 = (R(n)/100 for n in (460, 305, 275, 265, 305))
k, h, j = -R(1), R(60)/100, -R(145)/100


def exterior():
    """Cover every b >= 3 by a Poisson kernel inside, and a translated disk outside."""
    B, r0, grid = R(3), R(23)/8, 512
    n1 = p-P*R("0.075")**2
    n3 = p-R("0.45")**2-P*R("0.07")**2
    need(min(n1, n3) > 1, "minus norms")
    need(V.A*V.c1 > V.c0*V.D, "monotone quotient")

    def f(r):
        return r*(V.c0+V.c1*r*r+V.c2*r**4)/(V.A+V.D*r*r)

    def columns(r):
        # The two mixed forms have separate frequency-zero and frequency-two parts.
        # Complex conjugation flips only the latter for imaginary coefficients.
        t = r*r
        l = (t-2)/rt2
        l5 = (t*t-6*t+6)/(2*rt3)
        w = r*(1+R("0.075")*l)/n1.sqrt()
        A = [r, r, r*l, r*l, r**3/R(6).sqrt(), r*l5]
        L2 = (t*t-4*t+2)/2
        B0 = [t-1 + R(410)/1000 + R(90)/1000*L2,
              -R(83)/1000 + R(94)/1000*L2]
        B2 = [R(95)/1000*t*(t-3)/R(6).sqrt(),
              t/rt2-R(16)/1000*t*(t-3)/R(6).sqrt()]
        return (A+B0+B2, A+B0+[-x for x in B2],
                [w, w, r*(l+R("0.45")+R("0.07")*l5)/n3.sqrt()]
                + [x/P.sqrt() for x in (R(1), t/rt2, t-1, t*(t-3)/R(6).sqrt(),
                                          t/rt2, (t*t-4*t+2)/2)])

    freq = [[1, -1, 1, -1, 3, 1, 0, 0, 2, 2]]*2 + [[1, -1, 1, 0, 2, 0, 2, -2, 0]]
    diag = [[P-x for x in (m0, m1, m2, m2, m4, m5)]+[p,p]]*2 + [[R(1)]*9]
    cost = [[[z if i == j else R(0) for j in range(len(row))]
             for i, z in enumerate(row)] for row in diag]
    for i, j0, v in [(2, 0, k), (3, 1, -R("1.2")), (5, 0, h), (5, 2, j)]:
        cost[0][i][j0] = cost[1][i][j0] = v

    cost[2][2][0] = R("0.045")
    need(f(B)**2 > R("0.8"), "clipped prices saturated")
    G=[[410,-83],[90,94],[95,-16]]
    M=[[2060,1715],[1715,2870]]
    d=[[1790,4690],[2325,1210],[2440,-210]]
    for i in range(2):
        for j0 in range(i+1):
            v = -R(M[i][j0])/10000
            for g,z,a0,c0 in zip(G,d,[R(1),P,P],[4170,3590,2934]):
                v += -a0*g[i]*g[j0]/10**6+(1-R(c0)/10000)*z[i]*z[j0]/10**8
            for u in cost[:2]:
                u[6+i][6+j0] += v
    L = (V.A+V.B*r0*r0)*f(r0)/r0
    mass, peak = [R(0)]*3, [R(0)]*3
    need(r0*grid == 1472 and 0 < r0 < B, 'aligned split')
    for i in range(5*grid):
        r = (R(i)+R(1)/2+R(0, R(1)/2))/grid
        density = (-(r*r)).exp()
        cols = columns(r)
        if i < 1472:
            ratio = f(r)/f(B)
            need(ratio < 1, "Poisson parameter")
            w = r*density/(grid*(V.A+V.B*r*r)*f(B))
            fourier = [w*(int(d == 0)+(-ratio)**d/(1-ratio*ratio)) for d in range(7)]
            for m, (v, deg) in enumerate(zip(cols, freq)):
                for a0, x in enumerate(v):
                    for b0, y in enumerate(v):
                        # Both parts charge the same coordinate, even on the diagonal.
                        i0 = a0-2 if m!=2 and a0>=8 else a0
                        j0 = b0-2 if m!=2 and b0>=8 else b0
                        if i0>=j0:
                            cost[m][i0][j0] -= x*y*fourier[abs(deg[a0]-deg[b0])]
        else:
            for m, v in enumerate(cols):
                if m != 2:
                    v = v[:6]+[abs(v[a])+abs(v[a+2]) for a in [6,7]]
                val = density*sum(x*x/(4 if m<2 and k0<6 else 1) for k0,x in enumerate(v))/L
                peak[m] = peak[m].max(val)
                mass[m] += 2*r*val/grid

    # Beyond T=25, each merged column has modulus at most 2 T^(5/2).
    tail = R(40)/L*R(-25).exp()
    for m, M in enumerate(cost):
        cap = peak[m].max(tail*25**5)+mass[m]+tail*120*sum(
            R(25)**i / z for i, z in enumerate([1, 1, 2, 6, 24, 120]))
        for i in range(len(M)):
            M[i][i] -= cap*(4 if m<2 and i<6 else 1)
            need(M[i][i] > 0, f"exterior pivot {m}, {i}")
            for a0 in range(i+1, len(M)):
                for b0 in range(i+1, a0+1):
                    M[a0][b0] -= M[a0][i]*M[b0][i]/M[i][i]
    print("Three exterior Gram bounds pass.", flush=True)

if __name__ == '__main__':
    exterior()
