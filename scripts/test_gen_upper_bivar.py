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
        for kind in ("tcell", "tig", "tig_wide", "phase"):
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

    def test_tig_wide_channel_and_overlap_generation(self) -> None:
        """Verify `tig_wide` deterministic WideTigerOverlap.lean emission and stale cleanup."""
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td)
            wt_lean = tmp / "WideTigerData.lean"
            # 2 modes (mCenter=0, aMax=1) on 2x2 dyadic grid [0, 768, 1536] (8 entries = RLE run of 8 zeros -> u=67108871)
            u_rle8 = 67108864 + 7
            enc = [chr(v + 49 if (v + 48) >= 92 else v + 48) for v in range(64)]
            rle8 = "".join(enc[(u_rle8 >> (6 * b)) & 63] for b in range(5))
            wt_lean.write_text(
                "\n".join(
                    [
                        "def wideTigNModes : Nat := 2",
                        "def wideTigMCenter : Nat := 0",
                        "def wideTigAMax : Nat := 1",
                        "def wideTigU1 : Array Nat := #[0, 768, 1536]",
                        "def wideTigU2 : Array Nat := #[0, 768, 1536]",
                        'def wideTigCreStrs : List String := [\n  "' + rle8 + '"\n]',
                        'def wideTigCimStrs : List String := [\n  "' + rle8 + '"\n]',
                    ]
                )
                + "\n",
                encoding="utf-8",
            )
            cert = _make_synthetic_cert("tig_wide")
            cert["certified_new"][0]["last_index"] = 250
            cert_path = tmp / "cert_tw.json"
            out_dir = tmp / "out_tw"
            cert_path.write_text(json.dumps(cert), encoding="utf-8")

            stdout = io.StringIO()
            stderr = io.StringIO()
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                rc = gen.main(
                    [
                        "--root",
                        str(ROOT),
                        "--cert",
                        str(cert_path),
                        "--widetig-data",
                        str(wt_lean),
                        "--out-dir",
                        str(out_dir),
                    ]
                )
            self.assertEqual(rc, 0, msg=stderr.getvalue())
            self.assertTrue((out_dir / "WideTigerOverlap.lean").is_file())
            bound_txt = (out_dir / "Bound.lean").read_text(encoding="utf-8")
            self.assertIn("tig_bivarKernel_eq_wide", bound_txt)
            self.assertIn("mem_muTigWideOf wide_tig_mu_ok", bound_txt)

            # Switching back to a `phase`-only certificate must flag and remove stale WideTigerOverlap.lean
            cert_ph = tmp / "cert_ph.json"
            cert_ph.write_text(json.dumps(_make_synthetic_cert("phase")), encoding="utf-8")
            rc_chk, _, err_chk = _run_gen(cert_ph, out_dir, check=True)
            self.assertEqual(rc_chk, 1)
            self.assertIn("WideTigerOverlap.lean", err_chk)
            rc_clean, _, err_clean = _run_gen(cert_ph, out_dir, check=False)
            self.assertEqual(rc_clean, 0, msg=err_clean)
            self.assertFalse((out_dir / "WideTigerOverlap.lean").exists())


if __name__ == "__main__":
    unittest.main()
