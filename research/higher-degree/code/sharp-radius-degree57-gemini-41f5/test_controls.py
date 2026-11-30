#!/usr/bin/env python3
"""Adversarial mutation and negative-control suite for sharp-radius-degree57-gemini-41f5.

Agent-ID: gemini-41f5 (Issue #1024).

Run with:
    python3 -IB -O research/higher-degree/code/sharp-radius-degree57-gemini-41f5/test_controls.py

Zero floats, zero asserts, Python 3 standard library only.
"""

from fractions import Fraction as F
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import verify as V


def expect_failure(label: str, fn) -> None:
    try:
        fn()
    except ArithmeticError:
        return
    raise ArithmeticError(f"CONTROL FAILURE: mutation '{label}' was NOT rejected")


def main() -> None:
    # Baseline full verification must pass first:
    V.run_all(verbose=False)
    pi_lo, pi_hi = V.machin_pi_bracket()
    checks = 0

    # 1. AST hygiene controls: must reject float literals, float(), Decimal, assert, math.pi
    for bad_label, bad_code in (
        ("float literal", "x = 0.5\n"),
        ("float call", "x = float(1)\n"),
        ("assert statement", "assert True\n"),
        ("decimal import", "import decimal\n"),
        ("math.pi import", "from math import pi\n"),
        ("bare math import", "import math\n"),
    ):
        expect_failure(f"AST {bad_label}", lambda c=bad_code, l=bad_label: V.check_source_ast(c, l))
        checks += 1

    # 2. One-step-past-cutoff controls for all 7 games in 4.18(a):
    scale8 = 10 ** 8
    for name, e, eta, target, n8 in V.GAMES:
        t_over = F(n8 + 1, scale8)

        def _over_418a(e_=e, eta_=eta, tgt_=target, t_=t_over):
            _, hi = V.direct_418a_interval(e_, eta_, t_, pi_lo, pi_hi)
            V.require(hi < tgt_, "expected 4.18(a) failure")

        expect_failure(f"4.18(a) +1e-8 {name}", _over_418a)
        checks += 1

    # 3. One-step-past-cutoff controls for 4.18(e) Parseval and MassNodes:
    nu = V.CARRIER * V.CARRIER
    for name, e, eta, target, exp_n in (
        ("gC",  F(39, 50),  F(779, 10000),  F(500, 701),   45785645),
        ("g80", F(4, 5),    F(341, 2500),   F(1000, 1403), 38586975),
        ("g81", F(81, 100), F(819, 5000),   F(1000, 1403), 34113512),
        ("g82", F(41, 50),  F(97, 500),     F(1000, 1403), 28196366),
        ("g83", F(83, 100), F(2241, 10000), F(1000, 1403), 19813402),
    ):
        expect_failure(
            f"4.18(e) Parseval +1e-8 {name}",
            lambda e_=e, eta_=eta, tgt_=target, n_=exp_n + 1: V.check_linear_ellipse_cutoff(
                e_, eta_, tgt_, e_ - eta_, eta_, nu, nu, pi_lo, pi_hi, n_, scale8, "ctrl"
            ),
        )
        checks += 1

    mass_expected = (
        ("gC",  45678124),
        ("g80", 39251814),
        ("g81", 35661390),
        ("g82", 31395329),
        ("g83", 26333331),
        ("g84", 19766060),
        ("gA",  10403221),
    )
    game_map = {g[0]: g for g in V.GAMES}
    for name, exp_n in mass_expected:
        _, e, eta, target, _ = game_map[name]
        w_m = e - eta * V.EPSH / V.MASSC
        off_m = eta * (1 + V.MASSS / V.MASSC)
        expect_failure(
            f"4.18(e) MassNodes +1e-8 {name}",
            lambda e_=e, eta_=eta, tgt_=target, w_=w_m, o_=off_m, n_=exp_n + 1:
                V.check_linear_ellipse_cutoff(
                    e_, eta_, tgt_, w_, o_, nu, nu, pi_lo, pi_hi, n_, scale8, "ctrl"
                ),
        )
        checks += 1

    # 4. One-step-past-cutoff controls for 4.18(e) Bernstein sixth-moment:
    for label, e, eta, target, shift, n8, tangent in (
        ("gC",  F(39, 50),  F(779, 10000),  F(500, 701),   V.SHIFT_STD,  46112719, F(707107, 500000)),
        ("g80", F(4, 5),    F(341, 2500),   F(1000, 1403), V.SHIFT_STD,  39609318, F(1648457, 1000000)),
        ("g80*",F(4, 5),    F(341, 2500),   F(1000, 1403), F(14, 125),   39611117, F(83177, 50000)),
        ("g81", F(81, 100), F(819, 5000),   F(1000, 1403), V.SHIFT_STD,  35705912, F(843019, 500000)),
        ("g82", F(41, 50),  F(97, 500),     F(1000, 1403), V.SHIFT_STD,  30785055, F(430937, 250000)),
        ("g83", F(83, 100), F(2241, 10000), F(1000, 1403), V.SHIFT_STD,  24421493, F(879883, 500000)),
        ("g84", F(21, 25),  F(319, 1250),   F(1000, 1403), V.SHIFT_STD,  14568941, F(1795337, 1000000)),
    ):
        expect_failure(
            f"4.18(e) Bernstein +1e-8 {label}",
            lambda e_=e, eta_=eta, tgt_=target, sh_=shift, t_=F(n8 + 1, scale8), tg_=tangent:
                V.certify_clipping_sixth(e_, eta_, tgt_, sh_, nu, pi_hi, t_, tg_),
        )
        checks += 1

    # 5. Shift monotonicity guard control (reject shift violating e - eta - eta*(1 + 2*shift) > 0):
    expect_failure(
        "shift monotonicity violation on g84",
        lambda: V.certify_clipping_sixth(
            F(21, 25), F(319, 1250), F(1000, 1403), F(3, 5), nu, pi_hi, F(1, 10), F(17, 10)
        ),
    )
    checks += 1

    # 6. Bernstein nonpositive polynomial control (quartic (v^2 - 1)^2 touches 0 at v = 1 in [0, 4]):
    co_touch_zero = [F(1), F(0), F(-2), F(0), F(1)]
    bern_touch_zero = [
        sum(
            co_touch_zero[k] * (4 ** k) * F(V.comb(j, k), V.comb(4, k))
            for k in range(j + 1)
        )
        for j in range(5)
    ]
    expect_failure(
        "Bernstein quartic with interior root v=1",
        lambda: V.bernstein_subdivide_positive(bern_touch_zero),
    )
    checks += 1

    # 7. 4.18j purely-remote and 4.46 one-step-past-cutoff controls:
    e_c, eta_c, target_c = F(39, 50), F(779, 10000), F(500, 701)
    expect_failure(
        "4.18j purely-remote +1e-6 (0.617689)",
        lambda: V.check_linear_ellipse_cutoff(
            e_c, eta_c, target_c, e_c - eta_c, eta_c, F(1), F(1),
            pi_lo, pi_hi, 617689, 10 ** 6, "ctrl",
        ),
    )
    checks += 1
    expect_failure(
        "4.46 (A) +1e-4 (0.4204)",
        lambda: V.check_linear_ellipse_cutoff(
            e_c, eta_c, target_c, e_c - eta_c, eta_c, F(2) / pi_hi, F(2) / pi_lo,
            pi_lo, pi_hi, 4204, 10 ** 4, "ctrl",
        ),
    )
    checks += 1
    w_mc = e_c - eta_c * V.EPSH / V.MASSC
    off_mc = eta_c * (1 + V.MASSS / V.MASSC)
    expect_failure(
        "4.46 (B) +1e-4 (0.4231)",
        lambda: V.check_linear_ellipse_cutoff(
            e_c, eta_c, target_c, w_mc, off_mc, F(2) / pi_hi, F(2) / pi_lo,
            pi_lo, pi_hi, 4231, 10 ** 4, "ctrl",
        ),
    )
    checks += 1

    # 8. Swapped pi bracket control:
    expect_failure(
        "swapped pi bracket in 4.18j",
        lambda: V.check_418j_and_446(pi_hi, pi_lo),
    )
    checks += 1

    print(f"ALL {checks} ADVERSARIAL & NEGATIVE CONTROLS PASSED (under -IB -O).")


if __name__ == "__main__":
    main()
    sys.exit(0)
