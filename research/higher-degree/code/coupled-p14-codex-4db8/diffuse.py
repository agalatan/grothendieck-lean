#!/usr/bin/env python3
"""Complete P14 calculation for small fourth excess. Agent-ID: codex-4db8."""
import importlib.util
from pathlib import Path
from flint import arb as R

spec = importlib.util.spec_from_file_location("paired", Path(__file__).with_name("verify.py"))
V = importlib.util.module_from_spec(spec)
spec.loader.exec_module(V)
V.analytic_bounds()
V.set_row(8, 2039, [835281, 149179, -85281, -47798, 19487])
need, pi, rt2, rt3 = V.need, V.pi, V.rt2, V.rt3
mu, k, h, j, p, P, C = V.mu, V.k, V.h, V.j, V.p, V.P, V.C
maxu = R(676)/10000
chi = R(22)/1000


class Poly:
    """Bivariate polynomials in X and Y with Arb enclosure coefficients."""

    def __init__(self, val):
        self.t = val if isinstance(val, dict) else {(0, 0): R(val)}

    def __add__(self, other):
        d = self.t.copy()
        for key, v in poly(other).t.items():
            d[key] = d.get(key, 0)+v
        return Poly(d)

    __radd__ = __add__

    def __neg__(self):
        return Poly({key: -x for key, x in self.t.items()})

    def __sub__(self, other):
        return self + (-poly(other))

    def __rsub__(self, other):
        return poly(other) + (-self)

    def __mul__(self, other):
        d = {}
        items = poly(other).t.items()
        for (i, j), v in self.t.items():
            for (p, q), w in items:
                key = (i+p, j+q)
                d[key] = d.get(key, 0)+v*w
        return Poly(d)

    __rmul__ = __mul__

    def __truediv__(self, v):
        return self*(R(1)/v)

    def dx(self):
        return Poly({(i-1, j): i*v for (i, j), v in self.t.items() if i})

    def positive(self, name):
        bad = [i for i, v in self.t.items() if not v >= 0]
        need(not bad, f"{name}, failed coefficients {bad[:5]}")
        need(self.t[0, 0] > 0, name)


def poly(x):
    return x if isinstance(x, Poly) else Poly(x)


def sq(x):
    return x*x


def bounds():
    need(V.D < 3*V.B and 4*V.A*V.c1 > V.D*V.c0, "monotone density")
    need(-k > C/4, "paired price")
    X, Y = Poly({(1, 0): R(1)}), Poly({(0, 1): R(1)})
    T = X+Y
    g = V.c0+V.c1*T+V.c2*T*T
    a = V.A+V.D*X+V.B*Y
    b = V.D-V.B
    r = sq(a)+sq(b)*X*Y
    pol = (g+2*X*g.dx())*r-X*g*r.dx()
    H = g*pol
    H2, r2 = sq(H), sq(r)
    H4 = sq(H2)
    H5 = H4*H
    m = sq(a)-sq(b)*X*Y
    c1 = m+2*b*Y*a
    c4 = (X-3*Y)*m+2*b*Y*(3*X-Y)*a
    c2 = (T-2)/rt2
    nums = [r, c1/rt2, r*(c2+R(1)/2)/rt2, c1*(c2+R(1)/2)/2,
            c4/(2*rt2*rt3), r*c2, r*(T*T-6*T+6)/(2*rt3)]
    base, slope, deriv = [], [], []
    for num in nums:
        n = r*num
        d1 = (n.dx()-n)*H-n*H.dx()
        n1 = r2*d1
        d2 = (n1.dx()-n1)*H-3*n1*H.dx()
        base.append(n*H4 + X*g*g*r*d1*H2/2)
        slope.append(-3*n1*H2/4 - X*g*g*r*d2/2)
        deriv.append(3*n1*H2 + 2*X*g*g*r*d2)
    e = 1+X+X*X/2+X*X*X/6
    for i, cap in ((0, 46), (5, 90), (6, 140)):
        for sign in (-1, 1):
            (cap*e*H5 + sign*V.sqrtpi*deriv[i]).positive("scalar derivative")

    n = g*r2
    W = r2*((n-n.dx())*H+n*H.dx())*H2
    W.positive("density derivative")
    rho = [R(i)/100 for i in (72, -56, -36, -10)]
    tail = 1-rho[2]**2-rho[3]**2
    gaps = [1-rho[0]**2, 1-rho[1]**2, tail, tail]
    need(min(gaps) > 0, "common part")
    for u, intercept in ((R(0), R(51)/10), (maxu, R(84)/10)):
        w = [z+u*v for z, v in zip(base, slope)]
        cost = sq(w[0])
        for z, r0, gap in zip(w[1:5], rho, gaps):
            cost += sq(z-r0*w[0])/gap
        net = (r+8*X*g*g)*(3*V.sqrtpi*cost/(2*mu)-e*W*H5)
        major = (intercept+13*Y*Y/5)*r*sq(e*H5)
        (major-net).positive("damped estimate")
        need((major-net-r*sq(e*H5)).t[0, 0] < 0, "negative control")
    print("Both polynomial endpoints and six scalar derivative inequalities pass.", flush=True)


def gaussian(grid, sigma):
    if sigma == 0:
        return V.evaluate(grid, sigma)[:4]
    psi, a0, a2, a5 = [R(0)]*4
    for z, w0, w2, w5, wx, wr in grid:
        v = z/sigma
        if v > 9:
            f, e = R(1), R(0)
        else:
            f, e = v.erf(), (-v*v).exp()/V.sqrtpi
        psi += wx*f + sigma*wr*e
        a0 += w0*f
        a2 += w2*f
        a5 += w5*f
    err = R(0, "1e-7")
    return psi+err, a0+err, a2+err, a5+err


def damping(u):
    # Left endpoints for a decreasing function against the exponential law.
    rate = (-R(1)/100).exp()
    return rate**1000 + (1-rate)*sum(rate**i/(1+8*u*i/100) for i in range(1000))


def gaussian_slack(values, sigma, t, damp):
    psi, a0, a2, a5 = values
    u = sigma*sigma
    g5 = a5-2*P*V.nu
    base = t*t-2*V.ell*t+2*p*V.beta**2-P*V.nu**2-V.kq*u+psi
    b0, b2 = a0-2*t+h*g5/mu, a2+2*p*rt2*V.beta+j*g5/mu
    m00, m02, m22 = P-mu+h*h/mu, k+h*j/mu, C+j*j/mu
    det = m00*m22-m02*m02
    need(det > 0 and m00 > 0, "scalar block")
    d0, d2 = (m02*b2-m22*b0)/(2*det), (m02*b0-m00*b2)/(2*det)
    x5 = (g5+2*h*d0+2*j*d2)/(2*mu)
    scalar = g5*g5/(4*mu)+(d0*b0+d2*b2)/2
    mass = chi*u*u/16
    net = V.sqrtpi*(R(51)/10+33*u/(10*maxu)+R(39)/20)*damp
    loss = mass*(net+46*abs(d0)+90*abs(d2)+140*abs(x5))+(140*mass)**2/(4*mu)
    return V.target-base-scalar-loss


def main():
    bounds()
    grid = [(z.exp()/rt2, a, b, d, g, rt2*w)
            for z, a, b, d, g, w in V.visible_grid()]
    last, floor = None, R(1)
    indices = [0, 40, 80, 120, 150, 175, 195, 210, 220, 224, 227]
    indices += list(range(229, 242, 2))+[245, 251, 260]
    for i in indices:
        sigma = R(i)/1000
        v = gaussian(grid, sigma)
        damp = damping(sigma*sigma)
        margins = [gaussian_slack(v, sigma, t, damp) for t in (V.ta, V.tb)]
        if last is not None:
            s0, prior = last
            for margin in prior+margins:
                lower = margin-V.kq*(sigma-s0)**2/4
                need(lower > R(3)/V.million, f"cell ending at {i}/1000: {lower*V.million}")
                floor = floor.min(lower)
        last = sigma, margins
    print("P14 fourth excess <= 0.022, margin in ppm", (floor*V.million).str(7))


if __name__ == "__main__":
    main()
