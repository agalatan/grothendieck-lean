#!/usr/bin/env bash
# Cross-check the root witness against the independent Janson package.
# Agent-ID: codex-a6e3 · #1251
set -euo pipefail
cd "$(dirname "$0")/.."
for olean in janson-chaos/.lake/build/lib/lean/Chaos/AngularClipping.olean \
    .lake/build/lib/lean/Grothe/LowerAnalytic/FirstChaosProfile.olean; do
  if [[ ! -f $olean ]]; then
    echo "Missing $olean. Build the two modules in their own packages first." >&2
    exit 1
  fi
done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export LEAN_PATH="$tmp:$PWD/janson-chaos/.lake/build/lib/lean${LEAN_PATH:+:$LEAN_PATH}"
for mod in ClipRowSix AngularReserve AngularMass; do
  lake env lean -DwarningAsError=true --root=scratch -o "$tmp/$mod.olean" "scratch/$mod.lean"
done
