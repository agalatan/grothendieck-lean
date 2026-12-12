import Grothe.LowerAnalytic.JointSixthCore
import Grothe.LowerAnalytic.WickChaos

/-!
# Moments, contractions, and pointwise cones for real third Gaussian chaos

This module develops the real Ornstein–Uhlenbeck tower `(F, τ, η)` and exact Wiener–Itô
contraction algebra for any real cubic chaos `F : MvPolynomial ι ℝ` (`Chaos3 F`) and any
Gaussian expectation `E` (`IsGaussianExpectation E`):

* **Normalized tower polynomials**:
  `tauP F = (1/3) Γ(F, F)`, `etaP F = (1/6) Γ₂(F)`, `sigP F = (1/2) Γ(F, τ)`,
  `nuP F = (1/2) Γ(F, η)`, and carré-du-champ entries `wTauP`, `wTauEtaP`, `wEtaP`.
* **Exact quadratic formula for `η`**: from `ouL (∂_a ∂_b F) = -∂_a ∂_b F` and constant third
  derivatives, `∂_a ∂_b F = ∑ k, C (6 f_{kab}) X_k` and `η = ∑ i, ∑ j, C (M_{ij}) X_i X_j`
  where `M_{ij} = 6 kerG f i j`.
* **Master `η - E[F²]` expectation identity** (`Chaos3.gE_mul_etaP_sub`):
  `E[P (η - C(E F²))] = ∑ i, ∑ j, M_{ij} E[∂_j ∂_i P]`, yielding closed-form moments for
  `(η - S)²`, `(η - S)³`, `(η - S)⁴`, `(τ - S)(η - S)`, `F²(η - S)`, `w_η`, `w_{τ,η}`,
  `(τ - S)²`, `w_τ`, and `E[ν²] ≤ 9 tr(M³) + 6 m^{3/2}`.
* **Matrix trace and sixth-cumulant bounds**: pure Cauchy–Schwarz proofs (no spectral theorem) of
  `u ≤ m ≤ (E F²)²`, `m² ≤ (E F²) tr(M³)`, `(tr(M⁴))² ≤ m (tr(M³))²`, the signed sixth-cumulant
  bound retaining `-4320 tr(M³)`, and the unconditional bound `κ₆(F) ≤ 67 κ₄(F)^{3/2}`.
* **Pointwise gradient and operator cones**: `w_η ≤ 4 √m η`, `ν² ≤ 3 √m τ η`, `σ² ≤ 6 τ² η`,
  and the `3 × 3` `(DF, Dτ, Dη)` Gram inequality.
-/

open MvPolynomial

namespace Grothe.Chaos.Third

open Grothe.LowerAnalytic


noncomputable section

private lemma pderiv_X_ite {ι : Type*} [DecidableEq ι] (i j : ι) :
    pderiv i (X j : MvPolynomial ι ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

lemma cubicKernel_symm_all {ι : Type*} (F : MvPolynomial ι ℝ) :
    (∀ a b c, cubicKernel F a b c = cubicKernel F b a c) ∧
    (∀ a b c, cubicKernel F a b c = cubicKernel F c b a) ∧
    (∀ a b c, cubicKernel F a b c = cubicKernel F a c b) := by
  have h12 : ∀ a b c, cubicKernel F a b c = cubicKernel F b a c := cubicKernel_symm12 F
  have h13 : ∀ a b c, cubicKernel F a b c = cubicKernel F c b a := fun a b c ↦ by
    unfold cubicKernel; rw [kern_rev]
  refine ⟨h12, h13, fun a b c ↦ ?_⟩
  rw [h13 a b c, h12 c b a, h13 b c a]

variable {ι : Type*} [Fintype ι]

/-! ### Section 1: Normalized tower polynomials and tensor invariants -/

/-- Normalized first carré du champ `τ = (1/3) ‖DF‖²`. -/
def tauP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 3) * gam F F

/-- Normalized Hessian norm squared `η = (1/6) ‖D²F‖_HS²`. -/
def etaP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 6) * gam2 F

/-- Radial-type cubic gradient contraction `σ = (1/2) ⟨DF, Dτ⟩`. -/
def sigP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 2) * gam F (tauP F)

/-- Mixed gradient contraction `ν = (1/2) ⟨DF, Dη⟩`. -/
def nuP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := C (1 / 2) * gam F (etaP F)

/-- `w_τ = ‖Dτ‖²`. -/
def wTauP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := gam (tauP F) (tauP F)

/-- `w_{τ,η} = ⟨Dτ, Dη⟩`. -/
def wTauEtaP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := gam (tauP F) (etaP F)

/-- `w_η = ‖Dη‖²`. -/
def wEtaP (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ := gam (etaP F) (etaP F)

/-- Normalized positive semidefinite contraction matrix `M_{ij} = 6 kerG (cubicKernel F) i j`. -/
def gramM (F : MvPolynomial ι ℝ) (i j : ι) : ℝ := 6 * kerG (cubicKernel F) i j

/-- `m = tr(M²) = 36 tenS (cubicKernel F)`. -/
def invM (F : MvPolynomial ι ℝ) : ℝ := 36 * tenS (cubicKernel F)

/-- `u = 36 tenH (cubicKernel F)`. -/
def invU (F : MvPolynomial ι ℝ) : ℝ := 36 * tenH (cubicKernel F)

/-- `tr(M³) = 216 tenV (cubicKernel F)`. -/
def invT3M (F : MvPolynomial ι ℝ) : ℝ := 216 * tenV (cubicKernel F)

/-- `tr(M⁴) = ∑_{a,b} (M²)_{ab}²`. -/
def invT4M (F : MvPolynomial ι ℝ) : ℝ :=
  ∑ a, ∑ b, (∑ c, gramM F a c * gramM F c b) ^ 2

lemma gramM_symm (F : MvPolynomial ι ℝ) (i j : ι) : gramM F i j = gramM F j i := by
  unfold gramM; rw [kerG_symm]

lemma invM_eq_sum_sq (F : MvPolynomial ι ℝ) : invM F = ∑ i, ∑ j, gramM F i j ^ 2 := by
  unfold invM tenS gramM
  simp only [Finset.mul_sum]
  exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ by ring

lemma invT3M_eq_sum (F : MvPolynomial ι ℝ) :
    invT3M F = ∑ a, ∑ b, ∑ c, gramM F a b * gramM F b c * gramM F c a := by
  unfold invT3M tenV gramM
  simp only [Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ by ring

lemma invM_nonneg (F : MvPolynomial ι ℝ) : 0 ≤ invM F := by
  unfold invM; have := tenS_nonneg (cubicKernel F); positivity

lemma invU_nonneg (F : MvPolynomial ι ℝ) : 0 ≤ invU F := by
  unfold invU; have := tenH_nonneg (cubicKernel F); positivity

lemma invT3M_nonneg (F : MvPolynomial ι ℝ) : 0 ≤ invT3M F := by
  unfold invT3M; have := tenV_nonneg (cubicKernel F); positivity

lemma invT4M_nonneg (F : MvPolynomial ι ℝ) : 0 ≤ invT4M F := by
  unfold invT4M; positivity

lemma invU_le_invM (F : MvPolynomial ι ℝ) : invU F ≤ invM F := by
  unfold invU invM
  linarith [tenH_le_tenS (cubicKernel F)]

/-! ### Section 2: Exact polynomial structure of `∂²F`, `η`, and `∂η` -/

section poly_structure

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

/-- Every second partial derivative of a third-chaos polynomial is a homogeneous linear form
with coefficients `6 f_{kab}`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.pderiv2_eq_sum (hF : Chaos3 F) (a b : ι) :
    pderiv a (pderiv b F) = ∑ k, C (6 * cubicKernel F k a b) * X k := by
  have heig := hF.ouL_pderiv2 a b
  rw [ouL_apply] at heig
  have hstep : ∀ k, pderiv k (pderiv k (pderiv a (pderiv b F)))
      - X k * pderiv k (pderiv a (pderiv b F))
      = -(C (6 * cubicKernel F k a b) * X k) := fun k ↦ by
    have h3 : pderiv k (pderiv a (pderiv b F)) = C (6 * cubicKernel F k a b) := by
      rw [hF.pderiv3_eq]; congr 1; unfold cubicKernel; ring
    rw [h3, pderiv_C]; ring
  simp only [hstep, Finset.sum_neg_distrib] at heig
  exact neg_inj.mp heig.symm

/-- Exact quadratic-form representation `η = ∑_{i,j} M_{ij} X_i X_j`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.etaP_eq_quad (hF : Chaos3 F) :
    etaP F = ∑ i, ∑ j, C (gramM F i j) * (X i * X j) := by
  obtain ⟨h12, _, h23⟩ := cubicKernel_symm_all F
  have hcyc : ∀ k a b, cubicKernel F k a b = cubicKernel F a b k := fun k a b ↦ by
    rw [h12 k a b, h23 a k b]
  unfold etaP gam2 gam
  simp only [hF.pderiv2_eq_sum, Finset.sum_mul_sum]
  have hpull : (C (1 / 6) : MvPolynomial ι ℝ) * ∑ b, ∑ a, ∑ i, ∑ j,
        C (6 * cubicKernel F i a b) * X i * (C (6 * cubicKernel F j a b) * X j)
      = ∑ b, ∑ a, ∑ i, ∑ j,
        C (6 * (cubicKernel F a b i * cubicKernel F a b j)) * (X i * X j) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [hcyc i a b, hcyc j a b]
    have hc : (C (1 / 6) : MvPolynomial ι ℝ) * C (6 * cubicKernel F a b i)
          * C (6 * cubicKernel F a b j)
        = C (6 * (cubicKernel F a b i * cubicKernel F a b j)) := by
      simp only [← C_mul]; congr 1; ring
    calc (C (1 / 6) : MvPolynomial ι ℝ)
          * (C (6 * cubicKernel F a b i) * X i * (C (6 * cubicKernel F a b j) * X j))
        = ((C (1 / 6) : MvPolynomial ι ℝ) * C (6 * cubicKernel F a b i)
            * C (6 * cubicKernel F a b j)) * (X i * X j) := by ring
      _ = C (6 * (cubicKernel F a b i * cubicKernel F a b j)) * (X i * X j) := by rw [hc]
  rw [hpull]
  conv_lhs =>
    rw [Finset.sum_comm]
    arg 2; ext a; rw [Finset.sum_comm]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  conv_lhs =>
    arg 2; ext a; rw [Finset.sum_comm]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  simp only [← Finset.sum_mul, ← map_sum]
  congr 1; congr 1
  unfold gramM kerG
  simp only [Finset.mul_sum]

/-- `∂_k η = 2 ∑_j M_{kj} X_j`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.pderiv_etaP (hF : Chaos3 F) (k : ι) :
    pderiv k (etaP F) = 2 * ∑ j, C (gramM F k j) * X j := by
  rw [hF.etaP_eq_quad, map_sum]
  have hrow : ∀ i, pderiv k (∑ j, C (gramM F i j) * (X i * X j))
      = (if i = k then ∑ j, C (gramM F k j) * X j else 0) + C (gramM F i k) * X i := fun i ↦ by
    rw [map_sum]
    have h1 : ∑ j, pderiv k (C (gramM F i j) * (X i * X j))
        = ∑ j, (C (gramM F i j) * (C (if i = k then 1 else 0) * X j)
            + C (gramM F i j) * (X i * C (if j = k then 1 else 0))) := by
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [pderiv_C_mul, pderiv_mul, pderiv_X_ite, pderiv_X_ite]
      ring
    rw [h1, Finset.sum_add_distrib]
    congr 1
    · by_cases hik : i = k
      · subst hik; simp
      · simp [hik]
    · rw [Finset.sum_eq_single k]
      · simp
      · intro j _ hjk; simp [hjk]
      · simp
  simp only [hrow, Finset.sum_add_distrib, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
  have hsym : ∑ i, C (gramM F i k) * X i = ∑ j, C (gramM F k j) * X j :=
    Finset.sum_congr rfl fun j _ ↦ by rw [gramM_symm]
  rw [hsym]; ring

/-- `∂_l ∂_k η = 2 M_{kl}`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.pderiv2_etaP (hF : Chaos3 F) (k l : ι) :
    pderiv l (pderiv k (etaP F)) = C (2 * gramM F k l) := by
  rw [hF.pderiv_etaP k, ofNat_mul_apply, map_sum]
  have h1 : ∑ j, pderiv l (C (gramM F k j) * X j)
      = ∑ j, C (gramM F k j) * C (if j = l then 1 else 0) :=
    Finset.sum_congr rfl fun j _ ↦ by rw [pderiv_C_mul, pderiv_X_ite]
  rw [h1, Finset.sum_eq_single l]
  · simp only [↓reduceIte, map_one, mul_one, ← map_ofNat C 2, ← C_mul]
  · intro j _ hjl; simp [hjl]
  · simp

/-- `L τ = 4 (η - τ)`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.ouL_tauP
    (hF : Chaos3 F) : ouL (tauP F) = 4 * (etaP F - tauP F) := by
  unfold tauP etaP
  rw [ouL_C_mul, hF.ouL_gam]
  simp only [← map_ofNat C 2, ← map_ofNat C 4, mul_sub, ← mul_assoc, ← C_mul]
  norm_num

end poly_structure

/-! ### Section 3: Master `η - S` expectation formula and exact contractions -/

section moments

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ}
include hE

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_tauP (hF : Chaos3 F) : E (tauP F) = E (F * F) := by
  unfold tauP; rw [C_mul_apply, hF.gE_gam hE]; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_F_sq_tau_sub (hF : Chaos3 F) :
    E (F ^ 2 * (tauP F - C (E (F * F)))) = (E (F ^ 4) - 3 * E (F ^ 2) ^ 2) / 3 := by
  have h := gE_mul_ouL hE (F * F * F) F
  rw [hF.eig, gam_mul_left, gam_mul_left, show F * F * F * -(3 * F) = -(3 * F ^ 4) by ring,
    map_neg, ofNat_mul_apply,
    show F * F * gam F F + F * (F * gam F F + F * gam F F) = 3 * (F ^ 2 * gam F F) by ring,
    ofNat_mul_apply] at h
  have htau : E (F ^ 2 * tauP F) = E (F ^ 4) / 3 := by
    unfold tauP
    rw [show F ^ 2 * (C (1 / 3) * gam F F) = C (1 / 3) * (F ^ 2 * gam F F) by ring, C_mul_apply]
    linarith
  rw [mul_sub, map_sub, htau, mul_comm (F ^ 2) (C _), C_mul_apply, show F ^ 2 = F * F from sq F]
  linarith

variable [DecidableEq ι]

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_etaP (hF : Chaos3 F) : E (etaP F) = E (F * F) := by
  unfold etaP; rw [C_mul_apply, hF.gE_gam2 hE]; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.trace_gramM
    (hF : Chaos3 F) : ∑ i, gramM F i i = E (F * F) := by
  rw [hF.gE_sq_eq_kernel hE]
  unfold gramM kerG
  simp only [← Finset.mul_sum]
  congr 1
  conv_lhs =>
    rw [Finset.sum_comm]
    arg 2; ext a; rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ sq (cubicKernel F a b c) |>.symm

/-- `L η = -2 (η - E F²)`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.ouL_etaP (hF : Chaos3 F) :
    ouL (etaP F) = -(2 * (etaP F - C (E (F * F)))) := by
  unfold etaP
  rw [ouL_C_mul, hF.ouL_gam2, hF.gam3_eq hE]
  simp only [← map_ofNat C 2, mul_sub, ← mul_assoc, ← C_mul]
  norm_num

/-- `L ((1/2)(η - E F²)²) = w_η - 2 (η - E F²)²`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.ouL_etaP_sub_sq (hF : Chaos3 F) :
    ouL (C (1 / 2) * ((etaP F - C (E (F * F))) * (etaP F - C (E (F * F)))))
      = wEtaP F - 2 * ((etaP F - C (E (F * F))) * (etaP F - C (E (F * F)))) := by
  set d := etaP F - C (E (F * F))
  have hd_ouL : ouL d = -(2 * d) := by
    simp only [d, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero]
  have hd_gam : gam d d = wEtaP F := by
    simp only [d, wEtaP, gam, map_sub, pderiv_C, sub_zero]
  rw [ouL_C_mul, ouL_mul, hd_ouL, hd_gam]
  have h2 : (C (1 / 2) : MvPolynomial ι ℝ) * 2 = 1 := by
    rw [← map_ofNat C 2, ← C_mul]; norm_num
  linear_combination (wEtaP F - 2 * (d * d)) * h2

/-- **Master `η - E F²` expectation formula**: for every polynomial `P`,
`E[P (η - E F²)] = ∑_{i,j} M_{ij} E[∂_j ∂_i P]`. -/
theorem _root_.Grothe.LowerAnalytic.Chaos3.gE_mul_etaP_sub (hF : Chaos3 F) (P : MvPolynomial ι ℝ) :
    E (P * (etaP F - C (E (F * F)))) = ∑ i, ∑ j, gramM F i j * E (pderiv j (pderiv i P)) := by
  set d := etaP F - C (E (F * F))
  have hd_ouL : ouL d = -(2 * d) := by
    simp only [d, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero]
  have hibp := gE_mul_ouL hE P d
  rw [hd_ouL, show P * -(2 * d) = -(2 * (P * d)) by ring, map_neg, ofNat_mul_apply] at hibp
  have hgam : E (gam P d) = 2 * ∑ i, ∑ j, gramM F i j * E (pderiv j (pderiv i P)) := by
    unfold gam
    rw [map_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    have hp : pderiv i d = 2 * ∑ j, C (gramM F i j) * X j := by
      simp only [d, map_sub, pderiv_C, sub_zero, hF.pderiv_etaP i]
    have hmul : pderiv i P * (2 * ∑ j, C (gramM F i j) * X j)
        = 2 * ∑ j, C (gramM F i j) * (X j * pderiv i P) := by
      rw [mul_left_comm, Finset.mul_sum, Finset.mul_sum, Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ ↦ by ring
    rw [hp, hmul, ofNat_mul_apply, map_sum, Finset.mul_sum, Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [C_mul_apply, hE.ibp]
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_eta_sub_zero
    (hF : Chaos3 F) : E (etaP F - C (E (F * F))) = 0 := by
  rw [map_sub, hF.gE_etaP hE, gE_C hE, sub_self]

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_eta_sub_sq (hF : Chaos3 F) :
    E ((etaP F - C (E (F * F))) ^ 2) = 2 * invM F := by
  rw [sq, hF.gE_mul_etaP_sub hE, invM_eq_sum_sq, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  simp only [map_sub, pderiv_C, sub_zero, hF.pderiv2_etaP i j, gE_C hE]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_wEtaP (hF : Chaos3 F) : E (wEtaP F) = 4 * invM F := by
  have h := gE_ouL hE (C (1 / 2) * ((etaP F - C (E (F * F))) * (etaP F - C (E (F * F)))))
  rw [hF.ouL_etaP_sub_sq hE, map_sub, ofNat_mul_apply, ← sq, hF.gE_eta_sub_sq hE] at h
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_pderiv_eta_mul (hF : Chaos3 F) (i j : ι) :
    E (pderiv i (etaP F) * pderiv j (etaP F)) = 4 * ∑ k, gramM F i k * gramM F j k := by
  rw [hF.pderiv_etaP i, hF.pderiv_etaP j]
  have hexp : (2 * ∑ a, C (gramM F i a) * X a) * (2 * ∑ b, C (gramM F j b) * X b)
      = 4 * ∑ a, ∑ b, C (gramM F i a * gramM F j b) * (X a * X b) := by
    calc (2 * ∑ a, C (gramM F i a) * X a) * (2 * ∑ b, C (gramM F j b) * X b)
        = 4 * ((∑ a, C (gramM F i a) * X a) * (∑ b, C (gramM F j b) * X b)) := by ring
      _ = 4 * ∑ a, ∑ b, C (gramM F i a * gramM F j b) * (X a * X b) := by
          congr 1; rw [Finset.sum_mul_sum]
          refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
          rw [C_mul]; ring
  rw [hexp, ofNat_mul_apply, map_sum]
  congr 1
  refine Finset.sum_congr rfl fun a _ ↦ ?_
  rw [map_sum]
  have hrow : ∀ b, E (C (gramM F i a * gramM F j b) * (X a * X b))
      = if b = a then gramM F i a * gramM F j a else 0 := fun b ↦ by
    rw [C_mul_apply, hE.ibp, pderiv_X_ite, gE_C hE]
    split_ifs with hba
    · subst hba; ring
    · ring
  simp only [hrow, Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_eta_sub_cube (hF : Chaos3 F) :
    E ((etaP F - C (E (F * F))) ^ 3) = 8 * invT3M F := by
  set d := etaP F - C (E (F * F))
  rw [show d ^ 3 = d ^ 2 * d by ring, hF.gE_mul_etaP_sub hE (d ^ 2)]
  have hp2 : ∀ i j, E (pderiv j (pderiv i (d ^ 2))) = 8 * ∑ k, gramM F i k * gramM F j k := by
    intro i j
    have hd1 : pderiv i (d ^ 2) = 2 * (d * pderiv i (etaP F)) := by
      rw [sq, pderiv_mul]; simp only [d, map_sub, pderiv_C, sub_zero]; ring
    have hd2 : pderiv j (2 * (d * pderiv i (etaP F)))
        = 2 * (pderiv j (etaP F) * pderiv i (etaP F)) + C (4 * gramM F i j) * d := by
      rw [ofNat_mul_apply, pderiv_mul, hF.pderiv2_etaP i j]
      have hpj : pderiv j d = pderiv j (etaP F) := by simp [d]
      rw [hpj]
      have hc : (2 : MvPolynomial ι ℝ) * C (2 * gramM F i j) = C (4 * gramM F i j) := by
        rw [← map_ofNat C 2, ← C_mul]; congr 1; ring
      linear_combination hc * d
    rw [hd1, hd2, map_add, ofNat_mul_apply, C_mul_apply, hF.gE_eta_sub_zero hE,
      hF.gE_pderiv_eta_mul hE j i]
    have hcomm : ∑ k, gramM F j k * gramM F i k = ∑ k, gramM F i k * gramM F j k :=
      Finset.sum_congr rfl fun k _ ↦ mul_comm _ _
    linarith
  simp only [hp2, invT3M_eq_sum, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
  rw [gramM_symm F j k, gramM_symm F i j]; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_eta_sub_four (hF : Chaos3 F) :
    E ((etaP F - C (E (F * F))) ^ 4) = 12 * invM F ^ 2 + 48 * invT4M F := by
  set d := etaP F - C (E (F * F))
  rw [show d ^ 4 = d ^ 3 * d by ring, hF.gE_mul_etaP_sub hE (d ^ 3)]
  have hp3 : ∀ i j, E (pderiv j (pderiv i (d ^ 3)))
      = 12 * invM F * gramM F i j
        + 48 * ∑ k, ∑ l, gramM F k l * gramM F j k * gramM F i l := fun i j ↦ by
    have hd1 : pderiv i (d ^ 3) = 3 * (d ^ 2 * pderiv i (etaP F)) := by
      rw [show d ^ 3 = d * (d * d) by ring, pderiv_mul, pderiv_mul]
      simp only [d, map_sub, pderiv_C, sub_zero]; ring
    have hd2 : pderiv j (3 * (d ^ 2 * pderiv i (etaP F)))
        = 6 * (pderiv j (etaP F) * pderiv i (etaP F) * d) + C (6 * gramM F i j) * d ^ 2 := by
      rw [ofNat_mul_apply, pderiv_mul, sq, pderiv_mul, hF.pderiv2_etaP i j]
      have hpj : pderiv j d = pderiv j (etaP F) := by simp [d]
      rw [hpj]
      have hc : (3 : MvPolynomial ι ℝ) * C (2 * gramM F i j) = C (6 * gramM F i j) := by
        rw [← map_ofNat C 3, ← C_mul]; congr 1; ring
      linear_combination hc * (d * d)
    have hsub : E (pderiv j (etaP F) * pderiv i (etaP F) * d)
        = 8 * ∑ k, ∑ l, gramM F k l * gramM F j k * gramM F i l := by
      rw [hF.gE_mul_etaP_sub hE (pderiv j (etaP F) * pderiv i (etaP F))]
      have hqp : ∀ k l, E (pderiv l (pderiv k (pderiv j (etaP F) * pderiv i (etaP F))))
          = 4 * (gramM F j k * gramM F i l + gramM F j l * gramM F i k) := fun k l ↦ by
        rw [pderiv_mul, hF.pderiv2_etaP j k, hF.pderiv2_etaP i k, map_add,
          pderiv_mul, pderiv_C, zero_mul, zero_add, hF.pderiv2_etaP i l,
          pderiv_mul, pderiv_C, mul_zero, add_zero, hF.pderiv2_etaP j l]
        simp only [← C_mul, ← C_add, gE_C hE]; ring
      have hsplit : ∑ k, ∑ l, gramM F k l
            * E (pderiv l (pderiv k (pderiv j (etaP F) * pderiv i (etaP F))))
          = 4 * (∑ k, ∑ l, gramM F k l * gramM F j k * gramM F i l)
            + 4 * (∑ k, ∑ l, gramM F k l * gramM F j l * gramM F i k) := by
        simp only [hqp]
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
        refine Finset.sum_congr rfl fun k _ ↦ ?_
        rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun l _ ↦ by ring
      have hswap : ∑ k, ∑ l, gramM F k l * gramM F j l * gramM F i k
          = ∑ k, ∑ l, gramM F k l * gramM F j k * gramM F i l := by
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun l _ ↦ ?_
        rw [gramM_symm F l k]
      linarith
    rw [hd1, hd2, map_add, ofNat_mul_apply, C_mul_apply, hsub, hF.gE_eta_sub_sq hE]
    ring
  simp only [hp3, mul_add, Finset.sum_add_distrib]
  congr 1
  · calc ∑ i, ∑ j, gramM F i j * (12 * invM F * gramM F i j)
        = 12 * invM F * ∑ i, ∑ j, gramM F i j ^ 2 := by
          simp only [Finset.mul_sum]
          exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ by ring
      _ = 12 * invM F ^ 2 := by rw [← invM_eq_sum_sq F]; ring
  · unfold invT4M
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp only [Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [sq, Finset.sum_mul_sum]
    simp only [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun l _ ↦ ?_
    rw [gramM_symm F k l]; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_tau_eta_sub (hF : Chaos3 F) :
    E ((tauP F - C (E (F * F))) * (etaP F - C (E (F * F)))) = 4 * invM F := by
  set dt := tauP F - C (E (F * F))
  set de := etaP F - C (E (F * F))
  have hdt : ouL dt = 4 * (de - dt) := by
    simp only [dt, de, map_sub, hF.ouL_tauP, ouL_C, sub_zero]
    congr 1; ring
  have hde : ouL de = -(2 * de) := by
    simp only [de, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero]
  have hsym := gE_mul_ouL_comm hE dt de
  rw [hde, hdt, show dt * -(2 * de) = -(2 * (dt * de)) by ring,
    show de * (4 * (de - dt)) = 4 * (de ^ 2) - 4 * (dt * de) by ring,
    map_neg, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.gE_eta_sub_sq hE] at hsym
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_wTauEtaP
    (hF : Chaos3 F) : E (wTauEtaP F) = 8 * invM F := by
  set dt := tauP F - C (E (F * F))
  set de := etaP F - C (E (F * F))
  have hgam : wTauEtaP F = gam dt de := by
    simp only [wTauEtaP, dt, de, gam, map_sub, pderiv_C, sub_zero]
  have hibp := gE_mul_ouL hE dt de
  have hde : ouL de = -(2 * de) := by
    simp only [de, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero]
  rw [← hgam, hde, show dt * -(2 * de) = -(2 * (dt * de)) by ring, map_neg, ofNat_mul_apply,
    hF.gE_tau_eta_sub hE] at hibp
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_pderiv_F_mul (hF : Chaos3 F) (i j : ι) :
    E (pderiv i F * pderiv j F) = 3 * gramM F i j := by
  obtain ⟨h12, _, h23⟩ := cubicKernel_symm_all F
  have hcyc : ∀ k a b, cubicKernel F k a b = cubicKernel F a b k := fun k a b ↦ by
    rw [h12 k a b, h23 a k b]
  have hibp := gE_mul_ouL hE (pderiv i F) (pderiv j F)
  have hgam : E (gam (pderiv i F) (pderiv j F)) = 6 * gramM F i j := by
    unfold gam
    rw [map_sum]
    have hpair : ∀ k, E (pderiv k (pderiv i F) * pderiv k (pderiv j F))
        = ∑ a, 36 * (cubicKernel F k i a * cubicKernel F k j a) := fun k ↦ by
      have hu : ∀ b a, pderiv a (pderiv k (pderiv b F)) = C (6 * cubicKernel F a k b) :=
        fun b a ↦ by rw [hF.pderiv3_eq]; congr 1; unfold cubicKernel; ring
      rw [gE_pair_chaos1 hE (hF.ouL_pderiv2 k j) (hu i) (hu j)]
      refine Finset.sum_congr rfl fun a _ ↦ ?_
      rw [hcyc a k i, hcyc a k j]; ring
    simp only [hpair]
    unfold gramM kerG
    rw [Finset.sum_comm]
    simp only [Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ ↦ Finset.sum_congr rfl fun a _ ↦ ?_
    rw [hcyc k a i, hcyc k a j]; ring
  rw [hF.ouL_pderiv j,
    show pderiv i F * -(2 * pderiv j F) = -(2 * (pderiv i F * pderiv j F)) by ring,
    map_neg, ofNat_mul_apply, hgam] at hibp
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_F_mul_pderiv2 (hF : Chaos3 F) (i j : ι) :
    E (F * pderiv j (pderiv i F)) = 0 := by
  have hsym := gE_mul_ouL_comm hE F (pderiv j (pderiv i F))
  rw [hF.ouL_pderiv2 j i, hF.eig,
    show F * -pderiv j (pderiv i F) = -(F * pderiv j (pderiv i F)) by ring,
    show pderiv j (pderiv i F) * -(3 * F) = -(3 * (F * pderiv j (pderiv i F))) by ring,
    map_neg, map_neg, ofNat_mul_apply] at hsym
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_F_sq_eta_sub (hF : Chaos3 F) :
    E (F ^ 2 * (etaP F - C (E (F * F)))) = 6 * invM F := by
  rw [hF.gE_mul_etaP_sub hE (F ^ 2), invM_eq_sum_sq, Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ ?_
  have hp : pderiv j (pderiv i (F ^ 2))
      = 2 * (pderiv j F * pderiv i F) + 2 * (F * pderiv j (pderiv i F)) := by
    rw [sq, pderiv_mul, map_add, pderiv_mul, pderiv_mul]; ring
  rw [hp, map_add, ofNat_mul_apply, ofNat_mul_apply, hF.gE_pderiv_F_mul hE j i,
    hF.gE_F_mul_pderiv2 hE i j, gramM_symm F j i]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.wick4_inv (hF : Chaos3 F) :
    E (F ^ 4) - 3 * E (F ^ 2) ^ 2 = 36 * invM F + 54 * invU F := by
  rw [hF.wick4 hE]; unfold invM invU; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_tau_sub_sq (hF : Chaos3 F) :
    E ((tauP F - C (E (F * F))) ^ 2) = 8 * invM F + 6 * invU F := by
  set dt := tauP F - C (E (F * F))
  set de := etaP F - C (E (F * F))
  have hrem := chaos3_remainder hE hF
  have hw4 := hF.wick4_inv hE
  have hF4 : E (F * F * (F * F)) = E (F ^ 4) := by congr 1; ring
  have hF2 : E (F ^ 2) = E (F * F) := by rw [sq]
  have hgam_dt : (gam F F - C (3 * E (F * F))) * (gam F F - C (3 * E (F * F))) = 9 * dt ^ 2 := by
    have heq : gam F F - C (3 * E (F * F)) = 3 * dt := by
      simp only [dt, tauP, ← map_ofNat C 3, mul_sub, ← mul_assoc, ← C_mul]
      norm_num
    rw [heq]; ring
  have hJ4 : J4 E F * J4 E F = 9 * dt ^ 2 - 36 * (dt * de) + 36 * de ^ 2 := by
    have heq : J4 E F = 3 * dt - 6 * de := by
      have h1 : (C 3 : MvPolynomial ι ℝ) * C (1 / 3) = 1 := by rw [← C_mul]; norm_num
      have h2 : (C 6 : MvPolynomial ι ℝ) * C (1 / 6) = 1 := by rw [← C_mul]; norm_num
      have h3 : (C 6 : MvPolynomial ι ℝ) * C (E (F * F)) - C 3 * C (E (F * F))
          = C (3 * E (F * F)) := by
        rw [← C_mul, ← C_mul, ← C_sub]; congr 1; ring
      unfold J4 dt de tauP etaP
      rw [← map_ofNat C 3, ← map_ofNat C 6]
      linear_combination -h1 * gam F F + h2 * gam2 F - h3
    rw [heq]; ring
  rw [hF4, hgam_dt, hJ4, ofNat_mul_apply, map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply,
    ofNat_mul_apply, hF.gE_tau_eta_sub hE, hF.gE_eta_sub_sq hE] at hrem
  rw [hF2] at hw4
  linarith

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_wTauP
    (hF : Chaos3 F) : E (wTauP F) = 16 * invM F + 24 * invU F := by
  set dt := tauP F - C (E (F * F))
  set de := etaP F - C (E (F * F))
  have hgam : wTauP F = gam dt (tauP F) := by
    simp only [wTauP, dt, gam, map_sub, pderiv_C, sub_zero]
  have hibp := gE_mul_ouL hE dt (tauP F)
  have htau : ouL (tauP F) = 4 * (de - dt) := by
    rw [hF.ouL_tauP]; congr 1; simp only [dt, de]; ring
  rw [← hgam, htau, show dt * (4 * (de - dt)) = 4 * (dt * de) - 4 * dt ^ 2 by ring,
    map_sub, ofNat_mul_apply, ofNat_mul_apply, hF.gE_tau_eta_sub hE, hF.gE_tau_sub_sq hE] at hibp
  linarith

end moments

/-! ### Section 4: Matrix trace inequalities, `E[ν²]`, and sixth-cumulant bounds -/

/-- `m ≤ (tr M)²`. -/
lemma invM_le_sq_trace (F : MvPolynomial ι ℝ) :
    invM F ≤ (∑ i, gramM F i i) ^ 2 := by
  rw [invM_eq_sum_sq, sq, Finset.sum_mul_sum]
  refine Finset.sum_le_sum fun i _ ↦ Finset.sum_le_sum fun j _ ↦ ?_
  unfold gramM kerG
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι))
    (fun p ↦ cubicKernel F p.1 p.2 i) (fun p ↦ cubicKernel F p.1 p.2 j)
  simp only [Fintype.sum_prod_type] at hcs
  have h6 : (6 * ∑ a, ∑ b, cubicKernel F a b i * cubicKernel F a b j) ^ 2
      = 36 * (∑ a, ∑ b, cubicKernel F a b i * cubicKernel F a b j) ^ 2 := by ring
  have hrhs : 6 * (∑ a, ∑ b, cubicKernel F a b i ^ 2) * (6 * ∑ a, ∑ b, cubicKernel F a b j ^ 2)
      = 36 * ((∑ a, ∑ b, cubicKernel F a b i ^ 2) * ∑ a, ∑ b, cubicKernel F a b j ^ 2) := by ring
  have h1 : ∀ c, (∑ a, ∑ b, cubicKernel F a b c * cubicKernel F a b c)
      = ∑ a, ∑ b, cubicKernel F a b c ^ 2 := fun c ↦
    Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ (sq _).symm
  rw [h6, h1 i, h1 j, hrhs]
  linarith

/-- `tr(M³) ≤ m √m`. -/
lemma invT3M_le (F : MvPolynomial ι ℝ) : invT3M F ≤ invM F * √(invM F) := by
  unfold invT3M invM
  rw [Real.sqrt_mul (by norm_num), show (36 : ℝ) = 6 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  linarith [JointSixth.tenV_le (cubicKernel F)]

/-- Pure Cauchy–Schwarz proof of `m² ≤ (tr M) tr(M³)` via `M = Bᵀ B`. -/
lemma invM_sq_le_trace_mul_invT3M (F : MvPolynomial ι ℝ) :
    invM F ^ 2 ≤ (∑ i, gramM F i i) * invT3M F := by
  let f := cubicKernel F
  have hm : invM F = ∑ p : ι × ι × ι, (6 * f p.1 p.2.1 p.2.2)
      * (∑ j, f p.1 p.2.1 j * gramM F p.2.2 j) := by
    simp only [Fintype.sum_prod_type]
    calc invM F = ∑ c, ∑ j, gramM F c j * gramM F c j := by
          rw [invM_eq_sum_sq]
          exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun j _ ↦ sq _
      _ = ∑ c, ∑ j, (6 * ∑ a, ∑ b, f a b c * f a b j) * gramM F c j := rfl
      _ = ∑ a, ∑ b, ∑ c, (6 * f a b c) * (∑ j, f a b j * gramM F c j) := by
          simp only [Finset.mul_sum, Finset.sum_mul]
          conv_lhs =>
            rw [Finset.sum_comm]
            arg 2; ext j; rw [Finset.sum_comm]
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun a _ ↦ ?_
          conv_lhs =>
            arg 2; ext j; rw [Finset.sum_comm]
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun b _ ↦ ?_
          rw [Finset.sum_comm]
          exact Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun j _ ↦ by ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι × ι))
    (fun p ↦ 6 * f p.1 p.2.1 p.2.2) (fun p ↦ ∑ j, f p.1 p.2.1 j * gramM F p.2.2 j)
  rw [← hm] at hcs
  have h1 : (∑ p : ι × ι × ι, (6 * f p.1 p.2.1 p.2.2) ^ 2) = 6 * ∑ i, gramM F i i := by
    simp only [Fintype.sum_prod_type, gramM, kerG, Finset.mul_sum]
    conv_rhs =>
      rw [Finset.sum_comm]
      arg 2; ext a; rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun i _ ↦ by ring
  have h2 : 6 * (∑ p : ι × ι × ι, (∑ j, f p.1 p.2.1 j * gramM F p.2.2 j) ^ 2) = invT3M F := by
    have hsq_exp : ∀ a b c, (∑ j, f a b j * gramM F c j) ^ 2
        = ∑ j, ∑ j', f a b j * f a b j' * (gramM F c j * gramM F c j') := fun a b c ↦ by
      rw [sq, Finset.sum_mul_sum]
      exact Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun j' _ ↦ by ring
    simp only [Fintype.sum_prod_type, hsq_exp, Finset.mul_sum]
    have hfac := sum_mul_sum_factor (α := ι × ι) (β := ι) (γ := ι × ι)
      (fun p q ↦ 6 * (f p.1 p.2 q.1 * f p.1 p.2 q.2))
      (fun c q ↦ gramM F c q.1 * gramM F c q.2)
    simp only [Fintype.sum_prod_type] at hfac
    trans ∑ a, ∑ b, ∑ c, ∑ j, ∑ j',
        (6 * (f a b j * f a b j')) * (gramM F c j * gramM F c j')
    · exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun j _ ↦
          Finset.sum_congr rfl fun j' _ ↦ by ring
    · rw [hfac, invT3M_eq_sum]
      refine Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun j' _ ↦ ?_
      have hg : (∑ a, ∑ b, 6 * (f a b j * f a b j')) = gramM F j j' := by
        dsimp only [f]; simp only [gramM, kerG, Finset.mul_sum]
      rw [hg, Finset.mul_sum]
      refine Finset.sum_congr rfl fun c _ ↦ ?_
      rw [gramM_symm F c j']; ring
  rw [h1] at hcs
  have hmul : (6 * ∑ i, gramM F i i) * ∑ p : ι × ι × ι, (∑ j, f p.1 p.2.1 j * gramM F p.2.2 j) ^ 2
      = (∑ i, gramM F i i) * (6 * ∑ p : ι × ι × ι, (∑ j, f p.1 p.2.1 j * gramM F p.2.2 j) ^ 2) :=
    by ring
  rw [hmul, h2] at hcs
  exact hcs

/-- Pure Cauchy–Schwarz proof of `(tr(M⁴))² ≤ m (tr(M³))²` via `tr(M⁴) = ⟨B Bᵀ, C Cᵀ⟩_HS`. -/
lemma invT4M_sq_le (F : MvPolynomial ι ℝ) :
    invT4M F ^ 2 ≤ invM F * invT3M F ^ 2 := by
  let f := cubicKernel F
  let A (p q : ι × ι) : ℝ := 6 * kerC f p.1 p.2 q.1 q.2
  let Cmat (p : ι × ι) (j : ι) : ℝ := √6 * ∑ i, f p.1 p.2 i * gramM F i j
  let CC (p q : ι × ι) : ℝ := ∑ j, Cmat p j * Cmat q j
  have hT4 : invT4M F = ∑ x : (ι × ι) × (ι × ι), A x.1 x.2 * CC x.1 x.2 := by
    have h6 : (√6 : ℝ) * √6 = 6 := Real.mul_self_sqrt (by norm_num)
    have hfac := sum_mul_sum_factor (α := ι × ι) (β := ι × ι) (γ := ι × ι)
      (fun p z ↦ 6 * f p.1 p.2 z.1 * (∑ i, f p.1 p.2 i * gramM F i z.2))
      (fun q z ↦ f q.1 q.2 z.1 * (6 * ∑ i', f q.1 q.2 i' * gramM F i' z.2))
    trans ∑ p : ι × ι, ∑ q : ι × ι, ∑ z : ι × ι,
        (6 * f p.1 p.2 z.1 * (∑ i, f p.1 p.2 i * gramM F i z.2))
          * (f q.1 q.2 z.1 * (6 * ∑ i', f q.1 q.2 i' * gramM F i' z.2))
    · rw [hfac]
      simp only [Fintype.sum_prod_type]
      unfold invT4M
      refine Finset.sum_congr rfl fun e _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
      have hside1 : (∑ a1, ∑ a2, 6 * f a1 a2 e * ∑ i, f a1 a2 i * gramM F i j)
          = ∑ i, gramM F e i * gramM F i j := by
        have hf1 := sum_mul_sum_factor (α := ι × ι) (β := Fin 1) (γ := ι)
          (fun p i ↦ 6 * (f p.1 p.2 e * f p.1 p.2 i)) (fun _ i ↦ gramM F i j)
        simp only [Fintype.sum_prod_type, Fin.sum_univ_one] at hf1
        trans ∑ a1, ∑ a2, ∑ i, 6 * (f a1 a2 e * f a1 a2 i) * gramM F i j
        · refine Finset.sum_congr rfl fun a1 _ ↦ Finset.sum_congr rfl fun a2 _ ↦ ?_
          rw [Finset.mul_sum]
          exact Finset.sum_congr rfl fun i _ ↦ by ring
        · rw [hf1]
          refine Finset.sum_congr rfl fun i _ ↦ ?_
          dsimp only [f]; simp only [gramM, kerG, Finset.mul_sum]
      have hside2 : (∑ b1, ∑ b2, f b1 b2 e * (6 * ∑ i', f b1 b2 i' * gramM F i' j))
          = ∑ i', gramM F e i' * gramM F i' j := by
        have hf2 := sum_mul_sum_factor (α := ι × ι) (β := Fin 1) (γ := ι)
          (fun p i' ↦ 6 * (f p.1 p.2 e * f p.1 p.2 i')) (fun _ i' ↦ gramM F i' j)
        simp only [Fintype.sum_prod_type, Fin.sum_univ_one] at hf2
        trans ∑ b1, ∑ b2, ∑ i', 6 * (f b1 b2 e * f b1 b2 i') * gramM F i' j
        · refine Finset.sum_congr rfl fun b1 _ ↦ Finset.sum_congr rfl fun b2 _ ↦ ?_
          rw [Finset.mul_sum, Finset.mul_sum]
          exact Finset.sum_congr rfl fun i' _ ↦ by ring
        · rw [hf2]
          refine Finset.sum_congr rfl fun i' _ ↦ ?_
          dsimp only [f]; simp only [gramM, kerG, Finset.mul_sum]
      rw [hside1, hside2, sq]
    · simp only [Fintype.sum_prod_type]
      refine Finset.sum_congr rfl fun a1 _ ↦ Finset.sum_congr rfl fun a2 _ ↦
        Finset.sum_congr rfl fun b1 _ ↦ Finset.sum_congr rfl fun b2 _ ↦ ?_
      dsimp only [A, CC, Cmat, kerC]
      conv_rhs =>
        rw [Finset.mul_sum]
        arg 2; ext j; rw [Finset.mul_sum, Finset.sum_mul]
      conv_rhs => rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun e _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
      set u1 := ∑ i, f a1 a2 i * gramM F i j
      set u2 := ∑ i', f b1 b2 i' * gramM F i' j
      calc 6 * f a1 a2 e * u1 * (f b1 b2 e * (6 * u2))
          = 6 * (f a1 a2 e * f b1 b2 e) * ((√6 : ℝ) * √6) * u1 * u2 := by rw [h6]; ring
        _ = 6 * (f a1 a2 e * f b1 b2 e) * (√6 * u1 * (√6 * u2)) := by ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ((ι × ι) × (ι × ι)))
    (fun x ↦ A x.1 x.2) (fun x ↦ CC x.1 x.2)
  rw [← hT4] at hcs
  have hA2 : (∑ x : (ι × ι) × (ι × ι), A x.1 x.2 ^ 2) = invM F := by
    simp only [Fintype.sum_prod_type, A, invM, tenS_eq_sum_kerC_sq, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
      Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  have hCnorm : (∑ p : ι × ι, ∑ j, Cmat p j ^ 2) = invT3M F := by
    have hfac := sum_mul_sum_factor (α := ι × ι) (β := Fin 1) (γ := ι × ι × ι)
      (fun p q ↦ 6 * (f p.1 p.2 q.1 * f p.1 p.2 q.2.1))
      (fun _ q ↦ gramM F q.1 q.2.2 * gramM F q.2.1 q.2.2)
    simp only [Fintype.sum_prod_type, Fin.sum_univ_one] at hfac
    have hsq_exp : ∀ a b j, (∑ i, f a b i * gramM F i j) ^ 2
        = ∑ i, ∑ i', f a b i * f a b i' * (gramM F i j * gramM F i' j) := fun a b j ↦ by
      rw [sq, Finset.sum_mul_sum]
      exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun i' _ ↦ by ring
    simp only [Fintype.sum_prod_type, Cmat, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 6),
      hsq_exp]
    simp only [Finset.mul_sum]
    trans ∑ a, ∑ b, ∑ i, ∑ i', ∑ j,
        6 * (f a b i * f a b i') * (gramM F i j * gramM F i' j)
    · refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun i' _ ↦ Finset.sum_congr rfl fun j _ ↦ by ring
    · rw [hfac, invT3M_eq_sum]
      refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun i' _ ↦ ?_
      have hg : (∑ a, ∑ b, 6 * (f a b i * f a b i')) = gramM F i i' := by
        dsimp only [f]; simp only [gramM, kerG, Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [hg, gramM_symm F j i]; ring
  have hCC2 : (∑ x : (ι × ι) × (ι × ι), CC x.1 x.2 ^ 2) ≤ invT3M F ^ 2 := by
    rw [← hCnorm, sq, Finset.sum_mul_sum]
    simp only [Fintype.sum_prod_type]
    refine Finset.sum_le_sum fun a1 _ ↦ Finset.sum_le_sum fun a2 _ ↦
      Finset.sum_le_sum fun b1 _ ↦ Finset.sum_le_sum fun b2 _ ↦ ?_
    exact Finset.sum_mul_sq_le_sq_mul_sq _ (fun j ↦ Cmat (a1, a2) j) (fun j ↦ Cmat (b1, b2) j)
  rw [hA2] at hcs
  exact hcs.trans (mul_le_mul_of_nonneg_left hCC2 (invM_nonneg F))

section sixth_and_nu

variable [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
  {F : MvPolynomial ι ℝ}
include hE

/-- Signed sixth-cumulant bound retaining `-4320 tr(M³)`. -/
theorem _root_.Grothe.LowerAnalytic.Chaos3.wick6_signed_le (hF : Chaos3 F) :
    E (F ^ 6) - 15 * E (F ^ 4) * E (F ^ 2) + 30 * E (F ^ 2) ^ 3
      ≤ 216 * (135 / 2 * invU F * √(invU F) + 45 * invU F * √(invM F)
          + 150 * invM F * √(invU F)) - 4320 * invT3M F := by
  let f := cubicKernel F
  have hf : ∀ a b c, f a b c = f b a c := cubicKernel_symm12 F
  have hw6 := hF.wick6 hE
  have hT := JointSixth.tenT3_le f hf
  have hQ := JointSixth.tenQ_le f
  have hV := JointSixth.tenV_le f
  have hU := JointSixth.tenU2_le f hf
  have hD := tenDU_le f
  have hs := tenS_nonneg f
  have hh := tenH_nonneg f
  have hDsq : (√(tenV f) * √(tenU2 f)) ^ 2 ≤ (tenS f * √(tenH f)) ^ 2 := by
    have hm := mul_le_mul hV hU (tenU2_nonneg f) (by positivity)
    rw [mul_pow, mul_pow, Real.sq_sqrt (tenV_nonneg f), Real.sq_sqrt (tenU2_nonneg f),
      Real.sq_sqrt hh]
    refine hm.trans_eq ?_
    rw [mul_mul_mul_comm, Real.mul_self_sqrt hs]; ring
  have hD' : tenDU f ≤ tenS f * √(tenH f) := by
    have hp : 0 ≤ tenS f * √(tenH f) := by positivity
    nlinarith [sq_nonneg (√(tenV f) * √(tenU2 f) - tenS f * √(tenH f)),
      Real.sqrt_nonneg (tenV f), Real.sqrt_nonneg (tenU2 f)]
  have hsum : 135 / 2 * tenT3 f + 135 / 2 * tenQ f + 165 / 2 * tenDU f + 45 * tenU2 f
      ≤ 135 / 2 * (tenH f * √(tenH f)) + 150 * (tenS f * √(tenH f))
        + 45 * (tenH f * √(tenS f)) := by linarith
  have hsqM : √(invM F) = 6 * √(tenS f) := by
    unfold invM; rw [Real.sqrt_mul (by norm_num), show (36 : ℝ) = 6 ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  have hsqU : √(invU F) = 6 * √(tenH f) := by
    unfold invU; rw [Real.sqrt_mul (by norm_num), show (36 : ℝ) = 6 ^ 2 by norm_num,
      Real.sqrt_sq (by norm_num)]
  rw [hsqM, hsqU]; unfold invM invU invT3M
  linarith

/-- Unconditional sixth-cumulant upper bound `κ₆(F) ≤ 67 κ₄(F)^{3/2}` for real third chaos. -/
theorem _root_.Grothe.LowerAnalytic.Chaos3.wick6_le_67 (hF : Chaos3 F) :
    E (F ^ 6) - 15 * E (F ^ 4) * E (F ^ 2) + 30 * E (F ^ 2) ^ 3
      ≤ 67 * (E (F ^ 4) - 3 * E (F ^ 2) ^ 2) * √(E (F ^ 4) - 3 * E (F ^ 2) ^ 2) := by
  have hsig := hF.wick6_signed_le hE
  have hw4 := hF.wick4_inv hE
  have hm0 := invM_nonneg F
  have hu0 := invU_nonneg F
  have ht3 := invT3M_nonneg F
  set a := √(invM F)
  set b := √(invU F)
  have ha0 : 0 ≤ a := Real.sqrt_nonneg _
  have hb0 : 0 ≤ b := Real.sqrt_nonneg _
  have ha2 : a ^ 2 = invM F := Real.sq_sqrt hm0
  have hb2 : b ^ 2 = invU F := Real.sq_sqrt hu0
  have hs0 : 0 ≤ 36 * a ^ 2 + 54 * b ^ 2 := by positivity
  have hlhs : 216 * (135 / 2 * invU F * b + 45 * invU F * a + 150 * invM F * b)
        - 4320 * invT3M F
      ≤ 108 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b) := by
    rw [← ha2, ← hb2]; linarith
  have hpoly : 0 ≤ 4489 * (2 * a ^ 2 + 3 * b ^ 2) ^ 3
      - 2 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b) ^ 2 := by
    have hid : 4489 * (2 * a ^ 2 + 3 * b ^ 2) ^ 3
          - 2 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b) ^ 2
        = 84749 * (b ^ 3 - 24300 / 84749 * a * b ^ 2 - 50621 / 50000 * a ^ 2 * b
              + 1273 / 3125 * a ^ 3) ^ 2
          + 84749 * (-(164319 / 100000) * a * b ^ 2 + 40617 / 50000 * a ^ 2 * b
              + 5077 / 10000 * a ^ 3) ^ 2
          + 4 * b ^ 6
          + 11128194577593239 / 847490000000000 * a ^ 2 * b ^ 4
          + 1306404427 / 2500000000 * a ^ 3 * b ^ 3
          + 7329103883 / 625000000 * a ^ 4 * b ^ 2
          + 1187926733 / 2500000000 * a ^ 4 * (b - a) ^ 2
          + 4062287083 / 1250000000 * a ^ 6 := by ring
    rw [hid]; positivity
  have hsq : (108 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b)) ^ 2
      ≤ (67 * (36 * a ^ 2 + 54 * b ^ 2) * √(36 * a ^ 2 + 54 * b ^ 2)) ^ 2 := by
    rw [mul_pow, mul_pow, Real.sq_sqrt hs0]
    have hscale : (67 : ℝ) ^ 2 * (36 * a ^ 2 + 54 * b ^ 2) ^ 2 * (36 * a ^ 2 + 54 * b ^ 2)
          - (108 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b)) ^ 2
        = 5832 * (4489 * (2 * a ^ 2 + 3 * b ^ 2) ^ 3
            - 2 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b) ^ 2) := by ring
    linarith
  have hrhs_nn : 0 ≤ 67 * (36 * a ^ 2 + 54 * b ^ 2) * √(36 * a ^ 2 + 54 * b ^ 2) := by positivity
  have hle : 108 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b)
      ≤ 67 * (36 * a ^ 2 + 54 * b ^ 2) * √(36 * a ^ 2 + 54 * b ^ 2) := by
    nlinarith [sq_nonneg (67 * (36 * a ^ 2 + 54 * b ^ 2) * √(36 * a ^ 2 + 54 * b ^ 2)
      - 108 * (135 * b ^ 3 + 90 * a * b ^ 2 + 300 * a ^ 2 * b))]
  rw [hw4, ← ha2, ← hb2]
  linarith

/-- Exact Gaussian bound `E[ν²] ≤ 9 tr(M³) + 6 m √m`. -/
theorem _root_.Grothe.LowerAnalytic.Chaos3.gE_nuP_sq_le (hF : Chaos3 F) :
    E (nuP F ^ 2) ≤ 9 * invT3M F + 6 * invM F * √(invM F) := by
  obtain ⟨h12, _, h23⟩ := cubicKernel_symm_all F
  have hcyc : ∀ k a b, cubicKernel F k a b = cubicKernel F a b k := fun k a b ↦ by
    rw [h12 k a b, h23 a k b]
  have hnu : nuP F = ∑ i, ∑ j, C (gramM F i j) * (X j * pderiv i F) := by
    unfold nuP gam
    simp only [hF.pderiv_etaP]
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    have hc : (C (1 / 2) : MvPolynomial ι ℝ) * 2 = 1 := by
      rw [← map_ofNat C 2, ← C_mul]; norm_num
    calc (C (1 / 2) : MvPolynomial ι ℝ) * (pderiv i F * (2 * ∑ j, C (gramM F i j) * X j))
        = ((C (1 / 2) : MvPolynomial ι ℝ) * 2) * (pderiv i F * ∑ j, C (gramM F i j) * X j) := by
            ring
      _ = ∑ j, C (gramM F i j) * (X j * pderiv i F) := by
          rw [hc, one_mul, Finset.mul_sum]
          exact Finset.sum_congr rfl fun j _ ↦ by ring
  have hcell : ∀ i j k l, E (X j * pderiv i F * (X l * pderiv k F))
      = (if l = j then 3 * gramM F i k else 0)
        + 36 * kerC (cubicKernel F) j i l k + 36 * kerC (cubicKernel F) l i j k := by
    intro i j k l
    rw [show X j * pderiv i F * (X l * pderiv k F) = X j * (pderiv i F * X l * pderiv k F) by ring,
      hE.ibp, pderiv_mul, pderiv_mul, pderiv_X_ite]
    have hsub1 : E ((pderiv j (pderiv i F) * X l
          + pderiv i F * C (if l = j then 1 else 0)) * pderiv k F
          + pderiv i F * X l * pderiv j (pderiv k F))
        = (if l = j then E (pderiv i F * pderiv k F) else 0)
          + E (X l * (pderiv j (pderiv i F) * pderiv k F))
          + E (X l * (pderiv i F * pderiv j (pderiv k F))) := by
      rw [show (pderiv j (pderiv i F) * X l + pderiv i F * C (if l = j then 1 else 0)) * pderiv k F
            + pderiv i F * X l * pderiv j (pderiv k F)
          = C (if l = j then 1 else 0) * (pderiv i F * pderiv k F)
            + X l * (pderiv j (pderiv i F) * pderiv k F)
            + X l * (pderiv i F * pderiv j (pderiv k F)) by ring,
        map_add, map_add, C_mul_apply]
      split_ifs <;> ring
    rw [hsub1, hF.gE_pderiv_F_mul hE i k, hE.ibp l, hE.ibp l, pderiv_mul, pderiv_mul,
      hF.pderiv3_eq l j i, hF.pderiv3_eq l j k, map_add, map_add, C_mul_apply,
      mul_comm (pderiv i F) (C _), C_mul_apply]
    have hm1 : E (pderiv k F) = 0 := by
      have h := gE_ouL hE (pderiv k F)
      rw [hF.ouL_pderiv, map_neg, ofNat_mul_apply] at h; linarith
    have hm2 : E (pderiv i F) = 0 := by
      have h := gE_ouL hE (pderiv i F)
      rw [hF.ouL_pderiv, map_neg, ofNat_mul_apply] at h; linarith
    have hp_pair : ∀ a b c d, E (pderiv a (pderiv b F) * pderiv c (pderiv d F))
        = 36 * kerC (cubicKernel F) a b c d := fun a b c d ↦ by
      have hu : ∀ p q r, pderiv r (pderiv p (pderiv q F)) = C (6 * cubicKernel F r p q) :=
        fun p q r ↦ by rw [hF.pderiv3_eq]; congr 1; unfold cubicKernel; ring
      rw [gE_pair_chaos1 hE (hF.ouL_pderiv2 c d) (hu a b) (hu c d)]
      unfold kerC; rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun r _ ↦ ?_
      rw [hcyc r a b, hcyc r c d]; ring
    rw [hm1, hm2, hp_pair j i l k, hp_pair l i j k]
    split_ifs <;> ring
  let A3 (i k e : ι) : ℝ := √6 * ∑ l, cubicKernel F l i e * gramM F k l
  have hexp : E (nuP F ^ 2)
      = 3 * invT3M F
        + 6 * (∑ x : ι × ι × ι × ι, (6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2)
            * (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1))
        + 6 * (∑ y : ι × ι × ι, A3 y.1 y.2.1 y.2.2 * A3 y.2.1 y.1 y.2.2) := by
    rw [sq, hnu]
    have hprod : (∑ i, ∑ j, C (gramM F i j) * (X j * pderiv i F))
          * (∑ k, ∑ l, C (gramM F k l) * (X l * pderiv k F))
        = ∑ i, ∑ j, ∑ k, ∑ l, C (gramM F i j * gramM F k l)
            * (X j * pderiv i F * (X l * pderiv k F)) := by
      rw [Finset.sum_mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      have hsubp : ∀ k, (∑ j, C (gramM F i j) * (X j * pderiv i F))
            * (∑ l, C (gramM F k l) * (X l * pderiv k F))
          = ∑ j, ∑ l, C (gramM F i j * gramM F k l)
              * (X j * pderiv i F * (X l * pderiv k F)) := fun k ↦ by
        rw [Finset.sum_mul_sum]
        refine Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun l _ ↦ ?_
        rw [C_mul]; ring
      simp only [hsubp]
      exact Finset.sum_comm
    rw [hprod]
    simp only [map_sum, C_mul_apply, hcell, mul_add, Finset.sum_add_distrib]
    have ht1 : (∑ i, ∑ j, ∑ k, ∑ l,
          gramM F i j * gramM F k l * if l = j then 3 * gramM F i k else 0)
        = 3 * invT3M F := by
      rw [invT3M_eq_sum, Finset.mul_sum]
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [Finset.sum_eq_single j]
      · simp [gramM_symm F k j, gramM_symm F i k]; ring
      · intro l _ hlj; simp [hlj]
      · simp
    have ht2 : (∑ i, ∑ j, ∑ k, ∑ l,
          gramM F i j * gramM F k l * (36 * kerC (cubicKernel F) j i l k))
        = 6 * ∑ x : ι × ι × ι × ι, (6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2)
            * (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1) := by
      simp only [Fintype.sum_prod_type, Finset.mul_sum]
      conv_lhs => rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring
    have ht3 : (∑ i, ∑ j, ∑ k, ∑ l,
          gramM F i j * gramM F k l * (36 * kerC (cubicKernel F) l i j k))
        = 6 * ∑ y : ι × ι × ι, A3 y.1 y.2.1 y.2.2 * A3 y.2.1 y.1 y.2.2 := by
      have h6 : (√6 : ℝ) * √6 = 6 := Real.mul_self_sqrt (by norm_num)
      have hfac := sum_mul_sum_factor (α := ι) (β := ι) (γ := ι × ι × ι)
        (fun l z ↦ 6 * (cubicKernel F l z.1 z.2.2 * gramM F z.2.1 l))
        (fun j z ↦ 6 * (cubicKernel F j z.2.1 z.2.2 * gramM F z.1 j))
      trans ∑ l, ∑ j, ∑ z : ι × ι × ι,
          6 * (cubicKernel F l z.1 z.2.2 * gramM F z.2.1 l)
            * (6 * (cubicKernel F j z.2.1 z.2.2 * gramM F z.1 j))
      · simp only [Fintype.sum_prod_type, kerC, Finset.mul_sum]
        conv_lhs =>
          arg 2; ext i; arg 2; ext j; rw [Finset.sum_comm]
        conv_lhs =>
          arg 2; ext i; rw [Finset.sum_comm]
        conv_lhs => rw [Finset.sum_comm]
        conv_lhs =>
          arg 2; ext l; rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun j _ ↦ ?_
        exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun k _ ↦
          Finset.sum_congr rfl fun e _ ↦ by ring
      · rw [hfac]
        simp only [Fintype.sum_prod_type, A3]
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun i _ ↦ ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun k _ ↦ ?_
        rw [Finset.mul_sum]
        refine Finset.sum_congr rfl fun e _ ↦ ?_
        set sL := ∑ l, cubicKernel F l i e * gramM F k l
        set sJ := ∑ j, cubicKernel F j k e * gramM F i j
        have hsL : (∑ l, 6 * (cubicKernel F l i e * gramM F k l)) = 6 * sL :=
          (Finset.mul_sum _ _ _).symm
        have hsJ : (∑ j, 6 * (cubicKernel F j k e * gramM F i j)) = 6 * sJ :=
          (Finset.mul_sum _ _ _).symm
        rw [hsL, hsJ]
        calc 6 * sL * (6 * sJ) = 6 * ((√6 : ℝ) * √6) * sL * sJ := by rw [h6]; ring
          _ = 6 * (√6 * sL * (√6 * sJ)) := by ring
    rw [ht1, ht2, ht3]
  have hb2 : ∑ x : ι × ι × ι × ι, (6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2)
        * (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1)
      ≤ invM F * √(invM F) := by
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι × ι × ι))
      (fun x ↦ 6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2)
      (fun x ↦ gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1)
    have hs1 : (∑ x : ι × ι × ι × ι,
          (6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2) ^ 2) = invM F := by
      simp only [Fintype.sum_prod_type, invM, tenS_eq_sum_kerC_sq, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
    have hs2 : (∑ x : ι × ι × ι × ι,
          (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1) ^ 2) = invM F ^ 2 := by
      have hpair : (∑ p : ι × ι, gramM F p.2 p.1 ^ 2) = invM F := by
        simp only [Fintype.sum_prod_type]
        rw [Finset.sum_comm, invM_eq_sum_sq]
      calc (∑ x : ι × ι × ι × ι, (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1) ^ 2)
          = (∑ p : ι × ι, gramM F p.2 p.1 ^ 2) * (∑ q : ι × ι, gramM F q.2 q.1 ^ 2) := by
            rw [Finset.sum_mul_sum]
            simp only [Fintype.sum_prod_type, mul_pow]
        _ = invM F ^ 2 := by rw [hpair, sq]
    rw [hs1, hs2] at hcs
    have hm0 := invM_nonneg F
    have hrhs : invM F * invM F ^ 2 = (invM F * √(invM F)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hm0]; ring
    rw [hrhs] at hcs
    have hp : 0 ≤ invM F * √(invM F) := by positivity
    nlinarith [sq_nonneg (invM F * √(invM F)
      - ∑ x : ι × ι × ι × ι, (6 * kerC (cubicKernel F) x.1 x.2.1 x.2.2.1 x.2.2.2)
          * (gramM F x.2.1 x.1 * gramM F x.2.2.2 x.2.2.1))]
  have hb3 : ∑ y : ι × ι × ι, A3 y.1 y.2.1 y.2.2 * A3 y.2.1 y.1 y.2.2 ≤ invT3M F := by
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι × ι))
      (fun y ↦ A3 y.1 y.2.1 y.2.2) (fun y ↦ A3 y.2.1 y.1 y.2.2)
    have hAnorm : (∑ y : ι × ι × ι, A3 y.1 y.2.1 y.2.2 ^ 2) = invT3M F := by
      have hfac := sum_mul_sum_factor (α := ι × ι) (β := Fin 1) (γ := ι × ι × ι)
        (fun p q ↦ 6 * (cubicKernel F q.1 p.1 p.2 * cubicKernel F q.2.1 p.1 p.2))
        (fun _ q ↦ gramM F q.2.2 q.1 * gramM F q.2.2 q.2.1)
      simp only [Fintype.sum_prod_type, Fin.sum_univ_one] at hfac
      have hsq_exp : ∀ i k e, (∑ l, cubicKernel F l i e * gramM F k l) ^ 2
          = ∑ l, ∑ l', cubicKernel F l i e * cubicKernel F l' i e
              * (gramM F k l * gramM F k l') := fun i k e ↦ by
        rw [sq, Finset.sum_mul_sum]
        exact Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun l' _ ↦ by ring
      simp only [Fintype.sum_prod_type, A3, mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 6),
        hsq_exp]
      simp only [Finset.mul_sum]
      trans ∑ i, ∑ e, ∑ l, ∑ l', ∑ k,
          6 * (cubicKernel F l i e * cubicKernel F l' i e) * (gramM F k l * gramM F k l')
      · refine Finset.sum_congr rfl fun i _ ↦ ?_
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun e _ ↦ ?_
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun l _ ↦ ?_
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun l' _ ↦ Finset.sum_congr rfl fun k _ ↦ by ring
      · rw [hfac, invT3M_eq_sum]
        refine Finset.sum_congr rfl fun l _ ↦ Finset.sum_congr rfl fun l' _ ↦ ?_
        have hg : (∑ i, ∑ e, 6 * (cubicKernel F l i e * cubicKernel F l' i e))
            = gramM F l l' := by
          simp only [gramM, kerG, Finset.mul_sum]
          exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun e _ ↦ by
            rw [hcyc l i e, hcyc l' i e]
        refine Finset.sum_congr rfl fun k _ ↦ ?_
        rw [hg, gramM_symm F k l']; ring
    have hBnorm : (∑ y : ι × ι × ι, A3 y.2.1 y.1 y.2.2 ^ 2) = invT3M F := by
      rw [← hAnorm]
      simp only [Fintype.sum_prod_type]
      exact Finset.sum_comm
    rw [hAnorm, hBnorm] at hcs
    have h0 := invT3M_nonneg F
    nlinarith [sq_nonneg (invT3M F - ∑ y : ι × ι × ι, A3 y.1 y.2.1 y.2.2 * A3 y.2.1 y.1 y.2.2)]
  linarith

end sixth_and_nu

/-! ### Section 5: Pointwise gradient, operator-norm, and `3 × 3` Gram cones -/

lemma eval_tauP_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) : 0 ≤ eval x (tauP F) := by
  unfold tauP gam
  simp only [map_mul, eval_C, map_sum]
  exact mul_nonneg (by norm_num) (Finset.sum_nonneg fun i _ ↦ mul_self_nonneg _)

lemma eval_etaP_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) : 0 ≤ eval x (etaP F) := by
  unfold etaP gam2 gam
  simp only [map_mul, eval_C, map_sum]
  exact mul_nonneg (by norm_num)
    (Finset.sum_nonneg fun j _ ↦ Finset.sum_nonneg fun i _ ↦ mul_self_nonneg _)

lemma eval_wTauP_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) : 0 ≤ eval x (wTauP F) := by
  unfold wTauP gam
  simp only [map_sum, map_mul]
  exact Finset.sum_nonneg fun i _ ↦ mul_self_nonneg _

lemma eval_wEtaP_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ) : 0 ≤ eval x (wEtaP F) := by
  unfold wEtaP gam
  simp only [map_sum, map_mul]
  exact Finset.sum_nonneg fun i _ ↦ mul_self_nonneg _

/-- Pointwise Hessian-gradient Cauchy–Schwarz bound `σ(x)² ≤ 6 τ(x)² η(x)`. -/
lemma eval_sigP_sq_le (F : MvPolynomial ι ℝ) (x : ι → ℝ) :
    eval x (sigP F) ^ 2 ≤ 6 * eval x (tauP F) ^ 2 * eval x (etaP F) := by
  have hsig : 3 * eval x (sigP F) = ∑ p : ι × ι,
      eval x (pderiv p.1 (pderiv p.2 F)) * (eval x (pderiv p.1 F) * eval x (pderiv p.2 F)) := by
    have hp : ∀ i, pderiv i (tauP F)
        = C (2 / 3) * ∑ j, pderiv i (pderiv j F) * pderiv j F := fun i ↦ by
      unfold tauP gam
      rw [pderiv_C_mul, map_sum]
      have h1 : ∑ j, pderiv i (pderiv j F * pderiv j F)
          = 2 * ∑ j, pderiv i (pderiv j F) * pderiv j F := by
        rw [Finset.mul_sum]
        exact Finset.sum_congr rfl fun j _ ↦ by rw [pderiv_mul]; ring
      rw [h1]
      have hc : (C (1 / 3) : MvPolynomial ι ℝ) * 2 = C (2 / 3) := by
        rw [← map_ofNat C 2, ← C_mul]; norm_num
      linear_combination hc * ∑ j, pderiv i (pderiv j F) * pderiv j F
    unfold sigP gam
    simp only [Fintype.sum_prod_type, hp, map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ by ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset (ι × ι))
    (fun p ↦ eval x (pderiv p.1 (pderiv p.2 F)))
    (fun p ↦ eval x (pderiv p.1 F) * eval x (pderiv p.2 F))
  rw [← hsig] at hcs
  have heta : (∑ p : ι × ι, eval x (pderiv p.1 (pderiv p.2 F)) ^ 2) = 6 * eval x (etaP F) := by
    simp only [Fintype.sum_prod_type, etaP, gam2, gam, map_mul, eval_C, map_sum, Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun i _ ↦ by ring
  have htau : (∑ p : ι × ι, (eval x (pderiv p.1 F) * eval x (pderiv p.2 F)) ^ 2)
      = 9 * eval x (tauP F) ^ 2 := by
    simp only [Fintype.sum_prod_type, mul_pow]
    rw [show 9 * eval x (tauP F) ^ 2 = (3 * eval x (tauP F)) ^ 2 by ring, sq,
      show 3 * eval x (tauP F) = ∑ i, eval x (pderiv i F) ^ 2 by
        simp only [tauP, gam, map_mul, eval_C, map_sum, Finset.mul_sum]
        exact Finset.sum_congr rfl fun i _ ↦ by ring,
      Finset.sum_mul_sum]
  rw [heta, htau] at hcs
  linarith

section pointwise_chaos3

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

/-- Pointwise operator-norm bound `w_η(x) ≤ 4 √m η(x)`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.eval_wEtaP_le (hF : Chaos3 F) (x : ι → ℝ) :
    eval x (wEtaP F) ≤ 4 * √(invM F) * eval x (etaP F) := by
  obtain ⟨h12, _, h23⟩ := cubicKernel_symm_all F
  have hcyc : ∀ k a b, cubicKernel F k a b = cubicKernel F a b k := fun k a b ↦ by
    rw [h12 k a b, h23 a k b]
  let f := cubicKernel F
  let y (p : ι × ι) : ℝ := (1 / √6) * eval x (pderiv p.1 (pderiv p.2 F))
  have hy2 : (∑ p : ι × ι, y p ^ 2) = eval x (etaP F) := by
    simp only [Fintype.sum_prod_type, y, mul_pow, one_div, inv_pow,
      Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 6), etaP, gam2, gam, map_mul, eval_C, map_sum,
      Finset.mul_sum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun j _ ↦ Finset.sum_congr rfl fun i _ ↦ by ring
  have hd_eta : ∀ i, eval x (pderiv i (etaP F))
      = 2 * ∑ p : ι × ι, (√6 * f p.1 p.2 i) * y p := fun i ↦ by
    rw [hF.pderiv_etaP i]
    simp only [Fintype.sum_prod_type, y, f, hF.pderiv2_eq_sum, map_mul, map_ofNat, map_sum,
      eval_C, eval_X]
    congr 1
    have h6 : (√6 : ℝ) * (1 / √6) = 1 :=
      mul_one_div_cancel (Real.sqrt_ne_zero'.2 (by norm_num))
    calc ∑ j, gramM F i j * x j
        = ∑ j, (6 * ∑ a, ∑ b, cubicKernel F a b i * cubicKernel F a b j) * x j := rfl
      _ = ∑ a, ∑ b, √6 * cubicKernel F a b i
            * (1 / √6 * ∑ k, 6 * cubicKernel F k a b * x k) := by
          simp only [Finset.mul_sum, Finset.sum_mul]
          conv_lhs =>
            rw [Finset.sum_comm]
            arg 2; ext a; rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
            Finset.sum_congr rfl fun k _ ↦ ?_
          rw [hcyc k a b]
          calc 6 * (cubicKernel F a b i * cubicKernel F a b k) * x k
              = 6 * ((√6 : ℝ) * (1 / √6)) * cubicKernel F a b i * cubicKernel F a b k * x k := by
                  rw [h6]; ring
            _ = √6 * cubicKernel F a b i * (1 / √6 * (6 * cubicKernel F a b k * x k)) := by ring
  have hw : eval x (wEtaP F)
      = 4 * ∑ q : (ι × ι) × (ι × ι),
          (6 * kerC f q.1.1 q.1.2 q.2.1 q.2.2) * (y q.1 * y q.2) := by
    have h6 : (√6 : ℝ) * √6 = 6 := Real.mul_self_sqrt (by norm_num)
    have hfac := sum_mul_sum_factor (α := ι × ι) (β := ι × ι) (γ := ι)
      (fun p i ↦ 2 * ((√6 * f p.1 p.2 i) * y p))
      (fun p' i ↦ 2 * ((√6 * f p'.1 p'.2 i) * y p'))
    unfold wEtaP gam
    simp only [map_sum, map_mul, hd_eta]
    have hlhs : (∑ i, (2 * ∑ p : ι × ι, (√6 * f p.1 p.2 i) * y p)
          * (2 * ∑ p' : ι × ι, (√6 * f p'.1 p'.2 i) * y p'))
        = ∑ i, (∑ p : ι × ι, 2 * ((√6 * f p.1 p.2 i) * y p))
            * (∑ p' : ι × ι, 2 * ((√6 * f p'.1 p'.2 i) * y p')) := by
      refine Finset.sum_congr rfl fun i _ ↦ ?_
      rw [Finset.mul_sum, Finset.mul_sum]
    rw [hlhs, ← hfac, Fintype.sum_prod_type (f := fun q : (ι × ι) × (ι × ι) ↦ _), Finset.mul_sum]
    refine Finset.sum_congr rfl fun p _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun p' _ ↦ ?_
    unfold kerC
    simp only [Finset.sum_mul, Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    calc 2 * (√6 * f p.1 p.2 i * y p) * (2 * (√6 * f p'.1 p'.2 i * y p'))
        = 4 * ((√6 : ℝ) * √6) * (f p.1 p.2 i * f p'.1 p'.2 i) * (y p * y p') := by ring
      _ = 4 * (6 * (f p.1 p.2 i * f p'.1 p'.2 i) * (y p * y p')) := by rw [h6]; ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ((ι × ι) × (ι × ι)))
    (fun q ↦ 6 * kerC f q.1.1 q.1.2 q.2.1 q.2.2) (fun q ↦ y q.1 * y q.2)
  have hs1 : (∑ q : (ι × ι) × (ι × ι), (6 * kerC f q.1.1 q.1.2 q.2.1 q.2.2) ^ 2) = invM F := by
    simp only [Fintype.sum_prod_type, invM, f, tenS_eq_sum_kerC_sq, Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
      Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  have hs2 : (∑ q : (ι × ι) × (ι × ι), (y q.1 * y q.2) ^ 2) = eval x (etaP F) ^ 2 := by
    rw [← hy2, sq, Finset.sum_mul_sum]
    simp only [Fintype.sum_prod_type, mul_pow]
  rw [hs1, hs2] at hcs
  have hm0 := invM_nonneg F
  have he0 := eval_etaP_nonneg F x
  have hrhs : invM F * eval x (etaP F) ^ 2 = (√(invM F) * eval x (etaP F)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hm0]
  rw [hrhs] at hcs
  have hp : 0 ≤ √(invM F) * eval x (etaP F) := by positivity
  have hle : ∑ q : (ι × ι) × (ι × ι), (6 * kerC f q.1.1 q.1.2 q.2.1 q.2.2) * (y q.1 * y q.2)
      ≤ √(invM F) * eval x (etaP F) := by
    nlinarith [sq_nonneg (√(invM F) * eval x (etaP F)
      - ∑ q : (ι × ι) × (ι × ι), (6 * kerC f q.1.1 q.1.2 q.2.1 q.2.2) * (y q.1 * y q.2))]
  rw [hw]; linarith

/-- Pointwise operator-norm bound `ν(x)² ≤ 3 √m τ(x) η(x)`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.eval_nuP_sq_le (hF : Chaos3 F) (x : ι → ℝ) :
    eval x (nuP F) ^ 2 ≤ 3 * √(invM F) * eval x (tauP F) * eval x (etaP F) := by
  have h2nu : 2 * eval x (nuP F) = ∑ i, eval x (pderiv i F) * eval x (pderiv i (etaP F)) := by
    unfold nuP gam
    simp only [map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
    (fun i ↦ eval x (pderiv i F)) (fun i ↦ eval x (pderiv i (etaP F)))
  rw [← h2nu] at hcs
  have htau : (∑ i, eval x (pderiv i F) ^ 2) = 3 * eval x (tauP F) := by
    unfold tauP gam
    simp only [map_mul, eval_C, map_sum, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ ↦ by ring
  have hweta : (∑ i, eval x (pderiv i (etaP F)) ^ 2) = eval x (wEtaP F) := by
    unfold wEtaP gam
    simp only [map_sum, map_mul]
    exact Finset.sum_congr rfl fun i _ ↦ sq _
  rw [htau, hweta] at hcs
  have hwe := hF.eval_wEtaP_le x
  have ht0 := eval_tauP_nonneg F x
  nlinarith [mul_le_mul_of_nonneg_left hwe (by positivity : 0 ≤ 3 * eval x (tauP F))]

end pointwise_chaos3

/-- Pointwise `3 × 3` `(DF, Dτ, Dη)` Gram cone inequality, valid for any sign `ε` with `ε² ≤ 1`
(including `ε = 0` at `F(x) = 0`). -/
lemma eval_gram3_nonneg (F : MvPolynomial ι ℝ) (x : ι → ℝ)
    {ε μ00 μ01 μ11t lA lnu T3 : ℝ} (hε : ε ^ 2 ≤ 1)
    (hμ00 : 0 < μ00) (hDw : 0 < μ00 * μ11t - μ01 ^ 2)
    (hDg : 0 ≤ (μ00 * μ11t - μ01 ^ 2) * T3
      - 3 / 16 * (μ11t * lA ^ 2 - 2 * μ01 * lA * lnu + μ00 * lnu ^ 2)) :
    0 ≤ μ00 * eval x (wTauP F) + 2 * μ01 * eval x (wTauEtaP F) + μ11t * eval x (wEtaP F)
      + lA * (ε * eval x (sigP F)) + lnu * (ε * eval x (nuP F)) + T3 * eval x (tauP F) := by
  have hqf_nn : 0 ≤ μ11t * lA ^ 2 - 2 * μ01 * lA * lnu + μ00 * lnu ^ 2 := by
    have hid : μ00 * (μ11t * lA ^ 2 - 2 * μ01 * lA * lnu + μ00 * lnu ^ 2)
        = (μ00 * μ11t - μ01 ^ 2) * lA ^ 2 + (μ00 * lnu - μ01 * lA) ^ 2 := by ring
    nlinarith [sq_nonneg lA, sq_nonneg (μ00 * lnu - μ01 * lA)]
  have hT3_nn : 0 ≤ T3 := by
    have : 0 ≤ (μ00 * μ11t - μ01 ^ 2) * T3 := by linarith
    exact nonneg_of_mul_nonneg_right this hDw
  have hsum_le : ∑ i, (μ00 * eval x (pderiv i (tauP F)) ^ 2
        + 2 * μ01 * (eval x (pderiv i (tauP F)) * eval x (pderiv i (etaP F)))
        + μ11t * eval x (pderiv i (etaP F)) ^ 2
        + lA / 2 * ((ε * eval x (pderiv i F)) * eval x (pderiv i (tauP F)))
        + lnu / 2 * ((ε * eval x (pderiv i F)) * eval x (pderiv i (etaP F)))
        + T3 / 3 * (ε * eval x (pderiv i F)) ^ 2)
      ≤ μ00 * eval x (wTauP F) + 2 * μ01 * eval x (wTauEtaP F) + μ11t * eval x (wEtaP F)
        + lA * (ε * eval x (sigP F)) + lnu * (ε * eval x (nuP F)) + T3 * eval x (tauP F) := by
    have hwT : eval x (wTauP F) = ∑ i, eval x (pderiv i (tauP F)) ^ 2 := by
      unfold wTauP gam; simp only [map_sum, map_mul, sq]
    have hwTE : eval x (wTauEtaP F)
        = ∑ i, eval x (pderiv i (tauP F)) * eval x (pderiv i (etaP F)) := by
      unfold wTauEtaP gam; simp only [map_sum, map_mul]
    have hwE : eval x (wEtaP F) = ∑ i, eval x (pderiv i (etaP F)) ^ 2 := by
      unfold wEtaP gam; simp only [map_sum, map_mul, sq]
    have hsig : eval x (sigP F)
        = 1 / 2 * ∑ i, eval x (pderiv i F) * eval x (pderiv i (tauP F)) := by
      unfold sigP gam; simp only [map_mul, eval_C, map_sum]
    have hnu : eval x (nuP F) = 1 / 2 * ∑ i, eval x (pderiv i F) * eval x (pderiv i (etaP F)) := by
      unfold nuP gam; simp only [map_mul, eval_C, map_sum]
    have htau : eval x (tauP F) = 1 / 3 * ∑ i, eval x (pderiv i F) ^ 2 := by
      unfold tauP gam; simp only [map_mul, eval_C, map_sum, sq]
    have hsplit : ∑ i, (μ00 * eval x (pderiv i (tauP F)) ^ 2
          + 2 * μ01 * (eval x (pderiv i (tauP F)) * eval x (pderiv i (etaP F)))
          + μ11t * eval x (pderiv i (etaP F)) ^ 2
          + lA / 2 * ((ε * eval x (pderiv i F)) * eval x (pderiv i (tauP F)))
          + lnu / 2 * ((ε * eval x (pderiv i F)) * eval x (pderiv i (etaP F)))
          + T3 / 3 * (ε * eval x (pderiv i F)) ^ 2)
        = μ00 * eval x (wTauP F) + 2 * μ01 * eval x (wTauEtaP F) + μ11t * eval x (wEtaP F)
          + lA * (ε * eval x (sigP F)) + lnu * (ε * eval x (nuP F))
          + ε ^ 2 * T3 * eval x (tauP F) := by
      rw [hwT, hwTE, hwE, hsig, hnu, htau]
      simp only [Finset.mul_sum, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun i _ ↦ by ring
    rw [hsplit]
    have htau0 := eval_tauP_nonneg F x
    nlinarith [mul_nonneg hT3_nn htau0]
  refine le_trans (Finset.sum_nonneg fun i _ ↦ ?_) hsum_le
  set u := eval x (pderiv i (tauP F))
  set v := eval x (pderiv i (etaP F))
  set z := ε * eval x (pderiv i F)
  set Dw := μ00 * μ11t - μ01 ^ 2
  have hpos : 0 < μ00 * Dw := mul_pos hμ00 hDw
  have hid : μ00 * Dw * (μ00 * u ^ 2 + 2 * μ01 * (u * v) + μ11t * v ^ 2
        + lA / 2 * (z * u) + lnu / 2 * (z * v) + T3 / 3 * z ^ 2)
      = Dw * (μ00 * u + μ01 * v + lA / 4 * z) ^ 2
        + (Dw * v + (μ00 * lnu - μ01 * lA) / 4 * z) ^ 2
        + μ00 / 3 * (Dw * T3
            - 3 / 16 * (μ11t * lA ^ 2 - 2 * μ01 * lA * lnu + μ00 * lnu ^ 2)) * z ^ 2 := by
    simp only [Dw]; ring
  have hnn : 0 ≤ μ00 * Dw * (μ00 * u ^ 2 + 2 * μ01 * (u * v) + μ11t * v ^ 2
      + lA / 2 * (z * u) + lnu / 2 * (z * v) + T3 / 3 * z ^ 2) := by
    rw [hid]
    have h3 : 0 ≤ μ00 / 3 * (Dw * T3
        - 3 / 16 * (μ11t * lA ^ 2 - 2 * μ01 * lA * lnu + μ00 * lnu ^ 2)) * z ^ 2 :=
      mul_nonneg (mul_nonneg (by positivity) hDg) (sq_nonneg z)
    positivity
  exact nonneg_of_mul_nonneg_right hnn hpos

end

end Grothe.Chaos.Third
