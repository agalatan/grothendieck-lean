import Chaos.Fourth.Stein
import Chaos.Fourth.WickProd
import Chaos.Fourth.WickSixSym
import Chaos.Fourth.WickJ4c
import Chaos.Fourth.SOSCheck
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# Analytic soundness of the unified Zero-Gram fourth-chaos SOS hierarchy

Establishes the analytic, algebraic, and sum-of-squares soundness of the unified Zero-Gram
Schur–Sylvester–Bernstein checker in `Chaos/Fourth/SOSCheck.lean` across Regime II on
`V₄(ℝᵈ)`:

1. **Sharp Gaussian constant & 1D secant / tangent / AM–GM bounds**:
   `fourthBound_lt_sqrt_two_div_pi`, `sq_secant_le`, `pow15_le_secantVal`, `pow25_le_secantVal`,
   and `gE_sq_mul_sq_amgm`.
2. **Pointwise tower gradient bounds** (`gam_u1_eval_le`, `gam_u2_eval_le`) and direct
   `Γ(F, u_k)` cones without `sgnR`.
3. **Direct `(J₂, J_{4c}, J₆)` expectations, gradient expectations, and quadratic `ouL` algebra**.
4. **Full-line `C¹(ℝ)` splines (`deg ≤ 5`) and smooth zero-mean Stein brackets**
   (`chaos4_smooth_br0`, `chaos4_smooth_brk`, `chaos4_smooth_br89`).
5. **Flat Zero-Gram Schur–Sylvester–Bernstein soundness**: `checkSym4Seg_sound`,
   `checkSym4Ray_sound`, `evalBlock10_nonneg_of_schur`, `quadFormInt_buildC6Flat_vecY`, and
   `evalBRaw4_syz3_eq`.
6. **Pointwise majorant soundness** (`pointwise_tail_le`, `pointwise_seg_le`,
   `pointwise_majorant_le`).
7. **Unified Farkas LP soundness** (handling both standard 1D-secant/AM-GM and Wiener `WickJ4c`
   envelopes + `symM6`), `fourthSOSCell_sound`, `fourthSOSTree_sound`, and `fourthSOSSlab_sound`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory MvPolynomial Chaos.SOS

namespace Chaos.Fourth

set_option Elab.async false

noncomputable section

@[local simp] private lemma int_add_eq (a b : Int) : Int.add a b = a + b := rfl
@[local simp] private lemma int_sub_eq (a b : Int) : Int.sub a b = a - b := rfl
@[local simp] private lemma int_mul_eq (a b : Int) : Int.mul a b = a * b := rfl
@[local simp] private lemma int_neg_eq (a : Int) : Int.neg a = -a := rfl

/-! ### Section 1: Sharp Gaussian constant, 1D secant convexity, tangent bounds, and AM–GM -/

/-- Rational target `0.79788456 < √(2 / π) = 0.7978845608028654…` for Regime II SOS cells. -/
def fourthBoundQ : ℚ := 79788456 / 100000000

/-- The rational SOS target leaves a strict margin of `8 · 10⁻¹⁰` below the Gaussian value. -/
theorem fourthBound_add_margin_lt_sqrt_two_div_pi :
    (fourthBoundQ : ℝ) + 8 / 10000000000 < √(2 / Real.pi) := by
  have hnn : (0 : ℝ) ≤ (fourthBoundQ : ℝ) + 8 / 10000000000 := by
    unfold fourthBoundQ
    norm_num
  have hsq : ((fourthBoundQ : ℝ) + 8 / 10000000000) ^ 2 < 2 / Real.pi := by
    rw [lt_div_iff₀ Real.pi_pos]
    unfold fourthBoundQ
    push_cast
    linarith only [Real.pi_lt_d20]
  rw [← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (sq_nonneg _) hsq

theorem fourthBound_lt_sqrt_two_div_pi : (fourthBoundQ : ℝ) < √(2 / Real.pi) :=
  (lt_add_of_pos_right _ (by norm_num : (0 : ℝ) < 8 / 10000000000)).trans
    fourthBound_add_margin_lt_sqrt_two_div_pi

/-- Secant line of `(xLo, yLo)` and `(xHi, yHi)`, defaulting to `yLo` when `xHi ≤ xLo`. -/
def secantVal (xLo xHi yLo yHi x : ℝ) : ℝ :=
  if xLo < xHi then yLo + ((yHi - yLo) / (xHi - xLo)) * (x - xLo) else yLo

lemma sq_secant_le {a b x : ℝ} (ha : a ≤ x) (hb : x ≤ b) :
    x ^ 2 ≤ (a + b) * x - a * b := by
  nlinarith [mul_nonneg (sub_nonneg.2 ha) (sub_nonneg.2 hb)]

lemma sq_tangent_ge (c x : ℝ) : 2 * c * x - c ^ 2 ≤ x ^ 2 := by
  nlinarith [sq_nonneg (x - c)]

lemma sqrt_tangent_le {x q : ℝ} (hx : 0 ≤ x) (hq : 0 < q) :
    √x ≤ q / 2 + x / (2 * q) := by
  have h1 : 0 ≤ (√x - q) ^ 2 := sq_nonneg (√x - q)
  have h2 : (√x) ^ 2 = x := Real.sq_sqrt hx
  have h3 : √x * (2 * q) ≤ q ^ 2 + x := by linarith
  have hdiv := (le_div_iff₀ (by positivity : 0 < 2 * q)).2 h3
  exact hdiv.trans_eq (by field_simp [hq.ne'])

lemma abs_le_tangent_of_sq_le {z x q : ℝ} (hq : 0 < q) (hsq : z ^ 2 ≤ x) :
    |z| ≤ q / 2 + x / (2 * q) := by
  have hx : 0 ≤ x := (sq_nonneg z).trans hsq
  have habs : |z| ≤ √x := by
    rw [← Real.sqrt_sq_eq_abs]
    exact Real.sqrt_le_sqrt hsq
  exact habs.trans (sqrt_tangent_le hx hq)

lemma pow15_tangent_ge {m s : ℝ} (hm : 0 ≤ m) (hs : 0 ≤ s) :
    (3 / 2 : ℝ) * s * m - (1 / 2 : ℝ) * s ^ 3 ≤ m * √m := by
  set p := √m
  have hp : 0 ≤ p := Real.sqrt_nonneg m
  have hp2 : p ^ 2 = m := Real.sq_sqrt hm
  have hid : m * p - ((3 / 2 : ℝ) * s * m - (1 / 2 : ℝ) * s ^ 3)
      = (1 / 2 : ℝ) * (p - s) ^ 2 * (2 * p + s) := by
    rw [← hp2]; ring
  have hnn : 0 ≤ (1 / 2 : ℝ) * (p - s) ^ 2 * (2 * p + s) := by positivity
  linarith

/-- Polynomial convexity of `t ↦ t^{3/2}`: `(β p² + α q²)³ ≤ (β p³ + α q³)²` for `β + α = 1`. -/
lemma pow15_convex_comb {p q α β : ℝ} (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hα : 0 ≤ α) (hβ : 0 ≤ β) (hsum : β + α = 1) :
    (β * p ^ 2 + α * q ^ 2) ^ 3 ≤ (β * p ^ 3 + α * q ^ 3) ^ 2 := by
  have hid : (β + α) * (β * p ^ 3 + α * q ^ 3) ^ 2 - (β * p ^ 2 + α * q ^ 2) ^ 3
      = β ^ 2 * α * p ^ 3 * (p - q) ^ 2 * (p + 2 * q)
        + β * α ^ 2 * q ^ 3 * (p - q) ^ 2 * (2 * p + q) := by
    ring
  have hnn : 0 ≤ β ^ 2 * α * p ^ 3 * (p - q) ^ 2 * (p + 2 * q)
      + β * α ^ 2 * q ^ 3 * (p - q) ^ 2 * (2 * p + q) := by positivity
  rw [hsum, one_mul] at hid
  linarith

/-- Polynomial convexity of `t ↦ t^{5/2}`: `(β p² + α q²)⁵ ≤ (β p⁵ + α q⁵)²` for `β + α = 1`. -/
lemma pow25_convex_comb {p q α β : ℝ} (hp : 0 ≤ p) (hq : 0 ≤ q)
    (hα : 0 ≤ α) (hβ : 0 ≤ β) (hsum : β + α = 1) :
    (β * p ^ 2 + α * q ^ 2) ^ 5 ≤ (β * p ^ 5 + α * q ^ 5) ^ 2 := by
  have hid : (β + α) ^ 3 * (β * p ^ 5 + α * q ^ 5) ^ 2 - (β * p ^ 2 + α * q ^ 2) ^ 5
      = β ^ 4 * α * p ^ 5 * (p - q) ^ 2
          * (3 * p ^ 3 + 6 * p ^ 2 * q + 4 * p * q ^ 2 + 2 * q ^ 3)
        + β ^ 3 * α ^ 2 * (p - q) ^ 2
          * (3 * p ^ 8 + 6 * p ^ 7 * q + 9 * p ^ 6 * q ^ 2 + 12 * p ^ 5 * q ^ 3
            + 5 * p ^ 4 * q ^ 4 + 4 * p ^ 3 * q ^ 5 + 3 * p ^ 2 * q ^ 6
            + 2 * p * q ^ 7 + q ^ 8)
        + β ^ 2 * α ^ 3 * (p - q) ^ 2
          * (3 * q ^ 8 + 6 * q ^ 7 * p + 9 * q ^ 6 * p ^ 2 + 12 * q ^ 5 * p ^ 3
            + 5 * q ^ 4 * p ^ 4 + 4 * q ^ 3 * p ^ 5 + 3 * q ^ 2 * p ^ 6
            + 2 * q * p ^ 7 + p ^ 8)
        + β * α ^ 4 * q ^ 5 * (p - q) ^ 2
          * (3 * q ^ 3 + 6 * q ^ 2 * p + 4 * q * p ^ 2 + 2 * p ^ 3) := by
    ring
  have hnn : 0 ≤ (β + α) ^ 3 * (β * p ^ 5 + α * q ^ 5) ^ 2 - (β * p ^ 2 + α * q ^ 2) ^ 5 := by
    rw [hid]; positivity
  rw [hsum, one_pow, one_mul] at hnn
  linarith

lemma pow15_le_secantVal {mLo mHi uLo uHi m : ℝ}
    (hmLo0 : 0 ≤ mLo) (hlo : mLo ≤ m) (hhi : m ≤ mHi)
    (huLo : 0 ≤ uLo) (huHi : 0 ≤ uHi)
    (hcLo : mLo ^ 3 ≤ uLo ^ 2) (hcHi : mHi ^ 3 ≤ uHi ^ 2) :
    m * √m ≤ secantVal mLo mHi uLo uHi m := by
  have hm0 : 0 ≤ m := hmLo0.trans hlo
  have hmHi0 : 0 ≤ mHi := hm0.trans hhi
  unfold secantVal
  split_ifs with hlt
  · set Δ := mHi - mLo
    have hΔ : 0 < Δ := sub_pos.2 hlt
    set α := (m - mLo) / Δ
    set β := (mHi - m) / Δ
    have hα : 0 ≤ α := div_nonneg (sub_nonneg.2 hlo) hΔ.le
    have hβ : 0 ≤ β := div_nonneg (sub_nonneg.2 hhi) hΔ.le
    have hsum : β + α = 1 := by simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
    set p := √mLo
    set q := √mHi
    have hp2 : p ^ 2 = mLo := Real.sq_sqrt hmLo0
    have hq2 : q ^ 2 = mHi := Real.sq_sqrt hmHi0
    have hm_eq : β * p ^ 2 + α * q ^ 2 = m := by
      rw [hp2, hq2]; simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
    have hp3_le : p ^ 3 ≤ uLo := by
      have hp3_sq : (p ^ 3) ^ 2 = mLo ^ 3 := by
        calc (p ^ 3) ^ 2 = (p ^ 2) ^ 3 := by ring
          _ = mLo ^ 3 := by rw [hp2]
      rw [← Real.sqrt_sq (by positivity : 0 ≤ p ^ 3), ← Real.sqrt_sq huLo]
      exact Real.sqrt_le_sqrt (hp3_sq ▸ hcLo)
    have hq3_le : q ^ 3 ≤ uHi := by
      have hq3_sq : (q ^ 3) ^ 2 = mHi ^ 3 := by
        calc (q ^ 3) ^ 2 = (q ^ 2) ^ 3 := by ring
          _ = mHi ^ 3 := by rw [hq2]
      rw [← Real.sqrt_sq (by positivity : 0 ≤ q ^ 3), ← Real.sqrt_sq huHi]
      exact Real.sqrt_le_sqrt (hq3_sq ▸ hcHi)
    have hcvx := pow15_convex_comb (Real.sqrt_nonneg mLo) (Real.sqrt_nonneg mHi) hα hβ hsum
    rw [hm_eq] at hcvx
    have hlin_le : β * p ^ 3 + α * q ^ 3 ≤ β * uLo + α * uHi :=
      add_le_add (mul_le_mul_of_nonneg_left hp3_le hβ) (mul_le_mul_of_nonneg_left hq3_le hα)
    have hsq_le : (m * √m) ^ 2 ≤ (β * uLo + α * uHi) ^ 2 := by
      have hlhs : (m * √m) ^ 2 = m ^ 3 := by rw [mul_pow, Real.sq_sqrt hm0]; ring
      rw [hlhs]
      exact hcvx.trans (pow_le_pow_left₀ (by positivity) hlin_le 2)
    have hrhs_nn : 0 ≤ β * uLo + α * uHi := by positivity
    have habs : m * √m ≤ β * uLo + α * uHi := by
      rw [← Real.sqrt_sq (by positivity : 0 ≤ m * √m), ← Real.sqrt_sq hrhs_nn]
      exact Real.sqrt_le_sqrt hsq_le
    refine habs.trans_eq ?_
    simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
  · have heq : m = mLo := le_antisymm (hhi.trans (not_lt.1 hlt)) hlo
    subst heq
    have hsq : (m * √m) ^ 2 ≤ uLo ^ 2 := by
      have hlhs : (m * √m) ^ 2 = m ^ 3 := by rw [mul_pow, Real.sq_sqrt hmLo0]; ring
      exact hlhs ▸ hcLo
    rw [← Real.sqrt_sq (by positivity : 0 ≤ m * √m), ← Real.sqrt_sq huLo]
    exact Real.sqrt_le_sqrt hsq

lemma pow25_le_secantVal {mLo mHi vLo vHi m : ℝ}
    (hmLo0 : 0 ≤ mLo) (hlo : mLo ≤ m) (hhi : m ≤ mHi)
    (hvLo : 0 ≤ vLo) (hvHi : 0 ≤ vHi)
    (hcLo : mLo ^ 5 ≤ vLo ^ 2) (hcHi : mHi ^ 5 ≤ vHi ^ 2) :
    m ^ 2 * √m ≤ secantVal mLo mHi vLo vHi m := by
  have hm0 : 0 ≤ m := hmLo0.trans hlo
  have hmHi0 : 0 ≤ mHi := hm0.trans hhi
  unfold secantVal
  split_ifs with hlt
  · set Δ := mHi - mLo
    have hΔ : 0 < Δ := sub_pos.2 hlt
    set α := (m - mLo) / Δ
    set β := (mHi - m) / Δ
    have hα : 0 ≤ α := div_nonneg (sub_nonneg.2 hlo) hΔ.le
    have hβ : 0 ≤ β := div_nonneg (sub_nonneg.2 hhi) hΔ.le
    have hsum : β + α = 1 := by simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
    set p := √mLo
    set q := √mHi
    have hp2 : p ^ 2 = mLo := Real.sq_sqrt hmLo0
    have hq2 : q ^ 2 = mHi := Real.sq_sqrt hmHi0
    have hm_eq : β * p ^ 2 + α * q ^ 2 = m := by
      rw [hp2, hq2]; simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
    have hp5_le : p ^ 5 ≤ vLo := by
      have hp5_sq : (p ^ 5) ^ 2 = mLo ^ 5 := by
        calc (p ^ 5) ^ 2 = (p ^ 2) ^ 5 := by ring
          _ = mLo ^ 5 := by rw [hp2]
      rw [← Real.sqrt_sq (by positivity : 0 ≤ p ^ 5), ← Real.sqrt_sq hvLo]
      exact Real.sqrt_le_sqrt (hp5_sq ▸ hcLo)
    have hq5_le : q ^ 5 ≤ vHi := by
      have hq5_sq : (q ^ 5) ^ 2 = mHi ^ 5 := by
        calc (q ^ 5) ^ 2 = (q ^ 2) ^ 5 := by ring
          _ = mHi ^ 5 := by rw [hq2]
      rw [← Real.sqrt_sq (by positivity : 0 ≤ q ^ 5), ← Real.sqrt_sq hvHi]
      exact Real.sqrt_le_sqrt (hq5_sq ▸ hcHi)
    have hcvx := pow25_convex_comb (Real.sqrt_nonneg mLo) (Real.sqrt_nonneg mHi) hα hβ hsum
    rw [hm_eq] at hcvx
    have hlin_le : β * p ^ 5 + α * q ^ 5 ≤ β * vLo + α * vHi :=
      add_le_add (mul_le_mul_of_nonneg_left hp5_le hβ) (mul_le_mul_of_nonneg_left hq5_le hα)
    have hsq_le : (m ^ 2 * √m) ^ 2 ≤ (β * vLo + α * vHi) ^ 2 := by
      have hlhs : (m ^ 2 * √m) ^ 2 = m ^ 5 := by rw [mul_pow, Real.sq_sqrt hm0]; ring
      rw [hlhs]
      exact hcvx.trans (pow_le_pow_left₀ (by positivity) hlin_le 2)
    have hrhs_nn : 0 ≤ β * vLo + α * vHi := by positivity
    have habs : m ^ 2 * √m ≤ β * vLo + α * vHi := by
      rw [← Real.sqrt_sq (by positivity : 0 ≤ m ^ 2 * √m), ← Real.sqrt_sq hrhs_nn]
      exact Real.sqrt_le_sqrt hsq_le
    refine habs.trans_eq ?_
    simp only [α, β, Δ]; field_simp [hΔ.ne']; ring
  · have heq : m = mLo := le_antisymm (hhi.trans (not_lt.1 hlt)) hlo
    subst heq
    have hsq : (m ^ 2 * √m) ^ 2 ≤ vLo ^ 2 := by
      have hlhs : (m ^ 2 * √m) ^ 2 = m ^ 5 := by rw [mul_pow, Real.sq_sqrt hmLo0]; ring
      exact hlhs ▸ hcLo
    rw [← Real.sqrt_sq (by positivity : 0 ≤ m ^ 2 * √m), ← Real.sqrt_sq hvLo]
    exact Real.sqrt_le_sqrt hsq

/-- Polynomial AM–GM bound `E[P² Q²] ≤ (1/2) (ρ E[P⁴] + E[Q⁴] / ρ)` for any `ρ > 0`. -/
lemma gE_sq_mul_sq_amgm {d : ℕ} (P Q : MvPolynomial (Fin d) ℝ) {ρ : ℝ} (hρ : 0 < ρ) :
    gaussE d (P ^ 2 * Q ^ 2)
      ≤ (1 / 2 : ℝ) * (ρ * gaussE d (P ^ 4) + (1 / ρ) * gaussE d (Q ^ 4)) := by
  have hnn := gaussE_sq_nonneg (C ρ * P ^ 2 - Q ^ 2)
  have hexp : (C ρ * P ^ 2 - Q ^ 2) ^ 2
      = C (ρ ^ 2) * P ^ 4 - C (2 * ρ) * (P ^ 2 * Q ^ 2) + Q ^ 4 := by
    simp only [map_pow, map_mul, map_ofNat]; ring
  rw [hexp, map_add, map_sub, C_mul_apply, C_mul_apply] at hnn
  have hdiv := (le_div_iff₀ (by positivity : 0 < 2 * ρ)).2
    (by linarith : gaussE d (P ^ 2 * Q ^ 2) * (2 * ρ) ≤ ρ ^ 2 * gaussE d (P ^ 4) + gaussE d (Q ^ 4))
  exact hdiv.trans_eq (by field_simp [hρ.ne'])

/-! ### Section 2: Pointwise tower gradient bounds and direct `Γ(F, u_k)` cones without `sgnR` -/

lemma gam_u1_eval_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    eval x (gam (u1Poly F) (u1Poly F)) ≤ 12 * eval x (tau1 F) * eval x (tau2 F) := by
  have hdu1 : ∀ i : Fin d,
      eval x (pderiv i (u1Poly F))
        = (1 / 2 : ℝ) * ∑ a : Fin d, eval x (pderiv a F) * eval x (pderiv i (pderiv a F)) := by
    intro i
    unfold u1Poly tau1 gam
    simp only [map_sub, pderiv_one, sub_zero, pderiv_mul, pderiv_C, zero_mul, zero_add,
      map_sum, map_add, map_mul, eval_C, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [pderiv_pderiv_comm i a F]; ring
  have ht1 : (∑ a : Fin d, (eval x (pderiv a F)) ^ 2) = 4 * eval x (tau1 F) := by
    unfold tau1 gam; simp only [map_mul, eval_C, map_sum, ← sq, map_pow]; ring
  have hpt : ∀ i : Fin d,
      (eval x (pderiv i (u1Poly F))) ^ 2
        ≤ eval x (tau1 F) * ∑ a : Fin d, (eval x (pderiv i (pderiv a F))) ^ 2 := fun i ↦ by
    rw [hdu1 i, mul_pow]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun a : Fin d ↦ eval x (pderiv a F))
      (fun a : Fin d ↦ eval x (pderiv i (pderiv a F)))
    rw [ht1] at hcs
    linarith
  have hgam_eq : eval x (gam (u1Poly F) (u1Poly F))
      = ∑ i : Fin d, (eval x (pderiv i (u1Poly F))) ^ 2 := by
    unfold gam; simp only [map_sum, map_mul, sq]
  rw [hgam_eq]
  refine (Finset.sum_le_sum fun i _ ↦ hpt i).trans_eq ?_
  rw [← Finset.mul_sum, Finset.sum_comm]
  unfold tau2 gam2 gam
  simp only [map_mul, eval_C, map_sum, sq]
  ring

lemma gam_u2_eval_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    eval x (gam (u2Poly F) (u2Poly F)) ≤ 8 * eval x (tau2 F) * eval x (tau3 F) := by
  have hdu2 : ∀ i : Fin d,
      eval x (pderiv i (u2Poly F))
        = (1 / 6 : ℝ) * ∑ q : Fin d × Fin d,
            eval x (pderiv q.1 (pderiv q.2 F))
              * eval x (pderiv i (pderiv q.1 (pderiv q.2 F))) := by
    intro i
    simp_rw [Fintype.sum_prod_type]
    unfold u2Poly tau2 gam2 gam
    simp only [map_sub, pderiv_one, sub_zero, pderiv_mul, pderiv_C, zero_mul, zero_add,
      map_sum, map_add, map_mul, eval_C]
    rw [Finset.sum_comm]
    simp_rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ by ring
  have ht2 : (∑ q : Fin d × Fin d, (eval x (pderiv q.1 (pderiv q.2 F))) ^ 2)
      = 12 * eval x (tau2 F) := by
    rw [Fintype.sum_prod_type, Finset.sum_comm]
    unfold tau2 gam2 gam
    simp only [map_mul, eval_C, map_sum, sq]
    ring
  have hpt : ∀ i : Fin d,
      (eval x (pderiv i (u2Poly F))) ^ 2
        ≤ (1 / 3 : ℝ) * eval x (tau2 F)
          * ∑ q : Fin d × Fin d, (eval x (pderiv i (pderiv q.1 (pderiv q.2 F)))) ^ 2 := fun i ↦ by
    rw [hdu2 i, mul_pow]
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
      (fun q : Fin d × Fin d ↦ eval x (pderiv q.1 (pderiv q.2 F)))
      (fun q : Fin d × Fin d ↦ eval x (pderiv i (pderiv q.1 (pderiv q.2 F))))
    rw [ht2] at hcs
    linarith
  have hgam_eq : eval x (gam (u2Poly F) (u2Poly F))
      = ∑ i : Fin d, (eval x (pderiv i (u2Poly F))) ^ 2 := by
    unfold gam; simp only [map_sum, map_mul, sq]
  rw [hgam_eq]
  refine (Finset.sum_le_sum fun i _ ↦ hpt i).trans_eq ?_
  rw [← Finset.mul_sum]
  simp_rw [Fintype.sum_prod_type]
  have hsum3 : (∑ i : Fin d, ∑ a : Fin d, ∑ b : Fin d,
        (eval x (pderiv i (pderiv a (pderiv b F)))) ^ 2)
      = 24 * eval x (tau3 F) := by
    unfold tau3 gam3 gam
    simp only [map_mul, eval_C, map_sum, ← sq, map_pow]
    trans ∑ a : Fin d, ∑ b : Fin d, ∑ i : Fin d,
        (eval x (pderiv i (pderiv a (pderiv b F)))) ^ 2
    · rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_comm
    · rw [Finset.sum_comm]; ring
  rw [hsum3]; ring

lemma half_gam_F_u1_sq_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    ((1 / 2 : ℝ) * eval x (gam F (u1Poly F))) ^ 2
      ≤ 12 * (eval x (tau1 F)) ^ 2 * eval x (tau2 F) := by
  have heq : ((1 / 2 : ℝ) * eval x (gam F (u1Poly F))) ^ 2 = (s1Val F x) ^ 2 := by
    unfold s1Val
    calc ((1 / 2 : ℝ) * eval x (gam F (u1Poly F))) ^ 2
        = (1 / 4 : ℝ) * 1 * (eval x (gam F (u1Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u1Poly F))) ^ 2 := by
          rw [sgnR_sq]
      _ = ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u1Poly F))) ^ 2 := by ring
  rw [heq]
  exact s1Val_sq_le F x

lemma half_gam_F_u2_sq_le {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin d → ℝ) :
    ((1 / 2 : ℝ) * eval x (gam F (u2Poly F))) ^ 2
      ≤ 8 * eval x (tau1 F) * eval x (tau2 F) * eval x (tau3 F) := by
  have heq : ((1 / 2 : ℝ) * eval x (gam F (u2Poly F))) ^ 2 = (s2Val F x) ^ 2 := by
    unfold s2Val
    calc ((1 / 2 : ℝ) * eval x (gam F (u2Poly F))) ^ 2
        = (1 / 4 : ℝ) * 1 * (eval x (gam F (u2Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u2Poly F))) ^ 2 := by
          rw [sgnR_sq]
      _ = ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u2Poly F))) ^ 2 := by ring
  rw [heq]
  exact s2Val_sq_le F x

lemma half_gam_F_u3_sq_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {om : ℝ} (hom : 0 ≤ om) (hom_sq : a1Param F / 32 ≤ om ^ 2) (x : Fin d → ℝ) :
    ((1 / 2 : ℝ) * eval x (gam F (u3Poly F))) ^ 2
      ≤ 4 * om * eval x (tau1 F) * eval x (tau3 F) := by
  have heq : ((1 / 2 : ℝ) * eval x (gam F (u3Poly F))) ^ 2 = (s3Val F x) ^ 2 := by
    unfold s3Val
    calc ((1 / 2 : ℝ) * eval x (gam F (u3Poly F))) ^ 2
        = (1 / 4 : ℝ) * 1 * (eval x (gam F (u3Poly F))) ^ 2 := by ring
      _ = (1 / 4 : ℝ) * (sgnR (eval x F)) ^ 2 * (eval x (gam F (u3Poly F))) ^ 2 := by
          rw [sgnR_sq]
      _ = ((1 / 2 : ℝ) * sgnR (eval x F) * eval x (gam F (u3Poly F))) ^ 2 := by ring
  rw [heq]
  exact s3Val_sq_le hF hom hom_sq x

/-! ### Section 3: Direct `(J₂, J_{4c}, J₆)` expectations, gradient expectations, and `ouL` -/

lemma gE_gam_orthog_of_ouL {d : ℕ} {P Q : MvPolynomial (Fin d) ℝ} {a b : ℝ}
    (hP : ouL P = -(C a * P)) (hQ : ouL Q = -(C b * Q)) (hab : a ≠ b) :
    gaussE d (gam P Q) = 0 := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE P Q
  rw [hQ, show P * -(C b * Q) = -(C b * (P * Q)) by ring, map_neg, C_mul_apply,
    gE_orthog_of_ouL hE hP hQ hab, mul_zero, neg_zero] at hibp
  linarith

lemma gE_gam_self_of_ouL {d : ℕ} {P : MvPolynomial (Fin d) ℝ} {a : ℝ}
    (hP : ouL P = -(C a * P)) :
    gaussE d (gam P P) = a * gaussE d (P ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have hibp := gE_mul_ouL hE P P
  rw [hP, show P * -(C a * P) = -(C a * P ^ 2) by ring, map_neg, C_mul_apply] at hibp
  linarith

lemma ouL_prod_eigen {ι : Type*} [Fintype ι] {A B : MvPolynomial ι ℝ} {a b : ℝ}
    (hA : ouL A = -(C a * A)) (hB : ouL B = -(C b * B)) :
    ouL (A * B) = -(C (a + b) * (A * B)) + 2 * gam A B := by
  rw [ouL_mul, hA, hB, map_add]
  ring

section j_basis_identities

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
include hF

lemma Chaos4.ouL_J2_C : ouL (J2 (gaussE d) F) = -(C 2 * J2 (gaussE d) F) := by
  simpa only [map_ofNat] using hF.ouL_J2 (gaussE_isGaussianExpectation d)

lemma Chaos4.ouL_J4c_C : ouL (J4c (gaussE d) F) = -(C 4 * J4c (gaussE d) F) := by
  simpa only [map_ofNat] using hF.ouL_J4c (gaussE_isGaussianExpectation d)

lemma Chaos4.ouL_J6_C : ouL (J6 (gaussE d) F) = -(C 6 * J6 (gaussE d) F) := by
  simpa only [map_ofNat] using hF.ouL_J6 (gaussE_isGaussianExpectation d)

lemma Chaos4.gE_gam_J2_J4c : gaussE d (gam (J2 (gaussE d) F) (J4c (gaussE d) F)) = 0 :=
  gE_gam_orthog_of_ouL hF.ouL_J2_C hF.ouL_J4c_C (by norm_num)

lemma Chaos4.gE_gam_J2_J6 : gaussE d (gam (J2 (gaussE d) F) (J6 (gaussE d) F)) = 0 :=
  gE_gam_orthog_of_ouL hF.ouL_J2_C hF.ouL_J6_C (by norm_num)

lemma Chaos4.gE_gam_J4c_J6 : gaussE d (gam (J4c (gaussE d) F) (J6 (gaussE d) F)) = 0 :=
  gE_gam_orthog_of_ouL hF.ouL_J4c_C hF.ouL_J6_C (by norm_num)

lemma Chaos4.gE_gam_J2_self :
    gaussE d (gam (J2 (gaussE d) F) (J2 (gaussE d) F)) = (1 / 8 : ℝ) * a1Param F := by
  rw [gE_gam_self_of_ouL hF.ouL_J2_C]; unfold a1Param; ring

lemma Chaos4.gE_gam_J4c_self :
    gaussE d (gam (J4c (gaussE d) F) (J4c (gaussE d) F)) = (1 / 9 : ℝ) * a2Param F := by
  rw [gE_gam_self_of_ouL hF.ouL_J4c_C]; unfold a2Param; ring

lemma Chaos4.gE_gam_J6_self :
    gaussE d (gam (J6 (gaussE d) F) (J6 (gaussE d) F)) = (3 / 8 : ℝ) * a3Param F := by
  rw [gE_gam_self_of_ouL hF.ouL_J6_C]; unfold a3Param; ring

lemma Chaos4.gE_F3_sub_six_F_J4c :
    gaussE d (F ^ 3 - 6 * (F * J4c (gaussE d) F)) = 0 := by
  rw [map_sub, ofNat_mul_apply, hF.third_moment_eq_six_J4c (gaussE_isGaussianExpectation d)]
  ring

end j_basis_identities

section unit_j_gradients

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
include hunit

lemma gam_F_u1_eq_J :
    gam F (u1Poly F)
      = 3 * gam F (J2 (gaussE d) F) + 3 * gam F (J4c (gaussE d) F) + gam F (J6 (gaussE d) F) := by
  have hc : ∀ (n : ℝ) (Q : MvPolynomial (Fin d) ℝ), gam F (C n * Q) = C n * gam F Q :=
    fun n Q ↦ by rw [gam_comm, gam_C_mul_left, gam_comm]
  rw [u1Poly_eq hunit, gam_add_right, gam_add_right,
    show (3 : MvPolynomial (Fin d) ℝ) = C 3 from map_ofNat C 3, hc, hc]

lemma gam_F_u2_eq_J :
    gam F (u2Poly F) = 2 * gam F (J2 (gaussE d) F) + gam F (J4c (gaussE d) F) := by
  rw [u2Poly_eq hunit, gam_add_right,
    show (2 : MvPolynomial (Fin d) ℝ) = C 2 from map_ofNat C 2,
    gam_comm F (C 2 * _), gam_C_mul_left, gam_comm]

lemma gam_F_u3_eq_J : gam F (u3Poly F) = gam F (J2 (gaussE d) F) := by
  rw [u3Poly_eq hunit]

lemma gam_u2_self_eq_J :
    gam (u2Poly F) (u2Poly F)
      = 4 * gam (J2 (gaussE d) F) (J2 (gaussE d) F)
        + 4 * gam (J2 (gaussE d) F) (J4c (gaussE d) F)
        + gam (J4c (gaussE d) F) (J4c (gaussE d) F) := by
  have hd2 : ∀ k : Fin d, pderiv k (2 : MvPolynomial (Fin d) ℝ) = 0 := fun k ↦ by
    rw [show (2 : MvPolynomial (Fin d) ℝ) = C 2 from map_ofNat C 2, pderiv_C]
  rw [u2Poly_eq hunit]
  unfold gam
  simp only [map_add, pderiv_mul, hd2, zero_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

lemma gam_u1_self_eq_J :
    gam (u1Poly F) (u1Poly F)
      = 9 * gam (J2 (gaussE d) F) (J2 (gaussE d) F)
        + 18 * gam (J2 (gaussE d) F) (J4c (gaussE d) F)
        + 9 * gam (J4c (gaussE d) F) (J4c (gaussE d) F)
        + 6 * gam (J2 (gaussE d) F) (J6 (gaussE d) F)
        + 6 * gam (J4c (gaussE d) F) (J6 (gaussE d) F)
        + gam (J6 (gaussE d) F) (J6 (gaussE d) F) := by
  have hd3 : ∀ k : Fin d, pderiv k (3 : MvPolynomial (Fin d) ℝ) = 0 := fun k ↦ by
    rw [show (3 : MvPolynomial (Fin d) ℝ) = C 3 from map_ofNat C 3, pderiv_C]
  rw [u1Poly_eq hunit]
  unfold gam
  simp only [map_add, pderiv_mul, hd3, zero_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

end unit_j_gradients

/-! ### Section 4: Full-line `C¹(ℝ)` splines (`deg ≤ 5`) and smooth zero-mean Stein brackets -/

private lemma one_add_abs_pow6_le (t : ℝ) : (1 + |t|) ^ 6 ≤ 32 * (1 + t ^ 6) := by
  set u := |t|
  have hu : 0 ≤ u := abs_nonneg t
  have hu6 : u ^ 6 = t ^ 6 := by
    calc u ^ 6 = (u ^ 2) ^ 3 := by ring
      _ = (t ^ 2) ^ 3 := by rw [sq_abs]
      _ = t ^ 6 := by ring
  have hid : 32 * (1 + t ^ 6) - (1 + u) ^ 6
      = (u - 1) ^ 2 * (31 * u ^ 4 + 56 * u ^ 3 + 66 * u ^ 2 + 56 * u + 31) := by
    rw [← hu6]; ring
  have hnn : 0 ≤ 32 * (1 + t ^ 6) - (1 + u) ^ 6 := by rw [hid]; positivity
  linarith

lemma evalInt_deg5_bound (c : ℝ) (c0 c1 c2 c3 c4 c5 : Int) (u0 h : ℝ) (hh : h ≠ 0) :
    ∃ M ≥ 0, ∀ t : ℝ,
      |c * evalInt [c0, c1, c2, c3, c4, c5] ((t - u0) / h)| ≤ M * (1 + t ^ 6) := by
  have hah : 0 < |h| := abs_pos.2 hh
  set B : ℝ := (1 + |u0|) / |h|
  have hB : 0 ≤ B := div_nonneg (by positivity) hah.le
  set Bmax : ℝ := 1 + B
  have hBmax1 : 1 ≤ Bmax := by simp [Bmax]; positivity
  set Csum : ℝ := |c| * (|(c0 : ℝ)| + |(c1 : ℝ)| + |(c2 : ℝ)|
      + |(c3 : ℝ)| + |(c4 : ℝ)| + |(c5 : ℝ)|)
  have hCsum : 0 ≤ Csum :=
    mul_nonneg (abs_nonneg c) (add_nonneg (add_nonneg (add_nonneg (add_nonneg
      (add_nonneg (abs_nonneg _) (abs_nonneg _)) (abs_nonneg _)) (abs_nonneg _))
      (abs_nonneg _)) (abs_nonneg _))
  have hBmax6 : 0 ≤ Bmax ^ 6 := pow_nonneg (by linarith) 6
  refine ⟨32 * Csum * Bmax ^ 6, mul_nonneg (mul_nonneg (by norm_num) hCsum) hBmax6, fun t ↦ ?_⟩
  set w := (t - u0) / h
  have hw_le : |w| ≤ Bmax * (1 + |t|) := by
    have h1 : |t - u0| ≤ (1 + |u0|) * (1 + |t|) :=
      (abs_sub _ _).trans (by nlinarith [abs_nonneg t, abs_nonneg u0])
    have h2 : |w| = |t - u0| / |h| := abs_div _ _
    rw [h2, div_le_iff₀ hah]
    have hhB : B * (1 + |t|) * |h| = (1 + |u0|) * (1 + |t|) := by
      simp only [B]; field_simp [hah.ne']
    have hBB : B * (1 + |t|) * |h| ≤ Bmax * (1 + |t|) * |h| := by
      simp only [Bmax]; nlinarith [abs_nonneg t, hah.le]
    linarith
  have h1t : 1 ≤ 1 + |t| := by linarith [abs_nonneg t]
  have hw_pow : ∀ j ≤ 6, |w| ^ j ≤ Bmax ^ 6 * (1 + |t|) ^ 6 := fun j hj ↦ by
    have hj_le : |w| ^ j ≤ (Bmax * (1 + |t|)) ^ j := pow_le_pow_left₀ (abs_nonneg w) hw_le j
    rw [mul_pow] at hj_le
    exact hj_le.trans (mul_le_mul (pow_le_pow_right₀ hBmax1 hj)
      (pow_le_pow_right₀ h1t hj) (by positivity) (by positivity))
  set P6 := Bmax ^ 6 * (1 + |t|) ^ 6
  have hw0 : 1 ≤ P6 := by simpa [P6] using hw_pow 0 (by omega)
  have hw1 : |w| ≤ P6 := by simpa [P6] using hw_pow 1 (by omega)
  have hw2 : |w| ^ 2 ≤ P6 := hw_pow 2 (by omega)
  have hw3 : |w| ^ 3 ≤ P6 := hw_pow 3 (by omega)
  have hw4 : |w| ^ 4 ≤ P6 := hw_pow 4 (by omega)
  have hw5 : |w| ^ 5 ≤ P6 := hw_pow 5 (by omega)
  have heval : evalInt [c0, c1, c2, c3, c4, c5] w
      = (c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3
        + (c4 : ℝ) * w ^ 4 + (c5 : ℝ) * w ^ 5 := by
    simp [evalInt]; ring
  rw [abs_mul, heval]
  have htri : |(c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3
        + (c4 : ℝ) * w ^ 4 + (c5 : ℝ) * w ^ 5|
      ≤ |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2 + |(c3 : ℝ)| * |w| ^ 3
        + |(c4 : ℝ)| * |w| ^ 4 + |(c5 : ℝ)| * |w| ^ 5 := by
    have a1 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3
      + (c4 : ℝ) * w ^ 4) ((c5 : ℝ) * w ^ 5)
    have a2 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3)
      ((c4 : ℝ) * w ^ 4)
    have a3 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2) ((c3 : ℝ) * w ^ 3)
    have a4 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w) ((c2 : ℝ) * w ^ 2)
    have a5 := abs_add_le (c0 : ℝ) ((c1 : ℝ) * w)
    rw [abs_mul, abs_pow] at a1 a2 a3 a4
    rw [abs_mul] at a5
    linarith
  have hsum_P6 : |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
        + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4 + |(c5 : ℝ)| * |w| ^ 5
      ≤ (|(c0 : ℝ)| + |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| + |(c4 : ℝ)| + |(c5 : ℝ)|) * P6 := by
    have d0 : |(c0 : ℝ)| * 1 ≤ |(c0 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw0 (abs_nonneg _)
    have d1 : |(c1 : ℝ)| * |w| ≤ |(c1 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw1 (abs_nonneg _)
    have d2 : |(c2 : ℝ)| * |w| ^ 2 ≤ |(c2 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw2 (abs_nonneg _)
    have d3 : |(c3 : ℝ)| * |w| ^ 3 ≤ |(c3 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw3 (abs_nonneg _)
    have d4 : |(c4 : ℝ)| * |w| ^ 4 ≤ |(c4 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw4 (abs_nonneg _)
    have d5 : |(c5 : ℝ)| * |w| ^ 5 ≤ |(c5 : ℝ)| * P6 := mul_le_mul_of_nonneg_left hw5 (abs_nonneg _)
    have hadd := add_le_add (add_le_add (add_le_add (add_le_add (add_le_add d0 d1) d2) d3) d4) d5
    have hL : |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
          + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4 + |(c5 : ℝ)| * |w| ^ 5
        = |(c0 : ℝ)| * 1 + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
          + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4 + |(c5 : ℝ)| * |w| ^ 5 := by ring
    have hR : (|(c0 : ℝ)| + |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| + |(c4 : ℝ)| + |(c5 : ℝ)|) * P6
        = |(c0 : ℝ)| * P6 + |(c1 : ℝ)| * P6 + |(c2 : ℝ)| * P6
          + |(c3 : ℝ)| * P6 + |(c4 : ℝ)| * P6 + |(c5 : ℝ)| * P6 := by ring
    rw [hL, hR]
    exact hadd
  have hstep : |c| * (|(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2
        + |(c3 : ℝ)| * |w| ^ 3 + |(c4 : ℝ)| * |w| ^ 4 + |(c5 : ℝ)| * |w| ^ 5)
      ≤ Csum * P6 :=
    (mul_le_mul_of_nonneg_left hsum_P6 (abs_nonneg c)).trans_eq (by simp only [Csum]; ring)
  have hmul := (mul_le_mul_of_nonneg_left htri (abs_nonneg c)).trans hstep
  have h32 : Csum * P6 ≤ 32 * Csum * Bmax ^ 6 * (1 + t ^ 6) := by
    dsimp only [P6]
    have hm := mul_le_mul_of_nonneg_left (one_add_abs_pow6_le t) (mul_nonneg hCsum hBmax6)
    have heq1 : Csum * (Bmax ^ 6 * (1 + |t|) ^ 6) = Csum * Bmax ^ 6 * (1 + |t|) ^ 6 :=
      (mul_assoc _ _ _).symm
    have heq2 : Csum * Bmax ^ 6 * (32 * (1 + t ^ 6)) = 32 * Csum * Bmax ^ 6 * (1 + t ^ 6) := by
      generalize Csum = cs; ring
    rw [heq1, ← heq2]
    exact hm
  exact hmul.trans h32

lemma hasDerivAt_scaled_deg5 (c : ℝ) (c0 c1 c2 c3 c4 c5 : Int) (u0 h : ℝ)
    (hh : h ≠ 0) (t : ℝ) :
    HasDerivAt
      (fun y ↦ c * evalInt [c0, c1, c2, c3, c4, c5] ((y - u0) / h))
      ((c / h) * evalInt [c1, 2 * c2, 3 * c3, 4 * c4, 5 * c5] ((t - u0) / h)) t := by
  set w : ℝ → ℝ := fun y ↦ (y - u0) / h
  have hw : HasDerivAt w (1 / h) t := by
    simpa [w, div_eq_mul_inv] using ((hasDerivAt_id' t).sub_const u0).div_const h
  have hpoly : ∀ x : ℝ, HasDerivAt
      (fun z : ℝ ↦ (c0 : ℝ) + (c1 : ℝ) * z + (c2 : ℝ) * z ^ 2 + (c3 : ℝ) * z ^ 3
        + (c4 : ℝ) * z ^ 4 + (c5 : ℝ) * z ^ 5)
      ((c1 : ℝ) + 2 * (c2 : ℝ) * x + 3 * (c3 : ℝ) * x ^ 2
        + 4 * (c4 : ℝ) * x ^ 3 + 5 * (c5 : ℝ) * x ^ 4) x := fun x ↦ by
    have d1 := ((hasDerivAt_id' x).const_mul (c1 : ℝ)).const_add (c0 : ℝ)
    have d2 := (hasDerivAt_pow 2 x).const_mul (c2 : ℝ)
    have d3 := (hasDerivAt_pow 3 x).const_mul (c3 : ℝ)
    have d4 := (hasDerivAt_pow 4 x).const_mul (c4 : ℝ)
    have d5 := (hasDerivAt_pow 5 x).const_mul (c5 : ℝ)
    exact ((((d1.add d2).add d3).add d4).add d5).congr_deriv (by push_cast; ring)
  have hcomp := ((hpoly (w t)).comp t hw).const_mul c
  refine (hcomp.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
  · dsimp only [Function.comp_apply]
    simp only [evalInt_cons, evalInt_nil]
    ring
  · simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_ofNat, w]
    field_simp [hh]
    ring

/-- Recursive gluing on `[a_{K-m}, ∞)` for full-line splines. -/
def rightGlueFrom (a : ℕ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ) : ℕ → ℝ → ℝ
  | 0, t => P K t
  | m + 1, t =>
    let k := K - (m + 1)
    if t < a (k + 1) then P k t else rightGlueFrom a P K m t

private lemma mono_of_step_full {a : ℕ → ℝ} {K : ℕ} (ha : ∀ i < K, a i < a (i + 1)) :
    ∀ {i j : ℕ}, i ≤ j → j ≤ K → a i ≤ a j
  | i, j, hij, hj => by
    induction j, hij using Nat.le_induction with
    | base => exact le_rfl
    | succ l _ ihl => exact (ihl (by omega)).trans (ha l (by omega)).le

lemma rightGlueFrom_deriv_and_val (a : ℕ → ℝ) (P P' : ℕ → ℝ → ℝ) (K : ℕ)
    (ha : ∀ k < K, a k < a (k + 1))
    (hd : ∀ k ≤ K, ∀ t, HasDerivAt (P k) (P' k t) t)
    (hv_match : ∀ k < K, P k (a (k + 1)) = P (k + 1) (a (k + 1)))
    (hd_match : ∀ k < K, P' k (a (k + 1)) = P' (k + 1) (a (k + 1))) :
    ∀ m ≤ K,
      (∀ t, HasDerivAt (rightGlueFrom a P K m) (rightGlueFrom a P' K m t) t) ∧
      rightGlueFrom a P K m (a (K - m)) = P (K - m) (a (K - m)) ∧
      rightGlueFrom a P' K m (a (K - m)) = P' (K - m) (a (K - m)) ∧
      (∀ k, K - m ≤ k → k < K → ∀ t, a k ≤ t → t ≤ a (k + 1) →
        rightGlueFrom a P K m t = P k t ∧ rightGlueFrom a P' K m t = P' k t) ∧
      (∀ t, a K ≤ t → rightGlueFrom a P K m t = P K t ∧ rightGlueFrom a P' K m t = P' K t)
  | 0, _ => by
    dsimp only [rightGlueFrom, Nat.sub_zero]
    refine ⟨hd K le_rfl, rfl, rfl, fun k hk1 hk2 ↦ absurd hk2 (not_lt.2 hk1),
      fun _ _ ↦ ⟨rfl, rfl⟩⟩
  | m + 1, hm => by
    obtain ⟨ih_d, ih_v0, ih_d0, ih_seg, ih_tail⟩ :=
      rightGlueFrom_deriv_and_val a P P' K ha hd hv_match hd_match m (by omega)
    set k0 := K - (m + 1)
    have hk0_lt : k0 < K := by omega
    have hk0_succ : K - m = k0 + 1 := by omega
    rw [hk0_succ] at ih_v0 ih_d0 ih_seg
    have hv_knot : P k0 (a (k0 + 1)) = rightGlueFrom a P K m (a (k0 + 1)) :=
      (hv_match k0 hk0_lt).trans ih_v0.symm
    have hd_knot : P' k0 (a (k0 + 1)) = rightGlueFrom a P' K m (a (k0 + 1)) :=
      (hd_match k0 hk0_lt).trans ih_d0.symm
    have hderiv : ∀ t, HasDerivAt (rightGlueFrom a P K (m + 1))
        (rightGlueFrom a P' K (m + 1) t) t :=
      fun t ↦ hasDerivAt_glue (a (k0 + 1)) (hd k0 hk0_lt.le) ih_d hv_knot hd_knot t
    have hak0 : a k0 < a (k0 + 1) := ha k0 hk0_lt
    have hv_at : rightGlueFrom a P K (m + 1) (a k0) = P k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P k0 (a k0) else _) = _; simp [hak0]
    have hd_at : rightGlueFrom a P' K (m + 1) (a k0) = P' k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P' k0 (a k0) else _) = _; simp [hak0]
    refine ⟨hderiv, hv_at, hd_at, fun k hk_ge hk_lt t hlo hhi ↦ ?_, fun t htK ↦ ?_⟩
    · by_cases hkeq : k = k0
      · subst hkeq
        change ((if t < a (k0 + 1) then P k0 t else rightGlueFrom a P K m t) = P k0 t) ∧
          ((if t < a (k0 + 1) then P' k0 t else rightGlueFrom a P' K m t) = P' k0 t)
        rcases hhi.lt_or_eq with hlt | rfl
        · simp [hlt]
        · simp [hv_knot.symm, hd_knot.symm]
      · have hk_ge' : k0 + 1 ≤ k := by omega
        have hmono : a (k0 + 1) ≤ a k := mono_of_step_full ha hk_ge' hk_lt.le
        have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans hlo)
        change ((if t < a (k0 + 1) then P k0 t else rightGlueFrom a P K m t) = P k t) ∧
          ((if t < a (k0 + 1) then P' k0 t else rightGlueFrom a P' K m t) = P' k t)
        simp only [hnot_lt, ↓reduceIte]
        exact ih_seg k hk_ge' hk_lt t hlo hhi
    · have hmono : a (k0 + 1) ≤ a K := mono_of_step_full ha hk0_lt le_rfl
      have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans htK)
      change ((if t < a (k0 + 1) then P k0 t else rightGlueFrom a P K m t) = P K t) ∧
        ((if t < a (k0 + 1) then P' k0 t else rightGlueFrom a P' K m t) = P' K t)
      simp only [hnot_lt, ↓reduceIte]
      exact ih_tail t htK

/-- Full-line spline gluing `PL` on `(-∞, a_0]`, `P k` on `[a_k, a_{k+1}]` (`k < K`), and
`P K` on `[a_K, ∞)`. -/
def fullLineGlue (a : ℕ → ℝ) (PL : ℝ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ) (t : ℝ) : ℝ :=
  if t < a 0 then PL t else rightGlueFrom a P K K t

lemma fullLineGlue_spec (a : ℕ → ℝ) (PL PL' : ℝ → ℝ) (P P' : ℕ → ℝ → ℝ) (K : ℕ)
    (ha : ∀ k < K, a k < a (k + 1))
    (hdL : ∀ t, HasDerivAt PL (PL' t) t)
    (hd : ∀ k ≤ K, ∀ t, HasDerivAt (P k) (P' k t) t)
    (hvL : PL (a 0) = P 0 (a 0)) (hdL0 : PL' (a 0) = P' 0 (a 0))
    (hv_match : ∀ k < K, P k (a (k + 1)) = P (k + 1) (a (k + 1)))
    (hd_match : ∀ k < K, P' k (a (k + 1)) = P' (k + 1) (a (k + 1)))
    (hbL : ∃ M ≥ 0, ∀ t : ℝ, |PL t| ≤ M * (1 + t ^ 6))
    (hbL' : ∃ M ≥ 0, ∀ t : ℝ, |PL' t| ≤ M * (1 + t ^ 6))
    (hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |P k t| ≤ M * (1 + t ^ 6))
    (hb' : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |P' k t| ≤ M * (1 + t ^ 6)) :
    (∃ M ≥ 0, PolyBoundC1 (fullLineGlue a PL P K) (fullLineGlue a PL' P' K) M 3) ∧
    (∀ t, t ≤ a 0 →
      fullLineGlue a PL P K t = PL t ∧ fullLineGlue a PL' P' K t = PL' t) ∧
    (∀ k < K, ∀ t, a k ≤ t → t ≤ a (k + 1) →
      fullLineGlue a PL P K t = P k t ∧ fullLineGlue a PL' P' K t = P' k t) ∧
    (∀ t, a K ≤ t →
      fullLineGlue a PL P K t = P K t ∧ fullLineGlue a PL' P' K t = P' K t) := by
  obtain ⟨hdR, hv0, hd0, hseg, htail⟩ :=
    rightGlueFrom_deriv_and_val a P P' K ha hd hv_match hd_match K le_rfl
  simp only [Nat.sub_self] at hv0 hd0 hseg
  have hderiv : ∀ t, HasDerivAt (fullLineGlue a PL P K) (fullLineGlue a PL' P' K t) t :=
    fun t ↦ hasDerivAt_glue (a 0) hdL hdR (hvL.trans hv0.symm) (hdL0.trans hd0.symm) t
  have hb_right : ∀ (Q : ℕ → ℝ → ℝ),
      (∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |Q k t| ≤ M * (1 + t ^ 6)) →
      ∀ m ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |rightGlueFrom a Q K m t| ≤ M * (1 + t ^ 6) := by
    intro Q hQ m hm
    induction m with
    | zero => exact hQ K le_rfl
    | succ m ih =>
      obtain ⟨M1, hM1, hb1⟩ := hQ (K - (m + 1)) (by omega)
      obtain ⟨M2, hM2, hb2⟩ := ih (by omega)
      refine ⟨M1 + M2, add_nonneg hM1 hM2, fun t ↦ ?_⟩
      simp only [rightGlueFrom]
      have h1t : 0 ≤ 1 + t ^ 6 := by positivity
      split_ifs
      · exact (hb1 t).trans (mul_le_mul_of_nonneg_right (by linarith) h1t)
      · exact (hb2 t).trans (mul_le_mul_of_nonneg_right (by linarith) h1t)
  obtain ⟨ML, hML, hPL⟩ := hbL
  obtain ⟨ML', hML', hPL'⟩ := hbL'
  obtain ⟨MR, hMR, hPR⟩ := hb_right P hb K le_rfl
  obtain ⟨MR', hMR', hPR'⟩ := hb_right P' hb' K le_rfl
  set Mtot := ML + MR + ML' + MR'
  have hpoly : PolyBoundC1 (fullLineGlue a PL P K) (fullLineGlue a PL' P' K) Mtot 3 := by
    refine ⟨hderiv, by positivity, fun t ↦ ?_, fun t ↦ ?_⟩
    · change |fullLineGlue a PL P K t| ≤ Mtot * (1 + t ^ 6)
      have h1t : 0 ≤ 1 + t ^ 6 := by positivity
      unfold fullLineGlue; split_ifs
      · exact (hPL t).trans (mul_le_mul_of_nonneg_right (by dsimp only [Mtot]; linarith) h1t)
      · exact (hPR t).trans (mul_le_mul_of_nonneg_right (by dsimp only [Mtot]; linarith) h1t)
    · change |fullLineGlue a PL' P' K t| ≤ Mtot * (1 + t ^ 6)
      have h1t : 0 ≤ 1 + t ^ 6 := by positivity
      unfold fullLineGlue; split_ifs
      · exact (hPL' t).trans (mul_le_mul_of_nonneg_right (by dsimp only [Mtot]; linarith) h1t)
      · exact (hPR' t).trans (mul_le_mul_of_nonneg_right (by dsimp only [Mtot]; linarith) h1t)
  refine ⟨⟨Mtot, by positivity, hpoly⟩, fun t ht ↦ ?_, fun k hk t hlo hhi ↦ ?_, fun t htK ↦ ?_⟩
  · unfold fullLineGlue
    rcases ht.lt_or_eq with hlt | rfl
    · simp [hlt]
    · simp [hv0, hvL.symm, hd0, hdL0.symm]
  · unfold fullLineGlue
    have ha0k : a 0 ≤ a k := mono_of_step_full ha (Nat.zero_le k) hk.le
    have hnot : ¬ t < a 0 := not_lt.2 (ha0k.trans hlo)
    simp only [hnot, ↓reduceIte]
    exact hseg k (Nat.zero_le _) hk t hlo hhi
  · unfold fullLineGlue
    have ha0K : a 0 ≤ a K := mono_of_step_full ha (Nat.zero_le K) le_rfl
    have hnot : ¬ t < a 0 := not_lt.2 (ha0K.trans htK)
    simp only [hnot, ↓reduceIte]
    exact htail t htK

/-- **Smooth `Br₀` Stein identity (`Chaos4`)**: for `G₀' = φ₀`,
`E[-4 τ₁ φ₀(F) + 4 F G₀(F)] = 0`. -/
theorem chaos4_smooth_br0 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {G0 φ0 : ℝ → ℝ} {M : ℝ} {k : ℕ} (hg : PolyBoundC1 G0 φ0 M k) :
    Integrable (fun ω ↦ -4 * eval ω (tau1 F) * φ0 (eval ω F) + 4 * eval ω F * G0 (eval ω F))
        (stdGaussian d) ∧
      ∫ ω, (-4 * eval ω (tau1 F) * φ0 (eval ω F) + 4 * eval ω F * G0 (eval ω F))
        ∂(stdGaussian d) = 0 := by
  have hst := hg.chaos4_stein_F hF.eig 1
  have hgam1 : gam F (1 : MvPolynomial (Fin d) ℝ) = 0 := by unfold gam; simp
  simp only [hgam1, map_one, mul_one, map_zero, zero_mul, add_zero] at hst
  have hi : Integrable (fun ω ↦
      -4 * eval ω (tau1 F) * φ0 (eval ω F) + 4 * eval ω F * G0 (eval ω F)) (stdGaussian d) := by
    refine ((hg.integrable' (-4 * tau1 F) F).add (hg.integrable (4 * F) F)).congr
      (Eventually.of_forall fun ω ↦ ?_)
    simp only [Pi.add_apply, map_mul, map_neg, map_ofNat]
  have hneg : ∫ ω, (-4 * eval ω (tau1 F) * φ0 (eval ω F) + 4 * eval ω F * G0 (eval ω F))
        ∂(stdGaussian d)
      = -∫ ω, (4 * eval ω (tau1 F) * φ0 (eval ω F) - 4 * eval ω F * G0 (eval ω F))
        ∂(stdGaussian d) := by
    rw [← integral_neg]
    exact integral_congr_ae (Eventually.of_forall fun _ ↦ by ring)
  rw [hneg, hst, neg_zero]
  exact ⟨hi, rfl⟩

/-- **Smooth `Br_k` Stein identity (`Chaos4`)**: for `ouL J = -m J`, `G' = φ`, `H' = ψ`,
`E[(-4 τ₁ φ(F) + 4 F G(F) + m H(F)) J - (G(F) + ψ(F)) Γ(F, J)] = 0`. -/
theorem chaos4_smooth_brk {d : ℕ} {F J : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {m : ℝ} (houJ : ouL J = -(C m * J))
    {G φ H ψ : ℝ → ℝ} {M1 M2 : ℝ} {k1 k2 : ℕ}
    (hG : PolyBoundC1 G φ M1 k1) (hH : PolyBoundC1 H ψ M2 k2) :
    Integrable (fun ω ↦
        (-4 * eval ω (tau1 F) * φ (eval ω F) + 4 * eval ω F * G (eval ω F) + m * H (eval ω F))
          * eval ω J - (G (eval ω F) + ψ (eval ω F)) * eval ω (gam F J)) (stdGaussian d) ∧
      ∫ ω, ((-4 * eval ω (tau1 F) * φ (eval ω F) + 4 * eval ω F * G (eval ω F) + m * H (eval ω F))
          * eval ω J - (G (eval ω F) + ψ (eval ω F)) * eval ω (gam F J)) ∂(stdGaussian d) = 0 := by
  have hA := hG.chaos4_stein_F hF.eig J
  have hB := hH.stein_ouL F J
  have hiA : Integrable (fun ω ↦
      (4 * eval ω (tau1 F) * φ (eval ω F) - 4 * eval ω F * G (eval ω F)) * eval ω J
        + eval ω (gam F J) * G (eval ω F)) (stdGaussian d) := by
    refine (((hG.integrable' (4 * tau1 F * J) F).sub (hG.integrable (4 * F * J) F)).add
      (hG.integrable (gam F J) F)).congr (Eventually.of_forall fun ω ↦ ?_)
    simp only [Pi.add_apply, Pi.sub_apply, map_mul, map_ofNat]; ring
  have hiB : Integrable (fun ω ↦
      eval ω (gam F J) * ψ (eval ω F) + eval ω (ouL J) * H (eval ω F)) (stdGaussian d) :=
    (hH.integrable' (gam F J) F).add (hH.integrable (ouL J) F)
  have hcongr : ∀ ω : Fin d → ℝ,
      (-4 * eval ω (tau1 F) * φ (eval ω F) + 4 * eval ω F * G (eval ω F) + m * H (eval ω F))
        * eval ω J - (G (eval ω F) + ψ (eval ω F)) * eval ω (gam F J)
      = -(((4 * eval ω (tau1 F) * φ (eval ω F) - 4 * eval ω F * G (eval ω F)) * eval ω J
            + eval ω (gam F J) * G (eval ω F))
          + (eval ω (gam F J) * ψ (eval ω F) + eval ω (ouL J) * H (eval ω F))) := fun ω ↦ by
    rw [houJ]; simp only [map_neg, map_mul, eval_C]; ring
  have hi := (hiA.add hiB).neg.congr (Eventually.of_forall fun ω ↦ (hcongr ω).symm)
  refine ⟨hi, ?_⟩
  rw [integral_congr_ae (Eventually.of_forall hcongr), integral_neg, integral_add hiA hiB,
    hA, hB, add_zero, neg_zero]

/-- **Smooth `Br_{89}` Stein identity (`Chaos4`, `H₉' = +G₈`)**: for `ouL A = -a A`, `ouL B = -b B`,
`G₈' = φ₈`, and `H₉' = +G₈`,
`E[(-4 τ₁ φ₈(F) + 4 F G₈(F) - (a + b) H₉(F)) (A B) + 2 H₉(F) Γ(A, B)] = 0`. -/
theorem chaos4_smooth_br89 {d : ℕ} {F A B : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {a b : ℝ} (hA : ouL A = -(C a * A)) (hB : ouL B = -(C b * B))
    {G8 φ8 H9 : ℝ → ℝ} {M1 M2 : ℝ} {k1 k2 : ℕ}
    (hG8 : PolyBoundC1 G8 φ8 M1 k1) (hH9 : PolyBoundC1 H9 G8 M2 k2) :
    Integrable (fun ω ↦
        (-4 * eval ω (tau1 F) * φ8 (eval ω F) + 4 * eval ω F * G8 (eval ω F)
            - (a + b) * H9 (eval ω F)) * (eval ω A * eval ω B)
          + 2 * H9 (eval ω F) * eval ω (gam A B)) (stdGaussian d) ∧
      ∫ ω, ((-4 * eval ω (tau1 F) * φ8 (eval ω F) + 4 * eval ω F * G8 (eval ω F)
            - (a + b) * H9 (eval ω F)) * (eval ω A * eval ω B)
          + 2 * H9 (eval ω F) * eval ω (gam A B)) ∂(stdGaussian d) = 0 := by
  set Z := A * B
  have houZ := ouL_prod_eigen hA hB
  have hstA := hG8.chaos4_stein_F hF.eig Z
  have hstB := hH9.stein_ouL F Z
  have hiA : Integrable (fun ω ↦
      (4 * eval ω (tau1 F) * φ8 (eval ω F) - 4 * eval ω F * G8 (eval ω F)) * eval ω Z
        + eval ω (gam F Z) * G8 (eval ω F)) (stdGaussian d) := by
    refine (((hG8.integrable' (4 * tau1 F * Z) F).sub (hG8.integrable (4 * F * Z) F)).add
      (hG8.integrable (gam F Z) F)).congr (Eventually.of_forall fun ω ↦ ?_)
    simp only [Pi.add_apply, Pi.sub_apply, map_mul, map_ofNat]; ring
  have hiB : Integrable (fun ω ↦
      eval ω (gam F Z) * G8 (eval ω F) + eval ω (ouL Z) * H9 (eval ω F)) (stdGaussian d) :=
    (hH9.integrable' (gam F Z) F).add (hH9.integrable (ouL Z) F)
  have hcongr : ∀ ω : Fin d → ℝ,
      (-4 * eval ω (tau1 F) * φ8 (eval ω F) + 4 * eval ω F * G8 (eval ω F)
          - (a + b) * H9 (eval ω F)) * (eval ω A * eval ω B)
        + 2 * H9 (eval ω F) * eval ω (gam A B)
      = (eval ω (gam F Z) * G8 (eval ω F) + eval ω (ouL Z) * H9 (eval ω F))
        - ((4 * eval ω (tau1 F) * φ8 (eval ω F) - 4 * eval ω F * G8 (eval ω F)) * eval ω Z
          + eval ω (gam F Z) * G8 (eval ω F)) := fun ω ↦ by
    dsimp only [Z]
    rw [houZ]
    simp only [map_add, map_neg, map_mul, eval_C, map_ofNat]
    ring
  have hi := (hiB.sub hiA).congr (Eventually.of_forall fun ω ↦ (hcongr ω).symm)
  refine ⟨hi, ?_⟩
  rw [integral_congr_ae (Eventually.of_forall hcongr), integral_sub hiB hiA,
    hstB, hstA, sub_zero]

/-! #### Full-line `C¹(ℝ)` spline instantiations (`G₀, G_k, H_k, G₈, H₉`) -/

private lemma getD_eq_of_lt {α : Type*} (l : List α) {k : ℕ} (hk : k < l.length)
    (d₁ d₂ : α) : l.getD k d₁ = l.getD k d₂ := by
  rw [List.getD_eq_getElem _ _ hk, List.getD_eq_getElem _ _ hk]

private lemma map_range_getD {α : Type*} (f : ℕ → α) {d : α} {K m : ℕ} (hm : m < K) :
    ((List.range K).map f).getD m d = f m := by
  rw [List.getD_eq_getElem _ _ (by simp [hm])]
  simp

private lemma prefixSumsAux_length : ∀ (acc : Int) (ds : List Int),
    (prefixSumsAux acc ds).length = ds.length + 1
  | _, [] => rfl
  | acc, _ :: ds => by simp [prefixSumsAux, prefixSumsAux_length _ ds]

private lemma prefixSums_length (ds : List Int) : (prefixSums ds).length = ds.length + 1 :=
  prefixSumsAux_length 0 ds

private lemma prefixSums_getD_zero (ds : List Int) : (prefixSums ds).getD 0 0 = 0 := by
  cases ds <;> rfl

private lemma prefixSumsAux_getD_succ : ∀ (acc : Int) (ds : List Int) (k : ℕ), k < ds.length →
    (prefixSumsAux acc ds).getD (k + 1) 0 = (prefixSumsAux acc ds).getD k 0 + ds.getD k 0
  | acc, d :: ds, 0, _ => by
    cases ds <;> simp [prefixSumsAux]
  | acc, d :: ds, k + 1, hk => by
    simp only [List.length_cons, Nat.succ_lt_succ_iff] at hk
    simpa [prefixSumsAux] using prefixSumsAux_getD_succ (acc + d) ds k hk

private lemma prefixSums_getD_succ {ds : List Int} {k : ℕ} (hk : k < ds.length) :
    (prefixSums ds).getD (k + 1) 0 = (prefixSums ds).getD k 0 + ds.getD k 0 :=
  prefixSumsAux_getD_succ 0 ds k hk

private lemma map_sub_getD (l : List Int) (c : Int) {m : ℕ} (hm : m < l.length) :
    (l.map (fun x ↦ Int.sub x c)).getD m 0 = l.getD m 0 - c := by
  rw [List.getD_eq_getElem _ _ (by simp [hm]), List.getD_eq_getElem _ _ hm]
  simp only [List.getElem_map, int_sub_eq]

private lemma buildG0Knots_step (knots : List Int) (k0 : ℕ) (phi0 b2 b4 : List Int) {K m : ℕ}
    (hm : m < K) :
    (buildG0Knots knots k0 phi0 b2 b4 K).getD (m + 1) 0
      = (buildG0Knots knots k0 phi0 b2 b4 K).getD m 0
        + (knots.getD (m + 1) 0 - knots.getD m 0)
          * (30 * (phi0.getD m 0 + phi0.getD (m + 1) 0) + 10 * b2.getD m 0 + 2 * b4.getD m 0) := by
  unfold buildG0Knots
  set steps := (List.range K).map fun j ↦
    Int.mul (Int.sub (knots.getD (j + 1) 0) (knots.getD j 0))
      (Int.add (Int.add (Int.mul 30 (Int.add (phi0.getD j 0) (phi0.getD (j + 1) 0)))
        (Int.mul 10 (b2.getD j 0))) (Int.mul 2 (b4.getD j 0)))
  have hs_len : steps.length = K := by simp [steps]
  have hraw_len : (prefixSums steps).length = K + 1 := by
    rw [prefixSums_length, hs_len]
  rw [map_sub_getD _ _ (by omega), map_sub_getD _ _ (by omega),
    prefixSums_getD_succ (by omega), map_range_getD _ hm]
  simp only [steps, int_add_eq, int_sub_eq, int_mul_eq]
  ring

private lemma buildCubPrimKnots_length (knots v b2 : List Int) (K : ℕ) :
    (buildCubPrimKnots knots v b2 K).length = K + 1 := by
  simp [buildCubPrimKnots, prefixSums_length]

private lemma buildCubPrimKnots_zero (knots v b2 : List Int) (K : ℕ) :
    (buildCubPrimKnots knots v b2 K).getD 0 0 = 0 :=
  prefixSums_getD_zero _

private lemma buildCubPrimKnots_step (knots v b2 : List Int) {K m : ℕ} (hm : m < K) :
    (buildCubPrimKnots knots v b2 K).getD (m + 1) 0
      = (buildCubPrimKnots knots v b2 K).getD m 0
        + (knots.getD (m + 1) 0 - knots.getD m 0)
          * (6 * (v.getD m 0 + v.getD (m + 1) 0) + 2 * b2.getD m 0) := by
  unfold buildCubPrimKnots
  rw [prefixSums_getD_succ (by simp [hm]), map_range_getD _ hm]
  rfl

private lemma buildH9Knots_length (knots p b2 g8 : List Int) (K : ℕ) :
    (buildH9Knots knots p b2 g8 K).length = K + 1 := by
  simp [buildH9Knots, prefixSums_length]

private lemma buildH9Knots_zero (knots p b2 g8 : List Int) (K : ℕ) :
    (buildH9Knots knots p b2 g8 K).getD 0 0 = 0 :=
  prefixSums_getD_zero _

private lemma buildH9Knots_step (knots p b2 g8 : List Int) {K m : ℕ} (hm : m < K) :
    (buildH9Knots knots p b2 g8 K).getD (m + 1) 0
      = (buildH9Knots knots p b2 g8 K).getD m 0
        + ((knots.getD (m + 1) 0 - knots.getD m 0) * g8.getD m 0
          + (knots.getD (m + 1) 0 - knots.getD m 0) * (knots.getD (m + 1) 0 - knots.getD m 0)
            * (4 * p.getD m 0 + 2 * p.getD (m + 1) 0 + b2.getD m 0)) := by
  unfold buildH9Knots
  rw [prefixSums_getD_succ (by simp [hm]), map_range_getD _ hm]
  rfl

/-- Real knot coordinate `knots[k] / D` for integer denominator `D > 0`. -/
def knotValD (D : Int) (knots : List Int) (k : ℕ) : ℝ :=
  (knots.getD k 0 : ℝ) / (D : ℝ)

def g0PieceL (D : Int) (knots phi0 g0Knots : List Int) (t : ℝ) : ℝ :=
  (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
    * evalInt [g0Knots.getD 0 0, -240 * D * phi0.getD 0 0] ((t - knotValD D knots 0) / (-4))

def phi0PieceL (phi0 : List Int) (_ : ℝ) : ℝ :=
  (1 / (fourthParamScale : ℝ)) * evalInt [phi0.getD 0 0] 0

def g0PieceSeg (D : Int) (knots phi0 b2 b3 b4 g0Knots : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  if k < K then
    (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
      * evalInt (g0PolyW (g0Knots.getD k 0) (knots.getD (k + 1) 0 - knots.getD k 0)
          (phi0.getD k 0) (phi0.getD (k + 1) 0) (b2.getD k 0) (b3.getD k 0) (b4.getD k 0))
        ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
  else
    (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
      * evalInt [g0Knots.getD K 0, 240 * D * phi0.getD K 0] ((t - knotValD D knots K) / 4)

def phi0PieceSeg (D : Int) (knots phi0 b2 b3 b4 : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  if k < K then
    (1 / (fourthParamScale : ℝ))
      * evalInt (pBubbleW (phi0.getD k 0) (phi0.getD (k + 1) 0)
          (b2.getD k 0) (b3.getD k 0) (b4.getD k 0))
        ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
  else
    (1 / (fourthParamScale : ℝ)) * evalInt [phi0.getD K 0] 0

def g0FullSpline (D : Int) (knots : List Int) (K : ℕ) (phi0 b2 b3 b4 g0Knots : List Int) :
    ℝ → ℝ :=
  fullLineGlue (knotValD D knots) (g0PieceL D knots phi0 g0Knots)
    (g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K) K

def phi0FullSpline (D : Int) (knots : List Int) (K : ℕ) (phi0 b2 b3 b4 : List Int) : ℝ → ℝ :=
  fullLineGlue (knotValD D knots) (phi0PieceL phi0) (phi0PieceSeg D knots phi0 b2 b3 b4 K) K

lemma g0FullSpline_spec {D : Int} (hD : 0 < D) (knots : List Int) (k0 K : ℕ)
    (phi0 b2 b3 b4 : List Int)
    (ha : ∀ k < K, knotValD D knots k < knotValD D knots (k + 1)) :
    let g0Knots := buildG0Knots knots k0 phi0 b2 b4 K
    (∃ M ≥ 0, PolyBoundC1 (g0FullSpline D knots K phi0 b2 b3 b4 g0Knots)
        (phi0FullSpline D knots K phi0 b2 b3 b4) M 3) ∧
    (∀ t, t ≤ knotValD D knots 0 →
      g0FullSpline D knots K phi0 b2 b3 b4 g0Knots t = g0PieceL D knots phi0 g0Knots t ∧
        phi0FullSpline D knots K phi0 b2 b3 b4 t = (phi0.getD 0 0 : ℝ) / (fourthParamScale : ℝ)) ∧
    (∀ k < K, ∀ t, knotValD D knots k ≤ t → t ≤ knotValD D knots (k + 1) →
      g0FullSpline D knots K phi0 b2 b3 b4 g0Knots t
          = g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K k t ∧
        phi0FullSpline D knots K phi0 b2 b3 b4 t = phi0PieceSeg D knots phi0 b2 b3 b4 K k t) ∧
    (∀ t, knotValD D knots K ≤ t →
      g0FullSpline D knots K phi0 b2 b3 b4 g0Knots t
          = g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K K t ∧
        phi0FullSpline D knots K phi0 b2 b3 b4 t
          = (phi0.getD K 0 : ℝ) / (fourthParamScale : ℝ)) := by
  intro g0Knots
  have hDR : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hSR : (0 : ℝ) < (fourthParamScale : ℝ) := by unfold fourthParamScale; norm_num
  have hdL : ∀ t, HasDerivAt (g0PieceL D knots phi0 g0Knots) (phi0PieceL phi0 t) t := fun t ↦ by
    have h := hasDerivAt_scaled_deg5 (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
      (g0Knots.getD 0 0) (-240 * D * phi0.getD 0 0) 0 0 0 0 (knotValD D knots 0) (-4)
      (by norm_num) t
    refine (h.congr_of_eventuallyEq (Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
    · simp [g0PieceL, evalInt]
    · simp only [phi0PieceL, evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_neg, Int.cast_ofNat]
      field_simp [hDR.ne', hSR.ne']; ring
  have hd : ∀ k ≤ K, ∀ t, HasDerivAt (g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K k)
      (phi0PieceSeg D knots phi0 b2 b3 b4 K k t) t := fun k hk t ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hlt)).ne'
      let dm : Int := knots.getD (k + 1) 0 - knots.getD k 0
      have hdm : knotValD D knots (k + 1) - knotValD D knots k = (dm : ℝ) / (D : ℝ) := by
        dsimp only [dm]; unfold knotValD; push_cast; ring
      have hdm_ne : (dm : ℝ) ≠ 0 := by
        intro hz; rw [hz, zero_div] at hdm; exact hh hdm
      have h := hasDerivAt_scaled_deg5 (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (g0Knots.getD k 0) (60 * dm * phi0.getD k 0)
        (30 * dm * (phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0 - b3.getD k 0))
        (20 * dm * (-b2.getD k 0 + 3 * b3.getD k 0 + b4.getD k 0))
        (-30 * dm * (b3.getD k 0 + b4.getD k 0))
        (12 * dm * b4.getD k 0)
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k) hh t
      refine (h.congr_of_eventuallyEq (Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [g0PieceSeg, g0PolyW, dm]; simp only [hlt, ↓reduceIte]; rfl
      · dsimp only [phi0PieceSeg, pBubbleW]
        simp only [hlt, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil]
        rw [hdm]; dsimp only [dm] at hdm_ne ⊢; push_cast at hdm_ne ⊢
        field_simp [hDR.ne', hSR.ne', hdm_ne]; ring
    · subst k
      have h := hasDerivAt_scaled_deg5 (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (g0Knots.getD K 0) (240 * D * phi0.getD K 0) 0 0 0 0 (knotValD D knots K) 4
        (by norm_num) t
      refine (h.congr_of_eventuallyEq (Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [g0PieceSeg]; simp [evalInt]
      · dsimp only [phi0PieceSeg]; simp only [lt_irrefl, ↓reduceIte, evalInt_cons, evalInt_nil,
          Int.cast_mul, Int.cast_ofNat]
        field_simp [hDR.ne', hSR.ne']; ring
  have hvL : g0PieceL D knots phi0 g0Knots (knotValD D knots 0)
      = g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K 0 (knotValD D knots 0) := by
    by_cases h0K : 0 < K
    · dsimp only [g0PieceL, g0PieceSeg, g0PolyW]; simp [h0K, evalInt]
    · have hK0 : K = 0 := by omega
      subst hK0; dsimp only [g0PieceL, g0PieceSeg]; simp [evalInt]
  have hdL0 : phi0PieceL phi0 (knotValD D knots 0)
      = phi0PieceSeg D knots phi0 b2 b3 b4 K 0 (knotValD D knots 0) := by
    by_cases h0K : 0 < K
    · dsimp only [phi0PieceL, phi0PieceSeg, pBubbleW]; simp [h0K, evalInt]
    · have hK0 : K = 0 := by omega
      subst hK0; dsimp only [phi0PieceL, phi0PieceSeg]; simp [evalInt]
  have hv_match : ∀ k < K,
      g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K k (knotValD D knots (k + 1))
        = g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    have hstep := buildG0Knots_step knots k0 phi0 b2 b4 hk
    change g0Knots.getD (k + 1) 0 = _ at hstep
    dsimp only [g0PieceSeg, g0PolyW]
    simp only [hk, ↓reduceIte, div_self hh]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, hstep, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      simp only [lt_irrefl, ↓reduceIte, sub_self, zero_div, hstep, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
  have hd_match : ∀ k < K,
      phi0PieceSeg D knots phi0 b2 b3 b4 K k (knotValD D knots (k + 1))
        = phi0PieceSeg D knots phi0 b2 b3 b4 K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    dsimp only [phi0PieceSeg, pBubbleW]
    simp only [hk, ↓reduceIte, div_self hh]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      simp only [lt_irrefl, ↓reduceIte, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
  have hbL : ∃ M ≥ 0, ∀ t, |g0PieceL D knots phi0 g0Knots t| ≤ M * (1 + t ^ 6) := by
    obtain ⟨M, hM, hb⟩ := evalInt_deg5_bound (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
      (g0Knots.getD 0 0) (-240 * D * phi0.getD 0 0) 0 0 0 0 (knotValD D knots 0) (-4) (by norm_num)
    exact ⟨M, hM, fun t ↦ by dsimp only [g0PieceL]; simpa [evalInt] using hb t⟩
  have hbL' : ∃ M ≥ 0, ∀ t, |phi0PieceL phi0 t| ≤ M * (1 + t ^ 6) := by
    obtain ⟨M, hM, hb⟩ := evalInt_deg5_bound (1 / (fourthParamScale : ℝ))
      (phi0.getD 0 0) 0 0 0 0 0 0 1 (by norm_num)
    exact ⟨M, hM, fun t ↦ by dsimp only [phi0PieceL]; simpa [evalInt] using hb t⟩
  have hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · let dm := knots.getD (k + 1) 0 - knots.getD k 0
      obtain ⟨M, hM, hb0⟩ := evalInt_deg5_bound (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (g0Knots.getD k 0) (60 * dm * phi0.getD k 0)
        (30 * dm * (phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0 - b3.getD k 0))
        (20 * dm * (-b2.getD k 0 + 3 * b3.getD k 0 + b4.getD k 0))
        (-30 * dm * (b3.getD k 0 + b4.getD k 0))
        (12 * dm * b4.getD k 0)
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [g0PieceSeg, g0PolyW]; simp only [hlt, ↓reduceIte]
      exact hb0 t
    · subst k
      obtain ⟨M, hM, hb0⟩ := evalInt_deg5_bound (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (g0Knots.getD K 0) (240 * D * phi0.getD K 0) 0 0 0 0 (knotValD D knots K) 4 (by norm_num)
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [g0PieceSeg]; simpa [evalInt] using hb0 t
  have hb' : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |phi0PieceSeg D knots phi0 b2 b3 b4 K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · obtain ⟨M, hM, hb0⟩ := evalInt_deg5_bound (1 / (fourthParamScale : ℝ))
        (phi0.getD k 0) (phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0 - b3.getD k 0)
        (-b2.getD k 0 + 3 * b3.getD k 0 + b4.getD k 0)
        (-2 * b3.getD k 0 - 2 * b4.getD k 0) (b4.getD k 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [phi0PieceSeg]; simp only [hlt, ↓reduceIte]
      have hev : evalInt (pBubbleW (phi0.getD k 0) (phi0.getD (k + 1) 0)
            (b2.getD k 0) (b3.getD k 0) (b4.getD k 0))
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
          = evalInt [phi0.getD k 0,
            phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0 - b3.getD k 0,
            -b2.getD k 0 + 3 * b3.getD k 0 + b4.getD k 0,
            -2 * b3.getD k 0 - 2 * b4.getD k 0, b4.getD k 0, 0]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k)) := by
        simp only [pBubbleW, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil, Int.cast_zero, mul_zero, add_zero]
      rw [hev]; exact hb0 t
    · subst k
      obtain ⟨M, hM, hb0⟩ := evalInt_deg5_bound (1 / (fourthParamScale : ℝ))
        (phi0.getD K 0) 0 0 0 0 0 0 1 (by norm_num)
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [phi0PieceSeg]; simpa [evalInt] using hb0 t
  obtain ⟨hpoly, hleft, hseg, hright⟩ := fullLineGlue_spec (knotValD D knots)
    (g0PieceL D knots phi0 g0Knots) (phi0PieceL phi0)
    (g0PieceSeg D knots phi0 b2 b3 b4 g0Knots K) (phi0PieceSeg D knots phi0 b2 b3 b4 K) K
    ha hdL hd hvL hdL0 hv_match hd_match hbL hbL' hb hb'
  refine ⟨hpoly, fun t ht ↦ ?_, hseg, fun t ht ↦ ?_⟩
  · obtain ⟨h1, h2⟩ := hleft t ht
    exact ⟨h1, h2.trans (by simp [phi0PieceL, evalInt]; ring)⟩
  · obtain ⟨h1, h2⟩ := hright t ht
    exact ⟨h1, h2.trans (by simp [phi0PieceSeg, evalInt]; ring)⟩

def cubPrimPieceSeg (D : Int) (knots v b2 b3 gKnots : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  if k < K then
    (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ)))
      * evalInt (cubPrimW (gKnots.getD k 0) (knots.getD (k + 1) 0 - knots.getD k 0)
          (v.getD k 0) (v.getD (k + 1) 0) (b2.getD k 0) (b3.getD k 0))
        ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
  else 0

def cubBubblePieceSeg (D : Int) (knots v b2 b3 : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  if k < K then
    (1 / (fourthParamScale : ℝ))
      * evalInt (pBubbleW (v.getD k 0) (v.getD (k + 1) 0) (b2.getD k 0) (b3.getD k 0) 0)
        ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
  else 0

def cubPrimFullSpline (D : Int) (knots : List Int) (K : ℕ) (v b2 b3 gKnots : List Int) :
    ℝ → ℝ :=
  fullLineGlue (knotValD D knots) (fun _ ↦ 0) (cubPrimPieceSeg D knots v b2 b3 gKnots K) K

def cubBubbleFullSpline (D : Int) (knots : List Int) (K : ℕ) (v b2 b3 : List Int) : ℝ → ℝ :=
  fullLineGlue (knotValD D knots) (fun _ ↦ 0) (cubBubblePieceSeg D knots v b2 b3 K) K

lemma cubPrimFullSpline_spec {D : Int} (hD : 0 < D) (knots : List Int) {K : ℕ} (hK : 0 < K)
    (v b2 b3 : List Int)
    (ha : ∀ k < K, knotValD D knots k < knotValD D knots (k + 1))
    (hv0 : v.getD 0 0 = 0) (hvK : v.getD K 0 = 0)
    (hgK : (buildCubPrimKnots knots v b2 K).getD K 0 = 0) :
    let gKnots := buildCubPrimKnots knots v b2 K
    (∃ M ≥ 0, PolyBoundC1 (cubPrimFullSpline D knots K v b2 b3 gKnots)
        (cubBubbleFullSpline D knots K v b2 b3) M 3) ∧
    (∀ t, t ≤ knotValD D knots 0 →
      cubPrimFullSpline D knots K v b2 b3 gKnots t = 0 ∧
        cubBubbleFullSpline D knots K v b2 b3 t = 0) ∧
    (∀ k < K, ∀ t, knotValD D knots k ≤ t → t ≤ knotValD D knots (k + 1) →
      cubPrimFullSpline D knots K v b2 b3 gKnots t = cubPrimPieceSeg D knots v b2 b3 gKnots K k t ∧
        cubBubbleFullSpline D knots K v b2 b3 t = cubBubblePieceSeg D knots v b2 b3 K k t) ∧
    (∀ t, knotValD D knots K ≤ t →
      cubPrimFullSpline D knots K v b2 b3 gKnots t = 0 ∧
        cubBubbleFullSpline D knots K v b2 b3 t = 0) := by
  intro gKnots
  have hDR : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hSR : (0 : ℝ) < (fourthParamScale : ℝ) := by unfold fourthParamScale; norm_num
  have hg0 : gKnots.getD 0 0 = 0 := buildCubPrimKnots_zero knots v b2 K
  have hd : ∀ k ≤ K, ∀ t, HasDerivAt (cubPrimPieceSeg D knots v b2 b3 gKnots K k)
      (cubBubblePieceSeg D knots v b2 b3 K k t) t := fun k hk t ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hlt)).ne'
      let dm : Int := knots.getD (k + 1) 0 - knots.getD k 0
      have hdm : knotValD D knots (k + 1) - knotValD D knots k = (dm : ℝ) / (D : ℝ) := by
        dsimp only [dm]; unfold knotValD; push_cast; ring
      have hdm_ne : (dm : ℝ) ≠ 0 := by
        intro hz; rw [hz, zero_div] at hdm; exact hh hdm
      have h := hasDerivAt_scaled_deg5 (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (gKnots.getD k 0) (12 * dm * v.getD k 0)
        (6 * dm * (v.getD (k + 1) 0 - v.getD k 0 + b2.getD k 0 - b3.getD k 0))
        (4 * dm * (-b2.getD k 0 + 3 * b3.getD k 0))
        (-6 * dm * b3.getD k 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k) hh t
      refine (h.congr_of_eventuallyEq (Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [cubPrimPieceSeg, cubPrimW, dm]
        simp only [hlt, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil]
        push_cast; ring
      · dsimp only [cubBubblePieceSeg, pBubbleW]
        simp only [hlt, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil]
        rw [hdm]; dsimp only [dm] at hdm_ne ⊢; push_cast at hdm_ne ⊢
        field_simp [hDR.ne', hSR.ne', hdm_ne]; ring
    · subst k
      have hc : cubPrimPieceSeg D knots v b2 b3 gKnots K K = fun _ ↦ 0 := by
        ext y; simp [cubPrimPieceSeg]
      rw [hc]
      simpa [cubBubblePieceSeg] using hasDerivAt_const t (0 : ℝ)
  have hvL : (0 : ℝ) = cubPrimPieceSeg D knots v b2 b3 gKnots K 0 (knotValD D knots 0) := by
    dsimp only [cubPrimPieceSeg, cubPrimW]
    rw [hg0]
    simp [hK, evalInt]
  have hdL0 : (0 : ℝ) = cubBubblePieceSeg D knots v b2 b3 K 0 (knotValD D knots 0) := by
    dsimp only [cubBubblePieceSeg, pBubbleW]
    rw [hv0]
    simp [hK, evalInt]
  have hv_match : ∀ k < K,
      cubPrimPieceSeg D knots v b2 b3 gKnots K k (knotValD D knots (k + 1))
        = cubPrimPieceSeg D knots v b2 b3 gKnots K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    have hstep := buildCubPrimKnots_step knots v b2 hk
    change gKnots.getD (k + 1) 0 = _ at hstep
    dsimp only [cubPrimPieceSeg, cubPrimW]
    simp only [hk, ↓reduceIte, div_self hh]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, hstep, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      have hstep0 : gKnots.getD k 0
          + (knots.getD (k + 1) 0 - knots.getD k 0)
            * (6 * (v.getD k 0 + v.getD (k + 1) 0) + 2 * b2.getD k 0) = 0 :=
        hstep.symm.trans hgK
      have hstepR : ((gKnots.getD k 0 : ℝ)
          + ((knots.getD (k + 1) 0 - knots.getD k 0 : Int) : ℝ)
            * (6 * ((v.getD k 0 : ℝ) + (v.getD (k + 1) 0 : ℝ)) + 2 * (b2.getD k 0 : ℝ))) = 0 := by
        exact_mod_cast hstep0
      simp only [lt_irrefl, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
        evalInt_cons, evalInt_nil]
      push_cast at hstepR ⊢
      linear_combination (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ))) * hstepR
  have hd_match : ∀ k < K,
      cubBubblePieceSeg D knots v b2 b3 K k (knotValD D knots (k + 1))
        = cubBubblePieceSeg D knots v b2 b3 K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    dsimp only [cubBubblePieceSeg, pBubbleW]
    simp only [hk, ↓reduceIte, div_self hh]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      rw [hvK]
      simp only [lt_irrefl, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
        evalInt_cons, evalInt_nil]
      push_cast; ring
  have hb0_const : ∃ M ≥ 0, ∀ t : ℝ, |(0 : ℝ)| ≤ M * (1 + t ^ 6) :=
    ⟨0, le_rfl, fun _ ↦ by simp⟩
  have hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |cubPrimPieceSeg D knots v b2 b3 gKnots K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · let dm := knots.getD (k + 1) 0 - knots.getD k 0
      obtain ⟨M, hM, hb1⟩ := evalInt_deg5_bound (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (gKnots.getD k 0) (12 * dm * v.getD k 0)
        (6 * dm * (v.getD (k + 1) 0 - v.getD k 0 + b2.getD k 0 - b3.getD k 0))
        (4 * dm * (-b2.getD k 0 + 3 * b3.getD k 0))
        (-6 * dm * b3.getD k 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [cubPrimPieceSeg, cubPrimW]; simp only [hlt, ↓reduceIte]
      have hev : evalInt [gKnots.getD k 0, Int.mul (Int.mul 12 dm) (v.getD k 0),
            Int.mul (Int.mul 6 dm) (Int.sub (Int.add (Int.sub (v.getD (k + 1) 0) (v.getD k 0))
              (b2.getD k 0)) (b3.getD k 0)),
            Int.mul (Int.mul 4 dm) (Int.add (Int.neg (b2.getD k 0)) (Int.mul 3 (b3.getD k 0))),
            Int.mul (Int.mul (-6) dm) (b3.getD k 0)]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
          = evalInt [gKnots.getD k 0, 12 * dm * v.getD k 0,
            6 * dm * (v.getD (k + 1) 0 - v.getD k 0 + b2.getD k 0 - b3.getD k 0),
            4 * dm * (-b2.getD k 0 + 3 * b3.getD k 0), -6 * dm * b3.getD k 0, 0]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k)) := by
        simp only [evalInt_cons, evalInt_nil, Int.cast_zero, mul_zero, add_zero]; rfl
      rw [hev]; exact hb1 t
    · subst k; exact ⟨0, le_rfl, fun _ ↦ by simp [cubPrimPieceSeg]⟩
  have hb' : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |cubBubblePieceSeg D knots v b2 b3 K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · obtain ⟨M, hM, hb1⟩ := evalInt_deg5_bound (1 / (fourthParamScale : ℝ))
        (v.getD k 0) (v.getD (k + 1) 0 - v.getD k 0 + b2.getD k 0 - b3.getD k 0)
        (-b2.getD k 0 + 3 * b3.getD k 0 + 0) (-2 * b3.getD k 0 - 2 * 0) 0 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [cubBubblePieceSeg]; simp only [hlt, ↓reduceIte]
      have hev : evalInt (pBubbleW (v.getD k 0) (v.getD (k + 1) 0) (b2.getD k 0) (b3.getD k 0) 0)
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
          = evalInt [v.getD k 0, v.getD (k + 1) 0 - v.getD k 0 + b2.getD k 0 - b3.getD k 0,
            -b2.getD k 0 + 3 * b3.getD k 0 + 0, -2 * b3.getD k 0 - 2 * 0, 0, 0]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k)) := by
        simp only [pBubbleW, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil, Int.cast_zero, mul_zero, add_zero]
      rw [hev]; exact hb1 t
    · subst k; exact ⟨0, le_rfl, fun _ ↦ by simp [cubBubblePieceSeg]⟩
  obtain ⟨hpoly, hleft, hseg, hright⟩ := fullLineGlue_spec (knotValD D knots)
    (fun _ ↦ 0) (fun _ ↦ 0)
    (cubPrimPieceSeg D knots v b2 b3 gKnots K) (cubBubblePieceSeg D knots v b2 b3 K) K
    ha (fun t ↦ hasDerivAt_const t 0) hd hvL hdL0 hv_match hd_match hb0_const hb0_const hb hb'
  refine ⟨hpoly, hleft, hseg, fun t ht ↦ ?_⟩
  obtain ⟨h1, h2⟩ := hright t ht
  exact ⟨h1.trans (by simp [cubPrimPieceSeg]), h2.trans (by simp [cubBubblePieceSeg])⟩

def h9PieceSeg (D : Int) (knots p b2 g8Knots h9Knots : List Int) (K k : ℕ) (t : ℝ) : ℝ :=
  if k < K then
    (1 / ((12 * (D : ℝ) * (D : ℝ)) * (fourthParamScale : ℝ)))
      * evalInt (h9PolyW (h9Knots.getD k 0) (g8Knots.getD k 0)
          (knots.getD (k + 1) 0 - knots.getD k 0) (p.getD k 0) (p.getD (k + 1) 0) (b2.getD k 0))
        ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
  else 0

def h9FullSpline (D : Int) (knots : List Int) (K : ℕ) (p b2 g8Knots h9Knots : List Int) :
    ℝ → ℝ :=
  fullLineGlue (knotValD D knots) (fun _ ↦ 0) (h9PieceSeg D knots p b2 g8Knots h9Knots K) K

lemma h9FullSpline_spec {D : Int} (hD : 0 < D) (knots : List Int) {K : ℕ} (hK : 0 < K)
    (p b2 : List Int)
    (ha : ∀ k < K, knotValD D knots k < knotValD D knots (k + 1))
    (hgK : (buildCubPrimKnots knots p b2 K).getD K 0 = 0)
    (hhK : (buildH9Knots knots p b2 (buildCubPrimKnots knots p b2 K) K).getD K 0 = 0) :
    let g8Knots := buildCubPrimKnots knots p b2 K
    let h9Knots := buildH9Knots knots p b2 g8Knots K
    (∃ M ≥ 0, PolyBoundC1 (h9FullSpline D knots K p b2 g8Knots h9Knots)
        (cubPrimFullSpline D knots K p b2 [] g8Knots) M 3) ∧
    (∀ t, t ≤ knotValD D knots 0 → h9FullSpline D knots K p b2 g8Knots h9Knots t = 0) ∧
    (∀ k < K, ∀ t, knotValD D knots k ≤ t → t ≤ knotValD D knots (k + 1) →
      h9FullSpline D knots K p b2 g8Knots h9Knots t
        = h9PieceSeg D knots p b2 g8Knots h9Knots K k t) ∧
    (∀ t, knotValD D knots K ≤ t → h9FullSpline D knots K p b2 g8Knots h9Knots t = 0) := by
  intro g8Knots h9Knots
  have hDR : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hSR : (0 : ℝ) < (fourthParamScale : ℝ) := by unfold fourthParamScale; norm_num
  have hg0 : g8Knots.getD 0 0 = 0 := buildCubPrimKnots_zero knots p b2 K
  have hh0 : h9Knots.getD 0 0 = 0 := buildH9Knots_zero knots p b2 g8Knots K
  have hd : ∀ k ≤ K, ∀ t, HasDerivAt (h9PieceSeg D knots p b2 g8Knots h9Knots K k)
      (cubPrimPieceSeg D knots p b2 [] g8Knots K k t) t := fun k hk t ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hlt)).ne'
      let dm : Int := knots.getD (k + 1) 0 - knots.getD k 0
      have hdm : knotValD D knots (k + 1) - knotValD D knots k = (dm : ℝ) / (D : ℝ) := by
        dsimp only [dm]; unfold knotValD; push_cast; ring
      have hdm_ne : (dm : ℝ) ≠ 0 := by
        intro hz; rw [hz, zero_div] at hdm; exact hh hdm
      have h := hasDerivAt_scaled_deg5 (1 / ((12 * (D : ℝ) * (D : ℝ)) * (fourthParamScale : ℝ)))
        (h9Knots.getD k 0) (dm * g8Knots.getD k 0)
        (6 * (dm * dm) * p.getD k 0)
        (2 * (dm * dm) * (p.getD (k + 1) 0 - p.getD k 0 + b2.getD k 0))
        (-(dm * dm) * b2.getD k 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k) hh t
      refine (h.congr_of_eventuallyEq (Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [h9PieceSeg, h9PolyW, dm]
        simp only [hlt, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil]
        push_cast; ring
      · dsimp only [cubPrimPieceSeg, cubPrimW]
        simp only [hlt, ↓reduceIte, List.getD_nil, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil]
        rw [hdm]; dsimp only [dm] at hdm_ne ⊢; push_cast at hdm_ne ⊢
        field_simp [hDR.ne', hSR.ne', hdm_ne]; ring
    · subst k
      have hc : h9PieceSeg D knots p b2 g8Knots h9Knots K K = fun _ ↦ 0 := by
        ext y; simp [h9PieceSeg]
      rw [hc]
      simpa [cubPrimPieceSeg] using hasDerivAt_const t (0 : ℝ)
  have hvL : (0 : ℝ) = h9PieceSeg D knots p b2 g8Knots h9Knots K 0 (knotValD D knots 0) := by
    dsimp only [h9PieceSeg, h9PolyW]
    rw [hh0]
    simp [hK, evalInt]
  have hdL0 : (0 : ℝ) = cubPrimPieceSeg D knots p b2 [] g8Knots K 0 (knotValD D knots 0) := by
    dsimp only [cubPrimPieceSeg, cubPrimW]
    rw [hg0]
    simp [hK, evalInt]
  have hv_match : ∀ k < K,
      h9PieceSeg D knots p b2 g8Knots h9Knots K k (knotValD D knots (k + 1))
        = h9PieceSeg D knots p b2 g8Knots h9Knots K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    have hstep := buildH9Knots_step knots p b2 g8Knots hk
    change h9Knots.getD (k + 1) 0 = _ at hstep
    dsimp only [h9PieceSeg, h9PolyW]
    simp only [hk, ↓reduceIte, div_self hh]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, hstep, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      have hstep0 := hstep.symm.trans hhK
      have hstepR : ((h9Knots.getD k 0 : ℝ)
          + (((knots.getD (k + 1) 0 - knots.getD k 0 : Int) : ℝ) * (g8Knots.getD k 0 : ℝ)
            + ((knots.getD (k + 1) 0 - knots.getD k 0 : Int) : ℝ)
              * ((knots.getD (k + 1) 0 - knots.getD k 0 : Int) : ℝ)
              * (4 * (p.getD k 0 : ℝ) + 2 * (p.getD (k + 1) 0 : ℝ) + (b2.getD k 0 : ℝ)))) = 0 := by
        exact_mod_cast hstep0
      simp only [lt_irrefl, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
        evalInt_cons, evalInt_nil]
      push_cast at hstepR ⊢
      linear_combination (1 / ((12 * (D : ℝ) * (D : ℝ)) * (fourthParamScale : ℝ))) * hstepR
  have hd_match : ∀ k < K,
      cubPrimPieceSeg D knots p b2 [] g8Knots K k (knotValD D knots (k + 1))
        = cubPrimPieceSeg D knots p b2 [] g8Knots K (k + 1) (knotValD D knots (k + 1)) := by
    intro k hk
    have hh : knotValD D knots (k + 1) - knotValD D knots k ≠ 0 := (sub_pos.2 (ha k hk)).ne'
    have hstep := buildCubPrimKnots_step knots p b2 hk
    change g8Knots.getD (k + 1) 0 = _ at hstep
    dsimp only [cubPrimPieceSeg, cubPrimW]
    simp only [hk, ↓reduceIte, div_self hh, List.getD_nil]
    by_cases hk1 : k + 1 < K
    · simp only [hk1, ↓reduceIte, sub_self, zero_div, hstep, int_add_eq, int_sub_eq,
        int_mul_eq, int_neg_eq, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hkK : k + 1 = K := by omega
      subst K
      have hstep0 := hstep.symm.trans hgK
      have hstepR : ((g8Knots.getD k 0 : ℝ)
          + ((knots.getD (k + 1) 0 - knots.getD k 0 : Int) : ℝ)
            * (6 * ((p.getD k 0 : ℝ) + (p.getD (k + 1) 0 : ℝ)) + 2 * (b2.getD k 0 : ℝ))) = 0 := by
        exact_mod_cast hstep0
      simp only [lt_irrefl, ↓reduceIte, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
        evalInt_cons, evalInt_nil]
      push_cast at hstepR ⊢
      linear_combination (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ))) * hstepR
  have hb0_const : ∃ M ≥ 0, ∀ t : ℝ, |(0 : ℝ)| ≤ M * (1 + t ^ 6) :=
    ⟨0, le_rfl, fun _ ↦ by simp⟩
  have hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |h9PieceSeg D knots p b2 g8Knots h9Knots K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · let dm := knots.getD (k + 1) 0 - knots.getD k 0
      obtain ⟨M, hM, hb1⟩ :=
        evalInt_deg5_bound (1 / ((12 * (D : ℝ) * (D : ℝ)) * (fourthParamScale : ℝ)))
        (h9Knots.getD k 0) (dm * g8Knots.getD k 0)
        (6 * (dm * dm) * p.getD k 0)
        (2 * (dm * dm) * (p.getD (k + 1) 0 - p.getD k 0 + b2.getD k 0))
        (-(dm * dm) * b2.getD k 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [h9PieceSeg]; simp only [hlt, ↓reduceIte]
      have hev : evalInt (h9PolyW (h9Knots.getD k 0) (g8Knots.getD k 0) dm
            (p.getD k 0) (p.getD (k + 1) 0) (b2.getD k 0))
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
          = evalInt [h9Knots.getD k 0, dm * g8Knots.getD k 0,
            6 * (dm * dm) * p.getD k 0,
            2 * (dm * dm) * (p.getD (k + 1) 0 - p.getD k 0 + b2.getD k 0),
            -(dm * dm) * b2.getD k 0, 0]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k)) := by
        simp only [h9PolyW, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil, Int.cast_zero, mul_zero, add_zero]
      rw [hev]; exact hb1 t
    · subst k; exact ⟨0, le_rfl, fun _ ↦ by simp [h9PieceSeg]⟩
  have hb' : ∀ k ≤ K, ∃ M ≥ 0, ∀ t,
      |cubPrimPieceSeg D knots p b2 [] g8Knots K k t| ≤ M * (1 + t ^ 6) := fun k hk ↦ by
    rcases hk.lt_or_eq with hlt | heq
    · let dm := knots.getD (k + 1) 0 - knots.getD k 0
      obtain ⟨M, hM, hb1⟩ := evalInt_deg5_bound (1 / ((12 * (D : ℝ)) * (fourthParamScale : ℝ)))
        (g8Knots.getD k 0) (12 * dm * p.getD k 0)
        (6 * dm * (p.getD (k + 1) 0 - p.getD k 0 + b2.getD k 0 - 0))
        (4 * dm * (-b2.getD k 0 + 3 * 0)) (-6 * dm * 0) 0
        (knotValD D knots k) (knotValD D knots (k + 1) - knotValD D knots k)
        (sub_pos.2 (ha k hlt)).ne'
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [cubPrimPieceSeg]; simp only [hlt, ↓reduceIte, List.getD_nil]
      have hev : evalInt (cubPrimW (g8Knots.getD k 0) dm (p.getD k 0) (p.getD (k + 1) 0)
            (b2.getD k 0) 0)
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k))
          = evalInt [g8Knots.getD k 0, 12 * dm * p.getD k 0,
            6 * dm * (p.getD (k + 1) 0 - p.getD k 0 + b2.getD k 0 - 0),
            4 * dm * (-b2.getD k 0 + 3 * 0), -6 * dm * 0, 0]
            ((t - knotValD D knots k) / (knotValD D knots (k + 1) - knotValD D knots k)) := by
        simp only [cubPrimW, int_add_eq, int_sub_eq, int_mul_eq, int_neg_eq,
          evalInt_cons, evalInt_nil, Int.cast_zero, mul_zero, add_zero]
      rw [hev]; exact hb1 t
    · subst k; exact ⟨0, le_rfl, fun _ ↦ by simp [cubPrimPieceSeg]⟩
  obtain ⟨hpoly, hleft, hseg, hright⟩ := fullLineGlue_spec (knotValD D knots)
    (fun _ ↦ 0) (fun _ ↦ 0)
    (h9PieceSeg D knots p b2 g8Knots h9Knots K)
    (cubPrimPieceSeg D knots p b2 [] g8Knots K) K
    ha (fun t ↦ hasDerivAt_const t 0) hd hvL hdL0 hv_match hd_match hb0_const hb0_const hb hb'
  exact ⟨hpoly, fun t ht ↦ (hleft t ht).1, fun k hk t hlo hhi ↦ (hseg k hk t hlo hhi).1,
    fun t ht ↦ (hright t ht).1.trans (by simp [h9PieceSeg])⟩

/-! ### Section 5: Flat Zero-Gram Schur–Sylvester–Bernstein evaluators and soundness -/

/-- Real quadratic form of a flat `Sym4` polynomial matrix at `(x, t)`. -/
def evalSym4 (M : Sym4) (x : Fin 4 → ℝ) (t : ℝ) : ℝ :=
  evalInt M.m00 t * x 0 ^ 2 + 2 * evalInt M.m01 t * x 0 * x 1
    + 2 * evalInt M.m02 t * x 0 * x 2 + 2 * evalInt M.m03 t * x 0 * x 3
    + evalInt M.m11 t * x 1 ^ 2 + 2 * evalInt M.m12 t * x 1 * x 2
    + 2 * evalInt M.m13 t * x 1 * x 3 + evalInt M.m22 t * x 2 ^ 2
    + 2 * evalInt M.m23 t * x 2 * x 3 + evalInt M.m33 t * x 3 ^ 2

/-- Real linear pairing of a `Row6` polynomial vector with `y : Fin 6 → ℝ`. -/
def evalRow6 (r : Row6) (y : Fin 6 → ℝ) (t : ℝ) : ℝ :=
  evalInt r.p0 t * y 0 + evalInt r.p1 t * y 1 + evalInt r.p2 t * y 2
    + evalInt r.p3 t * y 3 + evalInt r.p4 t * y 4 + evalInt r.p5 t * y 5

/-- Real bilinear form `xᵀ B(t) y` of a flat `4 × 6` coupling block `BRaw4`. -/
def evalBRaw4 (B : BRaw4) (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) : ℝ :=
  x 0 * evalRow6 B.r0 y t + x 1 * evalRow6 B.r1 y t
    + x 2 * evalRow6 B.r2 y t + x 3 * evalRow6 B.r3 y t

/-- Full `10 × 10` block quadratic form `xᵀ Q0(t) x + 2 hMQ xᵀ B(t) y + hMQ yᵀ C6 y`. -/
def evalBlock10 (Q0 : Sym4) (B : BRaw4) (C6 : List (List Int)) (hMQ : Int)
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) : ℝ :=
  evalSym4 Q0 x t + 2 * (hMQ : ℝ) * evalBRaw4 B x y t + (hMQ : ℝ) * quadFormInt 6 C6 y

private lemma evalInt_eq_zero_of_isEmpty {p : List Int} (hp : p.isEmpty = true) (t : ℝ) :
    evalInt p t = 0 := by
  cases p with
  | nil => rfl
  | cons _ _ => simp at hp

private lemma evalSym4_eq_sum (M : Sym4) (x : Fin 4 → ℝ) (t : ℝ) :
    evalSym4 M x t = ∑ i : Fin 4, ∑ j : Fin 4, evalInt (sym4Get M i j) t * x i * x j := by
  have hval : ∀ i j : Fin 4, sym4Get M i j =
      match i, j with
      | 0, 0 => M.m00 | 0, 1 => M.m01 | 0, 2 => M.m02 | 0, 3 => M.m03
      | 1, 0 => M.m01 | 1, 1 => M.m11 | 1, 2 => M.m12 | 1, 3 => M.m13
      | 2, 0 => M.m02 | 2, 1 => M.m12 | 2, 2 => M.m22 | 2, 3 => M.m23
      | 3, 0 => M.m03 | 3, 1 => M.m13 | 3, 2 => M.m23 | 3, 3 => M.m33 := by
    intro i j; fin_cases i <;> fin_cases j <;> rfl
  simp only [Fin.sum_univ_four, hval, evalSym4]
  ring

private lemma evalBRaw4_eq_sum (B : BRaw4) (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) :
    evalBRaw4 B x y t = ∑ i : Fin 4, ∑ a : Fin 6, evalInt (brawGet B i a) t * x i * y a := by
  simp only [Fin.sum_univ_four, Fin.sum_univ_six, brawGet, row6Get, evalBRaw4, evalRow6]
  ring

private lemma evalBRaw4_zero (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) :
    evalBRaw4 zeroBRaw4 x y t = 0 := by
  simp [zeroBRaw4, zeroRow6, evalBRaw4, evalRow6]

private lemma fin4_eta_0 (h : 0 < 4) : (⟨0, h⟩ : Fin 4) = 0 := rfl
private lemma fin4_eta_1 (h : 1 < 4) : (⟨1, h⟩ : Fin 4) = 1 := rfl
private lemma fin4_eta_2 (h : 2 < 4) : (⟨2, h⟩ : Fin 4) = 2 := rfl
private lemma fin4_eta_3 (h : 3 < 4) : (⟨3, h⟩ : Fin 4) = 3 := rfl
private lemma fin6_eta_0 (h : 0 < 6) : (⟨0, h⟩ : Fin 6) = 0 := rfl
private lemma fin6_eta_1 (h : 1 < 6) : (⟨1, h⟩ : Fin 6) = 1 := rfl
private lemma fin6_eta_2 (h : 2 < 6) : (⟨2, h⟩ : Fin 6) = 2 := rfl
private lemma fin6_eta_3 (h : 3 < 6) : (⟨3, h⟩ : Fin 6) = 3 := rfl
private lemma fin6_eta_4 (h : 4 < 6) : (⟨4, h⟩ : Fin 6) = 4 := rfl
private lemma fin6_eta_5 (h : 5 < 6) : (⟨5, h⟩ : Fin 6) = 5 := rfl

private lemma evalSym4_sym4AddUpper (M : Sym4) {i j : ℕ} (hi : i < 4) (hj : j < 4)
    (p : List Int) (x : Fin 4 → ℝ) (t : ℝ) :
    evalSym4 (sym4AddUpper M i j p) x t
      = evalSym4 M x t
        + if i = j then evalInt p t * (x ⟨i, hi⟩) ^ 2
          else 2 * evalInt p t * x ⟨i, hi⟩ * x ⟨j, hj⟩ := by
  by_cases hp : p.isEmpty = true
  · unfold sym4AddUpper
    simp only [hp, ↓reduceIte, evalInt_eq_zero_of_isEmpty hp t]
    split_ifs <;> ring
  · have hfin : ∀ (i' j' : Fin 4),
        evalSym4 (sym4AddUpper M i'.1 j'.1 p) x t
          = evalSym4 M x t
            + if i'.1 = j'.1 then evalInt p t * (x i') ^ 2
              else 2 * evalInt p t * x i' * x j' := by
      intro i' j'
      rcases M with ⟨m00, m01, m02, m03, m11, m12, m13, m22, m23, m33⟩
      fin_cases i' <;> fin_cases j'
      all_goals dsimp only [sym4AddUpper]
      all_goals simp only [hp, Bool.false_eq_true, min_eq_left, min_eq_right,
        max_eq_left, max_eq_right, Nat.le_refl, Nat.zero_le, Nat.reduceLeDiff,
        Nat.reduceEqDiff, ↓reduceIte, evalSym4, evalInt_add]
      all_goals
        (try rw [fin4_eta_0])
        (try rw [fin4_eta_1])
        (try rw [fin4_eta_2])
        (try rw [fin4_eta_3])
        ring
    exact hfin ⟨i, hi⟩ ⟨j, hj⟩

private lemma evalSym4_sym4AddSym (M : Sym4) {i j : ℕ} (hi : i < 4) (hj : j < 4)
    (pDiag pOff : List Int) (x : Fin 4 → ℝ) (t : ℝ) :
    evalSym4 (sym4AddSym M i j pDiag pOff) x t
      = evalSym4 M x t
        + if i = j then evalInt pDiag t * (x ⟨i, hi⟩) ^ 2
          else 2 * evalInt pOff t * x ⟨i, hi⟩ * x ⟨j, hj⟩ := by
  unfold sym4AddSym
  by_cases hij : i = j
  · subst hij; simp [evalSym4_sym4AddUpper M hi hi]
  · simp [hij, beq_false_of_ne hij, evalSym4_sym4AddUpper M hi hj]

private lemma evalSym4_sym4AddLinProd (M : Sym4) (a0 a1 a2 a3 b0 b1 b2 b3 : Int)
    (p : List Int) (sh : Int) (x : Fin 4 → ℝ) (t : ℝ) :
    evalSym4 (sym4AddLinProd M a0 a1 a2 a3 b0 b1 b2 b3 p sh) x t
      = evalSym4 M x t
        + 2 * (sh : ℝ) * evalInt p t
          * ((a0 : ℝ) * x 0 + (a1 : ℝ) * x 1 + (a2 : ℝ) * x 2 + (a3 : ℝ) * x 3)
          * ((b0 : ℝ) * x 0 + (b1 : ℝ) * x 1 + (b2 : ℝ) * x 2 + (b3 : ℝ) * x 3) := by
  have hf : ∀ (N : Sym4) {i j : ℕ} (hi : i < 4) (hj : j < 4) (c : Int),
      evalSym4 (if intIsZero c then N else sym4AddUpper N i j (pScale c p)) x t
        = evalSym4 N x t
          + if i = j then (c : ℝ) * evalInt p t * (x ⟨i, hi⟩) ^ 2
            else 2 * (c : ℝ) * evalInt p t * x ⟨i, hi⟩ * x ⟨j, hj⟩ := by
    intro N i j hi hj c
    by_cases hc : intIsZero c = true
    · have hc0 : c = 0 := (intIsZero_iff c).1 hc
      subst hc0; simp [hc]
    · simp only [hc, Bool.false_eq_true, ↓reduceIte,
        evalSym4_sym4AddUpper N hi hj, evalInt_scale]
      split_ifs <;> ring
  unfold sym4AddLinProd
  by_cases hskip : (intIsZero sh || p.isEmpty) = true
  · simp only [hskip, ↓reduceIte]
    rw [Bool.or_eq_true] at hskip
    rcases hskip with hsh | hp
    · rw [(intIsZero_iff sh).1 hsh]; simp
    · rw [evalInt_eq_zero_of_isEmpty hp t]; ring
  · simp only [hskip, Bool.false_eq_true, ↓reduceIte]
    rw [hf _ (by omega) (by omega), hf _ (by omega) (by omega), hf _ (by omega) (by omega),
      hf _ (by omega) (by omega), hf _ (by omega) (by omega), hf _ (by omega) (by omega),
      hf _ (by omega) (by omega), hf _ (by omega) (by omega), hf _ (by omega) (by omega),
      hf _ (by omega) (by omega)]
    simp only [Nat.reduceEqDiff, ↓reduceIte, int_add_eq, int_mul_eq]
    push_cast
    ring

private lemma evalRow6_row6AddAt (r : Row6) {a : ℕ} (ha : a < 6)
    (p : List Int) (y : Fin 6 → ℝ) (t : ℝ) :
    evalRow6 (row6AddAt r a p) y t = evalRow6 r y t + evalInt p t * y ⟨a, ha⟩ := by
  by_cases hp : p.isEmpty = true
  · unfold row6AddAt; simp [hp, evalInt_eq_zero_of_isEmpty hp t]
  · have hfin : ∀ (a' : Fin 6),
        evalRow6 (row6AddAt r a'.1 p) y t = evalRow6 r y t + evalInt p t * y a' := by
      intro a'
      rcases r with ⟨p0, p1, p2, p3, p4, p5⟩
      fin_cases a'
      all_goals dsimp only [row6AddAt]
      all_goals simp only [hp, Bool.false_eq_true, ↓reduceIte, evalRow6, evalInt_add]
      all_goals
        (try rw [fin6_eta_0])
        (try rw [fin6_eta_1])
        (try rw [fin6_eta_2])
        (try rw [fin6_eta_3])
        (try rw [fin6_eta_4])
        (try rw [fin6_eta_5])
        ring
    exact hfin ⟨a, ha⟩

private lemma evalBRaw4_brawAdd (B : BRaw4) {i a : ℕ} (hi : i < 4) (ha : a < 6)
    (p : List Int) (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) :
    evalBRaw4 (brawAdd B i a p) x y t
      = evalBRaw4 B x y t + evalInt p t * x ⟨i, hi⟩ * y ⟨a, ha⟩ := by
  by_cases hp : p.isEmpty = true
  · unfold brawAdd; simp [hp, evalInt_eq_zero_of_isEmpty hp t]
  · have hfin : ∀ (i' : Fin 4),
        evalBRaw4 (brawAdd B i'.1 a p) x y t
          = evalBRaw4 B x y t + evalInt p t * x i' * y ⟨a, ha⟩ := by
      intro i'
      rcases B with ⟨r0, r1, r2, r3⟩
      fin_cases i'
      all_goals dsimp only [brawAdd]
      all_goals simp only [hp, Bool.false_eq_true, ↓reduceIte, evalBRaw4,
        evalRow6_row6AddAt _ ha]
      all_goals
        (try rw [fin4_eta_0])
        (try rw [fin4_eta_1])
        (try rw [fin4_eta_2])
        (try rw [fin4_eta_3])
        ring
    exact hfin ⟨i, hi⟩

/-- Soundness of `checkSym4Seg` via `cpCheck4x4Seg_eq`, `checkBernCols_sound`, and
`sym4_nonneg_of_minors`. -/
lemma checkSym4Seg_sound {M : Sym4} {d1 d2 d3 d4 depth : ℕ}
    (hok : checkSym4Seg M (mkBernCols d1) (mkBernCols d2) (mkBernCols d3) (mkBernCols d4) depth
      = true)
    {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) (x : Fin 4 → ℝ) :
    0 ≤ evalSym4 M x w := by
  rcases M with ⟨a00, a01, a02, a03, a11, a12, a13, a22, a23, a33⟩
  dsimp only [checkSym4Seg] at hok
  rw [cpCheck4x4Seg_eq] at hok
  rcases hm : pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with ⟨m1, m2, m3, m4⟩
  rw [hm] at hok
  simp only [Bool.and_eq_true, and_assoc] at hok
  rcases hok with ⟨h1, h2, h3, h4⟩
  have p1 := checkBernCols_sound h1 hw0 hw1
  have p2 := checkBernCols_sound h2 hw0 hw1
  have p3 := checkBernCols_sound h3 hw0 hw1
  have p4 := checkBernCols_sound h4 hw0 hw1
  have hev := evalInt_pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 w
  rw [hm] at hev
  dsimp only at hev
  rw [hev.1] at p1
  rw [hev.2.1] at p2
  rw [hev.2.2.1] at p3
  rw [hev.2.2.2] at p4
  exact sym4_nonneg_of_minors p1 p2 p3 p4.le (x 0) (x 1) (x 2) (x 3)

/-- Soundness of `checkSym4Ray` via `cpCheck4x4Ray_eq`, `checkBernRayNat_sound`, and
`sym4_nonneg_of_minors`. -/
lemma checkSym4Ray_sound {M : Sym4} {depth : ℕ}
    (hok : checkSym4Ray M depth = true) {y : ℝ} (hy : 0 ≤ y) (x : Fin 4 → ℝ) :
    0 ≤ evalSym4 M x y := by
  rcases M with ⟨a00, a01, a02, a03, a11, a12, a13, a22, a23, a33⟩
  dsimp only [checkSym4Ray] at hok
  rw [cpCheck4x4Ray_eq, rayWts2_eq, rayWts4_eq, rayWts6_eq, rayWts12_eq] at hok
  rcases hm : pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with ⟨m1, m2, m3, m4⟩
  rw [hm] at hok
  simp only [Bool.and_eq_true, and_assoc] at hok
  rcases hok with ⟨h1, h2, h3, h4⟩
  have p1 := checkBernRayNat_sound h1 hy
  have p2 := checkBernRayNat_sound h2 hy
  have p3 := checkBernRayNat_sound h3 hy
  have p4 := checkBernRayNat_sound h4 hy
  have hev := evalInt_pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 y
  rw [hm] at hev
  dsimp only at hev
  rw [hev.1] at p1
  rw [hev.2.1] at p2
  rw [hev.2.2.1] at p3
  rw [hev.2.2.2] at p4
  exact sym4_nonneg_of_minors p1 p2 p3 p4.le (x 0) (x 1) (x 2) (x 3)

private lemma intPow2_cast (k : ℕ) : ((intPow2 k : Int) : ℝ) = (2 : ℝ) ^ k := by
  induction k with
  | zero => simp [intPow2]
  | succ k ih =>
    simp only [intPow2, int_mul_eq, Int.cast_mul, ih, pow_succ]
    ring

private lemma intPow2_two_mul_cast (s : ℕ) :
    ((intPow2 (2 * s) : Int) : ℝ) = ((intPow2 s : Int) : ℝ) ^ 2 := by
  rw [intPow2_cast, intPow2_cast, mul_comm 2 s, pow_mul]

private lemma intPow2_pos_real (k : ℕ) : (0 : ℝ) < ((intPow2 k : Int) : ℝ) := by
  rw [intPow2_cast]; positivity

private lemma unpackU6_symm (u6 : List Int) (a b : Fin 6) :
    ((unpackU6 u6).getD a.1 []).getD b.1 0 = ((unpackU6 u6).getD b.1 []).getD a.1 0 := by
  fin_cases a <;> fin_cases b <;> rfl

private lemma evalInt_row6Comb (r : Row6) (u0 u1 u2 u3 u4 u5 : Int) (t : ℝ) :
    evalInt (row6Comb r [u0, u1, u2, u3, u4, u5]) t
      = evalInt r.p0 t * (u0 : ℝ) + evalInt r.p1 t * (u1 : ℝ) + evalInt r.p2 t * (u2 : ℝ)
        + evalInt r.p3 t * (u3 : ℝ) + evalInt r.p4 t * (u4 : ℝ) + evalInt r.p5 t * (u5 : ℝ) := by
  have hf : ∀ (acc p : List Int) (c : Int),
      evalInt (if intIsZero c || p.isEmpty then acc else pAdd acc (pScale c p)) t
        = evalInt acc t + evalInt p t * (c : ℝ) := by
    intro acc p c
    by_cases hskip : (intIsZero c || p.isEmpty) = true
    · simp only [hskip, ↓reduceIte]
      rw [Bool.or_eq_true] at hskip
      rcases hskip with hc | hp
      · rw [(intIsZero_iff c).1 hc]; simp
      · rw [evalInt_eq_zero_of_isEmpty hp t]; ring
    · simp only [hskip, Bool.false_eq_true, ↓reduceIte, evalInt_add, evalInt_scale]; ring
  rcases r with ⟨p0, p1, p2, p3, p4, p5⟩
  unfold row6Comb
  dsimp only
  rw [hf, hf, hf, hf, hf, hf, evalInt_nil]
  ring

private lemma evalInt_row6Dot (w b : Row6) (t : ℝ) :
    evalInt (row6Dot w b) t
      = evalInt w.p0 t * evalInt b.p0 t + evalInt w.p1 t * evalInt b.p1 t
        + evalInt w.p2 t * evalInt b.p2 t + evalInt w.p3 t * evalInt b.p3 t
        + evalInt w.p4 t * evalInt b.p4 t + evalInt w.p5 t * evalInt b.p5 t := by
  have hf : ∀ (acc x y : List Int),
      evalInt (if x.isEmpty || y.isEmpty then acc else pAdd acc (pMul x y)) t
        = evalInt acc t + evalInt x t * evalInt y t := by
    intro acc x y
    by_cases hskip : (x.isEmpty || y.isEmpty) = true
    · simp only [hskip, ↓reduceIte]
      rw [Bool.or_eq_true] at hskip
      rcases hskip with hx | hy
      · rw [evalInt_eq_zero_of_isEmpty hx t]; ring
      · rw [evalInt_eq_zero_of_isEmpty hy t]; ring
    · simp only [hskip, Bool.false_eq_true, ↓reduceIte, evalInt_add, evalInt_mul]
  rcases w with ⟨w0, w1, w2, w3, w4, w5⟩
  rcases b with ⟨b0, b1, b2, b3, b4, b5⟩
  unfold row6Dot
  dsimp only
  rw [hf, hf, hf, hf, hf, hf, evalInt_nil]
  ring

private lemma evalInt_row6Dot_mulU6 (ri rj : Row6) (u6 : List Int) (t : ℝ) :
    evalInt (row6Dot (row6MulU6 ri (unpackU6 u6)) rj) t
      = ∑ a : Fin 6, ∑ b : Fin 6,
          evalInt (row6Get ri a) t
            * ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ)
            * evalInt (row6Get rj b) t := by
  set U := unpackU6 u6
  have hU_eq : U = [[u6.getD 0 0, u6.getD 1 0, u6.getD 2 0, u6.getD 3 0, u6.getD 4 0, u6.getD 5 0],
      [u6.getD 1 0, u6.getD 6 0, u6.getD 7 0, u6.getD 8 0, u6.getD 9 0, u6.getD 10 0],
      [u6.getD 2 0, u6.getD 7 0, u6.getD 11 0, u6.getD 12 0, u6.getD 13 0, u6.getD 14 0],
      [u6.getD 3 0, u6.getD 8 0, u6.getD 12 0, u6.getD 15 0, u6.getD 16 0, u6.getD 17 0],
      [u6.getD 4 0, u6.getD 9 0, u6.getD 13 0, u6.getD 16 0, u6.getD 18 0, u6.getD 19 0],
      [u6.getD 5 0, u6.getD 10 0, u6.getD 14 0, u6.getD 17 0, u6.getD 19 0, u6.getD 20 0]] := rfl
  change evalInt (row6Dot (row6MulU6 ri U) rj) t
      = ∑ a : Fin 6, ∑ b : Fin 6,
          evalInt (row6Get ri a) t * (((U.getD a.1 []).getD b.1 0 : Int) : ℝ)
            * evalInt (row6Get rj b) t
  rw [hU_eq]
  have hf6 : (0 : Fin 6).1 = 0 ∧ (1 : Fin 6).1 = 1 ∧ (2 : Fin 6).1 = 2 ∧
      (3 : Fin 6).1 = 3 ∧ (4 : Fin 6).1 = 4 ∧ (5 : Fin 6).1 = 5 :=
    ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  simp only [row6MulU6, evalInt_row6Dot, evalInt_row6Comb, Fin.sum_univ_six, row6Get,
    hf6.1, hf6.2.1, hf6.2.2.1, hf6.2.2.2.1, hf6.2.2.2.2.1, hf6.2.2.2.2.2,
    List.getD_cons_zero, List.getD_cons_succ]
  ring

private lemma evalSym4_schurSym4 (Q0 : Sym4) (B : BRaw4) (u6 : List Int) (hMQ sDen : Int)
    (x : Fin 4 → ℝ) (t : ℝ) :
    evalSym4 (schurSym4 Q0 B (unpackU6 u6) hMQ sDen) x t
      = ∑ i : Fin 4, ∑ j : Fin 4,
          ((sDen : ℝ) * evalInt (sym4Get Q0 i j) t
            - (hMQ : ℝ) * ∑ a : Fin 6, ∑ b : Fin 6,
                evalInt (brawGet B i a) t
                  * ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ)
                  * evalInt (brawGet B j b) t) * x i * x j := by
  have hdot_symm : ∀ (ri rj : Row6),
      (∑ a : Fin 6, ∑ b : Fin 6,
          evalInt (row6Get ri a) t * ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ)
            * evalInt (row6Get rj b) t)
        = (∑ a : Fin 6, ∑ b : Fin 6,
            evalInt (row6Get rj a) t * ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ)
              * evalInt (row6Get ri b) t) := by
    intro ri rj
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun a _ ↦ ?_
    rw [unpackU6_symm u6 a b]; ring
  have hsym : ∀ i j : Fin 4, sym4Get Q0 i j =
      match i, j with
      | 0, 0 => Q0.m00 | 0, 1 => Q0.m01 | 0, 2 => Q0.m02 | 0, 3 => Q0.m03
      | 1, 0 => Q0.m01 | 1, 1 => Q0.m11 | 1, 2 => Q0.m12 | 1, 3 => Q0.m13
      | 2, 0 => Q0.m02 | 2, 1 => Q0.m12 | 2, 2 => Q0.m22 | 2, 3 => Q0.m23
      | 3, 0 => Q0.m03 | 3, 1 => Q0.m13 | 3, 2 => Q0.m23 | 3, 3 => Q0.m33 := by
    intro i j; fin_cases i <;> fin_cases j <;> rfl
  rcases Q0 with ⟨q00, q01, q02, q03, q11, q12, q13, q22, q23, q33⟩
  rcases B with ⟨b0, b1, b2, b3⟩
  unfold schurSym4
  dsimp only
  simp only [evalSym4, evalInt_sub, evalInt_scale, evalInt_row6Dot_mulU6,
    Fin.sum_univ_four, hsym, brawGet]
  rw [hdot_symm b1 b0, hdot_symm b2 b0, hdot_symm b3 b0,
    hdot_symm b2 b1, hdot_symm b3 b1, hdot_symm b3 b2]
  ring

private lemma list_getD_append {α : Type*} (xs ys : List α) (d : α) (j : ℕ) :
    (xs ++ ys).getD j d
      = if j < xs.length then xs.getD j d else ys.getD (j - xs.length) d := by
  induction xs generalizing j with
  | nil => simp
  | cons x xs ih =>
    cases j with
    | zero => simp
    | succ j =>
      simp only [List.cons_append, List.getD_cons_succ, List.length_cons,
        Nat.succ_lt_succ_iff, Nat.succ_sub_succ_eq_sub, ih j]

private lemma bareiss_buildSchurM12_sound (C6 : List (List Int)) (u6 : List Int) (sh : ℕ)
    (_hC6_len : C6.length = 6) (hC6_rlen : ∀ i < 6, (C6.getD i []).length = 6)
    (hok : bareissPosDef (buildSchurM12 C6 (unpackU6 u6) sh) = true) :
    ∀ (v u : Fin 6 → ℝ),
      0 ≤ (∑ a : Fin 6, ∑ b : Fin 6, (((C6.getD a.1 []).getD b.1 0 : Int) : ℝ) * v a * v b)
        + 2 * ((intPow2 sh : Int) : ℝ) * (∑ a : Fin 6, v a * u a)
        + (∑ a : Fin 6, ∑ b : Fin 6,
            ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ) * u a * u b) := by
  have hlen : (buildSchurM12 C6 (unpackU6 u6) sh).length = 12 := by
    simp [buildSchurM12]
  have hpd := bareissPosDef_sound hok
  intro v u
  let z : Fin (buildSchurM12 C6 (unpackU6 u6) sh).length → ℝ := fun idx ↦
    if h : idx.1 < 6 then v ⟨idx.1, h⟩ else u ⟨idx.1 - 6, by omega⟩
  have hnn := hpd z
  refine hnn.trans_eq ?_
  have hM_get : ∀ (i j : ℕ), i < 12 → j < 12 →
      ((buildSchurM12 C6 (unpackU6 u6) sh).getD i []).getD j 0 =
        if i < 6 then
          if j < 6 then (C6.getD i []).getD j 0
          else if i = j - 6 then intPow2 sh else 0
        else
          if j < 6 then if i - 6 = j then intPow2 sh else 0
          else ((unpackU6 u6).getD (i - 6) []).getD (j - 6) 0 := by
    intro i j hi hj
    unfold buildSchurM12
    dsimp only
    rw [list_getD_append]
    have htop_len : ((List.range 6).map fun i ↦
        C6.getD i [] ++ (List.range 6).map fun j ↦
          if i == j then intPow2 sh else Int.ofNat 0).length = 6 := by simp
    rw [htop_len]
    by_cases hi6 : i < 6
    · simp only [hi6, ↓reduceIte, map_range_getD _ hi6]
      rw [list_getD_append, hC6_rlen i hi6]
      by_cases hj6 : j < 6
      · simp only [hj6, ↓reduceIte]
      · simp only [hj6, ↓reduceIte, map_range_getD _ (by omega : j - 6 < 6),
          beq_iff_eq, Int.ofNat_eq_natCast]; rfl
    · have hi6' : i - 6 < 6 := by omega
      simp only [hi6, ↓reduceIte, map_range_getD _ hi6']
      rw [list_getD_append]
      have hei_len : ((List.range 6).map fun j ↦
          if i - 6 == j then intPow2 sh else Int.ofNat 0).length = 6 := by simp
      rw [hei_len]
      by_cases hj6 : j < 6
      · simp only [hj6, ↓reduceIte, map_range_getD _ hj6, beq_iff_eq, Int.ofNat_eq_natCast]; rfl
      · simp only [hj6, ↓reduceIte]
  unfold quadFormInt
  let e : Fin 12 ≃ Fin (buildSchurM12 C6 (unpackU6 u6) sh).length := finCongr hlen.symm
  rw [← Equiv.sum_comp e]
  simp_rw [← Equiv.sum_comp e]
  have hsplit : ∀ f : Fin 12 → ℝ,
      (∑ i : Fin 12, f i) = (∑ a : Fin 6, f ⟨a.1, by omega⟩)
        + (∑ a : Fin 6, f ⟨a.1 + 6, by omega⟩) := by
    intro f
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
    change f 0 + (f 1 + (f 2 + (f 3 + (f 4 + (f 5 +
        (f 6 + (f 7 + (f 8 + (f 9 + (f 10 + f 11))))))))))
      = (f 0 + (f 1 + (f 2 + (f 3 + (f 4 + f 5)))))
        + (f 6 + (f 7 + (f 8 + (f 9 + (f 10 + f 11)))))
    ring
  rw [hsplit]
  simp_rw [hsplit]
  simp only [Finset.sum_add_distrib]
  have hQ1 : (∑ a : Fin 6, ∑ b : Fin 6,
      ((((buildSchurM12 C6 (unpackU6 u6) sh).getD (e ⟨a.1, by omega⟩).1 []).getD
        (e ⟨b.1, by omega⟩).1 0 : Int) : ℝ)
      * z (e ⟨a.1, by omega⟩) * z (e ⟨b.1, by omega⟩))
      = ∑ a : Fin 6, ∑ b : Fin 6, (((C6.getD a.1 []).getD b.1 0 : Int) : ℝ) * v a * v b := by
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
    have hm := hM_get a.1 b.1 (by omega) (by omega)
    simp only [a.2, b.2, ↓reduceIte] at hm
    simp only [e, finCongr_apply, Fin.val_cast, z, a.2, b.2, ↓reduceDIte, hm, Fin.eta]
  have hQ2 : (∑ a : Fin 6, ∑ b : Fin 6,
      ((((buildSchurM12 C6 (unpackU6 u6) sh).getD (e ⟨a.1, by omega⟩).1 []).getD
        (e ⟨b.1 + 6, by omega⟩).1 0 : Int) : ℝ)
      * z (e ⟨a.1, by omega⟩) * z (e ⟨b.1 + 6, by omega⟩))
      = ((intPow2 sh : Int) : ℝ) * (∑ a : Fin 6, v a * u a) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_eq_single a]
    · have hm := hM_get a.1 (a.1 + 6) (by omega) (by omega)
      simp only [a.2, Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.add_sub_cancel, ↓reduceIte] at hm
      simp only [e, finCongr_apply, Fin.val_cast, z, a.2,
        Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.add_sub_cancel, ↓reduceDIte, hm, Fin.eta]
      ring
    · intro b _ hba
      have hm := hM_get a.1 (b.1 + 6) (by omega) (by omega)
      have hne : a.1 ≠ b.1 := fun h ↦ hba (Fin.ext h.symm)
      simp only [a.2, Nat.not_lt.2 (Nat.le_add_left 6 b.1), Nat.add_sub_cancel, hne,
        ↓reduceIte] at hm
      simp only [e, finCongr_apply, Fin.val_cast, hm, Int.cast_zero, zero_mul]
    · simp
  have hQ3 : (∑ a : Fin 6, ∑ b : Fin 6,
      ((((buildSchurM12 C6 (unpackU6 u6) sh).getD (e ⟨a.1 + 6, by omega⟩).1 []).getD
        (e ⟨b.1, by omega⟩).1 0 : Int) : ℝ)
      * z (e ⟨a.1 + 6, by omega⟩) * z (e ⟨b.1, by omega⟩))
      = ((intPow2 sh : Int) : ℝ) * (∑ a : Fin 6, v a * u a) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_eq_single a]
    · have hm := hM_get (a.1 + 6) a.1 (by omega) (by omega)
      simp only [a.2, Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.add_sub_cancel, ↓reduceIte] at hm
      simp only [e, finCongr_apply, Fin.val_cast, z, a.2,
        Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.add_sub_cancel, ↓reduceDIte, hm, Fin.eta]
      ring
    · intro b _ hba
      have hm := hM_get (a.1 + 6) b.1 (by omega) (by omega)
      have hne : a.1 ≠ b.1 := fun h ↦ hba (Fin.ext h.symm)
      simp only [b.2, Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.add_sub_cancel, hne,
        ↓reduceIte] at hm
      simp only [e, finCongr_apply, Fin.val_cast, hm, Int.cast_zero, zero_mul]
    · simp
  have hQ4 : (∑ a : Fin 6, ∑ b : Fin 6,
      ((((buildSchurM12 C6 (unpackU6 u6) sh).getD (e ⟨a.1 + 6, by omega⟩).1 []).getD
        (e ⟨b.1 + 6, by omega⟩).1 0 : Int) : ℝ)
      * z (e ⟨a.1 + 6, by omega⟩) * z (e ⟨b.1 + 6, by omega⟩))
      = ∑ a : Fin 6, ∑ b : Fin 6,
          ((((unpackU6 u6).getD a.1 []).getD b.1 0 : Int) : ℝ) * u a * u b := by
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
    have hm := hM_get (a.1 + 6) (b.1 + 6) (by omega) (by omega)
    simp only [Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.not_lt.2 (Nat.le_add_left 6 b.1),
      Nat.add_sub_cancel, ↓reduceIte] at hm
    simp only [e, finCongr_apply, Fin.val_cast, z,
      Nat.not_lt.2 (Nat.le_add_left 6 a.1), Nat.not_lt.2 (Nat.le_add_left 6 b.1),
      Nat.add_sub_cancel, ↓reduceDIte, hm, Fin.eta]
  rw [hQ1, hQ2, hQ3, hQ4]
  ring

/-- **Zero-Gram `10 × 10` block positivity from `12 × 12` Bareiss + `4 × 4` Schur complement**. -/
lemma evalBlock10_nonneg_of_schur {c : FourthSOSCell} {Q0 : Sym4} {B : BRaw4} {hMQ : Int}
    (hhMQ : 0 ≤ (hMQ : ℝ))
    (hBareiss : bareissPosDef (buildSchurM12 (buildC6Flat c) (unpackU6 c.u6) c.schurShift) = true)
    {x : Fin 4 → ℝ} {y : Fin 6 → ℝ} {t : ℝ}
    (hSchur : 0 ≤ evalSym4 (schurSym4 Q0 B (unpackU6 c.u6) hMQ (intPow2 (2 * c.schurShift))) x t) :
    0 ≤ evalBlock10 Q0 B (buildC6Flat c) hMQ x y t := by
  have hC6_len : (buildC6Flat c).length = 6 := rfl
  have hC6_rlen : ∀ i < 6, ((buildC6Flat c).getD i []).length = 6 := by
    intro i hi
    rcases i with _ | _ | _ | _ | _ | _ | i <;> try omega
    all_goals rfl
  have hPSD := bareiss_buildSchurM12_sound (buildC6Flat c) c.u6 c.schurShift hC6_len hC6_rlen
    hBareiss
  have hsch := schurBlock_ge (r := 4) (m := 6) (s := ((intPow2 c.schurShift : Int) : ℝ))
    (h := (hMQ : ℝ)) hhMQ
    (fun i j ↦ evalInt (sym4Get Q0 i j) t)
    (fun i a ↦ evalInt (brawGet B i a) t)
    (fun a b ↦ (((buildC6Flat c).getD a.1 []).getD b.1 0 : Int))
    (fun a b ↦ ((((unpackU6 c.u6).getD a.1 []).getD b.1 0 : Int) : ℝ))
    hPSD x y
  rw [evalSym4_schurSym4, intPow2_two_mul_cast] at hSchur
  have hs_nn : 0 ≤ ((intPow2 c.schurShift : Int) : ℝ) ^ 2
      * evalBlock10 Q0 B (buildC6Flat c) hMQ x y t := by
    refine hSchur.trans (hsch.trans_eq ?_)
    unfold evalBlock10 quadFormInt
    rw [evalSym4_eq_sum, evalBRaw4_eq_sum]
  exact nonneg_of_mul_nonneg_right hs_nn (pow_pos (intPow2_pos_real c.schurShift) 2)

/-- `3 × 3` Sylvester PSD lemma via exact sum-of-squares completion. -/
lemma sylvester3_psd {m0 m1 m2 m3 m4 m5 : ℝ}
    (h1 : 0 < m0) (h2 : 0 < m0 * m2 - m1 ^ 2)
    (h3 : 0 < m0 * (m2 * m5 - m4 ^ 2) - m1 * (m1 * m5 - m4 * m3) + m3 * (m1 * m4 - m2 * m3))
    (x y z : ℝ) :
    0 ≤ m0 * x ^ 2 + 2 * m1 * x * y + m2 * y ^ 2
      + 2 * m3 * x * z + 2 * m4 * y * z + m5 * z ^ 2 := by
  set D2 := m0 * m2 - m1 ^ 2
  set det3 := m0 * (m2 * m5 - m4 ^ 2) - m1 * (m1 * m5 - m4 * m3) + m3 * (m1 * m4 - m2 * m3)
  have hfac : 0 < m0 * D2 := mul_pos h1 h2
  have hid : (m0 * D2) * (m0 * x ^ 2 + 2 * m1 * x * y + m2 * y ^ 2
        + 2 * m3 * x * z + 2 * m4 * y * z + m5 * z ^ 2)
      = D2 * (m0 * x + m1 * y + m3 * z) ^ 2
        + (D2 * y + (m0 * m4 - m1 * m3) * z) ^ 2 + m0 * det3 * z ^ 2 := by
    dsimp only [D2, det3]; ring
  have hnn : 0 ≤ (m0 * D2) * (m0 * x ^ 2 + 2 * m1 * x * y + m2 * y ^ 2
        + 2 * m3 * x * z + 2 * m4 * y * z + m5 * z ^ 2) := by
    rw [hid]; positivity
  exact nonneg_of_mul_nonneg_right hnn hfac

lemma sylvester3_gam_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ)
    {m0 m1 m2 m3 m4 m5 : ℝ}
    (h1 : 0 < m0) (h2 : 0 < m0 * m2 - m1 ^ 2)
    (h3 : 0 < m0 * (m2 * m5 - m4 ^ 2) - m1 * (m1 * m5 - m4 * m3) + m3 * (m1 * m4 - m2 * m3)) :
    0 ≤ m0 * eval ω (gam (J2 (gaussE d) F) (J2 (gaussE d) F))
      + 2 * m1 * eval ω (gam (J2 (gaussE d) F) (J4c (gaussE d) F))
      + m2 * eval ω (gam (J4c (gaussE d) F) (J4c (gaussE d) F))
      + 2 * m3 * eval ω (gam (J2 (gaussE d) F) (J6 (gaussE d) F))
      + 2 * m4 * eval ω (gam (J4c (gaussE d) F) (J6 (gaussE d) F))
      + m5 * eval ω (gam (J6 (gaussE d) F) (J6 (gaussE d) F)) := by
  have hsum : 0 ≤ ∑ i : Fin d,
      (m0 * (eval ω (pderiv i (J2 (gaussE d) F))) ^ 2
        + 2 * m1 * eval ω (pderiv i (J2 (gaussE d) F)) * eval ω (pderiv i (J4c (gaussE d) F))
        + m2 * (eval ω (pderiv i (J4c (gaussE d) F))) ^ 2
        + 2 * m3 * eval ω (pderiv i (J2 (gaussE d) F)) * eval ω (pderiv i (J6 (gaussE d) F))
        + 2 * m4 * eval ω (pderiv i (J4c (gaussE d) F)) * eval ω (pderiv i (J6 (gaussE d) F))
        + m5 * (eval ω (pderiv i (J6 (gaussE d) F))) ^ 2) :=
    Finset.sum_nonneg fun i _ ↦ sylvester3_psd h1 h2 h3 _ _ _
  refine hsum.trans_eq ?_
  unfold gam
  simp only [map_sum, map_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

/-! ### Section 6: Pointwise majorant soundness (`assembleSegFlat` / `assembleTailFlat`) -/

set_option allowUnsafeReducibility true in
attribute [local irreducible] sym4AddUpper sym4AddSym sym4AddLinProd brawAdd row6AddAt
  schurSym4 fullLineGlue buildG0Knots buildCubPrimKnots buildH9Knots

private lemma int_ediv_cast_eq {a b k : Int} (hb : b ≠ 0) (heq : a = k * b) :
    ((a / b : Int) : ℝ) = (a : ℝ) / (b : ℝ) := by
  have hbR : (b : ℝ) ≠ 0 := by exact_mod_cast hb
  rw [heq, Int.mul_ediv_cancel k hb]
  push_cast
  field_simp [hbR]

section fourth_div_identities

variable {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
include hD hmod

omit hD in
private lemma fourthMQ_div_two : ((fourthMQ D / 2 : Int) : ℝ) = (fourthMQ D : ℝ) / 2 := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  exact int_ediv_cast_eq (k := 96000000 * q ^ 6) (by decide)
    (by unfold fourthMQ; simp only [int_mul_eq, h20]; ring)

omit hmod in
private lemma fourthMQ_div_D : ((fourthMQ D / D : Int) : ℝ) = (fourthMQ D : ℝ) / (D : ℝ) :=
  int_ediv_cast_eq (k := 3 * D ^ 5) hD.ne' (by unfold fourthMQ; simp only [int_mul_eq]; ring)

private lemma fourthMQ_div_two_D :
    ((fourthMQ D / (2 * D) : Int) : ℝ) = (fourthMQ D : ℝ) / (2 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 4800000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

omit hmod in
private lemma fourthMQ_div_D2 :
    ((fourthMQ D / (D * D) : Int) : ℝ) = (fourthMQ D : ℝ) / ((D : ℝ) ^ 2) := by
  refine (int_ediv_cast_eq (k := 3 * D ^ 4) (mul_pos hD hD).ne' ?_).trans
    (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq]; ring

private lemma fourthMQ_div_two_D2 :
    ((fourthMQ D / (2 * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / (2 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 2 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 240000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

omit hmod in
private lemma fourthMQ_div_D3 :
    ((fourthMQ D / ((D * D) * D) : Int) : ℝ) = (fourthMQ D : ℝ) / ((D : ℝ) ^ 3) := by
  have hpos : (0 : Int) < (D * D) * D := mul_pos (mul_pos hD hD) hD
  refine (int_ediv_cast_eq (k := 3 * D ^ 3) hpos.ne' ?_).trans
    (by push_cast; congr 1; ring)
  unfold fourthMQ; simp only [int_mul_eq]; ring

omit hmod in
private lemma fourthMQ_div_D4 :
    ((fourthMQ D / ((D * D) * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / ((D : ℝ) ^ 4) := by
  have hpos : (0 : Int) < (D * D) * (D * D) := mul_pos (mul_pos hD hD) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 3 * D ^ 2) hpos.ne' ?_).trans
    (by push_cast; congr 1; ring)
  unfold fourthMQ; simp only [int_mul_eq]; ring

private lemma fourthMQ_div_15_D2 :
    ((fourthMQ D / (15 * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / (15 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 15 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 32000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

private lemma fourthMQ_div_24_D :
    ((fourthMQ D / (24 * D) : Int) : ℝ) = (fourthMQ D : ℝ) / (24 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 400000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

private lemma fourthMQ_div_12_D :
    ((fourthMQ D / (12 * D) : Int) : ℝ) = (fourthMQ D : ℝ) / (12 * (D : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  refine (int_ediv_cast_eq (k := 800000 * q ^ 5) (by omega) ?_).trans (by push_cast; rfl)
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

private lemma fourthMQ_div_12_D2 :
    ((fourthMQ D / (12 * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / (12 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 12 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 40000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

private lemma fourthMQ_div_6_D2 :
    ((fourthMQ D / (6 * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / (6 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 6 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 80000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

private lemma fourthMQ_div_3_D2 :
    ((fourthMQ D / (3 * (D * D)) : Int) : ℝ) = (fourthMQ D : ℝ) / (3 * (D : ℝ) ^ 2) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have hpos : (0 : Int) < 3 * (D * D) := mul_pos (by decide) (mul_pos hD hD)
  refine (int_ediv_cast_eq (k := 160000 * q ^ 4) hpos.ne' ?_).trans (by push_cast; rw [sq])
  unfold fourthMQ; simp only [int_mul_eq, h20]; ring

omit hD in
private lemma fourthMQ_div_two_om :
    (((fourthMQ D / fourthOmScale) / 2 : Int) : ℝ)
      = (fourthMQ D : ℝ) / (2 * (fourthOmScale : ℝ)) := by
  set q : Int := D / 20
  have h20 : D = 20 * q := (Int.mul_ediv_cancel' (Int.dvd_of_emod_eq_zero hmod)).symm
  have h1 : fourthMQ D / fourthOmScale = 192 * q ^ 6 := by
    have heq : fourthMQ D = (192 * q ^ 6) * fourthOmScale := by
      unfold fourthMQ fourthOmScale; simp only [int_mul_eq, h20]; ring
    rw [heq, Int.mul_ediv_cancel _ (by decide)]
  have h2 : (192 * q ^ 6 : Int) / 2 = 96 * q ^ 6 := by
    rw [show (192 * q ^ 6 : Int) = (96 * q ^ 6) * 2 by ring, Int.mul_ediv_cancel _ (by decide)]
  rw [h1, h2]
  have hR : (fourthMQ D : ℝ) = (96 * (q : ℝ) ^ 6) * (2 * (fourthOmScale : ℝ)) := by
    have h20R : (D : ℝ) = 20 * (q : ℝ) := by exact_mod_cast h20
    unfold fourthMQ fourthOmScale
    simp only [int_mul_eq]
    push_cast
    rw [h20R]; ring
  rw [hR]
  push_cast
  have hom_ne : (fourthOmScale : ℝ) ≠ 0 := by unfold fourthOmScale; norm_num
  field_simp [hom_ne]

end fourth_div_identities

private lemma evalInt_pLinW (v0 v1 : Int) (w : ℝ) :
    evalInt (pLinW v0 v1) w = (v0 : ℝ) + ((v1 : ℝ) - (v0 : ℝ)) * w := by
  unfold pLinW; simp only [int_sub_eq, evalInt_cons, evalInt_nil]; push_cast; ring

private lemma evalInt_pLinW_nonneg {v0 v1 : Int} (hv0 : 0 ≤ v0) (hv1 : 0 ≤ v1)
    {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 ≤ evalInt (pLinW v0 v1) w := by
  rw [evalInt_pLinW]
  have h0 : (0 : ℝ) ≤ (v0 : ℝ) := by exact_mod_cast hv0
  have h1 : (0 : ℝ) ≤ (v1 : ℝ) := by exact_mod_cast hv1
  have heq : (v0 : ℝ) + ((v1 : ℝ) - (v0 : ℝ)) * w = (1 - w) * (v0 : ℝ) + w * (v1 : ℝ) := by ring
  rw [heq]
  exact add_nonneg (mul_nonneg (sub_nonneg.2 hw1) h0) (mul_nonneg hw0 h1)

/-- Linear evaluation vector `(1, J₂, J_{4c}, J₆)` in `ℝ⁴`. -/
def fourthVecX {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) : Fin 4 → ℝ
  | 0 => 1
  | 1 => eval ω (J2 (gaussE d) F)
  | 2 => eval ω (J4c (gaussE d) F)
  | 3 => eval ω (J6 (gaussE d) F)

/-- Quadratic evaluation vector `(J₂², J_{4c}², J₆², J₂ J_{4c}, J₂ J₆, J_{4c} J₆)` in `ℝ⁶`. -/
def fourthVecY {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) : Fin 6 → ℝ
  | 0 => (eval ω (J2 (gaussE d) F)) ^ 2
  | 1 => (eval ω (J4c (gaussE d) F)) ^ 2
  | 2 => (eval ω (J6 (gaussE d) F)) ^ 2
  | 3 => eval ω (J2 (gaussE d) F) * eval ω (J4c (gaussE d) F)
  | 4 => eval ω (J2 (gaussE d) F) * eval ω (J6 (gaussE d) F)
  | 5 => eval ω (J4c (gaussE d) F) * eval ω (J6 (gaussE d) F)

/-- Coordinate gradient vector `(∂_i F, ∂_i J₂, ∂_i J_{4c}, ∂_i J₆)` in `ℝ⁴`. -/
def fourthVec4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (i : Fin d) (ω : Fin d → ℝ) : Fin 4 → ℝ
  | 0 => eval ω (pderiv i F)
  | 1 => eval ω (pderiv i (J2 (gaussE d) F))
  | 2 => eval ω (pderiv i (J4c (gaussE d) F))
  | 3 => eval ω (pderiv i (J6 (gaussE d) F))

/-- Indexed `J`-basis `(J₂, J_{4c}, J₆)` for `k : Fin 3`. -/
def jPoly3 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : Fin 3 → MvPolynomial (Fin d) ℝ
  | 0 => J2 (gaussE d) F
  | 1 => J4c (gaussE d) F
  | 2 => J6 (gaussE d) F

/-- Pair indices `(a_i, b_i)` for the 6 quadratic channels `q : Fin 6`. -/
def quadPairAB : Fin 6 → Fin 3 × Fin 3
  | 0 => (0, 0) | 1 => (1, 1) | 2 => (2, 2)
  | 3 => (0, 1) | 4 => (0, 2) | 5 => (1, 2)

/-- OU eigenvalues `a + b` for the 6 quadratic channels `q : Fin 6`. -/
def quadEig6 : Fin 6 → Int
  | 0 => 4 | 1 => 8 | 2 => 12 | 3 => 6 | 4 => 8 | 5 => 10

/-- All 6 quartic syzygy multipliers (`syz4` and `syz4Extra`) cancel identically on `fourthVecY`. -/
private lemma quadFormInt_buildC6Flat_vecY (c : FourthSOSCell)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    quadFormInt 6 (buildC6Flat c) (fourthVecY F ω)
      = 2 * ((c.qj4.getD 0 0 : ℝ) * (eval ω (J2 (gaussE d) F)) ^ 4
          + (c.qj4.getD 1 0 : ℝ) * (eval ω (J4c (gaussE d) F)) ^ 4
          + (c.qj4.getD 2 0 : ℝ) * (eval ω (J6 (gaussE d) F)) ^ 4
          + (c.qj4.getD 3 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
              * (eval ω (J4c (gaussE d) F)) ^ 2)
          + (c.qj4.getD 4 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
              * (eval ω (J6 (gaussE d) F)) ^ 2)
          + (c.qj4.getD 5 0 : ℝ) * ((eval ω (J4c (gaussE d) F)) ^ 2
              * (eval ω (J6 (gaussE d) F)) ^ 2)) := by
  have hf6 : (0 : Fin 6).1 = 0 ∧ (1 : Fin 6).1 = 1 ∧ (2 : Fin 6).1 = 2 ∧
      (3 : Fin 6).1 = 3 ∧ (4 : Fin 6).1 = 4 ∧ (5 : Fin 6).1 = 5 :=
    ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩
  unfold quadFormInt buildC6Flat
  simp only [Fin.sum_univ_six, fourthVecY, hf6.1, hf6.2.1, hf6.2.2.1,
    hf6.2.2.2.1, hf6.2.2.2.2.1, hf6.2.2.2.2.2, List.getD_cons_zero, List.getD_cons_succ,
    int_sub_eq, int_mul_eq, int_neg_eq]
  push_cast
  ring

/-- Each of the 8 cubic syzygy pairs leaves `evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t`
invariant. -/
private lemma evalBRaw4_syz3_pair {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (t : ℝ)
    (B : BRaw4) {r1 a1 r2 a2 : ℕ} (hr1 : r1 < 4) (ha1 : a1 < 6) (hr2 : r2 < 4) (ha2 : a2 < 6)
    (pm : List Int)
    (heq : fourthVecX F ω ⟨r1, hr1⟩ * fourthVecY F ω ⟨a1, ha1⟩
      = fourthVecX F ω ⟨r2, hr2⟩ * fourthVecY F ω ⟨a2, ha2⟩) :
    evalBRaw4 (if pm.isEmpty then B else brawAdd (brawAdd B r1 a1 pm) r2 a2 (pNeg pm))
        (fourthVecX F ω) (fourthVecY F ω) t
      = evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t := by
  split_ifs
  · rfl
  · rw [evalBRaw4_brawAdd _ hr2 ha2, evalBRaw4_brawAdd _ hr1 ha1, evalInt_neg]
    linear_combination evalInt pm t * heq

/-- Global polynomial part of the majorant (without the `Mw` gradient form). -/
def fourthBasePolyNoMw (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  let S : ℝ := (fourthParamScale : ℝ)
  let J1 := J2 (gaussE d) F
  let J2p := J4c (gaussE d) F
  let J3 := J6 (gaussE d) F
  C ((c.c0 : ℝ) / S)
    + C ((c.x1 : ℝ) / S) * F
    + C ((c.b2 : ℝ) / S) * (F ^ 2 - 1)
    + C (((c.k3P - c.k3M : Int) : ℝ) / S) * F ^ 3
    - C ((c.c4 : ℝ) / S) * (F ^ 4 - 3)
    + C ((c.mr6 : ℝ) / S) * (F ^ 6 - 15)
    + C ((c.lst1 : ℝ) / S) * (3 * F ^ 2 - F ^ 4 + 3 * F ^ 2 * u1Poly F)
    + C ((c.ru2 : ℝ) / S) * (F ^ 2 * u2Poly F)
    + C ((c.ru3 : ℝ) / S) * (F ^ 2 * u3Poly F)
    + C ((c.xj1 : ℝ) / S) * (F * J1)
    + C ((c.xj3 : ℝ) / S) * (F * J3)
    + C ((c.xj2Id : ℝ) / S) * (F ^ 3 - 6 * (F * J2p))
    + C ((c.mj.getD 0 0 : ℝ) / S) * J1 ^ 2
    + C ((2 * (c.mj.getD 1 0 : ℝ)) / S) * (J1 * J2p)
    + C ((c.mj.getD 2 0 : ℝ) / S) * J2p ^ 2
    + C ((2 * (c.mj.getD 3 0 : ℝ)) / S) * (J1 * J3)
    + C ((2 * (c.mj.getD 4 0 : ℝ)) / S) * (J2p * J3)
    + C ((c.mj.getD 5 0 : ℝ) / S) * J3 ^ 2
    + C ((c.qj4.getD 0 0 : ℝ) / S) * J1 ^ 4
    + C ((c.qj4.getD 1 0 : ℝ) / S) * J2p ^ 4
    + C ((c.qj4.getD 2 0 : ℝ) / S) * J3 ^ 4
    + C ((c.qj4.getD 3 0 : ℝ) / S) * (J1 ^ 2 * J2p ^ 2)
    + C ((c.qj4.getD 4 0 : ℝ) / S) * (J1 ^ 2 * J3 ^ 2)
    + C ((c.qj4.getD 5 0 : ℝ) / S) * (J2p ^ 2 * J3 ^ 2)
    + C (((c.lj13P - c.lj13M : Int) : ℝ) / S) * J1 ^ 3

/-- Global `3 × 3` `Mw` gradient quadratic form on `(∇J₂, ∇J_{4c}, ∇J₆)`. -/
def fourthMwPoly (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  let S : ℝ := (fourthParamScale : ℝ)
  let J1 := J2 (gaussE d) F
  let J2p := J4c (gaussE d) F
  let J3 := J6 (gaussE d) F
  C ((c.mw.getD 0 0 : ℝ) / S) * gam J1 J1
    + C ((2 * (c.mw.getD 1 0 : ℝ)) / S) * gam J1 J2p
    + C ((c.mw.getD 2 0 : ℝ) / S) * gam J2p J2p
    + C ((2 * (c.mw.getD 3 0 : ℝ)) / S) * gam J1 J3
    + C ((2 * (c.mw.getD 4 0 : ℝ)) / S) * gam J2p J3
    + C ((c.mw.getD 5 0 : ℝ) / S) * gam J3 J3

/-- Complete global polynomial part of the majorant. -/
def fourthBasePoly (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  fourthBasePolyNoMw c F + fourthMwPoly c F

/-! #### Full-line smooth spline instantiations attached to a `FourthSOSCell` -/

def fourthG0 (c : FourthSOSCell) : ℝ → ℝ :=
  let K := c.knots.length - 1
  g0FullSpline c.knotDen c.knots K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4
    (buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K)

def fourthPhi0 (c : FourthSOSCell) : ℝ → ℝ :=
  phi0FullSpline c.knotDen c.knots (c.knots.length - 1) c.phi0 c.phi0B2 c.phi0B3 c.phi0B4

def fourthGk (c : FourthSOSCell) (k : Fin 3) : ℝ → ℝ :=
  let K := c.knots.length - 1
  let v := c.phik.getD k.1 []; let b2 := c.phikB2.getD k.1 []; let b3 := c.phikB3.getD k.1 []
  cubPrimFullSpline c.knotDen c.knots K v b2 b3 (buildCubPrimKnots c.knots v b2 K)

def fourthPhik (c : FourthSOSCell) (k : Fin 3) : ℝ → ℝ :=
  let K := c.knots.length - 1
  cubBubbleFullSpline c.knotDen c.knots K (c.phik.getD k.1 [])
    (c.phikB2.getD k.1 []) (c.phikB3.getD k.1 [])

def fourthHk (c : FourthSOSCell) (k : Fin 3) : ℝ → ℝ :=
  let K := c.knots.length - 1
  let v := c.psik.getD k.1 []; let b2 := c.psikB2.getD k.1 []; let b3 := c.psikB3.getD k.1 []
  cubPrimFullSpline c.knotDen c.knots K v b2 b3 (buildCubPrimKnots c.knots v b2 K)

def fourthPsik (c : FourthSOSCell) (k : Fin 3) : ℝ → ℝ :=
  let K := c.knots.length - 1
  cubBubbleFullSpline c.knotDen c.knots K (c.psik.getD k.1 [])
    (c.psikB2.getD k.1 []) (c.psikB3.getD k.1 [])

def fourthG8 (c : FourthSOSCell) (q : Fin 6) : ℝ → ℝ :=
  let K := c.knots.length - 1
  let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
  cubPrimFullSpline c.knotDen c.knots K v b2 [] (buildCubPrimKnots c.knots v b2 K)

def fourthPhi8 (c : FourthSOSCell) (q : Fin 6) : ℝ → ℝ :=
  let K := c.knots.length - 1
  cubBubbleFullSpline c.knotDen c.knots K (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) []

def fourthH9 (c : FourthSOSCell) (q : Fin 6) : ℝ → ℝ :=
  let K := c.knots.length - 1
  let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
  let g8k := buildCubPrimKnots c.knots v b2 K
  h9FullSpline c.knotDen c.knots K v b2 g8k (buildH9Knots c.knots v b2 g8k K)

/-- Smooth `Br₀` Stein bracket term at `ω`. -/
def br0Term (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) : ℝ :=
  -4 * eval ω (tau1 F) * fourthPhi0 c (eval ω F) + 4 * eval ω F * fourthG0 c (eval ω F)

/-- Smooth `Br_k` Stein bracket term (`k : Fin 3`) at `ω`. -/
def brkTerm (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : Fin 3)
    (ω : Fin d → ℝ) : ℝ :=
  (-4 * eval ω (tau1 F) * fourthPhik c k (eval ω F)
      + 4 * eval ω F * fourthGk c k (eval ω F)
      + (2 * ((k.1 : ℝ) + 1)) * fourthHk c k (eval ω F))
    * eval ω (jPoly3 F k)
  - (fourthGk c k (eval ω F) + fourthPsik c k (eval ω F)) * eval ω (gam F (jPoly3 F k))

/-- Smooth `Br_{89}` Stein bracket term (`q : Fin 6`) at `ω`. -/
def br89Term (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (q : Fin 6)
    (ω : Fin d → ℝ) : ℝ :=
  let ab := quadPairAB q
  (-4 * eval ω (tau1 F) * fourthPhi8 c q (eval ω F)
      + 4 * eval ω F * fourthG8 c q (eval ω F)
      - (quadEig6 q : ℝ) * fourthH9 c q (eval ω F))
    * (eval ω (jPoly3 F ab.1) * eval ω (jPoly3 F ab.2))
  + 2 * fourthH9 c q (eval ω F) * eval ω (gam (jPoly3 F ab.1) (jPoly3 F ab.2))

/-- Total smooth zero-mean Malliavin–Stein bracket sum `Br₀ + ∑_k Br_k + ∑_q Br_{89}`. -/
def fourthTotalBrackets (c : FourthSOSCell) {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (ω : Fin d → ℝ) : ℝ :=
  br0Term c F ω
    + (brkTerm c F 0 ω + brkTerm c F 1 ω + brkTerm c F 2 ω)
    + (br89Term c F 0 ω + br89Term c F 1 ω + br89Term c F 2 ω
        + br89Term c F 3 ω + br89Term c F 4 ω + br89Term c F 5 ω)

/-! #### Extraction of shape, boundary, and cone invariants from `checkFourthShapeAndConesOK` -/

private lemma allStrictInc_spec : ∀ (l : List Int),
    allStrictInc l = true → ∀ m, m + 1 < l.length → l.getD m 0 < l.getD (m + 1) 0
  | [], _, _, hm => by simp at hm
  | [_], _, _, hm => by simp at hm
  | a :: b :: rest, h, m, hm => by
    unfold allStrictInc at h
    split_ifs at h with hpos
    have hab : a < b := by
      have hp := (intPos_iff _).1 hpos
      change (0 : Int) < b - a at hp; omega
    cases m with
    | zero => simpa using hab
    | succ m =>
      have hm' : m + 1 < (b :: rest).length := by simp at hm ⊢; omega
      simpa using allStrictInc_spec (b :: rest) h m hm'

private lemma allCone2x2_spec (cL cR : Int) : ∀ (as bs ls : List Int),
    allCone2x2 cL cR as bs ls = true →
    ∀ k < as.length, 0 ≤ as.getD k 0 ∧ 0 ≤ bs.getD k 0 ∧
      cL * (ls.getD k 0 * ls.getD k 0) ≤ cR * (as.getD k 0 * bs.getD k 0)
  | [], [], [], _, _, hk => by simp at hk
  | a :: as, b :: bs, l :: ls, h, k, hk => by
    unfold allCone2x2 at h
    split_ifs at h with hcond
    simp only [Bool.and_eq_true] at hcond
    obtain ⟨⟨ha, hb⟩, hdet⟩ := hcond
    rw [intNonneg_iff] at ha hb hdet
    cases k with
    | zero =>
      refine ⟨by simpa using ha, by simpa using hb, ?_⟩
      change (0 : Int) ≤ cR * (a * b) - cL * (l * l) at hdet
      simpa using Int.sub_nonneg.1 hdet
    | succ k =>
      have hk' : k < as.length := by simp at hk; omega
      simpa using allCone2x2_spec cL cR as bs ls h k hk'
  | [], _ :: _, _, h, _, _ => by simp [allCone2x2] at h
  | [], [], _ :: _, h, _, _ => by simp [allCone2x2] at h
  | _ :: _, [], _, h, _, _ => by simp [allCone2x2] at h
  | _ :: _, _ :: _, [], h, _, _ => by simp [allCone2x2] at h

private lemma list_getD_nonneg_of_all_intNonneg {l : List Int}
    (hall : l.all intNonneg = true) (k : ℕ) : 0 ≤ l.getD k 0 := by
  rw [List.all_eq_true] at hall
  by_cases hk : k < l.length
  · rw [List.getD_eq_getElem _ _ hk]
    exact (intNonneg_iff _).1 (hall _ (List.getElem_mem hk))
  · rw [List.getD_eq_default _ _ (not_lt.1 hk)]

private structure FourthCellShapeFacts (c : FourthSOSCell) : Prop where
  hD : 0 < (c.knotDen : Int)
  hmod : (c.knotDen : Int) % 20 = 0
  hK2 : 2 ≤ c.knots.length - 1
  hk0_pos : 0 < c.k0Idx
  hk0_lt : c.k0Idx < c.knots.length - 1
  hk0_zero : c.knots.getD c.k0Idx 0 = 0
  hmono : ∀ m < c.knots.length - 1, c.knots.getD m 0 < c.knots.getD (m + 1) 0
  hk3P_nn : 0 ≤ c.k3P
  hk3M_nn : 0 ≤ c.k3M
  hqj4_nn : ∀ i < 6, 0 ≤ c.qj4.getD i 0
  hljP_nn : 0 ≤ c.lj13P
  hljM_nn : 0 ≤ c.lj13M
  hmr6_nn : 0 ≤ c.mr6
  hmw1 : 0 < c.mw.getD 0 0
  hmw2 : 0 < c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0
  hmw3 : 0 < c.mw.getD 0 0 * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
    - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
    + c.mw.getD 3 0 * (c.mw.getD 1 0 * c.mw.getD 4 0 - c.mw.getD 2 0 * c.mw.getD 3 0)
  hphik_0 : ∀ j : Fin 3, (c.phik.getD j.1 []).getD 0 0 = 0
  hphik_K : ∀ j : Fin 3, (c.phik.getD j.1 []).getD (c.knots.length - 1) 0 = 0
  hgk_K : ∀ j : Fin 3,
    (buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hpsik_0 : ∀ j : Fin 3, (c.psik.getD j.1 []).getD 0 0 = 0
  hpsik_K : ∀ j : Fin 3, (c.psik.getD j.1 []).getD (c.knots.length - 1) 0 = 0
  hhk_K : ∀ j : Fin 3,
    (buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hphi8_0 : ∀ q : Fin 6, (c.phi8.getD q.1 []).getD 0 0 = 0
  hphi8_K : ∀ q : Fin 6, (c.phi8.getD q.1 []).getD (c.knots.length - 1) 0 = 0
  hg8_K : ∀ q : Fin 6,
    (buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 [])
      (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0
  hh9_K : ∀ q : Fin 6,
    (let K := c.knots.length - 1
     let g8q := buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
     (buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) g8q K).getD K 0 = 0)
  hxiw1_nn : ∀ k, 0 ≤ c.xiw1.getD k 0
  hxiw2_nn : ∀ k, 0 ≤ c.xiw2.getD k 0
  hxiw0_nn : ∀ k, 0 ≤ c.xiw0.getD k 0
  hstk_nn : ∀ (j : Fin 3) (k : ℕ), 0 ≤ (c.stk.getD j.1 []).getD k 0
  hstij_nn : ∀ (j : Fin 3) (k : ℕ), 0 ≤ (c.stij.getD j.1 []).getD k 0
  hstjSq_nn : ∀ (j bSq : Fin 3) (k : ℕ), 0 ≤ ((c.stjSq.getD j.1 []).getD bSq.1 []).getD k 0
  hcone1 : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a1.getD k 0 ∧ 0 ≤ c.b1.getD k 0 ∧
      12 * (c.lB1.getD k 0 * c.lB1.getD k 0) ≤ c.a1.getD k 0 * c.b1.getD k 0
  hcone2a : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a2a.getD k 0 ∧ 0 ≤ c.b2a.getD k 0 ∧
      8 * (c.lB2a.getD k 0 * c.lB2a.getD k 0) ≤ c.a2a.getD k 0 * c.b2a.getD k 0
  hcone2b : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a2b.getD k 0 ∧ 0 ≤ c.b2b.getD k 0 ∧
      8 * (c.lB2b.getD k 0 * c.lB2b.getD k 0) ≤ c.a2b.getD k 0 * c.b2b.getD k 0
  hcone3 : ∀ k ≤ c.knots.length - 1,
    0 ≤ c.a3.getD k 0 ∧ 0 ≤ c.b3.getD k 0 ∧
      (4 * c.omegaOp) * (c.lB3.getD k 0 * c.lB3.getD k 0)
        ≤ fourthOmScale * (c.a3.getD k 0 * c.b3.getD k 0)
  htailTk0_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk0.getD s []).getD k.1 0
  htailTk2_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk2.getD s []).getD k.1 0
  htailTij_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTij.getD s []).getD k.1 0
  htailTjSq_nn : ∀ s < 2, ∀ k bSq : Fin 3, 0 ≤ ((c.tailTjSq.getD s []).getD k.1 []).getD bSq.1 0

private lemma extract_shape_facts (c : FourthSOSCell)
    (hok : checkFourthShapeAndConesOK c (mkFourthCellPre c) = true) :
    FourthCellShapeFacts c := by
  dsimp only [checkFourthShapeAndConesOK] at hok
  simp only [Bool.and_eq_true, and_assoc] at hok
  rcases hok with ⟨hD1, hD20, hK2, hk0p, hk0l, hk0z, hinc,
    _hmj, _hmw, hqj4l, _hsyz4, _hu6,
    _hp0, _hp02, _hp03, _hp04,
    hphikl, hphik_all, _hpk2l, _hpk2a, _hpk3l, _hpk3a,
    hpsikl, hpsik_all, _hps2l, _hps2a, _hps3l, _hps3a,
    hphi8l, hphi8_all, _hp82l, _hp82a,
    _hq0l, _hq0a, _hqtl, _hqta, _hqrl, _hqra,
    _hx1l, _hx2l, _hx0l,
    ha1l, _hb1l, _hl1l, ha2al, _hb2al, _hl2al, ha2bl, _hb2bl, _hl2bl, ha3l, _hb3l, _hl3l,
    hstkl, hstk_all, hstijl, hstij_all, hstjSql, hstjSq_all,
    httk0l, httk0_all, httk2l, httk2_all, httijl, httij_all, httjSql, httjSq_all,
    _ht0l, _ht0a,
    hk3P, hk3M, hqj4_all, hljP, hljM, hmr6, hmw1, hmw2, hmw3,
    hphik_end, hgk0, hgk1, hgk2, hpsik_end, hhk0, hhk1, hhk2,
    hphi8_end, hg80, hg81, hg82, hg83, hg84, hg85,
    hh90, hh91, hh92, hh93, hh94, hh95,
    hxiw1, hxiw2, hxiw0, hcone1, hcone2a, hcone2b, hcone3⟩
  rw [Nat.ble_eq] at hD1 hK2 hk0p hk0l
  rw [Nat.beq_eq] at hD20 hqj4l hphikl hpsikl hphi8l ha1l ha2al ha2bl ha3l
  rw [Nat.beq_eq] at hstkl hstijl hstjSql httk0l httk2l httijl httjSql
  rw [intIsZero_iff] at hk0z hgk0 hgk1 hgk2 hhk0 hhk1 hhk2
  rw [intIsZero_iff] at hg80 hg81 hg82 hg83 hg84 hg85 hh90 hh91 hh92 hh93 hh94 hh95
  rw [intNonneg_iff] at hk3P hk3M hljP hljM hmr6
  rw [intPos_iff] at hmw1 hmw2 hmw3
  simp only [int_add_eq, int_sub_eq, int_mul_eq] at hmw2 hmw3 hcone3
  dsimp only [mkFourthCellPre] at hgk0 hgk1 hgk2 hhk0 hhk1 hhk2
  dsimp only [mkFourthCellPre] at hg80 hg81 hg82 hg83 hg84 hg85 hh90 hh91 hh92 hh93 hh94 hh95
  have hk0_len : c.k0Idx < c.knots.length := by omega
  have hk0_zero : c.knots.getD c.k0Idx 0 = 0 :=
    (getD_eq_of_lt c.knots hk0_len 0 1).trans hk0z
  have hmono : ∀ m < c.knots.length - 1, c.knots.getD m 0 < c.knots.getD (m + 1) 0 :=
    fun m hm ↦ allStrictInc_spec c.knots hinc m (by omega)
  have hK_pos : 0 < c.knots.length - 1 := by omega
  have hphik_end' : ∀ j : Fin 3,
      (c.phik.getD j.1 []).getD 0 0 = 0 ∧
      (c.phik.getD j.1 []).getD (c.knots.length - 1) 0 = 0 := fun j ↦ by
    rw [List.all_eq_true] at hphik_all hphik_end
    have hj : j.1 < c.phik.length := by omega
    have hlen : (c.phik[j.1]).length = (c.knots.length - 1) + 1 :=
      Nat.beq_eq.mp (hphik_all _ (List.getElem_mem hj))
    have he := hphik_end _ (List.getElem_mem hj)
    simp only [Bool.and_eq_true, intIsZero_iff] at he
    rw [List.getD_eq_getElem _ _ hj]
    exact ⟨(getD_eq_of_lt _ (by omega) 0 1).trans he.1,
      (getD_eq_of_lt _ (by omega) 0 1).trans he.2⟩
  have hpsik_end' : ∀ j : Fin 3,
      (c.psik.getD j.1 []).getD 0 0 = 0 ∧
      (c.psik.getD j.1 []).getD (c.knots.length - 1) 0 = 0 := fun j ↦ by
    rw [List.all_eq_true] at hpsik_all hpsik_end
    have hj : j.1 < c.psik.length := by omega
    have hlen : (c.psik[j.1]).length = (c.knots.length - 1) + 1 :=
      Nat.beq_eq.mp (hpsik_all _ (List.getElem_mem hj))
    have he := hpsik_end _ (List.getElem_mem hj)
    simp only [Bool.and_eq_true, intIsZero_iff] at he
    rw [List.getD_eq_getElem _ _ hj]
    exact ⟨(getD_eq_of_lt _ (by omega) 0 1).trans he.1,
      (getD_eq_of_lt _ (by omega) 0 1).trans he.2⟩
  have hphi8_end' : ∀ q : Fin 6,
      (c.phi8.getD q.1 []).getD 0 0 = 0 ∧
      (c.phi8.getD q.1 []).getD (c.knots.length - 1) 0 = 0 := fun q ↦ by
    rw [List.all_eq_true] at hphi8_all hphi8_end
    have hq : q.1 < c.phi8.length := by omega
    have hlen : (c.phi8[q.1]).length = (c.knots.length - 1) + 1 :=
      Nat.beq_eq.mp (hphi8_all _ (List.getElem_mem hq))
    have he := hphi8_end _ (List.getElem_mem hq)
    simp only [Bool.and_eq_true, intIsZero_iff] at he
    rw [List.getD_eq_getElem _ _ hq]
    exact ⟨(getD_eq_of_lt _ (by omega) 0 1).trans he.1,
      (getD_eq_of_lt _ (by omega) 0 1).trans he.2⟩
  have hgk_K : ∀ j : Fin 3,
      (buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 [])
        (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0 := fun j ↦ by
    have hlen := buildCubPrimKnots_length c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 [])
      (c.knots.length - 1)
    rw [getD_eq_of_lt _ (by omega) 0 1]
    fin_cases j
    · exact hgk0
    · exact hgk1
    · exact hgk2
  have hhk_K : ∀ j : Fin 3,
      (buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 [])
        (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0 := fun j ↦ by
    have hlen := buildCubPrimKnots_length c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 [])
      (c.knots.length - 1)
    rw [getD_eq_of_lt _ (by omega) 0 1]
    fin_cases j
    · exact hhk0
    · exact hhk1
    · exact hhk2
  have hg8_K : ∀ q : Fin 6,
      (buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 [])
        (c.knots.length - 1)).getD (c.knots.length - 1) 0 = 0 := fun q ↦ by
    have hlen := buildCubPrimKnots_length c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 [])
      (c.knots.length - 1)
    rw [getD_eq_of_lt _ (by omega) 0 1]
    fin_cases q
    · exact hg80
    · exact hg81
    · exact hg82
    · exact hg83
    · exact hg84
    · exact hg85
  have hh9_K : ∀ q : Fin 6,
      (let K := c.knots.length - 1
       let g8q := buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
       (buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) g8q K).getD K 0 = 0) :=
    fun q ↦ by
    dsimp only
    have hlen := buildH9Knots_length c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 [])
      (buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (c.knots.length - 1))
      (c.knots.length - 1)
    rw [getD_eq_of_lt _ (by omega) 0 1]
    fin_cases q
    · exact hh90
    · exact hh91
    · exact hh92
    · exact hh93
    · exact hh94
    · exact hh95
  have hstk_nn : ∀ (j : Fin 3) (k : ℕ), 0 ≤ (c.stk.getD j.1 []).getD k 0 := fun j k ↦ by
    rw [List.all_eq_true] at hstk_all
    have hj : j.1 < c.stk.length := by omega
    rw [List.getD_eq_getElem _ _ hj]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (hstk_all _ (List.getElem_mem hj))).2 k
  have hstij_nn : ∀ (j : Fin 3) (k : ℕ), 0 ≤ (c.stij.getD j.1 []).getD k 0 := fun j k ↦ by
    rw [List.all_eq_true] at hstij_all
    have hj : j.1 < c.stij.length := by omega
    rw [List.getD_eq_getElem _ _ hj]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (hstij_all _ (List.getElem_mem hj))).2 k
  have hstjSq_nn : ∀ (j bSq : Fin 3) (k : ℕ),
      0 ≤ ((c.stjSq.getD j.1 []).getD bSq.1 []).getD k 0 := fun j bSq k ↦ by
    rw [List.all_eq_true] at hstjSq_all
    have hj : j.1 < c.stjSq.length := by omega
    have hja := (Bool.and_eq_true _ _).mp (hstjSq_all _ (List.getElem_mem hj))
    have hjl : (c.stjSq[j.1]).length = 3 := Nat.beq_eq.mp hja.1
    rw [List.all_eq_true] at hja
    have hb : bSq.1 < (c.stjSq[j.1]).length := by omega
    rw [List.getD_eq_getElem _ _ hj, List.getD_eq_getElem _ _ hb]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (hja.2 _ (List.getElem_mem hb))).2 k
  have httk0_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk0.getD s []).getD k.1 0 := fun s hs k ↦ by
    rw [List.all_eq_true] at httk0_all
    have hss : s < c.tailTk0.length := by omega
    rw [List.getD_eq_getElem _ _ hss]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (httk0_all _ (List.getElem_mem hss))).2 k.1
  have httk2_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTk2.getD s []).getD k.1 0 := fun s hs k ↦ by
    rw [List.all_eq_true] at httk2_all
    have hss : s < c.tailTk2.length := by omega
    rw [List.getD_eq_getElem _ _ hss]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (httk2_all _ (List.getElem_mem hss))).2 k.1
  have httij_nn : ∀ s < 2, ∀ k : Fin 3, 0 ≤ (c.tailTij.getD s []).getD k.1 0 := fun s hs k ↦ by
    rw [List.all_eq_true] at httij_all
    have hss : s < c.tailTij.length := by omega
    rw [List.getD_eq_getElem _ _ hss]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (httij_all _ (List.getElem_mem hss))).2 k.1
  have httjSq_nn : ∀ s < 2, ∀ k bSq : Fin 3,
      0 ≤ ((c.tailTjSq.getD s []).getD k.1 []).getD bSq.1 0 := fun s hs k bSq ↦ by
    rw [List.all_eq_true] at httjSq_all
    have hss : s < c.tailTjSq.length := by omega
    have hsa := (Bool.and_eq_true _ _).mp (httjSq_all _ (List.getElem_mem hss))
    have hsl : (c.tailTjSq[s]).length = 3 := Nat.beq_eq.mp hsa.1
    rw [List.all_eq_true] at hsa
    have hk : k.1 < (c.tailTjSq[s]).length := by omega
    rw [List.getD_eq_getElem _ _ hss, List.getD_eq_getElem _ _ hk]
    exact list_getD_nonneg_of_all_intNonneg
      ((Bool.and_eq_true _ _).mp (hsa.2 _ (List.getElem_mem hk))).2 bSq.1
  exact {
    hD := by exact_mod_cast (by omega : 0 < c.knotDen),
    hmod := by exact_mod_cast hD20,
    hK2 := hK2, hk0_pos := by omega, hk0_lt := by omega, hk0_zero := hk0_zero, hmono := hmono,
    hk3P_nn := hk3P, hk3M_nn := hk3M,
    hqj4_nn := fun i _ ↦ list_getD_nonneg_of_all_intNonneg hqj4_all i,
    hljP_nn := hljP, hljM_nn := hljM, hmr6_nn := hmr6,
    hmw1 := hmw1, hmw2 := hmw2, hmw3 := hmw3,
    hphik_0 := fun j ↦ (hphik_end' j).1, hphik_K := fun j ↦ (hphik_end' j).2, hgk_K := hgk_K,
    hpsik_0 := fun j ↦ (hpsik_end' j).1, hpsik_K := fun j ↦ (hpsik_end' j).2, hhk_K := hhk_K,
    hphi8_0 := fun q ↦ (hphi8_end' q).1, hphi8_K := fun q ↦ (hphi8_end' q).2,
    hg8_K := hg8_K, hh9_K := hh9_K,
    hxiw1_nn := list_getD_nonneg_of_all_intNonneg hxiw1,
    hxiw2_nn := list_getD_nonneg_of_all_intNonneg hxiw2,
    hxiw0_nn := list_getD_nonneg_of_all_intNonneg hxiw0,
    hstk_nn := hstk_nn, hstij_nn := hstij_nn, hstjSq_nn := hstjSq_nn,
    hcone1 := fun k hk ↦ by
      have h := allCone2x2_spec 12 1 c.a1 c.b1 c.lB1 hcone1 k (by omega)
      simpa using h,
    hcone2a := fun k hk ↦ by
      have h := allCone2x2_spec 8 1 c.a2a c.b2a c.lB2a hcone2a k (by omega)
      simpa using h,
    hcone2b := fun k hk ↦ by
      have h := allCone2x2_spec 8 1 c.a2b c.b2b c.lB2b hcone2b k (by omega)
      simpa using h,
    hcone3 := fun k hk ↦ allCone2x2_spec (4 * c.omegaOp) fourthOmScale c.a3 c.b3 c.lB3
      hcone3 k (by omega),
    htailTk0_nn := httk0_nn, htailTk2_nn := httk2_nn, htailTij_nn := httij_nn,
    htailTjSq_nn := httjSq_nn
  }

private lemma knotValD_strictMono {D : Int} (hD : 0 < D) {knots : List Int} {K : ℕ}
    (hmono : ∀ m < K, knots.getD m 0 < knots.getD (m + 1) 0) :
    ∀ i j, i < j → j ≤ K → knotValD D knots i < knotValD D knots j := by
  have hstep : ∀ m < K, knotValD D knots m < knotValD D knots (m + 1) := fun m hm ↦ by
    unfold knotValD
    exact div_lt_div_of_pos_right (by exact_mod_cast hmono m hm) (by exact_mod_cast hD)
  intro i j hij hjK
  induction j with
  | zero => omega
  | succ m ih =>
    rcases Nat.lt_succ_iff_lt_or_eq.1 hij with hlt | heq
    · exact (ih hlt (by omega)).trans (hstep m (by omega))
    · subst i; exact hstep m (by omega)

private lemma int_zero_add {d : ℕ} {f g : (Fin d → ℝ) → ℝ}
    (hf : Integrable f (stdGaussian d) ∧ ∫ ω, f ω ∂(stdGaussian d) = 0)
    (hg : Integrable g (stdGaussian d) ∧ ∫ ω, g ω ∂(stdGaussian d) = 0) :
    Integrable (fun ω ↦ f ω + g ω) (stdGaussian d) ∧
      ∫ ω, (f ω + g ω) ∂(stdGaussian d) = 0 :=
  ⟨hf.1.add hg.1, by rw [integral_add hf.1 hg.1, hf.2, hg.2, add_zero]⟩

private lemma Chaos4.ouL_jPoly3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (k : Fin 3) :
    ouL (jPoly3 F k) = -(C (2 * ((k.1 : ℝ) + 1)) * jPoly3 F k) := by
  fin_cases k
  · simpa [jPoly3] using hF.ouL_J2_C
  · have h := hF.ouL_J4c_C
    simpa [jPoly3] using (show ouL (J4c (gaussE d) F) = -(C (2 * ((1 : ℝ) + 1)) * J4c (gaussE d) F)
      by norm_num; exact h)
  · have h := hF.ouL_J6_C
    simpa [jPoly3] using (show ouL (J6 (gaussE d) F) = -(C (2 * ((2 : ℝ) + 1)) * J6 (gaussE d) F)
      by norm_num; exact h)

private lemma fourthBrackets_int_zero {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    Integrable (fourthTotalBrackets c F) (stdGaussian d) ∧
      ∫ ω, fourthTotalBrackets c F ω ∂(stdGaussian d) = 0 := by
  set K := c.knots.length - 1
  have hK_pos : 0 < K := by have := hsf.hK2; omega
  have ha : ∀ k < K, knotValD c.knotDen c.knots k < knotValD c.knotDen c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hsf.hD hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  obtain ⟨⟨M0, _, hp0⟩, _⟩ :=
    g0FullSpline_spec hsf.hD c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  have hb0 : Integrable (br0Term c F) (stdGaussian d) ∧
      ∫ ω, br0Term c F ω ∂(stdGaussian d) = 0 :=
    chaos4_smooth_br0 hF hp0
  have hbk : ∀ k : Fin 3, Integrable (brkTerm c F k) (stdGaussian d) ∧
      ∫ ω, brkTerm c F k ω ∂(stdGaussian d) = 0 := fun k ↦ by
    obtain ⟨⟨M1, _, hpG⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.phik.getD k.1 []) (c.phikB2.getD k.1 []) (c.phikB3.getD k.1 []) ha
      (hsf.hphik_0 k) (hsf.hphik_K k) (hsf.hgk_K k)
    obtain ⟨⟨M2, _, hpH⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.psik.getD k.1 []) (c.psikB2.getD k.1 []) (c.psikB3.getD k.1 []) ha
      (hsf.hpsik_0 k) (hsf.hpsik_K k) (hsf.hhk_K k)
    exact chaos4_smooth_brk hF (hF.ouL_jPoly3 k) hpG hpH
  have hb89 : ∀ q : Fin 6, Integrable (br89Term c F q) (stdGaussian d) ∧
      ∫ ω, br89Term c F q ω ∂(stdGaussian d) = 0 := fun q ↦ by
    obtain ⟨⟨M1, _, hpG8⟩, _⟩ := cubPrimFullSpline_spec hsf.hD c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
      (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
    obtain ⟨⟨M2, _, hpH9⟩, _⟩ := h9FullSpline_spec hsf.hD c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
    let ab := quadPairAB q
    have hA := hF.ouL_jPoly3 ab.1
    have hB := hF.ouL_jPoly3 ab.2
    have heig : 2 * ((ab.1.1 : ℝ) + 1) + 2 * ((ab.2.1 : ℝ) + 1) = (quadEig6 q : ℝ) := by
      dsimp only [ab]; fin_cases q <;> norm_num [quadPairAB, quadEig6]
    have h89 := chaos4_smooth_br89 hF hA hB hpG8 hpH9
    rw [heig] at h89
    exact h89
  have hsum := int_zero_add hb0
    (int_zero_add (int_zero_add (hbk 0) (hbk 1)) (hbk 2))
  have hsum2 := int_zero_add hsum
    (int_zero_add
      (int_zero_add
        (int_zero_add
          (int_zero_add (int_zero_add (hb89 0) (hb89 1)) (hb89 2))
          (hb89 3))
        (hb89 4))
      (hb89 5))
  refine ⟨hsum2.1.congr (Eventually.of_forall fun ω ↦ ?_), ?_⟩
  · unfold fourthTotalBrackets; ring
  · rw [← hsum2.2]
    exact integral_congr_ae (Eventually.of_forall fun ω ↦ by unfold fourthTotalBrackets; ring)

private lemma fourthMwPoly_eval_nonneg {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) :
    0 ≤ eval ω (fourthMwPoly c F) := by
  set S : ℝ := (fourthParamScale : ℝ)
  have hS_pos : 0 < S := by dsimp only [S]; unfold fourthParamScale; norm_num
  have h1 : 0 < (c.mw.getD 0 0 : ℝ) / S :=
    div_pos (by exact_mod_cast hsf.hmw1) hS_pos
  have h2 : 0 < ((c.mw.getD 0 0 : ℝ) / S) * ((c.mw.getD 2 0 : ℝ) / S)
      - ((c.mw.getD 1 0 : ℝ) / S) ^ 2 := by
    have h2Z : (0 : ℝ)
        < ((c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0 : Int) : ℝ) :=
      by exact_mod_cast hsf.hmw2
    have heq : ((c.mw.getD 0 0 : ℝ) / S) * ((c.mw.getD 2 0 : ℝ) / S) - ((c.mw.getD 1 0 : ℝ) / S) ^ 2
        = ((c.mw.getD 0 0 * c.mw.getD 2 0 - c.mw.getD 1 0 * c.mw.getD 1 0 : Int) : ℝ) / S ^ 2 := by
      push_cast; field_simp [hS_pos.ne']
    rw [heq]; exact div_pos h2Z (pow_pos hS_pos 2)
  have h3 : 0 < ((c.mw.getD 0 0 : ℝ) / S)
        * (((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S) - ((c.mw.getD 4 0 : ℝ) / S) ^ 2)
      - ((c.mw.getD 1 0 : ℝ) / S)
        * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S)
          - ((c.mw.getD 4 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
      + ((c.mw.getD 3 0 : ℝ) / S)
        * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 4 0 : ℝ) / S)
          - ((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S)) := by
    have h3Z : (0 : ℝ) < ((c.mw.getD 0 0
          * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
        - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
        + c.mw.getD 3 0
          * (c.mw.getD 1 0 * c.mw.getD 4 0 - c.mw.getD 2 0 * c.mw.getD 3 0) : Int) : ℝ) :=
      by exact_mod_cast hsf.hmw3
    have heq : ((c.mw.getD 0 0 : ℝ) / S)
          * (((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S) - ((c.mw.getD 4 0 : ℝ) / S) ^ 2)
        - ((c.mw.getD 1 0 : ℝ) / S)
          * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 5 0 : ℝ) / S)
            - ((c.mw.getD 4 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
        + ((c.mw.getD 3 0 : ℝ) / S)
          * (((c.mw.getD 1 0 : ℝ) / S) * ((c.mw.getD 4 0 : ℝ) / S)
            - ((c.mw.getD 2 0 : ℝ) / S) * ((c.mw.getD 3 0 : ℝ) / S))
        = ((c.mw.getD 0 0 * (c.mw.getD 2 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 4 0)
            - c.mw.getD 1 0 * (c.mw.getD 1 0 * c.mw.getD 5 0 - c.mw.getD 4 0 * c.mw.getD 3 0)
            + c.mw.getD 3 0 * (c.mw.getD 1 0 * c.mw.getD 4 0
              - c.mw.getD 2 0 * c.mw.getD 3 0) : Int) : ℝ) / S ^ 3 := by
      push_cast; field_simp [hS_pos.ne']
    rw [heq]; exact div_pos h3Z (pow_pos hS_pos 3)
  have hsylv := sylvester3_gam_nonneg F ω h1 h2 h3
  refine hsylv.trans_eq ?_
  unfold fourthMwPoly
  simp only [map_add, map_mul, eval_C]
  dsimp only [S]
  ring

/-! #### Flat block evaluation identities for `buildGlobalBaseSym4`, `assembleTailFlat`,
`assembleSegFlat` -/

private lemma evalBlock10_globalBase (c : FourthSOSCell)
    (hD : 0 < (c.knotDen : Int)) (hmod : (c.knotDen : Int) % 20 = 0)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (rD : List Int) (sgn : Int) (ω : Fin d → ℝ) (t : ℝ)
    (hrD : evalInt rD t = (c.knotDen : ℝ) * eval ω F) :
    evalBlock10 (buildGlobalBaseSym4 c rD sgn)
        (brawAdd zeroBRaw4 1 0 [Int.sub c.lj13P c.lj13M])
        (buildC6Flat c) (fourthMQ c.knotDen / 2)
        (fourthVecX F ω) (fourthVecY F ω) t
      = (fourthMQ c.knotDen : ℝ) * (fourthParamScale : ℝ)
          * (eval ω (fourthBasePolyNoMw c F) - (sgn : ℝ) * eval ω F) := by
  set D : Int := (c.knotDen : Int) with hD_def
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_ne : (fourthParamScale : ℝ) ≠ 0 := by unfold fourthParamScale; norm_num
  have hrD_cast : evalInt rD t = (D : ℝ) * eval ω F := by simpa [D] using hrD
  unfold evalBlock10 buildGlobalBaseSym4
  rw [evalBRaw4_brawAdd _ (by omega) (by omega), evalBRaw4_zero, zero_add,
    quadFormInt_buildC6Flat_vecY]
  simp only [evalSym4, evalInt_add, evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil,
    mul_zero, add_zero, Int.ofNat_eq_natCast, int_sub_eq, int_mul_eq, ← hD_def]
  change _ = (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
      * (eval ω (fourthBasePolyNoMw c F) - (sgn : ℝ) * eval ω F)
  rw [hrD_cast]
  have hd_hMQ := fourthMQ_div_two hmod
  have hd_D := fourthMQ_div_D hD
  have hd_2D := fourthMQ_div_two_D hD hmod
  have hd_D2 := fourthMQ_div_D2 hD
  have hd_2D2 := fourthMQ_div_two_D2 hD hmod
  have hd_D3 := fourthMQ_div_D3 hD
  have hd_D4 := fourthMQ_div_D4 hD
  have hd_D6 : (3 : ℝ) * (D : ℝ) ^ 6 = (fourthMQ D : ℝ) := by
    unfold fourthMQ; simp only [int_mul_eq]; push_cast; ring
  have hbase : (fourthParamScale : ℝ) * eval ω (fourthBasePolyNoMw c F)
      = (c.c0 : ℝ)
        + (c.x1 : ℝ) * eval ω F
        + (c.b2 : ℝ) * ((eval ω F) ^ 2 - 1)
        + ((c.k3P : ℝ) - (c.k3M : ℝ)) * (eval ω F) ^ 3
        - (c.c4 : ℝ) * ((eval ω F) ^ 4 - 3)
        + (c.mr6 : ℝ) * ((eval ω F) ^ 6 - 15)
        + (c.lst1 : ℝ) * (3 * (eval ω F) ^ 2 - (eval ω F) ^ 4
            + 3 * (eval ω F) ^ 2 * (3 * eval ω (J2 (gaussE d) F)
                + 3 * eval ω (J4c (gaussE d) F) + eval ω (J6 (gaussE d) F)))
        + (c.ru2 : ℝ) * ((eval ω F) ^ 2
            * (2 * eval ω (J2 (gaussE d) F) + eval ω (J4c (gaussE d) F)))
        + (c.ru3 : ℝ) * ((eval ω F) ^ 2 * eval ω (J2 (gaussE d) F))
        + (c.xj1 : ℝ) * (eval ω F * eval ω (J2 (gaussE d) F))
        + (c.xj3 : ℝ) * (eval ω F * eval ω (J6 (gaussE d) F))
        + (c.xj2Id : ℝ) * ((eval ω F) ^ 3 - 6 * (eval ω F * eval ω (J4c (gaussE d) F)))
        + (c.mj.getD 0 0 : ℝ) * (eval ω (J2 (gaussE d) F)) ^ 2
        + 2 * (c.mj.getD 1 0 : ℝ) * (eval ω (J2 (gaussE d) F) * eval ω (J4c (gaussE d) F))
        + (c.mj.getD 2 0 : ℝ) * (eval ω (J4c (gaussE d) F)) ^ 2
        + 2 * (c.mj.getD 3 0 : ℝ) * (eval ω (J2 (gaussE d) F) * eval ω (J6 (gaussE d) F))
        + 2 * (c.mj.getD 4 0 : ℝ) * (eval ω (J4c (gaussE d) F) * eval ω (J6 (gaussE d) F))
        + (c.mj.getD 5 0 : ℝ) * (eval ω (J6 (gaussE d) F)) ^ 2
        + (c.qj4.getD 0 0 : ℝ) * (eval ω (J2 (gaussE d) F)) ^ 4
        + (c.qj4.getD 1 0 : ℝ) * (eval ω (J4c (gaussE d) F)) ^ 4
        + (c.qj4.getD 2 0 : ℝ) * (eval ω (J6 (gaussE d) F)) ^ 4
        + (c.qj4.getD 3 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
            * (eval ω (J4c (gaussE d) F)) ^ 2)
        + (c.qj4.getD 4 0 : ℝ) * ((eval ω (J2 (gaussE d) F)) ^ 2
            * (eval ω (J6 (gaussE d) F)) ^ 2)
        + (c.qj4.getD 5 0 : ℝ) * ((eval ω (J4c (gaussE d) F)) ^ 2
            * (eval ω (J6 (gaussE d) F)) ^ 2)
        + ((c.lj13P : ℝ) - (c.lj13M : ℝ)) * (eval ω (J2 (gaussE d) F)) ^ 3 := by
    unfold fourthBasePolyNoMw
    rw [u1Poly_eq hunit, u2Poly_eq hunit, u3Poly_eq hunit]
    simp only [map_add, map_sub, map_mul, map_pow, eval_C, map_one, map_ofNat, Int.cast_sub]
    field_simp [hSR_ne]
  have hRHS : (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
        * (eval ω (fourthBasePolyNoMw c F) - (sgn : ℝ) * eval ω F)
      = (fourthMQ D : ℝ) * ((fourthParamScale : ℝ) * eval ω (fourthBasePolyNoMw c F)
          - (fourthParamScale : ℝ) * (sgn : ℝ) * eval ω F) := by ring
  rw [hRHS, hbase]
  simp only [fourthVecX, fourthVecY]
  push_cast
  rw [hd_hMQ, hd_D, hd_2D, hd_D2, hd_2D2, hd_D3, hd_D4]
  set xR := eval ω F
  set j1R := eval ω (J2 (gaussE d) F)
  set j2R := eval ω (J4c (gaussE d) F)
  set j3R := eval ω (J6 (gaussE d) F)
  set mqR : ℝ := (fourthMQ D : ℝ)
  have hmul6 : (3 : ℝ) * (c.mr6 : ℝ) * (((D : ℝ) * xR * ((D : ℝ) * xR)
        * ((D : ℝ) * xR * ((D : ℝ) * xR))) * ((D : ℝ) * xR * ((D : ℝ) * xR)))
      = mqR * (c.mr6 : ℝ) * xR ^ 6 := by
    calc (3 : ℝ) * (c.mr6 : ℝ) * (((D : ℝ) * xR * ((D : ℝ) * xR)
            * ((D : ℝ) * xR * ((D : ℝ) * xR))) * ((D : ℝ) * xR * ((D : ℝ) * xR)))
        = ((3 : ℝ) * (D : ℝ) ^ 6) * (c.mr6 : ℝ) * xR ^ 6 := by ring
      _ = mqR * (c.mr6 : ℝ) * xR ^ 6 := by rw [hd_D6]
  rw [hmul6]
  field_simp [hDR_ne]
  ring

private lemma evalBlock10_addBSq_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} {ω : Fin d → ℝ}
    (hunit : gaussE d (F ^ 2) = 1) {D : Int} (hD : 0 < D) (hmod : D % 20 = 0)
    (Q : Sym4) (B : BRaw4) (C6 : List (List Int))
    (u1 u2 u3 : Int) {tauVal : ℝ}
    (htau_eq : 1 + (u1 : ℝ) * eval ω (J2 (gaussE d) F)
        + (u2 : ℝ) * eval ω (J4c (gaussE d) F)
        + (u3 : ℝ) * eval ω (J6 (gaussE d) F) = tauVal)
    (htau_nn : 0 ≤ tauVal)
    {bSq : ℕ} (hbSq : bSq < 3) (pSt : List Int) (t : ℝ) (hp : 0 ≤ evalInt pSt t) :
    let mq := fourthMQ D
    let hMQ := mq / 2
    let Q2 := sym4AddUpper Q (bSq + 1) (bSq + 1) (pScale (-mq) pSt)
    let B2 := brawAdd (brawAdd (brawAdd B 1 bSq (pScale (-u1) pSt)) 2 bSq (pScale (-u2) pSt))
                3 bSq (pScale (-u3) pSt)
    evalBlock10 Q2 B2 C6 hMQ (fourthVecX F ω) (fourthVecY F ω) t
      ≤ evalBlock10 Q B C6 hMQ (fourthVecX F ω) (fourthVecY F ω) t := by
  intro mq hMQ Q2 B2
  have _ := hunit
  have hmq_nn : (0 : ℝ) ≤ (mq : ℝ) := by
    dsimp only [mq]; unfold fourthMQ; simp only [int_mul_eq]
    have : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD
    push_cast; positivity
  have hd_hMQ : (hMQ : ℝ) = (mq : ℝ) / 2 := fourthMQ_div_two hmod
  unfold evalBlock10
  dsimp only [Q2, B2]
  rw [evalSym4_sym4AddUpper Q (by omega) (by omega),
    evalBRaw4_brawAdd _ (by omega) (by omega),
    evalBRaw4_brawAdd _ (by omega) (by omega),
    evalBRaw4_brawAdd _ (by omega) (by omega)]
  simp only [↓reduceIte, evalInt_scale, Int.cast_neg]
  have hsq : fourthVecY F ω ⟨bSq, by omega⟩ = (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2 := by
    rcases bSq with _ | _ | _ | bSq <;> try omega
    all_goals rfl
  rw [hsq, hd_hMQ,
    show (⟨1, by omega⟩ : Fin 4) = 1 from rfl,
    show (⟨2, by omega⟩ : Fin 4) = 2 from rfl,
    show (⟨3, by omega⟩ : Fin 4) = 3 from rfl]
  have hdiff : -(mq : ℝ) * evalInt pSt t * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2
        + 2 * ((mq : ℝ) / 2) * (-(u1 : ℝ) * evalInt pSt t * fourthVecX F ω 1
              * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2
          + -(u2 : ℝ) * evalInt pSt t * fourthVecX F ω 2
              * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2
          + -(u3 : ℝ) * evalInt pSt t * fourthVecX F ω 3
              * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2)
      = -(mq : ℝ) * evalInt pSt t * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2 * tauVal := by
    rw [← htau_eq]; simp only [fourthVecX]; ring
  have hnn : 0 ≤ (mq : ℝ) * evalInt pSt t * (fourthVecX F ω ⟨bSq + 1, by omega⟩) ^ 2 * tauVal :=
    mul_nonneg (mul_nonneg (mul_nonneg hmq_nn hp) (sq_nonneg _)) htau_nn
  linarith

private lemma tau1_eq_lin {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) :
    1 + (3 : ℝ) * eval ω (J2 (gaussE d) F) + (3 : ℝ) * eval ω (J4c (gaussE d) F)
      + (1 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau1 F) := by
  have hu := u1Poly_eq hunit
  have ht : eval ω (u1Poly F) = eval ω (tau1 F) - 1 := by simp [u1Poly]
  rw [hu] at ht; simp only [map_add, map_mul, map_ofNat] at ht; linarith

private lemma tau2_eq_lin {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) :
    1 + (2 : ℝ) * eval ω (J2 (gaussE d) F) + (1 : ℝ) * eval ω (J4c (gaussE d) F)
      + (0 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau2 F) := by
  have hu := u2Poly_eq hunit
  have ht : eval ω (u2Poly F) = eval ω (tau2 F) - 1 := by simp [u2Poly]
  rw [hu] at ht; simp only [map_add, map_mul, map_ofNat] at ht; linarith

private lemma tau3_eq_lin {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    (ω : Fin d → ℝ) :
    1 + (1 : ℝ) * eval ω (J2 (gaussE d) F) + (0 : ℝ) * eval ω (J4c (gaussE d) F)
      + (0 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau3 F) := by
  have hu := u3Poly_eq hunit
  have ht : eval ω (u3Poly F) = eval ω (tau3 F) - 1 := by simp [u3Poly]
  rw [hu] at ht; linarith

private lemma int_cone12_to_real {a b l : Int} (h : 12 * (l * l) ≤ a * b) :
    (12 : ℝ) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  rw [sq]; exact_mod_cast h

private lemma int_cone8_to_real {a b l : Int} (h : 8 * (l * l) ≤ a * b) :
    (8 : ℝ) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  rw [sq]; exact_mod_cast h

private lemma int_om_cone_to_real {omInt a b l : Int}
    (h : (4 * omInt) * (l * l) ≤ fourthOmScale * (a * b)) :
    (4 * ((omInt : ℝ) / (fourthOmScale : ℝ))) * (l : ℝ) ^ 2 ≤ (a : ℝ) * (b : ℝ) := by
  have hpos : (0 : ℝ) < (fourthOmScale : ℝ) := by unfold fourthOmScale; norm_num
  have hR : (4 * (omInt : ℝ)) * ((l : ℝ) * (l : ℝ))
      ≤ (fourthOmScale : ℝ) * ((a : ℝ) * (b : ℝ)) := by exact_mod_cast h
  rw [show (4 * ((omInt : ℝ) / (fourthOmScale : ℝ))) * (l : ℝ) ^ 2
    = ((4 * (omInt : ℝ)) * ((l : ℝ) * (l : ℝ))) / (fourthOmScale : ℝ) by ring,
    div_le_iff₀ hpos]
  exact hR.trans_eq (by ring)

private lemma pLinW_cone2_nonneg {a0 b0 l0 a1 b1 l1 : Int} {c w X Y Z : ℝ}
    (hc : 0 ≤ c) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (ha0 : 0 ≤ a0) (hb0 : 0 ≤ b0) (hl0 : c * (l0 : ℝ) ^ 2 ≤ (a0 : ℝ) * (b0 : ℝ))
    (ha1 : 0 ≤ a1) (hb1 : 0 ≤ b1) (hl1 : c * (l1 : ℝ) ^ 2 ≤ (a1 : ℝ) * (b1 : ℝ))
    (hX : 0 ≤ X) (hY : 0 ≤ Y) (hZ : ((1 / 2 : ℝ) * Z) ^ 2 ≤ c * X * Y) :
    0 ≤ evalInt (pLinW a0 a1) w * X + evalInt (pLinW b0 b1) w * Y
      - evalInt (pLinW l0 l1) w * Z := by
  have h := cone2_interp_nonneg hc hw0 hw1
    (by exact_mod_cast ha0) (by exact_mod_cast hb0) hl0
    (by exact_mod_cast ha1) (by exact_mod_cast hb1) hl1
    hX hY hZ
  rw [evalInt_pLinW, evalInt_pLinW, evalInt_pLinW]
  linarith

private lemma evalBRaw4_syz3_block {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ) (t : ℝ)
    (B : BRaw4) (s3 : List (List Int)) :
    let B' := if s3.isEmpty then B else
      let f (B : BRaw4) (idx r1 a1 r2 a2 : Nat) :=
        let pt := s3.getD idx []
        if pt.isEmpty then B else brawAdd (brawAdd B r1 a1 pt) r2 a2 (pNeg pt)
      f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
        4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3
    evalBRaw4 B' (fourthVecX F ω) (fourthVecY F ω) t
      = evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t := by
  intro B'
  let f (B0 : BRaw4) (idx r1 a1 r2 a2 : Nat) : BRaw4 :=
    let pt := s3.getD idx []
    if pt.isEmpty then B0 else brawAdd (brawAdd B0 r1 a1 pt) r2 a2 (pNeg pt)
  change evalBRaw4 (if s3.isEmpty then B else
    f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
      4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3) (fourthVecX F ω) (fourthVecY F ω) t
    = evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t
  by_cases hE : s3.isEmpty = true
  · simp only [hE, ↓reduceIte]
  · simp only [hE, Bool.false_eq_true, ↓reduceIte]
    have hf : ∀ (B0 : BRaw4) (idx r1 a1 r2 a2 : ℕ)
        (hr1 : r1 < 4) (ha1 : a1 < 6) (hr2 : r2 < 4) (ha2 : a2 < 6),
        fourthVecX F ω ⟨r1, hr1⟩ * fourthVecY F ω ⟨a1, ha1⟩
          = fourthVecX F ω ⟨r2, hr2⟩ * fourthVecY F ω ⟨a2, ha2⟩ →
        evalBRaw4 (f B0 idx r1 a1 r2 a2) (fourthVecX F ω) (fourthVecY F ω) t
          = evalBRaw4 B0 (fourthVecX F ω) (fourthVecY F ω) t :=
      fun B0 idx r1 a1 r2 a2 hr1 ha1 hr2 ha2 heq ↦
        evalBRaw4_syz3_pair F ω t B0 hr1 ha1 hr2 ha2 (s3.getD idx []) heq
    rw [hf _ 7 1 5 3 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 6 1 5 2 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 5 2 2 3 5 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 4 1 2 3 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 3 3 1 2 5 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 2 1 1 2 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 1 3 0 1 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 0 2 0 1 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring)]

private lemma evalBRaw4_syz3_seg_block {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (ω : Fin d → ℝ)
    (t : ℝ) (B : BRaw4) (s3W : List (List (List Int))) (m : ℕ) :
    let B' := if s3W.isEmpty then B else
      let f (B : BRaw4) (idx r1 a1 r2 a2 : Nat) :=
        let pm := (s3W.getD idx []).getD m []
        if pm.isEmpty then B else brawAdd (brawAdd B r1 a1 pm) r2 a2 (pNeg pm)
      f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
        4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3
    evalBRaw4 B' (fourthVecX F ω) (fourthVecY F ω) t
      = evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t := by
  intro B'
  let f (B0 : BRaw4) (idx r1 a1 r2 a2 : Nat) : BRaw4 :=
    let pm := (s3W.getD idx []).getD m []
    if pm.isEmpty then B0 else brawAdd (brawAdd B0 r1 a1 pm) r2 a2 (pNeg pm)
  change evalBRaw4 (if s3W.isEmpty then B else
    f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
      4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3) (fourthVecX F ω) (fourthVecY F ω) t
    = evalBRaw4 B (fourthVecX F ω) (fourthVecY F ω) t
  by_cases hE : s3W.isEmpty = true
  · simp only [hE, ↓reduceIte]
  · simp only [hE, Bool.false_eq_true, ↓reduceIte]
    have hf : ∀ (B0 : BRaw4) (idx r1 a1 r2 a2 : ℕ)
        (hr1 : r1 < 4) (ha1 : a1 < 6) (hr2 : r2 < 4) (ha2 : a2 < 6),
        fourthVecX F ω ⟨r1, hr1⟩ * fourthVecY F ω ⟨a1, ha1⟩
          = fourthVecX F ω ⟨r2, hr2⟩ * fourthVecY F ω ⟨a2, ha2⟩ →
        evalBRaw4 (f B0 idx r1 a1 r2 a2) (fourthVecX F ω) (fourthVecY F ω) t
          = evalBRaw4 B0 (fourthVecX F ω) (fourthVecY F ω) t :=
      fun B0 idx r1 a1 r2 a2 hr1 ha1 hr2 ha2 heq ↦
        evalBRaw4_syz3_pair F ω t B0 hr1 ha1 hr2 ha2 ((s3W.getD idx []).getD m []) heq
    rw [hf _ 7 1 5 3 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 6 1 5 2 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 5 2 2 3 5 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 4 1 2 3 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 3 3 1 2 5 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 2 1 1 2 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 1 3 0 1 4 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring),
        hf _ 0 2 0 1 3 (by omega) (by omega) (by omega) (by omega)
          (by simp [fourthVecX, fourthVecY]; ring)]

private lemma evalBlock10_sym4AddLinProd (Q : Sym4) (B : BRaw4) (C6 : List (List Int))
    (hMQ : Int) (a0 a1 a2 a3 b0 b1 b2 b3 : Int) (p : List Int) (sh : Int)
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (t : ℝ) :
    evalBlock10 (sym4AddLinProd Q a0 a1 a2 a3 b0 b1 b2 b3 p sh) B C6 hMQ x y t
      = evalBlock10 Q B C6 hMQ x y t
        + 2 * (sh : ℝ) * evalInt p t
          * ((a0 : ℝ) * x 0 + (a1 : ℝ) * x 1 + (a2 : ℝ) * x 2 + (a3 : ℝ) * x 3)
          * ((b0 : ℝ) * x 0 + (b1 : ℝ) * x 1 + (b2 : ℝ) * x 2 + (b3 : ℝ) * x 3) := by
  unfold evalBlock10
  rw [evalSym4_sym4AddLinProd]
  ring

private def tailAddBSq (D : Int) (tk : List Int) (u1 u2 u3 : Int)
    (TB2 : Sym4 × BRaw4) (bSq : Nat) : Sym4 × BRaw4 :=
  match TB2 with
  | (T2, B2) =>
    let stVal := tk.getD bSq 0
    if intIsZero stVal then (T2, B2)
    else
      let T2 := sym4AddUpper T2 (bSq + 1) (bSq + 1) [Int.mul (-fourthMQ D) stVal]
      let B2 := brawAdd B2 1 bSq [Int.mul (-u1) stVal]
      let B2 := brawAdd B2 2 bSq [Int.mul (-u2) stVal]
      let B2 := brawAdd B2 3 bSq [Int.mul (-u3) stVal]
      (T2, B2)

private def tailAddSt (c : FourthSOSCell) (D : Int) (sSide : Nat)
    (rDY : List Int) (uEnd : Int)
    (TB : Sym4 × BRaw4) (kIdx : Nat) (t1 t2 t3 u1 u2 u3 : Int) : Sym4 × BRaw4 :=
  match TB with
  | (T, B) =>
    let hMQ := fourthMQ D / 2
    let D2 := Int.mul D D
    let x2SubSq := pSub (pMul rDY rDY) [Int.mul uEnd uEnd]
    let tk0 := c.tailTk0.getD sSide []
    let tk2 := c.tailTk2.getD sSide []
    let tjSq := c.tailTjSq.getD sSide []
    let T := sym4AddLinProd T 1 0 0 0 1 t1 t2 t3 [tk0.getD kIdx 0] (-hMQ)
    let T := sym4AddLinProd T 1 0 0 0 1 t1 t2 t3
      (pScale (tk2.getD kIdx 0) x2SubSq) (-(fourthMQ D / (2 * D2)))
    let tk := tjSq.getD kIdx []
    tailAddBSq D tk u1 u2 u3
      (tailAddBSq D tk u1 u2 u3 (tailAddBSq D tk u1 u2 u3 (T, B) 0) 1) 2

private lemma pointwise_tail_le {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (_hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hBareiss : bareissPosDef (buildSchurM12 (buildC6Flat c) (unpackU6 c.u6) c.schurShift) = true)
    (isRight : Bool)
    (hok : checkFourthTailOK c (mkFourthCellPre c)
      ((mkFourthCellPre c).g0.getD (if isRight then c.knots.length - 1 else 0) 0) isRight = true)
    (ω : Fin d → ℝ)
    (hx : if isRight then knotValD c.knotDen c.knots (c.knots.length - 1) ≤ eval ω F
          else eval ω F ≤ knotValD c.knotDen c.knots 0) :
    |eval ω F| ≤ eval ω (fourthBasePoly c F) + fourthTotalBrackets c F ω := by
  set D : Int := (c.knotDen : Int) with hD_def
  set K : ℕ := c.knots.length - 1 with hK_def
  set g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  set g0End := g0.getD (if isRight then K else 0) 0
  have hD_pos : 0 < D := hsf.hD
  have hmod : D % 20 = 0 := hsf.hmod
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_pos : (0 : ℝ) < (fourthParamScale : ℝ) := by unfold fourthParamScale; norm_num
  have hSR_ne : (fourthParamScale : ℝ) ≠ 0 := hSR_pos.ne'
  have hmq_pos : (0 : ℝ) < (fourthMQ D : ℝ) := by
    unfold fourthMQ; simp only [int_mul_eq]; push_cast; positivity
  have hhMQ_nn : (0 : ℝ) ≤ ((fourthMQ D / 2 : Int) : ℝ) := by
    rw [fourthMQ_div_two hmod]; positivity
  have hK_pos : 0 < K := by have := hsf.hK2; omega
  have ha : ∀ k < K, knotValD D c.knots k < knotValD D c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hD_pos hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  have hak0 : knotValD D c.knots c.k0Idx = 0 := by
    unfold knotValD; rw [hsf.hk0_zero]; simp
  set kEnd : ℕ := if isRight then K else 0
  set sSide : ℕ := if isRight then 1 else 0
  set sgn : Int := if isRight then 1 else -1
  set hD_step : Int := if isRight then 4 * D else -4 * D
  set uEnd : Int := c.knots.getD kEnd 0
  set rDY : List Int := [uEnd, hD_step]
  set y : ℝ := if isRight then (eval ω F - knotValD D c.knots K) / 4
               else (eval ω F - knotValD D c.knots 0) / (-4)
  have hsSide_lt : sSide < 2 := by dsimp only [sSide]; cases isRight <;> decide
  have hy_nn : 0 ≤ y := by
    dsimp only [y]
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx ⊢; linarith
    · simp only [↓reduceIte] at hx ⊢; linarith
  have hrDY_ev : evalInt rDY y = (D : ℝ) * eval ω F := by
    dsimp only [rDY, uEnd, kEnd, hD_step, y]
    cases isRight <;>
      simp only [Bool.false_eq_true, ↓reduceIte, evalInt_cons, evalInt_nil, knotValD] <;>
      push_cast <;>
      (field_simp [hDR_ne]; ring)
  have hsgn_abs : (sgn : ℝ) * eval ω F = |eval ω F| ∧
      (knotValD D c.knots kEnd) ^ 2 ≤ (eval ω F) ^ 2 := by
    dsimp only [sgn, kEnd]
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx ⊢
      have ha0_neg : knotValD D c.knots 0 < 0 := by
        have hk0_le : c.k0Idx ≤ K := hsf.hk0_lt.le
        rw [← hak0]
        exact knotValD_strictMono hD_pos hsf.hmono 0 c.k0Idx hsf.hk0_pos hk0_le
      have hx_neg : eval ω F < 0 := hx.trans_lt ha0_neg
      refine ⟨by rw [abs_of_neg hx_neg]; push_cast; ring, ?_⟩
      have hprod : 0 ≤ (knotValD D c.knots 0 - eval ω F) * (-knotValD D c.knots 0 - eval ω F) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith only [hprod]
    · simp only [↓reduceIte] at hx ⊢
      have haK_pos : 0 < knotValD D c.knots K := by
        rw [← hak0]
        exact knotValD_strictMono hD_pos hsf.hmono c.k0Idx K hsf.hk0_lt le_rfl
      have hx_pos : 0 < eval ω F := haK_pos.trans_le hx
      refine ⟨by rw [abs_of_pos hx_pos]; push_cast; ring, ?_⟩
      have hprod : 0 ≤ (eval ω F - knotValD D c.knots K) * (eval ω F + knotValD D c.knots K) :=
        mul_nonneg (by linarith) (by linarith)
      nlinarith only [hprod]
  have hx2Sub_nn : 0 ≤ evalInt (pSub (pMul rDY rDY) [Int.mul uEnd uEnd]) y := by
    simp only [evalInt_sub, evalInt_mul, evalInt_cons, evalInt_nil, mul_zero, add_zero, hrDY_ev]
    have hu_eq : (uEnd : ℝ) = (D : ℝ) * knotValD D c.knots kEnd := by
      dsimp only [uEnd, knotValD]; field_simp [hDR_ne]
    simp only [int_mul_eq]
    push_cast
    rw [hu_eq]
    have hdiff : (D : ℝ) * eval ω F * ((D : ℝ) * eval ω F)
          - (D : ℝ) * knotValD D c.knots kEnd * ((D : ℝ) * knotValD D c.knots kEnd)
        = (D : ℝ) ^ 2 * ((eval ω F) ^ 2 - (knotValD D c.knots kEnd) ^ 2) := by ring
    rw [hdiff]
    exact mul_nonneg (sq_nonneg _) (sub_nonneg.2 hsgn_abs.2)
  -- Unpack `checkFourthTailOK` via `checkSym4Ray_sound` + `evalBlock10_nonneg_of_schur`:
  have hg0End_eq : (mkFourthCellPre c).g0.getD (if isRight then c.knots.length - 1 else 0) 0
      = g0End := rfl
  have hu6_eq : (mkFourthCellPre c).u6Mat = unpackU6 c.u6 := rfl
  have hhMQ_eq : fourthMQ (Int.ofNat c.knotDen) / 2 = fourthMQ D / 2 := rfl
  unfold checkFourthTailOK at hok
  dsimp only at hok
  rw [hg0End_eq, hu6_eq, hhMQ_eq] at hok
  rcases htail : assembleTailFlat c g0End isRight with ⟨T0_fin, B_fin⟩
  rw [htail] at hok
  dsimp only at hok
  have hschur_nn := checkSym4Ray_sound hok hy_nn (fourthVecX F ω)
  have hblk_nn : 0 ≤ evalBlock10 T0_fin B_fin (buildC6Flat c) (fourthMQ D / 2)
      (fourthVecX F ω) (fourthVecY F ω) y :=
    evalBlock10_nonneg_of_schur hhMQ_nn hBareiss hschur_nn
  -- Evaluate `assembleTailFlat`:
  obtain ⟨htau1_nn, htau2_nn, htau3_nn⟩ := tau_eval_nonneg F ω
  have hd_hMQ := fourthMQ_div_two hmod
  have hd_2D2 := fourthMQ_div_two_D2 hD_pos hmod
  have hd_15D2 := fourthMQ_div_15_D2 hD_pos hmod
  have haddQTail : ∀ (T : Sym4) (B : BRaw4) (q ai bi : ℕ) (hq : q < 6) (hai : ai < 3) (hbi : bi < 3)
      (qy : List Int),
      fourthVecY F ω ⟨q, hq⟩
          = fourthVecX F ω ⟨ai + 1, by omega⟩ * fourthVecX F ω ⟨bi + 1, by omega⟩ →
      evalBlock10 (sym4AddSym T (ai + 1) (bi + 1) (pScale (-fourthMQ D) qy)
          (pScale (-(fourthMQ D / 2)) qy))
        (brawAdd B 0 q qy) (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) y
      = evalBlock10 T B (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) y := by
    intro T B q ai bi hq hai hbi qy hprod
    unfold evalBlock10
    rw [evalSym4_sym4AddSym T (by omega) (by omega), evalBRaw4_brawAdd B (by omega) hq,
      hprod, show fourthVecX F ω ⟨0, by omega⟩ = 1 from rfl]
    split_ifs with heq
    · have hab : ai = bi := by omega
      subst hab; simp only [evalInt_scale, Int.cast_neg, hd_hMQ]; ring
    · simp only [evalInt_scale, Int.cast_neg, hd_hMQ]; ring
  have haddBSq_t : ∀ (T : Sym4) (B : BRaw4) (u1 u2 u3 : Int)
      (tauVal : ℝ) (bSq : Fin 3) (tk : List Int),
      1 + (u1 : ℝ) * eval ω (J2 (gaussE d) F) + (u2 : ℝ) * eval ω (J4c (gaussE d) F)
        + (u3 : ℝ) * eval ω (J6 (gaussE d) F) = tauVal →
      0 ≤ tauVal → 0 ≤ tk.getD bSq.1 0 →
      evalBlock10 (tailAddBSq D tk u1 u2 u3 (T, B) bSq.1).1
        (tailAddBSq D tk u1 u2 u3 (T, B) bSq.1).2
        (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) y
      ≤ evalBlock10 T B (buildC6Flat c) (fourthMQ D / 2)
          (fourthVecX F ω) (fourthVecY F ω) y := by
    intro T B u1 u2 u3 tauVal bSq tk htau htau_nn hst_nn
    unfold tailAddBSq
    dsimp only
    set stVal := tk.getD bSq.1 0
    split_ifs
    · exact le_rfl
    · have hst_ev : 0 ≤ evalInt [stVal] y := by
        simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]; exact_mod_cast hst_nn
      have hsc : ∀ z : Int, [Int.mul z stVal] = pScale z [stVal] := fun _ ↦ rfl
      rw [hsc (-fourthMQ D), hsc (-u1), hsc (-u2), hsc (-u3)]
      exact evalBlock10_addBSq_le hunit hD_pos hmod T B (buildC6Flat c) u1 u2 u3 htau htau_nn
        bSq.2 [stVal] y hst_ev
  -- Match splines on tail:
  obtain ⟨_, hg0_left, _, hg0_right⟩ :=
    g0FullSpline_spec hD_pos c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  set phi0End := c.phi0.getD kEnd 0
  set g0TailY : List Int := [g0End, 240 * D * sgn * phi0End]
  have hspline_tail :
      evalInt g0TailY y = 60 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG0 c (eval ω F) ∧
      (phi0End : ℝ) = (fourthParamScale : ℝ) * fourthPhi0 c (eval ω F) ∧
      fourthTotalBrackets c F ω = br0Term c F ω := by
    have hbrk0 : ∀ k : Fin 3, brkTerm c F k ω = 0 := fun k ↦ by
      obtain ⟨_, hL1, _, hR1⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.phik.getD k.1 []) (c.phikB2.getD k.1 []) (c.phikB3.getD k.1 []) ha
        (hsf.hphik_0 k) (hsf.hphik_K k) (hsf.hgk_K k)
      obtain ⟨_, hL2, _, hR2⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.psik.getD k.1 []) (c.psikB2.getD k.1 []) (c.psikB3.getD k.1 []) ha
        (hsf.hpsik_0 k) (hsf.hpsik_K k) (hsf.hhk_K k)
      cases isRight
      · simp only [Bool.false_eq_true, ↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hL1 (eval ω F) hx
        obtain ⟨z3, z4⟩ := hL2 (eval ω F) hx
        unfold brkTerm fourthGk fourthPhik fourthHk fourthPsik
        dsimp only [D, K] at z1 z2 z3 z4
        rw [z1, z2, z3, z4]; ring
      · simp only [↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hR1 (eval ω F) hx
        obtain ⟨z3, z4⟩ := hR2 (eval ω F) hx
        unfold brkTerm fourthGk fourthPhik fourthHk fourthPsik
        dsimp only [D, K] at z1 z2 z3 z4
        rw [z1, z2, z3, z4]; ring
    have hbr89_0 : ∀ q : Fin 6, br89Term c F q ω = 0 := fun q ↦ by
      obtain ⟨_, hL1, _, hR1⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
        (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
        (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
      obtain ⟨_, hL2, _, hR2⟩ := h9FullSpline_spec hD_pos c.knots hK_pos
        (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
      cases isRight
      · simp only [Bool.false_eq_true, ↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hL1 (eval ω F) hx
        have z3 := hL2 (eval ω F) hx
        unfold br89Term fourthG8 fourthPhi8 fourthH9
        dsimp only [D, K] at z1 z2 z3
        rw [z1, z2, z3]; ring
      · simp only [↓reduceIte] at hx
        obtain ⟨z1, z2⟩ := hR1 (eval ω F) hx
        have z3 := hR2 (eval ω F) hx
        unfold br89Term fourthG8 fourthPhi8 fourthH9
        dsimp only [D, K] at z1 z2 z3
        rw [z1, z2, z3]; ring
    have htot : fourthTotalBrackets c F ω = br0Term c F ω := by
      unfold fourthTotalBrackets
      rw [hbrk0 0, hbrk0 1, hbrk0 2, hbr89_0 0, hbr89_0 1, hbr89_0 2,
        hbr89_0 3, hbr89_0 4, hbr89_0 5]
      ring
    cases isRight
    · simp only [Bool.false_eq_true, ↓reduceIte] at hx
      obtain ⟨hgL, hpL⟩ := hg0_left (eval ω F) hx
      have hg_eq : fourthG0 c (eval ω F) = (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
          * evalInt g0TailY y := by
        unfold fourthG0; dsimp only [D, K] at hgL ⊢
        rw [hgL]; unfold g0PieceL
        dsimp only [g0TailY, g0End, phi0End, kEnd, sgn, y, D, K, g0]
        simp only [Bool.false_eq_true, ↓reduceIte, evalInt_cons, evalInt_nil]
        push_cast; ring
      have hp_eq : fourthPhi0 c (eval ω F) = (phi0End : ℝ) / (fourthParamScale : ℝ) := by
        unfold fourthPhi0; dsimp only [D, K, phi0End, kEnd] at hpL ⊢
        simpa using hpL
      exact ⟨by rw [hg_eq]; field_simp [hDR_ne, hSR_ne],
        by rw [hp_eq]; field_simp [hSR_ne], htot⟩
    · simp only [↓reduceIte] at hx
      obtain ⟨hgR, hpR⟩ := hg0_right (eval ω F) hx
      have hg_eq : fourthG0 c (eval ω F) = (1 / ((60 * (D : ℝ)) * (fourthParamScale : ℝ)))
          * evalInt g0TailY y := by
        unfold fourthG0; dsimp only [D, K] at hgR ⊢
        rw [hgR]; unfold g0PieceSeg
        dsimp only [g0TailY, g0End, phi0End, kEnd, sgn, y, D, K, g0]
        simp only [lt_irrefl, ↓reduceIte, evalInt_cons, evalInt_nil]
        push_cast; ring
      have hp_eq : fourthPhi0 c (eval ω F) = (phi0End : ℝ) / (fourthParamScale : ℝ) := by
        unfold fourthPhi0; dsimp only [D, K, phi0End, kEnd] at hpR ⊢
        simpa using hpR
      exact ⟨by rw [hg_eq]; field_simp [hDR_ne, hSR_ne],
        by rw [hp_eq]; field_simp [hSR_ne], htot⟩
  -- Peel `assembleTailFlat` step-by-step using staged `tailAddSt` (`rcases` prevents `ite` blowup):
  set qTails := if isRight then c.q0cTailR else c.q0cTailL
  set T_gb := buildGlobalBaseSym4 c rDY sgn
  set B_init := brawAdd zeroBRaw4 1 0 [Int.sub c.lj13P c.lj13M]
  set T_q0 := sym4AddSym T_gb (0 + 1) (0 + 1)
    (pScale (-fourthMQ D) (qTails.getD 0 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 0 []))
  set B_q0 := brawAdd B_init 0 0 (qTails.getD 0 [])
  set T_q1 := sym4AddSym T_q0 (1 + 1) (1 + 1)
    (pScale (-fourthMQ D) (qTails.getD 1 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 1 []))
  set B_q1 := brawAdd B_q0 0 1 (qTails.getD 1 [])
  set T_q2 := sym4AddSym T_q1 (2 + 1) (2 + 1)
    (pScale (-fourthMQ D) (qTails.getD 2 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 2 []))
  set B_q2 := brawAdd B_q1 0 2 (qTails.getD 2 [])
  set T_q3 := sym4AddSym T_q2 (0 + 1) (1 + 1)
    (pScale (-fourthMQ D) (qTails.getD 3 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 3 []))
  set B_q3 := brawAdd B_q2 0 3 (qTails.getD 3 [])
  set T_q4 := sym4AddSym T_q3 (0 + 1) (2 + 1)
    (pScale (-fourthMQ D) (qTails.getD 4 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 4 []))
  set B_q4 := brawAdd B_q3 0 4 (qTails.getD 4 [])
  set T_q5 := sym4AddSym T_q4 (1 + 1) (2 + 1)
    (pScale (-fourthMQ D) (qTails.getD 5 [])) (pScale (-(fourthMQ D / 2)) (qTails.getD 5 []))
  set B_q5 := brawAdd B_q4 0 5 (qTails.getD 5 [])
  set T_g0a := sym4AddUpper T_q5 0 0
    (pSub (pScale (fourthMQ D / (15 * Int.mul D D)) (pMul rDY g0TailY))
      [4 * fourthMQ D * phi0End])
  set T_g0 := sym4AddLinProd T_g0a 1 0 0 0 0 3 3 1 [phi0End] (-4 * (fourthMQ D / 2))
  have htail_eq : assembleTailFlat c g0End isRight =
      (let (T0, B) := tailAddSt c D sSide rDY uEnd (T_g0, B_q5) 0 3 3 1 3 3 1
       let (T0, B) := tailAddSt c D sSide rDY uEnd (T0, B) 1 2 1 0 2 1 0
       let (T0, B) := tailAddSt c D sSide rDY uEnd (T0, B) 2 1 0 0 1 0 0
       let T0 := sym4AddLinProd T0 1 3 3 1 1 2 1 0
         [(c.tailTij.getD sSide []).getD 0 0] (-(fourthMQ D / 2))
       let T0 := sym4AddLinProd T0 1 3 3 1 1 1 0 0
         [(c.tailTij.getD sSide []).getD 1 0] (-(fourthMQ D / 2))
       let T0 := sym4AddLinProd T0 1 2 1 0 1 1 0 0
         [(c.tailTij.getD sSide []).getD 2 0] (-(fourthMQ D / 2))
       let s3t := if isRight then c.syz3TailR else c.syz3TailL
       let B := if s3t.isEmpty then B else
         let f (B : BRaw4) (idx r1 a1 r2 a2 : Nat) :=
           let pt := s3t.getD idx []
           if pt.isEmpty then B else brawAdd (brawAdd B r1 a1 pt) r2 a2 (pNeg pt)
         f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
           4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3
       (T0, B)) := rfl
  rw [htail_eq] at htail
  rcases hst0 : tailAddSt c D sSide rDY uEnd (T_g0, B_q5) 0 3 3 1 3 3 1 with ⟨T_st0, B_st0⟩
  rw [hst0] at htail; dsimp only at htail
  rcases hst1 : tailAddSt c D sSide rDY uEnd (T_st0, B_st0) 1 2 1 0 2 1 0 with ⟨T_st1, B_st1⟩
  rw [hst1] at htail; dsimp only at htail
  rcases hst2 : tailAddSt c D sSide rDY uEnd (T_st1, B_st1) 2 1 0 0 1 0 0 with ⟨T_st2, B_st2⟩
  rw [hst2] at htail; dsimp only at htail
  injection htail with hT_eq hB_eq
  rw [← hT_eq, ← hB_eq] at hblk_nn
  -- 1. Cancel `syz3Tail`:
  have hsyz_eq := evalBRaw4_syz3_block F ω y B_st2 (if isRight then c.syz3TailR else c.syz3TailL)
  dsimp only [evalBlock10] at hblk_nn
  rw [hsyz_eq] at hblk_nn
  change 0 ≤ evalBlock10 _ B_st2 (buildC6Flat c) (fourthMQ D / 2)
    (fourthVecX F ω) (fourthVecY F ω) y at hblk_nn
  -- 2. Peel `tij` (`τ_i τ_j ≥ 0`):
  have hpeel_lin : ∀ (T : Sym4) (B : BRaw4) (a0 a1 a2 a3 b0 b1 b2 b3 : Int)
      (p : List Int) (sh : Int),
      0 ≤ evalInt p y → (sh : ℝ) ≤ 0 →
      0 ≤ (a0 : ℝ) * fourthVecX F ω 0 + (a1 : ℝ) * fourthVecX F ω 1
          + (a2 : ℝ) * fourthVecX F ω 2 + (a3 : ℝ) * fourthVecX F ω 3 →
      0 ≤ (b0 : ℝ) * fourthVecX F ω 0 + (b1 : ℝ) * fourthVecX F ω 1
          + (b2 : ℝ) * fourthVecX F ω 2 + (b3 : ℝ) * fourthVecX F ω 3 →
      evalBlock10 (sym4AddLinProd T a0 a1 a2 a3 b0 b1 b2 b3 p sh) B (buildC6Flat c)
        (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) y
      ≤ evalBlock10 T B (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) y := by
    intro T B a0 a1 a2 a3 b0 b1 b2 b3 p sh hp hsh hA hB
    unfold evalBlock10
    rw [evalSym4_sym4AddLinProd]
    have hnn : 0 ≤ (-2 * (sh : ℝ)) * evalInt p y
        * ((a0 : ℝ) * fourthVecX F ω 0 + (a1 : ℝ) * fourthVecX F ω 1
            + (a2 : ℝ) * fourthVecX F ω 2 + (a3 : ℝ) * fourthVecX F ω 3)
        * ((b0 : ℝ) * fourthVecX F ω 0 + (b1 : ℝ) * fourthVecX F ω 1
            + (b2 : ℝ) * fourthVecX F ω 2 + (b3 : ℝ) * fourthVecX F ω 3) :=
      mul_nonneg (mul_nonneg (mul_nonneg (by linarith) hp) hA) hB
    linarith
  have h1_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (0 : Int) * fourthVecX F ω 1
      + (0 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by
    simp [fourthVecX]
  have ht1_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (3 : Int) * fourthVecX F ω 1
      + (3 : Int) * fourthVecX F ω 2 + (1 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau1_eq_lin hunit ω, htau1_nn]
  have ht2_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (2 : Int) * fourthVecX F ω 1
      + (1 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau2_eq_lin hunit ω, htau2_nn]
  have ht3_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (1 : Int) * fourthVecX F ω 1
      + (0 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau3_eq_lin hunit ω, htau3_nn]
  have hnhMQ_le : ((-(fourthMQ D / 2) : Int) : ℝ) ≤ 0 := by push_cast; linarith only [hhMQ_nn]
  have hn2D2_le : ((-(fourthMQ D / (2 * Int.mul D D)) : Int) : ℝ) ≤ 0 := by
    simp only [int_mul_eq]; push_cast; rw [hd_2D2]
    have : (0 : ℝ) ≤ (fourthMQ D : ℝ) / (2 * (D : ℝ) ^ 2) := by positivity
    linarith
  have hblk1 := hblk_nn.trans (hpeel_lin _ B_st2 1 2 1 0 1 1 0 0 _ _
    (by simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
        exact_mod_cast hsf.htailTij_nn sSide hsSide_lt 2)
    hnhMQ_le ht2_nn ht3_nn)
  have hblk2 := hblk1.trans (hpeel_lin _ B_st2 1 3 3 1 1 1 0 0 _ _
    (by simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
        exact_mod_cast hsf.htailTij_nn sSide hsSide_lt 1)
    hnhMQ_le ht1_nn ht3_nn)
  have hblk3 := hblk2.trans (hpeel_lin T_st2 B_st2 1 3 3 1 1 2 1 0 _ _
    (by simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
        exact_mod_cast hsf.htailTij_nn sSide hsSide_lt 0)
    hnhMQ_le ht1_nn ht2_nn)
  -- 3. Peel `tailAddSt` for k = 2, 1, 0:
  have hpeel_tailSt : ∀ (T T_out : Sym4) (B B_out : BRaw4) (kIdx : Fin 3) (t1 t2 t3 : Int)
      (tauVal : ℝ),
      tailAddSt c D sSide rDY uEnd (T, B) kIdx.1 t1 t2 t3 t1 t2 t3 = (T_out, B_out) →
      1 + (t1 : ℝ) * eval ω (J2 (gaussE d) F) + (t2 : ℝ) * eval ω (J4c (gaussE d) F)
        + (t3 : ℝ) * eval ω (J6 (gaussE d) F) = tauVal →
      0 ≤ tauVal →
      evalBlock10 T_out B_out (buildC6Flat c) (fourthMQ D / 2)
          (fourthVecX F ω) (fourthVecY F ω) y
        ≤ evalBlock10 T B (buildC6Flat c) (fourthMQ D / 2)
            (fourthVecX F ω) (fourthVecY F ω) y := by
    intro T T_out B B_out kIdx t1 t2 t3 tauVal hst htau htau_nn
    unfold tailAddSt at hst
    dsimp only at hst
    set T1 := sym4AddLinProd T 1 0 0 0 1 t1 t2 t3
      [(c.tailTk0.getD sSide []).getD kIdx.1 0] (-(fourthMQ D / 2))
    set T2 := sym4AddLinProd T1 1 0 0 0 1 t1 t2 t3
      (pScale ((c.tailTk2.getD sSide []).getD kIdx.1 0)
        (pSub (pMul rDY rDY) [Int.mul uEnd uEnd]))
      (-(fourthMQ D / (2 * Int.mul D D)))
    set tk := (c.tailTjSq.getD sSide []).getD kIdx.1 []
    have htk0_ev : 0 ≤ evalInt [(c.tailTk0.getD sSide []).getD kIdx.1 0] y := by
      simp only [evalInt_cons, evalInt_nil, mul_zero, add_zero]
      exact_mod_cast hsf.htailTk0_nn sSide hsSide_lt kIdx
    have htk2_ev : 0 ≤ evalInt (pScale ((c.tailTk2.getD sSide []).getD kIdx.1 0)
        (pSub (pMul rDY rDY) [Int.mul uEnd uEnd])) y := by
      rw [evalInt_scale]
      exact mul_nonneg (by exact_mod_cast hsf.htailTk2_nn sSide hsSide_lt kIdx) hx2Sub_nn
    have htau_lin_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (t1 : ℝ) * fourthVecX F ω 1
        + (t2 : ℝ) * fourthVecX F ω 2 + (t3 : ℝ) * fourthVecX F ω 3 := by
      simp only [fourthVecX]; push_cast; linarith only [htau, htau_nn]
    rcases hb0 : tailAddBSq D tk t1 t2 t3 (T2, B) 0 with ⟨Ta, Ba⟩
    rcases hb1 : tailAddBSq D tk t1 t2 t3 (Ta, Ba) 1 with ⟨Tb, Bb⟩
    rcases hb2 : tailAddBSq D tk t1 t2 t3 (Tb, Bb) 2 with ⟨Tc, Bc⟩
    rw [hb0, hb1, hb2] at hst
    injection hst with hTc hBc
    rw [← hTc, ← hBc]
    have h2 := haddBSq_t Tb Bb t1 t2 t3 tauVal 2 tk htau htau_nn
      (hsf.htailTjSq_nn sSide hsSide_lt kIdx 2)
    simp only [Fin.val_two] at h2; rw [hb2] at h2; dsimp only at h2
    have h1 := haddBSq_t Ta Ba t1 t2 t3 tauVal 1 tk htau htau_nn
      (hsf.htailTjSq_nn sSide hsSide_lt kIdx 1)
    simp only [Fin.val_one] at h1; rw [hb1] at h1; dsimp only at h1
    have h0 := haddBSq_t T2 B t1 t2 t3 tauVal 0 tk htau htau_nn
      (hsf.htailTjSq_nn sSide hsSide_lt kIdx 0)
    simp only [Fin.val_zero] at h0; rw [hb0] at h0; dsimp only at h0
    exact h2.trans (h1.trans (h0.trans
      ((hpeel_lin T1 B 1 0 0 0 1 t1 t2 t3 _ _ htk2_ev hn2D2_le h1_nn htau_lin_nn).trans
        (hpeel_lin T B 1 0 0 0 1 t1 t2 t3 _ _ htk0_ev hnhMQ_le h1_nn htau_lin_nn))))
  have hblk4 := hblk3.trans (hpeel_tailSt T_st1 T_st2 B_st1 B_st2 2 1 0 0 _ hst2
    (by push_cast; exact tau3_eq_lin hunit ω) htau3_nn)
  have hblk5 := hblk4.trans (hpeel_tailSt T_st0 T_st1 B_st0 B_st1 1 2 1 0 _ hst1
    (by push_cast; exact tau2_eq_lin hunit ω) htau2_nn)
  have hblk6 := hblk5.trans (hpeel_tailSt T_g0 T_st0 B_q5 B_st0 0 3 3 1 _ hst0
    (by push_cast; exact tau1_eq_lin hunit ω) htau1_nn)
  -- 4. Evaluate `g0TailY`, `phi0End`, `addQTail`, and `buildGlobalBaseSym4`:
  dsimp only [T_g0, T_g0a] at hblk6
  rw [evalBlock10_sym4AddLinProd] at hblk6
  unfold evalBlock10 at hblk6
  rw [evalSym4_sym4AddUpper T_q5 (by omega) (by omega)] at hblk6
  have hq5 := haddQTail T_q4 B_q4 5 1 2 (by omega) (by omega) (by omega) (qTails.getD 5 []) rfl
  have hq4 := haddQTail T_q3 B_q3 4 0 2 (by omega) (by omega) (by omega) (qTails.getD 4 []) rfl
  have hq3 := haddQTail T_q2 B_q2 3 0 1 (by omega) (by omega) (by omega) (qTails.getD 3 []) rfl
  have hq2 := haddQTail T_q1 B_q1 2 2 2 (by omega) (by omega) (by omega) (qTails.getD 2 [])
    (by simp [fourthVecX, fourthVecY, sq])
  have hq1 := haddQTail T_q0 B_q0 1 1 1 (by omega) (by omega) (by omega) (qTails.getD 1 [])
    (by simp [fourthVecX, fourthVecY, sq])
  have hq0 := haddQTail T_gb B_init 0 0 0 (by omega) (by omega) (by omega) (qTails.getD 0 [])
    (by simp [fourthVecX, fourthVecY, sq])
  have hq_all : evalBlock10 T_q5 B_q5 (buildC6Flat c) (fourthMQ D / 2)
        (fourthVecX F ω) (fourthVecY F ω) y
      = (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
          * (eval ω (fourthBasePolyNoMw c F) - (sgn : ℝ) * eval ω F) := by
    dsimp only [T_q5, B_q5, T_q4, B_q4, T_q3, B_q3, T_q2, B_q2, T_q1, B_q1, T_q0, B_q0]
    rw [hq5, hq4, hq3, hq2, hq1, hq0]
    exact evalBlock10_globalBase c hD_pos hmod hunit rDY sgn ω y hrDY_ev
  unfold evalBlock10 at hq_all
  have hprod_nn : 0 ≤ ((fourthMQ D : ℝ) * (fourthParamScale : ℝ))
      * (eval ω (fourthBasePolyNoMw c F) + fourthTotalBrackets c F ω - |eval ω F|) := by
    simp only [↓reduceIte, evalInt_sub, evalInt_scale, evalInt_mul, evalInt_cons,
      evalInt_nil, mul_zero, add_zero, fourthVecX, int_mul_eq] at hblk6
    have hu1 : (3 : ℝ) * eval ω (J2 (gaussE d) F) + (3 : ℝ) * eval ω (J4c (gaussE d) F)
        + (1 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau1 F) - 1 := by
      linarith [tau1_eq_lin hunit ω]
    refine hblk6.trans_eq ?_
    rw [hspline_tail.2.2, ← hsgn_abs.1]
    unfold br0Term
    push_cast
    rw [hd_hMQ] at hq_all
    rw [hd_hMQ, hd_15D2, hrDY_ev, hspline_tail.1, hspline_tail.2.1]
    linear_combination hq_all - 4 * (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
      * fourthPhi0 c (eval ω F) * hu1
      + (by field_simp [hDR_ne]; ring :
          (fourthMQ D : ℝ) / (15 * (D : ℝ) ^ 2)
            * ((D : ℝ) * eval ω F * (60 * (D : ℝ) * (fourthParamScale : ℝ)
                * fourthG0 c (eval ω F)))
          - (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
            * (4 * eval ω F * fourthG0 c (eval ω F)) = 0)
  have hnoMw := nonneg_of_mul_nonneg_right hprod_nn (mul_pos hmq_pos hSR_pos)
  have hmw_nn := fourthMwPoly_eval_nonneg hsf F ω
  have hbase_split : eval ω (fourthBasePoly c F)
      = eval ω (fourthBasePolyNoMw c F) + eval ω (fourthMwPoly c F) := by
    unfold fourthBasePoly; simp [map_add]
  linarith

private lemma seg_splines_eval {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {m : ℕ} (hm : m < c.knots.length - 1) (x : ℝ)
    (hlo : knotValD c.knotDen c.knots m ≤ x)
    (hhi : x ≤ knotValD c.knotDen c.knots (m + 1)) :
    let D : Int := (c.knotDen : Int)
    let K : ℕ := c.knots.length - 1
    let pre := mkFourthCellPre c
    let dm : Int := c.knots.getD (m + 1) 0 - c.knots.getD m 0
    let w : ℝ := (x - knotValD D c.knots m) / (knotValD D c.knots (m + 1) - knotValD D c.knots m)
    evalInt (g0PolyW (pre.g0.getD m 0) dm (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = 60 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG0 c x ∧
    evalInt (pBubbleW (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
        (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
      = (fourthParamScale : ℝ) * fourthPhi0 c x ∧
    (∀ j : Fin 3,
      let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
      let gkj := buildCubPrimKnots c.knots v b2 K
      evalInt (cubPrimW (gkj.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
          (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c j x ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (fourthParamScale : ℝ) * fourthPhik c j x) ∧
    (∀ j : Fin 3,
      let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
      let hkj := buildCubPrimKnots c.knots v b2 K
      evalInt (cubPrimW (hkj.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
          (b2.getD m 0) (b3.getD m 0)) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthHk c j x ∧
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0) w
        = (fourthParamScale : ℝ) * fourthPsik c j x) ∧
    (∀ q : Fin 6,
      let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
      let g8q := buildCubPrimKnots c.knots v b2 K
      let h9q := buildH9Knots c.knots v b2 g8q K
      evalInt (pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0) w
        = (fourthParamScale : ℝ) * fourthPhi8 c q x ∧
      evalInt (cubPrimW (g8q.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c q x ∧
      evalInt (h9PolyW (h9q.getD m 0) (g8q.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
          (b2.getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c q x) := by
  intro D K pre dm w
  have hmK : m < K := hm
  have hD_pos : 0 < D := hsf.hD
  have hDR_ne : (D : ℝ) ≠ 0 := (by exact_mod_cast hD_pos : (0 : ℝ) < (D : ℝ)).ne'
  have hSR_ne : (fourthParamScale : ℝ) ≠ 0 := by unfold fourthParamScale; norm_num
  have hK_pos : 0 < K := by have := hsf.hK2; omega
  have ha : ∀ k < K, knotValD D c.knots k < knotValD D c.knots (k + 1) :=
    fun k hk ↦ knotValD_strictMono hD_pos hsf.hmono k (k + 1) (Nat.lt_succ_self k) hk
  obtain ⟨_, _, hg0_seg, _⟩ :=
    g0FullSpline_spec hD_pos c.knots c.k0Idx K c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 ha
  obtain ⟨hg0_eq, hp0_eq⟩ := hg0_seg m hmK x hlo hhi
  refine ⟨?_, ?_, fun j ↦ ?_, fun j ↦ ?_, fun q ↦ ?_⟩
  · have h1 : fourthG0 c x = g0PieceSeg D c.knots c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 pre.g0 K m x :=
      hg0_eq
    rw [h1]; unfold g0PieceSeg; simp only [hmK, ↓reduceIte]; field_simp [hDR_ne, hSR_ne]; rfl
  · have h1 : fourthPhi0 c x = phi0PieceSeg D c.knots c.phi0 c.phi0B2 c.phi0B3 c.phi0B4 K m x :=
      hp0_eq
    rw [h1]; unfold phi0PieceSeg; simp only [hmK, ↓reduceIte]; field_simp [hSR_ne]; rfl
  · obtain ⟨_, _, hseg, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) (c.phikB3.getD j.1 []) ha
      (hsf.hphik_0 j) (hsf.hphik_K j) (hsf.hgk_K j)
    obtain ⟨h1, h2⟩ := hseg m hmK x hlo hhi
    exact ⟨by rw [show fourthGk c j x = _ from h1]; unfold cubPrimPieceSeg
              simp only [hmK, ↓reduceIte]; field_simp [hDR_ne, hSR_ne]; rfl,
           by rw [show fourthPhik c j x = _ from h2]; unfold cubBubblePieceSeg
              simp only [hmK, ↓reduceIte]; field_simp [hSR_ne]; rfl⟩
  · obtain ⟨_, _, hseg, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) (c.psikB3.getD j.1 []) ha
      (hsf.hpsik_0 j) (hsf.hpsik_K j) (hsf.hhk_K j)
    obtain ⟨h1, h2⟩ := hseg m hmK x hlo hhi
    exact ⟨by rw [show fourthHk c j x = _ from h1]; unfold cubPrimPieceSeg
              simp only [hmK, ↓reduceIte]; field_simp [hDR_ne, hSR_ne]; rfl,
           by rw [show fourthPsik c j x = _ from h2]; unfold cubBubblePieceSeg
              simp only [hmK, ↓reduceIte]; field_simp [hSR_ne]; rfl⟩
  · obtain ⟨_, _, hseg1, _⟩ := cubPrimFullSpline_spec hD_pos c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) [] ha
      (hsf.hphi8_0 q) (hsf.hphi8_K q) (hsf.hg8_K q)
    obtain ⟨_, _, hseg2, _⟩ := h9FullSpline_spec hD_pos c.knots hK_pos
      (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) ha (hsf.hg8_K q) (hsf.hh9_K q)
    obtain ⟨h1, h2⟩ := hseg1 m hmK x hlo hhi
    have h3 := hseg2 m hmK x hlo hhi
    exact ⟨by rw [show fourthPhi8 c q x = _ from h2]; unfold cubBubblePieceSeg
              simp only [hmK, ↓reduceIte, List.getD_nil]; field_simp [hSR_ne]; rfl,
           by rw [show fourthG8 c q x = _ from h1]; unfold cubPrimPieceSeg
              simp only [hmK, ↓reduceIte, List.getD_nil]; field_simp [hDR_ne, hSR_ne]; rfl,
           by rw [show fourthH9 c q x = _ from h3]; unfold h9PieceSeg
              simp only [hmK, ↓reduceIte]; field_simp [hDR_ne, hSR_ne]; rfl⟩

private lemma seg_addQuad_step {c : FourthSOSCell} {D : Int} (hD_pos : 0 < D) (hmod : D % 20 = 0)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    {m : ℕ} {ω : Fin d → ℝ} {w : ℝ}
    (hrD_ev : evalInt [c.knots.getD m 0,
        Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] w = (D : ℝ) * eval ω F)
    (Q : Sym4) (B : BRaw4) (q : Fin 6) (qNat : ℕ) (hqNat : qNat = q.1)
    (ai bi : ℕ) (eig : Int) (heig : eig = quadEig6 q)
    (hai : ai < 3) (hbi : bi < 3) (q0cm p8 g8w h9w : List Int)
    (hprod : fourthVecY F ω q
      = fourthVecX F ω ⟨ai + 1, by omega⟩ * fourthVecX F ω ⟨bi + 1, by omega⟩)
    (hp8 : evalInt p8 w = (fourthParamScale : ℝ) * fourthPhi8 c q (eval ω F))
    (hg8 : evalInt g8w w = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c q (eval ω F))
    (hh9 : evalInt h9w w
      = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c q (eval ω F)) :
    let mq := fourthMQ D
    let hMQ := mq / 2
    let scH9 := mq / (12 * (D * D))
    let p89 := pSub (pSub (pScale (mq / (3 * (D * D))) (pMul [c.knots.getD m 0,
        Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] g8w)) (pScale (4 * mq) p8))
        (pScale (eig * scH9) h9w)
    let p89Half := pSub (pSub (pScale (mq / (6 * (D * D))) (pMul [c.knots.getD m 0,
        Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] g8w)) (pScale (2 * mq) p8))
        (pScale ((eig / 2) * scH9) h9w)
    let Q1 := sym4AddSym (sym4AddSym Q (ai + 1) (bi + 1) (pScale (-mq) q0cm)
        (pScale (-hMQ) q0cm)) (ai + 1) (bi + 1) p89 p89Half
    let B1 := brawAdd (brawAdd (brawAdd (brawAdd B 0 qNat q0cm) 1 qNat (pScale (-12) p8))
        2 qNat (pScale (-12) p8)) 3 qNat (pScale (-4) p8)
    evalBlock10 Q1 B1 (buildC6Flat c) hMQ (fourthVecX F ω) (fourthVecY F ω) w
      = evalBlock10 Q B (buildC6Flat c) hMQ (fourthVecX F ω) (fourthVecY F ω) w
        + (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
          * (-4 * eval ω (tau1 F) * fourthPhi8 c q (eval ω F)
              + 4 * eval ω F * fourthG8 c q (eval ω F)
              - (quadEig6 q : ℝ) * fourthH9 c q (eval ω F))
          * fourthVecY F ω q := by
  subst heig
  subst hqNat
  have hDR_ne : (D : ℝ) ≠ 0 := (by exact_mod_cast hD_pos : (0 : ℝ) < (D : ℝ)).ne'
  have hd_hMQ := fourthMQ_div_two hmod
  have hd_12D2 := fourthMQ_div_12_D2 hD_pos hmod
  have hd_6D2 := fourthMQ_div_6_D2 hD_pos hmod
  have hd_3D2 := fourthMQ_div_3_D2 hD_pos hmod
  dsimp only
  unfold evalBlock10
  rw [evalSym4_sym4AddSym _ (by omega) (by omega),
    evalSym4_sym4AddSym _ (by omega) (by omega),
    evalBRaw4_brawAdd _ (by omega) q.2, evalBRaw4_brawAdd _ (by omega) q.2,
    evalBRaw4_brawAdd _ (by omega) q.2, evalBRaw4_brawAdd _ (by omega) q.2]
  have htau1 := tau1_eq_lin hunit ω
  have heig2 : ((quadEig6 q / 2 : Int) : ℝ) = (quadEig6 q : ℝ) / 2 := by
    fin_cases q <;> norm_num [quadEig6]
  simp only [evalInt_sub, evalInt_scale, evalInt_mul, hrD_ev, hp8, hg8, hh9, Fin.eta]
  split_ifs with hab
  · have hab' : ai = bi := by omega
    subst hab'
    rw [hprod]
    push_cast
    rw [hd_hMQ, hd_3D2, hd_12D2, ← htau1]
    simp only [fourthVecX]
    field_simp [hDR_ne]
    ring
  · rw [hprod]
    push_cast
    rw [hd_hMQ, hd_6D2, hd_12D2, heig2, ← htau1]
    simp only [fourthVecX]
    field_simp [hDR_ne]
    ring

private lemma seg_addBrk_step {c : FourthSOSCell} {D : Int} (hD_pos : 0 < D) (hmod : D % 20 = 0)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hunit : gaussE d (F ^ 2) = 1)
    {m : ℕ} {ω : Fin d → ℝ} {w : ℝ}
    (hrD_ev : evalInt [c.knots.getD m 0,
        Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] w = (D : ℝ) * eval ω F)
    (Q : Sym4) (k : Fin 3) (kNat : ℕ) (hkNat : kNat = k.1)
    (b1 b2 b3 : Int) (pk gkw hkw : List Int)
    (hjb : (b1 : ℝ) * eval ω (J2 (gaussE d) F) + (b2 : ℝ) * eval ω (J4c (gaussE d) F)
      + (b3 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (jPoly3 F k))
    (hpk : evalInt pk w = (fourthParamScale : ℝ) * fourthPhik c k (eval ω F))
    (hgk : evalInt gkw w = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c k (eval ω F))
    (hhk : evalInt hkw w = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthHk c k (eval ω F)) :
    let mq := fourthMQ D
    let hMQ := mq / 2
    let brk := pAdd (pSub (pScale (mq / (6 * (D * D))) (pMul [c.knots.getD m 0,
        Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] gkw)) (pScale (2 * mq) pk))
        (pScale (Int.ofNat (kNat + 1) * (mq / (12 * D))) hkw)
    let Q1 := sym4AddLinProd (sym4AddUpper Q 0 (kNat + 1) brk) 0 3 3 1 0 b1 b2 b3 pk (-4 * hMQ)
    evalSym4 Q1 (fourthVecX F ω) w
      = evalSym4 Q (fourthVecX F ω) w
        + (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
          * (-4 * eval ω (tau1 F) * fourthPhik c k (eval ω F)
              + 4 * eval ω F * fourthGk c k (eval ω F)
              + (2 * ((k.1 : ℝ) + 1)) * fourthHk c k (eval ω F))
          * eval ω (jPoly3 F k) := by
  subst hkNat
  have hDR_ne : (D : ℝ) ≠ 0 := (by exact_mod_cast hD_pos : (0 : ℝ) < (D : ℝ)).ne'
  have hd_hMQ := fourthMQ_div_two hmod
  have hd_6D2 := fourthMQ_div_6_D2 hD_pos hmod
  have hd_12D := fourthMQ_div_12_D hD_pos hmod
  dsimp only
  rw [evalSym4_sym4AddLinProd, evalSym4_sym4AddUpper Q (by omega) (by omega)]
  have h0ne : (0 : ℕ) ≠ k.1 + 1 := by omega
  have hxk : fourthVecX F ω ⟨k.1 + 1, by omega⟩ = eval ω (jPoly3 F k) := by
    fin_cases k <;> rfl
  simp only [h0ne, ↓reduceIte, evalInt_add, evalInt_sub, evalInt_scale, evalInt_mul,
    hrD_ev, hpk, hgk, hhk, hxk, show fourthVecX F ω 0 = 1 from rfl]
  have hu1 : (3 : ℝ) * eval ω (J2 (gaussE d) F) + (3 : ℝ) * eval ω (J4c (gaussE d) F)
      + (1 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau1 F) - 1 := by
    linarith [tau1_eq_lin hunit ω]
  simp only [Int.ofNat_eq_natCast]
  push_cast
  rw [hd_hMQ, hd_6D2, hd_12D]
  simp only [fourthVecX]
  have hjb' : (0 : ℝ) * 1 + (b1 : ℝ) * eval ω (J2 (gaussE d) F)
      + (b2 : ℝ) * eval ω (J4c (gaussE d) F) + (b3 : ℝ) * eval ω (J6 (gaussE d) F)
      = eval ω (jPoly3 F k) := by linarith
  have hu1' : (0 : ℝ) * 1 + (3 : ℝ) * eval ω (J2 (gaussE d) F)
      + (3 : ℝ) * eval ω (J4c (gaussE d) F) + (1 : ℝ) * eval ω (J6 (gaussE d) F)
      = eval ω (tau1 F) - 1 := by linarith
  rw [hjb', hu1']
  field_simp [hDR_ne]
  ring

private lemma pointwise_seg_le {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hBareiss : bareissPosDef (buildSchurM12 (buildC6Flat c) (unpackU6 c.u6) c.schurShift) = true)
    (hom_nn : 0 ≤ c.omegaOp)
    (hom_sq : a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (fourthOmScale : ℝ)) ^ 2)
    {m : ℕ} (hm : m < c.knots.length - 1)
    (hok : checkFourthSegOK c (mkFourthCellPre c) (fourthMQ c.knotDen / 2)
      (intPow2 (2 * c.schurShift)) m = true)
    (ω : Fin d → ℝ)
    (hlo : knotValD c.knotDen c.knots m ≤ eval ω F)
    (hhi : eval ω F ≤ knotValD c.knotDen c.knots (m + 1)) :
    |eval ω F| ≤ eval ω (fourthBasePoly c F) + fourthTotalBrackets c F ω := by
  set D : Int := (c.knotDen : Int) with hD_def
  set K : ℕ := c.knots.length - 1
  set pre := mkFourthCellPre c
  set om : ℝ := (c.omegaOp : ℝ) / (fourthOmScale : ℝ)
  have hD_pos : 0 < D := hsf.hD
  have hmod : D % 20 = 0 := hsf.hmod
  have hDR_pos : (0 : ℝ) < (D : ℝ) := by exact_mod_cast hD_pos
  have hDR_ne : (D : ℝ) ≠ 0 := hDR_pos.ne'
  have hSR_pos : (0 : ℝ) < (fourthParamScale : ℝ) := by unfold fourthParamScale; norm_num
  have homS_pos : (0 : ℝ) < (fourthOmScale : ℝ) := by unfold fourthOmScale; norm_num
  have homR_nn : 0 ≤ om := div_nonneg (by exact_mod_cast hom_nn) homS_pos.le
  have hmq_pos : (0 : ℝ) < (fourthMQ D : ℝ) := by
    unfold fourthMQ; simp only [int_mul_eq]; push_cast; positivity
  have hhMQ_nn : (0 : ℝ) ≤ ((fourthMQ D / 2 : Int) : ℝ) := by
    rw [fourthMQ_div_two hmod]; positivity
  have ham_lt : knotValD D c.knots m < knotValD D c.knots (m + 1) :=
    knotValD_strictMono hD_pos hsf.hmono m (m + 1) (Nat.lt_succ_self m) hm
  have hdiff_pos : 0 < knotValD D c.knots (m + 1) - knotValD D c.knots m := sub_pos.2 ham_lt
  have hdiff_ne : knotValD D c.knots (m + 1) - knotValD D c.knots m ≠ 0 := hdiff_pos.ne'
  have hak0 : knotValD D c.knots c.k0Idx = 0 := by
    unfold knotValD; rw [hsf.hk0_zero]; simp
  set w : ℝ :=
    (eval ω F - knotValD D c.knots m) / (knotValD D c.knots (m + 1) - knotValD D c.knots m)
  have hw0 : 0 ≤ w := div_nonneg (sub_nonneg.2 hlo) hdiff_pos.le
  have hw1 : w ≤ 1 := (div_le_one hdiff_pos).2 (by linarith only [hhi])
  have hrD_ev : evalInt [c.knots.getD m 0, Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)] w
      = (D : ℝ) * eval ω F := by
    set dm : Int := c.knots.getD (m + 1) 0 - c.knots.getD m 0 with hdm_def
    have hdm_eq : knotValD D c.knots (m + 1) - knotValD D c.knots m = (dm : ℝ) / (D : ℝ) := by
      dsimp only [dm]; unfold knotValD; push_cast; ring
    have hdm_ne : (dm : ℝ) ≠ 0 := by
      intro hz; rw [hz, zero_div] at hdm_eq; exact hdiff_ne hdm_eq
    dsimp only [w]
    simp only [evalInt_cons, evalInt_nil, int_sub_eq, mul_zero, add_zero, ← hdm_def]
    rw [hdm_eq]
    unfold knotValD
    field_simp [hDR_ne, hdm_ne]
    ring
  have hsgn_abs : (Int.cast (if m < c.k0Idx then (-1 : Int) else 1) : ℝ) * eval ω F
      = |eval ω F| := by
    by_cases hlt : m < c.k0Idx
    · simp only [hlt, ↓reduceIte]
      have hk0_le : c.k0Idx ≤ K := hsf.hk0_lt.le
      have hm1_le : knotValD D c.knots (m + 1) ≤ 0 := by
        rw [← hak0]
        rcases Nat.lt_or_eq_of_le (Nat.succ_le_of_lt hlt) with hlt2 | heq
        · exact (knotValD_strictMono hD_pos hsf.hmono (m + 1) c.k0Idx hlt2 hk0_le).le
        · have heq' : m + 1 = c.k0Idx := heq; rw [heq']
      rw [abs_of_nonpos (hhi.trans hm1_le)]; push_cast; ring
    · simp only [hlt, ↓reduceIte]
      have hm_ge : 0 ≤ knotValD D c.knots m := by
        rw [← hak0]
        rcases Nat.lt_or_eq_of_le (not_lt.1 hlt) with hlt2 | heq
        · exact (knotValD_strictMono hD_pos hsf.hmono c.k0Idx m hlt2 hm.le).le
        · rw [heq]
      rw [abs_of_nonneg (hm_ge.trans hlo), Int.cast_one, one_mul]
  -- Extract PSD of `A` and `evalBlock10 Q0 B C6 hMQ`:
  dsimp only [checkFourthSegOK] at hok
  rcases hseg : assembleSegFlat c pre m with ⟨A_fin, Q0_fin, B_fin⟩
  rw [hseg, Bool.and_eq_true] at hok
  obtain ⟨hokA, hokQ⟩ := hok
  rw [bernCols4_eq, bernCols8_eq, bernCols12_eq, bernCols18_eq] at hokA
  rw [bernCols4_eq, bernCols8_eq, bernCols12_eq, bernCols20_eq] at hokQ
  have hA_nn : 0 ≤ ∑ i : Fin d, evalSym4 A_fin (fourthVec4 F i ω) w :=
    Finset.sum_nonneg fun i _ ↦ checkSym4Seg_sound hokA hw0 hw1 (fourthVec4 F i ω)
  have hQ_nn : 0 ≤ evalBlock10 Q0_fin B_fin (buildC6Flat c) (fourthMQ D / 2)
      (fourthVecX F ω) (fourthVecY F ω) w :=
    evalBlock10_nonneg_of_schur hhMQ_nn hBareiss (checkSym4Seg_sound hokQ hw0 hw1 (fourthVecX F ω))
  -- Spline evaluations on segment `m`:
  obtain ⟨hg0W_ev, hphi0W_ev, hphik_ev, hpsik_ev, h89_ev⟩ :=
    seg_splines_eval hsf hm (eval ω F) hlo hhi
  obtain ⟨htau1_nn, htau2_nn, htau3_nn⟩ := tau_eval_nonneg F ω
  have hd_hMQ := fourthMQ_div_two hmod
  have hd_15D2 := fourthMQ_div_15_D2 hD_pos hmod
  have hd_24D := fourthMQ_div_24_D hD_pos hmod
  have hd_12D2 := fourthMQ_div_12_D2 hD_pos hmod
  have hd_2om := fourthMQ_div_two_om hmod
  -- Unpack `assembleSegFlat`:
  unfold assembleSegFlat at hseg
  have hD_ofNat : Int.ofNat c.knotDen = D := rfl
  have hD2_eq : Int.mul D D = D * D := rfl
  simp only [hD_ofNat, hD2_eq] at hseg
  injection hseg with hA_eq hQB_eq
  injection hQB_eq with hQ_eq hB_eq
  -- 1. Evaluate `∑ i, evalSym4 A_fin (fourthVec4 F i ω) w`:
  have hA_val : (∑ i : Fin d, evalSym4 A_fin (fourthVec4 F i ω) w)
      = (fourthMQ D : ℝ) * (fourthParamScale : ℝ) * eval ω (fourthMwPoly c F)
        + (fourthMQ D : ℝ) * (4 * eval ω (tau1 F) * evalInt (c.t0Poly.getD m []) w
          + evalInt (pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)) w * eval ω (gam F (u1Poly F))
          + (evalInt (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0)) w
              + evalInt (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0)) w)
            * eval ω (gam F (u2Poly F))
          + evalInt (pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)) w * eval ω (gam F (u3Poly F))
          + evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
            * eval ω (gam (u3Poly F) (u3Poly F))
          + evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
            * eval ω (gam (u2Poly F) (u2Poly F))
          + evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
            * eval ω (gam (u1Poly F) (u1Poly F)))
        + (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
          * (-(fourthGk c 0 (eval ω F) + fourthPsik c 0 (eval ω F)) * eval ω (gam F (jPoly3 F 0))
            - (fourthGk c 1 (eval ω F) + fourthPsik c 1 (eval ω F)) * eval ω (gam F (jPoly3 F 1))
            - (fourthGk c 2 (eval ω F) + fourthPsik c 2 (eval ω F)) * eval ω (gam F (jPoly3 F 2))
            + 2 * fourthH9 c 0 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 0).1) (jPoly3 F (quadPairAB 0).2))
            + 2 * fourthH9 c 1 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 1).1) (jPoly3 F (quadPairAB 1).2))
            + 2 * fourthH9 c 2 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 2).1) (jPoly3 F (quadPairAB 2).2))
            + 2 * fourthH9 c 3 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 3).1) (jPoly3 F (quadPairAB 3).2))
            + 2 * fourthH9 c 4 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 4).1) (jPoly3 F (quadPairAB 4).2))
            + 2 * fourthH9 c 5 (eval ω F)
                * eval ω (gam (jPoly3 F (quadPairAB 5).1) (jPoly3 F (quadPairAB 5).2))) := by
    rw [← hA_eq]
    simp_rw [evalSym4_sym4AddLinProd]
    have hdot_u1 : ∀ i : Fin d,
        (0 : Int) * fourthVec4 F i ω 0 + (3 : Int) * fourthVec4 F i ω 1
          + (3 : Int) * fourthVec4 F i ω 2 + (1 : Int) * fourthVec4 F i ω 3
        = eval ω (pderiv i (u1Poly F)) := fun i ↦ by
      rw [u1Poly_eq hunit, show (3 : MvPolynomial (Fin d) ℝ) = C 3 from rfl]
      simp only [fourthVec4, map_add, pderiv_C_mul, map_mul, eval_C]; push_cast; ring
    have hdot_u2 : ∀ i : Fin d,
        (0 : Int) * fourthVec4 F i ω 0 + (2 : Int) * fourthVec4 F i ω 1
          + (1 : Int) * fourthVec4 F i ω 2 + (0 : Int) * fourthVec4 F i ω 3
        = eval ω (pderiv i (u2Poly F)) := fun i ↦ by
      rw [u2Poly_eq hunit, show (2 : MvPolynomial (Fin d) ℝ) = C 2 from rfl]
      simp only [fourthVec4, map_add, pderiv_C_mul, map_mul, eval_C]; push_cast; ring
    simp_rw [hdot_u1, hdot_u2]
    rw [gam_F_u1_eq_J hunit, gam_F_u2_eq_J hunit, gam_F_u3_eq_J hunit, u3Poly_eq hunit]
    have hmw_exp : (fourthParamScale : ℝ) * eval ω (fourthMwPoly c F)
        = (c.mw.getD 0 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J2 (gaussE d) F))
          + 2 * (c.mw.getD 1 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J4c (gaussE d) F))
          + (c.mw.getD 2 0 : ℝ) * eval ω (gam (J4c (gaussE d) F) (J4c (gaussE d) F))
          + 2 * (c.mw.getD 3 0 : ℝ) * eval ω (gam (J2 (gaussE d) F) (J6 (gaussE d) F))
          + 2 * (c.mw.getD 4 0 : ℝ) * eval ω (gam (J4c (gaussE d) F) (J6 (gaussE d) F))
          + (c.mw.getD 5 0 : ℝ) * eval ω (gam (J6 (gaussE d) F) (J6 (gaussE d) F)) := by
      unfold fourthMwPoly
      simp only [map_add, map_mul, eval_C]
      field_simp [hSR_pos.ne']
    have hmw_rw : (fourthMQ D : ℝ) * (fourthParamScale : ℝ) * eval ω (fourthMwPoly c F)
        = (fourthMQ D : ℝ) * ((fourthParamScale : ℝ) * eval ω (fourthMwPoly c F)) := by ring
    rw [hmw_rw, hmw_exp]
    have ht1_sum : 4 * eval ω (tau1 F) = ∑ i : Fin d, (eval ω (pderiv i F)) ^ 2 := by
      unfold tau1 gam; simp only [map_mul, eval_C, map_sum, sq]; ring
    rw [ht1_sum]
    simp only [evalSym4, evalInt_add, evalInt_sub, evalInt_scale, evalInt_cons, evalInt_nil,
      int_mul_eq, mul_zero, add_zero, jPoly3, quadPairAB]
    have hgk0' : evalInt (cubPrimW (pre.gk0.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phik.getD 0 []).getD m 0) ((c.phik.getD 0 []).getD (m + 1) 0)
        ((c.phikB2.getD 0 []).getD m 0) ((c.phikB3.getD 0 []).getD m 0)) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 0 (eval ω F) := (hphik_ev 0).1
    have hgk1' : evalInt (cubPrimW (pre.gk1.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phik.getD 1 []).getD m 0) ((c.phik.getD 1 []).getD (m + 1) 0)
        ((c.phikB2.getD 1 []).getD m 0) ((c.phikB3.getD 1 []).getD m 0)) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 1 (eval ω F) := (hphik_ev 1).1
    have hgk2' : evalInt (cubPrimW (pre.gk2.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phik.getD 2 []).getD m 0) ((c.phik.getD 2 []).getD (m + 1) 0)
        ((c.phikB2.getD 2 []).getD m 0) ((c.phikB3.getD 2 []).getD m 0)) w
        = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 2 (eval ω F) := (hphik_ev 2).1
    have hpsk0' : evalInt (pBubbleW ((c.psik.getD 0 []).getD m 0)
        ((c.psik.getD 0 []).getD (m + 1) 0) ((c.psikB2.getD 0 []).getD m 0)
        ((c.psikB3.getD 0 []).getD m 0) 0) w
        = (fourthParamScale : ℝ) * fourthPsik c 0 (eval ω F) := (hpsik_ev 0).2
    have hpsk1' : evalInt (pBubbleW ((c.psik.getD 1 []).getD m 0)
        ((c.psik.getD 1 []).getD (m + 1) 0) ((c.psikB2.getD 1 []).getD m 0)
        ((c.psikB3.getD 1 []).getD m 0) 0) w
        = (fourthParamScale : ℝ) * fourthPsik c 1 (eval ω F) := (hpsik_ev 1).2
    have hpsk2' : evalInt (pBubbleW ((c.psik.getD 2 []).getD m 0)
        ((c.psik.getD 2 []).getD (m + 1) 0) ((c.psikB2.getD 2 []).getD m 0)
        ((c.psikB3.getD 2 []).getD m 0) 0) w
        = (fourthParamScale : ℝ) * fourthPsik c 2 (eval ω F) := (hpsik_ev 2).2
    have hh9_0' : evalInt (h9PolyW (pre.h9_0.getD m 0) (pre.g8_0.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 0 []).getD m 0) ((c.phi8.getD 0 []).getD (m + 1) 0)
        ((c.phi8B2.getD 0 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 0 (eval ω F) :=
      (h89_ev 0).2.2
    have hh9_1' : evalInt (h9PolyW (pre.h9_1.getD m 0) (pre.g8_1.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 1 []).getD m 0) ((c.phi8.getD 1 []).getD (m + 1) 0)
        ((c.phi8B2.getD 1 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 1 (eval ω F) :=
      (h89_ev 1).2.2
    have hh9_2' : evalInt (h9PolyW (pre.h9_2.getD m 0) (pre.g8_2.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 2 []).getD m 0) ((c.phi8.getD 2 []).getD (m + 1) 0)
        ((c.phi8B2.getD 2 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 2 (eval ω F) :=
      (h89_ev 2).2.2
    have hh9_3' : evalInt (h9PolyW (pre.h9_3.getD m 0) (pre.g8_3.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 3 []).getD m 0) ((c.phi8.getD 3 []).getD (m + 1) 0)
        ((c.phi8B2.getD 3 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 3 (eval ω F) :=
      (h89_ev 3).2.2
    have hh9_4' : evalInt (h9PolyW (pre.h9_4.getD m 0) (pre.g8_4.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 4 []).getD m 0) ((c.phi8.getD 4 []).getD (m + 1) 0)
        ((c.phi8B2.getD 4 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 4 (eval ω F) :=
      (h89_ev 4).2.2
    have hh9_5' : evalInt (h9PolyW (pre.h9_5.getD m 0) (pre.g8_5.getD m 0)
        (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
        ((c.phi8.getD 5 []).getD m 0) ((c.phi8.getD 5 []).getD (m + 1) 0)
        ((c.phi8B2.getD 5 []).getD m 0)) w
        = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 5 (eval ω F) :=
      (h89_ev 5).2.2
    rw [hgk0', hgk1', hgk2', hpsk0', hpsk1', hpsk2',
      hh9_0', hh9_1', hh9_2', hh9_3', hh9_4', hh9_5']
    push_cast
    rw [hd_hMQ, hd_24D, hd_12D2]
    unfold gam
    simp only [map_add, map_mul, map_ofNat, map_sum, fourthVec4, Finset.mul_sum, Finset.sum_mul,
      ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    field_simp [hDR_ne]
    ring
  -- 2. Peel `syz3W`, `stij`, `addSt` from `Q0_fin, B_fin` (`hQ_nn`):
  rw [← hQ_eq, ← hB_eq] at hQ_nn
  dsimp only [evalBlock10] at hQ_nn
  rw [evalBRaw4_syz3_seg_block F ω w _ c.syz3W m] at hQ_nn
  change 0 ≤ evalBlock10 _ _ (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) w
    at hQ_nn
  have hpeel_lin : ∀ (Q : Sym4) (B : BRaw4) (a0 a1 a2 a3 b0 b1 b2 b3 : Int)
      (p : List Int) (sh : Int),
      0 ≤ evalInt p w → (sh : ℝ) ≤ 0 →
      0 ≤ (a0 : ℝ) * fourthVecX F ω 0 + (a1 : ℝ) * fourthVecX F ω 1
          + (a2 : ℝ) * fourthVecX F ω 2 + (a3 : ℝ) * fourthVecX F ω 3 →
      0 ≤ (b0 : ℝ) * fourthVecX F ω 0 + (b1 : ℝ) * fourthVecX F ω 1
          + (b2 : ℝ) * fourthVecX F ω 2 + (b3 : ℝ) * fourthVecX F ω 3 →
      evalBlock10 (sym4AddLinProd Q a0 a1 a2 a3 b0 b1 b2 b3 p sh) B (buildC6Flat c)
        (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) w
      ≤ evalBlock10 Q B (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) w := by
    intro Q B a0 a1 a2 a3 b0 b1 b2 b3 p sh hp hsh hA hB
    unfold evalBlock10
    rw [evalSym4_sym4AddLinProd]
    have hnn : 0 ≤ (-2 * (sh : ℝ)) * evalInt p w
        * ((a0 : ℝ) * fourthVecX F ω 0 + (a1 : ℝ) * fourthVecX F ω 1
            + (a2 : ℝ) * fourthVecX F ω 2 + (a3 : ℝ) * fourthVecX F ω 3)
        * ((b0 : ℝ) * fourthVecX F ω 0 + (b1 : ℝ) * fourthVecX F ω 1
            + (b2 : ℝ) * fourthVecX F ω 2 + (b3 : ℝ) * fourthVecX F ω 3) :=
      mul_nonneg (mul_nonneg (mul_nonneg (by linarith) hp) hA) hB
    linarith
  have h1_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (0 : Int) * fourthVecX F ω 1
      + (0 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by simp [fourthVecX]
  have ht1_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (3 : Int) * fourthVecX F ω 1
      + (3 : Int) * fourthVecX F ω 2 + (1 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau1_eq_lin hunit ω, htau1_nn]
  have ht2_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (2 : Int) * fourthVecX F ω 1
      + (1 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau2_eq_lin hunit ω, htau2_nn]
  have ht3_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (1 : Int) * fourthVecX F ω 1
      + (0 : Int) * fourthVecX F ω 2 + (0 : Int) * fourthVecX F ω 3 := by
    simp only [fourthVecX]; push_cast; linarith only [tau3_eq_lin hunit ω, htau3_nn]
  have hnhMQ_le : ((-(fourthMQ D / 2) : Int) : ℝ) ≤ 0 := by push_cast; linarith only [hhMQ_nn]
  have hQ1 := hQ_nn.trans (hpeel_lin _ _ 1 2 1 0 1 1 0 0 _ _
    (evalInt_pLinW_nonneg (hsf.hstij_nn 2 m) (hsf.hstij_nn 2 (m + 1)) hw0 hw1)
    hnhMQ_le ht2_nn ht3_nn)
  have hQ2 := hQ1.trans (hpeel_lin _ _ 1 3 3 1 1 1 0 0 _ _
    (evalInt_pLinW_nonneg (hsf.hstij_nn 1 m) (hsf.hstij_nn 1 (m + 1)) hw0 hw1)
    hnhMQ_le ht1_nn ht3_nn)
  have hQ3 := hQ2.trans (hpeel_lin _ _ 1 3 3 1 1 2 1 0 _ _
    (evalInt_pLinW_nonneg (hsf.hstij_nn 0 m) (hsf.hstij_nn 0 (m + 1)) hw0 hw1)
    hnhMQ_le ht1_nn ht2_nn)
  have hpeel_addSt : ∀ (Q : Sym4) (B : BRaw4) (kIdx : Fin 3) (t1 t2 t3 : Int)
      (tauVal : ℝ),
      1 + (t1 : ℝ) * eval ω (J2 (gaussE d) F) + (t2 : ℝ) * eval ω (J4c (gaussE d) F)
        + (t3 : ℝ) * eval ω (J6 (gaussE d) F) = tauVal →
      0 ≤ tauVal →
      (let stkm := c.stk.getD kIdx.1 []
       let Q' := sym4AddLinProd Q 1 0 0 0 1 t1 t2 t3
         (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-(fourthMQ D / 2))
       let sk := c.stjSq.getD kIdx.1 []
       let addB (QB : Sym4 × BRaw4) (bSq : ℕ) :=
         let stArr := sk.getD bSq []
         let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
         (sym4AddUpper QB.1 (bSq + 1) (bSq + 1) (pScale (-fourthMQ D) pSt),
          brawAdd (brawAdd (brawAdd QB.2 1 bSq (pScale (-t1) pSt))
            2 bSq (pScale (-t2) pSt)) 3 bSq (pScale (-t3) pSt))
       let res := addB (addB (addB (Q', B) 0) 1) 2
       evalBlock10 res.1 res.2 (buildC6Flat c) (fourthMQ D / 2) (fourthVecX F ω) (fourthVecY F ω) w
        ≤ evalBlock10 Q B (buildC6Flat c) (fourthMQ D / 2)
            (fourthVecX F ω) (fourthVecY F ω) w) := by
    intro Q B kIdx t1 t2 t3 tauVal htau htau_nn
    dsimp only
    have htau_lin_nn : (0 : ℝ) ≤ (1 : Int) * fourthVecX F ω 0 + (t1 : ℝ) * fourthVecX F ω 1
        + (t2 : ℝ) * fourthVecX F ω 2 + (t3 : ℝ) * fourthVecX F ω 3 := by
      simp only [fourthVecX]; push_cast; linarith only [htau, htau_nn]
    exact (evalBlock10_addBSq_le hunit hD_pos hmod _ _ (buildC6Flat c) t1 t2 t3 htau htau_nn
      (by omega) _ w
      (evalInt_pLinW_nonneg (hsf.hstjSq_nn kIdx 2 m) (hsf.hstjSq_nn kIdx 2 (m + 1)) hw0 hw1)).trans
      ((evalBlock10_addBSq_le hunit hD_pos hmod _ _ (buildC6Flat c) t1 t2 t3 htau htau_nn
        (by omega) _ w
        (evalInt_pLinW_nonneg (hsf.hstjSq_nn kIdx 1 m)
          (hsf.hstjSq_nn kIdx 1 (m + 1)) hw0 hw1)).trans
        ((evalBlock10_addBSq_le hunit hD_pos hmod _ _ (buildC6Flat c) t1 t2 t3 htau htau_nn
          (by omega) _ w
          (evalInt_pLinW_nonneg (hsf.hstjSq_nn kIdx 0 m)
            (hsf.hstjSq_nn kIdx 0 (m + 1)) hw0 hw1)).trans
          (hpeel_lin _ _ 1 0 0 0 1 t1 t2 t3 _ _
            (evalInt_pLinW_nonneg (hsf.hstk_nn kIdx m) (hsf.hstk_nn kIdx (m + 1)) hw0 hw1)
            hnhMQ_le h1_nn htau_lin_nn)))
  have hQ4 := hQ3.trans (hpeel_addSt _ _ 2 1 0 0 _
    (by push_cast; exact tau3_eq_lin hunit ω) htau3_nn)
  have hQ5 := hQ4.trans (hpeel_addSt _ _ 1 2 1 0 _
    (by push_cast; exact tau2_eq_lin hunit ω) htau2_nn)
  have hQ6 := hQ5.trans (hpeel_addSt _ _ 0 3 3 1 _
    (by push_cast; exact tau1_eq_lin hunit ω) htau1_nn)
  -- 3. Cone inequalities on segment `m`:
  have hm_le : m ≤ K := hm.le
  have hm1_le : m + 1 ≤ K := hm
  have hc_xiw1 : 0 ≤ evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
      * (4 * om * eval ω (tau3 F) - eval ω (gam (u3Poly F) (u3Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw1_nn m) (hsf.hxiw1_nn (m + 1)) hw0 hw1)
      (sub_nonneg.2 (w33_eval_le hF homR_nn hom_sq ω))
  have hc_xiw2 : 0 ≤ evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
      * (8 * eval ω (tau2 F) * eval ω (tau3 F) - eval ω (gam (u2Poly F) (u2Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw2_nn m) (hsf.hxiw2_nn (m + 1)) hw0 hw1)
      (sub_nonneg.2 (gam_u2_eval_le F ω))
  have hc_xiw0 : 0 ≤ evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
      * (12 * eval ω (tau1 F) * eval ω (tau2 F) - eval ω (gam (u1Poly F) (u1Poly F))) :=
    mul_nonneg (evalInt_pLinW_nonneg (hsf.hxiw0_nn m) (hsf.hxiw0_nn (m + 1)) hw0 hw1)
      (sub_nonneg.2 (gam_u1_eval_le F ω))
  have hc1 : 0 ≤ evalInt (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) w * eval ω (tau2 F)
      + evalInt (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) w * (eval ω (tau1 F)) ^ 2
      - evalInt (pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)) w * eval ω (gam F (u1Poly F)) :=
    pLinW_cone2_nonneg (c := 12) (by norm_num) hw0 hw1
      (hsf.hcone1 m hm_le).1 (hsf.hcone1 m hm_le).2.1
      (int_cone12_to_real (hsf.hcone1 m hm_le).2.2)
      (hsf.hcone1 (m + 1) hm1_le).1 (hsf.hcone1 (m + 1) hm1_le).2.1
      (int_cone12_to_real (hsf.hcone1 (m + 1) hm1_le).2.2)
      htau2_nn (sq_nonneg _) (by linarith only [half_gam_F_u1_sq_le F ω])
  have hc2a : 0 ≤ evalInt (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) w
        * (eval ω (tau1 F) * eval ω (tau2 F))
      + evalInt (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) w * eval ω (tau3 F)
      - evalInt (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0)) w * eval ω (gam F (u2Poly F)) :=
    pLinW_cone2_nonneg (c := 8) (by norm_num) hw0 hw1
      (hsf.hcone2a m hm_le).1 (hsf.hcone2a m hm_le).2.1
      (int_cone8_to_real (hsf.hcone2a m hm_le).2.2)
      (hsf.hcone2a (m + 1) hm1_le).1 (hsf.hcone2a (m + 1) hm1_le).2.1
      (int_cone8_to_real (hsf.hcone2a (m + 1) hm1_le).2.2)
      (mul_nonneg htau1_nn htau2_nn) htau3_nn (by linarith only [half_gam_F_u2_sq_le F ω])
  have hc2b : 0 ≤ evalInt (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) w
        * (eval ω (tau2 F) * eval ω (tau3 F))
      + evalInt (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) w * eval ω (tau1 F)
      - evalInt (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0)) w * eval ω (gam F (u2Poly F)) :=
    pLinW_cone2_nonneg (c := 8) (by norm_num) hw0 hw1
      (hsf.hcone2b m hm_le).1 (hsf.hcone2b m hm_le).2.1
      (int_cone8_to_real (hsf.hcone2b m hm_le).2.2)
      (hsf.hcone2b (m + 1) hm1_le).1 (hsf.hcone2b (m + 1) hm1_le).2.1
      (int_cone8_to_real (hsf.hcone2b (m + 1) hm1_le).2.2)
      (mul_nonneg htau2_nn htau3_nn) htau1_nn (by linarith only [half_gam_F_u2_sq_le F ω])
  have hc3 : 0 ≤ evalInt (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) w * eval ω (tau1 F)
      + evalInt (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) w * eval ω (tau3 F)
      - evalInt (pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)) w * eval ω (gam F (u3Poly F)) :=
    pLinW_cone2_nonneg (c := 4 * om) (by positivity) hw0 hw1
      (hsf.hcone3 m hm_le).1 (hsf.hcone3 m hm_le).2.1
      (int_om_cone_to_real (hsf.hcone3 m hm_le).2.2)
      (hsf.hcone3 (m + 1) hm1_le).1 (hsf.hcone3 (m + 1) hm1_le).2.1
      (int_om_cone_to_real (hsf.hcone3 (m + 1) hm1_le).2.2)
      htau1_nn htau3_nn (by linarith only [half_gam_F_u3_sq_le hF homR_nn hom_sq ω])
  have hcones_nn := mul_nonneg hmq_pos.le
    (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg
      hc_xiw1 hc_xiw2) hc_xiw0) hc1) hc2a) hc2b) hc3)
  -- Expand the 12 cones, 6 `addQuad`, 3 `addBrk`, `g0`, and `buildGlobalBaseSym4` in `hQ6`:
  have hQ6_val : 0 ≤
      (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
        * (eval ω (fourthBasePolyNoMw c F) - |eval ω F|
          + br0Term c F ω
          + (-4 * eval ω (tau1 F) * fourthPhik c 0 (eval ω F)
              + 4 * eval ω F * fourthGk c 0 (eval ω F) + 2 * fourthHk c 0 (eval ω F))
            * eval ω (jPoly3 F 0)
          + (-4 * eval ω (tau1 F) * fourthPhik c 1 (eval ω F)
              + 4 * eval ω F * fourthGk c 1 (eval ω F) + 4 * fourthHk c 1 (eval ω F))
            * eval ω (jPoly3 F 1)
          + (-4 * eval ω (tau1 F) * fourthPhik c 2 (eval ω F)
              + 4 * eval ω F * fourthGk c 2 (eval ω F) + 6 * fourthHk c 2 (eval ω F))
            * eval ω (jPoly3 F 2)
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 0 (eval ω F)
              + 4 * eval ω F * fourthG8 c 0 (eval ω F)
              - (quadEig6 0 : ℝ) * fourthH9 c 0 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 0).1) * eval ω (jPoly3 F (quadPairAB 0).2))
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 1 (eval ω F)
              + 4 * eval ω F * fourthG8 c 1 (eval ω F)
              - (quadEig6 1 : ℝ) * fourthH9 c 1 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 1).1) * eval ω (jPoly3 F (quadPairAB 1).2))
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 2 (eval ω F)
              + 4 * eval ω F * fourthG8 c 2 (eval ω F)
              - (quadEig6 2 : ℝ) * fourthH9 c 2 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 2).1) * eval ω (jPoly3 F (quadPairAB 2).2))
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 3 (eval ω F)
              + 4 * eval ω F * fourthG8 c 3 (eval ω F)
              - (quadEig6 3 : ℝ) * fourthH9 c 3 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 3).1) * eval ω (jPoly3 F (quadPairAB 3).2))
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 4 (eval ω F)
              + 4 * eval ω F * fourthG8 c 4 (eval ω F)
              - (quadEig6 4 : ℝ) * fourthH9 c 4 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 4).1) * eval ω (jPoly3 F (quadPairAB 4).2))
          + (-4 * eval ω (tau1 F) * fourthPhi8 c 5 (eval ω F)
              + 4 * eval ω F * fourthG8 c 5 (eval ω F)
              - (quadEig6 5 : ℝ) * fourthH9 c 5 (eval ω F))
            * (eval ω (jPoly3 F (quadPairAB 5).1) * eval ω (jPoly3 F (quadPairAB 5).2)))
      - (fourthMQ D : ℝ)
        * (4 * om * eval ω (tau3 F) * evalInt (pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)) w
          + 8 * eval ω (tau2 F) * eval ω (tau3 F)
              * evalInt (pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)) w
          + 12 * eval ω (tau1 F) * eval ω (tau2 F)
              * evalInt (pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)) w
          + 4 * eval ω (tau1 F) * evalInt (c.t0Poly.getD m []) w
          + evalInt (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) w * eval ω (tau2 F)
          + evalInt (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) w * (eval ω (tau1 F)) ^ 2
          + evalInt (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) w
              * (eval ω (tau1 F) * eval ω (tau2 F))
          + evalInt (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) w * eval ω (tau3 F)
          + evalInt (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) w
              * (eval ω (tau2 F) * eval ω (tau3 F))
          + evalInt (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) w * eval ω (tau1 F)
          + evalInt (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) w * eval ω (tau1 F)
          + evalInt (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) w * eval ω (tau3 F)) :=
    hQ6.trans_eq <| by
      have hg8_0' : evalInt (cubPrimW (pre.g8_0.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 0 []).getD m 0) ((c.phi8.getD 0 []).getD (m + 1) 0)
          ((c.phi8B2.getD 0 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 0 (eval ω F) := (h89_ev 0).2.1
      have hg8_1' : evalInt (cubPrimW (pre.g8_1.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 1 []).getD m 0) ((c.phi8.getD 1 []).getD (m + 1) 0)
          ((c.phi8B2.getD 1 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 1 (eval ω F) := (h89_ev 1).2.1
      have hg8_2' : evalInt (cubPrimW (pre.g8_2.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 2 []).getD m 0) ((c.phi8.getD 2 []).getD (m + 1) 0)
          ((c.phi8B2.getD 2 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 2 (eval ω F) := (h89_ev 2).2.1
      have hg8_3' : evalInt (cubPrimW (pre.g8_3.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 3 []).getD m 0) ((c.phi8.getD 3 []).getD (m + 1) 0)
          ((c.phi8B2.getD 3 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 3 (eval ω F) := (h89_ev 3).2.1
      have hg8_4' : evalInt (cubPrimW (pre.g8_4.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 4 []).getD m 0) ((c.phi8.getD 4 []).getD (m + 1) 0)
          ((c.phi8B2.getD 4 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 4 (eval ω F) := (h89_ev 4).2.1
      have hg8_5' : evalInt (cubPrimW (pre.g8_5.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 5 []).getD m 0) ((c.phi8.getD 5 []).getD (m + 1) 0)
          ((c.phi8B2.getD 5 []).getD m 0) 0) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG8 c 5 (eval ω F) := (h89_ev 5).2.1
      have hh9_0' : evalInt (h9PolyW (pre.h9_0.getD m 0) (pre.g8_0.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 0 []).getD m 0) ((c.phi8.getD 0 []).getD (m + 1) 0)
          ((c.phi8B2.getD 0 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 0 (eval ω F) :=
        (h89_ev 0).2.2
      have hh9_1' : evalInt (h9PolyW (pre.h9_1.getD m 0) (pre.g8_1.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 1 []).getD m 0) ((c.phi8.getD 1 []).getD (m + 1) 0)
          ((c.phi8B2.getD 1 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 1 (eval ω F) :=
        (h89_ev 1).2.2
      have hh9_2' : evalInt (h9PolyW (pre.h9_2.getD m 0) (pre.g8_2.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 2 []).getD m 0) ((c.phi8.getD 2 []).getD (m + 1) 0)
          ((c.phi8B2.getD 2 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 2 (eval ω F) :=
        (h89_ev 2).2.2
      have hh9_3' : evalInt (h9PolyW (pre.h9_3.getD m 0) (pre.g8_3.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 3 []).getD m 0) ((c.phi8.getD 3 []).getD (m + 1) 0)
          ((c.phi8B2.getD 3 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 3 (eval ω F) :=
        (h89_ev 3).2.2
      have hh9_4' : evalInt (h9PolyW (pre.h9_4.getD m 0) (pre.g8_4.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 4 []).getD m 0) ((c.phi8.getD 4 []).getD (m + 1) 0)
          ((c.phi8B2.getD 4 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 4 (eval ω F) :=
        (h89_ev 4).2.2
      have hh9_5' : evalInt (h9PolyW (pre.h9_5.getD m 0) (pre.g8_5.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phi8.getD 5 []).getD m 0) ((c.phi8.getD 5 []).getD (m + 1) 0)
          ((c.phi8B2.getD 5 []).getD m 0)) w
          = 12 * (D : ℝ) * (D : ℝ) * (fourthParamScale : ℝ) * fourthH9 c 5 (eval ω F) :=
        (h89_ev 5).2.2
      have hgk0' : evalInt (cubPrimW (pre.gk0.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phik.getD 0 []).getD m 0) ((c.phik.getD 0 []).getD (m + 1) 0)
          ((c.phikB2.getD 0 []).getD m 0) ((c.phikB3.getD 0 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 0 (eval ω F) := (hphik_ev 0).1
      have hgk1' : evalInt (cubPrimW (pre.gk1.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phik.getD 1 []).getD m 0) ((c.phik.getD 1 []).getD (m + 1) 0)
          ((c.phikB2.getD 1 []).getD m 0) ((c.phikB3.getD 1 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 1 (eval ω F) := (hphik_ev 1).1
      have hgk2' : evalInt (cubPrimW (pre.gk2.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.phik.getD 2 []).getD m 0) ((c.phik.getD 2 []).getD (m + 1) 0)
          ((c.phikB2.getD 2 []).getD m 0) ((c.phikB3.getD 2 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthGk c 2 (eval ω F) := (hphik_ev 2).1
      have hhk0' : evalInt (cubPrimW (pre.hk0.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.psik.getD 0 []).getD m 0) ((c.psik.getD 0 []).getD (m + 1) 0)
          ((c.psikB2.getD 0 []).getD m 0) ((c.psikB3.getD 0 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthHk c 0 (eval ω F) := (hpsik_ev 0).1
      have hhk1' : evalInt (cubPrimW (pre.hk1.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.psik.getD 1 []).getD m 0) ((c.psik.getD 1 []).getD (m + 1) 0)
          ((c.psikB2.getD 1 []).getD m 0) ((c.psikB3.getD 1 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthHk c 1 (eval ω F) := (hpsik_ev 1).1
      have hhk2' : evalInt (cubPrimW (pre.hk2.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          ((c.psik.getD 2 []).getD m 0) ((c.psik.getD 2 []).getD (m + 1) 0)
          ((c.psikB2.getD 2 []).getD m 0) ((c.psikB3.getD 2 []).getD m 0)) w
          = 12 * (D : ℝ) * (fourthParamScale : ℝ) * fourthHk c 2 (eval ω F) := (hpsik_ev 2).1
      have hp8_0' : evalInt (pBubbleW ((c.phi8.getD 0 []).getD m 0)
          ((c.phi8.getD 0 []).getD (m + 1) 0) ((c.phi8B2.getD 0 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 0 (eval ω F) := (h89_ev 0).1
      have hp8_1' : evalInt (pBubbleW ((c.phi8.getD 1 []).getD m 0)
          ((c.phi8.getD 1 []).getD (m + 1) 0) ((c.phi8B2.getD 1 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 1 (eval ω F) := (h89_ev 1).1
      have hp8_2' : evalInt (pBubbleW ((c.phi8.getD 2 []).getD m 0)
          ((c.phi8.getD 2 []).getD (m + 1) 0) ((c.phi8B2.getD 2 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 2 (eval ω F) := (h89_ev 2).1
      have hp8_3' : evalInt (pBubbleW ((c.phi8.getD 3 []).getD m 0)
          ((c.phi8.getD 3 []).getD (m + 1) 0) ((c.phi8B2.getD 3 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 3 (eval ω F) := (h89_ev 3).1
      have hp8_4' : evalInt (pBubbleW ((c.phi8.getD 4 []).getD m 0)
          ((c.phi8.getD 4 []).getD (m + 1) 0) ((c.phi8B2.getD 4 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 4 (eval ω F) := (h89_ev 4).1
      have hp8_5' : evalInt (pBubbleW ((c.phi8.getD 5 []).getD m 0)
          ((c.phi8.getD 5 []).getD (m + 1) 0) ((c.phi8B2.getD 5 []).getD m 0) 0 0) w
          = (fourthParamScale : ℝ) * fourthPhi8 c 5 (eval ω F) := (h89_ev 5).1
      have hpk0' : evalInt (pBubbleW ((c.phik.getD 0 []).getD m 0)
          ((c.phik.getD 0 []).getD (m + 1) 0) ((c.phikB2.getD 0 []).getD m 0)
          ((c.phikB3.getD 0 []).getD m 0) 0) w
          = (fourthParamScale : ℝ) * fourthPhik c 0 (eval ω F) := (hphik_ev 0).2
      have hpk1' : evalInt (pBubbleW ((c.phik.getD 1 []).getD m 0)
          ((c.phik.getD 1 []).getD (m + 1) 0) ((c.phikB2.getD 1 []).getD m 0)
          ((c.phikB3.getD 1 []).getD m 0) 0) w
          = (fourthParamScale : ℝ) * fourthPhik c 1 (eval ω F) := (hphik_ev 1).2
      have hpk2' : evalInt (pBubbleW ((c.phik.getD 2 []).getD m 0)
          ((c.phik.getD 2 []).getD (m + 1) 0) ((c.phikB2.getD 2 []).getD m 0)
          ((c.phikB3.getD 2 []).getD m 0) 0) w
          = (fourthParamScale : ℝ) * fourthPhik c 2 (eval ω F) := (hphik_ev 2).2
      rw [evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd,
        evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd,
        evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd,
        evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd, evalBlock10_sym4AddLinProd]
      rw [seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 5 5 rfl 1 2 10 rfl (by omega) (by omega)
          _ _ _ _ rfl hp8_5' hg8_5' hh9_5',
        seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 4 4 rfl 0 2 8 rfl (by omega) (by omega)
          _ _ _ _ rfl hp8_4' hg8_4' hh9_4',
        seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 3 3 rfl 0 1 6 rfl (by omega) (by omega)
          _ _ _ _ rfl hp8_3' hg8_3' hh9_3',
        seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 2 2 rfl 2 2 12 rfl (by omega) (by omega)
          _ _ _ _ (by simp [fourthVecX, fourthVecY, sq]) hp8_2' hg8_2' hh9_2',
        seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 1 1 rfl 1 1 8 rfl (by omega) (by omega)
          _ _ _ _ (by simp [fourthVecX, fourthVecY, sq]) hp8_1' hg8_1' hh9_1',
        seg_addQuad_step hD_pos hmod hunit hrD_ev _ _ 0 0 rfl 0 0 4 rfl (by omega) (by omega)
          _ _ _ _ (by simp [fourthVecX, fourthVecY, sq]) hp8_0' hg8_0' hh9_0']
      unfold evalBlock10
      rw [seg_addBrk_step hD_pos hmod hunit hrD_ev _ 2 2 rfl 0 0 1 _ _ _ (by simp [jPoly3])
          hpk2' hgk2' hhk2',
        seg_addBrk_step hD_pos hmod hunit hrD_ev _ 1 1 rfl 0 1 0 _ _ _ (by simp [jPoly3])
          hpk1' hgk1' hhk1',
        seg_addBrk_step hD_pos hmod hunit hrD_ev _ 0 0 rfl 1 0 0 _ _ _ (by simp [jPoly3])
          hpk0' hgk0' hhk0',
        evalSym4_sym4AddLinProd, evalSym4_sym4AddUpper _ (by omega) (by omega)]
      have hgb := evalBlock10_globalBase c hD_pos hmod hunit
        [c.knots.getD m 0, Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0)]
        (if m < c.k0Idx then -1 else 1) ω w hrD_ev
      unfold evalBlock10 at hgb
      have hg0W_ev' : evalInt (g0PolyW (pre.g0.getD m 0)
          (Int.sub (c.knots.getD (m + 1) 0) (c.knots.getD m 0))
          (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
          (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
          = 60 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG0 c (eval ω F) := hg0W_ev
      have hphi0W_ev' : evalInt (pBubbleW (c.phi0.getD m 0) (c.phi0.getD (m + 1) 0)
          (c.phi0B2.getD m 0) (c.phi0B3.getD m 0) (c.phi0B4.getD m 0)) w
          = (fourthParamScale : ℝ) * fourthPhi0 c (eval ω F) := hphi0W_ev
      simp only [↓reduceIte, evalInt_sub, evalInt_scale, evalInt_mul, hrD_ev,
        hg0W_ev', hphi0W_ev', fourthVecX, fourthVecY, jPoly3, quadPairAB]
      have hu1 : (3 : ℝ) * eval ω (J2 (gaussE d) F) + (3 : ℝ) * eval ω (J4c (gaussE d) F)
          + (1 : ℝ) * eval ω (J6 (gaussE d) F) = eval ω (tau1 F) - 1 := by
        linarith only [tau1_eq_lin hunit ω]
      have ht1 := tau1_eq_lin hunit ω
      have ht2 := tau2_eq_lin hunit ω
      have ht3 := tau3_eq_lin hunit ω
      unfold br0Term
      push_cast
      rw [← hsgn_abs]
      rw [hd_hMQ] at hgb
      rw [hd_hMQ, hd_15D2, hd_2om]
      have hom_term :
          2 * (-4 * ((fourthMQ D : ℝ) / (2 * (fourthOmScale : ℝ))) * (c.omegaOp : ℝ))
            = -4 * (fourthMQ D : ℝ) * om := by
        dsimp only [om]; field_simp [homS_pos.ne']
      rw [hom_term]
      have h1_c : (1 : ℝ) * 1 + 0 * eval ω (J2 (gaussE d) F) + 0 * eval ω (J4c (gaussE d) F)
          + 0 * eval ω (J6 (gaussE d) F) = 1 := by ring
      have ht1_c : (1 : ℝ) * 1 + 3 * eval ω (J2 (gaussE d) F) + 3 * eval ω (J4c (gaussE d) F)
          + 1 * eval ω (J6 (gaussE d) F) = eval ω (tau1 F) := by linarith only [ht1]
      have ht2_c : (1 : ℝ) * 1 + 2 * eval ω (J2 (gaussE d) F) + 1 * eval ω (J4c (gaussE d) F)
          + 0 * eval ω (J6 (gaussE d) F) = eval ω (tau2 F) := by linarith only [ht2]
      have ht3_c : (1 : ℝ) * 1 + 1 * eval ω (J2 (gaussE d) F) + 0 * eval ω (J4c (gaussE d) F)
          + 0 * eval ω (J6 (gaussE d) F) = eval ω (tau3 F) := by linarith only [ht3]
      have hk012 : (((0 : Fin 3).1 : ℝ) = 0) ∧ (((1 : Fin 3).1 : ℝ) = 1)
          ∧ (((2 : Fin 3).1 : ℝ) = 2) := by norm_num
      rw [h1_c, ht1_c, ht2_c, ht3_c, hk012.1, hk012.2.1, hk012.2.2]
      linear_combination hgb - 4 * (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
        * fourthPhi0 c (eval ω F) * hu1
        + (by field_simp [hDR_ne]; ring :
            (fourthMQ D : ℝ) / (15 * (D : ℝ) ^ 2) * ((D : ℝ) * eval ω F
              * (60 * (D : ℝ) * (fourthParamScale : ℝ) * fourthG0 c (eval ω F)))
            - (fourthMQ D : ℝ) * (fourthParamScale : ℝ)
              * (4 * eval ω F * fourthG0 c (eval ω F)) = 0)
  -- Combine `hA_nn + hQ6_val + hcones_nn`:
  have hbase_split : eval ω (fourthBasePoly c F)
      = eval ω (fourthBasePolyNoMw c F) + eval ω (fourthMwPoly c F) := by
    unfold fourthBasePoly; simp [map_add]
  have hprod_nn : 0 ≤ ((fourthMQ D : ℝ) * (fourthParamScale : ℝ))
      * (eval ω (fourthBasePoly c F) + fourthTotalBrackets c F ω - |eval ω F|) := by
    have hsum := add_nonneg (add_nonneg hA_nn hQ6_val) hcones_nn
    rw [hA_val] at hsum
    rw [hbase_split]
    unfold fourthTotalBrackets brkTerm br89Term
    have hk012 : (((0 : Fin 3).1 : ℝ) = 0) ∧ (((1 : Fin 3).1 : ℝ) = 1)
        ∧ (((2 : Fin 3).1 : ℝ) = 2) := by norm_num
    rw [hk012.1, hk012.2.1, hk012.2.2]
    dsimp only
    exact hsum.trans_eq (by ring)
  exact sub_nonneg.1 (nonneg_of_mul_nonneg_right hprod_nn (mul_pos hmq_pos hSR_pos))

private lemma exists_seg_of_between (a : ℕ → ℝ) {x : ℝ} :
    ∀ {K : ℕ}, 0 < K → a 0 ≤ x → x ≤ a K → ∃ m < K, a m ≤ x ∧ x ≤ a (m + 1)
  | 0, hK, _, _ => absurd hK (lt_irrefl 0)
  | 1, _, h0, h1 => ⟨0, Nat.zero_lt_one, h0, h1⟩
  | K + 2, _, h0, hK2 => by
    by_cases hle : x ≤ a (K + 1)
    · obtain ⟨m, hm, hlo, hhi⟩ := exists_seg_of_between a (Nat.succ_pos K) h0 hle
      exact ⟨m, Nat.lt_succ_of_lt hm, hlo, hhi⟩
    · exact ⟨K + 1, Nat.lt_succ_self (K + 1), le_of_not_ge hle, hK2⟩

private lemma pointwise_majorant_le {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hBareiss : bareissPosDef (buildSchurM12 (buildC6Flat c) (unpackU6 c.u6) c.schurShift) = true)
    (hom_nn : 0 ≤ c.omegaOp)
    (hom_sq : a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (fourthOmScale : ℝ)) ^ 2)
    (hsegs : checkFourthSegRangeOK c (mkFourthCellPre c) 0 (c.knots.length - 1) = true)
    (htailL : checkFourthTailOK c (mkFourthCellPre c)
      ((mkFourthCellPre c).g0.getD 0 0) false = true)
    (htailR : checkFourthTailOK c (mkFourthCellPre c)
      ((mkFourthCellPre c).g0.getD (c.knots.length - 1) 0) true = true)
    (ω : Fin d → ℝ) :
    |eval ω F| ≤ eval ω (fourthBasePoly c F) + fourthTotalBrackets c F ω := by
  set K := c.knots.length - 1
  have hK_pos : 0 < K := by have := hsf.hK2; omega
  by_cases hleft : eval ω F ≤ knotValD c.knotDen c.knots 0
  · exact pointwise_tail_le hsf hF hunit hBareiss false htailL ω (by simpa using hleft)
  · by_cases hright : knotValD c.knotDen c.knots K ≤ eval ω F
    · exact pointwise_tail_le hsf hF hunit hBareiss true htailR ω (by simpa [K] using hright)
    · obtain ⟨m, hm, hlo, hhi⟩ := exists_seg_of_between (knotValD c.knotDen c.knots) hK_pos
        (le_of_not_ge hleft) (le_of_not_ge hright)
      unfold checkFourthSegRangeOK at hsegs
      rw [List.all_eq_true] at hsegs
      have hm_ok := hsegs m (List.mem_range.2 hm)
      simp only [Nat.zero_add] at hm_ok
      exact pointwise_seg_le hsf hF hunit hBareiss hom_nn hom_sq hm hm_ok ω hlo hhi

/-! ### Section 7: Unified Farkas LP soundness (standard & Wiener), cell and BSP tree soundness -/

private def InFourthBox (b : FourthBox) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : Prop :=
  (b.sLo : ℝ) ≤ sParam F ∧ sParam F ≤ (b.sHi : ℝ) ∧
  (b.a1Lo : ℝ) ≤ a1Param F ∧ a1Param F ≤ (b.a1Hi : ℝ) ∧
  (b.a2Lo : ℝ) ≤ a2Param F ∧ a2Param F ≤ (b.a2Hi : ℝ) ∧
  (b.a3Lo : ℝ) ≤ a3Param F ∧ a3Param F ≤ (b.a3Hi : ℝ)

private lemma polyMatRow_le_bVec {b : FourthBox} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InFourthBox b F) (r : Fin 11) :
    ((polyMatRow r.1).1 : ℝ) * a1Param F
      + ((polyMatRow r.1).2.1 : ℝ) * a2Param F
      + ((polyMatRow r.1).2.2 : ℝ) * a3Param F
      ≤ ((fourthBoxBVec b).getD r.1 0 : ℝ) := by
  obtain ⟨hsLo, hsHi, ha1Lo, ha1Hi, ha2Lo, ha2Hi, ha3Lo, ha3Hi⟩ := hb
  have ha3_10 := (a_polytope_bounds hF hunit).2.2.2.2.2
  have hfacet7 := hF.three_a3_le
  have hfacet8 : a1Param F + 2 * a2Param F - a3Param F ≤ 144 := by
    have h := hF.a1_add_two_a2_sub_a3_le; rw [hunit] at h; linarith only [h]
  have hs_eq := sParam_eq hF hunit
  rcases r with ⟨_ | _ | _ | _ | _ | _ | _ | _ | _ | _ | _ | r, hr⟩
  · change ((-1 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a1Lo : ℚ) : ℝ)
    push_cast; linarith only [ha1Lo]
  · change ((1 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ (b.a1Hi : ℝ)
    push_cast; linarith only [ha1Hi]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((-1 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a2Lo : ℚ) : ℝ)
    push_cast; linarith only [ha2Lo]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((1 : ℚ) : ℝ) * a2Param F + ((0 : ℚ) : ℝ) * a3Param F
      ≤ (b.a2Hi : ℝ)
    push_cast; linarith only [ha2Hi]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((-1 : ℚ) : ℝ) * a3Param F
      ≤ ((-b.a3Lo : ℚ) : ℝ)
    push_cast; linarith only [ha3Lo]
  · change ((0 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((1 : ℚ) : ℝ) * a3Param F
      ≤ (b.a3Hi : ℝ)
    push_cast; linarith only [ha3Hi]
  · change ((-10 : ℚ) : ℝ) * a1Param F + ((0 : ℚ) : ℝ) * a2Param F + ((1 : ℚ) : ℝ) * a3Param F
      ≤ ((0 : ℚ) : ℝ)
    push_cast; linarith only [ha3_10]
  · change ((-3 : ℚ) : ℝ) * a1Param F + ((-4 : ℚ) : ℝ) * a2Param F + ((3 : ℚ) : ℝ) * a3Param F
      ≤ ((0 : ℚ) : ℝ)
    push_cast; linarith only [hfacet7]
  · change ((1 : ℚ) : ℝ) * a1Param F + ((2 : ℚ) : ℝ) * a2Param F + ((-1 : ℚ) : ℝ) * a3Param F
      ≤ ((144 : ℚ) : ℝ)
    push_cast; linarith only [hfacet8]
  · change ((-9 / 4 : ℚ) : ℝ) * a1Param F + ((-3 / 2 : ℚ) : ℝ) * a2Param F
      + ((-3 / 4 : ℚ) : ℝ) * a3Param F ≤ ((-b.sLo : ℚ) : ℝ)
    push_cast; linarith only [hs_eq, hsLo]
  · change ((9 / 4 : ℚ) : ℝ) * a1Param F + ((3 / 2 : ℚ) : ℝ) * a2Param F
      + ((3 / 4 : ℚ) : ℝ) * a3Param F ≤ (b.sHi : ℝ)
    push_cast; linarith only [hs_eq, hsHi]
  · omega

private lemma checkFarkasDualGe_sound {b : FourthBox} {y : List Int} {c1 c2 c3 ub : ℚ}
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InFourthBox b F)
    (hok : checkFarkasDualGe (fourthBoxBVec b) y c1 c2 c3 = (true, ub)) :
    (c1 : ℝ) * a1Param F + (c2 : ℝ) * a2Param F + (c3 : ℝ) * a3Param F ≤ (ub : ℝ) := by
  dsimp only [checkFarkasDualGe] at hok
  injection hok with hbool hub
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, and_assoc] at hbool
  rcases hbool with ⟨_hlen, hall, hc1, hc2, hc3⟩
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  set Fsc : ℝ := (fourthFarkasScale : ℝ)
  have hFsc_pos : 0 < Fsc := by dsimp only [Fsc]; unfold fourthFarkasScale; norm_num
  let w (r : ℕ) : ℝ := (y.getD r 0 : ℝ) / Fsc
  have hw_nn : ∀ r : ℕ, 0 ≤ w r := fun r ↦
    div_nonneg (by exact_mod_cast list_getD_nonneg_of_all_intNonneg hall r) hFsc_pos.le
  have hrow := polyMatRow_le_bVec hF hunit hb
  have hw_row : ∀ r : Fin 11,
      w r.1 * (((polyMatRow r.1).1 : ℝ) * a1Param F
        + ((polyMatRow r.1).2.1 : ℝ) * a2Param F
        + ((polyMatRow r.1).2.2 : ℝ) * a3Param F)
      ≤ ((fourthBoxBVec b).getD r.1 0 : ℝ) * w r.1 := fun r ↦ by
    have hm := mul_le_mul_of_nonneg_left (hrow r) (hw_nn r.1)
    linarith only [hm]
  have hc1R : (c1 : ℝ) ≤
      ((polyMatRow 0).1 : ℝ) * w 0 + ((polyMatRow 1).1 : ℝ) * w 1
        + ((polyMatRow 2).1 : ℝ) * w 2 + ((polyMatRow 3).1 : ℝ) * w 3
        + ((polyMatRow 4).1 : ℝ) * w 4 + ((polyMatRow 5).1 : ℝ) * w 5
        + ((polyMatRow 6).1 : ℝ) * w 6 + ((polyMatRow 7).1 : ℝ) * w 7
        + ((polyMatRow 8).1 : ℝ) * w 8 + ((polyMatRow 9).1 : ℝ) * w 9
        + ((polyMatRow 10).1 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc1
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc1
    have hR : (c1 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc1
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hc2R : (c2 : ℝ) ≤
      ((polyMatRow 0).2.1 : ℝ) * w 0 + ((polyMatRow 1).2.1 : ℝ) * w 1
        + ((polyMatRow 2).2.1 : ℝ) * w 2 + ((polyMatRow 3).2.1 : ℝ) * w 3
        + ((polyMatRow 4).2.1 : ℝ) * w 4 + ((polyMatRow 5).2.1 : ℝ) * w 5
        + ((polyMatRow 6).2.1 : ℝ) * w 6 + ((polyMatRow 7).2.1 : ℝ) * w 7
        + ((polyMatRow 8).2.1 : ℝ) * w 8 + ((polyMatRow 9).2.1 : ℝ) * w 9
        + ((polyMatRow 10).2.1 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc2
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc2
    have hR : (c2 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc2
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hc3R : (c3 : ℝ) ≤
      ((polyMatRow 0).2.2 : ℝ) * w 0 + ((polyMatRow 1).2.2 : ℝ) * w 1
        + ((polyMatRow 2).2.2 : ℝ) * w 2 + ((polyMatRow 3).2.2 : ℝ) * w 3
        + ((polyMatRow 4).2.2 : ℝ) * w 4 + ((polyMatRow 5).2.2 : ℝ) * w 5
        + ((polyMatRow 6).2.2 : ℝ) * w 6 + ((polyMatRow 7).2.2 : ℝ) * w 7
        + ((polyMatRow 8).2.2 : ℝ) * w 8 + ((polyMatRow 9).2.2 : ℝ) * w 9
        + ((polyMatRow 10).2.2 : ℝ) * w 10 := by
    rw [show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl] at hc3
    simp only [List.foldl_cons, List.foldl_nil, zero_add] at hc3
    have hR : (c3 : ℝ) ≤ _ := (Rat.cast_le (K := ℝ)).2 hc3
    dsimp only [w, Fsc]; push_cast at hR; exact hR
  have hubR : (ub : ℝ) =
      ((fourthBoxBVec b).getD 0 0 : ℝ) * w 0 + ((fourthBoxBVec b).getD 1 0 : ℝ) * w 1
        + ((fourthBoxBVec b).getD 2 0 : ℝ) * w 2 + ((fourthBoxBVec b).getD 3 0 : ℝ) * w 3
        + ((fourthBoxBVec b).getD 4 0 : ℝ) * w 4 + ((fourthBoxBVec b).getD 5 0 : ℝ) * w 5
        + ((fourthBoxBVec b).getD 6 0 : ℝ) * w 6 + ((fourthBoxBVec b).getD 7 0 : ℝ) * w 7
        + ((fourthBoxBVec b).getD 8 0 : ℝ) * w 8 + ((fourthBoxBVec b).getD 9 0 : ℝ) * w 9
        + ((fourthBoxBVec b).getD 10 0 : ℝ) * w 10 := by
    rw [← hub, show List.range 11 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10] from rfl]
    simp only [List.foldl_cons, List.foldl_nil, zero_add]
    dsimp only [w, Fsc]; push_cast; rfl
  have hm1 := mul_le_mul_of_nonneg_right hc1R ha1_nn
  have hm2 := mul_le_mul_of_nonneg_right hc2R ha2_nn
  have hm3 := mul_le_mul_of_nonneg_right hc3R ha3_nn
  let rowLhs (k : ℕ) : ℝ :=
    w k * (((polyMatRow k).1 : ℝ) * a1Param F
      + ((polyMatRow k).2.1 : ℝ) * a2Param F
      + ((polyMatRow k).2.2 : ℝ) * a3Param F)
  have hsum_id :
      (((polyMatRow 0).1 : ℝ) * w 0 + ((polyMatRow 1).1 : ℝ) * w 1
          + ((polyMatRow 2).1 : ℝ) * w 2 + ((polyMatRow 3).1 : ℝ) * w 3
          + ((polyMatRow 4).1 : ℝ) * w 4 + ((polyMatRow 5).1 : ℝ) * w 5
          + ((polyMatRow 6).1 : ℝ) * w 6 + ((polyMatRow 7).1 : ℝ) * w 7
          + ((polyMatRow 8).1 : ℝ) * w 8 + ((polyMatRow 9).1 : ℝ) * w 9
          + ((polyMatRow 10).1 : ℝ) * w 10) * a1Param F
        + (((polyMatRow 0).2.1 : ℝ) * w 0 + ((polyMatRow 1).2.1 : ℝ) * w 1
          + ((polyMatRow 2).2.1 : ℝ) * w 2 + ((polyMatRow 3).2.1 : ℝ) * w 3
          + ((polyMatRow 4).2.1 : ℝ) * w 4 + ((polyMatRow 5).2.1 : ℝ) * w 5
          + ((polyMatRow 6).2.1 : ℝ) * w 6 + ((polyMatRow 7).2.1 : ℝ) * w 7
          + ((polyMatRow 8).2.1 : ℝ) * w 8 + ((polyMatRow 9).2.1 : ℝ) * w 9
          + ((polyMatRow 10).2.1 : ℝ) * w 10) * a2Param F
        + (((polyMatRow 0).2.2 : ℝ) * w 0 + ((polyMatRow 1).2.2 : ℝ) * w 1
          + ((polyMatRow 2).2.2 : ℝ) * w 2 + ((polyMatRow 3).2.2 : ℝ) * w 3
          + ((polyMatRow 4).2.2 : ℝ) * w 4 + ((polyMatRow 5).2.2 : ℝ) * w 5
          + ((polyMatRow 6).2.2 : ℝ) * w 6 + ((polyMatRow 7).2.2 : ℝ) * w 7
          + ((polyMatRow 8).2.2 : ℝ) * w 8 + ((polyMatRow 9).2.2 : ℝ) * w 9
          + ((polyMatRow 10).2.2 : ℝ) * w 10) * a3Param F
      = rowLhs 0 + rowLhs 1 + rowLhs 2 + rowLhs 3 + rowLhs 4 + rowLhs 5
          + rowLhs 6 + rowLhs 7 + rowLhs 8 + rowLhs 9 + rowLhs 10 := by
    dsimp only [rowLhs]; ring
  have r0 : rowLhs 0 ≤ ((fourthBoxBVec b).getD 0 0 : ℝ) * w 0 := hw_row 0
  have r1 : rowLhs 1 ≤ ((fourthBoxBVec b).getD 1 0 : ℝ) * w 1 := hw_row 1
  have r2 : rowLhs 2 ≤ ((fourthBoxBVec b).getD 2 0 : ℝ) * w 2 := hw_row 2
  have r3 : rowLhs 3 ≤ ((fourthBoxBVec b).getD 3 0 : ℝ) * w 3 := hw_row 3
  have r4 : rowLhs 4 ≤ ((fourthBoxBVec b).getD 4 0 : ℝ) * w 4 := hw_row 4
  have r5 : rowLhs 5 ≤ ((fourthBoxBVec b).getD 5 0 : ℝ) * w 5 := hw_row 5
  have r6 : rowLhs 6 ≤ ((fourthBoxBVec b).getD 6 0 : ℝ) * w 6 := hw_row 6
  have r7 : rowLhs 7 ≤ ((fourthBoxBVec b).getD 7 0 : ℝ) * w 7 := hw_row 7
  have r8 : rowLhs 8 ≤ ((fourthBoxBVec b).getD 8 0 : ℝ) * w 8 := hw_row 8
  have r9 : rowLhs 9 ≤ ((fourthBoxBVec b).getD 9 0 : ℝ) * w 9 := hw_row 9
  have r10 : rowLhs 10 ≤ ((fourthBoxBVec b).getD 10 0 : ℝ) * w 10 := hw_row 10
  linarith only [hm1, hm2, hm3, hsum_id, hubR, r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10]

private lemma checkFourthBoxEmpty_sound {b : FourthBox} {yInfeas : List Int}
    (hempty : checkFourthBoxEmpty b yInfeas = true)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hb : InFourthBox b F) : False := by
  dsimp only [checkFourthBoxEmpty] at hempty
  rcases hfd : checkFarkasDualGe (fourthBoxBVec b) yInfeas 0 0 0 with ⟨ok, ub⟩
  rw [hfd] at hempty
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hempty
  obtain ⟨rfl, hub_neg⟩ := hempty
  have hle := checkFarkasDualGe_sound hF hunit hb hfd
  have hubR : (ub : ℝ) < 0 := by exact_mod_cast hub_neg
  push_cast at hle
  linarith only [hle, hubR]

private lemma sq_le_secant1D {u0 u1 : ℚ} {x : ℝ}
    (hlo : (u0 : ℝ) ≤ x) (hhi : x ≤ (u1 : ℝ)) :
    x ^ 2 ≤ ((secant1D u0 u1 (u0 * u0) (u1 * u1)).1 : ℝ)
      + ((secant1D u0 u1 (u0 * u0) (u1 * u1)).2 : ℝ) * x := by
  unfold secant1D
  split_ifs with hle
  · have hu10 : (u1 : ℝ) ≤ (u0 : ℝ) := by exact_mod_cast hle
    have hx : x = (u1 : ℝ) := le_antisymm hhi (hu10.trans hlo)
    subst hx; push_cast; ring_nf; exact le_rfl
  · have hlt : (u0 : ℝ) < (u1 : ℝ) := by exact_mod_cast not_le.1 hle
    have hne : (u1 : ℝ) - (u0 : ℝ) ≠ 0 := (sub_pos.2 hlt).ne'
    have hrhs : (((u0 * u0 - ((u1 * u1 - u0 * u0) / (u1 - u0)) * u0 : ℚ) : ℝ)
        + (((u1 * u1 - u0 * u0) / (u1 - u0) : ℚ) : ℝ) * x)
        = ((u0 : ℝ) + (u1 : ℝ)) * x - (u0 : ℝ) * (u1 : ℝ) := by
      push_cast; field_simp [hne]; ring
    rw [hrhs]
    exact sq_secant_le hlo hhi

private lemma secant1D_div32_eq_secantVal {x0 x1 f0 f1 : ℚ} {a1 : ℝ} (hlt : ¬ x1 ≤ x0) :
    ((secant1D x0 x1 f0 f1).1 : ℝ) + ((secant1D x0 x1 f0 f1).2 : ℝ) * a1
      = secantVal ((x0 / 32 : ℚ) : ℝ) ((x1 / 32 : ℚ) : ℝ) (f0 : ℝ) (f1 : ℝ) (a1 / 32) := by
  have hltQ : x0 < x1 := not_le.1 hlt
  have hltR : ((x0 / 32 : ℚ) : ℝ) < ((x1 / 32 : ℚ) : ℝ) := by
    push_cast; linarith [show (x0 : ℝ) < (x1 : ℝ) by exact_mod_cast hltQ]
  have hne : (x1 : ℝ) - (x0 : ℝ) ≠ 0 :=
    (sub_pos.2 (show (x0 : ℝ) < (x1 : ℝ) by exact_mod_cast hltQ)).ne'
  unfold secant1D secantVal
  simp only [hlt, hltR, ↓reduceIte]
  push_cast
  field_simp [hne]
  ring

private lemma m_sq_le_secant1D {x0 x1 : ℚ} {a1 : ℝ}
    (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ)) :
    (a1 / 32) ^ 2 ≤ ((secant1D x0 x1 ((x0 / 32) * (x0 / 32)) ((x1 / 32) * (x1 / 32))).1 : ℝ)
      + ((secant1D x0 x1 ((x0 / 32) * (x0 / 32)) ((x1 / 32) * (x1 / 32))).2 : ℝ) * a1 := by
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : (x1 : ℝ) ≤ (x0 : ℝ) := by exact_mod_cast hle
    have hx : a1 = (x1 : ℝ) := le_antisymm hhi (hx10.trans hlo)
    subst hx; push_cast; ring_nf; exact le_rfl
  · rw [secant1D_div32_eq_secantVal hle]
    have hltQ : x0 < x1 := not_le.1 hle
    have hltX : (x0 : ℝ) < (x1 : ℝ) := by exact_mod_cast hltQ
    have hneX : (x1 : ℝ) - (x0 : ℝ) ≠ 0 := (sub_pos.2 hltX).ne'
    have hltR : ((x0 / 32 : ℚ) : ℝ) < ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
    unfold secantVal
    simp only [hltR, ↓reduceIte]
    set m0 : ℝ := ((x0 / 32 : ℚ) : ℝ)
    set m1 : ℝ := ((x1 / 32 : ℚ) : ℝ)
    have hm_lo : m0 ≤ a1 / 32 := by dsimp only [m0]; push_cast; linarith
    have hm_hi : a1 / 32 ≤ m1 := by dsimp only [m1]; push_cast; linarith
    have hrhs : (((x0 / 32) * (x0 / 32) : ℚ) : ℝ)
          + (((((x1 / 32) * (x1 / 32) : ℚ) : ℝ) - (((x0 / 32) * (x0 / 32) : ℚ) : ℝ))
              / (m1 - m0)) * (a1 / 32 - m0)
        = (m0 + m1) * (a1 / 32) - m0 * m1 := by
      dsimp only [m0, m1]; push_cast; field_simp [hneX]; ring
    rw [hrhs]
    exact sq_secant_le hm_lo hm_hi

private lemma m_pow15_le_secant1D {x0 x1 smLo smHi : ℚ} {a1 : ℝ}
    (hx0_nn : 0 ≤ x0) (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ))
    (hsmLo_nn : 0 ≤ smLo) (hsmHi_nn : 0 ≤ smHi)
    (hsmLo_sq : x0 / 32 ≤ smLo * smLo) (hsmHi_sq : x1 / 32 ≤ smHi * smHi) :
    (a1 / 32) * √(a1 / 32)
      ≤ ((secant1D x0 x1 ((x0 / 32) * smLo) ((x1 / 32) * smHi)).1 : ℝ)
        + ((secant1D x0 x1 ((x0 / 32) * smLo) ((x1 / 32) * smHi)).2 : ℝ) * a1 := by
  have hm0_nn : (0 : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by exact_mod_cast div_nonneg hx0_nn (by norm_num)
  have hm_lo : ((x0 / 32 : ℚ) : ℝ) ≤ a1 / 32 := by push_cast; linarith
  have hm_hi : a1 / 32 ≤ ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
  have hm1_nn : (0 : ℝ) ≤ ((x1 / 32 : ℚ) : ℝ) := hm0_nn.trans (hm_lo.trans hm_hi)
  have huLo_nn : (0 : ℝ) ≤ (((x0 / 32) * smLo : ℚ) : ℝ) :=
    by exact_mod_cast mul_nonneg (div_nonneg hx0_nn (by norm_num)) hsmLo_nn
  have huHi_nn : (0 : ℝ) ≤ (((x1 / 32) * smHi : ℚ) : ℝ) := by
    have hx1_nn : (0 : ℚ) ≤ x1 / 32 := by exact_mod_cast hm1_nn
    exact_mod_cast mul_nonneg hx1_nn hsmHi_nn
  have hcLo : (((x0 / 32 : ℚ) : ℝ)) ^ 3 ≤ ((((x0 / 32) * smLo : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x0 / 32 : ℚ) : ℝ) ≤ (smLo : ℝ) * (smLo : ℝ) := by exact_mod_cast hsmLo_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (sq_nonneg ((x0 / 32 : ℚ) : ℝ))
    push_cast at hm ⊢; linarith
  have hcHi : (((x1 / 32 : ℚ) : ℝ)) ^ 3 ≤ ((((x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x1 / 32 : ℚ) : ℝ) ≤ (smHi : ℝ) * (smHi : ℝ) := by exact_mod_cast hsmHi_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (sq_nonneg ((x1 / 32 : ℚ) : ℝ))
    push_cast at hm ⊢; linarith
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : ((x1 / 32 : ℚ) : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by
      exact_mod_cast div_le_div_of_nonneg_right hle (by norm_num : (0 : ℚ) ≤ 32)
    have hx : a1 / 32 = ((x1 / 32 : ℚ) : ℝ) := le_antisymm hm_hi (hx10.trans hm_lo)
    rw [hx]
    have hsq : (((x1 / 32 : ℚ) : ℝ) * √((x1 / 32 : ℚ) : ℝ)) ^ 2
        ≤ ((((x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hm1_nn]; linarith
    rw [← Real.sqrt_sq (by positivity : 0 ≤ ((x1 / 32 : ℚ) : ℝ) * √((x1 / 32 : ℚ) : ℝ)),
      ← Real.sqrt_sq huHi_nn]
    exact (Real.sqrt_le_sqrt hsq).trans_eq (by ring)
  · rw [secant1D_div32_eq_secantVal hle]
    exact pow15_le_secantVal hm0_nn hm_lo hm_hi huLo_nn huHi_nn hcLo hcHi

private lemma m_pow25_le_secant1D {x0 x1 smLo smHi : ℚ} {a1 : ℝ}
    (hx0_nn : 0 ≤ x0) (hlo : (x0 : ℝ) ≤ a1) (hhi : a1 ≤ (x1 : ℝ))
    (hsmLo_nn : 0 ≤ smLo) (hsmHi_nn : 0 ≤ smHi)
    (hsmLo_sq : x0 / 32 ≤ smLo * smLo) (hsmHi_sq : x1 / 32 ≤ smHi * smHi) :
    (a1 / 32) ^ 2 * √(a1 / 32)
      ≤ ((secant1D x0 x1 ((x0 / 32) * (x0 / 32) * smLo) ((x1 / 32) * (x1 / 32) * smHi)).1 : ℝ)
        + ((secant1D x0 x1 ((x0 / 32) * (x0 / 32) * smLo) ((x1 / 32) * (x1 / 32) * smHi)).2 : ℝ)
          * a1 := by
  have hm0_nn : (0 : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by exact_mod_cast div_nonneg hx0_nn (by norm_num)
  have hm_lo : ((x0 / 32 : ℚ) : ℝ) ≤ a1 / 32 := by push_cast; linarith
  have hm_hi : a1 / 32 ≤ ((x1 / 32 : ℚ) : ℝ) := by push_cast; linarith
  have hm1_nn : (0 : ℝ) ≤ ((x1 / 32 : ℚ) : ℝ) := hm0_nn.trans (hm_lo.trans hm_hi)
  have hvLo_nn : (0 : ℝ) ≤ (((x0 / 32) * (x0 / 32) * smLo : ℚ) : ℝ) := by
    have hq : (0 : ℚ) ≤ x0 / 32 := div_nonneg hx0_nn (by norm_num)
    exact_mod_cast mul_nonneg (mul_nonneg hq hq) hsmLo_nn
  have hvHi_nn : (0 : ℝ) ≤ (((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ) := by
    have hq : (0 : ℚ) ≤ x1 / 32 := by exact_mod_cast hm1_nn
    exact_mod_cast mul_nonneg (mul_nonneg hq hq) hsmHi_nn
  have hcLo : (((x0 / 32 : ℚ) : ℝ)) ^ 5 ≤ ((((x0 / 32) * (x0 / 32) * smLo : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x0 / 32 : ℚ) : ℝ) ≤ (smLo : ℝ) * (smLo : ℝ) := by exact_mod_cast hsmLo_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (pow_nonneg hm0_nn 4)
    push_cast at hm ⊢; linarith
  have hcHi : (((x1 / 32 : ℚ) : ℝ)) ^ 5 ≤ ((((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
    have hsqR : ((x1 / 32 : ℚ) : ℝ) ≤ (smHi : ℝ) * (smHi : ℝ) := by exact_mod_cast hsmHi_sq
    have hm := mul_le_mul_of_nonneg_left hsqR (pow_nonneg hm1_nn 4)
    push_cast at hm ⊢; linarith
  by_cases hle : x1 ≤ x0
  · unfold secant1D; simp only [hle, ↓reduceIte]
    have hx10 : ((x1 / 32 : ℚ) : ℝ) ≤ ((x0 / 32 : ℚ) : ℝ) := by
      exact_mod_cast div_le_div_of_nonneg_right hle (by norm_num : (0 : ℚ) ≤ 32)
    have hx : a1 / 32 = ((x1 / 32 : ℚ) : ℝ) := le_antisymm hm_hi (hx10.trans hm_lo)
    rw [hx]
    have hsq : (((x1 / 32 : ℚ) : ℝ) ^ 2 * √((x1 / 32 : ℚ) : ℝ)) ^ 2
        ≤ ((((x1 / 32) * (x1 / 32) * smHi : ℚ) : ℝ)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hm1_nn]; linarith
    rw [← Real.sqrt_sq (by positivity : 0 ≤ ((x1 / 32 : ℚ) : ℝ) ^ 2 * √((x1 / 32 : ℚ) : ℝ)),
      ← Real.sqrt_sq hvHi_nn]
    exact (Real.sqrt_le_sqrt hsq).trans_eq (by ring)
  · rw [secant1D_div32_eq_secantVal hle]
    exact pow25_le_secantVal hm0_nn hm_lo hm_hi hvLo_nn hvHi_nn hcLo hcHi

private def aff3Eval (a : ℚ × ℚ × ℚ × ℚ) (x y z : ℝ) : ℝ :=
  (a.1 : ℝ) + (a.2.1 : ℝ) * x + (a.2.2.1 : ℝ) * y + (a.2.2.2 : ℝ) * z

private lemma aff3Eval_add (a b : ℚ × ℚ × ℚ × ℚ) (x y z : ℝ) :
    aff3Eval (aff3Add a b) x y z = aff3Eval a x y z + aff3Eval b x y z := by
  unfold aff3Eval aff3Add; push_cast; ring

private lemma aff3Eval_scale (s : ℚ) (a : ℚ × ℚ × ℚ × ℚ) (x y z : ℝ) :
    aff3Eval (aff3Scale s a) x y z = (s : ℝ) * aff3Eval a x y z := by
  unfold aff3Eval aff3Scale; push_cast; ring

private lemma aff3Eval_amgm {rho : ℚ} (a b : ℚ × ℚ × ℚ × ℚ) (x y z : ℝ) :
    aff3Eval (amgmAff rho a b) x y z
      = (1 / 2 : ℝ) * ((rho : ℝ) * aff3Eval a x y z + (1 / (rho : ℝ)) * aff3Eval b x y z) := by
  unfold amgmAff
  rw [aff3Eval_add, aff3Eval_scale, aff3Eval_scale]
  push_cast; ring

private lemma mul_le_mcAffine {u0 u1 v0 v1 : ℚ} {u v : ℝ}
    (hu0 : (u0 : ℝ) ≤ u) (hu1 : u ≤ (u1 : ℝ))
    (hv0 : (v0 : ℝ) ≤ v) (hv1 : v ≤ (v1 : ℝ)) :
    u * v ≤ ((mcAffine u0 u1 v0 v1).1 : ℝ)
      + ((mcAffine u0 u1 v0 v1).2.1 : ℝ) * u
      + ((mcAffine u0 u1 v0 v1).2.2 : ℝ) * v := by
  unfold mcAffine; push_cast; nlinarith

private lemma mul_le_mcAffineLin {uLo uHi vLo vHi : ℚ} {uLin vLin : ℚ × ℚ × ℚ} {x y z : ℝ}
    (hu0 : (uLo : ℝ) ≤ (uLin.1 : ℝ) * x + (uLin.2.1 : ℝ) * y + (uLin.2.2 : ℝ) * z)
    (hu1 : (uLin.1 : ℝ) * x + (uLin.2.1 : ℝ) * y + (uLin.2.2 : ℝ) * z ≤ (uHi : ℝ))
    (hv0 : (vLo : ℝ) ≤ (vLin.1 : ℝ) * x + (vLin.2.1 : ℝ) * y + (vLin.2.2 : ℝ) * z)
    (hv1 : (vLin.1 : ℝ) * x + (vLin.2.1 : ℝ) * y + (vLin.2.2 : ℝ) * z ≤ (vHi : ℝ)) :
    ((uLin.1 : ℝ) * x + (uLin.2.1 : ℝ) * y + (uLin.2.2 : ℝ) * z)
      * ((vLin.1 : ℝ) * x + (vLin.2.1 : ℝ) * y + (vLin.2.2 : ℝ) * z)
      ≤ aff3Eval (mcAffineLin uLo uHi vLo vHi uLin vLin) x y z := by
  have h := mul_le_mcAffine hu0 hu1 hv0 hv1
  refine h.trans_eq ?_
  unfold aff3Eval mcAffineLin mcAffine
  push_cast; ring

private lemma j24PolyAff_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {x0 x1 y0 y1 z0 z1 : ℚ}
    (hx0 : (x0 : ℝ) ≤ a1Param F) (hx1 : a1Param F ≤ (x1 : ℝ))
    (hy0 : (y0 : ℝ) ≤ a2Param F) (hy1 : a2Param F ≤ (y1 : ℝ))
    (hz0 : (z0 : ℝ) ≤ a3Param F) (hz1 : a3Param F ≤ (z1 : ℝ)) :
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ aff3Eval (j24PolyAff x0 x1 y0 y1 z0 z1) (a1Param F) (a2Param F) (a3Param F) := by
  set a1 := a1Param F; set a2 := a2Param F; set a3 := a3Param F
  set M2 : ℝ := a1 / 32
  set B2 : ℝ := (a1 + 2 * a2 - a3) / 144
  set Bt2 : ℝ := a2 / 216
  set Ct2 : ℝ := a3 / 320
  have hM_eq : M2 = ((1 / 32 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    dsimp only [M2]; push_cast; ring
  have hB_eq : B2 = ((1 / 144 : ℚ) : ℝ) * a1 + ((1 / 72 : ℚ) : ℝ) * a2
      + ((-1 / 144 : ℚ) : ℝ) * a3 := by
    dsimp only [B2]; push_cast; ring
  have hBt_eq : Bt2 = ((0 : ℚ) : ℝ) * a1 + ((1 / 216 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    dsimp only [Bt2]; push_cast; ring
  have hCt_eq : Ct2 = ((0 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((1 / 320 : ℚ) : ℝ) * a3 := by
    dsimp only [Ct2]; push_cast; ring
  have hM0 : ((x0 / 32 : ℚ) : ℝ) ≤ M2 := by dsimp only [M2]; push_cast; linarith
  have hM1 : M2 ≤ ((x1 / 32 : ℚ) : ℝ) := by dsimp only [M2]; push_cast; linarith
  have hB_nn : 0 ≤ B2 := by
    dsimp only [B2, a1, a2, a3]
    exact div_nonneg hF.a1_add_two_a2_sub_a3_nonneg (by norm_num)
  have hB_le1 : B2 ≤ 1 := by
    have h := hF.a1_add_two_a2_sub_a3_le; rw [hunit] at h
    dsimp only [B2, a1, a2, a3]; linarith
  have hB0 : ((max 0 ((x0 + 2 * y0 - z1) / 144) : ℚ) : ℝ) ≤ B2 := by
    rw [Rat.cast_max, Rat.cast_zero]
    refine max_le hB_nn ?_
    dsimp only [B2]; push_cast; linarith
  have hB1 : B2 ≤ ((min 1 ((x1 + 2 * y1 - z0) / 144) : ℚ) : ℝ) := by
    rw [Rat.cast_min, Rat.cast_one]
    refine le_min hB_le1 ?_
    dsimp only [B2]; push_cast; linarith
  have hBt0 : ((y0 / 216 : ℚ) : ℝ) ≤ Bt2 := by dsimp only [Bt2]; push_cast; linarith
  have hBt1 : Bt2 ≤ ((y1 / 216 : ℚ) : ℝ) := by dsimp only [Bt2]; push_cast; linarith
  have hCt0 : ((z0 / 320 : ℚ) : ℝ) ≤ Ct2 := by dsimp only [Ct2]; push_cast; linarith
  have hCt1 : Ct2 ≤ ((z1 / 320 : ℚ) : ℝ) := by dsimp only [Ct2]; push_cast; linarith
  have hpoly : gaussE d (J4c (gaussE d) F ^ 4) ≤
      8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
      + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
      + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := hF.J4c_pow4_le_poly
  have b0 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (1 / 32, 0, 0))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hM_eq ▸ hM0) (hM_eq ▸ hM1)
  have b1 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (1 / 144, 1 / 72, -1 / 144))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hB_eq ▸ hB0) (hB_eq ▸ hB1)
  have b2 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b3 := mul_le_mcAffineLin (uLin := (1 / 32, 0, 0)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hM_eq ▸ hM0) (hM_eq ▸ hM1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b4 := mul_le_mcAffineLin
    (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (1 / 144, 1 / 72, -1 / 144))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hB_eq ▸ hB0) (hB_eq ▸ hB1)
  have b5 := mul_le_mcAffineLin (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b6 := mul_le_mcAffineLin (uLin := (1 / 144, 1 / 72, -1 / 144)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hB_eq ▸ hB0) (hB_eq ▸ hB1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b7 := mul_le_mcAffineLin (uLin := (0, 1 / 216, 0)) (vLin := (0, 1 / 216, 0))
    (x := a1) (y := a2) (z := a3)
    (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1) (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1)
  have b8 := mul_le_mcAffineLin (uLin := (0, 1 / 216, 0)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hBt_eq ▸ hBt0) (hBt_eq ▸ hBt1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  have b9 := mul_le_mcAffineLin (uLin := (0, 0, 1 / 320)) (vLin := (0, 0, 1 / 320))
    (x := a1) (y := a2) (z := a3)
    (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1) (hCt_eq ▸ hCt0) (hCt_eq ▸ hCt1)
  dsimp only at b0 b1 b2 b3 b4 b5 b6 b7 b8 b9
  simp only [← hM_eq, ← hB_eq, ← hBt_eq, ← hCt_eq] at b0 b1 b2 b3 b4 b5 b6 b7 b8 b9
  unfold j24PolyAff
  dsimp only
  simp only [aff3Eval_add, aff3Eval_scale]
  push_cast
  linarith [sq M2, sq B2, sq Bt2, sq Ct2]

private lemma j24ClassicAff_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) {y0 y1 : ℚ} (hy0 : (y0 : ℝ) ≤ a2Param F) (hy1 : a2Param F ≤ (y1 : ℝ)) :
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ aff3Eval (j24ClassicAff y0 y1) (a1Param F) (a2Param F) (a3Param F) := by
  have h1 := hF.J4c_pow4_le
  have h2 := sq_le_secant1D hy0 hy1
  unfold j24ClassicAff aff3Eval
  dsimp only; push_cast; linarith

private lemma j24AffWiener_sound {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    {x0 x1 y0 y1 z0 z1 : ℚ}
    (hx0 : (x0 : ℝ) ≤ a1Param F) (hx1 : a1Param F ≤ (x1 : ℝ))
    (hy0 : (y0 : ℝ) ≤ a2Param F) (hy1 : a2Param F ≤ (y1 : ℝ))
    (hz0 : (z0 : ℝ) ≤ a3Param F) (hz1 : a3Param F ≤ (z1 : ℝ)) :
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ aff3Eval (j24AffWiener x0 x1 y0 y1 z0 z1) (a1Param F) (a2Param F) (a3Param F) := by
  unfold j24AffWiener; dsimp only; split_ifs
  · exact j24PolyAff_sound hF hunit hx0 hx1 hy0 hy1 hz0 hz1
  · exact j24ClassicAff_sound hF hy0 hy1

private lemma gaussE_fourthBasePoly_eq (c : FourthSOSCell)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    let S : ℝ := (fourthParamScale : ℝ)
    let J1 := J2 (gaussE d) F
    let J2p := J4c (gaussE d) F
    let J3 := J6 (gaussE d) F
    gaussE d (fourthBasePoly c F)
      = (c.c0 : ℝ) / S
        + (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        - ((c.c4 : ℝ) / S) * sParam F
        + ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15)
        + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F)
        + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1Param F)
        + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1Param F)
        + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2Param F)
        + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3Param F)
        + ((c.qj4.getD 0 0 : ℝ) / S) * gaussE d (J1 ^ 4)
        + ((c.qj4.getD 1 0 : ℝ) / S) * gaussE d (J2p ^ 4)
        + ((c.qj4.getD 2 0 : ℝ) / S) * gaussE d (J3 ^ 4)
        + ((c.qj4.getD 3 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J2p ^ 2)
        + ((c.qj4.getD 4 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J3 ^ 2)
        + ((c.qj4.getD 5 0 : ℝ) / S) * gaussE d (J2p ^ 2 * J3 ^ 2)
        + (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * trM3Param F)
        + ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1Param F)
        + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2Param F)
        + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3Param F) := by
  intro S J1 J2p J3
  have hE := gaussE_isGaussianExpectation d
  have houF : ouL F = -(C 4 * F) := by simpa only [map_ofNat] using hF.eig
  have hgF : gaussE d F = 0 := by
    have h := gE_orthog_of_ouL hE (P := 1) (Q := F) (a := 0) (b := 4)
      (by simp [ouL_apply]) houF (by norm_num)
    simpa using h
  have hgF_J1 : gaussE d (F * J1) = 0 :=
    gE_orthog_of_ouL hE houF hF.ouL_J2_C (by norm_num)
  have hgF_J3 : gaussE d (F * J3) = 0 :=
    gE_orthog_of_ouL hE houF hF.ouL_J6_C (by norm_num)
  have hg1 : gaussE d 1 = 1 := by
    rw [show (1 : MvPolynomial (Fin d) ℝ) = C 1 from rfl, gE_C hE]
  have hg3 : gaussE d 3 = 3 := by
    rw [show (3 : MvPolynomial (Fin d) ℝ) = C 3 from map_ofNat C 3, gE_C hE]
  have hg15 : gaussE d 15 = 15 := by
    rw [show (15 : MvPolynomial (Fin d) ℝ) = C 15 from map_ofNat C 15, gE_C hE]
  have hs_def : gaussE d (F ^ 4) - 3 = sParam F := rfl
  have hlst1 : gaussE d (3 * F ^ 2) - gaussE d (F ^ 4) + gaussE d (3 * F ^ 2 * u1Poly F) = 0 := by
    have h := gE_lst1_zero hF; rwa [map_add, map_sub] at h
  have hxj2 : gaussE d (F ^ 3) - gaussE d (6 * (F * J4c (gaussE d) F)) = 0 := by
    have h := hF.gE_F3_sub_six_F_J4c; rwa [map_sub] at h
  have hgJ1_sq : gaussE d (J1 ^ 2) = (1 / 16 : ℝ) * a1Param F := by unfold J1 a1Param; ring
  have hgJ2_sq : gaussE d (J2p ^ 2) = (1 / 36 : ℝ) * a2Param F := by unfold J2p a2Param; ring
  have hgJ3_sq : gaussE d (J3 ^ 2) = (1 / 16 : ℝ) * a3Param F := by unfold J3 a3Param; ring
  have hgJ1_3 : gaussE d (J1 ^ 3) = 8 * trM3Param F := by unfold J1 trM3Param; ring
  have hNoMw : gaussE d (fourthBasePolyNoMw c F)
      = (c.c0 : ℝ) / S
        + (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        - ((c.c4 : ℝ) / S) * sParam F
        + ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15)
        + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F)
        + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1Param F)
        + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1Param F)
        + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2Param F)
        + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3Param F)
        + ((c.qj4.getD 0 0 : ℝ) / S) * gaussE d (J1 ^ 4)
        + ((c.qj4.getD 1 0 : ℝ) / S) * gaussE d (J2p ^ 4)
        + ((c.qj4.getD 2 0 : ℝ) / S) * gaussE d (J3 ^ 4)
        + ((c.qj4.getD 3 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J2p ^ 2)
        + ((c.qj4.getD 4 0 : ℝ) / S) * gaussE d (J1 ^ 2 * J3 ^ 2)
        + ((c.qj4.getD 5 0 : ℝ) / S) * gaussE d (J2p ^ 2 * J3 ^ 2)
        + (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * trM3Param F) := by
    unfold fourthBasePolyNoMw; dsimp only []
    simp only [map_add, map_sub, C_mul_apply, gE_C hE]
    rw [hgF, hunit, hg1, hg3, hg15, hs_def, hlst1,
      gE_F2_u2 hF hunit, gE_F2_u3 hF hunit,
      hgF_J1, hgF_J3, hxj2,
      hF.orthog_J2_J4c hE, hF.orthog_J2_J6 hE, hF.orthog_J4c_J6 hE,
      hgJ1_sq, hgJ2_sq, hgJ3_sq, hgJ1_3]
    dsimp only [S, J1, J2p, J3]; ring
  have hMw : gaussE d (fourthMwPoly c F)
      = ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1Param F)
        + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2Param F)
        + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3Param F) := by
    unfold fourthMwPoly; dsimp only []
    simp only [map_add, C_mul_apply,
      hF.gE_gam_J2_self, hF.gE_gam_J4c_self, hF.gE_gam_J6_self,
      hF.gE_gam_J2_J4c, hF.gE_gam_J2_J6, hF.gE_gam_J4c_J6]
    dsimp only [S]; ring
  unfold fourthBasePoly
  rw [map_add, hNoMw, hMw]; ring

private lemma extract_tightened_box_and_m6 {c : FourthSOSCell}
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InFourthBox (fourthCellBox c) F)
    (hokBox : farkasOkBox c = true) (hokWits : farkasOkWits c = true) :
    let x0 := c.tightLo.getD 0 0; let y0 := c.tightLo.getD 1 0; let z0 := c.tightLo.getD 2 0
    let x1 := c.tightHi.getD 0 0; let y1 := c.tightHi.getD 1 0; let z1 := c.tightHi.getD 2 0
    (0 ≤ x0 ∧ (x0 : ℝ) ≤ a1Param F ∧ a1Param F ≤ (x1 : ℝ)) ∧
    (0 ≤ y0 ∧ (y0 : ℝ) ≤ a2Param F ∧ a2Param F ≤ (y1 : ℝ)) ∧
    (0 ≤ z0 ∧ (z0 : ℝ) ≤ a3Param F ∧ a3Param F ≤ (z1 : ℝ)) ∧
    (0 ≤ c.omegaOp ∧ a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (fourthOmScale : ℝ)) ^ 2) ∧
    gaussE d (F ^ 6) - 15 ≤ (c.m6Ub : ℝ) := by
  intro x0 y0 z0 x1 y1 z1
  dsimp only [farkasOkBox] at hokBox
  simp only [Bool.and_eq_true, and_assoc, List.all_eq_true, List.mem_range] at hokBox
  rcases hokBox with ⟨_tl1, _tl2, _tl3, _tl4, hbox_all⟩
  dsimp only [farkasOkWits] at hokWits
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, intNonneg_iff, and_assoc]
    at hokWits
  rcases hokWits with ⟨_hw1, _hw2, hw3, hw4, _hw5, _hw6,
    hw7, hw8, hw9, hw10, hw11, _hw12, _hw13, _hw14, hw15, hw16⟩
  obtain ⟨ha1_nn, _, ha2_nn, _, ha3_nn, _⟩ := a_polytope_bounds hF hunit
  have hcoord_bounds : ∀ coord < 3,
      let tlo := c.tightLo.getD coord 0
      let thi := c.tightHi.getD coord 0
      let val : ℝ := if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F
      0 ≤ tlo ∧ (tlo : ℝ) ≤ val ∧ val ≤ (thi : ℝ) := fun coord hlt ↦ by
    have hc := hbox_all coord hlt
    dsimp only at hc ⊢
    set tlo := c.tightLo.getD coord 0
    set thi := c.tightHi.getD coord 0
    set e1 : ℚ := if coord == 0 then 1 else 0
    set e2 : ℚ := if coord == 1 then 1 else 0
    set e3 : ℚ := if coord == 2 then 1 else 0
    rcases hhi_eq : checkFarkasDualGe (fourthBoxBVec (fourthCellBox c))
      (c.boxDualsHi.getD coord []) e1 e2 e3 with ⟨okHi, ubHi⟩
    rw [hhi_eq] at hc
    simp only [decide_eq_true_eq] at hc
    rcases hc with ⟨htlo_nn, _hle, hlo_ok, rfl, hub_hi⟩
    have hhi_val := checkFarkasDualGe_sound hF hunit hb hhi_eq
    have hub_hiR : (ubHi : ℝ) ≤ (thi : ℝ) := by exact_mod_cast hub_hi
    have he_val : (e1 : ℝ) * a1Param F + (e2 : ℝ) * a2Param F + (e3 : ℝ) * a3Param F
        = if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F := by
      rcases coord with _ | _ | _ | coord <;> try omega
      all_goals dsimp only [e1, e2, e3]; simp
    have hval_hi : (if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F)
        ≤ (thi : ℝ) := by linarith only [hhi_val, hub_hiR, he_val]
    have hval_lo : (tlo : ℝ)
        ≤ (if coord = 0 then a1Param F else if coord = 1 then a2Param F else a3Param F) := by
      by_cases hz : tlo = 0
      · rw [hz, Rat.cast_zero]
        rcases coord with _ | _ | _ | coord <;> try omega
        · simpa using ha1_nn
        · simpa using ha2_nn
        · simpa using ha3_nn
      · have hbeq : (tlo == 0) = false := beq_false_of_ne hz
        rw [hbeq] at hlo_ok
        simp only [Bool.false_eq_true, ↓reduceIte] at hlo_ok
        rcases hlo_eq : checkFarkasDualGe (fourthBoxBVec (fourthCellBox c))
          (c.boxDualsLo.getD coord []) (-e1) (-e2) (-e3) with ⟨okL, ubNegL⟩
        rw [hlo_eq] at hlo_ok
        simp only [Bool.and_eq_true, decide_eq_true_eq] at hlo_ok
        obtain ⟨rfl, htlo_le⟩ := hlo_ok
        have hlo_val := checkFarkasDualGe_sound hF hunit hb hlo_eq
        have htloR : (tlo : ℝ) ≤ -(ubNegL : ℝ) := by exact_mod_cast htlo_le
        push_cast at hlo_val
        linarith only [hlo_val, htloR, he_val]
    exact ⟨htlo_nn, hval_lo, hval_hi⟩
  have hx_b : 0 ≤ x0 ∧ (x0 : ℝ) ≤ a1Param F ∧ a1Param F ≤ (x1 : ℝ) := by
    simpa [x0, x1] using hcoord_bounds 0 (by decide)
  have hy_b : 0 ≤ y0 ∧ (y0 : ℝ) ≤ a2Param F ∧ a2Param F ≤ (y1 : ℝ) := by
    simpa [y0, y1] using hcoord_bounds 1 (by decide)
  have hz_b : 0 ≤ z0 ∧ (z0 : ℝ) ≤ a3Param F ∧ a3Param F ≤ (z1 : ℝ) := by
    simpa [z0, z1] using hcoord_bounds 2 (by decide)
  have hom_sq : a1Param F / 32 ≤ ((c.omegaOp : ℝ) / (fourthOmScale : ℝ)) ^ 2 := by
    have hmHi_le : ((x1 / 32 : ℚ) : ℝ)
        ≤ (((c.omegaOp : ℚ) / (fourthOmScale : ℚ))
            * ((c.omegaOp : ℚ) / (fourthOmScale : ℚ)) : ℝ) := by
      exact_mod_cast hw16
    push_cast at hmHi_le
    linarith only [hx_b.2.2, hmHi_le]
  have hm6_le : gaussE d (F ^ 6) - 15 ≤ (c.m6Ub : ℝ) := by
    have h6_cap := hF.sixth_moment_le_4464675 (gaussE_isGaussianExpectation d) (gaussE_sq_nonneg F)
    rw [hunit] at h6_cap
    have h6_cell := hF.sixth_cumulant_le_cell hunit
    set sTop : ℚ := min c.sHi ((9 / 4 : ℚ) * x1 + (3 / 2 : ℚ) * y1 + (3 / 4 : ℚ) * z1)
    set n3Max : ℚ := 18 * x1
    set n2Max : ℚ := min 576 (max 0 (4 * x1 + 8 * y1 - 4 * z0))
    have hs_le_top : sParam F ≤ (sTop : ℝ) := by
      dsimp only [sTop]; rw [Rat.cast_min]
      refine le_min hb.2.1 ?_
      rw [sParam_eq hF hunit]; push_cast; linarith only [hx_b.2.2, hy_b.2.2, hz_b.2.2]
    have hk3_sq : (gaussE d (F ^ 3)) ^ 2 ≤ (y1 : ℝ) := by
      have h := hF.third_moment_sq_le_a2; rw [hunit, mul_one] at h; linarith only [h, hy_b.2.2]
    have hn3_nn := hF.n3Param_nonneg
    have hn2_nn := hF.n2Param_nonneg
    have hn3_le : n3Param F ≤ (n3Max : ℝ) := by
      unfold n3Param; dsimp only [n3Max]; push_cast; linarith only [hx_b.2.2]
    have hn2_le : n2Param F ≤ (n2Max : ℝ) := by
      dsimp only [n2Max]; rw [Rat.cast_min, Rat.cast_max, Rat.cast_zero]
      refine le_min ?_ (le_max_of_le_right ?_)
      · rw [hF.n2Param_eq_invH2]
        have hinv := hF.invH2_le; rw [hunit] at hinv; push_cast; linarith only [hinv]
      · unfold n2Param; push_cast; linarith only [hx_b.2.2, hy_b.2.2, hz_b.2.1]
    have hsn3_nn : (0 : ℝ) ≤ (c.sn3Ub : ℝ) := by exact_mod_cast hw7
    have hsn2_nn : (0 : ℝ) ≤ (c.sn2Ub : ℝ) := by exact_mod_cast hw9
    have hsn3_le : √(n3Param F) ≤ (c.sn3Ub : ℝ) := by
      have hsq : n3Param F ≤ (c.sn3Ub : ℝ) ^ 2 := by
        have hq : (n3Max : ℝ) ≤ (c.sn3Ub : ℝ) * (c.sn3Ub : ℝ) := by exact_mod_cast hw8
        linarith only [hn3_le, hq]
      rw [← Real.sqrt_sq hsn3_nn]; exact Real.sqrt_le_sqrt hsq
    have hsn2_le : √(n2Param F) ≤ (c.sn2Ub : ℝ) := by
      have hsq : n2Param F ≤ (c.sn2Ub : ℝ) ^ 2 := by
        have hq : (n2Max : ℝ) ≤ (c.sn2Ub : ℝ) * (c.sn2Ub : ℝ) := by exact_mod_cast hw10
        linarith only [hn2_le, hq]
      rw [← Real.sqrt_sq hsn2_nn]; exact Real.sqrt_le_sqrt hsq
    have hp1 : n3Param F * √(n3Param F) ≤ (n3Max : ℝ) * (c.sn3Ub : ℝ) :=
      mul_le_mul hn3_le hsn3_le (Real.sqrt_nonneg _) (hn3_nn.trans hn3_le)
    have hp2 : n3Param F * √(n2Param F) ≤ (n3Max : ℝ) * (c.sn2Ub : ℝ) :=
      mul_le_mul hn3_le hsn2_le (Real.sqrt_nonneg _) (hn3_nn.trans hn3_le)
    have hp3 : √(n3Param F) * n2Param F ≤ (c.sn3Ub : ℝ) * (n2Max : ℝ) :=
      mul_le_mul hsn3_le hn2_le hn2_nn hsn3_nn
    have hp4 : n2Param F * √(n2Param F) ≤ (n2Max : ℝ) * (c.sn2Ub : ℝ) :=
      mul_le_mul hn2_le hsn2_le (Real.sqrt_nonneg _) (hn2_nn.trans hn2_le)
    set rhsQ : ℚ := 15 * sTop + 10 * y1
      + (140 / 9 : ℚ) * n3Max * c.sn3Ub + (165 / 2 : ℚ) * n3Max * c.sn2Ub
      + (1395 / 8 : ℚ) * c.sn3Ub * n2Max + (795 / 16 : ℚ) * n2Max * c.sn2Ub
    have hm6_form : gaussE d (F ^ 6) - 15 ≤ min (4464660 : ℝ) (rhsQ : ℝ) := by
      refine le_min (by linarith only [h6_cap]) ?_
      have hcast : (rhsQ : ℝ)
          = 15 * (sTop : ℝ) + 10 * (y1 : ℝ)
            + (140 / 9 : ℝ) * ((n3Max : ℝ) * (c.sn3Ub : ℝ))
            + (165 / 2 : ℝ) * ((n3Max : ℝ) * (c.sn2Ub : ℝ))
            + (1395 / 8 : ℝ) * ((c.sn3Ub : ℝ) * (n2Max : ℝ))
            + (795 / 16 : ℝ) * ((n2Max : ℝ) * (c.sn2Ub : ℝ)) := by
        dsimp only [rhsQ]; push_cast; ring
      rw [hcast]
      linarith only [h6_cell, hs_le_top, hk3_sq, hp1, hp2, hp3, hp4]
    rcases hw11 with hw11_old | hw11_sym
    · have hw11R : min (4464660 : ℝ) (rhsQ : ℝ) ≤ (c.m6Ub : ℝ) := by
        have hq : ((min (4464660 : ℚ) rhsQ : ℚ) : ℝ) ≤ (c.m6Ub : ℝ) := by exact_mod_cast hw11_old
        have h44 : ((4464660 : ℚ) : ℝ) = 4464660 := by norm_num
        rwa [Rat.cast_min, h44] at hq
      exact hm6_form.trans hw11R
    · rcases hopt : c.symM6 with _ | ⟨sBt, sCt, sMh, sBh⟩
      · simp [checkSymM6Ok, hopt] at hw11_sym
      · simp only [checkSymM6Ok, hopt, Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hw11_sym
        rcases hw11_sym with ⟨hBt0, hBt2, hCt0, hCt2, hMh0, hMh2, hBh0, hBh2, hsym_le⟩
        have hM_nn : (0 : ℝ) ≤ (c.smHiUb : ℝ) := by exact_mod_cast hw3
        have hM_le : √(a1Param F / 32) ≤ (c.smHiUb : ℝ) := by
          have hq : ((x1 / 32 : ℚ) : ℝ) ≤ (c.smHiUb : ℝ) * (c.smHiUb : ℝ) := by exact_mod_cast hw4
          push_cast at hq; rw [← Real.sqrt_sq hM_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hx_b.2.2, hq])
        have hBt_nn : (0 : ℝ) ≤ (sBt : ℝ) := by exact_mod_cast hBt0
        have hBt_le : √(a2Param F / 216) ≤ (sBt : ℝ) := by
          have hq : ((y1 / 216 : ℚ) : ℝ) ≤ (sBt : ℝ) * (sBt : ℝ) := by exact_mod_cast hBt2
          push_cast at hq; rw [← Real.sqrt_sq hBt_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hy_b.2.2, hq])
        have hCt_nn : (0 : ℝ) ≤ (sCt : ℝ) := by exact_mod_cast hCt0
        have hCt_le : √(a3Param F / 320) ≤ (sCt : ℝ) := by
          have hq : ((z1 / 320 : ℚ) : ℝ) ≤ (sCt : ℝ) * (sCt : ℝ) := by exact_mod_cast hCt2
          push_cast at hq; rw [← Real.sqrt_sq hCt_nn]
          exact Real.sqrt_le_sqrt (by linarith only [hz_b.2.2, hq])
        have hB_le : √((a1Param F + 2 * a2Param F - a3Param F) / 144)
            ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) := by
          have hB_nn : (0 : ℝ) ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) := by push_cast; linarith only [hsn2_nn]
          have hq : (n2Max : ℝ) ≤ (c.sn2Ub : ℝ) * (c.sn2Ub : ℝ) := by exact_mod_cast hw10
          have hdiv : (a1Param F + 2 * a2Param F - a3Param F) / 144
              ≤ ((c.sn2Ub / 24 : ℚ) : ℝ) ^ 2 := by
            have hn2_eq : n2Param F = 4 * a1Param F + 8 * a2Param F - 4 * a3Param F := rfl
            push_cast; linarith only [hn2_le, hn2_eq, hq]
          rw [← Real.sqrt_sq hB_nn]; exact Real.sqrt_le_sqrt hdiv
        have hMh_nn : (0 : ℝ) ≤ (sMh : ℝ) := by exact_mod_cast hMh0
        have hMh_le : √(√(a1Param F / 32)) ≤ (sMh : ℝ) := by
          have hq : (c.smHiUb : ℝ) ≤ (sMh : ℝ) * (sMh : ℝ) := by exact_mod_cast hMh2
          rw [← Real.sqrt_sq hMh_nn]; exact Real.sqrt_le_sqrt (by linarith only [hM_le, hq])
        have hBh_nn : (0 : ℝ) ≤ (sBh : ℝ) := by exact_mod_cast hBh0
        have hBh_le : √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)) ≤ (sBh : ℝ) := by
          have hq : ((c.sn2Ub / 24 : ℚ) : ℝ) ≤ (sBh : ℝ) * (sBh : ℝ) := by exact_mod_cast hBh2
          rw [← Real.sqrt_sq hBh_nn]; exact Real.sqrt_le_sqrt (by linarith only [hB_le, hq])
        have h6_sym := hF.sixth_cumulant_le_sym hunit
        dsimp only at h6_sym
        have hsym_ub : gaussE d (F ^ 6) - 15
            ≤ (symM6Bound sTop y1 c.smHiUb sBt sCt sMh sBh : ℝ) := by
          have hmono :
              15 * sParam F + 10 * (gaussE d (F ^ 3)) ^ 2
                + 34560 * (√(a1Param F / 32)) ^ 2 * √(a2Param F / 216)
                + 69120 * √(a1Param F / 32) * (√(a2Param F / 216)) ^ 2
                + 259200 * √(a1Param F / 32) * √(a2Param F / 216) * √(a3Param F / 320)
                + 115200 * √(a1Param F / 32) * (√(a3Param F / 320)) ^ 2
                + 725760 * (√(a2Param F / 216)) ^ 2 * √(a3Param F / 320)
                + 1209600 * √(a2Param F / 216) * (√(a3Param F / 320)) ^ 2
                + 768000 * (√(a3Param F / 320)) ^ 3
                + 5760 * (√(a1Param F / 32)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 233280 * (√(a2Param F / 216) * √(√(a1Param F / 32))) ^ 2
                + 345600 * (√(a2Param F / 216) * √(√(a1Param F / 32)))
                    * (√(a3Param F / 320)
                        * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
                + 116640 * (√(a2Param F / 216)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 34560 * (√(a2Param F / 216)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
                    * (√(a3Param F / 320) * √(√(a1Param F / 32)))
                + 259200 * (√(a3Param F / 320)
                    * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
                + 46080 * (√(a3Param F / 320) * √(√(a1Param F / 32)))
                    * (√(a1Param F / 32) * √(√(a1Param F / 32)))
                + 230400 * (√(a3Param F / 320) * √(√(a1Param F / 32))) ^ 2
              ≤ (symM6Bound sTop y1 c.smHiUb sBt sCt sMh sBh : ℝ) := by
            unfold symM6Bound; push_cast; gcongr
          linarith only [h6_sym, hmono]
        exact hsym_ub.trans (by exact_mod_cast hsym_le)
  exact ⟨hx_b, hy_b, hz_b, ⟨hw15, hom_sq⟩, hm6_le⟩

private lemma checkBranchAff_sound {c : FourthSOSCell} {br : ℚ × ℚ × ℚ × ℚ}
    {eta : List Int} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InFourthBox (fourthCellBox c) F)
    (hbr : checkBranchAff (fourthBoxBVec (fourthCellBox c)) br eta = true) :
    aff3Eval br (a1Param F) (a2Param F) (a3Param F) < (fourthBoundRat : ℝ) := by
  dsimp only [checkBranchAff] at hbr
  rcases hfd : checkFarkasDualGe (fourthBoxBVec (fourthCellBox c)) eta br.2.1 br.2.2.1 br.2.2.2
    with ⟨okD, ubD⟩
  rw [hfd] at hbr
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hbr
  obtain ⟨rfl, hlt_rat⟩ := hbr
  have hle := checkFarkasDualGe_sound hF hunit hb hfd
  have hltR := (Rat.cast_lt (K := ℝ)).2 hlt_rat
  rw [Rat.cast_add] at hltR
  unfold aff3Eval
  linarith only [hle, hltR]

private lemma checkCellFarkasOK_boxes {c : FourthSOSCell} (h : checkCellFarkasOK c = true) :
    farkasOkBox c = true ∧ farkasOkWits c = true := by
  delta checkCellFarkasOK at h
  extract_lets at h
  simp (config := { zeta := false, zetaDelta := false }) only [Bool.and_eq_true] at h
  exact ⟨h.1.1.1, h.1.1.2⟩

private lemma gaussE_fourthBasePoly_lt {c : FourthSOSCell} (hsf : FourthCellShapeFacts c)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hb : InFourthBox (fourthCellBox c) F)
    (hfarkas : checkCellFarkasOK c = true) :
    gaussE d (fourthBasePoly c F) < (fourthBoundRat : ℝ) := by
  delta checkCellFarkasOK at hfarkas
  extract_lets bVec x0 y0 z0 x1 y1 z1 xm ym zm mLo mHi mMid m2Sec m15Sec m25Sec a3SqSec
    tr0Lo tr1Lo j14_0 j14_1 j34Aff j24Aff j12Wi j13Wi j23Wi j14Mid j24Mid j34Mid
    useWi12 useWi13 useWi23 j12_0 j12_1 j13_0 j13_1 j23Aff br0 br1 at hfarkas
  simp (config := { zeta := false, zetaDelta := false }) only [Bool.and_eq_true] at hfarkas
  obtain ⟨⟨⟨hokBox, hokWits⟩, hbr0⟩, hbr1⟩ := hfarkas
  obtain ⟨⟨hx0_nn, ha1_lo, ha1_hi⟩, ⟨_, ha2_lo, ha2_hi⟩, ⟨_, ha3_lo, ha3_hi⟩,
    _, hm6_le⟩ := extract_tightened_box_and_m6 hF hunit hb hokBox hokWits
  have hB0_lt := checkBranchAff_sound (F := F) hF hunit hb hbr0
  have hB1_lt := checkBranchAff_sound (F := F) hF hunit hb hbr1
  dsimp only [farkasOkWits] at hokWits
  simp only [Bool.and_eq_true, decide_eq_true_eq, intNonneg_iff, and_assoc] at hokWits
  rcases hokWits with ⟨hw1, hw2, hw3, hw4, hw5, hw6,
    _hw7, _hw8, _hw9, _hw10, _hw11, hw12, hw13, hw14, _hw15, _hw16⟩
  set S : ℝ := (fourthParamScale : ℝ)
  have hS_pos : 0 < S := by dsimp only [S]; unfold fourthParamScale; norm_num
  set SQ : ℚ := (fourthParamScale : ℚ)
  set kap3Tan : ℚ × ℚ := (c.qK3 / 2, 1 / (2 * c.qK3))
  set a1 := a1Param F; set a2 := a2Param F; set a3 := a3Param F
  set pMr6 := (c.mr6 : ℚ) / SQ
  set pK3 := ((c.k3P + c.k3M : Int) : ℚ) / SQ
  set pLjP := (c.lj13P : ℚ) / SQ; set pLjM := (c.lj13M : ℚ) / SQ
  have hmr6_nn : (0 : ℝ) ≤ (pMr6 : ℝ) := by
    dsimp only [pMr6, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hmr6_nn) hS_pos.le
  have hm6_term : ((c.mr6 : ℝ) / S) * (gaussE d (F ^ 6) - 15) ≤ (pMr6 : ℝ) * (c.m6Ub : ℝ) := by
    have heq : (c.mr6 : ℝ) / S = (pMr6 : ℝ) := by dsimp only [pMr6, SQ, S]; push_cast; rfl
    rw [heq]; exact mul_le_mul_of_nonneg_left hm6_le hmr6_nn
  have hk3_term : (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
      ≤ (pK3 : ℝ) * ((kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2) := by
    have hkP : (0 : ℝ) ≤ (c.k3P : ℝ) := by exact_mod_cast hsf.hk3P_nn
    have hkM : (0 : ℝ) ≤ (c.k3M : ℝ) := by exact_mod_cast hsf.hk3M_nn
    have hpK3_eq : (pK3 : ℝ) = ((c.k3P + c.k3M : Int) : ℝ) / S := by
      dsimp only [pK3, SQ, S]; push_cast; rfl
    have hpK3_nn : (0 : ℝ) ≤ (pK3 : ℝ) := by rw [hpK3_eq]; push_cast; positivity
    have habs1 : (((c.k3P - c.k3M : Int) : ℝ) / S) * gaussE d (F ^ 3)
        ≤ (pK3 : ℝ) * |gaussE d (F ^ 3)| := by
      rw [hpK3_eq, div_mul_eq_mul_div, div_mul_eq_mul_div]
      have h1 : -|gaussE d (F ^ 3)| ≤ gaussE d (F ^ 3) := neg_abs_le _
      have h2 : gaussE d (F ^ 3) ≤ |gaussE d (F ^ 3)| := le_abs_self _
      have hnum : ((c.k3P - c.k3M : Int) : ℝ) * gaussE d (F ^ 3)
          ≤ ((c.k3P + c.k3M : Int) : ℝ) * |gaussE d (F ^ 3)| := by
        push_cast
        have d1 := mul_nonneg hkP (sub_nonneg.2 h2)
        have d2 := mul_nonneg hkM
          (by linarith only [h1] : 0 ≤ |gaussE d (F ^ 3)| + gaussE d (F ^ 3))
        linarith only [d1, d2]
      exact div_le_div_of_nonneg_right hnum hS_pos.le
    have hqK3R : (0 : ℝ) < (c.qK3 : ℝ) := by exact_mod_cast hw6
    have hk3_sq : (gaussE d (F ^ 3)) ^ 2 ≤ a2 := by
      have h := hF.third_moment_sq_le_a2; rwa [hunit, mul_one] at h
    have htan := abs_le_tangent_of_sq_le hqK3R hk3_sq
    have htan_eq : (c.qK3 : ℝ) / 2 + a2 / (2 * (c.qK3 : ℝ))
        = (kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2 := by
      dsimp only [kap3Tan]; push_cast; ring
    rw [htan_eq] at htan
    exact habs1.trans (mul_le_mul_of_nonneg_left htan hpK3_nn)
  set J1 := J2 (gaussE d) F; set J2p := J4c (gaussE d) F; set J3 := J6 (gaussE d) F
  have hq_nn : ∀ i < 6, (0 : ℝ) ≤ (c.qj4.getD i 0 : ℝ) / S := fun i hi ↦
    div_nonneg (by exact_mod_cast hsf.hqj4_nn i hi) hS_pos.le
  have hrho12 : (0 : ℝ) < (c.rho12 : ℝ) := by exact_mod_cast hw12
  have hrho13 : (0 : ℝ) < (c.rho13 : ℝ) := by exact_mod_cast hw13
  have hrho23 : (0 : ℝ) < (c.rho23 : ℝ) := by exact_mod_cast hw14
  set m : ℝ := a1 / 32
  have hm_nn : 0 ≤ m := div_nonneg (a_polytope_bounds hF hunit).1 (by norm_num)
  set tr : ℝ := trM3Param F
  have htr_lo : m ^ 2 ≤ tr := hF.m_sq_le_trM3Param hunit
  have htr_hi : tr ≤ m * √m := hF.trM3Param_le_m_three_halves
  set θ : ℝ := if m ^ 2 < m * √m then (tr - m ^ 2) / (m * √m - m ^ 2) else 0
  have hθ_bounds : 0 ≤ θ ∧ θ ≤ 1 ∧ (1 - θ) * m ^ 2 + θ * (m * √m) = tr := by
    dsimp only [θ]
    split_ifs with hlt
    · set d_tr : ℝ := m * √m - m ^ 2
      have hpos : 0 < d_tr := sub_pos.2 hlt
      refine ⟨div_nonneg (sub_nonneg.2 htr_lo) hpos.le,
        (div_le_one hpos).2 (by dsimp only [d_tr]; linarith only [htr_hi]), ?_⟩
      field_simp [hpos.ne']; dsimp only [d_tr]; ring
    · have heq : tr = m ^ 2 := le_antisymm (htr_hi.trans (not_lt.1 hlt)) htr_lo
      exact ⟨le_rfl, by norm_num, by rw [heq]; ring⟩
  obtain ⟨hθ0, hθ1, htr_comb⟩ := hθ_bounds
  have h1mθ : 0 ≤ 1 - θ := sub_nonneg.2 hθ1
  have hm2_sec := m_sq_le_secant1D ha1_lo ha1_hi
  have hm15_sec := m_pow15_le_secant1D hx0_nn ha1_lo ha1_hi hw1 hw3 hw2 hw4
  have hm25_sec := m_pow25_le_secant1D hx0_nn ha1_lo ha1_hi hw1 hw3 hw2 hw4
  have hj14_bound : gaussE d (J1 ^ 4)
      ≤ (1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3 := by
    have hj14 := hF.J2_pow4_le_trM3
    change gaussE d (J1 ^ 4) ≤ 12 * m ^ 2 + 48 * √m * tr at hj14
    have hcomb : 12 * m ^ 2 + 48 * √m * tr
        = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := by
      rw [← htr_comb]
      have hmsq : √m * √m = m := Real.mul_self_sqrt hm_nn
      calc 12 * m ^ 2 + 48 * √m * ((1 - θ) * m ^ 2 + θ * (m * √m))
          = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m))
            + θ * (12 * m ^ 2 + 48 * m * (√m * √m)) := by ring
        _ = (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := by
            rw [hmsq]; ring
    have hb0 : 12 * m ^ 2 + 48 * (m ^ 2 * √m) ≤ aff3Eval j14_0 a1 a2 a3 := by
      have heq0 : aff3Eval j14_0 a1 a2 a3
          = 12 * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
            + 48 * ((m25Sec.1 : ℝ) + (m25Sec.2 : ℝ) * a1) := by
        dsimp only [j14_0, aff3Eval]; push_cast; ring
      rw [heq0]; dsimp only [m2Sec, m25Sec, mLo, mHi, m, a1] at hm2_sec hm25_sec ⊢
      linarith only [hm2_sec, hm25_sec]
    have hb1 : 60 * m ^ 2 ≤ aff3Eval j14_1 a1 a2 a3 := by
      have heq1 : aff3Eval j14_1 a1 a2 a3 = 60 * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1) := by
        dsimp only [j14_1, aff3Eval]; push_cast; ring
      rw [heq1]; dsimp only [m2Sec, mLo, mHi, m, a1] at hm2_sec ⊢
      linarith only [hm2_sec]
    calc gaussE d (J1 ^ 4)
        ≤ (1 - θ) * (12 * m ^ 2 + 48 * (m ^ 2 * √m)) + θ * (60 * m ^ 2) := hj14.trans_eq hcomb
      _ ≤ (1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3 :=
          add_le_add (mul_le_mul_of_nonneg_left hb0 h1mθ) (mul_le_mul_of_nonneg_left hb1 hθ0)
  have hj24_le : gaussE d (J2p ^ 4) ≤ aff3Eval j24Aff a1 a2 a3 := by
    dsimp only [j24Aff]; split_ifs
    · exact j24AffWiener_sound hF hunit ha1_lo ha1_hi ha2_lo ha2_hi ha3_lo ha3_hi
    · exact j24ClassicAff_sound hF ha2_lo ha2_hi
  have hj34_le : gaussE d (J3 ^ 4) ≤ aff3Eval j34Aff a1 a2 a3 := by
    have h1 := hF.J6_pow4_le
    have h2 := sq_le_secant1D ha3_lo ha3_hi
    dsimp only [J3, j34Aff, a3SqSec, aff3Eval, a3]; push_cast; linarith only [h1, h2]
  have ha1_lin : a1 = ((1 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have ha2_lin : a2 = ((0 : ℚ) : ℝ) * a1 + ((1 : ℚ) : ℝ) * a2 + ((0 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have ha3_lin : a3 = ((0 : ℚ) : ℝ) * a1 + ((0 : ℚ) : ℝ) * a2 + ((1 : ℚ) : ℝ) * a3 := by
    push_cast; ring
  have hj12_wi_le : gaussE d (J1 ^ 2 * J2p ^ 2) ≤ aff3Eval j12Wi a1 a2 a3 := by
    have h1 := hF.gE_J2_sq_J4c_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (1, 0, 0)) (vLin := (0, 1, 0))
      (x := a1) (y := a2) (z := a3)
      (ha1_lin ▸ ha1_lo) (ha1_lin ▸ ha1_hi) (ha2_lin ▸ ha2_lo) (ha2_lin ▸ ha2_hi)
    dsimp only at h2; rw [← ha1_lin, ← ha2_lin] at h2
    dsimp only [j12Wi, J1, J2p, a1, a2]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj13_wi_le : gaussE d (J1 ^ 2 * J3 ^ 2) ≤ aff3Eval j13Wi a1 a2 a3 := by
    have h1 := hF.gE_J2_sq_J6_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (1, 0, 0)) (vLin := (0, 0, 1))
      (x := a1) (y := a2) (z := a3)
      (ha1_lin ▸ ha1_lo) (ha1_lin ▸ ha1_hi) (ha3_lin ▸ ha3_lo) (ha3_lin ▸ ha3_hi)
    dsimp only at h2; rw [← ha1_lin, ← ha3_lin] at h2
    dsimp only [j13Wi, J1, J3, a1, a3]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj23_wi_le : gaussE d (J2p ^ 2 * J3 ^ 2) ≤ aff3Eval j23Wi a1 a2 a3 := by
    have h1 := hF.gE_J4c_sq_J6_sq_le
    have h2 := mul_le_mcAffineLin (uLin := (0, 1, 0)) (vLin := (0, 0, 1))
      (x := a1) (y := a2) (z := a3)
      (ha2_lin ▸ ha2_lo) (ha2_lin ▸ ha2_hi) (ha3_lin ▸ ha3_lo) (ha3_lin ▸ ha3_hi)
    dsimp only at h2; rw [← ha2_lin, ← ha3_lin] at h2
    dsimp only [j23Wi, J2p, J3, a2, a3]
    rw [aff3Eval_scale]; push_cast; linarith only [h1, h2]
  have hj12_bound : gaussE d (J1 ^ 2 * J2p ^ 2)
      ≤ (1 - θ) * aff3Eval j12_0 a1 a2 a3 + θ * aff3Eval j12_1 a1 a2 a3 := by
    dsimp only [j12_0, j12_1]; split_ifs
    · linarith only [hj12_wi_le]
    · have ham := gE_sq_mul_sq_amgm J1 J2p hrho12
      rw [aff3Eval_amgm, aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj14_bound hrho12.le)
        (mul_le_mul_of_nonneg_left hj24_le (div_nonneg zero_le_one hrho12.le))
      linarith only [ham, hcomb]
  have hj13_bound : gaussE d (J1 ^ 2 * J3 ^ 2)
      ≤ (1 - θ) * aff3Eval j13_0 a1 a2 a3 + θ * aff3Eval j13_1 a1 a2 a3 := by
    dsimp only [j13_0, j13_1]; split_ifs
    · linarith only [hj13_wi_le]
    · have ham := gE_sq_mul_sq_amgm J1 J3 hrho13
      rw [aff3Eval_amgm, aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj14_bound hrho13.le)
        (mul_le_mul_of_nonneg_left hj34_le (div_nonneg zero_le_one hrho13.le))
      linarith only [ham, hcomb]
  have hj23_bound : gaussE d (J2p ^ 2 * J3 ^ 2) ≤ aff3Eval j23Aff a1 a2 a3 := by
    dsimp only [j23Aff]; split_ifs
    · exact hj23_wi_le
    · have ham := gE_sq_mul_sq_amgm J2p J3 hrho23
      rw [aff3Eval_amgm]
      have hcomb := add_le_add (mul_le_mul_of_nonneg_left hj24_le hrho23.le)
        (mul_le_mul_of_nonneg_left hj34_le (div_nonneg zero_le_one hrho23.le))
      linarith only [ham, hcomb]
  have hpLjP_nn : 0 ≤ (pLjP : ℝ) := by
    dsimp only [pLjP, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hljP_nn) hS_pos.le
  have hpLjM_nn : 0 ≤ (pLjM : ℝ) := by
    dsimp only [pLjM, SQ]; push_cast
    exact div_nonneg (by exact_mod_cast hsf.hljM_nn) hS_pos.le
  have htr0_tan : (tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1 ≤ m ^ 2 := by
    have heq : (tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1 = 2 * (mMid : ℝ) * m - (mMid : ℝ) ^ 2 := by
      dsimp only [tr0Lo, m]; push_cast; ring
    rw [heq]; exact sq_tangent_ge (mMid : ℝ) m
  have htr1_tan : (tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1 ≤ m * √m := by
    have hqm_nn : (0 : ℝ) ≤ (c.qm : ℝ) := by exact_mod_cast hw5
    have heq : (tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1
        = (3 / 2 : ℝ) * (c.qm : ℝ) * m - (1 / 2 : ℝ) * (c.qm : ℝ) ^ 3 := by
      dsimp only [tr1Lo, m]; push_cast; ring
    rw [heq]; exact pow15_tangent_ge hm_nn hqm_nn
  have hlj_bound : (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * tr)
      ≤ (1 - θ) * (8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1))
        + θ * (8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1)) := by
    have hrew : (((c.lj13P - c.lj13M : Int) : ℝ) / S) * (8 * tr)
        = (1 - θ) * (8 * (pLjP : ℝ) * m ^ 2 - 8 * (pLjM : ℝ) * m ^ 2)
          + θ * (8 * (pLjP : ℝ) * (m * √m) - 8 * (pLjM : ℝ) * (m * √m)) := by
      rw [← htr_comb]; dsimp only [pLjP, pLjM, SQ, S]; push_cast; ring
    rw [hrew]
    have u0 : 8 * (pLjP : ℝ) * m ^ 2 - 8 * (pLjM : ℝ) * m ^ 2
        ≤ 8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1) :=
      sub_le_sub
        (mul_le_mul_of_nonneg_left hm2_sec (mul_nonneg (by norm_num) hpLjP_nn))
        (mul_le_mul_of_nonneg_left htr0_tan (mul_nonneg (by norm_num) hpLjM_nn))
    have u1 : 8 * (pLjP : ℝ) * (m * √m) - 8 * (pLjM : ℝ) * (m * √m)
        ≤ 8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
          - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1) :=
      sub_le_sub
        (mul_le_mul_of_nonneg_left hm15_sec (mul_nonneg (by norm_num) hpLjP_nn))
        (mul_le_mul_of_nonneg_left htr1_tan (mul_nonneg (by norm_num) hpLjM_nn))
    exact add_le_add (mul_le_mul_of_nonneg_left u0 h1mθ) (mul_le_mul_of_nonneg_left u1 hθ0)
  have htot_le : gaussE d (fourthBasePoly c F)
      ≤ (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3 := by
    have hbase := gaussE_fourthBasePoly_eq c hF hunit
    dsimp only at hbase
    rw [hbase, sParam_eq hF hunit]
    change (c.c0 : ℝ) / S
      + ((c.k3P - c.k3M : Int) : ℝ) / S * gaussE d (F ^ 3)
      - (c.c4 : ℝ) / S * ((9 / 4 : ℝ) * a1 + (3 / 2 : ℝ) * a2 + (3 / 4 : ℝ) * a3)
      + (c.mr6 : ℝ) / S * (gaussE d (F ^ 6) - 15)
      + (c.ru2 : ℝ) / S * ((1 / 2 : ℝ) * a1 + (1 / 6 : ℝ) * a2)
      + (c.ru3 : ℝ) / S * ((1 / 4 : ℝ) * a1)
      + (c.mj.getD 0 0 : ℝ) / S * ((1 / 16 : ℝ) * a1)
      + (c.mj.getD 2 0 : ℝ) / S * ((1 / 36 : ℝ) * a2)
      + (c.mj.getD 5 0 : ℝ) / S * ((1 / 16 : ℝ) * a3)
      + (c.qj4.getD 0 0 : ℝ) / S * gaussE d (J1 ^ 4)
      + (c.qj4.getD 1 0 : ℝ) / S * gaussE d (J2p ^ 4)
      + (c.qj4.getD 2 0 : ℝ) / S * gaussE d (J3 ^ 4)
      + (c.qj4.getD 3 0 : ℝ) / S * gaussE d (J1 ^ 2 * J2p ^ 2)
      + (c.qj4.getD 4 0 : ℝ) / S * gaussE d (J1 ^ 2 * J3 ^ 2)
      + (c.qj4.getD 5 0 : ℝ) / S * gaussE d (J2p ^ 2 * J3 ^ 2)
      + ((c.lj13P - c.lj13M : Int) : ℝ) / S * (8 * tr)
      + (c.mw.getD 0 0 : ℝ) / S * ((1 / 8 : ℝ) * a1)
      + (c.mw.getD 2 0 : ℝ) / S * ((1 / 9 : ℝ) * a2)
      + (c.mw.getD 5 0 : ℝ) / S * ((3 / 8 : ℝ) * a3)
      ≤ (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3
    have hq0 := mul_le_mul_of_nonneg_left hj14_bound (hq_nn 0 (by decide))
    have hq1 := mul_le_mul_of_nonneg_left hj24_le (hq_nn 1 (by decide))
    have hq2 := mul_le_mul_of_nonneg_left hj34_le (hq_nn 2 (by decide))
    have hq3 := mul_le_mul_of_nonneg_left hj12_bound (hq_nn 3 (by decide))
    have hq4 := mul_le_mul_of_nonneg_left hj13_bound (hq_nn 4 (by decide))
    have hq5 := mul_le_mul_of_nonneg_left hj23_bound (hq_nn 5 (by decide))
    have hbr_eval : ∀ (trLo trHi : ℚ × ℚ) (j14 j24 j34 j12 j13 j23 : ℚ × ℚ × ℚ × ℚ),
        aff3Eval (branchCoeffs c trLo trHi j14 j24 j34 j12 j13 j23) a1 a2 a3
          = (c.c0 : ℝ) / S
            + (pK3 : ℝ) * ((kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2)
            - ((c.c4 : ℝ) / S) * ((9 / 4 : ℝ) * a1 + (3 / 2 : ℝ) * a2 + (3 / 4 : ℝ) * a3)
            + (pMr6 : ℝ) * (c.m6Ub : ℝ)
            + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1 + (1 / 6 : ℝ) * a2)
            + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1)
            + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1)
            + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2)
            + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3)
            + ((c.qj4.getD 0 0 : ℝ) / S) * aff3Eval j14 a1 a2 a3
            + ((c.qj4.getD 1 0 : ℝ) / S) * aff3Eval j24 a1 a2 a3
            + ((c.qj4.getD 2 0 : ℝ) / S) * aff3Eval j34 a1 a2 a3
            + ((c.qj4.getD 3 0 : ℝ) / S) * aff3Eval j12 a1 a2 a3
            + ((c.qj4.getD 4 0 : ℝ) / S) * aff3Eval j13 a1 a2 a3
            + ((c.qj4.getD 5 0 : ℝ) / S) * aff3Eval j23 a1 a2 a3
            + (8 * (pLjP : ℝ) * ((trHi.1 : ℝ) + (trHi.2 : ℝ) * a1)
                - 8 * (pLjM : ℝ) * ((trLo.1 : ℝ) + (trLo.2 : ℝ) * a1))
            + ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1)
            + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2)
            + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3) := by
      intro trLo trHi j14 j24 j34 j12 j13 j23
      unfold branchCoeffs aff3Eval aff3Add aff3Scale
      dsimp only [pMr6, pK3, pLjP, pLjM, kap3Tan, SQ, S]
      push_cast; ring
    have hlin_eq :
        ((c.c0 : ℝ) / S)
          + (pK3 : ℝ) * ((kap3Tan.1 : ℝ) + (kap3Tan.2 : ℝ) * a2)
          - ((c.c4 : ℝ) / S) * ((9 / 4 : ℝ) * a1 + (3 / 2 : ℝ) * a2 + (3 / 4 : ℝ) * a3)
          + (pMr6 : ℝ) * (c.m6Ub : ℝ)
          + ((c.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1 + (1 / 6 : ℝ) * a2)
          + ((c.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1)
          + ((c.mj.getD 0 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1)
          + ((c.mj.getD 2 0 : ℝ) / S) * ((1 / 36 : ℝ) * a2)
          + ((c.mj.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a3)
          + ((c.qj4.getD 0 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j14_0 a1 a2 a3 + θ * aff3Eval j14_1 a1 a2 a3)
          + ((c.qj4.getD 1 0 : ℝ) / S) * aff3Eval j24Aff a1 a2 a3
          + ((c.qj4.getD 2 0 : ℝ) / S) * aff3Eval j34Aff a1 a2 a3
          + ((c.qj4.getD 3 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j12_0 a1 a2 a3 + θ * aff3Eval j12_1 a1 a2 a3)
          + ((c.qj4.getD 4 0 : ℝ) / S)
              * ((1 - θ) * aff3Eval j13_0 a1 a2 a3 + θ * aff3Eval j13_1 a1 a2 a3)
          + ((c.qj4.getD 5 0 : ℝ) / S) * aff3Eval j23Aff a1 a2 a3
          + ((1 - θ) * (8 * (pLjP : ℝ) * ((m2Sec.1 : ℝ) + (m2Sec.2 : ℝ) * a1)
                - 8 * (pLjM : ℝ) * ((tr0Lo.1 : ℝ) + (tr0Lo.2 : ℝ) * a1))
              + θ * (8 * (pLjP : ℝ) * ((m15Sec.1 : ℝ) + (m15Sec.2 : ℝ) * a1)
                - 8 * (pLjM : ℝ) * ((tr1Lo.1 : ℝ) + (tr1Lo.2 : ℝ) * a1)))
          + ((c.mw.getD 0 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1)
          + ((c.mw.getD 2 0 : ℝ) / S) * ((1 / 9 : ℝ) * a2)
          + ((c.mw.getD 5 0 : ℝ) / S) * ((3 / 8 : ℝ) * a3)
        = (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3 := by
      dsimp (config := { zetaDelta := false }) only [br0, br1]
      rw [hbr_eval, hbr_eval]
      clear_value j14_0 j14_1 j24Aff j34Aff j12_0 j12_1 j13_0 j13_1 j23Aff
        tr0Lo tr1Lo m2Sec m15Sec pMr6 pK3 pLjP pLjM kap3Tan S a1 a2 a3 θ
      ring
    clear_value br0 br1 j14_0 j14_1 j24Aff j34Aff j12_0 j12_1 j13_0 j13_1 j23Aff
      tr0Lo tr1Lo m2Sec m15Sec pMr6 pK3 pLjP pLjM kap3Tan S a1 a2 a3 θ
    linarith only [hk3_term, hm6_term, hq0, hq1, hq2, hq3, hq4, hq5, hlj_bound, hlin_eq]
  have hcvx_lt : (1 - θ) * aff3Eval br0 a1 a2 a3 + θ * aff3Eval br1 a1 a2 a3
      < (fourthBoundRat : ℝ) := by
    clear_value br0 br1 a1 a2 a3 θ
    by_cases h0 : θ = 0
    · rw [h0]; linarith only [hB0_lt]
    · have hpos : 0 < θ := lt_of_le_of_ne hθ0 (Ne.symm h0)
      have h1 : (1 - θ) * aff3Eval br0 a1 a2 a3 ≤ (1 - θ) * (fourthBoundRat : ℝ) :=
        mul_le_mul_of_nonneg_left hB0_lt.le h1mθ
      have h2 : θ * aff3Eval br1 a1 a2 a3 < θ * (fourthBoundRat : ℝ) :=
        mul_lt_mul_of_pos_left hB1_lt hpos
      linarith only [h1, h2]
  exact htot_le.trans_lt hcvx_lt

/-! #### Exported `FourthBoxCertified`, `fourthSOSCell_sound`, and tree / slab certification -/

/-- Semantic certification predicate for a 4D `(s, a₁, a₂, a₃)` box `b`:
every unit-variance `Chaos4 F` whose `(s, a₁, a₂, a₃)` lies in `b` satisfies
`∫ |F| ∂γ_d < fourthBoundQ`, hence also the sharp Gaussian bound. -/
def FourthBoxCertified (b : FourthBox) : Prop :=
  ∀ {d : ℕ} {F : MvPolynomial (Fin d) ℝ},
    Chaos4 F → gaussE d (F ^ 2) = 1 →
    (b.sLo : ℝ) ≤ sParam F → sParam F ≤ (b.sHi : ℝ) →
    (b.a1Lo : ℝ) ≤ a1Param F → a1Param F ≤ (b.a1Hi : ℝ) →
    (b.a2Lo : ℝ) ≤ a2Param F → a2Param F ≤ (b.a2Hi : ℝ) →
    (b.a3Lo : ℝ) ≤ a3Param F → a3Param F ≤ (b.a3Hi : ℝ) →
    ∫ x, |eval x F| ∂(stdGaussian d) < (fourthBoundQ : ℝ)

/-- **Master analytic soundness theorem for a single Zero-Gram `FourthSOSCell`**. -/
theorem fourthSOSCell_sound {c : FourthSOSCell} (hok : checkFourthSOSCell c = true) :
    FourthBoxCertified (fourthCellBox c) := by
  intro d F hF hunit hsLo hsHi ha1Lo ha1Hi ha2Lo ha2Hi ha3Lo ha3Hi
  have hb : InFourthBox (fourthCellBox c) F :=
    ⟨hsLo, hsHi, ha1Lo, ha1Hi, ha2Lo, ha2Hi, ha3Lo, ha3Hi⟩
  unfold checkFourthSOSCell checkFourthNonSegsOK at hok
  dsimp only at hok
  simp only [Bool.and_eq_true, and_assoc] at hok
  rcases hok with ⟨hBareiss, hshape, htailL, htailR, hfarkas, hsegs⟩
  have hsf := extract_shape_facts c hshape
  obtain ⟨hokBox, hokWits⟩ := checkCellFarkasOK_boxes hfarkas
  obtain ⟨_, _, _, ⟨hom_nn, hom_sq⟩, _⟩ :=
    extract_tightened_box_and_m6 hF hunit hb hokBox hokWits
  have hpt : ∀ ω : Fin d → ℝ,
      |eval ω F| ≤ eval ω (fourthBasePoly c F) + fourthTotalBrackets c F ω :=
    pointwise_majorant_le hsf hF hunit hBareiss hom_nn hom_sq hsegs htailL htailR
  obtain ⟨hi_br, hz_br⟩ := fourthBrackets_int_zero hsf hF
  have hint_abs : Integrable (fun ω ↦ |eval ω F|) (stdGaussian d) := (integrable_eval F).norm
  have hint_base : Integrable (fun ω ↦ eval ω (fourthBasePoly c F)) (stdGaussian d) :=
    integrable_eval (fourthBasePoly c F)
  have hint_le : ∫ ω, |eval ω F| ∂(stdGaussian d) ≤ gaussE d (fourthBasePoly c F) := by
    have hm := integral_mono hint_abs (hint_base.add hi_br) hpt
    dsimp only [Pi.add_apply] at hm
    rw [integral_add hint_base hi_br, hz_br, add_zero, ← gaussE_apply] at hm
    exact hm
  have hbase_lt := gaussE_fourthBasePoly_lt hsf hF hunit hb hfarkas
  have hbound_eq : (fourthBoundRat : ℝ) = (fourthBoundQ : ℝ) := rfl
  rw [hbound_eq] at hbase_lt
  exact hint_le.trans_lt hbase_lt

/-- **Soundness of recursive BSP tree coverage (`checkFourthSOSTreeBox`)**. -/
theorem fourthSOSTree_sound {tree : FourthSOSTree}
    {sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi : ℚ}
    (hcov : checkFourthSOSTreeBox tree sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi = true)
    (hleaves : tree.AllBoxes FourthBoxCertified) :
    FourthBoxCertified ⟨sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi⟩ := by
  induction tree generalizing sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi with
  | leaf b =>
    intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
    dsimp only [checkFourthSOSTreeBox, checkFourthBoxCovers] at hcov
    simp only [Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hcov
    rcases hcov with ⟨c1, c2, c3, c4, c5, c6, c7, c8⟩
    exact hleaves hF hunit
      ((Rat.cast_le.2 c1).trans hsL) (hsH.trans (Rat.cast_le.2 c2))
      ((Rat.cast_le.2 c3).trans hxL) (hxH.trans (Rat.cast_le.2 c4))
      ((Rat.cast_le.2 c5).trans hyL) (hyH.trans (Rat.cast_le.2 c6))
      ((Rat.cast_le.2 c7).trans hzL) (hzH.trans (Rat.cast_le.2 c8))
  | empty b yInfeas =>
    intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
    dsimp only [checkFourthSOSTreeBox, checkFourthBoxCovers] at hcov
    simp only [Bool.and_eq_true, decide_eq_true_eq, and_assoc] at hcov
    rcases hcov with ⟨c1, c2, c3, c4, c5, c6, c7, c8, hempty⟩
    have hb : InFourthBox b F :=
      ⟨(Rat.cast_le.2 c1).trans hsL, hsH.trans (Rat.cast_le.2 c2),
       (Rat.cast_le.2 c3).trans hxL, hxH.trans (Rat.cast_le.2 c4),
       (Rat.cast_le.2 c5).trans hyL, hyH.trans (Rat.cast_le.2 c6),
       (Rat.cast_le.2 c7).trans hzL, hzH.trans (Rat.cast_le.2 c8)⟩
    exact False.elim (checkFourthBoxEmpty_sound hempty hF hunit hb)
  | split ax mid l r ihl ihr =>
    obtain ⟨hl_all, hr_all⟩ := hleaves
    cases ax
    · dsimp only [checkFourthSOSTreeBox] at hcov
      rw [Bool.and_eq_true] at hcov
      intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
      rcases le_total (sParam F) (mid : ℝ) with hle | hge
      · exact ihl hcov.1 hl_all hF hunit hsL hle hxL hxH hyL hyH hzL hzH
      · exact ihr hcov.2 hr_all hF hunit hge hsH hxL hxH hyL hyH hzL hzH
    · dsimp only [checkFourthSOSTreeBox] at hcov
      rw [Bool.and_eq_true] at hcov
      intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
      rcases le_total (a1Param F) (mid : ℝ) with hle | hge
      · exact ihl hcov.1 hl_all hF hunit hsL hsH hxL hle hyL hyH hzL hzH
      · exact ihr hcov.2 hr_all hF hunit hsL hsH hge hxH hyL hyH hzL hzH
    · dsimp only [checkFourthSOSTreeBox] at hcov
      rw [Bool.and_eq_true] at hcov
      intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
      rcases le_total (a2Param F) (mid : ℝ) with hle | hge
      · exact ihl hcov.1 hl_all hF hunit hsL hsH hxL hxH hyL hle hzL hzH
      · exact ihr hcov.2 hr_all hF hunit hsL hsH hxL hxH hge hyH hzL hzH
    · dsimp only [checkFourthSOSTreeBox] at hcov
      rw [Bool.and_eq_true] at hcov
      intro d F hF hunit hsL hsH hxL hxH hyL hyH hzL hzH
      rcases le_total (a3Param F) (mid : ℝ) with hle | hge
      · exact ihl hcov.1 hl_all hF hunit hsL hsH hxL hxH hyL hyH hzL hle
      · exact ihr hcov.2 hr_all hF hunit hsL hsH hxL hxH hyL hyH hge hzH

/-- Retain the strict rational bound throughout the covered slab. -/
theorem fourthSOSSlab_lt_bound {tree : FourthSOSTree} {sLo sHi : ℚ}
    (hcov : checkFourthSOSTreeBox tree sLo sHi 0 32 0 216 0 320 = true)
    (hleaves : tree.AllBoxes FourthBoxCertified)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sLo : ℝ) ≤ sParam F) (hsHi : sParam F ≤ (sHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (fourthBoundQ : ℝ) := by
  obtain ⟨ha1_0, ha1_32, ha2_0, ha2_216, ha3_0, ha3_10⟩ := a_polytope_bounds hF hunit
  exact fourthSOSTree_sound hcov hleaves hF hunit hsLo hsHi
    (by push_cast; exact ha1_0) (by push_cast; exact ha1_32)
    (by push_cast; exact ha2_0) (by push_cast; exact ha2_216)
    (by push_cast; exact ha3_0) (by push_cast; linarith)

/-- **Slab certification theorem (`sParam F ∈ [sLo, sHi]`)**: combines `fourthSOSTree_sound` on
`[sLo, sHi] × [0, 32] × [0, 216] × [0, 320]` with the universal `Chaos4` polytope bounds. -/
theorem fourthSOSSlab_sound {tree : FourthSOSTree} {sLo sHi : ℚ}
    (hcov : checkFourthSOSTreeBox tree sLo sHi 0 32 0 216 0 320 = true)
    (hleaves : tree.AllBoxes FourthBoxCertified)
    {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sLo : ℝ) ≤ sParam F) (hsHi : sParam F ≤ (sHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  (fourthSOSSlab_lt_bound hcov hleaves hF hunit hsLo hsHi).trans fourthBound_lt_sqrt_two_div_pi

end

end Chaos.Fourth
