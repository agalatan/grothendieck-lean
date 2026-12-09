#!/usr/bin/env python3
"""Agent-ID: gemini-41f5. Refs #624, #453.

Pure-stdlib exact rational (fractions.Fraction) verifier for global C^3 certificates
of the 2D Gaussian (A, B) secant inequality (ATK P2 / Hypothesis H5).

Design invariants:
  - Executes identically under `python3 -IB verify.py` and `python3 -IB -O verify.py`
    (AST-audited: zero `assert` statements, zero IEEE-754 floating-point literals/types/calls,
    zero `Decimal` imports/calls).
  - Audits `certify_ab_secant.cpp` for compile-time `-DNDEBUG` rejection, `FE_UPWARD`
    rounding enforcement, zero `<cmath>` / `<math.h>` headers, zero `libm` calls, and
    zero `strtod`/`atof`/`atoi` parsers, plus `nm -u` binary symbol audit on `--replay-cpp`.
  - Verifies cryptographic SHA-256 receipt binding (`cpp_sha256`, `input_sha256`),
    `agent_id == "gemini-41f5"`, and `< 300 KB` file-size discipline across code and sources.
  - Re-proves all Part A algebraic preconditions and all three analytic exteriors (`|rho| >= 8`,
    `r >= R_cut`, and `u_* >= 10 => s >= 24`) from scratch in exact rational arithmetic.
  - Verifies Part B (`u_* in [3, 10]` potential slabs), Part C (`u_* in [0, 3]` Hessian + cubic-Taylor
    origin ball), Part D (3D ray-convexity cube shells, step ratios, and exact quadratic discriminant),
    and Part E (4D adaptive AM-GM bulk cover).
  - Binds all 25 `g80` rows live against landed master receipts (`G80LC` `certificate.json`,
    `G80H67` `g80_cover_spec.json`, and `SH8G` `result.json`) and cross-checks `#624` `D*`
    Case I / `(T*nu)` / Case II against `fin_table.design.json` and `P2-ab-secant-margin.md`.
  - Formats all lower bounds with `fmt_dec_dn` and all upper bounds with `fmt_dec_up`.
"""

import argparse
import ast
from fractions import Fraction
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
from typing import Any

sys.dont_write_bytecode = True


class VerificationError(Exception):
    """Raised whenever any certificate, mathematical, AST, SHA-256, or provenance check fails."""


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


# ============================================================================
# 0. Python AST Hygiene Self-Audit (Zero `assert`, Zero floating-point, Zero `Decimal`)
# ============================================================================

_FORBIDDEN_PY_NAMES = frozenset({"fl" + "oat", "Dec" + "imal"})
_FORBIDDEN_PY_MODULES = frozenset({"dec" + "imal"})
_ALLOWED_CONST_TYPES = (int, str, bytes, bool, type(None), type(...))


def audit_python_ast(py_path: Path) -> None:
    require(py_path.is_file(), f"Missing Python file for AST audit: {py_path}")
    src = py_path.read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(py_path))
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise VerificationError(f"Forbidden assert statement in {py_path.name}:{node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value) not in _ALLOWED_CONST_TYPES:
            raise VerificationError(
                f"Forbidden non-exact literal ({type(node.value).__name__}) in {py_path.name}:{node.lineno}"
            )
        if isinstance(node, ast.Name) and node.id in _FORBIDDEN_PY_NAMES:
            raise VerificationError(f"Forbidden identifier {node.id!r} in {py_path.name}:{node.lineno}")
        if isinstance(node, ast.Attribute) and node.attr in _FORBIDDEN_PY_NAMES:
            raise VerificationError(f"Forbidden attribute {node.attr!r} in {py_path.name}:{node.lineno}")
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name.split(".")[0] in _FORBIDDEN_PY_MODULES:
                    raise VerificationError(f"Forbidden import {alias.name!r} in {py_path.name}:{node.lineno}")
        if isinstance(node, ast.ImportFrom):
            mod = (node.module or "").split(".")[0]
            if mod in _FORBIDDEN_PY_MODULES:
                raise VerificationError(f"Forbidden from-import {node.module!r} in {py_path.name}:{node.lineno}")
            for alias in node.names:
                if alias.name in _FORBIDDEN_PY_NAMES:
                    raise VerificationError(f"Forbidden imported symbol {alias.name!r} in {py_path.name}:{node.lineno}")


# ============================================================================
# 1. Exact Integer / Rational Primitives & Outward Decimal Formatting
# ============================================================================

def sha256_file(path: Path) -> str:
    require(path.is_file(), f"Missing file for SHA-256: {path}")
    h = hashlib.sha256()
    with path.open("rb") as f:
        while True:
            chunk = f.read(65536)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def isqrt_exact(n: int) -> int:
    require(isinstance(n, int) and not isinstance(n, bool) and n >= 0,
            f"isqrt_exact requires non-negative int, got {n!r}")
    if n < 2:
        return n
    x = 1 << ((n.bit_length() + 1) >> 1)
    while True:
        y = (x + n // x) >> 1
        if y >= x:
            return x
        x = y


def sqrt_rat_bracket(val: Fraction, scale_pow10: int = 20) -> tuple[Fraction, Fraction]:
    """Return exact rational (lo, hi) with 0 <= lo <= sqrt(val) <= hi and lo^2 <= val <= hi^2."""
    require(val >= 0, f"Negative argument to sqrt_rat_bracket: {val}")
    if val == 0:
        return Fraction(0), Fraction(0)
    scale = 10 ** scale_pow10
    scaled_num = val.numerator * (scale * scale)
    q = scaled_num // val.denominator
    lo_i = isqrt_exact(q)
    lo = Fraction(lo_i, scale)
    hi_q = (scaled_num + val.denominator - 1) // val.denominator
    hi_i = isqrt_exact(hi_q)
    if hi_i * hi_i < hi_q:
        hi_i += 1
    hi = Fraction(hi_i, scale)
    require(lo * lo <= val <= hi * hi, "sqrt_rat_bracket internal invariant failed")
    return lo, hi


def compute_pi_bracket() -> tuple[Fraction, Fraction]:
    """Prove rational [PI_LO, PI_HI] via Machin's formula pi/4 = 4*arctan(1/5) - arctan(1/239)."""
    def arctan_inv_bracket(m: int, terms: int = 10) -> tuple[Fraction, Fraction]:
        inv_m = Fraction(1, m)
        inv_m2 = inv_m * inv_m
        p = inv_m
        acc = Fraction(0)
        for k in range(terms):
            term = p / (2 * k + 1)
            if k % 2 == 0:
                acc += term
            else:
                acc -= term
            p *= inv_m2
        rem = p / (2 * terms + 1)
        return acc - rem, acc + rem

    a5_lo, a5_hi = arctan_inv_bracket(5, 10)
    a239_lo, a239_hi = arctan_inv_bracket(239, 6)
    pi_lo = 4 * (4 * a5_lo - a239_hi)
    pi_hi = 4 * (4 * a5_hi - a239_lo)
    require(Fraction(3141592653589, 10**12) < pi_lo < pi_hi < Fraction(3141592653590, 10**12),
            "Machin pi bracket sanity check failed")
    return pi_lo, pi_hi


PI_LO, PI_HI = compute_pi_bracket()
SQRT2_LO, SQRT2_HI = sqrt_rat_bracket(Fraction(2), 24)
SQRT3_LO, SQRT3_HI = sqrt_rat_bracket(Fraction(3), 24)
SQRT10_LO, SQRT10_HI = sqrt_rat_bracket(Fraction(10), 24)
require(SQRT2_LO * SQRT2_LO < 2 < SQRT2_HI * SQRT2_HI, "Invalid sqrt(2) bracket")
require(SQRT3_LO * SQRT3_LO < 3 < SQRT3_HI * SQRT3_HI, "Invalid sqrt(3) bracket")
require(SQRT10_LO * SQRT10_LO < 10 < SQRT10_HI * SQRT10_HI, "Invalid sqrt(10) bracket")


def exp_neg_upper(x: Fraction) -> Fraction:
    """Exact rational upper bound on exp(-x) for x >= 0 via e^u >= sum_{k=0}^8 u^k / k!."""
    require(x >= 0, f"exp_neg_upper requires x >= 0, got {x}")
    if x == 0:
        return Fraction(1)
    x_ceil = (x.numerator + x.denominator - 1) // x.denominator
    m = 1
    while m < x_ceil:
        m <<= 1
    u = x / m
    poly = Fraction(1)
    uk = Fraction(1)
    fact = 1
    for k in range(1, 9):
        uk *= u
        fact *= k
        poly += uk / fact
    require(poly > 1, "Invalid poly in exp_neg_upper")
    scale = 10 ** 18
    poly_lo = Fraction((poly.numerator * scale) // poly.denominator, scale)
    require(poly_lo >= 1 + u, "Truncated poly_lo too coarse in exp_neg_upper")
    inv_u = Fraction(1) / poly_lo
    cap = 10 ** 30
    res = Fraction(1)
    base = inv_u
    n = m
    while n > 0:
        if n & 1:
            prod = res * base
            res = Fraction((prod.numerator * cap + prod.denominator - 1) // prod.denominator, cap)
        n >>= 1
        if n > 0:
            sq = base * base
            base = Fraction((sq.numerator * cap + sq.denominator - 1) // sq.denominator, cap)
    return res


_HEX_RE = re.compile(r"^([+-]?)0[xX]([0-9a-fA-F]+)(?:\.([0-9a-fA-F]*))?[pP]([+-]?[0-9]+)$")
_RAT_RE = re.compile(r"^[+-]?[0-9]+(?:/[1-9][0-9]*)?$")
_SHA256_RE = re.compile(r"^[0-9a-f]{64}$")


def parse_hex_exact(s: Any) -> Fraction:
    """Parse an exact C++ hexfloat string into a Fraction with zero binary64 conversions."""
    require(isinstance(s, str), f"Expected hexfloat string, got {type(s).__name__}: {s!r}")
    m = _HEX_RE.match(s.strip())
    require(m is not None, f"Invalid or non-hexfloat number string: {s!r}")
    sign_s, int_hex, frac_hex, exp_dec = m.groups()
    frac_hex = frac_hex or ""
    mant = int(int_hex, 16) * (16 ** len(frac_hex)) + (int(frac_hex, 16) if frac_hex else 0)
    exp = int(exp_dec, 10) - 4 * len(frac_hex)
    if exp >= 0:
        val = Fraction(mant << exp, 1)
    else:
        val = Fraction(mant, 1 << (-exp))
    return -val if sign_s == "-" else val


def parse_rat_exact(s: Any) -> Fraction:
    require(isinstance(s, str), f"Expected rational string, got {type(s).__name__}: {s!r}")
    t = s.strip()
    require(_RAT_RE.match(t) is not None, f"Malformed rational string: {s!r}")
    return Fraction(t)


def parse_rat_pair_exact(pair: Any, ctx: str) -> Fraction:
    require(isinstance(pair, list) and len(pair) == 2, f"{ctx}: expected [num, den] pair, got {pair!r}")
    num, den = pair[0], pair[1]
    require(isinstance(num, int) and not isinstance(num, bool)
            and isinstance(den, int) and not isinstance(den, bool) and den > 0,
            f"{ctx}: invalid rational pair {pair!r}")
    return Fraction(num, den)


def fmt_dec_dn(f: Fraction, digits: int = 6) -> str:
    """Outward floor decimal formatting (rounded toward -infinity) for lower bounds."""
    unit = 10 ** digits
    if f >= 0:
        scaled = (f.numerator * unit) // f.denominator
        whole, frac = divmod(scaled, unit)
        return f"{whole}.{str(frac).zfill(digits)}"
    af = -f
    scaled = (af.numerator * unit + af.denominator - 1) // af.denominator
    whole, frac = divmod(scaled, unit)
    return f"-{whole}.{str(frac).zfill(digits)}"


def fmt_dec_up(f: Fraction, digits: int = 6) -> str:
    """Outward ceiling decimal formatting (rounded toward +infinity) for upper bounds."""
    unit = 10 ** digits
    if f >= 0:
        scaled = (f.numerator * unit + f.denominator - 1) // f.denominator
        whole, frac = divmod(scaled, unit)
        return f"{whole}.{str(frac).zfill(digits)}"
    af = -f
    scaled = (af.numerator * unit) // af.denominator
    if scaled == 0:
        return f"0.{'0' * digits}"
    whole, frac = divmod(scaled, unit)
    return f"-{whole}.{str(frac).zfill(digits)}"


# ============================================================================
# 2. C++17 Source & Compiled Binary `nm -u` Hygiene Audit
# ============================================================================

FORBIDDEN_CMATH_INC_RE = re.compile(r"#\s*include\s*<\s*(?:cmath|math\.h)\s*>")
FORBIDDEN_LIBM_CALL_RE = re.compile(
    r"\b(?:std::)?(?:sin|cos|tan|asin|acos|atan|atan2|sinh|cosh|tanh|asinh|acosh|atanh|"
    r"exp|exp2|expm1|log|log2|log10|log1p|pow|cbrt|hypot|erf|erfc|tgamma|lgamma|"
    r"ldexp|frexp|sqrt|nextafter|fabs|isnan|isfinite)\s*\("
)
FORBIDDEN_PARSE_CALL_RE = re.compile(
    r"\b(?:std::)?(?:strtod|strtof|strtold|atof|atoi|atol|atoll|stod|stof|stold)\s*\("
)
FORBIDDEN_NM_SYMS = frozenset({
    "sin", "cos", "tan", "asin", "acos", "atan", "atan2",
    "sinh", "cosh", "tanh", "asinh", "acosh", "atanh",
    "exp", "exp2", "expm1", "log", "log2", "log10", "log1p",
    "pow", "cbrt", "hypot", "erf", "erfc", "tgamma", "lgamma",
    "ldexp", "frexp", "sqrt", "nextafter", "fabs",
    "sinf", "cosf", "tanf", "expf", "logf", "powf", "sqrtf", "nextafterf",
    "strtod", "strtof", "strtold", "atof", "atoi", "atol", "atoll",
})


def strip_cpp_comments_and_strings(src: str) -> str:
    out: list[str] = []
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


def verify_cpp_source_hygiene(cpp_path: Path) -> None:
    require(cpp_path.is_file(), f"Missing C++ certifier source: {cpp_path}")
    raw = cpp_path.read_text(encoding="utf-8")
    stripped = strip_cpp_comments_and_strings(raw)
    require(FORBIDDEN_CMATH_INC_RE.search(stripped) is None,
            f"Forbidden <cmath>/<math.h> header include in {cpp_path.name}")
    require(re.search(r"#\s*ifdef\s+NDEBUG\s*\n\s*#\s*error", stripped) is not None,
            "C++ certifier must reject -DNDEBUG at compile time")
    require("FE_UPWARD" in stripped and "fesetround(FE_UPWARD)" in stripped
            and "fegetround() != FE_UPWARD" in stripped,
            "C++ certifier must enforce and verify FE_UPWARD rounding")
    m_libm = FORBIDDEN_LIBM_CALL_RE.search(stripped)
    require(m_libm is None,
            f"Forbidden libm/cmath call in {cpp_path.name}: {m_libm.group(0) if m_libm else ''}")
    m_parse = FORBIDDEN_PARSE_CALL_RE.search(stripped)
    require(m_parse is None,
            f"Forbidden C numeric parser call in {cpp_path.name}: {m_parse.group(0) if m_parse else ''}")


def verify_binary_nm_hygiene(bin_path: Path) -> None:
    nm_bin = shutil.which("nm")
    require(nm_bin is not None, "nm utility not found on PATH")
    proc = subprocess.run([nm_bin, "-u", str(bin_path)], capture_output=True, text=True, check=False)
    require(proc.returncode == 0, f"nm -u failed on {bin_path}:\n{proc.stderr}")
    for line in proc.stdout.splitlines():
        parts = line.strip().split()
        if not parts:
            continue
        sym = parts[-1].split("@", 1)[0]
        if sym.startswith("_") and not sym.startswith("__") and not sym.startswith("_Z"):
            sym = sym[1:]
        require(sym not in FORBIDDEN_NM_SYMS,
                f"Forbidden undefined libm/parser symbol in compiled binary {bin_path.name}: {sym}")


# ============================================================================
# 3. Part A: Exact Rational Foundations & Analytic Exteriors
# ============================================================================

def psi_lower(u: Fraction, c0_lo: Fraction, c1_lo: Fraction, c2_lo: Fraction,
              a0: Fraction, a2_hi: Fraction) -> Fraction:
    t = u * u
    return u * (c0_lo + c1_lo * t + c2_lo * t * t) / (a0 + a2_hi * t)


def psi_upper(u: Fraction, c0_hi: Fraction, c1_hi: Fraction, c2_hi: Fraction,
              a0: Fraction, a2_lo: Fraction) -> Fraction:
    t = u * u
    return u * (c0_hi + c1_hi * t + c2_hi * t * t) / (a0 + a2_lo * t)


def verify_part_a_and_exteriors(row: dict[str, Any], u_pot_cut: Fraction, u_tail_cut: Fraction,
                                s_tail: Fraction, r_amp: Fraction) -> dict[str, Fraction]:
    rid = row.get("id", "<unknown>")
    eps1 = parse_rat_exact(row["eps1"])
    eta = parse_rat_exact(row["eta"])
    sA = parse_rat_exact(row["sigma_A"])
    sB = parse_rat_exact(row["sigma_B"])
    l = parse_rat_exact(row["l"])
    beta = parse_rat_exact(row["beta"])
    bA = parse_rat_exact(row["b_A"])
    bB = parse_rat_exact(row["b_B"])
    nu_lo = parse_rat_exact(row["nu_lo"])
    nu_hi = parse_rat_exact(row["nu_hi"])
    mu0_t = parse_rat_exact(row["mu0_target"])
    b_t = parse_rat_exact(row["b_target"])
    mug_t = parse_rat_exact(row["mu_glob_target"])

    require(eps1 > 0 and eta > 0, f"[{rid}] eps1 and eta must be positive")
    p1 = Fraction(1) / eps1
    require(Fraction(0) <= sA <= 1 and abs(sB) <= 1, f"[{rid}] sigma_A in [0,1], |sigma_B| <= 1 required")
    require(0 < nu_lo <= nu_hi, f"[{rid}] Invalid [nu_lo, nu_hi]")
    require(b_t >= 0 and 0 < mug_t <= mu0_t, f"[{rid}] Invalid margin target parameters")
    require(b_t > 0 or mu0_t == mug_t, f"[{rid}] b_target == 0 requires mu0_target == mu_glob_target")

    # 1. Exact rational positivity of 1 - a_A, a_A - |a_B|, and 3 a_A - 5 |a_B|:
    aA = -bA
    require(aA > 0, f"[{rid}] Requires a_A = -b_A > 0")
    a0 = 1 - aA
    require(a0 > 0, f"[{rid}] Fails 1 - a_A > 0")
    require(18 * aA * aA > 25 * bB * bB, f"[{rid}] Fails 3*a_A - 5*|a_B| > 0")
    aB_lo = (-bB) / SQRT2_HI if (-bB) >= 0 else (-bB) / SQRT2_LO
    aB_hi = (-bB) / SQRT2_LO if (-bB) >= 0 else (-bB) / SQRT2_HI
    abs_aB_hi = abs(bB) / SQRT2_LO
    d2_lo = aA - abs_aB_hi
    require(d2_lo > 0, f"[{rid}] Fails d_2 = a_A - |a_B| > 0")
    a2_lo = aA + aB_lo
    a2_hi = aA + aB_hi
    require(a2_lo > 0, f"[{rid}] Fails a_2 = a_A + a_B > 0")

    # 2. Positivity of g(T) = c_0 + c_1 T + c_2 T^2 and sextic numerator N_6 across [nu_lo, nu_hi]:
    c0_lo = l - 2 * beta + SQRT3_LO * nu_lo
    c0_hi = l - 2 * beta + SQRT3_HI * nu_hi
    c1_lo = beta - SQRT3_HI * nu_hi
    c1_hi = beta - SQRT3_LO * nu_lo
    c2_lo = nu_lo / (2 * SQRT3_HI)
    c2_hi = nu_hi / (2 * SQRT3_LO)
    require(c0_lo > 0 and c1_lo > 0 and c2_lo > 0, f"[{rid}] Fails c_0, c_1, c_2 > 0 on [nu_lo, nu_hi]")

    n6_0 = a0 * c0_lo
    n6_1 = 3 * a0 * c1_lo - a2_hi * c0_hi
    n6_2 = 5 * a0 * c2_lo + a2_lo * c1_lo
    n6_3 = 3 * a2_lo * c2_lo
    require(n6_0 > 0 and n6_1 > 0 and n6_2 > 0 and n6_3 > 0,
            f"[{rid}] Sextic derivative numerator N_6 is not strictly positive")

    # 3. Amplitude exterior ||rho||_2 >= r_amp = 8 for ALL w in C:
    lmin_C = p1 - sA * sA - sB * sB
    mu_at_ramp = max(mu0_t - b_t * r_amp, mug_t)
    lhs_amp = (lmin_C - mu_at_ramp) * r_amp
    require(lhs_amp > 0 and lhs_amp * lhs_amp > 16 * (1 + sA * sA + sB * sB),
            f"[{rid}] Amplitude exterior ||rho|| >= {r_amp} fails Parseval inequality")

    # 4. Outer radial tail dominance preconditions:
    require(u_pot_cut == 3 and u_tail_cut == 10 and s_tail == 24 and r_amp == 8,
            f"[{rid}] Unexpected global cutoff constants")
    require(psi_lower(Fraction(9), c0_lo, c1_lo, c2_lo, a0, a2_hi)
            >= 2 * psi_upper(Fraction(3), c0_hi, c1_hi, c2_hi, a0, a2_lo),
            f"[{rid}] Radial tail dominance failed at R_cut=12 on [0, 3]")
    require(psi_lower(Fraction(22), c0_lo, c1_lo, c2_lo, a0, a2_hi)
            >= 2 * psi_upper(Fraction(10), c0_hi, c1_hi, c2_hi, a0, a2_lo),
            f"[{rid}] Radial tail dominance failed at R_cut=32 on [3, 10]")

    # 5. Large-shift analytic exterior u_* >= 10 => s = psi_nu(u_*) >= s_tail = 24:
    psi_10_lo = psi_lower(u_tail_cut, c0_lo, c1_lo, c2_lo, a0, a2_hi)
    require(psi_10_lo >= s_tail, f"[{rid}] Fails psi(10) >= {s_tail}: got {fmt_dec_dn(psi_10_lo)}")

    g9_hi = c0_hi + 9 * c1_hi + 81 * c2_hi
    Y_in = s_tail * a0 - 3 * g9_hi
    require(Y_in > 0, f"[{rid}] Large-shift Zone 1 inner lower bound Y_in <= 0")
    P_z1 = 2 * (1 + sA * sA + sB * sB) / Y_in

    require(Fraction(24) / SQRT10_HI >= Fraction(18, 5), "Sanity: 24/sqrt(10) < 18/5")
    P_z2 = (2 * Fraction(205) * exp_neg_upper(Fraction(9))) / (Fraction(18, 5) * a0)

    T_cone = Fraction(30)
    g_tc_hi = c0_hi + T_cone * c1_hi + T_cone * T_cone * c2_hi
    rhs_cone = Fraction(3, 4) * s_tail * (a0 + a2_lo * T_cone)
    require(T_cone * g_tc_hi * g_tc_hi < rhs_cone * rhs_cone,
            f"[{rid}] Cone threshold T_cone={T_cone} not reached")

    g_tc_lo = c0_lo + T_cone * c1_lo + T_cone * T_cone * c2_lo
    kappa_y = min(Fraction(1), (3 * aA - 5 * abs_aB_hi) / (3 * a2_hi))
    require(kappa_y > 0, f"[{rid}] kappa_y <= 0 in large-shift cone")
    B0 = kappa_y * g_tc_lo
    kappa_x = -Fraction(5, 3) * c0_hi + Fraction(2, 15) * c1_lo * T_cone + Fraction(29, 15) * c2_lo * T_cone * T_cone
    require(kappa_x > 0, f"[{rid}] kappa_x <= 0 in large-shift cone")

    _, sqrt_2pi_hi = sqrt_rat_bracket(2 * PI_HI, 16)
    fubini_factor = sqrt_2pi_hi * (Fraction(2) / kappa_x + sqrt_2pi_hi) + Fraction(8) / (kappa_x * B0)
    P_z3 = (Fraction(2) / PI_LO) * (2 * T_cone * T_cone + 3) * exp_neg_upper(T_cone / 2) * fubini_factor

    P_tail_total = P_z1 + P_z2 + P_z3
    require(lmin_C - mu0_t > P_tail_total,
            f"[{rid}] Large-shift exterior s >= 24 failed: P_tail={fmt_dec_up(P_tail_total)} >= {fmt_dec_dn(lmin_C - mu0_t)}")

    return {
        "p1": p1,
        "sA": sA,
        "sB": sB,
        "nu_lo": nu_lo,
        "nu_hi": nu_hi,
        "mu0_t": mu0_t,
        "b_t": b_t,
        "mug_t": mug_t,
        "C00": p1 - sA * sA,
        "C01": -(sA * sB),
        "C11": p1 - sB * sB,
        "lmin_C": lmin_C,
        "c1_lo": c1_lo,
        "P_tail": P_tail_total,
    }


# ============================================================================
# 4. Parts B, C, D, E: Slab & Tree Receipt Verification
# ============================================================================

def parse_sym2(arr: Any, ctx: str) -> tuple[Fraction, Fraction, Fraction, Fraction, Fraction, Fraction]:
    require(isinstance(arr, list) and len(arr) == 6, f"{ctx}: expected 6-element Sym2 array")
    a00_l, a00_h, a01_l, a01_h, a11_l, a11_h = (parse_hex_exact(x) for x in arr)
    require(a00_l <= a00_h and a01_l <= a01_h and a11_l <= a11_h, f"{ctx}: inverted interval in Sym2")
    return a00_l, a00_h, a01_l, a01_h, a11_l, a11_h


def require_sym2_psd_strict(c00: Fraction, c01: Fraction, c11: Fraction,
                            sym: tuple[Fraction, Fraction, Fraction, Fraction, Fraction, Fraction],
                            shift: Fraction, ctx: str) -> None:
    _, a00_h, a01_l, a01_h, _, a11_h = sym
    d00 = c00 - shift - a00_h
    d11 = c11 - shift - a11_h
    require(d00 > 0 and d11 > 0, f"{ctx}: non-positive diagonal in Sylvester PSD check")
    off = max(abs(c01 - a01_l), abs(c01 - a01_h))
    require(d00 * d11 > off * off, f"{ctx}: non-positive determinant in Sylvester PSD check")


def require_sym2_psd_weak(c00: Fraction, c01: Fraction, c11: Fraction,
                          sym: tuple[Fraction, Fraction, Fraction, Fraction, Fraction, Fraction],
                          shift: Fraction, ctx: str) -> None:
    _, a00_h, a01_l, a01_h, _, a11_h = sym
    d00 = c00 - shift - a00_h
    d11 = c11 - shift - a11_h
    require(d00 >= 0 and d11 >= 0, f"{ctx}: negative diagonal in Sylvester PSD mu0_lo check")
    off = max(abs(c01 - a01_l), abs(c01 - a01_h))
    require(d00 * d11 >= off * off, f"{ctx}: negative determinant in Sylvester PSD mu0_lo check")


def verify_row_certificate(row: dict[str, Any], u_pot_cut: Fraction, u_tail_cut: Fraction,
                           s_tail: Fraction, r_amp: Fraction) -> dict[str, Any]:
    rid = row.get("id", "<unknown>")
    meta = verify_part_a_and_exteriors(row, u_pot_cut, u_tail_cut, s_tail, r_amp)
    c00, c01, c11 = meta["C00"], meta["C01"], meta["C11"]
    mu0_t, b_t, mug_t, c1_lo = meta["mu0_t"], meta["b_t"], meta["mug_t"], meta["c1_lo"]

    enc = row.get("mu0_enclosure")
    require(isinstance(enc, list) and len(enc) == 2, f"[{rid}] Missing mu0_enclosure")
    mu0_lo, mu0_hi = parse_hex_exact(enc[0]), parse_hex_exact(enc[1])
    require(mu0_t <= mu0_lo <= mu0_hi,
            f"[{rid}] mu0_enclosure [{fmt_dec_dn(mu0_lo)}, {fmt_dec_up(mu0_hi)}] fails mu0_target={fmt_dec_dn(mu0_t)}")
    require(meta["lmin_C"] - mu0_lo > meta["P_tail"],
            f"[{rid}] Large-shift exterior fails Theorem 1(1) mu0_lo: P_tail >= lmin_C - mu0_lo")

    subcerts = row.get("nu_subcerts")
    require(isinstance(subcerts, list) and len(subcerts) >= 1, f"[{rid}] Missing nu_subcerts")
    first_nua = parse_hex_exact(subcerts[0]["nu_a"])
    last_nub = parse_hex_exact(subcerts[-1]["nu_b"])
    require(first_nua <= meta["nu_lo"] and last_nub >= meta["nu_hi"],
            f"[{rid}] nu_subcerts [{first_nua}, {last_nub}] does not cover [{meta['nu_lo']}, {meta['nu_hi']}]")

    sum_3d = 0
    sum_4d = 0

    for si, sc in enumerate(subcerts):
        nua = parse_hex_exact(sc["nu_a"])
        nub = parse_hex_exact(sc["nu_b"])
        require(nua <= nub, f"[{rid}] subcert {si}: nu_a > nu_b")
        if si > 0:
            prev_nub = parse_hex_exact(subcerts[si - 1]["nu_b"])
            require(nua == prev_nub, f"[{rid}] Gap between nu_subcerts {si-1} and {si}")

        # --- Part C: ori_slabs covering [0, 3] ---
        ori_slabs = sc.get("ori_slabs")
        require(isinstance(ori_slabs, list) and len(ori_slabs) >= 1, f"[{rid}] Empty ori_slabs")
        parsed_ori = []
        for oi, os_item in enumerate(ori_slabs):
            require(isinstance(os_item, list) and len(os_item) == 7, f"[{rid}] Malformed ori_slab {oi}")
            ul = parse_hex_exact(os_item[0])
            uh = parse_hex_exact(os_item[1])
            require(ul < uh, f"[{rid}] ori_slab {oi}: ul >= uh")
            if oi == 0:
                require(ul == 0, f"[{rid}] ori_slabs must start at 0, got {ul}")
            else:
                require(ul == parsed_ori[-1][1], f"[{rid}] Gap in ori_slabs at index {oi}")
            m_re = parse_sym2(os_item[2], f"[{rid}] ori_slab {oi} M_re")
            m_im = parse_sym2(os_item[3], f"[{rid}] ori_slab {oi} M_im")
            b_cub_hi = parse_hex_exact(os_item[4])
            s0_valid_lo = parse_hex_exact(os_item[5])
            s0 = parse_hex_exact(os_item[6])
            require(b_cub_hi >= 0 and 0 < s0 <= s0_valid_lo,
                    f"[{rid}] ori_slab {oi}: invalid (B_cub_hi, s0_valid_lo, s0)")
            require(s0_valid_lo * s0_valid_lo <= 2 * c1_lo * c1_lo,
                    f"[{rid}] ori_slab {oi}: s0_valid_lo exceeds sqrt(2)*c1(nu_hi)")
            require(mu0_t - b_t * s0 >= mug_t,
                    f"[{rid}] ori_slab {oi}: mu0_target - b_target * s0 < mu_glob_target")
            excess_b = max(Fraction(0), b_cub_hi - b_t)
            shift = mu0_t + excess_b * s0
            require_sym2_psd_strict(c00, c01, c11, m_re, shift, f"[{rid}] ori_slab {oi} M_re")
            require_sym2_psd_strict(c00, c01, c11, m_im, shift, f"[{rid}] ori_slab {oi} M_im")
            require_sym2_psd_weak(c00, c01, c11, m_re, mu0_lo, f"[{rid}] ori_slab {oi} M_re mu0_lo")
            require_sym2_psd_weak(c00, c01, c11, m_im, mu0_lo, f"[{rid}] ori_slab {oi} M_im mu0_lo")
            parsed_ori.append((ul, uh, s0))
        require(parsed_ori[-1][1] == u_pot_cut, f"[{rid}] ori_slabs must end at {u_pot_cut}")

        # --- Part B: pot_slabs covering [3, 10] ---
        pot_slabs = sc.get("pot_slabs")
        require(isinstance(pot_slabs, list) and len(pot_slabs) >= 1, f"[{rid}] Empty pot_slabs")
        prev_uh = u_pot_cut
        for pi_idx, ps_item in enumerate(pot_slabs):
            require(isinstance(ps_item, list) and len(ps_item) == 4, f"[{rid}] Malformed pot_slab {pi_idx}")
            ul = parse_hex_exact(ps_item[0])
            uh = parse_hex_exact(ps_item[1])
            require(ul == prev_uh and ul < uh, f"[{rid}] Contiguity error in pot_slabs at {pi_idx}")
            p_re = parse_sym2(ps_item[2], f"[{rid}] pot_slab {pi_idx} P_re")
            p_im = parse_sym2(ps_item[3], f"[{rid}] pot_slab {pi_idx} P_im")
            require_sym2_psd_strict(c00, c01, c11, p_re, mu0_t, f"[{rid}] pot_slab {pi_idx} P_re")
            require_sym2_psd_strict(c00, c01, c11, p_im, mu0_t, f"[{rid}] pot_slab {pi_idx} P_im")
            require_sym2_psd_weak(c00, c01, c11, p_re, mu0_lo, f"[{rid}] pot_slab {pi_idx} P_re mu0_lo")
            require_sym2_psd_weak(c00, c01, c11, p_im, mu0_lo, f"[{rid}] pot_slab {pi_idx} P_im mu0_lo")
            prev_uh = uh
        require(prev_uh == u_tail_cut, f"[{rid}] pot_slabs must end at {u_tail_cut}")

        # --- Part D & Part E: ray_slabs and bulk_slabs covering [0, 3] ---
        ray_slabs = sc.get("ray_slabs")
        bulk_slabs = sc.get("bulk_slabs")
        require(isinstance(ray_slabs, list) and isinstance(bulk_slabs, list)
                and len(ray_slabs) == len(bulk_slabs) and len(ray_slabs) >= 1,
                f"[{rid}] Mismatched or empty ray_slabs / bulk_slabs")

        prev_b_uh = Fraction(0)
        for bi, (rs_item, bs_item) in enumerate(zip(ray_slabs, bulk_slabs)):
            require(isinstance(rs_item, list) and len(rs_item) == 8, f"[{rid}] Malformed ray_slab {bi}")
            require(isinstance(bs_item, list) and len(bs_item) == 9, f"[{rid}] Malformed bulk_slab {bi}")
            ul_r, uh_r = parse_hex_exact(rs_item[0]), parse_hex_exact(rs_item[1])
            ul_b, uh_b = parse_hex_exact(bs_item[0]), parse_hex_exact(bs_item[1])
            require(ul_r == ul_b and uh_r == uh_b and ul_b == prev_b_uh and ul_b < uh_b,
                    f"[{rid}] Contiguity mismatch in ray/bulk slab {bi}")
            prev_b_uh = uh_b

            overlapping_s0 = [s0_v for (o_l, o_h, s0_v) in parsed_ori if o_h > ul_b and o_l < uh_b]
            require(len(overlapping_s0) >= 1, f"[{rid}] No overlapping ori_slab for bulk_slab {bi}")
            s0_min = min(overlapping_s0)

            eta_pair, rho_pair, radii_hex, tot_3d, open_3d, wm_3d_hex = rs_item[2:8]
            eta_q = parse_rat_pair_exact(eta_pair, f"[{rid}] ray_slab {bi} eta")
            rho_q = parse_rat_pair_exact(rho_pair, f"[{rid}] ray_slab {bi} rho")
            require(Fraction(0) < eta_q < 1 and rho_q > 1, f"[{rid}] Out-of-range eta/rho in ray_slab {bi}")
            require((rho_q - 1) ** 2 < 4 * eta_q * rho_q,
                    f"[{rid}] Ray-convexity discriminant failed on slab {bi}")

            require(isinstance(radii_hex, list) and len(radii_hex) >= 2,
                    f"[{rid}] Need >= 2 shell radii on ray_slab {bi}")
            radii = [parse_hex_exact(x) for x in radii_hex]
            require(2 * radii[0] <= s0_min,
                    f"[{rid}] Innermost cube [-r0, r0]^4 exceeds origin ball s0_min on slab {bi}")
            for mi in range(len(radii) - 1):
                require(radii[mi] < radii[mi + 1] <= rho_q * radii[mi],
                        f"[{rid}] Invalid shell step ratio on slab {bi} step {mi}")

            wm_3d = parse_hex_exact(wm_3d_hex)
            require(isinstance(tot_3d, int) and not isinstance(tot_3d, bool)
                    and isinstance(open_3d, int) and not isinstance(open_3d, bool),
                    f"[{rid}] Non-int box counts")
            require(open_3d == 0 and tot_3d >= 7 * len(radii) and wm_3d < 0,
                    f"[{rid}] Unclosed or non-negative margin in ray_slab {bi}")
            sum_3d += tot_3d

            s_bulk = parse_hex_exact(bs_item[2])
            c_ext, c_ori, c_amgm, tot_4d, open_4d, wm_4d_hex = bs_item[3:9]
            require(0 < s_bulk <= radii[-1],
                    f"[{rid}] Bulk inner cutoff s_bulk exceeds outermost ray shell on slab {bi}")
            require(isinstance(c_amgm, list) and len(c_amgm) == 3
                    and all(isinstance(x, int) and not isinstance(x, bool) and x >= 0 for x in c_amgm),
                    f"[{rid}] Invalid closed_amgm array on bulk_slab {bi}")
            require(isinstance(c_ext, int) and not isinstance(c_ext, bool) and c_ext >= 0
                    and isinstance(c_ori, int) and not isinstance(c_ori, bool) and c_ori >= 0
                    and isinstance(tot_4d, int) and not isinstance(tot_4d, bool)
                    and isinstance(open_4d, int) and not isinstance(open_4d, bool),
                    f"[{rid}] Invalid box counters on bulk_slab {bi}")
            require(open_4d == 0 and tot_4d >= 8 and c_ext + c_ori + sum(c_amgm) == tot_4d,
                    f"[{rid}] Box accounting or open_boxes failure on bulk_slab {bi}")
            wm_4d = parse_hex_exact(wm_4d_hex)
            if sum(c_amgm) > 0:
                require(wm_4d < 0, f"[{rid}] Non-negative worst_margin in bulk_slab {bi}")
            sum_4d += tot_4d

        require(prev_b_uh == u_pot_cut, f"[{rid}] ray/bulk slabs must end at {u_pot_cut}")

    require(row.get("total_3d_boxes") == sum_3d, f"[{rid}] total_3d_boxes mismatch")
    require(row.get("total_4d_boxes") == sum_4d, f"[{rid}] total_4d_boxes mismatch")

    return {
        "id": rid,
        "nu_lo": meta["nu_lo"],
        "nu_hi": meta["nu_hi"],
        "mu0_lo": mu0_lo,
        "mu0_hi": mu0_hi,
        "mu0_t": mu0_t,
        "b_t": b_t,
        "mug_t": meta["mug_t"],
        "tot_3d": sum_3d,
        "tot_4d": sum_4d,
    }


# ============================================================================
# 5. Live Master G80LC / G80H67 / SH8G & DSGN / ATK P2 Provenance Bindings
# ============================================================================

P2_CASE1_TABLE = {
    "dstar_0.74":  ("339059/500000",  "23849/250000",   "-39377/1000000", "-22177/1000000", "52458663/10000000000", "2522/10000"),
    "dstar_0.76":  ("8833/12500",     "104313/1000000", "-41549/1000000", "-4639/200000",   "61726497/10000000000", "2889/10000"),
    "dstar_0.78":  ("736351/1000000", "5687/50000",     "-43781/1000000", "-24231/1000000", "72092911/10000000000", "3240/10000"),
    "dstar_0.79":  ("150341/200000",  "118641/1000000", "-44931/1000000", "-24757/1000000", "77710644/10000000000", "3410/10000"),
    "dstar_0.80":  ("767389/1000000", "773/6250",       "-9217/200000",   "-25293/1000000", "83646511/10000000000", "3577/10000"),
    "dstar_0.81":  ("391689/500000",  "128843/1000000", "-47249/1000000", "-2583/100000",   "89889776/10000000000", "3740/10000"),
    "dstar_0.82":  ("199939/250000",  "26827/200000",   "-48447/1000000", "-1319/50000",    "96464217/10000000000", "3899/10000"),
    "dstar_0.83":  ("408269/500000",  "69789/500000",   "-24837/500000",  "-6731/250000",   "103384386/10000000000", "4055/10000"),
    "dstar_0.84":  ("416837/500000",  "145151/1000000", "-5091/100000",   "-3437/125000",   "110647875/10000000000", "4208/10000"),
    "dstar_0.845": ("842397/1000000", "147989/1000000", "-25777/500000",  "-27777/1000000", "114432938/10000000000", "4283/10000"),
    "dstar_0.85":  ("851203/1000000", "150857/1000000", "-1631/31250",    "-28061/1000000", "118303347/10000000000", "4358/10000"),
    "dstar_0.855": ("860143/1000000", "153779/1000000", "-52831/1000000", "-14181/500000",  "122281207/10000000000", "4398/10000"),
    "dstar_0.86":  ("869173/1000000", "31343/200000",   "-13373/250000",  "-14321/500000",  "126351334/10000000000", "4493/10000"),
    "dstar_0.865": ("878331/1000000", "79853/500000",   "-54163/1000000", "-7239/250000",   "130521634/10000000000", "4578/10000"),
    "dstar_0.87":  ("887591/1000000", "162733/1000000", "-27411/500000",  "-117/4000",      "134801533/10000000000", "4650/10000"),
    "dstar_0.875": ("448487/500000",  "33159/200000",   "-27757/500000",  "-29567/1000000", "139183307/10000000000", "4721/10000"),
    "dstar_0.88":  ("453239/500000",  "84447/500000",   "-56209/1000000", "-5973/200000",   "143681617/10000000000", "4792/10000"),
    "dstar_0.886": ("458587/500000",  "172683/1000000", "-28847/500000",  "-31607/1000000", "149469586/10000000000", "4870/10000"),
}

P2_CASE2_310_TABLE = {
    "case2_310_0.79":  ("375847/500000",  "23729/200000",   "-44919/1000000", "-12381/500000",  "77710644/10000000000", "3508/10000", "2076/10000"),
    "case2_310_0.80":  ("767389/1000000", "773/6250",       "-9217/200000",   "-25293/1000000", "83652838/10000000000", "3674/10000", "2273/10000"),
    "case2_310_0.81":  ("391689/500000",  "128843/1000000", "-47249/1000000", "-2583/100000",   "89880800/10000000000", "3837/10000", "2466/10000"),
    "case2_310_0.82":  ("199939/250000",  "26827/200000",   "-48447/1000000", "-1319/50000",    "96459978/10000000000", "3997/10000", "2653/10000"),
    "case2_310_0.84":  ("416837/500000",  "145151/1000000", "-5091/100000",   "-3437/125000",   "110657063/10000000000", "4307/10000", "3011/10000"),
    "case2_310_0.845": ("842397/1000000", "147989/1000000", "-25777/500000",  "-27777/1000000", "114437474/10000000000", "4383/10000", "3097/10000"),
    "case2_310_0.85":  ("851203/1000000", "150857/1000000", "-1631/31250",    "-28061/1000000", "118305960/10000000000", "4458/10000", "3183/10000"),
    "case2_310_0.855": ("860143/1000000", "153779/1000000", "-52831/1000000", "-14181/500000",  "122273631/10000000000", "4488/10000", "3267/10000"),
}

_LIVE_G80_CACHE: dict[Path, dict[str, Any]] = {}


def load_live_master_g80_bindings(repo_code_dir: Path) -> dict[str, Any]:
    cached = _LIVE_G80_CACHE.get(repo_code_dir)
    if cached is not None:
        return cached

    g80lc_path = repo_code_dir / "degree5-g80-law-caps-gemini-41f5" / "certificate.json"
    h67_path = repo_code_dir / "degree5-content-h67-gemini-41f5" / "g80_cover_spec.json"
    sh8g_path = repo_code_dir / "sector-h8-g80-gemini-41f5" / "result.json"
    require(g80lc_path.is_file(), f"Missing live master G80LC receipt: {g80lc_path}")
    require(h67_path.is_file(), f"Missing live master G80H67 spec: {h67_path}")
    require(sh8g_path.is_file(), f"Missing live master SH8G receipt: {sh8g_path}")

    g80lc = json.loads(g80lc_path.read_text(encoding="utf-8"), parse_float=Fraction)
    h67 = json.loads(h67_path.read_text(encoding="utf-8"), parse_float=Fraction)
    sh8g = json.loads(sh8g_path.read_text(encoding="utf-8"), parse_float=Fraction)

    g80lc_rows: dict[str, tuple[tuple[int, int, int, int, int], bool]] = {}
    for r in g80lc["rows"]:
        tag = r["tag"]
        ints = r["ints"]
        require(isinstance(ints, list) and len(ints) == 5 and all(isinstance(x, int) for x in ints),
                f"Malformed ints in G80LC row {tag}")
        g80lc_rows[tag] = ((ints[0], ints[1], ints[2], ints[3], ints[4]), bool(r["in_27_cover"]))
    require(len(g80lc_rows) == 25, f"Expected 25 rows in G80LC, found {len(g80lc_rows)}")
    active_24 = {t for t, (_, in27) in g80lc_rows.items() if in27}
    require(len(active_24) == 24 and "0.6800" in g80lc_rows and "0.6800" not in active_24,
            "Unexpected active_24 partition in G80LC")

    sh8g_rows: dict[str, tuple[int, int, int, int, int]] = {}
    for r in sh8g["g80_rows"]:
        tag = r["tag"]
        ints = r["ints"]
        sh8g_rows[tag] = (ints[0], ints[1], ints[2], ints[3], ints[4])
    require(set(sh8g_rows.keys()) == active_24, "SH8G 24-row tag set differs from G80LC in_27_cover")
    for tag, ints_t in sh8g_rows.items():
        require(g80lc_rows[tag][0] == ints_t, f"G80LC vs SH8G row integer mismatch on {tag}")

    h67_rows: dict[str, dict[str, Any]] = {}
    for hr in h67["rows"]:
        tag = hr["row_tag"]
        hi = hr["ints"]
        ints_t = (hi["l"], hi["beta"], hi["bA"], hi["bB"], hi["nu5"])
        require(tag in active_24 and g80lc_rows[tag][0] == ints_t,
                f"G80H67 vs G80LC row integer mismatch on {tag}")
        t1 = hr["tilt1"]
        t2 = hr["tilt2"]
        require(parse_rat_pair_exact(t1["sigA"], "H67 T1 sigA") == Fraction(7, 20)
                and parse_rat_pair_exact(t1["sigB"], "H67 T1 sigB") == Fraction(1, 8)
                and parse_rat_pair_exact(t1["b"], "H67 T1 b") == Fraction(0),
                f"G80H67 tilt1 mismatch on {tag}")
        require(parse_rat_pair_exact(t2["sigA"], "H67 T2 sigA") == Fraction(2, 5)
                and parse_rat_pair_exact(t2["sigB"], "H67 T2 sigB") == Fraction(3, 20),
                f"G80H67 tilt2 mismatch on {tag}")
        h67_rows[tag] = {
            "t1_mu0": parse_rat_pair_exact(t1["mu0"], f"H67 {tag} T1 mu0"),
            "t2_mu0": parse_rat_pair_exact(t2["mu0"], f"H67 {tag} T2 mu0"),
            "t2_b": parse_rat_pair_exact(t2["b"], f"H67 {tag} T2 b"),
            "t2_mug": parse_rat_pair_exact(t2["mug"], f"H67 {tag} T2 mug"),
        }
    require(len(h67_rows) == 23, f"Expected 23 rows in G80H67, found {len(h67_rows)}")

    bundle = {"g80lc_rows": g80lc_rows, "active_24": active_24, "h67_rows": h67_rows}
    _LIVE_G80_CACHE[repo_code_dir] = bundle
    return bundle


def verify_provenance_if_applicable(row: dict[str, Any], summary: dict[str, Any], repo_code_dir: Path) -> None:
    rid = row["id"]
    if rid in P2_CASE1_TABLE:
        l_e, b_e, bA_e, bB_e, nu_p2, mu_tbl = P2_CASE1_TABLE[rid]
        require(parse_rat_exact(row["eps1"]) == Fraction(39, 50)
                and parse_rat_exact(row["eta"]) == Fraction(779, 10000)
                and parse_rat_exact(row["sigma_A"]) == Fraction(2, 5)
                and parse_rat_exact(row["sigma_B"]) == Fraction(3, 20),
                f"[{rid}] Game/tilt mismatch with P2 Case I")
        require(parse_rat_exact(row["l"]) == Fraction(l_e)
                and parse_rat_exact(row["beta"]) == Fraction(b_e)
                and parse_rat_exact(row["b_A"]) == Fraction(bA_e)
                and parse_rat_exact(row["b_B"]) == Fraction(bB_e),
                f"[{rid}] Rational row (l, beta, b_A, b_B) mismatch with P2 Case I table")
        require(parse_rat_exact(row["nu_lo"]) <= Fraction(nu_p2) <= parse_rat_exact(row["nu_hi"]),
                f"[{rid}] [nu_lo, nu_hi] does not enclose P2 nu_5={nu_p2}")
        require(parse_rat_exact(row["b_target"]) == 0
                and parse_rat_exact(row["mu_glob_target"]) >= Fraction(mu_tbl) - Fraction(5, 1000),
                f"[{rid}] Fails P2 (T*) requirement mu >= mu0_table - 0.005")

    elif rid.startswith("tnu_"):
        raw_tag = rid[len("tnu_"):]
        split_part = ""
        if raw_tag.endswith("a") or raw_tag.endswith("b"):
            split_part = raw_tag[-1]
            tag = raw_tag[:-1]
        else:
            tag = raw_tag
        dstar_key = f"dstar_{tag}"
        require(dstar_key in P2_CASE1_TABLE, f"[{rid}] Unknown T*nu base row")
        l_e, b_e, bA_e, bB_e, nu_p2, mu_tbl = P2_CASE1_TABLE[dstar_key]
        require(parse_rat_exact(row["eps1"]) == Fraction(39, 50)
                and parse_rat_exact(row["eta"]) == Fraction(779, 10000)
                and parse_rat_exact(row["sigma_A"]) == Fraction(2, 5)
                and parse_rat_exact(row["sigma_B"]) == Fraction(3, 20),
                f"[{rid}] Game/tilt mismatch with P2 Case I (T*nu)")
        require(parse_rat_exact(row["l"]) == Fraction(l_e)
                and parse_rat_exact(row["beta"]) == Fraction(b_e)
                and parse_rat_exact(row["b_A"]) == Fraction(bA_e)
                and parse_rat_exact(row["b_B"]) == Fraction(bB_e),
                f"[{rid}] Rational row mismatch with P2 Case I")
        nu_lo = parse_rat_exact(row["nu_lo"])
        nu_hi = parse_rat_exact(row["nu_hi"])
        if split_part != "b":
            require(nu_lo <= Fraction(nu_p2), f"[{rid}] nu_lo exceeds nu_5")
        fin_path = repo_code_dir / "degree5-design" / "design-2026-11-25" / "tables" / "fin_table.design.json"
        require(fin_path.is_file(), f"Missing fin_table.design.json: {fin_path}")
        pieces = json.loads(fin_path.read_text(encoding="utf-8"), parse_float=Fraction)["pieces"][:11]
        eta = Fraction(779, 10000)
        matched = 0
        for _, a_hi_s, r_tag in pieces:
            rk = r_tag[:-1] if (r_tag.endswith("0") and len(r_tag.split(".")[1]) == 3) else r_tag
            if rk == tag:
                a_hi = Fraction(a_hi_s)
                if split_part != "a":
                    require(64 * nu_hi * nu_hi >= 3 * eta * eta * a_hi * a_hi,
                            f"[{rid}] nu_hi fails exact 64*nu_hi^2 >= 3*eta^2*a_{{j+1}}^2 check")
                matched += 1
        require(matched >= 1, f"[{rid}] Row did not match any piece in fin_table.design.json[0:11]")
        require(parse_rat_exact(row["b_target"]) == 0
                and parse_rat_exact(row["mu_glob_target"]) >= Fraction(mu_tbl) - Fraction(5, 1000),
                f"[{rid}] Fails P2 (T*nu) margin requirement")

    elif rid in P2_CASE2_310_TABLE:
        l_e, b_e, bA_e, bB_e, nu_p2, mu0_tbl, mug_tbl = P2_CASE2_310_TABLE[rid]
        require(parse_rat_exact(row["eps1"]) == Fraction(39, 50)
                and parse_rat_exact(row["eta"]) == Fraction(779, 10000)
                and parse_rat_exact(row["sigma_A"]) == Fraction(2, 5)
                and parse_rat_exact(row["sigma_B"]) == Fraction(3, 10),
                f"[{rid}] Game/tilt mismatch with P2 Case II (2/5, 3/10)")
        require(parse_rat_exact(row["l"]) == Fraction(l_e)
                and parse_rat_exact(row["beta"]) == Fraction(b_e)
                and parse_rat_exact(row["b_A"]) == Fraction(bA_e)
                and parse_rat_exact(row["b_B"]) == Fraction(bB_e),
                f"[{rid}] Rational row mismatch with P2 Case II table")
        require(parse_rat_exact(row["nu_lo"]) <= Fraction(nu_p2) <= parse_rat_exact(row["nu_hi"]),
                f"[{rid}] [nu_lo, nu_hi] does not enclose P2 Case II nu_5={nu_p2}")
        require(parse_rat_exact(row["mu0_target"]) >= Fraction(mu0_tbl) - Fraction(5, 1000)
                and parse_rat_exact(row["mu_glob_target"]) >= Fraction(mug_tbl) - Fraction(10, 1000)
                and parse_rat_exact(row["b_target"]) <= Fraction(1, 2),
                f"[{rid}] Fails P2 Case II (T0)/(T1)/(T2) target bounds")

    elif rid.startswith("case2_15_"):
        tag = rid[len("case2_15_"):]
        dstar_key = f"dstar_{tag}"
        require(dstar_key in P2_CASE1_TABLE, f"[{rid}] Unknown Case II (1/2, 1/5) row")
        l_e, b_e, bA_e, bB_e, nu_p2, _ = P2_CASE1_TABLE[dstar_key]
        require(parse_rat_exact(row["eps1"]) == Fraction(39, 50)
                and parse_rat_exact(row["eta"]) == Fraction(779, 10000)
                and parse_rat_exact(row["sigma_A"]) == Fraction(1, 2)
                and parse_rat_exact(row["sigma_B"]) == Fraction(1, 5),
                f"[{rid}] Game/tilt mismatch with Case II (1/2, 1/5)")
        require(parse_rat_exact(row["l"]) == Fraction(l_e)
                and parse_rat_exact(row["beta"]) == Fraction(b_e)
                and parse_rat_exact(row["b_A"]) == Fraction(bA_e)
                and parse_rat_exact(row["b_B"]) == Fraction(bB_e),
                f"[{rid}] Rational row mismatch on Case II (1/2, 1/5)")
        require(parse_rat_exact(row["nu_lo"]) <= Fraction(nu_p2) <= parse_rat_exact(row["nu_hi"]),
                f"[{rid}] [nu_lo, nu_hi] does not enclose nu_5={nu_p2}")

    elif rid.startswith("g80_35125_") or rid.startswith("g80_4015_"):
        live = load_live_master_g80_bindings(repo_code_dir)
        g80lc_rows = live["g80lc_rows"]
        h67_rows = live["h67_rows"]
        is_35125 = rid.startswith("g80_35125_")
        tag = rid[len("g80_35125_"):] if is_35125 else rid[len("g80_4015_"):]
        require(tag in g80lc_rows, f"[{rid}] Unknown g80 covering row tag {tag!r} (not in master G80LC)")
        (li, bi, bAi, bBi, nui), _ = g80lc_rows[tag]
        require(parse_rat_exact(row["eps1"]) == Fraction(4, 5)
                and parse_rat_exact(row["eta"]) == Fraction(341, 2500),
                f"[{rid}] Game mismatch with witness g80=(1, -4/5, 341/2500)")
        exp_sA = Fraction(7, 20) if is_35125 else Fraction(2, 5)
        exp_sB = Fraction(1, 8) if is_35125 else Fraction(3, 20)
        require(parse_rat_exact(row["sigma_A"]) == exp_sA and parse_rat_exact(row["sigma_B"]) == exp_sB,
                f"[{rid}] Tilt mismatch on g80 row")
        require(parse_rat_exact(row["l"]) == Fraction(li, 1_000_000)
                and parse_rat_exact(row["beta"]) == Fraction(bi, 1_000_000)
                and parse_rat_exact(row["b_A"]) == Fraction(bAi, 1_000_000)
                and parse_rat_exact(row["b_B"]) == Fraction(bBi, 1_000_000)
                and parse_rat_exact(row["nu_lo"]) <= Fraction(nui, 1_000_000) <= parse_rat_exact(row["nu_hi"]),
                f"[{rid}] Exact denominator-10^6 g80 row parameter mismatch against master G80LC/SH8G")
        if is_35125:
            require(parse_rat_exact(row["b_target"]) == 0,
                    f"[{rid}] g80 tilt (7/20, 1/8) must be certified with pure b=0")
        if tag in h67_rows:
            h67_mu0 = h67_rows[tag]["t1_mu0"] if is_35125 else h67_rows[tag]["t2_mu0"]
            require(summary["mu0_hi"] > h67_mu0,
                    f"[{rid}] Certified second-order upper bound mu0_hi={fmt_dec_up(summary['mu0_hi'])} "
                    f"fails to exceed G80H67 mu0={fmt_dec_dn(h67_mu0)}")
            d_mu0 = h67_mu0 - parse_rat_exact(row["mu0_target"])
            require(Fraction(62, 10000) <= d_mu0 <= Fraction(67, 10000),
                    f"[{rid}] G80H67 reserve gap {fmt_dec_up(d_mu0)} outside [0.0062, 0.0067]")


# ============================================================================
# 6. Certificate File, Completeness, & Optional C++17 Replay Entry Points
# ============================================================================

def _forbid_unquoted_decimal(tok: str) -> None:
    raise VerificationError(f"Unquoted non-integer token forbidden in certificate JSON: {tok}")


def verify_certificate_dict(cert: dict[str, Any], input_spec: dict[str, Any] | None = None,
                            repo_code_dir: Path | None = None,
                            *,
                            expected_cpp_sha: str | None = None,
                            expected_input_sha: str | None = None) -> list[dict[str, Any]]:
    require(isinstance(cert, dict), "Certificate root must be a JSON object")
    require(cert.get("format") == "ab-secant-h5-v1", f"Unsupported certificate format: {cert.get('format')!r}")
    require(cert.get("agent_id") == "gemini-41f5", f"Unexpected agent_id: {cert.get('agent_id')!r}")
    require(cert.get("self_tests_passed") is True, "self_tests_passed is not True")

    cpp_sha = cert.get("cpp_sha256")
    inp_sha = cert.get("input_sha256")
    require(isinstance(cpp_sha, str) and _SHA256_RE.match(cpp_sha) is not None,
            f"Missing or malformed cpp_sha256: {cpp_sha!r}")
    require(isinstance(inp_sha, str) and _SHA256_RE.match(inp_sha) is not None,
            f"Missing or malformed input_sha256: {inp_sha!r}")
    if expected_cpp_sha is not None:
        require(cpp_sha == expected_cpp_sha,
                f"cpp_sha256 mismatch: receipt={cpp_sha} != source={expected_cpp_sha}")
    if expected_input_sha is not None:
        require(inp_sha == expected_input_sha,
                f"input_sha256 mismatch: receipt={inp_sha} != input={expected_input_sha}")

    u_pot_cut = parse_hex_exact(cert.get("u_pot_cutoff"))
    u_tail_cut = parse_hex_exact(cert.get("u_tail_cutoff"))
    s_tail = parse_hex_exact(cert.get("s_tail_analytic"))
    r_amp = parse_hex_exact(cert.get("amp_exterior_radius"))

    rows = cert.get("rows")
    require(isinstance(rows, list) and len(rows) >= 1, "Certificate contains no rows")

    if input_spec is not None:
        require(cert.get("suite_id") == input_spec.get("suite_id"), "suite_id mismatch against input spec")
        in_rows = input_spec.get("rows", [])
        require(len(rows) == len(in_rows), "Row count mismatch against input spec")
        for r_cert, r_in in zip(rows, in_rows):
            for k in ("id", "eps1", "eta", "sigma_A", "sigma_B", "l", "beta", "b_A", "b_B",
                      "nu_lo", "nu_hi", "mu0_target", "b_target", "mu_glob_target"):
                require(r_cert.get(k) == r_in.get(k), f"Input/certificate mismatch on key {k!r} of {r_in.get('id')}")

    summaries = []
    seen_ids: set[str] = set()
    for row in rows:
        rid = row.get("id")
        require(isinstance(rid, str) and rid not in seen_ids, f"Duplicate or invalid row id: {rid!r}")
        seen_ids.add(rid)
        s = verify_row_certificate(row, u_pot_cut, u_tail_cut, s_tail, r_amp)
        if repo_code_dir is not None:
            verify_provenance_if_applicable(row, s, repo_code_dir)
        summaries.append(s)
    return summaries


def verify_certificate_file(cert_path: Path, input_path: Path | None = None,
                            cpp_path: Path | None = None, repo_code_dir: Path | None = None) -> list[dict[str, Any]]:
    expected_cpp_sha = None
    if cpp_path is not None:
        verify_cpp_source_hygiene(cpp_path)
        expected_cpp_sha = sha256_file(cpp_path)
    require(cert_path.is_file(), f"Missing certificate file: {cert_path}")
    sz = cert_path.stat().st_size
    require(sz < 300_000, f"Certificate {cert_path.name} exceeds 300 KB limit ({sz} bytes)")
    cert = json.loads(cert_path.read_text(encoding="utf-8"), parse_float=_forbid_unquoted_decimal)
    in_spec = None
    expected_input_sha = None
    if input_path is not None:
        require(input_path.is_file(), f"Missing matching input specification file: {input_path}")
        in_spec = json.loads(input_path.read_text(encoding="utf-8"), parse_float=_forbid_unquoted_decimal)
        expected_input_sha = sha256_file(input_path)
    return verify_certificate_dict(
        cert,
        in_spec,
        repo_code_dir,
        expected_cpp_sha=expected_cpp_sha,
        expected_input_sha=expected_input_sha,
    )


def compile_certifier(cpp_path: Path, out_bin: Path) -> None:
    verify_cpp_source_hygiene(cpp_path)
    cxx = shutil.which("g++") or shutil.which("clang++") or shutil.which("c++")
    require(cxx is not None, "No C++17 compiler (g++/clang++) found on PATH")
    cmd = [cxx, "-O3", "-std=c++17", "-ffp-contract=off", "-frounding-math", "-pthread",
           "-Wall", "-Wextra", "-Werror", str(cpp_path), "-o", str(out_bin)]
    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    require(proc.returncode == 0, f"C++ compilation failed:\n{proc.stderr}")
    verify_binary_nm_hygiene(out_bin)


def verify_directory_size_discipline(code_dir: Path, sources_dir: Path) -> None:
    for d in (code_dir, sources_dir):
        if d.is_dir():
            for p in sorted(d.iterdir()):
                if p.is_file():
                    sz = p.stat().st_size
                    require(sz < 300_000, f"File {p} exceeds 300 KB limit ({sz} bytes)")


def verify_full_suite_completeness(all_summaries: dict[str, dict[str, Any]], repo_code_dir: Path) -> None:
    live = load_live_master_g80_bindings(repo_code_dir)
    expected_g80_tags = set(live["g80lc_rows"].keys())
    expected_ids: set[str] = set(P2_CASE1_TABLE.keys()) | set(P2_CASE2_310_TABLE.keys())
    for tag in ("0.74a", "0.74b", "0.76", "0.78", "0.79", "0.80", "0.81", "0.82", "0.83"):
        expected_ids.add(f"tnu_{tag}")
    for tag in ("0.86", "0.865", "0.87", "0.875", "0.88", "0.886"):
        expected_ids.add(f"case2_15_{tag}")
    for tag in expected_g80_tags:
        expected_ids.add(f"g80_35125_{tag}")
        expected_ids.add(f"g80_4015_{tag}")
    all_row_ids = set(all_summaries.keys())
    missing = sorted(expected_ids - all_row_ids)
    extra = sorted(all_row_ids - expected_ids)
    require(not missing and not extra,
            f"Full 90-row (91 shard-row) completeness check failed: missing={missing}, unexpected={extra}")
    sa = all_summaries["tnu_0.74a"]
    sb = all_summaries["tnu_0.74b"]
    require(sa["nu_hi"] == sb["nu_lo"],
            f"Contiguity gap between tnu_0.74a ({sa['nu_hi']}) and tnu_0.74b ({sb['nu_lo']})")
    require(sa["mu0_t"] == sb["mu0_t"] and sa["b_t"] == sb["b_t"] and sa["mug_t"] == sb["mug_t"],
            "Target mismatch between split tnu_0.74a and tnu_0.74b")


def main(argv: list[str] | None = None) -> int:
    here = Path(__file__).resolve().parent
    repo_code_dir = here.parent
    sources_dir = repo_code_dir.parent / "sources" / here.name
    cpp_path = here / "certify_ab_secant.cpp"

    audit_python_ast(Path(__file__).resolve())
    controls_path = here / "test_controls.py"
    if controls_path.is_file():
        audit_python_ast(controls_path)
    verify_cpp_source_hygiene(cpp_path)
    verify_directory_size_discipline(here, sources_dir)

    ap = argparse.ArgumentParser(description="Exact rational verifier for H5 (A, B) secant certificates")
    ap.add_argument("--cert", type=Path, action="append", help="Certificate JSON file(s) to verify")
    ap.add_argument("--replay-cpp", action="store_true", help="Recompile C++ certifier and replay inputs")
    ap.add_argument("--threads", type=int, default=4, help="Threads for --replay-cpp")
    args = ap.parse_args(argv)

    if args.cert:
        pairs = []
        for cp in args.cert:
            inp = None
            if cp.name.startswith("result_"):
                cand = cp.with_name("rows_" + cp.name[len("result_"):])
                require(cand.is_file(), f"Missing matching input spec {cand} for {cp}")
                inp = cand
            pairs.append((cp, inp))
    else:
        row_specs = sorted(here.glob("rows_*.json"))
        certs = sorted(here.glob("result_*.json"))
        require(len(row_specs) == 51, f"Expected 51 rows_*.json suites in {here}, found {len(row_specs)}")
        require(len(certs) == 51, f"Expected 51 result_*.json certificates in {here}, found {len(certs)}")
        pairs = []
        for cp in certs:
            cand = cp.with_name("rows_" + cp.name[len("result_"):])
            require(cand.is_file(), f"Missing matching input spec {cand.name} for {cp.name}")
            pairs.append((cp, cand))

    total_rows = 0
    all_summaries: dict[str, dict[str, Any]] = {}
    for cp, inp in pairs:
        sz = cp.stat().st_size
        sums = verify_certificate_file(cp, inp, cpp_path, repo_code_dir)
        total_rows += len(sums)
        print(f"[VERIFIED] {cp.name} ({sz} bytes, {len(sums)} rows):")
        for s in sums:
            require(s["id"] not in all_summaries, f"Duplicate row id across suites: {s['id']}")
            all_summaries[s["id"]] = s
            print(f"  - {s['id']:16s}: mu0 in [{fmt_dec_dn(s['mu0_lo'])}, {fmt_dec_up(s['mu0_hi'])}], "
                  f"certified (mu0'={fmt_dec_dn(s['mu0_t'])}, b={fmt_dec_up(s['b_t'])}, "
                  f"mu_glob={fmt_dec_dn(s['mug_t'])}), boxes 3D={s['tot_3d']}, 4D={s['tot_4d']}")

    if not args.cert:
        verify_full_suite_completeness(all_summaries, repo_code_dir)

    if args.replay_cpp:
        with tempfile.TemporaryDirectory() as td:
            bin_path = Path(td) / "certify_ab_secant"
            compile_certifier(cpp_path, bin_path)
            for cp, inp in pairs:
                require(inp is not None and inp.is_file(), f"Missing input JSON for replay of {cp.name}")
                out_replay = Path(td) / cp.name
                proc = subprocess.run(
                    [str(bin_path), "--input", str(inp), "--output", str(out_replay),
                     "--cpp-source", str(cpp_path), "--threads", str(args.threads)],
                    capture_output=True, text=True, check=False
                )
                require(proc.returncode == 0, f"C++ replay failed on {inp.name}:\n{proc.stdout}\n{proc.stderr}")
                verify_certificate_file(out_replay, inp, cpp_path, repo_code_dir)
                print(f"[REPLAY OK] {inp.name} -> fresh certificate verified (SHA-256 & exact Fraction)")

    print(f"ALL {total_rows} CERTIFIED ROWS PASSED EXACT RATIONAL VERIFICATION.")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except VerificationError as exc:
        print(f"VERIFICATION FAILED: {exc}", file=sys.stderr)
        raise SystemExit(1)
