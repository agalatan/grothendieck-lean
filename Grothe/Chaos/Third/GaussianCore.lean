import Mathlib

/-!
# Standalone Gaussian, Ornstein–Uhlenbeck, and 3-tensor calculus for `Grothe/Chaos/Third`

This self-contained `Mathlib`-only module develops the polynomial Ornstein–Uhlenbeck algebra,
standard Gaussian expectation and coordinate Stein integration by parts on `Fin d → ℝ`, circular
rotation derivations `rotD`, real 3-tensor contractions (`kerG`, `kerC`, `kerS`, `tenS`, `tenH`,
`tenV`, `tenT3`, `tenT4`, `tenQ`, `tenU2`, `tenDU`, `cQ`), and elementary Cauchy–Schwarz trace
bounds needed by `Grothe/Chaos/Third/`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory ProbabilityTheory MvPolynomial
open scoped NNReal

namespace Grothe.Chaos.Third

noncomputable section

/-! ### Section 1: Polynomial Ornstein–Uhlenbeck generator and `Chaos3` -/

section derivations

/-- An additive map commutes with multiplication by a numeral. -/
lemma ofNat_mul_apply {R S F : Type*} [NonAssocSemiring R] [NonAssocSemiring S] [FunLike F R S]
    [AddMonoidHomClass F R S] (f : F) (n : ℕ) [n.AtLeastTwo] (x : R) :
    f ((OfNat.ofNat n : R) * x) = (OfNat.ofNat n : S) * f x := by
  change f ((n : R) * x) = (n : S) * f x
  rw [← nsmul_eq_mul, map_nsmul, nsmul_eq_mul]

variable {ι : Type*}

/-- Partial derivatives commute. -/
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

end derivations

section ou_algebra

variable {ι : Type*} [Fintype ι]

/-- The **Ornstein–Uhlenbeck generator** `Σᵢ (∂ᵢ² − xᵢ ∂ᵢ)`. -/
def ouL : MvPolynomial ι ℝ →ₗ[ℝ] MvPolynomial ι ℝ where
  toFun P := ∑ i, (pderiv i (pderiv i P) - X i * pderiv i P)
  map_add' P Q := by
    simp only [map_add, mul_add, ← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  map_smul' c P := by
    simp only [Derivation.map_smul, RingHom.id_apply, Finset.smul_sum, smul_sub, mul_smul_comm]

lemma ouL_apply (P : MvPolynomial ι ℝ) :
    ouL P = ∑ i, (pderiv i (pderiv i P) - X i * pderiv i P) := rfl

lemma ouL_C (c : ℝ) : ouL (C c : MvPolynomial ι ℝ) = 0 := by
  simp [ouL_apply]

lemma ouL_C_mul (c : ℝ) (P : MvPolynomial ι ℝ) : ouL (C c * P) = C c * ouL P := by
  rw [C_mul', C_mul', map_smul]

/-- The **carré du champ** `Σᵢ ∂ᵢP ∂ᵢQ`. -/
def gam (P Q : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := ∑ i, pderiv i P * pderiv i Q

lemma gam_comm (P Q : MvPolynomial ι ℝ) : gam P Q = gam Q P :=
  Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _

/-- Leibniz rule for the generator. -/
lemma ouL_mul (P Q : MvPolynomial ι ℝ) :
    ouL (P * Q) = P * ouL Q + Q * ouL P + 2 * gam P Q := by
  simp only [ouL_apply, gam, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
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

lemma gam_mul_self (F : MvPolynomial ι ℝ) : gam (F * F) (F * F) = 4 * (F * F) * gam F F := by
  unfold gam
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [pderiv_mul]
  ring

/-- Leibniz rule for the carré du champ in its first slot. -/
lemma gam_mul_left (P R Z : MvPolynomial ι ℝ) : gam (P * R) Z = P * gam R Z + R * gam P Z := by
  simp only [gam, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun i _ ↦ by ring

/-- **Third Gaussian chaos**: eigenfunctions of `ouL` with eigenvalue `−3` and constant third
derivatives. -/
structure Chaos3 (F : MvPolynomial ι ℝ) : Prop where
  eig : ouL F = -(3 * F)
  cubic : ∀ i j k, ∃ t : ℝ, pderiv i (pderiv j (pderiv k F)) = C t

lemma Chaos3.zero : Chaos3 (0 : MvPolynomial ι ℝ) where
  eig := by simp
  cubic _ _ _ := ⟨0, by simp⟩

lemma Chaos3.add {a b : MvPolynomial ι ℝ} (ha : Chaos3 a) (hb : Chaos3 b) : Chaos3 (a + b) where
  eig := by rw [map_add, ha.eig, hb.eig]; ring
  cubic i j k := by
    obtain ⟨t, ht⟩ := ha.cubic i j k
    obtain ⟨t', ht'⟩ := hb.cubic i j k
    exact ⟨t + t', by simp only [map_add, ht, ht']⟩

lemma Chaos3.sub {a b : MvPolynomial ι ℝ} (ha : Chaos3 a) (hb : Chaos3 b) : Chaos3 (b - a) where
  eig := by rw [map_sub, ha.eig, hb.eig]; ring
  cubic i j k := by
    obtain ⟨t, ht⟩ := ha.cubic i j k
    obtain ⟨t', ht'⟩ := hb.cubic i j k
    exact ⟨t' - t, by simp only [map_sub, ht, ht']⟩

lemma Chaos3.const_mul {P : MvPolynomial ι ℝ} (hP : Chaos3 P) (c : ℝ) : Chaos3 (C c * P) where
  eig := by rw [ouL_C_mul, hP.eig]; ring
  cubic i j k := by
    obtain ⟨t, ht⟩ := hP.cubic i j k
    exact ⟨c * t, by rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, ht, MvPolynomial.C_mul]⟩

lemma Chaos3.finset_sum {κ : Type*} (s : Finset κ) {P : κ → MvPolynomial ι ℝ}
    (hP : ∀ k ∈ s, Chaos3 (P k)) : Chaos3 (∑ k ∈ s, P k) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using Chaos3.zero
  | insert k s hk ih =>
    rw [Finset.sum_insert hk]
    exact (hP k (Finset.mem_insert_self k s)).add
      (ih fun k' hk' ↦ hP k' (Finset.mem_insert_of_mem hk'))

/-- `Σⱼ Γ(∂ⱼF, ∂ⱼF)`. -/
def gam2 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := ∑ j, gam (pderiv j F) (pderiv j F)

/-- `Σⱼ Σᵢ Γ(∂ᵢ∂ⱼF, ∂ᵢ∂ⱼF)`. -/
def gam3 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ j, ∑ i, gam (pderiv i (pderiv j F)) (pderiv i (pderiv j F))

lemma Chaos3.ouL_sq {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    ouL (F * F) = 2 * gam F F - 6 * (F * F) := by
  rw [ouL_mul, hF.eig]
  ring

lemma Chaos3.gam3_const {F : MvPolynomial ι ℝ} (hF : Chaos3 F) : ∃ τ : ℝ, gam3 F = C τ := by
  choose t ht using hF.cubic
  exact ⟨∑ j, ∑ i, ∑ k, t k i j * t k i j, by simp only [gam3, gam, ht, map_sum, map_mul]⟩

section eigen

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

lemma Chaos3.ouL_pderiv (hF : Chaos3 F) (j : ι) : ouL (pderiv j F) = -(2 * pderiv j F) := by
  rw [Grothe.Chaos.Third.ouL_pderiv, hF.eig, map_neg, ofNat_mul_apply]
  ring

lemma Chaos3.ouL_pderiv2 (hF : Chaos3 F) (i j : ι) :
    ouL (pderiv i (pderiv j F)) = -pderiv i (pderiv j F) := by
  rw [Grothe.Chaos.Third.ouL_pderiv, hF.ouL_pderiv, map_neg, ofNat_mul_apply]
  ring

lemma Chaos3.ouL_gam (hF : Chaos3 F) : ouL (gam F F) = 2 * gam2 F - 4 * gam F F := by
  unfold gam2
  rw [show gam F F = ∑ i, pderiv i F * pderiv i F from rfl, map_sum, Finset.mul_sum,
    Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_mul, hF.ouL_pderiv]
  ring

lemma Chaos3.ouL_gam2 (hF : Chaos3 F) : ouL (gam2 F) = 2 * gam3 F - 2 * gam2 F := by
  unfold gam2 gam3
  rw [map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [show gam (pderiv j F) (pderiv j F) = ∑ i, pderiv i (pderiv j F) * pderiv i (pderiv j F)
    from rfl, map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_mul, hF.ouL_pderiv2]
  ring

end eigen

/-- A **Gaussian expectation** on polynomials: a normalized linear functional satisfying
`E[xᵢ P] = E[∂ᵢ P]`. -/
structure IsGaussianExpectation (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) : Prop where
  one : E 1 = 1
  ibp : ∀ (i : ι) (P : MvPolynomial ι ℝ), E (X i * P) = E (pderiv i P)

/-- The fourth-chaos component of `F²` for `F` in the third chaos. -/
def J4 (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  gam F F - gam2 F + C (3 * E (F * F))

/-- `U = a² + b²` for a pair `(a, b)`. -/
def radU (a b : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := a * a + b * b

section expectation

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
include hE

omit [Fintype ι] in
lemma gE_C (c : ℝ) : E (C c) = c := by
  rw [← mul_one (C c), C_mul_apply, hE.one, mul_one]

omit [Fintype ι] in
lemma gE_sub_C_sq (P : MvPolynomial ι ℝ) (c : ℝ) :
    E ((P - C c) * (P - C c)) = E (P * P) - 2 * c * E P + c * c := by
  have e : (P - C c) * (P - C c) = P * P - C (2 * c) * P + C (c * c) := by
    simp only [map_mul, map_ofNat]; ring
  rw [e, map_add, map_sub, C_mul_apply, gE_C hE]

/-- **Integration by parts**: `E[P · L Q] = −E[Γ(P, Q)]`. -/
theorem gE_mul_ouL (P Q : MvPolynomial ι ℝ) : E (P * ouL Q) = -E (gam P Q) := by
  rw [ouL_apply, gam, Finset.mul_sum, map_sum, map_sum, ← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [mul_sub, map_sub, show P * (X i * pderiv i Q) = X i * (P * pderiv i Q) by ring, hE.ibp,
    pderiv_mul, map_add]
  ring

lemma gE_ouL (Q : MvPolynomial ι ℝ) : E (ouL Q) = 0 := by
  have h := gE_mul_ouL hE 1 Q
  rw [one_mul] at h
  rw [h]
  simp [gam]

lemma gE_mul_ouL_comm (P Q : MvPolynomial ι ℝ) : E (P * ouL Q) = E (Q * ouL P) := by
  rw [gE_mul_ouL hE, gE_mul_ouL hE, gam_comm]

lemma gE_mul_chaos1 {Y : MvPolynomial ι ℝ} (hY : ouL Y = -Y) (P : MvPolynomial ι ℝ) :
    E (P * Y) = E (gam P Y) := by
  have h := gE_mul_ouL hE P Y
  rw [hY, mul_neg, map_neg] at h
  linarith

lemma gE_pair_chaos1 {Y Y' : MvPolynomial ι ℝ} {u u' : ι → ℝ} (hY' : ouL Y' = -Y')
    (hu : ∀ k, pderiv k Y = C (u k)) (hu' : ∀ k, pderiv k Y' = C (u' k)) :
    E (Y * Y') = ∑ k, u k * u' k := by
  rw [gE_mul_chaos1 hE hY', gam]
  simp only [hu, hu', ← map_mul, ← map_sum, gE_C hE]

variable {F : MvPolynomial ι ℝ}

lemma Chaos3.gE_gam (hF : Chaos3 F) : E (gam F F) = 3 * E (F * F) := by
  have h := gE_ouL hE (F * F)
  rw [hF.ouL_sq, map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith

lemma Chaos3.gE_gam_cross {a b : MvPolynomial ι ℝ} (hb : Chaos3 b) :
    E (gam a b) = 3 * E (a * b) := by
  have h := gE_mul_ouL hE a b
  rw [hb.eig, mul_neg, map_neg, show a * (3 * b) = 3 * (a * b) by ring, ofNat_mul_apply] at h
  linarith

variable [DecidableEq ι]

lemma Chaos3.gE_gam2 (hF : Chaos3 F) : E (gam2 F) = 6 * E (F * F) := by
  have h := gE_ouL hE (gam F F)
  rw [hF.ouL_gam, map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith [hF.gE_gam hE]

lemma Chaos3.gam3_eq (hF : Chaos3 F) : gam3 F = C (6 * E (F * F)) := by
  obtain ⟨τ, hτ⟩ := hF.gam3_const
  have h := gE_ouL hE (gam2 F)
  rw [hF.ouL_gam2, hτ, map_sub, ofNat_mul_apply, ofNat_mul_apply, gE_C hE] at h
  have e : τ = 6 * E (F * F) := by linarith [hF.gE_gam2 hE]
  rw [hτ, e]

lemma Chaos3.ouL_J4 (hF : Chaos3 F) : ouL (J4 E F) = -(4 * J4 E F) := by
  have hc : (C (6 * E (F * F)) : MvPolynomial ι ℝ) = 2 * C (3 * E (F * F)) := by
    rw [show (6 * E (F * F) : ℝ) = 2 * (3 * E (F * F)) by ring, C_mul, map_ofNat]
  unfold J4
  rw [map_add, map_sub, hF.ouL_gam, hF.ouL_gam2, hF.gam3_eq hE, ouL_C, hc]
  ring

/-- **The scalar remainder identity** for the third chaos. -/
theorem chaos3_remainder (hF : Chaos3 F) :
    2 * E (F * F * (F * F)) - 6 * E (F * F) ^ 2
      - E ((gam F F - C (3 * E (F * F))) * (gam F F - C (3 * E (F * F))))
      = E (J4 E F * J4 E F) := by
  have ha : E (F * F * (F * F)) = E (F * F * gam F F) := by
    have h := gE_ouL hE (F * F * (F * F))
    rw [ouL_mul, hF.ouL_sq, gam_mul_self,
      show F * F * (2 * gam F F - 6 * (F * F)) + F * F * (2 * gam F F - 6 * (F * F))
          + 2 * (4 * (F * F) * gam F F) = 12 * (F * F * gam F F) - 12 * (F * F * (F * F)) by ring,
      map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
    linarith
  have hb : E (gam F F * gam F F) = E (F * F * gam F F) + E (F * F * gam2 F) := by
    have h := gE_mul_ouL_comm hE (gam F F) (F * F)
    rw [hF.ouL_sq, hF.ouL_gam,
      show gam F F * (2 * gam F F - 6 * (F * F))
          = 2 * (gam F F * gam F F) - 6 * (F * F * gam F F) by ring,
      show F * F * (2 * gam2 F - 4 * gam F F)
          = 2 * (F * F * gam2 F) - 4 * (F * F * gam F F) by ring,
      map_sub, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply] at h
    linarith
  have hJ := hF.ouL_J4 hE
  have hJ0 : E (J4 E F) = 0 := by
    have h := gE_ouL hE (J4 E F)
    rw [hJ, map_neg, ofNat_mul_apply] at h
    linarith
  have hc1 : E (J4 E F * gam F F) = E (J4 E F * (F * F)) := by
    have h := gE_mul_ouL_comm hE (J4 E F) (F * F)
    rw [hF.ouL_sq, hJ,
      show J4 E F * (2 * gam F F - 6 * (F * F))
          = 2 * (J4 E F * gam F F) - 6 * (J4 E F * (F * F)) by ring,
      show F * F * -(4 * J4 E F) = -(4 * (J4 E F * (F * F))) by ring,
      map_sub, map_neg, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply] at h
    linarith
  have hc2 : E (J4 E F * gam2 F) = 0 := by
    have h := gE_mul_ouL_comm hE (J4 E F) (gam F F)
    rw [hF.ouL_gam, hJ,
      show J4 E F * (2 * gam2 F - 4 * gam F F)
          = 2 * (J4 E F * gam2 F) - 4 * (J4 E F * gam F F) by ring,
      show gam F F * -(4 * J4 E F) = -(4 * (J4 E F * gam F F)) by ring,
      map_sub, map_neg, ofNat_mul_apply, ofNat_mul_apply] at h
    linarith
  have hJJ : E (J4 E F * J4 E F) = E (J4 E F * (F * F)) := by
    have e : J4 E F * J4 E F
        = J4 E F * gam F F - J4 E F * gam2 F + C (3 * E (F * F)) * J4 E F := by
      have hd : J4 E F = gam F F - gam2 F + C (3 * E (F * F)) := rfl
      nth_rewrite 2 [hd]
      ring
    rw [e, map_add, map_sub, C_mul_apply, hc1, hc2, hJ0]
    ring
  have hJF : E (J4 E F * (F * F))
      = E (F * F * gam F F) - E (F * F * gam2 F) + 3 * E (F * F) * E (F * F) := by
    have e : J4 E F * (F * F)
        = F * F * gam F F - F * F * gam2 F + C (3 * E (F * F)) * (F * F) := by
      unfold J4; ring
    rw [e, map_add, map_sub, C_mul_apply]
  rw [gE_sub_C_sq hE, hJJ, hJF, ha, hb, hF.gE_gam hE]
  ring

end expectation

end ou_algebra

/-! ### Section 2: Standard Gaussian measure on `Fin d → ℝ`, Stein IBP, and `C¹` gluing -/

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

/-- A function dominated by a polynomial is integrable. -/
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

lemma hasDerivAt_gaussianPDFReal (t : ℝ) :
    HasDerivAt (gaussianPDFReal 0 1) (-t * gaussianPDFReal 0 1 t) t := by
  have hd : HasDerivAt (fun x : ℝ ↦ -(x ^ 2) / 2) (-t) t := by
    have h := ((hasDerivAt_pow 2 t).neg).div_const 2
    have e : -(((2 : ℕ) : ℝ) * t ^ (2 - 1)) / 2 = -t := by norm_num; ring
    rw [e] at h
    exact h
  convert hd.exp.const_mul ((Real.sqrt (2 * Real.pi))⁻¹) using 1
  · simp [gaussianPDFReal_def]
  · simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
    ring

lemma integrable_gaussian_iff (f : ℝ → ℝ) :
    Integrable f (gaussianReal 0 1) ↔ Integrable (fun t ↦ gaussianPDFReal 0 1 t * f t) := by
  rw [gaussianReal_of_var_ne_zero 0 (by norm_num : (1 : ℝ≥0) ≠ 0)]
  rw [integrable_withDensity_iff (measurable_gaussianPDF 0 1)
    (Filter.Eventually.of_forall fun x ↦ gaussianPDF_lt_top (μ := 0) (v := 1) (x := x))]
  simp only [toReal_gaussianPDF, mul_comm]

lemma integrable_pow_mul_exp (k : ℕ) :
    Integrable (fun r : ℝ ↦ r ^ k * Real.exp (-r ^ 2 / 2)) := by
  have h := (integrable_gaussian_iff (fun t ↦ t ^ k)).mp (integrable_pow_gaussian k)
  refine (h.const_mul (Real.sqrt (2 * Real.pi))).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
  have : Real.sqrt (2 * Real.pi) ≠ 0 := by positivity
  field_simp

/-- **Scalar Stein identity.** -/
theorem stein_scalar {f f' : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt f (f' t) t)
    (hf : Integrable f (gaussianReal 0 1)) (hf' : Integrable f' (gaussianReal 0 1))
    (hxf : Integrable (fun t ↦ t * f t) (gaussianReal 0 1)) :
    ∫ t, t * f t ∂(gaussianReal 0 1) = ∫ t, f' t ∂(gaussianReal 0 1) := by
  have hrhof := (integrable_gaussian_iff f).mp hf
  have hrhof' := (integrable_gaussian_iff f').mp hf'
  have hrhoxf := (integrable_gaussian_iff (fun t ↦ t * f t)).mp hxf
  have hneg : Integrable (fun t ↦ (-t * gaussianPDFReal 0 1 t) * f t) := by
    convert hrhoxf.neg using 1
    ext t
    simp only [Pi.neg_apply]
    ring
  have h := integral_mul_deriv_eq_deriv_mul_of_integrable
    (u := gaussianPDFReal 0 1) (u' := fun t ↦ -t * gaussianPDFReal 0 1 t)
    (v := f) (v' := f')
    (fun t _ ↦ hasDerivAt_gaussianPDFReal t) (fun t _ ↦ hderiv t)
    hrhof' hneg hrhof
  rw [integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0),
      integral_gaussianReal_eq_integral_smul (by norm_num : (1 : ℝ≥0) ≠ 0)]
  simp only [smul_eq_mul]
  calc
    (∫ t, gaussianPDFReal 0 1 t * (t * f t)) =
        -(∫ t, (-t * gaussianPDFReal 0 1 t) * f t) := by
      rw [← integral_neg]
      congr 1
      ext t
      ring
    _ = ∫ t, gaussianPDFReal 0 1 t * f' t := h.symm

/-- **Coordinate Stein identity.** -/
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

/-- Two differentiable functions that agree to first order at `s` glue to a differentiable one. -/
lemma hasDerivAt_glue {f g f' g' : ℝ → ℝ} (s : ℝ) (hf : ∀ u, HasDerivAt f (f' u) u)
    (hg : ∀ u, HasDerivAt g (g' u) u) (hv : f s = g s) (hd : f' s = g' s) (u : ℝ) :
    HasDerivAt (fun u ↦ if u < s then f u else g u) (if u < s then f' u else g' u) u := by
  rcases lt_trichotomy u s with h | h | h
  · simp only [h, ↓reduceIte]
    refine (hf u).congr_of_eventuallyEq ?_
    filter_upwards [Iio_mem_nhds h] with y hy
    have hy' : y < s := hy
    simp only [hy', ↓reduceIte]
  · subst h
    simp only [lt_self_iff_false, ↓reduceIte]
    have hl : HasDerivWithinAt (fun y ↦ if y < u then f y else g y) (g' u) (Set.Iic u) u := by
      refine ((hf u).hasDerivWithinAt.congr_deriv hd).congr (fun y hy ↦ ?_) ?_
      · by_cases h : y < u
        · simp only [h, ↓reduceIte]
        · simp only [h, ↓reduceIte]
          rw [le_antisymm hy (not_lt.1 h)]
          exact hv.symm
      · simp only [lt_self_iff_false, ↓reduceIte]
        exact hv.symm
    have hr : HasDerivWithinAt (fun y ↦ if y < u then f y else g y) (g' u) (Set.Ici u) u := by
      refine (hg u).hasDerivWithinAt.congr (fun y hy ↦ ?_) ?_
      · have hy' : ¬ y < u := not_lt.2 hy
        simp only [hy', ↓reduceIte]
      · simp only [lt_self_iff_false, ↓reduceIte]
    have h := hl.union hr
    rwa [Set.Iic_union_Ici, hasDerivWithinAt_univ] at h
  · have h' : ¬ u < s := not_lt.2 h.le
    simp only [h', ↓reduceIte]
    refine (hg u).congr_of_eventuallyEq ?_
    filter_upwards [Ioi_mem_nhds h] with y hy
    have hy' : ¬ y < s := not_lt.2 (le_of_lt hy)
    simp only [hy', ↓reduceIte]

/-! ### Section 3: Circular rotation generator, cubic kernels, and 3-tensor contractions -/

section circular_and_tensors

variable {ι : Type*} [Fintype ι]

/-- The rotation generator `D_J P = Σᵢⱼ Jⱼᵢ xⱼ ∂ᵢ P` of a real matrix `J`. -/
def rotD (J : ι → ι → ℝ) (P : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ i, ∑ j, C (J j i) * (X j * pderiv i P)

lemma rotD_add (J : ι → ι → ℝ) (P Q : MvPolynomial ι ℝ) :
    rotD J (P + Q) = rotD J P + rotD J Q := by
  simp only [rotD, map_add, mul_add, Finset.sum_add_distrib]

lemma rotD_sub (J : ι → ι → ℝ) (P Q : MvPolynomial ι ℝ) :
    rotD J (P - Q) = rotD J P - rotD J Q := by
  simp only [rotD, map_sub, mul_sub, Finset.sum_sub_distrib]

lemma rotD_neg (J : ι → ι → ℝ) (P : MvPolynomial ι ℝ) : rotD J (-P) = -rotD J P := by
  simp only [rotD, map_neg, mul_neg, Finset.sum_neg_distrib]

lemma rotD_C (J : ι → ι → ℝ) (c : ℝ) : rotD J (C c : MvPolynomial ι ℝ) = 0 := by
  simp [rotD]

lemma rotD_zero (J : ι → ι → ℝ) : rotD J (0 : MvPolynomial ι ℝ) = 0 := by
  simpa using rotD_C J 0

lemma rotD_C_mul (J : ι → ι → ℝ) (c : ℝ) (P : MvPolynomial ι ℝ) :
    rotD J (C c * P) = C c * rotD J P := by
  simp only [rotD, pderiv_C_mul, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  ring

lemma rotD_mul (J : ι → ι → ℝ) (P Q : MvPolynomial ι ℝ) :
    rotD J (P * Q) = P * rotD J Q + Q * rotD J P := by
  simp only [rotD, pderiv_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  ring

lemma rotD_sum (J : ι → ι → ℝ) {κ : Type*} (s : Finset κ) (P : κ → MvPolynomial ι ℝ) :
    rotD J (∑ k ∈ s, P k) = ∑ k ∈ s, rotD J (P k) := by
  simp only [rotD, map_sum, Finset.mul_sum]
  exact (Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm).trans Finset.sum_comm

lemma rotD_finset_sum (J : ι → ι → ℝ) {κ : Type*} (s : Finset κ) (P : κ → MvPolynomial ι ℝ) :
    rotD J (∑ k ∈ s, P k) = ∑ k ∈ s, rotD J (P k) :=
  rotD_sum J s P

lemma rotD_X (J : ι → ι → ℝ) [DecidableEq ι] (i : ι) :
    rotD J (X i : MvPolynomial ι ℝ) = ∑ j, C (J j i) * X j := by
  simp only [rotD, pderiv_X, Pi.single_apply]
  rw [Finset.sum_eq_single i (fun i' _ hi' ↦ by simp [hi'.symm])
    (fun h ↦ absurd (Finset.mem_univ i) h)]
  simp

lemma pderiv_rotD (J : ι → ι → ℝ) [DecidableEq ι] (i : ι) (P : MvPolynomial ι ℝ) :
    pderiv i (rotD J P) = rotD J (pderiv i P) + ∑ p, C (J i p) * pderiv p P := by
  simp only [rotD, map_sum, pderiv_mul, pderiv_C, zero_mul, zero_add, pderiv_X, Pi.single_apply,
    mul_add, Finset.sum_add_distrib, pderiv_pderiv_comm i]
  rw [add_comm]
  congr 1
  refine Finset.sum_congr rfl fun p _ ↦ ?_
  simp [Finset.sum_ite_eq']

/-- `ouL` commutes with the rotation generator of an antisymmetric `J`. -/
lemma ouL_rotD (J : ι → ι → ℝ) [DecidableEq ι] (hJ : ∀ i j, J i j = -J j i)
    (P : MvPolynomial ι ℝ) : ouL (rotD J P) = rotD J (ouL P) := by
  have h0 : ∑ i, ∑ p, C (J i p) * pderiv i (pderiv p P) = (0 : MvPolynomial ι ℝ) := by
    have h : ∑ i, ∑ p, C (J i p) * pderiv i (pderiv p P)
        = -∑ i, ∑ p, C (J i p) * pderiv i (pderiv p P) := by
      conv_lhs => rw [Finset.sum_comm]
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [← Finset.sum_neg_distrib]
      refine Finset.sum_congr rfl fun p _ ↦ ?_
      rw [hJ p i, pderiv_pderiv_comm, map_neg]; ring
    linear_combination (norm := module) (1 / 2 : ℝ) • h
  have hA : ∀ i, pderiv i (pderiv i (rotD J P)) = rotD J (pderiv i (pderiv i P))
      + (∑ p, C (J i p) * pderiv p (pderiv i P) + ∑ p, C (J i p) * pderiv i (pderiv p P)) :=
    fun i ↦ by
      rw [pderiv_rotD, map_add, pderiv_rotD, map_sum, add_assoc]; simp only [pderiv_C_mul]
  have hB : ∀ i, X i * pderiv i (rotD J P)
      = X i * rotD J (pderiv i P) + ∑ p, C (J i p) * (X i * pderiv p P) := fun i ↦ by
    rw [pderiv_rotD, mul_add, Finset.mul_sum]
    congr 1
    exact Finset.sum_congr rfl fun p _ ↦ by ring
  have hsym : ∀ i, ∑ p, C (J i p) * pderiv p (pderiv i P)
      = ∑ p, C (J i p) * pderiv i (pderiv p P) :=
    fun i ↦ Finset.sum_congr rfl fun p _ ↦ by rw [pderiv_pderiv_comm]
  have hswap : ∑ i, pderiv i P * ∑ j, C (J j i) * X j
      = ∑ i, ∑ p, C (J i p) * (X i * pderiv p P) := by
    simp only [Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun p _ ↦ by ring
  rw [ouL_apply, ouL_apply, rotD_sum]
  simp only [hA, hB, rotD_sub, rotD_mul, rotD_X, hsym, Finset.sum_sub_distrib,
    Finset.sum_add_distrib, hswap, h0]
  ring

lemma rotD_cubic (J : ι → ι → ℝ) [DecidableEq ι] {P : MvPolynomial ι ℝ}
    (hP : ∀ i j k, ∃ t : ℝ, pderiv i (pderiv j (pderiv k P)) = C t) (i j k : ι) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (rotD J P))) = C t := by
  choose t ht using hP
  refine ⟨∑ p, J i p * t p j k + ∑ p, J j p * t i p k + ∑ p, J k p * t i j p, ?_⟩
  simp only [pderiv_rotD, map_add, map_sum, pderiv_C_mul, ht, rotD_C, zero_add, ← C_mul, map_add,
    map_sum]

theorem gE_rotD {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) {J : ι → ι → ℝ}
    (hJ : ∀ i j, J i j = -J j i) (P : MvPolynomial ι ℝ) : E (rotD J P) = 0 := by
  classical
  have e : E (rotD J P) = ∑ i, ∑ j, J j i * E (pderiv j (pderiv i P)) := by
    simp only [rotD, map_sum, C_mul_apply, hE.ibp]
  rw [e]
  have hc : ∀ i j, E (pderiv j (pderiv i P)) = E (pderiv i (pderiv j P)) := fun i j ↦ by
    rw [pderiv_pderiv_comm]
  have h : (∑ i, ∑ j, J j i * E (pderiv j (pderiv i P)))
      = -(∑ i, ∑ j, J j i * E (pderiv j (pderiv i P))) := by
    conv_lhs => rw [Finset.sum_comm]
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [hJ i j, hc i j]
    ring
  linarith

/-- `q = a + i b` is a **circular cubic** for the complex structure `J` (`Jᵀ = −J`, `J² = −1`):
`D_J a = −b` and `D_J b = a`. -/
structure Circular (J : ι → ι → ℝ) (a b : MvPolynomial ι ℝ) : Prop where
  anti : ∀ i j, J i j = -J j i
  sq_diag : ∀ i, ∑ j, J i j * J j i = -1
  sq_off : ∀ i k, i ≠ k → ∑ j, J i j * J j k = 0
  da : rotD J a = -b
  db : rotD J b = a

lemma Circular.gE_mul {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {J : ι → ι → ℝ} {a b : MvPolynomial ι ℝ} (hc : Circular J a b) : E (a * b) = 0 := by
  have h := gE_rotD hE hc.anti (a * a)
  rw [rotD_mul, hc.da, show a * -b + a * -b = -(2 * (a * b)) by ring, map_neg,
    ofNat_mul_apply] at h
  linarith

lemma Circular.gE_sq_eq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {J : ι → ι → ℝ} {a b : MvPolynomial ι ℝ} (hc : Circular J a b) : E (a * a) = E (b * b) := by
  have h := gE_rotD hE hc.anti (a * b)
  rw [rotD_mul, hc.da, hc.db, show a * a + b * -b = a * a - b * b by ring, map_sub] at h
  linarith

theorem Circular.chaos3_right [DecidableEq ι] {J : ι → ι → ℝ} {a b : MvPolynomial ι ℝ}
    (hc : Circular J a b) (ha : Chaos3 a) : Chaos3 b where
  eig := by
    have hb : b = -rotD J a := by rw [hc.da, neg_neg]
    rw [hb, map_neg, ouL_rotD J hc.anti, ha.eig, rotD_neg,
      show (3 : MvPolynomial ι ℝ) * a = C 3 * a by rw [map_ofNat], rotD_C_mul, hc.da, map_ofNat]
    ring
  cubic i j k := by
    have hb : b = -rotD J a := by rw [hc.da, neg_neg]
    obtain ⟨t, ht⟩ := rotD_cubic J ha.cubic i j k
    exact ⟨-t, by rw [hb, map_neg, map_neg, map_neg, ht, map_neg]⟩

/-- The constant third derivative `∂ᵢ∂ⱼ∂ₖ F` of a cubic chaos, as a real number. -/
def kern (F : MvPolynomial ι ℝ) (i j k : ι) : ℝ :=
  constantCoeff (pderiv i (pderiv j (pderiv k F)))

/-- The kernel `f = ∂³F / 6`, so that `F = Σ fᵢⱼₖ :xᵢxⱼxₖ:` for a cubic chaos `F`. -/
def cubicKernel (F : MvPolynomial ι ℝ) (i j k : ι) : ℝ := kern F i j k / 6

lemma Chaos3.pderiv3_eq {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (i j k : ι) :
    pderiv i (pderiv j (pderiv k F)) = C (kern F i j k) := by
  obtain ⟨t, ht⟩ := hF.cubic i j k
  rw [kern, ht, constantCoeff_C]

omit [Fintype ι] in
lemma kern_rev (F : MvPolynomial ι ℝ) (i j k : ι) : kern F k j i = kern F i j k := by
  unfold kern
  rw [pderiv_pderiv_comm k j, pderiv_pderiv_comm k i, pderiv_pderiv_comm j i]

omit [Fintype ι] in
lemma kern_symm12 (F : MvPolynomial ι ℝ) (i j k : ι) : kern F i j k = kern F j i k := by
  unfold kern; rw [pderiv_pderiv_comm i j]

omit [Fintype ι] in
lemma cubicKernel_symm12 (F : MvPolynomial ι ℝ) (i j k : ι) :
    cubicKernel F i j k = cubicKernel F j i k := by
  unfold cubicKernel; rw [kern_symm12]

lemma gE_gam_of_eigen {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {G : MvPolynomial ι ℝ} {c : ℝ} (hG : ouL G = -(C c * G)) :
    E (gam G G) = c * E (G * G) := by
  have h := gE_ouL hE (G * G)
  rw [ouL_mul, hG] at h
  have e : G * -(C c * G) + G * -(C c * G) + 2 * gam G G = 2 * gam G G - C (2 * c) * (G * G) := by
    simp only [map_mul, map_ofNat]; ring
  rw [e, map_sub, ofNat_mul_apply, C_mul_apply] at h
  linarith

theorem Chaos3.gE_sq_eq_kernel [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ} (hF : Chaos3 F) :
    E (F * F) = 6 * ∑ i, ∑ j, ∑ k, cubicKernel F i j k ^ 2 := by
  have h3 : E (gam F F) = 3 * E (F * F) := hF.gE_gam hE
  have h2 : ∀ i, E (gam (pderiv i F) (pderiv i F)) = 2 * E (pderiv i F * pderiv i F) := fun i ↦
    gE_gam_of_eigen hE (by rw [hF.ouL_pderiv, map_ofNat])
  have h1 : ∀ i j, E (gam (pderiv j (pderiv i F)) (pderiv j (pderiv i F)))
      = 1 * E (pderiv j (pderiv i F) * pderiv j (pderiv i F)) := fun i j ↦
    gE_gam_of_eigen hE (by rw [hF.ouL_pderiv2, map_one, one_mul])
  have h0 : ∀ i j, E (gam (pderiv j (pderiv i F)) (pderiv j (pderiv i F)))
      = ∑ k, kern F k j i ^ 2 := fun i j ↦ by
    unfold gam
    rw [map_sum]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [hF.pderiv3_eq, ← map_mul, gE_C hE, sq]
  have e : E (F * F) = ∑ i, ∑ j, ∑ k, kern F k j i ^ 2 / 6 := by
    unfold gam at h3
    rw [map_sum] at h3
    rw [show E (F * F) = (∑ i, E (pderiv i F * pderiv i F)) / 3 by linarith, Finset.sum_div]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    have hi := h2 i
    unfold gam at hi
    rw [map_sum] at hi
    rw [show E (pderiv i F * pderiv i F)
      = (∑ j, E (pderiv j (pderiv i F) * pderiv j (pderiv i F))) / 2 by linarith,
      Finset.sum_div, Finset.sum_div]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    have hj := h1 i j
    rw [h0] at hj
    rw [show E (pderiv j (pderiv i F) * pderiv j (pderiv i F)) = ∑ k, kern F k j i ^ 2 by linarith,
      Finset.sum_div, Finset.sum_div]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    ring
  rw [e, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ ↦ ?_
  rw [kern_rev, cubicKernel]
  ring

section tensors

variable (f : ι → ι → ι → ℝ)

def kerG (c d : ι) : ℝ := ∑ a, ∑ b, f a b c * f a b d
def kerC (a b c d : ι) : ℝ := ∑ e, f a b e * f c d e
def kerS (a b c d : ι) : ℝ := (kerC f a b c d + kerC f a c b d + kerC f a d b c) / 3
def kerS2 (a b c d : ι) : ℝ := ∑ e, ∑ e', kerS f a b e e' * kerS f e e' c d
def kerU (a b c : ι) : ℝ := ∑ d, ∑ e, kerS f a b d e * f d e c
def kerD (a b c : ι) : ℝ := ∑ e, f a b e * kerG f e c

def tenS : ℝ := ∑ c, ∑ d, kerG f c d ^ 2
def tenH : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, kerS f a b c d ^ 2
def tenV : ℝ := ∑ a, ∑ b, ∑ c, kerG f a b * kerG f b c * kerG f c a
def tenT3 : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, kerS2 f a b c d * kerS f c d a b
def tenT4 : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, kerS2 f a b c d ^ 2
def tenQ : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, kerG f a b * kerS f a b c d * kerG f c d
def tenU2 : ℝ := ∑ a, ∑ b, ∑ c, kerU f a b c ^ 2
def tenDU : ℝ := ∑ a, ∑ b, ∑ c, kerD f a b c * kerU f a b c
def cQ : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, kerC f a b c d * kerC f a c b d

lemma tenS_nonneg : 0 ≤ tenS f := by unfold tenS; positivity
lemma tenH_nonneg : 0 ≤ tenH f := by unfold tenH; positivity
lemma tenT4_nonneg : 0 ≤ tenT4 f := by unfold tenT4; positivity
lemma tenU2_nonneg : 0 ≤ tenU2 f := by unfold tenU2; positivity

omit [Fintype ι] in
lemma sum_mul_sum_factor {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ] (P : α → γ → ℝ)
    (Q : β → γ → ℝ) :
    ∑ x, ∑ y, ∑ z, P x z * Q y z = ∑ z, (∑ x, P x z) * ∑ y, Q y z :=
  calc ∑ x, ∑ y, ∑ z, P x z * Q y z = ∑ x, ∑ z, ∑ y, P x z * Q y z :=
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
    _ = ∑ x, ∑ z, P x z * ∑ y, Q y z :=
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ (Finset.mul_sum _ _ _).symm
    _ = ∑ z, ∑ x, P x z * ∑ y, Q y z := Finset.sum_comm
    _ = ∑ z, (∑ x, P x z) * ∑ y, Q y z :=
        Finset.sum_congr rfl fun _ _ ↦ (Finset.sum_mul _ _ _).symm

lemma sum_factor_212 (P : ι → ι → ι → ι → ℝ) (Q : ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ e, ∑ e', P a b e e' * Q c e e'
      = ∑ e, ∑ e', (∑ a, ∑ b, P a b e e') * ∑ c, Q c e e' := by
  simpa only [Fintype.sum_prod_type] using sum_mul_sum_factor (α := ι × ι) (β := ι) (γ := ι × ι)
    (fun x z ↦ P x.1 x.2 z.1 z.2) (fun y z ↦ Q y z.1 z.2)

lemma sum_factor_222 (P Q : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, ∑ e, ∑ e', P a b e e' * Q c d e e'
      = ∑ e, ∑ e', (∑ a, ∑ b, P a b e e') * ∑ c, ∑ d, Q c d e e' := by
  simpa only [Fintype.sum_prod_type] using sum_mul_sum_factor (α := ι × ι) (β := ι × ι)
    (γ := ι × ι) (fun x z ↦ P x.1 x.2 z.1 z.2) (fun y z ↦ Q y.1 y.2 z.1 z.2)

lemma sum_factor_214 (P : ι → ι → ι → ι → ι → ι → ℝ) (Q : ι → ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, ∑ e, ∑ d', ∑ e', P a b d e d' e' * Q c d e d' e'
      = ∑ d, ∑ e, ∑ d', ∑ e', (∑ a, ∑ b, P a b d e d' e') * ∑ c, Q c d e d' e' := by
  simpa only [Fintype.sum_prod_type] using sum_mul_sum_factor (α := ι × ι) (β := ι)
    (γ := ι × ι × ι × ι) (fun x z ↦ P x.1 x.2 z.1 z.2.1 z.2.2.1 z.2.2.2)
    (fun y z ↦ Q y z.1 z.2.1 z.2.2.1 z.2.2.2)

lemma kerG_symm (c d : ι) : kerG f c d = kerG f d c :=
  Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _

lemma kerC_swap (a b c d : ι) : kerC f a b c d = kerC f c d a b :=
  Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _

lemma kerS_swap (hf : ∀ a b c, f a b c = f b a c) (a b c d : ι) :
    kerS f a b c d = kerS f c d a b := by
  unfold kerS
  rw [kerC_swap f a b c d, kerC_swap f a c b d, kerC_swap f a d b c]
  have e1 : kerC f b d a c = kerC f c a d b := by
    unfold kerC; exact Finset.sum_congr rfl fun _ _ ↦ by rw [hf b d, hf a c, mul_comm]
  have e2 : kerC f b c a d = kerC f c b d a := by
    unfold kerC; exact Finset.sum_congr rfl fun _ _ ↦ by rw [hf b c, hf a d]
  rw [e1, e2]

lemma tenV_eq_sum_sq : tenV f = ∑ a, ∑ b, ∑ c, kerD f a b c ^ 2 := by
  have e1 : ∀ a b c, kerD f a b c ^ 2
      = ∑ e, ∑ e', (f a b e * f a b e') * (kerG f e c * kerG f e' c) := fun a b c ↦ by
    rw [kerD, sq, Finset.sum_mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  simp only [e1]
  rw [sum_factor_212 (fun a b e e' ↦ f a b e * f a b e') (fun c e e' ↦ kerG f e c * kerG f e' c)]
  unfold tenV
  refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
  rw [show (∑ x, ∑ y, f x y a * f x y b) = kerG f a b from rfl, Finset.mul_sum]
  exact Finset.sum_congr rfl fun c _ ↦ by rw [kerG_symm f c a]; ring

lemma tenV_nonneg : 0 ≤ tenV f := by rw [tenV_eq_sum_sq]; positivity

lemma tenS_eq_sum_kerC_sq : tenS f = ∑ a, ∑ b, ∑ c, ∑ d, kerC f a b c d ^ 2 := by
  have e1 : ∀ a b c d, kerC f a b c d ^ 2
      = ∑ e, ∑ e', (f a b e * f a b e') * (f c d e * f c d e') := fun a b c d ↦ by
    rw [kerC, sq, Finset.sum_mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  simp only [e1]
  rw [sum_factor_222 (fun a b e e' ↦ f a b e * f a b e') (fun c d e e' ↦ f c d e * f c d e')]
  unfold tenS
  refine Finset.sum_congr rfl fun e _ ↦ Finset.sum_congr rfl fun e' _ ↦ ?_
  rw [show (∑ x, ∑ y, f x y e * f x y e') = kerG f e e' from rfl, sq]

lemma tenU2_eq (hf : ∀ a b c, f a b c = f b a c) :
    tenU2 f = ∑ a, ∑ b, ∑ c, ∑ d, kerC f a b c d * kerS2 f a b c d := by
  have e1 : ∀ a b c, kerU f a b c ^ 2
      = ∑ d, ∑ e, ∑ d', ∑ e', (kerS f a b d e * kerS f a b d' e') * (f d e c * f d' e' c) :=
    fun a b c ↦ by
      rw [kerU, sq, Finset.sum_mul_sum]
      refine Finset.sum_congr rfl fun _ _ ↦ ?_
      simp only [Finset.sum_mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ by ring
  simp only [tenU2, e1]
  rw [sum_factor_214 (fun a b d e d' e' ↦ kerS f a b d e * kerS f a b d' e')
    (fun c d e d' e' ↦ f d e c * f d' e' c)]
  refine Finset.sum_congr rfl fun d _ ↦ Finset.sum_congr rfl fun e _ ↦
    Finset.sum_congr rfl fun d' _ ↦ Finset.sum_congr rfl fun e' _ ↦ ?_
  rw [mul_comm, show (∑ c, f d e c * f d' e' c) = kerC f d e d' e' from rfl]
  congr 1
  unfold kerS2
  exact Finset.sum_congr rfl fun x _ ↦ Finset.sum_congr rfl fun y _ ↦ by rw [kerS_swap f hf x y d e]

lemma sum3_eq (g : ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, g a b c = ∑ p : ι × ι × ι, g p.1 p.2.1 p.2.2 := by
  simp only [Fintype.sum_prod_type]

lemma sum4_eq (g : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, g a b c d = ∑ p : ι × ι × ι × ι, g p.1 p.2.1 p.2.2.1 p.2.2.2 := by
  simp only [Fintype.sum_prod_type]

omit [Fintype ι] in
lemma le_sqrt_mul_sqrt_of_sq_le {x A B : ℝ} (hA : 0 ≤ A) (h : x ^ 2 ≤ A * B) :
    x ≤ Real.sqrt A * Real.sqrt B := by
  rw [← Real.sqrt_mul hA]
  exact le_trans (le_abs_self _) (Real.abs_le_sqrt h)

lemma tenDU_le : tenDU f ≤ Real.sqrt (tenV f) * Real.sqrt (tenU2 f) := by
  refine le_sqrt_mul_sqrt_of_sq_le (tenV_nonneg f) ?_
  rw [tenV_eq_sum_sq, tenDU, tenU2, sum3_eq, sum3_eq, sum3_eq]
  exact Finset.sum_mul_sq_le_sq_mul_sq _ _ _

lemma tenU2_le (hf : ∀ a b c, f a b c = f b a c) :
    tenU2 f ≤ Real.sqrt (tenS f) * Real.sqrt (tenT4 f) := by
  refine le_sqrt_mul_sqrt_of_sq_le (tenS_nonneg f) ?_
  rw [tenU2_eq f hf, tenS_eq_sum_kerC_sq, tenT4, sum4_eq, sum4_eq, sum4_eq]
  exact Finset.sum_mul_sq_le_sq_mul_sq _ _ _

omit [Fintype ι] in
lemma swap4 {κ β : Type*} [Fintype ι] [Fintype κ] [AddCommMonoid β] (F : κ → κ → ι → ι → β) :
    ∑ p, ∑ q, ∑ i, ∑ k, F p q i k = ∑ i, ∑ k, ∑ p, ∑ q, F p q i k := by
  calc ∑ p, ∑ q, ∑ i, ∑ k, F p q i k = ∑ p, ∑ i, ∑ q, ∑ k, F p q i k :=
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
    _ = ∑ i, ∑ p, ∑ q, ∑ k, F p q i k := Finset.sum_comm
    _ = ∑ i, ∑ p, ∑ k, ∑ q, F p q i k :=
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
    _ = ∑ i, ∑ k, ∑ p, ∑ q, F p q i k := Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm

lemma sum4_swap23 (F : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, F a c b d = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d :=
  Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm

lemma sum4_swap34 (F : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, F a b d c = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d :=
  Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm

lemma sum4_cyc (F : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, F a c d b = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d :=
  (sum4_swap23 fun a b c d ↦ F a b d c).trans (sum4_swap34 F)

lemma sum4_cyc' (F : ι → ι → ι → ι → ℝ) :
    ∑ a, ∑ b, ∑ c, ∑ d, F a d b c = ∑ a, ∑ b, ∑ c, ∑ d, F a b c d :=
  (sum4_swap34 fun a b c d ↦ F a c b d).trans (sum4_swap23 F)

lemma kerC_sym34 {f : ι → ι → ι → ℝ} (hf : ∀ a b c, f a b c = f b a c) (a b c d : ι) :
    kerC f a b d c = kerC f a b c d :=
  Finset.sum_congr rfl fun _ _ ↦ by rw [hf d c]

lemma sum_C13 {f : ι → ι → ι → ℝ} (hf : ∀ a b c, f a b c = f b a c) :
    ∑ a, ∑ b, ∑ c, ∑ d, kerC f a b c d * kerC f a d b c = cQ f :=
  (Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun c _ ↦
    Finset.sum_congr rfl fun d _ ↦ by rw [← kerC_sym34 hf a b c d]).trans
    (sum4_swap34 fun a b c d ↦ kerC f a b c d * kerC f a c b d)

lemma sum_C23 {f : ι → ι → ι → ℝ} (hf : ∀ a b c, f a b c = f b a c) :
    ∑ a, ∑ b, ∑ c, ∑ d, kerC f a c b d * kerC f a d b c = cQ f :=
  (Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun c _ ↦
    Finset.sum_congr rfl fun d _ ↦ by rw [← kerC_sym34 hf a d c b]).trans
    ((sum4_cyc fun a b c d ↦ kerC f a b d c * kerC f a c b d).trans
    (Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun c _ ↦
      Finset.sum_congr rfl fun d _ ↦ by rw [kerC_sym34 hf a b c d]))

lemma sum_C2sq : ∑ a, ∑ b, ∑ c, ∑ d, kerC f a c b d ^ 2 = tenS f :=
  (sum4_swap23 fun a b c d ↦ kerC f a b c d ^ 2).trans (tenS_eq_sum_kerC_sq f).symm

lemma sum_C3sq : ∑ a, ∑ b, ∑ c, ∑ d, kerC f a d b c ^ 2 = tenS f :=
  (sum4_cyc' fun a b c d ↦ kerC f a b c d ^ 2).trans (tenS_eq_sum_kerC_sq f).symm

/-- Averaging the three contraction permutations cannot increase their squared norm. -/
lemma tenH_le_tenS : tenH f ≤ tenS f := by
  have hpt : ∀ a b c d, kerS f a b c d ^ 2 ≤
      (kerC f a b c d ^ 2 + kerC f a c b d ^ 2 + kerC f a d b c ^ 2) / 3 := by
    intro a b c d
    unfold kerS
    nlinarith [sq_nonneg (kerC f a b c d - kerC f a c b d),
      sq_nonneg (kerC f a b c d - kerC f a d b c),
      sq_nonneg (kerC f a c b d - kerC f a d b c)]
  calc
    tenH f ≤ ∑ a, ∑ b, ∑ c, ∑ d,
        (kerC f a b c d ^ 2 + kerC f a c b d ^ 2 + kerC f a d b c ^ 2) / 3 :=
      Finset.sum_le_sum fun a _ ↦ Finset.sum_le_sum fun b _ ↦
        Finset.sum_le_sum fun c _ ↦ Finset.sum_le_sum fun d _ ↦ hpt a b c d
    _ = tenS f := by
      simp only [← Finset.sum_div, Finset.sum_add_distrib]
      rw [← tenS_eq_sum_kerC_sq f, sum_C2sq, sum_C3sq]
      ring

/-- `3h = s + 2⟨C, C^{(23)}⟩`. -/
lemma three_tenH {f : ι → ι → ι → ℝ} (hf : ∀ a b c, f a b c = f b a c) :
    3 * tenH f = tenS f + 2 * cQ f := by
  have e : ∀ a b c d, kerS f a b c d ^ 2
      = (kerC f a b c d ^ 2 + kerC f a c b d ^ 2 + kerC f a d b c ^ 2
        + 2 * (kerC f a b c d * kerC f a c b d) + 2 * (kerC f a b c d * kerC f a d b c)
        + 2 * (kerC f a c b d * kerC f a d b c)) / 9 := fun a b c d ↦ by
    unfold kerS; ring
  unfold tenH
  simp only [e, ← Finset.sum_div, Finset.sum_add_distrib, ← Finset.mul_sum]
  rw [← tenS_eq_sum_kerC_sq, sum_C2sq, sum_C3sq, sum_C13 hf, sum_C23 hf]
  unfold cQ
  ring

end tensors

/-! ### Four-tensors as operators on pairs and `JointSixth` Cauchy–Schwarz bounds -/

abbrev T2 (ι : Type*) := ι → ι → ℝ
abbrev T4 (ι : Type*) := ι → ι → ι → ι → ℝ

def ip2 (v w : T2 ι) : ℝ := ∑ a, ∑ b, v a b * w a b
def ip4 (T T' : T4 ι) : ℝ := ∑ a, ∑ b, ∑ c, ∑ d, T a b c d * T' a b c d
def ap4 (X : T4 ι) (v : T2 ι) : T2 ι := fun a b ↦ ∑ c, ∑ d, X a b c d * v c d
def comp (X Y : T4 ι) : T4 ι := fun a b c d ↦ ∑ e, ∑ f, X a b e f * Y e f c d
def col (Y : T4 ι) (c d : ι) : T2 ι := fun e f ↦ Y e f c d
def row (X : T4 ι) (a b : ι) : T2 ι := fun c d ↦ X a b c d

lemma ip2_self_nonneg (v : T2 ι) : 0 ≤ ip2 v v :=
  Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ mul_self_nonneg _

lemma col_comp (X Y : T4 ι) (c d : ι) : col (comp X Y) c d = ap4 X (col Y c d) := rfl

lemma ip4_eq_sum_col (Y Y' : T4 ι) : ip4 Y Y' = ∑ c, ∑ d, ip2 (col Y c d) (col Y' c d) := by
  simp only [ip4, ip2, col]
  exact swap4 (fun a b c d ↦ Y a b c d * Y' a b c d)

lemma ap4_apply_row (X : T4 ι) (v : T2 ι) (a b : ι) : ap4 X v a b = ip2 (row X a b) v := rfl

lemma ip4_eq_sum_row (X X' : T4 ι) : ip4 X X' = ∑ a, ∑ b, ip2 (row X a b) (row X' a b) := rfl

lemma ip2_sq_le (v w : T2 ι) : ip2 v w ^ 2 ≤ ip2 v v * ip2 w w := by
  have := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι)) (fun p ↦ v p.1 p.2)
    (fun p ↦ w p.1 p.2)
  simpa only [ip2, Fintype.sum_prod_type, sq] using this

lemma ip2_ap4_le (X : T4 ι) (v : T2 ι) : ip2 (ap4 X v) (ap4 X v) ≤ ip4 X X * ip2 v v := by
  rw [ip4_eq_sum_row, Finset.sum_mul]
  refine Finset.sum_le_sum fun a _ ↦ ?_
  rw [Finset.sum_mul]
  refine Finset.sum_le_sum fun b _ ↦ ?_
  rw [ap4_apply_row, ← sq]
  exact ip2_sq_le _ _

lemma ip4_comp_le (X Y : T4 ι) : ip4 (comp X Y) (comp X Y) ≤ ip4 X X * ip4 Y Y := by
  rw [ip4_eq_sum_col (comp X Y), ip4_eq_sum_col Y Y, Finset.mul_sum]
  refine Finset.sum_le_sum fun c _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_le_sum fun d _ ↦ ?_
  rw [col_comp]
  exact ip2_ap4_le _ _

lemma ip2_ap4_self_sq_le (X : T4 ι) (v : T2 ι) :
    ip2 v (ap4 X v) ^ 2 ≤ ip2 v v * (ip4 X X * ip2 v v) :=
  le_trans (ip2_sq_le _ _) (mul_le_mul_of_nonneg_left (ip2_ap4_le X v) (ip2_self_nonneg v))

lemma ip4_sq_le (X Y : T4 ι) : ip4 X Y ^ 2 ≤ ip4 X X * ip4 Y Y := by
  have := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι × ι × ι))
    (fun p ↦ X p.1 p.2.1 p.2.2.1 p.2.2.2) (fun p ↦ Y p.1 p.2.1 p.2.2.1 p.2.2.2)
  simpa only [ip4, Fintype.sum_prod_type, sq] using this

lemma tenH_eq_ip4 (f : ι → ι → ι → ℝ) : tenH f = ip4 (kerS f) (kerS f) := by
  simp only [tenH, ip4, sq]

lemma tenQ_eq_ip2 (f : ι → ι → ι → ℝ) : tenQ f = ip2 (kerG f) (ap4 (kerS f) (kerG f)) := by
  simp only [tenQ, ip2, ap4, Finset.mul_sum]
  refine Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
    Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ ?_
  ring

lemma tenS_eq_ip2 (f : ι → ι → ι → ℝ) : tenS f = ip2 (kerG f) (kerG f) := by
  simp only [tenS, ip2, sq]

end circular_and_tensors

namespace JointSixth

variable {ι : Type*} [Fintype ι]

private lemma le_of_sq_le_sq' {X L : ℝ} (hL : 0 ≤ L) (h : X ^ 2 ≤ L ^ 2) : X ≤ L := by
  nlinarith [sq_nonneg (L + X)]

/-- Hilbert–Schmidt submultiplicativity for the symmetrized contraction. -/
lemma tenT4_le (f : ι → ι → ι → ℝ) : tenT4 f ≤ tenH f ^ 2 := by
  simpa only [tenT4, kerS2, comp, ip4, tenH, sq] using ip4_comp_le (kerS f) (kerS f)

/-- Cubic trace estimate for `kerS f` without positivity assumptions. -/
lemma tenT3_le (f : ι → ι → ι → ℝ) (hf : ∀ a b c, f a b c = f b a c) :
    tenT3 f ≤ tenH f * Real.sqrt (tenH f) := by
  have h : tenT3 f ^ 2 ≤ tenT4 f * tenH f := by
    have h := ip4_sq_le (comp (kerS f) (kerS f)) (kerS f)
    simpa only [ip4, comp, tenT3, tenT4, tenH, kerS2, kerS_swap f hf, sq] using h
  have hh := tenH_nonneg f
  have ht := tenT4_le f
  have hr := Real.sq_sqrt hh
  have hp : 0 ≤ tenH f * Real.sqrt (tenH f) := by positivity
  nlinarith [mul_le_mul_of_nonneg_right ht hh,
    sq_nonneg (tenT3 f - tenH f * Real.sqrt (tenH f))]

/-- Quadratic form estimate using only the Hilbert–Schmidt norm of `S`. -/
lemma tenQ_le (f : ι → ι → ι → ℝ) :
    tenQ f ≤ tenS f * Real.sqrt (tenH f) := by
  have h := ip2_ap4_self_sq_le (kerS f) (kerG f)
  rw [← tenQ_eq_ip2, ← tenS_eq_ip2, ← tenH_eq_ip4] at h
  have hs := tenS_nonneg f
  have hh := Real.sq_sqrt (tenH_nonneg f)
  have hp : 0 ≤ tenS f * Real.sqrt (tenH f) := by positivity
  apply le_of_sq_le_sq' hp
  exact h.trans_eq (by rw [mul_pow, hh]; ring)

/-- `‖SF‖² ≤ h √s`. -/
lemma tenU2_le (f : ι → ι → ι → ℝ) (hf : ∀ a b c, f a b c = f b a c) :
    tenU2 f ≤ tenH f * Real.sqrt (tenS f) := by
  have h := Grothe.Chaos.Third.tenU2_le f hf
  have hroot := Real.sqrt_le_sqrt (tenT4_le f)
  rw [Real.sqrt_sq (tenH_nonneg f)] at hroot
  nlinarith [mul_le_mul_of_nonneg_left hroot (Real.sqrt_nonneg (tenS f))]

/-- A finite real matrix has cubic trace at most its Hilbert–Schmidt norm cubed. -/
lemma trace_cube_le {α : Type*} [Fintype α] (A : α → α → ℝ) :
    ∑ a, ∑ b, ∑ c, A a b * A b c * A c a
      ≤ (∑ a, ∑ b, A a b ^ 2) * Real.sqrt (∑ a, ∑ b, A a b ^ 2) := by
  let B a c := ∑ b, A a b * A b c
  let s := ∑ a, ∑ b, A a b ^ 2
  have hs : 0 ≤ s := by dsimp [s]; positivity
  have hB : (∑ a, ∑ c, B a c ^ 2) ≤ s ^ 2 := by
    calc
      _ ≤ ∑ a, ∑ c, (∑ b, A a b ^ 2) * (∑ b, A b c ^ 2) :=
        Finset.sum_le_sum fun _ _ ↦ Finset.sum_le_sum fun _ _ ↦
          Finset.sum_mul_sq_le_sq_mul_sq _ _ _
      _ = s ^ 2 := by
        simp only [← Finset.mul_sum, ← Finset.sum_mul]
        rw [Finset.sum_comm (f := fun c b ↦ A b c ^ 2)]
        dsimp [s]; ring
  have hCS := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (α × α))
    (fun p ↦ B p.1 p.2) (fun p ↦ A p.2 p.1)
  simp only [Fintype.sum_prod_type] at hCS
  have htr : (∑ a, ∑ c, B a c * A c a) = ∑ a, ∑ b, ∑ c, A a b * A b c * A c a := by
    simp only [B, Finset.sum_mul]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
  rw [htr, Finset.sum_comm (f := fun a c ↦ A c a ^ 2)] at hCS
  have hr := Real.sq_sqrt hs
  have hp : 0 ≤ s * Real.sqrt s := by positivity
  have hbound := mul_le_mul_of_nonneg_right hB hs
  change _ ≤ s * Real.sqrt s
  change _ ≤ _ * s at hCS
  nlinarith

lemma tenV_le (f : ι → ι → ι → ℝ) :
    tenV f ≤ tenS f * Real.sqrt (tenS f) := trace_cube_le (kerG f)

end JointSixth

/-! ### Section 4: Monomial generator action and complex `(2, 1)`-Wick cubics -/

section ou_monomials

variable {ι : Type*} [DecidableEq ι]

lemma pderiv_X' (i j : ι) : pderiv i (X j : MvPolynomial ι ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

variable [Fintype ι]

lemma gam_X (i j : ι) : gam (X i : MvPolynomial ι ℝ) (X j) = C (if i = j then 1 else 0) := by
  simp only [gam, pderiv_X']
  split_ifs with h
  · subst h; simp
  · rw [map_zero]; apply Finset.sum_eq_zero; intro k _
    split_ifs with h1 h2 <;> simp_all

lemma ouL_X (i : ι) : ouL (X i : MvPolynomial ι ℝ) = -X i := by
  simp only [ouL_apply, pderiv_X', pderiv_C, zero_sub, Finset.sum_neg_distrib]
  rw [Finset.sum_eq_single i]
  · simp
  · intro j _ hj; simp [Ne.symm hj]
  · simp

lemma ouL_cub (p q r : ι) :
    ouL (X p * X q * X r : MvPolynomial ι ℝ)
      = -(3 * (X p * X q * X r)) + 2 * (C (if p = q then 1 else 0) * X r
        + C (if p = r then 1 else 0) * X q + C (if q = r then 1 else 0) * X p) := by
  rw [ouL_mul, ouL_mul, gam_mul_left, ouL_X, ouL_X, ouL_X, gam_X, gam_X, gam_X]
  ring

end ou_monomials

section wick21

variable (n : ℕ)

lemma castAdd_ne_natAdd (i l : Fin n) : Fin.castAdd n i ≠ Fin.natAdd n l := by
  intro h
  have := congrArg Fin.val h
  simp only [Fin.val_castAdd, Fin.val_natAdd] at this
  omega

lemma natAdd_ne_castAdd (l m : Fin n) : Fin.natAdd n l ≠ Fin.castAdd n m :=
  (castAdd_ne_natAdd n m l).symm

lemma castAdd_inj_iff {i l : Fin n} : Fin.castAdd n i = Fin.castAdd n l ↔ i = l :=
  ⟨fun h ↦ Fin.ext (by simpa using congrArg Fin.val h), fun h ↦ h ▸ rfl⟩

lemma natAdd_inj_iff {i l : Fin n} : Fin.natAdd n i = Fin.natAdd n l ↔ i = l :=
  ⟨fun h ↦ Fin.ext (by have := congrArg Fin.val h; simp only [Fin.val_natAdd] at this; omega),
    fun h ↦ h ▸ rfl⟩

/-- The real coordinate polynomial `x_l` on `ℝ^{n+n}`. -/
abbrev xP (l : Fin n) : MvPolynomial (Fin (n + n)) ℝ := X (Fin.castAdd n l)

/-- The imaginary coordinate polynomial `y_l` on `ℝ^{n+n}`. -/
abbrev yP (l : Fin n) : MvPolynomial (Fin (n + n)) ℝ := X (Fin.natAdd n l)

/-- Real part of the unnormalized Wick cubic `z_a z_b z̄_c − 2δ_ac z_b − 2δ_bc z_a`
(`z = x + i y`). -/
def reW (a b c : Fin n) : MvPolynomial (Fin (n + n)) ℝ :=
  xP n a * xP n b * xP n c - yP n a * yP n b * xP n c + xP n a * yP n b * yP n c
    + yP n a * xP n b * yP n c - C (if a = c then 2 else 0) * xP n b
    - C (if b = c then 2 else 0) * xP n a

/-- Imaginary part of the unnormalized Wick cubic `z_a z_b z̄_c − 2δ_ac z_b − 2δ_bc z_a`. -/
def imW (a b c : Fin n) : MvPolynomial (Fin (n + n)) ℝ :=
  xP n a * yP n b * xP n c + yP n a * xP n b * xP n c - xP n a * xP n b * yP n c
    + yP n a * yP n b * yP n c - C (if a = c then 2 else 0) * yP n b
    - C (if b = c then 2 else 0) * yP n a

lemma delta_LL (a b : Fin n) :
    (C (if Fin.castAdd n a = Fin.castAdd n b then (1 : ℝ) else 0) : MvPolynomial (Fin (n + n)) ℝ)
      = C (if a = b then 1 else 0) := by simp only [castAdd_inj_iff]

lemma delta_RR (a b : Fin n) :
    (C (if Fin.natAdd n a = Fin.natAdd n b then (1 : ℝ) else 0) : MvPolynomial (Fin (n + n)) ℝ)
      = C (if a = b then 1 else 0) := by simp only [natAdd_inj_iff]

lemma delta_LR (a b : Fin n) :
    (C (if Fin.castAdd n a = Fin.natAdd n b then (1 : ℝ) else 0) : MvPolynomial (Fin (n + n)) ℝ)
      = 0 := by simp only [castAdd_ne_natAdd, ite_false, map_zero]

lemma delta_RL (a b : Fin n) :
    (C (if Fin.natAdd n a = Fin.castAdd n b then (1 : ℝ) else 0) : MvPolynomial (Fin (n + n)) ℝ)
      = 0 := by simp only [(castAdd_ne_natAdd n b a).symm, ite_false, map_zero]

lemma ouL_reW (a b c : Fin n) : ouL (reW n a b c) = -(3 * reW n a b c) := by
  unfold reW
  simp only [map_sub, map_add, ouL_cub, ouL_C_mul, ouL_X, delta_LL, delta_RR, delta_LR, delta_RL]
  rcases eq_or_ne a b with h1 | h1 <;> rcases eq_or_ne a c with h2 | h2 <;>
    rcases eq_or_ne b c with h3 | h3
  all_goals first
    | exact absurd (h1.symm.trans h2) h3
    | exact absurd (h1.trans h3) h2
    | exact absurd (h2.trans h3.symm) h1
    | (simp only [h1, h2, h3, ite_true, ite_false, map_zero, map_one, map_ofNat, mul_zero,
        zero_mul, add_zero, sub_zero, zero_add]; ring)

lemma ouL_imW (a b c : Fin n) : ouL (imW n a b c) = -(3 * imW n a b c) := by
  unfold imW
  simp only [map_sub, map_add, ouL_cub, ouL_C_mul, ouL_X, delta_LL, delta_RR, delta_LR, delta_RL]
  rcases eq_or_ne a b with h1 | h1 <;> rcases eq_or_ne a c with h2 | h2 <;>
    rcases eq_or_ne b c with h3 | h3
  all_goals first
    | exact absurd (h1.symm.trans h2) h3
    | exact absurd (h1.trans h3) h2
    | exact absurd (h2.trans h3.symm) h1
    | (simp only [h1, h2, h3, ite_true, ite_false, map_zero, map_one, map_ofNat, mul_zero,
        zero_mul, add_zero, sub_zero, zero_add]; ring)

private lemma third_cub {ι : Type*} [DecidableEq ι] (p q r i j k : ι) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (X p * X q * X r : MvPolynomial ι ℝ))) = C t := by
  simp only [map_add, pderiv_mul, pderiv_X', pderiv_C, mul_zero, zero_mul, add_zero, zero_add]
  simp only [← C_mul, ← C_add]
  exact ⟨_, rfl⟩

private lemma third_X {ι : Type*} [DecidableEq ι] (p i j k : ι) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (X p : MvPolynomial ι ℝ))) = C t := by
  simp only [pderiv_X', pderiv_C]
  exact ⟨0, (map_zero C).symm⟩

private lemma third_add {ι : Type*} {P Q : MvPolynomial ι ℝ} {i j k : ι}
    (hP : ∃ t : ℝ, pderiv i (pderiv j (pderiv k P)) = C t)
    (hQ : ∃ t : ℝ, pderiv i (pderiv j (pderiv k Q)) = C t) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (P + Q))) = C t := by
  obtain ⟨s, hs⟩ := hP; obtain ⟨t, ht⟩ := hQ
  exact ⟨s + t, by rw [map_add, map_add, map_add, hs, ht, map_add]⟩

private lemma third_sub {ι : Type*} {P Q : MvPolynomial ι ℝ} {i j k : ι}
    (hP : ∃ t : ℝ, pderiv i (pderiv j (pderiv k P)) = C t)
    (hQ : ∃ t : ℝ, pderiv i (pderiv j (pderiv k Q)) = C t) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (P - Q))) = C t := by
  obtain ⟨s, hs⟩ := hP; obtain ⟨t, ht⟩ := hQ
  exact ⟨s - t, by rw [map_sub, map_sub, map_sub, hs, ht, map_sub]⟩

private lemma third_C_mul {ι : Type*} {P : MvPolynomial ι ℝ} {i j k : ι} (c : ℝ)
    (hP : ∃ t : ℝ, pderiv i (pderiv j (pderiv k P)) = C t) :
    ∃ t : ℝ, pderiv i (pderiv j (pderiv k (C c * P))) = C t := by
  obtain ⟨s, hs⟩ := hP
  exact ⟨c * s, by rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, hs, C_mul]⟩

lemma chaos3_reW (a b c : Fin n) : Chaos3 (reW n a b c) where
  eig := ouL_reW n a b c
  cubic i j k := by
    unfold reW
    exact third_sub (third_sub (third_add (third_add (third_sub (third_cub _ _ _ _ _ _)
      (third_cub _ _ _ _ _ _)) (third_cub _ _ _ _ _ _)) (third_cub _ _ _ _ _ _))
      (third_C_mul _ (third_X _ _ _ _))) (third_C_mul _ (third_X _ _ _ _))

lemma chaos3_imW (a b c : Fin n) : Chaos3 (imW n a b c) where
  eig := ouL_imW n a b c
  cubic i j k := by
    unfold imW
    exact third_sub (third_sub (third_add (third_sub (third_add (third_cub _ _ _ _ _ _)
      (third_cub _ _ _ _ _ _)) (third_cub _ _ _ _ _ _)) (third_cub _ _ _ _ _ _))
      (third_C_mul _ (third_X _ _ _ _))) (third_C_mul _ (third_X _ _ _ _))

lemma fin_add_cases (i : Fin (n + n)) :
    (∃ l, i = Fin.castAdd n l) ∨ (∃ l, i = Fin.natAdd n l) := by
  by_cases h : (i : ℕ) < n
  · exact Or.inl ⟨⟨i, h⟩, Fin.ext (by simp)⟩
  · exact Or.inr ⟨⟨i - n, by omega⟩, Fin.ext (by simp only [Fin.val_natAdd]; omega)⟩

/-- The standard complex structure `J` on `ℝ^{n+n} = ℂⁿ`: `D_J = Σₗ (xₗ ∂_{yₗ} − yₗ ∂_{xₗ})`. -/
def Jstd : Fin (n + n) → Fin (n + n) → ℝ :=
  Fin.append (fun l ↦ Fin.append (fun _ ↦ 0) (fun m ↦ if m = l then 1 else 0))
    (fun l ↦ Fin.append (fun m ↦ if m = l then -1 else 0) (fun _ ↦ 0))

lemma Jstd_LL (l m : Fin n) : Jstd n (Fin.castAdd n l) (Fin.castAdd n m) = 0 := by
  simp only [Jstd, Fin.append_left]

lemma Jstd_LR (l m : Fin n) :
    Jstd n (Fin.castAdd n l) (Fin.natAdd n m) = if m = l then 1 else 0 := by
  simp only [Jstd, Fin.append_left, Fin.append_right]

lemma Jstd_RL (l m : Fin n) :
    Jstd n (Fin.natAdd n l) (Fin.castAdd n m) = if m = l then -1 else 0 := by
  simp only [Jstd, Fin.append_left, Fin.append_right]

lemma Jstd_RR (l m : Fin n) : Jstd n (Fin.natAdd n l) (Fin.natAdd n m) = 0 := by
  simp only [Jstd, Fin.append_right]

private lemma ite_one_neg (l m : Fin n) :
    (if m = l then (1 : ℝ) else 0) = -(if l = m then -1 else 0) := by
  rcases eq_or_ne l m with rfl | h
  · simp
  · simp [h, Ne.symm h]

private lemma ite_negone_neg (l m : Fin n) :
    (if m = l then (-1 : ℝ) else 0) = -(if l = m then 1 else 0) := by
  rcases eq_or_ne l m with rfl | h
  · simp
  · simp [h, Ne.symm h]

lemma Jstd_anti (i j : Fin (n + n)) : Jstd n i j = -Jstd n j i := by
  rcases fin_add_cases n i with ⟨l, rfl⟩ | ⟨l, rfl⟩ <;>
    rcases fin_add_cases n j with ⟨m, rfl⟩ | ⟨m, rfl⟩ <;>
    simp only [Jstd_LL, Jstd_LR, Jstd_RL, Jstd_RR, neg_zero]
  · exact ite_one_neg n l m
  · exact ite_negone_neg n l m

lemma Jstd_sq_diag (i : Fin (n + n)) : ∑ j, Jstd n i j * Jstd n j i = -1 := by
  rcases fin_add_cases n i with ⟨l, rfl⟩ | ⟨l, rfl⟩
  · rw [Fin.sum_univ_add]
    simp only [Jstd_LL, Jstd_LR, Jstd_RL, zero_mul, Finset.sum_const_zero, zero_add]
    have : ∀ m : Fin n, (if m = l then (1 : ℝ) else 0) * (if l = m then -1 else 0)
        = if m = l then -1 else 0 := fun m ↦ by
      rcases eq_or_ne m l with rfl | h
      · simp
      · simp [h, Ne.symm h]
    simp only [this, Finset.sum_ite_eq', Finset.mem_univ, ite_true]
  · rw [Fin.sum_univ_add]
    simp only [Jstd_RL, Jstd_LR, Jstd_RR, zero_mul, Finset.sum_const_zero, add_zero]
    have : ∀ m : Fin n, (if m = l then (-1 : ℝ) else 0) * (if l = m then 1 else 0)
        = if m = l then -1 else 0 := fun m ↦ by
      rcases eq_or_ne m l with rfl | h
      · simp
      · simp [h, Ne.symm h]
    simp only [this, Finset.sum_ite_eq', Finset.mem_univ, ite_true]

lemma Jstd_sq_off (i k : Fin (n + n)) (hik : i ≠ k) : ∑ j, Jstd n i j * Jstd n j k = 0 := by
  rcases fin_add_cases n i with ⟨l, rfl⟩ | ⟨l, rfl⟩ <;>
    rcases fin_add_cases n k with ⟨m, rfl⟩ | ⟨m, rfl⟩ <;> rw [Fin.sum_univ_add] <;>
    simp only [Jstd_LL, Jstd_LR, Jstd_RL, Jstd_RR, zero_mul, mul_zero, Finset.sum_const_zero,
      zero_add, add_zero]
  · have hlm : l ≠ m := fun h ↦ hik (h ▸ rfl)
    have : ∀ m' : Fin n, (if m' = l then (1 : ℝ) else 0) * (if m = m' then -1 else 0) = 0 :=
      fun m' ↦ by
        rcases eq_or_ne m' l with rfl | h
        · simp [Ne.symm hlm]
        · simp [h]
    simp only [this, Finset.sum_const_zero]
  · have hlm : l ≠ m := fun h ↦ hik (h ▸ rfl)
    have : ∀ m' : Fin n, (if m' = l then (-1 : ℝ) else 0) * (if m = m' then 1 else 0) = 0 :=
      fun m' ↦ by
        rcases eq_or_ne m' l with rfl | h
        · simp [Ne.symm hlm]
        · simp [h]
    simp only [this, Finset.sum_const_zero]

lemma rotD_Jstd (P : MvPolynomial (Fin (n + n)) ℝ) :
    rotD (Jstd n) P
      = ∑ l, (xP n l * pderiv (Fin.natAdd n l) P - yP n l * pderiv (Fin.castAdd n l) P) := by
  simp only [rotD, Fin.sum_univ_add, Jstd_LL, Jstd_LR, Jstd_RL, Jstd_RR, map_zero, zero_mul,
    Finset.sum_const_zero, zero_add, add_zero, apply_ite C, map_neg, map_one, ite_mul, neg_mul,
    one_mul, Finset.sum_ite_eq, Finset.mem_univ, ite_true]
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

lemma rotD_xP (m : Fin n) : rotD (Jstd n) (xP n m) = -yP n m := by
  rw [rotD_Jstd]
  simp only [xP, yP, pderiv_X, Pi.single_apply, castAdd_ne_natAdd, ite_false, mul_zero, zero_sub,
    castAdd_inj_iff, Finset.sum_neg_distrib, mul_ite, mul_one, Finset.sum_ite_eq,
    Finset.mem_univ, ite_true]

lemma rotD_yP (m : Fin n) : rotD (Jstd n) (yP n m) = xP n m := by
  rw [rotD_Jstd]
  simp only [xP, yP, pderiv_X, Pi.single_apply, natAdd_ne_castAdd, natAdd_inj_iff, ite_false,
    mul_zero, sub_zero, mul_ite, mul_one, Finset.sum_ite_eq, Finset.mem_univ, ite_true]

lemma rotD_reW (a b c : Fin n) : rotD (Jstd n) (reW n a b c) = -imW n a b c := by
  unfold reW imW
  simp only [rotD_sub, rotD_add, rotD_C_mul]
  simp only [rotD_mul, rotD_xP, rotD_yP]
  ring

lemma rotD_imW (a b c : Fin n) : rotD (Jstd n) (imW n a b c) = reW n a b c := by
  unfold reW imW
  simp only [rotD_sub, rotD_add, rotD_C_mul]
  simp only [rotD_mul, rotD_xP, rotD_yP]
  ring

end wick21

end

end Grothe.Chaos.Third
