#!/usr/bin/env python3
"""Independent sums of both normalized monomials, #1270. Agent-ID: codex-4db8."""
import importlib.util
from math import factorial
from pathlib import Path
from flint import arb as R, arb_poly as Poly


def load(name):
    spec = importlib.util.spec_from_file_location(name, Path(__file__).with_name(name+".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


F = load("factor")
V = F.V
need, pi, rt2, rt3 = V.need, V.pi, V.rt2, V.rt3
mu, k, p, P, C = V.mu, V.k, V.p, V.P, V.C
maxu = R("0.0676")
N = 14
n = 12
lo, hi = -12*32-n, 8*32+n
nodes = [((2*i+1)*pi/(2*N)).cos()/120 for i in range(N)]
anodes = [R(2*i+1-2*n)/2 for i in range(2*n)]


def visible_grid():
    # The coordinates of §5, on a finer grid for two derivatives.
    xs = [(R(i)/80).exp() for i in range(-72*80, 181)]
    for iy in range(9*23+1):
        y = R(iy)/23
        Y = y*y
        cy = (-Y).exp()*(4 if iy else 2)/(80*23)
        for x in xs:
            X = x*x
            T = X+Y
            g = V.c0+T*(V.c1+V.c2*T)
            root = ((V.A+V.D*X+V.B*Y)**2+(V.D-V.B)**2*X*Y).sqrt()
            w = x*cy*(-X).exp()
            yield ((x*g/root).log(), w*x, w*x*(T-2)/rt2,
                   w*x*(T*T-6*T+6)/(2*rt3), w*x*g, w*root)


def profiles(logw):
    w = logw.exp()
    if w > 11:
        return R(1), R(0), R(0), R(0), R(0)
    e = (-w*w).exp()/pi.sqrt()
    return w.erf(), -w*e, (3-2*w*w)*w*e/4, e, (1-2*w*w)*e


def sums():
    moments = {}
    for x, *weights in visible_grid():
        idx = int((64*x.mid()+R(1)/2).floor().unique_fmpz())
        off = x-R(idx)/64
        need(abs(off) <= R(1)/120, "log bin")
        if idx not in moments:
            moments[idx] = [[R(0) for _ in range(N)] for _ in weights]
        for line, w in zip(moments[idx], weights):
            for l in range(N):
                line[l] += w
                w *= off
    nlo, nhi = min(moments), max(moments)
    table = []
    for m in range(nhi-lo, nlo-hi-1, -1):
        vals = [profiles(R(m)/64+x) for x in nodes]
        table.append([Poly.interpolate(nodes, list(v), algorithm="barycentric")
                      for v in zip(*vals)])
    out = {}
    for i, j0 in [(0, 1), (1, 1), (0, 2), (2, 2), (4, 4), (2, 0), (3, 0), (4, 3)]:
        total = Poly()
        for l in range(N):
            a = Poly([moments[j1][i][l] if j1 in moments else R(0)
                      for j1 in range(nlo, nhi+1)])
            b = Poly([line[j0][l] for line in table])
            total += a*b
        out[i, j0] = [total[q+nhi-lo-nlo] for q in range(lo, hi+1)]
    return list(out.values())


def profiles_on_cells(raw):
    for idx in range(-12*32, 8*32):
        polynomials = []
        for vec in raw:
            vals = vec[idx-lo-n+1:idx-lo+n+1]
            need(all(z.rad() < R("1e-20") for z in vals), "arithmetic radius")
            polynomials.append(Poly.interpolate(anodes, [z.mid() for z in vals],
                                               algorithm="barycentric"))
        yield idx, polynomials


def evaluate(polys, x):
    return [q(x)+R(0, "1e-15") for q in polys]


def pointwise(idx, polys):
    for i in range(16):
        x = R(2*i-15)/32+R(0, R(1)/32)
        v = ((idx+R(1)/2+x)/32).exp()
        g0, g2, q0, q5, w, f5 = evaluate(polys[:6], x)
        W = w/(4*v*v.sqrt())

        def check(ok, label):
            need(ok, f"{label} near {v}")

        check(-g0*(1+4*v) < R("2.025")*v, "first mode")
        check(abs(g2+R("0.576")*g0)*(1+7*v) < R("1.14")*v, "paired mode")
        check(2*q0 < R("0.6")*v, "second derivative")
        check(W*(1+R("3.2")*v)**R("1.5") > R("1.5") and W < R("1.6"), "support")
        check(-W*v*v < 2*q5 and 2*q5 < R("15.5")*W*v*v, "scalar derivative")
        check(f5 < R("0.384"), "scalar")
        if not v > maxu:
            check(f5 < R("0.384")-R("1.6")*v and f5 > R("0.2"), "local scalar")


def small(polys):
    # Uniform derivative bounds for the short segment at zero.
    S = load("diffuse")
    X, Y = S.Poly({(1, 0): R(1)}), S.Poly({(0, 1): R(1)})
    T = X+Y
    g = V.c0+V.c1*T+V.c2*T*T
    r = S.sq(V.A+V.D*X+V.B*Y)+(V.D-V.B)**2*X*Y
    H = g*((g+2*X*g.dx())*r-X*g*r.dx())
    e = 1+X+X*X/2+X*X*X/6
    H2 = S.sq(H)
    H3, H5 = H2*H, H2*H2*H
    for B in (1, (T-2)/rt2, (T*T-6*T+6)/(2*rt3), g):
        num = S.sq(r)*B
        u1 = S.sq(r)*((num.dx()-num)*H-num*H.dx())
        u2 = S.sq(r)*((u1.dx()-u1)*H-3*u1*H.dx())
        for sign in (-1, 1):
            (64*e*H+sign*pi.sqrt()*num).positive("profile density")
            (100*e*H3+sign*pi.sqrt()*u1).positive("first derivative")
            (5000*e*H5+sign*pi.sqrt()*u2).positive("second derivative")
    v = R(-12).exp()
    g0, g2, q0, q5, w = evaluate(polys[:5], R(-1)/2)
    W = w/(4*v*v.sqrt())+R(0, 1875*v)
    z = 2*q5/(v*v)+R(0, 9375*v)
    need(W > R("1.5") and W < R("1.6"), "support near zero")
    need(-g0/v+75*v < R("2.025")/(1+4*v), "first near zero")
    need(abs((g2+R("0.576")*g0)/v)+120*v < R("1.14")/(1+7*v), "paired near zero")
    need(75*v < R("0.6") and -W < z and z < R("15.5")*W, "second near zero")
    f = V.evaluate([], R(0))[3]+R(0, 32*v)
    need(R("0.2") < f and f < R("0.384")-R("1.6")*v, "scalar near zero")


def constants():
    need(V.A > R("0.9") and V.ell**2+2*V.beta**2+V.nu**2 < 1, "visible norms")
    v = R(8).exp()
    need(v > 2900 and 1+V.a**2+V.b**2 < 2, "large scale")
    need(R("0.9")*pi.sqrt()/4-3*pi.sqrt()/(8*V.A*v) > R("0.3"), "support tail")
    need(R("0.3")*R("3.2")**R("1.5") > R("1.5"), "curvature tail")
    need(4 < R("0.3")*v.sqrt() and 2*(7+1/v)/v.sqrt() < 1, "derivative tails")
    need(R("1.2").cos() > R(1)/3 and R("4.5").exp() < 100, "kernel sectors")
    need(4*10**6*25*60/((2*pi*R("11.2")).exp()-1) < R("2e-18"), "grid")
    need(100*(R(1)/144)**N < R("1e-27"), "kernel interpolation")
    need(10**6*25*60*R("1e-27") < R("2e-18"), "kernel budget")
    need(200*factorial(n)**2/(32*R("1.2"))**(2*n) < R("1e-18"), "log interpolation")
    need(sum(R(factorial(n)**2)/(factorial(i)*factorial(2*n-1-i))
             for i in range(2*n)) < 75, "node perturbation")
    need(1+4*mu*(C*R("0.12")**2-R("0.12")) < R("0.791"), "defender cost")
    need(R("7.5")**2/17 < 5*R("0.791")*R("0.92")**2, "diagonal remainder")
    need((R("0.4")-4*maxu**2-4*P*V.nu)/(4*mu) > -R("0.03"), "scalar slope")
    need(R("1.6")+R("0.384")*25/(2*mu) < 5, "baseline curvature")
    need(R("4.5")**2/15 < 3*R("0.791")*R("0.92")**2, "trilinear remainder")
    need(R(4)/5*R("0.004")**2 < R("14e-6"), "game residual")


def gaussian_margin(cells, u):
    if u == 0:
        psi, _, _, f5 = V.evaluate([], R(0))[:4]
    else:
        z = u.log()*32
        idx = int(z.mid().floor().unique_fmpz())
        off = z-idx-R(1)/2
        need(abs(off) <= R(1)/2, "wrong cell")
        f5, r, s = evaluate(cells[idx][5:], off)
        psi = r+u.sqrt()*s
    cost = 2*p*V.beta**2-P*V.nu**2-V.kq*u+psi+(f5-2*P*V.nu)**2/(4*mu)
    return min(V.target-(t*t-2*V.ell*t+cost) for t in (V.ta, V.tb))


def control(cells):
    # Test the leading quadratic cost with and without the cubic defender.
    u = R("0.05")
    x = u.log()*32
    idx = int(x.mid().floor().unique_fmpz())
    g0, g2, _, _, w = evaluate(cells[idx][:5], x-idx-R(1)/2)
    W = w/(4*u*u.sqrt())
    need((g0**2+g2**2)/(u*u) > 2*mu*W, "uncoupled small-coefficient control")
    need((R("0.791")*g0**2+(g2+R("0.576")*g0)**2)/(u*u) < 2*mu*W,
         "coupled small-coefficient control")


def gamma_grid(repeated):
    def survival(x):
        return (-x).exp()*(1+x+(x*x/2 if repeated else 0))
    grid = []
    for j in range(800):
        x = R(j)/40
        grid.append((x*x/2 if repeated else x, survival(x)-survival(x+R(1)/40)))
    return grid, survival(R(20))


def game(cells, repeated):
    grid, tail = gamma_grid(repeated)
    exponent, second, coef = (5, 84, R(74)/15) if repeated else (3, 34, R(26)/9)

    def integrand(x):
        return 1/(1+x) if repeated else 1-2*x/(1+3*x)

    bins = 676
    u = [R(i)/10000 for i in range(bins+1)]
    room = [gaussian_margin(cells, x) for x in u]
    # Two right sides of the reciprocal estimate, one for each price.
    gam = {c: [tail+sum(w*integrand(c*a*t) for t, w in grid) for a in u] for c in (4, 7)}
    floor = R(1)
    for i in range(bins):
        y = (R("0.768")-R("1.6")*u[i]-4*P*V.nu)/(4*mu)
        scalar = R("0.03").max(R("15.5")*y)
        need(scalar < 1, "positive law price")
        worst = R(0)
        for j in range(i+1):
            X = u[i]+exponent*u[j]
            Y = 6*u[i+1]**2+second*u[j+1]**2

            def phi(c):
                return gam[c][j].min(1-c*X*X/(X+c*Y))

            M = R("0.92").max(R("2.025")*phi(4))
            H = R("1.14")*phi(7)
            L = (R("0.791")*M*M+H*H)/(2*mu)
            W = R("1.5")/(1+R("3.2")*(u[i+1]+coef*u[j+1]))**R("1.5")
            worst = worst.max(L-(1-scalar)*W)
        cell = room[i].min(room[i+1])-5*(u[i+1]-u[i])**2/8
        floor = floor.min(cell-R("2.5")*u[i+1]**2*worst)
    print("P14 diagonal sum, variance", exponent, "margin in ppm", (floor*10**6).str(7), flush=True)
    need(floor > R("14e-6"), "game bound")


if __name__ == "__main__":
    constants()
    raw = sums()
    cells = dict(profiles_on_cells(raw))
    small(cells[-12*32])
    for idx, polys in cells.items():
        pointwise(idx, polys)
    print("Uniform profile bounds pass.", flush=True)
    control(cells)
    game(cells, True)
    game(cells, False)
