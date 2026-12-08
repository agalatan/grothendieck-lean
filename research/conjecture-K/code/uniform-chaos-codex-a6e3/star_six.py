#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Degree-six star smoothing, #1065. Agent-ID: codex-a6e3."""

from functools import lru_cache
from itertools import combinations_with_replacement
from math import comb, lcm

from flint import arb, arb_poly, ctx


ctx.prec = 160
pi = arb.pi()
c2 = 2 / pi
limit = arb(7976) / 10000
# Last residual count, upper petal count, tangent p and h in units of 1/10000.
ROWS = [(42, 104, 1180, 4910), (46, 78, 1337, 4340), (55, 55, 1467, 3486)]


def require(ok, label):
    if not ok:
        raise ArithmeticError(label)


def verify_degrees():
    den = lcm(*range(1, 13))
    profiles = []
    for t in combinations_with_replacement(range(1, 13), 6):
        k = t.count(12)
        low = t.count(1) + t.count(2)
        forced = 15 - comb(6-k, 2) - k*low
        min_excess = max((2*forced + 4)//5, forced - 6)
        last = sum(t) - 5 - min_excess
        profiles.append((last, sum(den//x for x in t), t[0] > 1))
        require(last < 56 or t[0] >= 6, ("minimum degree", t))
    # A subfamily with 56 edges and degrees in [6,12] is impossible.
    for v in range(1, 6*56 + 1):
        if v*(v-1) < 15*56:
            continue
        degree_deficit = max(0, 6*(12*v - 6*56))
        excess = max(0, 24*56 - v*(v-1))
        require(degree_deficit + excess > 56*(67-56), ("56 edges", v))

    first = 1
    for last, n, _, _ in ROWS:
        require(first <= last, "coverage")
        for m in range(first, last+1):
            all_max = max(cost for cap, cost, _ in profiles if cap >= m)
            total = m*all_max
            if m >= 47:
                no_private = max(cost for cap, cost, ok in profiles if ok and cap >= m)
                total = 12*all_max + (m-12)*no_private
            require(total//den <= n, ("vertex bound", m, total//den, n))
        first = last+1
    require(first == 56, "last residual count")
    print("PASS: degree profiles and residual counts", flush=True)


def cells(k, mass, moment):
    # Coefficients give masses and product moments grouped by summed bin index.
    p, h = [arb_poly([b-a for a, b in zip(row, row[1:])])**k
            for row in (mass, moment)]
    return [(x, y/x) for x, y in zip(p.coeffs(), h.coeffs())
            if x > arb("1e-27") and y > 0]


def exponential_bins():
    mass, moment = [arb(0)], [arb(0)]
    for j in range(-95, 32):
        y = (arb(j)/8).exp()
        u = (-y).exp()
        mass.append(1-u)
        moment.append(1-(1+y)*u)
    return cells(6, mass+[arb(1)], moment+[arb(1)])


def arcsine_bins():
    mass, moment = [arb(0)], [arb(0)]
    for j in range(-110, 0):
        theta = (arb(j)/16).exp().asin()
        mass.append(2*theta/pi)
        moment.append((2*theta-(2*theta).sin())/pi)
    return cells(6, mass+[arb(1)], moment+[arb(1)])


def normal_bins():
    mass, moment = [arb(0)], [arb(0)]
    for j in range(-120, 33):
        x = (arb(j)/16).exp()
        u = (x/arb(2).sqrt()).erf()
        mass.append(u)
        moment.append(u-c2.sqrt()*x*(-x*x/2).exp())
    return cells(4, mass+[arb(1)], moment+[arb(1)])


def grid_index(u):
    # Any integer works: it only selects a global supporting line.
    return int((24*u.log()+arb(1)/2).mid().floor().unique_fmpz())


ARCSINE = arcsine_bins()
EXPONENTIAL = [(p, u, grid_index(u)) for p, u in exponential_bins()]
NORMAL = normal_bins()


def laplace_moments(group, x):
    mass, moment = arb(0), arb(0)
    for p, u in group:
        term = p*(-x*u).exp()
        mass += term
        moment += term*u
    require(mass > 0, "positive Laplace sum")
    return mass, moment/mass


@lru_cache(None)
def log_tangent(i):
    # log phi(t) >= intercept - slope*t on the full nonnegative axis.
    x = (arb(i)/24).exp()
    value, slope = laplace_moments(ARCSINE, x)
    return value.log()+x*slope, slope


@lru_cache(None)
def psi_tangent(i):
    # On omitted Y cells use log phi(tY) >= -tY. The full Y mean is 1.
    intercept, slope = arb(0), arb(1)
    for p, u, j in EXPONENTIAL:
        a, b = log_tangent(i+j)
        intercept += p*a
        slope += p*u*(b-1)
    return intercept, slope


def residual(j, z, m, r, index):
    # Retain one affine lower bound on log L_res at this integration cell.
    # An inconclusive comparison between two candidates is harmless.
    effective = arb(36*m)/(m+5)
    best = None
    for k in range(145):
        a, b = psi_tangent(4*j+2+index-k)
        y = arb(k)/144
        slope = b*z*(-6*y).exp()
        score = m*a - slope*r - effective*((-y).exp()-1+y)
        if best is None or score > best:
            best, chosen = score, slope
    return best.exp(), chosen


def verify_row(m, n, p_num, h_num):
    p, h = arb(p_num)/10000, arb(h_num)/10000
    r = 1-p-h
    require(p > 0 and h > 0 and r > 0, "interior tangent")
    index = grid_index(r/m)
    grid = [(arb(j)/12).exp() for j in range(-75, 96)]
    total = grid[0]+1/grid[-1]
    grad = [arb(0) for _ in range(3)]
    for j, (left, right) in enumerate(zip(grid, grid[1:]), start=-75):
        z = left*right
        pure = 1+2*c2*z*p
        petal, mean = laplace_moments(NORMAL, z*c2*h/n)
        rest, slope = residual(j, z, m, r, index)
        lower = petal**n * rest / pure.sqrt()
        width = 1/left-1/right
        total += width*(1-lower)
        for i, g in enumerate((z*c2/pure, z*c2*mean, slope)):
            grad[i] += width*lower*g
    offset = total - sum(x*y for x, y in zip([p,h,r], grad))
    values = [(offset+x)/pi.sqrt() for x in grad]
    require(all(v < limit for v in values), (n, m, values))
    print(f"PASS: m<={m}, n<={n}, tangent vertices", *values, flush=True)


if __name__ == "__main__":
    require(limit < c2.sqrt(), "Gaussian comparison")
    verify_degrees()
    for row in ROWS:
        verify_row(*row)
