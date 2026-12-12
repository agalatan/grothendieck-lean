import Grothe.LowerAnalytic.CapTables
import Grothe.LowerAnalytic.RadialGame.Phase

/-!
# Integrating the two-frame bound

An annulus is parametrized by the squared radius. Its probability is
a difference of two exponentials. We use both enclosures of this
difference since the price on an annulus can be negative.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory Real

noncomputable section

def outside (u : ℝ) (z : ℂ) : ℝ := if u ≤ ‖z‖^2 then 1 else 0

theorem outside_int (u : ℝ) : Integrable (outside u) gaussC := by
  have hm : Measurable (outside u) :=
    measurable_const.ite (measurableSet_le measurable_const (by fun_prop)) measurable_const
  refine Integrable.mono' (integrable_const (1 : ℝ)) hm.aestronglyMeasurable ?_
  filter_upwards with z
  unfold outside
  split <;> simp

theorem outside_mass {u : ℝ} (hu : 0 ≤ u) :
    (∫ z, outside u z ∂gaussC) = exp (-u) := by
  rcases hu.eq_or_lt with rfl | hu
  · simp [outside]
  have hr := Real.sqrt_pos.mpr hu
  have he : outside u = tailInd (√u) := by
    funext z
    unfold outside tailInd
    simp only [Real.sqrt_le_iff, and_iff_right (norm_nonneg _)]
  rw [he]
  have h := integral_tail (fun _ => 1) measurable_const 0 hr
  simp only [pow_zero, mul_one, intervalIntegral.integral_const, smul_eq_mul] at h
  rw [h, show π⁻¹ * (∫ r in Set.Ioi (√u), r ^ (0+1 : ℕ) * exp (-r^2)) * (π - -π) =
      tailI (√u) 0 by rw [tailI_eq]; field_simp; ring]
  change CapTab.tailJ (√u) 1 = _
  rw [CapTab.tailJ_one hr, Real.sq_sqrt hu.le]

theorem outside_mul {G : ℂ → ℝ} (hi : Integrable G gaussC) (u : ℝ) :
    Integrable (fun z ↦ outside u z * G z) gaussC := by
  convert hi.indicator (measurableSet_le (measurable_const (a := u))
    (show Measurable (fun z : ℂ ↦ ‖z‖^2) by fun_prop)) using 1
  funext z
  simp [Set.indicator, outside]

theorem split_annulus {G : ℂ → ℝ} (hi : Integrable G gaussC) {u v B : ℝ}
    (hu : 0 ≤ u) (hv : u ≤ v)
    (h : ∀ᵐ z ∂gaussC, u ≤ ‖z‖^2 → ‖z‖^2 ≤ v → G z ≤ B) :
    (∫ z, outside u z * G z ∂gaussC) ≤ B*(exp (-u) - exp (-v)) +
      ∫ z, outside v z * G z ∂gaussC := by
  have hh : ∀ᵐ z ∂gaussC, outside u z * G z ≤
      B*(outside u z - outside v z) + outside v z * G z := by
    filter_upwards [h] with z hz
    unfold outside
    by_cases hzv : v ≤ ‖z‖^2
    · simp [hzv,hv.trans hzv]
    by_cases hzu : u ≤ ‖z‖^2
    · simpa [hzv,hzu] using hz hzu (le_of_not_ge hzv)
    · simp [hzv,hzu]
  have hd := (outside_int u).sub (outside_int v)
  have hc := integral_mono_ae (outside_mul hi u)
    ((hd.const_mul B).add (outside_mul hi v)) hh
  simp only [Pi.add_apply] at hc
  rw [integral_add (hd.const_mul B) (outside_mul hi v), integral_const_mul] at hc
  simpa only [Pi.sub_apply, integral_sub (outside_int u) (outside_int v), outside_mass hu,
    outside_mass (hu.trans hv)] using hc

/-- R is the squared norm of the visible linear-cubic polynomial. -/
def R (a b t : ℝ) := t*(a+b-b*t/2)^2

theorem radius_lower {u v t a b : ℝ} (hb : 0 ≤ b) (hu : 0 ≤ u) (hv : 0 ≤ a+b-b*v/2)
    (hl : u ≤ t) (hr : t ≤ v) :
    min (R a b u) (R a b v) ≤ R a b t := by
  have ht := hu.trans hl
  have ha : 0 ≤ a+b-b*t/2 := by linarith only [hv, mul_le_mul_of_nonneg_left hr hb]
  by_cases hm : 0 ≤ a+b-3*b*t/2
  · refine (min_le_left _ _).trans ?_
    have he : R a b t - R a b u =
        (t-u)*((a+b-b*t/2)*(a+b-3*b*t/2) +
         (b*(t-u)/2)*(2*(a+b-b*t/2)-b*u/2)) := by unfold R; ring
    have hg : 0 ≤ 2*(a+b-b*t/2)-b*u/2 := by
      linarith only [hm, ha, mul_le_mul_of_nonneg_left hl hb, mul_nonneg ht hb]
    apply sub_nonneg.mp
    rw [he]
    have := sub_nonneg.mpr hl
    positivity
  · refine (min_le_right _ _).trans ?_
    have he : R a b t - R a b v =
        (v-t)*((a+b-b*v/2)*(3*b*t/2-a-b)+
         (b*(v-t)/2)*((a+b-b*v/2)+t*b/2)) := by unfold R; ring
    have hpos : 0 ≤ 3*b*t/2-a-b := by linarith only [hm]
    apply sub_nonneg.mp
    rw [he]
    have := sub_nonneg.mpr hr
    positivity

end
end Grothe.LowerAnalytic.RadialGame
