#!/usr/bin/env python3
"""Replay the lower-scale support and conditional estimates. Agent-ID: codex-4db8 (#1289)."""
import argparse
import importlib.util
import os
from pathlib import Path
import sys
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "intermediate_replay", HERE / "intermediate_replay.py"
)
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)


def support():
    return base.replace(base.support(), [("rat_i(1015,1000)", "rat_i(995,1000)")])


def exterior():
    return base.replace(base.exterior(), [("R(1015)/1000", "R(995)/1000")])


def profiles():
    # Keep the global transform check and the interval gradient test.
    # Only the band data, affine offsets, residuals and basis changes differ.
    kernel, marker, _ = base.profiles().partition("  void set_offsets")
    if not marker:
        raise ValueError("missing profile driver boundary")
    kernel = base.replace(
        kernel,
        [
            ("int bb[1][8]{}, mm[8]{};", "int bb[1][18]{}, mm[18]{}; I err,eps;"),
            ("I err=rat_i(143,100000),eps=rat_i(26,100000);", ""),
            ("line==7?2048", "line==n-1?2048"),
        ],
    )
    return kernel + (HERE / "adaptive_profiles.inc").read_text()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "part",
        choices=["all", "compact", "exterior", "scalar", "profiles"],
        default="all",
        nargs="?",
    )
    part = parser.parse_args().part
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        if part in ("scalar", "profiles", "all"):
            base.run([sys.executable, "-IB", HERE / "projected_prices.py"], work)
            base.run([sys.executable, "-IB", HERE / "adaptive_prices.py"], work)
        if part in ("scalar", "all"):
            base.run([sys.executable, "-IB", HERE / "adaptive_saddle.py"], work)
        if part in ("exterior", "all"):
            base.python(work, "exterior.py", exterior())
        if part in ("profiles", "all"):
            derivatives = base.use_row(base.source("conditional.py")).split("def upper_exp_neg(")[0]
            base.python(work, "tails.py", derivatives)
            for original, name in [
                ("t82.txt", "transforms.txt"),
                ("adaptive_bands.txt", "angles_tab.txt"),
                ("adaptive_lines.txt", "prospect.txt"),
            ]:
                (work / name).write_bytes((HERE / original).read_bytes())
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
        if part in ("compact", "all"):
            (work / "support.cpp").write_text(support())
            driver = base.replace(base.source("support.py"), [("Q(13600, 57)", "Q(13600, 55)")])
            base.python(work, "support.py", driver)


if __name__ == "__main__":
    main()
