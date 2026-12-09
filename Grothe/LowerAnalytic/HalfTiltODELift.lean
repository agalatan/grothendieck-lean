import Grothe.LowerAnalytic.HalfTiltODEPanel
import Grothe.LowerAnalytic.HalfTiltODEMoments
import Grothe.LowerAnalytic.HalfTiltODEBlend

/-!
# Rational polynomials for the angular moments

The two running numerators already include the vertical factors `beta k`.
Their common denominator only depends on the number of terms processed.
At each step it acquires a factor `(2k+3)(1+r²)²`, independently of the
choice of angular weight. The last numerator accumulates the desired sum.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Grothe.Lower Set

inductive Axis where
  | mass
  | sin
  | cos
  | second

noncomputable def moment (j : Axis) (w : ℝ) (k : ℕ) : ℝ :=
  match j with
  | .mass => 2 * beta k * C w k
  | .sin => 2 * beta k * S w k
  | .cos => 2 * beta k * (C w k - S w k)
  | .second => 8 * beta k * (C w k - S w k) / (2*(k : ℝ)+3)

private def plusSq : Coeff := [1,0,1]
private def minusSq : Coeff := [1,0,-1]
private def fourSq : Coeff := [0,0,4]

private theorem plus_val (r : ℝ) : val plusSq r = 1+r^2 := by
  simp [plusSq, sq]

private theorem minus_val (r : ℝ) : val minusSq r = 1-r^2 := by
  simp [minusSq, sq, sub_eq_add_neg]

private theorem four_val (r : ℝ) : val fourSq r = 4*r^2 := by
  simp [fourSq]
  ring

private def raiseDen (k : ℕ) (p : Coeff) : Coeff :=
  scaleL (2*k+3) (mul (mul plusSq plusSq) p)

private theorem raise_val (k : ℕ) (p : Coeff) (r : ℝ) :
    val (raiseDen k p) r = (2*(k : ℝ)+3)*(1+r^2)^2*val p r := by
  rw [raiseDen, val_scale, val_mul, val_mul, plus_val]
  push_cast
  ring

def liftDen : ℕ → Coeff
  | 0 => scaleL 2 plusSq
  | k+1 => raiseDen k (liftDen k)

theorem liftDen_pos (r : ℝ) (n : ℕ) : 0 < val (liftDen n) r := by
  induction n with
  | zero =>
    rw [liftDen, val_scale, plus_val]
    positivity
  | succ k ih =>
    rw [liftDen, raise_val]
    positivity

private structure Pair where
  c : Coeff
  s : Coeff

private def seed : Pair := ⟨scaleL 2 minusSq, mul minusSq plusSq⟩

private def step (k : ℕ) (u : Pair) : Pair :=
  let v := addLq u.c (scaleL (2*k) u.s)
  ⟨addLq (scaleL (2*k+2) (mul (mul minusSq minusSq) u.c)) (mul fourSq v),
    mul (mul plusSq plusSq) v⟩

private def Valid (r : ℝ) (k : ℕ) (u : Pair) : Prop :=
  val u.c r = val (liftDen k) r * beta k * C (shift r) k ∧
  val u.s r = val (liftDen k) r * beta k * S (shift r) k

variable {r : ℝ}

private theorem seed_valid (hr : r ∈ Ico (0 : ℝ) 1) : Valid r 0 seed := by
  simp only [Valid, seed, liftDen, beta, C_shift hr, S_shift hr, val_scale, val_mul,
    plus_val, minus_val, Rat.cast_ofNat, Rat.cast_one]
  constructor
  · field_simp
  · ring

private theorem next_valid (hr : r ∈ Ico (0 : ℝ) 1) (k : ℕ) (u : Pair) (hu : Valid r k u) :
    Valid r (k+1) (step k u) := by
  have ht : val (addLq u.c (scaleL (2*k) u.s)) r =
      val (liftDen k) r * beta k * ((2*(k : ℝ)+2) * S (shift r) (k+1)) := by
    rw [val_add, val_scale, hu.1, hu.2, S_succ, mul_div_cancel₀ _ (by positivity)]
    push_cast
    ring
  unfold Valid step
  dsimp only
  constructor
  · rw [val_add, val_scale, val_mul, val_mul, minus_val, hu.1, val_mul, four_val, ht,
      liftDen, raise_val, beta, C_succ, ratio_shift_compl hr, ratio_shift hr]
    push_cast
    field_simp
  · rw [val_mul, val_mul, plus_val, ht, liftDen, raise_val, beta]
    push_cast
    field_simp

private def select (j : Axis) (k : ℕ) (u : Pair) : Coeff :=
  match j with
  | .mass => scaleL 2 u.c
  | .sin => scaleL 2 u.s
  | .cos => scaleL 2 (addLq u.c (scaleL (-1) u.s))
  | .second => scaleL (8/(2*k+3)) (addLq u.c (scaleL (-1) u.s))

private theorem select_val (j : Axis) (k : ℕ) (u : Pair) (hu : Valid r k u) :
    val (select j k u) r = val (liftDen k) r * moment j (shift r) k := by
  cases j <;> simp only [select, val_scale, val_add, hu.1, hu.2, moment] <;> push_cast <;> ring

private def run (j : Axis) : Coeff → ℕ → Pair → Coeff → Coeff
  | [], _, _, acc => acc
  | a :: p, k, u, acc =>
    run j p (k+1) (step k u) (raiseDen k (addLq acc (scaleL a (select j k u))))

private theorem run_val (hr : r ∈ Ico (0 : ℝ) 1) (j : Axis) (p : Coeff)
    (k : ℕ) (u : Pair) (acc : Coeff) (v : ℝ) (hu : Valid r k u)
    (hv : val acc r = val (liftDen k) r * v) :
    val (run j p k u acc) r =
      val (liftDen (k+p.length)) r * (v + blend (moment j (shift r)) p k) := by
  induction p generalizing k u acc v with
  | nil => simpa [run, blend] using hv
  | cons a p ih =>
    rw [run, ih (k+1) (step k u) _ (v+a*moment j (shift r) k) (next_valid hr k u hu)]
    · rw [List.length_cons, Nat.add_right_comm k 1, blend, Nat.add_assoc, add_assoc v]
    · rw [raise_val, val_add, val_scale, hv, select_val j k u hu, liftDen, raise_val]
      ring

def lift (j : Axis) (p : Coeff) : Coeff := run j p 0 seed []

theorem val_lift (hr : r ∈ Ico (0 : ℝ) 1) (j : Axis) (p : Coeff) :
    val (lift j p) r = val (liftDen p.length) r * blend (moment j (shift r)) p 0 := by
  simpa only [lift, Nat.zero_add, zero_add] using
    run_val hr j p 0 seed [] 0 (seed_valid hr) (by simp)

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
