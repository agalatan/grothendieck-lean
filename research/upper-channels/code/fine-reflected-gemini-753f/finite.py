# research/upper-channels/code/fine-reflected-gemini-753f/finite.py
"""Emit a standalone Lean 4 kernel check of the map, contour, Hardy-tail, and transfer arithmetic."""

import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from check import BUDGETS

data = json.loads((HERE / "map.json").read_text())


def ints(xs):
    return "[" + ",".join(map(str, xs)) + "]"


print("""-- handoff/FineReflected.lean
import Std

namespace FineReflected

set_option maxHeartbeats 8000000
def D : Nat := 10^15
def S : Nat := 10^18
def B : Nat := 2^58
def N : Nat := 1920
def K : Nat := 10000
def RDEN : Nat := 20000""")

for name, key in [
    ("P", "p_ints"),
    ("Q", "q_ints"),
    ("W", "w_ints"),
    ("params", "cell_params"),
]:
    print(f"def {name} : List Int := {ints(data[key])}")
print(f'def rates : List Nat := {ints([data["first"], *data["r"]])}')

b = BUDGETS
print(f"""
def mass (a : List Int) : Nat := (a.map Int.natAbs).sum
def triples : List Int → Bool
  | [c,s,h,d,e,f] => decide (c^2+s^2 = h^2 ∧ d^2+e^2 = f^2 ∧ 0 < c ∧ 0 < s ∧ 0 < h ∧ 0 < d ∧ 0 < e ∧ 0 < f)
  | _ => false

def nearMonomials : List Int → List Int → Bool
  | a::p, 0::c::q =>
    let u := (a - (D:Int)).natAbs + mass p
    let v := (c + (D:Int)).natAbs + mass q
    decide (40*N*u < 11*D ∧ 40*N*v < 33*D)
  | _, _ => false

theorem maps :
    triples params = true ∧ mass P ≤ D ∧ mass Q ≤ D ∧ Q.head? = some 0 ∧
    nearMonomials P Q = true ∧
    4 * (11:Nat)^14 * 10^13 < 20^14 * (List.range 14 |>.map Nat.succ).prod
    := by decide +kernel
#print axioms maps

def M : Nat := 555*160+2*160+555+161*555+N
def R : Nat := 18*(N+1)^2
def L : Nat := 1265*160+2*160+1265+161*1265+K

theorem transform :
    N*B*B + B/2 < 2^127 ∧
    N*160 ≤ 555^2 ∧ M < 182000 ∧ K*160 ≤ 1265^2 ∧
    3*(6*M+4*N+4*R+4*N*N)*S + 10^5*B < 2930429000*B ∧
    (3*13*L*2^32 + 82*K*K + 8*K^3)*S < 57000000*2^90 := by decide +kernel
#print axioms transform

-- Circle radius x/y, Gaussian weight exp(-(p/q)|z|^2), reflected rate r/RDEN.
def contour (x y p q r : Nat) : Bool :=
  let d := RDEN*y^3
  let a := r*x*y^2
  let c := (RDEN-r)*x^3
  decide (0 < r ∧ r < RDEN ∧ 0 < c ∧ c < a ∧ a < c+d ∧ q > p ∧ 0 < p ∧
    (q-p)*9*c*d + 4*p*a*c ≤ (q-p)*a*d)

def detPairOk (x y p1 q1 r1 p2 q2 r2 capNum : Nat) : Bool :=
  let d := RDEN*y^3
  let a1 := r1*x*y^2
  let c1 := (RDEN-r1)*x^3
  let a2 := r2*x*y^2
  let c2 := (RDEN-r2)*x^3
  let num1 := 2*q1^2*d^2
  let den1 := p1*((2*q1-p1)*d^2 + p1*(a1-c1)^2)
  let num2 := 2*q2^2*d^2
  let den2 := p2*((2*q2-p2)*d^2 + p2*(a2-c2)^2)
  decide (a1 > c1 ∧ a2 > c2 ∧ 10^6*num1*num2 < capNum*den1*den2)

theorem contours :
    rates = [19995,18580,18582] ∧
    contour 100050037 (10^8) 99 100 19995 = true ∧
    rates.tail.all (contour 100050037 (10^8) 1 2) = true ∧
    rates.tail.all (contour 118 100 4 100) = true ∧
    rates.tail.all (fun r => detPairOk 100050037 (10^8) 99 100 19995 1 2 r {b["refl_det_num"]}) = true ∧
    3*2*100^2*100 < 79*99*4*(2*100-4) := by decide +kernel
#print axioms contours

def smallTailOk (x y n detNum energyNum limit : Nat) : Bool :=
  decide ((detNum*energyNum)^2*y^(2*n) < limit^2*x^(2*n-4)*(x^4-y^4))

def largeTailOk (x y n deg rFast limit : Nat) : Bool :=
  let gNum := rFast*x*y^2 + (RDEN-rFast)*x^3
  let gDen := RDEN*y^3
  decide (79^2*S^2*gNum^(2*deg)*y^(2*n) < limit^2*gDen^(2*deg)*x^(2*n-4)*(x^4-y^4))

theorem reflected :
    smallTailOk 100050037 (10^8) (2*K+1) {b["refl_det_num"]} {b["refl_energy_num"]} {b["refl_res_tail"]} = true ∧
    largeTailOk 118 100 (2*K+1) 12000 19995 {b["refl_poly_tail"]} = true ∧
    {b["refl_res_tail"]} + {b["refl_poly_tail"]} < {b["refl_tail"]} := by decide +kernel
#print axioms reflected

def errors : List Int → Bool
  | [w0,w1,w2,w3] =>
    let errMain : Int := 2930429000
    let errRefl : Int := 57000000
    let auxTail : Int := 28585964000
    let qTail : Int := 942646057
    let rTail : Int := {b["refl_tail"]}
    decide (0 < w0 ∧ 0 < w1 ∧ 0 < w2 ∧ 0 < w3 ∧ w0+w1+w2+w3 = (D:Int) ∧
      w0*auxTail + w1*(qTail+errMain) + (w2+w3)*(rTail+errRefl) < {b["cost_ceil"]}*(D:Int))
  | _ => false

theorem mixture : errors W = true := by decide +kernel
#print axioms mixture

theorem transfer :
    {b["linear_floor"]} - {b["loss_ceil"]} - {b["cost_ceil"]} = ({b["slope_floor"]} : Nat) ∧
    10^30 < ({b["slope_floor"]} : Nat) * {b["upper_ceil"]} := by decide +kernel
#print axioms transfer

end FineReflected""")
