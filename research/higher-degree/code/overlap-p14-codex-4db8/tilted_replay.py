#!/usr/bin/env python3
"""Directed replay of the conditional profile tests. Agent-ID: codex-4db8 (#1289)."""
import argparse
import importlib.util
import os
from pathlib import Path
import sys
import tempfile


HERE = Path(__file__).resolve().parent


def load(name):
    spec = importlib.util.spec_from_file_location(name, HERE / (name + ".py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


tilt = load("tilted")
prev = load("displaced_replay")
base = prev.base


def profiles():
    """Retain the displacement kernel and replace just the row, G and loop counts."""
    row = ",".join(map(str, tilt.ROW))
    g = tilt.G

    def column(j):
        return "".join(f"+rat({v[j]})*Z[{i+2}]" for i, v in enumerate(g))

    return base.replace(
        prev.profiles(),
        [
            ("G80_ROWS[0]", 'RowSpec{"0.6000",6000,' + row + ",2048,500000}"),
            (".t_num==7400", ".t_num==6000"),
            ("+rat(291)*Z[2]+rat(126)*Z[3]+rat(25)*Z[4]", column(0)),
            ("-rat(53)*Z[2]-rat(22)*Z[3]+rat(84)*Z[4]", column(1)),
            ("for(int j=0;j<13;j++){", f"for(int j=0;j<{tilt.BANDS};j++){{"),
            (
                "for(int k=0;k<11;k++){\n      int r,n;",
                f"for(int k=0;k<{tilt.ANGLES};k++){{\n      int r,n;",
            ),
        ],
    )


def tails():
    src = base.use_row(base.source("conditional.py")).split("def upper_exp_neg(")[0]
    return base.replace(
        src,
        [
            (
                "D = row.D\n",
                f"""D = row.D
spec = importlib.util.spec_from_file_location("tilt", {str(HERE / "tilted.py")!r})
tilt = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tilt)
tilt.select(D.V, D.R, D.need)
""",
            )
        ],
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "part", choices=["all", "scalar", "tails", "exterior"], default="all", nargs="?"
    )
    part = parser.parse_args().part
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        if part in ("all", "scalar"):
            base.run([sys.executable, "-IB", HERE / "tilted.py"], work)
        if part in ("all", "exterior"):
            base.run([sys.executable, "-IB", HERE / "tilted_exterior.py"], work)
        if part in ("all", "tails"):
            base.python(work, "tails.py", tails())
        if part != "all":
            return
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        for src, dst in [
            ("t60", "transforms"),
            ("tilted_bands", "angles_tab"),
            ("tilted_lines", "prospect"),
        ]:
            (work / (dst + ".txt")).write_bytes((HERE / (src + ".txt")).read_bytes())
        (work / "profiles.cpp").write_text(profiles())
        base.run(
            [
                os.environ.get("CXX", "c++"),
                "-std=c++17",
                "-O3",
                "-ffp-contract=off",
                "-frounding-math",
                "-pthread",
                "-Wall",
                "-Wextra",
                "-Werror",
                "profiles.cpp",
                "-o",
                "profiles",
            ],
            work,
        )
        base.run([work / "profiles"], work)
    print("Conditional tests passed. The joint support inequality is a hypothesis.")


if __name__ == "__main__":
    main()
