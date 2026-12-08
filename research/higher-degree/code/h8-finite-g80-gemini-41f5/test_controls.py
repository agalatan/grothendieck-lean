#!/usr/bin/env python3
"""Live negative and corruption control suite (37/37 controls) for verify.py
on g80 finite-amplitude H8 closure (Refs #453, #627).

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
    cpp_path = HERE / "certify_h8_finite.cpp"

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
    print("[test_controls.py] Baseline verification passed; running 37 negative/corruption controls...")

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
    expect_failure(
        "C07_cpp_missing_ndebug_guard",
        lambda: V.audit_cpp_source(base_cpp.replace("#ifdef NDEBUG", "// stripped")),
    )

    # 8. C++ missing FE_UPWARD enforcement:
    expect_failure(
        "C08_cpp_missing_fe_upward",
        lambda: V.audit_cpp_source(base_cpp.replace("FE_UPWARD", "FE_TONEAREST")),
    )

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

    # 13. Row ints tampered (breaks live G80LC / SH8G binding):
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

    # 15. Over-stepped A=inf Sturm rung U_cap + 1/50 at beta = 21/20, alpha = 1/8:
    def c15():
        check_ok = V.verify_inf_rung_sturm(F(21, 20), F(1, 8), F(1357, 2500) + F(1, 50))
        V.check(check_ok, "Sturm rejected over-stepped U_cap")
    expect_failure("C15_sturm_overstepped_inf_rung", c15)

    # 16. Over-stepped coupled Bernstein rung (alpha = 0) at A = 5/2, beta = 201/200, U = 11/50:
    def c16():
        ok, _ = V.verify_coupled_rung_bernstein(F(5, 2), F(201, 200), F(0), F(11, 50))
        V.check(ok, "Bernstein rejected over-stepped alpha=0 coupled rung")
    expect_failure("C16_bernstein_overstepped_coupled_alpha0", c16)

    # 17. Over-stepped coupled Bernstein rung (alpha = 1/4) at A = 5/2, beta = 201/200, U = 1/2:
    def c17():
        ok, _ = V.verify_coupled_rung_bernstein(F(5, 2), F(201, 200), F(1, 4), F(1, 2))
        V.check(ok, "Bernstein rejected over-stepped alpha=1/4 coupled rung")
    expect_failure("C17_bernstein_overstepped_coupled_pos_alpha", c17)

    # 18. Corrupted coupled ladder rung inside receipt:
    def c18():
        d = copy.deepcopy(base_data)
        rg = d["coup_ladders"][0]["rungs"][4]
        rg[2] = rg[2] + rg[3]  # U -> U + 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C18_receipt_coupled_rung_corrupted", c18)

    # 19. Dropping retained k-defenders on rescued row 0.8000 (Z_ret replaced by plain Z0 > 1):
    def c19():
        d = copy.deepcopy(base_data)
        d["rows"][4]["Z_ret"] = copy.deepcopy(d["rows"][4]["Z0"])
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C19_dropping_ret_defenders_on_0p8000", c19)

    # 20. Plain-2 kappa_hi reaching 1 on 0.8200:
    def c20():
        d = copy.deepcopy(base_data)
        d["rows"][6]["plain2_kappa_hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C20_plain2_kappa_ge_1_on_0p8200", c20)

    # 21. Theorem 2 Ret-9 kappa_hi reaching 1 on rescued row 0.8000:
    def c21():
        d = copy.deepcopy(base_data)
        d["rows"][4]["ret9_kappa_hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C21_ret9_kappa_ge_1_on_0p8000", c21)

    # 22. Theorem 2 Ret-3 nonzero E_max on 0.8100:
    def c22():
        d = copy.deepcopy(base_data)
        d["rows"][5]["ret3_emax_hi_dy"] = [0, 1, -20]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C22_ret3_nonzero_emax_on_0p8100", c22)

    # 23. Lower-row 0.7900 E_max,9^ret exceeding SH8G P09 room:
    def c23():
        d = copy.deepcopy(base_data)
        d["rows"][3]["ret9_emax_hi_dy"] = [0, 1, -9]  # 2^-9 ~ 0.001953 > P09 room (0.001658)
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C23_0p7900_ret9_emax_exceeds_room_budget", c23)

    # 24. Theorem 3 ALL-15-SECTOR kappa_15 reaching 1 on peak-entry row 0.8400:
    def c24():
        d = copy.deepcopy(base_data)
        d["rows"][8]["all15_kappa_hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C24_all15_kappa_ge_1_on_0p8400", c24)

    # 25. Theorem 3 ALL-15-SECTOR non-positive mu_{5,eff} on peak row 0.8500:
    def c25():
        d = copy.deepcopy(base_data)
        d["rows"][12]["all15_min_mu5_eff_lo_dy"] = [0, 0, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C25_all15_nonpositive_mu5_eff_on_0p8500", c25)

    # 26. Tampered r_* >= 9 Fubini analytical tail_9_hi_dy disagreeing with Fraction Fubini tail:
    def c26():
        d = copy.deepcopy(base_data)
        d["rows"][0]["tail_9_hi_dy"] = [0, 1, -2]  # 0.25 != exact Fubini tail
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C26_tampered_fubini_tail9_mismatch", c26)

    # 27. Duplicated Sturm A=inf ladder in receipt (diverges from compiled certify_h8_finite.cpp):
    def c27():
        d = copy.deepcopy(base_data)
        d["inf_ladders"][0] = copy.deepcopy(d["inf_ladders"][1])
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C27_inf_ladder_bank_duplicate_rejected", c27)

    # 28. Dropped Bernstein coupled rung in receipt (diverges from compiled certify_h8_finite.cpp):
    def c28():
        d = copy.deepcopy(base_data)
        d["coup_ladders"][0]["rungs"].pop()
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C28_coup_ladder_bank_rung_popped_rejected", c28)

    # 29. Tampered lower-row zero-cutoff ret9_s_zero_hi_dy rejected by full replay comparator:
    def c29():
        d = copy.deepcopy(base_data)
        d["rows"][0]["ret9_s_zero_hi_dy"] = [0, 1, -90]
        V.compare_receipts_exact(base_data, d)
    expect_failure("C29_replay_comparator_cutoff_tamper_rejected", c29)

    # 30. Tampered Z0 / odd-sector maximum rejected by full replay comparator:
    def c30():
        d = copy.deepcopy(base_data)
        d["rows"][8]["all15_max_A_odd6_hi_dy"] = [0, 1, -1]
        V.compare_receipts_exact(base_data, d)
    expect_failure("C30_replay_comparator_odd6_tamper_rejected", c30)

    # 31. Out-of-range --single-idx 21 rejected before C++ invocation:
    expect_failure(
        "C31_single_idx_oob_21_rejected",
        lambda: V.replay_cpp_binary(cpp_path, 1, 21, base_data),
    )

    # 32. Invalid negative --single-idx -2 rejected before C++ invocation:
    expect_failure(
        "C32_single_idx_neg2_rejected",
        lambda: V.replay_cpp_binary(cpp_path, 1, -2, base_data),
    )

    # 33. Uncertified ALL-15 row (< 0.8000) with nonzero placeholder dyadic rejected:
    def c33():
        d = copy.deepcopy(base_data)
        d["rows"][0]["all15_emax_hi_dy"] = [0, 1, -10]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C33_uncertified_all15_nonzero_placeholder_rejected", c33)

    # 34. Lower-row table formatter regression check (never prints numeric A15_E<= on < 0.8000,
    #     and rejects inconsistent all15_certified=True on < 0.8000):
    base_out = V.run_all_checks(base_data, base_cpp, repo_root, base_size)
    tbl_txt = V.format_markdown_tables(base_data, base_out["sh8g_rooms"])
    for uncert_tag in ("0.7400", "0.7600", "0.7800", "0.7900"):
        matched = [ln for ln in tbl_txt.splitlines() if ln.startswith(f"  {uncert_tag} ")]
        V.check(len(matched) == 1, f"missing lower-row profile line for {uncert_tag}")
        V.check(
            "A15_E=— (not certified)" in matched[0] and "A15_E<=" not in matched[0],
            f"regression: uncertified row {uncert_tag} printed false numeric A15_E bound",
        )
    for cert_tag in ("0.8000", "0.8100", "0.8200", "0.8300"):
        matched = [ln for ln in tbl_txt.splitlines() if ln.startswith(f"  {cert_tag} ")]
        V.check(len(matched) == 1 and "A15_E<=+0.00" in matched[0], f"missing certified A15_E on {cert_tag}")

    def c34():
        d = copy.deepcopy(base_data)
        d["rows"][0]["all15_certified"] = True
        V.format_markdown_tables(d, base_out["sh8g_rooms"])
    expect_failure("C34_lower_table_formatter_uncertified_all15_regression", c34)

    # 35. Spaced extra tuple in C++ get_inf_ladders() rejected by strict source bank parser:
    bad_cpp_35 = base_cpp.replace("{0,1,0,1}", "{0, 1, 2, 1}, {0,1,0,1}", 1)
    V.check(bad_cpp_35 != base_cpp, "failed to inject spaced tuple into C++ source")

    def c35():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_35.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_35, repo_root, base_size)
    expect_failure("C35_cpp_bank_spaced_extra_tuple_rejected", c35)

    # 36. Unparsed token/comment in C++ get_coup_ladders() rejected by strict source bank parser:
    bad_cpp_36 = base_cpp.replace("get_coup_ladders() {\n  return {", "get_coup_ladders() {\n  return { /*extra*/ ", 1)
    V.check(bad_cpp_36 != base_cpp, "failed to inject unparsed token into C++ source")

    def c36():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_36.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_36, repo_root, base_size)
    expect_failure("C36_cpp_bank_unparsed_token_rejected", c36)

    # 37. Leading-zero C++ octal literal (e.g. 010000 = 4096 != 10000) rejected by canonical integer regex:
    bad_cpp_37 = base_cpp.replace("{1,40,1641,10000}", "{1,40,1641,010000}", 1)
    V.check(bad_cpp_37 != base_cpp, "failed to inject octal leading-zero literal into C++ source")

    def c37():
        d = copy.deepcopy(base_data)
        d["meta"]["source_sha256"] = hashlib.sha256(bad_cpp_37.encode("utf-8")).hexdigest()
        V.run_all_checks(d, bad_cpp_37, repo_root, base_size)
    expect_failure("C37_cpp_bank_octal_leading_zero_rejected", c37)

    print("[test_controls.py] ALL 37/37 NEGATIVE & CORRUPTION CONTROLS PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
