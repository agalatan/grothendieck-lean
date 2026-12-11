#!/usr/bin/env python3
"""Agent-ID: codex-4db8. Refs #1289. Extra elliptic lift gain for g80 through 4103/10000.

Run python3 -IB elliptic_remainder.py. All 18 mass bounds are recomputed.
"""
from fractions import Fraction as F
from importlib.util import module_from_spec, spec_from_file_location
import json
from math import factorial
from pathlib import Path


def load(name, file):
    spec = spec_from_file_location(name, file)
    obj = module_from_spec(spec)
    spec.loader.exec_module(obj)
    return obj


CODE = Path(__file__).resolve().parents[1]
H2 = CODE / "degree5-midt-h2-gemini-41f5"
p = load("ellipse_polygon", CODE / "cubic-carrier-ellipse-codex-a7c4/verify_polygon.py")
v = load("h2_verifier", H2 / "verify.py")
require = v.require
ALPHA, BETA, GAMMA = F(64, 10000), F(14, 10000), F(31, 10000)
M, C, d = F(192, 100000), F(21, 1000), F(175, 100000)
V2 = M/(C+d)
a, c = F(179, 200), F(431, 500)
tlo, thi = F(408, 1000), F(4103, 10000)
eps, eta, target = F(4, 5), F(341, 2500), F(1000, 1403)
N = 200
W_UB = F(746, 1000000)
A_LO, K_HI = F(649, 1000), F(714, 1000)


def lo(x):
    return F(p.sqrt_lower_scaled(x), p.M)


def hi(x):
    return lo(x) + F(1, p.M)


def L_upper(s):
    """Upper bound on the scalar loss recovery needed at s."""
    x = GAMMA*s*s
    if x+d <= BETA/V2:
        m = 2*lo(BETA*(x+d))
    elif x-C >= (BETA+M)/V2:
        m = 2*lo((BETA+M)*(x-C))
    else:
        m = BETA/hi(V2)+(x+d)*lo(V2)
    return ALPHA*s - m


def edges(parallel):
    ox, oy = F(1), F(0)
    for j in range(1, N+1):
        t = F(j, N)
        x, y = (1-t*t)/(1+t*t), 2*t/(1+t*t)
        dx, dy = ox-x, y-oy
        sd2 = a*a*dx**2+(1-a*a)*dy**2
        shift = p.floor_scaled(dx if parallel else dy)
        sd = p.sqrt_lower_scaled(sd2)
        require(shift >= 0 and sd > 0, "edge signs")
        yield shift, sd
        ox, oy = x, y
    require((ox, oy) == (F(0), F(1)), "complete quadrant")


def compact():
    table = p.normal_support()
    require(len(table) == 4*p.Z_DEN+1, "polygon grid")
    require(BETA/V2 > d, "first switch in range")
    # L' = alpha - 2*gamma*s*v_*(s). Bound the subtracted term by 2*alpha.
    require(GAMMA*(BETA+M+C*V2) <= ALPHA**2, "L Lipschitz")
    vals = [max(0, L_upper(F(2*j+1, 2*N))+ALPHA/(2*N)) for j in range(7*N)]
    for parallel in (False, True):
        pol = list(edges(parallel))
        worst = (F(1), -1)
        for j in range(7*N):
            slope, intercept = 0, 0
            for shift, sd in pol:
                num = (2*j+1)*shift*p.Z_DEN
                den = 2*N*sd
                k = (2*num+den)//(2*den)
                # Beyond the normal table use E|Y| >= E Y.
                sk, ik = (p.M, 0) if k > 4*p.Z_DEN else table[k]
                slope += shift*sk
                intercept += sd*ik
            for i in [j, j+1]:
                s = F(i, N)
                D = s*s+c*c
                r = hi(D)
                E = F(i*slope+N*intercept, p.M*p.M*N)-r-vals[j]
                if parallel:
                    E += c*c*s*s/(2*D*r)-F(1, 8*N*N)/c
                worst = min(worst, (E, j))
        require(worst[0] > (F(209, 100000) if parallel else F(29, 1000000)),
                "compact polygon margin")
        print("parallel", parallel, "minimum margin >=", v.fmt_dec_dn(worst[0], 10),
              "at cell", worst[1])


def tail():
    require(GAMMA*49-C >= (BETA+M)/V2, "tail branch")
    require(ALPHA**2 < 4*GAMMA*(BETA+M), "decreasing sL")
    cap = F(22, 1000)
    require(7*L_upper(F(7)) < cap, "7L(7)")
    require((a*a-c*c)/2-3*a**4/(8*49) > cap, "perpendicular tail")
    b2 = 1-a*a
    require(a*a+3*b2 <= 3*49, "parallel denominator")
    require(b2/3-3*c**4/(4*49) > cap, "parallel tail")


def gain_lower(pi):
    for t in (tlo, thi):
        y = c*c*t*t
        x = V2/y
        e = sum((-x)**k/factorial(k) for k in range(13))
        w = d*y+M-(C+d)*y*(1-e)
        require(w <= W_UB, "expected w")
        print("Ew at", t, "<=", v.fmt_dec_up(w, 12))
    require(eps > eta > 0 and 1-eta > eps*c*c, "basic monotonicity")
    Amin = (target-eta-(1-eta)*thi**2)/(eps-eta)
    Kmax = (eta+(1-eta)*thi**2+eps*(pi/4-c*c*thi*thi)-target)/eta
    require(Amin >= A_LO and Kmax <= K_HI, "conditional projection controls")
    print("A >=", v.fmt_dec_dn(Amin, 10), "K <=", v.fmt_dec_up(Kmax, 10))
    require(ALPHA > GAMMA > 0 and BETA > 0, "gain coefficients")
    gain = (ALPHA-GAMMA)*A_LO-BETA*K_HI-W_UB
    require(gain == F(3961, 10000000), "gain")
    print("gain >=", v.fmt_dec_dn(gain, 7))
    return gain, Amin


def replay_mass(sd, knots, bs):
    """Same test function and cut checker as H2 Part A, without other parts."""
    lam = F(sd["lam_mass"])
    brk = 1/lam
    w = v.parse_witness(sd["witness"], len(knots)-1)
    v.verify_joint_cert(w, F(sd["chi_hi"]), "H2 mass")
    par, line = [F(0), F(0), lam*lam], [F(-1), 2*lam]

    def segment(k):
        x, y = knots[k:k+2]
        if y <= brk:
            return [(x, y, par)]
        if x >= brk:
            return [(x, y, line)]
        return [(x, brk, par), (brk, y, line)]

    def tails():
        xs = [knots[-1], F(10), F(25), F(60), F(200), F(1000), F(5000), None]
        require(knots[-1] >= brk and knots[-1] < 10, "mass tail starts")
        return [(x, y, line) for x, y in zip(xs, xs[1:])]

    v.verify_witness_continuum(w, knots, segment, tails, "H2 mass")
    cap = v.eval_witness_moment_ub(w, F(sd["chi_lo"]), F(sd["chi_hi"]), bs)
    require(cap <= F(sd["J_ub"]), "mass bound")


def slabs():
    _, pi = v.machin_pi_bracket()
    bs = v.make_b_sharp_fn(v.check_lean_bindings(), pi, v.sqrt_lo(F(2)), v.sqrt_hi(pi/4))
    gain, Amin = gain_lower(pi)
    wl = c*c*tlo*tlo/(pi/4)
    wh = c*c*thi*thi/(Amin+c*c*thi*thi)
    require(0 < wl <= wh < 1, "lift interval")
    H = 2*(1+(2*a*a-1)**2)
    worst = (F(0), F(0))
    data = json.loads((H2/"cert_part_a.json").read_text())
    require(data["schema"] == "midt-h2-part-a-v1", "H2 schema")
    keys = ("eps", "eta", "target", "c_ell", "a_ell", "t_a")
    require(tuple(F(data[k]) for k in keys) == (eps, eta, target, c, a, tlo), "H2 data")
    knots = list(map(F, data["v_knots"]))
    require(knots[0] == 0 and all(x < y for x, y in zip(knots, knots[1:])), "knots")
    prev = F(0)
    for sd in data["chi_slabs"]:
        xl, xh = F(sd["chi_lo"]), F(sd["chi_hi"])
        require(prev == xl and xl < xh, "chi slabs contiguous")
        prev = xh
        lam, J = F(sd["lam_mass"]), F(sd["J_ub"])
        require(lam > 0, "mass multiplier")
        replay_mass(sd, knots, bs)
        w = min(wh, max(wl, xl/(xl+H)))
        x = (1-w)**2*xl+H*w*w
        A = bs(x)**2-c**2*thi**2-2*gain
        require(eps**2*Amin >= eta**2*lam**2, "payoff increasing above Amin")
        require(A > 0, "positive endpoint")
        K = max(A, 2*lam*v.sqrt_lo(A, 10**12)-J)
        ub = eta+(1-eta)*thi**2+eps*A-eta*K
        worst = max(worst, (ub, xh))
    require(prev == 60 and len(data["chi_slabs"]) == 18, "chi cover")
    require(worst[0] <= F(712749368956, 10**12) < target, "g80 target")
    print("Worst V <=", v.fmt_dec_up(worst[0], 12), "chi_hi", worst[1])


if __name__ == "__main__":
    require(c == p.C == v.C_ELL and a == p.A == v.A_ELL, "elliptic parameters")
    compact()
    tail()
    slabs()
