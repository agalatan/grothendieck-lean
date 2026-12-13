import Grothe.Upper.Weighted.Anisotropic
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.Analysis.Matrix.PosDef

set_option warningAsError true

/-!
# Rectangular `2 × 1` and `2 × 2` weighted-`L²` Gaussian Schur inequalities

Proves the weighted-`L²` holomorphic Gaussian correlation bounds for `2 × 2` symmetric
cross-covariance (`HholPair`, `k = 3`) and `2 × 1` rectangular cross-covariance (`Hhol21`,
`k = 2`), matching `two-bounds §3` and the contour tests in `contours.py`.

## Main results

- `norm_HholPair_weighted_le`: whenever `0 < α < 2`, `Admissible22 α R`, and
  `F, G ∈ L²(muAlpha2 α α)` (with no `L^∞` restriction),
  `‖HholPair F G R‖ ≤ detCost22 α R * ‖F‖_{α,α} * ‖G‖_{α,α}`.
- `norm_Hhol21_le`: whenever `0 < α < 2`, `Admissible21 α a`, `F ∈ L²(muAlpha2 α α)`, and
  `g ∈ L²(muAlpha α)`,
  `‖Hhol21 F g a‖ ≤ detCost21 α a * ‖F‖_{α,α} * ‖g‖_α`.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Complex Real
open Sym2R SchurKernel SchurBound SchurIntegrability SchurMain GaussianAmplitude
open scoped Real ComplexConjugate ENNReal Matrix ComplexOrder

noncomputable section

/-! ### 1. Private block-matrix Schur algebra and spectral determinant bound -/

section PrivateMatrix

private def reMat {p q : Type*} (M : Matrix p q ℂ) : Matrix p q ℝ :=
  fun r s ↦ (M r s).re

private def imMat {p q : Type*} (M : Matrix p q ℂ) : Matrix p q ℝ :=
  fun r s ↦ (M r s).im

private def ofRealMat {p q : Type*} (M : Matrix p q ℝ) : Matrix p q ℂ :=
  fun r s ↦ (M r s : ℂ)

private lemma ofRealMat_add {p q : Type*} (A B : Matrix p q ℝ) :
    ofRealMat (A + B) = ofRealMat A + ofRealMat B := by
  ext r s; simp [ofRealMat]

private lemma ofRealMat_sub {p q : Type*} (A B : Matrix p q ℝ) :
    ofRealMat (A - B) = ofRealMat A - ofRealMat B := by
  ext r s; simp [ofRealMat]

private lemma ofRealMat_neg {p q : Type*} (A : Matrix p q ℝ) :
    ofRealMat (-A) = -ofRealMat A := by
  ext r s; simp [ofRealMat]

private lemma ofRealMat_transpose {p q : Type*} (A : Matrix p q ℝ) :
    ofRealMat Aᵀ = (ofRealMat A)ᵀ := by
  ext r s; rfl

private lemma ofRealMat_conjTranspose {p q : Type*} (A : Matrix p q ℝ) :
    (ofRealMat A)ᴴ = ofRealMat Aᵀ := by
  ext r s; simp [ofRealMat]

private lemma ofRealMat_mul {p q l : Type*} [Fintype q]
    (A : Matrix p q ℝ) (B : Matrix q l ℝ) :
    ofRealMat (A * B) = ofRealMat A * ofRealMat B := by
  ext r s; simp [ofRealMat, Matrix.mul_apply]

private lemma ofRealMat_one {p : Type*} [DecidableEq p] :
    ofRealMat (1 : Matrix p p ℝ) = 1 := by
  ext r s; by_cases h : r = s <;> simp [ofRealMat, Matrix.one_apply, h]

private lemma ofRealMat_det {p : Type*} [Fintype p] [DecidableEq p] (A : Matrix p p ℝ) :
    (ofRealMat A).det = (A.det : ℂ) := by
  have heq : ofRealMat A = Complex.ofRealHom.mapMatrix A := by ext r s; rfl
  rw [heq, ← RingHom.map_det]
  rfl

private lemma ofRealMat_inv {p : Type*} [Fintype p] [DecidableEq p] (A : Matrix p p ℝ) :
    ofRealMat A⁻¹ = (ofRealMat A)⁻¹ := by
  by_cases h : IsUnit A.det
  · have hC : IsUnit (ofRealMat A).det := by
      rw [ofRealMat_det, isUnit_iff_ne_zero]
      exact Complex.ofReal_ne_zero.mpr (isUnit_iff_ne_zero.mp h)
    have hmul : ofRealMat A * ofRealMat A⁻¹ = 1 := by
      rw [← ofRealMat_mul, Matrix.mul_nonsing_inv A h, ofRealMat_one]
    calc ofRealMat A⁻¹ = ((ofRealMat A)⁻¹ * ofRealMat A) * ofRealMat A⁻¹ := by
          rw [Matrix.nonsing_inv_mul _ hC, Matrix.one_mul]
      _ = (ofRealMat A)⁻¹ * (ofRealMat A * ofRealMat A⁻¹) := by rw [Matrix.mul_assoc]
      _ = (ofRealMat A)⁻¹ := by rw [hmul, Matrix.mul_one]
  · have hC : ¬IsUnit (ofRealMat A).det := by
      rw [ofRealMat_det, isUnit_iff_ne_zero]
      have h0 : A.det = 0 := not_ne_iff.mp (mt isUnit_iff_ne_zero.mpr h)
      simp [h0]
    rw [Matrix.nonsing_inv_apply_not_isUnit A h, Matrix.nonsing_inv_apply_not_isUnit _ hC]
    ext r s; simp [ofRealMat]

private lemma det_one_add_skew_ge_one {N : Type*} [Fintype N] [DecidableEq N]
    {M : Matrix N N ℂ} (hM : Mᴴ = -M) :
    1 ≤ ‖(1 + M).det‖ ^ 2 := by
  set P : Matrix N N ℂ := M * Mᴴ
  have hP : P.PosSemidef := Matrix.posSemidef_self_mul_conjTranspose M
  have hmul : (1 + M) * (1 + M)ᴴ = 1 + P := by
    rw [Matrix.conjTranspose_add, Matrix.conjTranspose_one, hM]
    simp only [P, hM, Matrix.add_mul, Matrix.mul_add, Matrix.one_mul, Matrix.mul_one,
      Matrix.mul_neg]
    abel
  have hdet_lhs' : (((1 + M) * (1 + M)ᴴ).det).re = ‖(1 + M).det‖ ^ 2 := by
    rw [Matrix.det_mul, Matrix.det_conjTranspose]
    change ((1 + M).det * conj (1 + M).det).re = ‖(1 + M).det‖ ^ 2
    rw [Complex.mul_conj, Complex.ofReal_re, Complex.normSq_eq_norm_sq]
  rw [← hdet_lhs', hmul]
  let U := (hP.isHermitian.eigenvectorUnitary : Matrix N N ℂ)
  have hU : U * star U = 1 := Unitary.coe_mul_star_self hP.isHermitian.eigenvectorUnitary
  let eig := hP.isHermitian.eigenvalues
  have hspec : P = U * Matrix.diagonal (RCLike.ofReal ∘ eig) * star U := by
    simpa [U, eig, Unitary.conjStarAlgAut_apply] using hP.isHermitian.spectral_theorem
  have h1P : 1 + P = U * Matrix.diagonal (fun i ↦ ((1 + eig i : ℝ) : ℂ)) * star U := by
    rw [hspec, ← hU]
    have hdiag : (1 : Matrix N N ℂ) + Matrix.diagonal (RCLike.ofReal ∘ eig) =
        Matrix.diagonal (fun i ↦ ((1 + eig i : ℝ) : ℂ)) := by
      ext i k; by_cases hik : i = k <;> simp [hik]
    calc U * star U + U * Matrix.diagonal (RCLike.ofReal ∘ eig) * star U
        = U * (1 + Matrix.diagonal (RCLike.ofReal ∘ eig)) * star U := by
          simp [Matrix.mul_add, Matrix.add_mul]
      _ = U * Matrix.diagonal (fun i ↦ ((1 + eig i : ℝ) : ℂ)) * star U := by rw [hdiag]
  have hdet1P : (1 + P).det = ((∏ i : N, (1 + eig i) : ℝ) : ℂ) := by
    rw [h1P, Matrix.det_mul, Matrix.det_mul, Matrix.det_diagonal]
    have hUdet : U.det * (star U).det = 1 := by
      rw [← Matrix.det_mul, hU, Matrix.det_one]
    calc U.det * (∏ i : N, ((1 + eig i : ℝ) : ℂ)) * (star U).det
        = (U.det * (star U).det) * (∏ i : N, ((1 + eig i : ℝ) : ℂ)) := by ring
      _ = ((∏ i : N, (1 + eig i) : ℝ) : ℂ) := by rw [hUdet, one_mul]; push_cast; rfl
  rw [hdet1P, Complex.ofReal_re]
  have hprod_ge : ∀ s : Finset N, (1 : ℝ) ≤ ∏ i ∈ s, (1 + eig i) := by
    intro s
    induction s using Finset.induction_on with
    | empty => simp
    | insert a s ha ih =>
      rw [Finset.prod_insert ha]
      nlinarith [hP.eigenvalues_nonneg a, ih]
  exact hprod_ge Finset.univ

private lemma det_posDef_le_norm_det_add_skew {N : Type*} [Fintype N] [DecidableEq N]
    {G H : Matrix N N ℂ} (hG : G.PosDef) (hH : Hᴴ = -H) :
    0 < G.det.re ∧ G.det.re ≤ ‖(G + H).det‖ := by
  let U := (hG.isHermitian.eigenvectorUnitary : Matrix N N ℂ)
  have hU_star : star U * U = 1 := Unitary.coe_star_mul_self hG.isHermitian.eigenvectorUnitary
  let d := hG.isHermitian.eigenvalues
  have hd : ∀ i, 0 < d i := hG.eigenvalues_pos
  have hspec : G = U * Matrix.diagonal (RCLike.ofReal ∘ d) * star U := by
    simpa [U, d, Unitary.conjStarAlgAut_apply] using hG.isHermitian.spectral_theorem
  have hGdet_eq : G.det = ((∏ i : N, d i : ℝ) : ℂ) := by
    rw [hG.isHermitian.det_eq_prod_eigenvalues]
    change (∏ i : N, ((d i : ℝ) : ℂ)) = ((∏ i : N, d i : ℝ) : ℂ)
    exact (Complex.ofReal_prod _ _).symm
  have hGdet_re : G.det.re = ∏ i : N, d i := by
    rw [hGdet_eq, Complex.ofReal_re]
  have hprod_pos : 0 < ∏ i : N, d i := Finset.prod_pos fun i _ ↦ hd i
  have hGdet_pos : 0 < G.det.re := by rwa [hGdet_re]
  have hGdet_norm : ‖G.det‖ = G.det.re := by
    rw [hGdet_re, hGdet_eq, Complex.norm_of_nonneg hprod_pos.le]
  refine ⟨hGdet_pos, ?_⟩
  let Dinv : Matrix N N ℂ := Matrix.diagonal fun i ↦ (((√(d i))⁻¹ : ℝ) : ℂ)
  have hDinv_herm : Dinvᴴ = Dinv := by
    ext i k
    by_cases hik : i = k
    · subst hik; simp [Dinv]
    · simp [Dinv, hik, Ne.symm hik]
  let Linv : Matrix N N ℂ := Dinv * star U
  have hLinv_ct : Linvᴴ = U * Dinv := by
    change (Dinv * Uᴴ)ᴴ = U * Dinv
    rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_conjTranspose, hDinv_herm]
  have hLGL : Linv * G * Linvᴴ = 1 := by
    rw [hLinv_ct, hspec]
    calc Dinv * star U * (U * Matrix.diagonal (RCLike.ofReal ∘ d) * star U) * (U * Dinv)
        = Dinv * ((star U * U) * Matrix.diagonal (RCLike.ofReal ∘ d) * (star U * U)) * Dinv := by
          simp only [Matrix.mul_assoc]
      _ = Dinv * Matrix.diagonal (RCLike.ofReal ∘ d) * Dinv := by
          rw [hU_star, Matrix.one_mul, Matrix.mul_one]
      _ = 1 := by
          simp only [Dinv, Matrix.diagonal_mul_diagonal]
          ext i k
          by_cases hik : i = k
          · subst hik
            simp only [Matrix.diagonal_apply_eq, Matrix.one_apply_eq, Function.comp_apply]
            have hsq : √(d i) ≠ 0 := (Real.sqrt_pos.2 (hd i)).ne'
            have hval : (√(d i))⁻¹ * d i * (√(d i))⁻¹ = 1 := by
              calc (√(d i))⁻¹ * d i * (√(d i))⁻¹
                  = (√(d i))⁻¹ * (√(d i) * √(d i)) * (√(d i))⁻¹ := by
                    rw [Real.mul_self_sqrt (hd i).le]
                _ = 1 := by field_simp [hsq]
            change (((√(d i))⁻¹ : ℝ) : ℂ) * ((d i : ℝ) : ℂ) * (((√(d i))⁻¹ : ℝ) : ℂ) = 1
            exact_mod_cast hval
          · simp [hik]
  let M : Matrix N N ℂ := Linv * H * Linvᴴ
  have hM_skew : Mᴴ = -M := by
    change (Linv * H * Linvᴴ)ᴴ = -(Linv * H * Linvᴴ)
    have h1 : (Linv * H * Linvᴴ)ᴴ = (Linvᴴ)ᴴ * (Linv * H)ᴴ := Matrix.conjTranspose_mul _ _
    have h2 : (Linv * H)ᴴ = Hᴴ * Linvᴴ := Matrix.conjTranspose_mul _ _
    rw [h1, h2, Matrix.conjTranspose_conjTranspose, hH, Matrix.neg_mul, Matrix.mul_neg]
    simp only [Linv, Matrix.mul_assoc]
  have hLGH : Linv * (G + H) * Linvᴴ = 1 + M := by
    rw [Matrix.mul_add, Matrix.add_mul, hLGL]
  have h1M : 1 ≤ ‖(1 + M).det‖ := by
    have hsq := det_one_add_skew_ge_one hM_skew
    nlinarith [norm_nonneg (1 + M).det]
  have hdet_one : (‖Linv.det‖ * ‖Linvᴴ.det‖) * ‖G.det‖ = 1 := by
    have := congrArg (fun X : Matrix N N ℂ ↦ ‖X.det‖) hLGL
    simp only [Matrix.det_mul, Matrix.det_one, norm_mul, norm_one] at this
    linarith
  have hdet_GH : ‖(1 + M).det‖ = (‖Linv.det‖ * ‖Linvᴴ.det‖) * ‖(G + H).det‖ := by
    have := congrArg (fun X : Matrix N N ℂ ↦ ‖X.det‖) hLGH
    simp only [Matrix.det_mul, norm_mul] at this
    linarith
  have hfac_pos : 0 < ‖Linv.det‖ * ‖Linvᴴ.det‖ := by
    by_contra hle
    push Not at hle
    have h0 : ‖Linv.det‖ * ‖Linvᴴ.det‖ = 0 :=
      le_antisymm hle (mul_nonneg (norm_nonneg _) (norm_nonneg _))
    rw [h0, zero_mul] at hdet_one
    norm_num at hdet_one
  rw [← hGdet_norm]
  have hmul_le : (‖Linv.det‖ * ‖Linvᴴ.det‖) * ‖G.det‖ ≤
      (‖Linv.det‖ * ‖Linvᴴ.det‖) * ‖(G + H).det‖ := by
    linarith
  exact le_of_mul_le_mul_left hmul_le hfac_pos

private lemma posDef_two_by_two_of_minors {x y : ℝ} {w : ℂ}
    (hx : 0 < x) (hd : Complex.normSq w < x * y) :
    (!![(x : ℂ), w; conj w, (y : ℂ)] : Matrix (Fin 2) (Fin 2) ℂ).PosDef := by
  set Q : Matrix (Fin 2) (Fin 2) ℂ := !![(x : ℂ), w; conj w, (y : ℂ)]
  have hQ_herm : Q.IsHermitian := by
    change Qᴴ = Q
    dsimp only [Q]
    ext i k
    fin_cases i <;> fin_cases k <;> first | rfl | simp [Matrix.conjTranspose_apply]
  refine Matrix.PosDef.of_dotProduct_mulVec_pos hQ_herm fun v hv ↦ ?_
  have him : (star v ⬝ᵥ (Q *ᵥ v)).im = 0 := by
    have hself := hQ_herm.star_dotProduct_mulVec_comm v v
    have := congrArg Complex.im hself
    simp only [Complex.star_def, Complex.conj_im] at this
    linarith
  rw [Complex.pos_iff]
  refine ⟨?_, him.symm⟩
  have hid : x * (star v ⬝ᵥ (Q *ᵥ v)).re =
      Complex.normSq ((x : ℂ) * v 0 + w * v 1) +
        (x * y - Complex.normSq w) * Complex.normSq (v 1) := by
    simp [Q, dotProduct, Matrix.mulVec, Fin.sum_univ_two, Complex.normSq_apply,
      Complex.mul_re, Complex.mul_im]
    ring
  have hpos : 0 < x * (star v ⬝ᵥ (Q *ᵥ v)).re := by
    rw [hid]
    by_cases hv1 : v 1 = 0
    · have hv0 : v 0 ≠ 0 := by
        intro hv0; apply hv; ext i; fin_cases i <;> assumption
      have hne : (x : ℂ) * v 0 + w * v 1 ≠ 0 := by
        rw [hv1, mul_zero, add_zero]
        exact mul_ne_zero (Complex.ofReal_ne_zero.mpr hx.ne') hv0
      have h1 : 0 < Complex.normSq ((x : ℂ) * v 0 + w * v 1) := Complex.normSq_pos.2 hne
      have h2 : 0 ≤ (x * y - Complex.normSq w) * Complex.normSq (v 1) := by
        rw [hv1, map_zero, mul_zero]
      linarith
    · have h1 : 0 ≤ Complex.normSq ((x : ℂ) * v 0 + w * v 1) := Complex.normSq_nonneg _
      have h2 : 0 < (x * y - Complex.normSq w) * Complex.normSq (v 1) :=
        mul_pos (by linarith) (Complex.normSq_pos.2 hv1)
      linarith
  exact pos_of_mul_pos_right hpos hx.le

private lemma posDef_three_by_three_of_minors {A B C X Y : ℝ} {Z : ℂ}
    (hA : 0 < A) (hAB : X ^ 2 < A * B)
    (hdet : 0 < A * B * C - A * Complex.normSq Z - B * Y ^ 2 - C * X ^ 2 + 2 * X * Y * Z.re) :
    (!![(A : ℂ), (X : ℂ), (Y : ℂ);
        (X : ℂ), (B : ℂ), Z;
        (Y : ℂ), conj Z, (C : ℂ)] : Matrix (Fin 3) (Fin 3) ℂ).PosDef := by
  set Q : Matrix (Fin 3) (Fin 3) ℂ :=
    !![(A : ℂ), (X : ℂ), (Y : ℂ); (X : ℂ), (B : ℂ), Z; (Y : ℂ), conj Z, (C : ℂ)]
  have hQ_herm : Q.IsHermitian := by
    change Qᴴ = Q
    dsimp only [Q]
    ext i k
    fin_cases i <;> fin_cases k <;> first | rfl | simp [Matrix.conjTranspose_apply]
  refine Matrix.PosDef.of_dotProduct_mulVec_pos hQ_herm fun v hv ↦ ?_
  have him : (star v ⬝ᵥ (Q *ᵥ v)).im = 0 := by
    have hself := hQ_herm.star_dotProduct_mulVec_comm v v
    have := congrArg Complex.im hself
    simp only [Complex.star_def, Complex.conj_im] at this
    linarith
  rw [Complex.pos_iff]
  refine ⟨?_, him.symm⟩
  set M2 := A * B - X ^ 2
  have hM2 : 0 < M2 := by dsimp only [M2]; linarith
  set D3 := A * B * C - A * Complex.normSq Z - B * Y ^ 2 - C * X ^ 2 + 2 * X * Y * Z.re
  have hid : A * M2 * (star v ⬝ᵥ (Q *ᵥ v)).re =
      M2 * Complex.normSq ((A : ℂ) * v 0 + (X : ℂ) * v 1 + (Y : ℂ) * v 2) +
        Complex.normSq (((M2 : ℝ) : ℂ) * v 1 + ((A : ℂ) * Z - ((X * Y : ℝ) : ℂ)) * v 2) +
        A * D3 * Complex.normSq (v 2) := by
    dsimp only [Q, M2, D3]
    simp [dotProduct, Matrix.mulVec, Fin.sum_univ_three, Complex.normSq_apply, sq]
    ring
  have hpos : 0 < A * M2 * (star v ⬝ᵥ (Q *ᵥ v)).re := by
    rw [hid]
    by_cases hv2 : v 2 = 0
    · by_cases hv1 : v 1 = 0
      · have hv0 : v 0 ≠ 0 := by
          intro hv0; apply hv; ext i; fin_cases i <;> assumption
        have hne : (A : ℂ) * v 0 + (X : ℂ) * v 1 + (Y : ℂ) * v 2 ≠ 0 := by
          rw [hv1, hv2, mul_zero, mul_zero, add_zero, add_zero]
          exact mul_ne_zero (Complex.ofReal_ne_zero.mpr hA.ne') hv0
        have h1 : 0 < M2 * Complex.normSq ((A : ℂ) * v 0 + (X : ℂ) * v 1 + (Y : ℂ) * v 2) :=
          mul_pos hM2 (Complex.normSq_pos.2 hne)
        have h2 := Complex.normSq_nonneg
          (((M2 : ℝ) : ℂ) * v 1 + ((A : ℂ) * Z - ((X * Y : ℝ) : ℂ)) * v 2)
        have h3 : 0 ≤ A * D3 * Complex.normSq (v 2) :=
          mul_nonneg (mul_pos hA hdet).le (Complex.normSq_nonneg _)
        linarith
      · have hne : ((M2 : ℝ) : ℂ) * v 1 + ((A : ℂ) * Z - ((X * Y : ℝ) : ℂ)) * v 2 ≠ 0 := by
          rw [hv2, mul_zero, add_zero]
          exact mul_ne_zero (Complex.ofReal_ne_zero.mpr hM2.ne') hv1
        have h1 : 0 < Complex.normSq
            (((M2 : ℝ) : ℂ) * v 1 + ((A : ℂ) * Z - ((X * Y : ℝ) : ℂ)) * v 2) :=
          Complex.normSq_pos.2 hne
        have h0 : 0 ≤ M2 * Complex.normSq ((A : ℂ) * v 0 + (X : ℂ) * v 1 + (Y : ℂ) * v 2) :=
          mul_nonneg hM2.le (Complex.normSq_nonneg _)
        have h3 : 0 ≤ A * D3 * Complex.normSq (v 2) :=
          mul_nonneg (mul_pos hA hdet).le (Complex.normSq_nonneg _)
        linarith
    · have h3 : 0 < A * D3 * Complex.normSq (v 2) :=
        mul_pos (mul_pos hA hdet) (Complex.normSq_pos.2 hv2)
      have h0 : 0 ≤ M2 * Complex.normSq ((A : ℂ) * v 0 + (X : ℂ) * v 1 + (Y : ℂ) * v 2) :=
        mul_nonneg hM2.le (Complex.normSq_nonneg _)
      have h1 := Complex.normSq_nonneg
        (((M2 : ℝ) : ℂ) * v 1 + ((A : ℂ) * Z - ((X * Y : ℝ) : ℂ)) * v 2)
      linarith
  exact pos_of_mul_pos_right hpos (mul_pos hA hM2).le

private lemma rect_schur_block {n m : Type*} [Fintype n] [DecidableEq n] [Fintype m] [DecidableEq m]
    (A : Matrix n m ℂ) {j : ℝ} (hj0 : 0 < j) (hj1 : j < 1)
    (hPop : (1 - (1 - ((2 * j : ℝ) : ℂ) • Matrix.fromBlocks (1 : Matrix n n ℂ) A Aᵀ 1)ᴴ *
      (1 - ((2 * j : ℝ) : ℂ) • Matrix.fromBlocks (1 : Matrix n n ℂ) A Aᵀ 1)).PosDef) :
    let B00 : Matrix n n ℂ := (1 - A * Aᵀ)⁻¹
    let D00 : Matrix m m ℂ := (1 - Aᵀ * A)⁻¹
    let C0 : Matrix n m ℂ := B00 * A
    let ZR : Matrix n n ℝ := reMat B00 - j • 1
    let WR : Matrix m m ℝ := reMat D00 - j • 1
    let CrR : Matrix n m ℝ := reMat C0
    let CiR : Matrix n m ℝ := imMat C0
    let S : Matrix (n ⊕ m) (n ⊕ m) ℂ := Matrix.fromBlocks 0 A Aᵀ 0
    let G : Matrix (n ⊕ m) (n ⊕ m) ℂ := ((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (S * Sᴴ)
    (1 - Aᵀ * A).det ≠ 0 ∧
      (1 - A * Aᵀ).det = (1 - Aᵀ * A).det ∧
      (ofRealMat ZR).PosDef ∧
      (ofRealMat (WR - CrRᵀ * ZR⁻¹ * CrR)).PosDef ∧
      G.det.re ≤ ‖(1 - Aᵀ * A).det‖ ^ 2 * ZR.det * (WR + CiRᵀ * ZR⁻¹ * CiR).det := by
  set Sig : Matrix (n ⊕ m) (n ⊕ m) ℂ := Matrix.fromBlocks 1 A Aᵀ 1
  set S : Matrix (n ⊕ m) (n ⊕ m) ℂ := Matrix.fromBlocks 0 A Aᵀ 0
  have hSig_eq : Sig = 1 + S := by
    rw [← Matrix.fromBlocks_one, Matrix.fromBlocks_add]
    simp [Sig]
  -- 1. Invertibility of `Sig`, `1 - Aᵀ * A`, and `1 - A * Aᵀ`
  have hSig_inj : Function.Injective Sig.mulVec := by
    intro u v huv
    by_contra hne
    have hw : u - v ≠ 0 := sub_ne_zero.2 hne
    have hSigw : Sig *ᵥ (u - v) = 0 := by rw [Matrix.mulVec_sub, huv, sub_self]
    set M := (1 : Matrix (n ⊕ m) (n ⊕ m) ℂ) - ((2 * j : ℝ) : ℂ) • Sig
    have hMw : M *ᵥ (u - v) = u - v := by
      simp [M, Matrix.sub_mulVec, Matrix.smul_mulVec, hSigw]
    have hpos := hPop.dotProduct_mulVec_pos hw
    have hzero : star (u - v) ⬝ᵥ ((1 - Mᴴ * M) *ᵥ (u - v)) = 0 := by
      rw [Matrix.sub_mulVec, Matrix.one_mulVec, dotProduct_sub, ← Matrix.mulVec_mulVec,
        Matrix.dotProduct_mulVec, Matrix.vecMul_conjTranspose, star_star, hMw, sub_self]
    rw [hzero] at hpos
    exact lt_irrefl _ hpos
  have hSig_unit : IsUnit Sig := Matrix.mulVec_injective_iff_isUnit.mp hSig_inj
  have hSig_det_unit : IsUnit Sig.det := (Matrix.isUnit_iff_isUnit_det Sig).mp hSig_unit
  have hdet1 : Sig.det = (1 - Aᵀ * A).det := by
    have := Matrix.det_fromBlocks_one₁₁ A Aᵀ (1 : Matrix m m ℂ)
    simpa only [Sig, Matrix.mul_one] using this
  have hdet2 : Sig.det = (1 - A * Aᵀ).det := by
    have := Matrix.det_fromBlocks_one₂₂ (1 : Matrix n n ℂ) A Aᵀ
    simpa only [Sig, Matrix.mul_one] using this
  have hdet_ne : (1 - Aᵀ * A).det ≠ 0 := by
    rw [← hdet1]; exact hSig_det_unit.ne_zero
  have hdet_ne2 : (1 - A * Aᵀ).det ≠ 0 := by
    rw [← hdet2]; exact hSig_det_unit.ne_zero
  set B00 : Matrix n n ℂ := (1 - A * Aᵀ)⁻¹
  set D00 : Matrix m m ℂ := (1 - Aᵀ * A)⁻¹
  set C0 : Matrix n m ℂ := B00 * A
  have hB00_mul : (1 - A * Aᵀ) * B00 = 1 :=
    Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr hdet_ne2)
  have hmul_B00 : B00 * (1 - A * Aᵀ) = 1 :=
    Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hdet_ne2)
  have hD00_mul : (1 - Aᵀ * A) * D00 = 1 :=
    Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr hdet_ne)
  have hB00_symm : B00ᵀ = B00 := by
    dsimp only [B00]
    rw [Matrix.transpose_nonsing_inv, Matrix.transpose_sub, Matrix.transpose_one,
      Matrix.transpose_mul, Matrix.transpose_transpose]
  have hD00_symm : D00ᵀ = D00 := by
    dsimp only [D00]
    rw [Matrix.transpose_nonsing_inv, Matrix.transpose_sub, Matrix.transpose_one,
      Matrix.transpose_mul, Matrix.transpose_transpose]
  have hBA_AD : B00 * A = A * D00 := by
    have hcomm : (1 - A * Aᵀ) * A = A * (1 - Aᵀ * A) := by
      simp [Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_assoc]
    calc B00 * A = B00 * A * ((1 - Aᵀ * A) * D00) := by rw [hD00_mul, Matrix.mul_one]
      _ = B00 * (A * (1 - Aᵀ * A)) * D00 := by simp only [Matrix.mul_assoc]
      _ = B00 * ((1 - A * Aᵀ) * A) * D00 := by rw [← hcomm]
      _ = (B00 * (1 - A * Aᵀ)) * A * D00 := by simp only [Matrix.mul_assoc]
      _ = A * D00 := by rw [hmul_B00, Matrix.one_mul]
  set SigInv : Matrix (n ⊕ m) (n ⊕ m) ℂ := Matrix.fromBlocks B00 (-C0) (-C0ᵀ) D00
  have hC0t : C0ᵀ = Aᵀ * B00 := by
    dsimp only [C0]; rw [Matrix.transpose_mul, hB00_symm]
  have hSig_mul_inv : Sig * SigInv = 1 := by
    dsimp only [Sig, SigInv]
    rw [Matrix.fromBlocks_multiply]
    have h11 : (1 : Matrix n n ℂ) * B00 + A * (-C0ᵀ) = 1 := by
      rw [Matrix.one_mul, Matrix.mul_neg, hC0t, ← Matrix.mul_assoc]
      calc B00 + -(A * Aᵀ * B00) = (1 - A * Aᵀ) * B00 := by
            rw [Matrix.sub_mul, Matrix.one_mul, sub_eq_add_neg]
        _ = 1 := hB00_mul
    have h12 : (1 : Matrix n n ℂ) * (-C0) + A * D00 = 0 := by
      rw [Matrix.one_mul, show C0 = B00 * A from rfl, hBA_AD, neg_add_cancel]
    have h21 : Aᵀ * B00 + (1 : Matrix m m ℂ) * (-C0ᵀ) = 0 := by
      rw [Matrix.one_mul, hC0t, add_neg_cancel]
    have h22 : Aᵀ * (-C0) + (1 : Matrix m m ℂ) * D00 = 1 := by
      rw [Matrix.one_mul, Matrix.mul_neg, show C0 = B00 * A from rfl, hBA_AD, ← Matrix.mul_assoc]
      calc -(Aᵀ * A * D00) + D00 = (1 - Aᵀ * A) * D00 := by
            rw [Matrix.sub_mul, Matrix.one_mul, sub_eq_add_neg, add_comm]
        _ = 1 := hD00_mul
    rw [h11, h12, h21, h22, Matrix.fromBlocks_one]
  have hinv_mul_Sig : SigInv * Sig = 1 := by
    have hSigInv_eq : Sig⁻¹ = SigInv := by
      calc Sig⁻¹ = Sig⁻¹ * (Sig * SigInv) := by rw [hSig_mul_inv, Matrix.mul_one]
        _ = (Sig⁻¹ * Sig) * SigInv := by rw [← Matrix.mul_assoc]
        _ = SigInv := by rw [Matrix.nonsing_inv_mul _ hSig_det_unit, Matrix.one_mul]
    rw [← hSigInv_eq]
    exact Matrix.nonsing_inv_mul _ hSig_det_unit
  have hSigInv_unit : IsUnit SigInv := IsUnit.of_mul_eq_one Sig hinv_mul_Sig
  -- 2. Positivity of `ZR` and `TR = WR - CrRᵀ * ZR⁻¹ * CrR`
  set ZR : Matrix n n ℝ := reMat B00 - j • 1
  set WR : Matrix m m ℝ := reMat D00 - j • 1
  set CrR : Matrix n m ℝ := reMat C0
  set CiR : Matrix n m ℝ := imMat C0
  set Hreal : Matrix (n ⊕ m) (n ⊕ m) ℂ :=
    Matrix.fromBlocks (ofRealMat ZR) (-ofRealMat CrR) (-(ofRealMat CrR)ᴴ) (ofRealMat WR)
  have hcong :
      SigInvᴴ * (1 - (1 - ((2 * j : ℝ) : ℂ) • Sig)ᴴ * (1 - ((2 * j : ℝ) : ℂ) • Sig)) * SigInv =
        (4 * j : ℝ) • Hreal := by
    have h1 : SigInvᴴ * Sigᴴ = 1 := by
      rw [← Matrix.conjTranspose_mul, hSig_mul_inv, Matrix.conjTranspose_one]
    have hexp :
        SigInvᴴ * (1 - (1 - ((2 * j : ℝ) : ℂ) • Sig)ᴴ * (1 - ((2 * j : ℝ) : ℂ) • Sig)) * SigInv =
          ((2 * j : ℝ) : ℂ) • (SigInv + SigInvᴴ - ((2 * j : ℝ) : ℂ) • 1) := by
      have hM : (1 - ((2 * j : ℝ) : ℂ) • Sig)ᴴ = 1 - ((2 * j : ℝ) : ℂ) • Sigᴴ := by
        rw [Matrix.conjTranspose_sub, Matrix.conjTranspose_one, Matrix.conjTranspose_smul,
          Complex.star_def, Complex.conj_ofReal]
      rw [hM]
      simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_one, Matrix.one_mul,
        smul_mul_assoc, mul_smul_comm]
      have ha : SigInvᴴ * Sigᴴ * SigInv = SigInv := by rw [h1, Matrix.one_mul]
      have hb : SigInvᴴ * Sig * SigInv = SigInvᴴ := by
        rw [Matrix.mul_assoc, hSig_mul_inv, Matrix.mul_one]
      have hc : SigInvᴴ * (Sigᴴ * Sig) * SigInv = 1 := by
        calc SigInvᴴ * (Sigᴴ * Sig) * SigInv
            = (SigInvᴴ * Sigᴴ) * (Sig * SigInv) := by simp only [Matrix.mul_assoc]
          _ = 1 := by rw [h1, hSig_mul_inv, Matrix.one_mul]
      rw [ha, hb, hc]
      ext idx1 idx2
      simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
      push_cast; ring
    rw [hexp, ← Matrix.fromBlocks_one]
    ext (i | i) (k | k)
    · have hb : B00ᴴ i k = conj (B00 i k) := by
        change conj (B00ᵀ i k) = conj (B00 i k); rw [hB00_symm]
      simp only [SigInv, Hreal, ZR, reMat, ofRealMat, Matrix.fromBlocks_apply₁₁,
        Matrix.fromBlocks_conjTranspose, Matrix.sub_apply, Matrix.add_apply,
        Matrix.smul_apply, Matrix.one_apply, Complex.real_smul, smul_eq_mul, hb]
      apply Complex.ext <;> (by_cases hik : i = k <;> simp [hik] <;> ring)
    · simp only [SigInv, Hreal, CrR, reMat, ofRealMat, Matrix.fromBlocks_apply₁₂,
        Matrix.fromBlocks_conjTranspose, Matrix.sub_apply, Matrix.add_apply, Matrix.neg_apply,
        Matrix.smul_apply, Matrix.zero_apply, Matrix.conjTranspose_apply, Matrix.transpose_apply,
        Complex.real_smul, smul_eq_mul, mul_zero, sub_zero]
      apply Complex.ext <;> simp; ring
    · simp only [SigInv, Hreal, CrR, reMat, ofRealMat, Matrix.fromBlocks_apply₂₁,
        Matrix.fromBlocks_conjTranspose, Matrix.sub_apply, Matrix.add_apply, Matrix.neg_apply,
        Matrix.smul_apply, Matrix.zero_apply, Matrix.conjTranspose_apply, Matrix.transpose_apply,
        Complex.real_smul, smul_eq_mul, mul_zero, sub_zero]
      apply Complex.ext <;> simp; ring
    · have hd : D00ᴴ i k = conj (D00 i k) := by
        change conj (D00ᵀ i k) = conj (D00 i k); rw [hD00_symm]
      simp only [SigInv, Hreal, WR, reMat, ofRealMat, Matrix.fromBlocks_apply₂₂,
        Matrix.fromBlocks_conjTranspose, Matrix.sub_apply, Matrix.add_apply,
        Matrix.smul_apply, Matrix.one_apply, Complex.real_smul, smul_eq_mul, hd]
      apply Complex.ext <;> (by_cases hik : i = k <;> simp [hik] <;> ring)
  have hHreal_4j : ((4 * j : ℝ) • Hreal).PosDef := by
    rw [← hcong]
    exact (Matrix.IsUnit.posDef_star_left_conjugate_iff hSigInv_unit).mpr hPop
  have hHreal_pd : Hreal.PosDef := by
    have hsm := hHreal_4j.smul (a := (4 * j)⁻¹) (by positivity)
    rwa [smul_smul, inv_mul_cancel₀ (by positivity), one_smul] at hsm
  have hsub_Z : Hreal.submatrix Sum.inl Sum.inl = ofRealMat ZR := by ext i k; rfl
  have hZ_pd : (ofRealMat ZR).PosDef := by
    rw [← hsub_Z]; exact hHreal_pd.submatrix Sum.inl_injective
  have hZC_unit : IsUnit (ofRealMat ZR) := hZ_pd.isUnit
  have : Invertible (ofRealMat ZR) := hZC_unit.invertible
  have hT_psd_C :
      (ofRealMat WR - (-ofRealMat CrR)ᴴ * (ofRealMat ZR)⁻¹ * (-ofRealMat CrR)).PosSemidef := by
    have hfb : (Matrix.fromBlocks (ofRealMat ZR) (-ofRealMat CrR) (-ofRealMat CrR)ᴴ
        (ofRealMat WR)).PosSemidef := by
      simpa [Hreal, Matrix.conjTranspose_neg] using hHreal_pd.posSemidef
    exact (Matrix.PosDef.fromBlocks₁₁ (-ofRealMat CrR) (ofRealMat WR) hZ_pd).mp hfb
  have hT_eq_C :
      ofRealMat WR - (-ofRealMat CrR)ᴴ * (ofRealMat ZR)⁻¹ * (-ofRealMat CrR) =
        ofRealMat (WR - CrRᵀ * ZR⁻¹ * CrR) := by
    rw [Matrix.conjTranspose_neg, ofRealMat_conjTranspose, Matrix.neg_mul, Matrix.neg_mul,
      Matrix.mul_neg, neg_neg, ← ofRealMat_inv, ← ofRealMat_mul, ← ofRealMat_mul, ← ofRealMat_sub]
  rw [hT_eq_C] at hT_psd_C
  have hHreal_det_ne : Hreal.det ≠ 0 :=
    ((Matrix.isUnit_iff_isUnit_det Hreal).mp hHreal_pd.isUnit).ne_zero
  have hHreal_det_eq :
      Hreal.det = (ofRealMat ZR).det * (ofRealMat (WR - CrRᵀ * ZR⁻¹ * CrR)).det := by
    have hd1 := Matrix.det_fromBlocks₁₁ (ofRealMat ZR) (-ofRealMat CrR) (-(ofRealMat CrR)ᴴ)
      (ofRealMat WR)
    rw [Matrix.invOf_eq_nonsing_inv] at hd1
    have hneg_ct : -(ofRealMat CrR)ᴴ = (-ofRealMat CrR)ᴴ := (Matrix.conjTranspose_neg _).symm
    change Hreal.det = _ at hd1
    rw [hd1, hneg_ct, hT_eq_C]
  have hT_det_ne : (ofRealMat (WR - CrRᵀ * ZR⁻¹ * CrR)).det ≠ 0 := by
    intro h0; rw [h0, mul_zero] at hHreal_det_eq; exact hHreal_det_ne hHreal_det_eq
  have hT_pd : (ofRealMat (WR - CrRᵀ * ZR⁻¹ * CrR)).PosDef :=
    hT_psd_C.posDef_iff_det_ne_zero.mpr hT_det_ne
  -- 3. Block-matrix identity `Sig * K * (J * conj(Sig) * J) = G + (1/2 - j) (S - Sᴴ)`
  set J : Matrix (n ⊕ m) (n ⊕ m) ℂ := Matrix.fromBlocks 1 0 0 (-1)
  have hJ_mul : J * J = 1 := by
    dsimp only [J]
    rw [Matrix.fromBlocks_multiply]
    simp
  have hSig_symm : Sigᵀ = Sig := by
    dsimp only [Sig]; rw [Matrix.fromBlocks_transpose, Matrix.transpose_one, Matrix.transpose_one,
      Matrix.transpose_transpose]
  have hSigInv_symm : SigInvᵀ = SigInv := by
    dsimp only [SigInv]; rw [Matrix.fromBlocks_transpose, hB00_symm, hD00_symm,
      Matrix.transpose_neg, Matrix.transpose_neg, Matrix.transpose_transpose]
  -- Since `Sig` and `SigInv` are complex symmetric, entrywise conjugation is `ᴴ`!
  set SigBar : Matrix (n ⊕ m) (n ⊕ m) ℂ := Sigᴴ
  set SigInvBar : Matrix (n ⊕ m) (n ⊕ m) ℂ := SigInvᴴ
  have hbar_mul : SigInvBar * SigBar = 1 := by
    dsimp only [SigBar, SigInvBar]
    rw [← Matrix.conjTranspose_mul, hSig_mul_inv, Matrix.conjTranspose_one]
  have hJ_SigBar_J : J * SigBar * J = 1 - Sᴴ := by
    dsimp only [J, SigBar, Sig, S]
    rw [Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_conjTranspose,
      Matrix.conjTranspose_one, Matrix.conjTranspose_one, Matrix.conjTranspose_zero,
      Matrix.fromBlocks_multiply, Matrix.fromBlocks_multiply, ← Matrix.fromBlocks_one]
    ext (i | i) (k | k)
    · by_cases hik : i = k <;> simp [hik]
    · simp
    · simp
    · by_cases hik : i = k <;> simp [hik]
  set K : Matrix (n ⊕ m) (n ⊕ m) ℂ :=
    ((1 / 2 : ℝ) : ℂ) • (SigInv + J * SigInvBar * J) - (j : ℂ) • 1
  have hK_blocks :
      K = Matrix.fromBlocks (ofRealMat ZR) ((-Complex.I) • ofRealMat CiR)
        ((-Complex.I) • ofRealMat CiRᵀ) (ofRealMat WR) := by
    have hJSJ : J * SigInvBar * J =
        Matrix.fromBlocks B00ᴴ (C0ᵀᴴ) (C0ᴴ) D00ᴴ := by
      dsimp only [J, SigInvBar, SigInv]
      rw [Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_multiply, Matrix.fromBlocks_multiply]
      simp
    dsimp only [K]
    rw [hJSJ, ← Matrix.fromBlocks_one]
    ext (i | i) (k | k)
    · have hb : B00ᴴ i k = conj (B00 i k) := by
        change conj (B00ᵀ i k) = conj (B00 i k); rw [hB00_symm]
      simp only [SigInv, ZR, reMat, ofRealMat, Matrix.fromBlocks_apply₁₁, Matrix.sub_apply,
        Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, hb]
      apply Complex.ext <;> (by_cases hik : i = k <;> simp [hik] <;> ring)
    · simp only [SigInv, CiR, imMat, ofRealMat, Matrix.fromBlocks_apply₁₂, Matrix.sub_apply,
        Matrix.add_apply, Matrix.neg_apply, Matrix.smul_apply, Matrix.zero_apply,
        Matrix.conjTranspose_apply, Matrix.transpose_apply, smul_eq_mul, mul_zero, sub_zero]
      apply Complex.ext <;> simp; ring
    · simp only [SigInv, CiR, imMat, ofRealMat, Matrix.fromBlocks_apply₂₁, Matrix.sub_apply,
        Matrix.add_apply, Matrix.neg_apply, Matrix.smul_apply, Matrix.zero_apply,
        Matrix.conjTranspose_apply, Matrix.transpose_apply, smul_eq_mul, mul_zero, sub_zero]
      apply Complex.ext <;> simp; ring
    · have hd : D00ᴴ i k = conj (D00 i k) := by
        change conj (D00ᵀ i k) = conj (D00 i k); rw [hD00_symm]
      simp only [SigInv, WR, reMat, ofRealMat, Matrix.fromBlocks_apply₂₂, Matrix.sub_apply,
        Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply, smul_eq_mul, hd]
      apply Complex.ext <;> (by_cases hik : i = k <;> simp [hik] <;> ring)
  have hK_det : K.det = ((ZR.det * (WR + CiRᵀ * ZR⁻¹ * CiR).det : ℝ) : ℂ) := by
    rw [hK_blocks, Matrix.det_fromBlocks₁₁, Matrix.invOf_eq_nonsing_inv]
    have hschur :
        ofRealMat WR - ((-Complex.I) • ofRealMat CiRᵀ) * (ofRealMat ZR)⁻¹ *
            ((-Complex.I) • ofRealMat CiR) =
          ofRealMat (WR + CiRᵀ * ZR⁻¹ * CiR) := by
      rw [← ofRealMat_inv]
      ext i k
      simp only [ofRealMat, Matrix.sub_apply, Matrix.add_apply, Matrix.mul_apply,
        Matrix.smul_apply, Matrix.transpose_apply, smul_eq_mul, Finset.sum_mul]
      have hsum : (∑ s, ∑ r, -Complex.I * (CiR r i : ℂ) * (ZR⁻¹ r s : ℂ) *
            (-Complex.I * (CiR s k : ℂ))) =
          -(∑ s, ∑ r, (CiR r i : ℂ) * (ZR⁻¹ r s : ℂ) * (CiR s k : ℂ)) := by
        rw [← Finset.sum_neg_distrib]
        refine Finset.sum_congr rfl fun s _ ↦ ?_
        rw [← Finset.sum_neg_distrib]
        refine Finset.sum_congr rfl fun r _ ↦ ?_
        have hI2 : (-Complex.I) * (-Complex.I) = -1 := by simp
        calc -Complex.I * (CiR r i : ℂ) * (ZR⁻¹ r s : ℂ) * (-Complex.I * (CiR s k : ℂ))
            = ((-Complex.I) * (-Complex.I)) * ((CiR r i : ℂ) * (ZR⁻¹ r s : ℂ) * (CiR s k : ℂ)) := by
              ring
          _ = -((CiR r i : ℂ) * (ZR⁻¹ r s : ℂ) * (CiR s k : ℂ)) := by rw [hI2]; ring
      rw [hsum, sub_neg_eq_add]
      push_cast; rfl
    rw [hschur, ofRealMat_det, ofRealMat_det]
    push_cast; rfl
  have hZR_det_pos : 0 < ZR.det := by
    have hpos := hZ_pd.isHermitian.det_eq_prod_eigenvalues
    have hre : (ofRealMat ZR).det.re = ZR.det := by rw [ofRealMat_det, Complex.ofReal_re]
    rw [← hre, hpos]
    change 0 < (∏ i : n, ((hZ_pd.isHermitian.eigenvalues i : ℝ) : ℂ)).re
    rw [← Complex.ofReal_prod, Complex.ofReal_re]
    exact Finset.prod_pos fun i _ ↦ hZ_pd.eigenvalues_pos i
  have hWKi_pd : (ofRealMat (WR + CiRᵀ * ZR⁻¹ * CiR)).PosDef := by
    have hsub_W : Hreal.submatrix Sum.inr Sum.inr = ofRealMat WR := by ext i k; rfl
    have hW_pd : (ofRealMat WR).PosDef := by
      rw [← hsub_W]; exact hHreal_pd.submatrix Sum.inr_injective
    have hKi_psd : (ofRealMat (CiRᵀ * ZR⁻¹ * CiR)).PosSemidef := by
      rw [ofRealMat_mul, ofRealMat_mul, ofRealMat_inv, ← ofRealMat_conjTranspose]
      exact (Matrix.PosDef.inv hZ_pd).posSemidef.conjTranspose_mul_mul_same (ofRealMat CiR)
    rw [ofRealMat_add]
    exact hW_pd.add_posSemidef hKi_psd
  have hWKi_det_pos : 0 < (WR + CiRᵀ * ZR⁻¹ * CiR).det := by
    have hpos := hWKi_pd.isHermitian.det_eq_prod_eigenvalues
    have hre : (ofRealMat (WR + CiRᵀ * ZR⁻¹ * CiR)).det.re = (WR + CiRᵀ * ZR⁻¹ * CiR).det := by
      rw [ofRealMat_det, Complex.ofReal_re]
    rw [← hre, hpos]
    change 0 < (∏ i : m, ((hWKi_pd.isHermitian.eigenvalues i : ℝ) : ℂ)).re
    rw [← Complex.ofReal_prod, Complex.ofReal_re]
    exact Finset.prod_pos fun i _ ↦ hWKi_pd.eigenvalues_pos i
  set G : Matrix (n ⊕ m) (n ⊕ m) ℂ := ((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (S * Sᴴ)
  set Hskew : Matrix (n ⊕ m) (n ⊕ m) ℂ := ((1 / 2 - j : ℝ) : ℂ) • (S - Sᴴ)
  have hG_pd : G.PosDef := by
    have h1 : (((1 - j : ℝ) : ℂ) • (1 : Matrix (n ⊕ m) (n ⊕ m) ℂ)).PosDef := by
      have : ((1 - j : ℝ) • (1 : Matrix (n ⊕ m) (n ⊕ m) ℂ)).PosDef :=
        Matrix.PosDef.one.smul (by linarith)
      convert this using 1
    have h2 : ((j : ℂ) • (S * Sᴴ)).PosSemidef := by
      have : (j • (S * Sᴴ)).PosSemidef :=
        (Matrix.posSemidef_self_mul_conjTranspose S).smul hj0.le
      convert this using 1
    exact h1.add_posSemidef h2
  have hHskew : Hskewᴴ = -Hskew := by
    dsimp only [Hskew]
    rw [Matrix.conjTranspose_smul, Complex.star_def, Complex.conj_ofReal,
      Matrix.conjTranspose_sub, Matrix.conjTranspose_conjTranspose, ← smul_neg, neg_sub]
  have hprod_eq : Sig * K * (J * SigBar * J) = G + Hskew := by
    have hJinv : (J * SigInvBar * J) * (J * SigBar * J) = 1 := by
      calc (J * SigInvBar * J) * (J * SigBar * J)
          = J * (SigInvBar * (J * J) * SigBar) * J := by simp only [Matrix.mul_assoc]
        _ = J * (SigInvBar * SigBar) * J := by rw [hJ_mul, Matrix.mul_one]
        _ = 1 := by rw [hbar_mul, Matrix.mul_one, hJ_mul]
    dsimp only [K]
    rw [Matrix.mul_sub, Matrix.sub_mul, mul_smul_comm, smul_mul_assoc,
      Matrix.mul_add, Matrix.add_mul]
    have ht1 : (Sig * SigInv) * (J * SigBar * J) = 1 - Sᴴ := by
      rw [hSig_mul_inv, Matrix.one_mul, hJ_SigBar_J]
    have ht2 : Sig * (J * SigInvBar * J) * (J * SigBar * J) = 1 + S := by
      rw [Matrix.mul_assoc, hJinv, Matrix.mul_one, hSig_eq]
    have ht3 : (Sig * ((j : ℂ) • 1)) * (J * SigBar * J) =
        (j : ℂ) • ((1 + S) * (1 - Sᴴ)) := by
      rw [mul_smul_comm, Matrix.mul_one, smul_mul_assoc, hSig_eq, hJ_SigBar_J]
    rw [ht1, ht2, ht3]
    simp only [G, Hskew, Matrix.add_mul, Matrix.mul_sub, Matrix.one_mul, Matrix.mul_one]
    ext idx1 idx2
    simp only [Matrix.sub_apply, Matrix.add_apply, Matrix.smul_apply, smul_eq_mul]
    push_cast; ring
  have hdet_JSigBarJ : (J * SigBar * J).det = conj Sig.det := by
    rw [Matrix.det_mul, Matrix.det_mul]
    have hJ2 : J.det * J.det = 1 := by rw [← Matrix.det_mul, hJ_mul, Matrix.det_one]
    have hbar_det : SigBar.det = conj Sig.det := Matrix.det_conjTranspose Sig
    calc J.det * SigBar.det * J.det = (J.det * J.det) * SigBar.det := by ring
      _ = conj Sig.det := by rw [hJ2, one_mul, hbar_det]
  have hnorm_prod :
      ‖(Sig * K * (J * SigBar * J)).det‖ =
        ‖(1 - Aᵀ * A).det‖ ^ 2 * ZR.det * (WR + CiRᵀ * ZR⁻¹ * CiR).det := by
    rw [Matrix.det_mul, Matrix.det_mul, hdet_JSigBarJ, hK_det, hdet1, norm_mul, norm_mul,
      Complex.norm_conj, Complex.norm_of_nonneg (mul_nonneg hZR_det_pos.le hWKi_det_pos.le)]
    ring
  have hle := (det_posDef_le_norm_det_add_skew hG_pd hHskew).2
  rw [← hprod_eq, hnorm_prod] at hle
  exact ⟨hdet_ne, hdet2.symm.trans hdet1, hZ_pd, hT_pd, hle⟩

end PrivateMatrix

/-! ### 2. Two-by-two weighted-`L²` Gaussian Schur inequality (`k = 3`) -/

/-- Strict `2 × 2` symmetric contraction test (`‖S‖_op < 1`), matching `contractive` in
`contours.py`. -/
def Contractive2 (S : Sym2C) : Prop :=
  0 < 1 - ‖S.a‖ ^ 2 - ‖S.b‖ ^ 2 ∧
    ‖conj S.a * S.b + conj S.b * S.c‖ ^ 2 <
      (1 - ‖S.a‖ ^ 2 - ‖S.b‖ ^ 2) * (1 - ‖S.c‖ ^ 2 - ‖S.b‖ ^ 2)

/-- Two-coordinate weighted-`L²` admissibility `‖(1 - α) I₂ ± α R‖_op < 1` at rate `α = 2 j`. -/
def Admissible22 (α : ℝ) (R : Sym2C) : Prop :=
  Contractive2 ⟨((1 - α : ℝ) : ℂ) + (α : ℂ) * R.a, (α : ℂ) * R.b,
      ((1 - α : ℝ) : ℂ) + (α : ℂ) * R.c⟩ ∧
    Contractive2 ⟨((1 - α : ℝ) : ℂ) - (α : ℂ) * R.a, -((α : ℂ) * R.b),
      ((1 - α : ℝ) : ℂ) - (α : ℂ) * R.c⟩

/-- Single-block `2 × 2` determinant
`(1 - j)² + (1 - j) j (|a|² + 2|b|² + |c|²) + j² |ac - b²|²`. -/
def detG22 (j : ℝ) (R : Sym2C) : ℝ :=
  (1 - j) ^ 2 + (1 - j) * j * (‖R.a‖ ^ 2 + 2 * ‖R.b‖ ^ 2 + ‖R.c‖ ^ 2) +
    j ^ 2 * ‖R.a * R.c - R.b ^ 2‖ ^ 2

/-- Two-by-two weighted-`L²` determinant cost `1 / (α² * detG22 (α / 2) R)`. -/
def detCost22 (α : ℝ) (R : Sym2C) : ℝ :=
  1 / (α ^ 2 * detG22 (α / 2) R)

lemma Sym2R.det_add_gt_of_PD {P Q : Sym2R} (hP : P.PD) (hQ : Q.PD) :
    P.det + Q.det < (Sym2R.add P Q).det := by
  obtain ⟨hPa, hPd⟩ := hP
  obtain ⟨hQa, hQd⟩ := hQ
  simp only [Sym2R.add, Sym2R.det] at hPd hQd ⊢
  have hPc : 0 < P.c := by nlinarith [sq_nonneg P.b]
  have hQc : 0 < Q.c := by nlinarith [sq_nonneg Q.b]
  have hcross_sq : (2 * (P.b * Q.b)) ^ 2 < (P.a * Q.c + P.c * Q.a) ^ 2 := by
    have hP_lt : P.b ^ 2 < P.a * P.c := by linarith
    have hQ_lt : Q.b ^ 2 < Q.a * Q.c := by linarith
    have hprod : P.b ^ 2 * Q.b ^ 2 < (P.a * P.c) * (Q.a * Q.c) :=
      mul_lt_mul'' hP_lt hQ_lt (sq_nonneg _) (sq_nonneg _)
    nlinarith [sq_nonneg (P.a * Q.c - P.c * Q.a)]
  have hsum_pos : 0 < P.a * Q.c + P.c * Q.a := by positivity
  have hcross : 2 * (P.b * Q.b) < P.a * Q.c + P.c * Q.a := by
    nlinarith [abs_lt_of_sq_lt_sq' hcross_sq hsum_pos.le]
  linarith

private def sym2CMat (S : Sym2C) : Matrix (Fin 2) (Fin 2) ℂ :=
  !![S.a, S.b; S.b, S.c]

private def sym2RMat (S : Sym2R) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![S.a, S.b; S.b, S.c]

private lemma PD_of_sym2RMat_posDef {S : Sym2R} (h : (ofRealMat (sym2RMat S)).PosDef) : S.PD := by
  have ha_c : (0 : ℂ) < (ofRealMat (sym2RMat S)) 0 0 := h.diag_pos (i := 0)
  have ha : 0 < S.a := by
    have := (Complex.pos_iff.mp ha_c).1
    simpa [sym2RMat, ofRealMat] using this
  have hdet_eq : (ofRealMat (sym2RMat S)).det = ((S.det : ℝ) : ℂ) := by
    rw [ofRealMat_det, sym2RMat, Matrix.det_fin_two]
    simp [Sym2R.det, sq]
  have hdet_re : 0 < (ofRealMat (sym2RMat S)).det.re := by
    rw [h.isHermitian.det_eq_prod_eigenvalues]
    change 0 < (∏ i : Fin 2, ((h.isHermitian.eigenvalues i : ℝ) : ℂ)).re
    rw [← Complex.ofReal_prod, Complex.ofReal_re]
    exact Finset.prod_pos fun i _ ↦ h.eigenvalues_pos i
  rw [hdet_eq, Complex.ofReal_re] at hdet_re
  exact ⟨ha, hdet_re⟩

private lemma sym2RMat_inv {Z0 : Sym2R} (hdet : Z0.det ≠ 0) :
    (sym2RMat Z0)⁻¹ = sym2RMat (Sym2R.smul Z0.det⁻¹ Z0.adj) := by
  have hmul : sym2RMat Z0 * sym2RMat (Sym2R.smul Z0.det⁻¹ Z0.adj) = 1 := by
    ext i k
    fin_cases i <;> fin_cases k
    · simp only [sym2RMat, Sym2R.smul, Sym2R.adj, Matrix.mul_apply, Fin.sum_univ_two,
        Matrix.one_apply, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one, Fin.isValue, Fin.zero_eta, ↓reduceIte]
      field_simp [hdet]; simp only [Sym2R.det]; ring
    · simp only [sym2RMat, Sym2R.smul, Sym2R.adj, Matrix.mul_apply, Fin.sum_univ_two,
        Matrix.one_apply, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one, Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
      field_simp [hdet]; ring
    · simp only [sym2RMat, Sym2R.smul, Sym2R.adj, Matrix.mul_apply, Fin.sum_univ_two,
        Matrix.one_apply, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one, Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
      field_simp [hdet]; ring
    · simp only [sym2RMat, Sym2R.smul, Sym2R.adj, Matrix.mul_apply, Fin.sum_univ_two,
        Matrix.one_apply, Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
        Matrix.cons_val_fin_one, Fin.isValue, Fin.mk_one, ↓reduceIte]
      field_simp [hdet]; simp only [Sym2R.det]; ring
  have hdet_eq : (sym2RMat Z0).det = Z0.det := by
    rw [sym2RMat, Matrix.det_fin_two]; simp [Sym2R.det, sq]
  calc (sym2RMat Z0)⁻¹
      = (sym2RMat Z0)⁻¹ * (sym2RMat Z0 * sym2RMat (Sym2R.smul Z0.det⁻¹ Z0.adj)) := by
          rw [hmul, Matrix.mul_one]
    _ = ((sym2RMat Z0)⁻¹ * sym2RMat Z0) * sym2RMat (Sym2R.smul Z0.det⁻¹ Z0.adj) := by
          rw [← Matrix.mul_assoc]
    _ = sym2RMat (Sym2R.smul Z0.det⁻¹ Z0.adj) := by
          rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr (hdet_eq ▸ hdet)), Matrix.one_mul]

private lemma sym2RMat_sand (M N : Sym2R) :
    (sym2RMat M)ᵀ * sym2RMat N * sym2RMat M = sym2RMat (sand M N) := by
  ext i k
  fin_cases i <;> fin_cases k <;>
    (simp [sym2RMat, sand, Matrix.mul_apply, Fin.sum_univ_two]; ring)

private lemma sym2RMat_sand_smul (M N : Sym2R) (r : ℝ) :
    (sym2RMat M)ᵀ * sym2RMat (Sym2R.smul r N) * sym2RMat M =
      sym2RMat (Sym2R.smul r (sand M N)) := by
  ext i k
  fin_cases i <;> fin_cases k <;>
    (simp [sym2RMat, sand, Sym2R.smul, Matrix.mul_apply, Fin.sum_univ_two]; ring)

private lemma posDef_one_sub_conjTranspose_mul_of_contractive2 {S : Sym2C} (hS : Contractive2 S) :
    ((1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat S)ᴴ * sym2CMat S).PosDef := by
  obtain ⟨hx, hxy⟩ := hS
  set x : ℝ := 1 - ‖S.a‖ ^ 2 - ‖S.b‖ ^ 2
  set y : ℝ := 1 - ‖S.c‖ ^ 2 - ‖S.b‖ ^ 2
  set w : ℂ := -(conj S.a * S.b + conj S.b * S.c)
  have heq : (1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat S)ᴴ * sym2CMat S =
      !![(x : ℂ), w; conj w, (y : ℂ)] := by
    ext i k
    fin_cases i <;> fin_cases k
    · simp [sym2CMat, x, Matrix.mul_apply, Fin.sum_univ_two, Complex.conj_mul',
        ← Complex.ofReal_pow]
      push_cast; ring
    · simp [sym2CMat, w, Matrix.mul_apply, Fin.sum_univ_two]
    · simp [sym2CMat, w, Matrix.mul_apply, Fin.sum_univ_two]; ring
    · simp [sym2CMat, y, Matrix.mul_apply, Fin.sum_univ_two, Complex.conj_mul',
        ← Complex.ofReal_pow]
      push_cast; ring
  rw [heq]
  refine posDef_two_by_two_of_minors hx ?_
  have hw_norm : ‖w‖ = ‖conj S.a * S.b + conj S.b * S.c‖ := norm_neg _
  rw [Complex.normSq_eq_norm_sq, hw_norm]
  exact hxy

private lemma pop_posDef_of_admissible22 {α : ℝ} {R : Sym2C} (h : Admissible22 α R) :
    let A := sym2CMat R
    (1 - (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)ᴴ *
      (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)).PosDef := by
  set A := sym2CMat R
  set Splus : Sym2C :=
    ⟨((1 - α : ℝ) : ℂ) + (α : ℂ) * R.a, (α : ℂ) * R.b, ((1 - α : ℝ) : ℂ) + (α : ℂ) * R.c⟩
  set Sminus : Sym2C :=
    ⟨((1 - α : ℝ) : ℂ) - (α : ℂ) * R.a, -((α : ℂ) * R.b), ((1 - α : ℝ) : ℂ) - (α : ℂ) * R.c⟩
  have hPplus := posDef_one_sub_conjTranspose_mul_of_contractive2 h.1
  have hPminus := posDef_one_sub_conjTranspose_mul_of_contractive2 h.2
  set c : ℂ := (((√2)⁻¹ : ℝ) : ℂ)
  have hc2 : c * c = (1 / 2 : ℂ) := by
    dsimp only [c]
    rw [← Complex.ofReal_mul]
    have : (√2)⁻¹ * (√2)⁻¹ = (1 / 2 : ℝ) := by
      rw [← mul_inv, Real.mul_self_sqrt (by norm_num)]
      norm_num
    rw [this]; push_cast; rfl
  have hc_conj : conj c = c := Complex.conj_ofReal _
  set U : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℂ :=
    c • Matrix.fromBlocks 1 1 1 (-1)
  have hU_herm : Uᴴ = U := by
    dsimp only [U]
    rw [Matrix.conjTranspose_smul, Complex.star_def, hc_conj, Matrix.fromBlocks_conjTranspose,
      Matrix.conjTranspose_neg, Matrix.conjTranspose_one]
  have hU_sq : U * U = 1 := by
    dsimp only [U]
    rw [smul_mul_assoc, mul_smul_comm, smul_smul, hc2, Matrix.fromBlocks_multiply,
      ← Matrix.fromBlocks_one]
    simp only [Matrix.mul_one, Matrix.mul_neg, neg_neg, add_neg_cancel]
    ext (i | i) (k | k)
    · by_cases hik : i = k <;> simp [hik]; norm_num
    · simp
    · simp
    · by_cases hik : i = k <;> simp [hik]; norm_num
  have hU_unit : IsUnit U := IsUnit.of_mul_eq_one U hU_sq
  set M := (1 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℂ) - (α : ℂ) • Matrix.fromBlocks 1 A Aᵀ 1
  have hA_symm : Aᵀ = A := by
    ext i k; fin_cases i <;> fin_cases k <;> simp [A, sym2CMat]
  have hUMU : U * M * U = Matrix.fromBlocks (sym2CMat Sminus) 0 0 (sym2CMat Splus) := by
    have hM_blocks : M = Matrix.fromBlocks (((1 - α : ℝ) : ℂ) • 1) (-((α : ℂ) • A))
        (-((α : ℂ) • A)) (((1 - α : ℝ) : ℂ) • 1) := by
      dsimp only [M]
      rw [hA_symm, ← Matrix.fromBlocks_one]
      ext (i | i) (k | k)
      · by_cases hik : i = k <;> simp [hik]
      · simp
      · simp
      · by_cases hik : i = k <;> simp [hik]
    rw [hM_blocks]
    dsimp only [U]
    rw [smul_mul_assoc, mul_smul_comm, smul_mul_assoc, smul_smul, hc2,
      Matrix.fromBlocks_multiply, Matrix.fromBlocks_multiply]
    ext (i | i) (k | k) <;>
      (fin_cases i <;> fin_cases k <;> simp [A, sym2CMat, Sminus, Splus] <;> ring)
  set Dblk := Matrix.fromBlocks
    ((1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat Sminus)ᴴ * sym2CMat Sminus) 0 0
    ((1 : Matrix (Fin 2) (Fin 2) ℂ) - (sym2CMat Splus)ᴴ * sym2CMat Splus)
  have hDblk_pd : Dblk.PosDef := by
    have hD_herm : Dblk.IsHermitian := by
      change Dblkᴴ = Dblk
      dsimp only [Dblk]
      rw [Matrix.fromBlocks_conjTranspose, hPminus.1, hPplus.1, Matrix.conjTranspose_zero]
    refine Matrix.PosDef.of_dotProduct_mulVec_pos hD_herm fun v hv ↦ ?_
    let v1 : Fin 2 → ℂ := v ∘ Sum.inl
    let v2 : Fin 2 → ℂ := v ∘ Sum.inr
    have hsplit : star v ⬝ᵥ (Dblk *ᵥ v) =
        star v1 ⬝ᵥ (((1 - (sym2CMat Sminus)ᴴ * sym2CMat Sminus)) *ᵥ v1) +
          star v2 ⬝ᵥ (((1 - (sym2CMat Splus)ᴴ * sym2CMat Splus)) *ᵥ v2) := by
      have hv_sum : v = Sum.elim v1 v2 := by ext (i | i) <;> rfl
      conv_lhs => rw [hv_sum]
      simp only [Dblk, Matrix.fromBlocks_mulVec, Matrix.zero_mulVec, add_zero, zero_add]
      simp [dotProduct, Fin.sum_univ_two]
    rw [hsplit]
    by_cases hv1 : v1 = 0
    · have hv2 : v2 ≠ 0 := by
        intro hv2; apply hv; ext (i | i)
        · exact congrFun hv1 i
        · exact congrFun hv2 i
      have h1 : star v1 ⬝ᵥ ((1 - (sym2CMat Sminus)ᴴ * sym2CMat Sminus) *ᵥ v1) = 0 := by
        simp [hv1]
      rw [h1, zero_add]
      exact hPplus.dotProduct_mulVec_pos hv2
    · have h1 := hPminus.dotProduct_mulVec_pos hv1
      have h2 := hPplus.posSemidef.dotProduct_mulVec_nonneg v2
      exact add_pos_of_pos_of_nonneg h1 h2
  have hU_pop : Uᴴ * (1 - Mᴴ * M) * U = Dblk := by
    rw [hU_herm]
    have h1 : U * (1 - Mᴴ * M) * U = U * U - (U * Mᴴ * U) * (U * M * U) := by
      calc U * (1 - Mᴴ * M) * U
          = U * U - (U * Mᴴ) * (M * U) := by
              simp only [Matrix.mul_sub, Matrix.sub_mul, Matrix.one_mul, Matrix.mul_assoc]
        _ = U * U - (U * Mᴴ) * ((U * U) * (M * U)) := by rw [hU_sq, Matrix.one_mul]
        _ = U * U - (U * Mᴴ * U) * (U * M * U) := by simp only [Matrix.mul_assoc]
    have h2 : U * Mᴴ * U = (U * M * U)ᴴ := by
      rw [Matrix.conjTranspose_mul, Matrix.conjTranspose_mul, hU_herm, Matrix.mul_assoc]
    rw [h1, hU_sq, h2, hUMU, Matrix.fromBlocks_conjTranspose, Matrix.conjTranspose_zero,
      Matrix.fromBlocks_multiply, ← Matrix.fromBlocks_one]
    ext (i | i) (k | k) <;> (by_cases hik : i = k <;> simp [Dblk, hik])
  have hD_back : (Uᴴ * (1 - Mᴴ * M) * U).PosDef := by rwa [hU_pop]
  exact (Matrix.IsUnit.posDef_star_left_conjugate_iff hU_unit).mp hD_back

private lemma one_sub_sq_mul_Amat {R : Sym2C} (hdet : R.detIm ≠ 0) :
    (1 - sym2CMat R * sym2CMat R) * sym2CMat R.Amat = 1 := by
  have hsq : (1 : Matrix (Fin 2) (Fin 2) ℂ) - sym2CMat R * sym2CMat R =
      !![1 - R.sq.1, -R.sq.2.1; -R.sq.2.1, 1 - R.sq.2.2.2] := by
    ext i k; fin_cases i <;> fin_cases k <;> simp [sym2CMat, Sym2C.sq]
    ring
  have hA : sym2CMat R.Amat =
      !![(1 - R.sq.2.2.2) / R.detIm, R.sq.2.1 / R.detIm;
         R.sq.2.1 / R.detIm, (1 - R.sq.1) / R.detIm] := rfl
  have hd : (1 - R.sq.1) * (1 - R.sq.2.2.2) - R.sq.2.1 * R.sq.2.1 = R.detIm := by
    simp only [Sym2C.detIm, Sym2C.sq]; ring
  rw [hsq, hA]
  generalize R.detIm = d at hdet hd ⊢
  generalize R.sq.1 = s1, R.sq.2.1 = s2, R.sq.2.2.2 = s4 at hd ⊢
  ext i k
  fin_cases i <;> fin_cases k
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, ↓reduceIte]
    field_simp [hdet]; rw [← hd]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
    field_simp [hdet]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
    field_simp [hdet]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.mk_one, ↓reduceIte]
    field_simp [hdet]; rw [← hd]; ring

private lemma sym2CMat_mul_Amat (R : Sym2C) :
    sym2CMat R * sym2CMat R.Amat = sym2CMat R.Cmat := by
  have hC : R.Cmat =
      ⟨R.a * R.Amat.a + R.b * R.Amat.b, R.a * R.Amat.b + R.b * R.Amat.c,
       R.b * R.Amat.b + R.c * R.Amat.c⟩ := rfl
  have hA : R.Amat =
      ⟨(1 - (R.b * R.b + R.c * R.c)) / R.detIm, (R.a * R.b + R.b * R.c) / R.detIm,
       (1 - (R.a * R.a + R.b * R.b)) / R.detIm⟩ := rfl
  rw [hC, hA]
  generalize R.detIm = d
  ext i k
  fin_cases i <;> fin_cases k
  · simp [sym2CMat, Matrix.mul_apply, Fin.sum_univ_two]
  · simp [sym2CMat, Matrix.mul_apply, Fin.sum_univ_two]
  · simp [sym2CMat, Matrix.mul_apply, Fin.sum_univ_two]; ring
  · simp [sym2CMat, Matrix.mul_apply, Fin.sum_univ_two]

lemma Admissible22.regular_and_det {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {R : Sym2C} (h : Admissible22 α R) :
    R.detIm ≠ 0 ∧
      (Z (Bj R (α / 2))).PD ∧
      (T (Bj R (α / 2)) R.Cmat).PD ∧
      (detG22 (α / 2) R) ^ 2 ≤
        ‖R.detIm‖ ^ 2 * (Z (Bj R (α / 2))).det *
          (Sym2R.add (Z (Bj R (α / 2))) (Ki (Bj R (α / 2)) R.Cmat)).det := by
  set j := α / 2
  have hj0 : 0 < j := half_pos hα0
  have hj1 : j < 1 := by dsimp only [j]; linarith
  have h2j : 2 * j = α := by dsimp only [j]; ring
  set A : Matrix (Fin 2) (Fin 2) ℂ := sym2CMat R
  have hA_symm : Aᵀ = A := by ext i k; fin_cases i <;> fin_cases k <;> simp [A, sym2CMat]
  have hPop := pop_posDef_of_admissible22 h
  rw [← h2j] at hPop
  obtain ⟨hdet_ne, -, hZ_mat_pd, hT_mat_pd, hdet_le⟩ := rect_schur_block A hj0 hj1 hPop
  have hdetIm_eq : (1 - Aᵀ * A).det = R.detIm := by
    rw [hA_symm, Matrix.det_fin_two]
    simp [A, sym2CMat, Sym2C.detIm, Sym2C.sq]; ring
  have hR_detIm_ne : R.detIm ≠ 0 := by rwa [← hdetIm_eq]
  have hAA_det_ne : (1 - A * A).det ≠ 0 := by rw [hA_symm] at hdet_ne; exact hdet_ne
  have hB00_eq' : (1 - A * A)⁻¹ = sym2CMat R.Amat := by
    have hmul : (1 - A * A) * sym2CMat R.Amat = 1 := one_sub_sq_mul_Amat hR_detIm_ne
    calc (1 - A * A)⁻¹ = (1 - A * A)⁻¹ * ((1 - A * A) * sym2CMat R.Amat) := by
          rw [hmul, Matrix.mul_one]
      _ = ((1 - A * A)⁻¹ * (1 - A * A)) * sym2CMat R.Amat := by rw [← Matrix.mul_assoc]
      _ = sym2CMat R.Amat := by
          rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hAA_det_ne), Matrix.one_mul]
  have hB00_eq : (1 - A * Aᵀ)⁻¹ = sym2CMat R.Amat := by rw [hA_symm]; exact hB00_eq'
  have hD00_eq : (1 - Aᵀ * A)⁻¹ = sym2CMat R.Amat := by rw [hA_symm]; exact hB00_eq'
  have hC0_eq : (1 - A * Aᵀ)⁻¹ * A = sym2CMat R.Cmat := by
    have hcomm : (1 - A * A) * A = A * (1 - A * A) := by
      simp [Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_assoc]
    have hBA : (1 - A * A)⁻¹ * A = A * (1 - A * A)⁻¹ := by
      have hu : IsUnit (1 - A * A).det := isUnit_iff_ne_zero.mpr hAA_det_ne
      calc (1 - A * A)⁻¹ * A = (1 - A * A)⁻¹ * A * ((1 - A * A) * (1 - A * A)⁻¹) := by
            rw [Matrix.mul_nonsing_inv _ hu, Matrix.mul_one]
        _ = (1 - A * A)⁻¹ * (A * (1 - A * A)) * (1 - A * A)⁻¹ := by simp only [Matrix.mul_assoc]
        _ = ((1 - A * A)⁻¹ * (1 - A * A)) * A * (1 - A * A)⁻¹ := by
            rw [← hcomm]; simp only [Matrix.mul_assoc]
        _ = A * (1 - A * A)⁻¹ := by rw [Matrix.nonsing_inv_mul _ hu, Matrix.one_mul]
    rw [hA_symm, hBA, hB00_eq']
    exact sym2CMat_mul_Amat R
  set B := Bj R j
  set ZR : Matrix (Fin 2) (Fin 2) ℝ := reMat (1 - A * Aᵀ)⁻¹ - j • 1
  have hZR_mat : ZR = sym2RMat (Z B) := by
    dsimp only [ZR]
    rw [hB00_eq]
    ext i k
    fin_cases i <;> fin_cases k <;> simp [reMat, sym2CMat, sym2RMat, Z, SchurKernel.re, B, Bj]
  have hWR_mat : reMat (1 - Aᵀ * A)⁻¹ - j • (1 : Matrix (Fin 2) (Fin 2) ℝ) = ZR := by
    dsimp only [ZR]; rw [hA_symm]
  have hZ_PD : (Z B).PD := PD_of_sym2RMat_posDef (hZR_mat ▸ hZ_mat_pd)
  have hZR_det : ZR.det = (Z B).det := by
    rw [hZR_mat, sym2RMat, Matrix.det_fin_two]; simp [Sym2R.det, sq]
  have hZR_inv : ZR⁻¹ = sym2RMat (Sym2R.smul (Z B).det⁻¹ (Z B).adj) := by
    rw [hZR_mat]; exact sym2RMat_inv hZ_PD.2.ne'
  have hreC_mat : reMat ((1 - A * Aᵀ)⁻¹ * A) = sym2RMat (SchurKernel.re R.Cmat) := by
    rw [hC0_eq]; ext i k; fin_cases i <;> fin_cases k <;>
      simp [reMat, sym2CMat, sym2RMat, SchurKernel.re]
  have himC_mat : imMat ((1 - A * Aᵀ)⁻¹ * A) = sym2RMat (SchurKernel.im R.Cmat) := by
    rw [hC0_eq]; ext i k; fin_cases i <;> fin_cases k <;>
      simp [imMat, sym2CMat, sym2RMat, SchurKernel.im]
  have hTR_mat :
      (reMat (1 - Aᵀ * A)⁻¹ - j • 1) - (reMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          reMat ((1 - A * Aᵀ)⁻¹ * A) =
        sym2RMat (T B R.Cmat) := by
    rw [hWR_mat, hZR_inv, hreC_mat, hZR_mat, sym2RMat_sand_smul]
    ext i k; fin_cases i <;> fin_cases k <;>
      (simp [sym2RMat, T, Kr, Sym2R.add, Sym2R.smul]; ring)
  have hT_PD : (T B R.Cmat).PD := PD_of_sym2RMat_posDef (hTR_mat ▸ hT_mat_pd)
  have hWKi_mat :
      (reMat (1 - Aᵀ * A)⁻¹ - j • 1) + (imMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          imMat ((1 - A * Aᵀ)⁻¹ * A) =
        sym2RMat (Sym2R.add (Z B) (Ki B R.Cmat)) := by
    rw [hWR_mat, hZR_inv, himC_mat, hZR_mat, sym2RMat_sand_smul]
    ext i k; fin_cases i <;> fin_cases k <;> simp [sym2RMat, Ki, Sym2R.add]
  have hWKi_det :
      ((reMat (1 - Aᵀ * A)⁻¹ - j • 1) + (imMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          imMat ((1 - A * Aᵀ)⁻¹ * A)).det =
        (Sym2R.add (Z B) (Ki B R.Cmat)).det := by
    rw [hWKi_mat, sym2RMat, Matrix.det_fin_two]; simp [Sym2R.det, sq]
  set S4 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℂ := Matrix.fromBlocks 0 A Aᵀ 0
  set G4 : Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℂ :=
    ((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (S4 * S4ᴴ)
  have hG4_det : G4.det.re = (detG22 j R) ^ 2 := by
    have hSS : S4 * S4ᴴ = Matrix.fromBlocks (A * Aᴴ) 0 0 (Aᵀ * (Aᵀ)ᴴ) := by
      dsimp only [S4]
      rw [Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_multiply]
      simp [Matrix.conjTranspose_zero]
    have hG_blk : G4 = Matrix.fromBlocks
        (((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (A * Aᴴ)) 0 0
        (((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (A * Aᴴ)) := by
      dsimp only [G4]
      rw [hSS, hA_symm, ← Matrix.fromBlocks_one]
      ext (i | i) (k | k)
      · by_cases hik : i = k <;> simp [hik]
      · simp
      · simp
      · by_cases hik : i = k <;> simp [hik]
    rw [hG_blk, Matrix.det_fromBlocks_zero₁₂]
    set B2 : Matrix (Fin 2) (Fin 2) ℂ := ((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (A * Aᴴ)
    have hB2_det : B2.det = ((detG22 j R : ℝ) : ℂ) := by
      rw [Matrix.det_fin_two]
      have hna : ‖R.a‖ ^ 2 = R.a.re ^ 2 + R.a.im ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      have hnb : ‖R.b‖ ^ 2 = R.b.re ^ 2 + R.b.im ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      have hnc : ‖R.c‖ ^ 2 = R.c.re ^ 2 + R.c.im ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      have hnd : ‖R.a * R.c - R.b ^ 2‖ ^ 2 =
          (R.a * R.c - R.b ^ 2).re ^ 2 + (R.a * R.c - R.b ^ 2).im ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      simp only [B2, detG22, hna, hnb, hnc, hnd, A, sym2CMat, Matrix.add_apply, Matrix.smul_apply,
        Matrix.one_apply, Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_two,
        Matrix.of_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one,
        Fin.isValue, Fin.reduceEq, ↓reduceIte, smul_eq_mul]
      apply Complex.ext <;> simp [sq, Complex.mul_re, Complex.mul_im] <;> ring
    rw [hB2_det, ← Complex.ofReal_mul, Complex.ofReal_re, sq]
  rw [hdetIm_eq, hZR_det, hWKi_det, hG4_det] at hdet_le
  exact ⟨hR_detIm_ne, hZ_PD, hT_PD, hdet_le⟩

lemma Admissible22.det_lower {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {R : Sym2C} (h : Admissible22 α R) :
    (detG22 (α / 2) R) ^ 2 ≤
      4 * ‖R.detIm‖ ^ 2 * (Z (Bj R (α / 2))).det * (Dr (Bj R (α / 2)) R.Cmat).det := by
  obtain ⟨-, hZ, hT, hdet⟩ := h.regular_and_det hα0 hα2
  set B := Bj R (α / 2)
  have hKi_psd : (Ki B R.Cmat).PSD := fun y ↦ by
    simp only [Ki]; rw [q_smul, q_sand]
    exact mul_nonneg (inv_pos.2 hZ.2).le (q_nonneg_of_PD (adj_PD hZ) _)
  have hZKi_pd : (Sym2R.add (Z B) (Ki B R.Cmat)).PD := add_PD_PSD hZ hKi_psd
  have h2Dr : Sym2R.smul 2 (Dr B R.Cmat) =
      Sym2R.add (Sym2R.add (Z B) (Ki B R.Cmat)) (T B R.Cmat) := by
    simp only [Dr, T, E, Sym2R.add, Sym2R.smul]
    congr 1 <;> ring
  have h4det : 4 * (Dr B R.Cmat).det = (Sym2R.smul 2 (Dr B R.Cmat)).det := by
    simp only [Sym2R.smul, Sym2R.det]; ring
  have hlt := Sym2R.det_add_gt_of_PD hZKi_pd hT
  have hle : (Sym2R.add (Z B) (Ki B R.Cmat)).det ≤ 4 * (Dr B R.Cmat).det := by
    rw [h4det, h2Dr]; linarith [hT.2]
  calc (detG22 (α / 2) R) ^ 2
      ≤ ‖R.detIm‖ ^ 2 * (Z B).det * (Sym2R.add (Z B) (Ki B R.Cmat)).det := hdet
    _ ≤ ‖R.detIm‖ ^ 2 * (Z B).det * (4 * (Dr B R.Cmat).det) :=
        mul_le_mul_of_nonneg_left hle (mul_nonneg (sq_nonneg _) hZ.2.le)
    _ = 4 * ‖R.detIm‖ ^ 2 * (Z B).det * (Dr B R.Cmat).det := by ring

/-! ### 3. Analytic `L*L` and Schur row bound for `HholPair` on `L²(muAlpha2 α α)` -/

lemma phih_eq_phi1_splitC2 {j : ℝ} (hj : 0 ≤ j) (Y : V4) :
    phih j Y = phi1 j (splitC2 Y).1 * phi1 j (splitC2 Y).2 := by
  have hjπ : 0 ≤ j / π := div_nonneg hj Real.pi_pos.le
  simp only [phih, phi1, splitC2]
  calc j / π * Real.exp (-(j * (Y.1.1 ^ 2 + Y.1.2 ^ 2 + Y.2.1 ^ 2 + Y.2.2 ^ 2)) / 2)
      = (√(j / π) * √(j / π)) *
          (Real.exp (-j * (Y.1.1 ^ 2 + Y.2.1 ^ 2) / 2) *
            Real.exp (-j * (Y.1.2 ^ 2 + Y.2.2 ^ 2) / 2)) := by
        rw [Real.mul_self_sqrt hjπ, ← Real.exp_add]
        congr 2; ring
    _ = _ := by ring

lemma gw_eq_gw2_splitC2 {j : ℝ} (hj : 0 ≤ j) (G : ℂ × ℂ → ℂ) (Y : V4) :
    gw j G Y = gw2 j j G (splitC2 Y) := by
  have hto : toC2 Y.1 Y.2 = toC2Pair (splitC2 Y) := rfl
  simp only [gw, gw2, hto, phih_eq_phi1_splitC2 hj]

lemma integral_norm_gw_sq_eq {α : ℝ} (hα : 0 < α) {G : ℂ × ℂ → ℂ} (hGm : Measurable G)
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α α)) :
    Integrable (fun Y : V4 ↦ ‖gw (α / 2) G Y‖ ^ 2) ∧
      ∫ Y : V4, ‖gw (α / 2) G Y‖ ^ 2 = ∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α α) := by
  set j := α / 2
  have hj : 0 < j := half_pos hα
  have hgw2_sq : ∀ Y : V4,
      ‖gw2 j j G Y‖ ^ 2 = (phi1 j Y.1 ^ 2 * phi1 j Y.2 ^ 2) * ‖G (toC2Pair Y)‖ ^ 2 := fun Y ↦ by
    simp only [gw2, norm_mul,
      Complex.norm_of_nonneg (mul_nonneg (phi1_nonneg Y.1) (phi1_nonneg Y.2))]
    ring
  have hGi_gw2 : Integrable (fun Y : V4 ↦ ‖gw2 j j G Y‖ ^ 2) := by
    simp_rw [hgw2_sq]
    exact (integrable_muAlpha2_iff (hGm.norm.pow_const 2)).1 hGi
  let e : V4 ≃ᵐ V4 :=
    { toFun := splitC2
      invFun := splitC2
      left_inv := splitC2_involutive
      right_inv := splitC2_involutive
      measurable_toFun := measurable_splitC2
      measurable_invFun := measurable_splitC2 }
  have hmp : MeasurePreserving e volume volume := measurePreserving_splitC2
  have hGi_gw : Integrable (fun Y : V4 ↦ ‖gw j G Y‖ ^ 2) := by
    simp_rw [gw_eq_gw2_splitC2 hj.le]
    exact (hmp.integrable_comp_emb e.measurableEmbedding).2 hGi_gw2
  refine ⟨hGi_gw, ?_⟩
  simp_rw [gw_eq_gw2_splitC2 hj.le]
  have hcomp := hmp.integral_comp e.measurableEmbedding (fun Z : V4 ↦ ‖gw2 j j G Z‖ ^ 2)
  change ∫ Y : V4, ‖gw2 j j G (splitC2 Y)‖ ^ 2 = ∫ Z : V4, ‖gw2 j j G Z‖ ^ 2 at hcomp
  rw [hcomp, integral_muAlpha2_eq_phi hGi.aestronglyMeasurable]
  simp_rw [hgw2_sq, smul_eq_mul]; rfl

private lemma integral_norm_L1_mul_le_gauss (B C : Sym2C) (hZ : (Z B).PD) (hT : (T B C).PD)
    (y y' : ℝ × ℝ) :
    ∫ x : ℝ × ℝ, ‖L1 B C x y‖ * ‖L1 B C x y'‖ ≤
      (π / √(Z B).det) * Gauss2.gR (T B C).a (T B C).b (T B C).c 0 0 y' := by
  rw [integral_norm_L1_mul B C hZ]
  refine mul_le_mul_of_nonneg_left ?_ (by positivity)
  simp only [Gauss2.gR, zero_mul, add_zero]
  refine Real.exp_le_exp.2 ?_
  have hpar : (Kr B C).q (y.1 + y'.1, y.2 + y'.2) + (Kr B C).q (y.1 - y'.1, y.2 - y'.2) =
      2 * (Kr B C).q y + 2 * (Kr B C).q y' := by simp only [q, bil]; ring
  have h1 := Kr_PSD B C hZ (y.1 - y'.1, y.2 - y'.2)
  have hTq : ∀ v, (T B C).q v = (Z B).q v - (Kr B C).q v := fun v ↦ by
    simp only [T]; rw [q_add, q_smul]; ring
  have h2 := hTq y
  have h3 := hTq y'
  have h4 := q_nonneg_of_PD hT y
  have hT_exp : -((T B C).a * y'.1 ^ 2 + 2 * (T B C).b * y'.1 * y'.2 + (T B C).c * y'.2 ^ 2) / 2 =
      -(T B C).q y' / 2 := by simp only [q, bil]; ring
  rw [hT_exp]
  linarith

private lemma lintegral_Qabs2_le (B C : Sym2C) (hZ : (Z B).PD) (hT : (T B C).PD) (y : ℝ × ℝ) :
    ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (∫ x : ℝ × ℝ, ‖L1 B C x y‖ * ‖L1 B C x y'‖) ≤
      ENNReal.ofReal (2 * π ^ 2 / (√(Z B).det * √(T B C).det)) := by
  have hg : Integrable (fun y' : ℝ × ℝ ↦
      (π / √(Z B).det) * Gauss2.gR (T B C).a (T B C).b (T B C).c 0 0 y') :=
    (Gauss2.integrable_gR hT.1 hT.2 0 0).const_mul _
  calc ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (∫ x : ℝ × ℝ, ‖L1 B C x y‖ * ‖L1 B C x y'‖)
      ≤ ∫⁻ y' : ℝ × ℝ,
          ENNReal.ofReal ((π / √(Z B).det) * Gauss2.gR (T B C).a (T B C).b (T B C).c 0 0 y') :=
        lintegral_mono fun y' ↦
          ENNReal.ofReal_le_ofReal (integral_norm_L1_mul_le_gauss B C hZ hT y y')
    _ = ENNReal.ofReal (∫ y' : ℝ × ℝ,
          (π / √(Z B).det) * Gauss2.gR (T B C).a (T B C).b (T B C).c 0 0 y') :=
        (ofReal_integral_eq_lintegral_ofReal hg
          (Filter.Eventually.of_forall fun _ ↦ by unfold Gauss2.gR; positivity)).symm
    _ = ENNReal.ofReal (2 * π ^ 2 / (√(Z B).det * √(T B C).det)) := by
        congr 1
        rw [integral_const_mul, Gauss2.integral_gR hT.1 hT.2]
        dsimp only [Sym2R.det]
        norm_num
        ring

lemma integrable_tri_L2 (B C : Sym2C) (j : ℝ) (hZ : (Z B).PD) (hT : (T B C).PD)
    {G : ℂ × ℂ → ℂ} (hGm : Measurable G) (hG2 : Integrable (fun Y : V4 ↦ ‖gw j G Y‖ ^ 2))
    (c : ℂ) :
    Integrable (LstarL.tri (L4 B C c) (gw j G))
      ((volume : Measure V4).prod ((volume : Measure V4).prod (volume : Measure V4))) := by
  have hL := continuous_L1 B C
  have hgm := measurable_gw j hGm
  have hL4 : Measurable fun p : V4 × V4 ↦ L4 B C c p.1 p.2 := by
    unfold L4
    exact measurable_const.mul
      ((hL.comp (by fun_prop : Continuous fun p : V4 × V4 ↦ (p.1.1, p.2.1))).mul
        (hL.comp (by fun_prop : Continuous fun p : V4 × V4 ↦ (p.1.2, p.2.2)))).measurable
  have htrim : Measurable (LstarL.tri (L4 B C c) (gw j G)) := by
    unfold LstarL.tri
    exact (Complex.continuous_conj.measurable.comp
        ((hL4.comp (measurable_fst.prodMk (measurable_fst.comp measurable_snd))).mul
          (hgm.comp (measurable_fst.comp measurable_snd)))).mul
      ((hL4.comp (measurable_fst.prodMk (measurable_snd.comp measurable_snd))).mul
        (hgm.comp (measurable_snd.comp measurable_snd)))
  rw [Integrable, and_iff_right htrim.aestronglyMeasurable, HasFiniteIntegral]
  rw [lintegral_prod_symm _ htrim.eNorm.aemeasurable]
  set Q1 : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦
    π / √(Z B).det * Real.exp (-(Z B).q y / 2 - (Z B).q y' / 2 +
      (Kr B C).q (y.1 + y'.1, y.2 + y'.2) / 4)
  have hQ1_eq : ∀ y y', ∫ x : ℝ × ℝ, ‖L1 B C x y‖ * ‖L1 B C x y'‖ = Q1 y y' :=
    integral_norm_L1_mul B C hZ
  have hQ1_nonneg : ∀ y y', 0 ≤ Q1 y y' := fun _ _ ↦ by dsimp only [Q1]; positivity
  have hQ1_symm : ∀ y y', Q1 y y' = Q1 y' y := fun y y' ↦ by
    dsimp only [Q1]
    congr 2
    rw [show (y.1 + y'.1, y.2 + y'.2) = (y'.1 + y.1, y'.2 + y.2) by ext <;> ring]
    ring
  set K : V4 → V4 → ℝ := fun Y Y' ↦ Q1 Y.1 Y'.1 * Q1 Y.2 Y'.2
  have hK_nonneg : ∀ Y Y', 0 ≤ K Y Y' := fun _ _ ↦
    mul_nonneg (hQ1_nonneg _ _) (hQ1_nonneg _ _)
  have hK_symm : ∀ Y Y', K Y Y' = K Y' Y := fun Y Y' ↦ by
    simp only [K, hQ1_symm]
  have hinner_X : ∀ q : V4 × V4,
      (∫⁻ X : V4, ‖LstarL.tri (L4 B C c) (gw j G) (X, q)‖ₑ) =
        ENNReal.ofReal (‖c‖ ^ 2 * ‖gw j G q.1‖ * ‖gw j G q.2‖) * ENNReal.ofReal (K q.1 q.2) := by
    intro q
    have hpt : ∀ X : V4,
        ‖LstarL.tri (L4 B C c) (gw j G) (X, q)‖ₑ =
          ENNReal.ofReal (‖c‖ ^ 2 * ‖gw j G q.1‖ * ‖gw j G q.2‖) *
            ENNReal.ofReal ((‖L1 B C X.1 q.1.1‖ * ‖L1 B C X.1 q.2.1‖) *
              (‖L1 B C X.2 q.1.2‖ * ‖L1 B C X.2 q.2.2‖)) := by
      intro X
      rw [← ofReal_norm, norm_tri B C j c G X q, ← ENNReal.ofReal_mul (by positivity)]
      congr 1; ring
    simp_rw [hpt]
    rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    congr 1
    have hi1 := integrable_norm_L1_mul B C hZ q.1.1 q.2.1
    have hi2 := integrable_norm_L1_mul B C hZ q.1.2 q.2.2
    have hip := hi1.mul_prod hi2
    rw [Measure.volume_eq_prod,
      ← ofReal_integral_eq_lintegral_ofReal hip
        (Filter.Eventually.of_forall fun _ ↦ by positivity),
      integral_prod_mul (fun x : ℝ × ℝ ↦ ‖L1 B C x q.1.1‖ * ‖L1 B C x q.2.1‖)
        (fun ξ : ℝ × ℝ ↦ ‖L1 B C ξ q.1.2‖ * ‖L1 B C ξ q.2.2‖),
      hQ1_eq, hQ1_eq]
  simp_rw [hinner_X]
  set C_row := (2 * π ^ 2 / (√(Z B).det * √(T B C).det)) ^ 2
  have hKrow : ∀ Y : V4, ∫⁻ Y' : V4, ENNReal.ofReal (K Y Y') ≤ ENNReal.ofReal C_row := by
    intro Y
    have hm1 : Measurable fun y' : ℝ × ℝ ↦ ENNReal.ofReal (Q1 Y.1 y') :=
      Continuous.measurable (by unfold Q1 q bil; fun_prop) |>.ennreal_ofReal
    have hm2 : Measurable fun y' : ℝ × ℝ ↦ ENNReal.ofReal (Q1 Y.2 y') :=
      Continuous.measurable (by unfold Q1 q bil; fun_prop) |>.ennreal_ofReal
    have hsp : ∀ Y' : V4,
        ENNReal.ofReal (K Y Y') = ENNReal.ofReal (Q1 Y.1 Y'.1) * ENNReal.ofReal (Q1 Y.2 Y'.2) :=
      fun Y' ↦ ENNReal.ofReal_mul (hQ1_nonneg Y.1 Y'.1)
    simp_rw [hsp]
    rw [Measure.volume_eq_prod, lintegral_prod_mul hm1.aemeasurable hm2.aemeasurable]
    have hr1 : ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (Q1 Y.1 y') ≤
        ENNReal.ofReal (2 * π ^ 2 / (√(Z B).det * √(T B C).det)) := by
      simpa only [hQ1_eq] using lintegral_Qabs2_le B C hZ hT Y.1
    have hr2 : ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (Q1 Y.2 y') ≤
        ENNReal.ofReal (2 * π ^ 2 / (√(Z B).det * √(T B C).det)) := by
      simpa only [hQ1_eq] using lintegral_Qabs2_le B C hZ hT Y.2
    refine (mul_le_mul' hr1 hr2).trans ?_
    rw [← ENNReal.ofReal_mul (by positivity), ← sq]
  have hKm : Measurable fun q : V4 × V4 ↦ K q.1 q.2 :=
    Continuous.measurable (by unfold K Q1 q bil; fun_prop)
  have hamgm : ∀ q : V4 × V4,
      ENNReal.ofReal (‖c‖ ^ 2 * ‖gw j G q.1‖ * ‖gw j G q.2‖) * ENNReal.ofReal (K q.1 q.2) ≤
      ENNReal.ofReal (‖c‖ ^ 2 / 2) *
        (ENNReal.ofReal (‖gw j G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) +
          ENNReal.ofReal (‖gw j G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2)) := by
    intro q
    have hK0 := hK_nonneg q.1 q.2
    rw [← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_add (mul_nonneg (sq_nonneg _) hK0) (mul_nonneg (sq_nonneg _) hK0),
      ← ENNReal.ofReal_mul (by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    have h2 : 2 * (‖gw j G q.1‖ * ‖gw j G q.2‖) ≤ ‖gw j G q.1‖ ^ 2 + ‖gw j G q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw j G q.1‖ - ‖gw j G q.2‖)]
    nlinarith [mul_nonneg (sq_nonneg ‖c‖) hK0]
  refine lt_of_le_of_lt (lintegral_mono hamgm) ?_
  rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
  refine ENNReal.mul_lt_top ENNReal.ofReal_lt_top ?_
  have hmA : Measurable fun q : V4 × V4 ↦
      ENNReal.ofReal (‖gw j G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgm.comp measurable_fst).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  have hmB : Measurable fun q : V4 × V4 ↦
      ENNReal.ofReal (‖gw j G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) :=
    ((hgm.comp measurable_snd).norm.pow_const 2 |>.ennreal_ofReal).mul hKm.ennreal_ofReal
  rw [lintegral_add_left hmA]
  have hltG : ∫⁻ Y : V4, ENNReal.ofReal (‖gw j G Y‖ ^ 2) < ⊤ := by
    have h := hG2.hasFiniteIntegral; rw [HasFiniteIntegral] at h
    refine lt_of_eq_of_lt (lintegral_congr fun Y ↦ ?_) h
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have h1 : ∫⁻ q : V4 × V4,
      ENNReal.ofReal (‖gw j G q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod _ hmA.aemeasurable]
    calc ∫⁻ Y : V4, ∫⁻ Y' : V4, ENNReal.ofReal (‖gw j G Y‖ ^ 2) * ENNReal.ofReal (K Y Y')
        = ∫⁻ Y : V4, ENNReal.ofReal (‖gw j G Y‖ ^ 2) * ∫⁻ Y' : V4, ENNReal.ofReal (K Y Y') :=
          lintegral_congr fun _ ↦ lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ Y : V4, ENNReal.ofReal (‖gw j G Y‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun Y ↦ mul_le_mul' le_rfl (hKrow Y)
      _ = (∫⁻ Y : V4, ENNReal.ofReal (‖gw j G Y‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  have h2 : ∫⁻ q : V4 × V4,
      ENNReal.ofReal (‖gw j G q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ hmB.aemeasurable]
    calc ∫⁻ Y' : V4, ∫⁻ Y : V4, ENNReal.ofReal (‖gw j G Y'‖ ^ 2) * ENNReal.ofReal (K Y Y')
        = ∫⁻ Y' : V4, ENNReal.ofReal (‖gw j G Y'‖ ^ 2) * ∫⁻ Y : V4, ENNReal.ofReal (K Y' Y) := by
          refine lintegral_congr fun Y' ↦ ?_
          simp_rw [hK_symm _ Y']
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ Y' : V4, ENNReal.ofReal (‖gw j G Y'‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun Y' ↦ mul_le_mul' le_rfl (hKrow Y')
      _ = (∫⁻ Y' : V4, ENNReal.ofReal (‖gw j G Y'‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  exact ENNReal.add_lt_top.2 ⟨h1, h2⟩

private lemma integrable_P1_right (B C : Sym2C) (hZ : (Z B).PD) (hT : (T B C).PD) (y : ℝ × ℝ) :
    Integrable (fun y' : ℝ × ℝ ↦ P1 B C y y') := by
  have hDr : (Dr B C).PD := add_PD_PSD hT (E_PSD B C hZ)
  have heq : ∀ y', P1 B C y y' = (π / √(Z B).det) * pairGaussian (Dr B C) (E B C) y y' :=
    fun _ ↦ rfl
  simp_rw [heq]
  exact (integrable_pairGaussian_inner hDr (E B C) y).const_mul _

private lemma integral_P1_right_le (B C : Sym2C) (hZ : (Z B).PD) (hT : (T B C).PD) (y : ℝ × ℝ) :
    ∫ y' : ℝ × ℝ, P1 B C y y' ≤ 2 * π ^ 2 / √((Z B).det * (Dr B C).det) := by
  have hDr : (Dr B C).PD := add_PD_PSD hT (E_PSD B C hZ)
  have hcomp : (complement (Dr B C) (E B C)).PD := complement_PD hT (E_PSD B C hZ)
  have heq : (fun y' ↦ P1 B C y y') =
      fun y' ↦ (π / √(Z B).det) * pairGaussian (Dr B C) (E B C) y y' := rfl
  rw [heq, integral_const_mul, integral_pairGaussian_inner hDr (E B C) y]
  have hexp : Real.exp (-(complement (Dr B C) (E B C)).q y / 2) ≤ 1 := by
    rw [← Real.exp_zero]
    exact Real.exp_le_exp.2 (by linarith [q_nonneg_of_PD hcomp y])
  calc (π / √(Z B).det) * ((2 * π / √(Dr B C).det) *
        Real.exp (-(complement (Dr B C) (E B C)).q y / 2))
      ≤ (π / √(Z B).det) * ((2 * π / √(Dr B C).det) * 1) := by
        refine mul_le_mul_of_nonneg_left
          (mul_le_mul_of_nonneg_left hexp (by positivity)) (by positivity)
    _ = 2 * π ^ 2 / √((Z B).det * (Dr B C).det) := by
        rw [Real.sqrt_mul hZ.2.le]; ring

/-- Joint integrability of the `HholPair` integrand on `Pt8` for `F, G ∈ L²(muAlpha2 α α)`. -/
theorem integrable_HholPair_weighted {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {R : Sym2C} (hadm : Admissible22 α R)
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α α)) :
    Integrable (fun q : Pt8 ↦
      conj (F (toC2 q.1.1 q.1.2)) * G (toC2 q.2.1 q.2.2) *
        kHol R q.1.1 q.1.2 q.2.1 q.2.2) := by
  set j := α / 2
  have hj : 0 < j := half_pos hα0
  obtain ⟨-, hZ, hT, -⟩ := hadm.regular_and_det hα0 hα2
  set B := Bj R j
  set C := R.Cmat
  set c := cst R j
  have hFi_gw := (integral_norm_gw_sq_eq hα0 hFm hFi).1
  have hGi_gw := (integral_norm_gw_sq_eq hα0 hGm hGi).1
  have hpt : ∀ q : Pt8,
      conj (F (toC2 q.1.1 q.1.2)) * G (toC2 q.2.1 q.2.2) * kHol R q.1.1 q.1.2 q.2.1 q.2.2 =
        conj (gw j F q.1) * (L4 B C c q.1 q.2 * gw j G q.2) := fun q ↦ by
    rw [kHol_eq R j hj q.1 q.2]
    simp only [gw, map_mul, Complex.conj_ofReal, B, C, c]
    ring
  simp_rw [hpt]
  have hgmF := measurable_gw j hFm
  have hgmG := measurable_gw j hGm
  have hL := continuous_L1 B C
  have hL4 : Measurable fun p : V4 × V4 ↦ L4 B C c p.1 p.2 := by
    unfold L4
    exact measurable_const.mul
      ((hL.comp (by fun_prop : Continuous fun p : V4 × V4 ↦ (p.1.1, p.2.1))).mul
        (hL.comp (by fun_prop : Continuous fun p : V4 × V4 ↦ (p.1.2, p.2.2)))).measurable
  have hm_prod : Measurable fun q : V4 × V4 ↦ conj (gw j F q.1) * (L4 B C c q.1 q.2 * gw j G q.2) :=
    (Complex.continuous_conj.measurable.comp (hgmF.comp measurable_fst)).mul
      (hL4.mul (hgmG.comp measurable_snd))
  have hint3 := integrable_tri_L2 B C j hZ hT hGm hGi_gw c
  have hnorm_tri : Integrable (fun p : V4 × (V4 × V4) ↦
      ‖L4 B C c p.1 p.2.1 * gw j G p.2.1‖ * ‖L4 B C c p.1 p.2.2 * gw j G p.2.2‖)
      ((volume : Measure V4).prod ((volume : Measure V4).prod (volume : Measure V4))) := by
    refine hint3.norm.congr (Filter.Eventually.of_forall fun p ↦ ?_)
    dsimp only [LstarL.tri]; rw [norm_mul, Complex.norm_conj]
  have hae_X := hnorm_tri.prod_right_ae
  have hint_I2 : Integrable (fun X : V4 ↦ (∫ Y : V4, ‖L4 B C c X Y * gw j G Y‖) ^ 2) := by
    refine hnorm_tri.integral_prod_left.congr (Filter.Eventually.of_forall fun X ↦ ?_)
    dsimp only
    rw [integral_prod_mul (fun Y : V4 ↦ ‖L4 B C c X Y * gw j G Y‖)
      (fun Y' : V4 ↦ ‖L4 B C c X Y' * gw j G Y'‖), sq]
  have hae_Y : ∀ᵐ X : V4, Integrable (fun Y : V4 ↦ ‖L4 B C c X Y * gw j G Y‖) := by
    filter_upwards [hae_X] with X hX
    have hmX_c : Measurable fun Y : V4 ↦ L4 B C c X Y * gw j G Y :=
      (hL4.comp (measurable_const.prodMk measurable_id)).mul hgmG
    have hmX : Measurable fun Y : V4 ↦ ‖L4 B C c X Y * gw j G Y‖ := hmX_c.norm
    by_cases h0 : ∀ᵐ Y : V4, ‖L4 B C c X Y * gw j G Y‖ = 0
    · exact (integrable_zero _ _ _).congr (by filter_upwards [h0] with Y hY; exact hY.symm)
    · have hnot : ¬(∫⁻ Y : V4, ‖L4 B C c X Y * gw j G Y‖ₑ) = 0 := by
        intro hz
        rw [lintegral_eq_zero_iff hmX_c.eNorm] at hz
        apply h0
        filter_upwards [hz] with Y hY
        simpa using hY
      rw [Integrable, and_iff_right hmX.aestronglyMeasurable, HasFiniteIntegral]
      have hfiX := hX.hasFiniteIntegral
      have hfi_eq : (∫⁻ y : V4 × V4, ‖‖L4 B C c X y.1 * gw j G y.1‖ *
          ‖L4 B C c X y.2 * gw j G y.2‖‖ₑ ∂(volume.prod volume)) =
          (∫⁻ Y : V4, ‖L4 B C c X Y * gw j G Y‖ₑ) * (∫⁻ Y : V4, ‖L4 B C c X Y * gw j G Y‖ₑ) := by
        rw [← lintegral_prod_mul hmX_c.eNorm.aemeasurable hmX_c.eNorm.aemeasurable]
        refine lintegral_congr fun y ↦ ?_
        rw [← ofReal_norm, Real.norm_of_nonneg (by positivity),
          ENNReal.ofReal_mul (norm_nonneg _), ofReal_norm, ofReal_norm]
      rw [HasFiniteIntegral, hfi_eq] at hfiX
      by_contra htop; push Not at htop
      have henorm : ∀ Y : V4, ‖‖L4 B C c X Y * gw j G Y‖‖ₑ = ‖L4 B C c X Y * gw j G Y‖ₑ :=
        fun _ ↦ eNorm_norm _
      simp_rw [henorm] at htop
      rw [top_le_iff.mp htop] at hfiX
      simp at hfiX
  change Integrable (fun q : V4 × V4 ↦ conj (gw j F q.1) * (L4 B C c q.1 q.2 * gw j G q.2)) volume
  rw [Measure.volume_eq_prod, integrable_prod_iff hm_prod.aestronglyMeasurable]
  refine ⟨?_, ?_⟩
  · filter_upwards [hae_Y] with X hX
    refine (hX.const_mul ‖gw j F X‖).mono'
      (hm_prod.comp (measurable_const.prodMk measurable_id)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun Y ↦ ?_)
    rw [norm_mul, Complex.norm_conj]
  · refine ((hFi_gw.add hint_I2).div_const 2).mono'
      hm_prod.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
      (Filter.Eventually.of_forall fun X ↦ ?_)
    have hpt_n : ∀ Y : V4,
        ‖conj (gw j F X) * (L4 B C c X Y * gw j G Y)‖ =
          ‖gw j F X‖ * ‖L4 B C c X Y * gw j G Y‖ := fun Y ↦ by
      rw [norm_mul, Complex.norm_conj]
    change ‖∫ Y : V4, ‖conj (gw j F X) * (L4 B C c X Y * gw j G Y)‖‖ ≤
      (‖gw j F X‖ ^ 2 + (∫ Y : V4, ‖L4 B C c X Y * gw j G Y‖) ^ 2) / 2
    simp_rw [hpt_n]
    rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ by positivity), integral_const_mul]
    set I_X := ∫ Y : V4, ‖L4 B C c X Y * gw j G Y‖
    nlinarith [sq_nonneg (‖gw j F X‖ - I_X)]

/-- **Two-by-two weighted-`L²` Gaussian Schur inequality** (`k = 3`): for `0 < α < 2`,
`Admissible22 α R`, and arbitrary `F, G ∈ L²(muAlpha2 α α)`,
`‖HholPair F G R‖ ≤ detCost22 α R * ‖F‖_{α,α} * ‖G‖_{α,α}`. -/
theorem norm_HholPair_weighted_le {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {R : Sym2C} (hadm : Admissible22 α R)
    {F G : ℂ × ℂ → ℂ} (hFm : Measurable F) (hGm : Measurable G)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hGi : Integrable (fun u ↦ ‖G u‖ ^ 2) (muAlpha2 α α)) :
    ‖HholPair F G R‖ ≤
      detCost22 α R *
        √(∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α α)) *
        √(∫ u, ‖G u‖ ^ 2 ∂(muAlpha2 α α)) := by
  set j := α / 2
  have hj0 : 0 < j := half_pos hα0
  have hj1 : j < 1 := by dsimp only [j]; linarith
  obtain ⟨hdetIm_ne, hZ, hT, -⟩ := hadm.regular_and_det hα0 hα2
  have hdet_low := hadm.det_lower hα0 hα2
  set B := Bj R j
  set C := R.Cmat
  set c := cst R j
  have hDr : (Dr B C).PD := add_PD_PSD hT (E_PSD B C hZ)
  have hdetG_pos : 0 < detG22 j R := by
    unfold detG22
    have : 0 < (1 - j) ^ 2 := sq_pos_of_pos (by linarith)
    have : 0 ≤ (1 - j) * j * (‖R.a‖ ^ 2 + 2 * ‖R.b‖ ^ 2 + ‖R.c‖ ^ 2) :=
      mul_nonneg (mul_nonneg (by linarith) hj0.le) (by positivity)
    have : 0 ≤ j ^ 2 * ‖R.a * R.c - R.b ^ 2‖ ^ 2 := by positivity
    linarith
  have hdc_nonneg : 0 ≤ detCost22 α R := by
    unfold detCost22; exact div_nonneg zero_le_one (mul_nonneg (sq_nonneg _) hdetG_pos.le)
  obtain ⟨hFi_gw, hnF_eq⟩ := integral_norm_gw_sq_eq hα0 hFm hFi
  obtain ⟨hGi_gw, hnG_eq⟩ := integral_norm_gw_sq_eq hα0 hGm hGi
  rw [← hnF_eq, ← hnG_eq, SchurMain.HholPair_eq R j hj0 F G]
  by_cases hint : Integrable (fun q : V4 × V4 ↦ conj (gw j F q.1) * (L4 B C c q.1 q.2 * gw j G q.2))
  swap
  · rw [integral_undef hint, norm_zero]; positivity
  rw [Measure.volume_eq_prod] at hint ⊢
  rw [integral_prod _ hint]
  simp_rw [integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans ?_
  simp_rw [norm_mul, Complex.norm_conj]
  have hint3 := integrable_tri_L2 B C j hZ hT hGm hGi_gw c
  have hLg2 : Integrable (fun X : V4 ↦ ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ^ 2) := by
    refine (hint3.integral_prod_left.re).congr (Filter.Eventually.of_forall fun X ↦ ?_)
    simp only [RCLike.re_to_complex]
    exact (LstarL.norm_integral_sq (fun Y ↦ L4 B C c X Y * gw j G Y)).symm
  -- Schur's test on `P4r Y Y' := P1 B C Y.1 Y'.1 * P1 B C Y.2 Y'.2`
  set P4r : V4 → V4 → ℝ := fun Y Y' ↦ P1 B C Y.1 Y'.1 * P1 B C Y.2 Y'.2
  have hP4_nonneg : ∀ Y Y', 0 ≤ P4r Y Y' := fun _ _ ↦
    mul_nonneg (P1_nonneg _ _ _ _) (P1_nonneg _ _ _ _)
  have hP1_symm : ∀ y y', P1 B C y y' = P1 B C y' y := fun y y' ↦ by
    simp only [P1, bil]; congr 2; ring
  have hP4_symm : ∀ Y Y', P4r Y Y' = P4r Y' Y := fun Y Y' ↦ by
    simp only [P4r, hP1_symm]
  have hP4_int : ∀ Y, Integrable (fun Y' ↦ P4r Y Y') := fun Y ↦ by
    rw [Measure.volume_eq_prod]
    exact (integrable_P1_right B C hZ hT Y.1).mul_prod (integrable_P1_right B C hZ hT Y.2)
  set R_cap := 4 * π ^ 4 / ((Z B).det * (Dr B C).det)
  have hP4_row : ∀ Y, ∫ Y', P4r Y Y' ≤ R_cap := fun Y ↦ by
    rw [Measure.volume_eq_prod,
      integral_prod_mul (fun y₁' ↦ P1 B C Y.1 y₁') (fun y₂' ↦ P1 B C Y.2 y₂')]
    refine (mul_le_mul (integral_P1_right_le B C hZ hT Y.1) (integral_P1_right_le B C hZ hT Y.2)
      (integral_nonneg fun _ ↦ P1_nonneg _ _ _ _) (by positivity)).trans ?_
    have hZd := hZ.2; have hDd := hDr.2
    have hsq : √((Z B).det * (Dr B C).det) * √((Z B).det * (Dr B C).det) =
        (Z B).det * (Dr B C).det := Real.mul_self_sqrt (by positivity)
    have hv : (2 * π ^ 2 / √((Z B).det * (Dr B C).det)) *
        (2 * π ^ 2 / √((Z B).det * (Dr B C).det)) = R_cap := by
      dsimp only [R_cap]
      calc (2 * π ^ 2 / √((Z B).det * (Dr B C).det)) *
            (2 * π ^ 2 / √((Z B).det * (Dr B C).det))
          = 4 * π ^ 4 / (√((Z B).det * (Dr B C).det) * √((Z B).det * (Dr B C).det)) := by ring
        _ = 4 * π ^ 4 / ((Z B).det * (Dr B C).det) := by rw [hsq]
    exact hv.le
  have hgmG := measurable_gw j hGm
  have hP4m : Measurable fun q : V4 × V4 ↦ P4r q.1 q.2 :=
    Continuous.measurable (by unfold P4r P1 q bil; fun_prop)
  have hrow1_m : Measurable fun q : V4 × V4 ↦ ‖gw j G q.1‖ ^ 2 * P4r q.1 q.2 :=
    ((hgmG.comp measurable_fst).norm.pow_const 2).mul hP4m
  have hrow2_m : Measurable fun q : V4 × V4 ↦ ‖gw j G q.2‖ ^ 2 * P4r q.1 q.2 :=
    ((hgmG.comp measurable_snd).norm.pow_const 2).mul hP4m
  have hrow1_int : Integrable (fun q : V4 × V4 ↦ ‖gw j G q.1‖ ^ 2 * P4r q.1 q.2)
      ((volume : Measure V4).prod volume) := by
    rw [integrable_prod_iff hrow1_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun Y ↦ ?_, ?_⟩
    · dsimp only; exact (hP4_int Y).const_mul _
    refine (hGi_gw.mul_const R_cap).mono'
      hrow1_m.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
      (Filter.Eventually.of_forall fun Y ↦ ?_)
    dsimp only
    have hnn : ∀ Y', 0 ≤ ‖gw j G Y‖ ^ 2 * P4r Y Y' := fun Y' ↦
      mul_nonneg (sq_nonneg _) (hP4_nonneg Y Y')
    have heq : ∫ Y', ‖‖gw j G Y‖ ^ 2 * P4r Y Y'‖ = ‖gw j G Y‖ ^ 2 * ∫ Y', P4r Y Y' := by
      simp_rw [Real.norm_of_nonneg (hnn _)]; exact integral_const_mul _ _
    rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
    exact mul_le_mul_of_nonneg_left (hP4_row Y) (sq_nonneg _)
  have hrow2_int : Integrable (fun q : V4 × V4 ↦ ‖gw j G q.2‖ ^ 2 * P4r q.1 q.2)
      ((volume : Measure V4).prod volume) := by
    rw [integrable_prod_iff' hrow2_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun Y' ↦ ?_, ?_⟩
    · refine ((hP4_int Y').const_mul (‖gw j G Y'‖ ^ 2)).congr
        (Filter.Eventually.of_forall fun Y ↦ ?_)
      dsimp only; rw [hP4_symm Y' Y]
    · refine (hGi_gw.mul_const R_cap).mono'
        hrow2_m.norm.stronglyMeasurable.integral_prod_left'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun Y' ↦ ?_)
      dsimp only
      have hnn : ∀ Y, 0 ≤ ‖gw j G Y'‖ ^ 2 * P4r Y Y' := fun Y ↦
        mul_nonneg (sq_nonneg _) (hP4_nonneg Y Y')
      have heq : ∫ Y, ‖‖gw j G Y'‖ ^ 2 * P4r Y Y'‖ = ‖gw j G Y'‖ ^ 2 * ∫ Y, P4r Y' Y := by
        simp_rw [Real.norm_of_nonneg (hnn _), hP4_symm _ Y']; exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP4_row Y') (sq_nonneg _)
  have hcst_cap : ‖c‖ ^ 2 * R_cap ≤ detCost22 α R ^ 2 := by
    have hn : ‖c‖ = ((2 * π) ^ 4)⁻¹ * ‖R.detIm‖⁻¹ * (π / j) ^ 2 := by
      simp only [c, cst, norm_mul, norm_inv,
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 * π) ^ 4),
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (π / j) ^ 2)]
    have hdetIm_pos : 0 < ‖R.detIm‖ := norm_pos_iff.2 hdetIm_ne
    have hZd := hZ.2; have hDd := hDr.2
    have hπ : π ≠ 0 := Real.pi_ne_zero
    have hlhs : ‖c‖ ^ 2 * R_cap =
        1 / ((2 * j) ^ 4 * (4 * ‖R.detIm‖ ^ 2 * (Z B).det * (Dr B C).det)) := by
      rw [hn]; dsimp only [R_cap]
      field_simp [hπ, hj0.ne', hdetIm_pos.ne', hZd.ne', hDd.ne']; ring
    have hrhs : detCost22 α R ^ 2 = 1 / ((2 * j) ^ 4 * (detG22 j R) ^ 2) := by
      unfold detCost22
      have h2j : α = 2 * j := by dsimp only [j]; ring
      rw [h2j, show 2 * j / 2 = j by ring]
      field_simp [hj0.ne', hdetG_pos.ne']
    rw [hlhs, hrhs]
    exact one_div_le_one_div_of_le (by positivity)
      (mul_le_mul_of_nonneg_left hdet_low (by positivity))
  have hLg_bound : ∫ X : V4, ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ^ 2 ≤
      detCost22 α R ^ 2 * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by
    have hstep1 := LstarL.integral_norm_sq_le (L4 B C c) (gw j G) hint3
    simp_rw [norm_M4 B C hZ c] at hstep1
    have hpt_le : ∀ q : V4 × V4,
        ‖gw j G q.1‖ * ‖gw j G q.2‖ * (‖c‖ ^ 2 * P4r q.1 q.2) ≤
          (‖c‖ ^ 2 / 2) * (‖gw j G q.1‖ ^ 2 * P4r q.1 q.2 + ‖gw j G q.2‖ ^ 2 * P4r q.1 q.2) := by
      intro q
      have h2 : 2 * (‖gw j G q.1‖ * ‖gw j G q.2‖) ≤ ‖gw j G q.1‖ ^ 2 + ‖gw j G q.2‖ ^ 2 := by
        nlinarith [sq_nonneg (‖gw j G q.1‖ - ‖gw j G q.2‖)]
      nlinarith [mul_nonneg (sq_nonneg ‖c‖) (hP4_nonneg q.1 q.2)]
    have hmaj_int : Integrable (fun q : V4 × V4 ↦
        (‖c‖ ^ 2 / 2) * (‖gw j G q.1‖ ^ 2 * P4r q.1 q.2 + ‖gw j G q.2‖ ^ 2 * P4r q.1 q.2))
        (volume.prod volume) := (hrow1_int.add hrow2_int).const_mul (‖c‖ ^ 2 / 2)
    have hstep2 : ∫ q : V4 × V4, ‖gw j G q.1‖ * ‖gw j G q.2‖ * (‖c‖ ^ 2 * P4r q.1 q.2)
        ∂(volume.prod volume) ≤
        (‖c‖ ^ 2 * R_cap) * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by
      refine (integral_mono_of_nonneg
        (Filter.Eventually.of_forall fun q ↦ by
          have := hP4_nonneg q.1 q.2; positivity) hmaj_int
        (Filter.Eventually.of_forall hpt_le)).trans ?_
      rw [integral_const_mul, integral_add hrow1_int hrow2_int]
      have hi1 : ∫ q : V4 × V4, ‖gw j G q.1‖ ^ 2 * P4r q.1 q.2 ∂(volume.prod volume) ≤
          R_cap * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by
        rw [integral_prod _ hrow1_int]
        simp_rw [integral_const_mul]
        calc ∫ Y : V4, ‖gw j G Y‖ ^ 2 * ∫ Y', P4r Y Y'
            ≤ ∫ Y : V4, ‖gw j G Y‖ ^ 2 * R_cap :=
              integral_mono_of_nonneg
                (Filter.Eventually.of_forall fun Y ↦
                  mul_nonneg (sq_nonneg _) (integral_nonneg fun _ ↦ hP4_nonneg Y _))
                (hGi_gw.mul_const R_cap)
                (Filter.Eventually.of_forall fun Y ↦
                  mul_le_mul_of_nonneg_left (hP4_row Y) (sq_nonneg _))
          _ = R_cap * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by rw [integral_mul_const, mul_comm]
      have hi2 : ∫ q : V4 × V4, ‖gw j G q.2‖ ^ 2 * P4r q.1 q.2 ∂(volume.prod volume) ≤
          R_cap * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by
        rw [integral_prod_symm _ hrow2_int]
        have hswap : ∀ Y', ∫ Y, ‖gw j G Y'‖ ^ 2 * P4r Y Y' = ‖gw j G Y'‖ ^ 2 * ∫ Y, P4r Y' Y :=
          fun Y' ↦ by simp_rw [hP4_symm _ Y']; exact integral_const_mul _ _
        simp_rw [hswap]
        calc ∫ Y' : V4, ‖gw j G Y'‖ ^ 2 * ∫ Y, P4r Y' Y
            ≤ ∫ Y' : V4, ‖gw j G Y'‖ ^ 2 * R_cap :=
              integral_mono_of_nonneg
                (Filter.Eventually.of_forall fun Y' ↦
                  mul_nonneg (sq_nonneg _) (integral_nonneg fun _ ↦ hP4_nonneg Y' _))
                (hGi_gw.mul_const R_cap)
                (Filter.Eventually.of_forall fun Y' ↦
                  mul_le_mul_of_nonneg_left (hP4_row Y') (sq_nonneg _))
          _ = R_cap * ∫ Y : V4, ‖gw j G Y‖ ^ 2 := by rw [integral_mul_const, mul_comm]
      have hadd := add_le_add hi1 hi2
      nlinarith [sq_nonneg ‖c‖]
    exact (hstep1.trans hstep2).trans
      (mul_le_mul_of_nonneg_right hcst_cap (integral_nonneg fun _ ↦ sq_nonneg _))
  -- Cauchy-Schwarz via AM-GM optimization over `t > 0`
  set A_val := ∫ X : V4, ‖gw j F X‖ ^ 2
  set B_val := ∫ X : V4, ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ^ 2
  set G_val := ∫ Y : V4, ‖gw j G Y‖ ^ 2
  have hA0 : 0 ≤ A_val := integral_nonneg fun _ ↦ sq_nonneg _
  have hB0 : 0 ≤ B_val := integral_nonneg fun _ ↦ sq_nonneg _
  have ham : ∀ t : ℝ, 0 < t →
      ∫ X : V4, ‖gw j F X‖ * ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ≤
        (t * A_val + B_val / t) / 2 := by
    intro t ht
    calc ∫ X : V4, ‖gw j F X‖ * ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖
        ≤ ∫ X : V4, (t * ‖gw j F X‖ ^ 2 + ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ^ 2 / t) / 2 :=
          integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ by positivity)
            (((hFi_gw.const_mul t).add (hLg2.div_const t)).div_const 2)
            (Filter.Eventually.of_forall fun _ ↦ mul_le_amgm ht)
      _ = (t * A_val + B_val / t) / 2 := by
          rw [integral_div, integral_add (hFi_gw.const_mul t) (hLg2.div_const t),
            integral_const_mul, integral_div]
  have hcs : ∫ X : V4, ‖gw j F X‖ * ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖ ≤ √(A_val * B_val) := by
    rcases eq_or_lt_of_le (mul_nonneg hA0 hB0) with h0 | hpos
    · rw [← h0, Real.sqrt_zero]
      refine le_of_forall_pos_lt_add fun ε hε ↦ ?_
      rcases mul_eq_zero.mp h0.symm with hAz | hBz
      · have h := ham ((B_val + 1) / ε) (by positivity)
        rw [hAz, mul_zero, zero_add] at h
        have hlt : B_val / ((B_val + 1) / ε) < 2 * ε := by
          rw [div_div_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
        linarith
      · have h := ham (ε / (A_val + 1)) (by positivity)
        rw [hBz, zero_div, add_zero] at h
        have hlt : ε / (A_val + 1) * A_val < 2 * ε := by
          rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
        linarith
    · have hAp : 0 < A_val := by
        by_contra hle; push Not at hle
        rw [le_antisymm hle hA0, zero_mul] at hpos; exact lt_irrefl _ hpos
      have hs : 0 < √(A_val * B_val) := Real.sqrt_pos.2 hpos
      have ht : 0 < √(A_val * B_val) / A_val := div_pos hs hAp
      refine (ham _ ht).trans ?_
      have h1 : √(A_val * B_val) / A_val * A_val = √(A_val * B_val) := div_mul_cancel₀ _ hAp.ne'
      have h2 : B_val / (√(A_val * B_val) / A_val) = √(A_val * B_val) := by
        rw [div_div_eq_mul_div, div_eq_iff hs.ne', mul_comm B_val A_val, Real.mul_self_sqrt hpos.le]
      linarith
  calc ∫ X : V4, ‖gw j F X‖ * ‖∫ Y : V4, L4 B C c X Y * gw j G Y‖
      ≤ √(A_val * B_val) := hcs
    _ ≤ √(A_val * (detCost22 α R ^ 2 * G_val)) :=
        Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_left hLg_bound hA0)
    _ = detCost22 α R * √A_val * √G_val := by
        rw [Real.sqrt_mul hA0, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hdc_nonneg]
        ring

/-! ### 4. Two-by-one rectangular weighted-`L²` Gaussian Schur inequality (`k = 2`) -/

/-- Rectangular `2 × 1` weighted-`L²` admissibility at rate `α = 2 j`: positivity of the three
leading principal minors of `I₃ - (I₃ - α Σ)ᴴ (I₃ - α Σ)`, matching `test(..., k=2, ...)` in
`contours.py`. -/
def Admissible21 (α : ℝ) (a : ℂ × ℂ) : Prop :=
  let g : ℝ := 1 - α
  let p : ℂ := (α : ℂ) * a.1
  let q : ℂ := (α : ℂ) * a.2
  let A : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2 - ‖q‖ ^ 2
  let B : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2
  let C : ℝ := 1 - g ^ 2 - ‖q‖ ^ 2
  let X : ℝ := 2 * g * p.re
  let Y : ℝ := 2 * g * q.re
  let Zc : ℂ := -(conj p * q)
  0 < A ∧ X ^ 2 < A * B ∧
    0 < A * B * C - A * ‖Zc‖ ^ 2 - B * Y ^ 2 - C * X ^ 2 + 2 * X * Y * Zc.re

/-- `3 × 3` block determinant `(1 - j) * (1 - j + j (|a₁|² + |a₂|²))²` for `2 × 1` cross-covariance
`a = (a₁, a₂)`. -/
def detG21 (j : ℝ) (a : ℂ × ℂ) : ℝ :=
  (1 - j) * (1 - j + j * (‖a.1‖ ^ 2 + ‖a.2‖ ^ 2)) ^ 2

/-- Rectangular `2 × 1` weighted-`L²` determinant cost `1 / √(α³ * detG21 (α / 2) a)`. -/
def detCost21 (α : ℝ) (a : ℂ × ℂ) : ℝ :=
  1 / √(α ^ 3 * detG21 (α / 2) a)

def detIm21 (a : ℂ × ℂ) : ℂ := 1 - a.1 ^ 2 - a.2 ^ 2

def Amat21 (a : ℂ × ℂ) : Sym2C :=
  ⟨(1 - a.2 ^ 2) / detIm21 a, (a.1 * a.2) / detIm21 a, (1 - a.1 ^ 2) / detIm21 a⟩

def C21 (a : ℂ × ℂ) : ℂ × ℂ :=
  (a.1 / detIm21 a, a.2 / detIm21 a)

def D21 (a : ℂ × ℂ) : ℂ :=
  (detIm21 a)⁻¹

def Bj21 (a : ℂ × ℂ) (j : ℝ) : Sym2C :=
  ⟨(Amat21 a).a - j, (Amat21 a).b, (Amat21 a).c - j⟩

def Z21 (a : ℂ × ℂ) (j : ℝ) : Sym2R := Z (Bj21 a j)
def W21 (a : ℂ × ℂ) (j : ℝ) : ℝ := (D21 a).re - j
def reC21 (a : ℂ × ℂ) : ℝ × ℝ := ((C21 a).1.re, (C21 a).2.re)
def imC21 (a : ℂ × ℂ) : ℝ × ℝ := ((C21 a).1.im, (C21 a).2.im)
def Kr21 (a : ℂ × ℂ) (j : ℝ) : ℝ := (Z21 a j).det⁻¹ * (Z21 a j).adj.q (reC21 a)
def Ki21 (a : ℂ × ℂ) (j : ℝ) : ℝ := (Z21 a j).det⁻¹ * (Z21 a j).adj.q (imC21 a)
def T21 (a : ℂ × ℂ) (j : ℝ) : ℝ := W21 a j - Kr21 a j
def E21 (a : ℂ × ℂ) (j : ℝ) : ℝ := (Kr21 a j + Ki21 a j) / 2
def B021 (a : ℂ × ℂ) (j : ℝ) : ℝ := T21 a j + E21 a j

def kExp21 (a : ℂ × ℂ) (x : ℝ × ℝ) (v : ℝ) : ℂ :=
  -(Amat21 a).form x x / 2 - D21 a * (v : ℂ) ^ 2 / 2 +
    ((C21 a).1 * (x.1 : ℂ) + (C21 a).2 * (x.2 : ℂ)) * (v : ℂ)

def kHol21 (a : ℂ × ℂ) (x ξ y : ℝ × ℝ) : ℂ :=
  (((2 * π) ^ 3 : ℝ) : ℂ)⁻¹ * (detIm21 a)⁻¹ * cexp (kExp21 a x y.1 + kExp21 a ξ y.2)

abbrev Pt6 := V4 × (ℝ × ℝ)

/-- Holomorphic continuation of `𝔼[conj (F X) * g Y₁]` for `X ∈ ℂ²`, `Y₁ ∈ ℂ` with `2 × 1`
cross-covariance `a = (a₁, a₂)`. -/
def Hhol21 (F : ℂ × ℂ → ℂ) (g : ℂ → ℂ) (a : ℂ × ℂ) : ℂ :=
  ∫ q : Pt6, conj (F (toC2 q.1.1 q.1.2)) * g (toC' q.2) * kHol21 a q.1.1 q.1.2 q.2

private def colMat21 (a : ℂ × ℂ) : Matrix (Fin 2) (Fin 1) ℂ :=
  !![a.1; a.2]

private def equivFin3Sum : Fin 3 ≃ Fin 2 ⊕ Fin 1 where
  toFun i :=
    match i with
    | ⟨0, _⟩ => Sum.inr 0
    | ⟨1, _⟩ => Sum.inl 0
    | ⟨2, _⟩ => Sum.inl 1
  invFun s :=
    match s with
    | Sum.inr _ => 0
    | Sum.inl ⟨0, _⟩ => 1
    | Sum.inl ⟨1, _⟩ => 2
  left_inv i := by fin_cases i <;> rfl
  right_inv s := by rcases s with (i | i) <;> fin_cases i <;> rfl

private lemma pop_posDef_of_admissible21 {α : ℝ} {a : ℂ × ℂ} (h : Admissible21 α a) :
    let A := colMat21 a
    (1 - (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)ᴴ *
      (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)).PosDef := by
  obtain ⟨hA, hAB, hdet⟩ := h
  set g : ℝ := 1 - α
  set p : ℂ := (α : ℂ) * a.1
  set q : ℂ := (α : ℂ) * a.2
  set Ar : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2 - ‖q‖ ^ 2
  set Br : ℝ := 1 - g ^ 2 - ‖p‖ ^ 2
  set Cr : ℝ := 1 - g ^ 2 - ‖q‖ ^ 2
  set Xr : ℝ := 2 * g * p.re
  set Yr : ℝ := 2 * g * q.re
  set Zc : ℂ := -(conj p * q)
  have hQ3 : (!![(Ar : ℂ), (Xr : ℂ), (Yr : ℂ);
      (Xr : ℂ), (Br : ℂ), Zc;
      (Yr : ℂ), conj Zc, (Cr : ℂ)] : Matrix (Fin 3) (Fin 3) ℂ).PosDef := by
    refine posDef_three_by_three_of_minors hA hAB ?_
    rw [Complex.normSq_eq_norm_sq]
    exact hdet
  set A := colMat21 a
  set P := (1 : Matrix (Fin 2 ⊕ Fin 1) (Fin 2 ⊕ Fin 1) ℂ) -
    (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)ᴴ *
      (1 - (α : ℂ) • Matrix.fromBlocks (1 : Matrix (Fin 2) (Fin 2) ℂ) A Aᵀ 1)
  have hsub : P.submatrix equivFin3Sum equivFin3Sum =
      !![(Ar : ℂ), (Xr : ℂ), (Yr : ℂ);
         (Xr : ℂ), (Br : ℂ), Zc;
         (Yr : ℂ), conj Zc, (Cr : ℂ)] := by
    have hnp : ‖p‖ ^ 2 = p.re ^ 2 + p.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    have hnq : ‖q‖ ^ 2 = q.re ^ 2 + q.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    ext i k
    fin_cases i <;> fin_cases k <;>
      (simp only [P, A, colMat21, equivFin3Sum, Ar, Br, Cr, Xr, Yr, Zc, g, p, q, hnp, hnq,
        Matrix.submatrix_apply, Equiv.coe_fn_mk, Matrix.sub_apply, Matrix.one_apply,
        Matrix.mul_apply, Matrix.conjTranspose_apply, Matrix.smul_apply, smul_eq_mul,
        Fintype.sum_sum_type, Fin.sum_univ_two, Fin.sum_univ_one]
       apply Complex.ext <;> simp [sq, Complex.mul_re, Complex.mul_im] <;> ring)
  have hP_sub_pd : (P.submatrix equivFin3Sum equivFin3Sum).PosDef := by rwa [hsub]
  have hback := hP_sub_pd.submatrix equivFin3Sum.symm.injective
  have hid : (P.submatrix equivFin3Sum equivFin3Sum).submatrix equivFin3Sum.symm equivFin3Sum.symm =
      P := by
    ext s t; simp [Matrix.submatrix_apply]
  rwa [hid] at hback

private lemma one_sub_col_mul_Amat21 {a : ℂ × ℂ} (hdet : detIm21 a ≠ 0) :
    (1 - colMat21 a * (colMat21 a)ᵀ) * sym2CMat (Amat21 a) = 1 := by
  have h1 : (1 : Matrix (Fin 2) (Fin 2) ℂ) - colMat21 a * (colMat21 a)ᵀ =
      !![1 - a.1 ^ 2, -(a.1 * a.2); -(a.1 * a.2), 1 - a.2 ^ 2] := by
    ext i k; fin_cases i <;> fin_cases k <;>
      (simp only [colMat21, Matrix.sub_apply, Matrix.one_apply, Matrix.mul_apply,
        Matrix.transpose_apply, Fin.sum_univ_one]
       simp [sq, mul_comm])
  have h2 : sym2CMat (Amat21 a) =
      !![(1 - a.2 ^ 2) / detIm21 a, (a.1 * a.2) / detIm21 a;
         (a.1 * a.2) / detIm21 a, (1 - a.1 ^ 2) / detIm21 a] := rfl
  have hd : 1 - a.1 ^ 2 - a.2 ^ 2 = detIm21 a := rfl
  rw [h1, h2]
  generalize detIm21 a = d at hdet hd ⊢
  ext i k
  fin_cases i <;> fin_cases k
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, ↓reduceIte]
    field_simp [hdet]; rw [← hd]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
    field_simp [hdet]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.zero_eta, Fin.mk_one, Fin.reduceEq, ↓reduceIte]
    field_simp [hdet]; ring
  · simp only [Matrix.mul_apply, Fin.sum_univ_two, Matrix.one_apply, Matrix.of_apply,
      Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
      Fin.mk_one, ↓reduceIte]
    field_simp [hdet]; rw [← hd]; ring

lemma Admissible21.regular_and_det {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {a : ℂ × ℂ} (h : Admissible21 α a) :
    detIm21 a ≠ 0 ∧
      (Z21 a (α / 2)).PD ∧
      0 < T21 a (α / 2) ∧
      detG21 (α / 2) a ≤
        ‖detIm21 a‖ ^ 2 * (Z21 a (α / 2)).det * (W21 a (α / 2) + Ki21 a (α / 2)) := by
  set j := α / 2
  have hj0 : 0 < j := half_pos hα0
  have hj1 : j < 1 := by dsimp only [j]; linarith
  have h2j : 2 * j = α := by dsimp only [j]; ring
  set A : Matrix (Fin 2) (Fin 1) ℂ := colMat21 a
  have hPop := pop_posDef_of_admissible21 h
  rw [← h2j] at hPop
  obtain ⟨hdet_ne, hdet_eq2, hZ_mat_pd, hT_mat_pd, hdet_le⟩ := rect_schur_block A hj0 hj1 hPop
  have hdetIm_eq : (1 - Aᵀ * A).det = detIm21 a := by
    rw [Matrix.det_fin_one]
    simp [A, colMat21, detIm21, Matrix.mul_apply, Fin.sum_univ_two, sq]
    ring
  have ha_det_ne : detIm21 a ≠ 0 := by rwa [← hdetIm_eq]
  have hAAt_det_ne : (1 - A * Aᵀ).det ≠ 0 := by rwa [hdet_eq2]
  have hB00_eq : (1 - A * Aᵀ)⁻¹ = sym2CMat (Amat21 a) := by
    have hmul := one_sub_col_mul_Amat21 ha_det_ne
    calc (1 - A * Aᵀ)⁻¹ = (1 - A * Aᵀ)⁻¹ * ((1 - A * Aᵀ) * sym2CMat (Amat21 a)) := by
          rw [hmul, Matrix.mul_one]
      _ = ((1 - A * Aᵀ)⁻¹ * (1 - A * Aᵀ)) * sym2CMat (Amat21 a) := by rw [← Matrix.mul_assoc]
      _ = sym2CMat (Amat21 a) := by
          rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hAAt_det_ne), Matrix.one_mul]
  have hD00_eq : (1 - Aᵀ * A)⁻¹ = !![D21 a] := by
    have h1 : (1 : Matrix (Fin 1) (Fin 1) ℂ) - Aᵀ * A = !![detIm21 a] := by
      ext i k; fin_cases i; fin_cases k
      simp [A, colMat21, detIm21, Matrix.mul_apply, Fin.sum_univ_two, sq]; ring
    have hmul : ((1 : Matrix (Fin 1) (Fin 1) ℂ) - Aᵀ * A) * !![D21 a] = 1 := by
      rw [h1]
      ext i k; fin_cases i; fin_cases k
      simp [D21, Matrix.mul_apply, mul_inv_cancel₀ ha_det_ne]
    calc (1 - Aᵀ * A)⁻¹ = (1 - Aᵀ * A)⁻¹ * ((1 - Aᵀ * A) * !![D21 a]) := by
          rw [hmul, Matrix.mul_one]
      _ = ((1 - Aᵀ * A)⁻¹ * (1 - Aᵀ * A)) * !![D21 a] := by rw [← Matrix.mul_assoc]
      _ = !![D21 a] := by
          rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hdet_ne), Matrix.one_mul]
  have hC0_eq : (1 - A * Aᵀ)⁻¹ * A = !![(C21 a).1; (C21 a).2] := by
    have hcomm : (1 - A * Aᵀ) * A = A * (1 - Aᵀ * A) := by
      simp [Matrix.sub_mul, Matrix.mul_sub, Matrix.mul_assoc]
    have hBA : (1 - A * Aᵀ)⁻¹ * A = A * (1 - Aᵀ * A)⁻¹ := by
      calc (1 - A * Aᵀ)⁻¹ * A = (1 - A * Aᵀ)⁻¹ * A * ((1 - Aᵀ * A) * (1 - Aᵀ * A)⁻¹) := by
            rw [Matrix.mul_nonsing_inv _ (isUnit_iff_ne_zero.mpr hdet_ne), Matrix.mul_one]
        _ = (1 - A * Aᵀ)⁻¹ * (A * (1 - Aᵀ * A)) * (1 - Aᵀ * A)⁻¹ := by simp only [Matrix.mul_assoc]
        _ = ((1 - A * Aᵀ)⁻¹ * (1 - A * Aᵀ)) * A * (1 - Aᵀ * A)⁻¹ := by
            rw [← hcomm]; simp only [Matrix.mul_assoc]
        _ = A * (1 - Aᵀ * A)⁻¹ := by
            rw [Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.mpr hAAt_det_ne), Matrix.one_mul]
    rw [hBA, hD00_eq]
    ext i k; fin_cases i <;> fin_cases k <;>
      simp [A, colMat21, C21, D21, div_eq_mul_inv, Matrix.mul_apply]
  set ZR : Matrix (Fin 2) (Fin 2) ℝ := reMat (1 - A * Aᵀ)⁻¹ - j • 1
  have hZR_mat : ZR = sym2RMat (Z21 a j) := by
    dsimp only [ZR]
    rw [hB00_eq]
    ext i k; fin_cases i <;> fin_cases k <;>
      simp [reMat, sym2CMat, sym2RMat, Z21, Z, SchurKernel.re, Bj21]
  have hZ_PD : (Z21 a j).PD := PD_of_sym2RMat_posDef (hZR_mat ▸ hZ_mat_pd)
  have hZR_det : ZR.det = (Z21 a j).det := by
    rw [hZR_mat, sym2RMat, Matrix.det_fin_two]; simp [Sym2R.det, sq]
  have hZR_inv : ZR⁻¹ = sym2RMat (Sym2R.smul (Z21 a j).det⁻¹ (Z21 a j).adj) := by
    rw [hZR_mat]; exact sym2RMat_inv hZ_PD.2.ne'
  have hWR_mat : reMat (1 - Aᵀ * A)⁻¹ - j • (1 : Matrix (Fin 1) (Fin 1) ℝ) = !![W21 a j] := by
    rw [hD00_eq]; ext i k; fin_cases i; fin_cases k; simp [reMat, W21]
  have hTR_mat :
      (reMat (1 - Aᵀ * A)⁻¹ - j • 1) - (reMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          reMat ((1 - A * Aᵀ)⁻¹ * A) = !![T21 a j] := by
    rw [hWR_mat, hZR_inv, hC0_eq]
    ext i k; fin_cases i; fin_cases k
    simp [reMat, sym2RMat, T21, Kr21, reC21, Sym2R.smul, Sym2R.adj, q, bil,
      Matrix.mul_apply, Fin.sum_univ_two]
    ring
  have hT_pos : 0 < T21 a j := by
    have hpd1 : (ofRealMat !![T21 a j]).PosDef := by rwa [← hTR_mat]
    have hd0 := hpd1.diag_pos (i := (0 : Fin 1))
    simpa [ofRealMat] using (Complex.pos_iff.mp hd0).1
  have hWKi_mat :
      (reMat (1 - Aᵀ * A)⁻¹ - j • 1) + (imMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          imMat ((1 - A * Aᵀ)⁻¹ * A) = !![W21 a j + Ki21 a j] := by
    rw [hWR_mat, hZR_inv, hC0_eq]
    ext i k; fin_cases i; fin_cases k
    simp [imMat, sym2RMat, Ki21, imC21, Sym2R.smul, Sym2R.adj, q, bil,
      Matrix.mul_apply, Fin.sum_univ_two]
    ring
  have hWKi_det :
      ((reMat (1 - Aᵀ * A)⁻¹ - j • 1) + (imMat ((1 - A * Aᵀ)⁻¹ * A))ᵀ * ZR⁻¹ *
          imMat ((1 - A * Aᵀ)⁻¹ * A)).det = W21 a j + Ki21 a j := by
    rw [hWKi_mat, Matrix.det_fin_one]; simp
  set S3 : Matrix (Fin 2 ⊕ Fin 1) (Fin 2 ⊕ Fin 1) ℂ := Matrix.fromBlocks 0 A Aᵀ 0
  set G3 : Matrix (Fin 2 ⊕ Fin 1) (Fin 2 ⊕ Fin 1) ℂ :=
    ((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (S3 * S3ᴴ)
  have hG3_det : G3.det.re = detG21 j a := by
    have hSS : S3 * S3ᴴ = Matrix.fromBlocks (A * Aᴴ) 0 0 (Aᵀ * (Aᵀ)ᴴ) := by
      dsimp only [S3]
      rw [Matrix.fromBlocks_conjTranspose, Matrix.fromBlocks_multiply]
      simp [Matrix.conjTranspose_zero]
    have hG_blk : G3 = Matrix.fromBlocks
        (((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (A * Aᴴ)) 0 0
        (((1 - j : ℝ) : ℂ) • 1 + (j : ℂ) • (Aᵀ * (Aᵀ)ᴴ)) := by
      dsimp only [G3]
      rw [hSS, ← Matrix.fromBlocks_one]
      ext (i | i) (k | k)
      · by_cases hik : i = k <;> simp [hik]
      · simp
      · simp
      · by_cases hik : i = k <;> simp [hik]
    rw [hG_blk, Matrix.det_fromBlocks_zero₁₂]
    have hn1 : ‖a.1‖ ^ 2 = a.1.re ^ 2 + a.1.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    have hn2 : ‖a.2‖ ^ 2 = a.2.re ^ 2 + a.2.im ^ 2 := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
    have hB11 : (((1 - j : ℝ) : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) + (j : ℂ) • (A * Aᴴ)).det =
        (((1 - j) * (1 - j + j * (‖a.1‖ ^ 2 + ‖a.2‖ ^ 2)) : ℝ) : ℂ) := by
      rw [Matrix.det_fin_two]
      simp only [A, colMat21, hn1, hn2, Matrix.add_apply, Matrix.smul_apply, Matrix.one_apply,
        Matrix.mul_apply, Matrix.conjTranspose_apply, Fin.sum_univ_one, Matrix.of_apply,
        Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_fin_one, Fin.isValue,
        Fin.reduceEq, ↓reduceIte, smul_eq_mul]
      apply Complex.ext <;> simp [sq, Complex.mul_re, Complex.mul_im] <;> ring
    have hB22 : (((1 - j : ℝ) : ℂ) • (1 : Matrix (Fin 1) (Fin 1) ℂ) +
        (j : ℂ) • (Aᵀ * (Aᵀ)ᴴ)).det =
        (((1 - j + j * (‖a.1‖ ^ 2 + ‖a.2‖ ^ 2)) : ℝ) : ℂ) := by
      rw [Matrix.det_fin_one, hn1, hn2]
      apply Complex.ext <;>
        simp [A, colMat21, Matrix.mul_apply, Fin.sum_univ_two, sq] <;> ring
    rw [hB11, hB22, ← Complex.ofReal_mul, Complex.ofReal_re]
    unfold detG21; ring
  rw [hdetIm_eq, hZR_det, hWKi_det, hG3_det] at hdet_le
  exact ⟨ha_det_ne, hZ_PD, hT_pos, hdet_le⟩

lemma Admissible21.det_lower {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {a : ℂ × ℂ} (h : Admissible21 α a) :
    detG21 (α / 2) a ≤
      2 * ‖detIm21 a‖ ^ 2 * (Z21 a (α / 2)).det * B021 a (α / 2) := by
  obtain ⟨-, hZ, hT, hdet⟩ := h.regular_and_det hα0 hα2
  set j := α / 2
  have h2B : 2 * B021 a j = (W21 a j + Ki21 a j) + T21 a j := by
    unfold B021 E21 T21; ring
  have hle : W21 a j + Ki21 a j ≤ 2 * B021 a j := by linarith
  calc detG21 j a
      ≤ ‖detIm21 a‖ ^ 2 * (Z21 a j).det * (W21 a j + Ki21 a j) := hdet
    _ ≤ ‖detIm21 a‖ ^ 2 * (Z21 a j).det * (2 * B021 a j) :=
        mul_le_mul_of_nonneg_left hle (mul_nonneg (sq_nonneg _) hZ.2.le)
    _ = 2 * ‖detIm21 a‖ ^ 2 * (Z21 a j).det * B021 a j := by ring

/-! ### 5. Analytic `L*L` and Schur row bound for `Hhol21` -/

def cst21 (a : ℂ × ℂ) (j : ℝ) : ℂ :=
  (((2 * π) ^ 3 : ℝ) : ℂ)⁻¹ * (detIm21 a)⁻¹ * (((π / j) * √(π / j) : ℝ) : ℂ)

def L21s (a : ℂ × ℂ) (j : ℝ) (x : ℝ × ℝ) (v : ℝ) : ℂ :=
  cexp (-(Bj21 a j).form x x / 2 - (D21 a - (j : ℂ)) * (v : ℂ) ^ 2 / 2 +
    ((C21 a).1 * (x.1 : ℂ) + (C21 a).2 * (x.2 : ℂ)) * (v : ℂ))

def L21 (a : ℂ × ℂ) (j : ℝ) (X : V4) (y : ℝ × ℝ) : ℂ :=
  cst21 a j * (L21s a j X.1 y.1 * L21s a j X.2 y.2)

lemma kHol21_eq (a : ℂ × ℂ) {j : ℝ} (hj : 0 < j) (X : V4) (y : ℝ × ℝ) :
    kHol21 a X.1 X.2 y = (phih j X : ℂ) * L21 a j X y * (phi1 j y : ℂ) := by
  have hj' : (j : ℂ) ≠ 0 := by exact_mod_cast hj.ne'
  have hπ : (π : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
  have hsq : (((π / j) * √(π / j) : ℝ) : ℂ) * ((j / π : ℝ) : ℂ) * ((√(j / π) : ℝ) : ℂ) = 1 := by
    rw [← Complex.ofReal_mul, ← Complex.ofReal_mul]
    have h1 : √(π / j) * √(j / π) = 1 := by
      rw [← Real.sqrt_mul (by positivity),
        show (π / j) * (j / π) = 1 by field_simp [hj.ne', Real.pi_ne_zero], Real.sqrt_one]
    have h2 : (π / j) * √(π / j) * (j / π) * √(j / π) =
        ((π / j) * (j / π)) * (√(π / j) * √(j / π)) := by ring
    rw [h2, h1, mul_one, show (π / j) * (j / π) = 1 by field_simp [hj.ne', Real.pi_ne_zero],
      Complex.ofReal_one]
  simp only [kHol21, kExp21, phih, phi1, L21, L21s, cst21, Bj21, Sym2C.form]
  push_cast
  have hexp :
      (-(Amat21 a).a * ↑X.1.1 * ↑X.1.1 - (Amat21 a).b * (↑X.1.1 * ↑X.1.2 + ↑X.1.2 * ↑X.1.1) -
            (Amat21 a).c * ↑X.1.2 * ↑X.1.2) / 2 - D21 a * ↑y.1 ^ 2 / 2 +
          ((C21 a).1 * ↑X.1.1 + (C21 a).2 * ↑X.1.2) * ↑y.1 +
        ((-(Amat21 a).a * ↑X.2.1 * ↑X.2.1 - (Amat21 a).b * (↑X.2.1 * ↑X.2.2 + ↑X.2.2 * ↑X.2.1) -
            (Amat21 a).c * ↑X.2.2 * ↑X.2.2) / 2 - D21 a * ↑y.2 ^ 2 / 2 +
          ((C21 a).1 * ↑X.2.1 + (C21 a).2 * ↑X.2.2) * ↑y.2) =
      (-(↑j * (↑X.1.1 ^ 2 + ↑X.1.2 ^ 2 + ↑X.2.1 ^ 2 + ↑X.2.2 ^ 2)) / 2) +
        (-(((Amat21 a).a - ↑j) * ↑X.1.1 * ↑X.1.1 +
              (Amat21 a).b * (↑X.1.1 * ↑X.1.2 + ↑X.1.2 * ↑X.1.1) +
              ((Amat21 a).c - ↑j) * ↑X.1.2 * ↑X.1.2) / 2 -
            (D21 a - ↑j) * ↑y.1 ^ 2 / 2 +
            ((C21 a).1 * ↑X.1.1 + (C21 a).2 * ↑X.1.2) * ↑y.1) +
        (-(((Amat21 a).a - ↑j) * ↑X.2.1 * ↑X.2.1 +
              (Amat21 a).b * (↑X.2.1 * ↑X.2.2 + ↑X.2.2 * ↑X.2.1) +
              ((Amat21 a).c - ↑j) * ↑X.2.2 * ↑X.2.2) / 2 -
            (D21 a - ↑j) * ↑y.2 ^ 2 / 2 +
            ((C21 a).1 * ↑X.2.1 + (C21 a).2 * ↑X.2.2) * ↑y.2) +
        (-↑j * (↑y.1 ^ 2 + ↑y.2 ^ 2) / 2) := by
    ring
  -- Rewrite LHS `-(...) / 2` to match `kExp21`
  have hk1 : ∀ (u1 u2 v0 : ℝ),
      -((Amat21 a).a * ↑u1 * ↑u1 + (Amat21 a).b * (↑u1 * ↑u2 + ↑u2 * ↑u1) +
          (Amat21 a).c * ↑u2 * ↑u2) / 2 - D21 a * ↑v0 ^ 2 / 2 +
        ((C21 a).1 * ↑u1 + (C21 a).2 * ↑u2) * ↑v0 =
      (-(Amat21 a).a * ↑u1 * ↑u1 - (Amat21 a).b * (↑u1 * ↑u2 + ↑u2 * ↑u1) -
          (Amat21 a).c * ↑u2 * ↑u2) / 2 - D21 a * ↑v0 ^ 2 / 2 +
        ((C21 a).1 * ↑u1 + (C21 a).2 * ↑u2) * ↑v0 := fun _ _ _ ↦ by ring
  rw [hk1 X.1.1 X.1.2 y.1, hk1 X.2.1 X.2.2 y.2, hexp,
    Complex.exp_add, Complex.exp_add, Complex.exp_add]
  have hpre : (((2 : ℂ) * ↑π) ^ 3)⁻¹ * (detIm21 a)⁻¹ =
      (((2 : ℂ) * ↑π) ^ 3)⁻¹ * (detIm21 a)⁻¹ *
        (↑π / ↑j * ↑√(π / j) * (↑j / ↑π) * ↑√(j / π)) := by
    have hs : (↑π / ↑j * ↑√(π / j) : ℂ) * (↑j / ↑π) * ↑√(j / π) = 1 := by
      simpa using hsq
    rw [show (↑π / ↑j * ↑√(π / j) * (↑j / ↑π) * ↑√(j / π) : ℂ) = 1 from hs, mul_one]
  conv_lhs => rw [hpre]
  ring

lemma Hhol21_eq (a : ℂ × ℂ) {j : ℝ} (hj : 0 < j) (F : ℂ × ℂ → ℂ) (g : ℂ → ℂ) :
    Hhol21 F g a =
      ∫ q : Pt6, conj (gw j F q.1) * (L21 a j q.1 q.2 * gw1 j g q.2) := by
  unfold Hhol21
  refine congrArg (integral _) (funext fun q ↦ ?_)
  rw [kHol21_eq a hj q.1 q.2]
  simp only [gw, gw1, map_mul, Complex.conj_ofReal]
  ring

def P21s (a : ℂ × ℂ) (j : ℝ) (v v' : ℝ) : ℝ :=
  (π / √(Z21 a j).det) * Real.exp (-B021 a j * (v ^ 2 + v' ^ 2) / 2 + E21 a j * v * v')

lemma P21s_nonneg (a : ℂ × ℂ) (j : ℝ) (v v' : ℝ) : 0 ≤ P21s a j v v' := by
  unfold P21s; positivity

lemma norm_M21s (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (v v' : ℝ) :
    ‖∫ x : ℝ × ℝ, conj (L21s a j x v) * L21s a j x v'‖ = P21s a j v v' := by
  set B := Bj21 a j
  have heq : ∀ x : ℝ × ℝ, conj (L21s a j x v) * L21s a j x v' =
      Gauss2.g (2 * B.a.re) (2 * B.b.re) (2 * B.c.re)
        (conj (C21 a).1 * (v : ℂ) + (C21 a).1 * (v' : ℂ))
        (conj (C21 a).2 * (v : ℂ) + (C21 a).2 * (v' : ℂ)) x *
      cexp (-(conj (D21 a) - (j : ℂ)) * (v : ℂ) ^ 2 / 2 -
        (D21 a - (j : ℂ)) * (v' : ℂ) ^ 2 / 2) := fun x ↦ by
    simp only [L21s, B, Gauss2.g, ← Complex.exp_conj, ← Complex.exp_add, Sym2C.form]
    congr 1
    simp only [map_add, map_sub, map_neg, map_mul, map_pow, map_div₀, Complex.conj_ofReal,
      map_ofNat]
    have ha : (B.a : ℂ) + conj B.a = 2 * (B.a.re : ℂ) := by rw [Complex.add_conj]; push_cast; ring
    have hb : (B.b : ℂ) + conj B.b = 2 * (B.b.re : ℂ) := by rw [Complex.add_conj]; push_cast; ring
    have hc : (B.c : ℂ) + conj B.c = 2 * (B.c.re : ℂ) := by rw [Complex.add_conj]; push_cast; ring
    push_cast
    linear_combination (-(x.1 : ℂ) ^ 2 / 2) * ha + (-(x.1 : ℂ) * x.2) * hb +
      (-(x.2 : ℂ) ^ 2 / 2) * hc
  obtain ⟨ha, hd⟩ := hZ
  have hd_ne : (Z21 a j).det ≠ 0 := hd.ne'
  simp only [Z21, Z, SchurKernel.re, Sym2R.det] at ha hd
  simp_rw [heq]
  rw [integral_mul_const, Gauss2.integral_g (by linarith) (by nlinarith)]
  have h4 : (2 * B.a.re) * (2 * B.c.re) - (2 * B.b.re) ^ 2 = 4 * (Z21 a j).det := by
    simp only [Z21, Z, SchurKernel.re, Sym2R.det]; ring
  rw [h4, show √(4 * (Z21 a j).det) = 2 * √(Z21 a j).det by
    rw [Real.sqrt_mul (by norm_num), show √(4 : ℝ) = 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]]
  have hpre : (2 * π / (2 * √(Z21 a j).det) : ℝ) = π / √(Z21 a j).det := by ring
  rw [hpre, norm_mul, norm_mul, Complex.norm_of_nonneg (by positivity),
    Complex.norm_exp, Complex.norm_exp, mul_assoc, ← Real.exp_add]
  unfold P21s
  congr 2
  have hden : (2 : ℂ) * ((2 * B.a.re : ℂ) * (2 * B.c.re : ℂ) - (2 * B.b.re : ℂ) ^ 2) =
      ((8 * (Z21 a j).det : ℝ) : ℂ) := by
    exact_mod_cast (by rw [h4]; ring :
      2 * (2 * B.a.re * (2 * B.c.re) - (2 * B.b.re) ^ 2) = 8 * (Z21 a j).det)
  have hden' : (2 : ℂ) * (↑(2 * B.a.re) * ↑(2 * B.c.re) - ↑(2 * B.b.re) ^ 2) =
      ((8 * (Z21 a j).det : ℝ) : ℂ) := by
    push_cast; simpa using hden
  rw [hden', Complex.div_ofReal_re]
  simp only [B021, T21, E21, W21, Kr21, Ki21]
  generalize (Z21 a j).det = d at hd_ne ⊢
  simp [reC21, imC21, Z21, Z, SchurKernel.re, B, q, bil, Sym2R.adj, sq]
  field_simp [hd_ne]
  ring

lemma norm_M21 (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (y y' : ℝ × ℝ) :
    ‖∫ X : V4, conj (L21 a j X y) * L21 a j X y'‖ =
      ‖cst21 a j‖ ^ 2 * (P21s a j y.1 y'.1 * P21s a j y.2 y'.2) := by
  have he : ∀ X : V4, conj (L21 a j X y) * L21 a j X y' =
      ((‖cst21 a j‖ ^ 2 : ℝ) : ℂ) *
        ((conj (L21s a j X.1 y.1) * L21s a j X.1 y'.1) *
          (conj (L21s a j X.2 y.2) * L21s a j X.2 y'.2)) := fun X ↦ by
    simp only [L21, map_mul]
    rw [show ((‖cst21 a j‖ ^ 2 : ℝ) : ℂ) = conj (cst21 a j) * cst21 a j by
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]]
    ring
  simp_rw [he]
  rw [integral_const_mul, Measure.volume_eq_prod,
    integral_prod_mul (fun x : ℝ × ℝ ↦ conj (L21s a j x y.1) * L21s a j x y'.1)
      (fun ξ : ℝ × ℝ ↦ conj (L21s a j ξ y.2) * L21s a j ξ y'.2),
    norm_mul, norm_mul, norm_M21s a hZ, norm_M21s a hZ,
    Complex.norm_of_nonneg (sq_nonneg _)]

lemma E21_nonneg {a : ℂ × ℂ} {j : ℝ} (hZ : (Z21 a j).PD) : 0 ≤ E21 a j := by
  have hA := adj_PD hZ
  have h1 := q_nonneg_of_PD hA (reC21 a)
  have h2 := q_nonneg_of_PD hA (imC21 a)
  have hd := hZ.2
  unfold E21 Kr21 Ki21
  positivity

private lemma P21s_le_shift (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (hT : 0 < T21 a j)
    (v v' : ℝ) :
    P21s a j v v' ≤
      (π / √(Z21 a j).det) * Real.exp (-(B021 a j / 2) * (v' - E21 a j / B021 a j * v) ^ 2) := by
  have hE : 0 ≤ E21 a j := E21_nonneg hZ
  have hB : 0 < B021 a j := by unfold B021; linarith
  unfold P21s
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (by positivity)
  have hdiff : -(B021 a j / 2) * (v' - E21 a j / B021 a j * v) ^ 2 -
      (-B021 a j * (v ^ 2 + v' ^ 2) / 2 + E21 a j * v * v') =
      ((B021 a j - E21 a j) * (B021 a j + E21 a j)) / (2 * B021 a j) * v ^ 2 := by
    field_simp [hB.ne']; ring
  have hTB : B021 a j - E21 a j = T21 a j := by unfold B021; ring
  have hnn : 0 ≤ ((B021 a j - E21 a j) * (B021 a j + E21 a j)) / (2 * B021 a j) * v ^ 2 := by
    rw [hTB]; positivity
  linarith

private lemma integrable_P21s_right (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (hT : 0 < T21 a j)
    (v : ℝ) :
    Integrable (fun v' : ℝ ↦ P21s a j v v') := by
  have hE : 0 ≤ E21 a j := E21_nonneg hZ
  have hB : 0 < B021 a j := by unfold B021; linarith
  have hg : Integrable (fun u : ℝ ↦ Real.exp (-(B021 a j / 2) * u ^ 2)) :=
    integrable_exp_neg_mul_sq (by positivity)
  have hsh := (hg.comp_sub_right (E21 a j / B021 a j * v)).const_mul (π / √(Z21 a j).det)
  refine hsh.mono' (Continuous.aestronglyMeasurable (by unfold P21s; fun_prop))
    (Filter.Eventually.of_forall fun v' ↦ ?_)
  rw [Real.norm_of_nonneg (P21s_nonneg a j v v')]
  exact P21s_le_shift a hZ hT v v'

private lemma integral_P21s_right_le (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (hT : 0 < T21 a j)
    (v : ℝ) :
    ∫ v' : ℝ, P21s a j v v' ≤ (π / √(Z21 a j).det) * √(2 * π / B021 a j) := by
  have hE : 0 ≤ E21 a j := E21_nonneg hZ
  have hB : 0 < B021 a j := by unfold B021; linarith
  have hg : Integrable (fun u : ℝ ↦ Real.exp (-(B021 a j / 2) * u ^ 2)) :=
    integrable_exp_neg_mul_sq (by positivity)
  have hsh := (hg.comp_sub_right (E21 a j / B021 a j * v)).const_mul (π / √(Z21 a j).det)
  refine (integral_mono (integrable_P21s_right a hZ hT v) hsh (P21s_le_shift a hZ hT v)).trans ?_
  rw [integral_const_mul]
  change (π / √(Z21 a j).det) *
      ∫ v' : ℝ, (fun u : ℝ ↦ Real.exp (-(B021 a j / 2) * u ^ 2))
        (v' - E21 a j / B021 a j * v) ≤ _
  rw [integral_sub_right_eq_self (fun u : ℝ ↦ Real.exp (-(B021 a j / 2) * u ^ 2)),
    integral_gaussian (B021 a j / 2), show π / (B021 a j / 2) = 2 * π / B021 a j by ring]

private lemma norm_L21s (a : ℂ × ℂ) (j : ℝ) (x : ℝ × ℝ) (v : ℝ) :
    ‖L21s a j x v‖ =
      Real.exp (-(Z21 a j).q x / 2 - W21 a j * v ^ 2 / 2 +
        ((reC21 a).1 * x.1 + (reC21 a).2 * x.2) * v) := by
  rw [L21s, Complex.norm_exp]
  congr 1
  simp [Sym2C.form, Z21, Z, SchurKernel.re, W21, reC21, q, bil, sq]

private lemma norm_L21s_mul_eq (a : ℂ × ℂ) (j : ℝ) (v v' : ℝ) (x : ℝ × ℝ) :
    ‖L21s a j x v‖ * ‖L21s a j x v'‖ =
      Real.exp (-W21 a j * (v ^ 2 + v' ^ 2) / 2) *
        Gauss2.gR (2 * (Z21 a j).a) (2 * (Z21 a j).b) (2 * (Z21 a j).c)
          ((reC21 a).1 * (v + v')) ((reC21 a).2 * (v + v')) x := by
  rw [norm_L21s, norm_L21s, ← Real.exp_add, Gauss2.gR, ← Real.exp_add]
  congr 1; simp only [q, bil]; ring

private lemma integrable_norm_L21s_mul (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (v v' : ℝ) :
    Integrable (fun x : ℝ × ℝ ↦ ‖L21s a j x v‖ * ‖L21s a j x v'‖) := by
  obtain ⟨ha, hd⟩ := hZ
  simp_rw [norm_L21s_mul_eq]
  refine (Gauss2.integrable_gR (by linarith) ?_ _ _).const_mul _
  simp only [Sym2R.det] at hd; nlinarith

def Qabs21 (a : ℂ × ℂ) (j : ℝ) (v v' : ℝ) : ℝ :=
  (π / √(Z21 a j).det) * Real.exp (-T21 a j * (v + v') ^ 2 / 4 - W21 a j * (v - v') ^ 2 / 4)

lemma Qabs21_nonneg (a : ℂ × ℂ) (j : ℝ) (v v' : ℝ) : 0 ≤ Qabs21 a j v v' := by
  unfold Qabs21; positivity

private lemma integral_norm_L21s_mul (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (v v' : ℝ) :
    ∫ x : ℝ × ℝ, ‖L21s a j x v‖ * ‖L21s a j x v'‖ = Qabs21 a j v v' := by
  have ha := hZ.1; have hd := hZ.2
  simp_rw [norm_L21s_mul_eq]
  rw [integral_const_mul,
    Gauss2.integral_gR (by linarith) (by simp only [Sym2R.det] at hd; nlinarith)]
  have h4 : 2 * (Z21 a j).a * (2 * (Z21 a j).c) - (2 * (Z21 a j).b) ^ 2 = 4 * (Z21 a j).det := by
    simp only [Sym2R.det]; ring
  rw [h4, show √(4 * (Z21 a j).det) = 2 * √(Z21 a j).det by
    rw [Real.sqrt_mul (by norm_num), show √(4 : ℝ) = 2 by
      rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]]
  have hc : (2 * π / (2 * √(Z21 a j).det) : ℝ) = π / √(Z21 a j).det := by ring
  rw [hc]
  have hpre : Real.exp (-W21 a j * (v ^ 2 + v' ^ 2) / 2) *
      (π / √(Z21 a j).det *
        Real.exp ((2 * (Z21 a j).c * ((reC21 a).1 * (v + v')) ^ 2 -
            2 * (2 * (Z21 a j).b) * ((reC21 a).1 * (v + v')) * ((reC21 a).2 * (v + v')) +
            2 * (Z21 a j).a * ((reC21 a).2 * (v + v')) ^ 2) / (2 * (4 * (Z21 a j).det)))) =
      (π / √(Z21 a j).det) *
        Real.exp (-W21 a j * (v ^ 2 + v' ^ 2) / 2 +
          (2 * (Z21 a j).c * ((reC21 a).1 * (v + v')) ^ 2 -
            2 * (2 * (Z21 a j).b) * ((reC21 a).1 * (v + v')) * ((reC21 a).2 * (v + v')) +
            2 * (Z21 a j).a * ((reC21 a).2 * (v + v')) ^ 2) / (8 * (Z21 a j).det)) := by
    have h24 : (2 : ℝ) * (4 * (Z21 a j).det) = 8 * (Z21 a j).det := by ring
    rw [h24, Real.exp_add]; ring
  rw [hpre]
  unfold Qabs21
  congr 2
  unfold T21 Kr21
  simp only [q, bil, Sym2R.adj]
  field_simp [hd.ne']; ring

private lemma lintegral_Qabs21_le (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (hT : 0 < T21 a j)
    (v : ℝ) :
    ∫⁻ v' : ℝ, ENNReal.ofReal (Qabs21 a j v v') ≤
      ENNReal.ofReal ((π / √(Z21 a j).det) * √(2 * π / T21 a j)) := by
  have hle : ∀ v' : ℝ, Qabs21 a j v v' ≤
      (π / √(Z21 a j).det) * Real.exp (-(T21 a j / 2) * v' ^ 2) := fun v' ↦ by
    unfold Qabs21
    refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) (by positivity)
    have hKr0 : 0 ≤ Kr21 a j :=
      mul_nonneg (inv_pos.2 hZ.2).le (q_nonneg_of_PD (adj_PD hZ) _)
    have hTW : T21 a j ≤ W21 a j := by unfold T21; linarith
    nlinarith [sq_nonneg (v - v'), sq_nonneg v, hT]
  have hg : Integrable (fun v' : ℝ ↦
      (π / √(Z21 a j).det) * Real.exp (-(T21 a j / 2) * v' ^ 2)) :=
    (integrable_exp_neg_mul_sq (by positivity)).const_mul _
  calc ∫⁻ v' : ℝ, ENNReal.ofReal (Qabs21 a j v v')
      ≤ ∫⁻ v' : ℝ, ENNReal.ofReal ((π / √(Z21 a j).det) * Real.exp (-(T21 a j / 2) * v' ^ 2)) :=
        lintegral_mono fun v' ↦ ENNReal.ofReal_le_ofReal (hle v')
    _ = ENNReal.ofReal (∫ v' : ℝ, (π / √(Z21 a j).det) * Real.exp (-(T21 a j / 2) * v' ^ 2)) :=
        (ofReal_integral_eq_lintegral_ofReal hg
          (Filter.Eventually.of_forall fun _ ↦ by positivity)).symm
    _ = ENNReal.ofReal ((π / √(Z21 a j).det) * √(2 * π / T21 a j)) := by
        congr 1
        rw [integral_const_mul, integral_gaussian (T21 a j / 2),
          show π / (T21 a j / 2) = 2 * π / T21 a j by ring]

lemma integrable_tri21 (a : ℂ × ℂ) {j : ℝ} (hZ : (Z21 a j).PD) (hT : 0 < T21 a j)
    {g : ℂ → ℂ} (hgm : Measurable g) (hg2 : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2)) :
    Integrable (LstarL.tri (L21 a j) (gw1 j g))
      ((volume : Measure V4).prod
        ((volume : Measure (ℝ × ℝ)).prod (volume : Measure (ℝ × ℝ)))) := by
  have hgwm : Measurable (gw1 j g) :=
    (hgm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hLc : Continuous fun p : V4 × (ℝ × ℝ) ↦ L21 a j p.1 p.2 := by
    unfold L21 L21s Sym2C.form; fun_prop
  have htrim : Measurable (LstarL.tri (L21 a j) (gw1 j g)) := by
    unfold LstarL.tri
    have hm1 : Measurable fun p : V4 × ((ℝ × ℝ) × (ℝ × ℝ)) ↦
        L21 a j p.1 p.2.1 * gw1 j g p.2.1 :=
      (hLc.measurable.comp (measurable_fst.prodMk (measurable_fst.comp measurable_snd))).mul
        (hgwm.comp (measurable_fst.comp measurable_snd))
    have hm2 : Measurable fun p : V4 × ((ℝ × ℝ) × (ℝ × ℝ)) ↦
        L21 a j p.1 p.2.2 * gw1 j g p.2.2 :=
      (hLc.measurable.comp (measurable_fst.prodMk (measurable_snd.comp measurable_snd))).mul
        (hgwm.comp (measurable_snd.comp measurable_snd))
    exact (Complex.continuous_conj.measurable.comp hm1).mul hm2
  rw [Integrable, and_iff_right htrim.aestronglyMeasurable, HasFiniteIntegral]
  rw [lintegral_prod_symm _ htrim.eNorm.aemeasurable]
  set K : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ Qabs21 a j y.1 y'.1 * Qabs21 a j y.2 y'.2
  have hK_nonneg : ∀ y y', 0 ≤ K y y' := fun _ _ ↦
    mul_nonneg (Qabs21_nonneg _ _ _ _) (Qabs21_nonneg _ _ _ _)
  have hK_symm : ∀ y y', K y y' = K y' y := fun y y' ↦ by
    simp only [K, Qabs21]; congr 1 <;> congr 2 <;> ring
  have hinner_X : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      (∫⁻ X : V4, ‖LstarL.tri (L21 a j) (gw1 j g) (X, q)‖ₑ) =
        ENNReal.ofReal (‖cst21 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
          ENNReal.ofReal (K q.1 q.2) := by
    intro q
    have hpt : ∀ X : V4,
        ‖LstarL.tri (L21 a j) (gw1 j g) (X, q)‖ₑ =
          ENNReal.ofReal (‖cst21 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
            ENNReal.ofReal ((‖L21s a j X.1 q.1.1‖ * ‖L21s a j X.1 q.2.1‖) *
              (‖L21s a j X.2 q.1.2‖ * ‖L21s a j X.2 q.2.2‖)) := by
      intro X
      rw [← ofReal_norm, ← ENNReal.ofReal_mul (by positivity)]
      congr 1
      simp only [LstarL.tri, L21, norm_mul, Complex.norm_conj]
      ring
    simp_rw [hpt]
    rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    congr 1
    have hi1 := integrable_norm_L21s_mul a hZ q.1.1 q.2.1
    have hi2 := integrable_norm_L21s_mul a hZ q.1.2 q.2.2
    have hip := hi1.mul_prod hi2
    rw [Measure.volume_eq_prod,
      ← ofReal_integral_eq_lintegral_ofReal hip
        (Filter.Eventually.of_forall fun _ ↦ by positivity),
      integral_prod_mul (fun x : ℝ × ℝ ↦ ‖L21s a j x q.1.1‖ * ‖L21s a j x q.2.1‖)
        (fun ξ : ℝ × ℝ ↦ ‖L21s a j ξ q.1.2‖ * ‖L21s a j ξ q.2.2‖),
      integral_norm_L21s_mul a hZ, integral_norm_L21s_mul a hZ]
  simp_rw [hinner_X]
  set C_row := ((π / √(Z21 a j).det) * √(2 * π / T21 a j)) ^ 2
  have hKrow : ∀ y : ℝ × ℝ, ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (K y y') ≤ ENNReal.ofReal C_row := by
    intro y
    have hm1 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs21 a j y.1 v') :=
      Continuous.measurable (by unfold Qabs21; fun_prop) |>.ennreal_ofReal
    have hm2 : Measurable fun v' : ℝ ↦ ENNReal.ofReal (Qabs21 a j y.2 v') :=
      Continuous.measurable (by unfold Qabs21; fun_prop) |>.ennreal_ofReal
    have hsp : ∀ y' : ℝ × ℝ,
        ENNReal.ofReal (K y y') =
          ENNReal.ofReal (Qabs21 a j y.1 y'.1) * ENNReal.ofReal (Qabs21 a j y.2 y'.2) :=
      fun y' ↦ ENNReal.ofReal_mul (Qabs21_nonneg a j y.1 y'.1)
    simp_rw [hsp]
    rw [Measure.volume_eq_prod, lintegral_prod_mul hm1.aemeasurable hm2.aemeasurable]
    refine (mul_le_mul' (lintegral_Qabs21_le a hZ hT y.1)
      (lintegral_Qabs21_le a hZ hT y.2)).trans ?_
    rw [← ENNReal.ofReal_mul (by positivity), ← sq]
  have hKm : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ K q.1 q.2 :=
    Continuous.measurable (by unfold K Qabs21; fun_prop)
  have hamgm : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖cst21 a j‖ ^ 2 * ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) *
        ENNReal.ofReal (K q.1 q.2) ≤
      ENNReal.ofReal (‖cst21 a j‖ ^ 2 / 2) *
        (ENNReal.ofReal (‖gw1 j g q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) +
          ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2)) := by
    intro q
    have hK0 := hK_nonneg q.1 q.2
    rw [← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_mul (sq_nonneg _),
      ← ENNReal.ofReal_add (mul_nonneg (sq_nonneg _) hK0) (mul_nonneg (sq_nonneg _) hK0),
      ← ENNReal.ofReal_mul (by positivity)]
    refine ENNReal.ofReal_le_ofReal ?_
    have h2 : 2 * (‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j g q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
      nlinarith [sq_nonneg (‖gw1 j g q.1‖ - ‖gw1 j g q.2‖)]
    nlinarith [mul_nonneg (sq_nonneg ‖cst21 a j‖) hK0]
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
    have h := hg2.hasFiniteIntegral; rw [HasFiniteIntegral] at h
    refine lt_of_eq_of_lt (lintegral_congr fun y ↦ ?_) h
    rw [← ofReal_norm, Real.norm_of_nonneg (sq_nonneg _)]
  have h1 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j g q.1‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod _ hmA.aemeasurable]
    calc ∫⁻ y : ℝ × ℝ, ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) * ENNReal.ofReal (K y y')
        = ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) * ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (K y y') :=
          lintegral_congr fun _ ↦ lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun y ↦ mul_le_mul' le_rfl (hKrow y)
      _ = (∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  have h2 : ∫⁻ q : (ℝ × ℝ) × (ℝ × ℝ),
      ENNReal.ofReal (‖gw1 j g q.2‖ ^ 2) * ENNReal.ofReal (K q.1 q.2) < ⊤ := by
    rw [Measure.volume_eq_prod, lintegral_prod_symm _ hmB.aemeasurable]
    calc ∫⁻ y' : ℝ × ℝ, ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) * ENNReal.ofReal (K y y')
        = ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) *
            ∫⁻ y : ℝ × ℝ, ENNReal.ofReal (K y' y) := by
          refine lintegral_congr fun y' ↦ ?_
          simp_rw [hK_symm _ y']
          exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top
      _ ≤ ∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2) * ENNReal.ofReal C_row :=
          lintegral_mono fun y' ↦ mul_le_mul' le_rfl (hKrow y')
      _ = (∫⁻ y' : ℝ × ℝ, ENNReal.ofReal (‖gw1 j g y'‖ ^ 2)) * ENNReal.ofReal C_row :=
          lintegral_mul_const' _ _ ENNReal.ofReal_ne_top
      _ < ⊤ := ENNReal.mul_lt_top hltG ENNReal.ofReal_lt_top
  exact ENNReal.add_lt_top.2 ⟨h1, h2⟩

/-- Joint integrability of the `Hhol21` integrand on `Pt6` for `F ∈ L²(muAlpha2 α α)` and
`g ∈ L²(muAlpha α)`. -/
theorem integrable_Hhol21 {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {a : ℂ × ℂ} (hadm : Admissible21 α a)
    {F : ℂ × ℂ → ℂ} {g : ℂ → ℂ} (hFm : Measurable F) (hgm : Measurable g)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    Integrable (fun q : Pt6 ↦
      conj (F (toC2 q.1.1 q.1.2)) * g (toC' q.2) * kHol21 a q.1.1 q.1.2 q.2) := by
  set j := α / 2
  have hj : 0 < j := half_pos hα0
  obtain ⟨-, hZ, hT, -⟩ := hadm.regular_and_det hα0 hα2
  have hFi_gw := (integral_norm_gw_sq_eq hα0 hFm hFi).1
  have hgw1_sq : ∀ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 = phi1 j y ^ 2 * ‖g (toC' y)‖ ^ 2 := fun y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]; ring
  have hgi_gw1 : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw1_sq]
    exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hpt : ∀ q : Pt6,
      conj (F (toC2 q.1.1 q.1.2)) * g (toC' q.2) * kHol21 a q.1.1 q.1.2 q.2 =
        conj (gw j F q.1) * (L21 a j q.1 q.2 * gw1 j g q.2) := fun q ↦ by
    rw [kHol21_eq a hj q.1 q.2]
    simp only [gw, gw1, map_mul, Complex.conj_ofReal]
    ring
  simp_rw [hpt]
  have hgmF := measurable_gw j hFm
  have hgwm : Measurable (gw1 j g) :=
    (hgm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hLc : Continuous fun p : V4 × (ℝ × ℝ) ↦ L21 a j p.1 p.2 := by
    unfold L21 L21s Sym2C.form; fun_prop
  have hm_prod : Measurable fun q : V4 × (ℝ × ℝ) ↦
      conj (gw j F q.1) * (L21 a j q.1 q.2 * gw1 j g q.2) :=
    (Complex.continuous_conj.measurable.comp (hgmF.comp measurable_fst)).mul
      (hLc.measurable.mul (hgwm.comp measurable_snd))
  have hint3 := integrable_tri21 a hZ hT hgm hgi_gw1
  have hnorm_tri : Integrable (fun p : V4 × ((ℝ × ℝ) × (ℝ × ℝ)) ↦
      ‖L21 a j p.1 p.2.1 * gw1 j g p.2.1‖ * ‖L21 a j p.1 p.2.2 * gw1 j g p.2.2‖)
      ((volume : Measure V4).prod
        ((volume : Measure (ℝ × ℝ)).prod (volume : Measure (ℝ × ℝ)))) := by
    refine hint3.norm.congr (Filter.Eventually.of_forall fun p ↦ ?_)
    dsimp only [LstarL.tri]; rw [norm_mul, Complex.norm_conj]
  have hae_X := hnorm_tri.prod_right_ae
  have hint_I2 : Integrable (fun X : V4 ↦ (∫ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖) ^ 2) := by
    refine hnorm_tri.integral_prod_left.congr (Filter.Eventually.of_forall fun X ↦ ?_)
    dsimp only
    rw [integral_prod_mul (fun y : ℝ × ℝ ↦ ‖L21 a j X y * gw1 j g y‖)
      (fun y' : ℝ × ℝ ↦ ‖L21 a j X y' * gw1 j g y'‖), sq]
  have hae_y : ∀ᵐ X : V4, Integrable (fun y : ℝ × ℝ ↦ ‖L21 a j X y * gw1 j g y‖) := by
    filter_upwards [hae_X] with X hX
    have hmX_c : Measurable fun y : ℝ × ℝ ↦ L21 a j X y * gw1 j g y :=
      (hLc.measurable.comp (measurable_const.prodMk measurable_id)).mul hgwm
    have hmX : Measurable fun y : ℝ × ℝ ↦ ‖L21 a j X y * gw1 j g y‖ := hmX_c.norm
    by_cases h0 : ∀ᵐ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖ = 0
    · exact (integrable_zero _ _ _).congr (by filter_upwards [h0] with y hy; exact hy.symm)
    · rw [Integrable, and_iff_right hmX.aestronglyMeasurable, HasFiniteIntegral]
      have hfiX := hX.hasFiniteIntegral
      have hfi_eq : (∫⁻ y : (ℝ × ℝ) × (ℝ × ℝ), ‖‖L21 a j X y.1 * gw1 j g y.1‖ *
          ‖L21 a j X y.2 * gw1 j g y.2‖‖ₑ ∂(volume.prod volume)) =
          (∫⁻ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖ₑ) *
            (∫⁻ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖ₑ) := by
        rw [← lintegral_prod_mul hmX_c.eNorm.aemeasurable hmX_c.eNorm.aemeasurable]
        refine lintegral_congr fun y ↦ ?_
        rw [← ofReal_norm, Real.norm_of_nonneg (by positivity),
          ENNReal.ofReal_mul (norm_nonneg _), ofReal_norm, ofReal_norm]
      rw [HasFiniteIntegral, hfi_eq] at hfiX
      by_contra htop; push Not at htop
      have henorm : ∀ y : ℝ × ℝ, ‖‖L21 a j X y * gw1 j g y‖‖ₑ = ‖L21 a j X y * gw1 j g y‖ₑ :=
        fun _ ↦ eNorm_norm _
      simp_rw [henorm] at htop
      rw [top_le_iff.mp htop] at hfiX
      simp at hfiX
  change Integrable (fun q : V4 × (ℝ × ℝ) ↦
    conj (gw j F q.1) * (L21 a j q.1 q.2 * gw1 j g q.2)) volume
  rw [Measure.volume_eq_prod, integrable_prod_iff hm_prod.aestronglyMeasurable]
  refine ⟨?_, ?_⟩
  · filter_upwards [hae_y] with X hX
    refine (hX.const_mul ‖gw j F X‖).mono'
      (hm_prod.comp (measurable_const.prodMk measurable_id)).aestronglyMeasurable
      (Filter.Eventually.of_forall fun y ↦ ?_)
    rw [norm_mul, Complex.norm_conj]
  · refine ((hFi_gw.add hint_I2).div_const 2).mono'
      hm_prod.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
      (Filter.Eventually.of_forall fun X ↦ ?_)
    have hpt_n : ∀ y : ℝ × ℝ,
        ‖conj (gw j F X) * (L21 a j X y * gw1 j g y)‖ =
          ‖gw j F X‖ * ‖L21 a j X y * gw1 j g y‖ := fun y ↦ by
      rw [norm_mul, Complex.norm_conj]
    change ‖∫ y : ℝ × ℝ, ‖conj (gw j F X) * (L21 a j X y * gw1 j g y)‖‖ ≤
      (‖gw j F X‖ ^ 2 + (∫ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖) ^ 2) / 2
    simp_rw [hpt_n]
    rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ by positivity), integral_const_mul]
    set I_X := ∫ y : ℝ × ℝ, ‖L21 a j X y * gw1 j g y‖
    nlinarith [sq_nonneg (‖gw j F X‖ - I_X)]

/-- **Rectangular `2 × 1` weighted-`L²` Gaussian Schur inequality** (`k = 2`): for `0 < α < 2`,
`Admissible21 α a`, `F ∈ L²(muAlpha2 α α)`, and `g ∈ L²(muAlpha α)`,
`‖Hhol21 F g a‖ ≤ detCost21 α a * ‖F‖_{α,α} * ‖g‖_α`. -/
theorem norm_Hhol21_le {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2)
    {a : ℂ × ℂ} (hadm : Admissible21 α a)
    {F : ℂ × ℂ → ℂ} {g : ℂ → ℂ} (hFm : Measurable F) (hgm : Measurable g)
    (hFi : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α α))
    (hgi : Integrable (fun z ↦ ‖g z‖ ^ 2) (muAlpha α)) :
    ‖Hhol21 F g a‖ ≤
      detCost21 α a *
        √(∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α α)) *
        √(∫ z, ‖g z‖ ^ 2 ∂(muAlpha α)) := by
  set j := α / 2
  have hj0 : 0 < j := half_pos hα0
  have hj1 : j < 1 := by dsimp only [j]; linarith
  obtain ⟨hdetIm_ne, hZ, hT, -⟩ :
      detIm21 a ≠ 0 ∧ (Z21 a j).PD ∧ 0 < T21 a j ∧ _ := hadm.regular_and_det hα0 hα2
  have hdet_low : detG21 j a ≤ 2 * ‖detIm21 a‖ ^ 2 * (Z21 a j).det * B021 a j :=
    hadm.det_lower hα0 hα2
  have hE : 0 ≤ E21 a j := E21_nonneg hZ
  have hB : 0 < B021 a j := by unfold B021; linarith
  have hdetG_pos : 0 < detG21 j a := by
    unfold detG21
    have h1 : 0 < 1 - j := by linarith
    have h2 : 0 < 1 - j + j * (‖a.1‖ ^ 2 + ‖a.2‖ ^ 2) :=
      add_pos_of_pos_of_nonneg h1 (mul_nonneg hj0.le (by positivity))
    positivity
  have hdc_nonneg : 0 ≤ detCost21 α a := by
    unfold detCost21; positivity
  obtain ⟨hFi_gw, hnF_eq⟩ := integral_norm_gw_sq_eq hα0 hFm hFi
  have hgw1_sq : ∀ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 = phi1 j y ^ 2 * ‖g (toC' y)‖ ^ 2 := fun y ↦ by
    simp only [gw1, norm_mul, Complex.norm_of_nonneg (phi1_nonneg y)]; ring
  have hgi_gw1 : Integrable (fun y : ℝ × ℝ ↦ ‖gw1 j g y‖ ^ 2) := by
    simp_rw [hgw1_sq]
    exact (integrable_muAlpha_iff (hgm.norm.pow_const 2)).1 hgi
  have hng_eq : ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 = ∫ z, ‖g z‖ ^ 2 ∂(muAlpha α) := by
    rw [integral_muAlpha_eq_phi1 hgi.aestronglyMeasurable]
    simp_rw [hgw1_sq, smul_eq_mul]; rfl
  rw [← hnF_eq, ← hng_eq, Hhol21_eq a hj0 F g]
  by_cases hint : Integrable (fun q : V4 × (ℝ × ℝ) ↦
      conj (gw j F q.1) * (L21 a j q.1 q.2 * gw1 j g q.2))
  swap
  · rw [integral_undef hint, norm_zero]; positivity
  rw [Measure.volume_eq_prod] at hint ⊢
  rw [integral_prod _ hint]
  simp_rw [integral_const_mul]
  refine (norm_integral_le_integral_norm _).trans ?_
  simp_rw [norm_mul, Complex.norm_conj]
  have hint3 := integrable_tri21 a hZ hT hgm hgi_gw1
  have hLg2 : Integrable (fun X : V4 ↦ ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ^ 2) := by
    refine (hint3.integral_prod_left.re).congr (Filter.Eventually.of_forall fun X ↦ ?_)
    simp only [RCLike.re_to_complex]
    exact (LstarL.norm_integral_sq (fun y ↦ L21 a j X y * gw1 j g y)).symm
  set P2r : (ℝ × ℝ) → (ℝ × ℝ) → ℝ := fun y y' ↦ P21s a j y.1 y'.1 * P21s a j y.2 y'.2
  have hP2_nonneg : ∀ y y', 0 ≤ P2r y y' := fun _ _ ↦
    mul_nonneg (P21s_nonneg _ _ _ _) (P21s_nonneg _ _ _ _)
  have hP2_symm : ∀ y y', P2r y y' = P2r y' y := fun y y' ↦ by
    simp only [P2r, P21s]; congr 1 <;> congr 2 <;> ring
  have hP2_int : ∀ y, Integrable (fun y' ↦ P2r y y') := fun y ↦ by
    rw [Measure.volume_eq_prod]
    exact (integrable_P21s_right a hZ hT y.1).mul_prod (integrable_P21s_right a hZ hT y.2)
  set R_cap := 2 * π ^ 3 / ((Z21 a j).det * B021 a j)
  have hP2_row : ∀ y, ∫ y', P2r y y' ≤ R_cap := fun y ↦ by
    rw [Measure.volume_eq_prod,
      integral_prod_mul (fun v' ↦ P21s a j y.1 v') (fun v' ↦ P21s a j y.2 v')]
    refine (mul_le_mul (integral_P21s_right_le a hZ hT y.1) (integral_P21s_right_le a hZ hT y.2)
      (integral_nonneg fun _ ↦ P21s_nonneg _ _ _ _) (by positivity)).trans ?_
    have hZd := hZ.2
    have hsqZ : √(Z21 a j).det * √(Z21 a j).det = (Z21 a j).det := Real.mul_self_sqrt hZd.le
    have hsqB : √(2 * π / B021 a j) * √(2 * π / B021 a j) = 2 * π / B021 a j :=
      Real.mul_self_sqrt (by positivity)
    have hv : ((π / √(Z21 a j).det) * √(2 * π / B021 a j)) *
        ((π / √(Z21 a j).det) * √(2 * π / B021 a j)) = R_cap := by
      dsimp only [R_cap]
      calc ((π / √(Z21 a j).det) * √(2 * π / B021 a j)) *
            ((π / √(Z21 a j).det) * √(2 * π / B021 a j))
          = (π ^ 2 / (√(Z21 a j).det * √(Z21 a j).det)) *
              (√(2 * π / B021 a j) * √(2 * π / B021 a j)) := by ring
        _ = 2 * π ^ 3 / ((Z21 a j).det * B021 a j) := by rw [hsqZ, hsqB]; ring
    exact hv.le
  have hgwm : Measurable (gw1 j g) :=
    (hgm.comp measurable_toC').mul (Complex.measurable_ofReal.comp (measurable_phi1 j))
  have hP2m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ P2r q.1 q.2 :=
    Continuous.measurable (by unfold P2r P21s; fun_prop)
  have hrow1_m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ ‖gw1 j g q.1‖ ^ 2 * P2r q.1 q.2 :=
    ((hgwm.comp measurable_fst).norm.pow_const 2).mul hP2m
  have hrow2_m : Measurable fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ ‖gw1 j g q.2‖ ^ 2 * P2r q.1 q.2 :=
    ((hgwm.comp measurable_snd).norm.pow_const 2).mul hP2m
  have hrow1_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ ‖gw1 j g q.1‖ ^ 2 * P2r q.1 q.2)
      ((volume : Measure (ℝ × ℝ)).prod volume) := by
    rw [integrable_prod_iff hrow1_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun y ↦ ?_, ?_⟩
    · dsimp only; exact (hP2_int y).const_mul _
    refine (hgi_gw1.mul_const R_cap).mono'
      hrow1_m.norm.stronglyMeasurable.integral_prod_right'.aestronglyMeasurable
      (Filter.Eventually.of_forall fun y ↦ ?_)
    dsimp only
    have hnn : ∀ y', 0 ≤ ‖gw1 j g y‖ ^ 2 * P2r y y' := fun y' ↦
      mul_nonneg (sq_nonneg _) (hP2_nonneg y y')
    have heq : ∫ y', ‖‖gw1 j g y‖ ^ 2 * P2r y y'‖ = ‖gw1 j g y‖ ^ 2 * ∫ y', P2r y y' := by
      simp_rw [Real.norm_of_nonneg (hnn _)]; exact integral_const_mul _ _
    rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
    exact mul_le_mul_of_nonneg_left (hP2_row y) (sq_nonneg _)
  have hrow2_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦ ‖gw1 j g q.2‖ ^ 2 * P2r q.1 q.2)
      ((volume : Measure (ℝ × ℝ)).prod volume) := by
    rw [integrable_prod_iff' hrow2_m.aestronglyMeasurable]
    refine ⟨Filter.Eventually.of_forall fun y' ↦ ?_, ?_⟩
    · refine ((hP2_int y').const_mul (‖gw1 j g y'‖ ^ 2)).congr
        (Filter.Eventually.of_forall fun y ↦ ?_)
      dsimp only; rw [hP2_symm y' y]
    · refine (hgi_gw1.mul_const R_cap).mono'
        hrow2_m.norm.stronglyMeasurable.integral_prod_left'.aestronglyMeasurable
        (Filter.Eventually.of_forall fun y' ↦ ?_)
      dsimp only
      have hnn : ∀ y, 0 ≤ ‖gw1 j g y'‖ ^ 2 * P2r y y' := fun y ↦
        mul_nonneg (sq_nonneg _) (hP2_nonneg y y')
      have heq : ∫ y, ‖‖gw1 j g y'‖ ^ 2 * P2r y y'‖ = ‖gw1 j g y'‖ ^ 2 * ∫ y, P2r y' y := by
        simp_rw [Real.norm_of_nonneg (hnn _), hP2_symm _ y']; exact integral_const_mul _ _
      rw [Real.norm_of_nonneg (integral_nonneg fun _ ↦ norm_nonneg _), heq]
      exact mul_le_mul_of_nonneg_left (hP2_row y') (sq_nonneg _)
  have hcst_cap : ‖cst21 a j‖ ^ 2 * R_cap ≤ detCost21 α a ^ 2 := by
    have hn : ‖cst21 a j‖ = ((2 * π) ^ 3)⁻¹ * ‖detIm21 a‖⁻¹ * ((π / j) * √(π / j)) := by
      simp only [cst21, norm_mul, norm_inv,
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (2 * π) ^ 3),
        Complex.norm_of_nonneg (by positivity : (0 : ℝ) ≤ (π / j) * √(π / j))]
    have hdetIm_pos : 0 < ‖detIm21 a‖ := norm_pos_iff.2 hdetIm_ne
    have hZd := hZ.2
    have hπ : π ≠ 0 := Real.pi_ne_zero
    have hsq_pj : √(π / j) ^ 2 = π / j := Real.sq_sqrt (by positivity)
    have hlhs : ‖cst21 a j‖ ^ 2 * R_cap =
        1 / (16 * j ^ 3 * (2 * ‖detIm21 a‖ ^ 2 * (Z21 a j).det * B021 a j)) := by
      rw [hn]; dsimp only [R_cap]
      have hpow : ((2 * π) ^ 3)⁻¹ ^ 2 * ‖detIm21 a‖⁻¹ ^ 2 * ((π / j) * √(π / j)) ^ 2 =
          ((2 * π) ^ 3)⁻¹ ^ 2 * ‖detIm21 a‖⁻¹ ^ 2 * ((π / j) ^ 2 * (π / j)) := by
        rw [mul_pow (π / j) √(π / j) 2, hsq_pj]
      calc (((2 * π) ^ 3)⁻¹ * ‖detIm21 a‖⁻¹ * ((π / j) * √(π / j))) ^ 2 *
            (2 * π ^ 3 / ((Z21 a j).det * B021 a j))
          = (((2 * π) ^ 3)⁻¹ ^ 2 * ‖detIm21 a‖⁻¹ ^ 2 * ((π / j) * √(π / j)) ^ 2) *
              (2 * π ^ 3 / ((Z21 a j).det * B021 a j)) := by ring
        _ = (((2 * π) ^ 3)⁻¹ ^ 2 * ‖detIm21 a‖⁻¹ ^ 2 * ((π / j) ^ 2 * (π / j))) *
              (2 * π ^ 3 / ((Z21 a j).det * B021 a j)) := by rw [hpow]
        _ = 1 / (16 * j ^ 3 * (2 * ‖detIm21 a‖ ^ 2 * (Z21 a j).det * B021 a j)) := by
              field_simp [hπ, hj0.ne', hdetIm_pos.ne', hZd.ne', hB.ne']; ring
    have hrhs : detCost21 α a ^ 2 = 1 / (8 * j ^ 3 * detG21 j a) := by
      unfold detCost21
      have h2j : α = 2 * j := by dsimp only [j]; ring
      rw [h2j, show 2 * j / 2 = j by ring, div_pow, one_pow,
        Real.sq_sqrt (by positivity), show (2 * j) ^ 3 = 8 * j ^ 3 by ring]
    rw [hlhs, hrhs]
    refine one_div_le_one_div_of_le (by positivity) ?_
    have h8_16 : 8 * j ^ 3 * detG21 j a ≤ 16 * j ^ 3 * detG21 j a := by
      nlinarith [pow_pos hj0 3, hdetG_pos]
    exact h8_16.trans (mul_le_mul_of_nonneg_left hdet_low (by positivity))
  have hLg_bound : ∫ X : V4, ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ^ 2 ≤
      detCost21 α a ^ 2 * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
    have hstep1 := LstarL.integral_norm_sq_le (L21 a j) (gw1 j g) hint3
    simp_rw [norm_M21 a hZ] at hstep1
    have hpt_le : ∀ q : (ℝ × ℝ) × (ℝ × ℝ),
        ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖ * (‖cst21 a j‖ ^ 2 * P2r q.1 q.2) ≤
          (‖cst21 a j‖ ^ 2 / 2) *
            (‖gw1 j g q.1‖ ^ 2 * P2r q.1 q.2 + ‖gw1 j g q.2‖ ^ 2 * P2r q.1 q.2) := by
      intro q
      have h2 : 2 * (‖gw1 j g q.1‖ * ‖gw1 j g q.2‖) ≤ ‖gw1 j g q.1‖ ^ 2 + ‖gw1 j g q.2‖ ^ 2 := by
        nlinarith [sq_nonneg (‖gw1 j g q.1‖ - ‖gw1 j g q.2‖)]
      nlinarith [mul_nonneg (sq_nonneg ‖cst21 a j‖) (hP2_nonneg q.1 q.2)]
    have hmaj_int : Integrable (fun q : (ℝ × ℝ) × (ℝ × ℝ) ↦
        (‖cst21 a j‖ ^ 2 / 2) *
          (‖gw1 j g q.1‖ ^ 2 * P2r q.1 q.2 + ‖gw1 j g q.2‖ ^ 2 * P2r q.1 q.2))
        (volume.prod volume) := (hrow1_int.add hrow2_int).const_mul (‖cst21 a j‖ ^ 2 / 2)
    have hstep2 : ∫ q : (ℝ × ℝ) × (ℝ × ℝ),
        ‖gw1 j g q.1‖ * ‖gw1 j g q.2‖ * (‖cst21 a j‖ ^ 2 * P2r q.1 q.2) ∂(volume.prod volume) ≤
        (‖cst21 a j‖ ^ 2 * R_cap) * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
      refine (integral_mono_of_nonneg
        (Filter.Eventually.of_forall fun q ↦ by
          have := hP2_nonneg q.1 q.2; positivity) hmaj_int
        (Filter.Eventually.of_forall hpt_le)).trans ?_
      rw [integral_const_mul, integral_add hrow1_int hrow2_int]
      have hi1 : ∫ q : (ℝ × ℝ) × (ℝ × ℝ), ‖gw1 j g q.1‖ ^ 2 * P2r q.1 q.2 ∂(volume.prod volume) ≤
          R_cap * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
        rw [integral_prod _ hrow1_int]
        simp_rw [integral_const_mul]
        calc ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 * ∫ y', P2r y y'
            ≤ ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 * R_cap :=
              integral_mono_of_nonneg
                (Filter.Eventually.of_forall fun y ↦
                  mul_nonneg (sq_nonneg _) (integral_nonneg fun _ ↦ hP2_nonneg y _))
                (hgi_gw1.mul_const R_cap)
                (Filter.Eventually.of_forall fun y ↦
                  mul_le_mul_of_nonneg_left (hP2_row y) (sq_nonneg _))
          _ = R_cap * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by rw [integral_mul_const, mul_comm]
      have hi2 : ∫ q : (ℝ × ℝ) × (ℝ × ℝ), ‖gw1 j g q.2‖ ^ 2 * P2r q.1 q.2 ∂(volume.prod volume) ≤
          R_cap * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by
        rw [integral_prod_symm _ hrow2_int]
        have hswap : ∀ y', ∫ y, ‖gw1 j g y'‖ ^ 2 * P2r y y' = ‖gw1 j g y'‖ ^ 2 * ∫ y, P2r y' y :=
          fun y' ↦ by simp_rw [hP2_symm _ y']; exact integral_const_mul _ _
        simp_rw [hswap]
        calc ∫ y' : ℝ × ℝ, ‖gw1 j g y'‖ ^ 2 * ∫ y, P2r y' y
            ≤ ∫ y' : ℝ × ℝ, ‖gw1 j g y'‖ ^ 2 * R_cap :=
              integral_mono_of_nonneg
                (Filter.Eventually.of_forall fun y' ↦
                  mul_nonneg (sq_nonneg _) (integral_nonneg fun _ ↦ hP2_nonneg y' _))
                (hgi_gw1.mul_const R_cap)
                (Filter.Eventually.of_forall fun y' ↦
                  mul_le_mul_of_nonneg_left (hP2_row y') (sq_nonneg _))
          _ = R_cap * ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2 := by rw [integral_mul_const, mul_comm]
      have hadd := add_le_add hi1 hi2
      nlinarith [sq_nonneg ‖cst21 a j‖]
    exact (hstep1.trans hstep2).trans
      (mul_le_mul_of_nonneg_right hcst_cap (integral_nonneg fun _ ↦ sq_nonneg _))
  set A_val := ∫ X : V4, ‖gw j F X‖ ^ 2
  set B_val := ∫ X : V4, ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ^ 2
  set G_val := ∫ y : ℝ × ℝ, ‖gw1 j g y‖ ^ 2
  have hA0 : 0 ≤ A_val := integral_nonneg fun _ ↦ sq_nonneg _
  have hB0 : 0 ≤ B_val := integral_nonneg fun _ ↦ sq_nonneg _
  have ham : ∀ t : ℝ, 0 < t →
      ∫ X : V4, ‖gw j F X‖ * ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ≤
        (t * A_val + B_val / t) / 2 := by
    intro t ht
    calc ∫ X : V4, ‖gw j F X‖ * ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖
        ≤ ∫ X : V4, (t * ‖gw j F X‖ ^ 2 + ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ^ 2 / t) / 2 :=
          integral_mono_of_nonneg (Filter.Eventually.of_forall fun _ ↦ by positivity)
            (((hFi_gw.const_mul t).add (hLg2.div_const t)).div_const 2)
            (Filter.Eventually.of_forall fun _ ↦ mul_le_amgm ht)
      _ = (t * A_val + B_val / t) / 2 := by
          rw [integral_div, integral_add (hFi_gw.const_mul t) (hLg2.div_const t),
            integral_const_mul, integral_div]
  have hcs : ∫ X : V4, ‖gw j F X‖ * ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖ ≤ √(A_val * B_val) := by
    rcases eq_or_lt_of_le (mul_nonneg hA0 hB0) with h0 | hpos
    · rw [← h0, Real.sqrt_zero]
      refine le_of_forall_pos_lt_add fun ε hε ↦ ?_
      rcases mul_eq_zero.mp h0.symm with hAz | hBz
      · have h := ham ((B_val + 1) / ε) (by positivity)
        rw [hAz, mul_zero, zero_add] at h
        have hlt : B_val / ((B_val + 1) / ε) < 2 * ε := by
          rw [div_div_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
        linarith
      · have h := ham (ε / (A_val + 1)) (by positivity)
        rw [hBz, zero_div, add_zero] at h
        have hlt : ε / (A_val + 1) * A_val < 2 * ε := by
          rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
        linarith
    · have hAp : 0 < A_val := by
        by_contra hle; push Not at hle
        rw [le_antisymm hle hA0, zero_mul] at hpos; exact lt_irrefl _ hpos
      have hs : 0 < √(A_val * B_val) := Real.sqrt_pos.2 hpos
      have ht : 0 < √(A_val * B_val) / A_val := div_pos hs hAp
      refine (ham _ ht).trans ?_
      have h1 : √(A_val * B_val) / A_val * A_val = √(A_val * B_val) := div_mul_cancel₀ _ hAp.ne'
      have h2 : B_val / (√(A_val * B_val) / A_val) = √(A_val * B_val) := by
        rw [div_div_eq_mul_div, div_eq_iff hs.ne', mul_comm B_val A_val, Real.mul_self_sqrt hpos.le]
      linarith
  calc ∫ X : V4, ‖gw j F X‖ * ‖∫ y : ℝ × ℝ, L21 a j X y * gw1 j g y‖
      ≤ √(A_val * B_val) := hcs
    _ ≤ √(A_val * (detCost21 α a ^ 2 * G_val)) :=
        Real.sqrt_le_sqrt (mul_le_mul_of_nonneg_left hLg_bound hA0)
    _ = detCost21 α a * √A_val * √G_val := by
        rw [Real.sqrt_mul hA0, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hdc_nonneg]
        ring

end

end Grothe.Upper.Weighted
