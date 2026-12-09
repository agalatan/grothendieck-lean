#!/usr/bin/env python3
"""Adversarial positive, negative, tamper, and live C++17 --falsify test suite for
PENT (Closes #1265; Refs #453, #177, #1264; STATUS.md row 4.69).

Agent-ID: gemini-753f

Run with:
    python3 -IB research/higher-degree/code/polarized-entropy-h8-gemini-753f/test_controls.py
    python3 -IB -O research/higher-degree/code/polarized-entropy-h8-gemini-753f/test_controls.py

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
    with tempfile.TemporaryDirectory(prefix="pent_tamper_") as tmpd:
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
    with tempfile.TemporaryDirectory(prefix="pent_json_") as tmpd:
        jp = Path(tmpd) / "bad.json"
        jp.write_text('{"a": 0' + '.25}', encoding="utf-8")
        must_fail(lambda: V.load_json_strict(jp), "C06 JSON float token")
    passed += 1

    # C07-C10: C++17 zero-libm static audit negative controls:
    cpp_path = HERE / "certify_polarized_entropy_h8.cpp"
    cpp_src = cpp_path.read_text(encoding="utf-8")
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

    # C11-C16: Live C++17 compile-time -DNDEBUG, nm -u audit, and all 4 --falsify runs:
    with tempfile.TemporaryDirectory(prefix="pent_cpp_ctrl_") as tmpd:
        bin_path = Path(tmpd) / "certify_polarized_entropy_h8"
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
                sym = line.strip().lstrip("_").split("@")[0]
                V.check(sym != bs and not sym.startswith(bs + "$"), f"C12 forbidden symbol {sym}")
        passed += 1

        # C13-C16: All 4 live --falsify controls:
        falsify_cases = [
            ("C13", "bad_origin_ellipsoid", "Gamma_ent >= C_quad"),
            ("C14", "bad_psi5_deficit_sign", "J_{Psi,j}(A) > 0"),
            ("C15", "bad_p27_room", "positive slack failed"),
            ("C16", "bad_k_deficit_tail", "tail allowance < 1e-4 failed"),
        ]
        for cid, mode, tok in falsify_cases:
            proc = subprocess.run([str(bin_path), "--falsify", mode], capture_output=True, text=True)
            out_all = proc.stdout + "\n" + proc.stderr
            V.check(proc.returncode != 0 and tok in out_all, f"{cid} --falsify {mode} did not trip `{tok}`")
            passed += 1

    # C17-C30: Receipt tamper controls across Gates 0-5:
    base = V.load_json_strict(HERE / "result.json")

    run_tampered_json(
        base,
        lambda d: d.__setitem__("cpp_source_sha256", "0" * 64),
        "C17 tampered cpp_source_sha256",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["pi_iv"].__setitem__("lo_dy", frac_to_dyadic(F(25, 8))),
        "C18 unsound pi_iv lower bound",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem1_2_rows"][0].__setitem__("C_star_g80lc_dy", frac_to_dyadic(F(11, 8))),
        "C19 G80LC C_star cross-binding tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem1_2_rows"][5].__setitem__("mu5_lo_h8gen_dy", frac_to_dyadic(F(5, 2))),
        "C20 H8GEN mu5_lo cross-binding tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem1_2_rows"][13].__setitem__("Gamma_ent_hi_dy", frac_to_dyadic(F(2))),
        "C21 Gamma_ent below C_quad tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem1_2_rows"][7].__setitem__("J_psi_min_lo_050_dy", [0, 0, 0]),
        "C22 Theorem 2 zero J_psi_min_lo tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem1_2_rows"][7]["psi5_d4_0_iv"].__setitem__("hi_dy", frac_to_dyadic(F(1, 16))),
        "C23 Theorem 2 positive Psi_5^(4)(0) tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem3_p27_bathtub"]["gc_nodes_iv"][16].__setitem__("lo_dy", frac_to_dyadic(F(15, 16))),
        "C24 P27 gc_nodes_iv disagrees with pure-Fraction erfc",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem3_p27_bathtub"].__setitem__("k_star_42", 100),
        "C25 P27 k_star_42 premature mass cutoff",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem3_p27_bathtub"]["slabs"][1].__setitem__(
            "u_lo_dy",
            frac_to_dyadic(V.dyadic_to_frac(d["theorem3_p27_bathtub"]["slabs"][1]["u_lo_dy"]) + F(1, 1048576)),
        ),
        "C26 P27 u-slab gap tamper",
    )
    passed += 1

    def break_monotone_k(d: dict) -> None:
        arr = d["theorem3_p27_bathtub"]["slabs"][2]["K_mon_hi_dy"]
        v0 = V.dyadic_to_frac(arr[0])
        arr[1] = frac_to_dyadic(v0 + F(1, 1024))

    run_tampered_json(base, break_monotone_k, "C27 P27 non-monotone K_mon_hi tamper")
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem3_p27_bathtub"]["slabs"][4].__setitem__("lhs_ub_dy", frac_to_dyadic(F(1, 4096))),
        "C28 P27 under-stated Bathtub integral lhs_ub tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem4_conjecture_k"][0]["JK_origin_1d_iv"].__setitem__("lo_dy", frac_to_dyadic(F(99))),
        "C29 Conjecture K J_K(0) 1D vs Jet4 disagreement tamper",
    )
    passed += 1

    run_tampered_json(
        base,
        lambda d: d["theorem4_conjecture_k"][2]["bands"][4].__setitem__("eps_Q_tail_hi_dy", frac_to_dyadic(F(1, 8))),
        "C30 Conjecture K >= 1 ppm tail allowance tamper",
    )
    passed += 1

    print(f"[OK] {passed}/30 PENT adversarial positive, negative, tamper, and live C++ --falsify controls passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
