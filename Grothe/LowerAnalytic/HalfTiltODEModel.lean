import Grothe.LowerAnalytic.HalfTiltODELift

/-!
# Clearing the three angular denominators

The reference and both linear coefficients share a positive denominator.
The transverse coefficient depends affinely on the square root of two,
so the model retains both rational endpoint numerators.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Grothe.Lower Set Real

def shiftNum : Coeff := [0,4]
def shiftDen : Coeff := [1,0,-1]

theorem val_shiftDen (r : ℝ) : val shiftDen r = 1-r^2 := by
  simp [shiftDen, sub_eq_add_neg, sq]

theorem val_shiftNum {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    val shiftNum r = val shiftDen r * shift r := by
  rw [val_shiftDen, shift, mul_div_cancel₀ _ (shift_pos hr).ne']
  simp [shiftNum, mul_comm]

def rootLo : ℚ := 6369051672525772 / 4503599627370496
def rootHi : ℚ := 6369051672525773 / 4503599627370496

theorem rootLo_le : (rootLo : ℝ) ≤ √2 := Real.le_sqrt_of_sq_le (by norm_num [rootLo])

theorem le_rootHi : √2 ≤ (rootHi : ℝ) := by
  rw [Real.sqrt_le_iff]
  norm_num [rootHi]

structure Model where
  den : Coeff
  c : Coeff
  a : Coeff
  bLo : Coeff
  bHi : Coeff

def aligned (p : Axis → Coeff) : Bool :=
  decide ((p .sin).length = (p .mass).length ∧ (p .cos).length = (p .mass).length ∧
    (p .second).length = (p .mass).length)

def model (ρ : ℚ) (p : Axis → Coeff) : Model :=
  let d := mul shiftDen shiftDen
  let u := scaleL 2 (mul shiftNum shiftDen)
  let c := lift .mass (p .mass)
  let s := lift .sin (p .sin)
  let x := lift .cos (p .cos)
  let y := lift .second (p .second)
  let b := fun t ↦ mul u (addLq (scaleL ρ s) (scaleL (-t) y))
  ⟨mul d (liftDen (p .mass).length),
    addLq (scaleL 2 (mul d c)) (scaleL 4 (mul (mul shiftNum shiftNum) s)),
    mul u (addLq s (scaleL (-1) x)), b rootLo, b rootHi⟩

theorem model_spec {p : Axis → Coeff} (ρ : ℚ) (ha : aligned p = true)
    {r : ℝ} (hr : r ∈ Ico (0 : ℝ) 1) :
    let F := fun j ↦ blend (moment j (shift r)) (p j) 0
    let m := model ρ p
    let d := val m.den r
    0 < d ∧
    val m.c r = d * (2*F .mass + 4*(shift r)^2*F .sin) ∧
    val m.a r = d * (2*shift r*(F .sin-F .cos)) ∧
    val m.bLo r = d * (2*shift r*((ρ : ℝ)*F .sin-rootLo*F .second)) ∧
    val m.bHi r = d * (2*shift r*((ρ : ℝ)*F .sin-rootHi*F .second)) := by
  rw [aligned, decide_eq_true_eq] at ha
  obtain ⟨hs,hx,hy⟩ := ha
  have hd : 0 < val shiftDen r := by rw [val_shiftDen]; exact shift_pos hr
  have hg := liftDen_pos r (p .mass).length
  simp only [model, val_mul, val_scale, val_add, val_lift hr, val_shiftNum hr, hs, hx, hy,
    Rat.cast_ofNat, Rat.cast_neg, Rat.cast_one]
  refine ⟨by positivity, ?_, ?_, ?_, ?_⟩ <;> ring

/-- Only the sign of the affine slope determines which endpoint is larger. -/
theorem interpolate_root {a b c d ε : ℝ}
    (h₁ : |a*(b-(rootLo : ℝ)*c)-d| ≤ ε) (h₂ : |a*(b-(rootHi : ℝ)*c)-d| ≤ ε) :
    |a*(b-√2*c)-d| ≤ ε := by
  obtain ⟨hl,hu⟩ := abs_le.mp h₁
  obtain ⟨hl',hu'⟩ := abs_le.mp h₂
  rcases le_total 0 (a*c) with h | h
  · exact abs_le.mpr ⟨by linarith only [hl', mul_le_mul_of_nonneg_right le_rootHi h],
      by linarith only [hu, mul_le_mul_of_nonneg_right rootLo_le h]⟩
  · exact abs_le.mpr ⟨by linarith only [hl, mul_le_mul_of_nonpos_right rootLo_le h],
      by linarith only [hu', mul_le_mul_of_nonpos_right le_rootHi h]⟩

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
