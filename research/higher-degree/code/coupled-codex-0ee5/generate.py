# research/higher-degree/code/coupled-codex-0ee5/generate.py
"""Numerical search for the witnesses of #1363, codex-0ee5.

Run with an unused output directory. Only verify.py certifies the result.
The initial rows, knots and warm starts come from public repository inputs.
"""

from pathlib import Path
import sys
import os

os.environ["OPENBLAS_NUM_THREADS"] = "1"
import json
from multiprocessing import get_context
from types import SimpleNamespace
import numpy as np
from flint import fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify as v
import curvature
import search
import radial_game
from scipy.special import roots_legendre
from scipy.optimize import minimize

stein = v.g.stein

# Use the SOCP search on corrected chords in place of the old polygon.

mesh = [
    0,
    80,
    140,
    180,
    220,
    260,
    320,
    400,
    460,
    620,
    850,
    1200,
    1900,
    3000,
    5000,
    7750,
]


def propose(key):
    # The SOCP code calls only source() on the row module. Keep this
    # replacement local to the search workers. The verifier runs independently.
    search.stein = SimpleNamespace(source=curvature.source)
    i, n = key
    parts = []
    for a, b in zip(mesh, mesh[1:]):
        _, coefficients, price, radii, ordinates = search.optimize(
            i, n / 1000, a / 1000, b / 1000, n=2.25
        )
        coefficients[[1, 4]] = np.maximum(0, coefficients[[1, 4]])
        part = dict(
            cell=[a, b],
            poly=[round(float(t) * stein.SCALE) for t in np.r_[coefficients, price]],
            knots=[round(float(t) * 10**6) for t in radii],
            values=[round(float(t) * stein.SCALE) for t in ordinates],
        )
        stein.validate(i, Q(n, 1000), part, generate=True, row_source=curvature.source)
        parts.append([part["poly"], part["values"]])
    print("Searched row", i, n, flush=True)
    return n, parts, part["knots"]


def fibres(pool, folder):
    for i, lo, hi in [(2, 430, 510), (3, 455, 525)]:
        path = folder / f"fibre-{i}.json"
        rows = pool.map(propose, [(i, n) for n in range(lo, hi + 1, 5)])
        knots = rows[0][2]
        assert all(r[2] == knots for r in rows)
        path.write_text(
            json.dumps(dict(knots=knots, data={n: values for n, values, _ in rows}))
        )


# Sparse row weights, two radial profiles, and analytic gradients of (10).
# Arrays with one extra trailing dimension store the coefficients of
# linear forms in the decision vector (row weights, d,N,tau,L,B, ordinates).
original = json.loads((radial_game.HERE / "radial_game.json").read_text())
eps, eta, w, H, C, h0, h2 = map(
    float,
    (
        v.eps,
        v.eta,
        v.w,
        v.H,
        v.C,
        v.prism.cover.h0,
        v.prism.cover.h2,
    ),
)
tc = 0.69
rt2 = np.sqrt(2)
# radial quadrature on each of the 16 segments
knots = np.r_[np.arange(13) * 0.2, 2.8, 3.3, 4.0, 5.0]
kn = len(knots)
a, g = roots_legendre(11)
left = np.repeat(knots[:-1], len(a))
dz = np.repeat(np.diff(knots), len(a))
s0 = np.tile((1 + a) * 0.5, kn - 1)
r = left + s0 * dz
g = dz * r * np.exp(-r * r) * np.tile(g, kn - 1)
hat = np.zeros((len(g), kn))
it = np.arange(len(g))
hat[it, it // len(a)] = 1 - s0
hat[it, it // len(a) + 1] = s0
T = r * r
f1 = r * (T - 2)
f2 = r * (T * T - 6 * T + 6) / np.sqrt(12)
z = T - 1
l2 = (T * T - 4 * T + 2) / 2
one = r**0
MM = []
rng = []


def gram(data, signs):
    a = np.array(data)
    lin = np.outer(np.ones(len(a)), np.ones(len(a)))
    ix, iy = (
        (lin, lin * 0)
        if signs == "x"
        else (
            (lin * 0, lin)
            if signs == "y"
            else (0.5 * lin, np.outer(signs, signs) * 0.5)
        )
    )
    c = (a[:, None, :] * a[None, :, :] * g).reshape(len(a) ** 2, -1)
    rng.append((len(a), len(MM), len(MM) + len(c)))
    MM.extend(np.concatenate([ix.reshape(-1, 1) * c, iy.reshape(-1, 1) * c], axis=1))


gram([one, z, T / rt2], [1, 1, -1])
gram([r, f1 / rt2], "y")
gram([r, f1 / rt2], "x")
gram([r, f1 / rt2, r**3 / np.sqrt(6)], [1, 1, -1])
gram([f1 / rt2, r, f2], "y")
gram([z, T / rt2, one, l2, T * (T - 3) / np.sqrt(6)], [1, -1, 1, 1, -1])
MM = np.array(MM)


def diag(v, seq):
    m = len(seq)
    a = np.zeros((m, m, len(v)))
    for j, b in enumerate(seq):
        a[j, j] = b
    return a


def eig(matrix, grad):
    l, x = np.linalg.eigh(matrix)
    y = x[:, 0]
    return np.r_[l[0], np.outer(y, y).ravel() @ grad.reshape(y.size**2, -1)]


def objective(rows, t, u, inode, node, mode):
    ci, cr, cd, cl, cv, fee = map(
        float, v.projection.weights(Q(round(t * 10**6), 10**6), mode)
    )
    e = 0.7564 + 0.0436 * w
    j = eta * w
    v0, G, b0, c2, a5, aa = node
    dd = np.array([0.065846, 0.037758]) * eps * v0
    bb = 0.007 if inode == 3 else 0
    n = len(rows)
    eye = np.eye(n + kn + 5)
    cp_, N_, tau_, L_, B_ = eye[n : n + 5]
    Lr, Br, bl, bi, bj, bm, bk, bn, y0, y1, y2, cost, rr, rs, rt = rows.T @ eye[:n]
    A = eye[:n].sum(0)
    e0 = -eps * N_
    j0 = -eta * N_
    jh = j0 - bb * N_
    m = jh - C * A
    pp = -N_ - A
    h = e0 - H * A - aa * N_
    dmat = np.array([[bl, bi, bj], [bi, bm, bk], [bj, bk, bn]])

    Sproj = np.outer([1, -rt2, 0, 0, 0], [1, -rt2, 0, 0, 0]) * cl
    odd = np.array([[rr - A * H, rs], [rs, rt]])
    reversed_odd = np.array([[rt - A * H, rs], [rs, rr + A]])
    T1 = diag(A, [cp_ * ci - h, j0]) + odd
    T2 = diag(A, [cp_ * cr - h, j0]) + odd
    T3 = diag(A, [cp_ * cd - h, j0, j0])
    T4 = diag(A, [cp_ * cv - h, pp, j0])
    T4[:2, :2] += reversed_odd
    T5 = diag(A, [-e0 + aa * N_, -e0 + aa * N_, -N_, j0, j0]) + Sproj[:, :, None] * cp_
    perm = [1, 2, 0]
    T5[:3, :3] += dmat[perm][:, perm, :]
    R0 = dmat + diag(A, [cp_ - e0 + H * A, j0 * 0, j0 * 0])
    terms = [R0, T1, T2, T3, T4, T5]
    fixed = [
        np.diag(d)
        for d in [
            [-e, j, j],
            [-e, j],
            [-e, j],
            [-e, j, j],
            [-e, 1, j],
            [-e, -e, 1, j, j],
        ]
    ]
    price0 = j + (1 - j) * t * t
    D = 2 * eta * h0 * (tc - t) + 2 * bb * a5 / eta
    D1 = -2 * eta * h2 / eps
    C0 = (
        G
        + 2 * bb * (a5 / eta) ** 2
        - tc**2
        + 2 * b0 * (tc - t)
        + eps * (u - v0) ** 2
        - dd @ dd / eta
    )
    # aa N u^2 is canceled by h term on U
    lin = (
        jh * (1 - t * t)
        + cost
        - 2 * t * Lr
        + A * H * u * u
        + cp_ * (np.pi / 4 - t * t + 2 * fee * t)
        - L_ * t
        - 2 * y0 * u
        + N_ * C0
    )
    Y = np.array([y1, y2]) + dd[:, None] * N_
    cache = None

    def fun(a):
        nonlocal cache
        if cache is not None and np.array_equal(a, cache[0]):
            return cache[1]
        _, N, tau, L, B = a[n : n + 5]
        curve = a[n + 5 :]
        D0 = N * (D + D1 * tau)
        gD = N_ * (D + D1 * tau) + N * D1 * tau_
        F = r * L + f1 * B + f2 * D0
        y = hat @ curve
        x = y + F**2 / (4 * y)
        gx = np.zeros((len(y), len(a)))
        gy = np.zeros_like(gx)
        gy[:, n + 5 :] = hat
        gx[:, n + 5 :] = (1 - (F / (2 * y)) ** 2)[:, None] * hat
        gx[:, n + 3] = r * F / (2 * y)
        gx[:, n + 4] = f1 * F / (2 * y)
        gx[:, n + 1 : n + 3] = np.outer(f2 * F / (2 * y), gD[n + 1 : n + 3])
        mass = j + m @ a
        inv = 1 / np.maximum(np.r_[x + mass, y + mass], 1e-6)
        M = MM @ inv
        grad = MM @ (-(inv**2)[:, None] * (np.vstack([gx, gy]) + m))
        res = [np.r_[mass, m], np.r_[1 + pp @ a, pp]]
        # d(G^-1) = -G^-1 dG G^-1. Differentiate the least eigenvalue
        # in a minimizing eigenvector for each reduced matrix.
        for i, (l, q0, q1) in enumerate(rng):
            G0 = np.linalg.inv(M[q0:q1].reshape(l, l))
            g1 = G0 + fixed[i] + terms[i] @ a
            dg = terms[i] - (np.kron(G0, G0) @ grad[q0:q1]).reshape(l, l, -1)
            if i == 0:
                r0 = g1
                dr0 = dg
                res.append(eig(g1[1:, 1:], dg[1:, 1:]))
            else:
                res.append(eig(g1, dg))
        # At the maximizer do not differentiate X in the objective.
        X = -np.linalg.solve(r0[1:, 1:], Y @ a + r0[1:, 0] * u)
        Z = np.r_[u, X]
        den = e + j - (eps + eta + bb) * N
        b = 2 * Br @ a + B + rt2 * N * tau
        gp = (
            lin
            + g @ gx
            + N_ * (tau * tau - 2 * tau * c2) / eps
            + tau_ * N * 2 * (tau - c2) / eps
            - gD * a5 / eta
        )
        gp += (2 * Br + B_ + rt2 * (N_ * tau + N * tau_)) * b / den - (e0 + jh) * (
            b / den
        ) ** 2 * 0.5
        gp -= np.outer(Z, Z).ravel() @ dr0.reshape(9, -1) + 2 * X @ Y
        value = (
            price0
            + lin @ a
            + g @ x
            + N * (tau * tau - 2 * tau * c2) / eps
            - D0 * a5 / eta
            + b * b / (2 * den)
            - Z @ r0 @ Z
            - 2 * X @ Y @ a
        )
        val = np.vstack([np.r_[value, gp], res])
        cache = (a.copy(), val)
        return val

    return fun


def optimize(t, u, index, nodes, rows, mode):
    # Choose only nearby scales for the fibre terms. Warm start at
    # a radial solution from Radial section 6 on the same side of the peak.
    keys = [
        key for key in rows if abs(key[1] - 810 * u) < 95 and (key[0] > 1 or t < 0.58)
    ]
    if len(keys) < 2:
        keys = [key for key in rows if abs(key[1] - 810 * u) < 160]
    seed = 9 if t < 0.56 else 12 if u > 0.43 else 4
    _, old, params = original[seed]
    n = len(keys)
    initial = np.r_[np.zeros(n), np.array(params[1:]) / 1e8]
    for i, m, a in old:
        best = np.argmin([abs(h - i) * 200 + abs(k - m) for h, k in keys])
        initial[best] += a / 1e8
    evaluate = objective(
        np.array([rows[key] for key in keys]),
        t,
        u,
        index,
        np.array(nodes[index], dtype=float),
        mode,
    )
    bounds = (
        [(0, 0.99)] * n
        + [(0, 0.6), (0, w - 0.0001), (0, 0.2), (0, 0.9), (-0.1, 0.4)]
        + [(0.00025, 7)] * kn
    )
    margin = 4e-5 if v.w == Q(3, 5) else 2e-6
    result = minimize(
        lambda a: 10 * evaluate(a)[0, 0],
        initial,
        jac=lambda a: 10 * evaluate(a)[0, 1:],
        constraints={
            "type": "ineq",
            "fun": lambda a: evaluate(a)[1:, 0] - margin,
            "jac": lambda a: evaluate(a)[1:, 1:],
        },
        method="SLSQP",
        bounds=bounds,
        options={"ftol": 2e-11, "maxiter": 110},
    )
    a = result.x
    return [
        int(round(t * 1e6)),
        [
            [i, m, int(round(x * 1e8))]
            for (i, m), x in zip(keys, a[:n], strict=True)
            if x > 5e-9
        ],
        [index] + np.rint(a[n:] * 1e8).astype(int).tolist(),
    ]


def cost(polys, t, u):
    start, a, b, c, d, h = polys
    return a + t * (b + c * t) + u * (d + h * u) + np.maximum(start - t, 0) * 5


def locate(forms):
    # Find uncovered points numerically. A final exact subdivision is mandatory.
    polys = np.array(forms, dtype=float)
    t = np.arange(0.44, 0.691, 0.002)[:, None]
    u = np.arange(0.0, 0.801, 0.002)[None, :]
    gap = np.ones((len(t), u.size))
    for poly in polys:
        gap = np.minimum(gap, cost(poly, t, u))
    gap[t * t + u * u > np.pi / 4] = 0

    def loss(z):
        return -min(
            np.min(cost(polys.T, *z)), 0.8 - 20 * max(0, z @ z - np.pi / 4)
        ) + 5 * max(0, z[0] - 0.69, 0.44 - z[0], -z[1])

    candidates = []
    for _ in range(5):
        row, col = np.unravel_index(gap.argmax(), gap.shape)
        a, b = t[row, 0], u[0, col]
        simplex = np.array([[a, b], [a - 0.002, b], [a, b + 0.002]])
        result = minimize(
            loss,
            [a, b],
            method="Nelder-Mead",
            options={"initial_simplex": simplex, "xatol": 3e-7},
        )
        candidates.append((-result.fun, *result.x))
        gap[(t - a) ** 2 + (u - b) ** 2 < 0.009**2] = 0
    return max(candidates)


def band(args):
    i, table, nodes = args
    rows = {
        (h, m): list(map(float, (*v.g.gate(h, Q(m, 1000)), price, *v.odd(h))))
        for (h, m), price in table.items()
    }
    plan = []
    forms = list(v.single_rows(table))
    for iteration in range(80):
        val, t, u = locate(forms)
        if val < float(v.cap) - 1e-6:
            try:
                count, price = v.cover(forms)
                print(
                    "Band",
                    i,
                    "trials",
                    len(plan),
                    "rectangles",
                    count,
                    "worst",
                    v.prism.show(price),
                    flush=True,
                )
                return plan
            except ArithmeticError as error:
                _, x, y, _ = error.args[0]
                t, u = float(x), float(y)
        t = np.clip(round(t, 6), 0.440001, 0.689999)
        u = max(0.002, u)
        choices = []
        for mode in v.projection.MODES:
            for index in ([3, 1] if len(nodes) == 4 else [1, 2]):
                item = optimize(t, u, index, nodes, rows, mode)
                if mode is not None:
                    item.append(mode)
                try:
                    with v.ctx.workprec(160):
                        form = v.trial(item, table, nodes)
                except ArithmeticError:
                    continue
                choices.append((cost(np.array(form, dtype=float), t, u), item, form))
            if choices and min(x[0] for x in choices) < float(v.cap):
                break
        if not choices:
            raise ArithmeticError(("no trial", i, iteration, t, u))
        price, item, form = min(choices)
        if price >= float(v.cap):
            raise ArithmeticError(
                ("insufficient improvement", i, iteration, t, u, price)
            )
        forms.append(form)
        plan.append(item)
    raise ArithmeticError(("search exhausted", i))


def radial(folder):
    tables = v.prices(folder)
    inputs = list(zip(range(len(tables)), tables, v.nodes_by_band(), strict=True))
    with get_context("fork").Pool(6) as pool:
        plans = pool.map(band, inputs)
    (folder / "radial.json").write_text(json.dumps(plans))


def generate(folder):
    folder.mkdir()
    with get_context("fork").Pool(5) as pool:
        fibres(pool, folder)
    radial(folder)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("Pass a new local directory for the numerical proposals")
    generate(Path(sys.argv[1]))
