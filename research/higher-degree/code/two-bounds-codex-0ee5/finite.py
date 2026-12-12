# research/higher-degree/code/two-bounds-codex-0ee5/finite.py
"""Print a self-contained Lean replay of the finite arithmetic, conditional on the prices."""

import contextlib
import json
from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check import mixed, rice, stein, require, HERE, Q

PREAMBLE = """-- handoff/TwoBounds.lean
import Std

/-! Finite inequalities only. The analytic input prices are literals. -/
namespace TwoBounds

set_option maxHeartbeats 32000000
set_option maxRecDepth 32000

def E : Rat := 754/1000
def H : Rat := 25/31
def C : Rat := 94/1953
def peak : Rat := 7131435/10^7
def pi4 : Rat := 314159265358979323847/(4*10^20)
def cap (x : Rat) : Rat := (1-x)*peak+x*(1000/1403-4/10^7)
def rate (x : Rat) : Rat := (1-x)*E+x*4/5
def eta (x : Rat) : Rat := x*341/2500
def qm (a b l u : Rat) : Rat := max (a*l*l-2*b*l) (a*u*u-2*b*u)

def low (x l u L B R : Rat) : Bool :=
  let e := rate x
  let h := eta x
  let A := e/H
  let δ := A*C-h
  decide (0 < e ∧ e < H ∧ 0 < δ ∧ 0 ≤ 1-h-δ ∧
    h+δ+qm (1-h-δ) (A*L) l u+A*(R+1/10^11)+2*(A*B)^2/(e+h+δ) ≤ cap x)

def high (l u L B e₀ R m J : Rat) : Bool :=
  decide (l < u ∧ 0 < m ∧ 1/e₀+315/1000*max (m-1) 0 ≤ m/E ∧
    E^2*(pi4-l^2) ≤ m^2*R ∧ qm 1 (m*L) l u+m*J+2*(m*B)^2/E ≤ peak)

inductive Cover where
  | outside
  | splitT (p q : Cover)
  | splitU (p q : Cover)
  | leaf (L B s p h₀ T F a d c J r w P A γ : Rat)

def verify (e h bound : Rat) : Cover → Rat → Rat → Rat → Rat → Bool
  | .outside, l, _, v, _ => decide (pi4 < l^2 + v^2)
  | .splitT p q, l, u, v, w =>
    verify e h bound p l ((l+u)/2) v w && verify e h bound q ((l+u)/2) u v w
  | .splitU p q, l, u, v, w =>
    verify e h bound p l u v ((v+w)/2) && verify e h bound q l u ((v+w)/2) w
  | .leaf L B s p h₀ T F a d c J r w P A γ, l, u, v, x =>
    let δ := A*C-h
    let y := (e-A*H)/γ
    let m := max (γ/(752/1000)) ((1000/752-315/1000)/(1/γ-315/1000))
    let β := A*B+y*m*(1346442/10^7)+δ*F
    let cost := if h = 0 then 0 else δ^2*(d^2+2*c^2)/h
    let k := h+A*p+y*m*P+δ*(1+J)+cost+2*β^2/(e+h+δ*r)
    let t := A*L+y*m*(8129036/10^7)+δ*T
    decide (0 ≤ w ∧ w^2 ≤ 98/1000 ∧ 0 ≤ y ∧ 0 ≤ A ∧ A+y ≤ 1 ∧
      0 ≤ δ ∧ (0 < h ∨ (h = 0 ∧ d = 0 ∧ c = 0)) ∧
      (r = 0 ∨ (r = 1 ∧ T = 0 ∧ F = 0 ∧ a = 0 ∧ d = 0 ∧ c = 0 ∧ J = 0)) ∧
      0 < m ∧ 0 < γ ∧ 1000/752+315/1000*max (m-1) 0 ≤ m/γ ∧ A*H+y*γ = e ∧
      0 ≤ 1-h-δ*r ∧ 0 ≤ A*h₀+y*γ ∧
      k+qm (1-h-δ*r) t l u+qm (A*h₀+y*γ) (A*s+y*m*w+δ*a) v x ≤ bound)

def tails : Rat :=
  (170260256712*28585964+900274878205084*2813077+(60239863404362+39314998133842)*2)/10^30
def slope : Rat := (712010747720714267-194603002076)/10^18 - tails
theorem endpoints :
    1402302972456 / (10^12 : Rat) < 1 / cap (80/1000) ∧
    1402342395660 / (10^12 : Rat) < 1 / cap (132/1000) ∧
    71201055058030238 / (10^17 : Rat) < slope ∧
    1 / slope < 1404473570210 / (10^12 : Rat) := by decide +kernel

#print axioms endpoints
"""


def q(x):
    return "(" + str(x) + ")"


def args(xs):
    return " ".join(map(q, xs))


def tree(stream):
    item = next(stream)
    if item == "outside":
        return "(.outside)"
    if item in ("t", "u"):
        return (
            "(.split"
            + item.upper()
            + "\n  "
            + tree(stream)
            + "\n  "
            + tree(stream)
            + ")"
        )
    return "(.leaf " + args(item) + ")"


def emit():
    print(PREAMBLE)
    cells = json.loads((HERE / "high.json").read_text())
    cuts = [Q(a, 10**10) for a, *_ in cells] + [Q(887, 1000)]
    for j, ((_, i, d, v), l, u) in enumerate(zip(cells, cuts, cuts[1:])):
        m = Q(d, 10**8)
        J = rice.support(i, m, Q(v, 10**9))
        print(
            f"theorem peak{j} : high {args([l,u,*rice.ROW[i],m,J])} = true := by decide +kernel"
        )
    for n, r in [(80, 790), (132, 765)]:
        x, t = Q(n, 1000), Q(r, 1000)
        logs = ([], [])
        with contextlib.redirect_stdout(sys.stderr):
            mixed(x, t, logs)
        print(
            f"""theorem domain{n} : pi4 < (887/1000 : Rat)^2 ∧ pi4 < (705/1000 : Rat)^2+(54/100)^2 ∧
    eta {q(x)} + (1-eta {q(x)})*(26/100)^2 + rate {q(x)}*pi4 < cap {q(x)} := by decide +kernel"""
        )
        for i, l, u in [(1, 260, 500), (2, 500, 630), (3, 630, 705)]:
            line = (
                (stein.G / f"RowData{i:02}.lean")
                .read_text()
                .split(": Row :=")[1]
                .splitlines()[1]
            )
            L, B, _, _, _, R = [
                Q(int(a), int(b))
                for a, b in re.findall(r"\((-?\d+) : ℚ\) / (\d+)", line)
            ]
            print(
                f"theorem low{n}_{i} : low {args([x,Q(l,1000),Q(u,1000),L,B,R])} = true := by decide +kernel"
            )
        for j, log in enumerate(logs):
            a, b = (Q(705, 1000), t) if j == 0 else (t, Q(81, 100))
            z = q(x if j == 0 else 0)
            stream = iter(log)
            name = f"cover{n}_{j}"
            print("def " + name + " : Cover :=\n  " + tree(stream))
            require(next(stream, None) is None)
            print(
                f"theorem ok{n}_{j} : verify (rate {z}) (eta {z}) (cap {z}) {name} {q(a)} {q(b)} 0 (54/100) = true := by decide +kernel"
            )
            print(f"#print axioms ok{n}_{j}")
    print("end TwoBounds")


if __name__ == "__main__":
    emit()
