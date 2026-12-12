# research/higher-degree/code/two-bounds-codex-0ee5/search.py
"""Optional SOCP search for exact Stein tests. Pass a new output file as the sole argument."""

import numpy as np
import stein, sys, json, multiprocessing as mp
import clarabel as cl
import scipy.sparse as sp


def optimize(i, s, xlo, xhi, n=1, prnt=False, zmax=50.0):
    _, _, lip, _, _, grid, values = stein.source(i)

    def number(v):
        return int(v.p) / int(v.q)

    X, Y = [np.array(list(map(number, nums))) for nums in [grid, values]]
    smax = number(lip)
    V = np.unique(
        np.r_[
            np.arange(0, 3.01, 0.16 / n),
            np.arange(3, 5.51, 0.35 / n),
            np.arange(5.5, 9.1, 0.9 / n),
        ]
    )
    x = np.unique(
        np.r_[
            X / s,
            V,
            np.arange(0, 4, 0.025 / n),
            np.arange(4, 8, 0.1 / n),
            np.arange(8, 15, 0.3 / n),
            np.arange(15, zmax, 0.8 / n),
            80,
            140,
            200,
        ]
    )
    y = np.interp(x * s, X, Y) + smax * np.maximum(0, x * s - X[-1])
    u = V**2
    r = x * x
    Z = np.eye(len(V))
    I = np.c_[Z[:, 0] * 0, np.cumsum((Z[:, 1:] + Z[:, :-1]) * np.diff(u) / 2, axis=1)]
    j = np.searchsorted(u, r, "right") - 1
    d = r - u[j]
    dx = np.r_[np.diff(u), 1][j]
    phi = Z[j] + (Z[np.minimum(j + 1, len(u) - 1)] - Z[j]) * (d / dx)[:, None]
    F = I.T[j] + (phi + Z[j]) * d[:, None] / 2
    gap = phi - F / np.maximum(r, 1e-14)[:, None]
    gap[0] = 0
    M = np.c_[x * 0 + 1, x, r, r**2, r**3]

    sc = 1 / (1 + r * r / 40)
    ys = (y - Y[0] - (Y[10] - Y[0]) / X[10] ** 2 * s * s * r) * 1e3
    size = len(V) + 7

    def price(v):
        return np.r_[
            1,
            0.886226926,
            1,
            2 + v * v,
            6 + 9 * v * v + 40.45313 * v**3,
            v * v / 3,
            np.zeros(len(V)),
            -1,
        ]

    eye = np.eye(size)
    H = np.array([-price(xlo), -price(xhi), eye[1], eye[4], eye[5]])
    # A rotated second-order cone represents the quadratic-over-linear term.
    C = np.zeros((len(x), 4, size))
    C[:, 0, :5] = M
    C[:, 0, 6:-1] = -2 * (F - phi)
    C[:, 1, :] = C[:, 0, :]
    C[:, 0, 5] = 1 / sc
    C[:, 1, 5] = -1 / sc
    C[:, 2, 6:-1] = 2 * phi / np.sqrt(sc[:, None])
    C[:, 3, 6:-1] = np.sqrt(8) * gap / np.sqrt(sc[:, None])
    h = np.c_[-ys, -ys, x * 0, x * 0]
    A = -np.vstack([H, (C * sc[:, None, None]).reshape(-1, size)])
    b = np.r_[np.zeros(len(H)), (h * sc[:, None]).ravel()]
    cones = [cl.NonnegativeConeT(len(H))] + [cl.SecondOrderConeT(4) for _ in x]
    settings = cl.DefaultSettings()
    settings.verbose = prnt
    settings.max_iter = 200
    settings.tol_gap_abs = 1e-8
    settings.tol_gap_rel = 1e-9
    settings.tol_feas = 1e-9
    sol = cl.DefaultSolver(
        sp.csc_matrix((size, size)), eye[-1], sp.csc_matrix(A), b, cones, settings
    ).solve()
    if str(sol.status) not in ("Solved", "AlmostSolved"):
        print("!", end="")
    p = np.array(sol.x) / 1000
    p[0] += Y[0]
    p[2] += (Y[10] - Y[0]) / X[10] ** 2 * s * s
    return p[-1] + Y[0] + (Y[10] - Y[0]) / X[10] ** 2 * s * s, p[:5], p[5], V, p[6:-1]


def job(pair):
    i, si = pair
    s = si / 1000
    tests = []
    out = []

    intervals = [0, 180, 320, 460, 620, 850, 1200, 1900, 3000, 5000, 7750]
    for x, y in zip(intervals, intervals[1:]):
        p, c, d, V, f = optimize(i, s, x / 1000, y / 1000, n=1.5)
        c[1] = max(c[1], 0)
        c[4] = max(c[4], 0)
        rec = {
            "cell": [x, y],
            "poly": [round(float(t) * stein.SCALE) for t in np.r_[c, d]],
            "knots": [round(float(t) * 10**6) for t in V],
            "values": [round(float(t) * stein.SCALE) for t in f],
        }
        val = stein.validate(i, stein.Q(si, 1000), rec, generate=True)
        tests.append(rec)
        out.append(int(val.p) / int(val.q))
    print(i, si, max(out), flush=True)
    return {"row": i, "sigma": si, "tests": tests}


if __name__ == "__main__":
    with mp.get_context("fork").Pool(5) as pool:
        result = pool.map(
            job,
            [(3, s) for s in [140, 190, 220, 245, 275, 310, 345]]
            + [
                (4, s)
                for s in [
                    205,
                    220,
                    235,
                    245,
                    255,
                    265,
                    275,
                    285,
                    295,
                    310,
                    325,
                    340,
                    355,
                    370,
                ]
            ],
        )
    with open(sys.argv[1], "x") as out:
        json.dump(result, out)
