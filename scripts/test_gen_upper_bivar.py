#!/usr/bin/env python3
"""Unit and regression tests for tools/gen_upper_bivar.py.

Agent-ID: gemini-40b2
"""
from __future__ import annotations

import contextlib
import io
import json
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import gen_upper_bivar as gen  # noqa: E402
import gen_upper_cell_data as cell_gen  # noqa: E402


def _make_synthetic_cert(kind: str = "phase") -> dict:
    """Minimal multi-shard certificate (4 Simpson chunks -> 2 Part*.lean shards)."""
    return {
        "p_scale": 10**15,
        "w_scale": 10**15,
        "hb_scale": 10**15,
        "d_pow": 30,
        "hb_num": 300_000_000_000_000,
        "exact_D30": 700_000_000_000_000_000_000_000_000_000,
        "w_ints": [10**15, 0, 0, 0, 0, 0, 0],
        "certified_new": [
            {
                "kind": kind,
                "last_index": 10,
                "rho": "2",
                "reg_r": "2",
                "budget": "10",
                "energy_floor": "0",
                "tail_cap": "1",
                "p_ints": [0],
                "reg_k": 2,
                "reg_steps": [1, 1, 1, 1],
                "mean_k": 6,
                "mean_arcs": [{"j_cert": "1/4", "steps": [1] * 64}],
            }
        ],
    }


def _run_gen(cert_path: Path, out_dir: Path, check: bool = False) -> tuple[int, str, str]:
    stdout = io.StringIO()
    stderr = io.StringIO()
    argv = ["--root", str(ROOT), "--cert", str(cert_path), "--out-dir", str(out_dir)]
    if check:
        argv.append("--check")
    with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
        rc = gen.main(argv)
    return rc, stdout.getvalue(), stderr.getvalue()


class TestGenUpperBivar(unittest.TestCase):
    def test_unrelated_handwritten_files_ignored_by_check_and_regeneration(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cert_path = tmp / "cert.json"
            out_dir = tmp / "out"
            cert_path.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")

            rc, _, err = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc, 0, msg=err)
            self.assertTrue((out_dir / "ContourChecks" / "Channel0" / "Part0.lean").is_file())

            handwritten = {
                out_dir / "Handwritten.lean": "-- handwritten top-level helper\n",
                out_dir / "SubArc.lean": "-- handwritten sub-arc kernel\n",
                out_dir / "ContourChecks" / "ReviewNotes.lean": "-- handwritten review notes\n",
                out_dir / "ContourChecks" / "Channel0" / "Notes.lean": "-- handwritten shard notes\n",
            }
            for path, text in handwritten.items():
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text, encoding="utf-8")

            rc_chk, _, err_chk = _run_gen(cert_path, out_dir, check=True)
            self.assertEqual(rc_chk, 0, msg=err_chk)

            rc_regen, _, err_regen = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc_regen, 0, msg=err_regen)

            for path, text in handwritten.items():
                self.assertTrue(path.is_file(), f"handwritten file removed: {path}")
                self.assertEqual(path.read_text(encoding="utf-8"), text)

    def test_obsolete_owned_generated_files_flagged_and_removed_cleanly(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cert_path = tmp / "cert.json"
            out_dir = tmp / "out"
            cert_path.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")

            rc, _, err = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc, 0, msg=err)

            owned_stub = f"/-!\n{gen.GENERATED_MARKER}\n-/\n"
            obsolete = [
                out_dir / "ContourChecks" / "Channel0" / "Part99.lean",
                out_dir / "ContourChecks" / "Channel9" / "Part0.lean",
                out_dir / "ContourChecks" / "Channel9.lean",
                out_dir / "SmoothedTable2.lean",
            ]
            for path in obsolete:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(owned_stub, encoding="utf-8")

            rc_chk, _, err_chk = _run_gen(cert_path, out_dir, check=True)
            self.assertEqual(rc_chk, 1)
            for path in obsolete:
                self.assertIn(f"unexpected {path.resolve()}", err_chk)

            rc_regen, _, err_regen = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc_regen, 0, msg=err_regen)

            for path in obsolete:
                self.assertFalse(path.exists(), f"obsolete generated file still present: {path}")
            self.assertFalse((out_dir / "ContourChecks" / "Channel9").exists())

            rc_chk2, _, err_chk2 = _run_gen(cert_path, out_dir, check=True)
            self.assertEqual(rc_chk2, 0, msg=err_chk2)

    def test_ownership_and_symlink_safety(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cert_path = tmp / "cert.json"
            out_dir = tmp / "out"
            cert_path.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")

            rc, _, err = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc, 0, msg=err)

            # 1. Unowned handwritten files at generator-named stale paths must never be unlinked.
            for rel in (
                Path("ContourChecks/Channel9.lean"),
                Path("ContourChecks/Channel0/Part99.lean"),
                Path("SmoothedTable2.lean"),
            ):
                target = out_dir / rel
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text("-- handwritten module without generator marker\n", encoding="utf-8")
                try:
                    for check_flag in (True, False):
                        rc_bad, _, err_bad = _run_gen(cert_path, out_dir, check=check_flag)
                        self.assertEqual(rc_bad, 1)
                        self.assertIn("refusing to remove unowned or symlink entry", err_bad)
                        self.assertTrue(target.is_file())
                finally:
                    target.unlink()

            # 2. Symlink at stale shard name pointing to an external file (even carrying GENERATED_MARKER!)
            # must be refused without unlinking either the symlink or external.lean.
            external = tmp / "external.lean"
            external_content = f"/-!\n{gen.GENERATED_MARKER}\nexternal payload\n-/\n"
            external.write_text(external_content, encoding="utf-8")
            sym_stale = out_dir / "ContourChecks" / "Channel0" / "Part98.lean"
            sym_stale.symlink_to(external)
            try:
                for check_flag in (True, False):
                    rc_sym, _, err_sym = _run_gen(cert_path, out_dir, check=check_flag)
                    self.assertEqual(rc_sym, 1)
                    self.assertIn("refusing to remove unowned or symlink entry", err_sym)
                    self.assertTrue(sym_stale.is_symlink())
                    self.assertTrue(external.is_file())
                    self.assertEqual(external.read_text(encoding="utf-8"), external_content)
            finally:
                sym_stale.unlink()

            # 3. Unowned file or symlink at an expected output path must not be overwritten.
            ch0 = out_dir / "ContourChecks" / "Channel0.lean"
            orig_ch0 = ch0.read_text(encoding="utf-8")
            ch0.write_text("-- user handwritten file at Channel0.lean\n", encoding="utf-8")
            try:
                for check_flag in (True, False):
                    rc_ov, _, err_ov = _run_gen(cert_path, out_dir, check=check_flag)
                    self.assertEqual(rc_ov, 1)
                    self.assertIn("refusing to overwrite unowned or symlink path", err_ov)
                    self.assertEqual(
                        ch0.read_text(encoding="utf-8"),
                        "-- user handwritten file at Channel0.lean\n",
                    )
            finally:
                ch0.write_text(orig_ch0, encoding="utf-8")

            part0 = out_dir / "ContourChecks" / "Channel0" / "Part0.lean"
            orig_part0 = part0.read_text(encoding="utf-8")
            part0.unlink()
            part0.symlink_to(external)
            try:
                for check_flag in (True, False):
                    rc_psym, _, err_psym = _run_gen(cert_path, out_dir, check=check_flag)
                    self.assertEqual(rc_psym, 1)
                    self.assertIn("refusing to overwrite unowned or symlink path", err_psym)
                    self.assertTrue(part0.is_symlink())
                    self.assertEqual(external.read_text(encoding="utf-8"), external_content)
            finally:
                part0.unlink()
                part0.write_text(orig_part0, encoding="utf-8")

            # 4. Symlinked Channel9 directory must be refused without touching external directory files.
            ext_dir = tmp / "ext_ch9"
            ext_dir.mkdir()
            ext_part = ext_dir / "Part0.lean"
            ext_part.write_text(external_content, encoding="utf-8")
            sym_dir = out_dir / "ContourChecks" / "Channel9"
            sym_dir.symlink_to(ext_dir)
            try:
                for check_flag in (True, False):
                    rc_dsym, _, err_dsym = _run_gen(cert_path, out_dir, check=check_flag)
                    self.assertEqual(rc_dsym, 1)
                    self.assertIn("refusing to remove unowned or symlink entry", err_dsym)
                    self.assertTrue(sym_dir.is_symlink())
                    self.assertTrue(ext_part.is_file())
            finally:
                sym_dir.unlink()

    def test_legacy_haag_alias(self) -> None:
        self.assertEqual(gen._normalize_channel_kind("haag"), "phase")
        for kind in ("tcell", "tcell_cayley", "tig", "tig_wide32", "phase"):
            self.assertEqual(gen._normalize_channel_kind(kind), kind)
        with self.assertRaises(AssertionError):
            gen._normalize_channel_kind("unknown")

        cert_haag = _make_synthetic_cert("haag")
        cert_phase = _make_synthetic_cert("phase")
        ch_haag = cert_haag["certified_new"][0]
        ch_phase = cert_phase["certified_new"][0]
        arcs = gen._extract_mean_arcs(ch_haag)
        self.assertEqual(
            gen._eval_arc_checkpoints(ch_haag, cert_haag["p_scale"], arcs),
            gen._eval_arc_checkpoints(ch_phase, cert_phase["p_scale"], arcs),
        )

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            haag_path = tmp / "cert_haag.json"
            phase_path = tmp / "cert_phase.json"
            out_haag = tmp / "out_haag"
            out_phase = tmp / "out_phase"
            haag_path.write_text(json.dumps(cert_haag), encoding="utf-8")
            phase_path.write_text(json.dumps(cert_phase), encoding="utf-8")

            rc1, _, err1 = _run_gen(haag_path, out_haag, check=False)
            rc2, _, err2 = _run_gen(phase_path, out_phase, check=False)
            self.assertEqual(rc1, 0, msg=err1)
            self.assertEqual(rc2, 0, msg=err2)

            rc_chk, _, err_chk = _run_gen(haag_path, out_haag, check=True)
            self.assertEqual(rc_chk, 0, msg=err_chk)

            haag_rels = sorted(p.relative_to(out_haag) for p in out_haag.rglob("*.lean"))
            phase_rels = sorted(p.relative_to(out_phase) for p in out_phase.rglob("*.lean"))
            self.assertEqual(haag_rels, phase_rels)
            for rel in haag_rels:
                self.assertEqual(
                    (out_haag / rel).read_text(encoding="utf-8"),
                    (out_phase / rel).read_text(encoding="utf-8"),
                )

    def test_full_legacy_certificate(self) -> None:
        # Unmodified certificate from 11826b338, before "haag" was named "phase".
        cert = ROOT / "scripts/fixtures/upper-bivar/legacy-certificate.json"
        with tempfile.TemporaryDirectory() as td:
            out_dir = Path(td) / "generated"
            rc, _, err = _run_gen(cert, out_dir)
            self.assertEqual(rc, 0, err)
            self.assertEqual(len(list(out_dir.rglob("*.lean"))), 76)
            phase_check = (out_dir / "ContourChecks/Channel3.lean").read_text(encoding="utf-8")
            self.assertIn("meanQ1PhaseArcsOK newP3", phase_check)
            rc, _, err = _run_gen(cert, out_dir, check=True)
            self.assertEqual(rc, 0, err)

    def test_tig_wide32_channel_and_overlap_generation(self) -> None:
        """Verify `tig_wide32` 82-mode `tigMuWideCheck78` WideTigerOverlap.lean emission and stale cleanup."""
        enc = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]

        def rle_zeros(count: int) -> str:
            u_val = 34359738368 + (count - 1)
            return "".join(enc[(u_val >> (6 * b)) & 63] for b in range(6))

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            wt32_lean = tmp / "WideTigerData.lean"
            # 64 base modes (mCenter=31, aMax=33) + 7 phase blocks on 2x2 grid [0, 768, 1536]
            wt32_lean.write_text(
                "\n".join(
                    [
                        "def wideTigNModes : Nat := 64",
                        "def wideTigMCenter : Nat := 31",
                        "def wideTigAMax : Nat := 33",
                        "def wideTigU1 : Array Nat := #[0, 768, 1536]",
                        "def wideTigU2 : Array Nat := #[0, 768, 1536]",
                        'def wideTigCreStrs : List String := [\n  "' + rle_zeros(256) + '"\n]',
                        'def wideTigCimStrs : List String := [\n  "' + rle_zeros(256) + '"\n]',
                        'def wideTigPhaseDeltaStrings : List String := [\n  "' + rle_zeros(28) + '"\n]',
                        "def wideTigPhase15Arr : Array (Array Int) :=",
                        "  decodeCumsumBlocks 7 2 2 wideTigPhaseDeltaStrings",
                    ]
                )
                + "\n",
                encoding="utf-8",
            )
            cert = _make_synthetic_cert("tig_wide32")
            cert["certified_new"][0]["last_index"] = 250
            cert_path = tmp / "cert_tw32.json"
            out_dir = tmp / "out_tw32"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")

            stdout, stderr = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--widetig-data",
                        str(wt32_lean),
                        "--out-dir",
                        str(out_dir),
                    ]
                )
            self.assertEqual(rc, 0, msg=stderr.getvalue())
            ov_txt = (out_dir / "WideTigerOverlap.lean").read_text(encoding="utf-8")
            self.assertIn("tigMuWideCheck78", ov_txt)
            self.assertIn("tigMuWideShards4_sound", ov_txt)
            for s_idx in range(4):
                self.assertTrue((out_dir / "WideTigerShards" / f"Part{s_idx}.lean").is_file())
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertIn("wideCellFn78", bound_txt)
            self.assertIn("tig_bivarKernel_eq_wide78", bound_txt)
            self.assertIn("mem_muTigWideOf78 wide_tig_mu_ok", bound_txt)

            with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(stderr):
                rc_chk0 = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--widetig-data",
                        str(wt32_lean),
                        "--out-dir",
                        str(out_dir),
                        "--check",
                    ]
                )
            self.assertEqual(rc_chk0, 0, msg=stderr.getvalue())

            # Switching back to a `phase`-only certificate must flag and remove stale WideTigerOverlap.lean + shards
            cert_ph = tmp / "cert_ph.json"
            cert_ph.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")
            rc_chk, _, err_chk = _run_gen(cert_ph, out_dir, check=True)
            self.assertEqual(rc_chk, 1)
            self.assertIn("WideTigerOverlap.lean", err_chk)
            self.assertIn("WideTigerShards/Part0.lean", err_chk)
            rc_clean, _, err_clean = _run_gen(cert_ph, out_dir, check=False)
            self.assertEqual(rc_clean, 0, msg=err_clean)
            self.assertFalse((out_dir / "WideTigerOverlap.lean").exists())
            self.assertFalse((out_dir / "WideTigerShards").exists())

    def test_tcell_cayley_channel_and_table_generation(self) -> None:
        """Verify `tcell_cayley` CayleySmoothedTable(.lean / 2.lean) generation and stale cleanup."""
        enc = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]

        def rle_zeros(count: int) -> str:
            u_val = 34359738368 + (count - 1)
            return "".join(enc[(u_val >> (6 * b)) & 63] for b in range(6))

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cay_lean = tmp / "CayleyTCellData.lean"
            cay_lean.write_text(
                "\n".join(
                    [
                        "def cayleyTCellU : Array Nat := #[0, 768, 1536]",
                        'def cayleySine4DeltaStrings : List String := [\n  "' + rle_zeros(16) + '"\n]',
                        "def cayleySine4Arr : Array (Array Int) :=",
                        "  decodeCumsumBlocks 4 2 2 cayleySine4DeltaStrings",
                    ]
                )
                + "\n",
                encoding="utf-8",
            )
            cert = _make_synthetic_cert("tcell_cayley")
            ch0 = cert["certified_new"][0]
            ch0["last_index"] = 250
            ch0["q_ints"] = [0]
            ch0["cell_params"] = [3, 4, 5, 3, 4, 5]
            ch1 = dict(ch0)
            ch1["cell_params"] = [13736459, 4282500, 14388541, 15924976, 7243593, 17494985]
            cert["certified_new"].append(ch1)
            cert["w_ints"].append(0)

            cert_path = tmp / "cert_cay.json"
            out_dir = tmp / "out_cay"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")

            stdout, stderr = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--cayley-data",
                        str(cay_lean),
                        "--out-dir",
                        str(out_dir),
                    ]
                )
            self.assertEqual(rc, 0, msg=stderr.getvalue())
            self.assertTrue((out_dir / "CayleySmoothedTable.lean").is_file())
            self.assertTrue((out_dir / "CayleySmoothedTable2.lean").is_file())
            t1_txt = (out_dir / "CayleySmoothedTable.lean").read_text(encoding="utf-8")
            t2_txt = (out_dir / "CayleySmoothedTable2.lean").read_text(encoding="utf-8")
            self.assertIn("theorem cayley_tcell_rows_ok", t1_txt)
            self.assertIn("cayleySine4SmoothedRowsCheckK 250", t1_txt)
            self.assertIn("theorem cayley_tcell_rows2_ok", t2_txt)
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertIn("cayleySine4CellFn", bound_txt)
            self.assertIn("mem_bivarT_cayleySine4SmoothedK", bound_txt)

            # Switching back to `phase` must flag and remove both stale CayleySmoothedTable*.lean files
            cert_ph = tmp / "cert_ph2.json"
            cert_ph.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")
            rc_chk, _, err_chk = _run_gen(cert_ph, out_dir, check=True)
            self.assertEqual(rc_chk, 1)
            self.assertIn("CayleySmoothedTable.lean", err_chk)
            self.assertIn("CayleySmoothedTable2.lean", err_chk)
            rc_clean, _, err_clean = _run_gen(cert_ph, out_dir, check=False)
            self.assertEqual(rc_clean, 0, msg=err_clean)
            self.assertFalse((out_dir / "CayleySmoothedTable.lean").exists())
            self.assertFalse((out_dir / "CayleySmoothedTable2.lean").exists())
            self.assertFalse((out_dir / "CayleyShards").exists())

    def test_tcell_cayley_extended_kcut_above_250(self) -> None:
        """Verify 1280-bit `cayleySine4SmoothedRowsCheckK` and `mem_bivarT_cayleySine4SmoothedK` for `K_cut > 250`."""
        enc = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]

        def rle_zeros(count: int) -> str:
            u_val = 34359738368 + (count - 1)
            return "".join(enc[(u_val >> (6 * b)) & 63] for b in range(6))

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cay_lean = tmp / "CayleyTCellData.lean"
            cay_lean.write_text(
                "\n".join(
                    [
                        "def cayleyTCellU : Array Nat := #[0, 768, 1536]",
                        'def cayleySine4DeltaStrings : List String := [\n  "' + rle_zeros(16) + '"\n]',
                        "def cayleySine4Arr : Array (Array Int) :=",
                        "  decodeCumsumBlocks 4 2 2 cayleySine4DeltaStrings",
                    ]
                )
                + "\n",
                encoding="utf-8",
            )
            cert = _make_synthetic_cert("tcell_cayley")
            ch0 = cert["certified_new"][0]
            ch0["last_index"] = 250
            ch0["q_ints"] = [0]
            ch0["cell_params"] = [3, 4, 5, 3, 4, 5]
            ch1 = dict(ch0)
            ch1["last_index"] = 260
            cert["certified_new"].append(ch1)
            cert["w_ints"].append(0)

            cert_path = tmp / "cert_cay_k260.json"
            out_dir = tmp / "out_cay_k260"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")

            stdout, stderr = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--cayley-data",
                        str(cay_lean),
                        "--out-dir",
                        str(out_dir),
                    ]
                )
            self.assertEqual(rc, 0, msg=stderr.getvalue())
            tbl_txt = (out_dir / "CayleySmoothedTable.lean").read_text(encoding="utf-8")
            self.assertIn("cayleySine4SmoothedRowsCheckK 260", tbl_txt)
            self.assertIn("cayleySine4SmoothedShards4_sound", tbl_txt)
            rows_data_txt = (out_dir / "CayleyShards" / "RowsData.lean").read_text(
                encoding="utf-8"
            )
            self.assertIn("decodeSmoothedRowsK 260 cayleyRowsStrs", rows_data_txt)
            for s_idx in range(4):
                self.assertTrue(
                    (out_dir / "CayleyShards" / f"Table0Part{s_idx}.lean").is_file()
                )
            rows_ref = gen._compute_cayley_smoothed_rows(
                (3, 4, 5, 3, 4, 5), cay_lean, k_max=260
            )
            enc_lines = gen._encode_smoothed_rows_b64(rows_ref, 260)
            self.assertEqual(gen._decode_smoothed_rows_b64(enc_lines, 260), rows_ref)
            head_txt = (out_dir / "Head.lean").read_text(encoding="utf-8")
            self.assertIn("bivarT 251 cayleyTCellRows (newP0.map ofRatI) (newQ0.map ofRatI) 521 173", head_txt)
            self.assertIn("bivarT 261 cayleyTCellRows (newP1.map ofRatI) (newQ1.map ofRatI) 521 173", head_txt)
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertIn("mem_bivarT_cayleySine4SmoothedK", bound_txt)
            self.assertIn("(memB_ofListQ newP1 261)", bound_txt)

    def test_sine4_cayley_and_phase78_widetiger_generation(self) -> None:
        """Verify `cayleySine4Arr` and `wideTigPhase15Arr` RLE32 cumsum decoding and Lean emission."""
        enc = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]

        def rle_zeros(count: int) -> str:
            u_val = 34359738368 + (count - 1)
            return "".join(enc[(u_val >> (6 * b)) & 63] for b in range(6))

        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            # 2x2 dyadic grid [0, 768, 1536]: 4 cells
            # Cayley sine4: 4 * 4 = 16 zeros
            cay_lean = tmp / "CayleyTCellData.lean"
            cay_lean.write_text(
                "\n".join(
                    [
                        "def cayleyTCellU : Array Nat := #[0, 768, 1536]",
                        'def cayleySine4DeltaStrings : List String := [\n  "' + rle_zeros(16) + '"\n]',
                        "def cayleySine4Arr : Array (Array Int) :=",
                        "  decodeCumsumBlocks 4 2 2 cayleySine4DeltaStrings",
                    ]
                )
                + "\n",
                encoding="utf-8",
            )
            # WideTiger 64-mode base (64 * 4 = 256 zeros) + phase15 (7 * 4 = 28 zeros)
            wt_lean = tmp / "WideTigerData.lean"
            wt_lean.write_text(
                "\n".join(
                    [
                        "def wideTigNModes : Nat := 64",
                        "def wideTigMCenter : Nat := 31",
                        "def wideTigAMax : Nat := 33",
                        "def wideTigU1 : Array Nat := #[0, 768, 1536]",
                        "def wideTigU2 : Array Nat := #[0, 768, 1536]",
                        'def wideTigCreStrs : List String := [\n  "' + rle_zeros(256) + '"\n]',
                        'def wideTigCimStrs : List String := [\n  "' + rle_zeros(256) + '"\n]',
                        'def wideTigPhaseDeltaStrings : List String := [\n  "' + rle_zeros(28) + '"\n]',
                        "def wideTigPhase15Arr : Array (Array Int) :=",
                        "  decodeCumsumBlocks 7 2 2 wideTigPhaseDeltaStrings",
                    ]
                )
                + "\n",
                encoding="utf-8",
            )

            cert = _make_synthetic_cert("tcell_cayley")
            ch0 = cert["certified_new"][0]
            ch0["last_index"] = 255
            ch0["q_ints"] = [0]
            ch0["cell_params"] = [3, 4, 5, 3, 4, 5]
            ch1 = dict(_make_synthetic_cert("tig_wide32")["certified_new"][0])
            ch1["last_index"] = 250
            cert["certified_new"].append(ch1)
            cert["w_ints"].append(0)

            cert_path = tmp / "cert_sine4_ph78.json"
            out_dir = tmp / "out_sine4_ph78"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")

            stdout, stderr = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--cayley-data",
                        str(cay_lean),
                        "--widetig-data",
                        str(wt_lean),
                        "--out-dir",
                        str(out_dir),
                    ]
                )
            self.assertEqual(rc, 0, msg=stderr.getvalue())
            tbl_txt = (out_dir / "CayleySmoothedTable.lean").read_text(encoding="utf-8")
            self.assertIn("cayleySine4SmoothedRowsCheckK 255 cayleyTCellU cayleySine4Arr", tbl_txt)
            ov_txt = (out_dir / "WideTigerOverlap.lean").read_text(encoding="utf-8")
            self.assertIn("tigMuWideCheck78 wideTigU1 wideTigU2 wideTigCreArr wideTigCimArr", ov_txt)
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertIn("cayleySine4CellFn cayleyTCellU cayleyTCellLut cayleySine4Arr", bound_txt)
            self.assertIn("mem_bivarT_cayleySine4SmoothedK", bound_txt)
            self.assertIn("phase3BoundOK_of_tigMuWideCheck78 wide_tig_mu_ok", bound_txt)
            self.assertIn("wideCellFn78 wideTigU1 wideTigU2 wideTigLut1 wideTigLut2", bound_txt)
            self.assertIn("tig_bivarKernel_eq_wide78", bound_txt)
            self.assertIn("mem_muTigWideOf78 wide_tig_mu_ok", bound_txt)
            for p in out_dir.rglob("*.lean"):
                for line_no, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
                    self.assertLessEqual(
                        len(line), 100, f"{p.name}:{line_no} exceeds 100 chars: {len(line)}"
                    )

    def test_pure_bivariate_no_base_channels(self) -> None:
        """Verify `n_base == 0` emits pure `Fin M` modules with zero legacy 6-channel imports."""
        cert = _make_synthetic_cert("phase")
        cert["w_ints"] = [10**15]
        cert["hb_num"] = 200_000_000_000_000
        # residual = 0.2 + 1.0 = 1.2? Need residual < 1: set tail_cap = "1/10", exact_D30 = 7 * 10**29
        cert["certified_new"][0]["tail_cap"] = "1/10"
        cert["exact_D30"] = 700_000_000_000_000_000_000_000_000_000
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cert_path = tmp / "cert_pure.json"
            out_dir = tmp / "out_pure"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")
            rc, _, err = _run_gen(cert_path, out_dir, check=False)
            self.assertEqual(rc, 0, msg=err)
            rc_chk, _, err_chk = _run_gen(cert_path, out_dir, check=True)
            self.assertEqual(rc_chk, 0, msg=err_chk)

            params_txt = (out_dir / "Parameters.lean").read_text(encoding="utf-8")
            head_txt = (out_dir / "Head.lean").read_text(encoding="utf-8")
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertNotIn("Grothe.Upper.Rounding.Parameters", params_txt)
            self.assertNotIn("Grothe.Upper.Certificate.Head", head_txt)
            self.assertNotIn("Grothe.Upper.Certificate.Bound", bound_txt)
            self.assertIn("import Grothe.Upper.Certificate.VariableCutoff", bound_txt)
            self.assertNotIn("combineAll", bound_txt)

    def test_cell_data_provenance_generator_check(self) -> None:
        """Verify `tools/gen_upper_cell_data.py` round-trip and repository `--check`."""
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            cay_json = tmp / "cayley_tcell.json"
            wt_json = tmp / "wide_tiger.json"
            cay_out = tmp / "CayleyTCellData.lean"
            wt_out = tmp / "WideTigerData.lean"

            cay_json.write_text(
                json.dumps(
                    {
                        "u": [0, 768, 1536],
                        "sine4_rle32": cell_gen.encode_rle32([0] * 16, chunk_tokens=15),
                    }
                ),
                encoding="utf-8",
            )
            zeros_4 = [[0] * (64 * 4) for _ in range(4)]
            wt_json.write_text(
                json.dumps(
                    {
                        "n_modes": 64,
                        "m_center": 31,
                        "a_max": 33,
                        "u1": [0, 768, 1536],
                        "u2": [0, 768, 1536],
                        "base_sos_format": "delta2d_zigzag_varint_xz_b85_v1",
                        "base_sos_b85": cell_gen.pack_base_sos_b85(zeros_4, 64, 2, 2),
                        "phase15_rle32": cell_gen.encode_rle32([0] * 28, chunk_tokens=15),
                    }
                ),
                encoding="utf-8",
            )
            base_argv = [
                "--root",
                str(ROOT),
                "--cayley-json",
                str(cay_json),
                "--widetig-json",
                str(wt_json),
                "--cayley-out",
                str(cay_out),
                "--widetig-out",
                str(wt_out),
            ]
            with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(cell_gen.main(base_argv), 0)
                self.assertEqual(cell_gen.main([*base_argv, "--check"]), 0)
            cay_out.write_text(cay_out.read_text(encoding="utf-8") + "\n", encoding="utf-8")
            with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
                self.assertEqual(cell_gen.main([*base_argv, "--check"]), 1)

        # Also enforce byte-for-byte provenance check on the repository's committed data modules!
        err_repo = io.StringIO()
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(err_repo):
            rc_repo = cell_gen.main(["--root", str(ROOT), "--check"])
        self.assertEqual(rc_repo, 0, msg=err_repo.getvalue())

    def _run_missing_cell_json_check(self, missing_name: str) -> None:
        cert = {
            "p_scale": 10**15,
            "w_scale": 10**15,
            "hb_scale": 10**15,
            "d_pow": 30,
            "hb_num": 100_000_000_000_000,
            "exact_D30": 800_000_000_000_000_000_000_000_000_000,
            "w_ints": [500_000_000_000_000, 500_000_000_000_000],
            "certified_new": [
                {
                    "kind": "tcell_cayley",
                    "k_cut": 4,
                    "cell_params": [3, 4, 5, 3, 4, 5],
                    "p_ints": [10**15],
                    "q_ints": [0],
                    "r_poly": "1",
                    "r_tail": "1",
                    "tail_cap": "1/10",
                },
                {
                    "kind": "tig_wide32",
                    "k_cut": 4,
                    "p_ints": [10**15],
                    "r_poly": "1",
                    "r_tail": "1",
                    "tail_cap": "1/10",
                },
            ],
        }
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            data_dir = tmp / "data/upper-bivar"
            lean_dir = tmp / "Grothe/Upper/Rounding/Data"
            data_dir.mkdir(parents=True)
            lean_dir.mkdir(parents=True)
            (data_dir / "certificate.json").write_text(json.dumps(cert), encoding="utf-8")
            cay_spec = {
                "u": [0, 768, 1536],
                "sine4_rle32": cell_gen.encode_rle32([0] * 16, chunk_tokens=15),
            }
            zeros_4 = [[0] * (64 * 4) for _ in range(4)]
            wt_spec = {
                "n_modes": 64,
                "m_center": 31,
                "a_max": 33,
                "u1": [0, 768, 1536],
                "u2": [0, 768, 1536],
                "base_sos_format": "delta2d_zigzag_varint_xz_b85_v1",
                "base_sos_b85": cell_gen.pack_base_sos_b85(zeros_4, 64, 2, 2),
                "phase15_rle32": cell_gen.encode_rle32([0] * 28, chunk_tokens=15),
            }
            (lean_dir / "CayleyTCellData.lean").write_text(
                cell_gen.render_cayley_tcell_lean(cay_spec), encoding="utf-8"
            )
            (lean_dir / "WideTigerData.lean").write_text(
                cell_gen.render_wide_tiger_lean(wt_spec), encoding="utf-8"
            )
            if missing_name != "cayley_tcell.json":
                (data_dir / "cayley_tcell.json").write_text(json.dumps(cay_spec), encoding="utf-8")
            if missing_name != "wide_tiger.json":
                (data_dir / "wide_tiger.json").write_text(json.dumps(wt_spec), encoding="utf-8")
            stdout, stderr = io.StringIO(), io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(["--root", str(tmp), "--check"])
            self.assertEqual(rc, 1, msg=f"expected rc=1 when {missing_name} is missing")
            self.assertIn(missing_name, stderr.getvalue())

    def test_repo_check_fails_early_when_cayley_json_missing(self) -> None:
        self._run_missing_cell_json_check("cayley_tcell.json")

    def test_repo_check_fails_early_when_widetig_json_missing(self) -> None:
        self._run_missing_cell_json_check("wide_tiger.json")


if __name__ == "__main__":
    unittest.main()
