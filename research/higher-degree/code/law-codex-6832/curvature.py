# research/higher-degree/code/law-codex-6832/curvature.py
"""Curvature and chord certificates for the second and third rows. codex-6832, #1364."""

from functools import lru_cache
from pathlib import Path
import re
import sys

from flint import arb as R, fmpq as Q, fmpq_mat as Matrix

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "two-bounds-codex-0ee5"))
import stein
from stein import require

# Right endpoint in hundredths, curvature and multiplier in thousandths.
BANDS = [(26, 100, 163), (52, 56, 163), (84, 25, 180), (100, 18, 190)]


def blocks(i):
    require(i in (2, 3))
    data, _ = stein.row(i)
    line = (stein.G / "RowGateData.lean").read_text().split(" := [")[1].splitlines()[i]
    gate = [Q(int(x), int(y)) for x, y in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)]
    require(gate[:3] == data[:3] and stein.H == Q(25, 31))
    a, b, c = gate[3:]
    odd = Matrix([[a, b], [b, c]])
    a, b, c, d, e, f, x, y, z = data[6:]
    even = Matrix([[a, b, c], [b, d, e], [c, e, f]])
    return *data[:2], even, odd, Matrix([[1 + x], [y], [z]])


def integral(ell, beta, v):
    # Lower Darboux sum on [0,6]. The sign and monotonicity checks
    # cover the factors at both endpoints of every integration cell.
    a, b = R(ell - 2 * beta), R(beta)
    c, d = R(v[0, 0] - v[1, 0]), R(v[1, 0]) - R(v[2, 0]) / R(2).sqrt()
    require(a > 0 and b > 0 and d < 0 and c + 6 * d > 0)
    n = 1000
    q = R(4) / 5
    radial = R(0)
    for k in range(6 * n):
        lo, hi = R(k) / n, R(k + 1) / n
        radial += (lo.sqrt() * (a + b * lo) * (c + d * hi)) ** q * (-8 * hi / 5).exp()
    angular = (R(9) / 10).gamma() / (R.pi().sqrt() * (R(7) / 5).gamma())
    return radial * angular / n


def positive(A):
    require(A == A.transpose())
    for k in range(1, A.nrows() + 1):
        require(Matrix([[A[j, h] for h in range(k)] for j in range(k)]).det() > 0)


def verify(i):
    ell, beta, E, O, v = blocks(i)
    I = integral(ell, beta, v)
    require(I > 0)
    # Weighted Gram matrices with weight exp(-|Z|^2).
    G = Matrix([[4, -2, 0], [-2, 2, 0], [0, 0, 1]]) / 8
    # Omit the radical from the odd block by an upper rational matrix.
    require(Q(176776, 10**6) ** 2 < Q(1, 32) < Q(176778, 10**6) ** 2)
    J = Matrix([[250001, -176777], [-176777, 187501]]) / 10**6
    a = ell - 2 * beta
    visible = a * a / 4 + a * beta / 2 + 3 * beta**2 / 8
    u = E * G * v
    checks = []
    for end, m, k in BANDS:
        s, lam = Q(end, 100), Q(k, 1000)
        A = lam * Matrix([[1, 0, 0], [0, 1, 0], [0, 0, 1]]) - E * G * E
        positive(A)
        positive(lam * Matrix([[1, 0], [0, 1]]) - O * J * O)
        require(stein.H**2 / 4 <= lam)
        D = (
            visible
            + lam
            + s * s * (v.transpose() * G * v + u.transpose() * A.inv() * u)[0, 0]
        )
        require(D > 0)
        curvature = 4 * I ** (R(5) / 2) / ((2 * R(D)).sqrt() + R(94) / 1953) ** 3
        require(curvature > R(m) / 1000, (i, s, curvature))
        checks.append(curvature.str(8))
    print("Row", i, "curvature", *checks, flush=True)


def primitive(t):
    # Double primitive, zero initial data and affine after the last band.
    total = a = Q(0)
    for end, m, _ in BANDS:
        b = Q(end, 100)
        total += Q(m, 2000) * (max(Q(0), t - a) ** 2 - max(Q(0), t - b) ** 2)
        a = b
    return total


@lru_cache(None)
def source(i):
    ell, beta, lip, cap, disc, X, Y = stein.source(i)
    verify(i)
    W = [y - primitive(x) for x, y in zip(X, Y, strict=True)]
    hull = []
    for j in range(len(X)):
        while len(hull) > 1:
            a, b = hull[-2:]
            if (W[j] - W[b]) * (X[b] - X[a]) > (W[b] - W[a]) * (X[j] - X[b]):
                break
            hull.pop()
        hull.append(j)
    # Interpolate the corrected caps, add back the primitive, then take
    # short chords. Any increasing subsequence including both ends works.
    xx, yy = [], []
    for a, b in zip(hull, hull[1:]):
        n = max(1, int((100 * (X[b] - X[a])).ceil())) if X[a] < 1 else 1
        for h in range(n):
            t = Q(h, n)
            x = X[a] + t * (X[b] - X[a])
            xx.append(x)
            yy.append(W[a] + t * (W[b] - W[a]) + primitive(x))
    return ell, beta, lip, cap, disc, xx + [X[-1]], yy + [Y[-1]]


if __name__ == "__main__":
    for i in [2, 3]:
        source(i)
