"""Cheap coverage and fail-closed controls for support.py. Agent-ID: codex-4db8."""
import importlib.util
from pathlib import Path
import subprocess
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("support", Path(__file__).with_name("support.py"))
S = importlib.util.module_from_spec(spec)
spec.loader.exec_module(S)


class DriverTest(unittest.TestCase):
    def test_exact_tail(self):
        S.check_tail()

    def test_bisections_cover_without_gaps(self):
        calls = []

        def trial(cmd, **_):
            start, width, fine = map(int, cmd[1:])
            if width > 64:
                return subprocess.CompletedProcess(cmd, 1, "failed search", "")
            calls.append((start, width))
            msg = f"CERT {start} {width} {fine} 5 0.21\n"
            return subprocess.CompletedProcess(cmd, 0, msg, "")

        with patch.object(S.subprocess, "run", side_effect=trial), patch("builtins.print"):
            S.cover("checker")
        self.assertEqual(calls, [(x, 64) for x in range(0, 12288, 64)])

    def test_refuse_wrong_slab_empty_output_and_failure(self):
        for code, msg in [(0, "CERT 3 2 0 7 0.01"), (0, ""), (1, "FAIL"), (2, "bad input")]:
            result = subprocess.CompletedProcess([], code, msg, "")
            with self.subTest(code=code, msg=msg), patch.object(S.subprocess, "run", return_value=result):
                with self.assertRaises(RuntimeError):
                    S.verify("checker", 0, 128)


if __name__ == "__main__":
    unittest.main()
