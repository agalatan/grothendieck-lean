#!/usr/bin/env python3
"""The single-coordinate Wick cubic in P14. #1273, codex-4db8."""
import importlib.util
from pathlib import Path
from flint import arb as R

path = Path(__file__).resolve().parents[1]/"coupled-p14-codex-4db8"/"factor.py"
spec = importlib.util.spec_from_file_location("factor", path)
F = importlib.util.module_from_spec(spec)
spec.loader.exec_module(F)
V = F.V
pi, need, rt2, rt3 = V.pi, V.need, V.rt2, V.rt3
step = R(1)/512
N = 4096
bins = [(i*step).exp()-1 for i in range(N+1)]


def index(r):
    # Only a starting guess. cell() checks the enclosure by comparisons.
    k = int(((1+r.mid()).log()/step).mid().floor().unique_fmpz())
    return min(max(k, 0), N-1)


def cell(r):
    l, h = index(r.lower()), index(r.upper())+1
    while l and not bins[l] < r:
        l -= 1
    while h < N and not r < bins[h]:
        h += 1
    need(h < N, "mesh end")
    need((l == 0 or bins[l] < r) and r < bins[h], "mesh containment")
    return l, h


def histogram(nx=160, ny=96):
    # Four prefix sums per mode for the two signs at the two ends of each bin.
    entries = [[R(0) for _ in range(25)] for _ in bins]
    A, B, D = V.A, V.B, V.D
    b = D-B
    xs = [(R(i)/nx).exp()-1 for i in range(4*nx+1)]
    need(xs[-1] > 45, "X tail")
    grid = [(l.union(h), (-l).exp()-(-h).exp()) for l, h in zip(xs,xs[1:])]
    for i in range(7*ny):
        a, c = R(i)/ny, R(i+1)/ny
        Y = (a*a).union(c*c)
        w = pi.sqrt()*(c.erf()-a.erf())
        for X, mass in grid:
            T = X+Y
            g = V.c0+T*(V.c1+V.c2*T)
            gp = V.c1+2*V.c2*T
            gpp = 2*V.c2
            z = A+D*X+B*Y
            r = z*z+b*b*X*Y
            rx = 2*D*z+b*b*Y
            P = (g+2*X*gp)*r-X*g*rx
            Px = (3*gp+2*X*gpp)*r+X*gp*rx-2*X*g*D*D
            need(P > 0, "positive derivative")
            lo, hi = cell(X.sqrt()*g/r.sqrt()) if X > 0 else cell(
                R(0).union(X.upper().sqrt()*g/r.sqrt()))
            m = z*z-b*b*X*Y
            c1 = (m+2*b*Y*z)/r
            c2 = (T-2)/rt2
            c4 = ((X-3*Y)*m+2*b*Y*(3*X-Y)*z)/(rt2*rt3*r)
            coeffs = [R(1), c1, c2, c1*c2, c4, (T*T-6*T+6)/(2*rt3)]
            wm = w*mass
            for j, v in enumerate(coeffs):
                pos, neg = wm*v.max(R(0)), wm*(-v).max(R(0))
                entries[hi][j] += pos
                entries[lo][12+j] += neg
                entries[lo][6+j] += pos
                entries[hi][18+j] += neg
            wt = wm*r*r/P*(1+Px/P-2*rx/r)
            entries[hi][24] += wt.lower().max(R(0))
    table = []
    total = [R(0)]*24
    mass, slope, val = R(0), R(0), R(0)
    prev = R(0)
    for x, row in zip(bins, entries):
        dx = x-prev
        val += 2*slope*dx+mass*dx*dx
        slope += mass*dx
        mass += row[24]
        total = [a+b for a, b in zip(total,row)]
        table.append((val, list(total)))
        prev = x
    return table


def initial():
    a, b = V.A, V.B
    t = R(0)
    for i in range(16384):
        y = (R(i)/2048).union(R(i+1)/2048)
        Y = y*y
        t += 2*(-Y).exp()*(a+b*Y)**2/(V.c0+Y*(V.c1+V.c2*Y))/2048
    return t+R("1e-18")


def spike(table, start, sigma, nt=90, nth=64):
    angles = []
    need(nth % 2 == 0, "fixed angular sign per interval")
    for i in range(nth):
        x, y = i*pi/(2*nth), (i+1)*pi/(2*nth)
        angles.append((x.cos().union(y.cos()), ((2*y).sin()-(2*x).sin())/pi))
    result = [R(0) for j in range(8)]
    credit = R(0)
    for i in range(20*nt):
        x, y = R(i)/nt, R(i+1)/nt
        T = x.union(y)
        w = (-x).exp()-(-y).exp()
        r = (T.sqrt() if i else R(0).union(y.sqrt()))*abs(T-2)*sigma/rt2
        val = [R(0) for j in range(6)]
        for cs, freq in angles:
            # Positive and negative masses have to be bracketed separately.
            h = r*cs
            l, u = cell(h)
            credit += w*table[l][0]/nth
            _, left = table[l]
            _, right = table[u]
            for j in range(6):
                entry = (left[j]-right[12+j]).union(right[6+j]-left[18+j])
                val[j] -= entry*(freq if j in (1,3,4) else R(1)/nth)
        a, b, c, d, e, f = val
        vals = [a*V.laguerre(T),b*T*(T-3)/(rt2*rt3),c*(T-1),
                d*T/rt2,e*T/rt2,a*(T-1),b*T/rt2,f]
        result = [x+w*y for x,y in zip(result,vals)]
    psi, _, _, f5 = V.evaluate([], R(0))[:4]
    psi += start*sigma**2/2-credit
    result = [x+R(0,"1e-5") for x in result]
    b0, b1, b2, b3, b4, r0, r1, z = result
    den = 4*(V.C+V.k**2/V.mu)
    raw = sum(v**2 for v in result[:5])/(4*V.mu)
    corr = sum(abs(r+V.k*b/V.mu).lower().max(R(0))**2
               for r, b in ((r0, b2), (r1, b3)))/den
    cost = psi+2*V.p*V.beta**2-V.P*V.nu**2-V.kq*sigma**2+(f5+z-2*V.P*V.nu)**2/(4*V.mu)
    room = min(V.target-(t*t-2*V.ell*t+cost) for t in (V.ta,V.tb))
    return (room-raw+corr).lower()


def check():
    need(V.D < 3*V.B and 4*V.A*V.c1 > V.D*V.c0, "decreasing density")
    need(V.B < 1 and V.A < 1 and V.c0 > R(1)/2, "initial tail")
    # For y>=8 bound 4(1+y²)² exp(-y²) by 16 y^5 exp(-y²).
    need(8*R(-64).exp()*(64**2+2*64+2) < R("1e-18"), "initial tail")
    visible = pi*R(-45).exp().sqrt()
    remote = 4*R(-20).exp()*(20**2+2*20+2)
    need(visible+remote < R("1e-5"), "coefficient tails")
    eps = R(4)/5
    need((R("0.117")/eps)**2+R("0.03")**2 < R("0.0225"), "radial overlap")
    need(eps*(pi/4-V.ta**2).sqrt() < R("0.26"), "upper radius")
    start = initial()
    table = histogram()
    nodes = [R(i)/1000 for i in (117, 130, 150, 180, 220, 260)]
    room = [spike(table, start, x) for x in nodes]
    for i, radius in enumerate(("0.030", "0.035", "0.045", "0.063", "0.093")):
        gap = room[i].min(room[i+1])-V.kq*(nodes[i+1]-nodes[i])**2/4
        print("Wick spike interval", i+1, "margin in ppm", (gap*10**6).str(7), flush=True)
        need(gap > eps*R(radius)**2, "interpolated game")


if __name__ == "__main__":
    check()
