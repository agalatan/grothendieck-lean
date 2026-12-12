#!/usr/bin/env python3
"""Regression tests for SHA-256 content-keyed overlap interval caching in `pr1277_emit_joint_cert.py`.

Verifies that re-running the emitter in the same working directory after modifying `CayleyTCellData.lean`,
`WideTigerData.lean`, `pyth_final`, or `gen_upper_bivar.py` (or encountering a legacy unkeyed cache file)
invalidates the stale cache and matches a cold directory recomputation bit-for-bit.

Agent-ID: gemini-fc45
"""
from __future__ import annotations

import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest

import numpy as np

CODE_DIR = Path(__file__).resolve().parent
REPO_ROOT = CODE_DIR.parents[3]
sys.path.insert(0, str(REPO_ROOT / "tools"))
sys.path.insert(0, str(CODE_DIR))

import gen_upper_bivar as gub  # noqa: E402
import gen_upper_cell_data as gucd  # noqa: E402
import pr1277_emit_joint_cert as emit  # noqa: E402


def _fake_cay_compute(pyth: tuple[int, ...], cay_path: Path, k_max: int = 250) -> list[tuple[int, list[tuple[int, tuple[int, int]]]]]:
    digest = int.from_bytes(hashlib.sha256(cay_path.read_bytes()).digest()[:8], "big")
    base = sum(pyth) + k_max + (digest % 1000003)
    return [(0, [(0, (base, base + 1)), (1, (base + 2, base + 3))])]


def _fake_wide_compute(wt_path: Path) -> list[tuple[int, int]]:
    digest = int.from_bytes(hashlib.sha256(wt_path.read_bytes()).digest()[:8], "big")
    base = digest % 1000003
    return [(base, base + 5), (base + 10, base + 15)]


def _write_tiny_wide_tiger_lean(path: Path, c0_val: int) -> None:
    """Write a valid 2x2 dyadic 82-mode phase-corrected `WideTigerData.lean` (`64` base modes + `7` phase blocks)."""
    n_modes = 64
    n_cells = 4
    vals_cre = [c0_val] + [0] * (n_modes * n_cells - 1)
    vals_cim = [0] * (n_modes * n_cells)
    vals_qre = [(1 << 32) - abs(c0_val)] + [1 << 32] * 3 + [0] * ((n_modes - 1) * n_cells)
    vals_qim = [0] * (n_modes * n_cells)
    spec = {
        "n_modes": n_modes,
        "m_center": 31,
        "a_max": 33,
        "u1": [0, 768, 1536],
        "u2": [0, 768, 1536],
        "base_sos_format": "delta2d_zigzag_varint_xz_b85_v1",
        "base_sos_b85": gucd.pack_base_sos_b85([vals_cre, vals_cim, vals_qre, vals_qim], n_modes, 2, 2),
        "phase15_rle32": gucd.encode_rle32([0] * (7 * n_cells), chunk_tokens=15),
    }
    path.write_text(gucd.render_wide_tiger_lean(spec), encoding="utf-8")


def _write_tiny_cayley_lean(path: Path, s00: int) -> None:
    """Write a valid 2x2 dyadic 4-sine `CayleyTCellData.lean` (`4 x 2 x 2` entries) with `s₁[0, 0] = s00`."""
    # Mixed 2D first differences for block 0 = [[s00, 0], [0, 0]] are [[s00, -s00], [-s00, s00]]
    deltas = [s00, -s00, -s00, s00] + [0] * 12
    spec = {
        "u": [0, 768, 1536],
        "sine4_rle32": gucd.encode_rle32(deltas, chunk_tokens=15),
    }
    path.write_text(gucd.render_cayley_tcell_lean(spec), encoding="utf-8")


class TestPr1277EmitCache(unittest.TestCase):
    def test_same_dir_mutation_matches_cold_recompute(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            same_dir = tmp / "campaign"
            same_dir.mkdir()
            cay_path = tmp / "CayleyTCellData.lean"
            wt_path = tmp / "WideTigerData.lean"
            gen_path = tmp / "gen_upper_bivar_mock.py"

            cay_path.write_text("cayley-v1", encoding="utf-8")
            wt_path.write_text("wide-v1", encoding="utf-8")
            gen_path.write_text("gen-v1", encoding="utf-8")
            pyth1 = (3, 4, 5, 5, 12, 13)

            # 1. Initial cold run in `same_dir`
            c1, w1, ch1, wh1 = emit.load_or_compute_overlap_tables(
                same_dir, pyth1, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch1)
            self.assertFalse(wh1)

            # 2. Identical inputs in `same_dir` -> warm cache hit on both tables
            c2, w2, ch2, wh2 = emit.load_or_compute_overlap_tables(
                same_dir, pyth1, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertTrue(ch2)
            self.assertTrue(wh2)
            self.assertEqual(c1, c2)
            self.assertEqual(w1, w2)

            # 3. Mutate `CayleyTCellData.lean` in `same_dir` and compare warm vs fresh cold directory
            cay_path.write_text("cayley-v2-resumed", encoding="utf-8")
            c3_warm, w3_warm, ch3, wh3 = emit.load_or_compute_overlap_tables(
                same_dir, pyth1, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch3)
            self.assertTrue(wh3)
            cold_a = tmp / "cold_a"
            cold_a.mkdir()
            c3_cold, w3_cold, _, _ = emit.load_or_compute_overlap_tables(
                cold_a, pyth1, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertEqual(c3_warm, c3_cold)
            self.assertEqual(w3_warm, w3_cold)
            self.assertNotEqual(c3_warm, c1)

            # 4. Mutate `pyth_final` smoothing tuple in `same_dir` and compare warm vs fresh cold directory
            pyth2 = (8, 15, 17, 5, 12, 13)
            c4_warm, w4_warm, ch4, wh4 = emit.load_or_compute_overlap_tables(
                same_dir, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch4)
            self.assertTrue(wh4)
            cold_b = tmp / "cold_b"
            cold_b.mkdir()
            c4_cold, w4_cold, _, _ = emit.load_or_compute_overlap_tables(
                cold_b, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertEqual(c4_warm, c4_cold)
            self.assertEqual(w4_warm, w4_cold)
            self.assertNotEqual(c4_warm, c3_warm)

            # 5. Mutate `WideTigerData.lean` in `same_dir` and compare warm vs fresh cold directory
            wt_path.write_text("wide-v2-resumed", encoding="utf-8")
            c5_warm, w5_warm, ch5, wh5 = emit.load_or_compute_overlap_tables(
                same_dir, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertTrue(ch5)
            self.assertFalse(wh5)
            cold_c = tmp / "cold_c"
            cold_c.mkdir()
            c5_cold, w5_cold, _, _ = emit.load_or_compute_overlap_tables(
                cold_c, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertEqual(c5_warm, c5_cold)
            self.assertEqual(w5_warm, w5_cold)
            self.assertNotEqual(w5_warm, w1)

            # 6. Mutate generator file bytes in `same_dir` -> invalidates both caches
            gen_path.write_text("gen-v2", encoding="utf-8")
            _, _, ch6, wh6 = emit.load_or_compute_overlap_tables(
                same_dir, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch6)
            self.assertFalse(wh6)

            # 7. Legacy unkeyed bare-list JSON in `same_dir` is rejected and overwritten
            (same_dir / "cay_iv_1277.json").write_text(json.dumps([[0, [[0, [999, 999]]]]]), encoding="utf-8")
            (same_dir / "wide_iv_1277.json").write_text(json.dumps([[888, 888]]), encoding="utf-8")
            c7, w7, ch7, wh7 = emit.load_or_compute_overlap_tables(
                same_dir, pyth2, cay_path, wt_path,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch7)
            self.assertFalse(wh7)
            self.assertEqual(c7, c5_cold)
            self.assertEqual(w7, w5_cold)

            # 8. Changing `k_max` (e.g. `250 -> 340`) invalidates only the Cayley cache and passes `k_max=340`
            c8, w8, ch8, wh8 = emit.load_or_compute_overlap_tables(
                same_dir, pyth2, cay_path, wt_path, k_max=340,
                gen_path=gen_path, compute_cay_fn=_fake_cay_compute, compute_wide_fn=_fake_wide_compute,
            )
            self.assertFalse(ch8)
            self.assertTrue(wh8)
            self.assertNotEqual(c8, c7)
            self.assertEqual(w8, w7)

    def test_real_generators_warm_vs_cold_in_same_dir(self) -> None:
        """End-to-end check with real 1024-bit `gub._compute_cayley_smoothed_rows` and `gub._compute_wide_tig_mu`
        on mutated `2x2` `CayleyTCellData.lean`, `pyth_final`, and `WideTigerData.lean` in the same directory."""
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            same_dir = tmp / "real_campaign"
            cold_dir = tmp / "real_cold"
            same_dir.mkdir()
            cold_dir.mkdir()
            cay_path = tmp / "CayleyTCellData.lean"
            wt_path = tmp / "WideTigerData.lean"
            pyth1 = (396516, 123437, 415285, 245157, 120124, 273005)
            pyth2 = (756711, 234080, 792089, 65780, 32451, 73349)

            _write_tiny_cayley_lean(cay_path, 1 << 16)
            _write_tiny_wide_tiger_lean(wt_path, 1 << 29)
            c_v1, w_v1, ch_v1, wh_v1 = emit.load_or_compute_overlap_tables(same_dir, pyth1, cay_path, wt_path)
            self.assertFalse(ch_v1)
            self.assertFalse(wh_v1)

            # Mutate Cayley weight, smoothing tuple, and WideTiger RLE32 coefficient in place and rerun in `same_dir`
            _write_tiny_cayley_lean(cay_path, 1 << 17)
            _write_tiny_wide_tiger_lean(wt_path, 1 << 30)
            c_v2_warm, w_v2_warm, ch_v2, wh_v2 = emit.load_or_compute_overlap_tables(same_dir, pyth2, cay_path, wt_path)
            self.assertFalse(ch_v2)
            self.assertFalse(wh_v2)

            c_v2_cold, w_v2_cold, _, _ = emit.load_or_compute_overlap_tables(cold_dir, pyth2, cay_path, wt_path)
            self.assertEqual(c_v2_warm, c_v2_cold)
            self.assertEqual(w_v2_warm, w_v2_cold)
            self.assertNotEqual(c_v2_warm, c_v1)
            self.assertNotEqual(w_v2_warm, w_v1)


if __name__ == "__main__":
    unittest.main()
