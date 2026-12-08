#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for global finite-amplitude odd + quintic H8
sector closure (Plain-2, Ret-3, Ret-9, and ALL-15-SECTOR simultaneous quadratic closure)
via the Sharp Coupled SOS Intercept Majorant on witness g80 = (1, -4/5, 341/2500)
(Refs #453, #627; builds on landed G80LC row 4.59 and SH8G row 4.62).

Agent-ID: gemini-41f5
Python 3 standard library only; executes identically under `python3 -IB` and `python3 -IB -O`.
AST-audited: zero floating-point literals/calls, zero Decimal usage, zero assert statements.
"""

import argparse
import ast
from fractions import Fraction as F
import hashlib
import json
from math import comb, factorial, isqrt
from pathlib import Path
import re
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or receipt check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


# ============================================================================
# 1. Exact Integer-Root & Rational Interval Helpers (Zero Float, Zero Decimal)
# ============================================================================

def isqrt_ceil(n: int) -> int:
    check(n >= 0, "isqrt_ceil requires n >= 0")
    if n == 0:
        return 0
    r = isqrt(n)
    return r if r * r == n else r + 1


def sqrt_frac_iv(q: F, scale_bits: int = 96) -> tuple[F, F]:
    """Outward rational bracket [lo, hi] enclosing sqrt(q) to 2^{-scale_bits}."""
    check(q >= 0, "sqrt_frac_iv requires q >= 0")
    if q == 0:
        return (F(0), F(0))
    num_scaled = q.numerator << (2 * scale_bits)
    den = q.denominator
    prod = num_scaled * den
    lo_i = isqrt(prod)
    hi_i = isqrt_ceil(prod)
    lo = F(lo_i, den << scale_bits)
    hi = F(hi_i, den << scale_bits)
    check(lo * lo <= q <= hi * hi, "sqrt_frac_iv soundness")
    return (lo, hi)


def exp_neg_frac_iv(q: F, terms_even: int = 20) -> tuple[F, F]:
    """Outward rational bracket [lo, hi] enclosing exp(-q) for rational q >= 0."""
    check(q >= 0 and terms_even >= 6 and terms_even % 2 == 0, "exp_neg_frac_iv args")
    if q == 0:
        return (F(1), F(1))
    k = 0
    y = q
    while y > F(1, 4):
        y = y / 2
        k += 1
    acc = F(1)
    term = F(1)
    lo_y = F(0)
    for n in range(1, terms_even + 1):
        term = term * y / n
        acc = acc - term if (n % 2 == 1) else acc + term
        if n == terms_even - 1:
            lo_y = acc
    hi_y = acc
    check(0 < lo_y <= hi_y <= 1, "exp_neg_frac_iv Taylor bracket invalid")
    for _ in range(k):
        lo_y = lo_y * lo_y
        hi_y = hi_y * hi_y
    return (lo_y, hi_y)


def machin_pi_iv() -> tuple[F, F]:
    """Outward rational bracket for pi = 16*arctan(1/5) - 4*arctan(1/239)."""
    def atan_inv(q: int, terms: int) -> tuple[F, F]:
        q2 = q * q
        p = q
        acc = F(0)
        for k in range(terms):
            term = F(1, (2 * k + 1) * p)
            acc = acc + term if k % 2 == 0 else acc - term
            p *= q2
        rem = F(1, (2 * terms + 1) * p)
        return (acc - rem, acc + rem)

    a5_lo, a5_hi = atan_inv(5, 22)
    a239_lo, a239_hi = atan_inv(239, 10)
    return (16 * a5_lo - 4 * a239_hi, 16 * a5_hi - 4 * a239_lo)


def dyadic_to_frac(dy: list) -> F:
    check(isinstance(dy, list) and len(dy) == 3, "dyadic must be [sign, mant, exp2]")
    sign, mant, exp2 = dy
    check(isinstance(sign, int) and isinstance(mant, int) and isinstance(exp2, int), "dyadic ints")
    check(sign in (0, 1) and mant >= 0, "dyadic sign/mant")
    if mant == 0:
        return F(0)
    val = F(mant << exp2, 1) if exp2 >= 0 else F(mant, 1 << (-exp2))
    return -val if sign == 1 else val


def iv_from_json(obj: dict) -> tuple[F, F]:
    check(isinstance(obj, dict) and "lo_dy" in obj and "hi_dy" in obj, "missing dyadic interval")
    lo = dyadic_to_frac(obj["lo_dy"])
    hi = dyadic_to_frac(obj["hi_dy"])
    check(lo <= hi, f"inverted interval: {lo} > {hi}")
    return (lo, hi)


def parse_rat_str(s: str) -> F:
    check(isinstance(s, str) and len(s) > 0, "invalid rational string")
    if "/" in s:
        parts = s.split("/")
        check(len(parts) == 2, f"malformed rational string {s!r}")
        return F(int(parts[0]), int(parts[1]))
    return F(int(s), 1)


def fmt_dec(q: F, digits: int = 5, *, upper: bool = False) -> str:
    """Outward decimal formatting: ceil when upper=True, floor when upper=False."""
    scale = 10 ** digits
    if q >= 0:
        n = (
            (q.numerator * scale + q.denominator - 1) // q.denominator
            if upper
            else (q.numerator * scale) // q.denominator
        )
        return f"+{n // scale}.{str(n % scale).zfill(digits)}"
    aq = -q
    n = (
        (aq.numerator * scale) // aq.denominator
        if upper
        else (aq.numerator * scale + aq.denominator - 1) // aq.denominator
    )
    return f"-{n // scale}.{str(n % scale).zfill(digits)}"


# ============================================================================
# 2. Gate 1: Python AST Audit & C++17 Zero-libm / FE_UPWARD Source Audit
# ============================================================================

def audit_python_source(src: str, label: str) -> None:
    tree = ast.parse(src, filename=label)
    banned_names = {"fl" + "oat", "Dec" + "imal", "com" + "plex"}
    banned_mods = {"dec" + "imal", "numpy", "scipy", "mpmath", "ctypes"}
    for node in ast.walk(tree):
        check(not isinstance(node, ast.Assert), f"{label}: assert statement forbidden")
        if isinstance(node, ast.Constant):
            check(
                isinstance(node.value, (str, bytes, int, type(None), type(...))),
                f"{label}: non-exact literal {node.value!r} forbidden",
            )
        elif isinstance(node, ast.Name):
            check(node.id not in banned_names, f"{label}: banned identifier {node.id}")
        elif isinstance(node, ast.Attribute):
            check(node.attr not in banned_names, f"{label}: banned attribute {node.attr}")
        elif isinstance(node, ast.Import):
            for alias in node.names:
                root_mod = alias.name.split(".")[0]
                check(root_mod not in banned_mods, f"{label}: banned import {alias.name}")
        elif isinstance(node, ast.ImportFrom):
            if node.module:
                root_mod = node.module.split(".")[0]
                check(root_mod not in banned_mods, f"{label}: banned from-import {node.module}")


def strip_cpp_comments_and_strings(cpp_src: str) -> str:
    pattern = re.compile(r'//.*?$|/\*.*?\*/|"(?:\\.|[^"\\])*"', re.DOTALL | re.MULTILINE)
    return pattern.sub(" ", cpp_src)


def audit_cpp_source(cpp_src: str) -> None:
    check(
        "-ffp-contract=off" in cpp_src and "-frounding-math" in cpp_src,
        "certify_h8_finite.cpp must document -ffp-contract=off -frounding-math",
    )
    cleaned = strip_cpp_comments_and_strings(cpp_src)
    check(
        "#ifdef NDEBUG" in cleaned and "#error" in cleaned,
        "certify_h8_finite.cpp must reject -DNDEBUG at compile time",
    )
    check(
        "<cmath>" not in cleaned and "<math.h>" not in cleaned,
        "certify_h8_finite.cpp must not include <cmath> or <math.h>",
    )
    check(
        "FE_UPWARD" in cleaned and "fesetround" in cleaned and "fegetround" in cleaned,
        "certify_h8_finite.cpp must enforce and verify FE_UPWARD",
    )
    check(
        cleaned.count("enforce_fe_upward()") >= 2,
        "certify_h8_finite.cpp must call enforce_fe_upward() in main and worker threads",
    )
    banned_calls = (
        "sqrt", "sqrtf", "sqrtl", "cbrt", "hypot", "exp", "exp2", "expm1",
        "log", "log2", "log10", "log1p", "sin", "cos", "tan", "asin", "acos",
        "atan", "atan2", "sinh", "cosh", "tanh", "erf", "erfc", "tgamma",
        "lgamma", "pow", "ldexp", "frexp", "fma", "nextafter",
        "strtod", "strtof", "strtold", "atof", "atoi",
    )
    for fn in banned_calls:
        pat = re.compile(rf"(?<![A-Za-z0-9_])(?:std::)?{fn}\s*\(")
        check(pat.search(cleaned) is None, f"certify_h8_finite.cpp calls banned routine '{fn}'")


# ============================================================================
# 3. Gate 2: Live Binding to Landed Lean 4, G80LC (4.59), and SH8G (4.62)
# ============================================================================

def verify_live_repo_bindings(repo_root: Path, data: dict) -> dict:
    meta = data["meta"]
    w = meta["witness"]
    check(w["name"] == "g80" and w["eps1"] == [4, 5] and w["eta"] == [341, 2500], "g80 witness mismatch")
    rk = w["ret_k_coeffs"]
    check(
        rk["c11"] == [-3, 40] and rk["c20"] == [-3, 40]
        and rk["c0_xi"] == [-9, 20] and rk["c32"] == [-7, 100],
        "retained k-defender coefficients mismatch",
    )
    check(meta["tau_max"] == 4 and meta["n_tau_slabs"] == 179, "tau grid metadata mismatch")

    pi_lo, pi_hi = machin_pi_iv()
    rec_pi = iv_from_json(meta["pi_iv"])
    check(rec_pi[0] <= pi_lo and pi_hi <= rec_pi[1], "pi_iv does not enclose Machin pi bracket")
    check(rec_pi[1] - rec_pi[0] < F(1, 10 ** 13), "pi_iv too wide")

    # 1. Live Lean 4 bindings:
    moment_lean = (repo_root / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    check("def C6 : ℚ := 4045313 / 100000" in moment_lean, "Moment.lean C6 binding missing")
    witness_cap = (repo_root / "Grothe" / "LowerAnalytic" / "WitnessCap.lean").read_text(encoding="utf-8")
    check("integral_norm_H21_lt_sqrt_pi_div_two" in witness_cap, "WitnessCap.lean theorem missing")
    buf_cap = (repo_root / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean").read_text(encoding="utf-8")
    check(
        "buffered_norm_H21_le_sqrt_pi_div_two" in buf_cap
        and "pres_sq_add_tOf_sq_le_pi_div_four" in buf_cap,
        "BufferedCubicRadius.lean theorem missing",
    )

    # 2. Live binding to landed G80LC (row 4.59) certificate.json:
    g80lc_path = (
        repo_root / "research" / "higher-degree" / "code"
        / "degree5-g80-law-caps-gemini-41f5" / "certificate.json"
    )
    g80lc_data, _ = load_json_exact(g80lc_path)
    check(
        g80lc_data["witness"]["name"] == "g80"
        and parse_rat_str(g80lc_data["witness"]["eps1"]) == F(4, 5)
        and parse_rat_str(g80lc_data["witness"]["eta"]) == F(341, 2500)
        and parse_rat_str(g80lc_data["witness"]["tau"]) == F(1000, 1403),
        "G80LC witness header mismatch",
    )
    g80lc_rows = {
        r["tag"]: r for r in g80lc_data["rows"] if r.get("in_27_cover", False)
    }

    # 3. Live binding to landed SH8G (row 4.62) result.json:
    sh8g_path = (
        repo_root / "research" / "higher-degree" / "code"
        / "sector-h8-g80-gemini-41f5" / "result.json"
    )
    sh8g_data, _ = load_json_exact(sh8g_path)
    sh8g_w = sh8g_data["meta"]["witness"]
    check(
        sh8g_w["name"] == "g80" and sh8g_w["eps1"] == [4, 5] and sh8g_w["eta"] == [341, 2500]
        and sh8g_w["ret_k_coeffs"] == rk,
        "SH8G witness / ret_k_coeffs mismatch",
    )
    sh8g_rows_21 = sh8g_data["g80_rows"][3:]
    rows = data["rows"]
    check(len(rows) == 21 and len(sh8g_rows_21) == 21, "expected 21 g80 rows (0.7400..0.8860)")

    for idx, r in enumerate(rows):
        tag = r["tag"]
        sr = sh8g_rows_21[idx]
        check(
            tag == sr["tag"] and r["t_num"] == sr["t_num"] and r["ints"] == sr["ints"],
            f"row {idx} ({tag}) does not match landed SH8G row definition",
        )
        check(
            tag in g80lc_rows and g80lc_rows[tag]["ints"] == r["ints"],
            f"row {idx} ({tag}) does not match landed G80LC row definition",
        )
        z0 = iv_from_json(r["Z0"])
        zr = iv_from_json(r["Z_ret"])
        sz0 = iv_from_json(sr["pure_cost"]["Z0"])
        szr = iv_from_json(sr["pure_cost"]["Z_ret"])
        check(z0[0] <= sz0[1] and sz0[0] <= z0[1], f"{tag}: Z0 interval disagrees with landed SH8G")
        check(zr[0] <= szr[1] and szr[0] <= zr[1], f"{tag}: Z_ret interval disagrees with landed SH8G")

    sh8g_piece_rooms = {}
    for pc in sh8g_data["g80_pieces"]:
        rt = pc["row_tag"]
        rm_lo = iv_from_json(pc["room"])[0]
        sh8g_piece_rooms[rt] = rm_lo if rt not in sh8g_piece_rooms else min(sh8g_piece_rooms[rt], rm_lo)

    return {"pi_iv": (pi_lo, pi_hi), "sh8g_piece_rooms": sh8g_piece_rooms}


# ============================================================================
# 4. Gate 3: Exact Symbolic Proofs (Six-Subspace Budgets, Sharp Coupled SOS,
#    and Large-tau Triangle Lemma)
# ============================================================================

def verify_six_subspace_and_net_budgets() -> None:
    """Exact Wick inner-product check over Q(sqrt(2), sqrt(3))[i] on C^3 = (z1, y1, y2)
    confirming six-subspace orthogonality and #65 exact net quadratic budgets."""
    ZERO_S = (F(0), F(0), F(0), F(0))
    ONE_S = (F(1), F(0), F(0), F(0))

    def s_add(x, y):
        return (x[0] + y[0], x[1] + y[1], x[2] + y[2], x[3] + y[3])

    def s_sub(x, y):
        return (x[0] - y[0], x[1] - y[1], x[2] - y[2], x[3] - y[3])

    def s_mul(x, y):
        x0, x2, x3, x6 = x
        y0, y2, y3, y6 = y
        return (
            x0 * y0 + 2 * x2 * y2 + 3 * x3 * y3 + 6 * x6 * y6,
            x0 * y2 + x2 * y0 + 3 * x3 * y6 + 3 * x6 * y3,
            x0 * y3 + 2 * x2 * y6 + x3 * y0 + 2 * x6 * y2,
            x0 * y6 + x2 * y3 + x3 * y2 + x6 * y0,
        )

    def c_add(u, v):
        return (s_add(u[0], v[0]), s_add(u[1], v[1]))

    def c_mul(u, v):
        return (
            s_sub(s_mul(u[0], v[0]), s_mul(u[1], v[1])),
            s_add(s_mul(u[0], v[1]), s_mul(u[1], v[0])),
        )

    def c_conj(u):
        return (u[0], (-u[1][0], -u[1][1], -u[1][2], -u[1][3]))

    ZERO_C = (ZERO_S, ZERO_S)
    INV_SQRT2 = ((F(0), F(1, 2), F(0), F(0)), ZERO_S)
    INV_SQRT12 = ((F(0), F(0), F(1, 6), F(0)), ZERO_S)

    def c_rat(q: F, im: F = F(0)):
        return ((q, F(0), F(0), F(0)), (im, F(0), F(0), F(0)))

    def p_add(p, q):
        out = dict(p)
        for m, v in q.items():
            nv = c_add(out.get(m, ZERO_C), v)
            if nv == ZERO_C:
                out.pop(m, None)
            else:
                out[m] = nv
        return out

    def p_scale(c, p):
        return {} if c == ZERO_C else {m: c_mul(c, v) for m, v in p.items()}

    def p_mul(p, q):
        out = {}
        for m1, v1 in p.items():
            for m2, v2 in q.items():
                m = tuple((m1[k][0] + m2[k][0], m1[k][1] + m2[k][1]) for k in range(3))
                nv = c_add(out.get(m, ZERO_C), c_mul(v1, v2))
                if nv == ZERO_C:
                    out.pop(m, None)
                else:
                    out[m] = nv
        return out

    def p_conj(p):
        return {tuple((m[k][1], m[k][0]) for k in range(3)): c_conj(v) for m, v in p.items()}

    def wick_inner(p, q):
        acc = ZERO_C
        for m, v in p_mul(p, p_conj(q)).items():
            if all(m[k][0] == m[k][1] for k in range(3)):
                w = factorial(m[0][0]) * factorial(m[1][0]) * factorial(m[2][0])
                acc = c_add(acc, c_mul(c_rat(F(w)), v))
        return acc

    ONE_P = {((0, 0), (0, 0), (0, 0)): (ONE_S, ZERO_S)}
    z1 = {((1, 0), (0, 0), (0, 0)): (ONE_S, ZERO_S)}
    zb1 = p_conj(z1)
    y1 = {((0, 0), (1, 0), (0, 0)): (ONE_S, ZERO_S)}
    yb1 = p_conj(y1)
    y2 = {((0, 0), (0, 0), (1, 0)): (ONE_S, ZERO_S)}
    yb2 = p_conj(y2)
    T_z1 = p_mul(z1, zb1)
    T_y1 = p_mul(y1, yb1)

    e11_z1 = p_add(T_z1, p_scale(c_rat(F(-1)), ONE_P))
    e20_z1 = p_scale(INV_SQRT2, p_mul(z1, z1))
    e21_z1 = p_scale(INV_SQRT2, p_mul(z1, p_add(T_z1, p_scale(c_rat(F(-2)), ONE_P))))
    e12_z1 = p_conj(e21_z1)
    e32_z1 = p_scale(
        INV_SQRT12,
        p_mul(z1, p_add(p_mul(T_z1, T_z1), p_add(p_scale(c_rat(F(-6)), T_z1), p_scale(c_rat(F(6)), ONE_P)))),
    )

    q_rem = p_add(
        p_scale(INV_SQRT2, p_mul(y1, p_add(T_y1, p_scale(c_rat(F(-2)), ONE_P)))),
        p_scale(c_rat(F(1, 3), F(1, 5)), p_mul(p_mul(y1, y1), yb2)),
    )
    Q11_y = p_add(p_add(T_y1, p_scale(c_rat(F(-1)), ONE_P)), p_scale(c_rat(F(2, 5), F(-1, 3)), p_mul(y1, yb2)))
    Q20_y = p_add(p_scale(INV_SQRT2, p_mul(y1, y1)), p_scale(c_rat(F(1, 2), F(3, 7)), p_mul(y1, y2)))

    Cq = p_add(
        p_scale(c_rat(F(-850748, 1000000)), p_mul(q_rem, e11_z1)),
        p_scale(c_rat(F(-48897, 1000000)), p_mul(p_conj(q_rem), e20_z1)),
    )
    for sub_p in (p_mul(e21_z1, Q11_y), p_mul(e12_z1, Q20_y), e32_z1):
        check(wick_inner(Cq, sub_p) == ZERO_C, "C(q) orthogonality to retained H_{3,2} subspace failed")

    p1 = F(5, 4)
    p2 = F(2500, 341)
    c11 = F(-3, 40)
    c0_xi = F(-9, 20)
    c32_k = F(-7, 100)

    norm_Q11 = wick_inner(Q11_y, Q11_y)[0][0]
    comb_11 = p_add(p_mul(z1, Q11_y), p_scale(c_rat(-c11), p_mul(e21_z1, Q11_y)))
    check(wick_inner(comb_11, comb_11)[0][0] == (1 + c11 * c11) * norm_Q11, "comb_11 L2 norm failed")
    net_k1 = (
        p1 * wick_inner(p_mul(z1, Q11_y), p_mul(z1, Q11_y))[0][0]
        - p2 * (c11 * c11) * wick_inner(p_mul(e21_z1, Q11_y), p_mul(e21_z1, Q11_y))[0][0]
    )
    check(net_k1 == F(6595, 5456) * norm_Q11 and F(6595, 5456) > 1, "exact #65 net budget 6595/5456 failed")

    comb_vis = p_add(e21_z1, p_add(p_scale(c_rat(-c0_xi), z1), p_scale(c_rat(-c32_k), e32_z1)))
    check(wick_inner(comb_vis, comb_vis)[0][0] == 1 + c0_xi * c0_xi + c32_k * c32_k, "comb_vis L2 norm failed")
    net_k3 = (
        p1 * wick_inner(e21_z1, e21_z1)[0][0]
        - (c0_xi * c0_xi) * wick_inner(z1, z1)[0][0]
        - p2 * (c32_k * c32_k) * wick_inner(e32_z1, e32_z1)[0][0]
    )
    check(net_k3 == F(137979, 136400) and F(137979, 136400) > 1, "exact #65 net budget 137979/136400 failed")


def verify_sharp_coupled_sos_and_triangle_theorem1() -> None:
    """Exact polynomial proof in Q[A, gamma, s, x] of Theorem 1:
    1. 1-Line Sharp Coupled SOS Majorant identity (clearing A*gamma*(A - gamma) > 0):
       LHS - C_A(gamma) == -((A - gamma)/(A*gamma)) * [(s - s_* x)^2 + s_*^2 s^2 (1 - x^2)] <= 0.
    2. Exact specializations at gamma = 1 (COUPLED.md eq. (1)) and A -> infinity
       (strictly sharpening PCOST Prop 5.2 from 1 - gamma/2 to gamma / (1 + gamma^2)).
    3. Large-tau triangle bound Phi_A(u, v) <= 2*sqrt(u^2 + v^2) (forall A >= 1)
       and tau >= 4 caps < 1 for Plain-2, Ret-3, and Ret-9.
    """
    # 4-variable polynomial ring Q[A, g, s, x] via dict {(eA, eg, es, ex): F}
    def mp_add(p, q):
        out = dict(p)
        for m, c in q.items():
            nc = out.get(m, F(0)) + c
            if nc == 0:
                out.pop(m, None)
            else:
                out[m] = nc
        return out

    def mp_sub(p, q):
        return mp_add(p, {m: -c for m, c in q.items()})

    def mp_mul(p, q):
        out = {}
        for m1, c1 in p.items():
            for m2, c2 in q.items():
                m = (m1[0] + m2[0], m1[1] + m2[1], m1[2] + m2[2], m1[3] + m2[3])
                nc = out.get(m, F(0)) + c1 * c2
                if nc == 0:
                    out.pop(m, None)
                else:
                    out[m] = nc
        return out

    ONE = {(0, 0, 0, 0): F(1)}
    c2 = {(0, 0, 0, 0): F(2)}
    A = {(1, 0, 0, 0): F(1)}
    g = {(0, 1, 0, 0): F(1)}
    s = {(0, 0, 1, 0): F(1)}
    x = {(0, 0, 0, 1): F(1)}

    Amg = mp_sub(A, g)                         # A - gamma
    Am1 = mp_sub(A, ONE)                       # A - 1
    gm1 = mp_sub(g, ONE)                       # gamma - 1
    sx = mp_mul(s, x)
    s2 = mp_mul(s, s)
    x2 = mp_mul(x, x)
    one_ms2 = mp_sub(ONE, s2)
    one_mx2 = mp_sub(ONE, x2)
    Ag = mp_mul(A, g)

    # Clear positive denominator D(A, g) = A * g * (A - g) > 0 (for A > 1 >= g > 0):
    # Notice:
    #   (A - g) * s_* = g * (A - 1)
    #   A * g * (A - g) * [LHS - C_A(g)]
    #     = 2*(sx - 1)*A*g*(A - g) + (1 - 2*sx + s^2)*g*(A - g)
    #       + (1 - s^2)*x^2*A*(A - g) + (1 - s^2)*(1 - x^2)*A*(A*(1 + g^2) - 2*g^2)
    #       - A^2*(1 - g)^2
    #   A * g * (A - g) * RHS
    #     = -[(A - g)*s - g*(A - 1)*x]^2 - [g*(A - 1)*s]^2 * (1 - x^2)
    inv_alpha_cleared = mp_add(
        mp_mul(mp_sub(mp_mul(c2, A), ONE), mp_mul(g, Amg)),
        mp_mul(mp_mul(A, A), mp_mul(gm1, gm1)),
    )
    lhs_cleared = mp_mul(mp_mul(c2, mp_sub(sx, ONE)), mp_mul(Ag, Amg))
    lhs_cleared = mp_add(lhs_cleared, mp_mul(mp_add(mp_sub(ONE, mp_mul(c2, sx)), s2), mp_mul(g, Amg)))
    lhs_cleared = mp_add(lhs_cleared, mp_mul(mp_mul(one_ms2, x2), mp_mul(A, Amg)))
    lhs_cleared = mp_add(lhs_cleared, mp_mul(mp_mul(one_ms2, one_mx2), inv_alpha_cleared))
    lhs_cleared = mp_sub(lhs_cleared, mp_mul(mp_mul(A, A), mp_mul(gm1, gm1)))

    term1 = mp_sub(mp_mul(Amg, s), mp_mul(mp_mul(g, Am1), x))
    term2_root = mp_mul(mp_mul(g, Am1), s)
    rhs_cleared = mp_sub(
        {},
        mp_add(mp_mul(term1, term1), mp_mul(mp_mul(term2_root, term2_root), one_mx2)),
    )
    check(lhs_cleared == rhs_cleared, "Exact 4-variable polynomial identity in Q[A, gamma, s, x] failed!")

    # Independent rational grid evaluation across all 14 COUP_A_LEVELS and 10 SOS_GAMS + gamma=1:
    a_test = (
        F(3, 2), F(11, 5), F(23, 10), F(12, 5), F(5, 2), F(51, 20), F(13, 5),
        F(53, 20), F(27, 10), F(14, 5), F(29, 10), F(3), F(7, 2), F(4), F(6),
    )
    g_test = (F(1, 10), F(1, 5), F(7, 20), F(1, 2), F(13, 20), F(4, 5), F(9, 10), F(99, 100), F(1))
    for Av in a_test:
        for gv in g_test:
            s_star = gv * (Av - 1) / (Av - gv)
            C_A = Av * (1 - gv) ** 2 / (gv * (Av - gv))
            inv_alp = 2 - F(1) / Av + C_A
            check(
                inv_alp == ((2 * Av - 1) * gv * (Av - gv) + Av * Av * (1 - gv) ** 2) / (Av * gv * (Av - gv)),
                "inv_alpha formula mismatch",
            )
            if gv == 1:
                check(C_A == 0 and F(1) / inv_alp == Av / (2 * Av - 1) and s_star == 1, "COUPLED.md eq. (1) limit")
            for sv in (F(0), F(1, 3), F(3, 4), F(1)):
                for xv in (F(-1), F(-2, 5), F(0), F(3, 7), F(1)):
                    lhs_v = (
                        2 * (sv * xv - 1)
                        + (1 - 2 * sv * xv + sv * sv) / Av
                        + (1 - sv * sv) * xv * xv / gv
                        + inv_alp * (1 - sv * sv) * (1 - xv * xv)
                        - C_A
                    )
                    rhs_v = -((Av - gv) / (Av * gv)) * ((sv - s_star * xv) ** 2 + (s_star * sv) ** 2 * (1 - xv * xv))
                    check(lhs_v == rhs_v and rhs_v <= 0, "Sharp Coupled SOS grid evaluation failed")

    # A -> infinity exact 1-line SOS identity and strict improvement over PCOST Prop 5.2:
    for gv in g_test:
        C_inf = (1 - gv) ** 2 / gv
        alp_inf = gv / (1 + gv * gv)
        if gv < 1:
            check(alp_inf < 1 - gv / 2, f"gamma/(1+gamma^2) < 1 - gamma/2 failed at gamma={gv}")
        check((1 - gv / 2) - alp_inf == (1 - gv) * (gv * gv - gv + 2) / (2 * (1 + gv * gv)), "PCOST sharpening identity")
        for sv in (F(0), F(2, 5), F(1)):
            for xv in (F(-1), F(-1, 4), F(1, 2), F(1)):
                lhs_inf = (
                    2 * (sv * xv - 1)
                    + (1 - sv * sv) * xv * xv / gv
                    + ((1 + gv * gv) / gv) * (1 - sv * sv) * (1 - xv * xv)
                    - C_inf
                )
                rhs_inf = -(F(1) / gv) * ((sv - gv * xv) ** 2 + (gv * sv) ** 2 * (1 - xv * xv))
                check(lhs_inf == rhs_inf and rhs_inf <= 0, "A=inf Sharp SOS identity failed")

    # Exact alpha = 0 coupled SOS identity in Q[A, beta, s, x] (clearing A * beta > 0, reusing variable g as beta):
    #   2(1 - 1/A)sx - 2 + (1 + s^2)/A + (1 - s^2)x^2/beta + (1 - 1/beta)(1 - s^2) + (1 - 1/A)(1 - x^2)
    #     == -(1 - 1/A)(s - x)^2 - (1 - s^2)(1 - x^2)/beta <= 0,
    # which by AM-GM proves Phi_A(u, v) <= beta*v^2 for all |u| <= U, v in R iff U^2 <= (1 - 1/beta)(1 - 1/A).
    b_var = g
    b_m1 = mp_sub(b_var, ONE)
    Ab = mp_mul(A, b_var)
    lhs_a0 = mp_mul(mp_mul(c2, Am1), mp_mul(b_var, sx))
    lhs_a0 = mp_sub(lhs_a0, mp_mul(c2, Ab))
    lhs_a0 = mp_add(lhs_a0, mp_mul(mp_add(ONE, s2), b_var))
    lhs_a0 = mp_add(lhs_a0, mp_mul(mp_mul(one_ms2, x2), A))
    lhs_a0 = mp_add(lhs_a0, mp_mul(mp_mul(b_m1, A), one_ms2))
    lhs_a0 = mp_add(lhs_a0, mp_mul(mp_mul(Am1, b_var), one_mx2))
    smx = mp_sub(s, x)
    rhs_a0 = mp_sub(
        {},
        mp_add(mp_mul(mp_mul(Am1, b_var), mp_mul(smx, smx)), mp_mul(A, mp_mul(one_ms2, one_mx2))),
    )
    check(lhs_a0 == rhs_a0, "Exact alpha=0 coupled SOS polynomial identity in Q[A, beta, s, x] failed!")

    # Large-tau triangle cap Lemma: for A >= 1, 2(sx - 1) + (1 - 2sx + s^2)/A <= -(1 - s^2) <= 0
    for Av in (F(1), F(11, 5), F(6)):
        for sv in (F(0), F(1, 2), F(1)):
            for xv in (F(-1), F(0), F(1)):
                rem = 2 * (sv * xv - 1) + (1 - 2 * sv * xv + sv * sv) / Av
                check(rem <= -(1 - sv * sv) <= 0, "Triangle lemma base remainder > 0")

    # Exact tau >= 4 large-amplitude caps < 1 for Plain-2, Ret-3, and Ret-9:
    e1 = F(4, 5)
    eta = F(341, 2500)
    c11 = F(-3, 40)
    c0_xi = F(-9, 20)
    c32_k = F(-7, 100)
    inv_k1 = F(5456, 6595)
    inv_k3 = F(136400, 137979)
    L2_2p = 2 * e1
    L2_3 = 2 * (1 + c11 * c11) * inv_k1 + (1 + c0_xi * c0_xi + c32_k * c32_k) * inv_k3
    L2_9 = L2_3 + 6 * eta
    check(L2_2p == F(8, 5) < 4 and L2_3 < 3 and L2_9 < F(37, 10) < 4, "L2 trace bounds >= 4")
    check(sqrt_frac_iv(L2_9)[1] / 2 < F(97, 100) < 1, "tau >= 4 Ret-9 triangle cap >= 0.97")


# ============================================================================
# 5. Gate 4: Exact Fraction Sturm (240 Rungs) & 2D Bernstein (2,457 Rungs) Audit
# ============================================================================

def _poly_trim(p: list[F]) -> list[F]:
    out = list(p)
    while len(out) > 1 and out[-1] == 0:
        out.pop()
    return out


def _poly_deriv(p: list[F]) -> list[F]:
    if len(p) <= 1:
        return [F(0)]
    return _poly_trim([p[i] * i for i in range(1, len(p))])


def _poly_rem(a: list[F], b: list[F]) -> list[F]:
    a = _poly_trim(a)
    b = _poly_trim(b)
    db = len(b) - 1
    while len(a) - 1 >= db and not (len(a) == 1 and a[0] == 0):
        c = a[-1] / b[-1]
        shift = len(a) - 1 - db
        for i in range(db + 1):
            a[shift + i] -= c * b[i]
        a = _poly_trim(a)
    return a


def _poly_shift(p: list[F], s0: F) -> list[F]:
    deg = len(p) - 1
    q = [F(0)] * (deg + 1)
    for k in range(deg + 1):
        if p[k] == 0:
            continue
        for j in range(k + 1):
            q[j] += p[k] * comb(k, j) * (s0 ** (k - j))
    return _poly_trim(q)


def _sturm_no_pos_roots(p: list[F]) -> bool:
    p = _poly_trim(p)
    if p[0] <= 0 or p[-1] <= 0:
        return False
    chain = [p, _poly_deriv(p)]
    while len(chain[-1]) > 1:
        r = _poly_rem(chain[-2], chain[-1])
        if len(r) == 1 and r[0] == 0:
            return False
        chain.append([-c for c in r])

    def sign_changes(vals: list[F]) -> int:
        nz = [1 if v > 0 else -1 for v in vals if v != 0]
        return sum(1 for i in range(len(nz) - 1) if nz[i] * nz[i + 1] < 0)

    return (sign_changes([q[0] for q in chain]) - sign_changes([q[-1] for q in chain])) == 0


def verify_inf_rung_sturm(beta: F, alpha: F, u_cap: F) -> bool:
    """Exact Fraction Sturm verification of PCOST Prop 5.1(3):
    Phi(u, v) <= alpha*u^2 + beta*v^2 for all |u| <= u_cap, v in R."""
    if beta < 1 or alpha < 0 or alpha >= F(1, 2) or u_cap < 0:
        return False
    if u_cap == 0:
        return True
    if alpha == 0:
        return u_cap < 1 and beta * (1 - u_cap * u_cap) >= 1
    if u_cap > 1 and (u_cap > 2 or alpha * u_cap * u_cap - 2 * u_cap + 2 < 0):
        return False
    s0 = max(F(1), u_cap)
    quartic = [beta * u_cap * u_cap, F(0), 2 - beta - (beta - alpha) * u_cap * u_cap, F(-2), beta]
    return _sturm_no_pos_roots(_poly_shift(quartic, s0))


_M4_BERN = [[F(comb(k, i), comb(4, i)) if k >= i else F(0) for i in range(5)] for k in range(5)]


def _mono_to_bern2d_int(c_mat: list[list[F]]) -> list[list[int]]:
    """Convert 5x5 rational monomial matrix to exact positive-scaled integer Bernstein matrix.
    Since lcm(C(4,0)..C(4,4)) = 12, multiplying by 144 * lcm(denominators) > 0 yields exact
    Python ints with identical signs to the rational Bernstein control points."""
    tmp = [[sum(_M4_BERN[k][i] * c_mat[i][j] for i in range(5)) for j in range(5)] for k in range(5)]
    b_frac = [[sum(tmp[k][j] * _M4_BERN[l][j] for j in range(5)) for l in range(5)] for k in range(5)]
    scale = 1
    for i in range(5):
        for j in range(5):
            d = b_frac[i][j].denominator
            if scale % d != 0:
                g = scale
                a_g, b_g = scale, d
                while b_g:
                    a_g, b_g = b_g, a_g % b_g
                scale = (g // a_g) * d
    return [[int(b_frac[i][j].numerator * (scale // b_frac[i][j].denominator)) for j in range(5)] for i in range(5)]


def _split_1d_deg4_int(b: list[int]) -> tuple[list[int], list[int]]:
    """Exact 16x-scaled integer de Casteljau midpoint split on [0, 1] -> [0, 1/2], [1/2, 1]."""
    b0, b1, b2, b3, b4 = b
    c10 = b0 + b1
    c11 = b1 + b2
    c12 = b2 + b3
    c13 = b3 + b4
    c20 = c10 + c11
    c21 = c11 + c12
    c22 = c12 + c13
    c30 = c20 + c21
    c31 = c21 + c22
    c40 = c30 + c31
    return (
        [b0 << 4, c10 << 3, c20 << 2, c30 << 1, c40],
        [c40, c31 << 1, c22 << 2, c13 << 3, b4 << 4],
    )


def _split_p(b_mat: list[list[int]]) -> tuple[list[list[int]], list[list[int]]]:
    left = [[0] * 5 for _ in range(5)]
    right = [[0] * 5 for _ in range(5)]
    for j in range(5):
        cl, cr = _split_1d_deg4_int([b_mat[i][j] for i in range(5)])
        for i in range(5):
            left[i][j] = cl[i]
            right[i][j] = cr[i]
    return (left, right)


def _split_q(b_mat: list[list[int]]) -> tuple[list[list[int]], list[list[int]]]:
    left = []
    right = []
    for i in range(5):
        rl, rr = _split_1d_deg4_int(b_mat[i])
        left.append(rl)
        right.append(rr)
    return (left, right)


def _b_max(b_mat: list[list[int]]) -> int:
    return max(max(row) for row in b_mat)


def _b_min(b_mat: list[list[int]]) -> int:
    return min(min(row) for row in b_mat)


def _outer_add(c_mat: list[list[F]], coef: F, px: list[F], qy: list[F]) -> None:
    if coef == 0:
        return
    for i, a in enumerate(px):
        if a == 0:
            continue
        ca = coef * a
        for j, b in enumerate(qy):
            if b != 0:
                c_mat[i][j] += ca * b


def verify_coupled_rung_bernstein(A: F, beta: F, alpha: F, u_cap: F, max_boxes: int = 800) -> tuple[bool, int]:
    """Exact Fraction 2D biquartic Weierstrass-Bernstein verifier for Theorem 1(ii):
    Phi_A(u, v) <= alpha*u^2 + beta*v^2 for all |u| <= u_cap, v in R.

    Under s = (1 - p^2)/(1 + p^2) in [0, 1], x = (1 - q^2)/(1 + q^2) in [0, 1] for (p, q) in [0, 1]^2
    (with x < 0 dominated by |x| since 2*(1 - 1/A)*s*x <= 2*(1 - 1/A)*s*|x| for A > 1, s >= 0),
    multiplying by (1 + p^2)^2 * (1 + q^2)^2 > 0 yields exact bidegree-(4, 4) polynomials
    B_int(p, q), B_bd(p, q), B_cap(p, q) certified <= 0 on [0, 1]^2 via de Casteljau subdivision.
    """
    a_lim = A / (2 * A - 1)
    if A <= 1 or beta < 1 or alpha < 0 or alpha >= a_lim or u_cap < 0:
        return (False, 0)
    if u_cap == 0:
        return (True, 1)

    if alpha == 0:
        return (u_cap * u_cap <= (1 - F(1) / beta) * (1 - F(1) / A), 1)

    p2 = [F(1), F(0), F(2), F(0), F(1)]
    p_s = [F(1), F(0), F(0), F(0), F(-1)]
    p_s2 = [F(1), F(0), F(-2), F(0), F(1)]
    p_1ms2 = [F(0), F(0), F(4), F(0), F(0)]
    p_sq = [F(0), F(2), F(0), F(2), F(0)]

    c_base = [[F(0)] * 5 for _ in range(5)]
    _outer_add(c_base, 2 * (1 - F(1) / A), p_s, p_s)
    _outer_add(c_base, -2 + F(1) / A, p2, p2)
    _outer_add(c_base, F(1) / A, p_s2, p2)
    _outer_add(c_base, F(1) / beta, p_1ms2, p_s2)

    c_bd = [row[:] for row in c_base]
    _outer_add(c_bd, 2 * u_cap, p_sq, p_sq)
    _outer_add(c_bd, -alpha * u_cap * u_cap, p2, p2)
    b_bd = _mono_to_bern2d_int(c_bd)

    c_int = [row[:] for row in c_base]
    _outer_add(c_int, F(1) / alpha, p_1ms2, p_1ms2)
    b_int = _mono_to_bern2d_int(c_int)

    c_cap = [[F(0)] * 5 for _ in range(5)]
    _outer_add(c_cap, F(1), p_1ms2, p_1ms2)
    _outer_add(c_cap, -(alpha * u_cap) ** 2, p2, p2)
    b_cap = _mono_to_bern2d_int(c_cap)

    stack = [(b_int, b_bd, b_cap, 0)]
    n_boxes = 0
    while stack:
        bi, bd, bc, depth = stack.pop()
        n_boxes += 1
        if n_boxes > max_boxes:
            return (False, n_boxes)
        if _b_max(bi) <= 0:
            continue
        if _b_min(bc) >= 0 and _b_max(bd) <= 0:
            continue
        if depth >= 24:
            return (False, n_boxes)
        if depth % 2 == 0:
            il, ir = _split_p(bi)
            dl, dr = _split_p(bd)
            cl, cr = _split_p(bc)
        else:
            il, ir = _split_q(bi)
            dl, dr = _split_q(bd)
            cl, cr = _split_q(bc)
        stack.append((il, dl, cl, depth + 1))
        stack.append((ir, dr, cr, depth + 1))
    return (True, n_boxes)


def verify_all_ladders(data: dict) -> dict:
    inf_lads = data["inf_ladders"]
    coup_lads = data["coup_ladders"]
    check(len(inf_lads) == 12, f"expected 12 A=inf Sturm ladders, got {len(inf_lads)}")
    check(len(coup_lads) == 126, f"expected 126 finite-A Bernstein ladders, got {len(coup_lads)}")

    n_inf_rungs = 0
    for lad in inf_lads:
        beta = F(lad["beta"][0], lad["beta"][1])
        check(beta >= 1, f"A=inf ladder beta={beta} < 1")
        rungs = lad["rungs"]
        check(len(rungs) == 20, "expected 20 rungs per A=inf ladder")
        prev_a = F(-1)
        prev_u = F(-1)
        for an, ad, un, ud in rungs:
            alp = F(an, ad)
            uc = F(un, ud)
            check(alp > prev_a and uc >= prev_u, f"non-monotone A=inf rung at beta={beta}")
            check(verify_inf_rung_sturm(beta, alp, uc), f"Sturm verification failed at beta={beta}, alpha={alp}, U={uc}")
            prev_a, prev_u = alp, uc
            n_inf_rungs += 1

    expected_A = {
        F(11, 5), F(23, 10), F(12, 5), F(5, 2), F(51, 20), F(13, 5), F(53, 20),
        F(27, 10), F(14, 5), F(29, 10), F(3), F(7, 2), F(4), F(6),
    }
    seen_A = set()
    n_coup_rungs = 0
    max_bern_boxes = 0
    for lad in coup_lads:
        A = F(lad["A"][0], lad["A"][1])
        beta = F(lad["beta"][0], lad["beta"][1])
        seen_A.add(A)
        rungs = lad["rungs"]
        check(len(rungs) >= 10, f"too few rungs on coupled ladder A={A}, beta={beta}")
        prev_a = F(-1)
        prev_u = F(-1)
        for an, ad, un, ud in rungs:
            alp = F(an, ad)
            uc = F(un, ud)
            check(alp > prev_a and uc >= prev_u, f"non-monotone coupled rung at A={A}, beta={beta}")
            ok, nb = verify_coupled_rung_bernstein(A, beta, alp, uc)
            check(ok, f"2D Bernstein verification failed at A={A}, beta={beta}, alpha={alp}, U={uc}")
            if nb > max_bern_boxes:
                max_bern_boxes = nb
            prev_a, prev_u = alp, uc
            n_coup_rungs += 1

    check(seen_A == expected_A, f"coupled A-levels mismatch: {seen_A} != {expected_A}")
    return {"n_inf_rungs": n_inf_rungs, "n_coup_rungs": n_coup_rungs, "max_bern_boxes": max_bern_boxes}


# ============================================================================
# 6. Gate 5 & Gate 6: Pure-Fraction Z0/Z_ret Rescue Proof, Independent r_*>=9
#    Fubini Tail Proof, and All-21-Row Theorem 2 & Theorem 3 Verification
# ============================================================================

def _floor_dy48(q: F) -> F:
    s = 1 << 48
    return F((q.numerator * s) // q.denominator, s)


def _ceil_dy48(q: F) -> F:
    s = 1 << 48
    return F((q.numerator * s + q.denominator - 1) // q.denominator, s)


def verify_Z_rescue_pure_fraction(ints: list[int], tag: str) -> None:
    """Pure zero-float Fraction monotone Riemann proof on rescued rows 0.8000 & 0.8100
    that Z_0 > 1 while retained-defender Z_ret(-3/40) < 1 (independent of C++)."""
    s2_lo, s2_hi = sqrt_frac_iv(F(2), 56)
    s3_lo, s3_hi = sqrt_frac_iv(F(3), 56)
    l = F(ints[0], 1000000)
    beta = F(ints[1], 1000000)
    nu5 = F(ints[4], 1000000)
    c0_lo = _floor_dy48(l - 2 * beta + s3_lo * nu5)
    c0_hi = _ceil_dy48(l - 2 * beta + s3_hi * nu5)
    c1_lo = _floor_dy48(beta - s3_hi * nu5)
    c1_hi = _ceil_dy48(beta - s3_lo * nu5)
    c2_lo = _floor_dy48(nu5 / (2 * s3_hi))
    c2_hi = _ceil_dy48(nu5 / (2 * s3_lo))
    check(c0_lo > 0 and c1_lo > 0 and c2_lo > 0, f"{tag}: g(T) positivity failed")

    k_lo = _floor_dy48(F(3, 40) / s2_hi)
    k_hi = _ceil_dy48(F(3, 40) / s2_lo)

    n_panels = 2400
    r_max = F(6)
    h = r_max / n_panels
    acc0_lo = F(0)
    accr_hi = F(0)
    exp_ta_lo, exp_ta_hi = (F(1), F(1))
    for i in range(n_panels):
        ra = i * h
        rb = (i + 1) * h
        ta = ra * ra
        tb = rb * rb
        # Incremental exact alternating Taylor bracket on delta = tb - ta <= 3/100 < 1:
        delta = tb - ta
        d2 = delta * delta
        d3 = d2 * delta
        d4 = d2 * d2
        step_lo = 1 - delta + d2 / 2 - d3 / 6
        step_hi = step_lo + d4 / 24
        exp_tb_lo = _floor_dy48(exp_ta_lo * step_lo)
        exp_tb_hi = _ceil_dy48(exp_ta_hi * step_hi)

        g_tb_hi = c0_hi + c1_hi * tb + c2_hi * tb * tb
        g_ta_lo = c0_lo + c1_lo * ta + c2_lo * ta * ta
        acc0_lo += _floor_dy48(h * (ta * exp_tb_lo / g_tb_hi))

        f_hi = 1 + k_hi * (tb - 2) if tb >= 2 else 1 + k_lo * (tb - 2)
        accr_hi += _ceil_dy48(h * (tb * exp_ta_hi * f_hi * f_hi / g_ta_lo))
        exp_ta_lo, exp_ta_hi = exp_tb_lo, exp_tb_hi

    _, exp36_hi = exp_neg_frac_iv(F(36), 18)
    g36_lo = c0_lo + c1_lo * F(36) + c2_lo * F(1296)
    tailr_hi = _ceil_dy48(F(50766) * exp36_hi / g36_lo)

    z0_lo = F(4, 5) * (2 * acc0_lo)
    zret_hi = (2 * accr_hi + tailr_hi) / F(6595, 5456)
    check(z0_lo > 1, f"{tag}: pure-Fraction Z0 > 1 proof failed ({fmt_dec(z0_lo, 6)})")
    check(zret_hi < 1, f"{tag}: pure-Fraction Z_ret < 1 rescue proof failed ({fmt_dec(zret_hi, 6, upper=True)})")


def verify_rows_and_tails(data: dict, pi_iv: tuple[F, F], sh8g_piece_rooms: dict) -> dict:
    pi_lo, pi_hi = pi_iv
    sp_lo = sqrt_frac_iv(pi_lo, 80)[0]
    sp_hi = sqrt_frac_iv(pi_hi, 80)[1]
    s2_lo, s2_hi = sqrt_frac_iv(F(2), 80)
    s3_lo, s3_hi = sqrt_frac_iv(F(3), 80)
    s10_lo, _ = sqrt_frac_iv(F(10), 80)
    _, exp1875_hi = exp_neg_frac_iv(F(75, 4), 22)

    e1 = F(4, 5)
    eta = F(341, 2500)
    p2 = F(2500, 341)
    c11 = F(-3, 40)
    c0_xi = F(-9, 20)
    c32_k = F(-7, 100)
    inv_k1 = F(5456, 6595)
    inv_k3 = F(136400, 137979)
    L2_2p = 2 * e1
    L2_3 = 2 * (1 + c11 * c11) * inv_k1 + (1 + c0_xi * c0_xi + c32_k * c32_k) * inv_k3
    L2_9 = L2_3 + 6 * eta
    L2_6 = 6 * eta

    T1 = F(25)
    P2p_25 = 2 * e1 * T1
    P3_25 = (
        (4 * inv_k1 + 3 * c0_xi * c0_xi * inv_k3) * T1
        + (2 * c11 * c11 * inv_k1 + F(3, 2) * inv_k3) * (T1 ** 3)
        + (F(1, 4) * c32_k * c32_k * inv_k3) * (T1 ** 5)
    )
    P9_25 = P3_25 + eta * (1 + 2 * (T1 ** 2) + F(5, 12) * (T1 ** 4))
    P6_25 = eta * (2 * T1 + F(7, 6) * (T1 ** 3) + F(1, 12) * (T1 ** 5))

    max_ret9_upper = F(0)
    max_ret3_upper = F(0)
    max_plain2_82 = F(0)
    max_all15_84 = F(0)
    min_mu5_84 = None

    for r in data["rows"]:
        tag = r["tag"]
        t_num = r["t_num"]
        L6, B6, bA6, bB6, nu6 = r["ints"]
        l = F(L6, 1000000)
        beta = F(B6, 1000000)
        bA = F(bA6, 1000000)
        bB = F(bB6, 1000000)
        nu5 = F(nu6, 1000000)

        # 1. Exact positivity premises (PCOST (1.1)):
        alp = -bA
        gamB_lo = (-bB) / s2_hi
        gamB_hi = (-bB) / s2_lo
        a0 = 1 - alp
        a2_lo, a2_hi = alp + gamB_lo, alp + gamB_hi
        d2_lo, d2_hi = alp - gamB_hi, alp - gamB_lo
        c0_lo, c0_hi = l - 2 * beta + s3_lo * nu5, l - 2 * beta + s3_hi * nu5
        c1_lo, c1_hi = beta - s3_hi * nu5, beta - s3_lo * nu5
        c2_lo, c2_hi = nu5 / (2 * s3_hi), nu5 / (2 * s3_lo)
        check(
            alp > 0 and gamB_lo > 0 and a0 > F(17, 20) and d2_lo > F(3, 200)
            and c0_lo > F(2, 5) and c1_lo > F(1, 25) and c2_lo > 0
            and 3 * a0 * c1_lo - a2_hi * c0_hi > F(1, 20),
            f"{tag}: positivity premises (1.1) failed",
        )

        # 2. Pure-Fraction Z0 > 1 & Z_ret < 1 rescue check on 0.8000 and 0.8100:
        if t_num in (8000, 8100):
            verify_Z_rescue_pure_fraction(r["ints"], tag)

        # 3. Independent Fraction r_* >= 9 Fubini tail recomputation:
        g81_lo = c0_lo + F(81) * c1_lo + F(6561) * c2_lo
        g81_hi = c0_hi + F(81) * c1_hi + F(6561) * c2_hi
        s_max_lo = F(9) * g81_lo / (a0 + F(81) * a2_hi)
        s_max_hi = F(9) * g81_hi / (a0 + F(81) * a2_lo)
        g25_lo = c0_lo + F(25) * c1_lo + F(625) * c2_lo
        g25_hi = c0_hi + F(25) * c1_hi + F(625) * c2_hi
        psit5_hi = F(5) * g25_hi / (a0 + F(25) * d2_lo)
        check(F(3, 4) * s_max_lo > psit5_hi, f"{tag}: psit(5) < 3/4 psi(9) failed")

        M_in_lo = a0 * (s_max_lo - psit5_hi)
        lb_out_lo = min(F(1, 4) * s_max_lo * a0, F(5, 4) * g25_lo, s_max_lo * a0 / sqrt_frac_iv(F(10), 80)[1])
        ky_lo = g25_lo * (1 - (8 * gamB_hi) / (3 * a2_lo))
        kx_lo = -F(5, 3) * c0_hi + F(2, 15) * c1_lo * T1 + F(29, 15) * c2_lo * F(625)
        check(M_in_lo > 4 and lb_out_lo > 2 and ky_lo > F(1, 5) and kx_lo > F(1, 5) and s10_lo > 3, f"{tag}: tail floors")

        outer_ker_hi = (exp1875_hi / pi_lo) * (
            (4 * pi_hi) / lb_out_lo + (4 * sp_hi) / ky_lo + (4 + 4 * pi_hi) / kx_lo
        )
        tr9_hi_frac = L2_9 / M_in_lo + P9_25 * outer_ker_hi
        tr6_hi_frac = L2_6 / M_in_lo + P6_25 * outer_ker_hi
        check(tr9_hi_frac < F(85, 100) and 6 * tr6_hi_frac < F(85, 100), f"{tag}: Fraction r_*>=9 tail >= 0.85")

        s_tail_lo = dyadic_to_frac(r["s_tail_lo_dy"])
        t2p_hi = dyadic_to_frac(r["tail_2p_hi_dy"])
        t3_hi = dyadic_to_frac(r["tail_3_hi_dy"])
        t9_hi = dyadic_to_frac(r["tail_9_hi_dy"])
        t6_hi = dyadic_to_frac(r["tail_6_hi_dy"])
        check(s_tail_lo <= s_max_hi, f"{tag}: s_tail_lo exceeds exact s_max_hi")
        check(0 < t2p_hi < t3_hi < t9_hi < F(85, 100) and 0 < 6 * t6_hi < F(85, 100), f"{tag}: tail ordering/cap")
        check(t9_hi >= tr9_hi_frac and t9_hi - tr9_hi_frac < F(1, 10 ** 9), f"{tag}: C++ vs Fraction tail_9 discrepancy")
        check(t6_hi >= tr6_hi_frac and t6_hi - tr6_hi_frac < F(1, 10 ** 9), f"{tag}: C++ vs Fraction tail_6 discrepancy")

        # 4. Z0 vs Z_ret & Theorem 2 / Theorem 3 row checks:
        z0 = iv_from_json(r["Z0"])
        zr = iv_from_json(r["Z_ret"])
        check(zr[1] < z0[0], f"{tag}: Z_ret < Z0 failed")
        if t_num <= 8100:
            check(z0[0] > 1, f"{tag}: expected plain Z0 > 1")
        else:
            check(z0[1] < 1, f"{tag}: expected plain Z0 < 1")
        if t_num <= 7900:
            check(zr[0] > 1, f"{tag}: expected Z_ret > 1 on <= 0.7900")
        else:
            check(zr[1] < 1, f"{tag}: expected Z_ret < 1 on >= 0.8000")

        p2_k = dyadic_to_frac(r["plain2_kappa_hi_dy"])
        p2_e = dyadic_to_frac(r["plain2_emax_hi_dy"])
        p2_s0 = dyadic_to_frac(r["plain2_s_zero_hi_dy"])

        r3_k = dyadic_to_frac(r["ret3_kappa_hi_dy"])
        r3_e = dyadic_to_frac(r["ret3_emax_hi_dy"])
        r3_s0 = dyadic_to_frac(r["ret3_s_zero_hi_dy"])

        r9_k = dyadic_to_frac(r["ret9_kappa_hi_dy"])
        r9_e = dyadic_to_frac(r["ret9_emax_hi_dy"])
        r9_s0 = dyadic_to_frac(r["ret9_s_zero_hi_dy"])

        check(p2_k >= z0[0], f"{tag}: plain2_kappa_hi below Z0.lo")
        check(r3_k >= zr[0] and r9_k >= zr[0], f"{tag}: ret3/ret9 below Z_ret.lo")
        check(r["n_slabs"] >= 100 and 0 <= r["n_binned_slabs"] <= r["n_slabs"], f"{tag}: slab counts invalid")

        # Plain-2 baseline:
        if t_num >= 8200:
            check(p2_k < 1 and p2_e == 0 and p2_s0 == 0, f"{tag}: Plain-2 failed < 1 closure")
            if p2_k > max_plain2_82:
                max_plain2_82 = p2_k
        else:
            check(p2_k >= 1 and p2_e > 0 and 0 < p2_s0 < s_tail_lo, f"{tag}: Plain-2 E_max profile invalid")

        # Theorem 2: Ret-3 & Ret-9 global finite-amplitude closure on all 17 rows 0.8000..0.8860,
        # plus certified E_max^{ret}(s) profiles on 0.7400..0.7900:
        if t_num >= 8000:
            check(
                r3_k < 1 and r9_k < 1 and r3_e == 0 and r9_e == 0 and r3_s0 == 0 and r9_s0 == 0,
                f"{tag}: Theorem 2 Ret-3/Ret-9 global < 1 closure failed",
            )
            if r3_k > max_ret3_upper:
                max_ret3_upper = r3_k
            if r9_k > max_ret9_upper:
                max_ret9_upper = r9_k
        else:
            check(
                r3_k >= 1 and r9_k >= 1 and 0 < r3_e <= r9_e
                and 0 < r3_s0 < s_tail_lo and 0 < r9_s0 < s_tail_lo,
                f"{tag}: Theorem 2 lower-row E_max^ret profile invalid",
            )
            check(r3_e < p2_e, f"{tag}: retained odd defenders failed to strictly reduce E_max vs Plain-2")
            if tag == "0.7900":
                rm_p09 = sh8g_piece_rooms["0.7900"]
                check(
                    r3_e < F(1, 10000) and r3_e < F(1, 20) * rm_p09 and r9_e < rm_p09,
                    "0.7900 E_max^ret room budget failed",
                )
            elif tag == "0.7800":
                rm_p08 = sh8g_piece_rooms["0.7800"]
                check(
                    r3_e < F(7, 10000) and r3_e < F(1, 3) * rm_p08 and r9_e < F(3, 1000),
                    "0.7800 E_max^ret room budget failed",
                )

        # Theorem 3: ALL-15-SECTOR simultaneous finite-amplitude quadratic closure on 0.8400..0.8860
        # (and E_{max,15}^{ret} profiles on 0.8000..0.8300):
        a15_cert = r["all15_certified"]
        a15_k = dyadic_to_frac(r["all15_kappa_hi_dy"])
        a15_e = dyadic_to_frac(r["all15_emax_hi_dy"])
        a15_s0 = dyadic_to_frac(r["all15_s_zero_hi_dy"])
        a15_ao = dyadic_to_frac(r["all15_max_A_odd6_hi_dy"])
        a15_mu = dyadic_to_frac(r["all15_min_mu5_eff_lo_dy"])
        if t_num < 8000:
            check(a15_cert is False, f"{tag}: unexpected all15_certified on < 0.8000")
            check(
                r["all15_kappa_hi_dy"] == [0, 0, 0]
                and r["all15_emax_hi_dy"] == [0, 0, 0]
                and r["all15_s_zero_hi_dy"] == [0, 0, 0]
                and r["all15_max_A_odd6_hi_dy"] == [0, 0, 0]
                and r["all15_min_mu5_eff_lo_dy"] == [0, 0, 0],
                f"{tag}: uncertified ALL-15 row must keep zero placeholder dyadics",
            )
        else:
            check(a15_cert is True, f"{tag}: missing all15_certified on >= 0.8000")
            check(0 < a15_ao < 1 and a15_mu > 0, f"{tag}: ALL-15 A*odd6/p2 < 1 or mu5_eff > 0 failed")
            check(a15_mu <= p2 * (1 - a15_ao), f"{tag}: mu5_eff_lo inconsistent with A*odd6/p2")
            check(a15_k >= zr[0], f"{tag}: all15_kappa_hi below Z_ret.lo")
            if t_num >= 8400:
                check(
                    a15_k < 1 and a15_e == 0 and a15_s0 == 0,
                    f"{tag}: Theorem 3 ALL-15-SECTOR global < 1 closure failed",
                )
                if a15_k > max_all15_84:
                    max_all15_84 = a15_k
                min_mu5_84 = a15_mu if min_mu5_84 is None else min(min_mu5_84, a15_mu)
            else:
                check(
                    a15_e > 0 and 0 < a15_s0 < s_tail_lo and a15_e < F(1, 100),
                    f"{tag}: Theorem 3 0.8000..0.8300 E_max,15 profile invalid",
                )

    check(min_mu5_84 is not None and min_mu5_84 > 0, "missing 0.8400..0.8860 mu5_eff minimum")
    return {
        "max_plain2_82": max_plain2_82,
        "max_ret3_80": max_ret3_upper,
        "max_ret9_80": max_ret9_upper,
        "max_all15_84": max_all15_84,
        "min_mu5_84": min_mu5_84,
    }


# ============================================================================
# 7. Top-Level Verification Entrypoint & Optional C++17 Spot/Full Replay
# ============================================================================

_CANON_INT_PAT = r"-?(?:0|[1-9][0-9]*)"


def _parse_exact_rung_list(raw: str, ctx: str) -> list[list[int]]:
    s = raw.strip()
    check(len(s) > 0, f"empty rung list in {ctx}")
    tuple_pat = re.compile(
        rf"\{{\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*\}}"
    )
    rungs: list[list[int]] = []
    pos = 0
    n = len(s)
    while pos < n:
        m = tuple_pat.match(s, pos)
        check(m is not None, f"unparsed token in {ctx} rung list at offset {pos}: {s[pos:pos + 40]!r}")
        rungs.append([int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4))])
        pos = m.end()
        while pos < n and s[pos].isspace():
            pos += 1
        if pos < n:
            check(s[pos] == ",", f"expected ',' in {ctx} rung list at offset {pos}: {s[pos:pos + 40]!r}")
            pos += 1
            while pos < n and s[pos].isspace():
                pos += 1
    check(len(rungs) > 0, f"empty rungs in {ctx}")
    return rungs


def parse_cpp_ladder_banks(cpp_src: str) -> tuple[list[dict], list[dict]]:
    """Strictly parse the entire compiled Sturm (get_inf_ladders) and Bernstein (get_coup_ladders)
    rational initializer lists from certify_h8_finite.cpp with zero unparsed residual text, so
    result.json cannot diverge from the C++ binary's compiled ladder banks."""
    m_inf = re.search(
        r"static\s+std::vector<InfLadder>\s+get_inf_ladders\(\)\s*\{\s*return\s*\{(.*?)\}\s*;\s*\}",
        cpp_src,
        flags=re.S,
    )
    check(m_inf is not None, "failed to locate get_inf_ladders() in certify_h8_finite.cpp")
    s_inf = m_inf.group(1).strip()
    check(len(s_inf) > 0, "empty get_inf_ladders() body")
    inf_pat = re.compile(
        rf"\{{\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*\{{([^{{}}]*(?:\{{[^{{}}]*\}}[^{{}}]*)*)\}}\s*\}}"
    )
    inf_lads: list[dict] = []
    pos = 0
    while pos < len(s_inf):
        m_row = inf_pat.match(s_inf, pos)
        check(m_row is not None, f"unparsed token in get_inf_ladders() at offset {pos}: {s_inf[pos:pos + 60]!r}")
        bn, bd = int(m_row.group(1)), int(m_row.group(2))
        rungs = _parse_exact_rung_list(m_row.group(3), f"InfLadder({bn}/{bd})")
        inf_lads.append({"beta": [bn, bd], "rungs": rungs})
        pos = m_row.end()
        while pos < len(s_inf) and s_inf[pos].isspace():
            pos += 1
        if pos < len(s_inf):
            check(s_inf[pos] == ",", f"expected ',' in get_inf_ladders() at offset {pos}")
            pos += 1
            while pos < len(s_inf) and s_inf[pos].isspace():
                pos += 1

    m_coup = re.search(
        r"static\s+std::vector<CoupLadder>\s+get_coup_ladders\(\)\s*\{\s*return\s*\{(.*?)\}\s*;\s*\}",
        cpp_src,
        flags=re.S,
    )
    check(m_coup is not None, "failed to locate get_coup_ladders() in certify_h8_finite.cpp")
    s_coup = m_coup.group(1).strip()
    check(len(s_coup) > 0, "empty get_coup_ladders() body")
    coup_pat = re.compile(
        rf"\{{\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*({_CANON_INT_PAT})\s*,\s*\{{([^{{}}]*(?:\{{[^{{}}]*\}}[^{{}}]*)*)\}}\s*\}}"
    )
    coup_lads: list[dict] = []
    pos = 0
    while pos < len(s_coup):
        m_row = coup_pat.match(s_coup, pos)
        check(m_row is not None, f"unparsed token in get_coup_ladders() at offset {pos}: {s_coup[pos:pos + 60]!r}")
        an, ad, bn, bd = int(m_row.group(1)), int(m_row.group(2)), int(m_row.group(3)), int(m_row.group(4))
        rungs = _parse_exact_rung_list(m_row.group(5), f"CoupLadder(A={an}/{ad},beta={bn}/{bd})")
        coup_lads.append({"A": [an, ad], "beta": [bn, bd], "rungs": rungs})
        pos = m_row.end()
        while pos < len(s_coup) and s_coup[pos].isspace():
            pos += 1
        if pos < len(s_coup):
            check(s_coup[pos] == ",", f"expected ',' in get_coup_ladders() at offset {pos}")
            pos += 1
            while pos < len(s_coup) and s_coup[pos].isspace():
                pos += 1

    return (inf_lads, coup_lads)


def compare_row_exact(r0: dict, r1: dict) -> None:
    row_keys = (
        "tag", "t_num", "ints",
        "s_tail_lo_dy", "tail_2p_hi_dy", "tail_3_hi_dy", "tail_9_hi_dy", "tail_6_hi_dy",
        "plain2_kappa_hi_dy", "plain2_emax_hi_dy", "plain2_s_zero_hi_dy",
        "ret3_kappa_hi_dy", "ret3_emax_hi_dy", "ret3_s_zero_hi_dy",
        "ret9_kappa_hi_dy", "ret9_emax_hi_dy", "ret9_s_zero_hi_dy",
        "all15_certified", "all15_kappa_hi_dy", "all15_emax_hi_dy", "all15_s_zero_hi_dy",
        "all15_max_A_odd6_hi_dy", "all15_min_mu5_eff_lo_dy",
        "n_slabs", "n_binned_slabs",
    )
    for ivk in ("Z0", "Z_ret"):
        check(
            r0[ivk]["lo_dy"] == r1[ivk]["lo_dy"] and r0[ivk]["hi_dy"] == r1[ivk]["hi_dy"],
            f"bit-exact replay mismatch on {r0['tag']} {ivk}",
        )
    for k in row_keys:
        check(r0[k] == r1[k], f"bit-exact replay mismatch on {r0['tag']} {k}: {r0[k]} != {r1[k]}")


def compare_receipts_exact(base_data: dict, rep_data: dict, single_idx: int = -1) -> None:
    """Bit-exact comparison of all deterministic receipt fields (meta excluding timing
    and display-only decimal floats, both full ladder banks, and all 21 row dyadics —
    or the selected row when single_idx >= 0 — including cutoffs, Z enclosures, odd-sector
    maxima, tails, and slab counts)."""
    bm, rm = base_data["meta"], rep_data["meta"]
    for mk in ("certifier", "agent_id", "source_sha256", "witness", "tau_max", "n_tau_slabs"):
        check(bm[mk] == rm[mk], f"replay meta.{mk} mismatch: {bm[mk]} != {rm[mk]}")
    check(
        bm["pi_iv"]["lo_dy"] == rm["pi_iv"]["lo_dy"] and bm["pi_iv"]["hi_dy"] == rm["pi_iv"]["hi_dy"],
        "replay meta.pi_iv dyadic mismatch",
    )
    check(base_data["inf_ladders"] == rep_data["inf_ladders"], "replay inf_ladders bank mismatch")
    check(base_data["coup_ladders"] == rep_data["coup_ladders"], "replay coup_ladders bank mismatch")
    if single_idx >= 0:
        check(len(rep_data["rows"]) == 1, f"expected 1 row in single-row replay, got {len(rep_data['rows'])}")
        compare_row_exact(base_data["rows"][single_idx], rep_data["rows"][0])
        return
    check(len(base_data["rows"]) == len(rep_data["rows"]), "replay row count mismatch")
    for r0, r1 in zip(base_data["rows"], rep_data["rows"]):
        compare_row_exact(r0, r1)


def run_all_checks(
    data: dict,
    cpp_src: str,
    repo_root: Path,
    result_size_bytes: int,
    *,
    audit_self_files: tuple[Path, ...] = (),
) -> dict:
    for py_path in audit_self_files:
        if py_path.exists():
            audit_python_source(py_path.read_text(encoding="utf-8"), py_path.name)

    check(result_size_bytes < 300_000, f"result.json exceeds 300 KB cap: {result_size_bytes} bytes")
    check(len(cpp_src.encode("utf-8")) < 300_000, "certify_h8_finite.cpp exceeds 300 KB cap")
    audit_cpp_source(cpp_src)

    cpp_sha = hashlib.sha256(cpp_src.encode("utf-8")).hexdigest()
    check(
        data["meta"]["source_sha256"] == cpp_sha,
        f"certify_h8_finite.cpp SHA-256 mismatch: receipt={data['meta']['source_sha256']} != actual={cpp_sha}",
    )
    check(data["meta"]["agent_id"] == "gemini-41f5", "agent_id mismatch")
    check(data["meta"]["certifier"] == "certify_h8_finite.cpp", "certifier name mismatch")

    cpp_inf_lads, cpp_coup_lads = parse_cpp_ladder_banks(cpp_src)
    check(data["inf_ladders"] == cpp_inf_lads, "receipt inf_ladders bank diverges from certify_h8_finite.cpp")
    check(data["coup_ladders"] == cpp_coup_lads, "receipt coup_ladders bank diverges from certify_h8_finite.cpp")

    bind_info = verify_live_repo_bindings(repo_root, data)
    verify_six_subspace_and_net_budgets()
    verify_sharp_coupled_sos_and_triangle_theorem1()
    lad_info = verify_all_ladders(data)
    row_info = verify_rows_and_tails(data, bind_info["pi_iv"], bind_info["sh8g_piece_rooms"])
    format_markdown_tables(data, bind_info["sh8g_piece_rooms"])
    return {"ladders": lad_info, "rows": row_info, "sh8g_rooms": bind_info["sh8g_piece_rooms"]}


def load_json_exact(path: Path) -> tuple[dict, int]:
    raw_bytes = path.read_bytes()
    text = raw_bytes.decode("utf-8")
    return (json.loads(text, parse_float=F, parse_int=int), len(raw_bytes))


def replay_cpp_binary(cpp_path: Path, threads: int, single_idx: int, base_data: dict, *, banks_only: bool = False) -> None:
    n_rows = len(base_data["rows"])
    check(single_idx == -1 or (0 <= single_idx < n_rows), f"invalid --single-idx {single_idx} (expected -1 or 0..{n_rows - 1})")
    with tempfile.TemporaryDirectory(prefix="h8fin_replay_") as tmpd:
        bin_path = Path(tmpd) / "certify_h8_finite"
        out_json = Path(tmpd) / "replay.json"
        cmd_compile = [
            "c++", "-O3", "-std=c++17", "-ffp-contract=off", "-frounding-math",
            "-Wall", "-Wextra", "-Werror", "-pthread", str(cpp_path), "-o", str(bin_path),
        ]
        subprocess.run(cmd_compile, check=True)
        if banks_only:
            cmd_run = [str(bin_path), "--export-banks", str(out_json), str(cpp_path)]
            res = subprocess.run(cmd_run, check=True, capture_output=True, text=True)
            print(res.stdout, end="")
            rep_data, _ = load_json_exact(out_json)
            bm, rm = base_data["meta"], rep_data["meta"]
            for mk in ("certifier", "agent_id", "source_sha256", "witness", "tau_max", "n_tau_slabs"):
                check(bm[mk] == rm[mk], f"bank-export meta.{mk} mismatch")
            check(
                bm["pi_iv"]["lo_dy"] == rm["pi_iv"]["lo_dy"] and bm["pi_iv"]["hi_dy"] == rm["pi_iv"]["hi_dy"],
                "bank-export meta.pi_iv dyadic mismatch",
            )
            check(rep_data["rows"] == [], "bank-export rows should be empty")
            check(base_data["inf_ladders"] == rep_data["inf_ladders"], "bank-export inf_ladders mismatch")
            check(base_data["coup_ladders"] == rep_data["coup_ladders"], "bank-export coup_ladders mismatch")
            return
        cmd_run = [str(bin_path), str(out_json), str(cpp_path), str(threads)]
        if single_idx >= 0:
            cmd_run.append(str(single_idx))
        res = subprocess.run(cmd_run, check=True, capture_output=True, text=True)
        print(res.stdout, end="")
        rep_data, rep_size = load_json_exact(out_json)
        check(rep_size < 300_000, "replayed JSON exceeds 300 KB")
        compare_receipts_exact(base_data, rep_data, single_idx=single_idx)


def format_markdown_tables(data: dict, sh8g_rooms: dict) -> str:
    lines: list[str] = []
    lines.append("\n=== Outward-Rounded Markdown Summary Table (21 g80 Rows) ===")
    lines.append(
        "| Row | $Z_0^{\\mathrm{hi}}$ | $Z_{\\mathrm{ret}}^{\\mathrm{hi}}$ | "
        "$\\kappa_{2,\\mathrm{plain}}^{\\mathrm{hi}}$ | $\\kappa_3^{\\mathrm{ret,hi}}$ | "
        "$\\kappa_9^{\\mathrm{ret,hi}}$ | $E_{\\max,9}^{\\mathrm{ret,hi}}$ | "
        "$\\kappa_{15}^{\\mathrm{ret,hi}}$ | $E_{\\max,15}^{\\mathrm{ret,hi}}$ | "
        "$\\mu_{5,\\mathrm{eff}}^{\\mathrm{lo}}$ |"
    )
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for r in data["rows"]:
        tag = r["tag"]
        t_num = r["t_num"]
        z0_hi = iv_from_json(r["Z0"])[1]
        zr_hi = iv_from_json(r["Z_ret"])[1]
        p2_k = dyadic_to_frac(r["plain2_kappa_hi_dy"])
        r3_k = dyadic_to_frac(r["ret3_kappa_hi_dy"])
        r9_k = dyadic_to_frac(r["ret9_kappa_hi_dy"])
        r9_e = dyadic_to_frac(r["ret9_emax_hi_dy"])
        a15_cert = r["all15_certified"]
        check(
            (a15_cert is False and t_num < 8000) or (a15_cert is True and t_num >= 8000),
            f"format_markdown_tables: inconsistent all15_certified={a15_cert} on {tag}",
        )
        a15_k = dyadic_to_frac(r["all15_kappa_hi_dy"])
        a15_e = dyadic_to_frac(r["all15_emax_hi_dy"])
        a15_mu = dyadic_to_frac(r["all15_min_mu5_eff_lo_dy"])
        r9_e_s = "0" if r9_e == 0 else fmt_dec(r9_e, 6, upper=True)
        a15_k_s = "—" if not a15_cert else fmt_dec(a15_k, 5, upper=True)
        a15_e_s = "—" if not a15_cert else ("0" if a15_e == 0 else fmt_dec(a15_e, 6, upper=True))
        a15_m_s = "—" if not a15_cert else fmt_dec(a15_mu, 5, upper=False)
        p2_k_s = fmt_dec(p2_k, 5, upper=True) if t_num >= 8200 else f"{fmt_dec(p2_k, 5, upper=True)}*"
        lines.append(
            f"| `{tag}` | `{fmt_dec(z0_hi, 5, upper=True)}` | `{fmt_dec(zr_hi, 5, upper=True)}` | "
            f"`{p2_k_s}` | `{fmt_dec(r3_k, 5, upper=True)}` | `{fmt_dec(r9_k, 5, upper=True)}` | "
            f"`{r9_e_s}` | `{a15_k_s}` | `{a15_e_s}` | `{a15_m_s}` |"
        )
    lines.append("\n=== Lower-Row E_max Profiles (0.7400..0.8300) ===")
    for r in data["rows"]:
        if r["t_num"] <= 8300:
            tag = r["tag"]
            p2_e = dyadic_to_frac(r["plain2_emax_hi_dy"])
            p2_s = dyadic_to_frac(r["plain2_s_zero_hi_dy"])
            r3_e = dyadic_to_frac(r["ret3_emax_hi_dy"])
            r9_e = dyadic_to_frac(r["ret9_emax_hi_dy"])
            r9_s = dyadic_to_frac(r["ret9_s_zero_hi_dy"])
            rm = sh8g_rooms.get(tag, F(0))
            if r["all15_certified"]:
                a15_e = dyadic_to_frac(r["all15_emax_hi_dy"])
                a15_s = dyadic_to_frac(r["all15_s_zero_hi_dy"])
                a15_str = f"A15_E<={fmt_dec(a15_e, 6, upper=True)} (s0<={fmt_dec(a15_s, 5, upper=True)})"
            else:
                a15_str = "A15_E=— (not certified)"
            line = (
                f"  {tag} (min piece room >= {fmt_dec(rm, 7, upper=False)}): "
                f"P2_E<={fmt_dec(p2_e, 6, upper=True)} (s0<={fmt_dec(p2_s, 5, upper=True)}) | "
                f"R3_E<={fmt_dec(r3_e, 6, upper=True)} | "
                f"R9_E<={fmt_dec(r9_e, 6, upper=True)} (s0<={fmt_dec(r9_s, 5, upper=True)}) | "
                f"{a15_str}"
            )
            if not r["all15_certified"]:
                check("A15_E<=" not in line, f"uncertified row {tag} printed numeric A15_E bound")
            lines.append(line)
    return "\n".join(lines)


def print_markdown_tables(data: dict, sh8g_rooms: dict) -> None:
    print(format_markdown_tables(data, sh8g_rooms))


def main() -> int:
    here = Path(__file__).resolve().parent
    repo_root = here.parents[3]
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for g80 finite-amplitude H8 certificate")
    parser.add_argument("--result", type=Path, default=here / "result.json")
    parser.add_argument("--cpp", type=Path, default=here / "certify_h8_finite.cpp")
    parser.add_argument("--replay-cpp", action="store_true", help="Recompile and replay C++17 certifier")
    parser.add_argument("--replay-banks", action="store_true", help="Recompile C++17 certifier and verify exported ladder banks in <1s")
    parser.add_argument("--threads", type=int, default=4)
    parser.add_argument("--single-idx", type=int, default=-1)
    parser.add_argument("--print-tables", action="store_true")
    parser.add_argument("--quiet", action="store_true")
    args = parser.parse_args()

    data, nbytes = load_json_exact(args.result)
    cpp_src = args.cpp.read_text(encoding="utf-8")
    self_files = (Path(__file__).resolve(), here / "test_controls.py")
    out = run_all_checks(data, cpp_src, repo_root, nbytes, audit_self_files=self_files)

    if args.replay_banks:
        replay_cpp_binary(args.cpp, args.threads, -1, data, banks_only=True)
    if args.replay_cpp:
        replay_cpp_binary(args.cpp, args.threads, args.single_idx, data)

    if not args.quiet:
        ld = out["ladders"]
        rw = out["rows"]
        print("[verify.py] ALL EXACT RATIONAL, SYMBOLIC, AND CERTIFICATE CHECKS PASSED.")
        print(f"  receipt size                : {nbytes} bytes (< 300000)")
        print(f"  Sturm A=inf rungs verified  : {ld['n_inf_rungs']} / 240")
        print(f"  Bernstein A<inf rungs verif : {ld['n_coup_rungs']} / 2457 (max {ld['max_bern_boxes']} boxes)")
        print(f"  max Plain-2 (0.8200..0.8860): {fmt_dec(rw['max_plain2_82'], 5, upper=True)} (< 1 on 15 rows)")
        print(f"  max Ret-3   (0.8000..0.8860): {fmt_dec(rw['max_ret3_80'], 5, upper=True)} (< 1 on 17 rows)")
        print(f"  max Ret-9   (0.8000..0.8860): {fmt_dec(rw['max_ret9_80'], 5, upper=True)} (< 1 on 17 rows)")
        print(f"  max ALL-15  (0.8400..0.8860): {fmt_dec(rw['max_all15_84'], 5, upper=True)} (< 1 on 13 rows)")
        print(f"  min mu5_eff (0.8400..0.8860): {fmt_dec(rw['min_mu5_84'], 5, upper=False)} (> 0 on 13 rows)")

    if args.print_tables:
        print_markdown_tables(data, out["sh8g_rooms"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
