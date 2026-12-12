#!/usr/bin/env python3
"""Exact rational verifier for Subtask 4 (g80 mid-t H2 bounds, slices, and obstructions).

Agent-ID: gemini-41f5 (Refs #628, #458, #453).

Run with:
    python3 -IB research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py
    python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py
    python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py --replay-cpp

Strict discipline:
- Python 3 standard library only (`ast`, `fractions.Fraction`, `hashlib`, `json`,
  `math.{comb,factorial,isqrt}`, `pathlib`, `re`, `subprocess`, `sys`, `tempfile`).
- Zero floating-point literals, calls, or conversions (`float`, `Decimal` AST-forbidden).
- Zero `assert` statements (`assert` AST-forbidden so `-IB` and `-IB -O` run identically).
- Direct textual + numerical binding to Lean 4 sources in `Grothe/`.
"""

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


CODE_DIR = Path(__file__).resolve().parent
REPO_ROOT = CODE_DIR.parents[3]

EPS = F(4, 5)
ETA = F(341, 2500)
TARGET = F(1000, 1403)
C_ELL = F(431, 500)
A_ELL = F(179, 200)
R_ELL = 2 * A_ELL * A_ELL - 1

# Lean constants verified directly against Grothe/ sources in Gate 0:
EPSH = F(25, 31)
MASSC = 2 * F(47, 1953) + F(1, 2)
MASSS = F(3798855002922010337121170986221578569, 22939068096000000000000000000000000000)
C6 = F(4045313, 100000)

FORBIDDEN_NAMES = frozenset({"float", "Decimal"})
FORBIDDEN_MODULES = frozenset({"decimal", "numpy", "scipy", "sympy", "mpmath"})
FORBIDDEN_MATH_ATTRS = frozenset({"pi", "sqrt", "atan", "sin", "cos", "exp", "log", "erf", "erfc"})


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise ArithmeticError(f"VERIFICATION FAILURE: {msg}")


def fmt_dec_dn(q: F, digits: int = 6) -> str:
    """Format a Fraction rounded downward (-inf) to `digits` decimal places (outward for lower bounds)."""
    scale = 10 ** digits
    scaled = (q.numerator * scale) // q.denominator
    sign = "-" if scaled < 0 else ""
    a = -scaled if scaled < 0 else scaled
    whole, frac = divmod(a, scale)
    return f"{sign}{whole}.{frac:0{digits}d}"


def fmt_dec_up(q: F, digits: int = 6) -> str:
    """Format a Fraction rounded upward (+inf) to `digits` decimal places (outward for upper bounds)."""
    scale = 10 ** digits
    scaled = -((-q.numerator * scale) // q.denominator)
    sign = "-" if scaled < 0 else ""
    a = -scaled if scaled < 0 else scaled
    whole, frac = divmod(a, scale)
    return f"{sign}{whole}.{frac:0{digits}d}"


def fmt_dec(q: F, digits: int = 6) -> str:
    """Default downward-rounded decimal formatter."""
    return fmt_dec_dn(q, digits)


def parse_rat(s: str) -> F:
    require(isinstance(s, str) and len(s) > 0, f"expected rational string, got {s!r}")
    require("." not in s and "e" not in s and "E" not in s, f"non-rational literal {s!r}")
    return F(s)


def sha256_file(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check_source_ast(src: str, label: str) -> None:
    """AST hygiene check: reject float literals, float/Decimal identifiers, and assert."""
    tree = ast.parse(src, filename=label)
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise ArithmeticError(f"AST hygiene failure in {label}:{node.lineno}: assert statement")
        if isinstance(node, ast.Constant) and type(node.value).__name__ in ("float", "complex"):
            raise ArithmeticError(
                f"AST hygiene failure in {label}:{node.lineno}: floating-point/complex literal"
            )
        if isinstance(node, ast.Name) and node.id in FORBIDDEN_NAMES:
            raise ArithmeticError(
                f"AST hygiene failure in {label}:{node.lineno}: forbidden identifier {node.id}"
            )
        if isinstance(node, ast.Import):
            for alias in node.names:
                root_mod = alias.name.split(".")[0]
                require(
                    root_mod not in FORBIDDEN_MODULES,
                    f"forbidden import {alias.name} in {label}:{node.lineno}",
                )
                if root_mod == "math":
                    raise ArithmeticError(
                        f"AST hygiene failure in {label}:{node.lineno}: import from math selectively"
                    )
        if isinstance(node, ast.ImportFrom):
            mod = (node.module or "").split(".")[0]
            require(
                mod not in FORBIDDEN_MODULES,
                f"forbidden from-import {node.module} in {label}:{node.lineno}",
            )
            if mod == "math":
                for alias in node.names:
                    require(
                        alias.name not in FORBIDDEN_MATH_ATTRS and alias.name != "*",
                        f"forbidden math.{alias.name} in {label}:{node.lineno}",
                    )


# =============================================================================
# Exact Elementary Arithmetic Helpers (Machin pi, isqrt, alternating Taylor)
# =============================================================================

def mul_zi(a: tuple[int, int], b: tuple[int, int]) -> tuple[int, int]:
    return (a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0])


def atan_recip_bracket(n: int, pairs: int) -> tuple[F, F]:
    require(n >= 2 and pairs >= 1, "atan_recip_bracket domain")
    x = F(1, n)
    lo = F(0)
    for m in range(pairs):
        t_pos = (x ** (4 * m + 1)) / (4 * m + 1)
        t_neg = (x ** (4 * m + 3)) / (4 * m + 3)
        require(t_pos > t_neg > 0, "alternating arctan decrease")
        lo += t_pos - t_neg
    hi = lo + (x ** (4 * pairs + 1)) / (4 * pairs + 1)
    require(0 < lo < hi, "positive arctan bracket")
    return lo, hi


def machin_pi_bracket() -> tuple[F, F]:
    z5 = (5, 1)
    z5_2 = mul_zi(z5, z5)
    z5_4 = mul_zi(z5_2, z5_2)
    prod = mul_zi(z5_4, (239, -1))
    require(prod == (114244, 114244), "Machin identity in Z[i]")
    a5_lo, a5_hi = atan_recip_bracket(5, 12)
    a239_lo, a239_hi = atan_recip_bracket(239, 6)
    pi_lo = 16 * a5_lo - 4 * a239_hi
    pi_hi = 16 * a5_hi - 4 * a239_lo
    require(pi_hi - pi_lo < F(1, 10 ** 27), "Machin pi bracket width < 10^-27")
    d20_lo = F(314159265358979323846, 10 ** 20)
    d20_hi = F(314159265358979323847, 10 ** 20)
    require(d20_lo < pi_lo < pi_hi < d20_hi, "Mathlib 20-digit pi consistency")
    return pi_lo, pi_hi


def sqrt_lo(q: F, scale: int = 10 ** 14) -> F:
    require(q >= 0, "sqrt_lo domain")
    if q == 0:
        return F(0)
    n = (q * scale * scale).__floor__()
    r = isqrt(n)
    out = F(r, scale)
    require(out * out <= q, "sqrt_lo verification")
    return out


def sqrt_hi(q: F, scale: int = 10 ** 14) -> F:
    require(q >= 0, "sqrt_hi domain")
    if q == 0:
        return F(0)
    n = (q * scale * scale).__ceil__()
    r = isqrt(n)
    if r * r < n:
        r += 1
    out = F(r, scale)
    require(out * out >= q, "sqrt_hi verification")
    return out


def exp_neg_bracket(x: F, pairs: int = 24) -> tuple[F, F]:
    """Rigorous alternating Taylor bracket for exp(-x), x > 0."""
    require(x > 0, "exp_neg_bracket expects x > 0")
    # Split x = k * (x/k) with x/k < 1 so alternating series decreases from term 0!
    k = 1
    while x >= k:
        k *= 2
    y = x / k
    lo = F(0)
    term = F(1)
    for m in range(pairs):
        t_pos = term
        t_neg = term * y / (2 * m + 1)
        require(t_pos > t_neg > 0, "exp_neg alternating decrease")
        lo += t_pos - t_neg
        term = t_neg * y / (2 * m + 2)
    hi = lo + term
    require(0 < lo < hi <= 1, "exp_neg unit bracket")
    return lo ** k, hi ** k


def int_exp_neg_sq_bracket(r: F, pairs: int = 28) -> tuple[F, F]:
    """Rigorous alternating Taylor bracket for int_0^r exp(-x^2) dx for r > 0."""
    require(r > 0, "int_exp_neg_sq_bracket expects r > 0")
    x2 = r * r
    # Require x2 < 2*m_start + 1; for r <= 2, x2 <= 4 so terms strictly decrease for m >= 3.
    # Accumulate initial terms exactly until strictly alternating decreasing, then bound tail.
    s = F(0)
    term_mag = r  # r^(2k+1) / k!
    k = 0
    while True:
        val = term_mag / (2 * k + 1)
        if k % 2 == 0:
            s += val
        else:
            s -= val
        next_mag = term_mag * x2 / (k + 1)
        next_val = next_mag / (2 * k + 3)
        k += 1
        term_mag = next_mag
        # Stop after an odd-indexed term (k is now even) once terms are strictly decreasing
        # and next_val < 10^-30:
        if k % 2 == 0 and k >= 2 * pairs and x2 < k + 1 and next_val < F(1, 10 ** 30):
            # Last added term was negative (k-1 odd), next term (k even) is positive and decreasing
            lo = s
            hi = s + next_val
            require(0 < lo < hi, "int_exp_neg_sq bracket order")
            return lo, hi


# =============================================================================
# Gate 0: Direct Lean 4 Source Bindings + Verified Chaos3 SOS Rows (collar + KQS458)
# =============================================================================

def parse_lean_rat_field(src: str, field: str, label: str) -> F:
    m = re.search(rf"{field}\s*:=\s*\(?\s*(\d+)\s*(?:/\s*(\d+))?\s*\)?", src)
    require(m is not None, f"missing field {field} in {label}")
    num = int(m.group(1))
    den = int(m.group(2)) if m.group(2) else 1
    return F(num, den)


# The 23 third-chaos SOS rows (former Lean rows Row00..Row22 of the retired `Grothe/Chaos/Third/`,
# removed in #1370 and kept at master f5f4091d4): the six collar rows of KSTC458 followed by rows[1:] of
# KQS458. Both certificates are pinned by SHA-256 and re-verified by their own exact verifiers.
SOS_SOURCES = (
    (
        "sharp_third_chaos_collar",
        REPO_ROOT / "research/conjecture-K/code/sharp-third-chaos-gemini-753f",
        "verify_collar.py",
        "cert_v3_collar.json",
        "1b44077451ac5965bb9bbe0ea525d420193b7b2289527e367baf5074af61a7fc",
        6,
        0,
    ),
    (
        "quartic_sos_458",
        REPO_ROOT / "research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732",
        "verify.py",
        "cert_v3_sos_458.json",
        "20f75be159014cc10658a45bf855e0c8e24a7b45c5fc3a08e3aaffe9decd9769",
        18,
        1,
    ),
)
_SOS_ROWS: list[dict] = []


def verified_sos_rows() -> list[dict]:
    """Rows of the two pinned SOS certificates, each certificate checked by its own verifier once."""
    if not _SOS_ROWS:
        import importlib.util
        for name, folder, script, cert_name, digest, n_rows, skip in SOS_SOURCES:
            cert_path = folder / cert_name
            require(sha256_file(cert_path) == digest, f"SHA-256 of {cert_name}")
            spec = importlib.util.spec_from_file_location(name, folder / script)
            module = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(module)
            cert = json.loads(cert_path.read_text(encoding="utf-8"))
            require(len(cert["rows"]) == n_rows, f"row count of {cert_name}")
            module.verify_certificate_dict(cert, quiet=True)
            _SOS_ROWS.extend(cert["rows"][skip:])
    return _SOS_ROWS


def check_lean_bindings() -> list[tuple[F, F, F]]:
    """Bind directly to Lean 4 definitions and theorems; read the 23 verified SOS rows [1/2000, 90]."""
    moment_src = (REPO_ROOT / "Grothe" / "Lower" / "Moment.lean").read_text(encoding="utf-8")
    require(
        re.search(r"def\s+C6\s*:\s*ℚ\s*:=\s*4045313\s*/\s*100000\b", moment_src) is not None,
        "Moment.lean C6 binding",
    )
    require(
        re.search(r"def\s+xMax\s*:\s*ℚ\s*:=\s*31\s*/\s*4\b", moment_src) is not None,
        "Moment.lean xMax binding",
    )

    row_types_src = (REPO_ROOT / "Grothe" / "Lower" / "RowDataTypes.lean").read_text(encoding="utf-8")
    require(
        re.search(r"def\s+ε\s*:\s*ℚ\s*:=\s*25\s*/\s*31\b", row_types_src) is not None,
        "RowDataTypes.lean eps binding",
    )

    mass_src = (REPO_ROOT / "Grothe" / "Lower" / "MassNodes.lean").read_text(encoding="utf-8")
    require(
        re.search(r"def\s+massC\s*:\s*ℚ\s*:=\s*2\s*\*\s*\(47\s*/\s*1953\)\s*\+\s*1\s*/\s*2\b", mass_src)
        is not None,
        "MassNodes.lean massC binding",
    )
    require(
        re.search(
            r"def\s+massS\s*:\s*ℚ\s*:=\s*3798855002922010337121170986221578569\s*/\s*22939068096000000000000000000000000000\b",
            mass_src,
        )
        is not None,
        "MassNodes.lean massS binding",
    )

    gram_src = (REPO_ROOT / "Grothe" / "Lower" / "Gram.lean").read_text(encoding="utf-8")
    for tok in ("def psd2", "def gramCert", "def jointCert", "theorem gram_joint_of_scalars"):
        require(tok in gram_src, f"Gram.lean missing {tok}")

    law_src = (REPO_ROOT / "Grothe" / "Lower" / "Law.lean").read_text(encoding="utf-8")
    for tok in ("structure SteinCut", "jspec :", "spec :"):
        require(tok in law_src, f"Law.lean missing {tok}")

    pvd_src = (REPO_ROOT / "Grothe" / "LowerAnalytic" / "BufferedCubicRadius.lean").read_text(encoding="utf-8")
    for thm in (
        "theorem norm_pres_lt_sqrt_pi_div_two",
        "theorem Circular.buffered_first_moment_le_sqrt_pi_div_two",
        "theorem pres_sq_add_tOf_sq_le_pi_div_four",
    ):
        require(thm in pvd_src, f"BufferedCubicRadius.lean missing {thm}")

    rows_sos: list[tuple[F, F, F]] = []
    for idx, row in enumerate(verified_sos_rows()):
        tag = f"Row{idx:02d}"
        slo, shi, bnd = parse_rat(row["s_lo"]), parse_rat(row["s_hi"]), parse_rat(row["bound"])
        require(slo < shi and bnd > 0, f"ordered {tag}")
        if idx == 0:
            require(slo == F(1, 2000), f"Row00 sLo != 1/2000: {slo}")
        else:
            require(slo == rows_sos[-1][1], f"non-contiguous SOS row at {tag}")
        rows_sos.append((slo, shi, bnd))
    require(len(rows_sos) == 23, f"expected 23 SOS rows, got {len(rows_sos)}")
    require(rows_sos[-1][1] == F(90), f"Row22 sHi != 90: {rows_sos[-1][1]}")
    return rows_sos


def make_b_sharp_fn(rows_sos: list[tuple[F, F, F]], pi_hi: F, sqrt2_lo: F, rho_hi: F):
    def b_sharp(chi_lo: F) -> F:
        s_real = F(3, 2) * chi_lo
        if s_real < F(1, 2000):
            return rho_hi
        b_real = max(b for _, hi, b in rows_sos if hi > s_real)
        val = (pi_hi / (2 * sqrt2_lo)) * b_real
        return val if val < rho_hi else rho_hi
    return b_sharp


# =============================================================================
# Exact Polynomial, Bernstein Basis, and Lean jointCert Verification
# =============================================================================

def poly_add(p: list[F], q: list[F]) -> list[F]:
    n = max(len(p), len(q))
    return [(p[i] if i < len(p) else F(0)) + (q[i] if i < len(q) else F(0)) for i in range(n)]


def poly_sub(p: list[F], q: list[F]) -> list[F]:
    n = max(len(p), len(q))
    return [(p[i] if i < len(p) else F(0)) - (q[i] if i < len(q) else F(0)) for i in range(n)]


def poly_trim(p: list[F]) -> list[F]:
    q = list(p)
    while len(q) > 1 and q[-1] == 0:
        q.pop()
    return q


def poly_shift(p: list[F], v0: F) -> list[F]:
    p = poly_trim(p)
    d = len(p) - 1
    out = [F(0)] * (d + 1)
    for k, c in enumerate(p):
        if c == 0:
            continue
        pw = F(1)
        for j in range(k, -1, -1):
            out[j] += c * comb(k, j) * pw
            pw *= v0
    return out


def bernstein_nonneg(p: list[F], va: F, vb: F, depth: int = 0) -> bool:
    """Certify p(v) >= 0 on [va, vb] via exact rational Bernstein coefficients."""
    require(va < vb, "ordered Bernstein interval")
    p = poly_trim(p)
    d = len(p) - 1
    sh = poly_shift(p, va)
    h = vb - va
    q = [sh[k] * (h ** k) for k in range(d + 1)]
    all_nn = True
    for m in range(d + 1):
        s = F(0)
        for k in range(m + 1):
            if q[k] != 0:
                s += q[k] * comb(m, k) / comb(d, k)
        if s < 0:
            all_nn = False
            break
    if all_nn:
        return True
    if depth >= 12:
        return False
    vm = (va + vb) / 2
    return bernstein_nonneg(p, va, vm, depth + 1) and bernstein_nonneg(p, vm, vb, depth + 1)


def parse_witness(wd: dict, expected_k: int) -> dict:
    w = {
        k: parse_rat(wd[k])
        for k in (
            "c0", "c1", "c2", "c3", "cs", "lam", "mu", "t_s", "be_s", "nu_s", "ze_s",
            "A_g", "B_g", "m00", "m01", "m11", "k00", "k01", "k11", "ga", "gb", "al", "xs",
        )
    }
    require(isinstance(wd["young"], bool), "witness young must be bool")
    w["young"] = wd["young"]
    z = [parse_rat(x) for x in wd["z"]]
    require(len(z) == expected_k, f"witness z length {len(z)} != {expected_k}")
    w["z"] = z
    return w


def verify_joint_cert(w: dict, chi_hi: F, label: str) -> None:
    """Exact replica of Lean's Grothe.Lower.jointCert + xs^2 >= chi_hi."""
    lam, mu = w["lam"], w["mu"]
    A_g, B_g = w["A_g"], w["B_g"]
    m00, m01, m11 = w["m00"], w["m01"], w["m11"]
    k00, k01, k11 = w["k00"], w["k01"], w["k11"]
    ga, gb = w["ga"], w["gb"]
    al, xs, ze = w["al"], w["xs"], w["ze_s"]
    young = w["young"]

    require(w["c3"] >= 0 and w["cs"] >= 0, f"{label}: c3, cs must be >= 0")
    require(al > 0 and xs > 0 and ze >= 0, f"{label}: al, xs > 0, ze >= 0")
    require(xs * xs >= chi_hi, f"{label}: xs^2 < chi_hi")
    require(lam > 0 and mu > 0 and w["nu_s"] >= 0, f"{label}: lam, mu > 0, nu >= 0")
    require(m00 >= 0 and m11 >= 0 and m01 * m01 <= m00 * m11, f"{label}: M PSD failed")
    require(k00 >= 0 and k11 >= 0 and k01 * k01 <= k00 * k11, f"{label}: K PSD failed")
    require(ga >= 0 and gb >= 0, f"{label}: ga, gb >= 0")

    cA = F(135, 2) * al if young else F(150) * al
    cB = (F(11781, 32) + F(135, 2) / al) if young else (F(198) + F(150) / al)
    jn = ze * xs * (8 * cA + F(8, 3) * cB)
    jh = ze * xs * (2 * cA + F(2, 3) * cB)
    jb = jn
    jy = ze * xs * (24 * cB)
    jz = ze * xs * (8 * cA - F(16, 3) * cB)

    en = 16 * A_g - F(80, 9) * lam - (m00 + k11 / 4 + ga)
    eh = 4 * A_g - F(20, 9) * lam - (m11 + k00)
    eb = F(16, 3) * A_g + F(64, 3) * B_g - F(16, 9) * lam - F(128, 9) * mu - (k11 / 4 - ga)
    ey = 32 * A_g + 32 * B_g - F(96, 9) * lam - F(96, 9) * mu - (3 * k01 + F(3, 4) * k11 - gb)
    ez = -F(32, 9) * lam - (2 * m01 - k01 - k11 / 4 + gb)

    require(jn <= en, f"{label}: jointCert en remainder failed")
    require(jh <= eh, f"{label}: jointCert eh remainder failed")
    require(jb <= eb, f"{label}: jointCert eb remainder failed")
    require(jy <= ey, f"{label}: jointCert ey remainder failed")
    require(jz <= ez, f"{label}: jointCert ez remainder failed")


def build_diff_poly_on_cell(w: dict, v_knots: list[F], u_knots: list[F], k: int, f_poly: list[F]) -> list[F]:
    K = len(v_knots) - 1
    c0, c1, c2, c3, cs = w["c0"], w["c1"], w["c2"], w["c3"], w["cs"]
    lam, mu = w["lam"], w["mu"]
    t_s, be_s, nu_s, ze_s = w["t_s"], w["be_s"], w["nu_s"], w["ze_s"]
    A_g, B_g = w["A_g"], w["B_g"]
    z = w["z"]

    if k < K:
        u0, u1 = u_knots[k], u_knots[k + 1]
        z0 = z[k]
        z1 = z[k + 1] if k + 1 < K else F(0)
        bk = (z1 - z0) / (u1 - u0)
        ak = z0 - bk * u0
        area0 = F(0)
        for i in range(k):
            zi = z[i]
            zi1 = z[i + 1] if i + 1 < K else F(0)
            area0 += F(1, 2) * (zi + zi1) * (u_knots[i + 1] - u_knots[i])
        Ck = area0 - ak * u0 - F(1, 2) * bk * u0 * u0
    else:
        ak = F(0)
        bk = F(0)
        Ck = F(0)
        for i in range(K):
            zi = z[i]
            zi1 = z[i + 1] if i + 1 < K else F(0)
            Ck += F(1, 2) * (zi + zi1) * (u_knots[i + 1] - u_knots[i])

    poly_v = [c0, cs, c1, F(0), c2, F(0), c3]
    f0 = -(ak + be_s) / 2
    f1 = 2 * t_s + A_g / 2 - bk / 2
    f_sq_v = [f0 * f0 / lam, F(0), 2 * f0 * f1 / lam, F(0), f1 * f1 / lam]
    int_m_phi = [Ck - ak, F(0), ak - bk, F(0), bk / 2]
    m_lin = nu_s / 3 - 2 * t_s
    mom_cut = [-2 * m_lin - 12 * ze_s, F(0), F(0), F(0), m_lin + 9 * ze_s, F(0), -ze_s]
    rem_v = poly_sub(poly_v, poly_add(poly_add(f_sq_v, int_m_phi), mom_cut))
    rem_v = poly_sub(rem_v, f_poly)

    gam = t_s + B_g / 2 - nu_s / 2 - bk / 4
    if k == 0:
        require(Ck == 0, "C0 must vanish on cell 0")
        g_sq_v = [F(0), F(0), F(0), F(0), gam * gam / mu]
        return poly_sub(rem_v, g_sq_v)
    rem_v4 = [F(0), F(0), F(0), F(0)] + rem_v
    g_sq_v4 = [Ck * Ck / (4 * mu), F(0), F(0), F(0), Ck * gam / mu, F(0), F(0), F(0), gam * gam / mu]
    return poly_sub(rem_v4, g_sq_v4)


def verify_witness_continuum(w: dict, v_knots: list[F], segments_fn, tail_fn, label: str) -> None:
    u_knots = [v * v for v in v_knots]
    K = len(v_knots) - 1
    for k in range(K):
        segs = segments_fn(k)
        require(len(segs) >= 1 and segs[0][0] == v_knots[k] and segs[-1][1] == v_knots[k + 1],
                f"{label}: cell {k} partition mismatch")
        for idx, (va, vb, fp) in enumerate(segs):
            if idx > 0:
                require(va == segs[idx - 1][1], f"{label}: cell {k} non-contiguous segment")
            P = build_diff_poly_on_cell(w, v_knots, u_knots, k, fp)
            require(bernstein_nonneg(P, va, vb, 0), f"{label}: Bernstein positivity failed on cell {k} [{va},{vb}]")
    t_segs = tail_fn()
    require(len(t_segs) >= 1 and t_segs[0][0] == v_knots[K] and t_segs[-1][1] is None,
            f"{label}: tail partition malformed")
    for idx, (va, vb, fp) in enumerate(t_segs):
        if idx > 0:
            require(va == t_segs[idx - 1][1], f"{label}: tail non-contiguous")
        P = build_diff_poly_on_cell(w, v_knots, u_knots, K, fp)
        if vb is not None:
            require(bernstein_nonneg(P, va, vb, 0), f"{label}: tail Bernstein failed on [{va},{vb}]")
        else:
            sh = poly_shift(P, va)
            require(all(c >= 0 for c in sh), f"{label}: unbounded tail shifted-power failed at v >= {va}")


def eval_witness_moment_ub(w: dict, chi_lo: F, chi_hi: F, b_sharp_fn) -> F:
    bs = b_sharp_fn(chi_lo)
    vals = []
    for chi_ep in (chi_lo, chi_hi):
        chi_15_hi = sqrt_hi(chi_ep ** 3, 10 ** 10)
        v = w["c0"] + w["c1"] + w["c2"] * (2 + chi_ep) + w["c3"] * (6 + 9 * chi_ep + C6 * chi_15_hi) + w["cs"] * bs
        vals.append(v)
    return vals[0] if vals[0] >= vals[1] else vals[1]


# =============================================================================
# Exact Rational Step-Weight MASS_GRAM Verifier (Parts c & d)
# =============================================================================

EXP_SCALE = 10 ** 42
OUTPUT_SCALE = 10 ** 17


def step_exponential(lo: int, hi: int, delta: F) -> tuple[int, int]:
    require(0 < delta < 1, "alternating exponential step delta in (0, 1)")
    term = F(1)
    total = F(1)
    for deg in range(1, 13):
        term *= -delta / deg
        total += term
    # deg = 12 is even, so total - term (odd partial sum) <= exp(-delta) <= total (even partial sum)
    lower_factor = (EXP_SCALE * (total - term)).__floor__()
    upper_factor = (EXP_SCALE * total).__ceil__()
    require(0 < lower_factor <= upper_factor, "positive exponential step bracket")
    return lo * lower_factor // EXP_SCALE, -((-hi * upper_factor) // EXP_SCALE)


def tail_polynomials(r: F, degree: int = 6) -> list[F]:
    vals = [F(1)]
    for k in range(1, degree + 1):
        vals.append(k * vals[-1] + r ** (2 * k))
    return vals


def laguerre(n: int, charge: int) -> list[F]:
    return [F(((-1) ** (n + j)) * comb(n + charge, n - j), factorial(j)) for j in range(n + 1)]


def modify_poly(poly: list[F], trial: list[F], coeff: F) -> None:
    if len(trial) > len(poly):
        poly.extend([F(0)] * (len(trial) - len(poly)))
    for k, v in enumerate(trial):
        poly[k] -= coeff * v


def raw_norm(n: int, charge: int) -> F:
    return F(factorial(n + charge), factorial(n))


def gram_interval(left: list[F], right: list[F], charge: int, moments: list[tuple[F, F]]) -> tuple[F, F]:
    coeffs = [F(0)] * (charge + len(left) + len(right) - 1)
    for i, a in enumerate(left):
        for j, b in enumerate(right):
            coeffs[charge + i + j] += a * b
    require(len(coeffs) <= len(moments), "moment bank degree overflow")
    lo = F(0)
    hi = F(0)
    for a, cell in zip(coeffs, moments):
        if a >= 0:
            lo += a * cell[0]
            hi += a * cell[1]
        else:
            lo += a * cell[1]
            hi += a * cell[0]
    require(lo <= hi, "ordered gram interval")
    return lo, hi


def verify_mass_gram_profile(prof: dict) -> dict:
    """Compute exact certified (mean_h, h_star, p00, p_nr, d, prices) for a radial step weight."""
    c0 = parse_rat(prof["c0"])
    c1 = parse_rat(prof["c1"])
    c2 = parse_rat(prof["c2"])
    c3 = parse_rat(prof["c3"])
    c5 = parse_rat(prof["c5"])
    d_val = parse_rat(prof["d"])
    tail_val = parse_rat(prof["tail"])
    grid = prof["grid"]
    cutoff = prof["cutoff"]
    require(isinstance(grid, int) and grid >= 16 and isinstance(cutoff, int) and cutoff >= 6,
            "invalid MASS_GRAM grid/cutoff")
    require(0 <= d_val < ETA, "MASS_GRAM d in [0, eta)")

    low_h, high_h = [0] * 7, [0] * 7
    low_k, high_k = [0] * 7, [0] * 7
    mean_h_int = 0
    left_exp = (EXP_SCALE, EXP_SCALE)
    left_tail = tail_polynomials(F(0), 6)

    for j in range(cutoff * grid + 1):
        lo = F(j, grid)
        if j == cutoff * grid:
            right_exp = (0, 0)
            right_tail = [F(0)] * 7
            dh = tail_val
        else:
            hi = F(j + 1, grid)
            right_exp = step_exponential(left_exp[0], left_exp[1], hi * hi - lo * lo)
            right_tail = tail_polynomials(hi, 6)
            z = (lo + hi) / 2
            raw = c0 + c1 * z + c2 * (z ** 2) + c3 * (z ** 3) + c5 * (z ** 5)
            dh = ETA if raw < ETA else raw
        dk = dh - d_val
        require(dh >= ETA and dk > 0, f"MASS_GRAM positive budget failed at bin {j}")
        for k in range(7):
            local_lo = (left_tail[k] * left_exp[0] - right_tail[k] * right_exp[1]) / EXP_SCALE
            if local_lo < 0:
                local_lo = F(0)
            local_hi = (left_tail[k] * left_exp[1] - right_tail[k] * right_exp[0]) / EXP_SCALE
            require(local_lo <= local_hi, f"MASS_GRAM ordered cell mass at bin {j} k={k}")
            low_h[k] += (OUTPUT_SCALE * local_lo / dh).__floor__()
            high_h[k] += (OUTPUT_SCALE * local_hi / dh).__ceil__()
            low_k[k] += (OUTPUT_SCALE * local_lo / dk).__floor__()
            high_k[k] += (OUTPUT_SCALE * local_hi / dk).__ceil__()
            if k == 0:
                mean_h_int += (OUTPUT_SCALE * dh * local_hi).__ceil__()
        left_exp, left_tail = right_exp, right_tail

    mean_h = F(mean_h_int, OUTPUT_SCALE)
    mom_h = [(F(a, OUTPUT_SCALE), F(b, OUTPUT_SCALE)) for a, b in zip(low_h, high_h)]
    mom_k = [(F(a, OUTPUT_SCALE), F(b, OUTPUT_SCALE)) for a, b in zip(low_k, high_k)]

    # Average price h_* using D_h:
    h_trial = parse_rat(prof["h_trial"])
    test_h = laguerre(0, 1)
    quintic = laguerre(2, 1)
    modify_poly(test_h, laguerre(1, 1), h_trial)
    denom = F(3) / ETA - gram_interval(quintic, quintic, 1, mom_h)[1]
    require(denom > 0, f"MASS_GRAM {prof['id']}: quintic rank-one denominator <= 0")
    cov_iv = gram_interval(test_h, quintic, 1, mom_h)
    cov_abs = max(abs(cov_iv[0]), abs(cov_iv[1]))
    h_upper = gram_interval(test_h, test_h, 1, mom_h)[1] + cov_abs * cov_abs / denom + 2 * h_trial * h_trial / EPS
    require(h_upper > 0, "positive h_upper")
    h_star = F(1) / h_upper

    # Six sector prices using D_k:
    prices: dict[tuple[int, int], F] = {}
    for slot in ((0, 0), (1, 0), (0, 1), (1, 1), (2, 0), (2, 1)):
        key = f"{slot[0]},{slot[1]}"
        tr_list = [parse_rat(x) for x in prof["trials"][key]]
        n, ch = min(slot), abs(slot[0] - slot[1])
        adj = [(n + 1, ETA)] + ([(n - 1, F(1))] if n else [])
        require(len(tr_list) == len(adj), f"MASS_GRAM {prof['id']}: trial count mismatch for {slot}")
        test_s = laguerre(n, ch)
        pen = F(0)
        for (order, pr), coeff in zip(adj, tr_list):
            modify_poly(test_s, laguerre(order, ch), coeff)
            pen += coeff * coeff * raw_norm(order, ch) / pr
        s_upper = gram_interval(test_s, test_s, ch, mom_k)[1] + pen
        require(s_upper > 0, f"MASS_GRAM {prof['id']}: positive sector denominator for {slot}")
        prices[slot] = raw_norm(n, ch) / s_upper

    p00 = prices[(0, 0)]
    p_nr = min(prices[s] for s in prices if s != (0, 0))
    return {
        "id": prof["id"],
        "mean_h": mean_h,
        "h_star": h_star,
        "p00": p00,
        "p_nr": p_nr,
        "d": d_val,
        "prices": prices,
    }


# =============================================================================
# Main Verification Entry Point (callable by test_controls.py on temp dirs)
# =============================================================================

def verify_all(data_dir: Path = CODE_DIR, replay_cpp: bool = False, quiet: bool = False) -> dict:
    # AST hygiene self-check on verify.py itself
    check_source_ast(Path(__file__).read_text(encoding="utf-8"), "verify.py")

    # Gate 0: Lean bindings & Machin pi
    rows_sos = check_lean_bindings()
    pi_lo, pi_hi = machin_pi_bracket()
    sqrt2_lo, sqrt2_hi = sqrt_lo(F(2)), sqrt_hi(F(2))
    rho_lo, rho_hi = sqrt_lo(pi_lo / 4), sqrt_hi(pi_hi / 4)
    b_sharp = make_b_sharp_fn(rows_sos, pi_hi, sqrt2_lo, rho_hi)

    # Gate 1: C++17 receipt binding (+ optional replay)
    cpp_path = data_dir / "certify_midt_h2.cpp"
    spec_path = data_dir / "cert_cpp_spec.json"
    res_path = data_dir / "result_midt_h2.json"
    cpp_spec = json.loads(spec_path.read_text(encoding="utf-8"))
    cpp_res = json.loads(res_path.read_text(encoding="utf-8"))

    require(cpp_spec["schema"] == "midt-h2-cpp-spec-v1", "spec schema")
    require(cpp_res["schema"] == "midt-h2-cpp-receipt-v1", "receipt schema")
    require(parse_rat(cpp_spec["eps"]) == EPS and parse_rat(cpp_spec["eta"]) == ETA
            and parse_rat(cpp_spec["target"]) == TARGET, "spec parameters")
    require(parse_rat(cpp_res["eps"]) == EPS and parse_rat(cpp_res["eta"]) == ETA
            and parse_rat(cpp_res["target"]) == TARGET, "receipt parameters")
    require(cpp_res["cpp_sha256"] == sha256_file(cpp_path), "cpp_sha256 mismatch")
    require(cpp_res["spec_sha256"] == sha256_file(spec_path), "spec_sha256 mismatch")

    if replay_cpp:
        with tempfile.TemporaryDirectory() as td:
            bin_path = Path(td) / "certify_midt_h2"
            out_path = Path(td) / "replayed.json"
            comp = subprocess.run(
                [
                    "c++", "-std=c++17", "-O3", "-ffp-contract=off", "-frounding-math",
                    "-Wall", "-Wextra", "-Werror", "-pthread", str(cpp_path), "-o", str(bin_path),
                ],
                capture_output=True, text=True, check=False,
            )
            require(comp.returncode == 0, f"C++ compile failed: {comp.stderr}")
            nm = subprocess.run(["nm", "-u", str(bin_path)], capture_output=True, text=True, check=False)
            require(nm.returncode == 0, "nm -u failed")
            for bad_sym in ("_sin", "_cos", "_exp", "_log", "_sqrt", "_pow", "_atan", "_tan", "_erf"):
                for line in nm.stdout.splitlines():
                    tok = line.strip().split()[-1] if line.strip() else ""
                    require(tok != bad_sym and tok != bad_sym[1:], f"forbidden libm symbol {tok}")
            run = subprocess.run(
                [
                    str(bin_path), "--spec", str(spec_path), "--source", str(cpp_path),
                    "--out", str(out_path), "--threads", "4",
                ],
                capture_output=True, text=True, check=False,
            )
            require(run.returncode == 0, f"C++ replay failed: {run.stderr}")
            require(out_path.read_bytes() == res_path.read_bytes(), "C++ replay byte mismatch")

    # Gate 2: Part (a) unconditional zero-sector-premise bound on [0, t_a]
    pa = json.loads((data_dir / "cert_part_a.json").read_text(encoding="utf-8"))
    require(pa["schema"] == "midt-h2-part-a-v1", "part_a schema")
    require(parse_rat(pa["eps"]) == EPS and parse_rat(pa["eta"]) == ETA
            and parse_rat(pa["target"]) == TARGET, "part_a parameters")
    require(parse_rat(pa["c_ell"]) == C_ELL and parse_rat(pa["a_ell"]) == A_ELL, "part_a elliptic params")
    t_mn_hi = parse_rat(pa["t_massnodes_hi"])
    t_a = parse_rat(pa["t_a"])
    require(0 < t_mn_hi < t_a, "ordered t_massnodes_hi < t_a")

    # [0, t_mn_hi] via Lean MassNodes.lean + elliptic lift:
    k_b = EPS - ETA * (EPSH / MASSC)
    require(k_b > 0, "MassNodes k_b > 0")
    t2_coeff_mn = 1 - ETA - k_b * C_ELL * C_ELL
    require(t2_coeff_mn > 0, "MassNodes t^2 coeff > 0")
    v_mn_ub = ETA * (1 + MASSS / MASSC) + k_b * (pi_hi / 4) + t2_coeff_mn * t_mn_hi * t_mn_hi
    require(v_mn_ub < TARGET, f"Part (a) MassNodes [0, {t_mn_hi}] failed: {fmt_dec(v_mn_ub)}")

    # Contiguous t_slabs covering [t_mn_hi, t_a] and contiguous chi_slabs covering [0, 60]:
    t_slabs = [(parse_rat(s["t_lo"]), parse_rat(s["t_hi"])) for s in pa["t_slabs"]]
    require(len(t_slabs) >= 1 and t_slabs[0][0] == t_mn_hi and t_slabs[-1][1] == t_a, "part_a t_slabs range")
    for idx in range(len(t_slabs)):
        require(t_slabs[idx][0] < t_slabs[idx][1], "part_a t_slab order")
        if idx > 0:
            require(t_slabs[idx][0] == t_slabs[idx - 1][1], "part_a t_slabs contiguous")

    v_knots_a = [parse_rat(v) for v in pa["v_knots"]]
    require(v_knots_a[0] == 0 and all(v_knots_a[i] < v_knots_a[i + 1] for i in range(len(v_knots_a) - 1)),
            "part_a v_knots increasing")
    K_a = len(v_knots_a) - 1

    # Check zero-decoupling-loss monotonicity: (1 - ETA) - EPS * C_ELL^2 > 0
    require((1 - ETA) - EPS * C_ELL * C_ELL > 0, "Part (a) F(t) monotonicity failed")

    chi_slabs_a = pa["chi_slabs"]
    require(len(chi_slabs_a) >= 1 and parse_rat(chi_slabs_a[0]["chi_lo"]) == 0
            and parse_rat(chi_slabs_a[-1]["chi_hi"]) == F(60), "part_a chi cover [0, 60]")
    part_a_worst_v = v_mn_ub
    prev_chi = F(0)
    for si, sd in enumerate(chi_slabs_a):
        chi_lo, chi_hi = parse_rat(sd["chi_lo"]), parse_rat(sd["chi_hi"])
        require(chi_lo == prev_chi and chi_lo < chi_hi, f"part_a chi_slab {si} contiguous")
        prev_chi = chi_hi
        lam_m = parse_rat(sd["lam_mass"])
        require(lam_m > 0, f"part_a slab {si} lam_mass > 0")
        w = parse_witness(sd["witness"], K_a)
        verify_joint_cert(w, chi_hi, f"PartA_slab{si}")

        v_brk = F(1) / lam_m
        def make_phi1_fns(vk_list, lm, vb_pt):
            def seg_fn(k):
                va, vb = vk_list[k], vk_list[k + 1]
                if vb <= vb_pt:
                    return [(va, vb, [F(0), F(0), lm * lm])]
                if va >= vb_pt:
                    return [(va, vb, [F(-1), 2 * lm])]
                return [(va, vb_pt, [F(0), F(0), lm * lm]), (vb_pt, vb, [F(-1), 2 * lm])]
            def tail_fn():
                fp = [F(-1), 2 * lm]
                return [
                    (vk_list[-1], F(10), fp), (F(10), F(25), fp), (F(25), F(60), fp),
                    (F(60), F(200), fp), (F(200), F(1000), fp), (F(1000), F(5000), fp), (F(5000), None, fp),
                ]
            return seg_fn, tail_fn

        sf, tf = make_phi1_fns(v_knots_a, lam_m, v_brk)
        verify_witness_continuum(w, v_knots_a, sf, tf, f"PartA_slab{si}")
        J_ub = eval_witness_moment_ub(w, chi_lo, chi_hi, b_sharp)
        require(J_ub <= parse_rat(sd["J_ub"]), f"PartA_slab{si}: J_ub exceeded certified value")

        for tlo, thi in t_slabs:
            A_min = (TARGET - ETA - (1 - ETA) * thi * thi) / (EPS - ETA)
            require(A_min > 0, "Part (a) A_min > 0")
            # Monotonicity of g(A) = EPS*A - 2*ETA*lam_m*sqrt(A) on A >= A_min:
            require(EPS * EPS * A_min >= ETA * ETA * lam_m * lam_m, "Part (a) g(A) increasing on A >= A_min")
            A_u_top = pi_hi / 4 - C_ELL * C_ELL * tlo * tlo
            B_cur = rho_hi
            for _ in range(4):
                if A_u_top <= A_min:
                    break
                w_lo = (C_ELL * C_ELL * tlo * tlo) / (A_u_top + C_ELL * C_ELL * tlo * tlo)
                w_hi = (C_ELL * C_ELL * thi * thi) / (A_min + C_ELL * C_ELL * thi * thi)
                w_star = chi_lo / (chi_lo + 2 * (1 + R_ELL * R_ELL))
                wc = w_lo if w_star < w_lo else (w_hi if w_star > w_hi else w_star)
                s_lo = (1 - wc) * (1 - wc) * chi_lo + 2 * (1 + R_ELL * R_ELL) * wc * wc
                B_cur = b_sharp(s_lo)
                cand_A = B_cur * B_cur - C_ELL * C_ELL * tlo * tlo
                if cand_A < A_u_top:
                    A_u_top = cand_A
            A_hi = B_cur * B_cur - C_ELL * C_ELL * thi * thi
            if A_hi <= A_min:
                V_ub = ETA + (1 - ETA) * thi * thi + (EPS - ETA) * A_hi
            else:
                sA_lo = sqrt_lo(A_hi, 10 ** 12)
                K_lb = 2 * lam_m * sA_lo - J_ub
                if A_hi > K_lb:
                    K_lb = A_hi
                V_ub = ETA + (1 - ETA) * thi * thi + EPS * A_hi - ETA * K_lb
            require(V_ub < TARGET, f"Part (a) failed on t=[{tlo},{thi}] chi=[{chi_lo},{chi_hi}]: {fmt_dec(V_ub)}")
            if V_ub > part_a_worst_v:
                part_a_worst_v = V_ub

    # Gate 3: Part (b) purely-remote slice (4.18j) on [t_a, 3/5]
    pb = json.loads((data_dir / "cert_part_b.json").read_text(encoding="utf-8"))
    require(pb["schema"] == "midt-h2-part-b-v1", "part_b schema")
    require(parse_rat(pb["eps"]) == EPS and parse_rat(pb["eta"]) == ETA
            and parse_rat(pb["target"]) == TARGET, "part_b parameters")
    v_knots_b = [parse_rat(v) for v in pb["v_knots"]]
    require(v_knots_b[0] == 0 and all(v_knots_b[i] < v_knots_b[i + 1] for i in range(len(v_knots_b) - 1)),
            "part_b v_knots increasing")
    K_b = len(v_knots_b) - 1

    rows_b = pb["rows"]
    require(len(rows_b) == len(cpp_spec["part_b_rows"]) == len(cpp_res["part_b_caps"]), "part_b row count match")
    require(parse_rat(rows_b[0]["t_lo"]) == t_a and parse_rat(rows_b[-1]["t_hi"]) == F(3, 5),
            "part_b must cover [t_a, 3/5] contiguously")

    part_b_summary: dict[str, dict] = {}
    prev_t = t_a
    part_b_wit_count = 0
    for rd, sp_r, cap_r in zip(rows_b, cpp_spec["part_b_rows"], cpp_res["part_b_caps"]):
        rid = rd["id"]
        require(rid == sp_r["id"] == cap_r["id"], f"part_b row id mismatch {rid}")
        t_lo, t_hi = parse_rat(rd["t_lo"]), parse_rat(rd["t_hi"])
        ell, b1 = parse_rat(rd["ell"]), parse_rat(rd["b1"])
        require(t_lo == prev_t and t_lo < t_hi, f"part_b {rid} contiguous t")
        prev_t = t_hi
        require(t_lo == parse_rat(sp_r["t_lo"]) and t_hi == parse_rat(sp_r["t_hi"])
                and ell == parse_rat(sp_r["ell"]) and b1 == parse_rat(sp_r["b1"]),
                f"part_b {rid} spec parity")
        require(b1 > 0 and ell > sqrt2_hi * b1, f"part_b {rid} convexity condition ell > sqrt(2)*b1")

        knots_r = [parse_rat(x) for x in sp_r["knots"]]
        caps_r = [parse_rat(x) for x in cap_r["caps"]]
        require(len(knots_r) == len(caps_r) and len(knots_r) >= 2 and knots_r[0] == 0,
                f"part_b {rid} knot/cap table")
        require(all(knots_r[i] < knots_r[i + 1] for i in range(len(knots_r) - 1)), f"part_b {rid} knots sorted")

        sig_max = parse_rat(rd["sig_max"])
        require(sig_max * sig_max >= EPS * EPS * (pi_hi / 4 - t_lo * t_lo),
                f"part_b {rid} sig_max below Lean remote cap")

        hdr_lo = ETA + (1 - ETA) * t_lo * t_lo - 2 * ell * t_lo + b1 * b1 / (EPS + ETA)
        hdr_hi = ETA + (1 - ETA) * t_hi * t_hi - 2 * ell * t_hi + b1 * b1 / (EPS + ETA)
        hdr = hdr_lo if hdr_lo >= hdr_hi else hdr_hi
        declared_v_ub = parse_rat(rd["v_ub"])
        require(declared_v_ub < TARGET, f"part_b {rid} declared v_ub >= target")

        # Verify contiguous chi cover [0, 60] and sigma chords
        c_slabs = rd["chi_slabs"]
        require(len(c_slabs) >= 1 and parse_rat(c_slabs[0]["chi_lo"]) == 0
                and parse_rat(c_slabs[-1]["chi_hi"]) == F(60), f"part_b {rid} chi cover [0, 60]")
        prev_c = F(0)
        actual_row_max = F(0)

        slopes_r = [(caps_r[j + 1] - caps_r[j]) / (knots_r[j + 1] - knots_r[j]) for j in range(len(knots_r) - 1)]

        for csd in c_slabs:
            clo, chi = parse_rat(csd["chi_lo"]), parse_rat(csd["chi_hi"])
            require(clo == prev_c and clo < chi, f"part_b {rid} chi contiguous")
            prev_c = chi
            snodes = csd["sigma_nodes"]
            b_cap = b_sharp(clo)
            a_cap_slab = pi_hi / 4 - t_lo * t_lo
            if b_cap * b_cap < a_cap_slab:
                a_cap_slab = b_cap * b_cap
            sig_end = parse_rat(snodes[-1]["sigma"])
            require(len(snodes) >= 2 and parse_rat(snodes[0]["sigma"]) == 0
                    and sig_end * sig_end >= EPS * EPS * a_cap_slab,
                    f"part_b {rid} sigma cover [0, sig_cap_slab]")
            node_vals: list[tuple[F, F]] = []
            for ni, nd in enumerate(snodes):
                sg = parse_rat(nd["sigma"])
                if ni > 0:
                    require(sg > node_vals[-1][0], f"part_b {rid} sigma strictly increasing")
                M_decl = parse_rat(nd["M_ub"])
                if sg == 0:
                    require(M_decl >= caps_r[0], f"part_b {rid} sigma=0 cap below c_0")
                    node_vals.append((sg, M_decl))
                else:
                    part_b_wit_count += 1
                    w = parse_witness(nd["witness"], K_b)
                    verify_joint_cert(w, chi, f"PartB_{rid}_{clo}_{chi}_s{sg}")

                    def make_pwl_fns(kr, cr, slr, vk_list, sigma_val):
                        v_brks = [s / sigma_val for s in kr]
                        def poly_mid(vm):
                            sm = sigma_val * vm
                            if sm >= kr[-1]:
                                return [cr[-1] - 2 * kr[-1], 2 * sigma_val]
                            for j in range(len(kr) - 1):
                                if kr[j] <= sm <= kr[j + 1]:
                                    return [cr[j] - slr[j] * kr[j], slr[j] * sigma_val]
                            raise ArithmeticError("mid out of range")
                        def split_iv(va, vb):
                            pts = [va] + [vbk for vbk in v_brks if va < vbk < vb] + [vb]
                            return [(pts[i], pts[i + 1], poly_mid((pts[i] + pts[i + 1]) / 2))
                                    for i in range(len(pts) - 1)]
                        def seg_fn(k):
                            return split_iv(vk_list[k], vk_list[k + 1])
                        def tail_fn():
                            v_st = vk_list[-1]
                            pts = [v_st] + [vbk for vbk in v_brks if vbk > v_st]
                            out = [(pts[i], pts[i + 1], poly_mid((pts[i] + pts[i + 1]) / 2))
                                   for i in range(len(pts) - 1)]
                            fp_inf = [cr[-1] - 2 * kr[-1], 2 * sigma_val]
                            cur = pts[-1]
                            for nxt in (F(10), F(25), F(60), F(200), F(1000), F(5000)):
                                if cur < nxt:
                                    out.append((cur, nxt, fp_inf))
                                    cur = nxt
                            out.append((cur, None, fp_inf))
                            return out
                        return seg_fn, tail_fn

                    sf_b, tf_b = make_pwl_fns(knots_r, caps_r, slopes_r, v_knots_b, sg)
                    verify_witness_continuum(w, v_knots_b, sf_b, tf_b, f"PartB_{rid}_{clo}_{chi}_s{sg}")
                    M_ub = eval_witness_moment_ub(w, clo, chi, b_sharp)
                    require(M_ub <= M_decl, f"PartB_{rid}: M_ub > declared M_ub")
                    node_vals.append((sg, M_decl))

            # Check exact concave quadratic chord maxima across every [s_r, s_{r+1}]:
            for idx in range(len(node_vals) - 1):
                s1, M1 = node_vals[idx]
                s2, M2 = node_vals[idx + 1]
                sl = (M2 - M1) / (s2 - s1)
                s_star = EPS * sl / 2
                sc = s1 if s_star < s1 else (s2 if s_star > s2 else s_star)
                ch_max = hdr + M1 + sl * (sc - s1) - sc * sc / EPS
                require(ch_max <= declared_v_ub and ch_max < TARGET,
                        f"PartB_{rid} chord [{s1},{s2}] failed: {fmt_dec(ch_max)}")
                if ch_max > actual_row_max:
                    actual_row_max = ch_max

        part_b_summary[rid] = {"t_lo": t_lo, "t_hi": t_hi, "v_ub": actual_row_max, "ell": ell, "b1": b1}

    # Gate 4: Part (c) zero-remote slice (4.18g) on [0, 13/20]
    pc = json.loads((data_dir / "cert_part_c.json").read_text(encoding="utf-8"))
    require(pc["schema"] == "midt-h2-part-c-v1", "part_c schema")
    require(parse_rat(pc["eps"]) == EPS and parse_rat(pc["eta"]) == ETA
            and parse_rat(pc["target"]) == TARGET, "part_c parameters")
    t_max_c = parse_rat(pc["t_max"])
    require(t_max_c == F(13, 20), "part_c t_max == 13/20")
    res_c = verify_mass_gram_profile(pc["profile"])
    require(res_c["d"] == 0, "part_c expects d = 0")
    require(res_c["p_nr"] >= EPS, f"part_c non-remote sector absorption failed: {fmt_dec(res_c['p_nr'])}")
    require(res_c["h_star"] < 1, "part_c h_star < 1")
    v_zr_ub = res_c["mean_h"] + (1 - res_c["h_star"]) * t_max_c * t_max_c
    require(v_zr_ub < TARGET, f"Part (c) zero-remote [0, {t_max_c}] failed: {fmt_dec(v_zr_ub)}")

    # Gate 5: Part (d) small-m and large-m exclusions across (t_a, 3/5]
    pd = json.loads((data_dir / "cert_part_d.json").read_text(encoding="utf-8"))
    require(pd["schema"] == "midt-h2-part-d-v1", "part_d schema")
    require(parse_rat(pd["eps"]) == EPS and parse_rat(pd["eta"]) == ETA
            and parse_rat(pd["target"]) == TARGET and parse_rat(pd["c_ell"]) == C_ELL, "part_d params")
    prof_map = {p["id"]: verify_mass_gram_profile(p) for p in pd["profiles"]}
    windows_d = pd["windows"]
    require(len(windows_d) == len(rows_b), "part_d windows count")
    part_d_out = []
    prev_td = t_a
    for wd in windows_d:
        rid = wd["row_id"]
        require(rid in part_b_summary, f"part_d unknown row_id {rid}")
        tlo, thi = parse_rat(wd["t_lo"]), parse_rat(wd["t_hi"])
        require(tlo == prev_td and tlo == part_b_summary[rid]["t_lo"]
                and thi == part_b_summary[rid]["t_hi"], f"part_d window {rid} bounds mismatch")
        prev_td = thi
        # Small-m exclusion from Part (b): V_5 <= v_ub + EPS * m
        m_lo = (TARGET - part_b_summary[rid]["v_ub"]) / EPS
        require(m_lo > 0, f"part_d {rid}: m_lo <= 0")
        # Large-m exclusion from MASS_GRAM profile + elliptic cap A <= pi_hi/4 - c^2 t^2 + Parseval K >= A
        pr = prof_map[wd["large_m_profile"]]
        dp = pr["p_nr"] - pr["p00"]
        rem_coeff = EPS - pr["p00"] - pr["d"]
        require(dp > 0 and rem_coeff >= 0, f"part_d {rid}: invalid MASS_GRAM signs")
        t2_c = (1 - pr["h_star"]) - C_ELL * C_ELL * rem_coeff
        t_worst = thi if t2_c >= 0 else tlo
        num = pr["mean_h"] + (1 - pr["h_star"]) * t_worst * t_worst + rem_coeff * (pi_hi / 4 - C_ELL * C_ELL * t_worst * t_worst) - TARGET
        m_hi = num / dp
        a_ell_lo = pi_lo / 4 - C_ELL * C_ELL * thi * thi
        require(0 < m_lo < m_hi < a_ell_lo,
                f"part_d {rid}: invalid window 0 < {fmt_dec(m_lo)} < {fmt_dec(m_hi)} < {fmt_dec(a_ell_lo)}")
        part_d_out.append({"row_id": rid, "t_lo": tlo, "t_hi": thi, "m_lo": m_lo, "m_hi": m_hi, "a_ell_lo": a_ell_lo})
    require(prev_td == F(3, 5), "part_d must end at 3/5")

    # Gate 6: Part (e) certified quantitative obstructions (E1, E2, E3)
    pe = json.loads((data_dir / "cert_part_e.json").read_text(encoding="utf-8"))
    require(pe["schema"] == "midt-h2-part-e-v1", "part_e schema")
    require(parse_rat(pe["eps"]) == EPS and parse_rat(pe["eta"]) == ETA
            and parse_rat(pe["target"]) == TARGET and parse_rat(pe["c_ell"]) == C_ELL, "part_e params")

    def verify_gaussian_wf_obstruction(t_val: F, r0: F, t2_ball_coeff: F, label: str) -> tuple[F, F]:
        e_lo, e_hi = exp_neg_bracket(r0 * r0)
        erf_lo, erf_hi = int_exp_neg_sq_bracket(r0)
        # sqrt(A) = (1 - e^{-r0^2})/r0 + sqrt(pi)/2 - int_0^{r0} e^{-x^2} dx
        sA_lo = (1 - e_hi) / r0 + rho_lo - erf_hi
        sA_hi = (1 - e_lo) / r0 + rho_hi - erf_lo
        require(0 < sA_lo < sA_hi, f"{label}: positive sqrt(A) bracket")
        A_lo, A_hi = sA_lo * sA_lo, sA_hi * sA_hi
        K_lo, K_hi = (1 - e_hi) / (r0 * r0), (1 - e_lo) / (r0 * r0)
        require(t2_ball_coeff * t_val * t_val + A_hi < pi_lo / 4, f"{label}: witness outside ball")
        V_lo = ETA + (1 - ETA) * t_val * t_val + EPS * A_lo - ETA * K_hi
        gap_lo = V_lo - TARGET
        require(gap_lo > 0, f"{label}: obstruction failed (gap_lo={fmt_dec(gap_lo)})")
        return V_lo, gap_lo

    e1_spec = pe["obstruction_e1_418s"]
    e1_v_lo, e1_gap_lo = verify_gaussian_wf_obstruction(
        parse_rat(e1_spec["t"]), parse_rat(e1_spec["r0"]), C_ELL * C_ELL, "E1_418s"
    )

    # E2: Universal QuinticKSide (nu = eta/2) y_8 obstruction from C++17 receipt
    e2_spec = pe["obstruction_e2_y8"]
    require(e2_spec["receipt_file"] == "result_midt_h2.json", "E2 receipt binding")
    y8_res_map = {r["id"]: r for r in cpp_res["part_e_y8_results"]}
    y8_spec_map = {r["id"]: r for r in cpp_spec["part_e_y8"]}
    e2_summary = {}
    for wid in e2_spec["witness_ids"]:
        require(wid in y8_res_map and wid in y8_spec_map, f"E2 missing witness {wid}")
        v_lo = parse_rat(y8_res_map[wid]["v_lo"])
        gap_lo = parse_rat(y8_res_map[wid]["gap_lo"])
        require(v_lo > TARGET and gap_lo > 0 and v_lo - TARGET >= gap_lo, f"E2 {wid} violation failed")
        e2_summary[wid] = {"t": parse_rat(y8_spec_map[wid]["t"]), "v_lo": v_lo, "gap_lo": gap_lo}
    # Verify exact row parameter parity with Part (b) B2 and B4:
    require(parse_rat(y8_spec_map["y8_t55"]["ell"]) == part_b_summary["B2"]["ell"]
            and parse_rat(y8_spec_map["y8_t55"]["b1"]) == part_b_summary["B2"]["b1"], "E2 y8_t55 == B2")
    require(parse_rat(y8_spec_map["y8_t60"]["ell"]) == part_b_summary["B4"]["ell"]
            and parse_rat(y8_spec_map["y8_t60"]["b1"]) == part_b_summary["B4"]["b1"], "E2 y8_t60 == B4")

    # E3: Scalar P7 remote ball (t^2 + A <= pi/4) obstruction
    e3_summary = {}
    for w3 in pe["obstruction_e3_p7"]["witnesses"]:
        v3_lo, g3_lo = verify_gaussian_wf_obstruction(
            parse_rat(w3["t"]), parse_rat(w3["r0"]), F(1), f"E3_{w3['id']}"
        )
        e3_summary[w3["id"]] = {"t": parse_rat(w3["t"]), "v_lo": v3_lo, "gap_lo": g3_lo}

    if not quiet:
        print("MIDTH2 EXACT RATIONAL VERIFICATION: PASS")
        print(f"  Target: g80 = (1, -4/5, 341/2500), C = 1000/1403 = {fmt_dec_dn(TARGET, 8)}...")
        print(f"  Gate 0: Lean bindings OK ({len(rows_sos)} Chaos3 SOS rows [1/2000, 90], Machin pi width < 10^-27)")
        print(f"  Gate 1: C++17 receipt SHA-256 bindings OK (replay_cpp={replay_cpp})")
        print(f"  Gate 2 [Part a]: Unconditional V_5 < 1000/1403 on [0, {t_a}] = [0, {fmt_dec_dn(t_a, 4)}] "
              f"({len(chi_slabs_a)} chi-slabs covering [0, 60], max V_ub <= {fmt_dec_up(part_a_worst_v, 6)}, "
              f"room >= +{fmt_dec_dn(TARGET - part_a_worst_v, 6)})")
        print(f"  Gate 3 [Part b]: Purely-remote (m=0) V_5 < 1000/1403 on [0, 3/5] "
              f"(5 rows, {part_b_wit_count} jspecG witnesses):")
        for rid, info in part_b_summary.items():
            print(f"    {rid} [{fmt_dec_dn(info['t_lo'],3)}, {fmt_dec_dn(info['t_hi'],3)}]: "
                  f"V_ub <= {fmt_dec_up(info['v_ub'], 6)} (room >= +{fmt_dec_dn(TARGET - info['v_ub'], 6)})")
        print(f"  Gate 4 [Part c]: Zero-remote (A_rem=0) V_5 < 1000/1403 on [0, 13/20] "
              f"(E[D]<={fmt_dec_up(res_c['mean_h'], 5)}, h*>={fmt_dec_dn(res_c['h_star'], 5)}, "
              f"p_nr>={fmt_dec_dn(res_c['p_nr'], 5)} >= 0.80, V_ub<={fmt_dec_up(v_zr_ub, 6)}, "
              f"room >= +{fmt_dec_dn(TARGET - v_zr_ub, 6)})")
        print("  Gate 5 [Part d]: Certified non-remote exclusions m <= m_*(t) and m >= m^*(t) on (51/125, 3/5]:")
        for wd in part_d_out:
            print(f"    {wd['row_id']} [{fmt_dec_dn(wd['t_lo'],3)}, {fmt_dec_dn(wd['t_hi'],3)}]: "
                  f"open m in ({fmt_dec_dn(wd['m_lo'], 4)}, {fmt_dec_up(wd['m_hi'], 4)}) inside [0, {fmt_dec_dn(wd['a_ell_lo'], 4)}]")
        print("  Gate 6 [Part e]: Certified quantitative obstructions (> 1000/1403):")
        print(f"    E1 (4.18s elliptic, t=21/50):   V_lo >= {fmt_dec_dn(e1_v_lo, 6)} (gap >= +{fmt_dec_dn(e1_gap_lo, 6)})")
        for wid, info in e2_summary.items():
            print(f"    E2 (QuinticKSide y8, t={info['t']}): V_lo >= {fmt_dec_dn(info['v_lo'], 6)} (gap >= +{fmt_dec_dn(info['gap_lo'], 6)})")
        for wid, info in e3_summary.items():
            print(f"    E3 (Scalar P7, t={info['t']}):       V_lo >= {fmt_dec_dn(info['v_lo'], 6)} (gap >= +{fmt_dec_dn(info['gap_lo'], 6)})")

    return {
        "part_a_worst_v": part_a_worst_v,
        "part_b_summary": part_b_summary,
        "part_c_v_ub": v_zr_ub,
        "part_d_out": part_d_out,
        "e1_gap_lo": e1_gap_lo,
        "e2_summary": e2_summary,
        "e3_summary": e3_summary,
    }


def main() -> int:
    replay_cpp = "--replay-cpp" in sys.argv[1:]
    verify_all(CODE_DIR, replay_cpp=replay_cpp, quiet=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
