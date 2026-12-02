import Grothe.Chaos.Core.Gaussian
import Grothe.Chaos.Core.Stein
import Grothe.Chaos.Core.ComplexTransfer

/-!
# Fourth-chaos specialization of the shared Gaussian, OU, and 4-tensor core

Re-exports the degree-generic polynomial Ornstein–Uhlenbeck calculus, standard Gaussian measure,
coordinate Stein integration by parts, `C¹` gluing, and rotation generator `rotD` from
`Grothe.Chaos.Core`, and develops the quadratic (`Chaos2`) and quartic (`Chaos4`) Wiener chaos
eigenfunction algebra, the iterated carré-du-champ gradient tower `τ₁, τ₂, τ₃`, and the
Wiener–Itô projections `J₂, J₄c, J₆, R₈` of `F²`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open MeasureTheory ProbabilityTheory MvPolynomial Grothe.Chaos.Core
open scoped NNReal

namespace Grothe.Chaos.Fourth

export Grothe.Chaos.Core (
  ofNat_mul_apply pderiv_pderiv_comm C_mul_apply
  ouL ouL_apply ouL_C ouL_C_mul
  gam gam_comm gam_C_left gam_C_right gam_add_left gam_add_right
  gam_sub_left gam_sub_right gam_C_mul_left gam_mul_left gam_mul_self
  ouL_mul ouL_pderiv
  IsGaussianExpectation
  stdGaussian integrable_pow_gaussian integrable_eval integrable_of_abs_le_eval memLp_eval
  stein_scalar stein_coordinate hasDerivAt_eval_update
  gaussE gaussE_apply gaussE_isGaussianExpectation gaussE_mul_self_nonneg
  hasDerivAt_glue
  sgnR abs_sgnR sgnR_of_pos sgnR_of_neg oddExt evenExt
  oddExt_of_nonneg oddExt_of_nonpos hasDerivAt_oddExt hasDerivAt_evenExt
  PolyBoundC1 polyBoundC1_oddExt polyBoundC1_evenExt
  rotD rotD_add rotD_sub rotD_neg rotD_C rotD_C_mul rotD_mul rotD_finset_sum gE_rotD
)

noncomputable section

/-! ### Section 1: Quadratic (`Chaos2`) and quartic (`Chaos4`) Wiener chaos -/

section ou_algebra

variable {ι : Type*} [Fintype ι]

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

/-- Every `Chaos2` polynomial belongs to the degree-generic `WienerChaos 2` space. -/
lemma Chaos2.toWienerChaos {F : MvPolynomial ι ℝ} (hF : Chaos2 F) :
    WienerChaos 2 F where
  deg := by
    by_cases h0 : F = 0
    · simp [h0]
    · have h := totalDegree_eq_of_ouL_eig (k := 2) (by simpa using hF.eig) h0
      omega
  eig := by simpa using hF.eig

/-- Every `Chaos4` polynomial belongs to the degree-generic `WienerChaos 4` space (and hence to
`GaussianHilbertCompat.wienerChaos` via `WienerChaos.toLp_mem_wienerChaos`). -/
lemma Chaos4.toWienerChaos {F : MvPolynomial ι ℝ} (hF : Chaos4 F) :
    WienerChaos 4 F where
  deg := by
    by_cases h0 : F = 0
    · simp [h0]
    · have h := totalDegree_eq_of_ouL_eig (k := 4) (by simpa using hF.eig) h0
      omega
  eig := by simpa using hF.eig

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
lemma gE_C (c : ℝ) : E (C c) = c := hE.const c

theorem gE_mul_ouL (P Q : MvPolynomial ι ℝ) : E (P * ouL Q) = -E (gam P Q) :=
  hE.ibp_ouL P Q

lemma gE_ouL (Q : MvPolynomial ι ℝ) : E (ouL Q) = 0 := hE.ouL_eq_zero Q

lemma gE_mul_ouL_comm (P Q : MvPolynomial ι ℝ) : E (P * ouL Q) = E (Q * ouL P) := by
  rw [gE_mul_ouL hE, gE_mul_ouL hE, gam_comm]

lemma gE_orthog_of_ouL {P Q : MvPolynomial ι ℝ} {a b : ℝ}
    (hP : ouL P = -(C a * P)) (hQ : ouL Q = -(C b * Q)) (hab : a ≠ b) :
    E (P * Q) = 0 :=
  hE.ortho_eigen (a := -a) (b := -b) (fun h ↦ hab (neg_inj.mp h))
    (by rw [hP, map_neg, neg_mul]) (by rw [hQ, map_neg, neg_mul])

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

/-! ### Section 2: Gaussian density helper for 1D integrability -/

lemma integrable_gaussian_iff (f : ℝ → ℝ) :
    Integrable f (gaussianReal 0 1) ↔ Integrable (fun t ↦ gaussianPDFReal 0 1 t * f t) := by
  rw [gaussianReal_of_var_ne_zero 0 (by norm_num : (1 : ℝ≥0) ≠ 0)]
  rw [integrable_withDensity_iff (measurable_gaussianPDF 0 1)
    (Filter.Eventually.of_forall fun x ↦ gaussianPDF_lt_top (μ := 0) (v := 1) (x := x))]
  simp only [toReal_gaussianPDF, mul_comm]

end

end Grothe.Chaos.Fourth
