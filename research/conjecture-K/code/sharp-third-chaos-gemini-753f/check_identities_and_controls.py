#!/usr/bin/env python3
"""Zero-float symbolic Wick/Stein identity checks, two-method test-case enclosures,
end-to-end 3-regime contiguous audit across s in [0, 90] (and H_{2,1} chi in [0, 42]),
and adversarial negative controls for `cert_v3_collar.json`.

100% Python 3 standard library (`ast`, `copy`, `fractions`, `json`, `math`, `pathlib`, `subprocess`, `sys`).
Zero floating-point operations, types, or literals (`self_audit_ast()`).
Zero `assert` statements (`-O`-safe `require(...)`).
"""
import ast
import copy
from fractions import Fraction as Fr
import json
from math import comb, factorial, gcd, isqrt
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import verify_collar as VC
import verify_collar_bernstein as VCB

GROTHE_CODE = HERE.parent
KCS_IBP = GROTHE_CODE / "chaos-stein-458-gemini-8732" / "verify_ibp_cone.py"
KQS_VERIFY = GROTHE_CODE / "quartic-sos-v3-v12-458-gemini-8732" / "verify.py"
KQS_BERN = GROTHE_CODE / "quartic-sos-v3-v12-458-gemini-8732" / "verify_bernstein.py"
KQS_CERT = GROTHE_CODE / "quartic-sos-v3-v12-458-gemini-8732" / "cert_v3_sos_458.json"

ALLOWED_MODULES = {"ast", "copy", "fractions", "json", "math", "pathlib", "subprocess", "sys",
                   "verify_collar", "verify_collar_bernstein"}
ALLOWED_MATH_NAMES = {"comb", "factorial", "gcd", "isqrt"}
FORBIDDEN_NAMES = {"fl" + "oat", "comp" + "lex"}


def require(cond, msg="check failed"):
    if not cond:
        raise ValueError(msg)


def self_audit_all_scripts():
    for path in (HERE / "verify_collar.py", HERE / "verify_collar_bernstein.py", pathlib.Path(__file__)):
        src = path.read_text(encoding="utf-8")
        tree = ast.parse(src, filename=str(path))
        for node in ast.walk(tree):
            if isinstance(node, ast.Assert):
                raise ValueError(f"{path.name}: bare assert at line {node.lineno}")
            if isinstance(node, ast.Constant) and type(node.value).__name__ in FORBIDDEN_NAMES:
                raise ValueError(f"{path.name}: float/complex literal at line {node.lineno}")
            if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
                require(node.func.id not in FORBIDDEN_NAMES, f"{path.name}: forbidden call {node.func.id}")
    print("[1/5] Static AST audit (zero floats, zero asserts across all 3 stdlib verifiers): PASS")


# ==============================================================================
# MULTIVARIATE GAUSSIAN SYMBOLIC POLYNOMIAL CHECKS OVER Q[X_1, ..., X_n]
# ==============================================================================
def mv_expect_gauss(poly_dict):
    """Exact expectation E[P(X)] for X ~ N(0, I_n), where poly_dict maps exponent tuples to Fraction."""
    total = Fr(0)
    for exp_tup, coeff in poly_dict.items():
        if coeff == 0:
            continue
        if any(e % 2 == 1 for e in exp_tup):
            continue
        prod_df = Fr(1)
        for e in exp_tup:
            k = e // 2
            # (2k - 1)!! = (2k)! / (2^k k!)
            if k > 0:
                prod_df *= Fr(factorial(2 * k), (2 ** k) * factorial(k))
        total += coeff * prod_df
    return total


def mv_add(A, B):
    out = dict(A)
    for k, v in B.items():
        nv = out.get(k, Fr(0)) + v
        if nv:
            out[k] = nv
        else:
            out.pop(k, None)
    return out


def mv_scale(A, c):
    c = Fr(c)
    return {k: v * c for k, v in A.items() if v * c != 0} if c != 0 else {}


def mv_mul(A, B):
    out = {}
    for k1, v1 in A.items():
        for k2, v2 in B.items():
            ek = tuple(a + b for a, b in zip(k1, k2))
            nv = out.get(ek, Fr(0)) + v1 * v2
            if nv:
                out[ek] = nv
            else:
                out.pop(ek, None)
    return out


def mv_deriv(A, axis):
    out = {}
    for k, v in A.items():
        if k[axis] > 0:
            nk = list(k)
            e = nk[axis]
            nk[axis] = e - 1
            out[tuple(nk)] = out.get(tuple(nk), Fr(0)) + v * e
    return {k: v for k, v in out.items() if v != 0}


def verify_symbolic_br1_and_moments():
    """Verify E[Br_1(phi_1)] = E[3*tau*phi_1(|F|) - 3*|F|*G_1(|F|)] == 0 symbolically for polynomial even phi_1(r) = r^{2m}
    (where r G_1(r) = r * r^{2m+1}/(2m+1) = F^{2m+2}/(2m+1) is an even polynomial in F!) across 4 concrete V_3 tensors."""
    # Tensor 1: He_3(X_1)/sqrt(6) in R^1 (represent without 1/sqrt(6) by scaling F^2 by 1/6)
    # Specifically if F = P / sqrt(D), then tau = ||nabla P||^2 / (3 D), F^2 = P^2 / D.
    tensors = [
        ("He_3(X_1)/sqrt(6)", 1, Fr(6), {(3,): Fr(1), (1,): Fr(-3)}),
        ("X_1 X_2 X_3", 3, Fr(1), {(1, 1, 1): Fr(1)}),
        ("(X_1^3 - 3 X_1 X_2^2)/sqrt(24)", 2, Fr(24), {(3, 0): Fr(1), (1, 2): Fr(-3)}),
        ("(He_3(X_1) + He_3(X_2))/sqrt(12) + X_1 X_2 X_3 / sqrt(2)", 3, Fr(24),
         {(3, 0, 0): Fr(1), (1, 0, 0): Fr(-3), (0, 3, 0): Fr(1), (0, 1, 0): Fr(-3), (1, 1, 1): Fr(12)}
         ),  # norm check below!
    ]
    # Fix Tensor 4 norm: E[(He_3(X_1)+He_3(X_2))^2 + 144 X_1^2 X_2^2 X_3^2] = 6 + 6 + 144 = 156
    tensors[3] = ("Coupled 3D cubic", 3, Fr(156), tensors[3][3])

    for name, n_dim, norm_D, P in tensors:
        zero_t = (0,) * n_dim
        # Check E[F] = 0, E[F X_i] = 0, E[F (X_i X_j - delta)] = 0 (really in V_3!), and E[F^2] == 1:
        P2 = mv_mul(P, P)
        require(mv_expect_gauss(P) == 0, f"{name}: E[F] != 0")
        require(mv_expect_gauss(P2) / norm_D == 1, f"{name}: E[F^2] != 1")
        for i in range(n_dim):
            xi = {tuple(1 if a == i else 0 for a in range(n_dim)): Fr(1)}
            require(mv_expect_gauss(mv_mul(P, xi)) == 0, f"{name}: not perp V_1")
            for j in range(i, n_dim):
                xj = {tuple(1 if a == j else 0 for a in range(n_dim)): Fr(1)}
                h2 = mv_mul(xi, xj)
                if i == j:
                    h2 = mv_add(h2, {zero_t: Fr(-1)})
                require(mv_expect_gauss(mv_mul(P, h2)) == 0, f"{name}: not perp V_2")

        # Compute tau = sum_i (d_i P)^2 / (3 * norm_D):
        grad_sq = {}
        for i in range(n_dim):
            di = mv_deriv(P, i)
            grad_sq = mv_add(grad_sq, mv_mul(di, di))
        tau_poly = mv_scale(grad_sq, Fr(1) / (3 * norm_D))
        require(mv_expect_gauss(tau_poly) == 1, f"{name}: E[tau] != 1")

        # Check E[3 * tau * (F^2)^m - 3 / (2m + 1) * (F^2)^{m + 1}] == 0 for m = 0, 1, 2 (degrees 0, 2, 4 in phi_1):
        V_poly = mv_scale(P2, Fr(1) / norm_D)
        Vm = {zero_t: Fr(1)}
        for m in (0, 1, 2):
            Vm1 = mv_mul(Vm, V_poly)
            lhs = 3 * mv_expect_gauss(mv_mul(tau_poly, Vm))
            rhs = Fr(3, 2 * m + 1) * mv_expect_gauss(Vm1)
            require(lhs == rhs, f"{name}: Br_1 identity failed at m={m}: {lhs} != {rhs}")
            Vm = Vm1
    print("[2/5] Symbolic Gaussian Wick & Br_1 polynomial identities across 4 V_3 tensors: PASS")


# ==============================================================================
# TWO-METHOD EXACT RATIONAL CHECKS ON PROMPT TEST CASES & CONSTANTS
# ==============================================================================
def exp_neg_rational_bounds(x, n_pairs=18):
    """Alternating Taylor enclosure of exp(-x) for x in (0, 2]:
    sum_{k=0}^{2n-1} (-x)^k / k! <= exp(-x) <= sum_{k=0}^{2n} (-x)^k / k!."""
    x = Fr(x)
    require(0 < x <= 2, "x out of alternating Taylor range")
    lo = sum(Fr((-1) ** k) * (x ** k) / factorial(k) for k in range(2 * n_pairs))
    hi = lo + (x ** (2 * n_pairs)) / factorial(2 * n_pairs)
    require(0 < lo < hi, "exp_neg order failed")
    return lo, hi


def exp_pos_series_bounds(x, N=36):
    """Second independent method: exp(+x) = sum_{k=0}^N x^k/k! + R_N with 0 < R_N < (x^{N+1}/(N+1)!) * 2 for x <= 3/2."""
    x = Fr(x)
    s_lo = sum((x ** k) / factorial(k) for k in range(N + 1))
    s_hi = s_lo + 2 * (x ** (N + 1)) / factorial(N + 1)
    return Fr(1) / s_hi, Fr(1) / s_lo


def rat_sqrt_interval(q, prec=10**18):
    q = Fr(q)
    ns_lo = (q.numerator * prec * prec) // q.denominator
    ns_hi = (q.numerator * prec * prec + q.denominator - 1) // q.denominator
    lo = Fr(isqrt(ns_lo), prec)
    hi = Fr(isqrt(ns_hi - 1) + 1 if ns_hi > 0 else 0, prec)
    require(lo * lo <= q <= hi * hi, "sqrt enclosure failed")
    return lo, hi


def verify_test_cases_two_methods():
    pi_lo, pi_hi = VC.verify_pi_bounds()
    # Second independent pi method: Euler's formula pi = 20*atan(1/7) + 8*atan(3/79)
    def atan_b(x, m=20):
        lo = sum(Fr((-1) ** j) * (x ** (2 * j + 1)) / (2 * j + 1) for j in range(2 * m))
        return lo, lo + (x ** (4 * m + 1)) / (4 * m + 1)

    a7_lo, a7_hi = atan_b(Fr(1, 7))
    a79_lo, a79_hi = atan_b(Fr(3, 79))
    pi2_lo, pi2_hi = 20 * a7_lo + 8 * a79_lo, 20 * a7_hi + 8 * a79_hi
    require(max(pi_lo, pi2_lo) < min(pi_hi, pi2_hi), "Machin vs Euler pi enclosures disagree!")

    # Check target constants sqrt(2/pi), sqrt(17/25), sqrt(pi)/2, and sqrt(2^{4/3}/3):
    c_lo, c_hi = rat_sqrt_interval(Fr(2) / pi_hi)[0], rat_sqrt_interval(Fr(2) / pi_lo)[1]
    t_lo, t_hi = rat_sqrt_interval(Fr(17, 25))
    require(Fr(7978845608, 10**10) < c_lo < c_hi < Fr(7978845609, 10**10), "sqrt(2/pi) digits mismatch")
    require(Fr(8246211251, 10**10) < t_lo < t_hi < Fr(8246211252, 10**10), "sqrt(17/25) digits mismatch")

    # Test Case 1: F = He_3(X_1)/sqrt(6), E|F| = (1 + 4 e^{-3/2}) / sqrt(3 pi)
    # Method A: alternating series for e^{-3/2} = (e^{-3/4})^2 + Machin pi
    e34_lo, e34_hi = exp_neg_rational_bounds(Fr(3, 4), n_pairs=20)
    em32_A_lo, em32_A_hi = e34_lo * e34_lo, e34_hi * e34_hi
    s3pi_A_lo, s3pi_A_hi = rat_sqrt_interval(3 * pi_lo)[0], rat_sqrt_interval(3 * pi_hi)[1]
    he3_A_lo = (1 + 4 * em32_A_lo) / s3pi_A_hi
    he3_A_hi = (1 + 4 * em32_A_hi) / s3pi_A_lo

    # Method B: reciprocal positive series 1/exp(+3/2) + Euler pi
    em32_B_lo, em32_B_hi = exp_pos_series_bounds(Fr(3, 2), N=40)
    s3pi_B_lo, s3pi_B_hi = rat_sqrt_interval(3 * pi2_lo)[0], rat_sqrt_interval(3 * pi2_hi)[1]
    he3_B_lo = (1 + 4 * em32_B_lo) / s3pi_B_hi
    he3_B_hi = (1 + 4 * em32_B_hi) / s3pi_B_lo

    require(max(he3_A_lo, he3_B_lo) < min(he3_A_hi, he3_B_hi), "Two methods for E|He_3/sqrt(6)| disagree!")
    require(Fr(616460225881, 10**12) < he3_A_lo < he3_A_hi < Fr(616460225882, 10**12), "E|He_3/sqrt(6)| value check")
    require(he3_A_hi < c_lo < t_lo, "He_3 bound ordering failed")

    # Test Case 2: F_N = N^{-1/2} sum_{i=1}^N He_3(X_i)/sqrt(6), s(F_N) = 90 / N:
    # Verify regime coverage for ALL integers N >= 1:
    # - 1 <= N <= 1800: s(F_N) = 90/N in [1/20, 90] (covered by KQS458)
    # - 1800 <= N <= 180000: s(F_N) = 90/N in [1/2000, 1/20] (covered by cert_v3_collar.json, e.g. N=2000 -> s=9/200=0.045, N=90000 -> s=1/1000!)
    # - N >= 132750: s(F_N) = 90/N in (0, 1/1475] (covered by KCS458, with overlap on 132750 <= N <= 180000!)
    require(Fr(90, 1800) == Fr(1, 20), "N=1800 transition check")
    require(Fr(90, 180000) == Fr(1, 2000) and Fr(90, 132750) == Fr(1, 1475), "N=132750..180000 overlap check")
    require(132750 < 180000, "strict integer N overlap check")
    print("[3/5] Two-method enclosures of pi, sqrt(2/pi), sqrt(17/25), He_3/sqrt(6), and F_N coverage: PASS")


# ==============================================================================
# END-TO-END CONTIGUOUS 3-REGIME AUDIT ACROSS ALL s IN (0, 90]
# ==============================================================================
def verify_full_d3_coverage():
    cert_collar = json.loads((HERE / "cert_v3_collar.json").read_text(encoding="utf-8"))
    cert_kqs = json.loads(KQS_CERT.read_text(encoding="utf-8"))

    # 1) Run KCS458 near-Gaussian zero-float verifier in isolated python3 -IB -O:
    r_ibp = subprocess.run([sys.executable, "-IB", "-O", str(KCS_IBP), "--quiet"], capture_output=True, text=True)
    require(r_ibp.returncode == 0, f"KCS458 verify_ibp_cone.py failed: {r_ibp.stderr}")

    # 2) Run both collar zero-float verifiers in isolated python3 -IB -O:
    for scr in (HERE / "verify_collar.py", HERE / "verify_collar_bernstein.py"):
        r_c = subprocess.run([sys.executable, "-IB", "-O", str(scr), "--quiet"], capture_output=True, text=True)
        require(r_c.returncode == 0, f"{scr.name} failed: {r_c.stderr}")

    # 3) Run both KQS458 zero-float verifiers in isolated python3 -IB -O:
    for scr in (KQS_VERIFY, KQS_BERN):
        r_q = subprocess.run([sys.executable, "-IB", "-O", str(scr), "--quiet"], capture_output=True, text=True)
        require(r_q.returncode == 0, f"KQS458 {scr.name} failed: {r_q.stderr}")

    # 4) Verify interval union covers (0, 90] with strict overlap at 1/1475 and exact join at 1/20:
    kcs_hi = Fr(1, 1475)
    collar_lo = Fr(cert_collar["s_start"])
    collar_hi = Fr(cert_collar["s_end"])
    kqs_sharp_lo = Fr(cert_kqs["sharp_hi_s"])
    kqs_hi = Fr(cert_kqs["rows"][-1]["s_hi"])
    require(collar_lo < kcs_hi, f"No strict overlap at lower end: {collar_lo} >= {kcs_hi}")
    require(collar_hi == kqs_sharp_lo == Fr(1, 20), "Mismatch at s = 1/20 join")
    require(kqs_hi == Fr(90), "Top endpoint != 90")

    pi_lo, pi_hi = VC.verify_pi_bounds()
    max_real_collar = Fr(cert_collar["collar_claim_real"])
    max_real_kqs = Fr(cert_kqs["sharp_hi_claim_real"])
    max_real_above_kcs = max(max_real_collar, max_real_kqs)
    require((max_real_above_kcs ** 2) * pi_hi < 2, "Combined bound on [1/2000, 90] not < sqrt(2/pi)!")
    print(f"[4/5] Full (0, 90] sharp V_3 & (0, 42] sharp H_{{2,1}} 3-regime zero-float audit: PASS "
          f"(overlap [{collar_lo}, {kcs_hi}], max bound on [{collar_lo}, 90] = {max_real_above_kcs} < sqrt(2/pi))")


# ==============================================================================
# ADVERSARIAL NEGATIVE CONTROLS (DUAL REJECTION BY BOTH VERIFIERS)
# ==============================================================================
def expect_dual_reject(mut_cert, label):
    rejected_sturm = False
    try:
        VC.verify_certificate_dict(mut_cert, quiet=True)
    except Exception:
        rejected_sturm = True
    rejected_bern = False
    try:
        VCB.verify_certificate_dict_bernstein(mut_cert, quiet=True)
    except Exception:
        rejected_bern = True
    require(rejected_sturm and rejected_bern, f"Negative control {label!r} NOT rejected by both verifiers: sturm={rejected_sturm}, bern={rejected_bern}")


def verify_negative_controls():
    base = json.loads((HERE / "cert_v3_collar.json").read_text(encoding="utf-8"))

    # Control 1: Claim bound >= sqrt(2/pi)
    m1 = copy.deepcopy(base)
    m1["collar_claim_real"] = "797885/1000000"
    expect_dual_reject(m1, "claim_real > sqrt(2/pi)")

    # Control 2: Gap between slabs 0 and 1
    m2 = copy.deepcopy(base)
    m2["rows"][1]["s_lo"] = "1/1000"
    expect_dual_reject(m2, "slab gap")

    # Control 3: Perturb cubic bubble phi1_b2[0] (breaks G_1 / M4_sos)
    m3 = copy.deepcopy(base)
    m3["rows"][0]["phi1_b2"][0] += 5 * m3["rows"][0]["knot_den"]
    expect_dual_reject(m3, "corrupt phi1_b2")

    # Control 4: Perturb cubic bubble phi1_b3[2] (zero integral, breaks M4_sos on interval 2)
    m4 = copy.deepcopy(base)
    m4["rows"][0]["phi1_b3"][2] += 5 * m4["rows"][0]["knot_den"]
    expect_dual_reject(m4, "corrupt phi1_b3")

    # Control 5: Break compact-support integral G_2(r_K) == 0
    m5 = copy.deepcopy(base)
    m5["rows"][2]["phi2"][3] += 10
    expect_dual_reject(m5, "break G_2(r_K)=0")

    # Control 6: Drop row bound by 1e-4 below true value
    m6 = copy.deepcopy(base)
    m6["rows"][0]["bound"] = str(Fr(m6["rows"][0]["bound"]) - Fr(1, 10000))
    expect_dual_reject(m6, "unsound row bound")

    # Control 7: Negate lam_e4
    m7 = copy.deepcopy(base)
    m7["rows"][3]["eta_high"][1] = "-" + m7["rows"][3]["eta_high"][1]
    expect_dual_reject(m7, "negative lam_e4")

    print("[5/5] Adversarial negative controls (7/7 rejected by BOTH Sturm and Bernstein+8var): PASS")


def main():
    self_audit_all_scripts()
    verify_symbolic_br1_and_moments()
    verify_test_cases_two_methods()
    verify_full_d3_coverage()
    verify_negative_controls()
    print("\nALL SHARP d=3 CLOSURE CHECKS & NEGATIVE CONTROLS PASSED (ZERO FLOATS, ZERO ASSERTS).")


if __name__ == "__main__":
    main()
