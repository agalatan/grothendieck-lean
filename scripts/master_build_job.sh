#!/usr/bin/env bash
# The local master build job (laptop). Started only by the user, through scripts/local_master_build.sh, in its own
# process group; agents never start it (AGENTS.md §5).
# It builds in its own worktree, $BUILDER (detached, never edited by anyone), so that syncing the main checkout never
# changes sources under a running build. Each round:
#   1. check out the current origin/master in $BUILDER;
#   2. build there (incremental) the modules that scripts/local_build_targets.py lists: every import of the root
#      Grothe except the node caps (rows, localised pieces, assembly) and the six-channel overlap table and contour
#      checks (data/local-build-exclude.txt), and except what imports them. The caps take hundreds of CPU-hours cold
#      and are verified by CI only; an agent's lower-bound modules outside them start warm;
#   3. on success, record the commit in $BUILDER/.lake/build/built-commit and publish a consistent snapshot
#      $MAIN/.lake/master-cache: an APFS copy-on-write clone (instant; shares disk blocks until later builds change
#      files), swapped in by rename. Worktrees clone the snapshot (scripts/clone_master_build.sh).
# It builds one master commit and exits: a later move of master waits for the user's next start. A start whose change
# since the snapshot touches nothing the build reads (scripts/local_build_relevant.py: documents, research,
# workflows, ...) only advances the snapshot's commit, without running Lake.
set -euo pipefail
MAIN=${GROTHE_MAIN:-/Users/alingalatan/workspaces/grothe}
BUILDER=${GROTHE_BUILDER:-/Users/alingalatan/workspaces/grothe-master-build}
if [ ! -d "$BUILDER" ]; then
  git -C "$MAIN" worktree add --detach "$BUILDER" origin/master
  mkdir -p "$BUILDER/.lake"
  # seed from the newest build available, so the first round is incremental too
  if [ -d "$MAIN/.lake/master-cache" ]; then cp -c -R "$MAIN/.lake/master-cache" "$BUILDER/.lake/build"
  elif [ -d "$MAIN/.lake/build" ]; then cp -c -R "$MAIN/.lake/build" "$BUILDER/.lake/build"; fi
fi
cd "$BUILDER"
while true; do
  git -C "$MAIN" fetch -q origin
  TARGET=$(git -C "$MAIN" rev-parse origin/master)
  BUILT=$(cat "$MAIN/.lake/master-cache/built-commit" 2>/dev/null || true)
  if [ "$BUILT" = "$TARGET" ]; then
    echo "master cache already current for $TARGET"; exit 0
  fi
  git checkout -q --detach "$TARGET"
  # the packages of THIS target's manifest, chosen again on every target (a new Mathlib gets a new store; the main
  # checkout's .lake/packages is never switched under the worktrees still linked to it)
  if [ -f scripts/package_store.sh ]; then bash scripts/package_store.sh ${PACKAGE_STORE_ROOT:+"$PACKAGE_STORE_ROOT"}
  elif [ ! -e .lake/packages ]; then ln -s "$MAIN/.lake/packages" .lake/packages; fi   # a target before the stores
  # Nothing that the local build reads changed since the snapshot's commit (documents, research, workflows, other
  # scripts; scripts/local_build_relevant.py): the snapshot is already the build of TARGET, so only its commit is
  # advanced, without running Lake.
  if [ -n "$BUILT" ] && git cat-file -e "${BUILT}^{commit}" 2>/dev/null \
     && ! python3 scripts/local_build_relevant.py "$BUILT" "$TARGET"; then
    echo "$TARGET" > "$MAIN/.lake/master-cache/built-commit.new"
    mv "$MAIN/.lake/master-cache/built-commit.new" "$MAIN/.lake/master-cache/built-commit"
    echo "$TARGET" > .lake/build/built-commit
    echo "nothing the local build reads changed since $BUILT: master cache advanced to $TARGET without a build"
    continue
  fi
  rm -f .lake/build/built-commit
  echo "building master $TARGET"
  # shellcheck disable=SC2046
  lake build $(python3 scripts/local_build_targets.py)
  echo "$TARGET" > .lake/build/built-commit
  rm -rf "$MAIN/.lake/master-cache.new"
  cp -c -R .lake/build "$MAIN/.lake/master-cache.new"
  if [ -d "$MAIN/.lake/master-cache" ]; then mv "$MAIN/.lake/master-cache" "$MAIN/.lake/master-cache.old"; fi
  mv "$MAIN/.lake/master-cache.new" "$MAIN/.lake/master-cache"
  rm -rf "$MAIN/.lake/master-cache.old"
  echo "published $MAIN/.lake/master-cache for master $TARGET"
  exit 0
done
