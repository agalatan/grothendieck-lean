import Grothe.LowerAnalytic.HalfTiltProjection

/-!
# Real projection of the half-tilt deficit

The standard complex Gaussian contributes an independent real normal under the
same half-turn argument as the cubic. Both terms have the same visible profile,
so the resulting identity has the normalization used by the interpolation.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory ProbabilityTheory Real Grothe.Lower

private theorem projected_norm {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω}
    [IsFiniteMeasure μ] {W : Ω → ℂ} (hw : Measurable W) (hi : Integrable W μ)
    (ht : ∀ c : ℂ, ‖c‖ = 1 → ∃ T : Ω → Ω, MeasurePreserving T μ μ ∧
      ∀ᵐ p ∂μ, W (T p) = c * W p) :
    2 * (∫ p, ‖W p‖ ∂μ) = π * ∫ p, |(W p).re| ∂μ := by
  have hh := projected_pair hw hw hi (by
    intro c hc
    obtain ⟨T, hm, he⟩ := ht c hc
    exact ⟨T, hm, he.mono fun _ h ↦ ⟨h, h⟩⟩)
  have he (z : ℂ) : hre z z / ‖z‖ = ‖z‖ := by
    rw [hre, Complex.conj_mul', ← Complex.ofReal_pow, Complex.ofReal_re, sq]
    by_cases hz : z = 0
    · simp [hz]
    exact mul_div_cancel_right₀ _ (norm_ne_zero_iff.mpr hz)
  have hs (x : ℝ) : x * Real.sign x = |x| := by
    rcases lt_trichotomy x 0 with hx | hx | hx
    · rw [Real.sign_of_neg hx, mul_neg_one, abs_of_neg hx]
    · simp [hx]
    · rw [Real.sign_of_pos hx, mul_one, abs_of_pos hx]
  simp_rw [he, hs] at hh
  linarith only [hh]

private theorem projected_rice (a : TiltRow) (v : ℝ) :
    rice a.l a.β v = π * ∫ w, ∫ z,
      |(Lf a.l a.β z).re + √v * w.re| ∂gaussC ∂gaussC := by
  let W (p : ℂ × ℂ) := Lf a.l a.β p.1 + (√v : ℂ) * p.2
  have hi : Integrable W (gaussC.prod gaussC) :=
    ((integrable_Lf a.l a.β).comp_fst gaussC).add
      ((integrable_id.const_mul (√v : ℂ)).comp_snd gaussC)
  have hm : Measurable W := by
    have := (continuous_Lf a.l a.β).measurable
    unfold W
    fun_prop
  have he := projected_norm hm hi (by
    intro c hc
    have hr : MeasurePreserving (fun z : ℂ ↦ c*z) gaussC gaussC :=
      ⟨by fun_prop, map_rot_gaussC c hc⟩
    refine ⟨_, hr.prod hr, Filter.Eventually.of_forall fun p ↦ ?_⟩
    dsimp only [W, Prod.map]
    rw [Lf_rot hc]
    ring)
  have hi' : Integrable (fun p ↦ |(W p).re|) (gaussC.prod gaussC) := hi.re.abs
  rw [integral_prod _ hi.norm, integral_prod_symm _ hi'] at he
  simpa only [rice, W, Complex.add_re, Complex.re_ofReal_mul] using he

private theorem projected_reference {n : ℕ} (a : TiltRow) {q : L2G n} (hq : q ∈ H21 n) :
    (∫ y, reference a (q y) ∂stdGaussian (n+n)) =
      π * ∫ y, ∫ z, |(Lf a.l a.β z).re + (q y).re| ∂gaussC ∂stdGaussian (n+n) := by
  let W (p : (Fin (n+n) → ℝ) × ℂ) := Lf a.l a.β p.2 + q p.1
  have hi : Integrable W ((stdGaussian (n+n)).prod gaussC) :=
    ((integrable_Lf a.l a.β).comp_snd (stdGaussian (n+n))).add
      (((Lp.memLp q).integrable one_le_two).comp_fst gaussC)
  have hm : Measurable W :=
    ((continuous_Lf _ _).measurable.comp measurable_snd).add
      ((Lp.stronglyMeasurable q).measurable.comp measurable_fst)
  have he := projected_norm hm hi (by
    intro c hc
    obtain ⟨T, hT, ht⟩ := projection_rotation hq (Submodule.zero_mem (H10 n))
      (Submodule.zero_mem (Kspace n 2)) hc
    refine ⟨T, hT, ht.mono fun p hp ↦ ?_⟩
    dsimp only [W]
    rw [hp.1, hp.2.1, Lf_rot hc, mul_add])
  have hi' : Integrable (fun p ↦ |(W p).re|) ((stdGaussian (n+n)).prod gaussC) := hi.re.abs
  rw [integral_prod _ hi.norm, integral_prod _ hi'] at he
  unfold reference
  rw [integral_const_mul]
  simpa only [W, Complex.add_re] using he

private theorem map_gaussC_real :
    gaussC.map (fun z ↦ √2 * z.re) = gaussianReal 0 1 := by
  have he : (fun z : ℂ ↦ √2 * z.re) ∘ toC = fun x ↦ x 0 := by
    funext x
    simp only [Function.comp_apply, toC, Complex.div_ofReal_re, Complex.add_re,
      Complex.ofReal_re, Complex.mul_I_re, Complex.ofReal_im, neg_zero, add_zero]
    exact mul_div_cancel₀ _ (by positivity)
  have hm : Measurable (fun z : ℂ ↦ √2 * z.re) := by fun_prop
  rw [gaussC, Measure.map_map hm measurable_toC, he, stdGaussian]
  simpa using Measure.pi_map_eval (μ := fun _ : Fin 2 ↦ gaussianReal 0 1) (0 : Fin 2)

private theorem gaussC_real (f : ℝ → ℝ) (hf : Measurable f) :
    (∫ z, f (√2 * z.re) ∂gaussC) = ∫ x, f x ∂gaussianReal 0 1 := by
  rw [← map_gaussC_real, integral_map (by fun_prop) hf.aestronglyMeasurable]

/-- The normalized real Gaussian and real cubic deficits with their common visible term. -/
theorem deficit_projection {n : ℕ} (a : TiltRow) {q : L2G n} (hq : q ∈ H21 n)
    {c : ℝ} (hc : 0 < c) (hu : ‖q‖^2 = 2*c^2) :
    deficit a q = π*c *
      ((∫ x, ∫ z, |(Lf a.l a.β z).re / c + x| ∂gaussC ∂gaussianReal 0 1) -
       (∫ y, ∫ z, |(Lf a.l a.β z).re / c + (q y).re / c| ∂gaussC ∂stdGaussian (n+n))) := by
  let f (x : ℝ) := ∫ z, |(Lf a.l a.β z).re / c + x| ∂gaussC
  have hf : Measurable f := by
    have hh : Continuous (Function.uncurry fun x : ℝ ↦ fun z : ℂ ↦
        |(Lf a.l a.β z).re / c + x|) := by
      have := continuous_Lf a.l a.β
      unfold Function.uncurry
      fun_prop
    exact hh.stronglyMeasurable.integral_prod_right.measurable
  have hs : √(‖q‖^2) = √2*c := by
    rw [hu, Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2), Real.sqrt_sq hc.le]
  have hscale (x : ℝ) : c * f x = ∫ z, |(Lf a.l a.β z).re + c*x| ∂gaussC := by
    unfold f
    rw [← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only
    rw [← abs_of_pos hc, ← abs_mul, abs_of_pos hc, mul_add, mul_div_cancel₀ _ hc.ne']
  change deficit a q = π*c * ((∫ x, f x ∂gaussianReal 0 1) -
    (∫ y, f ((q y).re / c) ∂stdGaussian (n+n)))
  rw [deficit, projected_rice, projected_reference a hq, ← gaussC_real f hf, hs, mul_assoc π c,
    mul_sub c, ← integral_const_mul c, ← integral_const_mul c]
  simp_rw [hscale, mul_div_cancel₀ _ hc.ne', mul_comm (√2) c, mul_assoc c]
  ring

end Grothe.LowerAnalytic.HalfTilt
