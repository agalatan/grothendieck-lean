#!/usr/bin/env python3
"""Independent Gaussian factors of a cubic, #1270. Agent-ID: codex-4db8."""
import importlib.util
from pathlib import Path
from flint import arb as R, arb_poly as Poly

spec = importlib.util.spec_from_file_location("paired", Path(__file__).with_name("verify.py"))
V = importlib.util.module_from_spec(spec)
spec.loader.exec_module(V)
V.analytic_bounds()
V.set_row(8, 2039, [835281, 149179, -85281, -47798, 19487])
need, pi, rt2, rt3 = V.need, V.pi, V.rt2, V.rt3
mu, k, h, j, p, P, C = V.mu, V.k, V.h, V.j, V.p, V.P, V.C
d, d0, d2 = R("0.0063"), R("-0.004"), R("0.002")
anchors = R("1.706"), R("-0.056"), R("1.148")
# log v = k/8, log(b) is binned at n/16. The kernel uses (n-k)/16.
lo, hi = -84*8, 9*8
N, D = 12, 16
xnodes = [((2*i+1)*pi/(2*N)).cos()/30 for i in range(N)]
anodes = [((2*i+1)*pi/(2*D)).cos()/2 for i in range(D)]
bands = [(824892, 834936, 220), (818000, 845000, 80)]


def sq(z):
    return z*z


def bounds():
    need(V.kq > 1 and V.kq < 2 and -k > C/4 and V.c0 > R(1)/2, "prices")
    need(V.ell**2+2*V.beta**2+V.nu**2 < 1 and 1+V.a**2+V.b**2 < 2, "norms")
    need(R(1).cos() > R(1)/2 and R("4.5").exp() < 100, "strips")
    need(10*(R(1)/36)**N < R("1e-17"), "kernel interpolation")
    need(2*1000*(R(1)/4)**D < R("5e-7"), "outer interpolation")
    need(2*10**5*25*60*4/((12*pi).exp()-1) < R("9e-8"), "visible strips")
    need(200000*25*60*R("1e-17") < R("1e-8"), "kernel interpolation budget")
    need(2*10**6*R(-36).exp() < R("1e-9"), "left tail")
    need(2*10**6/((16*pi).exp()-1) < R("1e-9"), "outer strip")
    need(10**6*R(-70).exp() < R("1e-9") and R(5).exp() > 140, "right tail")
    need(10000*R(-24).exp() < R("1e-6"), "small scale")
    need(25+3*R(4).exp().sqrt() < R(4).exp(), "large scale")
    need(R(4)/5*R("0.0165")**2 < R("0.000220"), "P14 distance")
    need(R(4)/5*R("0.0099")**2 < R("0.000080"), "wider distance")


def profiles(logw):
    w = logw.exp()
    if w > 9:
        return R(1), R(0), R(0), R(0)
    e = (-w*w).exp()/pi.sqrt()
    return w.erf(), -w*e, (3-2*w*w)*w*e/4, e


def visible_sums():
    # Aggregate powers of the offset once, with five visible weights.
    moments = {}
    shift = rt2.log()
    for z, *weights in V.visible_grid():
        x = z-shift
        n = int((16*x.mid()+R(1)/2).floor().unique_fmpz())
        off = x-R(n)/16
        need(abs(off) <= R(1)/30, "log bin")
        if n not in moments:
            moments[n] = [[R(0) for _ in range(N)] for _ in weights]
        for line, w in zip(moments[n], weights):
            for l in range(N):
                line[l] += w
                w *= off
    nlo, nhi = min(moments), max(moments)
    table = []
    for m in range(nhi-lo, nlo-hi-1, -1):
        vals = [profiles(R(m)/16+x) for x in xnodes]
        table.append([Poly.interpolate(xnodes, list(v), algorithm="barycentric")
                      for v in zip(*vals)])
    # Product coefficient at k+nhi-lo-nlo sums indices n-nlo and nhi-lo-(n-k).
    out = {}
    for i, j0 in [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (0, 2), (3, 0), (4, 3)]:
        total = Poly()
        for l in range(N):
            a = Poly([moments[n][i][l] if n in moments else R(0)
                      for n in range(nlo, nhi+1)])
            b = Poly([line[j0][l] for line in table])
            total += a*b
        out[i, j0] = [total[q+nhi-lo-nlo] for q in range(lo, hi+1)]
    err = R(0, "2e-7")
    for pos, k0 in enumerate(range(lo, hi+1)):
        f0, f2, f5, g0, g2, q0, s, e = (v[pos] for v in out.values())
        psi = s+rt2*(R(k0)/16).exp()*e
        yield [a+err for a in (psi, f0, f2, f5, g0, g2, q0)]


def parts(row, coupled=True):
    psi, f0, f2, f5, g0, g2, q0 = row
    a, b, c = anchors
    loss = sq(f0-a)+sq(g0-b)+R(4)/3*sq(f2+f0-c)
    # Dropping the defender and adding the two separate responses is a control.
    if not coupled:
        loss = sq(f0-a)+sq(g0-b)+sq(f2-(c-a))
    linear = psi+loss/(4*mu)+d0*f0+d2*f2+(d*g0 if coupled else 0)
    return linear, f5, g2, q0


def margin(t, u, parts_avg, coupled=True):
    linear, f5, g2, q0 = parts_avg
    y = d if coupled else 0
    base = t*t-2*V.ell*t+2*p*V.beta**2-P*V.nu**2-V.kq*u
    base += -2*d0*t+2*p*rt2*V.beta*d2+(P-mu)*d0*d0+2*k*d0*d2+C*(y*y+d2*d2)
    extra = sq(f5-2*P*V.nu+2*h*d0+2*j*d2)+sq(g2+2*k*y)+sq(q0)
    return V.target-base-linear-extra/(4*mu)


def average(a, table):
    tot = [R(0)]*4
    for pos, vals in enumerate(table):
        s = (R(lo+pos)/8-a).exp()
        w = s*(-s).exp()/8
        for j0, v in enumerate(vals):
            tot[j0] += w*v
    return [v+R(0, "1e-8") for v in tot]


def certify():
    bounds()
    grid = list(visible_sums())
    table = [parts(z) for z in grid]
    zero = V.evaluate([], R(0))
    lim = parts(zero[:4]+(R(0),)*3)
    # All t dependence is in an additive convex quadratic in the game bound.
    t0 = V.ta
    shifts = [min(margin(R(t)/10**6, 0, lim)-margin(t0, 0, lim)
                  for t in (l, r)) for l, r, _ in bands]
    floor = margin(t0, 0, lim)-R("1e-6")
    for idx in range(-48, 4):
        center = R(idx)+R(1)/2
        vals = [margin(t0, a.exp(), average(a, table)) for a in (center+x for x in anodes)]
        err = R("5e-7")+2*D*max(v.rad() for v in vals)
        poly = Poly.interpolate(anodes, [v.mid() for v in vals], algorithm="barycentric")
        for i in range(32):
            z = R(2*i-31)/64+R(0, R(1)/64)
            floor = floor.min(poly(z)-err)
    for (l, r, ppm), delta in zip(bands, shifts):
        need(floor+delta > R(ppm)/10**6, f"margin for {l}..{r}: {floor+delta}")
        print(l, r, "margin in ppm", ((floor+delta)*10**6).str(7), flush=True)
    alt = [parts(z, False) for z in grid]
    u = R("0.06")
    bad = margin(t0, u, average(u.log(), alt), False)
    need(bad < -R("0.0001"), "separate-response control")
    print("separate-response control in ppm", (bad*10**6).str(7), flush=True)


if __name__ == "__main__":
    certify()
