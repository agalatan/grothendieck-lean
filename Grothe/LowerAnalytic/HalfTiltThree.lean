import Grothe.LowerAnalytic.HalfTiltPrices
import Mathlib.Analysis.Convex.Slope

/-!
# A derivative-free check of a one-dimensional peak

For a concave function which has dropped at two points equidistant
from the centre, each outer ray lies below the adjacent sample. Inside,
the secant on the opposite side bounds the increase from the centre.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Set

/-- Only three evaluations of the priced integral are needed. -/
structure ThreeValues (F : ℝ → ℝ) (x h C : ℝ) : Prop where
  left : F (x-h) ≤ F x
  right : F (x+h) ≤ F x
  left_cost : 2 * F x - F (x-h) ≤ C
  right_cost : 2 * F x - F (x+h) ≤ C

private lemma bend {F : ℝ → ℝ} (hc : ConcaveOn ℝ (Ici 0) F)
    {x y z : ℝ} (hx : 0 ≤ x) (hxy : x < y) (hyz : y < z) :
    (F z - F y) * (y-x) ≤ (F y - F x) * (z-y) :=
  (div_le_div_iff₀ (sub_pos.mpr hyz) (sub_pos.mpr hxy)).mp
    (hc.slope_anti_adjacent hx (hx.trans (hxy.trans hyz).le) hxy hyz)

theorem ThreeValues.bound {F : ℝ → ℝ} {x h C : ℝ} (ht : ThreeValues F x h C)
    (hc : ConcaveOn ℝ (Ici 0) F) (hh : 0 < h) (hx : 0 ≤ x-h) {v : ℝ} (hv : 0 ≤ v) :
    F v ≤ C := by
  obtain ⟨hl, hr, hcl, hcr⟩ := ht
  have hm : F x ≤ C := by linarith only [hl, hcl]
  have h₁ : x-h < x := by linarith
  have h₂ : x < x+h := by linarith
  rcases lt_or_ge v (x-h) with hlt | hlt
  · have hs := bend hc hv hlt h₁
    have hu := mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hlt.le)
    exact (sub_nonneg.mp (nonneg_of_mul_nonneg_left (hu.trans hs)
      (sub_pos.mpr h₁))).trans (hl.trans hm)
  rcases lt_or_ge (x+h) v with hgt | hgt
  · have hs := bend hc (hx.trans h₁.le) h₂ hgt
    have hu := mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hr) (sub_nonneg.mpr hgt.le)
    exact (sub_nonpos.mp (nonpos_of_mul_nonpos_left (hs.trans hu)
      (sub_pos.mpr h₂))).trans (hr.trans hm)
  rcases lt_trichotomy v x with hvx | rfl | hvx
  · apply le_of_mul_le_mul_right _ hh
    linarith only [bend hc hv hvx h₂, mul_nonneg (sub_nonneg.mpr hlt) (sub_nonneg.mpr hr),
      mul_le_mul_of_nonneg_right hcr hh.le]
  · exact hm
  · apply le_of_mul_le_mul_right _ hh
    linarith only [bend hc hx h₁ hvx, mul_nonneg (sub_nonneg.mpr hgt) (sub_nonneg.mpr hl),
      mul_le_mul_of_nonneg_right hcl hh.le]

/-- Mesh widths used by the independent three-value replay. -/
def Band.step (b : Band) : ℚ :=
  if b.lo < 847/1000 then 1/1000 else if b.lo < 4247/5000 then 1/2000
  else if b.lo < 1701/2000 then 1/3000 else if b.lo < 1717/2000 then 1/2000
  else 1/1000

private theorem signs :
    (bands.drop 12).all (fun b => decide (0 < b.step ∧ b.step ≤ b.tangent.x ∧
      b.tangent.low ≤ 0 ∧ 0 ≤ b.tangent.high)) = true := by
  decide +kernel

/-- The priced function is only sampled at the three specified arguments. -/
def Sampled (b : Band) (B : ℝ → ℝ) : Prop :=
  ThreeValues (fun v => B v - (b.scale : ℝ)/(7519/10000)*v) b.tangent.x b.step b.tangent.value

theorem tangent_of_samples {b : Band} (hb : b ∈ bands.drop 12) {B : ℝ → ℝ}
    (hc : ConcaveOn ℝ (Ici 0) B) (ht : Sampled b B)
    (he : 1 < b.stretch → B b.energy - (b.scale : ℝ)/(7519/10000)*b.energy ≤ riceEndpoint) :
    TangentEstimate b B := by
  obtain ⟨hh, hx, hl, hr⟩ := of_decide_eq_true (List.all_eq_true.mp signs b hb)
  have ha := scale_pos hb
  have hp : 0 ≤ (b.scale : ℝ)/(7519/10000) := by positivity
  have h : ConcaveOn ℝ (Ici 0) (fun v => B v - (b.scale : ℝ)/(7519/10000)*v) :=
    hc.sub ((convexOn_id (convex_Ici _)).smul hp)
  refine ⟨⟨0, by exact_mod_cast hl, by exact_mod_cast hr, ?_⟩, he⟩
  intro v hv _
  rw [zero_mul, add_zero]
  exact ThreeValues.bound ht h (by exact_mod_cast hh)
    (sub_nonneg.mpr (by exact_mod_cast hx)) hv

end Grothe.LowerAnalytic.HalfTilt
