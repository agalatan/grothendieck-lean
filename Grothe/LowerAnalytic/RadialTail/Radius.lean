import Grothe.LowerAnalytic.RadialTail.Concavity
import Grothe.LowerAnalytic.RadialTail.Interpolation
import Mathlib.Analysis.Convex.SpecificFunctions.Basic

/-!
# From a visible Gaussian radius to an interval certificate

The radial map t ↦ t (a+b t)² is increasing and convex. Composing its inverse
with the exponential distribution function gives a concave distribution function.
The result below transfers two individual comparisons to every point in the gap.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Set Real

def radius (a b t : ℝ) : ℝ := t*(a+b*t)^2

variable {a b : ℝ}

private theorem radius_mono (ha : 0 < a) (hb : 0 ≤ b) :
    StrictMonoOn (radius a b) (Ici 0) := by
  intro t ht u _ h
  have ht' : 0 ≤ t := ht
  have hu := ht'.trans h.le
  unfold radius
  exact (mul_lt_mul_of_pos_right h (by positivity : 0 < (a+b*t)^2)).trans_le
    (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) (by gcongr) 2) hu)

private theorem radius_range (ha : 0 < a) (hb : 0 ≤ b) {s : ℝ} (hs : 0 ≤ s) :
    ∃ t, 0 ≤ t ∧ radius a b t = s := by
  have hm : 0 ≤ s/a^2 := by positivity
  have hu : s ≤ radius a b (s/a^2) := by
    calc
      _ = s/a^2 * a^2 := by field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ ha.le
        (le_add_of_nonneg_right (by positivity : 0 ≤ b*(s/a^2))) 2) hm
  obtain ⟨t, ht, he⟩ := intermediate_value_Icc hm
    (show ContinuousOn (radius a b) _ by unfold radius; fun_prop)
    (show s ∈ Icc (radius a b 0) (radius a b (s/a^2)) from ⟨by simpa [radius] using hs,hu⟩)
  exact ⟨t,ht.1,he⟩

private theorem radius_convex (ha : 0 < a) (hb : 0 ≤ b) :
    ConvexOn ℝ (Ici 0) (radius a b) := by
  refine ⟨convex_Ici _, ?_⟩
  intro t ht u hu α β hα hβ he
  let v := α*t+β*u
  have hv : 0 ≤ v := add_nonneg (mul_nonneg hα ht) (mul_nonneg hβ hu)
  have tangent (x : ℝ) (hx : 0 ≤ x) :
      radius a b v + (x-v)*((a+b*v)*(a+3*b*v)) ≤ radius a b x := by
    unfold radius
    linarith only [show 0 ≤ b*(x-v)^2*(2*a+b*(x+2*v)) by positivity]
  simp only [smul_eq_mul]
  change radius a b v ≤ _
  have h₀ : α*(t-v)+β*(u-v) = 0 := by
    rw [show α*(t-v)+β*(u-v) = v-(α+β)*v by dsimp [v]; ring,he,one_mul,sub_self]
  linarith only [congrArg (fun x ↦ x*radius a b v) he,
    congrArg (fun x ↦ x*((a+b*v)*(a+3*b*v))) h₀, mul_le_mul_of_nonneg_left (tangent t ht) hα,
    mul_le_mul_of_nonneg_left (tangent u hu) hβ]

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} {T : Ω → ℝ}

private theorem radius_mass (ha : 0 < a) (hb : 0 ≤ b) (hT : ∀ᵐ x ∂μ, 0 < T x)
    (hd : ∀ t, 0 ≤ t → mass μ T t = 1-exp (-t)) {v : ℝ} (hv : 0 ≤ v) :
    mass μ (radius a b ∘ T) (radius a b v) = 1-exp (-v) := by
  rw [← hd v hv]
  refine measureReal_congr ?_
  filter_upwards [hT] with x hx
  exact (radius_mono ha hb).le_iff_le hx.le hv

theorem concave_radius (ha : 0 < a) (hb : 0 ≤ b) (hT : ∀ᵐ x ∂μ, 0 < T x)
    (hd : ∀ t, 0 ≤ t → mass μ T t = 1-exp (-t)) [IsProbabilityMeasure μ] :
    ConcaveOn ℝ (Ioi 0) (mass μ (radius a b ∘ T)) := by
  refine ⟨convex_Ioi _, ?_⟩
  intro x hx y hy α β hα hβ he
  obtain ⟨t,ht,rfl⟩ := radius_range ha hb (le_of_lt hx)
  obtain ⟨u,hu,rfl⟩ := radius_range ha hb (le_of_lt hy)
  have hv := add_nonneg (mul_nonneg hα ht) (mul_nonneg hβ hu)
  have hh := (radius_convex ha hb).2 ht hu hα hβ he
  have hc := convexOn_exp.2 (mem_univ (-t)) (mem_univ (-u)) hα hβ he
  simp only [smul_eq_mul] at hh hc ⊢
  refine le_trans (b := mass μ (radius a b ∘ T) (radius a b (α*t+β*u))) ?_
    (measureReal_mono (fun _ hz ↦ le_trans hz hh))
  rw [radius_mass ha hb hT hd ht, radius_mass ha hb hT hd hu, radius_mass ha hb hT hd hv,
    neg_add, ← mul_neg, ← mul_neg]
  linarith only [he,hc]

/-- On a multiplicative grid, only the node comparisons require numerical estimates. -/
theorem between_nodes [IsProbabilityMeasure μ] (ha : 0 < a) (hb : 0 ≤ b)
    (hT : ∀ᵐ x ∂μ, 0 < T x) (hm : Measurable T)
    (hd : ∀ t, 0 ≤ t → mass μ T t = 1-exp (-t)) (hn : ∀ y, ∀ᵐ x ∂μ, T x ≠ y)
    {k : ℝ → ℝ} (hk : Antitone k) (hk' : ∀ x, k x ∈ Icc 0 1)
    {l s u : ℝ} (hl : 0 < l) (hs : l ≤ s) (hu : s ≤ u) (hu' : u ≤ 1.05*l)
    (h₁ : model l - 0.000025 ≤ ∫ x, k (radius a b (T x)/l) ∂μ)
    (h₂ : model u - 0.000025 ≤ ∫ x, k (radius a b (T x)/u) ∂μ) :
    model s - 0.0001 ≤ ∫ x, k (radius a b (T x)/s) ∂μ := by
  have hA : ∀ᵐ x ∂μ, 0 < (radius a b ∘ T) x := by
    filter_upwards [hT] with x hx
    dsimp only [Function.comp_apply, radius]
    positivity
  have he (r : ℝ) : ∀ᵐ x ∂μ, (radius a b ∘ T) x ≠ r := by
    rcases le_or_gt 0 r with h | h
    · obtain ⟨t,ht,rfl⟩ := radius_range ha hb h
      filter_upwards [hn t,hT] with x hx hx'
      exact fun he ↦ hx ((radius_mono ha hb).injOn hx'.le ht he)
    · exact hA.mono fun _ hx ↦ (h.trans hx).ne'
  have hc := concave_mean hA (by unfold radius; fun_prop) he (concave_radius ha hb hT hd) hk hk'
  obtain ⟨w, hw, hw', he'⟩ : ∃ w : ℝ, 0 ≤ w ∧ w ≤ 1 ∧ s = w*l+(1-w)*u := by
    rcases (hs.trans hu).eq_or_lt with h | h
    · exact ⟨0, le_rfl, zero_le_one, by linarith⟩
    have hh := sub_pos.mpr h
    refine ⟨(u-s)/(u-l), div_nonneg (sub_nonneg.mpr hu) hh.le,
      (div_le_one hh).mpr (by linarith), ?_⟩
    field_simp
    ring
  have hh := hc.2 (show l ∈ Ioi 0 from hl) (show u ∈ Ioi 0 from hl.trans_le (hs.trans hu))
    hw (sub_nonneg.mpr hw') (by ring)
  simp only [smul_eq_mul] at hh
  rw [← he'] at hh
  exact interpolate (K := fun w ↦ ∫ x, k (radius a b (T x)/w) ∂μ)
    hl hs hu hu' hw hw' he' hh h₁ h₂

end Grothe.LowerAnalytic.RadialTail.Angle
