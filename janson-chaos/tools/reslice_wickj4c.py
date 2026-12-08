"""Cut the row checks of heavy WickJ4c blocks into slices of bounded work.

prep <janson-chaos> <evaldir> NN...  : write CertBNNData.lean (for blocks not yet sliced) and
                                       <evaldir>/EvalNN.lean, which prints the slice vectors.
emit <janson-chaos> <evaldir> NN...  : read <evaldir>/EvalNN.out and write CertBNNSk.lean, CertBNN.lean.
"""
import pathlib, re, sys

BUDGET = 450          # pairs (i, j), i <= j, per slice
PER_DEF = 30          # entries per list definition
PRE = "Chaos.Fourth.WickJ4cData"


def need(cond, *what):
    """Checks that must hold also under `python -O` (an `assert` would vanish there)."""
    if not cond:
        raise ValueError(" ".join(str(w) for w in what))


need(len(sys.argv) >= 5, "usage: reslice_wickj4c.py prep|emit <janson-chaos> <evaldir> NN...")
mode, root, evd, blocks = sys.argv[1], pathlib.Path(sys.argv[2]), pathlib.Path(sys.argv[3]), sys.argv[4:]
need(mode in ("prep", "emit"), "mode must be prep or emit, got", mode)
for _nn in blocks:
    need(re.fullmatch(r"[0-9]{2}", _nn), "block must be two digits, got", _nn)
d = root / "Chaos/Fourth/WickJ4cData"

def dim_of(nn):
    for f in sorted(d.glob("Orb*.lean")):
        m = re.search(rf"^abbrev dim_{nn} : ℕ := (\d+)$", f.read_text(), re.M)
        if m:
            return int(m.group(1))
    raise SystemExit(f"dim_{nn} not found")

def partition(dim):
    out, lo, acc = [], 0, 0
    for i in range(dim):
        w = dim - i
        if acc and acc + w > BUDGET:
            out.append((lo, i)); lo, acc = i, 0
        acc += w
    out.append((lo, dim))
    return out

def prep(nn):
    data = d / f"CertB{nn}Data.lean"
    if not data.exists():
        src = (d / f"CertB{nn}.lean").read_text()
        cut = src.index(f"private def blkVec_{nn}_e0 ")
        head = src[:cut].rstrip("\n") + "\n"
        for name in ["def gramRowFn", "def gramInt", "lemma gramRowFn", "def denOne", "def Dbig"]:
            head = head.replace(f"private {name}_{nn}", f"{name}_{nn}")
        for name in ["FonesCol", "FbigCol"]:
            head = head.replace(f"private def {name}_{nn} (", f"def {name}_{nn} (")
        need(f"private def FonesCol_{nn}_0 " in head and f"\ndef FbigCol_{nn} (" in head,
             "unexpected layout of CertB" + nn)
        data.write_text(head + f"\nend {PRE}\n")
    dim = dim_of(nn)
    parts = partition(dim)
    L = [f"import {PRE}.CertB{nn}Data", f"open {PRE}", "",
         "def sl (lo hi : Nat) : String :=",
         f"  let rows := (List.finRange dim_{nn}).filter (fun i => lo ≤ i.1 && i.1 < hi)",
         f"  let v := accumBlockSplitRows dim_{nn} rows gramInt_{nn} denOne_{nn} FonesCol_{nn} Dbig_{nn} FbigCol_{nn}",
         '  " ".intercalate ((List.range 256).map (fun k => toString (v.getI k)))', ""]
    for k, (lo, hi) in enumerate(parts):
        L.append(f'#eval IO.println s!"SLICE {k} {lo} {hi} {{sl {lo} {hi}}}"')
    (evd / f"Eval{nn}.lean").write_text("\n".join(L) + "\n")
    print(nn, "dim", dim, "slices", parts)

def wrap(items, indent, width=100):
    lines, cur = [], indent
    for k, it in enumerate(items):
        piece = it + ("," if k + 1 < len(items) else "")
        if len(cur) + len(piece) + 1 > width and cur.strip():
            lines.append(cur.rstrip()); cur = indent
        cur += piece + " "
    lines.append(cur.rstrip())
    return lines

def entry(k, v):
    n, chunks = abs(v), []
    while True:
        n, r = divmod(n, 10 ** 80)
        chunks.append(r)
        if n == 0:
            break
    chunks.reverse()
    L = [f"  ({k}, (bigInt80 {'true' if v < 0 else 'false'} ["]
    L += [f"    {c}" + ("," if i + 1 < len(chunks) else "]))") for i, c in enumerate(chunks)]
    return L

def emit(nn):
    dim = dim_of(nn)
    slices = []
    for line in (evd / f"Eval{nn}.out").read_text().splitlines():
        if line.startswith("SLICE "):
            f = line.split()
            need(int(f[1]) == len(slices) and len(f) == 4 + 256,
                 f"Eval{nn}.out: bad SLICE line", len(slices))
            slices.append((int(f[2]), int(f[3]), [int(x) for x in f[4:]]))
    need([(lo, hi) for lo, hi, _ in slices] == partition(dim),
         f"Eval{nn}.out: slices do not match the row partition of block", nn)
    total = [sum(s[2][k] for s in slices) for k in range(256)]
    top = d / f"CertB{nn}.lean"
    src = top.read_text()
    staged = {}       # every output is built first; old files are replaced only at the end
    for k, (lo, hi, vec) in enumerate(slices):
        L = [f"import {PRE}.CertB{nn}Data", "", f"namespace {PRE}", "",
             f"def rows_{nn}_s{k} : List (Fin dim_{nn}) := ["]
        L += wrap([f"⟨{i}, by decide⟩" for i in range(lo, hi)], "  ") + ["]", ""]
        ents = [(i, v) for i, v in enumerate(vec) if v != 0]
        groups = [ents[i:i + PER_DEF] for i in range(0, len(ents), PER_DEF)] or [[]]
        for g, grp in enumerate(groups):
            L.append(f"private def sliceVec_{nn}_s{k}_e{g} : List (ℕ × Int) := [")
            for t, (i, v) in enumerate(grp):
                e = entry(i, v)
                if t + 1 < len(grp):
                    e[-1] += ","
                L += e
            L += ["]", ""]
        L += [f"def sliceVec_{nn}_s{k} : IVec 8 :=", "  ivecOfList ("]
        L += [("    " if g == 0 else "    ++ ") + f"sliceVec_{nn}_s{k}_e{g}" + (")" if g + 1 == len(groups) else "")
              for g in range(len(groups))]
        L += ["", "set_option maxRecDepth 16384 in", f"lemma sliceVec_{nn}_s{k}_eq :",
              f"    accumBlockSplitRows dim_{nn} rows_{nn}_s{k} gramInt_{nn}",
              f"      denOne_{nn} FonesCol_{nn} Dbig_{nn} FbigCol_{nn} = sliceVec_{nn}_s{k} := by",
              "  decide +kernel", "", f"end {PRE}", ""]
        staged[d / f"CertB{nn}S{k}.lean"] = "\n".join(L)
    n = len(slices)
    a = src.index(f"private lemma blkLens_{nn}_ok")
    b = src.index(f"blkLens_{nn}_ok.2\n", a) + len(f"blkLens_{nn}_ok.2\n")
    mid = src[a:b]
    mid = mid.replace(f"  rw [← blkVec_{nn}_eq]\n  exact block_sos_int_split_nonneg", "  have hnn := block_sos_int_split_nonneg")
    need("have hnn := block_sos_int_split_nonneg" in mid, "unexpected proof layout in CertB" + nn)
    app = re.search(r"  rw \[eval_accumBlockSplitRows_append.*?\] at hnn\n", src, re.S)
    app = app.group(0) if app else (
        f"  rw [eval_accumBlockSplitRows_append F H χ eds_{nn} legs_{nn} normDen_{nn} gramInt_{nn}\n"
        "    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn\n")
    def chain(indent):
        C = [f"{indent}IVec.add sliceVec_{nn}_s{k} (" for k in range(n - 1)]
        return C + [f"{indent}sliceVec_{nn}_s{n-1}" + ")" * (n - 1)]
    L = [f"import {PRE}.CertB{nn}S{k}" for k in range(n)] + ["", f"namespace {PRE}", ""]
    ents = [(i, v) for i, v in enumerate(total) if v != 0]
    groups = [ents[i:i + PER_DEF] for i in range(0, len(ents), PER_DEF)]
    for g, grp in enumerate(groups):
        L.append(f"private def blkVec_{nn}_e{g} : List (ℕ × Int) := [")
        for t, (i, v) in enumerate(grp):
            e = entry(i, v)
            if t + 1 < len(grp):
                e[-1] += ","
            L += e
        L += ["]", ""]
    L += [f"def blkVec_{nn} : IVec 8 :=", "  ivecOfList ("]
    L += [("    " if g == 0 else "    ++ ") + f"blkVec_{nn}_e{g}" + (")" if g + 1 == len(groups) else "")
          for g in range(len(groups))]
    L += ["", "set_option maxRecDepth 16384 in", f"private lemma blkVec_{nn}_sum :"]
    C = chain("    ")
    C[-1] += f" = blkVec_{nn} := by"
    L += C + ["  decide +kernel", "", f"private lemma rows_{nn}_concat :"]
    for k in range(n - 1):
        L.append(f"    (rows_{nn}_s{k} ++")
    L.append(f"    rows_{nn}_s{n-1}" + ")" * (n - 1) + f" = List.finRange dim_{nn} := by")
    L += ["  decide +kernel", ""]
    out = "\n".join(L) + "\n" + mid + f"  rw [← rows_{nn}_concat] at hnn\n" + app * (n - 1)
    out += "".join(f"  rw [sliceVec_{nn}_s{k}_eq] at hnn\n" for k in range(n))
    out += f"  rw [← blkVec_{nn}_sum]\n  simp only [IVec.eval_add]\n  exact hnn\n\nend {PRE}\n"
    for old in d.glob(f"CertB{nn}S*.lean"):
        old.unlink()
    for path, text in staged.items():
        path.write_text(text)
    top.write_text(out)
    print(nn, n, "slices; nonzero entries of the total:", sum(1 for t in total if t))

for nn in blocks:
    {"prep": prep, "emit": emit}[mode](nn)
