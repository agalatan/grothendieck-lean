import Grothe.LowerAnalytic.BufferedCubicRadius
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Degree-5 small-`t` Gaussian-buffer bound (`4.18(a)`) and certified rational cutoffs

For any submodule `K₅ ≤ L2G n` orthogonal to `H₁,₀` and `H₂,₁` (in particular `H₃,₂`), we define
the degree-5 witness

  `witness5 n K₅ e η = P₁,₀ − e P₂,₁ + η P_{K₅}`

and prove:

1. **Polarization (`V5Of_eq`) and 3-subspace Bessel bound (`normSq_three_orthogonal_le`)**:
   `V5Of n K₅ e η f g = t² − e ‖Qh‖² + η ‖R₅h‖² − ‖Pk‖² + e ‖Qk‖² − η ‖R₅k‖²`, with
   `t² + ‖Qh‖² + ‖R₅h‖² ≤ ‖h‖²`.
2. **Elementary shifted-Gaussian lower bound (`shifted_gaussC_norm_ge`) and clipped-payoff
   majorization (`clipped_payoff_le_buffered_gaussC`)**:
   using the 5th-order alternating Taylor bound `e^{-u} ≥ 1 − u + u²/2 − u³/6 + u⁴/24 − u⁵/120`
   on `u ≥ 0` and directional Gaussian averaging, every `w : ℂ` with `‖w‖² ≤ π` satisfies
   `∫ z : ℂ, ‖z + w‖ ∂gaussC ≥ √π / 2 + ‖w‖² / (2 √π)`, whence for all `r ≥ 0` and `η > 0`,
   `2 r + max (η − r) 0 ^ 2 / η ≤ 2 ∫ z : ℂ, ‖(r : ℂ) + (η / √π : ℂ) * z‖ ∂gaussC`.
3. **Theorem `4.18(a)` (`V5Of_le_gaussian_buffer`, `V5Of_le_gaussian_buffer_tuned`)**:
   combining the clipped-payoff bound with `buffered_norm_H21_real_le_sqrt_pi_div_two` proves
   `V5Of n K₅ e η f g ≤ (1 − η) * tOf n f g ^ 2 + e * (π / 4) + η² / (π * e)` for all `n : ℕ`,
   `e > 0`, `η > 0`, and unimodular `(f, g)`, with explicit rational corollaries for `gC`
   (`< 500/701` on `t ≤ 32630364/10⁸`, hence on `t ≤ 3263/10000`) and `g80, g81, g82, g83, g84, gA`
   (`< 1000/1403` on their certified rational `[0, t₁]` intervals).
-/

set_option warningAsError true

open MeasureTheory ProbabilityTheory Real Set Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Section 1: Degree-5 witness, polarization, and 3-subspace Bessel bound -/

/-- The degree-5 witness `P₁,₀ − e P₂,₁ + η P_{K₅}` on `L2G n`. -/
def witness5 (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (e η : ℝ) :
    L2G n →L[ℂ] L2G n :=
  (H10 n).starProjection - (e : ℂ) • (H21 n).starProjection + (η : ℂ) • K₅.starProjection

lemma witness5_apply (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (e η : ℝ)
    (u : L2G n) :
    witness5 n K₅ e η u =
      (H10 n).starProjection u - (e : ℂ) • (H21 n).starProjection u
        + (η : ℂ) • K₅.starProjection u := rfl

/-- `R₅h = P_{K₅} h`. -/
def R5hOf (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (f g : L2G n) : L2G n :=
  K₅.starProjection (hOf n f g)

/-- `R₅k = P_{K₅} k`. -/
def R5kOf (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (f g : L2G n) : L2G n :=
  K₅.starProjection (kOf n f g)

/-- Scalar profile value `V₅ = Re ⟪f, witness5 g⟫`. -/
def V5Of (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (e η : ℝ)
    (f g : L2G n) : ℝ :=
  (inner ℂ f (witness5 n K₅ e η g)).re

lemma inner_witness5_symm (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (e η : ℝ) (x y : L2G n) :
    inner ℂ (witness5 n K₅ e η x) y = inner ℂ x (witness5 n K₅ e η y) := by
  simp only [witness5_apply, inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    inner_smul_left, inner_smul_right, Submodule.inner_starProjection_left_eq_right,
    Complex.conj_ofReal]

lemma re_inner_witness5 (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (e η : ℝ) (u : L2G n) :
    (inner ℂ u (witness5 n K₅ e η u)).re =
      ‖(H10 n).starProjection u‖ ^ 2 - e * ‖(H21 n).starProjection u‖ ^ 2
        + η * ‖K₅.starProjection u‖ ^ 2 := by
  simp only [witness5_apply, inner_add_right, inner_sub_right, inner_smul_right,
    Complex.add_re, Complex.sub_re, Complex.re_ofReal_mul, re_inner_starProjection]

/-- **Polarization identity for `witness5`**. -/
theorem V5Of_eq (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection] (e η : ℝ)
    (f g : L2G n) :
    V5Of n K₅ e η f g =
      tOf n f g ^ 2 - e * ‖QhOf n f g‖ ^ 2 + η * ‖R5hOf n K₅ f g‖ ^ 2
        - ‖PkOf n f g‖ ^ 2 + e * ‖QkOf n f g‖ ^ 2 - η * ‖R5kOf n K₅ f g‖ ^ 2 := by
  have hpolar : (inner ℂ (hOf n f g + kOf n f g) (witness5 n K₅ e η (hOf n f g - kOf n f g))).re
      = (inner ℂ (hOf n f g) (witness5 n K₅ e η (hOf n f g))).re
        - (inner ℂ (kOf n f g) (witness5 n K₅ e η (kOf n f g))).re := by
    rw [map_sub, inner_add_left, inner_sub_right, inner_sub_right]
    have hs : inner ℂ (kOf n f g) (witness5 n K₅ e η (hOf n f g))
        = conj (inner ℂ (hOf n f g) (witness5 n K₅ e η (kOf n f g))) := by
      rw [← inner_conj_symm, inner_witness5_symm]
    rw [hs]
    simp only [Complex.sub_re, Complex.add_re, Complex.conj_re]
    ring
  rw [hOf_add_kOf, hOf_sub_kOf, re_inner_witness5, re_inner_witness5] at hpolar
  unfold V5Of tOf QhOf R5hOf PkOf QkOf R5kOf
  rw [hpolar]
  ring

/-- Three-subspace Bessel inequality for `H10 n`, `H21 n`, and any `K₅` orthogonal to both. -/
theorem normSq_three_orthogonal_le (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) (u : L2G n) :
    ‖(H10 n).starProjection u‖ ^ 2 + ‖(H21 n).starProjection u‖ ^ 2
      + ‖K₅.starProjection u‖ ^ 2 ≤ ‖u‖ ^ 2 := by
  set r := remd (H21 n) (H10 n) u
  have hAB : H21 n ≤ (H10 n)ᗮ := H21_le_orthogonal n
  have hproj10 : K₅.starProjection ((H10 n).starProjection u) = 0 := by
    have hz : inner ℂ ((H10 n).starProjection u) (K₅.starProjection ((H10 n).starProjection u))
        = 0 :=
      (Submodule.mem_orthogonal _ _).1
        (hK10 (K₅.starProjection_apply_mem _)) _ ((H10 n).starProjection_apply_mem u)
    have hsq := (re_inner_starProjection K₅ ((H10 n).starProjection u)).symm
    rw [hz, Complex.zero_re, sq_eq_zero_iff, norm_eq_zero] at hsq
    exact hsq
  have hproj21 : K₅.starProjection ((H21 n).starProjection u) = 0 := by
    have hz : inner ℂ ((H21 n).starProjection u) (K₅.starProjection ((H21 n).starProjection u))
        = 0 :=
      (Submodule.mem_orthogonal _ _).1
        (hK21 (K₅.starProjection_apply_mem _)) _ ((H21 n).starProjection_apply_mem u)
    have hsq := (re_inner_starProjection K₅ ((H21 n).starProjection u)).symm
    rw [hz, Complex.zero_re, sq_eq_zero_iff, norm_eq_zero] at hsq
    exact hsq
  have hK_eq : K₅.starProjection r = K₅.starProjection u := by
    dsimp only [r, remd]
    rw [map_sub, map_sub, hproj21, hproj10, sub_zero, sub_zero]
  have hK_le : ‖K₅.starProjection u‖ ^ 2 ≤ ‖r‖ ^ 2 := by
    rw [← hK_eq]
    exact pow_le_pow_left₀ (norm_nonneg _) (K₅.norm_starProjection_apply_le r) 2
  have horth1 : inner ℂ ((H10 n).starProjection u) r = 0 :=
    inner_projB_remd (H21 n) (H10 n) hAB u u
  have horth2 : inner ℂ ((H21 n).starProjection u) ((H10 n).starProjection u + r) = 0 := by
    rw [inner_add_right, inner_projA_projB (H21 n) (H10 n) hAB,
      inner_projA_remd (H21 n) (H10 n) hAB, add_zero]
  have hu_eq : u = (H21 n).starProjection u + ((H10 n).starProjection u + r) :=
    decomp_eq (H21 n) (H10 n) u
  have hpyth2 : ‖(H10 n).starProjection u + r‖ ^ 2
      = ‖(H10 n).starProjection u‖ ^ 2 + ‖r‖ ^ 2 := by
    simpa [sq] using norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ horth1
  have hpyth1 : ‖u‖ ^ 2 = ‖(H21 n).starProjection u‖ ^ 2
      + ‖(H10 n).starProjection u + r‖ ^ 2 := by
    conv_lhs => rw [hu_eq]
    simpa [sq] using norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ horth2
  linarith

/-! ### Section 2: Elementary shifted-Gaussian lower bound and clipped-payoff majorization -/

/-- Alternating 5th-order Taylor lower bound for `exp (-u)` on `u ≥ 0`. -/
lemma exp_neg_ge_taylor5 {u : ℝ} (hu : 0 ≤ u) :
    1 - u + u ^ 2 / 2 - u ^ 3 / 6 + u ^ 4 / 24 - u ^ 5 / 120 ≤ Real.exp (-u) := by
  set P : ℝ → ℝ := fun t ↦ 1 - t + t ^ 2 / 2 - t ^ 3 / 6 + t ^ 4 / 24 - t ^ 5 / 120
  set g : ℝ → ℝ := fun t ↦ P t * Real.exp t
  have hP_deriv : ∀ t : ℝ, HasDerivAt P (-1 + t - t ^ 2 / 2 + t ^ 3 / 6 - t ^ 4 / 24) t := by
    intro t
    dsimp only [P]
    have d0 := hasDerivAt_const t (1 : ℝ)
    have d1 := hasDerivAt_id t
    have d2 := (hasDerivAt_pow 2 t).div_const 2
    have d3 := (hasDerivAt_pow 3 t).div_const 6
    have d4 := (hasDerivAt_pow 4 t).div_const 24
    have d5 := (hasDerivAt_pow 5 t).div_const 120
    convert ((((d0.sub d1).add d2).sub d3).add d4).sub d5 using 1
    · ext x; simp only [Pi.add_apply, Pi.sub_apply, id]
    · norm_num; ring
  have hg_deriv : ∀ t : ℝ, HasDerivAt g (-(t ^ 5 / 120) * Real.exp t) t := by
    intro t
    dsimp only [g]
    convert (hP_deriv t).mul (Real.hasDerivAt_exp t) using 1
    dsimp only [P]
    ring
  have hanti : AntitoneOn g (Ici (0 : ℝ)) := by
    refine antitoneOn_of_hasDerivWithinAt_nonpos (convex_Ici (0 : ℝ))
      (by unfold g P; fun_prop : Continuous g).continuousOn
      (fun t _ ↦ (hg_deriv t).hasDerivWithinAt) ?_
    intro t ht
    have ht0 : 0 ≤ t := interior_subset ht
    have hnn : 0 ≤ (t ^ 5 / 120) * Real.exp t := by positivity
    linarith
  have hle : g u ≤ g 0 := hanti (mem_Ici.mpr (le_refl (0 : ℝ))) (mem_Ici.mpr hu) hu
  have hg0 : g 0 = 1 := by simp [g, P]
  rw [hg0] at hle
  have hmul := mul_le_mul_of_nonneg_right hle (Real.exp_pos (-u)).le
  dsimp only [g] at hmul
  rw [mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, mul_one, one_mul] at hmul
  exact hmul

private lemma integral_re_gaussC (f : ℝ → ℝ) (hf : Measurable f) :
    ∫ z, f z.re ∂gaussC = (√Real.pi)⁻¹ * ∫ x : ℝ, Real.exp (-x ^ 2) * f x := by
  rw [integral_gaussC_eq_volume (fun z ↦ f z.re) (hf.comp Complex.measurable_re),
    ← (Complex.volume_preserving_equiv_real_prod.symm).integral_comp
      Complex.measurableEquivRealProd.symm.measurableEmbedding]
  have prod := integral_prod_mul (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
    (fun x : ℝ ↦ Real.exp (-x ^ 2) * f x) (fun y : ℝ ↦ Real.exp (-y ^ 2))
  beta_reduce at prod
  have hpoint (p : ℝ × ℝ) :
      Real.pi⁻¹ * Real.exp (-Complex.normSq (Complex.measurableEquivRealProd.symm p)) *
        f (Complex.measurableEquivRealProd.symm p).re =
      Real.pi⁻¹ * ((Real.exp (-p.1 ^ 2) * f p.1) * Real.exp (-p.2 ^ 2)) := by
    change Real.pi⁻¹ * Real.exp (-(p.1 * p.1 + p.2 * p.2)) * f p.1 = _
    rw [neg_add, Real.exp_add]
    simp only [sq]
    ring
  simp_rw [hpoint]
  rw [integral_const_mul, Measure.volume_eq_prod, prod,
    show (∫ y : ℝ, Real.exp (-y ^ 2)) = √Real.pi by simpa using integral_gaussian 1]
  have hk : Real.pi⁻¹ * √Real.pi = (√Real.pi)⁻¹ := by
    have hpi : 0 < √Real.pi := by positivity
    field_simp
    nlinarith [Real.sq_sqrt Real.pi_pos.le]
  rw [← hk]
  ring

private lemma integral_tent_even_pow (m : ℕ) (a : ℝ) (ha : 0 ≤ a) :
    ∫ x in Icc (-a) a, (a - |x|) * x ^ (2 * m)
      = a ^ (2 * m + 2) / (((2 * m + 1 : ℝ) * (m + 1))) := by
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le (by linarith : -a ≤ a)]
  have hc : Continuous fun x : ℝ ↦ (a - |x|) * x ^ (2 * m) := by fun_prop
  rw [← intervalIntegral.integral_add_adjacent_intervals
    (hc.intervalIntegrable (-a) 0) (hc.intervalIntegrable 0 a)]
  have hleft : (∫ x in -a..0, (a - |x|) * x ^ (2 * m))
      = ∫ x in -a..0, (a * x ^ (2 * m) + x ^ (2 * m + 1)) := by
    refine intervalIntegral.integral_congr fun x hx ↦ ?_
    rw [uIcc_of_le (neg_nonpos.mpr ha)] at hx
    rw [abs_of_nonpos hx.2, pow_succ]
    ring
  have hright : (∫ x in 0..a, (a - |x|) * x ^ (2 * m))
      = ∫ x in 0..a, (a * x ^ (2 * m) - x ^ (2 * m + 1)) := by
    refine intervalIntegral.integral_congr fun x hx ↦ ?_
    rw [uIcc_of_le ha] at hx
    rw [abs_of_nonneg hx.1, pow_succ]
    ring
  have h1 : Continuous fun x : ℝ ↦ a * x ^ (2 * m) := by fun_prop
  have h2 : Continuous fun x : ℝ ↦ x ^ (2 * m + 1) := by fun_prop
  rw [hleft, hright,
    intervalIntegral.integral_add (h1.intervalIntegrable _ _) (h2.intervalIntegrable _ _),
    intervalIntegral.integral_sub (h1.intervalIntegrable _ _) (h2.intervalIntegrable _ _)]
  simp only [intervalIntegral.integral_const_mul, integral_pow]
  have hodd : (-a) ^ (2 * m + 1) = -(a ^ (2 * m + 1)) := Odd.neg_pow ⟨m, rfl⟩ a
  have heven : (-a) ^ (2 * m + 1 + 1) = a ^ (2 * m + 1 + 1) :=
    Even.neg_pow ⟨m + 1, by omega⟩ a
  have hz1 : (0 : ℝ) ^ (2 * m + 1) = 0 := zero_pow (by omega)
  have hz2 : (0 : ℝ) ^ (2 * m + 1 + 1) = 0 := zero_pow (by omega)
  rw [hodd, heven, hz1, hz2]
  have hd1 : ((2 * m : ℕ) + 1 : ℝ) ≠ 0 := by positivity
  have hd2 : ((2 * m + 1 : ℕ) + 1 : ℝ) ≠ 0 := by positivity
  have hd3 : (2 * (m : ℝ) + 1) * ((m : ℝ) + 1) ≠ 0 := by positivity
  have hpow : a ^ (2 * m + 2) = a ^ (2 * m) * a * a := by rw [pow_succ, pow_succ]
  push_cast at hd1 hd2 ⊢
  field_simp [hd1, hd2, hd3]
  linear_combination -2 * ((m : ℝ) + 1) * (2 * (m : ℝ) + 2) * (2 * (m : ℝ) + 1) * hpow

private lemma tent_ge_two_div_pi {a : ℝ} (ha : 0 ≤ a) (ha2 : a ^ 2 ≤ Real.pi) :
    (√Real.pi)⁻¹ * ((2 / Real.pi) * a ^ 2) ≤ ∫ z : ℂ, max (a - |z.re|) 0 ∂gaussC := by
  rw [integral_re_gaussC (fun x : ℝ ↦ max (a - |x|) 0) (by fun_prop)]
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  have hid : (fun x : ℝ ↦ Real.exp (-x ^ 2) * max (a - |x|) 0) =
      (Icc (-a) a).indicator (fun x ↦ Real.exp (-x ^ 2) * (a - |x|)) := by
    ext x
    by_cases h : x ∈ Icc (-a) a
    · rw [indicator_of_mem h, max_eq_left (sub_nonneg.mpr (abs_le.mpr h))]
    · have hlt : a < |x| := lt_of_not_ge fun hx ↦ h (abs_le.mp hx)
      rw [indicator_of_notMem h, max_eq_right (sub_nonpos.mpr hlt.le), mul_zero]
  rw [hid, integral_indicator measurableSet_Icc]
  set poly : ℝ → ℝ := fun x ↦
    (a - |x|) * x ^ (2 * 0) - (a - |x|) * x ^ (2 * 1)
      + (1 / 2 : ℝ) * ((a - |x|) * x ^ (2 * 2)) - (1 / 6 : ℝ) * ((a - |x|) * x ^ (2 * 3))
      + (1 / 24 : ℝ) * ((a - |x|) * x ^ (2 * 4)) - (1 / 120 : ℝ) * ((a - |x|) * x ^ (2 * 5))
  have hmono : ∫ x in Icc (-a) a, poly x ≤ ∫ x in Icc (-a) a, Real.exp (-x ^ 2) * (a - |x|) := by
    refine setIntegral_mono_on (Continuous.integrableOn_Icc (by unfold poly; fun_prop))
      (Continuous.integrableOn_Icc (by fun_prop)) measurableSet_Icc fun x hx ↦ ?_
    have hab : 0 ≤ a - |x| := sub_nonneg.mpr (abs_le.mpr hx)
    have hexp := mul_le_mul_of_nonneg_right (exp_neg_ge_taylor5 (sq_nonneg x)) hab
    refine le_trans (le_of_eq ?_) hexp
    dsimp only [poly]
    ring
  have hpoly_int : ∫ x in Icc (-a) a, poly x
      = a ^ 2 * (1 - a ^ 2 / 6 + (a ^ 2) ^ 2 / 30 - (a ^ 2) ^ 3 / 168
          + (a ^ 2) ^ 4 / 1080 - (a ^ 2) ^ 5 / 7920) := by
    have ci : ∀ m : ℕ, IntegrableOn (fun x : ℝ ↦ (a - |x|) * x ^ (2 * m)) (Icc (-a) a) :=
      fun m ↦ Continuous.integrableOn_Icc (by fun_prop)
    have i01 : IntegrableOn (fun x : ℝ ↦ (a - |x|) * x ^ (2 * 0) - (a - |x|) * x ^ (2 * 1))
        (Icc (-a) a) := (ci 0).sub (ci 1)
    have i02 : IntegrableOn (fun x : ℝ ↦ (a - |x|) * x ^ (2 * 0) - (a - |x|) * x ^ (2 * 1)
        + (1 / 2 : ℝ) * ((a - |x|) * x ^ (2 * 2))) (Icc (-a) a) :=
      i01.add ((ci 2).const_mul (1 / 2 : ℝ))
    have i03 : IntegrableOn (fun x : ℝ ↦ (a - |x|) * x ^ (2 * 0) - (a - |x|) * x ^ (2 * 1)
        + (1 / 2 : ℝ) * ((a - |x|) * x ^ (2 * 2)) - (1 / 6 : ℝ) * ((a - |x|) * x ^ (2 * 3)))
        (Icc (-a) a) := i02.sub ((ci 3).const_mul (1 / 6 : ℝ))
    have i04 : IntegrableOn (fun x : ℝ ↦ (a - |x|) * x ^ (2 * 0) - (a - |x|) * x ^ (2 * 1)
        + (1 / 2 : ℝ) * ((a - |x|) * x ^ (2 * 2)) - (1 / 6 : ℝ) * ((a - |x|) * x ^ (2 * 3))
        + (1 / 24 : ℝ) * ((a - |x|) * x ^ (2 * 4))) (Icc (-a) a) :=
      i03.add ((ci 4).const_mul (1 / 24 : ℝ))
    dsimp only [poly]
    rw [integral_sub i04 ((ci 5).const_mul _), integral_add i03 ((ci 4).const_mul _),
      integral_sub i02 ((ci 3).const_mul _), integral_add i01 ((ci 2).const_mul _),
      integral_sub (ci 0) (ci 1), integral_const_mul, integral_const_mul, integral_const_mul,
      integral_const_mul, integral_tent_even_pow 0 a ha, integral_tent_even_pow 1 a ha,
      integral_tent_even_pow 2 a ha, integral_tent_even_pow 3 a ha, integral_tent_even_pow 4 a ha,
      integral_tent_even_pow 5 a ha]
    norm_num
    ring
  set s := a ^ 2
  have hs0 : 0 ≤ s := sq_nonneg a
  have hpi_lt : Real.pi < 16 / 5 := by linarith [Real.pi_lt_d2]
  have hs_hi : s ≤ 16 / 5 := ha2.trans hpi_lt.le
  set u := 16 / 5 - s
  have hu0 : 0 ≤ u := by dsimp only [u]; linarith
  have hu_hi : u ≤ 16 / 5 := by dsimp only [u]; linarith
  have hpoly_ge : 16 / 25 ≤ 1 - s / 6 + s ^ 2 / 30 - s ^ 3 / 168 + s ^ 4 / 1080 - s ^ 5 / 7920 := by
    have hid_u : 1 - s / 6 + s ^ 2 / 30 - s ^ 3 / 168 + s ^ 4 / 1080 - s ^ 5 / 7920 - 16 / 25
        = 899039 / 32484375 + u * (42113 / 519750 - 479 / 57750 * u)
          + u ^ 3 * (2923 / 415800 - 13 / 11880 * u) + u ^ 5 / 7920 := by
      dsimp only [u]; ring
    have hterm1 : 0 ≤ u * (42113 / 519750 - 479 / 57750 * u) :=
      mul_nonneg hu0 (by linarith)
    have hterm2 : 0 ≤ u ^ 3 * (2923 / 415800 - 13 / 11880 * u) :=
      mul_nonneg (by positivity) (by linarith)
    have hterm3 : 0 ≤ u ^ 5 / 7920 := by positivity
    linarith
  have hpi_rat : 2 / Real.pi ≤ 16 / 25 := by
    rw [div_le_iff₀ Real.pi_pos]
    linarith [Real.pi_gt_d2]
  have hprod : (2 / Real.pi) * s ≤ ∫ x in Icc (-a) a, poly x := by
    rw [hpoly_int]
    refine (mul_le_mul_of_nonneg_right hpi_rat hs0).trans ?_
    have hmul_s := mul_le_mul_of_nonneg_left hpoly_ge hs0
    dsimp only [s] at hmul_s ⊢
    linarith
  exact hprod.trans hmono

private lemma mean_abs_re_gaussC : ∫ z : ℂ, |z.re| ∂gaussC = (√Real.pi)⁻¹ := by
  rw [integral_re_gaussC abs (by fun_prop)]
  have hall : (∫ x : ℝ, Real.exp (-x ^ 2) * |x|)
      = 2 * ∫ x in Ioi (0 : ℝ), Real.exp (-x ^ 2) * x := by
    have h := integral_comp_abs (f := fun x : ℝ ↦ Real.exp (-x ^ 2) * x)
    beta_reduce at h
    simp_rw [sq_abs] at h
    exact h
  have hsub := integral_comp_rpow_Ioi_of_pos (g := fun y : ℝ ↦ Real.exp (-y))
    (p := (2 : ℝ)) (by norm_num)
  rw [integral_exp_neg_Ioi_zero] at hsub
  norm_num [smul_eq_mul, Real.rpow_two] at hsub
  have heq : 2 * (∫ x in Ioi (0 : ℝ), Real.exp (-x ^ 2) * x) = 1 := by
    rw [← integral_const_mul, ← hsub]
    refine setIntegral_congr_fun measurableSet_Ioi fun x _ ↦ ?_
    ring
  rw [hall, heq, mul_one]

private lemma shifted_abs_re_ge {b : ℝ} (hb2 : b ^ 2 ≤ Real.pi) :
    (√Real.pi)⁻¹ * (1 + (2 / Real.pi) * b ^ 2) ≤ ∫ z : ℂ, |z.re + b| ∂gaussC := by
  have hiR : Integrable (fun z : ℂ ↦ z.re) gaussC := by
    refine integrable_gaussC_of_bound _ (by fun_prop) 1 1 0 0 fun z ↦ ?_
    have h := Complex.abs_re_le_norm z
    rw [Complex.normSq_eq_norm_sq]
    nlinarith [sq_nonneg (‖z‖ - 1)]
  have plus : Integrable (fun z : ℂ ↦ |z.re + b|) gaussC :=
    (hiR.add (integrable_const b)).abs
  have minus : Integrable (fun z : ℂ ↦ |z.re - b|) gaussC :=
    (hiR.sub (integrable_const b)).abs
  have equal : ∫ z : ℂ, |z.re - b| ∂gaussC = ∫ z : ℂ, |z.re + b| ∂gaussC := by
    have h := integral_rot_continuous (-1) (by simp) (fun z : ℂ ↦ |z.re + b|) (by fun_prop)
    simp only [neg_one_mul, Complex.neg_re, neg_add_eq_sub] at h
    simpa only [abs_sub_comm b] using h
  have pt : ∀ x : ℝ, |x + b| + |x - b| = 2 * (|x| + max (|b| - |x|) 0) := fun x ↦ by
    simp only [abs_eq_max_neg, max_def]
    split_ifs <;> linarith
  have hrhs : Integrable (fun z : ℂ ↦ max (|b| - |z.re|) 0) gaussC :=
    ((integrable_const |b|).sub hiR.abs).sup (integrable_const 0)
  have h := integral_add plus minus
  simp_rw [pt] at h
  rw [integral_const_mul, integral_add hiR.abs hrhs, mean_abs_re_gaussC, equal] at h
  have kt := tent_ge_two_div_pi (abs_nonneg b) (by rwa [sq_abs])
  rw [sq_abs] at kt
  linarith

private lemma projected_abs_shift_ge (c : ℂ) {w : ℂ} (hw : ‖w‖ ^ 2 ≤ Real.pi) :
    (√Real.pi)⁻¹ * (‖c‖ + (2 / Real.pi) * ((c * w).re ^ 2 / ‖c‖))
      ≤ ∫ z : ℂ, |(c * (z + w)).re| ∂gaussC := by
  by_cases hc : c = 0
  · simp [hc]
  have hn : 0 < ‖c‖ := norm_pos_iff.mpr hc
  set u : ℂ := c / (‖c‖ : ℂ)
  have hu : ‖u‖ = 1 := by simp [u, hn.ne']
  have he : ∀ x : ℂ, (c * x).re = ‖c‖ * (u * x).re := fun x ↦ by
    have hc' : c * x = (‖c‖ : ℂ) * (u * x) := by
      have hz : (‖c‖ : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
      dsimp only [u]
      field_simp [hz]
    rw [hc']
    simp
  have hrot := integral_rot_continuous u hu (fun z : ℂ ↦ |z.re + (u * w).re|) (by fun_prop)
  have heq : ∀ z : ℂ, |(c * (z + w)).re| = ‖c‖ * |(u * z).re + (u * w).re| := fun z ↦ by
    rw [he, mul_add, Complex.add_re, abs_mul, abs_norm]
  simp_rw [heq]
  rw [integral_const_mul, hrot, he]
  have h_uw_sq : (u * w).re ^ 2 ≤ Real.pi := by
    have h1 : (u * w).re ^ 2 ≤ ‖u * w‖ ^ 2 :=
      sq_le_sq.mpr (by rw [abs_norm]; exact Complex.abs_re_le_norm (u * w))
    rw [norm_mul, hu, one_mul] at h1
    exact h1.trans hw
  have h := mul_le_mul_of_nonneg_left (shifted_abs_re_ge h_uw_sq) hn.le
  refine le_trans (le_of_eq ?_) h
  field_simp [hn.ne']

private lemma projected_abs_gaussC (c : ℂ) :
    ∫ z : ℂ, |(c * z).re| ∂gaussC = ‖c‖ * (√Real.pi)⁻¹ := by
  by_cases hc : c = 0
  · simp [hc]
  have hn : 0 < ‖c‖ := norm_pos_iff.mpr hc
  set u : ℂ := c / (‖c‖ : ℂ)
  have hu : ‖u‖ = 1 := by simp [u, hn.ne']
  have he : ∀ z : ℂ, |(c * z).re| = ‖c‖ * |(u * z).re| := fun z ↦ by
    have h : c * z = (‖c‖ : ℂ) * (u * z) := by
      have hz : (‖c‖ : ℂ) ≠ 0 := by exact_mod_cast hn.ne'
      dsimp only [u]; field_simp [hz]
    rw [h]; simp [abs_mul]
  simp_rw [he]
  rw [integral_const_mul, integral_rot_continuous u hu (fun z : ℂ ↦ |z.re|) (by fun_prop),
    mean_abs_re_gaussC]

private lemma integrable_norm_gaussC : Integrable (fun z : ℂ ↦ ‖z‖) gaussC := by
  refine integrable_gaussC_of_bound _ (by fun_prop) 1 1 0 0 fun z ↦ ?_
  rw [abs_norm, Complex.normSq_eq_norm_sq]
  nlinarith [sq_nonneg (‖z‖ - 1)]

private lemma projected_sq_le_gaussC (c w : ℂ) : (c * w).re ^ 2 / ‖c‖ ≤ ‖w‖ ^ 2 * ‖c‖ := by
  by_cases hc : c = 0
  · simp [hc]
  rw [div_le_iff₀ (norm_pos_iff.mpr hc)]
  have h : (c * w).re ^ 2 ≤ ‖c * w‖ ^ 2 :=
    sq_le_sq.mpr (by rw [abs_norm]; exact Complex.abs_re_le_norm (c * w))
  rw [norm_mul] at h
  nlinarith

private lemma projected_sq_mean_gaussC (w : ℂ) :
    ∫ c : ℂ, (c * w).re ^ 2 / ‖c‖ ∂gaussC = (‖w‖ ^ 2 / 2) * ∫ c : ℂ, ‖c‖ ∂gaussC := by
  set f : ℂ → ℝ := fun c ↦ (c * w).re ^ 2 / ‖c‖
  have hi : Integrable f gaussC :=
    (integrable_norm_gaussC.const_mul (‖w‖ ^ 2)).mono'
      (by unfold f; exact (by fun_prop : Measurable _).aestronglyMeasurable)
      (Filter.Eventually.of_forall fun c ↦ by
        simpa [f, Real.norm_eq_abs, abs_of_nonneg (div_nonneg (sq_nonneg _) (norm_nonneg _))]
          using projected_sq_le_gaussC c w)
  have rot := integral_rot_gaussC Complex.I Complex.norm_I f
  have hj : Integrable (fun c : ℂ ↦ f (Complex.I * c)) gaussC :=
    (integrable_norm_gaussC.const_mul (‖w‖ ^ 2)).mono'
      (by unfold f; exact (by fun_prop : Measurable _).aestronglyMeasurable)
      (Filter.Eventually.of_forall fun c ↦ by
        simpa [f, Real.norm_eq_abs, abs_of_nonneg (div_nonneg (sq_nonneg _) (norm_nonneg _))]
          using projected_sq_le_gaussC (Complex.I * c) w)
  have hpt : ∀ c : ℂ, f c + f (Complex.I * c) = ‖w‖ ^ 2 * ‖c‖ := fun c ↦ by
    by_cases hc : c = 0
    · simp [hc, f]
    have hn := (norm_pos_iff.mpr hc).ne'
    simp only [f, mul_assoc, Complex.I_mul_re, neg_sq, norm_mul, Complex.norm_I, one_mul]
    have he : (c * w).re ^ 2 + (c * w).im ^ 2 = ‖c * w‖ ^ 2 := by
      rw [Complex.sq_norm, Complex.normSq_apply]; ring
    rw [← add_div, he, norm_mul]
    field_simp [hn]
  have h := integral_add hi hj
  simp_rw [hpt] at h
  rw [integral_const_mul, rot] at h
  change ∫ c : ℂ, f c ∂gaussC = _
  linarith

/-- **Elementary shifted-Gaussian first-moment lower bound**: for every `w : ℂ` with `‖w‖² ≤ π`,
`√π / 2 + ‖w‖² / (2 √π) ≤ ∫ z : ℂ, ‖z + w‖ ∂gaussC`. -/
theorem shifted_gaussC_norm_ge {w : ℂ} (hw : ‖w‖ ^ 2 ≤ Real.pi) :
    √Real.pi / 2 + ‖w‖ ^ 2 / (2 * √Real.pi) ≤ ∫ z : ℂ, ‖z + w‖ ∂gaussC := by
  let F : ℂ → ℂ → ℝ := fun z c ↦ |(c * (z + w)).re|
  have hshift : Integrable (fun z : ℂ ↦ ‖z + w‖) gaussC :=
    (integrable_norm_gaussC.add (integrable_const ‖w‖)).mono' (by fun_prop)
      (Filter.Eventually.of_forall fun z ↦ by simpa using norm_add_le z w)
  have hprod : Integrable (Function.uncurry F) (gaussC.prod gaussC) :=
    (hshift.mul_prod integrable_norm_gaussC).mono' (by unfold F Function.uncurry; fun_prop)
      (Filter.Eventually.of_forall fun p ↦ by
        simpa [F, Function.uncurry, Real.norm_eq_abs, abs_abs, norm_mul, mul_comm]
          using Complex.abs_re_le_norm (p.2 * (p.1 + w)))
  have hswap := integral_integral_swap hprod
  have hfirst : ∀ z : ℂ, ∫ c, F z c ∂gaussC = ‖z + w‖ * (√Real.pi)⁻¹ := fun z ↦ by
    simpa [F, mul_comm] using projected_abs_gaussC (z + w)
  simp_rw [hfirst] at hswap
  rw [integral_mul_const] at hswap
  have him : Integrable (fun c : ℂ ↦ (c * w).re ^ 2 / ‖c‖) gaussC :=
    (integrable_norm_gaussC.const_mul (‖w‖ ^ 2)).mono'
      (by exact (by fun_prop : Measurable _).aestronglyMeasurable)
      (Filter.Eventually.of_forall fun c ↦ by
        simpa [Real.norm_eq_abs, abs_of_nonneg (div_nonneg (sq_nonneg _) (norm_nonneg _))]
          using projected_sq_le_gaussC c w)
  have hS := him.const_mul (2 / Real.pi)
  have hadd : Integrable (fun c : ℂ ↦ ‖c‖ + (2 / Real.pi) * ((c * w).re ^ 2 / ‖c‖)) gaussC :=
    integrable_norm_gaussC.add hS
  have h := integral_mono (hadd.const_mul (√Real.pi)⁻¹) hprod.integral_prod_right
    fun c ↦ projected_abs_shift_ge c hw
  change ∫ c, (√Real.pi)⁻¹ * _ ∂gaussC ≤ ∫ c, (∫ z, F z c ∂gaussC) ∂gaussC at h
  rw [← hswap, integral_const_mul, integral_add integrable_norm_gaussC hS, integral_const_mul,
    projected_sq_mean_gaussC, PhysicalRice.mean_norm] at h
  have hp : 0 < (√Real.pi)⁻¹ := by positivity
  refine (mul_le_mul_iff_of_pos_right hp).mp ?_
  refine le_trans (le_of_eq ?_) h
  have hpi_sq : √Real.pi ^ 2 = Real.pi := Real.sq_sqrt Real.pi_pos.le
  have hsp_ne : √Real.pi ≠ 0 := by positivity
  have hpi_ne : Real.pi ≠ 0 := Real.pi_pos.ne'
  field_simp [hsp_ne, hpi_ne]
  rw [hpi_sq]
  ring

/-- **Clipped-payoff Gaussian-buffer majorization**: for all `r ≥ 0` and `η > 0`,
`2 r + max (η − r) 0 ^ 2 / η ≤ 2 * ∫ z : ℂ, ‖(r : ℂ) + (η / √π : ℂ) * z‖ ∂gaussC`. -/
theorem clipped_payoff_le_buffered_gaussC {r η : ℝ} (hr : 0 ≤ r) (hη : 0 < η) :
    2 * r + max (η - r) 0 ^ 2 / η
      ≤ 2 * ∫ z : ℂ, ‖(r : ℂ) + ((η / √Real.pi : ℝ) : ℂ) * z‖ ∂gaussC := by
  set σ := η / √Real.pi
  have hσ : 0 < σ := by positivity
  rcases lt_or_ge r η with hlt | hge
  · set w : ℂ := ((r / σ : ℝ) : ℂ)
    have hrσ_nn : 0 ≤ r / σ := div_nonneg hr hσ.le
    have hw_norm : ‖w‖ = r * √Real.pi / η := by
      rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hrσ_nn]
      dsimp only [σ]
      field_simp [hη.ne', (Real.sqrt_pos.mpr Real.pi_pos).ne']
    have hw_sq : ‖w‖ ^ 2 ≤ Real.pi := by
      rw [hw_norm, div_pow, mul_pow, Real.sq_sqrt Real.pi_pos.le, div_le_iff₀ (pow_pos hη 2)]
      have hr2 : r ^ 2 ≤ η ^ 2 := pow_le_pow_left₀ hr hlt.le 2
      nlinarith [Real.pi_pos]
    have hscale : ∫ z : ℂ, ‖(r : ℂ) + (σ : ℂ) * z‖ ∂gaussC
        = σ * ∫ z : ℂ, ‖z + w‖ ∂gaussC := by
      rw [← integral_const_mul]
      refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
      dsimp only
      have hsc : (r : ℂ) + (σ : ℂ) * z = (σ : ℂ) * (z + w) := by
        dsimp only [w]
        have hσc : (σ : ℂ) ≠ 0 := by exact_mod_cast hσ.ne'
        push_cast
        field_simp [hσc]
        ring
      rw [hsc, norm_mul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hσ]
    rw [hscale, max_eq_left (by linarith : 0 ≤ η - r)]
    have hge_shift := mul_le_mul_of_nonneg_left (shifted_gaussC_norm_ge hw_sq)
      (by positivity : 0 ≤ 2 * σ)
    rw [mul_assoc] at hge_shift
    have hident : 2 * r + (η - r) ^ 2 / η
        = 2 * (σ * (√Real.pi / 2 + ‖w‖ ^ 2 / (2 * √Real.pi))) := by
      rw [hw_norm]
      dsimp only [σ]
      have hsp_ne : √Real.pi ≠ 0 := by positivity
      field_simp [hη.ne', hsp_ne]
      ring
    linarith [hident, hge_shift]
  · rw [max_eq_right (by linarith : η - r ≤ 0), zero_pow two_ne_zero, zero_div, add_zero]
    have hz_int : Integrable (fun z : ℂ ↦ z) gaussC := by
      refine ((integrable_const (1 : ℝ)).add
        (by simpa using integrable_normSq_pow 1 (by norm_num))).mono'
        continuous_id.aestronglyMeasurable (Filter.Eventually.of_forall fun z ↦ ?_)
      dsimp only [Pi.add_apply]
      rw [Complex.normSq_eq_norm_sq]
      nlinarith [sq_nonneg (‖z‖ - 1)]
    have hz_mean : ∫ z : ℂ, z ∂gaussC = 0 :=
      integral_eq_zero_of_rot id (-1) (by simp) fun z ↦ by simp
    have hlin : ∫ z : ℂ, ((r : ℂ) + (σ : ℂ) * z) ∂gaussC = (r : ℂ) := by
      rw [integral_add (integrable_const _) (hz_int.const_mul _), integral_const_mul, hz_mean,
        mul_zero, add_zero, integral_const, probReal_univ, one_smul]
    have hjensen : r ≤ ∫ z : ℂ, ‖(r : ℂ) + (σ : ℂ) * z‖ ∂gaussC := by
      have hn : r = ‖(r : ℂ)‖ := by rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hr]
      calc r = ‖(r : ℂ)‖ := hn
        _ = ‖∫ z : ℂ, ((r : ℂ) + (σ : ℂ) * z) ∂gaussC‖ := by rw [hlin]
        _ ≤ ∫ z : ℂ, ‖(r : ℂ) + (σ : ℂ) * z‖ ∂gaussC := norm_integral_le_integral_norm _
    linarith

/-! ### Section 3: Theorem `4.18(a)` and explicit rational cutoffs -/

private lemma quadratic_clip_le {b u η : ℝ} (hu1 : u ≤ 1) (hη : 0 < η) :
    η + 2 * b * u - η * u ^ 2 ≤ 2 * b + max (η - b) 0 ^ 2 / η := by
  rcases le_or_gt b η with hle | hgt
  · rw [max_eq_left (by linarith)]
    have hdiff : 2 * b + (η - b) ^ 2 / η - (η + 2 * b * u - η * u ^ 2)
        = (η * u - b) ^ 2 / η := by
      field_simp [hη.ne']
      ring
    linarith [hdiff, div_nonneg (sq_nonneg (η * u - b)) hη.le]
  · rw [max_eq_right (by linarith), zero_pow two_ne_zero, zero_div, add_zero]
    have hηu : η * u ≤ η := mul_le_of_le_one_right hη.le hu1
    have hprod : 0 ≤ 2 * b - (η + 2 * b * u - η * u ^ 2) := by
      calc 0 ≤ (1 - u) * (2 * b - η - η * u) := mul_nonneg (by linarith) (by linarith)
        _ = 2 * b - (η + 2 * b * u - η * u ^ 2) := by ring
    linarith

private lemma continuous_buffered_norm (σ : ℝ) :
    Continuous fun r : ℝ ↦ ∫ z : ℂ, ‖(r : ℂ) + (σ : ℂ) * z‖ ∂gaussC := by
  refine LipschitzWith.continuous (K := 1) ?_
  rw [lipschitzWith_iff_dist_le_mul]
  intro r₁ r₂
  simp only [NNReal.coe_one, one_mul, Real.dist_eq]
  have hint : ∀ r : ℝ, Integrable (fun z : ℂ ↦ ‖(r : ℂ) + (σ : ℂ) * z‖) gaussC := fun r ↦ by
    refine ((integrable_const |r|).add (integrable_norm_gaussC.const_mul |σ|)).mono'
      (by fun_prop) (Filter.Eventually.of_forall fun z ↦ ?_)
    rw [Real.norm_eq_abs, abs_norm]
    refine (norm_add_le _ _).trans ?_
    simp [Complex.norm_real]
  rw [← integral_sub (hint r₁) (hint r₂)]
  calc |∫ z : ℂ, (‖(r₁ : ℂ) + (σ : ℂ) * z‖ - ‖(r₂ : ℂ) + (σ : ℂ) * z‖) ∂gaussC|
      ≤ ∫ z : ℂ, |‖(r₁ : ℂ) + (σ : ℂ) * z‖ - ‖(r₂ : ℂ) + (σ : ℂ) * z‖| ∂gaussC :=
        abs_integral_le_integral_abs
    _ ≤ ∫ _ : ℂ, |r₁ - r₂| ∂gaussC := by
        refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ abs_nonneg _)
          (integrable_const _) (Filter.Eventually.of_forall fun z ↦ ?_)
        refine (abs_norm_sub_norm_le _ _).trans (le_of_eq ?_)
        have hsub : ((r₁ : ℂ) + (σ : ℂ) * z) - ((r₂ : ℂ) + (σ : ℂ) * z) = ((r₁ - r₂ : ℝ) : ℂ) := by
          push_cast; ring
        rw [hsub, Complex.norm_real, Real.norm_eq_abs]
    _ = |r₁ - r₂| := by simp

/-- **Tuned Gaussian-buffer bound (`SMALL_T.md` §1 + Gaussian buffer)**: for any `η' ≥ η` with
`η' > 0`, `e > 0`, `η ≥ 0`, and unimodular `(f, g)`,
`V5Of n K₅ e η f g ≤ (1 − η') * tOf n f g ^ 2 + e * (π / 4) + η'^2 / (π * e)`. -/
theorem V5Of_le_gaussian_buffer_tuned (n : ℕ) (K₅ : Submodule ℂ (L2G n))
    [K₅.HasOrthogonalProjection] (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ)
    {e η η' : ℝ} (he : 0 < e) (hη : 0 ≤ η) (hη'_pos : 0 < η') (hη_le : η ≤ η')
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n + n)))
    (hg : g ∈ Unimod (stdGaussian (n + n))) :
    V5Of n K₅ e η f g ≤ (1 - η') * tOf n f g ^ 2 + e * (Real.pi / 4) + η' ^ 2 / (Real.pi * e) := by
  set h := hOf n f g
  set k := kOf n f g
  set t := tOf n f g
  have hbessel := normSq_three_orthogonal_le n K₅ hK10 hK21 h
  change t ^ 2 + ‖QhOf n f g‖ ^ 2 + ‖R5hOf n K₅ f g‖ ^ 2 ≤ ‖h‖ ^ 2 at hbessel
  have ht_le_h : t ^ 2 ≤ ‖h‖ ^ 2 := by
    nlinarith [sq_nonneg ‖QhOf n f g‖, sq_nonneg ‖R5hOf n K₅ f g‖]
  have hhk : ‖h‖ ^ 2 + ‖k‖ ^ 2 = 1 := normSq_hOf_add_normSq_kOf n hf hg
  have hstep12 : V5Of n K₅ e η f g
      ≤ (1 - η') * t ^ 2 + η' + e * ‖QkOf n f g‖ ^ 2 - η' * ‖k‖ ^ 2 := by
    rw [V5Of_eq]
    have h1 : η * ‖R5hOf n K₅ f g‖ ^ 2 ≤ η * (‖h‖ ^ 2 - t ^ 2 - ‖QhOf n f g‖ ^ 2) :=
      mul_le_mul_of_nonneg_left (by linarith) hη
    have h2 : 0 ≤ (η' - η) * (‖h‖ ^ 2 - t ^ 2) := mul_nonneg (by linarith) (by linarith)
    have h3 : 0 ≤ η * ‖R5kOf n K₅ f g‖ ^ 2 := mul_nonneg hη (sq_nonneg _)
    have h4 : 0 ≤ (e + η) * ‖QhOf n f g‖ ^ 2 := by positivity
    nlinarith [sq_nonneg ‖PkOf n f g‖]
  set G : L2G n := (e : ℂ) • QkOf n f g
  have hG_mem : G ∈ H21 n := Submodule.smul_mem _ _ ((H21 n).starProjection_apply_mem _)
  have hG_sq : ‖G‖ ^ 2 = e ^ 2 * ‖QkOf n f g‖ ^ 2 := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos he, mul_pow]
  have hG_inner : (inner ℂ G k).re = e * ‖QkOf n f g‖ ^ 2 := by
    dsimp only [G, k]
    rw [inner_smul_left, Complex.conj_ofReal, Complex.re_ofReal_mul, ← inner_conj_symm,
      Complex.conj_re, QkOf, re_inner_starProjection]
  have heQk : e * ‖QkOf n f g‖ ^ 2 = 2 * (inner ℂ G k).re - ‖G‖ ^ 2 / e := by
    rw [hG_inner, hG_sq]
    field_simp [he.ne']
    ring
  have hclip_int : Integrable (fun x ↦ 2 * ‖G x‖ + max (η' - ‖G x‖) 0 ^ 2 / η')
      (stdGaussian (n + n)) := by
    refine ((((Lp.memLp G).integrable one_le_two).norm).const_mul 2).add ?_
    refine (integrable_const η').mono'
      ((continuous_id.div_const η').comp_aestronglyMeasurable
        ((continuous_pow 2).comp_aestronglyMeasurable
          ((aestronglyMeasurable_const.sub (Lp.memLp G).aestronglyMeasurable.norm).sup
            aestronglyMeasurable_const)))
      (Filter.Eventually.of_forall fun x ↦ ?_)
    have hm_nn : 0 ≤ max (η' - ‖G x‖) 0 := le_max_right _ _
    have hm_le : max (η' - ‖G x‖) 0 ≤ η' := max_le (by linarith [norm_nonneg (G x)]) hη'_pos.le
    rw [Real.norm_eq_abs, abs_of_nonneg (div_nonneg (sq_nonneg _) hη'_pos.le),
      div_le_iff₀ hη'_pos]
    nlinarith [pow_le_pow_left₀ hm_nn hm_le 2]
  have hstep3 : η' + 2 * (inner ℂ G k).re - η' * ‖k‖ ^ 2
      ≤ ∫ x, (2 * ‖G x‖ + max (η' - ‖G x‖) 0 ^ 2 / η') ∂(stdGaussian (n + n)) := by
    have hlhs_eq : η' + 2 * (inner ℂ G k).re - η' * ‖k‖ ^ 2
        = ∫ x, (η' + 2 * hre (G x) (k x) - η' * ‖k x‖ ^ 2) ∂(stdGaussian (n + n)) := by
      have i1 : Integrable (fun _ ↦ η') (stdGaussian (n + n)) := integrable_const η'
      have i2 : Integrable (fun x ↦ 2 * hre (G x) (k x)) (stdGaussian (n + n)) :=
        (integrable_hre G k).const_mul 2
      have i12 : Integrable (fun x ↦ η' + 2 * hre (G x) (k x)) (stdGaussian (n + n)) :=
        i1.add i2
      have i3 : Integrable (fun x ↦ η' * ‖k x‖ ^ 2) (stdGaussian (n + n)) :=
        ((Lp.memLp k).integrable_norm_pow two_ne_zero).const_mul η'
      rw [integral_sub i12 i3, integral_add i1 i2, integral_const, probReal_univ,
        one_smul, integral_const_mul, integral_const_mul, ← re_inner_eq_integral,
        ← norm_sq_eq_integral]
    rw [hlhs_eq]
    have ilhs : Integrable (fun x ↦ η' + 2 * hre (G x) (k x) - η' * ‖k x‖ ^ 2)
        (stdGaussian (n + n)) :=
      ((integrable_const η').add ((integrable_hre G k).const_mul 2)).sub
        (((Lp.memLp k).integrable_norm_pow two_ne_zero).const_mul η')
    refine integral_mono_ae ilhs hclip_int ?_
    filter_upwards [norm_kOf_le n hf hg] with x hkx
    have hre_le : hre (G x) (k x) ≤ ‖G x‖ * ‖k x‖ := by
      have h1 : hre (G x) (k x) = (conj (G x) * k x).re := by
        simp [hre, Complex.mul_re, Complex.conj_re, Complex.conj_im]
      rw [h1]
      exact (Complex.re_le_norm _).trans (by rw [norm_mul, Complex.norm_conj])
    have hq := quadratic_clip_le (b := ‖G x‖) hkx hη'_pos
    linarith
  set σ := η' / √Real.pi
  have hbuf_int : Integrable (fun x ↦ 2 * ∫ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC)
      (stdGaussian (n + n)) := by
    refine Integrable.const_mul ?_ 2
    refine ((((Lp.memLp G).integrable one_le_two).norm).add
      (integrable_const (|σ| * (√Real.pi / 2)))).mono'
      ((continuous_buffered_norm σ).comp_aestronglyMeasurable
        (Lp.memLp G).aestronglyMeasurable.norm)
      (Filter.Eventually.of_forall fun x ↦ ?_)
    have hnn : 0 ≤ ∫ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC :=
      integral_nonneg fun _ ↦ norm_nonneg _
    rw [Real.norm_eq_abs, abs_of_nonneg hnn]
    have hdom : ∀ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ≤ ‖G x‖ + |σ| * ‖z‖ := fun z ↦
      (norm_add_le _ _).trans (by simp [Complex.norm_real])
    calc ∫ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC
        ≤ ∫ z : ℂ, (‖G x‖ + |σ| * ‖z‖) ∂gaussC :=
          integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ norm_nonneg _)
            ((integrable_const _).add (integrable_norm_gaussC.const_mul _))
            (Filter.Eventually.of_forall hdom)
      _ = ‖G x‖ + |σ| * (√Real.pi / 2) := by
          rw [integral_add (integrable_const _) (integrable_norm_gaussC.const_mul _),
            integral_const, probReal_univ, one_smul, integral_const_mul, PhysicalRice.mean_norm]
  have hstep4 : ∫ x, (2 * ‖G x‖ + max (η' - ‖G x‖) 0 ^ 2 / η') ∂(stdGaussian (n + n))
      ≤ √(Real.pi * ‖G‖ ^ 2 + η' ^ 2) := by
    calc ∫ x, (2 * ‖G x‖ + max (η' - ‖G x‖) 0 ^ 2 / η') ∂(stdGaussian (n + n))
        ≤ ∫ x, (2 * ∫ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n)) :=
          integral_mono hclip_int hbuf_int fun x ↦
            clipped_payoff_le_buffered_gaussC (norm_nonneg (G x)) hη'_pos
      _ = 2 * ∫ x, (∫ z : ℂ, ‖(‖G x‖ : ℂ) + (σ : ℂ) * z‖ ∂gaussC) ∂(stdGaussian (n + n)) :=
          integral_const_mul 2 _
      _ ≤ 2 * ((√Real.pi / 2) * √(‖G‖ ^ 2 + σ ^ 2)) :=
          mul_le_mul_of_nonneg_left (buffered_norm_H21_real_le_sqrt_pi_div_two n hG_mem σ)
            zero_le_two
      _ = √(Real.pi * ‖G‖ ^ 2 + η' ^ 2) := by
          have hring : 2 * ((√Real.pi / 2) * √(‖G‖ ^ 2 + σ ^ 2))
              = √Real.pi * √(‖G‖ ^ 2 + σ ^ 2) := by ring
          rw [hring, ← Real.sqrt_mul Real.pi_pos.le]
          congr 1
          dsimp only [σ]
          rw [div_pow, Real.sq_sqrt Real.pi_pos.le]
          field_simp [Real.pi_pos.ne']
  set S := √(Real.pi * ‖G‖ ^ 2 + η' ^ 2)
  have hS_sq : S ^ 2 = Real.pi * ‖G‖ ^ 2 + η' ^ 2 := Real.sq_sqrt (by positivity)
  have hG_from_S : ‖G‖ ^ 2 = (S ^ 2 - η' ^ 2) / Real.pi := by
    rw [hS_sq]; field_simp [Real.pi_pos.ne']; ring
  have hopt : S - ‖G‖ ^ 2 / e ≤ e * (Real.pi / 4) + η' ^ 2 / (Real.pi * e) := by
    rw [hG_from_S]
    have hpie_pos : 0 < Real.pi * e := by positivity
    have hid_S : e * (Real.pi / 4) + η' ^ 2 / (Real.pi * e) - (S - (S ^ 2 - η' ^ 2) / Real.pi / e)
        = (S - Real.pi * e / 2) ^ 2 / (Real.pi * e) := by
      field_simp [Real.pi_pos.ne', he.ne']
      ring
    linarith [div_nonneg (sq_nonneg (S - Real.pi * e / 2)) hpie_pos.le]
  linarith [hstep12, heQk, hstep3, hstep4, hopt]

/-- **Theorem `4.18(a)` (`higher-degree/STATUS.md`)**: for every `n : ℕ`, `K₅` orthogonal to
`H10 n` and `H21 n`, `e > 0`, `η > 0`, and unimodular `(f, g)`,
`V5Of n K₅ e η f g ≤ (1 − η) * tOf n f g ^ 2 + e * (π / 4) + η^2 / (π * e)`. -/
theorem V5Of_le_gaussian_buffer (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {e η : ℝ} (he : 0 < e) (hη : 0 < η)
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n + n)))
    (hg : g ∈ Unimod (stdGaussian (n + n))) :
    V5Of n K₅ e η f g ≤ (1 - η) * tOf n f g ^ 2 + e * (Real.pi / 4) + η ^ 2 / (Real.pi * e) :=
  V5Of_le_gaussian_buffer_tuned n K₅ hK10 hK21 he hη.le hη le_rfl hf hg

/-- Rational interval corollary builder using Mathlib's 20-digit `π` bounds. -/
theorem V5Of_lt_of_tOf_le (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ)
    {e η B t₁ : ℝ} (he : 0 < e) (hη : 0 < η) (hη1 : η ≤ 1)
    (hnum : (1 - η) * t₁ ^ 2 + e * (3.14159265358979323847 / 4)
      + η ^ 2 / (3.14159265358979323846 * e) < B)
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n + n)))
    (hg : g ∈ Unimod (stdGaussian (n + n))) (ht : tOf n f g ≤ t₁) :
    V5Of n K₅ e η f g < B := by
  have hmain := V5Of_le_gaussian_buffer n K₅ hK10 hK21 he hη hf hg
  have ht_nn : 0 ≤ tOf n f g := norm_nonneg _
  have ht_sq : tOf n f g ^ 2 ≤ t₁ ^ 2 := pow_le_pow_left₀ ht_nn ht 2
  have hterm1 : (1 - η) * tOf n f g ^ 2 ≤ (1 - η) * t₁ ^ 2 :=
    mul_le_mul_of_nonneg_left ht_sq (by linarith)
  have hterm2 : e * (Real.pi / 4) ≤ e * (3.14159265358979323847 / 4) :=
    mul_le_mul_of_nonneg_left (by linarith [Real.pi_lt_d20]) he.le
  have hterm3 : η ^ 2 / (Real.pi * e) ≤ η ^ 2 / (3.14159265358979323846 * e) :=
    div_le_div_of_nonneg_left (sq_nonneg η) (by positivity)
      (mul_le_mul_of_nonneg_right Real.pi_gt_d20.le he.le)
  linarith

/-- Capped game `gC = (1, -39/50, 779/10000)`: `V5Of < 500/701` for `t ≤ 32630364 / 100000000`. -/
theorem V5Of_gC_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 32630364 / 100000000) :
    V5Of n K₅ (39 / 50) (779 / 10000) f g < 500 / 701 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Capped game `gC = (1, -39/50, 779/10000)`: `V5Of < 500/701` for `t ≤ 3263 / 10000`. -/
theorem V5Of_gC_lt_3263 (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 3263 / 10000) :
    V5Of n K₅ (39 / 50) (779 / 10000) f g < 500 / 701 :=
  V5Of_gC_lt n K₅ hK10 hK21 hf hg (ht.trans (by norm_num))

/-- Ridge game `g80 = (1, -4/5, 341/2500)`: `V5Of < 1000/1403` for `t ≤ 29867153 / 100000000`. -/
theorem V5Of_g80_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 29867153 / 100000000) :
    V5Of n K₅ (4 / 5) (341 / 2500) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Ridge game `g81 = (1, -81/100, 819/5000)`: `V5Of < 1000/1403` for `t ≤ 28103186 / 100000000`. -/
theorem V5Of_g81_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 28103186 / 100000000) :
    V5Of n K₅ (81 / 100) (819 / 5000) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Ridge game `g82 = (1, -41/50, 97/500)`: `V5Of < 1000/1403` for `t ≤ 25913157 / 100000000`. -/
theorem V5Of_g82_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 25913157 / 100000000) :
    V5Of n K₅ (41 / 50) (97 / 500) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Ridge game `g83 = (1, -83/100, 2241/10000)`: `V5Of < 1000/1403` for
`t ≤ 23159934 / 100000000`. -/
theorem V5Of_g83_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 23159934 / 100000000) :
    V5Of n K₅ (83 / 100) (2241 / 10000) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Ridge game `g84 = (1, -21/25, 319/1250)`: `V5Of < 1000/1403` for `t ≤ 19508135 / 100000000`. -/
theorem V5Of_g84_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 19508135 / 100000000) :
    V5Of n K₅ (21 / 25) (319 / 1250) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

/-- Untailed optimum `gA = (1, -8493/10000, 2827/10000)`: `V5Of < 1000/1403` for
`t ≤ 14825860 / 100000000`. -/
theorem V5Of_gA_lt (n : ℕ) (K₅ : Submodule ℂ (L2G n)) [K₅.HasOrthogonalProjection]
    (hK10 : K₅ ≤ (H10 n)ᗮ) (hK21 : K₅ ≤ (H21 n)ᗮ) {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n + n))) (hg : g ∈ Unimod (stdGaussian (n + n)))
    (ht : tOf n f g ≤ 14825860 / 100000000) :
    V5Of n K₅ (8493 / 10000) (2827 / 10000) f g < 1000 / 1403 :=
  V5Of_lt_of_tOf_le n K₅ hK10 hK21 (by norm_num) (by norm_num) (by norm_num) (by norm_num) hf hg ht

end

end Grothe.LowerAnalytic
