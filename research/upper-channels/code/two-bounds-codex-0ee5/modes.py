# research/upper-channels/code/two-bounds-codex-0ee5/modes.py
"""Run the pinned Lean integer kernels and compare every mode-1 real coefficient."""

from pathlib import Path
import tempfile, subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from energies import g as gub, ROOT
from contours import require


def main():
    directory = ROOT / "Grothe/Upper"
    basic = (directory / "Kernel/CellKernel.lean").read_text()
    kernel = (directory / "Kernel/CayleyCellKernel.lean").read_text()
    path = directory / "Rounding/Data/CayleyTCellData.lean"
    data = path.read_text()
    src = "-- Modes.lean\nimport Std\nset_option maxRecDepth 300000\n"
    src += basic[basic.index("def sumInt :") :].split("\n\n")[0] + "\n"
    src += kernel[kernel.index("def sh16 :") : kernel.index("/-! ### 4. Smoothed row")]
    src += data[
        data.index("def cayleyTCellPMax") : data.index("private theorem and_left")
    ]
    src += """
def main : IO Unit := do
  let n := (cayleyTCellU.size - 1)^2
  let arr := (expandCayleyK1_64 n cayleyHarm16).1
  for i in [:n] do
    IO.println (arr.getD (18*n+i) 0)
"""
    with tempfile.TemporaryDirectory() as tmp:
        f = Path(tmp) / "Modes.lean"
        f.write_text(src)
        cmd = subprocess.run(
            ["lean", "--run", str(f)], text=True, stdout=subprocess.PIPE
        )
        require(cmd.returncode == 0, cmd.stdout[:1000])
    out = list(map(int, cmd.stdout.splitlines()))
    _, real, _ = gub._parse_cayley_tcell_data(path)
    require(out == real[18] and len(out) == 25600)
    print(
        "All 25,600 real coefficients for angular mode 1 agree with the Lean evaluation."
    )


if __name__ == "__main__":
    main()
