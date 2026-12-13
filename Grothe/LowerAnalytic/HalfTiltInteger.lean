import Grothe.LowerAnalytic.HalfTiltEval
import Grothe.LowerAnalytic.HalfTiltWeighted

/-!
# Exact rational intervals for the Rice samples

The only rounding inside the tensor rule comes from the fixed-point
exponential. The two outer factors enclose 144/√π. The additive
allowance covers truncation, quadrature and exponential rounding.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

def encode (x : ℚ) : ℕ := (x * paramDen).num.toNat

def validPrice (l b v : ℚ) : Prop :=
  1/2 ≤ l-2*b ∧ l-2*b ≤ 3/5 ∧ 0 ≤ b ∧ b ≤ 3/20 ∧ 0 < v ∧ v ≤ 1/10 ∧
  (encode (l-2*b) : ℚ) / paramDen = l-2*b ∧ (encode b : ℚ) / paramDen = b ∧
  (encode v : ℚ) / paramDen = v

instance (l b v : ℚ) : Decidable (validPrice l b v) := by
  unfold validPrice
  infer_instance

def gridNum (a b v : ℕ) : ℕ :=
  weighted 10 fun y => weighted 20 fun x => valueNum a b v x y

def gridDen : ℕ := 10*2^52*(20*2^52*valueDen)

def estimate (l b v : ℚ) : ℚ :=
  (gridNum (encode (l-2*b)) (encode b) (encode v) : ℚ) / gridDen

def enclosure (l b v : ℚ) : ℚ × ℚ :=
  let r := estimate l b v
  (81.243300030876 * r - 26/10^13, 81.243300030877 * r + 26/10^13)

def lowerPrice (l b v : ℚ) : ℚ := (enclosure l b v).1
def upperPrice (l b v : ℚ) : ℚ := (enclosure l b v).2

private lemma axis_eq {n : ℕ} (hn : 60 / n * n = 60) (i : Fin n) (j : Fin 15) :
    (axisPoint i j : ℝ) / coordDen = panelPoint n i (node j) := by
  simp only [coordDen, Nat.cast_mul, Nat.cast_pow, Nat.cast_ofNat]
  exact axisPoint_eq hn i j

private lemma axis_le {n : ℕ} (hn : 60 / n * n = 60) (i : Fin n) (j : Fin 15) :
    (axisPoint i j : ℝ) / coordDen ≤ 6 := by
  rw [axis_eq hn]
  exact (panelPoint_mem i (by exact_mod_cast node_abs_le j)).2

theorem grid_error {a b v : ℕ} {A B V : ℝ} (h : Window A B V)
    (ha : (a:ℝ)/paramDen = A) (hb : (b:ℝ)/paramDen = B) (hv : (v:ℝ)/paramDen = V) :
    |(gridNum a b v : ℝ) / gridDen - rule 10 (fun y =>
      rule 20 (fun x => densityKernel A B V x y))| ≤ 3 / 10^15 := by
  unfold gridNum gridDen
  refine weighted_error (by decide : 0 < 10) fun i j => ?_
  refine weighted_error (by decide : 0 < 20) fun k m => ?_
  have h₀ := valueNum_error a b v (axisPoint k m) (axisPoint i j) (ha.trans_le h.ha')
    (hb.trans_le h.hb') (hv.trans_le h.hv') (axis_le (by decide) k m) (axis_le (by decide) i j)
  rwa [ha, hb, hv, axis_eq (by decide : 60 / 20 * 20 = (60:ℕ)),
    axis_eq (by decide : 60 / 10 * 10 = (60:ℕ))] at h₀

end Grothe.LowerAnalytic.HalfTilt
