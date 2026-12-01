import Mathlib

/-!
# Standalone Gaussian, Ornstein–Uhlenbeck, and 4-tensor calculus for `Grothe/Chaos/Fourth`

This self-contained `Mathlib`-only module develops the polynomial Ornstein–Uhlenbeck algebra,
quadratic (`Chaos2`) and quartic (`Chaos4`) Wiener chaoses, the iterated carré-du-champ gradient
tower `τ₁, τ₂, τ₃`, the Wiener–Itô projections `J₂, J₄, J₆, R₈` of `F²`, standard Gaussian
expectation and coordinate Stein integration by parts on `Fin d → ℝ`, and `C¹` spline gluing.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory ProbabilityTheory MvPolynomial
open scoped NNReal

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Polynomial Ornstein–Uhlenbeck generator, `Chaos2`, and `Chaos4` -/

section derivations

lemma ofNat_mul_apply {R S F : Type*} [NonAssocSemiring R] [NonAssocSemiring S] [FunLike F R S]
    [AddMonoidHomClass F R S] (f : F) (n : ℕ) [n.AtLeastTwo] (x : R) :
    f ((OfNat.ofNat n : R) * x) = (OfNat.ofNat n : S) * f x := by
  change f ((n : R) * x) = (n : S) * f x
  rw [← nsmul_eq_mul, map_nsmul, nsmul_eq_mul]

variable {ι : Type*}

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
  exact Finset.sum_congr rfl fun i _ ↦ by ring

lemma ouL_mul (P Q : MvPolynomial ι ℝ) :
    ouL (P * Q) = P * ouL Q + Q * ouL P + 2 * gam P Q := by
  simp only [ouL_apply, gam, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  simp only [pderiv_mul, map_add]
  ring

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

/-- **Second Wiener chaos (`Chaos2`)**: eigenfunctions of `ouL` with eigenvalue `−2` and constant
second derivatives. -/
structure Chaos2 (F : MvPolynomial ι ℝ) : Prop where
  eig : ouL F = -(2 * F)
  quad : ∀ i j, ∃ t : ℝ, pderiv i (pderiv j F) = C t

/-- **Fourth Wiener chaos (`Chaos4`)**: eigenfunctions of `ouL` with eigenvalue `−4` and constant
fourth derivatives. -/
structure Chaos4 (F : MvPolynomial ι ℝ) : Prop where
  eig : ouL F = -(4 * F)
  quartic : ∀ i j k l, ∃ t : ℝ, pderiv i (pderiv j (pderiv k (pderiv l F))) = C t

lemma Chaos4.zero : Chaos4 (0 : MvPolynomial ι ℝ) where
  eig := by simp
  quartic _ _ _ _ := ⟨0, by simp⟩

lemma Chaos4.add {a b : MvPolynomial ι ℝ} (ha : Chaos4 a) (hb : Chaos4 b) : Chaos4 (a + b) where
  eig := by rw [map_add, ha.eig, hb.eig]; ring
  quartic i j k l := by
    obtain ⟨t, ht⟩ := ha.quartic i j k l
    obtain ⟨t', ht'⟩ := hb.quartic i j k l
    exact ⟨t + t', by simp only [map_add, ht, ht']⟩

lemma Chaos4.sub {a b : MvPolynomial ι ℝ} (ha : Chaos4 a) (hb : Chaos4 b) : Chaos4 (a - b) where
  eig := by rw [map_sub, ha.eig, hb.eig]; ring
  quartic i j k l := by
    obtain ⟨t, ht⟩ := ha.quartic i j k l
    obtain ⟨t', ht'⟩ := hb.quartic i j k l
    exact ⟨t - t', by simp only [map_sub, ht, ht']⟩

lemma Chaos4.const_mul {P : MvPolynomial ι ℝ} (hP : Chaos4 P) (c : ℝ) : Chaos4 (C c * P) where
  eig := by rw [ouL_C_mul, hP.eig]; ring
  quartic i j k l := by
    obtain ⟨t, ht⟩ := hP.quartic i j k l
    exact ⟨c * t, by
      rw [pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, pderiv_C_mul, ht, MvPolynomial.C_mul]⟩

lemma Chaos4.finset_sum {κ : Type*} (s : Finset κ) {P : κ → MvPolynomial ι ℝ}
    (hP : ∀ k ∈ s, Chaos4 (P k)) : Chaos4 (∑ k ∈ s, P k) := by
  classical
  induction s using Finset.induction_on with
  | empty => simpa using Chaos4.zero
  | insert k s hk ih =>
    rw [Finset.sum_insert hk]
    exact (hP k (Finset.mem_insert_self k s)).add
      (ih fun k' hk' ↦ hP k' (Finset.mem_insert_of_mem hk'))

/-- Symmetric quadratic kernel `M_{ij} = (1/2) ∂_i ∂_j G` of `G`. -/
def quadKernel (G : MvPolynomial ι ℝ) (i j : ι) : ℝ :=
  constantCoeff (pderiv i (pderiv j G)) / 2

/-- Symmetric 4-tensor kernel `T_{ijkl} = (1/24) ∂_i ∂_j ∂_k ∂_l F` of `F`. -/
def quarticKernel (F : MvPolynomial ι ℝ) (i j k l : ι) : ℝ :=
  constantCoeff (pderiv i (pderiv j (pderiv k (pderiv l F)))) / 24

/-- Iterated gradient norms `gam2`, `gam3`, `gam4`. -/
def gam2 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ j, gam (pderiv j F) (pderiv j F)

def gam3 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ j, ∑ i, gam (pderiv i (pderiv j F)) (pderiv i (pderiv j F))

def gam4 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ k, ∑ j, ∑ i, gam (pderiv i (pderiv j (pderiv k F))) (pderiv i (pderiv j (pderiv k F)))

/-- Normalized gradient tower `τ₁ = Γ(F, F)/4`, `τ₂ = Γ₂(F)/12`, `τ₃ = Γ₃(F)/24`. -/
def tau1 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 4 : ℝ) * gam F F
def tau2 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 12 : ℝ) * gam2 F
def tau3 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 24 : ℝ) * gam3 F

lemma Chaos4.ouL_sq {F : MvPolynomial ι ℝ} (hF : Chaos4 F) :
    ouL (F * F) = 2 * gam F F - 8 * (F * F) := by
  rw [ouL_mul, hF.eig]; ring

lemma Chaos4.gam4_const {F : MvPolynomial ι ℝ} (hF : Chaos4 F) : ∃ τ : ℝ, gam4 F = C τ := by
  choose t ht using hF.quartic
  exact ⟨∑ k, ∑ j, ∑ i, ∑ l, t l i j k * t l i j k,
    by simp only [gam4, gam, ht, map_sum, map_mul]⟩

section eigen4

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

lemma Chaos4.ouL_pderiv (hF : Chaos4 F) (j : ι) : ouL (pderiv j F) = -(3 * pderiv j F) := by
  rw [Grothe.Chaos.Fourth.ouL_pderiv, hF.eig, map_neg, ofNat_mul_apply]
  ring

lemma Chaos4.ouL_pderiv2 (hF : Chaos4 F) (i j : ι) :
    ouL (pderiv i (pderiv j F)) = -(2 * pderiv i (pderiv j F)) := by
  rw [Grothe.Chaos.Fourth.ouL_pderiv, hF.ouL_pderiv, map_neg, ofNat_mul_apply]
  ring

lemma Chaos4.ouL_pderiv3 (hF : Chaos4 F) (i j k : ι) :
    ouL (pderiv i (pderiv j (pderiv k F))) = -pderiv i (pderiv j (pderiv k F)) := by
  rw [Grothe.Chaos.Fourth.ouL_pderiv, hF.ouL_pderiv2, map_neg, ofNat_mul_apply]
  ring

lemma Chaos4.pderiv2_chaos2 (hF : Chaos4 F) (a b : ι) : Chaos2 (pderiv a (pderiv b F)) where
  eig := hF.ouL_pderiv2 a b
  quad i j := hF.quartic i j a b

lemma Chaos4.ouL_gam (hF : Chaos4 F) : ouL (gam F F) = 2 * gam2 F - 6 * gam F F := by
  unfold gam2
  rw [show gam F F = ∑ i, pderiv i F * pderiv i F from rfl, map_sum, Finset.mul_sum,
    Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_mul, hF.ouL_pderiv]
  ring

lemma Chaos4.ouL_gam2 (hF : Chaos4 F) : ouL (gam2 F) = 2 * gam3 F - 4 * gam2 F := by
  unfold gam2 gam3
  rw [map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [show gam (pderiv j F) (pderiv j F) = ∑ i, pderiv i (pderiv j F) * pderiv i (pderiv j F)
    from rfl, map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_mul, hF.ouL_pderiv2]
  ring

lemma Chaos4.ouL_gam3 (hF : Chaos4 F) : ouL (gam3 F) = 2 * gam4 F - 2 * gam3 F := by
  unfold gam3 gam4
  rw [map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun k _ ↦ ?_
  rw [map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  rw [show gam (pderiv j (pderiv k F)) (pderiv j (pderiv k F))
      = ∑ i, pderiv i (pderiv j (pderiv k F)) * pderiv i (pderiv j (pderiv k F))
    from rfl, map_sum, Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [ouL_mul, hF.ouL_pderiv3]
  ring

lemma Chaos4.ouL_tau1 (hF : Chaos4 F) :
    ouL (tau1 F) = -(6 * (tau1 F - tau2 F)) := by
  unfold tau1 tau2
  rw [ouL_C_mul, hF.ouL_gam]
  have h1 : (6 : MvPolynomial ι ℝ) * (C (1 / 4 : ℝ) * gam F F)
      = C (1 / 4 : ℝ) * (6 * gam F F) := by ring
  have h2 : (6 : MvPolynomial ι ℝ) * (C (1 / 12 : ℝ) * gam2 F)
      = C (1 / 4 : ℝ) * (2 * gam2 F) := by
    have hc : (6 : MvPolynomial ι ℝ) * C (1 / 12 : ℝ) = C (1 / 4 : ℝ) * 2 := by
      rw [show (6 : MvPolynomial ι ℝ) = C 6 from map_ofNat C 6,
          show (2 : MvPolynomial ι ℝ) = C 2 from map_ofNat C 2, ← C_mul, ← C_mul]
      norm_num
    calc (6 : MvPolynomial ι ℝ) * (C (1 / 12 : ℝ) * gam2 F)
        = ((6 : MvPolynomial ι ℝ) * C (1 / 12 : ℝ)) * gam2 F := by ring
      _ = (C (1 / 4 : ℝ) * 2) * gam2 F := by rw [hc]
      _ = C (1 / 4 : ℝ) * (2 * gam2 F) := by ring
  rw [mul_sub 6, h1, h2]
  ring

lemma Chaos4.ouL_tau2 (hF : Chaos4 F) :
    ouL (tau2 F) = -(4 * (tau2 F - tau3 F)) := by
  unfold tau2 tau3
  rw [ouL_C_mul, hF.ouL_gam2]
  have h2 : (4 : MvPolynomial ι ℝ) * (C (1 / 24 : ℝ) * gam3 F)
      = C (1 / 12 : ℝ) * (2 * gam3 F) := by
    have hc : (4 : MvPolynomial ι ℝ) * C (1 / 24 : ℝ) = C (1 / 12 : ℝ) * 2 := by
      rw [show (4 : MvPolynomial ι ℝ) = C 4 from map_ofNat C 4,
          show (2 : MvPolynomial ι ℝ) = C 2 from map_ofNat C 2, ← C_mul, ← C_mul]
      norm_num
    calc (4 : MvPolynomial ι ℝ) * (C (1 / 24 : ℝ) * gam3 F)
        = ((4 : MvPolynomial ι ℝ) * C (1 / 24 : ℝ)) * gam3 F := by ring
      _ = (C (1 / 12 : ℝ) * 2) * gam3 F := by rw [hc]
      _ = C (1 / 12 : ℝ) * (2 * gam3 F) := by ring
  rw [mul_sub 4, h2]
  ring

end eigen4

/-- A **Gaussian expectation** on polynomials: a normalized linear functional satisfying
`E[xᵢ P] = E[∂ᵢ P]`. -/
structure IsGaussianExpectation (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) : Prop where
  one : E 1 = 1
  ibp : ∀ (i : ι) (P : MvPolynomial ι ℝ), E (X i * P) = E (pderiv i P)

/-- Orthogonal Wiener–Itô projections of `F²` for `Chaos4 F`. -/
def J2 (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  tau3 F - C (E (F * F))

def J4c (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  tau2 F - 2 * tau3 F + C (E (F * F))

def J6 (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  tau1 F - 3 * tau2 F + 3 * tau3 F - C (E (F * F))

def R8 (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  F * F - C (E (F * F)) - 4 * J2 E F - 6 * J4c E F - 4 * J6 E F

section expectation

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
include hE

omit [Fintype ι] in
lemma gE_C (c : ℝ) : E (C c) = c := by
  rw [← mul_one (C c), C_mul_apply, hE.one, mul_one]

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

/-- Eigenfunctions of `ouL` with distinct eigenvalues are orthogonal under `E`. -/
lemma gE_orthog_of_ouL {P Q : MvPolynomial ι ℝ} {a b : ℝ}
    (hP : ouL P = -(C a * P)) (hQ : ouL Q = -(C b * Q)) (hab : a ≠ b) :
    E (P * Q) = 0 := by
  have h := gE_mul_ouL_comm hE P Q
  rw [hP, hQ, show P * -(C b * Q) = -(C b * (P * Q)) by ring,
      show Q * -(C a * P) = -(C a * (P * Q)) by ring,
      map_neg, map_neg, C_mul_apply, C_mul_apply] at h
  have hd : (a - b) * E (P * Q) = 0 := by linarith
  exact (mul_eq_zero.mp hd).resolve_left (sub_ne_zero.mpr hab)

lemma gE_eq_zero_of_ouL {P : MvPolynomial ι ℝ} {a : ℝ}
    (hP : ouL P = -(C a * P)) (ha : a ≠ 0) : E P = 0 := by
  have h := gE_orthog_of_ouL hE hP (Q := 1) (b := 0) (by simp [ouL_apply]) ha
  simpa using h

section tower4

variable [DecidableEq ι] {F : MvPolynomial ι ℝ} (hF : Chaos4 F)
include hF

omit [DecidableEq ι] in
lemma Chaos4.gE_gam : E (gam F F) = 4 * E (F * F) := by
  have h := gE_ouL hE (F * F)
  rw [hF.ouL_sq, map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith

lemma Chaos4.gE_gam2 : E (gam2 F) = 12 * E (F * F) := by
  have h := gE_ouL hE (gam F F)
  rw [hF.ouL_gam, map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith [hF.gE_gam hE]

lemma Chaos4.gE_gam3 : E (gam3 F) = 24 * E (F * F) := by
  have h := gE_ouL hE (gam2 F)
  rw [hF.ouL_gam2, map_sub, ofNat_mul_apply, ofNat_mul_apply] at h
  linarith [hF.gE_gam2 hE]

lemma Chaos4.gam4_eq : gam4 F = C (24 * E (F * F)) := by
  obtain ⟨τ, hτ⟩ := hF.gam4_const
  have h := gE_ouL hE (gam3 F)
  rw [hF.ouL_gam3, hτ, map_sub, ofNat_mul_apply, ofNat_mul_apply, gE_C hE] at h
  have e : τ = 24 * E (F * F) := by linarith [hF.gE_gam3 hE]
  rw [hτ, e]

omit [DecidableEq ι] in
lemma Chaos4.gE_tau1 : E (tau1 F) = E (F * F) := by
  unfold tau1; rw [C_mul_apply, hF.gE_gam hE]; ring

lemma Chaos4.gE_tau2 : E (tau2 F) = E (F * F) := by
  unfold tau2; rw [C_mul_apply, hF.gE_gam2 hE]; ring

lemma Chaos4.gE_tau3 : E (tau3 F) = E (F * F) := by
  unfold tau3; rw [C_mul_apply, hF.gE_gam3 hE]; ring

lemma Chaos4.ouL_tau3 : ouL (tau3 F) = -(2 * (tau3 F - C (E (F * F)))) := by
  unfold tau3
  rw [ouL_C_mul, hF.ouL_gam3, hF.gam4_eq hE]
  have hc : (2 : MvPolynomial ι ℝ) * C (E (F * F)) = C (1 / 24 : ℝ) * (2 * C (24 * E (F * F))) := by
    rw [show (2 : MvPolynomial ι ℝ) = C 2 from map_ofNat C 2, ← C_mul, ← C_mul, ← C_mul]
    congr 1; ring
  rw [mul_sub 2, hc]
  ring

lemma Chaos4.ouL_J2 : ouL (J2 E F) = -(2 * J2 E F) := by
  unfold J2
  rw [map_sub, hF.ouL_tau3 hE, ouL_C]
  ring

lemma Chaos4.ouL_J4c : ouL (J4c E F) = -(4 * J4c E F) := by
  unfold J4c
  rw [map_add, map_sub, ofNat_mul_apply, hF.ouL_tau2, hF.ouL_tau3 hE, ouL_C]
  ring

lemma Chaos4.ouL_J6 : ouL (J6 E F) = -(6 * J6 E F) := by
  unfold J6
  rw [map_sub, map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply,
    hF.ouL_tau1, hF.ouL_tau2, hF.ouL_tau3 hE, ouL_C]
  ring

lemma Chaos4.ouL_R8 : ouL (R8 E F) = -(8 * R8 E F) := by
  have hgam : 2 * gam F F = 8 * tau1 F := by
    unfold tau1
    have hc : (8 : MvPolynomial ι ℝ) * C (1 / 4 : ℝ) = 2 := by
      rw [show (8 : MvPolynomial ι ℝ) = C 8 from map_ofNat C 8,
          show (2 : MvPolynomial ι ℝ) = C 2 from map_ofNat C 2, ← C_mul]
      norm_num
    calc 2 * gam F F = ((8 : MvPolynomial ι ℝ) * C (1 / 4 : ℝ)) * gam F F := by rw [hc]
      _ = 8 * (C (1 / 4 : ℝ) * gam F F) := by ring
  unfold R8
  rw [map_sub, map_sub, map_sub, map_sub, hF.ouL_sq, hgam, ouL_C,
    ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.ouL_J2 hE, hF.ouL_J4c hE, hF.ouL_J6 hE]
  unfold J2 J4c J6
  ring

lemma Chaos4.J2_chaos2 : Chaos2 (J2 E F) where
  eig := hF.ouL_J2 hE
  quad i j := by
    choose t ht using hF.quartic
    refine ⟨(1 / 12 : ℝ) * ∑ c, ∑ b, ∑ a, t i a b c * t j a b c, ?_⟩
    unfold J2 tau3 gam3 gam
    rw [map_sub, pderiv_C, sub_zero, pderiv_C_mul, pderiv_C_mul]
    have hsum : pderiv i (pderiv j (∑ k, ∑ b, ∑ a,
          pderiv a (pderiv b (pderiv k F)) * pderiv a (pderiv b (pderiv k F))))
        = C (2 * ∑ c, ∑ b, ∑ a, t i a b c * t j a b c) := by
      simp only [map_sum, pderiv_mul, map_add, ht, pderiv_C, zero_mul, mul_zero, add_zero,
        zero_add, ← map_mul, Finset.mul_sum]
      refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun a _ ↦ ?_
      rw [← C_add]
      congr 1; ring
    rw [hsum, ← C_mul]
    congr 1; ring

end tower4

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

theorem stein_scalar {f f' : ℝ → ℝ} (hderiv : ∀ t, HasDerivAt f (f' t) t)
    (hf : Integrable f (gaussianReal 0 1)) (hf' : Integrable f' (gaussianReal 0 1))
    (hxf : Integrable (fun t ↦ t * f t) (gaussianReal 0 1)) :
    ∫ t, t * f t ∂(gaussianReal 0 1) = ∫ t, f' t ∂(gaussianReal 0 1) := by
  have hrhof := (integrable_gaussian_iff f).mp hf
  have hrhof' := (integrable_gaussian_iff f').mp hf'
  have hrhoxf := (integrable_gaussian_iff (fun t ↦ t * f t)).mp hxf
  have hneg : Integrable (fun t ↦ (-t * gaussianPDFReal 0 1 t) * f t) := by
    convert hrhoxf.neg using 1
    ext t; simp only [Pi.neg_apply]; ring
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

/-- Two differentiable functions agreeing to first order at `s` glue to a differentiable one. -/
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

end

end Grothe.Chaos.Fourth
