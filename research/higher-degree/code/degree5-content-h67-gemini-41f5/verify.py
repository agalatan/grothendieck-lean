#!/usr/bin/env python3
"""Zero-float, zero-Decimal, zero-assert exact Fraction verifier & C++17 replay auditor
for Subtask 5 (Refs #623, #453): Continuum (u, chi) H7 law-program cover and H6 content bounds
across all 26 covering pieces P03..P28 ([3/5, 886227/10^6] supset [3/5, sqrt(pi)/2]) of g80.

Agent-ID: gemini-41f5.
Python 3 standard library only (`python3 -IB verify.py` and `python3 -IB -O verify.py` run
identical checks). Zero floating-point literals, types, or calls; zero Decimal; zero assert.

Verifies:
  1. Static source audit of `certify_g80_h67.cpp` (compile-time `-DNDEBUG` rejection guard,
     `FE_UPWARD` rounding-mode enforcement, zero `libm` transcendentals, zero `strtod`/`atof`).
  2. Cryptographic SHA-256 receipt binding (`result.json` -> `certify_g80_h67.cpp`,
     `g80_cover_spec.json`, `certs_manifest.json`, and all `certs_shard_*.json` shards),
     plus `< 300 KB` file-size discipline across code and source directories.
  3. Exact Machin `pi` and `sqrt(pi)` bounds; contiguous 26-piece cover `P03..P28` of
     `[3/5, 886227/10^6] supset [3/5, sqrt(pi)/2]`; exact `(E2)` parabola room at `tau = 1000/1403`,
     `eta_AB + eta_h <= room`, and sharp remote energy cap `u_cap_hi >= (16/25)(pi_hi/4 - a_j^2)`
     from `(R1)` + `Grothe.LowerAnalytic.BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four`.
  4. Exact 192-bit Kummer + Cauchy-Schwarz Rice upper tangents (`29` tangents), Coupled-Gram
     parameters `s_g >= 2`, Kantorovich knot monotonicity, two-tilt concavity & Topkis `(T2)`
     quadratic `mu_eff` bounds, exact `LOW_U_DF` analytical `O(u^3)` verification from
     `row_summaries`, and exact `U >= U_0` cubic tail dominance across EVERY certificate.
  5. Exact 2D event-slab sweep on `[0, u_cap_hi(a_j)] x [0, 42]` across all 26 pieces `P03..P28`,
     proving both pairwise interior disjointness and zero uncovered holes (defeating equal-area
     overlap-plus-hole corruptions).
  6. Exact `H6` structured-family verification (`256/63` 1D Wick-junta limit, `junta_u1e6_controls`
     brackets, comparison of certified `min_theta` against `6.3.28, 6.3.36, 6.3.37, 6.3.39`,
     unconditional pure-DF piece tally, and exact `c = 1, 2, 4` Hurwitz-Radon proper-Gaussian
     cubic algebra & fourth cumulants `chi = 6/c in {6, 3, 3/2}`), plus exact `Exp(1)`
     zero-expectation Stein base identity audit on every `c_m` in `c_rat`.
  7. Optional `--replay-cpp [--threads N]`: recompiles `certify_g80_h67.cpp` under strict flags,
     emits the canonical integer certificate stream from the JSON shards, replays `--verify-stream`
     from scratch, and checks exact agreement with `result.json`.
"""

import argparse
from fractions import Fraction
import hashlib
import json
import math
import os
import re
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "../../../.."))
SOURCES_DIR = os.path.join(REPO, "research", "higher-degree", "sources", "degree5-content-h67-gemini-41f5")
G80LC_CERT_PATH = os.path.join(REPO, "research", "higher-degree", "code", "degree5-g80-law-caps-gemini-41f5", "certificate.json")


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, algebraic, cryptographic, or partition gate fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(f"VERIFICATION FAILED: {msg}")


def load_json_exact(path: str):
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f, parse_float=Fraction)


def sha256_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(65536)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def parse_rat(pair) -> Fraction:
    check(isinstance(pair, list) and len(pair) == 2, f"Expected [num, den] pair, got {pair!r}")
    num, den = pair[0], pair[1]
    check(isinstance(num, int) and not isinstance(num, bool), f"Non-int numerator: {num!r}")
    check(isinstance(den, int) and not isinstance(den, bool) and den > 0, f"Invalid denominator: {den!r}")
    max_i53 = (1 << 53) - 1
    check(-max_i53 <= num <= max_i53 and den <= max_i53, f"Rational {pair!r} exceeds 2^53-1 exact binary64 range")
    return Fraction(num, den)


def parse_hex(s: str) -> Fraction:
    """Pure integer parser for IEEE-754 hexfloat strings (zero floating-point operations)."""
    check(isinstance(s, str) and len(s.strip()) > 0, f"Invalid hexfloat string: {s!r}")
    t = s.strip()
    sign = -1 if t.startswith("-") else 1
    if t[0] in "+-":
        t = t[1:]
    check(t.startswith(("0x", "0X")) and ("p" in t or "P" in t), f"Malformed hexfloat: {s!r}")
    mant_str, exp_str = t[2:].lower().split("p", 1)
    exp = int(exp_str, 10)
    ip, fp = mant_str.split(".", 1) if "." in mant_str else (mant_str, "")
    digits = ip + fp
    check(len(digits) > 0, f"Empty hexfloat mantissa: {s!r}")
    mant = int(digits, 16)
    if mant == 0:
        return Fraction(0)
    sh = exp - 4 * len(fp)
    val = Fraction(mant << sh, 1) if sh >= 0 else Fraction(mant, 1 << (-sh))
    return -val if sign < 0 else val


def fmt_dec_dn(q: Fraction, digits: int = 6) -> str:
    q = Fraction(q)
    unit = 10 ** digits
    if q >= 0:
        sc = (q.numerator * unit) // q.denominator
        return f"{sc // unit}.{str(sc % unit).zfill(digits)}"
    aq = -q
    sc = (aq.numerator * unit + aq.denominator - 1) // aq.denominator
    return f"-{sc // unit}.{str(sc % unit).zfill(digits)}"


def fmt_dec_up(q: Fraction, digits: int = 6) -> str:
    q = Fraction(q)
    unit = 10 ** digits
    if q >= 0:
        sc = (q.numerator * unit + q.denominator - 1) // q.denominator
        return f"{sc // unit}.{str(sc % unit).zfill(digits)}"
    aq = -q
    sc = (aq.numerator * unit) // aq.denominator
    if sc == 0:
        return f"0.{'0' * digits}"
    return f"-{sc // unit}.{str(sc % unit).zfill(digits)}"


# ==================== 1. STATIC C++17 SOURCE SCAN ====================
FORBIDDEN_LIBM_RE = re.compile(
    r"\b(?:sin|cos|tan|asin|acos|atan|atan2|sinh|cosh|tanh|asinh|acosh|atanh|"
    r"exp|exp2|expm1|log|log2|log10|log1p|pow|hypot|cbrt|erf|erfc|tgamma|lgamma)\s*\("
)
FORBIDDEN_PARSE_RE = re.compile(r"\b(?:strtod|strtof|strtold|atof|stod|stof|stold)\s*\(")


def strip_cpp_comments_and_strings(src: str) -> str:
    out = []
    i = 0
    n = len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "*":
            i += 2
            while i + 1 < n and not (src[i] == "*" and src[i + 1] == "/"):
                if src[i] == "\n":
                    out.append("\n")
                i += 1
            i += 2
        elif c in ('"', "'"):
            quote = c
            out.append(" ")
            i += 1
            while i < n and src[i] != quote:
                if src[i] == "\\" and i + 1 < n:
                    i += 2
                else:
                    if src[i] == "\n":
                        out.append("\n")
                    i += 1
            i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def audit_cpp_source(cpp_path: str) -> None:
    check(os.path.isfile(cpp_path), f"Missing C++17 certifier source: {cpp_path}")
    with open(cpp_path, "r", encoding="utf-8") as f:
        raw = f.read()
    stripped = strip_cpp_comments_and_strings(raw)
    check(re.search(r"#\s*ifdef\s+NDEBUG\s*\n\s*#\s*error", stripped) is not None,
          "certify_g80_h67.cpp missing compile-time #ifdef NDEBUG #error guard")
    check("fesetround(FE_UPWARD)" in stripped and "fegetround() != FE_UPWARD" in stripped,
          "certify_g80_h67.cpp missing FE_UPWARD rounding-mode enforcement")
    check("verify_stein_exp1_zero_expectation" in stripped and "eval_stein_base_panel" in stripped,
          "certify_g80_h67.cpp missing Exp(1) Stein zero-expectation self-test")
    m_libm = FORBIDDEN_LIBM_RE.search(stripped)
    check(m_libm is None, f"Forbidden libm transcendental call in C++ source: {m_libm.group(0) if m_libm else ''}")
    m_parse = FORBIDDEN_PARSE_RE.search(stripped)
    check(m_parse is None, f"Forbidden float parser call in C++ source: {m_parse.group(0) if m_parse else ''}")


# ==================== 2. EXACT RATIONAL TRANSCENDENTAL BOUNDS ====================
DYADIC_S = 1 << 192


def dyadic_lo(q: Fraction, S: int = DYADIC_S) -> Fraction:
    return Fraction((q.numerator * S) // q.denominator, S)


def dyadic_hi(q: Fraction, S: int = DYADIC_S) -> Fraction:
    return Fraction((q.numerator * S + q.denominator - 1) // q.denominator, S)


def atan_inv_int_bounds(q: int, terms: int = 28):
    q2 = q * q
    s = Fraction(0)
    pw = Fraction(1, q)
    for k in range(terms):
        term = pw / (2 * k + 1)
        s = s + term if (k % 2 == 0) else s - term
        pw /= q2
    rem = pw / (2 * terms + 1)
    return (s, s + rem) if (terms % 2 == 0) else (s - rem, s)


def verify_pi_and_sqrt_pi():
    a5_lo, a5_hi = atan_inv_int_bounds(5, 28)
    a239_lo, a239_hi = atan_inv_int_bounds(239, 12)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    rt_pi_lo = Fraction(177245385090551602729816748, 10 ** 26)
    rt_pi_hi = Fraction(177245385090551602729816749, 10 ** 26)
    check(rt_pi_lo * rt_pi_lo <= pi_lo, "rt_pi_lo^2 > pi_lo")
    check(rt_pi_hi * rt_pi_hi >= pi_hi, "rt_pi_hi^2 < pi_hi")
    return pi_lo, pi_hi, rt_pi_lo, rt_pi_hi


def exp_pos_rational_bounds(x_frac: Fraction):
    check(Fraction(0) <= x_frac <= Fraction(100), f"exp input out of [0, 100]: {x_frac}")
    if x_frac == 0:
        return Fraction(1), Fraction(1)
    k = 0
    z = x_frac
    while z > Fraction(1, 2):
        z /= 2
        k += 1
    s = Fraction(1)
    t = Fraction(1)
    for m in range(1, 24):
        t = t * z / m
        s += t
    rem = 2 * (t * z / 24)
    lo, hi = dyadic_lo(s), dyadic_hi(s + rem)
    for _ in range(k):
        lo = dyadic_lo(lo * lo)
        hi = dyadic_hi(hi * hi)
    return lo, hi


def exp_neg_rational_bounds(x_frac: Fraction):
    lo_p, hi_p = exp_pos_rational_bounds(x_frac)
    return dyadic_lo(Fraction(1) / hi_p), dyadic_hi(Fraction(1) / lo_p)


def kummer_rho_bounds(x_frac: Fraction, rt_pi_lo: Fraction, rt_pi_hi: Fraction):
    check(Fraction(0) <= x_frac <= Fraction(80), f"Kummer x_frac out of [0, 80]: {x_frac}")
    terms = max(85, int(4 * x_frac) + 45)
    check(Fraction(2 * terms + 1, 2 * terms * terms) * x_frac <= Fraction(1, 3), "Kummer tail ratio > 1/3")
    inv_exp_lo, inv_exp_hi = exp_neg_rational_bounds(x_frac)
    s0_lo = s0_hi = s1_lo = s1_hi = t0_lo = t0_hi = Fraction(1)
    for m in range(1, terms):
        fac = Fraction(2 * m + 1, 2 * m * m) * x_frac
        t0_lo = dyadic_lo(t0_lo * fac)
        t0_hi = dyadic_hi(t0_hi * fac)
        s0_lo += t0_lo
        s0_hi += t0_hi
        s1_lo += dyadic_lo(t0_lo / (m + 1))
        s1_hi += dyadic_hi(t0_hi / (m + 1))
    next_t_hi = dyadic_hi(t0_hi * Fraction(2 * terms + 1, 2 * terms * terms) * x_frac)
    rem0 = dyadic_hi(Fraction(3, 2) * next_t_hi)
    rem1 = dyadic_hi(rem0 / (terms + 1))
    rho_lo = dyadic_lo((rt_pi_lo / 2) * inv_exp_lo * s0_lo)
    rho_hi = dyadic_hi((rt_pi_hi / 2) * inv_exp_hi * (s0_hi + rem0))
    rhop_lo = dyadic_lo((rt_pi_lo / 4) * inv_exp_lo * s1_lo)
    rhop_hi = dyadic_hi((rt_pi_hi / 4) * inv_exp_hi * (s1_hi + rem1))
    return rho_lo, rho_hi, rhop_lo, rhop_hi


def frac_sqrt_bounds(q: Fraction):
    check(q >= 0, f"Negative input to frac_sqrt_bounds: {q}")
    if q == 0:
        return Fraction(0), Fraction(0)
    scale = 1 << 64
    num, den = q.numerator, q.denominator
    val_lo = (num * scale * scale) // den
    val_hi = (num * scale * scale + den - 1) // den
    r_lo = math.isqrt(val_lo)
    r_hi = math.isqrt(val_hi)
    if r_hi * r_hi < val_hi:
        r_hi += 1
    lo = Fraction(r_lo, scale)
    hi = Fraction(r_hi, scale)
    check(lo * lo <= q and hi * hi >= q, "frac_sqrt_bounds internal postcondition failed")
    return lo, hi


def stein_base_exact(cm: Fraction, u_val: Fraction) -> Fraction:
    # Exact B_m(U) = U f_m(U) - (f_m(U) + U f_m'(U)) = c_m - c_m^2/(c_m + U) - c_m^2/(c_m + U)^2:
    cp = cm + u_val
    return cm - (cm * cm) / cp - (cm * cm) / (cp * cp)


def verify_stein_exp1_exact(c_rat: list, base_fn=stein_base_exact, *, check_algebra: bool = True) -> None:
    # 1. Exact algebraic check U*f - (f + U*f') == B_m(U) on rational probes:
    if check_algebra:
        for cm in c_rat:
            for u_probe in (Fraction(0), Fraction(1, 2), Fraction(1), Fraction(2), Fraction(10), Fraction(256)):
                cp = cm + u_probe
                f_val = cm / cp
                fp_val = -cm / (cp * cp)
                rhs = u_probe * f_val - (f_val + u_probe * fp_val)
                check(base_fn(cm, u_probe) == rhs, f"Stein algebraic identity mismatch at c_m={cm}, U={u_probe}")
    # 2. Rigorous pure-Fraction Exp(1) expectation enclosure on [0, 36] + tail [0, c_m * e^{-36}]:
    n_pan = 128
    u_max = Fraction(36)
    u_pts = [u_max * Fraction(i * i, n_pan * n_pan) for i in range(n_pan + 1)]
    e_bnds = [exp_neg_rational_bounds(up) for up in u_pts]
    e_top_hi = e_bnds[-1][1]
    for cm in c_rat:
        acc_lo = Fraction(0)
        acc_hi = Fraction(0)
        for i in range(n_pan):
            w_lo = max(Fraction(0), e_bnds[i][0] - e_bnds[i + 1][1])
            w_hi = max(Fraction(0), e_bnds[i][1] - e_bnds[i + 1][0])
            b_lo = base_fn(cm, u_pts[i])
            b_hi = base_fn(cm, u_pts[i + 1])
            check(b_lo <= b_hi, f"Stein base not nondecreasing on panel {i} at c_m={cm}")
            acc_lo += (w_lo * b_lo) if b_lo >= 0 else (w_hi * b_lo)
            acc_hi += (w_hi * b_hi) if b_hi >= 0 else (w_lo * b_hi)
        tot_lo = acc_lo
        tot_hi = acc_hi + cm * e_top_hi
        check(tot_lo <= 0 <= tot_hi, f"Exp(1) Stein zero-expectation failed at c_m={cm}: [{tot_lo}, {tot_hi}]")


# ==================== 3. COVER SPEC, 2D SWEEP & EXACT RATIONAL CERT AUDIT ====================
def parse_g80lc_dyadic(entry) -> Fraction:
    check(isinstance(entry, list) and len(entry) == 3 and all(isinstance(v, int) for v in entry),
          f"Malformed G80LC dyadic entry: {entry}")
    sign, mant, exp = entry
    check(sign in (0, 1) and mant >= 0, f"Invalid G80LC dyadic sign/mantissa: {entry}")
    val = Fraction(mant, 1 << (-exp)) if exp < 0 else Fraction(mant << exp, 1)
    return -val if sign else val


def verify_cover_spec(spec: dict, pi_hi: Fraction, rt_pi_hi: Fraction, g80lc_path: str = G80LC_CERT_PATH):
    check(spec.get("schema") == "g80_h67_continuum_cover_v1", "Invalid g80_cover_spec.json schema")
    check(os.path.isfile(g80lc_path), f"Missing master G80LC certificate.json at {g80lc_path}")
    g80lc = load_json_exact(g80lc_path)
    g80lc_rows = {r["tag"]: r for r in g80lc["rows"]}
    gm = spec["game"]
    check(parse_rat(gm["e1"]) == Fraction(4, 5), "g80 e1 != 4/5")
    check(parse_rat(gm["p1"]) == Fraction(5, 4), "g80 p1 != 5/4")
    check(parse_rat(gm["eta"]) == Fraction(341, 2500), "g80 eta != 341/2500")
    tau = parse_rat(gm["tau"])
    check(tau == Fraction(1000, 1403), "g80 tau != 1000/1403")
    check(gm["chi_max"] == 42, "g80 chi_max != 42")
    rho_star_hi = parse_rat(gm["rho_star_hi"])
    check(rho_star_hi == Fraction(886227, 1000000) and rho_star_hi > rt_pi_hi / 2,
          "rho_star_hi must strictly exceed sqrt(pi)/2")
    c3_hi = parse_rat(gm["c3_hi"])
    check(c3_hi == Fraction(1329341, 1000000) and c3_hi >= Fraction(3, 4) * rt_pi_hi,
          "c3_hi must bound Gamma(5/2) = (3/4)sqrt(pi) from above")
    check(parse_rat(gm["cover_t_lo"]) == Fraction(3, 5), "cover_t_lo != 3/5")
    check(parse_rat(gm["cover_t_hi"]) == rho_star_hi, "cover_t_hi != rho_star_hi")

    rows_map = {}
    for r in spec["rows"]:
        tag = r["row_tag"]
        check(tag not in rows_map, f"Duplicate row_tag {tag}")
        rl = g80lc_rows.get(tag)
        check(rl is not None, f"Row {tag} missing from master G80LC certificate.json")
        check([r["ints"][k] for k in ("l", "beta", "bA", "bB", "nu5")] == rl["ints"],
              f"Row {tag} integer parameters differ from G80LC")
        if rl.get("has_stein") and rl.get("C_cert_stein_dy") is not None:
            c_g80lc = parse_g80lc_dyadic(rl["C_cert_stein_dy"])
        else:
            c_g80lc = parse_g80lc_dyadic(rl["C_cert_star_dy"])
        cj_spec = parse_rat(r["Cj"])
        check(cj_spec >= c_g80lc, f"Row {tag} Cj ({cj_spec}) lies below master G80LC certified cap ({c_g80lc})")
        t1, t2 = r["tilt1"], r["tilt2"]
        check(parse_rat(t1["sigA"]) == Fraction(7, 20) and parse_rat(t1["sigB"]) == Fraction(1, 8),
              f"Row {tag} tilt1 != (7/20, 1/8)")
        check(parse_rat(t1["b"]) == 0 and parse_rat(t1["mu0"]) == parse_rat(t1["mug"]) > 0,
              f"Row {tag} tilt1 must have b=0 and mu0=mug>0")
        check(parse_rat(t2["sigA"]) == Fraction(2, 5) and parse_rat(t2["sigB"]) == Fraction(3, 20),
              f"Row {tag} tilt2 != (2/5, 3/20)")
        check(parse_rat(t2["b"]) >= 0 and parse_rat(t2["mu0"]) >= parse_rat(t2["mug"]) > 0,
              f"Row {tag} tilt2 invalid (T2) parameters")
        rows_map[tag] = r

    pieces = spec["pieces"]
    check(len(pieces) == 26, f"Expected 26 pieces P03..P28, got {len(pieces)}")
    check(pieces[0]["a_num"] == 600000 and pieces[-1]["b_num"] == 886227,
          "Pieces do not span [600000/10^6, 886227/10^6]")

    e1_sq = Fraction(16, 25)
    pieces_map = {}
    for idx, p in enumerate(pieces):
        check(p["piece_idx"] == idx + 3, f"Non-sequential piece_idx at {p['piece_id']}")
        a_num, b_num = p["a_num"], p["b_num"]
        check(isinstance(a_num, int) and isinstance(b_num, int) and a_num < b_num,
              f"Invalid interval on {p['piece_id']}")
        if idx > 0:
            check(a_num == pieces[idx - 1]["b_num"],
                  f"Gap/overlap between {pieces[idx - 1]['piece_id']} and {p['piece_id']}")
        r = rows_map.get(p["row_tag"])
        check(r is not None, f"Piece {p['piece_id']} references unknown row {p['row_tag']}")
        a_q = Fraction(a_num, 1000000)
        b_q = Fraction(b_num, 1000000)
        l_q = Fraction(r["ints"]["l"], 1000000)
        cj_q = parse_rat(r["Cj"])
        # Convex parabola t^2 - 2 l_j t + C_j maximized on [a_q, b_q] at endpoints:
        val_a = a_q * a_q - 2 * l_q * a_q + cj_q
        val_b = b_q * b_q - 2 * l_q * b_q + cj_q
        room = tau - max(val_a, val_b)
        eta_ab = parse_rat(p["eta_AB"])
        eta_h = parse_rat(p["eta_h"])
        kap_ab = parse_rat(p["kappa_AB"])
        ucap = parse_rat(p["u_cap_hi"])
        check(room > 0 and eta_ab > 0 and eta_h > 0 and eta_ab + eta_h <= room,
              f"Piece {p['piece_id']} violates eta_AB + eta_h <= room")
        check(Fraction(0) < kap_ab < Fraction(1), f"Piece {p['piece_id']} kappa_AB out of (0, 1)")
        sharp_ucap = e1_sq * (pi_hi / 4 - a_q * a_q)
        check(ucap >= sharp_ucap and ucap > 0,
              f"Piece {p['piece_id']} u_cap_hi below sharp (R1)+BufferedCubicRadius cap")
        pieces_map[p["piece_idx"]] = p
    return rows_map, pieces_map


def verify_piece_2d_partition_exact(piece: dict, piece_certs: list) -> None:
    """Exact 2D event-slab sweep proving pairwise interior disjointness and zero holes
    across ALL (u, chi) in [0, u_cap_hi] x [0, 42]."""
    pid = piece["piece_id"]
    ucap = parse_rat(piece["u_cap_hi"])
    chi_top = Fraction(42)
    check(len(piece_certs) >= 2, f"{pid} has fewer than 2 certificates")

    u_events = {Fraction(0), ucap}
    rects = []
    total_area = Fraction(0)
    for c in piece_certs:
        ulo = parse_rat(c["u_lo"])
        uhi = parse_rat(c["u_hi"])
        clo = parse_rat(c["chi_lo"])
        chi = parse_rat(c["chi_hi"])
        check(Fraction(0) <= ulo < uhi <= ucap, f"{c['cert_id']} u-interval [{ulo}, {uhi}] out of [0, {ucap}]")
        check(Fraction(0) <= clo < chi <= chi_top, f"{c['cert_id']} chi-interval [{clo}, {chi}] out of [0, 42]")
        if c["kind"] == "LOW_U_DF":
            check(ulo == 0, f"{c['cert_id']} LOW_U_DF must start at u_lo = 0")
        else:
            check(ulo > 0, f"{c['cert_id']} {c['kind']} must have u_lo > 0")
        u_events.add(ulo)
        u_events.add(uhi)
        rects.append((ulo, uhi, clo, chi, c["cert_id"]))
        total_area += (uhi - ulo) * (chi - clo)

    check(total_area == ucap * chi_top,
          f"{pid} total rectangle area {total_area} != target area {ucap * chi_top}")

    u_sorted = sorted(u_events)
    check(u_sorted[0] == 0 and u_sorted[-1] == ucap, f"{pid} u_sorted endpoints mismatch")
    for r_idx in range(len(u_sorted) - 1):
        ua, ub = u_sorted[r_idx], u_sorted[r_idx + 1]
        slab_chi = []
        for ulo, uhi, clo, chi, cid in rects:
            # Because u_sorted contains every ulo and uhi, no rectangle can partially overlap (ua, ub):
            if ulo < ub and uhi > ua:
                check(ulo <= ua and uhi >= ub, f"{cid} partially crosses elementary u-slab")
                slab_chi.append((clo, chi, cid))
        check(len(slab_chi) > 0, f"{pid} uncovered empty u-slab [{ua}, {ub}]")
        slab_chi.sort(key=lambda x: (x[0], x[1]))
        check(slab_chi[0][0] == 0,
              f"{pid} gap at chi=0 on u-slab [{ua}, {ub}] (starts at {slab_chi[0][0]})")
        for m in range(len(slab_chi) - 1):
            c_end = slab_chi[m][1]
            c_nxt = slab_chi[m + 1][0]
            check(c_end == c_nxt,
                  f"{pid} chi {'overlap' if c_end > c_nxt else 'gap'} on u-slab [{ua}, {ub}] "
                  f"between {slab_chi[m][2]} (..{c_end}) and {slab_chi[m + 1][2]} ({c_nxt}..)")
        check(slab_chi[-1][1] == chi_top,
              f"{pid} gap at chi=42 on u-slab [{ua}, {ub}] (ends at {slab_chi[-1][1]})")


def eval_m_lambda_hi_exact(c1_q: Fraction, c2_q: Fraction, u_hi_q: Fraction, chi_hi_q: Fraction) -> Fraction:
    x1 = max(Fraction(0), c1_q)
    x2 = max(Fraction(0), c2_q)
    if x1 == 0 and x2 == 0:
        return Fraction(0)
    box_top = 2 * u_hi_q * x1 + u_hi_q * x2
    _, r_hi = frac_sqrt_bounds(Fraction(1, 2) * chi_hi_q * u_hi_q * u_hi_q)
    _, nrm_hi = frac_sqrt_bounds(x1 * x1 + x2 * x2)
    return min(box_top, r_hi * nrm_hi)


def verify_cert_exact(cert: dict, hdr_q: dict, rsum: dict, spec_piece: dict, spec_row: dict) -> None:
    """Verify multiplier signs, two-tilt concavity & Topkis (T2) mu_eff, LOW_U_DF analytical
    inequality, and exact U >= U0 cubic tail dominance in pure Fraction arithmetic."""
    cid = cert["cert_id"]
    kind = cert["kind"]
    check(kind in ("LOW_U_DF", "INFEAS_R1", "KAEP_DF", "H7_ALLOW"), f"{cid} invalid kind {kind!r}")
    check(cert["piece_idx"] == spec_piece["piece_idx"] and cert["row_tag"] == spec_piece["row_tag"],
          f"{cid} piece/row binding mismatch")

    t_a = parse_rat(cert["t_a"])
    u_lo = parse_rat(cert["u_lo"])
    u_hi = parse_rat(cert["u_hi"])
    chi_lo = parse_rat(cert["chi_lo"])
    chi_hi = parse_rat(cert["chi_hi"])
    eta_ab = parse_rat(cert["eta_AB"])
    kap_ab = parse_rat(cert["kappa_AB"])
    w_bl = parse_rat(cert["w_blend"])
    mu0_w = parse_rat(cert["mu0_w"])
    b_w = parse_rat(cert["b_w"])
    mug_w = parse_rat(cert["mug_w"])
    x_cap = parse_rat(cert["x_cap"])
    c_cap_sq = parse_rat(cert["C_cap_sq"])
    mu_eff = parse_rat(cert["mu_eff"])
    theta_cert = parse_rat(cert["theta_cert"])

    check(t_a == Fraction(spec_piece["a_num"], 1000000), f"{cid} t_a != piece a_num")
    check(eta_ab == parse_rat(spec_piece["eta_AB"]) and kap_ab == parse_rat(spec_piece["kappa_AB"]),
          f"{cid} eta_AB / kappa_AB mismatch with spec")
    check(Fraction(0) <= w_bl <= Fraction(1), f"{cid} w_blend out of [0, 1]")

    t1, t2 = spec_row["tilt1"], spec_row["tilt2"]
    exp_mu0 = (1 - w_bl) * parse_rat(t1["mu0"]) + w_bl * parse_rat(t2["mu0"])
    exp_bw = (1 - w_bl) * parse_rat(t1["b"]) + w_bl * parse_rat(t2["b"])
    exp_mug = (1 - w_bl) * parse_rat(t1["mug"]) + w_bl * parse_rat(t2["mug"])
    check(mu0_w == exp_mu0 and b_w == exp_bw and mug_w == exp_mug, f"{cid} blended (T2) parameter mismatch")

    c6 = Fraction(4045313, 100000)
    _, rt_chi_hi = frac_sqrt_bounds(chi_hi)
    M3_hi = Fraction(6) + Fraction(9) * chi_hi + c6 * chi_hi * rt_chi_hi

    if kind == "LOW_U_DF":
        check(u_lo == 0 and u_hi > 0 and chi_lo == 0 and chi_hi == 42, f"{cid} invalid LOW_U_DF domain")
        check(w_bl == 0 and b_w == 0 and theta_cert == 0 and mu_eff == mu0_w, f"{cid} invalid LOW_U_DF tilt")
        mhpA = rsum["M_hp_hi"][0] + Fraction(7, 20) * rsum["M_hp_hi"][2]
        mhpB = rsum["M_hp_hi"][1] + Fraction(1, 8) * rsum["M_hp_hi"][2]
        B_sum_hi = (mhpA * mhpA + mhpB * mhpB) * (u_hi ** 3) * M3_hi
        slope_loss = max(Fraction(0), rsum["C_psi2_hi"] - rsum["kq_lo"])
        bud_lo = kap_ab * (-slope_loss * u_hi) + eta_ab
        check(bud_lo > 0, f"{cid} LOW_U_DF nonpositive budget")
        check(B_sum_hi - 4 * mu_eff * bud_lo <= Fraction(-1, 10 ** 9), f"{cid} LOW_U_DF inequality failed")
        return

    c0 = parse_rat(cert["c0"])
    c1 = parse_rat(cert["c1"])
    a2_hi = parse_rat(cert["a2_hi"])
    a2_lo = parse_rat(cert["a2_lo"])
    a3 = parse_rat(cert["a3"])
    a_sq = parse_rat(cert["a_sq"])
    bv = parse_rat(cert["beta_v"])
    bst = parse_rat(cert["beta_st"])
    nu1 = parse_rat(cert["nu1"])
    nu2 = parse_rat(cert["nu2"])
    lam_S0 = parse_rat(cert["lam_S0"])
    mu_S = parse_rat(cert["mu_S"])
    lam_gram = [parse_rat(x) for x in cert["lam_gram"]]
    eta_stein = [parse_rat(x) for x in cert["eta_stein"]]
    gam_rice = [parse_rat(x) for x in cert["gam_rice"]]

    check(a2_hi >= 0 and a2_lo >= 0 and a3 > 0 and a_sq >= 0, f"{cid} invalid moment multiplier signs")
    check(nu1 >= 0 and nu2 >= 0 and lam_S0 >= 0 and mu_S > 0, f"{cid} invalid Stein/Cone-K multiplier signs")
    check(len(lam_gram) == len(hdr_q["s_gram"]) and all(x >= 0 for x in lam_gram), f"{cid} invalid lam_gram")
    check(len(eta_stein) == len(hdr_q["c_rat"]), f"{cid} eta_stein length mismatch")
    check(len(gam_rice) == len(hdr_q["lams_rice"]) and all(x >= 0 for x in gam_rice), f"{cid} invalid gam_rice")
    lam_S = lam_S0 + sum(lam_gram)
    check(lam_S > 0, f"{cid} nonpositive lam_S")

    is_infeas = (kind == "INFEAS_R1")
    rho_star_hi = Fraction(886227, 1000000)
    e1 = Fraction(4, 5)
    offset = (Fraction(1) if is_infeas else Fraction(0)) + c0 + c1
    offset += a2_hi * (2 + chi_hi) - a2_lo * (2 + chi_lo) + a3 * M3_hi + a_sq * rho_star_hi
    offset += 2 * bst - Fraction(2, 3) * nu1
    for gk, lk in zip(gam_rice, hdr_q["lams_rice"]):
        if gk > 0:
            offset -= gk * (t_a + (lk * u_lo) / e1)

    sigA = (1 - w_bl) * Fraction(7, 20) + w_bl * Fraction(2, 5)
    sigB = (1 - w_bl) * Fraction(1, 8) + w_bl * Fraction(3, 20)

    parsed_secs = []
    if not is_infeas:
        if kind == "KAEP_DF":
            check(theta_cert == 0, f"{cid} KAEP_DF must have theta_cert == 0")
        else:
            check(theta_cert > 0, f"{cid} H7_ALLOW must have theta_cert > 0")

        cfy_caps = []
        for base_ch, sig_x, sk in ((0, sigA, "secA"), (1, sigB, "secB")):
            sd = cert[sk]
            w_fy = parse_rat(sd["w_FY"])
            w_b = parse_rat(sd["w_B"])
            w_lam = parse_rat(sd["w_Lam"])
            w_j = parse_rat(sd["w_J"])
            w_om = parse_rat(sd["w_Om"])
            check(w_fy >= 0 and w_b >= 0 and w_lam >= 0 and w_j >= 0 and w_om >= 0, f"{cid} {sk} negative weight")
            check(w_fy + w_b + w_lam + w_j + w_om == 1, f"{cid} {sk} weights do not sum to 1")
            if kind == "KAEP_DF":
                check(w_om == 0, f"{cid} {sk} KAEP_DF has positive w_Om")

            lam_fy = parse_rat(sd["lam_FY"])
            k_fy = parse_rat(sd["k_FY"])
            cfy_cap = parse_rat(sd["C_FY_cap"])
            m_h = parse_rat(sd["m_h"])
            s_lam = parse_rat(sd["s_Lam"])
            m_a = parse_rat(sd["m_a"])
            beta_j = parse_rat(sd["beta_J"])
            gamma_j = parse_rat(sd["gamma_J"])
            lamk_j = parse_rat(sd["lamK_J"])
            xs_j = [parse_rat(v) for v in sd["xs_J"]]
            c_om = parse_rat(sd["c_Om"])
            _ = k_fy

            if w_fy > 0 or b_w > 0:
                check(lam_fy > 0 and cfy_cap >= 0, f"{cid} {sk} invalid FY params")
            cfy_caps.append(cfy_cap)
            if w_fy > 0:
                offset += w_fy * cfy_cap * cfy_cap
            if w_lam > 0:
                check(Fraction(0) < s_lam < Fraction(1), f"{cid} {sk} s_Lam out of (0, 1)")
            k_prefs = [Fraction(0)]
            if w_j > 0:
                check(beta_j >= 0 and gamma_j > 0, f"{cid} {sk} invalid JM1 beta/gamma")
                t_kn = hdr_q["t_knots"]
                check(len(xs_j) + 1 == len(t_kn), f"{cid} {sk} xs_J length mismatch")
                for m in range(len(xs_j)):
                    if m > 0:
                        check(xs_j[m] >= xs_j[m - 1], f"{cid} {sk} xs_J non-monotone at {m}")
                    k_prefs.append(k_prefs[-1] + (t_kn[m + 1] - t_kn[m]) * xs_j[m])
                kant_int = Fraction(0)
                exp_bnds = hdr_q["exp_t_bounds"]
                for m in range(len(xs_j) - 1):
                    # Upper bound on xs_j[m] * (e^{-t_m} - e^{-t_{m+1}}):
                    de_lo = exp_bnds[m][0] - exp_bnds[m + 1][1]
                    de_hi = exp_bnds[m][1] - exp_bnds[m + 1][0]
                    kant_int += xs_j[m] * (de_hi if xs_j[m] >= 0 else de_lo)
                xm_last = xs_j[-1]
                kant_int += xm_last * (exp_bnds[-2][1] if xm_last >= 0 else exp_bnds[-2][0])
                kant_int += exp_bnds[-1][1] / hdr_q["eps_K"]
                c1_j = (beta_j * beta_j) / 3 + lamk_j
                c2_j = (beta_j * beta_j) / (4 * gamma_j) + lamk_j
                lin_u_hi = max(c1_j * u_lo, c1_j * u_hi)
                mlam = eval_m_lambda_hi_exact(c1_j, c2_j, u_hi, chi_hi)
                offset += w_j * chi_hi * (u_hi ** 2) * (lin_u_hi + mlam + kant_int)
            if w_om > 0:
                offset += w_om * theta_cert * chi_hi * (u_hi ** 3) * Fraction(3, 8) * (c_om * c_om)

            parsed_secs.append((base_ch, abs(sig_x), w_b, m_h, w_lam, s_lam, m_a, w_j, beta_j, gamma_j, lamk_j, xs_j, k_prefs, w_om, c_om))

        if b_w == 0:
            check(Fraction(0) < mu_eff <= mu0_w, f"{cid} mu_eff invalid for b_w == 0")
        else:
            c3_hi = Fraction(1329341, 1000000)
            check(x_cap > 0 and c_cap_sq > 0 and (x_cap * mug_w) ** 2 >= (c3_hi ** 2) * c_cap_sq,
                  f"{cid} (x_cap * mug_w)^2 < c3_hi^2 * C_cap_sq")
            check(cfy_caps[0] ** 2 + cfy_caps[1] ** 2 <= c_cap_sq, f"{cid} C_FY_A^2 + C_FY_B^2 > C_cap_sq")
            check(Fraction(0) < mu_eff <= max(mu0_w - b_w * x_cap, mug_w), f"{cid} Topkis (T2) mu_eff violation")

        offset -= 4 * mu_eff * (kap_ab * (rsum["S5_lo"] + rsum["nu5_sq_eta_lo"]) + eta_ab)

    # Exact U >= U0 cubic tail dominance verification:
    U0 = hdr_q["U0_cut"]
    rt_U0_lo, rt_U0_hi = frac_sqrt_bounds(U0)
    cv_u = 2 * bst + Fraction(2, 3) * lam_S0
    cr_u = bst - nu1 + nu2 + Fraction(2, 3) * mu_S
    for lg, sg in zip(lam_gram, hdr_q["s_gram"]):
        if lg > 0:
            cv_u += lg * ((sg + 5) / 9)
            cr_u -= lg * ((sg + Fraction(1, 2) - Fraction(3) / sg) / 9)

    K0 = -c0 - a_sq * rt_U0_lo
    K1 = -c1
    K2 = a2_lo - a2_hi - bst + nu1 / 3
    ra_last = hdr_q["rho_a"][-1]
    rb_last = hdr_q["rho_b"][-1]
    for gk, lk in zip(gam_rice, hdr_q["lams_rice"]):
        if gk > 0:
            K0 += gk * ra_last
            K1 += gk * rb_last * (lk * lk) * u_hi
    st_v_max = Fraction(0)
    for em, cm in zip(eta_stein, hdr_q["c_rat"]):
        e_abs = abs(em)
        K0 += e_abs * cm
        st_v_max += e_abs
    st_r_max = Fraction(1, 4) * st_v_max
    a0_c = Fraction(1, 2) * (abs(bv) + st_v_max)
    a1_c = Fraction(1, 2) * abs(cv_u)
    b0_c = Fraction(1, 2) * st_r_max
    b1_c = Fraction(1, 2) * abs(cr_u)
    K0 += (a0_c * a0_c) / lam_S + (b0_c * b0_c) / mu_S
    K1 += (2 * a0_c * a1_c) / lam_S + (2 * b0_c * b1_c) / mu_S
    K2 += (a1_c * a1_c) / lam_S + (b1_c * b1_c) / mu_S

    if not is_infeas:
        check(rsum["kq_lo"] >= 0, f"{cid} kq_lo < 0 invalidates -kq_lo*u_lo*U tail bound")
        _, rt_u_hi = frac_sqrt_bounds(u_hi)
        four_mk = 4 * mu_eff * kap_ab
        K0 += four_mk * (rsum["psi0_hi"] + Fraction(1, 2) * rsum["Ls_hi"] * rt_u_hi * rt_U0_hi)
        K1 += four_mk * ((rsum["Ls_hi"] * rt_u_hi) / (2 * rt_U0_lo) - rsum["kq_lo"] * u_lo)

        _, rt_half_chi = frac_sqrt_bounds(Fraction(1, 2) * chi_hi)
        d1_hi = u_hi * min(Fraction(2), rt_half_chi)
        d2_hi = u_hi * min(Fraction(1), rt_half_chi)
        for (bch, s_abs, wb, mh, wlam, slam, ma, wj, bj, gj, lkj, xsj, kpr, wom, com) in parsed_secs:
            Hmax = rsum["H_max_hi"][bch] + s_abs * rsum["H_max_hi"][2]
            Amax = rsum["A_max_hi"][bch] + s_abs * rsum["A_max_hi"][2]
            Bmax = rsum["B_max_hi"][bch] + s_abs * rsum["B_max_hi"][2]
            Mhp = rsum["M_hp_hi"][bch] + s_abs * rsum["M_hp_hi"][2]
            if wb > 0:
                K1 += wb * u_hi * ((Hmax + abs(mh)) ** 2)
            if wlam > 0:
                K0 += wlam * ((d1_hi * ((Amax + abs(ma)) ** 2)) / slam + (d2_hi * (Bmax ** 2)) / (4 * (1 - slam)))
            if wj > 0:
                h0 = Fraction(1, 2) * bj * Bmax
                h1 = u_hi * ((Fraction(3, 2) + gj) * (Mhp ** 2) + max(Fraction(0), -lkj))
                min_k = min(kpr)
                tM = hdr_q["t_knots"][-1]
                dx0 = h0 + max(Fraction(0), -xsj[-1])
                epsK = hdr_q["eps_K"]
                wdel = wj * chi_hi * (u_hi ** 2)
                K0 += wdel * (tM * h0 + max(Fraction(0), -min_k) + Fraction(1, 2) * epsK * (dx0 ** 2))
                K1 += wdel * (tM * h1 + epsK * dx0 * h1)
                K2 += wdel * (Fraction(1, 2) * epsK * (h1 ** 2))
            if wom > 0:
                K1 += (wom * theta_cert * chi_hi * (u_hi ** 3)) * Fraction(3, 2) * ((Mhp + Fraction(1, 2) * abs(com)) ** 2)

    d0 = offset + K0 + K1 * U0 + K2 * (U0 ** 2) - a3 * (U0 ** 3)
    d1 = K1 + 2 * K2 * U0 - 3 * a3 * (U0 ** 2)
    d2 = K2 - 3 * a3 * U0
    d1_pos = max(Fraction(0), d1)
    D2 = max(Fraction(0), d2 + Fraction(1, 2) * d1_pos)
    tail_sup = d0 + Fraction(1, 2) * d1_pos + (4 * (D2 ** 3)) / (27 * a3 * a3)
    check(tail_sup <= Fraction(-1, 10 ** 9),
          f"{cid} U >= U0 rational tail dominance failed: tail_sup = {fmt_dec_up(tail_sup, 9)}")


# ==================== 4. EXACT H6 ALGEBRAIC & STRUCTURED-FAMILY GATES ====================
def verify_h6_algebraic_and_structured(piece_summaries: list, res: dict) -> dict:
    fact = [math.factorial(k) for k in range(10)]
    # 1. 1D Wick-junta limit 256/63 as u -> 0+:
    e_p = Fraction(1, 2) * (fact[3] - 4 * fact[2] + 4 * fact[1])
    e_p2 = Fraction(1, 4) * (fact[6] - 8 * fact[5] + 24 * fact[4] - 32 * fact[3] + 16 * fact[2])
    delta_c = e_p2 - 2 * (e_p ** 2)
    e_t2_tm2_3 = fact[5] - 6 * fact[4] + 12 * fact[3] - 8 * fact[2]
    c_sq_over_del = Fraction(1, 8) * (Fraction(e_t2_tm2_3) ** 2) / delta_c
    om_over_u = Fraction(3, 2) * e_p - Fraction(3, 4) * (e_p ** 2)
    junta_lim = c_sq_over_del / om_over_u
    check(e_p == 1 and e_p2 == 44 and delta_c == 42 and junta_lim == Fraction(256, 63),
          "1D Wick junta limit 256/63 identity failed")

    # 2. Verify C++17 junta u = 1/10^6 control brackets in result.json:
    dy_den = res["dyadic_denom"]
    check(dy_den == 1073741824, "Unexpected dyadic_denom")
    j_ctrls = res.get("junta_u1e6_controls", [])
    check(len(j_ctrls) == 2, "Expected 2 junta_u1e6_controls (0.8000 and 0.8650)")
    for jc in j_ctrls:
        t1_lo = Fraction(jc["ratio_T1_lo_num"], dy_den)
        t1_hi = Fraction(jc["ratio_T1_hi_num"], dy_den)
        t2_lo = Fraction(jc["ratio_T2_lo_num"], dy_den)
        t2_hi = Fraction(jc["ratio_T2_hi_num"], dy_den)
        r1_lo = Fraction(jc["r1_lhs_lo_num"], dy_den)
        check(Fraction(7, 2) < t1_lo <= t1_hi < Fraction(23, 5), f"Junta T1 ratio bracket failed on {jc['row_tag']}")
        check(Fraction(7, 2) < t2_lo <= t2_hi < Fraction(23, 5), f"Junta T2 ratio bracket failed on {jc['row_tag']}")
        check(r1_lo > Fraction(883, 1000), f"Junta (R1) exclusion LHS <= 0.883 on {jc['row_tag']}")

    # 3. Exact Hurwitz-Radon orthogonal systems for c = 1, 2, 4 -> proper conditional Gaussian
    #    R_c(X, Y, W) = c^{-1} sum_{m=1}^c (X^T H^{(m)} Y) conj(W_m) with E|R_c|^4 = 2 + 6/c (chi = 6/c = 6, 3, 3/2):
    H1 = [[[1]]]
    H2 = [[[1, 0], [0, 1]], [[0, -1], [1, 0]]]
    H4 = [
        [[1, 0, 0, 0], [0, 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]],
        [[0, -1, 0, 0], [1, 0, 0, 0], [0, 0, 0, -1], [0, 0, 1, 0]],
        [[0, 0, -1, 0], [0, 0, 0, 1], [1, 0, 0, 0], [0, -1, 0, 0]],
        [[0, 0, 0, -1], [0, 0, -1, 0], [0, 1, 0, 0], [1, 0, 0, 0]],
    ]
    hurwitz_chi = {}
    for c_dim, H_list in ((1, H1), (2, H2), (4, H4)):
        # Check H^{(m)T} H^{(l)} + H^{(l)T} H^{(m)} == 2 delta_{ml} I_c:
        for m in range(c_dim):
            for l in range(c_dim):
                for i in range(c_dim):
                    for j in range(c_dim):
                        val = sum(H_list[m][k][i] * H_list[l][k][j] + H_list[l][k][i] * H_list[m][k][j]
                                  for k in range(c_dim))
                        exp_v = 2 if (m == l and i == j) else 0
                        check(val == exp_v, f"Hurwitz-Radon relation failed at c={c_dim}")
        # Compute E[sigma_c(X,Y)^4] = c^{-4} sum_{m,l} E[|X^T H^{(m)} Y|^2 |X^T H^{(l)} Y|^2]
        # For X, Y ~ CN(0, I_c) independent: E[X_a conj(X_{a'}) X_c conj(X_{c'})] = delta_{aa'} delta_{cc'} + delta_{ac'} delta_{ca'}!
        e_sig4_num = 0
        for m in range(c_dim):
            for l in range(c_dim):
                for a in range(c_dim):
                    for b in range(c_dim):
                        hm_ab = H_list[m][a][b]
                        if hm_ab == 0:
                            continue
                        for ap in range(c_dim):
                            for bp in range(c_dim):
                                hm_apbp = H_list[m][ap][bp]
                                if hm_apbp == 0:
                                    continue
                                for c_i in range(c_dim):
                                    for d_i in range(c_dim):
                                        hl_cd = H_list[l][c_i][d_i]
                                        if hl_cd == 0:
                                            continue
                                        for cp in range(c_dim):
                                            for dp in range(c_dim):
                                                hl_cpdp = H_list[l][cp][dp]
                                                if hl_cpdp == 0:
                                                    continue
                                                ex = (1 if (a == ap and c_i == cp) else 0) + (1 if (a == cp and c_i == ap) else 0)
                                                ey = (1 if (b == bp and d_i == dp) else 0) + (1 if (b == dp and d_i == bp) else 0)
                                                e_sig4_num += hm_ab * hm_apbp * hl_cd * hl_cpdp * ex * ey
        e_R4 = 2 * Fraction(e_sig4_num, c_dim ** 4)
        chi_c = e_R4 - 2
        hurwitz_chi[c_dim] = chi_c
    check(hurwitz_chi[1] == 6 and hurwitz_chi[2] == 3 and hurwitz_chi[4] == Fraction(3, 2),
          f"Unexpected complex Hurwitz fourth cumulants: {hurwitz_chi}")

    # 4. Structured-family coverage tally across P03..P28 using exact reviewed constants from
    #    research/conjecture-K/STATUS.md (6.3.28, 6.3.36, 6.3.37, 6.3.39):
    thresholds = (
        ("zero_content", Fraction(0)),            # 3.24 / Hurwitz R_c / holomorphic bulk (theta = 0, strict > 0)
        ("shared_d8_6339", Fraction(257, 4932)),  # 6.3.39: Q_d + bulk, d >= 8 (Theta_8 = 257/4932 ~ 0.05211)
        ("shared_d4_6339", Fraction(175, 888)),   # 6.3.39: Q_d + bulk, d >= 4 (Theta_4 = 175/888 ~ 0.19707)
        ("shared_d3_6339", Fraction(173, 594)),   # 6.3.39: Q_d + bulk, d >= 3 (Theta_3 = 173/594 ~ 0.29125)
        ("eq_m21_6328", Fraction(77, 216)),       # 6.3.28: X P_m, m >= 21 (77/(9*24) = 77/216 ~ 0.35648)
        ("block_m23_6336", Fraction(16226, 43875)),  # 6.3.36: indep. blocks + bulk, m_i >= 23 (~ 0.36982)
        ("shared_d2_6339", Fraction(6, 11)),      # 6.3.39: Q_d + bulk, d >= 2 (Theta_2 = 6/11 ~ 0.54545)
        ("block_m12_6336", Fraction(91, 144)),    # 6.3.36: indep. blocks + bulk, m_i >= 12 (~ 0.63194)
        ("eq_m4_6328", Fraction(11, 9)),          # 6.3.28: X P_m, m >= 4 (77/63 = 11/9 ~ 1.22222)
        ("cond_gauss_6337", Fraction(5, 3)),      # 6.3.37 & 6.3.39 d=1: all cond.-Gaussian cubics (5/3 ~ 1.66667)
    )
    pure_df_pieces = []
    closed_by_family = {k: [] for k, _ in thresholds}
    global_min_th = None
    for ps in piece_summaries:
        pid = ps["piece_id"]
        mth = ps["min_theta_allow"]
        if mth is None:
            check(ps["counts_by_kind"]["H7_ALLOW"] == 0,
                  f"Piece {pid} has min_theta_allow=None with nonzero H7_ALLOW")
            pure_df_pieces.append(pid)
            for k, _ in thresholds:
                closed_by_family[k].append(pid)
        else:
            check(ps["counts_by_kind"]["H7_ALLOW"] > 0,
                  f"Piece {pid} has finite min_theta_allow with zero H7_ALLOW")
            th_q = parse_rat(mth)
            check(th_q > 0, f"Nonpositive min_theta_allow on {pid}")
            global_min_th = th_q if global_min_th is None else min(global_min_th, th_q)
            for k, bound_q in thresholds:
                if th_q >= bound_q:
                    closed_by_family[k].append(pid)

    return {
        "pure_df_pieces": pure_df_pieces,
        "closed_by_family": closed_by_family,
        "global_min_theta": global_min_th,
        "hurwitz_chi": hurwitz_chi,
    }


# ==================== 5. STREAM SERIALIZER & FULL AUDIT ENTRYPOINT ====================
def emit_stream_text(manifest: dict, spec_rows: list, all_certs: list) -> str:
    lines = []

    def wr(pair):
        return f"{pair[0]} {pair[1]}"

    def wvec(vec):
        return f"{len(vec)}" + ("" if not vec else " " + " ".join(wr(x) for x in vec))

    lines.append(f"{wr(manifest['U0_cut'])} {wr(manifest['eps_K'])}")
    lines.append(wvec(manifest["t_knots"]))
    lines.append(wvec(manifest["c_rat"]))
    lines.append(wvec(manifest["s_gram"]))
    lines.append(wvec(manifest["rho_a"]))
    lines.append(wvec(manifest["rho_b"]))
    lines.append(wvec(manifest["lams_rice"]))
    lines.append(str(len(spec_rows)))
    for r in spec_rows:
        ins = r["ints"]
        lines.append(f"{r['row_tag']} {ins['l']} {ins['beta']} {ins['bA']} {ins['bB']} {ins['nu5']}")
    lines.append(str(len(all_certs)))
    for c in all_certs:
        lines.append(
            f"{c['cert_id']} {c['piece_idx']} {c['row_tag']} {c['kind']} "
            f"{wr(c['t_a'])} {wr(c['u_lo'])} {wr(c['u_hi'])} {wr(c['chi_lo'])} {wr(c['chi_hi'])} "
            f"{wr(c['eta_AB'])} {wr(c['kappa_AB'])} {wr(c['w_blend'])} "
            f"{wr(c['mu0_w'])} {wr(c['b_w'])} {wr(c['mug_w'])} "
            f"{wr(c['x_cap'])} {wr(c['C_cap_sq'])} {wr(c['mu_eff'])} {wr(c['theta_cert'])}"
        )
        for sk in ("secA", "secB"):
            sd = c[sk]
            lines.append(
                f"  {wr(sd['w_FY'])} {wr(sd['w_B'])} {wr(sd['w_Lam'])} {wr(sd['w_J'])} {wr(sd['w_Om'])} "
                f"{wr(sd['lam_FY'])} {wr(sd['k_FY'])} {wr(sd['C_FY_cap'])} "
                f"{wr(sd['m_h'])} {wr(sd['s_Lam'])} {wr(sd['m_a'])} "
                f"{wr(sd['beta_J'])} {wr(sd['gamma_J'])} {wr(sd['lamK_J'])} "
                f"{wvec(sd['xs_J'])} {wr(sd['c_Om'])}"
            )
        lines.append(
            f"  {wr(c['c0'])} {wr(c['c1'])} {wr(c['a2_hi'])} {wr(c['a2_lo'])} {wr(c['a3'])} {wr(c['a_sq'])} "
            f"{wr(c['beta_v'])} {wr(c['beta_st'])} {wr(c['nu1'])} {wr(c['nu2'])} {wr(c['lam_S0'])} {wr(c['mu_S'])}"
        )
        lines.append(f"  {wvec(c['lam_gram'])} {wvec(c['eta_stein'])} {wvec(c['gam_rice'])}")
    return "\n".join(lines) + "\n"


def verify_all(
    spec_path=None,
    manifest_path=None,
    result_path=None,
    cpp_path=None,
    *,
    check_hashes: bool = True,
    check_sizes: bool = True,
    replay_cpp: bool = False,
    threads: int = 8,
    quiet: bool = False,
) -> dict:
    if spec_path is None:
        spec_path = os.path.join(HERE, "g80_cover_spec.json")
    if manifest_path is None:
        manifest_path = os.path.join(HERE, "certs_manifest.json")
    if result_path is None:
        result_path = os.path.join(HERE, "result.json")
    if cpp_path is None:
        cpp_path = os.path.join(HERE, "certify_g80_h67.cpp")

    # 1. File size gate (< 300 KB across code & sources dirs) & static C++ source scan:
    if check_sizes:
        for d in (HERE, SOURCES_DIR):
            if os.path.isdir(d):
                for fn in sorted(os.listdir(d)):
                    fp = os.path.join(d, fn)
                    if os.path.isfile(fp) and not fn.startswith("."):
                        sz = os.path.getsize(fp)
                        check(sz < 300_000, f"File {fp} ({sz} B) exceeds 300 KB repository limit")
    audit_cpp_source(cpp_path)

    # 2. Load JSONs & verify SHA-256 receipt binding:
    spec = load_json_exact(spec_path)
    manifest = load_json_exact(manifest_path)
    check(manifest.get("schema") == "g80_h67_certs_manifest_v1", "Invalid certs_manifest.json schema")
    man_dir = os.path.dirname(os.path.abspath(manifest_path))
    shard_names = manifest.get("shards", [])
    check(len(shard_names) >= 1, "Empty shards list in certs_manifest.json")
    shard_paths = [os.path.join(man_dir, sn) for sn in shard_names]
    all_certs = []
    for idx_s, sp in enumerate(shard_paths, start=1):
        check(os.path.isfile(sp), f"Missing certificate shard {sp}")
        sh_obj = load_json_exact(sp)
        check(sh_obj.get("schema") == "g80_h67_certs_shard_v1" and sh_obj.get("shard_idx") == idx_s,
              f"Invalid shard header in {sp}")
        all_certs.extend(sh_obj["certs"])
    check(len(all_certs) == manifest.get("total_certs"), "Manifest total_certs mismatch")

    if replay_cpp:
        with tempfile.TemporaryDirectory() as tmpd:
            bin_path = os.path.join(tmpd, "certify_g80_h67")
            stream_path = os.path.join(tmpd, "stream.txt")
            replay_res_path = os.path.join(tmpd, "result_replay.json")
            with open(stream_path, "w", encoding="utf-8") as sf:
                sf.write(emit_stream_text(manifest, spec["rows"], all_certs))
            subprocess.run(
                [
                    "c++", "-O3", "-std=c++17", "-ffp-contract=off", "-frounding-math",
                    "-Wall", "-Wextra", "-Werror", "-pthread", cpp_path, "-o", bin_path,
                ],
                check=True,
            )
            subprocess.run(
                [
                    bin_path, "--verify-stream", stream_path, replay_res_path, str(threads),
                    cpp_path, spec_path, manifest_path, *shard_paths,
                ],
                check=True,
            )
            replay_res = load_json_exact(replay_res_path)
            recorded_res = load_json_exact(result_path)
            check(replay_res == recorded_res, "Replayed C++17 result.json differs from committed result.json")
            res = recorded_res
    else:
        res = load_json_exact(result_path)

    check(res.get("schema") == "g80_h67_cpp_receipt_v1" and res.get("status") == "PASS",
          "result.json status != PASS")
    if check_hashes:
        check(res.get("cpp_source_sha256") == sha256_file(cpp_path), "cpp_source_sha256 mismatch")
        check(res.get("spec_sha256") == sha256_file(spec_path), "spec_sha256 mismatch")
        check(res.get("manifest_sha256") == sha256_file(manifest_path), "manifest_sha256 mismatch")
        exp_sh_hashes = [sha256_file(sp) for sp in shard_paths]
        check(res.get("shard_sha256") == exp_sh_hashes, "shard_sha256 list mismatch")

    worst_margin = parse_hex(res["worst_margin_hex"])
    check(worst_margin <= Fraction(-1, 10 ** 9), f"C++ worst_margin {worst_margin} > -10^-9")

    # 3. Verify Machin pi/sqrt(pi), cover spec, and Kummer + CS Rice tangents:
    _, pi_hi, rt_pi_lo, rt_pi_hi = verify_pi_and_sqrt_pi()
    rows_map, pieces_map = verify_cover_spec(spec, pi_hi, rt_pi_hi)

    u0_cut = parse_rat(manifest["U0_cut"])
    eps_k = parse_rat(manifest["eps_K"])
    check(u0_cut >= Fraction(64) and eps_k > 0, "Invalid U0_cut / eps_K")
    t_knots = [parse_rat(x) for x in manifest["t_knots"]]
    check(len(t_knots) >= 10 and t_knots[0] == 0, "Invalid t_knots")
    for i in range(len(t_knots) - 1):
        check(t_knots[i] < t_knots[i + 1], f"Non-increasing t_knots at {i}")
    exp_t_bounds = [exp_neg_rational_bounds(tk) for tk in t_knots]

    c_rat = [parse_rat(x) for x in manifest["c_rat"]]
    check(len(c_rat) >= 3 and all(c > 0 for c in c_rat), "Invalid c_rat")
    verify_stein_exp1_exact(c_rat)
    s_gram = [parse_rat(x) for x in manifest["s_gram"]]
    check(len(s_gram) >= 1 and all(sg >= Fraction(2) for sg in s_gram),
          "Coupled-Gram hypothesis violated: s_gram < 2")
    lams_rice = [parse_rat(x) for x in manifest["lams_rice"]]
    check(len(lams_rice) >= 5 and all(lk > 0 for lk in lams_rice), "Invalid lams_rice")

    x_tangs = [parse_rat(x) for x in manifest["x_tang_num_den"]]
    cs_ms = [Fraction(int(m)) for m in manifest["cs_m_tang"]]
    rho_a_q = [parse_rat(x) for x in manifest["rho_a"]]
    rho_b_q = [parse_rat(x) for x in manifest["rho_b"]]
    check(len(x_tangs) + len(cs_ms) == len(rho_a_q) == len(rho_b_q) >= 15, "Rice tangent count mismatch")
    for k, xk in enumerate(x_tangs):
        _, r_hi, rp_lo, rp_hi = kummer_rho_bounds(xk, rt_pi_lo, rt_pi_hi)
        check(rho_a_q[k] >= r_hi - rp_lo * xk, f"Kummer Rice intercept k={k} below upper bound")
        check(rho_b_q[k] >= rp_hi > 0, f"Kummer Rice slope k={k} below upper bound")
    for j, m_cs in enumerate(cs_ms):
        k = len(x_tangs) + j
        check(m_cs > 0, "Nonpositive CS m_tang")
        check(rho_a_q[k] >= Fraction(m_cs * m_cs + 1, 2 * m_cs), f"CS Rice intercept k={k} invalid")
        check(rho_b_q[k] >= Fraction(1, 2 * m_cs), f"CS Rice slope k={k} invalid")

    hdr_q = {
        "U0_cut": u0_cut, "eps_K": eps_k, "t_knots": t_knots, "exp_t_bounds": exp_t_bounds,
        "c_rat": c_rat, "s_gram": s_gram, "rho_a": rho_a_q, "rho_b": rho_b_q, "lams_rice": lams_rice,
    }

    # 4. Parse row_summaries from result.json:
    dy_den = res["dyadic_denom"]
    check(dy_den == 1073741824, "Invalid dyadic_denom in result.json")
    rsum_map = {}
    for rs in res["row_summaries"]:
        rtag = rs["row_tag"]
        check(rs.get("hp0_T1_nonzero_certified") is True, f"Row {rtag} missing hp0_T1_nonzero_certified")
        rsum_map[rtag] = {
            "S5_lo": Fraction(rs["S5_lo_num"], dy_den),
            "psi0_hi": Fraction(rs["psi0_hi_num"], dy_den),
            "Ls_hi": Fraction(rs["Ls_hi_num"], dy_den),
            "C_psi2_hi": Fraction(rs["C_psi2_hi_num"], dy_den),
            "kq_lo": Fraction(rs["kq_lo_num"], dy_den),
            "nu5_sq_eta_lo": Fraction(rs["nu5_sq_eta_lo_num"], dy_den),
            "M_hp_hi": [Fraction(v, dy_den) for v in rs["M_hp_hi_num"]],
            "H_max_hi": [Fraction(v, dy_den) for v in rs["H_max_hi_num"]],
            "A_max_hi": [Fraction(v, dy_den) for v in rs["A_max_hi_num"]],
            "B_max_hi": [Fraction(v, dy_den) for v in rs["B_max_hi_num"]],
        }
    check(set(rsum_map.keys()) == set(rows_map.keys()), "row_summaries row set mismatch with spec")

    # 5. Verify EVERY certificate + exact 2D gap-free partition on all 26 pieces P03..P28:
    certs_by_piece = {pidx: [] for pidx in pieces_map}
    seen_ids = set()
    counts_tot = {"LOW_U_DF": 0, "INFEAS_R1": 0, "KAEP_DF": 0, "H7_ALLOW": 0}
    for c in all_certs:
        cid = c["cert_id"]
        check(cid not in seen_ids, f"Duplicate cert_id {cid}")
        seen_ids.add(cid)
        pidx = c["piece_idx"]
        check(pidx in pieces_map, f"{cid} unknown piece_idx {pidx}")
        sp_p = pieces_map[pidx]
        sp_r = rows_map[sp_p["row_tag"]]
        verify_cert_exact(c, hdr_q, rsum_map[sp_p["row_tag"]], sp_p, sp_r)
        certs_by_piece[pidx].append(c)
        counts_tot[c["kind"]] += 1

    check(res.get("total_certs") == len(all_certs) and res.get("counts_by_kind") == counts_tot,
          "result.json certificate counts mismatch")

    piece_summaries = manifest.get("piece_summaries", [])
    check(len(piece_summaries) == 26, "Expected 26 piece_summaries in manifest")
    for ps in piece_summaries:
        pidx = ps["piece_idx"]
        p_certs = certs_by_piece[pidx]
        verify_piece_2d_partition_exact(pieces_map[pidx], p_certs)
        p_counts = {"LOW_U_DF": 0, "INFEAS_R1": 0, "KAEP_DF": 0, "H7_ALLOW": 0}
        min_th = None
        for c in p_certs:
            p_counts[c["kind"]] += 1
            if c["kind"] == "H7_ALLOW":
                th = parse_rat(c["theta_cert"])
                min_th = th if min_th is None else min(min_th, th)
        check(ps["counts_by_kind"] == p_counts and ps["total_certs"] == len(p_certs),
              f"piece_summaries count mismatch on {ps['piece_id']}")
        if min_th is None:
            check(ps["min_theta_allow"] is None, f"Expected None min_theta_allow on {ps['piece_id']}")
        else:
            check(parse_rat(ps["min_theta_allow"]) == min_th, f"min_theta_allow mismatch on {ps['piece_id']}")

    # 6. Verify H6 structured-family & Hurwitz proper-Gaussian gates:
    h6_report = verify_h6_algebraic_and_structured(piece_summaries, res)

    if not quiet:
        gmin = h6_report["global_min_theta"]
        gmin_s = "INF" if gmin is None else fmt_dec_dn(gmin, 4)
        cbf = h6_report["closed_by_family"]
        print("======================================================================")
        print("g80 H6 & H7 CONTINUUM COVER VERIFICATION: ALL GATES PASSED")
        print("======================================================================")
        print(f"  Covered t-domain      : [3/5, 886227/10^6] supset [3/5, sqrt(pi)/2] (26 pieces P03..P28, 23 rows)")
        print(f"  Total 2D certificates : {len(all_certs)} {counts_tot}")
        print(f"  C++17 worst margin    : {fmt_dec_up(worst_margin, 9)} (<= -10^-9)")
        print(f"  Unconditional DF      : {len(h6_report['pure_df_pieces'])}/26 pieces ({', '.join(h6_report['pure_df_pieces'])})")
        print(f"  Zero-content / Hurwitz: {len(cbf['zero_content'])}/26 pieces (theta > 0; Hurwitz chi(c=1,2,4)={h6_report['hurwitz_chi']})")
        print(f"  6.3.39 d>=8 (257/4932): {len(cbf['shared_d8_6339'])}/26 pieces")
        print(f"  6.3.39 d>=4 (175/888) : {len(cbf['shared_d4_6339'])}/26 pieces")
        print(f"  6.3.39 d>=3 (173/594) : {len(cbf['shared_d3_6339'])}/26 pieces")
        print(f"  6.3.28 m>=21 (77/216) : {len(cbf['eq_m21_6328'])}/26 pieces")
        print(f"  6.3.39 d>=2 (6/11)    : {len(cbf['shared_d2_6339'])}/26 pieces")
        print(f"  6.3.36 m>=12 (91/144) : {len(cbf['block_m12_6336'])}/26 pieces")
        print(f"  6.3.28 m>=4  (11/9)   : {len(cbf['eq_m4_6328'])}/26 pieces")
        print(f"  6.3.37 / d=1 (5/3)    : {len(cbf['cond_gauss_6337'])}/26 pieces")
        print(f"  Global min theta_allow: {gmin_s}")
    return {
        "total_certs": len(all_certs),
        "counts_by_kind": counts_tot,
        "worst_margin": worst_margin,
        "h6_report": h6_report,
    }


def main() -> None:
    ap = argparse.ArgumentParser(description="Exact Fraction verifier for g80 H6 & H7 continuum cover.")
    ap.add_argument("--replay-cpp", action="store_true", help="Recompile certify_g80_h67.cpp and replay --verify-stream")
    ap.add_argument("--threads", type=int, default=min(8, os.cpu_count() or 4))
    ap.add_argument("--quiet", action="store_true")
    args = ap.parse_args()
    verify_all(replay_cpp=args.replay_cpp, threads=args.threads, quiet=args.quiet)


if __name__ == "__main__":
    main()
