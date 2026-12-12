# research/higher-degree/code/bridge-codex-0ee5/finite_bridge.py
"""Emit a standalone Lean check. Run with python -IB, redirect stdout to handoff/Bridge.lean."""

import contextlib
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import replay
import kernel, finite
from finite import args, tree
from gates import stein, require

BEGIN = """-- handoff/Bridge.lean
import Std

/-! Conditional finite arithmetic. The analytic prices and quadrature bounds are inputs. -/
set_option maxHeartbeats 96000000
set_option maxRecDepth 32000
namespace Bridge

def H : Rat := 25/31
def C : Rat := 94/1953
def pi4 : Rat := 314159265358979323847/(4*10^20)
def E : Rat := 754/1000
def w : Rat := 48/100
def bound : Rat := 712943838/10^9
def five : Rat := 1000/1403-1/10^5
def slope : Rat := (712015520806073509-4741503868-12808473264)/10^18
def mix (x a b : Rat) := (1-x)*a+x*b

theorem endpoints :
    0 < slope ∧ 1/slope < 1404463800897/(10^12 : Rat) ∧
    0 < bound ∧ 1402635027753/(10^12 : Rat) < 1/bound ∧
    mix w ((34/100)^2 + E*pi4) (1000/1403-3/10^5) < bound ∧
    (34/100 : Rat)^2 + (82/100 : Rat)^2 > pi4 ∧
    mix (1/5) (35/100) 1 = w ∧
    mix (5/31) (38/100) 1 = w ∧
    mix (5/31) (71294/10^5) five < bound ∧
    mix w (71305/10^5) five < bound ∧
    (765/1000 : Rat)^2 + (54/100 : Rat)^2 > pi4 := by decide +kernel
#print axioms endpoints

def v₀ : Rat := (1118/1000)*(360/1000)/(4/5)
def b₀ : Rat := 733/1000 + (15/100)*(341/2500+1/100)
theorem displaced :
    (7127/10000 : Rat) + (2*b₀-69/100-67/100)/50
      + (4/5)*max ((42/100-v₀)^2) ((56/100-v₀)^2) < 722/1000 := by decide +kernel

structure Gate where
  L : Rat
  B : Rat
  a : Rat
  c : Rat
  d : Rat
  e : Rat
  f : Rat
  g : Rat
  x : Rat
  y : Rat
  z : Rat

def gate : Nat → Gate
"""

MAIN = """
structure Plane where
  ok : Bool
  L : Rat
  B : Rat
  k : Rat
  v : Rat
  p : Rat

def average (i j : Nat) (s z x : Rat) : Gate :=
  let u := gate i
  let v := gate j
  let avg := fun (a b : Rat) => x*a+(1-x)*b
  ⟨avg u.L v.L, avg u.B v.B, avg u.a v.a, avg u.c v.c, avg u.d v.d,
    avg u.e v.e, avg u.f v.f, avg u.g v.g,
    avg (s*(1+u.x)) (z*(1+v.x)), avg (s*u.y) (z*v.y), avg (s*u.z) (z*v.z)⟩

def plane (m : Gate) (P r : Rat) : Plane :=
  let e := m.e+r
  let g := m.g+r
  let det := e*g-m.f^2
  let f := fun (x y a b : Rat) => (g*x*a+e*y*b-m.f*(x*b+y*a))/det
  let k := H-m.a+f m.c m.d m.c m.d
  ⟨decide (0 < e ∧ 0 < det ∧ 0 ≤ k), m.L, m.B, k,
    m.x-f m.c m.d m.y m.z, P+f m.y m.z m.y m.z⟩

inductive Rect where
  | outside
  | splitT (p q : Rect)
  | splitU (p q : Rect)
  | leaf (i : Nat) (s P : Rat) (j : Nat) (z R x : Rat)

def verify (l : Rat) : Rect → Rat → Rat → Rat → Rat → Bool
  | .outside, a, _, c, _ => decide (pi4 < a^2+c^2)
  | .splitT p q, a,b,c,d =>
    verify l p a ((a+b)/2) c d && verify l q ((a+b)/2) b c d
  | .splitU p q, a,b,c,d =>
    verify l p a b c ((c+d)/2) && verify l q a b ((c+d)/2) d
  | .leaf i s P j z R x, a,b,c,d =>
    let e := mix l E (4/5)
    let h := l*(341/2500)
    let A := (e-h)/(H-C)
    let r := (2*h-A*C)/A
    let p := plane (average i j s z x) (x*P+(1-x)*R) r
    let t := fun v => (1-h)*v^2-2*A*p.L*v
    let u := fun v => A*(p.k*v^2-2*p.v*v)
    let cost := h + A*p.p + 2*(A*p.B)^2/(e+h)
      + max (t a) (t b) + max (u c) (u d)
    p.ok && decide (0 < h ∧ h < e ∧ e < 1 ∧ 0 < A ∧ A ≤ 1 ∧
      0 ≤ x ∧ x ≤ 1 ∧ A*C ≤ h ∧ 0 ≤ s ∧ 0 ≤ z ∧
      1 ≤ i ∧ i ≤ 3 ∧ 1 ≤ j ∧ j ≤ 3 ∧
      ((l = w ∧ cost < bound) ∨ (l = 35/100 ∧ mix (1/5) cost (722/1000) < bound)))

inductive Band where
  | mk (l r m L B e rad J g₀ g₁ : Rat)

def peaks : List Band → Rat → Bool
  | [], t => decide (pi4 < t^2)
  | .mk a b m L B e rad J g₀ g₁ :: rest, t =>
    let f := fun v => v^2-2*m*L*v+2*(m*B)^2/E+m*J
    decide (a = t ∧ a < b ∧ 0 < m ∧ 0 < e ∧
      1/e+315/1000*max (m-1) 0 ≤ m/E ∧ E^2*(pi4-a^2) ≤ m^2*rad ∧
      mix w (f a) g₀ < bound ∧ mix w (f b) g₁ < bound) && peaks rest b
"""


def emit_tree(name, typ, log):
    stream = iter(log)
    print("def " + name + " : " + typ + " :=\n  " + tree(stream))
    require(next(stream, None) is None)


def emit_bands(low, high, begin=BEGIN, main=MAIN):
    print(begin.rstrip())
    for i in [1, 2, 3]:
        data, _ = stein.row(i)
        print(f"  | {i} => ⟨" + ", ".join(map(str, data[:2] + data[6:])) + "⟩")
    print("  | _ => ⟨0,0,0,0,0,0,0,0,0,0,0⟩")
    print(main)
    require(len(low) == 4)
    for i, log in enumerate(low):
        emit_tree(f"r{i}", "Rect", log)
    print("""theorem schur :
    verify w r0 (34/100) (67/100) 0 (82/100) = true ∧
    verify w r1 (67/100) (69/100) 0 (42/100) = true ∧
    verify (35/100) r2 (67/100) (69/100) (42/100) (56/100) = true ∧
    verify w r3 (67/100) (69/100) (56/100) (82/100) = true := by decide +kernel
#print axioms schur""")
    print(
        "def records : List Band := [\n  "
        + ",\n  ".join(".mk " + args(row) for row in high)
        + "]"
    )
    print("""theorem highBands : peaks records (81/100) = true := by decide +kernel
#print axioms highBands
end Bridge""")


def emit(low, mid, high):
    emit_bands(low, high)
    # Use the same recursive checkers as in the two preceding certificates.
    source = kernel.SOURCE
    print(source[source.index("namespace Frozen") : source.index("def cap : Rat")])
    print("def cap : Rat := 71294/10^5")
    print(source[source.index("def t₀ : Rat") : source.index("def slope : Rat")])
    emit_tree("boxes", "Tree", mid[0])
    print(
        """theorem covered : verify boxes (69/100) t₀ 0 (6/10) = true := by decide +kernel
#print axioms covered
end Frozen"""
    )
    source = finite.PREAMBLE
    print(source[source.index("namespace TwoBounds") : source.index("def tails : Rat")])
    emit_tree("boxes", "Cover", mid[1])
    print(
        """theorem covered : verify E 0 (71305/10^5) boxes (765/1000) (81/100) 0 (54/100) = true := by decide +kernel
#print axioms covered
end TwoBounds"""
    )


if __name__ == "__main__":
    with contextlib.redirect_stdout(sys.stderr):
        result = replay.run()
    emit(*result)
