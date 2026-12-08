/-
The proof of `stein_scalar` below is adapted from
`Chaos/GaussianHilbertCompat/HermitePolynomials.lean`, lemma `stein_scalar_gaussianReal`.
Copyright (c) 2026 Michael R. Douglas. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Vendored from mrdouglasny/gaussian-hilbert@4d055b0bf3722c73bd6c327eeabd8a8a72ab4c7e
and ported to Lean/Mathlib v4.36.0 (no external GaussianField/SchwartzNuclear imports).
-/
import Mathlib

/-!
# Finite-dimensional Gaussian calculus for the all-order comparison

The polynomial generator defines each chaos. Its highest-degree coefficients determine
the degree of a nonzero eigenfunction. Scalar Gaussian integration by parts gives both
the coordinate identity and the polynomial expectation identity.

Agent-ID: codex-4db8 · #1203
-/

open MeasureTheory ProbabilityTheory MvPolynomial
open scoped NNReal

namespace Chaos.Core

noncomputable section

/-! ### Polynomial differentiation and the Ornstein–Uhlenbeck generator -/

section derivations

variable {ι : Type*}

lemma C_mul_apply (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (c : ℝ) (P : MvPolynomial ι ℝ) :
    E (C c * P) = c * E P := by
  rw [C_mul', map_smul, smul_eq_mul]

/-- Differentiating lowers `totalDegree` by at least `1` (or yields `0`). -/
lemma totalDegree_pderiv_le (i : ι) (P : MvPolynomial ι ℝ) :
    (pderiv i P).totalDegree ≤ P.totalDegree - 1 := by
  classical
  change (pderiv i P).support.sup (fun s ↦ s.sum fun _ e ↦ e) ≤ P.totalDegree - 1
  refine Finset.sup_le fun s hs ↦ ?_
  rw [MvPolynomial.mem_support_iff, MvPolynomial.coeff_pderiv] at hs
  have hmem : s + Finsupp.single i 1 ∈ P.support := by
    rw [MvPolynomial.mem_support_iff]
    intro h0
    apply hs
    rw [h0, zero_mul]
  have hle : (s + Finsupp.single i 1).sum (fun _ e ↦ e) ≤ P.totalDegree :=
    MvPolynomial.le_totalDegree hmem
  have hsum : (s + Finsupp.single i 1).sum (fun _ e ↦ e) = s.sum (fun _ e ↦ e) + 1 := by
    rw [Finsupp.sum_add_index' (fun _ ↦ rfl) (fun _ _ _ ↦ rfl), Finsupp.sum_single_index rfl]
  omega

/-- A polynomial of `totalDegree = 0` is a constant `C (constantCoeff P)`. -/
lemma eq_C_of_totalDegree_eq_zero {P : MvPolynomial ι ℝ} (h : P.totalDegree = 0) :
    P = C (constantCoeff P) :=
  MvPolynomial.totalDegree_eq_zero_iff_eq_C.mp h

end derivations

section ou_algebra

variable {ι : Type*} [Fintype ι]

/-- The **Ornstein–Uhlenbeck generator** `L = ∑ᵢ (∂ᵢ² − xᵢ ∂ᵢ)`. -/
def ouL : MvPolynomial ι ℝ →ₗ[ℝ] MvPolynomial ι ℝ where
  toFun P := ∑ i, (pderiv i (pderiv i P) - X i * pderiv i P)
  map_add' P Q := by
    simp only [map_add, mul_add, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun _ _ ↦ by ring
  map_smul' c P := by
    simp only [Derivation.map_smul, RingHom.id_apply, Finset.smul_sum, smul_sub, mul_smul_comm]

lemma ouL_apply (P : MvPolynomial ι ℝ) :
    ouL P = ∑ i, (pderiv i (pderiv i P) - X i * pderiv i P) := rfl

lemma ouL_C_mul (c : ℝ) (P : MvPolynomial ι ℝ) : ouL (C c * P) = C c * ouL P := by
  rw [C_mul', C_mul', map_smul]

/-- The **carré du champ** `Γ(P, Q) = ∑ᵢ ∂ᵢP · ∂ᵢQ`. -/
def gam (P Q : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := ∑ i, pderiv i P * pderiv i Q

lemma gam_comm (P Q : MvPolynomial ι ℝ) : gam P Q = gam Q P :=
  Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _

/-- The commutation `L ∂ⱼ = ∂ⱼ L + ∂ⱼ`. -/
lemma ouL_pderiv [DecidableEq ι] (j : ι) (P : MvPolynomial ι ℝ) :
    ouL (pderiv j P) = pderiv j (ouL P) + pderiv j P := by
  have hs : ∑ i, Pi.single (M := fun _ ↦ MvPolynomial ι ℝ) j 1 i * pderiv i P
      = pderiv j P := by
    rw [Finset.sum_eq_single j (fun i _ hi ↦ by simp [Pi.single_eq_of_ne hi])
      (fun h ↦ absurd (Finset.mem_univ j) h)]
    simp
  rw [ouL_apply, ouL_apply, map_sum]
  conv_rhs => rw [← hs]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [map_sub, pderiv_mul, pderiv_X, MvPolynomial.pderiv_comm i j P,
    MvPolynomial.pderiv_comm i j (pderiv i P)]
  ring

/-! ### Homogeneous Wiener chaos -/

/-- **Degree-`k` homogeneous real Wiener chaos**: polynomials of total degree `≤ k` that are
eigenfunctions of `ouL` with eigenvalue `-k`. -/
structure WienerChaos (k : ℕ) (F : MvPolynomial ι ℝ) : Prop where
  deg : F.totalDegree ≤ k
  eig : ouL F = -((k : MvPolynomial ι ℝ) * F)

lemma WienerChaos.zero (k : ℕ) : WienerChaos k (0 : MvPolynomial ι ℝ) where
  deg := by simp
  eig := by simp

lemma WienerChaos.sub {k : ℕ} {a b : MvPolynomial ι ℝ}
    (ha : WienerChaos k a) (hb : WienerChaos k b) : WienerChaos k (a - b) where
  deg := (MvPolynomial.totalDegree_sub a b).trans (max_le ha.deg hb.deg)
  eig := by rw [map_sub, ha.eig, hb.eig]; ring

lemma WienerChaos.const_mul {k : ℕ} {P : MvPolynomial ι ℝ} (hP : WienerChaos k P) (c : ℝ) :
    WienerChaos k (C c * P) where
  deg := (MvPolynomial.totalDegree_mul (C c) P).trans (by
    rw [MvPolynomial.totalDegree_C, zero_add]; exact hP.deg)
  eig := by rw [ouL_C_mul, hP.eig]; ring

lemma WienerChaos.pderiv [DecidableEq ι] {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos (k + 1) F)
    (j : ι) : WienerChaos k (MvPolynomial.pderiv j F) where
  deg := (totalDegree_pderiv_le j F).trans (by have := hF.deg; omega)
  eig := by
    rw [ouL_pderiv, hF.eig, map_neg]
    have hcm : MvPolynomial.pderiv j (((k + 1 : ℕ) : MvPolynomial ι ℝ) * F) =
        ((k + 1 : ℕ) : MvPolynomial ι ℝ) * MvPolynomial.pderiv j F := by
      rw [show ((k + 1 : ℕ) : MvPolynomial ι ℝ) = C ((k + 1 : ℕ) : ℝ) by simp, pderiv_C_mul]
    rw [hcm]
    push_cast
    ring

omit [Fintype ι] in
private lemma coeff_euler (P : MvPolynomial ι ℝ) (m : ι →₀ ℕ) (i : ι) :
    (X i * pderiv i P).coeff m = (m i : ℝ) * P.coeff m := by
  classical
  rw [coeff_X_mul']
  split_ifs with hi
  · have hpos : 1 ≤ m i := Nat.one_le_iff_ne_zero.mpr (Finsupp.mem_support_iff.mp hi)
    rw [coeff_pderiv, tsub_add_cancel_of_le (Finsupp.single_le_iff.mpr hpos),
      Finsupp.tsub_apply, Finsupp.single_eq_same, Nat.cast_sub hpos, Nat.cast_one,
      sub_add_cancel, mul_comm]
  · simp [Finsupp.notMem_support_iff.mp hi]

/-- If `ouL P = -(k * P)` and `P ≠ 0`, then `P.totalDegree = k`. -/
lemma totalDegree_eq_of_ouL_eig {k : ℕ} {P : MvPolynomial ι ℝ}
    (heig : ouL P = -((k : MvPolynomial ι ℝ) * P)) (hP : P ≠ 0) :
    P.totalDegree = k := by
  classical
  have hne : P.support.Nonempty := MvPolynomial.support_nonempty.2 hP
  obtain ⟨t, ht_mem, ht_max⟩ := Finset.exists_max_image P.support (fun s ↦ s.sum fun _ e ↦ e) hne
  set dt : ℕ := t.sum fun _ e ↦ e
  have ht_deg : dt = P.totalDegree := by
    apply le_antisymm (MvPolynomial.le_totalDegree ht_mem)
    rw [MvPolynomial.totalDegree]
    exact Finset.sup_le fun s hs ↦ ht_max s hs
  have up (s : ι →₀ ℕ) (i : ι) :
      (s + Finsupp.single i 1).sum (fun _ e ↦ e) = s.sum (fun _ e ↦ e) + 1 := by
    rw [Finsupp.sum_add_index' (fun _ ↦ rfl) (fun _ _ _ ↦ rfl), Finsupp.sum_single_index rfl]
  have hzero (i : ι) : (pderiv i (pderiv i P)).coeff t = 0 := by
    by_contra hn
    rw [coeff_pderiv, coeff_pderiv] at hn
    have hm : t + Finsupp.single i 1 + Finsupp.single i 1 ∈ P.support :=
      mem_support_iff.mpr (left_ne_zero_of_mul (left_ne_zero_of_mul hn))
    have hh := ht_max _ hm
    rw [up, up] at hh
    omega
  have he := congrArg (fun Q : MvPolynomial ι ℝ ↦ Q.coeff t) heig
  rw [ouL_apply, show (k : MvPolynomial ι ℝ) = C (k : ℝ) by rw [map_natCast]] at he
  simp only [coeff_sum, coeff_sub, hzero, zero_sub, coeff_euler, Finset.sum_neg_distrib,
    ← Finset.sum_mul, coeff_neg, coeff_C_mul] at he
  have htk : ∑ i, t i = k := by
    exact_mod_cast mul_right_cancel₀ (mem_support_iff.mp ht_mem) (neg_inj.mp he)
  rw [← ht_deg]
  change t.sum (fun _ e ↦ e) = k
  rwa [Finsupp.sum_fintype _ _ (fun _ ↦ rfl)]

/-! ### Gaussian expectation identities -/

/-- A **Gaussian expectation** on polynomials: a normalized linear functional satisfying
`E[xᵢ P] = E[∂ᵢ P]`. -/
structure IsGaussianExpectation (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) : Prop where
  one : E 1 = 1
  ibp : ∀ (i : ι) (P : MvPolynomial ι ℝ), E (X i * P) = E (pderiv i P)

omit [Fintype ι] in
lemma IsGaussianExpectation.const {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) (c : ℝ) : E (C c) = c := by
  have h := C_mul_apply E c 1
  rw [mul_one, hE.one, mul_one] at h
  exact h

lemma IsGaussianExpectation.ibp_ouL {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) (P Q : MvPolynomial ι ℝ) :
    E (P * ouL Q) = -E (gam P Q) := by
  rw [ouL_apply, Finset.mul_sum, map_sum, gam, map_sum, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  have hmul : X i * (P * pderiv i Q) = P * (X i * pderiv i Q) := by ring
  have hibp := hE.ibp i (P * pderiv i Q)
  rw [hmul, pderiv_mul, map_add] at hibp
  rw [mul_sub, map_sub, hibp]
  ring

lemma IsGaussianExpectation.ortho_eigen {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {a b : ℝ} {P Q : MvPolynomial ι ℝ}
    (hab : a ≠ b) (hP : ouL P = C a * P) (hQ : ouL Q = C b * Q) : E (P * Q) = 0 := by
  have h1 : E (P * ouL Q) = b * E (P * Q) := by
    rw [hQ, show P * (C b * Q) = C b * (P * Q) by ring, C_mul_apply]
  have h2 : E (Q * ouL P) = a * E (P * Q) := by
    rw [hP, show Q * (C a * P) = C a * (P * Q) by ring, C_mul_apply]
  have h3 : E (P * ouL Q) = E (Q * ouL P) := by
    rw [hE.ibp_ouL, hE.ibp_ouL, gam_comm]
  have h4 : (a - b) * E (P * Q) = 0 := by linarith
  exact (mul_eq_zero.1 h4).resolve_left (sub_ne_zero.2 hab)

end ou_algebra

/-! ### The standard Gaussian measure and integration by parts -/

/-- The standard Gaussian measure on `Fin d → ℝ`. -/
def stdGaussian (d : ℕ) : Measure (Fin d → ℝ) :=
  Measure.pi fun _ ↦ gaussianReal 0 1

instance (d : ℕ) : IsProbabilityMeasure (stdGaussian d) := by
  unfold stdGaussian; infer_instance

lemma integrable_pow_gaussian (k : ℕ) : Integrable (fun t : ℝ ↦ t ^ k) (gaussianReal 0 1) := by
  have h : Integrable (fun x : ℝ ↦ |x| ^ k) (gaussianReal 0 1) := by
    simpa only [Real.norm_eq_abs, id_eq] using
      (memLp_id_gaussianReal (μ := 0) (v := 1) (k : ℝ≥0)).integrable_norm_pow'
  refine h.mono' (by fun_prop) (Filter.Eventually.of_forall fun t ↦ ?_)
  rw [Real.norm_eq_abs, abs_pow]

lemma integrable_eval {d : ℕ} (p : MvPolynomial (Fin d) ℝ) :
    Integrable (fun x ↦ MvPolynomial.eval x p) (stdGaussian d) := by
  induction p using MvPolynomial.induction_on' with
  | monomial s a =>
    have h : Integrable (fun x : Fin d → ℝ ↦ ∏ j, x j ^ s j) (stdGaussian d) :=
      Integrable.fintype_prod (f := fun j (t : ℝ) ↦ t ^ s j) fun _ ↦ integrable_pow_gaussian _
    refine (h.const_mul a).congr (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [MvPolynomial.eval_monomial, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _)]
  | add p q hp hq =>
    simp only [map_add]
    exact hp.add hq

lemma integrable_of_abs_le_eval {d : ℕ} {F : (Fin d → ℝ) → ℝ}
    (hF : AEStronglyMeasurable F (stdGaussian d)) (p : MvPolynomial (Fin d) ℝ)
    (h : ∀ x, |F x| ≤ MvPolynomial.eval x p) : Integrable F (stdGaussian d) :=
  (integrable_eval p).mono' hF (Filter.Eventually.of_forall fun x ↦ by
    rw [Real.norm_eq_abs]; exact h x)

/-- 1D Gaussian integration by parts (`E[t f(t)] = E[f'(t)]`) under `gaussianReal 0 1`. -/
theorem stein_scalar {f f' : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt f (f' t) t)
    (hf : Integrable f (gaussianReal 0 1)) (hf' : Integrable f' (gaussianReal 0 1))
    (hxf : Integrable (fun t ↦ t * f t) (gaussianReal 0 1)) :
    ∫ t, t * f t ∂(gaussianReal 0 1) = ∫ t, f' t ∂(gaussianReal 0 1) := by
  have hpdf : ∀ t : ℝ, HasDerivAt (gaussianPDFReal 0 1) (-t * gaussianPDFReal 0 1 t) t := by
    intro t
    have hd : HasDerivAt (fun x : ℝ ↦ -(x ^ 2) / 2) (-t) t := by
      have h := ((hasDerivAt_pow 2 t).neg).div_const 2
      have e : -(((2 : ℕ) : ℝ) * t ^ (2 - 1)) / 2 = -t := by norm_num; ring
      rwa [e] at h
    convert hd.exp.const_mul ((Real.sqrt (2 * Real.pi))⁻¹) using 1
    · simp [gaussianPDFReal_def]
    · simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]; ring
  have hiff : ∀ g : ℝ → ℝ, Integrable g (gaussianReal 0 1) ↔
      Integrable (fun t ↦ gaussianPDFReal 0 1 t * g t) := fun g ↦ by
    rw [gaussianReal_of_var_ne_zero 0 (by norm_num : (1 : ℝ≥0) ≠ 0)]
    rw [integrable_withDensity_iff (measurable_gaussianPDF 0 1)
      (Filter.Eventually.of_forall fun x ↦ gaussianPDF_lt_top (μ := 0) (v := 1) (x := x))]
    simp only [toReal_gaussianPDF, mul_comm]
  have hrhof := (hiff f).mp hf
  have hrhof' := (hiff f').mp hf'
  have hrhoxf := (hiff (fun t ↦ t * f t)).mp hxf
  have hneg : Integrable (fun t ↦ (-t * gaussianPDFReal 0 1 t) * f t) := by
    convert hrhoxf.neg using 1
    ext t; simp only [Pi.neg_apply]; ring
  have h := integral_mul_deriv_eq_deriv_mul_of_integrable
    (u := gaussianPDFReal 0 1) (u' := fun t ↦ -t * gaussianPDFReal 0 1 t)
    (v := f) (v' := f')
    (fun t _ ↦ hpdf t) (fun t _ ↦ hderiv t) hrhof' hneg hrhof
  rw [integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0),
      integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0)]
  simp only [smul_eq_mul]
  calc
    (∫ t, gaussianPDFReal 0 1 t * (t * f t)) =
        -(∫ t, (-t * gaussianPDFReal 0 1 t) * f t) := by
      rw [← integral_neg]; congr 1; ext t; ring
    _ = ∫ t, gaussianPDFReal 0 1 t * f' t := h.symm

theorem stein_coordinate {d : ℕ} (j : Fin d) (F D : (Fin d → ℝ) → ℝ)
    (hF : Integrable F (stdGaussian d)) (hD : Integrable D (stdGaussian d))
    (hxF : Integrable (fun x ↦ x j * F x) (stdGaussian d))
    (hderiv : ∀ x, HasDerivAt (fun t ↦ F (Function.update x j t)) (D x) (x j)) :
    ∫ x, D x ∂(stdGaussian d) = ∫ x, x j * F x ∂(stdGaussian d) := by
  cases d with
  | zero => exact j.elim0
  | succ n =>
    have hmp : MeasurePreserving (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm
        ((gaussianReal 0 1).prod (stdGaussian n)) (stdGaussian (n + 1)) :=
      (measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) j).symm _
    have key : ∀ G : (Fin (n + 1) → ℝ) → ℝ, Integrable G (stdGaussian (n + 1)) →
        Integrable (fun z : ℝ × (Fin n → ℝ) ↦ G (Fin.insertNth j z.1 z.2))
          ((gaussianReal 0 1).prod (stdGaussian n)) ∧
        ∫ x, G x ∂(stdGaussian (n + 1))
          = ∫ y, ∫ t, G (Fin.insertNth j t y) ∂(gaussianReal 0 1) ∂(stdGaussian n) := by
      intro G hG
      have hi : Integrable (fun z : ℝ × (Fin n → ℝ) ↦ G (Fin.insertNth j z.1 z.2))
          ((gaussianReal 0 1).prod (stdGaussian n)) :=
        (hmp.integrable_comp_emb (MeasurableEquiv.measurableEmbedding _)).2 hG
      refine ⟨hi, ?_⟩
      rw [← integral_prod_symm _ hi]
      exact (hmp.integral_comp'
        (f := (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) j).symm) G).symm
    obtain ⟨hFi, -⟩ := key F hF
    obtain ⟨hDi, hDe⟩ := key D hD
    obtain ⟨hxFi, hxFe⟩ := key (fun x ↦ x j * F x) hxF
    rw [hDe, hxFe]
    refine integral_congr_ae ?_
    filter_upwards [hFi.prod_left_ae, hDi.prod_left_ae, hxFi.prod_left_ae] with y h1 h2 h3
    simp only [Fin.insertNth_apply_same] at h3 ⊢
    refine (stein_scalar (fun t ↦ ?_) h1 h2 h3).symm
    have h := hderiv (Fin.insertNth j t y)
    simp only [Fin.update_insertNth, Fin.insertNth_apply_same] at h
    exact h

lemma hasDerivAt_eval_update {d : ℕ} (p : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) (j : Fin d)
    (t : ℝ) :
    HasDerivAt (fun s ↦ MvPolynomial.eval (Function.update x j s) p)
      (MvPolynomial.eval (Function.update x j t) (MvPolynomial.pderiv j p)) t := by
  induction p using MvPolynomial.induction_on with
  | C a => simpa using hasDerivAt_const t a
  | add p q hp hq =>
    simp only [map_add]
    exact hp.add hq
  | mul_X p i hp =>
    have hX : HasDerivAt (fun s ↦ Function.update x j s i) (if i = j then 1 else 0) t := by
      by_cases hij : i = j
      · subst hij; simpa using hasDerivAt_id' t
      · simpa [Function.update_of_ne hij, hij] using hasDerivAt_const t (x i)
    have e : MvPolynomial.eval (Function.update x j t)
          (MvPolynomial.pderiv j (p * MvPolynomial.X i))
        = MvPolynomial.eval (Function.update x j t) (MvPolynomial.pderiv j p)
            * Function.update x j t i
          + MvPolynomial.eval (Function.update x j t) p * (if i = j then 1 else 0) := by
      rw [Derivation.leibniz, MvPolynomial.pderiv_X]
      simp only [map_add, smul_eq_mul, map_mul, MvPolynomial.eval_X, Pi.single_apply]
      split_ifs
      · simp only [map_one]; ring
      · simp only [map_zero]; ring
    rw [e]
    simp only [map_mul, MvPolynomial.eval_X]
    exact hp.mul hX

/-- The expectation of a polynomial under the standard Gaussian measure. -/
def gaussE (d : ℕ) : MvPolynomial (Fin d) ℝ →ₗ[ℝ] ℝ where
  toFun P := ∫ x, MvPolynomial.eval x P ∂(stdGaussian d)
  map_add' P Q := by
    simp only [map_add]
    exact integral_add (integrable_eval P) (integrable_eval Q)
  map_smul' c P := by
    simp only [MvPolynomial.smul_eval, RingHom.id_apply, smul_eq_mul]
    exact integral_const_mul c _

lemma gaussE_apply {d : ℕ} (P : MvPolynomial (Fin d) ℝ) :
    gaussE d P = ∫ x, MvPolynomial.eval x P ∂(stdGaussian d) := rfl

theorem gaussE_isGaussianExpectation (d : ℕ) : IsGaussianExpectation (gaussE d) where
  one := by simp [gaussE_apply]
  ibp i P := by
    rw [gaussE_apply, gaussE_apply]
    have h := stein_coordinate i (fun x ↦ MvPolynomial.eval x P)
      (fun x ↦ MvPolynomial.eval x (MvPolynomial.pderiv i P)) (integrable_eval P)
      (integrable_eval _)
      ((integrable_eval (MvPolynomial.X i * P)).congr (Filter.Eventually.of_forall fun x ↦ by
        simp only [map_mul, MvPolynomial.eval_X]))
      fun x ↦ by
        have h := hasDerivAt_eval_update P x i (x i)
        rwa [Function.update_eq_self] at h
    rw [h]
    exact integral_congr_ae (Filter.Eventually.of_forall fun x ↦ by
      simp only [map_mul, MvPolynomial.eval_X])

lemma gaussE_mul_self_nonneg {d : ℕ} (P : MvPolynomial (Fin d) ℝ) : 0 ≤ gaussE d (P * P) := by
  rw [gaussE_apply]
  exact integral_nonneg fun x ↦ by simp only [map_mul]; exact mul_self_nonneg _

end

end Chaos.Core
