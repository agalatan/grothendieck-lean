# research/upper-channels/code/refit-codex-0ee5/pinned.sh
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
for dir in two-bounds-codex-0ee5 beyond-codex-0ee5 bridge-codex-0ee5 prism-codex-0ee5 refit-codex-0ee5; do
    cp -R "$code/$dir" "$root/$code/"
done
prism="$root/$code/prism-codex-0ee5"
dir="$root/$code/refit-codex-0ee5"
export OMP_NUM_THREADS=${OMP_NUM_THREADS:-6}
"${CXX:-g++}" -std=c++20 -Wall -Wextra -Werror -fopenmp -O3 "$prism/rotate.cpp" -o "$root/rotate"
cp "$prism/phase.txt" "$dir/phase.txt"
"${PYTHON:-python3}" -IB "$dir/refit.py" "$root" "${1:-251}"
