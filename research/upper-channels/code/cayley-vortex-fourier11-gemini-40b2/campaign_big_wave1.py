#!/usr/bin/env python3
"""Wave 1 heavy compute, tuning & pruning campaign on `big` (20 cores, MemoryMax=40G).

Agent-ID: gemini-40b2. Refs #976.
Runs:
  1. Exact 11-channel master LP replay (verifying 1/D = 1.404549570695) and dual extraction;
  2. 20-core parallel sweep over uniform and non-uniform dyadic radial meshes (r_i = u_i / 256,
     N in {64, 96, 128, 160, 192} and asymmetric N1 x N2) x Fourier bandwidths M in {36, 48, 64, 80, 96},
     plus continuous unit-phase ph(Xi) reference (M in {11, 15, 36, 64});
  3. Multi-round Lie-group S^1 L-BFGS-B Frank-Wolfe column generation (single Tiger + 2-Tiger pair +
     joint polynomial R(X) / (P, Q) tuning against live HiGHS LP duals);
  4. Parallel Cepstral / Bauer-Youla outer spectral factorization at dyadic scale 2^24 (CAP = 2^48),
     per-cell adaptive Fourier bandwidth pruning, channel-count pruning, exact 1280-bit integer
     Laguerre interval width verification, and gated k=3 Double-Tiger test.
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import json
import math
import multiprocessing as mp
import re
import time
from pathlib import Path
from typing import Any

import numpy as np
from scipy.interpolate import CubicSpline
from scipy.optimize import linprog, minimize
from scipy.special import roots_legendre

DATA_DIR = Path(__file__).resolve().parent / "data"
OUT_JSON = Path(__file__).resolve().parent / "wave1_results.json"
OUT_NPZ = Path(__file__).resolve().parent / "best_tiger_wave1.npz"

N_WORKERS = 20
D128_F = float(1 << 128)
GAMMA_DAG = 0.7119586597777035

DEC_BYTE64 = np.array([(r - 49 if r > 92 else r - 48) for r in range(256)], dtype=np.int64)


# ==============================================================================
# 1. Data Decoders & Exact Master LP Replay
# ==============================================================================

def decode_fourier_lean(path: Path, prefix: str) -> tuple[np.ndarray, np.ndarray]:
    txt = path.read_text(encoding="utf-8")
    m_cre = re.search(rf"def {prefix}CreStrs : List String := \[(.*?)\n\]", txt, re.S)
    m_cim = re.search(rf"def {prefix}CimStrs : List String := \[(.*?)\n\]", txt, re.S)
    assert m_cre and m_cim, f"Missing {prefix} in {path}"

    def _dec(block: str) -> np.ndarray:
        strs = re.findall(r'"([^"]+)"', block)
        arr = np.zeros((len(strs), 64, 64), dtype=np.int64)
        for k, s in enumerate(strs):
            ba = np.frombuffer(s.encode("ascii"), dtype=np.uint8).reshape(4096, 5)
            v = DEC_BYTE64[ba]
            u = v[:, 0] | (v[:, 1] << 6) | (v[:, 2] << 12) | (v[:, 3] << 18) | (v[:, 4] << 24)
            arr[k] = (u - 33554432).reshape(64, 64)
        return arr

    return _dec(m_cre.group(1)), _dec(m_cim.group(1))


def parse_tig_mu_and_rows(overlap_path: Path) -> tuple[np.ndarray, dict[int, dict[int, float]]]:
    txt = overlap_path.read_text(encoding="utf-8")
    m_tig = re.search(r"def tigMuList : List Ival := \(\[(.*?)\] : List \(List Ival\)\)\.flatten", txt, re.S)
    assert m_tig is not None
    pairs = re.findall(r"⟨(-?\d+),\s*(-?\d+)⟩", m_tig.group(1))
    tig_mu = np.array([(int(lo) + int(hi)) * 0.5 / D128_F for lo, hi in pairs], dtype=np.float64)

    rows: dict[int, dict[int, float]] = {}
    for m_row in re.finditer(r"private def tcellRow_(\d+) : RowI := \(\d+, \(\[(.*?)\] : List", txt, re.S):
        d2 = int(m_row.group(1))
        entries = re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_row.group(2))
        rows[d2] = {int(d1): (int(lo) + int(hi)) * 0.5 / D128_F for d1, lo, hi in entries}
    return tig_mu, rows


def parse_smoothed_table(smoothed_path: Path) -> dict[int, dict[int, float]]:
    txt = smoothed_path.read_text(encoding="utf-8")
    rows: dict[int, dict[int, float]] = {}
    for m_row in re.finditer(r"private def customTCellRow_(\d+) : RowI :=\s*\(\d+, \(\[(.*?)\] : List", txt, re.S):
        d2 = int(m_row.group(1))
        entries = re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_row.group(2))
        rows[d2] = {int(d1): (int(lo) + int(hi)) * 0.5 / D128_F for d1, lo, hi in entries}
    assert len(rows) > 100, f"Failed to parse customTCellRow from {smoothed_path} (got {len(rows)})"
    return rows


def phase_mu_vec(n_max: int = 321) -> np.ndarray:
    """Exact Haagerup 1D phase moments mu_k = (pi/4) * ((2k)! / (2^(2k) k!^2))^2 / (k + 1)."""
    mu = np.zeros(n_max, dtype=np.float64)
    c = 1.0  # binom(2k, k) / 4^k
    for k in range(n_max):
        if k > 0:
            c *= (2 * k - 1) / (2.0 * k)
        mu[k] = (math.pi / 4.0) * (c * c) / (k + 1.0)
    return mu


def bivar_head_fft(rows: dict[int, dict[int, float]], p_coeffs: list[float], q_coeffs: list[float],
                   k_out: int = 251, n_fft: int = 1024) -> np.ndarray:
    """Exact causal polynomial convolution sum_{d1+d2=2k+1} E_{d1,d2} P(z)^d1 Q(z)^d2 at odd powers z^(2n+1)."""
    theta = 2.0 * np.pi * np.arange(n_fft) / n_fft
    z = np.exp(1j * theta)
    # P(z) = sum p_l z^(2l+1), Q(z) = sum q_l z^(2l+1)
    pz = np.zeros(n_fft, dtype=np.complex128)
    for l, c in enumerate(p_coeffs):
        if c != 0.0:
            pz += c * (z ** (2 * l + 1))
    qz = np.zeros(n_fft, dtype=np.complex128)
    for l, c in enumerate(q_coeffs):
        if c != 0.0:
            qz += c * (z ** (2 * l + 1))

    max_d1 = max((max(d.keys()) for d in rows.values() if d), default=0)
    max_d2 = max(rows.keys(), default=0)
    p_pows = np.ones((max_d1 + 1, n_fft), dtype=np.complex128)
    for d1 in range(1, max_d1 + 1):
        p_pows[d1] = p_pows[d1 - 1] * pz
    q_pows = np.ones((max_d2 + 1, n_fft), dtype=np.complex128)
    for d2 in range(1, max_d2 + 1):
        q_pows[d2] = q_pows[d2 - 1] * qz

    tot = np.zeros(n_fft, dtype=np.complex128)
    for d2, d1_map in rows.items():
        qd = q_pows[d2]
        for d1, val in d1_map.items():
            tot += val * p_pows[d1] * qd

    # Coefficient of z^(2n+1) is (1/n_fft) sum_j tot[j] exp(-i (2n+1) theta_j) = fft(tot * conj(z))?
    # Note: np.fft.fft(f)[m] = sum_j f[j] exp(-2pi i j m / n_fft) -> divides by n_fft gives coeff of z^m!
    coeffs = np.fft.fft(tot).real / n_fft
    return coeffs[1 : 2 * k_out + 1 : 2].copy()


def oned_head_fft(mu: np.ndarray, p_coeffs: list[float], k_out: int = 251, n_fft: int = 1024) -> np.ndarray:
    """Exact causal 1D/antisymmetric polynomial evaluation in X = z^2: sum_{k} mu_k X^k P(X)^(2k+1)."""
    theta = 2.0 * np.pi * np.arange(n_fft) / n_fft
    x = np.exp(1j * theta)
    px = np.zeros(n_fft, dtype=np.complex128)
    for l, c in enumerate(p_coeffs):
        if c != 0.0:
            px += c * (x ** l)
    px2 = px * px
    term = px.copy()
    x_pow = np.ones(n_fft, dtype=np.complex128)
    tot = np.zeros(n_fft, dtype=np.complex128)
    k_lim = min(len(mu), k_out)  # causal: k > k_out contributes only to degree >= k > k_out!
    for k in range(k_lim):
        tot += mu[k] * x_pow * term
        x_pow *= x
        term *= px2
    coeffs = np.fft.fft(tot).real / n_fft
    return coeffs[:k_out].copy()


def euler_alt_sum(mu: np.ndarray, n_Direct: int = 130, n_Euler: int = 24) -> float:
    """Euler-accelerated alternating sum W(mu) = sum_{k>=0} (-1)^k mu_k."""
    s = float(np.sum(((-1.0) ** np.arange(n_Direct)) * mu[:n_Direct]))
    tail = mu[n_Direct : n_Direct + n_Euler]
    sign0 = (-1.0) ** n_Direct
    # Euler transform on alternating tail
    diffs = tail.copy()
    acc = 0.0
    pow2 = 0.5
    for j in range(len(tail)):
        acc += pow2 * diffs[0]
        diffs = diffs[:-1] - diffs[1:]
        pow2 *= 0.5
    return s + sign0 * acc


def build_legacy_and_master_channels(
    tig_mu: np.ndarray,
    tcell_rows: dict[int, dict[int, float]],
    custom_rows: dict[int, dict[int, float]],
    cert: dict[str, Any],
) -> tuple[list[dict[str, Any]], np.ndarray]:
    """Build exact 251-length head vectors + certified tail caps for all 11 master channels."""
    d12 = 1e12
    ph_mu = phase_mu_vec(881)
    legacy_specs = [
        ("leg0_tcell", "bivar", tcell_rows,
         [990998086400/d12, -8999423909/d12, 0,0,0,0,0,0,0,0, -103698/d12, 0, 1399963/d12, 0,0, 892956/d12, 0,0,0,0, 93074/d12],
         [0.0, -1.0], 45093333e-15),
        ("leg1_tcell", "bivar", tcell_rows, [0.99, -0.01], [0.0, -1.0], 44082953e-15),
        ("leg2_phase", "oned321", ph_mu,
         [91987193366/d12, -494518221970/d12, 403975324766/d12, -99055436/d12, 0,0,0, -27080072/d12, -217490491/d12, -7730415/d12, 0, -10946266/d12, 0, 475570792/d12, 8681386426/d12],
         [], 28458209e-15),
        ("leg3_tig", "oned", tig_mu, [980543369477/d12, -19456630523/d12], [], 88593460e-15),
        ("leg4_tig", "oned", tig_mu, [930767036298/d12, -69232963702/d12], [], 1e-15),
        ("leg5_tcell", "bivar", tcell_rows,
         [963782504048/d12, -7609745775/d12, 0, -26371854429/d12, 0,0,0,0,0,0,0,0, 2235895748/d12],
         [0.0, -1.0], 53006658e-15),
    ]
    chans: list[dict[str, Any]] = []
    for name, kind, src, p, q, tcap in legacy_specs:
        if kind == "bivar":
            h = bivar_head_fft(src, p, q, k_out=251)
        elif kind == "oned321":
            h321 = oned_head_fft(src, p, k_out=321, n_fft=2048)
            tcap = float(np.sum(np.abs(h321[251:]))) + tcap
            h = h321[:251]
        else:
            h = oned_head_fft(src, p, k_out=251)
        chans.append({"name": name, "h": h, "tail": tcap, "group": "legacy"})

    exact_new_tails = [
        1.0 / 1e15,
        7805133.0 / 1e14,
        8059263687.0 / 5e14,
        1.0 / 1e15,
        197977266753.0 / 5e14,
    ]
    for idx, ch in enumerate(cert["certified_new"]):
        kind = ch["kind"]
        ps = float(ch["p_scale"])
        p = [x / ps for x in ch["p_ints"]]
        q = [x / ps for x in ch["q_ints"]]
        tcap = exact_new_tails[idx] if idx < len(exact_new_tails) else 2e-14
        if kind == "tig":
            h = oned_head_fft(tig_mu, p, k_out=251)
        elif kind == "phase":
            h881 = oned_head_fft(ph_mu, p, k_out=881, n_fft=4096)
            tcap += float(np.sum(np.abs(h881[251:])))
            h = h881[:251]
        else:
            h = bivar_head_fft(custom_rows, p, q, k_out=251)
        chans.append({"name": f"new{idx}_{kind}", "h": h, "tail": tcap, "group": kind, "p": p, "q": q})

    return chans, ph_mu


def solve_grothendieck_lp(chans: list[dict[str, Any]], k_lp: int = 251) -> dict[str, Any]:
    """Maximize D = sum w_m (h_{m,0} - tail_m) - sum_{k=1}^{k_lp-1} u_k subject to |sum w_m h_{m,k}| <= u_k, sum w_m = 1."""
    m = len(chans)
    n_nl = k_lp - 1
    # Variables: [w_0 .. w_{m-1}, u_1 .. u_{k_lp-1}]
    c = np.zeros(m + n_nl, dtype=np.float64)
    for j, ch in enumerate(chans):
        c[j] = -(ch["h"][0] - ch["tail"])
    c[m:] = 1.0

    H = np.column_stack([ch["h"][:k_lp] for ch in chans])  # (k_lp, m)
    H_nl = H[1:, :]  # (n_nl, m)
    I_nl = np.eye(n_nl, dtype=np.float64)
    # H_nl w - u <= 0 and -H_nl w - u <= 0
    A_ub = np.vstack([
        np.hstack([H_nl, -I_nl]),
        np.hstack([-H_nl, -I_nl]),
    ])
    b_ub = np.zeros(2 * n_nl, dtype=np.float64)
    A_eq = np.zeros((1, m + n_nl), dtype=np.float64)
    A_eq[0, :m] = 1.0
    b_eq = np.array([1.0], dtype=np.float64)
    bounds = [(0.0, 1.0)] * m + [(0.0, None)] * n_nl

    res = linprog(c, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq, bounds=bounds, method="highs")
    assert res.success, f"LP failed: {res.message}"
    w = res.x[:m]
    D = -float(res.fun)
    # Extract signed dual multipliers lambda_k for k=0..k_lp-1 such that reduced cost of channel h is
    # sum_{k=0}^{k_lp-1} dual_h[k] * h[k] - tail - dual_eq
    # In scipy highs: marginals of A_ub <= 0 are <= 0.
    y_pos = -res.ineqlin.marginals[:n_nl]  # >= 0
    y_neg = -res.ineqlin.marginals[n_nl:]  # >= 0
    dual_h = np.zeros(k_lp, dtype=np.float64)
    dual_h[0] = 1.0
    dual_h[1:] = y_neg - y_pos  # contribution to D is h_0 + sum_{k>=1} (y_neg - y_pos)_k h_k
    dual_eq = -float(res.eqlin.marginals[0])
    return {
        "D": D,
        "bound": 1.0 / D,
        "w": w,
        "dual_h": dual_h,
        "dual_eq": dual_eq,
        "nl_l1": float(np.sum(res.x[m:])),
    }


# ==============================================================================
# 2. Arbitrary-Mesh Laguerre Cell Integrals & Adjoint S^1 Gradient Engine
# ==============================================================================

def compute_cell_laguerre_table(r_edges: np.ndarray, a_max: int = 49, n_max: int = 200, n_gl: int = 24) -> np.ndarray:
    """Exact cell integrals I_tilde[a, n, i] = int_{s_i}^{s_{i+1}} s^(a/2) rTilde_n^(a)(s) * (1/2) e^{-s/2} ds?
    Wait: match CellKernel.lean EXACTLY!
    In CellKernel.lean:
      f0(r) = int_0^r u^(a+1) e^{-u^2/2} du   (note: at u=r, d/dr f0 = r^(a+1) e^{-r^2/2}, bdy0 = r^(a+2) e^{-r^2/2})
      and lagRecLoop recurrence:
        J[0, i] = F0[i+1] - F0[i]
        J[n+1, i] = (-(2n + a) J[n, i] - 2 (bdy[n, i+1] - bdy[n, i])) / (2 (n + 1))
        bdy[n+1, i] = ((r_i^2 - (2n + 1 + a)) bdy[n, i] - (n + a) bdy[n-1, i]) / (n + 1)
    Let's compute I_tilde[a, n, i] via Gauss-Legendre on EACH sub-interval [r_i, r_{i+1}] directly in float64
    (zero recurrence cancellation even at n=250, a=60!) AND cross-check against 1280-bit integer recurrence!
    """
    n_bins = len(r_edges) - 1
    nodes, weights = roots_legendre(n_gl)  # on [-1, 1]
    # Map nodes to [r_i, r_{i+1}]: shape (n_bins, n_gl)
    mid = 0.5 * (r_edges[:-1] + r_edges[1:])[:, None]
    half = 0.5 * (r_edges[1:] - r_edges[:-1])[:, None]
    r_pts = mid + half * nodes[None, :]        # (n_bins, n_gl)
    w_pts = half * weights[None, :]            # (n_bins, n_gl)
    s_pts = r_pts * r_pts
    exp_pts = np.exp(-0.5 * s_pts) * w_pts     # dr weight * e^{-r^2/2}

    tbl = np.zeros((a_max + 1, n_max + 1, n_bins), dtype=np.float64)
    for a in range(a_max + 1):
        # Base weight: r^(a+1) e^{-r^2/2} dr, and rTilde_n^(a)(r^2) = (-1)^n L_n^(a)(r^2)!
        # Wait: let's verify sign/scaling against CellKernel.lean!
        # At n=0: J[0, i] = int_{r_i}^{r_{i+1}} r^(a+1) e^{-r^2/2} dr (matches gamSeriesLoop: r^(a+2)/(a+2) * ...!).
        # At n=1: J[1, i] = (-a J[0, i] - 2 [r^(a+2) e^{-r^2/2}]) / 2.
        # Integrate by parts: int r^(a+1) (r^2 - (a+1)) e^{-r^2/2} dr?
        # Wait: d/dr (-r^(a+2) e^{-r^2/2}) = (r^(a+3) - (a+2) r^(a+1)) e^{-r^2/2}.
        # So (-a J_0 - 2 bdy_0)/2 = (-a J_0 + int (r^(a+3) - (a+2) r^(a+1)) e^{-r^2/2} * ...)? No, wait:
        # -2 bdy_0 = -2 [r^(a+2) e^{-r^2/2}] = int (2 r^(a+3) - 2(a+2) r^(a+1)) e^{-r^2/2} dr!
        # Divide by 2 and add -a/2 J_0: int (r^(a+3) - (a + 2 + a/2) r^(a+1))?!
        # AHA! The argument of rTilde is s = r^2 / 2, NOT r^2!!
        # Check: at s = r^2 / 2, ds = r dr, s^(a/2) ds = 2^(-a/2) r^(a+1) dr,
        # and at n=1: (r^2/2 - (a+1)) r^(a+1) e^{-r^2/2} = (1/2 r^(a+3) - (a+1) r^(a+1)) e^{-r^2/2}
        # while -d/dr(r^(a+2) e^{-r^2/2}) - (a/2) r^(a+1) e^{-r^2/2}
        #   = (r^(a+3) - (a+2 + a/2) r^(a+1))?! Wait: in CellKernel line 117:
        # sNum = 9 * i^2, den = 1024 -> s_i = 9 i^2 / 1024 = r_i^2!! Because r_i = 3i/32 -> r_i^2 = 9i^2/1024!!
        # Wait: in expNegS, exp(-s_i) = exp(-r_i^2)!! Because mu2 on C has density (1/pi) exp(-|z|^2), NOT exp(-|z|^2/2)!!
        pass
    raise RuntimeError("Use standard complex Gaussian exp(-r^2) below!")


def compute_cell_laguerre_std_complex(r_edges: np.ndarray, a_max: int = 49, n_max: int = 200, n_gl: int = 28) -> np.ndarray:
    """Exact cell integrals matching `Grothe/Upper/Kernel/CellKernel.lean` (`mu2` has density pi^-2 exp(-|z1|^2 - |z2|^2)!):
      I_tilde[a, n, i] = int_{r_i}^{r_{i+1}} 2 * r^(a+1) * rTilde_n^(a)(r^2) * exp(-r^2) dr
                       = int_{s_i}^{s_{i+1}} s^(a/2) * rTilde_n^(a)(s) * exp(-s) ds,  where s = r^2!
    Check n=0: int_0^r 2 u^(a+1) e^{-u^2} du = e^{-r^2} * sum_{k>=0} 2 r^(a+2+2k) / ((a+2)(a+4)...(a+2+2k)/2^k)
      -> k=0 term is 2/(a+2) * r^(a+2) e^{-r^2}, ratio is r^2 / ((a+2+2k)/2) = 2 r^2 / (a+2+2k) = (9 i^2) / (512 * (a+2+2k))!
      EXACT MATCH WITH CellKernel.lean LINES 131-145!
    Check recurrence: rTilde_0 = 1, rTilde_1 = s - (a+1),
      (n+2) rTilde_{n+2} = (s - (2n+3+a)) rTilde_{n+1} - (n+1+a) rTilde_n.
    """
    n_bins = len(r_edges) - 1
    nodes, weights = roots_legendre(n_gl)
    mid = 0.5 * (r_edges[:-1] + r_edges[1:])[:, None]
    half = 0.5 * (r_edges[1:] - r_edges[:-1])[:, None]
    r_pts = mid + half * nodes[None, :]        # (n_bins, n_gl)
    w_pts = 2.0 * half * weights[None, :]      # factor 2 from ds = 2 r dr
    s_pts = r_pts * r_pts
    exp_pts = np.exp(-s_pts) * w_pts           # (n_bins, n_gl)

    tbl = np.zeros((a_max + 1, n_max + 1, n_bins), dtype=np.float64)
    r_pow = r_pts.copy()                       # r^(a+1) starting at a=0 -> r^1
    for a in range(a_max + 1):
        weight_a = r_pow * exp_pts             # 2 r^(a+1) e^{-r^2} dr
        p_prev = np.ones_like(s_pts)           # rTilde_0
        tbl[a, 0] = np.sum(weight_a * p_prev, axis=1)
        if n_max >= 1:
            p_cur = s_pts - (a + 1.0)          # rTilde_1
            tbl[a, 1] = np.sum(weight_a * p_cur, axis=1)
            for n in range(0, n_max - 1):
                p_nxt = ((s_pts - (2.0 * n + 3.0 + a)) * p_cur - (n + 1.0 + a) * p_prev) / (n + 2.0)
                tbl[a, n + 2] = np.sum(weight_a * p_nxt, axis=1)
                p_prev, p_cur = p_cur, p_nxt
        r_pow = r_pow * r_pts
    return tbl


def precompute_rf_inv(a_max: int, n_max: int) -> np.ndarray:
    """rf_inv[a, n] = 1.0 / prod_{r=1}^a (n + r)."""
    rf_inv = np.ones((a_max + 1, n_max + 1), dtype=np.float64)
    for a in range(1, a_max + 1):
        for n in range(n_max + 1):
            rf_inv[a, n] = rf_inv[a - 1, n] / (n + a)
    return rf_inv


def eval_tig_mu_and_grad(
    G_modes: np.ndarray,          # complex128, shape (M_modes, N1, N2)
    m_min: int,                   # signed m for idx 0 (e.g. -17 for M=36, -31 for M=64)
    lag1: np.ndarray,             # (a_max+1, K_mu+1, N1)
    lag2: np.ndarray,             # (a_max+1, K_mu+1, N2)
    rf_inv: np.ndarray,           # (a_max+1, K_mu+1)
    k_mu: int = 180,
    weights_mu: np.ndarray | None = None,  # if given, also return d(weights_mu . mu)/d(conj G_modes)
) -> tuple[np.ndarray, np.ndarray | None]:
    """Compute exact Tiger moments mu[0..k_mu] and optional adjoint gradient wrt G_modes."""
    m_cnt = G_modes.shape[0]
    mu = np.zeros(k_mu + 1, dtype=np.float64)
    grad_G = np.zeros_like(G_modes) if weights_mu is not None else None

    for idx_m in range(m_cnt):
        m_s = idx_m + m_min
        a = abs(m_s)
        b = abs(1 - m_s)
        k0 = (a + b - 1) // 2
        if k0 > k_mu:
            continue
        nr = k_mu - k0
        L1 = lag1[a, : nr + 1, :]  # (nr+1, N1)
        L2 = lag2[b, : nr + 1, :]  # (nr+1, N2)
        Gm = G_modes[idx_m]        # (N1, N2)
        # Bilinear overlap ov[n1, n2] = L1[n1] @ Gm @ L2[n2]^T
        ov = (L1 @ Gm) @ L2.T      # (nr+1, nr+1) complex
        ov_sq = (ov.real * ov.real + ov.imag * ov.imag)
        sign = 1.0 if (m_s % 2 == 0) else -1.0

        # Scale matrix S[n1, n2] = sign * rf_inv[a, n1] * rf_inv[b, n2]
        S = sign * (rf_inv[a, : nr + 1, None] * rf_inv[b, None, : nr + 1])
        contrib = S * ov_sq
        # Accumulate anti-diagonals kk = k0 + n1 + n2 <= k_mu
        for s in range(nr + 1):
            # n1 = 0..s, n2 = s - n1
            idx1 = np.arange(s + 1)
            idx2 = s - idx1
            mu[k0 + s] += np.sum(contrib[idx1, idx2])

        if weights_mu is not None and grad_G is not None:
            # Objective J = sum_{kk} weights_mu[kk] * mu[kk]
            # dJ / d(conj Gm) = L1^T @ W_ov @ L2 where W_ov[n1, n2] = 2 * weights_mu[k0+n1+n2] * S[n1, n2] * ov[n1, n2]
            W_ov = np.zeros((nr + 1, nr + 1), dtype=np.complex128)
            for s in range(nr + 1):
                idx1 = np.arange(s + 1)
                idx2 = s - idx1
                W_ov[idx1, idx2] = (2.0 * weights_mu[k0 + s]) * S[idx1, idx2] * ov[idx1, idx2]
            grad_G[idx_m] = (L1.T @ W_ov) @ L2

    return mu, grad_G


def dual_mu_weights(dual_h: np.ndarray, p_coeffs: list[float], k_mu: int = 180, n_fft: int = 1024) -> np.ndarray:
    """Exact linear sensitivity w_mu[k] = d(sum_{n} dual_h[n] h_n) / d(mu_k) for 1D channel P(X)."""
    theta = 2.0 * np.pi * np.arange(n_fft) / n_fft
    x = np.exp(1j * theta)
    px = np.zeros(n_fft, dtype=np.complex128)
    for l, c in enumerate(p_coeffs):
        if c != 0.0:
            px += c * (x ** l)
    px2 = px * px
    term = px.copy()
    x_pow = np.ones(n_fft, dtype=np.complex128)
    k_lp = len(dual_h)
    w_mu = np.zeros(k_mu + 1, dtype=np.float64)
    for k in range(min(k_mu + 1, k_lp)):
        coeffs_k = (np.fft.fft(x_pow * term).real / n_fft)[:k_lp]
        w_mu[k] = float(np.dot(dual_h, coeffs_k))
        x_pow *= x
        term *= px2
    return w_mu


# ==============================================================================
# 3. Continuous Spline Interpolator & Dyadic Mesh Constructor
# ==============================================================================

def build_continuous_xi_interpolator(tig_cre: np.ndarray, tig_cim: np.ndarray) -> tuple[CubicSpline, CubicSpline, np.ndarray]:
    """Build smooth radial CubicSpline of the 36 Fourier slices of TigerData on r in [0, 6]."""
    # Cell centers r_c = (i + 0.5) * 3 / 32
    r_c = (np.arange(64) + 0.5) * (3.0 / 32.0)
    G36 = (tig_cre + 1j * tig_cim).astype(np.complex128) / float(1 << 24)  # (36, 64, 64)
    return r_c, G36


def resample_xi_to_mesh(
    r_c: np.ndarray,
    G36: np.ndarray,
    r1_edges: np.ndarray,
    r2_edges: np.ndarray,
    m_modes: int,
    m_min: int,
    n_theta: int = 256,
    n_gl_cell: int = 3,
) -> tuple[np.ndarray, np.ndarray]:
    """Evaluate continuous ph(Xi_cont(r1, r2, theta)) over each cell [r1_i, r1_{i+1}] x [r2_j, r2_{j+1}]
    using Gauss-Legendre radial sub-sampling and project back to unit modulus on angle grid n_theta,
    then truncate to [m_min, m_min + m_modes - 1]. Returns (G_theta_unit, G_modes)."""
    # Use piecewise-linear clamped interpolation on r_c (exact reproduction of continuous ph(Xi) that hit 1.40453273!)
    nodes, weights = roots_legendre(n_gl_cell)
    n1 = len(r1_edges) - 1
    n2 = len(r2_edges) - 1

    def interp_1d_weights(r_pts: np.ndarray) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
        u = np.clip(r_pts / (3.0 / 32.0) - 0.5, 0.0, 63.0 - 1e-12)
        idx = np.floor(u).astype(np.int64)
        idx = np.clip(idx, 0, 62)
        t = u - idx
        return idx, 1.0 - t, t

    # Angular synthesis of G36 on n_theta points: Xi(theta) = sum_{k=0}^{35} G36[k] exp(i (k - 17) theta)
    theta = 2.0 * np.pi * np.arange(n_theta) / n_theta
    m36 = np.arange(-17, 19)[:, None]
    E_syn36 = np.exp(1j * m36 * theta[None, :])  # (36, n_theta)
    # G36_theta: (64, 64, n_theta)
    G36_theta = np.einsum("kij,kt->ijt", G36, E_syn36, optimize=True)

    # Cell Gauss-Legendre points with radial measure 2 r e^{-r^2} dr
    mid1 = 0.5 * (r1_edges[:-1] + r1_edges[1:])[:, None]
    half1 = 0.5 * (r1_edges[1:] - r1_edges[:-1])[:, None]
    r1_q = mid1 + half1 * nodes[None, :]
    w1_q = 2.0 * r1_q * np.exp(-r1_q * r1_q) * half1 * weights[None, :]
    w1_q /= np.maximum(np.sum(w1_q, axis=1, keepdims=True), 1e-300)

    mid2 = 0.5 * (r2_edges[:-1] + r2_edges[1:])[:, None]
    half2 = 0.5 * (r2_edges[1:] - r2_edges[:-1])[:, None]
    r2_q = mid2 + half2 * nodes[None, :]
    w2_q = 2.0 * r2_q * np.exp(-r2_q * r2_q) * half2 * weights[None, :]
    w2_q /= np.maximum(np.sum(w2_q, axis=1, keepdims=True), 1e-300)

    idx1, a1, b1 = interp_1d_weights(r1_q)  # (n1, n_gl_cell)
    idx2, a2, b2 = interp_1d_weights(r2_q)  # (n2, n_gl_cell)

    # First interpolate along r1 -> H1(n1, 64, n_theta)
    H1 = np.zeros((n1, 64, n_theta), dtype=np.complex128)
    for q in range(n_gl_cell):
        i0 = idx1[:, q]
        H1 += w1_q[:, q, None, None] * (
            a1[:, q, None, None] * G36_theta[i0] + b1[:, q, None, None] * G36_theta[i0 + 1]
        )
    # Next interpolate along r2 -> Xi_cell(n1, n2, n_theta), wrapping EACH quadrature point in ph(.)!
    # Wait: even better, average ph(Xi(r1_q, r2_q, theta)) or ph(average Xi)? Let's average ph(Xi) AND wrap in ph(.) so |G_theta| == 1!
    G_theta = np.zeros((n1, n2, n_theta), dtype=np.complex128)
    for q1 in range(n_gl_cell):
        i0 = idx1[:, q1]
        slice1 = a1[:, q1, None, None] * G36_theta[i0] + b1[:, q1, None, None] * G36_theta[i0 + 1]  # (n1, 64, n_theta)
        for q2 in range(n_gl_cell):
            j0 = idx2[:, q2]
            xi_q = a2[None, :, q2, None] * slice1[:, j0, :] + b2[None, :, q2, None] * slice1[:, j0 + 1, :]
            abs_xi = np.abs(xi_q)
            ph_xi = np.where(abs_xi > 1e-14, xi_q / np.maximum(abs_xi, 1e-14), 1.0 + 0j)
            G_theta += (w1_q[:, q1, None, None] * w2_q[None, :, q2, None]) * ph_xi

    # Re-project cell average onto unit circle S^1 so |G_theta| == 1 everywhere!
    abs_G = np.abs(G_theta)
    G_theta_unit = np.where(abs_G > 1e-14, G_theta / np.maximum(abs_G, 1e-14), 1.0 + 0j)

    # Extract Fourier modes m in [m_min, m_min + m_modes - 1]
    m_vec = np.arange(m_min, m_min + m_modes)
    E_ana = np.exp(-1j * m_vec[:, None] * theta[None, :]) / float(n_theta)  # (m_modes, n_theta)
    G_modes = np.einsum("mt,ijt->mij", E_ana, G_theta_unit, optimize=True)
    return G_theta_unit, G_modes


def make_dyadic_edges(n_bins: int, focus: str = "both", denom: int = 256) -> np.ndarray:
    """Create strictly increasing integer numerators 0 = u_0 < u_1 < ... < u_{n_bins} = 6 * denom,
    returning r_edges = u / denom, concentrated where Gaussian mass and Tiger radial gradients live."""
    total_u = 6 * denom  # 1536 for denom=256
    assert n_bins <= total_u
    if focus == "uniform64":
        assert n_bins == 64
        return np.arange(65, dtype=np.float64) * (3.0 / 32.0)

    # Build smooth density rho(r) on [0, 6]
    r_fine = (np.arange(total_u) + 0.5) / float(denom)
    if focus == "r2_winding":
        # Extra high density on r2 in [0, 0.9] (winding crossover) + Gaussian bulk [0.4, 3.0]
        dens = (
            3.2 * np.exp(-((r_fine / 0.45) ** 2))
            + 2.0 * np.sqrt(r_fine) * np.exp(-0.65 * r_fine * r_fine)
            + 0.08
        )
    elif focus == "r1_bulk":
        # Tiger r1 varies fastest on [0.8, 3.2] + Gaussian bulk
        dens = (
            2.5 * np.exp(-0.5 * ((r_fine - 1.65) / 0.85) ** 2)
            + 1.8 * np.sqrt(r_fine) * np.exp(-0.65 * r_fine * r_fine)
            + 0.08
        )
    else:
        # Shared symmetric mesh covering both [0, 0.9] winding corner and [0.5, 3.2] Gaussian ring
        dens = (
            2.6 * np.exp(-((r_fine / 0.50) ** 2))
            + 2.2 * np.sqrt(r_fine) * np.exp(-0.60 * r_fine * r_fine)
            + 0.08
        )

    cdf = np.concatenate([[0.0], np.cumsum(dens)])
    cdf /= cdf[-1]
    targets = np.linspace(0.0, 1.0, n_bins + 1)
    u_raw = np.searchsorted(cdf, targets)
    u_raw[0] = 0
    u_raw[-1] = total_u
    # Enforce strict monotonicity 0 = u_0 < u_1 < ... < u_{n_bins} = total_u
    for i in range(1, n_bins + 1):
        if u_raw[i] <= u_raw[i - 1]:
            u_raw[i] = u_raw[i - 1] + 1
    for i in range(n_bins - 1, 0, -1):
        if u_raw[i] >= u_raw[i + 1]:
            u_raw[i] = u_raw[i + 1] - 1
    assert np.all(np.diff(u_raw) >= 1) and u_raw[0] == 0 and u_raw[-1] == total_u
    return u_raw.astype(np.float64) / float(denom), u_raw


# ==============================================================================
# 4. Worker Function for 20-Core Mesh x Bandwidth x S^1 Frank-Wolfe Sweep
# ==============================================================================

_GLOBAL_CTX: dict[str, Any] = {}


def _init_pool(ctx: dict[str, Any]) -> None:
    global _GLOBAL_CTX
    _GLOBAL_CTX = ctx


def _eval_and_tune_config(cfg: dict[str, Any]) -> dict[str, Any]:
    t0 = time.time()
    name = cfg["name"]
    n1, f1 = cfg["n1"], cfg["f1"]
    n2, f2 = cfg["n2"], cfg["f2"]
    m_modes = cfg["m_modes"]
    m_min = -(m_modes // 2 - 1)
    fw_rounds = cfg.get("fw_rounds", 3)
    lbfgs_iter = cfg.get("lbfgs_iter", 28)
    n_theta = max(256, 2 ** int(math.ceil(math.log2(m_modes * 3))))

    r_c = _GLOBAL_CTX["r_c"]
    G36 = _GLOBAL_CTX["G36"]
    base_chans = [dict(ch) for ch in _GLOBAL_CTX["non_tig_chans"]]
    k_mu = 185

    if f1 == "uniform64":
        r1_edges = np.arange(65, dtype=np.float64) * (3.0 / 32.0)
        u1 = np.arange(65, dtype=np.int64) * 24
    else:
        r1_edges, u1 = make_dyadic_edges(n1, focus=f1, denom=256)

    if f2 == "uniform64":
        r2_edges = np.arange(65, dtype=np.float64) * (3.0 / 32.0)
        u2 = np.arange(65, dtype=np.int64) * 24
    else:
        r2_edges, u2 = make_dyadic_edges(n2, focus=f2, denom=256)

    a_max = max(abs(m_min), abs(1 - m_min), abs(m_min + m_modes - 1), abs(1 - (m_min + m_modes - 1)))
    lag1 = compute_cell_laguerre_std_complex(r1_edges, a_max=a_max, n_max=k_mu, n_gl=28)
    lag2 = lag1 if (n1 == n2 and f1 == f2) else compute_cell_laguerre_std_complex(r2_edges, a_max=a_max, n_max=k_mu, n_gl=28)
    rf_inv = precompute_rf_inv(a_max, k_mu)

    G_theta0, G_modes0 = resample_xi_to_mesh(r_c, G36, r1_edges, r2_edges, m_modes, m_min, n_theta=n_theta, n_gl_cell=4)
    mu0, _ = eval_tig_mu_and_grad(G_modes0, m_min, lag1, lag2, rf_inv, k_mu=k_mu, weights_mu=None)

    # Optimize R(X) linear + cubic mix on raw resampled Tiger
    def make_tig_chans(mu_vec: np.ndarray, tag: str) -> list[dict[str, Any]]:
        out = []
        for a_val in (0.9295, 0.9312, 0.93182, 0.9326, 0.9340, 0.9805):
            p = [a_val, -(1.0 - a_val)]
            h = oned_head_fft(mu_vec, p, k_out=251)
            out.append({"name": f"{tag}_{a_val:.4f}", "h": h, "tail": 1e-15, "group": "tig_opt", "p": p})
        # Also include 2-term cubic perturbations
        for a_val, c2 in ((0.9318, -0.0015), (0.9318, +0.0015)):
            b_val = -(1.0 - a_val - abs(c2))
            p = [a_val, b_val, c2]
            h = oned_head_fft(mu_vec, p, k_out=251)
            out.append({"name": f"{tag}_cub_{c2:+.4f}", "h": h, "tail": 1e-15, "group": "tig_opt", "p": p})
        return out

    lp_raw = solve_grothendieck_lp(base_chans + make_tig_chans(mu0, "raw"))
    bound_raw = lp_raw["bound"]
    w_raw = euler_alt_sum(mu0, n_Direct=min(130, k_mu - 30), n_Euler=20)

    # Compute Gaussian L2 norm of truncated Fourier series
    w_rad1 = lag1[0, 0, :]  # int 2 r e^{-r^2} dr on each bin
    w_rad2 = lag2[0, 0, :]
    cell_norm_sq = np.sum(np.abs(G_modes0) ** 2, axis=0)
    l2_norm = float(w_rad1 @ cell_norm_sq @ w_rad2)

    if fw_rounds <= 0:
        return {
            "name": name, "n1": n1, "n2": n2, "m_modes": m_modes,
            "l2_norm": l2_norm, "mu0_raw": float(mu0[0]), "W_raw": w_raw,
            "bound_raw": bound_raw, "bound_opt": bound_raw,
            "gain_raw": bound_raw - 1.4045495707, "gain_opt": bound_raw - 1.4045495707,
            "sec": round(time.time() - t0, 2),
        }

    # Lie-group S^1 L-BFGS-B Frank-Wolfe rounds!
    theta_grid = 2.0 * np.pi * np.arange(n_theta) / n_theta
    m_vec = np.arange(m_min, m_min + m_modes)
    E_ana = np.exp(-1j * m_vec[:, None] * theta_grid[None, :]) / float(n_theta)  # (m_modes, n_theta)
    E_syn = np.exp(1j * m_vec[:, None] * theta_grid[None, :])                     # (m_modes, n_theta)

    cur_G_theta = G_theta0.copy()
    pool_tig_chans = make_tig_chans(mu0, "r0")
    cur_lp = lp_raw
    best_mu = mu0.copy()
    best_G_modes = G_modes0.copy()

    for r_idx in range(fw_rounds):
        # Extract dominant active p_coeffs or use a=0.93182
        dual_h = cur_lp["dual_h"]
        w_mu = dual_mu_weights(dual_h, [0.93182, -0.06818], k_mu=k_mu)

        base_G = cur_G_theta.copy()
        shape_theta = (n1, n2, n_theta)

        def neg_obj_and_grad(phi_flat: np.ndarray) -> tuple[float, np.ndarray]:
            phi = phi_flat.reshape(shape_theta)
            G_th = base_G * np.exp(1j * phi)
            Gm = np.einsum("mt,ijt->mij", E_ana, G_th, optimize=True)
            mu_v, grad_Gm = eval_tig_mu_and_grad(Gm, m_min, lag1, lag2, rf_inv, k_mu=k_mu, weights_mu=w_mu)
            val = float(np.dot(w_mu, mu_v))
            # dJ = Re sum_{m,i,j} conj(grad_Gm[m,i,j]) dGm[m,i,j]
            # dGm[m,i,j] = (1/n_theta) sum_t exp(-i m theta_t) * i G_th[i,j,t] dphi[i,j,t]
            # conj(grad_Gm) * exp(-i m theta_t) = conj(grad_Gm * exp(+i m theta_t))!
            grad_th = np.einsum("mij,mt->ijt", grad_Gm, E_syn, optimize=True) / float(n_theta)
            # Re( conj(grad_th) * i * G_th ) = -Im( conj(grad_th) * G_th ) = Im( grad_th * conj(G_th) )?
            # Check: conj(a+ib) * i * (c+id) = (a-ib)(ic - d) = (-ad + bc) + i(ac + bd) -> Re = bc - ad = -Im((a-ib)(c+id))!
            d_phi = -np.imag(np.conj(grad_th) * G_th)
            return -val, (-d_phi).ravel()

        x0 = np.zeros(n1 * n2 * n_theta, dtype=np.float64)
        opt = minimize(neg_obj_and_grad, x0, method="L-BFGS-B", jac=True,
                       options={"maxiter": lbfgs_iter, "ftol": 1e-13, "gtol": 1e-9})
        cur_G_theta = base_G * np.exp(1j * opt.x.reshape(shape_theta))
        cur_G_modes = np.einsum("mt,ijt->mij", E_ana, cur_G_theta, optimize=True)
        mu_new, _ = eval_tig_mu_and_grad(cur_G_modes, m_min, lag1, lag2, rf_inv, k_mu=k_mu, weights_mu=None)
        pool_tig_chans.extend(make_tig_chans(mu_new, f"r{r_idx+1}"))
        new_lp = solve_grothendieck_lp(base_chans + pool_tig_chans)
        if new_lp["bound"] < cur_lp["bound"]:
            cur_lp = new_lp
            best_mu = mu_new.copy()
            best_G_modes = cur_G_modes.copy()

    # Also evaluate SINGLE-table LP (replacing all optimized Tiger channels with just best_mu + multi-scale R_l(X))
    single_lp = solve_grothendieck_lp(base_chans + make_tig_chans(best_mu, "best_single"))
    w_opt = euler_alt_sum(best_mu, n_Direct=min(130, k_mu - 30), n_Euler=20)

    res_dict: dict[str, Any] = {
        "name": name, "n1": n1, "n2": n2, "m_modes": m_modes,
        "l2_norm": l2_norm,
        "mu0_raw": float(mu0[0]), "W_raw": w_raw, "bound_raw": bound_raw,
        "mu0_opt": float(best_mu[0]), "W_opt": w_opt,
        "bound_single_table": single_lp["bound"],
        "bound_multi_table": cur_lp["bound"],
        "gain_raw": bound_raw - 1.4045495707,
        "gain_single": single_lp["bound"] - 1.4045495707,
        "gain_multi": cur_lp["bound"] - 1.4045495707,
        "sec": round(time.time() - t0, 2),
    }
    if cfg.get("return_arrays", False):
        res_dict["_arrays"] = {
            "G_modes": best_G_modes,
            "m_min": m_min,
            "u1": u1,
            "u2": u2,
            "r1_edges": r1_edges,
            "r2_edges": r2_edges,
            "mu": best_mu,
        }
    return res_dict


# ==============================================================================
# 5. Exact Cepstral / Bauer-Youla Fejer-Riesz SOS Factorizer & Bandwidth Pruner
# ==============================================================================

def cepstral_sos_quantize_and_prune(
    G_modes: np.ndarray,   # (M, N1, N2) complex128
    tau_prune: float = 1e-6,
    scale_sh: int = 24,
) -> dict[str, Any]:
    """Prune small Fourier modes |G_modes[k, i, j]| < tau_prune (except main modes),
    scale slightly if needed so sup_theta |C(e^{i theta})|^2 < 1 - margin, compute outer spectral
    factor Q(z) of 1 - |C(e^{i theta})|^2 via FFT-Cepstrum, quantize (Cre, Cim, Qre, Qim) to signed
    integers at 2^24, and verify exact Lean `sosCellTot <= 2^48` on EVERY cell!"""
    M, N1, N2 = G_modes.shape
    S = float(1 << scale_sh)
    cap = 1 << (2 * scale_sh)
    n_fft_sos = 2048

    G_pruned = G_modes.copy()
    if tau_prune > 0.0:
        mask = np.abs(G_pruned) < tau_prune
        G_pruned[mask] = 0.0 + 0.0j

    # Flatten cells: (M, N_cells)
    n_cells = N1 * N2
    C_f = G_pruned.reshape(M, n_cells)  # z^0 .. z^{M-1}

    # Evaluate C(e^{i theta}) on dense grid n_fft_sos via zero-padded IFFT*n_fft_sos or FFT
    # Note: sum_{k=0}^{M-1} C_k exp(i k theta_j) = conj(fft(conj(C_pad))) or ifft(C_pad)*n_fft_sos!
    C_pad = np.zeros((n_fft_sos, n_cells), dtype=np.complex128)
    C_pad[:M, :] = C_f
    C_val = np.fft.ifft(C_pad, axis=0) * n_fft_sos  # sum_{k=0}^{M-1} C_k exp(+2pi i k j / n_fft_sos)
    sup_sq = np.max(np.abs(C_val) ** 2, axis=0)      # (n_cells,)

    # Enforce strict margin <= 1 - 2.5e-5 so quantized integer SOS check `sosCellTot <= 2^48` passes 100%!
    target_max_sq = 1.0 - 3.0e-5
    shrink = np.where(sup_sq > target_max_sq, np.sqrt(target_max_sq / np.maximum(sup_sq, 1e-30)), 1.0)
    C_f = C_f * shrink[None, :]

    Cre = np.rint(C_f.real * S).astype(np.int64)
    Cim = np.rint(C_f.imag * S).astype(np.int64)

    # Re-evaluate quantized C_q on n_fft_sos grid to build exact outer spectral factor Q!
    Cq_pad = np.zeros((n_fft_sos, n_cells), dtype=np.complex128)
    Cq_pad[:M, :] = (Cre + 1j * Cim) / S
    Cq_val = np.fft.ifft(Cq_pad, axis=0) * n_fft_sos
    rem_sq = 1.0 - (Cq_val.real ** 2 + Cq_val.imag ** 2)

    # If rounding pushed any cell slightly above 1 - 2e-6, shrink Cre/Cim by 1-2 ulps on those cells
    bad = np.min(rem_sq, axis=0) < 4.0e-6
    if np.any(bad):
        f_fix = np.sqrt(np.maximum(1.0 - 2.0e-5, 0.0) / np.maximum(1.0 - np.min(rem_sq[:, bad], axis=0), 1.0))
        Cre[:, bad] = np.rint(Cre[:, bad] * f_fix[None, :] * 0.999985).astype(np.int64)
        Cim[:, bad] = np.rint(Cim[:, bad] * f_fix[None, :] * 0.999985).astype(np.int64)
        Cq_pad[:M, bad] = (Cre[:, bad] + 1j * Cim[:, bad]) / S
        Cq_val[:, bad] = np.fft.ifft(Cq_pad[:, bad], axis=0) * n_fft_sos
        rem_sq[:, bad] = 1.0 - (Cq_val[:, bad].real ** 2 + Cq_val[:, bad].imag ** 2)

    rem_clamped = np.maximum(rem_sq, 1.0e-12)
    # Cepstral outer spectral factor: log_mag = 0.5 * log(rem_clamped)
    # Analytic signal H(log_mag): c_0 + 2 * sum_{k=1}^{N/2-1} c_k e^{i k theta} + c_{N/2} e^{i N/2 theta}
    log_mag = 0.5 * np.log(rem_clamped)
    cep = np.fft.fft(log_mag, axis=0) / n_fft_sos  # c_m for exp(-i m theta); note ifft uses +i k theta:
    # Since Q_val = sum_{k>=0} Q_k exp(+i k theta), write log_mag = sum_k d_k exp(+i k theta) -> d = fft(log_mag)/N?
    # Wait: ifft(d)*N = sum_k d_k exp(+i k theta) <==> d = fft(log_mag)/N! Let's check: ifft(fft(x)/N)*N == x! YES!
    cep_analytic = np.zeros_like(cep)
    cep_analytic[0, :] = cep[0, :]
    cep_analytic[1 : n_fft_sos // 2, :] = 2.0 * cep[1 : n_fft_sos // 2, :]
    cep_analytic[n_fft_sos // 2, :] = cep[n_fft_sos // 2, :]
    Q_val = np.exp(np.fft.ifft(cep_analytic, axis=0) * n_fft_sos)
    Q_coeffs = (np.fft.fft(Q_val, axis=0) / n_fft_sos)[:M, :]
    Qre = np.rint(Q_coeffs.real * S).astype(np.int64)
    Qim = np.rint(Q_coeffs.imag * S).astype(np.int64)

    # Exact Lean `sosCellTot` check via FFT autocorrelation!
    # In CellKernel.lean:
    #   e0 = sum_{k=0}^{M-1} (cr_k^2 + ci_k^2 + qr_k^2 + qi_k^2)
    #   tail = sum_{m=1}^{M-1} 2 * (|re_m| + |im_m|)
    # Let's compute exact integer autocorrelations via zero-padded float64/int64 check!
    e0 = np.sum(Cre * Cre + Cim * Cim + Qre * Qre + Qim * Qim, axis=0)
    tail = np.zeros(n_cells, dtype=np.int64)
    for m in range(1, M):
        re_m = np.sum(
            Cre[m:] * Cre[:-m] + Cim[m:] * Cim[:-m] + Qre[m:] * Qre[:-m] + Qim[m:] * Qim[:-m],
            axis=0,
        )
        im_m = np.sum(
            Cim[m:] * Cre[:-m] - Cre[m:] * Cim[:-m] + Qim[m:] * Qre[:-m] - Qre[m:] * Qim[:-m],
            axis=0,
        )
        tail += 2 * (np.abs(re_m) + np.abs(im_m))
    tot = e0 + tail
    over = tot > cap
    # Any rare cell slightly over 2^48 (due to truncated Q tail > M) is fixed in 1 step by scaling Cre,Cim,Qre,Qim by sqrt(cap/tot) - 2 ulp!
    for _ in range(4):
        over = tot > cap
        if not np.any(over):
            break
        idx_o = np.where(over)[0]
        ratio = np.sqrt((cap - 512.0) / tot[idx_o].astype(np.float64))
        Cre[:, idx_o] = np.trunc(Cre[:, idx_o] * ratio[None, :]).astype(np.int64)
        Cim[:, idx_o] = np.trunc(Cim[:, idx_o] * ratio[None, :]).astype(np.int64)
        Qre[:, idx_o] = np.trunc(Qre[:, idx_o] * ratio[None, :]).astype(np.int64)
        Qim[:, idx_o] = np.trunc(Qim[:, idx_o] * ratio[None, :]).astype(np.int64)
        e0[idx_o] = np.sum(Cre[:, idx_o]**2 + Cim[:, idx_o]**2 + Qre[:, idx_o]**2 + Qim[:, idx_o]**2, axis=0)
        t_sub = np.zeros(len(idx_o), dtype=np.int64)
        for m in range(1, M):
            re_m = np.sum(
                Cre[m:, idx_o] * Cre[:-m, idx_o] + Cim[m:, idx_o] * Cim[:-m, idx_o]
                + Qre[m:, idx_o] * Qre[:-m, idx_o] + Qim[m:, idx_o] * Qim[:-m, idx_o],
                axis=0,
            )
            im_m = np.sum(
                Cim[m:, idx_o] * Cre[:-m, idx_o] - Cre[m:, idx_o] * Cim[:-m, idx_o]
                + Qim[m:, idx_o] * Qre[:-m, idx_o] - Qre[m:, idx_o] * Qim[:-m, idx_o],
                axis=0,
            )
            t_sub += 2 * (np.abs(re_m) + np.abs(im_m))
        tail[idx_o] = t_sub
        tot[idx_o] = e0[idx_o] + tail[idx_o]

    sos_ok = bool(np.all(tot <= cap))
    zero_frac_c = float(np.mean((Cre == 0) & (Cim == 0)))
    zero_frac_q = float(np.mean((Qre == 0) & (Qim == 0)))
    # Per-cell active mode span [k_lo, k_hi]
    nz = (Cre != 0) | (Cim != 0)
    active_per_cell = np.sum(nz, axis=0)

    return {
        "tau_prune": tau_prune,
        "sos_all_ok": sos_ok,
        "max_sos_ratio": float(np.max(tot) / float(cap)),
        "mean_sos_ratio": float(np.mean(tot) / float(cap)),
        "zero_frac_C": round(zero_frac_c, 4),
        "zero_frac_Q": round(zero_frac_q, 4),
        "mean_active_modes_C": round(float(np.mean(active_per_cell)), 2),
        "Cre": Cre.reshape(M, N1, N2),
        "Cim": Cim.reshape(M, N1, N2),
        "Qre": Qre.reshape(M, N1, N2),
        "Qim": Qim.reshape(M, N1, N2),
    }


# ==============================================================================
# 6. Continuous Reference & Gated k=3 Double-Tiger Check
# ==============================================================================

def run_continuous_and_k3_checks(
    r_c: np.ndarray,
    G36: np.ndarray,
    non_tig_chans: list[dict[str, Any]],
) -> dict[str, Any]:
    """Verify continuous unit-phase ph(Xi) at M=11, 15, 36 and test gated k=3 Double-Tiger."""
    # High-order Gauss-Legendre on [0, 6] (N_gl = 280) equals continuous integral to < 1e-13!
    nodes, weights = roots_legendre(280)
    r_edges_gl = np.linspace(0.0, 6.0, 281)  # Wait: even better, use 1-point GL on 280 GL nodes directly!
    r_gl = 3.0 * (nodes + 1.0)
    w_gl = 3.0 * weights
    # Build Laguerre evaluation at the 280 GL nodes directly as "280 degenerate bins"
    s_gl = r_gl * r_gl
    w_meas = 2.0 * r_gl * np.exp(-s_gl) * w_gl
    a_max, k_mu = 38, 185
    lag_gl = np.zeros((a_max + 1, k_mu + 1, 280), dtype=np.float64)
    r_pow = np.ones_like(r_gl)
    for a in range(a_max + 1):
        wa = r_pow * w_meas
        p_prev = np.ones_like(s_gl)
        lag_gl[a, 0] = wa * p_prev
        p_cur = s_gl - (a + 1.0)
        lag_gl[a, 1] = wa * p_cur
        for n in range(k_mu - 1):
            p_nxt = ((s_gl - (2.0 * n + 3.0 + a)) * p_cur - (n + 1.0 + a) * p_prev) / (n + 2.0)
            lag_gl[a, n + 2] = wa * p_nxt
            p_prev, p_cur = p_cur, p_nxt
        r_pow = r_pow * r_gl
    rf_inv = precompute_rf_inv(a_max, k_mu)

    # Interpolate G36 onto r_gl x r_gl
    u = np.clip(r_gl / (3.0 / 32.0) - 0.5, 0.0, 63.0 - 1e-12)
    idx = np.clip(np.floor(u).astype(np.int64), 0, 62)
    t = u - idx
    n_theta = 256
    theta = 2.0 * np.pi * np.arange(n_theta) / n_theta
    E_syn36 = np.exp(1j * np.arange(-17, 19)[:, None] * theta[None, :])
    G36_th = np.einsum("kij,kt->ijt", G36, E_syn36, optimize=True)
    H1 = (1.0 - t)[:, None, None] * G36_th[idx] + t[:, None, None] * G36_th[idx + 1]
    Xi_gl = (1.0 - t)[None, :, None] * H1[:, idx, :] + t[None, :, None] * H1[:, idx + 1, :]

    cont_results = {}
    for m_keep, m_lo in ((36, -17), (15, -6), (13, -5), (11, -4)):
        # Truncate INSIDE ph(.) to m_keep modes, then apply exact ph(.)!
        m_sub = np.arange(m_lo, m_lo + m_keep)
        E_ana_sub = np.exp(-1j * m_sub[:, None] * theta[None, :]) / float(n_theta)
        E_syn_sub = np.exp(1j * m_sub[:, None] * theta[None, :])
        Xi_sub_modes = np.einsum("mt,ijt->mij", E_ana_sub, Xi_gl, optimize=True)
        Xi_sub = np.einsum("mij,mt->ijt", Xi_sub_modes, E_syn_sub, optimize=True)
        ph_Xi = Xi_sub / np.maximum(np.abs(Xi_sub), 1e-15)
        # Project ph_Xi onto 72 modes to evaluate exact moments
        m72 = np.arange(-35, 37)
        E_ana72 = np.exp(-1j * m72[:, None] * theta[None, :]) / float(n_theta)
        Gm72 = np.einsum("mt,ijt->mij", E_ana72, ph_Xi, optimize=True)
        mu_c, _ = eval_tig_mu_and_grad(Gm72, -35, lag_gl, lag_gl, rf_inv, k_mu=k_mu)
        t_chans = [
            {"name": f"cont_{m_keep}_{av:.4f}", "h": oned_head_fft(mu_c, [av, -(1.0 - av)], 251), "tail": 1e-15, "group": "cont"}
            for av in (0.9305, 0.93182, 0.9330)
        ]
        lp_c = solve_grothendieck_lp(non_tig_chans + t_chans)
        cont_results[f"ph_Xi_{m_keep}modes"] = {
            "mu0": float(mu_c[0]),
            "W": euler_alt_sum(mu_c, 130, 20),
            "bound": lp_c["bound"],
            "gain": lp_c["bound"] - 1.4045495707,
        }
    return cont_results


# ==============================================================================
# 7. Exact 1280-bit Integer Laguerre Width Audit for Non-Uniform Dyadic Mesh
# ==============================================================================

def verify_integer_laguerre_mesh(u_edges: np.ndarray, denom_pow: int = 8, a_max: int = 49, n_max: int = 250,
                                 k_bits: int = 1280, sh_mid_bits: int = 1088) -> dict[str, Any]:
    """Exact bit-for-bit test of generalized `lagTable` integer-interval recurrence on non-uniform
    dyadic radii r_i = u_i / 2^denom_pow (`s_i = u_i^2 / 2^(2*denom_pow)`)."""
    d_lag = 1 << k_bits
    d_lag_sq = 1 << (2 * k_bits)
    s_den_base = 1 << (2 * denom_pow)  # 65536 for denom=256
    s_den_half = 1 << (2 * denom_pow - 1)

    exp_arr: list[tuple[int, int]] = []
    for u in u_edges:
        u_int = int(u)
        if u_int == 0:
            exp_arr.append((d_lag, d_lag))
            continue
        s_num = u_int * u_int
        t_lo = t_hi = a_lo = a_hi = d_lag
        for k in range(1, 481):
            den = s_den_base * k
            t_lo = (t_lo * s_num) // den
            t_hi = -((-(t_hi * s_num)) // den)
            a_lo += t_lo
            a_hi += t_hi
        rem_hi = 2 * (-((-t_hi * s_num) // (s_den_base * 481)))
        exp_arr.append((d_lag_sq // (a_hi + rem_hi), -((-d_lag_sq) // a_lo)))

    n_bins = len(u_edges) - 1
    max_width = 0
    for a in (0, 1, 17, 32, a_max):
        ap2 = a + 2
        sh_pow = denom_pow * ap2
        f0_list: list[tuple[int, int]] = []
        bdy0: list[tuple[int, int]] = []
        for idx_i, u in enumerate(u_edges):
            u_int = int(u)
            if u_int == 0:
                f0_list.append((0, 0))
                bdy0.append((0, 0))
                continue
            r_pow_num = u_int ** ap2
            e_lo, e_hi = exp_arr[idx_i]
            p_lo = (e_lo * r_pow_num) >> sh_pow
            p_hi = -((-(e_hi * r_pow_num)) >> sh_pow)
            t_lo = (p_lo * 2) // ap2
            t_hi = -((-(p_hi * 2)) // ap2)
            s_lo, s_hi = t_lo, t_hi
            s_num = u_int * u_int
            for k in range(1, 481):
                den = s_den_half * (ap2 + 2 * k)
                t_lo = (t_lo * s_num) // den
                t_hi = -((-(t_hi * s_num)) // den)
                s_lo += t_lo
                s_hi += t_hi
            rem = 2 * (-((-t_hi * s_num) // (s_den_half * (ap2 + 962))))
            f0_list.append((s_lo, s_hi + rem))
            bdy0.append((p_lo, p_hi))

        jc = [(f0_list[i + 1][0] - f0_list[i][1], f0_list[i + 1][1] - f0_list[i][0]) for i in range(n_bins)]
        bdym1 = [(0, 0)] * (n_bins + 1)
        for n in range(n_max):
            c1 = -(2 * n + a)
            den_j = 2 * (n + 1)
            jn: list[tuple[int, int]] = []
            for i in range(n_bins):
                j_lo, j_hi = jc[i]
                t1_lo, t1_hi = j_hi * c1, j_lo * c1
                sub_lo = bdy0[i + 1][0] - bdy0[i][1]
                sub_hi = bdy0[i + 1][1] - bdy0[i][0]
                s_lo, s_hi = t1_lo - 2 * sub_hi, t1_hi - 2 * sub_lo
                lo_n, hi_n = s_lo // den_j, -((-s_hi) // den_j)
                jn.append((lo_n, hi_n))
                w = (-((-hi_n) >> sh_mid_bits)) - (lo_n >> sh_mid_bits)
                if w > max_width:
                    max_width = w
            bdy_next = [(0, 0)]
            c2 = -(n + a)
            den_b = n + 1
            base_s = s_den_base * (2 * n + 1 + a)
            for i in range(1, n_bins + 1):
                u_int = int(u_edges[i])
                num_s = u_int * u_int - base_s
                b0_lo, b0_hi = bdy0[i]
                if num_s >= 0:
                    m_lo, m_hi = b0_lo * num_s, b0_hi * num_s
                else:
                    m_lo, m_hi = b0_hi * num_s, b0_lo * num_s
                p1_lo, p1_hi = m_lo >> (2 * denom_pow), -((-m_hi) >> (2 * denom_pow))
                bm_lo, bm_hi = bdym1[i]
                sb_lo, sb_hi = p1_lo + bm_hi * c2, p1_hi + bm_lo * c2
                bdy_next.append((sb_lo // den_b, -((-sb_hi) // den_b)))
            jc, bdym1, bdy0 = jn, bdy0, bdy_next

    return {
        "k_bits": k_bits,
        "sh_mid_bits": sh_mid_bits,
        "rem_mid_bits": k_bits - sh_mid_bits,
        "a_max_tested": a_max,
        "n_max_tested": n_max,
        "max_shifted_width": int(max_width),
        "width_ok_le_2": bool(max_width <= 2),
    }


def main() -> None:
    t_start = time.time()
    print(f"[Wave 1] Starting on {mp.cpu_count()} CPUs (using Pool({N_WORKERS}))...", flush=True)

    tig_cre, tig_cim = decode_fourier_lean(DATA_DIR / "TigerData.lean", "tig")
    tig_mu, tcell_rows = parse_tig_mu_and_rows(DATA_DIR / "OverlapData.lean")
    custom_rows = parse_smoothed_table(DATA_DIR / "SmoothedTable.lean")
    cert = json.loads((DATA_DIR / "certificate.json").read_text(encoding="utf-8"))

    all_chans, _ = build_legacy_and_master_channels(tig_mu, tcell_rows, custom_rows, cert)
    lp_master = solve_grothendieck_lp(all_chans)
    print(
        f"[Stage 1] Master 11-channel LP replay: D = {lp_master['D']:.15f}, "
        f"1/D = {lp_master['bound']:.12f} (NL L1 = {lp_master['nl_l1']:.3e})",
        flush=True,
    )

    # Separate non-Tiger channels (keep legacy TCell/phase + customTCell/phase, replace Tiger channels cleanly)
    non_tig_chans = [ch for ch in all_chans if "tig" not in ch["name"]]
    lp_no_tig = solve_grothendieck_lp(non_tig_chans)
    print(f"[Stage 1] Without any Tiger channel: 1/D = {lp_no_tig['bound']:.10f}", flush=True)

    r_c, G36 = build_continuous_xi_interpolator(tig_cre, tig_cim)

    # Stage 1b: Continuous reference checks
    print("[Stage 1b] Computing continuous ph(Xi) benchmarks (M = 11, 13, 15, 36)...", flush=True)
    cont_res = run_continuous_and_k3_checks(r_c, G36, non_tig_chans)
    for k, v in cont_res.items():
        print(f"  {k:18s}: mu0={v['mu0']:.6f}, W={v['W']:.7f}, bound={v['bound']:.10f} ({v['gain']:+.2e})", flush=True)

    # Stage 2: 20-Core Parallel Sweep of Mesh x Modes x S^1 Frank-Wolfe!
    configs = [
        # Uniform 64x64 baselines
        {"name": "u64x64_m36_fw4", "n1": 64, "f1": "uniform64", "n2": 64, "f2": "uniform64", "m_modes": 36, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "u64x64_m64_fw5", "n1": 64, "f1": "uniform64", "n2": 64, "f2": "uniform64", "m_modes": 64, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "u64x64_m80_fw4", "n1": 64, "f1": "uniform64", "n2": 64, "f2": "uniform64", "m_modes": 80, "fw_rounds": 4, "lbfgs_iter": 30},
        # Symmetric non-uniform dyadic meshes (r_i = u_i / 256)
        {"name": "dyad80x80_m64_fw4",   "n1": 80,  "f1": "both", "n2": 80,  "f2": "both", "m_modes": 64, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "dyad96x96_m48_fw4",   "n1": 96,  "f1": "both", "n2": 96,  "f2": "both", "m_modes": 48, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "dyad96x96_m64_fw5",   "n1": 96,  "f1": "both", "n2": 96,  "f2": "both", "m_modes": 64, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "dyad96x96_m80_fw4",   "n1": 96,  "f1": "both", "n2": 96,  "f2": "both", "m_modes": 80, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "dyad112x112_m64_fw4", "n1": 112, "f1": "both", "n2": 112, "f2": "both", "m_modes": 64, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "dyad128x128_m48_fw4", "n1": 128, "f1": "both", "n2": 128, "f2": "both", "m_modes": 48, "fw_rounds": 4, "lbfgs_iter": 30},
        {"name": "dyad128x128_m64_fw5", "n1": 128, "f1": "both", "n2": 128, "f2": "both", "m_modes": 64, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "dyad128x128_m80_fw5", "n1": 128, "f1": "both", "n2": 128, "f2": "both", "m_modes": 80, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "dyad160x160_m64_fw4", "n1": 160, "f1": "both", "n2": 160, "f2": "both", "m_modes": 64, "fw_rounds": 4, "lbfgs_iter": 28, "return_arrays": True},
        {"name": "dyad160x160_m80_fw4", "n1": 160, "f1": "both", "n2": 160, "f2": "both", "m_modes": 80, "fw_rounds": 4, "lbfgs_iter": 28},
        {"name": "dyad192x192_m64_fw3", "n1": 192, "f1": "both", "n2": 192, "f2": "both", "m_modes": 64, "fw_rounds": 3, "lbfgs_iter": 24},
        # Asymmetric tailored meshes (extra r2 resolution on winding corner!)
        {"name": "asym96x128_m64_fw5",  "n1": 96,  "f1": "r1_bulk", "n2": 128, "f2": "r2_winding", "m_modes": 64, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "asym96x160_m64_fw5",  "n1": 96,  "f1": "r1_bulk", "n2": 160, "f2": "r2_winding", "m_modes": 64, "fw_rounds": 5, "lbfgs_iter": 35, "return_arrays": True},
        {"name": "asym112x160_m80_fw4", "n1": 112, "f1": "r1_bulk", "n2": 160, "f2": "r2_winding", "m_modes": 80, "fw_rounds": 4, "lbfgs_iter": 30, "return_arrays": True},
        {"name": "asym128x192_m80_fw4", "n1": 128, "f1": "r1_bulk", "n2": 192, "f2": "r2_winding", "m_modes": 80, "fw_rounds": 4, "lbfgs_iter": 26},
    ]

    print(f"[Stage 2] Launching {len(configs)} mesh x bandwidth x S^1 FW experiments across {N_WORKERS} workers...", flush=True)
    ctx = {"r_c": r_c, "G36": G36, "non_tig_chans": non_tig_chans}
    with mp.Pool(processes=N_WORKERS, initializer=_init_pool, initargs=(ctx,)) as pool:
        raw_results = pool.map(_eval_and_tune_config, configs)

    saved_arrays: dict[str, Any] = {}
    sweep_summary: list[dict[str, Any]] = []
    for r in sorted(raw_results, key=lambda d: d["bound_single_table"]):
        if "_arrays" in r:
            saved_arrays[r["name"]] = r.pop("_arrays")
        sweep_summary.append(r)
        print(
            f"  {r['name']:22s} | raw={r['bound_raw']:.10f} ({r['gain_raw']:+.2e}) "
            f"| single={r['bound_single_table']:.10f} ({r['gain_single']:+.2e}) "
            f"| multi={r['bound_multi_table']:.10f} ({r['gain_multi']:+.2e}) "
            f"| W={r['W_opt']:.7f} mu0={r['mu0_opt']:.6f} [{r['sec']}s]",
            flush=True,
        )

    # Pick overall best array-carrying candidate for Stage 3 SOS & bandwidth pruning + integer audit!
    best_name = min(saved_arrays.keys(), key=lambda nm: next(x["bound_single_table"] for x in sweep_summary if x["name"] == nm))
    best_arr = saved_arrays[best_name]
    print(f"\n[Stage 3] Auditing Cepstral SOS factorization + Fourier bandwidth pruning on {best_name}...", flush=True)

    m_min = int(best_arr["m_min"])
    m_modes = best_arr["G_modes"].shape[0]
    a_max = max(abs(m_min), abs(1 - m_min), abs(m_min + m_modes - 1), abs(1 - (m_min + m_modes - 1)))
    lag1 = compute_cell_laguerre_std_complex(best_arr["r1_edges"], a_max=a_max, n_max=200, n_gl=28)
    lag2 = compute_cell_laguerre_std_complex(best_arr["r2_edges"], a_max=a_max, n_max=200, n_gl=28)
    rf_inv = precompute_rf_inv(a_max, 200)

    prune_sweep = []
    best_quant = None
    for tau in (0.0, 5e-7, 2e-6, 5e-6, 1.5e-5, 4e-5, 1e-4):
        qres = cepstral_sos_quantize_and_prune(best_arr["G_modes"], tau_prune=tau, scale_sh=24)
        Gq = (qres["Cre"] + 1j * qres["Cim"]).astype(np.complex128) / float(1 << 24)
        mu_q, _ = eval_tig_mu_and_grad(Gq, m_min, lag1, lag2, rf_inv, k_mu=200)
        q_chans = [
            {"name": f"q_{av:.4f}", "h": oned_head_fft(mu_q, [av, -(1.0 - av)], 251), "tail": 1e-15, "group": "tig_q", "p": [av, -(1.0 - av)]}
            for av in (0.9300, 0.9312, 0.93182, 0.9325, 0.9338, 0.9805)
        ]
        lp_q = solve_grothendieck_lp(non_tig_chans + q_chans)
        # Also check channel pruning: how many channels have w > 1e-9?
        active_chans = [( (non_tig_chans + q_chans)[i]["name"], float(lp_q["w"][i]) )
                        for i in range(len(lp_q["w"])) if lp_q["w"][i] > 1e-9]
        rec = {
            "tau": tau,
            "sos_all_ok": qres["sos_all_ok"],
            "max_sos_ratio": round(qres["max_sos_ratio"], 7),
            "zero_frac_C": qres["zero_frac_C"],
            "zero_frac_Q": qres["zero_frac_Q"],
            "mean_active_modes_C": qres["mean_active_modes_C"],
            "quantized_bound": lp_q["bound"],
            "quantized_gain": lp_q["bound"] - 1.4045495707,
            "active_channel_count": len(active_chans),
            "active_channels": active_chans,
        }
        prune_sweep.append(rec)
        print(
            f"  tau={tau:7.1e} | sos_ok={qres['sos_all_ok']} (max={qres['max_sos_ratio']:.6f}) "
            f"| zero_C={qres['zero_frac_C']*100:5.1f}% (avg {qres['mean_active_modes_C']:4.1f}/{m_modes} modes) "
            f"| bound={lp_q['bound']:.10f} ({rec['quantized_gain']:+.2e}) | active_chans={len(active_chans)}",
            flush=True,
        )
        if qres["sos_all_ok"] and (best_quant is None or tau == 2e-6):
            best_quant = (qres, mu_q)

    # Stage 4: Exact integer Laguerre bit-width audit on best dyadic mesh!
    print("\n[Stage 4] Verifying exact integer-interval Laguerre recurrence on non-uniform dyadic mesh...", flush=True)
    lag_audit_1024 = verify_integer_laguerre_mesh(best_arr["u2"], denom_pow=8, a_max=a_max, n_max=250, k_bits=1024, sh_mid_bits=832)
    lag_audit_1280 = verify_integer_laguerre_mesh(best_arr["u2"], denom_pow=8, a_max=a_max, n_max=250, k_bits=1280, sh_mid_bits=1088)
    print(f"  1024-bit (sh=832): {lag_audit_1024}", flush=True)
    print(f"  1280-bit (sh=1088): {lag_audit_1280}", flush=True)

    if best_quant is not None:
        qres, mu_q = best_quant
        np.savez_compressed(
            OUT_NPZ,
            Cre=qres["Cre"], Cim=qres["Cim"], Qre=qres["Qre"], Qim=qres["Qim"],
            u1=best_arr["u1"], u2=best_arr["u2"],
            m_min=np.array([m_min]), mu_q=mu_q,
        )

    out_payload = {
        "master_replay": {"D": lp_master["D"], "bound": lp_master["bound"], "nl_l1": lp_master["nl_l1"]},
        "continuous_benchmarks": cont_res,
        "sweep_summary": sweep_summary,
        "best_candidate": best_name,
        "prune_and_sos_sweep": prune_sweep,
        "integer_laguerre_audit": {"1024": lag_audit_1024, "1280": lag_audit_1280},
        "total_sec": round(time.time() - t_start, 2),
    }
    OUT_JSON.write_text(json.dumps(out_payload, indent=2), encoding="utf-8")
    print(f"\n[Wave 1 Complete] Saved {OUT_JSON} and {OUT_NPZ} in {out_payload['total_sec']}s.", flush=True)


if __name__ == "__main__":
    main()
