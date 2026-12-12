# research/upper-channels/code/fine-reflected-gemini-753f/pinned.sh
# Run with bash from the repository root. Archives the five legacy inputs and generator from 7474f9bf.
set -euo pipefail
base=7474f9bff9b344f2f84f661892b22205eeda0de4
root=$(mktemp -d "${TMPDIR:-/tmp}/grothe-fine-reflected.XXXXXX")
trap 'rm -rf "$root"' EXIT
git archive "$base" tools/gen_upper_bivar.py \
    Grothe/Upper/Bivariate/{Parameters,CayleySmoothedTable,WideTigerOverlap}.lean \
    Grothe/Upper/Rounding/Data/{CayleyTCellData,WideTigerData}.lean | tar -xf - -C "$root"
code=research/upper-channels/code
mkdir -p "$root/$code"
for dir in two-bounds-codex-0ee5 beyond-codex-0ee5 bridge-codex-0ee5 prism-codex-0ee5 orbit-codex-0ee5 fine-reflected-gemini-753f; do
    cp -R "$code/$dir" "$root/$code/"
done
dir="$root/$code/fine-reflected-gemini-753f"
export OMP_NUM_THREADS=${OMP_NUM_THREADS:-6}
"${CXX:-g++}" -std=c++20 -Wall -Wextra -Werror -fopenmp -O3 "$dir/rotate.cpp" -o "$root/rotate"
"${PYTHON:-python3}" -IB "$dir/inputs.py" main "$root/main"
"${PYTHON:-python3}" -IB "$dir/inputs.py" radial "$root/radial"
"${PYTHON:-python3}" -IB "$dir/inputs.py" cells "$root/cells"
"$root/rotate" "$root/main" "$root/price"
"$root/rotate" "$root/cells" "$root/signed" "$root/radial"
"${PYTHON:-python3}" -IB "$dir/check_prefix.py" "$root"
"${PYTHON:-python3}" -IB "$dir/check.py" "$root/price" "$root/signed"
