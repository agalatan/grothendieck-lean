#!/usr/bin/env python3
"""Generate or check Grothe/Upper/Bivariate/ from data/upper-bivar/certificate.json.

Agent-ID: gemini-40b2. Refs #793.
All generated Lean files are byte-for-byte reproducible from data/upper-bivar/certificate.json
and Grothe/Upper/Rounding/Data/TCellData.lean using pure Python stdlib only.

Supports:
  1. Piecewise / per-step j(s) sub-arcs (`mean_arcs`, `mean_j_certs`, or single `j_cert` / `jQ`)
     across smoothed (`tcell` / custom cell), 1D phase (`phase`), and 1D antisymmetric (`tig`);
  2. Full Parseval head-square subtraction (`energy_floor` / `energyFloor_num`, falling back to
     `linearFloor^2 * rhoQ^2` when omitted);
  3. Custom Pythagorean-smoothed `tcell` tables (`cell_params`: 6 Pythagorean integers
     `{cn, sn, chyp, se, ce, ehyp}` only — never raw `RowI` intervals in `certificate.json`),
     deterministically generating `Grothe/Upper/Bivariate/SmoothedTable.lean` (and chained
     `SmoothedTable2.lean` if an additional custom table is used);
  4. Multi-file contour sharding (`ContourChecks/Channel{m}/Part{g}.lean`, 16-step chunks with
     `Elab.async false` and stride-3 import chaining) so every `lean` process stays near 2.6 GiB
     RSS and unbounded droplet builds never over-parallelize.
"""
import argparse
from fractions import Fraction
import json
import multiprocessing as mp
import operator
from pathlib import Path
import re
import sys
from typing import Any

DEFAULT_ROOT = Path(__file__).resolve().parents[1]
REL_CERT = Path("data/upper-bivar/certificate.json")
REL_TCELL_DATA = Path("Grothe/Upper/Rounding/Data/TCellData.lean")
REL_OUT = Path("Grothe/Upper/Bivariate")

SUBARC_CHUNK = 16
REG_CHUNK = 32
SHARD_MAX_THMS = 3
SHARD_CHAIN_WIDTH = 2
D64 = 1 << 64
D64_SQ = 1 << 128
D_LAG = 1 << 1024
DEFAULT_TCELL_PARAMS = (23187, 7084, 24245, 87841, 43920, 98209)
PI_LO20_Q = Fraction(314159265358979323846, 10**20)
TM_ZERO = (0, 0, 0, 0)
TM_ONE = (D64, 0, 0, 0)
DEC_BYTE64 = [(r - 49 if r > 92 else r - 48) for r in range(256)]

_SMOOTH_CACHE: dict[str, Any] = {}
_MP_STATE: dict[str, Any] = {}


# ==============================================================================
# Pure-stdlib exact 1024-bit port of `Grothe.Upper.Kernel.Cell.computeSmoothedRows`
# ==============================================================================


def _parse_tcell_arrays(tcell_path: Path) -> tuple[list[list[int]], list[list[int]]]:
    txt = tcell_path.read_text(encoding="utf-8")
    m_cre = re.search(r"def tcellCreStrs : List String := \[(.*?)\n\]", txt, re.S)
    m_cim = re.search(r"def tcellCimStrs : List String := \[(.*?)\n\]", txt, re.S)
    assert m_cre is not None and m_cim is not None, f"missing tcellCreStrs/CimStrs in {tcell_path}"

    def _decode(block: str) -> list[list[int]]:
        strs = re.findall(r'"([^"]+)"', block)
        assert len(strs) == 36, f"expected 36 Fourier slices, got {len(strs)}"
        dec = DEC_BYTE64
        out: list[list[int]] = []
        for s in strs:
            ba = s.encode("ascii")
            assert len(ba) == 20480
            out.append(
                [
                    (
                        dec[ba[off]]
                        | (dec[ba[off + 1]] << 6)
                        | (dec[ba[off + 2]] << 12)
                        | (dec[ba[off + 3]] << 18)
                        | (dec[ba[off + 4]] << 24)
                    )
                    - 33554432
                    for off in range(0, 20480, 5)
                ]
            )
        return out

    return _decode(m_cre.group(1)), _decode(m_cim.group(1))


def _build_binom_and_lag_mids() -> tuple[list[list[int]], list[list[tuple[list[int], int]]]]:
    binom = [[1]]
    cur = [1]
    for _ in range(251):
        d = len(cur)
        cur = [1] + [cur[j - 1] + cur[j] for j in range(1, d)] + [1]
        binom.append(cur)

    exp_arr: list[tuple[int, int]] = [(D_LAG, D_LAG)]
    d_lag_sq = 1 << 2048
    for i in range(1, 65):
        s_num = 9 * i * i
        t_lo = t_hi = a_lo = a_hi = D_LAG
        for k in range(1, 481):
            den = 1024 * k
            t_lo = (t_lo * s_num) // den
            t_hi = -((-(t_hi * s_num)) // den)
            a_lo += t_lo
            a_hi += t_hi
        rem_hi = 2 * (-((-t_hi * s_num) // (1024 * 481)))
        exp_arr.append((d_lag_sq // (a_hi + rem_hi), -((-d_lag_sq) // a_lo)))

    m_rows: list[list[tuple[list[int], int]]] = []
    for a in range(19):
        sh_pow = 5 * (a + 2)
        ap2 = a + 2
        f0_list = [(0, 0)]
        bdy0 = [(0, 0)]
        for i in range(1, 65):
            r_pow_num = (3 * i) ** ap2
            e_lo, e_hi = exp_arr[i]
            p_lo = (e_lo * r_pow_num) >> sh_pow
            p_hi = -((-(e_hi * r_pow_num)) >> sh_pow)
            t_lo = (p_lo * 2) // ap2
            t_hi = -((-(p_hi * 2)) // ap2)
            s_lo, s_hi = t_lo, t_hi
            s_num9 = 9 * i * i
            for k in range(1, 481):
                den = 512 * (ap2 + 2 * k)
                t_lo = (t_lo * s_num9) // den
                t_hi = -((-(t_hi * s_num9)) // den)
                s_lo += t_lo
                s_hi += t_hi
            rem = 2 * (-((-t_hi * s_num9) // (512 * (ap2 + 962))))
            f0_list.append((s_lo, s_hi + rem))
            bdy0.append((p_lo, p_hi))

        def _extract_mid(row: list[tuple[int, int]]) -> tuple[list[int], int]:
            ints: list[int] = []
            for lo, hi in row:
                bp0, bp1 = lo >> 416, -((-hi) >> 416)
                assert bp1 - bp0 <= 2, "lagTable1024 width check failed"
                ints.append((bp0 + bp1) >> 1)
            return ints, sum(abs(x) for x in ints)

        jc = [(f0_list[i + 1][0] - f0_list[i][1], f0_list[i + 1][1] - f0_list[i][0]) for i in range(64)]
        ma_list: list[tuple[list[int], int]] = [_extract_mid(jc)]
        bdym1 = [(0, 0)] * 65
        for n in range(250):
            c1 = -(2 * n + a)
            den_j = 2 * (n + 1)
            jn: list[tuple[int, int]] = []
            for i in range(64):
                j_lo, j_hi = jc[i]
                t1_lo, t1_hi = j_hi * c1, j_lo * c1
                sub_lo = bdy0[i + 1][0] - bdy0[i][1]
                sub_hi = bdy0[i + 1][1] - bdy0[i][0]
                s_lo, s_hi = t1_lo - 2 * sub_hi, t1_hi - 2 * sub_lo
                jn.append((s_lo // den_j, -((-s_hi) // den_j)))
            ma_list.append(_extract_mid(jn))
            bdy_next = [(0, 0)]
            c2 = -(n + a)
            den_b = n + 1
            base_s = 1024 * (2 * n + 1 + a)
            for i in range(1, 65):
                num_s = 9 * i * i - base_s
                b0_lo, b0_hi = bdy0[i]
                if num_s >= 0:
                    m_lo, m_hi = b0_lo * num_s, b0_hi * num_s
                else:
                    m_lo, m_hi = b0_hi * num_s, b0_lo * num_s
                p1_lo, p1_hi = m_lo >> 10, -((-m_hi) >> 10)
                bm_lo, bm_hi = bdym1[i]
                sb_lo, sb_hi = p1_lo + bm_hi * c2, p1_hi + bm_lo * c2
                bdy_next.append((sb_lo // den_b, -((-sb_hi) // den_b)))
            jc, bdym1, bdy0 = jn, bdy0, bdy_next
        m_rows.append(ma_list)
    return binom, m_rows


def _gmid_worker(idx_m: int) -> tuple[int, list[list[tuple[int, int]]]]:
    cre_slice = _MP_STATE["cre"][idx_m]
    cim_slice = _MP_STATE["cim"][idx_m]
    m_rows = _MP_STATE["m_rows"]
    binom = _MP_STATE["binom"]
    mul = operator.mul

    m_signed = idx_m - 17
    a = abs(m_signed)
    b = abs(1 - m_signed)
    k0 = (a + b - 1) // 2
    nr = 250 - k0
    ma_rows = m_rows[a]
    mb_rows = m_rows[b]
    cre_cols = [[cre_slice[64 * i + j] for i in range(64)] for j in range(64)]
    cim_cols = [[cim_slice[64 * i + j] for i in range(64)] for j in range(64)]
    abs_cre = [abs(x) for x in cre_slice]
    abs_cim = [abs(x) for x in cim_slice]
    sum_cre, sum_cim = sum(abs_cre), sum(abs_cim)
    max_cre, max_cim = max(abs_cre), max(abs_cim)

    g_re = [[sum(map(mul, ma_rows[n1][0], col)) for col in cre_cols] for n1 in range(nr + 1)]
    g_im = [[sum(map(mul, ma_rows[n1][0], col)) for col in cim_cols] for n1 in range(nr + 1)]

    gm_m: list[list[tuple[int, int]]] = []
    for n1 in range(nr + 1):
        sma = ma_rows[n1][1]
        gr_row = g_re[n1]
        gi_row = g_im[n1]
        gm_n1: list[tuple[int, int]] = []
        for n2 in range(nr + 1 - n1):
            mb, smb = mb_rows[n2]
            pre = sum(map(mul, gr_row, mb))
            pim = sum(map(mul, gi_row, mb))
            sm64 = 64 * (sma + smb)
            err_re = max_cre * sm64 + sum_cre
            err_im = max_cim * sm64 + sum_cim
            re_lo, re_hi = (pre - err_re) >> 680, -((-(pre + err_re)) >> 680)
            im_lo, im_hi = (pim - err_im) >> 680, -((-(pim + err_im)) >> 680)
            s = n1 + n2
            rf = 1
            for r in range(1, k0 + 1):
                rf *= s + r
            den_g = (binom[s][n1] * rf) << 48
            mr0, mr1 = re_lo // den_g, -((-re_hi) // den_g)
            mi0, mi1 = im_lo // den_g, -((-im_hi) // den_g)
            assert mr1 - mr0 <= 2 and mi1 - mi0 <= 2, "gammaOK width check failed"
            gm_n1.append(((mr0 + mr1) >> 1, (mi0 + mi1) >> 1))
        gm_m.append(gm_n1)
    return idx_m, gm_m


def _k_worker(k: int) -> list[tuple[int, int, int, int]]:
    g_mid = _MP_STATE["g_mid"]
    binom = _MP_STATE["binom"]
    b_mid_512 = _MP_STATE["b_mid_512"]
    b_mid_400 = _MP_STATE["b_mid_400"]
    mul = operator.mul

    max_d2 = min(167, 250 - k)
    kp1 = k + 1
    bands: list[tuple[int, int, list[int], list[int], int, int]] = []
    for j1 in range(k + 2):
        j2_lo = max(0, j1 - 18)
        j2_hi = min(kp1, j1 + 18)
        gre_b: list[int] = []
        gim_b: list[int] = []
        for j2 in range(j2_lo, j2_hi):
            idx_m = (j1 - j2) + 17
            n1 = j1 if j1 < j2 else j2
            n2 = (kp1 - j1) if (kp1 - j1) < (k - j2) else (k - j2)
            gr, gi = g_mid[idx_m][n1][n2]
            gre_b.append(gr)
            gim_b.append(gi)
        bands.append((j2_lo, j2_hi, gre_b, gim_b, sum(abs(x) for x in gre_b), sum(abs(x) for x in gim_b)))

    re_q2: list[tuple[list[int], int]] = []
    im_q2: list[tuple[list[int], int]] = []
    for q2 in range(max_d2 + 1):
        q1 = (k - q2) if q2 <= k else 0
        b2_raw, sb2 = b_mid_512[q2][q1]
        b2_pad = b2_raw + [0] * (kp1 - len(b2_raw)) if len(b2_raw) < kp1 else b2_raw
        r_arr: list[int] = []
        i_arr: list[int] = []
        sb2_kp1 = sb2 + kp1
        for j2_lo, j2_hi, gre_b, gim_b, sgre, sgim in bands:
            b_sub = b2_pad[j2_lo:j2_hi]
            dot_re = sum(map(mul, gre_b, b_sub))
            dot_im = sum(map(mul, gim_b, b_sub))
            err_re = sgre + sb2_kp1
            err_im = sgim + sb2_kp1
            mr0, mr1 = (dot_re - err_re) >> 624, -((-(dot_re + err_re)) >> 624)
            mi0, mi1 = (dot_im - err_im) >> 624, -((-(dot_im + err_im)) >> 624)
            assert mr1 - mr0 <= 2 and mi1 - mi0 <= 2, f"t1OK width check failed at k={k}, q2={q2}"
            r_arr.append((mr0 + mr1) >> 1)
            i_arr.append((mi0 + mi1) >> 1)
        re_q2.append((r_arr, sum(abs(x) for x in r_arr)))
        im_q2.append((i_arr, sum(abs(x) for x in i_arr)))

    kp2 = k + 2
    b_kp1 = binom[kp1]
    b_k = binom[k]
    out: list[tuple[int, int, int, int]] = []
    for d2 in range(max_d2 + 1):
        d1 = 2 * k + 1 - d2
        if d1 < 0 or d1 + 3 * d2 > 501:
            continue
        acc_lo = acc_hi = 0
        p2_min = 0 if d2 <= k else (d2 - k)
        p2_max = d2 if d2 <= kp1 else kp1
        for p2 in range(p2_min, p2_max + 1):
            q2 = d2 - p2
            p1 = kp1 - p2
            q1 = k - q2
            b1_row, sb1 = b_mid_400[p2][p1]
            t1_re, st_re = re_q2[q2]
            t1_im, st_im = im_q2[q2]
            dot_re = sum(map(mul, b1_row, t1_re))
            dot_im = sum(map(mul, b1_row, t1_im))
            err_re = sb1 + st_re + kp2
            err_im = sb1 + st_im + kp2
            cre_lo, cre_hi = (dot_re - err_re) >> 512, -((-(dot_re + err_re)) >> 512)
            cim_lo, cim_hi = (dot_im - err_im) >> 512, -((-(dot_im + err_im)) >> 512)
            sr_lo = cre_lo * cre_lo if cre_lo >= 0 else (cre_hi * cre_hi if cre_hi <= 0 else 0)
            sr_hi = max(cre_lo * cre_lo, cre_hi * cre_hi)
            si_lo = cim_lo * cim_lo if cim_lo >= 0 else (cim_hi * cim_hi if cim_hi <= 0 else 0)
            si_hi = max(cim_lo * cim_lo, cim_hi * cim_hi)
            bp = b_kp1[p1] * b_k[q1]
            n_lo = ((sr_lo + si_lo) * bp) >> 448
            n_hi = -((-((sr_hi + si_hi) * bp)) >> 448)
            acc_lo += n_lo // kp1
            acc_hi += -((-n_hi) // kp1)
        out.append((d2, d1, acc_lo, acc_hi))
    return out


def _ensure_gamma_cached(tcell_path: Path) -> None:
    cache_id = str(tcell_path.resolve())
    if _SMOOTH_CACHE.get("tcell_path") == cache_id and "g_mid" in _SMOOTH_CACHE:
        return
    workers = min(12, max(1, mp.cpu_count() or 1))
    cre, cim = _parse_tcell_arrays(tcell_path)
    binom, m_rows = _build_binom_and_lag_mids()
    _MP_STATE["cre"] = cre
    _MP_STATE["cim"] = cim
    _MP_STATE["binom"] = binom
    _MP_STATE["m_rows"] = m_rows
    g_mid: list[list[list[tuple[int, int]]]] = [[] for _ in range(36)]
    if workers > 1 and "fork" in mp.get_all_start_methods():
        ctx = mp.get_context("fork")
        with ctx.Pool(processes=workers) as pool:
            for idx_m, gm_m in pool.imap_unordered(_gmid_worker, range(36)):
                g_mid[idx_m] = gm_m
    else:
        for idx_m in range(36):
            _, gm_m = _gmid_worker(idx_m)
            g_mid[idx_m] = gm_m
    _SMOOTH_CACHE["tcell_path"] = cache_id
    _SMOOTH_CACHE["binom"] = binom
    _SMOOTH_CACHE["g_mid"] = g_mid


def _compute_smoothed_rows(
    pyth: tuple[int, int, int, int, int, int],
    tcell_path: Path,
) -> list[tuple[int, list[tuple[int, tuple[int, int]]]]]:
    cache_key = f"rows_{tcell_path.resolve()}_{pyth}"
    if cache_key in _SMOOTH_CACHE:
        return _SMOOTH_CACHE[cache_key]
    _ensure_gamma_cached(tcell_path)
    cn, sn, chyp, se, ce, ehyp = pyth
    assert cn > 0 and sn > 0 and chyp > 0 and se > 0 and ce > 0 and ehyp > 0
    assert cn * cn + sn * sn == chyp * chyp, f"non-Pythagorean (cn, sn, chyp): {(cn, sn, chyp)}"
    assert se * se + ce * ce == ehyp * ehyp, f"non-Pythagorean (se, ce, ehyp): {(se, ce, ehyp)}"

    den_m = ehyp * chyp
    u0_n, u1_n = ehyp * cn, -(se * sn)
    v0_n, v1_n = ehyp * sn, se * cn

    def _step_row(c0: int, c1: int, prev: list[tuple[int, int]]) -> list[tuple[int, int]]:
        d = len(prev) - 1
        res: list[tuple[int, int]] = []
        for j in range(d + 2):
            if j == 0:
                t0_lo = t0_hi = 0
            else:
                p_lo, p_hi = prev[j - 1]
                t0_lo, t0_hi = (p_lo * c0, p_hi * c0) if c0 >= 0 else (p_hi * c0, p_lo * c0)
            if d < j:
                t1_lo = t1_hi = 0
            else:
                p_lo, p_hi = prev[j]
                t1_lo, t1_hi = (p_lo * c1, p_hi * c1) if c1 >= 0 else (p_hi * c1, p_lo * c1)
            s_lo, s_hi = t0_lo + t1_lo, t0_hi + t1_hi
            res.append((s_lo // den_m, -((-s_hi) // den_m)))
        return res

    row0s = [[(D_LAG, D_LAG)]]
    cur = row0s[0]
    for _ in range(167):
        cur = _step_row(v0_n, v1_n, cur)
        row0s.append(cur)

    b_mid_512: list[list[tuple[list[int], int]]] = []
    b_mid_400: list[list[tuple[list[int], int]]] = []
    for b in range(168):
        cur = row0s[b]
        tb = [cur]
        for _ in range(251 - b):
            cur = _step_row(u0_n, u1_n, cur)
            tb.append(cur)
        m512_b: list[tuple[list[int], int]] = []
        m400_b: list[tuple[list[int], int]] = []
        for row in tb:
            ints512: list[int] = []
            ints400: list[int] = []
            for lo, hi in row:
                bp0, bp1 = lo >> 512, -((-hi) >> 512)
                assert bp1 - bp0 <= 2, "bOK 512 width check failed"
                ints512.append((bp0 + bp1) >> 1)
                cp0, cp1 = lo >> 624, -((-hi) >> 624)
                assert cp1 - cp0 <= 2, "bOK 400 width check failed"
                ints400.append((cp0 + cp1) >> 1)
            m512_b.append((ints512, sum(abs(x) for x in ints512)))
            m400_b.append((ints400, sum(abs(x) for x in ints400)))
        b_mid_512.append(m512_b)
        b_mid_400.append(m400_b)

    _MP_STATE["binom"] = _SMOOTH_CACHE["binom"]
    _MP_STATE["g_mid"] = _SMOOTH_CACHE["g_mid"]
    _MP_STATE["b_mid_512"] = b_mid_512
    _MP_STATE["b_mid_400"] = b_mid_400

    workers = min(12, max(1, mp.cpu_count() or 1))
    row_maps: list[dict[int, tuple[int, int]]] = [{} for _ in range(168)]
    if workers > 1 and "fork" in mp.get_all_start_methods():
        ctx = mp.get_context("fork")
        with ctx.Pool(processes=workers) as pool:
            for chunk in pool.imap_unordered(_k_worker, range(251), chunksize=4):
                for d2, d1, lo, hi in chunk:
                    row_maps[d2][d1] = (lo, hi)
    else:
        for k in range(251):
            for d2, d1, lo, hi in _k_worker(k):
                row_maps[d2][d1] = (lo, hi)

    rows_out: list[tuple[int, list[tuple[int, tuple[int, int]]]]] = []
    for d2 in range(168):
        n_start = 1 - (d2 & 1)
        n_count = (501 - 3 * d2 - n_start) // 2 + 1
        rows_out.append((d2, [(n_start + 2 * t, row_maps[d2][n_start + 2 * t]) for t in range(n_count)]))
    _SMOOTH_CACHE[cache_key] = rows_out
    return rows_out


def _format_smoothed_table_lean(
    rows: list[tuple[int, list[tuple[int, tuple[int, int]]]]],
    pyth: tuple[int, int, int, int, int, int],
    t_idx: int,
) -> str:
    cn, sn, chyp, se, ce, ehyp = pyth
    suf = "" if t_idx == 0 else str(t_idx + 1)
    row_pref = f"customTCell{suf}Row"
    rows_def = f"customTCellRows{suf}"
    thm_name = f"custom_tcell_rows{suf}_ok"

    imports = [
        "import Grothe.Upper.Kernel.CellKernel",
        "import Grothe.Upper.Rounding.Data.TCellData",
    ]
    if t_idx >= 1:
        prev_suf = "" if t_idx == 1 else str(t_idx)
        imports.append(f"import Grothe.Upper.Bivariate.SmoothedTable{prev_suf}")

    lines = [
        *imports,
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        f"# Precomputed Hermite-Laguerre overlap table for resmoothed `T_cell`{f' #{t_idx + 1}' if t_idx else ''}",
        "",
        f"Pythagorean parameters: `({cn}/{chyp}, {sn}/{chyp})`, `({se}/{ehyp}, {ce}/{ehyp})`.",
        "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
        "Agent-ID: gemini-40b2",
        "-/",
        "",
        "namespace Grothe.Upper.Bivariate",
        "",
        "open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Data",
        "",
    ]

    def _emit_pair(d1: int, lo: int, hi: int, indent: str, comma: str) -> list[str]:
        one = f"{indent}({d1}, ⟨{lo}, {hi}⟩){comma}"
        if len(one) <= 100:
            return [one]
        two_b = f"{indent}  ⟨{lo}, {hi}⟩){comma}"
        if len(two_b) <= 100:
            return [f"{indent}({d1},", two_b]
        return [
            f"{indent}({d1},",
            f"{indent}  ⟨{lo},",
            f"{indent}   {hi}⟩){comma}",
        ]

    for d2, entries in rows:
        if len(entries) > 16:
            lines.append(f"private def {row_pref}_{d2} : RowI :=")
            lines.append(f"  ({d2}, ([")
            n_chunks = (len(entries) + 15) // 16
            for c_idx in range(n_chunks):
                sub = entries[16 * c_idx : 16 * (c_idx + 1)]
                c_comma = "," if c_idx + 1 < n_chunks else ""
                lines.append("    [")
                for e_idx, (d1, (lo, hi)) in enumerate(sub):
                    e_comma = "," if e_idx + 1 < len(sub) else ""
                    lines.extend(_emit_pair(d1, lo, hi, "      ", e_comma))
                lines.append(f"    ]{c_comma}")
            lines.append("  ] : List (List (Nat × Ival))).flatten)")
        else:
            lines.append(f"private def {row_pref}_{d2} : RowI :=")
            lines.append(f"  ({d2}, [")
            for e_idx, (d1, (lo, hi)) in enumerate(entries):
                e_comma = "," if e_idx + 1 < len(entries) else ""
                lines.extend(_emit_pair(d1, lo, hi, "    ", e_comma))
            lines.append("  ])")

    lines.append("")
    lines.append(f"def {rows_def} : List RowI := ([")
    row_names = [f"{row_pref}_{d2}" for d2 in range(168)]
    n_rchunks = (168 + 15) // 16
    for rc_idx in range(n_rchunks):
        rsub = row_names[16 * rc_idx : 16 * (rc_idx + 1)]
        rc_comma = "," if rc_idx + 1 < n_rchunks else ""
        lines.append("  [")
        lines.append(wrap_list(rsub, indent="    "))
        lines.append(f"  ]{rc_comma}")
    lines.extend(
        [
            "] : List (List RowI)).flatten",
            "",
            f"theorem {thm_name} :",
            f"    smoothedRowsCheck tcellCreArr tcellCimArr {cn} {sn} {chyp} {se} {ce} {ehyp}",
            f"      {rows_def} = true := by",
            "  native_decide",
            "",
            "end Grothe.Upper.Bivariate",
            "",
        ]
    )
    return "\n".join(lines)


# ==============================================================================
# TaylorModel (`TM2`) Simpson sub-arc checkpoint evaluator
# ==============================================================================


def _parse_rat(val: Any) -> Fraction:
    if isinstance(val, Fraction):
        return val
    if isinstance(val, int):
        return Fraction(val, 1)
    if isinstance(val, str):
        if "/" in val:
            n_s, d_s = val.split("/", 1)
            return Fraction(int(n_s.strip()), int(d_s.strip()))
        return Fraction(val.strip())
    if isinstance(val, (list, tuple)) and len(val) == 2:
        return Fraction(int(val[0]), int(val[1]))
    raise ValueError(f"Unsupported rational representation: {val!r}")


def _fmt_rat(q: Fraction) -> str:
    if q.numerator == 0:
        return "0"
    if q.denominator == 1:
        return str(q.numerator)
    return f"{q.numerator} / {q.denominator}"


def _of_rat_down64(q: Fraction) -> int:
    return (q.numerator * D64) // q.denominator


def _of_rat_tm(q: Fraction) -> tuple[int, int, int, int]:
    return (_of_rat_down64(q), 0, 0, 1)


def _tm_add(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (a[0] + b[0], a[1] + b[1], a[2] + b[2], a[3] + b[3])


def _tm_sub(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (a[0] - b[0], a[1] - b[1], a[2] - b[2], a[3] + b[3])


def _tm_neg(a: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (-a[0], -a[1], -a[2], a[3])


def _tm_double(a: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (2 * a[0], 2 * a[1], 2 * a[2], 2 * a[3])


def _tm_half(a: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    return (a[0] // 2, a[1] // 2, a[2] // 2, (a[3] + 1) // 2 + 2)


def _tm_mul(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    ac, ad, aq, ar = a
    bc, bd, bq, br = b
    c = (ac * bc) // D64
    d = (ac * bd + ad * bc) // D64
    q = (ac * bq + ad * bd + aq * bc) // D64
    b1 = abs(ac) + abs(ad) + abs(aq)
    b2 = abs(bc) + abs(bd) + abs(bq)
    t3 = abs(ad * bq + aq * bd)
    t4 = abs(aq) * abs(bq)
    tr = t3 + t4 + ar * b2 + br * b1 + ar * br
    fup = 0 if tr == 0 else ((tr - 1) // D64) + 1
    return (c, d, q, fup + 3)


def _tm_lo(a: tuple[int, int, int, int]) -> int:
    return a[0] - (abs(a[1]) + abs(a[2]) + a[3])


def _tm_inv_pos(a: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    ac, ad, aq, ar = a
    lo = _tm_lo(a)
    assert ac >= 0 and lo > 0, "tmInvPos non-positive enclosure"
    ic = D64_SQ // ac
    ic2 = (ic * ic) // D64
    d2 = ((-ad) * ic2) // D64
    d2c = (((ad * ad) // D64) * ic) // D64
    q2 = ((d2c - aq) * ic2) // D64
    res = _tm_sub(TM_ONE, _tm_mul(a, (ic, d2, q2, 0)))
    ah = abs(res[0]) + abs(res[1]) + abs(res[2]) + res[3]
    num = ah * D64
    rem = 0 if num == 0 else ((num - 1) // lo) + 1
    return (ic, d2, q2, rem)


def _tmc_mul(z, w):
    return (
        _tm_sub(_tm_mul(z[0], w[0]), _tm_mul(z[1], w[1])),
        _tm_add(_tm_mul(z[0], w[1]), _tm_mul(z[1], w[0])),
    )


def _tmc_horner(x, cs):
    acc = (TM_ZERO, TM_ZERO)
    for c in reversed(cs):
        acc = (_tm_add(c, _tmc_mul(x, acc)[0]), _tmc_mul(x, acc)[1])
    return acc


def _eval_odd_poly(cs, t):
    t2 = _tmc_mul(t, t)
    return _tmc_mul(t, _tmc_horner(t2, cs))


def _circle_tm(rho_tm, sm: int, h: int):
    s = (sm, h, 0, 0)
    s2 = _tm_mul(s, s)
    one_ps2 = _tm_add(TM_ONE, s2)
    di = _tm_inv_pos(one_ps2)
    t = (
        _tm_mul(_tm_mul(rho_tm, _tm_sub(TM_ONE, s2)), di),
        _tm_mul(_tm_mul(rho_tm, _tm_double(s)), di),
    )
    return t, one_ps2


def _gauss_2x2_den_tm(R, j_tm, j16sq):
    def inv_im(neg: bool):
        ra, rb, rc = (
            (
                (_tm_neg(R[0][0]), _tm_neg(R[0][1])),
                (_tm_neg(R[1][0]), _tm_neg(R[1][1])),
                (_tm_neg(R[2][0]), _tm_neg(R[2][1])),
            )
            if neg
            else R
        )
        m_00 = (_tm_sub(TM_ONE, ra[0]), _tm_sub(TM_ZERO, ra[1]))
        m_01 = (_tm_neg(rb[0]), _tm_neg(rb[1]))
        m_11 = (_tm_sub(TM_ONE, rc[0]), _tm_sub(TM_ZERO, rc[1]))
        d = (
            _tm_sub(_tmc_mul(m_00, m_11)[0], _tmc_mul(m_01, m_01)[0]),
            _tm_sub(_tmc_mul(m_00, m_11)[1], _tmc_mul(m_01, m_01)[1]),
        )
        nd = _tm_add(_tm_mul(d[0], d[0]), _tm_mul(d[1], d[1]))
        ndi = _tm_inv_pos(nd)
        di = (_tm_mul(d[0], ndi), _tm_neg(_tm_mul(d[1], ndi)))
        c_mid = _tmc_mul(m_01, di)
        return ((_tmc_mul(m_11, di), (_tm_neg(c_mid[0]), _tm_neg(c_mid[1])), _tm_mul_c(m_00, di)), nd)

    def _tm_mul_c(x, y):
        return _tmc_mul(x, y)

    (ip, np), (im, nm) = inv_im(False), inv_im(True)
    gpa, gpb, gpc = _tm_sub(ip[0][0], j_tm), ip[1][0], _tm_sub(ip[2][0], j_tm)
    gma, gmb, gmc = _tm_sub(im[0][0], j_tm), im[1][0], _tm_sub(im[2][0], j_tm)
    za, zb, zc = _tm_half(_tm_add(gpa, gma)), _tm_half(_tm_add(gpb, gmb)), _tm_half(_tm_add(gpc, gmc))
    zdet = _tm_sub(_tm_mul(za, zc), _tm_mul(zb, zb))
    assert _tm_lo(za) > 0 and _tm_lo(zdet) > 0, "Z.PD gate failed"
    zdi = _tm_inv_pos(zdet)
    zia, zib, zic = _tm_mul(zc, zdi), _tm_neg(_tm_mul(zb, zdi)), _tm_mul(za, zdi)
    m00_s = _tm_add(_tm_mul(gma, zia), _tm_mul(gmb, zib))
    m01_s = _tm_add(_tm_mul(gma, zib), _tm_mul(gmb, zic))
    m10_s = _tm_add(_tm_mul(gmb, zia), _tm_mul(gmc, zib))
    m11_s = _tm_add(_tm_mul(gmb, zib), _tm_mul(gmc, zic))
    ta = _tm_add(_tm_mul(m00_s, gpa), _tm_mul(m01_s, gpb))
    tb = _tm_add(_tm_mul(m00_s, gpb), _tm_mul(m01_s, gpc))
    tc = _tm_add(_tm_mul(m10_s, gpb), _tm_mul(m11_s, gpc))
    tdet = _tm_sub(_tm_mul(ta, tc), _tm_mul(tb, tb))
    assert _tm_lo(ta) > 0 and _tm_lo(tdet) > 0, "T.PD gate failed"
    cia = _tm_half(_tm_sub(ip[0][1], im[0][1]))
    cib = _tm_half(_tm_sub(ip[1][1], im[1][1]))
    cic = _tm_half(_tm_sub(ip[2][1], im[2][1]))
    cia2, cib2, cic2 = _tm_mul(cia, cia), _tm_mul(cib, cib), _tm_mul(cic, cic)
    ciab, cibc = _tm_mul(cia, cib), _tm_mul(cib, cic)
    sa = _tm_add(_tm_add(_tm_mul(zia, cia2), _tm_double(_tm_mul(zib, ciab))), _tm_mul(zic, cib2))
    sb = _tm_add(
        _tm_add(_tm_mul(zia, ciab), _tm_mul(zib, _tm_add(_tm_mul(cia, cic), cib2))),
        _tm_mul(zic, cibc),
    )
    sc = _tm_add(_tm_add(_tm_mul(zia, cib2), _tm_double(_tm_mul(zib, cibc))), _tm_mul(zic, cic2))
    tea, teb, tec = _tm_add(_tm_add(za, sa), j_tm), _tm_add(zb, sb), _tm_add(_tm_add(zc, sc), j_tm)
    tja, tjc = _tm_add(ta, j_tm), _tm_add(tc, j_tm)
    dtj = _tm_sub(_tm_mul(tja, tjc), _tm_mul(tb, tb))
    dtej = _tm_sub(_tm_mul(tea, tec), _tm_mul(teb, teb))
    return _tm_mul(_tm_mul(_tm_mul(j16sq, _tm_mul(np, nm)), zdet), _tm_mul(dtj, dtej))


def _gauss_1d_factor_tm(r, j_tm, omj_tm, om2j_tm, j2_tm):
    x2 = _tm_mul(r[0], r[0])
    y2 = _tm_mul(r[1], r[1])
    u = _tm_add(_tm_sub(TM_ONE, x2), y2)
    ui = _tm_inv_pos(u)
    w = _tm_mul(y2, ui)
    s_term = _tm_add(u, _tm_double(_tm_double(_tm_mul(x2, w))))
    denom = _tm_sub(TM_ONE, _tm_mul(j_tm, s_term))
    deni = _tm_inv_pos(denom)
    t_gate = _tm_add(_tm_sub(om2j_tm, w), _tm_mul(j2_tm, s_term))
    num1 = _tm_sub(omj_tm, w)
    num2 = _tm_sub(_tm_add(TM_ONE, y2), _tm_mul(j_tm, u))
    assert _tm_lo(t_gate) > 0 and _tm_lo(num1) > 0 and _tm_lo(num2) > 0, "1D factor gate failed"
    return _tm_mul(_tm_mul(num1, num2), deni)


def _coalesce_arcs(arcs: list[tuple[Fraction, list[int]]]) -> list[tuple[Fraction, list[int]]]:
    out: list[tuple[Fraction, list[int]]] = []
    for jq, steps in arcs:
        if not steps:
            continue
        assert jq > 0, f"non-positive j_cert: {jq}"
        if out and out[-1][0] == jq:
            out[-1][1].extend(steps)
        else:
            out.append((jq, list(steps)))
    return out


def _extract_mean_arcs(c: dict) -> list[tuple[Fraction, list[int]]]:
    if "mean_arcs" in c:
        raw = [
            (_parse_rat(a["j_cert"] if "j_cert" in a else a["jQ"]), [int(w) for w in a["steps"]])
            for a in c["mean_arcs"]
        ]
        return _coalesce_arcs(raw)
    if "mean_j_certs" in c:
        steps = [int(w) for w in c["mean_steps"]]
        j_list = [_parse_rat(j) for j in c["mean_j_certs"]]
        assert len(steps) == len(j_list), "mean_steps and mean_j_certs length mismatch"
        return _coalesce_arcs([(jq, [w]) for w, jq in zip(steps, j_list)])
    jq = _parse_rat(c["j_cert"] if "j_cert" in c else c["jQ"])
    return _coalesce_arcs([(jq, [int(w) for w in c["mean_steps"]])])


def _chunk_arcs(
    arcs: list[tuple[Fraction, list[int]]], chunk_size: int = SUBARC_CHUNK
) -> list[list[tuple[Fraction, list[int]]]]:
    chunks: list[list[tuple[Fraction, list[int]]]] = []
    cur: list[tuple[Fraction, list[int]]] = []
    cur_cnt = 0
    for jq, steps in arcs:
        idx = 0
        while idx < len(steps):
            rem = chunk_size - cur_cnt
            take = steps[idx : idx + rem]
            cur.append((jq, take))
            cur_cnt += len(take)
            idx += len(take)
            if cur_cnt == chunk_size:
                chunks.append(cur)
                cur = []
                cur_cnt = 0
    if cur:
        chunks.append(cur)
    return chunks


def _parse_pyth(raw: Any) -> tuple[int, int, int, int, int, int]:
    if isinstance(raw, dict):
        pyth = (
            int(raw["cn"]),
            int(raw["sn"]),
            int(raw["chyp"]),
            int(raw["se"]),
            int(raw["ce"]),
            int(raw["ehyp"]),
        )
    elif isinstance(raw, (list, tuple)) and len(raw) == 6:
        pyth = tuple(int(x) for x in raw)  # type: ignore[assignment]
    else:
        raise ValueError(f"Unsupported cell_params format: {raw!r}")
    cn, sn, chyp, se, ce, ehyp = pyth
    assert cn > 0 and sn > 0 and chyp > 0 and se > 0 and ce > 0 and ehyp > 0
    assert cn * cn + sn * sn == chyp * chyp, f"cn^2 + sn^2 != chyp^2: {pyth}"
    assert se * se + ce * ce == ehyp * ehyp, f"se^2 + ce^2 != ehyp^2: {pyth}"
    return pyth


def _extract_tcell_params(c: dict, dat: dict) -> tuple[int, int, int, int, int, int]:
    assert "rows" not in c and "tcell_rows" not in c and "smoothed_rows" not in c, (
        "AGENTS.md §13 provenance: certificate.json must store only Pythagorean integers, not RowI!"
    )
    if "cell_params" in c and c["cell_params"] is not None:
        return _parse_pyth(c["cell_params"])
    if "table_idx" in c and "custom_tcell_tables" in dat:
        idx = int(c["table_idx"])
        if idx >= 0:
            return _parse_pyth(dat["custom_tcell_tables"][idx])
    return DEFAULT_TCELL_PARAMS


def _extract_rho(c: dict) -> Fraction:
    return _parse_rat(c["rho"] if "rho" in c else c["rhoQ"])


def _extract_reg_r(c: dict) -> Fraction:
    return _parse_rat(c["reg_r"] if "reg_r" in c else c["regRQ"])


def _extract_budget(c: dict) -> Fraction:
    if "budget" in c:
        return _parse_rat(c["budget"])
    return Fraction(int(c["budgetQ_num"]), 10**6)


def _extract_tail_cap(c: dict) -> Fraction:
    if "tail_cap" in c:
        return _parse_rat(c["tail_cap"])
    return Fraction(int(c["tailCap_num"]), 10**15)


def _extract_k_cut(c: dict) -> int:
    return int(c["last_index"] if "last_index" in c else c["K_cut"])


def _extract_energy_floor(c: dict, rho_q: Fraction) -> Fraction:
    if "energy_floor" in c:
        return _parse_rat(c["energy_floor"])
    if "energyFloor_num" in c:
        den = int(c.get("energyFloor_den", 10**12))
        return Fraction(int(c["energyFloor_num"]), den)
    lf = Fraction(int(c["linearFloor_num"]), 10**6)
    return lf * lf * rho_q * rho_q


def _eval_arc_checkpoints(
    c: dict,
    p_scale: int,
    arcs: list[tuple[Fraction, list[int]]],
    pyth: tuple[int, int, int, int, int, int] = DEFAULT_TCELL_PARAMS,
    chunk_size: int = SUBARC_CHUNK,
) -> list[tuple[list[tuple[Fraction, list[int]]], int, int, int]]:
    """Exact port of `sumSimpsonArcs` across channel kinds (`tcell`, `phase`, `tig`)."""
    kind = c["kind"]
    ch_pscale = int(c.get("p_scale", p_scale))
    P = [_of_rat_tm(Fraction(int(x), ch_pscale)) for x in c["p_ints"]]
    Q = [_of_rat_tm(Fraction(int(x), ch_pscale)) for x in c.get("q_ints", [])]
    rho_q = _extract_rho(c)
    budget_q = _extract_budget(c)
    rho_tm = _of_rat_tm(rho_q)
    m_grid = 1 << int(c["mean_k"])
    unit = D64 // (2 * m_grid)

    cn, sn, chyp, se, _ce, ehyp = pyth
    ct_q = Fraction(cn, chyp)
    st_q = Fraction(sn, chyp)
    se_q = Fraction(se, ehyp)
    m00 = ct_q * ct_q + se_q * st_q * st_q
    m01 = ct_q * st_q * (1 - se_q)
    m11 = st_q * st_q + se_q * ct_q * ct_q
    c00, c01sq = _of_rat_tm(m00 * m00), _of_rat_tm(m01 * m01)
    c0001, c0111, c11 = _of_rat_tm(m00 * m01), _of_rat_tm(m01 * m11), _of_rat_tm(m11 * m11)

    chunks = _chunk_arcs(arcs, chunk_size)
    out: list[tuple[list[tuple[Fraction, list[int]]], int, int, int]] = []
    pos = 0
    acc = 0
    for ch_arcs in chunks:
        pos0, acc0 = pos, acc
        for jq, steps in ch_arcs:
            assert jq > 0
            j_tm = _of_rat_tm(jq)
            j16sq = _of_rat_tm(16 * jq * jq)
            omj_tm = _of_rat_tm(1 - jq)
            om2j_tm = _of_rat_tm(1 - 2 * jq)
            j2_tm = _of_rat_tm(jq * jq)
            j16omj = _of_rat_tm(16 * jq * jq * (1 - jq))
            for w in steps:
                sm, h = (2 * pos + w) * unit, w * unit
                t, one_ps2 = _circle_tm(rho_tm, sm, h)
                if kind == "tcell":
                    p = _eval_odd_poly(P, t)
                    q = _eval_odd_poly(Q, t)
                    R = (
                        (
                            _tm_add(_tm_mul(c00, p[0]), _tm_mul(c01sq, q[0])),
                            _tm_add(_tm_mul(c00, p[1]), _tm_mul(c01sq, q[1])),
                        ),
                        (
                            _tm_add(_tm_mul(c0001, p[0]), _tm_mul(c0111, q[0])),
                            _tm_add(_tm_mul(c0001, p[1]), _tm_mul(c0111, q[1])),
                        ),
                        (
                            _tm_add(_tm_mul(c01sq, p[0]), _tm_mul(c11, q[0])),
                            _tm_add(_tm_mul(c01sq, p[1]), _tm_mul(c11, q[1])),
                        ),
                    )
                    den = _gauss_2x2_den_tm(R, j_tm, j16sq)
                    inv = _tm_inv_pos(_tm_mul(one_ps2, den))
                elif kind == "phase":
                    f = _gauss_1d_factor_tm(_eval_odd_poly(P, t), j_tm, omj_tm, om2j_tm, j2_tm)
                    inv = _tm_inv_pos(_tm_mul(one_ps2, _tm_mul(j16omj, f)))
                else:
                    assert kind == "tig", f"unexpected kind {kind!r}"
                    f = _gauss_1d_factor_tm(_eval_odd_poly(P, t), j_tm, omj_tm, om2j_tm, j2_tm)
                    inv = _tm_inv_pos(_tm_mul(one_ps2, _tm_mul(j16sq, _tm_mul(f, f))))
                acc += w * (3 * inv[0] + inv[2] + 3 * inv[3])
                pos += w
        out.append((ch_arcs, pos0, acc0, acc))
    cap = (3 * m_grid) * _of_rat_down64(PI_LO20_Q * budget_q)
    assert pos == m_grid, f"arc steps sum {pos} != {m_grid}"
    assert 4 * acc <= cap, f"Simpson cap failed: 4*{acc} > {cap}"
    return out


def _chunk_reg_steps(
    steps: list[int], rk: int, chunk_size: int = REG_CHUNK
) -> list[tuple[list[int], int]]:
    out: list[tuple[list[int], int]] = []
    pos = 0
    for idx in range(0, len(steps), chunk_size):
        part = [int(w) for w in steps[idx : idx + chunk_size]]
        out.append((part, pos))
        pos += sum(part)
    assert pos == (1 << rk), f"reg_steps sum {pos} != {1 << rk}"
    return out


def _chain_expr_lines(fn_name: str, part_names: list[str]) -> list[str]:
    n_parts = len(part_names)
    assert n_parts >= 2
    lines: list[str] = []
    for j in range(n_parts - 2):
        lines.append(f"    ({fn_name} {part_names[j]}")
    lines.append(f"    ({fn_name} {part_names[-2]} {part_names[-1]}")
    rem_close = n_parts - 1
    for k in range(0, rem_close, 80):
        lines.append("    " + ")" * min(80, rem_close - k))
    return lines


def _wrap_right_append(names: list[str], width: int = 100) -> list[str]:
    n = len(names)
    assert n >= 2
    if n == 2:
        return [f"  {names[0]} ++ {names[1]}"]
    close_cnt = n - 2
    close_toks = [")" * min(60, close_cnt - k) for k in range(0, close_cnt, 60)]
    toks = (
        [f"{names[0]} ++"]
        + [f"({names[i]} ++" for i in range(1, n - 2)]
        + [f"({names[-2]} ++ {names[-1]}"]
        + close_toks
    )
    lines: list[str] = []
    cur = "  " + toks[0]
    for tok in toks[1:]:
        if len(cur) + 1 + len(tok) <= width:
            cur += " " + tok
        else:
            lines.append(cur)
            cur = "    " + tok
    lines.append(cur)
    return lines


def wrap_list(items: list[str], indent: str = "  ", width: int = 100) -> str:
    lines: list[str] = []
    cur = indent
    for idx, it in enumerate(items):
        sep = ", " if idx + 1 < len(items) else ""
        tok = f"{it}{sep}"
        if len(cur) + len(tok) > width and cur != indent:
            lines.append(cur.rstrip())
            cur = indent + tok
        else:
            cur += tok
    if cur.strip():
        lines.append(cur.rstrip())
    return "\n".join(lines)


def _fmt_arcs_block(def_hdr: str, arcs: list[tuple[Fraction, list[int]]]) -> list[str]:
    lines = [f"{def_hdr} := ["]
    for idx, (jq, steps) in enumerate(arcs):
        comma = "," if idx + 1 < len(arcs) else ""
        steps_str = ", ".join(str(x) for x in steps)
        single = f"  ({_fmt_rat(jq)}, [{steps_str}]){comma}"
        if len(single) <= 100:
            lines.append(single)
        else:
            lines.append(f"  ({_fmt_rat(jq)}, [")
            lines.append(wrap_list([str(x) for x in steps], indent="    "))
            lines.append(f"  ]){comma}")
    lines.append("]")
    return lines


def fmt_q_poly(ints_list: list[int], p_scale: int, d_poly_name: str) -> list[str]:
    terms: list[str] = []
    for x in ints_list:
        if x == 0:
            terms.append("0")
        elif x == p_scale:
            terms.append("1")
        elif x == -p_scale:
            terms.append("-1")
        else:
            terms.append(f"{x} / {d_poly_name}")
    return terms


def fin_fn(name: str, typ: str, vals: list[str], private: bool = False) -> list[str]:
    n = len(vals)
    pref = "private def" if private else "def"
    out = [f"{pref} {name} : Fin {n} → {typ}"]
    for idx, v in enumerate(vals):
        single = f"  | ⟨{idx}, _⟩ => {v}"
        if len(single) <= 100:
            out.append(single)
        else:
            out.append(f"  | ⟨{idx}, _⟩ =>")
            out.append(f"      {v}")
    out.append(f"  | ⟨_ + {n}, h⟩ => absurd h (by omega)")
    out.append("")
    return out


def _pow10_exp(n: int) -> int:
    s = str(n)
    assert n > 0 and s[0] == "1" and set(s[1:]) <= {"0"}, f"expected power of 10, got {n}"
    return len(s) - 1


def _variant_names(t_idx: int | None) -> dict[str, str]:
    """Return Lean identifier names for default (`None`) or custom (`0, 1, ...`) tcell variant."""
    if t_idx is None:
        return {
            "ct": "ctQ",
            "st": "stQ",
            "se": "seQ",
            "ce": "ceQ",
            "rows": "tcellRows",
            "rows_ok": "tcell_rows_ok",
            "suf": "",
        }
    suf = "Custom" if t_idx == 0 else f"Custom{t_idx + 1}"
    rsuf = "" if t_idx == 0 else str(t_idx + 1)
    return {
        "ct": f"ct{suf}Q",
        "st": f"st{suf}Q",
        "se": f"se{suf}Q",
        "ce": f"ce{suf}Q",
        "rows": f"customTCellRows{rsuf}",
        "rows_ok": f"custom_tcell_rows{rsuf}_ok",
        "suf": suf,
    }


def _emit_reg_chunk_item(
    m: int,
    j: int,
    r_part: list[int],
    r_pos0: int,
    rk: int,
    reg_leaf_lines: list[str],
    public: bool,
) -> list[str]:
    vis = "" if public else "private "
    return [
        f"{vis}def newRegSteps{m}_{j} : List Nat := [",
        wrap_list([str(x) for x in r_part]),
        "]",
        "",
        f"{vis}theorem newReg{m}_part{j} :",
        f"    checkPartBool (q1Unit {rk})",
        *reg_leaf_lines,
        f"      {r_pos0} newRegSteps{m}_{j} = true := by",
        "  decide +kernel",
        "",
    ]


def _emit_mean_chunk_item(
    m: int,
    j: int,
    ch_arcs: list[tuple[Fraction, list[int]]],
    pos0: int,
    acc0: int,
    mid: int,
    mk: int,
    mean_leaf_lines: list[str],
    public: bool,
) -> list[str]:
    vis = "" if public else "private "
    out = _fmt_arcs_block(f"{vis}def newMeanArcs{m}_{j} : List (Rat × List Nat)", ch_arcs)
    out += [
        "",
        f"{vis}theorem newMean{m}_part{j} :",
        f"    sumSimpsonArcs (q1Unit {mk})",
        *mean_leaf_lines,
        f"      {pos0} newMeanArcs{m}_{j}",
        f"      {acc0} = some {mid} := by",
        "  decide +kernel",
        "",
    ]
    return out


def build_expected_files(dat: dict, out_dir: Path, tcell_path: Path) -> dict[Path, str]:
    assert not dat.get("use_selector", False), "Bivariate certificate uses the polynomial mixture"
    assert "tcell_rows" not in dat and "smoothed_rows" not in dat, (
        "AGENTS.md §13 provenance: certificate.json must not store precomputed RowI intervals!"
    )
    p_scale = int(dat.get("p_scale", 10**9))
    w_scale = int(dat.get("w_scale", 10**12))
    hb_scale = int(dat.get("hb_scale", 10**15))
    p_pow = _pow10_exp(p_scale)
    w_pow = _pow10_exp(w_scale)
    hb_pow = _pow10_exp(hb_scale)
    d_poly_name = f"d{p_pow}Q"
    d_pow = int(dat.get("d_pow", w_pow + hb_pow))

    w_ints: list[int] = [int(x) for x in dat["w_ints"]]
    hb_q = _parse_rat(dat["head_budget"]) if "head_budget" in dat else Fraction(int(dat["hb_num"]), hb_scale)
    exact_D: int = int(dat[f"exact_D{d_pow}"])
    res_num: int = 10**d_pow - exact_D
    new_chs: list[dict] = dat["certified_new"]
    M = len(new_chs)
    n_base = len(w_ints) - M
    assert n_base == 6, f"expected base channel count, got {n_base}"
    K = n_base + M
    k_cuts = [_extract_k_cut(c) for c in new_chs]
    n_max = max([320] + k_cuts)
    assert len(w_ints) == K
    assert sum(w_ints) == w_scale and all(w >= 0 for w in w_ints)
    for c in new_chs:
        assert c["kind"] in ("tcell", "tig", "phase"), f"unexpected channel kind {c['kind']!r}"

    # Deduplicate custom Pythagorean tcell tuples referenced by certified_new
    ch_params: list[tuple[int, int, int, int, int, int]] = []
    custom_tables: list[tuple[int, int, int, int, int, int]] = []
    ch_variant_idx: list[int | None] = []
    used_default_tcell = False
    for c in new_chs:
        if c["kind"] == "tcell":
            pyth = _extract_tcell_params(c, dat)
            ch_params.append(pyth)
            if pyth == DEFAULT_TCELL_PARAMS:
                ch_variant_idx.append(None)
                used_default_tcell = True
            else:
                if pyth not in custom_tables:
                    custom_tables.append(pyth)
                ch_variant_idx.append(custom_tables.index(pyth))
        else:
            ch_params.append(DEFAULT_TCELL_PARAMS)
            ch_variant_idx.append(None)

    used_tig = any(c["kind"] == "tig" for c in new_chs)
    used_phase = any(c["kind"] == "phase" for c in new_chs)

    rhos = [_extract_rho(c) for c in new_chs]
    reg_rs = [_extract_reg_r(c) for c in new_chs]
    budgets = [_extract_budget(c) for c in new_chs]
    energy_floors = [_extract_energy_floor(c, rhos[m]) for m, c in enumerate(new_chs)]
    tail_caps = [_extract_tail_cap(c) for c in new_chs]
    all_arcs = [_extract_mean_arcs(c) for c in new_chs]

    for m in range(M):
        r_m = rhos[m]
        b_m = budgets[m]
        e_m = energy_floors[m]
        t_m = tail_caps[m]
        k_m = k_cuts[m]
        r_inv = Fraction(1, 1) / r_m
        lhs = ((b_m - e_m) / (r_m**4)) * (r_inv ** (2 * (2 * k_m + 1)))
        rhs = (t_m**2) * (1 - r_inv**4)
        assert lhs <= rhs, f"Channel {m} rational tail comparison failed: {lhs} > {rhs}"

    files: dict[Path, str] = {}

    # ------------------------------------------------------------------
    # 0. Optional custom SmoothedTable*.lean modules
    # ------------------------------------------------------------------
    for t_idx, pyth in enumerate(custom_tables):
        rsuf = "" if t_idx == 0 else str(t_idx + 1)
        rows = _compute_smoothed_rows(pyth, tcell_path)
        files[out_dir / f"SmoothedTable{rsuf}.lean"] = _format_smoothed_table_lean(rows, pyth, t_idx)

    # ------------------------------------------------------------------
    # 1. Parameters.lean
    # ------------------------------------------------------------------
    p_lines = [
        "import Grothe.Upper.Rounding.Parameters",
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Parameters for the bivariate smoothed-cell, phase, and reflected-tiger upper witness",
        "",
        "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
        "Agent-ID: gemini-40b2",
        "-/",
        "",
        "namespace Grothe.Upper.Bivariate",
        "",
    ]
    if p_pow != 12:
        p_lines += [f"def {d_poly_name} : ℚ := {p_scale}", ""]

    for t_idx, pyth in enumerate(custom_tables):
        vn = _variant_names(t_idx)
        cn, sn, chyp, se, ce, ehyp = pyth
        p_lines += [
            f"def {vn['ct']} : ℚ := {cn} / {chyp}",
            f"def {vn['st']} : ℚ := {sn} / {chyp}",
            f"def {vn['se']} : ℚ := {se} / {ehyp}",
            f"def {vn['ce']} : ℚ := {ce} / {ehyp}",
            "",
        ]

    for m, c in enumerate(new_chs):
        ch_pscale = int(c.get("p_scale", p_scale))
        assert ch_pscale == p_scale, f"channel {m} p_scale {ch_pscale} != top-level {p_scale}"
        p_terms = fmt_q_poly(c["p_ints"], p_scale, d_poly_name)
        p_lines.append(f"def newP{m} : List ℚ := [")
        p_lines.append(wrap_list(p_terms))
        p_lines.append("]")
        if c["kind"] == "tcell":
            q_terms = fmt_q_poly(c["q_ints"], p_scale, d_poly_name)
            p_lines.append(f"def newQ{m} : List ℚ := [")
            p_lines.append(wrap_list(q_terms))
            p_lines.append("]")
        p_lines.append("")

    p_lines += fin_fn("newLastIndex", "ℕ", [str(k) for k in k_cuts])
    p_lines += fin_fn("newRhoQ", "ℚ", [_fmt_rat(q) for q in rhos])
    p_lines += fin_fn("newRegRQ", "ℚ", [_fmt_rat(q) for q in reg_rs])
    p_lines += fin_fn("newBudgetQ", "ℚ", [_fmt_rat(q) for q in budgets])
    p_lines += fin_fn("newEnergyFloor", "ℚ", [_fmt_rat(q) for q in energy_floors])
    p_lines += fin_fn("newTailCap", "ℚ", [_fmt_rat(q) for q in tail_caps])
    p_lines += fin_fn("weight", "ℚ", [f"{w} / 10 ^ {w_pow}" for w in w_ints])

    p_lines += [
        "def center : ℚ := 1",
        f"def headBudget : ℚ := {_fmt_rat(hb_q)}",
        "",
        "end Grothe.Upper.Bivariate",
        "",
    ]
    files[out_dir / "Parameters.lean"] = "\n".join(p_lines)

    # ------------------------------------------------------------------
    # 2. ContourChecks/Channel{m}[/Part{g}].lean + ContourChecks.lean
    # ------------------------------------------------------------------
    for m, c in enumerate(new_chs):
        rk, mk = int(c["reg_k"]), int(c["mean_k"])
        m_fin = f"(⟨{m}, by decide⟩ : Fin {M})"
        reg_ckpts = _chunk_reg_steps([int(x) for x in c["reg_steps"]], rk, REG_CHUNK)
        use_reg_chain = len(reg_ckpts) > 1
        arcs_m = all_arcs[m]
        ckpts = _eval_arc_checkpoints(c, p_scale, arcs_m, ch_params[m], SUBARC_CHUNK)
        use_chain = len(ckpts) > 1

        if c["kind"] == "tcell":
            vn = _variant_names(ch_variant_idx[m])
            ct_e, st_e, se_e = vn["ct"], vn["st"], vn["se"]
            reg_head = [
                f"theorem newReg{m}_ok :",
                f"    regQ1SmoothedOK {ct_e} {st_e} {se_e} newP{m} newQ{m}",
                f"      (newRegRQ {m_fin}) {rk} newRegSteps{m} = true :=",
            ]
            reg_leaf_lines = [
                f"      (regSmoothedLeafOK {ct_e} {st_e} {se_e} newP{m} newQ{m}",
                f"        (newRegRQ {m_fin}))",
            ]
            reg_close_fn = "regQ1SmoothedOK_of_parts"
            mean_leaf_lines = [
                f"      (smoothedLeafInv {ct_e} {st_e} {se_e} newP{m} newQ{m}",
                f"        (newRhoQ {m_fin}))",
            ]
            mean_head = [
                f"theorem newMean{m}_ok :",
                f"    meanQ1SmoothedArcsOK {ct_e} {st_e} {se_e} newP{m} newQ{m}",
                f"      (newRhoQ {m_fin}) (newBudgetQ {m_fin})",
                f"      {mk} newMeanArcs{m} = true :=",
            ]
        elif c["kind"] == "tig":
            reg_head = [
                f"theorem newReg{m}_ok :",
                f"    regQ1DiagOK newP{m} (newRegRQ {m_fin}) {rk} newRegSteps{m} = true :=",
            ]
            reg_leaf_lines = [f"      (regDiagLeafOK newP{m} (newRegRQ {m_fin}))"]
            reg_close_fn = "regQ1DiagOK_of_parts"
            mean_leaf_lines = [f"      (antiLeafInv newP{m} (newRhoQ {m_fin}))"]
            mean_head = [
                f"theorem newMean{m}_ok :",
                f"    meanQ1AntiArcsOK newP{m} (newRhoQ {m_fin})",
                f"      (newBudgetQ {m_fin}) {mk} newMeanArcs{m} = true :=",
            ]
        else:
            assert c["kind"] == "phase"
            reg_head = [
                f"theorem newReg{m}_ok :",
                f"    regQ1DiagOK newP{m} (newRegRQ {m_fin}) {rk} newRegSteps{m} = true :=",
            ]
            reg_leaf_lines = [f"      (regDiagLeafOK newP{m} (newRegRQ {m_fin}))"]
            reg_close_fn = "regQ1DiagOK_of_parts"
            mean_leaf_lines = [f"      (phaseLeafInv newP{m} (newRhoQ {m_fin}))"]
            mean_head = [
                f"theorem newMean{m}_ok :",
                f"    meanQ1PhaseArcsOK newP{m} (newRhoQ {m_fin})",
                f"      (newBudgetQ {m_fin}) {mk} newMeanArcs{m} = true :=",
            ]

        shard_items: list[tuple[Any, ...]] = []
        if use_reg_chain:
            for j, (r_part, r_pos0) in enumerate(reg_ckpts):
                shard_items.append(("reg", j, r_part, r_pos0))
        if use_chain:
            for j, (ch_arcs, pos0, acc0, mid) in enumerate(ckpts):
                shard_items.append(("mean", j, ch_arcs, pos0, acc0, mid))

        use_shards = len(shard_items) > SHARD_MAX_THMS
        shard_imports: list[str] = []
        if use_shards:
            groups = [
                shard_items[i : i + SHARD_MAX_THMS]
                for i in range(0, len(shard_items), SHARD_MAX_THMS)
            ]
            for g, grp in enumerate(groups):
                shard_imports.append(
                    f"import Grothe.Upper.Bivariate.ContourChecks.Channel{m}.Part{g}"
                )
                pt_imports = [
                    "import Grothe.Upper.Bivariate.Parameters",
                    "import Grothe.Upper.Bivariate.SubArc",
                ]
                if g >= SHARD_CHAIN_WIDTH:
                    pt_imports.append(
                        f"import Grothe.Upper.Bivariate.ContourChecks.Channel{m}.Part{g - SHARD_CHAIN_WIDTH}"
                    )
                pt_lines = [
                    *pt_imports,
                    "",
                    "set_option warningAsError true",
                    "set_option Elab.async false",
                    "",
                    "/-!",
                    "# Kernel-checked contour sub-arc shard",
                    "",
                    "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
                    "Agent-ID: gemini-40b2",
                    "-/",
                    "",
                    "namespace Grothe.Upper.Bivariate",
                    "open Grothe.Upper.Kernel.TaylorHardy",
                    "",
                ]
                for item in grp:
                    if item[0] == "reg":
                        _, j, r_part, r_pos0 = item
                        pt_lines += _emit_reg_chunk_item(
                            m, j, r_part, r_pos0, rk, reg_leaf_lines, public=True
                        )
                    else:
                        _, j, ch_arcs, pos0, acc0, mid = item
                        pt_lines += _emit_mean_chunk_item(
                            m, j, ch_arcs, pos0, acc0, mid, mk, mean_leaf_lines, public=True
                        )
                pt_lines += ["end Grothe.Upper.Bivariate", ""]
                files[out_dir / "ContourChecks" / f"Channel{m}" / f"Part{g}.lean"] = "\n".join(
                    pt_lines
                )

        ch_lines = [
            "import Grothe.Upper.Bivariate.Parameters",
            "import Grothe.Upper.Bivariate.SubArc",
            *shard_imports,
            "",
            "set_option warningAsError true",
            "set_option Elab.async false",
            "set_option maxRecDepth 20000",
            "set_option maxHeartbeats 1000000",
            "",
            "/-!",
            "# Kernel-checked disk positivity and Hardy circle budget",
            "",
            "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
            "Agent-ID: gemini-40b2",
            "-/",
            "",
            "namespace Grothe.Upper.Bivariate",
            "open Grothe.Upper.Kernel.TaylorHardy",
            "",
        ]

        if use_reg_chain:
            if not use_shards:
                for j, (r_part, r_pos0) in enumerate(reg_ckpts):
                    ch_lines += _emit_reg_chunk_item(
                        m, j, r_part, r_pos0, rk, reg_leaf_lines, public=False
                    )
            reg_step_names = [f"newRegSteps{m}_{j}" for j in range(len(reg_ckpts))]
            reg_part_names = [f"newReg{m}_part{j}" for j in range(len(reg_ckpts))]
            ch_lines.append(f"def newRegSteps{m} : List Nat :=")
            ch_lines += _wrap_right_append(reg_step_names)
            ch_lines += [
                "",
                *reg_head,
                f"  {reg_close_fn}",
                *_chain_expr_lines("checkPartBool_chain", reg_part_names),
                "    (by decide +kernel)",
                "",
            ]
        else:
            ch_lines += [
                f"def newRegSteps{m} : List Nat := [",
                wrap_list([str(x) for x in c["reg_steps"]]),
                "]",
                "",
                *reg_head[:-1],
                reg_head[-1] + " by",
                "  decide +kernel",
                "",
            ]

        if use_chain:
            if not use_shards:
                for j, (ch_arcs, pos0, acc0, mid) in enumerate(ckpts):
                    ch_lines += _emit_mean_chunk_item(
                        m, j, ch_arcs, pos0, acc0, mid, mk, mean_leaf_lines, public=False
                    )
            arc_names = [f"newMeanArcs{m}_{j}" for j in range(len(ckpts))]
            part_names = [f"newMean{m}_part{j}" for j in range(len(ckpts))]
            ch_lines.append(f"def newMeanArcs{m} : List (Rat × List Nat) :=")
            ch_lines += _wrap_right_append(arc_names)
            ch_lines += [
                "",
                *mean_head,
                "  meanQ1ArcsCore_of_acc",
                *_chain_expr_lines("sumSimpsonArcs_chain", part_names),
                "    (by decide +kernel)",
                "",
            ]
        else:
            ch_lines += _fmt_arcs_block(f"def newMeanArcs{m} : List (Rat × List Nat)", arcs_m)
            ch_lines += [
                "",
                *mean_head[:-1],
                mean_head[-1] + " by",
                "  decide +kernel",
                "",
            ]

        ch_lines += ["end Grothe.Upper.Bivariate", ""]
        files[out_dir / "ContourChecks" / f"Channel{m}.lean"] = "\n".join(ch_lines)

    c_lines = [f"import Grothe.Upper.Bivariate.ContourChecks.Channel{m}" for m in range(M)] + [
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Aggregated contour checks and rational tail comparisons",
        "",
        "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
        "Agent-ID: gemini-40b2",
        "-/",
        "",
        "namespace Grothe.Upper.Bivariate",
        "",
        "theorem new_tails_rat_ok :",
        f"    (List.finRange {M}).all (fun m ↦",
        "      decide (((newBudgetQ m - newEnergyFloor m) / newRhoQ m ^ 4) *",
        "        (newRhoQ m)⁻¹ ^ (2 * (2 * newLastIndex m + 1)) ≤",
        "          newTailCap m ^ 2 * (1 - (newRhoQ m)⁻¹ ^ 4))) = true := by",
        "  decide +kernel",
        "",
        "end Grothe.Upper.Bivariate",
        "",
    ]
    files[out_dir / "ContourChecks.lean"] = "\n".join(c_lines)

    # ------------------------------------------------------------------
    # 3. Head.lean
    # ------------------------------------------------------------------
    head_vals: list[str] = []
    for m, c in enumerate(new_chs):
        k_cut = k_cuts[m]
        if c["kind"] == "tcell":
            assert k_cut == 250
            rows_e = _variant_names(ch_variant_idx[m])["rows"]
            head_vals.append(f"bivarT 251 {rows_e} (newP{m}.map ofRatI) (newQ{m}.map ofRatI) 501 167")
        elif c["kind"] == "tig":
            assert k_cut == 250
            head_vals.append(f"bivarT 251 (onedRowsI 251 tigMuList) (newP{m}.map ofRatI) [] 503 0")
        else:
            assert c["kind"] == "phase"
            k_len = k_cut + 1
            head_vals.append(
                f"bivarT {k_len} (onedRowsI {k_len} (phaseMuList {k_len})) (newP{m}.map ofRatI) [] {2 * k_len + 1} 0"
            )

    head_imports = [
        "import Grothe.Upper.Bivariate.Parameters",
        "import Grothe.Upper.Bivariate.SubArc",
        "import Grothe.Upper.Certificate.Head",
    ]
    for t_idx in range(len(custom_tables)):
        rsuf = "" if t_idx == 0 else str(t_idx + 1)
        head_imports.append(f"import Grothe.Upper.Bivariate.SmoothedTable{rsuf}")

    h_lines = [
        *head_imports,
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Mixed interval head, Parseval energy floors, and rational endpoint arithmetic",
        "",
        "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
        "Agent-ID: gemini-40b2",
        "-/",
        "",
        "namespace Grothe.Upper.Bivariate",
        "open Finset Grothe.Upper.Kernel Grothe.Upper.Data",
        "",
        f"theorem weight_nonneg (i : Fin {K}) : 0 ≤ weight i := by",
        "  fin_cases i <;> decide +kernel",
        "",
        "theorem weight_sum : ∑ i, weight i = 1 := by decide +kernel",
        "",
    ]
    h_lines += fin_fn("newHeadIntervals", "List Ival", head_vals)
    h_lines += [
        f"def combineAll {{α : Type*}} (base : Fin {n_base} → α) (ext : Fin {M} → α) (i : Fin {K}) : α :=",
        f"  if hb : i.val < {n_base} then base ⟨i.val, hb⟩",
        f"  else ext ⟨i.val - {n_base}, by omega⟩",
        "",
        f"def allHeads (base : Fin {n_base} → List Ival) : Fin {K} → List Ival :=",
        "  combineAll base newHeadIntervals",
        "",
        f"def allCaps (base : Fin {n_base} → ℚ) : Fin {K} → ℚ :=",
        "  combineAll base newTailCap",
        "",
        "def newEnergyFloorsOK : Bool :=",
        f"  (List.finRange {M}).all (fun m ↦",
        "    decide (ofRatHi (newEnergyFloor m) ≤ headParsevalLo (newHeadIntervals m) (newRhoQ m)))",
        "",
        "def newHeadLengthsOK : Bool :=",
        f"  (List.finRange {M}).all (fun m ↦ decide ((newHeadIntervals m).length = newLastIndex m + 1))",
        "",
        f"def withinBudgets (base : Fin {n_base} → List Ival) : Bool :=",
        f"  decide (absSum (addL (sumL ((List.finRange {K}).map fun i ↦",
        "    (allHeads base i).map (mulI (ofRatI (weight i)))))",
        "    [negI (ofRatI center)]) ≤ ofRatLo headBudget ∧",
        "    newEnergyFloorsOK = true ∧ newHeadLengthsOK = true)",
        "",
        "set_option maxRecDepth 10000 in",
        "theorem budgets_ok : withinBudgets Channels.headIntervals = true := by",
        "  native_decide",
        "",
        "theorem head_ok :",
        f"    absSum (addL (sumL ((List.finRange {K}).map fun i ↦",
        "      (allHeads Channels.headIntervals i).map (mulI (ofRatI (weight i)))))",
        "      [negI (ofRatI center)]) ≤ ofRatLo headBudget :=",
        "  (of_decide_eq_true budgets_ok).1",
        "",
        "theorem new_floors_ok : newEnergyFloorsOK = true :=",
        "  (of_decide_eq_true budgets_ok).2.1",
        "",
        f"theorem new_head_length (m : Fin {M}) :",
        "    (newHeadIntervals m).length = newLastIndex m + 1 :=",
        "  of_decide_eq_true (List.all_eq_true.1 (of_decide_eq_true budgets_ok).2.2 m",
        "    (List.mem_finRange m))",
        "",
        "def residual : ℚ := headBudget + ∑ i, weight i * allCaps Channels.phaseTailCap i",
        "",
        "theorem residual_eq :",
        f"    residual = {res_num} / 10 ^ {d_pow} := by decide +kernel",
        "",
        "theorem residual_lt_center : residual < center := by rw [residual_eq]; decide +kernel",
        "",
        "theorem reciprocal_eq :",
        f"    1 / (center - residual) = 10 ^ {d_pow} / {exact_D} := by",
        "  rw [residual_eq]",
        "  decide +kernel",
        "",
        "end Grothe.Upper.Bivariate",
        "",
    ]
    files[out_dir / "Head.lean"] = "\n".join(h_lines)

    # ------------------------------------------------------------------
    # 4. Bound.lean
    # ------------------------------------------------------------------
    active_variants: list[tuple[int | None, tuple[int, int, int, int, int, int]]] = []
    if used_default_tcell:
        active_variants.append((None, DEFAULT_TCELL_PARAMS))
    for t_idx, pyth in enumerate(custom_tables):
        active_variants.append((t_idx, pyth))

    b_lines = [
        "import Grothe.Upper.Bivariate.ContourChecks",
        "import Grothe.Upper.Bivariate.Head",
        "import Grothe.Upper.Bivariate.SubArcSound",
        "import Grothe.Upper.Certificate.Bound",
        "",
        "set_option warningAsError true",
        "",
        "/-!",
        "# Grothendieck bound for the bivariate smoothed-cell, phase, and reflected-tiger mixture",
        "",
        "Generated by `tools/gen_upper_bivar.py` from `data/upper-bivar/certificate.json`.",
        "Agent-ID: gemini-40b2",
        "-/",
        "",
        "namespace Grothe.Upper.Bivariate",
        "",
        "open Finset Polynomial MeasureTheory",
        "open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.Hardy Grothe.Upper.Data",
        "",
        "noncomputable section",
        "",
    ]

    if used_tig:
        b_lines += [
            "private lemma ofListQ_map_neg : ∀ l : List ℚ, ofListQ (l.map (- ·)) = -ofListQ l",
            "  | [] => by simp [ofListQ]",
            "  | a :: l => by",
            "    simp only [List.map_cons, ofListQ, ofListQ_map_neg l, Rat.cast_neg, map_neg, mul_neg]",
            "    ring",
            "",
        ]

    b_lines += [
        "private lemma l1_ofListQ_le_one {l : List ℚ}",
        "    (h : decide ((l.map fun q ↦ |q|).sum ≤ 1) = true) :",
        "    l1 (ofListQ l) ≤ 1 :=",
        "  (l1_ofListQ_le l).trans (by simpa only [Rat.cast_one] using Rat.cast_le.2 (of_decide_eq_true h))",
        "",
        f"private lemma new_tail_cmp_of_fin (m : Fin {M}) :",
        "    (((newBudgetQ m : ℝ) - (newEnergyFloor m : ℝ)) /",
        "      (newRhoQ m : ℝ) ^ 4) * (newRhoQ m : ℝ)⁻¹ ^ (2 * (2 * newLastIndex m + 1)) ≤",
        "      (newTailCap m : ℝ) ^ 2 * (1 - (newRhoQ m : ℝ)⁻¹ ^ 4) := by",
        "  have hall := List.all_eq_true.1 new_tails_rat_ok m (List.mem_finRange m)",
        "  have q := (Rat.cast_le (K := ℝ)).2 (of_decide_eq_true hall)",
        "  simpa only [Rat.cast_mul, Rat.cast_pow, Rat.cast_inv, Rat.cast_div, Rat.cast_sub,",
        "    Rat.cast_one] using q",
        "",
    ]

    if active_variants:
        b_lines += [
            "private lemma toLp_congr_fn {F₁ F₂ : ℂ × ℂ → ℂ} (h₁ : MemLp F₁ 2 mu2) (h₂ : MemLp F₂ 2 mu2)",
            "    (heq : F₁ = F₂) : h₁.toLp F₁ = h₂.toLp F₂ := by",
            "  subst heq; rfl",
            "",
            "private def fTCell : ℂ × ℂ → ℂ := cellFn tcellCreArr tcellCimArr",
            "",
        ]

    for v_idx, pyth in active_variants:
        vn = _variant_names(v_idx)
        suf = vn["suf"]
        ct_e, st_e, se_e, ce_e = vn["ct"], vn["st"], vn["se"], vn["ce"]
        cn, sn, chyp, se, ce, ehyp = pyth
        b_lines += [
            f"private def fSmoothed{suf} : ℂ × ℂ → ℂ :=",
            f"  smoothMap ({ct_e} : ℝ) ({st_e} : ℝ) ({se_e} : ℝ) ({ce_e} : ℝ) fTCell",
            "",
            f"private lemma memLp_fSmoothed{suf} : MemLp fSmoothed{suf} 2 mu2 :=",
            f"  memLp_smoothMap ({ct_e} : ℝ) ({st_e} : ℝ) ({se_e} : ℝ) ({ce_e} : ℝ)",
            "    (measurable_cellFn tcellCreArr tcellCimArr) (norm_cellFn_le tcell_sos_ok)",
            "",
            f"private def gSmoothed{suf}Lp : Lp ℂ 2 mu2 := memLp_fSmoothed{suf}.toLp fSmoothed{suf}",
            "",
            f"private lemma hd{suf}Q : {ct_e} ^ 2 + {st_e} ^ 2 = 1 := by norm_num [{ct_e}, {st_e}]",
            f"private lemma he{suf}Q : {se_e} ^ 2 + {ce_e} ^ 2 = 1 := by norm_num [{se_e}, {ce_e}]",
            "",
            f"private lemma gSmoothed{suf}Lp_eq_nat :",
            f"    gSmoothed{suf}Lp =",
            f"      (memLp_smoothMap (({cn} : ℝ) / {chyp}) (({sn} : ℝ) / {chyp})",
            f"        (({se} : ℝ) / {ehyp}) (({ce} : ℝ) / {ehyp})",
            "        (measurable_cellFn tcellCreArr tcellCimArr) (norm_cellFn_le tcell_sos_ok)).toLp",
            f"      (smoothMap (({cn} : ℝ) / {chyp}) (({sn} : ℝ) / {chyp})",
            f"        (({se} : ℝ) / {ehyp}) (({ce} : ℝ) / {ehyp}) fTCell) := by",
            f"  have hct : ({ct_e} : ℝ) = ({cn} : ℝ) / {chyp} := by norm_num [{ct_e}]",
            f"  have hst : ({st_e} : ℝ) = ({sn} : ℝ) / {chyp} := by norm_num [{st_e}]",
            f"  have hse : ({se_e} : ℝ) = ({se} : ℝ) / {ehyp} := by norm_num [{se_e}]",
            f"  have hce : ({ce_e} : ℝ) = ({ce} : ℝ) / {ehyp} := by norm_num [{ce_e}]",
            f"  refine toLp_congr_fn memLp_fSmoothed{suf} _ ?_",
            f"  unfold fSmoothed{suf}",
            "  rw [hct, hst, hse, hce]",
            "",
        ]

    if used_tig:
        b_lines += [
            "private def fTig : ℂ × ℂ → ℂ := cellFn tigCreArr tigCimArr",
            "",
            "private lemma memLp_fTig : MemLp fTig 2 mu2 := memLp_cellFn tig_sos_ok",
            "",
            "private def gTigLp : Lp ℂ 2 mu2 := memLp_fTig.toLp fTig",
            "",
        ]

    if used_phase:
        b_lines.append("private lemma hq_nil : l1 (ofListQ []) ≤ 1 := l1_ofListQ_le_one (by decide +kernel)")

    for m, c in enumerate(new_chs):
        if c["kind"] == "tcell":
            b_lines.append(
                f"private lemma hnewP{m} : l1 (ofListQ newP{m}) ≤ 1 := l1_ofListQ_le_one (by decide +kernel)"
            )
            b_lines.append(
                f"private lemma hnewQ{m} : l1 (ofListQ newQ{m}) ≤ 1 := l1_ofListQ_le_one (by decide +kernel)"
            )
        elif c["kind"] == "tig":
            b_lines.append(f"private lemma hnewP{m}_neg : l1 (ofListQ (newP{m}.map (- ·))) ≤ 1 :=")
            b_lines.append("  l1_ofListQ_le_one (by decide +kernel)")
            b_lines.append(
                f"private lemma hnewP{m} : l1 (ofListQ newP{m}) ≤ 1 := l1_ofListQ_le_one (by decide +kernel)"
            )
        else:
            b_lines.append(
                f"private lemma hnewP{m} : l1 (ofListQ newP{m}) ≤ 1 := l1_ofListQ_le_one (by decide +kernel)"
            )
    b_lines.append("")

    hchan_vals: list[str] = []
    for m, c in enumerate(new_chs):
        if c["kind"] == "tcell":
            suf = _variant_names(ch_variant_idx[m])["suf"]
            hchan_vals.append(f"bivarKernel (ofListQ newP{m}) (ofListQ newQ{m}) (energy gSmoothed{suf}Lp)")
        elif c["kind"] == "tig":
            hchan_vals.append(f"bivarKernel (ofListQ (newP{m}.map (- ·))) (ofListQ newP{m}) (energy gTigLp)")
        else:
            hchan_vals.append(f"bivarKernel (ofListQ newP{m}) (ofListQ []) (energy (memLp_phase2.toLp phase2))")
    b_lines += fin_fn("newHChan", "ℕ → ℝ", hchan_vals, private=True)

    b_lines += [
        f"private lemma newHChan_summable (m : Fin {M}) : Summable fun n ↦ |newHChan m n| := by",
        "  fin_cases m",
    ]
    for m, c in enumerate(new_chs):
        if c["kind"] == "tcell":
            suf = _variant_names(ch_variant_idx[m])["suf"]
            b_lines += [
                f"  · exact summable_abs_bivarKernel _ _ hnewP{m} hnewQ{m} _",
                f"      (summable_abs_energy gSmoothed{suf}Lp)",
            ]
        elif c["kind"] == "tig":
            b_lines.append(
                f"  · exact summable_abs_bivarKernel _ _ hnewP{m}_neg hnewP{m} _ (summable_abs_energy gTigLp)"
            )
        else:
            b_lines.append(f"  · exact summable_abs_bivarKernel _ _ hnewP{m} hq_nil _")
            b_lines.append("      (summable_abs_energy (memLp_phase2.toLp phase2))")
    b_lines.append("")

    b_lines.append(
        f"private lemma newHChan_dominated (m : Fin {M}) : DominatedKernel (radialKernel (newHChan m)) := by"
    )
    for v_idx, _ in active_variants:
        vn = _variant_names(v_idx)
        suf = vn["suf"]
        ct_e, st_e, se_e, ce_e = vn["ct"], vn["st"], vn["se"], vn["ce"]
        b_lines += [
            f"  have hsm_m{suf} := measurable_smoothMap ({ct_e} : ℝ) ({st_e} : ℝ)",
            f"    ({se_e} : ℝ) ({ce_e} : ℝ) (measurable_cellFn tcellCreArr tcellCimArr)",
            f"  have hsm_1{suf} := norm_smoothMap_le ({ct_e} : ℝ) ({st_e} : ℝ)",
            f"    ({se_e} : ℝ) ({ce_e} : ℝ) (norm_cellFn_le tcell_sos_ok)",
            f"  have hsm_rot{suf} : ∀ c x, ‖c‖ = 1 → fSmoothed{suf} (rot2 c x) = c * fSmoothed{suf} x :=",
            f"    fun c x hc ↦ smoothMap_rot2 ({ct_e} : ℝ) ({st_e} : ℝ) ({se_e} : ℝ) ({ce_e} : ℝ)",
            "      (fun _ v hc' ↦ cellFn_rot2 tcellCreArr tcellCimArr hc' v) hc x",
        ]
    b_lines.append("  fin_cases m")
    for m, c in enumerate(new_chs):
        if c["kind"] == "tcell":
            suf = _variant_names(ch_variant_idx[m])["suf"]
            b_lines += [
                f"  · exact (rounding_diskKernel hsm_m{suf} hsm_1{suf} hsm_rot{suf} memLp_fSmoothed{suf}",
                f"      hnewP{m} hnewQ{m}).dominated",
            ]
        elif c["kind"] == "tig":
            b_lines += [
                "  · exact (rounding_diskKernel (measurable_cellFn tigCreArr tigCimArr)",
                "      (norm_cellFn_le tig_sos_ok) (fun _ u hc ↦ cellFn_rot2 tigCreArr tigCimArr hc u)",
                f"      memLp_fTig hnewP{m}_neg hnewP{m}).dominated",
            ]
        else:
            b_lines += [
                "  · exact (rounding_diskKernel measurable_phase2 norm_phase2_le",
                f"      (fun _ u hc ↦ phase2_rot2 hc u) memLp_phase2 hnewP{m} hq_nil).dominated",
            ]
    b_lines.append("")

    b_lines += [
        f"private lemma newHChan_mem (m : Fin {M}) (n : ℕ) (hn : n < newLastIndex m + 1) :",
        "    mem (newHChan m n) ((newHeadIntervals m).getD n zeroI) := by",
    ]
    for v_idx, pyth in active_variants:
        vn = _variant_names(v_idx)
        suf = vn["suf"]
        cn, sn, chyp, se, ce, ehyp = pyth
        b_lines += [
            f"  have hd{suf}R : (({cn} : ℝ) / {chyp}) ^ 2 + (({sn} : ℝ) / {chyp}) ^ 2 = 1 := by",
            "    norm_num",
            f"  have he{suf}R : (({se} : ℝ) / {ehyp}) ^ 2 + (({ce} : ℝ) / {ehyp}) ^ 2 = 1 := by",
            "    norm_num",
        ]
    b_lines.append("  fin_cases m")
    for m, c in enumerate(new_chs):
        k_len = k_cuts[m] + 1
        if c["kind"] == "tcell":
            vn = _variant_names(ch_variant_idx[m])
            suf = vn["suf"]
            rows_ok = vn["rows_ok"]
            b_lines += [
                "  · dsimp only [newHChan, newHeadIntervals]",
                f"    rw [gSmoothed{suf}Lp_eq_nat]",
                f"    exact mem_bivarT_smoothed tcell_sos_ok hd{suf}R he{suf}R {rows_ok}",
                f"      (by simp [newQ{m}, ofListQ]) (memB_ofListQ newP{m} 251) (memB_ofListQ newQ{m} 251) n hn",
            ]
        elif c["kind"] == "tig":
            b_lines += [
                "  · dsimp only [newHChan, newHeadIntervals, gTigLp, memLp_fTig, fTig]",
                f"    rw [ofListQ_map_neg, tig_bivarKernel_eq tig_sos_ok (ofListQ newP{m}) n]",
                f"    exact mem_bivarT_oned (Q := 0) (memB_ofListQ newP{m} 251) (muTigOf tigCreArr tigCimArr)",
                "      (fun _ hk ↦ mem_muTigOf tig_mu_ok hk) n hn",
            ]
        else:
            b_lines += [
                "  · dsimp only [newHChan, newHeadIntervals]",
                f"    have heq : bivarKernel (ofListQ newP{m}) (ofListQ []) (energy (memLp_phase2.toLp phase2)) n =",
                f"        bivarKernel (ofListQ newP{m}) 0 (onedTable phaseCoeff) n :=",
                f"      (phase_bivarKernel_eq (ofListQ newP{m}) n).trans",
                f"        (bivarKernel_oned_eq_head (ofListQ newP{m}) 0 phaseCoeff (Nat.lt_succ_self n)).symm",
                "    rw [heq]",
                f"    exact mem_bivarT_oned (Q := 0) (memB_ofListQ newP{m} {k_len}) phaseCoeff",
                "      (fun _ hk ↦ mem_phaseMuList hk) n hn",
            ]
    b_lines.append("")

    b_lines += [
        f"private lemma newHChan_tail (m : Fin {M}) :",
        "    ∑' n, |newHChan m (n + (newLastIndex m + 1))| ≤ (newTailCap m : ℝ) := by",
        "  have hr1 : 1 < (newRhoQ m : ℝ) := by fin_cases m <;> norm_num [newRhoQ]",
        "  have hT0 : 0 ≤ (newTailCap m : ℝ) := by fin_cases m <;> norm_num [newTailCap]",
        "  have hchecked : ofRatHi (newEnergyFloor m) ≤",
        "      headParsevalLo (newHeadIntervals m) (newRhoQ m) :=",
        "    of_decide_eq_true (List.all_eq_true.1 new_floors_ok m (List.mem_finRange m))",
        "  have hE := headParsevalLo_le (new_head_length m) (newHChan_mem m) hchecked",
        "  refine tail_after_parseval (newHChan m) (newRhoQ m : ℝ) (newBudgetQ m : ℝ)",
        "    (newEnergyFloor m : ℝ) (newTailCap m : ℝ) (newLastIndex m) hr1 hT0 hE ?_",
        "    (new_tail_cmp_of_fin m)",
        "  intro J",
        "  fin_cases m",
    ]
    for m, c in enumerate(new_chs):
        if c["kind"] == "tcell":
            suf = _variant_names(ch_variant_idx[m])["suf"]
            b_lines += [
                f"  · exact hardy_smoothed_channel_tm_subarcs hd{suf}Q he{suf}Q",
                "      (measurable_cellFn tcellCreArr tcellCimArr) (norm_cellFn_le tcell_sos_ok)",
                "      (fun _ v hc ↦ cellFn_rot2 tcellCreArr tcellCimArr hc v)",
                f"      hnewP{m} hnewQ{m} (by norm_num [newRhoQ]) (by norm_num [newRhoQ, newRegRQ])",
                f"      (by norm_num [newBudgetQ]) newReg{m}_ok newMean{m}_ok J",
            ]
        elif c["kind"] == "tig":
            b_lines += [
                "  · exact hardy_anti_channel_tm_subarcs (measurable_cellFn tigCreArr tigCimArr)",
                "      (norm_cellFn_le tig_sos_ok) (fun _ u hc ↦ cellFn_rot2 tigCreArr tigCimArr hc u)",
                f"      memLp_fTig hnewP{m} (by norm_num [newRhoQ]) (by norm_num [newRhoQ, newRegRQ])",
                f"      (by norm_num [newBudgetQ]) newReg{m}_ok newMean{m}_ok J",
            ]
        else:
            b_lines += [
                "  · exact hardy_phase_channel_tm_subarcs measurable_phase2 norm_phase2_le",
                f"      (fun _ u hc ↦ phase2_rot2 hc u) memLp_phase2 hnewP{m}",
                "      (by norm_num [newRhoQ]) (by norm_num [newRhoQ, newRegRQ])",
                f"      (by norm_num [newBudgetQ]) newReg{m}_ok newMean{m}_ok J",
            ]
    b_lines.append("")

    b_lines += [
        f"theorem isBound : Optima.IsBound ((10 : ℝ) ^ {d_pow} / {exact_D}) := by",
        "  obtain ⟨hBase, hsBase, hdBase, hmBase, heBase⟩ := Channels.exists_certified_channels",
        f"  have hlenBase (p : Fin {n_base}) : (Channels.headIntervals p).length ≤ {n_max} + 1 := by",
        "    rw [Channels.head_length]; simp only [Channels.lastIndex]; split <;> decide",
        f"  have hlenNew (m : Fin {M}) : (newHeadIntervals m).length ≤ {n_max} + 1 := by",
        "    rw [new_head_length]; fin_cases m <;> decide",
        f"  have htr := convex_transfer_variable_ival (N := {n_max}) (wQ := weight)",
        "    (h := combineAll hBase newHChan)",
        "    (headI := allHeads Channels.headIntervals)",
        "    (tl := fun i ↦ ((allCaps Channels.phaseTailCap i : ℚ) : ℝ))",
        "    (cQ := center) (headCapQ := headBudget) (δ := (residual : ℝ))",
        "    (fun i ↦ by exact_mod_cast weight_nonneg i)",
        "    (by exact_mod_cast weight_sum)",
        "    (fun i ↦ by",
        "      dsimp only [combineAll]; split_ifs with hb",
        "      · exact hsBase _",
        "      · exact newHChan_summable _)",
        "    (fun i ↦ by",
        "      dsimp only [combineAll]; split_ifs with hb",
        "      · exact hdBase _",
        "      · exact newHChan_dominated _)",
        "    (fun i ↦ by",
        "      dsimp only [allHeads, combineAll]; split_ifs with hb",
        "      · exact hlenBase _",
        "      · exact hlenNew _)",
        "    (fun i n hn ↦ by",
        "      dsimp only [allHeads, combineAll] at hn ⊢; split_ifs at hn ⊢ with hb",
        "      · exact hmBase _ n hn",
        "      · exact newHChan_mem _ n ((new_head_length _) ▸ hn))",
        "    (fun i ↦ by",
        "      dsimp only [allHeads, allCaps, combineAll]; split_ifs with hb",
        "      · exact heBase _",
        "      · rw [new_head_length]; exact newHChan_tail _)",
        "    head_ok",
        "    (by dsimp only [residual]; push_cast; exact le_rfl)",
        "    (by exact_mod_cast residual_lt_center)",
        "  have hv :",
        f"      1 / ((center : ℝ) - (residual : ℝ)) = (10 : ℝ) ^ {d_pow} / {exact_D} := by",
        "    rw [center, residual_eq]; norm_num",
        "  rwa [← hv]",
        "",
        "end",
        "",
        "end Grothe.Upper.Bivariate",
        "",
    ]
    files[out_dir / "Bound.lean"] = "\n".join(b_lines)

    for path, content in files.items():
        for lineno, line in enumerate(content.splitlines(), 1):
            assert len(line) <= 100, f"{path}:{lineno} exceeds 100 chars ({len(line)}): {line}"

    return files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT, help="Repository root")
    parser.add_argument("--cert", type=Path, default=None, help="Override certificate.json path")
    parser.add_argument("--out-dir", type=Path, default=None, help="Override output directory")
    parser.add_argument("--check", action="store_true", help="Verify generated Lean files match certificate.json")
    args = parser.parse_args()

    root = args.root.resolve()
    cert_path = (args.cert or (root / REL_CERT)).resolve()
    tcell_path = (root / REL_TCELL_DATA).resolve()
    out_dir = (args.out_dir or (root / REL_OUT)).resolve()

    if not cert_path.is_file():
        print(f"ERROR: missing certificate file {cert_path}", file=sys.stderr)
        return 1
    if not tcell_path.is_file():
        print(f"ERROR: missing TCellData file {tcell_path}", file=sys.stderr)
        return 1

    dat = json.loads(cert_path.read_text(encoding="utf-8"))
    expected = build_expected_files(dat, out_dir, tcell_path)
    contour_dir = out_dir / "ContourChecks"
    stale_ch = (
        sorted(p.resolve() for p in contour_dir.rglob("*.lean") if p.resolve() not in expected)
        if contour_dir.is_dir()
        else []
    )
    stale_sm = (
        sorted(p.resolve() for p in out_dir.glob("SmoothedTable*.lean") if p.resolve() not in expected)
        if out_dir.is_dir()
        else []
    )
    stale = stale_ch + stale_sm

    def _rel(p: Path) -> Path:
        try:
            return p.relative_to(root)
        except ValueError:
            return p

    if args.check:
        mismatches: list[str] = []
        for path, content in sorted(expected.items()):
            if not path.is_file():
                mismatches.append(f"missing {_rel(path)}")
            elif path.read_text(encoding="utf-8") != content:
                mismatches.append(f"stale {_rel(path)}")
        for path in stale:
            mismatches.append(f"unexpected {_rel(path)}")
        if mismatches:
            for msg in mismatches:
                print(f"ERROR: {msg}", file=sys.stderr)
            return 1
        print(f"OK: {len(expected)} generated files in {_rel(out_dir)}/ match {_rel(cert_path)}")
        return 0

    written = 0
    for path, content in sorted(expected.items()):
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.is_file() or path.read_text(encoding="utf-8") != content:
            path.write_text(content, encoding="utf-8")
            written += 1
    removed = 0
    for path in stale:
        path.unlink()
        removed += 1
    if contour_dir.is_dir():
        for sub in sorted(contour_dir.glob("Channel*")):
            if sub.is_dir() and not any(sub.iterdir()):
                sub.rmdir()
    print(f"Synced {len(expected)} files under {_rel(out_dir)} ({written} updated, {removed} removed)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
