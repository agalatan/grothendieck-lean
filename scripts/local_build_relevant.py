"""Exit 0 iff a change between two commits can change the laptop's local master build. Agent-ID: claude-b9ee.

    python3 scripts/local_build_relevant.py <old commit> <new commit>

The local build (scripts/master_build_job.sh) compiles the Lake libraries for the targets that
scripts/local_build_targets.py lists. Its output can change only through a Lean source of a library or a root,
the lake files, or the target selection. A change confined to documents, research, CI workflows, other scripts or
data outside that list leaves the build as it is, and the job then advances the snapshot's commit without a build.
"""
import re
import subprocess
import sys

RELEVANT = re.compile(
    r"^(Grothe/|GrotheCapsKernel/|[^/]+\.lean$"
    r"|lakefile\.toml$|lake-manifest\.json$|lean-toolchain$"
    r"|scripts/local_build_targets\.py$|data/local-build-exclude\.txt$|scripts/package_store\.sh$)")


def changed(old, new):
    out = subprocess.check_output(["git", "diff", "--name-only", "--no-renames", "-z", old, new])
    return [p.decode() for p in out.split(b"\0") if p]


def main(old, new):
    hits = [p for p in changed(old, new) if RELEVANT.search(p)]
    for path in hits[:20]:
        print(f"changes the local build: {path}")
    return 0 if hits else 1


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    sys.exit(main(sys.argv[1], sys.argv[2]))
