#!/usr/bin/env python3
"""Numerical stress tests for the 0.7350 XY proof. Requires NumPy and SciPy.
These tests use direct diagonalization and small-graph dynamic programming.
They approximate the SDP and continuous angular moments on positive-degree
graphs. The finite sampler's error budget is checked separately in verify.py.
"""
from functools import lru_cache
import numpy as np
from scipy.linalg import eigh
from scipy.optimize import minimize
from scipy.special import hyp2f1
from verify import Refined as R, abs_scale

alpha, abs_scale = float(R.alpha), float(abs_scale)
c, L, gamma, target = map(float, (R.c, R.L, R.gamma, R.target))
h0, t0, t1 = map(float, (R.h0, R.t0, R.t1))
delta, theta, rho, prob = map(float, (R.delta, R.theta, R.rho, R.prob))
loss, boost = np.array(R.loss, dtype=float), np.array(R.boost, dtype=float)
rng = np.random.default_rng(20261213)


def optimum(n, edges):
    # I - XX - YY on distinct endpoints swaps opposite bits with amplitude -2.
    # Work in the bit-count blocks and retain a normalized maximizing vector.
    energy = -np.inf
    for k in range(n // 2 + 1):
        strings = [s for s in range(1 << n) if bin(s).count('1') == k]
        idx = {s: i for i, s in enumerate(strings)}
        H = np.eye(len(strings))
        for i, j, w in edges:
            for a, s in enumerate(strings):
                b = s ^ (1 << i) ^ (1 << j)
                if b in idx:
                    H[a, idx[b]] -= 2 * w
        vals, vecs = eigh(H)
        if vals[-1] > energy:
            energy = vals[-1]
            psi = np.zeros(1 << n)
            psi[strings] = vecs[:, -1]
    inds = np.arange(1 << n)
    G = np.eye(n)
    z = np.zeros((n, n))
    for i in range(n):
        for j in range(i):
            opp = ((inds >> i) ^ (inds >> j)) & 1
            G[i, j] = G[j, i] = np.dot(psi * opp, psi[inds ^ (1 << i) ^ (1 << j)])
            z[i, j] = z[j, i] = np.dot(psi**2, 2 * opp - 1)
    return energy, G, z


def vector_solution(W):
    n = len(W)

    def func(U):
        V = U.reshape(n, n)
        lengths = np.linalg.norm(V, axis=1, keepdims=True)
        V = V / lengths
        grad = W @ V
        row = np.sum(V * grad, axis=1, keepdims=True)
        return row.sum() / 2, ((grad - V * row) / lengths).ravel()

    best = None
    for _ in range(4):
        res = minimize(func, rng.normal(size=n * n), jac=True, method="BFGS",
                       options={"gtol": 1.e-11, "maxiter": 1200})
        V = res.x.reshape(n, n)
        V = V / np.linalg.norm(V, axis=1, keepdims=True)
        T = -(V @ V.T)
        y = (W * T).sum(axis=1)
        S = W + np.diag(y)
        gap = max(0., -np.linalg.eigvalsh(S)[0]) * n / 2
        if best is None or gap < best[0]:
            best = (gap, T, y, S)
        if gap < 1.e-8:
            break
    return best


def matching(W):
    @lru_cache(None)
    def m(vertices):
        if not vertices:
            return 0., ()
        i, rest = vertices[0], vertices[1:]
        best, edges = m(rest)
        for k, j in enumerate(rest):
            if W[i, j] > 0:
                value, pairs = m(rest[:k] + rest[k + 1:])
                if W[i, j] + value > best:
                    best, edges = W[i, j] + value, ((i, j),) + pairs
        return best, edges

    return m(tuple(range(len(W))))


def check(W):
    n = len(W)
    W = W / (W.sum() / 2)
    d = W.sum(axis=1)
    I, J_idx = np.where(np.triu(W) > 0)
    w = W[I, J_idx]
    dot = lambda x: float(np.dot(w, x))
    e, G, z = optimum(n, list(zip(I.tolist(), J_idx.tolist(), w)))
    x = -G[I, J_idx]
    s = -(W * G).sum(axis=1) / d
    gap, T, Y, S = vector_solution(W)
    y = Y / d
    tier = 1 + 2 * matching(W)[0]
    t = np.clip(T[I, J_idx], -1, 1)
    F = np.pi / 4 * t * hyp2f1(.5, .5, 2, t * t)
    prod = 1 + dot(F)
    # Compute bids in ascending order. argmax selects the first maximizer.
    q, qp = w / d[I], w / d[J_idx]

    def unit_cost(s_vec, u):
        return alpha * (1 + u) - 1 + s_vec * (1 - u) / 4

    poly = (1 + t * t / 3 + 4 / 45 * t**4 + 64 / 1575 * t**6
            + 256 / 11025 * t**8 + 16384 / 1091475 * t**10)
    fee = (unit_cost(loss[:, None], y[I]) / q
           + unit_cost(loss[:, None], y[J_idx]) / qp
           - 2 * unit_cost(loss[:, None], t))
    bids = boost[:, None] * (abs_scale * poly) - loss[:, None] * fee
    k = bids.argmax(axis=0)
    potential = bids[k, np.arange(len(w))]
    attenuation, gain = loss[k], boost[k]
    scores = np.zeros_like(W)
    scores[I, J_idx] = w * potential
    profit, pairs = matching(scores)
    chosen = np.zeros_like(W)
    for i, j in pairs:
        chosen[i, j] = 1
    selected = chosen[I, J_idx]
    local = np.bincount(np.r_[I, J_idx], weights=np.tile(selected * attenuation, 2), minlength=n)
    a, b = local[I] - selected * attenuation, local[J_idx] - selected * attenuation
    polarization = (1 - a) * (1 - b)
    # First six positive terms of the absolute cosine series.
    absolute = (2 / np.pi) * poly
    fixed_lb = 1 + dot(polarization * F + selected * gain * absolute)
    r, p = dot(t), dot(x)
    # Clip only the baseline. The physical energy still uses the full F,
    # which can be strictly larger than t on negatively correlated edges.
    clipped = np.minimum(F, t)
    excess = 1 + clipped - alpha * (1 + t)
    signed_slack = (a * unit_cost(a, t) + b * unit_cost(b, t)
                    + (1 - theta) * excess - clipped + polarization * F)
    signed_parts = ((delta - a) * (delta - b) * excess
                    + a * b * (delta * (alpha - .5) * (1 + t) - theta * excess)
                    + delta * (a - b)**2 * (1 - t) / 4
                    + delta * polarization * (F - clipped))
    baseline = alpha * (1 + r) + theta * dot(excess)

    # The clock and reweighted singlet estimates apply to the same profit.
    zz = z[I, J_idx]
    race = w / (d[I] + d[J_idx] - w)
    singlet = np.maximum(0, (2 * x + zz - 1) / 2)
    clock_lb, singlet_lb = dot(potential * race), dot(potential * singlet)
    enhanced = baseline + (1 - rho) * clock_lb + rho * singlet_lb

    # Check the ZZ Schur dual, covariance estimate and edge balance on the actual top state.
    tau = t0 + t1 * y
    zz_cost = (h0 * y + tau)**2 + h0**2 * y
    zeta = 0.5 * h0**2 + h0 * tau / (1 + y)
    gram = np.diag(W @ G @ W) / d**2
    variance = 2 * gram + 2 * (W**2 * z).sum(axis=1) / d**2 - 4 * s**2
    P_vec = (1 - c) * alpha * (1 + y)**2 - zz_cost - gamma * (1 + y) - L * y
    B_vec = (2 * gamma - 2 * c) * (1 + y) - L * (1 - y)
    K_vec = np.maximum(.25, B_vec**2 / (4 * P_vec) - L)
    center = B_vec / (2 * (L + K_vec))

    def covariance(i, u):
        return (1 - zz**2) * variance[i] - 4 * (s[i] * zz - u * x)**2

    def balance(i, u):
        return K_vec[i] / (1 + y[i]) * (2 * u * zz - 4 * (center[i] * zz - u * x)**2)

    debt = balance(I, q) + balance(J_idx, qp)
    paid = (4 * c * np.abs(zz) + 4 * (zeta[I] + zeta[J_idx]) * zz
            + 4 * (1 - c) * (theta * excess + potential * ((1 - rho) * race + rho * singlet)))

    # The dyadic coin has a 24-bit cutoff. Include the two moment tolerances.
    ideal = (1 - c) * fixed_lb + c * tier
    finite = (1 - prob) * (fixed_lb - 2.e-7) + prob * tier
    checks = {
        "energy": 1.e-9 - abs(e - (1 + 2 * p)),
        "Gram matrix": np.linalg.eigvalsh(G)[0],
        "local Gram": (gram - s * s).min(),
        "dual range": min(y.min(), 1 - y.max()),
        "SDP comparison": r - p,
        "Bell bound": (zz - 2 * x + 1).min(),
        "singlet matching": tier - dot(2 * x + np.abs(zz)),
        "ZZ Schur": float(np.sum(d * zz_cost / (1 + y)) / 2.0 - dot((zeta[I] + zeta[J_idx]) * zz)),
        "variance": variance.min(),
        "Schur": 2 * (r - p) - np.sum(np.diag(S @ G @ S) / (Y + d)),
        "dual minor": (y[I] * y[J_idx] - q * qp).min(),
        "first endpoint": (1 - y[I]**2 - 2 * q * (1 - y[I] * t)).min(),
        "second endpoint": (1 - y[J_idx]**2 - 2 * qp * (1 - y[J_idx] * t)).min(),
        "vertex cap": L - K_vec.max(),
        "first covariance": covariance(I, q).min(),
        "second covariance": covariance(J_idx, qp).min(),
        "edge balance": (paid - debt).min(),
        "loss cap": delta - local.max(),
        "clipped surplus": excess.min(),
        "clipped cap": ((1 - alpha) * (1 + t) - excess).min(),
        "signed loss": signed_slack.min(),
        "signed identity": -np.max(np.abs(delta * signed_slack - signed_parts)),
        "zero bid": potential.min(),
        "clock profit": profit - clock_lb,
        "singlet profit": profit - singlet_lb,
        "fixed matching": fixed_lb - baseline - profit,
        "ideal comparison": (1 - c) * enhanced + c * tier - gamma * e,
        "dyadic comparison": finite - target * e,
    }
    failed = {key: val for key, val in checks.items() if not np.isfinite(val) or val < -1.e-5}
    if not np.isfinite(gap) or gap > 1.e-5 or failed:
        raise ValueError((gap, failed, W))
    strengths = set(k[selected > 0])
    return max(fixed_lb, tier) / e, ideal / e, finite / e, gap, fixed_lb - prod, strengths


def graphs():
    for n in range(2, 9):
        for name, edges in [
            ("clique", [(i, j) for i in range(n) for j in range(i)]),
            ("star", [(0, j) for j in range(1, n)]),
            ("cycle", [(i, (i + 1) % n) for i in range(n)]),
            ("complete bipartite", [(i, j) for i in range(n // 2) for j in range(n // 2, n)])]:
            W = np.zeros((n, n))
            for i, j in edges:
                W[i, j] = W[j, i] = 1
            yield f"{name} {n}", W
        for trial in range(10):
            W = np.zeros((n, n))
            for i in range(1, n):
                W[i, rng.integers(i)] = rng.integers(1, 21)
            for i in range(1, n):
                for j in range(i):
                    if rng.random() < .38:
                        W[i, j] = rng.integers(1, 21)
            yield f"random n={n} instance={trial}", W + W.T


if __name__ == "__main__":
    results = [(name, *check(W)) for name, W in graphs()]
    mixed = sum(len(r[6]) > 1 for r in results)
    if not mixed:
        raise ValueError("No matching used distinct strengths")
    strengths = set().union(*(r[6] for r in results))
    print(f"PASS {len(results)} graphs ({mixed} mixed matchings, {len(strengths)} strengths)")
    for col, name in [(1, 'better candidate'), (2, 'ideal mixture'), (3, 'dyadic mixture')]:
        row = min(results, key=lambda r: r[col])
        print(f"lowest {name} ratio {row[col]:.9f} on {row[0]}")
    print(f"positive fixed-matching gains over the planar candidate on {sum(r[5] > 1.e-8 for r in results)} graphs")
    print(f"maximum numerical SDP gap {max(r[4] for r in results):.2e}")
