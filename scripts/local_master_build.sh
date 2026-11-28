#!/usr/bin/env bash
# Start the laptop's local master build. FOR THE USER ONLY (AGENTS.md §5): agents never run this script.
#
#   scripts/local_master_build.sh            # asks for confirmation on the terminal, then starts the job
#   scripts/local_master_build.sh --status   # same as scripts/sync_master.sh --status
#
# It starts scripts/master_build_job.sh in the background (niced, its own process group, one job at a time): the job
# builds the current origin/master in the worktree /Users/alingalatan/workspaces/grothe-master-build and publishes the
# snapshot .lake/master-cache that new worktrees clone (scripts/clone_master_build.sh). A build takes hours of the
# laptop's CPU and several GB of disk, which is why only the user starts it.
#
# The script refuses to run without an interactive terminal, and asks the user to type "build". An agent's shell has
# no terminal to answer from.
# Agent-ID: claude-b9ee
set -euo pipefail
MAIN=/Users/alingalatan/workspaces/grothe
PIDF="$MAIN/.lake/master-build.pid"
LOG="$MAIN/.lake/master-build.log"

if [ "${1:-}" = "--status" ]; then exec "$MAIN/scripts/sync_master.sh" --status; fi

if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
  echo "the local master build is already running (pgid $(cat "$PIDF")); log $LOG"; exit 0
fi
git -C "$MAIN" fetch -q origin
head=$(git -C "$MAIN" rev-parse origin/master)
built=$(cat "$MAIN/.lake/master-cache/built-commit" 2>/dev/null || true)
if [ "$built" = "$head" ]; then echo "the local master build is already current (${head:0:9})"; exit 0; fi

if [ ! -t 0 ] || [ ! -t 1 ]; then
  echo "refused: scripts/local_master_build.sh is for the user only and needs an interactive terminal (AGENTS.md §5)." >&2
  exit 2
fi
echo "This starts the local master build of origin/master ${head:0:9} (snapshot now: ${built:0:9})."
echo "It uses the laptop's CPUs for up to several hours and several GB of disk ($(df -h "$MAIN" | awk 'NR==2 {print $4}') free)."
read -r -p 'Type "build" to start: ' answer
[ "$answer" = build ] || { echo "not started"; exit 1; }

# run a private copy: syncs may change scripts/master_build_job.sh while bash is still reading it
cp "$MAIN/scripts/master_build_job.sh" "$MAIN/.lake/master-build-job.sh"
(cd "$MAIN" && bash -c 'set -m; nohup nice -n 15 bash .lake/master-build-job.sh > .lake/master-build.log 2>&1 & echo $! > .lake/master-build.pid')
echo "started the local master build (pgid $(cat "$PIDF")); log $LOG"
echo "Stop it with: kill -- -\$(cat $PIDF)"
