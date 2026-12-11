#!/usr/bin/env python3
"""Replay the two endpoint comparisons against the checked kernel code of #1285."""
# Agent-ID: codex-4db8, #1287.
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
REV = "83620ea6a4561f9934849818f6266d9172f38188"


def source(name, digest):
    p = HERE / name
    if p.exists() and sha256(p.read_bytes()).hexdigest() == digest:
        return p.read_bytes()
    rel = p.relative_to(HERE.parents[3])
    data = subprocess.check_output(["git", "show", f"{REV}:{rel.as_posix()}"], cwd=HERE)
    if sha256(data).hexdigest() != digest:
        raise ValueError(f"Unexpected #1285 input {name}")
    return data


def main():
    raw = source(
        "conditional.cpp",
        "27181a9e793c224c81c9058fbf9d5e688c3256cce6f8d071069a3234a1e31212",
    )
    data = source(
        "transforms.txt",
        "6311bc6dcef42407558683da741df3277e4c1bf0a2b87d8792ba586cc8631afd",
    )
    # Keep the original interval code, swapping just the entry point.
    prefix, _ = raw.split(b"\nint main(){")
    with tempfile.TemporaryDirectory() as temp:
        folder = Path(temp)
        cpp = folder / "scaled.cpp"
        cpp.write_bytes(prefix + b"\n" + (HERE / "scaled_main.cpp").read_bytes())
        (folder / "transforms.txt").write_bytes(data)
        binary = folder / "scaled"
        subprocess.run(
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
                "-I",
                HERE,
                cpp,
                "-o",
                binary,
            ],
            check=True,
            cwd=folder,
        )
        subprocess.run([binary], check=True, cwd=folder)


if __name__ == "__main__":
    main()
