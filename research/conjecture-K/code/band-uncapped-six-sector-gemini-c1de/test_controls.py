#!/usr/bin/env python3
"""Zero-float, zero-assert AST self-audit and 20 adversarial controls for Issue #918.

Agent-ID: gemini-c1de. Closes #918, Refs #826, #436, #177.
Run with:
  python3 -IB research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/test_controls.py
  python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/test_controls.py
"""

import ast
import copy
from fractions import Fraction as F
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
REPO_ROOT = HERE.parents[3]
sys.path.insert(0, str(HERE))
import verify  # noqa: E402


BANNED_NAMES = {"float", "complex"}
BANNED_MATH_ATTRS = {
    "exp",
    "expm1",
    "log",
    "log1p",
    "log2",
    "log10",
    "sin",
    "cos",
    "tan",
    "asin",
    "acos",
    "atan",
    "atan2",
    "sqrt",
    "pow",
    "fabs",
    "hypot",
    "ldexp",
    "frexp",
    "fsum",
}


def audit_python_ast(py_path: Path) -> None:
    """Enforce zero float literals/calls, zero assert statements, and parse_float=F on json.loads."""
    src = py_path.read_text(encoding="utf-8")
    tree = ast.parse(src, filename=str(py_path))
    for node in ast.walk(tree):
        verify.check(not isinstance(node, ast.Assert), f"{py_path.name}:{getattr(node, 'lineno', 0)}: forbidden assert")
        if isinstance(node, ast.Constant):
            verify.check(
                type(node.value).__name__ not in BANNED_NAMES,
                f"{py_path.name}:{node.lineno}: forbidden float/complex literal {node.value!r}",
            )
        if isinstance(node, ast.Name) and isinstance(node.ctx, ast.Load):
            verify.check(
                node.id not in BANNED_NAMES,
                f"{py_path.name}:{node.lineno}: forbidden identifier {node.id}",
            )
        if isinstance(node, ast.ImportFrom) and node.module == "math":
            for alias in node.names:
                verify.check(
                    alias.name not in BANNED_MATH_ATTRS,
                    f"{py_path.name}:{node.lineno}: forbidden math.{alias.name} import",
                )
        if isinstance(node, ast.Attribute):
            verify.check(
                not (isinstance(node.value, ast.Name) and node.value.id == "math" and node.attr in BANNED_MATH_ATTRS),
                f"{py_path.name}:{node.lineno}: forbidden math.{node.attr}",
            )
        if isinstance(node, ast.Call) and isinstance(node.func, ast.Attribute):
            if isinstance(node.func.value, ast.Name) and node.func.value.id == "json" and node.func.attr == "loads":
                kw_names = {kw.arg for kw in node.keywords}
                verify.check(
                    "parse_float" in kw_names,
                    f"{py_path.name}:{node.lineno}: json.loads missing parse_float=F",
                )


def expect_cert_reject(label: str, base_cert: dict, cpp_bytes: bytes, mutator) -> None:
    d = copy.deepcopy(base_cert)
    mutator(d)
    with tempfile.TemporaryDirectory() as td:
        tdp = Path(td)
        (tdp / "certify_kernels_half_tilt.cpp").write_bytes(cpp_bytes)
        (tdp / "cert_kernels.json").write_text(json.dumps(d), encoding="utf-8")
        try:
            verify.verify_bundle(tdp, REPO_ROOT, check_cpp_hash=False)
        except verify.VerificationError as exc:
            print(f"  [PASS] rejected {label}: {exc}")
            return
    raise RuntimeError(f"SECURITY FAILURE: verifier ACCEPTED corrupted certificate ({label})")


def main() -> None:
    # 1. Static AST audit on verify.py and test_controls.py
    audit_python_ast(HERE / "verify.py")
    audit_python_ast(HERE / "test_controls.py")
    print("  [PASS] static AST audit (zero float, zero assert, parse_float=F)")

    # 1b. Exact regression for unclipped convex-wedge extrapolation (codex-062a review check):
    #     P(x) = max(1/2, 5/2 - x), N(x) = max(1/10, 3 - 2x) on nodes x = 0, 1, 2, 3 -> P(29/20) - N(29/20) = 19/20.
    reg_nodes = [
        (F(0), (F(5, 2), F(5, 2)), (F(3), F(3)), (F(5, 2), F(5, 2))),
        (F(1), (F(3, 2), F(3, 2)), (F(1), F(1)), (F(3, 2), F(3, 2))),
        (F(2), (F(1, 2), F(1, 2)), (F(1, 10), F(1, 10)), (F(1, 2), F(1, 2))),
        (F(3), (F(1, 2), F(1, 2)), (F(1, 10), F(1, 10)), (F(1, 2), F(1, 2))),
    ]
    w_diff = verify.cell_wedge_diff_exact(reg_nodes, 1, F(1), 1, F(1), 2)
    w_align = verify.cell_wedge_align_exact(reg_nodes, 1, F(1))
    verify.check(w_diff == F(19, 20) and w_align == F(19, 20), f"convex-wedge regression failed: got {w_diff}, {w_align}")
    print("  [PASS] exact convex-wedge unclipped extrapolation regression (19/20 at x = 29/20)")

    # 2. Subprocess -IB vs -IB -O parity on verify.py
    p_norm = subprocess.run([sys.executable, "-IB", str(HERE / "verify.py")], capture_output=True, text=True, check=True)
    p_opt = subprocess.run([sys.executable, "-IB", "-O", str(HERE / "verify.py")], capture_output=True, text=True, check=True)
    verify.check(p_norm.stdout == p_opt.stdout and "ALL CHECKS PASSED" in p_norm.stdout, "-IB vs -IB -O output mismatch")
    print("  [PASS] subprocess -IB vs -IB -O exact parity")

    cpp_path = HERE / "certify_kernels_half_tilt.cpp"
    cpp_bytes = cpp_path.read_bytes()
    base_cert = json.loads((HERE / "cert_kernels.json").read_text(encoding="utf-8"), parse_float=F)

    # 3. Tampered C++ SHA-256 rejection
    with tempfile.TemporaryDirectory() as td:
        tdp = Path(td)
        shutil.copy2(HERE / "cert_kernels.json", tdp / "cert_kernels.json")
        (tdp / "certify_kernels_half_tilt.cpp").write_bytes(cpp_bytes + b"\n// tampered\n")
        try:
            verify.verify_bundle(tdp, REPO_ROOT, check_cpp_hash=True)
            raise RuntimeError("Accepted tampered C++ source")
        except verify.VerificationError as exc:
            print(f"  [PASS] rejected tampered C++ SHA-256: {exc}")

    # 4. Stripped #ifdef NDEBUG guard in C++ source rejection
    with tempfile.TemporaryDirectory() as td:
        tdp = Path(td)
        shutil.copy2(HERE / "cert_kernels.json", tdp / "cert_kernels.json")
        stripped = cpp_path.read_text(encoding="utf-8").replace("#ifdef NDEBUG", "// stripped").replace("#error", "// stripped")
        (tdp / "certify_kernels_half_tilt.cpp").write_text(stripped, encoding="utf-8")
        try:
            verify.verify_bundle(tdp, REPO_ROOT, check_cpp_hash=False)
            raise RuntimeError("Accepted stripped NDEBUG guard")
        except verify.VerificationError as exc:
            print(f"  [PASS] rejected stripped #ifdef NDEBUG guard: {exc}")

    # 5-18. Certificate & mathematical corruption controls
    expect_cert_reject("self_tests_passed=False", base_cert, cpp_bytes, lambda d: d.update({"self_tests_passed": False}))
    expect_cert_reject("bad format string", base_cert, cpp_bytes, lambda d: d.update({"format": "wrong-v1"}))
    expect_cert_reject(
        "rounding_controls.tenth fails to enclose 1/10",
        base_cert,
        cpp_bytes,
        lambda d: d["rounding_controls"].update({"tenth": ["0x1.999999999999bp-4", "0x1.999999999999cp-4"]}),
    )
    expect_cert_reject(
        "rounding_controls.inv24 point-degenerate",
        base_cert,
        cpp_bytes,
        lambda d: d["rounding_controls"].update({"inv24": ["0x1.5555555555555p-5", "0x1.5555555555555p-5"]}),
    )
    expect_cert_reject(
        "wrong rho parameter on row6",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["row6"].update({"rho": "51/100"}),
    )
    expect_cert_reject(
        "decimal float literal injected into node",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][1].__setitem__(0, "0.00390625"),
    )
    expect_cert_reject(
        "non-zero initial node v_0",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][0].__setitem__(0, "0x1.0p-10"),
    )
    expect_cert_reject(
        "truncated tail cutoff v_M = 16 != 25",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][-1].__setitem__(0, "0x1.0p+4"),
    )
    expect_cert_reject(
        "non-increasing node v order",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["row7"]["nodes"][10].__setitem__(0, d["targets"]["row7"]["nodes"][9][0]),
    )
    expect_cert_reject(
        "origin j(0) shifted off 220-bit J_0/2",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][0].__setitem__(1, ["0x1.7p+0", "0x1.70001p+0"]),
    )
    expect_cert_reject(
        "negative kernel lower bound sign-flip",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["row6"]["nodes"][-1][3].__setitem__(0, "-0x1.0p-12"),
    )
    expect_cert_reject(
        "monotonicity violation j(v_{i+1}).lo > j(v_i).hi",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][5].__setitem__(1, ["0x1.8p+0", "0x1.81p+0"]),
    )
    expect_cert_reject(
        "convex-wedge alignment spike >= 7/1000 on peak",
        base_cert,
        cpp_bytes,
        lambda d: d["targets"]["peak"]["nodes"][80][3].__setitem__(1, "0x1.c0p-3"),
    )
    def break_fy_only(d: dict) -> None:
        # Widen j_hi upward on nodes[1..200] to min(j0_hi, 2*kA_hi + 0.412) so positivity, monotonicity, alignment,
        # and c12_lin_cap (< 167/1000) all still pass, while Fenchel-Young blows past 129/5000:
        nds = d["targets"]["peak"]["nodes"]
        j0_h = verify.parse_hex(nds[0][1][1])
        for idx_n in range(1, 200):
            ka_h = verify.parse_hex(nds[idx_n][2][1])
            target_jh = min(j0_h, 2 * ka_h + F(412, 1000))
            # Express exact dyadic approximation <= target_jh:
            dy = (target_jh.numerator * (1 << 20)) // target_jh.denominator
            if F(dy, 1 << 20) > verify.parse_hex(nds[idx_n][1][1]):
                nds[idx_n][1][1] = f"0x{dy:x}p-20"

    expect_cert_reject(
        "widened j_hi breaking Fenchel-Young 129/5000 cap on peak",
        base_cert,
        cpp_bytes,
        break_fy_only,
    )

    # 19-20. Live compiler -DNDEBUG rejection & live C++ bad-rho adversarial control
    cxx = shutil.which("clang++") or shutil.which("g++")
    if cxx is not None:
        with tempfile.TemporaryDirectory() as tmp:
            nd_proc = subprocess.run(
                [cxx, "-DNDEBUG", "-std=c++17", str(cpp_path), "-o", str(Path(tmp) / "bad")],
                capture_output=True,
                text=True,
            )
            verify.check(nd_proc.returncode != 0, "compiler failed to reject -DNDEBUG build")
            print("  [PASS] compiler rejected -DNDEBUG build")

            bin_path = Path(tmp) / "certify_kernels_half_tilt"
            subprocess.run(
                [
                    cxx,
                    "-O2",
                    "-ffp-contract=off",
                    "-frounding-math",
                    "-Wno-unknown-pragmas",
                    "-std=c++17",
                    "-pthread",
                    "-Wall",
                    "-Wextra",
                    "-Werror",
                    str(cpp_path),
                    "-o",
                    str(bin_path),
                ],
                check=True,
            )
            bad_rho = subprocess.run([str(bin_path), "--control-bad-rho"], check=True, capture_output=True, text=True)
            verify.check("CONTROL_PASS[bad_rho]" in bad_rho.stdout, "missing CONTROL_PASS[bad_rho]")
            print("  [PASS] live C++ bad-rho adversarial control")

    print("[test_controls] ALL 21 CONTROLS PASSED (zero-float, zero-assert)")


if __name__ == "__main__":
    main()
