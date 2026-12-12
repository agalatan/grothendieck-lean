# research/upper-channels/code/fine-reflected-gemini-753f/test_controls.py
"""Positive and negative tamper controls for the 11.8 upper-bound verifier (-O safe)."""

from array import array
import copy
from pathlib import Path
import sys
import tempfile

from flint import acb, arb, ctx, fmpq as Q

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import check
import check_prefix


def expect_fail(fn, label):
    try:
        fn()
    except ArithmeticError:
        return
    raise RuntimeError(f"negative control did not fail: {label}")


def run_controls():
    ctx.prec = 160
    # 1. Positive baseline on transform error budgets, quartic contours, reflected contours & transfer budgets.
    check.check_errors()
    check.verify_quartic_contours(check.DATA)

    fast_q = Q(check.DATA["first"], check.R_DEN)
    a_det = check.contour_det(fast_q, check.FAST, check.SMALL)
    det_cap = Q(check.BUDGETS["refl_det_num"], 10**6)
    for r_i in check.DATA["r"]:
        rq = Q(r_i, check.R_DEN)
        b_det = check.contour_det(rq, check.SLOW, check.SMALL)
        check.require(a_det * b_det < det_cap)
        check.contour_det(rq, check.ALPHA_LARGE, check.LARGE)

    b = check.BUDGETS
    check.check_hardy_rat(
        check.ORD_REFL,
        check.SMALL,
        det_cap * Q(b["refl_energy_num"], 10**12),
        Q(b["refl_res_tail"], check.S),
    )
    growth = fast_q * check.LARGE + (1 - fast_q) * check.LARGE**3
    check.check_hardy_rat(
        check.ORD_REFL,
        check.LARGE,
        79 * growth**check.DEG_REFL,
        Q(b["refl_poly_tail"], check.S),
    )

    a_nom = arb(Q(b["linear_floor"] + 500, check.S))
    loss_nom = arb(Q(b["loss_ceil"] - 500, check.S))
    rt_cap = Q(b["refl_tail"], check.S)
    check.verify_transfer_budgets(a_nom, loss_nom, check.DATA["w_ints"], rt_cap, b)

    # 2. Negative controls on map.json invariants.
    bad_p = copy.deepcopy(check.DATA)
    bad_p["p_ints"][0] += check.D
    expect_fail(lambda: check.verify_quartic_contours(bad_p), "p_ints l1 mass > 1")

    bad_q0 = copy.deepcopy(check.DATA)
    bad_q0["q_ints"][0] = 1
    expect_fail(lambda: check.verify_quartic_contours(bad_q0), "q_ints[0] != 0")

    bad_q_mass = copy.deepcopy(check.DATA)
    bad_q_mass["q_ints"][1] -= check.D
    expect_fail(lambda: check.verify_quartic_contours(bad_q_mass), "q_ints l1 mass > 1")

    bad_pyth = copy.deepcopy(check.DATA)
    bad_pyth["cell_params"][0] += 1
    expect_fail(lambda: check.verify_quartic_contours(bad_pyth), "non-Pythagorean cell_params")

    # 3. Negative controls on transform error and 128-bit overflow bounds.
    expect_fail(lambda: check.check_errors(n_main=2100), "n_main > 1920 overflow guard")
    expect_fail(lambda: check.check_errors(nref=10001), "nref > 10000 guard")

    # 4. Negative controls on reflected disk and Hardy tail inequalities.
    expect_fail(
        lambda: check.contour_det(fast_q, check.FAST, Q(10006, 10**4)),
        "small circle a - b >= 1",
    )
    expect_fail(
        lambda: check.contour_det(Q(18580, check.R_DEN), Q(9, 10), check.SMALL),
        "slow rate disk derivative violation at alpha=0.9",
    )
    expect_fail(
        lambda: check.check_hardy_rat(
            check.ORD_REFL,
            check.SMALL,
            det_cap * Q(b["refl_energy_num"], 10**12),
            Q(1, check.S),
        ),
        "deflated small-circle Hardy tail limit",
    )

    # 5. Negative controls on the three quartic operator contour tests.
    ct, st = arb(Q(3, 5)), arb(Q(4, 5))
    check.require(
        not check.contour_test(
            arb(Q(42, 100)), arb(Q(1, 10)), 1, ct, st, acb(0), acb(0), acb(0)
        )
    )
    check.require(
        not check.contour_test(
            arb(Q(42, 100)), arb(Q(2, 1)), 3, ct, st, acb(2), acb(0), acb(2)
        )
    )

    # 6. Negative controls on mixture weights and transfer inequalities.
    bad_w_sum = list(check.DATA["w_ints"])
    bad_w_sum[0] += 1
    expect_fail(
        lambda: check.verify_transfer_budgets(a_nom, loss_nom, bad_w_sum, rt_cap, b),
        "w_ints sum != D",
    )
    bad_w_zero = list(check.DATA["w_ints"])
    bad_w_zero[1] += bad_w_zero[0]
    bad_w_zero[0] = 0
    expect_fail(
        lambda: check.verify_transfer_budgets(a_nom, loss_nom, bad_w_zero, rt_cap, b),
        "zero channel weight",
    )
    expect_fail(
        lambda: check.verify_transfer_budgets(
            arb(Q(b["linear_floor"] - 10, check.S)), loss_nom, check.DATA["w_ints"], rt_cap, b
        ),
        "linear term below floor",
    )
    expect_fail(
        lambda: check.verify_transfer_budgets(
            a_nom, arb(Q(b["loss_ceil"] + 10, check.S)), check.DATA["w_ints"], rt_cap, b
        ),
        "nonlinear loss above ceiling",
    )
    bad_upper = dict(b, upper_ceil=b["upper_ceil"] - 1000)
    expect_fail(
        lambda: check.verify_transfer_budgets(
            a_nom, loss_nom, check.DATA["w_ints"], rt_cap, bad_upper
        ),
        "deflated upper bound",
    )

    # 7. Positive + negative control on check_prefix.verify_prefix using a synthetic 1-rate fixture.
    with tempfile.TemporaryDirectory() as tmp_s:
        tmp = Path(tmp_s)
        nref_t = 40
        synth_data = {"first": 19995, "r": [18580]}
        with (tmp / "radial").open("wb") as f:
            for a_idx in range(84):
                blk = [0] * (160 * nref_t)
                if a_idx in (0, 43):  # m=0: a=0, 42+b=43 -> key (0, 1), k=0
                    blk[0] = 1 << 50
                array("q", blk).tofile(f)
        with (tmp / "cells").open("wb") as f:
            array("q", [nref_t, 19995, 1, 18580]).tofile(f)
            for idx in range(164):
                blk = [0] * (160 * 160)
                if idx == 80:  # m=0 real part (2*(0+40))
                    blk[0] = 1 << 50
                array("q", blk).tofile(f)
        en = check_prefix.direct(tmp, nref=nref_t, n_rates=1)
        exact = check_prefix.expand(en, 19995, 18580)
        words = array("Q")
        for qv in exact:
            iv = int((qv * (1 << 90)).p // (qv * (1 << 90)).q)
            if iv < 0:
                iv += 1 << 128
            words.extend([iv & ((1 << 64) - 1), iv >> 64])
        with (tmp / "signed").open("wb") as f:
            words.tofile(f)
        check_prefix.verify_prefix(tmp, data=synth_data, nref=nref_t)

        # Corrupt one coefficient by 2^-40 (~9e-13 > 1e-15) and ensure rejection.
        words[0] = (words[0] + (1 << 50)) & ((1 << 64) - 1)
        with (tmp / "signed").open("wb") as f:
            words.tofile(f)
        expect_fail(
            lambda: check_prefix.verify_prefix(tmp, data=synth_data, nref=nref_t),
            "corrupted signed prefix",
        )

    print("PASS  all 17 positive and negative controls verified (-O safe)", flush=True)


if __name__ == "__main__":
    run_controls()
