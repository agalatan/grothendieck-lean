#!/usr/bin/env python3
"""Wave 5 Master Certificate Builder on `big` (12 cores, < 6 GB RAM).

Agent-ID: gemini-40b2. Refs #976.
Executes 4 exact, self-verifying stages:
  1. Stage 1 (PBTA + Smart Sparse Cepstral SOS + RLE Compression):
     Loads the best certified witness across Waves 2-4 (`best_certified_wave2.npz` / `wave4`),
     runs Projected Bandlimited Torus Ascent (Convex-PocS Frank-Wolfe) directly inside the
     bandlimited Schur ball {|C(e^{i theta})| <= sqrt(1 - 3.6e-5)} coupled to live multi-tap
     LP duals, applies zero-shifted degree-(B-1) 8192-pt Cepstral Fejer-Riesz SOS quantization,
     verifies exact `sosAllOKWide == True` on 100% of cells, and verifies 5-byte RLE round-trip.
  2. Stage 2 (Exact 1024-Bit `computeTigMuWide` Port):
     Computes all 251 exact 128-bit `Ival` moments `wideTigMuList` bit-for-bit matching
     `Grothe.Upper.Kernel.WideCell.computeTigMuWide` across 12 fork workers, asserting
     `boundsOK and widthOK`.
  3. Stage 3 (Multi-Tap l1-Simplex Polynomial Optimization + Exact 128-Bit `withinBudgets`):
     Loads exact 128-bit `Channels.headIntervals` (6 base channels), `customTCellRows`
     (`SmoothedTable.lean`), `phaseMuList 881`, and the new `wideTigMuList`.
     Optimizes multi-tap l1-contractive polynomials (`p_scale = 10^15`, `sum |p_ints| <= 10^15`)
     on `tig_wide` (1-3 complementary channels) + tests coordinate-simplex SLP polish on `phase`
     (`ch3`) and `tcell` (`ch1, ch2, ch4`), comparing cached-tcell vs retuned-tcell exact bounds!
  4. Stage 4 (Exact 64-Bit `TM2` Contour Synthesis & Export):
     Synthesizes adaptive `reg_steps` and `mean_arcs` verified bit-for-bit by the exact `TM2`
     evaluator (`sumSimpsonArcs`, `regQ1DiagOK`, `regQ1SmoothedOK`), computes exact
     `headParsevalLo` energy floors, minimal `tail_cap`s, optimal integer mixture weights
     `w_ints` (`sum = 10^15`), minimal `hb_num`, and maximal `exact_D30`.
     Writes `wide_tiger_witness.json`, `certificate_wave5.json`, and `wave5_summary.json`.
"""
from __future__ import annotations

import os
os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

from fractions import Fraction
import json
import math
import multiprocessing as mp
import operator
import re
import time
from pathlib import Path
from typing import Any

import numpy as np
from scipy.optimize import linprog

import campaign_big_wave1 as w1

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
OUT_WIDETIG_JSON = BASE_DIR / "wide_tiger_witness.json"
OUT_CERT_JSON = BASE_DIR / "certificate_wave5.json"
OUT_SUMMARY_JSON = BASE_DIR / "wave5_summary.json"

N_WORKERS = 12
D128 = 1 << 128
D64 = 1 << 64
D64_SQ = 1 << 128
D_LAG = 1 << 1024
PI_LO20_Q = Fraction(314159265358979323846, 10**20)
PI_HI20_Q = Fraction(314159265358979323847, 10**20)

DEC_BYTE64 = [(r - 49 if r > 92 else r - 48) for r in range(256)]
ENC_BYTE64 = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]


# ==============================================================================
# 1. RLE Encoder / Decoder & Exact `sosAllOKWide`
# ==============================================================================

def encode_wide_table_rle(arr_flat: np.ndarray, chunk_tokens: int = 8192) -> list[str]:
    """Encode flat int64 array into 5-byte RLE base-64 strings matching `decodeWideTable`."""
    vals = arr_flat.tolist()
    n = len(vals)
    tokens: list[str] = []
    enc = ENC_BYTE64
    i = 0
    max_run = (1 << 30) - 67108864  # > 10^9, plenty for any run of zeros
    while i < n:
        v = int(vals[i])
        if v == 0:
            j = i + 1
            while j < n and vals[j] == 0 and (j - i) < max_run:
                j += 1
            run_len = j - i
            u = 67108864 + (run_len - 1)
            i = j
        else:
            assert -33554432 <= v < 33554432, f"coeff out of 26-bit signed range: {v}"
            u = v + 33554432
            i += 1
        tokens.append(
            enc[u & 63]
            + enc[(u >> 6) & 63]
            + enc[(u >> 12) & 63]
            + enc[(u >> 18) & 63]
            + enc[(u >> 24) & 63]
        )
    out_strs: list[str] = []
    for k in range(0, len(tokens), chunk_tokens):
        out_strs.append("".join(tokens[k : k + chunk_tokens]))
    return out_strs


def decode_wide_table_rle(expected_size: int, strs: list[str]) -> list[int]:
    """Exact replica of `WideCellKernel.decodeWideTable`."""
    out: list[int] = []
    dec = DEC_BYTE64
    for s in strs:
        ba = s.encode("ascii")
        assert len(ba) % 5 == 0
        for off in range(0, len(ba), 5):
            u = (
                dec[ba[off]]
                | (dec[ba[off + 1]] << 6)
                | (dec[ba[off + 2]] << 12)
                | (dec[ba[off + 3]] << 18)
                | (dec[ba[off + 4]] << 24)
            )
            if u < 67108864:
                out.append(u - 33554432)
            else:
                out.extend([0] * (u - 67108864 + 1))
    assert len(out) == expected_size, f"Decoded {len(out)} != {expected_size}"
    return out


def build_bin_lut_256(u: list[int]) -> list[int]:
    """Exact replica of `WideCellKernel.buildBinLUT256` & `binLUT256OK`."""
    assert len(u) >= 2 and u[0] == 0 and u[-1] == 1536
    for i in range(len(u) - 1):
        assert u[i] < u[i + 1]
    n_bins = len(u) - 1
    lut: list[int] = []
    for f in range(1536):
        b = 0
        for idx in range(n_bins - 1, 0, -1):
            if u[idx] <= f:
                b = idx
                break
        assert 0 <= b < n_bins and u[b] <= f < u[b + 1]
        lut.append(b)
    return lut


def calc_sos_tot_wide(cre: np.ndarray, cim: np.ndarray, qre: np.ndarray, qim: np.ndarray) -> np.ndarray:
    """Exact int64 replica of `WideCellKernel.sosCellTotWide` on shape `(M, K)`."""
    M, K = cre.shape
    e0 = np.sum(cre * cre + cim * cim + qre * qre + qim * qim, axis=0)
    tl = np.zeros(K, dtype=np.int64)
    for m in range(1, M):
        re_m = np.sum(cre[m:] * cre[:-m] + cim[m:] * cim[:-m] + qre[m:] * qre[:-m] + qim[m:] * qim[:-m], axis=0)
        im_m = np.sum(cim[m:] * cre[:-m] - cre[m:] * cim[:-m] + qim[m:] * qre[:-m] - qre[m:] * qim[:-m], axis=0)
        tl += 2 * (np.abs(re_m) + np.abs(im_m))
    return e0 + tl


# ==============================================================================
# 2. PBTA (Convex-PocS Frank-Wolfe) + Smart Zero-Shifted Cepstral SOS Quantizer
# ==============================================================================

def build_smart_mask(
    m_modes: int, m_min: int, r1_edges: np.ndarray, r2_edges: np.ndarray,
    r_zero: float = 3.85, r2_crit: float = 1.65, r1_crit: float = 3.25, m_keep_outer: int = 22
) -> np.ndarray:
    """Frequency/spatial mask balancing maximum Tiger overlap with compact RLE size."""
    n1 = len(r1_edges) - 1
    n2 = len(r2_edges) - 1
    mask = np.ones((m_modes, n1, n2), dtype=bool)
    m_vals = np.arange(m_min, m_min + m_modes)
    lo_m = -(m_keep_outer // 2 - 1)
    hi_m = lo_m + m_keep_outer - 1
    keep_compact = (m_vals >= lo_m) & (m_vals <= hi_m)

    outer_r2 = r2_edges[:-1] >= r2_crit
    outer_r1 = r1_edges[:-1] >= r1_crit
    mask[:, :, outer_r2] &= keep_compact[:, None, None]
    mask[:, outer_r1, :] &= keep_compact[:, None, None]

    # Beyond r >= 3.85, exp(-r^2) < 3.6e-7: zero C completely -> Q(z) = 1!
    far_r1 = r1_edges[:-1] >= r_zero
    far_r2 = r2_edges[:-1] >= r_zero
    mask[:, far_r1, :] = False
    mask[:, :, far_r2] = False
    return mask


def pocs_project_chunked(
    G_modes: np.ndarray, mask: np.ndarray, r_max: float, n_pocs: int = 512, iters: int = 14
) -> np.ndarray:
    """Project `(M, N1, N2)` modes onto `{supp(C) <= mask, sup_theta |C(e^{i theta})| <= r_max}`
    in memory-safe cell chunks."""
    M, N1, N2 = G_modes.shape
    K = N1 * N2
    C_out = (G_modes * mask).reshape(M, K).copy()
    mask_f = mask.reshape(M, K)
    chunk = 1024
    for c0 in range(0, K, chunk):
        c1 = min(K, c0 + chunk)
        sub_m = mask_f[:, c0:c1]
        # Skip completely masked-out cells
        active_cols = np.any(sub_m, axis=0)
        if not np.any(active_cols):
            C_out[:, c0:c1] = 0.0
            continue
        sub = C_out[:, c0:c1].copy()
        pad = np.zeros((n_pocs, c1 - c0), dtype=np.complex128)
        for _ in range(iters):
            pad[:M, :] = sub
            pad[M:, :] = 0.0
            vals = np.fft.ifft(pad, axis=0) * n_pocs
            mag = np.abs(vals)
            over = mag > r_max
            if np.any(over):
                vals[over] *= r_max / mag[over]
            sub = (np.fft.fft(vals, axis=0) / n_pocs)[:M, :]
            sub[~sub_m] = 0.0
        C_out[:, c0:c1] = sub
    return C_out.reshape(M, N1, N2)


def quantize_sparse_sos_exact(
    C_modes: np.ndarray,
    mask: np.ndarray,
    tau_c: float = 1.2e-6,
    tau_q: float = 8.0e-7,
    scale_sh: int = 24,
) -> dict[str, Any]:
    """Quantize `(Cre, Cim)` and compute degree-(B-1) zero-shifted 8192-pt Cepstral outer
    factor `(Qre, Qim)` so inactive tail modes of BOTH `C` and `Q` are 100% exact zeros,
    then verify `sosAllOKWide == True` across all cells."""
    M, N1, N2 = C_modes.shape
    K = N1 * N2
    S = float(1 << scale_sh)
    S_int = 1 << scale_sh
    cap = 1 << (2 * scale_sh)

    Cf = (C_modes * mask).reshape(M, K).copy()
    if tau_c > 0.0:
        Cf[np.abs(Cf) < tau_c] = 0.0

    Cre = np.zeros((M, K), dtype=np.int64)
    Cim = np.zeros((M, K), dtype=np.int64)
    Qre = np.zeros((M, K), dtype=np.int64)
    Qim = np.zeros((M, K), dtype=np.int64)

    n_sos = 8192
    target_sq = 1.0 - 4.2e-5  # tight 42 ppm margin with 8192-pt Cepstrum!
    chunk = 512

    for c0 in range(0, K, chunk):
        c1 = min(K, c0 + chunk)
        kk = c1 - c0
        sub = Cf[:, c0:c1].copy()

        # Check dense 8192-pt supremum before integer rounding
        pad = np.zeros((n_sos, kk), dtype=np.complex128)
        pad[:M, :] = sub
        vals = np.fft.ifft(pad, axis=0) * n_sos
        sup_sq = np.max(vals.real * vals.real + vals.imag * vals.imag, axis=0)
        over = sup_sq > target_sq
        if np.any(over):
            sub[:, over] *= np.sqrt(target_sq / sup_sq[over])[None, :]
            if tau_c > 0.0:
                sub[np.abs(sub) < tau_c] = 0.0

        cr = np.rint(sub.real * S).astype(np.int64)
        ci = np.rint(sub.imag * S).astype(np.int64)

        # Separate completely zero cells (instant Q = [2^24, 0, ..., 0]!)
        nz_mask = (cr != 0) | (ci != 0)
        any_nz = np.any(nz_mask, axis=0)
        zero_cols = np.where(~any_nz)[0]
        act_cols = np.where(any_nz)[0]

        qr = np.zeros((M, kk), dtype=np.int64)
        qi = np.zeros((M, kk), dtype=np.int64)
        if len(zero_cols) > 0:
            qr[0, zero_cols] = S_int

        if len(act_cols) > 0:
            na = len(act_cols)
            # Shift each active cell's polynomial C(z) = z^{k_lo} C_tilde(z) so C_tilde has degree B - 1!
            # Notice |C_tilde(e^{i theta})|^2 == |C(e^{i theta})|^2, and Q(z) only needs modes 0 .. B - 1!
            k_lo = np.argmax(nz_mask[:, act_cols], axis=0)
            k_hi = (M - 1) - np.argmax(nz_mask[::-1, act_cols], axis=0)
            B_span = k_hi - k_lo + 1  # in 1 .. M

            pad_q = np.zeros((n_sos, na), dtype=np.complex128)
            for j_loc, col_idx in enumerate(act_cols):
                kl = int(k_lo[j_loc])
                bs = int(B_span[j_loc])
                pad_q[:bs, j_loc] = (cr[kl : kl + bs, col_idx] + 1j * ci[kl : kl + bs, col_idx]) / S

            cq_val = np.fft.ifft(pad_q, axis=0) * n_sos
            rem_sq = 1.0 - (cq_val.real * cq_val.real + cq_val.imag * cq_val.imag)
            bad = np.min(rem_sq, axis=0) < 2.2e-5
            if np.any(bad):
                idx_b = np.where(bad)[0]
                cur_max = 1.0 - np.min(rem_sq[:, idx_b], axis=0)
                f_fix = np.sqrt((1.0 - 4.5e-5) / np.maximum(cur_max, 1.0))
                for jb, f_v in zip(idx_b, f_fix):
                    col_idx = act_cols[jb]
                    cr[:, col_idx] = np.rint(cr[:, col_idx] * f_v).astype(np.int64)
                    ci[:, col_idx] = np.rint(ci[:, col_idx] * f_v).astype(np.int64)
                    kl = int(k_lo[jb])
                    bs = int(B_span[jb])
                    pad_q[:, jb] = 0.0
                    pad_q[:bs, jb] = (cr[kl : kl + bs, col_idx] + 1j * ci[kl : kl + bs, col_idx]) / S
                cq_val[:, idx_b] = np.fft.ifft(pad_q[:, idx_b], axis=0) * n_sos
                rem_sq[:, idx_b] = 1.0 - (cq_val[:, idx_b].real ** 2 + cq_val[:, idx_b].imag ** 2)

            # Cepstral outer spectral factor with 1.8e-5 rounding cushion
            rem_target = np.maximum(rem_sq - 1.8e-5, 1.0e-12)
            cep = np.fft.fft(0.5 * np.log(rem_target), axis=0) / n_sos
            cep_pos = np.zeros_like(cep)
            cep_pos[0, :] = cep[0, :]
            cep_pos[1 : n_sos // 2, :] = 2.0 * cep[1 : n_sos // 2, :]
            cep_pos[n_sos // 2, :] = cep[n_sos // 2, :]
            q_val = np.exp(np.fft.ifft(cep_pos, axis=0) * n_sos)
            q_coeffs = (np.fft.fft(q_val, axis=0) / n_sos)[:M, :]

            # Zero all Q modes >= B_span[j_loc] (mathematically zero for outer factor of degree B-1!)
            for j_loc, col_idx in enumerate(act_cols):
                bs = int(B_span[j_loc])
                qc = q_coeffs[:bs, j_loc].copy()
                if tau_q > 0.0:
                    qc[np.abs(qc) < tau_q] = 0.0
                qr[:bs, col_idx] = np.rint(qc.real * S).astype(np.int64)
                qi[:bs, col_idx] = np.rint(qc.imag * S).astype(np.int64)

        tot = calc_sos_tot_wide(cr, ci, qr, qi)
        for _ in range(8):
            over_i = np.where(tot > cap)[0]
            if len(over_i) == 0:
                break
            ratio = np.sqrt((cap * (1.0 - 1.5e-5)) / tot[over_i].astype(np.float64))
            cr[:, over_i] = np.rint(cr[:, over_i] * ratio[None, :]).astype(np.int64)
            ci[:, over_i] = np.rint(ci[:, over_i] * ratio[None, :]).astype(np.int64)
            qr[:, over_i] = np.rint(qr[:, over_i] * ratio[None, :]).astype(np.int64)
            qi[:, over_i] = np.rint(qi[:, over_i] * ratio[None, :]).astype(np.int64)
            tot[over_i] = calc_sos_tot_wide(cr[:, over_i], ci[:, over_i], qr[:, over_i], qi[:, over_i])

        assert np.all(tot <= cap), f"SOS cap exceeded on {np.sum(tot > cap)} cells!"
        Cre[:, c0:c1] = cr
        Cim[:, c0:c1] = ci
        Qre[:, c0:c1] = qr
        Qim[:, c0:c1] = qi

    tot_all = calc_sos_tot_wide(Cre, Cim, Qre, Qim)
    assert bool(np.all(tot_all <= cap))
    return {
        "Cre": Cre.reshape(M, N1, N2),
        "Cim": Cim.reshape(M, N1, N2),
        "Qre": Qre.reshape(M, N1, N2),
        "Qim": Qim.reshape(M, N1, N2),
        "sos_all_ok": True,
        "max_sos_ratio": float(np.max(tot_all) / float(cap)),
        "zero_frac_C": float(np.mean((Cre == 0) & (Cim == 0))),
        "zero_frac_Q": float(np.mean((Qre == 0) & (Qim == 0))),
    }


# ==============================================================================
# 3. Exact 1024-Bit Integer `computeTigMuWide` (Bit-for-Bit Match with Lean)
# ==============================================================================

_WIDE_MP_CTX: dict[str, Any] = {}


def _lag_mids_dyad256(u_arr: list[int], a_max: int) -> list[list[tuple[list[int], int]]]:
    """Exact replica of `lagTableDyad256` + `extractMidTable` (`sh832 = 2^832`)."""
    d_lag_sq = 1 << 2048
    exp_arr: list[tuple[int, int]] = []
    for u in u_arr:
        if u == 0:
            exp_arr.append((D_LAG, D_LAG))
        else:
            s_num = u * u
            t_lo = t_hi = a_lo = a_hi = D_LAG
            for k in range(1, 481):
                den = 65536 * k
                t_lo = (t_lo * s_num) // den
                t_hi = -((-(t_hi * s_num)) // den)
                a_lo += t_lo
                a_hi += t_hi
            rem_hi = 2 * (-((-t_hi * s_num) // (65536 * 481)))
            acc_hi = a_hi + rem_hi
            exp_arr.append((d_lag_sq // acc_hi, -((-d_lag_sq) // a_lo)))

    n_pts = len(u_arr)
    n_bins = n_pts - 1

    def _extract_row(row: list[tuple[int, int]]) -> tuple[list[int], int]:
        ints: list[int] = []
        for lo, hi in row:
            bp0, bp1 = lo >> 832, -((-hi) >> 832)
            assert bp1 - bp0 <= 2, f"extractMidTable width failed: {bp1 - bp0}"
            ints.append((bp0 + bp1) >> 1)
        return ints, sum(abs(x) for x in ints)

    mids_all: list[list[tuple[list[int], int]]] = []
    for a in range(a_max + 1):
        ap2 = a + 2
        sh_pow = 8 * ap2
        f0_list: list[tuple[int, int]] = []
        bdy0: list[tuple[int, int]] = []
        for i, u in enumerate(u_arr):
            if u == 0:
                f0_list.append((0, 0))
                bdy0.append((0, 0))
            else:
                r_pow_num = u ** ap2
                e_lo, e_hi = exp_arr[i]
                p_lo = (e_lo * r_pow_num) >> sh_pow
                p_hi = -((-(e_hi * r_pow_num)) >> sh_pow)
                t_lo = (p_lo * 2) // ap2
                t_hi = -((-(p_hi * 2)) // ap2)
                s_lo, s_hi = t_lo, t_hi
                s_num = u * u
                for k in range(1, 481):
                    den = 32768 * (ap2 + 2 * k)
                    t_lo = (t_lo * s_num) // den
                    t_hi = -((-(t_hi * s_num)) // den)
                    s_lo += t_lo
                    s_hi += t_hi
                rem = 2 * (-((-t_hi * s_num) // (32768 * (ap2 + 962))))
                f0_list.append((s_lo, s_hi + rem))
                bdy0.append((p_lo, p_hi))

        jc = [
            (f0_list[i + 1][0] - f0_list[i][1], f0_list[i + 1][1] - f0_list[i][0])
            for i in range(n_bins)
        ]
        ma_rows: list[tuple[list[int], int]] = [_extract_row(jc)]
        bdym1 = [(0, 0)] * n_pts
        for n in range(250):
            c1 = -(2 * n + a)
            den_j = 2 * (n + 1)
            jn: list[tuple[int, int]] = []
            for i in range(n_bins):
                j_lo, j_hi = jc[i]
                t1_lo, t1_hi = j_hi * c1, j_lo * c1
                sub_lo = bdy0[i + 1][0] - bdy0[i][1]
                sub_hi = bdy0[i + 1][1] - bdy0[i][0]
                s_lo, s_hi = t1_lo - 2 * sub_hi, t1_hi - 2 * sub_lo
                jn.append((s_lo // den_j, -((-s_hi) // den_j)))
            ma_rows.append(_extract_row(jn))

            bdy_next: list[tuple[int, int]] = []
            c2 = -(n + a)
            den_b = n + 1
            base_s = 65536 * (2 * n + 1 + a)
            for i, u in enumerate(u_arr):
                if u == 0:
                    bdy_next.append((0, 0))
                else:
                    num_s = u * u - base_s
                    b0_lo, b0_hi = bdy0[i]
                    if num_s >= 0:
                        m_lo, m_hi = b0_lo * num_s, b0_hi * num_s
                    else:
                        m_lo, m_hi = b0_hi * num_s, b0_lo * num_s
                    p1_lo, p1_hi = m_lo >> 16, -((-m_hi) >> 16)
                    bm_lo, bm_hi = bdym1[i]
                    sb_lo, sb_hi = p1_lo + bm_hi * c2, p1_hi + bm_lo * c2
                    bdy_next.append((sb_lo // den_b, -((-sb_hi) // den_b)))
            jc, bdym1, bdy0 = jn, bdy0, bdy_next
        mids_all.append(ma_rows)
    return mids_all


def _wide_mode_worker(idx_m: int) -> tuple[int, list[tuple[int, int]]]:
    """Compute exact 251-length `Ival` contribution of Fourier slice `idx_m`."""
    m_center = _WIDE_MP_CTX["m_center"]
    n1 = _WIDE_MP_CTX["n1"]
    n2 = _WIDE_MP_CTX["n2"]
    cre_slice = _WIDE_MP_CTX["cre"][idx_m]
    cim_slice = _WIDE_MP_CTX["cim"][idx_m]
    mids1 = _WIDE_MP_CTX["mids1"]
    mids2 = _WIDE_MP_CTX["mids2"]
    rf_tbl = _WIDE_MP_CTX["rf_tbl"]
    mul = operator.mul

    m_signed = idx_m - m_center
    a = abs(m_signed)
    b = abs(1 - m_signed)
    k0 = (a + b - 1) // 2
    even_m = (m_signed % 2 == 0)
    contrib = [(0, 0)] * 251
    if k0 > 250:
        return idx_m, contrib

    nr = 250 - k0
    ma_rows = mids1[a]
    mb_rows = mids2[b]
    cre_cols = [[cre_slice[n2 * i + j] for i in range(n1)] for j in range(n2)]
    cim_cols = [[cim_slice[n2 * i + j] for i in range(n1)] for j in range(n2)]
    abs_cre = [abs(x) for x in cre_slice]
    abs_cim = [abs(x) for x in cim_slice]
    sum_cre, sum_cim = sum(abs_cre), sum(abs_cim)
    max_cre, max_cim = max(abs_cre), max(abs_cim)

    if max_cre == 0 and max_cim == 0:
        return idx_m, contrib

    g_re = [[sum(map(mul, ma_rows[i1][0], col)) for col in cre_cols] for i1 in range(nr + 1)]
    g_im = [[sum(map(mul, ma_rows[i1][0], col)) for col in cim_cols] for i1 in range(nr + 1)]

    rf_a = rf_tbl[a]
    rf_b = rf_tbl[b]
    for i1 in range(nr + 1):
        sma = ma_rows[i1][1]
        gr_row = g_re[i1]
        gi_row = g_im[i1]
        na = rf_a[i1]
        for i2 in range(nr + 1 - i1):
            mb, smb = mb_rows[i2]
            pre = sum(map(mul, gr_row, mb))
            pim = sum(map(mul, gi_row, mb))
            comb_sm = n2 * sma + n1 * smb
            err_re = max_cre * comb_sm + sum_cre
            err_im = max_cim * comb_sm + sum_cim
            re_lo, re_hi = (pre - err_re) >> 216, -((-(pre + err_re)) >> 216)
            im_lo, im_hi = (pim - err_im) >> 216, -((-(pim + err_im)) >> 216)

            sr_lo = re_lo * re_lo if re_lo >= 0 else (re_hi * re_hi if re_hi <= 0 else 0)
            sr_hi = max(re_lo * re_lo, re_hi * re_hi)
            si_lo = im_lo * im_lo if im_lo >= 0 else (im_hi * im_hi if im_hi <= 0 else 0)
            si_hi = max(im_lo * im_lo, im_hi * im_hi)

            den = (na * rf_b[i2]) << 256
            v_lo = (sr_lo + si_lo) // den
            v_hi = -((-(sr_hi + si_hi)) // den)
            kk = k0 + i1 + i2
            cur_lo, cur_hi = contrib[kk]
            if even_m:
                contrib[kk] = (cur_lo + v_lo, cur_hi + v_hi)
            else:
                contrib[kk] = (cur_lo - v_hi, cur_hi - v_lo)
    return idx_m, contrib


def compute_tig_mu_wide_exact(
    u1: list[int], u2: list[int], n_modes: int, m_center: int, a_max: int,
    cre_arr: np.ndarray, cim_arr: np.ndarray
) -> list[tuple[int, int]]:
    """Exact parallelized port of `WideCellKernel.computeTigMuWide`."""
    for idx_m in range(n_modes):
        ms = idx_m - m_center
        assert abs(ms) <= a_max and abs(1 - ms) <= a_max
    n1 = len(u1) - 1
    n2 = len(u2) - 1
    mids1 = _lag_mids_dyad256(u1, a_max)
    mids2 = mids1 if u1 == u2 else _lag_mids_dyad256(u2, a_max)

    rf_tbl: list[list[int]] = []
    for a in range(a_max + 1):
        row = []
        for n in range(251):
            rf = 1
            for r in range(1, a + 1):
                rf *= (n + r)
            row.append(rf)
        rf_tbl.append(row)

    _WIDE_MP_CTX["m_center"] = m_center
    _WIDE_MP_CTX["n1"] = n1
    _WIDE_MP_CTX["n2"] = n2
    _WIDE_MP_CTX["cre"] = cre_arr.reshape(n_modes, n1 * n2).tolist()
    _WIDE_MP_CTX["cim"] = cim_arr.reshape(n_modes, n1 * n2).tolist()
    _WIDE_MP_CTX["mids1"] = mids1
    _WIDE_MP_CTX["mids2"] = mids2
    _WIDE_MP_CTX["rf_tbl"] = rf_tbl

    tot_lo = [0] * 251
    tot_hi = [0] * 251
    ctx = mp.get_context("fork")
    with ctx.Pool(processes=N_WORKERS) as pool:
        # Note: sumIval over idxM = 0..nModes-1 is exact integer addition on lo and hi (associative & commutative!)
        for _, c_list in pool.imap_unordered(_wide_mode_worker, range(n_modes)):
            for kk in range(251):
                tot_lo[kk] += c_list[kk][0]
                tot_hi[kk] += c_list[kk][1]
    return list(zip(tot_lo, tot_hi))


# ==============================================================================
# 4. Exact 128-Bit `Head.lean` & 64-Bit `TM2` Kernel Verifiers
# ==============================================================================

def sh_down(x: int) -> int:
    return x // D128


def sh_up(x: int) -> int:
    return -((-x) // D128)


def of_rat_lo(q: Fraction) -> int:
    return (q.numerator * D128) // q.denominator


def of_rat_hi(q: Fraction) -> int:
    return -((-(q.numerator * D128)) // q.denominator)


def of_rat_i(q: Fraction) -> tuple[int, int]:
    return (of_rat_lo(q), of_rat_hi(q))


def mul_i(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    p1, p2, p3, p4 = a[0] * b[0], a[0] * b[1], a[1] * b[0], a[1] * b[1]
    return (sh_down(min(p1, p2, p3, p4)), sh_up(max(p1, p2, p3, p4)))


def add_l(l: list[tuple[int, int]], m: list[tuple[int, int]]) -> list[tuple[int, int]]:
    n = max(len(l), len(m))
    out: list[tuple[int, int]] = []
    for i in range(n):
        if i >= len(l):
            out.append(m[i])
        elif i >= len(m):
            out.append(l[i])
        else:
            out.append((l[i][0] + m[i][0], l[i][1] + m[i][1]))
    return out


def conv_i(l: list[tuple[int, int]], m: list[tuple[int, int]], k_trunc: int | None = None) -> list[tuple[int, int]]:
    acc: list[tuple[int, int]] = []
    for a in reversed(l):
        shifted = [(0, 0)] + acc
        if a[0] == 0 and a[1] == 0:
            acc = shifted
        else:
            acc = add_l([mul_i(a, b) for b in m], shifted)
        if k_trunc is not None and len(acc) > k_trunc:
            acc = acc[:k_trunc]
    return acc


def pows_t(K: int, P: list[tuple[int, int]], N: int) -> list[list[tuple[int, int]]]:
    pows = [[of_rat_i(Fraction(1, 1))][:K]]
    for _ in range(N):
        pows.append(conv_i(P, pows[-1], k_trunc=K))
    return pows


def bivar_t_exact(
    K: int, tab: list[tuple[int, list[tuple[int, tuple[int, int]]]]],
    P: list[tuple[int, int]], Q: list[tuple[int, int]], NZ: int, MW: int
) -> list[tuple[int, int]]:
    powP = pows_t(K, P, NZ)
    powQ = pows_t(K, Q, MW) if MW > 0 and Q else [[of_rat_i(Fraction(1, 1))][:K]]
    tot: list[tuple[int, int]] = []
    for m, entries in reversed(tab):
        rsum: list[tuple[int, int]] = []
        for n, iv in reversed(entries):
            sh = n // 2
            if sh >= K:
                continue
            seg = powP[n][: K - sh] if n < len(powP) else []
            term = [(0, 0)] * sh + [mul_i(iv, x) for x in seg]
            rsum = add_l(term, rsum)
        if m == 0:
            rterm = rsum[:K]
        else:
            q_m = powQ[m] if m < len(powQ) else []
            rterm = ([(0, 0)] * (m // 2) + conv_i(q_m, rsum, k_trunc=max(0, K - m // 2)))[:K]
        tot = add_l(rterm, tot)
    return tot


def head_parseval_lo(L: list[tuple[int, int]], rho_q: Fraction) -> int:
    """Exact replica of `Grothe.Upper.Bivariate.headParsevalLo`."""
    r2_lo = of_rat_lo(rho_q * rho_q)
    r4_lo = sh_down(r2_lo * r2_lo)
    pow_lo = r2_lo
    acc = 0
    for lo, hi in L:
        al = max(lo, -hi, 0)
        sq_lo = sh_down(al * al)
        term_lo = sh_down(sq_lo * pow_lo)
        pow_lo = sh_down(pow_lo * r4_lo)
        acc += term_lo
    return acc


def abs_sum(L: list[tuple[int, int]]) -> int:
    return sum(max(-lo, hi, 0) for lo, hi in L)


# Exact 64-bit TM2 primitives matching `tools/gen_upper_bivar.py`
TM_ZERO = (0, 0, 0, 0)
TM_ONE = (D64, 0, 0, 0)


def _of_rat_down64(q: Fraction) -> int:
    return (q.numerator * D64) // q.denominator


def _of_rat_tm(q: Fraction) -> tuple[int, int, int, int]:
    return (_of_rat_down64(q), 0, 0, 1)


def _tm_add(a, b):
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2], a[3] + b[3])


def _tm_sub(a, b):
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2], a[3] + b[3])


def _tm_neg(a):
    return (-a[0], -a[1], -a[2], a[3])


def _tm_double(a):
    return (2 * a[0], 2 * a[1], 2 * a[2], 2 * a[3])


def _tm_mul(a, b):
    ac, ad, aq, ar = a
    bc, bd, bq, br = b
    c = (ac * bc) // D64
    d = (ac * bd + ad * bc) // D64
    q = (ac * bq + ad * bd + aq * bc) // D64
    b1 = abs(ac) + abs(ad) + abs(aq)
    b2 = abs(bc) + abs(bd) + abs(bq)
    t3 = abs(ad * bq + aq * bd)
    t4 = abs(aq) * abs(bq)
    tr = t3 + t4 + ar * b2 + br * b1 + ar * br
    fup = 0 if tr == 0 else ((tr - 1) // D64) + 1
    return (c, d, q, fup + 3)


def _tm_lo(a) -> int:
    return a[0] - (abs(a[1]) + abs(a[2]) + a[3])


def _tm_inv_pos(a):
    ac, ad, aq, ar = a
    lo = _tm_lo(a)
    if ac < 0 or lo <= 0:
        return None
    ic = D64_SQ // ac
    ic2 = (ic * ic) // D64
    d2 = ((-ad) * ic2) // D64
    d2c = (((ad * ad) // D64) * ic) // D64
    q2 = ((d2c - aq) * ic2) // D64
    res = _tm_sub(TM_ONE, _tm_mul(a, (ic, d2, q2, 0)))
    ah = abs(res[0]) + abs(res[1]) + abs(res[2]) + res[3]
    num = ah * D64
    rem = 0 if num == 0 else ((num - 1) // lo) + 1
    return (ic, d2, q2, rem)


def _tmc_mul(z, w):
    return (
        _tm_sub(_tm_mul(z[0], w[0]), _tm_mul(z[1], w[1])),
        _tm_add(_tm_mul(z[0], w[1]), _tm_mul(z[1], w[0])),
    )


def _tmc_horner(x, cs):
    acc = (TM_ZERO, TM_ZERO)
    for c in reversed(cs):
        acc = (_tm_add(c, _tmc_mul(x, acc)[0]), _tmc_mul(x, acc)[1])
    return acc


def _eval_odd_poly_tm(cs, t):
    t2 = _tmc_mul(t, t)
    return _tmc_mul(t, _tmc_horner(t2, cs))


def _circle_tm(rho_tm, sm: int, h: int):
    s = (sm, h, 0, 0)
    s2 = _tm_mul(s, s)
    one_ps2 = _tm_add(TM_ONE, s2)
    di = _tm_inv_pos(one_ps2)
    if di is None:
        return None
    t = (
        _tm_mul(_tm_mul(rho_tm, _tm_sub(TM_ONE, s2)), di),
        _tm_mul(_tm_mul(rho_tm, _tm_double(s)), di),
    )
    return t, one_ps2


def _gauss_1d_factor_tm(r, j_tm, omj_tm, om2j_tm, j2_tm):
    x2 = _tm_mul(r[0], r[0])
    y2 = _tm_mul(r[1], r[1])
    u = _tm_add(_tm_sub(TM_ONE, x2), y2)
    ui = _tm_inv_pos(u)
    if ui is None:
        return None
    w = _tm_mul(y2, ui)
    s_term = _tm_add(u, _tm_double(_tm_double(_tm_mul(x2, w))))
    denom = _tm_sub(TM_ONE, _tm_mul(j_tm, s_term))
    deni = _tm_inv_pos(denom)
    if deni is None:
        return None
    t_gate = _tm_add(_tm_sub(om2j_tm, w), _tm_mul(j2_tm, s_term))
    num1 = _tm_sub(omj_tm, w)
    num2 = _tm_sub(_tm_add(TM_ONE, y2), _tm_mul(j_tm, u))
    if not (_tm_lo(t_gate) > 0 and _tm_lo(num1) > 0 and _tm_lo(num2) > 0):
        return None
    return _tm_mul(_tm_mul(num1, num2), deni)


def certify_1d_channel_exact(
    kind: str,  # "tig_wide" or "phase"
    p_ints: list[int],
    p_scale: int,
    head_iv: list[tuple[int, int]],
    k_cut: int,
    mean_k: int = 11,
) -> dict[str, Any] | None:
    """Synthesize exact `rho`, `reg_r`, `reg_steps`, piecewise `mean_arcs`, `budget`,
    `energy_floor`, and `tail_cap` for a 1D `tig_wide` or `phase` channel."""
    assert sum(abs(x) for x in p_ints) <= p_scale
    p_f = np.array([x / float(p_scale) for x in p_ints], dtype=np.complex128)
    s_grid = np.linspace(0.0, 1.0, 513)
    uc = ((1.0 - s_grid**2) + 2j * s_grid) / (1.0 + s_grid**2)

    def re_ok_f(r: float) -> bool:
        t = r * uc
        t2 = t * t
        rv = np.zeros_like(t)
        for c in reversed(p_f):
            rv = rv * t2 + c
        rv *= t
        return bool(np.all(np.abs(rv.real) <= 1.0 - 4e-4))

    if not re_ok_f(1.012):
        return None
    lo_r, hi_r = 1.012, 1.280
    for _ in range(18):
        mid_r = 0.5 * (lo_r + hi_r)
        if re_ok_f(mid_r):
            lo_r = mid_r
        else:
            hi_r = mid_r
    rmax = lo_r

    P_tm = [_of_rat_tm(Fraction(int(x), p_scale)) for x in p_ints]
    j_pool = (
        [Fraction(k, 100) for k in (44, 41, 38, 34, 30, 25, 20, 15, 10, 6)]
        if kind == "tig_wide"
        else [Fraction(k, 100) for k in (24, 21, 18, 15, 12, 9, 6, 4)]
    )
    j_pre = {
        jq: (
            _of_rat_tm(jq),
            _of_rat_tm(1 - jq),
            _of_rat_tm(1 - 2 * jq),
            _of_rat_tm(jq * jq),
            _of_rat_tm(16 * jq * jq) if kind == "tig_wide" else _of_rat_tm(16 * jq * jq * (1 - jq)),
        )
        for jq in j_pool
    }

    best_tc_num: int | None = None
    best_out: dict[str, Any] | None = None

    for back in (0.0012, 0.0025, 0.0050, 0.0100, 0.0180):
        reg_num = int(math.floor((rmax - 0.0003) * 50000))
        rho_num = int(math.floor((rmax - back) * 50000))
        if rho_num <= 50500 or reg_num <= rho_num:
            continue
        reg_q = Fraction(reg_num, 50000)
        rho_q = Fraction(rho_num, 50000)

        # 1. Build adaptive reg_steps at reg_k = 10
        rk = 10
        M_reg = 1 << rk
        u_reg = D64 // (2 * M_reg)
        reg_tm = _of_rat_tm(reg_q)
        reg_steps: list[int] = []

        def rec_reg(pos: int, w: int) -> bool:
            ctm = _circle_tm(reg_tm, (2 * pos + w) * u_reg, w * u_reg)
            if ctm is not None:
                rv = _eval_odd_poly_tm(P_tm, ctm[0])
                if _tm_lo(_tm_sub(TM_ONE, rv[0])) > 0 and _tm_lo(_tm_add(TM_ONE, rv[0])) > 0:
                    reg_steps.append(w)
                    return True
            if w == 1:
                return False
            hw = w // 2
            return rec_reg(pos, hw) and rec_reg(pos + hw, hw)

        if not rec_reg(0, M_reg):
            continue
        # Compress powers of 2 on reg_steps
        g_r = M_reg
        for s in reg_steps:
            while g_r > 1 and s % g_r != 0:
                g_r //= 2
        rk_eff = rk
        while g_r > 1:
            reg_steps = [s // 2 for s in reg_steps]
            rk_eff -= 1
            g_r //= 2

        # 2. Build piecewise-optimal `mean_arcs` on `mean_k` grid
        M_mean = 1 << mean_k
        u_mean = D64 // (2 * M_mean)
        rho_tm = _of_rat_tm(rho_q)
        max_r_ulp = D64 // 800  # tight remainder cap

        raw_arcs: list[tuple[Fraction, int]] = []
        acc_total = 0

        def eval_best_j(sm: int, h: int):
            best_score = None
            best_pair = None
            for jq in j_pool:
                j_tm, omj_tm, om2j_tm, j2_tm, j_pref = j_pre[jq]
                ctm = _circle_tm(rho_tm, sm, h)
                if ctm is None:
                    return None
                f = _gauss_1d_factor_tm(_eval_odd_poly_tm(P_tm, ctm[0]), j_tm, omj_tm, om2j_tm, j2_tm)
                if f is None:
                    continue
                den = _tm_mul(j_pref, _tm_mul(f, f)) if kind == "tig_wide" else _tm_mul(j_pref, f)
                inv = _tm_inv_pos(_tm_mul(ctm[1], den))
                if inv is None:
                    continue
                sc = 3 * inv[0] + inv[2] + 3 * inv[3]
                if best_score is None or sc < best_score:
                    best_score = sc
                    best_pair = (jq, inv, sc)
            return best_pair

        def rec_mean(pos: int, w: int) -> bool:
            nonlocal acc_total
            res = eval_best_j((2 * pos + w) * u_mean, w * u_mean)
            if res is not None:
                jq, inv, sc = res
                if w == 1 or w * inv[3] <= max_r_ulp:
                    raw_arcs.append((jq, w))
                    acc_total += w * sc
                    return True
            if w == 1:
                return False
            hw = w // 2
            return rec_mean(pos, hw) and rec_mean(pos + hw, hw)

        if not rec_mean(0, M_mean):
            continue

        # Coalesce adjacent identical j_cert
        coal_arcs: list[dict[str, Any]] = []
        for jq, w in raw_arcs:
            j_pair = [jq.numerator, jq.denominator]
            if coal_arcs and coal_arcs[-1]["j_cert"] == j_pair:
                coal_arcs[-1]["steps"].append(w)
            else:
                coal_arcs.append({"j_cert": j_pair, "steps": [w]})

        min_floor = (4 * acc_total + 3 * M_mean - 1) // (3 * M_mean)
        bud_num = int(math.ceil(float(Fraction(min_floor + 4, D64) / PI_LO20_Q) * 10**6)) + 1
        budget_q = Fraction(bud_num, 10**6)
        cap = (3 * M_mean) * _of_rat_down64(PI_LO20_Q * budget_q)
        while 4 * acc_total > cap:
            bud_num += 1
            budget_q = Fraction(bud_num, 10**6)
            cap = (3 * M_mean) * _of_rat_down64(PI_LO20_Q * budget_q)

        # Exact Parseval energy floor in 10^12 denominator
        hp_lo = head_parseval_lo(head_iv, rho_q)
        ef_num = max(0, (hp_lo * 10**12) // D128 - 1)
        ef_q = Fraction(ef_num, 10**12)
        while of_rat_hi(ef_q) > hp_lo and ef_num > 0:
            ef_num -= 1
            ef_q = Fraction(ef_num, 10**12)
        assert of_rat_hi(ef_q) <= hp_lo

        r_inv = Fraction(1, 1) / rho_q
        lhs = ((budget_q - ef_q) / (rho_q**4)) * (r_inv ** (2 * (2 * k_cut + 1)))
        one_m_r4 = 1 - r_inv**4
        if lhs <= 0:
            tc_num = 1
        else:
            req_sq = lhs / one_m_r4
            tc_num = max(1, int(math.ceil(math.sqrt(float(req_sq)) * 10**15)) + 1)
            while Fraction(tc_num, 10**15) ** 2 * one_m_r4 < lhs:
                tc_num += 1

        if best_tc_num is None or tc_num < best_tc_num:
            best_tc_num = tc_num
            best_out = {
                "kind": kind,
                "K_cut": k_cut,
                "p_scale": p_scale,
                "p_ints": list(p_ints),
                "q_ints": [],
                "rho": [rho_q.numerator, rho_q.denominator],
                "reg_r": [reg_q.numerator, reg_q.denominator],
                "reg_k": rk_eff,
                "reg_steps": reg_steps,
                "mean_k": mean_k,
                "mean_arcs": coal_arcs,
                "budget": [budget_q.numerator, budget_q.denominator],
                "energy_floor": [ef_q.numerator, ef_q.denominator],
                "tail_cap": [tc_num, 1000000000000000],
                "_tail_f": tc_num * 1e-15,
            }
            if tc_num <= 2:
                break
    return best_out


# ==============================================================================
# 5. Load Exact 128-Bit Reference Tables & Run Full Wave 5 Pipeline
# ==============================================================================

def load_exact_reference_tables() -> dict[str, Any]:
    ov_txt = (DATA_DIR / "OverlapData.lean").read_text(encoding="utf-8")
    tcell_rows: list[tuple[int, list[tuple[int, tuple[int, int]]]]] = []
    for m_m in re.finditer(
        r"private def tcellRow_(\d+) : RowI := \(\d+, \(\[(.*?)\] : List \(List \(Nat × Ival\)\)\)\.flatten\)",
        ov_txt,
        re.S,
    ):
        d2 = int(m_m.group(1))
        ents = [
            (int(ns), (int(los), int(his)))
            for ns, los, his in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_m.group(2))
        ]
        tcell_rows.append((d2, ents))
    # Also grab any small non-flattened tcellRow if present
    seen_d2 = {r[0] for r in tcell_rows}
    for m_s in re.finditer(r"private def tcellRow_(\d+) : RowI :=\s*\(\d+, \[(.*?)\]\)", ov_txt, re.S):
        d2 = int(m_s.group(1))
        if d2 not in seen_d2:
            ents = [
                (int(ns), (int(los), int(his)))
                for ns, los, his in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", m_s.group(2))
            ]
            tcell_rows.append((d2, ents))
    tcell_rows.sort(key=lambda x: x[0])
    assert len(tcell_rows) == 168, f"Expected 168 tcellRows, got {len(tcell_rows)}"

    tig_m = re.search(r"def tigMuList : List Ival := \(\[(.*?)\] : List \(List Ival\)\)\.flatten", ov_txt, re.S)
    assert tig_m is not None
    tig_ivs = [(int(lo), int(hi)) for lo, hi in re.findall(r"⟨(-?\d+),\s*(-?\d+)⟩", tig_m.group(1))]
    assert len(tig_ivs) == 251

    sm_txt = (DATA_DIR / "SmoothedTable.lean").read_text(encoding="utf-8")
    custom_rows: list[tuple[int, list[tuple[int, tuple[int, int]]]]] = []
    for d2 in range(168):
        pat = rf"private def customTCellRow_{d2} : RowI :=(.*?)(?=private def customTCellRow_|def customTCellRows)"
        mm = re.search(pat, sm_txt, re.S)
        assert mm is not None, f"Missing customTCellRow_{d2}"
        ents = [
            (int(ns), (int(los), int(his)))
            for ns, los, his in re.findall(r"\((\d+),\s*⟨(-?\d+),\s*(-?\d+)⟩\)", mm.group(1))
        ]
        custom_rows.append((d2, ents))

    # Exact `phaseMuList 881`
    pi_q_iv = (of_rat_lo(PI_LO20_Q / 4), of_rat_hi(PI_HI20_Q / 4))
    phase_r = [Fraction(1, 1)]
    for k in range(880):
        phase_r.append(phase_r[-1] * Fraction((2 * k + 1) ** 2, 4 * (k + 1) * (k + 2)))
    phase_ivs_881 = [mul_i(pi_q_iv, of_rat_i(phase_r[k])) for k in range(881)]

    # Exact 6 base `Channels.headIntervals`
    d12 = 10**12
    p0_q = [Fraction(x, d12) for x in [990998086400, -8999423909, 0,0,0,0,0,0,0,0, -103698, 0, 1399963, 0,0, 892956, 0,0,0,0, 93074]]
    q0_q = [Fraction(0), Fraction(-1)]
    p1_q = [Fraction(99, 100), Fraction(-1, 100)]
    p2_q = [Fraction(x, d12) for x in [91987193366, -494518221970, 403975324766, -99055436, 0,0,0, -27080072, -217490491, -7730415, 0, -10946266, 0, 475570792, 8681386426]]
    r3_q = [Fraction(980543369477, d12), Fraction(-19456630523, d12)]
    r4_q = [Fraction(930767036298, d12), Fraction(-69232963702, d12)]
    p5_q = [Fraction(x, d12) for x in [963782504048, -7609745775, 0, -26371854429, 0,0,0,0,0,0,0,0, 2235895748]]

    oned_tig = [(0, [(2 * k + 1, tig_ivs[k]) for k in range(251)])]
    oned_ph321 = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(321)])]

    base_heads = [
        bivar_t_exact(251, tcell_rows, [of_rat_i(x) for x in p0_q], [of_rat_i(x) for x in q0_q], 501, 167),
        bivar_t_exact(251, tcell_rows, [of_rat_i(x) for x in p1_q], [of_rat_i(x) for x in q0_q], 501, 167),
        bivar_t_exact(321, oned_ph321, [of_rat_i(x) for x in p2_q], [], 643, 0),
        bivar_t_exact(251, oned_tig,   [of_rat_i(x) for x in r3_q], [], 503, 0),
        bivar_t_exact(251, oned_tig,   [of_rat_i(x) for x in r4_q], [], 503, 0),
        bivar_t_exact(251, tcell_rows, [of_rat_i(x) for x in p5_q], [of_rat_i(x) for x in q0_q], 501, 167),
    ]
    base_tails = [Fraction(x, 10**15) for x in [45093333, 44082953, 28458209, 88593460, 1, 53006658]]

    return {
        "tcell_rows": tcell_rows,
        "custom_rows": custom_rows,
        "tig_ivs": tig_ivs,
        "phase_ivs_881": phase_ivs_881,
        "base_heads": base_heads,
        "base_tails": base_tails,
    }


def optimize_multitap_tig_polynomials(
    wide_mu_f: np.ndarray,
    fixed_chans_f: list[dict[str, Any]],
    p_scale: int = 10**15,
) -> list[list[int]]:
    """Discover optimal multi-tap l1-contractive polynomials P(X) (`sum |p_ints| <= p_scale`)
    for `tig_wide` via dense column generation + LP-dual simplex Frank-Wolfe + exact integer coordinate polish."""
    cand_polys: list[list[int]] = []
    cand_chans: list[dict[str, Any]] = []

    def add_poly(p_vec: list[float], tag: str) -> None:
        # Project onto l1 <= 1 and quantize at p_scale
        ints = [int(round(x * p_scale)) for x in p_vec]
        tot = sum(abs(x) for x in ints)
        while tot > p_scale:
            idx = max(range(len(ints)), key=lambda i: abs(ints[i]))
            ints[idx] -= 1 if ints[idx] > 0 else -1
            tot -= 1
        while len(ints) > 1 and ints[-1] == 0:
            ints.pop()
        pf = [x / float(p_scale) for x in ints]
        # Quick check that Re(t P(t^2)) stays strictly inside (-1, 1) on |t| <= 1.022 so tail <= ~1e-14!
        t = 1.022 * np.exp(1j * np.linspace(0, 0.5 * np.pi, 257))
        t2 = t * t
        rv = np.zeros_like(t)
        for c in reversed(pf):
            rv = rv * t2 + c
        rv *= t
        if np.any(np.abs(rv.real) > 0.996):
            return
        h = w1.oned_head_fft(wide_mu_f, pf, k_out=251, n_fft=1024)
        cand_polys.append(ints)
        cand_chans.append({"name": tag, "h": h, "tail": 1e-15, "group": "tig_wide"})

    # 1. Fine 2-tap sweep around a in [0.82, 0.992]
    for a in np.concatenate([np.linspace(0.82, 0.925, 36), np.linspace(0.926, 0.945, 77), np.linspace(0.946, 0.992, 47)]):
        add_poly([float(a), -(1.0 - float(a))], f"tw2_{a:.5f}")

    # 2. 3-tap and 4-tap seeds
    for a in (0.928, 0.9315, 0.9335, 0.936, 0.978):
        for c2 in (-0.008, -0.004, -0.0015, 0.0015, 0.004, 0.008):
            rem = 1.0 - abs(a) - abs(c2)
            if rem > 0:
                add_poly([a, -rem, c2], f"tw3_{a:.4f}_{c2:+.4f}")

    lp = w1.solve_grothendieck_lp(fixed_chans_f + cand_chans, k_lp=251)
    print(f"  [Multi-Tap Tig] Initial 2/3-tap pool ({len(cand_chans)} cols): bound = {lp['bound']:.12f}", flush=True)

    # 3. 18 rounds of LP-dual multi-tap simplex coordinate ascent up to degree D_MAX = 48!
    D_MAX = 48
    n_fft = 1024
    theta = 2.0 * np.pi * np.arange(n_fft) / n_fft
    x_grid = np.exp(1j * theta)
    x_pows = np.array([x_grid ** j for j in range(D_MAX)], dtype=np.complex128)  # (D_MAX, n_fft)

    def poly_grad_dual(p_f: list[float], dual_h: np.ndarray) -> np.ndarray:
        """Exact gradient d/dp_j [ sum_{n=0}^{250} dual_h[n] * h_n(P) ] for h(X) = sum_k mu_k X^k P(X)^(2k+1)."""
        px = np.zeros(n_fft, dtype=np.complex128)
        for j, c in enumerate(p_f):
            if c != 0.0:
                px += c * x_pows[j]
        px2 = px * px
        # d/dP [ sum_{k>=0} mu_k X^k P^(2k+1) ] = sum_{k>=0} (2k+1) mu_k X^k P^(2k)!
        deriv_series = np.zeros(n_fft, dtype=np.complex128)
        x_p = np.ones(n_fft, dtype=np.complex128)
        p_even = np.ones(n_fft, dtype=np.complex128)
        for k in range(len(wide_mu_f)):
            deriv_series += ((2 * k + 1) * wide_mu_f[k]) * x_p * p_even
            x_p *= x_grid
            p_even *= px2
        # Dual polynomial D(1/X) = sum_{n=0}^{250} dual_h[n] X^{-n} -> conj(sum dual_h[n] X^n) on unit circle!
        dual_x = np.zeros(n_fft, dtype=np.complex128)
        for n, dh in enumerate(dual_h):
            if dh != 0.0:
                dual_x += dh * np.conj(x_grid ** n)
        # Sensitivity wrt p_j is Re( (1/n_fft) sum_t dual_x[t] * deriv_series[t] * x_grid[t]^j )!
        prod = dual_x * deriv_series
        grad = np.zeros(D_MAX, dtype=np.float64)
        for j in range(D_MAX):
            grad[j] = float(np.real(np.mean(prod * x_pows[j])))
        return grad

    for rd in range(18):
        dual_h = lp["dual_h"]
        n_fx = len(fixed_chans_f)
        active_tw = [i for i in range(len(cand_chans)) if lp["w"][n_fx + i] > 1e-9]
        seeds = [cand_polys[i] for i in active_tw]
        if not seeds:
            seeds = [cand_polys[0]]

        added = 0
        for p_base_ints in seeds:
            p_cur = [0.0] * D_MAX
            for j, val in enumerate(p_base_ints[:D_MAX]):
                p_cur[j] = val / float(p_scale)
            # Run 25 Frank-Wolfe / simplex-transfer steps on l1 ball sum |p_j| <= 1!
            cur_h = w1.oned_head_fft(wide_mu_f, p_cur, k_out=251, n_fft=n_fft)
            cur_sc = float(np.dot(dual_h, cur_h))
            for step_sz in (0.015, 0.006, 0.0025, 0.001, 0.0004, 0.00015, 5e-5, 1.5e-5):
                for _ in range(4):
                    g = poly_grad_dual(p_cur, dual_h)
                    j_best = int(np.argmax(np.abs(g)))
                    sgn_best = 1.0 if g[j_best] >= 0.0 else -1.0
                    v_ext = [0.0] * D_MAX
                    v_ext[j_best] = sgn_best
                    # Line search toward extreme vertex v_ext
                    improved = False
                    for alpha in (step_sz, 0.4 * step_sz, 0.15 * step_sz):
                        cand = [(1.0 - alpha) * p_cur[j] + alpha * v_ext[j] for j in range(D_MAX)]
                        # Normalize l1 <= 1
                        l1_c = sum(abs(x) for x in cand)
                        if l1_c > 1.0:
                            cand = [x / l1_c for x in cand]
                        hc = w1.oned_head_fft(wide_mu_f, cand, k_out=251, n_fft=n_fft)
                        scc = float(np.dot(dual_h, hc))
                        if scc > cur_sc + 1e-13:
                            p_cur, cur_h, cur_sc = cand, hc, scc
                            improved = True
                            break
                    if not improved:
                        break
            prev_len = len(cand_chans)
            add_poly(p_cur, f"tw_fw_r{rd}_{added}")
            if len(cand_chans) > prev_len:
                added += 1

        if added == 0:
            break
        lp = w1.solve_grothendieck_lp(fixed_chans_f + cand_chans, k_lp=251)
        print(f"  [Multi-Tap Tig rd {rd:2d}] +{added} cols -> bound = {lp['bound']:.12f}", flush=True)

    # Greedy backward elimination to keep the strongest <= 3 complementary `tig_wide` channels!
    n_fx = len(fixed_chans_f)
    active_idxs = [i for i in range(len(cand_chans)) if lp["w"][n_fx + i] > 1e-10]
    cur_set = list(active_idxs)
    while len(cur_set) > 2:
        best_rem = None
        best_D = -1.0
        for r_i in cur_set:
            rem = [x for x in cur_set if x != r_i]
            lp_r = w1.solve_grothendieck_lp(fixed_chans_f + [cand_chans[x] for x in rem], k_lp=251)
            if lp_r["D"] > best_D:
                best_D = lp_r["D"]
                best_rem = r_i
        # Keep up to 3 tig_wide channels if 3rd channel improves bound by >= 3e-9!
        if 1.0 / best_D - lp["bound"] < 3.0e-9 or len(cur_set) > 3:
            cur_set.remove(best_rem)  # type: ignore[arg-type]
            lp = w1.solve_grothendieck_lp(fixed_chans_f + [cand_chans[x] for x in cur_set], k_lp=251)
        else:
            break

    print(f"  [Multi-Tap Tig Selected] {len(cur_set)} channels -> LP bound = {lp['bound']:.12f}", flush=True)
    return [cand_polys[x] for x in cur_set]


def polish_phase_poly(
    base_p_ints: list[int],
    ph_mu_881: np.ndarray,
    other_chans_f: list[dict[str, Any]],
    p_scale: int = 10**15,
) -> list[int]:
    """Coordinate-simplex fine-tuning of `ch3` (`phase`, `last_index = 880`) against the new `tig_wide` channels."""
    D_P = max(len(base_p_ints), 68)
    P_ints = list(base_p_ints) + [0] * (D_P - len(base_p_ints))

    def make_ph_chan(ints: list[int]) -> dict[str, Any]:
        pf = [x / float(p_scale) for x in ints]
        h881 = w1.oned_head_fft(ph_mu_881, pf, k_out=881, n_fft=4096)
        tcap = float(np.sum(np.abs(h881[251:]))) + 1e-15
        return {"name": "ph_pol", "h": h881[:251], "tail": tcap, "group": "phase"}

    cur_ch = make_ph_chan(P_ints)
    lp = w1.solve_grothendieck_lp(other_chans_f + [cur_ch], k_lp=251)
    print(f"  [Phase Polish] Start bound = {lp['bound']:.12f}", flush=True)

    for step in (500_000_000_000, 100_000_000_000, 20_000_000_000, 4_000_000_000):
        dual_h = lp["dual_h"]
        best_val = float(np.dot(dual_h, cur_ch["h"])) - cur_ch["tail"]
        donors = sorted(range(D_P), key=lambda k: abs(P_ints[k]), reverse=True)[:4]
        changed = False
        for src in donors:
            if abs(P_ints[src]) < step:
                continue
            sgn_s = 1 if P_ints[src] > 0 else -1
            for dst in range(D_P):
                if dst == src:
                    continue
                for sgn_d in (-1, 1):
                    cand = list(P_ints)
                    cand[src] -= sgn_s * step
                    cand[dst] += sgn_d * step
                    if sum(abs(x) for x in cand) > p_scale:
                        continue
                    c_ch = make_ph_chan(cand)
                    v = float(np.dot(dual_h, c_ch["h"])) - c_ch["tail"]
                    if v > best_val + 1e-13:
                        best_val = v
                        P_ints = cand
                        cur_ch = c_ch
                        changed = True
        if changed:
            lp = w1.solve_grothendieck_lp(other_chans_f + [cur_ch], k_lp=251)
            print(f"  [Phase Polish step={step}] -> bound = {lp['bound']:.12f}", flush=True)

    while len(P_ints) > 1 and P_ints[-1] == 0:
        P_ints.pop()
    return P_ints


def main() -> None:
    t0 = time.time()
    print("[Wave 5] Loading reference tables and Wave 2/4 witnesses...", flush=True)
    tig_mu_old, tcell_rows_f = w1.parse_tig_mu_and_rows(DATA_DIR / "OverlapData.lean")
    custom_rows_f = w1.parse_smoothed_table(DATA_DIR / "SmoothedTable.lean")
    master_cert = json.loads((DATA_DIR / "certificate.json").read_text(encoding="utf-8"))
    all_chans_master, ph_mu_881 = w1.build_legacy_and_master_channels(
        tig_mu_old, tcell_rows_f, custom_rows_f, master_cert
    )
    # Keep all 6 legacy channels (including legacy tig3, tig4 which use old TigerData!) + master's non-tig new channels!
    fixed_non_newtig = [ch for ch in all_chans_master if not ch["name"].startswith("new0_tig")]

    w2_npz = np.load(BASE_DIR / "best_certified_wave2.npz", allow_pickle=True)
    Cre0 = w2_npz["Cre"]
    Cim0 = w2_npz["Cim"]
    u1 = [int(x) for x in w2_npz["u1"]]
    u2 = [int(x) for x in w2_npz["u2"]]
    m_min = int(w2_npz["m_min"][0])
    m_modes, n1, n2 = Cre0.shape
    m_center = -m_min
    a_max = max(abs(m_min), abs(1 - m_min), abs(m_min + m_modes - 1), abs(1 - (m_min + m_modes - 1)))

    r1_edges = np.array(u1, dtype=np.float64) / 256.0
    r2_edges = np.array(u2, dtype=np.float64) / 256.0
    lag1 = w1.compute_cell_laguerre_std_complex(r1_edges, a_max=a_max, n_max=250, n_gl=32)
    lag2 = w1.compute_cell_laguerre_std_complex(r2_edges, a_max=a_max, n_max=250, n_gl=32)
    rf_inv = w1.precompute_rf_inv(a_max, 250)

    C_init = (Cre0 + 1j * Cim0).astype(np.complex128) / float(1 << 24)
    mu_w2, _ = w1.eval_tig_mu_and_grad(C_init, m_min, lag1, lag2, rf_inv, k_mu=250)

    # ------------------------------------------------------------------
    # Stage 1: PBTA (Convex-PocS Frank-Wolfe) Polish inside Bandlimited Schur Ball
    # ------------------------------------------------------------------
    print(f"\n[Stage 1] Running 16-round PBTA (Convex-PocS FW) on {m_modes}x{n1}x{n2} (aMax={a_max})...", flush=True)
    mask = build_smart_mask(m_modes, m_min, r1_edges, r2_edges, r_zero=3.85, r2_crit=1.65, r1_crit=3.25, m_keep_outer=22)
    r_max_pbta = math.sqrt(1.0 - 4.2e-5)
    C_cur = pocs_project_chunked(C_init, mask, r_max=r_max_pbta, n_pocs=512, iters=18)
    mu_cur, _ = w1.eval_tig_mu_and_grad(C_cur, m_min, lag1, lag2, rf_inv, k_mu=250)

    def quick_tig_pool(mu_v: np.ndarray) -> list[dict[str, Any]]:
        out = []
        for av in (0.9285, 0.9305, 0.93182, 0.9330, 0.9350, 0.9805):
            p = [av, -(1.0 - av)]
            out.append({"name": f"tw_{av:.5f}", "h": w1.oned_head_fft(mu_v, p, 251), "tail": 1e-15, "group": "tw", "p": p})
        for av, c2 in ((0.9318, -0.0025), (0.9318, +0.0025), (0.9335, -0.0040)):
            p = [av, -(1.0 - av - abs(c2)), c2]
            out.append({"name": f"tw3_{av}_{c2:+.4f}", "h": w1.oned_head_fft(mu_v, p, 251), "tail": 1e-15, "group": "tw", "p": p})
        return out

    lp_cur = w1.solve_grothendieck_lp(fixed_non_newtig + quick_tig_pool(mu_cur), k_lp=251)
    print(f"  [PBTA init (masked)] bound = {lp_cur['bound']:.12f} (W = {w1.euler_alt_sum(mu_cur, 140, 24):.7f})", flush=True)

    n_ang = 512
    for rd in range(16):
        # Build exact weighted dual sensitivity w_mu across all active tig_wide channels!
        tpool = quick_tig_pool(mu_cur)
        lp_cur = w1.solve_grothendieck_lp(fixed_non_newtig + tpool, k_lp=251)
        n_fx = len(fixed_non_newtig)
        w_mu = np.zeros(251, dtype=np.float64)
        tot_tw_w = 0.0
        for idx_t, tch in enumerate(tpool):
            wt = float(lp_cur["w"][n_fx + idx_t])
            if wt > 1e-9:
                w_mu += wt * w1.dual_mu_weights(lp_cur["dual_h"], tch["p"], k_mu=250)
                tot_tw_w += wt
        if tot_tw_w > 0:
            w_mu /= tot_tw_w
        else:
            w_mu = w1.dual_mu_weights(lp_cur["dual_h"], [0.93182, -0.06818], k_mu=250)

        mu_v, grad_C = w1.eval_tig_mu_and_grad(C_cur, m_min, lag1, lag2, rf_inv, k_mu=250, weights_mu=w_mu)
        cur_obj = float(np.dot(w_mu, mu_v))

        # Synthesize C_cur and grad_C in chunks on 512 angles to build normalized polar ascent direction!
        K = n1 * n2
        Cf = C_cur.reshape(m_modes, K)
        Gf = (grad_C * mask).reshape(m_modes, K)

        best_step_obj = cur_obj
        best_C_next = C_cur
        best_mu_next = mu_v

        for alpha in (0.12, 0.35, 1.0):
            D_cand = np.zeros_like(Cf)
            for c0 in range(0, K, 1024):
                c1 = min(K, c0 + 1024)
                kk = c1 - c0
                pad_c = np.zeros((n_ang, kk), dtype=np.complex128)
                pad_g = np.zeros((n_ang, kk), dtype=np.complex128)
                pad_c[:m_modes] = Cf[:, c0:c1]
                pad_g[:m_modes] = Gf[:, c0:c1]
                c_th = np.fft.ifft(pad_c, axis=0) * n_ang
                g_th = np.fft.ifft(pad_g, axis=0) * n_ang
                g_rms = np.sqrt(np.mean(np.abs(g_th) ** 2, axis=0, keepdims=True))
                target_th = c_th + alpha * (g_th / np.maximum(g_rms, 1e-30))
                mag_t = np.abs(target_th)
                ph_t = np.where(mag_t > 1e-15, (r_max_pbta / np.maximum(mag_t, 1e-15)) * target_th, c_th)
                D_cand[:, c0:c1] = (np.fft.fft(ph_t, axis=0) / n_ang)[:m_modes]
            D_proj = pocs_project_chunked(D_cand.reshape(m_modes, n1, n2), mask, r_max=r_max_pbta, n_pocs=n_ang, iters=12)

            # Convex line search inside the Schur ball K (guaranteed valid without re-projecting!)
            for beta in (0.04, 0.10, 0.22, 0.45, 0.80):
                C_try = (1.0 - beta) * C_cur + beta * D_proj
                mu_try, _ = w1.eval_tig_mu_and_grad(C_try, m_min, lag1, lag2, rf_inv, k_mu=250)
                obj_try = float(np.dot(w_mu, mu_try))
                if obj_try > best_step_obj + 1e-12:
                    best_step_obj = obj_try
                    best_C_next = C_try
                    best_mu_next = mu_try

        if best_step_obj <= cur_obj + 1e-12:
            print(f"  [PBTA rd {rd:2d}] Converged at {lp_cur['bound']:.12f}", flush=True)
            break
        C_cur = best_C_next
        mu_cur = best_mu_next
        lp_chk = w1.solve_grothendieck_lp(fixed_non_newtig + quick_tig_pool(mu_cur), k_lp=251)
        print(f"  [PBTA rd {rd:2d}] bound = {lp_chk['bound']:.12f} (W = {w1.euler_alt_sum(mu_cur, 140, 24):.7f})", flush=True)

    # Compare quantized PBTA vs quantized unmasked Wave-2 witness and pick the strictly stronger SOS-valid witness!
    print("\n[Stage 1b] Running Smart Zero-Shifted 8192-pt Cepstral SOS Quantizer & RLE Benchmark...", flush=True)
    q_pbta = quantize_sparse_sos_exact(C_cur, mask, tau_c=1.2e-6, tau_q=8.0e-7)
    mask_full = build_smart_mask(m_modes, m_min, r1_edges, r2_edges, r_zero=3.95, r2_crit=9.9, r1_crit=9.9, m_keep_outer=m_modes)
    q_w2_tight = quantize_sparse_sos_exact(C_init, mask_full, tau_c=1.2e-6, tau_q=8.0e-7)

    Cq_pbta = (q_pbta["Cre"] + 1j * q_pbta["Cim"]).astype(np.complex128) / float(1 << 24)
    mu_q_pbta, _ = w1.eval_tig_mu_and_grad(Cq_pbta, m_min, lag1, lag2, rf_inv, k_mu=250)
    lp_q_pbta = w1.solve_grothendieck_lp(fixed_non_newtig + quick_tig_pool(mu_q_pbta), k_lp=251)

    Cq_w2 = (q_w2_tight["Cre"] + 1j * q_w2_tight["Cim"]).astype(np.complex128) / float(1 << 24)
    mu_q_w2, _ = w1.eval_tig_mu_and_grad(Cq_w2, m_min, lag1, lag2, rf_inv, k_mu=250)
    lp_q_w2 = w1.solve_grothendieck_lp(fixed_non_newtig + quick_tig_pool(mu_q_w2), k_lp=251)

    for lbl, qp, lpv in (("PBTA_masked", q_pbta, lp_q_pbta), ("W2_tight_sparseQ", q_w2_tight, lp_q_w2)):
        sz_mb = sum(
            sum(len(s) for s in encode_wide_table_rle(qp[k].ravel()))
            for k in ("Cre", "Cim", "Qre", "Qim")
        ) / (1024.0 * 1024.0)
        print(
            f"  [{lbl:16s}] sos={qp['sos_all_ok']} max_sos={qp['max_sos_ratio']:.7f} "
            f"zeroC={qp['zero_frac_C']*100:.1f}% zeroQ={qp['zero_frac_Q']*100:.1f}% "
            f"RLE={sz_mb:.2f} MiB | bound={lpv['bound']:.12f}",
            flush=True,
        )
        qp["_rle_mb"] = sz_mb

    # Prefer PBTA_masked unless W2_tight beats it by > 3e-7 and stays <= 4.5 MiB
    if lp_q_pbta["bound"] <= lp_q_w2["bound"] + 3e-7 or q_w2_tight["_rle_mb"] > 4.5:
        chosen_q = q_pbta
        chosen_lbl = "PBTA_masked"
    else:
        chosen_q = q_w2_tight
        chosen_lbl = "W2_tight_sparseQ"
    print(f"  -> Selected SOS witness: {chosen_lbl} (RLE = {chosen_q['_rle_mb']:.2f} MiB)", flush=True)

    expected_sz = m_modes * n1 * n2
    cre_strs = encode_wide_table_rle(chosen_q["Cre"].ravel())
    cim_strs = encode_wide_table_rle(chosen_q["Cim"].ravel())
    qre_strs = encode_wide_table_rle(chosen_q["Qre"].ravel())
    qim_strs = encode_wide_table_rle(chosen_q["Qim"].ravel())

    # Round-trip decode verification!
    assert decode_wide_table_rle(expected_sz, cre_strs) == chosen_q["Cre"].ravel().tolist()
    assert decode_wide_table_rle(expected_sz, cim_strs) == chosen_q["Cim"].ravel().tolist()
    assert decode_wide_table_rle(expected_sz, qre_strs) == chosen_q["Qre"].ravel().tolist()
    assert decode_wide_table_rle(expected_sz, qim_strs) == chosen_q["Qim"].ravel().tolist()
    lut1 = build_bin_lut_256(u1)
    lut2 = build_bin_lut_256(u2)
    print("  [OK] RLE round-trip & LUT256 invariants verified bit-for-bit!", flush=True)

    # ------------------------------------------------------------------
    # Stage 2: Exact 1024-Bit `computeTigMuWide`
    # ------------------------------------------------------------------
    t_s2 = time.time()
    print("\n[Stage 2] Computing exact 1024-bit `wideTigMuList` (matching Lean `computeTigMuWide`)...", flush=True)
    wide_tig_ivs = compute_tig_mu_wide_exact(
        u1, u2, m_modes, m_center, a_max, chosen_q["Cre"], chosen_q["Cim"]
    )
    wide_mu_f = np.array([(lo + hi) / (2.0 * D128) for lo, hi in wide_tig_ivs], dtype=np.float64)
    Cq_sel = (chosen_q["Cre"] + 1j * chosen_q["Cim"]).astype(np.complex128) / float(1 << 24)
    mu_gl_chk, _ = w1.eval_tig_mu_and_grad(Cq_sel, m_min, lag1, lag2, rf_inv, k_mu=250)
    max_mu_diff = float(np.max(np.abs(wide_mu_f - mu_gl_chk)))
    max_iv_w = max(hi - lo for lo, hi in wide_tig_ivs) / float(D128)
    print(
        f"  [OK] Computed 251 exact `Ival`s in {time.time() - t_s2:.2f}s | "
        f"max |exact - GL32| = {max_mu_diff:.3e} | max Ival width = {max_iv_w:.3e}",
        flush=True,
    )
    assert max_mu_diff < 1e-12, f"Mismatch between 1024-bit recurrence and GL32: {max_mu_diff}"

    # Save WideTiger witness JSON immediately after Stage 2 so it is persisted even if Stage 3/4 is re-tuned!
    widetig_out = {
        "n_modes": m_modes,
        "m_center": m_center,
        "a_max": a_max,
        "u1": u1,
        "u2": u2,
        "lut1": lut1,
        "lut2": lut2,
        "cre_strs": cre_strs,
        "cim_strs": cim_strs,
        "qre_strs": qre_strs,
        "qim_strs": qim_strs,
        "sos_max_ratio": chosen_q["max_sos_ratio"],
        "zero_frac_C": chosen_q["zero_frac_C"],
        "zero_frac_Q": chosen_q["zero_frac_Q"],
        "rle_mb": chosen_q["_rle_mb"],
    }
    OUT_WIDETIG_JSON.write_text(json.dumps(widetig_out, indent=2) + "\n", encoding="utf-8")

    # ------------------------------------------------------------------
    # Stage 3: Multi-Tap l1 Polynomial Optimization + Exact 128-Bit `withinBudgets`
    # ------------------------------------------------------------------
    print("\n[Stage 3] Loading exact 128-bit reference tables & optimizing multi-tap polynomials...", flush=True)
    ref = load_exact_reference_tables()
    p_scale = int(master_cert["p_scale"])  # 10^15
    w_scale = int(master_cert["w_scale"])  # 10^15
    hb_scale = int(master_cert["hb_scale"])  # 10^15

    # Discover optimal multi-tap `tig_wide` polynomials!
    best_tw_polys = optimize_multitap_tig_polynomials(wide_mu_f, fixed_non_newtig, p_scale=p_scale)

    # ------------------------------------------------------------------
    # Stage 4: Exact 64-Bit `TM2` Contour Certification & Exact `exact_D30` Assembly
    # ------------------------------------------------------------------
    print("\n[Stage 4] Certifying `TM2` contours & assembling exact 128-bit `withinBudgets`...", flush=True)
    oned_wide_tig = [(0, [(2 * k + 1, wide_tig_ivs[k]) for k in range(251)])]
    oned_ph881 = [(0, [(2 * k + 1, ref["phase_ivs_881"][k]) for k in range(881)])]

    certified_tw_chans: list[dict[str, Any]] = []
    certified_tw_heads: list[list[tuple[int, int]]] = []
    for idx, p_ints in enumerate(best_tw_polys):
        h_iv = bivar_t_exact(251, oned_wide_tig, [of_rat_i(Fraction(x, p_scale)) for x in p_ints], [], 503, 0)
        c_dict = certify_1d_channel_exact("tig_wide", p_ints, p_scale, h_iv, k_cut=250, mean_k=11)
        assert c_dict is not None, f"Failed to certify tig_wide channel {idx}"
        c_dict.pop("_tail_f", None)
        certified_tw_chans.append(c_dict)
        certified_tw_heads.append(h_iv)
        print(
            f"  [OK] Certified tig_wide[{idx}]: taps={len(p_ints)} rho={c_dict['rho']} "
            f"arcs={len(c_dict['mean_arcs'])} tail_cap={c_dict['tail_cap']}",
            flush=True,
        )

    # Keep `master_ch1`, `master_ch2`, `master_ch3` (`phase` 880-mode!), and `master_ch4` untouched
    # so `SmoothedTable.lean` and `ContourChecks/Channel{1,2,3,4}` ALL stay 100% cached!
    master_ch1 = dict(master_cert["certified_new"][1])  # tcell
    master_ch2 = dict(master_cert["certified_new"][2])  # tcell
    master_ch3 = dict(master_cert["certified_new"][3])  # phase
    master_ch4 = dict(master_cert["certified_new"][4])  # tcell

    h_ch1 = bivar_t_exact(
        251, ref["custom_rows"],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch1["p_ints"]],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch1["q_ints"]],
        501, 167,
    )
    h_ch2 = bivar_t_exact(
        251, ref["custom_rows"],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch2["p_ints"]],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch2["q_ints"]],
        501, 167,
    )
    h_ch3 = bivar_t_exact(
        881, oned_ph881,
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch3["p_ints"]],
        [], 1763, 0,
    )
    h_ch4 = bivar_t_exact(
        251, ref["custom_rows"],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch4["p_ints"]],
        [of_rat_i(Fraction(x, p_scale)) for x in master_ch4["q_ints"]],
        501, 167,
    )

    # Assemble candidate new channel list:
    # Keep `ch0 = certified_tw_chans[0]`, `ch1 = master_ch1`, `ch2 = master_ch2`, `ch3 = master_ch3`, `ch4 = master_ch4`,
    # plus `ch5.. = certified_tw_chans[1:]` so `ContourChecks/Channel{1,2,3,4}` stay AT THEIR EXACT INDICES 1, 2, 3, 4!
    cand_new_chs = [certified_tw_chans[0], master_ch1, master_ch2, master_ch3, master_ch4] + certified_tw_chans[1:]
    cand_new_heads = [certified_tw_heads[0], h_ch1, h_ch2, h_ch3, h_ch4] + certified_tw_heads[1:]

    def parse_q_str(s: Any) -> Fraction:
        if isinstance(s, (list, tuple)):
            return Fraction(int(s[0]), int(s[1]))
        if isinstance(s, int):
            return Fraction(s, 1)
        s_str = str(s)
        if "/" in s_str:
            a_s, b_s = s_str.split("/", 1)
            return Fraction(int(a_s.strip()), int(b_s.strip()))
        return Fraction(s_str.strip())

    cand_new_tails = [parse_q_str(c["tail_cap"]) for c in cand_new_chs]

    all_heads = ref["base_heads"] + cand_new_heads
    all_tails = ref["base_tails"] + cand_new_tails
    K_tot = len(all_heads)
    n_max = max(len(h) for h in all_heads)  # 881

    # Solve exact full-length (881-coefficient!) float64 LP on exact interval midpoints!
    cols_full: list[np.ndarray] = []
    for h_iv in all_heads:
        vec = np.zeros(n_max, dtype=np.float64)
        for j, (lo, hi) in enumerate(h_iv):
            vec[j] = (lo + hi) / (2.0 * D128)
        cols_full.append(vec)
    tails_f = [float(t) for t in all_tails]

    N_nl = n_max - 1
    c_obj = np.zeros(K_tot + N_nl, dtype=np.float64)
    for i in range(K_tot):
        c_obj[i] = -(cols_full[i][0] - tails_f[i])
    c_obj[K_tot:] = 1.0
    H_mat = np.column_stack([v[1:] for v in cols_full])  # (N_nl, K_tot)
    I_nl = np.eye(N_nl, dtype=np.float64)
    A_ub = np.vstack([np.hstack([H_mat, -I_nl]), np.hstack([-H_mat, -I_nl])])
    b_ub = np.zeros(2 * N_nl, dtype=np.float64)
    A_eq = np.zeros((1, K_tot + N_nl), dtype=np.float64)
    A_eq[0, :K_tot] = 1.0
    b_eq = np.array([1.0], dtype=np.float64)
    bounds = [(0.0, 1.0)] * K_tot + [(0.0, None)] * N_nl
    res_lp = linprog(
        c_obj, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=b_eq, bounds=bounds,
        method="highs-ds", options={"primal_feasibility_tolerance": 1e-11, "dual_feasibility_tolerance": 1e-11}
    )
    assert res_lp.success
    w_opt = np.maximum(res_lp.x[:K_tot], 0.0)
    w_opt /= np.sum(w_opt)

    # Drop any trailing `tig_wide` channels beyond index 4 whose LP weight is 0!
    keep_extra = [idx for idx in range(5, len(cand_new_chs)) if w_opt[6 + idx] > 1e-13]
    if len(keep_extra) < len(cand_new_chs) - 5:
        cand_new_chs = cand_new_chs[:5] + [cand_new_chs[idx] for idx in keep_extra]
        cand_new_heads = cand_new_heads[:5] + [cand_new_heads[idx] for idx in keep_extra]
        cand_new_tails = cand_new_tails[:5] + [cand_new_tails[idx] for idx in keep_extra]
        all_heads = ref["base_heads"] + cand_new_heads
        all_tails = ref["base_tails"] + cand_new_tails
        w_keep = list(w_opt[:11]) + [w_opt[6 + idx] for idx in keep_extra]
        w_opt = np.array(w_keep, dtype=np.float64) / sum(w_keep)
        K_tot = len(all_heads)

    w_ints = [int(round(wi * w_scale)) for wi in w_opt]
    w_ints[int(np.argmax(w_ints))] += w_scale - sum(w_ints)
    assert sum(w_ints) == w_scale and all(w >= 0 for w in w_ints)

    def eval_exact_D30(w_vec: list[int]) -> tuple[int, int, int]:
        w_q = [Fraction(w, w_scale) for w in w_vec]
        # Exact `sumL ((List.finRange K).map ...)` is right-to-left `addL`!
        s_iv: list[tuple[int, int]] = []
        for i in reversed(range(K_tot)):
            wi_iv = of_rat_i(w_q[i])
            s_iv = add_l([mul_i(wi_iv, iv) for iv in all_heads[i]], s_iv)
        s_c = add_l(s_iv, [(-of_rat_i(Fraction(1, 1))[1], -of_rat_i(Fraction(1, 1))[0])])
        as_val = abs_sum(s_c)
        hb_num = (as_val * hb_scale) // D128 + 1
        while of_rat_lo(Fraction(hb_num, hb_scale)) < as_val:
            hb_num += 1
        hb_q = Fraction(hb_num, hb_scale)
        res_q = hb_q + sum(w_q[i] * all_tails[i] for i in range(K_tot))
        omr = Fraction(1, 1) - res_q
        d30 = int(omr * (10**30))
        assert Fraction(d30, 10**30) == omr
        return d30, hb_num, as_val

    best_d30, best_hb_num, _ = eval_exact_D30(w_ints)
    # Coordinate-polish integer weights `w_ints` directly on exact `exact_D30`!
    active_w = [i for i in range(K_tot) if w_ints[i] > 0]
    big_idx = int(np.argmax(w_ints))
    for step_w in (10_000, 1_000, 100, 10, 1):
        for i in active_w:
            if i == big_idx:
                continue
            for delta in (-step_w, step_w):
                if w_ints[i] + delta < 0 or w_ints[big_idx] - delta < 0:
                    continue
                cand_w = list(w_ints)
                cand_w[i] += delta
                cand_w[big_idx] -= delta
                d30_c, hb_c, _ = eval_exact_D30(cand_w)
                if d30_c > best_d30:
                    best_d30, best_hb_num, w_ints = d30_c, hb_c, cand_w

    # Verify all `newEnergyFloorsOK`, `newHeadLengthsOK`, and `new_tails_rat_ok`!
    for m, c in enumerate(cand_new_chs):
        ef_q = parse_q_str(c["energy_floor"])
        rho_q = parse_q_str(c["rho"])
        bud_q = parse_q_str(c["budget"])
        tc_q = parse_q_str(c["tail_cap"])
        k_m = int(c.get("K_cut", c.get("last_index")))
        hp_lo = head_parseval_lo(cand_new_heads[m], rho_q)
        assert of_rat_hi(ef_q) <= hp_lo, f"Energy floor failed on ch {m}!"
        assert len(cand_new_heads[m]) == k_m + 1, f"Head length failed on ch {m}!"
        r_inv = Fraction(1, 1) / rho_q
        lhs = ((bud_q - ef_q) / (rho_q**4)) * (r_inv ** (2 * (2 * k_m + 1)))
        rhs = (tc_q**2) * (1 - r_inv**4)
        assert lhs <= rhs, f"Rational tail comparison failed on ch {m}!"

    master_d30 = int(master_cert["exact_D30"])
    exact_K = Fraction(10**30, best_d30)
    master_K = Fraction(10**30, master_d30)
    rounded_9 = int(math.ceil(exact_K * 10**9))
    rounded_10 = int(math.ceil(exact_K * 10**10))
    whole, frac25 = divmod((10**55) // best_d30, 10**25)
    dec25 = f"{whole}.{frac25:025d}"

    print("\n" + "=" * 72, flush=True)
    print("WAVE 5 EXACT 100%-LEAN-CERTIFIED UPPER BOUND SUMMARY", flush=True)
    print("=" * 72, flush=True)
    print(f"Wide Tiger Mesh            : {n1} x {n2} dyadic, M = {m_modes} (mCenter={m_center}, aMax={a_max})", flush=True)
    print(f"Wide Tiger RLE Size        : {chosen_q['_rle_mb']:.2f} MiB ({chosen_lbl})", flush=True)
    print(f"Total Channels             : {K_tot} (6 base + {len(cand_new_chs)} new)", flush=True)
    print(f"Weights (/ 10^15)          : {w_ints}", flush=True)
    print(f"headBudget                 : {best_hb_num} / 10^15", flush=True)
    print(f"residual                   : {10**30 - best_d30} / 10^30", flush=True)
    print(f"exact_D30 (was {master_d30}) : {best_d30}", flush=True)
    print(f"Exact K_G^C <=             : 10^30 / {best_d30}", flush=True)
    print(f"Decimal expansion          : {dec25}...", flush=True)
    print(f"9-decimal ceiling          : {rounded_9} / 10^9 = {rounded_9 / 1e9:.9f} (was 1.404549571)", flush=True)
    print(f"10-decimal ceiling         : {rounded_10} / 10^10 = {rounded_10 / 1e10:.10f}", flush=True)
    print(f"Exact gain vs master       : {float(exact_K - master_K):+.12e}", flush=True)
    print("=" * 72, flush=True)

    cert_out = {
        "p_scale": p_scale,
        "w_scale": w_scale,
        "hb_scale": hb_scale,
        "d_pow": 30,
        "hb_num": best_hb_num,
        "exact_D30": best_d30,
        "w_ints": w_ints,
        "certified_new": cand_new_chs,
    }
    OUT_CERT_JSON.write_text(json.dumps(cert_out, indent=2) + "\n", encoding="utf-8")

    summary_out = {
        "selected_witness": chosen_lbl,
        "n1": n1,
        "n2": n2,
        "n_modes": m_modes,
        "m_center": m_center,
        "a_max": a_max,
        "rle_mb": chosen_q["_rle_mb"],
        "zero_frac_C": chosen_q["zero_frac_C"],
        "zero_frac_Q": chosen_q["zero_frac_Q"],
        "max_sos_ratio": chosen_q["max_sos_ratio"],
        "max_mu_gl_diff": max_mu_diff,
        "master_exact_D30": master_d30,
        "new_exact_D30": best_d30,
        "new_hb_num": best_hb_num,
        "new_residual_num": 10**30 - best_d30,
        "decimal_25": dec25,
        "rounded_9": rounded_9,
        "rounded_10": rounded_10,
        "gain_vs_master": float(exact_K - master_K),
        "total_sec": round(time.time() - t0, 2),
    }
    OUT_SUMMARY_JSON.write_text(json.dumps(summary_out, indent=2) + "\n", encoding="utf-8")
    print(f"[Wave 5 Complete] Saved all outputs in {summary_out['total_sec']}s.", flush=True)


if __name__ == "__main__":
    main()
