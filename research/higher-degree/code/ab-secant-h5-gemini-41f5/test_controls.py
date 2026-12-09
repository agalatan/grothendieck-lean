#!/usr/bin/env python3
"""Agent-ID: gemini-41f5. Refs #624, #453.

Comprehensive negative-control and receipt-corruption test suite for the H5 (A, B)
Gaussian secant certifier (`certify_ab_secant.cpp`) and exact rational verifier (`verify.py`).

Design invariants:
  - Runs identically under `python3 -IB test_controls.py` and `python3 -IB -O test_controls.py`
    (AST-audited: zero `assert` statements, zero IEEE-754 floating-point literals/calls,
    zero `Decimal` imports/calls).
  - Tests 8 live C++17 compiler/certifier rejection controls (covering every false target in
    `P2-ab-secant-margin.md` §5 across Case I, Case II, and intermediate tilt `(2/5, 1/4)`,
    compile-time `-DNDEBUG` rejection, and `nm -u` zero-`libm` binary symbol verification).
  - Tests 23 exact rational verifier (`verify.py`) corruption, SHA-256 binding, AST/C++ hygiene,
    and live master `G80LC`/`G80H67`/`SH8G` + DSGN provenance controls (`31` controls total).
"""

import copy
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from typing import Any, Callable

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import verify  # noqa: E402


class ControlFailure(Exception):
    """Raised if any negative or corruption control fails to behave as required."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise ControlFailure(msg)


def expect_verify_error(fn: Callable[[], Any], label: str, substr: str = "") -> None:
    try:
        fn()
    except verify.VerificationError as exc:
        if substr and substr not in str(exc):
            raise ControlFailure(f"[{label}] Raised VerificationError, but {substr!r} not in {str(exc)!r}") from exc
        print(f"  [PASS] {label}: rejected ({exc})")
        return
    raise ControlFailure(f"[{label}] FAILED TO REJECT corrupted input!")


def run_cpp_live_controls(cpp_path: Path, threads: int = 4) -> int:
    count = 0
    cxx = shutil.which("g++") or shutil.which("clang++") or shutil.which("c++")
    check(cxx is not None, "No C++17 compiler found on PATH")

    with tempfile.TemporaryDirectory() as td:
        tdir = Path(td)
        # C1: Compile-time -DNDEBUG rejection
        ndebug_bin = tdir / "bad_ndebug"
        proc_nd = subprocess.run(
            [cxx, "-O3", "-DNDEBUG", "-ffp-contract=off", "-frounding-math", "-std=c++17",
             "-pthread", str(cpp_path), "-o", str(ndebug_bin)],
            capture_output=True, text=True, check=False
        )
        check(proc_nd.returncode != 0, "C1 (-DNDEBUG compile): compiler unexpectedly succeeded")
        print("  [PASS] C1 (-DNDEBUG compile guard): rejected at compile time")
        count += 1

        # Compile clean certifier binary once for C2..C8 (also audits nm -u zero-libm symbols!):
        bin_path = tdir / "certify_ab_secant"
        verify.compile_certifier(cpp_path, bin_path)

        live_cases = [
            # C2: Case I row 0.74 false second-order mu = mu0 + 0.01 (P2 §5)
            ("C2 (Case I row 0.74 false mu = mu0 + 0.01)", {
                "id": "ctrl_074_mu0_plus",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/20",
                "l": "339059/500000", "beta": "23849/250000",
                "b_A": "-39377/1000000", "b_B": "-22177/1000000",
                "nu_lo": "52458662/10000000000", "nu_hi": "52458664/10000000000",
                "mu0_target": "2622/10000", "b_target": "0/1", "mu_glob_target": "2622/10000",
            }, "REJECTED_SECOND_ORDER"),
            # C3: Case I row 0.79 false second-order mu = mu0 + 0.01 (P2 §5)
            ("C3 (Case I row 0.79 false mu = mu0 + 0.01)", {
                "id": "ctrl_079_mu0_plus",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/20",
                "l": "150341/200000", "beta": "118641/1000000",
                "b_A": "-44931/1000000", "b_B": "-24757/1000000",
                "nu_lo": "77710643/10000000000", "nu_hi": "77710645/10000000000",
                "mu0_target": "3510/10000", "b_target": "0/1", "mu_glob_target": "3510/10000",
            }, "REJECTED_SECOND_ORDER"),
            # C4: Case I row 0.886 false second-order mu = mu0 + 0.01 (P2 §5)
            ("C4 (Case I row 0.886 false mu = mu0 + 0.01)", {
                "id": "ctrl_0886_mu0_plus",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/20",
                "l": "458587/500000", "beta": "172683/1000000",
                "b_A": "-28847/500000", "b_B": "-31607/1000000",
                "nu_lo": "149469585/10000000000", "nu_hi": "149469693/10000000000",
                "mu0_target": "4973/10000", "b_target": "0/1", "mu_glob_target": "4973/10000",
            }, "REJECTED_SECOND_ORDER"),
            # C5: Row 0.79 at tilt (2/5, 1/4) with false constant mu = 0.33 < mu0 = 0.350 (P2 §5)
            ("C5 (Row 0.79 tilt (2/5, 1/4) false mu = 0.33)", {
                "id": "ctrl_079_sB025",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "1/4",
                "l": "150341/200000", "beta": "118641/1000000",
                "b_A": "-44931/1000000", "b_B": "-24757/1000000",
                "nu_lo": "77710643/10000000000", "nu_hi": "77710645/10000000000",
                "mu0_target": "33/100", "b_target": "0/1", "mu_glob_target": "33/100",
            }, "REFUTED_FINITE_AMPLITUDE"),
            # C6: Case II row 0.79 at tilt (2/5, 3/10) false (T1) constant mu_glob = 0.29 < mu0 = 0.350 (P2 §5)
            ("C6 (Case II row 0.79 false T1 mu_glob = 0.29)", {
                "id": "ctrl_case2_079_T1",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/10",
                "l": "751694/1000000", "beta": "118645/1000000",
                "b_A": "-44919/1000000", "b_B": "-24762/1000000",
                "nu_lo": "77710643/10000000000", "nu_hi": "77710645/10000000000",
                "mu0_target": "29/100", "b_target": "0/1", "mu_glob_target": "29/100",
            }, "REFUTED_FINITE_AMPLITUDE"),
            # C7: Case II row 0.79 at tilt (2/5, 3/10) false (T2) slope b = 0.12 < 0.465 (P2 §5)
            ("C7 (Case II row 0.79 false T2 slope b = 0.12)", {
                "id": "ctrl_case2_079_T2",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/10",
                "l": "751694/1000000", "beta": "118645/1000000",
                "b_A": "-44919/1000000", "b_B": "-24762/1000000",
                "nu_lo": "77710643/10000000000", "nu_hi": "77710645/10000000000",
                "mu0_target": "3458/10000", "b_target": "3/25", "mu_glob_target": "1976/10000",
            }, "REFUTED_FINITE_AMPLITUDE"),
            # C8: Case II row 0.79 at tilt (2/5, 3/10) false (T0) mu0' = mu0 + 0.01 (P2 §5)
            ("C8 (Case II row 0.79 false T0 mu0 + 0.01)", {
                "id": "ctrl_case2_079_T0",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/10",
                "l": "751694/1000000", "beta": "118645/1000000",
                "b_A": "-44919/1000000", "b_B": "-24762/1000000",
                "nu_lo": "77710643/10000000000", "nu_hi": "77710645/10000000000",
                "mu0_target": "3608/10000", "b_target": "1/2", "mu_glob_target": "202/1000",
            }, "REJECTED_SECOND_ORDER"),
            # C9: Non-dyadic singleton nu = 6543/250000 upper-witness second-order rejection
            ("C9 (Non-dyadic singleton nu = 6543/250000 false mu0)", {
                "id": "ctrl_singleton_6543_250000",
                "eps1": "4/5", "eta": "341/2500", "sigma_A": "7/20", "sigma_B": "1/8",
                "l": "912859/1000000", "beta": "169137/1000000",
                "b_A": "-68403/1000000", "b_B": "-35557/1000000",
                "nu_lo": "6543/250000", "nu_hi": "6543/250000",
                "mu0_target": "47/100", "b_target": "0/1", "mu_glob_target": "47/100",
            }, "REJECTED_SECOND_ORDER"),
            # C10: Non-dyadic singleton nu = 19427661/2500000000 finite-amplitude point refutation
            ("C10 (Non-dyadic singleton nu = 19427661/2500000000 false T1)", {
                "id": "ctrl_singleton_079_T1",
                "eps1": "39/50", "eta": "779/10000", "sigma_A": "2/5", "sigma_B": "3/10",
                "l": "751694/1000000", "beta": "118645/1000000",
                "b_A": "-44919/1000000", "b_B": "-24762/1000000",
                "nu_lo": "19427661/2500000000", "nu_hi": "19427661/2500000000",
                "mu0_target": "29/100", "b_target": "0/1", "mu_glob_target": "29/100",
            }, "REFUTED_FINITE_AMPLITUDE"),
        ]

        for label, row_dict, expected_tag in live_cases:
            inp_file = tdir / f"{row_dict['id']}.json"
            inp_file.write_text(json.dumps({"suite_id": row_dict["id"], "rows": [row_dict]}), encoding="utf-8")
            p_raw = subprocess.run(
                [str(bin_path), "--input", str(inp_file), "--cpp-source", str(cpp_path), "--threads", str(threads)],
                capture_output=True, text=True, check=False
            )
            check(p_raw.returncode == 2,
                  f"{label}: expected exit code 2 without --expect-reject, got {p_raw.returncode}")
            check("CERTIFIER_REJECT" in p_raw.stdout and expected_tag in p_raw.stdout,
                  f"{label}: expected {expected_tag!r} in stdout, got {p_raw.stdout!r}")
            p_exp = subprocess.run(
                [str(bin_path), "--input", str(inp_file), "--cpp-source", str(cpp_path),
                 "--threads", str(threads), "--expect-reject"],
                capture_output=True, text=True, check=False
            )
            check(p_exp.returncode == 0, f"{label}: expected exit code 0 with --expect-reject")
            print(f"  [PASS] {label}: {p_raw.stdout.strip()}")
            count += 1

    return count


def run_verifier_corruption_controls(base_cert_path: Path, cpp_path: Path, repo_code_dir: Path) -> int:
    base_cert = json.loads(base_cert_path.read_text(encoding="utf-8"),
                           parse_float=verify._forbid_unquoted_decimal)
    base_inp_path = base_cert_path.with_name("rows_" + base_cert_path.name[len("result_"):])
    verify.verify_certificate_file(base_cert_path, base_inp_path, cpp_path, repo_code_dir)
    count = 0

    with tempfile.TemporaryDirectory() as td:
        tdir = Path(td)

        # V1: Unquoted JSON non-integer token in certificate file
        bad_tok_path = tdir / "bad_tok.json"
        bad_tok_path.write_text('{"format":"ab-secant-h5-v1","leak":0.25}', encoding="utf-8")
        expect_verify_error(lambda: verify.verify_certificate_file(bad_tok_path),
                            "V1 (unquoted non-integer literal in JSON)", "Unquoted non-integer")
        count += 1

        # V2: Decimal string instead of hexfloat
        def v2() -> None:
            c = copy.deepcopy(base_cert)
            c["u_pot_cutoff"] = "3.0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v2, "V2 (decimal string instead of hexfloat)", "non-hexfloat")
        count += 1

        # V3: self_tests_passed = False
        def v3() -> None:
            c = copy.deepcopy(base_cert)
            c["self_tests_passed"] = False
            verify.verify_certificate_dict(c)
        expect_verify_error(v3, "V3 (self_tests_passed=False)", "self_tests_passed")
        count += 1

        # V4: Part A 1 - a_A <= 0
        def v4() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v4"
            c["rows"][0]["b_A"] = "-11/10"
            verify.verify_certificate_dict(c)
        expect_verify_error(v4, "V4 (Part A 1 - a_A <= 0)", "1 - a_A")
        count += 1

        # V5: Part A 3*a_A - 5*|a_B| <= 0
        def v5() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v5"
            c["rows"][0]["b_B"] = "-40000/1000000"
            verify.verify_certificate_dict(c)
        expect_verify_error(v5, "V5 (Part A 3*a_A - 5*|a_B| <= 0)", "3*a_A")
        count += 1

        # V6: Part A sextic numerator N_6 failure
        def v6() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v6"
            c["rows"][0]["beta"] = "18000/1000000"
            verify.verify_certificate_dict(c)
        expect_verify_error(v6, "V6 (Part A sextic numerator N_6)", "N_6")
        count += 1

        # V7: Part A amplitude exterior failure
        def v7() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v7"
            c["amp_exterior_radius"] = "0x1p+1"
            verify.verify_certificate_dict(c)
        expect_verify_error(v7, "V7 (Part A amplitude exterior violation)", "Amplitude exterior")
        count += 1

        # V8: Part A large-shift exterior violation (psi(10) < s_tail)
        def v8() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v8"
            c["rows"][0]["nu_lo"] = "1/1000000"
            c["rows"][0]["nu_hi"] = "2/1000000"
            c["rows"][0]["l"] = "300000/1000000"
            c["rows"][0]["beta"] = "50000/1000000"
            verify.verify_certificate_dict(c)
        expect_verify_error(v8, "V8 (Part A large-shift psi(10) < 24)", "psi(10)")
        count += 1

        # V9: Gap in nu_subcerts covering [nu_lo, nu_hi]
        def v9() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["nu_a"] = "0x1p+0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v9, "V9 (nu_subcerts fails to cover [nu_lo, nu_hi])", "nu_subcerts")
        count += 1

        # V10: Contiguity gap in Part C ori_slabs
        def v10() -> None:
            c = copy.deepcopy(base_cert)
            del c["rows"][0]["nu_subcerts"][0]["ori_slabs"][1]
            verify.verify_certificate_dict(c)
        expect_verify_error(v10, "V10 (Gap in Part C ori_slabs)", "Gap in ori_slabs")
        count += 1

        # V11: Sylvester PSD violation in Part C ori_slabs
        def v11() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["ori_slabs"][0][2][1] = "0x1.8p+0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v11, "V11 (Part C ori_slab Sylvester PSD failure)", "Sylvester PSD")
        count += 1

        # V12: s0 > s0_valid_lo violation in Part C ori_slabs
        def v12() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["ori_slabs"][0][6] = "0x1p+0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v12, "V12 (Part C s0 > s0_valid_lo)", "s0_valid_lo")
        count += 1

        # V13: Sylvester PSD failure in Part B pot_slabs
        def v13() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["pot_slabs"][0][2][5] = "0x1.8p+0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v13, "V13 (Part B pot_slab Sylvester PSD failure)", "Sylvester PSD")
        count += 1

        # V14: Part D innermost cube [-r0, r0]^4 exceeds origin ball s0_min
        def v14() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["ray_slabs"][0][4][0] = "0x1p-2"
            verify.verify_certificate_dict(c)
        expect_verify_error(v14, "V14 (Part D 2*r0 > s0_min handoff failure)", "exceeds origin ball")
        count += 1

        # V15: Part D ray-convexity quadratic discriminant failure
        def v15() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["ray_slabs"][0][2] = [1, 2048]
            c["rows"][0]["nu_subcerts"][0]["ray_slabs"][0][3] = [17, 16]
            verify.verify_certificate_dict(c)
        expect_verify_error(v15, "V15 (Part D ray-convexity discriminant failure)", "discriminant")
        count += 1

        # V16: Part D shell step ratio r_{m+1} > rho * r_m
        def v16() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["ray_slabs"][0][4][1] = "0x1p-1"
            verify.verify_certificate_dict(c)
        expect_verify_error(v16, "V16 (Part D shell step ratio > rho)", "step ratio")
        count += 1

        # V17: Part E non-negative worst_margin
        def v17() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["nu_subcerts"][0]["bulk_slabs"][0][8] = "0x0p+0"
            verify.verify_certificate_dict(c)
        expect_verify_error(v17, "V17 (Part E worst_margin == 0 rejected)", "worst_margin")
        count += 1

        # V18: DSGN (T*nu) provenance check catches nu_hi below eta * a_{j+1} * sqrt(3) / 8
        def v18() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "tnu_0.74"
            c["rows"][0]["nu_hi"] = "113001/10000000"
            c["rows"][0]["nu_subcerts"][-1]["nu_b"] = "0x1p-6"
            verify.verify_certificate_dict(c, None, repo_code_dir)
        expect_verify_error(v18, "V18 (DSGN T*nu exact 64*nu_hi^2 >= 3*eta^2*a_{j+1}^2)", "64*nu_hi^2")
        count += 1

        # V19: C++ hygiene check catches forbidden libm transcendental in source
        bad_cpp = tdir / "bad_certifier.cpp"
        bad_cpp.write_text(cpp_path.read_text(encoding="utf-8") + "\ndouble bad_fn(double x) { return exp(x); }\n",
                           encoding="utf-8")
        expect_verify_error(lambda: verify.verify_cpp_source_hygiene(bad_cpp),
                            "V19 (C++ source hygiene catches exp call)", "Forbidden libm")
        count += 1

        # V20: Live G80LC/SH8G provenance check catches modified rational row parameter
        def v20() -> None:
            g80_cert = json.loads((HERE / "result_g80_35125_01.json").read_text(encoding="utf-8"),
                                  parse_float=verify._forbid_unquoted_decimal)
            g80_cert["rows"][0]["l"] = "591928/1000000"
            verify.verify_certificate_dict(g80_cert, None, repo_code_dir)
        expect_verify_error(v20, "V20 (Live master G80LC/SH8G exact provenance check)",
                            "g80 row parameter mismatch")
        count += 1

        # V21: Cryptographic SHA-256 receipt mismatch rejected
        def v21() -> None:
            c = copy.deepcopy(base_cert)
            verify.verify_certificate_dict(c, None, None, expected_cpp_sha="0" * 64)
        expect_verify_error(v21, "V21 (Cryptographic cpp_sha256 binding check)", "cpp_sha256 mismatch")
        count += 1

        # V22: C++ hygiene check rejects #include <cmath>
        bad_cmath = tdir / "bad_cmath.cpp"
        bad_cmath.write_text("#include <cmath>\n" + cpp_path.read_text(encoding="utf-8"), encoding="utf-8")
        expect_verify_error(lambda: verify.verify_cpp_source_hygiene(bad_cmath),
                            "V22 (C++ source hygiene rejects #include <cmath>)", "<cmath>")
        count += 1

        # V23: Python AST audit rejects assert and floating-point literal
        bad_py_assert = tdir / "bad_assert.py"
        bad_py_assert.write_text("x = 1\n" + "ass" + "ert x == 1\n", encoding="utf-8")
        expect_verify_error(lambda: verify.audit_python_ast(bad_py_assert),
                            "V23 (Python AST hygiene rejects assert statement)", "Forbidden assert")
        count += 1

        # V24: b_target == 0 requires mu0_target == mu_glob_target
        def v24() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v24"
            c["rows"][0]["b_target"] = "0/1"
            c["rows"][0]["mu_glob_target"] = "1/5"
            verify.verify_certificate_dict(c)
        expect_verify_error(v24, "V24 (b_target == 0 requires mu0_target == mu_glob_target)",
                            "b_target == 0 requires")
        count += 1

        # V25: ori_slab s0_valid_lo^2 <= 2 * c1(nu_hi)^2 across [nu_lo, nu_hi]
        def v25() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v25"
            c["rows"][0]["nu_subcerts"][0]["ori_slabs"][0][5] = "0x1p-1"
            verify.verify_certificate_dict(c)
        expect_verify_error(v25, "V25 (Part C s0_valid_lo^2 <= 2*c1(nu_hi)^2 check)",
                            "sqrt(2)*c1(nu_hi)")
        count += 1

        # V26: ori_slab Theorem 1(1) mu0_lo Sylvester PSD check
        def v26() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v26"
            c["rows"][0]["mu0_enclosure"] = ["0x1.02p-2", "0x1.03p-2"]
            verify.verify_certificate_dict(c)
        expect_verify_error(v26, "V26 (Theorem 1(1) ori_slab mu0_lo PSD check)",
                            "mu0_lo check")
        count += 1

        # V27: pot_slab Theorem 1(1) mu0_lo Sylvester PSD check (passing mu0_target, failing mu0_lo)
        def v27() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v27"
            c["rows"][0]["nu_subcerts"][0]["pot_slabs"][0][2] = [
                "0x0p+0", "0x1.bfep-1", "-0x3.d70a3d70a3d72p-6", "-0x3.d70a3d70a3d70p-6", "0x0p+0", "0x1p-10"
            ]
            verify.verify_certificate_dict(c)
        expect_verify_error(v27, "V27 (Theorem 1(1) pot_slab mu0_lo PSD check)",
                            "P_re mu0_lo")
        count += 1

        # V28: Large-shift tail Theorem 1(1) lmin(C) - P_tail > mu0_lo check
        def v28() -> None:
            c = copy.deepcopy(base_cert)
            c["rows"][0]["id"] = "custom_v28"
            c["rows"][0]["mu0_enclosure"] = ["0x1.18p+0", "0x1.20p+0"]
            verify.verify_certificate_dict(c)
        expect_verify_error(v28, "V28 (Theorem 1(1) large-shift tail mu0_lo check)",
                            "Large-shift exterior fails Theorem 1(1) mu0_lo")
        count += 1

        # V29: Part C mu0_target - b_target * s0 >= mu_glob_target check
        def v29() -> None:
            c = json.loads((HERE / "result_g80_4015_01.json").read_text(encoding="utf-8"),
                           parse_float=verify._forbid_unquoted_decimal)
            c["rows"][0]["id"] = "custom_v29"
            c["rows"][0]["mu_glob_target"] = "15299/200000"
            verify.verify_certificate_dict(c)
        expect_verify_error(v29, "V29 (Part C mu0_target - b_target * s0 >= mu_glob_target)",
                            "mu0_target - b_target * s0 < mu_glob_target")
        count += 1

    return count


def main() -> int:
    verify.audit_python_ast(Path(__file__).resolve())
    verify.audit_python_ast(HERE / "verify.py")

    cpp_path = HERE / "certify_ab_secant.cpp"
    repo_code_dir = HERE.parent
    certs = sorted(HERE.glob("result_*.json"))
    check(len(certs) >= 1, f"No result_*.json found in {HERE}; generate certificates before running controls")

    print("=== Part 1: Verifier Corruption, SHA-256, AST & Live Provenance Controls ===")
    n_ver = run_verifier_corruption_controls(certs[0], cpp_path, repo_code_dir)

    print("\n=== Part 2: Live C++17 Certifier Rejection & nm -u Controls (ATK P2 §5) ===")
    n_cpp = run_cpp_live_controls(cpp_path, threads=4)

    total = n_ver + n_cpp
    print(f"\nALL {total} NEGATIVE & CORRUPTION CONTROLS PASSED ({n_ver} verifier + {n_cpp} live C++).")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (ControlFailure, verify.VerificationError) as exc:
        print(f"CONTROL SUITE FAILED: {exc}", file=sys.stderr)
        raise SystemExit(1)
