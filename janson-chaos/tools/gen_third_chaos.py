#!/usr/bin/env python3
"""Generate and check all data-driven Lean modules under `Grothe/Chaos/Third/`.

Reads:
  data/third-chaos/cert_v3_collar.json
  data/third-chaos/cert_v3_sos_458.json
  data/third-chaos/near_gauss.json
  data/third-chaos/wick_graphs.json
  data/third-chaos/SHA256SUMS

Generates:
  Grothe/Chaos/Third/Rows/Row00.lean .. Row23.lean
  Grothe/Chaos/Third/NearGaussCheck.lean
  Grothe/Chaos/Third/WickGraphData.lean

Usage:
  python3 tools/gen_third_chaos.py          # write generated Lean files
  python3 tools/gen_third_chaos.py --check  # verify SHA256SUMS and byte-for-byte match
"""
from __future__ import annotations

from fractions import Fraction
import hashlib
import itertools
import json
from math import isqrt
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parent.parent
REQUIRED_DATA = (
    "cert_v3_collar.json",
    "cert_v3_sos_458.json",
    "near_gauss.json",
    "wick_graphs.json",
)
SCALAR_SCALE = 1_000_000_000_000_000  # 10^15
SQRT_M_SCALE = 10_000_000_000         # 10^10
MAX_COL = 96


def idiv_ceil(a: int, b: int) -> int:
    if a < 0 or b <= 0:
        raise ValueError(f"idiv_ceil expects a >= 0 and b > 0, got ({a}, {b})")
    return (a + b - 1) // b


def verify_sha256sums(data_dir: Path) -> list[str]:
    manifest = data_dir / "SHA256SUMS"
    if not manifest.exists():
        return [f"missing {manifest}"]
    errors: list[str] = []
    seen: set[str] = set()
    for raw in manifest.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line:
            continue
        parts = line.split()
        if len(parts) != 2:
            errors.append(f"malformed SHA256SUMS line: {raw!r}")
            continue
        want_hex, name = parts
        seen.add(name)
        fpath = data_dir / name
        if not fpath.exists():
            errors.append(f"missing data file {name}")
            continue
        got_hex = hashlib.sha256(fpath.read_bytes()).hexdigest()
        if got_hex != want_hex:
            errors.append(f"SHA256 mismatch for {name}: expected {want_hex}, got {got_hex}")
    for req in REQUIRED_DATA:
        if req not in seen:
            errors.append(f"{req} missing from SHA256SUMS")
    return errors


def check_line_widths(label: str, text: str) -> None:
    for ln_no, ln in enumerate(text.splitlines(), 1):
        if len(ln) > 100:
            raise ValueError(f"{label} line {ln_no} exceeds 100 chars ({len(ln)}): {ln!r}")


# ---------------------------------------------------------------------------
# 1. Rows/Row00.lean .. Row23.lean
# ---------------------------------------------------------------------------

def fmt_rat(s: str) -> str:
    q = Fraction(s)
    if q.denominator == 1:
        return str(q.numerator) if q.numerator >= 0 else f"({q.numerator})"
    return f"({q.numerator} / {q.denominator})"


def scale_exact(s: str, scale: int) -> int:
    q = Fraction(s) * scale
    if q.denominator != 1:
        raise ValueError(f"{s} * {scale} is not an integer: {q}")
    return int(q.numerator)


def fmt_int_list(field: str, vals: list[int]) -> list[str]:
    if not vals:
        return [f"  {field} := []"]
    lines = [f"  {field} := ["]
    cur = "   "
    for i, v in enumerate(vals):
        tok = f" {v}" + ("," if i + 1 < len(vals) else "")
        if len(cur) + len(tok) > MAX_COL and cur != "   ":
            lines.append(cur)
            cur = "   " + tok
        else:
            cur += tok
    if cur != "   ":
        lines.append(cur)
    lines.append("  ]")
    return lines


def fmt_nested_int_list(field: str, rows: list[list[int]]) -> list[str]:
    lines = [f"  {field} := ["]
    for i, sub in enumerate(rows):
        inner = ", ".join(str(x) for x in sub)
        comma = "," if i + 1 < len(rows) else ""
        line = f"    [{inner}]{comma}"
        if len(line) <= MAX_COL:
            lines.append(line)
        else:
            lines.append("    [")
            cur = "     "
            for j, v in enumerate(sub):
                tok = f" {v}" + ("," if j + 1 < len(sub) else "")
                if len(cur) + len(tok) > MAX_COL and cur != "     ":
                    lines.append(cur)
                    cur = "     " + tok
                else:
                    cur += tok
            if cur != "     ":
                lines.append(cur)
            lines.append(f"    ]{comma}")
    lines.append("  ]")
    return lines


def render_sos_row(idx: int, src_label: str, raw: dict) -> str:
    r = dict(raw)
    knots_q = [Fraction(x) for x in r["knots"]]
    k_segs = len(knots_q) - 1
    r.setdefault("phi1_b2", [0] * k_segs)
    r.setdefault("phi1_b3", [0] * k_segs)
    knots_u = []
    for x in knots_q:
        u = x * 20
        if u.denominator != 1 or u.numerator < 0:
            raise ValueError(f"knot {x} is not u/20 with u >= 0")
        knots_u.append(int(u.numerator))

    lam0, lam1, lam2, lam3 = (scale_exact(v, SCALAR_SCALE) for v in r["lam"])
    m00, m01, m11 = (scale_exact(v, SCALAR_SCALE) for v in r["m_ker"])
    mu00, mu01, mu11 = (scale_exact(v, SCALAR_SCALE) for v in r["m_w"])
    gvt, gve = (scale_exact(v, SCALAR_SCALE) for v in r["gam"])
    lam_nu2 = scale_exact(r["lam_nu2"], SCALAR_SCALE)
    sqrt_m_ub = scale_exact(r["sqrt_m_ub"], SQRT_M_SCALE)
    lam_e3, lam_e4, delta_m11 = (scale_exact(v, SCALAR_SCALE) for v in r["eta_high"])
    xt0_t, xt2_t, xe0_t, xe2_t, xte_t = (scale_exact(v, SCALAR_SCALE) for v in r["tail_xi"])

    tag = f"{idx:02d}"
    lines = [
        "import Grothe.Chaos.Third.SOSCheck",
        "",
        "/-!",
        f"# Certified real third-chaos SOS slab: row {tag} (`s ∈ [{r['s_lo']}, {r['s_hi']}]`)",
        "",
        "Generated by `tools/gen_third_chaos.py` from",
        f"`{src_label}`; do not edit.",
        "-/",
        "",
        "namespace Grothe.Chaos.Third",
        "",
        f"def chaos3SOSRow{tag} : Chaos3SOSRow where",
        f"  sLo := {fmt_rat(r['s_lo'])}",
        f"  sHi := {fmt_rat(r['s_hi'])}",
        f"  bound := {fmt_rat(r['bound'])}",
        f"  sigLo := {fmt_rat(r['sig_lo'])}",
        f"  sigHi := {fmt_rat(r['sig_hi'])}",
        f"  rAnch := {fmt_rat(r['r_anch'])}",
        f"  xLo := {fmt_rat(r['x_lo'])}",
        f"  kden := {int(r['knot_den'])}",
    ]
    lines.extend(fmt_int_list("knots", knots_u))
    lines.extend([
        f"  lam0 := {lam0}",
        f"  lam1 := {lam1}",
        f"  lam2 := {lam2}",
        f"  lam3 := {lam3}",
        f"  m00 := {m00}",
        f"  m01 := {m01}",
        f"  m11 := {m11}",
        f"  mu00 := {mu00}",
        f"  mu01 := {mu01}",
        f"  mu11 := {mu11}",
        f"  gvt := {gvt}",
        f"  gve := {gve}",
        f"  lamNu2 := {lam_nu2}",
        f"  sqrtMUb := {sqrt_m_ub}",
        f"  lamE3 := {lam_e3}",
        f"  lamE4 := {lam_e4}",
        f"  deltaM11 := {delta_m11}",
        f"  xt0Tail := {xt0_t}",
        f"  xt2Tail := {xt2_t}",
        f"  xe0Tail := {xe0_t}",
        f"  xe2Tail := {xe2_t}",
        f"  xteTail := {xte_t}",
    ])
    arr_map = [
        ("phi1", "phi1"),
        ("phi1B2", "phi1_b2"),
        ("phi1B3", "phi1_b3"),
        ("phi2", "phi2"),
        ("phi3", "phi3"),
        ("phi8", "phi8"),
        ("psi4", "psi4"),
        ("psi7", "psi7"),
        ("psi9", "psi9"),
        ("lB", "lB"),
        ("ae", "Ae"),
        ("t2", "t2"),
        ("lnu0", "lnu0"),
        ("lnuOp", "lnu_op"),
        ("alphaOp", "alpha_op"),
        ("alpha1", "alpha1"),
        ("xiWe", "xi_we"),
        ("st", "st"),
        ("se", "se"),
        ("ste", "ste"),
        ("see2", "see2"),
        ("ste2", "ste2"),
    ]
    for lean_nm, json_nm in arr_map:
        lines.extend(fmt_int_list(lean_nm, [int(x) for x in r[json_nm]]))
    poly_map = [
        ("tau3", "tau3"),
        ("nu0Sq", "nu0_sq"),
        ("opC", "op_c"),
        ("c1Nu1", "c1_nu1"),
        ("q03", "q03"),
    ]
    for lean_nm, json_nm in poly_map:
        lines.extend(fmt_nested_int_list(lean_nm, [[int(x) for x in sub] for sub in r[json_nm]]))
    lines.extend([
        "",
        f"theorem chaos3SOSRow{tag}_ok : checkChaos3SOSRow chaos3SOSRow{tag} = true := by",
        "  decide +kernel",
        "",
        "end Grothe.Chaos.Third",
        "",
    ])
    out = "\n".join(lines)
    check_line_widths(f"Row{tag}", out)
    return out


# ---------------------------------------------------------------------------
# 2. NearGaussCheck.lean
# ---------------------------------------------------------------------------

def render_near_gauss(cfg: dict) -> str:
    n_cells = int(cfg["n_cells"])
    denom = int(cfg["denom"])
    w_scale = int(cfg["w_scale"])
    c_scale = int(cfg["c_scale"])
    c_lo_num = int(cfg["c_lo"])
    c_hi_num = int(cfg["c_hi"])
    inv_sqrt2_num = int(cfg["inv_sqrt2_ub"])
    tail_fac_num = int(cfg["tail_fac_ub"])
    idx_cut_6 = int(cfg["idx_cut"]["6"])
    idx_cut_8 = int(cfg["idx_cut"]["8"])
    p13_vals = [int(x) for x in cfg["p13_exp_sqrt"]]
    u2_poly = [int(x) for x in cfg["u2_l4_poly"]]
    u4_poly = [int(x) for x in cfg["u4_l4_poly"]]
    y_max = Fraction(cfg["y_max"])
    r_bound = Fraction(cfg["r_bound"])
    s0_inv = int(cfg["s0_inv"])
    s1_inv = int(cfg["s1_inv"])

    w_ub = []
    for i in range(n_cells + 1):
        u = 1023 * i
        num_s = (denom**6) * (w_scale**2)
        den_s = (denom**6) - (u**6)
        q_ceil = idiv_ceil(num_s, den_s)
        m = isqrt(q_ceil - 1) + 1
        if den_s * (m * m) < num_s:
            raise ValueError(f"w_ub[{i}] failed outward check")
        w_ub.append(m)

    k_tab: dict[tuple[int, int], tuple[int, int, int]] = {}
    for k in (2, 4):
        for l in (0, 2, 4, 6, 8):
            al, be = Fraction(k, 3), Fraction(l, 3)
            d = be + 2 - al
            c1 = ((be * be - 1) / (be + 4)) / d
            c2 = -((1 - al) * (3 - al) / (al + 2)) / d
            c3 = Fraction(15) / ((be + 4) * (al + 2))
            k_tab[(k, l)] = (int(13440 * c1), int(13440 * c2), int(13440 * c3))

    env: dict[tuple[int, int], tuple[int, int, int]] = {}
    for k in (2, 4):
        for l in (0, 2, 4, 6, 8):
            k1, k2, k3 = k_tab[(k, l)]
            if l in (0, 2, 4):
                sum_pos = sum_neg = 0
                for i in range(n_cells):
                    ua, ub = 1023 * i, 1023 * (i + 1)
                    t1a = k1 * (ua ** (5 - l)) * (denom ** (12 + l))
                    t1b = k1 * (ub ** (5 - l)) * (denom ** (12 + l))
                    t2a = k2 * (ua ** (11 - k)) * (denom ** (6 + k))
                    t2b = k2 * (ub ** (11 - k)) * (denom ** (6 + k))
                    hi = 6 * (max(t1a, t1b) + max(t2a, t2b) + k3 * (ub**17))
                    lo = 6 * (min(t1a, t1b) + min(t2a, t2b) + k3 * (ua**17))
                    wh = w_ub[i + 1]
                    if hi > 0:
                        sum_pos += hi * wh
                    if lo < 0:
                        sum_neg += (-lo) * wh
                den_m = 2 * c_scale * 13440 * (denom**18)
                ip_mesh = idiv_ceil(c_hi_num * 1023 * sum_pos, den_m)
                in_mesh = idiv_ceil(c_hi_num * 1023 * sum_neg, den_m)
                ua, ub, dt = 1023, 1024, 1024
                t1a = k1 * (ua ** (5 - l)) * (dt ** (12 + l))
                t1b = k1 * (ub ** (5 - l)) * (dt ** (12 + l))
                t2a = k2 * (ua ** (11 - k)) * (dt ** (6 + k))
                t2b = k2 * (ub ** (11 - k)) * (dt ** (6 + k))
                kt_lo = 6 * (min(t1a, t1b) + min(t2a, t2b) + k3 * (ua**17))
                kt_hi = 6 * (max(t1a, t1b) + max(t2a, t2b) + k3 * (ub**17))
                if kt_lo < 0:
                    raise ValueError(f"kt_lo < 0 for ({k}, {l})")
                ip_tail = idiv_ceil(c_hi_num * kt_hi * tail_fac_num, 2 * c_scale * 13440 * (dt**17))
                ip = ip_mesh + ip_tail
                g_den = 2 * (6 - l) * (12 - k) * 100
                g_lo = (9 * c_lo_num) // g_den
                g_hi = idiv_ceil(9 * c_hi_num, g_den)
                lo_e = g_lo - ip
                hi_e = g_hi + in_mesh
                if l == 0:
                    env[(k, l)] = (idiv_ceil(hi_e - lo_e, 2), 0, 0)
                else:
                    m_c = (lo_e + hi_e) // 2
                    env[(k, l)] = (max(hi_e - m_c, m_c - lo_e), 0, m_c)
            else:
                idx_cut = idx_cut_6 if l == 6 else idx_cut_8
                sum_head = 0
                for i in range(idx_cut):
                    ua, ub = 1023 * i, 1023 * (i + 1)
                    t2a = k2 * (ua ** (14 - k)) * (denom ** (6 + k))
                    t2b = k2 * (ub ** (14 - k)) * (denom ** (6 + k))
                    num_hi = k1 * (ub ** (8 - l)) * (denom ** (12 + l)) + max(t2a, t2b) + k3 * (ub**20)
                    sum_head += num_hi * (w_ub[i + 1] ** 2)
                den_h = 25 * c_scale * (w_scale**2) * 13440 * (denom**21)
                b_val = idiv_ceil(48 * c_hi_num * inv_sqrt2_num * 1023 * sum_head, den_h)
                sum_tail = 0
                for i in range(idx_cut, n_cells):
                    ua, ub = 1023 * i, 1023 * (i + 1)
                    t1_hi = idiv_ceil(k1 * (denom ** (17 + l - 5)), ua ** (l - 5))
                    t2a = k2 * (ua ** (11 - k)) * (denom ** (6 + k))
                    t2b = k2 * (ub ** (11 - k)) * (denom ** (6 + k))
                    hi = 6 * (t1_hi + max(t2a, t2b) + k3 * (ub**17))
                    sum_tail += hi * w_ub[i + 1]
                den_m = 2 * c_scale * 13440 * (denom**18)
                it_mesh = idiv_ceil(c_hi_num * 1023 * sum_tail, den_m)
                ua, ub, dt = 1023, 1024, 1024
                t1_hi = idiv_ceil(k1 * (dt ** (17 + l - 5)), ua ** (l - 5))
                t2a = k2 * (ua ** (11 - k)) * (dt ** (6 + k))
                t2b = k2 * (ub ** (11 - k)) * (dt ** (6 + k))
                kt_hi = 6 * (t1_hi + max(t2a, t2b) + k3 * (ub**17))
                it_tail = idiv_ceil(c_hi_num * kt_hi * tail_fac_num, 2 * c_scale * 13440 * (dt**17))
                env[(k, l)] = (idiv_ceil(it_mesh + it_tail, 2), b_val, 0)

    w_lines: list[str] = []
    cur = "  ["
    for idx, val in enumerate(w_ub):
        sep = ", " if idx < len(w_ub) - 1 else "]"
        tok = f"{val}{sep}"
        if len(cur) + len(tok) > MAX_COL:
            w_lines.append(cur.rstrip())
            cur = "   " + tok
        else:
            cur += tok
    if cur.strip():
        w_lines.append(cur.rstrip())

    cu = cfg["contr_ub_100"]
    cs = cfg["contr_sq_exact"]
    p13_str = ", ".join(str(x) for x in p13_vals)
    u2_str = ", ".join(str(x) for x in u2_poly)
    u4_str = ", ".join(str(x) for x in u4_poly)
    r_sq = r_bound.numerator * r_bound.numerator

    out = f"""import Grothe.Chaos.Third.SOSCheck

/-!
# Computable pure-integer checker for the near-Gaussian third-chaos Stein cone

Generated by `tools/gen_third_chaos.py` from `data/third-chaos/near_gauss.json`; do not edit.

This module verifies via `decide +kernel` (with zero heavy analysis imports) all finite polynomial
and {n_cells}-cell rational quadrature bounds for the oscillation-preserving two-step Ornstein–Uhlenbeck
near-Gaussian expansion on `V₃(ℝᵈ)`:

1. `checkExpSqrtBound`: Bernstein positivity on `[0, 25/16]` of the degree-13 Taylor polynomial
   certifying `1 - exp(-u) ≤ (16 / 25) √u` for all `u ≥ 0`.
2. `checkKPos468`: strict positivity on `[0, 1]` of `z^ℓ · 13440 K_{{k/3, ℓ/3}}(z⁶)` for every
   `k ∈ {{2, 4}}` and `ℓ ∈ {{4, 6, 8}}`.
3. `checkNearGaussScalars`: {n_cells + 1}-knot outward upper-bound table `nearGaussWUb` (`10⁶ / √(1 - z_i⁶)`
   at `z_i = 1023 i / {denom}`, `i = 0, …, {n_cells}`) plus auxiliary scalar square-root bounds.
4. `checkNearGaussEnvelopes`: pure-integer verification of the 10 centered linear envelopes
   `|g_{{k,ℓ}}(x) - c_{{k,ℓ}}| ≤ (A_{{k,ℓ}} + B_{{k,ℓ}} |x|) · 10⁻⁶`.
5. `checkNearGaussPolyAndThresholds`: whole-interval Bernstein positivity on
   `y = ‖U₄‖₂ / ‖U₂‖₂ ∈ [0, {y_max.numerator}/{y_max.denominator}]` certifying `|R_{{|x|}}(F)| ≤ ({r_bound.numerator} / {r_bound.denominator}) s^{{3/2}}`, which yields
   strict `E|F| < √(2 / π)` across all `0 < s ≤ 1 / {s1_inv}` (`⊃ (0, 1 / 2000]`) and
   `E|F| ≤ √(2 / π) (1 - s / 48)` across `0 < s ≤ 1 / {s0_inv}`.
-/

namespace Grothe.Chaos.Third

/-- Mesh count `N = {n_cells}` on `[0, 1023/1024]`. -/
def nearGaussN : ℕ := {n_cells}

/-- Common knot denominator `D = {n_cells} * 1024 = {denom}` (`z_i = 1023 * i / D`). -/
def nearGaussD : Int := {denom}

/-- Scale `10^6` for `nearGaussWUb` and envelope triples `(A, B, c)`. -/
def nearGaussScale6 : Int := {w_scale}

/-- Scale `10^8` for `c = √(2 / π) ∈ [{c_lo_num} / 10^8, {c_hi_num} / 10^8]`. -/
def nearGaussScale8 : Int := {c_scale}

def nearGaussCLo : Int := {c_lo_num}
def nearGaussCHi : Int := {c_hi_num}
def nearGaussInvSqrt2Ub : Int := {inv_sqrt2_num}
def nearGaussTailFacUb : Int := {tail_fac_num}

/-- Outward integer upper bounds `w_i ≥ 10^6 / √(1 - (1023 i / {denom})^6)` for `i = 0, …, {n_cells}`. -/
def nearGaussWUb : List Int :=
""" + "\n".join(w_lines) + "\n\n" + """/-- Exact integer triple `13440 * (c_β, c_α, c_2)` for `K_{k/3, ℓ/3}(z⁶)`. -/
def nearGaussKCoeffs : ℕ → ℕ → Int × Int × Int
""" + "\n".join(
        f"  | {k}, {l} => ({k_tab[(k, l)][0]}, {k_tab[(k, l)][1]}, {k_tab[(k, l)][2]})"
        for k in (2, 4) for l in (0, 2, 4, 6, 8)
    ) + """
  | _, _ => (0, 0, 0)

/-- Certified integer envelope triple `(A, B, c_signed)` (scaled by `10^6`) for `(k, ℓ)`. -/
def nearGaussEnv : ℕ → ℕ → Int × Int × Int
""" + "\n".join(
        f"  | {k}, {l} => ({env[(k, l)][0]}, {env[(k, l)][1]}, {env[(k, l)][2]})"
        for k in (2, 4) for l in (0, 2, 4, 6, 8)
    ) + f"""
  | _, _ => (0, 0, 0)

/-- Integer ceiling `⌈a / b⌉` for `a ≥ 0, b > 0` via `(a + b - 1) / b`. -/
def intCeilDiv (a b : Int) : Int :=
  (a + b - 1) / b

/-- Monomial `c * z^deg` as a `List Int` of length `deg + 1`. -/
def pMonom (deg : ℕ) (c : Int) : List Int :=
  List.replicate deg 0 ++ [c]

/-- Check `1 - exp(-t²) ≤ (16 / 25) t` on `t ∈ [0, 25 / 16]` via `126000 * P₁₃(t) > 0`. -/
def checkExpSqrtBound : Bool :=
  let p13 : List Int :=
    [{p13_str}]
  segRatStrictOK 13 0 (25 / 16) p13 12

/-- Check `z^ℓ · 13440 K_{{k/3, ℓ/3}}(z⁶) > 0` on `z ∈ [0, 1]` for `k ∈ {{2, 4}}`, `ℓ ∈ {{4, 6, 8}}`. -/
def checkKPosOne (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let p := pAdd [k1] (pAdd (pMonom (l + 6 - k) k2) (pMonom (l + 12) k3))
  unitSegStrictOK (l + 12) p 12

def checkKPos468 : Bool :=
  [2, 4].all fun k => [4, 6, 8].all fun l => checkKPosOne k l

/-- Check `nearGaussWUb` and auxiliary scalar square-root / rational caps. -/
def checkNearGaussScalars : Bool :=
  let D := nearGaussD
  let S6 : Int :=
    1024 ^ 5 + 1023 * 1024 ^ 4 + 1023 ^ 2 * 1024 ^ 3 + 1023 ^ 3 * 1024 ^ 2
      + 1023 ^ 4 * 1024 + 1023 ^ 5
  (nearGaussWUb.length == nearGaussN + 1) &&
  ((List.range (nearGaussN + 1)).all fun i =>
    let u : Int := 1023 * (i : Int)
    let w : Int := nearGaussWUb.getD i 0
    decide (0 < w) && decide (D ^ 6 * nearGaussScale6 ^ 2 ≤ (D ^ 6 - u ^ 6) * w ^ 2)) &&
  decide (2 * nearGaussInvSqrt2Ub ^ 2 ≥ nearGaussScale6 ^ 2) &&
  decide (nearGaussTailFacUb ^ 2 * 256 * S6 ≥ 1024 ^ 5 * nearGaussScale6 ^ 2) &&
  decide (({y_max.numerator} : Int) ^ 2 > 75000000) &&
  decide ((33 : Int) ^ 4 * 100 ≥ 301 * 25 ^ 4) &&
  decide ((197 : Int) ^ 4 > 15 * 100 ^ 4) &&
  decide ((503 : Int) ^ 4 > 639 * 100 ^ 4) &&
  decide ((10000000 + {u2_poly[1]} * {y_max.numerator} : Int) ^ 2 ≥ 10000000 ^ 2 + ({y_max.numerator} * {u2_poly[0]}) ^ 2)

/-- Positive-part upper contribution on mesh cell `i` (`ℓ ∈ {{0, 2, 4}}`). -/
def cellLowPos (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1a := k1 * ua ^ (5 - l) * D ^ (12 + l)
  let t1b := k1 * ub ^ (5 - l) * D ^ (12 + l)
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let hi := 6 * (max t1a t1b + max t2a t2b + k3 * ub ^ 17)
  if 0 < hi then hi * nearGaussWUb.getD (i + 1) 0 else 0

/-- Negative-part upper contribution on mesh cell `i` (`ℓ ∈ {{0, 2, 4}}`). -/
def cellLowNeg (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1a := k1 * ua ^ (5 - l) * D ^ (12 + l)
  let t1b := k1 * ub ^ (5 - l) * D ^ (12 + l)
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let lo := 6 * (min t1a t1b + min t2a t2b + k3 * ua ^ 17)
  if lo < 0 then (-lo) * nearGaussWUb.getD (i + 1) 0 else 0

/-- Sum `(f 0) + (f 1) + … + (f (n - 1))` as a simple structural recursion on `n` (ideal for both
kernel reduction and `Finset.sum_range` induction). -/
def sumIntRange (f : ℕ → Int) : ℕ → Int
  | 0 => 0
  | n + 1 => sumIntRange f n + f n

/-- Verify `(A, 0, c)` for `ℓ ∈ {{0, 2, 4}}` (`k ∈ {{2, 4}}`). -/
def checkEnvLow (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let (A, B, cInt) := nearGaussEnv k l
  let D := nearGaussD
  let sumPos := sumIntRange (cellLowPos k l) nearGaussN
  let sumNeg := sumIntRange (cellLowNeg k l) nearGaussN
  let denM : Int := 2 * nearGaussScale8 * 13440 * D ^ 18
  let ipMesh := intCeilDiv (nearGaussCHi * 1023 * sumPos) denM
  let inMesh := intCeilDiv (nearGaussCHi * 1023 * sumNeg) denM
  let dt : Int := 1024
  let t1aT := k1 * 1023 ^ (5 - l) * dt ^ (12 + l)
  let t1bT := k1 * 1024 ^ (5 - l) * dt ^ (12 + l)
  let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
  let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
  let ktLo := 6 * (min t1aT t1bT + min t2aT t2bT + k3 * 1023 ^ 17)
  let ktHi := 6 * (max t1aT t1bT + max t2aT t2bT + k3 * 1024 ^ 17)
  let ipTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
    (2 * nearGaussScale8 * 13440 * dt ^ 17)
  let ip := ipMesh + ipTail
  let gDen : Int := 2 * (6 - (l : Int)) * (12 - (k : Int)) * 100
  let gLo : Int := (9 * nearGaussCLo) / gDen
  let gHi : Int := intCeilDiv (9 * nearGaussCHi) gDen
  let loE := gLo - ip
  let hiE := gHi + inMesh
  decide (0 < k3) && decide (0 ≤ ktLo) && decide (loE < hiE) && decide (B == 0) &&
    (if l == 0 then decide (cInt == 0) && decide (hiE - loE ≤ 2 * A)
     else decide (hiE - cInt ≤ A) && decide (cInt - loE ≤ A))

/-- Head-cell contribution on `i < idxCut` for `ℓ ∈ {{6, 8}}`. -/
def cellHighHead (k l i : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t2a := k2 * ua ^ (14 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (14 - k) * D ^ (6 + k)
  let numHi := k1 * ub ^ (8 - l) * D ^ (12 + l) + max t2a t2b + k3 * ub ^ 20
  let wh := nearGaussWUb.getD (i + 1) 0
  numHi * wh ^ 2

/-- Tail-cell contribution on `i = idxCut + j` for `ℓ ∈ {{6, 8}}`. -/
def cellHighTail (k l idxCut j : ℕ) : Int :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let D := nearGaussD
  let i := idxCut + j
  let ua : Int := 1023 * (i : Int)
  let ub : Int := 1023 * ((i : Int) + 1)
  let t1Hi := intCeilDiv (k1 * D ^ (17 + l - 5)) (ua ^ (l - 5))
  let t2a := k2 * ua ^ (11 - k) * D ^ (6 + k)
  let t2b := k2 * ub ^ (11 - k) * D ^ (6 + k)
  let hi := 6 * (t1Hi + max t2a t2b + k3 * ub ^ 17)
  hi * nearGaussWUb.getD (i + 1) 0

/-- Verify `(A, B, 0)` for `ℓ ∈ {{6, 8}}` (`k ∈ {{2, 4}}`). -/
def checkEnvHigh (k l idxCut : ℕ) : Bool :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  let (A, B, cInt) := nearGaussEnv k l
  let D := nearGaussD
  let sumHead := sumIntRange (cellHighHead k l) idxCut
  let denH : Int := 25 * nearGaussScale8 * nearGaussScale6 ^ 2 * 13440 * D ^ 21
  let sumTail := sumIntRange (cellHighTail k l idxCut) (nearGaussN - idxCut)
  let denM : Int := 2 * nearGaussScale8 * 13440 * D ^ 18
  let itMesh := intCeilDiv (nearGaussCHi * 1023 * sumTail) denM
  let dt : Int := 1024
  let t1HiT := intCeilDiv (k1 * dt ^ (17 + l - 5)) (1023 ^ (l - 5))
  let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
  let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
  let ktHi := 6 * (t1HiT + max t2aT t2bT + k3 * 1024 ^ 17)
  let itTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
    (2 * nearGaussScale8 * 13440 * dt ^ 17)
  decide (0 < idxCut) && decide (idxCut < nearGaussN) &&
  decide (0 < k1) && decide (0 < k3) && decide (cInt == 0) &&
  decide (0 ≤ sumHead) && decide (0 ≤ sumTail) && decide (0 ≤ ktHi) &&
  decide (48 * nearGaussCHi * nearGaussInvSqrt2Ub * 1023 * sumHead ≤ denH * B) &&
  decide (itMesh + itTail ≤ 2 * A)

def checkNearGaussEnvelopes : Bool :=
  checkEnvLow 2 0 && checkEnvLow 2 2 && checkEnvLow 2 4 &&
  checkEnvLow 4 0 && checkEnvLow 4 2 && checkEnvLow 4 4 &&
  checkEnvHigh 2 6 {idx_cut_6} && checkEnvHigh 4 6 {idx_cut_6} &&
  checkEnvHigh 2 8 {idx_cut_8} && checkEnvHigh 4 8 {idx_cut_8}

/-- Contraction upper-bound table `100 * c_{{j,k,ℓ}}^{{\\mathrm{{ub}}}}` (`j, k ∈ {{2, 4}}`,
`ℓ ∈ {{0, 2, 4, 6, 8}}`) and exact integer verification `(c^{{\\mathrm{{ub}}}})^2 ≥ c_{{j,k,ℓ}}^2`. -/
def nearGaussContrUb100 : ℕ → ℕ → ℕ → Int
  | 2, 2, 0 => {cu['2,2,0']} | 2, 2, 2 => {cu['2,2,2']} | 2, 2, 4 => {cu['2,2,4']}
  | 2, 4, 2 => {cu['2,4,2']} | 2, 4, 4 => {cu['2,4,4']} | 2, 4, 6 => {cu['2,4,6']}
  | 4, 2, 2 => {cu['4,2,2']} | 4, 2, 4 => {cu['4,2,4']} | 4, 2, 6 => {cu['4,2,6']}
  | 4, 4, 0 => {cu['4,4,0']} | 4, 4, 2 => {cu['4,4,2']} | 4, 4, 4 => {cu['4,4,4']} | 4, 4, 6 => {cu['4,4,6']} | 4, 4, 8 => {cu['4,4,8']}
  | _, _, _ => 0

/-- Exact integer squared Wiener–Itô contraction constants `c_{{j,k,ℓ}}^2`. -/
def nearGaussContrSqExact : ℕ → ℕ → ℕ → Int
  | 2, 2, 0 => {cs['2,2,0']} | 2, 2, 2 => {cs['2,2,2']}  | 2, 2, 4 => {cs['2,2,4']}
  | 2, 4, 2 => {cs['2,4,2']} | 2, 4, 4 => {cs['2,4,4']} | 2, 4, 6 => {cs['2,4,6']}
  | 4, 2, 2 => {cs['4,2,2']} | 4, 2, 4 => {cs['4,2,4']} | 4, 2, 6 => {cs['4,2,6']}
  | 4, 4, 0 => {cs['4,4,0']} | 4, 4, 2 => {cs['4,4,2']} | 4, 4, 4 => {cs['4,4,4']} | 4, 4, 6 => {cs['4,4,6']} | 4, 4, 8 => {cs['4,4,8']}
  | _, _, _ => 0

def checkNearGaussContrTable : Bool :=
  [2, 4].all fun j => [2, 4].all fun k => [0, 2, 4, 6, 8].all fun l =>
    decide (nearGaussContrUb100 j k l ≥ 0) &&
    decide ((nearGaussContrUb100 j k l) ^ 2 ≥ 10000 * nearGaussContrSqExact j k l)

/-- Single `(k, ℓ)` summand of `25 * 10^{{11}} * P_5(y)`. -/
def nearGaussP5Term (k l : ℕ) : List Int :=
  let u2P : List Int := [{u2_str}]
  let u4P : List Int := [{u4_str}]
  let yFac (m : ℕ) : List Int := if m == 2 then [1] else [0, 1]
  let cFac : List Int := if l == 2 then [1] else if l == 4 then [0, 1] else []
  let wP : List Int :=
    pAdd (pScale (nearGaussContrUb100 2 k l) (pMul (yFac 2) (yFac k)))
         (pScale (nearGaussContrUb100 4 k l) (pMul (yFac 4) (yFac k)))
  let (A, B, cInt) := nearGaussEnv k l
  let cAbs : Int := Int.natAbs cInt
  let envP : List Int :=
    pAdd (pScale (25000 * cAbs) cFac)
      (pAdd (pScale (25 * A) u2P) (pScale (33 * B) u4P))
  pMul envP wP

/-- Degree-3 polynomial `25 * 10^{{11}} * P_5(y)` on `y = ‖U₄‖₂ / ‖U₂‖₂ ∈ [0, {y_max.numerator}/{y_max.denominator}]`. -/
def nearGaussP5Scaled : List Int :=
  pAdd
    (pAdd (nearGaussP5Term 2 0)
      (pAdd (nearGaussP5Term 2 2)
        (pAdd (nearGaussP5Term 2 4)
          (pAdd (nearGaussP5Term 2 6) (nearGaussP5Term 2 8)))))
    (pAdd (nearGaussP5Term 4 0)
      (pAdd (nearGaussP5Term 4 2)
        (pAdd (nearGaussP5Term 4 4)
          (pAdd (nearGaussP5Term 4 6) (nearGaussP5Term 4 8)))))

/-- Check `(27 * {r_bound.numerator} / {r_bound.denominator})^2 (1/2 + y^2)^3 > P_5(y)^2` on `[0, {y_max.numerator}/{y_max.denominator}]` and final thresholds
`s_1 = 1 / {s1_inv}` (`> 1 / 2000`) and `s_0 = 1 / {s0_inv}`. -/
def checkNearGaussPolyAndThresholds : Bool :=
  let sP5 : Int := 2500000000000
  let lhsScale : Int := 729 * {r_sq} * ((sP5 * sP5) / 5000)
  let p5 := nearGaussP5Scaled
  let qPos := pSub (pScale lhsScale [1, 0, 6, 0, 12, 0, 8]) (pMul p5 p5)
  let c32Num : Int := 335 * nearGaussCHi + {48 * r_bound.numerator} * nearGaussScale8
  let c24LoNum : Int := 50 * nearGaussCLo
  let c48LoNum : Int := 25 * nearGaussCLo
  decide ((sP5 * sP5) % 5000 == 0) &&
  segRatStrictOK 6 0 ({y_max.numerator} / {y_max.denominator}) qPos 12 &&
  decide (c32Num ^ 2 < {s1_inv} * c24LoNum ^ 2) &&
  decide (c32Num ^ 2 < {s0_inv} * c48LoNum ^ 2)

/-- Master boolean check for the near-Gaussian third-chaos regime. -/
def checkChaos3NearGauss : Bool :=
  checkExpSqrtBound &&
  checkKPos468 &&
  checkNearGaussScalars &&
  checkNearGaussEnvelopes &&
  checkNearGaussContrTable &&
  checkNearGaussPolyAndThresholds

theorem checkChaos3NearGauss_ok : checkChaos3NearGauss = true := by decide +kernel

end Grothe.Chaos.Third
"""
    check_line_widths("NearGaussCheck.lean", out)
    return out


# ---------------------------------------------------------------------------
# 3. WickGraphData.lean
# ---------------------------------------------------------------------------

def _wg_norm(es: list[tuple[int, int]]) -> tuple[tuple[int, int], ...]:
    return tuple(sorted((min(a, b), max(a, b)) for a, b in es))


def _wg_canon(es: list[tuple[int, int]], n_verts: int) -> tuple[tuple[tuple[int, int], ...], tuple[int, ...]]:
    best = None
    best_p = None
    for p in itertools.permutations(range(n_verts)):
        k = _wg_norm([(p[a], p[b]) for a, b in es])
        if best is None or k < best:
            best = k
            best_p = p
    assert best is not None and best_p is not None
    return best, best_p


def _wg_deg(es: tuple[tuple[int, int], ...], n_verts: int) -> list[int]:
    d = [0] * n_verts
    for a, b in es:
        d[a] += 1
        d[b] += 1
    return d


def _wg_run(n_verts: int, rule: str) -> dict:
    root: tuple[tuple[int, int], ...] = ()
    states: dict = {}
    stack = [root]
    while stack:
        s = stack.pop()
        if s in states:
            continue
        d = _wg_deg(s, n_verts)
        if all(x == 3 for x in d):
            states[s] = None
            continue
        cands = [v for v in range(n_verts) if d[v] < 3]
        v0 = max(cands, key=lambda v: (d[v], -v)) if rule == "max" else min(cands, key=lambda v: (d[v], v))
        succ = []
        for t in range(n_verts):
            if t == v0 or d[t] >= 3:
                continue
            c, p = _wg_canon(list(s) + [(v0, t)], n_verts)
            succ.append((t, c, p))
            stack.append(c)
        states[s] = (v0, 3 - d[v0], succ)
    return states


def _wg_wrap(text: str) -> str:
    out: list[str] = []
    for line in text.splitlines():
        if len(line) <= 100:
            out.append(line)
            continue
        if " + " in line and ("linear_combination" in line or "theorem wg" in line):
            indent = len(line) - len(line.lstrip())
            sub_indent = " " * (indent + 4)
            parts = line.split(" + ")
            cur = parts[0]
            for p in parts[1:]:
                if len(cur) + 3 + len(p) <= 100:
                    cur += " + " + p
                else:
                    out.append(cur)
                    cur = sub_indent + "+ " + p
            out.append(cur)
            continue
        if "gval_step_cert" in line and "(succ := [" in line:
            indent = len(line) - len(line.lstrip())
            sub = " " * (indent + 2)
            idx = line.index("(succ := [")
            head = line[:idx].rstrip()
            tail = line[idx:]
            items = tail.split("), (")
            out.append(head)
            cur = sub + items[0]
            for it in items[1:]:
                cand = cur + "), (" + it
                if len(cand) <= 100:
                    cur = cand
                else:
                    out.append(cur + "),")
                    cur = sub + "  (" + it
            out.append(cur)
            continue
        if "def wg6_" in line and " := [" in line:
            idx = line.index(" := [")
            out.append(line[:idx + 4])
            out.append("  " + line[idx + 4:])
            continue
        out.append(line)
    return "\n".join(out) + "\n"


def render_wick_graphs(spec: dict) -> str:
    rule = str(spec["rule"])
    moments = [(int(n), str(nm)) for n, nm in spec["moments"]]
    defs_out: list[str] = []
    thms_out: list[str] = []

    def lean_frac(q: Fraction) -> str:
        if q.denominator == 1:
            return f"({q.numerator} : ℝ)"
        return f"({q.numerator} / {q.denominator} : ℝ)"

    for n_verts, name in moments:
        st = _wg_run(n_verts, rule)
        keys = sorted(st.keys(), key=lambda s: (len(s), s))
        nm = {s: f"{name}_{i}" for i, s in enumerate(keys)}
        mu = {s: Fraction(0) for s in keys}
        mu[()] = Fraction(1)
        for s in keys:
            if st[s] is None:
                continue
            _, k, succ = st[s]
            for _, c, _ in succ:
                mu[c] += mu[s] / k
        for s in keys:
            es_str = "[" + ", ".join(f"({a}, {b})" for a, b in s) + "]"
            defs_out.append(
                f"/-- A partial graph on {n_verts} vertices. -/\n"
                f"def {nm[s]} : List (Fin {n_verts} × Fin {n_verts}) := {es_str}\n"
            )
        full = [s for s in keys if st[s] is None]
        rhs = " + ".join(f"{lean_frac(mu[s])} * gval E F {nm[s]}" for s in full if mu[s] != 0)
        lines = [
            f"theorem {name}_moment : E (F ^ {n_verts}) = {rhs} := by",
            f"  rw [← gval_empty E F (N := {n_verts})]",
            f"  change gval E F {nm[()]} = _",
        ]
        lc = []
        for s in keys:
            if st[s] is None or mu[s] == 0:
                continue
            v0, k, succ = st[s]
            idx_s = nm[s].split("_")[-1]
            sl = "[" + ", ".join(
                f"({t}, ![{', '.join(str(x) for x in p)}], {nm[c]})" for t, c, p in succ
            ) + "]"
            lines.append(f"  have h{idx_s} : (({k} : ℕ) : ℝ) * gval E F {nm[s]} = _ :=")
            lines.append(f"    gval_step_cert hE hF (v₀ := {v0}) (succ := {sl}) (by decide +kernel)")
            lc.append(f"{lean_frac(mu[s] / k)} * h{idx_s}")
        lines.extend([
            "  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,",
            "    Nat.cast_ofNat, Nat.cast_one] at *",
            "  linear_combination " + " + ".join(lc),
        ])
        thms_out.append("\n".join(lines))

    raw = (
        "import Grothe.Chaos.Third.WickGraph\n\n"
        "/-!\n"
        "# The second, fourth and sixth moments of a cubic chaos as multigraph sums\n\n"
        "Generated by `tools/gen_third_chaos.py` from `data/third-chaos/wick_graphs.json`;\n"
        "do not edit.\n"
        "The edge-step certificates (`gval_step_cert`) of the moments `E F²`, `E F⁴`, `E F⁶`\n"
        "of a cubic chaos, ending in the closed (cubic) multigraphs. Each partial graph is stored\n"
        "in canonical form (normalised sorted edge list).\n"
        "-/\n\n"
        "namespace Grothe.Chaos.Third\n\n"
        "noncomputable section\n\n"
        + "\n".join(defs_out)
        + "\nsection moments\n\n"
        "variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}\n"
        "  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos3 F)\n"
        "include hE hF\n\n"
        + "\n\n".join(thms_out)
        + "\n\nend moments\n\nend\n\nend Grothe.Chaos.Third\n"
    )
    out = _wg_wrap(raw)
    check_line_widths("WickGraphData.lean", out)
    return out


# ---------------------------------------------------------------------------
# Entry point
# ---------------------------------------------------------------------------

def run(root: Path = ROOT, *, check: bool = False) -> int:
    data_dir = root / "data" / "third-chaos"
    tc_dir = root / "Grothe" / "Chaos" / "Third"
    rows_dir = tc_dir / "Rows"

    sha_errors = verify_sha256sums(data_dir)
    if sha_errors:
        for err in sha_errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1

    collar = json.loads((data_dir / "cert_v3_collar.json").read_text(encoding="utf-8"))
    bulk = json.loads((data_dir / "cert_v3_sos_458.json").read_text(encoding="utf-8"))
    ng_cfg = json.loads((data_dir / "near_gauss.json").read_text(encoding="utf-8"))
    wg_cfg = json.loads((data_dir / "wick_graphs.json").read_text(encoding="utf-8"))

    row_specs: list[tuple[str, dict]] = []
    for r in collar["rows"]:
        row_specs.append(("data/third-chaos/cert_v3_collar.json", r))
    for r in bulk["rows"][1:]:
        row_specs.append(("data/third-chaos/cert_v3_sos_458.json", r))
    row_specs.append(("data/third-chaos/cert_v3_sos_458.json", bulk["rows"][0]))

    if len(row_specs) != 24:
        print(f"ERROR: expected 24 SOS rows, got {len(row_specs)}", file=sys.stderr)
        return 1

    expected_files: dict[Path, str] = {}
    expected_row_names = {f"Row{idx:02d}.lean" for idx in range(len(row_specs))}
    for idx, (src_label, raw) in enumerate(row_specs):
        expected_files[rows_dir / f"Row{idx:02d}.lean"] = render_sos_row(idx, src_label, raw)
    expected_files[tc_dir / "NearGaussCheck.lean"] = render_near_gauss(ng_cfg)
    expected_files[tc_dir / "WickGraphData.lean"] = render_wick_graphs(wg_cfg)

    if not check:
        rows_dir.mkdir(parents=True, exist_ok=True)
        for stale in sorted(rows_dir.glob("*.lean")):
            if stale.name not in expected_row_names:
                stale.unlink()
        for target, content in expected_files.items():
            target.write_text(content, encoding="utf-8")
        print(f"Wrote {len(expected_files)} generated Lean files under Grothe/Chaos/Third/")
        return 0

    mismatches: list[str] = []
    if rows_dir.exists():
        for existing in sorted(rows_dir.glob("*.lean")):
            if existing.name not in expected_row_names:
                mismatches.append(f"unexpected file {existing.relative_to(root)}")

    for target, content in expected_files.items():
        if not target.exists() or target.read_text(encoding="utf-8") != content:
            mismatches.append(str(target.relative_to(root)))

    if mismatches:
        print("Out-of-date generated files:", ", ".join(mismatches), file=sys.stderr)
        return 1
    print(f"OK: all {len(expected_files)} generated ThirdChaos Lean files and SHA256SUMS match.")
    return 0


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if [a for a in args if a != "--check"]:
        print(f"usage: {sys.argv[0]} [--check]", file=sys.stderr)
        return 2
    return run(ROOT, check="--check" in args)


if __name__ == "__main__":
    raise SystemExit(main())
