#!/usr/bin/env python3
"""P14 with nonorthogonal coefficients of squared coordinates. #1273, codex-4db8."""
from fractions import Fraction as Q
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("graph", Path(__file__).with_name("graph.py"))
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)
need, R, D, mu = G.need, G.R, G.D, G.mu


def algebra():
    # Normalized variance parameters J = 4*A + B, A <= B.
    need(Q(72) + 2 == Q(74, 5)*5 and 2 <= Q(74, 5), "third moment")
    need(1+Q(74, 5) == Q(79, 5) and 1+Q(74, 15) == Q(89, 15), "Jensen point")
    M, d, alpha = Q("2.025"), Q(9, 16), Q("0.209")
    need(d == Q(9)/16 and Q(9, 4)/M == Q(10, 9), "profile bounds")
    # Check the majorant on all breakpoints of the concave polygon.
    b, k = Q("0.367"), Q("0.825")
    x0, x1 = d*2/3, M*(1-4*d/9)
    need((x0, x1) == (Q(3, 8), Q(243, 160)), "corners")
    for x in (Q(0), x0, x1, M):
        y = min(3*x/2, d, Q(9, 4)*(1-x/M))
        need(x*x+y*y <= (b+k*x)**2, "mixed norm chord")
    charge = Q("0.426")
    need(k < 1 and b*b/(1-k*k) < charge, "mixed projection")
    w = d*Q(10, 9)/4
    slope = (Q(1, 4)-alpha)*M+Q("0.12")-w
    need(slope >= 0 and slope*M+Q("0.0144")+w*M < charge, "output projection")
    # Each mixed coefficient costs epsilon times its squared residual.
    for rho, radius in [(0, "0.0043"), (1, "0.0061"), (2, "0.0075"),
                        (3, "0.0081"), (5, "0.0093")]:
        need(Q(4, 5)*Q(radius)**2*10**6 <= min(15+15*rho, 28+Q(17, 2)*rho), "radius")
    print("Both projection charges are below 0.426. All five radii pass.", flush=True)


def examples():
    # Normalized columns e1 and (e1+e2) divided by sqrt(3).
    A = Q(1, 3)**2+Q(2, 3)**2
    B = A+2*Q(1, 3)**2
    need(4*A+B == 3, "overlap example")
    # Independent check of the mixed derivative for g(w) = exp(-w).
    # In a diagonal basis N(M)=det(I+M)^(-1) M(I+M)^(-1).
    # Compare its matrix derivative with the exponential moment formula.
    z = [Q(1, 3), Q(-2, 5), Q(3, 4)]
    for lam in ([Q(1), Q(1), Q(2)], [Q(1, 5), Q(3, 5), Q(7, 4)]):
        a = [1/(1+x) for x in lam]
        mass = a[0]*a[1]*a[2]
        t = sum(v*v*r for v, r in zip(z, a))
        for j in range(3):
            for k in range(3):
                direct = mass*z[j]*a[j]*z[k]*a[k]
                if j == k:
                    direct -= mass*t*lam[j]*a[j]
                    entry = mass*z[j]**2*a[j]
                    entry -= mass*lam[j]*a[j]*(t+z[j]**2*a[j])
                else:
                    entry = mass*z[j]*z[k]*a[j]*a[k]
                    if lam[j] != lam[k]:
                        need(entry == mass*z[j]*z[k]*(lam[j]*a[j]-lam[k]*a[k])
                             / (lam[j]-lam[k]), "divided difference")
                need(entry == direct, "covariance derivative")


def game(cells):
    u = [R(i)/10000 for i in range(677)]
    room = [D.gaussian_margin(cells, x) for x in u]
    margin = [R(1), R(1), R(1)]
    need(G.scale(D.maxu) < R("1.104") and 38*R("0.104") < R("5.75"), "secant")
    for i, (x, y) in enumerate(zip(u, u[1:])):
        z = G.scale(x)-1
        X = G.scale(y)*(R("2.127")-R("2.875")*z+19*z*z/3)**2/(R("3.04")*mu)
        W = R("1.52")/G.scale(89*y/15)**3
        S = R("0.03").max(R("15.5")*(R("0.768")-4*G.P*G.nu
                          -R("2.4")*x*(1/(1+7*x)+1/(1+42*x)))/(4*mu))
        cell = room[i].min(room[i+1])-5*(y-x)**2/8
        gap = 1-S-X
        rate = (x*x*W*gap/2).min(R("0.8")*y*y*gap)-R("0.426")*y*y/(4*mu)
        for k, rho in enumerate((0, 2, 5)):
            margin[k] = margin[k].min(cell+rho*rate)
    for rho, value in zip((0, 2, 5), margin):
        print("P14 margin in ppm at rho", rho, (value*10**6).str(8), flush=True)
        need(value*10**6 > min(15+15*rho, 28+R(17)*rho/2), "game")


if __name__ == "__main__":
    examples()
    algebra()
    cells = dict(D.profiles_on_cells(D.sums()))
    G.check_profiles(cells)
    game(cells)
