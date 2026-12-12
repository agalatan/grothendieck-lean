#!/usr/bin/env python3
"""Check TILTED (1) on 5/4 <= b <= 53/16. Agent-ID: codex-4db8 (#1289)."""
from fractions import Fraction
import importlib.util
import math
import os
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("base", HERE / "intermediate_replay.py")
base = importlib.util.module_from_spec(spec)
spec.loader.exec_module(base)


def gram():
    """Use only the pinned bin integrator and interval pivot test from SUPPORT."""
    src = base.source("support.cpp")
    kernel = (
        src[:src.index("  Tri price(")]
        + src[src.index("  vector<Bin> bins;"):src.index("double dot(")]
        + src[src.index("bool positive(Tri"):src.index("void walsh4(")]
    )
    row = "635202,64727,-42775,-25520,4240"
    # The last two RowSpec fields are unused by the bin integrator.
    return base.replace(kernel, [
        ("D=35,L=4", "D=35,L=7"),
        ("G80_ROWS[8]", 'RowSpec{"0.6000",6000,' + row + ",2048,500000}"),
        ("q.spec.t_num==8400", "q.spec.t_num==6000"),
        ("{{410,-83},{90,94},{95,-16}}", "{{207,44},{104,5},{8,106}}"),
        ("rat_i(57,100)", "rat_i(51,100)"),
        ("rat_i(3249,10000)", "rat_i(2601,10000)"),
        ("rat_i(1,20)*q.a0", "rat_i(1,40)*q.a0"),
        # The real coefficient of F_0 is rho, the imaginary one is sqrt(n1)*omega.
        ("put(17,X*k1,Y*k1);", """J f0=one+rat_i(5,100)*f;
    J real=f0*inv_pos(sqrti(q.p1-sq(rat_i(5,100))*q.p2));
    put(17,X*real,Y*real);
    n.u[26]=-(Y*f0);n.v[26]=X*f0;"""),
    ]) + "\n} // namespace support\n"


def solver():
    """Adapt the pinned interval box test. Only use the unscaled endpoint."""
    src = base.source("support.cpp")
    part = (
        src[src.index("double dot("):src.index("bool positive(Tri")]
        + src[src.index("void walsh4("):src.index(" // For ||v|| >= 16")]
        + src[src.index(" bool check(const Box&"):src.index(" bool solve(")]
        + "};\n"
    )
    # The price now includes the constant and linear terms. Checked::charge
    # already starts with the entire price, so subtract from (0,0) as well.
    part = base.replace(part, [
        ("base=pf.price(lo,hi,k);", "base=tilted_price(pf.q,lo,hi,k);"),
        ("z[0]=-q;\n  for(int i=1;i<D;i++)for", "z[0]=z[0]-q;\n  for(int i=1;i<D;i++)for"),
    ])
    # Changes below only choose proposals, ordering and coordinates.
    i, j = part.index("  // Near zero include"), part.index("  Row T[D]{};")
    part = part[:i] + """  for(int a=0;a<4;a++){
    int j=a;
    while(j<D-1&&dirs[j].tag!=a)j++;
    require(j<D-1,"missing symmetry class");
    swap(dirs[a],dirs[j]);
    auto &v=dirs[a];
    if(a==0 && v.proj[7]<0)for(int k=1;k<D;k++){v.col[k]*=-1;v.proj[k]*=-1;}
  }
  swap(dirs[1],dirs[3]);
  m=0;
""" + part[j:]
    i, j = part.index('  printf("b ['), part.index(" Mat dual(")
    part = part[:i] + " }\n" + part[j:]
    return base.replace(part, [
        ("Solver(Proof& pf,double lo,double hi,double cut)", "Solver(Proof& pf,double lo,double hi)"),
        ("if(extra?i<=4:v.val>cut)m++;", ""),
        ("auto Q=pf.price(lo,hi,k);", "auto Q=tilted_price(pf.q,lo,hi,k);"),
        ("Mat G{},Z{};", "Mat G{},Z{}; Row linear{};"),
        ('require(m>=0&&m<D,"projection count");',
         "for(int i=0;i<D;i++)for(int j=0;j<D;j++)linear[i]+=T[i][j]*P[D*j];"),
        ("z[0]=-q;", "z[0]=linear[0]-q;"),
        ("z[D*i]=z[i]=-z[i];", "z[D*i]=z[i]=linear[i]-z[i];"),
        ("x[0]=1;", """x[0]=1;
  for(int j=1;j<D;j++)for(int k=0;k<L;k++)x[D*k+j]=.03*gauss(gen);
  r2=.01;"""),
        ("lam[i]=sqrt(mass[j]/max(1e-36,wk[i]))-1;",
         "lam[i]=clamp(sqrt(mass[j]/max(1e-36,wk[i]))-1,-.99995,127.);"),
        ("if(dot(g,g)<1e-12*r2 || (it0>=6&&f<0))break;", "if(dot(g,g)<1e-16*r2)break;"),
        ("if(endorse(Z,box,.006))break;", "if(it0>=70 && endorse(Z,box,.00001))break;"),
        ("1.,.9999,.999,.995,.98,.94", "1.,.99999,.9999,.9995,.999,.998,.997,.995,.993,.99,"
         ".988,.985,.98,.975,.97,.965,.96,.95,.94,.93,.92,.905,.89,.87,.85,.82,.78"),
    ])


def check_tail():
    # Bound 34 columns by 2*T^(5/2) and exp(-64) by (2/5)^64.
    integral = sum(math.factorial(5) * 64**k // math.factorial(k) for k in range(6))
    if Fraction(13600, 51) * Fraction(2, 5)**64 * integral >= Fraction(1, 2**28):
        raise ArithmeticError("tail")


def check_cover(lines):
    last = 5120
    total = 0
    for line in lines:
        label, lo, hi, count = line.split()
        if last < 8192 < int(hi):
            raise ArithmeticError("crossed the unrestricted boundary")
        if int(count) <= 0 or (last >= 8192 and int(count) != 1):
            raise ArithmeticError(f"bad box count: {line}")
        total += int(count)
        if label != "CERT" or int(lo) != last or not last < int(hi) <= 13568:
            raise ArithmeticError(f"bad interval after {last}: {line}")
        last = int(hi)
    if last != 13568:
        raise ArithmeticError(f"incomplete cover through {last}/4096")
    return total


def main():
    check_tail()
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp)
        work = root / "row"
        work.mkdir()
        h8 = "h8-general-g80-gemini-41f5"
        (root / h8).symlink_to(HERE.parent / h8, target_is_directory=True)
        (work / "chords_gram.inc").write_text(gram())
        (work / "chords_solver.inc").write_text(solver())
        (work / "chords.cpp").write_bytes((HERE / "chords.cpp").read_bytes())
        subprocess.run([
            os.environ.get("CXX", "c++"), "-std=c++17", "-O3", "-ffp-contract=off",
            "-frounding-math", "-pthread", "-Wall", "-Wextra", "-Werror",
            "chords.cpp", "-o", "chords",
        ], cwd=work, check=True)
        with subprocess.Popen([work / "chords"], cwd=work, stdout=subprocess.PIPE, text=True) as proc:
            lines = []
            for line in proc.stdout:
                print(line, end="", flush=True)
                lines.append(line)
            if proc.wait():
                raise ArithmeticError("matrix check failed")
    count = check_cover(lines)
    print(f"Tilted support on [5/4, 53/16]: {len(lines)} intervals, {count} boxes")


if __name__ == "__main__":
    main()
