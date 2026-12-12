#!/usr/bin/env python3
"""Issue #1277 / #1290 / #1292 / #1294: Emit `CayleyTCellData.lean` (`pMax` up to 72), `WideTigerData.lean`
(`SOS-32`), and exact 1024/1280-bit -> 128-bit `data/upper-bivar/certificate.json` (`K_cut` up to 340).

Consumes `<prefix>_quantized_joint.npz` and `<prefix>_quantized_specs.json` produced by the
40-direction Joint Multi-Kink Subspace Trust-Region SLP campaign (`pr1277_joint_map_slp.py` /
`pr1294_kcut340_slp.py`).

Overlap interval caches (`cay_iv_1277.json`, `wide_iv_1277.json`) are SHA-256 keyed against the
written map data (`CayleyTCellData.lean` / `WideTigerData.lean`), the smoothing Pythagorean tuple
`pyth_final`, and `tools/gen_upper_bivar.py` bytes so resumed optimization runs in the same
directory never reuse stale interval tables.

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import argparse
from fractions import Fraction
import hashlib
import json
import math
import multiprocessing as mp
import os
from pathlib import Path
import re
import sys
import time
import types
from typing import Any, Callable

os.environ.setdefault("OMP_NUM_THREADS", "1")
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("MKL_NUM_THREADS", "1")

import numpy as np

_HERE = Path(__file__).resolve()
REPO_ROOT = _HERE.parents[4] if len(_HERE.parents) >= 5 and (_HERE.parents[4] / "tools/gen_upper_bivar.py").is_file() else (
    _HERE.parents[1] if (_HERE.parents[1] / "tools/gen_upper_bivar.py").is_file() else Path.cwd()
)
CODE_DIR = REPO_ROOT / "research/upper-channels/code/cayley-vortex-fourier11-gemini-40b2"
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(CODE_DIR))
for _stub_name in ("emit_sub140450_lean_cert", "campaign_closed_form_and_tcell", "campaign_big_wave1"):
    if _stub_name not in sys.modules:
        _m = types.ModuleType(_stub_name)
        _m.SmoothMapEngine = None
        _m.dual_bivar_row_weights = None
        sys.modules[_stub_name] = _m

import gen_upper_bivar as gub  # noqa: E402
import campaign_big_wave5_cert as w5  # noqa: E402
import pr1000_wave2_joint_coopt as w2  # noqa: E402
import pr1000_wave3_emit_cert as w3  # noqa: E402
import pr1252_slp_coopt as p1252  # noqa: E402
import pr1257_basis_slp_coopt as p1257  # noqa: E402

P_SCALE = 10**15
W_SCALE = 10**15
HB_SCALE = 10**15
D128 = 1 << 128
ENC_CHAR64 = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]


def build_bin_lut_256(u_arr: list[int]) -> list[int]:
    n_bins = len(u_arr) - 1
    lut: list[int] = []
    b = 0
    for q in range(1536):
        while b + 1 < n_bins and u_arr[b + 1] <= q:
            b += 1
        lut.append(b)
    return lut


def encode_wide_table32_rle(flat_arr: np.ndarray, chunk_tokens: int = 8192) -> list[str]:
    toks: list[str] = []
    enc = ENC_CHAR64
    arr = flat_arr.tolist()
    n = len(arr)
    i = 0
    max_run = (1 << 36) - 34359738368
    while i < n:
        v = int(arr[i])
        if v == 0:
            j = i + 1
            while j < n and arr[j] == 0 and (j - i) < max_run:
                j += 1
            run = j - i
            u = 34359738368 + (run - 1)
            i = j
        else:
            u = v + 17179869184
            assert 0 <= u < 34359738368, f"value {v} out of RLE32 range"
            i += 1
        toks.append("".join(enc[(u >> (6 * b)) & 63] for b in range(6)))
    return ["".join(toks[k : k + chunk_tokens]) for k in range(0, len(toks), chunk_tokens)]


def emit_cayley_tcell_data_lean(u_tc: list[int], w_mat32: list[list[list[int]]]) -> str:
    lut = build_bin_lut_256(u_tc)
    p_max = len(w_mat32[0])
    tot_ints = 7 * p_max * p_max

    def fmt_nat_arr(name: str, vals: list[int]) -> list[str]:
        out = [f"def {name} : Array Nat := #["]
        out.append(gub.wrap_list([str(x) for x in vals], indent="  ", width=96))
        out.append("]")
        return out

    lines = [
        "import Grothe.Upper.Kernel.CayleyCellKernel",
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Closed-form rational-Chebyshev `Alg-K1` bivariate cell parameters (`CayleyTCellData`)",
        "",
        f"Stores the dyadic radial mesh `cayleyTCellU` and the `7 × {p_max} × {p_max} = {tot_ints:,}` integer",
        "Chebyshev harmonic coefficients `cayleyWMat32` generating `cayleyHarm16` (`|Θ(w)| ≤ 1`)",
        "for the algebraic unit-disk Cayley polynomial `ph(z₁) (1 + i Θ(w))² (1 - Θ(w)²)`,",
        "with zero Fejér–Riesz SOS witness and zero base-64 blobs.",
        "",
        "Agent-ID: gemini-fc45",
        "-/",
        "",
        "namespace Grothe.Upper.Data",
        "",
        "open Grothe.Upper.Kernel.WideCell Grothe.Upper.Kernel.CayleyCell",
        "",
        f"def cayleyTCellPMax : Nat := {p_max}",
        "",
        *fmt_nat_arr("cayleyTCellU", u_tc),
        "",
        *fmt_nat_arr("cayleyTCellLut", lut),
        "",
        f"set_option maxHeartbeats {3500000 if p_max > 64 else (2500000 if p_max > 48 else 400000)} in",
        f"set_option maxRecDepth {400000 if p_max > 64 else (300000 if p_max > 48 else 80000)} in",
        "def cayleyWMat32 : Array (Array (Array Int)) := #[",
    ]
    for h_idx, mat in enumerate(w_mat32):
        h_comma = "," if h_idx + 1 < len(w_mat32) else ""
        lines.append("  (#[")
        for p_idx, row in enumerate(mat):
            p_comma = "," if p_idx + 1 < len(mat) else ""
            lines.append("    (#[")
            lines.append(gub.wrap_list([str(x) for x in row], indent="      ", width=96))
            lines.append(f"    ] : Array Int){p_comma}")
        lines.append(f"  ] : Array (Array Int)){h_comma}")
    lines.extend(
        [
            "]",
            "",
            "def cayleyPhi32 : Array (Array Int) :=",
            "  evalChebBasis32 cayleyTCellU cayleyTCellPMax",
            "",
            "def cayleyHarm16 : Array (Array Int) :=",
            "  evalFullHarm16 (cayleyTCellU.size - 1) cayleyTCellPMax cayleyPhi32 cayleyWMat32",
            "",
            "private theorem and_left_of_true {a b : Bool} (h : (a && b) = true) : a = true := by",
            "  cases a <;> cases b <;> cases h <;> rfl",
            "",
            "private theorem and_right_of_true {a b : Bool} (h : (a && b) = true) : b = true := by",
            "  cases a <;> cases b <;> cases h <;> rfl",
            "",
            "theorem cayley_harm_ok :",
            "    (dyadEdges256OK cayleyTCellU &&",
            "      binLUT256OK cayleyTCellU cayleyTCellLut &&",
            "      harmBoundOK ((cayleyTCellU.size - 1) * (cayleyTCellU.size - 1)) cayleyHarm16) = true := by",
            "  native_decide",
            "",
            "theorem cayley_u_ok : dyadEdges256OK cayleyTCellU = true :=",
            "  and_left_of_true (and_left_of_true cayley_harm_ok)",
            "",
            "theorem cayley_lut_ok : binLUT256OK cayleyTCellU cayleyTCellLut = true :=",
            "  and_right_of_true (and_left_of_true cayley_harm_ok)",
            "",
            "theorem cayley_harm_bound_ok :",
            "    harmBoundOK ((cayleyTCellU.size - 1) * (cayleyTCellU.size - 1)) cayleyHarm16 = true :=",
            "  and_right_of_true cayley_harm_ok",
            "",
            "end Grothe.Upper.Data",
            "",
        ]
    )
    txt = "\n".join(lines)
    for ln_no, ln in enumerate(txt.splitlines(), 1):
        assert len(ln) <= 100, f"CayleyTCellData.lean:{ln_no} > 100 chars: {ln}"
    return txt


def emit_wide_tiger32_lean(
    u1: list[int],
    u2: list[int],
    n_modes: int,
    m_center: int,
    a_max: int,
    cre_s: list[str],
    cim_s: list[str],
    qre_s: list[str],
    qim_s: list[str],
) -> str:
    lut1 = build_bin_lut_256(u1)
    lut2 = build_bin_lut_256(u2)
    n_cells = (len(u1) - 1) * (len(u2) - 1)
    tot_sz = n_modes * n_cells

    def fmt_nat_arr(name: str, vals: list[int]) -> list[str]:
        out = [f"def {name} : Array Nat := #["]
        out.append(gub.wrap_list([str(x) for x in vals], indent="  ", width=96))
        out.append("]")
        return out

    def fmt_strs(name: str, ss: list[str]) -> list[str]:
        out = [f"def {name} : List String := ["]
        for i, s in enumerate(ss):
            comma = "," if i + 1 < len(ss) else ""
            out.append(f'  "{s}"{comma}')
        out.append("]")
        return out

    lines = [
        "import Grothe.Upper.Kernel.CayleyCellKernel",
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Precomputed 32-bit RLE-encoded dyadic `WideTiger` Fourier & Fejér–Riesz SOS witness",
        "",
        f"Asymmetric dyadic mesh: `{len(u1) - 1} × {len(u2) - 1} = {n_cells}` cells,",
        f"`{n_modes}` modes (`mCenter = {m_center}`, `aMax = {a_max}`, `SH = 32`, `CAP = 2⁶⁴`).",
        "Agent-ID: gemini-fc45",
        "-/",
        "",
        "namespace Grothe.Upper.Data",
        "",
        "open Grothe.Upper.Kernel.WideCell Grothe.Upper.Kernel.CayleyCell",
        "",
        f"def wideTigNModes : Nat := {n_modes}",
        f"def wideTigMCenter : Nat := {m_center}",
        f"def wideTigAMax : Nat := {a_max}",
        "",
        *fmt_nat_arr("wideTigU1", u1),
        "",
        *fmt_nat_arr("wideTigU2", u2),
        "",
        *fmt_nat_arr("wideTigLut1", lut1),
        "",
        *fmt_nat_arr("wideTigLut2", lut2),
        "",
        *fmt_strs("wideTigCreStrs", cre_s),
        "",
        *fmt_strs("wideTigCimStrs", cim_s),
        "",
        *fmt_strs("wideTigQreStrs", qre_s),
        "",
        *fmt_strs("wideTigQimStrs", qim_s),
        "",
        f"def wideTigCreArr : Array Int := decodeWideTable32 {tot_sz} wideTigCreStrs",
        f"def wideTigCimArr : Array Int := decodeWideTable32 {tot_sz} wideTigCimStrs",
        f"def wideTigQreArr : Array Int := decodeWideTable32 {tot_sz} wideTigQreStrs",
        f"def wideTigQimArr : Array Int := decodeWideTable32 {tot_sz} wideTigQimStrs",
        "",
        "private theorem and_left_of_true {a b : Bool} (h : (a && b) = true) : a = true := by",
        "  cases a <;> cases b <;> cases h <;> rfl",
        "",
        "private theorem and_right_of_true {a b : Bool} (h : (a && b) = true) : b = true := by",
        "  cases a <;> cases b <;> cases h <;> rfl",
        "",
        "set_option maxRecDepth 20000 in",
        "theorem wide_tig_sos_ok :",
        "    (dyadEdges256OK wideTigU1 &&",
        "      dyadEdges256OK wideTigU2 &&",
        "      binLUT256OK wideTigU1 wideTigLut1 &&",
        "      binLUT256OK wideTigU2 wideTigLut2 &&",
        f"      sosAllOKWide32 wideTigNModes {n_cells}",
        "        wideTigCreArr wideTigCimArr wideTigQreArr wideTigQimArr) = true := by",
        "  native_decide",
        "",
        "theorem wide_tig_u1_ok : dyadEdges256OK wideTigU1 = true :=",
        "  and_left_of_true (and_left_of_true (and_left_of_true (and_left_of_true wide_tig_sos_ok)))",
        "",
        "theorem wide_tig_u2_ok : dyadEdges256OK wideTigU2 = true :=",
        "  and_right_of_true (and_left_of_true (and_left_of_true (and_left_of_true wide_tig_sos_ok)))",
        "",
        "theorem wide_tig_lut1_ok : binLUT256OK wideTigU1 wideTigLut1 = true :=",
        "  and_right_of_true (and_left_of_true (and_left_of_true wide_tig_sos_ok))",
        "",
        "theorem wide_tig_lut2_ok : binLUT256OK wideTigU2 wideTigLut2 = true :=",
        "  and_right_of_true (and_left_of_true wide_tig_sos_ok)",
        "",
        "theorem wide_tig_sos_bound_ok :",
        f"    sosAllOKWide32 wideTigNModes {n_cells}",
        "      wideTigCreArr wideTigCimArr wideTigQreArr wideTigQimArr = true :=",
        "  and_right_of_true wide_tig_sos_ok",
        "",
        "end Grothe.Upper.Data",
        "",
    ]
    return "\n".join(lines)


def load_base_channels_from_certificate_dir(repo_root: Path) -> tuple[list[list[tuple[int, int]]], list[Fraction]]:
    """Parse the 6 legacy base channels' 128-bit heads and exact rational tails from `Grothe/Upper/Certificate/`."""
    head_txt = (repo_root / "Grothe/Upper/Certificate/Head.lean").read_text(encoding="utf-8")
    # Wait: use p1257.load_all_tables fallback if CayleySmoothedTable2 is absent!
    # Let's check how p1257 loads base_heads_iv and base_tails_q:
    return p1257_load_base_only(repo_root)


def p1257_load_base_only(repo_root: Path) -> tuple[list[list[tuple[int, int]]], list[Fraction]]:
    tcell_iv = p1252.parse_row_table(repo_root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tcellRow")
    tig_iv = p1252.parse_ival_list(repo_root / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tigMuList", 251)
    pi_iv = (w5.of_rat_lo(w5.PI_LO20_Q / 4), w5.of_rat_hi(w5.PI_HI20_Q / 4))
    ph_r = [Fraction(1)]
    for k in range(320):
        ph_r.append(ph_r[-1] * Fraction((2 * k + 1) ** 2, 4 * (k + 1) * (k + 2)))
    phase_321 = [w5.mul_i(pi_iv, w5.of_rat_i(r)) for r in ph_r]
    d12 = 10**12
    q12 = lambda xs: [w5.of_rat_i(Fraction(x, d12)) for x in xs]
    q0 = [w5.of_rat_i(Fraction(0)), w5.of_rat_i(Fraction(-1))]
    oned_tig = [(0, [(2 * k + 1, tig_iv[k]) for k in range(251)])]
    oned_ph321 = [(0, [(2 * k + 1, phase_321[k]) for k in range(321)])]
    base_heads_iv = [
        w5.bivar_t_exact(
            251,
            tcell_iv,
            q12([990998086400, -8999423909, 0, 0, 0, 0, 0, 0, 0, 0, -103698, 0, 1399963, 0, 0, 892956, 0, 0, 0, 0, 93074]),
            q0,
            501,
            167,
        ),
        w5.bivar_t_exact(251, tcell_iv, [w5.of_rat_i(Fraction(99, 100)), w5.of_rat_i(Fraction(-1, 100))], q0, 501, 167),
        w5.bivar_t_exact(
            321,
            oned_ph321,
            q12([91987193366, -494518221970, 403975324766, -99055436, 0, 0, 0, -27080072, -217490491, -7730415, 0, -10946266, 0, 475570792, 8681386426]),
            [],
            643,
            0,
        ),
        w5.bivar_t_exact(251, oned_tig, q12([980543369477, -19456630523]), [], 503, 0),
        w5.bivar_t_exact(251, oned_tig, q12([930767036298, -69232963702]), [], 503, 0),
        w5.bivar_t_exact(
            251, tcell_iv, q12([963782504048, -7609745775, 0, -26371854429, 0, 0, 0, 0, 0, 0, 0, 0, 2235895748]), q0, 501, 167
        ),
    ]
    base_tails_q = [Fraction(x, 10**15) for x in [45093333, 44082953, 28458209, 88593460, 1, 53006658]]
    return base_heads_iv, base_tails_q


def trunc_l1(arr: list[float], max_deg: int, cap: float = 1.0 - 1e-8) -> list[float]:
    out = list(arr[: max_deg + 1])
    s = sum(abs(x) for x in out)
    if s > cap:
        out = [x * (cap / s) for x in out]
    return out


CACHE_SCHEMA = "pr1277-overlap-cache-v2"


def _sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def cayley_cache_key(pyth_final: tuple[int, ...], cay_path: Path, gen_path: Path, k_max: int = 250) -> str:
    h = hashlib.sha256()
    h.update(CACHE_SCHEMA.encode("utf-8"))
    h.update(b"\x00cayley\x00")
    h.update(_sha256_bytes(gen_path.read_bytes()).encode("ascii"))
    h.update(b"\x00")
    h.update(json.dumps([int(x) for x in pyth_final], separators=(",", ":")).encode("utf-8"))
    h.update(b"\x00")
    h.update(_sha256_bytes(cay_path.read_bytes()).encode("ascii"))
    if k_max != 250:
        h.update(f"\x00kmax={k_max}".encode("utf-8"))
    return h.hexdigest()


def wide_cache_key(wt_path: Path, gen_path: Path) -> str:
    h = hashlib.sha256()
    h.update(CACHE_SCHEMA.encode("utf-8"))
    h.update(b"\x00wide\x00")
    h.update(_sha256_bytes(gen_path.read_bytes()).encode("ascii"))
    h.update(b"\x00")
    h.update(_sha256_bytes(wt_path.read_bytes()).encode("ascii"))
    return h.hexdigest()


def load_or_compute_overlap_tables(
    cache_dir: Path,
    pyth_final: tuple[int, ...],
    cay_path: Path,
    wt_path: Path,
    *,
    k_max: int = 250,
    gen_path: Path | None = None,
    compute_cay_fn: Callable[..., Any] | None = None,
    compute_wide_fn: Callable[[Path], Any] | None = None,
    use_cache: bool = True,
) -> tuple[list[Any], list[tuple[int, int]], bool, bool]:
    """Load or recompute 128-bit `cay_iv` and `wide_iv`, validating SHA-256 cache keys against
    the written Lean map files, `pyth_final`, `k_max`, and `tools/gen_upper_bivar.py` bytes."""
    g_path = Path(gub.__file__).resolve() if gen_path is None else gen_path.resolve()
    c_fn = gub._compute_cayley_smoothed_rows if compute_cay_fn is None else compute_cay_fn
    w_fn = gub._compute_wide_tig_mu if compute_wide_fn is None else compute_wide_fn

    cay_cache = cache_dir / "cay_iv_1277.json"
    wide_cache = cache_dir / "wide_iv_1277.json"
    exp_cay_key = cayley_cache_key(pyth_final, cay_path, g_path, k_max=k_max)
    exp_wide_key = wide_cache_key(wt_path, g_path)

    cay_iv: list[Any] | None = None
    wide_iv: list[tuple[int, int]] | None = None
    cay_hit = False
    wide_hit = False

    if use_cache and cay_cache.is_file():
        try:
            obj_c = json.loads(cay_cache.read_text(encoding="utf-8"))
            if isinstance(obj_c, dict) and obj_c.get("cache_key") == exp_cay_key and isinstance(obj_c.get("rows"), list):
                cay_iv = [
                    (int(d2), [(int(d1), (int(lo), int(hi))) for d1, (lo, hi) in ents])
                    for d2, ents in obj_c["rows"]
                ]
                cay_hit = True
        except (ValueError, KeyError, TypeError):
            cay_iv = None

    if use_cache and wide_cache.is_file():
        try:
            obj_w = json.loads(wide_cache.read_text(encoding="utf-8"))
            if isinstance(obj_w, dict) and obj_w.get("cache_key") == exp_wide_key and isinstance(obj_w.get("ivs"), list):
                wide_iv = [(int(lo), int(hi)) for lo, hi in obj_w["ivs"]]
                wide_hit = True
        except (ValueError, KeyError, TypeError):
            wide_iv = None

    if cay_iv is None:
        if hasattr(gub, "_SMOOTH_CACHE"):
            gub._SMOOTH_CACHE.clear()
        raw_cay = c_fn(pyth_final, cay_path) if k_max == 250 else c_fn(pyth_final, cay_path, k_max=k_max)
        cay_iv = [(int(d2), [(int(d1), (int(lo), int(hi))) for d1, (lo, hi) in ents]) for d2, ents in raw_cay]
        if use_cache:
            tmp_c = cay_cache.with_suffix(".json.tmp")
            tmp_c.write_text(json.dumps({"cache_key": exp_cay_key, "rows": cay_iv}), encoding="utf-8")
            tmp_c.replace(cay_cache)

    if wide_iv is None:
        raw_wide = w_fn(wt_path)
        wide_iv = [(int(lo), int(hi)) for lo, hi in raw_wide]
        if use_cache:
            tmp_w = wide_cache.with_suffix(".json.tmp")
            tmp_w.write_text(json.dumps({"cache_key": exp_wide_key, "ivs": wide_iv}), encoding="utf-8")
            tmp_w.replace(wide_cache)

    return cay_iv, wide_iv, cay_hit, wide_hit


def schur_2x2_smoothed_tail_fast(
    h_head: np.ndarray,
    ct: float,
    st: float,
    se: float,
    p: list[float],
    q: list[float],
    n_circ: int = 512,
    rho_max: float = 1.080,
) -> tuple[float, float]:
    """Binary-searched + local fine-grid 2x2 smoothed Schur tail estimator (avoids 46-point rho staircase)."""
    m00 = ct * ct + se * st * st
    m01 = ct * st * (1.0 - se)
    m11 = st * st + se * ct * ct
    c00, c01sq, c0001, c0111, c11 = m00 * m00, m01 * m01, m00 * m01, m01 * m11, m11 * m11
    th = 2.0 * np.pi * np.arange(n_circ) / n_circ
    ei = np.exp(1j * th)
    k_cut = len(h_head) - 1
    k_idx = np.arange(k_cut + 1, dtype=np.float64)
    eye2 = np.eye(2, dtype=np.complex128)[None, :, :]
    p_rev = np.array(list(reversed(p)), dtype=np.float64)
    q_rev = np.array(list(reversed(q)), dtype=np.float64)

    def eval_pq(cs_rev: np.ndarray, z: np.ndarray) -> np.ndarray:
        if len(cs_rev) == 0:
            return np.zeros_like(z)
        return np.polyval(cs_rev, z * z) * z

    def is_feas(rho: float) -> bool:
        zr = (rho + 4e-4) * ei
        pvr, qvr = eval_pq(p_rev, zr), eval_pq(q_rev, zr)
        ra = (c00 * pvr + c01sq * qvr).real
        rb = (c0001 * pvr + c0111 * qvr).real
        rc = (c01sq * pvr + c11 * qvr).real
        if np.any(1.0 - ra <= 2e-4) or np.any((1.0 - ra) * (1.0 - rc) - rb * rb <= 2e-4):
            return False
        if np.any(1.0 + ra <= 2e-4) or np.any((1.0 + ra) * (1.0 + rc) - rb * rb <= 2e-4):
            return False
        return True

    if not is_feas(1.010):
        return 1e9, 1.0
    lo, hi = 1.010, rho_max
    if is_feas(hi):
        rho_hi = hi
    else:
        for _ in range(13):
            mid = 0.5 * (lo + hi)
            if is_feas(mid):
                lo = mid
            else:
                hi = mid
        rho_hi = lo

    rhos = np.unique(
        np.concatenate(
            [
                np.linspace(1.010, rho_hi, 8),
                np.linspace(max(1.010, rho_hi - 0.005), rho_hi, 12),
            ]
        )
    )
    best_tail, best_rho = 1e9, 1.0
    for rho in rhos:
        rf = float(rho)
        z = rf * ei
        pv, qv = eval_pq(p_rev, z), eval_pq(q_rev, z)
        R_mat = np.zeros((n_circ, 2, 2), dtype=np.complex128)
        R_mat[:, 0, 0] = c00 * pv + c01sq * qv
        R_mat[:, 0, 1] = c0001 * pv + c0111 * qv
        R_mat[:, 1, 0] = R_mat[:, 0, 1]
        R_mat[:, 1, 1] = c01sq * pv + c11 * qv
        im_r2 = eye2 - (R_mat @ R_mat)
        det_im_sq = np.abs(np.linalg.det(im_r2)) ** 2
        A = np.linalg.inv(im_r2)
        C = R_mat @ A
        reA, Cr, Ci = A.real, C.real, C.imag
        best_den = np.zeros(n_circ, dtype=np.float64)
        for beta in (0.12, 0.20, 0.30, 0.40, 0.46):
            Z = reA - beta * eye2.real
            eigZ = np.linalg.eigvalsh(Z)
            okZ = eigZ[:, 0] > 1e-7
            if not np.any(okZ):
                continue
            Zs = np.where(okZ[:, None, None], Z, eye2.real)
            Zi = np.linalg.inv(Zs)
            Kr = Cr @ Zi @ Cr
            Ki = Ci @ Zi @ Ci
            T = Zs - Kr
            eigT = np.linalg.eigvalsh(T)
            ok = okZ & (eigT[:, 0] > 1e-7)
            if not np.any(ok):
                continue
            det_all = (
                16.0
                * (beta * beta)
                * det_im_sq
                * np.linalg.det(Zs)
                * np.linalg.det(T + beta * eye2.real)
                * np.linalg.det(T + Kr + Ki + beta * eye2.real)
            )
            best_den = np.maximum(best_den, np.where(ok, det_all, 0.0))
        if np.any(best_den <= 1e-10):
            continue
        bud = float(np.mean(1.0 / best_den)) * 1.003
        ef = float(np.sum((h_head**2) * ((rf * rf) ** (2.0 * k_idx + 1.0)))) * 0.999999
        rem = max(bud - ef, 1e-22)
        tl = math.sqrt(rem / ((rf ** (4 * k_cut + 6)) * (1.0 - rf**-4)))
        if tl < best_tail:
            best_tail, best_rho = tl, rf
    return best_tail, best_rho


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--joint-npz", type=Path, required=True)
    ap.add_argument("--specs-json", type=Path, required=True)
    ap.add_argument("--repo", type=Path, default=REPO_ROOT)
    ap.add_argument("--workers", type=int, default=22)
    ap.add_argument("--max-shards", type=int, default=360)
    ap.add_argument("--k-cut-cayley", type=int, default=250)
    ap.add_argument("--deg-p-cayley", type=int, default=78)
    ap.add_argument("--deg-q-cayley", type=int, default=58)
    ap.add_argument("--deg-p-tiger", type=int, default=52)
    ap.add_argument("--no-cache", action="store_true", help="Recompute overlap tables without reading/writing JSON caches")
    args = ap.parse_args()

    t0 = time.time()
    repo = args.repo.resolve()
    d = np.load(args.joint_npz)
    W_cur = d["W_cur"]
    Cre, Cim, Qre, Qim = d["Cre"], d["Cim"], d["Qre"], d["Qim"]
    pyth_final = tuple(int(x) for x in d["pyth_final"])
    work_specs = json.loads(args.specs_json.read_text(encoding="utf-8"))

    # 1. Read existing u_tc, u1, u2 from repo Lean files and write updated CayleyTCellData.lean & WideTigerData.lean!
    cay_path = repo / "Grothe/Upper/Rounding/Data/CayleyTCellData.lean"
    wt_path = repo / "Grothe/Upper/Rounding/Data/WideTigerData.lean"
    cay_txt0 = cay_path.read_text(encoding="utf-8")
    u_tc = [int(x) for x in re.findall(r"\d+", re.search(r"def cayleyTCellU\s*:\s*Array Nat\s*:=\s*#\[(.*?)\]", cay_txt0, re.S).group(1))]
    wt_d0 = gub._parse_wide_tiger_data(wt_path)

    s32 = float(1 << 32)
    w_mat32 = [[[int(round(float(val) * s32)) for val in row] for row in mat] for mat in W_cur]
    cay_path.write_text(emit_cayley_tcell_data_lean(u_tc, w_mat32), encoding="utf-8")
    print(f"[1/4] Wrote {cay_path} (pMax={len(w_mat32[0])}, {7*len(w_mat32[0])**2} ints)", flush=True)

    cre_s = encode_wide_table32_rle(Cre.ravel(), chunk_tokens=8192)
    cim_s = encode_wide_table32_rle(Cim.ravel(), chunk_tokens=8192)
    qre_s = encode_wide_table32_rle(Qre.ravel(), chunk_tokens=8192)
    qim_s = encode_wide_table32_rle(Qim.ravel(), chunk_tokens=8192)
    wt_path.write_text(
        emit_wide_tiger32_lean(wt_d0["u1"], wt_d0["u2"], wt_d0["n_modes"], wt_d0["m_center"], wt_d0["a_max"], cre_s, cim_s, qre_s, qim_s),
        encoding="utf-8",
    )
    print(f"[1/4] Wrote {wt_path}", flush=True)

    # 2. Compute (or load SHA-256 content-keyed cached) exact 1024/1280-bit -> 128-bit `cay_iv` and `wide_iv`!
    kc_cay = int(args.k_cut_cayley)
    cay_iv, wide_iv, cay_hit, wide_hit = load_or_compute_overlap_tables(
        args.joint_npz.parent,
        pyth_final,
        cay_path,
        wt_path,
        k_max=kc_cay,
        use_cache=not args.no_cache,
    )
    print(
        f"[2/4] Overlap tables ready in {time.time() - t0:.1f}s (cay_cache_hit={cay_hit}, wide_cache_hit={wide_hit})!",
        flush=True,
    )

    tcell_iv = p1252.parse_row_table(repo / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tcellRow")
    tig_iv = p1252.parse_ival_list(repo / "Grothe/Upper/Rounding/Data/OverlapData.lean", "tigMuList", 251)
    pi_iv = (w5.of_rat_lo(w5.PI_LO20_Q / 4), w5.of_rat_hi(w5.PI_HI20_Q / 4))
    ph_r = [Fraction(1)]
    for k in range(880):
        ph_r.append(ph_r[-1] * Fraction((2 * k + 1) ** 2, 4 * (k + 1) * (k + 2)))
    phase_ivs_881 = [w5.mul_i(pi_iv, w5.of_rat_i(r)) for r in ph_r]
    base_heads_iv, base_tails_q = p1257_load_base_only(repo)

    # 3. Run 4 rounds of 10^6-rescaled SLP polish on the exact 128-bit midpoints!
    w2.schur_2x2_smoothed_tail = schur_2x2_smoothed_tail_fast
    cayo_f = p1252.rows_to_float(cay_iv)
    wide_f = p1252.ivs_to_float(wide_iv)
    ph_f = p1252.ivs_to_float(phase_ivs_881)
    base_f = [{"name": f"base_{b}", "h": p1252.ivs_to_float(base_heads_iv[b]), "tail": float(base_tails_q[b])} for b in range(6)]
    cto, sto, seo = pyth_final[0] / pyth_final[2], pyth_final[1] / pyth_final[2], pyth_final[3] / pyth_final[5]

    dp_cay_hi = int(args.deg_p_cayley)
    dq_cay_hi = int(args.deg_q_cayley)
    dp_cay_lo = min(dp_cay_hi, 76)
    dq_cay_lo = min(dq_cay_hi, 56)
    dp_tig = int(args.deg_p_tiger)
    k_fold_cap = max(321, kc_cay + 1)

    def _fold_k(ch: dict[str, Any]) -> dict[str, Any]:
        h = ch["h"]
        if len(h) <= k_fold_cap:
            return ch
        return {**ch, "h": h[:k_fold_cap], "tail": float(ch["tail"]) + float(np.sum(np.abs(h[k_fold_cap:])))}

    work: list[dict[str, Any]] = []
    for sp in work_specs:
        kind = sp["kind"]
        if kind == "tcell_cayley":
            p_in = trunc_l1(sp["p"], dp_cay_hi)
            q_in = [0.0] + trunc_l1(sp["q"][1:], dq_cay_hi - 1)
            h_v, _, _ = w2.bivar_head_exact_f(cayo_f, p_in, q_in, kc_cay + 1)
            tl, rh = w2.schur_2x2_smoothed_tail(h_v, cto, sto, seo, p_in, q_in)
            work.append({"kind": kind, "pyth": pyth_final, "p": p_in, "q": q_in, "k_cut": kc_cay, "h": h_v, "tail": tl, "rho": rh})
        elif kind == "tig_wide32":
            p_in = trunc_l1(sp["p"], dp_tig)
            h_v, _ = w2.oned_head_exact_f(wide_f, p_in, 251)
            tl, rh = w2.schur_1d_tig_tail(h_v, p_in)
            work.append({"kind": kind, "pyth": (), "p": p_in, "q": [], "k_cut": 250, "h": h_v, "tail": tl, "rho": rh})
        else:
            p_in = trunc_l1(sp["p"], 76)
            h_v, _ = w2.oned_head_exact_f(ph_f, p_in, 881)
            tl, rh = w2.schur_1d_phase_tail(h_v, p_in)
            work.append({"kind": "phase", "pyth": (), "p": p_in, "q": [], "k_cut": 880, "h": h_v, "tail": tl, "rho": rh})

    cur_lp = p1257.solve_lp_exact(base_f + work, 881)
    cur_D = cur_lp["D"]
    print(f"[3/4] Initial 881-mode exact LP bound = {cur_lp['bound']:.15f}", flush=True)
    for rd in range(1, 5):
        w_cur = cur_lp["w"][6:]
        for j in sorted(range(len(work)), key=lambda i: -w_cur[i]):
            cj = work[j]
            kind = cj["kind"]
            if kind == "tcell_cayley":
                oth = base_f + [_fold_k(work[k]) for k in range(len(work)) if k != j]
                dp = dp_cay_hi if w_cur[j] > 0.005 else dp_cay_lo
                dq = dq_cay_hi if w_cur[j] > 0.005 else dq_cay_lo
                res = p1257.polish_pq_scaled(
                    cayo_f, cto, sto, seo, trunc_l1(cj["p"], dp), [0.0] + trunc_l1(cj["q"][1:], dq - 1),
                    oth, deg_p=dp, deg_q=dq, steps=12, k_cut=kc_cay,
                )
                res["kind"], res["pyth"], res["k_cut"] = kind, pyth_final, kc_cay
            elif kind == "tig_wide32":
                oth = base_f + [_fold_k(work[k]) for k in range(len(work)) if k != j]
                res = p1257.polish_1d_scaled(wide_f, "tig", trunc_l1(cj["p"], dp_tig), oth, deg_p=dp_tig, k_cut=250, steps=12)
                res["kind"], res["pyth"], res["k_cut"] = kind, (), 250
            else:
                oth_full = base_f + [work[k] for k in range(len(work)) if k != j]
                res = p1257.polish_1d_scaled(ph_f, "phase", trunc_l1(cj["p"], 76), oth_full, deg_p=76, k_cut=880, steps=12)
                res["kind"], res["pyth"], res["k_cut"] = "phase", (), 880
            cand = list(work)
            cand[j] = res
            lp_try = p1257.solve_lp_exact(base_f + cand, 881)
            if lp_try["D"] > cur_D + 1e-14:
                work[j] = res
                cur_D = lp_try["D"]
                cur_lp = lp_try
        print(f"  [SLP rd {rd}] 881-mode LP bound = {cur_lp['bound']:.15f}", flush=True)

    active = [{**c, "w_lp": float(cur_lp["w"][6 + i])} for i, c in enumerate(work) if cur_lp["w"][6 + i] > 1e-8]

    # 4. Synthesize part-minimized TM2 contours (including mk=11,12 coarse r_div for secondary channels!)
    p1257.PYTH1 = pyth_final
    p1257.PYTH2 = pyth_final
    seed_cert = json.loads((repo / "data/upper-bivar/certificate.json").read_text(encoding="utf-8"))
    # Monkey-patch extra mk=11,12 coarse r_div jobs into p1257._cert_worker menu by wrapping certify_and_emit!
    tables = (cay_iv, cay_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q)
    out_cert = certify_and_emit_robust(active, seed_cert, tables, workers=args.workers, max_shards=args.max_shards)

    cert_out_path = repo / "data/upper-bivar/certificate.json"
    cert_out_path.write_text(json.dumps(out_cert, indent=2) + "\n", encoding="utf-8")
    d30 = out_cert["exact_D30"]
    n_shards = sum(w3.count_parts(c) for c in out_cert["certified_new"])
    print(
        f"[4/4] WROTE {cert_out_path} in {time.time() - t0:.1f}s:\n"
        f"      exact_D30 = {d30}\n"
        f"      10^30/D30 = {10**30 / d30:.15f}\n"
        f"      channels  = {len(out_cert['certified_new'])}, shards = {n_shards}",
        flush=True,
    )


def certify_and_emit_robust(active_slp, seed_cert, tables, workers: int = 22, max_shards: int = 360) -> dict[str, Any]:
    cay1_iv, cay2_iv, tcell_iv, wide_iv, tig_iv, phase_ivs_881, base_heads_iv, base_tails_q = tables
    oned_wide = [(0, [(2 * k + 1, wide_iv[k]) for k in range(251)])]
    oned_tig = [(0, [(2 * k + 1, tig_iv[k]) for k in range(251)])]

    specs = []
    heads = []
    for ch in active_slp:
        kind = ch["kind"]
        kc = int(ch["k_cut"])
        p_ints = w3.quantize_poly_l1_safe(ch["p"], P_SCALE)
        if kind in ("tcell_cayley", "tcell"):
            q_ints = [0] + w3.quantize_poly_l1_safe(ch["q"][1:], P_SCALE)
            if len(q_ints) < 2:
                q_ints = [0, 0]
            pyth = tuple(ch["pyth"])
            P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            Q_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in q_ints]
            h_iv = w5.bivar_t_exact(kc + 1, cay1_iv, P_iv, Q_iv, 2 * kc + 1, (2 * kc + 1) // 3)
        elif kind == "phase":
            q_ints, pyth = [], None
            P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            oned_ph = [(0, [(2 * k + 1, phase_ivs_881[k]) for k in range(kc + 1)])]
            h_iv = w5.bivar_t_exact(kc + 1, oned_ph, P_iv, [], 2 * kc + 3, 0)
        elif kind == "tig_wide32":
            q_ints, pyth = [], None
            P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            h_iv = w5.bivar_t_exact(251, oned_wide, P_iv, [], 503, 0)
        else:
            q_ints, pyth = [], None
            P_iv = [w5.of_rat_i(Fraction(x, P_SCALE)) for x in p_ints]
            h_iv = w5.bivar_t_exact(251, oned_tig, P_iv, [], 503, 0)
        specs.append({
            "kind": kind,
            "pyth": pyth,
            "k_cut": kc,
            "p_ints": p_ints,
            "q_ints": q_ints,
            "w_est": float(ch.get("w_lp", 0.01)),
            "matched_orig": False,
        })
        heads.append(h_iv)

    p1257._G["heads"] = heads
    jobs = []
    for idx, sp in enumerate(specs):
        w_est = sp["w_est"]
        kind = sp["kind"]
        if w_est > 0.20:
            for back in (0.00075, 0.00125, 0.00200, 0.00320):
                for mk in (11, 12, 13):
                    jobs.append((idx, sp, back, mk, (600, 2200, 7500), 13, True))
            for back in (0.00075, 0.00125):
                jobs.append((idx, sp, back, 14, (600, 2200, 7500), 14, True))
        elif kind == "phase":
            for back in (0.0020, 0.0045, 0.0085, 0.0140):
                for mk in (9, 10, 11, 12):
                    jobs.append((idx, sp, back, mk, (8, 25, 80), 12, False))
                    jobs.append((idx, sp, back, mk, (8, 25, 80), 12, True))
        elif w_est > 0.02:
            for back in (0.0007, 0.0015, 0.0030, 0.0055):
                for mk in (8, 9, 10, 11, 12):
                    jobs.append((idx, sp, back, mk, (64, 200, 800, 2500), 12, True))
        else:
            for back in (0.0012, 0.0028, 0.0060, 0.0110, 0.0180):
                for mk in (7, 8, 9, 10, 11, 12):
                    jobs.append((idx, sp, back, mk, (1, 4, 16, 64, 240), 12, False))
                    jobs.append((idx, sp, back, mk, (1, 4, 16, 64, 240), 12, True))
            if kind in ("tcell_cayley", "tcell"):
                for back in (0.0035, 0.0050, 0.0070, 0.0095):
                    for mk in (11, 12, 13):
                        jobs.append((idx, sp, back, mk, (600, 2200, 7500), 14, True))

    print(f"  Running {len(jobs)} TM2 contour certification jobs on {workers} cores...", flush=True)
    all_cands: dict[int, list[dict]] = {i: [] for i in range(len(specs))}
    with mp.get_context("fork").Pool(workers) as pool:
        for idx, cands, _ in pool.imap_unordered(p1257._cert_worker, jobs):
            all_cands[idx] = p1257.pareto_front(all_cands[idx] + cands)

    for i, sp in enumerate(specs):
        assert all_cands[i], f"No certified TM2 contour found for channel {i} ({sp['kind']}, lenP={len(sp['p_ints'])})"
        bt = min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"]))
        print(
            f"    ch[{i:2d}] {sp['kind']:12s} w~{sp['w_est']:.6f}: {len(all_cands[i]):2d} Pareto contours, "
            f"min_tail={float(Fraction(*bt['tail_cap'])):.3e} ({w3.count_parts(bt)} shards)",
            flush=True,
        )

    base_f = [p1252.ivs_to_float(h) for h in base_heads_iv]
    head_f = [p1252.ivs_to_float(h) for h in heads]

    def lp_exact_tails(tails_q):
        chans = [{"h": h, "tail": float(t)} for h, t in zip(base_f + head_f, list(base_tails_q) + list(tails_q))]
        res = p1257.solve_lp_exact(chans, 881)
        return res["D"], res["w"]

    best_tails = [min(all_cands[i], key=lambda c: Fraction(*c["tail_cap"])) for i in range(len(specs))]
    _, w_ref = lp_exact_tails([Fraction(*c["tail_cap"]) for c in best_tails])
    chosen_pick = None
    fallback_pick = (best_tails, w_ref)
    for lam in (1e-12, 3e-12, 1e-11, 3e-11, 1e-10, 3e-10, 1e-9, 3e-9, 1e-8, 3e-8, 1e-7):
        pick = [
            min(
                all_cands[i],
                key=lambda c: float(w_ref[6 + i]) * float(Fraction(*c["tail_cap"])) + lam * w3.count_parts(c),
            )
            for i in range(len(specs))
        ]
        d_val, wv = lp_exact_tails([Fraction(*c["tail_cap"]) for c in pick])
        active_shards = sum(w3.count_parts(c) for i, c in enumerate(pick) if wv[6 + i] > 1e-12)
        print(f"    lam={lam:.1e}: 1/D={1.0 / d_val:.15f}, active_shards={active_shards}", flush=True)
        if lam == 3e-11:
            fallback_pick = (pick, wv)
        if active_shards <= max_shards and chosen_pick is None:
            chosen_pick = (pick, wv)
    if chosen_pick is None:
        chosen_pick = fallback_pick

    pick, wl = chosen_pick
    all_heads = list(base_heads_iv) + list(heads)
    all_tails = list(base_tails_q) + [Fraction(*c["tail_cap"]) for c in pick]
    wl = np.maximum(wl, 0.0)
    wl /= wl.sum()
    K = len(all_heads)
    w_ints = [int(round(x * W_SCALE)) for x in wl]
    w_ints[int(np.argmax(w_ints))] += W_SCALE - sum(w_ints)

    def ev_exact(wv):
        wq = [Fraction(w, W_SCALE) for w in wv]
        s_iv = []
        for i in reversed(range(K)):
            if wv[i] == 0:
                continue
            s_iv = w5.add_l([w5.mul_i(w5.of_rat_i(wq[i]), iv) for iv in all_heads[i]], s_iv)
        one = w5.of_rat_i(Fraction(1))
        a = w5.abs_sum(w5.add_l(s_iv, [(-one[1], -one[0])]))
        hb = (a * HB_SCALE) // D128 + 1
        while w5.of_rat_lo(Fraction(hb, HB_SCALE)) < a:
            hb += 1
        res = Fraction(hb, HB_SCALE) + sum(wq[i] * all_tails[i] for i in range(K))
        d30 = int((1 - res) * 10**30)
        assert Fraction(d30, 10**30) == 1 - res
        return d30, hb

    bd, bhb = ev_exact(w_ints)
    big = int(np.argmax(w_ints))
    act = [i for i in range(K) if w_ints[i] > 0 and i != big]
    for step in (10_000, 1_000, 100, 10, 1):
        for i in act:
            for dl in (-step, step):
                if w_ints[i] + dl < 0 or w_ints[big] - dl < 0:
                    continue
                cw = list(w_ints)
                cw[i] += dl
                cw[big] -= dl
                d, hb = ev_exact(cw)
                if d > bd:
                    bd, bhb, w_ints = d, hb, cw

    new_chs = []
    new_w = list(w_ints[:6])
    for i, c in enumerate(pick):
        if w_ints[6 + i] > 0:
            new_chs.append(c)
            new_w.append(w_ints[6 + i])

    return {
        "p_scale": P_SCALE,
        "w_scale": W_SCALE,
        "hb_scale": HB_SCALE,
        "d_pow": 30,
        "hb_num": bhb,
        "exact_D30": bd,
        "w_ints": new_w,
        "certified_new": new_chs,
    }


if __name__ == "__main__":
    main()
