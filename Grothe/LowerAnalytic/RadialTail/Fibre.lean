import Grothe.LowerAnalytic.RadialTail.Angular
import Grothe.LowerAnalytic.RadialTail.Poisson

/-!
# Comparing the real test with the two complex phases

Keep the remote shift d fixed. Rotate the visible phase by the conjugate
phase of d to evaluate the separation and by the phase of d to evaluate
the real test. Each rotation preserves the moment conditions.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail.Angle

open MeasureTheory Real Table
open scoped ComplexConjugate

def visible (t : ℝ) (z : ℂ) : ℂ := (√(radial t) : ℂ)*z
def cost (w d : ℂ) : ℝ := separation (ph (w+d)) (ph (w-d))

private theorem rotate_cost {c : ℂ} (hc : ‖c‖ = 1) (w d : ℂ) :
    cost (c*w) (c*d) = cost w d := by
  have he (z : ℂ) : ph (c*z) = c*ph z := by
    rw [ph,ph,norm_mul,hc,one_mul,mul_div_assoc]
  rw [cost,cost,← mul_add,← mul_sub, he, he,separation,separation,
    ← mul_sub,norm_mul,hc,one_mul]

private theorem split_cost {d z : ℂ} (hd : d ≠ 0) (hz : ‖z‖ = 1)
    {t : ℝ} (ht : 0 < t) (hne : radial t ≠ ‖d‖^2) :
    cost (visible t z) d = response ((conj (ph d)*z)^2) (radial t/‖d‖^2) := by
  let c := conj (ph d)
  have hc : ‖c‖ = 1 := by rw [show c = conj (ph d) from rfl, Complex.norm_conj,ph_unit hd]
  have hw : c*d = ↑‖d‖ := by
    have hn : (↑‖d‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.mpr hd
    unfold c ph
    rw [map_div₀,Complex.conj_ofReal,div_mul_eq_mul_div,mul_comm,Complex.mul_conj']
    field_simp
  have hp : 0 ≤ radial t := by unfold radial radius; positivity
  have hx : c*visible t z = (√(radial t) : ℂ)*(c*z) := by unfold visible; ring
  have hy : ‖(√(radial t) : ℂ)*(c*z)‖^2 = radial t := by
    rw [norm_mul,norm_mul,hc,hz,one_mul,mul_one,Complex.norm_real,Real.norm_eq_abs,
      sq_abs,sq_sqrt hp]
  have ha : (√(radial t) : ℂ)*(c*z) + ↑‖d‖ ≠ 0 := by
    intro he
    rw [eq_neg_of_add_eq_zero_left he] at hy
    exact hne (by simpa using hy.symm)
  have hb : (√(radial t) : ℂ)*(c*z) - ↑‖d‖ ≠ 0 := by
    intro he
    rw [sub_eq_zero.mp he] at hy
    exact hne (by simpa using hy.symm)
  rw [← rotate_cost hc,hx,hw]
  have hh := normalized (norm_ne_zero_iff.mpr hd)
    (show ‖c*z‖ = 1 by rw [norm_mul,hc,hz,one_mul]) ha hb
  rw [sq_sqrt hp] at hh
  exact hh

variable {Ω Ξ : Type*} [MeasurableSpace Ω] [MeasurableSpace Ξ]
  {μ : Measure Ω} {ν : Measure Ξ} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν]
  {Z : Ω → ℂ} {T : Ξ → ℝ}

omit [IsProbabilityMeasure ν] in
private theorem isolated (hT : ∀ᵐ x ∂ν, 0 < T x) (hn : ∀ y, ∀ᵐ x ∂ν, T x ≠ y) (r : ℝ) :
    ∀ᵐ x ∂ν, radial (T x) ≠ r := by
  have h : StrictMonoOn radial (Set.Ioi 0) := by
    intro t ht u _ hu
    have ht' : 0 < t := ht
    have hu' := ht'.trans hu
    unfold radial radius
    exact (mul_lt_mul_of_pos_right hu
      (by positivity : 0 < (0.5585678+0.1428161*t)^2)).trans_le
      (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) (by gcongr) 2) hu'.le)
  by_cases he : ∃ t, 0 < t ∧ radial t = r
  · obtain ⟨t,ht,rfl⟩ := he
    filter_upwards [hT,hn t] with x hx hx'
    exact fun he ↦ hx' (h.injOn hx ht he)
  filter_upwards [hT] with x hx
  exact fun hf ↦ he ⟨_,hx,hf⟩

theorem fibre (hZ : Uniform μ Z)
    (hT : ∀ᵐ x ∂ν, 0 < T x) (hm : Measurable T)
    (hd : ∀ t, 0 ≤ t → mass ν T t = 1-exp (-t))
    (hn : ∀ y, ∀ᵐ x ∂ν, T x ≠ y) (d : ℂ) :
    (∫ u, score (d*Z u).re ∂μ) - 0.0001 ≤
      ∫ x, ∫ u, cost (visible (T x) (Z u)) d ∂μ ∂ν := by
  by_cases h : d = 0
  · subst d
    norm_num [score,fraction,cost,separation]
  rw [score_mean hZ]
  have hY := hZ.rotate (show ‖conj (ph d)‖ = 1 by rw [Complex.norm_conj,ph_unit h])
  refine (angular_bound hY hT hm hd hn (sq_pos_of_ne_zero (norm_ne_zero_iff.mpr h))).trans_eq ?_
  symm
  apply integral_congr_ae
  filter_upwards [hT,isolated hT hn (‖d‖^2)] with x hx hx'
  apply integral_congr_ae
  filter_upwards with u
  exact split_cost h (hZ.unit u) hx hx'

end Grothe.LowerAnalytic.RadialTail.Angle
