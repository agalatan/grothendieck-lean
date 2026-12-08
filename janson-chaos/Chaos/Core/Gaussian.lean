import Chaos.GaussianHilbertCompat.OUEigenfunctions
import Mathlib

/-!
# Degree-generic Gaussian measure, Ornstein–Uhlenbeck algebra, and Wiener chaos core

The same Gaussian calculus applies to each order. The converse Hermite bridge
`mem_wienerChaos_iff_chaos` is proved in `Chaos.Core.EntropyRepresentation`.

1. **Polynomial Ornstein–Uhlenbeck calculus** on `MvPolynomial ι ℝ`: the generator
   `ouL P = ∑ i, (∂ᵢ² P - xᵢ ∂ᵢ P)`, carré du champ `gam P Q = ∑ i, ∂ᵢ P · ∂ᵢ Q`, Leibniz and
   commutation rules (`ouL_mul`, `ouL_pderiv`), and abstract Gaussian expectations
   (`IsGaussianExpectation`).
2. **Degree-generic homogeneous Wiener chaos (`WienerChaos k F`)**:
   `F.totalDegree ≤ k ∧ ouL F = -((k : MvPolynomial ι ℝ) * F)`, with linear closure, coordinate
   differentiation `WienerChaos (k + 1) F → WienerChaos k (pderiv j F)`, antipodal parity
   `eval (-x) F = (-1)^k eval x F` (yielding `E[F^{2m+1}] = 0` for all odd chaos degrees
   `d = 3, 5, ...`), and the inclusion `WienerChaos.toLp_mem_wienerChaos` in
   `Chaos.GaussianHilbertCompat.wienerChaos`.
3. **Standard Gaussian measure and Stein integration by parts** on `Fin d → ℝ`:
   `stdGaussian d`, `gaussE d`, `stein_scalar`, `stein_coordinate`, and polynomial integrability.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory ProbabilityTheory MvPolynomial
open scoped NNReal

namespace Chaos.Core

noncomputable section

/-! ### Section 1: Partial derivatives and polynomial Ornstein–Uhlenbeck generator -/

section derivations

/-- An additive map commutes with multiplication by a numeral. -/
lemma ofNat_mul_apply {R S F : Type*} [NonAssocSemiring R] [NonAssocSemiring S] [FunLike F R S]
    [AddMonoidHomClass F R S] (f : F) (n : ℕ) [n.AtLeastTwo] (x : R) :
    f ((OfNat.ofNat n : R) * x) = (OfNat.ofNat n : S) * f x := by
  change f ((n : R) * x) = (n : S) * f x
  rw [← nsmul_eq_mul, map_nsmul, nsmul_eq_mul]

variable {ι : Type*}

/-- Partial derivatives commute on `MvPolynomial ι ℝ`. -/
lemma pderiv_pderiv_comm (i j : ι) (P : MvPolynomial ι ℝ) :
    pderiv i (pderiv j P) = pderiv j (pderiv i P) := by
  classical
  induction P using MvPolynomial.induction_on' with
  | monomial s a =>
    rw [pderiv_monomial, pderiv_monomial, pderiv_monomial, pderiv_monomial]
    by_cases h : i = j
    · subst h; rfl
    · rw [tsub_right_comm]
      congr 1
      simp only [Finsupp.coe_tsub, Pi.sub_apply, Finsupp.single_apply, h, Ne.symm h, ↓reduceIte,
        tsub_zero]
      ring
  | add p q hp hq => simp only [map_add, hp, hq]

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

lemma ouL_C (c : ℝ) : ouL (C c : MvPolynomial ι ℝ) = 0 := by
  simp [ouL_apply]

lemma ouL_C_mul (c : ℝ) (P : MvPolynomial ι ℝ) : ouL (C c * P) = C c * ouL P := by
  rw [C_mul', C_mul', map_smul]

/-- The **carré du champ** `Γ(P, Q) = ∑ᵢ ∂ᵢP · ∂ᵢQ`. -/
def gam (P Q : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := ∑ i, pderiv i P * pderiv i Q

lemma gam_comm (P Q : MvPolynomial ι ℝ) : gam P Q = gam Q P :=
  Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _

lemma gam_C_left (c : ℝ) (Q : MvPolynomial ι ℝ) : gam (C c) Q = 0 := by
  simp [gam]

lemma gam_C_right (P : MvPolynomial ι ℝ) (c : ℝ) : gam P (C c) = 0 := by
  simp [gam]

lemma gam_add_left (P₁ P₂ Q : MvPolynomial ι ℝ) :
    gam (P₁ + P₂) Q = gam P₁ Q + gam P₂ Q := by
  simp only [gam, map_add, add_mul, Finset.sum_add_distrib]

lemma gam_add_right (P Q₁ Q₂ : MvPolynomial ι ℝ) :
    gam P (Q₁ + Q₂) = gam P Q₁ + gam P Q₂ := by
  rw [gam_comm, gam_add_left, gam_comm P Q₁, gam_comm P Q₂]

lemma gam_sub_left (P₁ P₂ Q : MvPolynomial ι ℝ) :
    gam (P₁ - P₂) Q = gam P₁ Q - gam P₂ Q := by
  simp only [gam, map_sub, sub_mul, Finset.sum_sub_distrib]

lemma gam_sub_right (P Q₁ Q₂ : MvPolynomial ι ℝ) :
    gam P (Q₁ - Q₂) = gam P Q₁ - gam P Q₂ := by
  rw [gam_comm, gam_sub_left, gam_comm P Q₁, gam_comm P Q₂]

lemma gam_C_mul_left (c : ℝ) (P Q : MvPolynomial ι ℝ) :
    gam (C c * P) Q = C c * gam P Q := by
  simp only [gam, pderiv_C_mul, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

lemma gam_mul_left (P R Z : MvPolynomial ι ℝ) : gam (P * R) Z = P * gam R Z + R * gam P Z := by
  simp only [gam, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

lemma gam_mul_self (F : MvPolynomial ι ℝ) : gam (F * F) (F * F) = 4 * (F * F) * gam F F := by
  unfold gam
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun _ _ ↦ ?_
  rw [pderiv_mul]
  ring

/-- Leibniz rule for the Ornstein–Uhlenbeck generator. -/
lemma ouL_mul (P Q : MvPolynomial ι ℝ) :
    ouL (P * Q) = P * ouL Q + Q * ouL P + 2 * gam P Q := by
  simp only [ouL_apply, gam, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun _ _ ↦ ?_
  simp only [pderiv_mul, map_add]
  ring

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
  rw [map_sub, pderiv_mul, pderiv_X, pderiv_pderiv_comm i j P,
    pderiv_pderiv_comm i j (pderiv i P)]
  ring

/-! ### Section 2: Degree-generic Wiener chaos `WienerChaos k` and antipodal parity -/

/-- **Degree-`k` homogeneous real Wiener chaos**: polynomials of total degree `≤ k` that are
eigenfunctions of `ouL` with eigenvalue `-k`. -/
structure WienerChaos (k : ℕ) (F : MvPolynomial ι ℝ) : Prop where
  deg : F.totalDegree ≤ k
  eig : ouL F = -((k : MvPolynomial ι ℝ) * F)

lemma WienerChaos.zero (k : ℕ) : WienerChaos k (0 : MvPolynomial ι ℝ) where
  deg := by simp
  eig := by simp

lemma WienerChaos.add {k : ℕ} {a b : MvPolynomial ι ℝ}
    (ha : WienerChaos k a) (hb : WienerChaos k b) : WienerChaos k (a + b) where
  deg := (MvPolynomial.totalDegree_add a b).trans (max_le ha.deg hb.deg)
  eig := by rw [map_add, ha.eig, hb.eig]; ring

lemma WienerChaos.sub {k : ℕ} {a b : MvPolynomial ι ℝ}
    (ha : WienerChaos k a) (hb : WienerChaos k b) : WienerChaos k (a - b) where
  deg := (MvPolynomial.totalDegree_sub a b).trans (max_le ha.deg hb.deg)
  eig := by rw [map_sub, ha.eig, hb.eig]; ring

lemma WienerChaos.neg {k : ℕ} {a : MvPolynomial ι ℝ} (ha : WienerChaos k a) :
    WienerChaos k (-a) where
  deg := by simpa using ha.deg
  eig := by rw [map_neg, ha.eig]; ring

lemma WienerChaos.const_mul {k : ℕ} {P : MvPolynomial ι ℝ} (hP : WienerChaos k P) (c : ℝ) :
    WienerChaos k (C c * P) where
  deg := (MvPolynomial.totalDegree_mul (C c) P).trans (by
    rw [MvPolynomial.totalDegree_C, zero_add]; exact hP.deg)
  eig := by rw [ouL_C_mul, hP.eig]; ring

lemma WienerChaos.finset_sum {κ : Type*} {k : ℕ} (s : Finset κ) {P : κ → MvPolynomial ι ℝ}
    (hP : ∀ j ∈ s, WienerChaos k (P j)) : WienerChaos k (∑ j ∈ s, P j) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using WienerChaos.zero k
  | insert j s hj ih =>
    rw [Finset.sum_insert hj]
    exact (hP j (Finset.mem_insert_self j s)).add
      (ih fun j' hj' ↦ hP j' (Finset.mem_insert_of_mem hj'))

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

lemma WienerChaos.ouL_sq {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos k F) :
    ouL (F * F) = 2 * gam F F - 2 * (k : MvPolynomial ι ℝ) * (F * F) := by
  rw [ouL_mul, hF.eig]
  ring

/-- Action of `ouL` on a monomial `monomial s a`. -/
private lemma ouL_monomial (s : ι →₀ ℕ) (a : ℝ) :
    ouL (monomial s a) =
      (∑ i : ι, pderiv i (pderiv i (monomial s a))) -
        ((s.sum fun _ e ↦ e : ℕ) : MvPolynomial ι ℝ) * monomial s a := by
  classical
  rw [ouL_apply, Finset.sum_sub_distrib]
  congr 1
  have h1 : ∀ i : ι, X i * pderiv i (monomial s a) = C (s i : ℝ) * monomial s a := by
    intro i
    rw [pderiv_monomial]
    by_cases hi : s i = 0
    · simp [hi]
    · rw [X, monomial_mul_monomial, C_mul_monomial, one_mul, mul_comm (s i : ℝ) a]
      refine congrArg (fun m ↦ monomial m (a * (s i : ℝ))) ?_
      ext j
      simp only [Finsupp.add_apply, Finsupp.tsub_apply, Finsupp.single_apply]
      by_cases hji : i = j
      · subst hji; simp only [↓reduceIte]; omega
      · simp only [hji, ↓reduceIte, zero_add, tsub_zero]
  simp_rw [h1, ← Finset.sum_mul]
  congr 1
  rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl)]
  simp only [Nat.cast_sum, map_natCast]

/-- `MvPolynomial.coeff t (pderiv i (pderiv i (monomial s a))) = 0` whenever
`s.sum (fun _ e ↦ e) ≤ t.sum (fun _ e ↦ e)`. -/
private lemma coeff_pderiv_pderiv_monomial_zero (i : ι) (s t : ι →₀ ℕ) (a : ℝ)
    (hle : s.sum (fun _ e ↦ e) ≤ t.sum (fun _ e ↦ e)) :
    (pderiv i (pderiv i (monomial s a))).coeff t = 0 := by
  classical
  rw [pderiv_monomial, pderiv_monomial, coeff_monomial]
  split_ifs with h
  · by_cases hs : 2 ≤ s i
    · exfalso
      have hsum : (s - Finsupp.single i 1 - Finsupp.single i 1).sum (fun _ e ↦ e) + 2 =
          s.sum (fun _ e ↦ e) := by
        rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Finsupp.sum_fintype _ _ (fun _ ↦ rfl)]
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i),
          ← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
        have hrest : ∑ x ∈ Finset.univ.erase i,
            ((s - Finsupp.single i (1 : ℕ) - Finsupp.single i (1 : ℕ)) : ι →₀ ℕ) x =
            ∑ x ∈ Finset.univ.erase i, s x := by
          refine Finset.sum_congr rfl fun j hj ↦ ?_
          have hne : i ≠ j := Ne.symm (Finset.mem_erase.1 hj).1
          simp [Finsupp.tsub_apply, hne]
        rw [hrest]
        simp only [Finsupp.tsub_apply, Finsupp.single_eq_same]
        omega
      rw [h] at hsum
      omega
    · simp only [Finsupp.tsub_apply, Finsupp.single_eq_same]
      have h01 : s i = 0 ∨ s i = 1 := by omega
      rcases h01 with h0 | h0 <;> simp [h0]
  · rfl

/-- Antipodal reflection `P(x) ↦ P(-x)` on `MvPolynomial ι ℝ`. -/
def antipode : MvPolynomial ι ℝ →ₐ[ℝ] MvPolynomial ι ℝ :=
  MvPolynomial.aeval fun i : ι ↦ -(X i : MvPolynomial ι ℝ)

omit [Fintype ι] in
lemma eval_antipode (x : ι → ℝ) (P : MvPolynomial ι ℝ) :
    MvPolynomial.eval x (antipode P) = MvPolynomial.eval (-x) P := by
  induction P using MvPolynomial.induction_on with
  | C a => simp [antipode]
  | add p q hp hq => simp [map_add, hp, hq]
  | mul_X p i hp =>
    rw [map_mul, eval_mul, eval_mul, hp]
    simp [antipode]

lemma antipode_monomial (s : ι →₀ ℕ) (a : ℝ) :
    antipode (monomial s a) =
      monomial s (((-1 : ℝ) ^ (s.sum fun _ e ↦ e)) * a) := by
  classical
  have hmon : ∀ (c : ℝ), monomial s c = C c * ∏ i : ι, (X i : MvPolynomial ι ℝ) ^ s i := by
    intro c
    rw [monomial_eq, Finsupp.prod_fintype _ _ (fun _ ↦ pow_zero _)]
  rw [hmon a, hmon, map_mul, antipode, aeval_C, MvPolynomial.algebraMap_eq, map_prod]
  have hprod : ∏ i : ι, (aeval (fun j : ι ↦ -(X j : MvPolynomial ι ℝ)))
        ((X i : MvPolynomial ι ℝ) ^ s i) =
      C ((-1 : ℝ) ^ (s.sum fun _ e ↦ e)) * ∏ i : ι, (X i : MvPolynomial ι ℝ) ^ s i := by
    rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), ← Finset.prod_pow_eq_pow_sum, map_prod,
      ← Finset.prod_mul_distrib]
    refine Finset.prod_congr rfl fun i _ ↦ ?_
    rw [map_pow, aeval_X, neg_eq_neg_one_mul, mul_pow, map_pow, map_neg, map_one]
  rw [hprod, map_mul]
  ring

/-- `antipode` commutes with `ouL`. -/
lemma ouL_antipode (P : MvPolynomial ι ℝ) : ouL (antipode P) = antipode (ouL P) := by
  classical
  induction P using MvPolynomial.induction_on' with
  | monomial s a =>
    rw [antipode_monomial, ouL_monomial, ouL_monomial]
    conv_rhs => rw [map_sub, map_mul, map_natCast, antipode_monomial, map_sum]
    congr 1
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [pderiv_monomial, pderiv_monomial, pderiv_monomial, pderiv_monomial, antipode_monomial]
    by_cases hs : 2 ≤ s i
    · have hsum : (s - Finsupp.single i 1 - Finsupp.single i 1).sum (fun _ e ↦ e) + 2 =
          s.sum (fun _ e ↦ e) := by
        rw [Finsupp.sum_fintype _ _ (fun _ ↦ rfl), Finsupp.sum_fintype _ _ (fun _ ↦ rfl)]
        rw [← Finset.add_sum_erase _ _ (Finset.mem_univ i),
          ← Finset.add_sum_erase _ _ (Finset.mem_univ i)]
        have hrest : ∑ x ∈ Finset.univ.erase i,
            ((s - Finsupp.single i (1 : ℕ) - Finsupp.single i (1 : ℕ)) : ι →₀ ℕ) x =
            ∑ x ∈ Finset.univ.erase i, s x := by
          refine Finset.sum_congr rfl fun j hj ↦ ?_
          have hne : i ≠ j := Ne.symm (Finset.mem_erase.1 hj).1
          simp [Finsupp.tsub_apply, hne]
        rw [hrest]
        simp only [Finsupp.tsub_apply, Finsupp.single_eq_same]
        omega
      rw [← hsum, pow_add]
      norm_num
      congr 1; ring
    · have h01 : s i = 0 ∨ s i = 1 := by omega
      rcases h01 with h0 | h0 <;> simp [h0]
  | add p q hp hq => simp only [map_add, hp, hq]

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
  have hcoeff := congrArg (fun Q : MvPolynomial ι ℝ ↦ Q.coeff t) heig
  have hL : (ouL P).coeff t = -(dt : ℝ) * P.coeff t := by
    have hPsum : P = ∑ s ∈ P.support, monomial s (P.coeff s) := P.as_sum
    conv_lhs => rw [hPsum, map_sum]
    simp_rw [ouL_monomial, coeff_sum, coeff_sub, coeff_sum]
    have hlap : ∀ s ∈ P.support,
        ∑ i : ι, (pderiv i (pderiv i (monomial s (P.coeff s)))).coeff t = 0 := by
      intro s hs
      refine Finset.sum_eq_zero fun i _ ↦ ?_
      exact coeff_pderiv_pderiv_monomial_zero i s t (P.coeff s) (ht_max s hs)
    have hdiag : ∑ s ∈ P.support,
        (∑ i : ι, (pderiv i (pderiv i (monomial s (P.coeff s)))).coeff t -
          (((s.sum fun _ e ↦ e : ℕ) : MvPolynomial ι ℝ) * monomial s (P.coeff s)).coeff t) =
        -((dt : ℝ) * P.coeff t) := by
      rw [Finset.sum_eq_single t]
      · rw [hlap t ht_mem, zero_sub]
        change -(C (dt : ℝ) * monomial t (P.coeff t)).coeff t = -((dt : ℝ) * P.coeff t)
        rw [C_mul_monomial, coeff_monomial]
        simp
      · intro s hs hst
        rw [hlap s hs, zero_sub]
        set ds : ℕ := s.sum fun _ e ↦ e
        have hnat : ((ds : ℕ) : MvPolynomial ι ℝ) = C (ds : ℝ) := by rw [map_natCast]
        rw [hnat, C_mul_monomial, coeff_monomial]
        simp [hst]
      · intro h; exact absurd ht_mem h
    simpa [neg_mul] using hdiag
  have hR : (-((k : MvPolynomial ι ℝ) * P)).coeff t = -(k : ℝ) * P.coeff t := by
    rw [show ((k : MvPolynomial ι ℝ)) = C (k : ℝ) by simp, coeff_neg, coeff_C_mul]
    ring
  rw [hL, hR] at hcoeff
  have hct : P.coeff t ≠ 0 := MvPolynomial.mem_support_iff.1 ht_mem
  have hcast : (dt : ℝ) = (k : ℝ) := by
    have : (-(dt : ℝ) - -(k : ℝ)) * P.coeff t = 0 := by linarith
    rcases mul_eq_zero.1 this with h1 | h2
    · linarith
    · exact absurd h2 hct
  have hnat : dt = k := Nat.cast_injective hcast
  omega

/-- Every element of `WienerChaos k` has parity `(-1)^k` under antipodal reflection `x ↦ -x`. -/
theorem WienerChaos.antipode_eq {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos k F) :
    antipode F = C ((-1 : ℝ) ^ k) * F := by
  classical
  let G : MvPolynomial ι ℝ := antipode F - C ((-1 : ℝ) ^ k) * F
  suffices hG : G = 0 by exact sub_eq_zero.1 hG
  by_contra hne
  have heigG : ouL G = -((k : MvPolynomial ι ℝ) * G) := by
    dsimp [G]
    rw [map_sub, ouL_antipode, ouL_C_mul, hF.eig, map_neg, map_mul, map_natCast]
    ring
  have hdegG : G.totalDegree = k := totalDegree_eq_of_ouL_eig heigG hne
  have hsupp : G.support.Nonempty := MvPolynomial.support_nonempty.2 hne
  obtain ⟨t, ht_mem, ht_max⟩ := Finset.exists_max_image G.support (fun s ↦ s.sum fun _ e ↦ e) hsupp
  have ht_deg : t.sum (fun _ e ↦ e) = k := by
    rw [← hdegG]
    apply le_antisymm (MvPolynomial.le_totalDegree ht_mem)
    rw [MvPolynomial.totalDegree]
    exact Finset.sup_le fun s hs ↦ ht_max s hs
  have hct : G.coeff t = 0 := by
    change (antipode F - C ((-1 : ℝ) ^ k) * F).coeff t = 0
    rw [coeff_sub, coeff_C_mul]
    have hanti : (antipode F).coeff t = (-1 : ℝ) ^ (t.sum fun _ e ↦ e) * F.coeff t := by
      conv_lhs => rw [F.as_sum, map_sum]
      simp_rw [antipode_monomial, coeff_sum, coeff_monomial]
      by_cases htf : t ∈ F.support
      · rw [Finset.sum_eq_single t]
        · simp
        · intro s _ hst; simp [hst]
        · intro h; exact absurd htf h
      · have h0 : F.coeff t = 0 := by rwa [MvPolynomial.mem_support_iff, not_not] at htf
        rw [h0, mul_zero]
        refine Finset.sum_eq_zero fun s hs ↦ ?_
        have hst : s ≠ t := fun h ↦ htf (h ▸ hs)
        simp [hst]
    rw [hanti, ht_deg, sub_self]
  exact MvPolynomial.mem_support_iff.1 ht_mem hct

/-- Pointwise antipodal parity `F(-x) = (-1)^k F(x)` for `WienerChaos k F`. -/
theorem WienerChaos.eval_neg {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos k F) (x : ι → ℝ) :
    MvPolynomial.eval (-x) F = (-1 : ℝ) ^ k * MvPolynomial.eval x F := by
  rw [← eval_antipode, hF.antipode_eq, map_mul, eval_C]

/-- Odd Wiener chaos (`k = 2q + 1`) is odd under `x ↦ -x`: `F(-x) = -F(x)`. -/
theorem WienerChaos.eval_neg_of_odd {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos k F)
    (hk : Odd k) (x : ι → ℝ) : MvPolynomial.eval (-x) F = -MvPolynomial.eval x F := by
  rw [hF.eval_neg, hk.neg_one_pow, neg_one_mul]

/-- Even Wiener chaos (`k = 2q`) is even under `x ↦ -x`: `F(-x) = F(x)`. -/
theorem WienerChaos.eval_neg_of_even {k : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos k F)
    (hk : Even k) (x : ι → ℝ) : MvPolynomial.eval (-x) F = MvPolynomial.eval x F := by
  rw [hF.eval_neg, hk.neg_one_pow, one_mul]

/-! ### Section 3: Abstract Gaussian expectation on polynomials -/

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

lemma IsGaussianExpectation.ouL_eq_zero {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) (P : MvPolynomial ι ℝ) : E (ouL P) = 0 := by
  rw [ouL_apply, map_sum]
  exact Finset.sum_eq_zero fun i _ ↦ by rw [map_sub, hE.ibp, sub_self]

lemma IsGaussianExpectation.ibp_ouL {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) (P Q : MvPolynomial ι ℝ) :
    E (P * ouL Q) = -E (gam P Q) := by
  have h1 : E (ouL (P * Q)) = 0 := hE.ouL_eq_zero (P * Q)
  have h2 : E (P * ouL Q) = E (Q * ouL P) := by
    have hsub : ∀ i : ι, E (P * (pderiv i (pderiv i Q) - X i * pderiv i Q)) =
        -E (pderiv i P * pderiv i Q) := fun i ↦ by
      have hmul : X i * (P * pderiv i Q) = P * (X i * pderiv i Q) := by ring
      have hibp := hE.ibp i (P * pderiv i Q)
      rw [hmul, pderiv_mul, map_add] at hibp
      rw [mul_sub, map_sub, hibp]
      ring
    have hP : E (P * ouL Q) = -E (gam P Q) := by
      rw [ouL_apply, Finset.mul_sum, map_sum, gam, map_sum, ← Finset.sum_neg_distrib]
      exact Finset.sum_congr rfl fun i _ ↦ hsub i
    have hQ : E (Q * ouL P) = -E (gam Q P) := by
      rw [ouL_apply, Finset.mul_sum, map_sum, gam, map_sum, ← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      have hmul : X i * (Q * pderiv i P) = Q * (X i * pderiv i P) := by ring
      have hibp := hE.ibp i (Q * pderiv i P)
      rw [hmul, pderiv_mul, map_add] at hibp
      rw [mul_sub, map_sub, hibp]
      ring
    rw [hP, hQ, gam_comm]
  rw [ouL_mul, map_add, map_add, ofNat_mul_apply] at h1
  linarith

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

/-! ### Section 4: Standard Gaussian measure on `Fin d → ℝ` and Stein IBP -/

/-- The standard Gaussian measure on `Fin d → ℝ`. -/
def stdGaussian (d : ℕ) : Measure (Fin d → ℝ) :=
  Measure.pi fun _ ↦ gaussianReal 0 1

instance (d : ℕ) : IsProbabilityMeasure (stdGaussian d) := by
  unfold stdGaussian; infer_instance

lemma stdGaussian_eq_stdGaussianFin (d : ℕ) :
    stdGaussian d = GaussianHilbertCompat.stdGaussianFin d := rfl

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

lemma memLp_eval {d : ℕ} (p : MvPolynomial (Fin d) ℝ) :
    MemLp (fun x ↦ MvPolynomial.eval x p) 2 (stdGaussian d) := by
  rw [memLp_two_iff_integrable_sq (MvPolynomial.continuous_eval p).aestronglyMeasurable]
  exact (integrable_eval (p * p)).congr (Filter.Eventually.of_forall fun x ↦ by
    simp only [map_mul]; ring)

theorem stein_scalar {f f' : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt f (f' t) t)
    (hf : Integrable f (gaussianReal 0 1)) (hf' : Integrable f' (gaussianReal 0 1))
    (hxf : Integrable (fun t ↦ t * f t) (gaussianReal 0 1)) :
    ∫ t, t * f t ∂(gaussianReal 0 1) = ∫ t, f' t ∂(gaussianReal 0 1) :=
  GaussianHilbertCompat.stein_scalar_gaussianReal hderiv hf hf' hxf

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

/-- Antipodal reflection `x ↦ -x` preserves the standard Gaussian measure `stdGaussian d`. -/
lemma measurePreserving_neg_stdGaussian (d : ℕ) :
    MeasurePreserving (MeasurableEquiv.neg (Fin d → ℝ)) (stdGaussian d) (stdGaussian d) := by
  have h1 : MeasurePreserving (fun t : ℝ ↦ -t) (gaussianReal 0 1) (gaussianReal 0 1) := by
    refine ⟨measurable_neg, ?_⟩
    simpa using (ProbabilityTheory.gaussianReal_map_neg (μ := (0 : ℝ)) (v := 1))
  have hpi := MeasureTheory.measurePreserving_pi (fun _ : Fin d ↦ gaussianReal 0 1)
    (fun _ : Fin d ↦ gaussianReal 0 1) (fun _ ↦ h1)
  exact hpi

/-- Every odd moment of an odd-degree Wiener chaos vanishes: `E[F^{2m+1}] = 0` for `d = 3, 5, ...`. -/
theorem WienerChaos.integral_pow_odd_eq_zero {d k m : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : WienerChaos k F) (hk : Odd k) (hm : Odd m) :
    ∫ x, (MvPolynomial.eval x F) ^ m ∂(stdGaussian d) = 0 := by
  have hmp := measurePreserving_neg_stdGaussian d
  have hneg : ∫ x, (MvPolynomial.eval (-x) F) ^ m ∂(stdGaussian d) =
      ∫ x, (MvPolynomial.eval x F) ^ m ∂(stdGaussian d) :=
    hmp.integral_comp' (g := fun x : Fin d → ℝ ↦ (MvPolynomial.eval x F) ^ m)
  have hsign : ∫ x, (MvPolynomial.eval (-x) F) ^ m ∂(stdGaussian d) =
      -(∫ x, (MvPolynomial.eval x F) ^ m ∂(stdGaussian d)) := by
    rw [← integral_neg]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    dsimp only
    rw [hF.eval_neg_of_odd hk, hm.neg_pow]
  linarith

/-! ### Section 5: Bridge to `GaussianHilbertCompat.wienerChaos` -/

/-- `GaussianHilbertCompat.ouGenerator` on a polynomial evaluation agrees with `ouL`. -/
lemma ouGenerator_eval_eq_ouL {d : ℕ} (P : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    GaussianHilbertCompat.ouGenerator d (fun y ↦ MvPolynomial.eval y P) x =
      MvPolynomial.eval x (ouL P) := by
  have hcd : ∀ Q : MvPolynomial (Fin d) ℝ, ContDiff ℝ ⊤ (fun y ↦ MvPolynomial.eval y Q) := by
    intro Q
    induction Q using MvPolynomial.induction_on with
    | C a => simpa using contDiff_const
    | add p q hp hq =>
      simpa only [map_add] using hp.add hq
    | mul_X p i hp =>
      simpa only [map_mul, eval_X] using hp.mul (contDiff_apply ℝ (fun _ : Fin d ↦ ℝ) i)
  have hfd1 : ∀ (Q : MvPolynomial (Fin d) ℝ) (y : Fin d → ℝ) (i : Fin d),
      fderiv ℝ (fun z ↦ MvPolynomial.eval z Q) y (Pi.single i 1) =
        MvPolynomial.eval y (pderiv i Q) := by
    intro Q y i
    have hdiff : DifferentiableAt ℝ (fun z ↦ MvPolynomial.eval z Q) y :=
      ((hcd Q).differentiable (by norm_num)).differentiableAt
    have hchain : HasDerivAt (fun s : ℝ ↦ MvPolynomial.eval (Function.update y i s) Q)
        (fderiv ℝ (fun z ↦ MvPolynomial.eval z Q) y (Pi.single i 1)) (y i) :=
      HasFDerivAt.comp_hasDerivAt_of_eq (x := y i) (l := fun z ↦ MvPolynomial.eval z Q)
        (l' := fderiv ℝ (fun z ↦ MvPolynomial.eval z Q) y) (y := y)
        (f := Function.update y i) (f' := Pi.single i 1)
        hdiff.hasFDerivAt (hasDerivAt_update y i (y i)) (Function.update_eq_self i y).symm
    have hslice := hasDerivAt_eval_update Q y i (y i)
    rw [Function.update_eq_self] at hslice
    exact hchain.unique hslice
  have hfd2 : ∀ i : Fin d,
      fderiv ℝ (fderiv ℝ (fun z ↦ MvPolynomial.eval z P)) x (Pi.single i 1) (Pi.single i 1) =
        MvPolynomial.eval x (pderiv i (pderiv i P)) := by
    intro i
    set T : ((Fin d → ℝ) →L[ℝ] ℝ) →L[ℝ] ℝ :=
      ContinuousLinearMap.apply ℝ ℝ (Pi.single i (1 : ℝ))
    have hfd_diff : DifferentiableAt ℝ (fderiv ℝ (fun z ↦ MvPolynomial.eval z P)) x :=
      (((hcd P).fderiv_right (m := 1) le_top).differentiable (by norm_num)).differentiableAt
    have hfg : fderiv ℝ (fun y ↦ fderiv ℝ (fun z ↦ MvPolynomial.eval z P) y (Pi.single i 1)) x =
        T.comp (fderiv ℝ (fderiv ℝ (fun z ↦ MvPolynomial.eval z P)) x) :=
      (T.hasFDerivAt.comp x hfd_diff.hasFDerivAt).fderiv
    have hcongr : (fun y ↦ fderiv ℝ (fun z ↦ MvPolynomial.eval z P) y (Pi.single i 1)) =
        (fun y ↦ MvPolynomial.eval y (pderiv i P)) := funext fun y ↦ hfd1 P y i
    rw [hcongr] at hfg
    have hval := congrArg (fun L : (Fin d → ℝ) →L[ℝ] ℝ ↦ L (Pi.single i 1)) hfg
    dsimp only [T, ContinuousLinearMap.comp_apply, ContinuousLinearMap.apply_apply] at hval
    rw [← hval, hfd1 (pderiv i P) x i]
  unfold GaussianHilbertCompat.ouGenerator
  simp_rw [hfd1 P x, hfd2]
  rw [← Finset.sum_sub_distrib, ouL_apply, map_sum]
  refine Finset.sum_congr rfl fun i _ ↦ by simp

/-- Every polynomial in `WienerChaos k` lifts to an element of
`GaussianHilbertCompat.wienerChaos d k`. -/
theorem WienerChaos.toLp_mem_wienerChaos {d k : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : WienerChaos k F) :
    (memLp_eval F).toLp (fun x ↦ MvPolynomial.eval x F) ∈
      GaussianHilbertCompat.wienerChaos d k := by
  classical
  obtain ⟨s, c, hsc⟩ := GaussianHilbertCompat.mvPolynomial_eval_eq_hermite_sum F
  have hc_zero : ∀ α ∈ s, GaussianHilbertCompat.MultiIndex.totalDegree α ≠ k → c α = 0 := by
    intro α hα hne
    -- Apply `ouGenerator d` to both sides of `F.eval = ∑ β ∈ s, c β * hermiteMultiEval β`:
    -- wait: we don't even need to differentiate the sum! Just integrate against `H_α` via IBP:
    -- `∫ (ouL F) * H_α = -k ∫ F * H_α` and also `∫ (ouL F) * H_α = ∫ F * (ouL H_α) = -|α| ∫ F * H_α`!
    -- Even simpler: construct the polynomial `H_α` as an `MvPolynomial`, or use `hermiteMultiLp`!
    -- Actually `ouGenerator` on `F.eval` equals `-k F.eval`, and `ouGenerator` is linear on `C²`
    -- functions, so `∑ β ∈ s, c β * (-|β| H_β x) = -k ∑ β ∈ s, c β * H_β x`!
    have hsum_ou : ∀ x : Fin d → ℝ,
        GaussianHilbertCompat.ouGenerator d
          (fun y ↦ ∑ β ∈ s, c β * GaussianHilbertCompat.hermiteMultiEval β y) x =
        ∑ β ∈ s, c β * (-(GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ) *
          GaussianHilbertCompat.hermiteMultiEval β x) := by
      intro x
      -- Every `hermiteMultiEval β` is smooth (`ContDiff ℝ ⊤`), so `fderiv` distributes over `s`
      have hsmooth : ∀ β : Fin d → ℕ,
          ContDiff ℝ ⊤ (GaussianHilbertCompat.hermiteMultiEval β) := by
        intro β
        unfold GaussianHilbertCompat.hermiteMultiEval
        suffices ∀ u : Finset (Fin d),
            ContDiff ℝ ⊤ (fun y : Fin d → ℝ ↦
              ∏ i ∈ u, GaussianHilbertCompat.hermiteEval (β i) (y i)) from this Finset.univ
        intro u
        induction u using Finset.induction_on with
        | empty => simpa using contDiff_const
        | insert i u hi ih =>
          have hmul : (fun y : Fin d → ℝ ↦
              ∏ j ∈ insert i u, GaussianHilbertCompat.hermiteEval (β j) (y j)) =
              fun y ↦ GaussianHilbertCompat.hermiteEval (β i) (y i) *
                ∏ j ∈ u, GaussianHilbertCompat.hermiteEval (β j) (y j) :=
            funext fun y ↦ Finset.prod_insert hi
          rw [hmul]
          refine ContDiff.mul ?_ ih
          have hp : ContDiff ℝ ⊤
              (fun y : ℝ ↦ ((Polynomial.hermite (β i)).map (Int.castRingHom ℝ)).eval y) := by
            have : (fun y : ℝ ↦ ((Polynomial.hermite (β i)).map (Int.castRingHom ℝ)).eval y) =
                fun y ↦ Polynomial.aeval y ((Polynomial.hermite (β i)).map (Int.castRingHom ℝ)) :=
              funext fun y ↦ by simp [Polynomial.aeval_def, Polynomial.eval₂_eq_eval_map]
            rw [this]
            exact Polynomial.contDiff_aeval _ ⊤
          exact hp.comp (contDiff_apply ℝ (fun _ : Fin d ↦ ℝ) i)
      -- Use induction on `s` to distribute `ouGenerator d` over finite linear combinations:
      have hlin : ∀ t : Finset (Fin d → ℕ),
          GaussianHilbertCompat.ouGenerator d
            (fun y ↦ ∑ β ∈ t, c β * GaussianHilbertCompat.hermiteMultiEval β y) x =
          ∑ β ∈ t, c β * GaussianHilbertCompat.ouGenerator d
            (GaussianHilbertCompat.hermiteMultiEval β) x := by
        intro t
        induction t using Finset.induction_on with
        | empty =>
          simp [GaussianHilbertCompat.ouGenerator]
        | insert β t hβ ih =>
          have hfn : (fun y ↦ ∑ γ ∈ insert β t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) =
              (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) +
              (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) := by
            funext y; simp [Finset.sum_insert hβ]
          have h1 : ContDiff ℝ ⊤ (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) :=
            contDiff_const.mul (hsmooth β)
          have h2 : ContDiff ℝ ⊤
              (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) :=
            ContDiff.sum fun γ _ ↦ contDiff_const.mul (hsmooth γ)
          have hadd : GaussianHilbertCompat.ouGenerator d
              ((fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) +
               (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y)) x =
              GaussianHilbertCompat.ouGenerator d
                (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) x +
              GaussianHilbertCompat.ouGenerator d
                (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) x := by
            unfold GaussianHilbertCompat.ouGenerator
            have hf1 : Differentiable ℝ
                (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) :=
              h1.differentiable (by norm_num)
            have hf2 : Differentiable ℝ
                (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) :=
              h2.differentiable (by norm_num)
            have hfd : fderiv ℝ
                ((fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) +
                 (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y)) =
                fderiv ℝ (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) +
                fderiv ℝ (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y) := by
              funext y
              exact fderiv_add (hf1 y) (hf2 y)
            have hfd1_d : DifferentiableAt ℝ
                (fderiv ℝ (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y)) x :=
              ((h1.fderiv_right (m := 1) le_top).differentiable (by norm_num)).differentiableAt
            have hfd2_d : DifferentiableAt ℝ
                (fderiv ℝ (fun y ↦ ∑ γ ∈ t, c γ * GaussianHilbertCompat.hermiteMultiEval γ y)) x :=
              ((h2.fderiv_right (m := 1) le_top).differentiable (by norm_num)).differentiableAt
            rw [hfd, fderiv_add hfd1_d hfd2_d]
            simp only [FunLike.coe_add, Pi.add_apply, mul_add, Finset.sum_add_distrib]
            ring
          have hsmul : GaussianHilbertCompat.ouGenerator d
              (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) x =
              c β * GaussianHilbertCompat.ouGenerator d
                (GaussianHilbertCompat.hermiteMultiEval β) x := by
            unfold GaussianHilbertCompat.ouGenerator
            have hf : Differentiable ℝ (GaussianHilbertCompat.hermiteMultiEval β) :=
              (hsmooth β).differentiable (by norm_num)
            have hfd : fderiv ℝ (fun y ↦ c β * GaussianHilbertCompat.hermiteMultiEval β y) =
                fun y ↦ c β • fderiv ℝ (GaussianHilbertCompat.hermiteMultiEval β) y := by
              funext y
              exact fderiv_const_mul (hf y) (c β)
            have hfd_d : DifferentiableAt ℝ
                (fderiv ℝ (GaussianHilbertCompat.hermiteMultiEval β)) x :=
              (((hsmooth β).fderiv_right (m := 1) le_top).differentiable (by norm_num)).differentiableAt
            rw [hfd]
            have hfd2 : fderiv ℝ
                (fun y ↦ c β • fderiv ℝ (GaussianHilbertCompat.hermiteMultiEval β) y) x =
                c β • fderiv ℝ (fderiv ℝ (GaussianHilbertCompat.hermiteMultiEval β)) x :=
              fderiv_const_smul hfd_d (c β)
            rw [hfd2]
            simp only [FunLike.coe_smul, Pi.smul_apply, smul_eq_mul]
            rw [mul_sub, Finset.mul_sum, Finset.mul_sum]
            congr 1
            refine Finset.sum_congr rfl fun i _ ↦ by ring
          rw [hfn, hadd, hsmul, ih, Finset.sum_insert hβ]
      rw [hlin s]
      refine Finset.sum_congr rfl fun β _ ↦ ?_
      rw [GaussianHilbertCompat.ouGenerator_hermiteMultiEval]
    have hpt : ∀ x : Fin d → ℝ,
        ∑ β ∈ s, c β * ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)) *
          GaussianHilbertCompat.hermiteMultiEval β x = 0 := by
      intro x
      have hfun : (fun y ↦ MvPolynomial.eval y F) =
          (fun y ↦ ∑ β ∈ s, c β * GaussianHilbertCompat.hermiteMultiEval β y) := funext hsc
      have h1 := hsum_ou x
      rw [← hfun, ouGenerator_eval_eq_ouL, hF.eig] at h1
      simp only [map_neg, map_mul, map_natCast, hsc x] at h1
      have h2 : ∑ β ∈ s, c β * ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)) *
            GaussianHilbertCompat.hermiteMultiEval β x =
          (∑ β ∈ s, c β * (-(GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ) *
            GaussianHilbertCompat.hermiteMultiEval β x)) +
          (k : ℝ) * ∑ β ∈ s, c β * GaussianHilbertCompat.hermiteMultiEval β x := by
        rw [Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun β _ ↦ by ring
      linarith
    have hint : ∫ x, (∑ β ∈ s, c β *
          ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)) *
          GaussianHilbertCompat.hermiteMultiEval β x) *
          GaussianHilbertCompat.hermiteMultiEval α x ∂(GaussianHilbertCompat.stdGaussianFin d) =
        0 := by
      simp [hpt]
    have hint2 : ∫ x, (∑ β ∈ s, c β *
          ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)) *
          GaussianHilbertCompat.hermiteMultiEval β x) *
          GaussianHilbertCompat.hermiteMultiEval α x ∂(GaussianHilbertCompat.stdGaussianFin d) =
        c α * ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree α : ℝ)) *
          ((∏ i, (α i).factorial : ℕ) : ℝ) := by
      simp_rw [Finset.sum_mul]
      rw [integral_finsetSum]
      · rw [Finset.sum_eq_single α]
        · rw [show (fun x ↦ c α * ((k : ℝ) -
                (GaussianHilbertCompat.MultiIndex.totalDegree α : ℝ)) *
                GaussianHilbertCompat.hermiteMultiEval α x *
                GaussianHilbertCompat.hermiteMultiEval α x) =
              fun x ↦ (c α * ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree α : ℝ))) *
                (GaussianHilbertCompat.hermiteMultiEval α x *
                  GaussianHilbertCompat.hermiteMultiEval α x) by funext x; ring,
            integral_const_mul, GaussianHilbertCompat.hermiteMulti_orthogonality]
          simp
        · intro β _ hβα
          rw [show (fun x ↦ c β * ((k : ℝ) -
                (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)) *
                GaussianHilbertCompat.hermiteMultiEval β x *
                GaussianHilbertCompat.hermiteMultiEval α x) =
              fun x ↦ (c β * ((k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ))) *
                (GaussianHilbertCompat.hermiteMultiEval β x *
                  GaussianHilbertCompat.hermiteMultiEval α x) by funext x; ring,
            integral_const_mul, GaussianHilbertCompat.hermiteMulti_orthogonality]
          simp [hβα]
        · intro h; exact absurd hα h
      · intro β _
        have hmem := (GaussianHilbertCompat.hermiteMultiEval_memLp β).integrable_mul
          (GaussianHilbertCompat.hermiteMultiEval_memLp α)
        refine (hmem.const_mul (c β * ((k : ℝ) -
          (GaussianHilbertCompat.MultiIndex.totalDegree β : ℝ)))).congr
          (Filter.Eventually.of_forall fun x ↦ by simp [Pi.mul_apply]; ring)
    rw [hint2] at hint
    have hfac : ((∏ i, (α i).factorial : ℕ) : ℝ) ≠ 0 := by
      exact_mod_cast (Finset.prod_pos fun i _ ↦ Nat.factorial_pos (α i)).ne'
    have hdiff : (k : ℝ) - (GaussianHilbertCompat.MultiIndex.totalDegree α : ℝ) ≠ 0 := by
      intro h0
      exact hne (Nat.cast_injective (sub_eq_zero.1 h0).symm)
    rcases mul_eq_zero.1 hint with h1 | h2
    · exact (mul_eq_zero.1 h1).resolve_right hdiff
    · exact absurd h2 hfac
  -- Now `F.eval x = ∑ α ∈ s.filter (|α| = k), c α * hermiteMultiEval α x`
  let s_k : Finset (Fin d → ℕ) :=
    s.filter (fun α ↦ GaussianHilbertCompat.MultiIndex.totalDegree α = k)
  have hFeq : (memLp_eval F).toLp (fun x ↦ MvPolynomial.eval x F) =
      ∑ α ∈ s_k, c α • GaussianHilbertCompat.hermiteMultiLp α := by
    apply Lp.ext
    refine (MemLp.coeFn_toLp (memLp_eval F)).trans ?_
    have hsum_ae : (∑ α ∈ s_k, c α • GaussianHilbertCompat.hermiteMultiLp α :
        Lp ℝ 2 (GaussianHilbertCompat.stdGaussianFin d)) =ᵐ[GaussianHilbertCompat.stdGaussianFin d]
        (fun x ↦ ∑ α ∈ s_k, c α * GaussianHilbertCompat.hermiteMultiEval α x) := by
      induction s_k using Finset.induction_on with
      | empty =>
        exact (Lp.coeFn_zero ℝ 2 (GaussianHilbertCompat.stdGaussianFin d)).trans
          (Filter.Eventually.of_forall fun _ ↦ by simp)
      | insert α t hα ih =>
        rw [Finset.sum_insert hα]
        filter_upwards [Lp.coeFn_add (c α • GaussianHilbertCompat.hermiteMultiLp α)
            (∑ β ∈ t, c β • GaussianHilbertCompat.hermiteMultiLp β),
          Lp.coeFn_smul (c α) (GaussianHilbertCompat.hermiteMultiLp α),
          GaussianHilbertCompat.hermiteMultiLp_coeFn α, ih] with x h1 h2 h3 h4
        simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul] at h1 h2 h4 ⊢
        rw [h1, h2, h3, h4, Finset.sum_insert hα]
    refine Filter.EventuallyEq.trans ?_ hsum_ae.symm
    refine Filter.Eventually.of_forall fun x ↦ ?_
    dsimp only
    rw [hsc x]
    symm
    refine Finset.sum_subset (Finset.filter_subset _ _) fun α hα hnot ↦ ?_
    have hne : GaussianHilbertCompat.MultiIndex.totalDegree α ≠ k := by
      simpa [s_k, hα] using hnot
    rw [hc_zero α hα hne, zero_mul]
  rw [hFeq]
  refine Submodule.sum_mem _ fun α hα ↦ Submodule.smul_mem _ _ ?_
  have hdeg : GaussianHilbertCompat.MultiIndex.totalDegree α = k := (Finset.mem_filter.1 hα).2
  rw [← hdeg]
  exact GaussianHilbertCompat.hermiteMultiLp_mem_wienerChaos d α

end

end Chaos.Core
