#!/usr/bin/env python3
"""P14 coupled defender certificate, #1270. Agent-ID: codex-4db8.

Run python3 -IB verify.py with python-flint. No sampled matrix data.
"""
from functools import lru_cache
from hashlib import sha256
import json
from pathlib import Path
from flint import arb as R, arb_poly, ctx

ctx.prec = 160
pi = R.pi()
rt2, rt3 = R(2).sqrt(), R(3).sqrt()
million = 10**6
p, P = R(5)/4, R(2500)/341
k, h, j = -R(12)/5, R(29)/20, -R(5)/2
ta, tb = R(824892)/million, R(834936)/million
target = R(1000)/1403
SRC = Path(__file__).resolve().parents[1] / "h8-general-g80-gemini-41f5"
CPP = "82a1dbedd911cc86c93aaea1105934424223ef4fc0d6ec5449de8d173a0f13a1"
JSON = "2cee0018cd782f58d70043064b1967f68a00f4b57cbf31dc532409ec17f347dc"


def need(ok, what):
    if not ok:
        raise ArithmeticError(what)


def dy(v):
    s, m, e = v
    return R((-1)**s * m)*R(2)**e


def data():
    source = (SRC / "certify_h8_general.cpp").read_bytes()
    receipt = (SRC / "result.json").read_bytes()
    need(sha256(source).hexdigest() == CPP and sha256(receipt).hexdigest() == JSON,
         "unexpected H8GEN inputs")
    return json.loads(receipt)["rows"]


ROWS = data()
n = 26
nodes = [((2*i+1)*pi/(2*n)).cos()/4 for i in range(n)]
sqrtpi = pi.sqrt()


def set_row(idx, mid, inputs):
    global ell, beta, a, b, nu, mu, A, B, D, c0, c1, c2, kq, C
    row = ROWS[idx]
    need(row["ints"] == inputs, "wrong H8GEN row")
    need(dy(row["all15_kappa_hi_dy"]) < 1 and dy(row["all15_emax_hi_dy"]) == 0,
         "minus-swap closure")
    mu = R(mid)/1000
    need(dy(row["all15_mu5_lo_dy"]) > mu, "quintic curvature")
    ell, beta, a, b, nu = [R(v)/million for v in inputs]
    A, B, D = 1+a, -a+b/rt2, -a-b/rt2
    c0, c1, c2 = ell-2*beta+rt3*nu, beta-rt3*nu, nu/(2*rt3)
    kq = p-P*(a*a+b*b)
    C = p+P-mu
    need(0 < B and B < D and D < 1 and A > 4*D and A < 1, "tilt")
    need(c0 > 0 and c1 > 0 and c2 > 0 and c0+c1+c2 < 1, "positive g")
    need(c1 > 8*c2 and c0-4*c1+16*c2 > 0, "translation of g")
    need(2*D*(A-4*B) > 4*(D-B)**2, "translation of R")
    need(kq > 0 and C > 0 and (P-mu-1)*C > k*k, "Schur complements")
    print("H8GEN", row["tag"], "curvature", mid, "/ 1000", flush=True)


def analytic_bounds():
    need(R("1.4").cos() > R(1)/6 and R("0.26").sin() > R(1)/4, "complex sectors")
    need(R("0.28").cos() > R(1)/2 and R("0.65").cos() > R(1)/2, "contour decay")
    need(2*100*(R(1)/4/(2*R("0.6")))**n < R("4e-16"), "Chebyshev error")
    need(R(16)/25*(pi/4-ta*ta) < (R(26)/100)**2, "P14 amplitude range")
    need(R(4)/5*(1-(R(79)/100)**2).sqrt() < R(51)/100, "long interval")
    need(sqrtpi/2 < R(886227)/million, "visible range")
    X, Y, Z = 25, 60, 125
    for r in (1, 7):
        need((R(r)/R(1).exp())**(R(r)/2) < 30, "Gaussian sup")
    for r in (1, 3, 4):
        need((2*R(r)/R(1).exp())**r < 80, "gamma sup")
    need((2*pi).sqrt()*8+2*60/R(44) < X, "log x sum")
    need((2*pi).sqrt()*16+2*60/R(12) < Y, "y sum")
    need(98+2*R(81)/10 < Z, "log T sum")
    trap = sum(2/((2*pi*v).exp()-1) for v in (44*R("0.14"), R(6), R("6.5")))
    need(2000*X*Y*Z*trap < R("5e-8"), "strip error")
    x, y, t = R(2).exp(), R(7), R(4).exp()
    tx = 2*R(-44).exp()+(1+x**6)*(-x*x).exp()/(2*x-6/x)
    ty = 2*(1+y**6)*(-y*y).exp()/(2*y-6/y)
    tz = 2*R(-44).exp()+(1+t**3)*(-t).exp()/(1-3/t)
    need(2000*(tx*Y*Z+ty*X*Z+tz*X*Y) < R("1e-8"), "grid tails")
    need(2000*X*Y*R("5e-16") < R("1e-8"), "interpolation error")
    need(1000*R(-81).exp() < R("1e-30"), "large h cutoff")


def laguerre(t):
    return (t*t-4*t+2)/2


# Integration over T = |Y_1|^2, sampled at log T = k / 10.
def t_grid():
    for idx in range(-440, 41):
        t = (R(idx)/10).exp()
        w = t*(-t).exp()/10
        yield t, w, w*(t-1), w*laguerre(t)


TG = list(t_grid())


def inner(z):
    # z = sqrt(2) x g / (sigma sqrt(R)). h = z / T.
    acc = [R(0) for _ in range(7)]
    for t, w, w1, w2 in TG:
        v = z/t
        if v > 9:
            f, l, m, e = R(1), R(0), R(0), R(0)
        else:
            f = v.erf()
            e = (-v*v).exp()/sqrtpi
            l = -v*e
            m = (3-2*v*v)*v*e/4
        acc[0] += w*f
        acc[1] += w1*f
        acc[2] += w2*f
        acc[3] += w*l
        acc[4] += w1*l
        acc[5] += w*m
        acc[6] += w*t*e
    return acc


@lru_cache(maxsize=None)
def polynomials(idx):
    mid = R(2*idx+1)/4
    values = [inner((mid+x).exp()) for x in nodes]
    return [arb_poly.interpolate(nodes, list(vec), algorithm="barycentric")
            for vec in zip(*values)]


def visible_grid():
    # log x = i / 44; reflect x > 0, y >= 0. No pi in the density here.
    out = []
    for iy in range(85):
        y = R(iy)/12
        Y = y*y
        cy = (-Y).exp()*(4 if iy else 2)/(44*12)
        for ix in range(-44*44, 2*44+1):
            x = (R(ix)/44).exp()
            X = x*x
            T = X+Y
            g = c0+T*(c1+c2*T)
            root = ((A+D*X+B*Y)**2+(D-B)**2*X*Y).sqrt()
            w = x*cy*(-X).exp()
            out.append(((rt2*x*g/root).log(), w*x, w*x*(T-2)/rt2,
                        w*x*(T*T-6*T+6)/(2*rt3), w*x*g, w*root/rt2))
    return out


def evaluate(grid, sigma):
    if sigma == 0:
        return (sqrtpi*(ell-beta/2+rt3*nu/8), sqrtpi, -sqrtpi/(2*rt2),
                sqrtpi*rt3/8, [R(0)]*3, [R(0)]*2, [R(0)]*2)
    a0, a2, a5, psi = [R(0)]*4
    h0, h2, d = [R(0)]*3, [R(0)]*2, [R(0)]*2
    ls = sigma.log()
    for z, w0, w2, w5, wx, wr in grid:
        s = z-ls
        idx = int((2*s).mid().floor().unique_fmpz())
        offs = s-R(2*idx+1)/4
        need(abs(offs) <= R(1)/4, "outside interpolation cell")
        f, ft, ftt, l, lt, m, e = (poly(offs) for poly in polynomials(idx))
        psi += wx*f + sigma*wr*e
        a0 += w0*f
        a2 += w2*f
        a5 += w5*f
        h0[0] += w0*ftt
        h0[1] += w0*lt
        h0[2] += w0*m
        h2[0] += w2*ft
        h2[1] += w2*l
        d[0] += w0*ft
        d[1] += w0*l
    err = R(0, "1e-7")
    return (psi+err, a0+err, a2+err, a5+err, [x+err for x in h0],
            [x+err for x in h2], [x+err for x in d])


def dot(z):
    return sum(x*x for x in z)


def slack(values, sigma, t, coupled=True):
    psi, a0, a2, a5, h0, h2, d = values
    g5 = a5-2*P*nu
    base = t*t-2*ell*t+2*p*beta**2-P*nu**2-kq*sigma**2+psi
    remote = (dot(h0)+dot(h2))/(4*mu)
    if coupled:
        remote -= dot([x+k*y/mu for x, y in zip(d, h2)])/(4*(C+k*k/mu))
    b0, b2 = a0-2*t+h*g5/mu, a2+2*p*rt2*beta+j*g5/mu
    m00, m02, m22 = P-mu+h*h/mu, k+h*j/mu, C+j*j/mu
    det = m00*m22-m02*m02
    need(det > 0 and m00 > 0, "scalar block")
    scalar = g5*g5/(4*mu)-(m22*b0*b0-2*m02*b0*b2+m00*b2*b2)/(4*det)
    return target-base-remote-scalar


def cover(indices, bands, control=False):
    grid = visible_grid()
    last, floor = None, [R(1) for _ in bands]
    for i in indices:
        sigma = R(i)/100
        values = evaluate(grid, sigma)
        curr = [[slack(values, sigma, R(t)/million) for t in (l, r)]
                for l, r, _ in bands]
        if control and i == 23:
            need(slack(values, sigma, tb, False) < -R(3)/1000, "uncoupled control")
        if last is not None:
            s0, prior = last
            for bidx, (_, _, threshold) in enumerate(bands):
                for margin in prior[bidx]+curr[bidx]:
                    lower = margin-kq*(sigma-s0)**2/4
                    need(lower > R(threshold)/million, f"cell ending at {i}/100")
                    floor[bidx] = floor[bidx].min(lower)
        last = sigma, curr
    for (l, r, _), v in zip(bands, floor):
        print(l, r, "margin in ppm", (v*million).str(7), flush=True)


def main():
    analytic_bounds()
    set_row(7, 484, [820028, 143523, -83211, -46721, 18236])
    cover([0, 4, 8, 11, 14, 16, 18, 20, 23, 26], [(824892, 834936, 390)], True)
    nodes_long = list(range(0, 21, 2))+[23, 26, 32, 40, 51]
    set_row(8, 2039, [835281, 149179, -85281, -47798, 19487])
    cover(nodes_long, [(790000, 860000, 480), (824892, 834936, 1500)])
    set_row(15, 2147, [866425, 160923, -89567, -50019, 22190])
    cover(nodes_long, [(860000, 872000, 425)])
    set_row(17, 2208, [882296, 167021, -91756, -51166, 23646])
    cover(nodes_long, [(872000, 886227, 405)])
    need(R(4)/5*(R(43)/1000)**2 < R(1500)/million, "P14 error")
    need(R(4)/5*(R(22)/1000)**2 < R(400)/million, "global error")


if __name__ == "__main__":
    main()
