"""One centered interaction fails. Four repair the test. Agent-ID: codex-4db8 (#1289).

python3 -IB interact.py with python-flint and a C++17 compiler.
See INTERACT.md. The proof uses Gaussian moments, without quadrature.
"""

from fractions import Fraction
import math
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from flint import acb as C, arb as R, arb_mat, ctx

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pairing as p  # noqa: E402

ctx.prec = 160
b = R(41) / 100
q = b * p.profile(b**2) / (1 + p.bA - (p.bA + p.bB / p.sq2) * b**2)

# Two successive 2 by 2 tables, reals in X and imaginary components in Y.
X = [
    [-99, -7, 15, -2, -34, -26, -265, -163],
    [-1355, -365, -391, -163, -103, 321, 6282, 2776],
    [-671, 13, 4, 11, -56, 28, -339, 1323],
    [-1563, -312, -309, -200, -95, 257, 6065, 2737],
]
Y = [
    [0] * 9,
    [1478, 1974, -123, -429, -14, 15, 63, -207, 50],
    [1546, 2121, -77, -499, -32, -14, 43, -249, 50],
    [4647, -302, 4, -425, -298, -15, 203, 29, -46],
]
xx = [[R(j) / 10000 for j in row] for row in X]
yy = [[R(j) / 10000 for j in row] for row in Y]
xp = [p.plus(row, q) for row in xx]
yp = [p.minus(row)[0] for row in yy]


def mixed(i):
    return (X[i+1][6] - X[i][6]) * (Y[i+1][0]**2 - Y[i][0]**2)


def data():
    k, l = mixed(0), mixed(2)
    if min(k, l) <= 0 or any(abs(row[0]) >= 7500 for row in Y):
        raise ArithmeticError("interaction or quadrature coordinate")
    for x in X:
        for y in Y:
            if sum(t*t for t in x + y) >= 9000**2:
                raise ArithmeticError("outside the coefficient ball")
    for _, row in xp:
        if not sum(abs(v) for v in row) < 2:
            raise ArithmeticError("plus norm")
    for row in yy:
        o, a, h = map(abs, row[:3])
        bound = 105*o/100 + 43*a/(40*p.n2.sqrt()) + 38*h/(25*p.n3.sqrt())
        if not bound + sum(abs(v) for v in row[3:])/p.P.sqrt() < 1:
            raise ArithmeticError("minus norm")
    if not 10 * R(-18).exp() < R(1)/2**22:
        raise ArithmeticError("tail")
    check_extension()
    costs = [xp[i][0] + yp[j] for i in range(4) for j in range(4)]
    if not all(0 < c < 2 for c in costs):
        raise ArithmeticError("price range")
    return [R(l) / (k+l), R(k) / (k+l)] + costs


def check_extension():
    """Additional uniform margins used in §3, all scalars exact or enclosed."""
    if any(sum(t*t for t in x) >= 7499**2 for x in X) or any(
            sum(t*t for t in y) >= 4999**2 for y in Y):
        raise ArithmeticError("tube radii")
    if any(abs(x[6]) >= 6300 or abs(x[7]) >= 2800 for x in X):
        raise ArithmeticError("mixed range")
    dx = [a-v for a, v in zip(xx[1], xx[3])]
    dy = [a-v for a, v in zip(yy[1], yy[2])]
    px = (p.plus(dx, q)[0] + p.plus([-a for a in dx], q)[0] - 38*q*q/1000)/8
    py = p.minus(dy)[1]/4
    extra = (63*(2*dy[0]**2+3*dy[1]**2) + 28*(3*dy[0]**2+8*dy[1]**2))/400
    if not (px < R(74)/100000 and py < R(11)/100000 and extra < R(25)/100000):
        raise ArithmeticError("chord losses")
    # f' <= (g + 2 b^2 g')/(1+b_A), with g increasing on [0,infinity).
    t = (R(42)/100)**2
    if not (p.profile(0) > R(51)/100 and p.be-6*p.nu/p.sq12 > R(5)/100
            and p.profile(t)+2*t*p.be < 1+p.bA
            and (R(42)/100)*p.profile(t) < (1+p.bA)/4):
        raise ArithmeticError("base profile")
    if not (abs(p.bA)+abs(p.bB)/p.sq2 < R(64)/1000 and
            4*26/(R(49)/100)+8+2 < 230):
        raise ArithmeticError("base perturbation")
    if not (2000-740-110-250 > 800 > 50*10+230):
        raise ArithmeticError("tube losses")


# Nonzero residuals in this order. The shifts need not equal the true means.
RESIDUALS = [(1, 2, -1334), (2, 2, -423), (3, 1, 4204),
             (3, 2, 3239), (3, 3, 10742)]


def coordinates(points, i, j):
    def det(u, v):
        return u[0]*v[1] - u[1]*v[0]
    a, b1 = points[i], points[j]
    D = det(a, b1)
    if not D:
        raise ArithmeticError("interaction coordinates")
    return [(Fraction(det(r, b1), D), Fraction(det(a, r), D)) for r in points]


def residuals():
    """Exact coefficients of the five balanced differences in §2."""
    f = [(row[6]-X[0][6], row[7]-X[0][7]) for row in X]
    g = [(row[0]**2, row[1]**2) for row in Y]
    S, T = coordinates(f, 1, 2), coordinates(g, 1, 3)
    for i, j, d in RESIDUALS:
        C0 = [Fraction()] * 16

        def add(a, h, v):
            C0[4*a+h] += v
            C0[4*a] -= v
            C0[h] -= v
            C0[0] += v
        add(i, j, 1)
        for a, s in zip((1, 2), S[i]):
            for h, t in zip((1, 3), T[j]):
                add(a, h, -s*t)
        if any(sum(C0[4*r:4*r+4]) or sum(C0[r::4]) for r in range(4)):
            raise ArithmeticError("balance")
        for u in range(2):
            for v in range(2):
                if sum(c*f[k//4][u]*g[k%4][v] for k, c in enumerate(C0)):
                    raise ArithmeticError("interaction")
        yield C0, Fraction(d, 10**6)


def interactions():
    """Each uncentered entry of Gamma as a balanced sum of the sixteen H."""
    units = [(1, 0), (0, 1)]
    f = [(row[6]-X[0][6], row[7]-X[0][7]) for row in X]
    g = [(row[0]**2, row[1]**2) for row in Y]
    rows = coordinates(f + units, 1, 2)[-2:]
    cols = coordinates(g + units, 1, 3)[-2:]
    for i, (a, h) in enumerate(rows):
        for j, (c, e) in enumerate(cols):
            C0 = [u*v*10**12 for u in (-a-h, a, h, 0) for v in (-c-e, c, 0, e)]
            for s in range(2):
                for t in range(2):
                    if sum(r*f[k//4][s]*g[k%4][t] for k, r in enumerate(C0)) != (
                            10**12 * (s == i and t == j)):
                        raise ArithmeticError("inverse")
            yield C0, Fraction([[-527, -325], [1246, 2432]][i][j], 1000)


def fields(x, y):
    """W, the four W+X_i, then Y_1, Y_2, Y_3. The missing Y_0 is zero."""
    z = C(x, y)
    T = x*x + y*y
    l = (T-2) / p.sq2
    l2 = (T*T - 4*T + 2) / 2
    l5 = (T*T - 6*T + 6) / p.sq12
    W = z*p.profile(T) + q*(1 - p.bA*(T-1) - p.bB*z**2/p.sq2)
    E = (z, z.conjugate(), z*l, z.conjugate()*l, z**3/p.sq6, z*l5)
    F = [
        z*(1+l/20), z.conjugate()*(1+3*l/40)/p.n2.sqrt(),
        z*(l+R(9)/20+7*l5/100)/p.n3.sqrt(),
    ]
    F += [v / p.P.sqrt() for v in (
        1, z**2/p.sq2, T-1, z**2*(T-3)/p.sq6, z.conjugate()**2/p.sq2, l2
    )]
    vals = [W]
    for _, row in xp:
        w, d, a, e, f = row[6:]
        A = W + sum(v*s for v, s in zip(row, E)) + w*(T-1) + d*z**2/p.sq2
        vals.append(A + a + e*l2 + f*z**2*(T-3)/p.sq6)
    return vals + [C(0, 1)*sum(v*s for v, s in zip(row, F)) for row in yy[1:]]


def coefficients():
    """Recover coefficients by tensor interpolation of polynomials of degree <= 10."""
    grid = [R(j) for j in range(-5, 6)]
    V = arb_mat([[x**i for i in range(11)] for x in grid]).inv()
    values = [[fields(x, y) for y in grid] for x in grid]
    for j in range(8):
        def components(z):
            return z.real, z.imag, z.real**2 + z.imag**2
        for k in range(3):
            M = arb_mat([[components(t[j])[k] for t in row] for row in values])
            A = V * M * V.transpose()
            parity = 0 if k == 2 else k ^ int(j >= 5)
            for x in range(11):
                for y in range(11):
                    if x+y > (10 if k == 2 else 5) or y%2 != parity:
                        if not A[x, y].contains(0):
                            raise ArithmeticError("degree or symmetry")
                        yield R(0)
                    else:
                        yield A[x, y]


def bins(horizontal):
    """Conditional moments through degree ten, and mass last."""
    knots = [(-6, 64), (-2.5, 384), (-1.5, 896), (-.5, 2048),
             (-.3125, 896), (1.5, 384), (2.5, 64), (6, 0)] if horizontal else [
             (0, 2048), (.125, 896), (1.5, 384), (2.5, 64), (6, 0)]
    for (a, den), (b1, _) in zip(knots, knots[1:]):
        for j in range(int(a*den), int(b1*den)):
            lo, hi = R(j)/den, R(j+1)/den
            u, v = (-(lo**2)).exp(), (-(hi**2)).exp()
            m = [(hi.erf()-lo.erf()) * R.pi().sqrt()/2, (u-v)/2]
            for i in range(2, 11):
                m.append(((i-1)*m[i-2]+lo**(i-1)*u-hi**(i-1)*v)/2)
            if not m[0] > 0:
                raise ArithmeticError("empty bin")
            yield [t/m[0] for t in m] + [m[0]/R.pi().sqrt()]


def cell(v):
    if v.is_zero():
        return "0x0p+0 0x0p+0"
    lo = math.nextafter(float(v.lower()), -math.inf)
    hi = math.nextafter(float(v.upper()), math.inf)
    if not (math.isfinite(lo) and math.isfinite(hi) and R(lo) <= v and v <= R(hi)):
        raise ArithmeticError("binary64 enclosure")
    return f"{lo.hex()} {hi.hex()}"


def generate(path):
    with path.open("w") as out:
        for t in data():
            print(cell(t), file=out)
        for cs, shift in (*residuals(), *interactions()):
            for value in cs + [shift]:
                print(cell(R(value.numerator)/value.denominator), file=out)
        for t in coefficients():
            print(cell(t), file=out)
        for horizontal in (True, False):
            rows = list(bins(horizontal))
            print(len(rows), file=out)
            for row in rows:
                print(" ".join(cell(t) for t in row), file=out)


def main():
    with tempfile.TemporaryDirectory() as td:
        file = Path(td)/"table"
        generate(file)
        exe = Path(td)/"check"
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-frounding-math",
            "-ffp-contract=off", str(HERE/"interact.cpp"), "-o", str(exe)
        ], check=True)
        with file.open("r") as inp:
            subprocess.run([str(exe)], stdin=inp, check=True)


if __name__ == "__main__":
    main()
