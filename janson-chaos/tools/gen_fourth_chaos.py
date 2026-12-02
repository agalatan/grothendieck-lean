#!/usr/bin/env python3
"""Generate and check all data-driven Lean modules under `Grothe/Chaos/Fourth/`.

Reads:
  data/fourth-chaos/wick_graphs.json
  data/fourth-chaos/near_gauss.json
  data/fourth-chaos/slabs/slab_00.json .. slabs/slab_21.json
  data/fourth-chaos/SHA256SUMS

Generates:
  Grothe/Chaos/Fourth/Slabs/Slab00.lean .. SlabXX.lean
  Grothe/Chaos/Fourth/SOSSlabs.lean
  Grothe/Chaos/Fourth/NearGaussCheck.lean
  Grothe/Chaos/Fourth/WickGraphData.lean

Usage:
  python3 tools/gen_fourth_chaos.py          # write generated Lean files
  python3 tools/gen_fourth_chaos.py --check  # verify SHA256SUMS and byte-for-byte match
"""
from __future__ import annotations

from fractions import Fraction
import itertools
import json
from pathlib import Path
import sys

_TOOLS_DIR = str(Path(__file__).resolve().parent)
if _TOOLS_DIR not in sys.path:
    sys.path.insert(0, _TOOLS_DIR)

import chaos_cert_common as ccc  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
NUM_SLABS = 22
MAX_SEGS_PER_SHARD = 180
SEG_BATCH_SIZE = 2
REQUIRED_DATA: tuple[str, ...] = (
    "wick_graphs.json",
    "near_gauss.json",
    *(f"slabs/slab_{i:02d}.json" for i in range(NUM_SLABS)),
)


def verify_sha256sums(data_dir: Path) -> list[str]:
    return ccc.verify_sha256sums(data_dir, REQUIRED_DATA)


def _fmt_int_fast(x: int) -> str:
    v = int(x)
    return f"p#{v}" if v >= 0 else f"n#{-v - 1}"


def _fmt_rat_typed(pair: list[int] | int) -> str:
    if isinstance(pair, int):
        return f"({pair} : ℚ)"
    q = Fraction(int(pair[0]), int(pair[1]))
    if q.denominator == 1:
        return f"({q.numerator} : ℚ)"
    return f"(({q.numerator} : ℚ) / {q.denominator})"


# ---------------------------------------------------------------------------
# 1. Zero-Gram SOS Shards (Slabs/Slab00.lean .. SlabXX.lean) & SOSSlabs.lean
# ---------------------------------------------------------------------------

def _render_cell_fields(lid: str, c: dict, has_syz3: bool) -> list[str]:
    lines: list[str] = []
    for k in ("sLo", "sHi", "a1Lo", "a1Hi", "a2Lo", "a2Hi", "a3Lo", "a3Hi"):
        lines.append(f"  {k} := {_fmt_rat_typed(c[k])}")
    lines.extend(ccc.fmt_list_1d("tightLo", c["tightLo"], _fmt_rat_typed))
    lines.extend(ccc.fmt_list_1d("tightHi", c["tightHi"], _fmt_rat_typed))
    lines.extend(ccc.fmt_list_2d("boxDualsLo", c["boxDualsLo"], _fmt_int_fast))
    lines.extend(ccc.fmt_list_2d("boxDualsHi", c["boxDualsHi"], _fmt_int_fast))
    for k in ("smLoUb", "smHiUb", "qm", "qK3", "sn3Ub", "sn2Ub", "m6Ub", "rho12", "rho13", "rho23"):
        lines.append(f"  {k} := {_fmt_rat_typed(c[k])}")
    lines.extend(ccc.fmt_list_1d("eta0", c["eta0"], _fmt_int_fast))
    lines.extend(ccc.fmt_list_1d("eta1", c["eta1"], _fmt_int_fast))
    lines.append(f"  knotDen := nat_lit {int(c['knotDen'])}")
    lines.extend(ccc.fmt_list_1d("knots", c["knots"], _fmt_int_fast))
    lines.append(f"  k0Idx := nat_lit {int(c['k0Idx'])}")
    for k in (
        "omegaOp", "c0", "x1", "b2", "k3P", "k3M", "c4", "lst1",
        "xj1", "xj3", "xj2Id", "ru2", "ru3",
    ):
        lines.append(f"  {k} := {_fmt_int_fast(c[k])}")
    for k in ("mj", "mw", "qj4", "syz4"):
        lines.extend(ccc.fmt_list_1d(k, c[k], _fmt_int_fast))
    for k in ("lj13P", "lj13M", "mr6"):
        lines.append(f"  {k} := {_fmt_int_fast(c[k])}")
    for k in ("phi0", "phi0B2", "phi0B3", "phi0B4"):
        lines.extend(ccc.fmt_list_1d(k, c[k], _fmt_int_fast))
    for k in ("phik", "phikB2", "phikB3", "psik", "psikB2", "psikB3", "phi8", "phi8B2"):
        lines.extend(ccc.fmt_list_2d(k, c[k], _fmt_int_fast))
    lines.extend(
        ccc.fmt_list_1d("q0cW", [f"q0cW_{lid}_{qi}" for qi in range(len(c["q0cW"]))], str)
    )
    lines.extend(ccc.fmt_list_2d("q0cTailL", c["q0cTailL"], _fmt_int_fast))
    lines.extend(ccc.fmt_list_2d("q0cTailR", c["q0cTailR"], _fmt_int_fast))
    for k in (
        "xiw1", "xiw2", "xiw0",
        "a1", "b1", "lB1",
        "a2a", "b2a", "lB2a",
        "a2b", "b2b", "lB2b",
        "a3", "b3", "lB3",
    ):
        lines.extend(ccc.fmt_list_1d(k, c[k], _fmt_int_fast))
    for k in ("stk", "stij"):
        lines.extend(ccc.fmt_list_2d(k, c[k], _fmt_int_fast))
    lines.extend(ccc.fmt_list_3d("stjSq", c["stjSq"], _fmt_int_fast))
    for k in ("tailTk0", "tailTk2", "tailTij"):
        lines.extend(ccc.fmt_list_2d(k, c[k], _fmt_int_fast))
    lines.extend(ccc.fmt_list_3d("tailTjSq", c["tailTjSq"], _fmt_int_fast))
    lines.extend(ccc.fmt_list_2d("t0Poly", c["t0Poly"], _fmt_int_fast))
    lines.append(f"  schurShift := nat_lit {int(c['schurShift'])}")
    lines.extend(ccc.fmt_list_1d("u6", c["u6"], _fmt_int_fast))
    use_w = bool(c.get("useWienerFarkas", True))
    if not use_w:
        lines.append("  useWienerFarkas := false")
    sym6 = c.get("symM6")
    if sym6 is not None:
        toks = [_fmt_rat_typed(p) for p in sym6]
        one = f"  symM6 := some ({', '.join(toks)})"
        if len(one) <= ccc.MAX_COL:
            lines.append(one)
        else:
            lines.append("  symM6 := some (")
            lines.append(f"    {toks[0]}, {toks[1]},")
            lines.append(f"    {toks[2]}, {toks[3]})")
    s4e = c.get("syz4Extra", c.get("syz4Ext", []))
    if s4e and any(int(x) != 0 for x in s4e):
        lines.extend(ccc.fmt_list_1d("syz4Extra", s4e, _fmt_int_fast))
    if has_syz3:
        lines.extend(
            ccc.fmt_list_1d("syz3W", [f"syz3W_{lid}_{si}" for si in range(len(c["syz3W"]))], str)
        )
        lines.extend(ccc.fmt_list_2d("syz3TailL", c["syz3TailL"], _fmt_int_fast))
        lines.extend(ccc.fmt_list_2d("syz3TailR", c["syz3TailR"], _fmt_int_fast))
    return lines


def _render_top_list_2d(name: str, rows: list[list[int]]) -> list[str]:
    lines = [f"private noncomputable def {name} : List (List Int) := ["]
    for i, row in enumerate(rows):
        comma = "," if i + 1 < len(rows) else ""
        if not row:
            lines.append(f"  []{comma}")
            continue
        toks = [_fmt_int_fast(x) for x in row]
        one = "  [" + ", ".join(toks) + f"]{comma}"
        if len(one) <= ccc.MAX_COL:
            lines.append(one)
        else:
            lines.append("  [")
            lines.extend(ccc.wrap_tokens("    ", toks))
            lines.append(f"  ]{comma}")
    lines.append("]")
    return lines


def render_sos_shard(shard_idx: int, leaves: list[tuple[str, dict]]) -> str:
    tag = f"Slab{shard_idx:02d}"
    out: list[str] = [
        "import Grothe.Chaos.Fourth.SOSCheck",
        "",
        "/-!",
        f"# Fourth-chaos Zero-Gram SOS certificate shard `{tag}`",
        "",
        "Generated by `tools/gen_fourth_chaos.py` from `data/fourth-chaos/slabs/`; do not edit.",
        "-/",
        "",
        "namespace Grothe.Chaos.Fourth",
        "",
        "set_option Elab.async false",
        "",
        'local macro "p#" n:num : term => `(Int.ofNat (nat_lit $n))',
        'local macro "n#" n:num : term => `(Int.negSucc (nat_lit $n))',
        "",
    ]
    for leaf_id, c in leaves:
        K = len(c["knots"]) - 1
        ranges: list[tuple[int, int]] = []
        lo = 0
        while lo < K:
            cnt = min(SEG_BATCH_SIZE, K - lo)
            ranges.append((lo, cnt))
            lo += cnt

        for qi, qrow in enumerate(c["q0cW"]):
            out.extend(_render_top_list_2d(f"q0cW_{leaf_id}_{qi}", qrow))
            out.append("")
        s3w = c.get("syz3W", [])
        has_syz3 = bool(s3w and any(any(any(int(x) != 0 for x in p) for p in row) for row in s3w))
        if has_syz3:
            for si, srow in enumerate(s3w):
                out.extend(_render_top_list_2d(f"syz3W_{leaf_id}_{si}", srow))
                out.append("")

        out.append(f"def box_{leaf_id} : FourthBox where")
        for k in ("sLo", "sHi", "a1Lo", "a1Hi", "a2Lo", "a2Hi", "a3Lo", "a3Hi"):
            out.append(f"  {k} := {_fmt_rat_typed(c[k])}")
        out.append("")
        out.append(f"private noncomputable def cell_{leaf_id} : FourthSOSCell where")
        out.extend(_render_cell_fields(leaf_id, c, has_syz3))
        out.append("")
        out.append(
            f"private noncomputable def pre_{leaf_id} : FourthCellPre :="
        )
        out.append(f"  mkFourthCellPre cell_{leaf_id}")
        out.append("")
        out.append(f"private theorem nonSegs_{leaf_id} :")
        out.append(f"    checkFourthNonSegsOK cell_{leaf_id} pre_{leaf_id} = true := by")
        out.append("  decide +kernel")
        out.append("")
        for bi, (rlo, rcnt) in enumerate(ranges):
            out.append(f"private theorem seg_{leaf_id}_{bi} :")
            out.append(
                f"    checkFourthSegRangeOK cell_{leaf_id} pre_{leaf_id} {rlo} {rcnt} = true := by"
            )
            out.append("  decide +kernel")
            out.append("")
        out.append(f"private theorem allSegs_{leaf_id} :")
        out.append(f"    checkFourthSegRangeOK cell_{leaf_id} pre_{leaf_id} 0 {K} = true := by")
        cur_end = ranges[0][1]
        out.append(f"  have h0 := seg_{leaf_id}_0")
        for bi in range(1, len(ranges)):
            _, rcnt = ranges[bi]
            nxt = cur_end + rcnt
            out.append(
                f"  have h{bi} : checkFourthSegRangeOK cell_{leaf_id} pre_{leaf_id} 0 {nxt} = true :="
            )
            out.append(
                f"    checkFourthSegRange_append cell_{leaf_id} pre_{leaf_id} 0 {cur_end} {rcnt}"
            )
            out.append(f"      h{bi - 1} seg_{leaf_id}_{bi}")
            cur_end = nxt
        out.append(f"  exact h{len(ranges) - 1}")
        out.append("")
        out.append(f"theorem box_{leaf_id}_valid :")
        out.append(f"    ∃ c : FourthSOSCell, fourthCellBox c = box_{leaf_id} ∧")
        out.append("      checkFourthSOSCell c = true :=")
        out.append(f"  ⟨cell_{leaf_id}, rfl,")
        out.append(f"    checkFourthSOSCell_of_parts cell_{leaf_id} pre_{leaf_id} rfl")
        out.append(f"      nonSegs_{leaf_id} allSegs_{leaf_id}⟩")
        out.append("")
    out.append("end Grothe.Chaos.Fourth")
    out.append("")
    text = "\n".join(out)
    ccc.check_line_widths(f"Slabs/{tag}.lean", text)
    return text


def _collect_slabs_and_pack(
    data_dir: Path,
) -> tuple[list[dict], list[list[tuple[str, dict]]], list[dict]]:
    """Load all 22 slabs, assign leaf IDs, build annotated trees, and greedy-pack shards."""
    slab_specs: list[dict] = []
    all_leaves: list[tuple[str, dict]] = []
    for s_idx in range(NUM_SLABS):
        raw = json.loads((data_dir / "slabs" / f"slab_{s_idx:02d}.json").read_text(encoding="utf-8"))
        leaf_counter = 0

        def annotate(node: list) -> dict:
            nonlocal leaf_counter
            tag = node[0]
            if tag == "leaf":
                lid = f"{s_idx:02d}_{leaf_counter:02d}"
                leaf_counter += 1
                all_leaves.append((lid, node[2]))
                return {"tag": "leaf", "id": lid}
            if tag == "empty":
                return {"tag": "empty", "box": node[1], "yInfeas": node[2]}
            if tag == "split":
                return {
                    "tag": "split",
                    "axis": node[1],
                    "mid": node[2],
                    "left": annotate(node[3]),
                    "right": annotate(node[4]),
                }
            raise ValueError(f"unknown BSP node tag: {tag!r}")

        slab_specs.append({
            "slab": s_idx,
            "sLo": raw["sLo"],
            "sHi": raw["sHi"],
            "tree": annotate(raw["tree"]),
        })

    shards: list[list[tuple[str, dict]]] = []
    cur_shard: list[tuple[str, dict]] = []
    cur_segs = 0
    for lid, cell in all_leaves:
        segs = len(cell["knots"]) - 1
        if cur_shard and cur_segs + segs > MAX_SEGS_PER_SHARD:
            shards.append(cur_shard)
            cur_shard = []
            cur_segs = 0
        cur_shard.append((lid, cell))
        cur_segs += segs
    if cur_shard:
        shards.append(cur_shard)

    return slab_specs, shards, all_leaves


def _emit_slab_tree_defs(slab_idx: int, tree: dict) -> tuple[list[str], str, str]:
    """Emit bottom-up private node defs and cert theorems so every line stays <= 100 chars."""
    lines: list[str] = []
    counter = 0

    def build(node: dict, is_root: bool = False) -> tuple[str, str]:
        nonlocal counter
        tag = node["tag"]
        if tag == "leaf":
            lid = node["id"]
            if is_root:
                tname = f"fourthSlabTree{slab_idx:02d}"
                cname = f"fourthSlabTree{slab_idx:02d}_certified"
                lines.append(f"def {tname} : FourthSOSTree := .leaf box_{lid}")
                lines.append(f"private theorem {cname} : {tname}.AllBoxes FourthBoxCertified :=")
                lines.append(f"  cert_of_valid box_{lid}_valid")
                return tname, cname
            return f"(.leaf box_{lid})", f"(cert_of_valid box_{lid}_valid)"
        if tag == "empty":
            idx = counter
            counter += 1
            tname = f"fourthSlabTree{slab_idx:02d}" if is_root else f"st_{slab_idx:02d}_{idx}"
            cname = (
                f"fourthSlabTree{slab_idx:02d}_certified"
                if is_root
                else f"sc_{slab_idx:02d}_{idx}"
            )
            b = node["box"]
            b_fields = ", ".join(
                f"{k} := {ccc.fmt_rat_pair(b[k])}"
                for k in ("sLo", "sHi", "a1Lo", "a1Hi", "a2Lo", "a2Hi", "a3Lo", "a3Hi")
            )
            y_str = "[" + ", ".join(str(int(v)) for v in node["yInfeas"]) + "]"
            vis = "" if is_root else "private "
            lines.append(f"{vis}def {tname} : FourthSOSTree :=")
            lines.append(f"  .empty ⟨{b_fields}⟩ {y_str}")
            lines.append(f"private theorem {cname} : {tname}.AllBoxes FourthBoxCertified := trivial")
            return tname, cname
        if tag == "split":
            lt, lc = build(node["left"], False)
            rt, rc = build(node["right"], False)
            idx = counter
            counter += 1
            tname = f"fourthSlabTree{slab_idx:02d}" if is_root else f"st_{slab_idx:02d}_{idx}"
            cname = (
                f"fourthSlabTree{slab_idx:02d}_certified"
                if is_root
                else f"sc_{slab_idx:02d}_{idx}"
            )
            vis = "" if is_root else "private "
            ax = node["axis"]
            mid = ccc.fmt_rat_pair(node["mid"])
            t_one = f"{vis}def {tname} : FourthSOSTree := .split .{ax} {mid} {lt} {rt}"
            if len(t_one) <= ccc.MAX_COL:
                lines.append(t_one)
            else:
                lines.append(f"{vis}def {tname} : FourthSOSTree :=")
                lines.append(f"  .split .{ax} {mid} {lt} {rt}")
            c_one = (
                f"private theorem {cname} : {tname}.AllBoxes FourthBoxCertified := ⟨{lc}, {rc}⟩"
            )
            if len(c_one) <= ccc.MAX_COL:
                lines.append(c_one)
            else:
                lines.append(f"private theorem {cname} : {tname}.AllBoxes FourthBoxCertified :=")
                lines.append(f"  ⟨{lc}, {rc}⟩")
            return tname, cname
        raise ValueError(f"unexpected tag {tag!r}")

    troot, croot = build(tree, True)
    return lines, troot, croot


def render_sos_slabs(slab_specs: list[dict], num_shards: int) -> str:
    out: list[str] = ["import Grothe.Chaos.Fourth.SOSSound"]
    for i in range(num_shards):
        out.append(f"import Grothe.Chaos.Fourth.Slabs.Slab{i:02d}")
    out.extend([
        "",
        "/-!",
        "# Master Zero-Gram SOS BSP slab cover for `V₄(ℝᵈ)` (`3 / 200000 ≤ s ≤ 636`)",
        "",
        "Generated by `tools/gen_fourth_chaos.py` from `data/fourth-chaos/slabs/`; do not edit.",
        "-/",
        "",
        "namespace Grothe.Chaos.Fourth",
        "",
        "set_option Elab.async false",
        "",
        "/-- Lower fourth-cumulant threshold `3 / 200000` (`< 1 / 66500` near-Gaussian cutoff). -/",
        "def fourthS0 : ℚ := 3 / 200000",
        "",
        "private theorem cert_of_valid {b : FourthBox}",
        "    (h : ∃ c : FourthSOSCell, fourthCellBox c = b ∧ checkFourthSOSCell c = true) :",
        "    FourthBoxCertified b := by",
        "  obtain ⟨c, rfl, hok⟩ := h",
        "  exact fourthSOSCell_sound hok",
        "",
    ])

    for spec in slab_specs:
        s_idx = spec["slab"]
        s_lo = ccc.fmt_rat_pair(spec["sLo"])
        s_hi = ccc.fmt_rat_pair(spec["sHi"])
        tree_lines, tname, _ = _emit_slab_tree_defs(s_idx, spec["tree"])
        out.extend(tree_lines)
        out.append(f"private theorem {tname}_box_ok :")
        out.append(
            f"    checkFourthSOSTreeBox {tname} {s_lo} {s_hi} 0 32 0 216 0 320 = true := by"
        )
        out.append("  decide +kernel")
        out.append("")

    # Build right-nested master tree over slabs 00..21
    out.append("/-- Master BSP tree covering `[fourthS0, 636] × [0, 32] × [0, 216] × [0, 320]`. -/")
    out.append("def fourthMasterTree : FourthSOSTree :=")
    for s_idx in range(NUM_SLABS - 1):
        mid = ccc.fmt_rat_pair(slab_specs[s_idx]["sHi"])
        prefix = "  " + "(" * 0 if s_idx == 0 else "  "
        out.append(f"{prefix}.split .s {mid} fourthSlabTree{s_idx:02d} (")
    out.append(f"  fourthSlabTree{NUM_SLABS - 1:02d}" + ")" * (NUM_SLABS - 1))
    out.append("")

    out.append("theorem fourthMasterTree_box_ok :")
    out.append(
        "    checkFourthSOSTreeBox fourthMasterTree fourthS0 636 0 32 0 216 0 320 = true := by"
    )
    out.append("  unfold fourthMasterTree fourthS0")
    out.append("  simp only [checkFourthSOSTreeBox, Bool.and_self,")
    slab_ok_names = [f"fourthSlabTree{i:02d}_box_ok" for i in range(NUM_SLABS)]
    out.extend(ccc.wrap_tokens("    ", slab_ok_names, close_suffix="]"))
    out.append("")

    out.append("theorem fourthMasterTree_allBoxes_certified :")
    out.append("    fourthMasterTree.AllBoxes FourthBoxCertified :=")
    for s_idx in range(NUM_SLABS - 1):
        out.append(f"  ⟨fourthSlabTree{s_idx:02d}_certified,")
    out.append(f"   fourthSlabTree{NUM_SLABS - 1:02d}_certified" + "⟩" * (NUM_SLABS - 1))
    out.append("")
    out.append("end Grothe.Chaos.Fourth")
    out.append("")

    text = "\n".join(out)
    ccc.check_line_widths("SOSSlabs.lean", text)
    return text


# ---------------------------------------------------------------------------
# 2. NearGaussCheck.lean (from data/fourth-chaos/near_gauss.json)
# ---------------------------------------------------------------------------

def _fmt_bigint_expr(val: int, indent: str = "      ") -> list[str]:
    """Format a nonnegative big integer as base-10^60 chunks so every line stays <= 100 chars."""
    if val == 0:
        return [f"{indent}0"]
    base = 10 ** 60
    chunks: list[tuple[int, int]] = []
    rem = val
    exp = 0
    while rem > 0:
        chunks.append((rem % base, exp))
        rem //= base
        exp += 60
    chunks.reverse()
    lines: list[str] = []
    for i, (c, e) in enumerate(chunks):
        prefix = indent if i == 0 else indent + "  + "
        if e == 0:
            lines.append(f"{prefix}{c}")
        else:
            lines.append(f"{prefix}{c} * 10 ^ {e}")
    return lines


def _ng4_sum_tier_low(
    Dt: int, u0: int, rows: list[list[int]], k1: int, k2: int, k3: int, k: int, l: int
) -> tuple[int, int, int, int]:
    Dt16l = Dt ** (16 + l)
    Dt8k = Dt ** (8 + k)
    sp_ub = 0
    sn_ub = 0
    sp_lb = 0
    sn_lb = 0
    for idx, (w_ub, w_lb, _f_ub) in enumerate(rows):
        u = u0 + idx
        ua = u
        ub = u + 1
        hi = 8 * (
            max(k1 * ua ** (7 - l) * Dt16l, k1 * ub ** (7 - l) * Dt16l)
            + max(k2 * ua ** (15 - k) * Dt8k, k2 * ub ** (15 - k) * Dt8k)
            + k3 * ub ** 23
        )
        lo = 8 * (
            min(k1 * ua ** (7 - l) * Dt16l, k1 * ub ** (7 - l) * Dt16l)
            + min(k2 * ua ** (15 - k) * Dt8k, k2 * ub ** (15 - k) * Dt8k)
            + k3 * ua ** 23
        )
        if hi > 0:
            sp_ub += hi * w_ub
        if lo < 0:
            sn_ub += (-lo) * w_ub
        if u0 != 0 or idx > 0:
            if lo > 0:
                sp_lb += lo * w_lb
            if hi < 0:
                sn_lb += (-hi) * w_lb
    return sp_ub, sp_lb, sn_ub, sn_lb


def _ng4_sum_tier_high(
    Dt: int,
    u0: int,
    rows: list[list[int]],
    tan_ab: list[list[int]],
    scale7: int,
    k1: int,
    k2: int,
    k3: int,
    k: int,
    l: int,
) -> tuple[int, int, int]:
    Dt16l = Dt ** (16 + l)
    Dt8k = Dt ** (8 + k)
    c0_sum = 0
    dm0_sum = 0
    dp_sum = 0
    for idx, (w_ub, _w_lb, f_ub) in enumerate(rows):
        u = u0 + idx
        if u == 0:
            m = 0
        elif f_ub >= 143974:
            m = 129
        else:
            m = (896 * f_ub + 500000) // 1000000
        ua = u
        ub = u + 1
        if m == 0:
            if l <= 7:
                t1h = max(k1 * ua ** (15 - l) * Dt16l, k1 * ub ** (15 - l) * Dt16l)
            else:
                t1h = k1 * ub ** (15 - l) * Dt16l
            t2h = max(k2 * ua ** (23 - k) * Dt8k, k2 * ub ** (23 - k) * Dt8k)
            dm0_sum += (t1h + t2h + k3 * ub ** 31) * (w_ub ** 3)
        else:
            if l <= 7:
                t1hi = max(k1 * ua ** (7 - l) * Dt16l, k1 * ub ** (7 - l) * Dt16l)
            else:
                num = k1 * Dt16l
                den = ua ** (l - 7)
                t1hi = (num + den - 1) // den
            t2hi = max(k2 * ua ** (15 - k) * Dt8k, k2 * ub ** (15 - k) * Dt8k)
            khi = 8 * (t1hi + t2hi + k3 * ub ** 23)
            ta, tb = tan_ab[m] if m < len(tan_ab) else (scale7, 0)
            c0_sum += khi * w_ub * ta
            dp_sum += khi * w_ub * tb * f_ub
    return c0_sum, dm0_sum, dp_sum


def _fmt_tuple_list(items: list[str], first_indent: str = "  [", cont_indent: str = "   ") -> list[str]:
    lines: list[str] = []
    cur = first_indent
    for i, tok in enumerate(items):
        sep = "," if i + 1 < len(items) else "]"
        piece = ("" if cur == first_indent else " ") + tok + sep
        if len(cur) + len(piece) > 99 and cur != first_indent:
            lines.append(cur)
            cur = cont_indent + " " + tok + sep
        else:
            cur += piece
    lines.append(cur)
    return lines


def render_near_gauss_check(ng: dict) -> str:
    sc = ng["scalars"]
    tan_ab = ng["tanAB"]
    tier0 = ng["tier0"]
    tier1 = ng["tier1"]
    tier2 = ng["tier2"]
    k_coeffs = ng["kCoeffs"]
    env = ng["env"]
    center_aux = ng["centerAux"]
    contr_ub = ng["contrUb1000"]
    contr_sq = ng["contrSqExact"]
    tri_a = ng["triA"]
    tri_d = ng["triD"]
    qslabs = ng["qSlabs"]

    out: list[str] = [
        "import Grothe.Chaos.SOS.Poly",
        "",
        "/-!",
        "# Pure-integer certified checks for near-Gaussian fourth Wiener chaos (`0 < s ≤ 1 / 66500`)",
        "",
        "Generated by `tools/gen_fourth_chaos.py` from `data/fourth-chaos/near_gauss.json`;",
        "do not edit.",
        "-/",
        "",
        "namespace Grothe.Chaos.Fourth",
        "",
        "set_option Elab.async false",
        "",
        "open Grothe.Chaos.SOS",
        "",
    ]

    for nm in (
        "nearGauss4Scale6", "nearGauss4Scale7", "nearGauss4Scale8",
        "nearGauss4CLo", "nearGauss4CHi", "nearGauss4TailFacUb",
        "nearGauss4KLcm", "nearGauss4M10", "nearGauss4S1Den",
        "nearGauss4E16LoNum", "nearGauss4E16HiNum", "nearGauss4E16Den",
    ):
        out.append(f"def {nm} : Int := {int(sc[nm])}")
    out.append("")
    out.append("/-- 130-entry `m / 16` concave tangent table `(tA, tB)` (`1 - exp(-v) ≤ (tA + tB v) / 10^7`). -/")
    out.append("def nearGauss4TanAB : List (Int × Int) :=")
    out.extend(_fmt_tuple_list([f"({a}, {b})" for a, b in tan_ab]))
    out.append("")

    def emit_tier(tier_idx: int, rows: list[list[int]], n_parts: int, doc: str) -> None:
        chunk = 32
        for p in range(n_parts):
            sub = rows[p * chunk : (p + 1) * chunk]
            out.append(f"private def nearGauss4Tier{tier_idx}Part{p} : List (Int × Int × Int) :=")
            out.extend(_fmt_tuple_list([f"({a}, {b}, {c})" for a, b, c in sub]))
            out.append("")
        out.append(doc)
        out.append(f"def nearGauss4Tier{tier_idx} : List (Int × Int × Int) :=")
        out.append(f"  nearGauss4Tier{tier_idx}Part0")
        for p in range(1, n_parts - 1):
            out.append(f"    ++ (nearGauss4Tier{tier_idx}Part{p}")
        out.append(
            f"    ++ nearGauss4Tier{tier_idx}Part{n_parts - 1}" + ")" * (n_parts - 2)
        )
        out.append("")

    emit_tier(0, tier0, 30, "/-- Tier 0 (`D = 1024`, `u ∈ [0, 960)`) cell bounds `(wUb, wLb, fUb)`. -/")
    emit_tier(1, tier1, 15, "/-- Tier 1 (`D = 8192`, `u ∈ [7680, 8160)`) cell bounds `(wUb, wLb, fUb)`. -/")
    emit_tier(2, tier2, 8, "/-- Tier 2 (`D = 65536`, `u ∈ [65280, 65535)`) cell bounds `(wUb, wLb, fUb)`. -/")

    out.append("/-- Exact integer triple `2522520 * (c_β, c_α, c_3)` for `K_{k/4, ℓ/4}(z⁸)`. -/")
    out.append("def nearGauss4KCoeffs : ℕ → ℕ → Int × Int × Int")
    for k in (2, 4, 6):
        for l in (0, 2, 4, 6, 8, 10, 12):
            a, b, c = k_coeffs[f"{k},{l}"]
            out.append(f"  | {k}, {l} => ({a}, {b}, {c})")
    out.append("  | _, _ => (0, 0, 0)")
    out.append("")

    out.append("/-- Certified integer envelope triple `(A, D_kl, c_signed)` (scaled by `10^7`). -/")
    out.append("def nearGauss4Env : ℕ → ℕ → Int × Int × Int")
    for k in (2, 4, 6):
        for l in (0, 2, 4, 6, 8, 10, 12):
            a, b, c = env[f"{k},{l}"]
            out.append(f"  | {k}, {l} => ({a}, {b}, {c})")
    out.append("  | _, _ => (0, 0, 0)")
    out.append("")

    out.append("/-- Exact integer center numerator `nearGauss4CenterAux k ℓ` for `cCenter4 k ℓ ε`. -/")
    out.append("def nearGauss4CenterAux : ℕ → ℕ → Int")
    for k in (2, 4, 6):
        for l in (0, 2, 4, 6, 8, 10, 12):
            v = center_aux[f"{k},{l}"]
            out.append(f"  | {k}, {l} => {v}")
    out.append("  | _, _ => 0")
    out.append("")

    out.append(r"""/-- Integer ceiling `⌈a / b⌉` for `a ≥ 0, b > 0` via `(a + b - 1) / b`. -/
def intCeilDiv4 (a b : Int) : Int :=
  (a + b - 1) / b

/-- Concrete `Int` minimum avoiding `LinearOrder` WHNF overhead in `decide +kernel`. -/
def imin4 (a b : Int) : Int := if a ≤ b then a else b

/-- Concrete `Int` maximum avoiding `LinearOrder` WHNF overhead in `decide +kernel`. -/
def imax4 (a b : Int) : Int := if a ≤ b then b else a

/-- Monomial `c * z^deg` as a `List Int` of length `deg + 1`. -/
def pMonom4 (deg : ℕ) (c : Int) : List Int :=
  List.replicate deg 0 ++ [c]

/-- Polynomial power `p ^ k` in `List Int`. -/
def pPow4 (p : List Int) : ℕ → List Int
  | 0 => [1]
  | k + 1 => pMul p (pPow4 p k)

/-- Partial sum `∑_{k < n} p[k] * d^(deg - k) * (a + b * v)^k` for `d^deg * P((a + b * v) / d)`. -/
def pCompLinSum4 (p : List Int) (a b d : Int) (deg : ℕ) : ℕ → List Int
  | 0 => []
  | n + 1 =>
    pAdd (pCompLinSum4 p a b d deg n)
      (pScale (p.getD n 0 * d ^ (deg - n)) (pPow4 [a, b] n))

/-- Homogeneous affine composition `d^deg * P((a + b * v) / d)` on `v ∈ [0, 1]`. -/
def pCompLin4 (deg : ℕ) (a b d : Int) (p : List Int) : List Int :=
  pCompLinSum4 p a b d deg (deg + 1)

/-- Check `z^ℓ · 2522520 K_{k/4, ℓ/4}(z⁸) > 0` on `z ∈ [0, 1]` for `ℓ ∈ {6, 8, 10, 12}`. -/
def checkKPos4One (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  let p := pAdd [k1] (pAdd (pMonom4 (l + 8 - k) k2) (pMonom4 (l + 16) k3))
  unitSegStrictOK (l + 16) p 12

def checkKPos4 : Bool :=
  [2, 4, 6].all fun k ↦ [6, 8, 10, 12].all fun l ↦ checkKPos4One k l

/-- Verify tangent entry `m` (`0 ≤ m < 130`) against `exp(1/16)` rational bounds. -/
def checkNearGauss4TanOne (m : ℕ) : Bool :=
  let (tA, tB) := nearGauss4TanAB.getD m (0, 0)
  if m == 129 then
    decide (tA == nearGauss4Scale7) && decide (tB == 0)
  else
    let loPow := nearGauss4E16LoNum ^ m
    let hiPow := nearGauss4E16HiNum ^ m
    let denPow := nearGauss4E16Den ^ m
    decide (m < 129) && decide (0 ≤ tA) && decide (0 ≤ tB) &&
    decide (16 * hiPow * (nearGauss4Scale7 - tA)
      ≤ (16 + (m : Int)) * denPow * nearGauss4Scale7) &&
    decide (denPow * nearGauss4Scale7 ≤ loPow * tB)

def checkNearGauss4TanTable : Bool :=
  (nearGauss4TanAB.length == 130) &&
  (List.range 130).all checkNearGauss4TanOne

/-- Structural indexed Boolean check over a tier cell list. -/
def checkListWithIdx4 (p : ℕ → Int × Int × Int → Bool) : ℕ → List (Int × Int × Int) → Bool
  | _, [] => true
  | u, row :: rest => p u row && checkListWithIdx4 p (u + 1) rest

/-- Check `(wUb, wLb, fUb)` on cell `[u / Dt, (u + 1) / Dt]`. -/
def checkTierCell4 (Dt8 : Int) (u : ℕ) (row : Int × Int × Int) : Bool :=
  let (wUb, wLb, fUb) := row
  let ua : Int := u
  let ub : Int := (u : Int) + 1
  decide (0 < wUb) &&
  decide (Dt8 * nearGauss4Scale6 ^ 2 ≤ (Dt8 - ub ^ 8) * wUb ^ 2) &&
  decide (0 ≤ wLb) &&
  decide ((Dt8 - ua ^ 8) * wLb ^ 2 ≤ Dt8 * nearGauss4Scale6 ^ 2) &&
  decide (0 ≤ fUb) &&
  decide (nearGauss4Scale6 * ub ^ 8 ≤ 2 * (Dt8 - ub ^ 8) * fUb)

/-- Check all 3 dyadic mesh tables, tail factor, and auxiliary root constants. -/
def checkNearGauss4Scalars : Bool :=
  let S8Top : Int :=
    65536 ^ 7 + 65535 * 65536 ^ 6 + 65535 ^ 2 * 65536 ^ 5 + 65535 ^ 3 * 65536 ^ 4
      + 65535 ^ 4 * 65536 ^ 3 + 65535 ^ 5 * 65536 ^ 2 + 65535 ^ 6 * 65536 + 65535 ^ 7
  (nearGauss4Tier0.length == 960) &&
  (nearGauss4Tier1.length == 480) &&
  (nearGauss4Tier2.length == 255) &&
  checkListWithIdx4 (checkTierCell4 (1024 ^ 8)) 0 nearGauss4Tier0 &&
  checkListWithIdx4 (checkTierCell4 (8192 ^ 8)) 7680 nearGauss4Tier1 &&
  checkListWithIdx4 (checkTierCell4 (65536 ^ 8)) 65280 nearGauss4Tier2 &&
  decide (nearGauss4TailFacUb ^ 2 * 16384 * S8Top ≥ 65536 ^ 7 * nearGauss4Scale6 ^ 2) &&
  decide ((1968 : Int) ^ 4 ≥ 15 * 1000 ^ 4) &&
  decide ((5028 : Int) ^ 4 ≥ 639 * 1000 ^ 4) &&
  decide ((13695 : Int) ^ 4 ≥ 35169 * 1000 ^ 4) &&
  decide (3 * (163300 : Int) ^ 2 ≥ 8 * 100000 ^ 2) &&
  decide ((13 * 76924 : Int) ≥ 1000000) &&
  decide (nearGauss4M10 ^ 2 < nearGauss4S1Den * 100) &&
  decide (3 * nearGauss4S1Den < 200000)

/-- Structural indexed sum over a tier cell list. -/
def sumListWithIdx4 (f : ℕ → Int × Int × Int → Int) : ℕ → List (Int × Int × Int) → Int
  | _, [] => 0
  | u, row :: rest => f u row + sumListWithIdx4 f (u + 1) rest

def cellLowPosUb4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let ua : Int := u
  let ub : Int := (u : Int) + 1
  let hi := 8 * (imax4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
    + imax4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k) + k3 * ub ^ 23)
  if 0 < hi then hi * row.1 else 0

def cellLowPosLb4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let ua : Int := u
  let ub : Int := (u : Int) + 1
  let lo := 8 * (imin4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
    + imin4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k) + k3 * ua ^ 23)
  if 0 < lo then lo * row.2.1 else 0

def cellLowNegUb4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let ua : Int := u
  let ub : Int := (u : Int) + 1
  let lo := 8 * (imin4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
    + imin4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k) + k3 * ua ^ 23)
  if lo < 0 then (-lo) * row.1 else 0

def cellLowNegLb4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let ua : Int := u
  let ub : Int := (u : Int) + 1
  let hi := 8 * (imax4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
    + imax4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k) + k3 * ub ^ 23)
  if hi < 0 then (-hi) * row.2.1 else 0

def sumTierLow4 (Dt : Int) (u0 : ℕ) (rows : List (Int × Int × Int)) (k l : ℕ)
    : Int × Int × Int × Int :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  let Dt16l := Dt ^ (16 + l)
  let Dt8k := Dt ^ (8 + k)
  let spUb := sumListWithIdx4 (cellLowPosUb4 Dt16l Dt8k k1 k2 k3 k l) u0 rows
  let snUb := sumListWithIdx4 (cellLowNegUb4 Dt16l Dt8k k1 k2 k3 k l) u0 rows
  let rowsLb := if u0 == 0 then rows.tail else rows
  let u0Lb := if u0 == 0 then 1 else u0
  let spLb := sumListWithIdx4 (cellLowPosLb4 Dt16l Dt8k k1 k2 k3 k l) u0Lb rowsLb
  let snLb := sumListWithIdx4 (cellLowNegLb4 Dt16l Dt8k k1 k2 k3 k l) u0Lb rowsLb
  (spUb, spLb, snUb, snLb)

/-- Verify `(A, 0, c)` for `ℓ ∈ {0, 2, 4}` (`k ∈ {2, 4, 6}`). -/
def checkEnv4Low (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  let (A, Dkl, cInt) := nearGauss4Env k l
  let cAux := nearGauss4CenterAux k l
  let s0 := sumTierLow4 1024 0 nearGauss4Tier0 k l
  let s1 := sumTierLow4 8192 7680 nearGauss4Tier1 k l
  let s2 := sumTierLow4 65536 65280 nearGauss4Tier2 k l
  let spUb := s0.1 * 64 ^ 24 + s1.1 * 8 ^ 24 + s2.1
  let spLb := s0.2.1 * 64 ^ 24 + s1.2.1 * 8 ^ 24 + s2.2.1
  let snUb := s0.2.2.1 * 64 ^ 24 + s1.2.2.1 * 8 ^ 24 + s2.2.2.1
  let snLb := s0.2.2.2 * 64 ^ 24 + s1.2.2.2 * 8 ^ 24 + s2.2.2.2
  let Dtop : Int := 65536
  let uaT : Int := 65535
  let den24 : Int := 2 * nearGauss4Scale8 * nearGauss4KLcm * Dtop ^ 24 * nearGauss4Scale6
  let ktLo := 8 * (imin4 (k1 * uaT ^ (7 - l) * Dtop ^ (16 + l))
      (k1 * Dtop ^ (7 - l) * Dtop ^ (16 + l))
    + imin4 (k2 * uaT ^ (15 - k) * Dtop ^ (8 + k)) (k2 * Dtop ^ (15 - k) * Dtop ^ (8 + k))
    + k3 * uaT ^ 23)
  let ktHi := 8 * (imax4 (k1 * uaT ^ (7 - l) * Dtop ^ (16 + l))
      (k1 * Dtop ^ (7 - l) * Dtop ^ (16 + l))
    + imax4 (k2 * uaT ^ (15 - k) * Dtop ^ (8 + k)) (k2 * Dtop ^ (15 - k) * Dtop ^ (8 + k))
    + k3 * Dtop ^ 23)
  let ipTail7 := intCeilDiv4 (nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7)
    (2 * nearGauss4Scale8 * nearGauss4KLcm * Dtop ^ 23 * nearGauss4Scale6)
  let i0Mesh7 := intCeilDiv4 ((nearGauss4CHi * spUb - nearGauss4CLo * snLb) * nearGauss4Scale7)
    den24
  let inMesh7 := intCeilDiv4 (nearGauss4CHi * snUb * nearGauss4Scale7) den24
  let gDen10 : Int := (8 - (l : Int)) * (16 - (k : Int)) * 10
  let gLo7 : Int := (8 * nearGauss4CLo) / gDen10
  let gHi7 : Int := intCeilDiv4 (8 * nearGauss4CHi) gDen10
  let loE := gLo7 - (i0Mesh7 + ipTail7)
  let hiE := gHi7 + inMesh7
  decide (k1 ≤ 0) && decide (0 < k3) && decide (0 ≤ ktLo) &&
  decide (nearGauss4CLo * spLb ≥ nearGauss4CHi * snUb) &&
  decide (nearGauss4CHi * spUb ≥ nearGauss4CLo * snLb) &&
  decide (0 ≤ snUb) && decide (Dkl == 0) &&
  decide (hiE - cAux ≤ A) && decide (cAux - loE ≤ A) &&
  (if l == 0 then decide (cInt == 0) else decide (cInt == cAux))

/-- Mode selector `m ∈ [0, 129]` on cell `(u, row)` for `ℓ ∈ {6, 8, 10, 12}`. -/
def cellTanIdx4 (u : ℕ) (fUb : Int) : ℕ :=
  if u == 0 then 0 else if 143974 ≤ fUb then 129 else Int.toNat ((896 * fUb + 500000) / 1000000)

def cellHighC0_4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let m := cellTanIdx4 u row.2.2
  if m == 0 then 0
  else
    let ua : Int := u
    let ub : Int := (u : Int) + 1
    let t1Hi := if l ≤ 7 then imax4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
      else intCeilDiv4 (k1 * Dt16l) (ua ^ (l - 7))
    let t2Hi := imax4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k)
    let kHi := 8 * (t1Hi + t2Hi + k3 * ub ^ 23)
    kHi * row.1 * (nearGauss4TanAB.getD m (nearGauss4Scale7, 0)).1

def cellHighDm0_4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let m := cellTanIdx4 u row.2.2
  if m == 0 then
    let ua : Int := u
    let ub : Int := (u : Int) + 1
    let t1H := if l ≤ 7 then imax4 (k1 * ua ^ (15 - l) * Dt16l) (k1 * ub ^ (15 - l) * Dt16l)
      else k1 * ub ^ (15 - l) * Dt16l
    let t2H := imax4 (k2 * ua ^ (23 - k) * Dt8k) (k2 * ub ^ (23 - k) * Dt8k)
    (t1H + t2H + k3 * ub ^ 31) * row.1 ^ 3
  else 0

def cellHighDp4 (Dt16l Dt8k k1 k2 k3 : Int) (k l u : ℕ) (row : Int × Int × Int) : Int :=
  let m := cellTanIdx4 u row.2.2
  if m == 0 then 0
  else
    let ua : Int := u
    let ub : Int := (u : Int) + 1
    let t1Hi := if l ≤ 7 then imax4 (k1 * ua ^ (7 - l) * Dt16l) (k1 * ub ^ (7 - l) * Dt16l)
      else intCeilDiv4 (k1 * Dt16l) (ua ^ (l - 7))
    let t2Hi := imax4 (k2 * ua ^ (15 - k) * Dt8k) (k2 * ub ^ (15 - k) * Dt8k)
    let kHi := 8 * (t1Hi + t2Hi + k3 * ub ^ 23)
    kHi * row.1 * (nearGauss4TanAB.getD m (nearGauss4Scale7, 0)).2 * row.2.2

def sumTierHigh4 (Dt : Int) (u0 : ℕ) (rows : List (Int × Int × Int)) (k l : ℕ)
    : Int × Int × Int :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  let Dt16l := Dt ^ (16 + l)
  let Dt8k := Dt ^ (8 + k)
  (sumListWithIdx4 (cellHighC0_4 Dt16l Dt8k k1 k2 k3 k l) u0 rows,
   sumListWithIdx4 (cellHighDm0_4 Dt16l Dt8k k1 k2 k3 k l) u0 rows,
   sumListWithIdx4 (cellHighDp4 Dt16l Dt8k k1 k2 k3 k l) u0 rows)

/-- Verify `(A, D_kl, c)` for `ℓ ∈ {6, 8, 10, 12}` (`k ∈ {2, 4, 6}`). -/
def checkEnv4High (k l : ℕ) : Bool :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  let (A, Dkl, cInt) := nearGauss4Env k l
  let cAux := nearGauss4CenterAux k l
  let h0 := sumTierHigh4 1024 0 nearGauss4Tier0 k l
  let h1 := sumTierHigh4 8192 7680 nearGauss4Tier1 k l
  let h2 := sumTierHigh4 65536 65280 nearGauss4Tier2 k l
  let c0Comb := h0.1 * 64 ^ 24 + h1.1 * 8 ^ 24 + h2.1
  let dm0Comb := h0.2.1 * 64 ^ 32 + h1.2.1 * 8 ^ 32 + h2.2.1
  let dpComb := h0.2.2 * 64 ^ 24 + h1.2.2 * 8 ^ 24 + h2.2.2
  let Dtop : Int := 65536
  let uaT : Int := 65535
  let den24 : Int := 2 * nearGauss4Scale8 * nearGauss4KLcm * Dtop ^ 24 * nearGauss4Scale6
  let den32 : Int := nearGauss4Scale8 * nearGauss4Scale6 ^ 3 * nearGauss4KLcm * Dtop ^ 32
  let t1T := if l == 6 then imax4 (k1 * uaT) (k1 * Dtop) * Dtop ^ 22
    else intCeilDiv4 (k1 * Dtop ^ (16 + l)) (uaT ^ (l - 7))
  let ktHi := 8 * (t1T + imax4 (k2 * uaT ^ (15 - k) * Dtop ^ (8 + k))
    (k2 * Dtop ^ (15 - k) * Dtop ^ (8 + k)) + k3 * Dtop ^ 23)
  let c0Mesh7 := intCeilDiv4 (nearGauss4CHi * c0Comb) den24
  let c0Tail7 := intCeilDiv4 (nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7)
    (2 * nearGauss4Scale8 * nearGauss4KLcm * Dtop ^ 23 * nearGauss4Scale6)
  let C0Int := c0Mesh7 + c0Tail7
  let d2Part1 := intCeilDiv4 (2 * nearGauss4CHi * dm0Comb * nearGauss4Scale7) den32
  let d2Part2 := intCeilDiv4 (nearGauss4CHi * dpComb) (den24 * nearGauss4Scale6)
  decide (0 < k1) && decide (0 < k3) && decide (0 ≤ c0Comb) &&
  decide (0 ≤ dm0Comb) && decide (0 ≤ dpComb) && decide (0 ≤ ktHi) &&
  decide (0 ≤ Dkl) && decide (d2Part1 + d2Part2 ≤ Dkl) &&
  (if l == 6 then
    let s0 := sumTierLow4 1024 0 nearGauss4Tier0 k 6
    let s1 := sumTierLow4 8192 7680 nearGauss4Tier1 k 6
    let s2 := sumTierLow4 65536 65280 nearGauss4Tier2 k 6
    let spUb := s0.1 * 64 ^ 24 + s1.1 * 8 ^ 24 + s2.1
    let spLb := s0.2.1 * 64 ^ 24 + s1.2.1 * 8 ^ 24 + s2.2.1
    let ipUb7 := intCeilDiv4 (nearGauss4CHi * spUb * nearGauss4Scale7) den24 + c0Tail7
    let ipLb7 := (nearGauss4CLo * spLb * nearGauss4Scale7) / den24
    let gDen10 : Int := 2 * (16 - (k : Int)) * 10
    let gLo7 : Int := (8 * nearGauss4CLo) / gDen10
    let gHi7 : Int := intCeilDiv4 (8 * nearGauss4CHi) gDen10
    let core0Lo := gLo7 - ipUb7
    let core0Hi := gHi7 - ipLb7
    decide (0 ≤ spUb) && decide (0 ≤ spLb) &&
    decide (cInt == cAux) &&
    decide (4 * (core0Hi + C0Int - cAux) + 7 * Dkl ≤ 4 * A) &&
    decide (4 * (cAux - core0Lo) - 7 * Dkl ≤ 4 * A)
   else
    decide (cInt == 0) && decide (cAux == 2 * C0Int + 7 * Dkl) &&
    decide (C0Int ≤ 2 * A))

def checkNearGauss4Envelopes : Bool :=
  [2, 4, 6].all fun k ↦
    ([0, 2, 4].all fun l ↦ checkEnv4Low k l) &&
    ([6, 8, 10, 12].all fun l ↦ checkEnv4High k l)
""")

    def emit_match3(doc: str, name: str, tbl: dict[str, int]) -> None:
        out.append(doc)
        out.append(f"def {name} : ℕ → ℕ → ℕ → Int")
        entries = []
        for j in (2, 4, 6):
            for k in (2, 4, 6):
                for l in (0, 2, 4, 6, 8, 10, 12):
                    key = f"{j},{k},{l}"
                    if key in tbl:
                        entries.append(f"| {j}, {k}, {l} => {tbl[key]}")
        cur = " "
        for e in entries:
            if cur != " " and len(cur) + 1 + len(e) > 96:
                out.append(cur)
                cur = "  " + e
            else:
                cur += " " + e
        if cur != " ":
            out.append(cur)
        out.append("  | _, _, _ => 0")
        out.append("")

    emit_match3(
        "/-- Contraction upper-bound table `1000 * c_{j,k,ℓ}^{\\mathrm{ub}}` (`j, k ∈ {2, 4, 6}`). -/",
        "nearGauss4ContrUb1000",
        contr_ub,
    )
    emit_match3(
        "/-- Exact integer squared Wiener–Itô contraction constants `c_{j,k,ℓ}^2`. -/",
        "nearGauss4ContrSqExact",
        contr_sq,
    )

    out.append("/-- Pre-summed `∑_ℓ A_{k,ℓ} * contrUb1000 j k ℓ` for `j, k ∈ {2, 4, 6}`. -/")
    out.append("def nearGauss4TriA : ℕ → ℕ → Int")
    for j in (2, 4, 6):
        for k in (2, 4, 6):
            out.append(f"  | {j}, {k} => {tri_a[f'{j},{k}']}")
    out.append("  | _, _ => 0")
    out.append("")

    out.append("/-- Pre-summed `∑_ℓ D_{k,ℓ} * contrUb1000 j k ℓ` for `j, k ∈ {2, 4, 6}`. -/")
    out.append("def nearGauss4TriD : ℕ → ℕ → Int")
    for j in (2, 4, 6):
        for k in (2, 4, 6):
            out.append(f"  | {j}, {k} => {tri_d[f'{j},{k}']}")
    out.append("  | _, _ => 0")
    out.append("")

    out.append(r"""def checkNearGauss4ContrTable : Bool :=
  ([2, 4, 6].all fun j ↦ [2, 4, 6].all fun k ↦
    let sumA := [0, 2, 4, 6, 8, 10, 12].foldl (fun acc l ↦
      acc + (nearGauss4Env k l).1 * nearGauss4ContrUb1000 j k l) 0
    let sumD := [0, 2, 4, 6, 8, 10, 12].foldl (fun acc l ↦
      acc + (nearGauss4Env k l).2.1 * nearGauss4ContrUb1000 j k l) 0
    decide (nearGauss4TriA j k == sumA) &&
    decide (nearGauss4TriD j k == sumD) &&
    ([0, 2, 4, 6, 8, 10, 12].all fun l ↦
      decide (0 ≤ nearGauss4ContrUb1000 j k l) &&
      decide ((nearGauss4ContrUb1000 j k l) ^ 2 ≥ 1000000 * nearGauss4ContrSqExact j k l)))

/-- Slab record for `q ∈ [qL / 100000, qR / 100000]`. -/
structure NearGauss4QSlab where
  qL : Int
  qR : Int
  u2Fac : Int
  u6Fac : Int
  mFac : Int
  ctFac : Int
  rho4 : Int
  uLo : Int
  pN2 : List Int
  pUt2 : List Int
""")

    for b in range(5):
        out.append(f"private def nearGauss4QSlabsB{b} : List NearGauss4QSlab :=")
        out.append("  [")
        batch = qslabs[b * 5 : (b + 1) * 5]
        for idx, s in enumerate(batch):
            comma = "," if idx + 1 < len(batch) else ""
            pn2 = "[" + ", ".join(str(int(v)) for v in s["pN2"]) + "]"
            put2 = "[" + ", ".join(str(int(v)) for v in s["pUt2"]) + "]"
            out.append(
                f"    ⟨{s['qL']}, {s['qR']}, {s['u2Fac']}, {s['u6Fac']}, "
                f"{s['mFac']}, {s['ctFac']}, {s['rho4']}, {s['uLo']},"
            )
            out.append(f"      {pn2},")
            out.append(f"      {put2}⟩{comma}")
        out.append("  ]")
        out.append("")

    out.append(r"""/-- Certified 25-slab stereographic `q`-partition covering `[0, 76924 / 100000]`. -/
def nearGauss4QSlabs : List NearGauss4QSlab :=
  nearGauss4QSlabsB0 ++ nearGauss4QSlabsB1 ++ nearGauss4QSlabsB2
    ++ nearGauss4QSlabsB3 ++ nearGauss4QSlabsB4

/-- Drift polynomial `(1 + u²)³ · (c_lo / (24 · 10⁸)) · (1 - 2 W² / 3)` scaled by `5184 · 10³⁰`. -/
def nearGauss4DriftPoly : List Int :=
  pScale (nearGauss4CLo * 72 * 10 ^ 22) (pMul [3, 0, -2, 0, 3] [1, 0, 1])

/-- Remainder polynomial `P_rem` on `q`-slab `s` scaled by `5184 · 10³⁰ · (1 + u²)³`. -/
def nearGauss4SlabRemPoly (s : NearGauss4QSlab) : List Int :=
  let tNum : List Int := [1, 0, -1]
  let wNum : List Int := [0, 2]
  let u2P := pScale s.u2Fac tNum
  let u4P := pScale 163300 wNum
  let u6P := pScale s.u6Fac tNum
  let nuP (m : ℕ) : List Int := if m == 2 then u2P else if m == 4 then u4P else u6P
  let ut4P := pAdd (pAdd (pScale 1968 u2P) (pScale 5028 u4P)) (pScale 13695 u6P)
  let p2step := [2, 4, 6].foldl (fun accK k ↦
    let accC := [2, 4, 6].foldl (fun accL l ↦
      let cAbs : Int := Int.natAbs (nearGauss4Env k l).2.2
      [2, 4, 6].foldl (fun accJ j ↦
        let cub := nearGauss4ContrUb1000 j k l
        if cub == 0 then accJ
        else pAdd accJ (pScale (100000 * cAbs * cub) (pMul (nuP l) (pMul (nuP j) (nuP k)))))
        accL) accK
    [2, 4, 6].foldl (fun accJ j ↦
      let envJK := pAdd (pScale (100000 * nearGauss4TriA j k) s.pUt2)
        (pScale (274 * nearGauss4TriD j k) ut4P)
      pAdd accJ (pMul envJK (pMul (nuP j) (nuP k)))) accC) []
  let mP := pScale s.mFac tNum
  let btP := wNum
  let ctP := pScale s.ctFac tNum
  let bP := s.pN2
  let mP2 := pMul mP mP
  let btP2 := pMul btP btP
  let ctP2 := pMul ctP ctP
  let ctP3 := pMul ctP2 ctP
  let rho360 : Int := 90 * s.rho4
  let invRho360 : Int := (4 * 360) / s.rho4
  let pK6 := pAdd
    (pAdd
      (pAdd (pScale (2073600 * 10 ^ 5) (pMul mP2 btP))
            (pScale (1008000 * 10 ^ 10) (pMul mP btP2)))
      (pAdd (pScale (15552000 * 10 ^ 5) (pMul mP (pMul btP ctP)))
            (pScale 373248000 (pMul mP ctP2))))
    (pAdd
      (pAdd
        (pAdd (pScale (2419200 * 10 ^ 10) (pMul btP2 ctP))
              (pScale (72576000 * 10 ^ 5) (pMul btP ctP2)))
        (pAdd (pScale 829440000 ctP3)
              (pScale 345600 (pMul mP2 bP))))
      (pAdd
        (pAdd (pScale (21600 * 10 ^ 10) (pMul btP2 bP))
              (pScale 15552000 (pMul ctP2 bP)))
        (pAdd (pScale 49766400 (pMul mP2 ctP))
          (pAdd (pScale (31680 * rho360 * 10 ^ 5) (pMul btP (pMul ctP mP)))
                (pScale (1760 * invRho360 * 10 ^ 5) (pMul btP (pMul ctP bP)))))))
  pAdd (pScale (200000 * nearGauss4CHi) pK6) (pScale 81 p2step)

/-- Verify one `q`-slab `s` via pure-integer Bernstein subdivision (`unitSegStrictOK`). -/
def checkNearGauss4OneSlab (s : NearGauss4QSlab) : Bool :=
  let radN2 := pAdd (pScale (100000 * (100000 - 4 * s.qL)) [1, 0, -2, 0, 1])
    (pScale (100000 * 1200000) [0, 0, 1])
  let qN2Diff := pSub (pMul s.pN2 s.pN2) radN2
  let radUt2 := pAdd (pScale (400000 * (300000 - 2 * s.qL)) [1, 0, -2, 0, 1])
    (pScale (400000 * 800000) [0, 0, 1])
  let qUt2Diff := pSub (pScale 3 (pMul s.pUt2 s.pUt2)) radUt2
  let pRem := nearGauss4SlabRemPoly s
  let diffMain := pSub (pScale nearGauss4M10 nearGauss4DriftPoly) (pScale 10 pRem)
  let span := 100000 - s.uLo
  decide (0 ≤ s.qL) && decide (s.qL < s.qR) && decide (s.qR ≤ 76924) &&
  decide (0 < s.u2Fac) && decide (s.u2Fac ^ 2 ≥ 400000 * (100000 - s.qL)) &&
  decide (0 < s.u6Fac) && decide (3 * s.u6Fac ^ 2 ≥ 400000 * s.qR) &&
  decide (0 < s.mFac) && decide (72 * s.mFac ^ 2 ≥ 100000 * (100000 - s.qL)) &&
  decide (0 < s.ctFac) && decide (240 * s.ctFac ^ 2 ≥ 100000 * s.qR) &&
  decide (0 < s.rho4) && decide ((360 : Int) % s.rho4 == 0) &&
  decide (0 ≤ s.uLo) && decide (s.uLo < 100000) &&
  (if s.uLo == 0 then true
   else decide (4 * s.qL > 100000) &&
     decide ((4 * s.qL - 100000) * (100000 ^ 2 - s.uLo ^ 2) ^ 2
       > 800000 * 100000 ^ 2 * s.uLo ^ 2)) &&
  (s.pN2.length == 5) && (s.pUt2.length == 5) &&
  unitSegStrictOK 4 (pCompLin4 4 s.uLo span 100000 s.pN2) 6 &&
  unitSegStrictOK 8 (pCompLin4 8 s.uLo span 100000 qN2Diff) 6 &&
  unitSegStrictOK 4 (pCompLin4 4 s.uLo span 100000 s.pUt2) 6 &&
  unitSegStrictOK 8 (pCompLin4 8 s.uLo span 100000 qUt2Diff) 6 &&
  unitSegStrictOK 12 (pCompLin4 12 s.uLo span 100000 diffMain) 6

/-- Verify contiguous `q`-slab chain from `0` to `76924`. -/
def checkSlabChain4 : Int → List NearGauss4QSlab → Bool
  | cur, [] => decide (cur == 76924)
  | cur, s :: rest => decide (s.qL == cur) && checkSlabChain4 s.qR rest

def checkNearGauss4QSlabs : Bool :=
  checkSlabChain4 0 nearGauss4QSlabs &&
  nearGauss4QSlabs.all checkNearGauss4OneSlab

/-- Master boolean check for the near-Gaussian fourth-chaos regime (`0 < s ≤ 1 / 66500`). -/
def checkChaos4NearGauss : Bool :=
  checkKPos4 &&
  checkNearGauss4TanTable &&
  checkNearGauss4Scalars &&
  checkNearGauss4Envelopes &&
  checkNearGauss4ContrTable &&
  checkNearGauss4QSlabs

theorem checkKPos4_ok : checkKPos4 = true := by decide +kernel
theorem checkNearGauss4TanTable_ok : checkNearGauss4TanTable = true := by decide +kernel
theorem checkNearGauss4Scalars_ok : checkNearGauss4Scalars = true := by decide +kernel
theorem checkNearGauss4ContrTable_ok : checkNearGauss4ContrTable = true := by decide +kernel

private theorem sumListWithIdx4_append (f : ℕ → Int × Int × Int → Int) :
    ∀ (u : ℕ) (xs ys : List (Int × Int × Int)),
      sumListWithIdx4 f u (xs ++ ys)
        = sumListWithIdx4 f u xs + sumListWithIdx4 f (u + xs.length) ys
  | _, [], _ => by
    simp only [List.nil_append, sumListWithIdx4, List.length_nil, Nat.add_zero, Int.zero_add]
  | u, _ :: xs, ys => by
    simp only [List.cons_append, sumListWithIdx4, List.length_cons,
      sumListWithIdx4_append f (u + 1) xs ys]
    have hu : u + 1 + xs.length = u + (xs.length + 1) := by omega
    rw [hu, Int.add_assoc]

private theorem sumListWithIdx4_step (f : ℕ → Int × Int × Int → Int)
    {u u' : ℕ} {xs ys : List (Int × Int × Int)} (h : u + xs.length = u') :
    sumListWithIdx4 f u (xs ++ ys)
      = sumListWithIdx4 f u xs + sumListWithIdx4 f u' ys := by
  rw [sumListWithIdx4_append, h]
""")

    def emit_fast_sum(fname: str, tier_idx: int, u0: int, n_parts: int, tail0: bool = False) -> None:
        out.append(f"private def {fname} (f : ℕ → Int × Int × Int → Int) : Int :=")
        if tail0:
            out.append(f"  sumListWithIdx4 f 1 nearGauss4Tier{tier_idx}Part0.tail")
        else:
            out.append(f"  sumListWithIdx4 f {u0} nearGauss4Tier{tier_idx}Part0")
        for p in range(1, n_parts - 1):
            out.append(
                f"    + (sumListWithIdx4 f {u0 + 32 * p} nearGauss4Tier{tier_idx}Part{p}"
            )
        out.append(
            f"    + sumListWithIdx4 f {u0 + 32 * (n_parts - 1)} "
            f"nearGauss4Tier{tier_idx}Part{n_parts - 1}" + ")" * (n_parts - 2)
        )
        out.append("")

    emit_fast_sum("sumTier0Fast4", 0, 0, 30, False)
    emit_fast_sum("sumTier0LbFast4", 0, 0, 30, True)
    emit_fast_sum("sumTier1Fast4", 1, 7680, 15, False)
    emit_fast_sum("sumTier2Fast4", 2, 65280, 8, False)

    def emit_step_rewrites(n_steps: int) -> None:
        rem = n_steps
        while rem > 0:
            take = min(3, rem)
            out.append("  rw [" + ", ".join(["sumListWithIdx4_step f rfl"] * take) + "]")
            rem -= take
        out.append("  rfl")
        out.append("")

    out.append("private theorem sumTier0Fast4_eq (f : ℕ → Int × Int × Int → Int) :")
    out.append("    sumListWithIdx4 f 0 nearGauss4Tier0 = sumTier0Fast4 f := by")
    out.append("  unfold nearGauss4Tier0 sumTier0Fast4")
    emit_step_rewrites(29)

    out.append("private theorem tier0_tail_eq : nearGauss4Tier0.tail =")
    out.append("  nearGauss4Tier0Part0.tail")
    for p in range(1, 29):
        out.append(f"    ++ (nearGauss4Tier0Part{p}")
    out.append("    ++ nearGauss4Tier0Part29" + ")" * 28)
    out.append("  := rfl")
    out.append("")

    out.append("private theorem sumTier0LbFast4_eq (f : ℕ → Int × Int × Int → Int) :")
    out.append("    sumListWithIdx4 f 1 nearGauss4Tier0.tail = sumTier0LbFast4 f := by")
    out.append("  rw [tier0_tail_eq]; unfold sumTier0LbFast4")
    emit_step_rewrites(29)

    out.append("private theorem sumTier1Fast4_eq (f : ℕ → Int × Int × Int → Int) :")
    out.append("    sumListWithIdx4 f 7680 nearGauss4Tier1 = sumTier1Fast4 f := by")
    out.append("  unfold nearGauss4Tier1 sumTier1Fast4")
    emit_step_rewrites(14)

    out.append("private theorem sumTier2Fast4_eq (f : ℕ → Int × Int × Int → Int) :")
    out.append("    sumListWithIdx4 f 65280 nearGauss4Tier2 = sumTier2Fast4 f := by")
    out.append("  unfold nearGauss4Tier2 sumTier2Fast4")
    emit_step_rewrites(7)

    out.append(r"""private theorem sumTierLow4_t0_eq (k l : ℕ) :
    sumTierLow4 1024 0 nearGauss4Tier0 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (1024 : Int) ^ (16 + l)
      let Dt8k : Int := (1024 : Int) ^ (8 + k)
      (sumTier0Fast4 (cellLowPosUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier0LbFast4 (cellLowPosLb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier0Fast4 (cellLowNegUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier0LbFast4 (cellLowNegLb4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierLow4
  simp only [beq_self_eq_true, ↓reduceIte, sumTier0Fast4_eq, sumTier0LbFast4_eq]

private theorem sumTierLow4_t1_eq (k l : ℕ) :
    sumTierLow4 8192 7680 nearGauss4Tier1 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (8192 : Int) ^ (16 + l)
      let Dt8k : Int := (8192 : Int) ^ (8 + k)
      (sumTier1Fast4 (cellLowPosUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier1Fast4 (cellLowPosLb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier1Fast4 (cellLowNegUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier1Fast4 (cellLowNegLb4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierLow4
  simp only [show ((7680 : ℕ) == 0) = false from rfl, Bool.false_eq_true, ↓reduceIte,
    sumTier1Fast4_eq]

private theorem sumTierLow4_t2_eq (k l : ℕ) :
    sumTierLow4 65536 65280 nearGauss4Tier2 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (65536 : Int) ^ (16 + l)
      let Dt8k : Int := (65536 : Int) ^ (8 + k)
      (sumTier2Fast4 (cellLowPosUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier2Fast4 (cellLowPosLb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier2Fast4 (cellLowNegUb4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier2Fast4 (cellLowNegLb4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierLow4
  simp only [show ((65280 : ℕ) == 0) = false from rfl, Bool.false_eq_true, ↓reduceIte,
    sumTier2Fast4_eq]

private theorem sumTierHigh4_t0_eq (k l : ℕ) :
    sumTierHigh4 1024 0 nearGauss4Tier0 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (1024 : Int) ^ (16 + l)
      let Dt8k : Int := (1024 : Int) ^ (8 + k)
      (sumTier0Fast4 (cellHighC0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier0Fast4 (cellHighDm0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier0Fast4 (cellHighDp4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierHigh4; simp only [sumTier0Fast4_eq]

private theorem sumTierHigh4_t1_eq (k l : ℕ) :
    sumTierHigh4 8192 7680 nearGauss4Tier1 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (8192 : Int) ^ (16 + l)
      let Dt8k : Int := (8192 : Int) ^ (8 + k)
      (sumTier1Fast4 (cellHighC0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier1Fast4 (cellHighDm0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier1Fast4 (cellHighDp4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierHigh4; simp only [sumTier1Fast4_eq]

private theorem sumTierHigh4_t2_eq (k l : ℕ) :
    sumTierHigh4 65536 65280 nearGauss4Tier2 k l =
      let (k1, k2, k3) := nearGauss4KCoeffs k l
      let Dt16l : Int := (65536 : Int) ^ (16 + l)
      let Dt8k : Int := (65536 : Int) ^ (8 + k)
      (sumTier2Fast4 (cellHighC0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier2Fast4 (cellHighDm0_4 Dt16l Dt8k k1 k2 k3 k l),
       sumTier2Fast4 (cellHighDp4 Dt16l Dt8k k1 k2 k3 k l)) := by
  unfold sumTierHigh4; simp only [sumTier2Fast4_eq]
""")

    tiers_meta = [
        (0, 1024, 0, tier0, "nearGauss4Tier0"),
        (1, 8192, 7680, tier1, "nearGauss4Tier1"),
        (2, 65536, 65280, tier2, "nearGauss4Tier2"),
    ]
    scale7 = int(sc["nearGauss4Scale7"])
    for k in (2, 4, 6):
        for l in (0, 2, 4, 6):
            k1, k2, k3 = k_coeffs[f"{k},{l}"]
            for ti, Dt, u0, trows, tname in tiers_meta:
                vals = _ng4_sum_tier_low(Dt, u0, trows, k1, k2, k3, k, l)
                out.append(f"private theorem low_s{ti}_{k}_{l} :")
                out.append(f"    sumTierLow4 {Dt} {u0} {tname} {k} {l} = (")
                for vi, v in enumerate(vals):
                    expr_lines = _fmt_bigint_expr(v)
                    expr_lines[-1] += "," if vi + 1 < len(vals) else ") := by"
                    out.extend(expr_lines)
                out.append(f"  rw [sumTierLow4_t{ti}_eq]; decide +kernel")
        for l in (6, 8, 10, 12):
            k1, k2, k3 = k_coeffs[f"{k},{l}"]
            for ti, Dt, u0, trows, tname in tiers_meta:
                vals = _ng4_sum_tier_high(Dt, u0, trows, tan_ab, scale7, k1, k2, k3, k, l)
                out.append(f"private theorem high_h{ti}_{k}_{l} :")
                out.append(f"    sumTierHigh4 {Dt} {u0} {tname} {k} {l} = (")
                for vi, v in enumerate(vals):
                    expr_lines = _fmt_bigint_expr(v)
                    expr_lines[-1] += "," if vi + 1 < len(vals) else ") := by"
                    out.extend(expr_lines)
                out.append(f"  rw [sumTierHigh4_t{ti}_eq]; decide +kernel")
        for l in (0, 2, 4):
            out.append(f"private theorem env_{k}_{l}_ok : checkEnv4Low {k} {l} = true := by")
            out.append("  unfold checkEnv4Low")
            out.append(f"  rw [low_s0_{k}_{l}, low_s1_{k}_{l}, low_s2_{k}_{l}]")
            out.append("  decide +kernel")
        for l in (6, 8, 10, 12):
            out.append(f"private theorem env_{k}_{l}_ok : checkEnv4High {k} {l} = true := by")
            out.append("  unfold checkEnv4High")
            if l == 6:
                out.append(f"  rw [high_h0_{k}_6, high_h1_{k}_6, high_h2_{k}_6,")
                out.append(f"    low_s0_{k}_6, low_s1_{k}_6, low_s2_{k}_6]")
            else:
                out.append(f"  rw [high_h0_{k}_{l}, high_h1_{k}_{l}, high_h2_{k}_{l}]")
            out.append("  decide +kernel")

    out.append("")
    out.append(r"""theorem checkNearGauss4Envelopes_ok : checkNearGauss4Envelopes = true := by
  unfold checkNearGauss4Envelopes
  simp only [List.all_cons, List.all_nil, Bool.and_self,
    env_2_0_ok, env_2_2_ok, env_2_4_ok, env_2_6_ok, env_2_8_ok,
    env_2_10_ok, env_2_12_ok, env_4_0_ok, env_4_2_ok, env_4_4_ok,
    env_4_6_ok, env_4_8_ok, env_4_10_ok, env_4_12_ok, env_6_0_ok,
    env_6_2_ok, env_6_4_ok, env_6_6_ok, env_6_8_ok, env_6_10_ok,
    env_6_12_ok]

private theorem qslabs_chain_ok : checkSlabChain4 0 nearGauss4QSlabs = true := by decide +kernel
private theorem qslabs_b0_ok :
    nearGauss4QSlabsB0.all checkNearGauss4OneSlab = true := by decide +kernel
private theorem qslabs_b1_ok :
    nearGauss4QSlabsB1.all checkNearGauss4OneSlab = true := by decide +kernel
private theorem qslabs_b2_ok :
    nearGauss4QSlabsB2.all checkNearGauss4OneSlab = true := by decide +kernel
private theorem qslabs_b3_ok :
    nearGauss4QSlabsB3.all checkNearGauss4OneSlab = true := by decide +kernel
private theorem qslabs_b4_ok :
    nearGauss4QSlabsB4.all checkNearGauss4OneSlab = true := by decide +kernel

theorem checkNearGauss4QSlabs_ok : checkNearGauss4QSlabs = true := by
  unfold checkNearGauss4QSlabs
  rw [qslabs_chain_ok, Bool.true_and]
  unfold nearGauss4QSlabs
  simp only [List.all_append, qslabs_b0_ok, qslabs_b1_ok, qslabs_b2_ok, qslabs_b3_ok,
    qslabs_b4_ok, Bool.and_self]

theorem checkChaos4NearGauss_ok : checkChaos4NearGauss = true := by
  unfold checkChaos4NearGauss
  simp only [checkKPos4_ok, checkNearGauss4TanTable_ok, checkNearGauss4Scalars_ok,
    checkNearGauss4Envelopes_ok, checkNearGauss4ContrTable_ok, checkNearGauss4QSlabs_ok,
    Bool.and_self]

end Grothe.Chaos.Fourth
""")
    text = "\n".join(out)
    ccc.check_line_widths("NearGaussCheck.lean", text)
    return text


# ---------------------------------------------------------------------------
# 3. WickGraphData.lean (general chaos degree `deg` in {2, 4})
# ---------------------------------------------------------------------------

def _wg_norm(es: list[tuple[int, int]]) -> tuple[tuple[int, int], ...]:
    return tuple(sorted((min(a, b), max(a, b)) for a, b in es))


def _wg_canon(es: list[tuple[int, int]], n_verts: int) -> tuple[tuple[tuple[int, int], ...], tuple[int, ...]]:
    best = None
    best_p = None
    for p in itertools.permutations(range(n_verts)):
        k = _wg_norm([(p[a], p[b]) for a, b in es])
        if best is None or k < best:
            best = k
            best_p = p
    assert best is not None and best_p is not None
    return best, best_p


def _wg_deg(es: tuple[tuple[int, int], ...], n_verts: int) -> list[int]:
    d = [0] * n_verts
    for a, b in es:
        d[a] += 1
        d[b] += 1
    return d


def _wg_run(n_verts: int, deg_target: int, rule: str) -> dict:
    root: tuple[tuple[int, int], ...] = ()
    states: dict = {}
    stack = [root]
    while stack:
        s = stack.pop()
        if s in states:
            continue
        d = _wg_deg(s, n_verts)
        if all(x == deg_target for x in d):
            states[s] = None
            continue
        cands = [v for v in range(n_verts) if d[v] < deg_target]
        v0 = max(cands, key=lambda v: (d[v], -v)) if rule == "max" else min(cands, key=lambda v: (d[v], v))
        succ = []
        for t in range(n_verts):
            if t == v0 or d[t] >= deg_target:
                continue
            c, p = _wg_canon(list(s) + [(v0, t)], n_verts)
            succ.append((t, c, p))
            stack.append(c)
        states[s] = (v0, deg_target - d[v0], succ)
    return states


def _wg_wrap(text: str) -> str:
    out: list[str] = []
    for line in text.splitlines():
        if len(line) <= 100:
            out.append(line)
            continue
        if " + " in line and (
            "linear_combination" in line or "theorem wg" in line or "lemma wg" in line
        ):
            indent = len(line) - len(line.lstrip())
            sub_indent = " " * (indent + 4)
            parts = line.split(" + ")
            cur = parts[0]
            for p in parts[1:]:
                if len(cur) + 3 + len(p) <= 100:
                    cur += " + " + p
                else:
                    out.append(cur)
                    cur = sub_indent + "+ " + p
            out.append(cur)
            continue
        if "step_cert" in line and "(succ := [" in line:
            indent = len(line) - len(line.lstrip())
            sub = " " * (indent + 2)
            idx = line.index("(succ := [")
            head = line[:idx].rstrip()
            tail = line[idx:]
            items = tail.split("), (")
            out.append(head)
            cur = sub + items[0]
            for it in items[1:]:
                cand = cur + "), (" + it
                if len(cand) <= 100:
                    cur = cand
                else:
                    out.append(cur + "),")
                    cur = sub + "  (" + it
            out.append(cur)
            continue
        if "def wg" in line and " := [" in line:
            idx = line.index(" := [")
            out.append(line[:idx + 4])
            lines_list = line[idx + 4:]
            if len("  " + lines_list) <= 100:
                out.append("  " + lines_list)
            else:
                items = lines_list.strip()[1:-1].split(", (")
                out.append("  [")
                cur = "    " + items[0]
                for it in items[1:]:
                    tok = ", (" + it
                    if len(cur) + len(tok) <= 96:
                        cur += tok
                    else:
                        out.append(cur + ",")
                        cur = "    (" + it
                out.append(cur)
                out.append("  ]")
            continue
        out.append(line)
    return "\n".join(out) + "\n"


def _render_moment_family(
    moments: list[tuple[int, str]],
    deg_target: int,
    rule: str,
    step_fn: str,
) -> tuple[list[str], list[str]]:
    defs_out: list[str] = []
    thms_out: list[str] = []

    def lean_frac(q: Fraction) -> str:
        if q.denominator == 1:
            return f"({q.numerator} : ℝ)"
        return f"({q.numerator} / {q.denominator} : ℝ)"

    for n_verts, name in moments:
        st = _wg_run(n_verts, deg_target, rule)
        keys = sorted(st.keys(), key=lambda s: (len(s), s))
        nm = {s: f"{name}_{i}" for i, s in enumerate(keys)}
        mu = {s: Fraction(0) for s in keys}
        mu[()] = Fraction(1)
        for s in keys:
            if st[s] is None:
                continue
            _, k, succ = st[s]
            for _, c, _ in succ:
                mu[c] += mu[s] / k
        for s in keys:
            es_str = "[" + ", ".join(f"({a}, {b})" for a, b in s) + "]"
            defs_out.append(
                f"/-- A partial graph on {n_verts} vertices. -/\n"
                f"def {nm[s]} : List (Fin {n_verts} × Fin {n_verts}) := {es_str}\n"
            )
        full = [s for s in keys if st[s] is None]
        rhs = " + ".join(f"{lean_frac(mu[s])} * gval E F {nm[s]}" for s in full if mu[s] != 0)
        active = [s for s in keys if st[s] is not None and mu[s] != 0]
        if len(active) <= 35:
            lines = [
                f"theorem {name}_moment : E (F ^ {n_verts}) = {rhs} := by",
                f"  rw [← gval_empty E F (N := {n_verts})]",
                f"  change gval E F {nm[()]} = _",
            ]
            lc = []
            for s in active:
                v0, k, succ = st[s]
                idx_s = nm[s].split("_")[-1]
                sl = "[" + ", ".join(
                    f"({t}, ![{', '.join(str(x) for x in p)}], {nm[c]})" for t, c, p in succ
                ) + "]"
                lines.append(f"  have h{idx_s} : (({k} : ℕ) : ℝ) * gval E F {nm[s]} = _ :=")
                lines.append(f"    {step_fn} hE hF (v₀ := {v0}) (succ := {sl}) (by decide +kernel)")
                lc.append(f"{lean_frac(mu[s] / k)} * h{idx_s}")
            lines.extend([
                "  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,",
                "    Nat.cast_ofNat, Nat.cast_one] at *",
                "  linear_combination " + " + ".join(lc),
            ])
            thms_out.append("\n".join(lines))
        else:
            chunk_size = 30
            chunk_names: list[str] = []
            for b_idx in range(0, len(active), chunk_size):
                block = active[b_idx : b_idx + chunk_size]
                cname = f"{name}_chunk_{b_idx // chunk_size}"
                chunk_names.append(cname)
                net: dict[tuple[tuple[int, int], ...], Fraction] = {s: Fraction(0) for s in keys}
                c_lines_body: list[str] = []
                lc_block: list[str] = []
                for s in block:
                    v0, k, succ = st[s]
                    w_s = mu[s] / k
                    net[s] += mu[s]
                    for _, c, _ in succ:
                        net[c] -= w_s
                    idx_s = nm[s].split("_")[-1]
                    sl = "[" + ", ".join(
                        f"({t}, ![{', '.join(str(x) for x in p)}], {nm[c]})" for t, c, p in succ
                    ) + "]"
                    c_lines_body.append(
                        f"  have h{idx_s} : (({k} : ℕ) : ℝ) * gval E F {nm[s]} = _ :="
                    )
                    c_lines_body.append(
                        f"    {step_fn} hE hF (v₀ := {v0}) (succ := {sl}) (by decide +kernel)"
                    )
                    lc_block.append(f"{lean_frac(w_s)} * h{idx_s}")
                pos_terms = [
                    f"{lean_frac(net[s])} * gval E F {nm[s]}" for s in keys if net[s] > 0
                ]
                neg_terms = [
                    f"{lean_frac(-net[s])} * gval E F {nm[s]}" for s in keys if net[s] < 0
                ]
                lhs_c = " + ".join(pos_terms) if pos_terms else "(0 : ℝ)"
                rhs_c = " + ".join(neg_terms) if neg_terms else "(0 : ℝ)"
                c_lines = [
                    f"private lemma {cname} : {lhs_c} = {rhs_c} := by",
                    *c_lines_body,
                    "  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,",
                    "    Nat.cast_ofNat, Nat.cast_one] at *",
                    "  linear_combination " + " + ".join(lc_block),
                ]
                thms_out.append("\n".join(c_lines))
            top_lines = [
                f"theorem {name}_moment : E (F ^ {n_verts}) = {rhs} := by",
                f"  rw [← gval_empty E F (N := {n_verts})]",
                f"  change gval E F {nm[()]} = _",
                *[f"  have hc{j} := {cn} hE hF" for j, cn in enumerate(chunk_names)],
                "  linear_combination " + " + ".join(f"hc{j}" for j in range(len(chunk_names))),
            ]
            thms_out.append("\n".join(top_lines))
    return defs_out, thms_out


def render_wick_graphs(spec: dict) -> str:
    rule = str(spec["rule"])
    m2 = [(int(n), str(nm)) for n, nm in spec["chaos2_moments"]]
    m4 = [(int(n), str(nm)) for n, nm in spec["chaos4_moments"]]
    defs2, thms2 = _render_moment_family(m2, 2, rule, "gval_step_cert2")
    defs4, thms4 = _render_moment_family(m4, 4, rule, "gval_step_cert4")

    raw = (
        "import Grothe.Chaos.Fourth.WickGraph\n\n"
        "/-!\n"
        "# Wick multigraph identities for quadratic (`Chaos2`) and quartic (`Chaos4`) chaoses\n\n"
        "Generated by `tools/gen_fourth_chaos.py` from `data/fourth-chaos/wick_graphs.json`;\n"
        "do not edit.\n"
        "-/\n\n"
        "namespace Grothe.Chaos.Fourth\n\n"
        "noncomputable section\n\n"
        + "\n".join(defs2)
        + "\n"
        + "\n".join(defs4)
        + "\nsection moments2\n\n"
        "attribute [local irreducible] gval\n\n"
        "variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}\n"
        "  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos2 F)\n"
        "include hE hF\n\n"
        + "\n\n".join(thms2)
        + "\n\nend moments2\n\n"
        "section moments4\n\n"
        "attribute [local irreducible] gval\n\n"
        "variable {ι : Type*} [Fintype ι] [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}\n"
        "  (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos4 F)\n"
        "include hE hF\n\n"
        + "\n\n".join(thms4)
        + "\n\nend moments4\n\nend\n\nend Grothe.Chaos.Fourth\n"
    )
    out = _wg_wrap(raw)
    ccc.check_line_widths("WickGraphData.lean", out)
    return out


def run(root: Path = ROOT, *, check: bool = False) -> int:
    data_dir = root / "data" / "fourth-chaos"
    fc_dir = root / "Grothe" / "Chaos" / "Fourth"
    slabs_dir = fc_dir / "Slabs"

    sha_errors = verify_sha256sums(data_dir)
    if sha_errors:
        for err in sha_errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1

    wg_cfg = json.loads((data_dir / "wick_graphs.json").read_text(encoding="utf-8"))
    ng_cfg = json.loads((data_dir / "near_gauss.json").read_text(encoding="utf-8"))
    slab_specs, shards, _ = _collect_slabs_and_pack(data_dir)

    expected_files: dict[Path, str] = {}
    for idx, leaves in enumerate(shards):
        expected_files[slabs_dir / f"Slab{idx:02d}.lean"] = render_sos_shard(idx, leaves)
    expected_files[fc_dir / "SOSSlabs.lean"] = render_sos_slabs(slab_specs, len(shards))
    expected_files[fc_dir / "NearGaussCheck.lean"] = render_near_gauss_check(ng_cfg)
    expected_files[fc_dir / "WickGraphData.lean"] = render_wick_graphs(wg_cfg)

    errors = ccc.write_or_check_files(
        root, expected_files, managed_dirs=(slabs_dir,), check=check
    )
    if errors:
        for err in errors:
            print(f"ERROR: {err}", file=sys.stderr)
        return 1
    if check:
        print(f"OK: all {len(expected_files)} generated FourthChaos Lean files and SHA256SUMS match.")
    else:
        print(
            f"Wrote {len(expected_files)} generated Lean files under Grothe/Chaos/Fourth/ "
            f"({len(shards)} Zero-Gram SOS shards)."
        )
    return 0


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if [a for a in args if a != "--check"]:
        print(f"usage: {sys.argv[0]} [--check]", file=sys.stderr)
        return 2
    return run(ROOT, check="--check" in args)


if __name__ == "__main__":
    raise SystemExit(main())
