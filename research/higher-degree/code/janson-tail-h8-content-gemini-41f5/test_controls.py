#!/usr/bin/env python3
"""Adversarial positive, negative, tamper, and live C++17 --falsify test suite for
JCLODD (Refs #453, #922; STATUS.md row 4.67).

Agent-ID: gemini-41f5

Run with:
    python3 -IB research/higher-degree/code/janson-tail-h8-content-gemini-41f5/test_controls.py
    python3 -IB -O research/higher-degree/code/janson-tail-h8-content-gemini-41f5/test_controls.py

Strict discipline:
- Pure Python 3 stdlib only, zero floats, zero Decimal/complex, zero assert statements.
"""

import copy
from fractions import Fraction as F
import json
from pathlib import Path
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import verify as V  # noqa: E402


def must_fail(fn, label: str) -> None:
    failed = False
    try:
        fn()
    except V.VerificationError:
        failed = True
    V.check(failed, f"negative control `{label}` unexpectedly PASSED")


def frac_to_dyadic(q: F) -> list[int]:
    """Convert an exact binary dyadic Fraction p / 2^k into [sign, mant, exp2]."""
    if q == 0:
        return [0, 0, 0]
    sign = 1 if q < 0 else 0
    aq = -q if q < 0 else q
    den = aq.denominator
    V.check((den & (den - 1)) == 0, f"non-dyadic denominator {den}")
    exp2 = -(den.bit_length() - 1)
    mant = aq.numerator
    while (mant & 1) == 0:
        mant >>= 1
        exp2 += 1
    return [sign, mant, exp2]


def run_tampered_json(base_obj: dict, mutator, label: str) -> None:
    tampered = copy.deepcopy(base_obj)
    mutator(tampered)
    with tempfile.TemporaryDirectory(prefix="jclodd_tamper_") as tmpd:
        p = Path(tmpd) / "tampered.json"
        p.write_text(json.dumps(tampered), encoding="utf-8")
        must_fail(lambda: V.run_all_checks(p), label)


def main() -> int:
    passed = 0

    # C01: Positive baseline verification on live result.json:
    V.run_all_checks()
    passed += 1

    # C02-C05: AST hygiene negative controls:
    lit_bad = "x = 1" + ".5\n"
    must_fail(lambda: V.audit_python_source(lit_bad, "bad_float_lit.py"), "C02 float literal")
    passed += 1

    must_fail(lambda: V.audit_python_source("assert 1 == 1\n", "bad_assert.py"), "C03 assert statement")
    passed += 1

    id_bad = "y = " + "fl" + "oat(3)\n"
    must_fail(lambda: V.audit_python_source(id_bad, "bad_id.py"), "C04 float identifier")
    passed += 1

    must_fail(lambda: V.audit_python_source("from math import sq" + "rt\n", "bad_math.py"), "C05 banned math.sqrt")
    passed += 1

    # C06: Strict JSON float token rejection:
    with tempfile.TemporaryDirectory(prefix="jclodd_json_") as tmpd:
        jp = Path(tmpd) / "bad.json"
        jp.write_text('{"a": 0' + '.25}', encoding="utf-8")
        must_fail(lambda: V.load_json_strict(jp), "C06 JSON float token")
    passed += 1

    # C07-C10: C++17 zero-libm static audit negative controls:
    cpp_src = (HERE / "certify_janson_h8.cpp").read_text(encoding="utf-8")
    must_fail(
        lambda: V.audit_cpp_zero_libm(cpp_src.replace("#ifdef NDEBUG", "// stripped").replace("#error", "// stripped")),
        "C07 missing NDEBUG #error",
    )
    passed += 1

    must_fail(
        lambda: V.audit_cpp_zero_libm("#include <cm" + "ath>\n" + cpp_src),
        "C08 <cmath> include",
    )
    passed += 1

    must_fail(
        lambda: V.audit_cpp_zero_libm(cpp_src + "\ndouble bad_fn(double x) { return sq" + "rt(x); }\n"),
        "C09 libm sqrt call",
    )
    passed += 1

    must_fail(
        lambda: V.audit_cpp_zero_libm(cpp_src.replace("-ffp-contract=off", "")),
        "C10 missing -ffp-contract=off",
    )
    passed += 1

    # C11-C18: Live C++17 compile-time -DNDEBUG, nm -u audit, and all 6 --falsify runs:
    cpp_path = HERE / "certify_janson_h8.cpp"
    with tempfile.TemporaryDirectory(prefix="jclodd_cpp_ctrl_") as tmpd:
        bin_path = Path(tmpd) / "certify_janson_h8"
        nd_bin = Path(tmpd) / "certify_ndebug"

        # C11: -DNDEBUG compile-time failure:
        nd = subprocess.run(
            ["c++", "-std=c++17", "-DNDEBUG", str(cpp_path), "-o", str(nd_bin)],
            capture_output=True, text=True,
        )
        V.check(nd.returncode != 0, "C11 -DNDEBUG compile unexpectedly succeeded")
        passed += 1

        # C12: Clean -Werror build + nm -u zero-libm check:
        subprocess.run(
            [
                "c++", "-std=c++17", "-O3", "-ffp-contract=off", "-frounding-math",
                "-pthread", "-Wall", "-Wextra", "-Werror", str(cpp_path), "-o", str(bin_path),
            ],
            check=True,
        )
        nm_out = subprocess.run(["nm", "-u", str(bin_path)], capture_output=True, text=True, check=True).stdout
        for bs in ("sqrt", "exp", "log", "sin", "cos", "acos", "atan", "erf", "erfc", "ldexp", "strtod", "atof"):
            for line in nm_out.splitlines():
                sym = line.strip().lstrip("_")
                V.check(sym != bs and not sym.startswith(bs + "$"), f"C12 forbidden symbol {sym}")
        passed += 1

        # C13-C18: All 6 live --falsify controls:
        falsify_cases = [
            ("C13", "bad_fe_round", "FE_UPWARD"),
            ("C14", "bad_gc_inflate", "gc_ivs"),
            ("C15", "bad_jc_tail", "bad_jc_tail"),
            ("C16", "bad_jc_cap", "bad_jc_cap"),
            ("C17", "bad_p27_room", "room_27_lo"),
            ("C18", "bad_monomial_nobreach", "falsify_nobreach"),
        ]
        for cid, mode, tok in falsify_cases:
            proc = subprocess.run([str(bin_path), "--falsify", mode], capture_output=True, text=True)
            out_all = proc.stdout + "\n" + proc.stderr
            V.check(proc.returncode != 0 and tok in out_all, f"{cid} --falsify {mode} did not hit `{tok}`")
            passed += 1

    # Load live JSON receipt for structural/mathematical tamper controls C19-C38:
    base = V.load_json_strict(HERE / "result.json")

    # C19: Tampered cpp_source_sha256:
    run_tampered_json(
        base,
        lambda d: d.__setitem__("cpp_source_sha256", "0" * 64),
        "C19 tampered cpp_source_sha256",
    )
    passed += 1

    # C20: Tampered schema / agent_id:
    run_tampered_json(
        base,
        lambda d: d.__setitem__("agent_id", "wrong-agent"),
        "C20 tampered agent_id",
    )
    passed += 1

    # C21: Inflated (Jc) Gaussian cut baseline gc_iv (illegal dual subtraction credit):
    def mut_c21(d: dict) -> None:
        hi = V.dyadic_to_frac(d["jc_cuts"][4]["gc_iv"]["hi_dy"])
        d["jc_cuts"][4]["gc_iv"]["lo_dy"] = frac_to_dyadic(hi + F(1, 1024))
        d["jc_cuts"][4]["gc_iv"]["hi_dy"] = frac_to_dyadic(hi + F(2, 1024))

    run_tampered_json(base, mut_c21, "C21 inflated gc_iv")
    passed += 1

    # C22: Missing a2_tail = a2 - sum_mu / sig_a^2 penalty on SR = 30 tail:
    def mut_c22(d: dict) -> None:
        sb = d["theorem1_law_rows"][2]["sample_jc_box"]  # 0.6600
        sb["jm0_poly"]["a6"] = [0, 0, 0]
        sb["jm0_poly"]["a4"] = [0, 0, 0]
        sb["jm0_poly"]["a2"] = [0, 1, -20]

    run_tampered_json(base, mut_c22, "C22 SR=30 a2_tail violation")
    passed += 1

    # C23: Under-approximated jm0_a0_eff_dy (below a0 - sum mu_m * g_{c_m}):
    def mut_c23(d: dict) -> None:
        sb = d["theorem1_law_rows"][2]["sample_jc_box"]
        v = V.dyadic_to_frac(sb["jm0_a0_eff_dy"])
        sb["jm0_a0_eff_dy"] = frac_to_dyadic(v - F(1, 1024))

    run_tampered_json(base, mut_c23, "C23 under-approximated jm0_a0_eff_dy")
    passed += 1

    # C24: Lowered ub_C_dy below pure-Fraction box supremum:
    def mut_c24(d: dict) -> None:
        sb = d["theorem1_law_rows"][18]["sample_jc_box"]  # 0.8500
        v = V.dyadic_to_frac(sb["ub_C_dy"])
        sb["ub_C_dy"] = frac_to_dyadic(v - F(1, 2048))

    run_tampered_json(base, mut_c24, "C24 lowered sample_jc_box ub_C_dy")
    passed += 1

    # C25: Panel node majorization breach on benchmark row 0.6600:
    def mut_c25(d: dict) -> None:
        sb = d["theorem1_law_rows"][2]["sample_jc_box"]
        v = V.dyadic_to_frac(sb["caps0_hi_dy"][120])
        sb["caps0_hi_dy"][120] = frac_to_dyadic(v + F(1, 512))

    run_tampered_json(base, mut_c25, "C25 benchmark row panel majorization breach")
    passed += 1

    # C26: Impossible C_jc_star_dy below C_gauss_iv.lo:
    def mut_c26(d: dict) -> None:
        r = d["theorem1_law_rows"][6]  # 0.7400
        cg_lo = V.dyadic_to_frac(r["C_gauss_iv"]["lo_dy"])
        r["C_jc_star_dy"] = frac_to_dyadic(cg_lo - F(1, 1024))

    run_tampered_json(base, mut_c26, "C26 C_jc_star_dy < C_gauss_lo")
    passed += 1

    # C27: Live G80LC row ints tamper:
    def mut_c27(d: dict) -> None:
        d["theorem1_law_rows"][6]["ints"][0] += 1

    run_tampered_json(base, mut_c27, "C27 G80LC ints mismatch")
    passed += 1

    # C28: Theorem 2 1-ppm sharpness control across all 7 canonical games:
    t2_res = V.verify_theorem2()
    V.check(len(t2_res) == 7 and all(r["shift"] > F(10800, 10 ** 6) for r in t2_res), "C28 Thm2 7-game sharpness")
    passed += 1

    # C29: Theorem 3A live H8GEN mu5_lo mismatch:
    def mut_c29(d: dict) -> None:
        mr = d["theorem3_ms_rows"][5]  # 0.8500
        v = V.dyadic_to_frac(mr["mu5_lo_h8gen_dy"])
        mr["mu5_lo_h8gen_dy"] = frac_to_dyadic(v + F(1, 1024))

    run_tampered_json(base, mut_c29, "C29 H8GEN mu5_lo mismatch")
    passed += 1

    # C30: Theorem 3A C_quad_ell_hi_dy lowered below origin g_{m,2} formula:
    def mut_c30(d: dict) -> None:
        mr = d["theorem3_ms_rows"][0]
        v = V.dyadic_to_frac(mr["C_quad_ell_hi_dy"])
        mr["C_quad_ell_hi_dy"] = frac_to_dyadic(v - F(1, 2))

    run_tampered_json(base, mut_c30, "C30 C_quad_ell_hi_dy too small")
    passed += 1

    # C31: Theorem 3A Gamma_MS_hi_dy lowered below H_hess_star formula:
    def mut_c31(d: dict) -> None:
        mr = d["theorem3_ms_rows"][13]
        v = V.dyadic_to_frac(mr["Gamma_MS_hi_dy"])
        mr["Gamma_MS_hi_dy"] = frac_to_dyadic(v - F(1))

    run_tampered_json(base, mut_c31, "C31 Gamma_MS_hi_dy too small")
    passed += 1

    # C32: Kummer Rice tangent a_hi_dy lowered below concave intercept:
    def mut_c32(d: dict) -> None:
        kt = d["kummer_tangents_25"][5]
        v = V.dyadic_to_frac(kt["a_hi_dy"])
        kt["a_hi_dy"] = frac_to_dyadic(v - F(1, 256))

    run_tampered_json(base, mut_c32, "C32 Kummer tangent under-approximation")
    passed += 1

    # C33: P27 2D partition hole:
    def mut_c33(d: dict) -> None:
        c = d["theorem3_p27_full_cover"]["certs"][10]
        v = V.dyadic_to_frac(c["u_hi_dy"])
        c["u_hi_dy"] = frac_to_dyadic(v - F(1, 1 << 22))

    run_tampered_json(base, mut_c33, "C33 P27 2D partition hole")
    passed += 1

    # C34: P27 2D partition overlap with preserved total area (area-preserving swap/overlap):
    def mut_c34(d: dict) -> None:
        certs = d["theorem3_p27_full_cover"]["certs"]
        # Cert 2 and Cert 3 share same [u_lo, u_hi] and adjacent chi slabs [ca2, cm], [cm, cb3]:
        # Make Cert 2 [ca2, cb3 - 2] and Cert 3 [ca2, ca2 + 2] -> total area preserved ((cb3 - 2 - ca2) + 2 == cb3 - ca2),
        # while [ca2, ca2 + 2] is double-covered and [cb3 - 2, cb3] is uncovered!
        ca2 = V.dyadic_to_frac(certs[2]["chi_lo_dy"])
        cb3 = V.dyadic_to_frac(certs[3]["chi_hi_dy"])
        certs[2]["chi_hi_dy"] = frac_to_dyadic(cb3 - F(2))
        certs[3]["chi_lo_dy"] = frac_to_dyadic(ca2)
        certs[3]["chi_hi_dy"] = frac_to_dyadic(ca2 + F(2))

    run_tampered_json(base, mut_c34, "C34 P27 area-preserving overlap+hole")
    passed += 1

    # C35: P27 U >= 512 tail slope violation:
    def mut_c35(d: dict) -> None:
        c = d["theorem3_p27_full_cover"]["certs"][5]
        c["a3_dy"] = frac_to_dyadic(F(1, 1 << 40))
        c["c1_dy"] = frac_to_dyadic(F(-10))

    run_tampered_json(base, mut_c35, "C35 P27 tail slope violation")
    passed += 1

    # C36: P27 panel majorization violation on [0, 512]:
    def mut_c36(d: dict) -> None:
        c = d["theorem3_p27_full_cover"]["certs"][12]
        v = V.dyadic_to_frac(c["c0_dy"])
        c["c0_dy"] = frac_to_dyadic(v - F(1, 1024))

    run_tampered_json(base, mut_c36, "C36 P27 panel majorization violation")
    passed += 1

    # C37: P27 dual_ub_dy under-reporting dual objective:
    def mut_c37(d: dict) -> None:
        c = d["theorem3_p27_full_cover"]["certs"][20]
        v = V.dyadic_to_frac(c["dual_ub_dy"])
        c["dual_ub_dy"] = frac_to_dyadic(v - F(1, 2048))

    run_tampered_json(base, mut_c37, "C37 P27 under-reported dual_ub_dy")
    passed += 1

    # C38: Theorem 3C C^3 unimodular monomial witness out-of-piece / non-breach tamper:
    def mut_c38a(d: dict) -> None:
        mw = d["theorem3_c3_monomial_witnesses"][3]  # P17
        tb = F(mw["tb_6"], 10 ** 6)
        mw["t_vis_iv"]["hi_dy"] = frac_to_dyadic(F(tb.numerator, 1 << 20) + F(1))

    run_tampered_json(base, mut_c38a, "C38a C^3 witness t_vis outside piece")

    def mut_c38b(d: dict) -> None:
        mw = d["theorem3_c3_monomial_witnesses"][9]  # P23
        mw["breach_lo_dy"] = frac_to_dyadic(F(0))

    run_tampered_json(base, mut_c38b, "C38b C^3 witness zero breach")
    passed += 1

    print(f"[CONTROLS PASSED] {passed}/38 positive, negative, tamper, and live C++17 --falsify controls verified.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
