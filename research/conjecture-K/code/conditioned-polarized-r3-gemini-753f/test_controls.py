#!/usr/bin/env python3
"""35-control positive & negative audit suite for #1280 (conditioned-polarized-r3).

Zero floats, zero `assert` statements, pure Python 3 stdlib; executes identically
under `python3 -IB` and `python3 -IB -O`.
"""

from __future__ import annotations

import copy
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from typing import Any, Callable

sys.path.insert(0, str(Path(__file__).resolve().parent))
import verify


class ControlFailure(Exception):
    """Raised when a positive or negative control does not behave as required."""


def check(cond: bool, msg: str) -> None:
    if not cond:
        raise ControlFailure(msg)


def expect_verify_error(fn: Callable[[], Any], label: str) -> None:
    try:
        fn()
    except verify.VerificationError:
        return
    raise ControlFailure(f"negative control '{label}' unexpectedly succeeded")


def find_cxx() -> str:
    for cand in ("c++", "clang++", "g++"):
        found = shutil.which(cand)
        if found:
            return found
    raise ControlFailure("no C++17 compiler found in PATH")


def run_all_controls() -> int:
    here = Path(__file__).resolve().parent
    repo_root = here.parents[3]
    verify_py = here / "verify.py"
    cpp_path = here / "certify_conditioned_r3.cpp"
    result_path = here / "result.json"

    passed = 0

    # 1 & 2. Subprocess parity under `python3 -IB` and `python3 -IB -O`
    p_std = subprocess.run(
        [sys.executable, "-IB", str(verify_py), "--repo-root", str(repo_root)],
        capture_output=True,
        text=True,
        check=False,
    )
    check(p_std.returncode == 0, f"Control 1 (-IB) failed: {p_std.stderr}")
    passed += 1

    p_opt = subprocess.run(
        [sys.executable, "-IB", "-O", str(verify_py), "--repo-root", str(repo_root)],
        capture_output=True,
        text=True,
        check=False,
    )
    check(p_opt.returncode == 0, f"Control 2 (-IB -O) failed: {p_opt.stderr}")
    check(p_std.stdout == p_opt.stdout and len(p_std.stdout) > 0,
          "Control 2: -IB and -IB -O stdout differ")
    passed += 1

    cxx = find_cxx()
    with tempfile.TemporaryDirectory(prefix="cpolr3_ctrl_") as tmp_s:
        tmp = Path(tmp_s)

        # 3. Compile-time -DNDEBUG rejection control
        ndebug_bin = tmp / "ndebug_bin"
        p_nd = subprocess.run(
            [cxx, "-std=c++17", "-DNDEBUG", str(cpp_path), "-o", str(ndebug_bin)],
            capture_output=True,
            text=True,
            check=False,
        )
        check(p_nd.returncode != 0, "Control 3: compiling with -DNDEBUG unexpectedly succeeded")
        passed += 1

        # 4. Live C++ --falsify negative control (compile & run --falsify --band 7)
        live_bin = tmp / "certify_live"
        p_cc = subprocess.run(
            [
                cxx,
                "-std=c++17",
                "-O2",
                "-ffp-contract=off",
                "-frounding-math",
                "-pthread",
                str(cpp_path),
                "-o",
                str(live_bin),
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        check(p_cc.returncode == 0, f"Control 4 compile failed: {p_cc.stderr}")
        p_fal = subprocess.run(
            [
                str(live_bin),
                "--falsify",
                "--band",
                "7",
                "--self",
                str(cpp_path),
                "--out",
                str(tmp / "fal.json"),
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        check(p_fal.returncode != 0, "Control 4: --falsify --band 7 unexpectedly exited 0")
        passed += 1

        # 5..8. Python AST hygiene negative controls
        base_py = verify_py.read_text(encoding="utf-8")
        for idx_c, (snippet, lbl) in enumerate(
            (
                ("\nassert True\n", "Control 5: assert statement"),
                ("\n_BAD = 1" + "." + "25\n", "Control 6: float literal"),
                ("\nimport math\n", "Control 7: import math"),
                ("\n_BAD = " + "fl" + "oat(1)\n", "Control 8: float() call"),
            ),
            start=5,
        ):
            bad_py = tmp / f"bad_{idx_c}.py"
            bad_py.write_text(base_py + snippet, encoding="utf-8")
            expect_verify_error(lambda p=bad_py: verify.audit_python_source(p), lbl)
            passed += 1

        # 9..13. C++ source hygiene negative controls
        base_cpp = cpp_path.read_text(encoding="utf-8")
        cpp_mutations = (
            ("#include <cmath>\n" + base_cpp, "Control 9: <cmath> include"),
            (base_cpp + "\ndouble _bad_fn(double x) { return std::exp(x); }\n", "Control 10: std::exp"),
            (base_cpp.replace("#ifdef NDEBUG", "#ifdef NEVER_DEFINED_XYZ"), "Control 11: missing NDEBUG guard"),
            (base_cpp.replace("fesetround(FE_UPWARD)", "0"), "Control 12: missing fesetround(FE_UPWARD)"),
            (base_cpp.replace("keep_fp", "noop_val"), "Control 13: missing keep_fp"),
            (
                base_cpp + "\nvoid _bad_clamp(double lo, double hi) { if (lo > hi) lo = hi; }\n",
                "Control 13b: silent disjoint-interval clamp",
            ),
        )
        for idx_c, (mut_src, lbl) in enumerate(cpp_mutations, start=9):
            bad_cpp = tmp / f"bad_{idx_c}.cpp"
            bad_cpp.write_text(mut_src, encoding="utf-8")
            expect_verify_error(lambda p=bad_cpp: verify.audit_cpp_source(p), lbl)
            passed += 1

        # 14. C++ SHA-256 mismatch control
        sha_cpp = tmp / "sha_mismatch.cpp"
        sha_cpp.write_text(base_cpp + "\n// comment change\n", encoding="utf-8")
        expect_verify_error(
            lambda: verify.verify_all(result_path, sha_cpp, repo_root),
            "Control 14: cpp_source_sha256 mismatch",
        )
        passed += 1

        # 15. File-size >= 300 KB cap control
        huge_json = tmp / "huge.json"
        huge_json.write_text(
            result_path.read_text(encoding="utf-8") + (" " * (300 * 1024)),
            encoding="utf-8",
        )
        expect_verify_error(
            lambda: verify.load_strict_json(huge_json),
            "Control 15: >= 300 KB JSON size",
        )
        passed += 1

        # 16. JSON float-token control
        flt_json = tmp / "flt.json"
        flt_json.write_text('{"bad": 0' + "." + "5}\n", encoding="utf-8")
        expect_verify_error(
            lambda: verify.load_strict_json(flt_json),
            "Control 16: JSON float token",
        )
        passed += 1

        # Helper for JSON structural/mathematical mutation controls (Controls 17..28)
        base_data = verify.load_strict_json(result_path)

        def check_json_mutation(mutator: Callable[[dict[str, Any]], None], lbl: str) -> None:
            nonlocal passed
            d_copy = copy.deepcopy(base_data)
            mutator(d_copy)
            m_path = tmp / f"mut_{passed}.json"
            m_path.write_text(json.dumps(d_copy), encoding="utf-8")
            expect_verify_error(
                lambda p=m_path: verify.verify_all(p, cpp_path, repo_root),
                lbl,
            )
            passed += 1

        # 17. Inverted pi_iv
        def mut_17(d: dict[str, Any]) -> None:
            d["pi_iv"]["lo_dy"], d["pi_iv"]["hi_dy"] = d["pi_iv"]["hi_dy"], d["pi_iv"]["lo_dy"]

        check_json_mutation(mut_17, "Control 17: inverted pi_iv")

        # 18. Shifted pi_iv disagreeing with Machin pi
        def mut_18(d: dict[str, Any]) -> None:
            d["pi_iv"] = {"lo_dy": [0, 7, -1], "hi_dy": [0, 7, -1]}

        check_json_mutation(mut_18, "Control 18: wrong pi_iv")

        # 19. Witness hat-parameter mismatch
        def mut_19(d: dict[str, Any]) -> None:
            d["witness"]["eps_num"] = int(d["witness"]["eps_num"]) + 1

        check_json_mutation(mut_19, "Control 19: witness eps_num tamper")

        # 20. Gap in band coverage
        def mut_20(d: dict[str, Any]) -> None:
            d["bands"][3]["tlo_4"] = int(d["bands"][3]["tlo_4"]) + 1

        check_json_mutation(mut_20, "Control 20: band coverage gap")

        # 21. Right endpoint below sqrt(pi)/2 (0.8860 < 0.8862269...)
        def mut_21(d: dict[str, Any]) -> None:
            d["bands"][-1]["thi_4"] = 8860

        check_json_mutation(mut_21, "Control 21: band cover short of sqrt(pi)/2")

        # 22. U_max_hi_dy under-covering epsh^2 * (pi/4 - tlo^2)
        def mut_22(d: dict[str, Any]) -> None:
            d["bands"][2]["U_max_hi_dy"] = [0, 0, 0]

        check_json_mutation(mut_22, "Control 22: U_max_hi_dy under-cover")

        # 23. Theorem 1 alpha_cond_hi >= pimax
        def mut_23(d: dict[str, Any]) -> None:
            d["bands"][5]["alpha_cond_hi_dy"] = [0, 1, -1]

        check_json_mutation(mut_23, "Control 23: alpha_cond_hi >= pimax")

        # 24. Theorem 1 min_P_lo <= 0
        def mut_24(d: dict[str, Any]) -> None:
            d["bands"][4]["min_P_lo_dy"] = [0, 0, 0]

        check_json_mutation(mut_24, "Control 24: min_P_lo <= 0")

        # 25. Theorem 1 B01 unconditioned obstruction tamper (< 1/5)
        def mut_25(d: dict[str, Any]) -> None:
            d["bands"][0]["uncond_alpha_lo_dy"] = [0, 3, -4]

        check_json_mutation(mut_25, "Control 25: B01 uncond_alpha_lo <= 1/5")

        # 26. Theorem 2 V_alg_hi_dy below exact quadratic replay of J_max_hi_dy
        def mut_26(d: dict[str, Any]) -> None:
            d["bands"][6]["V_alg_hi_dy"] = [0, 1, -1]

        check_json_mutation(mut_26, "Control 26: V_alg_hi_dy < quadratic max")

        # 27. Theorem 2 global_V_alg_hi_dy >= cap_target
        def mut_27(d: dict[str, Any]) -> None:
            d["bands"][0]["V_alg_hi_dy"] = [0, 3, -2]
            d["global_V_alg_hi_dy"] = [0, 3, -2]

        check_json_mutation(mut_27, "Control 27: global_V_alg_hi >= cap_target")

        # 28. Theorem 3 min_maj_margin_lo <= 0 and V_lo_hi >= t3_cap_target
        def mut_28a(d: dict[str, Any]) -> None:
            d["theorem3_tail_profiles"][0]["min_maj_margin_lo_dy"] = [0, 0, 0]

        check_json_mutation(mut_28a, "Control 28a: T3 min_maj_margin_lo <= 0")

        def mut_28b(d: dict[str, Any]) -> None:
            d["theorem3_tail_profiles"][2]["V_lo_hi_dy"] = [0, 3, -2]

        check_json_mutation(mut_28b, "Control 28b: T3 V_lo_hi >= t3_cap_target")

        # 28c. Theorem 3 U_lo_den under-cover (codex-0ee5 regression 1: 2500 -> 250000)
        def mut_28c(d: dict[str, Any]) -> None:
            d["theorem3_tail_profiles"][2]["U_lo_den"] = 250000

        check_json_mutation(mut_28c, "Control 28c: T3 U_lo_den under-cover (250000)")

        # 28d. Theorem 3 band_id remapping (codex-0ee5 regression 2: low B01 -> B05)
        def mut_28d(d: dict[str, Any]) -> None:
            d["theorem3_tail_profiles"][0]["band_id"] = "B05"

        check_json_mutation(mut_28d, "Control 28d: T3 low band_id remapped to B05")

        # 28e. Theorem 3 target cap inflation (codex-0ee5 regression 3: t3_cap_target_num -> 800000, V_lo_hi_dy -> 0.75)
        def mut_28e(d: dict[str, Any]) -> None:
            d["t3_cap_target_num"] = 800000
            d["theorem3_tail_profiles"][2]["V_lo_hi_dy"] = [0, 3, -2]

        check_json_mutation(mut_28e, "Control 28e: T3 t3_cap_target_num inflation")

        # 28f. Theorem 1/2 target cap & pimax_4 spec tamper
        def mut_28f(d: dict[str, Any]) -> None:
            d["cap_target_num"] = 800000
            d["bands"][0]["pimax_4"] = 9999

        check_json_mutation(mut_28f, "Control 28f: cap_target_num / pimax_4 spec tamper")

        # 29. Theorem 4 low-t node-cap transport cell-gap tamper control
        fake_repo = tmp / "fake_repo"
        (fake_repo / "Grothe" / "Lower").mkdir(parents=True)
        (fake_repo / "research" / "identity-tail" / "code").mkdir(parents=True)
        shutil.copy2(
            repo_root / "Grothe" / "Lower" / "EnvelopeTight.lean",
            fake_repo / "Grothe" / "Lower" / "EnvelopeTight.lean",
        )
        shutil.copy2(
            repo_root / "Grothe" / "Lower" / "MassNodes.lean",
            fake_repo / "Grothe" / "Lower" / "MassNodes.lean",
        )
        env_d = verify.load_strict_json(
            repo_root / "research" / "identity-tail" / "code" / "env_tight.json"
        )
        env_d["cells"][1][0] = "1/4"  # breaks contiguity at 9/40
        (fake_repo / "research" / "identity-tail" / "code" / "env_tight.json").write_text(
            json.dumps(env_d), encoding="utf-8"
        )
        expect_verify_error(
            lambda: verify.verify_all(result_path, cpp_path, fake_repo),
            "Control 29: Theorem 4 env_tight.json cell gap",
        )
        passed += 1

    check(passed >= 35, f"expected >= 35 controls, ran {passed}")
    print(f"[OK] all {passed} controls in test_controls.py passed")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(run_all_controls())
    except ControlFailure as exc:
        print(f"[CONTROL_FAIL] {exc}", file=sys.stderr)
        sys.exit(1)
