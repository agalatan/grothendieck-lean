#!/usr/bin/env python3
"""Scalar and tail checks for P14 with six prices. Agent-ID: codex-4db8, #1273."""
import importlib.util
from pathlib import Path

src = Path(__file__).resolve().parents[1]/"coupled-p14-codex-4db8"/"diffuse.py"
spec = importlib.util.spec_from_file_location("diffuse", src)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
R, V, need, Poly = D.R, D.V, D.need, D.Poly
p, P, rt2, rt3 = V.p, V.P, V.rt2, V.rt3
m0, m1, m2, m4, m5 = (R(n)/100 for n in (460, 305, 275, 265, 305))
k, h, j = -R(1), R(60)/100, -R(145)/100
ell = R(67)/100
a, c = P-m0, p+P-m2
det = a*c-k*k
h0, h2 = (k*j-c*h)/det, (k*h-a*j)/det
t2 = m2-2*k*ell-(p+P-m0)*ell**2
t3 = m2+R("2.4")*ell-(p+P-m1)*ell**2
t5 = m5-h*h0-j*h2
need(det > 1 and c > 1 and min(m0, m1, t2, t3, m4, t5) > 1, "prices")
need(abs(h0) < 1 and abs(h2) < 1, "scalar response")
need(min(1-R("0.91")**2, 1-R("0.44")**2, 1-R("0.34")**2-R("0.32")**2,
         1-R("0.56")**2) > R("0.16"), "projection gaps")


def tails():
    X, Y = Poly({(1, 0): R(1)}), Poly({(0, 1): R(1)})
    T = X+Y
    g = V.c0+V.c1*T+V.c2*T*T
    z = V.A+V.D*X+V.B*Y
    d = V.D-V.B
    r = z*z+d*d*X*Y
    H = g*((g+2*X*g.dx())*r-X*g*r.dx())
    H.positive("Jacobian")
    H2 = H*H
    H4 = H2*H2
    H5 = H4*H
    m = z*z-d*d*X*Y
    l = (T-2)/rt2
    n1 = m+2*d*Y*z
    n4 = (X-3*Y)*m+2*d*Y*(3*X-Y)*z
    cols = [r, n1, r*l, n1*l, n4/(rt2*rt3), r*(T*T-6*T+6)/(2*rt3), r*g]
    e, term = Poly(1), Poly(1)
    for i in range(1, 13):
        term = term*T/(2*i)
        e = e+term
    major = 10**7*(e*H5)
    for num in cols:
        n = r*num
        d1 = (n.dx()-n)*H-n*H.dx()
        s = r*r*d1
        d2 = (s.dx()-s)*H-3*s*H.dx()
        for f in (n*H4, s*H2, r*r*d2, X*g*g*r*d1*H2, X*g*g*r*d2):
            (major+f).positive("negative tail")
            (major-f).positive("positive tail")
    need(V.A > R("0.9") and V.B > R("0.05") and V.D > V.B, "tilt")
    need(V.c0 < 20*V.A and V.c1+100*V.c2 < 20*V.B, "v on T <= 100")
    need(10**7*R(-40).exp()*(10*R.pi()).sqrt() < R("1e-8"), "tail integral")
    e0 = R("1e-8")
    # Each U_i <= 3 e0, adjusted U_i <= 9 e0, normalized <= 12 e0.
    need(5*e0+(12*e0)**2+5*(24*e0)**2/R("0.16")
         +50*65536*R(-12*65536).exp() < R("0.001"), "large v")
    print("All seven derivative envelopes pass.", flush=True)


def margin(vals, sigma, t):
    psi, a0, a2, a5 = vals
    u = sigma*sigma
    g5 = a5-2*P*V.nu
    b0, b2 = a0-2*t+h*g5/m5, a2+2*p*rt2*V.beta+j*g5/m5
    b00, b02, b22 = a+h*h/m5, k+h*j/m5, c+j*j/m5
    delta = b00*b22-b02*b02
    need(delta > 0 and b00 > 0, "positive scalar system")
    d0, d2 = (b02*b2-b22*b0)/(2*delta), (b02*b0-b00*b2)/(2*delta)
    x5 = (g5+2*h*d0+2*j*d2)/(2*m5)
    need(-220 < 10000*(d0-R("0.28")*u) < -160, "d0")
    need(57 < 10000*(d2+R("0.14")*u) < 78, "d2")
    need(75 < 10000*(x5+R("0.17")*u) < 93, "x5")
    scalar = g5*g5/(4*m5)+(d0*b0+d2*b2)/2
    charge = R(60)*u*u/(16*1000)
    base = t*t-2*V.ell*t+2*p*V.beta**2-P*V.nu**2-V.kq*u+psi
    return V.target-base-scalar-charge


def exterior():
    """Cover every b >= 3 by a Poisson kernel inside, and a translated disk outside."""
    n1 = p-P*R("0.075")**2
    n3 = p-R("0.45")**2-P*R("0.07")**2
    need(min(n1, n3) > 1, "minus norms")
    need(V.A*V.c1 > V.c0*V.D, "monotone quotient")

    def f(r):
        return r*(V.c0+V.c1*r*r+V.c2*r**4)/(V.A+V.D*r*r)

    def columns(r):
        t = r*r
        l = (t-2)/rt2
        l5 = (t*t-6*t+6)/(2*rt3)
        w = r*(1+R("0.075")*l)/n1.sqrt()
        return ([r, r, r*l, r*l, r**3/R(6).sqrt(), r*l5],
                [w, w, r*(l+R("0.45")+R("0.07")*l5)/n3.sqrt()]
                + [x/P.sqrt() for x in (R(1), t/rt2, t-1, t*(t-3)/R(6).sqrt(),
                                          t/rt2, (t*t-4*t+2)/2)])

    freq = [[1, -1, 1, -1, 3, 1], [1, -1, 1, 0, 2, 0, 2, -2, 0]]
    diag = [[P-x for x in (m0, m1, m2, m2, m4, m5)], [R(1)]*9]
    cost = [[[z if i == j else R(0) for j in range(len(row))]
             for i, z in enumerate(row)] for row in diag]
    for i, j0, v in [(2, 0, k), (3, 1, -R("1.2")), (5, 0, h), (5, 2, j)]:
        cost[0][i][j0] = v

    cost[1][2][0] = R("0.045")
    r0 = R(11)/4
    L = (V.A+V.B*r0*r0)*f(r0)/r0
    mass, peak = [R(0)]*2, [R(0)]*2
    for i in range(5*256):
        r = (R(i)+R(1)/2+R(0, R(1)/2))/256
        density = (-(r*r)).exp()
        cols = columns(r)
        if i < 11*64:
            ratio = f(r)/f(R(3))
            need(ratio < 1, "Poisson parameter")
            w = r*density/(256*(V.A+V.B*r*r)*f(R(3)))
            fourier = [w*(int(d == 0)+(-ratio)**d/(1-ratio*ratio)) for d in range(7)]
            for m, (v, deg) in enumerate(zip(cols, freq)):
                for a0, x in enumerate(v):
                    for b0 in range(a0+1):
                        cost[m][a0][b0] -= x*v[b0]*fourier[abs(deg[a0]-deg[b0])]
        else:
            for m, v in enumerate(cols):
                val = density*sum(x*x for x in v)/L
                peak[m] = peak[m].max(val)
                mass[m] += r*val/128

    tail = R(36)/L*R(-25).exp()
    for m, M in enumerate(cost):
        cap = peak[m].max(tail*25**5)+mass[m]+tail*120*sum(
            R(25)**i / z for i, z in enumerate([1, 1, 2, 6, 24, 120]))
        for i in range(len(M)):
            M[i][i] -= cap
            need(M[i][i] > 0, f"exterior pivot {m}, {i}")
            for a0 in range(i+1, len(M)):
                for b0 in range(i+1, a0+1):
                    M[a0][b0] -= M[a0][i]*M[b0][i]/M[i][i]
    print("Both exterior Gram bounds pass.", flush=True)


def main():
    exterior()
    tails()
    grid = [(z.exp()/rt2, a0, a2, a5, g, rt2*w)
            for z, a0, a2, a5, g, w in V.visible_grid()]
    last, floor = None, R(1)
    indices = [0, 40, 80, 120, 150, 175, 195, 210, 220, 230, 240, 250, 260]
    for i in indices:
        sigma = R(i)/1000
        vals = D.gaussian(grid, sigma)
        margins = [margin(vals, sigma, t) for t in (V.ta, V.tb)]
        if last is not None:
            s0, prior = last
            for value in prior+margins:
                lower = value-V.kq*(sigma-s0)**2/4
                need(lower > R(25)/V.million, f"cell at {i}/1000: {lower*V.million}")
                floor = floor.min(lower)
        last = sigma, margins
    print("Entropy comparison margin in ppm", (floor*V.million).str(7))


if __name__ == "__main__":
    main()
