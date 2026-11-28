"""Regression tests for the per-agent CI allowance. Agent-ID: codex-a7c4."""
import json
import os
from itertools import count
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).with_name("ci_active.sh")
AGENT = "codex-abcd"
RUN_IDS = count(1)


def run(workflow, branch, title="", status="queued"):
    filename = {"Cloud job": "cloud.yml", "Lean proof check": "lean.yml"}[workflow]
    return dict(path=".github/workflows/" + filename, head_branch=branch, display_title=title,
                status=status, id=next(RUN_IDS), created_at="2026-11-25T12:00:00Z")


MOCK_GH = """#!/usr/bin/env python3
import json
import os
import sys
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

assert sys.argv[1:4] == ["api", "--paginate", "--slurp"]
url = urlsplit(sys.argv[4])
if url.path.endswith("/jobs"):
    count = int(os.environ["MOCK_SHARDS"])
    if count < 0:
        sys.exit(1)
    jobs = [dict(name=f"shard {i}", status="in_progress") for i in range(count)]
    print(json.dumps([dict(jobs=jobs)]))
else:
    status = parse_qs(url.query)["status"][0]
    runs = json.loads(Path(os.environ["MOCK_RUNS_FILE"]).read_text())
    matching = [r for r in runs if r["status"] == status]
    print(json.dumps([dict(total_count=len(matching), workflow_runs=matching[i:i+100])
                      for i in range(0, max(1, len(matching)), 100)]))
"""


class CapacityTest(unittest.TestCase):
    def invoke(self, runs, *legacy, shards=1, need=1):
        with tempfile.TemporaryDirectory() as directory:
            gh = Path(directory) / "gh"
            gh.write_text(MOCK_GH)
            gh.chmod(0o755)
            fixture = Path(directory) / "runs.json"
            fixture.write_text(json.dumps(runs))
            env = {**os.environ, "PATH": directory + os.pathsep + os.environ["PATH"],
                   "MOCK_RUNS_FILE": str(fixture), "MOCK_SHARDS": str(shards), "CI_NEED": str(need)}
            return subprocess.run([str(SCRIPT), AGENT, *legacy], env=env,
                                  capture_output=True, text=True)

    def test_old_live_shard_beyond_recent_history_is_counted(self):
        history = [run("Lean proof check", "master", status="completed") for _ in range(120)]
        history.append(run("Cloud job", "master", "cloud " + AGENT + "-old", "in_progress"))
        result = self.invoke(history, need=2)
        self.assertEqual(result.returncode, 1)
        self.assertIn("1 CI job(s)", result.stdout)

    def test_second_page_of_active_runs_is_counted(self):
        runs = [run("Lean proof check", "master") for _ in range(100)]
        ours = run("Lean proof check", AGENT + "/old")
        runs.append(ours)
        result = self.invoke(runs)
        self.assertEqual(result.returncode, 0)
        self.assertIn("1 CI job(s)", result.stdout)

    def test_queue_transition_counts_once(self):
        ours = run("Lean proof check", AGENT + "/moving")
        runs = [ours, {**ours, "status": "in_progress"}]
        result = self.invoke(runs)
        self.assertEqual(result.returncode, 0)
        self.assertIn("1 CI job(s)", result.stdout)

    def test_incomplete_run_search_cannot_grant_capacity(self):
        result = self.invoke([run("Lean proof check", "master") for _ in range(1001)])
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Cannot determine CI capacity", result.stderr)

    def test_failed_shard_lookup_cannot_grant_capacity(self):
        result = self.invoke([run("Cloud job", "master", "cloud " + AGENT + "-run")], shards=-1)
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("CI job(s) of", result.stdout)

    def test_two_own_branches_fill_capacity_without_explicit_refs(self):
        result = self.invoke([run("Lean proof check", AGENT + "/" + topic) for topic in ("a", "b")])
        self.assertEqual(result.returncode, 1)
        self.assertIn("2 CI job(s)", result.stdout)

    def test_master_and_other_agents_do_not_consume_our_capacity(self):
        result = self.invoke([run("Lean proof check", "master"),
                              run("Lean proof check", "claude-dcba/topic"),
                              run("Cloud job", "master", "cloud claude-dcba-test"),
                              run("Lean proof check", AGENT + "/done", status="completed")],
                             "master", "claude-dcba/topic", need=2)
        self.assertEqual(result.returncode, 0)
        self.assertIn("0 CI job(s)", result.stdout)

    def test_legacy_ref_and_cloud_shards_are_counted(self):
        runs = [run("Lean proof check", "work/old"), run("Cloud job", "master", "cloud " + AGENT + "-run")]
        result = self.invoke(runs, "work/old", shards=1)
        self.assertEqual(result.returncode, 1)
        self.assertIn("2 CI job(s)", result.stdout)
        result = self.invoke(runs[1:], shards=2)
        self.assertEqual(result.returncode, 1)
        self.assertIn("2 CI job(s)", result.stdout)


if __name__ == "__main__":
    unittest.main()
