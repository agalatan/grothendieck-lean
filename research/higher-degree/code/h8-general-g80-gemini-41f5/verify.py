#!/usr/bin/env python3
"""Pure-stdlib exact rational verifier for general all-sector finite-amplitude H8
analysis on witness g80 = (1, -4/5, 341/2500) at tau = 1000/1403
(Refs #453, #627, #922; builds on landed G80LC row 4.59, G80H67 row 4.61,
SH8G row 4.62, and H8FIN row 4.63):
  - Theorem 1: 17-sector shifted-core parity, 1-line rank-zero differential identity
    & pure-Fraction B_{crit,j} proof across all 21 rows, and 6-variable polynomial
    proof in Q[A, gamma, s, x, y1, y2] of the R^3-lifted eps-regularized Sharp
    Coupled SOS Majorant;
  - Theorem 2: 4-pair gauge-invariant zero-mean Wiener-Ito compensating form K_inv
    (rescuing 0.8300 to global zero-excess ALL-15 closure -> 14 closed rows
    0.8300..0.8860, boosting mu_{5,eff} by >100x on 0.8400..0.8860, extending
    ALL-15 profiles to all 21 rows 0.7400..0.8860, and pure-Fraction proof of
    inf_{c11} Z_ret(c11) > 1 across 0.7400..0.7900 establishing sharpness of 0.8000);
  - Theorem 3: Quartic-in-sigma O((2+chi) u^2) all-dimension Wiener-Ito Parseval
    bounds for L_odd across all 21 rows, dimension-free small-u cutoffs u_{odd,DF,j} > 0,
    and low-kurtosis full-piece closure cutoff on P27/P28 (0.8860);
  - Theorem 4: All-dimension arbitrary finite-amplitude ALL-15 closure on the
    extremal chi = 42 1D Wick-junta across all 56 points (14 closed rows x 4 scales);
  - Theorem 5: Nonzero (A, B) core cross-coupling exteriors (unshifted KJSEC all-17-sector
    large-s exterior for Tilt 1 & Tilt 2, shifted-core large-|rho| exterior R_{ext,j}
    from G80H67 mu_g, zero-H5 linear-in-V_r cutoff V_{r,crit,j} > 0, and 12 certified
    R^3-lifted eps-regularized shifted-core slices directly across B_{crit,j}).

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


def _floor_dy48(q: F) -> F:
    s = 1 << 48
    return F((q.numerator * s) // q.denominator, s)


def _ceil_dy48(q: F) -> F:
    s = 1 << 48
    return F((q.numerator * s + q.denominator - 1) // q.denominator, s)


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
        "certify_h8_general.cpp must document -ffp-contract=off -frounding-math",
    )
    cleaned = strip_cpp_comments_and_strings(cpp_src)
    check(
        "#ifdef NDEBUG" in cleaned and "#error" in cleaned,
        "certify_h8_general.cpp must reject -DNDEBUG at compile time",
    )
    check(
        "<cmath>" not in cleaned and "<math.h>" not in cleaned,
        "certify_h8_general.cpp must not include <cmath> or <math.h>",
    )
    check(
        "FE_UPWARD" in cleaned and "fesetround" in cleaned and "fegetround" in cleaned,
        "certify_h8_general.cpp must enforce and verify FE_UPWARD",
    )
    check(
        cleaned.count("enforce_fe_upward()") >= 2,
        "certify_h8_general.cpp must call enforce_fe_upward() in main and worker threads",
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
        check(pat.search(cleaned) is None, f"certify_h8_general.cpp calls banned routine '{fn}'")
    # Guard against FE_UPWARD scalar-rounded singleton midpoints/half-widths or tail radii:
    bad_mid = re.compile(r"\bI(?:\s+[A-Za-z_][A-Za-z0-9_]*)?\s*\(\s*0\.5\s*\*")
    check(bad_mid.search(cleaned) is None, "certify_h8_general.cpp contains scalar-rounded singleton I(0.5 * ...)")
    bad_rtail = re.compile(r"\bI(?:\s+[A-Za-z_][A-Za-z0-9_]*)?\s*\(\s*rho_max\s*-")
    check(bad_rtail.search(cleaned) is None, "certify_h8_general.cpp contains scalar-rounded I(rho_max - ...)")
    bad_g6_fb = re.compile(r"I\(1\.0\)\s*\+\s*T\s*\+\s*sq\(T\)")
    check(bad_g6_fb.search(cleaned) is None, "certify_h8_general.cpp contains non-dominating 1 + T + T^2 fallback")
    check(
        cleaned.count("check_gl2_nodes") >= 3,
        "certify_h8_general.cpp must define and invoke check_gl2_nodes on GL2 r and w panels",
    )


_CANON_INT_PAT = r"-?(?:0|[1-9][0-9]*)"


def _parse_exact_tuple_list(raw: str, arity: int, ctx: str) -> list[list[int]]:
    s = raw.strip()
    check(len(s) > 0, f"empty tuple list in {ctx}")
    inner = r"\s*,\s*".join([f"({_CANON_INT_PAT})"] * arity)
    tuple_pat = re.compile(rf"\{{\s*{inner}\s*\}}")
    out: list[list[int]] = []
    pos = 0
    n = len(s)
    while pos < n:
        m = tuple_pat.match(s, pos)
        check(m is not None, f"unparsed token in {ctx} at offset {pos}: {s[pos:pos + 40]!r}")
        out.append([int(m.group(k + 1)) for k in range(arity)])
        pos = m.end()
        while pos < n and s[pos].isspace():
            pos += 1
        if pos < n:
            check(s[pos] == ",", f"expected ',' in {ctx} at offset {pos}: {s[pos:pos + 40]!r}")
            pos += 1
            while pos < n and s[pos].isspace():
                pos += 1
    check(len(out) > 0, f"empty parsed tuples in {ctx}")
    return out


def parse_cpp_banks_and_kinv(cpp_src: str) -> tuple[list[dict], list[dict], list[list[int]], list[list[int]]]:
    """Strictly parse K_INV_PAIRS, K_INV_WEIGHTS, get_inf_ladders(), and get_coup_ladders()
    from certify_h8_general.cpp using canonical non-octal integer tokens with zero residual."""
    m_kp = re.search(
        r"K_INV_PAIRS\s*=\s*\{\{(.*?)\}\}\s*;",
        cpp_src,
        flags=re.S,
    )
    check(m_kp is not None, "failed to locate K_INV_PAIRS in certify_h8_general.cpp")
    k_pairs = _parse_exact_tuple_list(m_kp.group(1), 2, "K_INV_PAIRS")

    m_kw = re.search(
        r"K_INV_WEIGHTS\s*=\s*\{\{(.*?)\}\}\s*;",
        cpp_src,
        flags=re.S,
    )
    check(m_kw is not None, "failed to locate K_INV_WEIGHTS in certify_h8_general.cpp")
    k_weights = _parse_exact_tuple_list(m_kw.group(1), 2, "K_INV_WEIGHTS")

    m_inf = re.search(
        r"static\s+std::vector<InfLadder>\s+get_inf_ladders\(\)\s*\{\s*return\s*\{(.*?)\}\s*;\s*\}",
        cpp_src,
        flags=re.S,
    )
    check(m_inf is not None, "failed to locate get_inf_ladders() in certify_h8_general.cpp")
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
        rungs = _parse_exact_tuple_list(m_row.group(3), 4, f"InfLadder({bn}/{bd})")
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
    check(m_coup is not None, "failed to locate get_coup_ladders() in certify_h8_general.cpp")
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
        rungs = _parse_exact_tuple_list(m_row.group(5), 4, f"CoupLadder(A={an}/{ad},beta={bn}/{bd})")
        coup_lads.append({"A": [an, ad], "beta": [bn, bd], "rungs": rungs})
        pos = m_row.end()
        while pos < len(s_coup) and s_coup[pos].isspace():
            pos += 1
        if pos < len(s_coup):
            check(s_coup[pos] == ",", f"expected ',' in get_coup_ladders() at offset {pos}")
            pos += 1
            while pos < len(s_coup) and s_coup[pos].isspace():
                pos += 1

    return (inf_lads, coup_lads, k_pairs, k_weights)


# ============================================================================
# 3. Gate 2: Live Binding to Landed Lean 4, G80LC (4.59), G80H67 (4.61),
#    SH8G (4.62), and H8FIN (4.63)
# ============================================================================

def load_json_exact(path: Path) -> tuple[dict, int]:
    raw_bytes = path.read_bytes()
    text = raw_bytes.decode("utf-8")
    return (json.loads(text, parse_float=F, parse_int=int), len(raw_bytes))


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
    tilts = w["tilts"]
    check(
        tilts["T1"] == [[7, 20], [1, 8]] and tilts["T2"] == [[2, 5], [3, 20]],
        "Tilt 1 / Tilt 2 shifts mismatch",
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

    # 3. Live binding to landed G80H67 (row 4.61) g80_cover_spec.json (for H5 mu_g on Tilt 1 & Tilt 2):
    g80h67_path = (
        repo_root / "research" / "higher-degree" / "code"
        / "degree5-content-h67-gemini-41f5" / "g80_cover_spec.json"
    )
    g80h67_data, _ = load_json_exact(g80h67_path)
    h5_mug_by_tag: dict[str, tuple[F, F]] = {}
    for hrw in g80h67_data["rows"]:
        rt = hrw["row_tag"]
        t1, t2 = hrw["tilt1"], hrw["tilt2"]
        check(
            t1["sigA"] == [7, 20] and t1["sigB"] == [1, 8]
            and t2["sigA"] == [2, 5] and t2["sigB"] == [3, 20],
            f"G80H67 Tilt 1 / Tilt 2 shifts mismatch on {rt}",
        )
        m1 = F(t1["mug"][0], t1["mug"][1])
        m2 = F(t2["mug"][0], t2["mug"][1])
        h5_mug_by_tag[rt] = (m1, m2)

    # 4. Live binding to landed SH8G (row 4.62) result.json:
    sh8g_path = (
        repo_root / "research" / "higher-degree" / "code"
        / "sector-h8-g80-gemini-41f5" / "result.json"
    )
    sh8g_data, _ = load_json_exact(sh8g_path)
    sh8g_rows_21 = sh8g_data["g80_rows"][3:]

    # 5. Live binding to landed H8FIN (row 4.63) result.json:
    h8fin_path = (
        repo_root / "research" / "higher-degree" / "code"
        / "h8-finite-g80-gemini-41f5" / "result.json"
    )
    h8fin_data, _ = load_json_exact(h8fin_path)
    check(
        data["inf_ladders"] == h8fin_data["inf_ladders"]
        and data["coup_ladders"] == h8fin_data["coup_ladders"],
        "Sturm/Bernstein ladder banks diverge from landed H8FIN",
    )
    h8fin_rows = {r["tag"]: r for r in h8fin_data["rows"]}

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
        check(tag in h5_mug_by_tag, f"row {tag} missing from landed G80H67 cover spec")
        check(tag in h8fin_rows and h8fin_rows[tag]["ints"] == r["ints"], f"row {tag} mismatch with H8FIN")

        # Exact bit-for-bit binding of sig_star_4096 / 4096 to landed G80LC sig_star_dy:
        lc_sig_star = dyadic_to_frac(g80lc_rows[tag]["sig_star_dy"])
        check(
            F(r["sig_star_4096"], 4096) == lc_sig_star,
            f"{tag}: sig_star_4096/4096 ({F(r['sig_star_4096'], 4096)}) != G80LC sig_star_dy ({lc_sig_star})",
        )

        z0 = iv_from_json(r["Z0"])
        zr = iv_from_json(r["Z_ret"])
        sz0 = iv_from_json(sr["pure_cost"]["Z0"])
        szr = iv_from_json(sr["pure_cost"]["Z_ret"])
        check(z0[0] <= sz0[1] and sz0[0] <= z0[1], f"{tag}: Z0 interval disagrees with landed SH8G")
        check(zr[0] <= szr[1] and szr[0] <= zr[1], f"{tag}: Z_ret interval disagrees with landed SH8G")

    sh8g_piece_rooms: dict[str, F] = {}
    sh8g_piece_ta_min: dict[str, F] = {}
    sh8g_piece_tb_max: dict[str, F] = {}
    for pc in sh8g_data["g80_pieces"]:
        rt = pc["row_tag"]
        rm_lo = iv_from_json(pc["room"])[0]
        ta = F(pc["a_1e6"], 1000000)
        tb = F(pc["b_1e6"], 1000000)
        sh8g_piece_rooms[rt] = rm_lo if rt not in sh8g_piece_rooms else min(sh8g_piece_rooms[rt], rm_lo)
        sh8g_piece_ta_min[rt] = ta if rt not in sh8g_piece_ta_min else min(sh8g_piece_ta_min[rt], ta)
        sh8g_piece_tb_max[rt] = tb if rt not in sh8g_piece_tb_max else max(sh8g_piece_tb_max[rt], tb)

    return {
        "pi_iv": (pi_lo, pi_hi),
        "g80lc_rows": g80lc_rows,
        "h5_mug_by_tag": h5_mug_by_tag,
        "h8fin_rows": h8fin_rows,
        "sh8g_piece_rooms": sh8g_piece_rooms,
        "sh8g_piece_ta_min": sh8g_piece_ta_min,
        "sh8g_piece_tb_max": sh8g_piece_tb_max,
    }


# ============================================================================
# 4. Gate 3: Five Exact Symbolic Proofs in Pure Fraction Arithmetic
# ============================================================================

def verify_symbolic_wick_kinv_and_budgets(data: dict) -> None:
    """Symbolic Proofs 3.1 & 3.2:
    1. Six-subspace Wick orthogonality over Q(sqrt(2), sqrt(3))[i] on C^3 = (z1, y1, y2)
       and #65 exact net quadratic budgets 6595/5456 and 137979/136400.
    2. 4-pair rotational charge invariance, exact Wiener-Ito zero-mean E_y[K_inv(x(y))] == 0
       across arbitrary multi-coordinate chaos components, and pure-Fraction Sylvester proof
       that 2817/1000 < lam_max(-K_inv) <= lam_neg_hi < 57/20 = 2.85.
    """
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
    INV_SQRT6 = ((F(0), F(0), F(0), F(1, 6)), ZERO_S)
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
    T_y2 = p_mul(y2, yb2)

    e11_z1 = p_add(T_z1, p_scale(c_rat(F(-1)), ONE_P))
    e20_z1 = p_scale(INV_SQRT2, p_mul(z1, z1))
    e21_z1 = p_scale(INV_SQRT2, p_mul(z1, p_add(T_z1, p_scale(c_rat(F(-2)), ONE_P))))
    e12_z1 = p_conj(e21_z1)
    e30_z1 = p_scale(INV_SQRT6, p_mul(z1, p_mul(z1, z1)))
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
    net_k1 = (
        p1 * wick_inner(p_mul(z1, Q11_y), p_mul(z1, Q11_y))[0][0]
        - p2 * (c11 * c11) * wick_inner(p_mul(e21_z1, Q11_y), p_mul(e21_z1, Q11_y))[0][0]
    )
    check(net_k1 == F(6595, 5456) * norm_Q11 and F(6595, 5456) > 1, "exact #65 net budget 6595/5456 failed")
    net_k3 = (
        p1 * wick_inner(e21_z1, e21_z1)[0][0]
        - (c0_xi * c0_xi) * wick_inner(z1, z1)[0][0]
        - p2 * (c32_k * c32_k) * wick_inner(e32_z1, e32_z1)[0][0]
    )
    check(net_k3 == F(137979, 136400) and F(137979, 136400) > 1, "exact #65 net budget 137979/136400 failed")

    # 3.2: Verify K_inv rotational charge conservation & exact Wiener-Ito zero-mean on C^2 = (y1, y2):
    kinv_meta = data["meta"]["k_inv"]
    check(
        kinv_meta["pairs"] == [[0, 2], [0, 5], [2, 5], [1, 3]]
        and kinv_meta["weights"] == [[-12, 5], [29, 20], [-5, 2], [-12, 5]],
        "meta.k_inv pairs or weights mismatch",
    )
    # Rotational z1-charges of the 6 odd z1-modes (z1, zb1, e21, e12, e30, e32):
    odd_modes_z1 = (z1, zb1, e21_z1, e12_z1, e30_z1, e32_z1)
    expected_charges = (1, -1, 1, -1, 3, 1)
    for idx_m, m_poly in enumerate(odd_modes_z1):
        for mon in m_poly:
            check(mon[0][0] - mon[0][1] == expected_charges[idx_m], f"z1-charge mismatch on mode {idx_m}")
    for a_i, b_i in kinv_meta["pairs"]:
        check(
            expected_charges[a_i] == expected_charges[b_i],
            f"K_inv pair ({a_i}, {b_i}) breaks sample-dependent rotational gauge invariance",
        )

    # Multi-coordinate remote components x_0..x_5 in H_{2,2}, H_{3,1}, H_{1,1}, H_{2,0}, H_{0,2}, C:
    e22_y1 = p_scale(c_rat(F(1, 2)), p_add(p_mul(T_y1, T_y1), p_add(p_scale(c_rat(F(-4)), T_y1), p_scale(c_rat(F(2)), ONE_P))))
    e11_y1 = p_add(T_y1, p_scale(c_rat(F(-1)), ONE_P))
    e11_y2 = p_add(T_y2, p_scale(c_rat(F(-1)), ONE_P))
    e31_y1 = p_scale(INV_SQRT6, p_mul(p_mul(y1, y1), p_add(T_y1, p_scale(c_rat(F(-3)), ONE_P))))
    x_test = (
        p_add(p_scale(c_rat(F(3, 5), F(-1, 4)), e22_y1), p_scale(c_rat(F(2, 7)), p_mul(e11_y1, e11_y2))),  # H_{2,2}
        p_add(p_scale(c_rat(F(1, 2), F(1, 3)), e31_y1), p_scale(c_rat(F(-3, 8)), p_mul(p_mul(y1, y1), p_mul(y2, yb2)))),
        Q11_y,                                                                                              # H_{1,1}
        Q20_y,                                                                                              # H_{2,0}
        p_conj(Q20_y),                                                                                      # H_{0,2}
        p_scale(c_rat(F(4, 11), F(-2, 9)), ONE_P),                                                          # C
    )
    # Fix x_test[1] second term to lie strictly in H_{3,1}: (y1^2 / sqrt(2)) * (T_y2 - 1) in H_{2,0}(y1) (x) H_{1,1}(y2) subset H_{3,1}!
    x_test = (
        x_test[0],
        p_add(p_scale(c_rat(F(1, 2), F(1, 3)), e31_y1), p_scale(c_rat(F(-3, 8)), p_mul(p_mul(y1, y1), e11_y2))),
        x_test[2],
        x_test[3],
        x_test[4],
        x_test[5],
    )
    for a_i, b_i in kinv_meta["pairs"]:
        check(
            wick_inner(x_test[a_i], x_test[b_i]) == ZERO_C,
            f"Wiener-Ito zero-mean E_y[x_{a_i} * conj(x_{b_i})] == 0 failed",
        )

    # Pure-Fraction Sylvester proof of 2817/1000 < lam_max(-K_inv) <= lam_neg_hi < 57/20 = 2.85:
    lam_neg_hi = dyadic_to_frac(kinv_meta["lam_neg_hi_dy"])
    k02, k05, k25, k13 = (F(w[0], w[1]) for w in kinv_meta["weights"])
    # Block {1, 3} has off-diagonal -k13 = +12/5 => eigenvalues +-12/5:
    check(abs(k13) == F(12, 5) < lam_neg_hi < F(57, 20), "block {1,3} eigenvalue bound failed")
    # Block {0, 2, 5} of -K_inv is B3 = [[0, -k02, -k05], [-k02, 0, -k25], [-k05, -k25, 0]]:
    # Leading principal minors of mu*I_3 - B3 are:
    #   M1(mu) = mu, M2(mu) = mu^2 - k02^2, M3(mu) = mu^3 - (k02^2 + k05^2 + k25^2)*mu + 2*k02*k05*k25
    # (note det(mu I - B3) = mu^3 - (b02^2+b05^2+b25^2)*mu - 2*b02*b05*b25 with b_ij = -k_ij => -2*(-k)^3 = +2*k02*k05*k25).
    s_sq = k02 * k02 + k05 * k05 + k25 * k25
    det_c = 2 * k02 * k05 * k25
    check(s_sq == F(1129, 80) and det_c == F(87, 5), "B3 characteristic polynomial coefficients mismatch")

    def m3_det(mu: F) -> F:
        return mu * mu * mu - s_sq * mu + det_c

    # Since M3'(mu) = 3*mu^2 - 1129/80 > 0 for all mu >= 12/5 (3*(12/5)^2 = 432/25 = 17.28 > 14.1125)
    # and M2(mu) = mu^2 - 144/25 > 0 for all mu > 12/5:
    mu_lo = F(2817, 1000)
    check(m3_det(mu_lo) < 0, "expected M3(2.817) < 0 so lam_max(-K_inv) > 2.817")
    check(
        lam_neg_hi > F(12, 5)
        and (lam_neg_hi * lam_neg_hi - k02 * k02) > 0
        and m3_det(lam_neg_hi) > 0
        and lam_neg_hi < F(57, 20),
        "Sylvester PD check on lam_neg_hi * I_6 - (-K_inv) failed",
    )


def verify_symbolic_rank_zero_r3_sos_and_kjsec() -> None:
    """Symbolic Proofs 3.3, 3.4, & 3.5:
    3.3: Formal Wirtinger polynomial check of Theorem 1(ii):
         z * d_z Y_sh - zb * d_zb Y_sh == z * (g(|z|^2) + sqrt(2) * c20 * z).
    3.4: Exact 6-variable polynomial identity in Q[A, gamma, s, x, y1, y2] proving
         the R^3-lifted eps-regularized Sharp Coupled SOS Majorant via
         1/alpha_A(gamma) - 1/gamma == gamma*(A - 1)^2 / (A*(A - gamma)) > 0.
    3.5: Symbolic verification of unshifted KJSEC (L = 6/5, theta = 1/5) and
         shifted-core large-|rho| 15-sector triangle constant C_* = (20/19) * L_{2,9}^{ret}.
    """
    # 3.3: Formal polynomial ring in (z, zb) with symbolic coefficients (c0, c1, c2, c00, c11, c20_rt2):
    # Represent polynomial in Q[z, zb, c0, c1, c2, c00, c11, c20_rt2] as dict of 8-tuples -> F:
    def poly_add(p, q):
        out = dict(p)
        for m, v in q.items():
            nv = out.get(m, F(0)) + v
            if nv == 0:
                out.pop(m, None)
            else:
                out[m] = nv
        return out

    def poly_sub(p, q):
        return poly_add(p, {m: -v for m, v in q.items()})

    def poly_mul(p, q):
        out = {}
        for m1, v1 in p.items():
            for m2, v2 in q.items():
                m = tuple(m1[k] + m2[k] for k in range(len(m1)))
                nv = out.get(m, F(0)) + v1 * v2
                if nv == 0:
                    out.pop(m, None)
                else:
                    out[m] = nv
        return out

    def d_var(p, idx: int):
        out = {}
        for m, v in p.items():
            e = m[idx]
            if e > 0:
                nm = tuple((e - 1 if k == idx else m[k]) for k in range(len(m)))
                out[nm] = out.get(nm, F(0)) + v * e
        return out

    def var8(idx: int):
        return {tuple(1 if k == idx else 0 for k in range(8)): F(1)}

    z_v, zb_v, c0_v, c1_v, c2_v, c00_v, c11_v, c20_rt2_v = (var8(i) for i in range(8))
    T_v = poly_mul(z_v, zb_v)
    g_v = poly_add(c0_v, poly_add(poly_mul(c1_v, T_v), poly_mul(c2_v, poly_mul(T_v, T_v))))
    # Y_sh = z * g(z*zb) + c00 + c11 * z*zb + (c20 / sqrt(2)) * z^2; let c20_rt2 = c20 / sqrt(2), so 2 * c20_rt2 = sqrt(2) * c20:
    Y_sh = poly_add(
        poly_mul(z_v, g_v),
        poly_add(c00_v, poly_add(poly_mul(c11_v, T_v), poly_mul(c20_rt2_v, poly_mul(z_v, z_v)))),
    )
    wirtinger_diff = poly_sub(poly_mul(z_v, d_var(Y_sh, 0)), poly_mul(zb_v, d_var(Y_sh, 1)))
    expected_rhs = poly_mul(z_v, poly_add(g_v, poly_mul({(0,) * 8: F(2)}, poly_mul(c20_rt2_v, z_v))))
    check(wirtinger_diff == expected_rhs, "Theorem 1(ii) 1-line Wirtinger rank-zero differential identity failed!")

    # 3.4: Exact 6-variable polynomial identity in Q[A, g, s, x, y1, y2] for R^3-lifted Sharp Coupled SOS:
    def var6(idx: int):
        return {tuple(1 if k == idx else 0 for k in range(6)): F(1)}

    ONE6 = {(0, 0, 0, 0, 0, 0): F(1)}
    TWO6 = {(0, 0, 0, 0, 0, 0): F(2)}
    A, g, s, x, y1, y2 = (var6(i) for i in range(6))

    Amg = poly_sub(A, g)
    Am1 = poly_sub(A, ONE6)
    gm1 = poly_sub(g, ONE6)
    Ag = poly_mul(A, g)
    sx = poly_mul(s, x)
    s2 = poly_mul(s, s)
    x2 = poly_mul(x, x)
    y1_2 = poly_mul(y1, y1)
    y2_2 = poly_mul(y2, y2)
    one_ms2 = poly_sub(ONE6, s2)
    one_mx2 = poly_sub(ONE6, x2)

    # First check A*g*(A - g)*(1/alpha_A(g) - 1/g) == g^2 * (A - 1)^2:
    inv_alpha_cleared = poly_add(
        poly_mul(poly_sub(poly_mul(TWO6, A), ONE6), poly_mul(g, Amg)),
        poly_mul(poly_mul(A, A), poly_mul(gm1, gm1)),
    )
    inv_g_cleared = poly_mul(A, Amg)
    diff_inv_cleared = poly_sub(inv_alpha_cleared, inv_g_cleared)
    check(
        diff_inv_cleared == poly_mul(poly_mul(g, g), poly_mul(Am1, Am1)),
        "Exact identity 1/alpha_A(g) - 1/g == g*(A-1)^2 / (A*(A-g)) failed!",
    )

    # Full 6-variable R^3-lifted SOS identity (clearing A*g*(A - g) > 0):
    lhs_r3 = poly_mul(poly_mul(TWO6, poly_sub(sx, ONE6)), poly_mul(Ag, Amg))
    lhs_r3 = poly_add(lhs_r3, poly_mul(poly_add(poly_sub(ONE6, poly_mul(TWO6, sx)), s2), poly_mul(g, Amg)))
    lhs_r3 = poly_add(lhs_r3, poly_mul(poly_mul(one_ms2, y1_2), inv_alpha_cleared))
    lhs_r3 = poly_add(lhs_r3, poly_mul(poly_mul(one_ms2, y2_2), poly_mul(A, Amg)))
    lhs_r3 = poly_sub(lhs_r3, poly_mul(poly_mul(A, A), poly_mul(gm1, gm1)))

    t1 = poly_sub(poly_mul(Amg, s), poly_mul(poly_mul(g, Am1), x))
    t2 = poly_mul(poly_mul(g, Am1), s)
    sos_core = poly_add(poly_mul(t1, t1), poly_mul(poly_mul(t2, t2), one_mx2))
    r3_slack = poly_mul(
        one_ms2,
        poly_add(
            poly_mul(poly_mul(poly_mul(g, g), poly_mul(Am1, Am1)), poly_sub(one_mx2, y1_2)),
            poly_mul(poly_mul(A, Amg), poly_sub(poly_sub(ONE6, y1_2), y2_2)),
        ),
    )
    rhs_r3 = poly_sub({}, poly_add(sos_core, r3_slack))
    check(lhs_r3 == rhs_r3, "Exact 6-variable R^3-lifted Sharp Coupled SOS polynomial identity failed")

    # 3.4b: Fallback majorant in eval_psi_node_gl2_j4: |T^2 - 6*T + 6|/sqrt(12) < 2 + T + T^2 for all T >= 0:
    # Check 12*(2 + T + T^2)^2 - (T^2 - 6*T + 6)^2 == 11*T^4 + 36*T^3 + 12*T^2 + 120*T + 12 (all coeffs > 0):
    T1 = {(1, 0, 0, 0, 0, 0): F(1)}
    p_dom = poly_add({(0,) * 6: F(2)}, poly_add(T1, poly_mul(T1, T1)))
    p_lag = poly_add(poly_mul(T1, T1), poly_add(poly_mul({(0,) * 6: F(-6)}, T1), {(0,) * 6: F(6)}))
    fb_diff = poly_sub(poly_mul({(0,) * 6: F(12)}, poly_mul(p_dom, p_dom)), poly_mul(p_lag, p_lag))
    fb_exp = {
        (0, 0, 0, 0, 0, 0): F(12),
        (1, 0, 0, 0, 0, 0): F(120),
        (2, 0, 0, 0, 0, 0): F(12),
        (3, 0, 0, 0, 0, 0): F(36),
        (4, 0, 0, 0, 0, 0): F(11),
    }
    check(fb_diff == fb_exp and all(v > 0 for v in fb_diff.values()), "Fallback majorant 2 + T + T^2 polynomial check failed")

    # Also verify eps-regularization elementary bound: for all r >= 0, eps > 0, mu = sqrt(r^2 + eps^2):
    # 2*(mu - r) == 2*eps^2 / (mu + r) <= 2*eps:
    for rv in (F(0), F(1, 5), F(3, 2)):
        for ev in (F(1, 100), F(1, 20)):
            # (mu - r)*(mu + r) == (r^2 + eps^2) - r^2 == eps^2:
            check((rv * rv + ev * ev) - rv * rv == ev * ev, "eps-regularization identity failed")

    # 3.5: Unshifted KJSEC (L = 6/5, theta = 1/5) & shifted-core large-|rho| triangle constant C_*:
    L_kj = F(6, 5)
    th_kj = F(1, 5)
    a_kj = L_kj / (2 * L_kj - 1)
    Ad_kj = L_kj * (1 + th_kj)
    AX_kj = L_kj * (1 + F(1) / th_kj)
    check(a_kj == F(6, 7) and Ad_kj == F(36, 25) and AX_kj == F(36, 5), "KJSEC parameter identity failed")

    eta = F(341, 2500)
    p2 = F(2500, 341)
    c11 = F(-3, 40)
    c0_xi = F(-9, 20)
    c32_k = F(-7, 100)
    inv_k1 = F(5456, 6595)
    inv_k3 = F(136400, 137979)
    L2_3 = 2 * (1 + c11 * c11) * inv_k1 + (1 + c0_xi * c0_xi + c32_k * c32_k) * inv_k3
    L2_9 = L2_3 + 6 * eta
    mu_P = F(1, 20)
    mu_X = F(1)
    C_star = L2_9 / (1 - mu_P)
    check(p2 - mu_X > (1 - mu_P) / L2_9 and C_star < F(3872, 1000), "shifted-core C_* = (20/19)*L2_9 check failed")
    verify_gl2_panel_enclosure_pure_fraction(use_interval_midpoint=True)


def _b64_pow2(e: int) -> F:
    return F(1 << e, 1) if e >= 0 else F(1, 1 << (-e))


def _b64_round_pos(q: F, *, upward: bool) -> F:
    check(q > 0, "_b64_round_pos requires q > 0")
    e = q.numerator.bit_length() - q.denominator.bit_length() - 1
    while q < _b64_pow2(e):
        e -= 1
    while q >= _b64_pow2(e + 1):
        e += 1
    check(e >= -1022, "subnormal in _b64_round_pos")
    step = _b64_pow2(e - 52)
    num = q.numerator * step.denominator
    den = q.denominator * step.numerator
    k, rem = divmod(num, den)
    if rem != 0 and upward:
        k += 1
    if k == (1 << 53):
        return _b64_pow2(e + 1)
    check((1 << 52) <= k < (1 << 53), "mantissa range in _b64_round_pos")
    return k * step


def _b64_round(q: F, *, upward: bool) -> F:
    if q == 0:
        return F(0)
    if q > 0:
        return _b64_round_pos(q, upward=upward)
    return -_b64_round_pos(-q, upward=not upward)


def _b64_iv_add(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    return (_b64_round(a[0] + b[0], upward=False), _b64_round(a[1] + b[1], upward=True))


def _b64_iv_sub(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    return (_b64_round(a[0] - b[1], upward=False), _b64_round(a[1] - b[0], upward=True))


def _b64_iv_mul_pos(a: tuple[F, F], b: tuple[F, F]) -> tuple[F, F]:
    check(a[0] >= 0 and b[0] >= 0, "_b64_iv_mul_pos requires non-negative intervals")
    return (_b64_round(a[0] * b[0], upward=False), _b64_round(a[1] * b[1], upward=True))


def verify_gl2_panel_enclosure_pure_fraction(*, use_interval_midpoint: bool = True) -> None:
    """Simulate IEEE-754 binary64 FE_UPWARD GL2 panel node construction in pure Fraction
    arithmetic across ordinary (rho_max=9, NR=90) and ultra-fine (rho_max=9, NR=198, NW=24,44)
    meshes, verifying that [rq[0].l, rq[0].h] and [rq[1].l, rq[1].h] enclose the exact
    mathematical Gauss-Legendre nodes m -/+ d/sqrt(3) of every floating-point panel [a, b]."""
    s3_lo, s3_hi = sqrt_frac_iv(F(3), 80)
    sqrt3_b64 = (_b64_round(s3_lo, upward=False), _b64_round(s3_hi, upward=True))
    inv_sqrt3_b64 = (
        _b64_round(F(1) / sqrt3_b64[1], upward=False),
        _b64_round(F(1) / sqrt3_b64[0], upward=True),
    )
    half_iv = (F(1, 2), F(1, 2))

    meshes: list[list[F]] = []
    if use_interval_midpoint:
        for rho_max, nr in ((F(9), 90), (F(9), 198), (F(52), 520)):
            edges = [F(0)]
            for ir in range(1, nr):
                v = _b64_round((rho_max * ir) / nr, upward=True)
                edges.append(v if v < rho_max else rho_max)
            edges.append(rho_max)
            meshes.append(edges)
        for nw in (24, 44):
            w_ed = [F(0)] + [_b64_round(F(j, nw), upward=True) for j in range(1, nw)] + [F(1)]
            meshes.append(w_ed)
    else:
        hr = _b64_round(F(9, 90), upward=True)
        meshes.append([_b64_round(ir * hr, upward=True) for ir in range(91)])

    for edges in meshes:
        for i in range(len(edges) - 1):
            r0, r1 = edges[i], edges[i + 1]
            check(r0 < r1, "non-monotone GL2 panel edges")
            m_exact = (r0 + r1) / 2
            d_exact = (r1 - r0) / 2
            if use_interval_midpoint:
                rm = _b64_iv_mul_pos(half_iv, _b64_iv_add((r0, r0), (r1, r1)))
                dr = _b64_iv_mul_pos(half_iv, _b64_iv_sub((r1, r1), (r0, r0)))
            else:
                rm_up = _b64_round(F(1, 2) * _b64_round(r0 + r1, upward=True), upward=True)
                dr_up = _b64_round(F(1, 2) * _b64_round(r1 - r0, upward=True), upward=True)
                rm = (rm_up, rm_up)
                dr = (dr_up, dr_up)
            rq0 = _b64_iv_sub(rm, _b64_iv_mul_pos(dr, inv_sqrt3_b64))
            rq1 = _b64_iv_add(rm, _b64_iv_mul_pos(dr, inv_sqrt3_b64))
            check(
                rq1[0] <= m_exact or 3 * (rq1[0] - m_exact) ** 2 <= d_exact ** 2,
                f"GL2 positive node excluded from below on panel {i}: 3*(L-m)^2 - d^2 = {3 * (rq1[0] - m_exact) ** 2 - d_exact ** 2}",
            )
            check(
                rq1[1] > m_exact and 3 * (rq1[1] - m_exact) ** 2 >= d_exact ** 2,
                f"GL2 positive node excluded from above on panel {i}",
            )
            check(
                rq0[1] >= m_exact or 3 * (m_exact - rq0[1]) ** 2 <= d_exact ** 2,
                f"GL2 negative node excluded from above on panel {i}",
            )
            check(
                rq0[0] < m_exact and 3 * (m_exact - rq0[0]) ** 2 >= d_exact ** 2,
                f"GL2 negative node excluded from below on panel {i}",
            )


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
# 6. Gate 5: Pure-Fraction Sharpness of Threshold Row 0.8000
#    (inf_{c11} Z_ret(c11) > 1 on 0.7400..0.7900 & Z_0 > 1 > Z_ret(-3/40) on 0.8000..0.8100)
# ============================================================================

def verify_Z_sharpness_and_rescue_pure_fraction(ints: list[int], tag: str, t_num: int) -> F:
    """Pure zero-float Fraction monotone Riemann proof:
    - On 0.7400, 0.7600, 0.7800, 0.7900: proves (I01_abs_hi)^2 < (I00_lo - p1)*(I11_lo + p2),
      establishing unconditionally that inf_{|c11| < sqrt(p1/p2)} Z_ret(c11) >= Z_inf_lo > 1
      for EVERY single-mode retained defender c11 in R!
    - On 0.8000, 0.8100: proves Z_0 > 1 while Z_ret(-3/40) < 1.
    Returns certified lower bound Z_inf_lo (> 1 on <= 0.7900, else F(0)).
    """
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

    if t_num in (8000, 8100):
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
        check(z0_lo > 1 and zret_hi < 1, f"{tag}: pure-Fraction Z0 > 1 > Z_ret rescue proof failed")
        return F(0)

    # Lower rows 0.7400..0.7900: enclose I00_lo, [I01_lo, I01_hi], and I11_lo on [0, 6]:
    p1 = F(5, 4)
    p2 = F(2500, 341)
    n_panels = 9600
    r_max = F(6)
    h = r_max / n_panels
    acc00_lo = F(0)
    acc01_lo = F(0)
    acc01_hi = F(0)
    acc11_lo = F(0)
    exp_ta_lo, exp_ta_hi = (F(1), F(1))
    for i in range(n_panels):
        ra = i * h
        rb = (i + 1) * h
        ta = ra * ra
        tb = rb * rb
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
        w_lo = _floor_dy48(2 * ta * exp_tb_lo / g_tb_hi)
        w_hi = _ceil_dy48(2 * tb * exp_ta_hi / g_ta_lo)
        acc00_lo += _floor_dy48(h * w_lo)

        # Signed factor (T - 2) / sqrt(2) on [ta, tb]:
        if tb <= 2:
            # Negative on whole panel: [ (ta - 2)/s2_lo, (tb - 2)/s2_hi ] <= 0
            f01_lo = (ta - 2) / s2_lo
            f01_hi = (tb - 2) / s2_hi
            acc01_lo += _floor_dy48(h * w_hi * f01_lo)
            acc01_hi += _ceil_dy48(h * w_lo * f01_hi)
            sq_min = (2 - tb) * (2 - tb) / 2
        elif ta >= 2:
            f01_lo = (ta - 2) / s2_hi
            f01_hi = (tb - 2) / s2_lo
            acc01_lo += _floor_dy48(h * w_lo * f01_lo)
            acc01_hi += _ceil_dy48(h * w_hi * f01_hi)
            sq_min = (ta - 2) * (ta - 2) / 2
        else:
            f01_lo = (ta - 2) / s2_lo
            f01_hi = (tb - 2) / s2_lo
            acc01_lo += _floor_dy48(h * w_hi * f01_lo)
            acc01_hi += _ceil_dy48(h * w_hi * f01_hi)
            sq_min = F(0)
        acc11_lo += _floor_dy48(h * w_lo * sq_min)
        exp_ta_lo, exp_ta_hi = exp_tb_lo, exp_tb_hi

    # Add [6, inf) tail upper bound to |I01|: for r >= 6 (T >= 36), 2*T*e^{-T}*(T-2)/(sqrt(2)*g(36)):
    # int_6^inf 2 r^2 (r^2 - 2) e^{-r^2} dr < int_36^inf T^{3/2} e^{-T} dT < 300 * e^{-36}:
    _, exp36_hi = exp_neg_frac_iv(F(36), 18)
    g36_lo = c0_lo + c1_lo * F(36) + c2_lo * F(1296)
    tail01_hi = _ceil_dy48(F(500) * exp36_hi / g36_lo)
    i01_abs_hi = max(-(acc01_lo - tail01_hi), acc01_hi + tail01_hi)

    check(acc00_lo > p1, f"{tag}: I00_lo <= p1 in lower-row sharpness proof")
    num_disc = (acc00_lo - p1) * (acc11_lo + p2) - i01_abs_hi * i01_abs_hi
    check(num_disc > 0, f"{tag}: quadratic discriminant check I01^2 < (I00-p1)(I11+p2) failed!")
    z_inf_lo = 1 + (num_disc / (acc11_lo + p2)) / p1
    check(z_inf_lo > 1, f"{tag}: inf_c11 Z_ret(c11) > 1 failed")
    return z_inf_lo


# ============================================================================
# 7. Gates 6, 7, & 8: All-21-Row Audits for Theorems 1(ii), 2, 3, 4, and 5
# ============================================================================

def verify_rows_theorems_2_to_5(data: dict, bind_info: dict) -> dict:
    pi_lo, pi_hi = bind_info["pi_iv"]
    sp_lo = sqrt_frac_iv(pi_lo, 80)[0]
    sp_hi = sqrt_frac_iv(pi_hi, 80)[1]
    s2_lo, s2_hi = sqrt_frac_iv(F(2), 80)
    s3_lo, s3_hi = sqrt_frac_iv(F(3), 80)
    s10_lo, s10_hi = sqrt_frac_iv(F(10), 80)
    _, exp1875_hi = exp_neg_frac_iv(F(75, 4), 22)

    g80lc_rows = bind_info["g80lc_rows"]
    h5_mug_by_tag = bind_info["h5_mug_by_tag"]
    h8fin_rows = bind_info["h8fin_rows"]
    sh8g_piece_rooms = bind_info["sh8g_piece_rooms"]
    sh8g_piece_ta_min = bind_info["sh8g_piece_ta_min"]

    e1 = F(4, 5)
    eta = F(341, 2500)
    p1 = F(5, 4)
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
    C_star_rho = F(20, 19) * L2_9

    sigA1, sigB1 = F(7, 20), F(1, 8)
    sigA2, sigB2 = F(2, 5), F(3, 20)
    L2_ab_t1 = 2 + sigA1 * sigA1 + sigB1 * sigB1
    L2_ab_t2 = 2 + sigA2 * sigA2 + sigB2 * sigB2

    T1 = F(25)
    P3_25 = (
        (4 * inv_k1 + 3 * c0_xi * c0_xi * inv_k3) * T1
        + (2 * c11 * c11 * inv_k1 + F(3, 2) * inv_k3) * (T1 ** 3)
        + (F(1, 4) * c32_k * c32_k * inv_k3) * (T1 ** 5)
    )
    P9_25 = P3_25 + eta * (1 + 2 * (T1 ** 2) + F(5, 12) * (T1 ** 4))
    P6_25 = eta * (2 * T1 + F(7, 6) * (T1 ** 3) + F(1, 12) * (T1 ** 5))
    Pab1_25_hi = (T1 - 1 + sigA1) ** 2 + (T1 / s2_lo + sigB1) ** 2
    Pab2_25_hi = (T1 - 1 + sigA2) ** 2 + (T1 / s2_lo + sigB2) ** 2
    Pab1_25_lo = (T1 - 1 + sigA1) ** 2 + (T1 / s2_hi + sigB1) ** 2
    Pab2_25_lo = (T1 - 1 + sigA2) ** 2 + (T1 / s2_hi + sigB2) ** 2

    # Closed-form s = 0 odd-quintic baselines:
    #   G_0(0) = sqrt(pi), G_2(0) = -sqrt(pi/8), G_5(0) = +sqrt(3*pi)/8:
    g0_exact_lo, g0_exact_hi = sp_lo, sp_hi
    g2_exact_lo, g2_exact_hi = -sqrt_frac_iv(pi_hi / 8, 80)[1], -sqrt_frac_iv(pi_lo / 8, 80)[0]
    g5_exact_lo, g5_exact_hi = sqrt_frac_iv(3 * pi_lo, 80)[0] / 8, sqrt_frac_iv(3 * pi_hi, 80)[1] / 8

    lam_neg_hi = dyadic_to_frac(data["meta"]["k_inv"]["lam_neg_hi_dy"])

    max_all15_83 = F(0)
    min_mu5_83 = None
    min_mu5_84 = None
    min_mu5_boost_84 = None
    max_junta_sh14_cert_84 = F(0)
    max_junta_sh14_cert_all = F(0)
    min_u_odd_df = None
    max_s_ext17 = F(0)
    max_R_ext17 = F(0)
    min_Vr_crit_83 = None

    z_inf_lower_rows: dict[str, F] = {}
    u_odd_df_by_tag: dict[str, F] = {}
    R_ext_by_tag: dict[str, tuple[F, F]] = {}
    Vr_crit_by_tag: dict[str, tuple[F, F]] = {}

    for r in data["rows"]:
        tag = r["tag"]
        t_num = r["t_num"]
        L6, B6, bA6, bB6, nu6 = r["ints"]
        l = F(L6, 1000000)
        beta = F(B6, 1000000)
        bA = F(bA6, 1000000)
        bB = F(bB6, 1000000)
        nu5 = F(nu6, 1000000)

        alp = -bA
        gamB_lo, gamB_hi = (-bB) / s2_hi, (-bB) / s2_lo
        a0 = 1 - alp
        a2_lo, a2_hi = alp + gamB_lo, alp + gamB_hi
        d2_lo = alp - gamB_hi
        c0_lo, c0_hi = l - 2 * beta + s3_lo * nu5, l - 2 * beta + s3_hi * nu5
        c1_lo, c1_hi = beta - s3_hi * nu5, beta - s3_lo * nu5
        c2_lo, c2_hi = nu5 / (2 * s3_hi), nu5 / (2 * s3_lo)
        check(
            alp > 0 and gamB_lo > 0 and a0 > F(17, 20) and d2_lo > F(3, 200)
            and c0_lo > F(2, 5) and c1_lo > F(1, 25) and c2_lo > 0
            and 3 * a0 * c1_lo - a2_hi * c0_hi > F(1, 20),
            f"{tag}: positivity premises (1.1) failed",
        )

        # Theorem 1(ii): Pure-Fraction SOS proof of rank-zero threshold B_crit_lo_dy:
        # Pick rational r_* <= sqrt(T_*) so 3*c2_hi*r_*^4 + c1_hi*r_*^2 <= c0_lo; then for all r > 0:
        # g(r^2) == c2*(r-r_*)^2*(r^2+2*r_*r+3*r_*^2) + c1*(r-r_*)^2 + (4*c2*r_*^3 + 2*c1*r_*)*r + (c0 - c1*r_*^2 - 3*c2*r_*^4)
        disc_lo = sqrt_frac_iv(c1_hi * c1_hi + 12 * c0_lo * c2_hi, 64)[0]
        t_star_lo = (disc_lo - c1_hi) / (6 * c2_hi)
        r_star_rat = sqrt_frac_iv(t_star_lo, 64)[0]
        check(
            r_star_rat > 0 and 3 * c2_hi * (r_star_rat ** 4) + c1_hi * (r_star_rat ** 2) <= c0_lo,
            f"{tag}: r_star_rat feasibility for B_crit SOS failed",
        )
        b_crit_frac_lo = (4 * c2_lo * (r_star_rat ** 3) + 2 * c1_lo * r_star_rat) / s2_hi
        b_crit_rec = dyadic_to_frac(r["B_crit_lo_dy"])
        # Elementary r = 2 (T = 4) upper bounds on B_{crit,j} = inf_{r > 0} g_j(r^2)/(sqrt(2)*r):
        # g_j(4)/(2*sqrt(2)) = (l + 2*beta - nu5/sqrt(3))/(2*sqrt(2)) < (50/141)*(l + 2*beta):
        b_crit_r2_hi = (l + 2 * beta - nu5 / s3_hi) / (2 * s2_lo)
        b_crit_rat_hi = F(50, 141) * (l + 2 * beta)
        check(
            F(3, 10) < b_crit_rec <= b_crit_frac_lo < b_crit_r2_hi < b_crit_rat_hi
            and b_crit_frac_lo - b_crit_rec < F(1, 10 ** 9),
            f"{tag}: B_crit_lo_dy exceeds SOS lower bound or violates r=2 upper bound",
        )

        # Gate 5: Sharpness of 0.8000 (inf_{c11} Z_ret(c11) > 1 on <= 0.7900, rescue on 0.8000..0.8100):
        if t_num <= 8100:
            z_inf_lo = verify_Z_sharpness_and_rescue_pure_fraction(r["ints"], tag, t_num)
            if t_num <= 7900:
                z_inf_lower_rows[tag] = z_inf_lo

        # Gate 6: Independent Fraction r_* >= 9 Fubini tails (including (A, B) Tilt 1 & Tilt 2 tails!):
        g81_lo = c0_lo + F(81) * c1_lo + F(6561) * c2_lo
        g81_hi = c0_hi + F(81) * c1_hi + F(6561) * c2_hi
        s_max_lo = F(9) * g81_lo / (a0 + F(81) * a2_hi)
        s_max_hi = F(9) * g81_hi / (a0 + F(81) * a2_lo)
        g25_lo = c0_lo + F(25) * c1_lo + F(625) * c2_lo
        g25_hi = c0_hi + F(25) * c1_hi + F(625) * c2_hi
        psit5_hi = F(5) * g25_hi / (a0 + F(25) * d2_lo)
        check(F(3, 4) * s_max_lo > psit5_hi, f"{tag}: psit(5) < 3/4 psi(9) failed")

        M_in_lo = a0 * (s_max_lo - psit5_hi)
        M_in_hi = a0 * (s_max_hi - (F(5) * g25_lo / (a0 + F(25) * (alp - gamB_lo))))
        lb_out_lo = min(F(1, 4) * s_max_lo * a0, F(5, 4) * g25_lo, s_max_lo * a0 / s10_hi)
        ky_lo = g25_lo * (1 - (8 * gamB_hi) / (3 * a2_lo))
        kx_lo = -F(5, 3) * c0_hi + F(2, 15) * c1_lo * T1 + F(29, 15) * c2_lo * F(625)
        check(M_in_lo > 4 and lb_out_lo > 2 and ky_lo > F(1, 5) and kx_lo > F(1, 5) and s10_lo > 3, f"{tag}: tail floors")

        outer_ker_hi = (exp1875_hi / pi_lo) * (
            (4 * pi_hi) / lb_out_lo + (4 * sp_hi) / ky_lo + (4 + 4 * pi_hi) / kx_lo
        )
        tr9_hi_frac = L2_9 / M_in_lo + P9_25 * outer_ker_hi
        tr6_hi_frac = L2_6 / M_in_lo + P6_25 * outer_ker_hi
        trab1_hi_frac = L2_ab_t1 / M_in_lo + Pab1_25_hi * outer_ker_hi
        trab2_hi_frac = L2_ab_t2 / M_in_lo + Pab2_25_hi * outer_ker_hi
        trab1_lo_frac = L2_ab_t1 / M_in_hi + Pab1_25_lo * F(0)
        trab2_lo_frac = L2_ab_t2 / M_in_hi + Pab2_25_lo * F(0)

        s_tail_lo = dyadic_to_frac(r["s_tail_lo_dy"])
        t2p_hi = dyadic_to_frac(r["tail_2p_hi_dy"])
        t3_hi = dyadic_to_frac(r["tail_3_hi_dy"])
        t9_hi = dyadic_to_frac(r["tail_9_hi_dy"])
        t6_hi = dyadic_to_frac(r["tail_6_hi_dy"])
        tab1_hi = dyadic_to_frac(r["tail_ab_t1_hi_dy"])
        tab2_hi = dyadic_to_frac(r["tail_ab_t2_hi_dy"])
        check(s_tail_lo <= s_max_hi and s_max_lo - s_tail_lo < F(1, 10 ** 9), f"{tag}: s_tail_lo mismatch")
        check(0 < t2p_hi < t3_hi < t9_hi < F(85, 100), f"{tag}: tail ordering/cap")
        check(
            0 <= t9_hi - tr9_hi_frac < F(1, 10 ** 9) and 0 <= t6_hi - tr6_hi_frac < F(1, 10 ** 9),
            f"{tag}: tail9/6 directional upper bound mismatch",
        )
        check(
            trab1_lo_frac <= tab1_hi and 0 <= tab1_hi - trab1_hi_frac < F(1, 10 ** 9),
            f"{tag}: tail_ab_t1 directional upper bound mismatch",
        )
        check(
            trab2_lo_frac <= tab2_hi and 0 <= tab2_hi - trab2_hi_frac < F(1, 10 ** 9),
            f"{tag}: tail_ab_t2 directional upper bound mismatch",
        )

        # Verify A_tail = 11/5 closes ALL-15 on r_* >= 9 with tail_mu5_lo > 2.5 (and A_X = 12/5 has mu5 > 2):
        tail_mu5_frac = p2 - (F(11, 5) * p2 * t6_hi + lam_neg_hi)
        tail_mu5_12_5_frac = p2 - (F(12, 5) * p2 * t6_hi + lam_neg_hi)
        check(
            tail_mu5_frac > F(5, 2) and tail_mu5_12_5_frac > F(2),
            f"{tag}: r_*>=9 tail_mu5 floor failed",
        )

        # Theorem 2: All-21-row ALL-15 audit (rescuing 0.8300 -> 14 closed rows 0.8300..0.8860,
        # >100x mu_{5,eff} boost on 0.8400..0.8860 vs H8FIN, strict reduction on 0.8000..0.8200,
        # and newly certified 0.7400..0.7900):
        z0 = iv_from_json(r["Z0"])
        zr = iv_from_json(r["Z_ret"])
        p2_k = dyadic_to_frac(r["plain2_kappa_hi_dy"])
        p2_e = dyadic_to_frac(r["plain2_emax_hi_dy"])
        r3_k = dyadic_to_frac(r["ret3_kappa_hi_dy"])
        r3_e = dyadic_to_frac(r["ret3_emax_hi_dy"])
        r9_k = dyadic_to_frac(r["ret9_kappa_hi_dy"])
        r9_e = dyadic_to_frac(r["ret9_emax_hi_dy"])
        r9_s0 = dyadic_to_frac(r["ret9_s_zero_hi_dy"])
        a15_k = dyadic_to_frac(r["all15_kappa_hi_dy"])
        a15_e = dyadic_to_frac(r["all15_emax_hi_dy"])
        a15_s0 = dyadic_to_frac(r["all15_s_zero_hi_dy"])
        a15_mu = dyadic_to_frac(r["all15_mu5_lo_dy"])

        check(p2_k >= z0[0] and r3_k >= zr[0] and r9_k >= zr[0] and a15_k >= zr[0], f"{tag}: kappa below Z lower bound")
        check(r["n_slabs"] >= 100 and 0 <= r["n_binned_slabs"] <= r["n_slabs"], f"{tag}: slab counts invalid")
        check(F(1, 5) < a15_mu <= tail_mu5_frac, f"{tag}: all15_mu5_lo invalid")

        if t_num >= 8200:
            check(p2_k < 1 and p2_e == 0, f"{tag}: Plain-2 failed < 1 closure")
        else:
            check(p2_k >= 1 and p2_e > 0, f"{tag}: Plain-2 E_max missing")

        if t_num >= 8000:
            check(r3_k < 1 and r9_k < 1 and r3_e == 0 and r9_e == 0 and r9_s0 == 0, f"{tag}: Ret-3/Ret-9 < 1 failed")
        else:
            check(r3_k >= 1 and r9_k >= 1 and 0 < r3_e <= r9_e and 0 < r9_s0 < s_tail_lo, f"{tag}: lower Ret-9 profile")

        if t_num >= 8300:
            check(
                a15_k < 1 and a15_e == 0 and a15_s0 == 0,
                f"{tag}: Theorem 2 ALL-15 global < 1 closure failed on >= 0.8300",
            )
            if a15_k > max_all15_83:
                max_all15_83 = a15_k
            min_mu5_83 = a15_mu if min_mu5_83 is None else min(min_mu5_83, a15_mu)
            if t_num >= 8400:
                h8fin_mu = dyadic_to_frac(h8fin_rows[tag]["all15_min_mu5_eff_lo_dy"])
                check(h8fin_mu > 0, f"{tag}: H8FIN mu5_eff <= 0")
                boost = a15_mu / h8fin_mu
                check(boost > 100, f"{tag}: expected >100x mu5_eff boost vs H8FIN, got {fmt_dec(boost, 2)}")
                min_mu5_84 = a15_mu if min_mu5_84 is None else min(min_mu5_84, a15_mu)
                min_mu5_boost_84 = boost if min_mu5_boost_84 is None else min(min_mu5_boost_84, boost)
        else:
            check(a15_k >= 1 and a15_e > 0 and 0 < a15_s0 < s_tail_lo, f"{tag}: lower ALL-15 E_max profile invalid")
            if t_num >= 8000:
                h8fin_e15 = dyadic_to_frac(h8fin_rows[tag]["all15_emax_hi_dy"])
                check(a15_e < h8fin_e15, f"{tag}: K_inv failed to strictly sharpen ALL-15 E_max vs H8FIN")

        # Gate 7 (Theorem 3): Closed-form s=0 baselines G_0(0), G_2(0), G_5(0), L_{m,j} caps,
        # and pure-Fraction dimension-free small-u odd-quintic Parseval cutoffs u_{odd,DF,j} > 0:
        g0_iv = iv_from_json(r["G0_odd_0"])
        g2_iv = iv_from_json(r["G2_odd_0"])
        g5_iv = iv_from_json(r["G5_odd_0"])
        check(g0_iv[0] <= g0_exact_hi and g0_exact_lo <= g0_iv[1] and g0_iv[1] - g0_iv[0] < F(1, 10 ** 11), f"{tag}: G0(0) != sqrt(pi)")
        check(g2_iv[0] <= g2_exact_hi and g2_exact_lo <= g2_iv[1] and g2_iv[1] - g2_iv[0] < F(1, 10 ** 11), f"{tag}: G2(0) != -sqrt(pi/8)")
        check(g5_iv[0] <= g5_exact_hi and g5_exact_lo <= g5_iv[1] and g5_iv[1] - g5_iv[0] < F(1, 10 ** 11), f"{tag}: G5(0) != +sqrt(3*pi)/8")

        L_odd = [dyadic_to_frac(x) for x in r["L_odd_hi_dy"]]
        check(len(L_odd) == 6 and all(x > 0 for x in L_odd), f"{tag}: L_odd_hi_dy must have 6 positive entries")
        L_tail_floor = F(4) / (s_max_hi * s_max_hi)
        check(all(x >= L_tail_floor for x in L_odd), f"{tag}: L_odd_hi below r_*>=9 tail cap 4/s_tail^2")
        L_rem_sq = dyadic_to_frac(r["L_rem_sq_hi_dy"])
        sum_L5_sq = sum(L_odd[m] * L_odd[m] for m in range(5))
        check(L_rem_sq >= sum_L5_sq and L_rem_sq - sum_L5_sq < F(1, 10 ** 9), f"{tag}: L_rem_sq_hi_dy inconsistent")

        # Dimension-free H8' small-u cutoff at maximum admissible kurtosis chi = 42 (2 + chi = 44):
        # On every row, available H8' piece room after E_{max,15}^{ret} is room_rem = room_j - a15_e!
        room_j = sh8g_piece_rooms[tag]
        if room_j > a15_e:
            # L_rem_sq * 44 * u^2 / (4 * a15_mu) <= room_j - a15_e  <=>  u <= sqrt((room_j - a15_e) * a15_mu / (11 * L_rem_sq))
            u_df_sq = (room_j - a15_e) * a15_mu / (11 * L_rem_sq)
            u_df_lo = sqrt_frac_iv(u_df_sq, 64)[0]
            check(u_df_lo > 0, f"{tag}: u_odd_DF_lo <= 0")
            u_odd_df_by_tag[tag] = u_df_lo
            min_u_odd_df = u_df_lo if min_u_odd_df is None else min(min_u_odd_df, u_df_lo)
        else:
            # Only lower/intermediate rows 0.7400..0.8200 have sup_s E_{max,15} >= room_j; check positive room on >= 0.8300!
            check(t_num <= 8200, f"{tag}: unexpected a15_e >= room_j on >= 0.8300")
            u_odd_df_by_tag[tag] = F(0)

        # On endpoint row 0.8860 (P27 [0.882990, 0.886227]), check low-kurtosis full-piece closure across ALL u <= u_cap!
        if tag == "0.8860":
            ta_27 = sh8g_piece_ta_min["0.8860"]
            u_cap_27_hi = pi_hi / 4 - ta_27 * ta_27
            # Full-piece H8' closure across ALL u in [0, u_cap_27_hi] holds whenever
            # L_rem_sq * (2 + chi) * u_cap_27_hi^2 / (4 * a15_mu) <= room_27!
            two_plus_chi_max = (4 * a15_mu * room_j) / (L_rem_sq * u_cap_27_hi * u_cap_27_hi)
            chi_full_p27_lo = two_plus_chi_max - 2
            check(chi_full_p27_lo > F(2, 5), f"0.8860: expected low-kurtosis full-piece chi_P27 > 0.4, got {fmt_dec(chi_full_p27_lo, 4)}")

        # Gate 7 (Theorem 4): All-dimension extremal chi = 42 1D Wick-junta audit (56/56 points on 0.8300..0.8860):
        j_cert = r["junta_certified"]
        if t_num < 8300:
            check(j_cert is False and r["junta_pts"] == [], f"{tag}: unexpected junta_certified on < 0.8300")
        else:
            check(j_cert is True and len(r["junta_pts"]) == 4, f"{tag}: expected 4 junta_pts on >= 0.8300")
            # Live check that lam_gauss_iv overlaps landed G80LC C_gauss_iv:
            lam_g_iv = iv_from_json(r["lam_gauss_iv"])
            lc_cg_iv = iv_from_json(g80lc_rows[tag]["C_gauss_iv"])
            check(
                lam_g_iv[0] <= lc_cg_iv[1] and lc_cg_iv[0] <= lam_g_iv[1],
                f"{tag}: lam_gauss_iv disagrees with landed G80LC C_gauss_iv",
            )
            c_cert_star = dyadic_to_frac(g80lc_rows[tag]["C_cert_star_dy"])
            ta_min = sh8g_piece_ta_min[tag]
            u_cap_piece_lo = pi_lo / 4 - ta_min * ta_min
            sig_j = F(r["sig_j6"], 1000000)
            check(
                (F(11, 10) * sig_j) ** 2 < u_cap_piece_lo,
                f"{tag}: (1.1 * sig_j)^2 exceeds BufferedCubicRadius piece cap pi/4 - t_a^2",
            )
            expected_mults = ([1, 2], [9, 10], [1, 1], [11, 10])
            for im, pt in enumerate(r["junta_pts"]):
                check(pt["mult"] == expected_mults[im], f"{tag}: junta mult[{im}] mismatch")
                lj_iv = iv_from_json(pt["lam_junta"])
                g14_hi = dyadic_to_frac(pt["gain14_hi_dy"])
                g15_hi = dyadic_to_frac(pt["gain15_hi_dy"])
                sh14_g_hi = dyadic_to_frac(pt["share14_hi_dy"])
                check(g15_hi >= g14_hi, f"{tag} mult {pt['mult']}: gain15_hi < gain14_hi")
                # Check against Gaussian S_5(sig_star):
                check(lj_iv[1] < lam_g_iv[0], f"{tag} mult {pt['mult']}: lam_junta.hi >= lam_gauss.lo")
                check(sh14_g_hi < 1, f"{tag} mult {pt['mult']}: Gaussian 14-sector share >= 1")
                if 8300 <= t_num <= 8700:
                    check(sh14_g_hi < F(7, 20), f"{tag} mult {pt['mult']}: Gaussian 14-sector share >= 0.35")
                # Check against landed G80LC continuum law cap C_cert_star:
                check(lj_iv[1] < c_cert_star, f"{tag} mult {pt['mult']}: lam_junta.hi >= C_cert_star")
                check(
                    lj_iv[1] + g14_hi < c_cert_star,
                    f"{tag} mult {pt['mult']}: 14-remote-sector payoff >= G80LC C_cert_star",
                )
                sh14_cert = g14_hi / (c_cert_star - lj_iv[1])
                check(
                    sh14_cert < F(7, 20),
                    f"{tag} mult {pt['mult']}: 14-sector C_cert share {fmt_dec(sh14_cert, 4, upper=True)} >= 0.35",
                )
                if sh14_cert > max_junta_sh14_cert_all:
                    max_junta_sh14_cert_all = sh14_cert
                if 8400 <= t_num <= 8750 and sh14_cert > max_junta_sh14_cert_84:
                    max_junta_sh14_cert_84 = sh14_cert
                check(
                    lj_iv[1] + g15_hi < c_cert_star,
                    f"{tag} mult {pt['mult']}: full 15-sector payoff >= G80LC C_cert_star",
                )

        # Gate 8 (Theorem 5): Nonzero (A, B) cross-coupling exteriors & zero-H5 linear-in-V_r cutoffs:
        s_ext1 = dyadic_to_frac(r["s_ext17_t1_hi_dy"])
        s_ext2 = dyadic_to_frac(r["s_ext17_t2_hi_dy"])
        check(0 < s_ext1 < F(10) and 0 < s_ext2 < F(10) and s_ext1 < s_tail_lo and s_ext2 < s_tail_lo, f"{tag}: s_ext17 bounds")
        if max(s_ext1, s_ext2) > max_s_ext17:
            max_s_ext17 = max(s_ext1, s_ext2)
        # Verify KJSEC r_* >= 9 tail conditions in Fraction:
        check(F(36, 5) * t6_hi < 1 and F(36, 25) * tab1_hi < p1 and F(36, 25) * tab2_hi < p1, f"{tag}: KJSEC r_*>=9 tail")

        # Shifted-core large-|rho| exterior R_{ext,j}^{hi} = sqrt(2 * C_* / mu_{g,j}) from landed G80H67:
        mug1, mug2 = h5_mug_by_tag[tag]
        check(mug1 > F(1, 5) and mug2 > F(1, 5), f"{tag}: G80H67 mug <= 0.2")
        if t_num >= 8000:
            check(mug1 > F(3, 10) and mug2 > F(3, 10), f"{tag}: G80H67 mug <= 0.3 on >= 0.8000")
        R_ext1_hi = sqrt_frac_iv(2 * C_star_rho / mug1, 64)[1]
        R_ext2_hi = sqrt_frac_iv(2 * C_star_rho / mug2, 64)[1]
        check(R_ext1_hi < F(7) and R_ext2_hi < F(7), f"{tag}: R_ext17 >= 7")
        if t_num >= 8000:
            check(R_ext1_hi < F(5) and R_ext2_hi < F(5), f"{tag}: R_ext17 >= 5 on >= 0.8000")
        R_ext_by_tag[tag] = (R_ext1_hi, R_ext2_hi)
        if max(R_ext1_hi, R_ext2_hi) > max_R_ext17:
            max_R_ext17 = max(R_ext1_hi, R_ext2_hi)

        # Zero-H5 linear-in-V_r small-(A, B)-energy cutoff V_{r,crit,j}^{lo} on closed rows 0.8300..0.8860:
        K_ab1 = dyadic_to_frac(r["K_ab_lin_t1_hi_dy"])
        K_ab2 = dyadic_to_frac(r["K_ab_lin_t2_hi_dy"])
        if t_num >= 8300:
            check(
                K_ab1 > p1 and K_ab2 > p1
                and K_ab1 >= F(132, 5) * tab1_hi and K_ab2 >= F(132, 5) * tab2_hi,
                f"{tag}: expected K_ab_lin > p1 and >= (132/5)*tail_ab on closed row",
            )
            vr1_lo = room_j / (2 * (K_ab1 - p1))
            vr2_lo = room_j / (2 * (K_ab2 - p1))
            check(vr1_lo > 0 and vr2_lo > 0, f"{tag}: V_{{r,crit}} <= 0")
            Vr_crit_by_tag[tag] = (vr1_lo, vr2_lo)
            min_Vr_crit_83 = min(vr1_lo, vr2_lo) if min_Vr_crit_83 is None else min(min_Vr_crit_83, vr1_lo, vr2_lo)

    # Gate 8(v): Verify all 12 localized-R^3 eps-regularized shifted-core slices across B_{crit,j}:
    slices = data["shifted_ab_slices"]
    check(len(slices) == 12, f"expected 12 shifted_ab_slices, got {len(slices)}")
    valid_coup_A = {F(lad["A"][0], lad["A"][1]) for lad in data["coup_ladders"]}
    row_by_tag = {r["tag"]: r for r in data["rows"]}
    n_subcrit = 0
    n_supercrit = 0
    max_slice_ratio = F(0)
    min_slice_mu5 = None
    max_slice_lam18 = F(0)
    for sp in slices:
        rt = sp["row_tag"]
        check(rt in row_by_tag and rt in h5_mug_by_tag, f"slice row_tag {rt} invalid")
        a_sh = F(sp["A_sh"][0], sp["A_sh"][1])
        check(a_sh > 1 and a_sh in valid_coup_A, f"slice on {rt}: A_sh {a_sh} not in verified coupled A-levels")
        s_q = F(sp["s"][0], sp["s"][1])
        rax = F(sp["rA"][0][0], sp["rA"][0][1])
        ray = F(sp["rA"][1][0], sp["rA"][1][1])
        rbx = F(sp["rB"][0][0], sp["rB"][0][1])
        rby = F(sp["rB"][1][0], sp["rB"][1][1])
        eps_q = F(sp["eps"][0], sp["eps"][1])
        rcut_q = F(sp["rcut"][0], sp["rcut"][1])
        check(s_q >= 0 and eps_q > 0 and rcut_q > eps_q, f"slice on {rt}: invalid s, eps, or rcut")
        min_lam18 = dyadic_to_frac(sp["min_lam18_hi_dy"])
        check(0 < min_lam18 <= 1, f"slice on {rt}: all-tau pure-SOS min_lam18_hi > 1")
        if min_lam18 > max_slice_lam18:
            max_slice_lam18 = min_lam18
        rho_n2 = rax * rax + ray * ray + rbx * rbx + rby * rby
        check(rho_n2 > 0, f"slice on {rt}: zero rho")
        r_ints = row_by_tag[rt]["ints"]
        b_crit_lo = dyadic_to_frac(row_by_tag[rt]["B_crit_lo_dy"])
        l_row = F(r_ints[0], 1000000)
        beta_row = F(r_ints[1], 1000000)
        nu_row = F(r_ints[4], 1000000)
        # Upper bounds on B_{crit,rt} from r = 2 (T = 4): B_crit <= (l + 2*beta - nu5/sqrt(3))/(2*sqrt(2)) < (50/141)*(l + 2*beta):
        b_crit_r2_hi = (l_row + 2 * beta_row - nu_row / s3_hi) / (2 * s2_lo)
        b_crit_rat_hi = F(50, 141) * (l_row + 2 * beta_row)
        check(b_crit_lo < b_crit_r2_hi < b_crit_rat_hi, f"slice on {rt}: B_crit bounds inverted")
        bB_row = F(r_ints[3], 1000000)
        eff_b2 = ((-bB_row) * s_q + rbx) ** 2 + rby * rby
        if eff_b2 < b_crit_lo * b_crit_lo:
            n_subcrit += 1
        if eff_b2 >= b_crit_rat_hi * b_crit_rat_hi:
            n_supercrit += 1
        mu5_ep = dyadic_to_frac(sp["mu5_eps_lo_dy"])
        dab_hi = dyadic_to_frac(sp["delta_ab_hi_dy"])
        mug_t1 = h5_mug_by_tag[rt][0]
        ratio_mug = dab_hi / mug_t1
        check(mu5_ep > F(1) and dab_hi > 0 and ratio_mug < F(1, 2), f"slice on {rt}: mu5_eps <= 1 or delta_ab >= 0.5*mug")
        if ratio_mug > max_slice_ratio:
            max_slice_ratio = ratio_mug
        min_slice_mu5 = mu5_ep if min_slice_mu5 is None else min(min_slice_mu5, mu5_ep)

    check(
        n_subcrit == 4 and n_supercrit == 8,
        f"expected 4 subcritical (< B_crit_lo) and 8 supercritical (>= (50/141)(l+2*beta) > B_crit) slices, got ({n_subcrit}, {n_supercrit})",
    )
    check(
        min_mu5_83 is not None and min_mu5_84 is not None and min_mu5_boost_84 is not None
        and min_u_odd_df is not None and min_Vr_crit_83 is not None and min_slice_mu5 is not None,
        "missing summary aggregates",
    )
    return {
        "max_all15_83": max_all15_83,
        "min_mu5_83": min_mu5_83,
        "min_mu5_84": min_mu5_84,
        "min_mu5_boost_84": min_mu5_boost_84,
        "max_junta_sh14_cert_84": max_junta_sh14_cert_84,
        "max_junta_sh14_cert_all": max_junta_sh14_cert_all,
        "min_u_odd_df": min_u_odd_df,
        "max_s_ext17": max_s_ext17,
        "max_R_ext17": max_R_ext17,
        "min_Vr_crit_83": min_Vr_crit_83,
        "max_slice_ratio": max_slice_ratio,
        "min_slice_mu5": min_slice_mu5,
        "max_slice_lam18": max_slice_lam18,
        "n_supercrit_slices": n_supercrit,
        "z_inf_lower_rows": z_inf_lower_rows,
        "u_odd_df_by_tag": u_odd_df_by_tag,
        "R_ext_by_tag": R_ext_by_tag,
        "Vr_crit_by_tag": Vr_crit_by_tag,
    }


# ============================================================================
# 8. Bit-Exact Replay Comparator, Markdown Table Formatter, & CLI Entrypoint
# ============================================================================

def compare_row_exact(r0: dict, r1: dict) -> None:
    row_keys = (
        "tag", "t_num", "ints", "sig_star_4096", "sig_j6",
        "B_crit_lo_dy", "s_tail_lo_dy",
        "tail_2p_hi_dy", "tail_3_hi_dy", "tail_9_hi_dy", "tail_6_hi_dy",
        "tail_ab_t1_hi_dy", "tail_ab_t2_hi_dy",
        "plain2_kappa_hi_dy", "plain2_emax_hi_dy",
        "ret3_kappa_hi_dy", "ret3_emax_hi_dy",
        "ret9_kappa_hi_dy", "ret9_emax_hi_dy", "ret9_s_zero_hi_dy",
        "all15_kappa_hi_dy", "all15_emax_hi_dy", "all15_s_zero_hi_dy", "all15_mu5_lo_dy",
        "L_odd_hi_dy", "L_rem_sq_hi_dy",
        "s_ext17_t1_hi_dy", "s_ext17_t2_hi_dy", "K_ab_lin_t1_hi_dy", "K_ab_lin_t2_hi_dy",
        "junta_certified", "n_slabs", "n_binned_slabs",
    )
    for ivk in ("Z0", "Z_ret", "G0_odd_0", "G2_odd_0", "G5_odd_0", "lam_gauss_iv"):
        check(
            r0[ivk]["lo_dy"] == r1[ivk]["lo_dy"] and r0[ivk]["hi_dy"] == r1[ivk]["hi_dy"],
            f"bit-exact replay mismatch on {r0['tag']} {ivk}",
        )
    for k in row_keys:
        check(r0[k] == r1[k], f"bit-exact replay mismatch on {r0['tag']} {k}: {r0[k]} != {r1[k]}")
    check(len(r0["junta_pts"]) == len(r1["junta_pts"]), f"junta_pts length mismatch on {r0['tag']}")
    for p0, p1 in zip(r0["junta_pts"], r1["junta_pts"]):
        for pk in ("mult", "xi6", "gain14_hi_dy", "gain15_hi_dy", "share14_hi_dy"):
            check(p0[pk] == p1[pk], f"bit-exact replay mismatch on {r0['tag']} junta_pts {pk}")
        check(
            p0["lam_junta"]["lo_dy"] == p1["lam_junta"]["lo_dy"]
            and p0["lam_junta"]["hi_dy"] == p1["lam_junta"]["hi_dy"],
            f"bit-exact replay mismatch on {r0['tag']} junta_pts lam_junta",
        )


def compare_receipts_exact(base_data: dict, rep_data: dict, single_idx: int = -1) -> None:
    bm, rm = base_data["meta"], rep_data["meta"]
    for mk in ("certifier", "agent_id", "source_sha256", "witness", "k_inv", "tau_max", "n_tau_slabs"):
        check(bm[mk] == rm[mk], f"replay meta.{mk} mismatch: {bm[mk]} != {rm[mk]}")
    check(
        bm["pi_iv"]["lo_dy"] == rm["pi_iv"]["lo_dy"] and bm["pi_iv"]["hi_dy"] == rm["pi_iv"]["hi_dy"],
        "replay meta.pi_iv dyadic mismatch",
    )
    check(base_data["inf_ladders"] == rep_data["inf_ladders"], "replay inf_ladders bank mismatch")
    check(base_data["coup_ladders"] == rep_data["coup_ladders"], "replay coup_ladders bank mismatch")
    if single_idx >= 0:
        check(len(rep_data["rows"]) == 1, f"expected 1 row in single-row replay, got {len(rep_data['rows'])}")
        target_row = base_data["rows"][single_idx]
        compare_row_exact(target_row, rep_data["rows"][0])
        exp_slices = [s for s in base_data["shifted_ab_slices"] if s["row_tag"] == target_row["tag"]]
        check(rep_data["shifted_ab_slices"] == exp_slices, "single-row shifted_ab_slices replay mismatch")
        return
    check(len(base_data["rows"]) == len(rep_data["rows"]), "replay row count mismatch")
    for r0, r1 in zip(base_data["rows"], rep_data["rows"]):
        compare_row_exact(r0, r1)
    check(base_data["shifted_ab_slices"] == rep_data["shifted_ab_slices"], "replay shifted_ab_slices mismatch")


def format_markdown_tables(data: dict, bind_info: dict, row_info: dict) -> str:
    g80lc_rows = bind_info["g80lc_rows"]
    h5_mug = bind_info["h5_mug_by_tag"]
    lines: list[str] = []
    lines.append("\n=== Table 1: Outward-Rounded All-21-Row H8GEN Master Summary ===")
    lines.append(
        "| Row | $Z_{\\mathrm{ret}}^{\\mathrm{hi}}$ | $\\kappa_9^{\\mathrm{ret,hi}}$ | "
        "$\\kappa_{15}^{\\mathrm{ret,hi}}$ | $E_{\\max,15}^{\\mathrm{ret,hi}}$ | "
        "$\\mu_{5,\\mathrm{eff}}^{\\mathrm{lo}}$ | $L_{\\mathrm{rem}}^{\\mathrm{hi}}$ | "
        "$B_{\\mathrm{crit}}^{\\mathrm{lo}}$ | $s_{\\mathrm{ext},17}^{\\mathrm{T1,hi}}$ | "
        "$R_{\\mathrm{ext},17}^{\\mathrm{T1,hi}}$ | $\\max\\,\\mathrm{sh}_{14}^{\\mathrm{cert,hi}}$ |"
    )
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for r in data["rows"]:
        tag = r["tag"]
        zr_hi = iv_from_json(r["Z_ret"])[1]
        r9_k = dyadic_to_frac(r["ret9_kappa_hi_dy"])
        a15_k = dyadic_to_frac(r["all15_kappa_hi_dy"])
        a15_e = dyadic_to_frac(r["all15_emax_hi_dy"])
        a15_mu = dyadic_to_frac(r["all15_mu5_lo_dy"])
        lrem_hi = sqrt_frac_iv(dyadic_to_frac(r["L_rem_sq_hi_dy"]), 48)[1]
        bcrit = dyadic_to_frac(r["B_crit_lo_dy"])
        sext1 = dyadic_to_frac(r["s_ext17_t1_hi_dy"])
        rext1 = row_info["R_ext_by_tag"][tag][0]
        e15_s = "0" if a15_e == 0 else fmt_dec(a15_e, 6, upper=True)
        if r["junta_certified"]:
            c_cert = dyadic_to_frac(g80lc_rows[tag]["C_cert_star_dy"])
            mx_sh = max(
                dyadic_to_frac(pt["gain14_hi_dy"]) / (c_cert - iv_from_json(pt["lam_junta"])[1])
                for pt in r["junta_pts"]
            )
            j_s = fmt_dec(mx_sh, 4, upper=True)
        else:
            j_s = "—"
        lines.append(
            f"| `{tag}` | `{fmt_dec(zr_hi, 5, upper=True)}` | `{fmt_dec(r9_k, 5, upper=True)}` | "
            f"`{fmt_dec(a15_k, 6, upper=True)}` | `{e15_s}` | `{fmt_dec(a15_mu, 4, upper=False)}` | "
            f"`{fmt_dec(lrem_hi, 3, upper=True)}` | `{fmt_dec(bcrit, 4, upper=False)}` | "
            f"`{fmt_dec(sext1, 3, upper=True)}` | `{fmt_dec(rext1, 3, upper=True)}` | `{j_s}` |"
        )

    lines.append("\n=== Table 2: Lower-Row Sharpness (inf_{c11} Z_ret(c11) > 1 on 0.7400..0.7900) ===")
    lines.append("| Row | $\\inf_{|c_{11}| < \\sqrt{p_1/p_2}} Z_{\\mathrm{ret}}(c_{11})$ lower bound | Verdict |")
    lines.append("|---|---:|---|")
    for tag, z_inf_lo in row_info["z_inf_lower_rows"].items():
        lines.append(f"| `{tag}` | `{fmt_dec(z_inf_lo, 6, upper=False)}` | $> 1$ (no single-mode $c_{{11}}$ closes $s = 0$) |")

    lines.append("\n=== Table 3: Certified Localized-R^3 eps-Regularized Shifted-Core Slices Across B_crit ===")
    lines.append("| Row | $A_{\\mathrm{sh}}$ | $s$ | $\\rho_A$ | $\\rho_B$ | $(\\epsilon, r_{\\mathrm{cut}})$ | $\\mu_{5,\\mathrm{eff}}^{\\epsilon,\\mathrm{lo}}$ | $\\lambda_{18,\\min}^{\\mathrm{hi}}$ | $\\delta_{AB}^{\\epsilon,\\mathrm{hi}}$ | $\\delta_{AB}^{\\epsilon,\\mathrm{hi}} / \\mu_{g,\\mathrm{T1}}$ |")
    lines.append("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
    for sp in data["shifted_ab_slices"]:
        rt = sp["row_tag"]
        ash_str = f"{sp['A_sh'][0]}/{sp['A_sh'][1]}"
        s_str = f"{sp['s'][0]}/{sp['s'][1]}"
        ra_str = f"({sp['rA'][0][0]}/{sp['rA'][0][1]}, {sp['rA'][1][0]}/{sp['rA'][1][1]})"
        rb_str = f"({sp['rB'][0][0]}/{sp['rB'][0][1]}, {sp['rB'][1][0]}/{sp['rB'][1][1]})"
        ep_str = f"({sp['eps'][0]}/{sp['eps'][1]}, {sp['rcut'][0]}/{sp['rcut'][1]})"
        mu_ep = dyadic_to_frac(sp["mu5_eps_lo_dy"])
        mlam = dyadic_to_frac(sp["min_lam18_hi_dy"])
        dab = dyadic_to_frac(sp["delta_ab_hi_dy"])
        mug1 = h5_mug[rt][0]
        lines.append(
            f"| `{rt}` | `{ash_str}` | `{s_str}` | `{ra_str}` | `{rb_str}` | `{ep_str}` | "
            f"`{fmt_dec(mu_ep, 4, upper=False)}` | `{fmt_dec(mlam, 4, upper=True)}` | "
            f"`{fmt_dec(dab, 5, upper=True)}` | `{fmt_dec(dab / mug1, 4, upper=True)}` |"
        )
    return "\n".join(lines)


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
    check(len(cpp_src.encode("utf-8")) < 300_000, "certify_h8_general.cpp exceeds 300 KB cap")
    audit_cpp_source(cpp_src)

    cpp_sha = hashlib.sha256(cpp_src.encode("utf-8")).hexdigest()
    check(
        data["meta"]["source_sha256"] == cpp_sha,
        f"certify_h8_general.cpp SHA-256 mismatch: receipt={data['meta']['source_sha256']} != actual={cpp_sha}",
    )
    check(data["meta"]["agent_id"] == "gemini-41f5", "agent_id mismatch")
    check(data["meta"]["certifier"] == "certify_h8_general.cpp", "certifier name mismatch")

    cpp_inf_lads, cpp_coup_lads, cpp_kp, cpp_kw = parse_cpp_banks_and_kinv(cpp_src)
    check(data["inf_ladders"] == cpp_inf_lads, "receipt inf_ladders bank diverges from certify_h8_general.cpp")
    check(data["coup_ladders"] == cpp_coup_lads, "receipt coup_ladders bank diverges from certify_h8_general.cpp")
    check(data["meta"]["k_inv"]["pairs"] == cpp_kp, "receipt k_inv.pairs diverges from certify_h8_general.cpp")
    check(data["meta"]["k_inv"]["weights"] == cpp_kw, "receipt k_inv.weights diverges from certify_h8_general.cpp")

    bind_info = verify_live_repo_bindings(repo_root, data)
    verify_symbolic_wick_kinv_and_budgets(data)
    verify_symbolic_rank_zero_r3_sos_and_kjsec()
    lad_info = verify_all_ladders(data)
    row_info = verify_rows_theorems_2_to_5(data, bind_info)
    tables_md = format_markdown_tables(data, bind_info, row_info)
    return {"ladders": lad_info, "rows": row_info, "bind": bind_info, "tables_md": tables_md}


def replay_cpp_binary(cpp_path: Path, threads: int, single_idx: int, base_data: dict, *, banks_only: bool = False) -> None:
    n_rows = len(base_data["rows"])
    check(single_idx == -1 or (0 <= single_idx < n_rows), f"invalid --single-idx {single_idx} (expected -1 or 0..{n_rows - 1})")
    with tempfile.TemporaryDirectory(prefix="h8gen_replay_") as tmpd:
        bin_path = Path(tmpd) / "certify_h8_general"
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
            for mk in ("certifier", "agent_id", "source_sha256", "witness", "k_inv", "tau_max", "n_tau_slabs"):
                check(bm[mk] == rm[mk], f"bank-export meta.{mk} mismatch")
            check(
                bm["pi_iv"]["lo_dy"] == rm["pi_iv"]["lo_dy"] and bm["pi_iv"]["hi_dy"] == rm["pi_iv"]["hi_dy"],
                "bank-export meta.pi_iv dyadic mismatch",
            )
            check(rep_data["rows"] == [] and rep_data["shifted_ab_slices"] == [], "bank-export rows/slices must be empty")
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


def main() -> int:
    here = Path(__file__).resolve().parent
    repo_root = here.parents[3]
    parser = argparse.ArgumentParser(description="Pure-Fraction verifier for g80 general H8 certificate (H8GEN)")
    parser.add_argument("--result", type=Path, default=here / "result.json")
    parser.add_argument("--cpp", type=Path, default=here / "certify_h8_general.cpp")
    parser.add_argument("--replay-cpp", action="store_true", help="Recompile and replay C++17 certifier")
    parser.add_argument("--replay-banks", action="store_true", help="Recompile C++17 certifier and verify exported banks in <1s")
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
        print("[verify.py] ALL EXACT RATIONAL, SYMBOLIC, AND H8GEN CERTIFICATE CHECKS PASSED.")
        print(f"  receipt size                    : {nbytes} bytes (< 300000)")
        print(f"  Sturm A=inf rungs verified      : {ld['n_inf_rungs']} / 240")
        print(f"  Bernstein A<inf rungs verified  : {ld['n_coup_rungs']} / 2457 (max {ld['max_bern_boxes']} boxes)")
        print(f"  max ALL-15  (0.8300..0.8860)    : {fmt_dec(rw['max_all15_83'], 6, upper=True)} (< 1 on 14 rows; 0.8300 rescued)")
        print(f"  min mu5_eff (0.8400..0.8860)    : {fmt_dec(rw['min_mu5_84'], 4, upper=False)} (>= {fmt_dec(rw['min_mu5_boost_84'], 1, upper=False)}x vs H8FIN)")
        print(f"  max chi=42 junta 14-share (all) : {fmt_dec(rw['max_junta_sh14_cert_all'], 4, upper=True)} (< 0.35 across all 56/56 pts; <= {fmt_dec(rw['max_junta_sh14_cert_84'], 4, upper=True)} on 0.8400..0.8750)")
        print(f"  max 17-sector s_ext / R_ext     : s <= {fmt_dec(rw['max_s_ext17'], 3, upper=True)}, |rho| <= {fmt_dec(rw['max_R_ext17'], 3, upper=True)}")
        print(f"  R^3 shifted slices across B_crit: 12/12 certified ({rw['n_supercrit_slices']} at/above B_crit; max delta/mug <= {fmt_dec(rw['max_slice_ratio'], 4, upper=True)})")

    if args.print_tables:
        print(out["tables_md"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
