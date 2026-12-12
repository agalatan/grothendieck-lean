# research/higher-degree/code/beyond-codex-0ee5/kernel.py
"""Generate a standalone Lean check of the new rational cover and both endpoints."""

from pathlib import Path
import contextlib
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cover
from finite import args, tree

SOURCE = """-- handoff/Frozen.lean
import Std

/-! Finite inequalities only. The price bounds and quadrature outputs are inputs. -/
namespace Frozen

set_option maxHeartbeats 64000000
set_option maxRecDepth 32000

def H : Rat := 25/31
def C : Rat := 94/1953
def pi4 : Rat := 314159265358979323847/(4*10^20)
def w : Rat := 19/50
def e : Rat := 4/5
def n : Rat := 341/2500
def rate : Rat := (1-w)*(754/1000)+w*e
def price : Rat := w*n
def cap : Rat := (1-w)*(7131435/10^7)+w*(1000/1403-4/10^7)
def t₀ : Rat := 765/1000
def bA : Rat := -81155/10^6
def bB : Rat := -45661/10^6
def lo : Rat := 14142135623/10^10
def hi : Rat := 14142135624/10^10

def a₀ : Rat := 1/n-46/10
def a₂ : Rat := 1/e+1/n-275/100
def h₀ : Rat := (145/100-a₂*(6/10))/(a₀*a₂-1)
def h₂ : Rat := (a₀*(145/100)-6/10)/(a₀*a₂-1)

def small (l u L B R : Rat) : Bool :=
  let A := (rate-price)/(H-C)
  let f := fun t => price+(1-price)*t*t+A*(R-2*L*t)+2*(A*B)^2/(rate+price)
  decide (0 < A ∧ A ≤ 1 ∧ A*C ≤ price ∧ max (f l) (f u) ≤ cap)

inductive Tree where
  | outside
  | splitT (p q : Tree)
  | splitU (p q : Tree)
  | leaf (v G b cl ch a₅ T F a d c R J o L₃ B₃ s₃ P₃ k₃ L₄ B₄ s₄ P₄ k₄ x : Rat)

def verify : Tree → Rat → Rat → Rat → Rat → Bool
  | .outside, l, _, u, _ => decide (pi4 < l^2+u^2)
  | .splitT p q, l, r, u, v =>
    verify p l ((l+r)/2) u v && verify q ((l+r)/2) r u v
  | .splitU p q, l, r, u, v =>
    verify p l r u ((u+v)/2) && verify q l r ((u+v)/2) v
  | .leaf v G b cl ch a₅ T F a d c R J o L₃ B₃ s₃ P₃ k₃ L₄ B₄ s₄ P₄ k₄ x, l, r, u, z =>
    let A := (rate-e*o)/H
    let y := A-x
    let h := price-n*o
    let δ := A*C-h
    let D := rate-e*o+h
    let β := x*B₃+y*B₄+δ*F
    let k := x*k₃+y*k₄
    let cost := h+x*P₃+y*P₄+δ*(1+J)-2*δ*R*a₅/n+o*G
      - o*(e*v)^2*(bA^2+bB^2)/n + ((o*e*v*bA-δ*d)^2+(o*e*v*bB-δ*hi*c)^2)/price
    let f := fun t =>
      let S := (o*h₀*(t-t₀)+δ*R/n)/h₂
      (1-h)*t^2-2*(x*L₃+y*L₄+δ*T)*t-o*(t₀^2+2*b*(t-t₀))
        + 2*max (S*cl) (S*ch)+S^2*e/o+2*max ((β-e*lo*S/2)^2) ((β-e*hi*S/2)^2)/D
    let g := fun t => k*t^2-2*(x*s₃+y*s₄+δ*a)*t+o*e*(t-v)^2
    decide (0 < o ∧ o ≤ w ∧ 0 ≤ x ∧ 0 ≤ y ∧ A ≤ 1-o ∧ 0 ≤ δ ∧ 0 < D ∧
      R ≤ 0 ∧ 0 ≤ c ∧ 0 ≤ k ∧ 0 ≤ v ∧ cl ≤ ch ∧ r ≤ t₀ ∧ h ≤ 1 ∧
      cost + max (f l) (f r) + max (g u) (g z) ≤ cap)

theorem domain :
    0 < price ∧ price < rate ∧ rate < 1 ∧ lo > 0 ∧ lo^2 < 2 ∧ 2 < hi^2 ∧
    bB < 0 ∧ h₂ > 0 ∧ a₀*a₂ > 1 ∧
    price+(1-price)*(31/100)^2+(rate-price)*pi4 < cap ∧
    pi4 < (67/100 : Rat)^2+(6/10 : Rat)^2 := by decide +kernel

def slope : Rat := (712011817219727385-6237599049-2533365804)/10^18

theorem endpoints :
    cap = 500167395827/701500000000 ∧
    1402530444512/(10^12 : Rat) < 1/cap ∧
    0 < slope ∧ 1/slope < 1404471089010/(10^12 : Rat) := by decide +kernel
#print axioms endpoints
"""


def emit(tests, log):
    print(SOURCE)
    for i, record in enumerate(tests):
        print(f"theorem low{i+1} : small {args(record)} = true := by decide +kernel")
    stream = iter(log)
    print("def boxes : Tree :=\n  " + tree(stream))
    cover.require(next(stream, None) is None)
    print(
        "theorem covered : verify boxes (67/100) t₀ 0 (6/10) = true := by decide +kernel"
    )
    print("#print axioms covered\nend Frozen")


if __name__ == "__main__":
    with contextlib.redirect_stdout(sys.stderr):
        tests, log = cover.run()
    emit(tests, log)
