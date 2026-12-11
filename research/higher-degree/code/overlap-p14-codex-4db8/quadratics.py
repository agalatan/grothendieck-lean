#!/usr/bin/env python3
"""P14 with arbitrary holomorphic quadratic inputs, #1273. Agent-ID: codex-4db8."""
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("graph", Path(__file__).with_name("graph.py"))
G = importlib.util.module_from_spec(spec)
spec.loader.exec_module(G)
need, R, D, mu = G.need, G.R, G.D, G.mu
k = R("0.85")
rates = [R(1)/4096]+[R(2)**i for i in range(-7, 6)]
weights = [R(b)/10**8 for b in (5040, 72040, 53574, 318913, 721953, 2123733,
           5347307, 13187030, 27554338, 46712809, 54217275, 37804577, 12043466, 1627776)]
need(len(rates) == len(weights) == 14 and min(weights) > 0, "positive mixture")


def controls():
    from flint import fmpq as Q, fmpq_mat as Matrix

    # Differentiate LP = (P-P^2)/(2p) independently, keeping A* fixed.
    I = Matrix([[1, 0], [0, 1]])
    B = Matrix([[2, -3], [-3, 1]])
    p = Q(5, 7)
    for s in ((0, 3), (2, 2), (1, 3)):
        A = Matrix([[s[0], 0], [0, s[1]]])
        P = (I+2*p*A*A).inv()
        dP = -2*p*P*A*B*P
        dLP = (1/(2*p))*(dP-dP*P-P*dP)
        mat = B*A*dLP
        r = [P[i, i] for i in range(2)]
        exact = upper = Q(0)
        for i in range(2):
            for j in range(2):
                l = s[i]**2*r[i]
                exact += B[i, j]**2*l*(r[j]**2-(1-r[i])*r[j])
                upper += B[i, j]**2*l*r[i]
        need(mat[0, 0]+mat[1, 1] == exact < upper, "tilted matrix derivative")
    # Pure output charge. Check the slope before using tr(LH) <= m B.
    m, alpha, c = Q(81, 40), Q(209, 1000), Q(5, 32)
    slope = (Q(1, 4)-alpha)*m+Q(3, 25)-c
    need(slope > 0 and Q(9, 625)+(c+slope)*m < Q(426, 1000), "output")
    for rho, radius in enumerate((43, 77, 100, 104, 0, 112)):
        if radius:
            need(Q(4, 5)*Q(radius, 10000)**2*10**6 < min(15+33*rho, 67+7*rho),
                 "residual radius")
    print("Matrix derivatives, output charge and radii pass.", flush=True)


def approximation(v):
    terms = [b*(-v*t).exp() for b, t in zip(weights, rates)]
    return sum(terms), sum(t*w for t, w in zip(rates, terms))


def speed(v, g, p):
    s = G.scale(v)
    speed2 = g*g+G.c*(p-R("0.976")*g)**2
    need(speed2*s**4 < R("2.165")**2, "global speed near "+v.str(6))
    if not v > R("0.08"):
        need(speed2*s**6 < R("2.128")**2, "local speed near "+v.str(6))


def profiles(cells):
    G.check_profiles(cells)
    end = R(-12).exp()
    g0, p0 = D.evaluate(cells[-384][:2], -R(1)/2)
    g = -g0/end+R(0, 75*end)
    v = R(0).union(end)
    speed(v, g, p0/end+R(0, 75*end))
    need(abs(g-approximation(v)[0]) < R("0.001"), "zero value error")
    need(end*(75+sum(b*t for b, t in zip(weights, rates))) < R("0.002"), "zero derivative")
    for idx, polys in cells.items():
        for i in range(64):
            x = R(2*i-63)/128+R(0, R(1)/128)
            v = ((idx+R(1)/2+x)/32).exp()
            g0, p0, q = D.evaluate(polys[:3], x)
            speed(v, -g0/v, p0/v)
            value, hess = approximation(v)
            need(abs(-g0/v-value) < R("0.001"), "profile error near "+v.str(7))
            if not v > 2*D.maxu:
                need(abs(2*q/v-v*hess) < R("0.002"), "derivative near "+v.str(7))
    v = R(8).exp()
    need(v**(-R("1.5"))+approximation(v)[0] < R("0.001"), "tail error")
    need((1+4*G.c)*(R("3.2")+1/v)**2/v < R("2.165")**2, "tail speed")
    print("Both speeds and the exponential approximation pass.", flush=True)


def hinge(j, shape):
    # E (G-j/16)_+ for a unit-rate gamma variable of shape one or two.
    x = R(j)/16
    return (-x).exp()*(1 if shape == 1 else 2+x)


def gamma_weights(shape):
    # Weights of a linear interpolant, followed by its final prescribed slope.
    q = [16*hinge(j, shape) for j in range(321)]
    return ([1-q[0]+q[1]]+[q[j-1]-2*q[j]+q[j+1] for j in range(1, 320)]
            +[q[319]-q[320]], q[320]/16)


gamma = [gamma_weights(n) for n in (1, 2)]


def lower(z):
    p = z.min(R(1))
    return (p-z).exp()/((1+2*p)*(1+2*p).sqrt())


def line(a):
    # The first contact with a occurs before z=1.
    b = (a**(-R(2)/3)-1)/2
    need(0 < b and b < 1 and a < 1, "contact")
    d = R("0.009").max(a*a/16)
    r = R("0.001")
    while not r > 16:
        s = r*R("1.01")
        d = d.max((a-lower(b+s))**2/r)
        r = s
    return b, d


def error(T, a, b, d):
    vals = []
    for j in range(321):
        z = T*j/16
        vals.append(((1/(1+2*z).sqrt()-a).max(R(0))**2).max(d*(z-b)))
    def integral(weights, rest):
        return sum(w*f for w, f in zip(weights, vals))+rest*d*T
    return integral(*gamma[0]).max(integral(*gamma[1]))


def charges():
    # 34 slabs. The upper endpoint of the last one exceeds the required 0.0676.
    out = []
    for i in range(34):
        left, right = R(i)/500, R(i+1)/500
        C = R(0)
        for t, weight in zip(rates, weights):
            a = (1+R("13.5")*right*t)**(-R("0.36"))
            b, d = line(a)
            e = error(left*t, a, b, d).max(error(right*t, a, b, d))
            C += weight*((2*(1+k*k)*(a*a+e)).sqrt()-2*k*a)
        need(C > 0, "positive intercept")
        # Transfer both projections from the finite exponential sum.
        intercept = C.max((R("0.426")*(1-k*k)).sqrt())+(5+k)*R("0.001")
        out.append(intercept**2/(1-k*k))
    need(all(c < R("0.792") for c in out), "charge ceiling")
    print("Largest projection charge", max(out).str(8), flush=True)
    return out


def slope(x, y):
    # Lower bound for the deficit minus the squared secant, plus v/10.
    S = R("0.03").max(R("15.5")*(R("0.768")-4*G.P*G.nu
                      -R("2.4")*x*(1/(1+7*x)+1/(1+42*x)))/(4*mu))
    need(S < 1, "scalar response")
    l, r = G.scale(x), G.scale(y)
    A = 4*mu*(1-S)*R("3.04")/r
    B = R("4.256")**2/(l*l)
    C = R("2.165")**2/(l*l)
    # The large-v expression has nonnegative difference for s(v) >= 7.
    need(A*(7/(r+7))**2 > C, "secant tail")
    m = R(48)/32
    for j in range(200, 1400):
        a, b = R(j)/200, R(j+1)/200
        if j < 225:
            m = m.min(A/(r+b)**2-B/(a*a*(l+a)**2)+(a*a-1)/32)
        if j >= 224:
            m = m.min(A/(r+b)**2-C/(a*a)+(a*a-1)/32)
    return m-R(79)*y/50


def game(cells, charge):
    u = [R(i)/10000 for i in range(677)]
    room = [D.gaussian_margin(cells, x) for x in u]
    need((R(224)/200)**2 < 1+R("3.2")*R("0.08") < (R(225)/200)**2, "break")
    margin = [R(1), R(1), R(1)]
    for i, (x, y) in enumerate(zip(u, u[1:])):
        rate = (slope(x, y)-charge[i//20])/(4*mu)
        cell = room[i].min(room[i+1])-5*(y-x)**2/8
        for j, rho in enumerate((0, 2, 5)):
            margin[j] = margin[j].min(cell+rho*(rate*x*x).min(rate*y*y))
    for rho, value in zip((0, 2, 5), margin):
        print("P14 margin in ppm at rho", rho, (value*10**6).str(9), flush=True)
        need(value*10**6 > min(15+33*rho, 67+7*rho), "game")


if __name__ == "__main__":
    controls()
    charge = charges()
    cells = dict(D.profiles_on_cells(D.sums()))
    profiles(cells)
    game(cells, charge)
