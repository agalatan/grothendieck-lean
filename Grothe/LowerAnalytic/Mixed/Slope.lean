-- Grothe/LowerAnalytic/Mixed/Slope.lean
import Grothe.LowerAnalytic.Mixed.Intercept
import Grothe.LowerAnalytic.HalfTiltProjection
import Grothe.LowerAnalytic.ComplexGaussianSymmetry

/-!
# Projection weights from the real conditional slope

Excess §3, equation (3). The conditional coordinate model records a
measure-preserving parametrization of the trial and its real part in
that parametrization. The proof uses no independent-copy assumption
between the slope and the intercept.

The projection and support calculations below adapt the private lemmas
from HalfTiltProjectionDeficit and HalfTiltTrial by codex-4db8.

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.Seven

open MeasureTheory MvPolynomial Real Grothe.Lower HalfTilt

noncomputable section

variable {n m d : ℕ} {h k Z V : L2G n} {r : ℝ}
  {F : MvPolynomial (Fin m) ℝ} {B : (Fin m → ℝ) → ℝ}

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

private theorem support_le (A f : L2G n) (hf : f ∈ Unimod (stdGaussian (n + n))) :
    (inner ℂ A f).re ≤ ∫ x, ‖A x‖ ∂(stdGaussian (n + n)) := by
  have hf' : ∀ᵐ x ∂(stdGaussian (n + n)), ‖f x‖ = 1 := hf
  refine (Complex.re_le_norm _).trans ?_
  rw [inner_L2]
  refine (norm_integral_le_integral_norm _).trans_eq (integral_congr_ae ?_)
  filter_upwards [hf'] with x hx
  rw [norm_mul, Complex.norm_conj, hx, mul_one]

private theorem moduli_le {h k : L2G n} (hf : h + k ∈ Unimod (stdGaussian (n + n)))
    (hg : h - k ∈ Unimod (stdGaussian (n + n))) (L D : L2G n) :
    2 * ((inner ℂ L h).re + (inner ℂ D k).re) ≤ trialModuli L D := by
  refine le_trans (le_of_eq ?_) (add_le_add (support_le (L + D) _ hf) (support_le (L - D) _ hg))
  simp only [inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    Complex.add_re, Complex.sub_re]
  ring

private theorem average (x b : ℝ) :
    (∫ z : ℂ, |x + b*z.re| ∂gaussC) = noise x |b| := by
  let f (z : ℂ) := |x + b*z.re|
  have hi : Integrable f gaussC :=
    ((integrable_const _).add (integrable_id.re.const_mul _)).abs
  have he : (∫ z, f (-z) ∂gaussC) = ∫ z, f z ∂gaussC := by
    have hm : Measurable f := by unfold f; fun_prop
    rw [← integral_map (by fun_prop : Measurable (fun z : ℂ ↦ -z)).aemeasurable
      hm.aestronglyMeasurable, gaussC_map_neg]
  have hi' : Integrable (fun z ↦ f (-z)) gaussC := by
    have hn : MeasurePreserving (fun z : ℂ ↦ -z) gaussC gaussC :=
      ⟨by fun_prop, gaussC_map_neg⟩
    exact hi.comp_measurePreserving hn
  have hu : (∫ z, f z ∂gaussC) + (∫ z, f (-z) ∂gaussC) = 2 * noise x |b| := by
    rw [← integral_add hi hi', noise, ← integral_const_mul]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    simp only [f, Complex.neg_re, mul_neg, ← sub_eq_add_neg, ← abs_mul]
    simp only [abs_eq_max_neg, max_def]
    split_ifs <;> linarith
  rw [he] at hu
  exact (by linarith only [hu] : (∫ z, f z ∂gaussC) = noise x |b|)

private def CircularTrial (W : L2G n) : Prop :=
  2 * (∫ z, ‖W z‖ ∂stdGaussian (n+n)) = π * ∫ z, |(W z).re| ∂stdGaussian (n+n)

private theorem circular_add {L D : L2G n} (hl : L ∈ H10 n) (hd : D ∈ H21 n) :
    CircularTrial (L+D) := by
  let W := fun p : (Fin (n+n) → ℝ) × ℂ ↦ L p.1 + D p.1
  have hm : Measurable W :=
    ((Lp.stronglyMeasurable L).measurable.comp measurable_fst).add
      ((Lp.stronglyMeasurable D).measurable.comp measurable_fst)
  have hi : Integrable W ((stdGaussian (n+n)).prod gaussC) :=
    (((Lp.memLp L).integrable one_le_two).comp_fst gaussC).add
      (((Lp.memLp D).integrable one_le_two).comp_fst gaussC)
  have hp := projected_norm hm hi (by
    intro c hc
    obtain ⟨T, ht, he⟩ := projection_rotation hd hl (Submodule.zero_mem (Kspace n 2)) hc
    refine ⟨T, ht, ?_⟩
    filter_upwards [he] with p h
    unfold W
    rw [h.2.1, h.2.2.1, mul_add])
  unfold W at hp
  rw [integral_fun_fst (fun x ↦ ‖L x + D x‖),
    integral_fun_fst (fun x ↦ |(L x + D x).re|), probReal_univ, one_smul, one_smul] at hp
  have hn : (fun x ↦ ‖(L+D) x‖) =ᵐ[stdGaussian (n+n)] fun x ↦ ‖L x + D x‖ :=
    (Lp.coeFn_add L D).mono fun _ e ↦ congrArg norm e
  have hr : (fun x ↦ |((L+D) x).re|) =ᵐ[stdGaussian (n+n)] fun x ↦ |(L x + D x).re| :=
    (Lp.coeFn_add L D).mono fun _ e ↦ congrArg (fun z : ℂ ↦ |z.re|) e
  unfold CircularTrial
  rwa [integral_congr_ae hn, integral_congr_ae hr]

private theorem average_norm {W : L2G n} (hw : CircularTrial W)
    {T : (Fin m → ℝ) × ℂ → (Fin (n+n) → ℝ)}
    (ht : MeasurePreserving T ((stdGaussian m).prod gaussC) (stdGaussian (n+n)))
    {X A : (Fin m → ℝ) → ℝ}
    (he : ∀ᵐ p ∂(stdGaussian m).prod gaussC, (W (T p)).re = X p.1 + A p.1*p.2.re) :
    2 * (∫ z, ‖W z‖ ∂stdGaussian (n+n)) =
      π * (∫ y, noise (X y) |A y| ∂stdGaussian m) := by
  have hi : Integrable W (stdGaussian (n+n)) := MemLp.integrable one_le_two (Lp.memLp W)
  have hm := (Lp.stronglyMeasurable W).measurable
  unfold CircularTrial at hw
  rw [hw]
  have hh : (∫ z, |(W z).re| ∂stdGaussian (n+n)) =
      ∫ p, |(W (T p)).re| ∂(stdGaussian m).prod gaussC := by
    have hu : Measurable (fun z ↦ |(W z).re|) := by fun_prop
    rw [← integral_map ht.measurable.aemeasurable hu.aestronglyMeasurable, ht.map_eq]
  rw [hh]
  have ha : Integrable (fun p ↦ |(W (T p)).re|) ((stdGaussian m).prod gaussC) :=
    hi.re.abs.comp_measurePreserving ht
  have h : (fun p ↦ |(W (T p)).re|) =ᵐ[(stdGaussian m).prod gaussC]
      (fun p ↦ |X p.1 + A p.1*p.2.re|) := he.mono fun _ eq ↦ congrArg abs eq
  rw [integral_congr_ae h, integral_prod _ (ha.congr h)]
  simp_rw [average]

/-- The trial is a circular pair with real parts rG ± (X + BG),
where G has variance 1/2. Only pointwise identities are needed. -/
structure Model (Z V : L2G n) (F : MvPolynomial (Fin m) ℝ)
    (B : (Fin m → ℝ) → ℝ) where
  split : (Fin m → ℝ) × ℂ → (Fin (n+n) → ℝ)
  law : MeasurePreserving split ((stdGaussian m).prod gaussC) (stdGaussian (n+n))
  linear : Z ∈ H10 n
  cubic : V ∈ H21 n
  z : ∀ᵐ p ∂(stdGaussian m).prod gaussC, (Z (split p)).re = p.2.re
  v : ∀ᵐ p ∂(stdGaussian m).prod gaussC, (V (split p)).re = eval p.1 F + B p.1*p.2.re

theorem Model.trial (hm : Model Z V F B) (hF : Grothe.Janson.WienerChaos d F)
    (hd : 0 < d) (hb : Integrable B (stdGaussian m))
    (hs : Integrable (fun y ↦ B y ^ 2) (stdGaussian m)) (hr : 0 < r)
    (hf : h+k ∈ Unimod (stdGaussian (n+n))) (hg : h-k ∈ Unimod (stdGaussian (n+n))) :
    2 * (r * (inner ℂ Z h).re + (inner ℂ V k).re) ≤
      π/4 + 2 * (∫ y, eval y F ^ 2 ∂stdGaussian m) + r^2 +
      0.65205/r * (∫ y, B y ^ 2 ∂stdGaussian m) := by
  have ht := moduli_le hf hg ((r : ℂ) • Z) V
  rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul, trialModuli] at ht
  have hau := hm.law.quasiMeasurePreserving.ae (Lp.coeFn_smul (r : ℂ) Z)
  have hl := (H10 n).smul_mem (r : ℂ) hm.linear
  have hminus : CircularTrial ((r : ℂ) • Z - V) := by
    rw [sub_eq_add_neg]
    exact circular_add hl ((H21 n).neg_mem hm.cubic)
  have he := average_norm (circular_add hl hm.cubic) hm.law (X := fun y ↦ eval y F) (A := fun y ↦ r+B y)
    (by
      filter_upwards [hm.z, hm.v, hau, hm.law.quasiMeasurePreserving.ae
        (Lp.coeFn_add ((r : ℂ) • Z) V)] with p hz hv hu ha
      rw [ha, Pi.add_apply, hu, Pi.smul_apply, smul_eq_mul, Complex.add_re,
        Complex.re_ofReal_mul, hz, hv]
      ring)
  have he' := average_norm hminus hm.law (X := fun y ↦ -eval y F) (A := fun y ↦ r-B y)
    (by
      filter_upwards [hm.z, hm.v, hau, hm.law.quasiMeasurePreserving.ae
        (Lp.coeFn_sub ((r : ℂ) • Z) V)] with p hz hv hu ha
      rw [ha, Pi.sub_apply, hu, Pi.smul_apply, smul_eq_mul, Complex.sub_re,
        Complex.re_ofReal_mul, hz, hv]
      ring)
  have hn (x a : ℝ) : noise (-x) a = noise x a := by simp only [noise, abs_neg]
  simp_rw [hn] at he'
  have hu := conditional_trial hF hd hb hs hr
  have hi : Integrable (fun _ ↦ r) (stdGaussian m) := integrable_const r
  have hp : Integrable (fun y ↦ noise (eval y F) |r+B y|) (stdGaussian m) :=
    noise_int (integrable_eval F) (hi.add hb).abs
  have hq : Integrable (fun y ↦ noise (eval y F) |r-B y|) (stdGaussian m) :=
    noise_int (integrable_eval F) (hi.sub hb).abs
  rw [integral_div, integral_add hp hq] at hu
  linarith only [ht, he, he', hu]

def realWeight (r : ℝ) := r/0.65205
def pureWeight (r : ℝ) := 2*r/(r+0.65205)
def linearWeight (r : ℝ) := r/(2*r+0.65205)

/-- Excess (3). M contains the remote cubic and imaginary Hermitian energies,
A and D the real Hermitian and holomorphic quadratic energies, and J the
squared norm of the visible linear combination. -/
theorem Model.projection (hm : Model Z V F B) (hF : Grothe.Janson.WienerChaos d F)
    (hd : 0 < d) (hb : Integrable B (stdGaussian m))
    (hs : Integrable (fun y ↦ B y ^ 2) (stdGaussian m)) (hr : 0 < r)
    (hf : h+k ∈ Unimod (stdGaussian (n+n))) (hg : h-k ∈ Unimod (stdGaussian (n+n)))
    {M A D J : ℝ}
    (hpair : (inner ℂ V k).re =
      M + realWeight r*A + pureWeight r*D + linearWeight r*J)
    (hx : 2 * (∫ y, eval y F ^ 2 ∂stdGaussian m) =
      M + pureWeight r^2*D/2 + 2*linearWeight r^2*J)
    (hvar : (∫ y, B y ^ 2 ∂stdGaussian m) =
      realWeight r^2*A + pureWeight r^2*D/2 + linearWeight r^2*J) :
    M + realWeight r*A + pureWeight r*D + linearWeight r*J ≤
      π/4 + r^2 - 2*r*(inner ℂ Z h).re := by
  have ht := hm.trial hF hd hb hs hr hf hg
  rw [hpair, hx, hvar] at ht
  have h₁ : 0.65205*realWeight r = r := by
    unfold realWeight
    exact mul_div_cancel₀ _ (by norm_num)
  have h₂ : (r+0.65205)*pureWeight r = 2*r := by
    unfold pureWeight
    exact mul_div_cancel₀ _ (by positivity)
  have h₃ : (2*r+0.65205)*linearWeight r = r := by
    unfold linearWeight
    exact mul_div_cancel₀ _ (by positivity)
  apply le_of_mul_le_mul_left _ hr
  have hu := mul_le_mul_of_nonneg_left ht hr.le
  rw [mul_add r (_ + r^2), ← mul_assoc r (0.65205/r), mul_div_cancel₀ _ hr.ne'] at hu
  linarith only [hu, congrArg (fun z ↦ realWeight r*A*z) h₁,
    congrArg (fun z ↦ pureWeight r*D*z) h₂, congrArg (fun z ↦ linearWeight r*J*z) h₃]

end

end Grothe.LowerAnalytic.Seven
