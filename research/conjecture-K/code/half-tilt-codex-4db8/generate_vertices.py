"""Generate untrusted grid and Schur proposals for the exact Lean checker.

Agent-ID: codex-4db8, task #1245.
Run OPENBLAS_NUM_THREADS=1 python3 -B generate_vertices.py ROW OUTPUT_DIR
with ROW equal to 0, 1 or 2. Requires NumPy and SciPy. These floating-point
proposals may depend on the host's numerical libraries. The authoritative
data are the committed Lean arrays. Use verify_vertices.py, verify_vertex_grid.py
and the Lean checker for arithmetic evidence independent of the optimizer.

The first edge of each band is supplied by the small-amplitude comparison.
Elsewhere we interpolate two vertex planes horizontally and the resulting
bounds vertically. Only the quadratic allowance costs anything in the
vertical interpolation. Bernstein controls determine the available price
at each vertex shared by adjacent rectangles.
"""

import math
import re
import sys
from fractions import Fraction as Q
from functools import lru_cache as memo
from pathlib import Path
import numpy as np
from scipy.special import erf, roots_legendre
from scipy.linalg import block_diag
from scipy.optimize import minimize

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from verify_panels import profile_data, SOURCES as HEAD

SRC = HERE / "PanelData.lean"
if not SRC.is_file():
    SRC = HEAD / "HalfTiltSectorPanelData.lean"
rows = [tuple(map(float, p)) for p in profile_data]


@memo(None)
def matrix(row):
    _, _, _, a, b, c, u, v, y, z = rows[row]
    A = np.array([[a, 0], [b, c]])
    B = np.array([[u, 0, 0], [v, y, 0], [0, 0, z]])
    return block_diag(A, A * np.array([[1, -1], [-1, 1]]), B, B)


def psym(A):
    B = 0.5 * (A + A.transpose(0, 2, 1))
    return (B + B.transpose(1, 0, 2) + B.transpose(2, 1, 0)) / 3


def evalfield(w, row, r, t):
    aa, bb, rho, *_ = rows[row]
    z = -r * np.exp(1j * t)
    u = r * r
    X = w + z * (aa + bb * u)
    f = u - 0.5
    g = z * z / np.sqrt(2)
    E = np.array([f, g + rho / 2, f * 1j, (g - rho / 2) * 1j])
    O = np.array([z, z * (u - 2) / np.sqrt(2), z.conj()])
    F = matrix(row) @ np.concatenate((E, O, O * 1j))
    return X, F


def cap(t):
    return 0.356 + t * (1.351 + t * (0.95 + 0.417 * t))


def make(w, s, row, params, cells, aff=0, mode=0):
    rl, rh, jl, jh = cells
    aa, bb, *_ = rows[row]

    def L(r):
        return r * (aa + bb * r * r)

    alpha, beta, discount, adapt, shift, x = params
    lo = L(rl)
    hi = L(rh)
    lh = np.maximum(np.abs(w - lo), np.abs(w - hi)) ** 2 + 2 * w * hi * (1 - np.cos(jh))
    h2 = s * s * cap(rh * rh)
    X, F = evalfield(w, row, (rl + rh) / 2, (jl + jh) / 2)
    r = abs(X)
    h = s * s * cap(((rl + rh) / 2) ** 2)
    Y0 = s * (x * F[0] + np.sqrt(1 - x * x) * F[1])
    y = abs(X + Y0)
    c = (Y0 * X.conj()).real
    T2 = lh * h2
    g = np.minimum(beta / (r * r + discount * h), 0.89 / np.sqrt(T2))
    m = (1 - adapt) * np.sqrt(r * r + alpha * h) + adapt * y * (1 - g * c)
    c0 = c * shift
    K = g**4 / ((1 - T2 * g * g) * (1 - g * c0) ** 2)
    A = 1 + K * T2 * c0 * c0
    B = g * A - 2 * K * T2 * c0
    C = g * B + K * (T2 - c0 * c0)
    D = g * C + 2 * c0 * K
    slope = aff * (1 - adapt) / np.sqrt(r * r + alpha * h) + aff * adapt * (
        (1 - g * c) / np.maximum(y, 1e-8)
    )
    slope = np.minimum(slope / (2 * m * m), 0.6 / (m * np.maximum(lh - r * r, 1e-12)))
    qlo = 1 / m - slope * (lh - r * r)
    return m, g, A, B, C, D, slope, qlo, r * r


@memo(None)
def reference(w, row=0, n=58):
    aa, bb, rho, *_ = rows[row]
    x, W = roots_legendre(n)
    y = (x[:, None] + 1) * 3
    theta = (x[None, :] + 1) * (np.pi / 4)
    c = aa + bb * y * y
    t = w * np.cos(theta)
    r = t / c
    for i in range(10):
        r -= (r * (c + bb * r * r) - t) / (c + 3 * bb * r * r)
    er = erf(r)
    ex = np.exp(-r * r)
    sp = np.sqrt(np.pi)
    U = t * er + ex * (c + bb * (1 + r * r)) / sp
    V1 = y * y * er - r * ex / sp
    V2 = (rho / 2 + (0.5 - y * y) / np.sqrt(2)) * er - r * ex / (sp * np.sqrt(2))
    d = 3 * np.pi / sp * (W[:, None] * W[None, :]) * np.exp(-y * y)
    A0 = matrix(row)[:2, :2]
    return (U * d).sum(), A0 @ np.array([(f * d * np.cos(theta)).sum() for f in (V1, V2)])


def build(w, s, params, row=0, nr=96, na=32, n=2, aff=0, mode=0, cells=None):
    assert cells is not None
    rl, rh, jl, jh = cells
    m, g, A, B, C, D, b, qlo, U0 = make(w, s, row, params, cells, aff, mode)
    GQ, QW = roots_legendre(n)
    # Accumulate coefficient matrices as polynomials in delta_w and s.
    data = []
    for i, di in zip(GQ, QW):
        for j, dj in zip(GQ, QW):
            rr = (rh + rl + i * (rh - rl)) / 2
            t = (jh + jl + j * (jh - jl)) / 2
            X, F = evalfield(w, row, rr, t)
            r = abs(X)
            U = r * r
            q = 1 / m - b * (U - U0)
            lam = 2 * m - m * m * q + (1 - m * q) ** 2 / qlo
            W = rr * np.exp(-rr * rr) * (rh - rl) * (jh - jl) * di * dj / (2 * np.pi)
            Z = F * (X.conj() / r)
            lhs = Z.real
            rhs = Z.imag
            f = F.real
            c = lhs * r
            p = s * c
            # (1-g*p) Q + Lambda(A+B p+C p^2+D p^3)
            K = np.array([W @ (A * lam + U * q), W @ (2 * X.real * q), W @ q])
            lin = np.array(
                [
                    p[:2] @ (W * (B * lam - g * U * q)),
                    p[:2] @ (-2 * W * X.real * g * q),
                    p[:2] @ (-W * g * q),
                    c[:2] @ (2 * W * q),
                    f[:2] @ (2 * W * q),
                ]
            )
            out = [K, lin]
            for I in [slice(4), slice(4, 10)]:
                ar = lhs[I]
                br = rhs[I]
                J = p[I]

                def mat(a, b, v):
                    return (a * (W * v)) @ b.T

                def cube(x, y, z, v):
                    return np.einsum("in,jn,kn,n->ijk", x, y, z, v * W, optimize=True)

                M = np.stack(
                    [
                        mat(J, J, lam * C),
                        mat(J, c[I], -2 * g * q),
                        mat(J, f[I], -2 * g * q),
                        mat(ar, ar, q) + mat(br, br, q),
                    ]
                )
                C0 = cube(p[:4], J, J, lam * D)
                C2 = cube(p[:4], ar, ar, -g * q) + cube(p[:4], br, br, -g * q)
                if I.start == 4:
                    C0 *= 3
                    C2 += 2 * (cube(lhs[:4], J, ar, -g * q) + cube(rhs[:4], J, br, -g * q))
                    C2 = (C2 + C2.transpose(0, 2, 1)) / 2
                else:
                    C2 = (C2 + C2.transpose(1, 0, 2) + C2.transpose(2, 1, 0)) / 3
                sym = np.r_[np.ones(M.shape[1] // 2), -np.ones(M.shape[1] // 2)]
                M = (M + M.transpose(0, 2, 1)) * 0.25 * (1 + np.outer(sym, sym))
                CC = np.stack([C0, C2]) * 0.5 * (1 + np.einsum("i,j,k->ijk", [1, 1, -1, -1], sym, sym))
                out.extend([M, CC])
            data.append(out)
    k, l, m, c, n, d = [sum(a[j] for a in data) for j in range(6)]

    def matrices(dw, r, ss):
        ref, lin = reference(w + dw, row)
        k0 = (np.array([1, dw, dw * dw]) @ k - ref) / ss
        v = np.r_[(np.array([1, dw, dw * dw, r, r * dw]) @ l - r * lin) / ss, 0, 0]
        out = []
        for X, Y in [(m, c), (n, d)]:
            I = np.eye(X.shape[1])
            P = np.tensordot([1, r, r * dw, ss], X, axes=1) / ss + k0 * I
            Q = Y[0] / ss + Y[1] + v[:, None, None] * I
            out.append((P, Q))
        return out

    return matrices


T = [
    tuple(map(float, p.split(",")))
    for p in re.findall(
        "⟨([^⟨⟩]+)⟩", SRC.read_text().split("Array Template := #[", 1)[1].split("]", 1)[0]
    )
]
bits = 28
PS = 1 << 36
HS = 1 << bits


@memo(None)
def grid(kr, ka):
    pieces = []
    for lo, hi, k in [
        (0, 0.375, 0),
        (0.375, 0.75, 0),
        (0.75, 2.25, 0),
        (2.25, 3, 1),
        (3, 3.75, 2),
        (3.75, 4.5, 3),
        (4.5, 6, 4),
    ]:
        nr = 2 ** max(4 if lo < 0.75 else 3, kr - k)
        na = 2 ** max(1, ka - k - (hi == 0.375))
        i, a = np.meshgrid(np.arange(round(nr * lo / 6), round(nr * hi / 6)), np.arange(na))
        pieces.append(
            np.stack((i * 6 / nr, (i + 1) * 6 / nr, a * np.pi / na, (a + 1) * np.pi / na)).reshape(4, -1)
        )
    return np.concatenate(pieces, axis=1)


def masks(n):
    k, i, j = np.indices((4, n, n))
    return ((k // 2 + i // (n // 2) + j // (n // 2)) % 2 == 0) & ((i < j) | (n == 4))


def shifted(C, H):
    return C + H - (psym(H) if len(C[0]) == 4 else H.transpose(0, 2, 1))


def solve(M, C, s, full=True):
    n = len(M)
    mask = masks(n)

    def test(p):
        u = p[0]
        H = np.zeros_like(C)
        if full:
            H[mask] = p[1:]
        Q = shifted(C, H).reshape(-1, n)
        R = Q.T @ Q
        E, U = np.linalg.eigh(M + R / (2 * u))
        T = 0.00005
        a = np.exp((E - E[-1]) / T)
        value = E[-1] + u / 2 + T * np.log(a.sum())
        W = (U * (a / a.sum())) @ U.T
        D = (Q @ W / u).reshape(C.shape)
        return (
            value,
            np.r_[0.5 - (R * W).sum() / (2 * u * u), shifted(0 * C, D)[mask] if full else np.empty(0)],
        )

    p = np.zeros(1 + int(mask.sum()) * full)
    p[0] = 0.12
    opt = minimize(
        test,
        p,
        method="L-BFGS-B",
        jac=True,
        bounds=[(0.0001, 2)] + [(None, None)] * (len(p) - 1),
        options={"maxiter": 55},
    )
    ticks = HS * s * s
    r = np.rint(opt.x * ticks).astype(np.int64)
    H = np.zeros_like(C)
    if full:
        H[mask] = r[1:] / ticks
    u = r[0] / ticks
    HH = shifted(C, H).reshape(-1, n)
    e = np.linalg.eigvalsh(M + HH.T @ HH / (2 * u))[-1] + u / 2
    return float(e), int(r[0]), r[1:].tolist()


def fmt(L):
    return "[" + ",".join(map(str, L)) + "]"


def witness(w, s, kr, ka, t, row=0, n=3, slack=0.0005, limit=None):
    W, S = map(float, (w, s))
    cells = grid(kr, ka)
    f = build(W, S, T[t], row, n=n, cells=cells)
    data = f(0, S, S * S)
    simple = [solve(M, C, S, False) for M, C in data]
    if limit is None or max(e[0] for e in simple) + slack > limit:
        best = [min(solve(M, C, S), sm) for sm, (M, C) in zip(simple, data)]
    else:
        best = simple
    score = max(e[0] for e in best)
    target = score + slack
    if limit is not None and target <= limit:
        target = min(limit, target + 0.001)
    e, o = [sm if sm[0] + slack <= target else b for sm, b in zip(simple, best)]
    u, v = reference(W, row)
    p = math.ceil(PS * (u + target * S * S))
    q, r = (round(PS * S * x) for x in v)

    def qfmt(z):
        return str(Q(str(z)))

    fields = [qfmt(w), qfmt(s), kr, ka, t, p, q, r, e[1], fmt(e[2]), o[1], fmt(o[2])]
    return "⟨" + ",".join(map(str, fields)) + "⟩", score, len(cells[0]), [p, q, r], (e, o)


from numpy.polynomial import polynomial as poly

PANEL = (HEAD / "HalfTiltODEPanels.lean").read_text()
fits = (
    np.array(
        [list(map(int, p.split(","))) for p in re.findall(r"fitted \[([\d,\s\-]+)\]", PANEL)], float
    ).reshape(3, 15, 3, 7)
    / 2.0**72
)
ends = [Q(k, 32) for k in [0, 5, 10, 15, 20, 30, 40, 50, 60, 80]] + [Q("2.6")]
# amplitudes x 1000, starting at .05 without a vertex
levels = [
    [56, 71, 90, 113, 139, 170, 204, 245, 301, 378, 492, 674, 963, 1500, 2500, 4800],
    [58, 75, 97, 125, 158, 199, 245, 303, 376, 477, 627, 831, 1136, 1700, 2750, 4800],
    [62, 84, 112, 146, 184, 227, 269, 308, 355, 417, 494, 590, 714, 892, 1170, 1660, 2570, 4800],
    [63, 91, 125, 164, 203, 246, 290, 332, 375, 425, 482, 555, 650, 778, 970, 1275, 1780, 2760, 4800],
    [
        63,
        90,
        124,
        159,
        195,
        226,
        254,
        279,
        303,
        327,
        353,
        381,
        411,
        447,
        492,
        559,
        656,
        810,
        1040,
        1420,
        2100,
        3370,
        4800,
    ],
    [62, 86, 114, 148, 183, 216, 248, 281, 318, 361, 416, 496, 610, 778, 1020, 1390, 2050, 3260, 4800],
    [62, 89, 125, 175, 243, 334, 470, 663, 936, 1320, 1910, 3000, 4800],
    [68, 104, 161, 250, 391, 601, 904, 1330, 2050, 3200, 4800],
    [74, 123, 203, 340, 560, 911, 1450, 2300, 3700, 4800],
    [81, 138, 237, 405, 699, 1180, 1990, 3400, 4800],
]
budget = [
    [0.010, 0.010, 0.009, 0.014, 0.025, 0.04],
    [0.016, 0.016, 0.012, 0.013, 0.022, 0.04],
    [0.031, 0.025, 0.009, 0.009, 0.014, 0.04],
    [0.040, 0.028, 0.011, 0.007, 0.008, 0.03],
    [0.037, 0.020, 0.006, 0.0028, 0.006, 0.034],
    [0.033, 0.018, 0.010, 0.006, 0.017, 0.05],
    [0.040, 0.037, 0.035, 0.038, 0.045, 0.065],
    [0.065, 0.062, 0.060, 0.060, 0.060, 0.070],
    [0.098, 0.094, 0.084, 0.085, 0.085, 0.085],
    [0.105, 0.104, 0.104, 0.11, 0.11, 0.11],
]


@memo(None)
def fit(row, idx):
    u, v, r = fits[row, idx]
    A = matrix(row)[:2, :2]
    return np.vstack([u, A @ np.stack((v, r))])


@memo(None)
def transform(row, idx, l, h):
    # Bernstein controls of (mass, 1st direction, 2nd direction)
    f = fit(row, idx)
    T = []
    for k in range(7):
        T.append(
            [
                poly.polyval(float(l), poly.polyder(p, k)) * float(h - l) ** k / math.factorial(k)
                for p in f
            ]
        )
    B = np.array([[math.comb(i, k) / math.comb(6, k) for k in range(7)] for i in range(7)])
    V = B @ np.array(T)
    # Actual reference planes as used in witness generation, including fit knot discrepancies.
    L = np.r_[reference(float(l), row)[0], reference(float(l), row)[1]]
    R = np.r_[reference(float(h), row)[0], reference(float(h), row)[1]]
    return np.linspace(L, R, 7) - V


@memo(None)
def charge(row, idx, l, h, s):
    e = transform(row, idx, l, h)
    return float(np.max(e[:, 0] + float(s) * np.abs(e[:, 1:]).sum(axis=1)) / float(s * s))


def makegrid(row, first=0, last=10):
    limits = {}
    bands = []
    for i in range(first, last):
        l, h = ends[i : i + 2]
        c = Q(".05")
        strips = []
        for dd in levels[i]:
            d = Q(dd, 1000)
            vertical = (d - c) ** 2
            firstrow = c == Q(".05")
            if not firstrow:
                vertical /= 4
            amp = [d] if firstrow else [c, d]
            factor = budget[i][np.searchsorted([0.09, 0.16, 0.25, 0.415, 0.65], float(c))]
            n = 1
            while True:
                nodes = [l + (h - l) * j / n for j in range(n + 1)]
                E = {(u, v, s): charge(row, i, u, v, s) for u, v in zip(nodes, nodes[1:]) for s in amp}
                if max(E.values()) < factor:
                    break
                if n >= 64:
                    raise RuntimeError(i, c, d, n)
                n *= 2
            for (u, v, s), ch in E.items():
                lim = 0.999 - ch - float(vertical / (s * s)) - 0.00015
                for w in [u, v]:
                    limits[w, s] = min(limits.get((w, s), 1), lim)
            strips.append((d, [(u, d if firstrow else c, d) for u in nodes]))
            c = d
        bands.append((i, l, h, strips))
    return limits, bands


def select(w, s):
    if s >= 1.55:
        return [13, 12, 11, 14, 7]
    if s > 0.92:
        return [12, 11, 7, 9, 16, 13]
    if w < 0.04:
        return [15, 1, 20, 0]
    if w < 0.25:
        return [20, 15, 16, 17, 1]
    if w < 0.38:
        return [16, 20, 2, 17, 8, 7]
    if w < 0.57:
        return (
            [16, 2, 20, 17, 1]
            if s < 0.20
            else [2, 16, 8, 7, 17, 20] if s < 0.41 else [7, 2, 9, 5, 16, 6]
        )
    if w < 0.68:
        return (
            [16, 2, 3, 17, 7, 1]
            if s < 0.24
            else ([2, 3, 8, 7, 6, 9] if s < 0.34 else [7, 9, 5, 6, 4, 3])
        )
    if w < 0.95:
        if s < 0.18:
            return [2, 3, 16, 17, 18]
        if s < 0.28:
            return [3, 2, 18, 7, 6]
        if s < 0.34:
            return [7, 3, 6, 9, 4, 18]
        if s < 0.415:
            return [6, 9, 4, 7, 5, 18]
        return [5, 9, 6, 7, 10, 11]
    if w < 1.10:
        return [3, 19, 18, 2, 7] if s < 0.18 else [18, 6, 3, 7, 9, 5, 19]
    return [19, 18, 3, 2, 7, 6, 11]


def meshes(w, s, limit):
    # Estimated near-cost-minimizing candidate exponents.
    if s < 0.075:
        k = 8
    elif s < 0.135:
        k = 8 if w < 0.2 else 7
    elif s < 0.28:
        k = 7
    elif s < 0.5:
        k = 7 if 0.54 < w < 1.1 else 6
    elif s < 0.87:
        k = 6
    else:
        k = 5
    k -= int(w > 1.55) + int(w > 2.2)
    k = max(k, 5)
    a = max(2, k - 2 - (3 if w < 0.05 else 2 if w < 0.15 else 1 if w < 0.39 else 0))
    return list(
        dict.fromkeys(
            [
                (k, a),
                (k - 1, a - 1),
                (k - 1, a),
                (k, a - 1),
                (k, a + 1),
                (k + 1, a),
                (k + 1, a + 1),
                (k + 1, a + 2),
                (k + 2, a + 1),
            ]
        )
    )


def trial(row, w, s, limit, detail=False):
    W, S = map(float, (w, s))
    candidates = select(W, S)
    meshlist = meshes(W, S, limit)
    cache = {}

    def cost(kr, ka, j):
        if (kr, ka, j) not in cache:
            n = 2 if kr >= 6 and ka >= 3 else 3
            f = build(W, S, T[j], row, n=n, cells=grid(kr, ka))
            data = f(0, S, S * S)
            score = max(solve(M, C, S)[0] for M, C in data)
            cache[kr, ka, j] = score
        return cache[kr, ka, j]

    k, a = meshlist[0]
    best = 10
    for j in candidates:
        v = cost(k, a, j)
        if v < best:
            best = v
            idx = j
        if best <= limit - 0.001:
            break
    if best > limit - 0.001 and best < limit + 0.007:
        for j in range(len(T)):
            if j in candidates:
                continue
            v = cost(k, a, j)
            if v < best:
                best = v
                idx = j
            if best <= limit - 0.001:
                break
    if best < limit - 0.001:
        if best < limit - 0.005:
            for kr, ka in meshlist[1:4]:
                v = cost(kr, ka, idx)
                if v < limit - 0.001:
                    k, a, best = kr, ka, v
                    break
    else:
        for kr, ka in meshlist[4:]:
            if kr > 9 or ka > 7:
                continue
            v = cost(kr, ka, idx)
            if v < best:
                best = v
                k, a = kr, ka
            if best < limit - 0.001:
                break
            if kr >= 8 and ka >= 6 and best > limit + 0.004:
                break
    if detail:
        print(
            round(W, 4), round(S, 4), round(limit, 5), round(best, 5), k, a, idx, len(cache), flush=True
        )
    return (k, a, idx, best, grid(k, a).shape[1], len(cache))


NS = "Grothe.LowerAnalytic.HalfTilt.Sector.Panel.Vertex"
PRE = "Grothe.LowerAnalytic.HalfTiltSectorPanel"
HEADER = (
    "-- Agent-ID: codex-4db8, task #1245. Generated by generate_vertices.py.\n"
    "-- All numerical proposals are validated independently by the Lean checker.\n\n"
    "set_option warningAsError true\n\nnamespace " + NS + "\n\n"
)


def gen(row, path):
    limits, bands = makegrid(row)
    idx = {}
    prefix = ["six", "seven", "peak"][row]
    vertices = []
    files = []
    blocks = []
    total = 0
    for (w, s), lim in limits.items():
        k, a, t, score, num, c = trial(row, w, s, lim)
        n = 3 if a >= 4 else 4 if a >= 3 else 6
        data, x, num, *_ = witness(w, s, k, a, t, row, n=n, limit=lim)
        if x > lim - 0.00055:
            for j in select(float(w), float(s)):
                other, y, nn, *_ = witness(w, s, k, a, j, row, n=n, limit=lim)
                if y < x:
                    data, x, num = other, y, nn
                if x <= lim - 0.00055:
                    break
        if x > lim - 0.00055:
            raise RuntimeError((row, w, s, lim, x, k, a, t))
        idx[w, s] = len(idx)
        total += num
        vertices.append(data)
    for start in range(0, len(vertices), 128):
        name = prefix.title() + "Data" + f"{start//128:02d}"
        files.append(name)
        chunks = []
        content = "import " + PRE + "Data\n\n" + HEADER
        for i in range(start, min(start + 128, len(vertices)), 16):
            v = prefix + "V" + f"{i//16:03d}"
            chunks.append(v)
            content += (
                "def " + v + " : Array Data := #[\n  " + ",\n  ".join(vertices[i : i + 16]) + "]\n\n"
            )
        block = prefix + "Block" + f"{start//128:02d}"
        blocks.append(block)
        content += "def " + block + " : Array Data :=\n  " + " ++\n  ".join(chunks) + "\n\n"
        (path / (PRE.split(".")[-1] + name + ".lean")).write_text(content + "end " + NS + "\n")
    content = (
        "import " + PRE + "Grid\n" + "\n".join("import " + PRE + f for f in files) + "\n\n" + HEADER
    )
    content += "def " + prefix + "Data : Array Data :=\n  " + " ++\n  ".join(blocks) + "\n\n"
    content += "def " + prefix + "Bands : List Band := [\n"
    for i, l, h, strips in bands:
        content += f"  ⟨{i},{l},{h},[\n"
        for j, (d, L) in enumerate(strips):
            ids = ",".join(f"({idx[w,c]},{idx[w,d]})" for w, c, d in L)
            content += (
                f"    ⟨{d},[{ids}]⟩"
                + ("," if j < len(strips) - 1 else "]⟩" + ("," if i < 9 else "]"))
                + "\n"
            )
    content += "end " + NS + "\n"
    (path / (PRE.split(".")[-1] + prefix.title() + "Data.lean")).write_text(content)
    print("Vertices", len(idx), "leaves", total)


if __name__ == "__main__":
    gen(int(sys.argv[1]), Path(sys.argv[2]))
