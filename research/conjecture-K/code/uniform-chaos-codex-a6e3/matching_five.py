#!/usr/bin/env python3
# /// script
# requires-python = ">=3.10"
# dependencies = ["python-flint==0.9.0"]
# ///
"""Order-five matching, no star reduction. Agent-ID: codex-a6e3 · #1065."""

from functools import lru_cache
from itertools import combinations_with_replacement
from math import comb
from pathlib import Path
from runpy import run_path

from flint import arb as A, arb_poly

path = Path(__file__).with_name("linear_matching.py")
base = run_path(str(path))
require, root_bound = base["require"], base["root_bound"]
pi = A.pi()
c2 = 2/pi
c = c2.sqrt()
C = A("0.90743")**2
cut = A(659)/1000
theta = A(51)/50
limit = A(7)/10
rows = [(19, 76), (22, 26), (25, 24), (28, 23), (30, 21), (32, 20), (34, 19), (35, 18)]


def incidence():
    # A hypothetical 37-edge intersecting family with maximum degree at most 10.
    for t in combinations_with_replacement(range(1, 11), 5):
        k, a = t.count(10), t.count(1)+t.count(2)
        pairs = 10-comb(5-k, 2)-k*a
        excess = sum(t)-41
        require(t[0] >= 5 or 2*excess < pairs or excess < pairs-3, ("low degree", t))
    require(20*(2*19//4) < 5*37 and 5*(10*26-5*37) > 37*(46-37), "vertex range")
    require(all(5*(10*v-5*37)+17*37-v*(v-1) > 37*(46-37)
                for v in range(21, 26)), "37 members")
    for n in range(36):
        N, V = next((a, b) for a, b in rows if a >= n)
        require(n > 19 or V >= 4*n, ("one group", n))
        for k in range(1, min(n, 8)+1):
            required = (max(0, k-4)*(n-k)+7)//8
            require(4*k-required <= V and V >= 16, ("group", n, k))
    print("PASS: disjoint neighborhoods and single-hit groups", flush=True)


def g2(p):
    return (2*p+1)*(1+2*p).log()-2*(p+1)*(1+p).log()


def reciprocal():
    require(root_bound(20, 4)**2 < limit, "star cap")
    a = A(41)/100
    for j in (4, 5):
        for k in range(18):
            r = (-a).exp()*(1+a/5)**(j+2*k)*(1-a+5*a/(j+2*k))
            q = A(".98419")+(5-j)*A(".01865")+A(".03306")*k+A(".037")*k*(k-1)
            require(r < q, ("reciprocal", j, k, r, q))
    require(2*(1/c2).log() < A(".904"), "initial bound")
    require((1+2*limit-3*limit**2)*A("3.3") > 3, "pgf base")
    require((A("4.95")*A("1.7")*A(".904")).exp()/4**18 < A(".0002")**2, "tail")
    require(A(".03306")*A("1.7")/2+A(".037")*((A("1.7")**2+1)*A(".904")/2+
            limit**2*A("1.7")/2) < A(".98419")/2, "spectral monotonicity")
    require(1-(theta-1)*5 < A(".91"), "small weights")
    for j in range(2000, 7000):
        l, r = A(j)/10000, A(j+1)/10000
        require(l/g2(l)-theta/r < A(".91"), ("weight ratio", j))
    print("PASS: finite reciprocal, tail and weight ratio", flush=True)


def spectral(p, u):
    i = (1+p)*u
    k2 = (i**2+u**2)/4 + p*p/(1+2*p)*i/2
    r = A(".98419")+p*A(".01865")+A(".03306")*i/2+A(".037")*k2
    return (C*r).sqrt()+A(".0002")


def normal_cells():
    # All cells of the half-normal, with a tighter mesh for the one-coordinate cost.
    values = [(A(0), A(0))]
    for j in range(1, 801):
        x = A(j)/100
        p = (x/A(2).sqrt()).erf()
        values.append((p, p-c*x*(-x*x/2).exp()))
    values.append((A(1), A(1)))
    return [(v-u, y-x) for (u, x), (v, y) in zip(values, values[1:])]


def entropy(cells, l, r):
    p = (l+r)/2
    y = p*(1+p)/(1-p)
    upper = sum((a*(a+y*b)).sqrt() for a, b in cells)
    def gain(x):
        return 2*((x*(y/x).log()-(1-x)*(1-x).log())-2*upper.log())
    return gain(l).min(gain(r))


def clipping(p, h):
    # Positive-part square completion with w = (x - theta*g2(x)/x)_+.
    g = g2(p)
    w = (p-theta*g/p).max(A(0))
    t = (p/4-A(".041")).max(A(0))
    diagonal = (20*(w-t).max(A(0))**2-2*w*w).max(A(0))/g
    return theta*h+t+h*diagonal/8+(A(".91")*h)**2/4


def upper_bound():
    cells = normal_cells()
    worst = A(0)
    for j in [0]+list(range(60, 280)):
        l, r = A(j)/400, A(j+1 if j else 60)/400
        b = entropy(cells, l, r) if j else A(0)
        require(b >= 0, ("gain", l, b))
        low, high = A(0), A(".904")
        for _ in range(16):
            mid = (low+high)/2
            if c*((mid+b)/4).exp() > spectral(r, mid):
                high = mid
            else:
                low = mid
        require(c*((high+b)/4).exp() > spectral(r, high), ("upper spectral", l))
        h = high+g2(r)
        u = clipping(r, h)
        require(u < A(".656062") < cut, ("upper bound", l, r, b, h, u))
        worst = worst.max(u)
    print("PASS: upper bound", worst, flush=True)


def cells(k, mass, moment):
    # Coefficients give masses and product moments grouped by summed bin index.
    p, h = [arb_poly([b-a for a, b in zip(row, row[1:])])**k
            for row in (mass, moment)]
    return [(x, y/x) for x, y in zip(p.coeffs(), h.coeffs())
            if x > A("1e-27") and y > 0]


def exponential_bins():
    mass, moment = [A(0)], [A(0)]
    for j in range(-95, 32):
        y = (A(j)/8).exp()
        u = (-y).exp()
        mass.append(1-u)
        moment.append(1-(1+y)*u)
    return cells(4, mass+[A(1)], moment+[A(1)])


def arcsine_bins():
    mass, moment = [A(0)], [A(0)]
    for j in range(-110, 0):
        theta = (A(j)/16).exp().asin()
        mass.append(2*theta/pi)
        moment.append((2*theta-(2*theta).sin())/pi)
    return cells(4, mass+[A(1)], moment+[A(1)])


def normal_bins():
    mass, moment = [A(0)], [A(0)]
    for j in range(-120, 33):
        x = (A(j)/16).exp()
        u = (x/A(2).sqrt()).erf()
        mass.append(u)
        moment.append(u-c2.sqrt()*x*(-x*x/2).exp())
    return cells(4, mass+[A(1)], moment+[A(1)])


def grid_index(u):
    # Any integer works: it only selects a global supporting line.
    return int((24*u.log()+A(1)/2).mid().floor().unique_fmpz())


ARCSINE = arcsine_bins()
EXPONENTIAL = [(p, u, grid_index(u)) for p, u in exponential_bins()]
NORMAL = normal_bins()


def laplace_moments(group, x):
    mass, moment = A(0), A(0)
    for p, u in group:
        term = p*(-x*u).exp()
        mass += term
        moment += term*u
    require(mass > 0, "positive Laplace sum")
    return mass, moment/mass


@lru_cache(None)
def log_tangent(i):
    # log phi(t) >= intercept - slope*t on the full nonnegative axis.
    x = (A(i)/24).exp()
    value, slope = laplace_moments(ARCSINE, x)
    return value.log()+x*slope, slope


@lru_cache(None)
def psi_tangent(i):
    # On omitted Y cells use log phi(tY) >= -tY. The full Y mean is 1.
    intercept, slope = A(0), A(1)
    for p, u, j in EXPONENTIAL:
        a, b = log_tangent(i+j)
        intercept += p*a
        slope += p*u*(b-1)
    return intercept, slope


def residual(j, z, m, r, index, effective):
    # Retain one affine lower bound on log L_res at this integration cell.
    # An inconclusive comparison between two candidates is harmless.
    best = None
    for k in range(145):
        a, b = psi_tangent(4*j+2+index-k)
        y = A(k)/96
        slope = b*z*(-4*y).exp()
        score = m*a - slope*r - effective*((-y).exp()-1+y)
        if best is None or score > best:
            best, chosen = score, slope
    return best.exp(), chosen


grid = [(A(j)/12).exp() for j in range(-75, 96)]
zw = [(a*b, (1/a-1/b)/pi.sqrt()) for a, b in zip(grid, grid[1:])]
tail = (grid[0]+1/grid[-1])/pi.sqrt()
p0, y0 = A(".39"), A(".04")


@lru_cache(None)
def side(m, v):
    index = grid_index(p0/m)
    values = []
    for j, (z, _) in enumerate(zw, start=-75):
        value, slope = residual(j, z, m, p0, index, v)
        lap, mean = laplace_moments(NORMAL, z*p0/m)
        if lap**m > value:
            value, slope = lap**m, z*mean
        values.append((value, slope))
    return values


def combine(first, second):
    value, d1, d2, d3 = tail, A(0), A(0), A(0)
    for (z, w), (a, u), (b, v) in zip(zw, first, second):
        low = a*b*(-z*y0).exp()
        value += w*(1-low)
        d1 += w*low*u
        d2 += w*low*v
        d3 += w*low*z
    slope = d1.max(d2)
    require(slope < 1 and 2*(d3-slope) < 1-slope, ("slopes", d1, d2, d3))
    alpha = (value-p0*(d1+d2)-y0*d3)/(1-slope)
    t = A("1.5")-alpha
    kappa = A(19)/18
    require(kappa/2 < t < 1, ("threshold", t))
    return t-(t-kappa/2)**2/kappa


def lower_bound():
    worst = A(1)
    for i, row in enumerate(rows):
        for other in rows[:i+1]:
            lower = combine(side(*row), side(*other))
            require(lower > A(".660799") > cut, ("lower bound", row, other, lower))
            worst = worst.min(lower)
        print("PASS: through row", row, "lower bound", worst, flush=True)


if __name__ == "__main__":
    incidence()
    reciprocal()
    upper_bound()
    lower_bound()
