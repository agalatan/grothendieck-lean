#!/usr/bin/env python3
"""Replay the row 0.8200 certificates from pinned P14 kernels. Agent-ID: codex-4db8 (#1289)."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
SUPPORT = "da55bc7084cceea98f419344cd62840a5fb5db0b"
PROFILES = "83620ea6a4561f9934849818f6266d9172f38188"
INPUTS = {
    "support.cpp": (SUPPORT, "ea82ca0ac3924700a44cda6ce658432e94a1922aa02d26ab6125badfc1018a5d"),
    "support.py": (SUPPORT, "53404659ae4fba4a1826c4f5db07f62ae6397f1bb4f5f35788a83d000ba3d178"),
    "exterior.py": (SUPPORT, "c2df939be5658b1a894521e9a47fd9b3472d1312f17e67f3569e95a36a1d1b61"),
    "conditional.cpp": (PROFILES, "27181a9e793c224c81c9058fbf9d5e688c3256cce6f8d071069a3234a1e31212"),
    "conditional.py": (PROFILES, "40f055c6d831b5e1ed7fae5bd84f29ce0e8df891cce5b1b00dd07e6af6f4c569"),
}


def source(name):
    rev, digest = INPUTS[name]
    p = HERE / name
    data = p.read_bytes() if p.is_file() else b""
    if sha256(data).hexdigest() != digest:
        rel = p.relative_to(HERE.parents[3])
        data = subprocess.check_output(["git", "show", f"{rev}:{rel.as_posix()}"], cwd=HERE)
    if sha256(data).hexdigest() != digest:
        raise ValueError(f"Unexpected input {name}")
    return data.decode()


def replace(s, changes):
    for old, new in changes:
        if s.count(old) != 1:
            raise ValueError(f"Missing or ambiguous source location {old}")
        s = s.replace(old, new)
    return s


def support():
    # The last two settings only affect the numerical search for feasible boxes.
    return replace(source("support.cpp"), [
        ("#1273", "#1289"),
        ("G80_ROWS[8]", "G80_ROWS[6]"),
        ("{{410,-83},{90,94},{95,-16}}", "{{412,-122},{128,1},{15,127}}"),
        ("q.spec.t_num==8400", "q.spec.t_num==8200"),
        ("rat_i(57,100)", "rat_i(55,100)"),
        ("rat_i(3249,10000)", "rat_i(3025,10000)"),
        ("a[pairno(i,i)]=I(1);", "a[pairno(i,i)]=rat_i(1015,1000);"),
        ("{{2060,1715},{1715,2870}}", "{{1890,1739},{1739,2780}}"),
        ("{{1790,4690},{2325,1210},{2440,-210}}", "{{2892,2231},{2851,2129},{0,0}}"),
        ("{4170,3590,2934}", "{4250,3690,5000}"),
        ("depth>64", "depth>116"),
        ("origin?.01:.001", "origin?.01:.006"),
    ])


def use_row(s):
    # Load the same Gaussian functions as the scalar check, with row 6 selected.
    prefix = s[:s.index("src = ")]
    body = s.split("spec.loader.exec_module(D)\n")[1]
    return (prefix + "spec = importlib.util.spec_from_file_location('row', "
            + repr(str(HERE / "intermediate.py")) + ")\n"
            + "row = importlib.util.module_from_spec(spec)\nspec.loader.exec_module(row)\n"
            + "D = row.D\n" + body)


def exterior():
    return replace(use_row(source("exterior.py")), [
        ("R(410)", "R(412)"),
        ("R(90)", "R(128)"),
        ("R(83)", "R(122)"),
        ("R(94)", "R(1)"),
        ("R(95)", "R(15)"),
        ("-R(16)/1000", "+R(127)/1000"),
        ("[[R(1)]*9]", "[[R(1015)/1000]*9]"),
        ("[[410,-83],[90,94],[95,-16]]", "[[412,-122],[128,1],[15,127]]"),
        ("[[2060,1715],[1715,2870]]", "[[1890,1739],[1739,2780]]"),
        ("[[1790,4690],[2325,1210],[2440,-210]]", "[[2892,2231],[2851,2129],[0,0]]"),
        ("[4170,3590,2934]", "[4250,3690,5000]"),
    ])


def profiles():
    # Keep both interval kernels. The new driver sets the affine centers
    # at each endpoint and covers seven angular ranges per variance range.
    s = source("conditional.cpp").split("  void run(int row,int line){")[0]
    s = replace(s, [
        ("G80_ROWS[8]", "G80_ROWS[6]"),
        (".t_num==8400", ".t_num==8200"),
        ("rat(206)", "rat_i(2033,10000)"),
        ("rat_i(1715,10000)", "rat_i(1744,10000)"),
        ("sqrti(rat(287)-", "sqrti(rat_i(2947,10000)-"),
        ("rat(3)*D0;out[19]=rat_i(105,100000)*D2;out[20]=rat_i(9,10000)*D5;", "rat_i(86,10000)*D0;out[19]=rat_i(19,10000)*D2;out[20]=rat_i(2,1000)*D5;"),
        ("rat_i(676*t,10000)", "rat_i(100489*t,1000000)"),
        ("rat(280)*u-rat(19)", "rat(280)*u-rat(27)"),
        ("rat_i(675,100000)", "rat_i(82,10000)"),
        ("rat_i(84,10000)", "rat_i(111,10000)"),
        ("rat(410)*Z[2]+rat(90)*Z[3]+rat(95)*Z[4]", "rat(412)*Z[2]+rat(128)*Z[3]+rat(15)*Z[4]"),
        ("rat(83)*Z[2]+rat(94)*Z[3]-rat(16)*Z[4]", "rat(122)*Z[2]+rat(1)*Z[3]+rat(127)*Z[4]"),
        ("I maxu=rat_i(676,10000);", "I maxu=rat_i(100489,1000000);"),
        ("int bb[3][5]={{310,600,760,940,5000},{165,490,695,895,5000},{210,560,780,980,5000}};",
         "int bb[1][8]{}, mm[8]{};"),
        ("int mm[5]={31000,10000,4000,580,0};", "I budget;"),
        ("p[0]+rat_i(9,10000)-w0", "p[0]+budget-w0"),
    ])
    return s + (HERE / "intermediate_profiles.inc").read_text()


def run(args, folder):
    subprocess.run(args, cwd=folder, check=True)


def python(folder, name, text):
    (folder / name).write_text(text)
    run([sys.executable, "-IB", name], folder)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("part", choices=["compact", "exterior", "profiles", "all"], default="all", nargs="?")
    part = parser.parse_args().part
    with tempfile.TemporaryDirectory() as temp:
        base = Path(temp)
        work = base / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (base / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        if part == "all":
            run([sys.executable, "-IB", HERE / "elliptic_remainder.py"], work)
            run([sys.executable, "-IB", HERE / "projected_prices.py"], work)
            run([sys.executable, "-IB", HERE / "intermediate.py"], work)
        if part in ("all", "exterior"):
            python(work, "exterior.py", exterior())
        if part in ("all", "profiles"):
            derivatives = use_row(source("conditional.py")).split("def upper_exp_neg(")[0]
            python(work, "tails.py", derivatives)
            run([sys.executable, "-IB", HERE / "angular82.py"], work)
            (work / "transforms.txt").write_bytes((HERE / "t82.txt").read_bytes())
            (work / "prices82.txt").write_bytes((HERE / "prices82.txt").read_bytes())
            (work / "profiles.cpp").write_text(profiles())
            run([os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
                 "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
                 "profiles.cpp", "-o", "profiles"], work)
            run([work / "profiles"], work)
        if part in ("all", "compact"):
            (work / "support.cpp").write_text(support())
            driver = replace(source("support.py"), [("Q(13600, 57)", "Q(13600, 55)")])
            python(work, "support.py", driver)


if __name__ == "__main__":
    main()
