# research/upper-channels/code/orbit-codex-0ee5/finite.py
"""Emit a kernel check of the integer budgets and transfer arithmetic."""

from pathlib import Path
import json

data = json.loads((Path(__file__).parent / "map.json").read_text())


def ints(xs):
    return "[" + ",".join(map(str, xs)) + "]"


print("""-- handoff/Orbit.lean
import Std

namespace Orbit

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
def K : Nat := 2500
def L : Nat := 640*160+2*160+640+161*640+K

theorem transform :
    N*160 ≤ 500^2 ∧ M < 170000 ∧ K*160 ≤ 640^2 ∧
    3*(6*M+4*N+4*R+4*N*N)*10^13 + B < 2*10^4*B ∧
    (3*13*L*2^32 + 82*K*K + 8*K^3)*10^9 < 2*2^90 := by decide +kernel
#print axioms transform

-- Radius x/y, Gaussian density exp(-(p/q)|z|²).
def contour (x y p q r : Nat) : Bool :=
  let d := 1000*y^3
  let a := r*x*y^2
  let b := (1000-r)*x^3
  decide (0 < b ∧ b < a ∧ a < b+d ∧ q > p ∧
    (q-p)*9*b*d + 4*p*a*b ≤ (q-p)*a*d)

def tail : Nat := 169269097572

theorem contours :
    rates = [999,928,929,930] ∧ contour 501 500 19 20 999 = true ∧
    rates.tail.all (contour 501 500 1 2) = true ∧
    rates.tail.all (contour 103 100 2 5) = true ∧
    800*8 < (6:Nat)*399*3 ∧ 3*25*20 < (10:Nat)*8*19 := by decide +kernel
#print axioms contours

def checkTail (x y n num den limit : Nat) : Bool :=
  decide (num^2*10^38*y^(2*n) < den^2*limit^2*x^(2*n-4)*(x^4-y^4))

theorem reflected :
    checkTail 501 500 (2*K+1) (6*55) (10^6) (10*tail-1) = true ∧
    checkTail 103 100 (2*K+1-3*800) 10 1 1 = true := by decide +kernel
#print axioms reflected

def errors : List Int → Bool
  | [a,b,c,d,e] =>
    let err : Int := 2*10^9
    decide (0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧ 0 < e ∧ a+b+c+d+e = (D:Int) ∧
      a*28585964000 + b*(149584648000+err) + (c+d+e)*((tail:Int)+err) <
      155798843849*(D:Int))
  | _ => false

theorem mixture : errors W = true := by decide +kernel
#print axioms mixture

theorem transfer :
    712082661404448021 - 250050921633 - 155798843849 = (712082255554682539 : Nat) ∧
    10^30 < (712082255554682539 : Nat) * 1404332143091 := by decide +kernel
#print axioms transfer

end Orbit""")
