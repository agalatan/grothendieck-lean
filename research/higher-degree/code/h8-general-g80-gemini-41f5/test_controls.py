#!/usr/bin/env python3
"""Live negative and corruption control suite (42/42 controls) for verify.py
on g80 general all-sector finite-amplitude H8 analysis (H8GEN, Refs #453, #627, #922).

Agent-ID: gemini-41f5
Python 3 standard library only; executes identically under `python3 -IB` and `python3 -IB -O`.
AST-audited: zero floating-point literals/calls, zero Decimal usage, zero assert statements.
"""

import copy
from fractions import Fraction as F
import hashlib
from pathlib import Path
import sys

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import verify as V  # noqa: E402


def expect_failure(name: str, fn) -> None:
    try:
        fn()
    except V.VerificationError:
        print(f"  [PASS] {name}: rejected as expected")
        return
    raise RuntimeError(f"CONTROL FAILURE: {name} unexpectedly succeeded!")


def main() -> int:
    repo_root = HERE.parents[3]
    res_path = HERE / "result.json"
    cpp_path = HERE / "certify_h8_general.cpp"

    # 0. Self-audit both verify.py and test_controls.py ASTs first:
    V.audit_python_source((HERE / "verify.py").read_text(encoding="utf-8"), "verify.py")
    V.audit_python_source(Path(__file__).resolve().read_text(encoding="utf-8"), "test_controls.py")

    base_data, base_size = V.load_json_exact(res_path)
    base_cpp = cpp_path.read_text(encoding="utf-8")

    # Baseline sanity check: unmutated receipt must pass!
    V.run_all_checks(
        base_data,
        base_cpp,
        repo_root,
        base_size,
        audit_self_files=(HERE / "verify.py", Path(__file__).resolve()),
    )
    print("[test_controls.py] Baseline verification passed; running 45 negative/corruption controls...")

    # 1. AST assert statement injection:
    expect_failure(
        "C01_ast_assert_forbidden",
        lambda: V.audit_python_source("def f(x):\n    ass" + "ert x > 0\n", "mock_assert.py"),
    )

    # 2. AST floating-point literal injection (constructed via string concat so this file stays 100% zero-float!):
    expect_failure(
        "C02_ast_float_literal_forbidden",
        lambda: V.audit_python_source("x = 1" + ".25\n", "mock_float.py"),
    )

    # 3. AST Decimal import injection:
    expect_failure(
        "C03_ast_decimal_import_forbidden",
        lambda: V.audit_python_source("from dec" + "imal import Dec" + "imal\n", "mock_dec.py"),
    )

    # 4. C++ <cmath> include injection:
    expect_failure(
        "C04_cpp_cmath_include_forbidden",
        lambda: V.audit_cpp_source(base_cpp + "\n#include <cm" + "ath>\n"),
    )

    # 5. C++ std::sqrt call injection:
    expect_failure(
        "C05_cpp_std_sqrt_call_forbidden",
        lambda: V.audit_cpp_source(base_cpp + "\ndouble bad_fn(double x) { return std::sq" + "rt(x); }\n"),
    )

    # 6. C++ strtod call injection:
    expect_failure(
        "C06_cpp_strtod_call_forbidden",
        lambda: V.audit_cpp_source(base_cpp + "\ndouble bad_p(const char* s) { return str" + "tod(s, nullptr); }\n"),
    )

    # 7. C++ missing #ifdef NDEBUG guard:
    bad_cpp_07 = base_cpp.replace("#ifdef NDEBUG", "// stripped", 1)
    V.check(bad_cpp_07 != base_cpp, "precondition C07 failed")
    expect_failure("C07_cpp_missing_ndebug_guard", lambda: V.audit_cpp_source(bad_cpp_07))

    # 8. C++ missing FE_UPWARD enforcement:
    bad_cpp_08 = base_cpp.replace("FE_UPWARD", "FE_TONEAREST")
    V.check(bad_cpp_08 != base_cpp, "precondition C08 failed")
    expect_failure("C08_cpp_missing_fe_upward", lambda: V.audit_cpp_source(bad_cpp_08))

    # 9. Receipt SHA-256 tamper:
    def c09():
        d = copy.deepcopy(base_data)
        s = d["meta"]["source_sha256"]
        d["meta"]["source_sha256"] = ("0" if s[0] != "0" else "1") + s[1:]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C09_source_sha256_tamper", c09)

    # 10. Receipt 300 KB size cap exceeded:
    expect_failure(
        "C10_receipt_size_cap_300kb",
        lambda: V.run_all_checks(base_data, base_cpp, repo_root, 300_000),
    )

    # 11. Inverted dyadic interval (lo > hi):
    def c11():
        d = copy.deepcopy(base_data)
        z0 = d["rows"][8]["Z0"]
        z0["lo_dy"], z0["hi_dy"] = z0["hi_dy"], z0["lo_dy"]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C11_inverted_dyadic_interval", c11)

    # 12. pi_iv shifted outside Machin pi bracket:
    def c12():
        d = copy.deepcopy(base_data)
        d["meta"]["pi_iv"] = {"lo_dy": [0, 3, 0], "hi_dy": [0, 3, 0]}
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C12_pi_iv_outside_machin_bracket", c12)

    # 13. Row ints tampered (breaks live G80LC / SH8G / H8FIN binding):
    def c13():
        d = copy.deepcopy(base_data)
        d["rows"][12]["ints"][0] += 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C13_row_ints_mismatch_live_g80lc_sh8g", c13)

    # 14. Z_ret interval disjoint from landed SH8G pure_cost.Z_ret:
    def c14():
        d = copy.deepcopy(base_data)
        d["rows"][4]["Z_ret"] = {"lo_dy": [0, 1, -1], "hi_dy": [0, 1, -1]}
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C14_zret_disjoint_from_landed_sh8g", c14)

    # 15. sig_star_4096 tampered (breaks bit-exact binding to landed G80LC sig_star_dy):
    def c15():
        d = copy.deepcopy(base_data)
        d["rows"][20]["sig_star_4096"] = 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C15_sig_star_4096_mismatch_live_g80lc", c15)

    # 16. Tilt shifts tampered (breaks live G80H67 tilts binding):
    def c16():
        d = copy.deepcopy(base_data)
        d["meta"]["witness"]["tilts"]["T1"] = [[1, 3], [1, 8]]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C16_tilt_shifts_mismatch_live_g80h67", c16)

    # 17. Gauge-breaking K_inv pair [0, 1] (charge +1 vs -1) rejected by symbolic charge audit:
    bad_cpp_17 = base_cpp.replace("{0, 2}, {0, 5}", "{0, 1}, {0, 5}", 1)
    V.check(bad_cpp_17 != base_cpp, "precondition C17 failed")

    def c17():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_17.encode("utf-8")).hexdigest()
        d["meta"]["k_inv"]["pairs"][0] = [0, 1]
        V.run_all_checks(d, bad_cpp_17, repo_root, base_size)
    expect_failure("C17_kinv_gauge_breaking_pair_rejected", c17)

    # 18. Underestimated lam_max(-K_inv) (2.80 < true 2.81707) rejected by Sylvester M3(mu) > 0 check:
    def c18():
        d = copy.deepcopy(base_data)
        d["meta"]["k_inv"]["lam_neg_hi_dy"] = [0, 14, -2]  # 14/4 = 3.50 >= 2.85 rejected, or test 2.80 = 2867/1024:
        d["meta"]["k_inv"]["lam_neg_hi_dy"] = [0, 2867, -10]  # 2867/1024 = 2.7998 < 2.81707 => M3 < 0!
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C18_kinv_underestimated_lam_neg_sylvester_rejected", c18)

    # 19. K_INV_WEIGHTS in receipt diverging from compiled C++ source:
    def c19():
        d = copy.deepcopy(base_data)
        d["meta"]["k_inv"]["weights"][1] = [3, 2]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C19_kinv_weights_diverge_from_cpp_source", c19)

    # 20. Over-stepped A=inf Sturm rung U_cap + 1/50 at beta = 21/20, alpha = 1/8:
    def c20():
        ok = V.verify_inf_rung_sturm(F(21, 20), F(1, 8), F(1357, 2500) + F(1, 50))
        V.check(ok, "Sturm rejected over-stepped U_cap")
    expect_failure("C20_sturm_overstepped_inf_rung", c20)

    # 21. Over-stepped coupled Bernstein rung (alpha = 0) at A = 5/2, beta = 201/200, U = 11/50:
    def c21():
        ok, _ = V.verify_coupled_rung_bernstein(F(5, 2), F(201, 200), F(0), F(11, 50))
        V.check(ok, "Bernstein rejected over-stepped alpha=0 coupled rung")
    expect_failure("C21_bernstein_overstepped_coupled_alpha0", c21)

    # 22. Over-stepped coupled Bernstein rung (alpha = 1/4) at A = 5/2, beta = 201/200, U = 1/2:
    def c22():
        ok, _ = V.verify_coupled_rung_bernstein(F(5, 2), F(201, 200), F(1, 4), F(1, 2))
        V.check(ok, "Bernstein rejected over-stepped alpha=1/4 coupled rung")
    expect_failure("C22_bernstein_overstepped_coupled_pos_alpha", c22)

    # 23. Corrupted coupled ladder rung inside receipt:
    def c23():
        d = copy.deepcopy(base_data)
        rg = d["coup_ladders"][0]["rungs"][4]
        rg[2] = rg[2] + rg[3]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C23_receipt_coupled_rung_corrupted", c23)

    # 24. Theorem 1(ii) B_crit_lo_dy inflated above pure-Fraction SOS threshold:
    def c24():
        d = copy.deepcopy(base_data)
        d["rows"][4]["B_crit_lo_dy"] = [0, 1, -1]  # 0.50 != ~0.373
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C24_bcrit_inflated_above_fraction_sos", c24)

    # 25. Theorem 2 newly rescued row 0.8300 (idx 7) ALL-15 kappa_15 reaching 1:
    def c25():
        d = copy.deepcopy(base_data)
        d["rows"][7]["all15_kappa_hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C25_rescued_0p8300_all15_kappa_ge_1", c25)

    # 26. Theorem 2 row 0.8400 (idx 8) mu_{5,eff} boost falling below 100x H8FIN:
    def c26():
        d = copy.deepcopy(base_data)
        d["rows"][8]["all15_mu5_lo_dy"] = [0, 1, -1]  # 0.50 < 100 * 0.01518 = 1.518
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C26_0p8400_mu5_boost_below_100x_h8fin", c26)

    # 27. Theorem 2 row 0.8000 (idx 4) ALL-15 E_max failing to improve on landed H8FIN:
    def c27():
        d = copy.deepcopy(base_data)
        d["rows"][4]["all15_emax_hi_dy"] = [0, 1, -7]  # 1/128 = 0.0078125 > H8FIN E_max (~0.00438)
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C27_0p8000_all15_emax_worse_than_h8fin", c27)

    # 28. Theorem 3 wrong sign on G_5(0) (-sqrt(3*pi)/8 instead of +sqrt(3*pi)/8) rejected:
    def c28():
        d = copy.deepcopy(base_data)
        g5 = d["rows"][12]["G5_odd_0"]
        lo_s, lo_m, lo_e = g5["lo_dy"]
        hi_s, hi_m, hi_e = g5["hi_dy"]
        g5["lo_dy"] = [1 - hi_s, hi_m, hi_e]
        g5["hi_dy"] = [1 - lo_s, lo_m, lo_e]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C28_g5_odd_0_wrong_sign_rejected", c28)

    # 29. Theorem 3 L_rem_sq_hi_dy underestimated below sum_{m=0}^4 L_m^2:
    def c29():
        d = copy.deepcopy(base_data)
        d["rows"][12]["L_rem_sq_hi_dy"] = [0, 1, -4]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C29_L_rem_sq_underestimated_rejected", c29)

    # 30. Theorem 5 Fubini (A, B) Tilt 1 tail tampered below pure-Fraction tail:
    def c30():
        d = copy.deepcopy(base_data)
        d["rows"][0]["tail_ab_t1_hi_dy"] = [0, 1, -8]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C30_fubini_tail_ab_t1_tamper_rejected", c30)

    # 31. Theorem 4 sig_j6 inflated to breach BufferedCubicRadius piece cap pi/4 - t_a^2 on 0.8860:
    def c31():
        d = copy.deepcopy(base_data)
        d["rows"][20]["sig_j6"] = 90000  # (1.1 * 0.09)^2 = 0.009801 > 0.005727 = pi/4 - 0.882990^2
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C31_junta_sig_j_exceeds_buffered_cubic_cap", c31)

    # 32. Theorem 4 14-remote-sector gain inflated to breach 7/20 = 0.35 C_cert_star share on 0.8500:
    def c32():
        d = copy.deepcopy(base_data)
        d["rows"][12]["junta_pts"][0]["gain14_hi_dy"] = [0, 1, -10]  # ~976 ppm > 0.35 * 1254 ppm
        d["rows"][12]["junta_pts"][0]["gain15_hi_dy"] = [0, 1, -9]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C32_junta_14sector_ccert_share_ge_0p35", c32)

    # 33. Theorem 4 full 15-sector gain inflated to breach G80LC C_cert_star on 0.8860:
    def c33():
        d = copy.deepcopy(base_data)
        d["rows"][20]["junta_pts"][2]["gain15_hi_dy"] = [0, 1, -12]  # ~244 ppm > 115 ppm margin
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C33_junta_15sector_payoff_exceeds_ccert_star", c33)

    # 34. Theorem 5 large-s 17-sector exterior cutoff s_ext17_t1_hi_dy >= 10:
    def c34():
        d = copy.deepcopy(base_data)
        d["rows"][8]["s_ext17_t1_hi_dy"] = [0, 10, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C34_s_ext17_exceeds_cap_10", c34)

    # 35. Theorem 5(v) R^3 shifted-core slice delta_ab_hi exceeding 0.5 * mug_T1:
    def c35():
        d = copy.deepcopy(base_data)
        d["shifted_ab_slices"][1]["delta_ab_hi_dy"] = [0, 1, -2]  # 0.25 > 0.5 * 0.3484 = 0.1742
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C35_shifted_slice_delta_ab_exceeds_half_mug", c35)

    # 36. Theorem 5(v) R^3 shifted-core slice mu5_eps_lo dropping to <= 1:
    def c36():
        d = copy.deepcopy(base_data)
        d["shifted_ab_slices"][10]["mu5_eps_lo_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C36_shifted_slice_mu5_eps_le_1", c36)

    # 37. Spaced extra tuple in C++ get_inf_ladders() rejected by strict source bank parser:
    bad_cpp_37 = base_cpp.replace("{0,1,0,1}", "{0, 1, 2, 1}, {0,1,0,1}", 1)
    V.check(bad_cpp_37 != base_cpp, "precondition C37 failed")

    def c37():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_37.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_37, repo_root, base_size)
    expect_failure("C37_cpp_bank_spaced_extra_tuple_rejected", c37)

    # 38. Unparsed comment token in C++ get_coup_ladders() rejected by strict source bank parser:
    bad_cpp_38 = base_cpp.replace("get_coup_ladders() {\n  return {", "get_coup_ladders() {\n  return { /*extra*/ ", 1)
    V.check(bad_cpp_38 != base_cpp, "precondition C38 failed")

    def c38():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_38.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_38, repo_root, base_size)
    expect_failure("C38_cpp_bank_unparsed_token_rejected", c38)

    # 39. Leading-zero C++ octal literal (010000 = 4096 != 10000) rejected by canonical integer regex:
    bad_cpp_39 = base_cpp.replace("{1,40,1641,10000}", "{1,40,1641,010000}", 1)
    V.check(bad_cpp_39 != base_cpp, "precondition C39 failed")

    def c39():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_39.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_39, repo_root, base_size)
    expect_failure("C39_cpp_bank_octal_leading_zero_rejected", c39)

    # 40. Replay comparator rejects tampered shifted_ab_slices and out-of-range --single-idx 21:
    def c40a():
        d = copy.deepcopy(base_data)
        d["shifted_ab_slices"][0]["delta_ab_hi_dy"] = [0, 1, -20]
        V.compare_receipts_exact(base_data, d)
    expect_failure("C40a_replay_comparator_slice_tamper_rejected", c40a)
    expect_failure(
        "C40b_single_idx_oob_21_rejected",
        lambda: V.replay_cpp_binary(cpp_path, 1, 21, base_data),
    )

    # 41. Theorem 5(v) shifted-core slice all-tau pure-SOS eigenvalue min_lam18_hi > 1 rejected:
    def c41():
        d = copy.deepcopy(base_data)
        d["shifted_ab_slices"][1]["min_lam18_hi_dy"] = [0, 9, -3]  # 9/8 = 1.125 > 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C41_shifted_slice_all_tau_lam18_gt_1_rejected", c41)

    # 42. Theorem 5(v) shifted-core slice A_sh outside verified coupled A-levels rejected:
    def c42():
        d = copy.deepcopy(base_data)
        d["shifted_ab_slices"][1]["A_sh"] = [13, 10]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C42_shifted_slice_unverified_A_sh_rejected", c42)

    # 43. C++ FE_UPWARD scalar-rounded singleton midpoint I(0.5 * (r0 + r1)) rejected by source audit:
    bad_cpp_43 = base_cpp.replace("I(0.5) * (I(r0) + I(r1))", "I(0.5 * (r0 + r1))", 1)
    V.check(bad_cpp_43 != base_cpp, "precondition C43 failed")

    def c43():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_43.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_43, repo_root, base_size)
    expect_failure("C43_cpp_scalar_midpoint_singleton_rejected", c43)

    # 44. Pure-Fraction IEEE-754 FE_UPWARD GL2 panel check rejects upward-rounded singleton midpoint (HR=up(9/90), ir=5):
    expect_failure(
        "C44_gl2_upward_singleton_midpoint_excludes_exact_node",
        lambda: V.verify_gl2_panel_enclosure_pure_fraction(use_interval_midpoint=False),
    )

    # 45. Supercritical shifted-core slice placed above B_crit_lo but below (50/141)*(l + 2*beta) upper bound rejected:
    def c45():
        d = copy.deepcopy(base_data)
        # On 0.8860, s = 1/4 (-b_B*s = +0.02956725), rB = 405/1000 gives |-b_B*s + r_B| = 0.434567 > B_crit_lo (0.43384)
        # but < (50/141)*(l + 2*beta) (0.44777), failing the true upper-bound crossing check:
        d["shifted_ab_slices"][10]["rB"] = [[405, 1000], [0, 1]]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C45_shifted_slice_below_bcrit_upper_bound_rejected", c45)

    print("[test_controls.py] ALL 45/45 NEGATIVE & CORRUPTION CONTROLS PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
