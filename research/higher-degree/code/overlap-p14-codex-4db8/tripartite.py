#!/usr/bin/env python3
"""P14 for unrestricted three-block tensors. #1273, codex-4db8."""
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("graph", Path(__file__).with_name("graph.py"))
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)
D, R, need = G.D, G.R, G.need
mu, P, nu = G.mu, G.P, G.nu
lo, hi = R("2.016"), R("2.021")
c0, c1, c2 = R("1.959"), R("0.12"), R("0.0144")


def extra(cells):
    def check(v, g):
        need(g*(1+3*v)**R("1.5") > lo, "mixture lower bound at "+v.str(6))
        need(g*(1+R("4.39")*v) < hi, "secant upper bound at "+v.str(6))

    e = R(-12).exp()
    g0, = D.evaluate(cells[-384][:1], -R(1)/2)
    check(R(0).union(e), -g0/e+R(0, 75*e))
    for idx, polys in cells.items():
        for i in range(64):
            x = R(2*i-63)/128+R(0, R(1)/128)
            v = ((idx+R(1)/2+x)/32).exp()
            g0, = D.evaluate(polys[:1], x)
            check(v, -g0/v)
    V = D.V
    need(V.c0 > R("0.6")*V.A and V.c1 > R("0.6")*V.D and V.c2 > 0, "tail numerator")
    need(V.c0+6*V.c1+36*V.c2 < R("1.5"), "tail cutoff")
    need(6*R("1.5")**2/(2900*V.A**2) < R("0.01"), "tail exponential")
    need(R("0.6")*R("0.99")*D.pi.sqrt()/2*(1-7*R(-6).exp())*3*R(3).sqrt() > lo,
         "tail lower")
    need((R(1)/2900+R("4.39"))/R(2900).sqrt() < hi, "tail upper")
    print("Three-block mixture and secant bounds pass.", flush=True)


def game(cells):
    cost = 4*mu
    need((4*c0-c1)*lo*R("3.75")*9/3 + cost*R("1.52")*R("3.75")*R("3.2")**2/12 < 230,
         "secant curvature")
    grid = []
    step = R(1)/100
    for j in range(1601):
        v = j*step
        grid.append((v, (1+3*v).sqrt(), G.scale(v), 1/(1+R("4.39")*v)))
    u = [R(i)/10000 for i in range(677)]
    room = [D.gaussian_margin(cells, x) for x in u]
    margin = [R(1), R(1)]
    for i, (x, y) in enumerate(zip(u, u[1:])):
        lam = 2/(1+9*x)
        slope = R("2.7")/(1+R("12.6")*x)**2
        a = (1+3*y).sqrt()
        b = G.scale(y)
        S = R("0.03").max(R("15.5")*(R("0.768")-4*P*nu
                          -R("2.4")*x*(1/(1+7*x)+1/(1+28*x)))/cost)
        need(S < 1 and 2*c0*lam > c1, "signs")
        alpha = 3*hi*hi/(1+R("4.39")*x)
        beta = (2*c0*lam-c1)*2*lo/a
        gamma = (1-S)*cost*R("3.04")/b
        const = c0*lam*lam+c2
        worst = R(-100)
        for v, m, n, z in grid:
            val = alpha*z-beta/(m*(m+a))-gamma/(n+b)**2-slope*v
            worst = worst.max(val)
        intercept = const+(worst+230*step*step/8).max(alpha*grid[-1][3]-16*slope)
        rate = intercept+slope*y*29/3
        cell = room[i].min(room[i+1])-5*(y-x)**2/8
        for k, rho in enumerate((0, 3)):
            margin[k] = margin[k].min(cell-rho*(x*x*rate).max(y*y*rate)/cost)
    for rho, value in zip((0, 3), margin):
        print("P14 three-block margin in ppm at rho", rho, (value*10**6).str(7), flush=True)
        need(value*10**6 > 15+9*rho, "three-block estimate")
    for rho, radius in [(0, "0.0043"), (1, "0.0054"), (2, "0.0064"), (3, "0.0072")]:
        need(R(4)/5*R(radius)**2*10**6 < 15+9*rho, "residual")


if __name__ == "__main__":
    cells = dict(D.profiles_on_cells(D.sums()))
    G.check_profiles(cells)
    extra(cells)
    game(cells)
