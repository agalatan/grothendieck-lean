import Grothe.LowerAnalytic.RadialTail.Physical
import Grothe.LowerAnalytic.RadialTail.Marginal

/-!
# Phase separation for an independent circular cubic

Normalize its real part as a unit third Gaussian chaos with scale c. The
absolute-moment deficit and the mean separation are both evaluated on that
same input. No comparison identities are assumed.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open Real MeasureTheory MvPolynomial ProbabilityTheory Angle
open Grothe.LowerAnalytic.HalfTilt

private def peak : SliceParam := ⟨0.5585678,0.1428161,0⟩

private lemma peak_good : peak.Good := by decide +kernel

private lemma pointwise (x : ℝ) : Angle.score x = Test.reward x := by
  unfold Angle.score Angle.fraction Test.reward Probe.ratio
  norm_num

def absoluteDeficit {n : ℕ} (U : (Fin n → ℝ) → ℂ) (c : ℝ) :=
  π*c*((∫ x, ∫ z, |(field z).re/c+x| ∂gaussC ∂gaussianReal 0 1) -
    ∫ y, ∫ z, |(field z).re/c+(U y).re/c| ∂gaussC ∂stdGaussian n)

theorem circular_cubic {n : ℕ} {U : (Fin n → ℝ) → ℂ} {c : ℝ}
    (hm : Measurable U) (hc : 0 < c)
    (hr : ∀ a : ℂ, ‖a‖ = 1 → (stdGaussian n).map (fun y ↦ U y*a) = (stdGaussian n).map U)
    (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3*F))
    (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (he : (fun y ↦ (U y).re/c) =ᵐ[stdGaussian n] fun y ↦ eval y F) :
    0 ≤ absoluteDeficit U c ∧
    benchmark (2*c^2) - 0.0001 - 690*absoluteDeficit U c ≤
      ∫ p, separation (ph (field p.2+U p.1)) (ph (field p.2-U p.1))
        ∂(stdGaussian n).prod gaussC := by
  have ha : (peak.a:ℝ) = 0.5585678 := by norm_num [peak]
  have hb : (peak.b:ℝ) = 0.1428161 := by norm_num [peak]
  have hp (z : ℂ) : peak.coord z = (field z).re := by
    rw [SliceParam.coord,SliceParam.A,ha,hb,Complex.normSq_eq_norm_sq,field,Complex.mul_re]
    simp only [Complex.ofReal_re,Complex.ofReal_im,mul_zero,sub_zero]
    ring
  have hD : absoluteDeficit U c = RadialTail.gap peak c F := by
    unfold absoluteDeficit RadialTail.gap
    simp_rw [hp]
    congr 2
    exact integral_congr_ae (he.mono fun _ hy ↦
      congrArg (fun t ↦ ∫ z, |(field z).re/c+t| ∂gaussC) hy)
  have hj : (∫ y, Angle.score (U y).re ∂stdGaussian n) =
      ∫ y, Test.reward (c*eval y F) ∂stdGaussian n := by
    refine integral_congr_ae (he.mono fun y hy ↦ ?_)
    have hu : (U y).re = c*eval y F := ((div_eq_iff hc.ne').mp hy).trans (mul_comm _ _)
    exact (pointwise _).trans (congrArg Test.reward hu)
  obtain ⟨h₀,h₁⟩ := cubic_comparison F hF hn peak_good ha hb hc
  have hs := gaussian_separation hm hr
  rw [hj] at hs
  rw [hD,benchmark,ite_eq_right (by positivity : 2*c^2 ≠ 0)]
  refine ⟨h₀,?_⟩
  let f (p : (Fin n → ℝ) × ℂ) := cost (field p.2) (U p.1)
  have hi : Integrable f ((stdGaussian n).prod gaussC) := by
    have hmf : Measurable f := by unfold f cost field ph separation; fun_prop
    refine (integrable_const (1:ℝ)).mono' hmf.aestronglyMeasurable ?_
    filter_upwards with p
    have h : f p ∈ Set.Icc (0:ℝ) 1 := cost_range _ _
    rw [Real.norm_eq_abs,abs_of_nonneg h.1]
    exact h.2
  refine le_trans ?_ (integral_prod f hi).symm.le
  exact le_trans (by linarith only [h₁] :
    Probe.expectation (2*c^2) - 0.0001 - 690*RadialTail.gap peak c F ≤
      (∫ y, Test.reward (c*eval y F) ∂stdGaussian n) - 0.0001) hs

open scoped ComplexConjugate

/-- A support inequality for any measurable unimodular pair. The modulus price
is corrected by the absolute deficit of this very cubic. -/
theorem cubic_support {n : ℕ} {U : (Fin n → ℝ) → ℂ} {c α : ℝ}
    (hm : Measurable U) (hi : Integrable U (stdGaussian n)) (hc : 0 < c)
    (hr : ∀ a : ℂ, ‖a‖ = 1 → (stdGaussian n).map (fun y ↦ U y*a) = (stdGaussian n).map U)
    (F : MvPolynomial (Fin n) ℝ) (hF : ouL F = -(3*F))
    (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (he : (fun y ↦ (U y).re/c) =ᵐ[stdGaussian n] fun y ↦ eval y F)
    {f g : (Fin n → ℝ) × ℂ → ℂ} (hf : Measurable f) (hg : Measurable g)
    (hu : ∀ᵐ x ∂(stdGaussian n).prod gaussC, ‖f x‖ = 1)
    (hw : ∀ᵐ x ∂(stdGaussian n).prod gaussC, ‖g x‖ = 1)
    (hα : 0 ≤ α) (hα' : α ≤ 0.00144) :
    let μ := (stdGaussian n).prod gaussC
    let A (p : (Fin n → ℝ) × ℂ) := field p.2+U p.1
    let B (p : (Fin n → ℝ) × ℂ) := field p.2-U p.1
    (∫ p, (conj (A p)*f p).re+(conj (B p)*g p).re ∂μ) -
      α*(∫ p, separation (f p) (g p) ∂μ) ≤
      (∫ p, ‖A p‖+‖B p‖ ∂μ) + absoluteDeficit U c -
        α*(benchmark (2*c^2)-0.0001-α*3.18/4) := by
  obtain ⟨hd,hk⟩ := circular_cubic hm hc hr F hF hn he
  have ha := gaussian_trial hm hi
  have hb : TrialField ((stdGaussian n).prod gaussC) (fun p ↦ field p.2-U p.1) := by
    simpa only [Pi.neg_apply,sub_eq_add_neg] using gaussian_trial hm.neg hi.neg
  refine integral_support ha hb hf hg hu hw hα hα' (le_add_of_nonneg_right hd) ?_
  rw [add_sub_cancel_left]
  exact hk

end Grothe.LowerAnalytic.RadialTail
