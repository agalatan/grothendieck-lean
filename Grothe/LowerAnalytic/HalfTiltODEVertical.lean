import Mathlib.Analysis.SpecialFunctions.Sqrt
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Positivity

/-!
# Vertical moments of the radial basis

The primitive `y * √(4 / (4+v+y²))` has limit two at infinity. Multiplying
it by successive powers of the same rational function gives a recurrence
for all the remaining moments. The transverse moments follow by subtraction.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real MeasureTheory Filter Set
open scoped Topology

def beta : ℕ → ℚ
  | 0 => 1
  | k+1 => beta k * (2*k+2) / (2*k+3)

noncomputable section

def ratio (x : ℝ) : ℝ := 4 / (4+x)

def basis (v : ℝ) (k : ℕ) (y : ℝ) : ℝ :=
  √(ratio (v+y^2)) * ratio (v+y^2)^(k+1)

private def prim (v y : ℝ) := y * √(ratio (v+y^2))

variable {v : ℝ}

theorem ratio_pos {x : ℝ} (hx : 0 ≤ x) : 0 < ratio x := by
  unfold ratio
  positivity

theorem ratio_le_one {x : ℝ} (hx : 0 ≤ x) : ratio x ≤ 1 := by
  unfold ratio
  rw [div_le_one (by positivity)]
  exact le_add_of_nonneg_right hx

private theorem ratio_eq (hv : 0 ≤ v) (y : ℝ) :
    (4+v+y^2) * ratio (v+y^2) = 4 := by
  rw [ratio, add_assoc, mul_div_cancel₀ _ (by positivity)]

private theorem ratio_deriv (hv : 0 ≤ v) (y : ℝ) :
    HasDerivAt (fun x ↦ ratio (v+x^2)) (-y/2 * ratio (v+y^2)^2) y := by
  have hd := ((hasDerivAt_pow 2 y).const_add v).const_add 4
  refine ((hasDerivAt_const y (4 : ℝ)).fun_div hd (by dsimp; positivity)).congr_deriv ?_
  simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one, ratio]
  field_simp
  ring

private theorem prim_deriv (hv : 0 ≤ v) (y : ℝ) :
    HasDerivAt (prim v) ((4+v)/4 * basis v 0 y) y := by
  have hz : 0 < ratio (v+y^2) := ratio_pos (by positivity)
  have he : HasDerivAt (fun x ↦ √(ratio (v+x^2)))
      (-y/4 * √(ratio (v+y^2)) * ratio (v+y^2)) y := by
    refine ((ratio_deriv hv y).sqrt hz.ne').congr_deriv ?_
    rw [div_eq_iff (by positivity)]
    linear_combination y/2 * ratio (v+y^2) * sq_sqrt hz.le
  refine ((hasDerivAt_id' y).mul he).congr_deriv ?_
  simp only [basis, Nat.zero_add, pow_one]
  linear_combination -√(ratio (v+y^2))/4 * ratio_eq hv y

private theorem rec_deriv (hv : 0 ≤ v) (k : ℕ) (y : ℝ) :
    HasDerivAt (fun x ↦ prim v x * ratio (v+x^2)^(k+1))
      ((2*(k : ℝ)+3)*((4+v)/4) * basis v (k+1) y -
       (2*(k : ℝ)+2) * basis v k y) y := by
  refine ((prim_deriv hv y).mul ((ratio_deriv hv y).pow (k+1))).congr_deriv ?_
  simp only [prim, basis, Pi.pow_apply, Nat.cast_succ, Nat.add_sub_cancel, Nat.zero_add, pow_one]
  linear_combination -((k : ℝ)+1)/2 * √(ratio (v+y^2)) * ratio (v+y^2)^(k+1) *
    ratio_eq hv y

private theorem ratio_limit (hv : 0 ≤ v) :
    Tendsto (fun y : ℝ ↦ ratio (v+y^2)) atTop (𝓝 0) := by
  have hd : Tendsto (fun y : ℝ ↦ 4+(v+y^2)) atTop atTop :=
    tendsto_atTop_mono (fun y ↦ by linarith only [hv])
      (tendsto_pow_atTop (α := ℝ) (by decide : (2 : ℕ) ≠ 0))
  exact tendsto_const_nhds.div_atTop hd

private theorem prim_limit (hv : 0 ≤ v) : Tendsto (prim v) atTop (𝓝 2) := by
  have h : Tendsto (fun y : ℝ ↦ 4-(4+v)*ratio (v+y^2)) atTop (𝓝 4) := by
    simpa using ((ratio_limit hv).const_mul (4+v)).const_sub 4
  have hs : √(4 : ℝ) = 2 := by
    rw [show (4 : ℝ) = 2^2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hm := h.sqrt
  rw [hs] at hm
  refine hm.congr' ?_
  filter_upwards [eventually_ge_atTop (0 : ℝ)] with y hy
  have hz : 0 < ratio (v+y^2) := ratio_pos (by positivity)
  have he : 4-(4+v)*ratio (v+y^2) = (prim v y)^2 := by
    rw [prim, mul_pow, sq_sqrt hz.le]
    linear_combination -ratio_eq hv y
  rw [he, Real.sqrt_sq (by unfold prim; positivity)]

private theorem base (hv : 0 ≤ v) :
    IntegrableOn (basis v 0) (Ioi 0) ∧ (∫ y in Ioi (0 : ℝ), basis v 0 y) = 2*ratio v := by
  have hd := fun y (_ : y ∈ Ici (0 : ℝ)) ↦ prim_deriv hv y
  have hlim := prim_limit hv
  have hi := integrableOn_Ioi_deriv_of_nonneg' hd (fun y _ ↦ by
    have hz : 0 < ratio (v+y^2) := ratio_pos (by positivity)
    unfold basis
    positivity) hlim
  have he := integral_Ioi_of_hasDerivAt_of_tendsto' hd hi hlim
  have hu : 0 < (4+v)/4 := by positivity
  refine ⟨(integrable_const_mul_iff (isUnit_iff_ne_zero.mpr hu.ne') (basis v 0)).mp hi, ?_⟩
  rw [integral_const_mul, prim, zero_mul, sub_zero] at he
  apply mul_left_cancel₀ hu.ne'
  rw [he, ratio]
  field_simp

theorem vertical (hv : 0 ≤ v) (k : ℕ) :
    IntegrableOn (basis v k) (Ioi 0) ∧
    (∫ y in Ioi (0 : ℝ), basis v k y) = 2 * beta k * ratio v^(k+1) := by
  induction k with
  | zero => simpa [beta] using base hv
  | succ k ih =>
    obtain ⟨hi,he⟩ := ih
    have hj : IntegrableOn (basis v (k+1)) (Ioi 0) := by
      refine hi.mono' (by unfold basis ratio; fun_prop) ?_
      filter_upwards with y
      have hz : 0 < ratio (v+y^2) := ratio_pos (by positivity)
      unfold basis
      rw [Real.norm_of_nonneg (by positivity), pow_succ _ (k+1), ← mul_assoc]
      exact mul_le_of_le_one_right (by positivity) (ratio_le_one (by positivity))
    have hlim : Tendsto (fun y ↦ prim v y * ratio (v+y^2)^(k+1)) atTop (𝓝 0) := by
      simpa using (prim_limit hv).mul ((ratio_limit hv).pow (k+1))
    have ha := hj.const_mul ((2*(k : ℝ)+3)*((4+v)/4))
    have hb := hi.const_mul (2*(k : ℝ)+2)
    have hh := integral_Ioi_of_hasDerivAt_of_tendsto'
      (fun y (_ : y ∈ Ici (0 : ℝ)) ↦ rec_deriv hv k y) (ha.sub hb) hlim
    rw [integral_sub ha hb, integral_const_mul, integral_const_mul, he, prim,
      zero_mul, zero_mul, sub_zero] at hh
    refine ⟨hj, ?_⟩
    apply mul_left_cancel₀ (by positivity : (2*(k : ℝ)+3)*((4+v)/4) ≠ 0)
    rw [sub_eq_zero.mp hh, beta, pow_succ _ (k+1)]
    push_cast
    unfold ratio
    field_simp

theorem vertical_sq (hv : 0 ≤ v) (k : ℕ) :
    IntegrableOn (fun y ↦ y^2 * basis v (k+1) y) (Ioi 0) ∧
    (∫ y in Ioi (0 : ℝ), y^2 * basis v (k+1) y) =
      8 * beta k * ratio v^(k+1) / (2*(k : ℝ)+3) := by
  have he : (fun y ↦ y^2 * basis v (k+1) y) =
      (fun y ↦ 4 * basis v k y - (4+v) * basis v (k+1) y) := by
    funext y
    unfold basis
    linear_combination √(ratio (v+y^2)) * ratio (v+y^2)^(k+1) * ratio_eq hv y
  obtain ⟨hi,hu⟩ := vertical hv k
  obtain ⟨hj,hw⟩ := vertical hv (k+1)
  rw [he]
  refine ⟨(hi.const_mul 4).sub (hj.const_mul (4+v)), ?_⟩
  rw [integral_sub (hi.const_mul 4) (hj.const_mul (4+v)), integral_const_mul,
    integral_const_mul, hu, hw, beta, pow_succ _ (k+1)]
  push_cast
  unfold ratio
  field_simp
  ring

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
