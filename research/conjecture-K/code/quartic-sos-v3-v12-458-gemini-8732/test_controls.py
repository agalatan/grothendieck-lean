#!/usr/bin/env python3
"""Adversarial negative, corruption, structural-constant, V_1+V_2, and AST zero-float/zero-assert
controls for `quartic-sos-v3-v12-458-gemini-8732` (Issue #458, tag KQS458).

Agent-ID: gemini-8732
Usage:
    python3 -IB test_controls.py

Arithmetic discipline:
  - 100% Python 3 standard library (`ast`, `copy`, `fractions`, `json`, `pathlib`, `subprocess`, `sys`, `time`).
  - Zero floating-point operations or literals anywhere in this file (`audit_zero_floats_and_asserts()`).
  - Zero `assert` statements (`-O`-safe `require(...)` throughout).
"""
import ast
import copy
from fractions import Fraction as Fr
import json
import pathlib
import subprocess
import sys
import time

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import check_identities_exact as CIE
import verify as V1
import verify_bernstein as VB


def require(cond, msg="control suite check failed"):
    if not cond:
        raise ValueError(msg)


def expect_reject(fn, desc):
    try:
        res = fn()
    except (ValueError, VB.VerificationError, KeyError):
        return
    if isinstance(res, dict) and ("ok" in res) and (not res["ok"]):
        return
    if res is False:
        return
    raise ValueError("NEGATIVE CONTROL FAILED (accepted invalid input): " + desc)


def audit_zero_floats_and_asserts():
    fl_nm = "fl" + "oat"
    cx_nm = "comp" + "lex"
    scripts = (
        "verify.py",
        "verify_bernstein.py",
        "check_identities_exact.py",
        "test_controls.py",
    )
    for nm in scripts:
        src = (HERE / nm).read_text(encoding="utf-8")
        tree = ast.parse(src)
        for node in ast.walk(tree):
            if isinstance(node, ast.Assert):
                raise ValueError(f"assert statement found in {nm} (must use -O-safe require(...))")
            if isinstance(node, ast.Constant) and type(node.value).__name__ in (fl_nm, cx_nm):
                raise ValueError(f"Float/complex literal found in {nm}")
            if isinstance(node, ast.Name) and node.id in (fl_nm, cx_nm):
                raise ValueError(f"Identifier {node.id} found in {nm}")
            if (
                isinstance(node, ast.Attribute)
                and isinstance(node.value, ast.Name)
                and node.value.id == "time"
                and node.attr in ("time", "perf_counter", "process_time")
            ):
                raise ValueError(f"Float clock call time.{node.attr} found in {nm}")
    return len(scripts)


def main():
    t0 = time.monotonic_ns()

    # 1. Static AST audit across all 4 stdlib scripts:
    n_ast = audit_zero_floats_and_asserts()
    print(f"[1] Zero-float & zero-assert AST audit across {n_ast} stdlib scripts: PASS")

    # 2. Part I (`cert_v3_sos_458.json`) dual-verifier row-level, structural-constant, cover, & downstream controls:
    cert_v3 = json.loads((HERE / "cert_v3_sos_458.json").read_text(encoding="utf-8"))
    rows_v3 = cert_v3["rows"]
    low_v3 = rows_v3[2]
    high_v3 = rows_v3[-1]
    n_dual_mut = 0
    n_single_ctrl = 0

    def check_both_rows(base_row, mut_fn, desc):
        nonlocal n_dual_mut
        r1 = copy.deepcopy(base_row)
        mut_fn(r1)
        expect_reject(lambda: V1.verify_v3_sos_row(r1), "Sturm SOS: " + desc)
        r2 = copy.deepcopy(base_row)
        mut_fn(r2)
        expect_reject(lambda: VB.verify_v3_sos_row_bernstein(r2), "Bernstein SOS: " + desc)
        n_dual_mut += 1

    check_both_rows(low_v3, lambda r: r["lam"].__setitem__(3, "0"), "lam3 == 0")
    check_both_rows(low_v3, lambda r: r.__setitem__("lam_nu2", "0"), "lam_nu2 == 0")
    check_both_rows(low_v3, lambda r: r.__setitem__("m_ker", ["1", "2", "1"]), "M_ker_eff not PD")
    check_both_rows(low_v3, lambda r: r.__setitem__("m_w", ["1", "2", "1"]), "M_w not PD")
    check_both_rows(low_v3, lambda r: r.__setitem__("eta_high", ["0", "0", "0"]), "lam_e4 == 0")
    check_both_rows(low_v3, lambda r: r.__setitem__("eta_high", ["-1", "1/100", "1/100"]), "4*lam_e4*delta_m11 < lam_e3^2")
    check_both_rows(low_v3, lambda r: r.__setitem__("sqrt_m_ub", "1/1000"), "36*sqrt_m_ub^2 < s_hi")
    check_both_rows(high_v3, lambda r: r.__setitem__("r_anch", "1"), "r_anch^2 < s_lo")
    check_both_rows(low_v3, lambda r: r["phi2"].__setitem__(0, r["phi2"][0] + 1), "broken G_2(r_K)")
    check_both_rows(low_v3, lambda r: r["phi3"].__setitem__(0, r["phi3"][0] + 1), "broken G_3(r_K)")
    check_both_rows(low_v3, lambda r: r["phi8"].__setitem__(0, r["phi8"][0] + 1), "broken G_8(r_K)")
    check_both_rows(low_v3, lambda r: r["phi2"].__setitem__(-1, 1), "nonzero phi2(r_K)")
    check_both_rows(low_v3, lambda r: r["phi8"].__setitem__(-1, 1), "nonzero phi8(r_K)")
    check_both_rows(low_v3, lambda r: r["psi4"].__setitem__(0, 1), "nonzero psi4(0)")
    check_both_rows(low_v3, lambda r: r["psi7"].__setitem__(0, 1), "nonzero psi7(0)")
    check_both_rows(low_v3, lambda r: r["psi9"].__setitem__(0, 1), "nonzero psi9(0)")
    check_both_rows(low_v3, lambda r: r["psi9"].__setitem__(-1, 1), "nonzero psi9(r_K)")
    check_both_rows(low_v3, lambda r: r["Ae"].__setitem__(5, 0), "Ae[5] == 0")
    check_both_rows(low_v3, lambda r: r["t2"].__setitem__(5, 0), "t2[5] == 0")
    check_both_rows(low_v3, lambda r: r["alpha_op"].__setitem__(5, 0), "alpha_op[5] == 0")
    check_both_rows(low_v3, lambda r: r["alpha1"].__setitem__(5, 0), "alpha1[5] == 0")
    check_both_rows(low_v3, lambda r: r["xi_we"].__setitem__(5, -1), "xi_we[5] < 0")
    check_both_rows(low_v3, lambda r: r["st"].__setitem__(5, -1), "st[5] < 0")
    check_both_rows(low_v3, lambda r: r["see2"].__setitem__(5, -1), "see2[5] < 0")
    check_both_rows(low_v3, lambda r: r["ste2"].__setitem__(5, -1), "ste2[5] < 0")
    check_both_rows(low_v3, lambda r: r["tail_xi"].__setitem__(0, "-1"), "tail_xi[0] < 0")
    check_both_rows(low_v3, lambda r: r["tail_xi"].__setitem__(4, "-1"), "tail_xi[4] < 0")
    check_both_rows(low_v3, lambda r: (r["t2"].__setitem__(5, 1), r["lB"].__setitem__(5, r["knot_den"])), "D_B dip")
    check_both_rows(low_v3, lambda r: r["nu0_sq"][5].__setitem__(0, -r["knot_den"]), "D_nu0 dip")
    check_both_rows(low_v3, lambda r: r["op_c"][5].__setitem__(0, -r["knot_den"]), "D_op dip")
    check_both_rows(low_v3, lambda r: r["c1_nu1"][5].__setitem__(0, -r["knot_den"]), "D_nu1 dip")
    check_both_rows(low_v3, lambda r: r["tau3"][5].__setitem__(0, r["tau3"][5][0] - r["knot_den"]), "D_gram tau3 dip")
    check_both_rows(low_v3, lambda r: r["m_ker"].__setitem__(0, "1/1000000000"), "4x4 SOS M2 dip")
    check_both_rows(low_v3, lambda r: r["q03"][5].__setitem__(0, 100 * r["knot_den"]), "4x4 SOS M3 q03 spike")
    check_both_rows(low_v3, lambda r: r["lam"].__setitem__(0, str(Fr(r["lam"][0]) - Fr(1, 10))), "4x4 SOS M4 dip")
    check_both_rows(low_v3, lambda r: r["lam"].__setitem__(2, str(Fr(r["lam"][2]) - Fr(1))), "tail M3 dip")
    check_both_rows(low_v3, lambda r: r.__setitem__("sig_hi", "1/1000"), "sig_hi^2 < s_hi^3")
    check_both_rows(high_v3, lambda r: r.__setitem__("sig_lo", "1"), "sig_lo^2 < s_lo^3")
    check_both_rows(low_v3, lambda r: r.__setitem__("x_lo", "1/10"), "nonzero x_lo when s_lo <= 36")
    check_both_rows(high_v3, lambda r: r.__setitem__("x_lo", "999/1000"), "36 + 54 x_lo^2 > s_lo")
    check_both_rows(low_v3, lambda r: r.__setitem__("bound", str(Fr(r["bound"]) - Fr(1, 100))), "overclaimed V_3 bound")

    for attr, bad_val, desc in [
        ("GRAM_COEFF_V3", Fr(3, 20), "GRAM_COEFF_V3 < 3/16"),
        ("SIGMA_SQ_COEFF_V3", Fr(1), "SIGMA_SQ_COEFF_V3 < 3/2"),
        ("OP_COEFF_V3", Fr(2), "OP_COEFF_V3 < 3"),
        ("WE_OP_COEFF_V3", Fr(3), "WE_OP_COEFF_V3 < 4"),
        ("WICK6_NEG_COEFF_V3", 5000, "WICK6_NEG_COEFF_V3 > 4320"),
        ("NU2_T3_COEFF_V3", 8, "NU2_T3_COEFF_V3 < 9"),
        ("ETA3_COEFF_V3", 7, "ETA3_COEFF_V3 != 8"),
        ("ETA4_M2_COEFF_V3", 10, "ETA4_M2_COEFF_V3 < 12"),
    ]:
        orig = getattr(V1, attr)
        try:
            setattr(V1, attr, bad_val)
            expect_reject(lambda: V1.verify_v3_sos_row(low_v3), "Sturm V_3 const: " + desc)
            expect_reject(lambda: VB.verify_v3_sos_row_bernstein(low_v3), "Bern V_3 const: " + desc)
            n_dual_mut += 1
        finally:
            setattr(V1, attr, orig)

    def check_both_certs(mut_fn, desc, generic=True):
        nonlocal n_dual_mut
        c1 = copy.deepcopy(cert_v3)
        mut_fn(c1)
        expect_reject(lambda: V1.verify_certificate_dict(c1, generic=generic, quiet=True), "Sturm cert: " + desc)
        c2 = copy.deepcopy(cert_v3)
        mut_fn(c2)
        expect_reject(lambda: VB.verify_certificate_dict_bernstein(c2, generic=generic, quiet=True), "Bern cert: " + desc)
        n_dual_mut += 1

    check_both_certs(lambda c: c["rows"][3].__setitem__("s_lo", "2"), "V_3 slab gap")
    check_both_certs(lambda c: c["rows"][-1].__setitem__("s_hi", "89"), "incomplete [0, 90] cover")
    check_both_certs(lambda c: c.__setitem__("sharp_hi_s", "7/100"), "sharp_hi_s not at row boundary")
    check_both_certs(lambda c: c.__setitem__("claim_real", "79/100"), "claim_real below worst bound")
    check_both_certs(lambda c: c.__setitem__("sharp_hi_claim_real", "4/5"), "sharp_hi_claim_real >= sqrt(2/pi)")
    check_both_certs(lambda c: c.__setitem__("claim_complex", "88/100"), "claim_complex too small")
    check_both_certs(lambda c: c.__setitem__("sharp_hi_claim_complex", "89/100"), "sharp_hi_claim_complex >= sqrt(pi)/2")
    check_both_certs(lambda c: c.__setitem__("claim_real", "4/5"), "default mode rejects 4/5 > 399/500", generic=False)

    # 3. Part II (`v1v2`) & downstream +1 ulp controls:
    check_both_certs(lambda c: c["v1v2"].__setitem__("m0_bound", "1/10"), "unsound m0_bound = 1/10")
    check_both_certs(lambda c: c["v1v2"].__setitem__("k4_thresh", "1/100"), "unsound k4_thresh > 48 m0^4")
    check_both_certs(lambda c: c["v1v2"].__setitem__("i_over_k_floor", "1/5"), "overclaimed i_over_k_floor = 0.20 > 0.165")
    check_both_certs(lambda c: c["v1v2"].__setitem__("gap_coeff", "1/100"), "overclaimed gap_coeff = 1/100")

    pi_lo, pi_hi = V1.verify_pi_bounds()
    ds_base = cert_v3["downstream"]
    rho0 = Fr(cert_v3["claim_complex"])
    for field, step_up, desc in [
        ("deg7_1403_cap", Fr(1, 10**10), "perturbed deg7_1403_cap"),
        ("deg5_1402_cap", Fr(1, 10**10), "perturbed deg5_1402_cap"),
        ("d5_418a_cutoff", Fr(1, 10**6), "+10^-6 overclaim on 4.18a"),
        ("d5_418e_parseval", Fr(1, 10**8), "+10^-8 overclaim on 4.18e Parseval"),
        ("d5_418e_sixth_moment", Fr(1, 10**8), "+10^-8 overclaim on 4.18e sixth-moment"),
        ("d5_418e_lean_mass", Fr(1, 10**8), "+10^-8 overclaim on 4.18e Lean mass"),
        ("d5_418f_spectral_24_pure", Fr(1, 10**5), "+10^-5 overclaim on 4.18f pure"),
        ("d5_418f_spectral_24_kng", Fr(1, 10**5), "+10^-5 overclaim on 4.18f kng"),
    ]:
        ds_mut = copy.deepcopy(ds_base)
        ds_mut[field] = str(Fr(ds_base[field]) + step_up)
        expect_reject(lambda d=ds_mut: V1.verify_downstream(d, rho0, pi_lo, pi_hi), desc)
        n_single_ctrl += 1

    print(
        f"[2] Negative controls: {n_dual_mut} dual-verifier mutations ({2 * n_dual_mut} Sturm+Bernstein rejections) "
        f"+ {n_single_ctrl} downstream +1 ulp rejections ALL REJECTED"
    )

    # 4. Exact identity & nodal suite + isolated `-IB -O` CLI subprocess parity across all 3 verifiers:
    CIE.main(["--quiet"])
    for scr in ("verify.py", "verify_bernstein.py", "check_identities_exact.py"):
        cp = subprocess.run(
            [sys.executable, "-IB", "-O", str(HERE / scr), "--quiet"],
            capture_output=True,
            text=True,
            check=False,
        )
        require(cp.returncode == 0, f"-IB -O subprocess failed on {scr}: {cp.stderr}")
    print("[3] Isolated `python3 -IB -O` CLI parity across all 3 verifiers: PASS")

    tot_checks = n_ast + 2 * n_dual_mut + n_single_ctrl + 3
    dt_ms = (time.monotonic_ns() - t0) // 1_000_000
    print(f"ALL {tot_checks} ADVERSARIAL, AST & -O PARITY CHECKS PASSED  [{dt_ms} ms, zero floats, zero asserts]")


if __name__ == "__main__":
    main()
