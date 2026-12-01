#!/usr/bin/env python3
"""Live negative and corruption control suite for verify.py (Refs #922, #453).

Agent-ID: gemini-41f5
Python 3 standard library only; executes identically under `python3 -IB` and `python3 -IB -O`.
AST-audited: zero floating-point literals/calls, zero Decimal usage, zero assert statements.
"""

import copy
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
    cpp_path = HERE / "certify_h8.cpp"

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
    print("[test_controls.py] Baseline verification passed; running 24 negative/corruption controls...")

    # 1. AST assert statement injection:
    expect_failure(
        "C01_ast_assert_forbidden",
        lambda: V.audit_python_source("def f(x):\n    ass" + "ert x > 0\n", "mock_assert.py"),
    )

    # 2. AST floating-point literal injection (constructed as string so this file stays 100% zero-float!):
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

    # 6. Receipt SHA-256 tamper:
    def c06():
        d = copy.deepcopy(base_data)
        s = d["meta"]["source_sha256"]
        d["meta"]["source_sha256"] = ("0" if s[0] != "0" else "1") + s[1:]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C06_source_sha256_tamper", c06)

    # 7. Receipt 300 KB size cap exceeded:
    expect_failure(
        "C07_receipt_size_cap_300kb",
        lambda: V.run_all_checks(base_data, base_cpp, repo_root, 300_000),
    )

    # 8. Lean C6 constant mismatch against Grothe/Lower/Moment.lean:
    def c08():
        d = copy.deepcopy(base_data)
        d["meta"]["witness"]["C6_lean"] = [4045312, 100000]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C08_lean_C6_mismatch", c08)

    # 9. Sharp radius violation (sqrt_pi_div_two_iv.hi >= 886227/10^6):
    def c09():
        d = copy.deepcopy(base_data)
        d["meta"]["sqrt_pi_div_two_iv"]["hi_dy"] = [0, 1, 0]  # 1 >= 0.886227
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C09_sharp_radius_violated", c09)

    # 10. Inverted dyadic interval (lo > hi):
    def c10():
        d = copy.deepcopy(base_data)
        cc = d["g80_rows"][15]["C_cert"]
        cc["lo_dy"], cc["hi_dy"] = cc["hi_dy"], cc["lo_dy"]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C10_inverted_dyadic_interval", c10)

    # 11. False target tau = 71269/100000 (below g80 peak 0.7126981):
    def c11():
        d = copy.deepcopy(base_data)
        d["meta"]["witness"]["tau"] = [71269, 100000]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C11_tightened_tau_exceeds_g80_peak", c11)

    # 12. Piece contiguity gap on P15:
    def c12():
        d = copy.deepcopy(base_data)
        d["g80_pieces"][14]["a_1e6"] += 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C12_piece_contiguity_gap", c12)

    # 13. Missing required break point 0.600 (600000):
    def c13():
        d = copy.deepcopy(base_data)
        d["g80_pieces"][1]["b_1e6"] = 601000
        d["g80_pieces"][2]["a_1e6"] = 601000
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C13_missing_break_600000", c13)

    # 14. C_cert.hi shaved below 4-atom primal lower-bound witness C_lb:
    def c14():
        d = copy.deepcopy(base_data)
        cc = d["g80_rows"][7]["C_cert"]
        cc["hi_dy"] = cc["lo_dy"]
        # Shave lo_dy & hi_dy below C_lb by shifting hi_dy down while keeping lo_dy <= hi_dy:
        cc["lo_dy"] = [0, 1, 0]
        cc["hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C14_C_cert_below_4atom_primal_witness", c14)

    # 15. Binding-box PolyMaj chord-curvature violation (shaving a0 on corner 0, m_idx 0):
    def c15():
        d = copy.deepcopy(base_data)
        a0_dy = d["g80_rows"][15]["binding_box"]["corners_pm"][0][0][0]
        # Subtract 2^{-16} from a0 by setting a0 = 0:
        a0_dy[0], a0_dy[1], a0_dy[2] = 0, 0, 0
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C15_binding_box_polymaj_chord_violation", c15)

    # 16. Binding-box PolyMaj negative a6 violation:
    def c16():
        d = copy.deepcopy(base_data)
        a6_dy = d["g80_rows"][15]["binding_box"]["corners_pm"][0][0][4]
        a6_dy[0], a6_dy[1], a6_dy[2] = 1, 1, -20  # -2^{-20} < 0
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C16_binding_box_polymaj_negative_a6", c16)

    # 17. Dropping quintic k-defender c11 on row 0.8000 (Z_ret replaced by plain Z0 > 1):
    def c17():
        d = copy.deepcopy(base_data)
        pc = d["g80_rows"][7]["pure_cost"]
        pc["Z_ret"] = copy.deepcopy(pc["Z0"])
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C17_dropping_quintic_k_defender_Zret_gt_1_on_0p8000", c17)

    # 18. Coupled 6-mode even-z1 quintic pure-cost ratio reaching 1 (or local9 >= 1 on 0.8000):
    def c18():
        d = copy.deepcopy(base_data)
        d["g80_rows"][0]["pure_cost"]["even6_acoup_hi_dy"] = [0, 1, 0]  # 1 >= 17/20
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C18_even6_acoup_reaches_one", c18)

    # 18b. Coupled 9-mode local Hessian reaching 1 on upper row 0.8000:
    def c18b():
        d = copy.deepcopy(base_data)
        d["g80_rows"][7]["pure_cost"]["local9_hi_dy"] = [0, 1, 0]  # 1 >= 1
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C18b_local9_reaches_one_on_0p8000", c18b)

    # 19. A_coup * odd6 / p2 reaching 1 (killing effective quintic curvature mu5_eff):
    def c19():
        d = copy.deepcopy(base_data)
        d["g80_rows"][1]["pure_cost"]["Acoup_times_odd6_hi_dy"] = [0, 1, 0]
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C19_Acoup_times_odd6_reaches_one", c19)

    # 20. False claim that naive room-funded fundFull holds on peak piece P20:
    def c20():
        d = copy.deepcopy(base_data)
        d["g80_pieces"][19]["fund_full_violated"] = False
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C20_naive_fundFull_false_claim_on_P20", c20)

    # 21. Dropping D_{3,h}^univ on g83_0.85 at c -> 0+ (plain_e21 > 0.35):
    def c21():
        d = copy.deepcopy(base_data)
        rd = d["stage0_samples"][7]["radon_c0"]
        rd["ret_sup_all_dim"] = copy.deepcopy(rd["plain_e21"])
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C21_dropping_D3h_univ_on_g83_c0_exceeds_0p35", c21)

    # 22. Positive M1 share injected on g80_0.85 second-order 5-shell Stage-0 grid point:
    def c22():
        d = copy.deepcopy(base_data)
        pt = d["stage0_samples"][1]["finite_gate"]["pts"][2]
        pt["M1"] = {"lo_dy": [0, 1, -12], "hi_dy": [0, 1, -10]}
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C22_g80_finite_gate_M1_positive", c22)

    # 23. Second-order 5-shell Stage-0 M1 share >= 7/20 injected on g83_0.85:
    def c23():
        d = copy.deepcopy(base_data)
        pt = d["stage0_samples"][7]["finite_gate"]["pts"][2]
        pt["M1"] = {"lo_dy": [0, 3, -3], "hi_dy": [0, 3, -3]}  # 3/8 = 0.375 > 7/20
        V.run_all_checks(d, base_cpp, repo_root, base_size)
    expect_failure("C23_g83_finite_gate_M1_exceeds_7_20", c23)

    print("[test_controls.py] ALL 24 NEGATIVE AND CORRUPTION CONTROLS REJECTED AS EXPECTED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
