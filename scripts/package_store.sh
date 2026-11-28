#!/usr/bin/env bash
# Give the current checkout the Lean packages of its own lake-manifest.json (CI runners and the laptop).
#
#   scripts/package_store.sh --check-pins [CHECKOUT]        (read-only)
#   scripts/package_store.sh [--if-needed] [STORE_ROOT]     (or STORE_ROOT from $PACKAGE_STORE_ROOT)
#     default STORE_ROOT: /home/agalatan/grothe-caps on Linux, /Users/alingalatan/workspaces/grothe-packages on macOS
#
# Lake checks out, inside .lake/packages, the revisions that the consumer's manifest pins. A packages tree shared by
# checkouts with different manifests (the v4.34.1 and the v4.36.0 Mathlib) can therefore change under a running
# build. Each manifest gets its own store, STORE_ROOT/packages-<first 16 hex of sha256(lake-manifest.json)>, created
# on first use and shared only by checkouts with exactly that manifest (same revisions, so nothing moves). The old
# shared trees (~/grothe-caps/.lake/packages on the droplets, the main checkout's .lake/packages on the laptop) are
# never touched: the checkouts already linked to them keep using them.
#
# - .lake/packages missing, or a symlink: (re)linked to the keyed store, which records the manifest's full sha256
#   and refuses any other manifest.
# - .lake/packages a real directory: the checkout's own private packages; left in place.
# - Either way the compiled Mathlib is (re)fetched with `lake exe cache get` unless the stamp
#   .lake/packages/.cache-stamp records a successful fetch for exactly this manifest and toolchain, and afterwards
#   each Git checkout must be at the revision the manifest pins. A keyed store containing a checkout at a different
#   revision is refused (something else moved it). Setup is serialised per store with an exclusive lock
#   (Python fcntl.flock, on Linux and macOS).
# - --if-needed: exit at once when the packages in use are already at the manifest's revisions (run it after
#   adopting another manifest, e.g. merging master, before the first lake command).
#
# lean.yml runs this in a workspace of its own per manifest (ws-<key>), so a job of another Lean/Mathlib generation,
# which keeps its own .lake/packages in the runner's root checkout, never meets this store, and vice versa.
set -euo pipefail
# Check the actual checkout roots, including inherited packages. An interrupted cold fetch may
# leave dependencies absent; a missing dependency is acceptable only before materialization.
check_pins() {
  python3 - "$1" "${2:-.}" <<'PINS'
import json
from pathlib import Path
import subprocess
import sys

mode, root = sys.argv[1], Path(sys.argv[2])
manifest = json.loads((root / "lake-manifest.json").read_text())
for pin in manifest["packages"]:
    if pin.get("type", "git") != "git":
        continue
    name, want = pin["name"], pin["rev"]
    checkout = root / ".lake/packages" / name
    if mode == "existing" and not checkout.exists() and not checkout.is_symlink():
        continue
    have = "missing"
    if checkout.exists() or checkout.is_symlink():
        have = "not a Git checkout"
        # git -C alone could read HEAD from the checkout's enclosing repository.
        if (checkout / ".git").exists():
            result = subprocess.run(["git", "-C", str(checkout), "rev-parse", "--verify", "HEAD"],
                                    capture_output=True, text=True)
            if result.returncode == 0:
                have = result.stdout.strip()
    if have != want:
        sys.exit(f"package store: {name} is {have}, the manifest pins {want}")
PINS
}
if [ "${1:-}" = --check-pins ]; then check_pins all "${2:-.}"; exit; fi
if_needed=no
if [ "${1:-}" = --if-needed ]; then if_needed=yes; shift; fi
if [ $# -ge 1 ]; then root=$1
elif [ -n "${PACKAGE_STORE_ROOT:-}" ]; then root=$PACKAGE_STORE_ROOT
elif [ "$(uname)" = Darwin ]; then root=/Users/alingalatan/workspaces/grothe-packages
else root=/home/agalatan/grothe-caps; fi
sha() { { sha256sum "$1" 2>/dev/null || shasum -a 256 "$1"; } | cut -d' ' -f1; }
full=$(sha lake-manifest.json); key=${full:0:16}
# A compatible legacy tree can stay in place. A keyed tree also has a manifest identity.
if [ "$if_needed" = yes ] && [ -e .lake/packages ] \
   && { [ ! -f .lake/packages/.manifest-sha256 ] || [ "$(cat .lake/packages/.manifest-sha256)" = "$full" ]; } \
   && check_pins all 2>/dev/null; then
  echo "package store: the packages are at this manifest's revisions; nothing to do"; exit 0
fi
store="$root/packages-$key"
mkdir -p .lake
if [ -L .lake/packages ] || [ ! -e .lake/packages ]; then mkdir -p "$root"; lock="$store.lock"
else lock=.lake/packages.lock; fi
# one initialisation at a time per store: re-run this script under an exclusive lock (Python's fcntl.flock works
# on Linux and macOS, unlike the flock command), held until the script ends
if [ -z "${PACKAGE_STORE_LOCKED:-}" ]; then
  PACKAGE_STORE_LOCKED=1 exec python3 -c 'import fcntl, subprocess, sys
f = open(sys.argv[1], "w"); fcntl.flock(f, fcntl.LOCK_EX)
sys.exit(subprocess.call(sys.argv[2:]))' "$lock" bash "$0" "$root"
fi
linked=no
if [ -L .lake/packages ] || [ ! -e .lake/packages ]; then
  mkdir -p "$store"
  ln -sfn "$store" .lake/packages; linked=yes
  echo "package store: .lake/packages -> $store (manifest key $key)"
else
  echo "package store: .lake/packages is this checkout's own directory; kept"
fi
if [ "$linked" = yes ]; then
  if [ -f "$store/.manifest-sha256" ]; then
    [ "$(cat "$store/.manifest-sha256")" = "$full" ] || {
      echo "package store: $store was created for another manifest; refusing to use it" >&2; exit 1; }
  else
    echo "$full" > "$store/.manifest-sha256"
  fi
fi
toolchain=$(cat lean-toolchain 2>/dev/null || echo none)
stamp="$full $toolchain"
cached=$(cat .lake/packages/.cache-stamp 2>/dev/null || true)
olean=.lake/packages/mathlib/.lake/build/lib/lean/Mathlib.olean
if [ "$linked" = yes ] || { [ "$cached" = "$stamp" ] && [ -f "$olean" ]; }; then
  check_pins existing || { echo "package store: refusing to move a pinned checkout" >&2; exit 1; }
fi
if [ "$cached" != "$stamp" ] || [ ! -f "$olean" ] \
   || ! check_pins all 2>/dev/null; then
  echo "package store: fetching Mathlib's compiled files for this manifest and toolchain"
  rm -f .lake/packages/.cache-stamp
  lake exe cache get
  check_pins all
  echo "$stamp" > .lake/packages/.cache-stamp
fi
