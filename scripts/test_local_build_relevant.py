"""Tests of scripts/local_build_relevant.py. Agent-ID: claude-b9ee."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parent / "local_build_relevant.py"
WORKFLOW = "LEAN_PATHS='^(Grothe/|lakefile\\.toml$|\\.github/workflows/)'\n"


class LeanRelevantTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = Path(self.tmp.name)
        self.git("init", "-q")
        self.git("config", "user.email", "test@example.invalid")
        self.git("config", "user.name", "test")
        self.base = self.commit(".github/workflows/lean.yml", WORKFLOW)

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args):
        return subprocess.check_output(["git", "-C", str(self.repo), *args], text=True).strip()

    def commit(self, path, text):
        file = self.repo / path
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(text)
        self.git("add", "-A")
        self.git("commit", "-q", "-m", path)
        return self.git("rev-parse", "HEAD")

    def relevant(self, old, new):
        return subprocess.run([sys.executable, str(SCRIPT), old, new], cwd=self.repo,
                              capture_output=True, text=True).returncode == 0

    def test_documents_and_research_are_not_relevant(self):
        self.commit("README.md", "x")
        head = self.commit("research/notes.md", "y")
        self.assertFalse(self.relevant(self.base, head))

    def test_lean_sources_and_lake_files_are_relevant(self):
        head = self.commit("Grothe/A.lean", "theorem t : True := trivial")
        self.assertTrue(self.relevant(self.base, head))
        head2 = self.commit("lakefile.toml", "name = 'x'")
        self.assertTrue(self.relevant(head, head2))

    def test_deleting_a_lean_file_is_relevant(self):
        mid = self.commit("Grothe/A.lean", "x")
        self.git("rm", "-q", "Grothe/A.lean")
        self.git("commit", "-q", "-m", "rm")
        self.assertTrue(self.relevant(mid, self.git("rev-parse", "HEAD")))

    def test_workflows_scripts_and_data_outside_the_build_are_not_relevant(self):
        self.commit(".github/workflows/lean.yml", WORKFLOW + "# changed\n")
        self.commit("scripts/check_axioms.py", "print()")
        head = self.commit("data/upper-bivar/certificate.json", "{}")
        self.assertFalse(self.relevant(self.base, head))

    def test_root_lean_files_and_target_selection_are_relevant(self):
        head = self.commit("Grothe.lean", "import Grothe.A")
        self.assertTrue(self.relevant(self.base, head))
        head2 = self.commit("data/local-build-exclude.txt", "x")
        self.assertTrue(self.relevant(head, head2))


if __name__ == "__main__":
    unittest.main()
