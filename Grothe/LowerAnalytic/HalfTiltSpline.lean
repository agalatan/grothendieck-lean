import Grothe.LowerAnalytic.HalfTiltStein
import Mathlib.MeasureTheory.Integral.Prod

/-!
# Conditioning the Row 6 correction on the auxiliary normal

The radial argument is an independent nonnegative shift plus u N²/2.
A finite set of exceptional points in the argument has a finite preimage
on each real line. The proof allows any continuous test that is smooth
off those points and vanishes with its derivative above the cutoff.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Real Set

noncomputable section

structure Correction where
  J : ℝ → ℝ
  J' : ℝ → ℝ
  knots : Set ℝ
  finite : knots.Finite
  continuous : Continuous J
  deriv : ∀ t ∉ knots, HasDerivAt J (J' t) t
  cutoff : ∀ t, 32 ≤ t → J t = 0 ∧ J' t = 0

def radialArg (u t x : ℝ) : ℝ := t + u / 2 * x^2

private lemma finite_preimage {u : ℝ} (hu : 0 < u) (t : ℝ) (s : Set ℝ) (hs : s.Finite) :
    (radialArg u t ⁻¹' s).Finite := by
  let f (z : ℝ) := √((z-t)*2/u)
  refine ((hs.image f).union (hs.image fun z => -f z)).subset ?_
  intro x hx
  have he : f (radialArg u t x) = |x| := by
    unfold f radialArg
    rw [show (t + u / 2 * x^2 - t)*2/u = x^2 by field_simp; ring, Real.sqrt_sq_eq_abs]
  rcases le_total 0 x with hp | hp
  · exact Or.inl ⟨_, hx, he.trans (abs_of_nonneg hp)⟩
  · exact Or.inr ⟨_, hx, by change -f (radialArg u t x) = x; rw [he, abs_of_nonpos hp, neg_neg]⟩

private lemma outside {u t x : ℝ} (hu : 0 < u) (ht : 0 ≤ t) (hx : √(64/u) ≤ |x|) :
    32 ≤ radialArg u t x := by
  have h := (Real.sqrt_le_iff.mp hx).2
  rw [sq_abs, div_le_iff₀ hu] at h
  unfold radialArg
  linarith

theorem Correction.stein (j : Correction) {u t : ℝ} (hu : 0 < u) (ht : 0 ≤ t)
    (hi : Integrable (fun x => j.J (radialArg u t x) -
      x^2*(j.J (radialArg u t x) - u*j.J' (radialArg u t x))) (gaussianReal 0 1)) :
    (∫ x, j.J (radialArg u t x) -
      x^2*(j.J (radialArg u t x) - u*j.J' (radialArg u t x)) ∂gaussianReal 0 1) = 0 := by
  let r := radialArg u t
  let F (x : ℝ) := x * j.J (r x)
  let g (x : ℝ) := j.J (r x) + u*x^2*j.J' (r x)
  have he : (fun x => j.J (radialArg u t x) -
      x^2*(j.J (radialArg u t x) - u*j.J' (radialArg u t x))) =
      fun x => g x - x * F x := by
    funext x
    unfold F g r
    ring
  rw [he] at hi ⊢
  have hc : Continuous F := continuous_id.mul (j.continuous.comp (by unfold r radialArg; fun_prop))
  refine gaussian_finite_knots hc hi _ (finite_preimage hu t _ j.finite) ?_
    (show 0 < √(64/u) by positivity) ?_ ?_
  · intro x hx
    have hr : HasDerivAt r (u*x) x := by
      convert (((hasDerivAt_pow 2 x).const_mul (u/2)).const_add t) using 1
      · rfl
      · norm_num
        ring
    have h := (hasDerivAt_id' x).mul ((j.deriv (r x) hx).comp x hr)
    convert h using 1
    · rfl
    · unfold g
      simp only [Function.comp_apply, one_mul]
      ring
  · intro x hx
    unfold F r
    rw [(j.cutoff _ (outside hu ht hx)).1, mul_zero]
  · intro x hx
    obtain ⟨h₁, h₂⟩ := j.cutoff _ (outside hu ht hx)
    unfold g r
    rw [h₁, h₂, mul_zero, add_zero]

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]

def noiseArg (u : ℝ) (t : Ω → ℝ) (p : Ω × ℝ) : ℝ := radialArg u (t p.1) p.2

omit [IsFiniteMeasure μ] in
theorem Correction.avoid (j : Correction) {u : ℝ} (hu : 0 < u) {t : Ω → ℝ}
    (ht : Measurable t) :
    ∀ᵐ p ∂μ.prod (gaussianReal 0 1), noiseArg u t p ∉ j.knots := by
  have : NullSingletonClass (gaussianReal 0 1) := nullSingletonClass_gaussianReal one_ne_zero
  have hm : Measurable (noiseArg u t) := by unfold noiseArg radialArg; fun_prop
  rw [Measure.ae_prod_iff_ae_ae (p := fun p => noiseArg u t p ∉ j.knots)
    (j.finite.measurableSet.preimage hm).compl]
  refine Filter.Eventually.of_forall fun x => ?_
  rw [ae_iff]
  simpa only [not_not, noiseArg, preimage, mem_ofPred_eq] using
    (finite_preimage hu (t x) _ j.finite).measure_zero (gaussianReal 0 1)

theorem Correction.average (j : Correction) {u : ℝ} (hu : 0 < u) {t : Ω → ℝ}
    (ht : ∀ x, 0 ≤ t x)
    (hN : Integrable (fun p => p.2^2 * (j.J (noiseArg u t p) - u * j.J' (noiseArg u t p)))
      (μ.prod (gaussianReal 0 1)))
    (hH : Integrable (fun p => j.J (noiseArg u t p)) (μ.prod (gaussianReal 0 1))) :
    (∫ p, p.2^2 * (j.J (noiseArg u t p) - u * j.J' (noiseArg u t p))
      ∂μ.prod (gaussianReal 0 1)) =
    ∫ p, j.J (noiseArg u t p) ∂μ.prod (gaussianReal 0 1) := by
  have hi := hH.sub' hN
  rw [eq_comm, ← sub_eq_zero, ← integral_sub hH hN, integral_prod _ hi]
  refine integral_eq_zero_of_ae ?_
  filter_upwards [hi.prod_right_ae] with x hx
  exact j.stein hu (ht x) hx

end

end Grothe.LowerAnalytic.HalfTilt
