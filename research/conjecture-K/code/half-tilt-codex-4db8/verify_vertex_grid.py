"""Replay interpolation and coverage using exact rational Bernstein controls.

Agent-ID: codex-4db8, task #1245.
Run python3 -IB verify_vertex_grid.py for all profiles. The independently checked
vertex inequalities are inputs here, just as in Vertex.grid_sound.
"""
import ast
import itertools
import math
import re
from functools import lru_cache as memo
from fractions import Fraction as Q
from pathlib import Path

if not __debug__:
    raise RuntimeError("Assertions required")

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / "tools" / "gen_cap_tables.py").is_file())
SRC = ROOT / "Grothe" / "LowerAnalytic"
PREFIX = HERE / "Panel" if (HERE / "PanelSixData.lean").exists() else SRC / "HalfTiltSectorPanel"
frames = (SRC / "HalfTiltSectorCoordinates.lean").read_text().split("def frame ", 1)[1]
frames = [tuple(map(Q, x.split(","))) for x in re.findall("⟨([^⟩]+)⟩", frames.split("def pair ", 1)[0])]
fits = (SRC / "HalfTiltODEPanels.lean").read_text()
fits = re.findall(r"⟨([0-9/]+), ([0-9/]+), [^,]+, [^,]+,\s+fitted \[([^\]]+)\],\s+fitted \[([^\]]+)\],\s+fitted \[([^\]]+)\]⟩", fits)
assert len(fits) == 45 and len(frames) == 3


def controls(p, l, h):
    # First expand f(l + (h-l)t), then change basis on [0,1].
    n = len(p) - 1
    a = [sum(p[j] * math.comb(j, k) * l ** (j-k) for j in range(k, n+1)) *
         (h-l) ** k / math.comb(n, k) for k in range(n+1)]
    return [sum(a[k] * math.comb(i, k) for k in range(i+1)) for i in range(n+1)]


@memo(None)
def horizontal(row, fit, l, h):
    assert 0 <= fit < 15 and 0 <= l < h <= 10
    lo, hi, *coeff = fits[row*15 + fit]
    assert Q(lo) <= l and h <= Q(hi)
    ea, eb, ec = frames[row][:3]
    b = [controls([Q(int(z), 2**72) for z in p.split(",")], l, h) for p in coeff]
    assert all(len(x) == 7 for x in b)
    return [(u, ea*v, eb*v+ec*r) for u, v, r in zip(*b)]


def edge(row, fit, l, h, s, m, left, right):
    assert left[:2] == (l, s) and right[:2] == (h, s)
    gaps = []
    for i, (u, v, r) in enumerate(horizontal(row, fit, l, h)):
        a, b, c = [((6-i)*x+i*y)/6 for x, y in zip(left[2:], right[2:])]
        # Taking the four corners is equivalent to subtracting the L1 norm.
        gaps.append(u+Q(999, 1000)*s*s-m-a-abs(s*v-b)-abs(s*r-c))
    assert min(gaps) >= 0, (row, fit, l, h, s, min(gaps))
    return min(gaps)/(s*s)


def verify(row):
    name = ["Six", "Seven", "Peak"][row]
    base = str(PREFIX) + name + "Data"
    vertices = []
    for f in sorted(Path(base).parent.glob(Path(base).name + "[0-9][0-9].lean")):
        for line in f.read_text().splitlines():
            if line.startswith("  ⟨"):
                w, s, kr, ka, tid, p, q, r, _ = line[3:].split(",", 8)
                vertices.append((Q(w), Q(s), *(Q(int(z), 2**36) for z in (p, q, r))))
    start = Q(0)
    count = 0
    worst = Q(1)
    bands = Path(base + ".lean").read_text().split(" : List Band := [", 1)[1]
    for b in bands.split("\n  ⟨")[1:]:
        hdr, *strips = b.split("\n    ⟨")
        fit, l, h, _ = hdr.split(",", 3)
        fit, l, h = int(fit), Q(l), Q(h)
        assert start == l and l < h
        c = Q("0.05")
        for spec in strips:
            d, pairs = spec.split(",", 1)
            d = Q(d)
            pairs = ast.literal_eval(pairs.split("⟩", 1)[0])
            assert c < d and len(pairs) > 1
            u = l
            for (i, j), (k, t) in itertools.pairwise(pairs):
                assert min(i, j, k, t) >= 0
                x, y, z, r = (vertices[a] for a in (i, j, k, t))
                v = r[0]
                m = (d-c)**2
                if c != Q("0.05"):
                    m /= 4
                    worst = min(worst, edge(row, fit, u, v, c, m, x, z))
                worst = min(worst, edge(row, fit, u, v, d, m, y, r))
                u = v
                count += 1
            assert u == h
            c = d
        assert c == Q("4.8")
        start = h
    assert start == Q("2.6")
    print(name, len(vertices), "vertices", count, "rectangles, minimum normalized gap", float(worst))


if __name__ == "__main__":
    for i in range(3):
        verify(i)
