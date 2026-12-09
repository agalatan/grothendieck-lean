#!/usr/bin/env python3
"""P14 for quadratic monomials with shared endpoints. #1273, codex-4db8."""
import importlib.util
from pathlib import Path

source = Path(__file__).resolve().parents[1]/"coupled-p14-codex-4db8"/"diagonal.py"
spec = importlib.util.spec_from_file_location("diagonal", source)
D = importlib.util.module_from_spec(spec)
spec.loader.exec_module(D)
R, need = D.R, D.need
mu, P, nu = D.mu, D.P, D.V.nu
a, b = R("0.209"), R("0.4")
c = a/(a-b*b)


def scale(v):
    return (1+R("3.2")*v).sqrt()


def profiles(v, g, h, hess, f, W):
    s = scale(v)
    label = " at " + v.str(6)
    need(g > R("1.16")-R("1.18")*v, "lower tangent"+label)
    need(abs(h-R("0.576")*g) < g/2+R("0.12"), "response"+label)
    need(hess*(1+4*v)**2 < 9, "Hessian"+label)
    need(f < R("0.384")-R("2.4")*v/(1+7*v), "scalar"+label)
    need(W*s**3 > R("1.52"), "curvature"+label)
    x = (s-1).min(R("0.104"))
    bound = R("2.127")-R("5.75")*x+19*x*x
    need((g*g+c*(h-R("0.976")*g)**2)*s*s < bound**2, "speed"+label)


def check_profiles(cells):
    D.constants()
    D.small(cells[-384])
    end = R(-12).exp()
    g0, g2, q0, _, w = D.evaluate(cells[-384][:5], -R(1)/2)
    f = D.V.evaluate([], R(0))[3]+R(0, 32*end)
    profiles(R(0).union(end), -g0/end+R(0, 75*end), g2/end+R(0, 75*end),
             2*q0/end**2+R(0, 9375*end), f, w/(4*end*end.sqrt())+R(0, 1875*end))
    for idx, polys in cells.items():
        D.pointwise(idx, polys)
        for i in range(32):
            x = R(2*i-31)/64+R(0, R(1)/64)
            v = ((idx+R(1)/2+x)/32).exp()
            g0, g2, q0, _, w, f = D.evaluate(polys[:6], x)
            profiles(v, -g0/v, g2/v, 2*q0/v**2, f, w/(4*v*v.sqrt()))
    # With v >= e^8, |v f_i'| <= v^(-1/2), |v^2 f_0''| <= 2 v^(-1/2).
    t = R(8).exp()
    need(D.pi.sqrt() < 2*D.V.A and t > 2900, "tail constants")
    need(2/t.sqrt() < R("0.384")-R("2.4")/7, "scalar tail")
    need(2*(4+1/t)**2/t.sqrt() < 9 and 2/t**R("1.5") < R("0.12"),
         "derivative tails")
    need((1+4*c)*(1/t+R("3.2"))/t**2 < 1, "speed tail")
    need(R("0.3")*R("3.2")**R("1.5") > R("1.52"), "curvature tail")
    print("Graph profile estimates pass.", flush=True)


def game(cells):
    need(scale(D.maxu) < R("1.104"), "secant range")
    m = R("1.16")-R("1.18")*6*D.maxu
    d = R(9)/16
    need(2*(2*m-2*d) > 3*d/4 and 4*m-2*d > 3*d/4, "incident charges")
    need(81*R(1)/12/(1+R(1)/3)**4 < R("2.14"), "nonincident charges")
    M = R("2.025")
    need(a < R(1)/4 and 38*R("0.104") < R("5.75"), "monotonicity")
    u = [R(i)/10000 for i in range(677)]
    room = [D.gaussian_margin(cells, x) for x in u]
    margin = [R(1), R(1), R(1)]
    for i, (x, y) in enumerate(zip(u, u[1:])):
        z = scale(x)-1
        X = scale(y)*(R("2.127")-R("2.875")*z+19*z*z/3)**2/(R("3.04")*mu)
        W = R("1.52")/scale(89*y/15)**3
        m = M*(1-4*x/(1+24*x))
        Y = ((m/2+R("0.12"))**2-a*m*m+R("5.5")*R("2.14")*y)/(6*mu*W)
        z = R("0.768")-R("2.4")*x*(1/(1+7*x)+1/(1+42*x))-4*P*nu
        S = R("0.03").max(R("15.5")*z/(4*mu))
        cell = room[i].min(room[i+1])-5*(y-x)**2/8
        gap = 1-S-X-Y
        rate = (x*x*W*gap/2).min(R("0.8")*y*y*gap)
        for k, rho in enumerate((0, 2, 5)):
            margin[k] = margin[k].min(cell+rho*rate)
    for rho, value, goal in zip((0, 2, 5), margin, (15, 105, 201)):
        print("P14 graph at rho", rho, "margin in ppm", (value*10**6).str(7), flush=True)
        need(value*10**6 > goal, "game")
    for rho, radius in [(0, "0.0043"), (1, "0.0086"), (2, "0.0114"), (5, "0.0158")]:
        ppm = min(15+45*rho, 41+32*rho)
        need(R(4)/5*R(radius)**2*10**6 < ppm, "residual")


if __name__ == "__main__":
    cells = dict(D.profiles_on_cells(D.sums()))
    check_profiles(cells)
    game(cells)
