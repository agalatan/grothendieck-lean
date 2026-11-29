#!/usr/bin/env python3
"""Generate and verify the near-Gaussian certificate data for RealChaos3NearGaussian.lean.

Computes from exact rational and integer arithmetic (zero floating-point operations):
  1. Pointwise enclosures `ngWHiArr`, `ngWLoArr` of `10000 / sqrt(1 - z^6)` on the 256-cell
     mesh `z_i = (255/65536) * i` (`0 <= i <= 256`, `z_256 = 255/256`);
  2. Exact scaled polynomial numerators `ngCoeffs` (`DK = 2240`) for the 9 active `(k, l)`
     channels `(2,0), (2,2), (2,4), (2,6), (4,0), (4,2), (4,4), (4,6), (4,8)`;
  3. Kernel certificates `ngCert20 .. ngCert48` (`N = 256`, `cut = 152`);
  4. Four-slab closure certificates `ngSlab0 .. ngSlab3` on `q in [0, 3/5]` for `0 < s <= 1/2000`.

Provenance inputs/outputs live in `data/real-chaos3/near_gaussian.json` and the generated
Part 1 tables inside `Grothe/LowerAnalytic/RealChaos3NearGaussian.lean`.

Usage:
  python3 tools/gen_real_chaos3_near_gaussian.py               # regenerate data + Lean tables
  python3 tools/gen_real_chaos3_near_gaussian.py --check       # verify byte-for-byte match
"""
import argparse
from fractions import Fraction
import hashlib
import json
import math
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
JSON_PATH = os.path.join(REPO, "data", "real-chaos3", "near_gaussian.json")
LEAN_PATH = os.path.join(REPO, "Grothe", "LowerAnalytic", "RealChaos3NearGaussian.lean")

DK = 2240
N_MESH = 256
DEN_Z = 65536
NUM_Z = 255
CUT = 152
TAIL_NUM = 5
TAIL_DEN = 96

C_LO = Fraction(797884, 1000000)
C_HI = Fraction(797885, 1000000)
INV_SQRT2_HI = Fraction(70711, 100000)
SQRT_S_HI_NUM = 22361  # ceil(10^6 * sqrt(1/2000))

ACTIVE_PAIRS = [
    (2, 0), (2, 2), (2, 4), (2, 6),
    (4, 0), (4, 2), (4, 4), (4, 6), (4, 8),
]


def div_ceil(a: int, b: int) -> int:
    if b <= 0:
        raise ValueError(f"Expected positive denominator, got {b}")
    return (a + b - 1) // b


def ceil_frac(val: Fraction, scale: int = 10000) -> int:
    scaled = val * scale
    return div_ceil(scaled.numerator, scaled.denominator)


def ceil_isqrt_ratio(num: int, den: int) -> int:
    """Smallest integer x >= 0 such that den * x^2 >= num (for den > 0, num >= 0)."""
    if num <= 0:
        return 0
    target = div_ceil(num, den)
    return math.isqrt(target - 1) + 1


def round_nearest_int(val: Fraction) -> int:
    """Nearest integer to `val` (ties to even), exact on `Fraction`."""
    return int(round(val))


def c_proj(j: int, k: int, r: int) -> int:
    l = j + k - 2 * r
    num = (math.comb(l, j - r) ** 2) * math.factorial(j) * math.factorial(k)
    den = (math.factorial(r) ** 2) * math.factorial(l)
    if num % den != 0:
        raise ValueError(f"Non-integer c_proj({j}, {k}, {r})")
    return num // den


def compute_certificate_payload() -> dict:
    ng_w_hi = []
    ng_w_lo = []
    num_w = (10000 ** 2) * (DEN_Z ** 6)
    for i in range(N_MESH + 1):
        den_w = (DEN_Z ** 6) - ((NUM_Z * i) ** 6)
        wh = ceil_isqrt_ratio(num_w, den_w)
        wl = math.isqrt(num_w // den_w)
        assert wl >= 0 and wh >= 0
        assert wl * wl * den_w <= num_w <= wh * wh * den_w
        ng_w_hi.append(wh)
        ng_w_lo.append(wl)

    coeffs = {}
    coeffs_list = []
    for k, l in ACTIVE_PAIRS:
        al, be = Fraction(k, 3), Fraction(l, 3)
        d = be + 2 - al
        cbe_f = 6 * ((be * be - 1) / (be + 4)) / d * DK
        cal_f = -6 * ((1 - al) * (3 - al) / (al + 2)) / d * DK
        c2_f = Fraction(90, 1) / ((be + 4) * (al + 2)) * DK
        assert cbe_f.denominator == 1 and cal_f.denominator == 1 and c2_f.denominator == 1
        triple = (cbe_f.numerator, cal_f.numerator, c2_f.numerator)
        coeffs[(k, l)] = triple
        coeffs_list.append([k, l, *triple])

    def ng_z3_cell_num(k: int, l: int, i: int) -> int:
        cbe, cal, c2 = coeffs[(k, l)]
        ib = NUM_Z * (i + 1)
        return (
            abs(cbe) * (ib ** (8 - l)) * (DEN_Z ** (12 + l))
            + abs(cal) * (ib ** (14 - k)) * (DEN_Z ** (6 + k))
            + c2 * (ib ** 20)
        )

    def ng_poly_lo_num(k: int, l: int, i: int) -> int:
        cbe, cal, c2 = coeffs[(k, l)]
        ia, ib = NUM_Z * i, NUM_Z * (i + 1)
        tbe = (cbe * (ia ** (5 - l)) if cbe >= 0 else cbe * (ib ** (5 - l))) * (DEN_Z ** (12 + l))
        tal = (cal * (ia ** (11 - k)) if cal >= 0 else cal * (ib ** (11 - k))) * (DEN_Z ** (6 + k))
        return tbe + tal + c2 * (ia ** 17)

    def ng_poly_hi_num(k: int, l: int, i: int) -> int:
        cbe, cal, c2 = coeffs[(k, l)]
        ia, ib = NUM_Z * i, NUM_Z * (i + 1)
        tbe = (cbe * (ib ** (5 - l)) if cbe >= 0 else cbe * (ia ** (5 - l))) * (DEN_Z ** (12 + l))
        tal = (cal * (ib ** (11 - k)) if cal >= 0 else cal * (ia ** (11 - k))) * (DEN_Z ** (6 + k))
        return tbe + tal + c2 * (ib ** 17)

    def ng_high_hi_num(k: int, l: int, i: int) -> int:
        cbe, cal, c2 = coeffs[(k, l)]
        ia, ib = NUM_Z * i, NUM_Z * (i + 1)
        tbe = div_ceil(cbe * (DEN_Z ** (12 + l)), ia ** (l - 5))
        tal = (cal * (ib ** (11 - k)) if cal >= 0 else cal * (ia ** (11 - k))) * (DEN_Z ** (6 + k))
        return tbe + tal + c2 * (ib ** 17)

    def ng_tail_end_num(k: int, l: int) -> int:
        cbe, cal, c2 = coeffs[(k, l)]
        p_al = 11 - k
        if l <= 4:
            p_be = 5 - l
            val = (
                (cbe * Fraction(256 - p_be, 256) if cbe < 0 else Fraction(cbe, 1))
                + (cal * Fraction(256 - p_al, 256) if cal < 0 else Fraction(cal, 1))
                + c2
            )
        else:
            p_be = l - 5
            val = (
                Fraction(cbe * 256, 256 - p_be)
                + (cal * Fraction(256 - p_al, 256) if cal < 0 else Fraction(cal, 1))
                + c2
            )
        return ceil_frac(val, 1)

    kernel_certs = []
    cert_map = {}
    for k, l in ACTIVE_PAIRS:
        lhs_b = NUM_Z * sum(ng_z3_cell_num(k, l, i) * (ng_w_hi[i + 1] ** 2) for i in range(CUT))
        bs_i = div_ceil(lhs_b, DK * 10000 * (DEN_Z ** 21))
        b_i = ceil_frac((C_HI / 2) * Fraction(16, 25) * INV_SQRT2_HI * Fraction(bs_i, 10000))
        end_i = ng_tail_end_num(k, l)
        if l <= 4:
            mesh_p = sum(max(0, ng_poly_hi_num(k, l, i)) * ng_w_hi[i + 1] for i in range(CUT, N_MESH))
            ipt_i = div_ceil(
                TAIL_DEN * NUM_Z * mesh_p + TAIL_NUM * end_i * 10000 * (DEN_Z ** 18),
                TAIL_DEN * DK * (DEN_Z ** 18),
            )
            if l == 4:
                int_i = 0
            else:
                mesh_n = sum(
                    max(0, -ng_poly_lo_num(k, l, i)) * ng_w_hi[i + 1]
                    for i in range(CUT, N_MESH)
                )
                int_i = div_ceil(NUM_Z * mesh_n, DK * (DEN_Z ** 18))
            if l in (2, 4):
                sum_lo = sum(
                    ng_poly_lo_num(k, l, i)
                    * (ng_w_lo[i] if ng_poly_lo_num(k, l, i) >= 0 else ng_w_hi[i + 1])
                    for i in range(CUT)
                )
                sum_hi = sum(
                    ng_poly_hi_num(k, l, i)
                    * (ng_w_hi[i + 1] if ng_poly_hi_num(k, l, i) >= 0 else ng_w_lo[i])
                    for i in range(CUT)
                )
                unit_j0 = DK * (DEN_Z ** 18)
                j0_lo_i = (NUM_Z * sum_lo) // unit_j0
                j0_hi_i = div_ceil(NUM_Z * sum_hi, unit_j0)
                c0 = Fraction(9, 2 * (6 - l) * (12 - k))
                rc_lo_br = c0 - Fraction(j0_hi_i, 20000) - Fraction(ipt_i, 20000)
                rc_hi_br = c0 - Fraction(j0_lo_i, 20000) + Fraction(int_i, 20000)
                v_lo = (C_LO if rc_lo_br >= 0 else C_HI) * rc_lo_br
                v_hi = (C_HI if rc_hi_br >= 0 else C_LO) * rc_hi_br
                cm_i = round_nearest_int(((v_lo + v_hi) / 2) * 10000)
                cm = Fraction(cm_i, 10000)
                a_i = ceil_frac(max(cm - v_lo, v_hi - cm))
            else:
                j0_lo_i, j0_hi_i = 0, 0
                v_lo = -C_HI * Fraction(ipt_i, 20000)
                v_hi = C_HI * Fraction(int_i, 20000)
                cm_i = round_nearest_int(((v_lo + v_hi) / 2) * 10000)
                cm = Fraction(cm_i, 10000)
                a_i = ceil_frac(max(cm - v_lo, v_hi - cm))
        else:
            mesh_p = sum(ng_high_hi_num(k, l, i) * ng_w_hi[i + 1] for i in range(CUT, N_MESH))
            ipt_i = div_ceil(
                TAIL_DEN * NUM_Z * mesh_p + TAIL_NUM * end_i * 10000 * (DEN_Z ** 18),
                TAIL_DEN * DK * (DEN_Z ** 18),
            )
            int_i, j0_lo_i, j0_hi_i = 0, 0, 0
            a_i = ceil_frac(C_HI * Fraction(ipt_i, 40000))
            cm_i = a_i

        # Verify checkNgKernelCert in pure integer arithmetic
        assert bs_i >= 0 and end_i >= 0 and ipt_i >= 0 and int_i >= 0 and a_i >= 0 and b_i >= 0
        assert lhs_b <= bs_i * DK * 10000 * (DEN_Z ** 21)
        assert 797885 * 16 * 70711 * bs_i <= 2 * 25 * 1000000 * 100000 * b_i

        entry = {
            "k": k,
            "l": l,
            "bsI": bs_i,
            "endI": end_i,
            "iptI": ipt_i,
            "intI": int_i,
            "j0LoI": j0_lo_i,
            "j0HiI": j0_hi_i,
            "cmI": cm_i,
            "aI": a_i,
            "bI": b_i,
        }
        kernel_certs.append(entry)
        cert_map[(k, l)] = (cm_i, a_i, b_i)

    slab_certs = []
    m_unit = 10000 ** 2
    for j in range(4):
        v2_n = 40 - 6 * j
        v4_n = 3 * (j + 1)
        u_n = 40 - 3 * j
        sv2 = ceil_isqrt_ratio(v2_n * m_unit, 20)
        sv4 = ceil_isqrt_ratio(v4_n * m_unit, 20)
        su = ceil_isqrt_ratio(u_n * m_unit, 20)

        def t_wit(jj: int, kk: int, rr: int) -> int:
            vj_n = v2_n if jj == 2 else v4_n
            vk_n = v2_n if kk == 2 else v4_n
            cp = c_proj(jj, kk, rr)
            return ceil_isqrt_ratio(cp * vj_n * vk_n * m_unit, 400)

        ts_keys = [
            ("t222", (2, 2, 2)), ("t221", (2, 2, 1)), ("t220", (2, 2, 0)),
            ("t242", (2, 4, 2)), ("t241", (2, 4, 1)), ("t240", (2, 4, 0)),
            ("t444", (4, 4, 4)), ("t443", (4, 4, 3)), ("t442", (4, 4, 2)),
            ("t441", (4, 4, 1)), ("t440", (4, 4, 0)),
        ]
        t_vals = {name: t_wit(*args) for name, args in ts_keys}

        # Verify checkNgSlab integer inequality
        sfu_num = 25902 * sv2 + 66172 * sv4
        w_map = {
            (2, 0): t_vals["t222"],
            (2, 2): t_vals["t221"] + t_vals["t242"],
            (2, 4): t_vals["t220"] + t_vals["t241"],
            (2, 6): t_vals["t240"],
            (4, 0): t_vals["t444"],
            (4, 2): t_vals["t242"] + t_vals["t443"],
            (4, 4): t_vals["t241"] + t_vals["t442"],
            (4, 6): t_vals["t240"] + t_vals["t441"],
            (4, 8): t_vals["t440"],
        }
        tot_num = 0
        for k, l in ACTIVE_PAIRS:
            cm_i, a_i, b_i = cert_map[(k, l)]
            c_abs_i = abs(cm_i) if l in (2, 4) else 0
            nul_i = sv2 if l == 2 else (sv4 if l == 4 else 0)
            tot_num += (10000 * (c_abs_i * nul_i + a_i * su) + b_i * sfu_num) * w_map[(k, l)]
        lhs_i = 797885 * 67 * 27 * (10 ** 10) * SQRT_S_HI_NUM + 240 * tot_num * SQRT_S_HI_NUM
        rhs_i = 797884 * 10 * 27 * (10 ** 16)
        assert lhs_i < rhs_i, f"Slab {j} failed: {lhs_i} >= {rhs_i}"

        slab_entry = {"j": j, "sv2": sv2, "sv4": sv4, "su": su, **t_vals}
        slab_certs.append(slab_entry)

    body = {
        "kind": "real_chaos3_near_gaussian_v1",
        "params": {
            "dk": DK,
            "n_mesh": N_MESH,
            "den_z": DEN_Z,
            "num_z": NUM_Z,
            "cut": CUT,
            "tail_bound": f"{TAIL_NUM}/{TAIL_DEN}",
            "c_lo": f"{C_LO.numerator}/{C_LO.denominator}",
            "c_hi": f"{C_HI.numerator}/{C_HI.denominator}",
            "inv_sqrt2_hi": f"{INV_SQRT2_HI.numerator}/{INV_SQRT2_HI.denominator}",
            "sqrt_s_hi_num": SQRT_S_HI_NUM,
        },
        "ng_w_hi": ng_w_hi,
        "ng_w_lo": ng_w_lo,
        "coeffs": coeffs_list,
        "kernel_certs": kernel_certs,
        "slab_certs": slab_certs,
    }
    digest = hashlib.sha256(json.dumps(body, sort_keys=True).encode("utf-8")).hexdigest()
    return {"sha256": digest, **body}


def fmt_arr(name: str, vals: list[int]) -> str:
    lines = [f"private def {name} : Array Int := #["]
    cur = "  "
    for idx, v in enumerate(vals):
        tok = f"{v}" + ("," if idx + 1 < len(vals) else "]")
        if len(cur) + len(tok) + 1 > 98:
            lines.append(cur.rstrip())
            cur = "  " + tok + " "
        else:
            cur += tok + " "
    if cur.strip():
        lines.append(cur.rstrip())
    return "\n".join(lines)


def fmt_coeffs(coeffs_list: list[list[int]]) -> str:
    lines = ["private def ngCoeffs : ℕ → ℕ → Int × Int × Int"]
    for k, l, cbe, cal, c2 in coeffs_list:
        lines.append(f"  | {k}, {l} => ({cbe}, {cal}, {c2})")
    lines.append("  | _, _ => (0, 0, 0)")
    return "\n".join(lines)


def fmt_kernel_certs(kernel_certs: list[dict]) -> str:
    blocks = []
    for c in kernel_certs:
        blocks.append(
            f"private def ngCert{c['k']}{c['l']} : NgKernelCert :=\n"
            f"  ⟨{c['k']}, {c['l']}, {c['bsI']}, {c['endI']}, {c['iptI']}, {c['intI']}, "
            f"{c['j0LoI']}, {c['j0HiI']}, {c['cmI']}, {c['aI']}, {c['bI']}⟩"
        )
    return "\n\n".join(blocks)


def fmt_slab_certs(slab_certs: list[dict]) -> str:
    blocks = []
    for s in slab_certs:
        blocks.append(
            f"private def ngSlab{s['j']} : NgSlabCert :=\n"
            f"  ⟨{s['j']}, {s['sv2']}, {s['sv4']}, {s['su']}, {s['t222']}, {s['t221']}, {s['t220']}, "
            f"{s['t242']}, {s['t241']}, {s['t240']},\n"
            f"    {s['t444']}, {s['t443']}, {s['t442']}, {s['t441']}, {s['t440']}⟩"
        )
    return "\n\n".join(blocks)


def splice_lean_tables(lean_src: str, data: dict) -> str:
    arr_block = fmt_arr("ngWHiArr", data["ng_w_hi"]) + "\n\n" + fmt_arr("ngWLoArr", data["ng_w_lo"])
    coeffs_block = fmt_coeffs(data["coeffs"])
    certs_block = fmt_kernel_certs(data["kernel_certs"])
    slabs_block = fmt_slab_certs(data["slab_certs"])

    replacements = [
        (
            r"private def ngWHiArr : Array Int := #\[.*?\nprivate def ngDen : Int :=",
            arr_block + "\n\nprivate def ngDen : Int :=",
            "ngWHiArr/ngWLoArr",
        ),
        (
            r"private def ngCoeffs : ℕ → ℕ → Int × Int × Int\n(?:  \| [^\n]*\n)+",
            coeffs_block + "\n",
            "ngCoeffs",
        ),
        (
            r"private def ngCert20 : NgKernelCert :=.*?\n\nprivate def checkNgKernelCert",
            certs_block + "\n\nprivate def checkNgKernelCert",
            "ngCert20..ngCert48",
        ),
        (
            r"private def ngSlab0 : NgSlabCert :=.*?\n\nprivate def ngSlabTermNum",
            slabs_block + "\n\nprivate def ngSlabTermNum",
            "ngSlab0..ngSlab3",
        ),
    ]
    out = lean_src
    for pat, repl, label in replacements:
        out, count = re.subn(pat, repl, out, count=1, flags=re.DOTALL)
        if count != 1:
            raise RuntimeError(f"Failed to splice {label} block (matched {count} times)")
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="verify JSON and Lean file match on disk")
    args = ap.parse_args()

    computed = compute_certificate_payload()
    json_bytes = (json.dumps(computed, indent=2) + "\n").encode("utf-8")

    if not os.path.exists(LEAN_PATH):
        sys.exit(f"Missing Lean module: {LEAN_PATH}")
    with open(LEAN_PATH, "rb") as f:
        lean_bytes = f.read()
    spliced_bytes = splice_lean_tables(lean_bytes.decode("utf-8"), computed).encode("utf-8")

    if args.check:
        mismatches = []
        if not os.path.exists(JSON_PATH):
            mismatches.append(JSON_PATH)
        else:
            with open(JSON_PATH, "rb") as f:
                if f.read() != json_bytes:
                    mismatches.append(JSON_PATH)
        if lean_bytes != spliced_bytes:
            mismatches.append(LEAN_PATH)
        if mismatches:
            sys.exit("Out-of-date near-Gaussian files:\n" + "\n".join(mismatches))
        max_line = max(len(ln) for ln in spliced_bytes.decode("utf-8").splitlines())
        print(
            f"OK: near_gaussian.json and RealChaos3NearGaussian.lean match "
            f"(sha256 {computed['sha256'][:12]}..., max_line={max_line})"
        )
    else:
        os.makedirs(os.path.dirname(JSON_PATH), exist_ok=True)
        if not os.path.exists(JSON_PATH) or open(JSON_PATH, "rb").read() != json_bytes:
            with open(JSON_PATH, "wb") as f:
                f.write(json_bytes)
        if lean_bytes != spliced_bytes:
            with open(LEAN_PATH, "wb") as f:
                f.write(spliced_bytes)
        print(
            f"Updated {JSON_PATH} and verified {LEAN_PATH} "
            f"(sha256 {computed['sha256'][:12]}...)"
        )


if __name__ == "__main__":
    main()
