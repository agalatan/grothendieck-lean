# research/upper-channels/code/prism-codex-0ee5/finite.py
"""Emit a kernel check of the integer budgets and transfer arithmetic."""

from pathlib import Path
import json

data = json.loads((Path(__file__).parent / "map.json").read_text())


def ints(xs):
    return "[" + ",".join(map(str, xs)) + "]"


print("""-- handoff/Prism.lean
import Std

namespace Prism

set_option maxHeartbeats 4000000
def D : Nat := 10^15
def B : Nat := 2^58
def N : Nat := 1450""")
for name, key in [
    ("P", "p_ints"),
    ("Q", "q_ints"),
    ("W", "w_ints"),
    ("params", "cell_params"),
]:
    print(f"def {name} : List Int := {ints(data[key])}")
print(f'def rates : List Nat := {ints([data["first"], *data["r"]])}')
print("""
def mass (a : List Int) : Nat := (a.map Int.natAbs).sum
def triples : List Int → Bool
  | [c,s,h,d,e,f] => decide (c^2+s^2 = h^2 ∧ d^2+e^2 = f^2 ∧ 0 < h ∧ 0 < f)
  | _ => false

def nearMonomials : List Int → List Int → Bool
  | a::p, 0::b::q =>
    let u := (a - (D:Int)).natAbs + mass p
    let v := (b + (D:Int)).natAbs + mass q
    decide (5*N*u < D ∧ 5*N*v < 3*D)
  | _, _ => false

theorem maps :
    triples params = true ∧ mass P ≤ D ∧ mass Q ≤ D ∧
    nearMonomials P Q = true ∧
    4 * (2:Nat)^14 * 10^13 < 5^14 * (List.range 14 |>.map Nat.succ).prod
    := by decide +kernel
#print axioms maps

def M : Nat := 500*160+2*160+500+161*500+N
def R : Nat := 18*(N+1)^2

theorem transform :
    N*160 ≤ 500^2 ∧ M < 170000 ∧
    3*(6*M+4*N+4*R+4*N*N)*10^13 + B < 2*10^4*B ∧
    (3*13*M*2^32 + 82*N*N + 8*N^3)*10^9 < 2*2^90 := by decide +kernel
#print axioms transform

-- Clear denominators in the two scalar contour inequalities.
def contour (r : Nat) : Bool :=
  let d := 1000*20000^3
  let a := r*20121*20000^2
  let b := (1000-r)*20121^3
  decide (0 < b ∧ b < a ∧ a < b+d ∧ 9*b*d+4*a*b ≤ a*d)

def tail : Nat := 1158617505290

theorem reflected :
    rates = [997,929,930] ∧ rates.all contour = true ∧
    64^2 * 10^36 * 20000^5802 <
      9^2 * tail^2 * 20121^5798 * (20121^4-20000^4) := by decide +kernel
#print axioms reflected

-- Costs in units of 10^-18. The two Cayley tails are analytic inputs.
def errors : List Int → Bool
  | [a,b,c,d] =>
    let err : Int := 2*10^9
    decide (0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧ a+b+c+d = (D:Int) ∧
      a*28585964000 + b*(114755612000+err) + (c+d)*((tail:Int)+err) <
      335191126889*(D:Int))
  | _ => false

theorem mixture : errors W = true := by decide +kernel
#print axioms mixture

theorem transfer :
    712079240090849692 - 120926303727 - 335191126889 = (712078783973419076 : Nat) ∧
    10^30 < (712078783973419076 : Nat) * 1404338989599 := by decide +kernel
#print axioms transfer

end Prism""")
