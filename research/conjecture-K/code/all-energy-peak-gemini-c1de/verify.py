#!/usr/bin/env python3
"""Zero-float, zero-assert exact rational verifier for All-Energy Six-Sector Peak K (#971).

Agent-ID: gemini-c1de. Closes #971, Refs #918, #826, #436, #177.
Python 3 standard library only (`python3 -IB` and `python3 -IB -O` execute identical checks).
Zero floating-point literals, types, or operations; zero `assert` statements.

Verifies:
  1. Upstream SHA-256 integrity across all 9 public JSON inputs:
     `profile-caps.json` (STATUS 3.3), `deficit_dual_profile_caps.json` (STATUS 11.50),
     `duals.json` (STATUS 8.13d), `barriers.json` (STATUS 11.49a), the 4 spline witnesses
     `deficit_structure_content_witness_absolute{,30,35,44}.json` (STATUS 11.49), and
     `cert_kernels.json` (STATUS 7.5.18 / KBUC).
  2. Self-contained zero-float re-verification of all 6 whole-ray score barrier rows of
     STATUS 11.49a (`.032, .0307, .0285, .0245, .0191, .0133` on `[.0463, .051, .06, .08, .12, .25, inf)`),
     plus 220-bit outward-rounded Peak radial moments `V^(0)(0)..V^(8)(0)` and 4-node
     Gauss-Radau Laplace curvature `-F''(u) <= w_0 (2 + chi) + M / u` (STATUS 3.3b).
  3. Theorem 1 (Reviewed inputs 2.7, 2.7a, 7.1.6, 11.30, 11.49 + 7.5.18 Theorem 1):
     - (a) All-energy tilt-shift Stein score bound: exact Bernstein verification of the
       angular norm quartic `11/72 - (3 A^2 - 2 A B + 3 B^2)/8 >= 0` on `[0, 1]`, monotone
       1D t-grid enclosure `0 <= m_shift''(x) < 27/100` on `[0, inf)` (`m_shift''(0) = 0`,
       positive on `(0, inf)`) proving universal
       `||c_{1/2}(q) - c_{3/5}(q)||_2 < (13/250) sqrt(delta) = 0.052 sqrt(delta)` for all u > 0,
       7 pinned 60-cell C^1 cubic spline ODE supersolutions sharpening the coefficient down to
       `13/400 = 0.0325` across `[0.0463, 0.40]`, and 8 refined 80-cell `11.49a` whole-ray
       score barriers on `[0.068, 0.25]`.
     - (b) Multi-slope Gaussian-probe Fenchel-Young envelopes on `[0, inf)` (with exact
       `[25, inf)` ray branch and `19 e^{-18}` tail) for both the tilt-shift `dh` and `c_{1/2}`
       from `cert_kernels.json`.
  4. Theorem 2 (Resting on 7.5.17 Theorem 2, KUOS, **P + C, author only**, 7.5.18, KBUC,
     **P + C, author only**, and 6.3.43, KRAW, **P + C, author only** via 3.3b's origin radial
     derivative formulas, alongside reviewed 2.7, 3.3, 3.3b, 3.4, 6.3.32, 7.1.6, 7.5.13, 7.5.14,
     8.13d, 11.30, 11.49, 11.49a, and 3.14 [C]; full all-energy assembly with 7.5.16 on
     `0 <= u <= 0.0463` additionally inherits 7.5.16's stated `3.19/3.29` author-only inputs and
     `11.61` exempt box):
     - Exact whole-ray Bernstein verification (`check_stein_node_exact`) of every referenced
       legacy and newly generated Stein dual, with zero unused duals.
     - Exact gap-free 2D rectangle partition of `[463/10000, 2/5] x [0, 42]` and exact 1D
       `[0, V_cut]` partitions, certifying `Lambda_hat(G) < S_lo - 5e-6` across ALL
       `(u, chi) in [0.0463, 0.40] x [0, 42]` and ALL `(V, W) in [0, inf)^2`, plus high-energy
       Jensen closure across `u >= 2/5`.
  5. Theorem 3 (Zero-radius all-energy Peak-ray homothety consumer extensions, `mu = eps * p_0 <= 1`,
     requiring ZERO response-radius or ellipsoid inputs; certifies both the wider `#971` intervals
     at `> 9e-8` and the inner `> 1e-6` subintervals):
     - `8.13(i)` (`eps = 3/4`, `< 500/701`): `[33021/40000, 17027/20000] = [0.825525, 0.851350]` (`> 1.14e-7`;
       inner `[516/625, 8513/10000] = [0.8256, 0.8513]` `> 1.80e-6`; closes Rows 3 & 4 `[0.826, 0.842]`)
     - `8.10` (`eps = 299/400`, `< 713263/10^6`): `[16427/20000, 16999/20000] = [0.821350, 0.849950]` (`> 2.91e-7`;
       inner `[4107/5000, 8499/10000] = [0.8214, 0.8499]` `> 1.71e-6`; closes Rows 2-6 `[0.8215, 0.8465]`)
     - `8.13(ii)` (`eps = 94/125`, `< 500/701`): `[20716/25000, 21318/25000] = [0.828640, 0.852720]` (`> 9.99e-8`;
       inner `[10359/12500, 5329/6250] = [0.82872, 0.85264]` `> 2.02e-6`; closes Row 7 `[0.831, 0.840]`)
     - `8.13d` (`eps = 94/125`, `< 713245/10^6`): `[41479/50000, 42589/50000] = [0.829580, 0.851780]` (`> 9.18e-8`,
       within `10^-5` of `8.13d`'s `0.82957` floor; inner `[82963/100000, 85173/100000] = [0.82963, 0.85173]` `> 1.19e-6`)
     - `8.1 / 8.7` (`eps = 1891/2500`, `< 500/701`): `[20853/25000, 21427/25000] = [0.834120, 0.857080]` (`> 1.81e-7`;
       inner `[4171/5000, 857/1000] = [0.8342, 0.8570]` `> 2.01e-6`).
"""

import argparse
from bisect import bisect_right
from fractions import Fraction as F
import hashlib
import json
from math import comb, factorial, isqrt
from pathlib import Path
import sys

sys.dont_write_bytecode = True


class VerificationError(RuntimeError):
    """Raised whenever any exact rational, symbolic, or certificate check fails."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise VerificationError(msg)


def fmt_dec(q: F, digits: int = 8) -> str:
    """Truncate toward -infinity for certified lower bounds."""
    q = F(q)
    unit = 10**digits
    if q >= 0:
        scaled = (q.numerator * unit) // q.denominator
        return f"{scaled // unit}.{str(scaled % unit).zfill(digits)}"
    aq = -q
    scaled = (aq.numerator * unit + aq.denominator - 1) // aq.denominator
    return f"-{scaled // unit}.{str(scaled % unit).zfill(digits)}"


def fmt_dec_up(q: F, digits: int = 8) -> str:
    """Round toward +infinity for certified upper bounds."""
    q = F(q)
    unit = 10**digits
    if q >= 0:
        scaled = (q.numerator * unit + q.denominator - 1) // q.denominator
        return f"{scaled // unit}.{str(scaled % unit).zfill(digits)}"
    aq = -q
    scaled = (aq.numerator * unit) // aq.denominator
    if scaled == 0:
        return f"0.{'0' * digits}"
    return f"-{scaled // unit}.{str(scaled % unit).zfill(digits)}"


def parse_q(s: str) -> F:
    """Exact rational string parser (accepts integer, p/q, or exact decimal string; zero float)."""
    check(isinstance(s, str), f"parse_q expects str, got {type(s)!r}")
    t = s.strip()
    check(len(t) > 0 and "x" not in t.lower(), f"invalid rational string: {s!r}")
    return F(t)


def parse_hex(s: str) -> F:
    """Pure integer parser for IEEE-754 hexfloats and integer/rational strings (zero float)."""
    check(isinstance(s, str), f"parse_hex expects str, got {type(s)!r}")
    t = s.strip()
    check(len(t) > 0, "empty numeric string")
    sign = -1 if t.startswith("-") else 1
    if t[0] in "+-":
        t = t[1:]
    if t.startswith(("0x", "0X")):
        body = t[2:]
        check("p" in body or "P" in body, f"hexfloat missing exponent: {s!r}")
        mant_str, exp_str = body.lower().split("p", 1)
        exp = int(exp_str, 10)
        ip, fp = mant_str.split(".", 1) if "." in mant_str else (mant_str, "")
        digits_hex = ip + fp
        check(len(digits_hex) > 0, f"empty hex mantissa: {s!r}")
        mant = int(digits_hex, 16)
        if mant == 0:
            return F(0)
        sh = exp - 4 * len(fp)
        val = F(mant << sh, 1) if sh >= 0 else F(mant, 1 << (-sh))
        return -val if sign < 0 else val
    check("." not in t and "e" not in t.lower(), f"decimal float string forbidden in hexfloat: {s!r}")
    val = F(t)
    return -val if sign < 0 else val


def parse_iv(pair) -> tuple[F, F]:
    check(isinstance(pair, list) and len(pair) == 2, f"expected 2-element interval list, got {pair!r}")
    lo, hi = parse_hex(pair[0]), parse_hex(pair[1])
    check(lo <= hi, f"inverted interval [{fmt_dec(lo)}, {fmt_dec_up(hi)}]")
    return lo, hi


def rat_sqrt_lo(q: F, scale: int = 10**11) -> F:
    q = F(q)
    check(q >= 0, "rat_sqrt_lo negative input")
    if q == 0:
        return F(0)
    r = isqrt((q.numerator * scale * scale) // q.denominator)
    out = F(r, scale)
    check(out * out <= q, "rat_sqrt_lo internal failure")
    return out


def rat_sqrt_hi(q: F, scale: int = 10**11) -> F:
    q = F(q)
    check(q >= 0, "rat_sqrt_hi negative input")
    if q == 0:
        return F(0)
    q_int, rem = divmod(q.numerator * scale * scale, q.denominator)
    r = isqrt(q_int)
    if r * r < q_int or rem > 0:
        r += 1
    out = F(r, scale)
    check(out * out >= q, "rat_sqrt_hi internal failure")
    return out


# ============================================================================
# 1. Constants, Pinned Upstream SHA-256 Digests, & 220-Bit Interval Arithmetic
# ============================================================================
A_PK = F(699, 1250)
B_PK = F(179, 1250)
L0_PK = F(2114, 2500)
EPS_PK = F(1891, 2500)
P_PK = F(2500, 1891)
RHO_PK = F(5053, 10000)
DEN_PK = 1 + RHO_PK * RHO_PK
C_ISO_PK = F(6, 25)
C6_EXACT = F(4045313, 100000)
S_LO = F(13739535256614, 10**13)
S_HI = F(13739535256616, 10**13)
U_BAND_START = F(463, 10000)
U_BAND_END = F(2, 5)

SHIFT_DELTA_SLOPE_UNIV = F(13, 250)
EXPECTED_SHIFT_SPLINE_BANDS = [
    (F(463, 10000), F(17, 250), F(427, 10000)),
    (F(17, 250), F(11, 125), F(203, 5000)),
    (F(11, 125), F(11, 100), F(389, 10000)),
    (F(11, 100), F(13, 100), F(373, 10000)),
    (F(13, 100), F(31, 200), F(9, 250)),
    (F(31, 200), F(1, 5), F(173, 5000)),
    (F(1, 5), F(2, 5), F(13, 400)),
]
C12_LIN_CAP = F(167, 1000)
C35_LIN_CAP = F(139, 1000)
ERR_LIN_CAP = F(7, 2000)

UPSTREAM_SHA256 = {
    "code/audit-2026-11-15-codex-a7c4/remote_stein_original/profile-caps.json":
        "01c2e2a7b4af452ce8729ec47cb0cd2c3aa7e1368c6b58336270c2a19b349514",
    "sources/received-2026-11-15-tilted-sector/deficit_dual_profile_caps.json":
        "3b176de011c935fa38bd03601a064bd37c8d730961914315326092b9858b24ff",
    "code/uncapped-peak-consumer-codex-a7c4/duals.json":
        "9b443f045810a05c90cc954114e4cb38cf21fb02deab4ebe3e4c0b84c71ce4ee",
    "code/uncapped-stein-score-codex-a7c4/barriers.json":
        "f931e1cf6fb2d81d908cf36af7415ec117a7d926d260197d799d132e49ab20bc",
    "code/band-uncapped-six-sector-gemini-c1de/cert_kernels.json":
        "61ccbb14689bdfd499e010c3512b96a17290062e5c9362581c5a700a159a0483",
    "code/tilted-sector-2026-11-15/deficit_structure_content_witness_absolute.json":
        "2db0596069ea33bf8cb1a3ac7db07b53c55f4d161f4d7f8498beeb5390125196",
    "code/tilted-sector-2026-11-15/deficit_structure_content_witness_absolute30.json":
        "f393ddc6b8f88039bcba2f4d351d0c4315fd7866cd9b37bd61546a258dfee50e",
    "code/tilted-sector-2026-11-15/deficit_structure_content_witness_absolute35.json":
        "5b8080128ad1791fd57a491abbf814c996806fe32cd8213f16171580514a92e4",
    "code/tilted-sector-2026-11-15/deficit_structure_content_witness_absolute44.json":
        "581f7e90ec6fe1a52e42271d43b5e337319a93fdcd37b2b934b87a7ce53b21c6",
}

EXTRA_SCORE_SPECS = [
    (F(17, 250), F(2, 25), F(268, 10000)),
    (F(11, 125), F(1, 10), F(231, 10000)),
    (F(1, 10), F(23, 200), F(213, 10000)),
    (F(23, 200), F(13, 100), F(195, 10000)),
    (F(13, 100), F(3, 20), F(179, 10000)),
    (F(3, 20), F(7, 40), F(163, 10000)),
    (F(7, 40), F(41, 200), F(148, 10000)),
    (F(41, 200), F(1, 4), F(134, 10000)),
]

SCORE_BARRIERS_11_49A = [
    (F(463, 10000), F(51, 1000), F(32, 1000)),
    (F(51, 1000), F(6, 100), F(307, 10000)),
    (F(6, 100), F(8, 100), F(285, 10000)),
    (F(8, 100), F(12, 100), F(245, 10000)),
    (F(12, 100), F(25, 100), F(191, 10000)),
    (F(25, 100), None, F(133, 10000)),
]

COMBINED_SCORE_LADDER = [
    (F(463, 10000), F(51, 1000), F(32, 1000)),
    (F(51, 1000), F(6, 100), F(307, 10000)),
    (F(6, 100), F(17, 250), F(285, 10000)),
    (F(17, 250), F(2, 25), F(268, 10000)),
    (F(2, 25), F(11, 125), F(245, 10000)),
    *EXTRA_SCORE_SPECS[1:],
    (F(1, 4), None, F(133, 10000)),
]

BITS = 220
SCALE = 1 << BITS


class Iv:
    __slots__ = ("lo", "hi")

    def __init__(self, lo, hi=None):
        lo_q = F(lo)
        hi_q = F(lo_q if hi is None else hi)
        check(lo_q <= hi_q, f"Inverted Iv [{fmt_dec(lo_q)}, {fmt_dec_up(hi_q)}]")
        self.lo = F((lo_q * SCALE).__floor__(), SCALE)
        self.hi = F((hi_q * SCALE).__ceil__(), SCALE)

    @staticmethod
    def lift(x):
        return x if isinstance(x, Iv) else Iv(x)

    def __add__(self, x):
        x = self.lift(x)
        return Iv(self.lo + x.lo, self.hi + x.hi)

    __radd__ = __add__

    def __neg__(self):
        return Iv(-self.hi, -self.lo)

    def __sub__(self, x):
        return self + (-self.lift(x))

    def __rsub__(self, x):
        return self.lift(x) + (-self)

    def __mul__(self, x):
        x = self.lift(x)
        ends = (self.lo * x.lo, self.lo * x.hi, self.hi * x.lo, self.hi * x.hi)
        return Iv(min(ends), max(ends))

    __rmul__ = __mul__

    def __truediv__(self, x):
        x = self.lift(x)
        check(x.lo > 0 or x.hi < 0, f"Iv division by 0: [{fmt_dec(x.lo)}, {fmt_dec_up(x.hi)}]")
        return self * Iv(F(1) / x.hi, F(1) / x.lo)

    def __rtruediv__(self, x):
        return self.lift(x) / self

    def sqrt(self):
        check(self.lo >= 0, f"sqrt of negative Iv lo={fmt_dec(self.lo)}")
        low = isqrt((self.lo.numerator << (2 * BITS)) // self.lo.denominator)
        num_scaled = self.hi.numerator << (2 * BITS)
        q_int, rem = divmod(num_scaled, self.hi.denominator)
        high = isqrt(q_int)
        if high * high < q_int or rem > 0:
            high += 1
        return Iv(F(low, SCALE), F(high, SCALE))


def atan_recip(n: int) -> Iv:
    cnt = 160
    q = F(1, n)
    tot = sum(F((-1) ** k, 2 * k + 1) * (q ** (2 * k + 1)) for k in range(cnt))
    return Iv(tot, tot + (q ** (2 * cnt + 1)) / F(2 * cnt + 1))


PI = 16 * atan_recip(5) - 4 * atan_recip(239)
SQRT_PI = PI.sqrt()
SQRT_2 = Iv(2).sqrt()


def exp_pos(r: F, cnt: int = 180) -> Iv:
    r = F(r)
    check(0 <= r < cnt // 2, f"exp_pos out of range: {fmt_dec(r)}")
    tot = sum((r**k) / F(factorial(k)) for k in range(cnt))
    first = (r**cnt) / F(factorial(cnt))
    return Iv(tot, tot + first / (1 - r / F(cnt + 1)))


def exp_neg_iv(x: F, cnt: int = 180) -> Iv:
    x = F(x)
    check(x >= 0, "exp_neg_iv expects x >= 0")
    return F(1) / exp_pos(x, cnt=cnt)


def exp_neg_hi_fast(x: F, cnt: int = 90) -> F:
    x = F(x)
    check(x >= 0, "exp_neg_hi_fast expects x >= 0")
    tot = F(1)
    term = F(1)
    for k in range(1, cnt):
        term = term * x / k
        tot += term
    return F(1) / tot


def j0_iv(a: F, b: F) -> Iv:
    a, b = F(a), F(b)
    check(a > 0 and b > 0, "j0_iv expects a, b > 0")
    r = a / b
    cnt = 180
    check(r < 12, "j0_iv expects a/b < 12")
    tot = sum(((-r) ** k) / F(factorial(k) * (2 * k + 1)) for k in range(cnt))
    nxt = (r**cnt) / F(factorial(cnt) * (2 * cnt + 1))
    erf_s = Iv(tot, tot + nxt)
    return exp_pos(r) * (PI / (b * Iv(r).sqrt()) - 2 * SQRT_PI * erf_s / b)


# ============================================================================
# 2. Exact Rational Polynomial & Bernstein Utilities (Ascending Powers)
# ============================================================================
def poly_add(*ps: list[F]) -> list[F]:
    z = [F(0)] * max(map(len, ps))
    for p in ps:
        for i, c in enumerate(p):
            z[i] += c
    return z


def poly_mul(p: list[F], q: list[F]) -> list[F]:
    z = [F(0)] * (len(p) + len(q) - 1)
    for i, a in enumerate(p):
        for j, b in enumerate(q):
            z[i + j] += a * b
    return z


def poly_pow(p: list[F], k: int) -> list[F]:
    r = [F(1)]
    for _ in range(k):
        r = poly_mul(r, p)
    return r


def poly_scale(p: list[F], c: F) -> list[F]:
    c = F(c)
    return [x * c for x in p]


def poly_shift(p: list[F], k: int) -> list[F]:
    return [F(0)] * k + list(p)


def poly_affine(p: list[F], a: F, d: F) -> list[F]:
    a, d = F(a), F(d)
    return [sum(p[j] * comb(j, i) * (a ** (j - i)) * (d**i) for j in range(i, len(p))) for i in range(len(p))]


def bernstein_1d(p: list[F], a: F, b: F) -> list[F]:
    p_aff = poly_affine(p, a, b - a)
    n = len(p_aff) - 1
    return [sum(p_aff[j] * F(comb(k, j), comb(n, j)) for j in range(k + 1)) for k in range(n + 1)]


def positive_on(p: list[F], a: F, b: F, depth: int = 20) -> bool:
    cs = bernstein_1d(p, a, b)
    if min(cs) >= 0:
        return True
    if cs[0] < 0 or cs[-1] < 0 or depth == 0:
        return False
    mid = (a + b) / 2
    return positive_on(p, a, mid, depth - 1) and positive_on(p, mid, b, depth - 1)


def tail_positive(p: list[F], a: F) -> bool:
    return min(poly_affine(p, a, F(1))) >= 0


# ============================================================================
# 3. Self-Contained Verification of Upstream Inputs (11.49a & 3.3b Radau)
# ============================================================================
def verify_upstream_digests(ck_dir: Path) -> None:
    for rel_path, expected in UPSTREAM_SHA256.items():
        p = ck_dir / rel_path
        check(p.is_file(), f"missing upstream file: {rel_path}")
        actual = hashlib.sha256(p.read_bytes()).hexdigest()
        check(actual == expected, f"SHA-256 mismatch on {rel_path}: {actual} != {expected}")


class CubicHermiteSpline:
    def __init__(self, values: list[F], slopes: list[F]):
        self.n = len(values) - 1
        check(self.n > 0 and len(values) == len(slopes), "spline dimension mismatch")
        self.pieces = []
        n = self.n
        for i in range(n):
            jump = values[i + 1] - values[i]
            self.pieces.append((
                values[i],
                slopes[i],
                3 * n * n * jump - n * (2 * slopes[i] + slopes[i + 1]),
                n * n * (slopes[i] + slopes[i + 1] - 2 * n * jump),
            ))

    def jet(self, x: F, mid: F) -> tuple[F, F, F, F]:
        i = int(self.n * mid)
        a, b, c, d = self.pieces[i]
        t = x - F(i, self.n)
        return (a + t * (b + t * (c + t * d)), b + t * (2 * c + 3 * d * t), 2 * c + 6 * d * t, 6 * d)


def spline_ordinates(jets, x: F, y: F, energy=None) -> tuple[F, F, F, F]:
    def val_slope(jet, z: F):
        f, df, ddf, dddf = jet
        if energy is None:
            return f, df
        return (F(5, 3) * f + z * df - energy * ddf / 2, F(8, 3) * df + z * ddf - energy * dddf / 2)

    a, da = val_slope(jets[0], x)
    b, db = val_slope(jets[1], y)
    return (a, a + (y - x) * da / 3, b - (y - x) * db / 3, b)


def dominates_source_bernstein(targets, candidates, depth: int = 0) -> bool:
    if any(all(a >= b for a, b in zip(targets, old)) for old in candidates):
        return True
    if depth >= 12:
        return False

    def halves(poly):
        a, b, c, d = poly
        ab, bc, cd = (a + b) / 2, (b + c) / 2, (c + d) / 2
        l, r = (ab + bc) / 2, (bc + cd) / 2
        return ((a, ab, l, (l + r) / 2), ((l + r) / 2, r, cd, d))

    left, right = halves(targets)
    lsrc, rsrc = zip(*(halves(poly) for poly in candidates))
    return dominates_source_bernstein(left, lsrc, depth + 1) and dominates_source_bernstein(right, rsrc, depth + 1)


def verify_score_barrier_list(rows: list[dict], specs: list, sources: list, edges: list[F], label: str) -> None:
    check(isinstance(rows, list) and len(rows) == len(specs), f"{label} row count mismatch")
    for idx, (row, (exp_lo, exp_hi, exp_gam)) in enumerate(zip(rows, specs)):
        u0 = parse_q(row["lo"])
        u1 = None if row["hi"] is None else parse_q(row["hi"])
        check(u0 == exp_lo and u1 == exp_hi, f"{label} row {idx} energy coverage mismatch")
        alpha, beta, price = parse_q(row["alpha"]), parse_q(row["beta"]), parse_q(row["gamma"])
        check(min(alpha, beta) >= 0 and price == exp_gam, f"{label} row {idx} price mismatch")
        left = alpha * alpha * F(13, 400)
        right = beta * beta * F(11, 108)
        room = price - left - right
        check(room >= 0 and room * room >= 4 * left * right, f"{label} row {idx} angular price failed")
        vals = [F(int(v), 10**10) for v in row["values"]]
        ders = [F(int(v), 10**10) for v in row["derivatives"]]
        new_sp = CubicHermiteSpline(vals, ders)
        check(
            new_sp.n == 80 and vals[0] >= 0 and ders[-1] >= 0 and F(9, 25) <= vals[-1] <= alpha * F(9, 25) + beta,
            f"{label} row {idx} boundary/tail failed",
        )
        for x, y in zip(edges, edges[1:]):
            mid = (x + y) / 2
            fresh = [new_sp.jet(z, mid) for z in (x, y)]
            old_cands = []
            past = None
            for old_sp, us in sources:
                past = [old_sp.jet(z, mid) for z in (x, y)]
                old_cands.extend(spline_ordinates(past, x, y, u) for u in us)
            angular = spline_ordinates(past, x, y)
            bnds = spline_ordinates(fresh, x, y)
            check(all(0 <= b <= alpha * a + beta for b, a in zip(bnds, angular)), f"{label} row {idx} angular envelope")
            for u in ((u0, u1) if u1 is not None else (u0,)):
                check(dominates_source_bernstein(spline_ordinates(fresh, x, y, u), old_cands), f"{label} row {idx} PDE")
            if u1 is None:
                check(all(jet[2] <= 0 for jet in fresh), f"{label} infinite-ray concavity failed")


def verify_score_barriers_11_49a(ck_dir: Path, extra_rows: list[dict], rows_override=None) -> tuple[int, int]:
    """Zero-float re-verification of all 6 rows of STATUS 11.49a + 5 refined [0.095, 0.25] rows."""
    old_dir = ck_dir / "code/tilted-sector-2026-11-15"
    sources = []
    for tag in ("", "30", "35", "44"):
        data = json.loads(
            (old_dir / f"deficit_structure_content_witness_absolute{tag}.json").read_text(encoding="utf-8"),
            parse_float=F,
        )
        sp = CubicHermiteSpline([parse_q(v) for v in data["values"]], [parse_q(v) for v in data["derivatives"]])
        check(sp.n == 500 and data["absolute"] is True, f"11.49a source {tag!r} malformed")
        sources.append((sp, [parse_q(u) for u in data["u"]]))

    rows = rows_override if rows_override is not None else json.loads(
        (ck_dir / "code/uncapped-stein-score-codex-a7c4/barriers.json").read_text(encoding="utf-8"),
        parse_float=F,
    )
    edges = sorted({F(i, n) for n in (80, 500) for i in range(n + 1)})
    verify_score_barrier_list(rows, SCORE_BARRIERS_11_49A, sources, edges, "11.49a")
    verify_score_barrier_list(extra_rows, EXTRA_SCORE_SPECS, sources, edges, "extra_score_barriers")
    check(
        all(h1 == l2 and g1 > g2 for (_, h1, g1), (l2, _, g2) in zip(COMBINED_SCORE_LADDER, COMBINED_SCORE_LADDER[1:])),
        "COMBINED_SCORE_LADDER failed continuity or strict decrease check",
    )
    return len(rows), len(extra_rows)


def single_pole_integrals_iv(a: F, b: F, n: int = 26) -> list[Iv]:
    a, b = F(a), F(b)
    out = [SQRT_PI / 2, j0_iv(a, b) / 2]
    for k in range(1, n):
        out.append(((2 * k - 1 - 2 * a / b) * out[k] + 2 * out[k - 1] / b) / (2 * k * a))
    check(all(x.lo > 0 for x in out), "single_pole_integrals non-positive")
    return out


def compute_peak_radial_derivatives() -> list[Iv]:
    ia = single_pole_integrals_iv(A_PK, B_PK, n=26)
    ib = single_pole_integrals_iv(A_PK, 3 * B_PK, n=26)

    def mixed_int(p: int, q: int) -> Iv:
        if q == 0:
            return ia[p]
        if p == 0:
            return ib[q]
        ca = {
            i: F((-1) ** q) * F(comb(q + p - i - 1, p - i)) * (3 ** (p - i)) / ((2 * A_PK) ** (q + p - i))
            for i in range(1, p + 1)
        }
        cb = {
            j: F((3**p) * ((-1) ** (q - j))) * F(comb(p + q - j - 1, q - j)) / ((2 * A_PK) ** (p + q - j))
            for j in range(1, q + 1)
        }
        ident = [F(0)] * (p + q)
        for coeffs, which in ((ca, "A"), (cb, "B")):
            for k, c in coeffs.items():
                term = poly_mul(
                    poly_pow([F(0), F(1)], p - k if which == "A" else p),
                    poly_pow([-2 * A_PK, F(3)], q if which == "A" else q - k),
                )
                for idx, val in enumerate(term):
                    ident[idx] += c * val
        check(ident == [F(1)] + [F(0)] * (p + q - 1), "mixed_integral partial-fraction identity failed")
        return sum((c * ia[i] for i, c in ca.items()), Iv(0)) + sum((c * ib[j] for j, c in cb.items()), Iv(0))

    td = {(1, 1): F(1)}
    v_derivs = [F(387, 500) * SQRT_PI]
    for m in range(8):
        tot = Iv(0)
        for (p, q), c in td.items():
            part = (3 * ia[p - 1] - 2 * A_PK * ia[p]) if q == 0 else mixed_int(p, q - 1)
            tot = tot + c * part
        ang = F(comb(2 * m, m), 4**m)
        v_derivs.append(F((-1) ** m, m + 1) * ang * tot)
        nxt = {}
        for (p, q), v in td.items():
            for key, coeff in [((p + 1, q + 1), v), ((p + 2, q + 1), v * p * B_PK), ((p + 1, q + 2), v * 3 * q * B_PK)]:
                if coeff:
                    check(coeff > 0, "negative recurrence coeff")
                    nxt[key] = nxt.get(key, F(0)) + coeff
        td = nxt
    check(-v_derivs[2].lo < F(1673, 1000), "Peak -V''(0) >= 1.673")
    return v_derivs


def verify_radau_curvature(cert_radau: dict) -> tuple[F, F, F]:
    """Zero-float re-verification of 4-node Gauss-Radau Laplace curvature (STATUS 3.3b)."""
    derivs = compute_peak_radial_derivatives()
    moments = [derivs[j] * ((-1) ** (j + 1)) for j in range(2, 9)]
    deg = 3
    rows = [[moments[i + j + 1] for j in range(deg)] + [-moments[i + deg + 1]] for i in range(deg)]
    for k, row in enumerate(rows):
        pivot = row[k]
        check(pivot.lo > 0, "Gauss-Radau Hankel pivot not strictly positive")
        row[:] = [x / pivot for x in row]
        for j, other in enumerate(rows):
            if j != k:
                coeff = other[k]
                other[:] = [x - coeff * y for x, y in zip(other, row)]
    orth_coeffs = [r[-1] for r in rows]

    def sign_probe(r: F) -> int:
        val = Iv(1)
        for c in reversed(orth_coeffs):
            val = val * r + c
        if val.hi < 0:
            return -1
        if val.lo > 0:
            return 1
        raise VerificationError("ambiguous Gauss-Radau root probe")

    pts = [F(j, 2) for j in range(401)]
    signs = [sign_probe(p) for p in pts]
    brackets = [(l, h) for l, h, sl, sh in zip(pts, pts[1:], signs, signs[1:]) if sl != sh]
    check(len(brackets) == deg, "Gauss-Radau failed to isolate 3 distinct roots")
    roots = []
    for lo, hi in brackets:
        ls = sign_probe(lo)
        for _ in range(38):
            mid = (lo + hi) / 2
            if sign_probe(mid) == ls:
                lo = mid
            else:
                hi = mid
        roots.append(Iv(lo, hi))

    weights = []
    for j, root in enumerate(roots):
        num = [Iv(1)]
        den = root
        for i, other in enumerate(roots):
            if i == j:
                continue
            prod = [Iv(0)] * (len(num) + 1)
            for k, c in enumerate(num):
                prod[k] -= other * c
                prod[k + 1] += c
            num = prod
            den = den * (root - other)
        weights.append(sum((c * moments[k + 1] for k, c in enumerate(num)), Iv(0)) / den)
    weights.insert(0, moments[0] - sum(weights, Iv(0)))
    check(min(w.lo for w in weights) > 0 and min(r.lo for r in roots) > 0, "invalid Gauss-Radau positivity")

    r_nodes = tuple(F((r.lo * 10**10).__floor__(), 10**10) for r in roots)
    r_weights = tuple(F((w.hi * 10**10).__ceil__(), 10**10) for w in weights)
    stop = max(F(1) / rate for rate in r_nodes)
    grid = [stop * i / 32 for i in range(33)]
    sup_val = F(0)
    for lo, hi in zip(grid, grid[1:]):
        tot = F(0)
        for rate, wt in zip(r_nodes, r_weights[1:]):
            z = max(lo, min(hi, F(1) / rate))
            exp_lo = sum(((rate * z) ** j) / F(factorial(j)) for j in range(14))
            tot += wt * z / exp_lo
        if tot > sup_val:
            sup_val = tot
    mix_max = F((sup_val * 10**12).__ceil__(), 10**12)

    cert_nodes = tuple(parse_q(x) for x in cert_radau["nodes"])
    cert_weights = tuple(parse_q(x) for x in cert_radau["weights"])
    cert_mix = parse_q(cert_radau["mixture_max"])
    check(cert_nodes == r_nodes and cert_weights == r_weights and cert_mix == mix_max, "Radau parameters mismatch")
    return r_weights[0], sum(r_weights), mix_max


# ============================================================================
# 4. Theorem 1: All-Energy Tilt-Shift Stein Score & Multi-Slope Fenchel-Young
# ============================================================================
def verify_tilt_shift_stein_score(shift_splines: list[dict]) -> list[tuple[F, F, F]]:
    """Verify Theorem 1(a): universal (13/250) sqrt(delta) + 7 pinned 60-cell C^1 spline supersolutions."""
    # 1. Exact Bernstein check of angular norm quartic on [0, 1] (secant_content_proof.md eq. 6):
    #    8 z^4 + 8 z^3 - 16 z^2 - 12 z + 15 has Bernstein coeffs [15, 12, 19/3, 0, 3]:
    ang_poly = [F(15), F(-12), F(-16), F(8), F(8)]
    b_ang = bernstein_1d(ang_poly, F(0), F(1))
    check(b_ang == [F(15), F(12), F(19, 3), F(0), F(3)] and min(b_ang) >= 0, "angular quartic Bernstein check failed")

    # 2. Monotone 1D t-grid enclosure of m_shift''(x) = (4/(5 pi)) x int_0^inf e^{-t}(1 + R)/D^2 dy:
    Q_SCALE = 10**12
    ceil_int = lambda q: (q.numerator * Q_SCALE + q.denominator - 1) // q.denominator
    floor_int = lambda q: (q.numerator * Q_SCALE) // q.denominator

    t_pts = (
        [F(k, 256) for k in range(256)]
        + [F(k, 64) for k in range(64, 256)]
        + [F(k, 16) for k in range(64, 145)]
    )
    u_pts_int, g_hi_int = [], []
    for idx_t, tm in enumerate(t_pts):
        p = A_PK + B_PK * tm
        q = A_PK + 3 * B_PK * tm
        D = p * q
        R = B_PK / p + 3 * B_PK / q
        um = tm * p * p
        ehi = exp_neg_hi_fast(tm, cnt=70)
        # Round u_m UPWARD so u_pts_int[idx] <= floor_int(x_lo^2) + floor_int(y^2)
        # implies Q_SCALE * u_m <= u_pts_int[idx] <= Q_SCALE * (x_lo^2 + y^2) unconditionally:
        u_hi_i = ceil_int(um)
        if idx_t > 0:
            check(u_hi_i > u_pts_int[-1], "non-increasing 1D t-grid u_pts")
        u_pts_int.append(u_hi_i)
        g_hi_int.append(ceil_int(ehi * (1 + R) / (D * D)))
    check(u_pts_int[0] == 0, "t-grid must start at u_0 == 0")

    y_cut = F(7, 2)
    Ns = 448
    dy = y_cut / Ns
    ym_sq_lo = [floor_int((m * dy) ** 2) for m in range(Ns)]
    ycut_sq_lo = floor_int(y_cut * y_cut)
    check(
        t_pts[-1] * (A_PK + B_PK * t_pts[-1]) ** 2 > F(144, 25) + y_cut * y_cut
        and u_pts_int[-1] > ceil_int(F(144, 25) + y_cut * y_cut),
        "t-grid does not cover x<=12/5, y<=7/2",
    )
    pi_lo = PI.lo

    fine480 = []
    for j in range(480):
        xj_lo = F(j, 200)
        xj_hi = F(j + 1, 200)
        wj_lo = floor_int(xj_lo * xj_lo)
        acc = 0
        for y2 in ym_sq_lo:
            idx_g = bisect_right(u_pts_int, wj_lo + y2) - 1
            check(0 <= idx_g < len(g_hi_int), "t-grid lookup index out of range")
            acc += g_hi_int[idx_g]
        it = bisect_right(u_pts_int, wj_lo + ycut_sq_lo) - 1
        check(0 <= it < len(t_pts), "t-grid tail index out of range")
        tm = t_pts[it]
        pm = A_PK + B_PK * tm
        qm = A_PK + 3 * B_PK * tm
        Dm = pm * qm
        Rm = B_PK / pm + 3 * B_PK / qm
        tail = exp_neg_hi_fast(tm, cnt=70) * (1 + Rm) / (2 * y_cut * Dm)
        I_hi = F(acc, Q_SCALE) * dy + tail
        fine480.append(F(4, 5) * xj_hi * I_hi / pi_lo)

    # Local peak refinement on coarse cells j = 45..67 (x in [9/40, 17/50]) to certify M_univ < 27/100
    # and universal slope < 13/250 = 0.052:
    t_pts_ref = (
        [F(k, 4096) for k in range(4096)]
        + [F(k, 1024) for k in range(1024, 4096)]
        + [F(k, 256) for k in range(1024, 2305)]
    )
    u_ref_int, g_ref_int = [], []
    for idx_t, tm in enumerate(t_pts_ref):
        p = A_PK + B_PK * tm
        q = A_PK + 3 * B_PK * tm
        D = p * q
        R = B_PK / p + 3 * B_PK / q
        um = tm * p * p
        ehi = exp_neg_hi_fast(tm, cnt=70)
        u_hi_i = ceil_int(um)
        if idx_t > 0:
            check(u_hi_i > u_ref_int[-1], "non-increasing refined t-grid u_pts")
        u_ref_int.append(u_hi_i)
        g_ref_int.append(ceil_int(ehi * (1 + R) / (D * D)))
    check(u_ref_int[0] == 0, "refined t-grid must start at u_0 == 0")

    Ns_ref = 7168
    dy_ref = y_cut / Ns_ref
    ym_ref_sq_lo = [floor_int((m * dy_ref) ** 2) for m in range(Ns_ref)]
    for j in range(45, 68):
        sub_max = F(0)
        for s in range(16 * j, 16 * (j + 1)):
            xs_lo = F(s, 3200)
            xs_hi = F(s + 1, 3200)
            ws_lo = floor_int(xs_lo * xs_lo)
            acc_r = 0
            for y2 in ym_ref_sq_lo:
                idx_g = bisect_right(u_ref_int, ws_lo + y2) - 1
                check(0 <= idx_g < len(g_ref_int), "refined t-grid lookup index out of range")
                acc_r += g_ref_int[idx_g]
            it_r = bisect_right(u_ref_int, ws_lo + ycut_sq_lo) - 1
            check(0 <= it_r < len(t_pts_ref), "refined t-grid tail index out of range")
            tm_r = t_pts_ref[it_r]
            pm_r = A_PK + B_PK * tm_r
            qm_r = A_PK + 3 * B_PK * tm_r
            Dm_r = pm_r * qm_r
            Rm_r = B_PK / pm_r + 3 * B_PK / qm_r
            tail_r = exp_neg_hi_fast(tm_r, cnt=70) * (1 + Rm_r) / (2 * y_cut * Dm_r)
            I_hi_r = F(acc_r, Q_SCALE) * dy_ref + tail_r
            val_r = F(4, 5) * xs_hi * I_hi_r / pi_lo
            if val_r > sub_max:
                sub_max = val_r
        fine480[j] = sub_max

    N = 60
    M_cells_q = [max(fine480[8 * c : 8 * (c + 1)]) for c in range(N)]

    # Exact x >= 12/5 tail: v(4) = 4 p(4)^2 = 80089/15625 < 144/25 <= x^2 + y^2, so t >= 4 > 1 and
    # v(t) g(v(t)) = t e^{-t} (1 + R(t)) / q(t)^2 <= 4 e^{-4} (1 + R(4)) / q(4)^2:
    p4 = A_PK + B_PK * F(4)
    q4 = A_PK + 3 * B_PK * F(4)
    check(F(4) * p4 * p4 == F(80089, 15625) < F(144, 25), "v(4) == 80089/15625 < (12/5)^2 check failed")
    R4 = B_PK / p4 + 3 * B_PK / q4
    M_tail_q = F(8, 5) * exp_neg_hi_fast(F(4), cnt=70) * (1 + R4) / (q4 * q4)
    M_univ = max(max(M_cells_q), M_tail_q)
    check(M_univ < F(27, 100), f"universal m_shift'' cap {fmt_dec_up(M_univ)} >= 27/100")
    check(
        (F(3, 5) * M_univ) ** 2 * F(11, 108) < SHIFT_DELTA_SLOPE_UNIV * SHIFT_DELTA_SLOPE_UNIV,
        "universal tilt-shift Stein slope >= 13/250",
    )

    # 3. Verify all 7 60-cell C^1 cubic spline ODE supersolutions on [0, 12/5] + constant [12/5, inf):
    check(
        isinstance(shift_splines, list) and len(shift_splines) == len(EXPECTED_SHIFT_SPLINE_BANDS),
        "expected 7 shift_splines rows",
    )
    h_q = F(1, 25)
    SCALE_S = 10**8
    verified_bands = []
    for idx_s, sp_row in enumerate(shift_splines):
        u_lo = parse_q(sp_row["lo"])
        u_hi = parse_q(sp_row["hi"])
        slope_cap = parse_q(sp_row["slope_cap"])
        exp_lo, exp_hi, exp_cap = EXPECTED_SHIFT_SPLINE_BANDS[idx_s]
        check(
            (u_lo, u_hi, slope_cap) == (exp_lo, exp_hi, exp_cap),
            f"shift_splines[{idx_s}] mismatch vs pinned table: {(u_lo, u_hi, slope_cap)} != {(exp_lo, exp_hi, exp_cap)}",
        )
        v_ints = sp_row["values_1e8"]
        d_ints = sp_row["derivs_1e8"]
        check(
            isinstance(v_ints, list) and isinstance(d_ints, list) and len(v_ints) == N + 1 and len(d_ints) == N + 1,
            f"shift_splines[{idx_s}] array length mismatch",
        )
        check(all(isinstance(x, int) for x in v_ints + d_ints), f"shift_splines[{idx_s}] non-integer entry")
        check(v_ints[0] >= 0 and v_ints[N] > 0 and d_ints[N] == 0, f"shift_splines[{idx_s}] boundary conditions failed")
        check(F(5, 3) * F(v_ints[N], SCALE_S) >= M_tail_q, f"shift_splines[{idx_s}] [12/5, inf) tail ODE failed")
        K_q = F(v_ints[N], SCALE_S)
        for i in range(N):
            xl_q, xh_q = i * h_q, (i + 1) * h_q
            v0_q, v1_q = F(v_ints[i], SCALE_S), F(v_ints[i + 1], SCALE_S)
            d0_q, d1_q = F(d_ints[i], SCALE_S), F(d_ints[i + 1], SCALE_S)
            jump_q = v1_q - v0_q
            c2_q = (3 * jump_q / h_q - (2 * d0_q + d1_q)) / h_q
            c3_q = (d0_q + d1_q - 2 * jump_q / h_q) / (h_q * h_q)
            bp_q = (v0_q, v0_q + h_q * d0_q / 3, v1_q - h_q * d1_q / 3, v1_q)
            check(min(bp_q) >= 0, f"shift_splines[{idx_s}] negative Bernstein control on cell {i}")
            if max(bp_q) > K_q:
                K_q = max(bp_q)
            for u_ep in (u_lo, u_hi):
                ddp0_q, dddp_q = 2 * c2_q, 6 * c3_q
                ddp1_q = 2 * c2_q + 6 * c3_q * h_q
                f0_q = F(5, 3) * v0_q + xl_q * d0_q - (u_ep / 2) * ddp0_q
                df0_q = F(8, 3) * d0_q + xl_q * ddp0_q - (u_ep / 2) * dddp_q
                f1_q = F(5, 3) * v1_q + xh_q * d1_q - (u_ep / 2) * ddp1_q
                df1_q = F(8, 3) * d1_q + xh_q * ddp1_q - (u_ep / 2) * dddp_q
                bf_q = (f0_q, f0_q + h_q * df0_q / 3, f1_q - h_q * df1_q / 3, f1_q)
                check(min(bf_q) >= M_cells_q[i], f"shift_splines[{idx_s}] ODE residual failed on cell {i} at u={u_ep}")
        check(
            (K_q * K_q) * F(11, 108) < slope_cap * slope_cap,
            f"shift_splines[{idx_s}] K_q exceeds claimed slope_cap",
        )
        verified_bands.append((u_lo, u_hi, slope_cap))
    check(
        verified_bands == EXPECTED_SHIFT_SPLINE_BANDS
        and all(s1 > s2 for (_, _, s1), (_, _, s2) in zip(verified_bands, verified_bands[1:])),
        "shift_splines failed pinned monotonicity check",
    )
    return verified_bands


def cell_wedge_diff_exact(nodes: list, i: int, w_pos: F, pos_slot: int, w_neg: F, neg_slot: int) -> F:
    check(w_pos > 0 and w_neg > 0, "cell_wedge_diff_exact expects positive weights")
    v0 = nodes[i][0]
    v1 = nodes[i + 1][0]
    dv = v1 - v0
    check(dv > 0, "non-positive dv")
    P0 = w_pos * nodes[i][pos_slot][1]
    P1 = w_pos * nodes[i + 1][pos_slot][1]
    N0_lo = nodes[i][neg_slot][0]
    N1_lo = nodes[i + 1][neg_slot][0]
    mono_hi = P0 - w_neg * N1_lo
    if i == 0 or i + 2 >= len(nodes):
        return mono_hi
    vp = nodes[i - 1][0]
    vn = nodes[i + 2][0]
    check(v0 > vp and vn > v1, "non-positive neighbor dv")
    d1 = dv * max(F(0), nodes[i - 1][neg_slot][1] - N0_lo) / (v0 - vp)
    d2 = dv * max(F(0), N1_lo - nodes[i + 2][neg_slot][1]) / (vn - v1)
    q10 = P0 - w_neg * N0_lo
    q11 = P1 - w_neg * (N0_lo - d1)
    q20 = P0 - w_neg * (N1_lo + d2)
    q21 = P1 - w_neg * N1_lo
    end_max = max(min(q10, q20), min(q11, q21))
    D0 = q10 - q20
    D1 = q21 - q11
    if (D0 > 0 and D1 > 0) or (D0 < 0 and D1 < 0):
        aD0, aD1 = abs(D0), abs(D1)
        end_max = max(end_max, (aD1 * q10 + aD0 * q11) / (aD0 + aD1))
    return min(mono_hi, end_max)


def build_exp_t_grid() -> list[tuple[int, int, int]]:
    eh = exp_neg_iv(F(1, 100))
    e_ivs = [Iv(F(1))]
    cur = Iv(F(1))
    for _ in range(1800):
        cur = cur * eh
        e_ivs.append(cur)
    W_SCALE = 10**16
    T_SCALE = 10**10
    t_grid = []
    for q in range(1, 1801):
        prob_hi = e_ivs[q - 1].hi - e_ivs[q].lo
        check(prob_hi > 0, "non-positive Exp(1) slab probability")
        w_int = (prob_hi.numerator * W_SCALE + prob_hi.denominator - 1) // prob_hi.denominator
        t_val = F(q, 100)
        sq_t_int = isqrt((t_val.numerator * (T_SCALE * T_SCALE)) // t_val.denominator)
        if sq_t_int * sq_t_int * t_val.denominator < t_val.numerator * (T_SCALE * T_SCALE):
            sq_t_int += 1
        t_grid.append((q, sq_t_int, w_int))
    return t_grid


def verify_fy_dual_const(cell_H: list[tuple[F, F, F]], H_tail: F, H_global_max: F, lam: F, dc_cap: F, t_grid) -> F:
    check(lam > 0 and dc_cap > 0, "Fenchel-Young expects lam > 0, dc_cap > 0")
    T_max = F(18)
    S = 10**10
    S2 = S * S
    W_SCALE = 10**16
    lam_num, lam_den = lam.numerator, lam.denominator
    int_cells = []
    for vl, vh, hm in cell_H:
        if hm == 0:
            continue
        h_int = (hm.numerator * S + hm.denominator - 1) // hm.denominator
        r_lo_hi = isqrt((vl.numerator * S2 + vl.denominator - 1) // vl.denominator)
        if r_lo_hi * r_lo_hi * vl.denominator < vl.numerator * S2:
            r_lo_hi += 1
        r_hi_hi = isqrt((vh.numerator * S2 + vh.denominator - 1) // vh.denominator)
        if r_hi_hi * r_hi_hi * vh.denominator < vh.numerator * S2:
            r_hi_hi += 1
        vtx_unit_num = h_int * h_int * lam_den
        vtx_unit_den = 400 * lam_num
        lam_vl_floor = (lam_num * vl.numerator * S2) // (lam_den * vl.denominator)
        lam_vh_floor = (lam_num * vh.numerator * S2) // (lam_den * vh.denominator)
        t_cut_lo_num = 400 * lam_num * lam_num * vl.numerator * S2
        t_cut_lo_den = h_int * h_int * lam_den * lam_den * vl.denominator
        t_cut_hi_num = 400 * lam_num * lam_num * vh.numerator * S2
        t_cut_hi_den = h_int * h_int * lam_den * lam_den * vh.denominator
        int_cells.append((
            h_int, r_lo_hi, r_hi_hi, lam_vl_floor, lam_vh_floor,
            vtx_unit_num, vtx_unit_den, t_cut_lo_num, t_cut_lo_den, t_cut_hi_num, t_cut_hi_den,
        ))

    ht_int = (H_tail.numerator * S + H_tail.denominator - 1) // H_tail.denominator
    tail_r_lo = 5 * S
    tail_lam_vl_floor = (25 * lam_num * S2) // lam_den
    tail_vtx_num = ht_int * ht_int * lam_den
    tail_vtx_den = 400 * lam_num
    tail_t_cut_lo_num = 400 * 25 * lam_num * lam_num * S2
    tail_t_cut_lo_den = ht_int * ht_int * lam_den * lam_den

    integral_num = 0
    for q, sq_t_int, w_int in t_grid:
        if q * tail_t_cut_lo_den < tail_t_cut_lo_num:
            best = max(0, (sq_t_int * ht_int * tail_r_lo + S - 1) // S - tail_lam_vl_floor)
        else:
            best = (q * tail_vtx_num + tail_vtx_den - 1) // tail_vtx_den
        for (
            h_int, r_lo_hi, r_hi_hi, lam_vl_floor, lam_vh_floor,
            vtx_unit_num, vtx_unit_den, t_cut_lo_num, t_cut_lo_den, t_cut_hi_num, t_cut_hi_den,
        ) in int_cells:
            if q * t_cut_lo_den < t_cut_lo_num:
                val = (sq_t_int * h_int * r_lo_hi + S - 1) // S - lam_vl_floor
            elif q * t_cut_hi_den > t_cut_hi_num:
                val = (sq_t_int * h_int * r_hi_hi + S - 1) // S - lam_vh_floor
            else:
                val = (q * vtx_unit_num + vtx_unit_den - 1) // vtx_unit_den
            if val > best:
                best = val
        integral_num += best * w_int

    main_int_hi = F(integral_num, S2 * W_SCALE)
    e18_hi = exp_neg_iv(T_max).hi
    tail_T_hi = (H_global_max * H_global_max / (4 * lam)) * F(19) * e18_hi
    dc_hi = main_int_hi + tail_T_hi
    check(dc_hi <= dc_cap, f"Fenchel-Young dual_const {fmt_dec_up(dc_hi)} > cap {fmt_dec_up(dc_cap)}")
    return dc_cap


def verify_kernels_and_fy_envelopes(ck_dir: Path, dh_fy_raw: list, c12_fy_raw: list, c35_fy_raw: list):
    ck = json.loads(
        (ck_dir / "code/band-uncapped-six-sector-gemini-c1de/cert_kernels.json").read_text(encoding="utf-8"),
        parse_float=F,
    )
    tdata = ck["targets"]["peak"]
    check(
        parse_hex(tdata["a"]) == A_PK and parse_hex(tdata["b"]) == B_PK and parse_hex(tdata["rho"]) == RHO_PK,
        "cert_kernels.json peak parameter mismatch",
    )
    raw_nodes = tdata["nodes"]
    check(isinstance(raw_nodes, list) and len(raw_nodes) >= 50, "cert_kernels.json malformed nodes")

    nodes = []
    prev_v = None
    for idx, nd in enumerate(raw_nodes):
        check(isinstance(nd, list) and len(nd) == 4, f"peak.nodes[{idx}] malformed")
        v = parse_hex(nd[0])
        j_iv, a_iv, b_iv = parse_iv(nd[1]), parse_iv(nd[2]), parse_iv(nd[3])
        if idx == 0:
            check(v == F(0), "peak.nodes[0].v != 0")
        else:
            check(v > prev_v, "non-increasing peak.nodes v")
        check(j_iv[0] > 0 and a_iv[0] > 0 and b_iv[0] > 0, "non-positive peak kernel bound")
        prev_v = v
        nodes.append((v, j_iv, a_iv, b_iv))
    check(nodes[-1][0] == F(25), "peak.nodes[-1].v != 25")

    j0_220 = j0_iv(A_PK, B_PK)
    j1_220 = (SQRT_PI - A_PK * j0_220) / B_PK
    j_z, kA_z, kB_z = j0_220 / 2, (j0_220 - j1_220) / 2, j1_220 / (2 * SQRT_2)
    check((kB_z / kA_z).lo > RHO_PK, "k_B(0)/k_A(0) <= rho_0")
    _, j_n0, kA_n0, kB_n0 = nodes[0]
    check(max(j_n0[0], j_z.lo) <= min(j_n0[1], j_z.hi), "v=0 j(0) disagrees with 220-bit J_0/2")
    check(max(kA_n0[0], kA_z.lo) <= min(kA_n0[1], kA_z.hi), "v=0 k_A(0) disagrees with 220-bit")
    check(max(kB_n0[0], kB_z.lo) <= min(kB_n0[1], kB_z.hi), "v=0 k_B(0) disagrees with 220-bit")

    max_align = nodes[-1][3][1]
    h12_min = -nodes[-1][2][1]
    h12_max = F(1, 2) * nodes[-1][1][1]
    h12_brackets = []
    for i in range(len(nodes) - 1):
        v0, j0, a0, b0 = nodes[i]
        v1, j1, a1, b1 = nodes[i + 1]
        check(j1[0] <= j0[1] and a1[0] <= a0[1] and b1[0] <= b0[1], f"monotonicity violated at cell {i}")
        whi = cell_wedge_diff_exact(nodes, i, F(1), 3, RHO_PK, 2)
        if whi > max_align:
            max_align = whi
        h_hi = cell_wedge_diff_exact(nodes, i, F(1, 2), 1, F(1), 2)
        h_lo = -cell_wedge_diff_exact(nodes, i, F(1), 2, F(1, 2), 1)
        h12_min = min(h12_min, h_lo)
        h12_max = max(h12_max, h_hi)
        h12_brackets.append((v0, v1, h_lo, h_hi))

    check(max_align < F(7, 1000), "Peak alignment >= 7/1000")
    check(F(1, 2) * (h12_max - h12_min) < C12_LIN_CAP, "Peak c12 linear cap >= 167/1000")

    t_grid = build_exp_t_grid()
    j0_lo, j0_hi = nodes[0][1]
    j_end_hi = nodes[-1][1][1]
    kA_end_hi = nodes[-1][2][1]

    check(isinstance(dh_fy_raw, list) and len(dh_fy_raw) >= 1, "empty dh_fy_lines")
    dh_lines = []
    for row in dh_fy_raw:
        check(isinstance(row, list) and len(row) == 3, "malformed dh_fy_lines entry")
        k_sh, lam, dc_cap = parse_q(row[0]), parse_q(row[1]), parse_q(row[2])
        dh_tail_lo = max(F(0), F(1, 10) * (j0_lo - j_end_hi))
        dh_tail_hi = F(1, 10) * j0_hi
        H_tail = max(abs(dh_tail_lo - k_sh), abs(dh_tail_hi - k_sh))
        H_glob = H_tail
        cells = []
        for i in range(len(nodes) - 1):
            lo_i = max(F(0), F(1, 10) * (j0_lo - nodes[i][1][1]))
            hi_i = F(1, 10) * (j0_hi - nodes[i + 1][1][0])
            hm = max(abs(lo_i - k_sh), abs(hi_i - k_sh))
            H_glob = max(H_glob, hm)
            cells.append((nodes[i][0], nodes[i + 1][0], hm))
        verify_fy_dual_const(cells, H_tail, H_glob, lam, dc_cap, t_grid)
        dh_lines.append((k_sh, lam, dc_cap))

    check(isinstance(c12_fy_raw, list) and len(c12_fy_raw) >= 1, "empty c12_fy_lines")
    c12_lines = []
    for row in c12_fy_raw:
        check(isinstance(row, list) and len(row) == 3, "malformed c12_fy_lines entry")
        k_sh, lam, dc_cap = parse_q(row[0]), parse_q(row[1]), parse_q(row[2])
        H_tail = max(abs(-kA_end_hi - k_sh), abs(F(1, 2) * j_end_hi - k_sh))
        H_glob = H_tail
        cells = []
        for v0, v1, h_lo, h_hi in h12_brackets:
            hm = max(abs(h_lo - k_sh), abs(h_hi - k_sh))
            H_glob = max(H_glob, hm)
            cells.append((v0, v1, hm))
        verify_fy_dual_const(cells, H_tail, H_glob, lam, dc_cap, t_grid)
        c12_lines.append((k_sh, lam, dc_cap))

    check(isinstance(c35_fy_raw, list) and len(c35_fy_raw) >= 1, "empty c35_fy_lines")
    c35_brackets_0_9 = []
    for i in range(len(nodes) - 1):
        v0 = nodes[i][0]
        if v0 >= F(9):
            break
        v1 = min(nodes[i + 1][0], F(9))
        h35_hi = cell_wedge_diff_exact(nodes, i, F(3, 5), 1, F(1), 2)
        h35_lo = -cell_wedge_diff_exact(nodes, i, F(1), 2, F(3, 5), 1)
        c35_brackets_0_9.append((v0, v1, h35_lo, h35_hi))

    c35_lines = []
    for row in c35_fy_raw:
        check(isinstance(row, list) and len(row) == 3, "malformed c35_fy_lines entry")
        k_sh, lam, dc_cap = parse_q(row[0]), parse_q(row[1]), parse_q(row[2])
        # STATUS 11.30 (-1/40 < h_{3/5}(v) < 253/1000 on [0, inf)): require 18 H_glob^2 <= 9 lam^2 so rho >= 3 <= 0 on T <= 18:
        H_glob = max(abs(F(-1, 40) - k_sh), abs(F(253, 1000) - k_sh))
        check(18 * H_glob * H_glob <= 9 * lam * lam, "c35_fy_lines entry violates 18 H_glob^2 <= 9 lam^2")
        cells = [
            (v0, v1, min(H_glob, max(abs(h_lo - k_sh), abs(h_hi - k_sh))))
            for v0, v1, h_lo, h_hi in c35_brackets_0_9
        ]
        verify_fy_dual_const(cells, F(0), H_glob, lam, dc_cap, t_grid)
        c35_lines.append((k_sh, lam, dc_cap))

    return dh_lines, c12_lines, c35_lines


# ============================================================================
# 5. Theorem 2: Exact Whole-Ray Stein Duals & Gap-Free Cover of [0.0463, 0.40]
# ============================================================================
def cut_numerator_poly(A: F, B: F, e: F, beta: F, t: F, lam: F, mu: F, nu: F) -> list[F]:
    f = [-(A + beta) / 2, -B / 2 + 2 * t + lam / 3]
    ug = [e / 2, F(0), -B / 4 + t + mu / 3 - nu / 2]
    aa = [e - A, A - B, B / 2]
    return poly_add(
        poly_scale(poly_shift(poly_mul(f, f), 2), F(1) / lam),
        poly_scale(poly_mul(ug, ug), F(1) / mu),
        poly_shift(aa, 2),
        [F(0), F(0), -2 * (nu / 3 - 2 * t), F(0), nu / 3 - 2 * t],
    )


def test_pieces_exact(knots: list[F], values: list[F]):
    integral = F(0)
    out = []
    for a, b, fa, fb in zip(knots, knots[1:], values, values[1:]):
        B = (fb - fa) / (b - a)
        A = fa - B * a
        e = integral - A * a - B * a * a / 2
        out.append((a, b, A, B, e))
        integral += (b - a) * (fa + fb) / 2
    a = knots[-1]
    A = values[-1]
    out.append((a, None, A, F(0), integral - A * a))
    return out


def check_stein_node_exact(row: dict, knots: list[F], caps: list, depth: int = 20) -> bool:
    v = parse_q(row["v"])
    if "phi_1e8" in row:
        raw_phi = row["phi_1e8"]
        if not (isinstance(raw_phi, list) and all(isinstance(x, int) for x in raw_phi)):
            return False
        values = [F(x, 10**8) for x in raw_phi]
    else:
        values = [parse_q(x) for x in row["phi"]]
    beta, t, lam, mu, nu = (parse_q(row[k]) for k in ("beta", "t", "lam", "mu", "nu"))
    if not (
        v > 0
        and lam > 0
        and mu > 0
        and nu >= 0
        and knots[0] == 0
        and len(knots) == len(values)
        and all(a < b for a, b in zip(knots, knots[1:]))
    ):
        return False
    P = [parse_q(x) for x in row["coefficients"]]
    if not (len(P) == 4 and P[3] >= 0):
        return False
    pieces = test_pieces_exact(knots, values)
    starts = [c[0] / v for c in caps]
    tail = F(128)
    while tail <= max(knots[-1], starts[-1]):
        tail *= 2
    pts = sorted(set(knots + starts + [tail]))
    for a, b in zip(pts, pts[1:]):
        j = bisect_right(knots, a) - 1
        k = bisect_right(starts, a) - 1
        _, _, A, B, e = pieces[j]
        cap = [c * (v**i) for i, c in enumerate(caps[k][2])]
        R = poly_add(
            poly_shift(poly_add(P, poly_scale(cap, -1)), 2),
            poly_scale(cut_numerator_poly(A, B, e, beta, t, lam, mu, nu), -1),
        )
        if a == 0:
            if not (R[0] == 0 and R[1] == 0):
                return False
            R = R[2:]
        if not positive_on(R, a, b, depth):
            return False
    _, _, A, B, e = pieces[-1]
    cap = [c * (v**i) for i, c in enumerate(caps[-1][2])]
    R = poly_add(
        poly_shift(poly_add(P, poly_scale(cap, -1)), 2),
        poly_scale(cut_numerator_poly(A, B, e, beta, t, lam, mu, nu), -1),
    )
    return tail_positive(R, tail)


def load_radial_caps(ck_dir: Path) -> tuple[list, dict]:
    src = json.loads(
        (ck_dir / "code/audit-2026-11-15-codex-a7c4/remote_stein_original/profile-caps.json").read_text(encoding="utf-8"),
        parse_float=F,
    )
    ext = json.loads(
        (ck_dir / "sources/received-2026-11-15-tilted-sector/deficit_dual_profile_caps.json").read_text(encoding="utf-8"),
        parse_float=F,
    )
    caps = [
        (parse_q(row["interval"][0]), parse_q(row["interval"][1]), [parse_q(c) for c in row["coefficients"]])
        for row in src["cells"] + ext["cells"]
    ]
    check(len(caps) == 78 and caps[0][0] == F(0) and caps[-1][1] == F(64), "radial caps domain mismatch")
    check(all(a < b and len(p) == 4 for a, b, p in caps), "radial caps cell malformed")
    check(all(c1[1] == c2[0] for c1, c2 in zip(caps, caps[1:])), "radial caps gap")
    caps.append((F(64), None, [parse_q(c) for c in ext["tail"]]))
    return caps, src


def cover_intervals_exact(intervals: list[tuple[F, F]], lo: F, hi: F) -> None:
    endpoint = lo
    for l, h in sorted(intervals):
        check(endpoint == l and l < h <= hi, f"interval gap or overlap at {endpoint} vs [{l}, {h}]")
        endpoint = h
    check(endpoint == hi, f"missing right endpoint {endpoint} != {hi}")


def m6_hi(chi: F) -> F:
    return 6 + 9 * chi + C6_EXACT * chi * rat_sqrt_hi(chi)


def dual_price(p_coeffs: tuple[F, F, F, F], u: F, x0: F, x1: F) -> F:
    a, b, c, e = p_coeffs
    return max(a + b + c * (2 + z) + e * m6_hi(z) - P_PK * u for z in (x0, x1))


def score_gamma_35(u_lo: F, u_hi: F) -> F:
    check(U_BAND_START <= u_lo < u_hi, "score_gamma_35 invalid interval")
    overlapped = []
    for lo, hi, gam in COMBINED_SCORE_LADDER:
        a = max(lo, u_lo)
        b = u_hi if hi is None else min(hi, u_hi)
        if a < b:
            overlapped.append((a, b, gam))
    cover_intervals_exact([(a, b) for a, b, _ in overlapped], u_lo, u_hi)
    return max(gam for _, _, gam in overlapped)


def shift_slope_on(u_lo: F, u_hi: F, verified_shift_bands: list[tuple[F, F, F]]) -> F:
    check(u_lo < u_hi, "shift_slope_on expects u_lo < u_hi")
    if u_lo >= U_BAND_START and u_hi <= U_BAND_END:
        overlapped = []
        for lo, hi, sl in verified_shift_bands:
            a = max(lo, u_lo)
            b = min(hi, u_hi)
            if a < b:
                overlapped.append((a, b, sl))
        cover_intervals_exact([(a, b) for a, b, _ in overlapped], u_lo, u_hi)
        return max(sl for _, _, sl in overlapped)
    return SHIFT_DELTA_SLOPE_UNIV


def content_bounds_on_box(
    u_lo: F, u_hi: F, chi_hi: F, dh_lines, c12_lines, c35_lines, verified_shift_bands
) -> tuple[F, F, F, F]:
    delta_hi = u_hi * u_hi * chi_hi
    sq_delta = rat_sqrt_hi(delta_hi)
    sq_u = rat_sqrt_hi(u_hi)

    gam35 = score_gamma_35(u_lo, u_hi)
    dh_fy = min(lam * u_hi + dc for _, lam, dc in dh_lines)
    dh_stein = shift_slope_on(u_lo, u_hi, verified_shift_bands) * sq_delta
    dh_hi = min(dh_fy, dh_stein)

    c12_fy = min(lam * u_hi + dc for _, lam, dc in c12_lines)
    c35_fy_11_30 = F(1, 50) + F(13, 50) * max(F(0), u_hi - U_BAND_START)
    c35_fy = min([c35_fy_11_30] + [lam * u_hi + dc for _, lam, dc in c35_lines])
    c35_d32 = rat_sqrt_hi(F(14, 5) * delta_hi * sq_delta)
    c35_stein = rat_sqrt_hi(gam35) * sq_delta

    c35_hi = min(C35_LIN_CAP * sq_u, c35_fy, c35_d32, c35_stein, c12_fy + dh_hi)
    c12_hi = min(C12_LIN_CAP * sq_u, c12_fy, c35_hi + dh_hi)
    e_hi = min(ERR_LIN_CAP * sq_u, rat_sqrt_hi(F(3, 100) * delta_hi * sq_delta))
    return c35_hi, c12_hi, dh_hi, e_hi


def inc_half_tilt_tail(c12_hi: F, e_hi: F, v_cut: F) -> F:
    a12 = c12_hi + (RHO_PK / DEN_PK) * e_hi
    b12 = e_hi / DEN_PK
    ab2 = a12 * a12 + b12 * b12
    if ab2 >= (C_ISO_PK * C_ISO_PK) * DEN_PK * v_cut:
        return ab2 / C_ISO_PK
    return 2 * rat_sqrt_hi(ab2 * DEN_PK * v_cut) - C_ISO_PK * DEN_PK * v_cut


def inc_blend_cell_exact(
    c35_hi: F, c12_hi: F, dh_hi: F, e_hi: F, u_hi: F, chi_hi: F, v_lo: F, v_hi: F, theta_str: str, m_tag: str
) -> F:
    theta = parse_q(theta_str)
    check(F(0) <= theta <= F(1), f"convex blend weight theta={theta} outside [0, 1]")
    k0 = min(4 * u_hi, u_hi * (1 + rat_sqrt_hi(F(3, 4) * chi_hi))) / 2 - F(463, 5000)
    k_eff = (1 - theta) * (k0 + 2 * v_hi)
    c_th = min((1 - theta) * c35_hi + theta * c12_hi, c35_hi + theta * dh_hi, c12_hi + (1 - theta) * dh_hi)
    a_coef = c_th + (RHO_PK / DEN_PK) * e_hi
    b_coef = e_hi / DEN_PK
    c_R = (1 - theta) * F(31, 100) + theta * F(6, 25)
    c_U = (1 - theta) * F(2, 25) + theta * F(6, 25)
    if m_tag == "lin":
        rad = rat_sqrt_hi(DEN_PK * v_hi)
        charge = k_eff - c_U * DEN_PK
        return 2 * rat_sqrt_hi(a_coef * a_coef + b_coef * b_coef) * rad + charge * (v_hi if charge >= 0 else v_lo)
    if m_tag == "semi":
        check(theta < F(1), "semi square completion requires theta < 1 (c_R > c_U)")
        rad = rat_sqrt_hi(DEN_PK * v_hi)
        charge = k_eff - c_U * DEN_PK
        return (a_coef * a_coef) / (c_R - c_U) + 2 * b_coef * rad + charge * (v_hi if charge >= 0 else v_lo)
    m = parse_q(m_tag)
    ar = c_R - k_eff / DEN_PK + m
    au = c_U - k_eff / DEN_PK + m
    check(ar > 0 and au > 0, f"non-positive square completion denominator ar={ar}, au={au}")
    return (a_coef * a_coef) / ar + (b_coef * b_coef) / au + m * DEN_PK * (v_hi if m >= 0 else v_lo)


def verify_all_energy_peak_cover(
    ck_dir: Path,
    cert: dict,
    dh_lines,
    c12_lines,
    c35_lines,
    verified_shift_bands,
    radau_params: tuple[F, F, F],
) -> dict:
    check(cert.get("schema") == "all-energy-peak-v1", "unexpected certificate schema")
    check(
        [parse_q(x) for x in cert.get("u_domain", [])] == [U_BAND_START, U_BAND_END],
        "unexpected u_domain",
    )
    check(
        [parse_q(x) for x in cert.get("chi_domain", [])] == [F(0), F(42)],
        "unexpected chi_domain",
    )

    caps, src_caps2 = load_radial_caps(ck_dir)
    duals_pack = json.loads(
        (ck_dir / "code/uncapped-peak-consumer-codex-a7c4/duals.json").read_text(encoding="utf-8"),
        parse_float=F,
    )
    knots_legacy = [parse_q(x) for x in duals_pack["knots"]]
    knots_cert = [parse_q(x) for x in cert["knots"]]
    check(knots_cert == knots_legacy, "knots mismatch between duals.json and cert_all_energy_peak.json")

    used_legacy = cert["used_legacy_indices"]
    check(
        isinstance(used_legacy, list) and all(isinstance(i, int) for i in used_legacy) and used_legacy == sorted(set(used_legacy)),
        "used_legacy_indices must be sorted unique integers",
    )
    dual_map: dict[str, tuple[F, tuple[F, F, F, F]]] = {}
    legacy_models = duals_pack["models"]
    for idx in used_legacy:
        check(0 <= idx < len(legacy_models), f"legacy dual index {idx} out of range")
        row = legacy_models[idx]
        check(check_stein_node_exact(row, knots_cert, caps), f"legacy Stein dual L{idx} failed Bernstein check")
        P = tuple(parse_q(c) for c in row["coefficients"])
        dual_map[f"L{idx}"] = (parse_q(row["v"]), P)

    new_duals = cert["new_stein_duals"]
    check(isinstance(new_duals, list) and len(new_duals) >= 1, "empty new_stein_duals")
    for idx, row in enumerate(new_duals):
        check(check_stein_node_exact(row, knots_cert, caps), f"new Stein dual N{idx} failed Bernstein check")
        P = tuple(parse_q(c) for c in row["coefficients"])
        dual_map[f"N{idx}"] = (parse_q(row["v"]), P)

    w0_radau, sum_w_radau, mix_max_radau = radau_params

    def radau_curv(u_left: F, k_shape: F) -> F:
        check(u_left > 0 and k_shape >= 2, "invalid radau_curv arguments")
        tot_mass = k_shape * sum_w_radau
        return min(tot_mass, w0_radau * k_shape + mix_max_radau / u_left)

    leaves = cert["leaves"]
    check(isinstance(leaves, list) and len(leaves) >= 1, "empty leaves list")

    boxes: list[tuple[F, F, F, F]] = []
    seen_duals: set[str] = set()
    min_clear = S_LO
    area_sum = F(0)
    vcut0_count = 0

    for idx_lf, lf in enumerate(leaves):
        check(isinstance(lf, list) and len(lf) == 5, f"leaf {idx_lf} malformed")
        raw_box, ld_id, rd_id, v_cut_str, v_cells = lf
        check(isinstance(raw_box, list) and len(raw_box) == 4, f"leaf {idx_lf} box malformed")
        ul, uh, xl, xh = (parse_q(x) for x in raw_box)
        check(
            U_BAND_START <= ul < uh <= U_BAND_END and F(0) <= xl < xh <= F(42),
            f"leaf {idx_lf} box out of domain",
        )
        boxes.append((ul, uh, xl, xh))
        area_sum += (uh - ul) * (xh - xl)

        check(ld_id in dual_map and rd_id in dual_map, f"leaf {idx_lf} references unknown dual")
        seen_duals.add(ld_id)
        seen_duals.add(rd_id)
        ua, Pa = dual_map[ld_id]
        ub, Pb = dual_map[rd_id]
        check(ua <= ul < uh <= ub and ua < ub, f"leaf {idx_lf} invalid energy bracket [{ua}, {ub}] for [{ul}, {uh}]")

        pl = dual_price(Pa, ua, xl, xh)
        pr = dual_price(Pb, ub, xl, xh)
        chord = max(((ub - z) * pl + (z - ua) * pr) / (ub - ua) for z in (ul, uh))
        z_mid = min(uh, max(ul, (ua + ub) / 2))
        curv = radau_curv(ua, 2 + xh)
        rad_hi = chord + curv * (z_mid - ua) * (ub - z_mid) / 2
        allow = S_LO - rad_hi
        check(allow > F(5, 10**6), f"leaf {idx_lf} radial allowance {fmt_dec(allow)} <= 5e-6")

        v_cut = parse_q(v_cut_str)
        check(v_cut >= 0, f"leaf {idx_lf} negative v_cut")
        c35_hi, c12_hi, dh_hi, e_hi = content_bounds_on_box(
            ul, uh, xh, dh_lines, c12_lines, c35_lines, verified_shift_bands
        )

        tail_inc = inc_half_tilt_tail(c12_hi, e_hi, v_cut)
        worst_inc = tail_inc
        check(isinstance(v_cells, list), f"leaf {idx_lf} v_cells must be list")
        if v_cut == 0:
            check(len(v_cells) == 0, f"leaf {idx_lf} v_cut == 0 must have empty v_cells")
            vcut0_count += 1
        else:
            v_ivs = []
            for vc in v_cells:
                check(isinstance(vc, list) and len(vc) == 4, f"leaf {idx_lf} malformed v_cell")
                vl, vh, theta_str, m_tag = parse_q(vc[0]), parse_q(vc[1]), vc[2], vc[3]
                check(isinstance(theta_str, str) and isinstance(m_tag, str), f"leaf {idx_lf} theta/m_tag must be str")
                v_ivs.append((vl, vh))
                cell_inc = inc_blend_cell_exact(c35_hi, c12_hi, dh_hi, e_hi, uh, xh, vl, vh, theta_str, m_tag)
                if cell_inc > worst_inc:
                    worst_inc = cell_inc
            cover_intervals_exact(v_ivs, F(0), v_cut)

        leaf_clear = allow - worst_inc
        check(leaf_clear > F(5, 10**6), f"leaf {idx_lf} six-sector clearance {fmt_dec(leaf_clear)} <= 5e-6")
        if leaf_clear < min_clear:
            min_clear = leaf_clear

    # Exact 2D partition verification: area check + exact slice coverage on every elementary u-strip:
    expected_area = (U_BAND_END - U_BAND_START) * F(42)
    check(area_sum == expected_area, f"2D partition area mismatch: {area_sum} != {expected_area}")
    u_cuts_all = sorted({U_BAND_START, U_BAND_END} | {u for ul, uh, _, _ in boxes for u in (ul, uh)})
    for ulo, uhi in zip(u_cuts_all, u_cuts_all[1:]):
        slice_ivs = [(xl, xh) for a, b, xl, xh in boxes if a <= ulo < uhi <= b]
        cover_intervals_exact(slice_ivs, F(0), F(42))

    check(seen_duals == set(dual_map.keys()), "certificate contains unused Stein duals")

    # Re-verify high-energy u >= 2/5 Jensen closure (STATUS 7.5.18 Thm 2):
    a_lin0 = C12_LIN_CAP + (RHO_PK / DEN_PK) * ERR_LIN_CAP
    b_lin0 = ERR_LIN_CAP / DEN_PK
    kappa_uncap = (a_lin0 * a_lin0 + b_lin0 * b_lin0) / C_ISO_PK
    check(kappa_uncap < F(1185, 10000), "Peak kappa_uncap >= 1185/10000")
    p_net = P_PK - kappa_uncap
    min_high_u_clear = S_LO
    last_b = F(0)
    for cell in src_caps2["cells"]:
        ca, cb = parse_q(cell["interval"][0]), parse_q(cell["interval"][1])
        check(ca == last_b and cb > ca, "profile-caps.json cell discontinuity")
        last_b = cb
        P = [parse_q(c) for c in cell["coefficients"]]
        check(len(P) == 4 and P[3] > 0, "invalid profile-caps cubic")
        if cb <= U_BAND_END:
            continue
        ul = max(ca, U_BAND_END)
        b_ctrl = bernstein_1d([P[0], P[1] - p_net, P[2], P[3]], ul, cb)
        cl = S_LO - max(b_ctrl)
        check(cl > F(79, 100000), f"high-u >= 2/5 clearance {fmt_dec(cl)} <= 0.00079")
        min_high_u_clear = min(min_high_u_clear, cl)
    check(last_b == F(2), "profile-caps.json did not end at 2")
    c0_t, c1_t = parse_q(src_caps2["tail"][0]), parse_q(src_caps2["tail"][1])
    check(c1_t - p_net < 0 and S_LO - (c0_t + 2 * (c1_t - p_net)) > F(79, 100000), "high-u >= 2 tail failed")

    return {
        "legacy_duals": len(used_legacy),
        "new_duals": len(new_duals),
        "leaves": len(leaves),
        "vcut0_leaves": vcut0_count,
        "min_intermediate_clearance": fmt_dec(min_clear, 8),
        "min_high_u_clearance": fmt_dec(min_high_u_clear, 6),
    }


# ============================================================================
# 6. Theorem 3: Zero-Radius All-Energy Peak-Ray Consumer Extensions
# ============================================================================
CONSUMER_TARGETS = [
    # Wider intervals from Issue #971 (exact rational endpoint clearance > 9e-8):
    ("8.13(i)_eps_3_4_cap_500_701_wide", F(3, 4), F(500, 701), F(33021, 40000), F(17027, 20000), F(9, 10**8)),
    ("8.10_eps_299_400_cap_713263e-6_wide", F(299, 400), F(713263, 10**6), F(16427, 20000), F(16999, 20000), F(9, 10**8)),
    ("8.13(ii)_eps_94_125_cap_500_701_wide", F(94, 125), F(500, 701), F(20716, 25000), F(21318, 25000), F(9, 10**8)),
    ("8.13d_eps_94_125_cap_713245e-6_wide", F(94, 125), F(713245, 10**6), F(41479, 50000), F(42589, 50000), F(9, 10**8)),
    ("8.1_eps_1891_2500_cap_500_701_wide", EPS_PK, F(500, 701), F(20853, 25000), F(21427, 25000), F(9, 10**8)),
    # Inner subintervals with strict clearance > 1e-6:
    ("8.13(i)_eps_3_4_cap_500_701_1e-6", F(3, 4), F(500, 701), F(516, 625), F(8513, 10000), F(1, 10**6)),
    ("8.10_eps_299_400_cap_713263e-6_1e-6", F(299, 400), F(713263, 10**6), F(4107, 5000), F(8499, 10000), F(1, 10**6)),
    ("8.13(ii)_eps_94_125_cap_500_701_1e-6", F(94, 125), F(500, 701), F(10359, 12500), F(5329, 6250), F(1, 10**6)),
    ("8.13d_eps_94_125_cap_713245e-6_1e-6", F(94, 125), F(713245, 10**6), F(82963, 100000), F(85173, 100000), F(1, 10**6)),
    ("8.1_eps_1891_2500_cap_500_701_1e-6", EPS_PK, F(500, 701), F(4171, 5000), F(857, 1000), F(1, 10**6)),
]


def verify_zero_radius_consumers(targets=CONSUMER_TARGETS) -> list[dict]:
    """Verify exact zero-radius Peak-ray homothety intervals (mu = eps * p_0 <= 1)."""
    out = []
    for label, eps, cap, t_lo, t_hi, min_req in targets:
        mu = eps * P_PK
        check(0 < mu <= 1 and mu * mu <= mu and min_req > 0, f"{label}: invalid homothety scale mu={mu}")
        check(F(1) / eps == P_PK / mu, f"{label}: price identity 1/eps == p_0/mu failed")
        check(0 <= t_lo < t_hi, f"{label}: invalid t interval [{t_lo}, {t_hi}]")
        ell = mu * L0_PK
        beta = mu * B_PK
        # By convexity of t -> t^2 - 2 ell t + 2 beta^2 / eps + mu S_HI, endpoints control [t_lo, t_hi]:
        clearances = [cap - (t * t - 2 * ell * t + 2 * beta * beta / eps + mu * S_HI) for t in (t_lo, t_hi)]
        min_cl = min(clearances)
        check(min_cl > min_req, f"{label}: endpoint clearance {fmt_dec(min_cl, 10)} <= {fmt_dec_up(min_req, 10)}")
        out.append({
            "label": label,
            "mu": f"{mu.numerator}/{mu.denominator}",
            "interval": [fmt_dec(t_lo, 6), fmt_dec_up(t_hi, 6)],
            "min_clearance_1e6": fmt_dec(min_cl * 10**6, 4),
        })
    return out


# ============================================================================
# 7. Main Entry Point
# ============================================================================
def run_verification(repo_root: Path, cert_override: dict | None = None) -> dict:
    ck_dir = repo_root / "research/conjecture-K"
    verify_upstream_digests(ck_dir)

    cert_path = ck_dir / "code/all-energy-peak-gemini-c1de/cert_all_energy_peak.json"
    cert = cert_override if cert_override is not None else json.loads(
        cert_path.read_text(encoding="utf-8"),
        parse_float=F,
    )

    n_barriers, n_extra_barriers = verify_score_barriers_11_49a(ck_dir, cert["extra_score_barriers"])
    radau_params = verify_radau_curvature(cert["radau"])
    shift_bands = verify_tilt_shift_stein_score(cert["shift_splines"])
    dh_lines, c12_lines, c35_lines = verify_kernels_and_fy_envelopes(
        ck_dir, cert["dh_fy_lines"], cert["c12_fy_lines"], cert["c35_fy_lines"]
    )
    cover_summary = verify_all_energy_peak_cover(
        ck_dir, cert, dh_lines, c12_lines, c35_lines, shift_bands, radau_params
    )
    consumers = verify_zero_radius_consumers()
    return {
        "score_barriers_11_49a": n_barriers,
        "extra_score_barriers": n_extra_barriers,
        "radau_w0": fmt_dec_up(radau_params[0], 10),
        "radau_mixture_max": fmt_dec_up(radau_params[2], 12),
        "shift_spline_bands": len(shift_bands),
        "dh_fy_slopes": len(dh_lines),
        "c12_fy_slopes": len(c12_lines),
        "c35_fy_slopes": len(c35_lines),
        "cover": cover_summary,
        "consumers": consumers,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Zero-float, zero-assert verifier for Issue #971 (KAEP).")
    parser.add_argument("--repo-root", type=Path, default=Path(__file__).resolve().parents[4])
    args = parser.parse_args()

    res = run_verification(args.repo_root.resolve())
    cov = res["cover"]
    print("PASS: All-Energy Six-Sector Retained Conjecture K at the Peak (#971, KAEP)")
    print(
        f"  11.49a whole-ray barriers re-verified: {res['score_barriers_11_49a']} + {res['extra_score_barriers']} rows; "
        f"3.3b Gauss-Radau w0={res['radau_w0']}, M={res['radau_mixture_max']}"
    )
    print(
        f"  Theorem 1: universal ||dh|| < (13/250) sqrt(delta) + {res['shift_spline_bands']} spline bands; "
        f"FY slopes dh={res['dh_fy_slopes']}, c12={res['c12_fy_slopes']}, c35={res['c35_fy_slopes']}"
    )
    print(
        f"  Theorem 2 ([0.0463, 0.40] x [0, 42] x [0, inf)^2): "
        f"{cov['legacy_duals']} legacy + {cov['new_duals']} new Stein duals, "
        f"{cov['leaves']} leaves ({cov['vcut0_leaves']} pure s_A=1/2), "
        f"min clearance = {cov['min_intermediate_clearance']} (high-u >= 0.40: {cov['min_high_u_clearance']})"
    )
    for c in res["consumers"]:
        print(f"  Theorem 3 ({c['label']}, mu={c['mu']}): {c['interval']} clearance > {c['min_clearance_1e6']}e-6")
    return 0


if __name__ == "__main__":
    sys.exit(main())
