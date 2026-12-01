import Grothe.Chaos.Fourth.NearGaussCheck
import Grothe.Chaos.Fourth.Stein
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Gaussian.GaussianIntegral

/-!
# One-dimensional Gaussian-mixture calculus and 3-tier dyadic quadrature for near-Gaussian `V₄`

This module develops all pure `1`D real-analytic identities and certified rational quadrature
bounds underlying the near-Gaussian two-step Mehler–Stein resolvent on `V₄(ℝᵈ)` (`θ = z⁸`,
zero `MvPolynomial` overhead beyond `PolyBoundC1`):

1. **Certified scalar & tangent bounds** (`cGauss_gt`, `cGauss_lt`, `nearGaussK8z7_pos`,
   `nearGaussK8z7_sign_mono`, `one_sub_exp_neg_le_tan`, `checkTierCell4_sound`,
   `tail_integral_inv_sqrt_z8_le`): soundness of `checkKPos4`, `checkNearGauss4TanTable`, and
   `checkNearGauss4Scalars`.
2. **Normal Stein potential for `|x| - √(2/π)`** (`hasDerivAt_steinPhi`, `tendsto_steinPhi'Eps4`):
   proves that the compact-`z` Gaussian scale mixture `steinPhi'Eps4 ε x` (`θ = z⁸`) converges
   pointwise to `steinPhi' x` with uniform bound `|steinPhi'Eps4 ε x| ≤ cGauss`.
3. **Mehler PDE & `d = 4` multiplier ODEs** (`hasDerivAt_multM4_psi`, `hasDerivAt_multQ4_chi`,
   `abs_bdryStep1_4_le`, `abs_bdryStep2_4_le`): exact `1`D Ornstein–Uhlenbeck differential
   identities in `z ∈ (0, 1)` (`θ = z⁸`) plus `O(√ε)` boundary bounds at `z = ε` and `z = 1 - ε`.
4. **Lagrange-adjoint singularity cancellation & 3-tier dyadic envelopes**
   (`hasDerivAt_lagrangeComb4`, `kernelJ4_envelope`): unifies both `z`-integrations by parts into
   a single verified `HasDerivAt` identity on `[ε, 1 - ε]` and proves the centered envelope
   `|kernelJ4 k l ε x - cCenter4 k l ε| ≤ (A + D_kl max(7/4, x² - 7/4)) / 10⁷ + 100000 √ε (1 + x²)`
   across all 21 `(k, ℓ)` pairs (`k ∈ {2, 4, 6}`, `ℓ ∈ {0, 2, 4, 6, 8, 10, 12}`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset Filter MeasureTheory Real Set
open scoped Topology

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Scalar constants, `nearGaussK8z7`, `exp(1/16)` tangents, and mesh cells -/

private lemma le_of_sq_le_sq_of_nonneg4 {a b : ℝ} (hb : 0 ≤ b) (h : a ^ 2 ≤ b ^ 2) : a ≤ b := by
  nlinarith [sq_nonneg (b + a)]

private lemma sqrt_pows4 {a : ℝ} (ha : 0 ≤ a) :
    √a ^ 2 = a ∧ √a ^ 3 = a * √a ∧ √a ^ 4 = a ^ 2 ∧ √a ^ 5 = a ^ 2 * √a ∧
    √a ^ 6 = a ^ 3 ∧ √a ^ 7 = a ^ 3 * √a ∧ √a ^ 8 = a ^ 4 := by
  have h2 : √a ^ 2 = a := Real.sq_sqrt ha
  refine ⟨h2, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · calc √a ^ 3 = √a ^ 2 * √a := by ring
      _ = a * √a := by rw [h2]
  · calc √a ^ 4 = (√a ^ 2) ^ 2 := by ring
      _ = a ^ 2 := by rw [h2]
  · calc √a ^ 5 = (√a ^ 2) ^ 2 * √a := by ring
      _ = a ^ 2 * √a := by rw [h2]
  · calc √a ^ 6 = (√a ^ 2) ^ 3 := by ring
      _ = a ^ 3 := by rw [h2]
  · calc √a ^ 7 = (√a ^ 2) ^ 3 * √a := by ring
      _ = a ^ 3 * √a := by rw [h2]
  · calc √a ^ 8 = (√a ^ 2) ^ 4 := by ring
      _ = a ^ 4 := by rw [h2]

private lemma hda_id4 (x : ℝ) : HasDerivAt (fun u : ℝ ↦ u) 1 x := hasDerivAt_id' x
private lemma hda_const4 (c x : ℝ) : HasDerivAt (fun _ : ℝ ↦ c) 0 x := hasDerivAt_const x c
private lemma hda_pow4 (n : ℕ) (x : ℝ) :
    HasDerivAt (fun u : ℝ ↦ u ^ n) ((n : ℝ) * x ^ (n - 1)) x := hasDerivAt_pow n x
private lemma hda_pow4_d2 (n : ℕ) (x : ℝ) :
    HasDerivAt (fun u : ℝ ↦ (n : ℝ) * u ^ (n - 1))
      ((n : ℝ) * ((n - 1 : ℕ) : ℝ) * x ^ (n - 2)) x :=
  ((hda_pow4 (n - 1) x).const_mul (n : ℝ)).congr_deriv (by rw [Nat.sub_sub]; ring)
private lemma hda_neg4 {f : ℝ → ℝ} {f' x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun u ↦ -f u) (-f') x := h.neg
private lemma hda_add4 {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u + g u) (f' + g') x := hf.add hg
private lemma hda_sub4 {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u - g u) (f' - g') x := hf.sub hg
private lemma hda_mul4 {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u * g u) (f' * g x + f x * g') x := hf.mul hg
private lemma hda_div4 {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) (hg0 : g x ≠ 0) :
    HasDerivAt (fun u ↦ f u / g u) ((f' * g x - f x * g') / g x ^ 2) x := hf.div hg hg0
private lemma hda_comp_pow8 {g : ℝ → ℝ} {g' z : ℝ} (hg : HasDerivAt g g' (z ^ 8)) :
    HasDerivAt (fun u ↦ g (u ^ 8)) (8 * z ^ 7 * g') z := by
  have h1 : HasDerivAt (fun u : ℝ ↦ u ^ 8) (8 * z ^ 7) z :=
    (hasDerivAt_pow 8 z).congr_deriv (by push_cast; ring)
  exact (HasDerivAt.comp (h := fun u : ℝ ↦ u ^ 8) (h₂ := g) z hg h1).congr_deriv (by ring)

/-- Gaussian absolute-moment constant `c = √(2 / π) = E|N(0, 1)|`. -/
def cGauss : ℝ := √(2 / Real.pi)

lemma cGauss_pos : 0 < cGauss := by unfold cGauss; positivity

lemma cGauss_gt : (nearGauss4CLo : ℝ) / (nearGauss4Scale8 : ℝ) < cGauss := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_lt := Real.pi_lt_d20
  have hsq : ((nearGauss4CLo : ℝ) / (nearGauss4Scale8 : ℝ)) ^ 2 < 2 / Real.pi := by
    rw [lt_div_iff₀ hpi_pos]
    unfold nearGauss4CLo nearGauss4Scale8
    nlinarith
  have hnn : (0 : ℝ) ≤ (nearGauss4CLo : ℝ) / (nearGauss4Scale8 : ℝ) := by
    unfold nearGauss4CLo nearGauss4Scale8; norm_num
  rw [cGauss, ← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (sq_nonneg _) hsq

lemma cGauss_lt : cGauss < (nearGauss4CHi : ℝ) / (nearGauss4Scale8 : ℝ) := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_gt := Real.pi_gt_d20
  have hsq : 2 / Real.pi < ((nearGauss4CHi : ℝ) / (nearGauss4Scale8 : ℝ)) ^ 2 := by
    rw [div_lt_iff₀ hpi_pos]
    unfold nearGauss4CHi nearGauss4Scale8
    nlinarith
  have hnn : (0 : ℝ) ≤ (nearGauss4CHi : ℝ) / (nearGauss4Scale8 : ℝ) := by
    unfold nearGauss4CHi nearGauss4Scale8; norm_num
  rw [cGauss, ← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (by positivity) hsq

lemma evalInt_pMonom4 : ∀ (deg : ℕ) (c : Int) (x : ℝ),
    evalInt (pMonom4 deg c) x = (c : ℝ) * x ^ deg
  | 0, c, _ => by simp [pMonom4, evalInt]
  | deg + 1, c, x => by
    simp only [pMonom4, List.replicate_succ, List.cons_append, evalInt_cons, Int.cast_zero,
      zero_add]
    rw [show List.replicate deg 0 ++ [c] = pMonom4 deg c from rfl, evalInt_pMonom4 deg c x]
    ring

/-- Kernel `8 z⁷ K_{k/4, ℓ/4}(z⁸)` for `z > 0`. -/
def nearGaussK8z7 (k l : ℕ) (z : ℝ) : ℝ :=
  let (k1, k2, k3) := nearGauss4KCoeffs k l
  if l ≤ 7 then
    (8 / 2522520 : ℝ) * ((k1 : ℝ) * z ^ (7 - l) + (k2 : ℝ) * z ^ (15 - k) + (k3 : ℝ) * z ^ 23)
  else
    (8 / 2522520 : ℝ) * ((k1 : ℝ) / z ^ (l - 7) + (k2 : ℝ) * z ^ (15 - k) + (k3 : ℝ) * z ^ 23)

/-- Strict positivity of `nearGaussK8z7 k l z` on `z ∈ (0, 1]` for `k ∈ {2, 4, 6}`,
`l ∈ {6, 8, 10, 12}`. -/
lemma nearGaussK8z7_pos {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12) {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    0 < nearGaussK8z7 k l z := by
  have hkpos := checkKPos4_ok
  unfold checkKPos4 at hkpos
  rw [List.all_eq_true] at hkpos
  have hk_mem : k ∈ ([2, 4, 6] : List ℕ) := by rcases hk with rfl | rfl | rfl <;> decide
  have hl_mem : l ∈ ([6, 8, 10, 12] : List ℕ) := by
    rcases hl with rfl | rfl | rfl | rfl <;> decide
  have hk1 := hkpos k hk_mem
  rw [List.all_eq_true] at hk1
  have hone : checkKPos4One k l = true := hk1 l hl_mem
  unfold checkKPos4One at hone
  set kc := nearGauss4KCoeffs k l
  have hp := unitSegStrictOK_sound hone hz0.le hz1
  rw [evalInt_add, evalInt_add, evalInt_cons, evalInt_nil, evalInt_pMonom4, evalInt_pMonom4] at hp
  simp only [mul_zero, add_zero] at hp
  have hzpow : 0 < z ^ l := pow_pos hz0 l
  have hid : z ^ l * nearGaussK8z7 k l z
      = (8 / 2522520 : ℝ) * z ^ 7
        * ((kc.1 : ℝ) + ((kc.2.1 : ℝ) * z ^ (l + 8 - k) + (kc.2.2 : ℝ) * z ^ (l + 16))) := by
    unfold nearGaussK8z7
    dsimp only [kc]
    rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
      (dsimp only [nearGauss4KCoeffs]; norm_num; field_simp [hz0.ne']) <;> ring
  have hprod_pos : 0 < z ^ l * nearGaussK8z7 k l z := by
    rw [hid]
    exact mul_pos (by positivity) hp
  nlinarith only [hzpow, hprod_pos]

/-- Single-sign-change monotonicity of `nearGaussK8z7 k l` on `(0, ∞)` for `l ∈ {0, 2, 4}`:
if `0 < z₁ ≤ z₂` and `0 < nearGaussK8z7 k l z₁`, then `0 < nearGaussK8z7 k l z₂`. -/
lemma nearGaussK8z7_sign_mono {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) {z₁ z₂ : ℝ} (hz₁ : 0 < z₁) (hz₁₂ : z₁ ≤ z₂)
    (hpos : 0 < nearGaussK8z7 k l z₁) :
    0 < nearGaussK8z7 k l z₂ := by
  have hz₂ : 0 < z₂ := lt_of_lt_of_le hz₁ hz₁₂
  rcases hk with rfl | rfl | rfl
  · have hq1 : 0 < nearGaussK8z7 2 l z₁ / z₁ ^ 13 := div_pos hpos (pow_pos hz₁ 13)
    have hq_le : nearGaussK8z7 2 l z₁ / z₁ ^ 13 ≤ nearGaussK8z7 2 l z₂ / z₂ ^ 13 := by
      have hp10 : z₁ ^ 10 ≤ z₂ ^ 10 := pow_le_pow_left₀ hz₁.le hz₁₂ 10
      rcases hl with rfl | rfl | rfl
      · have hinv : 1 / z₂ ^ 6 ≤ 1 / z₁ ^ 6 :=
          one_div_le_one_div_of_le (pow_pos hz₁ 6) (pow_le_pow_left₀ hz₁.le hz₁₂ 6)
        have e1 : nearGaussK8z7 2 0 z₁ / z₁ ^ 13
            = (8 / 2522520 : ℝ) * (-420420 * (1 / z₁ ^ 6) - 840840 + 3783780 * z₁ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']; ring
        have e2 : nearGaussK8z7 2 0 z₂ / z₂ ^ 13
            = (8 / 2522520 : ℝ) * (-420420 * (1 / z₂ ^ 6) - 840840 + 3783780 * z₂ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']; ring
        rw [e1, e2]; linarith
      · have hinv : 1 / z₂ ^ 8 ≤ 1 / z₁ ^ 8 :=
          one_div_le_one_div_of_le (pow_pos hz₁ 8) (pow_le_pow_left₀ hz₁.le hz₁₂ 8)
        have e1 : nearGaussK8z7 2 2 z₁ / z₁ ^ 13
            = (8 / 2522520 : ℝ) * (-210210 * (1 / z₁ ^ 8) - 630630 + 3363360 * z₁ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']; ring
        have e2 : nearGaussK8z7 2 2 z₂ / z₂ ^ 13
            = (8 / 2522520 : ℝ) * (-210210 * (1 / z₂ ^ 8) - 630630 + 3363360 * z₂ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']; ring
        rw [e1, e2]; linarith
      · have e1 : nearGaussK8z7 2 4 z₁ / z₁ ^ 13
            = (8 / 2522520 : ℝ) * (-504504 + 3027024 * z₁ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 2 4 z₂ / z₂ ^ 13
            = (8 / 2522520 : ℝ) * (-504504 + 3027024 * z₂ ^ 10) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        rw [e1, e2]; linarith
    exact (div_pos_iff_of_pos_right (pow_pos hz₂ 13)).1 (lt_of_lt_of_le hq1 hq_le)
  · have hq1 : 0 < nearGaussK8z7 4 l z₁ / z₁ ^ (7 - l) := div_pos hpos (pow_pos hz₁ _)
    have hq_le : nearGaussK8z7 4 l z₁ / z₁ ^ (7 - l)
        ≤ nearGaussK8z7 4 l z₂ / z₂ ^ (7 - l) := by
      have hp : z₁ ^ (16 + l) ≤ z₂ ^ (16 + l) := pow_le_pow_left₀ hz₁.le hz₁₂ (16 + l)
      rcases hl with rfl | rfl | rfl
      · have e1 : nearGaussK8z7 4 0 z₁ / z₁ ^ 7
            = (8 / 2522520 : ℝ) * (-630630 + 3153150 * z₁ ^ 16) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 4 0 z₂ / z₂ ^ 7
            = (8 / 2522520 : ℝ) * (-630630 + 3153150 * z₂ ^ 16) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp ⊢; rw [e1, e2]; linarith
      · have e1 : nearGaussK8z7 4 2 z₁ / z₁ ^ 5
            = (8 / 2522520 : ℝ) * (-280280 + 2802800 * z₁ ^ 18) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 4 2 z₂ / z₂ ^ 5
            = (8 / 2522520 : ℝ) * (-280280 + 2802800 * z₂ ^ 18) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp ⊢; rw [e1, e2]; linarith
      · have e1 : nearGaussK8z7 4 4 z₁ / z₁ ^ 3 = (8 / 2522520 : ℝ) * (2522520 * z₁ ^ 20) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 4 4 z₂ / z₂ ^ 3 = (8 / 2522520 : ℝ) * (2522520 * z₂ ^ 20) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp ⊢; rw [e1, e2]; linarith
    exact (div_pos_iff_of_pos_right (pow_pos hz₂ _)).1 (lt_of_lt_of_le hq1 hq_le)
  · have hq1 : 0 < nearGaussK8z7 6 l z₁ / z₁ ^ (7 - l) := div_pos hpos (pow_pos hz₁ _)
    have hq_le : nearGaussK8z7 6 l z₁ / z₁ ^ (7 - l)
        ≤ nearGaussK8z7 6 l z₂ / z₂ ^ (7 - l) := by
      have hp1 : z₁ ^ (2 + l) ≤ z₂ ^ (2 + l) := pow_le_pow_left₀ hz₁.le hz₁₂ (2 + l)
      have hp2 : z₁ ^ (16 + l) ≤ z₂ ^ (16 + l) := pow_le_pow_left₀ hz₁.le hz₁₂ (16 + l)
      rcases hl with rfl | rfl | rfl
      · have e1 : nearGaussK8z7 6 0 z₁ / z₁ ^ 7
            = (8 / 2522520 : ℝ) * (-1261260 + 1081080 * z₁ ^ 2 + 2702700 * z₁ ^ 16) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 6 0 z₂ / z₂ ^ 7
            = (8 / 2522520 : ℝ) * (-1261260 + 1081080 * z₂ ^ 2 + 2702700 * z₂ ^ 16) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp1 hp2 ⊢; rw [e1, e2]; linarith
      · have e1 : nearGaussK8z7 6 2 z₁ / z₁ ^ 5
            = (8 / 2522520 : ℝ) * (-420420 + 540540 * z₁ ^ 4 + 2402400 * z₁ ^ 18) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 6 2 z₂ / z₂ ^ 5
            = (8 / 2522520 : ℝ) * (-420420 + 540540 * z₂ ^ 4 + 2402400 * z₂ ^ 18) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp1 hp2 ⊢; rw [e1, e2]; linarith
      · have e1 : nearGaussK8z7 6 4 z₁ / z₁ ^ 3
            = (8 / 2522520 : ℝ) * (360360 * z₁ ^ 6 + 2162160 * z₁ ^ 20) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₁.ne']
        have e2 : nearGaussK8z7 6 4 z₂ / z₂ ^ 3
            = (8 / 2522520 : ℝ) * (360360 * z₂ ^ 6 + 2162160 * z₂ ^ 20) := by
          unfold nearGaussK8z7 nearGauss4KCoeffs; norm_num; field_simp [hz₂.ne']
        norm_num at hp1 hp2 ⊢; rw [e1, e2]; linarith
    exact (div_pos_iff_of_pos_right (pow_pos hz₂ _)).1 (lt_of_lt_of_le hq1 hq_le)

private lemma getD_congr_lt4 {α : Type*} (d₁ d₂ : α) :
    ∀ (L : List α) (m : ℕ), m < L.length → L.getD m d₁ = L.getD m d₂
  | [], _, h => absurd h (Nat.not_lt_zero _)
  | _ :: _, 0, _ => rfl
  | _ :: xs, m + 1, h => getD_congr_lt4 d₁ d₂ xs m (Nat.lt_of_succ_lt_succ h)

/-- Rational degree-7 Taylor enclosure of `exp(1 / 16)`. -/
private lemma exp_one_sixteenth_bounds :
    (nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ) ≤ Real.exp (1 / 16) ∧
    Real.exp (1 / 16) ≤ (nearGauss4E16HiNum : ℝ) / (nearGauss4E16Den : ℝ) := by
  constructor
  · have hlo := Real.sum_le_exp_of_nonneg (by norm_num : (0 : ℝ) ≤ 1 / 16) 8
    have heq : (nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ)
        = ∑ i ∈ Finset.range 8, (1 / 16 : ℝ) ^ i / (i.factorial : ℝ) := by
      simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, Nat.factorial,
        nearGauss4E16LoNum, nearGauss4E16Den]
      norm_num
    linarith
  · have hhi := Real.exp_bound' (by norm_num : (0 : ℝ) ≤ 1 / 16)
      (by norm_num : (1 / 16 : ℝ) ≤ 1) (by decide : 0 < 8)
    have heq : (∑ m ∈ Finset.range 8, (1 / 16 : ℝ) ^ m / (m.factorial : ℝ))
          + (1 / 16 : ℝ) ^ 8 * ((8 : ℕ) + 1) / (((8 : ℕ).factorial : ℝ) * (8 : ℕ))
        = (nearGauss4E16HiNum : ℝ) / (nearGauss4E16Den : ℝ) := by
      simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, Nat.factorial,
        nearGauss4E16HiNum, nearGauss4E16Den]
      norm_num
    linarith

/-- Soundness of `nearGauss4TanAB`: for every `m < 130` and `v ≥ 0`,
`1 - exp(-v) ≤ (tA + tB * v) / 10⁷` (with `0 ≤ tB`). -/
lemma one_sub_exp_neg_le_tan {m : ℕ} (hm : m < 130) {v : ℝ} (hv : 0 ≤ v) :
    let tb := nearGauss4TanAB.getD m (nearGauss4Scale7, 0)
    0 ≤ tb.1 ∧ 0 ≤ tb.2 ∧
    1 - Real.exp (-v) ≤ ((tb.1 : ℝ) + (tb.2 : ℝ) * v) / (nearGauss4Scale7 : ℝ) := by
  intro tb
  have htbl := checkNearGauss4TanTable_ok
  unfold checkNearGauss4TanTable at htbl
  simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, List.mem_range] at htbl
  have hlen : nearGauss4TanAB.length = 130 := htbl.1
  have hm_ok : checkNearGauss4TanOne m = true := htbl.2 m hm
  have hget_eq : nearGauss4TanAB.getD m (0, 0) = tb := by
    dsimp only [tb]
    exact getD_congr_lt4 (0, 0) (nearGauss4Scale7, 0) nearGauss4TanAB m (by omega)
  unfold checkNearGauss4TanOne at hm_ok
  rw [hget_eq] at hm_ok
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  cases hm129 : m == 129
  · simp only [hm129, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true,
      decide_eq_true_eq] at hm_ok
    obtain ⟨⟨⟨⟨_, htA_nn⟩, htB_nn⟩, hA_ineq⟩, hB_ineq⟩ := hm_ok
    refine ⟨htA_nn, htB_nn, ?_⟩
    obtain ⟨he_lo, he_hi⟩ := exp_one_sixteenth_bounds
    have hlo_pos : (0 : ℝ) < (nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ) := by
      unfold nearGauss4E16LoNum nearGauss4E16Den; norm_num
    have hden_pos : (0 : ℝ) < (nearGauss4E16Den : ℝ) := by unfold nearGauss4E16Den; norm_num
    have hhiN_pos : (0 : ℝ) < (nearGauss4E16HiNum : ℝ) := by unfold nearGauss4E16HiNum; norm_num
    have hloN_pos : (0 : ℝ) < (nearGauss4E16LoNum : ℝ) := by unfold nearGauss4E16LoNum; norm_num
    set u0 : ℝ := (m : ℝ) / 16
    have hu0_nn : 0 ≤ u0 := by dsimp only [u0]; positivity
    have hexp_m : Real.exp u0 = (Real.exp (1 / 16)) ^ m := by
      dsimp only [u0]
      rw [show (m : ℝ) / 16 = (m : ℝ) * (1 / 16 : ℝ) by ring, Real.exp_nat_mul]
    have hexp_lo : ((nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m ≤ Real.exp u0 := by
      rw [hexp_m]; exact pow_le_pow_left₀ hlo_pos.le he_lo m
    have hexp_hi : Real.exp u0 ≤ ((nearGauss4E16HiNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m := by
      rw [hexp_m]; exact pow_le_pow_left₀ (Real.exp_pos _).le he_hi m
    have htan : 1 - Real.exp (-v) ≤ (1 - (1 + u0) / Real.exp u0) + (1 / Real.exp u0) * v := by
      have h1 := Real.add_one_le_exp (u0 - v)
      have hsplit : Real.exp (u0 - v) = Real.exp u0 * Real.exp (-v) := by
        rw [sub_eq_add_neg, Real.exp_add]
      rw [hsplit] at h1
      have hdiv := (div_le_iff₀' (Real.exp_pos u0)).2 h1
      have hrew : (u0 - v + 1) / Real.exp u0
          = (1 + u0) / Real.exp u0 - (1 / Real.exp u0) * v := by ring
      linarith
    have hA_bound : 1 - (1 + u0) / Real.exp u0 ≤ (tb.1 : ℝ) / (nearGauss4Scale7 : ℝ) := by
      have h1 : (1 + u0) / ((nearGauss4E16HiNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m
          ≤ (1 + u0) / Real.exp u0 :=
        div_le_div_of_nonneg_left (by positivity) (Real.exp_pos u0) hexp_hi
      have hAR : (16 : ℝ) * (nearGauss4E16HiNum : ℝ) ^ m
            * ((nearGauss4Scale7 : ℝ) - (tb.1 : ℝ))
          ≤ (16 + (m : ℝ)) * (nearGauss4E16Den : ℝ) ^ m * (nearGauss4Scale7 : ℝ) := by
        exact_mod_cast hA_ineq
      have hrew : 1 - (1 + u0) / ((nearGauss4E16HiNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m
          = (16 * (nearGauss4E16HiNum : ℝ) ^ m - (16 + (m : ℝ)) * (nearGauss4E16Den : ℝ) ^ m)
              / (16 * (nearGauss4E16HiNum : ℝ) ^ m) := by
        dsimp only [u0]; rw [div_pow]
        have hp1 : (nearGauss4E16HiNum : ℝ) ^ m ≠ 0 := pow_ne_zero m hhiN_pos.ne'
        have hp2 : (nearGauss4E16Den : ℝ) ^ m ≠ 0 := pow_ne_zero m hden_pos.ne'
        field_simp [hp1, hp2]
      have h2 : (16 * (nearGauss4E16HiNum : ℝ) ^ m - (16 + (m : ℝ)) * (nearGauss4E16Den : ℝ) ^ m)
            / (16 * (nearGauss4E16HiNum : ℝ) ^ m)
          ≤ (tb.1 : ℝ) / (nearGauss4Scale7 : ℝ) := by
        rw [div_le_div_iff₀ (by positivity) hS7_pos]; linarith
      linarith
    have hB_bound : (1 / Real.exp u0) * v ≤ ((tb.2 : ℝ) / (nearGauss4Scale7 : ℝ)) * v := by
      refine mul_le_mul_of_nonneg_right ?_ hv
      have h1 : 1 / Real.exp u0
          ≤ 1 / ((nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m :=
        one_div_le_one_div_of_le (pow_pos hlo_pos m) hexp_lo
      have hBR : (nearGauss4E16Den : ℝ) ^ m * (nearGauss4Scale7 : ℝ)
          ≤ (nearGauss4E16LoNum : ℝ) ^ m * (tb.2 : ℝ) := by exact_mod_cast hB_ineq
      have h2 : 1 / ((nearGauss4E16LoNum : ℝ) / (nearGauss4E16Den : ℝ)) ^ m
          ≤ (tb.2 : ℝ) / (nearGauss4Scale7 : ℝ) := by
        rw [div_pow, one_div_div, div_le_div_iff₀ (pow_pos hloN_pos m) hS7_pos]
        linarith
      exact h1.trans h2
    rw [add_div, mul_div_right_comm]
    linarith
  · simp only [hm129, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hm_ok
    rw [hm_ok.1, hm_ok.2]
    refine ⟨by unfold nearGauss4Scale7; decide, le_rfl, ?_⟩
    simp only [Int.cast_zero, zero_mul, add_zero, div_self hS7_pos.ne']
    linarith [Real.exp_pos (-v)]

/-- Soundness of `checkTierCell4` on a cell `[u / Dt, (u + 1) / Dt]`. -/
lemma checkTierCell4_sound {Dt : ℝ} {DtI : Int} (hDt_pos : 0 < Dt) (hDt_eq : (DtI : ℝ) = Dt)
    {u : ℕ} (hu_lt : ((u + 1 : ℕ) : ℝ) < Dt) {row : Int × Int × Int}
    (hchk : checkTierCell4 (DtI ^ 8) u row = true)
    {z : ℝ} (hz : z ∈ Set.Icc ((u : ℝ) / Dt) (((u + 1 : ℕ) : ℝ) / Dt)) :
    0 < row.1 ∧ 0 ≤ row.2.1 ∧ 0 ≤ row.2.2 ∧
    (row.2.1 : ℝ) / (nearGauss4Scale6 : ℝ) ≤ 1 / √(1 - z ^ 8) ∧
    1 / √(1 - z ^ 8) ≤ (row.1 : ℝ) / (nearGauss4Scale6 : ℝ) ∧
    z ^ 8 / (2 * (1 - z ^ 8)) ≤ (row.2.2 : ℝ) / (nearGauss4Scale6 : ℝ) := by
  unfold checkTierCell4 at hchk
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hchk
  obtain ⟨⟨⟨⟨⟨hwUb_pos, hwUb_sq⟩, hwLb_nn⟩, hwLb_sq⟩, hfUb_nn⟩, hfUb_ineq⟩ := hchk
  have hS6_pos : (0 : ℝ) < (nearGauss4Scale6 : ℝ) := by unfold nearGauss4Scale6; norm_num
  have hza_nn : 0 ≤ (u : ℝ) / Dt := div_nonneg (Nat.cast_nonneg u) hDt_pos.le
  have hzb_lt1 : ((u + 1 : ℕ) : ℝ) / Dt < 1 := (div_lt_one hDt_pos).2 hu_lt
  have hz0 : 0 ≤ z := hza_nn.trans hz.1
  have hz8_lo : ((u : ℝ) / Dt) ^ 8 ≤ z ^ 8 := pow_le_pow_left₀ hza_nn hz.1 8
  have hz8_hi : z ^ 8 ≤ (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 := pow_le_pow_left₀ hz0 hz.2 8
  have hzb8_lt1 : (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 < 1 :=
    pow_lt_one₀ (div_nonneg (Nat.cast_nonneg _) hDt_pos.le) hzb_lt1 (by decide)
  have hden_b : 0 < 1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 := sub_pos.2 hzb8_lt1
  have hden_z : 0 < 1 - z ^ 8 := by linarith
  have hden_a : 0 < 1 - ((u : ℝ) / Dt) ^ 8 := by linarith
  have hDt8_pos : 0 < Dt ^ 8 := pow_pos hDt_pos 8
  refine ⟨hwUb_pos, hwLb_nn, hfUb_nn, ?_, ?_, ?_⟩
  · have h1 : 1 / √(1 - ((u : ℝ) / Dt) ^ 8) ≤ 1 / √(1 - z ^ 8) :=
      one_div_le_one_div_of_le (Real.sqrt_pos.2 hden_z) (Real.sqrt_le_sqrt (by linarith))
    refine (le_of_sq_le_sq_of_nonneg4 (by positivity) ?_).trans h1
    rw [div_pow, one_div_pow, Real.sq_sqrt hden_a.le,
      div_le_div_iff₀ (pow_pos hS6_pos 2) hden_a]
    have hcast : (Dt ^ 8 - (u : ℝ) ^ 8) * (row.2.1 : ℝ) ^ 2
        ≤ Dt ^ 8 * (nearGauss4Scale6 : ℝ) ^ 2 := by
      have hc : (((DtI ^ 8 - (u : Int) ^ 8) * row.2.1 ^ 2 : Int) : ℝ)
          ≤ ((DtI ^ 8 * nearGauss4Scale6 ^ 2 : Int) : ℝ) := by exact_mod_cast hwLb_sq
      push_cast at hc; rwa [hDt_eq] at hc
    have hrew : 1 - ((u : ℝ) / Dt) ^ 8 = (Dt ^ 8 - (u : ℝ) ^ 8) / Dt ^ 8 := by
      rw [div_pow]; field_simp [hDt8_pos.ne']
    rw [hrew]
    have hm := div_le_div_of_nonneg_right hcast hDt8_pos.le
    have hl : ((Dt ^ 8 - (u : ℝ) ^ 8) * (row.2.1 : ℝ) ^ 2) / Dt ^ 8
        = (row.2.1 : ℝ) ^ 2 * ((Dt ^ 8 - (u : ℝ) ^ 8) / Dt ^ 8) := by ring
    have hr : (Dt ^ 8 * (nearGauss4Scale6 : ℝ) ^ 2) / Dt ^ 8
        = 1 * (nearGauss4Scale6 : ℝ) ^ 2 := by field_simp [hDt8_pos.ne']
    linarith
  · have h1 : 1 / √(1 - z ^ 8) ≤ 1 / √(1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8) :=
      one_div_le_one_div_of_le (Real.sqrt_pos.2 hden_b) (Real.sqrt_le_sqrt (by linarith))
    have hwR_nn : 0 ≤ (row.1 : ℝ) / (nearGauss4Scale6 : ℝ) :=
      div_nonneg (by exact_mod_cast hwUb_pos.le) hS6_pos.le
    refine h1.trans (le_of_sq_le_sq_of_nonneg4 hwR_nn ?_)
    rw [one_div_pow, Real.sq_sqrt hden_b.le, div_pow (row.1 : ℝ),
      div_le_div_iff₀ hden_b (pow_pos hS6_pos 2)]
    have hcast : Dt ^ 8 * (nearGauss4Scale6 : ℝ) ^ 2
        ≤ (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) * (row.1 : ℝ) ^ 2 := by
      have hc : ((DtI ^ 8 * nearGauss4Scale6 ^ 2 : Int) : ℝ)
          ≤ (((DtI ^ 8 - ((u : Int) + 1) ^ 8) * row.1 ^ 2 : Int) : ℝ) := by
        exact_mod_cast hwUb_sq
      push_cast at hc; rwa [hDt_eq] at hc
    have hub_eq : (((u + 1 : ℕ) : ℝ)) = (u : ℝ) + 1 := Nat.cast_succ u
    have hrew : 1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8
        = (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) / Dt ^ 8 := by
      rw [hub_eq, div_pow]; field_simp [hDt8_pos.ne']
    rw [hrew]
    have hm := div_le_div_of_nonneg_right hcast hDt8_pos.le
    have hl : (Dt ^ 8 * (nearGauss4Scale6 : ℝ) ^ 2) / Dt ^ 8
        = 1 * (nearGauss4Scale6 : ℝ) ^ 2 := by field_simp [hDt8_pos.ne']
    have hr : ((Dt ^ 8 - ((u : ℝ) + 1) ^ 8) * (row.1 : ℝ) ^ 2) / Dt ^ 8
        = (row.1 : ℝ) ^ 2 * ((Dt ^ 8 - ((u : ℝ) + 1) ^ 8) / Dt ^ 8) := by ring
    linarith
  · have h1 : z ^ 8 / (2 * (1 - z ^ 8))
        ≤ (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 / (2 * (1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8)) := by
      have hd1 : z ^ 8 / (2 * (1 - z ^ 8))
          ≤ (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 / (2 * (1 - z ^ 8)) :=
        div_le_div_of_nonneg_right hz8_hi (by positivity)
      refine hd1.trans (div_le_div_of_nonneg_left (by positivity) (by positivity) (by linarith))
    refine h1.trans ?_
    have hcast : ((nearGauss4Scale6 : ℝ) * ((u : ℝ) + 1) ^ 8)
        ≤ 2 * (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) * (row.2.2 : ℝ) := by
      have hc : ((nearGauss4Scale6 * ((u : Int) + 1) ^ 8 : Int) : ℝ)
          ≤ ((2 * (DtI ^ 8 - ((u : Int) + 1) ^ 8) * row.2.2 : Int) : ℝ) :=
        by exact_mod_cast hfUb_ineq
      push_cast at hc; rwa [hDt_eq] at hc
    have hub_eq : (((u + 1 : ℕ) : ℝ)) = (u : ℝ) + 1 := Nat.cast_succ u
    have hpos_den : 0 < 2 * (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) := by
      have hnum : (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) / Dt ^ 8
          = 1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 := by
        rw [hub_eq, div_pow]; field_simp [hDt8_pos.ne']
      have hp := mul_pos (by linarith : 0 < (Dt ^ 8 - ((u : ℝ) + 1) ^ 8) / Dt ^ 8) hDt8_pos
      rw [div_mul_cancel₀ _ hDt8_pos.ne'] at hp
      linarith
    have hrew : (((u + 1 : ℕ) : ℝ) / Dt) ^ 8 / (2 * (1 - (((u + 1 : ℕ) : ℝ) / Dt) ^ 8))
        = ((u : ℝ) + 1) ^ 8 / (2 * (Dt ^ 8 - ((u : ℝ) + 1) ^ 8)) := by
      rw [hub_eq, div_pow]
      have hd_ne : Dt ^ 8 - ((u : ℝ) + 1) ^ 8 ≠ 0 := by linarith
      field_simp [hDt8_pos.ne', hd_ne]
    rw [hrew, div_le_div_iff₀ hpos_den hS6_pos]
    linarith

/-- Tail quadrature bound `∫_{65535/65536}^{1 - ε} 1 / √(1 - z⁸) dz ≤ nearGauss4TailFacUb / 10⁶`
for every `0 < ε < 1 / 65536`. -/
lemma tail_integral_inv_sqrt_z8_le {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 65536) :
    ∫ z in (65535 / 65536 : ℝ)..(1 - ε), (1 / √(1 - z ^ 8))
      ≤ (nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ) := by
  have hsc := checkNearGauss4Scalars_ok
  unfold checkNearGauss4Scalars at hsc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hsc
  have htail_chk := hsc.1.1.1.1.1.1.1.2
  set S8 : ℝ :=
    65536 ^ 7 + 65535 * 65536 ^ 6 + 65535 ^ 2 * 65536 ^ 5 + 65535 ^ 3 * 65536 ^ 4
      + 65535 ^ 4 * 65536 ^ 3 + 65535 ^ 5 * 65536 ^ 2 + 65535 ^ 6 * 65536 + 65535 ^ 7
  have hS8_pos : 0 < S8 := by dsimp only [S8]; norm_num
  have hab : (65535 / 65536 : ℝ) ≤ 1 - ε := by linarith
  have hpt : ∀ z ∈ Set.Icc (65535 / 65536 : ℝ) (1 - ε),
      1 / √(1 - z ^ 8) ≤ √((65536 : ℝ) ^ 7 / S8) * (1 / √(1 - z)) := fun z hz ↦ by
    have hz_lo : (65535 / 65536 : ℝ) ≤ z := hz.1
    have hz_lt1 : z < 1 := by linarith [hz.2]
    have h1z : 0 < 1 - z := sub_pos.2 hz_lt1
    have hsum_ge : S8 / (65536 : ℝ) ^ 7
        ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by
      have p2 : (65535 / 65536 : ℝ) ^ 2 ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
      have p3 : (65535 / 65536 : ℝ) ^ 3 ≤ z ^ 3 := pow_le_pow_left₀ (by norm_num) hz_lo 3
      have p4 : (65535 / 65536 : ℝ) ^ 4 ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
      have p5 : (65535 / 65536 : ℝ) ^ 5 ≤ z ^ 5 := pow_le_pow_left₀ (by norm_num) hz_lo 5
      have p6 : (65535 / 65536 : ℝ) ^ 6 ≤ z ^ 6 := pow_le_pow_left₀ (by norm_num) hz_lo 6
      have p7 : (65535 / 65536 : ℝ) ^ 7 ≤ z ^ 7 := pow_le_pow_left₀ (by norm_num) hz_lo 7
      have hS8_eq : S8 / (65536 : ℝ) ^ 7 = 1 + (65535 / 65536 : ℝ) + (65535 / 65536 : ℝ) ^ 2
          + (65535 / 65536 : ℝ) ^ 3 + (65535 / 65536 : ℝ) ^ 4 + (65535 / 65536 : ℝ) ^ 5
          + (65535 / 65536 : ℝ) ^ 6 + (65535 / 65536 : ℝ) ^ 7 := by
        dsimp only [S8]; norm_num
      linarith only [hS8_eq, hz_lo, p2, p3, p4, p5, p6, p7]
    have hfac : 1 - z ^ 8
        = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7) := by ring
    have hge : (1 - z) * (S8 / (65536 : ℝ) ^ 7) ≤ 1 - z ^ 8 := by
      rw [hfac]; exact mul_le_mul_of_nonneg_left hsum_ge h1z.le
    have hpos_lhs : 0 < (1 - z) * (S8 / (65536 : ℝ) ^ 7) := by positivity
    have hle_div := one_div_le_one_div_of_le (Real.sqrt_pos.2 hpos_lhs) (Real.sqrt_le_sqrt hge)
    refine hle_div.trans_eq ?_
    rw [Real.sqrt_mul h1z.le, Real.sqrt_div hS8_pos.le, Real.sqrt_div (by positivity)]
    have hsqS8 : √S8 ≠ 0 := (Real.sqrt_pos.2 hS8_pos).ne'
    have hsq1z : √(1 - z) ≠ 0 := (Real.sqrt_pos.2 h1z).ne'
    have hsqD : √((65536 : ℝ) ^ 7) ≠ 0 := by positivity
    field_simp [hsqS8, hsq1z, hsqD]
  have hcont_l : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 8))
      (Set.Icc (65535 / 65536) (1 - ε)) := by
    refine ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    have hz1 : z < 1 := by linarith [hz.2]
    have hz0 : 0 ≤ z := by linarith [hz.1]
    exact (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide)))).ne'
  have hcont_r : ContinuousOn (fun z : ℝ ↦ √((65536 : ℝ) ^ 7 / S8) * (1 / √(1 - z)))
      (Set.Icc (65535 / 65536) (1 - ε)) := by
    refine continuousOn_const.mul (ContinuousOn.div continuousOn_const
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_)
    exact (Real.sqrt_pos.2 (sub_pos.2 (by linarith [hz.2]))).ne'
  have hint_le : ∫ z in (65535 / 65536 : ℝ)..(1 - ε), (1 / √(1 - z ^ 8))
      ≤ ∫ z in (65535 / 65536 : ℝ)..(1 - ε), √((65536 : ℝ) ^ 7 / S8) * (1 / √(1 - z)) :=
    intervalIntegral.integral_mono_on hab
      (hcont_l.intervalIntegrable_of_Icc hab) (hcont_r.intervalIntegrable_of_Icc hab) hpt
  have hftc : ∫ z in (65535 / 65536 : ℝ)..(1 - ε), (1 / √(1 - z))
      = (-2 * √(1 - (1 - ε))) - (-2 * √(1 - (65535 / 65536 : ℝ))) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun z : ℝ ↦ -2 * √(1 - z)) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      have h1z : 0 < 1 - z := by linarith [hz.2]
      have hd1 : HasDerivAt (fun u : ℝ ↦ 1 - u) (-1) z :=
        (hda_sub4 (hda_const4 1 z) (hda_id4 z)).congr_deriv (by ring)
      exact ((hd1.sqrt h1z.ne').const_mul (-2)).congr_deriv (by
        have hsq : √(1 - z) ≠ 0 := (Real.sqrt_pos.2 h1z).ne'
        field_simp [hsq])
    · refine (ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop))
        fun z hz ↦ ?_).intervalIntegrable_of_Icc hab
      exact (Real.sqrt_pos.2 (sub_pos.2 (by linarith [hz.2]))).ne'
  have hD_sq : √(1 - (65535 / 65536 : ℝ)) = 1 / 256 := by
    have h1 : (1 : ℝ) - 65535 / 65536 = (1 / 256 : ℝ) ^ 2 := by norm_num
    rw [h1, Real.sqrt_sq (by norm_num)]
  have hint_r : ∫ z in (65535 / 65536 : ℝ)..(1 - ε), √((65536 : ℝ) ^ 7 / S8) * (1 / √(1 - z))
      ≤ √((65536 : ℝ) ^ 7 / S8) * (1 / 128) := by
    rw [intervalIntegral.integral_const_mul, hftc, hD_sq]
    refine mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _)
    have hsq_nn : 0 ≤ √(1 - (1 - ε)) := Real.sqrt_nonneg _
    linarith only [hsq_nn]
  refine (hint_le.trans hint_r).trans ?_
  have hpos_ub : (0 : ℝ) < (nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ) := by
    unfold nearGauss4TailFacUb nearGauss4Scale6; norm_num
  have hsq_ub : (√((65536 : ℝ) ^ 7 / S8) * (1 / 128)) ^ 2
      ≤ ((nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (by positivity), div_pow (nearGauss4TailFacUb : ℝ)]
    have hsc6 : (0 : ℝ) < (nearGauss4Scale6 : ℝ) ^ 2 := by unfold nearGauss4Scale6; norm_num
    have hden : (0 : ℝ) < S8 * 16384 := by positivity
    have hlhs : ((65536 : ℝ) ^ 7 / S8) * (1 / 128 : ℝ) ^ 2 = (65536 : ℝ) ^ 7 / (S8 * 16384) := by
      ring
    rw [hlhs, div_le_div_iff₀ hden hsc6]
    have hcast : ((65536 ^ 7 * nearGauss4Scale6 ^ 2 : Int) : ℝ)
        ≤ ((nearGauss4TailFacUb ^ 2 * 16384 * (65536 ^ 7 + 65535 * 65536 ^ 6
            + 65535 ^ 2 * 65536 ^ 5 + 65535 ^ 3 * 65536 ^ 4 + 65535 ^ 4 * 65536 ^ 3
            + 65535 ^ 5 * 65536 ^ 2 + 65535 ^ 6 * 65536 + 65535 ^ 7) : Int) : ℝ) :=
      by exact_mod_cast htail_chk
    push_cast at hcast
    dsimp only [S8]
    linarith only [hcast]
  exact le_of_sq_le_sq_of_nonneg4 hpos_ub.le hsq_ub

/-! ### Section 2: Normal Stein potential `steinPhi` and compact-`z` mixture `steinPhi'Eps4` -/

private lemma integrable_pow_mul_exp4 (k : ℕ) :
    Integrable (fun r : ℝ ↦ r ^ k * Real.exp (-r ^ 2 / 2)) := by
  have h := (integrable_gaussian_iff (fun t ↦ t ^ k)).mp (integrable_pow_gaussian k)
  refine (h.const_mul (Real.sqrt (2 * Real.pi))).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [ProbabilityTheory.gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
  have : Real.sqrt (2 * Real.pi) ≠ 0 := by positivity
  field_simp

/-- Normal Stein solution `ϕ(x) = exp(x²/2) ∫₀ˣ (|t| - c) exp(-t²/2) dt` solving
`ϕ'(x) - x ϕ(x) = |x| - c` without improper integrals. -/
def steinPhi (x : ℝ) : ℝ :=
  Real.exp (x ^ 2 / 2) * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2)

/-- Derivative `ϕ'(x) = x ϕ(x) + |x| - c`. -/
def steinPhi' (x : ℝ) : ℝ :=
  x * steinPhi x + |x| - cGauss

lemma steinPhi_zero : steinPhi 0 = 0 := by simp [steinPhi]
lemma steinPhi'_zero : steinPhi' 0 = -cGauss := by simp [steinPhi', steinPhi_zero]

lemma steinPhi_neg (x : ℝ) : steinPhi (-x) = -steinPhi x := by
  unfold steinPhi
  rw [neg_sq]
  have hcomp := intervalIntegral.integral_comp_neg (a := 0) (b := x)
    (fun t : ℝ ↦ (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
  simp only [neg_zero, abs_neg, neg_sq] at hcomp
  rw [intervalIntegral.integral_symm (-x) 0, ← hcomp]
  ring

lemma steinPhi'_even (x : ℝ) : steinPhi' (-x) = steinPhi' x := by
  unfold steinPhi'; rw [steinPhi_neg, abs_neg]; ring

lemma hasDerivAt_steinPhi (x : ℝ) : HasDerivAt steinPhi (steinPhi' x) x := by
  have hcont : Continuous (fun t : ℝ ↦ (|t| - cGauss) * Real.exp (-t ^ 2 / 2)) := by fun_prop
  have hint_d : HasDerivAt (fun y ↦ ∫ t in (0 : ℝ)..y, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
      ((|x| - cGauss) * Real.exp (-x ^ 2 / 2)) x :=
    intervalIntegral.integral_hasDerivAt_right (hcont.intervalIntegrable 0 x)
      (hcont.stronglyMeasurableAtFilter volume (nhds x)) hcont.continuousAt
  have hexp_d : HasDerivAt (fun y : ℝ ↦ Real.exp (y ^ 2 / 2))
      (Real.exp (x ^ 2 / 2) * x) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ y ^ 2 / 2) x x := by
      simpa using (hasDerivAt_pow 2 x).div_const 2
    exact hq.exp
  refine (hexp_d.mul hint_d).congr_deriv ?_
  have hcancel : Real.exp (x ^ 2 / 2) * Real.exp (-x ^ 2 / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  unfold steinPhi' steinPhi
  calc Real.exp (x ^ 2 / 2) * x
        * (∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + Real.exp (x ^ 2 / 2) * ((|x| - cGauss) * Real.exp (-x ^ 2 / 2))
      = x * (Real.exp (x ^ 2 / 2)
          * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + (|x| - cGauss) * (Real.exp (x ^ 2 / 2) * Real.exp (-x ^ 2 / 2)) := by ring
    _ = x * (Real.exp (x ^ 2 / 2)
          * ∫ t in (0 : ℝ)..x, (|t| - cGauss) * Real.exp (-t ^ 2 / 2))
        + |x| - cGauss := by rw [hcancel]; ring

private lemma integral_exp_half_Ioi4 :
    ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) = 1 / cGauss := by
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp4 0
  have hfull : ∫ t : ℝ, Real.exp (-t ^ 2 / 2) = √(2 * Real.pi) := by
    have hg := integral_gaussian (1 / 2 : ℝ)
    have hcongr : (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
        = fun t : ℝ ↦ Real.exp (-(1 / 2 : ℝ) * t ^ 2) := by ext t; ring_nf
    rw [hcongr, hg]
    congr 1; ring
  have heven : ∫ t in Iic (0 : ℝ), Real.exp (-t ^ 2 / 2)
      = ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) := by
    have h := integral_comp_neg_Ioi 0 (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
    simp only [neg_zero, neg_sq] at h
    exact h.symm
  have hadd := intervalIntegral.integral_Iic_add_Ioi (b := 0) hint.integrableOn hint.integrableOn
  rw [heven, hfull] at hadd
  have hval : ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) = √(2 * Real.pi) / 2 := by linarith
  rw [hval]
  unfold cGauss
  rw [Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 2), Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
  have hpi : √Real.pi ≠ 0 := (Real.sqrt_pos.2 Real.pi_pos).ne'
  have h2 : (√2 : ℝ) ≠ 0 := by positivity
  field_simp [hpi, h2]
  rw [Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

private lemma tendsto_integral_exp_half4 :
    Tendsto (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
      atTop (nhds (1 / cGauss)) := by
  rw [← integral_exp_half_Ioi4]
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp4 0
  have hint1 : Integrable (fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp4 1
  have htail_eq : ∀ R : ℝ, 1 ≤ R →
      ∫ t in Ioi R, t * Real.exp (-t ^ 2 / 2) = Real.exp (-R ^ 2 / 2) := fun R _ ↦ by
    have h := integral_Ioi_of_hasDerivAt_of_tendsto (a := R)
      (f := fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2))
      (f' := fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) (m := 0)
      ((by fun_prop : Continuous fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2)).continuousWithinAt)
      (fun t _ ↦ by
        have hq : HasDerivAt (fun u : ℝ ↦ -u ^ 2 / 2) (-t) t :=
          ((hda_neg4 (hda_pow4 2 t)).div_const 2).congr_deriv (by push_cast; ring)
        exact (hda_neg4 hq.exp).congr_deriv (by ring))
      hint1.integrableOn
      (by
        have h1 : Tendsto (fun t : ℝ ↦ t ^ 2 / 2) atTop atTop :=
          (tendsto_pow_atTop two_ne_zero).atTop_div_const (by norm_num)
        have h2 : Tendsto (fun u : ℝ ↦ -Real.exp (-u)) atTop (nhds 0) := by
          simpa using Real.tendsto_exp_neg_atTop_nhds_zero.neg
        exact (h2.comp h1).congr fun t ↦ by simp [Function.comp, neg_div])
    linarith only [h]
  have hdiff_le : ∀ᶠ R : ℝ in atTop,
      ‖(∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
        - ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2)‖ ≤ Real.exp (-R ^ 2 / 2) := by
    filter_upwards [Filter.Ici_mem_atTop (1 : ℝ)] with R hR1
    have hR0 : 0 ≤ R := by linarith [Set.mem_Ici.1 hR1]
    rw [intervalIntegral.integral_of_le hR0,
      ← Ioc_union_Ioi_eq_Ioi hR0,
      setIntegral_union (Set.disjoint_left.2 fun x hx hx' ↦ (hx.2.trans_lt hx').false)
        measurableSet_Ioi hint.integrableOn hint.integrableOn]
    have hsub : (∫ t in Ioc 0 R, Real.exp (-t ^ 2 / 2))
        - ((∫ t in Ioc 0 R, Real.exp (-t ^ 2 / 2)) + ∫ t in Ioi R, Real.exp (-t ^ 2 / 2))
        = -∫ t in Ioi R, Real.exp (-t ^ 2 / 2) := by ring
    rw [hsub, norm_neg, Real.norm_eq_abs,
      abs_of_nonneg (setIntegral_nonneg measurableSet_Ioi fun _ _ ↦ (Real.exp_pos _).le)]
    calc ∫ t in Ioi R, Real.exp (-t ^ 2 / 2)
        ≤ ∫ t in Ioi R, t * Real.exp (-t ^ 2 / 2) := by
          refine setIntegral_mono_on hint.integrableOn hint1.integrableOn measurableSet_Ioi
            fun t ht ↦ ?_
          have ht1 : 1 ≤ t := (Set.mem_Ici.1 hR1).trans (Set.mem_Ioi.1 ht).le
          nlinarith [Real.exp_pos (-t ^ 2 / 2)]
      _ = Real.exp (-R ^ 2 / 2) := htail_eq R hR1
  have htend0 : Tendsto (fun R : ℝ ↦ Real.exp (-R ^ 2 / 2)) atTop (nhds 0) := by
    have h1 : Tendsto (fun R : ℝ ↦ R ^ 2 / 2) atTop atTop :=
      (tendsto_pow_atTop two_ne_zero).atTop_div_const (by norm_num)
    exact (Real.tendsto_exp_neg_atTop_nhds_zero.comp h1).congr fun R ↦ by
      simp [Function.comp, neg_div]
  rw [tendsto_iff_norm_sub_tendsto_zero]
  exact squeeze_zero' (Eventually.of_forall fun _ ↦ norm_nonneg _) hdiff_le htend0

/-- Compact-`z` Gaussian scale mixture (`θ = z⁸`) approximating `steinPhi' x`. -/
def steinPhi'Eps4 (ε x : ℝ) : ℝ :=
  -(cGauss / 2) * ∫ z in ε..(1 - ε),
    (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))

lemma steinPhi'Eps4_even (ε x : ℝ) : steinPhi'Eps4 ε (-x) = steinPhi'Eps4 ε x := by
  unfold steinPhi'Eps4; simp

lemma continuous_steinPhi'Eps4 {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    Continuous (steinPhi'Eps4 ε) := by
  have hab : ε ≤ 1 - ε := by linarith
  let zc (z : ℝ) : ℝ := max ε (min (1 - ε) z)
  have hzc_pos : ∀ z : ℝ, 0 < 1 - (zc z) ^ 8 := fun z ↦ by
    have hlo : 0 ≤ zc z := le_trans hε0.le (le_max_left _ _)
    have hhi : zc z ≤ 1 - ε := max_le hab (min_le_left _ _)
    exact sub_pos.2 (pow_lt_one₀ hlo (by linarith) (by decide))
  have hcongr : steinPhi'Eps4 ε = fun x : ℝ ↦ -(cGauss / 2) * ∫ z in ε..(1 - ε),
      (8 * (zc z) ^ 7 / √(1 - (zc z) ^ 8))
        * Real.exp (-((zc z) ^ 8 * x ^ 2) / (2 * (1 - (zc z) ^ 8))) := by
    ext x; unfold steinPhi'Eps4; congr 1
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hzc_eq : zc z = z := by
      dsimp only [zc]; rw [min_eq_right hz.2, max_eq_right hz.1]
    rw [hzc_eq]
  rw [hcongr]
  refine continuous_const.mul ?_
  refine intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun (x : ℝ) (z : ℝ) ↦ (8 * (zc z) ^ 7 / √(1 - (zc z) ^ 8))
      * Real.exp (-((zc z) ^ 8 * x ^ 2) / (2 * (1 - (zc z) ^ 8)))) ?_ ε (1 - ε)
  have hzc_cont : Continuous (fun p : ℝ × ℝ ↦ zc p.2) := by
    dsimp only [zc]; fun_prop
  refine Continuous.mul ?_ ?_
  · refine Continuous.div (by fun_prop) (Continuous.sqrt (by fun_prop)) fun p ↦
      (Real.sqrt_pos.2 (hzc_pos p.2)).ne'
  · refine Real.continuous_exp.comp (Continuous.div (by fun_prop) (by fun_prop) fun p ↦
      mul_ne_zero two_ne_zero (hzc_pos p.2).ne')

private lemma hasDerivAt_sqrt_one_sub_z8 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) :
    HasDerivAt (fun u : ℝ ↦ √(1 - u ^ 8)) (-(4 * z ^ 7) / √(1 - z ^ 8)) z := by
  have hpos : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide))
  have hd1 : HasDerivAt (fun u : ℝ ↦ 1 - u ^ 8) (-(8 * z ^ 7)) z :=
    (hda_sub4 (hda_const4 1 z) (hda_pow4 8 z)).congr_deriv (by push_cast; ring)
  exact (hd1.sqrt hpos.ne').congr_deriv (by ring)

lemma steinPhi'Eps4_zero_val {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    steinPhi'Eps4 ε 0 = cGauss * (√(1 - (1 - ε) ^ 8) - √(1 - ε ^ 8)) := by
  unfold steinPhi'Eps4
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one]
  have hab : ε ≤ 1 - ε := by linarith
  have hftc : ∫ z in ε..(1 - ε), 8 * z ^ 7 / √(1 - z ^ 8)
      = (-2 * √(1 - (1 - ε) ^ 8)) - (-2 * √(1 - ε ^ 8)) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun z : ℝ ↦ -2 * √(1 - z ^ 8)) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      exact ((hasDerivAt_sqrt_one_sub_z8 (by linarith [hz.1])
        (by linarith [hz.2])).const_mul (-2)).congr_deriv (by ring)
    · refine (ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop))
        fun z hz ↦ ?_).intervalIntegrable_of_Icc hab
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
  rw [hftc]; ring

lemma abs_steinPhi'Eps4_le {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) (x : ℝ) :
    |steinPhi'Eps4 ε x| ≤ cGauss := by
  have hab : ε ≤ 1 - ε := by linarith
  have hcont_x : ContinuousOn
      (fun z : ℝ ↦ (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
      (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul ?_ ?_
    · refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
    · refine ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_)
      exact mul_ne_zero two_ne_zero
        (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))).ne'
  have hcont_0 : ContinuousOn (fun z : ℝ ↦ 8 * z ^ 7 / √(1 - z ^ 8)) (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    exact (Real.sqrt_pos.2 (sub_pos.2
      (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
  have hint_nn : 0 ≤ ∫ z in ε..(1 - ε),
      (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) := by
    rw [intervalIntegral.integral_of_le hab]
    refine setIntegral_nonneg measurableSet_Ioc fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    positivity
  have hint_le : ∫ z in ε..(1 - ε),
      (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
      ≤ ∫ z in ε..(1 - ε), 8 * z ^ 7 / √(1 - z ^ 8) := by
    refine intervalIntegral.integral_mono_on hab (hcont_x.intervalIntegrable_of_Icc hab)
      (hcont_0.intervalIntegrable_of_Icc hab) fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    have hz1 : z < 1 := by linarith [hz.2]
    have h1z : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide))
    have hexp_le : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 8) (sq_nonneg x))) (by positivity))
    exact mul_le_of_le_one_right (by positivity) hexp_le
  have hval0 := steinPhi'Eps4_zero_val hε0 hε1
  unfold steinPhi'Eps4 at hval0 ⊢
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one] at hval0
  have hc_nn : 0 ≤ cGauss := cGauss_pos.le
  have hnonpos : -(cGauss / 2) * ∫ z in ε..(1 - ε),
      (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (by linarith) hint_nn
  rw [abs_of_nonpos hnonpos]
  have hge : -(cGauss / 2) * ∫ z in ε..(1 - ε), 8 * z ^ 7 / √(1 - z ^ 8)
      ≤ -(cGauss / 2) * ∫ z in ε..(1 - ε),
          (8 * z ^ 7 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) := by
    nlinarith only [hc_nn, hint_le]
  rw [hval0] at hge
  have hsq1 : 0 ≤ √(1 - (1 - ε) ^ 8) := Real.sqrt_nonneg _
  have hsq2 : √(1 - ε ^ 8) ≤ 1 :=
    Real.sqrt_le_one.2 (by nlinarith [pow_pos hε0 8])
  nlinarith only [hc_nn, hge, hsq1, hsq2]

/-- Pointwise convergence `steinPhi'Eps4 ε_N x → steinPhi' x` along `ε_N = 1 / (N + 262144)`. -/
theorem tendsto_steinPhi'Eps4 (x : ℝ) :
    Tendsto (fun N : ℕ ↦ steinPhi'Eps4 (1 / ((N : ℝ) + 262144)) x)
      atTop (nhds (steinPhi' x)) := by
  set ε : ℕ → ℝ := fun N ↦ 1 / ((N : ℝ) + 262144)
  have hε_pos : ∀ N, 0 < ε N := fun N ↦ by dsimp only [ε]; positivity
  have hε_lt : ∀ N, ε N < 1 / 2 := fun N ↦ by
    dsimp only [ε]
    rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
    have : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
    linarith
  have hε_tend : Tendsto ε atTop (nhds 0) := by
    have h1 : Tendsto (fun N : ℕ ↦ (N : ℝ) + 262144) atTop atTop :=
      tendsto_natCast_atTop_atTop.atTop_add tendsto_const_nhds
    simpa [ε, one_div, Function.comp_def] using tendsto_inv_atTop_zero.comp h1
  suffices hpos_case : ∀ y : ℝ, 0 < y →
      Tendsto (fun N : ℕ ↦ steinPhi'Eps4 (ε N) y) atTop (nhds (steinPhi' y)) by
    rcases lt_trichotomy 0 x with hx | rfl | hx
    · exact hpos_case x hx
    · have h0 : (fun N : ℕ ↦ steinPhi'Eps4 (ε N) 0)
          = fun N : ℕ ↦ cGauss * (√(1 - (1 - ε N) ^ 8) - √(1 - (ε N) ^ 8)) :=
        funext fun N ↦ steinPhi'Eps4_zero_val (hε_pos N) (hε_lt N)
      rw [h0, steinPhi'_zero]
      have ht1 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ 8)) atTop (nhds 0) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ 8)) := by fun_prop
        simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
      have ht2 : Tendsto (fun N : ℕ ↦ √(1 - (ε N) ^ 8)) atTop (nhds 1) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - u ^ 8)) := by fun_prop
        simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
      simpa using (ht1.sub ht2).const_mul cGauss
    · have hneg := hpos_case (-x) (neg_pos.2 hx)
      simpa only [steinPhi'Eps4_even, steinPhi'_even] using hneg
  intro y hy
  let Fy (z : ℝ) : ℝ :=
    cGauss * √(1 - z ^ 8) * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8)))
      + cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ 8)), Real.exp (-t ^ 2 / 2)
  have hFy_deriv : ∀ z : ℝ, 0 < z → z < 1 →
      HasDerivAt Fy (-(cGauss / 2) * ((8 * z ^ 7 / √(1 - z ^ 8))
        * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8))))) z := by
    intro z hz0 hz1
    have h1z : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))
    have hsq_pos : 0 < √(1 - z ^ 8) := Real.sqrt_pos.2 h1z
    have hds : HasDerivAt (fun u : ℝ ↦ √(1 - u ^ 8)) (-(4 * z ^ 7) / √(1 - z ^ 8)) z :=
      hasDerivAt_sqrt_one_sub_z8 hz0.le hz1
    have hquot : HasDerivAt (fun u : ℝ ↦ -(u ^ 8 * y ^ 2) / (2 * (1 - u ^ 8)))
        (-(4 * z ^ 7 * y ^ 2) / (1 - z ^ 8) ^ 2) z := by
      have hn : HasDerivAt (fun u : ℝ ↦ -(u ^ 8 * y ^ 2)) (-(8 * z ^ 7 * y ^ 2)) z :=
        (hda_neg4 ((hda_pow4 8 z).mul_const (y ^ 2))).congr_deriv (by push_cast; ring)
      have hd : HasDerivAt (fun u : ℝ ↦ 2 * (1 - u ^ 8)) (-(16 * z ^ 7)) z :=
        ((hda_sub4 (hda_const4 1 z) (hda_pow4 8 z)).const_mul 2).congr_deriv (by push_cast; ring)
      exact (hda_div4 hn hd (by positivity)).congr_deriv (by field_simp [h1z.ne']; ring)
    have hterm1 : HasDerivAt
        (fun u : ℝ ↦ cGauss * √(1 - u ^ 8) * Real.exp (-(u ^ 8 * y ^ 2) / (2 * (1 - u ^ 8))))
        ((cGauss * (-(4 * z ^ 7) / √(1 - z ^ 8))
            + cGauss * √(1 - z ^ 8) * (-(4 * z ^ 7 * y ^ 2) / (1 - z ^ 8) ^ 2))
          * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8)))) z :=
      ((hds.const_mul cGauss).mul hquot.exp).congr_deriv (by ring)
    have hupper : HasDerivAt (fun u : ℝ ↦ y / √(1 - u ^ 8))
        (4 * z ^ 7 * y / ((1 - z ^ 8) * √(1 - z ^ 8))) z := by
      refine ((hda_const4 y z).div hds hsq_pos.ne').congr_deriv ?_
      simp only [zero_mul, zero_sub]
      rw [Real.sq_sqrt h1z.le]
      field_simp [hsq_pos.ne', h1z.ne']
    have hcont_g : Continuous (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by fun_prop
    have hint_g : HasDerivAt (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
        (Real.exp (-(y / √(1 - z ^ 8)) ^ 2 / 2)) (y / √(1 - z ^ 8)) :=
      intervalIntegral.integral_hasDerivAt_right
        (hcont_g.intervalIntegrable 0 (y / √(1 - z ^ 8)))
        (hcont_g.stronglyMeasurableAtFilter volume _) hcont_g.continuousAt
    have hterm2 := (hint_g.comp z hupper).const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
    refine (hterm1.add hterm2).congr_deriv ?_
    have hexp_split : Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ 8)) ^ 2 / 2)
        = Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8))) := by
      rw [← Real.exp_add, div_pow, Real.sq_sqrt h1z.le]
      congr 1; field_simp [h1z.ne']; ring
    obtain ⟨hs2, _, _, _, _, _, _⟩ := sqrt_pows4 h1z.le
    calc (cGauss * (-(4 * z ^ 7) / √(1 - z ^ 8))
            + cGauss * √(1 - z ^ 8) * (-(4 * z ^ 7 * y ^ 2) / (1 - z ^ 8) ^ 2))
          * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8)))
          + cGauss * y * Real.exp (y ^ 2 / 2)
            * (Real.exp (-(y / √(1 - z ^ 8)) ^ 2 / 2)
              * (4 * z ^ 7 * y / ((1 - z ^ 8) * √(1 - z ^ 8))))
        = (cGauss * (-(4 * z ^ 7) / √(1 - z ^ 8))
            + cGauss * √(1 - z ^ 8) * (-(4 * z ^ 7 * y ^ 2) / (1 - z ^ 8) ^ 2)
            + cGauss * y * (4 * z ^ 7 * y / ((1 - z ^ 8) * √(1 - z ^ 8))))
          * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8))) := by
          have hex : cGauss * y * Real.exp (y ^ 2 / 2)
                * (Real.exp (-(y / √(1 - z ^ 8)) ^ 2 / 2)
                  * (4 * z ^ 7 * y / ((1 - z ^ 8) * √(1 - z ^ 8))))
              = cGauss * y * (4 * z ^ 7 * y / ((1 - z ^ 8) * √(1 - z ^ 8)))
                * (Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ 8)) ^ 2 / 2)) := by ring
          rw [hex, hexp_split]; ring
      _ = -(cGauss / 2) * ((8 * z ^ 7 / √(1 - z ^ 8))
            * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8)))) := by
          field_simp [hsq_pos.ne', h1z.ne']
          ring_nf
          rw [hs2]
          ring
  have hval_N : ∀ N : ℕ, steinPhi'Eps4 (ε N) y = Fy (1 - ε N) - Fy (ε N) := fun N ↦ by
    have hab : ε N ≤ 1 - ε N := by linarith [hε_lt N]
    unfold steinPhi'Eps4
    rw [← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt (f := Fy) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      exact hFy_deriv z (lt_of_lt_of_le (hε_pos N) hz.1) (by linarith [hε_pos N, hz.2])
    · refine (continuousOn_const.mul (ContinuousOn.mul ?_ ?_)).intervalIntegrable_of_Icc hab
      · refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
        exact (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ (by linarith [hε_pos N, hz.1])
            (by linarith [hε_pos N, hz.2]) (by decide)))).ne'
      · refine ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_)
        exact mul_ne_zero two_ne_zero
          (sub_pos.2 (pow_lt_one₀ (by linarith [hε_pos N, hz.1])
            (by linarith [hε_pos N, hz.2]) (by decide))).ne'
  simp_rw [hval_N]
  have hs_tend0 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ 8)) atTop (nhds 0) := by
    have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ 8)) := by fun_prop
    simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
  have hs_pos : ∀ N : ℕ, 0 < √(1 - (1 - ε N) ^ 8) := fun N ↦ by
    have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
    have h2 : 1 - ε N < 1 := by linarith [hε_pos N]
    exact Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ h1 h2 (by decide)))
  have hR_atTop : Tendsto (fun N : ℕ ↦ y / √(1 - (1 - ε N) ^ 8)) atTop atTop := by
    have hinv : Tendsto (fun N : ℕ ↦ (√(1 - (1 - ε N) ^ 8))⁻¹) atTop atTop :=
      Filter.Tendsto.inv_tendsto_nhdsGT_zero
        (tendsto_nhdsWithin_iff.2 ⟨hs_tend0, Eventually.of_forall fun N ↦ hs_pos N⟩)
    simpa [div_eq_mul_inv, mul_comm] using hinv.const_mul_atTop hy
  have hFy1 : Tendsto (fun N : ℕ ↦ Fy (1 - ε N)) atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
    have ht1 : Tendsto (fun N : ℕ ↦ cGauss * √(1 - (1 - ε N) ^ 8)
        * Real.exp (-((1 - ε N) ^ 8 * y ^ 2) / (2 * (1 - (1 - ε N) ^ 8)))) atTop (nhds 0) := by
      refine squeeze_zero_norm (fun N ↦ ?_) (by simpa using hs_tend0.const_mul cGauss)
      have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
      have h2 : 0 < 1 - (1 - ε N) ^ 8 := Real.sqrt_pos.1 (hs_pos N)
      have hcG : 0 < cGauss := cGauss_pos
      have hsN : 0 < √(1 - (1 - ε N) ^ 8) := hs_pos N
      have hexp_le : Real.exp (-((1 - ε N) ^ 8 * y ^ 2) / (2 * (1 - (1 - ε N) ^ 8))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg h1 8) (sq_nonneg y))) (by positivity))
      rw [Real.norm_eq_abs, abs_of_pos (by positivity)]
      exact mul_le_of_le_one_right (mul_nonneg hcG.le hsN.le) hexp_le
    have ht2 : Tendsto (fun N : ℕ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - (1 - ε N) ^ 8)), Real.exp (-t ^ 2 / 2))
        atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
      have hcomp := tendsto_integral_exp_half4.comp hR_atTop
      have hmul := hcomp.const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
      have hval : cGauss * y * Real.exp (y ^ 2 / 2) * (1 / cGauss)
          = y * Real.exp (y ^ 2 / 2) := by
        field_simp [cGauss_pos.ne']
      rw [hval] at hmul
      simpa [Function.comp_def] using hmul
    simpa [Fy] using ht1.add ht2
  have hFy0 : Tendsto (fun N : ℕ ↦ Fy (ε N)) atTop
      (nhds (cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2))) := by
    have hcont_Fy : ContinuousAt Fy 0 := by
      have hc1 : ContinuousAt (fun z : ℝ ↦
          cGauss * √(1 - z ^ 8) * Real.exp (-(z ^ 8 * y ^ 2) / (2 * (1 - z ^ 8)))) 0 := by
        refine ContinuousAt.mul (by fun_prop) (ContinuousAt.rexp ?_)
        exact ContinuousAt.div (by fun_prop) (by fun_prop) (by norm_num)
      have hcont_int : Continuous (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2)) :=
        intervalIntegral.continuous_primitive
          (fun a b ↦ (by fun_prop : Continuous fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
            |>.intervalIntegrable a b) 0
      have hc_up : ContinuousAt (fun z : ℝ ↦ y / √(1 - z ^ 8)) 0 :=
        ContinuousAt.div continuousAt_const (by fun_prop) (by norm_num)
      have hc2 : ContinuousAt (fun z : ℝ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ 8)), Real.exp (-t ^ 2 / 2)) 0 :=
        continuousAt_const.mul (hcont_int.continuousAt.comp hc_up)
      exact hc1.add hc2
    have hFy_at0 : Fy 0 = cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2) := by simp [Fy]
    rw [← hFy_at0]
    exact hcont_Fy.tendsto.comp hε_tend
  have hid_y : y * Real.exp (y ^ 2 / 2)
      - (cGauss + cGauss * y * Real.exp (y ^ 2 / 2) * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2))
      = steinPhi' y := by
    unfold steinPhi' steinPhi
    rw [abs_of_pos hy]
    have hsplit : ∫ t in (0 : ℝ)..y, (|t| - cGauss) * Real.exp (-t ^ 2 / 2)
        = (∫ t in (0 : ℝ)..y, t * Real.exp (-t ^ 2 / 2))
          - cGauss * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2) := by
      have hcongr : ∀ t ∈ Set.uIcc (0 : ℝ) y,
          (|t| - cGauss) * Real.exp (-t ^ 2 / 2)
            = t * Real.exp (-t ^ 2 / 2) - cGauss * Real.exp (-t ^ 2 / 2) := fun t ht ↦ by
        rw [Set.uIcc_of_le hy.le] at ht
        rw [abs_of_nonneg ht.1]; ring
      rw [intervalIntegral.integral_congr hcongr,
        intervalIntegral.integral_sub
          ((by fun_prop : Continuous fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)).intervalIntegrable 0 y)
          ((by fun_prop : Continuous fun t : ℝ ↦ cGauss * Real.exp (-t ^ 2 / 2))
            |>.intervalIntegrable 0 y),
        intervalIntegral.integral_const_mul]
    have ht_exp : ∫ t in (0 : ℝ)..y, t * Real.exp (-t ^ 2 / 2) = 1 - Real.exp (-y ^ 2 / 2) := by
      have h := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := y)
        (f := fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2))
        (fun t _ ↦ by
          have hq : HasDerivAt (fun u : ℝ ↦ -u ^ 2 / 2) (-t) t :=
            ((hda_neg4 (hda_pow4 2 t)).div_const 2).congr_deriv (by push_cast; ring)
          exact (hda_neg4 hq.exp).congr_deriv (by ring))
        ((by fun_prop : Continuous fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)).intervalIntegrable 0 y)
      norm_num at h
      linarith only [h]
    have hexp_cancel : Real.exp (y ^ 2 / 2) * Real.exp (-y ^ 2 / 2) = 1 := by
      rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
    rw [hsplit, ht_exp]
    linear_combination y * hexp_cancel
  rw [← hid_y]
  exact hFy1.sub hFy0

lemma abs_steinPhi'_le (x : ℝ) : |steinPhi' x| ≤ cGauss :=
  le_of_tendsto (tendsto_steinPhi'Eps4 x).abs
    (Eventually.of_forall fun N ↦ abs_steinPhi'Eps4_le (by positivity)
      (by
        rw [div_lt_div_iff₀ (by positivity) (by norm_num)]
        have : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
        linarith) x)

lemma abs_steinPhi_le (x : ℝ) : |steinPhi x| ≤ cGauss * (1 + x ^ 2) := by
  have hcont : Continuous steinPhi' :=
    continuous_iff_continuousAt.2 fun t ↦ by
      unfold steinPhi'
      have hc_phi : Continuous steinPhi :=
        continuous_iff_continuousAt.2 fun u ↦ (hasDerivAt_steinPhi u).continuousAt
      exact ((continuous_id.mul hc_phi).add continuous_abs |>.sub continuous_const).continuousAt
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := x)
    (f := steinPhi) (fun t _ ↦ hasDerivAt_steinPhi t) (hcont.intervalIntegrable 0 x)
  rw [steinPhi_zero, sub_zero] at hftc
  rw [← hftc]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const
    (a := 0) (b := x) (f := steinPhi')
    (C := cGauss) fun t _ ↦ by simpa [Real.norm_eq_abs] using abs_steinPhi'_le t
  have h1 : |∫ t in (0 : ℝ)..x, steinPhi' t| ≤ cGauss * |x| := by
    simpa [Real.norm_eq_abs, sub_zero] using hnorm
  have hx_le : |x| ≤ 1 + x ^ 2 := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (x - 1), sq_nonneg (x + 1)]
  exact h1.trans (mul_le_mul_of_nonneg_left hx_le cGauss_pos.le)

lemma polyBoundC1_steinPhi : PolyBoundC1 steinPhi steinPhi' cGauss 1 where
  deriv := hasDerivAt_steinPhi
  nonneg := cGauss_pos.le
  bound t := by simpa using abs_steinPhi_le t
  bound' t := by
    have h1 := abs_steinPhi'_le t
    have h2 : cGauss ≤ cGauss * (1 + t ^ (2 * 1)) := by
      have : t ^ (2 * 1) = t ^ 2 := rfl
      rw [this]
      nlinarith [cGauss_pos, sq_nonneg t]
    exact h1.trans h2

/-! ### Section 3: Mehler PDE, `d = 4` multiplier ODEs (`θ = z⁸`), and boundary bounds -/

/-- Fourth Hermite-Gaussian profile `h₄(u) = (u² - 6 u + 3) exp(-u / 2)`. -/
def h4Hermite (u : ℝ) : ℝ :=
  (u ^ 2 - 6 * u + 3) * Real.exp (-u / 2)

/-- Mehler Gaussian scale-mixture kernel `E_θ(x) = (1 - θ)^{-1/2} exp(-θ x² / (2(1 - θ)))`. -/
def mehlerE (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))

/-- Rank-`≥ 6` Mehler remainder `ψ_θ(x) = E_θ(x) - 1 + (θ/2)(x² - 1) - (θ²/8)(x⁴ - 6 x² + 3)`. -/
def psiTheta (θ x : ℝ) : ℝ :=
  mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)

/-- First `x`-derivative `∂_x ψ_θ(x)`. -/
def psiTheta' (θ x : ℝ) : ℝ :=
  -(θ * x / (1 - θ)) * mehlerE θ x + θ * x - (θ ^ 2 / 2) * (x ^ 3 - 3 * x)

/-- Scaled second `x`-derivative `χ_θ(x) = θ⁻¹ ∂_x² ψ_θ(x)`. -/
def chiTheta (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ) ^ 3) * (θ * x ^ 2 / (1 - θ) - 1)
    * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) + 1 - (3 / 2) * θ * (x ^ 2 - 1)

/-- First `x`-derivative `∂_x χ_θ(x)`. -/
def chiTheta' (θ x : ℝ) : ℝ :=
  (1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - θ * x ^ 2 / (1 - θ))
    * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) - 3 * θ * x

/-- Second `x`-derivative `∂_x² χ_θ(x) = θ ((1 - θ)^{-5/2} h₄(θ x² / (1 - θ)) - 3)`. -/
def chiTheta'' (θ x : ℝ) : ℝ :=
  θ * ((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3)

lemma exp_ge_quad4 {t : ℝ} (ht : 0 ≤ t) : 1 + t + t ^ 2 / 2 ≤ Real.exp t := by
  have hd : ∀ u : ℝ, HasDerivAt (fun v ↦ Real.exp v - (1 + v + v ^ 2 / 2))
      (Real.exp u - (1 + u)) u := fun u ↦ by
    have hq : HasDerivAt (fun v : ℝ ↦ 1 + v + v ^ 2 / 2) (1 + u) u :=
      (hda_add4 (hda_add4 (hda_const4 1 u) (hda_id4 u))
        ((hda_pow4 2 u).div_const 2)).congr_deriv (by push_cast; ring)
    exact hda_sub4 (Real.hasDerivAt_exp u) hq
  have hcont : Continuous (fun u : ℝ ↦ Real.exp u - (1 + u)) := by fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t)
    (f := fun v : ℝ ↦ Real.exp v - (1 + v + v ^ 2 / 2))
    (fun u _ ↦ hd u) (hcont.intervalIntegrable 0 t)
  have hnn : 0 ≤ ∫ u in (0 : ℝ)..t, (Real.exp u - (1 + u)) := by
    rw [intervalIntegral.integral_of_le ht]
    exact setIntegral_nonneg measurableSet_Ioc fun u _ ↦
      sub_nonneg.2 (by linarith [Real.add_one_le_exp u])
  simp only [Real.exp_zero, sq, mul_zero, zero_div, add_zero, sub_self, sub_zero] at hftc
  linarith only [hftc, hnn]

lemma mul_exp_neg_half_le4 {u : ℝ} (hu : 0 ≤ u) : u * Real.exp (-u / 2) ≤ 2 := by
  have h1 := exp_ge_quad4 (by linarith : 0 ≤ u / 2)
  have hinv : Real.exp (-u / 2) * Real.exp (u / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have h2 : u ≤ 2 * Real.exp (u / 2) := by nlinarith [sq_nonneg u]
  calc u * Real.exp (-u / 2)
      ≤ (2 * Real.exp (u / 2)) * Real.exp (-u / 2) :=
        mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le
    _ = 2 * (Real.exp (-u / 2) * Real.exp (u / 2)) := by ring
    _ = 2 := by rw [hinv, mul_one]

lemma sq_mul_exp_neg_half_le4 {u : ℝ} (hu : 0 ≤ u) : u ^ 2 * Real.exp (-u / 2) ≤ 8 := by
  have h1 := exp_ge_quad4 (by linarith : 0 ≤ u / 2)
  have hinv : Real.exp (-u / 2) * Real.exp (u / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have h2 : u ^ 2 ≤ 8 * Real.exp (u / 2) := by nlinarith
  calc u ^ 2 * Real.exp (-u / 2)
      ≤ (8 * Real.exp (u / 2)) * Real.exp (-u / 2) :=
        mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le
    _ = 8 * (Real.exp (-u / 2) * Real.exp (u / 2)) := by ring
    _ = 8 := by rw [hinv, mul_one]

lemma abs_h4Hermite_le {u : ℝ} (hu : 0 ≤ u) : |h4Hermite u| ≤ 23 := by
  unfold h4Hermite
  have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
  have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
  have h1 := mul_exp_neg_half_le4 hu
  have h2 := sq_mul_exp_neg_half_le4 hu
  have hexp : (u ^ 2 - 6 * u + 3) * Real.exp (-u / 2)
      = u ^ 2 * Real.exp (-u / 2) - 6 * (u * Real.exp (-u / 2)) + 3 * Real.exp (-u / 2) := by
    ring
  rw [hexp, abs_le]
  constructor <;> nlinarith [mul_nonneg hu he_nn, mul_nonneg (sq_nonneg u) he_nn]

lemma abs_h4Hermite_sub_three_le {u : ℝ} (hu : 0 ≤ u) : |h4Hermite u - 3| ≤ 22 * u := by
  have hd : ∀ t : ℝ, HasDerivAt h4Hermite
      ((-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)) t := fun t ↦ by
    unfold h4Hermite
    have hp : HasDerivAt (fun v : ℝ ↦ v ^ 2 - 6 * v + 3) (2 * t - 6) t :=
      (hda_add4 (hda_sub4 (hda_pow4 2 t) ((hda_id4 t).const_mul 6))
        (hda_const4 3 t)).congr_deriv (by push_cast; ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg4 (hda_id4 t)).div_const 2).congr_deriv (by ring)
      exact hlin.exp.congr_deriv (by ring)
    exact (hp.mul he).congr_deriv (by ring)
  have hcont : Continuous (fun t : ℝ ↦ (-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)) := by
    fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
    (f := h4Hermite) (fun t _ ↦ hd t) (hcont.intervalIntegrable 0 u)
  have h0 : h4Hermite 0 = 3 := by simp [h4Hermite]
  rw [h0] at hftc
  rw [← hftc]
  have hb : ∀ t ∈ Set.uIoc 0 u,
      ‖(-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)‖ ≤ 22 := fun t ht ↦ by
    rw [Set.uIoc_of_le hu] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have he_le : Real.exp (-t / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-t / 2) := (Real.exp_pos _).le
    have h1 := mul_exp_neg_half_le4 ht0
    have h2 := sq_mul_exp_neg_half_le4 ht0
    rw [Real.norm_eq_abs]
    have hexp : (-t ^ 2 / 2 + 5 * t - 15 / 2) * Real.exp (-t / 2)
        = -(1 / 2) * (t ^ 2 * Real.exp (-t / 2)) + 5 * (t * Real.exp (-t / 2))
          - (15 / 2) * Real.exp (-t / 2) := by ring
    rw [hexp, abs_le]
    constructor <;> nlinarith [mul_nonneg ht0 he_nn, mul_nonneg (sq_nonneg t) he_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb
  simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu] using hnorm

lemma abs_three_sub_exp_sub_three_le {u : ℝ} (hu : 0 ≤ u) :
    |(3 - u) * Real.exp (-u / 2) - 3| ≤ 4 * u := by
  let g (t : ℝ) : ℝ := (3 - t) * Real.exp (-t / 2)
  have hd : ∀ t : ℝ, HasDerivAt g ((t / 2 - 5 / 2) * Real.exp (-t / 2)) t := fun t ↦ by
    dsimp only [g]
    have hp : HasDerivAt (fun v : ℝ ↦ 3 - v) (-1) t :=
      (hda_sub4 (hda_const4 3 t) (hda_id4 t)).congr_deriv (by ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg4 (hda_id4 t)).div_const 2).congr_deriv (by ring)
      exact hlin.exp.congr_deriv (by ring)
    exact (hp.mul he).congr_deriv (by ring)
  have hcont : Continuous (fun t : ℝ ↦ (t / 2 - 5 / 2) * Real.exp (-t / 2)) := by fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
    (f := g) (fun t _ ↦ hd t) (hcont.intervalIntegrable 0 u)
  have h0 : g 0 = 3 := by simp [g]
  rw [h0] at hftc
  change |g u - 3| ≤ 4 * u
  rw [← hftc]
  have hb : ∀ t ∈ Set.uIoc 0 u, ‖(t / 2 - 5 / 2) * Real.exp (-t / 2)‖ ≤ 4 := fun t ht ↦ by
    rw [Set.uIoc_of_le hu] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have he_le : Real.exp (-t / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-t / 2) := (Real.exp_pos _).le
    have h1 := mul_exp_neg_half_le4 ht0
    rw [Real.norm_eq_abs]
    have hexp : (t / 2 - 5 / 2) * Real.exp (-t / 2)
        = (1 / 2) * (t * Real.exp (-t / 2)) - (5 / 2) * Real.exp (-t / 2) := by ring
    rw [hexp, abs_le]
    constructor <;> nlinarith [mul_nonneg ht0 he_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb
  simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu] using hnorm

lemma hasDerivAt_mehlerE_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (mehlerE θ) (-(θ * x / (1 - θ)) * mehlerE θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  unfold mehlerE
  have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
      (-(θ * x / (1 - θ))) x :=
    ((hda_neg4 ((hda_pow4 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
      (by field_simp [h1θ.ne']; push_cast; ring)
  exact (hq.exp.const_mul (1 / √(1 - θ))).congr_deriv (by ring)

lemma hasDerivAt_psiTheta_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta θ) (psiTheta' θ x) x := by
  unfold psiTheta psiTheta'
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp2 : HasDerivAt (fun y : ℝ ↦ (θ / 2) * (y ^ 2 - 1)) (θ * x) x :=
    ((hda_sub4 (hda_pow4 2 x) (hda_const4 1 x)).const_mul (θ / 2)).congr_deriv (by push_cast; ring)
  have hp4 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
      ((θ ^ 2 / 2) * (x ^ 3 - 3 * x)) x :=
    ((hda_add4 (hda_sub4 (hda_pow4 4 x) ((hda_pow4 2 x).const_mul 6))
      (hda_const4 3 x)).const_mul (θ ^ 2 / 8)).congr_deriv (by push_cast; ring)
  exact (hda_sub4 (hda_add4 (hda_sub4 hm (hda_const4 1 x)) hp2) hp4).congr_deriv (by ring)

lemma hasDerivAt_psiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta' θ) (θ * chiTheta θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1θ.le
  unfold psiTheta' chiTheta
  have hfac : HasDerivAt (fun y : ℝ ↦ -(θ * y / (1 - θ))) (-(θ / (1 - θ))) x :=
    (hda_neg4 (((hda_id4 x).const_mul θ).div_const (1 - θ))).congr_deriv (by ring)
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp1 : HasDerivAt (fun y : ℝ ↦ θ * y) θ x :=
    ((hda_id4 x).const_mul θ).congr_deriv (by ring)
  have hp3 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 2) * (y ^ 3 - 3 * y))
      ((3 / 2) * θ ^ 2 * (x ^ 2 - 1)) x :=
    ((hda_sub4 (hda_pow4 3 x) ((hda_id4 x).const_mul 3)).const_mul (θ ^ 2 / 2)).congr_deriv
      (by push_cast; ring)
  refine (hda_sub4 (hda_add4 (hfac.mul hm) hp1) hp3).congr_deriv ?_
  unfold mehlerE
  rw [hs3]
  field_simp [h1θ.ne', hsq]
  ring

lemma hasDerivAt_chiTheta_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (chiTheta θ) (chiTheta' θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  unfold chiTheta chiTheta'
  have hp : HasDerivAt (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y ^ 2 / (1 - θ) - 1))
      ((1 / √(1 - θ) ^ 3) * (2 * θ * x / (1 - θ))) x :=
    ((hda_sub4 (((hda_pow4 2 x).const_mul θ).div_const (1 - θ))
      (hda_const4 1 x)).const_mul (1 / √(1 - θ) ^ 3)).congr_deriv (by push_cast; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg4 ((hda_pow4 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hquad : HasDerivAt (fun y : ℝ ↦ (3 / 2) * θ * (y ^ 2 - 1)) (3 * θ * x) x :=
    ((hda_sub4 (hda_pow4 2 x) (hda_const4 1 x)).const_mul ((3 / 2) * θ)).congr_deriv
      (by push_cast; ring)
  exact (hda_sub4 (hda_add4 (hp.mul he) (hda_const4 1 x)) hquad).congr_deriv
    (by field_simp [h1θ.ne']; ring)

lemma hasDerivAt_chiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (chiTheta' θ) (chiTheta'' θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows4 h1θ.le
  unfold chiTheta' chiTheta'' h4Hermite
  have hp : HasDerivAt
      (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)) * (3 - θ * y ^ 2 / (1 - θ)))
      ((1 / √(1 - θ) ^ 3) * (3 * θ / (1 - θ) - 3 * θ ^ 2 * x ^ 2 / (1 - θ) ^ 2)) x := by
    have hlin : HasDerivAt (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)))
        ((1 / √(1 - θ) ^ 3) * (θ / (1 - θ))) x :=
      ((((hda_id4 x).const_mul θ).div_const (1 - θ)).const_mul
        (1 / √(1 - θ) ^ 3)).congr_deriv (by ring)
    have hq : HasDerivAt (fun y : ℝ ↦ 3 - θ * y ^ 2 / (1 - θ))
        (-(2 * θ * x / (1 - θ))) x :=
      (hda_sub4 (hda_const4 3 x)
        (((hda_pow4 2 x).const_mul θ).div_const (1 - θ))).congr_deriv (by push_cast; ring)
    exact (hlin.mul hq).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg4 ((hda_pow4 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hl : HasDerivAt (fun y : ℝ ↦ 3 * θ * y) (3 * θ) x :=
    ((hda_id4 x).const_mul (3 * θ)).congr_deriv (by ring)
  refine (hda_sub4 (hp.mul he) hl).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  rw [hexp_eq, hs3, hs5]
  field_simp [h1θ.ne', hsq]
  ring

private lemma abs_pow_le_one_add_four4 (x : ℝ) :
    |x| ≤ 1 + x ^ 4 ∧ x ^ 2 ≤ 1 + x ^ 4 ∧ |x ^ 3| ≤ 2 * (1 + x ^ 4) := by
  have hx2 : x ^ 2 ≤ 1 + x ^ 4 := by nlinarith [sq_nonneg (x ^ 2 - 1)]
  have hx1 : |x| ≤ 1 + x ^ 4 := by
    rw [abs_le]; constructor <;> nlinarith [sq_nonneg (x - 1), sq_nonneg (x + 1), sq_nonneg (x ^ 2)]
  have hx3 : |x ^ 3| ≤ 2 * (1 + x ^ 4) := by
    rw [abs_pow]
    by_cases h1 : |x| ≤ 1
    · have hp : |x| ^ 3 ≤ 1 := pow_le_one₀ (abs_nonneg x) h1
      nlinarith [pow_nonneg (sq_nonneg x) 2]
    · have hp : |x| ^ 3 ≤ |x| ^ 4 := by nlinarith [pow_nonneg (abs_nonneg x) 3]
      have h4 : |x| ^ 4 = x ^ 4 := by
        calc |x| ^ 4 = (|x| ^ 2) ^ 2 := by ring
          _ = (x ^ 2) ^ 2 := by rw [sq_abs]
          _ = x ^ 4 := by ring
      nlinarith
  exact ⟨hx1, hx2, hx3⟩

lemma polyBoundC1_psiTheta {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (psiTheta θ) (psiTheta' θ) (20 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_psiTheta_x hθ1
  nonneg := by have : 0 < 1 - θ := sub_pos.2 hθ1; positivity
  bound x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hs_inv_le : 1 / √(1 - θ) ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) := by
        have h4 : √(1 - θ) ^ 4 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith
      exact one_div_le_one_div_of_le (by positivity) hp
    have he_le : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg hθ0 (sq_nonneg x))) (by positivity))
    have hm_le : |mehlerE θ x| ≤ 1 / √(1 - θ) ^ 5 := by
      unfold mehlerE
      rw [abs_of_pos (by positivity)]
      exact (mul_le_of_le_one_right (by positivity) he_le).trans hs_inv_le
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four4 x
    unfold psiTheta
    have htri : |mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)|
        ≤ |mehlerE θ x| + 1 + (1 / 2) * (x ^ 2 + 1) + (1 / 8) * (x ^ 4 + 6 * x ^ 2 + 3) := by
      have hθ_sq : θ ^ 2 ≤ 1 := by nlinarith
      rw [abs_le]
      constructor <;> nlinarith [le_abs_self (mehlerE θ x), neg_abs_le (mehlerE θ x),
        sq_nonneg x, pow_nonneg (sq_nonneg x) 2, mul_nonneg hθ0 (sq_nonneg x),
        mul_nonneg (sq_nonneg θ) (sq_nonneg x),
        mul_nonneg (sq_nonneg θ) (pow_nonneg (sq_nonneg x) 2)]
    calc |mehlerE θ x - 1 + (θ / 2) * (x ^ 2 - 1) - (θ ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3)|
        ≤ 1 / √(1 - θ) ^ 5 + 3 * (1 + x ^ 4) := by nlinarith
      _ ≤ (20 / √(1 - θ) ^ 5) * (1 + x ^ (2 * 2)) := by
          have : x ^ (2 * 2) = x ^ 4 := rfl
          rw [this]
          have : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
          rw [this]
          have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
          have h1_5 : 1 + x ^ 4 ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
            le_mul_of_one_le_left (by linarith) hs1_le
          nlinarith [mul_nonneg (by positivity : 0 ≤ 1 / √(1 - θ) ^ 5) hx4_nn]
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have he_le : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg hθ0 (sq_nonneg x))) (by positivity))
    have ht1 : |-(θ * x / (1 - θ)) * mehlerE θ x| ≤ |x| * (1 / √(1 - θ) ^ 5) := by
      unfold mehlerE
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1θ.le
      have heq : |-(θ * x / (1 - θ)) * ((1 / √(1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))))|
          = θ * |x| * (1 / √(1 - θ) ^ 3) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
        have he_pos : 0 < Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := Real.exp_pos _
        rw [abs_mul, abs_neg, abs_div, abs_mul, abs_of_nonneg hθ0, abs_of_pos h1θ,
          abs_of_pos (mul_pos (one_div_pos.2 hs_pos) he_pos), hs3]
        field_simp [h1θ.ne', hs_pos.ne']
      rw [heq]
      have hle1 : θ * |x| * (1 / √(1 - θ) ^ 3) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))
          ≤ 1 * |x| * (1 / √(1 - θ) ^ 3) * 1 := by
        have hp1 : θ * |x| ≤ 1 * |x| := mul_le_mul_of_nonneg_right hθ1.le (abs_nonneg x)
        have hp2 : θ * |x| * (1 / √(1 - θ) ^ 3) ≤ 1 * |x| * (1 / √(1 - θ) ^ 3) :=
          mul_le_mul_of_nonneg_right hp1 (by positivity)
        exact mul_le_mul hp2 he_le (Real.exp_pos _).le (by positivity)
      exact hle1.trans (by simpa using mul_le_mul_of_nonneg_left hs3_le (abs_nonneg x))
    obtain ⟨hx1, _, hx3⟩ := abs_pow_le_one_add_four4 x
    unfold psiTheta'
    have htri : |-(θ * x / (1 - θ)) * mehlerE θ x + θ * x - (θ ^ 2 / 2) * (x ^ 3 - 3 * x)|
        ≤ |-(θ * x / (1 - θ)) * mehlerE θ x| + |x| + (1 / 2) * (|x ^ 3| + 3 * |x|) := by
      have hθ_sq : θ ^ 2 ≤ 1 := by nlinarith
      have h1 : |θ * x| ≤ |x| := by
        rw [abs_mul, abs_of_nonneg hθ0]; exact mul_le_of_le_one_left (abs_nonneg x) hθ1.le
      have h2 : |(θ ^ 2 / 2) * (x ^ 3 - 3 * x)| ≤ (1 / 2) * (|x ^ 3| + 3 * |x|) := by
        rw [abs_mul, abs_of_nonneg (by positivity)]
        have hsub : |x ^ 3 - 3 * x| ≤ |x ^ 3| + 3 * |x| := by
          have hs0 := abs_sub_le (x ^ 3) 0 (3 * x)
          rw [sub_zero, zero_sub, abs_neg, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)] at hs0
          exact hs0
        exact mul_le_mul (by linarith) hsub (abs_nonneg _) (by norm_num)
      have hsA := abs_sub_le (-(θ * x / (1 - θ)) * mehlerE θ x + θ * x) 0
        ((θ ^ 2 / 2) * (x ^ 3 - 3 * x))
      rw [sub_zero, zero_sub, abs_neg] at hsA
      have hsB := abs_add_le (-(θ * x / (1 - θ)) * mehlerE θ x) (θ * x)
      linarith
    have h4 : |x| * (1 / √(1 - θ) ^ 5) ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) := by
      rw [mul_comm]; exact mul_le_mul_of_nonneg_left hx1 (by positivity)
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h20 : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h20]
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h1_5 : 1 + x ^ 4 ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
      le_mul_of_one_le_left (by linarith) hs1_le
    nlinarith [mul_nonneg (by positivity : 0 ≤ 1 / √(1 - θ) ^ 5) hx4_nn]

lemma abs_chiTheta_le_rough {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) (x : ℝ) :
    |chiTheta θ x| ≤ (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
  have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 3 :=
    one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
  set u := θ * x ^ 2 / (1 - θ)
  have hu : 0 ≤ u := by dsimp only [u]; positivity
  have hu_exp : |(u - 1) * Real.exp (-u / 2)| ≤ 3 := by
    have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
    have hm := mul_exp_neg_half_le4 hu
    have hexp : (u - 1) * Real.exp (-u / 2) = u * Real.exp (-u / 2) - Real.exp (-u / 2) := by ring
    rw [hexp, abs_le]; constructor <;> nlinarith [mul_nonneg hu he_nn]
  have he_eq : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) = Real.exp (-u / 2) := by
    dsimp only [u]; congr 1; field_simp [h1θ.ne']
  unfold chiTheta
  rw [he_eq]
  have ht1 : |(1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2)| ≤ 3 * (1 / √(1 - θ) ^ 3) := by
    rw [mul_assoc, abs_mul, abs_of_pos (by positivity), mul_comm]
    exact mul_le_mul_of_nonneg_right hu_exp (by positivity)
  have ht2 : |1 - (3 / 2) * θ * (x ^ 2 - 1)| ≤ 4 * (1 + x ^ 2) := by
    rw [abs_le]
    constructor <;> nlinarith [sq_nonneg x, mul_nonneg hθ0 (sq_nonneg x)]
  have hsum := abs_add_le ((1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2))
    (1 - (3 / 2) * θ * (x ^ 2 - 1))
  have hrew : (1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2) + 1 - (3 / 2) * θ * (x ^ 2 - 1)
      = (1 / √(1 - θ) ^ 3) * (u - 1) * Real.exp (-u / 2) + (1 - (3 / 2) * θ * (x ^ 2 - 1)) := by
    ring
  rw [hrew]
  have h7 : 7 / √(1 - θ) ^ 3 = 7 * (1 / √(1 - θ) ^ 3) := by ring
  rw [h7]
  nlinarith [sq_nonneg x, mul_le_mul_of_nonneg_right hs1_le (by positivity : 0 ≤ 1 + x ^ 2)]

lemma polyBoundC1_psiTheta' {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (psiTheta' θ) (fun x ↦ θ * chiTheta θ x) (20 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_psiTheta'_x hθ1
  nonneg := (polyBoundC1_psiTheta hθ0 hθ1).nonneg
  bound := (polyBoundC1_psiTheta hθ0 hθ1).bound'
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have hc := abs_chiTheta_le_rough hθ0 hθ1 x
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four4 x
    rw [abs_mul, abs_of_nonneg hθ0]
    have h1 : θ * |chiTheta θ x| ≤ (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) :=
      (mul_le_of_le_one_left (abs_nonneg _) hθ1.le).trans hc
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h7 : 7 / √(1 - θ) ^ 3 ≤ 7 * (1 / √(1 - θ) ^ 5) := by
      simpa [div_eq_mul_inv] using mul_le_mul_of_nonneg_left hs3_le (by norm_num : (0 : ℝ) ≤ 7)
    have h20 : 20 / √(1 - θ) ^ 5 = 20 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h20]
    have h14 : 1 + x ^ 2 ≤ 2 + x ^ 4 := by linarith
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h7' : (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) ≤ 7 * (1 / √(1 - θ) ^ 5) * (2 + x ^ 4) :=
      mul_le_mul h7 h14 (by positivity) (by positivity)
    nlinarith [mul_nonneg h5_nn hx4_nn]

lemma polyBoundC1_chiTheta {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (chiTheta θ) (chiTheta' θ) (30 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_chiTheta_x hθ1
  nonneg := by have : 0 < 1 - θ := sub_pos.2 hθ1; positivity
  bound x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs3_le : 1 / √(1 - θ) ^ 3 ≤ 1 / √(1 - θ) ^ 5 := by
      have hp : √(1 - θ) ^ 5 ≤ √(1 - θ) ^ 3 := by
        have h2 : √(1 - θ) ^ 2 ≤ 1 := pow_le_one₀ hs_pos.le hs_le1
        nlinarith [pow_pos hs_pos 3]
      exact one_div_le_one_div_of_le (by positivity) hp
    have hc := abs_chiTheta_le_rough hθ0 hθ1 x
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four4 x
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h7 : 7 / √(1 - θ) ^ 3 ≤ 7 * (1 / √(1 - θ) ^ 5) := by
      simpa [div_eq_mul_inv] using mul_le_mul_of_nonneg_left hs3_le (by norm_num : (0 : ℝ) ≤ 7)
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have h14 : 1 + x ^ 2 ≤ 2 + x ^ 4 := by linarith
    have h7' : (7 / √(1 - θ) ^ 3) * (1 + x ^ 2) ≤ 7 * (1 / √(1 - θ) ^ 5) * (2 + x ^ 4) :=
      mul_le_mul h7 h14 (by positivity) (by positivity)
    nlinarith [mul_nonneg h5_nn hx4_nn]
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    set u := θ * x ^ 2 / (1 - θ)
    have hu : 0 ≤ u := by dsimp only [u]; positivity
    have hu_exp : |(3 - u) * Real.exp (-u / 2)| ≤ 3 := by
      have he_le : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
      have he_nn : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
      have hm := mul_exp_neg_half_le4 hu
      have hexp : (3 - u) * Real.exp (-u / 2)
          = 3 * Real.exp (-u / 2) - u * Real.exp (-u / 2) := by ring
      rw [hexp, abs_le]; constructor <;> nlinarith [mul_nonneg hu he_nn]
    have he_eq : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [h1θ.ne']
    unfold chiTheta'
    rw [show θ * x ^ 2 / (1 - θ) = u from rfl, he_eq]
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows4 h1θ.le
    have ht1 : |(1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2)|
        ≤ 3 * |x| * (1 / √(1 - θ) ^ 5) := by
      have hrew : |(1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2)|
          = θ * |x| * (1 / √(1 - θ) ^ 5) * |(3 - u) * Real.exp (-u / 2)| := by
        have he_pos : 0 < Real.exp (-u / 2) := Real.exp_pos _
        rw [mul_assoc ((1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ))), abs_mul, abs_mul,
          abs_of_pos (one_div_pos.2 (pow_pos hs_pos 3)), abs_div, abs_mul,
          abs_of_nonneg hθ0, abs_of_pos h1θ, abs_mul, abs_of_pos he_pos, hs3, hs5]
        field_simp [h1θ.ne', hs_pos.ne']
      rw [hrew]
      have hp1 : θ * |x| * (1 / √(1 - θ) ^ 5) ≤ 1 * |x| * (1 / √(1 - θ) ^ 5) :=
        mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_right hθ1.le (abs_nonneg x)) (by positivity)
      calc θ * |x| * (1 / √(1 - θ) ^ 5) * |(3 - u) * Real.exp (-u / 2)|
          ≤ (1 * |x| * (1 / √(1 - θ) ^ 5)) * 3 :=
            mul_le_mul hp1 hu_exp (abs_nonneg _) (by positivity)
        _ = 3 * |x| * (1 / √(1 - θ) ^ 5) := by ring
    have ht2 : |3 * θ * x| ≤ 3 * |x| := by
      rw [abs_mul, abs_mul, abs_of_pos (by norm_num), abs_of_nonneg hθ0]
      nlinarith [abs_nonneg x]
    obtain ⟨hx1, _, _⟩ := abs_pow_le_one_add_four4 x
    have hsub := abs_sub_le ((1 / √(1 - θ) ^ 3) * (θ * x / (1 - θ)) * (3 - u) * Real.exp (-u / 2))
      0 (3 * θ * x)
    rw [sub_zero, zero_sub, abs_neg] at hsub
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have hx_5 : |x| * (1 / √(1 - θ) ^ 5) ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) := by
      rw [mul_comm]; exact mul_le_mul_of_nonneg_left hx1 h5_nn
    have hx_1 : |x| ≤ (1 / √(1 - θ) ^ 5) * (1 + x ^ 4) :=
      hx1.trans (le_mul_of_one_le_left (by positivity) hs1_le)
    linarith [mul_nonneg h5_nn hx4_nn]

lemma polyBoundC1_chiTheta' {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ < 1) :
    PolyBoundC1 (chiTheta' θ) (chiTheta'' θ) (30 / √(1 - θ) ^ 5) 2 where
  deriv := hasDerivAt_chiTheta'_x hθ1
  nonneg := (polyBoundC1_chiTheta hθ0 hθ1).nonneg
  bound := (polyBoundC1_chiTheta hθ0 hθ1).bound'
  bound' x := by
    have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
    have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
    have hs_le1 : √(1 - θ) ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    have hs1_le : 1 ≤ 1 / √(1 - θ) ^ 5 :=
      one_le_one_div (by positivity) (pow_le_one₀ hs_pos.le hs_le1)
    have hh4 := abs_h4Hermite_le (by positivity : 0 ≤ θ * x ^ 2 / (1 - θ))
    unfold chiTheta''
    rw [abs_mul, abs_of_nonneg hθ0]
    have h1 : |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3|
        ≤ 26 * (1 / √(1 - θ) ^ 5) := by
      have ha : |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ))|
          ≤ 23 * (1 / √(1 - θ) ^ 5) := by
        rw [abs_mul, abs_of_pos (by positivity), mul_comm]
        exact mul_le_mul_of_nonneg_right hh4 (by positivity)
      have hsub := abs_sub_le ((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ))) 0 3
      rw [sub_zero, zero_sub, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 3)] at hsub
      linarith
    have h2 : θ * |(1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3|
        ≤ 26 * (1 / √(1 - θ) ^ 5) :=
      (mul_le_of_le_one_left (abs_nonneg _) hθ1.le).trans h1
    have : x ^ (2 * 2) = x ^ 4 := rfl
    rw [this]
    have h30 : 30 / √(1 - θ) ^ 5 = 30 * (1 / √(1 - θ) ^ 5) := by ring
    rw [h30]
    have h5_nn : 0 ≤ 1 / √(1 - θ) ^ 5 := by positivity
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    nlinarith [mul_nonneg h5_nn hx4_nn]

lemma hasDerivAt_mehlerE_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ mehlerE t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, _, _, _, _, _, _⟩ := sqrt_pows4 h1θ.le
  unfold mehlerE
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub4 (hda_const4 1 θ) (hda_id4 θ)).congr_deriv (by ring)
  have hinv_s : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t)) (1 / (2 * (1 - θ) * √(1 - θ))) θ := by
    refine ((hda_const4 1 θ).div (hd1.sqrt h1θ.ne') hs_pos.ne').congr_deriv ?_
    simp only [zero_mul, zero_sub, one_mul]
    rw [hs2]
    field_simp [hs_pos.ne', h1θ.ne']
  have hquot : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2) / (2 * (1 - t)))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg4 ((hda_id4 θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).congr_deriv (by field_simp [h1θ.ne']; ring)
  exact (hinv_s.mul hquot.exp).congr_deriv (by field_simp [hs_pos.ne', h1θ.ne']; ring)

lemma hasDerivAt_psiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ psiTheta t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x
        + (1 / 2) * (x ^ 2 - 1) - (θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ := by
  unfold psiTheta
  have hm := hasDerivAt_mehlerE_theta hθ1 x
  have hp1 : HasDerivAt (fun t : ℝ ↦ (t / 2) * (x ^ 2 - 1)) ((1 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id4 θ).div_const 2).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  have hp2 : HasDerivAt (fun t : ℝ ↦ (t ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3))
      ((θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ :=
    (((hda_pow4 2 θ).div_const 8).mul_const (x ^ 4 - 6 * x ^ 2 + 3)).congr_deriv
      (by push_cast; ring)
  exact (hda_sub4 (hda_add4 (hda_sub4 hm (hda_const4 1 θ)) hp1) hp2).congr_deriv (by ring)

lemma hasDerivAt_chiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ chiTheta t x)
      (-(1 / 2) * (((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3)
        - x ^ 2 * ((1 / √(1 - θ) ^ 5) * (3 - θ * x ^ 2 / (1 - θ))
            * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) - 3))) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, hs3, _, hs5, hs6, _, _⟩ := sqrt_pows4 h1θ.le
  unfold chiTheta h4Hermite
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub4 (hda_const4 1 θ) (hda_id4 θ)).congr_deriv (by ring)
  have hs3_d : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t) ^ 3)
      (3 / (2 * √(1 - θ) ^ 5)) θ := by
    have hp3 := (hd1.sqrt h1θ.ne').pow 3
    refine ((hda_const4 1 θ).div hp3 (pow_ne_zero 3 hs_pos.ne')).congr_deriv ?_
    simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
    rw [show (3 - 1 : ℕ) = 2 from rfl, show (√(1 - θ) ^ 3) ^ 2 = √(1 - θ) ^ 6 by ring,
      hs2, hs5, hs6]
    push_cast
    field_simp [hs_pos.ne', h1θ.ne']
  have hu_d : HasDerivAt (fun t : ℝ ↦ t * x ^ 2 / (1 - t) - 1)
      (x ^ 2 / (1 - θ) ^ 2) θ := by
    have hq := ((hda_id4 θ).mul_const (x ^ 2)).div hd1 h1θ.ne'
    exact (hda_sub4 hq (hda_const4 1 θ)).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he_d : HasDerivAt (fun t : ℝ ↦ Real.exp (-(t * x ^ 2) / (2 * (1 - t))))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg4 ((hda_id4 θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).exp.congr_deriv
      (by simp only [Pi.div_apply]; field_simp [h1θ.ne']; ring)
  have hlin : HasDerivAt (fun t : ℝ ↦ (3 / 2) * t * (x ^ 2 - 1))
      ((3 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id4 θ).const_mul (3 / 2)).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  refine (hda_sub4 (hda_add4 ((hs3_d.mul hu_d).mul he_d) (hda_const4 1 θ)) hlin).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  simp only [Pi.mul_apply]
  rw [hexp_eq, hs3, hs5]
  field_simp [hs_pos.ne', h1θ.ne']
  ring

lemma abs_chiTheta_le_small {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ_half : θ ≤ 1 / 2) (x : ℝ) :
    |chiTheta θ x| ≤ 1800 * θ ^ 2 * (1 + x ^ 4) := by
  have hs_bound : ∀ t : ℝ, 0 ≤ t → t ≤ 1 / 2 →
      1 / √(1 - t) ^ 5 ≤ 32 ∧ |1 / √(1 - t) ^ 5 - 1| ≤ 320 * t := fun t ht0 ht_half ↦ by
    have hquarter : (1 / 2 : ℝ) ^ 2 ≤ 1 - t := by linarith
    have hs_ge : (1 / 2 : ℝ) ≤ √(1 - t) := by
      rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
      exact Real.sqrt_le_sqrt hquarter
    have hs5_ge : (1 / 32 : ℝ) ≤ √(1 - t) ^ 5 := by
      have : (1 / 32 : ℝ) = (1 / 2 : ℝ) ^ 5 := by norm_num
      rw [this]; exact pow_le_pow_left₀ (by norm_num) hs_ge 5
    have hle32 : 1 / √(1 - t) ^ 5 ≤ 32 := by
      have h1v : 0 < 1 - t := by linarith
      have hs5_pos : 0 < √(1 - t) ^ 5 := pow_pos (Real.sqrt_pos.2 h1v) 5
      rw [div_le_iff₀ hs5_pos]; linarith
    have hd_s5 : ∀ v ∈ Set.Icc (0 : ℝ) t,
        HasDerivAt (fun w : ℝ ↦ 1 / √(1 - w) ^ 5) (5 / (2 * √(1 - v) ^ 7)) v := fun v hv ↦ by
      have hv1 : v < 1 := by linarith [hv.2]
      have h1v : 0 < 1 - v := sub_pos.2 hv1
      have hsv : 0 < √(1 - v) := Real.sqrt_pos.2 h1v
      obtain ⟨hs2, _, hs4, _, _, hs7, hs8⟩ := sqrt_pows4 h1v.le
      have hd1 : HasDerivAt (fun w : ℝ ↦ 1 - w) (-1) v :=
        (hda_sub4 (hda_const4 1 v) (hda_id4 v)).congr_deriv (by ring)
      have hp5 := (hd1.sqrt h1v.ne').pow 5
      refine ((hda_const4 1 v).div hp5 (pow_ne_zero 5 hsv.ne')).congr_deriv ?_
      simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
      rw [show (5 - 1 : ℕ) = 4 from rfl,
        show (√(1 - v) ^ 5) ^ 2 = √(1 - v) ^ 8 * √(1 - v) ^ 2 by ring,
        hs4, hs7, hs8, hs2]
      push_cast
      field_simp [hsv.ne', h1v.ne']
    have hcont5 : ContinuousOn (fun v : ℝ ↦ 5 / (2 * √(1 - v) ^ 7)) (Set.Icc 0 t) := by
      refine ContinuousOn.div continuousOn_const
        (continuousOn_const.mul ((ContinuousOn.sqrt (by fun_prop)).pow 7)) fun v hv ↦ ?_
      have h1v : 0 < 1 - v := by linarith [hv.2]
      exact mul_ne_zero two_ne_zero (pow_ne_zero 7 (Real.sqrt_pos.2 h1v).ne')
    have hftc5 := intervalIntegral.integral_eq_sub_of_hasDerivAt
      (a := 0) (b := t) (f := fun w : ℝ ↦ 1 / √(1 - w) ^ 5)
      (fun v hv ↦ by rw [Set.uIcc_of_le ht0] at hv; exact hd_s5 v hv)
      (hcont5.intervalIntegrable_of_Icc ht0)
    simp only [sub_zero, Real.sqrt_one, one_pow, div_one] at hftc5
    have hb5 : ∀ v ∈ Set.uIoc 0 t, ‖5 / (2 * √(1 - v) ^ 7)‖ ≤ 320 := fun v hv ↦ by
      rw [Set.uIoc_of_le ht0] at hv
      have hq_v : (1 / 2 : ℝ) ^ 2 ≤ 1 - v := by linarith [hv.2]
      have hsv : (1 / 2 : ℝ) ≤ √(1 - v) := by
        rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
        exact Real.sqrt_le_sqrt hq_v
      have hs7 : (1 / 128 : ℝ) ≤ √(1 - v) ^ 7 := by
        have : (1 / 128 : ℝ) = (1 / 2 : ℝ) ^ 7 := by norm_num
        rw [this]; exact pow_le_pow_left₀ (by norm_num) hsv 7
      rw [Real.norm_eq_abs, abs_of_pos (by positivity)]
      rw [div_le_iff₀ (by positivity)]
      linarith
    have hnorm5 := intervalIntegral.norm_integral_le_of_norm_le_const hb5
    rw [← hftc5]
    exact ⟨hle32, by simpa [Real.norm_eq_abs, sub_zero, abs_of_nonneg ht0] using hnorm5⟩
  let dChi (t : ℝ) : ℝ :=
    -(1 / 2) * (((1 / √(1 - t) ^ 5) * h4Hermite (t * x ^ 2 / (1 - t)) - 3)
      - x ^ 2 * ((1 / √(1 - t) ^ 5) * (3 - t * x ^ 2 / (1 - t))
          * Real.exp (-(t * x ^ 2) / (2 * (1 - t))) - 3))
  have hcont_d : ContinuousOn dChi (Set.Icc 0 θ) := by
    dsimp only [dChi, h4Hermite]
    refine continuousOn_const.mul (ContinuousOn.sub ?_ (continuousOn_const.mul ?_))
    · refine (ContinuousOn.mul ?_ ?_).sub continuousOn_const
      · refine ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
          fun t ht ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (by linarith [ht.2])).ne'
      · refine ContinuousOn.mul ?_ (ContinuousOn.rexp ?_)
        · have hu_c : ContinuousOn (fun t : ℝ ↦ t * x ^ 2 / (1 - t)) (Set.Icc 0 θ) :=
            ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]
          exact ((hu_c.pow 2).sub (continuousOn_const.mul hu_c)).add continuousOn_const
        · exact ContinuousOn.div (ContinuousOn.neg
            (ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]))
            continuousOn_const fun _ _ ↦ two_ne_zero
    · refine (ContinuousOn.mul (ContinuousOn.mul ?_ ?_) (ContinuousOn.rexp ?_)).sub
        continuousOn_const
      · refine ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
          fun t ht ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (by linarith [ht.2])).ne'
      · exact continuousOn_const.sub
          (ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2])
      · exact ContinuousOn.div (by fun_prop) (by fun_prop) fun t ht ↦ by linarith [ht.2]
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := θ)
    (f := fun t : ℝ ↦ chiTheta t x)
    (fun t ht ↦ by
      rw [Set.uIcc_of_le hθ0] at ht
      exact hasDerivAt_chiTheta_theta (by linarith [ht.2]) x)
    (hcont_d.intervalIntegrable_of_Icc hθ0)
  have hchi0 : chiTheta 0 x = 0 := by simp [chiTheta]
  rw [hchi0, sub_zero] at hftc
  rw [← hftc]
  have hb_d : ∀ t ∈ Set.uIoc 0 θ, ‖dChi t‖ ≤ 1800 * θ * (1 + x ^ 4) := fun t ht ↦ by
    rw [Set.uIoc_of_le hθ0] at ht
    have ht0 : 0 ≤ t := ht.1.le
    have ht_le : t ≤ θ := ht.2
    have ht_half : t ≤ 1 / 2 := ht_le.trans hθ_half
    obtain ⟨hs32, hs_diff⟩ := hs_bound t ht0 ht_half
    set u := t * x ^ 2 / (1 - t)
    have h1t_pos : 0 < 1 - t := by linarith
    have hs5_pos : 0 < 1 / √(1 - t) ^ 5 := one_div_pos.2 (pow_pos (Real.sqrt_pos.2 h1t_pos) 5)
    have hu0 : 0 ≤ u := by dsimp only [u]; positivity
    have hu_le : u ≤ 2 * t * x ^ 2 := by
      dsimp only [u]
      rw [div_le_iff₀ h1t_pos]
      nlinarith [mul_nonneg ht0 (sq_nonneg x)]
    have hh4_diff := abs_h4Hermite_sub_three_le hu0
    have h3_diff := abs_three_sub_exp_sub_three_le hu0
    have he_eq : Real.exp (-(t * x ^ 2) / (2 * (1 - t))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [h1t_pos.ne']
    have hp1 : |(1 / √(1 - t) ^ 5) * h4Hermite u - 3| ≤ 960 * t + 1408 * t * x ^ 2 := by
      have hsplit : (1 / √(1 - t) ^ 5) * h4Hermite u - 3
          = (1 / √(1 - t) ^ 5 - 1) * 3 + (1 / √(1 - t) ^ 5) * (h4Hermite u - 3) := by ring
      rw [hsplit]
      have ha : |(1 / √(1 - t) ^ 5 - 1) * 3| ≤ 960 * t := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]; linarith
      have hb : |(1 / √(1 - t) ^ 5) * (h4Hermite u - 3)| ≤ 32 * (22 * u) := by
        rw [abs_mul, abs_of_pos hs5_pos]
        exact mul_le_mul hs32 hh4_diff (abs_nonneg _) (by norm_num)
      linarith [abs_add_le ((1 / √(1 - t) ^ 5 - 1) * 3) ((1 / √(1 - t) ^ 5) * (h4Hermite u - 3))]
    have hp2 : |(1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3|
        ≤ 960 * t + 256 * t * x ^ 2 := by
      have hsplit : (1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3
          = (1 / √(1 - t) ^ 5 - 1) * 3
            + (1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3) := by ring
      rw [hsplit]
      have ha : |(1 / √(1 - t) ^ 5 - 1) * 3| ≤ 960 * t := by
        rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 3)]; linarith
      have hb : |(1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3)| ≤ 32 * (4 * u) := by
        rw [abs_mul, abs_of_pos hs5_pos]
        exact mul_le_mul hs32 h3_diff (abs_nonneg _) (by norm_num)
      linarith [abs_add_le ((1 / √(1 - t) ^ 5 - 1) * 3)
        ((1 / √(1 - t) ^ 5) * ((3 - u) * Real.exp (-u / 2) - 3))]
    rw [Real.norm_eq_abs]
    dsimp only [dChi]
    rw [show t * x ^ 2 / (1 - t) = u from rfl, he_eq, abs_mul, abs_neg,
      abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    have hsub := abs_sub_le ((1 / √(1 - t) ^ 5) * h4Hermite u - 3) 0
      (x ^ 2 * ((1 / √(1 - t) ^ 5) * (3 - u) * Real.exp (-u / 2) - 3))
    rw [sub_zero, zero_sub, abs_neg, abs_mul, abs_of_nonneg (sq_nonneg x)] at hsub
    have hx2_mul := mul_le_mul_of_nonneg_left hp2 (sq_nonneg x)
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four4 x
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have ht_x2 : t * x ^ 2 ≤ θ * x ^ 2 := mul_le_mul_of_nonneg_right ht_le (sq_nonneg x)
    have ht_x4 : t * x ^ 4 ≤ θ * x ^ 4 := mul_le_mul_of_nonneg_right ht_le hx4_nn
    nlinarith [mul_nonneg hθ0 hx4_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb_d
  have hnorm' : |∫ t in (0 : ℝ)..θ, dChi t| ≤ 1800 * θ * (1 + x ^ 4) * |θ| := by
    simpa [Real.norm_eq_abs, sub_zero] using hnorm
  exact hnorm'.trans_eq (by rw [abs_of_nonneg hθ0]; ring)

lemma abs_psiTheta_le_small {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ_half : θ ≤ 1 / 2) (x : ℝ) :
    |psiTheta θ x| ≤ 4500 * θ ^ 3 * (1 + x ^ 6) := by
  have hθ1 : θ < 1 := by linarith
  have hpsi0 : |psiTheta θ 0| ≤ 900 * θ ^ 3 := by
    let g0 (t : ℝ) : ℝ := psiTheta t 0
    let g0' (t : ℝ) : ℝ := (1 / (2 * (1 - t))) * mehlerE t 0 - 1 / 2 - (3 / 4) * t
    have hd_g0 : ∀ t ∈ Set.Icc (0 : ℝ) θ, HasDerivAt g0 (g0' t) t := fun t ht ↦ by
      refine (hasDerivAt_psiTheta_theta (by linarith [ht.2]) 0).congr_deriv ?_
      dsimp only [g0']; ring
    have hg0'_eq : ∀ t : ℝ, t < 1 → g0' t = -(1 / 2) * chiTheta t 0 := fun t ht1 ↦ by
      have h1t : 0 < 1 - t := sub_pos.2 ht1
      have hs_pos : 0 < √(1 - t) := Real.sqrt_pos.2 h1t
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1t.le
      dsimp only [g0', mehlerE, chiTheta]
      simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one, zero_sub]
      rw [hs3]
      field_simp [h1t.ne', hs_pos.ne']
      ring
    have hcont_g0' : ContinuousOn g0' (Set.Icc 0 θ) := by
      dsimp only [g0', mehlerE]
      refine ((ContinuousOn.div continuousOn_const (by fun_prop) fun t ht ↦ by linarith [ht.2]).mul
        (ContinuousOn.mul (ContinuousOn.div continuousOn_const
          (ContinuousOn.sqrt (by fun_prop)) fun t ht ↦
            (Real.sqrt_pos.2 (by linarith [ht.2])).ne')
          (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
            fun t ht ↦ by linarith [ht.2])))).sub continuousOn_const |>.sub (by fun_prop)
    have hftc0 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := θ) (f := g0)
      (fun t ht ↦ by rw [Set.uIcc_of_le hθ0] at ht; exact hd_g0 t ht)
      (hcont_g0'.intervalIntegrable_of_Icc hθ0)
    have hg0_zero : g0 0 = 0 := by simp [g0, psiTheta, mehlerE]
    rw [hg0_zero, sub_zero] at hftc0
    change |g0 θ| ≤ 900 * θ ^ 3
    rw [← hftc0]
    have hb0 : ∀ t ∈ Set.uIoc 0 θ, ‖g0' t‖ ≤ 900 * θ ^ 2 := fun t ht ↦ by
      rw [Set.uIoc_of_le hθ0] at ht
      have ht0 : 0 ≤ t := ht.1.le
      have ht_le : t ≤ θ := ht.2
      rw [hg0'_eq t (by linarith), Real.norm_eq_abs, abs_mul, abs_neg,
        abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
      have hc := abs_chiTheta_le_small ht0 (ht_le.trans hθ_half) 0
      simp only [zero_pow (by decide : 4 ≠ 0), add_zero, mul_one] at hc
      have ht2 : t ^ 2 ≤ θ ^ 2 := pow_le_pow_left₀ ht0 ht_le 2
      linarith
    have hnorm0 := intervalIntegral.norm_integral_le_of_norm_le_const hb0
    have hnorm0' : |∫ t in (0 : ℝ)..θ, g0' t| ≤ 900 * θ ^ 2 * |θ| := by
      simpa [Real.norm_eq_abs, sub_zero] using hnorm0
    exact hnorm0'.trans_eq (by rw [abs_of_nonneg hθ0]; ring)
  suffices hnonneg : ∀ y : ℝ, 0 ≤ y → |psiTheta θ y| ≤ 4500 * θ ^ 3 * (1 + y ^ 6) by
    rcases le_total 0 x with hx | hx
    · exact hnonneg x hx
    · have heven : psiTheta θ (-x) = psiTheta θ x := by
        unfold psiTheta mehlerE
        have h4 : (-x) ^ 4 = x ^ 4 := by ring
        rw [neg_sq, h4]
      have hpow6 : (-x) ^ 6 = x ^ 6 := by ring
      simpa only [heven, hpow6] using hnonneg (-x) (neg_nonneg.2 hx)
  intro y hy0
  have hpsi'_le : ∀ u : ℝ, 0 ≤ u → |psiTheta' θ u| ≤ 1800 * θ ^ 3 * u * (1 + u ^ 4) :=
      fun u hu0 ↦ by
    have hcont_c : Continuous (fun t : ℝ ↦ θ * chiTheta θ t) :=
      continuous_const.mul
        (continuous_iff_continuousAt.2 fun t ↦ (hasDerivAt_chiTheta_x hθ1 t).continuousAt)
    have hftc1 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := u)
      (f := psiTheta' θ) (fun t _ ↦ hasDerivAt_psiTheta'_x hθ1 t) (hcont_c.intervalIntegrable 0 u)
    have hp0 : psiTheta' θ 0 = 0 := by unfold psiTheta'; ring
    rw [hp0, sub_zero] at hftc1
    rw [← hftc1]
    have hb1 : ∀ t ∈ Set.uIoc 0 u, ‖θ * chiTheta θ t‖ ≤ 1800 * θ ^ 3 * (1 + u ^ 4) :=
        fun t ht ↦ by
      rw [Set.uIoc_of_le hu0] at ht
      rw [Real.norm_eq_abs, abs_mul, abs_of_nonneg hθ0]
      have hc := abs_chiTheta_le_small hθ0 hθ_half t
      have ht4 : t ^ 4 ≤ u ^ 4 := pow_le_pow_left₀ ht.1.le ht.2 4
      have hc' : |chiTheta θ t| ≤ 1800 * θ ^ 2 * (1 + u ^ 4) :=
        hc.trans (mul_le_mul_of_nonneg_left (by linarith) (by positivity))
      calc θ * |chiTheta θ t| ≤ θ * (1800 * θ ^ 2 * (1 + u ^ 4)) :=
            mul_le_mul_of_nonneg_left hc' hθ0
        _ = 1800 * θ ^ 3 * (1 + u ^ 4) := by ring
    have hnorm1 := intervalIntegral.norm_integral_le_of_norm_le_const hb1
    rw [Real.norm_eq_abs, sub_zero, abs_of_nonneg hu0] at hnorm1
    exact hnorm1.trans_eq (by ring)
  have hcont_p' : Continuous (psiTheta' θ) :=
    continuous_iff_continuousAt.2 fun t ↦ (hasDerivAt_psiTheta'_x hθ1 t).continuousAt
  have hftc2 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := y)
    (f := psiTheta θ) (fun t _ ↦ hasDerivAt_psiTheta_x hθ1 t) (hcont_p'.intervalIntegrable 0 y)
  have hb2 : ∀ u ∈ Set.uIoc 0 y, ‖psiTheta' θ u‖ ≤ 1800 * θ ^ 3 * y * (1 + y ^ 4) := fun u hu ↦ by
    rw [Set.uIoc_of_le hy0] at hu
    rw [Real.norm_eq_abs]
    have hu_b := hpsi'_le u hu.1.le
    have hu4 : u ^ 4 ≤ y ^ 4 := pow_le_pow_left₀ hu.1.le hu.2 4
    calc |psiTheta' θ u| ≤ 1800 * θ ^ 3 * u * (1 + u ^ 4) := hu_b
      _ ≤ 1800 * θ ^ 3 * y * (1 + y ^ 4) := by
        have h1 : 1800 * θ ^ 3 * u ≤ 1800 * θ ^ 3 * y :=
          mul_le_mul_of_nonneg_left hu.2 (by positivity)
        exact mul_le_mul h1 (by linarith) (by positivity) (by positivity)
  have hnorm2 := intervalIntegral.norm_integral_le_of_norm_le_const hb2
  rw [hftc2, Real.norm_eq_abs, sub_zero, abs_of_nonneg hy0] at hnorm2
  have hsub := abs_sub_le (psiTheta θ y) (psiTheta θ 0) 0
  simp only [sub_zero] at hsub
  have hy2_le : y ^ 2 ≤ 1 + y ^ 6 := by
    by_cases h1 : y ≤ 1
    · have : y ^ 2 ≤ 1 := pow_le_one₀ hy0 h1
      nlinarith [pow_nonneg hy0 6]
    · have : y ^ 2 ≤ y ^ 6 := by
        have hy2 : 1 ≤ y ^ 2 := by nlinarith
        nlinarith [sq_nonneg (y ^ 2 - 1), pow_nonneg hy0 2]
      linarith
  have hθ3_nn : 0 ≤ θ ^ 3 := pow_nonneg hθ0 3
  have hmul_y2 := mul_le_mul_of_nonneg_left hy2_le hθ3_nn
  nlinarith [mul_nonneg hθ3_nn (pow_nonneg hy0 6)]

/-- First-step OU resolvent multiplier `M_k(z) = -(4 / (k + 8)) (z^{-(k + 8)} - 1)`. -/
def multM4 (k : ℕ) (z : ℝ) : ℝ :=
  -(4 / ((k : ℝ) + 8)) * (1 / z ^ (k + 8) - 1)

/-- Two-step OU resolvent weight `W_{k/4, ℓ/4}(z⁸)`. -/
def multW4 (k l : ℕ) (z : ℝ) : ℝ :=
  (16 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((1 / z ^ (l + 16) - 1) / ((l : ℝ) + 16) - (1 / z ^ (k + 8) - 1) / ((k : ℝ) + 8))

/-- Second-step OU resolvent multiplier `Q_{k,ℓ}(z) = -z⁸ W_{k/4, ℓ/4}(z⁸)`. -/
def multQ4 (k l : ℕ) (z : ℝ) : ℝ :=
  -z ^ 8 * multW4 k l z

/-- Combined `z`-derivative identity for `2 z⁸ M_k(z) ψ_{z⁸}(x)` on `z ∈ (0, 1)`. -/
lemma hasDerivAt_multM4_psi (k : ℕ) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ 8 * multM4 k u * psiTheta (u ^ 8) x)
      (8 * z ^ 7 * psiTheta (z ^ 8) x
        - 8 * z ^ 7 * multM4 k z
            * (z ^ 8 * chiTheta (z ^ 8) x - x * psiTheta' (z ^ 8) x
                + ((k : ℝ) / 4) * psiTheta (z ^ 8) x)) z := by
  have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have h1z : 0 < 1 - z ^ 8 := sub_pos.2 hz8_lt1
  have hs_pos : 0 < √(1 - z ^ 8) := Real.sqrt_pos.2 h1z
  obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1z.le
  have hk8 : ((k : ℝ) + 8) ≠ 0 := by positivity
  let Ak (u : ℝ) : ℝ := -(8 / ((k : ℝ) + 8)) * (1 / u ^ k - u ^ 8)
  have hAk_eq : ∀ᶠ u in nhds z, 2 * u ^ 8 * multM4 k u = Ak u := by
    filter_upwards [Ioi_mem_nhds hz0] with u hu
    have hu0 : u ≠ 0 := (Set.mem_Ioi.1 hu).ne'
    dsimp only [Ak, multM4]
    rw [pow_add]
    field_simp [hu0, hk8]; ring
  have hd_Ak : HasDerivAt Ak ((8 / ((k : ℝ) + 8)) * ((k : ℝ) / z ^ (k + 1) + 8 * z ^ 7)) z := by
    dsimp only [Ak]
    have hp_inv : HasDerivAt (fun u : ℝ ↦ 1 / u ^ k) (-(k : ℝ) / z ^ (k + 1)) z := by
      refine ((hda_const4 1 z).div
        (hda_pow4 k z) (pow_ne_zero k hz0.ne')).congr_deriv ?_
      rcases k with _ | k'
      · simp
      · simp only [Nat.add_sub_cancel, pow_succ]; field_simp [hz0.ne']; ring
    have hd_sub := hda_sub4 hp_inv (hda_pow4 8 z)
    exact (hd_sub.const_mul (-(8 / ((k : ℝ) + 8)))).congr_deriv (by push_cast; ring)
  have hd_A : HasDerivAt (fun u ↦ 2 * u ^ 8 * multM4 k u)
      ((8 / ((k : ℝ) + 8)) * ((k : ℝ) / z ^ (k + 1) + 8 * z ^ 7)) z :=
    hd_Ak.congr_of_eventuallyEq hAk_eq
  have hd_psi_z : HasDerivAt (fun u ↦ psiTheta (u ^ 8) x)
      (8 * z ^ 7 * ((1 / (2 * (1 - z ^ 8)) - x ^ 2 / (2 * (1 - z ^ 8) ^ 2)) * mehlerE (z ^ 8) x
        + (1 / 2) * (x ^ 2 - 1) - (z ^ 8 / 4) * (x ^ 4 - 6 * x ^ 2 + 3))) z :=
    hda_comp_pow8 (hasDerivAt_psiTheta_theta hz8_lt1 x)
  have hpde : -2 * z ^ 8
        * ((1 / (2 * (1 - z ^ 8)) - x ^ 2 / (2 * (1 - z ^ 8) ^ 2)) * mehlerE (z ^ 8) x
          + (1 / 2) * (x ^ 2 - 1) - (z ^ 8 / 4) * (x ^ 4 - 6 * x ^ 2 + 3))
      = z ^ 8 * chiTheta (z ^ 8) x - x * psiTheta' (z ^ 8) x := by
    unfold chiTheta psiTheta' mehlerE
    rw [hs3]
    field_simp [h1z.ne', hs_pos.ne']
    ring
  have hode : (8 / ((k : ℝ) + 8)) * ((k : ℝ) / z ^ (k + 1) + 8 * z ^ 7)
      + 2 * (k : ℝ) * z ^ 7 * multM4 k z = 8 * z ^ 7 := by
    unfold multM4
    rw [pow_add, pow_add]
    field_simp [hz0.ne', hk8]; ring
  refine (hd_A.mul hd_psi_z).congr_deriv ?_
  calc (8 / ((k : ℝ) + 8)) * ((k : ℝ) / z ^ (k + 1) + 8 * z ^ 7) * psiTheta (z ^ 8) x
        + 2 * z ^ 8 * multM4 k z
          * (8 * z ^ 7
            * ((1 / (2 * (1 - z ^ 8)) - x ^ 2 / (2 * (1 - z ^ 8) ^ 2)) * mehlerE (z ^ 8) x
              + (1 / 2) * (x ^ 2 - 1) - (z ^ 8 / 4) * (x ^ 4 - 6 * x ^ 2 + 3)))
      = ((8 / ((k : ℝ) + 8)) * ((k : ℝ) / z ^ (k + 1) + 8 * z ^ 7)
          + 2 * (k : ℝ) * z ^ 7 * multM4 k z) * psiTheta (z ^ 8) x
        - 8 * z ^ 7 * multM4 k z
          * ((-2 * z ^ 8
              * ((1 / (2 * (1 - z ^ 8)) - x ^ 2 / (2 * (1 - z ^ 8) ^ 2)) * mehlerE (z ^ 8) x
                + (1 / 2) * (x ^ 2 - 1) - (z ^ 8 / 4) * (x ^ 4 - 6 * x ^ 2 + 3)))
              + ((k : ℝ) / 4) * psiTheta (z ^ 8) x) := by ring
    _ = 8 * z ^ 7 * psiTheta (z ^ 8) x
        - 8 * z ^ 7 * multM4 k z
          * (z ^ 8 * chiTheta (z ^ 8) x - x * psiTheta' (z ^ 8) x
              + ((k : ℝ) / 4) * psiTheta (z ^ 8) x) := by
        rw [hode, hpde]

/-- Combined `z`-derivative identity for `2 z⁸ Q_{k,ℓ}(z) χ_{z⁸}(x)` on `z ∈ (0, 1)`. -/
lemma hasDerivAt_multQ4_chi {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ 8 * multQ4 k l u * chiTheta (u ^ 8) x)
      (8 * z ^ 7 * (-z ^ 8 * multM4 k z) * chiTheta (z ^ 8) x
        - 8 * z ^ 7 * multQ4 k l z
            * (chiTheta'' (z ^ 8) x - x * chiTheta' (z ^ 8) x
                + ((l : ℝ) / 4) * chiTheta (z ^ 8) x)) z := by
  have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have hkl_pos : (0 : ℝ) < (l : ℝ) + 8 - (k : ℝ) := by
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  have hl16 : ((l : ℝ) + 16) ≠ 0 := by positivity
  let Bkl (u : ℝ) : ℝ := -(32 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((1 / u ^ l - u ^ 16) / ((l : ℝ) + 16) - (u ^ (8 - k) - u ^ 16) / ((k : ℝ) + 8))
  have hB_eq : ∀ᶠ u in nhds z, 2 * u ^ 8 * multQ4 k l u = Bkl u := by
    filter_upwards [Ioi_mem_nhds hz0] with u hu
    have hu0 : u ≠ 0 := (Set.mem_Ioi.1 hu).ne'
    dsimp only [Bkl, multQ4, multW4]
    rw [pow_add u l 16]
    rcases hk with rfl | rfl | rfl <;> (norm_num; field_simp [hu0, hkl_pos.ne', hl16]; ring)
  have hd_inv_l : HasDerivAt (fun u : ℝ ↦ 1 / u ^ l) (-(l : ℝ) / z ^ (l + 1)) z := by
    refine ((hda_const4 1 z).div (hda_pow4 l z)
      (pow_ne_zero l hz0.ne')).congr_deriv ?_
    rcases l with _ | l'
    · simp
    · simp only [Nat.add_sub_cancel, pow_succ]; field_simp [hz0.ne']; ring
  have hd_8k : HasDerivAt (fun u : ℝ ↦ u ^ (8 - k)) ((8 - (k : ℝ)) * z ^ (7 - k)) z := by
    rcases hk with rfl | rfl | rfl
    · exact (hda_pow4 6 z).congr_deriv (by norm_num)
    · exact (hda_pow4 4 z).congr_deriv (by norm_num)
    · exact (hda_pow4 2 z).congr_deriv (by norm_num)
  have hd_Bkl : HasDerivAt Bkl
      (-(32 / ((l : ℝ) + 8 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 16 * z ^ 15) / ((l : ℝ) + 16)
          - ((8 - (k : ℝ)) * z ^ (7 - k) - 16 * z ^ 15) / ((k : ℝ) + 8))) z := by
    dsimp only [Bkl]
    have ht1 := (hda_sub4 hd_inv_l (hda_pow4 16 z)).div_const ((l : ℝ) + 16)
    have ht2 := (hda_sub4 hd_8k (hda_pow4 16 z)).div_const ((k : ℝ) + 8)
    exact ((hda_sub4 ht1 ht2).const_mul
      (-(32 / ((l : ℝ) + 8 - (k : ℝ))))).congr_deriv (by push_cast; ring)
  have hd_B : HasDerivAt (fun u ↦ 2 * u ^ 8 * multQ4 k l u)
      (-(32 / ((l : ℝ) + 8 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 16 * z ^ 15) / ((l : ℝ) + 16)
          - ((8 - (k : ℝ)) * z ^ (7 - k) - 16 * z ^ 15) / ((k : ℝ) + 8))) z :=
    hd_Bkl.congr_of_eventuallyEq hB_eq
  have hd_chi_z : HasDerivAt (fun u ↦ chiTheta (u ^ 8) x)
      (8 * z ^ 7 * (-(1 / 2)
        * (((1 / √(1 - z ^ 8) ^ 5) * h4Hermite (z ^ 8 * x ^ 2 / (1 - z ^ 8)) - 3)
          - x ^ 2 * ((1 / √(1 - z ^ 8) ^ 5) * (3 - z ^ 8 * x ^ 2 / (1 - z ^ 8))
            * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) - 3)))) z :=
    hda_comp_pow8 (hasDerivAt_chiTheta_theta hz8_lt1 x)
  have hpde : -2 * z ^ 8
        * (-(1 / 2) * (((1 / √(1 - z ^ 8) ^ 5) * h4Hermite (z ^ 8 * x ^ 2 / (1 - z ^ 8)) - 3)
          - x ^ 2 * ((1 / √(1 - z ^ 8) ^ 5) * (3 - z ^ 8 * x ^ 2 / (1 - z ^ 8))
              * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) - 3)))
      = chiTheta'' (z ^ 8) x - x * chiTheta' (z ^ 8) x := by
    have h1z : 0 < 1 - z ^ 8 := sub_pos.2 hz8_lt1
    have hs_pos : 0 < √(1 - z ^ 8) := Real.sqrt_pos.2 h1z
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows4 h1z.le
    unfold chiTheta'' chiTheta'
    rw [hs3, hs5]
    field_simp [h1z.ne', hs_pos.ne']
  have hode : -(32 / ((l : ℝ) + 8 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 16 * z ^ 15) / ((l : ℝ) + 16)
          - ((8 - (k : ℝ)) * z ^ (7 - k) - 16 * z ^ 15) / ((k : ℝ) + 8))
      + 2 * (l : ℝ) * z ^ 7 * multQ4 k l z
      = 8 * z ^ 7 * (-z ^ 8 * multM4 k z) := by
    unfold multQ4 multW4 multM4
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (norm_num; field_simp [hz0.ne']; ring)
  refine (hd_B.mul hd_chi_z).congr_deriv ?_
  set dB_val := -(32 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((-(l : ℝ) / z ^ (l + 1) - 16 * z ^ 15) / ((l : ℝ) + 16)
      - ((8 - (k : ℝ)) * z ^ (7 - k) - 16 * z ^ 15) / ((k : ℝ) + 8))
  set dTh_val := -(1 / 2)
    * (((1 / √(1 - z ^ 8) ^ 5) * h4Hermite (z ^ 8 * x ^ 2 / (1 - z ^ 8)) - 3)
      - x ^ 2 * ((1 / √(1 - z ^ 8) ^ 5) * (3 - z ^ 8 * x ^ 2 / (1 - z ^ 8))
          * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) - 3))
  calc dB_val * chiTheta (z ^ 8) x + 2 * z ^ 8 * multQ4 k l z * (8 * z ^ 7 * dTh_val)
      = (dB_val + 2 * (l : ℝ) * z ^ 7 * multQ4 k l z) * chiTheta (z ^ 8) x
        - 8 * z ^ 7 * multQ4 k l z
          * ((-2 * z ^ 8 * dTh_val) + ((l : ℝ) / 4) * chiTheta (z ^ 8) x) := by
        ring
    _ = 8 * z ^ 7 * (-z ^ 8 * multM4 k z) * chiTheta (z ^ 8) x
        - 8 * z ^ 7 * multQ4 k l z
          * (chiTheta'' (z ^ 8) x - x * chiTheta' (z ^ 8) x
              + ((l : ℝ) / 4) * chiTheta (z ^ 8) x) := by
        rw [hode, hpde]

/-- Second-order Taylor bound at `z = 1`: if `f 1 = f' 1 = 0` and `|f'' t| ≤ M` on `[1/2, 1]`,
then `|f z| ≤ M * (1 - z)²` for all `z ∈ [1/2, 1]`. -/
lemma abs_le_sq_one_sub_of_deriv2_4 {f f' f'' : ℝ → ℝ} {M : ℝ}
    (hM : 0 ≤ M) (hf1 : f 1 = 0) (hf'1 : f' 1 = 0)
    (hd1 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, HasDerivAt f (f' t) t)
    (hd2 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, HasDerivAt f' (f'' t) t)
    (hcont2 : ContinuousOn f'' (Set.Icc (1 / 2 : ℝ) 1))
    (hb2 : ∀ t ∈ Set.Icc (1 / 2 : ℝ) 1, |f'' t| ≤ M)
    {z : ℝ} (hz_lo : 1 / 2 ≤ z) (hz_hi : z ≤ 1) :
    |f z| ≤ M * (1 - z) ^ 2 := by
  have hf'_le : ∀ y ∈ Set.Icc z 1, |f' y| ≤ M * (1 - z) := fun y hy ↦ by
    have hy_sub : Set.Icc y 1 ⊆ Set.Icc (1 / 2 : ℝ) 1 :=
      fun t ht ↦ ⟨hz_lo.trans (hy.1.trans ht.1), ht.2⟩
    have hftc' := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := y) (b := 1) (f := f')
      (fun t ht ↦ by rw [Set.uIcc_of_le hy.2] at ht; exact hd2 t (hy_sub ht))
      ((hcont2.mono hy_sub).intervalIntegrable_of_Icc hy.2)
    rw [hf'1, zero_sub] at hftc'
    have hb' : ∀ t ∈ Set.uIoc y 1, ‖f'' t‖ ≤ M := fun t ht ↦ by
      rw [Set.uIoc_of_le hy.2] at ht
      rw [Real.norm_eq_abs]
      exact hb2 t ⟨hz_lo.trans (hy.1.trans ht.1.le), ht.2⟩
    have hnorm' := intervalIntegral.norm_integral_le_of_norm_le_const hb'
    rw [hftc', norm_neg, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.2 hy.2)] at hnorm'
    exact hnorm'.trans (mul_le_mul_of_nonneg_left (by linarith [hy.1]) hM)
  have hz_sub : Set.Icc z 1 ⊆ Set.Icc (1 / 2 : ℝ) 1 :=
    fun t ht ↦ ⟨hz_lo.trans ht.1, ht.2⟩
  have hcont1 : ContinuousOn f' (Set.Icc z 1) :=
    fun t ht ↦ (hd2 t (hz_sub ht)).continuousAt.continuousWithinAt
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := z) (b := 1) (f := f)
    (fun t ht ↦ by rw [Set.uIcc_of_le hz_hi] at ht; exact hd1 t (hz_sub ht))
    (hcont1.intervalIntegrable_of_Icc hz_hi)
  rw [hf1, zero_sub] at hftc
  have hb1 : ∀ y ∈ Set.uIoc z 1, ‖f' y‖ ≤ M * (1 - z) := fun y hy ↦ by
    rw [Set.uIoc_of_le hz_hi] at hy
    rw [Real.norm_eq_abs]
    exact hf'_le y ⟨hy.1.le, hy.2⟩
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb1
  rw [hftc, norm_neg, Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.2 hz_hi)] at hnorm
  exact hnorm.trans_eq (by ring)

private lemma one_sub_pow_le4 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    ∀ n : ℕ, 1 - z ^ n ≤ (n : ℝ) * (1 - z)
  | 0 => by simp
  | n + 1 => by
    have ih := one_sub_pow_le4 hz0 hz1 n
    have hzn : z ^ n ≤ 1 := pow_le_one₀ hz0 hz1
    have hsplit : 1 - z ^ (n + 1) = (1 - z ^ n) + z ^ n * (1 - z) := by ring
    rw [hsplit, Nat.cast_succ]
    have h2 : z ^ n * (1 - z) ≤ 1 * (1 - z) := mul_le_mul_of_nonneg_right hzn (sub_nonneg.2 hz1)
    linarith

/-- Step-1 `[ε, 1 - ε]` boundary difference for mode `k` (`θ = z⁸`). -/
def bdryStep1_4 (k : ℕ) (ε x : ℝ) : ℝ :=
  2 * (1 - ε) ^ 8 * multM4 k (1 - ε) * psiTheta ((1 - ε) ^ 8) x
    - 2 * ε ^ 8 * multM4 k ε * psiTheta (ε ^ 8) x

/-- Uniform `O(√ε * (1 + x⁶))` bound on `bdryStep1_4` for `0 < ε ≤ 1 / 4`. -/
lemma abs_bdryStep1_4_le {k : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |bdryStep1_4 k ε x| ≤ 8500 * √ε * (1 + x ^ 6) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have h_lo : |2 * ε ^ 8 * multM4 k ε * psiTheta (ε ^ 8) x| ≤ 4500 * √ε * (1 + x ^ 6) := by
    have hε8_half : ε ^ 8 ≤ 1 / 2 := by
      calc ε ^ 8 ≤ (1 / 4 : ℝ) ^ 8 := pow_le_pow_left₀ hε0.le hε4 8
        _ ≤ 1 / 2 := by norm_num
    have hp := abs_psiTheta_le_small (pow_nonneg hε0.le 8) hε8_half x
    have hm_le : |2 * ε ^ 8 * multM4 k ε| ≤ 1 / ε ^ k := by
      unfold multM4
      have hrew : 2 * ε ^ 8 * (-(4 / ((k : ℝ) + 8)) * (1 / ε ^ (k + 8) - 1))
          = -(8 / ((k : ℝ) + 8)) * (1 / ε ^ k - ε ^ 8) := by
        rw [pow_add]; field_simp [hε0.ne', show ((k : ℝ) + 8) ≠ 0 by positivity]; ring
      rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity)]
      have hεk_ge1 : 1 ≤ 1 / ε ^ k :=
        one_le_one_div (pow_pos hε0 k) (pow_le_one₀ hε0.le (by linarith))
      have hsub_pos : 0 ≤ 1 / ε ^ k - ε ^ 8 := by linarith [pow_pos hε0 8]
      rw [abs_of_nonneg hsub_pos]
      have hfac : (8 / ((k : ℝ) + 8)) ≤ 1 := by rcases hk with rfl | rfl | rfl <;> norm_num
      have hsub_le : 1 / ε ^ k - ε ^ 8 ≤ 1 / ε ^ k := by linarith [pow_pos hε0 8]
      exact (mul_le_of_le_one_left hsub_pos hfac).trans hsub_le
    rw [abs_mul]
    calc |2 * ε ^ 8 * multM4 k ε| * |psiTheta (ε ^ 8) x|
        ≤ (1 / ε ^ k) * (4500 * (ε ^ 8) ^ 3 * (1 + x ^ 6)) :=
          mul_le_mul hm_le hp (abs_nonneg _) (by positivity)
      _ = 4500 * ε ^ (24 - k) * (1 + x ^ 6) := by
          rcases hk with rfl | rfl | rfl <;> (norm_num; field_simp [hε0.ne'])
      _ ≤ 4500 * √ε * (1 + x ^ 6) := by
          have hp_le : ε ^ (24 - k) ≤ ε := by
            rcases hk with rfl | rfl | rfl <;>
              (norm_num; exact pow_le_of_le_one hε0.le (by linarith) (by decide))
          have h1 : 4500 * ε ^ (24 - k) ≤ 4500 * √ε := by linarith
          exact mul_le_mul_of_nonneg_right h1 (by positivity)
  have h_hi : |2 * (1 - ε) ^ 8 * multM4 k (1 - ε) * psiTheta ((1 - ε) ^ 8) x|
      ≤ 4000 * √ε * (1 + x ^ 6) := by
    set z := 1 - ε
    have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
    have hz_hi : z < 1 := by dsimp only [z]; linarith
    have hz0 : 0 < z := by linarith
    have hm_hi : |2 * z ^ 8 * multM4 k z| ≤ 512 * ε := by
      unfold multM4
      have hrew : 2 * z ^ 8 * (-(4 / ((k : ℝ) + 8)) * (1 / z ^ (k + 8) - 1))
          = -(8 / ((k : ℝ) + 8)) * ((1 - z ^ (k + 8)) / z ^ k) := by
        rw [pow_add]; field_simp [hz0.ne', show ((k : ℝ) + 8) ≠ 0 by positivity]; ring
      rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity), abs_div,
        abs_of_nonneg (sub_nonneg.2 (pow_le_one₀ hz0.le hz_hi.le)), abs_of_pos (pow_pos hz0 k)]
      have hnum := one_sub_pow_le4 hz0.le hz_hi.le (k + 8)
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [h1z, Nat.cast_add, Nat.cast_ofNat] at hnum
      have hzk : (1 / 64 : ℝ) ≤ z ^ k := by
        rcases hk with rfl | rfl | rfl
        · calc (1 / 64 : ℝ) ≤ (1 / 2 : ℝ) ^ 2 := by norm_num
            _ ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
        · calc (1 / 64 : ℝ) ≤ (1 / 2 : ℝ) ^ 4 := by norm_num
            _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
        · calc (1 / 64 : ℝ) = (1 / 2 : ℝ) ^ 6 := by norm_num
            _ ≤ z ^ 6 := pow_le_pow_left₀ (by norm_num) hz_lo 6
      have hdiv : (1 - z ^ (k + 8)) / z ^ k ≤ ((k : ℝ) + 8) * ε * 64 := by
        rw [div_le_iff₀ (pow_pos hz0 k)]
        calc 1 - z ^ (k + 8) ≤ ((k : ℝ) + 8) * ε := hnum
          _ = (((k : ℝ) + 8) * ε * 64) * (1 / 64) := by ring
          _ ≤ (((k : ℝ) + 8) * ε * 64) * z ^ k :=
              mul_le_mul_of_nonneg_left hzk (by positivity)
      calc (8 / ((k : ℝ) + 8)) * ((1 - z ^ (k + 8)) / z ^ k)
          ≤ (8 / ((k : ℝ) + 8)) * (((k : ℝ) + 8) * ε * 64) :=
            mul_le_mul_of_nonneg_left hdiv (by positivity)
        _ = 512 * ε := by field_simp [show ((k : ℝ) + 8) ≠ 0 by positivity]; ring
    have h1z8_ge : ε ≤ 1 - z ^ 8 := by
      have hfac : 1 - z ^ 8
          = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7) := by ring
      have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by
        have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by positivity
        linarith
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [hfac, h1z]
      exact le_mul_of_one_le_right hε0.le hsum
    have hpsi_hi : |psiTheta (z ^ 8) x| ≤ 1 / √ε + 6 * (1 + x ^ 6) := by
      unfold psiTheta mehlerE
      have h1z8 : 0 < 1 - z ^ 8 := by linarith
      have he_le : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0.le 8) (sq_nonneg x)))
          (by positivity))
      have hm_le : |(1 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))|
          ≤ 1 / √ε := by
        rw [abs_of_pos (by positivity)]
        exact (mul_le_of_le_one_right (by positivity) he_le).trans
          (one_div_le_one_div_of_le (Real.sqrt_pos.2 hε0) (Real.sqrt_le_sqrt h1z8_ge))
      have hz8_le1 : z ^ 8 ≤ 1 := pow_le_one₀ hz0.le hz_hi.le
      have hx2_6 : x ^ 2 ≤ 1 + x ^ 6 := by
        nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
      have hx4_6 : x ^ 4 ≤ 1 + x ^ 6 := by
        nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
      set mE := (1 / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
      rw [abs_le]
      constructor <;> nlinarith [le_abs_self mE, neg_abs_le mE,
        pow_nonneg hz0.le 8, mul_nonneg (pow_nonneg hz0.le 8) (sq_nonneg x),
        mul_nonneg (pow_nonneg hz0.le 16) (sq_nonneg x),
        mul_nonneg (pow_nonneg hz0.le 16) (pow_nonneg (sq_nonneg x) 2),
        pow_le_one₀ hz0.le hz_hi.le (n := 16)]
    rw [abs_mul]
    have hmul := mul_le_mul hm_hi hpsi_hi (abs_nonneg _) (by positivity)
    have hsq_div : ε * (1 / √ε) = √ε := by
      have hs0 : √ε ≠ 0 := (Real.sqrt_pos.2 hε0).ne'
      have hsq2 : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
      field_simp [hs0]; linarith
    have hexp_r : 512 * ε * (1 / √ε + 6 * (1 + x ^ 6))
        = 512 * (ε * (1 / √ε)) + 3072 * ε * (1 + x ^ 6) := by ring
    rw [hexp_r, hsq_div] at hmul
    have hx6_nn : 0 ≤ x ^ 6 := Even.pow_nonneg (by decide) x
    have hε_x6 : ε * (1 + x ^ 6) ≤ √ε * (1 + x ^ 6) :=
      mul_le_mul_of_nonneg_right hε_le_sq (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  unfold bdryStep1_4
  have hsub := abs_sub_le (2 * (1 - ε) ^ 8 * multM4 k (1 - ε) * psiTheta ((1 - ε) ^ 8) x) 0
    (2 * ε ^ 8 * multM4 k ε * psiTheta (ε ^ 8) x)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hx6_nn : 0 ≤ x ^ 6 := Even.pow_nonneg (by decide) x
  nlinarith [Real.sqrt_pos.2 hε0]

/-- Step-2 `[ε, 1 - ε]` boundary difference for mode `(k, ℓ)` (`θ = z⁸`). -/
def bdryStep2_4 (k l : ℕ) (ε x : ℝ) : ℝ :=
  2 * (1 - ε) ^ 8 * multQ4 k l (1 - ε) * chiTheta ((1 - ε) ^ 8) x
    - 2 * ε ^ 8 * multQ4 k l ε * chiTheta (ε ^ 8) x

private lemma abs_two_z8_multQ4_hi {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |2 * (1 - ε) ^ 8 * multQ4 k l (1 - ε)| ≤ 4096000 * ε ^ 2 := by
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z < 1 := by dsimp only [z]; linarith
  have hz0 : 0 < z := by linarith
  let m1 : ℕ := l + 16
  let m2 : ℕ := l + 8 - k
  let fW (t : ℝ) : ℝ := (16 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((1 - t ^ m1) / ((l : ℝ) + 16) - (t ^ m2 - t ^ m1) / ((k : ℝ) + 8))
  let fW' (t : ℝ) : ℝ := (16 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((-((m1 : ℝ) * t ^ (m1 - 1))) / ((l : ℝ) + 16)
      - ((m2 : ℝ) * t ^ (m2 - 1) - (m1 : ℝ) * t ^ (m1 - 1)) / ((k : ℝ) + 8))
  let fW'' (t : ℝ) : ℝ := (16 / ((l : ℝ) + 8 - (k : ℝ)))
    * ((-((m1 : ℝ) * ((m1 - 1 : ℕ) : ℝ) * t ^ (m1 - 2))) / ((l : ℝ) + 16)
      - ((m2 : ℝ) * ((m2 - 1 : ℕ) : ℝ) * t ^ (m2 - 2)
          - (m1 : ℝ) * ((m1 - 1 : ℕ) : ℝ) * t ^ (m1 - 2)) / ((k : ℝ) + 8))
  have hfW_bound : |fW z| ≤ 500 * ε ^ 2 := by
    have h1z : 1 - z = ε := by dsimp only [z]; ring
    rw [← h1z]
    refine abs_le_sq_one_sub_of_deriv2_4 (f := fW) (f' := fW') (f'' := fW'')
      (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi.le
    · dsimp only [fW, m1, m2]
      rcases hk with rfl | rfl | rfl <;>
        rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
    · dsimp only [fW', m1, m2]
      rcases hk with rfl | rfl | rfl <;>
        rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
    · intro t _
      dsimp only [fW, fW']
      exact ((hda_sub4
        ((hda_sub4 (hda_const4 1 t) (hda_pow4 m1 t)).div_const ((l : ℝ) + 16))
        ((hda_sub4 (hda_pow4 m2 t) (hda_pow4 m1 t)).div_const ((k : ℝ) + 8))).const_mul
          (16 / ((l : ℝ) + 8 - (k : ℝ)))).congr_deriv (by ring)
    · intro t _
      dsimp only [fW', fW'']
      exact ((hda_sub4
        ((hda_neg4 (hda_pow4_d2 m1 t)).div_const ((l : ℝ) + 16))
        ((hda_sub4 (hda_pow4_d2 m2 t) (hda_pow4_d2 m1 t)).div_const ((k : ℝ) + 8))).const_mul
          (16 / ((l : ℝ) + 8 - (k : ℝ)))).congr_deriv (by ring)
    · intro t ht
      have ht0 : 0 ≤ t := by linarith [ht.1]
      have ht1 : t ≤ 1 := ht.2
      have hp_a : 0 ≤ t ^ (m1 - 2) ∧ t ^ (m1 - 2) ≤ 1 :=
        ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
      have hp_b : 0 ≤ t ^ (m2 - 2) ∧ t ^ (m2 - 2) ≤ 1 :=
        ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
      rw [abs_le]
      dsimp only [fW'', m1, m2] at hp_a hp_b ⊢
      rcases hk with rfl | rfl | rfl <;>
        rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
      all_goals
        simp only [Nat.reduceAdd, Nat.reduceSub] at hp_a hp_b ⊢
        norm_num
        constructor <;> linarith
  have hrew : 2 * z ^ 8 * multQ4 k l z = -(2 / z ^ l) * fW z := by
    dsimp only [multQ4, multW4, fW, m1, m2]
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (norm_num; field_simp [hz0.ne'])
  rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity)]
  have hzl : (1 / 4096 : ℝ) ≤ z ^ l := by
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · norm_num
    · calc (1 / 4096 : ℝ) ≤ (1 / 2 : ℝ) ^ 2 := by norm_num
        _ ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
    · calc (1 / 4096 : ℝ) ≤ (1 / 2 : ℝ) ^ 4 := by norm_num
        _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
    · calc (1 / 4096 : ℝ) ≤ (1 / 2 : ℝ) ^ 6 := by norm_num
        _ ≤ z ^ 6 := pow_le_pow_left₀ (by norm_num) hz_lo 6
    · calc (1 / 4096 : ℝ) ≤ (1 / 2 : ℝ) ^ 8 := by norm_num
        _ ≤ z ^ 8 := pow_le_pow_left₀ (by norm_num) hz_lo 8
    · calc (1 / 4096 : ℝ) ≤ (1 / 2 : ℝ) ^ 10 := by norm_num
        _ ≤ z ^ 10 := pow_le_pow_left₀ (by norm_num) hz_lo 10
    · calc (1 / 4096 : ℝ) = (1 / 2 : ℝ) ^ 12 := by norm_num
        _ ≤ z ^ 12 := pow_le_pow_left₀ (by norm_num) hz_lo 12
  have h2zl : 2 / z ^ l ≤ 8192 := by
    rw [div_le_iff₀ (pow_pos hz0 l)]; linarith
  calc (2 / z ^ l) * |fW z| ≤ 8192 * (500 * ε ^ 2) :=
        mul_le_mul h2zl hfW_bound (abs_nonneg _) (by norm_num)
    _ = 4096000 * ε ^ 2 := by ring

/-- Uniform `O(√ε * (1 + x⁴))` bound on `bdryStep2_4` for `0 < ε ≤ 1 / 4`. -/
lemma abs_bdryStep2_4_le {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |bdryStep2_4 k l ε x| ≤ 65000000 * √ε * (1 + x ^ 4) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hkl_ge2 : (2 : ℝ) ≤ (l : ℝ) + 8 - (k : ℝ) := by
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  have h_lo : |2 * ε ^ 8 * multQ4 k l ε * chiTheta (ε ^ 8) x| ≤ 28800 * √ε * (1 + x ^ 4) := by
    have hε8_half : ε ^ 8 ≤ 1 / 2 := by
      calc ε ^ 8 ≤ (1 / 4 : ℝ) ^ 8 := pow_le_pow_left₀ hε0.le hε4 8
        _ ≤ 1 / 2 := by norm_num
    have hc := abs_chiTheta_le_small (pow_nonneg hε0.le 8) hε8_half x
    have hq_le : |2 * ε ^ 8 * multQ4 k l ε| ≤ 16 * (1 / ε ^ l) := by
      unfold multQ4 multW4
      have hrew : 2 * ε ^ 8 * (-ε ^ 8 * ((16 / ((l : ℝ) + 8 - (k : ℝ)))
            * ((1 / ε ^ (l + 16) - 1) / ((l : ℝ) + 16)
              - (1 / ε ^ (k + 8) - 1) / ((k : ℝ) + 8))))
          = -(32 / ((l : ℝ) + 8 - (k : ℝ)))
              * ((1 / ε ^ l - ε ^ 16) / ((l : ℝ) + 16)
                - (ε ^ (8 - k) - ε ^ 16) / ((k : ℝ) + 8)) := by
        rcases hk with rfl | rfl | rfl <;>
          (norm_num; rw [pow_add ε l 16]; field_simp [hε0.ne',
            show ((l : ℝ) + 16) ≠ 0 by positivity]; ring)
      rw [hrew, abs_mul, abs_neg, abs_of_pos (div_pos (by norm_num) (by linarith))]
      have h32 : 32 / ((l : ℝ) + 8 - (k : ℝ)) ≤ 16 := by
        rw [div_le_iff₀ (by linarith)]; linarith
      have hεl_ge1 : 1 ≤ 1 / ε ^ l :=
        one_le_one_div (pow_pos hε0 l) (pow_le_one₀ hε0.le (by linarith))
      have ht1 : |(1 / ε ^ l - ε ^ 16) / ((l : ℝ) + 16)| ≤ (1 / 16) * (1 / ε ^ l) := by
        have hpos : 0 ≤ 1 / ε ^ l - ε ^ 16 := by
          linarith [pow_le_one₀ hε0.le (by linarith : ε ≤ 1) (n := 16)]
        have hl16 : (16 : ℝ) ≤ (l : ℝ) + 16 := by linarith [Nat.cast_nonneg (α := ℝ) l]
        rw [abs_div, abs_of_nonneg hpos, abs_of_pos (by linarith)]
        calc (1 / ε ^ l - ε ^ 16) / ((l : ℝ) + 16)
            ≤ (1 / ε ^ l) / ((l : ℝ) + 16) :=
              div_le_div_of_nonneg_right (by linarith [pow_pos hε0 16]) (by linarith)
          _ ≤ (1 / ε ^ l) / 16 :=
              div_le_div_of_nonneg_left (by positivity) (by norm_num) hl16
          _ = (1 / 16) * (1 / ε ^ l) := by ring
      have ht2 : |(ε ^ (8 - k) - ε ^ 16) / ((k : ℝ) + 8)| ≤ (1 / 8) * (1 / ε ^ l) := by
        have hnum : |ε ^ (8 - k) - ε ^ 16| ≤ 1 := by
          have hp1 : 0 ≤ ε ^ (8 - k) ∧ ε ^ (8 - k) ≤ 1 :=
            ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le (by linarith)⟩
          have hp2 : 0 ≤ ε ^ 16 ∧ ε ^ 16 ≤ 1 :=
            ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le (by linarith)⟩
          rw [abs_le]; constructor <;> linarith
        have hk8_ge : (8 : ℝ) ≤ (k : ℝ) + 8 := by linarith [Nat.cast_nonneg (α := ℝ) k]
        have hk8_pos : (0 : ℝ) < (k : ℝ) + 8 := by linarith
        rw [abs_div, abs_of_pos hk8_pos]
        calc |ε ^ (8 - k) - ε ^ 16| / ((k : ℝ) + 8)
            ≤ 1 / 8 := div_le_div₀ zero_le_one hnum (by norm_num) hk8_ge
          _ ≤ (1 / 8) * (1 / ε ^ l) := le_mul_of_one_le_right (by norm_num) hεl_ge1
      have hsub := abs_sub_le ((1 / ε ^ l - ε ^ 16) / ((l : ℝ) + 16)) 0
        ((ε ^ (8 - k) - ε ^ 16) / ((k : ℝ) + 8))
      rw [sub_zero, zero_sub, abs_neg] at hsub
      have hsum_le : |(1 / ε ^ l - ε ^ 16) / ((l : ℝ) + 16)
          - (ε ^ (8 - k) - ε ^ 16) / ((k : ℝ) + 8)| ≤ 1 / ε ^ l := by linarith
      exact mul_le_mul h32 hsum_le (abs_nonneg _) (by norm_num)
    rw [abs_mul]
    calc |2 * ε ^ 8 * multQ4 k l ε| * |chiTheta (ε ^ 8) x|
        ≤ (16 * (1 / ε ^ l)) * (1800 * (ε ^ 8) ^ 2 * (1 + x ^ 4)) :=
          mul_le_mul hq_le hc (abs_nonneg _) (by positivity)
      _ = 28800 * ε ^ (16 - l) * (1 + x ^ 4) := by
          have hexp : (ε ^ 8) ^ 2 = ε ^ l * ε ^ (16 - l) := by
            rw [← pow_mul, ← pow_add, Nat.add_sub_of_le
              (by rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> decide)]
          rw [hexp]
          linear_combination 28800 * ε ^ (16 - l) * (1 + x ^ 4)
            * one_div_mul_cancel (pow_ne_zero l hε0.ne')
      _ ≤ 28800 * √ε * (1 + x ^ 4) := by
          have hp_le : ε ^ (16 - l) ≤ ε := by
            rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
              (norm_num; exact pow_le_of_le_one hε0.le (by linarith) (by decide))
          have h1 : 28800 * ε ^ (16 - l) ≤ 28800 * √ε := by linarith
          exact mul_le_mul_of_nonneg_right h1 (by positivity)
  have h_hi : |2 * (1 - ε) ^ 8 * multQ4 k l (1 - ε) * chiTheta ((1 - ε) ^ 8) x|
      ≤ 60000000 * √ε * (1 + x ^ 4) := by
    have hq_hi := abs_two_z8_multQ4_hi hk hl hε0 hε4
    set z := 1 - ε
    have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
    have hz_hi : z < 1 := by dsimp only [z]; linarith
    have hz0 : 0 < z := by linarith
    have h1z8_ge : ε ≤ 1 - z ^ 8 := by
      have hfac : 1 - z ^ 8
          = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7) := by ring
      have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by
        have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by positivity
        linarith
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [hfac, h1z]
      exact le_mul_of_one_le_right hε0.le hsum
    have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0.le hz_hi (by decide)
    have hchi_hi : |chiTheta (z ^ 8) x| ≤ (14 / √ε ^ 3) * (1 + x ^ 4) := by
      have hc := abs_chiTheta_le_rough (pow_nonneg hz0.le 8) hz8_lt1 x
      have hs3_le : 7 / √(1 - z ^ 8) ^ 3 ≤ 7 / √ε ^ 3 := by
        refine div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 3)
          (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z8_ge) 3)
      have h2_le : 1 + x ^ 2 ≤ 2 * (1 + x ^ 4) := by
        nlinarith [sq_nonneg (x ^ 2 - 1), Even.pow_nonneg (by decide : Even 4) x]
      calc |chiTheta (z ^ 8) x|
          ≤ (7 / √(1 - z ^ 8) ^ 3) * (1 + x ^ 2) := hc
        _ ≤ (7 / √ε ^ 3) * (2 * (1 + x ^ 4)) :=
            mul_le_mul hs3_le h2_le (by positivity) (by positivity)
        _ = (14 / √ε ^ 3) * (1 + x ^ 4) := by ring
    rw [abs_mul]
    have hmul := mul_le_mul hq_hi hchi_hi (abs_nonneg _) (by positivity)
    have hε2_div : ε ^ 2 * (14 / √ε ^ 3) = 14 * √ε := by
      have hs0 : √ε ≠ 0 := (Real.sqrt_pos.2 hε0).ne'
      have hsq2 : √ε ^ 2 = ε := Real.sq_sqrt hε0.le
      have hε2 : ε ^ 2 = √ε ^ 4 := by
        calc ε ^ 2 = (√ε ^ 2) ^ 2 := by rw [hsq2]
          _ = √ε ^ 4 := by ring
      rw [hε2]; field_simp [hs0]
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    calc |2 * z ^ 8 * multQ4 k l z| * |chiTheta (z ^ 8) x|
        ≤ (4096000 * ε ^ 2) * ((14 / √ε ^ 3) * (1 + x ^ 4)) := hmul
      _ = 4096000 * (ε ^ 2 * (14 / √ε ^ 3)) * (1 + x ^ 4) := by ring
      _ = 57344000 * √ε * (1 + x ^ 4) := by rw [hε2_div]; ring
      _ ≤ 60000000 * √ε * (1 + x ^ 4) := by
          nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) hx4_nn]
  unfold bdryStep2_4
  have hsub := abs_sub_le (2 * (1 - ε) ^ 8 * multQ4 k l (1 - ε) * chiTheta ((1 - ε) ^ 8) x) 0
    (2 * ε ^ 8 * multQ4 k l ε * chiTheta (ε ^ 8) x)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
  nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) hx4_nn]

/-! ### Section 4: Lagrange-adjoint singularity cancellation and 3-tier dyadic envelopes -/

private lemma cGauss_half_le4 :
    cGauss / 2 ≤ (nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)) := by
  have hc := cGauss_lt; unfold nearGauss4Scale8 at hc ⊢; linarith

private lemma cGauss_half_ge4 :
    (nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ)) ≤ cGauss / 2 := by
  have hc := cGauss_gt; unfold nearGauss4Scale8 at hc ⊢; linarith

private lemma iInt_Icc4 {f : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (hf : ContinuousOn f (Set.Icc a b)) :
    IntervalIntegrable f MeasureTheory.volume a b :=
  hf.intervalIntegrable_of_Icc hab

private lemma ediv_le_div4 (a : Int) {b : Int} (hb : 0 < b) :
    ((a / b : Int) : ℝ) ≤ (a : ℝ) / (b : ℝ) := by
  have hbR : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb
  rw [le_div_iff₀ hbR]
  exact_mod_cast Int.ediv_mul_le a hb.ne'

private lemma div_le_intCeilDiv4 (a : Int) {b : Int} (hb : 0 < b) :
    (a : ℝ) / (b : ℝ) ≤ (intCeilDiv4 a b : ℝ) := by
  have hbR : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb
  rw [div_le_iff₀ hbR]
  unfold intCeilDiv4
  have hdiv : (a + b - 1) / b * b + (a + b - 1) % b = a + b - 1 :=
    Int.ediv_mul_add_emod (a + b - 1) b
  have hmod : (a + b - 1) % b < b := Int.emod_lt_of_pos (a + b - 1) hb
  have hle : a ≤ (a + b - 1) / b * b := by omega
  exact_mod_cast hle

private lemma imin4_cast (a b : Int) : (imin4 a b : ℝ) = min (a : ℝ) (b : ℝ) := by
  unfold imin4
  split_ifs with h
  · exact (min_eq_left (by exact_mod_cast h)).symm
  · exact (min_eq_right (by exact_mod_cast le_of_not_ge h)).symm

private lemma imax4_cast (a b : Int) : (imax4 a b : ℝ) = max (a : ℝ) (b : ℝ) := by
  unfold imax4
  split_ifs with h
  · exact (max_eq_right (by exact_mod_cast h)).symm
  · exact (max_eq_left (by exact_mod_cast le_of_not_ge h)).symm

private lemma integral_nonneg_le_of_subinterval4 {g : ℝ → ℝ} {a a' b : ℝ}
    (haa' : a ≤ a') (ha'b : a' ≤ b)
    (hcont : ContinuousOn g (Set.Icc a b))
    (hnn : ∀ z ∈ Set.Icc a b, 0 ≤ g z) :
    ∫ z in a'..b, g z ≤ ∫ z in a..b, g z := by
  have hsub1 : Set.Icc a a' ⊆ Set.Icc a b := fun _ ht ↦ ⟨ht.1, ht.2.trans ha'b⟩
  have hsub2 : Set.Icc a' b ⊆ Set.Icc a b := fun _ ht ↦ ⟨haa'.trans ht.1, ht.2⟩
  rw [← intervalIntegral.integral_add_adjacent_intervals
    ((hcont.mono hsub1).intervalIntegrable_of_Icc haa')
    ((hcont.mono hsub2).intervalIntegrable_of_Icc ha'b)]
  have h0 : 0 ≤ ∫ z in a..a', g z := by
    rw [intervalIntegral.integral_of_le haa']
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hnn z ⟨hz.1.le, hz.2.trans ha'b⟩
  linarith

private lemma monom_mem_Icc4 (c : ℝ) (p : ℕ) {a u b : ℝ}
    (ha0 : 0 ≤ a) (hau : a ≤ u) (hub : u ≤ b) :
    min (c * a ^ p) (c * b ^ p) ≤ c * u ^ p ∧ c * u ^ p ≤ max (c * a ^ p) (c * b ^ p) := by
  have hp1 : a ^ p ≤ u ^ p := pow_le_pow_left₀ ha0 hau p
  have hp2 : u ^ p ≤ b ^ p := pow_le_pow_left₀ (ha0.trans hau) hub p
  rcases le_total 0 c with hc | hc
  · exact ⟨(min_le_left _ _).trans (mul_le_mul_of_nonneg_left hp1 hc),
      (mul_le_mul_of_nonneg_left hp2 hc).trans (le_max_right _ _)⟩
  · exact ⟨(min_le_right _ _).trans (mul_le_mul_of_nonpos_left hp2 hc),
      (mul_le_mul_of_nonpos_left hp1 hc).trans (le_max_left _ _)⟩

/-- Compact-`z` two-step Ornstein–Uhlenbeck kernel `g_{k,ℓ}^{(ε)}(x)` on `[ε, 1 - ε]` (`θ = z⁸`). -/
def kernelJ4 (k l : ℕ) (ε x : ℝ) : ℝ :=
  (cGauss / 2) * ∫ z in ε..(1 - ε), 8 * z ^ 7 * multQ4 k l z * chiTheta'' (z ^ 8) x

/-- Polynomial numerator `z⁴ · z¹⁶ · multQ4 k l z` (degree `28`, vanishing twice at `z = 1`). -/
def pbA4 (k l : ℕ) (z : ℝ) : ℝ :=
  let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
  let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
  let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
  0 - (c1 * z ^ (12 - l) + c2 * z ^ (20 - k) + c3 * z ^ 28)

/-- Companion boundary polynomial for Lagrange-adjoint IBP (vanishing to order `2` at `z = 1`). -/
def pbPoly4 (k l : ℕ) (z : ℝ) : ℝ :=
  let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
  let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
  let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
  c1 * ((-(6 + 3 * (l : ℝ) / 4)) * z ^ (12 - l) + (3 + 3 * (l : ℝ) / 4) * z ^ (20 - l))
    + c2 * ((-(3 * (k : ℝ) / 4)) * z ^ (20 - k) + (3 * (k : ℝ) / 4 - 3) * z ^ (28 - k))
    + c3 * (6 * z ^ 28 - 9 * z ^ 36)

/-- Combined two-step Lagrange-adjoint boundary primitive in `z ∈ (0, 1)` (`θ = z⁸`). -/
def lagrangeComb4 (k l : ℕ) (δ x z : ℝ) : ℝ :=
  (1 / √(1 - z ^ 8) ^ 3)
    * (2 * (z ^ 8 * x ^ 2 / (1 - z ^ 8))
        * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) * (pbA4 k l z / z ^ 4)
      - (2 / 3) * (Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) - δ)
        * (pbPoly4 k l z / z ^ 4))

private lemma pbA4_div_pow4 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {z : ℝ} (hz0 : z ≠ 0) :
    pbA4 k l z / z ^ 4 = z ^ 16 * multQ4 k l z := by
  unfold pbA4 multQ4 multW4
  rcases hk with rfl | rfl | rfl <;>
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    (norm_num; field_simp [hz0]; ring)

private lemma z5_mul_nearGaussK8z7 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {z : ℝ} (hz0 : z ≠ 0) :
    z ^ 5 * nearGaussK8z7 k l z
      = (8 / 2522520 : ℝ) * (((nearGauss4KCoeffs k l).1 : ℝ) * z ^ (12 - l)
          + ((nearGauss4KCoeffs k l).2.1 : ℝ) * z ^ (20 - k)
          + ((nearGauss4KCoeffs k l).2.2 : ℝ) * z ^ 28) := by
  unfold nearGaussK8z7
  rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    rcases hk with rfl | rfl | rfl <;>
    (dsimp only [nearGauss4KCoeffs]; norm_num; field_simp [hz0])

private lemma z8_mul_nearGaussK8z7 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12) {z : ℝ} (hz0 : z ≠ 0) :
    z ^ 8 * nearGaussK8z7 k l z
      = (8 / 2522520 : ℝ) * (((nearGauss4KCoeffs k l).1 : ℝ) * z ^ (15 - l)
          + ((nearGauss4KCoeffs k l).2.1 : ℝ) * z ^ (23 - k)
          + ((nearGauss4KCoeffs k l).2.2 : ℝ) * z ^ 31) := by
  unfold nearGaussK8z7
  rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
    (dsimp only [nearGauss4KCoeffs]; norm_num; field_simp [hz0])

/-- Exact `z`-derivative of `lagrangeComb4 k l δ x` eliminating `(1 - z⁸)^{-5/2}`. -/
lemma hasDerivAt_lagrangeComb4 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    (δ x : ℝ) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    HasDerivAt (lagrangeComb4 k l δ x)
      (-8 * z ^ 7 * multQ4 k l z * z ^ 8
          * (h4Hermite (z ^ 8 * x ^ 2 / (1 - z ^ 8)) - 3 * δ) / √(1 - z ^ 8) ^ 5
        - (nearGaussK8z7 k l z / √(1 - z ^ 8))
            * (Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) - δ)) z := by
  have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have h1z : 0 < 1 - z ^ 8 := sub_pos.2 hz8_lt1
  have hs_pos : 0 < √(1 - z ^ 8) := Real.sqrt_pos.2 h1z
  obtain ⟨hs2, hs3, _, hs5, hs6, _, _⟩ := sqrt_pows4 h1z.le
  have hd_s3 : HasDerivAt (fun w : ℝ ↦ 1 / √(1 - w ^ 8) ^ 3)
      (12 * z ^ 7 / √(1 - z ^ 8) ^ 5) z := by
    have hd_th : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t) ^ 3)
        (3 / (2 * √(1 - z ^ 8) ^ 5)) (z ^ 8) := by
      have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) (z ^ 8) :=
        (hda_sub4 (hda_const4 1 (z ^ 8)) (hda_id4 (z ^ 8))).congr_deriv (by ring)
      have hp3 := (hd1.sqrt h1z.ne').pow 3
      refine ((hda_const4 1 (z ^ 8)).div hp3 (pow_ne_zero 3 hs_pos.ne')).congr_deriv ?_
      simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
      rw [show (3 - 1 : ℕ) = 2 from rfl,
        show (√(1 - z ^ 8) ^ 3) ^ 2 = √(1 - z ^ 8) ^ 6 by ring, hs2, hs5, hs6]
      push_cast
      field_simp [hs_pos.ne', h1z.ne']
    exact (hda_comp_pow8 hd_th).congr_deriv (by ring)
  have hd_u : HasDerivAt (fun w : ℝ ↦ w ^ 8 * x ^ 2 / (1 - w ^ 8))
      (8 * z ^ 7 * x ^ 2 / (1 - z ^ 8) ^ 2) z := by
    have hn : HasDerivAt (fun w : ℝ ↦ w ^ 8 * x ^ 2) (8 * z ^ 7 * x ^ 2) z :=
      ((hda_pow4 8 z).mul_const (x ^ 2)).congr_deriv (by push_cast; ring)
    have hd : HasDerivAt (fun w : ℝ ↦ 1 - w ^ 8) (-8 * z ^ 7) z :=
      (hda_sub4 (hda_const4 1 z) (hda_pow4 8 z)).congr_deriv (by push_cast; ring)
    exact (hda_div4 hn hd h1z.ne').congr_deriv (by field_simp [h1z.ne']; ring)
  have hd_e : HasDerivAt (fun w : ℝ ↦ Real.exp (-(w ^ 8 * x ^ 2) / (2 * (1 - w ^ 8))))
      (-(4 * z ^ 7 * x ^ 2 / (1 - z ^ 8) ^ 2)
        * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))) z := by
    have hq : HasDerivAt (fun w : ℝ ↦ -(w ^ 8 * x ^ 2) / (2 * (1 - w ^ 8)))
        (-(4 * z ^ 7 * x ^ 2 / (1 - z ^ 8) ^ 2)) z := by
      have hn : HasDerivAt (fun w : ℝ ↦ -(w ^ 8 * x ^ 2)) (-(8 * z ^ 7 * x ^ 2)) z :=
        (hda_neg4 ((hda_pow4 8 z).mul_const (x ^ 2))).congr_deriv (by push_cast; ring)
      have hd : HasDerivAt (fun w : ℝ ↦ 2 * (1 - w ^ 8)) (-16 * z ^ 7) z :=
        ((hda_sub4 (hda_const4 1 z) (hda_pow4 8 z)).const_mul 2).congr_deriv (by push_cast; ring)
      exact (hda_div4 hn hd (by positivity)).congr_deriv (by field_simp [h1z.ne']; ring)
    exact hq.exp.congr_deriv (by ring)
  set c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
  set c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
  set c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
  let pbA' : ℝ := -(c1 * ((12 - l : ℕ) : ℝ) * z ^ (12 - l - 1)
    + c2 * ((20 - k : ℕ) : ℝ) * z ^ (20 - k - 1) + c3 * 28 * z ^ 27)
  have hd_pbA : HasDerivAt (pbA4 k l) pbA' z := by
    unfold pbA4
    exact (hda_sub4 (hda_const4 0 z) (hda_add4 (hda_add4
      ((hda_pow4 (12 - l) z).const_mul c1)
      ((hda_pow4 (20 - k) z).const_mul c2))
      ((hda_pow4 28 z).const_mul c3))).congr_deriv
      (by dsimp only [pbA', c1, c2, c3]; push_cast; ring)
  let pbPoly' : ℝ :=
    c1 * ((-(6 + 3 * (l : ℝ) / 4)) * ((12 - l : ℕ) : ℝ) * z ^ (12 - l - 1)
      + (3 + 3 * (l : ℝ) / 4) * ((20 - l : ℕ) : ℝ) * z ^ (20 - l - 1))
    + c2 * ((-(3 * (k : ℝ) / 4)) * ((20 - k : ℕ) : ℝ) * z ^ (20 - k - 1)
      + (3 * (k : ℝ) / 4 - 3) * ((28 - k : ℕ) : ℝ) * z ^ (28 - k - 1))
    + c3 * (6 * 28 * z ^ 27 - 9 * 36 * z ^ 35)
  have hd_pbPoly : HasDerivAt (pbPoly4 k l) pbPoly' z := by
    unfold pbPoly4
    have hp1 := (hda_add4 ((hda_pow4 (12 - l) z).const_mul (-(6 + 3 * (l : ℝ) / 4)))
      ((hda_pow4 (20 - l) z).const_mul (3 + 3 * (l : ℝ) / 4))).const_mul c1
    have hp2 := (hda_add4 ((hda_pow4 (20 - k) z).const_mul (-(3 * (k : ℝ) / 4)))
      ((hda_pow4 (28 - k) z).const_mul (3 * (k : ℝ) / 4 - 3))).const_mul c2
    have hp3 := (hda_sub4 ((hda_pow4 28 z).const_mul 6)
      ((hda_pow4 36 z).const_mul 9)).const_mul c3
    exact (hda_add4 (hda_add4 hp1 hp2) hp3).congr_deriv
      (by dsimp only [pbPoly', c1, c2, c3]; push_cast; ring)
  have hd_z4 : HasDerivAt (fun w : ℝ ↦ w ^ 4) (4 * z ^ 3) z :=
    (hda_pow4 4 z).congr_deriv (by push_cast; ring)
  have hd_qA := hda_div4 hd_pbA hd_z4 (pow_ne_zero 4 hz0.ne')
  have hd_qB := hda_div4 hd_pbPoly hd_z4 (pow_ne_zero 4 hz0.ne')
  unfold lagrangeComb4
  have hd_t1 := hda_mul4 (hda_mul4 (hd_u.const_mul 2) hd_e) hd_qA
  have hd_t2 := hda_mul4 ((hda_sub4 hd_e (hda_const4 δ z)).const_mul (2 / 3)) hd_qB
  refine (hda_mul4 hd_s3 (hda_sub4 hd_t1 hd_t2)).congr_deriv ?_
  unfold h4Hermite
  have hexp_eq : Real.exp (-(z ^ 8 * x ^ 2 / (1 - z ^ 8)) / 2)
      = Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) := by
    congr 1; field_simp [h1z.ne']
  have hQ_eq : multQ4 k l z = pbA4 k l z / z ^ 20 := by
    have h1 := pbA4_div_pow4 hk hl hz0.ne'
    field_simp [hz0.ne'] at h1 ⊢
    linarith
  have hK_eq : nearGaussK8z7 k l z
      = (8 / 2522520 : ℝ) * (((nearGauss4KCoeffs k l).1 : ℝ) * z ^ (12 - l)
          + ((nearGauss4KCoeffs k l).2.1 : ℝ) * z ^ (20 - k)
          + ((nearGauss4KCoeffs k l).2.2 : ℝ) * z ^ 28) / z ^ 5 := by
    have h1 := z5_mul_nearGaussK8z7 hk hl hz0.ne'
    field_simp [hz0.ne'] at h1 ⊢
    linarith
  rw [hexp_eq, hQ_eq, hK_eq, hs3, hs5]
  set E := Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
  field_simp [hz0.ne', h1z.ne', hs_pos.ne']
  dsimp only [pbA', pbPoly', c1, c2, c3]
  unfold pbA4 pbPoly4
  rcases hk with rfl | rfl | rfl <;>
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    (dsimp only [nearGauss4KCoeffs]; norm_num; ring)

private lemma abs_pbA4_hi {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |pbA4 k l (1 - ε)| ≤ 400 * ε ^ 2 := by
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z ≤ 1 := by dsimp only [z]; linarith
  have h1z : 1 - z = ε := by dsimp only [z]; ring
  rw [← h1z]
  let m1 : ℕ := 12 - l
  let m2 : ℕ := 20 - k
  let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
  let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
  let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
  let f1 (t : ℝ) : ℝ := -(c1 * ((m1 : ℝ) * t ^ (m1 - 1))
    + c2 * ((m2 : ℝ) * t ^ (m2 - 1)) + c3 * (((28 : ℕ) : ℝ) * t ^ (28 - 1)))
  let f2 (t : ℝ) : ℝ := -(c1 * ((m1 : ℝ) * ((m1 - 1 : ℕ) : ℝ) * t ^ (m1 - 2))
    + c2 * ((m2 : ℝ) * ((m2 - 1 : ℕ) : ℝ) * t ^ (m2 - 2))
    + c3 * (((28 : ℕ) : ℝ) * ((28 - 1 : ℕ) : ℝ) * t ^ (28 - 2)))
  refine abs_le_sq_one_sub_of_deriv2_4 (f := pbA4 k l) (f' := f1) (f'' := f2)
    (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi
  · unfold pbA4
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  · dsimp only [f1, m1, m2, c1, c2, c3]
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  · intro t _
    unfold pbA4; dsimp only [f1, m1, m2, c1, c2, c3]
    exact (hda_sub4 (hda_const4 0 t) (hda_add4 (hda_add4
      ((hda_pow4 (12 - l) t).const_mul c1)
      ((hda_pow4 (20 - k) t).const_mul c2))
      ((hda_pow4 28 t).const_mul c3))).congr_deriv (by ring)
  · intro t _
    dsimp only [f1, f2]
    exact (hda_neg4 (hda_add4 (hda_add4
      ((hda_pow4_d2 m1 t).const_mul c1)
      ((hda_pow4_d2 m2 t).const_mul c2))
      ((hda_pow4_d2 28 t).const_mul c3))).congr_deriv (by ring)
  · intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1]
    have ht1 : t ≤ 1 := ht.2
    have p1 : 0 ≤ t ^ (m1 - 2) ∧ t ^ (m1 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p2 : 0 ≤ t ^ (m2 - 2) ∧ t ^ (m2 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p3 : 0 ≤ t ^ 26 ∧ t ^ 26 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    rw [abs_le]
    dsimp only [f2, m1, m2, c1, c2, c3] at p1 p2 ⊢
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 ⊢; norm_num; constructor <;> linarith

private lemma abs_pbPoly4_hi {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |pbPoly4 k l (1 - ε)| ≤ 5000 * ε ^ 2 := by
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z ≤ 1 := by dsimp only [z]; linarith
  have h1z : 1 - z = ε := by dsimp only [z]; ring
  rw [← h1z]
  let m1 : ℕ := 12 - l
  let m2 : ℕ := 20 - l
  let m3 : ℕ := 20 - k
  let m4 : ℕ := 28 - k
  let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
  let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
  let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
  let a1 : ℝ := -(6 + 3 * (l : ℝ) / 4)
  let b1 : ℝ := 3 + 3 * (l : ℝ) / 4
  let a2 : ℝ := -(3 * (k : ℝ) / 4)
  let b2 : ℝ := 3 * (k : ℝ) / 4 - 3
  let f1 (t : ℝ) : ℝ :=
    c1 * (a1 * ((m1 : ℝ) * t ^ (m1 - 1)) + b1 * ((m2 : ℝ) * t ^ (m2 - 1)))
    + c2 * (a2 * ((m3 : ℝ) * t ^ (m3 - 1)) + b2 * ((m4 : ℝ) * t ^ (m4 - 1)))
    + c3 * (6 * (((28 : ℕ) : ℝ) * t ^ (28 - 1)) - 9 * (((36 : ℕ) : ℝ) * t ^ (36 - 1)))
  let f2 (t : ℝ) : ℝ :=
    c1 * (a1 * ((m1 : ℝ) * ((m1 - 1 : ℕ) : ℝ) * t ^ (m1 - 2))
      + b1 * ((m2 : ℝ) * ((m2 - 1 : ℕ) : ℝ) * t ^ (m2 - 2)))
    + c2 * (a2 * ((m3 : ℝ) * ((m3 - 1 : ℕ) : ℝ) * t ^ (m3 - 2))
      + b2 * ((m4 : ℝ) * ((m4 - 1 : ℕ) : ℝ) * t ^ (m4 - 2)))
    + c3 * (6 * (((28 : ℕ) : ℝ) * ((28 - 1 : ℕ) : ℝ) * t ^ (28 - 2))
      - 9 * (((36 : ℕ) : ℝ) * ((36 - 1 : ℕ) : ℝ) * t ^ (36 - 2)))
  refine abs_le_sq_one_sub_of_deriv2_4 (f := pbPoly4 k l) (f' := f1) (f'' := f2)
    (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi
  · unfold pbPoly4
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  · dsimp only [f1, m1, m2, m3, m4, c1, c2, c3, a1, b1, a2, b2]
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> norm_num
  · intro t _
    unfold pbPoly4; dsimp only [f1, m1, m2, m3, m4, c1, c2, c3, a1, b1, a2, b2]
    have hp1 := (hda_add4 ((hda_pow4 (12 - l) t).const_mul (-(6 + 3 * (l : ℝ) / 4)))
      ((hda_pow4 (20 - l) t).const_mul (3 + 3 * (l : ℝ) / 4))).const_mul c1
    have hp2 := (hda_add4 ((hda_pow4 (20 - k) t).const_mul (-(3 * (k : ℝ) / 4)))
      ((hda_pow4 (28 - k) t).const_mul (3 * (k : ℝ) / 4 - 3))).const_mul c2
    have hp3 := (hda_sub4 ((hda_pow4 28 t).const_mul 6)
      ((hda_pow4 36 t).const_mul 9)).const_mul c3
    exact (hda_add4 (hda_add4 hp1 hp2) hp3).congr_deriv (by ring)
  · intro t _
    dsimp only [f1, f2]
    have hp1 := (hda_add4 ((hda_pow4_d2 m1 t).const_mul a1)
      ((hda_pow4_d2 m2 t).const_mul b1)).const_mul c1
    have hp2 := (hda_add4 ((hda_pow4_d2 m3 t).const_mul a2)
      ((hda_pow4_d2 m4 t).const_mul b2)).const_mul c2
    have hp3 := (hda_sub4 ((hda_pow4_d2 28 t).const_mul 6)
      ((hda_pow4_d2 36 t).const_mul 9)).const_mul c3
    exact (hda_add4 (hda_add4 hp1 hp2) hp3).congr_deriv (by ring)
  · intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1]
    have ht1 : t ≤ 1 := ht.2
    have p1 : 0 ≤ t ^ (m1 - 2) ∧ t ^ (m1 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p2 : 0 ≤ t ^ (m2 - 2) ∧ t ^ (m2 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p3 : 0 ≤ t ^ (m3 - 2) ∧ t ^ (m3 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p4 : 0 ≤ t ^ (m4 - 2) ∧ t ^ (m4 - 2) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p5 : 0 ≤ t ^ 26 ∧ t ^ 26 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p6 : 0 ≤ t ^ 34 ∧ t ^ 34 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    rw [abs_le]
    dsimp only [f2, m1, m2, m3, m4, c1, c2, c3, a1, b1, a2, b2] at p1 p2 p3 p4 ⊢
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 p3 p4 ⊢; norm_num; constructor <;> linarith

private lemma abs_lagrangeComb4_hi {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x (1 - ε)| ≤ 80000 * √ε * (1 + x ^ 2) := by
  set δ : ℝ := if l ≤ 7 then 0 else 1
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z < 1 := by dsimp only [z]; linarith
  have hz0 : 0 < z := by linarith
  have hz8_lt1 : z ^ 8 < 1 := pow_lt_one₀ hz0.le hz_hi (by decide)
  have h1z8_pos : 0 < 1 - z ^ 8 := sub_pos.2 hz8_lt1
  have h1z8_ge : ε ≤ 1 - z ^ 8 := by
    have hfac : 1 - z ^ 8
        = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7) := by ring
    have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by
      have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 + z ^ 6 + z ^ 7 := by positivity
      linarith
    have h1z : 1 - z = ε := by dsimp only [z]; ring
    rw [hfac, h1z]; exact le_mul_of_one_le_right hε0.le hsum
  have hs3_le : 1 / √(1 - z ^ 8) ^ 3 ≤ 1 / √ε ^ 3 :=
    one_div_le_one_div_of_le (pow_pos (Real.sqrt_pos.2 hε0) 3)
      (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z8_ge) 3)
  have hz4_ge : (1 / 16 : ℝ) ≤ z ^ 4 := by
    calc (1 / 16 : ℝ) = (1 / 2 : ℝ) ^ 4 := by norm_num
      _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
  have hqA : |pbA4 k l z / z ^ 4| ≤ 6400 * ε ^ 2 := by
    rw [abs_div, abs_of_pos (pow_pos hz0 4), div_le_iff₀ (pow_pos hz0 4)]
    have hbA := abs_pbA4_hi hk hl hε0 hε4
    have h1 : 6400 * ε ^ 2 * (1 / 16 : ℝ) ≤ 6400 * ε ^ 2 * z ^ 4 :=
      mul_le_mul_of_nonneg_left hz4_ge (by positivity)
    linarith
  have hqB : |pbPoly4 k l z / z ^ 4| ≤ 80000 * ε ^ 2 := by
    rw [abs_div, abs_of_pos (pow_pos hz0 4), div_le_iff₀ (pow_pos hz0 4)]
    have hbB := abs_pbPoly4_hi hk hl hε0 hε4
    have h1 : 80000 * ε ^ 2 * (1 / 16 : ℝ) ≤ 80000 * ε ^ 2 * z ^ 4 :=
      mul_le_mul_of_nonneg_left hz4_ge (by positivity)
    linarith
  set u := z ^ 8 * x ^ 2 / (1 - z ^ 8)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have he_eq : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) = Real.exp (-u / 2) := by
    dsimp only [u]; congr 1; field_simp [h1z8_pos.ne']
  have hue_le : 2 * u * Real.exp (-u / 2) ≤ 4 := by linarith [mul_exp_neg_half_le4 hu0]
  have he_dlt : |Real.exp (-u / 2) - δ| ≤ 1 := by
    have he0 : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
    have he1 : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    dsimp only [δ]; split_ifs <;> (rw [abs_le]; constructor <;> linarith)
  unfold lagrangeComb4
  rw [show z ^ 8 * x ^ 2 / (1 - z ^ 8) = u from rfl, he_eq, abs_mul,
    abs_of_pos (one_div_pos.2 (pow_pos (Real.sqrt_pos.2 h1z8_pos) 3))]
  have ht1 : |2 * u * Real.exp (-u / 2) * (pbA4 k l z / z ^ 4)| ≤ 25600 * ε ^ 2 := by
    rw [abs_mul, abs_of_nonneg (by positivity)]
    calc 2 * u * Real.exp (-u / 2) * |pbA4 k l z / z ^ 4|
        ≤ 4 * (6400 * ε ^ 2) := mul_le_mul hue_le hqA (abs_nonneg _) (by norm_num)
      _ = 25600 * ε ^ 2 := by ring
  have ht2 : |(2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly4 k l z / z ^ 4)| ≤ 54000 * ε ^ 2 := by
    rw [mul_assoc, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3), abs_mul]
    calc (2 / 3 : ℝ) * (|Real.exp (-u / 2) - δ| * |pbPoly4 k l z / z ^ 4|)
        ≤ (2 / 3) * (1 * (80000 * ε ^ 2)) :=
          mul_le_mul_of_nonneg_left
            (mul_le_mul he_dlt hqB (abs_nonneg _) zero_le_one) (by norm_num)
      _ ≤ 54000 * ε ^ 2 := by nlinarith [sq_nonneg ε]
  have hsub := abs_sub_le (2 * u * Real.exp (-u / 2) * (pbA4 k l z / z ^ 4)) 0
    ((2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly4 k l z / z ^ 4))
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hnum_le : |2 * u * Real.exp (-u / 2) * (pbA4 k l z / z ^ 4)
      - (2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly4 k l z / z ^ 4)|
      ≤ 80000 * ε ^ 2 := by linarith [sq_nonneg ε]
  have hε2_div : (1 / √ε ^ 3) * (80000 * ε ^ 2) = 80000 * √ε := by
    have hs0 : √ε ≠ 0 := (Real.sqrt_pos.2 hε0).ne'
    have hsq2 : √ε ^ 2 = ε := Real.sq_sqrt hε0.le
    have hε2 : ε ^ 2 = √ε ^ 4 := by
      calc ε ^ 2 = (√ε ^ 2) ^ 2 := by rw [hsq2]
        _ = √ε ^ 4 := by ring
    rw [hε2]; field_simp [hs0]
  calc (1 / √(1 - z ^ 8) ^ 3) * |2 * u * Real.exp (-u / 2) * (pbA4 k l z / z ^ 4)
          - (2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly4 k l z / z ^ 4)|
      ≤ (1 / √ε ^ 3) * (80000 * ε ^ 2) :=
        mul_le_mul hs3_le hnum_le (abs_nonneg _) (by positivity)
    _ = 80000 * √ε := hε2_div
    _ ≤ 80000 * √ε * (1 + x ^ 2) :=
        le_mul_of_one_le_right (by positivity) (by linarith [sq_nonneg x])

private lemma abs_lagrangeComb4_lo_ht2_low {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 0)
      * (pbPoly4 k l ε / ε ^ 4)| ≤ 15 * √ε * (1 + x ^ 2) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε8 : (1 / 2 : ℝ) ≤ 1 - ε ^ 8 := by
    have : ε ^ 8 ≤ (1 / 4 : ℝ) ^ 8 := pow_le_pow_left₀ hε0.le hε4 8
    linarith [show (1 / 4 : ℝ) ^ 8 ≤ 1 / 2 by norm_num]
  have he_le1 : Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) ≤ 1 :=
    Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.2 (mul_nonneg (pow_nonneg hε0.le 8) (sq_nonneg x))) (by linarith))
  have h23e : (2 / 3 : ℝ) * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) ≤ 1 := by linarith
  rw [sub_zero, abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3),
    abs_of_pos (Real.exp_pos _)]
  have hε2_le : ε ^ 2 ≤ √ε := (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
  have hq_lo : |pbPoly4 k l ε / ε ^ 4| ≤ 15 * ε ^ 2 := by
    let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
    let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
    let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
    let Q : ℝ :=
      c1 * ((-(6 + 3 * (l : ℝ) / 4)) * ε ^ (6 - l) + (3 + 3 * (l : ℝ) / 4) * ε ^ (14 - l))
      + c2 * ((-(3 * (k : ℝ) / 4)) * ε ^ (14 - k) + (3 * (k : ℝ) / 4 - 3) * ε ^ (22 - k))
      + c3 * (6 * ε ^ 22 - 9 * ε ^ 30)
    have hrew : pbPoly4 k l ε / ε ^ 4 = ε ^ 2 * Q := by
      unfold pbPoly4; dsimp only [Q, c1, c2, c3]
      rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
        (norm_num; field_simp [hε0.ne'])
    rw [hrew, abs_mul, abs_of_nonneg (sq_nonneg ε), mul_comm]
    refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg ε)
    have p1 := pow_le_one₀ hε0.le hε1 (n := 6 - l)
    have p2 := pow_le_one₀ hε0.le hε1 (n := 14 - l)
    have p3 := pow_le_one₀ hε0.le hε1 (n := 14 - k)
    have p4 := pow_le_one₀ hε0.le hε1 (n := 22 - k)
    have p5 := pow_le_one₀ hε0.le hε1 (n := 22)
    have p6 := pow_le_one₀ hε0.le hε1 (n := 30)
    have q1 := pow_nonneg hε0.le (6 - l)
    have q2 := pow_nonneg hε0.le (14 - l)
    have q3 := pow_nonneg hε0.le (14 - k)
    have q4 := pow_nonneg hε0.le (22 - k)
    have q5 := pow_nonneg hε0.le 22
    have q6 := pow_nonneg hε0.le 30
    rw [abs_le]; dsimp only [Q, c1, c2, c3]
    rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl
    all_goals
      simp only [Nat.reduceSub] at p1 p2 p3 p4 q1 q2 q3 q4 ⊢
      norm_num; constructor <;> linarith
  calc (2 / 3 : ℝ) * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * |pbPoly4 k l ε / ε ^ 4|
      ≤ 1 * (15 * ε ^ 2) := mul_le_mul h23e hq_lo (abs_nonneg _) zero_le_one
    _ ≤ 15 * √ε * (1 + x ^ 2) := by
        nlinarith [sq_nonneg x, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma abs_lagrangeComb4_lo_ht2_high {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 8 ∨ l = 10 ∨ l = 12) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 1)
      * (pbPoly4 k l ε / ε ^ 4)| ≤ 15 * √ε * (1 + x ^ 2) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε8 : (1 / 2 : ℝ) ≤ 1 - ε ^ 8 := by
    have : ε ^ 8 ≤ (1 / 4 : ℝ) ^ 8 := pow_le_pow_left₀ hε0.le hε4 8
    linarith [show (1 / 4 : ℝ) ^ 8 ≤ 1 / 2 by norm_num]
  set u := ε ^ 8 * x ^ 2 / (1 - ε ^ 8)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have hu_le : u ≤ 2 * ε ^ 8 * x ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by linarith)]
    nlinarith [mul_nonneg (pow_nonneg hε0.le 8) (sq_nonneg x)]
  rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3),
    abs_div, abs_of_pos (pow_pos hε0 4)]
  have he_sub : |Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 1| ≤ ε ^ 8 * x ^ 2 := by
    have he_eq : Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [(show (0 : ℝ) < 1 - ε ^ 8 by linarith).ne']
    rw [he_eq, abs_of_nonpos (by linarith [Real.exp_le_one_iff.2 (by linarith : -u / 2 ≤ 0)])]
    linarith [Real.add_one_le_exp (-u / 2), hu_le]
  have hbB : |pbPoly4 k l ε| ≤ 15 := by
    have p1 := pow_le_one₀ hε0.le hε1 (n := 12 - l)
    have p2 := pow_le_one₀ hε0.le hε1 (n := 20 - l)
    have p3 := pow_le_one₀ hε0.le hε1 (n := 20 - k)
    have p4 := pow_le_one₀ hε0.le hε1 (n := 28 - k)
    have p5 := pow_le_one₀ hε0.le hε1 (n := 28)
    have p6 := pow_le_one₀ hε0.le hε1 (n := 36)
    have q1 := pow_nonneg hε0.le (12 - l)
    have q2 := pow_nonneg hε0.le (20 - l)
    have q3 := pow_nonneg hε0.le (20 - k)
    have q4 := pow_nonneg hε0.le (28 - k)
    have q5 := pow_nonneg hε0.le 28
    have q6 := pow_nonneg hε0.le 36
    rw [abs_le]; unfold pbPoly4
    rcases hl with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl
    all_goals
      simp only [Nat.reduceSub] at p1 p2 p3 p4 q1 q2 q3 q4 ⊢
      norm_num; constructor <;> linarith
  have hε4_le : ε ^ 4 ≤ √ε := (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
  have h1 : (2 / 3 : ℝ) * |Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 1|
      ≤ ε ^ 8 * x ^ 2 := by
    have ha0 := abs_nonneg (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 1)
    linarith
  calc (2 / 3 : ℝ) * |Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - 1|
        * (|pbPoly4 k l ε| / ε ^ 4)
      ≤ (ε ^ 8 * x ^ 2) * (15 / ε ^ 4) :=
        mul_le_mul h1 (div_le_div_of_nonneg_right hbB (by positivity))
          (by positivity) (by positivity)
    _ = 15 * ε ^ 4 * x ^ 2 := by rw [mul_div_assoc', div_eq_iff (pow_ne_zero 4 hε0.ne')]; ring
    _ ≤ 15 * √ε * (1 + x ^ 2) :=
        mul_le_mul (by linarith) (by linarith) (sq_nonneg x) (by positivity)

private lemma abs_lagrangeComb4_lo {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x ε| ≤ 300 * √ε * (1 + x ^ 2) := by
  set δ : ℝ := if l ≤ 7 then 0 else 1
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε8 : (1 / 2 : ℝ) ≤ 1 - ε ^ 8 := by
    have : ε ^ 8 ≤ (1 / 4 : ℝ) ^ 8 := pow_le_pow_left₀ hε0.le hε4 8
    linarith [show (1 / 4 : ℝ) ^ 8 ≤ 1 / 2 by norm_num]
  have hs_ge : (1 / 2 : ℝ) ≤ √(1 - ε ^ 8) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    exact Real.sqrt_le_sqrt (by linarith)
  have hs3_le8 : 1 / √(1 - ε ^ 8) ^ 3 ≤ 8 := by
    have hs3_ge : (1 / 8 : ℝ) ≤ √(1 - ε ^ 8) ^ 3 := by
      rw [show (1 / 8 : ℝ) = (1 / 2 : ℝ) ^ 3 by norm_num]
      exact pow_le_pow_left₀ (by norm_num) hs_ge 3
    rw [div_le_iff₀ (pow_pos (by linarith) 3)]; linarith
  have hbA_lo : |pbA4 k l ε| ≤ 2 := by
    have p1 : 0 ≤ ε ^ (12 - l) ∧ ε ^ (12 - l) ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    have p2 : 0 ≤ ε ^ (20 - k) ∧ ε ^ (20 - k) ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    have p3 : 0 ≤ ε ^ 28 ∧ ε ^ 28 ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    rw [abs_le]; unfold pbA4
    rcases hk with rfl | rfl | rfl <;>
      rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 ⊢; norm_num; constructor <;> linarith
  set u := ε ^ 8 * x ^ 2 / (1 - ε ^ 8)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have hu_le : u ≤ 2 * ε ^ 8 * x ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by linarith)]
    nlinarith [mul_nonneg (pow_nonneg hε0.le 8) (sq_nonneg x)]
  have he_le1 : Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) ≤ 1 :=
    Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.2 (mul_nonneg (pow_nonneg hε0.le 8) (sq_nonneg x))) (by linarith))
  have ht1 : |2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * (pbA4 k l ε / ε ^ 4)|
      ≤ 8 * √ε * (1 + x ^ 2) := by
    rw [abs_mul, abs_mul, abs_of_nonneg (by positivity), abs_of_pos (Real.exp_pos _),
      abs_div, abs_of_pos (pow_pos hε0 4)]
    have h1 : 2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) ≤ 4 * ε ^ 8 * x ^ 2 := by
      nlinarith [Real.exp_pos (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8)))]
    have h2 : |pbA4 k l ε| / ε ^ 4 ≤ 2 / ε ^ 4 :=
      div_le_div_of_nonneg_right hbA_lo (by positivity)
    have hε4_le : ε ^ 4 ≤ √ε :=
      (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
    calc 2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * (|pbA4 k l ε| / ε ^ 4)
        ≤ (4 * ε ^ 8 * x ^ 2) * (2 / ε ^ 4) :=
          mul_le_mul h1 h2 (by positivity) (by positivity)
      _ = 8 * ε ^ 4 * x ^ 2 := by rw [mul_div_assoc', div_eq_iff (pow_ne_zero 4 hε0.ne')]; ring
      _ ≤ 8 * √ε * (1 + x ^ 2) :=
          mul_le_mul (by linarith) (by linarith) (sq_nonneg x) (by positivity)
  have ht2 : |(2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - δ)
      * (pbPoly4 k l ε / ε ^ 4)| ≤ 15 * √ε * (1 + x ^ 2) := by
    rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_low hk (Or.inl rfl) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_low hk (Or.inr (Or.inl rfl)) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_low hk (Or.inr (Or.inr (Or.inl rfl))) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_low hk (Or.inr (Or.inr (Or.inr rfl))) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_high hk (Or.inl rfl) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_high hk (Or.inr (Or.inl rfl)) hε0 hε4 x
    · simpa [δ] using abs_lagrangeComb4_lo_ht2_high hk (Or.inr (Or.inr rfl)) hε0 hε4 x
  unfold lagrangeComb4
  rw [show ε ^ 8 * x ^ 2 / (1 - ε ^ 8) = u from rfl, abs_mul,
    abs_of_pos (one_div_pos.2 (pow_pos (by linarith) 3))]
  have hsub := abs_sub_le
    (2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * (pbA4 k l ε / ε ^ 4)) 0
    ((2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - δ) * (pbPoly4 k l ε / ε ^ 4))
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hsum : |2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * (pbA4 k l ε / ε ^ 4)
      - (2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - δ)
          * (pbPoly4 k l ε / ε ^ 4)| ≤ 23 * √ε * (1 + x ^ 2) := by linarith
  calc (1 / √(1 - ε ^ 8) ^ 3)
        * |2 * u * Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) * (pbA4 k l ε / ε ^ 4)
          - (2 / 3) * (Real.exp (-(ε ^ 8 * x ^ 2) / (2 * (1 - ε ^ 8))) - δ)
              * (pbPoly4 k l ε / ε ^ 4)|
      ≤ 8 * (23 * √ε * (1 + x ^ 2)) := mul_le_mul hs3_le8 hsum (abs_nonneg _) (by norm_num)
    _ ≤ 300 * √ε * (1 + x ^ 2) := by
        nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma abs_lagrangeComb4_diff_le {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(cGauss / 2) * (lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x (1 - ε)
        - lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x ε)|
      ≤ 90000 * √ε * (1 + x ^ 2) := by
  have hc_lt1 : cGauss / 2 ≤ 1 := by
    have hc := cGauss_lt; unfold nearGauss4CHi nearGauss4Scale8 at hc; linarith
  have hhi := abs_lagrangeComb4_hi hk hl hε0 hε4 x
  have hlo := abs_lagrangeComb4_lo hk hl hε0 hε4 x
  rw [abs_mul, abs_of_pos (div_pos cGauss_pos two_pos)]
  have hsub := abs_sub_le (lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x (1 - ε)) 0
    (lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x ε)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  calc (cGauss / 2) * |lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x (1 - ε)
        - lagrangeComb4 k l (if l ≤ 7 then 0 else 1) x ε|
      ≤ 1 * (80300 * √ε * (1 + x ^ 2)) :=
        mul_le_mul hc_lt1 (by linarith) (abs_nonneg _) zero_le_one
    _ ≤ 90000 * √ε * (1 + x ^ 2) := by
        nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma integral_multQ4_poly_low {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |(cGauss / 2) * (∫ z in ε..(1 - ε), (-24 * z ^ 15 * multQ4 k l z))
        - (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))|
      ≤ 200 * √ε := by
  let P (z : ℝ) : ℝ :=
    let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
    let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
    let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
    24 * (c1 * z ^ (7 - l) + c2 * z ^ (15 - k) + c3 * z ^ 23)
  let F (z : ℝ) : ℝ :=
    let c1 : ℝ := 16 / (((l : ℝ) + 8 - (k : ℝ)) * ((l : ℝ) + 16))
    let c2 : ℝ := -16 / (((l : ℝ) + 8 - (k : ℝ)) * ((k : ℝ) + 8))
    let c3 : ℝ := 16 / (((l : ℝ) + 16) * ((k : ℝ) + 8))
    24 * (c1 * z ^ (8 - l) / ((8 - l : ℕ) : ℝ)
      + c2 * z ^ (16 - k) / ((16 - k : ℕ) : ℝ) + c3 * z ^ 24 / 24)
  have hP_eq : ∀ z ∈ Set.uIcc ε (1 - ε), -24 * z ^ 15 * multQ4 k l z = P z := fun z hz ↦ by
    rw [Set.uIcc_of_le (by linarith)] at hz
    have hz0 : z ≠ 0 := (lt_of_lt_of_le hε0 hz.1).ne'
    dsimp only [P]; unfold multQ4 multW4
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;>
      (norm_num; field_simp [hz0]; ring)
  have hdF : ∀ z : ℝ, HasDerivAt F (P z) z := fun z ↦ by
    dsimp only [F, P]
    exact ((hda_add4 (hda_add4
      (((hda_pow4 (8 - l) z).const_mul _).div_const _)
      (((hda_pow4 (16 - k) z).const_mul _).div_const _))
      (((hda_pow4 24 z).const_mul _).div_const 24)).const_mul 24).congr_deriv
      (by rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;>
        (norm_num; ring))
  have hcontP : Continuous P := by dsimp only [P]; fun_prop
  have hftc_full := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1)
    (f := F) (fun z _ ↦ hdF z) (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 1)
  have hF01 : F 1 - F 0 = 16 / ((8 - (l : ℝ)) * (16 - (k : ℝ))) := by
    dsimp only [F]
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> norm_num
  rw [hF01] at hftc_full
  have hadj1 := intervalIntegral.integral_add_adjacent_intervals
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 ε)
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) ε (1 - ε))
  have hadj2 := intervalIntegral.integral_add_adjacent_intervals
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 (1 - ε))
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) (1 - ε) 1)
  have hsplit : (∫ z in ε..(1 - ε), P z) - 16 / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
      = -(∫ z in (0 : ℝ)..ε, P z) - ∫ z in (1 - ε)..1, P z := by
    linarith [hftc_full, hadj1, hadj2]
  have hP_le : ∀ z ∈ Set.Icc (0 : ℝ) 1, |P z| ≤ 80 := fun z hz ↦ by
    have p1 := pow_le_one₀ hz.1 hz.2 (n := 7 - l)
    have p2 := pow_le_one₀ hz.1 hz.2 (n := 15 - k)
    have p3 := pow_le_one₀ hz.1 hz.2 (n := 23)
    have q1 := pow_nonneg hz.1 (7 - l)
    have q2 := pow_nonneg hz.1 (15 - k)
    have q3 := pow_nonneg hz.1 23
    rw [abs_le]; dsimp only [P]
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 q1 q2 ⊢; norm_num; constructor <;> linarith
  have hb1 : |∫ z in (0 : ℝ)..ε, P z| ≤ 80 * ε := by
    have hn := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := ε) (f := P)
      (C := 80) fun z hz ↦ by
        rw [Set.uIoc_of_le hε0.le] at hz
        rw [Real.norm_eq_abs]; exact hP_le z ⟨hz.1.le, hz.2.trans (by linarith)⟩
    simpa [Real.norm_eq_abs, sub_zero, abs_of_pos hε0] using hn
  have hb2 : |∫ z in (1 - ε)..1, P z| ≤ 80 * ε := by
    have hn := intervalIntegral.norm_integral_le_of_norm_le_const (a := 1 - ε) (b := 1) (f := P)
      (C := 80) fun z hz ↦ by
        rw [Set.uIoc_of_le (by linarith)] at hz
        rw [Real.norm_eq_abs]; exact hP_le z ⟨by linarith [hz.1], hz.2⟩
    have hlen : |(1 : ℝ) - (1 - ε)| = ε := by ring_nf; exact abs_of_pos hε0
    rw [Real.norm_eq_abs, hlen] at hn; exact hn
  rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) hP_eq]
  have hrew : (cGauss / 2) * (∫ z in ε..(1 - ε), P z)
        - (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
      = (cGauss / 2) * ((∫ z in ε..(1 - ε), P z) - 16 / ((8 - (l : ℝ)) * (16 - (k : ℝ)))) := by
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> (norm_num; ring)
  rw [hrew, hsplit, abs_mul, abs_of_pos (div_pos cGauss_pos two_pos)]
  have hsub := abs_sub_le (-(∫ z in (0 : ℝ)..ε, P z)) 0 (∫ z in (1 - ε)..1, P z)
  rw [sub_zero, zero_sub, abs_neg, abs_neg] at hsub
  have hc_lt1 : cGauss / 2 ≤ 1 := by
    have hc := cGauss_lt; unfold nearGauss4CHi nearGauss4Scale8 at hc; linarith
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  calc (cGauss / 2) * |-(∫ z in (0 : ℝ)..ε, P z) - ∫ z in (1 - ε)..1, P z|
      ≤ 1 * (160 * ε) := mul_le_mul hc_lt1 (by linarith) (abs_nonneg _) zero_le_one
    _ ≤ 200 * √ε := by linarith

lemma continuousOn_multQ4 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {a b : ℝ} (ha : 0 < a) :
    ContinuousOn (multQ4 k l) (Set.Icc a b) := by
  have hEq : Set.EqOn (fun z : ℝ ↦ pbA4 k l z / z ^ 20) (multQ4 k l) (Set.Icc a b) := by
    intro z hz
    have hz0 : z ≠ 0 := (lt_of_lt_of_le ha hz.1).ne'
    have h1 := pbA4_div_pow4 hk hl hz0
    field_simp [hz0] at h1 ⊢
    linarith
  refine (ContinuousOn.div (by unfold pbA4; fun_prop) (by fun_prop) ?_).congr hEq.symm
  intro z hz
  exact pow_ne_zero 20 (lt_of_lt_of_le ha hz.1).ne'

lemma continuousOn_chiTheta2_4 {a b : ℝ} (ha : 0 ≤ a) (hb : b < 1) (y : ℝ) :
    ContinuousOn (fun z : ℝ ↦ chiTheta'' (z ^ 8) y) (Set.Icc a b) := by
  unfold chiTheta'' h4Hermite
  have hs_c : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 8) ^ 5) (Set.Icc a b) :=
    ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
      fun z hz ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (ha.trans hz.1) (hz.2.trans_lt hb) (by decide)))).ne'
  have hu_c : ContinuousOn (fun z : ℝ ↦ z ^ 8 * y ^ 2 / (1 - z ^ 8)) (Set.Icc a b) :=
    ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
      (sub_pos.2 (pow_lt_one₀ (ha.trans hz.1) (hz.2.trans_lt hb) (by decide))).ne'
  have hh_c : ContinuousOn (fun z : ℝ ↦
      ((z ^ 8 * y ^ 2 / (1 - z ^ 8)) ^ 2 - 6 * (z ^ 8 * y ^ 2 / (1 - z ^ 8)) + 3)
        * Real.exp (-(z ^ 8 * y ^ 2 / (1 - z ^ 8)) / 2)) (Set.Icc a b) :=
    (((hu_c.pow 2).sub (continuousOn_const.mul hu_c)).add continuousOn_const).mul
      (ContinuousOn.rexp (hu_c.neg.div_const 2))
  exact (ContinuousOn.pow (by fun_prop) 8).mul ((hs_c.mul hh_c).sub continuousOn_const)

/-- Decomposition of `kernelJ4 k l ε x` for `ℓ ∈ {0, 2, 4, 6}` into `g_∞ - I_ε(x) + O(√ε)`. -/
private lemma kernelJ4_decomp_low {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |kernelJ4 k l ε x - ((8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
        - (cGauss / 2) * ∫ z in ε..(1 - ε), (nearGaussK8z7 k l z / √(1 - z ^ 8))
            * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))|
      ≤ 100000 * √ε * (1 + x ^ 2) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hl7 : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12 := by
    rcases hl with rfl | rfl | rfl | rfl <;> simp
  let fChi (z : ℝ) : ℝ := 8 * z ^ 7 * multQ4 k l z * chiTheta'' (z ^ 8) x
  let fK (z : ℝ) : ℝ := (nearGaussK8z7 k l z / √(1 - z ^ 8))
    * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
  let fP (z : ℝ) : ℝ := -24 * z ^ 15 * multQ4 k l z
  have hcont_chi : ContinuousOn fChi (Set.Icc ε (1 - ε)) :=
    ((ContinuousOn.mul (by fun_prop) (continuousOn_multQ4 hk hl7 hε0))).mul
      (continuousOn_chiTheta2_4 hε0.le (by linarith) x)
  have hcont_K : ContinuousOn fK (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
        (by linarith [hz.2]) (by decide)))).ne')
      (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
        mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne'))
    unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  have hcont_P : ContinuousOn fP (Set.Icc ε (1 - ε)) :=
    ContinuousOn.mul (by fun_prop) (continuousOn_multQ4 hk hl7 hε0)
  have hi_chi := iInt_Icc4 hab hcont_chi
  have hi_K := iInt_Icc4 hab hcont_K
  have hi_P := iInt_Icc4 hab hcont_P
  have hftcL := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
    (f := lagrangeComb4 k l 0 x)
    (f' := fun z ↦ -fChi z - fK z + fP z)
    (fun z hz ↦ by
      rw [Set.uIcc_of_le hab] at hz
      refine (hasDerivAt_lagrangeComb4 hk hl7 0 x (lt_of_lt_of_le hε0 hz.1)
        (by linarith [hz.2])).congr_deriv ?_
      have h1z8 : 0 < 1 - z ^ 8 := sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))
      have hs0 : √(1 - z ^ 8) ≠ 0 := (Real.sqrt_pos.2 h1z8).ne'
      dsimp only [fChi, fK, fP]; unfold chiTheta''; field_simp [hs0]; ring)
    (((hi_chi.neg).sub hi_K).add hi_P)
  have had1 := intervalIntegral.integral_add ((hi_chi.neg).sub hi_K) hi_P
  have had2 := intervalIntegral.integral_sub hi_chi.neg hi_K
  have had3 : ∫ z in ε..(1 - ε), -fChi z = -(∫ z in ε..(1 - ε), fChi z) :=
    intervalIntegral.integral_neg
  simp only [Pi.neg_apply] at had1 had2
  have hid_J : kernelJ4 k l ε x - ((8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
        - (cGauss / 2) * ∫ z in ε..(1 - ε), fK z)
      = -((cGauss / 2) * (lagrangeComb4 k l 0 x (1 - ε) - lagrangeComb4 k l 0 x ε))
        + ((cGauss / 2) * (∫ z in ε..(1 - ε), fP z)
            - (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))) := by
    unfold kernelJ4; dsimp only [fChi] at hftcL had1 had2 had3
    linear_combination -(cGauss / 2) * hftcL + (cGauss / 2) * had1
      + (cGauss / 2) * had2 + (cGauss / 2) * had3
  dsimp only [fK] at hid_J
  rw [hid_J]
  have hbL := abs_lagrangeComb4_diff_le hk hl7 hε0 hε4 x
  have hl_ite : (if l ≤ 7 then (0 : ℝ) else 1) = 0 := by
    rcases hl with rfl | rfl | rfl | rfl <;> norm_num
  rw [hl_ite] at hbL
  have hbP := integral_multQ4_poly_low hk hl hε0 hε4
  dsimp only [fP]
  have hadd := abs_add_le
    (-((cGauss / 2) * (lagrangeComb4 k l 0 x (1 - ε) - lagrangeComb4 k l 0 x ε)))
    ((cGauss / 2) * (∫ z in ε..(1 - ε), (-24 * z ^ 15 * multQ4 k l z))
      - (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ))))
  rw [abs_neg] at hadd
  have hs0 : 0 ≤ √ε := Real.sqrt_nonneg ε
  have hsx : 0 ≤ √ε * x ^ 2 := mul_nonneg hs0 (sq_nonneg x)
  linarith

/-- Decomposition of `kernelJ4 k l ε x` for `ℓ ∈ {8, 10, 12}` into `kernelJ4 k l ε 0 + I_ε(x)`. -/
private lemma kernelJ4_decomp_high {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 8 ∨ l = 10 ∨ l = 12) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |kernelJ4 k l ε x - (kernelJ4 k l ε 0
        + (cGauss / 2) * ∫ z in ε..(1 - ε), (nearGaussK8z7 k l z / √(1 - z ^ 8))
            * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))))|
      ≤ 100000 * √ε * (1 + x ^ 2) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hl7 : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12 := by
    rcases hl with rfl | rfl | rfl <;> simp
  let fChi (y z : ℝ) : ℝ := 8 * z ^ 7 * multQ4 k l z * chiTheta'' (z ^ 8) y
  let fK (z : ℝ) : ℝ := (nearGaussK8z7 k l z / √(1 - z ^ 8))
    * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
  have hcont_chi : ∀ y : ℝ, ContinuousOn (fChi y) (Set.Icc ε (1 - ε)) := fun y ↦
    ((ContinuousOn.mul (by fun_prop) (continuousOn_multQ4 hk hl7 hε0))).mul
      (continuousOn_chiTheta2_4 hε0.le (by linarith) y)
  have hcont_K : ContinuousOn fK (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
        (by linarith [hz.2]) (by decide)))).ne')
      (continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
        fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne')))
    unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl <;>
      (simp only [Nat.reduceLeDiff, ↓reduceIte];
       refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
         (by fun_prop));
       exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
         pow_ne_zero _ (lt_of_lt_of_le hε0 hz.1).ne')
  have hi_x := iInt_Icc4 hab (hcont_chi x)
  have hi_0 := iInt_Icc4 hab (hcont_chi 0)
  have hi_K := iInt_Icc4 hab hcont_K
  have hftcL := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
    (f := lagrangeComb4 k l 1 x)
    (f' := fun z ↦ -(fChi x z - fChi 0 z) + fK z)
    (fun z hz ↦ by
      rw [Set.uIcc_of_le hab] at hz
      refine (hasDerivAt_lagrangeComb4 hk hl7 1 x (lt_of_lt_of_le hε0 hz.1)
        (by linarith [hz.2])).congr_deriv ?_
      have h1z8 : 0 < 1 - z ^ 8 := sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))
      have hs0 : √(1 - z ^ 8) ≠ 0 := (Real.sqrt_pos.2 h1z8).ne'
      dsimp only [fChi, fK]; unfold chiTheta''
      have hh0 : h4Hermite (z ^ 8 * 0 ^ 2 / (1 - z ^ 8)) = 3 := by simp [h4Hermite]
      rw [hh0]; field_simp [hs0]; ring)
    (((hi_x.sub hi_0).neg).add hi_K)
  have had1 := intervalIntegral.integral_add ((hi_x.sub hi_0).neg) hi_K
  have had2 : ∫ z in ε..(1 - ε), -(fChi x z - fChi 0 z)
      = -(∫ z in ε..(1 - ε), (fChi x z - fChi 0 z)) := intervalIntegral.integral_neg
  have had3 := intervalIntegral.integral_sub hi_x hi_0
  simp only [Pi.neg_apply] at had1
  have hid_J : kernelJ4 k l ε x - (kernelJ4 k l ε 0 + (cGauss / 2) * ∫ z in ε..(1 - ε), fK z)
      = -((cGauss / 2) * (lagrangeComb4 k l 1 x (1 - ε) - lagrangeComb4 k l 1 x ε)) := by
    unfold kernelJ4; dsimp only [fChi] at hftcL had1 had2 had3
    linear_combination -(cGauss / 2) * hftcL + (cGauss / 2) * had1
      + (cGauss / 2) * had2 - (cGauss / 2) * had3
  dsimp only [fK] at hid_J
  rw [hid_J, abs_neg]
  have hbL := abs_lagrangeComb4_diff_le hk hl7 hε0 hε4 x
  have hl_ite : (if l ≤ 7 then (0 : ℝ) else 1) = 1 := by rcases hl with rfl | rfl | rfl <;> norm_num
  rw [hl_ite] at hbL
  have hs0 : 0 ≤ √ε := Real.sqrt_nonneg ε
  have hsx : 0 ≤ √ε * x ^ 2 := mul_nonneg hs0 (sq_nonneg x)
  linarith

/-- Deterministic centering scalar `c_{k,ℓ}^{(ε)}` (independent of `x`) for `kernelJ4 k l ε`. -/
def cCenter4 (k l : ℕ) (ε : ℝ) : ℝ :=
  if l ≤ 7 then
    (nearGauss4CenterAux k l : ℝ) / (nearGauss4Scale7 : ℝ)
  else
    kernelJ4 k l ε 0 + (nearGauss4CenterAux k l : ℝ) / (4 * (nearGauss4Scale7 : ℝ))

lemma cCenter4_eq_of_mem_246 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 2 ∨ l = 4 ∨ l = 6) (ε : ℝ) :
    cCenter4 k l ε = ((nearGauss4Env k l).2.2 : ℝ) / (nearGauss4Scale7 : ℝ) := by
  unfold cCenter4 nearGauss4CenterAux nearGauss4Env
  rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> simp

private lemma checkEnv4Low_of_mem {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) : checkEnv4Low k l = true := by
  have h := checkNearGauss4Envelopes_ok
  unfold checkNearGauss4Envelopes at h
  rw [List.all_eq_true] at h
  have hk_m : k ∈ ([2, 4, 6] : List ℕ) := by rcases hk with rfl | rfl | rfl <;> decide
  have hl_m : l ∈ ([0, 2, 4] : List ℕ) := by rcases hl with rfl | rfl | rfl <;> decide
  have hk_ok := h k hk_m
  simp only [Bool.and_eq_true, List.all_eq_true] at hk_ok
  exact hk_ok.1 l hl_m

private lemma checkEnv4High_of_mem {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12) : checkEnv4High k l = true := by
  have h := checkNearGauss4Envelopes_ok
  unfold checkNearGauss4Envelopes at h
  rw [List.all_eq_true] at h
  have hk_m : k ∈ ([2, 4, 6] : List ℕ) := by rcases hk with rfl | rfl | rfl <;> decide
  have hl_m : l ∈ ([6, 8, 10, 12] : List ℕ) := by
    rcases hl with rfl | rfl | rfl | rfl <;> decide
  have hk_ok := h k hk_m
  simp only [Bool.and_eq_true, List.all_eq_true] at hk_ok
  exact hk_ok.2 l hl_m

private lemma tier_tables_ok :
    nearGauss4Tier0.length = 960 ∧
    nearGauss4Tier1.length = 480 ∧
    nearGauss4Tier2.length = 255 ∧
    checkListWithIdx4 (checkTierCell4 (1024 ^ 8)) 0 nearGauss4Tier0 = true ∧
    checkListWithIdx4 (checkTierCell4 (8192 ^ 8)) 7680 nearGauss4Tier1 = true ∧
    checkListWithIdx4 (checkTierCell4 (65536 ^ 8)) 65280 nearGauss4Tier2 = true := by
  have hl0 : nearGauss4Tier0.length = 960 := by decide +kernel
  have hl1 : nearGauss4Tier1.length = 480 := by decide +kernel
  have hl2 : nearGauss4Tier2.length = 255 := by decide +kernel
  have hc0 : checkListWithIdx4 (checkTierCell4 (1024 ^ 8)) 0 nearGauss4Tier0 = true := by
    decide +kernel
  have hc1 : checkListWithIdx4 (checkTierCell4 (8192 ^ 8)) 7680 nearGauss4Tier1 = true := by
    decide +kernel
  have hc2 : checkListWithIdx4 (checkTierCell4 (65536 ^ 8)) 65280 nearGauss4Tier2 = true := by
    decide +kernel
  exact ⟨hl0, hl1, hl2, hc0, hc1, hc2⟩

private lemma checkListWithIdx4_tail {p : ℕ → Int × Int × Int → Bool} {u : ℕ}
    {rows : List (Int × Int × Int)} (hne : rows ≠ [])
    (h : checkListWithIdx4 p u rows = true) :
    checkListWithIdx4 p (u + 1) rows.tail = true := by
  cases rows with
  | nil => exact absurd rfl hne
  | cons _ _ =>
    unfold checkListWithIdx4 at h
    simp only [Bool.and_eq_true] at h
    exact h.2

/-- Generic upper-bound quadrature lemma along a `List (Int × Int × Int)` of uniform cells. -/
private lemma integral_le_sumListWithIdx4 {Dt : ℝ} (hDt : 0 < Dt) {g : ℝ → ℝ}
    (f : ℕ → Int × Int × Int → Int) (p : ℕ → Int × Int × Int → Bool)
    {C : ℝ} (hC : 0 < C) :
    ∀ (u : ℕ) (rows : List (Int × Int × Int)),
      checkListWithIdx4 p u rows = true →
      ContinuousOn g (Set.Icc ((u : ℝ) / Dt) (((u + rows.length : ℕ) : ℝ) / Dt)) →
      (∀ (u' : ℕ) (row : Int × Int × Int), u ≤ u' → u' < u + rows.length → p u' row = true →
        ∀ z ∈ Set.Icc ((u' : ℝ) / Dt) (((u' + 1 : ℕ) : ℝ) / Dt),
          g z ≤ (f u' row : ℝ) / C) →
      ∫ z in ((u : ℝ) / Dt)..(((u + rows.length : ℕ) : ℝ) / Dt), g z
        ≤ (sumListWithIdx4 f u rows : ℝ) / (Dt * C)
  | u, [], _, _, _ => by simp [sumListWithIdx4]
  | u, row :: rest, hchk, hcont, hcell => by
    unfold checkListWithIdx4 at hchk
    simp only [Bool.and_eq_true] at hchk
    have hlen_eq : u + (row :: rest).length = (u + 1) + rest.length := by simp [List.length]; omega
    have ha_le_m : (u : ℝ) / Dt ≤ ((u + 1 : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (Nat.le_succ u)) hDt.le
    have hm_le_b : ((u + 1 : ℕ) : ℝ) / Dt ≤ ((u + (row :: rest).length : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (by simp)) hDt.le
    have hsub1 : Set.Icc ((u : ℝ) / Dt) (((u + 1 : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨hz.1, hz.2.trans hm_le_b⟩
    have hsub2 : Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨ha_le_m.trans hz.1, hz.2⟩
    rw [← intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 ha_le_m (hcont.mono hsub1))
      (iInt_Icc4 hm_le_b (hcont.mono hsub2))]
    have hfirst : ∫ z in ((u : ℝ) / Dt)..(((u + 1 : ℕ) : ℝ) / Dt), g z
        ≤ (f u row : ℝ) / (Dt * C) := by
      have hm := intervalIntegral.integral_mono_on ha_le_m
        (iInt_Icc4 ha_le_m (hcont.mono hsub1))
        (iInt_Icc4 ha_le_m continuousOn_const)
        (hcell u row le_rfl (by simp) hchk.1)
      rw [intervalIntegral.integral_const, smul_eq_mul] at hm
      refine hm.trans_eq ?_
      have hdiff : (((u + 1 : ℕ) : ℝ) / Dt - (u : ℝ) / Dt) = 1 / Dt := by
        rw [Nat.cast_succ]; field_simp [hDt.ne']; ring
      rw [hdiff]; field_simp [hDt.ne', hC.ne']
    have hcont' : ContinuousOn g
        (Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) ((((u + 1) + rest.length : ℕ) : ℝ) / Dt)) := by
      rw [← hlen_eq]; exact hcont.mono hsub2
    have hrest := integral_le_sumListWithIdx4 hDt f p hC (u + 1) rest hchk.2 hcont'
      (fun u' row' hu1 hu2 hp' ↦ hcell u' row' (by omega) (by simp; omega) hp')
    rw [← hlen_eq] at hrest
    rw [sumListWithIdx4, Int.cast_add, add_div]
    linarith

/-- Generic lower-bound quadrature lemma along a `List (Int × Int × Int)` of uniform cells. -/
private lemma sumListWithIdx4_le_integral {Dt : ℝ} (hDt : 0 < Dt) {g : ℝ → ℝ}
    (f : ℕ → Int × Int × Int → Int) (p : ℕ → Int × Int × Int → Bool)
    {C : ℝ} (hC : 0 < C) :
    ∀ (u : ℕ) (rows : List (Int × Int × Int)),
      checkListWithIdx4 p u rows = true →
      ContinuousOn g (Set.Icc ((u : ℝ) / Dt) (((u + rows.length : ℕ) : ℝ) / Dt)) →
      (∀ (u' : ℕ) (row : Int × Int × Int), u ≤ u' → u' < u + rows.length → p u' row = true →
        ∀ z ∈ Set.Icc ((u' : ℝ) / Dt) (((u' + 1 : ℕ) : ℝ) / Dt),
          (f u' row : ℝ) / C ≤ g z) →
      (sumListWithIdx4 f u rows : ℝ) / (Dt * C)
        ≤ ∫ z in ((u : ℝ) / Dt)..(((u + rows.length : ℕ) : ℝ) / Dt), g z
  | u, [], _, _, _ => by simp [sumListWithIdx4]
  | u, row :: rest, hchk, hcont, hcell => by
    unfold checkListWithIdx4 at hchk
    simp only [Bool.and_eq_true] at hchk
    have hlen_eq : u + (row :: rest).length = (u + 1) + rest.length := by simp [List.length]; omega
    have ha_le_m : (u : ℝ) / Dt ≤ ((u + 1 : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (Nat.le_succ u)) hDt.le
    have hm_le_b : ((u + 1 : ℕ) : ℝ) / Dt ≤ ((u + (row :: rest).length : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (by simp)) hDt.le
    have hsub1 : Set.Icc ((u : ℝ) / Dt) (((u + 1 : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨hz.1, hz.2.trans hm_le_b⟩
    have hsub2 : Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨ha_le_m.trans hz.1, hz.2⟩
    rw [← intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 ha_le_m (hcont.mono hsub1))
      (iInt_Icc4 hm_le_b (hcont.mono hsub2))]
    have hfirst : (f u row : ℝ) / (Dt * C)
        ≤ ∫ z in ((u : ℝ) / Dt)..(((u + 1 : ℕ) : ℝ) / Dt), g z := by
      have hm := intervalIntegral.integral_mono_on ha_le_m
        (iInt_Icc4 ha_le_m continuousOn_const)
        (iInt_Icc4 ha_le_m (hcont.mono hsub1))
        (hcell u row le_rfl (by simp) hchk.1)
      rw [intervalIntegral.integral_const, smul_eq_mul] at hm
      refine le_trans ?_ hm
      have hdiff : (((u + 1 : ℕ) : ℝ) / Dt - (u : ℝ) / Dt) = 1 / Dt := by
        rw [Nat.cast_succ]; field_simp [hDt.ne']; ring
      rw [hdiff]; apply le_of_eq; field_simp [hDt.ne', hC.ne']
    have hcont' : ContinuousOn g
        (Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) ((((u + 1) + rest.length : ℕ) : ℝ) / Dt)) := by
      rw [← hlen_eq]; exact hcont.mono hsub2
    have hrest := sumListWithIdx4_le_integral hDt f p hC (u + 1) rest hchk.2 hcont'
      (fun u' row' hu1 hu2 hp' ↦ hcell u' row' (by omega) (by simp; omega) hp')
    rw [← hlen_eq] at hrest
    rw [sumListWithIdx4, Int.cast_add, add_div]
    linarith

/-- Generic `C₀ + x² (C₁ + C₂)` quadrature lemma along a `List (Int × Int × Int)` of cells. -/
private lemma integral_le_sumListWithIdx4_quad {Dt : ℝ} (hDt : 0 < Dt) {g : ℝ → ℝ}
    (f0 f1 f2 : ℕ → Int × Int × Int → Int) (p : ℕ → Int × Int × Int → Bool)
    {C0 C1 C2 : ℝ} (hC0 : 0 < C0) (hC1 : 0 < C1) (hC2 : 0 < C2) (x : ℝ) :
    ∀ (u : ℕ) (rows : List (Int × Int × Int)),
      checkListWithIdx4 p u rows = true →
      ContinuousOn g (Set.Icc ((u : ℝ) / Dt) (((u + rows.length : ℕ) : ℝ) / Dt)) →
      (∀ (u' : ℕ) (row : Int × Int × Int), u ≤ u' → u' < u + rows.length → p u' row = true →
        ∀ z ∈ Set.Icc ((u' : ℝ) / Dt) (((u' + 1 : ℕ) : ℝ) / Dt),
          g z ≤ (f0 u' row : ℝ) / C0
            + x ^ 2 * ((f1 u' row : ℝ) / C1 + (f2 u' row : ℝ) / C2)) →
      ∫ z in ((u : ℝ) / Dt)..(((u + rows.length : ℕ) : ℝ) / Dt), g z
        ≤ (sumListWithIdx4 f0 u rows : ℝ) / (Dt * C0)
          + x ^ 2 * ((sumListWithIdx4 f1 u rows : ℝ) / (Dt * C1)
            + (sumListWithIdx4 f2 u rows : ℝ) / (Dt * C2))
  | u, [], _, _, _ => by simp [sumListWithIdx4]
  | u, row :: rest, hchk, hcont, hcell => by
    unfold checkListWithIdx4 at hchk
    simp only [Bool.and_eq_true] at hchk
    have hlen_eq : u + (row :: rest).length = (u + 1) + rest.length := by simp [List.length]; omega
    have ha_le_m : (u : ℝ) / Dt ≤ ((u + 1 : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (Nat.le_succ u)) hDt.le
    have hm_le_b : ((u + 1 : ℕ) : ℝ) / Dt ≤ ((u + (row :: rest).length : ℕ) : ℝ) / Dt :=
      div_le_div_of_nonneg_right (Nat.cast_le.2 (by simp)) hDt.le
    have hsub1 : Set.Icc ((u : ℝ) / Dt) (((u + 1 : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨hz.1, hz.2.trans hm_le_b⟩
    have hsub2 : Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc ((u : ℝ) / Dt) (((u + (row :: rest).length : ℕ) : ℝ) / Dt) :=
      fun _ hz ↦ ⟨ha_le_m.trans hz.1, hz.2⟩
    rw [← intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 ha_le_m (hcont.mono hsub1))
      (iInt_Icc4 hm_le_b (hcont.mono hsub2))]
    have hfirst : ∫ z in ((u : ℝ) / Dt)..(((u + 1 : ℕ) : ℝ) / Dt), g z
        ≤ (f0 u row : ℝ) / (Dt * C0)
          + x ^ 2 * ((f1 u row : ℝ) / (Dt * C1) + (f2 u row : ℝ) / (Dt * C2)) := by
      have hm := intervalIntegral.integral_mono_on ha_le_m
        (iInt_Icc4 ha_le_m (hcont.mono hsub1))
        (iInt_Icc4 ha_le_m continuousOn_const)
        (hcell u row le_rfl (by simp) hchk.1)
      rw [intervalIntegral.integral_const, smul_eq_mul] at hm
      refine hm.trans_eq ?_
      have hdiff : (((u + 1 : ℕ) : ℝ) / Dt - (u : ℝ) / Dt) = 1 / Dt := by
        rw [Nat.cast_succ]; field_simp [hDt.ne']; ring
      rw [hdiff]; field_simp [hDt.ne', hC0.ne', hC1.ne', hC2.ne']
    have hcont' : ContinuousOn g
        (Set.Icc (((u + 1 : ℕ) : ℝ) / Dt) ((((u + 1) + rest.length : ℕ) : ℝ) / Dt)) := by
      rw [← hlen_eq]; exact hcont.mono hsub2
    have hrest := integral_le_sumListWithIdx4_quad hDt f0 f1 f2 p hC0 hC1 hC2 x
      (u + 1) rest hchk.2 hcont'
      (fun u' row' hu1 hu2 hp' ↦ hcell u' row' (by omega) (by simp; omega) hp')
    rw [← hlen_eq] at hrest
    rw [sumListWithIdx4, sumListWithIdx4, sumListWithIdx4,
      Int.cast_add, Int.cast_add, Int.cast_add, add_div, add_div, add_div]
    linarith

private lemma integral_subinterval_le4 {g : ℝ → ℝ} {a a' b' b : ℝ}
    (haa' : a ≤ a') (ha'b' : a' ≤ b') (hb'b : b' ≤ b)
    (hcont : ContinuousOn g (Set.Icc a b))
    (hnn : ∀ z ∈ Set.Icc a b, 0 ≤ g z) :
    ∫ z in a'..b', g z ≤ ∫ z in a..b, g z := by
  have h1 := integral_nonneg_le_of_subinterval4 haa' (ha'b'.trans hb'b) hcont hnn
  refine le_trans ?_ h1
  have hsub1 : Set.Icc a' b' ⊆ Set.Icc a' b := fun _ ht ↦ ⟨ht.1, ht.2.trans hb'b⟩
  have hsub2 : Set.Icc b' b ⊆ Set.Icc a' b := fun _ ht ↦ ⟨ha'b'.trans ht.1, ht.2⟩
  have hsub_ab : Set.Icc a' b ⊆ Set.Icc a b := fun _ ht ↦ ⟨haa'.trans ht.1, ht.2⟩
  rw [← intervalIntegral.integral_add_adjacent_intervals
    ((hcont.mono (hsub1.trans hsub_ab)).intervalIntegrable_of_Icc ha'b')
    ((hcont.mono (hsub2.trans hsub_ab)).intervalIntegrable_of_Icc hb'b)]
  have h0 : 0 ≤ ∫ z in b'..b, g z := by
    rw [intervalIntegral.integral_of_le hb'b]
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
      hnn z ⟨haa'.trans (ha'b'.trans hz.1.le), hz.2⟩
  linarith

/-- Root-free Chebyshev integral inequality for a kernel changing sign at most once (`≤ 0` to `≥ 0`)
against a nonnegative nondecreasing weight `w` on `[a, b]`. -/
private lemma integral_mul_nonneg_of_sign_mono {a b : ℝ} (hab : a ≤ b)
    {f w : ℝ → ℝ}
    (hf_cont : ContinuousOn f (Set.Icc a b))
    (hw_cont : ContinuousOn w (Set.Icc a b))
    (hsign : ∀ z₁ ∈ Set.Icc a b, ∀ z₂ ∈ Set.Icc a b, z₁ ≤ z₂ → 0 < f z₁ → 0 < f z₂)
    (hw_nn : ∀ z ∈ Set.Icc a b, 0 ≤ w z)
    (hw_mono : ∀ z₁ ∈ Set.Icc a b, ∀ z₂ ∈ Set.Icc a b, z₁ ≤ z₂ → w z₁ ≤ w z₂)
    (hf_int : 0 ≤ ∫ z in a..b, f z) :
    0 ≤ ∫ z in a..b, f z * w z := by
  let S : Set ℝ := {z ∈ Set.Icc a b | f z < 0}
  by_cases hS : S.Nonempty
  · have hbdd : BddAbove S := ⟨b, fun z hz ↦ hz.1.2⟩
    set z0 : ℝ := sSup S
    have ⟨s_ex, hs_ex⟩ := hS
    have hz0_mem : z0 ∈ Set.Icc a b :=
      ⟨hs_ex.1.1.trans (le_csSup hbdd hs_ex), csSup_le hS fun z hz ↦ hz.1.2⟩
    have hpt : ∀ z ∈ Set.Icc a b, w z0 * f z ≤ f z * w z := fun z hz ↦ by
      rcases lt_trichotomy (f z) 0 with hneg | hzero | hpos
      · have hz_le : z ≤ z0 := le_csSup hbdd ⟨hz, hneg⟩
        have hw_le : w z ≤ w z0 := hw_mono z hz z0 hz0_mem hz_le
        nlinarith
      · rw [hzero]; simp
      · have hz0_le : z0 ≤ z := by
          by_contra hlt
          push Not at hlt
          obtain ⟨s, hs, hzs⟩ := (lt_csSup_iff hbdd hS).1 hlt
          have hfs_pos := hsign z hz s hs.1 hzs.le hpos
          exact absurd hfs_pos (not_lt.2 hs.2.le)
        have hw_ge : w z0 ≤ w z := hw_mono z0 hz0_mem z hz hz0_le
        nlinarith
    have hm := intervalIntegral.integral_mono_on hab
      (iInt_Icc4 hab (continuousOn_const.mul hf_cont))
      (iInt_Icc4 hab (hf_cont.mul hw_cont)) hpt
    dsimp only [Pi.mul_apply] at hm
    rw [intervalIntegral.integral_const_mul] at hm
    exact le_trans (mul_nonneg (hw_nn z0 hz0_mem) hf_int) hm
  · rw [intervalIntegral.integral_of_le hab]
    refine setIntegral_nonneg measurableSet_Ioc fun z hz ↦ ?_
    have hz_mem : z ∈ Set.Icc a b := ⟨hz.1.le, hz.2⟩
    have hf_nn : 0 ≤ f z := not_lt.1 fun hlt ↦ hS ⟨z, hz_mem, hlt⟩
    exact mul_nonneg hf_nn (hw_nn z hz_mem)

/-- Single-tier quadrature soundness of `sumTierLow4` (`l ∈ {0, 2, 4, 6}`). -/
private lemma sumTierLow4_tier_sound {Dt : ℝ} {DtI : Int} (hDt_pos : 0 < Dt)
    (hDt_eq : (DtI : ℝ) = Dt) {u0 : ℕ} {rows : List (Int × Int × Int)}
    (hne : rows ≠ []) (hu1_lt : ((u0 + rows.length : ℕ) : ℝ) < Dt)
    (hchk : checkListWithIdx4 (checkTierCell4 (DtI ^ 8)) u0 rows = true)
    {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6) (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6)
    (hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2) :
    let s := sumTierLow4 DtI u0 rows k l
    let den : ℝ := (nearGauss4KLcm : ℝ) * Dt ^ 24 * (nearGauss4Scale6 : ℝ)
    let u0Lb : ℕ := if u0 = 0 then 1 else u0
    let lenLb : ℕ := if u0 = 0 then rows.length - 1 else rows.length
    (∫ z in ((u0 : ℝ) / Dt)..(((u0 + rows.length : ℕ) : ℝ) / Dt),
        max (nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) ≤ (s.1 : ℝ) / den ∧
    (∫ z in ((u0 : ℝ) / Dt)..(((u0 + rows.length : ℕ) : ℝ) / Dt),
        max (-nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) ≤ (s.2.2.1 : ℝ) / den ∧
    (s.2.1 : ℝ) / den ≤ (∫ z in ((u0Lb : ℝ) / Dt)..(((u0Lb + lenLb : ℕ) : ℝ) / Dt),
        max (nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) ∧
    (s.2.2.2 : ℝ) / den ≤ (∫ z in ((u0Lb : ℝ) / Dt)..(((u0Lb + lenLb : ℕ) : ℝ) / Dt),
        max (-nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) := by
  intro s den u0Lb lenLb
  set kc := nearGauss4KCoeffs k l
  have hKL_val : (nearGauss4KLcm : ℝ) = 2522520 := by unfold nearGauss4KLcm; norm_num
  have hS6_pos : (0 : ℝ) < (nearGauss4Scale6 : ℝ) := by unfold nearGauss4Scale6; norm_num
  set C : ℝ := (nearGauss4KLcm : ℝ) * Dt ^ 23 * (nearGauss4Scale6 : ℝ)
  have hC_pos : 0 < C := by dsimp only [C]; rw [hKL_val]; positivity
  have hden_eq : Dt * C = den := by dsimp only [C, den]; ring
  let fK (z : ℝ) : ℝ := nearGaussK8z7 k l z
  have hfK_cont : Continuous fK := by
    dsimp only [fK]; unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  let fPos (z : ℝ) : ℝ := max (fK z) 0 / √(1 - z ^ 8)
  let fNeg (z : ℝ) : ℝ := max (-fK z) 0 / √(1 - z ^ 8)
  have hb_lt1 : ((u0 + rows.length : ℕ) : ℝ) / Dt < 1 := (div_lt_one hDt_pos).2 hu1_lt
  have hPos_cont : ContinuousOn fPos
      (Set.Icc ((u0 : ℝ) / Dt) (((u0 + rows.length : ℕ) : ℝ) / Dt)) := by
    refine ContinuousOn.div (hfK_cont.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    have hz0 : 0 ≤ z := (div_nonneg (Nat.cast_nonneg _) hDt_pos.le).trans hz.1
    exact (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz0 (hz.2.trans_lt hb_lt1) (by decide)))).ne'
  have hNeg_cont : ContinuousOn fNeg
      (Set.Icc ((u0 : ℝ) / Dt) (((u0 + rows.length : ℕ) : ℝ) / Dt)) := by
    refine ContinuousOn.div (hfK_cont.neg.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    have hz0 : 0 ≤ z := (div_nonneg (Nat.cast_nonneg _) hDt_pos.le).trans hz.1
    exact (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz0 (hz.2.trans_lt hb_lt1) (by decide)))).ne'
  have hcell_all : ∀ (u' : ℕ) (row : Int × Int × Int), u' < u0 + rows.length →
      checkTierCell4 (DtI ^ 8) u' row = true →
      ∀ z ∈ Set.Icc ((u' : ℝ) / Dt) (((u' + 1 : ℕ) : ℝ) / Dt),
        fPos z ≤ (cellLowPosUb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ)
            / C ∧
        fNeg z ≤ (cellLowNegUb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ)
            / C ∧
        (cellLowPosLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ) / C
            ≤ fPos z ∧
        (cellLowNegLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ) / C
            ≤ fNeg z := fun u' row hu'_lt hp z hz ↦ by
    have hu1'_lt : ((u' + 1 : ℕ) : ℝ) < Dt :=
      lt_of_le_of_lt (Nat.cast_le.2 (by omega)) hu1_lt
    obtain ⟨_, hwLb_nn, _, hw_lo, hw_hi, _⟩ := checkTierCell4_sound hDt_pos hDt_eq hu1'_lt hp hz
    set u := z * Dt
    have hu_lo : (u' : ℝ) ≤ u := by dsimp only [u]; linarith [(div_le_iff₀ hDt_pos).1 hz.1]
    have hu_hi : u ≤ (u' : ℝ) + 1 := by
      dsimp only [u]; rw [Nat.cast_succ] at hz; linarith [(le_div_iff₀ hDt_pos).1 hz.2]
    have hua0 : 0 ≤ (u' : ℝ) := Nat.cast_nonneg u'
    have h1 := monom_mem_Icc4 ((kc.1 : ℝ) * Dt ^ (16 + l)) (7 - l) hua0 hu_lo hu_hi
    have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * Dt ^ (8 + k)) (15 - k) hua0 hu_lo hu_hi
    have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
    have h3_lo : (kc.2.2 : ℝ) * (u' : ℝ) ^ 23 ≤ (kc.2.2 : ℝ) * u ^ 23 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hua0 hu_lo 23) hk3R.le
    have h3_hi : (kc.2.2 : ℝ) * u ^ 23 ≤ (kc.2.2 : ℝ) * ((u' : ℝ) + 1) ^ 23 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua0.trans hu_lo) hu_hi 23) hk3R.le
    have hfK_u : ((nearGauss4KLcm : ℝ) * Dt ^ 23) * fK z
        = 8 * (((kc.1 : ℝ) * Dt ^ (16 + l)) * u ^ (7 - l)
          + ((kc.2.1 : ℝ) * Dt ^ (8 + k)) * u ^ (15 - k) + (kc.2.2 : ℝ) * u ^ 23) := by
      dsimp only [fK, u, kc]; rw [hKL_val]; unfold nearGaussK8z7
      rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
        (norm_num; ring)
    set hiI : Int := 8 * (imax4 (kc.1 * (u' : Int) ^ (7 - l) * DtI ^ (16 + l))
          (kc.1 * ((u' : Int) + 1) ^ (7 - l) * DtI ^ (16 + l))
        + imax4 (kc.2.1 * (u' : Int) ^ (15 - k) * DtI ^ (8 + k))
          (kc.2.1 * ((u' : Int) + 1) ^ (15 - k) * DtI ^ (8 + k))
        + kc.2.2 * ((u' : Int) + 1) ^ 23)
    set loI : Int := 8 * (imin4 (kc.1 * (u' : Int) ^ (7 - l) * DtI ^ (16 + l))
          (kc.1 * ((u' : Int) + 1) ^ (7 - l) * DtI ^ (16 + l))
        + imin4 (kc.2.1 * (u' : Int) ^ (15 - k) * DtI ^ (8 + k))
          (kc.2.1 * ((u' : Int) + 1) ^ (15 - k) * DtI ^ (8 + k))
        + kc.2.2 * (u' : Int) ^ 23)
    have hhiR : ((nearGauss4KLcm : ℝ) * Dt ^ 23) * fK z ≤ (hiI : ℝ) := by
      rw [hfK_u]; dsimp only [hiI]
      simp only [Int.cast_mul, Int.cast_add, Int.cast_ofNat, imax4_cast]
      push_cast; rw [hDt_eq]
      have hm1 : (kc.1 : ℝ) * Dt ^ (16 + l) * u ^ (7 - l)
          ≤ max ((kc.1 : ℝ) * (u' : ℝ) ^ (7 - l) * Dt ^ (16 + l))
              ((kc.1 : ℝ) * ((u' : ℝ) + 1) ^ (7 - l) * Dt ^ (16 + l)) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h1.2
      have hm2 : (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (15 - k)
          ≤ max ((kc.2.1 : ℝ) * (u' : ℝ) ^ (15 - k) * Dt ^ (8 + k))
              ((kc.2.1 : ℝ) * ((u' : ℝ) + 1) ^ (15 - k) * Dt ^ (8 + k)) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      linarith
    have hloR : (loI : ℝ) ≤ ((nearGauss4KLcm : ℝ) * Dt ^ 23) * fK z := by
      rw [hfK_u]; dsimp only [loI]
      simp only [Int.cast_mul, Int.cast_add, Int.cast_ofNat, imin4_cast]
      push_cast; rw [hDt_eq]
      have hm1 : min ((kc.1 : ℝ) * (u' : ℝ) ^ (7 - l) * Dt ^ (16 + l))
            ((kc.1 : ℝ) * ((u' : ℝ) + 1) ^ (7 - l) * Dt ^ (16 + l))
          ≤ (kc.1 : ℝ) * Dt ^ (16 + l) * u ^ (7 - l) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h1.1
      have hm2 : min ((kc.2.1 : ℝ) * (u' : ℝ) ^ (15 - k) * Dt ^ (8 + k))
            ((kc.2.1 : ℝ) * ((u' : ℝ) + 1) ^ (15 - k) * Dt ^ (8 + k))
          ≤ (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (15 - k) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.1
      linarith
    have hD23_pos : 0 < (nearGauss4KLcm : ℝ) * Dt ^ 23 := by rw [hKL_val]; positivity
    have hinv_nn : 0 ≤ 1 / √(1 - z ^ 8) := one_div_nonneg.2 (Real.sqrt_nonneg _)
    unfold cellLowPosUb4 cellLowNegUb4 cellLowPosLb4 cellLowNegLb4
    refine ⟨?_, ?_, ?_, ?_⟩
    · dsimp only [fPos]
      split_ifs with hp_hi
      · have hhi_posR : (0 : ℝ) < (hiI : ℝ) := by exact_mod_cast hp_hi
        have hq_nn : 0 ≤ (hiI : ℝ) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) :=
          div_nonneg hhi_posR.le hD23_pos.le
        have hfK_le : fK z ≤ (hiI : ℝ) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) := by
          rw [le_div_iff₀ hD23_pos, mul_comm]; exact hhiR
        have hm := mul_le_mul (max_le hfK_le hq_nn) hw_hi hinv_nn hq_nn
        rw [div_eq_mul_one_div]; refine hm.trans_eq ?_
        dsimp only [C, hiI]; rw [div_mul_div_comm]; push_cast; ring
      · have hnp : fK z ≤ 0 := by
          have : (hiI : ℝ) ≤ 0 := by exact_mod_cast not_lt.1 hp_hi
          nlinarith
        rw [max_eq_right hnp, zero_div, Int.cast_zero, zero_div]
    · dsimp only [fNeg]
      split_ifs with hn_lo
      · have hlo_negR : (loI : ℝ) < 0 := by exact_mod_cast hn_lo
        have hq_nn : 0 ≤ (-(loI : ℝ)) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) :=
          div_nonneg (by linarith) hD23_pos.le
        have hnfK_le : -fK z ≤ (-(loI : ℝ)) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) := by
          rw [le_div_iff₀ hD23_pos,
            show -fK z * ((nearGauss4KLcm : ℝ) * Dt ^ 23)
              = -(((nearGauss4KLcm : ℝ) * Dt ^ 23) * fK z) by ring]
          linarith [hloR]
        have hm := mul_le_mul (max_le hnfK_le hq_nn) hw_hi hinv_nn hq_nn
        rw [div_eq_mul_one_div]; refine hm.trans_eq ?_
        dsimp only [C, loI]; rw [div_mul_div_comm]; push_cast; ring
      · have hnn : 0 ≤ fK z := by
          have : (0 : ℝ) ≤ (loI : ℝ) := by exact_mod_cast not_lt.1 hn_lo
          nlinarith
        rw [max_eq_right (by linarith), zero_div, Int.cast_zero, zero_div]
    · dsimp only [fPos]
      split_ifs with hp_lo
      · have hlo_posR : (0 : ℝ) < (loI : ℝ) := by exact_mod_cast hp_lo
        have hle_fK : (loI : ℝ) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) ≤ fK z := by
          rw [div_le_iff₀ hD23_pos, mul_comm]; exact hloR
        have hle_max : (loI : ℝ) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) ≤ max (fK z) 0 :=
          hle_fK.trans (le_max_left _ _)
        have hm := mul_le_mul hle_max hw_lo
          (div_nonneg (by exact_mod_cast hwLb_nn) hS6_pos.le) (le_max_right _ _)
        rw [div_mul_div_comm, ← div_eq_mul_one_div] at hm
        refine le_trans ?_ hm
        apply le_of_eq; dsimp only [C, loI]; push_cast; ring
      · rw [Int.cast_zero, zero_div]; exact div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    · dsimp only [fNeg]
      split_ifs with hn_hi
      · have hhi_negR : (hiI : ℝ) < 0 := by exact_mod_cast hn_hi
        have hle_nfK : (-(hiI : ℝ)) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) ≤ -fK z := by
          rw [div_le_iff₀ hD23_pos,
            show -fK z * ((nearGauss4KLcm : ℝ) * Dt ^ 23)
              = -(((nearGauss4KLcm : ℝ) * Dt ^ 23) * fK z) by ring]
          linarith [hhiR]
        have hle_max : (-(hiI : ℝ)) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) ≤ max (-fK z) 0 :=
          hle_nfK.trans (le_max_left _ _)
        have hm := mul_le_mul hle_max hw_lo
          (div_nonneg (by exact_mod_cast hwLb_nn) hS6_pos.le) (le_max_right _ _)
        rw [div_mul_div_comm, ← div_eq_mul_one_div] at hm
        refine le_trans ?_ hm
        apply le_of_eq; dsimp only [C, hiI]; push_cast; ring
      · rw [Int.cast_zero, zero_div]; exact div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
  have b1 := integral_le_sumListWithIdx4 hDt_pos
    (cellLowPosUb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
    (checkTierCell4 (DtI ^ 8)) hC_pos u0 rows hchk hPos_cont
    (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row hu2 hp z hz).1)
  have b2 := integral_le_sumListWithIdx4 hDt_pos
    (cellLowNegUb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
    (checkTierCell4 (DtI ^ 8)) hC_pos u0 rows hchk hNeg_cont
    (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row hu2 hp z hz).2.1)
  rw [hden_eq] at b1 b2
  dsimp only [s, sumTierLow4, kc]
  refine ⟨b1, b2, ?_⟩
  by_cases hu0_z : u0 = 0
  · subst hu0_z
    have hpos_len : 0 < rows.length := List.length_pos_of_ne_nil hne
    have htail_len : rows.tail.length = rows.length - 1 := List.length_tail
    have hchk_t := checkListWithIdx4_tail hne hchk
    have hend_eq : 1 + rows.tail.length = 0 + rows.length := by omega
    have hsub_t : Set.Icc (((1 : ℕ) : ℝ) / Dt) (((1 + rows.tail.length : ℕ) : ℝ) / Dt)
        ⊆ Set.Icc (((0 : ℕ) : ℝ) / Dt) (((0 + rows.length : ℕ) : ℝ) / Dt) := by
      rw [hend_eq]
      exact fun _ hz ↦ ⟨(div_le_div_of_nonneg_right (by norm_num) hDt_pos.le).trans hz.1, hz.2⟩
    have b3 := sumListWithIdx4_le_integral hDt_pos
      (cellLowPosLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (DtI ^ 8)) hC_pos 1 rows.tail hchk_t (hPos_cont.mono hsub_t)
      (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row (by omega) hp z hz).2.2.1)
    have b4 := sumListWithIdx4_le_integral hDt_pos
      (cellLowNegLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (DtI ^ 8)) hC_pos 1 rows.tail hchk_t (hNeg_cont.mono hsub_t)
      (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row (by omega) hp z hz).2.2.2)
    rw [hden_eq] at b3 b4
    dsimp only [u0Lb, lenLb]; simp only [↓reduceIte, beq_self_eq_true, ← htail_len]
    exact ⟨b3, b4⟩
  · have hbeq_f : (u0 == 0) = false := beq_false_of_ne hu0_z
    have b3 := sumListWithIdx4_le_integral hDt_pos
      (cellLowPosLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (DtI ^ 8)) hC_pos u0 rows hchk hPos_cont
      (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row hu2 hp z hz).2.2.1)
    have b4 := sumListWithIdx4_le_integral hDt_pos
      (cellLowNegLb4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (DtI ^ 8)) hC_pos u0 rows hchk hNeg_cont
      (fun u' row _ hu2 hp z hz ↦ (hcell_all u' row hu2 hp z hz).2.2.2)
    rw [hden_eq] at b3 b4
    dsimp only [u0Lb, lenLb]; simp only [hu0_z, hbeq_f, Bool.false_eq_true, ↓reduceIte]
    exact ⟨b3, b4⟩

/-- Combined 3-tier mesh bounds on `[0, 65535 / 65536]` and `[1 / 1024, 65535 / 65536]` for
`l ∈ {0, 2, 4, 6}`. -/
private lemma combined_low_mesh_bounds {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6)
    (hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2) :
    let s0 := sumTierLow4 1024 0 nearGauss4Tier0 k l
    let s1 := sumTierLow4 8192 7680 nearGauss4Tier1 k l
    let s2 := sumTierLow4 65536 65280 nearGauss4Tier2 k l
    let spUb : Int := s0.1 * 64 ^ 24 + s1.1 * 8 ^ 24 + s2.1
    let spLb : Int := s0.2.1 * 64 ^ 24 + s1.2.1 * 8 ^ 24 + s2.2.1
    let snUb : Int := s0.2.2.1 * 64 ^ 24 + s1.2.2.1 * 8 ^ 24 + s2.2.2.1
    let snLb : Int := s0.2.2.2 * 64 ^ 24 + s1.2.2.2 * 8 ^ 24 + s2.2.2.2
    let denTop : ℝ := (nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 24 * (nearGauss4Scale6 : ℝ)
    (∫ z in (0 : ℝ)..(65535 / 65536), max (nearGaussK8z7 k l z) 0 / √(1 - z ^ 8))
      ≤ (spUb : ℝ) / denTop ∧
    (∫ z in (0 : ℝ)..(65535 / 65536), max (-nearGaussK8z7 k l z) 0 / √(1 - z ^ 8))
      ≤ (snUb : ℝ) / denTop ∧
    (spLb : ℝ) / denTop
      ≤ (∫ z in (1 / 1024 : ℝ)..(65535 / 65536), max (nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) ∧
    (snLb : ℝ) / denTop
      ≤ (∫ z in (1 / 1024 : ℝ)..(65535 / 65536), max (-nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)) := by
  intro s0 s1 s2 spUb spLb snUb snLb denTop
  obtain ⟨hl0, hl1, hl2, hc0, hc1, hc2⟩ := tier_tables_ok
  have hne0 : nearGauss4Tier0 ≠ [] := by intro h; rw [h] at hl0; simp at hl0
  have hne1 : nearGauss4Tier1 ≠ [] := by intro h; rw [h] at hl1; simp at hl1
  have hne2 : nearGauss4Tier2 ≠ [] := by intro h; rw [h] at hl2; simp at hl2
  have t0 := sumTierLow4_tier_sound (Dt := 1024) (DtI := 1024) (by norm_num) (by norm_num)
    hne0 (by rw [hl0]; norm_num) hc0 hk hl hk3_pos
  have t1 := sumTierLow4_tier_sound (Dt := 8192) (DtI := 8192) (by norm_num) (by norm_num)
    hne1 (by rw [hl1]; norm_num) hc1 hk hl hk3_pos
  have t2 := sumTierLow4_tier_sound (Dt := 65536) (DtI := 65536) (by norm_num) (by norm_num)
    hne2 (by rw [hl2]; norm_num) hc2 hk hl hk3_pos
  dsimp only at t0 t1 t2
  rw [hl0] at t0; rw [hl1] at t1; rw [hl2] at t2
  simp only [↓reduceIte, show ¬(7680 = 0) by decide, show ¬(65280 = 0) by decide] at t0 t1 t2
  norm_num at t0 t1 t2
  have hKL : (nearGauss4KLcm : ℝ) ≠ 0 := by unfold nearGauss4KLcm; norm_num
  have hS6 : (nearGauss4Scale6 : ℝ) ≠ 0 := by unfold nearGauss4Scale6; norm_num
  let fPos (z : ℝ) : ℝ := max (nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)
  let fNeg (z : ℝ) : ℝ := max (-nearGaussK8z7 k l z) 0 / √(1 - z ^ 8)
  have hfK_cont : Continuous (nearGaussK8z7 k l) := by
    unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  have hPos_c : ContinuousOn fPos (Set.Icc 0 (65535 / 65536)) :=
    ContinuousOn.div (hfK_cont.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hNeg_c : ContinuousOn fNeg (Set.Icc 0 (65535 / 65536)) :=
    ContinuousOn.div (hfK_cont.neg.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have adj_pos0 : (∫ z in (0 : ℝ)..(15 / 16), fPos z)
      + (∫ z in (15 / 16 : ℝ)..(255 / 256), fPos z)
      + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fPos z)
      = ∫ z in (0 : ℝ)..(65535 / 65536), fPos z := by
    rw [intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num) (hPos_c.mono fun _ h ↦ ⟨h.1, h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 15 / 16).trans h.1,
              h.2.trans (by norm_num)⟩)),
        intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num) (hPos_c.mono fun _ h ↦ ⟨h.1, h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 255 / 256).trans h.1, h.2⟩))]
  have adj_neg0 : (∫ z in (0 : ℝ)..(15 / 16), fNeg z)
      + (∫ z in (15 / 16 : ℝ)..(255 / 256), fNeg z)
      + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fNeg z)
      = ∫ z in (0 : ℝ)..(65535 / 65536), fNeg z := by
    rw [intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num) (hNeg_c.mono fun _ h ↦ ⟨h.1, h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 15 / 16).trans h.1,
              h.2.trans (by norm_num)⟩)),
        intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num) (hNeg_c.mono fun _ h ↦ ⟨h.1, h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 255 / 256).trans h.1, h.2⟩))]
  have adj_pos1 : (∫ z in (1 / 1024 : ℝ)..(15 / 16), fPos z)
      + (∫ z in (15 / 16 : ℝ)..(255 / 256), fPos z)
      + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fPos z)
      = ∫ z in (1 / 1024 : ℝ)..(65535 / 65536), fPos z := by
    rw [intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 1 / 1024).trans h.1,
              h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 15 / 16).trans h.1,
              h.2.trans (by norm_num)⟩)),
        intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 1 / 1024).trans h.1,
              h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hPos_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 255 / 256).trans h.1, h.2⟩))]
  have adj_neg1 : (∫ z in (1 / 1024 : ℝ)..(15 / 16), fNeg z)
      + (∫ z in (15 / 16 : ℝ)..(255 / 256), fNeg z)
      + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fNeg z)
      = ∫ z in (1 / 1024 : ℝ)..(65535 / 65536), fNeg z := by
    rw [intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 1 / 1024).trans h.1,
              h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 15 / 16).trans h.1,
              h.2.trans (by norm_num)⟩)),
        intervalIntegral.integral_add_adjacent_intervals
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 1 / 1024).trans h.1,
              h.2.trans (by norm_num)⟩))
          (iInt_Icc4 (by norm_num)
            (hNeg_c.mono fun _ h ↦ ⟨(by norm_num : (0 : ℝ) ≤ 255 / 256).trans h.1, h.2⟩))]
  dsimp only [fPos, fNeg] at adj_pos0 adj_neg0 adj_pos1 adj_neg1
  have hr1 : (s0.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s1.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ))
      = (spUb : ℝ) / denTop := by
    dsimp only [spUb, denTop]; push_cast; field_simp [hKL, hS6]; ring
  have hr2 : (s0.2.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s1.2.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s2.2.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ))
      = (snUb : ℝ) / denTop := by
    dsimp only [snUb, denTop]; push_cast; field_simp [hKL, hS6]; ring
  have hr3 : (s0.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s1.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s2.2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ))
      = (spLb : ℝ) / denTop := by
    dsimp only [spLb, denTop]; push_cast; field_simp [hKL, hS6]; ring
  have hr4 : (s0.2.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s1.2.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ))
      + (s2.2.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ))
      = (snLb : ℝ) / denTop := by
    dsimp only [snLb, denTop]; push_cast; field_simp [hKL, hS6]; ring
  dsimp only [s0, s1, s2] at hr1 hr2 hr3 hr4
  exact ⟨by linarith [t0.1, t1.1, t2.1, adj_pos0, hr1],
    by linarith [t0.2.1, t1.2.1, t2.2.1, adj_neg0, hr2],
    by linarith [t0.2.2.1, t1.2.2.1, t2.2.2.1, adj_pos1, hr3],
    by linarith [t0.2.2.2, t1.2.2.2, t2.2.2.2, adj_neg1, hr4]⟩

private lemma max_sub_max_neg4 (y : ℝ) : max y 0 - max (-y) 0 = y := by
  rcases le_total 0 y with h | h
  · rw [max_eq_left h, max_eq_right (by linarith)]; ring
  · rw [max_eq_right h, max_eq_left (by linarith)]; ring

private lemma gInf_bounds4 {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6) :
    let gDen10 : Int := (8 - (l : Int)) * (16 - (k : Int)) * 10
    (((8 * nearGauss4CLo) / gDen10 : Int) : ℝ) / (nearGauss4Scale7 : ℝ)
      ≤ (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ))) ∧
    (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
      ≤ (intCeilDiv4 (8 * nearGauss4CHi) gDen10 : ℝ) / (nearGauss4Scale7 : ℝ) := by
  intro gDen10
  have hc_gt := cGauss_gt
  have hc_lt := cGauss_lt
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  have hgDen_pos : 0 < gDen10 := by
    dsimp only [gDen10]
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> decide
  have hden_pos : 0 < (8 - (l : ℝ)) * (16 - (k : ℝ)) := by
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> norm_num
  constructor
  · have h1 := div_le_div_of_nonneg_right (ediv_le_div4 (8 * nearGauss4CLo) hgDen_pos) hS7_pos.le
    refine h1.trans ?_
    have hrew : ((8 * nearGauss4CLo : Int) : ℝ) / (gDen10 : ℝ) / (nearGauss4Scale7 : ℝ)
        = 8 * ((nearGauss4CLo : ℝ) / (nearGauss4Scale8 : ℝ))
            / ((8 - (l : ℝ)) * (16 - (k : ℝ))) := by
      dsimp only [gDen10]; unfold nearGauss4CLo nearGauss4Scale7 nearGauss4Scale8
      rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;>
        (push_cast; norm_num)
    rw [hrew]
    exact div_le_div_of_nonneg_right (by linarith) hden_pos.le
  · have h1 : (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
        ≤ 8 * ((nearGauss4CHi : ℝ) / (nearGauss4Scale8 : ℝ))
            / ((8 - (l : ℝ)) * (16 - (k : ℝ))) :=
      div_le_div_of_nonneg_right (by linarith) hden_pos.le
    refine h1.trans ?_
    have hrew : 8 * ((nearGauss4CHi : ℝ) / (nearGauss4Scale8 : ℝ))
          / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
        = ((8 * nearGauss4CHi : Int) : ℝ) / (gDen10 : ℝ) / (nearGauss4Scale7 : ℝ) := by
      dsimp only [gDen10]; unfold nearGauss4CHi nearGauss4Scale7 nearGauss4Scale8
      rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;>
        (push_cast; norm_num)
    rw [hrew]
    exact div_le_div_of_nonneg_right (div_le_intCeilDiv4 _ hgDen_pos) hS7_pos.le

set_option maxHeartbeats 800000 in
private lemma checkEnv4Low_sound {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) (hchk : checkEnv4Low k l = true)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ4 k l ε x - cCenter4 k l ε|
      ≤ (((nearGauss4Env k l).1 : ℝ)
            + ((nearGauss4Env k l).2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
          / (nearGauss4Scale7 : ℝ)
        + 100000 * √ε * (1 + x ^ 2) := by
  have hε4 : ε ≤ 1 / 4 := by linarith
  have hε65536 : ε < 1 / 65536 := by linarith
  have hab : ε ≤ 1 - ε := by linarith
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  have hKL_val : (nearGauss4KLcm : ℝ) = 2522520 := by unfold nearGauss4KLcm; norm_num
  have hl4 : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 := by rcases hl with rfl | rfl | rfl <;> simp
  have hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2 := by
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> decide
  obtain ⟨hm_spUb, hm_snUb, hm_spLb, hm_snLb⟩ := combined_low_mesh_bounds hk hl4 hk3_pos
  unfold checkEnv4Low at hchk
  generalize sumTierLow4 1024 0 nearGauss4Tier0 k l = s0 at hchk hm_spUb hm_snUb hm_spLb hm_snLb
  generalize sumTierLow4 8192 7680 nearGauss4Tier1 k l = s1
    at hchk hm_spUb hm_snUb hm_spLb hm_snLb
  generalize sumTierLow4 65536 65280 nearGauss4Tier2 k l = s2
    at hchk hm_spUb hm_snUb hm_spLb hm_snLb
  set kc := nearGauss4KCoeffs k l
  set env := nearGauss4Env k l
  set cAux := nearGauss4CenterAux k l
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hchk
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, hktLo_nn⟩, hcheb_ineq⟩, _⟩, hsnUb_nn⟩, hDkl_zero⟩,
    hhiE_le⟩, hloE_le⟩, _⟩ := hchk
  set spUb : Int := s0.1 * 64 ^ 24 + s1.1 * 8 ^ 24 + s2.1
  set spLb : Int := s0.2.1 * 64 ^ 24 + s1.2.1 * 8 ^ 24 + s2.2.1
  set snUb : Int := s0.2.2.1 * 64 ^ 24 + s1.2.2.1 * 8 ^ 24 + s2.2.2.1
  set snLb : Int := s0.2.2.2 * 64 ^ 24 + s1.2.2.2 * 8 ^ 24 + s2.2.2.2
  set denTop : ℝ := (nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 24 * (nearGauss4Scale6 : ℝ)
  have hdenTop_pos : 0 < denTop := by
    dsimp only [denTop]; rw [hKL_val]; unfold nearGauss4Scale6; positivity
  set den24I : Int := 2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 24 * nearGauss4Scale6
  have hden24_pos : 0 < den24I := by
    dsimp only [den24I]; unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide
  let fK (z : ℝ) : ℝ := nearGaussK8z7 k l z
  have hfK_cont : Continuous fK := by
    dsimp only [fK]; unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  let f (z : ℝ) : ℝ := fK z / √(1 - z ^ 8)
  let fPos (z : ℝ) : ℝ := max (fK z) 0 / √(1 - z ^ 8)
  let fNeg (z : ℝ) : ℝ := max (-fK z) 0 / √(1 - z ^ 8)
  have hf_cont : ContinuousOn f (Set.Icc 0 (1 - ε)) :=
    ContinuousOn.div hfK_cont.continuousOn (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hfPos_cont : ContinuousOn fPos (Set.Icc 0 (1 - ε)) :=
    ContinuousOn.div (hfK_cont.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hfNeg_cont : ContinuousOn fNeg (Set.Icc 0 (1 - ε)) :=
    ContinuousOn.div (hfK_cont.neg.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  set ktHiI : Int := 8 * (imax4 (kc.1 * 65535 ^ (7 - l) * 65536 ^ (16 + l))
        (kc.1 * 65536 ^ (7 - l) * 65536 ^ (16 + l))
      + imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
        (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k))
      + kc.2.2 * 65536 ^ 23)
  have htail_b : ∀ z ∈ Set.Icc (65535 / 65536 : ℝ) (1 - ε),
      0 ≤ fK z ∧ fK z ≤ (ktHiI : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := fun z hz ↦ by
    set u := z * 65536
    have hu_lo : (65535 : ℝ) ≤ u := by dsimp only [u]; linarith [hz.1]
    have hu_hi : u ≤ 65536 := by dsimp only [u]; linarith [hz.2]
    have h1 := monom_mem_Icc4 ((kc.1 : ℝ) * (65536 : ℝ) ^ (16 + l)) (7 - l)
      (by norm_num) hu_lo hu_hi
    have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * (65536 : ℝ) ^ (8 + k)) (15 - k)
      (by norm_num) hu_lo hu_hi
    have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
    have h3_lo : (kc.2.2 : ℝ) * (65535 : ℝ) ^ 23 ≤ (kc.2.2 : ℝ) * u ^ 23 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hu_lo 23) hk3R.le
    have h3_hi : (kc.2.2 : ℝ) * u ^ 23 ≤ (kc.2.2 : ℝ) * (65536 : ℝ) ^ 23 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hu_hi 23) hk3R.le
    have hfK_u : ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) * fK z
        = 8 * (((kc.1 : ℝ) * (65536 : ℝ) ^ (16 + l)) * u ^ (7 - l)
          + ((kc.2.1 : ℝ) * (65536 : ℝ) ^ (8 + k)) * u ^ (15 - k)
          + (kc.2.2 : ℝ) * u ^ 23) := by
      dsimp only [fK, u, kc]; rw [hKL_val]; unfold nearGaussK8z7
      rcases hl with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;> (norm_num; ring)
    have hktLoR : (0 : ℝ) ≤ (8 * (imin4 (kc.1 * 65535 ^ (7 - l) * 65536 ^ (16 + l))
          (kc.1 * 65536 ^ (7 - l) * 65536 ^ (16 + l))
        + imin4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
          (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k))
        + kc.2.2 * 65535 ^ 23) : Int) := by exact_mod_cast hktLo_nn
    simp only [Int.cast_mul, Int.cast_add, Int.cast_ofNat, imin4_cast] at hktLoR
    push_cast at hktLoR
    have hm1_lo : min ((kc.1 : ℝ) * 65535 ^ (7 - l) * 65536 ^ (16 + l))
        ((kc.1 : ℝ) * 65536 ^ (7 - l) * 65536 ^ (16 + l))
        ≤ (kc.1 : ℝ) * 65536 ^ (16 + l) * u ^ (7 - l) := by
      simpa [mul_assoc, mul_comm, mul_left_comm] using h1.1
    have hm2_lo : min ((kc.2.1 : ℝ) * 65535 ^ (15 - k) * 65536 ^ (8 + k))
        ((kc.2.1 : ℝ) * 65536 ^ (15 - k) * 65536 ^ (8 + k))
        ≤ (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k) := by
      simpa [mul_assoc, mul_comm, mul_left_comm] using h2.1
    have hm1_hi : (kc.1 : ℝ) * 65536 ^ (16 + l) * u ^ (7 - l)
        ≤ max ((kc.1 : ℝ) * 65535 ^ (7 - l) * 65536 ^ (16 + l))
            ((kc.1 : ℝ) * 65536 ^ (7 - l) * 65536 ^ (16 + l)) := by
      simpa [mul_assoc, mul_comm, mul_left_comm] using h1.2
    have hm2_hi : (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k)
        ≤ max ((kc.2.1 : ℝ) * 65535 ^ (15 - k) * 65536 ^ (8 + k))
            ((kc.2.1 : ℝ) * 65536 ^ (15 - k) * 65536 ^ (8 + k)) := by
      simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
    have hd_pos : 0 < (nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23 := by rw [hKL_val]; norm_num
    constructor
    · have : 0 ≤ ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) * fK z := by rw [hfK_u]; linarith
      nlinarith
    · rw [le_div_iff₀ hd_pos, mul_comm, hfK_u]
      dsimp only [ktHiI]
      simp only [Int.cast_mul, Int.cast_add, Int.cast_ofNat, imax4_cast]
      push_cast; linarith
  have hfNeg_tail_zero : ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fNeg z = 0 := by
    have hc : ∀ z ∈ Set.uIcc (65535 / 65536 : ℝ) (1 - ε), fNeg z = 0 := fun z hz ↦ by
      rw [Set.uIcc_of_le (by linarith)] at hz
      dsimp only [fNeg]; rw [max_eq_right (by linarith [(htail_b z hz).1]), zero_div]
    rw [intervalIntegral.integral_congr hc, intervalIntegral.integral_zero]
  have hfNeg_eps_ub : ∫ z in ε..(1 - ε), fNeg z ≤ (snUb : ℝ) / denTop := by
    have h1 := integral_nonneg_le_of_subinterval4 hε0.le hab hfNeg_cont
      fun _ _ ↦ div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have hsplit := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by norm_num) (hfNeg_cont.mono fun _ hz ↦ ⟨hz.1, hz.2.trans (by linarith)⟩))
      (iInt_Icc4 (by linarith)
        (hfNeg_cont.mono fun _ hz ↦ ⟨(by norm_num : (0 : ℝ) ≤ 65535 / 65536).trans hz.1, hz.2⟩))
    rw [hfNeg_tail_zero, add_zero] at hsplit
    linarith [h1, hsplit, hm_snUb]
  have hfNeg_eps_lb : (snLb : ℝ) / denTop ≤ ∫ z in ε..(1 - ε), fNeg z :=
    hm_snLb.trans (integral_subinterval_le4 (by linarith) (by norm_num) (by linarith)
      (hfNeg_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩)
      fun _ _ ↦ div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _))
  have hfPos_eps_lb : (spLb : ℝ) / denTop ≤ ∫ z in ε..(1 - ε), fPos z :=
    hm_spLb.trans (integral_subinterval_le4 (by linarith) (by norm_num) (by linarith)
      (hfPos_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩)
      fun _ _ ↦ div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _))
  have hfPos_tail_ub : (cGauss / 2) * (∫ z in (65535 / 65536 : ℝ)..(1 - ε), fPos z)
      ≤ (intCeilDiv4 (nearGauss4CHi * ktHiI * nearGauss4TailFacUb * nearGauss4Scale7)
          (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6) : ℝ)
          / (nearGauss4Scale7 : ℝ) := by
    have hhab_t : (65535 / 65536 : ℝ) ≤ 1 - ε := by linarith
    have hcont_inv : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 8))
        (Set.Icc (65535 / 65536) (1 - ε)) :=
      ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide)))).ne'
    have hktHi_nn : 0 ≤ (ktHiI : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := by
      obtain ⟨h0, h1⟩ := htail_b (65535 / 65536) ⟨le_rfl, hhab_t⟩; exact h0.trans h1
    have hm := intervalIntegral.integral_mono_on hhab_t
      (iInt_Icc4 hhab_t (hfPos_cont.mono fun _ hz ↦ ⟨by linarith [hz.1], hz.2⟩))
      (iInt_Icc4 hhab_t (continuousOn_const.mul hcont_inv)) fun z hz ↦ by
        obtain ⟨h0, h1⟩ := htail_b z hz
        dsimp only [fPos]; rw [max_eq_left h0, div_eq_mul_one_div]
        exact mul_le_mul_of_nonneg_right h1 (by positivity)
    dsimp only [Pi.mul_apply] at hm; rw [intervalIntegral.integral_const_mul] at hm
    have htail_sq := tail_integral_inv_sqrt_z8_le hε0 hε65536
    have hnn_fPos : 0 ≤ ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fPos z := by
      rw [intervalIntegral.integral_of_le hhab_t]
      exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
        div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have h1 := mul_le_mul cGauss_half_le4
      (hm.trans (mul_le_mul_of_nonneg_left htail_sq hktHi_nn)) hnn_fPos
      (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
    refine h1.trans ?_
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * (((ktHiI : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23))
            * ((nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ)))
        = (((nearGauss4CHi * ktHiI * nearGauss4TailFacUb * nearGauss4Scale7 : Int) : ℝ)
            / ((2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6 : Int) : ℝ))
            / (nearGauss4Scale7 : ℝ) := by
      push_cast; field_simp [hS7_pos.ne']; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 _
        (by unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide)) hS7_pos.le
  have hfPos_eps_ub : ∫ z in ε..(1 - ε), fPos z
      ≤ (spUb : ℝ) / denTop + ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fPos z := by
    have h1 := integral_nonneg_le_of_subinterval4 hε0.le hab hfPos_cont
      fun _ _ ↦ div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have hsplit := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by norm_num) (hfPos_cont.mono fun _ hz ↦ ⟨hz.1, hz.2.trans (by linarith)⟩))
      (iInt_Icc4 (by linarith)
        (hfPos_cont.mono fun _ hz ↦ ⟨(by norm_num : (0 : ℝ) ≤ 65535 / 65536).trans hz.1, hz.2⟩))
    linarith [h1, hsplit, hm_spUb]
  have hf_split : ∫ z in ε..(1 - ε), f z
      = (∫ z in ε..(1 - ε), fPos z) - ∫ z in ε..(1 - ε), fNeg z := by
    have hcongr : ∀ z ∈ Set.uIcc ε (1 - ε), f z = fPos z - fNeg z := fun z _ ↦ by
      dsimp only [f, fPos, fNeg]; rw [← sub_div, max_sub_max_neg4]
    rw [intervalIntegral.integral_congr hcongr,
      intervalIntegral.integral_sub
        (iInt_Icc4 hab (hfPos_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩))
        (iInt_Icc4 hab (hfNeg_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩))]
  have hn_nn : 0 ≤ ∫ z in ε..(1 - ε), fNeg z := by
    rw [intervalIntegral.integral_of_le hab]
    exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
      div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
  have hf_int_nn : 0 ≤ ∫ z in ε..(1 - ε), f z := by
    have hchebR : (nearGauss4CHi : ℝ) * (snUb : ℝ) ≤ (nearGauss4CLo : ℝ) * (spLb : ℝ) := by
      exact_mod_cast hcheb_ineq
    have h1 : ((nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spLb : ℝ) / denTop)
        ≤ (cGauss / 2) * ∫ z in ε..(1 - ε), fPos z := by
      have hspLb_nn : 0 ≤ (spLb : ℝ) / denTop :=
        div_nonneg (by
          have : (0 : ℝ) ≤ (nearGauss4CLo : ℝ) * (spLb : ℝ) :=
            le_trans (mul_nonneg (by unfold nearGauss4CHi; positivity)
              (by exact_mod_cast hsnUb_nn)) hchebR
          have hclo : (0 : ℝ) < (nearGauss4CLo : ℝ) := by unfold nearGauss4CLo; norm_num
          nlinarith) hdenTop_pos.le
      exact mul_le_mul cGauss_half_ge4 hfPos_eps_lb hspLb_nn (div_nonneg cGauss_pos.le zero_le_two)
    have h2 : (cGauss / 2) * ∫ z in ε..(1 - ε), fNeg z
        ≤ ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snUb : ℝ) / denTop) :=
      mul_le_mul cGauss_half_le4 hfNeg_eps_ub hn_nn
        (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
    have h3 : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snUb : ℝ) / denTop)
        ≤ ((nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spLb : ℝ) / denTop) := by
      have hs8 : (0 : ℝ) < 2 * (nearGauss4Scale8 : ℝ) * denTop := by
        unfold nearGauss4Scale8; positivity
      rw [div_mul_div_comm, div_mul_div_comm]
      exact div_le_div_of_nonneg_right hchebR hs8.le
    have hnet : 0 ≤ (cGauss / 2) * ∫ z in ε..(1 - ε), f z := by
      rw [hf_split, mul_sub]; linarith
    have hc2 : 0 < cGauss / 2 := div_pos cGauss_pos two_pos
    nlinarith
  let w (z : ℝ) : ℝ := 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
  have hw_cont : ContinuousOn w (Set.Icc ε (1 - ε)) :=
    continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
      fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
        (by linarith [hz.2]) (by decide))).ne'))
  have hJ_nn : 0 ≤ ∫ z in ε..(1 - ε), f z * w z := by
    refine integral_mul_nonneg_of_sign_mono hab
      (hf_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩) hw_cont ?_ ?_ ?_ hf_int_nn
    · intro z₁ hz₁ z₂ hz₂ hz₁₂ hpos
      have hz₁_pos : 0 < z₁ := lt_of_lt_of_le hε0 hz₁.1
      have h1z₁ : 0 < √(1 - z₁ ^ 8) :=
        Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz₁_pos.le (by linarith [hz₁.2]) (by decide)))
      have h1z₂ : 0 < √(1 - z₂ ^ 8) :=
        Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (hz₁_pos.le.trans hz₁₂)
          (by linarith [hz₂.2]) (by decide)))
      have hfK₁ : 0 < fK z₁ := (div_pos_iff_of_pos_right h1z₁).1 hpos
      exact div_pos (nearGaussK8z7_sign_mono hk hl hz₁_pos hz₁₂ hfK₁) h1z₂
    · intro z hz
      have hz0 : 0 ≤ z := hε0.le.trans hz.1
      have h1z : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0 (by linarith [hz.2]) (by decide))
      dsimp only [w]
      exact sub_nonneg.2 (Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 8) (sq_nonneg x))) (by positivity)))
    · intro z₁ hz₁ z₂ hz₂ hz₁₂
      have hz₁_0 : 0 ≤ z₁ := hε0.le.trans hz₁.1
      have hp8 : z₁ ^ 8 ≤ z₂ ^ 8 := pow_le_pow_left₀ hz₁_0 hz₁₂ 8
      have hd2 : 0 < 2 * (1 - z₂ ^ 8) :=
        mul_pos two_pos (sub_pos.2 (pow_lt_one₀ (hz₁_0.trans hz₁₂)
          (by linarith [hz₂.2]) (by decide)))
      have hv_le : (z₁ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8))
          ≤ (z₂ ^ 8 * x ^ 2) / (2 * (1 - z₂ ^ 8)) := by
        have h_a : (z₁ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8))
            ≤ (z₂ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8)) :=
          div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_right hp8 (sq_nonneg x)) (by linarith)
        exact h_a.trans (div_le_div_of_nonneg_left (by positivity) hd2 (by linarith))
      have hexp_le : Real.exp (-(z₂ ^ 8 * x ^ 2) / (2 * (1 - z₂ ^ 8)))
          ≤ Real.exp (-(z₁ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8))) :=
        Real.exp_le_exp.2 (by linarith [show -(z₂ ^ 8 * x ^ 2) / (2 * (1 - z₂ ^ 8))
          = -((z₂ ^ 8 * x ^ 2) / (2 * (1 - z₂ ^ 8))) by ring,
          show -(z₁ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8))
          = -((z₁ ^ 8 * x ^ 2) / (2 * (1 - z₁ ^ 8))) by ring])
      dsimp only [w]; linarith
  have hf_eps : ContinuousOn f (Set.Icc ε (1 - ε)) :=
    hf_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩
  have hfNeg_eps : ContinuousOn fNeg (Set.Icc ε (1 - ε)) :=
    hfNeg_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩
  let fExp (z : ℝ) : ℝ := f z * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
  have hfExp_cont : ContinuousOn fExp (Set.Icc ε (1 - ε)) :=
    hf_eps.mul
      (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
        mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
          (by linarith [hz.2]) (by decide))).ne'))
  have hI_le_I0 : ∫ z in ε..(1 - ε), fExp z ≤ ∫ z in ε..(1 - ε), f z := by
    have hcongr : ∀ z ∈ Set.uIcc ε (1 - ε), fExp z = f z - (f * w) z := fun z _ ↦ by
      dsimp only [fExp, w, Pi.mul_apply]; ring
    rw [intervalIntegral.integral_congr hcongr,
      intervalIntegral.integral_sub (iInt_Icc4 hab hf_eps) (iInt_Icc4 hab (hf_eps.mul hw_cont))]
    dsimp only [Pi.mul_apply]; linarith
  have hspUb_nn : 0 ≤ (spUb : ℝ) / denTop := by
    refine le_trans ?_ hm_spUb
    rw [intervalIntegral.integral_of_le (by norm_num)]
    exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
      div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
  have hI_upper : (cGauss / 2) * (∫ z in ε..(1 - ε), fExp z)
      ≤ ((intCeilDiv4 ((nearGauss4CHi * spUb - nearGauss4CLo * snLb) * nearGauss4Scale7) den24I : ℝ)
          + (intCeilDiv4 (nearGauss4CHi * ktHiI * nearGauss4TailFacUb * nearGauss4Scale7)
              (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6) : ℝ))
          / (nearGauss4Scale7 : ℝ) := by
    have hm1 := mul_le_mul_of_nonneg_left hI_le_I0 (div_nonneg cGauss_pos.le zero_le_two)
    rw [hf_split, mul_sub] at hm1
    have hp_m := mul_le_mul_of_nonneg_left hfPos_eps_ub (div_nonneg cGauss_pos.le zero_le_two)
    rw [mul_add] at hp_m
    have hp1 : (cGauss / 2) * ((spUb : ℝ) / denTop)
        ≤ ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spUb : ℝ) / denTop) :=
      mul_le_mul_of_nonneg_right cGauss_half_le4 hspUb_nn
    have hn_m : ((nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snLb : ℝ) / denTop)
        ≤ (cGauss / 2) * ∫ z in ε..(1 - ε), fNeg z :=
      (mul_le_mul_of_nonneg_left hfNeg_eps_lb
        (by unfold nearGauss4CLo nearGauss4Scale8; positivity)).trans
        (mul_le_mul_of_nonneg_right cGauss_half_ge4 hn_nn)
    have hmesh_rew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spUb : ℝ) / denTop)
          - ((nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snLb : ℝ) / denTop)
        = ((((nearGauss4CHi * spUb - nearGauss4CLo * snLb) * nearGauss4Scale7 : Int) : ℝ)
            / (den24I : ℝ)) / (nearGauss4Scale7 : ℝ) := by
      dsimp only [denTop, den24I]; push_cast; field_simp [hS7_pos.ne']; ring
    have hmesh_ceil := div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 ((nearGauss4CHi * spUb - nearGauss4CLo * snLb) * nearGauss4Scale7)
        hden24_pos) hS7_pos.le
    rw [add_div]
    linarith
  have hI_lower : -((intCeilDiv4 (nearGauss4CHi * snUb * nearGauss4Scale7) den24I : ℝ)
        / (nearGauss4Scale7 : ℝ))
      ≤ (cGauss / 2) * (∫ z in ε..(1 - ε), fExp z) := by
    have hm_neg := intervalIntegral.integral_mono_on hab
      (iInt_Icc4 hab hfNeg_eps.neg)
      (iInt_Icc4 hab hfExp_cont) fun z hz ↦ by
        have hz0 : 0 ≤ z := hε0.le.trans hz.1
        have h1z : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0 (by linarith [hz.2]) (by decide))
        have he1 : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
          Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
            (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 8) (sq_nonneg x))) (by positivity))
        simp only [Pi.neg_apply]; dsimp only [fNeg, fExp, f]
        have hp := mul_le_mul (div_le_div_of_nonneg_right (le_max_left (-fK z) 0)
          (Real.sqrt_nonneg (1 - z ^ 8))) he1 (Real.exp_pos _).le
          (div_nonneg (le_max_right (-fK z) 0) (Real.sqrt_nonneg (1 - z ^ 8)))
        rw [mul_one] at hp
        linarith [show (-fK z / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
          = -((fK z / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))) by ring]
    dsimp only [Pi.neg_apply] at hm_neg; rw [intervalIntegral.integral_neg] at hm_neg
    have h1 := mul_le_mul_of_nonneg_left hm_neg (div_nonneg cGauss_pos.le zero_le_two)
    have h2 : (cGauss / 2) * ∫ z in ε..(1 - ε), fNeg z
        ≤ ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snUb : ℝ) / denTop) :=
      mul_le_mul cGauss_half_le4 hfNeg_eps_ub hn_nn
        (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((snUb : ℝ) / denTop)
        = (((nearGauss4CHi * snUb * nearGauss4Scale7 : Int) : ℝ) / (den24I : ℝ))
            / (nearGauss4Scale7 : ℝ) := by
      dsimp only [denTop, den24I]; push_cast; field_simp [hS7_pos.ne']; ring
    have hceil := div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 (nearGauss4CHi * snUb * nearGauss4Scale7) hden24_pos) hS7_pos.le
    linarith
  obtain ⟨hg_lo, hg_hi⟩ := gInf_bounds4 hk hl4
  set core := (8 * cGauss) / ((8 - (l : ℝ)) * (16 - (k : ℝ)))
    - (cGauss / 2) * ∫ z in ε..(1 - ε), fExp z
  have hcore_diff := kernelJ4_decomp_low hk hl4 hε0 hε4 x
  have hc_eq : cCenter4 k l ε = (cAux : ℝ) / (nearGauss4Scale7 : ℝ) := by
    unfold cCenter4; rcases hl with rfl | rfl | rfl <;> simp [cAux]
  set loE : Int := (8 * nearGauss4CLo) / ((8 - (l : Int)) * (16 - (k : Int)) * 10)
    - (intCeilDiv4 ((nearGauss4CHi * spUb - nearGauss4CLo * snLb) * nearGauss4Scale7) den24I
      + intCeilDiv4 (nearGauss4CHi * ktHiI * nearGauss4TailFacUb * nearGauss4Scale7)
          (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6))
  set hiE : Int := intCeilDiv4 (8 * nearGauss4CHi) ((8 - (l : Int)) * (16 - (k : Int)) * 10)
    + intCeilDiv4 (nearGauss4CHi * snUb * nearGauss4Scale7) den24I
  have hcore_lo : (loE : ℝ) / (nearGauss4Scale7 : ℝ) ≤ core := by
    dsimp only [loE, core]
    rw [Int.cast_sub, Int.cast_add, sub_div]
    linarith
  have hcore_hi : core ≤ (hiE : ℝ) / (nearGauss4Scale7 : ℝ) := by
    dsimp only [hiE, core]
    rw [Int.cast_add, add_div]
    linarith
  have hhiR : (hiE : ℝ) - (cAux : ℝ) ≤ (env.1 : ℝ) := by
    have hc := Int.cast_le (R := ℝ).2 (hhiE_le : hiE - cAux ≤ env.1)
    push_cast at hc; exact hc
  have hloR : (cAux : ℝ) - (loE : ℝ) ≤ (env.1 : ℝ) := by
    have hc := Int.cast_le (R := ℝ).2 (hloE_le : cAux - loE ≤ env.1)
    push_cast at hc; exact hc
  have hcore_env : |core - cCenter4 k l ε|
      ≤ ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
          / (nearGauss4Scale7 : ℝ) := by
    rw [hDkl_zero, Int.cast_zero, zero_mul, add_zero, hc_eq, abs_le]
    constructor
    · have : -((env.1 : ℝ) / (nearGauss4Scale7 : ℝ))
          ≤ (loE : ℝ) / (nearGauss4Scale7 : ℝ) - (cAux : ℝ) / (nearGauss4Scale7 : ℝ) := by
        field_simp [hS7_pos.ne']; linarith
      linarith
    · have : (hiE : ℝ) / (nearGauss4Scale7 : ℝ) - (cAux : ℝ) / (nearGauss4Scale7 : ℝ)
          ≤ (env.1 : ℝ) / (nearGauss4Scale7 : ℝ) := by
        field_simp [hS7_pos.ne']; linarith
      linarith
  have htri := abs_sub_le (kernelJ4 k l ε x) core (cCenter4 k l ε)
  dsimp only [core, fExp, f, fK] at hcore_env htri
  linarith

/-- Single-cell pointwise bound on `fInt` for `u' ≥ 1` (`l ∈ {6, 8, 10, 12}`). -/
private lemma cellHigh4_pt_bound {Dt : ℝ} {DtI : Int} (hDt_pos : 0 < Dt)
    (hDt_eq : (DtI : ℝ) = Dt) {u' : ℕ} (hu'_pos : 1 ≤ u') (hu1_lt : ((u' + 1 : ℕ) : ℝ) < Dt)
    {row : Int × Int × Int} (hp : checkTierCell4 (DtI ^ 8) u' row = true)
    {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6) (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    (hk1_pos : 0 < (nearGauss4KCoeffs k l).1) (hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2)
    (x : ℝ) {z : ℝ} (hz : z ∈ Set.Icc ((u' : ℝ) / Dt) (((u' + 1 : ℕ) : ℝ) / Dt)) :
    let kc := nearGauss4KCoeffs k l
    let C0 : ℝ := (nearGauss4KLcm : ℝ) * Dt ^ 23 * (nearGauss4Scale6 : ℝ) * (nearGauss4Scale7 : ℝ)
    let C1 : ℝ := (nearGauss4KLcm : ℝ) * Dt ^ 31 * (nearGauss4Scale6 : ℝ) ^ 3
    let C2 : ℝ := (nearGauss4KLcm : ℝ) * Dt ^ 23 * (nearGauss4Scale6 : ℝ) ^ 2
      * (nearGauss4Scale7 : ℝ)
    (nearGaussK8z7 k l z / √(1 - z ^ 8)) * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
      ≤ (cellHighC0_4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ) / C0
        + x ^ 2 * ((4 * (cellHighDm0_4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2
              k l u' row : ℝ)) / C1
          + (cellHighDp4 (DtI ^ (16 + l)) (DtI ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u' row : ℝ)
              / C2) := by
  intro kc C0 C1 C2
  obtain ⟨hwUb_pos, _, hfUb_nn, _, hw_hi, hf_hi⟩ :=
    checkTierCell4_sound hDt_pos hDt_eq hu1_lt hp hz
  have hKL_val : (nearGauss4KLcm : ℝ) = 2522520 := by unfold nearGauss4KLcm; norm_num
  have hS6_pos : (0 : ℝ) < (nearGauss4Scale6 : ℝ) := by unfold nearGauss4Scale6; norm_num
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  have hz_pos : 0 < z := lt_of_lt_of_le
    (div_pos (Nat.cast_pos.2 (by omega)) hDt_pos) hz.1
  have hz_lt1 : z < 1 := hz.2.trans_lt ((div_lt_one hDt_pos).2 hu1_lt)
  have h1z8 : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz_pos.le hz_lt1 (by decide))
  have hK_pos := nearGaussK8z7_pos hk hl hz_pos hz_lt1.le
  set u := z * Dt
  have hu_lo : (u' : ℝ) ≤ u := by dsimp only [u]; linarith [(div_le_iff₀ hDt_pos).1 hz.1]
  have hu_hi : u ≤ (u' : ℝ) + 1 := by
    dsimp only [u]; rw [Nat.cast_succ] at hz; linarith [(le_div_iff₀ hDt_pos).1 hz.2]
  have hua_pos : 0 < (u' : ℝ) := Nat.cast_pos.2 (by omega)
  have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
  have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
  set m := cellTanIdx4 u' row.2.2
  unfold cellHighC0_4 cellHighDm0_4 cellHighDp4
  cases hm0 : m == 0
  · -- Branch `m ≠ 0`: tangent bound `1 - exp(-v) ≤ (tA + tB * v) / 10^7`
    simp only [show cellTanIdx4 u' row.2.2 = m from rfl, hm0, Bool.false_eq_true, ↓reduceIte,
      Int.cast_zero, mul_zero, zero_div, zero_add]
    have hm_lt130 : m < 130 := by
      dsimp only [m]; unfold cellTanIdx4
      split_ifs with h0 hbig
      · omega
      · omega
      · push Not at hbig
        have hlt_i : (896 * row.2.2 + 500000) / 1000000 < 130 := by omega
        omega
    set v : ℝ := (z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))
    have hv_nn : 0 ≤ v := by dsimp only [v]; positivity
    have hv_le : v ≤ ((row.2.2 : ℝ) / (nearGauss4Scale6 : ℝ)) * x ^ 2 := by
      have hm := mul_le_mul_of_nonneg_right hf_hi (sq_nonneg x)
      dsimp only [v]; linarith [show z ^ 8 / (2 * (1 - z ^ 8)) * x ^ 2
        = (z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)) by ring]
    obtain ⟨_, htB_nn, htan⟩ := one_sub_exp_neg_le_tan hm_lt130 hv_nn
    set tb := nearGauss4TanAB.getD m (nearGauss4Scale7, 0)
    have htan_x : 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
        ≤ (tb.1 : ℝ) / (nearGauss4Scale7 : ℝ)
          + ((tb.2 : ℝ) * (row.2.2 : ℝ))
              / ((nearGauss4Scale6 : ℝ) * (nearGauss4Scale7 : ℝ)) * x ^ 2 := by
      have hneg_v : -(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)) = -v := by dsimp only [v]; ring
      rw [hneg_v]
      have htBR : 0 ≤ (tb.2 : ℝ) := by exact_mod_cast htB_nn
      have hmv := mul_le_mul_of_nonneg_left hv_le htBR
      have hd := div_le_div_of_nonneg_right (add_le_add (le_refl (tb.1 : ℝ)) hmv) hS7_pos.le
      refine htan.trans (hd.trans_eq ?_)
      field_simp [hS6_pos.ne', hS7_pos.ne']
    set t1Hi : Int := if l ≤ 7 then imax4 (kc.1 * (u' : Int) ^ (7 - l) * DtI ^ (16 + l))
        (kc.1 * ((u' : Int) + 1) ^ (7 - l) * DtI ^ (16 + l))
      else intCeilDiv4 (kc.1 * DtI ^ (16 + l)) ((u' : Int) ^ (l - 7))
    set t2Hi : Int := imax4 (kc.2.1 * (u' : Int) ^ (15 - k) * DtI ^ (8 + k))
      (kc.2.1 * ((u' : Int) + 1) ^ (15 - k) * DtI ^ (8 + k))
    set kHi : Int := 8 * (t1Hi + t2Hi + kc.2.2 * ((u' : Int) + 1) ^ 23)
    have hK_le : nearGaussK8z7 k l z ≤ (kHi : ℝ) / ((nearGauss4KLcm : ℝ) * Dt ^ 23) := by
      have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * Dt ^ (8 + k)) (15 - k) hua_pos.le hu_lo hu_hi
      have h3_hi : (kc.2.2 : ℝ) * u ^ 23 ≤ (kc.2.2 : ℝ) * ((u' : ℝ) + 1) ^ 23 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua_pos.le.trans hu_lo) hu_hi 23) hk3R.le
      have hm2 : (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (15 - k) ≤ (t2Hi : ℝ) := by
        dsimp only [t2Hi]; rw [imax4_cast]; push_cast; rw [hDt_eq]
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      rw [le_div_iff₀ (by rw [hKL_val]; positivity), mul_comm]
      have hl7_all : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12 := by
        rcases hl with rfl | rfl | rfl | rfl <;> simp
      rcases hl with rfl | hl_gt
      · have h1 := monom_mem_Icc4 ((kc.1 : ℝ) * Dt ^ 22) 1 hua_pos.le hu_lo hu_hi
        have hm1 : (kc.1 : ℝ) * Dt ^ 22 * u ^ 1 ≤ (t1Hi : ℝ) := by
          dsimp only [t1Hi]; simp only [Nat.reduceLeDiff, ↓reduceIte, imax4_cast]
          push_cast; rw [hDt_eq]; simpa [mul_assoc, mul_comm, mul_left_comm] using h1.2
        have hfK_u : ((nearGauss4KLcm : ℝ) * Dt ^ 23) * nearGaussK8z7 k 6 z
            = 8 * ((kc.1 : ℝ) * Dt ^ 22 * u ^ 1 + (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (15 - k)
              + (kc.2.2 : ℝ) * u ^ 23) := by
          dsimp only [u, kc]; rw [hKL_val]; unfold nearGaussK8z7
          rcases hk with rfl | rfl | rfl <;> (norm_num; ring)
        rw [hfK_u]; dsimp only [kHi]; push_cast; linarith
      · have hl_gt7 : ¬(l ≤ 7) := by rcases hl_gt with rfl | rfl | rfl <;> decide
        have hupow : (u' : ℝ) ^ (l - 7) ≤ u ^ (l - 7) :=
          pow_le_pow_left₀ hua_pos.le hu_lo (l - 7)
        have ht1_le : (kc.1 : ℝ) * Dt ^ (16 + l) / u ^ (l - 7) ≤ (t1Hi : ℝ) := by
          dsimp only [t1Hi]; simp only [hl_gt7, ↓reduceIte]
          have hd1 := div_le_div_of_nonneg_left
            (by positivity : 0 ≤ (kc.1 : ℝ) * Dt ^ (16 + l))
            (pow_pos hua_pos (l - 7)) hupow
          refine hd1.trans ?_
          have hc_eq : (kc.1 : ℝ) * Dt ^ (16 + l) / (u' : ℝ) ^ (l - 7)
              = ((kc.1 * DtI ^ (16 + l) : Int) : ℝ)
                  / (((u' : Int) ^ (l - 7) : Int) : ℝ) := by
            push_cast; rw [hDt_eq]
          rw [hc_eq]
          exact div_le_intCeilDiv4 _ (pow_pos (by omega : (0 : Int) < (u' : Int)) (l - 7))
        have hfK_u : ((nearGauss4KLcm : ℝ) * Dt ^ 23) * nearGaussK8z7 k l z
            = 8 * ((kc.1 : ℝ) * Dt ^ (16 + l) / u ^ (l - 7)
              + (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (15 - k) + (kc.2.2 : ℝ) * u ^ 23) := by
          have h5z := z5_mul_nearGaussK8z7 hk hl7_all hz_pos.ne'
          dsimp only [u, kc] at h5z ⊢; rw [hKL_val]
          rcases hl_gt with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
            (norm_num at h5z ⊢; field_simp [hz_pos.ne'] at h5z ⊢; linarith)
        rw [hfK_u]; dsimp only [kHi]; push_cast; linarith
    have hf_ub : nearGaussK8z7 k l z / √(1 - z ^ 8)
        ≤ ((kHi : ℝ) * (row.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * Dt ^ 23 * (nearGauss4Scale6 : ℝ)) := by
      rw [div_eq_mul_one_div]
      exact (mul_le_mul hK_le hw_hi (one_div_nonneg.2 (Real.sqrt_nonneg _))
        (hK_pos.le.trans hK_le)).trans_eq (by ring)
    have hexp_nn : 0 ≤ 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) := by
      have : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg hz_pos.le 8) (sq_nonneg x))) (by positivity))
      linarith
    have hm := mul_le_mul hf_ub htan_x hexp_nn
      ((div_nonneg hK_pos.le (Real.sqrt_nonneg _)).trans hf_ub)
    refine hm.trans_eq ?_
    dsimp only [C0, C2, kHi, t1Hi, t2Hi, tb]
    push_cast
    field_simp [hS6_pos.ne', hS7_pos.ne', (by rw [hKL_val]; positivity : (nearGauss4KLcm : ℝ) ≠ 0),
      (pow_pos hDt_pos 23).ne']
  · -- Branch `m == 0`: linear bound `1 - exp(-v) ≤ v`
    simp only [show cellTanIdx4 u' row.2.2 = m from rfl, hm0, ↓reduceIte,
      Int.cast_zero, zero_div, zero_add, add_zero]
    have hsub_exp : 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
        ≤ (z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)) := by
      have hexp := Real.add_one_le_exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
      linarith [show -(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))
        = -((z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) by ring]
    obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1z8.le
    have h1 : (nearGaussK8z7 k l z / √(1 - z ^ 8))
          * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
        ≤ (x ^ 2 / 2) * ((z ^ 8 * nearGaussK8z7 k l z) / √(1 - z ^ 8) ^ 3) := by
      calc (nearGaussK8z7 k l z / √(1 - z ^ 8))
            * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
          ≤ (nearGaussK8z7 k l z / √(1 - z ^ 8)) * ((z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) :=
            mul_le_mul_of_nonneg_left hsub_exp (div_nonneg hK_pos.le (Real.sqrt_nonneg _))
        _ = (x ^ 2 / 2) * ((z ^ 8 * nearGaussK8z7 k l z) / √(1 - z ^ 8) ^ 3) := by
            have hs0 : √(1 - z ^ 8) ≠ 0 := (Real.sqrt_pos.2 h1z8).ne'
            rw [hs3]; field_simp [hs0, h1z8.ne']
    refine h1.trans ?_
    set t1H : Int := if l ≤ 7 then imax4 (kc.1 * (u' : Int) ^ (15 - l) * DtI ^ (16 + l))
        (kc.1 * ((u' : Int) + 1) ^ (15 - l) * DtI ^ (16 + l))
      else kc.1 * ((u' : Int) + 1) ^ (15 - l) * DtI ^ (16 + l)
    set t2H : Int := imax4 (kc.2.1 * (u' : Int) ^ (23 - k) * DtI ^ (8 + k))
      (kc.2.1 * ((u' : Int) + 1) ^ (23 - k) * DtI ^ (8 + k))
    have hnum_le : z ^ 8 * nearGaussK8z7 k l z
        ≤ (8 : ℝ) * ((t1H : ℝ) + (t2H : ℝ) + (kc.2.2 : ℝ) * ((u' : ℝ) + 1) ^ 31)
            / ((nearGauss4KLcm : ℝ) * Dt ^ 31) := by
      rw [z8_mul_nearGaussK8z7 hk hl hz_pos.ne',
        le_div_iff₀ (by rw [hKL_val]; positivity)]
      have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * Dt ^ (8 + k)) (23 - k) hua_pos.le hu_lo hu_hi
      have hm2 : (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (23 - k) ≤ (t2H : ℝ) := by
        dsimp only [t2H]; rw [imax4_cast]; push_cast; rw [hDt_eq]
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      have h3_hi : (kc.2.2 : ℝ) * u ^ 31 ≤ (kc.2.2 : ℝ) * ((u' : ℝ) + 1) ^ 31 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua_pos.le.trans hu_lo) hu_hi 31) hk3R.le
      have hm1 : (kc.1 : ℝ) * Dt ^ (16 + l) * u ^ (15 - l) ≤ (t1H : ℝ) := by
        dsimp only [t1H]
        split_ifs with hl7
        · have h1m := monom_mem_Icc4 ((kc.1 : ℝ) * Dt ^ (16 + l)) (15 - l) hua_pos.le hu_lo hu_hi
          rw [imax4_cast]; push_cast; rw [hDt_eq]
          simpa [mul_assoc, mul_comm, mul_left_comm] using h1m.2
        · push_cast; rw [hDt_eq]
          have hp := pow_le_pow_left₀ (hua_pos.le.trans hu_lo) hu_hi (15 - l)
          have := mul_le_mul_of_nonneg_left hp
            (mul_nonneg hk1R.le (pow_nonneg hDt_pos.le (16 + l)))
          linarith [show (kc.1 : ℝ) * Dt ^ (16 + l) * ((u' : ℝ) + 1) ^ (15 - l)
            = (kc.1 : ℝ) * ((u' : ℝ) + 1) ^ (15 - l) * Dt ^ (16 + l) by ring]
      have hid_u : ((8 / 2522520 : ℝ) * ((kc.1 : ℝ) * z ^ (15 - l)
            + (kc.2.1 : ℝ) * z ^ (23 - k) + (kc.2.2 : ℝ) * z ^ 31))
          * ((nearGauss4KLcm : ℝ) * Dt ^ 31)
          = 8 * ((kc.1 : ℝ) * Dt ^ (16 + l) * u ^ (15 - l)
            + (kc.2.1 : ℝ) * Dt ^ (8 + k) * u ^ (23 - k) + (kc.2.2 : ℝ) * u ^ 31) := by
        dsimp only [u, kc]; rw [hKL_val]
        rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
          (norm_num; ring)
      rw [hid_u]; linarith
    have hw3 : 1 / √(1 - z ^ 8) ^ 3 ≤ ((row.1 : ℝ) / (nearGauss4Scale6 : ℝ)) ^ 3 := by
      rw [show 1 / √(1 - z ^ 8) ^ 3 = (1 / √(1 - z ^ 8)) ^ 3 by rw [div_pow, one_pow]]
      exact pow_le_pow_left₀ (by positivity) hw_hi 3
    have hprod : (z ^ 8 * nearGaussK8z7 k l z) / √(1 - z ^ 8) ^ 3
        ≤ ((8 : ℝ) * ((t1H : ℝ) + (t2H : ℝ) + (kc.2.2 : ℝ) * ((u' : ℝ) + 1) ^ 31)
              / ((nearGauss4KLcm : ℝ) * Dt ^ 31))
            * ((row.1 : ℝ) / (nearGauss4Scale6 : ℝ)) ^ 3 := by
      rw [div_eq_mul_one_div]
      exact mul_le_mul hnum_le hw3 (by positivity)
        ((mul_nonneg (pow_nonneg hz_pos.le 8) hK_pos.le).trans hnum_le)
    have hmul_x := mul_le_mul_of_nonneg_left hprod (by positivity : 0 ≤ x ^ 2 / 2)
    refine hmul_x.trans_eq ?_
    dsimp only [C1, t1H, t2H]; push_cast
    field_simp [hS6_pos.ne', (by rw [hKL_val]; positivity : (nearGauss4KLcm : ℝ) ≠ 0),
      (pow_pos hDt_pos 31).ne']
    ring

set_option maxHeartbeats 800000 in
/-- Combined 3-tier + tail bound on `J_ε(x)` for `l ∈ {6, 8, 10, 12}`. -/
private lemma combined_high_J_bound {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    (hk1_pos : 0 < (nearGauss4KCoeffs k l).1) (hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    let kc := nearGauss4KCoeffs k l
    let h0 := sumTierHigh4 1024 0 nearGauss4Tier0 k l
    let h1 := sumTierHigh4 8192 7680 nearGauss4Tier1 k l
    let h2 := sumTierHigh4 65536 65280 nearGauss4Tier2 k l
    let c0Comb : Int := h0.1 * 64 ^ 24 + h1.1 * 8 ^ 24 + h2.1
    let dm0Comb : Int := h0.2.1 * 64 ^ 32 + h1.2.1 * 8 ^ 32 + h2.2.1
    let dpComb : Int := h0.2.2 * 64 ^ 24 + h1.2.2 * 8 ^ 24 + h2.2.2
    let den24I : Int := 2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 24 * nearGauss4Scale6
    let den32I : Int := nearGauss4Scale8 * nearGauss4Scale6 ^ 3 * nearGauss4KLcm * 65536 ^ 32
    let t1T : Int := if l == 6 then imax4 (kc.1 * 65535) (kc.1 * 65536) * 65536 ^ 22
      else intCeilDiv4 (kc.1 * 65536 ^ (16 + l)) (65535 ^ (l - 7))
    let ktHi : Int := 8 * (t1T + imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
      (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k)) + kc.2.2 * 65536 ^ 23)
    let c0Mesh7 : Int := intCeilDiv4 (nearGauss4CHi * c0Comb) den24I
    let c0Tail7 : Int := intCeilDiv4
      (nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7)
      (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6)
    let d2Part1 : Int := intCeilDiv4 (2 * nearGauss4CHi * dm0Comb * nearGauss4Scale7) den32I
    let d2Part2 : Int := intCeilDiv4 (nearGauss4CHi * dpComb) (den24I * nearGauss4Scale6)
    let J := (cGauss / 2) * ∫ z in ε..(1 - ε),
      (nearGaussK8z7 k l z / √(1 - z ^ 8))
        * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
    0 ≤ J ∧
    J ≤ (((c0Mesh7 + c0Tail7 : Int) : ℝ) + ((d2Part1 + d2Part2 : Int) : ℝ) * x ^ 2)
          / (nearGauss4Scale7 : ℝ) := by
  intro kc h0 h1 h2 c0Comb dm0Comb dpComb den24I den32I t1T ktHi c0Mesh7 c0Tail7 d2Part1 d2Part2 J
  have hab : ε ≤ 1 - ε := by linarith
  have hε65536 : ε < 1 / 65536 := by linarith
  have hKL_val : (nearGauss4KLcm : ℝ) = 2522520 := by unfold nearGauss4KLcm; norm_num
  have hS6_pos : (0 : ℝ) < (nearGauss4Scale6 : ℝ) := by unfold nearGauss4Scale6; norm_num
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  let fInt (z : ℝ) : ℝ := (nearGaussK8z7 k l z / √(1 - z ^ 8))
    * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
  have hfInt_cont : ContinuousOn fInt (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
        (by linarith [hz.2]) (by decide)))).ne')
      (continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
        fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
          (by linarith [hz.2]) (by decide))).ne')))
    unfold nearGaussK8z7
    rcases hl with rfl | rfl | rfl | rfl
    · simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop
    all_goals
      simp only [Nat.reduceLeDiff, ↓reduceIte]
      refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
        (by fun_prop))
      exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
        pow_ne_zero _ (lt_of_lt_of_le hε0 hz.1).ne'
  have hfInt_nn : ∀ z ∈ Set.Icc ε (1 - ε), 0 ≤ fInt z := fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hK := nearGaussK8z7_pos hk hl hz0 hz1.le
    have he1 : Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0.le 8) (sq_nonneg x)))
        (mul_nonneg zero_le_two (sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))).le))
    exact mul_nonneg (div_nonneg hK.le (Real.sqrt_nonneg _)) (sub_nonneg.2 he1)
  have hJ_nn : 0 ≤ J := by
    dsimp only [J]
    refine mul_nonneg (div_nonneg cGauss_pos.le zero_le_two) ?_
    rw [intervalIntegral.integral_of_le hab]
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hfInt_nn z ⟨hz.1.le, hz.2⟩
  refine ⟨hJ_nn, ?_⟩
  obtain ⟨hl0, hl1, hl2, hc0, hc1, hc2⟩ := tier_tables_ok
  -- Split `∫_ε^{1-ε} fInt` at `1 / 1024`, `15 / 16`, `255 / 256`, `65535 / 65536`:
  have hsplit_all : ∫ z in ε..(1 - ε), fInt z
      = (∫ z in ε..(1 / 1024), fInt z)
        + (∫ z in (1 / 1024 : ℝ)..(15 / 16), fInt z)
        + (∫ z in (15 / 16 : ℝ)..(255 / 256), fInt z)
        + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fInt z)
        + ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fInt z := by
    have s_a := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by linarith : ε ≤ 1 / 1024)
        (hfInt_cont.mono fun _ h ↦ ⟨h.1, h.2.trans (by linarith)⟩))
      (iInt_Icc4 (by norm_num : (1 / 1024 : ℝ) ≤ 15 / 16)
        (hfInt_cont.mono fun _ h ↦ ⟨(by linarith : ε ≤ 1 / 1024).trans h.1,
          h.2.trans (by linarith)⟩))
    have s_b := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by linarith : ε ≤ 15 / 16)
        (hfInt_cont.mono fun _ h ↦ ⟨h.1, h.2.trans (by linarith)⟩))
      (iInt_Icc4 (by norm_num : (15 / 16 : ℝ) ≤ 255 / 256)
        (hfInt_cont.mono fun _ h ↦ ⟨(by linarith : ε ≤ 15 / 16).trans h.1,
          h.2.trans (by linarith)⟩))
    have s_c := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by linarith : ε ≤ 255 / 256)
        (hfInt_cont.mono fun _ h ↦ ⟨h.1, h.2.trans (by linarith)⟩))
      (iInt_Icc4 (by norm_num : (255 / 256 : ℝ) ≤ 65535 / 65536)
        (hfInt_cont.mono fun _ h ↦ ⟨(by linarith : ε ≤ 255 / 256).trans h.1,
          h.2.trans (by linarith)⟩))
    have s_d := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc4 (by linarith : ε ≤ 65535 / 65536)
        (hfInt_cont.mono fun _ h ↦ ⟨h.1, h.2.trans (by linarith)⟩))
      (iInt_Icc4 (by linarith : (65535 / 65536 : ℝ) ≤ 1 - ε)
        (hfInt_cont.mono fun _ h ↦ ⟨(by linarith : ε ≤ 65535 / 65536).trans h.1, h.2⟩))
    linarith
  -- Tier 1 & Tier 2 & Tier 0.tail via `integral_le_sumListWithIdx4_quad`:
  have qb1 : ∫ z in (15 / 16 : ℝ)..(255 / 256), fInt z
      ≤ (h1.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h1.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 8192 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h1.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))) := by
    have hq := integral_le_sumListWithIdx4_quad (Dt := 8192) (by norm_num)
      (cellHighC0_4 (8192 ^ (16 + l)) (8192 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (fun u r ↦ 4 * cellHighDm0_4 (8192 ^ (16 + l)) (8192 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u r)
      (cellHighDp4 (8192 ^ (16 + l)) (8192 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (8192 ^ 8))
      (C0 := (nearGauss4KLcm : ℝ) * 8192 ^ 23 * (nearGauss4Scale6 : ℝ) * (nearGauss4Scale7 : ℝ))
      (C1 := (nearGauss4KLcm : ℝ) * 8192 ^ 31 * (nearGauss4Scale6 : ℝ) ^ 3)
      (C2 := (nearGauss4KLcm : ℝ) * 8192 ^ 23 * (nearGauss4Scale6 : ℝ) ^ 2 * (nearGauss4Scale7 : ℝ))
      (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) x
      7680 nearGauss4Tier1 hc1
      (by rw [hl1]; norm_num; exact hfInt_cont.mono fun _ hz ↦
        ⟨(by linarith : ε ≤ 15 / 16).trans hz.1, hz.2.trans (by linarith)⟩)
      (fun u' row hu1 hu2 hp z hz ↦ by
        rw [hl1] at hu2
        have hpt := cellHigh4_pt_bound (Dt := 8192) (DtI := 8192) (by norm_num) (by norm_num)
          (by omega) (by exact_mod_cast (by omega : u' + 1 < 8192)) hp hk hl hk1_pos hk3_pos x hz
        push_cast; exact hpt)
    have hmul4 : ∀ u L, (sumListWithIdx4
        (fun u' r ↦ 4 * cellHighDm0_4 (8192 ^ (16 + l)) (8192 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l u' r) u L : ℝ)
        = 4 * (sumListWithIdx4 (cellHighDm0_4 (8192 ^ (16 + l)) (8192 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l) u L : ℝ) := by
      intro u L; induction L generalizing u with
      | nil => simp [sumListWithIdx4]
      | cons _ rs ih => unfold sumListWithIdx4; push_cast; rw [ih (u + 1)]; ring
    rw [hl1] at hq; norm_num at hq; rw [hmul4] at hq
    dsimp only [h1, sumTierHigh4, kc]
    refine hq.trans_eq ?_; ring
  have qb2 : ∫ z in (255 / 256 : ℝ)..(65535 / 65536), fInt z
      ≤ (h2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h2.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h2.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))) := by
    have hq := integral_le_sumListWithIdx4_quad (Dt := 65536) (by norm_num)
      (cellHighC0_4 (65536 ^ (16 + l)) (65536 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (fun u r ↦ 4 * cellHighDm0_4 (65536 ^ (16 + l)) (65536 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u r)
      (cellHighDp4 (65536 ^ (16 + l)) (65536 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
      (checkTierCell4 (65536 ^ 8))
      (C0 := (nearGauss4KLcm : ℝ) * 65536 ^ 23 * (nearGauss4Scale6 : ℝ) * (nearGauss4Scale7 : ℝ))
      (C1 := (nearGauss4KLcm : ℝ) * 65536 ^ 31 * (nearGauss4Scale6 : ℝ) ^ 3)
      (C2 := (nearGauss4KLcm : ℝ) * 65536 ^ 23 * (nearGauss4Scale6 : ℝ) ^ 2
        * (nearGauss4Scale7 : ℝ))
      (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) x
      65280 nearGauss4Tier2 hc2
      (by rw [hl2]; norm_num; exact hfInt_cont.mono fun _ hz ↦
        ⟨(by linarith : ε ≤ 255 / 256).trans hz.1, hz.2.trans (by linarith)⟩)
      (fun u' row hu1 hu2 hp z hz ↦ by
        rw [hl2] at hu2
        have hpt := cellHigh4_pt_bound (Dt := 65536) (DtI := 65536) (by norm_num) (by norm_num)
          (by omega) (by exact_mod_cast (by omega : u' + 1 < 65536)) hp hk hl hk1_pos hk3_pos x hz
        push_cast; exact hpt)
    have hmul4 : ∀ u L, (sumListWithIdx4
        (fun u' r ↦ 4 * cellHighDm0_4 (65536 ^ (16 + l)) (65536 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l u' r) u L : ℝ)
        = 4 * (sumListWithIdx4 (cellHighDm0_4 (65536 ^ (16 + l)) (65536 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l) u L : ℝ) := by
      intro u L; induction L generalizing u with
      | nil => simp [sumListWithIdx4]
      | cons _ rs ih => unfold sumListWithIdx4; push_cast; rw [ih (u + 1)]; ring
    rw [hl2] at hq; norm_num at hq; rw [hmul4] at hq
    dsimp only [h2, sumTierHigh4, kc]
    refine hq.trans_eq ?_; ring
  -- Tier 0 (`[ε, 1 / 1024]` + `[1 / 1024, 15 / 16]`):
  have qb0 : (∫ z in ε..(1 / 1024), fInt z) + (∫ z in (1 / 1024 : ℝ)..(15 / 16), fInt z)
      ≤ (h0.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h0.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 1024 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h0.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))) := by
    cases htier0_eq : nearGauss4Tier0 with
    | nil => rw [htier0_eq] at hl0; simp at hl0
    | cons r0 rs0 =>
      rw [htier0_eq] at hl0 hc0
      have hrs0_len : rs0.length = 959 := by simp at hl0; omega
      unfold checkListWithIdx4 at hc0
      simp only [Bool.and_eq_true] at hc0
      -- Cell 0 (`[ε, 1 / 1024] ⊆ [0, 1 / 1024]`):
      let gHead0 (z : ℝ) : ℝ :=
        ((8 / 2522520 : ℝ) * ((kc.1 : ℝ) * z ^ (15 - l) + (kc.2.1 : ℝ) * z ^ (23 - k)
          + (kc.2.2 : ℝ) * z ^ 31)) / √(1 - z ^ 8) ^ 3
      have hg0_cont : ContinuousOn gHead0 (Set.Icc 0 (1 / 1024)) :=
        ContinuousOn.div (by fun_prop) ((ContinuousOn.sqrt (by fun_prop)).pow 3) fun z hz ↦
          pow_ne_zero 3 (Real.sqrt_pos.2 (sub_pos.2
            (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
      have hg0_nn : ∀ z ∈ Set.Icc 0 (1 / 1024), 0 ≤ gHead0 z := fun z hz ↦ by
        rcases hz.1.eq_or_lt with rfl | hz_pos
        · dsimp only [gHead0]
          rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;> norm_num
        · have hz1 : z < 1 := by linarith [hz.2]
          have hK := nearGaussK8z7_pos hk hl hz_pos hz1.le
          dsimp only [gHead0, kc]; rw [← z8_mul_nearGaussK8z7 hk hl hz_pos.ne']; positivity
      have hc0_int : ∫ z in ε..(1 / 1024), fInt z
          ≤ x ^ 2 * ((4 * (cellHighDm0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k))
              kc.1 kc.2.1 kc.2.2 k l 0 r0 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 1024 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)) := by
        have hm1 := intervalIntegral.integral_mono_on (by linarith : ε ≤ 1 / 1024)
          (iInt_Icc4 (by linarith) (hfInt_cont.mono fun _ h ↦ ⟨h.1, h.2.trans (by linarith)⟩))
          (iInt_Icc4 (by linarith) ((continuousOn_const (c := x ^ 2 / 2)).mul
            (hg0_cont.mono fun _ h ↦ ⟨hε0.le.trans h.1, h.2⟩)))
          fun z hz ↦ by
            have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
            have hz1 : z < 1 := by linarith [hz.2]
            have h1z8 : 0 < 1 - z ^ 8 := sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))
            have hK := nearGaussK8z7_pos hk hl hz0 hz1.le
            have hsub_e : 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
                ≤ (z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)) := by
              have hexp := Real.add_one_le_exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
              linarith [show -(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))
                = -((z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) by ring]
            obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows4 h1z8.le
            dsimp only [Pi.mul_apply, fInt, gHead0, kc]
            rw [← z8_mul_nearGaussK8z7 hk hl hz0.ne']
            calc (nearGaussK8z7 k l z / √(1 - z ^ 8))
                  * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
                ≤ (nearGaussK8z7 k l z / √(1 - z ^ 8)) * ((z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) :=
                  mul_le_mul_of_nonneg_left hsub_e (div_nonneg hK.le (Real.sqrt_nonneg _))
              _ = (x ^ 2 / 2) * ((z ^ 8 * nearGaussK8z7 k l z) / √(1 - z ^ 8) ^ 3) := by
                  have hs0 : √(1 - z ^ 8) ≠ 0 := (Real.sqrt_pos.2 h1z8).ne'
                  rw [hs3]; field_simp [hs0, h1z8.ne']
        dsimp only [Pi.mul_apply] at hm1; rw [intervalIntegral.integral_const_mul] at hm1
        have hm2 := integral_nonneg_le_of_subinterval4 hε0.le (by linarith) hg0_cont hg0_nn
        have hm3 := intervalIntegral.integral_mono_on (by norm_num : (0 : ℝ) ≤ 1 / 1024)
          (iInt_Icc4 (by norm_num) hg0_cont)
          (iInt_Icc4 (by norm_num) (continuousOn_const
            (c := (8 : ℝ) * (((if l ≤ 7 then imax4 (kc.1 * (0 : Int) ^ (15 - l) * 1024 ^ (16 + l))
                (kc.1 * (1 : Int) ^ (15 - l) * 1024 ^ (16 + l))
              else kc.1 * (1 : Int) ^ (15 - l) * 1024 ^ (16 + l) : Int) : ℝ)
              + (imax4 (kc.2.1 * (0 : Int) ^ (23 - k) * 1024 ^ (8 + k))
                  (kc.2.1 * (1 : Int) ^ (23 - k) * 1024 ^ (8 + k)) : ℝ)
              + (kc.2.2 : ℝ) * 1 ^ 31) / ((nearGauss4KLcm : ℝ) * 1024 ^ 31)
              * ((r0.1 : ℝ) / (nearGauss4Scale6 : ℝ)) ^ 3))) fun z hz ↦ by
            obtain ⟨_, _, _, _, hw_hi, _⟩ := checkTierCell4_sound (Dt := 1024) (DtI := 1024)
              (by norm_num) (by norm_num) (by norm_num) hc0.1
              (by simpa using hz : z ∈ Set.Icc (((0 : ℕ) : ℝ) / 1024) (((0 + 1 : ℕ) : ℝ) / 1024))
            have hz0_nn : 0 ≤ z := hz.1
            set u := z * 1024
            have hu0 : 0 ≤ u := by dsimp only [u]; positivity
            have hu1 : u ≤ 1 := by dsimp only [u]; linarith [hz.2]
            have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
            have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
            set t1H0 : Int := if l ≤ 7 then imax4 (kc.1 * (0 : Int) ^ (15 - l) * 1024 ^ (16 + l))
                (kc.1 * (1 : Int) ^ (15 - l) * 1024 ^ (16 + l))
              else kc.1 * (1 : Int) ^ (15 - l) * 1024 ^ (16 + l)
            set t2H0 : Int := imax4 (kc.2.1 * (0 : Int) ^ (23 - k) * 1024 ^ (8 + k))
              (kc.2.1 * (1 : Int) ^ (23 - k) * 1024 ^ (8 + k))
            have hm2_u : (kc.2.1 : ℝ) * 1024 ^ (8 + k) * u ^ (23 - k) ≤ (t2H0 : ℝ) := by
              have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * 1024 ^ (8 + k)) (23 - k)
                (by norm_num) hu0 hu1
              dsimp only [t2H0]; rw [imax4_cast]; push_cast
              simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
            have hm1_u : (kc.1 : ℝ) * 1024 ^ (16 + l) * u ^ (15 - l) ≤ (t1H0 : ℝ) := by
              dsimp only [t1H0]; split_ifs with hl7
              · have h1m := monom_mem_Icc4 ((kc.1 : ℝ) * 1024 ^ (16 + l)) (15 - l)
                  (by norm_num) hu0 hu1
                rw [imax4_cast]; push_cast
                simpa [mul_assoc, mul_comm, mul_left_comm] using h1m.2
              · push_cast
                have hp := pow_le_pow_left₀ hu0 hu1 (15 - l)
                have := mul_le_mul_of_nonneg_left hp
                  (by positivity : 0 ≤ (kc.1 : ℝ) * 1024 ^ (16 + l))
                linarith [show (kc.1 : ℝ) * 1024 ^ (16 + l) * (1 : ℝ) ^ (15 - l)
                  = (kc.1 : ℝ) * (1 : ℝ) ^ (15 - l) * 1024 ^ (16 + l) by ring]
            have h3_u : (kc.2.2 : ℝ) * u ^ 31 ≤ (kc.2.2 : ℝ) * 1 ^ 31 :=
              mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hu0 hu1 31) hk3R.le
            have hnum_le : ((8 / 2522520 : ℝ) * ((kc.1 : ℝ) * z ^ (15 - l)
                  + (kc.2.1 : ℝ) * z ^ (23 - k) + (kc.2.2 : ℝ) * z ^ 31))
                ≤ (8 : ℝ) * ((t1H0 : ℝ) + (t2H0 : ℝ) + (kc.2.2 : ℝ) * 1 ^ 31)
                    / ((nearGauss4KLcm : ℝ) * 1024 ^ 31) := by
              rw [le_div_iff₀ (by rw [hKL_val]; norm_num)]
              have hid_u : ((8 / 2522520 : ℝ) * ((kc.1 : ℝ) * z ^ (15 - l)
                    + (kc.2.1 : ℝ) * z ^ (23 - k) + (kc.2.2 : ℝ) * z ^ 31))
                  * ((nearGauss4KLcm : ℝ) * 1024 ^ 31)
                  = 8 * ((kc.1 : ℝ) * 1024 ^ (16 + l) * u ^ (15 - l)
                    + (kc.2.1 : ℝ) * 1024 ^ (8 + k) * u ^ (23 - k) + (kc.2.2 : ℝ) * u ^ 31) := by
                dsimp only [u, kc]; rw [hKL_val]
                rcases hl with rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
                  (norm_num; ring)
              rw [hid_u]; linarith
            have hw3 : 1 / √(1 - z ^ 8) ^ 3 ≤ ((r0.1 : ℝ) / (nearGauss4Scale6 : ℝ)) ^ 3 := by
              rw [show 1 / √(1 - z ^ 8) ^ 3 = (1 / √(1 - z ^ 8)) ^ 3 by rw [div_pow, one_pow]]
              exact pow_le_pow_left₀ (by positivity) hw_hi 3
            have h1z8 : 0 < 1 - z ^ 8 :=
              sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide))
            have hg0_z := hg0_nn z hz
            have hnum_nn : 0 ≤ ((8 / 2522520 : ℝ) * ((kc.1 : ℝ) * z ^ (15 - l)
                + (kc.2.1 : ℝ) * z ^ (23 - k) + (kc.2.2 : ℝ) * z ^ 31)) :=
              ((div_nonneg_iff.1 hg0_z).resolve_right
                fun h ↦ absurd h.2 (not_le_of_gt (pow_pos (Real.sqrt_pos.2 h1z8) 3))).1
            dsimp only [gHead0]; rw [div_eq_mul_one_div]
            refine (mul_le_mul hnum_le hw3 (by positivity) (hnum_nn.trans hnum_le)).trans_eq ?_
            rfl
        rw [intervalIntegral.integral_const, smul_eq_mul] at hm3
        have hm123 := hm1.trans (mul_le_mul_of_nonneg_left (hm2.trans hm3)
          (by positivity : 0 ≤ x ^ 2 / 2))
        refine hm123.trans_eq ?_
        unfold cellHighDm0_4 cellTanIdx4
        simp only [beq_self_eq_true, ↓reduceIte, Nat.cast_zero, zero_add]
        rcases hl with rfl | rfl | rfl | rfl <;>
          (simp only [Nat.reduceLeDiff, ↓reduceIte]; push_cast;
           field_simp [hS6_pos.ne', (by rw [hKL_val]; norm_num : (nearGauss4KLcm : ℝ) ≠ 0)];
           ring)
      -- Cells `1..959` (`[1 / 1024, 15 / 16]`):
      have hq_rs0 := integral_le_sumListWithIdx4_quad (Dt := 1024) (by norm_num)
        (cellHighC0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
        (fun u r ↦ 4 * cellHighDm0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l u r)
        (cellHighDp4 (1024 ^ (16 + l)) (1024 ^ (8 + k)) kc.1 kc.2.1 kc.2.2 k l)
        (checkTierCell4 (1024 ^ 8))
        (C0 := (nearGauss4KLcm : ℝ) * 1024 ^ 23 * (nearGauss4Scale6 : ℝ) * (nearGauss4Scale7 : ℝ))
        (C1 := (nearGauss4KLcm : ℝ) * 1024 ^ 31 * (nearGauss4Scale6 : ℝ) ^ 3)
        (C2 := (nearGauss4KLcm : ℝ) * 1024 ^ 23 * (nearGauss4Scale6 : ℝ) ^ 2
          * (nearGauss4Scale7 : ℝ))
        (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) (by rw [hKL_val]; positivity) x
        1 rs0 hc0.2
        (by rw [hrs0_len]; norm_num; exact hfInt_cont.mono fun _ hz ↦
          ⟨(by linarith : ε ≤ 1 / 1024).trans hz.1, hz.2.trans (by linarith)⟩)
        (fun u' row hu1 hu2 hp z hz ↦ by
          rw [hrs0_len] at hu2
          have hpt := cellHigh4_pt_bound (Dt := 1024) (DtI := 1024) (by norm_num) (by norm_num)
            hu1 (by exact_mod_cast (by omega : u' + 1 < 1024)) hp hk hl hk1_pos hk3_pos x hz
          push_cast; exact hpt)
      have hmul4 : ∀ u L, (sumListWithIdx4
          (fun u' r ↦ 4 * cellHighDm0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k))
            kc.1 kc.2.1 kc.2.2 k l u' r) u L : ℝ)
          = 4 * (sumListWithIdx4 (cellHighDm0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k))
            kc.1 kc.2.1 kc.2.2 k l) u L : ℝ) := by
        intro u L; induction L generalizing u with
        | nil => simp [sumListWithIdx4]
        | cons _ rs ih => unfold sumListWithIdx4; push_cast; rw [ih (u + 1)]; ring
      rw [hrs0_len] at hq_rs0; norm_num at hq_rs0; rw [hmul4] at hq_rs0
      have hc0_z : cellHighC0_4 (1024 ^ (16 + l)) (1024 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l 0 r0 = 0 := by
        unfold cellHighC0_4 cellTanIdx4; simp
      have hdp_z : cellHighDp4 (1024 ^ (16 + l)) (1024 ^ (8 + k))
          kc.1 kc.2.1 kc.2.2 k l 0 r0 = 0 := by
        unfold cellHighDp4 cellTanIdx4; simp
      dsimp only [h0, sumTierHigh4, kc]
      rw [htier0_eq]
      unfold sumListWithIdx4
      rw [hc0_z, hdp_z]
      push_cast
      have hsum_eq := add_le_add hc0_int hq_rs0
      refine hsum_eq.trans_eq ?_; ring
  -- Tail `[65535 / 65536, 1 - ε]`:
  have qtail : (cGauss / 2) * (∫ z in (65535 / 65536 : ℝ)..(1 - ε), fInt z)
      ≤ (c0Tail7 : ℝ) / (nearGauss4Scale7 : ℝ) := by
    have hhab_t : (65535 / 65536 : ℝ) ≤ 1 - ε := by linarith
    have hcont_inv : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 8))
        (Set.Icc (65535 / 65536) (1 - ε)) :=
      ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide)))).ne'
    have hpt_t : ∀ z ∈ Set.Icc (65535 / 65536 : ℝ) (1 - ε),
        fInt z ≤ ((ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23)) * (1 / √(1 - z ^ 8)) :=
        fun z hz ↦ by
      have hz_pos : 0 < z := by linarith [hz.1]
      have hz1 : z < 1 := by linarith [hz.2]
      have hK_pos := nearGaussK8z7_pos hk hl hz_pos hz1.le
      set u := z * 65536
      have hu_lo : (65535 : ℝ) ≤ u := by dsimp only [u]; linarith [hz.1]
      have hu_hi : u ≤ 65536 := by dsimp only [u]; linarith [hz.2]
      have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
      have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
      have h2 := monom_mem_Icc4 ((kc.2.1 : ℝ) * (65536 : ℝ) ^ (8 + k)) (15 - k)
        (by norm_num) hu_lo hu_hi
      have hm2 : (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k)
          ≤ (imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
              (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k)) : ℝ) := by
        rw [imax4_cast]; push_cast; simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      have h3_hi : (kc.2.2 : ℝ) * u ^ 23 ≤ (kc.2.2 : ℝ) * 65536 ^ 23 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hu_hi 23) hk3R.le
      have hK_le : nearGaussK8z7 k l z
          ≤ (ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := by
        rw [le_div_iff₀ (by rw [hKL_val]; norm_num), mul_comm]
        have hl7_all : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12 := by
          rcases hl with rfl | rfl | rfl | rfl <;> simp
        rcases hl with rfl | hl_gt
        · have h1m := monom_mem_Icc4 ((kc.1 : ℝ) * 65536 ^ 22) 1 (by norm_num) hu_lo hu_hi
          have hm1 : (kc.1 : ℝ) * 65536 ^ 22 * u ^ 1 ≤ (t1T : ℝ) := by
            dsimp only [t1T]; simp only [beq_self_eq_true, ↓reduceIte, Int.cast_mul, imax4_cast]
            push_cast
            have h1m' : (kc.1 : ℝ) * u ≤ max ((kc.1 : ℝ) * 65535) ((kc.1 : ℝ) * 65536) := by
              have := monom_mem_Icc4 (kc.1 : ℝ) 1 (by norm_num) hu_lo hu_hi
              simpa using this.2
            have := mul_le_mul_of_nonneg_right h1m' (by norm_num : (0 : ℝ) ≤ 65536 ^ 22)
            linarith
          have hfK_u : ((nearGauss4KLcm : ℝ) * 65536 ^ 23) * nearGaussK8z7 k 6 z
              = 8 * ((kc.1 : ℝ) * 65536 ^ 22 * u ^ 1 + (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k)
                + (kc.2.2 : ℝ) * u ^ 23) := by
            dsimp only [u, kc]; rw [hKL_val]; unfold nearGaussK8z7
            rcases hk with rfl | rfl | rfl <;> (norm_num; ring)
          rw [hfK_u]; dsimp only [ktHi]; push_cast; linarith
        · have hl_b6 : (l == 6) = false := by rcases hl_gt with rfl | rfl | rfl <;> decide
          have hupow : (65535 : ℝ) ^ (l - 7) ≤ u ^ (l - 7) :=
            pow_le_pow_left₀ (by norm_num) hu_lo (l - 7)
          have ht1_le : (kc.1 : ℝ) * 65536 ^ (16 + l) / u ^ (l - 7) ≤ (t1T : ℝ) := by
            dsimp only [t1T]; simp only [hl_b6, Bool.false_eq_true, ↓reduceIte]
            have hd1 := div_le_div_of_nonneg_left
              (by positivity : 0 ≤ (kc.1 : ℝ) * 65536 ^ (16 + l))
              (by positivity : 0 < (65535 : ℝ) ^ (l - 7)) hupow
            refine hd1.trans ?_
            have hc_eq : (kc.1 : ℝ) * 65536 ^ (16 + l) / (65535 : ℝ) ^ (l - 7)
                = ((kc.1 * 65536 ^ (16 + l) : Int) : ℝ)
                    / ((65535 ^ (l - 7) : Int) : ℝ) := by push_cast; rfl
            rw [hc_eq]
            exact div_le_intCeilDiv4 _ (pow_pos (by decide : (0 : Int) < 65535) (l - 7))
          have hfK_u : ((nearGauss4KLcm : ℝ) * 65536 ^ 23) * nearGaussK8z7 k l z
              = 8 * ((kc.1 : ℝ) * 65536 ^ (16 + l) / u ^ (l - 7)
                + (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k) + (kc.2.2 : ℝ) * u ^ 23) := by
            have h5z := z5_mul_nearGaussK8z7 hk hl7_all hz_pos.ne'
            dsimp only [u, kc] at h5z ⊢; rw [hKL_val]
            rcases hl_gt with rfl | rfl | rfl <;> rcases hk with rfl | rfl | rfl <;>
              (norm_num at h5z ⊢; field_simp [hz_pos.ne'] at h5z ⊢; linarith)
          rw [hfK_u]; dsimp only [ktHi]; push_cast; linarith
      have he_le1 : 1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))) ≤ 1 := by
        linarith [Real.exp_pos (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))]
      dsimp only [fInt]
      calc (nearGaussK8z7 k l z / √(1 - z ^ 8))
            * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
          ≤ nearGaussK8z7 k l z / √(1 - z ^ 8) :=
            mul_le_of_le_one_right (div_nonneg hK_pos.le (Real.sqrt_nonneg _)) he_le1
        _ ≤ ((ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23)) * (1 / √(1 - z ^ 8)) := by
            rw [div_eq_mul_one_div]
            exact mul_le_mul_of_nonneg_right hK_le (by positivity)
    have hkt_nn : 0 ≤ (ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := by
      have hz0 : (65535 / 65536 : ℝ) ∈ Set.Icc (65535 / 65536) (1 - ε) := ⟨le_rfl, hhab_t⟩
      have h1 := (hfInt_nn _ ⟨by linarith, hhab_t⟩).trans (hpt_t _ hz0)
      have hsq_pos : 0 < 1 / √(1 - (65535 / 65536 : ℝ) ^ 8) :=
        one_div_pos.2 (Real.sqrt_pos.2 (by norm_num))
      by_contra hlt; push Not at hlt
      linarith [mul_neg_of_neg_of_pos hlt hsq_pos]
    have hm := intervalIntegral.integral_mono_on hhab_t
      (iInt_Icc4 hhab_t (hfInt_cont.mono fun _ h ↦ ⟨by linarith [h.1], h.2⟩))
      (iInt_Icc4 hhab_t (continuousOn_const.mul hcont_inv)) hpt_t
    dsimp only [Pi.mul_apply] at hm; rw [intervalIntegral.integral_const_mul] at hm
    have htail_sq := tail_integral_inv_sqrt_z8_le hε0 hε65536
    have hnn_int : 0 ≤ ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fInt z := by
      rw [intervalIntegral.integral_of_le hhab_t]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hfInt_nn z ⟨by linarith [hz.1], hz.2⟩
    have h1 := mul_le_mul cGauss_half_le4
      (hm.trans (mul_le_mul_of_nonneg_left htail_sq hkt_nn)) hnn_int
      (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
    refine h1.trans ?_
    dsimp only [c0Tail7]
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * (((ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23))
            * ((nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ)))
        = (((nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7 : Int) : ℝ)
            / ((2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6 : Int) : ℝ))
            / (nearGauss4Scale7 : ℝ) := by
      push_cast; field_simp [hS7_pos.ne']; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 _
        (by unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide)) hS7_pos.le
  -- Combine `qb0 + qb1 + qb2 + qtail`:
  have hmesh_int_nn : 0 ≤ (∫ z in ε..(1 / 1024), fInt z)
      + (∫ z in (1 / 1024 : ℝ)..(15 / 16), fInt z)
      + (∫ z in (15 / 16 : ℝ)..(255 / 256), fInt z)
      + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fInt z) := by
    have p1 : 0 ≤ ∫ z in ε..(1 / 1024), fInt z := by
      rw [intervalIntegral.integral_of_le (by linarith)]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        hfInt_nn z ⟨hz.1.le, hz.2.trans (by linarith)⟩
    have p2 : 0 ≤ ∫ z in (1 / 1024 : ℝ)..(15 / 16), fInt z := by
      rw [intervalIntegral.integral_of_le (by norm_num)]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        hfInt_nn z ⟨by linarith [hz.1], hz.2.trans (by linarith)⟩
    have p3 : 0 ≤ ∫ z in (15 / 16 : ℝ)..(255 / 256), fInt z := by
      rw [intervalIntegral.integral_of_le (by norm_num)]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        hfInt_nn z ⟨by linarith [hz.1], hz.2.trans (by linarith)⟩
    have p4 : 0 ≤ ∫ z in (255 / 256 : ℝ)..(65535 / 65536), fInt z := by
      rw [intervalIntegral.integral_of_le (by norm_num)]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        hfInt_nn z ⟨by linarith [hz.1], hz.2.trans (by linarith)⟩
    linarith
  have hmesh_sum := add_le_add (add_le_add qb0 qb1) qb2
  have hmesh_rew : (h0.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ)
          * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h0.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 1024 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h0.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 1024 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ)))
      + ((h1.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h1.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 8192 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h1.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 8192 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))))
      + ((h2.1 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (h2.2.1 : ℝ))
            / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (h2.2.2 : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))))
      = (c0Comb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
        + x ^ 2 * ((4 * (dm0Comb : ℝ))
            / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
          + (dpComb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ))) := by
    dsimp only [c0Comb, dm0Comb, dpComb]
    push_cast
    field_simp [hS6_pos.ne', hS7_pos.ne', (by rw [hKL_val]; norm_num : (nearGauss4KLcm : ℝ) ≠ 0)]
    ring
  rw [hmesh_rew] at hmesh_sum
  have hmc := mul_le_mul cGauss_half_le4 hmesh_sum hmesh_int_nn
    (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
  have hc0_ceil : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
        * ((c0Comb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ)))
      ≤ (c0Mesh7 : ℝ) / (nearGauss4Scale7 : ℝ) := by
    dsimp only [c0Mesh7]
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * ((c0Comb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
              * (nearGauss4Scale7 : ℝ)))
        = (((nearGauss4CHi * c0Comb : Int) : ℝ) / (den24I : ℝ)) / (nearGauss4Scale7 : ℝ) := by
      dsimp only [den24I]; push_cast; field_simp [hS7_pos.ne']; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 _
        (by dsimp only [den24I]; unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide))
      hS7_pos.le
  have hdm0_ceil : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
        * ((4 * (dm0Comb : ℝ)) / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3))
      ≤ (d2Part1 : ℝ) / (nearGauss4Scale7 : ℝ) := by
    dsimp only [d2Part1]
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * ((4 * (dm0Comb : ℝ))
              / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3))
        = (((2 * nearGauss4CHi * dm0Comb * nearGauss4Scale7 : Int) : ℝ) / (den32I : ℝ))
            / (nearGauss4Scale7 : ℝ) := by
      dsimp only [den32I]; push_cast; field_simp [hS7_pos.ne']; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 _
        (by dsimp only [den32I]; unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide))
      hS7_pos.le
  have hdp_ceil : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
        * ((dpComb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
            * (nearGauss4Scale7 : ℝ)))
      ≤ (d2Part2 : ℝ) / (nearGauss4Scale7 : ℝ) := by
    dsimp only [d2Part2]
    have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * ((dpComb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
              * (nearGauss4Scale7 : ℝ)))
        = (((nearGauss4CHi * dpComb : Int) : ℝ) / ((den24I * nearGauss4Scale6 : Int) : ℝ))
            / (nearGauss4Scale7 : ℝ) := by
      dsimp only [den24I]; push_cast; field_simp [hS7_pos.ne']; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv4 _
        (by dsimp only [den24I]; unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide))
      hS7_pos.le
  have hd2_x := mul_le_mul_of_nonneg_right (add_le_add hdm0_ceil hdp_ceil) (sq_nonneg x)
  have hJ_split : J = (cGauss / 2) * ((∫ z in ε..(1 / 1024), fInt z)
        + (∫ z in (1 / 1024 : ℝ)..(15 / 16), fInt z)
        + (∫ z in (15 / 16 : ℝ)..(255 / 256), fInt z)
        + (∫ z in (255 / 256 : ℝ)..(65535 / 65536), fInt z))
      + (cGauss / 2) * ∫ z in (65535 / 65536 : ℝ)..(1 - ε), fInt z := by
    dsimp only [J, fInt]; rw [hsplit_all]; ring
  rw [hJ_split]
  push_cast
  have hlin : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
        * ((c0Comb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
            * (nearGauss4Scale7 : ℝ))
          + x ^ 2 * ((4 * (dm0Comb : ℝ))
              / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3)
            + (dpComb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
                * (nearGauss4Scale7 : ℝ))))
      = ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
          * ((c0Comb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ)
              * (nearGauss4Scale7 : ℝ)))
        + (((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
            * ((4 * (dm0Comb : ℝ))
                / ((nearGauss4KLcm : ℝ) * 65536 ^ 32 * (nearGauss4Scale6 : ℝ) ^ 3))
          + ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
            * ((dpComb : ℝ) / ((nearGauss4KLcm : ℝ) * 65536 ^ 24 * (nearGauss4Scale6 : ℝ) ^ 2
                * (nearGauss4Scale7 : ℝ)))) * x ^ 2 := by ring
  rw [hlin] at hmc
  have hrhs_eq : (((c0Mesh7 : ℝ) + (c0Tail7 : ℝ)) + ((d2Part1 : ℝ) + (d2Part2 : ℝ)) * x ^ 2)
        / (nearGauss4Scale7 : ℝ)
      = (c0Mesh7 : ℝ) / (nearGauss4Scale7 : ℝ) + (c0Tail7 : ℝ) / (nearGauss4Scale7 : ℝ)
        + ((d2Part1 : ℝ) / (nearGauss4Scale7 : ℝ)
            + (d2Part2 : ℝ) / (nearGauss4Scale7 : ℝ)) * x ^ 2 := by ring
  rw [hrhs_eq]
  linarith

set_option maxHeartbeats 800000 in
private lemma checkEnv4High_sound {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12) (hchk : checkEnv4High k l = true)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ4 k l ε x - cCenter4 k l ε|
      ≤ (((nearGauss4Env k l).1 : ℝ)
            + ((nearGauss4Env k l).2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
          / (nearGauss4Scale7 : ℝ)
        + 100000 * √ε * (1 + x ^ 2) := by
  have hε4 : ε ≤ 1 / 4 := by linarith
  have hε65536 : ε < 1 / 65536 := by linarith
  have hab : ε ≤ 1 - ε := by linarith
  have hS7_pos : (0 : ℝ) < (nearGauss4Scale7 : ℝ) := by unfold nearGauss4Scale7; norm_num
  have hKL_val : (nearGauss4KLcm : ℝ) = 2522520 := by unfold nearGauss4KLcm; norm_num
  have hk1_pos : 0 < (nearGauss4KCoeffs k l).1 := by
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> decide
  have hk3_pos : 0 < (nearGauss4KCoeffs k l).2.2 := by
    rcases hk with rfl | rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl <;> decide
  obtain ⟨hJ_nn, hJ_ub⟩ := combined_high_J_bound hk hl hk1_pos hk3_pos hε0 hε_hi x
  unfold checkEnv4High at hchk
  generalize sumTierHigh4 1024 0 nearGauss4Tier0 k l = h0 at hchk hJ_ub
  generalize sumTierHigh4 8192 7680 nearGauss4Tier1 k l = h1 at hchk hJ_ub
  generalize sumTierHigh4 65536 65280 nearGauss4Tier2 k l = h2 at hchk hJ_ub
  set kc := nearGauss4KCoeffs k l
  set env := nearGauss4Env k l
  set cAux := nearGauss4CenterAux k l
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hchk
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, _⟩, _⟩, hDkl_nn⟩, hDkl_ge⟩, hbranch⟩ := hchk
  set c0Comb : Int := h0.1 * 64 ^ 24 + h1.1 * 8 ^ 24 + h2.1
  set dm0Comb : Int := h0.2.1 * 64 ^ 32 + h1.2.1 * 8 ^ 32 + h2.2.1
  set dpComb : Int := h0.2.2 * 64 ^ 24 + h1.2.2 * 8 ^ 24 + h2.2.2
  set den24I : Int := 2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 24 * nearGauss4Scale6
  have hden24_pos : 0 < den24I := by
    dsimp only [den24I]; unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide
  set den32I : Int := nearGauss4Scale8 * nearGauss4Scale6 ^ 3 * nearGauss4KLcm * 65536 ^ 32
  set t1T : Int := if l == 6 then imax4 (kc.1 * 65535) (kc.1 * 65536) * 65536 ^ 22
    else intCeilDiv4 (kc.1 * 65536 ^ (16 + l)) (65535 ^ (l - 7))
  set ktHi : Int := 8 * (t1T + imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
    (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k)) + kc.2.2 * 65536 ^ 23)
  set c0Mesh7 : Int := intCeilDiv4 (nearGauss4CHi * c0Comb) den24I
  set c0Tail7 : Int := intCeilDiv4
    (nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7)
    (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6)
  set C0Int : Int := c0Mesh7 + c0Tail7
  set d2Part1 : Int := intCeilDiv4 (2 * nearGauss4CHi * dm0Comb * nearGauss4Scale7) den32I
  set d2Part2 : Int := intCeilDiv4 (nearGauss4CHi * dpComb) (den24I * nearGauss4Scale6)
  set J := (cGauss / 2) * ∫ z in ε..(1 - ε),
    (nearGaussK8z7 k l z / √(1 - z ^ 8))
      * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
  have hDklR_nn : 0 ≤ (env.2.1 : ℝ) := by exact_mod_cast hDkl_nn
  have hDklR_ge : (d2Part1 + d2Part2 : Int) ≤ (env.2.1 : ℝ) := by exact_mod_cast hDkl_ge
  have hJ_ub' : J ≤ ((C0Int : ℝ) + (env.2.1 : ℝ) * x ^ 2) / (nearGauss4Scale7 : ℝ) := by
    refine hJ_ub.trans ?_
    refine div_le_div_of_nonneg_right ?_ hS7_pos.le
    have hm := mul_le_mul_of_nonneg_right hDklR_ge (sq_nonneg x)
    dsimp only [C0Int]; push_cast at hm ⊢; linarith
  have hmax1 : (7 / 4 : ℝ) ≤ max (7 / 4) (x ^ 2 - 7 / 4) := le_max_left _ _
  have hmax2 : x ^ 2 - 7 / 4 ≤ max (7 / 4) (x ^ 2 - 7 / 4) := le_max_right _ _
  rcases hl with rfl | hl_gt
  · -- Case `l = 6`:
    have hl4 : (6 : ℕ) = 0 ∨ 6 = 2 ∨ 6 = 4 ∨ 6 = 6 := Or.inr (Or.inr (Or.inr rfl))
    obtain ⟨hm_spUb, _, hm_spLb, _⟩ := combined_low_mesh_bounds hk hl4 hk3_pos
    generalize sumTierLow4 1024 0 nearGauss4Tier0 k 6 = s0 at hbranch hm_spUb hm_spLb
    generalize sumTierLow4 8192 7680 nearGauss4Tier1 k 6 = s1 at hbranch hm_spUb hm_spLb
    generalize sumTierLow4 65536 65280 nearGauss4Tier2 k 6 = s2 at hbranch hm_spUb hm_spLb
    simp only [↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hbranch
    obtain ⟨⟨⟨⟨hspUb_nn, hspLb_nn⟩, _⟩, hA1⟩, hA2⟩ := hbranch
    set spUb : Int := s0.1 * 64 ^ 24 + s1.1 * 8 ^ 24 + s2.1
    set spLb : Int := s0.2.1 * 64 ^ 24 + s1.2.1 * 8 ^ 24 + s2.2.1
    set denTop : ℝ := (nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 24 * (nearGauss4Scale6 : ℝ)
    have hdenTop_pos : 0 < denTop := by
      dsimp only [denTop]; rw [hKL_val]; unfold nearGauss4Scale6; positivity
    let f (z : ℝ) : ℝ := nearGaussK8z7 k 6 z / √(1 - z ^ 8)
    have hf_cont : ContinuousOn f (Set.Icc 0 (1 - ε)) :=
      ContinuousOn.div (by unfold nearGaussK8z7; simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
        (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
    have hf_eps : ContinuousOn f (Set.Icc ε (1 - ε)) :=
      hf_cont.mono fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩
    let fPos (z : ℝ) : ℝ := max (nearGaussK8z7 k 6 z) 0 / √(1 - z ^ 8)
    have hf_eq_fPos : ∀ z ∈ Set.Icc (0 : ℝ) (1 - ε), f z = fPos z := fun z hz ↦ by
      rcases hz.1.eq_or_lt with rfl | hz0
      · dsimp only [f, fPos]; unfold nearGaussK8z7
        rcases hk with rfl | rfl | rfl <;> norm_num
      · have hK := nearGaussK8z7_pos hk (Or.inl rfl) hz0 (by linarith [hz.2])
        dsimp only [f, fPos]; rw [max_eq_left hK.le]
    have hf_nn : ∀ z ∈ Set.Icc (0 : ℝ) (1 - ε), 0 ≤ f z := fun z hz ↦ by
      rw [hf_eq_fPos z hz]; exact div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    -- Bound `(cGauss / 2) * ∫_ε^{1-ε} f` between `ipLb7 / 10^7` and `ipUb7 / 10^7`:
    have hf_lb : ((nearGauss4CLo * spLb * nearGauss4Scale7 / den24I : Int) : ℝ)
          / (nearGauss4Scale7 : ℝ)
        ≤ (cGauss / 2) * ∫ z in ε..(1 - ε), f z := by
      have hcongr1 : ∫ z in (1 / 1024 : ℝ)..(65535 / 65536), fPos z
          = ∫ z in (1 / 1024 : ℝ)..(65535 / 65536), f z := by
        refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le (by norm_num)] at hz
        exact (hf_eq_fPos z ⟨by linarith [hz.1], by linarith [hz.2]⟩).symm
      rw [hcongr1] at hm_spLb
      have hsub : ∫ z in (1 / 1024 : ℝ)..(65535 / 65536), f z ≤ ∫ z in ε..(1 - ε), f z :=
        integral_subinterval_le4 (by linarith) (by norm_num) (by linarith)
          hf_eps (fun z hz ↦ hf_nn z ⟨hε0.le.trans hz.1, hz.2⟩)
      have hm := mul_le_mul cGauss_half_ge4 (hm_spLb.trans hsub)
        (div_nonneg (show (0 : ℝ) ≤ spLb by exact_mod_cast hspLb_nn) hdenTop_pos.le)
        (div_nonneg cGauss_pos.le zero_le_two)
      have hrew : ((nearGauss4CLo : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spLb : ℝ) / denTop)
          = (((nearGauss4CLo * spLb * nearGauss4Scale7 : Int) : ℝ) / (den24I : ℝ))
              / (nearGauss4Scale7 : ℝ) := by
        dsimp only [denTop, den24I]; push_cast; field_simp [hS7_pos.ne']; ring
      have hfl := div_le_div_of_nonneg_right
        (ediv_le_div4 (nearGauss4CLo * spLb * nearGauss4Scale7) hden24_pos) hS7_pos.le
      linarith
    have hf_ub : (cGauss / 2) * (∫ z in ε..(1 - ε), f z)
        ≤ ((intCeilDiv4 (nearGauss4CHi * spUb * nearGauss4Scale7) den24I + c0Tail7 : Int) : ℝ)
            / (nearGauss4Scale7 : ℝ) := by
      have hcongr0 : ∫ z in (0 : ℝ)..(65535 / 65536), fPos z
          = ∫ z in (0 : ℝ)..(65535 / 65536), f z := by
        refine intervalIntegral.integral_congr fun z hz ↦ ?_
        rw [Set.uIcc_of_le (by norm_num)] at hz
        exact (hf_eq_fPos z ⟨hz.1, by linarith [hz.2]⟩).symm
      rw [hcongr0] at hm_spUb
      have h1 := integral_nonneg_le_of_subinterval4 hε0.le hab hf_cont hf_nn
      have hsplit := intervalIntegral.integral_add_adjacent_intervals
        (iInt_Icc4 (by norm_num) (hf_cont.mono fun _ hz ↦ ⟨hz.1, hz.2.trans (by linarith)⟩))
        (iInt_Icc4 (by linarith)
          (hf_cont.mono fun _ hz ↦ ⟨(by norm_num : (0 : ℝ) ≤ 65535 / 65536).trans hz.1, hz.2⟩))
      -- Tail `(cGauss / 2) * ∫_{65535/65536}^{1-ε} f ≤ c0Tail7 / 10^7`:
      have hhab_t : (65535 / 65536 : ℝ) ≤ 1 - ε := by linarith
      have hcont_inv : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 8))
          (Set.Icc (65535 / 65536) (1 - ε)) :=
        ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
          (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
            (by linarith [hz.2]) (by decide)))).ne'
      have hpt_t : ∀ z ∈ Set.Icc (65535 / 65536 : ℝ) (1 - ε),
          f z ≤ ((ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23)) * (1 / √(1 - z ^ 8)) :=
          fun z hz ↦ by
        set u := z * 65536
        have hu_lo : (65535 : ℝ) ≤ u := by dsimp only [u]; linarith [hz.1]
        have hu_hi : u ≤ 65536 := by dsimp only [u]; linarith [hz.2]
        have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
        have h1m := monom_mem_Icc4 (kc.1 : ℝ) 1 (by norm_num) hu_lo hu_hi
        have h2m := monom_mem_Icc4 ((kc.2.1 : ℝ) * 65536 ^ (8 + k)) (15 - k)
          (by norm_num) hu_lo hu_hi
        have hm1 : (kc.1 : ℝ) * 65536 ^ 22 * u ^ 1 ≤ (t1T : ℝ) := by
          dsimp only [t1T]; simp only [beq_self_eq_true, ↓reduceIte, Int.cast_mul, imax4_cast]
          push_cast
          have h1m' : (kc.1 : ℝ) * u ≤ max ((kc.1 : ℝ) * 65535) ((kc.1 : ℝ) * 65536) := by
            simpa using h1m.2
          have := mul_le_mul_of_nonneg_right h1m' (by norm_num : (0 : ℝ) ≤ 65536 ^ 22)
          linarith
        have hm2 : (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k)
            ≤ (imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
                (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k)) : ℝ) := by
          rw [imax4_cast]; push_cast; simpa [mul_assoc, mul_comm, mul_left_comm] using h2m.2
        have h3_hi : (kc.2.2 : ℝ) * u ^ 23 ≤ (kc.2.2 : ℝ) * 65536 ^ 23 :=
          mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hu_hi 23) hk3R.le
        have hK_le : nearGaussK8z7 k 6 z
            ≤ (ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := by
          rw [le_div_iff₀ (by rw [hKL_val]; norm_num), mul_comm]
          have hfK_u : ((nearGauss4KLcm : ℝ) * 65536 ^ 23) * nearGaussK8z7 k 6 z
              = 8 * ((kc.1 : ℝ) * 65536 ^ 22 * u ^ 1 + (kc.2.1 : ℝ) * 65536 ^ (8 + k) * u ^ (15 - k)
                + (kc.2.2 : ℝ) * u ^ 23) := by
            dsimp only [u, kc]; rw [hKL_val]; unfold nearGaussK8z7
            rcases hk with rfl | rfl | rfl <;> (norm_num; ring)
          rw [hfK_u]; dsimp only [ktHi]; push_cast; linarith
        dsimp only [f]; rw [div_eq_mul_one_div]
        exact mul_le_mul_of_nonneg_right hK_le (by positivity)
      have hkt_nn : 0 ≤ (ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23) := by
        have h1' := (hf_nn (65535 / 65536) ⟨by norm_num, hhab_t⟩).trans
          (hpt_t (65535 / 65536) ⟨le_rfl, hhab_t⟩)
        have hsq_p : 0 < 1 / √(1 - (65535 / 65536 : ℝ) ^ 8) :=
          one_div_pos.2 (Real.sqrt_pos.2 (by norm_num))
        by_contra hlt; push Not at hlt
        linarith [mul_neg_of_neg_of_pos hlt hsq_p]
      have hmt := intervalIntegral.integral_mono_on hhab_t
        (iInt_Icc4 hhab_t (hf_cont.mono fun _ h ↦ ⟨by linarith [h.1], h.2⟩))
        (iInt_Icc4 hhab_t (continuousOn_const.mul hcont_inv)) hpt_t
      dsimp only [Pi.mul_apply] at hmt; rw [intervalIntegral.integral_const_mul] at hmt
      have htail_sq := tail_integral_inv_sqrt_z8_le hε0 hε65536
      have hnn_t : 0 ≤ ∫ z in (65535 / 65536 : ℝ)..(1 - ε), f z := by
        rw [intervalIntegral.integral_of_le hhab_t]
        exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hf_nn z ⟨by linarith [hz.1], hz.2⟩
      have ht_c := mul_le_mul cGauss_half_le4
        (hmt.trans (mul_le_mul_of_nonneg_left htail_sq hkt_nn)) hnn_t
        (by unfold nearGauss4CHi nearGauss4Scale8; positivity)
      have ht_bound : (cGauss / 2) * (∫ z in (65535 / 65536 : ℝ)..(1 - ε), f z)
          ≤ (c0Tail7 : ℝ) / (nearGauss4Scale7 : ℝ) := by
        refine ht_c.trans ?_; dsimp only [c0Tail7]
        have hrew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ)))
              * (((ktHi : ℝ) / ((nearGauss4KLcm : ℝ) * (65536 : ℝ) ^ 23))
                * ((nearGauss4TailFacUb : ℝ) / (nearGauss4Scale6 : ℝ)))
            = (((nearGauss4CHi * ktHi * nearGauss4TailFacUb * nearGauss4Scale7 : Int) : ℝ)
                / ((2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23
                  * nearGauss4Scale6 : Int) : ℝ))
                / (nearGauss4Scale7 : ℝ) := by
          push_cast; field_simp [hS7_pos.ne']; ring
        rw [hrew]
        exact div_le_div_of_nonneg_right
          (div_le_intCeilDiv4 _
            (by unfold nearGauss4Scale8 nearGauss4KLcm nearGauss4Scale6; decide)) hS7_pos.le
      have hm_c := mul_le_mul_of_nonneg_right cGauss_half_le4
        (div_nonneg (show (0 : ℝ) ≤ spUb by exact_mod_cast hspUb_nn) hdenTop_pos.le)
      have hm_rew : ((nearGauss4CHi : ℝ) / (2 * (nearGauss4Scale8 : ℝ))) * ((spUb : ℝ) / denTop)
          = (((nearGauss4CHi * spUb * nearGauss4Scale7 : Int) : ℝ) / (den24I : ℝ))
              / (nearGauss4Scale7 : ℝ) := by
        dsimp only [denTop, den24I]; push_cast; field_simp [hS7_pos.ne']; ring
      have hm_ceil := div_le_div_of_nonneg_right
        (div_le_intCeilDiv4 (nearGauss4CHi * spUb * nearGauss4Scale7) hden24_pos) hS7_pos.le
      have htot := mul_le_mul_of_nonneg_left
        (h1.trans (hsplit.symm.trans_le (add_le_add hm_spUb le_rfl)))
        (div_nonneg cGauss_pos.le zero_le_two)
      rw [mul_add] at htot
      push_cast; rw [add_div]
      linarith
    obtain ⟨hg_lo, hg_hi⟩ := gInf_bounds4 hk hl4
    set core := (8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ)))
      - (cGauss / 2) * ∫ z in ε..(1 - ε),
          (nearGaussK8z7 k 6 z / √(1 - z ^ 8)) * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
    have hcore_diff : |kernelJ4 k 6 ε x - core| ≤ 100000 * √ε * (1 + x ^ 2) :=
      kernelJ4_decomp_low hk hl4 hε0 hε4 x
    have hcore_eq : core = ((8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ)))
        - (cGauss / 2) * ∫ z in ε..(1 - ε), f z) + J := by
      dsimp only [core, J]
      have hfExp_c : ContinuousOn
          (fun z : ℝ ↦ f z * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))
          (Set.Icc ε (1 - ε)) :=
        hf_eps.mul
          (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
            mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
              (by linarith [hz.2]) (by decide))).ne'))
      have hw_c : ContinuousOn (fun z : ℝ ↦
          f z * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8))))) (Set.Icc ε (1 - ε)) :=
        hf_eps.mul
          (continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
            fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (hε0.le.trans hz.1)
              (by linarith [hz.2]) (by decide))).ne')))
      have hadd := intervalIntegral.integral_add (iInt_Icc4 hab hfExp_c) (iInt_Icc4 hab hw_c)
      have hcongr : ∀ z ∈ Set.uIcc ε (1 - ε),
          f z * Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))
            + f z * (1 - Real.exp (-(z ^ 8 * x ^ 2) / (2 * (1 - z ^ 8)))) = f z :=
        fun _ _ ↦ by ring
      rw [intervalIntegral.integral_congr hcongr] at hadd
      dsimp only [f] at hadd ⊢
      rw [hadd]; ring
    set core0Lo : Int := (8 * nearGauss4CLo) / (2 * (16 - (k : Int)) * 10)
      - (intCeilDiv4 (nearGauss4CHi * spUb * nearGauss4Scale7) den24I + c0Tail7)
    set core0Hi : Int := intCeilDiv4 (8 * nearGauss4CHi) (2 * (16 - (k : Int)) * 10)
      - (nearGauss4CLo * spLb * nearGauss4Scale7) / den24I
    have hc0_lo : (core0Lo : ℝ) / (nearGauss4Scale7 : ℝ)
        ≤ (8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ)))
          - (cGauss / 2) * ∫ z in ε..(1 - ε), f z := by
      dsimp only [core0Lo]; rw [Int.cast_sub, sub_div]
      have hg_lo' : (((8 * nearGauss4CLo) / (2 * (16 - (k : Int)) * 10) : Int) : ℝ)
            / (nearGauss4Scale7 : ℝ)
          ≤ (8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ))) := by simpa using hg_lo
      linarith
    have hc0_hi : (8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ)))
          - (cGauss / 2) * (∫ z in ε..(1 - ε), f z)
        ≤ (core0Hi : ℝ) / (nearGauss4Scale7 : ℝ) := by
      dsimp only [core0Hi]; rw [Int.cast_sub, sub_div]
      have hg_hi' : (8 * cGauss) / ((8 - ((6 : ℕ) : ℝ)) * (16 - (k : ℝ)))
          ≤ (intCeilDiv4 (8 * nearGauss4CHi) (2 * (16 - (k : Int)) * 10) : ℝ)
              / (nearGauss4Scale7 : ℝ) := by simpa using hg_hi
      linarith
    have hc_eq : cCenter4 k 6 ε = (cAux : ℝ) / (nearGauss4Scale7 : ℝ) := by
      unfold cCenter4; simp [cAux]
    have hA1' : 4 * (core0Hi + C0Int - cAux) + 7 * env.2.1 ≤ 4 * env.1 := hA1
    have hA2' : 4 * (cAux - core0Lo) - 7 * env.2.1 ≤ 4 * env.1 := hA2
    have hA1R : 4 * ((core0Hi : ℝ) + (C0Int : ℝ) - (cAux : ℝ)) + 7 * (env.2.1 : ℝ)
        ≤ 4 * (env.1 : ℝ) := by
      generalize core0Hi = x1 at hA1' ⊢
      generalize C0Int = x2 at hA1' ⊢
      generalize cAux = x3 at hA1' ⊢
      exact_mod_cast hA1'
    have hA2R : 4 * ((cAux : ℝ) - (core0Lo : ℝ)) - 7 * (env.2.1 : ℝ)
        ≤ 4 * (env.1 : ℝ) := by
      generalize cAux = x1 at hA2' ⊢
      generalize core0Lo = x2 at hA2' ⊢
      exact_mod_cast hA2'
    have hcore_env : |core - cCenter4 k 6 ε|
        ≤ ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
            / (nearGauss4Scale7 : ℝ) := by
      rw [hc_eq, hcore_eq, abs_le]
      have hd1 := mul_le_mul_of_nonneg_left hmax1 hDklR_nn
      have hd2 := mul_le_mul_of_nonneg_left hmax2 hDklR_nn
      constructor
      · have hnum : -((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
            ≤ (core0Lo : ℝ) - (cAux : ℝ) := by linarith
        have := div_le_div_of_nonneg_right hnum hS7_pos.le
        rw [neg_div, sub_div] at this
        linarith
      · have hnum : (core0Hi : ℝ) + ((C0Int : ℝ) + (env.2.1 : ℝ) * x ^ 2) - (cAux : ℝ)
            ≤ (env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4) := by linarith
        have := div_le_div_of_nonneg_right hnum hS7_pos.le
        rw [sub_div, add_div] at this
        linarith
    have htri := abs_sub_le (kernelJ4 k 6 ε x) core (cCenter4 k 6 ε)
    linarith
  · -- Case `l ∈ {8, 10, 12}`:
    have hl_ne6 : l ≠ 6 := by rcases hl_gt with rfl | rfl | rfl <;> decide
    have hl_beq6 : (l == 6) = false := beq_false_of_ne hl_ne6
    simp only [hl_ne6, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hbranch
    obtain ⟨⟨_, hcAux_eq⟩, h2A⟩ := hbranch
    have hC0_fold : c0Mesh7 + intCeilDiv4
        (nearGauss4CHi * (8 * (intCeilDiv4 (kc.1 * 65536 ^ (16 + l)) (65535 ^ (l - 7))
          + imax4 (kc.2.1 * 65535 ^ (15 - k) * 65536 ^ (8 + k))
              (kc.2.1 * 65536 ^ (15 - k) * 65536 ^ (8 + k))
          + kc.2.2 * 65536 ^ 23)) * nearGauss4TailFacUb * nearGauss4Scale7)
        (2 * nearGauss4Scale8 * nearGauss4KLcm * 65536 ^ 23 * nearGauss4Scale6) = C0Int := by
      dsimp only [C0Int, c0Tail7, ktHi, t1T]; rw [hl_beq6]; rfl
    rw [hC0_fold] at h2A hcAux_eq
    have h2AR : (C0Int : ℝ) ≤ 2 * (env.1 : ℝ) := by
      have hc := Int.cast_le (R := ℝ).2 h2A; push_cast at hc; exact hc
    have hcAuxR : (cAux : ℝ) = 2 * (C0Int : ℝ) + 7 * (env.2.1 : ℝ) := by
      have hc := congrArg (Int.cast (R := ℝ)) hcAux_eq; push_cast at hc; exact hc
    have hc_eq : cCenter4 k l ε
        = kernelJ4 k l ε 0 + (cAux : ℝ) / (4 * (nearGauss4Scale7 : ℝ)) := by
      unfold cCenter4; rcases hl_gt with rfl | rfl | rfl <;> simp [cAux]
    set core := kernelJ4 k l ε 0 + J
    have hcore_diff := kernelJ4_decomp_high hk hl_gt hε0 hε4 x
    have hcore_env : |core - cCenter4 k l ε|
        ≤ ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
            / (nearGauss4Scale7 : ℝ) := by
      have hsub : core - cCenter4 k l ε = J - (cAux : ℝ) / (4 * (nearGauss4Scale7 : ℝ)) := by
        dsimp only [core]; rw [hc_eq]; ring
      rw [hsub, hcAuxR, abs_le]
      have hd1 := mul_le_mul_of_nonneg_left hmax1 hDklR_nn
      have hd2 := mul_le_mul_of_nonneg_left hmax2 hDklR_nn
      constructor
      · have hnum : -(4 * ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4)))
            ≤ -(2 * (C0Int : ℝ) + 7 * (env.2.1 : ℝ)) := by linarith
        have hdiv := div_le_div_of_nonneg_right hnum
          (by positivity : 0 ≤ 4 * (nearGauss4Scale7 : ℝ))
        have hlhs : -(4 * ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4)))
              / (4 * (nearGauss4Scale7 : ℝ))
            = -(((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
                / (nearGauss4Scale7 : ℝ)) := by field_simp [hS7_pos.ne']
        rw [hlhs, neg_div] at hdiv
        linarith
      · have hnum : 4 * ((C0Int : ℝ) + (env.2.1 : ℝ) * x ^ 2)
              - (2 * (C0Int : ℝ) + 7 * (env.2.1 : ℝ))
            ≤ 4 * ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4)) := by linarith
        have hdiv := div_le_div_of_nonneg_right hnum
          (by positivity : 0 ≤ 4 * (nearGauss4Scale7 : ℝ))
        have hlhs : (4 * ((C0Int : ℝ) + (env.2.1 : ℝ) * x ^ 2)
              - (2 * (C0Int : ℝ) + 7 * (env.2.1 : ℝ))) / (4 * (nearGauss4Scale7 : ℝ))
            = ((C0Int : ℝ) + (env.2.1 : ℝ) * x ^ 2) / (nearGauss4Scale7 : ℝ)
              - (2 * (C0Int : ℝ) + 7 * (env.2.1 : ℝ)) / (4 * (nearGauss4Scale7 : ℝ)) := by
          field_simp [hS7_pos.ne']
        have hrhs : 4 * ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
              / (4 * (nearGauss4Scale7 : ℝ))
            = ((env.1 : ℝ) + (env.2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
                / (nearGauss4Scale7 : ℝ) := by field_simp [hS7_pos.ne']
        rw [hlhs, hrhs] at hdiv
        linarith
    have htri := abs_sub_le (kernelJ4 k l ε x) core (cCenter4 k l ε)
    linarith

/-- **Main 3-tier dyadic certified envelope** for `kernelJ4 k l ε x` across all 21 modes
`(k, ℓ) ∈ {2, 4, 6} × {0, 2, 4, 6, 8, 10, 12}` and all `0 < ε ≤ 1 / 262144`. -/
theorem kernelJ4_envelope {k l : ℕ} (hk : k = 2 ∨ k = 4 ∨ k = 6)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 ∨ l = 10 ∨ l = 12)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ4 k l ε x - cCenter4 k l ε|
      ≤ (((nearGauss4Env k l).1 : ℝ)
            + ((nearGauss4Env k l).2.1 : ℝ) * max (7 / 4) (x ^ 2 - 7 / 4))
          / (nearGauss4Scale7 : ℝ)
        + 100000 * √ε * (1 + x ^ 2) := by
  rcases hl with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · exact checkEnv4Low_sound hk (Or.inl rfl)
      (checkEnv4Low_of_mem hk (Or.inl rfl)) hε0 hε_hi x
  · exact checkEnv4Low_sound hk (Or.inr (Or.inl rfl))
      (checkEnv4Low_of_mem hk (Or.inr (Or.inl rfl))) hε0 hε_hi x
  · exact checkEnv4Low_sound hk (Or.inr (Or.inr rfl))
      (checkEnv4Low_of_mem hk (Or.inr (Or.inr rfl))) hε0 hε_hi x
  · exact checkEnv4High_sound hk (Or.inl rfl)
      (checkEnv4High_of_mem hk (Or.inl rfl)) hε0 hε_hi x
  · exact checkEnv4High_sound hk (Or.inr (Or.inl rfl))
      (checkEnv4High_of_mem hk (Or.inr (Or.inl rfl))) hε0 hε_hi x
  · exact checkEnv4High_sound hk (Or.inr (Or.inr (Or.inl rfl)))
      (checkEnv4High_of_mem hk (Or.inr (Or.inr (Or.inl rfl)))) hε0 hε_hi x
  · exact checkEnv4High_sound hk (Or.inr (Or.inr (Or.inr rfl)))
      (checkEnv4High_of_mem hk (Or.inr (Or.inr (Or.inr rfl)))) hε0 hε_hi x

end

end Grothe.Chaos.Fourth
