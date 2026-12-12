"""Smoothed elliptic lift and joint mass bound. Agent-ID: codex-4db8 (#1289)."""

from fractions import Fraction as Q
from pathlib import Path
from math import isqrt, hypot
import importlib.util
from flint import arb as R, ctx

ctx.prec = 128
src = (
    Path(__file__).resolve().parents[1]
    / "cubic-carrier-ellipse-codex-a7c4"
    / "verify_polygon.py"
)
spec = importlib.util.spec_from_file_location("polygon", src)
p = importlib.util.module_from_spec(spec)
spec.loader.exec_module(p)
need = p.require
M = p.M
eta = 1364 * M // 10000
a = Q(88, 100)
ell = Q(376, 1000)
d = Q(136, 1000)
gamma = Q(1637, 1000)
lam = Q(98, 100)
alpha = Q(4, 5) + gamma * lam / 2
beta = Q(404, 1000)
c = Q(14, 1000)
ZDEN = 50
N = 128


def ceil_div(x, y):
    return -(-x // y)


def small(x):
    return x.numerator // x.denominator


def scale(x):
    need((x * M).denominator == 1, "integer scale")
    return int(x * M)


def rat(x):
    return R(x.numerator) / x.denominator


def edges():
    x, y = Q(1), Q(0)
    for i in range(1, N + 1):
        t = Q(i, N)
        u, v = (1 - t * t) / (1 + t * t), 2 * t / (1 + t * t)
        dx, dy = x - u, v - y
        s0 = small(M * M * d * d * (dx * dx + dy * dy))
        s1 = small(
            M * M * (ell / ZDEN) ** 2 * (a * a * dx * dx + (1 - a * a) * dy * dy)
        )
        need(dx >= 0 and dy >= 0 and s0 > 0 and s1 >= 0, "polygon")
        yield p.floor_scaled(dx), p.floor_scaled(dy), s0, s1
        x, y = u, v
    need(x == 0 and y == 1, "quadrant")


def both(i, pol, tab, mesh):
    specs = [(x, y, isqrt(g + i * i * h)) for x, y, g, h in pol]
    n = 4 * p.Z_DEN
    for j in mesh:
        A = B = 0
        for dx, dy, s in specs:
            x = j * dx // 100
            y = j * dy // 100
            h = (2 * p.Z_DEN * x + s) // (2 * s)
            k = (2 * p.Z_DEN * y + s) // (2 * s)
            u, v = tab[h] if h <= n else (M, 0)
            A += x * u + s * v
            u, v = tab[k] if k <= n else (M, 0)
            B += y * u + s * v
        yield A // M, B // M


def trial(C, D, L):
    # Floating point only proposes positive multipliers r and k.
    lo, hi = 0, C + D
    for _ in range(18):
        r = (lo + hi) / 2
        delta = (C * C - D * D) / (2 * r) - eta
        a = C * D / (2 * r)
        k = max(1, L, a * a / hypot(delta, 2 * a))
        b = a * a / k
        y = min(1.0, max(0.0, 0.5 + delta / (2 * b)))
        if r * r > D * D + (C * C - D * D) * y + 4 * r * b * y * (1 - y):
            hi = r
        else:
            lo = r
    return max(1, round(r)), max(1, L, round(k))


def charge(C, D, P, F):
    # P (parallel) and F (perpendicular) include the multiplier gamma.
    L = F - P
    if C == 0:
        return D - min(P, F)
    if D == 0:
        q = C - eta if C >= 2 * eta else ceil_div(C * C, 4 * eta)
        return q - min(P, F)
    r, k = trial(C, D, L)
    need(r > 0 and k >= max(L, 1), "dual")
    # The affine and concave terms multiply y and y(1-y), both nonnegative.
    delta = ceil_div(C * C - D * D, 2 * r) - eta
    b = ceil_div((C * D) ** 2, 4 * r * r * k)
    q = 0 if delta <= -b else delta if delta >= b else ceil_div((delta + b) ** 2, 4 * b)
    return ceil_div(r * r + D * D, 2 * r) + k + q - F


def vertices(i, pol, tab, mesh):
    z = Q(i, ZDEN)
    D = scale((beta + c * (z * z - 2)) * z)
    need(D >= 0, "visible multiplier")
    vals = []
    # Downward rounding of both supports is safe before subtracting them.
    for j, (A, B) in zip(mesh, both(i, pol, tab, mesh), strict=True):
        C = scale(alpha * Q(j, 100))
        vals.append(charge(C, D, small(gamma * A), small(gamma * B)))
    # For R>=8 use gamma*F >= gamma*R and complete the square in |h|.
    tail = (
        (alpha - gamma) * 8
        - Q(eta, M)
        + Q(D, M) ** 2 / (2 * (8 * alpha - 2 * Q(eta, M)))
    )
    need(len(vals) == 801, "complete R grid")
    return max(max(vals), -small(-M * tail))


def main():
    need(R(25) / 8 < R.pi() < R(355) / 113, "pi bounds")
    target = R(1000) / 1403 - R(3) / 100000
    low = R(eta) / M + (1 - R(eta) / M) / 16 + (R(4) / 5 - R(eta) / M) * R.pi() / 4
    need(low < R(711566) / 10**6 < target, "small t")
    need(
        Q(eta, M) == Q(341, 2500)
        and alpha == Q(4, 5) + gamma * lam / 2
        and gamma > 0
        and lam > 0,
        "prices",
    )
    need(ZDEN == 50 and N == 128 and d > 0 and 0 < a < 1, "grid")
    print("Bessel through .25", low.str(13))
    mesh = range(801)
    tab = p.normal_support()
    pol = list(edges())
    need(len(tab) == 4 * p.Z_DEN + 1 and len(pol) == N, "tables")
    need(alpha < gamma and 8 * alpha > 2 * Q(eta, M) and beta >= 2 * c >= 0, "tail")
    need(a * a >= Q(1, 2), "smaller variance on the second axis")
    curvature = (R.pi() / 8).sqrt()
    widths = rat(gamma * (Q(1, 10000) + (ell / ZDEN) ** 2) / 8)
    err = R(0)
    prev = vertices(0, pol, tab, mesh)
    integral = R(0)
    for i in range(1, 4 * ZDEN + 1):
        nxt = vertices(i, pol, tab, mesh)
        x, y = R(i - 1) / ZDEN, R(i) / ZDEN
        avg = (y.erf() - x.erf()) * R.pi().sqrt() * ZDEN / 2
        a0, b0 = (-x * x).exp() - avg, avg - (-y * y).exp()
        need(a0 > 0 and b0 > 0, "positive hats")
        integral += (a0 * prev + b0 * nxt) / M
        # For this strip, both projection variances are at least v.
        v = rat(d * d) + rat(ell * ell * (1 - a * a)) * x * x
        err += (a0 + b0) * widths * curvature / v.sqrt()
        prev = nxt
        if i % 50 == 0:
            print("through", i // ZDEN, integral.str(9), flush=True)
    # On Z>=4 use D=(beta-2c)Z+cZ^3 <= ((beta-2c)Z^2+cZ^4)/4.
    tail = rat(((beta - 2 * c) * 17 + c * (16**2 + 32 + 2)) / 4) * R(-16).exp()
    value = (
        integral
        + err
        + tail
        + R(eta) / M
        + rat(gamma / 2) * (R.pi() / 4 / rat(lam) + rat(lam * (ell**2 + 2 * d * d)))
        + rat(c * c / (2 * Q(9364, 10000)))
    )
    print("error", err.str(13), "tail", tail.str(7))
    for t, cap in [(Q(1, 4), 679190), (Q(4316, 10000), 712718)]:
        v = value + rat(Q(8636, 10000) * t * t - beta * t)
        print(t, v.str(13))
        need(v < R(cap) / 10**6 < target, "bound")


if __name__ == "__main__":
    main()
