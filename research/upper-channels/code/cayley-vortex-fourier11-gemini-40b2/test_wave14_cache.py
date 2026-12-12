#!/usr/bin/env python3
"""Regression tests for `run_wave14_joint_slp.py` overlap-table cache keying and cell emission.

Agent-ID: gemini-fc45
"""
from __future__ import annotations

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

import gen_upper_cell_data as gucd
import run_wave14_joint_slp as w14


def _stub_wt_base(val: int) -> dict:
    n_modes, n1, n2 = 64, 2, 2
    n_tot = n_modes * n1 * n2
    cre_flat = [val] + [0] * (n_tot - 1)
    cim_flat = [0] * n_tot
    qre_flat = [0] * n_tot
    qim_flat = [0] * n_tot
    return {
        "u1": [0, 768, 1536],
        "u2": [0, 768, 1536],
        "n_modes": n_modes,
        "m_center": 31,
        "a_max": 33,
        "cre": [cre_flat[m * 4 : (m + 1) * 4] for m in range(n_modes)],
        "cim": [cim_flat[m * 4 : (m + 1) * 4] for m in range(n_modes)],
        "cre_flat": cre_flat,
        "cim_flat": cim_flat,
        "qre_flat": qre_flat,
        "qim_flat": qim_flat,
    }


class Wave14CacheAndEmissionTests(unittest.TestCase):
    def test_same_directory_mutation_invalidates_cache_and_matches_fresh_run(self) -> None:
        edges = [0, 768, 1536]
        used_pyths = [(3, 4, 5, 3, 4, 5)]
        kc = 4
        s0 = np.zeros((4, 2, 2), dtype=np.int64)
        ph0 = np.zeros((7, 2, 2), dtype=np.int64)
        wt0 = _stub_wt_base(1)

        calls = {"cay": 0, "wt": 0}

        def stub_cay(e, s, pyths, k, workers):
            calls["cay"] += 1
            tag = int(np.sum(s)) + sum(e)
            return [[(0, [(1, (tag, tag + 1))])]]

        def stub_wt(wt_src, ph, workers):
            calls["wt"] += 1
            tag = int(np.sum(ph)) + int(wt_src.stem == "mut_wt") * 1000
            return [(tag, tag + 2)], [[(tag, tag + 2)]] * 4

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            reused = tmp / "reused"
            reused.mkdir()
            fresh_s = tmp / "fresh_s"
            fresh_s.mkdir()
            fresh_ph = tmp / "fresh_ph"
            fresh_ph.mkdir()
            fresh_wt = tmp / "fresh_wt"
            fresh_wt.mkdir()
            wt_src_0 = tmp / "base_wt.json"
            wt_src_1 = tmp / "mut_wt.json"

            # 1. Cold run populates cache
            c1, w1, ws1, hit1 = w14.load_or_compute_exact_tables(
                reused, edges, s0, wt_src_0, wt0, ph0, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertFalse(hit1)
            self.assertEqual(calls, {"cay": 1, "wt": 1})

            # 2. Identical inputs hit cache
            c2, w2, ws2, hit2 = w14.load_or_compute_exact_tables(
                reused, edges, s0, wt_src_0, wt0, ph0, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertTrue(hit2)
            self.assertEqual((c2, w2, ws2), (c1, w1, ws1))
            self.assertEqual(calls, {"cay": 1, "wt": 1})

            # 3. Mutate s_int in same out_dir -> must miss cache and match fresh run
            s_mut = s0.copy()
            s_mut[0, 0, 0] = 7
            c3, w3, ws3, hit3 = w14.load_or_compute_exact_tables(
                reused, edges, s_mut, wt_src_0, wt0, ph0, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertFalse(hit3)
            cf3, wf3, wsf3, _ = w14.load_or_compute_exact_tables(
                fresh_s, edges, s_mut, wt_src_0, wt0, ph0, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertEqual((c3, w3, ws3), (cf3, wf3, wsf3))
            self.assertNotEqual(c3, c1)

            # 4. Mutate ph_int in same out_dir -> must miss cache and match fresh run
            ph_mut = ph0.copy()
            ph_mut[0, 0, 0] = 11
            c4, w4, ws4, hit4 = w14.load_or_compute_exact_tables(
                reused, edges, s_mut, wt_src_0, wt0, ph_mut, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertFalse(hit4)
            cf4, wf4, wsf4, _ = w14.load_or_compute_exact_tables(
                fresh_ph, edges, s_mut, wt_src_0, wt0, ph_mut, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertEqual((c4, w4, ws4), (cf4, wf4, wsf4))
            self.assertNotEqual(w4, w3)

            # 5. Mutate SOS base in same out_dir -> must miss cache and match fresh run
            wt_mut = _stub_wt_base(99)
            c5, w5, ws5, hit5 = w14.load_or_compute_exact_tables(
                reused, edges, s_mut, wt_src_1, wt_mut, ph_mut, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertFalse(hit5)
            cf5, wf5, wsf5, _ = w14.load_or_compute_exact_tables(
                fresh_wt, edges, s_mut, wt_src_1, wt_mut, ph_mut, kc, used_pyths, 1, stub_cay, stub_wt
            )
            self.assertEqual((c5, w5, ws5), (cf5, wf5, wsf5))
            self.assertNotEqual(w5, w4)

    def test_build_evaluated_cell_specs_emits_overridden_wt_base(self) -> None:
        edges = [0, 768, 1536]
        s_int = np.zeros((4, 2, 2), dtype=np.int64)
        s_int[0, 0, 0] = 5
        ph_int = np.zeros((7, 2, 2), dtype=np.int64)
        ph_int[0, 0, 0] = 3
        wt_repo_base = _stub_wt_base(1)
        wt_override_base = _stub_wt_base(42)

        cay_spec = {"u": edges, "sine4_rle32": gucd.encode_rle32([0] * 16, chunk_tokens=15)}
        wt_spec = {
            "n_modes": 64,
            "m_center": 31,
            "a_max": 33,
            "u1": wt_repo_base["u1"],
            "u2": wt_repo_base["u2"],
            "base_sos_format": "delta2d_zigzag_varint_xz_b85_v1",
            "base_sos_b85": gucd.pack_base_sos_b85(
                (
                    wt_repo_base["cre_flat"],
                    wt_repo_base["cim_flat"],
                    wt_repo_base["qre_flat"],
                    wt_repo_base["qim_flat"],
                ),
                64,
                2,
                2,
            ),
            "phase15_rle32": gucd.encode_rle32([0] * 28, chunk_tokens=15),
        }

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            wt_repo_path = tmp / "wide_tiger.json"
            wt_override_path = tmp / "custom_wt.lean"
            new_cay, new_wt = w14.build_evaluated_cell_specs(
                cay_spec=cay_spec,
                edges=edges,
                s_int=s_int,
                wt_spec=wt_spec,
                wt_base=wt_override_base,
                wt_src=wt_override_path,
                wt_json_path=wt_repo_path,
                ph_int=ph_int,
            )
            self.assertNotEqual(new_cay["sine4_rle32"], cay_spec["sine4_rle32"])
            cre, cim, qre, qim = gucd.unpack_base_sos_b85(new_wt["base_sos_b85"], 64, 2, 2)
            self.assertEqual(cre[0], 42)
            self.assertEqual(cre, wt_override_base["cre_flat"])
            self.assertEqual(cim, wt_override_base["cim_flat"])
            self.assertEqual(qre, wt_override_base["qre_flat"])
            self.assertEqual(qim, wt_override_base["qim_flat"])


if __name__ == "__main__":
    unittest.main()
