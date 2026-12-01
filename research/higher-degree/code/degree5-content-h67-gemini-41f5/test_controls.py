#!/usr/bin/env python3
"""Adversarial & negative control suite for Subtask 5 (Refs #623, #453):
Tests all static, cryptographic, geometric, dual-certificate, H6 algebraic, and live C++17
stream gates in `verify.py` and `certify_g80_h67.cpp`.

Agent-ID: gemini-41f5.
Zero float literals/types/calls, zero Decimal, zero assert; identical behavior under
`python3 -IB test_controls.py` and `python3 -IB -O test_controls.py`.
"""

import ast
import copy
from fractions import Fraction
import json
import os
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
if HERE not in sys.path:
    sys.path.insert(0, HERE)

import verify  # noqa: E402


class ControlFailure(RuntimeError):
    """Raised when an adversarial or positive control does not behave as required."""


def require(cond: bool, msg: str) -> None:
    if not cond:
        raise ControlFailure(f"CONTROL FAILED: {msg}")


def expect_verification_error(fn, label: str) -> None:
    caught = False
    try:
        fn()
    except verify.VerificationError:
        caught = True
    require(caught, f"Expected VerificationError for control {label!r}, but call succeeded")


def ast_scan_zero_float_decimal_assert(src_text: str, label: str) -> None:
    tree = ast.parse(src_text, filename=label)
    for node in ast.walk(tree):
        if isinstance(node, ast.Assert):
            raise verify.VerificationError(f"{label}: forbidden assert statement at line {node.lineno}")
        if isinstance(node, ast.Constant) and type(node.value) is not int and type(node.value) is not str and type(node.value) is not bytes and type(node.value) is not bool and node.value is not None:
            raise verify.VerificationError(f"{label}: forbidden non-exact constant {node.value!r} at line {node.lineno}")
        if isinstance(node, ast.Name) and node.id in ("float", "Decimal"):
            raise verify.VerificationError(f"{label}: forbidden identifier {node.id!r} at line {node.lineno}")
        if isinstance(node, ast.Attribute) and node.attr in ("Decimal", "from_float"):
            raise verify.VerificationError(f"{label}: forbidden attribute {node.attr!r} at line {node.lineno}")
        if isinstance(node, ast.ImportFrom) and node.module == "decimal":
            raise verify.VerificationError(f"{label}: forbidden decimal import at line {node.lineno}")
        if isinstance(node, ast.Import):
            for alias in node.names:
                if alias.name == "decimal":
                    raise verify.VerificationError(f"{label}: forbidden decimal import at line {node.lineno}")


def load_fixture_bundle():
    spec_path = os.path.join(HERE, "g80_cover_spec.json")
    man_path = os.path.join(HERE, "certs_manifest.json")
    res_path = os.path.join(HERE, "result.json")
    cpp_path = os.path.join(HERE, "certify_g80_h67.cpp")
    spec = verify.load_json_exact(spec_path)
    manifest = verify.load_json_exact(man_path)
    res = verify.load_json_exact(res_path)
    shards = []
    all_certs = []
    for sn in manifest["shards"]:
        sh = verify.load_json_exact(os.path.join(HERE, sn))
        shards.append((sn, sh))
        all_certs.extend(sh["certs"])
    return spec_path, man_path, res_path, cpp_path, spec, manifest, res, shards, all_certs


def dump_json_exact(obj, f) -> None:
    def _default(o):
        if isinstance(o, Fraction):
            return str(o)
        raise TypeError(f"Unsupported JSON type: {type(o).__name__}")
    json.dump(obj, f, default=_default)


def write_temp_workspace(tmpd: str, spec: dict, manifest: dict, res: dict, shards: list):
    sp = os.path.join(tmpd, "g80_cover_spec.json")
    mp = os.path.join(tmpd, "certs_manifest.json")
    rp = os.path.join(tmpd, "result.json")
    with open(sp, "w", encoding="utf-8") as f:
        dump_json_exact(spec, f)
    with open(mp, "w", encoding="utf-8") as f:
        dump_json_exact(manifest, f)
    with open(rp, "w", encoding="utf-8") as f:
        dump_json_exact(res, f)
    for sn, sh in shards:
        with open(os.path.join(tmpd, sn), "w", encoding="utf-8") as f:
            dump_json_exact(sh, f)
    return sp, mp, rp


def build_hdr_and_rsum(spec: dict, manifest: dict, res: dict):
    _, pi_hi, rt_pi_lo, rt_pi_hi = verify.verify_pi_and_sqrt_pi()
    rows_map, pieces_map = verify.verify_cover_spec(spec, pi_hi, rt_pi_hi)
    t_knots = [verify.parse_rat(x) for x in manifest["t_knots"]]
    hdr_q = {
        "U0_cut": verify.parse_rat(manifest["U0_cut"]),
        "eps_K": verify.parse_rat(manifest["eps_K"]),
        "t_knots": t_knots,
        "exp_t_bounds": [verify.exp_neg_rational_bounds(tk) for tk in t_knots],
        "c_rat": [verify.parse_rat(x) for x in manifest["c_rat"]],
        "s_gram": [verify.parse_rat(x) for x in manifest["s_gram"]],
        "rho_a": [verify.parse_rat(x) for x in manifest["rho_a"]],
        "rho_b": [verify.parse_rat(x) for x in manifest["rho_b"]],
        "lams_rice": [verify.parse_rat(x) for x in manifest["lams_rice"]],
    }
    dy_den = res["dyadic_denom"]
    rsum_map = {}
    for rs in res["row_summaries"]:
        rsum_map[rs["row_tag"]] = {
            "S5_lo": Fraction(rs["S5_lo_num"], dy_den),
            "psi0_hi": Fraction(rs["psi0_hi_num"], dy_den),
            "Ls_hi": Fraction(rs["Ls_hi_num"], dy_den),
            "C_psi2_hi": Fraction(rs["C_psi2_hi_num"], dy_den),
            "kq_lo": Fraction(rs["kq_lo_num"], dy_den),
            "nu5_sq_eta_lo": Fraction(rs["nu5_sq_eta_lo_num"], dy_den),
            "M_hp_hi": [Fraction(v, dy_den) for v in rs["M_hp_hi_num"]],
            "H_max_hi": [Fraction(v, dy_den) for v in rs["H_max_hi_num"]],
            "A_max_hi": [Fraction(v, dy_den) for v in rs["A_max_hi_num"]],
            "B_max_hi": [Fraction(v, dy_den) for v in rs["B_max_hi_num"]],
        }
    return pi_hi, rt_pi_lo, rt_pi_hi, rows_map, pieces_map, hdr_q, rsum_map


def run_all_controls() -> None:
    passed = []

    def record(name: str) -> None:
        passed.append(name)
        print(f"  [PASS] {len(passed):02d}. {name}")

    # 1. Static AST gate on verify.py and test_controls.py (+ self-check on synthetic violations):
    for fn in ("verify.py", "test_controls.py"):
        with open(os.path.join(HERE, fn), "r", encoding="utf-8") as f:
            ast_scan_zero_float_decimal_assert(f.read(), fn)
    expect_verification_error(lambda: ast_scan_zero_float_decimal_assert("x = 1 / 2\ny = 0.5\n", "syn_float"), "syn_float")
    expect_verification_error(lambda: ast_scan_zero_float_decimal_assert("from decimal import Decimal\n", "syn_dec"), "syn_dec")
    expect_verification_error(lambda: ast_scan_zero_float_decimal_assert("assert 1 == 1\n", "syn_assert"), "syn_assert")
    record("ast_zero_float_decimal_assert")

    # 2. Subprocess parity between `python3 -IB verify.py` and `python3 -IB -O verify.py`:
    v_script = os.path.join(HERE, "verify.py")
    p_std = subprocess.run([sys.executable, "-IB", v_script], capture_output=True, text=True, check=False)
    p_opt = subprocess.run([sys.executable, "-IB", "-O", v_script], capture_output=True, text=True, check=False)
    require(p_std.returncode == 0 and p_opt.returncode == 0,
            f"verify.py failed: std={p_std.returncode} ({p_std.stderr}), opt={p_opt.returncode} ({p_opt.stderr})")
    require(p_std.stdout == p_opt.stdout and "ALL GATES PASSED" in p_std.stdout,
            "Mismatch between `python3 -IB verify.py` and `python3 -IB -O verify.py`")
    record("verify_ib_and_ib_opt_parity")

    spec_path, man_path, res_path, cpp_path, spec, manifest, res, shards, all_certs = load_fixture_bundle()
    pi_hi, _, rt_pi_hi, rows_map, pieces_map, hdr_q, rsum_map = build_hdr_and_rsum(spec, manifest, res)

    # 3. Live C++17 compile-time `-DNDEBUG` rejection guard:
    p_ndeb = subprocess.run(
        ["c++", "-std=c++17", "-DNDEBUG", "-fsyntax-only", cpp_path],
        capture_output=True, text=True, check=False,
    )
    require(p_ndeb.returncode != 0, "certify_g80_h67.cpp unexpectedly compiled under -DNDEBUG")
    record("cpp_ndebug_compile_rejected")

    with open(cpp_path, "r", encoding="utf-8") as f:
        cpp_raw = f.read()

    # 4. Forbidden libm call in C++ source caught by static scanner:
    with tempfile.TemporaryDirectory() as tmpd:
        bad_cpp = os.path.join(tmpd, "bad_libm.cpp")
        with open(bad_cpp, "w", encoding="utf-8") as f:
            f.write(cpp_raw + "\ndouble bad_fn(double z) { return sin(z); }\n")
        expect_verification_error(lambda: verify.audit_cpp_source(bad_cpp), "cpp_forbidden_libm")
    record("cpp_forbidden_libm_scan")

    # 5. Forbidden strtod float-parser call in C++ source caught by static scanner:
    with tempfile.TemporaryDirectory() as tmpd:
        bad_cpp = os.path.join(tmpd, "bad_parse.cpp")
        with open(bad_cpp, "w", encoding="utf-8") as f:
            f.write(cpp_raw + "\ndouble bad_p(const char* s) { return strtod(s, nullptr); }\n")
        expect_verification_error(lambda: verify.audit_cpp_source(bad_cpp), "cpp_forbidden_strtod")
    record("cpp_forbidden_strtod_scan")

    # 6. Stripped FE_UPWARD rounding-mode check caught by static scanner:
    with tempfile.TemporaryDirectory() as tmpd:
        bad_cpp = os.path.join(tmpd, "no_fe_upward.cpp")
        with open(bad_cpp, "w", encoding="utf-8") as f:
            f.write(cpp_raw.replace("FE_UPWARD", "FE_TONEAREST"))
        expect_verification_error(lambda: verify.audit_cpp_source(bad_cpp), "cpp_missing_fe_upward")
    record("cpp_missing_fe_upward_scan")

    # 7..11. Cryptographic SHA-256 & margin receipt tamper controls:
    for field_name, ctrl_name in (
        ("cpp_source_sha256", "tamper_cpp_sha256"),
        ("spec_sha256", "tamper_spec_sha256"),
        ("manifest_sha256", "tamper_manifest_sha256"),
    ):
        with tempfile.TemporaryDirectory() as tmpd:
            bad_res = copy.deepcopy(res)
            orig_h = bad_res[field_name]
            bad_res[field_name] = ("0" if orig_h[0] != "0" else "1") + orig_h[1:]
            sp, mp, rp = write_temp_workspace(tmpd, spec, manifest, bad_res, shards)
            expect_verification_error(
                lambda sp=sp, mp=mp, rp=rp: verify.verify_all(sp, mp, rp, cpp_path, check_sizes=False, quiet=True),
                ctrl_name,
            )
        record(ctrl_name)

    with tempfile.TemporaryDirectory() as tmpd:
        bad_res = copy.deepcopy(res)
        orig_sh = bad_res["shard_sha256"][0]
        bad_res["shard_sha256"][0] = ("0" if orig_sh[0] != "0" else "1") + orig_sh[1:]
        sp, mp, rp = write_temp_workspace(tmpd, spec, manifest, bad_res, shards)
        expect_verification_error(
            lambda: verify.verify_all(sp, mp, rp, cpp_path, check_sizes=False, quiet=True),
            "tamper_shard_sha256",
        )
    record("tamper_shard_sha256")

    with tempfile.TemporaryDirectory() as tmpd:
        bad_res = copy.deepcopy(res)
        bad_res["worst_margin_hex"] = "-0x1p-35"
        sp, mp, rp = write_temp_workspace(tmpd, spec, manifest, bad_res, shards)
        expect_verification_error(
            lambda: verify.verify_all(sp, mp, rp, cpp_path, check_hashes=False, check_sizes=False, quiet=True),
            "tamper_worst_margin_hex",
        )
    record("tamper_worst_margin_hex")

    # 12..15. Cover specification corruptions:
    bad_spec = copy.deepcopy(spec)
    bad_spec["pieces"][5]["a_num"] += 1
    expect_verification_error(lambda: verify.verify_cover_spec(bad_spec, pi_hi, rt_pi_hi), "cover_piece_t_gap")
    record("cover_piece_t_gap")

    bad_spec = copy.deepcopy(spec)
    bad_spec["pieces"][5]["a_num"] -= 1
    expect_verification_error(lambda: verify.verify_cover_spec(bad_spec, pi_hi, rt_pi_hi), "cover_piece_t_overlap")
    record("cover_piece_t_overlap")

    bad_spec = copy.deepcopy(spec)
    # P19 (index 16) has minimal room ~ 5.67e-5; inflating eta_AB violates eta_AB + eta_h <= room:
    bad_spec["pieces"][16]["eta_AB"] = [1, 1000]
    expect_verification_error(lambda: verify.verify_cover_spec(bad_spec, pi_hi, rt_pi_hi), "cover_budget_overflow")
    record("cover_budget_overflow")

    bad_spec = copy.deepcopy(spec)
    bad_spec["pieces"][-1]["u_cap_hi"] = [1, 10000000]
    expect_verification_error(lambda: verify.verify_cover_spec(bad_spec, pi_hi, rt_pi_hi), "cover_ucap_below_sharp_radius")
    record("cover_ucap_below_sharp_radius")

    # 16..19. 2D (u, chi) partition corruptions (including equal-area overlap + hole!):
    p03_spec = pieces_map[3]
    p03_certs = [copy.deepcopy(c) for c in all_certs if c["piece_idx"] == 3]
    require(len(p03_certs) >= 4, "Expected at least 4 certificates on P03")

    c_ugap = copy.deepcopy(p03_certs)
    uhi_orig = verify.parse_rat(c_ugap[-1]["u_hi"])
    ulo_orig = verify.parse_rat(c_ugap[-1]["u_lo"])
    u_shrunk = ulo_orig + Fraction(1, 2) * (uhi_orig - ulo_orig)
    c_ugap[-1]["u_hi"] = [u_shrunk.numerator, u_shrunk.denominator]
    expect_verification_error(
        lambda: verify.verify_piece_2d_partition_exact(p03_spec, c_ugap), "partition_2d_u_gap"
    )
    record("partition_2d_u_gap")

    c_cgap = copy.deepcopy(p03_certs)
    # Find a non-LOW_U_DF cert with chi_hi == 42 and shrink chi_hi to 41:
    idx_top = next(i for i, c in enumerate(c_cgap) if c["kind"] != "LOW_U_DF" and verify.parse_rat(c["chi_hi"]) == 42)
    c_cgap[idx_top]["chi_hi"] = [41, 1]
    expect_verification_error(
        lambda: verify.verify_piece_2d_partition_exact(p03_spec, c_cgap), "partition_2d_chi_gap"
    )
    record("partition_2d_chi_gap")

    c_cov = copy.deepcopy(p03_certs)
    idx_low_chi = next(i for i, c in enumerate(c_cov) if c["kind"] != "LOW_U_DF" and verify.parse_rat(c["chi_lo"]) == 0)
    chi_hi_cur = verify.parse_rat(c_cov[idx_low_chi]["chi_hi"])
    c_cov[idx_low_chi]["chi_hi"] = [(chi_hi_cur + Fraction(1, 10)).numerator, (chi_hi_cur + Fraction(1, 10)).denominator]
    expect_verification_error(
        lambda: verify.verify_piece_2d_partition_exact(p03_spec, c_cov), "partition_2d_chi_overlap"
    )
    record("partition_2d_chi_overlap")

    # Equal-area overlap + hole swap: find two certificates on P03 with positive chi spans,
    # expand cert A's chi_hi by delta_A and shrink cert B's chi_hi by delta_B so total 2D area is IDENTICAL!
    c_eq_area = copy.deepcopy(p03_certs)
    cand_a = next(
        i for i, c in enumerate(c_eq_area)
        if c["kind"] != "LOW_U_DF" and verify.parse_rat(c["chi_hi"]) < 40
    )
    cand_b = next(
        i for i, c in enumerate(c_eq_area)
        if i != cand_a and c["kind"] != "LOW_U_DF" and verify.parse_rat(c["chi_hi"]) == 42
        and (verify.parse_rat(c["u_lo"]) != verify.parse_rat(c_eq_area[cand_a]["u_lo"]))
    )
    du_a = verify.parse_rat(c_eq_area[cand_a]["u_hi"]) - verify.parse_rat(c_eq_area[cand_a]["u_lo"])
    du_b = verify.parse_rat(c_eq_area[cand_b]["u_hi"]) - verify.parse_rat(c_eq_area[cand_b]["u_lo"])
    # Choose area delta = min(du_a, du_b) * (1/8) so both shifted chi_hi stay strictly valid in (chi_lo, 42]:
    area_shift = min(du_a, du_b) * Fraction(1, 8)
    new_chi_a = verify.parse_rat(c_eq_area[cand_a]["chi_hi"]) + area_shift / du_a
    new_chi_b = verify.parse_rat(c_eq_area[cand_b]["chi_hi"]) - area_shift / du_b
    c_eq_area[cand_a]["chi_hi"] = [new_chi_a.numerator, new_chi_a.denominator]
    c_eq_area[cand_b]["chi_hi"] = [new_chi_b.numerator, new_chi_b.denominator]
    # Confirm total area is genuinely unchanged before testing slab sweep rejection:
    tot_orig = sum((verify.parse_rat(c["u_hi"]) - verify.parse_rat(c["u_lo"])) *
                   (verify.parse_rat(c["chi_hi"]) - verify.parse_rat(c["chi_lo"])) for c in p03_certs)
    tot_swap = sum((verify.parse_rat(c["u_hi"]) - verify.parse_rat(c["u_lo"])) *
                   (verify.parse_rat(c["chi_hi"]) - verify.parse_rat(c["chi_lo"])) for c in c_eq_area)
    require(tot_orig == tot_swap, "Equal-area test setup altered total area")
    expect_verification_error(
        lambda: verify.verify_piece_2d_partition_exact(p03_spec, c_eq_area),
        "partition_2d_equal_area_overlap_hole",
    )
    record("partition_2d_equal_area_overlap_hole")

    # 20..21. Global header corruptions (Coupled-Gram s_g < 2 and Kummer Rice tangent under-intercept):
    with tempfile.TemporaryDirectory() as tmpd:
        bad_man = copy.deepcopy(manifest)
        bad_man["s_gram"][0] = [199, 100]
        sp, mp, rp = write_temp_workspace(tmpd, spec, bad_man, res, shards)
        expect_verification_error(
            lambda: verify.verify_all(sp, mp, rp, cpp_path, check_hashes=False, check_sizes=False, quiet=True),
            "coupled_gram_s_below_2",
        )
    record("coupled_gram_s_below_2")

    with tempfile.TemporaryDirectory() as tmpd:
        bad_man = copy.deepcopy(manifest)
        bad_man["rho_a"][0] = [1, 2]  # 0.5 < sqrt(pi)/2 ~ 0.886227
        sp, mp, rp = write_temp_workspace(tmpd, spec, bad_man, res, shards)
        expect_verification_error(
            lambda: verify.verify_all(sp, mp, rp, cpp_path, check_hashes=False, check_sizes=False, quiet=True),
            "kummer_rice_under_intercept",
        )
    record("kummer_rice_under_intercept")

    # 22..26. Individual dual-certificate corruptions:
    sample_df = copy.deepcopy(next(c for c in all_certs if c["kind"] == "KAEP_DF"))
    sp_p_df = pieces_map[sample_df["piece_idx"]]
    sp_r_df = rows_map[sp_p_df["row_tag"]]
    rs_df = rsum_map[sp_p_df["row_tag"]]

    bad_c = copy.deepcopy(sample_df)
    bad_c["a3"] = [0, 1]
    expect_verification_error(
        lambda: verify.verify_cert_exact(bad_c, hdr_q, rs_df, sp_p_df, sp_r_df), "cert_nonpositive_a3"
    )
    record("cert_nonpositive_a3")

    bad_c = copy.deepcopy(sample_df)
    w0 = verify.parse_rat(bad_c["secA"]["w_FY"]) + Fraction(1, 1000000)
    bad_c["secA"]["w_FY"] = [w0.numerator, w0.denominator]
    expect_verification_error(
        lambda: verify.verify_cert_exact(bad_c, hdr_q, rs_df, sp_p_df, sp_r_df), "cert_sector_weights_not_unit"
    )
    record("cert_sector_weights_not_unit")

    # Topkis (T2) violation: pick a piece whose row has tilt2.b > 0 (e.g. P03 on 0.7000) and set w_blend = 1, mu_eff = mu0_2:
    sample_p03_df = copy.deepcopy(next(c for c in p03_certs if c["kind"] != "LOW_U_DF"))
    r03 = rows_map[p03_spec["row_tag"]]
    rs03 = rsum_map[p03_spec["row_tag"]]
    require(verify.parse_rat(r03["tilt2"]["b"]) > 0, "Expected tilt2.b > 0 on P03")
    sample_p03_df["w_blend"] = [1, 1]
    sample_p03_df["mu0_w"] = r03["tilt2"]["mu0"]
    sample_p03_df["b_w"] = r03["tilt2"]["b"]
    sample_p03_df["mug_w"] = r03["tilt2"]["mug"]
    sample_p03_df["C_cap_sq"] = [1, 100]
    sample_p03_df["x_cap"] = [2, 1]
    sample_p03_df["mu_eff"] = r03["tilt2"]["mu0"]  # Strictly exceeds max(mu0 - 2*b, mug)!
    expect_verification_error(
        lambda: verify.verify_cert_exact(sample_p03_df, hdr_q, rs03, p03_spec, r03), "cert_topkis_t2_violation"
    )
    record("cert_topkis_t2_violation")

    sample_low = copy.deepcopy(next(c for c in p03_certs if c["kind"] == "LOW_U_DF"))
    sample_low["u_hi"] = p03_spec["u_cap_hi"]
    expect_verification_error(
        lambda: verify.verify_cert_exact(sample_low, hdr_q, rs03, p03_spec, r03), "cert_low_u_df_inflated_uhi"
    )
    record("cert_low_u_df_inflated_uhi")

    bad_tail = copy.deepcopy(sample_df)
    bad_tail["a3"] = [1, 10 ** 12]
    a2l = verify.parse_rat(bad_tail["a2_lo"]) + Fraction(5)
    bad_tail["a2_lo"] = [a2l.numerator, a2l.denominator]
    expect_verification_error(
        lambda: verify.verify_cert_exact(bad_tail, hdr_q, rs_df, sp_p_df, sp_r_df), "cert_tail_dominance_falsified"
    )
    record("cert_tail_dominance_falsified")

    # 27. H6 structured-family gate rejects nonpositive min_theta_allow on any H7_ALLOW piece:
    bad_ps = copy.deepcopy(manifest["piece_summaries"])
    p03_s = next(ps for ps in bad_ps if ps["piece_idx"] == 3)
    p03_s["min_theta_allow"] = [0, 1]
    p03_s["counts_by_kind"]["H7_ALLOW"] = max(1, p03_s["counts_by_kind"]["H7_ALLOW"])
    expect_verification_error(
        lambda: verify.verify_h6_algebraic_and_structured(bad_ps, res), "h6_nonpositive_min_theta_rejected"
    )
    record("h6_nonpositive_min_theta_rejected")

    # 28. Live compiled C++17 `--verify-stream` rejects a falsified certificate stream:
    with tempfile.TemporaryDirectory() as tmpd:
        bin_path = os.path.join(tmpd, "certify_g80_h67")
        subprocess.run(
            [
                "c++", "-O3", "-std=c++17", "-ffp-contract=off", "-frounding-math",
                "-Wall", "-Wextra", "-Werror", "-pthread", cpp_path, "-o", bin_path,
            ],
            check=True,
        )
        # Take just 1 row (P03's row 0.7000) and 1 falsified KAEP_DF certificate (with mu_eff slashed so offset > 0!)
        one_row = [r for r in spec["rows"] if r["row_tag"] == sp_p_df["row_tag"]]
        f_cert = copy.deepcopy(sample_df)
        f_cert["mu_eff"] = [1, 10000000]  # Destroys negative budget offset so sup_U M(U) > 0!
        stream_path = os.path.join(tmpd, "bad_stream.txt")
        out_res = os.path.join(tmpd, "bad_res.json")
        with open(stream_path, "w", encoding="utf-8") as sf:
            sf.write(verify.emit_stream_text(manifest, one_row, [f_cert]))
        p_cpp_bad = subprocess.run(
            [bin_path, "--verify-stream", stream_path, out_res, "2", cpp_path, spec_path, man_path],
            capture_output=True, text=True, check=False,
        )
        require(p_cpp_bad.returncode != 0, "C++17 --verify-stream unexpectedly accepted falsified certificate")
    record("live_cpp_stream_rejects_corrupted_cert")

    # 29. Exp(1) Stein zero-expectation control rejects dropped-term buggy formula cm*(U^2 - cm)/(cm + U)^2:
    def buggy_stein_base(cm: Fraction, u_val: Fraction) -> Fraction:
        cp = cm + u_val
        return (cm * (u_val * u_val - cm)) / (cp * cp)

    expect_verification_error(
        lambda: verify.verify_stein_exp1_exact([Fraction(120)], base_fn=buggy_stein_base, check_algebra=True),
        "stein_exp1_buggy_algebra_rejected",
    )
    expect_verification_error(
        lambda: verify.verify_stein_exp1_exact([Fraction(120)], base_fn=buggy_stein_base, check_algebra=False),
        "stein_exp1_buggy_integral_rejected",
    )
    record("stein_exp1_buggy_formula_rejected")

    # 30. Master G80LC law-cap binding rejects any row Cj lowered below G80LC certified cap:
    bad_spec = copy.deepcopy(spec)
    cj0 = verify.parse_rat(bad_spec["rows"][0]["Cj"]) - Fraction(1, 1000000)
    bad_spec["rows"][0]["Cj"] = [cj0.numerator, cj0.denominator]
    expect_verification_error(
        lambda: verify.verify_cover_spec(bad_spec, pi_hi, rt_pi_hi), "g80lc_cap_under_certified_rejected"
    )
    record("g80lc_cap_under_certified_rejected")

    print(f"ALL {len(passed)} ADVERSARIAL & NEGATIVE CONTROLS PASSED.")


if __name__ == "__main__":
    run_all_controls()
