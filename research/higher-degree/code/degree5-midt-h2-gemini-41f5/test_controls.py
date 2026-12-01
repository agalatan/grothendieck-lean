#!/usr/bin/env python3
"""Adversarial and negative control suite (37 controls) for Subtask 4 (MIDTH2).

Agent-ID: gemini-41f5 (Refs #628, #458, #453).

Run with:
    python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/test_controls.py

Strict discipline:
- Zero float literals, zero float/Decimal identifiers, zero assert statements.
- Tests both verify.py (31 controls) and certify_midt_h2.cpp (all 6 --falsify modes).
"""

from fractions import Fraction as F
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

CODE_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(CODE_DIR))
import verify  # noqa: E402


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise RuntimeError(f"CONTROL SUITE FAILURE: {msg}")


def expect_fail(fn, label: str) -> None:
    failed = False
    try:
        fn()
    except (ArithmeticError, ValueError, KeyError, RuntimeError):
        failed = True
    require(failed, f"control {label} unexpectedly passed!")


def copy_bundle(dst: Path) -> None:
    for name in (
        "certify_midt_h2.cpp",
        "cert_cpp_spec.json",
        "result_midt_h2.json",
        "cert_part_a.json",
        "cert_part_b.json",
        "cert_part_c.json",
        "cert_part_d.json",
        "cert_part_e.json",
    ):
        shutil.copy2(CODE_DIR / name, dst / name)


def edit_json(path: Path, mutator) -> None:
    data = json.loads(path.read_text(encoding="utf-8"))
    mutator(data)
    path.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")


def run_mutated(label: str, filename: str, mutator) -> None:
    with tempfile.TemporaryDirectory() as td:
        d = Path(td)
        copy_bundle(d)
        edit_json(d / filename, mutator)
        expect_fail(lambda: verify.verify_all(d, replay_cpp=False, quiet=True), label)


def main() -> int:
    passed = 0

    # C01-C03: AST hygiene checks on verify.py, test_controls.py, and synthetic violations
    verify.check_source_ast((CODE_DIR / "verify.py").read_text(encoding="utf-8"), "verify.py")
    expect_fail(lambda: verify.check_source_ast("x = 1" + ".5\n", "syn_float"), "C01_float_literal")
    passed += 1

    verify.check_source_ast(Path(__file__).read_text(encoding="utf-8"), "test_controls.py")
    expect_fail(lambda: verify.check_source_ast("assert True\n", "syn_assert"), "C02_assert_stmt")
    passed += 1

    expect_fail(lambda: verify.check_source_ast("x = Decimal('1')\n", "syn_dec"), "C03_decimal")
    expect_fail(lambda: verify.check_source_ast("from math import sqrt\n", "syn_msqrt"), "C03_math_sqrt")
    expect_fail(lambda: verify.check_source_ast("import numpy\n", "syn_np"), "C03_numpy")
    passed += 1

    # C04: Byte-identical stdout under -IB and -IB -O
    r1 = subprocess.run([sys.executable, "-IB", str(CODE_DIR / "verify.py")],
                        capture_output=True, text=True, check=False)
    r2 = subprocess.run([sys.executable, "-IB", "-O", str(CODE_DIR / "verify.py")],
                        capture_output=True, text=True, check=False)
    require(r1.returncode == 0 and r2.returncode == 0, "C04 verify.py exit code")
    require(r1.stdout == r2.stdout and len(r1.stdout) > 100, "C04 -IB vs -IB -O stdout parity")
    passed += 1

    # C05-C06: SHA-256 tamper detection on C++ receipt
    run_mutated("C05_cpp_sha", "result_midt_h2.json",
                lambda d: d.__setitem__("cpp_sha256", "0" * 64))
    passed += 1

    run_mutated("C06_spec_sha", "result_midt_h2.json",
                lambda d: d.__setitem__("spec_sha256", "f" * 64))
    passed += 1

    # C07-C16: Part (a) negative controls
    run_mutated("C07_pa_eta", "cert_part_a.json", lambda d: d.__setitem__("eta", "342/2500"))
    passed += 1

    run_mutated("C08_pa_t_gap", "cert_part_a.json",
                lambda d: d["t_slabs"][1].__setitem__("t_lo", "401/1000"))
    passed += 1

    run_mutated("C09_pa_chi_gap", "cert_part_a.json",
                lambda d: d["chi_slabs"][2].__setitem__("chi_lo", "16/100"))
    passed += 1

    run_mutated("C10_pa_chi_trunc", "cert_part_a.json",
                lambda d: d["chi_slabs"][-1].__setitem__("chi_hi", "59"))
    passed += 1

    run_mutated("C11_pa_xs_small", "cert_part_a.json",
                lambda d: d["chi_slabs"][1]["witness"].__setitem__("xs", "1/10"))
    passed += 1

    run_mutated("C12_pa_psd_fail", "cert_part_a.json",
                lambda d: d["chi_slabs"][0]["witness"].__setitem__("m01", "1000"))
    passed += 1

    run_mutated("C13_pa_rem_fail", "cert_part_a.json",
                lambda d: d["chi_slabs"][0]["witness"].__setitem__("A_g", "-10"))
    passed += 1

    def mut_lower_c0_pa(d):
        c0 = F(d["chi_slabs"][0]["witness"]["c0"])
        d["chi_slabs"][0]["witness"]["c0"] = f"{(c0 - F(1, 50)).numerator}/{(c0 - F(1, 50)).denominator}"

    run_mutated("C14_pa_bernstein_fail", "cert_part_a.json", mut_lower_c0_pa)
    passed += 1

    def mut_tail_pa(d):
        d["chi_slabs"][-1]["witness"]["c2"] = "-10"

    run_mutated("C15_pa_tail_fail", "cert_part_a.json", mut_tail_pa)
    passed += 1

    run_mutated("C16_pa_j_ub_too_large", "cert_part_a.json",
                lambda d: d["chi_slabs"][0].__setitem__("J_ub", "1/10"))
    passed += 1

    # C17-C22: Part (b) negative controls
    run_mutated("C17_pb_start_mismatch", "cert_part_b.json",
                lambda d: d["rows"][0].__setitem__("t_lo", "41/100"))
    passed += 1

    run_mutated("C18_pb_t_gap", "cert_part_b.json",
                lambda d: d["rows"][2].__setitem__("t_lo", "521/1000"))
    passed += 1

    run_mutated("C19_pb_sig_max_low", "cert_part_b.json",
                lambda d: d["rows"][0].__setitem__("sig_max", "1/2"))
    passed += 1

    run_mutated("C20_pb_sig0_cap_low", "cert_part_b.json",
                lambda d: d["rows"][0]["chi_slabs"][0]["sigma_nodes"][0].__setitem__("M_ub", "1/10"))
    passed += 1

    def mut_lower_c0_pb(d):
        w = d["rows"][0]["chi_slabs"][0]["sigma_nodes"][1]["witness"]
        c0 = F(w["c0"]) - F(1, 20)
        w["c0"] = f"{c0.numerator}/{c0.denominator}"

    run_mutated("C21_pb_bernstein_fail", "cert_part_b.json", mut_lower_c0_pb)
    passed += 1

    run_mutated("C22_pb_chord_fail", "cert_part_b.json",
                lambda d: d["rows"][0]["chi_slabs"][0]["sigma_nodes"][1].__setitem__("M_ub", "5"))
    passed += 1

    # C23-C24: Part (c) negative controls
    run_mutated("C23_pc_sector_unabsorbed", "cert_part_c.json",
                lambda d: d["profile"].__setitem__("c1", "1/10"))
    passed += 1

    run_mutated("C24_pc_exceeds_target", "cert_part_c.json",
                lambda d: d["profile"].__setitem__("c1", "2"))
    passed += 1

    # C25-C26: Part (d) negative controls
    run_mutated("C25_pd_window_mismatch", "cert_part_d.json",
                lambda d: d["windows"][0].__setitem__("t_hi", "48/100"))
    passed += 1

    run_mutated("C26_pd_bad_d", "cert_part_d.json",
                lambda d: d["profiles"][0].__setitem__("d", "1/5"))
    passed += 1

    # C27-C31: Part (e) negative controls
    run_mutated("C27_pe_e1_outside_ball", "cert_part_e.json",
                lambda d: d["obstruction_e1_418s"].__setitem__("r0", "1/2"))
    passed += 1

    run_mutated("C28_pe_e1_below_target", "cert_part_e.json",
                lambda d: d["obstruction_e1_418s"].__setitem__("t", "3/10"))
    passed += 1

    run_mutated("C29_pe_e3_outside_ball", "cert_part_e.json",
                lambda d: d["obstruction_e3_p7"]["witnesses"][0].__setitem__("r0", "4/5"))
    passed += 1

    run_mutated("C30_pe_e2_below_target", "result_midt_h2.json",
                lambda d: d["part_e_y8_results"][0].__setitem__("v_lo", "7/10"))
    passed += 1

    def mut_e2_row_parity(d):
        d["part_e_y8"][0]["ell"] = "1/2"

    with tempfile.TemporaryDirectory() as td:
        d = Path(td)
        copy_bundle(d)
        edit_json(d / "cert_cpp_spec.json", mut_e2_row_parity)
        # Re-stamp spec_sha256 so we isolate Gate 6 row parity check rather than Gate 1 hash check:
        new_sha = verify.sha256_file(d / "cert_cpp_spec.json")
        edit_json(d / "result_midt_h2.json", lambda r: r.__setitem__("spec_sha256", new_sha))
        expect_fail(lambda: verify.verify_all(d, replay_cpp=False, quiet=True), "C31_pe_e2_row_parity")
    passed += 1

    # C32-C37: All 6 C++17 --falsify modes must reject non-zero!
    with tempfile.TemporaryDirectory() as td:
        bin_path = Path(td) / "certify_midt_h2_ctrl"
        comp = subprocess.run(
            [
                "c++", "-std=c++17", "-O3", "-ffp-contract=off", "-frounding-math",
                "-Wall", "-Wextra", "-Werror", "-pthread",
                str(CODE_DIR / "certify_midt_h2.cpp"), "-o", str(bin_path),
            ],
            capture_output=True, text=True, check=False,
        )
        require(comp.returncode == 0, f"C++ compile failed in test_controls: {comp.stderr}")

        falsify_modes = (
            "bad_knot_cap",
            "drop_tail",
            "bad_eta",
            "bad_y8_target",
            "bad_y8_u8",
            "tamper_spec_hash",
        )
        for mode in falsify_modes:
            out_f = Path(td) / f"out_{mode}.json"
            res = subprocess.run(
                [
                    str(bin_path),
                    "--spec", str(CODE_DIR / "cert_cpp_spec.json"),
                    "--source", str(CODE_DIR / "certify_midt_h2.cpp"),
                    "--out", str(out_f),
                    "--threads", "2",
                    f"--falsify={mode}",
                ],
                capture_output=True, text=True, check=False,
            )
            require(res.returncode != 0, f"C++ --falsify={mode} unexpectedly exited 0!")
            passed += 1

    print(f"ALL {passed}/37 ADVERSARIAL & NEGATIVE CONTROLS PASSED!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
