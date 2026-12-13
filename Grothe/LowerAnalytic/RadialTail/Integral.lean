import Grothe.LowerAnalytic.RadialTail.Separation
import Grothe.LowerAnalytic.RadialTail.Mix
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex

/-!
# Integral support with a change of law

The two test fields may be dependent. Only their individual inverse moments
are needed for the perturbation error. The separation asserted of their phases
can be weaker than the Gaussian benchmark by a multiple of the modulus deficit.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory
open scoped ComplexConjugate

def ph (z : ℂ) : ℂ := z / ‖z‖

lemma ph_unit {z : ℂ} (hz : z ≠ 0) : ‖ph z‖ = 1 := by
  simp [ph, hz]

lemma ph_re {z : ℂ} (hz : z ≠ 0) (f : ℂ) :
    ‖z‖ * (conj (ph z) * f).re = (conj z * f).re := by
  have he : (‖z‖ : ℂ)*conj (ph z) = conj z := by
    have hn : (‖z‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.mpr hz
    rw [ph, map_div₀, Complex.conj_ofReal]
    field_simp
  rw [← Complex.re_ofReal_mul, ← mul_assoc, he]

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
variable {a b f g : Ω → ℂ}

theorem int_separation [IsFiniteMeasure μ] (hf : Measurable f) (hg : Measurable g)
    (hu : ∀ᵐ x ∂μ, ‖f x‖ = 1) (hv : ∀ᵐ x ∂μ, ‖g x‖ = 1) :
    Integrable (fun x ↦ separation (f x) (g x)) μ := by
  refine (integrable_const (1 : ℝ)).mono' (by unfold separation; fun_prop) ?_
  filter_upwards [hu,hv] with x hx hy
  have hh := norm_sub_le (f x) (g x)
  rw [hx,hy] at hh
  rw [separation, Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  linarith only [pow_le_pow_left₀ (norm_nonneg _) hh 2]

private lemma int_pair (ha : Measurable a) (hf : Measurable f)
    (hi : Integrable a μ) (hu : ∀ᵐ x ∂μ, ‖f x‖ = 1) :
    Integrable (fun x ↦ (conj (a x)*f x).re) μ := by
  refine hi.norm.mono' (by fun_prop) ?_
  filter_upwards [hu] with x hx
  rw [Real.norm_eq_abs]
  exact (Complex.abs_re_le_norm _).trans (by rw [norm_mul, Complex.norm_conj, hx, mul_one])

structure TrialField (μ : Measure Ω) (a : Ω → ℂ) : Prop where
  meas : Measurable a
  ne : ∀ᵐ x ∂μ, a x ≠ 0
  int : Integrable a μ
  inv : Integrable (fun x ↦ ‖a x‖⁻¹) μ
  bound : (∫ x, ‖a x‖⁻¹ ∂μ) ≤ 3.18

theorem integral_support [IsProbabilityMeasure μ] {c Y G : ℝ}
    (ha : TrialField μ a) (hb : TrialField μ b) (hf : Measurable f) (hg : Measurable g)
    (hu : ∀ᵐ x ∂μ, ‖f x‖ = 1) (hv : ∀ᵐ x ∂μ, ‖g x‖ = 1)
    (hc : 0 ≤ c) (hc' : c ≤ 0.00144)
    (hy : (∫ x, ‖a x‖ + ‖b x‖ ∂μ) ≤ Y)
    (hl : G - 0.0001 - 690*(Y - ∫ x, ‖a x‖ + ‖b x‖ ∂μ) ≤
      ∫ x, separation (ph (a x)) (ph (b x)) ∂μ) :
    (∫ x, (conj (a x)*f x).re + (conj (b x)*g x).re ∂μ) -
      c*(∫ x, separation (f x) (g x) ∂μ) ≤ Y - c*(G-0.0001-c*3.18/4) := by
  have h₁ := (int_pair ha.meas hf ha.int hu).add (int_pair hb.meas hg hb.int hv)
  have h₂ := int_separation hf hg hu hv
  have h₃ := ha.int.norm.add hb.int.norm
  have hm : Measurable ph := by unfold ph; fun_prop
  have h₄ := int_separation (hm.comp ha.meas) (hm.comp hb.meas)
    (ha.ne.mono fun _ hx ↦ ph_unit hx) (hb.ne.mono fun _ hx ↦ ph_unit hx)
  have h₅ := ha.inv.add hb.inv
  have hr := integral_mono_ae (h₁.sub (h₂.const_mul c))
    ((h₃.sub (h₄.const_mul c)).add (h₅.const_mul (c^2/8))) (by
      filter_upwards [ha.ne,hb.ne,hu,hv] with x hx hy hfx hgy
      have hh := priced_support (norm_pos_iff.mpr hx) (norm_pos_iff.mpr hy)
        hc hfx hgy (ph_unit hx) (ph_unit hy)
      rw [ph_re hx, ph_re hy] at hh
      exact hh)
  erw [integral_sub h₁ (h₂.const_mul c), integral_add (h₃.sub (h₄.const_mul c))
    (h₅.const_mul (c^2/8)), integral_sub h₃ (h₄.const_mul c),
    integral_const_mul, integral_const_mul, integral_const_mul,
    integral_add ha.inv hb.inv] at hr
  simp only [Pi.add_apply, Function.comp_apply] at hr
  linarith only [hr, law_absorption hc hc' (sub_nonneg.mpr hy) hl,
    mul_le_mul_of_nonneg_left (add_le_add ha.bound hb.bound) (sq_nonneg c)]

end Grothe.LowerAnalytic.RadialTail
