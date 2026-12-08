import Grothe.LowerAnalytic.Witness

/-!
# A Gaussian trial bound with its exact cubic error

For the real part of the pairing of the witness on `h + k` and `h - k`, use a
linear trial `ξ` and two cubic trials `B` and `G`. Only the positive cubic square
costs an error. This gives the modulus comparison used in §1 of CONSUMER.txt.

Agent-ID: codex-4db8, #1241.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

variable {n : ℕ}

/-- The sum of the two expected moduli in the trial. -/
noncomputable def trialModuli (L D : L2G n) : ℝ :=
  (∫ x, ‖(L + D) x‖ ∂(stdGaussian (n + n))) + ∫ x, ‖(L - D) x‖ ∂(stdGaussian (n + n))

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

/-- Completing a projected square charges the exact squared distance from the optimizer. -/
theorem projection_charge (K : Submodule ℂ (L2G n)) [K.HasOrthogonalProjection]
    {e : ℝ} (he : 0 < e) (u : L2G n) {G : L2G n} (hG : G ∈ K) :
    e * ‖K.starProjection u‖ ^ 2 = 2 * (inner ℂ G u).re - ‖G‖ ^ 2 / e +
      ‖G - (e : ℂ) • K.starProjection u‖ ^ 2 / e := by
  have hp : inner ℂ G (K.starProjection u) = inner ℂ G u := by
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.2 hG]
  rw [norm_sub_sq (𝕜 := ℂ), inner_smul_right, hp, norm_smul, Complex.norm_real,
    Real.norm_eq_abs, abs_of_pos he]
  change _ = _ + (‖G‖ ^ 2 - 2 * ((e : ℂ) * inner ℂ G u).re + _) / e
  rw [Complex.re_ofReal_mul]
  field_simp
  ring

private theorem polar (e : ℝ) (h k : L2G n) :
    (inner ℂ (h + k) (witness n e 0 (h - k))).re =
      ‖(H10 n).starProjection h‖ ^ 2 - e * ‖(H21 n).starProjection h‖ ^ 2 -
      ‖(H10 n).starProjection k‖ ^ 2 + e * ‖(H21 n).starProjection k‖ ^ 2 := by
  have hs : inner ℂ k (witness n e 0 h) = conj (inner ℂ h (witness n e 0 k)) := by
    rw [← inner_conj_symm]
    simp only [witness, witnessOf_apply, inner_add_left, inner_add_right, inner_sub_left,
      inner_sub_right, inner_smul_left, inner_smul_right,
      Submodule.inner_starProjection_left_eq_right, Complex.conj_ofReal]
  rw [map_sub, inner_add_left, inner_sub_right, inner_sub_right, hs]
  simp only [Complex.sub_re, Complex.add_re, Complex.conj_re, witness, re_inner_witnessOf]
  ring

/-- Keep the visible cubic pairing available for combining two supporting planes. -/
theorem raw_trial {e : ℝ} (he : 0 < e) {h k : L2G n}
    (hf : h + k ∈ Unimod (stdGaussian (n + n))) (hg : h - k ∈ Unimod (stdGaussian (n + n)))
    (L : L2G n) {G ξ : L2G n} (hG : G ∈ H21 n) (hξ : ξ ∈ H10 n) :
    e * ‖(H21 n).starProjection k‖ ^ 2 - ‖(H10 n).starProjection k‖ ^ 2 ≤
      -2 * (inner ℂ L h).re + ‖ξ‖ ^ 2 + trialModuli L (G - ξ) - ‖G‖ ^ 2 / e +
      ‖G - (e : ℂ) • (H21 n).starProjection k‖ ^ 2 / e := by
  have hm := moduli_le hf hg L (G - ξ)
  rw [inner_sub_left, Complex.sub_re] at hm
  have hx := projection_charge (H10 n) (show (0 : ℝ) < 1 by norm_num) k hξ
  simp only [one_mul, Complex.ofReal_one, one_smul, div_one] at hx
  rw [projection_charge (H21 n) he k hG]
  linarith only [hm, hx, sq_nonneg ‖ξ - (H10 n).starProjection k‖]

/-- The trial estimate on unimodular Gaussian inputs. The visible test `A` is arbitrary.
For `A = ℓZ` aligned with the projection of `h`, the linear term is exactly `-2ℓt`. -/
theorem trial_bound {e : ℝ} (he : 0 < e) {h k : L2G n}
    (hf : h + k ∈ Unimod (stdGaussian (n + n))) (hg : h - k ∈ Unimod (stdGaussian (n + n)))
    (A : L2G n) {B G ξ : L2G n} (hB : B ∈ H21 n) (hG : G ∈ H21 n) (hξ : ξ ∈ H10 n) :
    (inner ℂ (h + k) (witness n e 0 (h - k))).re ≤
      ‖(H10 n).starProjection h‖ ^ 2 - 2 * (inner ℂ A h).re + ‖B‖ ^ 2 / e +
      ‖ξ‖ ^ 2 + trialModuli (A + B) (G - ξ) - ‖G‖ ^ 2 / e +
      ‖G - (e : ℂ) • (H21 n).starProjection k‖ ^ 2 / e := by
  have hm := raw_trial he hf hg (A + B) hG hξ
  rw [inner_add_left, Complex.add_re] at hm
  have hb := projection_charge (H21 n) he h ((H21 n).neg_mem hB)
  rw [inner_neg_left, Complex.neg_re, norm_neg] at hb
  rw [polar]
  linarith only [hm, hb,
    div_nonneg (sq_nonneg ‖-B - (e : ℂ) • (H21 n).starProjection h‖) he.le]

/-- A prescribed radius can be smaller or larger than the optimizer's
remote norm. At zero, use any unit vector of the remote subspace. -/
theorem exists_exact_cubic (R : Submodule ℂ (L2G n)) [R.HasOrthogonalProjection]
    (hR : R ≤ H21 n) (hu : ∃ q ∈ R, ‖q‖ = 1)
    {r : ℝ} (hr : 0 ≤ r) {G₀ : L2G n} (hG₀ : G₀ ∈ H21 n) :
    ∃ G ∈ H21 n, ‖R.starProjection G‖ = r ∧
      ‖G - G₀‖ ^ 2 = (r - ‖R.starProjection G₀‖) ^ 2 := by
  let v := R.starProjection G₀
  have hv : v ∈ R := R.starProjection_apply_mem _
  obtain ⟨q, hq, h1, hdir⟩ : ∃ q ∈ R, ‖q‖ = 1 ∧ (‖v‖ : ℂ) • q = v := by
    by_cases hz : v = 0
    · obtain ⟨q, hq, h₁⟩ := hu
      exact ⟨q, hq, h₁, by simp [hz]⟩
    have hn := norm_ne_zero_iff.mpr hz
    refine ⟨(‖v‖ : ℂ)⁻¹ • v, R.smul_mem _ hv, ?_, ?_⟩
    · rw [norm_smul, norm_inv, Complex.norm_real, Real.norm_eq_abs, abs_norm, inv_mul_cancel₀ hn]
    · exact smul_inv_smul₀ (by exact_mod_cast hn) _
  let w := ((r - ‖v‖ : ℝ) : ℂ) • q
  have hw : w ∈ R := R.smul_mem _ hq
  refine ⟨G₀ + w, (H21 n).add_mem hG₀ (hR hw), ?_, ?_⟩
  · rw [map_add, Submodule.starProjection_eq_self_iff.mpr hw]
    change ‖v + ((r - ‖v‖ : ℝ) : ℂ) • q‖ = r
    rw [Complex.ofReal_sub, sub_smul, hdir, add_sub_cancel, norm_smul, h1,
      mul_one, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr]
  · rw [add_sub_cancel_left]
    change ‖((r - ‖v‖ : ℝ) : ℂ) • q‖ ^ 2 = (r - ‖v‖) ^ 2
    rw [norm_smul, h1, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]

/-- Clip just the projection onto a remote subspace of the cubic chaos.
Both the remaining component and the exact distance are recorded. -/
theorem exists_clipped_cubic (R : Submodule ℂ (L2G n)) [R.HasOrthogonalProjection]
    (hR : R ≤ H21 n) {r : ℝ} (hr : 0 ≤ r) {G₀ : L2G n} (hG₀ : G₀ ∈ H21 n) :
    ∃ G ∈ H21 n, G - R.starProjection G = G₀ - R.starProjection G₀ ∧
      ‖R.starProjection G‖ = min ‖R.starProjection G₀‖ r ∧
      ‖G - G₀‖ = max (‖R.starProjection G₀‖ - r) 0 := by
  let q := R.starProjection G₀
  have hq : q ∈ R := R.starProjection_apply_mem _
  rcases le_or_gt ‖q‖ r with hl | hl
  · exact ⟨G₀, hG₀, rfl, (min_eq_left hl).symm, by
      rw [sub_self, norm_zero, max_eq_right (sub_nonpos.mpr hl)]⟩
  have hpos := hr.trans_lt hl
  let a := r / ‖q‖
  have ha : 0 ≤ a := div_nonneg hr hpos.le
  have ha' : a < 1 := (div_lt_one hpos).mpr hl
  have har : a * ‖q‖ = r := div_mul_cancel₀ _ hpos.ne'
  let v := (a : ℂ) • q
  have hv : v ∈ R := R.smul_mem _ hq
  have hp : R.starProjection (G₀ - q + v) = v := by
    rw [map_add, map_sub, Submodule.starProjection_eq_self_iff.mpr hq,
      Submodule.starProjection_eq_self_iff.mpr hv, show R.starProjection G₀ = q from rfl,
      sub_self, zero_add]
  refine ⟨G₀ - q + v, (H21 n).add_mem ((H21 n).sub_mem hG₀ (hR hq)) (hR hv), ?_, ?_, ?_⟩
  · rw [hp, add_sub_cancel_right]
  · rw [hp, min_eq_right hl.le]
    change ‖(a : ℂ) • q‖ = r
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg ha, har]
  · rw [max_eq_left (sub_nonneg.mpr hl.le)]
    have heq : G₀ - q + v - G₀ = ((a - 1 : ℝ) : ℂ) • q := by
      rw [Complex.ofReal_sub, Complex.ofReal_one, sub_smul, one_smul]
      change G₀ - q + v - G₀ = v - q
      abel
    rw [heq, norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_neg (sub_neg.mpr ha')]
    change -(a - 1) * ‖q‖ = ‖q‖ - r
    linarith only [har]

end Grothe.LowerAnalytic.HalfTilt
