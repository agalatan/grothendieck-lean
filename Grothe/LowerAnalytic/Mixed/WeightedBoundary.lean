-- Grothe/LowerAnalytic/Mixed/WeightedBoundary.lean
import Grothe.Janson.EntropyReal

/-!
# Real phase boundary for a Gaussian polynomial with weighted coordinates

For the intercept in Excess §3 we need a third chaos plus a linear Gaussian
in a fresh coordinate. Giving the new coordinate weight three makes the sum
a single eigenfunction. We use the weighted generator in the phase boundary
and in the Stein identity. The scalar arctangent calculation below follows
codex-8b2f's private lemmas in Grothe.Janson.PhaseBoundary (#1198).

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

open MeasureTheory ProbabilityTheory MvPolynomial Filter
open scoped NNReal Topology

namespace Grothe.Janson.Weighted

noncomputable section

variable {n d : ℕ} {w : Fin n → ℕ} {F : MvPolynomial (Fin n) ℝ}

/-- Eigenfunction of the Gaussian generator with positive integer weights. -/
structure Eigen (w : Fin n → ℕ) (d : ℕ) (F : MvPolynomial (Fin n) ℝ) : Prop where
  pos : ∀ i, 0 < w i
  eqn : ∑ i, C (w i : ℝ) * (X i * pderiv i F - pderiv i (pderiv i F)) =
    C (d : ℝ) * F

def energy (w : Fin n → ℕ) (F : MvPolynomial (Fin n) ℝ) :=
  ∑ i, C (w i : ℝ) * (pderiv i F * pderiv i F)

theorem Eigen.scale (hF : Eigen w d F) (c : ℝ) : Eigen w d (C c * F) := by
  refine ⟨hF.pos, ?_⟩
  rw [← mul_assoc, mul_comm (C (d : ℝ)), mul_assoc, ← hF.eqn, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [pderiv_C_mul, pderiv_C_mul]
  ring

theorem Eigen.stein (hF : Eigen w d F) {g g' : ℝ → ℝ} {M : ℝ} {k : ℕ}
    (hg : PolyBoundC1 g g' M k) :
    (∫ x, eval x (energy w F) * g' (eval x F) -
      (d : ℝ) * eval x F * g (eval x F) ∂stdGaussian n) = 0 := by
  let A := fun (i : Fin n) (x : Fin n → ℝ) ↦
    eval x (pderiv i (pderiv i F)) * g (eval x F) +
    eval x (pderiv i F * pderiv i F) * g' (eval x F) -
    eval x (X i * pderiv i F) * g (eval x F)
  have hi (i : Fin n) : Integrable (A i) (stdGaussian n) :=
    ((hg.integrable (pderiv i (pderiv i F)) F).add
      (hg.integrable' (pderiv i F * pderiv i F) F)).sub (hg.integrable (X i * pderiv i F) F)
  have hz (i : Fin n) : (∫ x, A i x ∂stdGaussian n) = 0 := by
    unfold A
    rw [integral_sub ((hg.integrable (pderiv i (pderiv i F)) F).fun_add
      (hg.integrable' (pderiv i F * pderiv i F) F)) (hg.integrable (X i * pderiv i F) F),
      hg.stein_coord (pderiv i F) F i, sub_self]
  have h : (∫ x, ∑ i, (w i : ℝ) * A i x ∂stdGaussian n) = 0 := by
    rw [integral_finsetSum Finset.univ (fun i _ ↦ (hi i).const_mul _)]
    simp_rw [integral_const_mul, hz, mul_zero, Finset.sum_const_zero]
  refine Eq.trans (integral_congr_ae (Eventually.of_forall fun x ↦ ?_)) h
  have he := congrArg (eval x) hF.eqn
  simp only [map_sum, map_mul, eval_C, map_sub, eval_X] at he
  dsimp only
  rw [← he]
  simp only [energy, map_sum, map_mul, eval_C, Finset.sum_mul, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  simp only [A, map_mul, eval_X]
  ring

theorem Eigen.mean (hF : Eigen w d F) (hv : gaussE n (F^2) = 1) :
    gaussE n (energy w F) = (d : ℝ) := by
  have ht : PolyBoundC1 (fun t ↦ t) (fun _ ↦ 1) 1 1 := by
    refine ⟨fun t ↦ hasDerivAt_id' t, by norm_num, ?_, ?_⟩
    · intro t
      rw [abs_le]
      norm_num
      constructor <;> nlinarith [sq_nonneg (t-1), sq_nonneg (t+1)]
    · intro t
      simpa using (show (1:ℝ) ≤ 1 + t^2 from le_add_of_nonneg_right (sq_nonneg t))
  have h := hF.stein ht
  simp only [mul_one, mul_assoc, ← sq, ← map_pow] at h
  rw [integral_sub (integrable_eval (energy w F)) ((integrable_eval (F^2)).const_mul (d : ℝ)),
    integral_const_mul, ← gaussE_apply, ← gaussE_apply, hv, mul_one] at h
  exact sub_eq_zero.mp h

private def angle (a x : ℝ) := a * Real.arctan (x / a)
private def weight (a x : ℝ) := a ^ 2 / (x ^ 2 + a ^ 2)

private lemma angle_le (a x : ℝ) : |angle a x| ≤ |a| * (Real.pi / 2) := by
  rw [angle, abs_mul]
  exact mul_le_mul_of_nonneg_left (abs_le.mpr
    ⟨(Real.neg_pi_div_two_lt_arctan _).le, (Real.arctan_lt_pi_div_two _).le⟩) (abs_nonneg _)

private lemma weight_le (a x : ℝ) : |weight a x| ≤ 1 := by
  unfold weight
  rw [abs_of_nonneg (by positivity)]
  exact div_le_one_of_le₀ (by linarith [sq_nonneg x]) (by positivity)

private lemma angle_test (a : ℝ) :
    PolyBoundC1 (angle a) (weight a) (1 + |a| * (Real.pi / 2)) 0 where
  deriv x := by
    by_cases ha : a = 0
    · subst a
      unfold angle weight
      simpa using (hasDerivAt_const x (0 : ℝ))
    have h := (((hasDerivAt_id' x).div_const a).arctan).const_mul a
    unfold angle weight
    convert h using 1
    have hp : 0 < x ^ 2 + a ^ 2 := by positivity
    field_simp
    ring
  nonneg := by positivity
  bound x := by
    simp only [mul_zero, pow_zero]
    linarith [angle_le a x, show 0 ≤ |a| * (Real.pi / 2) by positivity]
  bound' x := by
    simp only [mul_zero, pow_zero]
    linarith [weight_le a x, show 0 ≤ |a| * (Real.pi / 2) by positivity]

private lemma angle_sum (x g : ℝ) :
    x * angle g x + g * angle x g = Real.pi / 2 * |x| * |g| := by
  unfold angle
  rw [mul_assoc (Real.pi / 2), ← abs_mul, show g / x = (x / g)⁻¹ by rw [inv_div]]
  have he : x / g = x * g / g ^ 2 := by
    by_cases hg : g = 0
    · simp [hg]
    field_simp
  rcases lt_trichotomy (x * g) 0 with h | h | h
  · have hg : g ≠ 0 := right_ne_zero_of_mul (ne_of_lt h)
    rw [abs_of_neg h, Real.arctan_inv_of_neg (show x / g < 0 by
      rw [he]; exact div_neg_of_neg_of_pos h (by positivity))]
    ring
  · rcases mul_eq_zero.mp h with rfl | rfl <;> simp
  · have hg : g ≠ 0 := right_ne_zero_of_mul h.ne'
    rw [abs_of_pos h, Real.arctan_inv_of_pos (show 0 < x / g by
      rw [he]; exact div_pos h (by positivity))]
    ring

private lemma abs_mean_gauss : (∫ x : ℝ, |x| ∂(gaussianReal 0 1)) = Real.sqrt (2 / Real.pi) := by
  have h := integral_rpow_mul_exp_neg_mul_rpow (p := 2) (q := 1) (b := 1 / 2)
    (by norm_num) (by norm_num) (by norm_num)
  rw [show (-(1 + 1) / 2 : ℝ) = -1 by norm_num,
    show ((1 + 1) / 2 : ℝ) = 1 by norm_num, Real.rpow_neg_one, Real.Gamma_one] at h
  simp only [Real.rpow_one, Real.rpow_two] at h
  rw [integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0)]
  calc
    _ = (Real.sqrt (2 * Real.pi))⁻¹ *
        ∫ x : ℝ, |x| * Real.exp (-(1 / 2 : ℝ) * |x| ^ 2) := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Eventually.of_forall fun x ↦ ?_)
      simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero, smul_eq_mul, sq_abs]
      rw [show -(1 / 2 : ℝ) * x ^ 2 = -x ^ 2 / 2 by ring]
      ring
    _ = _ := by
      rw [integral_comp_abs (f := fun x : ℝ ↦ x * Real.exp (-(1 / 2 : ℝ) * x ^ 2)), h]
      norm_num
      field_simp
      nlinarith [Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)]

private lemma normal_id : Integrable (fun g : ℝ ↦ g) (gaussianReal 0 1) :=
  (memLp_id_gaussianReal (μ := 0) (v := 1) 1).integrable (by norm_num)

private lemma scalar_angle (x : ℝ) :
    Integrable (fun g ↦ g * angle x g - weight x g) (gaussianReal 0 1) ∧
    (∫ g, g * angle x g - weight x g ∂gaussianReal 0 1) = 0 := by
  have ha : Integrable (angle x) (gaussianReal 0 1) := by
    refine (integrable_const (|x| * (Real.pi / 2))).mono' ?_ (Eventually.of_forall fun g ↦ ?_)
    · exact (continuous_iff_continuousAt.mpr fun t ↦
        ((angle_test x).deriv t).continuousAt).aestronglyMeasurable
    · exact angle_le x g
  have hw : Integrable (weight x) (gaussianReal 0 1) := by
    refine (integrable_const (1 : ℝ)).mono' ?_ (Eventually.of_forall fun g ↦ ?_)
    · unfold weight
      exact (by fun_prop : Measurable _).aestronglyMeasurable
    · exact weight_le x g
  have hi : Integrable (fun g ↦ g * angle x g) (gaussianReal 0 1) := by
    refine (normal_id.abs.mul_const (|x| * (Real.pi / 2))).mono'
      (normal_id.aestronglyMeasurable.mul ha.aestronglyMeasurable) (Eventually.of_forall fun g ↦ ?_)
    rw [Real.norm_eq_abs, abs_mul]
    exact mul_le_mul_of_nonneg_left (angle_le x g) (abs_nonneg g)
  exact ⟨hi.sub hw, by rw [integral_sub hi hw, stein_scalar (angle_test x).deriv ha hw hi, sub_self]⟩

private def bracket (a k x g : ℝ) := a * weight g x - k * x * angle g x

private lemma bracket_bound (a k x g : ℝ) :
    |bracket a k x g| ≤ |a| * 1 + (|k| * |x|) * (|g| * (Real.pi / 2)) := by
  apply (abs_sub _ _).trans
  rw [abs_mul, abs_mul, abs_mul k x]
  exact add_le_add (mul_le_mul_of_nonneg_left (weight_le g x) (abs_nonneg _))
    (mul_le_mul_of_nonneg_left (angle_le g x) (by positivity))

private lemma bracket_integrable (a k x : ℝ) :
    Integrable (bracket a k x) (gaussianReal 0 1) := by
  refine ((integrable_const (|a| * 1)).add
    ((normal_id.abs.mul_const (Real.pi / 2)).const_mul (|k| * |x|))).mono' ?_
      (Eventually.of_forall fun g ↦ bracket_bound a k x g)
  unfold bracket weight angle
  exact (by fun_prop : Measurable _).aestronglyMeasurable

private lemma boundary_at (a k x : ℝ) :
    (∫ g, (a - k) * ((x ^ 2 - g ^ 2) / (x ^ 2 + g ^ 2)) ∂gaussianReal 0 1) =
      a + k - 2 * k / Real.sqrt (2 / Real.pi) * |x| -
        2 * ∫ g, bracket a k x g ∂gaussianReal 0 1 := by
  let _ : NullSingletonClass (gaussianReal 0 1) := nullSingletonClass_gaussianReal one_ne_zero
  have hn : ∀ᵐ g : ℝ ∂gaussianReal 0 1, g ≠ 0 := by
    rw [ae_iff]
    simp
  have hs := scalar_angle x
  have h0 := integrable_const (μ := gaussianReal 0 1) (a + k)
  have h1 := normal_id.abs.const_mul (2 * k * (Real.pi / 2) * |x|)
  have h2 := hs.1.const_mul (2 * k)
  have h3 := (bracket_integrable a k x).const_mul 2
  calc
    _ = ∫ g, (a + k - 2 * k * (Real.pi / 2) * |x| * |g| +
        2 * k * (g * angle x g - weight x g) -
        2 * bracket a k x g) ∂gaussianReal 0 1 := by
      refine integral_congr_ae (hn.mono fun g hg ↦ ?_)
      have hp : 0 < x ^ 2 + g ^ 2 := by positivity
      dsimp only
      rw [show 2 * k * (Real.pi / 2) * |x| * |g| =
        2 * k * (x * angle g x + g * angle x g) by rw [angle_sum]; ring]
      unfold bracket weight
      rw [add_comm (g ^ 2) (x ^ 2)]
      field_simp
      ring
    _ = _ := by
      rw [integral_sub ((h0.sub' h1).fun_add h2) h3, integral_add (h0.sub' h1) h2, integral_sub h0 h1,
        integral_const, probReal_univ, one_smul, integral_const_mul, abs_mean_gauss,
        integral_const_mul, hs.2, integral_const_mul]
      have h : Real.pi / 2 * Real.sqrt (2 / Real.pi) = (Real.sqrt (2 / Real.pi))⁻¹ := by
        apply eq_inv_of_mul_eq_one_left
        rw [mul_assoc, ← sq, Real.sq_sqrt (by positivity)]
        field_simp
      rw [div_eq_mul_inv (2 * k) (Real.sqrt _), ← h]
      ring

private lemma bracket_prod (w : Fin n → ℕ) (F : MvPolynomial (Fin n) ℝ) (k : ℝ) :
    Integrable (Function.uncurry fun x g ↦ bracket (eval x (energy w F)) k (eval x F) g)
      ((stdGaussian n).prod (gaussianReal 0 1)) := by
  have hA := (integrable_eval (energy w F)).abs.mul_prod
    (integrable_const (μ := gaussianReal 0 1) (1 : ℝ))
  have hB := ((integrable_eval F).abs.const_mul |k|).mul_prod
    (normal_id.abs.mul_const (Real.pi / 2))
  refine (hA.add hB).mono' ?_ (Eventually.of_forall fun p ↦ bracket_bound _ _ _ _)
  have hf := (MvPolynomial.continuous_eval F).measurable
  have ha := (MvPolynomial.continuous_eval (energy w F)).measurable
  unfold Function.uncurry bracket weight angle
  apply Measurable.aestronglyMeasurable
  fun_prop

/-- The expected real phase at the degenerate Gaussian boundary.
The inner variable is a fresh standard normal, independent of the chaos. -/
def phaseBoundary (w : Fin n → ℕ) (d : ℕ) (F : MvPolynomial (Fin n) ℝ) : ℝ :=
  ∫ x, ∫ g, (eval x (energy w F) - (d : ℝ)) *
    ((eval x F ^ 2 - g ^ 2) / (eval x F ^ 2 + g ^ 2)) ∂gaussianReal 0 1 ∂stdGaussian n

/-- Two arctangent Stein identities evaluate the boundary exactly in every order. -/
theorem Eigen.phaseBoundary_eq (hF : Eigen w d F) (hv : gaussE n (F ^ 2) = 1) :
    phaseBoundary w d F = 2 * (d : ℝ) *
      (1 - (∫ x, |eval x F| ∂stdGaussian n) / Real.sqrt (2 / Real.pi)) := by
  let K := fun x g ↦ bracket (eval x (energy w F)) (d : ℝ) (eval x F) g
  have hK : Integrable (Function.uncurry K) ((stdGaussian n).prod (gaussianReal 0 1)) :=
    bracket_prod w F d
  have hzero (g : ℝ) : (∫ x, K x g ∂stdGaussian n) = 0 := by
    exact hF.stein (angle_test g)
  have hk : (∫ x, ∫ g, K x g ∂gaussianReal 0 1 ∂stdGaussian n) = 0 := by
    rw [integral_integral_swap hK]
    simp_rw [hzero, integral_zero]
  have hi : Integrable (fun x ↦ 2 * ∫ g, K x g ∂gaussianReal 0 1) (stdGaussian n) :=
    hK.integral_prod_left.const_mul 2
  have hA := integrable_eval (energy w F)
  have hB := integrable_const (μ := stdGaussian n) (d : ℝ)
  have hC := (integrable_eval F).abs.const_mul (2 * (d : ℝ) / Real.sqrt (2 / Real.pi))
  unfold phaseBoundary
  simp_rw [boundary_at]
  rw [integral_sub ((hA.fun_add hB).sub' hC) hi, integral_sub (hA.fun_add hB) hC,
    integral_add hA hB, ← gaussE_apply, hF.mean hv, integral_const, probReal_univ,
    one_smul, integral_const_mul, integral_const_mul, hk]
  ring

/-- Regularized real phase in product-measure form, matching the real part
of the interpolation at its endpoint. -/
def phaseRegularized (w : Fin n → ℕ) (d : ℕ) (F : MvPolynomial (Fin n) ℝ) (ε : ℝ) : ℝ :=
  ∫ p : (Fin n → ℝ) × ℝ, (eval p.1 (energy w F) - (d : ℝ)) *
    ((eval p.1 F ^ 2 - p.2 ^ 2) / (eval p.1 F ^ 2 + p.2 ^ 2 + ε))
      ∂(stdGaussian n).prod (gaussianReal 0 1)

/-- The regularized phase converges to the exact relative absolute-moment
deficit times twice the degree. This statement makes no sign assumption. -/
theorem Eigen.tendsto_phaseRegularized (hF : Eigen w d F)
    (hv : gaussE n (F ^ 2) = 1) :
    Tendsto (phaseRegularized w d F) (𝓝[>] 0)
      (𝓝 (2 * (d : ℝ) * (1 - (∫ x, |eval x F| ∂stdGaussian n) / Real.sqrt (2 / Real.pi)))) := by
  let μ := (stdGaussian n).prod (gaussianReal 0 1)
  let f := fun (ε : ℝ) (p : (Fin n → ℝ) × ℝ) ↦ (eval p.1 (energy w F) - (d : ℝ)) *
    ((eval p.1 F ^ 2 - p.2 ^ 2) / (eval p.1 F ^ 2 + p.2 ^ 2 + ε))
  let B := fun p : (Fin n → ℝ) × ℝ ↦ |eval p.1 (energy w F) - (d : ℝ)| * 1
  have hB : Integrable B μ :=
    ((integrable_eval (energy w F)).sub' (integrable_const (d : ℝ))).abs.mul_prod
      (integrable_const (1 : ℝ))
  have hm (ε : ℝ) : AEStronglyMeasurable (f ε) μ := by
    have hf := (MvPolynomial.continuous_eval F).measurable
    have ha := (MvPolynomial.continuous_eval (energy w F)).measurable
    unfold f
    apply Measurable.aestronglyMeasurable
    fun_prop
  have hb (ε : ℝ) (he : 0 ≤ ε) (p : (Fin n → ℝ) × ℝ) : ‖f ε p‖ ≤ B p := by
    dsimp only [f, B]
    rw [Real.norm_eq_abs, abs_mul, abs_div, abs_of_nonneg
      (show 0 ≤ eval p.1 F ^ 2 + p.2 ^ 2 + ε by positivity)]
    apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
    apply div_le_one_of_le₀ _ (by positivity)
    exact abs_le.mpr ⟨by linarith [sq_nonneg (eval p.1 F)], by linarith [sq_nonneg p.2]⟩
  have hi : Integrable (f 0) μ := hB.mono' (hm 0) (Eventually.of_forall (hb 0 le_rfl))
  have heq : (∫ p, f 0 p ∂μ) = phaseBoundary w d F := by
    rw [integral_prod _ hi]
    simp only [f, add_zero, phaseBoundary]
  rw [← hF.phaseBoundary_eq hv, ← heq]
  refine tendsto_integral_filter_of_dominated_convergence (F := f) B
    (Eventually.of_forall hm) ?_ hB (Eventually.of_forall fun p ↦ ?_)
  · filter_upwards [self_mem_nhdsWithin] with ε hε
    exact Eventually.of_forall (hb ε (le_of_lt hε))
  · dsimp only [f]
    by_cases h : eval p.1 F ^ 2 + p.2 ^ 2 = 0
    · have h' : eval p.1 F ^ 2 - p.2 ^ 2 = 0 := by
        linarith [sq_nonneg (eval p.1 F), sq_nonneg p.2]
      simp only [h', zero_div, mul_zero]
      exact tendsto_const_nhds
    · exact tendsto_const_nhds.mul (tendsto_const_nhds.div
        (tendsto_const_nhds.add nhdsWithin_le_nhds) (by rwa [add_zero]))

end
end Grothe.Janson.Weighted
