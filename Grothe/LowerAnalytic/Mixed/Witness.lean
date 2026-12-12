import Grothe.LowerAnalytic.Witness

/-!
# The mixed witness `P₁,₀ − e P₂,₁ + j P₃,₂` and its transfer

The research lower bounds of #1298, #1311 and #1324 (`research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md` §1,
`bridge-codex-0ee5/PROOF.md` §1, `prism-codex-0ee5/PROOF.md` §1) use one fixed operator
`T = P − eQ + jS`, where `P, Q, S` project onto the complex Wiener chaoses of bidegrees
`(1,0), (2,1), (3,2)`. Its coefficients are the convex mixture of the cubic witness `P − EQ` and the
degree-five game `P − εQ + ηS`: `e = (1−w)E + wε`, `j = wη`.

This module provides the frame of that argument, for arbitrary real coefficients:

* `chargeOne5 n`, the span of `z_l`, `z_a z_b z̄_c` and `z_a z_b z_c z̄_d z̄_e` in `L²(γ_n)`, and
  `H32 n = chargeOne5 n ⊓ (chargeOne3 n)ᗮ`. Every charge-one polynomial of degree at most five is
  a sum of Wick polynomials of bidegrees `(1,0), (2,1), (3,2)`, and the first two span
  `chargeOne3 n`, so `H32 n` is the span of the Wick quintics of bidegree `(3,2)`. The proofs below
  use only that `H32 n` is finite-dimensional and orthogonal to `chargeOne3 n ⊇ H10 n, H21 n`.
* `mixedOf n K L e j = P₁,₀ − e P_K + j P_L` for closed `K, L`, and `mixedWitness n e j` for
  `(K, L) = (H21 n, H32 n)`. It is self-adjoint, agrees with `witness n e 0` at `j = 0`
  (`mixedWitness_zero`), and is affine in its coefficients (`mixedOf_mix`): on the same pair
  `V_w = (1−w) V_{E,0} + w V_{ε,η}` (`re_inner_mixedWitness_mix`).
* The polarisation identity `Re⟪h+k, T(h−k)⟫ = Re⟪h,Th⟫ − Re⟪k,Tk⟫` with
  `Re⟪u,Tu⟫ = ‖P₁,₀u‖² − e‖P₂,₁u‖² + j‖P₃,₂u‖²` (`re_inner_mixedWitness_polar`) and Bessel's
  inequality `‖P₁,₀u‖² + ‖P₂,₁u‖² + ‖P₃,₂u‖² ≤ ‖u‖²` (`bessel_three`), the source of the relaxation
  `‖Sh‖² ≤ 1 − t² − ‖Qh‖² − ‖k‖²` of the research notes.
* The transfer: if `MixedCap n e j B` holds for all large `n`, with `e, j ≥ 0`, then
  `TransferInputsL2 B` (`transferInputs_of_mixedCap`) and `1/B ≤ K` for every admissible `K`
  (`lower_of_mixedCap`). The value side is `1 − (1+e)/(n+1) ≤ ‖∑ₗ ⟪uₗ, T uₗ⟫‖` on `uₗ = z_l/‖z‖`
  (`norm_pairVal_mixedWitness`), since `j P₃,₂` is positive semidefinite.

Agent-ID: claude-b9ee, #1337 (epic #1329).
-/

namespace Grothe.LowerAnalytic

open MeasureTheory MvPolynomial Grothe.Lower
open scoped ComplexConjugate

noncomputable section

variable (n : ℕ)

/-! ### The charge-one quintic monomials and the fifth chaos `H₃,₂` -/

/-- The charge-one quintic monomial `z_a z_b z_c conj(z_d) conj(z_e)`. -/
def quinc (a b c d e : Fin n) (x : Fin (n + n) → ℝ) : ℂ :=
  zc n a x * zc n b x * zc n c x * conj (zc n d x) * conj (zc n e x)

lemma continuous_quinc (a b c d e : Fin n) : Continuous (quinc n a b c d e) :=
  ((((continuous_zc n a).mul (continuous_zc n b)).mul (continuous_zc n c)).mul
    (Complex.continuous_conj.comp (continuous_zc n d))).mul
    (Complex.continuous_conj.comp (continuous_zc n e))

lemma memLp_quinc (a b c d e : Fin n) : MemLp (quinc n a b c d e) 2 (stdGaussian (n + n)) := by
  rw [memLp_two_iff_integrable_sq_norm (continuous_quinc n a b c d e).aestronglyMeasurable]
  refine integrable_of_abs_le_eval ((continuous_quinc n a b c d e).norm.pow 2).aestronglyMeasurable
    ((∑ i : Fin (n + n), X i ^ 2) ^ 5) fun x => ?_
  simp only [map_pow, map_sum, eval_X]
  rw [← rad_sq, abs_of_nonneg (sq_nonneg _), quinc, norm_mul, norm_mul, norm_mul, norm_mul,
    Complex.norm_conj, Complex.norm_conj, mul_pow, mul_pow, mul_pow, mul_pow]
  calc ‖zc n a x‖ ^ 2 * ‖zc n b x‖ ^ 2 * ‖zc n c x‖ ^ 2 * ‖zc n d x‖ ^ 2 * ‖zc n e x‖ ^ 2
      ≤ rad n x ^ 2 * rad n x ^ 2 * rad n x ^ 2 * rad n x ^ 2 * rad n x ^ 2 := by
        gcongr <;> exact norm_zc_le n _ x
    _ = (rad n x ^ 2) ^ 5 := by ring

/-- `z_a z_b z_c conj(z_d) conj(z_e)` as an element of `L²`. -/
def quinL (a b c d e : Fin n) : L2G n := (memLp_quinc n a b c d e).toLp _

/-- The index set of the quintic monomials. -/
abbrev Idx5 := Fin n × Fin n × Fin n × Fin n × Fin n

/-- The charge-one polynomials of degree `≤ 5`: the span of the `z_l`, the `z_a z_b z̄_c` and the
`z_a z_b z_c z̄_d z̄_e`. -/
def chargeOne5 : Submodule ℂ (L2G n) :=
  Submodule.span ℂ (Set.range (zL n) ∪ Set.range (fun p : Fin n × Fin n × Fin n => wL n p.1 p.2.1 p.2.2)
    ∪ Set.range fun p : Idx5 n => quinL n p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)

instance : FiniteDimensional ℂ (chargeOne5 n) :=
  FiniteDimensional.span_of_finite ℂ
    (((Set.finite_range _).union (Set.finite_range _)).union (Set.finite_range _))

lemma chargeOne3_le_chargeOne5 : chargeOne3 n ≤ chargeOne5 n :=
  Submodule.span_mono Set.subset_union_left

lemma H10_le_chargeOne3 : H10 n ≤ chargeOne3 n :=
  Submodule.span_mono Set.subset_union_left

lemma H21_le_chargeOne3 : H21 n ≤ chargeOne3 n := inf_le_left

instance : (chargeOne3 n).HasOrthogonalProjection := by
  have := Submodule.isComplete_of_finiteDimensional (chargeOne3 n)
  infer_instance

/-- **The fifth chaos `H₃,₂`**: the orthogonal complement of `chargeOne3` (that is, of
`H₁,₀ ⊕ H₂,₁`) inside the charge-one polynomials of degree `≤ 5`. -/
def H32 : Submodule ℂ (L2G n) := chargeOne5 n ⊓ (chargeOne3 n)ᗮ

instance : FiniteDimensional ℂ (H32 n) := Submodule.finiteDimensional_inf_left _ _

instance : (H32 n).HasOrthogonalProjection := by
  have := Submodule.isComplete_of_finiteDimensional (H32 n)
  infer_instance

lemma H32_le_orthogonal_chargeOne3 : H32 n ≤ (chargeOne3 n)ᗮ := inf_le_right

lemma H32_le_orthogonal_H10 : H32 n ≤ (H10 n)ᗮ :=
  (H32_le_orthogonal_chargeOne3 n).trans (Submodule.orthogonal_le (H10_le_chargeOne3 n))

lemma H32_le_orthogonal_H21 : H32 n ≤ (H21 n)ᗮ :=
  (H32_le_orthogonal_chargeOne3 n).trans (Submodule.orthogonal_le (H21_le_chargeOne3 n))

/-! ### Bessel's inequality for the three chaoses -/

section bessel

variable {F : Type*} [NormedAddCommGroup F] [InnerProductSpace ℂ F]

/-- If `K ≤ M`, projecting onto `M` first does not change the projection onto `K`. -/
lemma starProjection_starProjection_of_le {K M : Submodule ℂ F} [K.HasOrthogonalProjection]
    [M.HasOrthogonalProjection] (h : K ≤ M) (u : F) :
    K.starProjection (M.starProjection u) = K.starProjection u := by
  rw [← ContinuousLinearMap.comp_apply, Submodule.starProjection_comp_starProjection_of_le h]

/-- Three mutually orthogonal closed subspaces, the first two inside `M` and the third orthogonal
to `M`: the squared norms of the projections add up to at most `‖u‖²`. -/
lemma bessel_three_of_le {K₁ K₂ K₃ M : Submodule ℂ F} [K₁.HasOrthogonalProjection]
    [K₂.HasOrthogonalProjection] [K₃.HasOrthogonalProjection] [M.HasOrthogonalProjection]
    (h₁ : K₁ ≤ M) (h₂ : K₂ ≤ M) (h₁₂ : K₂ ≤ K₁ᗮ) (h₃ : K₃ ≤ Mᗮ) (u : F) :
    ‖K₁.starProjection u‖ ^ 2 + ‖K₂.starProjection u‖ ^ 2 + ‖K₃.starProjection u‖ ^ 2
      ≤ ‖u‖ ^ 2 := by
  have hM := normSq_starProjection_add_le M K₃ h₃ u
  have h12 := normSq_starProjection_add_le K₁ K₂ h₁₂ (M.starProjection u)
  rw [starProjection_starProjection_of_le h₁, starProjection_starProjection_of_le h₂] at h12
  linarith

end bessel

/-- **Bessel for `H₁,₀, H₂,₁, H₃,₂`**: `‖P₁,₀u‖² + ‖P₂,₁u‖² + ‖P₃,₂u‖² ≤ ‖u‖²`. -/
theorem bessel_three (u : L2G n) :
    ‖(H10 n).starProjection u‖ ^ 2 + ‖(H21 n).starProjection u‖ ^ 2
      + ‖(H32 n).starProjection u‖ ^ 2 ≤ ‖u‖ ^ 2 :=
  bessel_three_of_le (H10_le_chargeOne3 n) (H21_le_chargeOne3 n) (H21_le_orthogonal n)
    (H32_le_orthogonal_chargeOne3 n) u

/-! ### The mixed operator -/

section mixed

variable (K L : Submodule ℂ (L2G n)) [K.HasOrthogonalProjection] [L.HasOrthogonalProjection]

/-- The operator `P₁,₀ − e P_K + j P_L` (intended: `K = H₂,₁`, `L = H₃,₂`). -/
def mixedOf (e j : ℝ) : L2G n →L[ℂ] L2G n :=
  (H10 n).starProjection - (e : ℂ) • K.starProjection + (j : ℂ) • L.starProjection

lemma mixedOf_apply (e j : ℝ) (u : L2G n) :
    mixedOf n K L e j u = (H10 n).starProjection u - (e : ℂ) • K.starProjection u
      + (j : ℂ) • L.starProjection u := rfl

/-- Without the quintic the mixed operator is the cubic witness without tail. -/
lemma mixedOf_zero (e : ℝ) : mixedOf n K L e 0 = witnessOf n K e 0 := by
  ext u
  simp [mixedOf_apply, witnessOf_apply]

/-- **The mixture of coefficients**: `(1−w)(P − EQ) + w(P − εQ + ηS) = P − ((1−w)E + wε)Q + wηS`. -/
lemma mixedOf_mix (E ε η w : ℝ) (u : L2G n) :
    mixedOf n K L ((1 - w) * E + w * ε) (w * η) u
      = ((1 - w : ℝ) : ℂ) • mixedOf n K L E 0 u + ((w : ℝ) : ℂ) • mixedOf n K L ε η u := by
  simp only [mixedOf_apply, smul_add, smul_sub, smul_smul, Complex.ofReal_add, Complex.ofReal_mul,
    Complex.ofReal_sub, Complex.ofReal_one, Complex.ofReal_zero, zero_smul, add_zero]
  module

lemma inner_mixedOf_symm (e j : ℝ) (x y : L2G n) :
    inner ℂ (mixedOf n K L e j x) y = inner ℂ x (mixedOf n K L e j y) := by
  simp only [mixedOf_apply, inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    inner_smul_left, inner_smul_right, Submodule.inner_starProjection_left_eq_right,
    Complex.conj_ofReal]

/-- `Re ⟪u, T u⟫ = ‖P₁,₀u‖² − e‖P_K u‖² + j‖P_L u‖²`. -/
lemma re_inner_mixedOf (e j : ℝ) (u : L2G n) :
    (inner ℂ u (mixedOf n K L e j u)).re
      = ‖(H10 n).starProjection u‖ ^ 2 - e * ‖K.starProjection u‖ ^ 2
        + j * ‖L.starProjection u‖ ^ 2 := by
  simp only [mixedOf_apply, inner_add_right, inner_sub_right, inner_smul_right, Complex.add_re,
    Complex.sub_re, Complex.re_ofReal_mul, re_inner_starProjection]

/-- Polarisation: `Re ⟪h + k, T (h − k)⟫ = Re ⟪h, T h⟫ − Re ⟪k, T k⟫` for the self-adjoint `T`. -/
lemma re_inner_mixedOf_polar (e j : ℝ) (h k : L2G n) :
    (inner ℂ (h + k) (mixedOf n K L e j (h - k))).re
      = (inner ℂ h (mixedOf n K L e j h)).re - (inner ℂ k (mixedOf n K L e j k)).re := by
  rw [map_sub, inner_add_left, inner_sub_right, inner_sub_right]
  have hs : inner ℂ k (mixedOf n K L e j h) = conj (inner ℂ h (mixedOf n K L e j k)) := by
    rw [← inner_conj_symm, inner_mixedOf_symm]
  rw [hs]
  simp only [Complex.sub_re, Complex.add_re, Complex.conj_re]
  ring

/-- The quintic term only adds `j‖P_L u‖² ≥ 0` to the cubic witness without tail. -/
lemma re_inner_mixedOf_eq_witnessOf (e j : ℝ) (u : L2G n) :
    (inner ℂ u (mixedOf n K L e j u)).re
      = (inner ℂ u (witnessOf n K e 0 u)).re + j * ‖L.starProjection u‖ ^ 2 := by
  rw [re_inner_mixedOf, re_inner_witnessOf]
  ring

/-- **The value of the mixed operator on `z/‖z‖`**: for `K ⊥ H₁,₀`, `e ≥ 0` and `j ≥ 0`. -/
theorem re_pairVal_mixedOf (hK : K ≤ (H10 n)ᗮ) {e j : ℝ} (he : 0 ≤ e) (hj : 0 ≤ j) (hn : 0 < n) :
    1 - (1 + e) / (n + 1) ≤ (pairVal (mixedOf n K L e j) (uL n) (uL n)).re := by
  refine (re_pairVal_witnessOf n K hK he le_rfl hn).trans ?_
  unfold pairVal
  rw [Complex.re_sum, Complex.re_sum]
  refine Finset.sum_le_sum fun l _ => ?_
  rw [re_inner_mixedOf_eq_witnessOf]
  have := mul_nonneg hj (sq_nonneg ‖L.starProjection (uL n l)‖)
  linarith

end mixed

/-! ### The mixed witness on `L²(γ_n)` -/

/-- **The mixed witness** `T = P₁,₀ − e P₂,₁ + j P₃,₂`. -/
def mixedWitness (e j : ℝ) : L2G n →L[ℂ] L2G n := mixedOf n (H21 n) (H32 n) e j

lemma mixedWitness_zero (e : ℝ) : mixedWitness n e 0 = witness n e 0 :=
  mixedOf_zero n _ _ e

/-- `Re ⟪u, T u⟫ = ‖P₁,₀u‖² − e‖P₂,₁u‖² + j‖P₃,₂u‖²`. -/
lemma re_inner_mixedWitness (e j : ℝ) (u : L2G n) :
    (inner ℂ u (mixedWitness n e j u)).re
      = ‖(H10 n).starProjection u‖ ^ 2 - e * ‖(H21 n).starProjection u‖ ^ 2
        + j * ‖(H32 n).starProjection u‖ ^ 2 :=
  re_inner_mixedOf n _ _ e j u

/-- **The exact payoff of the mixed witness** on `f = h + k`, `g = h − k`:
`Re ⟪f, T g⟫ = ‖P₁,₀h‖² − e‖P₂,₁h‖² − ‖P₁,₀k‖² + e‖P₂,₁k‖² + j(‖P₃,₂h‖² − ‖P₃,₂k‖²)`. -/
theorem re_inner_mixedWitness_polar (e j : ℝ) (h k : L2G n) :
    (inner ℂ (h + k) (mixedWitness n e j (h - k))).re
      = ‖(H10 n).starProjection h‖ ^ 2 - e * ‖(H21 n).starProjection h‖ ^ 2
        - ‖(H10 n).starProjection k‖ ^ 2 + e * ‖(H21 n).starProjection k‖ ^ 2
        + j * (‖(H32 n).starProjection h‖ ^ 2 - ‖(H32 n).starProjection k‖ ^ 2) := by
  unfold mixedWitness
  rw [re_inner_mixedOf_polar, re_inner_mixedOf, re_inner_mixedOf]
  ring

/-- **The mixture on one pair**: `V_w = (1−w) V_{E,0} + w V_{ε,η}` for the same `f, g`, where
`V_{e,j} = Re ⟪f, (P − eQ + jS) g⟫` and `(e_w, j_w) = ((1−w)E + wε, wη)`. -/
theorem re_inner_mixedWitness_mix (E ε η w : ℝ) (f g : L2G n) :
    (inner ℂ f (mixedWitness n ((1 - w) * E + w * ε) (w * η) g)).re
      = (1 - w) * (inner ℂ f (mixedWitness n E 0 g)).re
        + w * (inner ℂ f (mixedWitness n ε η g)).re := by
  unfold mixedWitness
  rw [mixedOf_mix, inner_add_right, inner_smul_right, inner_smul_right, Complex.add_re,
    Complex.re_ofReal_mul, Complex.re_ofReal_mul]

/-- The quintic part of the half-sum is bounded by what the first two chaoses leave:
`‖P₃,₂h‖² ≤ ‖h‖² − ‖P₁,₀h‖² − ‖P₂,₁h‖²`. -/
theorem normSq_H32_le (u : L2G n) :
    ‖(H32 n).starProjection u‖ ^ 2
      ≤ ‖u‖ ^ 2 - ‖(H10 n).starProjection u‖ ^ 2 - ‖(H21 n).starProjection u‖ ^ 2 := by
  linarith [bessel_three n u]

theorem norm_pairVal_mixedWitness {e j : ℝ} (he : 0 ≤ e) (hj : 0 ≤ j) (hn : 0 < n) :
    1 - (1 + e) / (n + 1) ≤ ‖pairVal (mixedWitness n e j) (uL n) (uL n)‖ :=
  (re_pairVal_mixedOf n _ _ (H21_le_orthogonal n) he hj hn).trans (Complex.re_le_norm _)

/-- The scalar cap `B` of the mixed witness `(e, j)` in dimension `n`. -/
def MixedCap (n : ℕ) (e j B : ℝ) : Prop :=
  ScalarCap (stdGaussian (n + n)) (mixedWitness n e j) B

/-- **The transfer inputs from the scalar caps of the mixed witness.** -/
theorem transferInputs_of_mixedCap {e j B : ℝ} (he : 0 ≤ e) (hj : 0 ≤ j) (N : ℕ)
    (hcap : ∀ n, N ≤ n → MixedCap n e j B) : TransferInputsL2 B := by
  intro δ hδ
  obtain ⟨n, hNn, hn, hδn⟩ : ∃ n : ℕ, N ≤ n ∧ 0 < n ∧ (1 + e) / (n + 1) ≤ δ := by
    refine ⟨max N ⌈(1 + e) / δ⌉₊, le_max_left _ _, ?_, ?_⟩
    · have : 0 < ⌈(1 + e) / δ⌉₊ := Nat.ceil_pos.2 (div_pos (by linarith) hδ)
      exact lt_of_lt_of_le this (le_max_right _ _)
    · have h1 : (1 + e) / δ ≤ ⌈(1 + e) / δ⌉₊ := Nat.le_ceil _
      have h2 : (⌈(1 + e) / δ⌉₊ : ℝ) ≤ ((max N ⌈(1 + e) / δ⌉₊ : ℕ) : ℝ) := by
        exact_mod_cast le_max_right _ _
      rw [div_le_iff₀ (by positivity)]
      rw [div_le_iff₀ hδ] at h1
      nlinarith
  exact ⟨Fin (n + n) → ℝ, inferInstance, stdGaussian (n + n), inferInstance, mixedWitness n e j,
    Fin n, inferInstance, uL n, uL n, hcap n hNn, ae_sum_normSq_uL_le n, ae_sum_normSq_uL_le n,
    le_trans (by linarith) (norm_pairVal_mixedWitness n he hj hn)⟩

/-- **The lower transfer of the mixed witness**: a scalar cap `B` of `P − eQ + jS` in all large
dimensions, with `e, j ≥ 0`, gives `1/B ≤ K` for every admissible Grothendieck bound `K`. -/
theorem lower_of_mixedCap {e j B K : ℝ} (he : 0 ≤ e) (hj : 0 ≤ j) (N : ℕ)
    (hcap : ∀ n, N ≤ n → MixedCap n e j B) (hK : IsGrothendieckBound K) : 1 / B ≤ K :=
  transfer_lower (transferInputs_of_mixedCap he hj N hcap) hK

end

end Grothe.LowerAnalytic
