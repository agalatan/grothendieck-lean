#!/usr/bin/env python3
"""Numerical stress tests for the 0.745 XY proof. Requires NumPy and SciPy.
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
c0 = float(R.c0)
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
    return energy, *correlations(n, psi)


def correlations(n, psi):
    inds = np.arange(1 << n)
    G = np.eye(n)
    z = np.zeros((n, n))
    for i in range(n):
        for j in range(i):
            opp = ((inds >> i) ^ (inds >> j)) & 1
            G[i, j] = G[j, i] = np.vdot(psi * opp, psi[inds ^ (1 << i) ^ (1 << j)]).real
            z[i, j] = z[j, i] = np.dot(np.abs(psi)**2, 2 * opp - 1)
    return G, z


def check_pairs():
    """Contract all three complex blocks directly, including both square roots."""
    phi = np.linspace(-np.pi, np.pi, 137)
    z, w = np.exp(1j*phi), np.exp(-2j*phi)
    x = -(z.conj()*w).real
    s = np.where(x < 0, -1, 1)
    u = np.asarray(list(R.indices))[:, None] / 1000
    retention = 1 - loss[:, None]
    for b in (u, u/2, 0*u):
        p = np.minimum(1, retention * (1+b*b)/(1-b*b))
        lo = np.sqrt(p/(4*(1+b*b))) * (1-s*b)
        hi = np.sqrt(p/(4*(1+b*b))) * (1+s*b)
        for root in (np.sqrt(z*w), -np.sqrt(z*w)):
            r = np.sqrt((1-p)/2) * root
            A, B, C, D = lo, hi*w+r, hi*z-r, lo*z*w
            close = lambda a, b: np.testing.assert_allclose(a, b, atol=6.e-15, rtol=0)
            close(sum(np.abs(v)**2 for v in (A, B, C, D)), 1)
            close(A*C + B.conj()*D, retention*z/2)
            close(A*B + C.conj()*D, retention*w/2)
            close(-4*(B.conj()*C).real, x+p*2*b/(1+b*b)*abs(x)+(1-p)*(2-x))
    print("PASS complex pair amplitudes, both square roots and all three choices")


def check_triangle():
    # A particular top eigenvector of the equal triangle realizes x = z = 1/3
    # on every edge, independently of the eigensolver's basis choices.
    psi = np.zeros(8, dtype=complex)
    psi[[1, 2, 4]] = np.exp(2j * np.pi * np.arange(3) / 3) / np.sqrt(3)
    G, z = correlations(3, psi)
    i, j = np.triu_indices(3, 1)
    np.testing.assert_allclose(-G[i, j], 1 / 3, rtol=0, atol=1.e-14)
    np.testing.assert_allclose(z[i, j], 1 / 3, rtol=0, atol=1.e-14)
    energy, _, _ = optimum(3, [(a, b, 1 / 3) for a, b in zip(i, j)])
    np.testing.assert_allclose(energy, 5 / 3, rtol=0, atol=1.e-14)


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
    bids = boost[:, None] * (abs_scale * poly + .7 * loss[:, None] * (1 - t**2)) - loss[:, None] * fee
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
    fixed_lb = 1 + dot(polarization * F + selected * gain * (absolute + .7 * attenuation * (1 - t**2)))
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

    # Tilt only the auxiliary rates, leaving the optimized profit unchanged.
    zz = z[I, J_idx]
    rates = w * (100 - 89 * t)
    row_rates = np.bincount(np.r_[I, J_idx], weights=np.tile(rates, 2), minlength=n)
    share = rates / np.maximum(row_rates[I], row_rates[J_idx])
    tilt = np.minimum(q / (100 - 89 * y[I]), qp / (100 - 89 * y[J_idx])) * (100 - 89 * t)
    cut = share * (1 + zz) / 2
    singlet = np.maximum(0, (2 * x + zz - 1) / 2)
    cut_lb, singlet_lb = dot(potential * cut), dot(potential * singlet)
    enhanced = baseline + (1 - rho) * cut_lb + rho * singlet_lb

    # Evaluate the retained vertex remainder on the actual maximizing state.
    gram = np.diag(W @ G @ W) / d**2
    variance = 2 * gram + 2 * (W**2 * z).sum(axis=1) / d**2 - 4 * s**2
    P_vec = (1 - c) * alpha * (1 + y)**2 - (gamma - c + c0) * (1 + y) - L * y
    B_vec = (2 * gamma - 2 * c0) * (1 + y) - L * (1 - y)
    center = B_vec / (4 * L)
    credit = 2 * (P_vec - B_vec**2 / (8 * L)) / (1 + y)

    def covariance(i, u):
        return (1 - zz**2) * variance[i] - 4 * (s[i] * zz - u * x)**2

    reserve = variance / 4 + (s - center)**2
    scale = 4 * L / (1 + y)
    triplet = (1 + zz - 2 * x) / 4

    def projected(i, u):
        # Maximize the supporting plane in TripletTest.Project first over
        # 0 ≤ l < 1 and then over κ. Write A = center*z - q*x, H = triplet.
        # After the first step the bound is A² − (κ−A)² plus the square of
        # the positive part of √H |q+center−κ| − (1−q)√(1−z)/2.
        # For H = 1 the state has x = −1, z = 1 and the improvement is zero.
        A = center[i] * zz - u * x
        gain = (np.sqrt(np.maximum(0, triplet)) * np.abs(u + center[i] - A)
                - (1 - u) * np.sqrt(np.maximum(0, 1 - zz)) / 2)
        extra = np.divide(np.maximum(0, gain)**2, 1 - triplet,
                          out=np.zeros_like(A), where=triplet < 1)
        return A**2 + extra

    first, second = projected(I, q), projected(J_idx, qp)
    debt = scale[I] * (q * zz / 2 - first) + scale[J_idx] * (qp * zz / 2 - second)
    paid = (4 * c0 * np.abs(zz) + 8 * (c - c0) * singlet + credit[I] + credit[J_idx]
            + 4 * (1 - c) * (theta * excess + potential * ((1 - rho) * cut + rho * singlet)))
    residual = ((y - s)**2 + gram - s**2) / (1 + y)
    vertex = ((1 - c) * alpha * (1 + y) + (c - c0)
              + 2 * c0 * s + L * (residual - y + s) + L * (W**2 * z).sum(axis=1) / (d**2 * (1 + y))
              - gamma * (1 + 2 * s) - scale * reserve / 2)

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
        "singlet mass": tier - 1 - 2 * dot(singlet),
        "vertex credit": credit.min(),
        "variance": variance.min(),
        "Schur": 2 * (r - p) - np.sum(np.diag(S @ G @ S) / (Y + d)),
        "dual minor": (y[I] * y[J_idx] - q * qp).min(),
        "first endpoint": (1 - y[I]**2 - 2 * q * (1 - y[I] * t)).min(),
        "second endpoint": (1 - y[J_idx]**2 - 2 * qp * (1 - y[J_idx] * t)).min(),
        "vertex identity": -np.max(np.abs(vertex - credit / 2)),
        "first covariance": covariance(I, q).min(),
        "second covariance": covariance(J_idx, qp).min(),
        "triplet probability": min(triplet.min(), 1 - triplet.max()),
        "first triplet reserve": (reserve[I] - first).min(),
        "second triplet reserve": (reserve[J_idx] - second).min(),
        "vertex reserve": vertex.min(),
        "projected edge balance": (paid - debt).min(),
        "loss cap": delta - local.max(),
        "clipped surplus": excess.min(),
        "clipped cap": ((1 - alpha) * (1 + t) - excess).min(),
        "signed loss": signed_slack.min(),
        "signed identity": -np.max(np.abs(delta * signed_slack - signed_parts)),
        "zero bid": potential.min(),
        "tilted row sums": -np.max(np.abs(row_rates - d * (100 - 89 * y))),
        "tilted share identity": -np.max(np.abs(share - tilt)),
        "tilted cut profit": profit - cut_lb,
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
    check_pairs()
    check_triangle()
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
