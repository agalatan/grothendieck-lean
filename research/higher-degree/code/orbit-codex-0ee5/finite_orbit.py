# research/higher-degree/code/orbit-codex-0ee5/finite_orbit.py
"""Generate the conditional Lean arithmetic for the bounded cubic mass proof."""

import contextlib
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import orbit
from finite_prism import emit_middle
from finite_bridge import BEGIN, MAIN, emit_tree, args, stein, require

HEADER = """-- handoff/OrbitLower.lean
import Std

/-! Conditional on the analytic and interval prices in the proof. -/
set_option maxHeartbeats 96000000
set_option maxRecDepth 32000
namespace Bridge

def H : Rat := 25/31
def C : Rat := 94/1953
def pi4 : Rat := 314159265358979323847/(4*10^20)
def E : Rat := 7564/10000
def w : Rat := 476/1000
def bound : Rat := 712933629/10^9
def five : Rat := 1000/1403-1/10^5
def mix (x a b : Rat) := (1-x)*a+x*b

theorem endpoints :
    0 < bound ∧ 1402655113075/(10^12 : Rat) < 1/bound ∧
    mix w E (4/5) = 7771536/10^7 ∧ w*(341/2500) = 649264/10^7 ∧
    mix w ((34/100)^2 + E*pi4) (1000/1403-3/10^5) < bound ∧
    (34/100 : Rat)^2 + (82/100 : Rat)^2 > pi4 ∧
    mix (63/325) (35/100) 1 = w ∧
    mix (113/375) (1/4) 1 = w ∧
    mix (113/375) (71301/10^5) five < bound ∧
    mix w (71310/10^5) five < bound ∧
    (69/100 : Rat)^2 + (6/10 : Rat)^2 > pi4 ∧
    (3/4 : Rat)^2 + (54/100 : Rat)^2 > pi4 := by decide +kernel
#print axioms endpoints

def v₀ : Rat := (1118/1000)*(360/1000)/(4/5)
def b₀ : Rat := 733/1000 + (15/100)*(341/2500+1/100)
theorem displaced :
    (7127/10000 : Rat) + (2*b₀-69/100-666/1000)*(24/1000)
      + (4/5)*max ((42/100-v₀)^2) ((58/100-v₀)^2) < 722/1000 := by decide +kernel
#print axioms displaced

def m : Rat := 119/100
def b₁ : Rat := 844/10000
def massTest (c p x : Rat) := m*x^2-b₁ ≤ 2*c*x-p
theorem mass :
    (m-1)*(666/1000)^2 ≤ b₁ ∧ pi4 < (887/1000)^2 ∧
    massTest (850/1000) (68870/10^5) (666/1000) ∧
    massTest (850/1000) (68870/10^5) (759/1000) ∧
    massTest (925/1000) (80278/10^5) (759/1000) ∧
    massTest (925/1000) (80278/10^5) (800/1000) ∧
    massTest (1025/1000) (96264/10^5) (800/1000) ∧
    massTest (1025/1000) (96264/10^5) (887/1000) := by
  unfold massTest
  decide +kernel
#print axioms mass
"""

CHECK = """
inductive Rect where
  | outside
  | splitT (p q : Rect)
  | splitU (p q : Rect)
  | leaf (i : Nat) (s P : Rat) (j : Nat) (z R x : Rat) (clip : Nat)

def verify (l : Rat) : Rect → Rat → Rat → Rat → Rat → Bool
  | .outside, a, _, c, _ => decide (pi4 < a^2+c^2)
  | .splitT p q, a,b,c,d =>
    verify l p a ((a+b)/2) c d && verify l q ((a+b)/2) b c d
  | .splitU p q, a,b,c,d =>
    verify l p a b c ((c+d)/2) && verify l q a b ((c+d)/2) d
  | .leaf i s P j z R x clip, a,b,c,d =>
    let e := mix l E (4/5)
    let h := l*(341/2500)
    let k := if clip = 1 then m else 1
    let A := (e-k*h)/(H-k*C)
    let δ := h-A*C
    let r := if clip = 1 then h/A else (h+δ)/A
    let fee := if clip = 1 then δ*b₁ else 0
    let p := plane (average i j s z x) (x*P+(1-x)*R) r
    let t := fun v => (1-h)*v^2-2*A*p.L*v
    let u := fun v => A*(p.k*v^2-2*p.v*v)
    let cost := h + fee + A*p.p + 2*(A*p.B)^2/(e+h)
      + max (t a) (t b) + max (u c) (u d)
    p.ok && decide (0 < h ∧ h < e ∧ e < 1 ∧ 0 < A ∧ A ≤ 1 ∧
      clip ≤ 1 ∧ 0 ≤ δ ∧ e-A*H = k*δ ∧ 0 ≤ x ∧ x ≤ 1 ∧ 0 ≤ s ∧ 0 ≤ z ∧
      1 ≤ i ∧ i ≤ 3 ∧ 1 ≤ j ∧ j ≤ 3 ∧
      ((l = w ∧ cost < bound) ∨ (l = 35/100 ∧ mix (63/325) cost (722/1000) < bound)))
"""


def emit(low, mid, high):
    print(HEADER)
    print(BEGIN[BEGIN.index("structure Gate") :].rstrip())
    for i in [1, 2, 3]:
        data, _ = stein.row(i)
        print(f"  | {i} => ⟨" + ", ".join(map(str, data[:2] + data[6:])) + "⟩")
    print("  | _ => ⟨0,0,0,0,0,0,0,0,0,0,0⟩")
    print(
        MAIN[: MAIN.index("inductive Rect")]
        + CHECK
        + MAIN[MAIN.index("inductive Band") :]
    )
    require(len(low) == 4)
    for i, log in enumerate(low):
        emit_tree(f"r{i}", "Rect", log)
    print("""theorem schur :
    verify w r0 (34/100) (666/1000) 0 (82/100) = true ∧
    verify w r1 (666/1000) (69/100) 0 (42/100) = true ∧
    verify (35/100) r2 (666/1000) (69/100) (42/100) (58/100) = true ∧
    verify w r3 (666/1000) (69/100) (58/100) (82/100) = true := by decide +kernel
#print axioms schur""")
    print(
        "def records : List Band := [\n  "
        + ",\n  ".join(".mk " + args(row) for row in high)
        + "]"
    )
    print("""theorem highBands : peaks records (81/100) = true := by decide +kernel
#print axioms highBands
end Bridge""")
    emit_middle(mid)


if __name__ == "__main__":
    with contextlib.redirect_stdout(sys.stderr):
        result = orbit.run()
    emit(*result)
