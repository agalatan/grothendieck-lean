# research/upper-channels/code/refit-codex-0ee5/finite.py
"""Emit a kernel check of all five sets of map and transfer inequalities."""

from pathlib import Path
import json

root = Path(__file__).resolve().parent
print("""-- handoff/Refit.lean
import Std

namespace Refit

def D : Nat := 10^15
def mass (a : List Int) : Nat := (a.map Int.natAbs).sum
def triples : List Nat → Bool
  | [c,s,h,d,e,f] => decide (c^2+s^2 = h^2 ∧ d^2+e^2 = f^2 ∧ 0 < h ∧ 0 < f)
  | _ => false

def contour (x r : Nat) : Bool :=
  let y := 10^5
  let d := 1000*y^3
  let a := r*x*y^2
  let b := (1000-r)*x^3
  decide (0 < r ∧ r < 1000 ∧ 0 < b ∧ b < a ∧ a < b+d ∧
    27*b*d + 8*a*b ≤ 3*a*d)

-- The contour majorant is (25/8)^2, and the next odd degree is 2*n+1.
def hardy (x n limit : Nat) : Bool :=
  let y := 10^5
  decide (x > y ∧ n > 0 ∧
    625^2*10^36*y^(4*n+2) < 64^2*limit^2*x^(4*n-2)*(x^4-y^4))

def costs (w : List Nat) (main tail limit : Nat) : Bool :=
  match w with
  | [a,b,c,d] =>
    decide (0 < a ∧ 0 < b ∧ 0 < c ∧ 0 < d ∧ a+b+c+d = D ∧
      a*28585964000 + b*main*1000 + (c+d)*(tail + 2*10^9) < limit*D)
  | _ => false

set_option maxHeartbeats 4000000
""")
for key, prices in json.loads((root / "prices.json").read_text()).items():
    x, main, tail, linear, loss, debt, target = prices
    data = json.loads((root / ("map.json" if key == "251" else f"map{key}.json")).read_text())
    rates = [data["first"], *data["r"]]
    print(f"""namespace N{key}
def P : List Int := {data["p_ints"]}
def Q : List Int := {data["q_ints"]}
def rates : List Nat := {rates}

theorem certificate :
    triples {data["cell_params"]} = true ∧ mass P ≤ D ∧ mass Q ≤ D ∧ Q.head? = some 0 ∧
    rates.all (contour {x}) = true ∧ hardy {x} {key} {tail} = true ∧
    costs {data["w_ints"]} {main} {tail} {debt} = true ∧
    (10:Nat)^30 + ({loss}+{debt})*{target} < {linear}*{target} := by decide +kernel
#print axioms certificate
end N{key}
""")
print("end Refit")
