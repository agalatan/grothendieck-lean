# research/upper-channels/code/joint-cells-gemini-753f/test_controls.py
"""Positive and negative tamper controls for the 11.9 upper-bound verifier (-O safe)."""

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


def verify_cell_tables_o_safe(sines_path, phase_path, bits=15):
    """-O-safe mixed-difference and disk-norm verifier for sines.txt and phase.txt."""
    sn_lines = sines_path.read_text().splitlines()
    check.require(len(sn_lines) == 4 * 160, "invalid sines.txt line count")
    sn_cells = [[0, 0, 0, 0] for _ in range(160 * 160)]
    for blk in range(4):
        prev_row = [0] * 160
        for r_i in range(160):
            vals = [int(x) for x in sn_lines[blk * 160 + r_i].split()]
            check.require(len(vals) == 160, "invalid sines.txt column count")
            cur_row = [0] * 160
            acc = 0
            for c_j, dv in enumerate(vals):
                acc += dv
                cur_row[c_j] = prev_row[c_j] + acc
                sn_cells[r_i * 160 + c_j][blk] = cur_row[c_j]
            prev_row = cur_row
    for row in sn_cells:
        check.require(10 * sum(map(abs, row)) <= 2**22, "sines.txt disk bound exceeded")

    ph_lines = phase_path.read_text().splitlines()
    check.require(len(ph_lines) == 7 * 112, "invalid phase.txt line count")
    ph_cells = [[0] * 7 for _ in range(112 * 144)]
    for blk in range(7):
        prev_row = [0] * 144
        for r_i in range(112):
            vals = [int(x) for x in ph_lines[blk * 112 + r_i].split()]
            check.require(len(vals) == 144, "invalid phase.txt column count")
            cur_row = [0] * 144
            acc = 0
            for c_j, dv in enumerate(vals):
                acc += dv
                cur_row[c_j] = prev_row[c_j] + acc
                ph_cells[r_i * 144 + c_j][blk] = cur_row[c_j]
            prev_row = cur_row
    lim_ph = 2**bits
    for row in ph_cells:
        check.require(
            abs(row[0]) + 2 * sum(map(abs, row[1:])) <= lim_ph,
            "phase.txt disk bound exceeded",
        )


def run_controls():
    ctx.prec = 160
    # 1. Positive baseline on cell tables, error budgets, quartic contours, reflected contours & transfer budgets.
    verify_cell_tables_o_safe(HERE / "sines.txt", HERE / "phase.txt", check.DATA["bits"])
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

    # 2. Negative controls on refitted sines.txt and phase.txt disk bounds.
    with tempfile.TemporaryDirectory() as tmp_cells:
        tc = Path(tmp_cells)
        sn_lines = (HERE / "sines.txt").read_text().splitlines()
        row0 = sn_lines[0].split()
        row0[0] = str(int(row0[0]) + 2**22)
        sn_lines[0] = " ".join(row0)
        bad_sn = tc / "bad_sines.txt"
        bad_sn.write_text("\n".join(sn_lines) + "\n")
        expect_fail(
            lambda: verify_cell_tables_o_safe(bad_sn, HERE / "phase.txt"),
            "sines.txt cell disk norm > 2^22",
        )

        ph_lines = (HERE / "phase.txt").read_text().splitlines()
        prow0 = ph_lines[0].split()
        prow0[0] = str(int(prow0[0]) + 2**16)
        ph_lines[0] = " ".join(prow0)
        bad_ph = tc / "bad_phase.txt"
        bad_ph.write_text("\n".join(ph_lines) + "\n")
        expect_fail(
            lambda: verify_cell_tables_o_safe(HERE / "sines.txt", bad_ph),
            "phase.txt cell disk norm > 2^15",
        )

    # 3. Negative controls on map.json invariants.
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

    # 4. Negative controls on transform error and 128-bit overflow bounds.
    expect_fail(lambda: check.check_errors(n_main=2100), "n_main > 1920 overflow guard")
    expect_fail(lambda: check.check_errors(nref=10001), "nref > 10000 guard")

    # 5. Negative controls on reflected disk and Hardy tail inequalities.
    expect_fail(
        lambda: check.contour_det(fast_q, check.FAST, Q(10006, 10**4)),
        "small circle a - b >= 1",
    )
    expect_fail(
        lambda: check.contour_det(Q(18582, check.R_DEN), Q(9, 10), check.SMALL),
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

    # 6. Negative controls on the three quartic operator contour tests.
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

    # 7. Negative controls on mixture weights and transfer inequalities.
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

    # 8. Positive + negative control on check_prefix.verify_prefix using a synthetic 1-rate fixture.
    with tempfile.TemporaryDirectory() as tmp_s:
        tmp = Path(tmp_s)
        nref_t = 40
        synth_data = {"first": 19995, "r": [18582]}
        with (tmp / "radial").open("wb") as f:
            for a_idx in range(84):
                blk = [0] * (160 * nref_t)
                if a_idx in (0, 43):  # m=0: a=0, 42+b=43 -> key (0, 1), k=0
                    blk[0] = 1 << 50
                array("q", blk).tofile(f)
        with (tmp / "cells").open("wb") as f:
            array("q", [nref_t, 19995, 1, 18582]).tofile(f)
            for idx in range(164):
                blk = [0] * (160 * 160)
                if idx == 80:  # m=0 real part (2*(0+40))
                    blk[0] = 1 << 50
                array("q", blk).tofile(f)
        en = check_prefix.direct(tmp, nref=nref_t, n_rates=1)
        exact = check_prefix.expand(en, 19995, 18582)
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

    print("PASS  all 19 positive and negative controls verified (-O safe)", flush=True)


if __name__ == "__main__":
    run_controls()
