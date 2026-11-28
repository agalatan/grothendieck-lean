#!/usr/bin/env python3
"""Zero-float, zero-assert AST, parity, and 23-control suite for Issue #971 (KAEP).

Agent-ID: gemini-c1de. Closes #971.
Run with `python3 -IB test_controls.py` or `python3 -IB -O test_controls.py`.
"""

import ast
import copy
from fractions import Fraction as F
import json
from pathlib import Path
import subprocess
import sys

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
sys.path.insert(0, str(HERE))

import verify as vf  # noqa: E402


class ControlFailure(RuntimeError):
    """Raised if any positive audit fails or any negative control is accepted."""


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise ControlFailure(msg)


def audit_zero_float_zero_assert_ast(py_path: Path) -> None:
    src = py_path.read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(py_path))
    fl_name = "fl" + "oat"
    pc_name = "perf_" + "counter"
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise ControlFailure(f"{py_path.name}:{node.lineno}: forbidden `assert` statement")
        if isinstance(node, ast.Constant) and type(node.value).__name__ == fl_name:
            raise ControlFailure(f"{py_path.name}:{node.lineno}: forbidden floating literal {node.value!r}")
        if isinstance(node, ast.Name) and node.id == fl_name:
            raise ControlFailure(f"{py_path.name}:{node.lineno}: forbidden `{fl_name}` identifier")
        if isinstance(node, ast.Attribute) and node.attr == pc_name:
            raise ControlFailure(f"{py_path.name}:{node.lineno}: forbidden clock `{pc_name}`")


def audit_subprocess_parity() -> None:
    cmd_base = [sys.executable, "-IB", str(HERE / "verify.py"), "--repo-root", str(REPO_ROOT)]
    cmd_opt = [sys.executable, "-IB", "-O", str(HERE / "verify.py"), "--repo-root", str(REPO_ROOT)]
    r1 = subprocess.run(cmd_base, capture_output=True, text=True, check=False)
    r2 = subprocess.run(cmd_opt, capture_output=True, text=True, check=False)
    require(r1.returncode == 0, f"`python3 -IB verify.py` failed:\n{r1.stderr}\n{r1.stdout}")
    require(r2.returncode == 0, f"`python3 -IB -O verify.py` failed:\n{r2.stderr}\n{r2.stdout}")
    require(r1.stdout == r2.stdout and len(r1.stdout) > 0, "stdout mismatch between `-IB` and `-IB -O`")


def expect_reject(name: str, fn) -> None:
    try:
        fn()
    except vf.VerificationError:
        print(f"  [PASS] {name}: rejected as expected")
        return
    raise ControlFailure(f"{name}: corrupted input was ACCEPTED!")


def main() -> int:
    print("1. Auditing AST of verify.py and test_controls.py (zero float, zero assert)...")
    audit_zero_float_zero_assert_ast(HERE / "verify.py")
    audit_zero_float_zero_assert_ast(HERE / "test_controls.py")
    print("  [PASS] AST zero-float and zero-assert audit clean")

    print("2. Auditing subprocess parity (`python3 -IB` vs `python3 -IB -O`)...")
    audit_subprocess_parity()
    print("  [PASS] `-IB` and `-IB -O` outputs match byte-for-byte")

    print("3. Running 23 negative/corruption controls...")
    ck_dir = REPO_ROOT / "research/conjecture-K"
    base_cert = json.loads((HERE / "cert_all_energy_peak.json").read_text(encoding="utf-8"), parse_float=F)
    radau_params = vf.verify_radau_curvature(base_cert["radau"])
    shift_bands = vf.verify_tilt_shift_stein_score(base_cert["shift_splines"])
    dh_lines, c12_lines, c35_lines = vf.verify_kernels_and_fy_envelopes(
        ck_dir, base_cert["dh_fy_lines"], base_cert["c12_fy_lines"], base_cert["c35_fy_lines"]
    )

    def run_cover_mut(mutator):
        c = copy.deepcopy(base_cert)
        mutator(c)
        vf.verify_all_energy_peak_cover(ck_dir, c, dh_lines, c12_lines, c35_lines, shift_bands, radau_params)

    # Control 1: wrong schema
    expect_reject("ctrl_01_bad_schema", lambda: run_cover_mut(lambda c: c.__setitem__("schema", "wrong-v0")))

    # Control 2: truncated u_domain
    expect_reject("ctrl_02_bad_u_domain", lambda: run_cover_mut(lambda c: c.__setitem__("u_domain", ["463/10000", "1/5"])))

    # Control 3: missing leaf hole
    expect_reject("ctrl_03_missing_leaf_hole", lambda: run_cover_mut(lambda c: c["leaves"].pop()))

    # Control 4: overlapping leaves with preserved total area!
    def overlap_preserving_area(c):
        # Duplicate leaf 0 and delete another leaf of equal area (or split leaf 0 into two identical half-height copies at same chi!):
        lf0 = copy.deepcopy(c["leaves"][0])
        ul, uh, xl, xh = (vf.parse_q(x) for x in lf0[0])
        xm = (xl + xh) / 2
        half1 = copy.deepcopy(lf0)
        half2 = copy.deepcopy(lf0)
        half1[0] = [lf0[0][0], lf0[0][1], f"{xl.numerator}/{xl.denominator}", f"{xm.numerator}/{xm.denominator}"]
        # Make half2 overlap half1 on [xl, xm] instead of [xm, xh] -> exact same total area, slice hole on [xm, xh]!
        half2[0] = [lf0[0][0], lf0[0][1], f"{xl.numerator}/{xl.denominator}", f"{xm.numerator}/{xm.denominator}"]
        c["leaves"][0:1] = [half1, half2]

    expect_reject("ctrl_04_equal_area_overlap_hole", lambda: run_cover_mut(overlap_preserving_area))

    # Control 5: inverted energy bracket on leaf 0
    def invert_dual_bracket(c):
        c["leaves"][0][1], c["leaves"][0][2] = c["leaves"][0][2], c["leaves"][0][1]

    expect_reject("ctrl_05_inverted_dual_bracket", lambda: run_cover_mut(invert_dual_bracket))

    # Control 6: unused Stein dual in new_stein_duals
    expect_reject(
        "ctrl_06_unused_stein_dual",
        lambda: run_cover_mut(lambda c: c["new_stein_duals"].append(copy.deepcopy(c["new_stein_duals"][0]))),
    )

    # Control 7: corrupted constant term in new Stein dual
    def corrupt_dual_c0(c):
        c["new_stein_duals"][0]["coefficients"][0] = "0"

    expect_reject("ctrl_07_corrupted_stein_dual_c0", lambda: run_cover_mut(corrupt_dual_c0))

    # Control 8: negative cubic coefficient in new Stein dual
    def corrupt_dual_c3(c):
        c["new_stein_duals"][0]["coefficients"][3] = "-1/1000000"

    expect_reject("ctrl_08_corrupted_stein_dual_tail", lambda: run_cover_mut(corrupt_dual_c3))

    # Control 9: corrupted Gauss-Radau mixture_max
    def corrupt_radau():
        bad_r = copy.deepcopy(base_cert["radau"])
        bad_r["mixture_max"] = "1/100"
        vf.verify_radau_curvature(bad_r)

    expect_reject("ctrl_09_corrupted_radau_mixture", corrupt_radau)

    # Control 10: overclaimed shift spline slope_cap
    def corrupt_shift_slope():
        bad_s = copy.deepcopy(base_cert["shift_splines"])
        bad_s[0]["slope_cap"] = "1/100"
        vf.verify_tilt_shift_stein_score(bad_s)

    expect_reject("ctrl_10_overclaimed_shift_spline_slope", corrupt_shift_slope)

    # Control 11: nonzero right-endpoint derivative on shift spline
    def corrupt_shift_deriv():
        bad_s = copy.deepcopy(base_cert["shift_splines"])
        bad_s[0]["derivs_1e8"][-1] = 1
        vf.verify_tilt_shift_stein_score(bad_s)

    expect_reject("ctrl_11_corrupted_shift_spline_boundary", corrupt_shift_deriv)

    # Control 12: ODE residual violation on shift spline interior knot
    def corrupt_shift_ode():
        bad_s = copy.deepcopy(base_cert["shift_splines"])
        bad_s[0]["values_1e8"][4] = 0
        vf.verify_tilt_shift_stein_score(bad_s)

    expect_reject("ctrl_12_corrupted_shift_spline_ode", corrupt_shift_ode)

    # Control 13: lowered dh Fenchel-Young dual_const_cap
    def corrupt_dh_fy():
        bad_dh = copy.deepcopy(base_cert["dh_fy_lines"])
        bad_dh[0][2] = "1/1000000"
        vf.verify_kernels_and_fy_envelopes(ck_dir, bad_dh, base_cert["c12_fy_lines"], base_cert["c35_fy_lines"])

    expect_reject("ctrl_13_corrupted_dh_fy_cap", corrupt_dh_fy)

    # Control 14: lowered c12 Fenchel-Young dual_const_cap
    def corrupt_c12_fy():
        bad_c12 = copy.deepcopy(base_cert["c12_fy_lines"])
        bad_c12[0][2] = "1/1000"
        vf.verify_kernels_and_fy_envelopes(ck_dir, base_cert["dh_fy_lines"], bad_c12, base_cert["c35_fy_lines"])

    expect_reject("ctrl_14_corrupted_c12_fy_cap", corrupt_c12_fy)

    # Control 14b: lowered c35 Fenchel-Young dual_const_cap
    def corrupt_c35_fy():
        bad_c35 = copy.deepcopy(base_cert["c35_fy_lines"])
        bad_c35[0][2] = "1/1000"
        vf.verify_kernels_and_fy_envelopes(ck_dir, base_cert["dh_fy_lines"], base_cert["c12_fy_lines"], bad_c35)

    expect_reject("ctrl_14b_corrupted_c35_fy_cap", corrupt_c35_fy)

    # Control 15: V-partition gap on a leaf with v_cut > 0
    def corrupt_v_cells_gap(c):
        for lf in c["leaves"]:
            if lf[3] != "0" and len(lf[4]) >= 1:
                lf[4].pop()
                return
        # If all leaves have v_cut == 0, set v_cut = "1/100" with empty v_cells:
        c["leaves"][0][3] = "1/100"

    expect_reject("ctrl_15_v_cells_partition_gap", lambda: run_cover_mut(corrupt_v_cells_gap))

    # Control 16: invalid square-completion multiplier on V-cell
    def corrupt_v_mult(c):
        for lf in c["leaves"]:
            if lf[3] != "0" and len(lf[4]) >= 1:
                lf[4][0][3] = "-1"
                return
        c["leaves"][0][3] = "1/1000"
        c["leaves"][0][4] = [["0", "1/1000", "0", "-1"]]

    expect_reject("ctrl_16_invalid_square_completion_mult", lambda: run_cover_mut(corrupt_v_mult))

    # Control 16b: out-of-range convex blend weight theta on V-cell
    def corrupt_v_theta(c):
        for lf in c["leaves"]:
            if lf[3] != "0" and len(lf[4]) >= 1:
                lf[4][0][2] = "3/2"
                return
        c["leaves"][0][3] = "1/1000"
        c["leaves"][0][4] = [["0", "1/1000", "3/2", "1/10"]]

    expect_reject("ctrl_16b_out_of_range_blend_theta", lambda: run_cover_mut(corrupt_v_theta))

    # Control 17: displaced 11.49a score barrier beta
    def corrupt_11_49a():
        rows = json.loads(
            (ck_dir / "code/uncapped-stein-score-codex-a7c4/barriers.json").read_text(encoding="utf-8"),
            parse_float=F,
        )
        rows[0]["beta"] = "0"
        vf.verify_score_barriers_11_49a(ck_dir, base_cert["extra_score_barriers"], rows_override=rows)

    expect_reject("ctrl_17_corrupted_11_49a_barrier", corrupt_11_49a)

    # Control 18: corrupted refined extra_score_barriers row
    def corrupt_extra_barrier():
        bad_ex = copy.deepcopy(base_cert["extra_score_barriers"])
        bad_ex[2]["gamma"] = "1/100"
        vf.verify_score_barriers_11_49a(ck_dir, bad_ex)

    expect_reject("ctrl_18_corrupted_extra_score_barrier", corrupt_extra_barrier)

    # Control 19: false consumer interval crossing 8.13d's 0.82957 price floor
    def corrupt_consumer_floor():
        bad_targets = list(vf.CONSUMER_TARGETS)
        bad_targets[3] = ("8.13d_past_floor", F(94, 125), F(713245, 10**6), F(829, 1000), F(42589, 50000), F(9, 10**8))
        vf.verify_zero_radius_consumers(bad_targets)

    expect_reject("ctrl_19_consumer_past_8_13d_price_floor", corrupt_consumer_floor)

    # Control 20: inflated second shift-spline slope_cap ("1/10" instead of pinned "203/5000")
    def corrupt_unpinned_shift_cap():
        bad_s = copy.deepcopy(base_cert["shift_splines"])
        bad_s[1]["slope_cap"] = "1/10"
        vf.verify_tilt_shift_stein_score(bad_s)

    expect_reject("ctrl_20_unpinned_second_shift_spline_cap", corrupt_unpinned_shift_cap)

    # Control 21: straddling shift_slope_on returns max over overlapped bands and rejects uncovered gaps
    mod_bands = list(vf.EXPECTED_SHIFT_SPLINE_BANDS)
    mod_bands[1] = (F(17, 250), F(11, 125), F(1, 10))
    require(
        vf.shift_slope_on(F(67, 1000), F(69, 1000), mod_bands) == F(1, 10),
        "shift_slope_on failed to take max across straddled band boundary",
    )
    expect_reject(
        "ctrl_21_shift_slope_uncovered_gap",
        lambda: vf.shift_slope_on(F(67, 1000), F(9, 100), mod_bands[:1]),
    )

    print("PASS: All AST, parity, and 23 negative/corruption controls succeeded.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
