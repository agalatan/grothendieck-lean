# research/upper-channels/code/bridge-codex-0ee5/pinned.sh
# Run with bash from the repository root. Read just the five legacy inputs and generator.
set -euo pipefail
base=7474f9bff9b344f2f84f661892b22205eeda0de4
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
git archive "$base" tools/gen_upper_bivar.py \
    Grothe/Upper/Bivariate/{Parameters,CayleySmoothedTable,WideTigerOverlap}.lean \
    Grothe/Upper/Rounding/Data/{CayleyTCellData,WideTigerData}.lean | tar -xf - -C "$root"
code=research/upper-channels/code
mkdir -p "$root/$code"
for dir in two-bounds-codex-0ee5 beyond-codex-0ee5 bridge-codex-0ee5; do
    cp -R "$code/$dir" "$root/$code/"
done
"${PYTHON:-python3}" -IB "$root/$code/bridge-codex-0ee5/bridge.py"
