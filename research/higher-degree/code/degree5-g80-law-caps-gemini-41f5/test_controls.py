#!/usr/bin/env python3
"""Adversarial and mathematical negative-control suite for degree5-g80-law-caps-gemini-41f5.

Agent-ID: gemini-41f5

Run with:
    python3 -IB -O research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/test_controls.py

Strict discipline:
- Python 3 standard library only (`copy`, `fractions.Fraction`, `json`, `pathlib`, `sys`, `tempfile`).
- Zero floating-point literals, calls, or conversions (AST-audited).
- Zero `Decimal` or `complex` usage (AST-audited).
- Zero `assert` statements so `python3 -IB` and `python3 -IB -O` execute identically.
"""

import copy
from fractions import Fraction as F
import json
from pathlib import Path
import sys
import tempfile

sys.dont_write_bytecode = True

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))

import verify as V  # noqa: E402


def expect_failure(fn, label: str) -> None:
    try:
        fn()
    except V.VerificationError:
        return
    raise RuntimeError(f"NEGATIVE CONTROL FAILED TO TRIGGER: {label}")


def frac_to_dyadic_floor(q: F, bits: int = 52) -> list[int]:
    if q == 0:
        return [0, 0, 0]
    sign = 1 if q < 0 else 0
    aq = -q if q < 0 else q
    scaled = (aq.numerator << bits) // aq.denominator
    return [sign, int(scaled), -bits]


def frac_to_dyadic_ceil(q: F, bits: int = 52) -> list[int]:
    if q == 0:
        return [0, 0, 0]
    sign = 1 if q < 0 else 0
    aq = -q if q < 0 else q
    scaled = (aq.numerator << bits) + aq.denominator - 1
    mant = scaled // aq.denominator
    return [sign, int(mant), -bits]


def write_mutated_cert(tmp_dir: Path, cert_obj: dict, name: str) -> Path:
    p = tmp_dir / name
    p.write_text(json.dumps(cert_obj), encoding="utf-8")
    return p


def run_all_controls(cert_path: Path) -> int:
    # Audit our own AST first:
    V.audit_python_source((HERE / "test_controls.py").read_text(encoding="utf-8"), "test_controls.py")

    # Baseline positive check must pass:
    base_summary = V.verify_all(cert_path)
    V.check(base_summary["min_room_27_star"] > F(40, 10 ** 6), "baseline min_room_27_star check")
    base_cert = json.loads(cert_path.read_text(encoding="utf-8"))

    pi_lo, pi_hi = V.machin_pi_iv()
    sqpi_lo, _ = V.sqrt_frac_iv(pi_lo, 160)
    _, sqpi_hi = V.sqrt_frac_iv(pi_hi, 160)
    rho_star_lo = sqpi_lo / 2
    rho_star_hi = sqpi_hi / 2

    passed = 0

    # --- Controls 1-5: AST, C++ zero-libm, and SHA-256 provenance ---
    # C01: assert statement forbidden
    expect_failure(lambda: V.audit_python_source("as" + "sert True\n", "bad_assert.py"), "C01 assert forbidden")
    passed += 1

    # C02: float literal forbidden
    expect_failure(lambda: V.audit_python_source("x = 1" + "." + "25\n", "bad_lit.py"), "C02 float literal forbidden")
    passed += 1

    # C03: float / Decimal identifier forbidden
    expect_failure(lambda: V.audit_python_source("y = fl" + "oat(1)\n", "bad_id.py"), "C03 float call forbidden")
    expect_failure(lambda: V.audit_python_source("y = Dec" + "imal(1)\n", "bad_dec.py"), "C03b Decimal forbidden")
    passed += 1

    # C04: C++ <cmath> / libm calls forbidden
    cpp_ok = "#include <cfenv>\n// -ffp-contract=off -frounding-math\nvoid f(){ std::fesetround(FE_UPWARD); std::fegetround(); int exp2 = 0; (void)exp2; }\n"
    V.audit_cpp_zero_libm(cpp_ok)
    expect_failure(lambda: V.audit_cpp_zero_libm("#include <cm" + "ath>\n" + cpp_ok), "C04a cmath header")
    expect_failure(lambda: V.audit_cpp_zero_libm(cpp_ok + "double g(double x){ return sq" + "rt(x); }\n"), "C04b sqrt call")
    expect_failure(lambda: V.audit_cpp_zero_libm(cpp_ok + "double h(double x){ return std::as" + "in(x); }\n"), "C04c std::asin call")
    passed += 1

    with tempfile.TemporaryDirectory() as tmp_s:
        tmp_dir = Path(tmp_s)

        # C05: Mutating cpp_sha256 in certificate.json is rejected
        c05 = copy.deepcopy(base_cert)
        c05["cpp_sha256"] = ("0" if c05["cpp_sha256"][0] != "0" else "1") + c05["cpp_sha256"][1:]
        p05 = write_mutated_cert(tmp_dir, c05, "c05.json")
        expect_failure(lambda: V.verify_all(p05), "C05 mutated cpp_sha256")
        passed += 1

        # --- Controls 6-10: Sharp radius & (E1) small-t 10^-8 cutoffs ---
        # C06: Unproved radius 88622692545275/10^14 < sqrt(pi)/2 fails sharp-radius bracket
        V.check(F(88622692545275, 10 ** 14) < rho_star_lo < rho_star_hi < V.RHO_STAR_RAT, "C06 sharp radius 10^-14 bracket")
        c06 = copy.deepcopy(base_cert)
        c06["witness"]["rho_star_rat"] = "88622692545275/100000000000000"
        p06 = write_mutated_cert(tmp_dir, c06, "c06.json")
        expect_failure(lambda: V.verify_all(p06), "C06 false rho_star_rat")
        passed += 1

        # C07: 4.18(a) one 10^-8 step past 29867153/10^8 exceeds tau = 1000/1403
        t_fail_a = F(29867154, 10 ** 8)
        v_fail_a = (1 - V.ETA) * (t_fail_a ** 2) + V.EPS1 * (pi_lo / 4) + (V.ETA ** 2) / (pi_hi * V.EPS1)
        V.check(v_fail_a > V.TAU, "C07 4.18(a) +1e-8 step must exceed tau")
        passed += 1

        # C08: 4.18(e) Parseval one 10^-8 step past 38586975/10^8 exceeds tau = 1000/1403
        nu_car = V.CARRIER * V.CARRIER
        t_fail_p = F(38586976, 10 ** 8)
        v_fail_p = V.ETA + (V.EPS1 - V.ETA) * (pi_lo / 4 - nu_car * (t_fail_p ** 2)) + (1 - V.ETA) * (t_fail_p ** 2)
        V.check(v_fail_p > V.TAU, "C08 4.18(e) Parseval +1e-8 step must exceed tau")
        passed += 1

        # C09: 4.18(e) MassNodes.lean one 10^-8 step past 39251814/10^8 exceeds tau = 1000/1403
        t_fail_m = F(39251815, 10 ** 8)
        w_m = V.EPS1 - V.ETA * V.EPSH / V.MASSC
        off_m = V.ETA * (1 + V.MASSS / V.MASSC)
        v_fail_m = off_m + w_m * (pi_lo / 4 - nu_car * (t_fail_m ** 2)) + (1 - V.ETA) * (t_fail_m ** 2)
        V.check(v_fail_m > V.TAU, "C09 4.18(e) MassNodes +1e-8 step must exceed tau")
        passed += 1

        # C10: 4.18(e) Bernstein sixth-moment one 10^-8 step past 39611117/10^8 exceeds tau = 1000/1403
        t_fail_s = F(39611118, 10 ** 8)
        s_wit = F(38369, 50000)
        sh = V.SHIFT_G80_OPT
        x_lo = pi_lo / 4 - nu_car * (t_fail_s ** 2)
        z0_lo = (1 + sh) * (1 + sh) * x_lo
        sr_s, _ = V.sqrt_frac_iv(s_wit, 128)
        m_lo = 6 + 9 * s_wit + V.C6_LEAN * s_wit * sr_s
        da, _ = V.sqrt_frac_iv(z0_lo * m_lo, 128)
        db, _ = V.sqrt_frac_iv(2 + s_wit, 128)
        sav_hi = ((z0_lo * (2 + s_wit) - 1) ** 2) / ((da + db) ** 2) - sh * sh * x_lo
        maj_lo = V.ETA + (1 - V.ETA) * (t_fail_s ** 2) + (V.EPS1 - V.ETA) * x_lo - V.ETA * sav_hi
        V.check(maj_lo > V.TAU, "C10 4.18(e) sixth-moment +1e-8 step must exceed tau")
        passed += 1

        # --- Controls 11-16: Primal witness admissibility in L(sqrt(pi)/2) ---
        r85_orig = copy.deepcopy(base_cert["rows"][16])
        ints85 = r85_orig["ints"]
        zero_iv = {"lo_dy": [0, 1, 0], "hi_dy": [0, 1, 0]}

        # C11: sum p_k != 1 rejected
        pw11 = copy.deepcopy(r85_orig["primal_witness"])
        pw11["atoms"][0]["p"] = str(V.parse_strict_rat(pw11["atoms"][0]["p"]) + F(1, 10 ** 9))
        if "/" not in pw11["atoms"][0]["p"]:
            pw11["atoms"][0]["p"] += "/1"
        expect_failure(lambda: V.verify_primal_witness(pw11, ints85, rho_star_lo, "C11"), "C11 sum p_k != 1")
        passed += 1

        # C12: (L1) E[U] != 1 rejected
        pw12 = {
            "sig": "1/8",
            "nu": "0/1",
            "atoms": [
                {"r": "1/2", "p": "1/2", "psi_iv": zero_iv},
                {"r": "3/2", "p": "1/2", "psi_iv": zero_iv},
            ],
        }
        expect_failure(lambda: V.verify_primal_witness(pw12, ints85, rho_star_lo, "C12"), "C12 (L1) E[U] != 1")
        passed += 1

        # C13: (L2) E[U^2] < 2 (e.g. m2 = 29/16 < 2) and E[U^2] > 44 rejected
        pw13_lo = {
            "sig": "1/8",
            "nu": "0/1",
            "atoms": [
                {"r": "1/2", "p": "1/4", "psi_iv": zero_iv},
                {"r": "5/4", "p": "12/25", "psi_iv": zero_iv},
                {"r": "1/1", "p": "27/100", "psi_iv": zero_iv},
            ],
        }
        expect_failure(lambda: V.verify_primal_witness(pw13_lo, ints85, rho_star_lo, "C13a"), "C13a (L2) m2 < 2")
        pw13_hi = {
            "sig": "1/8",
            "nu": "0/1",
            "atoms": [
                {"r": "0/1", "p": "49/50", "psi_iv": zero_iv},
                {"r": "50/7", "p": "1/50", "psi_iv": zero_iv},
            ],
        }
        expect_failure(lambda: V.verify_primal_witness(pw13_hi, ints85, rho_star_lo, "C13b"), "C13b (L2) m2 > 44")
        passed += 1

        # C14: (L3) sixth-moment violation (r in {0, 20}: p_1 = 1/400 => E[U]=1, m2=400? Use r in {1/2, 10}:
        # u in {1/4, 100}: p1 = 396/399 = 132/133, p2 = 3/399 = 1/133 -> E[U]=1, m2 = (33/4 + 100)/133? Wait:
        # Take u in {3/4, 169} (r in {0, ...} with u in {4/9, 100}): p2 = (1 - 4/9)/(100 - 4/9) = 5/896:
        # E[U]=1, m2 = (891/896)*(16/81) + (5/896)*10000 = 55.98 > 44; use u in {81/100, 144} (r in {9/10, 12}):
        # p2 = (19/100) / (144 - 81/100) = 19/14319, p1 = 14300/14319 -> E[U]=1, m2 = 28.14 in [2,44],
        # er = 0.9147 > sqrt(pi)/2 AND m3 = 3822.4 > 9*28.14 - 12 + 40.453*(26.14)^1.5 = 5648? Let's use r in {3/4, 16}:
        # u in {9/16, 256}: p2 = (7/16)/(256 - 9/16) = 7/4087, p1 = 4080/4087 -> E[U]=1, m2 = 112.4? Use r in {1/2, 20}:
        # Better: u in {16/25, 256} -> m2 = 36/256*256 = 36! Check r in {4/5, 16}: u in {16/25, 256},
        # p2 = (9/25)/(256 - 16/25) = 9/6384 = 3/2128, p1 = 2125/2128 -> E[U]=1, m2 = 36.50 in [2, 44],
        # er = (2125*4/5 + 3*16)/2128 = 1748/2128 = 0.8214 < sqrt(pi)/2,
        # m3 = (2125*(16/25)^3 + 3*256^3)/2128 = 23654 > 9*36.5 - 12 + 40.453*(34.5)^1.5 = 8516 -> VIOLATES ONLY (L3)!!
        pw14 = {
            "sig": "1/8",
            "nu": "0/1",
            "atoms": [
                {"r": "4/5", "p": "2125/2128", "psi_iv": zero_iv},
                {"r": "16/1", "p": "3/2128", "psi_iv": zero_iv},
            ],
        }
        expect_failure(lambda: V.verify_primal_witness(pw14, ints85, rho_star_lo, "C14"), "C14 pure (L3) violation")
        passed += 1

        # C15: (L4) sharp-radius violation using LAWREP's old rho_0 = 2287/2500 4-atom law {14/25, 33/25, 53/25, 77/25}!
        # Compute exact weights matching E[U]=1, m2=2.05 on {14/25, 33/25}: u0=196/625, u1=1089/625,
        # p1 = (1 - 196/625)/(1089/625 - 196/625) = 429/893, p0 = 464/893 -> m2 = 1.18 < 2; add {77/25}:
        # u in {196/625, 1089/625, 5929/625} with p = {5240/10666, 5027/10666, 399/10666}? Simpler exact 3-atom law
        # r in {7/10, 11/10, 2/1} -> u in {49/100, 121/100, 4}: take p2 = 17/200, then rem_p = 183/200, rem_u = 132/200 = 66/100:
        # p1 = (66/100 - (183/200)*(49/100)) / (72/100) = 4233 / 14400 = 1411 / 4800, p0 = 2981 / 4800:
        # Check: sum p = (2981 + 1411 + 408)/4800 = 1, E[U] = 1, m2 = 2.095 in [2, 44], m3 = 6.26 < 9*2.095 - 12 = 6.855,
        # AND E[sqrt(U)] = (2981*7/10 + 1411*11/10 + 408*2)/4800 = 4454.8/4800 = 0.92808 > sqrt(pi)/2 (valid at 0.95133, FAILS at sqrt(pi)/2)!
        pw15 = {
            "sig": "1/8",
            "nu": "0/1",
            "atoms": [
                {"r": "7/10", "p": "163/240", "psi_iv": zero_iv},
                {"r": "11/10", "p": "53/240", "psi_iv": zero_iv},
                {"r": "2/1", "p": "1/10", "psi_iv": zero_iv},
            ],
        }
        # Confirm it passes at old Stage-2B radius 95133/100000 = 0.95133, and FAILS at rho_* = sqrt(pi)/2:
        V.verify_primal_witness(pw15, ints85, F(95133, 100000), "C15_95133_ok")
        expect_failure(lambda: V.verify_primal_witness(pw15, ints85, rho_star_lo, "C15"), "C15 pure (L4) violation at sqrt(pi)/2")
        passed += 1

        # C16: Inverting primal/dual ordering C_lb > C_cert_star rejected
        c16 = copy.deepcopy(base_cert)
        c_star_85 = V.dyadic_to_frac(c16["rows"][16]["C_cert_star_dy"])
        c16["rows"][16]["C_lb_dy"] = frac_to_dyadic_ceil(c_star_85 + F(1, 10 ** 6))
        p16 = write_mutated_cert(tmp_dir, c16, "c16.json")
        expect_failure(lambda: V.verify_all(p16), "C16 C_lb > C_cert_star")
        passed += 1

        # --- Controls 17-21: Plain & Stein Box Replay Corruptions ---
        # C17: Shifting a0 upward in sample_plain_box so pure-Fraction replay exceeds ub_C_dy is rejected
        wb17 = copy.deepcopy(r85_orig["sample_plain_box"])
        a0_orig = V.dyadic_to_frac(wb17["p0_dy"][0])
        wb17["p0_dy"][0] = frac_to_dyadic_ceil(a0_orig + F(1, 10 ** 3))
        wb17["p1_dy"][0] = frac_to_dyadic_ceil(V.dyadic_to_frac(wb17["p1_dy"][0]) + F(1, 10 ** 3))
        expect_failure(lambda: V.verify_sample_plain_box("0.8500", ints85, wb17, c_star_85), "C17 plain box ub > ub_C")
        passed += 1

        # C18: Negative a6 in sample_plain_box rejected by tail-ray check
        wb18 = copy.deepcopy(r85_orig["sample_plain_box"])
        wb18["p0_dy"][4] = [1, 1, -20]
        expect_failure(lambda: V.verify_sample_plain_box("0.8500", ints85, wb18, c_star_85), "C18 negative a6")
        passed += 1

        # C19: Shifting a0_base0 downward in sample_stein_box fails pure-Fraction arcsin check at s=0 / s=1/2
        r66_orig = copy.deepcopy(base_cert["rows"][0])
        ints66 = r66_orig["ints"]
        c_st_66 = V.dyadic_to_frac(r66_orig["C_cert_stein_dy"])
        c_lb_66 = V.dyadic_to_frac(r66_orig["C_lb_dy"])
        ws19 = copy.deepcopy(r66_orig["sample_stein_box"])
        ws19["a0_base0_dy"] = frac_to_dyadic_floor(V.dyadic_to_frac(ws19["a0_base0_dy"]) - F(1, 10 ** 3))
        expect_failure(
            lambda: V.verify_sample_stein_box(ints66, ws19, c_st_66, c_lb_66, pi_lo, pi_hi),
            "C19 Stein a0_base0 downward corruption",
        )
        passed += 1

        # C20: Corrupting Stein knot ordering (y0[1] <= y0[0]) or M0 <= 0 rejected by Stein verifier
        ws20 = copy.deepcopy(r66_orig["sample_stein_box"])
        ws20["y0_dy"][1] = ws20["y0_dy"][0]
        expect_failure(
            lambda: V.verify_sample_stein_box(ints66, ws20, c_st_66, c_lb_66, pi_lo, pi_hi),
            "C20a Stein non-monotone knots",
        )
        ws20b = copy.deepcopy(r66_orig["sample_stein_box"])
        ws20b["M0_dy"] = [0, 0, 0]
        expect_failure(
            lambda: V.verify_sample_stein_box(ints66, ws20b, c_st_66, c_lb_66, pi_lo, pi_hi),
            "C20b Stein M0 == 0",
        )
        passed += 1

        # C21: Raising C_cert_stein_dy >= C_lb_dy (destroying strict Stein improvement) rejected
        c21 = copy.deepcopy(base_cert)
        c21["rows"][0]["C_cert_stein_dy"] = c21["rows"][0]["C_lb_dy"]
        p21 = write_mutated_cert(tmp_dir, c21, "c21.json")
        expect_failure(lambda: V.verify_all(p21), "C21 Stein C_cert >= C_lb")
        passed += 1

        # --- Controls 22-26: Partition Contiguity, Peak Room, Target K*, Zero-Content Shift, & Drivers ---
        # C22: Breaking piece contiguity in 27-piece cover rejected
        bad_pieces = list(V.PINNED_27_PIECES)
        pid12, a12, b12, rt12 = bad_pieces[11]
        bad_pieces[11] = (pid12, a12, b12 - 1, rt12)
        rows_stub = {
            r["tag"]: {"ints": r["ints"], "C_star": V.dyadic_to_frac(r["C_cert_star_dy"])}
            for r in base_cert["rows"]
        }
        expect_failure(
            lambda: V.verify_piece_partition(bad_pieces, rows_stub, "C_star", "C22_broken"),
            "C22 broken piece contiguity",
        )
        passed += 1

        # C23: Inflating peak row 0.8500 C_cert_star by +1/10000 (+100e-6 > ~54e-6 room) violates tau = 1000/1403
        c23 = copy.deepcopy(base_cert)
        infl_85 = c_star_85 + F(1, 10 ** 4)
        c23["rows"][16]["C_cert_star_dy"] = frac_to_dyadic_ceil(infl_85)
        c23["rows"][16]["C_cert_886227_dy"] = frac_to_dyadic_ceil(infl_85 + F(1, 10 ** 6))
        c23["rows"][16]["G_cert_star_dy"] = frac_to_dyadic_ceil(V.dyadic_to_frac(c23["rows"][16]["G_cert_star_dy"]) + F(1, 10 ** 4))
        c23["rows"][16]["G_cert_886227_dy"] = frac_to_dyadic_ceil(V.dyadic_to_frac(c23["rows"][16]["G_cert_886227_dy"]) + F(101, 10 ** 6))
        p23 = write_mutated_cert(tmp_dir, c23, "c23.json")
        expect_failure(lambda: V.verify_all(p23), "C23 peak row 0.8500 +1e-4 breaches tau")
        passed += 1

        # C24: Tightening target from K* = 1.403 (1000/1403) to K* = 1.4032 (10000/14032) fails against primal witness C_lb!
        # Even the exact L(sqrt(pi)/2) primal lower bound on row 0.8500 at t = 0.850748 exceeds 10000/14032:
        ell85 = F(ints85[0], 10 ** 6)
        c_lb_85 = V.dyadic_to_frac(r85_orig["C_lb_dy"])
        v_vertex_lb_85 = -(ell85 * ell85) + c_lb_85
        V.check(v_vertex_lb_85 > F(10000, 14032), "C24 primal witness on 0.8500 must exceed 1/1.4032")
        passed += 1

        # C25: Naive kappa_h = 0 `fundFull` zero-content addition on P19 (0.8500) breaches tau = 1000/1403
        sq3_lo, _ = V.sqrt_frac_iv(F(3), 160)
        nu5_85 = F(ints85[4], 10 ** 6)
        nu_pl_lo = V.ETA * (sqpi_lo / 2) * (sq3_lo / 8)
        zc_gain_85_lo = ((nu_pl_lo - nu5_85) ** 2) / V.ETA
        ta19 = F(848723, 10 ** 6)
        tb19 = F(851232, 10 ** 6)
        v19_naive = max(ta19 * ta19 - 2 * ell85 * ta19, tb19 * tb19 - 2 * ell85 * tb19) + c_lb_85 + zc_gain_85_lo
        V.check(v19_naive > V.TAU, "C25 naive kappa_h=0 fundFull must exceed tau = 1000/1403 on P19")
        passed += 1

        # C26: Lowering C_cert_star on 0.8500 below explicit unitary-projection driver V(c=29/100) is caught by driver gate
        c_drv = F(29, 100)
        a2_d = F(1) / (1 + c_drv * c_drv)
        g2_d = (c_drv * c_drv) * a2_d
        _, t_hi_d = V.sqrt_frac_iv((pi_hi * a2_d) / 4, 128)
        brk_d = a2_d + V.EPS1 * g2_d - (V.EPS1 / 8) * (a2_d ** 3) + (3 * V.ETA / 64) * (a2_d ** 2) * ((a2_d ** 3) - 8 * g2_d)
        v_lo_d = (pi_lo / 4) * brk_d
        c_drv_floor = v_lo_d - (t_hi_d * t_hi_d - 2 * ell85 * t_hi_d) - F(1, 10 ** 4)
        V.check(c_drv_floor < c_lb_85, "C26 driver floor < C_lb_85")
        c26 = copy.deepcopy(base_cert)
        # Keep C_lb <= C_star ordering artificially by lowering C_lb & psi_iv too, to isolate the driver gate!
        c26["rows"][16]["C_lb_dy"] = frac_to_dyadic_floor(c_drv_floor - F(1, 10 ** 5))
        c26["rows"][16]["C_cert_star_dy"] = frac_to_dyadic_floor(c_drv_floor)
        for a in c26["rows"][16]["primal_witness"]["atoms"]:
            a["psi_iv"] = {"lo_dy": [0, 0, 0], "hi_dy": [0, 2, 0]}
        c26["rows"][16].pop("sample_plain_box", None)
        p26 = write_mutated_cert(tmp_dir, c26, "c26.json")
        expect_failure(lambda: V.verify_all(p26), "C26 explicit driver pair c=29/100 violation")
        passed += 1

    V.check(passed == 26, f"expected 26 controls, got {passed}")
    return passed


def main() -> int:
    cert_p = HERE / "certificate.json"
    n_pass = run_all_controls(cert_p)
    print(f"[PASS] All {n_pass}/26 adversarial & mathematical negative controls passed under exact Fraction arithmetic.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
