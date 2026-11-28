#!/usr/bin/env bash
# Your CI jobs that are queued or running (AGENTS.md section 8: at most 2 per agent at a time).
#   scripts/ci_active.sh <agent-id> [<branch> ...]
# Counts proof checks on every branch signed by the agent, any extra legacy branches, and its cloud jobs (run
# titles "cloud <agent-id>-..."), each cloud shard as one job. Prints them and the total; exits 1 if starting
# CI_NEED more jobs (default 1) would exceed the limit of 2.
set -euo pipefail
REPO=agalatan/grothendieck-lean
[ $# -ge 1 ] || { echo "usage: ci_active.sh <agent-id> [<branch> ...]" >&2; exit 2; }
exec python3 - "$REPO" "$@" <<'PY'
import json
import os
import re
import subprocess
import sys

repo, agent, *refs = sys.argv[1:]
signed = re.compile(r"^(?:claude|codex|gemini)-[0-9a-f]{4}/")
legacy = {ref for ref in refs if ref != "master" and not signed.match(ref)}


def pages(endpoint):
    response = subprocess.run(
        ["gh", "api", "--paginate", "--slurp", f"repos/{repo}/actions/{endpoint}"],
        check=True, stdout=subprocess.PIPE, text=True,
    )
    return json.loads(response.stdout)


# Filter on GitHub first: completed runs must never bury a live job. A run
# moving from the queue to execution can appear in two successive queries.
active = {}
for status in ("requested", "queued", "waiting", "pending", "in_progress"):
    for page in pages(f"runs?status={status}&per_page=100"):
        if page["total_count"] > 1000:
            sys.exit(f"Cannot determine CI capacity: GitHub caps a {status} search at 1000 runs.")
        for run in page["workflow_runs"]:
            active[run["id"]] = run

total = 0
for run_id, run in active.items():
    branch = run["head_branch"] or ""
    title = run["display_title"]
    workflow = run["path"]
    if workflow == ".github/workflows/cloud.yml" and title.startswith(f"cloud {agent}-"):
        jobs = (job for page in pages(f"runs/{run_id}/jobs?per_page=100") for job in page["jobs"])
        count = sum(job["name"].startswith("shard") and job["status"] != "completed" for job in jobs)
        # Reserve one slot while the workflow is planning or finishing.
        count = max(1, count)
    elif workflow == ".github/workflows/lean.yml" and (branch.startswith(agent + "/") or branch in legacy):
        count = 1
    else:
        continue
    total += count
    print(f"  {run_id}  {run['created_at'][5:16]}  {run['status']:11}  {count} job(s)  {branch}  {title[:60]}")

need = int(os.environ.get("CI_NEED", "1"))
print(f"{total} CI job(s) of {agent} queued or running (limit 2)")
sys.exit(1 if total + need > 2 else 0)
PY
