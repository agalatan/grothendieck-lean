#!/usr/bin/env python3
"""Replay the seventeen-mode proof on row .7400. Agent-ID: codex-4db8 (#1289)."""
import argparse
from pathlib import Path
import tempfile
import importlib.util
import sys
import os

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location(
    "adaptive_replay", HERE / "adaptive_replay.py"
)
ar = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ar)
base = ar.base
replace = base.replace


def support():
    s = replace(
        ar.support(),
        [
            ("G80_ROWS[6]", "G80_ROWS[0]"),
            ("t_num==8200", "t_num==7400"),
            ("rat_i(55,100)", "rat_i(51,100)"),
            ("rat_i(1,20)", "rat_i(1,25)"),
            ("3025,10000", "2601,10000"),
            ("{{412,-122},{128,1},{15,127}}", "{{291,-53},{126,-22},{25,84}}"),
            ("rat_i(995,1000)", "rat_i(1105,1000)"),
            ("rat_i(9,200)", "rat_i(4,200)"),
            # Reduce M by .005 times the all-ones matrix on these slabs.
            # The stronger price elsewhere implies the same bound there.
            (
                "int M0[2][2]={{1890,1739},{1739,2780}};",
                """int M0[2][2]={{1909,1935},{1935,3463}};
    if(lo>=.3125 && hi<=.5)
      for(auto &row:M0)for(int &x:row)x-=50;""",
            ),
            (
                "int d[3][2]={{2892,2231},{2851,2129},{0,0}};",
                "int d[5][2]={{671,3088},{1037,2678},{1842,2651},{2140,1968},{1438,895}};",
            ),
            (
                "int c[3]={4250,3690,5000},s[3]={48,60,80};",
                "int s[5]={38,42,48,54,60};",
            ),
            (
                "auto cap=[&](double b){",
                "}\n      for(int v=0;v<5;v++){\n        auto cap=[&](double b){",
            ),
            ("(clip-rat_i(c[v],10000))", "clip"),
        ],
    )
    # The following choices only affect proposals. The directed tests of
    # every proposed matrix and its rounding residuals stay unchanged.
    return proposal(s)


def proposal(s):
    return replace(
        s,
        [
            (
                "if(extra?i<=4:v.val>cut)m++;",
                "if(extra?i<=4:((lo>=.9375 && hi<=1)?i<=5:v.val>cut))m++;",
            ),
            ("Row proj[D]{};", "bool full=false; Row proj[D]{};"),
            ("n=int(pf.bins.size());", "n=int(pf.bins.size()); full=hi<=.6875;"),
            (
                "lam[i]=sqrt(mass[j]/max(1e-36,wk[i]))-1;",
                "lam[i]=sqrt(mass[j]/max(1e-36,wk[i]))-1; if(full)lam[i]=clamp(lam[i],-.99995,127.);",
            ),
            (
                "B[i].factor(data,tag,i,false);",
                "B[i].factor(data,tag,i,false,hi<=.6875);",
            ),
            ("int c,bool verify){", "int c,bool verify,bool full=false){"),
            ("for(;k<60;k++){", "for(;k<(verify||full?60:18);k++){"),
            (
                "for(int p=0;p<k;p++){double x=buf[p];const double*bp=&B[p*n];for(int j=0;j<n;j++)dst[j]+=x*bp[j];}",
                """int p=0;
  for(;p+3<k;p+=4) {
    double b=buf[p],c=buf[p+1],d=buf[p+2],e=buf[p+3];
    const double*bp=&B[p*n];
    for(int j=0;j<n;j++)dst[j]+=b*bp[j]+c*bp[j+n]+d*bp[j+2*n]+e*bp[j+3*n];
  }
  for(;p<k;p++){double x=buf[p];const double*bp=&B[p*n];for(int j=0;j<n;j++)dst[j]+=x*bp[j];}""",
            ),
            (
                "double x=0;const double*bp=&B[p*n];for(int j=0;j<n;j++)x+=src[j]*bp[j];buf[p]=x;",
                """
    double v[8]={};
    const double*bp=&B[p*n];
    int j=0;
    for(;j+7<n;j+=8)for(int h=0;h<8;h++)v[h]+=src[j+h]*bp[j+h];
    for(;j<n;j++)v[0]+=src[j]*bp[j];
    buf[p]=((v[0]+v[1])+(v[2]+v[3]))+((v[4]+v[5])+(v[6]+v[7]));
  """,
            ),
        ],
    )


def select(s):
    prefix = (
        "spec = importlib.util.spec_from_file_location('displaced', "
        + repr(str(HERE / "displaced.py"))
        + ")\n"
        + "displaced = importlib.util.module_from_spec(spec)\nspec.loader.exec_module(displaced)\n"
        + "displaced.select(D.V,D.R,D.need)\n"
    )
    return replace(s, [("D = row.D\n", "D = row.D\n" + prefix)])


def exterior():
    return replace(
        select(ar.exterior()),
        [
            ("R(412)/1000 + R(128)/1000", "R(291)/1000 + R(126)/1000"),
            ("-R(122)/1000 + R(1)/1000", "-R(53)/1000 - R(22)/1000"),
            ("R(15)/1000", "R(25)/1000"),
            ("R(127)/1000", "R(84)/1000"),
            ("R(995)/1000", "R(1105)/1000"),
            ('R("0.045")', 'R("0.020")'),
            ("G=[[412,-122],[128,1],[15,127]]", "G=displaced.G+[[0,0],[0,0]]"),
            ("M=[[1890,1739],[1739,2780]]", "M=[[1909,1935],[1935,3463]]"),
            ("d=[[2892,2231],[2851,2129],[0,0]]", "d=displaced.CLIP"),
            ("zip(G,d,[R(1),P,P],[4250,3690,5000])", "zip(G,d,[R(1),P,P,P,P],[0]*5)"),
        ],
    )


def profiles():
    return replace(
        ar.profiles(),
        [
            ("G80_ROWS[6]", "G80_ROWS[0]"),
            (".t_num==8200", ".t_num==7400"),
            (
                "rat(412)*Z[2]+rat(128)*Z[3]+rat(15)*Z[4]",
                "rat(291)*Z[2]+rat(126)*Z[3]+rat(25)*Z[4]",
            ),
            (
                "rat(122)*Z[2]+rat(1)*Z[3]+rat(127)*Z[4]",
                "rat(53)*Z[2]-rat(22)*Z[3]+rat(84)*Z[4]",
            ),
            (
                "odd?.0019:(k>=18?.000009:(k%9==0?.00006:.00025))",
                "odd?.00064:(k>=18?.000001:(k%9==0?.00001:.00003))",
            ),
            ("for(int j=0;j<11;j++){", "for(int j=0;j<13;j++){"),
            (
                "for(int k=0;k<9;k++){\n      int r,n;",
                "for(int k=0;k<11;k++){\n      int r,n;",
            ),
        ],
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "part",
        choices=["all", "compact", "exterior", "scalar", "profiles"],
        nargs="?",
        default="all",
    )
    part = parser.parse_args().part
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        if part in ("scalar", "profiles", "all"):
            base.run([sys.executable, "-IB", HERE / "displaced.py"], work)
        if part in ("exterior", "all"):
            base.python(work, "exterior.py", exterior())
        if part in ("profiles", "all"):
            tail = select(
                base.use_row(base.source("conditional.py")).split("def upper_exp_neg(")[
                    0
                ]
            )
            base.python(work, "tails.py", tail)
            for original, name in [
                ("t74.txt", "transforms.txt"),
                ("displaced_bands.txt", "angles_tab.txt"),
                ("displaced_lines.txt", "prospect.txt"),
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
            driver = replace(
                base.source("support.py"), [("Q(13600, 57)", "Q(13600, 51)")]
            )
            base.python(work, "support.py", driver)


if __name__ == "__main__":
    main()
