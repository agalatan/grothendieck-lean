import Grothe.Upper.Rounding.SchurGaussian

set_option warningAsError true

/-!
# One-coordinate weighted-`L²` Gaussian correlation inequality

For `0 < α ≤ 1` (`j = α / 2`), define the weighted complex Gaussian law
`muAlpha α` on `ℂ` with planar density `(α / π) exp (-α |z|²)` (so `muAlpha 1 = gaussC`)
and the holomorphic continuation `Hhol1 f g a` of the one-coordinate circular Gaussian
correlation `𝔼[conj (f X) * g Y]` with cross-covariance `a`.

## Main results

- `integral_muAlpha_eq_phi1`: integration against `muAlpha α` equals integration on `ℝ × ℝ`
  against `phi1 (α / 2) p ^ 2`.
- `integral_norm_sq_gaussC_le`: density comparison
  `∫ ‖f z‖² ∂gaussC ≤ α⁻¹ * ∫ ‖f z‖² ∂(muAlpha α)` for `0 < α ≤ 1`.
- `norm_Hhol1_le`: whenever `Admissible1 α a` (`‖(1 - α) ± α a‖ < 1`, `0 < α ≤ 1`) and
  `f, g ∈ L²(muAlpha α)` (no `L^∞` bound needed),
  `‖Hhol1 f g a‖ ≤ detCost1 α ‖a‖ * √(∫ z, ‖f z‖ ^ 2 ∂muAlpha α) * √(∫ z, ‖g z‖ ^ 2 ∂muAlpha α)`,
  where `detCost1 α u = 1 / (α * (1 - α / 2 + α / 2 * u ^ 2))`.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Complex Real
open scoped Real ComplexConjugate ENNReal

noncomputable section

/-! ### 1. Weighted planar Gaussian measure `muAlpha` and density comparison -/

/-- Half-density on `ℝ × ℝ` so that `phi1 j p ^ 2 = (j / π) exp (-j (p.1² + p.2²))`. -/
def phi1 (j : ℝ) (p : ℝ × ℝ) : ℝ :=
  √(j / π) * Real.exp (-j * (p.1 ^ 2 + p.2 ^ 2) / 2)

lemma phi1_nonneg {j : ℝ} (p : ℝ × ℝ) : 0 ≤ phi1 j p :=
  mul_nonneg (Real.sqrt_nonneg _) (Real.exp_pos _).le

@[fun_prop]
lemma continuous_phi1 (j : ℝ) : Continuous (phi1 j) := by
  unfold phi1; fun_prop

@[fun_prop]
lemma measurable_phi1 (j : ℝ) : Measurable (phi1 j) :=
  (continuous_phi1 j).measurable

lemma phi1_sq {j : ℝ} (hj : 0 ≤ j) (p : ℝ × ℝ) :
    phi1 j p ^ 2 = (j / π) * Gauss2.gR (2 * j) 0 (2 * j) 0 0 p := by
  have hjπ : 0 ≤ j / π := div_nonneg hj Real.pi_pos.le
  simp only [phi1, Gauss2.gR, mul_pow, Real.sq_sqrt hjπ, ← Real.exp_nat_mul]
  congr 2; push_cast; ring

lemma integrable_phi1_sq {j : ℝ} (hj : 0 < j) :
    Integrable (fun p : ℝ × ℝ ↦ phi1 j p ^ 2) := by
  have hg := Gauss2.integrable_gR (a := 2 * j) (b := 0) (c := 2 * j)
    (by linarith) (by nlinarith) 0 0
  exact (hg.const_mul (j / π)).congr (Filter.Eventually.of_forall fun p ↦ (phi1_sq hj.le p).symm)

lemma integral_phi1_sq {j : ℝ} (hj : 0 < j) :
    ∫ p : ℝ × ℝ, phi1 j p ^ 2 = 1 := by
  simp_rw [phi1_sq hj.le]
  rw [integral_const_mul, Gauss2.integral_gR (by linarith) (by nlinarith)]
  have h4 : 2 * j * (2 * j) - (0 : ℝ) ^ 2 = (2 * j) ^ 2 := by ring
  rw [h4, Real.sqrt_sq (by linarith)]
  have hπ : (π : ℝ) ≠ 0 := Real.pi_ne_zero
  have hj0 : j ≠ 0 := hj.ne'
  simp; field_simp

/-- Weighted complex Gaussian measure on `ℂ` with density `(α / π) exp (-α |z|²)`.
Defined as the pushforward of `volume.withDensity (phi1 (α / 2) ^ 2)` along `toC'`, so at `α = 1`
it coincides with `gaussC`. -/
def muAlpha (α : ℝ) : Measure ℂ :=
  ((volume : Measure (ℝ × ℝ)).withDensity fun p ↦ ENNReal.ofReal (phi1 (α / 2) p ^ 2)).map toC'

lemma muAlpha_one : muAlpha 1 = gaussC := by
  rw [muAlpha, gaussC_eq_map_gauss2]
  congr 1
  have hphi : ∀ p : ℝ × ℝ,
      phi1 (1 / 2) p ^ 2 = gaussianPDFReal 0 1 p.1 * gaussianPDFReal 0 1 p.2 := by
    intro p
    rw [phi1_sq (by norm_num), gaussianPDFReal_mul]
    simp only [Gauss2.gR]
    congr 1
    · ring
    · congr 1; ring
  have hgauss2 : gauss2 =
      (volume : Measure (ℝ × ℝ)).withDensity
        (fun p ↦ ENNReal.ofReal (gaussianPDFReal 0 1 p.1 * gaussianPDFReal 0 1 p.2)) := by
    rw [gauss2, gaussianReal_of_var_ne_zero 0 one_ne_zero,
      MeasureTheory.prod_withDensity (measurable_gaussianPDF 0 1) (measurable_gaussianPDF 0 1),
      ← Measure.volume_eq_prod]
    congr 1; funext p
    simp only [gaussianPDF]
    rw [← ENNReal.ofReal_mul (gaussianPDFReal_nonneg 0 1 p.1)]
  rw [hgauss2]
  congr 1; funext p; rw [hphi]

lemma integral_muAlpha_eq_phi1 {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
    {α : ℝ} {F : ℂ → E} (hFm : AEStronglyMeasurable F (muAlpha α)) :
    ∫ z, F z ∂(muAlpha α) = ∫ p : ℝ × ℝ, phi1 (α / 2) p ^ 2 • F (toC' p) := by
  have hm_wd : Measurable fun p : ℝ × ℝ ↦ ENNReal.ofReal (phi1 (α / 2) p ^ 2) :=
    ((measurable_phi1 (α / 2)).pow_const 2).ennreal_ofReal
  have hlt : ∀ᵐ p : ℝ × ℝ, ENNReal.ofReal (phi1 (α / 2) p ^ 2) < ⊤ :=
    Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  rw [muAlpha] at hFm ⊢
  rw [integral_map measurable_toC'.aemeasurable hFm,
    integral_withDensity_eq_integral_toReal_smul hm_wd hlt]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  dsimp only
  rw [ENNReal.toReal_ofReal (sq_nonneg _)]

lemma integrable_muAlpha_iff {α : ℝ} {F : ℂ → ℝ} (hFm : Measurable F) :
    Integrable F (muAlpha α) ↔
      Integrable (fun p : ℝ × ℝ ↦ phi1 (α / 2) p ^ 2 * F (toC' p)) := by
  have hm_wd : Measurable fun p : ℝ × ℝ ↦ ENNReal.ofReal (phi1 (α / 2) p ^ 2) :=
    ((measurable_phi1 (α / 2)).pow_const 2).ennreal_ofReal
  have hlt : ∀ᵐ p : ℝ × ℝ, ENNReal.ofReal (phi1 (α / 2) p ^ 2) < ⊤ :=
    Filter.Eventually.of_forall fun _ ↦ ENNReal.ofReal_lt_top
  rw [muAlpha, integrable_map_measure hFm.aestronglyMeasurable measurable_toC'.aemeasurable,
    integrable_withDensity_iff_integrable_smul' hm_wd hlt]
  refine integrable_congr (Filter.Eventually.of_forall fun p ↦ ?_)
  dsimp only [Function.comp_apply]
  rw [ENNReal.toReal_ofReal (sq_nonneg _), smul_eq_mul]

lemma phi1_half_sq_le {α : ℝ} (hα0 : 0 < α) (hα1 : α ≤ 1) (p : ℝ × ℝ) :
    phi1 (1 / 2) p ^ 2 ≤ α⁻¹ * phi1 (α / 2) p ^ 2 := by
  rw [phi1_sq (by norm_num), phi1_sq (by positivity)]
  simp only [Gauss2.gR]
  have hcoef : (1 / 2 : ℝ) / π = α⁻¹ * ((α / 2) / π) := by field_simp
  rw [hcoef, mul_assoc]
  refine mul_le_mul_of_nonneg_left
    (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (by positivity)) (by positivity)
  have hp2 : 0 ≤ p.1 ^ 2 + p.2 ^ 2 := by positivity
  nlinarith

/-- Density comparison: for `0 < α ≤ 1`, the standard complex Gaussian `L²` squared norm is at most
`α⁻¹` times the `muAlpha α` squared norm. -/
theorem integral_norm_sq_gaussC_le {α : ℝ} (hα0 : 0 < α) (hα1 : α ≤ 1)
    {f : ℂ → ℂ} (hfm : Measurable f) (hfi : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha α)) :
    Integrable (fun z ↦ ‖f z‖ ^ 2) gaussC ∧
      ∫ z, ‖f z‖ ^ 2 ∂gaussC ≤ α⁻¹ * ∫ z, ‖f z‖ ^ 2 ∂(muAlpha α) := by
  have hFm : Measurable fun z : ℂ ↦ ‖f z‖ ^ 2 := hfm.norm.pow_const 2
  have hi_p : Integrable (fun p : ℝ × ℝ ↦ phi1 (α / 2) p ^ 2 * ‖f (toC' p)‖ ^ 2) :=
    (integrable_muAlpha_iff hFm).1 hfi
  have hpt : ∀ p : ℝ × ℝ,
      phi1 (1 / 2) p ^ 2 * ‖f (toC' p)‖ ^ 2 ≤
        α⁻¹ * (phi1 (α / 2) p ^ 2 * ‖f (toC' p)‖ ^ 2) := fun p ↦ by
    rw [← mul_assoc]
    exact mul_le_mul_of_nonneg_right (phi1_half_sq_le hα0 hα1 p) (sq_nonneg _)
  have hi_1 : Integrable (fun p : ℝ × ℝ ↦ phi1 (1 / 2) p ^ 2 * ‖f (toC' p)‖ ^ 2) := by
    refine (hi_p.const_mul α⁻¹).mono'
      (((measurable_phi1 (1 / 2)).pow_const 2).mul (hFm.comp measurable_toC')).aestronglyMeasurable
      (Filter.Eventually.of_forall fun p ↦ ?_)
    rw [Real.norm_of_nonneg (by positivity)]
    exact hpt p
  have hi_mu1 : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha 1) :=
    (integrable_muAlpha_iff hFm).2 hi_1
  have hi_g : Integrable (fun z ↦ ‖f z‖ ^ 2) gaussC := by rwa [← muAlpha_one]
  refine ⟨hi_g, ?_⟩
  rw [← muAlpha_one, integral_muAlpha_eq_phi1 hi_mu1.aestronglyMeasurable,
    integral_muAlpha_eq_phi1 hfi.aestronglyMeasurable, ← integral_const_mul]
  simpa [smul_eq_mul] using integral_mono hi_1 (hi_p.const_mul α⁻¹) hpt

/-! ### 2. One-coordinate Schur parameters and algebraic positivity -/

/-- Strict disk admissibility `‖(1 - α) ± α a‖ < 1` at rate `α`. -/
def Admissible1 (α : ℝ) (a : ℂ) : Prop :=
  ‖((1 - α : ℝ) : ℂ) + (α : ℂ) * a‖ < 1 ∧ ‖((1 - α : ℝ) : ℂ) - (α : ℂ) * a‖ < 1

/-- One-coordinate determinant cost `1 / (α (1 - α/2 + (α/2) u²))`. -/
def detCost1 (α u : ℝ) : ℝ :=
  1 / (α * (1 - α / 2 + α / 2 * u ^ 2))

def A1 (a : ℂ) : ℂ := (1 - a ^ 2)⁻¹
def C1 (a : ℂ) : ℂ := a * (1 - a ^ 2)⁻¹
def Z1 (a : ℂ) (j : ℝ) : ℝ := (A1 a).re - j
def Kr1 (a : ℂ) (j : ℝ) : ℝ := (C1 a).re ^ 2 / Z1 a j
def Ki1 (a : ℂ) (j : ℝ) : ℝ := (C1 a).im ^ 2 / Z1 a j
def T1 (a : ℂ) (j : ℝ) : ℝ := Z1 a j - Kr1 a j
def E1 (a : ℂ) (j : ℝ) : ℝ := (Kr1 a j + Ki1 a j) / 2
def B01 (a : ℂ) (j : ℝ) : ℝ := T1 a j + E1 a j

lemma Admissible1.one_sub_ne_zero {α : ℝ} {a : ℂ} (h : Admissible1 α a) : 1 - a ≠ 0 := by
  intro heq
  have ha : a = 1 := (sub_eq_zero.1 heq).symm
  have h1 := h.1
  rw [ha, mul_one, show ((1 - α : ℝ) : ℂ) + (α : ℂ) = 1 by push_cast; ring, norm_one] at h1
  exact lt_irrefl _ h1

lemma Admissible1.one_add_ne_zero {α : ℝ} {a : ℂ} (h : Admissible1 α a) : 1 + a ≠ 0 := by
  intro heq
  have ha : a = -1 := eq_neg_of_add_eq_zero_right heq
  have h2 := h.2
  rw [ha, mul_neg, mul_one, sub_neg_eq_add,
    show ((1 - α : ℝ) : ℂ) + (α : ℂ) = 1 by push_cast; ring, norm_one] at h2
  exact lt_irrefl _ h2

lemma Admissible1.one_sub_sq_ne_zero {α : ℝ} {a : ℂ} (h : Admissible1 α a) :
    1 - a ^ 2 ≠ 0 := by
  rw [show (1 : ℂ) - a ^ 2 = (1 - a) * (1 + a) by ring]
  exact mul_ne_zero h.one_sub_ne_zero h.one_add_ne_zero

lemma Admissible1.Z1_add_re_C1_pos {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    0 < Z1 a (α / 2) + (C1 a).re := by
  have h1a := h.one_sub_ne_zero
  have h1a2 := h.one_sub_sq_ne_zero
  have hsum : A1 a + C1 a = (1 - a)⁻¹ := by
    unfold A1 C1
    have h1pa := h.one_add_ne_zero
    field_simp [h1a, h1pa, h1a2]
    ring
  have hre : Z1 a (α / 2) + (C1 a).re = ((1 - a)⁻¹).re - α / 2 := by
    unfold Z1
    have := congrArg Complex.re hsum
    simp only [Complex.add_re] at this
    linarith
  rw [hre]
  have hns : 0 < Complex.normSq (1 - a) := Complex.normSq_pos.2 h1a
  have hinv_re : ((1 - a)⁻¹).re = (1 - a.re) / Complex.normSq (1 - a) := by
    rw [Complex.inv_re, Complex.sub_re, Complex.one_re]
  rw [hinv_re]
  have hlt : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) < 1 := by
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [h.1, norm_nonneg (((1 - α : ℝ) : ℂ) + (α : ℂ) * a)]
  have hid : 2 * α * Complex.normSq (1 - a) * ((1 - a.re) / Complex.normSq (1 - a) - α / 2) =
      1 - Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) := by
    have hne : Complex.normSq (1 - a) ≠ 0 := hns.ne'
    have hexp1 : Complex.normSq (1 - a) = (1 - a.re) ^ 2 + a.im ^ 2 := by
      simp [Complex.normSq_apply]; ring
    have hexp2 : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) =
        (1 - α + α * a.re) ^ 2 + (α * a.im) ^ 2 := by
      simp [Complex.normSq_apply]; ring
    field_simp [hne]
    rw [mul_comm a (α : ℂ), hexp1, hexp2]
    ring
  have hpos_prod : 0 < 2 * α * Complex.normSq (1 - a) *
      ((1 - a.re) / Complex.normSq (1 - a) - α / 2) := by
    rw [hid]; linarith
  have hfac_pos : 0 < 2 * α * Complex.normSq (1 - a) := by positivity
  exact pos_of_mul_pos_right hpos_prod hfac_pos.le

lemma Admissible1.neg {α : ℝ} {a : ℂ} (h : Admissible1 α a) : Admissible1 α (-a) := by
  refine ⟨?_, ?_⟩
  · simpa [mul_neg, sub_eq_add_neg] using h.2
  · simpa [mul_neg, sub_neg_eq_add] using h.1

lemma Admissible1.Z1_sub_re_C1_pos {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    0 < Z1 a (α / 2) - (C1 a).re := by
  have hneg := h.neg.Z1_add_re_C1_pos hα
  have hZ : Z1 (-a) (α / 2) = Z1 a (α / 2) := by simp [Z1, A1]
  have hC : (C1 (-a)).re = -(C1 a).re := by simp [C1]
  linarith

lemma Admissible1.Z1_pos {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    0 < Z1 a (α / 2) := by
  linarith [h.Z1_add_re_C1_pos hα, h.Z1_sub_re_C1_pos hα]

lemma Admissible1.T1_pos {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    0 < T1 a (α / 2) := by
  have hZ := h.Z1_pos hα
  have hp := mul_pos (h.Z1_add_re_C1_pos hα) (h.Z1_sub_re_C1_pos hα)
  unfold T1 Kr1
  rw [show Z1 a (α / 2) - (C1 a).re ^ 2 / Z1 a (α / 2) =
      ((Z1 a (α / 2) + (C1 a).re) * (Z1 a (α / 2) - (C1 a).re)) / Z1 a (α / 2) by
    field_simp [hZ.ne']; ring]
  exact div_pos hp hZ

lemma E1_nonneg {a : ℂ} {j : ℝ} (hZ : 0 < Z1 a j) : 0 ≤ E1 a j := by
  unfold E1 Kr1 Ki1
  positivity

lemma Admissible1.B01_pos {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    0 < B01 a (α / 2) := by
  unfold B01
  linarith [h.T1_pos hα, E1_nonneg (h.Z1_pos hα)]

/-- Exact scalar determinant bound: `2 |1 - a²|² Z₁ B₀₁ ≥ (1 - j + j |a|²)²`. -/
lemma oneCoord_det_lower {α : ℝ} (hα : 0 < α) {a : ℂ} (h : Admissible1 α a) :
    (1 - α / 2 + α / 2 * ‖a‖ ^ 2) ^ 2 ≤
      2 * Complex.normSq (1 - a ^ 2) * Z1 a (α / 2) * B01 a (α / 2) := by
  set j := α / 2
  have hZ : 0 < Z1 a j := h.Z1_pos hα
  have hT : 0 < T1 a j := h.T1_pos hα
  have hns : 0 < Complex.normSq (1 - a ^ 2) := Complex.normSq_pos.2 h.one_sub_sq_ne_zero
  have h2ZB : 2 * Z1 a j * B01 a j =
      Z1 a j ^ 2 + (C1 a).im ^ 2 + Z1 a j * T1 a j := by
    unfold B01 E1 T1 Kr1 Ki1
    field_simp [hZ.ne']
    ring
  have hA_re : (A1 a).re = (1 - a.re ^ 2 + a.im ^ 2) / Complex.normSq (1 - a ^ 2) := by
    unfold A1
    rw [Complex.inv_re]
    congr 1
    simp [sq, Complex.sub_re, Complex.mul_re]; ring
  have hC_im : (C1 a).im = a.im * (1 + a.re ^ 2 + a.im ^ 2) / Complex.normSq (1 - a ^ 2) := by
    unfold C1
    rw [Complex.mul_im, Complex.inv_re, Complex.inv_im]
    have h1 : (1 - a ^ 2).re = 1 - a.re ^ 2 + a.im ^ 2 := by
      simp [sq, Complex.sub_re, Complex.mul_re]; ring
    have h2 : (1 - a ^ 2).im = -(2 * a.re * a.im) := by
      simp [sq, Complex.sub_im, Complex.mul_im]; ring
    rw [h1, h2]
    field_simp [hns.ne']
    ring
  have hM : Complex.normSq (1 - a ^ 2) =
      (1 - a.re ^ 2 + a.im ^ 2) ^ 2 + 4 * a.re ^ 2 * a.im ^ 2 := by
    simp [Complex.normSq_apply, sq, Complex.sub_re, Complex.sub_im,
      Complex.mul_re, Complex.mul_im]
    ring
  have hnorma : ‖a‖ ^ 2 = a.re ^ 2 + a.im ^ 2 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  have hid : Complex.normSq (1 - a ^ 2) * (Z1 a j ^ 2 + (C1 a).im ^ 2) =
      (1 - j + j * ‖a‖ ^ 2) ^ 2 + (1 - 2 * j) ^ 2 * a.im ^ 2 := by
    unfold Z1
    rw [hA_re, hC_im, hnorma]
    have hne : Complex.normSq (1 - a ^ 2) ≠ 0 := hns.ne'
    apply mul_left_cancel₀ hne
    have hcel : Complex.normSq (1 - a ^ 2) * (Complex.normSq (1 - a ^ 2) *
        (((1 - a.re ^ 2 + a.im ^ 2) / Complex.normSq (1 - a ^ 2) - j) ^ 2 +
          (a.im * (1 + a.re ^ 2 + a.im ^ 2) / Complex.normSq (1 - a ^ 2)) ^ 2)) =
        (1 - a.re ^ 2 + a.im ^ 2 - j * Complex.normSq (1 - a ^ 2)) ^ 2 +
          (a.im * (1 + a.re ^ 2 + a.im ^ 2)) ^ 2 := by
      field_simp [hne]
    rw [hcel, hM]
    ring
  calc (1 - j + j * ‖a‖ ^ 2) ^ 2
      ≤ (1 - j + j * ‖a‖ ^ 2) ^ 2 + (1 - 2 * j) ^ 2 * a.im ^ 2 := by
        nlinarith [sq_nonneg ((1 - 2 * j) * a.im)]
    _ = Complex.normSq (1 - a ^ 2) * (Z1 a j ^ 2 + (C1 a).im ^ 2) := hid.symm
    _ ≤ Complex.normSq (1 - a ^ 2) *
          (Z1 a j ^ 2 + (C1 a).im ^ 2 + Z1 a j * T1 a j) := by
        nlinarith [mul_pos hns (mul_pos hZ hT)]
    _ = 2 * Complex.normSq (1 - a ^ 2) * Z1 a j * B01 a j := by
        rw [← h2ZB]; ring

/-! ### 3. Holomorphic 1D Gaussian correlation `Hhol1` and `L²` Schur bound -/

def kExp1 (a : ℂ) (u v : ℝ) : ℂ :=
  -(A1 a) * ((u ^ 2 + v ^ 2 : ℝ) : ℂ) / 2 + C1 a * ((u * v : ℝ) : ℂ)

def kHol1 (a : ℂ) (x y : ℝ × ℝ) : ℂ :=
  (((2 * π) ^ 2 : ℝ) : ℂ)⁻¹ * (1 - a ^ 2)⁻¹ * cexp (kExp1 a x.1 y.1 + kExp1 a x.2 y.2)

/-- Holomorphic continuation of `𝔼[conj (f X) * g Y]` for one circular Gaussian coordinate with
cross-covariance `a`. -/
def Hhol1 (f g : ℂ → ℂ) (a : ℂ) : ℂ :=
  ∫ q : (ℝ × ℝ) × (ℝ × ℝ), conj (f (toC' q.1)) * g (toC' q.2) * kHol1 a q.1 q.2

def cst1 (a : ℂ) (j : ℝ) : ℂ :=
  (((2 * π) ^ 2 : ℝ) : ℂ)⁻¹ * (1 - a ^ 2)⁻¹ * ((π / j : ℝ) : ℂ)

def L1s (a : ℂ) (j : ℝ) (u v : ℝ) : ℂ :=
  cexp (-((A1 a - (j : ℂ))) * ((u ^ 2 + v ^ 2 : ℝ) : ℂ) / 2 + C1 a * ((u * v : ℝ) : ℂ))

def L2 (a : ℂ) (j : ℝ) (x y : ℝ × ℝ) : ℂ :=
  cst1 a j * (L1s a j x.1 y.1 * L1s a j x.2 y.2)

def gw1 (j : ℝ) (g : ℂ → ℂ) (y : ℝ × ℝ) : ℂ :=
  g (toC' y) * (phi1 j y : ℂ)

private lemma exp_factor1 (K c p q e e2 e3 r1 r2 : ℂ)
    (h : e = r1 + e2 + e3 + r2) (hK : K = c * p * q) :
    K * cexp e = (p * cexp r1) * (c * (cexp e2 * cexp e3)) * (q * cexp r2) := by
  rw [h, hK, Complex.exp_add, Complex.exp_add, Complex.exp_add]; ring

lemma kHol1_eq (a : ℂ) {j : ℝ} (hj : 0 < j) (x y : ℝ × ℝ) :
    kHol1 a x y = (phi1 j x : ℂ) * L2 a j x y * (phi1 j y : ℂ) := by
  have hj' : (j : ℂ) ≠ 0 := by exact_mod_cast hj.ne'
  have hπ : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hsq : ((√(j / π) : ℝ) : ℂ) * ((√(j / π) : ℝ) : ℂ) = (j : ℂ) / (π : ℂ) := by
    rw [← Complex.ofReal_mul, Real.mul_self_sqrt (div_nonneg hj.le Real.pi_pos.le),
      Complex.ofReal_div]
  simp only [kHol1, kExp1, phi1, L2, L1s, cst1]
  push_cast
  refine exp_factor1 _ _ ((√(j / π) : ℝ) : ℂ) ((√(j / π) : ℝ) : ℂ) _ _ _ _ _ (by ring) ?_
  calc (((2 : ℂ) * ↑π) ^ 2)⁻¹ * (1 - a ^ 2)⁻¹
      = (((2 : ℂ) * ↑π) ^ 2)⁻¹ * (1 - a ^ 2)⁻¹ * (↑π / ↑j) * ((j : ℂ) / (π : ℂ)) := by
        field_simp [hj', hπ]
    _ = (((2 : ℂ) * ↑π) ^ 2)⁻¹ * (1 - a ^ 2)⁻¹ * (↑π / ↑j) *
          (((√(j / π) : ℝ) : ℂ) * ((√(j / π) : ℝ) : ℂ)) := by rw [hsq]
    _ = _ := by ring

lemma Hhol1_eq (a : ℂ) {j : ℝ} (hj : 0 < j) (f g : ℂ → ℂ) :
    Hhol1 f g a =
      ∫ q : (ℝ × ℝ) × (ℝ × ℝ), conj (gw1 j f q.1) * (L2 a j q.1 q.2 * gw1 j g q.2) := by
  unfold Hhol1
  refine congrArg (integral _) (funext fun q ↦ ?_)
  rw [kHol1_eq a hj q.1 q.2]
  simp only [gw1, map_mul, Complex.conj_ofReal]
  ring

/-! ### 4. Scalar `L*L` kernel `P1s`, Schur row bounds, and `norm_Hhol1_le` -/

def P1s (a : ℂ) (j : ℝ) (v v' : ℝ) : ℝ :=
  √(π / Z1 a j) * Real.exp (-B01 a j * (v ^ 2 + v' ^ 2) / 2 + E1 a j * v * v')

lemma P1s_nonneg (a : ℂ) (j : ℝ) (v v' : ℝ) : 0 ≤ P1s a j v v' :=
  mul_nonneg (Real.sqrt_nonneg _) (Real.exp_pos _).le

lemma integral_M1s (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (v v' : ℝ) :
    ∫ u : ℝ, conj (L1s a j u v) * L1s a j u v' =
      ((√(π / Z1 a j) : ℝ) : ℂ) *
        cexp (-(conj (A1 a) - (j : ℂ)) * (v : ℂ) ^ 2 / 2 -
          (A1 a - (j : ℂ)) * (v' : ℂ) ^ 2 / 2 +
          (conj (C1 a) * (v : ℂ) + C1 a * (v' : ℂ)) ^ 2 / (4 * (Z1 a j : ℂ))) := by
  have hb : (-(Z1 a j : ℂ)).re < 0 := by simp [hZ]
  have hq := integral_cexp_quadratic hb (conj (C1 a) * (v : ℂ) + C1 a * (v' : ℂ))
    (-(conj (A1 a) - (j : ℂ)) * (v : ℂ) ^ 2 / 2 - (A1 a - (j : ℂ)) * (v' : ℂ) ^ 2 / 2)
  have h2re : conj (A1 a) + A1 a = 2 * ((A1 a).re : ℂ) := by
    apply Complex.ext
    · simp; ring
    · simp
  have heq : ∀ u : ℝ, conj (L1s a j u v) * L1s a j u v' =
      cexp (-(Z1 a j : ℂ) * (u : ℂ) ^ 2 +
        (conj (C1 a) * (v : ℂ) + C1 a * (v' : ℂ)) * (u : ℂ) +
        (-(conj (A1 a) - (j : ℂ)) * (v : ℂ) ^ 2 / 2 -
          (A1 a - (j : ℂ)) * (v' : ℂ) ^ 2 / 2)) := by
    intro u
    simp only [L1s, ← Complex.exp_conj, ← Complex.exp_add, map_add, map_sub, map_neg,
      map_mul, map_div₀, Complex.conj_ofReal, map_ofNat]
    congr 1
    unfold Z1
    push_cast
    linear_combination -((u : ℂ) ^ 2 / 2) * h2re
  simp_rw [heq, hq, neg_neg, Gauss2.cpow_half_of_pos hZ]
  congr 2; ring

lemma norm_M1s (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (v v' : ℝ) :
    ‖∫ u : ℝ, conj (L1s a j u v) * L1s a j u v'‖ = P1s a j v v' := by
  rw [integral_M1s a hZ v v', norm_mul,
    Complex.norm_of_nonneg (Real.sqrt_nonneg _), Complex.norm_exp]
  unfold P1s
  congr 2
  have hZne : Z1 a j ≠ 0 := hZ.ne'
  set w : ℂ := conj (C1 a) * (v : ℂ) + C1 a * (v' : ℂ)
  have hw_re : w.re = (C1 a).re * (v + v') := by simp [w]; ring
  have hw_im : w.im = (C1 a).im * (v' - v) := by simp [w]; ring
  have hw2_re : (w ^ 2).re = (C1 a).re ^ 2 * (v + v') ^ 2 - (C1 a).im ^ 2 * (v' - v) ^ 2 := by
    rw [sq, Complex.mul_re, hw_re, hw_im]; ring
  have hdiv_re : (w ^ 2 / (4 * (Z1 a j : ℂ))).re = (w ^ 2).re / (4 * Z1 a j) := by
    rw [show (4 : ℂ) * (Z1 a j : ℂ) = ((4 * Z1 a j : ℝ) : ℂ) by push_cast; ring,
      Complex.div_ofReal_re]
  have hquad_re :
      (-(conj (A1 a) - (j : ℂ)) * (v : ℂ) ^ 2 / 2 -
        (A1 a - (j : ℂ)) * (v' : ℂ) ^ 2 / 2).re =
      -Z1 a j * (v ^ 2 + v' ^ 2) / 2 := by
    simp [Z1, sq, Complex.mul_re]
    ring
  rw [Complex.add_re, hquad_re, hdiv_re, hw2_re]
  unfold B01 T1 E1 Kr1 Ki1
  field_simp [hZne]
  ring

lemma norm_M2 (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (y y' : ℝ × ℝ) :
    ‖∫ x : ℝ × ℝ, conj (L2 a j x y) * L2 a j x y'‖ =
      ‖cst1 a j‖ ^ 2 * (P1s a j y.1 y'.1 * P1s a j y.2 y'.2) := by
  have he : ∀ x : ℝ × ℝ, conj (L2 a j x y) * L2 a j x y' =
      ((‖cst1 a j‖ ^ 2 : ℝ) : ℂ) *
        ((conj (L1s a j x.1 y.1) * L1s a j x.1 y'.1) *
          (conj (L1s a j x.2 y.2) * L1s a j x.2 y'.2)) := fun x ↦ by
    simp only [L2, map_mul]
    rw [show ((‖cst1 a j‖ ^ 2 : ℝ) : ℂ) = conj (cst1 a j) * cst1 a j by
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]]
    ring
  simp_rw [he]
  rw [integral_const_mul, Measure.volume_eq_prod,
    integral_prod_mul (fun u : ℝ ↦ conj (L1s a j u y.1) * L1s a j u y'.1)
      (fun u : ℝ ↦ conj (L1s a j u y.2) * L1s a j u y'.2),
    norm_mul, norm_mul, norm_M1s a hZ, norm_M1s a hZ,
    Complex.norm_of_nonneg (sq_nonneg _)]

lemma P1s_le_shift (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (v v' : ℝ) :
    P1s a j v v' ≤
      √(π / Z1 a j) * Real.exp (-(B01 a j / 2) * (v' - E1 a j / B01 a j * v) ^ 2) := by
  have hE : 0 ≤ E1 a j := E1_nonneg hZ
  have hB : 0 < B01 a j := by unfold B01; linarith
  unfold P1s
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (Real.sqrt_nonneg _)
  have hdiff : -(B01 a j / 2) * (v' - E1 a j / B01 a j * v) ^ 2 -
      (-B01 a j * (v ^ 2 + v' ^ 2) / 2 + E1 a j * v * v') =
      ((B01 a j - E1 a j) * (B01 a j + E1 a j)) / (2 * B01 a j) * v ^ 2 := by
    field_simp [hB.ne']; ring
  have hTB : B01 a j - E1 a j = T1 a j := by unfold B01; ring
  have hnonneg : 0 ≤ ((B01 a j - E1 a j) * (B01 a j + E1 a j)) / (2 * B01 a j) * v ^ 2 := by
    rw [hTB]; positivity
  linarith

lemma integrable_P1s_right (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (v : ℝ) :
    Integrable (fun v' : ℝ ↦ P1s a j v v') := by
  have hE : 0 ≤ E1 a j := E1_nonneg hZ
  have hB : 0 < B01 a j := by unfold B01; linarith
  have hg : Integrable (fun u : ℝ ↦ Real.exp (-(B01 a j / 2) * u ^ 2)) :=
    integrable_exp_neg_mul_sq (by positivity)
  have hsh := (hg.comp_sub_right (E1 a j / B01 a j * v)).const_mul √(π / Z1 a j)
  refine hsh.mono' (Continuous.aestronglyMeasurable (by unfold P1s; fun_prop))
    (Filter.Eventually.of_forall fun v' ↦ ?_)
  rw [Real.norm_of_nonneg (P1s_nonneg a j v v')]
  exact P1s_le_shift a hZ hT v v'

lemma integral_P1s_right_le (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (v : ℝ) :
    ∫ v' : ℝ, P1s a j v v' ≤ π * √(2 / (Z1 a j * B01 a j)) := by
  have hE : 0 ≤ E1 a j := E1_nonneg hZ
  have hB : 0 < B01 a j := by unfold B01; linarith
  have hg : Integrable (fun u : ℝ ↦ Real.exp (-(B01 a j / 2) * u ^ 2)) :=
    integrable_exp_neg_mul_sq (by positivity)
  have hsh := (hg.comp_sub_right (E1 a j / B01 a j * v)).const_mul √(π / Z1 a j)
  refine (integral_mono (integrable_P1s_right a hZ hT v) hsh (P1s_le_shift a hZ hT v)).trans ?_
  rw [integral_const_mul]
  change √(π / Z1 a j) *
      ∫ v' : ℝ, (fun u : ℝ ↦ Real.exp (-(B01 a j / 2) * u ^ 2))
        (v' - E1 a j / B01 a j * v) ≤ _
  rw [integral_sub_right_eq_self (fun u : ℝ ↦ Real.exp (-(B01 a j / 2) * u ^ 2)),
    integral_gaussian (B01 a j / 2)]
  have hsq : √(π / Z1 a j) * √(π / (B01 a j / 2)) = π * √(2 / (Z1 a j * B01 a j)) := by
    rw [← Real.sqrt_mul (by positivity),
      show (π / Z1 a j) * (π / (B01 a j / 2)) = π ^ 2 * (2 / (Z1 a j * B01 a j)) by
        field_simp [hZ.ne', hB.ne'],
      Real.sqrt_mul (sq_nonneg π), Real.sqrt_sq Real.pi_pos.le]
  exact hsq.le

/-! ### 5. Absolute `L*L` integrability in `L²(muAlpha α)` without `L^∞` bounds -/

lemma norm_L1s (a : ℂ) (j : ℝ) (u v : ℝ) :
    ‖L1s a j u v‖ = Real.exp (-Z1 a j * (u ^ 2 + v ^ 2) / 2 + (C1 a).re * (u * v)) := by
  rw [L1s, Complex.norm_exp]
  congr 1
  simp only [Z1, Complex.add_re, Complex.sub_re, Complex.neg_re, Complex.div_ofNat_re,
    Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im]
  ring

def Qabs1 (a : ℂ) (j : ℝ) (v v' : ℝ) : ℝ :=
  √(π / Z1 a j) * Real.exp (-T1 a j * (v + v') ^ 2 / 4 - Z1 a j * (v - v') ^ 2 / 4)

lemma Qabs1_nonneg (a : ℂ) (j : ℝ) (v v' : ℝ) : 0 ≤ Qabs1 a j v v' :=
  mul_nonneg (Real.sqrt_nonneg _) (Real.exp_pos _).le

lemma integrable_norm_L1s_mul (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (v v' : ℝ) :
    Integrable (fun u : ℝ ↦ ‖L1s a j u v‖ * ‖L1s a j u v'‖) := by
  have heq : ∀ u : ℝ, ‖L1s a j u v‖ * ‖L1s a j u v'‖ =
      Real.exp (-T1 a j * (v + v') ^ 2 / 4 - Z1 a j * (v - v') ^ 2 / 4) *
        Real.exp (-Z1 a j * (u - (C1 a).re / (2 * Z1 a j) * (v + v')) ^ 2) := by
    intro u
    rw [norm_L1s, norm_L1s, ← Real.exp_add, ← Real.exp_add]
    congr 1
    unfold T1 Kr1
    field_simp [hZ.ne']; ring
  simp_rw [heq]
  exact ((integrable_exp_neg_mul_sq hZ).comp_sub_right
    ((C1 a).re / (2 * Z1 a j) * (v + v'))).const_mul _

lemma integral_norm_L1s_mul (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (v v' : ℝ) :
    ∫ u : ℝ, ‖L1s a j u v‖ * ‖L1s a j u v'‖ = Qabs1 a j v v' := by
  have heq : ∀ u : ℝ, ‖L1s a j u v‖ * ‖L1s a j u v'‖ =
      Real.exp (-T1 a j * (v + v') ^ 2 / 4 - Z1 a j * (v - v') ^ 2 / 4) *
        (fun w : ℝ ↦ Real.exp (-Z1 a j * w ^ 2)) (u - (C1 a).re / (2 * Z1 a j) * (v + v')) := by
    intro u
    dsimp only
    rw [norm_L1s, norm_L1s, ← Real.exp_add, ← Real.exp_add]
    congr 1
    unfold T1 Kr1
    field_simp [hZ.ne']; ring
  simp_rw [heq]
  rw [integral_const_mul, integral_sub_right_eq_self (fun w : ℝ ↦ Real.exp (-Z1 a j * w ^ 2)),
    integral_gaussian (Z1 a j), mul_comm]
  rfl

lemma Qabs1_le_gauss (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (v v' : ℝ) :
    Qabs1 a j v v' ≤ √(π / Z1 a j) * Real.exp (-(T1 a j / 2) * v' ^ 2) := by
  unfold Qabs1
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (Real.sqrt_nonneg _)
  have hZT : T1 a j ≤ Z1 a j := by
    unfold T1 Kr1
    have : 0 ≤ (C1 a).re ^ 2 / Z1 a j := by positivity
    linarith
  nlinarith [sq_nonneg (v - v'), sq_nonneg v, hT]

lemma lintegral_Qabs1_le (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (v : ℝ) :
    ∫⁻ v' : ℝ, ENNReal.ofReal (Qabs1 a j v v') ≤
      ENNReal.ofReal (π * √(2 / (Z1 a j * T1 a j))) := by
  have hg : Integrable (fun v' : ℝ ↦ √(π / Z1 a j) * Real.exp (-(T1 a j / 2) * v' ^ 2)) :=
    (integrable_exp_neg_mul_sq (by positivity)).const_mul _
  calc ∫⁻ v' : ℝ, ENNReal.ofReal (Qabs1 a j v v')
      ≤ ∫⁻ v' : ℝ, ENNReal.ofReal (√(π / Z1 a j) * Real.exp (-(T1 a j / 2) * v' ^ 2)) :=
        lintegral_mono fun v' ↦ ENNReal.ofReal_le_ofReal (Qabs1_le_gauss a hZ hT v v')
    _ = ENNReal.ofReal (∫ v' : ℝ, √(π / Z1 a j) * Real.exp (-(T1 a j / 2) * v' ^ 2)) :=
        (ofReal_integral_eq_lintegral_ofReal hg
          (Filter.Eventually.of_forall fun _ ↦ by positivity)).symm
    _ = ENNReal.ofReal (π * √(2 / (Z1 a j * T1 a j))) := by
        congr 1
        rw [integral_const_mul, integral_gaussian (T1 a j / 2),
          ← Real.sqrt_mul (by positivity),
          show (π / Z1 a j) * (π / (T1 a j / 2)) = π ^ 2 * (2 / (Z1 a j * T1 a j)) by
            field_simp [hZ.ne', hT.ne'],
          Real.sqrt_mul (sq_nonneg π), Real.sqrt_sq Real.pi_pos.le]

lemma integrable_tri1 (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j)
    {g : ℂ → ℂ} (hgm : Measurable g) (hg2 : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2)) :
    Integrable (LstarL.tri (L2 a j) (gw1 j g))
      ((volume : Measure (ℝ × ℝ)).prod
        ((volume : Measure (ℝ × ℝ)).prod (volume : Measure (ℝ × ℝ)))) := by
  have hgwm : Measurable (gw1 j g) := (hgm.comp measurable_toC').mul
    (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hL2c : Continuous fun p : (ℝ × ℝ) × (ℝ × ℝ) ↦ L2 a j p.1 p.2 := by
    unfold L2 L1s; fun_prop
  have htrim : Measurable (LstarL.tri (L2 a j) (gw1 j g)) := by
    unfold LstarL.tri
    have hm1 : Measurable fun p : (ℝ × ℝ) × ((ℝ × ℝ) × (ℝ × ℝ)) ↦
        L2 a j p.1 p.2.1 * gw1 j g p.2.1 :=
      (hL2c.measurable.comp (measurable_fst.prodMk (measurable_fst.comp measurable_snd))).mul
        (hgwm.comp (measurable_fst.comp measurable_snd))
    have hm2 : Measurable fun p : (ℝ × ℝ) × ((ℝ × ℝ) × (ℝ × ℝ)) ↦
        L2 a j p.1 p.2.2 * gw1 j g p.2.2 :=
      (hL2c.measurable.comp (measurable_fst.prodMk (measurable_snd.comp measurable_snd))).mul
        (hgwm.comp (measurable_snd.comp measurable_snd))
    exact (Complex.continuous_conj.measurable.comp hm1).mul hm2
  rw [Integrable, and_iff_right htrim.aestronglyMeasurable, HasFiniteIntegral]
  rw [lintegral_prod_symm _ htrim.eNorm.aemeasurable]
  have hinner_x : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      (∫⁻ x : ℝ × ℝ, ‖LstarL.tri (L2 a j) (gw1 j g) (x, q)‖ₑ) =
        ENNReal.ofReal (‖cst1 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
          ENNReal.ofReal (Qabs1 a j q.1.1 q.2.1 * Qabs1 a j q.1.2 q.2.2) := by
    intro q
    have hpt : ∀ x : ℝ × ℝ,
        ‖LstarL.tri (L2 a j) (gw1 j g) (x, q)‖ₑ =
          ENNReal.ofReal (‖cst1 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
            ENNReal.ofReal ((‖L1s a j x.1 q.1.1‖ * ‖L1s a j x.1 q.2.1‖) *
              (‖L1s a j x.2 q.1.2‖ * ‖L1s a j x.2 q.2.2‖)) := by
      intro x
      rw [← ofReal_norm, ← ENNReal.ofReal_mul (by positivity)]
      congr 1
      simp only [LstarL.tri, L2, norm_mul, Complex.norm_conj]
      ring
    simp_rw [hpt]
    rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    congr 1
    have hi1 := integrable_norm_L1s_mul a hZ q.1.1 q.2.1
    have hi2 := integrable_norm_L1s_mul a hZ q.1.2 q.2.2
    have hip := hi1.mul_prod hi2
    rw [Measure.volume_eq_prod,
      ← ofReal_integral_eq_lintegral_ofReal hip
        (Filter.Eventually.of_forall fun _ ↦ by positivity),
      integral_prod_mul (fun u : ℝ ↦ ‖L1s a j u q.1.1‖ * ‖L1s a j u q.2.1‖)
        (fun u : ℝ ↦ ‖L1s a j u q.1.2‖ * ‖L1s a j u q.2.2‖),
      integral_norm_L1s_mul a hZ, integral_norm_L1s_mul a hZ]
  simp_rw [hinner_x]
  set K : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ Qabs1 a j y.1 y'.1 * Qabs1 a j y.2 y'.2
  have hKm : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ K q.1 q.2 :=
    Continuous.measurable (by unfold K Qabs1; fun_prop)
  have hKsymm : ∀ y y', K y y' = K y' y := fun y y' ↦ by
    simp only [K, Qabs1]; congr 2 <;> congr 2 <;> ring
  have hKrow : ∀ y : ℝ × ℝ,
      ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (K y y') ≤
        ENNReal.ofReal (2 * π ^ 2 / (Z1 a j * T1 a j)) := by
    intro y
    have hm1 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a j y.1 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hm2 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs1 a j y.2 v') :=
      Continuous.measurable (by unfold Qabs1; fun_prop) |>.ennreal_ofReal
    have hsp : ∀ y' : ℝ × ℝ,
        ENNReal.ofReal (K y y') =
          ENNReal.ofReal (Qabs1 a j y.1 y'.1) * ENNReal.ofReal (Qabs1 a j y.2 y'.2) :=
      fun y' ↦ ENNReal.ofReal_mul (Qabs1_nonneg a j y.1 y'.1)
    simp_rw [hsp]
    rw [Measure.volume_eq_prod, lintegral_prod_mul hm1.aemeasurable hm2.aemeasurable]
    refine (mul_le_mul' (lintegral_Qabs1_le a hZ hT y.1) (lintegral_Qabs1_le a hZ hT y.2)).trans ?_
    rw [← ENNReal.ofReal_mul (by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    have : (π * √(2 / (Z1 a j * T1 a j))) * (π * √(2 / (Z1 a j * T1 a j))) =
        2 * π ^ 2 / (Z1 a j * T1 a j) := by
      have hsq : √(2 / (Z1 a j * T1 a j)) * √(2 / (Z1 a j * T1 a j)) =
          2 / (Z1 a j * T1 a j) := Real.mul_self_sqrt (by positivity)
      calc (π * √(2 / (Z1 a j * T1 a j))) * (π * √(2 / (Z1 a j * T1 a j)))
          = π ^ 2 * (√(2 / (Z1 a j * T1 a j)) * √(2 / (Z1 a j * T1 a j))) := by ring
        _ = 2 * π ^ 2 / (Z1 a j * T1 a j) := by rw [hsq]; ring
    exact this.le
  have hamgm : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖cst1 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
        ENNReal.ofReal (K q.1 q.2) ≤
      ENNReal.ofReal (‖cst1 a j‖ ^ 2 / 2) *
        (ENNReal.ofReal (‖gw1 j g q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) +
          ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2)) := by
    intro q
    have hK0 : 0 ≤ K q.1 q.2 := mul_nonneg (Qabs1_nonneg _ _ _ _) (Qabs1_nonneg _ _ _ _)
    rw [← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_mul (sq_nonneg _), ← ENNReal.ofReal_add (by positivity) (by positivity),
      ← ENNReal.ofReal_mul (by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    have h2 : 2 * (‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j g q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw1 j g q.1‖ - ‖gw1 j g q.2‖)]
    nlinarith [mul_nonneg (sq_nonneg ‖cst1 a j‖) hK0]
  refine lt_of_le_of_lt (lintegral_mono hamgm) ?_
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine ENNReal.mul_lt_top ENNReal.ofReal_lt_top ?_
  have hmA : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ENNReal.ofReal (‖gw1 j g q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgwm.comp measurable_fst).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  have hmB : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgwm.comp measurable_snd).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  rw [lintegral_add_left hmA]
  have hltG : ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) < ⊤ := by
    have hfi_g := hg2.hasFiniteIntegral
    rw [HasFiniteIntegral] at hfi_g
    refine lt_of_eq_of_lt (lintegral_congr fun y ↦ ?_) hfi_g
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have h1 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j g q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod _ hmA.aemeasurable]
    calc ∫⁻ y : ℝ × ℝ, ∫⁻ y' : ℝ × ℝ,
          ENNReal.ofReal (‖gw1 j g y‖ ^ 2) * ENNReal.ofReal (K y y')
        = ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) *
            ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (K y y') := by
          refine lintegral_congr fun y ↦ ?_
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) *
            ENNReal.ofReal (2 * π ^ 2 / (Z1 a j * T1 a j)) :=
          lintegral_mono fun y ↦ mul_le_mul' le_rfl (hKrow y)
      _ = (∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2)) *
            ENNReal.ofReal (2 * π ^ 2 / (Z1 a j * T1 a j)) :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  have h2 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ hmB.aemeasurable]
    calc ∫⁻ y' : ℝ × ℝ, ∫⁻ y : ℝ × ℝ,
          ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) * ENNReal.ofReal (K y y')
        = ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) *
            ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (K y' y) := by
          refine lintegral_congr fun y' ↦ ?_
          simp_rw [hKsymm _ y']
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) *
            ENNReal.ofReal (2 * π ^ 2 / (Z1 a j * T1 a j)) :=
          lintegral_mono fun y' ↦ mul_le_mul' le_rfl (hKrow y')
      _ = (∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2)) *
            ENNReal.ofReal (2 * π ^ 2 / (Z1 a j * T1 a j)) :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  exact ENNReal.add_lt_top.2 ⟨h1, h2⟩

/-! ### 6. Weighted-`L²` operator norm bound `norm_Hhol1_le` -/

lemma integral_norm_L2_sq_le (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j)
    {g : ℂ → ℂ} (hgm : Measurable g) (hg2 : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2)) :
    ∫ x : ℝ × ℝ, ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ^ 2 ≤
      (‖cst1 a j‖ ^ 2 * (2 * π ^ 2 / (Z1 a j * B01 a j))) *
        ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
  have hint := integrable_tri1 a hZ hT hgm hg2
  refine (LstarL.integral_norm_sq_le (L2 a j) (gw1 j g) hint).trans ?_
  simp_rw [norm_M2 a hZ]
  set P2 : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ P1s a j y.1 y'.1 * P1s a j y.2 y'.2
  have hP2_nonneg : ∀ y y', 0 ≤ P2 y y' := fun y y' ↦
    mul_nonneg (P1s_nonneg _ _ _ _) (P1s_nonneg _ _ _ _)
  have hP2_symm : ∀ y y', P2 y y' = P2 y' y := fun y y' ↦ by
    simp only [P2, P1s]; congr 2 <;> congr 2 <;> ring
  have hP2_int : ∀ y, Integrable (fun y' ↦ P2 y y') := fun y ↦ by
    have h1 := integrable_P1s_right a hZ hT y.1
    have h2 := integrable_P1s_right a hZ hT y.2
    rw [Measure.volume_eq_prod]
    exact h1.mul_prod h2
  have hP2_row : ∀ y, ∫ y', P2 y y' ≤ 2 * π ^ 2 / (Z1 a j * B01 a j) := fun y ↦ by
    have hB : 0 < B01 a j := by unfold B01; linarith [E1_nonneg hZ]
    rw [Measure.volume_eq_prod,
      integral_prod_mul (fun v' : ℝ ↦ P1s a j y.1 v') (fun v' : ℝ ↦ P1s a j y.2 v')]
    refine (mul_le_mul (integral_P1s_right_le a hZ hT y.1) (integral_P1s_right_le a hZ hT y.2)
      (integral_nonneg fun _ ↦ P1s_nonneg _ _ _ _) (by positivity)).trans ?_
    have hsq : √(2 / (Z1 a j * B01 a j)) * √(2 / (Z1 a j * B01 a j)) =
        2 / (Z1 a j * B01 a j) := Real.mul_self_sqrt (by positivity)
    have hval : (π * √(2 / (Z1 a j * B01 a j))) * (π * √(2 / (Z1 a j * B01 a j))) =
        2 * π ^ 2 / (Z1 a j * B01 a j) := by
      calc (π * √(2 / (Z1 a j * B01 a j))) * (π * √(2 / (Z1 a j * B01 a j)))
          = π ^ 2 * (√(2 / (Z1 a j * B01 a j)) * √(2 / (Z1 a j * B01 a j))) := by ring
        _ = 2 * π ^ 2 / (Z1 a j * B01 a j) := by rw [hsq]; ring
    exact hval.le
  have hgwm : Measurable (gw1 j g) := (hgm.comp measurable_toC').mul
    (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hP2m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ P2 q.1 q.2 :=
    Continuous.measurable (by unfold P2 P1s; fun_prop)
  have hrow1_m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ‖gw1 j g q.1‖ ^ 2 * P2 q.1 q.2 :=
    ((hgwm.comp measurable_fst).norm.pow_const 2).mul hP2m
  have hrow2_m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ‖gw1 j g q.2‖ ^ 2 * P2 q.1 q.2 :=
    ((hgwm.comp measurable_snd).norm.pow_const 2).mul hP2m
  have hrow1_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ‖gw1 j g q.1‖ ^ 2 * P2 q.1 q.2) ((volume : Measure (ℝ × ℝ)).prod volume) := by
    rw [integrable_prod_iff hrow1_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun y ↦ ?_, ?_⟩
    · dsimp only
      exact (hP2_int y).const_mul _
    · refine (hg2.mul_const (2 * π ^ 2 / (Z1 a j * B01 a j))).mono'
        hrow1_m.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y ↦ ?_)
      dsimp only
      have hnn : ∀ y', 0 ≤ ‖gw1 j g y‖ ^ 2 * P2 y y' := fun y' ↦
        mul_nonneg (sq_nonneg _) (hP2_nonneg y y')
      have heq : ∫ y', ‖‖gw1 j g y‖ ^ 2 * P2 y y'‖ = ‖gw1 j g y‖ ^ 2 * ∫ y', P2 y y' := by
        simp_rw [Real.norm_of_nonneg (hnn _)]
        exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP2_row y) (sq_nonneg _)
  have hrow2_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ‖gw1 j g q.2‖ ^ 2 * P2 q.1 q.2) ((volume : Measure (ℝ × ℝ)).prod volume) := by
    rw [integrable_prod_iff' hrow2_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun y' ↦ ?_, ?_⟩
    · refine ((hP2_int y').const_mul (‖gw1 j g y'‖ ^ 2)).congr
        (Filter.Eventually.of_forall fun y ↦ ?_)
      dsimp only
      rw [hP2_symm y' y]
    · refine (hg2.mul_const (2 * π ^ 2 / (Z1 a j * B01 a j))).mono'
        hrow2_m.norm.stronglyMeasurable.integral_prod_left'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y' ↦ ?_)
      dsimp only
      have hnn : ∀ y, 0 ≤ ‖gw1 j g y'‖ ^ 2 * P2 y y' := fun y ↦
        mul_nonneg (sq_nonneg _) (hP2_nonneg y y')
      have heq : ∫ y, ‖‖gw1 j g y'‖ ^ 2 * P2 y y'‖ = ‖gw1 j g y'‖ ^ 2 * ∫ y, P2 y' y := by
        simp_rw [Real.norm_of_nonneg (hnn _), hP2_symm _ y']
        exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP2_row y') (sq_nonneg _)
  have hdom_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      (‖cst1 a j‖ ^ 2 / 2) *
        (‖gw1 j g q.1‖ ^ 2 * P2 q.1 q.2 + ‖gw1 j g q.2‖ ^ 2 * P2 q.1 q.2)) := by
    rw [Measure.volume_eq_prod]
    exact (hrow1_int.add hrow2_int).const_mul _
  have hlhs_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖ * (‖cst1 a j‖ ^ 2 * P2 q.1 q.2)) := by
    refine hdom_int.mono'
      ((((hgwm.comp measurable_fst).norm.mul (hgwm.comp measurable_snd).norm).mul
        (hP2m.const_mul _))).aestronglyMeasurable
      (Filter.Eventually.of_forall fun q ↦ ?_)
    rw [Real.norm_of_nonneg
      (mul_nonneg (by positivity) (mul_nonneg (sq_nonneg _) (hP2_nonneg _ _)))]
    have h2 : 2 * (‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j g q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw1 j g q.1‖ - ‖gw1 j g q.2‖)]
    nlinarith [mul_nonneg (sq_nonneg ‖cst1 a j‖) (hP2_nonneg q.1 q.2)]
  refine (integral_mono hlhs_int hdom_int fun q ↦ ?_).trans ?_
  · have h2 : 2 * (‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j g q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw1 j g q.1‖ - ‖gw1 j g q.2‖)]
    nlinarith [mul_nonneg (sq_nonneg ‖cst1 a j‖) (hP2_nonneg q.1 q.2)]
  · rw [Measure.volume_eq_prod, integral_const_mul, integral_add hrow1_int hrow2_int]
    have hi1 : ∫ q : (ℝ × ℝ) × (ℝ × ℝ), ‖gw1 j g q.1‖ ^ 2 * P2 q.1 q.2 ∂(volume.prod volume) ≤
        (2 * π ^ 2 / (Z1 a j * B01 a j)) * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
      rw [integral_prod _ hrow1_int]
      simp_rw [integral_const_mul]
      rw [mul_comm (2 * π ^ 2 / (Z1 a j * B01 a j)), ← integral_mul_const]
      have hint_l : Integrable (fun x : ℝ × ℝ ↦ ‖gw1 j g x‖ ^ 2 * ∫ y' : ℝ × ℝ, P2 x y') :=
        hrow1_int.integral_prod_left.congr
          (Filter.Eventually.of_forall fun x ↦ by dsimp only; exact integral_const_mul _ _)
      exact integral_mono hint_l (hg2.mul_const _) fun y ↦
        mul_le_mul_of_nonneg_left (hP2_row y) (sq_nonneg _)
    have hi2 : ∫ q : (ℝ × ℝ) × (ℝ × ℝ), ‖gw1 j g q.2‖ ^ 2 * P2 q.1 q.2 ∂(volume.prod volume) ≤
        (2 * π ^ 2 / (Z1 a j * B01 a j)) * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
      rw [integral_prod_symm _ hrow2_int]
      simp_rw [hP2_symm _ _, integral_const_mul]
      rw [mul_comm (2 * π ^ 2 / (Z1 a j * B01 a j)), ← integral_mul_const]
      have hint_r : Integrable (fun y' : ℝ × ℝ ↦ ‖gw1 j g y'‖ ^ 2 * ∫ y : ℝ × ℝ, P2 y' y) :=
        hrow2_int.integral_prod_right.congr
          (Filter.Eventually.of_forall fun y' ↦ by
            dsimp only
            simp_rw [hP2_symm _ y']
            exact integral_const_mul _ _)
      exact integral_mono hint_r (hg2.mul_const _) fun y' ↦
        mul_le_mul_of_nonneg_left (hP2_row y') (sq_nonneg _)
    nlinarith [sq_nonneg ‖cst1 a j‖]

/-- **One-coordinate weighted-`L²` Gaussian Schur inequality**: for `0 < α` with
`Admissible1 α a` and any `f, g ∈ L²(muAlpha α)` (without any `L^∞` bound),
`‖Hhol1 f g a‖ ≤ detCost1 α ‖a‖ * √(∫ ‖f‖² ∂muAlpha α) * √(∫ ‖g‖² ∂muAlpha α)`. -/
theorem norm_Hhol1_le {α : ℝ} (hα : 0 < α) {a : ℂ} (hadm : Admissible1 α a)
    {f g : ℂ → ℂ} (hfm : Measurable f) (hgm : Measurable g)
    (hfi : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    ‖Hhol1 f g a‖ ≤
      detCost1 α ‖a‖ *
        √(∫ z, ‖f z‖ ^ 2 ∂(muAlpha α)) * √(∫ z, ‖g z‖ ^ 2 ∂(muAlpha α)) := by
  set j := α / 2
  have hj : 0 < j := by positivity
  have hZ : 0 < Z1 a j := hadm.Z1_pos hα
  have hT : 0 < T1 a j := hadm.T1_pos hα
  have hB : 0 < B01 a j := hadm.B01_pos hα
  have hns : 0 < Complex.normSq (1 - a ^ 2) := Complex.normSq_pos.2 hadm.one_sub_sq_ne_zero
  have hgw_sq : ∀ (h : ℂ → ℂ) (y : ℝ × ℝ),
      ‖gw1 j h y‖ ^ 2 = phi1 j y ^ 2 * ‖h (toC' y)‖ ^ 2 := fun h y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]
    ring
  have hfi_p : Integrable (fun x : ℝ × ℝ ↦ ‖gw1 j f x‖ ^ 2) := by
    simp_rw [hgw_sq]
    exact (integrable_muAlpha_iff (hfm.norm.pow_const 2)).1 hfi
  have hgi_p : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw_sq]
    exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hnf_eq : ∫ z, ‖f z‖ ^ 2 ∂(muAlpha α) = ∫ x : ℝ × ℝ, ‖gw1 j f x‖ ^ 2 := by
    rw [integral_muAlpha_eq_phi1 hfi.aestronglyMeasurable]
    simp_rw [hgw_sq, smul_eq_mul]; rfl
  have hng_eq : ∫ z, ‖g z‖ ^ 2 ∂(muAlpha α) = ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
    rw [integral_muAlpha_eq_phi1 hgi.aestronglyMeasurable]
    simp_rw [hgw_sq, smul_eq_mul]; rfl
  have hdc0 : 0 ≤ detCost1 α ‖a‖ := by
    have hp1 : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) < 1 := by
      rw [Complex.normSq_eq_norm_sq]
      nlinarith [hadm.1, norm_nonneg (((1 - α : ℝ) : ℂ) + (α : ℂ) * a)]
    have hp2 : Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) < 1 := by
      rw [Complex.normSq_eq_norm_sq]
      nlinarith [hadm.2, norm_nonneg (((1 - α : ℝ) : ℂ) - (α : ℂ) * a)]
    have hsum_ns : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) +
        Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) =
        2 * ((1 - α) ^ 2 + α ^ 2 * ‖a‖ ^ 2) := by
      rw [← Complex.normSq_eq_norm_sq]
      simp [Complex.normSq_apply]; ring
    have hden : 0 < 1 - α / 2 + α / 2 * ‖a‖ ^ 2 := by
      nlinarith [sq_nonneg ‖a‖, hα]
    unfold detCost1
    positivity
  rw [hnf_eq, hng_eq, Hhol1_eq a hj f g]
  by_cases hint : Integrable
      (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ conj (gw1 j f q.1) * (L2 a j q.1 q.2 * gw1 j g q.2))
  swap
  · rw [integral_undef hint, norm_zero]
    positivity
  rw [Measure.volume_eq_prod] at hint ⊢
  rw [integral_prod _ hint]
  simp_rw [integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans ?_
  simp_rw [norm_mul, Complex.norm_conj]
  have hint3 := integrable_tri1 a hZ hT hgm hgi_p
  have hLg2 : Integrable (fun x : ℝ × ℝ ↦ ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ^ 2) := by
    refine (hint3.integral_prod_left.re).congr (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [RCLike.re_to_complex]
    exact (LstarL.norm_integral_sq (fun y ↦ L2 a j x y * gw1 j g y)).symm
  -- Cost constant inequality: `‖cst1 a j‖² * (2 π² / (Z₁ B₀₁)) ≤ (detCost1 α ‖a‖)²`.
  have hcost_sq : ‖cst1 a j‖ ^ 2 * (2 * π ^ 2 / (Z1 a j * B01 a j)) ≤ detCost1 α ‖a‖ ^ 2 := by
    have hcst : ‖cst1 a j‖ ^ 2 =
        1 / (16 * j ^ 2 * π ^ 2 * Complex.normSq (1 - a ^ 2)) := by
      have hn1 : ‖cst1 a j‖ = ((2 * π) ^ 2)⁻¹ * ‖1 - a ^ 2‖⁻¹ * (π / j) := by
        unfold cst1
        rw [norm_mul, norm_mul, norm_inv, norm_inv,
          Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 * π) ^ 2),
          Complex.norm_of_nonneg (div_nonneg Real.pi_pos.le hj.le)]
      rw [hn1, mul_pow, mul_pow, inv_pow, inv_pow, ← Complex.normSq_eq_norm_sq]
      have hπ : π ≠ 0 := Real.pi_ne_zero
      field_simp [hπ, hj.ne', hns.ne']
      ring
    rw [hcst]
    have hlhs : 1 / (16 * j ^ 2 * π ^ 2 * Complex.normSq (1 - a ^ 2)) *
        (2 * π ^ 2 / (Z1 a j * B01 a j)) =
        1 / (4 * j ^ 2 * (2 * Complex.normSq (1 - a ^ 2) * Z1 a j * B01 a j)) := by
      have hπ : π ≠ 0 := Real.pi_ne_zero
      field_simp [hπ, hj.ne', hns.ne', hZ.ne', hB.ne']
      ring
    have hrhs : detCost1 α ‖a‖ ^ 2 =
        1 / (4 * j ^ 2 * (1 - j + j * ‖a‖ ^ 2) ^ 2) := by
      unfold detCost1
      have : α = 2 * j := by ring
      rw [this]
      field_simp [hj.ne']
      ring
    rw [hlhs, hrhs]
    have hdet := oneCoord_det_lower hα hadm
    have h1j_pos : 0 < 1 - j + j * ‖a‖ ^ 2 := by
      have hZplus := hadm.Z1_add_re_C1_pos hα
      have hZminus := hadm.Z1_sub_re_C1_pos hα
      -- Also direct from `Admissible1`: `(1 - α)² + α² ‖a‖² < 1` after averaging both signs
      have hp1 : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) < 1 := by
        rw [Complex.normSq_eq_norm_sq]
        nlinarith [hadm.1, norm_nonneg (((1 - α : ℝ) : ℂ) + (α : ℂ) * a)]
      have hp2 : Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) < 1 := by
        rw [Complex.normSq_eq_norm_sq]
        nlinarith [hadm.2, norm_nonneg (((1 - α : ℝ) : ℂ) - (α : ℂ) * a)]
      have hsum_ns : Complex.normSq (((1 - α : ℝ) : ℂ) + (α : ℂ) * a) +
          Complex.normSq (((1 - α : ℝ) : ℂ) - (α : ℂ) * a) =
          2 * ((1 - α) ^ 2 + α ^ 2 * ‖a‖ ^ 2) := by
        rw [← Complex.normSq_eq_norm_sq]
        simp [Complex.normSq_apply]; ring
      have hlt2 : (1 - α) ^ 2 + α ^ 2 * ‖a‖ ^ 2 < 1 := by linarith
      have hsub : 1 - j + j * ‖a‖ ^ 2 > 0 := by
        have : α = 2 * j := by ring
        nlinarith [sq_nonneg ‖a‖, hj]
      exact hsub
    exact one_div_le_one_div_of_le (by positivity)
      (mul_le_mul_of_nonneg_left hdet (by positivity))
  have hB_bound : ∫ x : ℝ × ℝ, ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ^ 2 ≤
      detCost1 α ‖a‖ ^ 2 * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 :=
    (integral_norm_L2_sq_le a hZ hT hgm hgi_p).trans
      (mul_le_mul_of_nonneg_right hcost_sq (integral_nonneg fun _ ↦ sq_nonneg _))
  -- Cauchy-Schwarz via AM-GM scaling `SchurMain.le_sqrt_of_amgm`
  set Nf := ∫ x : ℝ × ℝ, ‖gw1 j f x‖ ^ 2
  set Ng := ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2
  have hNf0 : 0 ≤ Nf := integral_nonneg fun _ ↦ sq_nonneg _
  have hNg0 : 0 ≤ Ng := integral_nonneg fun _ ↦ sq_nonneg _
  have hK0 : 0 ≤ Nf * (detCost1 α ‖a‖ ^ 2 * Ng) := by positivity
  have hcs : ∫ x : ℝ × ℝ, ‖gw1 j f x‖ * ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ≤
      √(Nf * (detCost1 α ‖a‖ ^ 2 * Ng)) := by
    rcases hNf0.lt_or_eq with hNf_pos | hNf_zero
    · refine le_of_forall_pos_lt_add fun ε hε ↦ ?_
      let K := Nf * (detCost1 α ‖a‖ ^ 2 * Ng)
      let s := √K + ε / 2
      have hs : 0 < s := by positivity
      let t := s / Nf
      have ht : 0 < t := div_pos hs hNf_pos
      have ham : ∫ x : ℝ × ℝ, ‖gw1 j f x‖ * ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ≤
          (t * Nf + (detCost1 α ‖a‖ ^ 2 * Ng) / t) / 2 := by
        calc ∫ x : ℝ × ℝ, ‖gw1 j f x‖ * ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖
            ≤ ∫ x : ℝ × ℝ,
                (t * ‖gw1 j f x‖ ^ 2 +
                  ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ^ 2 / t) / 2 :=
              integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ by positivity)
                (((hfi_p.const_mul t).add (hLg2.div_const t)).div_const 2)
                (Filter.Eventually.of_forall fun _ ↦ SchurMain.mul_le_amgm ht)
          _ = (t * Nf + (∫ x : ℝ × ℝ, ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ ^ 2) / t) / 2 := by
              rw [integral_div, integral_add (hfi_p.const_mul t) (hLg2.div_const t),
                integral_const_mul, integral_div]
          _ ≤ (t * Nf + (detCost1 α ‖a‖ ^ 2 * Ng) / t) / 2 := by
              have := div_le_div_of_nonneg_right hB_bound ht.le
              linarith
      have hts : t * Nf = s := div_mul_cancel₀ s hNf_pos.ne'
      have hdiv : (detCost1 α ‖a‖ ^ 2 * Ng) / t = K / s := by
        dsimp only [t, K]; field_simp [hNf_pos.ne', hs.ne']
      have hKs : K / s ≤ s := by
        rw [div_le_iff₀ hs]
        have hsqK : √K ^ 2 = K := Real.sq_sqrt hK0
        have hs_eq : s = √K + ε / 2 := rfl
        rw [hs_eq]
        nlinarith [Real.sqrt_nonneg K, hε]
      rw [hts, hdiv] at ham
      have hs_eq : s = √K + ε / 2 := rfl
      linarith
    · have hzero : ∀ᵐ x : ℝ × ℝ, ‖gw1 j f x‖ ^ 2 = 0 :=
        (integral_eq_zero_iff_of_nonneg_ae
          (Filter.Eventually.of_forall fun _ ↦ sq_nonneg _) hfi_p).1 hNf_zero.symm
      have hint_zero : ∫ x : ℝ × ℝ, ‖gw1 j f x‖ * ‖∫ y : ℝ × ℝ, L2 a j x y * gw1 j g y‖ = 0 := by
        refine integral_eq_zero_of_ae ?_
        filter_upwards [hzero] with x hx
        have hx0 : ‖gw1 j f x‖ = 0 := sq_eq_zero_iff.1 hx
        simp [hx0]
      rw [hint_zero]
      exact Real.sqrt_nonneg _
  refine hcs.trans ?_
  rw [Real.sqrt_mul hNf0, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hdc0]
  ring_nf; exact le_rfl

/-! ### 7. Direct kernel row/column bounds and joint integrability of `Hhol1` -/

lemma norm_L1s_le_shift (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (u v : ℝ) :
    ‖L1s a j u v‖ ≤ Real.exp (-(Z1 a j / 2) * (v - (C1 a).re / Z1 a j * u) ^ 2) := by
  rw [norm_L1s]
  refine Real.exp_le_exp.2 ?_
  have hdiff : -(Z1 a j / 2) * (v - (C1 a).re / Z1 a j * u) ^ 2 -
      (-Z1 a j * (u ^ 2 + v ^ 2) / 2 + (C1 a).re * (u * v)) =
      T1 a j / 2 * u ^ 2 := by
    unfold T1 Kr1
    field_simp [hZ.ne']; ring
  have : 0 ≤ T1 a j / 2 * u ^ 2 := by positivity
  linarith

lemma lintegral_norm_L1s_right_le (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j) (u : ℝ) :
    ∫⁻ v : ℝ, ENNReal.ofReal ‖L1s a j u v‖ ≤ ENNReal.ofReal √(2 * π / Z1 a j) := by
  have hg : Integrable (fun w : ℝ ↦ Real.exp (-(Z1 a j / 2) * w ^ 2)) :=
    integrable_exp_neg_mul_sq (by positivity)
  have hsh := hg.comp_sub_right ((C1 a).re / Z1 a j * u)
  calc ∫⁻ v : ℝ, ENNReal.ofReal ‖L1s a j u v‖
      ≤ ∫⁻ v : ℝ, ENNReal.ofReal (Real.exp (-(Z1 a j / 2) * (v - (C1 a).re / Z1 a j * u) ^ 2)) :=
        lintegral_mono fun v ↦ ENNReal.ofReal_le_ofReal (norm_L1s_le_shift a hZ hT u v)
    _ = ENNReal.ofReal (∫ v : ℝ,
          (fun w : ℝ ↦ Real.exp (-(Z1 a j / 2) * w ^ 2)) (v - (C1 a).re / Z1 a j * u)) :=
        (ofReal_integral_eq_lintegral_ofReal hsh
          (Filter.Eventually.of_forall fun _ ↦ (Real.exp_pos _).le)).symm
    _ = ENNReal.ofReal √(2 * π / Z1 a j) := by
        congr 1
        rw [integral_sub_right_eq_self (fun w : ℝ ↦ Real.exp (-(Z1 a j / 2) * w ^ 2)),
          integral_gaussian (Z1 a j / 2)]
        congr 1; field_simp [hZ.ne']

lemma norm_L1s_symm (a : ℂ) (j : ℝ) (u v : ℝ) : ‖L1s a j u v‖ = ‖L1s a j v u‖ := by
  rw [norm_L1s, norm_L1s]; congr 1; ring

lemma lintegral_norm_L2_right_le (a : ℂ) {j : ℝ} (hZ : 0 < Z1 a j) (hT : 0 < T1 a j)
    (x : ℝ × ℝ) :
    ∫⁻ y : ℝ × ℝ, ENNReal.ofReal ‖L2 a j x y‖ ≤
      ENNReal.ofReal (‖cst1 a j‖ * (2 * π / Z1 a j)) := by
  have hm1 : Measurable fun v : ℝ ↦ ENNReal.ofReal ‖L1s a j x.1 v‖ :=
    Continuous.measurable (by unfold L1s; fun_prop) |>.norm.ennreal_ofReal
  have hm2 : Measurable fun v : ℝ ↦ ENNReal.ofReal ‖L1s a j x.2 v‖ :=
    Continuous.measurable (by unfold L1s; fun_prop) |>.norm.ennreal_ofReal
  have hpt : ∀ y : ℝ × ℝ,
      ENNReal.ofReal ‖L2 a j x y‖ =
        ENNReal.ofReal ‖cst1 a j‖ *
          (ENNReal.ofReal ‖L1s a j x.1 y.1‖ * ENNReal.ofReal ‖L1s a j x.2 y.2‖) := fun y ↦ by
    simp only [L2, norm_mul]
    rw [ENNReal.ofReal_mul (norm_nonneg _), ENNReal.ofReal_mul (norm_nonneg _)]
  simp_rw [hpt]
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top, Measure.volume_eq_prod,
    lintegral_prod_mul hm1.aemeasurable hm2.aemeasurable]
  refine (mul_le_mul' le_rfl (mul_le_mul' (lintegral_norm_L1s_right_le a hZ hT x.1)
    (lintegral_norm_L1s_right_le a hZ hT x.2))).trans ?_
  rw [← ENNReal.ofReal_mul (Real.sqrt_nonneg _), Real.mul_self_sqrt (by positivity),
    ← ENNReal.ofReal_mul (norm_nonneg _)]

lemma norm_L2_symm (a : ℂ) (j : ℝ) (x y : ℝ × ℝ) : ‖L2 a j x y‖ = ‖L2 a j y x‖ := by
  simp only [L2, norm_mul, norm_L1s_symm]

/-- Joint integrability of the `Hhol1` integrand for arbitrary `f, g ∈ L²(muAlpha α)`. -/
theorem integrable_Hhol1 {α : ℝ} (hα : 0 < α) {a : ℂ} (hadm : Admissible1 α a)
    {f g : ℂ → ℂ} (hfm : Measurable f) (hgm : Measurable g)
    (hfi : Integrable (fun z ↦ ‖f z‖ ^ 2) (muAlpha α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    Integrable
      (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ conj (f (toC' q.1)) * g (toC' q.2) * kHol1 a q.1 q.2) := by
  set j := α / 2
  have hj : 0 < j := by positivity
  have hZ : 0 < Z1 a j := hadm.Z1_pos hα
  have hT : 0 < T1 a j := hadm.T1_pos hα
  have hgw_sq : ∀ (h : ℂ → ℂ) (y : ℝ × ℝ),
      ‖gw1 j h y‖ ^ 2 = phi1 j y ^ 2 * ‖h (toC' y)‖ ^ 2 := fun h y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]; ring
  have hfi_p : Integrable (fun x : ℝ × ℝ ↦ ‖gw1 j f x‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha_iff (hfm.norm.pow_const 2)).1 hfi
  have hgi_p : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw_sq]; exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hfwm : Measurable (gw1 j f) := (hfm.comp measurable_toC').mul
    (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hgwm : Measurable (gw1 j g) := (hgm.comp measurable_toC').mul
    (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hL2m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ L2 a j q.1 q.2 :=
    Continuous.measurable (by unfold L2 L1s; fun_prop)
  have heq : (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      conj (f (toC' q.1)) * g (toC' q.2) * kHol1 a q.1 q.2) =
      fun q ↦ conj (gw1 j f q.1) * (L2 a j q.1 q.2 * gw1 j g q.2) := by
    funext q; rw [kHol1_eq a hj q.1 q.2]; simp only [gw1, map_mul, Complex.conj_ofReal]; ring
  rw [heq]
  have hm : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      conj (gw1 j f q.1) * (L2 a j q.1 q.2 * gw1 j g q.2) :=
    (Complex.continuous_conj.measurable.comp (hfwm.comp measurable_fst)).mul
      (hL2m.mul (hgwm.comp measurable_snd))
  rw [Integrable, and_iff_right hm.aestronglyMeasurable, HasFiniteIntegral]
  have hamgm : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      ‖conj (gw1 j f q.1) * (L2 a j q.1 q.2 * gw1 j g q.2)‖ₑ ≤
        ENNReal.ofReal (1 / 2) *
          (ENNReal.ofReal (‖gw1 j f q.1‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖ +
            ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖) := by
    intro q
    rw [← ofReal_norm, ← ENNReal.ofReal_mul (sq_nonneg _), ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_add (by positivity) (by positivity), ← ENNReal.ofReal_mul (by norm_num)]
    refine ENNReal.ofReal_le_ofReal ?_
    simp only [norm_mul, Complex.norm_conj]
    have h2 : 2 * (‖gw1 j f q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j f q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw1 j f q.1‖ - ‖gw1 j g q.2‖)]
    nlinarith [norm_nonneg (L2 a j q.1 q.2)]
  refine lt_of_le_of_lt (lintegral_mono hamgm) ?_
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine ENNReal.mul_lt_top ENNReal.ofReal_lt_top ?_
  have hmA : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ENNReal.ofReal (‖gw1 j f q.1‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖ :=
    ((hfwm.comp measurable_fst).norm.pow_const 2 |>.ennreal_ofReal).mul
      hL2m.norm.ennreal_ofReal
  have hmB : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
      ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖ :=
    ((hgwm.comp measurable_snd).norm.pow_const 2 |>.ennreal_ofReal).mul
      hL2m.norm.ennreal_ofReal
  rw [lintegral_add_left hmA]
  have hltF : ∫⁻ x : ℝ × ℝ, ENNReal.ofReal (‖gw1 j f x‖ ^ 2) < ⊤ := by
    have h := hfi_p.hasFiniteIntegral; rw [HasFiniteIntegral] at h
    refine lt_of_eq_of_lt (lintegral_congr fun x ↦ ?_) h
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have hltG : ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) < ⊤ := by
    have h := hgi_p.hasFiniteIntegral; rw [HasFiniteIntegral] at h
    refine lt_of_eq_of_lt (lintegral_congr fun y ↦ ?_) h
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have h1 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j f q.1‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖ < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod _ hmA.aemeasurable]
    calc ∫⁻ x : ℝ × ℝ, ∫⁻ y : ℝ × ℝ,
          ENNReal.ofReal (‖gw1 j f x‖ ^ 2) * ENNReal.ofReal ‖L2 a j x y‖
        = ∫⁻ x : ℝ × ℝ, ENNReal.ofReal (‖gw1 j f x‖ ^ 2) *
            ∫⁻ y : ℝ × ℝ, ENNReal.ofReal ‖L2 a j x y‖ :=
          lintegral_congr fun _ ↦ lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ x : ℝ × ℝ, ENNReal.ofReal (‖gw1 j f x‖ ^ 2) *
            ENNReal.ofReal (‖cst1 a j‖ * (2 * π / Z1 a j)) :=
          lintegral_mono fun x ↦ mul_le_mul' le_rfl (lintegral_norm_L2_right_le a hZ hT x)
      _ = (∫⁻ x : ℝ × ℝ, ENNReal.ofReal (‖gw1 j f x‖ ^ 2)) *
            ENNReal.ofReal (‖cst1 a j‖ * (2 * π / Z1 a j)) :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltF ENNReal.ofReal_lt_top
  have h2 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal ‖L2 a j q.1 q.2‖ < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ hmB.aemeasurable]
    calc ∫⁻ y : ℝ × ℝ, ∫⁻ x : ℝ × ℝ,
          ENNReal.ofReal (‖gw1 j g y‖ ^ 2) * ENNReal.ofReal ‖L2 a j x y‖
        = ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) *
            ∫⁻ x : ℝ × ℝ, ENNReal.ofReal ‖L2 a j y x‖ := by
          refine lintegral_congr fun y ↦ ?_
          simp_rw [norm_L2_symm _ _ _ y]
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) *
            ENNReal.ofReal (‖cst1 a j‖ * (2 * π / Z1 a j)) :=
          lintegral_mono fun y ↦ mul_le_mul' le_rfl (lintegral_norm_L2_right_le a hZ hT y)
      _ = (∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2)) *
            ENNReal.ofReal (‖cst1 a j‖ * (2 * π / Z1 a j)) :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  exact ENNReal.add_lt_top.2 ⟨h1, h2⟩

end

end Grothe.Upper.Weighted
