import Grothe.Chaos.Third.NearGaussCheck
import Grothe.Chaos.Third.SOSSound
import Mathlib.Analysis.Real.Pi.Bounds

/-!
# One-dimensional Gaussian-mixture calculus and 256-cell quadrature for near-Gaussian `V₃`

This module develops all pure `1`D real-analytic identities and certified rational quadrature
bounds underlying the near-Gaussian Stein resolvent on `V₃(ℝᵈ)` (with zero `MvPolynomial`
overhead):

1. **Certified scalar bounds** (`cGauss_gt`, `cGauss_lt`, `one_sub_exp_neg_le_sqrt`,
   `nearGaussK_pos_468`, `inv_sqrt_one_sub_z6_le`, `tail_integral_inv_sqrt_le`): soundness of
   `checkExpSqrtBound`, `checkKPos468`, and `checkNearGaussScalars`.
2. **Normal Stein potential for `|x| - √(2/π)`** (`hasDerivAt_steinPhi`, `tendsto_steinPhi'Eps`):
   defines `steinPhi` without improper integrals via `∫ t in 0..x, (|t| - c) exp(-t²/2)` and proves
   that the compact-`z` Gaussian scale mixture `steinPhi'Eps ε x` converges pointwise to
   `steinPhi' x` with uniform bound `|steinPhi'Eps ε x| ≤ c`.
3. **Mehler rank-`≥ 6` / rank-`≥ 4` PDE & multiplier ODEs** (`mehler_pde_psi`, `mehler_pde_chi`,
   `hasDerivAt_multM`, `hasDerivAt_multQ`): exact `1`D Ornstein–Uhlenbeck differential identities
   in `z ∈ (0, 1)` (`θ = z⁶`) plus elementary polynomial boundary bounds at `z = ε` and `z = 1 - ε`.
4. **Lagrange-adjoint singularity cancellation & 256-cell envelopes** (`kernelJ_envelope`):
   unifies both `r`-integrations by parts into a single verified `HasDerivAt` identity on
   `[ε, 1 - ε]` and connects `checkNearGaussEnvelopes` to the centered linear envelope
   `|kernelJ k l ε x - cCenter k l ε| ≤ (A + B |x|) / 10⁶ + bdryErr k l ε * (1 + x²)`.
-/

open Finset Filter Real Set
open MeasureTheory hiding integrable_eval
open scoped Topology

namespace Grothe.Chaos.Third

open Grothe.LowerAnalytic


noncomputable section

/-! ### Section 1: Scalar constants, `1 - exp(-u) ≤ (16/25) √u`, and `checkNearGaussScalars` -/

private lemma le_of_sq_le_sq_of_nonneg {a b : ℝ} (hb : 0 ≤ b) (h : a ^ 2 ≤ b ^ 2) : a ≤ b := by
  nlinarith [sq_nonneg (b + a)]

private lemma sqrt_pows {a : ℝ} (ha : 0 ≤ a) :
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

private lemma hda_id (x : ℝ) : HasDerivAt (fun u : ℝ ↦ u) 1 x := hasDerivAt_id' x
private lemma hda_const (c x : ℝ) : HasDerivAt (fun _ : ℝ ↦ c) 0 x := hasDerivAt_const x c
private lemma hda_pow (n : ℕ) (x : ℝ) :
    HasDerivAt (fun u : ℝ ↦ u ^ n) ((n : ℝ) * x ^ (n - 1)) x := hasDerivAt_pow n x
private lemma hda_neg {f : ℝ → ℝ} {f' x : ℝ} (h : HasDerivAt f f' x) :
    HasDerivAt (fun u ↦ -f u) (-f') x := h.neg
private lemma hda_add {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u + g u) (f' + g') x := hf.add hg
private lemma hda_sub {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u - g u) (f' - g') x := hf.sub hg
private lemma hda_mul {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) :
    HasDerivAt (fun u ↦ f u * g u) (f' * g x + f x * g') x := hf.mul hg
private lemma hda_div {f g : ℝ → ℝ} {f' g' x : ℝ}
    (hf : HasDerivAt f f' x) (hg : HasDerivAt g g' x) (hg0 : g x ≠ 0) :
    HasDerivAt (fun u ↦ f u / g u) ((f' * g x - f x * g') / g x ^ 2) x := hf.div hg hg0
private lemma hda_comp_pow6 {g : ℝ → ℝ} {g' z : ℝ} (hg : HasDerivAt g g' (z ^ 6)) :
    HasDerivAt (fun u ↦ g (u ^ 6)) (6 * z ^ 5 * g') z := by
  have h1 : HasDerivAt (fun u : ℝ ↦ u ^ 6) (6 * z ^ 5) z :=
    (hasDerivAt_pow 6 z).congr_deriv (by push_cast; ring)
  exact (HasDerivAt.comp (h := fun u : ℝ ↦ u ^ 6) (h₂ := g) z hg h1).congr_deriv (by ring)

/-- Gaussian absolute-moment constant `c = √(2 / π) = E|N(0, 1)|`. -/
def cGauss : ℝ := √(2 / Real.pi)

lemma cGauss_pos : 0 < cGauss := by unfold cGauss; positivity

lemma cGauss_gt : (nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ) < cGauss := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_lt := Real.pi_lt_d20
  have hsq : ((nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ)) ^ 2 < 2 / Real.pi := by
    rw [lt_div_iff₀ hpi_pos]
    unfold nearGaussCLo nearGaussScale8
    nlinarith
  have hnn : (0 : ℝ) ≤ (nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ) := by
    unfold nearGaussCLo nearGaussScale8; norm_num
  rw [cGauss, ← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (sq_nonneg _) hsq

lemma cGauss_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := by
  have hpi_pos : 0 < Real.pi := Real.pi_pos
  have hpi_gt := Real.pi_gt_d20
  have hsq : 2 / Real.pi < ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ)) ^ 2 := by
    rw [div_lt_iff₀ hpi_pos]
    unfold nearGaussCHi nearGaussScale8
    nlinarith
  have hnn : (0 : ℝ) ≤ (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := by
    unfold nearGaussCHi nearGaussScale8; norm_num
  rw [cGauss, ← Real.sqrt_sq hnn]
  exact Real.sqrt_lt_sqrt (by positivity) hsq

private lemma nearGauss_parts :
    checkExpSqrtBound = true ∧
    checkKPos468 = true ∧
    checkNearGaussScalars = true ∧
    checkNearGaussEnvelopes = true ∧
    checkNearGaussContrTable = true ∧
    checkNearGaussPolyAndThresholds = true := by
  have h := checkChaos3NearGauss_ok
  unfold checkChaos3NearGauss at h
  simp only [Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1.1, h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩

lemma checkExpSqrtBound_ok : checkExpSqrtBound = true := nearGauss_parts.1
lemma checkKPos468_ok : checkKPos468 = true := nearGauss_parts.2.1
lemma checkNearGaussScalars_ok : checkNearGaussScalars = true := nearGauss_parts.2.2.1
lemma checkNearGaussEnvelopes_ok : checkNearGaussEnvelopes = true := nearGauss_parts.2.2.2.1
lemma checkNearGaussContrTable_ok : checkNearGaussContrTable = true := nearGauss_parts.2.2.2.2.1
lemma checkNearGaussPolyAndThresholds_ok : checkNearGaussPolyAndThresholds = true :=
  nearGauss_parts.2.2.2.2.2

/-- Elementary alternating Taylor lower bound `1 - s + s²/2 - … - s⁷/5040 ≤ exp(-s)` on `s ≥ 0`. -/
private lemma exp_neg_ge_taylor7 {s : ℝ} (hs : 0 ≤ s) :
    1 - s + s ^ 2 / 2 - s ^ 3 / 6 + s ^ 4 / 24 - s ^ 5 / 120 + s ^ 6 / 720 - s ^ 7 / 5040
      ≤ Real.exp (-s) := by
  let S7 (u : ℝ) : ℝ :=
    1 - u + u ^ 2 / 2 - u ^ 3 / 6 + u ^ 4 / 24 - u ^ 5 / 120 + u ^ 6 / 720 - u ^ 7 / 5040
  have hd : ∀ u : ℝ, HasDerivAt (fun v ↦ Real.exp v * S7 v)
      (Real.exp u * (-u ^ 7 / 5040)) u := fun u ↦ by
    have hS : HasDerivAt S7
        (-1 + u - u ^ 2 / 2 + u ^ 3 / 6 - u ^ 4 / 24 + u ^ 5 / 120 - u ^ 6 / 720) u := by
      dsimp only [S7]
      exact (hda_sub (hda_add (hda_sub (hda_add (hda_sub (hda_add (hda_sub
        (hda_const 1 u) (hda_id u)) ((hda_pow 2 u).div_const 2))
        ((hda_pow 3 u).div_const 6)) ((hda_pow 4 u).div_const 24))
        ((hda_pow 5 u).div_const 120)) ((hda_pow 6 u).div_const 720))
        ((hda_pow 7 u).div_const 5040)).congr_deriv (by push_cast; ring)
    exact ((Real.hasDerivAt_exp u).mul hS).congr_deriv (by dsimp only [S7]; ring)
  have hcont : Continuous (fun u : ℝ ↦ Real.exp u * (-u ^ 7 / 5040)) := by fun_prop
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := s)
    (f := fun v : ℝ ↦ Real.exp v * S7 v)
    (fun u _ ↦ hd u) (hcont.intervalIntegrable 0 s)
  have hnonpos : ∫ u in (0 : ℝ)..s, Real.exp u * (-u ^ 7 / 5040) ≤ 0 := by
    rw [intervalIntegral.integral_of_le hs]
    refine setIntegral_nonpos measurableSet_Ioc fun u hu ↦ ?_
    have hu0 : 0 ≤ u := hu.1.le
    exact mul_nonpos_of_nonneg_of_nonpos (Real.exp_pos u).le
      (by nlinarith [pow_nonneg hu0 7])
  have hg0 : Real.exp 0 * S7 0 = 1 := by simp [S7]
  rw [hg0] at hftc
  have hle1 : Real.exp s * S7 s ≤ 1 := by linarith only [hftc, hnonpos]
  have hexp_inv : Real.exp (-s) * Real.exp s = 1 := by rw [← Real.exp_add]; simp
  have hmul := mul_le_mul_of_nonneg_left hle1 (Real.exp_pos (-s)).le
  calc S7 s = (Real.exp (-s) * Real.exp s) * S7 s := by rw [hexp_inv, one_mul]
    _ = Real.exp (-s) * (Real.exp s * S7 s) := by ring
    _ ≤ Real.exp (-s) * 1 := hmul
    _ = Real.exp (-s) := mul_one _

/-- Certified sub-Gaussian square-root inequality `1 - exp(-u) ≤ (16 / 25) √u` for all `u ≥ 0`. -/
theorem one_sub_exp_neg_le_sqrt {u : ℝ} (hu : 0 ≤ u) :
    1 - Real.exp (-u) ≤ (16 / 25 : ℝ) * √u := by
  set t := √u
  have ht0 : 0 ≤ t := Real.sqrt_nonneg u
  have ht2 : t ^ 2 = u := Real.sq_sqrt hu
  rw [← ht2]
  by_cases hhi : t ≤ 25 / 16
  · have hp := segRatStrictOK_sound checkExpSqrtBound_ok (x := t)
      (by norm_num; exact ht0) (by norm_num; exact hhi)
    have hp_val : evalInt
        [80640, -126000, 0, 63000, 0, -21000, 0, 5250, 0, -1050, 0, 175, 0, -25] t
        = 126000 * ((16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6 + t ^ 7 / 24
            - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040) := by
      simp [evalInt]; ring
    rw [hp_val] at hp
    have hpos_p : 0 < (16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6 + t ^ 7 / 24
        - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040 := by linarith only [hp]
    have hmul_t := mul_nonneg ht0 hpos_p.le
    have htay := exp_neg_ge_taylor7 (sq_nonneg t)
    have hid : t * ((16 / 25 : ℝ) - t + t ^ 3 / 2 - t ^ 5 / 6 + t ^ 7 / 24
          - t ^ 9 / 120 + t ^ 11 / 720 - t ^ 13 / 5040)
        = (16 / 25 : ℝ) * t - (1 - (1 - t ^ 2 + (t ^ 2) ^ 2 / 2 - (t ^ 2) ^ 3 / 6
            + (t ^ 2) ^ 4 / 24 - (t ^ 2) ^ 5 / 120 + (t ^ 2) ^ 6 / 720
            - (t ^ 2) ^ 7 / 5040)) := by ring
    linarith only [hmul_t, htay, hid]
  · have h1 : 1 - Real.exp (-t ^ 2) ≤ 1 := by linarith [Real.exp_pos (-t ^ 2)]
    have h2 : (1 : ℝ) ≤ (16 / 25 : ℝ) * t := by linarith
    exact h1.trans h2

lemma evalInt_pMonom : ∀ (deg : ℕ) (c : Int) (x : ℝ),
    evalInt (pMonom deg c) x = (c : ℝ) * x ^ deg
  | 0, c, _ => by simp [pMonom, evalInt]
  | deg + 1, c, x => by
    simp only [pMonom, List.replicate_succ, List.cons_append, evalInt_cons, Int.cast_zero,
      zero_add]
    rw [show List.replicate deg 0 ++ [c] = pMonom deg c from rfl, evalInt_pMonom deg c x]
    ring

/-- Kernel `6 z⁵ K_{k/3, ℓ/3}(z⁶)` for `z > 0`. -/
def nearGaussK6z5 (k l : ℕ) (z : ℝ) : ℝ :=
  let (k1, k2, k3) := nearGaussKCoeffs k l
  if l ≤ 5 then
    (6 / 13440 : ℝ) * ((k1 : ℝ) * z ^ (5 - l) + (k2 : ℝ) * z ^ (11 - k) + (k3 : ℝ) * z ^ 17)
  else
    (6 / 13440 : ℝ) * ((k1 : ℝ) / z ^ (l - 5) + (k2 : ℝ) * z ^ (11 - k) + (k3 : ℝ) * z ^ 17)

/-- Strict positivity of `nearGaussK6z5 k l z` on `z ∈ (0, 1]` for `k ∈ {2, 4}`, `l ∈ {4, 6, 8}`. -/
lemma nearGaussK6z5_pos {k l : ℕ} (hk : k = 2 ∨ k = 4) (hl : l = 4 ∨ l = 6 ∨ l = 8)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z ≤ 1) :
    0 < nearGaussK6z5 k l z := by
  have h468 := checkKPos468_ok
  unfold checkKPos468 at h468
  simp only [List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true] at h468
  have hone : checkKPosOne k l = true := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
    · exact h468.1.1
    · exact h468.1.2.1
    · exact h468.1.2.2
    · exact h468.2.1
    · exact h468.2.2.1
    · exact h468.2.2.2
  unfold checkKPosOne at hone
  set kc := nearGaussKCoeffs k l
  have hp := unitSegStrictOK_sound hone hz0.le hz1
  rw [evalInt_add, evalInt_add, evalInt_cons, evalInt_nil, evalInt_pMonom, evalInt_pMonom] at hp
  simp only [mul_zero, add_zero] at hp
  have hzpow : 0 < z ^ l := pow_pos hz0 l
  have hid : z ^ l * nearGaussK6z5 k l z
      = (6 / 13440 : ℝ) * z ^ 5
        * ((kc.1 : ℝ) + ((kc.2.1 : ℝ) * z ^ (l + 6 - k) + (kc.2.2 : ℝ) * z ^ (l + 12))) := by
    unfold nearGaussK6z5
    dsimp only [kc]
    rcases hl with rfl | rfl | rfl <;> rcases hk with rfl | rfl <;>
      (dsimp only [nearGaussKCoeffs]; norm_num; field_simp [hz0.ne']; ring)
  have hprod_pos : 0 < z ^ l * nearGaussK6z5 k l z := by
    rw [hid]
    exact mul_pos (by positivity) hp
  nlinarith only [hzpow, hprod_pos]

/-- Mesh knot `z_i = 1023 i / 262144` (`i = 0, …, 256`). -/
def zKnot (i : ℕ) : ℝ := (1023 * (i : ℝ)) / 262144

lemma zKnot_zero : zKnot 0 = 0 := by simp [zKnot]
lemma zKnot_end : zKnot 256 = 1023 / 1024 := by unfold zKnot; norm_num
lemma zKnot_sub (i : ℕ) : zKnot (i + 1) - zKnot i = 1023 / 262144 := by
  unfold zKnot; push_cast; ring
lemma zKnot_mono {i j : ℕ} (hij : i ≤ j) : zKnot i ≤ zKnot j := by
  unfold zKnot; have : (i : ℝ) ≤ (j : ℝ) := Nat.cast_le.2 hij; linarith

lemma zKnot_lt_one {i : ℕ} (hi : i ≤ 256) : zKnot i < 1 := by
  calc zKnot i ≤ zKnot 256 := zKnot_mono hi
    _ = 1023 / 1024 := zKnot_end
    _ < 1 := by norm_num

/-- Outward upper bound `1 / √(1 - z⁶) ≤ nearGaussWUb[i] / 10⁶` for `0 ≤ z ≤ zKnot i`. -/
lemma inv_sqrt_one_sub_z6_le {i : ℕ} (hi : i ≤ 256) {z : ℝ} (hz0 : 0 ≤ z) (hzi : z ≤ zKnot i) :
    1 / √(1 - z ^ 6) ≤ (nearGaussWUb.getD i 0 : ℝ) / (nearGaussScale6 : ℝ) := by
  have hsc := checkNearGaussScalars_ok
  unfold checkNearGaussScalars at hsc
  simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, List.mem_range,
    decide_eq_true_eq] at hsc
  have hi_check := hsc.1.1.1.1.1.1.1.2 i (by unfold nearGaussN; omega)
  obtain ⟨hw_pos, hw_sq⟩ := hi_check
  have hz_lt1 : z < 1 := hzi.trans_lt (zKnot_lt_one hi)
  have hz6_le : z ^ 6 ≤ (zKnot i) ^ 6 := pow_le_pow_left₀ hz0 hzi 6
  have hknot_lt1 : (zKnot i) ^ 6 < 1 := by
    have hk0 : 0 ≤ zKnot i := by unfold zKnot; positivity
    exact pow_lt_one₀ hk0 (zKnot_lt_one hi) (by decide)
  have hden_pos : 0 < 1 - (zKnot i) ^ 6 := sub_pos.2 hknot_lt1
  have h1 : 1 / √(1 - z ^ 6) ≤ 1 / √(1 - (zKnot i) ^ 6) :=
    one_div_le_one_div_of_le (Real.sqrt_pos.2 hden_pos)
      (Real.sqrt_le_sqrt (by linarith only [hz6_le]))
  refine h1.trans ?_
  have hwR_pos : (0 : ℝ) < (nearGaussWUb.getD i 0 : ℝ) / (nearGaussScale6 : ℝ) := by
    unfold nearGaussScale6; exact div_pos (by exact_mod_cast hw_pos) (by norm_num)
  have hsq_R : ((262144 : ℝ) ^ 6 * (nearGaussScale6 : ℝ) ^ 2)
      ≤ ((262144 : ℝ) ^ 6 - (1023 * (i : ℝ)) ^ 6) * (nearGaussWUb.getD i 0 : ℝ) ^ 2 := by
    have hcast : (((nearGaussD ^ 6 * nearGaussScale6 ^ 2 : Int) : ℝ))
        ≤ (((nearGaussD ^ 6 - (1023 * (i : Int)) ^ 6)
            * (nearGaussWUb.getD i 0) ^ 2 : Int) : ℝ) := by exact_mod_cast hw_sq
    unfold nearGaussD at hcast
    push_cast at hcast
    norm_num at hcast ⊢
    exact hcast
  have hsq_goal : (1 / √(1 - (zKnot i) ^ 6)) ^ 2
      ≤ ((nearGaussWUb.getD i 0 : ℝ) / (nearGaussScale6 : ℝ)) ^ 2 := by
    rw [div_pow, div_pow, one_pow, Real.sq_sqrt hden_pos.le]
    have hsc6 : (0 : ℝ) < (nearGaussScale6 : ℝ) ^ 2 := by unfold nearGaussScale6; norm_num
    rw [div_le_div_iff₀ hden_pos hsc6]
    have hzk : 1 - (zKnot i) ^ 6
        = ((262144 : ℝ) ^ 6 - (1023 * (i : ℝ)) ^ 6) / (262144 : ℝ) ^ 6 := by
      unfold zKnot; rw [div_pow]; field_simp
    rw [hzk]
    have hD6 : (0 : ℝ) < (262144 : ℝ) ^ 6 := by norm_num
    have hmul := div_le_div_of_nonneg_right hsq_R hD6.le
    have hl : ((262144 : ℝ) ^ 6 * (nearGaussScale6 : ℝ) ^ 2) / (262144 : ℝ) ^ 6
        = 1 * (nearGaussScale6 : ℝ) ^ 2 := by field_simp
    have hr : (((262144 : ℝ) ^ 6 - (1023 * (i : ℝ)) ^ 6) * (nearGaussWUb.getD i 0 : ℝ) ^ 2)
          / (262144 : ℝ) ^ 6
        = (nearGaussWUb.getD i 0 : ℝ) ^ 2
          * (((262144 : ℝ) ^ 6 - (1023 * (i : ℝ)) ^ 6) / (262144 : ℝ) ^ 6) := by ring
    linarith only [hmul, hl, hr]
  exact le_of_sq_le_sq_of_nonneg hwR_pos.le hsq_goal

lemma inv_sqrt_two_le_ub : 1 / √2 ≤ (nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ) := by
  have hsc := checkNearGaussScalars_ok
  unfold checkNearGaussScalars at hsc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hsc
  have h := hsc.1.1.1.1.1.1.2
  have hR : (nearGaussScale6 : ℝ) ^ 2 ≤ 2 * (nearGaussInvSqrt2Ub : ℝ) ^ 2 := by exact_mod_cast h
  have hpos : (0 : ℝ) < (nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ) := by
    unfold nearGaussInvSqrt2Ub nearGaussScale6; norm_num
  have hsq : (1 / √2) ^ 2 ≤ ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)) ^ 2 := by
    rw [div_pow, div_pow, one_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    have hsc6 : (0 : ℝ) < (nearGaussScale6 : ℝ) ^ 2 := by unfold nearGaussScale6; norm_num
    rw [div_le_div_iff₀ (by norm_num : (0 : ℝ) < 2) hsc6]
    linarith only [hR]
  exact le_of_sq_le_sq_of_nonneg hpos.le hsq

/-- Tail quadrature bound `∫_{1023/1024}^{1 - ε} 1 / √(1 - z⁶) dz ≤ nearGaussTailFacUb / 10⁶`
for every `0 < ε < 1 / 1024`. -/
lemma tail_integral_inv_sqrt_le {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 1024) :
    ∫ z in (1023 / 1024 : ℝ)..(1 - ε), (1 / √(1 - z ^ 6))
      ≤ (nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ) := by
  have hsc := checkNearGaussScalars_ok
  unfold checkNearGaussScalars at hsc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hsc
  have htail_chk := hsc.1.1.1.1.1.2
  set S6 : ℝ :=
    1024 ^ 5 + 1023 * 1024 ^ 4 + 1023 ^ 2 * 1024 ^ 3 + 1023 ^ 3 * 1024 ^ 2
      + 1023 ^ 4 * 1024 + 1023 ^ 5
  have hS6_pos : 0 < S6 := by dsimp only [S6]; norm_num
  have hab : (1023 / 1024 : ℝ) ≤ 1 - ε := by linarith
  have hpt : ∀ z ∈ Set.Icc (1023 / 1024 : ℝ) (1 - ε),
      1 / √(1 - z ^ 6) ≤ √((1024 : ℝ) ^ 5 / S6) * (1 / √(1 - z)) := fun z hz ↦ by
    have hz_lo : (1023 / 1024 : ℝ) ≤ z := hz.1
    have hz_lt1 : z < 1 := by linarith [hz.2]
    have h1z : 0 < 1 - z := sub_pos.2 hz_lt1
    have hsum_ge : S6 / (1024 : ℝ) ^ 5 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
      have hz0 : 0 ≤ z := by linarith
      have p2 : (1023 / 1024 : ℝ) ^ 2 ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
      have p3 : (1023 / 1024 : ℝ) ^ 3 ≤ z ^ 3 := pow_le_pow_left₀ (by norm_num) hz_lo 3
      have p4 : (1023 / 1024 : ℝ) ^ 4 ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
      have p5 : (1023 / 1024 : ℝ) ^ 5 ≤ z ^ 5 := pow_le_pow_left₀ (by norm_num) hz_lo 5
      have hS6_eq : S6 / (1024 : ℝ) ^ 5 = 1 + (1023 / 1024 : ℝ) + (1023 / 1024 : ℝ) ^ 2
          + (1023 / 1024 : ℝ) ^ 3 + (1023 / 1024 : ℝ) ^ 4 + (1023 / 1024 : ℝ) ^ 5 := by
        dsimp only [S6]; norm_num
      linarith only [hS6_eq, hz_lo, p2, p3, p4, p5]
    have hfac : 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
    have hge : (1 - z) * (S6 / (1024 : ℝ) ^ 5) ≤ 1 - z ^ 6 := by
      rw [hfac]; exact mul_le_mul_of_nonneg_left hsum_ge h1z.le
    have hpos_lhs : 0 < (1 - z) * (S6 / (1024 : ℝ) ^ 5) := by positivity
    have hle_div := one_div_le_one_div_of_le (Real.sqrt_pos.2 hpos_lhs) (Real.sqrt_le_sqrt hge)
    refine hle_div.trans_eq ?_
    rw [Real.sqrt_mul h1z.le, Real.sqrt_div hS6_pos.le, Real.sqrt_div (by positivity)]
    have hsqS6 : √S6 ≠ 0 := (Real.sqrt_pos.2 hS6_pos).ne'
    have hsq1z : √(1 - z) ≠ 0 := (Real.sqrt_pos.2 h1z).ne'
    have hsq1024 : √((1024 : ℝ) ^ 5) ≠ 0 := by positivity
    field_simp [hsqS6, hsq1z, hsq1024]
  have hcont_l : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 6)) (Set.Icc (1023 / 1024) (1 - ε)) := by
    refine ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    have hz1 : z < 1 := by linarith [hz.2]
    have hz0 : 0 ≤ z := by linarith [hz.1]
    exact (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide)))).ne'
  have hcont_r : ContinuousOn (fun z : ℝ ↦ √((1024 : ℝ) ^ 5 / S6) * (1 / √(1 - z)))
      (Set.Icc (1023 / 1024) (1 - ε)) := by
    refine continuousOn_const.mul (ContinuousOn.div continuousOn_const
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_)
    exact (Real.sqrt_pos.2 (sub_pos.2 (by linarith [hz.2]))).ne'
  have hint_le : ∫ z in (1023 / 1024 : ℝ)..(1 - ε), (1 / √(1 - z ^ 6))
      ≤ ∫ z in (1023 / 1024 : ℝ)..(1 - ε), √((1024 : ℝ) ^ 5 / S6) * (1 / √(1 - z)) :=
    intervalIntegral.integral_mono_on hab
      (hcont_l.intervalIntegrable_of_Icc hab) (hcont_r.intervalIntegrable_of_Icc hab) hpt
  have hftc : ∫ z in (1023 / 1024 : ℝ)..(1 - ε), (1 / √(1 - z))
      = (-2 * √(1 - (1 - ε))) - (-2 * √(1 - (1023 / 1024 : ℝ))) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun z : ℝ ↦ -2 * √(1 - z)) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      have h1z : 0 < 1 - z := by linarith [hz.2]
      have hd1 : HasDerivAt (fun u : ℝ ↦ 1 - u) (-1) z :=
        (hda_sub (hda_const 1 z) (hda_id z)).congr_deriv (by ring)
      exact ((hd1.sqrt h1z.ne').const_mul (-2)).congr_deriv (by
        have hsq : √(1 - z) ≠ 0 := (Real.sqrt_pos.2 h1z).ne'
        field_simp [hsq])
    · refine (ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop))
        fun z hz ↦ ?_).intervalIntegrable_of_Icc hab
      exact (Real.sqrt_pos.2 (sub_pos.2 (by linarith [hz.2]))).ne'
  have h1024 : √(1 - (1023 / 1024 : ℝ)) = 1 / 32 := by
    have h1 : (1 : ℝ) - 1023 / 1024 = (1 / 32 : ℝ) ^ 2 := by norm_num
    rw [h1, Real.sqrt_sq (by norm_num)]
  have hint_r : ∫ z in (1023 / 1024 : ℝ)..(1 - ε), √((1024 : ℝ) ^ 5 / S6) * (1 / √(1 - z))
      ≤ √((1024 : ℝ) ^ 5 / S6) * (1 / 16) := by
    rw [intervalIntegral.integral_const_mul, hftc, h1024]
    refine mul_le_mul_of_nonneg_left ?_ (Real.sqrt_nonneg _)
    have hsq_nn : 0 ≤ √(1 - (1 - ε)) := Real.sqrt_nonneg _
    linarith only [hsq_nn]
  refine (hint_le.trans hint_r).trans ?_
  have hpos_ub : (0 : ℝ) < (nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ) := by
    unfold nearGaussTailFacUb nearGaussScale6; norm_num
  have hsq_ub : (√((1024 : ℝ) ^ 5 / S6) * (1 / 16)) ^ 2
      ≤ ((nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt (by positivity), div_pow (nearGaussTailFacUb : ℝ)]
    have hsc6 : (0 : ℝ) < (nearGaussScale6 : ℝ) ^ 2 := by unfold nearGaussScale6; norm_num
    have hden : (0 : ℝ) < S6 * 256 := by positivity
    have hlhs : ((1024 : ℝ) ^ 5 / S6) * (1 / 16 : ℝ) ^ 2 = (1024 : ℝ) ^ 5 / (S6 * 256) := by ring
    rw [hlhs, div_le_div_iff₀ hden hsc6]
    have hcast : ((1024 ^ 5 * nearGaussScale6 ^ 2 : Int) : ℝ)
        ≤ ((nearGaussTailFacUb ^ 2 * 256 * (1024 ^ 5 + 1023 * 1024 ^ 4 + 1023 ^ 2 * 1024 ^ 3
            + 1023 ^ 3 * 1024 ^ 2 + 1023 ^ 4 * 1024 + 1023 ^ 5) : Int) : ℝ) :=
      by exact_mod_cast htail_chk
    push_cast at hcast
    dsimp only [S6]
    linarith only [hcast]
  exact le_of_sq_le_sq_of_nonneg hpos_ub.le hsq_ub

/-! ### Section 2: Normal Stein potential `steinPhi` for `|x| - cGauss` and compact-`z` mixture -/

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

/-- `rᵏ e^{−r²/2}` is Lebesgue integrable. -/
private lemma integrable_pow_mul_exp (k : ℕ) :
    Integrable (fun r : ℝ ↦ r ^ k * Real.exp (-r ^ 2 / 2)) := by
  have h := (integrable_gaussian_iff (fun t ↦ t ^ k)).mp (integrable_pow_gaussian k)
  refine (h.const_mul (Real.sqrt (2 * Real.pi))).congr (Filter.Eventually.of_forall fun x ↦ ?_)
  simp only [ProbabilityTheory.gaussianPDFReal_def, NNReal.coe_one, mul_one, sub_zero]
  have : Real.sqrt (2 * Real.pi) ≠ 0 := by positivity
  field_simp

/-- Half-line Gaussian integral `∫₀^∞ exp(-t²/2) dt = 1 / cGauss`. -/
private lemma integral_exp_half_Ioi :
    ∫ t in Ioi (0 : ℝ), Real.exp (-t ^ 2 / 2) = 1 / cGauss := by
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 0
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

private lemma tendsto_integral_exp_half :
    Tendsto (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
      atTop (nhds (1 / cGauss)) := by
  rw [← integral_exp_half_Ioi]
  have hint : Integrable (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 0
  have hint1 : Integrable (fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) := by
    simpa using integrable_pow_mul_exp 1
  have htail_eq : ∀ R : ℝ, 1 ≤ R →
      ∫ t in Ioi R, t * Real.exp (-t ^ 2 / 2) = Real.exp (-R ^ 2 / 2) := fun R _ ↦ by
    have h := integral_Ioi_of_hasDerivAt_of_tendsto (a := R)
      (f := fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2))
      (f' := fun t : ℝ ↦ t * Real.exp (-t ^ 2 / 2)) (m := 0)
      ((by fun_prop : Continuous fun t : ℝ ↦ -Real.exp (-t ^ 2 / 2)).continuousWithinAt)
      (fun t _ ↦ by
        have hq : HasDerivAt (fun u : ℝ ↦ -u ^ 2 / 2) (-t) t :=
          ((hda_neg (hda_pow 2 t)).div_const 2).congr_deriv (by push_cast; ring)
        exact (hda_neg hq.exp).congr_deriv (by ring))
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

/-- Compact-`z` Gaussian scale mixture approximating `steinPhi' x`. -/
def steinPhi'Eps (ε x : ℝ) : ℝ :=
  -(cGauss / 2) * ∫ z in ε..(1 - ε),
    (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))

lemma steinPhi'Eps_even (ε x : ℝ) : steinPhi'Eps ε (-x) = steinPhi'Eps ε x := by
  unfold steinPhi'Eps; simp

lemma continuous_steinPhi'Eps {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    Continuous (steinPhi'Eps ε) := by
  have hab : ε ≤ 1 - ε := by linarith
  let zc (z : ℝ) : ℝ := max ε (min (1 - ε) z)
  have hzc_pos : ∀ z : ℝ, 0 < 1 - (zc z) ^ 6 := fun z ↦ by
    have hlo : 0 ≤ zc z := le_trans hε0.le (le_max_left _ _)
    have hhi : zc z ≤ 1 - ε := max_le hab (min_le_left _ _)
    exact sub_pos.2 (pow_lt_one₀ hlo (by linarith) (by decide))
  have hcongr : steinPhi'Eps ε = fun x : ℝ ↦ -(cGauss / 2) * ∫ z in ε..(1 - ε),
      (6 * (zc z) ^ 5 / √(1 - (zc z) ^ 6))
        * Real.exp (-((zc z) ^ 6 * x ^ 2) / (2 * (1 - (zc z) ^ 6))) := by
    ext x; unfold steinPhi'Eps; congr 1
    refine intervalIntegral.integral_congr fun z hz ↦ ?_
    rw [Set.uIcc_of_le hab] at hz
    have hzc_eq : zc z = z := by
      dsimp only [zc]; rw [min_eq_right hz.2, max_eq_right hz.1]
    rw [hzc_eq]
  rw [hcongr]
  refine continuous_const.mul ?_
  refine intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun (x : ℝ) (z : ℝ) ↦ (6 * (zc z) ^ 5 / √(1 - (zc z) ^ 6))
      * Real.exp (-((zc z) ^ 6 * x ^ 2) / (2 * (1 - (zc z) ^ 6)))) ?_ ε (1 - ε)
  have hzc_cont : Continuous (fun p : ℝ × ℝ ↦ zc p.2) := by
    dsimp only [zc]; fun_prop
  refine Continuous.mul ?_ ?_
  · refine Continuous.div (by fun_prop) (Continuous.sqrt (by fun_prop)) fun p ↦
      (Real.sqrt_pos.2 (hzc_pos p.2)).ne'
  · refine Real.continuous_exp.comp (Continuous.div (by fun_prop) (by fun_prop) fun p ↦
      mul_ne_zero two_ne_zero (hzc_pos p.2).ne')

private lemma hasDerivAt_sqrt_one_sub_z6 {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z < 1) :
    HasDerivAt (fun u : ℝ ↦ √(1 - u ^ 6)) (-(3 * z ^ 5) / √(1 - z ^ 6)) z := by
  have hpos : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide))
  have hd1 : HasDerivAt (fun u : ℝ ↦ 1 - u ^ 6) (-(6 * z ^ 5)) z :=
    (hda_sub (hda_const 1 z) (hda_pow 6 z)).congr_deriv (by push_cast; ring)
  exact (hd1.sqrt hpos.ne').congr_deriv (by ring)

lemma steinPhi'Eps_zero_val {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) :
    steinPhi'Eps ε 0 = cGauss * (√(1 - (1 - ε) ^ 6) - √(1 - ε ^ 6)) := by
  unfold steinPhi'Eps
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one]
  have hab : ε ≤ 1 - ε := by linarith
  have hftc : ∫ z in ε..(1 - ε), 6 * z ^ 5 / √(1 - z ^ 6)
      = (-2 * √(1 - (1 - ε) ^ 6)) - (-2 * √(1 - ε ^ 6)) := by
    refine intervalIntegral.integral_eq_sub_of_hasDerivAt
      (f := fun z : ℝ ↦ -2 * √(1 - z ^ 6)) (fun z hz ↦ ?_) ?_
    · rw [Set.uIcc_of_le hab] at hz
      exact ((hasDerivAt_sqrt_one_sub_z6 (by linarith [hz.1])
        (by linarith [hz.2])).const_mul (-2)).congr_deriv (by ring)
    · refine (ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop))
        fun z hz ↦ ?_).intervalIntegrable_of_Icc hab
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
  rw [hftc]; ring

lemma abs_steinPhi'Eps_le {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε < 1 / 2) (x : ℝ) :
    |steinPhi'Eps ε x| ≤ cGauss := by
  have hab : ε ≤ 1 - ε := by linarith
  have hcont_x : ContinuousOn
      (fun z : ℝ ↦ (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
      (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul ?_ ?_
    · refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
      exact (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
    · refine ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_)
      exact mul_ne_zero two_ne_zero
        (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))).ne'
  have hcont_0 : ContinuousOn (fun z : ℝ ↦ 6 * z ^ 5 / √(1 - z ^ 6)) (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.div (by fun_prop) (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦ ?_
    exact (Real.sqrt_pos.2 (sub_pos.2
      (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide)))).ne'
  have hint_nn : 0 ≤ ∫ z in ε..(1 - ε),
      (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) := by
    rw [intervalIntegral.integral_of_le hab]
    refine setIntegral_nonneg measurableSet_Ioc fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    positivity
  have hint_le : ∫ z in ε..(1 - ε),
      (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
      ≤ ∫ z in ε..(1 - ε), 6 * z ^ 5 / √(1 - z ^ 6) := by
    refine intervalIntegral.integral_mono_on hab (hcont_x.intervalIntegrable_of_Icc hab)
      (hcont_0.intervalIntegrable_of_Icc hab) fun z hz ↦ ?_
    have hz0 : 0 ≤ z := by linarith [hz.1]
    have hz1 : z < 1 := by linarith [hz.2]
    have h1z : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0 hz1 (by decide))
    have hexp_le : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 6) (sq_nonneg x))) (by positivity))
    exact mul_le_of_le_one_right (by positivity) hexp_le
  have hval0 := steinPhi'Eps_zero_val hε0 hε1
  unfold steinPhi'Eps at hval0 ⊢
  simp only [sq, mul_zero, zero_div, neg_zero, Real.exp_zero, mul_one] at hval0
  have hc_nn : 0 ≤ cGauss := cGauss_pos.le
  have hnonpos : -(cGauss / 2) * ∫ z in ε..(1 - ε),
      (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (by linarith) hint_nn
  rw [abs_of_nonpos hnonpos]
  have hge : -(cGauss / 2) * ∫ z in ε..(1 - ε), 6 * z ^ 5 / √(1 - z ^ 6)
      ≤ -(cGauss / 2) * ∫ z in ε..(1 - ε),
          (6 * z ^ 5 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) := by
    nlinarith only [hc_nn, hint_le]
  rw [hval0] at hge
  have hsq1 : 0 ≤ √(1 - (1 - ε) ^ 6) := Real.sqrt_nonneg _
  have hsq2 : √(1 - ε ^ 6) ≤ 1 :=
    Real.sqrt_le_one.2 (by nlinarith [pow_pos hε0 6])
  nlinarith only [hc_nn, hge, hsq1, hsq2]

/-- Pointwise convergence `steinPhi'Eps ε_N x → steinPhi' x` along `ε_N = 1 / (N + 262144)`. -/
theorem tendsto_steinPhi'Eps (x : ℝ) :
    Tendsto (fun N : ℕ ↦ steinPhi'Eps (1 / ((N : ℝ) + 262144)) x)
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
      Tendsto (fun N : ℕ ↦ steinPhi'Eps (ε N) y) atTop (nhds (steinPhi' y)) by
    rcases lt_trichotomy 0 x with hx | rfl | hx
    · exact hpos_case x hx
    · have h0 : (fun N : ℕ ↦ steinPhi'Eps (ε N) 0)
          = fun N : ℕ ↦ cGauss * (√(1 - (1 - ε N) ^ 6) - √(1 - (ε N) ^ 6)) :=
        funext fun N ↦ steinPhi'Eps_zero_val (hε_pos N) (hε_lt N)
      rw [h0, steinPhi'_zero]
      have ht1 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ 6)) atTop (nhds 0) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ 6)) := by fun_prop
        simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
      have ht2 : Tendsto (fun N : ℕ ↦ √(1 - (ε N) ^ 6)) atTop (nhds 1) := by
        have hc : Continuous (fun u : ℝ ↦ √(1 - u ^ 6)) := by fun_prop
        simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
      simpa using (ht1.sub ht2).const_mul cGauss
    · have hneg := hpos_case (-x) (neg_pos.2 hx)
      simpa only [steinPhi'Eps_even, steinPhi'_even] using hneg
  intro y hy
  -- Explicit antiderivative `Fy z` on `z ∈ (0, 1)` for `y > 0`:
  let Fy (z : ℝ) : ℝ :=
    cGauss * √(1 - z ^ 6) * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6)))
      + cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ 6)), Real.exp (-t ^ 2 / 2)
  have hFy_deriv : ∀ z : ℝ, 0 < z → z < 1 →
      HasDerivAt Fy (-(cGauss / 2) * ((6 * z ^ 5 / √(1 - z ^ 6))
        * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6))))) z := by
    intro z hz0 hz1
    have h1z : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))
    have hsq_pos : 0 < √(1 - z ^ 6) := Real.sqrt_pos.2 h1z
    have hds : HasDerivAt (fun u : ℝ ↦ √(1 - u ^ 6)) (-(3 * z ^ 5) / √(1 - z ^ 6)) z :=
      hasDerivAt_sqrt_one_sub_z6 hz0.le hz1
    have hquot : HasDerivAt (fun u : ℝ ↦ -(u ^ 6 * y ^ 2) / (2 * (1 - u ^ 6)))
        (-(3 * z ^ 5 * y ^ 2) / (1 - z ^ 6) ^ 2) z := by
      have hn : HasDerivAt (fun u : ℝ ↦ -(u ^ 6 * y ^ 2)) (-(6 * z ^ 5 * y ^ 2)) z :=
        (hda_neg ((hda_pow 6 z).mul_const (y ^ 2))).congr_deriv (by push_cast; ring)
      have hd : HasDerivAt (fun u : ℝ ↦ 2 * (1 - u ^ 6)) (-12 * z ^ 5) z :=
        ((hda_sub (hda_const 1 z) (hda_pow 6 z)).const_mul 2).congr_deriv (by push_cast; ring)
      exact (hn.div hd (by positivity)).congr_deriv (by field_simp [h1z.ne']; ring)
    have hterm1 : HasDerivAt
        (fun u : ℝ ↦ cGauss * √(1 - u ^ 6) * Real.exp (-(u ^ 6 * y ^ 2) / (2 * (1 - u ^ 6))))
        ((cGauss * (-(3 * z ^ 5) / √(1 - z ^ 6))
          + cGauss * √(1 - z ^ 6) * (-(3 * z ^ 5 * y ^ 2) / (1 - z ^ 6) ^ 2))
            * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6)))) z :=
      ((hds.const_mul cGauss).mul hquot.exp).congr_deriv (by ring)
    have hupper : HasDerivAt (fun u : ℝ ↦ y / √(1 - u ^ 6))
        (3 * z ^ 5 * y / ((1 - z ^ 6) * √(1 - z ^ 6))) z := by
      refine ((hasDerivAt_const z y).div hds hsq_pos.ne').congr_deriv ?_
      have hsq2 : √(1 - z ^ 6) ^ 2 = 1 - z ^ 6 := Real.sq_sqrt h1z.le
      field_simp [hsq_pos.ne', h1z.ne']
      rw [hsq2]; ring
    have hcont_g : Continuous (fun t : ℝ ↦ Real.exp (-t ^ 2 / 2)) := by fun_prop
    have hint_g : HasDerivAt (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2))
        (Real.exp (-(y / √(1 - z ^ 6)) ^ 2 / 2)) (y / √(1 - z ^ 6)) :=
      intervalIntegral.integral_hasDerivAt_right (hcont_g.intervalIntegrable _ _)
        (hcont_g.stronglyMeasurableAtFilter volume _) hcont_g.continuousAt
    have hterm2 := (hint_g.comp z hupper).const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
    refine (hterm1.add hterm2).congr_deriv ?_
    have hexp_split : Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ 6)) ^ 2 / 2)
        = Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6))) := by
      rw [← Real.exp_add, div_pow, Real.sq_sqrt h1z.le]
      congr 1; field_simp [h1z.ne']; ring
    obtain ⟨hs2, hs3, hs4, _, _, _, _⟩ := sqrt_pows h1z.le
    calc (cGauss * (-(3 * z ^ 5) / √(1 - z ^ 6))
            + cGauss * √(1 - z ^ 6) * (-(3 * z ^ 5 * y ^ 2) / (1 - z ^ 6) ^ 2))
          * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6)))
          + cGauss * y * Real.exp (y ^ 2 / 2)
            * (Real.exp (-(y / √(1 - z ^ 6)) ^ 2 / 2)
              * (3 * z ^ 5 * y / ((1 - z ^ 6) * √(1 - z ^ 6))))
        = (cGauss * (-(3 * z ^ 5) / √(1 - z ^ 6))
            + cGauss * √(1 - z ^ 6) * (-(3 * z ^ 5 * y ^ 2) / (1 - z ^ 6) ^ 2)
            + cGauss * y * (3 * z ^ 5 * y / ((1 - z ^ 6) * √(1 - z ^ 6))))
          * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6))) := by
          have hex : cGauss * y * Real.exp (y ^ 2 / 2)
                * (Real.exp (-(y / √(1 - z ^ 6)) ^ 2 / 2)
                  * (3 * z ^ 5 * y / ((1 - z ^ 6) * √(1 - z ^ 6))))
              = cGauss * y * (3 * z ^ 5 * y / ((1 - z ^ 6) * √(1 - z ^ 6)))
                * (Real.exp (y ^ 2 / 2) * Real.exp (-(y / √(1 - z ^ 6)) ^ 2 / 2)) := by ring
          rw [hex, hexp_split]; ring
      _ = -(cGauss / 2) * ((6 * z ^ 5 / √(1 - z ^ 6))
            * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6)))) := by
          field_simp [hsq_pos.ne', h1z.ne']
          ring_nf
          rw [hs2]
          ring
  have hval_N : ∀ N : ℕ, steinPhi'Eps (ε N) y = Fy (1 - ε N) - Fy (ε N) := fun N ↦ by
    have hab : ε N ≤ 1 - ε N := by linarith [hε_lt N]
    unfold steinPhi'Eps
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
  -- Limit of `Fy (1 - ε N)` as `N → ∞` (`= y * exp (y^2 / 2)`):
  have hs_tend0 : Tendsto (fun N : ℕ ↦ √(1 - (1 - ε N) ^ 6)) atTop (nhds 0) := by
    have hc : Continuous (fun u : ℝ ↦ √(1 - (1 - u) ^ 6)) := by fun_prop
    simpa [Function.comp_def] using (hc.tendsto 0).comp hε_tend
  have hs_pos : ∀ N : ℕ, 0 < √(1 - (1 - ε N) ^ 6) := fun N ↦ by
    have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
    have h2 : 1 - ε N < 1 := by linarith [hε_pos N]
    exact Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ h1 h2 (by decide)))
  have hR_atTop : Tendsto (fun N : ℕ ↦ y / √(1 - (1 - ε N) ^ 6)) atTop atTop := by
    have hinv : Tendsto (fun N : ℕ ↦ (√(1 - (1 - ε N) ^ 6))⁻¹) atTop atTop :=
      Filter.Tendsto.inv_tendsto_nhdsGT_zero
        (tendsto_nhdsWithin_iff.2 ⟨hs_tend0, Eventually.of_forall fun N ↦ hs_pos N⟩)
    simpa [div_eq_mul_inv, mul_comm] using hinv.const_mul_atTop hy
  have hFy1 : Tendsto (fun N : ℕ ↦ Fy (1 - ε N)) atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
    have ht1 : Tendsto (fun N : ℕ ↦ cGauss * √(1 - (1 - ε N) ^ 6)
        * Real.exp (-((1 - ε N) ^ 6 * y ^ 2) / (2 * (1 - (1 - ε N) ^ 6)))) atTop (nhds 0) := by
      refine squeeze_zero_norm (fun N ↦ ?_) (by simpa using hs_tend0.const_mul cGauss)
      have h1 : 0 ≤ 1 - ε N := by linarith [hε_lt N]
      have h2 : 0 < 1 - (1 - ε N) ^ 6 := Real.sqrt_pos.1 (hs_pos N)
      have hcG : 0 < cGauss := cGauss_pos
      have hsN : 0 < √(1 - (1 - ε N) ^ 6) := hs_pos N
      have hexp_le : Real.exp (-((1 - ε N) ^ 6 * y ^ 2) / (2 * (1 - (1 - ε N) ^ 6))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg h1 6) (sq_nonneg y))) (by positivity))
      rw [Real.norm_eq_abs, abs_of_pos (by positivity)]
      exact mul_le_of_le_one_right (mul_nonneg hcG.le hsN.le) hexp_le
    have ht2 : Tendsto (fun N : ℕ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - (1 - ε N) ^ 6)), Real.exp (-t ^ 2 / 2))
        atTop (nhds (y * Real.exp (y ^ 2 / 2))) := by
      have hcomp := tendsto_integral_exp_half.comp hR_atTop
      have hmul := hcomp.const_mul (cGauss * y * Real.exp (y ^ 2 / 2))
      have hval : cGauss * y * Real.exp (y ^ 2 / 2) * (1 / cGauss)
          = y * Real.exp (y ^ 2 / 2) := by
        field_simp [cGauss_pos.ne']
      rw [hval] at hmul
      simpa [Function.comp_def] using hmul
    simpa [Fy] using ht1.add ht2
  -- Limit of `Fy (ε N)` as `N → ∞` (`= cGauss + cGauss * y * exp (y^2/2) * ∫_0^y exp (-t^2/2)`):
  have hFy0 : Tendsto (fun N : ℕ ↦ Fy (ε N)) atTop
      (nhds (cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2))) := by
    have hcont_Fy : ContinuousAt Fy 0 := by
      have hc1 : ContinuousAt (fun z : ℝ ↦
          cGauss * √(1 - z ^ 6) * Real.exp (-(z ^ 6 * y ^ 2) / (2 * (1 - z ^ 6)))) 0 := by
        refine ContinuousAt.mul (by fun_prop) (ContinuousAt.rexp ?_)
        exact ContinuousAt.div (by fun_prop) (by fun_prop) (by norm_num)
      have hcont_int : Continuous (fun R : ℝ ↦ ∫ t in (0 : ℝ)..R, Real.exp (-t ^ 2 / 2)) :=
        intervalIntegral.continuous_primitive
          (fun a b ↦ (by fun_prop : Continuous fun t : ℝ ↦ Real.exp (-t ^ 2 / 2))
            |>.intervalIntegrable a b) 0
      have hc_up : ContinuousAt (fun z : ℝ ↦ y / √(1 - z ^ 6)) 0 :=
        ContinuousAt.div continuousAt_const (by fun_prop) (by norm_num)
      have hc2 : ContinuousAt (fun z : ℝ ↦ cGauss * y * Real.exp (y ^ 2 / 2)
          * ∫ t in (0 : ℝ)..(y / √(1 - z ^ 6)), Real.exp (-t ^ 2 / 2)) 0 :=
        continuousAt_const.mul (hcont_int.continuousAt.comp hc_up)
      exact hc1.add hc2
    have hFy_at0 : Fy 0 = cGauss + cGauss * y * Real.exp (y ^ 2 / 2)
        * ∫ t in (0 : ℝ)..y, Real.exp (-t ^ 2 / 2) := by simp [Fy]
    rw [← hFy_at0]
    exact hcont_Fy.tendsto.comp hε_tend
  -- Identify `y * exp(y^2/2) - Fy 0 = steinPhi' y` for `y > 0`:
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
            ((hda_neg (hda_pow 2 t)).div_const 2).congr_deriv (by push_cast; ring)
          exact (hda_neg hq.exp).congr_deriv (by ring))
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
  le_of_tendsto (tendsto_steinPhi'Eps x).abs
    (Eventually.of_forall fun N ↦ abs_steinPhi'Eps_le (by positivity)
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

/-! ### Section 3: Mehler rank-`≥ 6` / rank-`≥ 4` PDE, multiplier ODEs, and boundary bounds -/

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

lemma exp_ge_quad {t : ℝ} (ht : 0 ≤ t) : 1 + t + t ^ 2 / 2 ≤ Real.exp t := by
  have hd : ∀ u : ℝ, HasDerivAt (fun v ↦ Real.exp v - (1 + v + v ^ 2 / 2))
      (Real.exp u - (1 + u)) u := fun u ↦ by
    have hq : HasDerivAt (fun v : ℝ ↦ 1 + v + v ^ 2 / 2) (1 + u) u :=
      (hda_add (hda_add (hda_const 1 u) (hda_id u))
        ((hda_pow 2 u).div_const 2)).congr_deriv (by push_cast; ring)
    exact hda_sub (Real.hasDerivAt_exp u) hq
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

lemma mul_exp_neg_half_le {u : ℝ} (hu : 0 ≤ u) : u * Real.exp (-u / 2) ≤ 2 := by
  have h1 := exp_ge_quad (by linarith : 0 ≤ u / 2)
  have hpos : 0 < Real.exp (u / 2) := Real.exp_pos _
  have hinv : Real.exp (-u / 2) * Real.exp (u / 2) = 1 := by
    rw [← Real.exp_add]; ring_nf; exact Real.exp_zero
  have h2 : u ≤ 2 * Real.exp (u / 2) := by nlinarith [sq_nonneg u]
  calc u * Real.exp (-u / 2)
      ≤ (2 * Real.exp (u / 2)) * Real.exp (-u / 2) :=
        mul_le_mul_of_nonneg_right h2 (Real.exp_pos _).le
    _ = 2 * (Real.exp (-u / 2) * Real.exp (u / 2)) := by ring
    _ = 2 := by rw [hinv, mul_one]

lemma sq_mul_exp_neg_half_le {u : ℝ} (hu : 0 ≤ u) : u ^ 2 * Real.exp (-u / 2) ≤ 8 := by
  have h1 := exp_ge_quad (by linarith : 0 ≤ u / 2)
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
  have h1 := mul_exp_neg_half_le hu
  have h2 := sq_mul_exp_neg_half_le hu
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
      (hda_add (hda_sub (hda_pow 2 t) ((hda_id t).const_mul 6))
        (hda_const 3 t)).congr_deriv (by push_cast; ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg (hda_id t)).div_const 2).congr_deriv (by ring)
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
    have h1 := mul_exp_neg_half_le ht0
    have h2 := sq_mul_exp_neg_half_le ht0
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
      (hda_sub (hda_const 3 t) (hda_id t)).congr_deriv (by ring)
    have he : HasDerivAt (fun v : ℝ ↦ Real.exp (-v / 2)) (-1 / 2 * Real.exp (-t / 2)) t := by
      have hlin : HasDerivAt (fun v : ℝ ↦ -v / 2) (-1 / 2) t :=
        ((hda_neg (hda_id t)).div_const 2).congr_deriv (by ring)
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
    have h1 := mul_exp_neg_half_le ht0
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
    ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
      (by field_simp [h1θ.ne']; push_cast; ring)
  exact (hq.exp.const_mul (1 / √(1 - θ))).congr_deriv (by ring)

lemma hasDerivAt_psiTheta_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta θ) (psiTheta' θ x) x := by
  unfold psiTheta psiTheta'
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp2 : HasDerivAt (fun y : ℝ ↦ (θ / 2) * (y ^ 2 - 1)) (θ * x) x :=
    ((hda_sub (hda_pow 2 x) (hda_const 1 x)).const_mul (θ / 2)).congr_deriv (by push_cast; ring)
  have hp4 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 8) * (y ^ 4 - 6 * y ^ 2 + 3))
      ((θ ^ 2 / 2) * (x ^ 3 - 3 * x)) x :=
    ((hda_add (hda_sub (hda_pow 4 x) ((hda_pow 2 x).const_mul 6))
      (hda_const 3 x)).const_mul (θ ^ 2 / 8)).congr_deriv (by push_cast; ring)
  exact (hda_sub (hda_add (hda_sub hm (hda_const 1 x)) hp2) hp4).congr_deriv (by ring)

lemma hasDerivAt_psiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (psiTheta' θ) (θ * chiTheta θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨hs2, hs3, hs4, hs5, _, _, _⟩ := sqrt_pows h1θ.le
  unfold psiTheta' chiTheta
  have hfac : HasDerivAt (fun y : ℝ ↦ -(θ * y / (1 - θ))) (-(θ / (1 - θ))) x :=
    (hda_neg (((hda_id x).const_mul θ).div_const (1 - θ))).congr_deriv (by ring)
  have hm := hasDerivAt_mehlerE_x hθ1 x
  have hp1 : HasDerivAt (fun y : ℝ ↦ θ * y) θ x :=
    ((hda_id x).const_mul θ).congr_deriv (by ring)
  have hp3 : HasDerivAt (fun y : ℝ ↦ (θ ^ 2 / 2) * (y ^ 3 - 3 * y))
      ((3 / 2) * θ ^ 2 * (x ^ 2 - 1)) x :=
    ((hda_sub (hda_pow 3 x) ((hda_id x).const_mul 3)).const_mul (θ ^ 2 / 2)).congr_deriv
      (by push_cast; ring)
  refine (hda_sub (hda_add (hfac.mul hm) hp1) hp3).congr_deriv ?_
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
    ((hda_sub (((hda_pow 2 x).const_mul θ).div_const (1 - θ))
      (hda_const 1 x)).const_mul (1 / √(1 - θ) ^ 3)).congr_deriv (by push_cast; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hquad : HasDerivAt (fun y : ℝ ↦ (3 / 2) * θ * (y ^ 2 - 1)) (3 * θ * x) x :=
    ((hda_sub (hda_pow 2 x) (hda_const 1 x)).const_mul ((3 / 2) * θ)).congr_deriv
      (by push_cast; ring)
  exact (hda_sub (hda_add (hp.mul he) (hda_const 1 x)) hquad).congr_deriv
    (by field_simp [h1θ.ne']; ring)

lemma hasDerivAt_chiTheta'_x {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (chiTheta' θ) (chiTheta'' θ x) x := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hsq : √(1 - θ) ≠ 0 := (Real.sqrt_pos.2 h1θ).ne'
  obtain ⟨hs2, hs3, hs4, hs5, hs6, hs7, hs8⟩ := sqrt_pows h1θ.le
  unfold chiTheta' chiTheta'' h4Hermite
  have hp : HasDerivAt
      (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)) * (3 - θ * y ^ 2 / (1 - θ)))
      ((1 / √(1 - θ) ^ 3) * (3 * θ / (1 - θ) - 3 * θ ^ 2 * x ^ 2 / (1 - θ) ^ 2)) x := by
    have hlin : HasDerivAt (fun y : ℝ ↦ (1 / √(1 - θ) ^ 3) * (θ * y / (1 - θ)))
        ((1 / √(1 - θ) ^ 3) * (θ / (1 - θ))) x :=
      ((((hda_id x).const_mul θ).div_const (1 - θ)).const_mul
        (1 / √(1 - θ) ^ 3)).congr_deriv (by ring)
    have hq : HasDerivAt (fun y : ℝ ↦ 3 - θ * y ^ 2 / (1 - θ))
        (-(2 * θ * x / (1 - θ))) x :=
      (hda_sub (hda_const 3 x)
        (((hda_pow 2 x).const_mul θ).div_const (1 - θ))).congr_deriv (by push_cast; ring)
    exact (hlin.mul hq).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he : HasDerivAt (fun y : ℝ ↦ Real.exp (-(θ * y ^ 2) / (2 * (1 - θ))))
      (-(θ * x / (1 - θ)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) x := by
    have hq : HasDerivAt (fun y : ℝ ↦ -(θ * y ^ 2) / (2 * (1 - θ)))
        (-(θ * x / (1 - θ))) x :=
      ((hda_neg ((hda_pow 2 x).const_mul θ)).div_const (2 * (1 - θ))).congr_deriv
        (by field_simp [h1θ.ne']; push_cast; ring)
    exact hq.exp.congr_deriv (by ring)
  have hl : HasDerivAt (fun y : ℝ ↦ 3 * θ * y) (3 * θ) x :=
    ((hda_id x).const_mul (3 * θ)).congr_deriv (by ring)
  refine (hda_sub (hp.mul he) hl).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  rw [hexp_eq, hs3, hs5]
  field_simp [h1θ.ne', hsq]
  ring

private lemma abs_pow_le_one_add_four (x : ℝ) :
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
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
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
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1θ.le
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
    obtain ⟨hx1, _, hx3⟩ := abs_pow_le_one_add_four x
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
    have hm := mul_exp_neg_half_le hu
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
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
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
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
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
      have hm := mul_exp_neg_half_le hu
      have hexp : (3 - u) * Real.exp (-u / 2)
          = 3 * Real.exp (-u / 2) - u * Real.exp (-u / 2) := by ring
      rw [hexp, abs_le]; constructor <;> nlinarith [mul_nonneg hu he_nn]
    have he_eq : Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [h1θ.ne']
    unfold chiTheta'
    rw [show θ * x ^ 2 / (1 - θ) = u from rfl, he_eq]
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows h1θ.le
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
    obtain ⟨hx1, _, _⟩ := abs_pow_le_one_add_four x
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

/-- `θ`-derivative of `mehlerE θ x` for `θ < 1`. -/
lemma hasDerivAt_mehlerE_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ mehlerE t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, _, _, _, _, _, _⟩ := sqrt_pows h1θ.le
  unfold mehlerE
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub (hda_const 1 θ) (hda_id θ)).congr_deriv (by ring)
  have hinv_s : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t)) (1 / (2 * (1 - θ) * √(1 - θ))) θ := by
    refine ((hda_const 1 θ).div (hd1.sqrt h1θ.ne') hs_pos.ne').congr_deriv ?_
    simp only [zero_mul, zero_sub, one_mul]
    rw [hs2]
    field_simp [hs_pos.ne', h1θ.ne']
  have hquot : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2) / (2 * (1 - t)))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg ((hda_id θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).congr_deriv (by field_simp [h1θ.ne']; ring)
  exact (hinv_s.mul hquot.exp).congr_deriv (by field_simp [hs_pos.ne', h1θ.ne']; ring)

/-- `θ`-derivative of `psiTheta θ x` for `θ < 1`. -/
lemma hasDerivAt_psiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ psiTheta t x)
      ((1 / (2 * (1 - θ)) - x ^ 2 / (2 * (1 - θ) ^ 2)) * mehlerE θ x
        + (1 / 2) * (x ^ 2 - 1) - (θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ := by
  unfold psiTheta
  have hm := hasDerivAt_mehlerE_theta hθ1 x
  have hp1 : HasDerivAt (fun t : ℝ ↦ (t / 2) * (x ^ 2 - 1)) ((1 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id θ).div_const 2).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  have hp2 : HasDerivAt (fun t : ℝ ↦ (t ^ 2 / 8) * (x ^ 4 - 6 * x ^ 2 + 3))
      ((θ / 4) * (x ^ 4 - 6 * x ^ 2 + 3)) θ :=
    (((hda_pow 2 θ).div_const 8).mul_const (x ^ 4 - 6 * x ^ 2 + 3)).congr_deriv (by push_cast; ring)
  exact (hda_sub (hda_add (hda_sub hm (hda_const 1 θ)) hp1) hp2).congr_deriv (by ring)

/-- Exact `θ`-derivative of `chiTheta θ x` for all `θ < 1` (including `θ = 0`). -/
lemma hasDerivAt_chiTheta_theta {θ : ℝ} (hθ1 : θ < 1) (x : ℝ) :
    HasDerivAt (fun t ↦ chiTheta t x)
      (-(1 / 2) * (((1 / √(1 - θ) ^ 5) * h4Hermite (θ * x ^ 2 / (1 - θ)) - 3)
        - x ^ 2 * ((1 / √(1 - θ) ^ 5) * (3 - θ * x ^ 2 / (1 - θ))
            * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) - 3))) θ := by
  have h1θ : 0 < 1 - θ := sub_pos.2 hθ1
  have hs_pos : 0 < √(1 - θ) := Real.sqrt_pos.2 h1θ
  obtain ⟨hs2, hs3, _, hs5, hs6, _, _⟩ := sqrt_pows h1θ.le
  unfold chiTheta h4Hermite
  have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) θ :=
    (hda_sub (hda_const 1 θ) (hda_id θ)).congr_deriv (by ring)
  have hs3_d : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t) ^ 3)
      (3 / (2 * √(1 - θ) ^ 5)) θ := by
    have hp3 := (hd1.sqrt h1θ.ne').pow 3
    refine ((hda_const 1 θ).div hp3 (pow_ne_zero 3 hs_pos.ne')).congr_deriv ?_
    simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
    rw [show (3 - 1 : ℕ) = 2 from rfl, show (√(1 - θ) ^ 3) ^ 2 = √(1 - θ) ^ 6 by ring,
      hs2, hs5, hs6]
    push_cast
    field_simp [hs_pos.ne', h1θ.ne']
  have hu_d : HasDerivAt (fun t : ℝ ↦ t * x ^ 2 / (1 - t) - 1)
      (x ^ 2 / (1 - θ) ^ 2) θ := by
    have hq := ((hda_id θ).mul_const (x ^ 2)).div hd1 h1θ.ne'
    exact (hda_sub hq (hda_const 1 θ)).congr_deriv (by field_simp [h1θ.ne']; ring)
  have he_d : HasDerivAt (fun t : ℝ ↦ Real.exp (-(t * x ^ 2) / (2 * (1 - t))))
      (-(x ^ 2 / (2 * (1 - θ) ^ 2)) * Real.exp (-(θ * x ^ 2) / (2 * (1 - θ)))) θ := by
    have hn : HasDerivAt (fun t : ℝ ↦ -(t * x ^ 2)) (-x ^ 2) θ :=
      (hda_neg ((hda_id θ).mul_const (x ^ 2))).congr_deriv (by ring)
    have hd : HasDerivAt (fun t : ℝ ↦ 2 * (1 - t)) (-2) θ :=
      (hd1.const_mul 2).congr_deriv (by ring)
    exact (hn.div hd (by positivity)).exp.congr_deriv
      (by simp only [Pi.div_apply]; field_simp [h1θ.ne']; ring)
  have hlin : HasDerivAt (fun t : ℝ ↦ (3 / 2) * t * (x ^ 2 - 1))
      ((3 / 2) * (x ^ 2 - 1)) θ :=
    (((hda_id θ).const_mul (3 / 2)).mul_const (x ^ 2 - 1)).congr_deriv (by ring)
  refine (hda_sub (hda_add ((hs3_d.mul hu_d).mul he_d) (hda_const 1 θ)) hlin).congr_deriv ?_
  have hexp_eq : Real.exp (-(θ * x ^ 2 / (1 - θ)) / 2)
      = Real.exp (-(θ * x ^ 2) / (2 * (1 - θ))) := by
    congr 1; field_simp [h1θ.ne']
  simp only [Pi.mul_apply]
  rw [hexp_eq, hs3, hs5]
  field_simp [hs_pos.ne', h1θ.ne']
  ring

/-- Small-`θ` bound `|chiTheta θ x| ≤ 1800 * θ² * (1 + x⁴)` for `θ ∈ [0, 1 / 2]`. -/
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
      obtain ⟨hs2, _, hs4, _, _, hs7, hs8⟩ := sqrt_pows h1v.le
      have hd1 : HasDerivAt (fun w : ℝ ↦ 1 - w) (-1) v :=
        (hda_sub (hda_const 1 v) (hda_id v)).congr_deriv (by ring)
      have hp5 := (hd1.sqrt h1v.ne').pow 5
      refine ((hda_const 1 v).div hp5 (pow_ne_zero 5 hsv.ne')).congr_deriv ?_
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
    obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
    have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
    have ht_x2 : t * x ^ 2 ≤ θ * x ^ 2 := mul_le_mul_of_nonneg_right ht_le (sq_nonneg x)
    have ht_x4 : t * x ^ 4 ≤ θ * x ^ 4 := mul_le_mul_of_nonneg_right ht_le hx4_nn
    nlinarith [mul_nonneg hθ0 hx4_nn]
  have hnorm := intervalIntegral.norm_integral_le_of_norm_le_const hb_d
  have hnorm' : |∫ t in (0 : ℝ)..θ, dChi t| ≤ 1800 * θ * (1 + x ^ 4) * |θ| := by
    simpa [Real.norm_eq_abs, sub_zero] using hnorm
  exact hnorm'.trans_eq (by rw [abs_of_nonneg hθ0]; ring)

/-- Small-`θ` bound `|psiTheta θ x| ≤ 4500 * θ³ * (1 + x⁶)` for `θ ∈ [0, 1 / 2]`. -/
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
      obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1t.le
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

/-- First-step OU resolvent multiplier `M_k(z) = -(3 / (k + 6)) (z^{-(k + 6)} - 1)`. -/
def multM (k : ℕ) (z : ℝ) : ℝ :=
  -(3 / ((k : ℝ) + 6)) * (1 / z ^ (k + 6) - 1)

/-- Two-step OU resolvent weight `W_{k/3, ℓ/3}(z⁶)`. -/
def multW (k l : ℕ) (z : ℝ) : ℝ :=
  (9 / ((l : ℝ) + 6 - (k : ℝ)))
    * ((1 / z ^ (l + 12) - 1) / ((l : ℝ) + 12) - (1 / z ^ (k + 6) - 1) / ((k : ℝ) + 6))

/-- Second-step OU resolvent multiplier `Q_{k,ℓ}(z) = -z⁶ W_{k/3, ℓ/3}(z⁶)`. -/
def multQ (k l : ℕ) (z : ℝ) : ℝ :=
  -z ^ 6 * multW k l z

/-- Combined `z`-derivative identity for `2 z⁶ M_k(z) ψ_{z⁶}(x)` on `z ∈ (0, 1)`. -/
lemma hasDerivAt_multM_psi (k : ℕ) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ 6 * multM k u * psiTheta (u ^ 6) x)
      (6 * z ^ 5 * psiTheta (z ^ 6) x
        - 6 * z ^ 5 * multM k z
            * (z ^ 6 * chiTheta (z ^ 6) x - x * psiTheta' (z ^ 6) x
                + ((k : ℝ) / 3) * psiTheta (z ^ 6) x)) z := by
  have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have h1z : 0 < 1 - z ^ 6 := sub_pos.2 hz6_lt1
  have hs_pos : 0 < √(1 - z ^ 6) := Real.sqrt_pos.2 h1z
  obtain ⟨_, hs3, _, _, _, _, _⟩ := sqrt_pows h1z.le
  have hk6 : ((k : ℝ) + 6) ≠ 0 := by positivity
  -- Derivative of `A_k(u) := 2 u^6 multM k u = -(6 / (k + 6)) * (u^{-k} - u^6)` near `z > 0`:
  let Ak (u : ℝ) : ℝ := -(6 / ((k : ℝ) + 6)) * (1 / u ^ k - u ^ 6)
  have hAk_eq : ∀ᶠ u in nhds z, 2 * u ^ 6 * multM k u = Ak u := by
    filter_upwards [Ioi_mem_nhds hz0] with u hu
    have hu0 : u ≠ 0 := (Set.mem_Ioi.1 hu).ne'
    dsimp only [Ak, multM]
    rw [pow_add]
    field_simp [hu0, hk6]; ring
  have hd_Ak : HasDerivAt Ak ((6 / ((k : ℝ) + 6)) * ((k : ℝ) / z ^ (k + 1) + 6 * z ^ 5)) z := by
    dsimp only [Ak]
    have hp_inv : HasDerivAt (fun u : ℝ ↦ 1 / u ^ k) (-(k : ℝ) / z ^ (k + 1)) z := by
      refine ((hda_const 1 z).div
        (hda_pow k z) (pow_ne_zero k hz0.ne')).congr_deriv ?_
      rcases k with _ | k'
      · simp
      · simp only [Nat.add_sub_cancel, pow_succ]; field_simp [hz0.ne']; ring
    have hd_sub := hda_sub hp_inv (hda_pow 6 z)
    exact (hd_sub.const_mul (-(6 / ((k : ℝ) + 6)))).congr_deriv (by push_cast; ring)
  have hd_A : HasDerivAt (fun u ↦ 2 * u ^ 6 * multM k u)
      ((6 / ((k : ℝ) + 6)) * ((k : ℝ) / z ^ (k + 1) + 6 * z ^ 5)) z :=
    hd_Ak.congr_of_eventuallyEq hAk_eq
  have hd_psi_z : HasDerivAt (fun u ↦ psiTheta (u ^ 6) x)
      (6 * z ^ 5 * ((1 / (2 * (1 - z ^ 6)) - x ^ 2 / (2 * (1 - z ^ 6) ^ 2)) * mehlerE (z ^ 6) x
        + (1 / 2) * (x ^ 2 - 1) - (z ^ 6 / 4) * (x ^ 4 - 6 * x ^ 2 + 3))) z :=
    hda_comp_pow6 (hasDerivAt_psiTheta_theta hz6_lt1 x)
  -- Check algebraic PDE `-2 * z^6 * ∂_θ ψ = z^6 * χ - x * ψ'` first:
  have hpde : -2 * z ^ 6
        * ((1 / (2 * (1 - z ^ 6)) - x ^ 2 / (2 * (1 - z ^ 6) ^ 2)) * mehlerE (z ^ 6) x
          + (1 / 2) * (x ^ 2 - 1) - (z ^ 6 / 4) * (x ^ 4 - 6 * x ^ 2 + 3))
      = z ^ 6 * chiTheta (z ^ 6) x - x * psiTheta' (z ^ 6) x := by
    unfold chiTheta psiTheta' mehlerE
    rw [hs3]
    field_simp [h1z.ne', hs_pos.ne']
    ring
  -- Check multiplier ODE `dA + 2 * k * z^5 * multM k z = 6 * z^5`:
  have hode : (6 / ((k : ℝ) + 6)) * ((k : ℝ) / z ^ (k + 1) + 6 * z ^ 5)
      + 2 * (k : ℝ) * z ^ 5 * multM k z = 6 * z ^ 5 := by
    unfold multM
    rw [pow_add, pow_add]
    field_simp [hz0.ne', hk6]; ring
  refine (hd_A.mul hd_psi_z).congr_deriv ?_
  calc (6 / ((k : ℝ) + 6)) * ((k : ℝ) / z ^ (k + 1) + 6 * z ^ 5) * psiTheta (z ^ 6) x
        + 2 * z ^ 6 * multM k z
          * (6 * z ^ 5
            * ((1 / (2 * (1 - z ^ 6)) - x ^ 2 / (2 * (1 - z ^ 6) ^ 2)) * mehlerE (z ^ 6) x
              + (1 / 2) * (x ^ 2 - 1) - (z ^ 6 / 4) * (x ^ 4 - 6 * x ^ 2 + 3)))
      = ((6 / ((k : ℝ) + 6)) * ((k : ℝ) / z ^ (k + 1) + 6 * z ^ 5)
          + 2 * (k : ℝ) * z ^ 5 * multM k z) * psiTheta (z ^ 6) x
        - 6 * z ^ 5 * multM k z
          * ((-2 * z ^ 6
              * ((1 / (2 * (1 - z ^ 6)) - x ^ 2 / (2 * (1 - z ^ 6) ^ 2)) * mehlerE (z ^ 6) x
                + (1 / 2) * (x ^ 2 - 1) - (z ^ 6 / 4) * (x ^ 4 - 6 * x ^ 2 + 3)))
              + ((k : ℝ) / 3) * psiTheta (z ^ 6) x) := by ring
    _ = 6 * z ^ 5 * psiTheta (z ^ 6) x
        - 6 * z ^ 5 * multM k z
          * (z ^ 6 * chiTheta (z ^ 6) x - x * psiTheta' (z ^ 6) x
              + ((k : ℝ) / 3) * psiTheta (z ^ 6) x) := by
        rw [hode, hpde]

/-- Combined `z`-derivative identity for `2 z⁶ Q_{k,ℓ}(z) χ_{z⁶}(x)` on `z ∈ (0, 1)`. -/
lemma hasDerivAt_multQ_chi {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) (x : ℝ) :
    HasDerivAt (fun u ↦ 2 * u ^ 6 * multQ k l u * chiTheta (u ^ 6) x)
      (6 * z ^ 5 * (-z ^ 6 * multM k z) * chiTheta (z ^ 6) x
        - 6 * z ^ 5 * multQ k l z
            * (chiTheta'' (z ^ 6) x - x * chiTheta' (z ^ 6) x
                + ((l : ℝ) / 3) * chiTheta (z ^ 6) x)) z := by
  have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have hkl_pos : (0 : ℝ) < (l : ℝ) + 6 - (k : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  have hl12 : ((l : ℝ) + 12) ≠ 0 := by positivity
  have hk6 : ((k : ℝ) + 6) ≠ 0 := by positivity
  let Bkl (u : ℝ) : ℝ := -(18 / ((l : ℝ) + 6 - (k : ℝ)))
    * ((1 / u ^ l - u ^ 12) / ((l : ℝ) + 12) - (u ^ (6 - k) - u ^ 12) / ((k : ℝ) + 6))
  have hB_eq : ∀ᶠ u in nhds z, 2 * u ^ 6 * multQ k l u = Bkl u := by
    filter_upwards [Ioi_mem_nhds hz0] with u hu
    have hu0 : u ≠ 0 := (Set.mem_Ioi.1 hu).ne'
    dsimp only [Bkl, multQ, multW]
    rw [pow_add u l 12]
    rcases hk with rfl | rfl
    · norm_num; field_simp [hu0, hkl_pos.ne', hl12]; ring
    · norm_num; field_simp [hu0, hkl_pos.ne', hl12]; ring
  have hd_inv_l : HasDerivAt (fun u : ℝ ↦ 1 / u ^ l) (-(l : ℝ) / z ^ (l + 1)) z := by
    refine ((hda_const 1 z).div (hda_pow l z)
      (pow_ne_zero l hz0.ne')).congr_deriv ?_
    rcases l with _ | l'
    · simp
    · simp only [Nat.add_sub_cancel, pow_succ]; field_simp [hz0.ne']; ring
  have hd_6k : HasDerivAt (fun u : ℝ ↦ u ^ (6 - k)) ((6 - (k : ℝ)) * z ^ (5 - k)) z := by
    rcases hk with rfl | rfl
    · exact (hda_pow 4 z).congr_deriv (by norm_num)
    · exact (hda_pow 2 z).congr_deriv (by norm_num)
  have hd_Bkl : HasDerivAt Bkl
      (-(18 / ((l : ℝ) + 6 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 12 * z ^ 11) / ((l : ℝ) + 12)
          - ((6 - (k : ℝ)) * z ^ (5 - k) - 12 * z ^ 11) / ((k : ℝ) + 6))) z := by
    dsimp only [Bkl]
    have ht1 := (hda_sub hd_inv_l (hda_pow 12 z)).div_const ((l : ℝ) + 12)
    have ht2 := (hda_sub hd_6k (hda_pow 12 z)).div_const ((k : ℝ) + 6)
    exact ((hda_sub ht1 ht2).const_mul
      (-(18 / ((l : ℝ) + 6 - (k : ℝ))))).congr_deriv (by push_cast; ring)
  have hd_B : HasDerivAt (fun u ↦ 2 * u ^ 6 * multQ k l u)
      (-(18 / ((l : ℝ) + 6 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 12 * z ^ 11) / ((l : ℝ) + 12)
          - ((6 - (k : ℝ)) * z ^ (5 - k) - 12 * z ^ 11) / ((k : ℝ) + 6))) z :=
    hd_Bkl.congr_of_eventuallyEq hB_eq
  have hd_chi_z : HasDerivAt (fun u ↦ chiTheta (u ^ 6) x)
      (6 * z ^ 5 * (-(1 / 2)
        * (((1 / √(1 - z ^ 6) ^ 5) * h4Hermite (z ^ 6 * x ^ 2 / (1 - z ^ 6)) - 3)
          - x ^ 2 * ((1 / √(1 - z ^ 6) ^ 5) * (3 - z ^ 6 * x ^ 2 / (1 - z ^ 6))
            * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) - 3)))) z :=
    hda_comp_pow6 (hasDerivAt_chiTheta_theta hz6_lt1 x)
  have hpde : -2 * z ^ 6
        * (-(1 / 2) * (((1 / √(1 - z ^ 6) ^ 5) * h4Hermite (z ^ 6 * x ^ 2 / (1 - z ^ 6)) - 3)
          - x ^ 2 * ((1 / √(1 - z ^ 6) ^ 5) * (3 - z ^ 6 * x ^ 2 / (1 - z ^ 6))
              * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) - 3)))
      = chiTheta'' (z ^ 6) x - x * chiTheta' (z ^ 6) x := by
    have h1z : 0 < 1 - z ^ 6 := sub_pos.2 hz6_lt1
    have hs_pos : 0 < √(1 - z ^ 6) := Real.sqrt_pos.2 h1z
    obtain ⟨_, hs3, _, hs5, _, _, _⟩ := sqrt_pows h1z.le
    unfold chiTheta'' chiTheta'
    rw [hs3, hs5]
    field_simp [h1z.ne', hs_pos.ne']
  have hode : -(18 / ((l : ℝ) + 6 - (k : ℝ)))
        * ((-(l : ℝ) / z ^ (l + 1) - 12 * z ^ 11) / ((l : ℝ) + 12)
          - ((6 - (k : ℝ)) * z ^ (5 - k) - 12 * z ^ 11) / ((k : ℝ) + 6))
      + 2 * (l : ℝ) * z ^ 5 * multQ k l z
      = 6 * z ^ 5 * (-z ^ 6 * multM k z) := by
    unfold multQ multW multM
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
      (norm_num; field_simp [hz0.ne']; ring)
  refine (hd_B.mul hd_chi_z).congr_deriv ?_
  set dB_val := -(18 / ((l : ℝ) + 6 - (k : ℝ)))
    * ((-(l : ℝ) / z ^ (l + 1) - 12 * z ^ 11) / ((l : ℝ) + 12)
      - ((6 - (k : ℝ)) * z ^ (5 - k) - 12 * z ^ 11) / ((k : ℝ) + 6))
  set dTh_val := -(1 / 2)
    * (((1 / √(1 - z ^ 6) ^ 5) * h4Hermite (z ^ 6 * x ^ 2 / (1 - z ^ 6)) - 3)
      - x ^ 2 * ((1 / √(1 - z ^ 6) ^ 5) * (3 - z ^ 6 * x ^ 2 / (1 - z ^ 6))
          * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) - 3))
  calc dB_val * chiTheta (z ^ 6) x + 2 * z ^ 6 * multQ k l z * (6 * z ^ 5 * dTh_val)
      = (dB_val + 2 * (l : ℝ) * z ^ 5 * multQ k l z) * chiTheta (z ^ 6) x
        - 6 * z ^ 5 * multQ k l z
          * ((-2 * z ^ 6 * dTh_val) + ((l : ℝ) / 3) * chiTheta (z ^ 6) x) := by
        ring
    _ = 6 * z ^ 5 * (-z ^ 6 * multM k z) * chiTheta (z ^ 6) x
        - 6 * z ^ 5 * multQ k l z
          * (chiTheta'' (z ^ 6) x - x * chiTheta' (z ^ 6) x
              + ((l : ℝ) / 3) * chiTheta (z ^ 6) x) := by
        rw [hode, hpde]

/-- Second-order Taylor bound at `z = 1`: if `f 1 = f' 1 = 0` and `|f'' t| ≤ M` on `[1/2, 1]`,
then `|f z| ≤ M * (1 - z)²` for all `z ∈ [1/2, 1]`. -/
lemma abs_le_sq_one_sub_of_deriv2 {f f' f'' : ℝ → ℝ} {M : ℝ}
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

private lemma one_sub_pow_le {z : ℝ} (hz0 : 0 ≤ z) (hz1 : z ≤ 1) :
    ∀ n : ℕ, 1 - z ^ n ≤ (n : ℝ) * (1 - z)
  | 0 => by simp
  | n + 1 => by
    have ih := one_sub_pow_le hz0 hz1 n
    have hzn : z ^ n ≤ 1 := pow_le_one₀ hz0 hz1
    have hsplit : 1 - z ^ (n + 1) = (1 - z ^ n) + z ^ n * (1 - z) := by ring
    rw [hsplit, Nat.cast_succ]
    have h2 : z ^ n * (1 - z) ≤ 1 * (1 - z) := mul_le_mul_of_nonneg_right hzn (sub_nonneg.2 hz1)
    linarith

/-- Step-1 `[ε, 1 - ε]` boundary difference for mode `k`. -/
def bdryStep1 (k : ℕ) (ε x : ℝ) : ℝ :=
  2 * (1 - ε) ^ 6 * multM k (1 - ε) * psiTheta ((1 - ε) ^ 6) x
    - 2 * ε ^ 6 * multM k ε * psiTheta (ε ^ 6) x

/-- Uniform `O(√ε * (1 + x⁶))` bound on `bdryStep1` for `0 < ε ≤ 1 / 4`. -/
lemma abs_bdryStep1_le {k : ℕ} (hk : k = 2 ∨ k = 4) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4)
    (x : ℝ) : |bdryStep1 k ε x| ≤ 5200 * √ε * (1 + x ^ 6) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  -- Endpoint `z = ε`:
  have h_lo : |2 * ε ^ 6 * multM k ε * psiTheta (ε ^ 6) x| ≤ 4500 * √ε * (1 + x ^ 6) := by
    have hε6_half : ε ^ 6 ≤ 1 / 2 := by
      calc ε ^ 6 ≤ (1 / 4 : ℝ) ^ 6 := pow_le_pow_left₀ hε0.le hε4 6
        _ ≤ 1 / 2 := by norm_num
    have hp := abs_psiTheta_le_small (pow_nonneg hε0.le 6) hε6_half x
    have hm_le : |2 * ε ^ 6 * multM k ε| ≤ 1 / ε ^ k := by
      unfold multM
      have hrew : 2 * ε ^ 6 * (-(3 / ((k : ℝ) + 6)) * (1 / ε ^ (k + 6) - 1))
          = -(6 / ((k : ℝ) + 6)) * (1 / ε ^ k - ε ^ 6) := by
        rw [pow_add]; field_simp [hε0.ne', show ((k : ℝ) + 6) ≠ 0 by positivity]; ring
      rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity)]
      have hεk_ge1 : 1 ≤ 1 / ε ^ k :=
        one_le_one_div (pow_pos hε0 k) (pow_le_one₀ hε0.le (by linarith))
      have hsub_pos : 0 ≤ 1 / ε ^ k - ε ^ 6 := by linarith [pow_pos hε0 6]
      rw [abs_of_nonneg hsub_pos]
      have hfac : (6 / ((k : ℝ) + 6)) ≤ 1 := by rcases hk with rfl | rfl <;> norm_num
      have hsub_le : 1 / ε ^ k - ε ^ 6 ≤ 1 / ε ^ k := by linarith [pow_pos hε0 6]
      exact (mul_le_of_le_one_left hsub_pos hfac).trans hsub_le
    rw [abs_mul]
    calc |2 * ε ^ 6 * multM k ε| * |psiTheta (ε ^ 6) x|
        ≤ (1 / ε ^ k) * (4500 * (ε ^ 6) ^ 3 * (1 + x ^ 6)) :=
          mul_le_mul hm_le hp (abs_nonneg _) (by positivity)
      _ = 4500 * ε ^ (18 - k) * (1 + x ^ 6) := by
          rcases hk with rfl | rfl <;> (norm_num; field_simp [hε0.ne'])
      _ ≤ 4500 * √ε * (1 + x ^ 6) := by
          have hp_le : ε ^ (18 - k) ≤ ε := by
            rcases hk with rfl | rfl
            · norm_num; exact pow_le_of_le_one hε0.le (by linarith) (by decide)
            · norm_num; exact pow_le_of_le_one hε0.le (by linarith) (by decide)
          have h1 : 4500 * ε ^ (18 - k) ≤ 4500 * √ε := by linarith
          exact mul_le_mul_of_nonneg_right h1 (by positivity)
  -- Endpoint `z = 1 - ε`:
  have h_hi : |2 * (1 - ε) ^ 6 * multM k (1 - ε) * psiTheta ((1 - ε) ^ 6) x|
      ≤ 700 * √ε * (1 + x ^ 6) := by
    set z := 1 - ε
    have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
    have hz_hi : z < 1 := by dsimp only [z]; linarith
    have hz0 : 0 < z := by linarith
    have hm_hi : |2 * z ^ 6 * multM k z| ≤ 96 * ε := by
      unfold multM
      have hrew : 2 * z ^ 6 * (-(3 / ((k : ℝ) + 6)) * (1 / z ^ (k + 6) - 1))
          = -(6 / ((k : ℝ) + 6)) * ((1 - z ^ (k + 6)) / z ^ k) := by
        rw [pow_add]; field_simp [hz0.ne', show ((k : ℝ) + 6) ≠ 0 by positivity]; ring
      rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity), abs_div,
        abs_of_nonneg (sub_nonneg.2 (pow_le_one₀ hz0.le hz_hi.le)), abs_of_pos (pow_pos hz0 k)]
      have hnum := one_sub_pow_le hz0.le hz_hi.le (k + 6)
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [h1z, Nat.cast_add, Nat.cast_ofNat] at hnum
      have hzk : (1 / 16 : ℝ) ≤ z ^ k := by
        rcases hk with rfl | rfl
        · calc (1 / 16 : ℝ) ≤ (1 / 2 : ℝ) ^ 2 := by norm_num
            _ ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
        · calc (1 / 16 : ℝ) = (1 / 2 : ℝ) ^ 4 := by norm_num
            _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
      have hdiv : (1 - z ^ (k + 6)) / z ^ k ≤ ((k : ℝ) + 6) * ε * 16 := by
        rw [div_le_iff₀ (pow_pos hz0 k)]
        calc 1 - z ^ (k + 6) ≤ ((k : ℝ) + 6) * ε := hnum
          _ = (((k : ℝ) + 6) * ε * 16) * (1 / 16) := by ring
          _ ≤ (((k : ℝ) + 6) * ε * 16) * z ^ k :=
              mul_le_mul_of_nonneg_left hzk (by positivity)
      calc (6 / ((k : ℝ) + 6)) * ((1 - z ^ (k + 6)) / z ^ k)
          ≤ (6 / ((k : ℝ) + 6)) * (((k : ℝ) + 6) * ε * 16) :=
            mul_le_mul_of_nonneg_left hdiv (by positivity)
        _ = 96 * ε := by field_simp [show ((k : ℝ) + 6) ≠ 0 by positivity]; ring
    have h1z6_ge : ε ≤ 1 - z ^ 6 := by
      have hfac : 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
      have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
        have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by positivity
        linarith
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [hfac, h1z]
      exact le_mul_of_one_le_right hε0.le hsum
    have hpsi_hi : |psiTheta (z ^ 6) x| ≤ 1 / √ε + 6 * (1 + x ^ 6) := by
      unfold psiTheta mehlerE
      have h1z6 : 0 < 1 - z ^ 6 := by linarith
      have he_le : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
        Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
          (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0.le 6) (sq_nonneg x)))
          (by positivity))
      have hm_le : |(1 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))|
          ≤ 1 / √ε := by
        rw [abs_of_pos (by positivity)]
        exact (mul_le_of_le_one_right (by positivity) he_le).trans
          (one_div_le_one_div_of_le (Real.sqrt_pos.2 hε0) (Real.sqrt_le_sqrt h1z6_ge))
      have hz6_le1 : z ^ 6 ≤ 1 := pow_le_one₀ hz0.le hz_hi.le
      have hx2_6 : x ^ 2 ≤ 1 + x ^ 6 := by
        nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
      have hx4_6 : x ^ 4 ≤ 1 + x ^ 6 := by
        nlinarith [sq_nonneg (x ^ 3 - x), sq_nonneg (x ^ 2 - 1), pow_nonneg (sq_nonneg x) 3]
      set mE := (1 / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
      rw [abs_le]
      constructor <;> nlinarith [le_abs_self mE, neg_abs_le mE,
        pow_nonneg hz0.le 6, mul_nonneg (pow_nonneg hz0.le 6) (sq_nonneg x),
        mul_nonneg (pow_nonneg hz0.le 12) (sq_nonneg x),
        mul_nonneg (pow_nonneg hz0.le 12) (pow_nonneg (sq_nonneg x) 2),
        pow_le_one₀ hz0.le hz_hi.le (n := 12)]
    rw [abs_mul]
    have hmul := mul_le_mul hm_hi hpsi_hi (abs_nonneg _) (by positivity)
    have hsq_div : ε * (1 / √ε) = √ε := by
      have hs0 : √ε ≠ 0 := (Real.sqrt_pos.2 hε0).ne'
      have hsq2 : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
      field_simp [hs0]; linarith
    have hexp_r : 96 * ε * (1 / √ε + 6 * (1 + x ^ 6))
        = 96 * (ε * (1 / √ε)) + 576 * ε * (1 + x ^ 6) := by ring
    rw [hexp_r, hsq_div] at hmul
    have hx6_nn : 0 ≤ x ^ 6 := Even.pow_nonneg (by decide) x
    have hε_x6 : ε * (1 + x ^ 6) ≤ √ε * (1 + x ^ 6) :=
      mul_le_mul_of_nonneg_right hε_le_sq (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  unfold bdryStep1
  have hsub := abs_sub_le (2 * (1 - ε) ^ 6 * multM k (1 - ε) * psiTheta ((1 - ε) ^ 6) x) 0
    (2 * ε ^ 6 * multM k ε * psiTheta (ε ^ 6) x)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hx6_nn : 0 ≤ x ^ 6 := Even.pow_nonneg (by decide) x
  nlinarith [Real.sqrt_pos.2 hε0]

/-- Step-2 `[ε, 1 - ε]` boundary difference for mode `(k, ℓ)`. -/
def bdryStep2 (k l : ℕ) (ε x : ℝ) : ℝ :=
  2 * (1 - ε) ^ 6 * multQ k l (1 - ε) * chiTheta ((1 - ε) ^ 6) x
    - 2 * ε ^ 6 * multQ k l ε * chiTheta (ε ^ 6) x

/-- Uniform `O(√ε * (1 + x⁴))` bound on `bdryStep2` for `0 < ε ≤ 1 / 4`. -/
lemma abs_bdryStep2_le {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |bdryStep2 k l ε x| ≤ 4000000 * √ε * (1 + x ^ 4) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hkl_ge2 : (2 : ℝ) ≤ (l : ℝ) + 6 - (k : ℝ) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  -- Endpoint `z = ε`:
  have h_lo : |2 * ε ^ 6 * multQ k l ε * chiTheta (ε ^ 6) x| ≤ 16200 * √ε * (1 + x ^ 4) := by
    have hε6_half : ε ^ 6 ≤ 1 / 2 := by
      calc ε ^ 6 ≤ (1 / 4 : ℝ) ^ 6 := pow_le_pow_left₀ hε0.le hε4 6
        _ ≤ 1 / 2 := by norm_num
    have hc := abs_chiTheta_le_small (pow_nonneg hε0.le 6) hε6_half x
    have hq_le : |2 * ε ^ 6 * multQ k l ε| ≤ 9 * (1 / ε ^ l) := by
      unfold multQ multW
      have hrew : 2 * ε ^ 6 * (-ε ^ 6 * ((9 / ((l : ℝ) + 6 - (k : ℝ)))
            * ((1 / ε ^ (l + 12) - 1) / ((l : ℝ) + 12)
              - (1 / ε ^ (k + 6) - 1) / ((k : ℝ) + 6))))
          = -(18 / ((l : ℝ) + 6 - (k : ℝ)))
              * ((1 / ε ^ l - ε ^ 12) / ((l : ℝ) + 12)
                - (ε ^ (6 - k) - ε ^ 12) / ((k : ℝ) + 6)) := by
        rcases hk with rfl | rfl <;>
          (norm_num; rw [pow_add ε l 12]; field_simp [hε0.ne',
            show ((l : ℝ) + 12) ≠ 0 by positivity]; ring)
      rw [hrew, abs_mul, abs_neg, abs_of_pos (div_pos (by norm_num) (by linarith))]
      have h18 : 18 / ((l : ℝ) + 6 - (k : ℝ)) ≤ 9 := by
        rw [div_le_iff₀ (by linarith)]; linarith
      have hεl_ge1 : 1 ≤ 1 / ε ^ l :=
        one_le_one_div (pow_pos hε0 l) (pow_le_one₀ hε0.le (by linarith))
      have ht1 : |(1 / ε ^ l - ε ^ 12) / ((l : ℝ) + 12)| ≤ (1 / 12) * (1 / ε ^ l) := by
        have hpos : 0 ≤ 1 / ε ^ l - ε ^ 12 := by
          linarith [pow_le_one₀ hε0.le (by linarith : ε ≤ 1) (n := 12)]
        have hl12 : (12 : ℝ) ≤ (l : ℝ) + 12 := by linarith [Nat.cast_nonneg (α := ℝ) l]
        rw [abs_div, abs_of_nonneg hpos, abs_of_pos (by linarith)]
        calc (1 / ε ^ l - ε ^ 12) / ((l : ℝ) + 12)
            ≤ (1 / ε ^ l) / ((l : ℝ) + 12) :=
              div_le_div_of_nonneg_right (by linarith [pow_pos hε0 12]) (by linarith)
          _ ≤ (1 / ε ^ l) / 12 :=
              div_le_div_of_nonneg_left (by positivity) (by norm_num) hl12
          _ = (1 / 12) * (1 / ε ^ l) := by ring
      have ht2 : |(ε ^ (6 - k) - ε ^ 12) / ((k : ℝ) + 6)| ≤ (1 / 6) * (1 / ε ^ l) := by
        have hnum : |ε ^ (6 - k) - ε ^ 12| ≤ 1 := by
          have hp1 : 0 ≤ ε ^ (6 - k) ∧ ε ^ (6 - k) ≤ 1 :=
            ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le (by linarith)⟩
          have hp2 : 0 ≤ ε ^ 12 ∧ ε ^ 12 ≤ 1 :=
            ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le (by linarith)⟩
          rw [abs_le]; constructor <;> linarith
        have hk6_ge : (6 : ℝ) ≤ (k : ℝ) + 6 := by linarith [Nat.cast_nonneg (α := ℝ) k]
        have hk6_pos : (0 : ℝ) < (k : ℝ) + 6 := by linarith
        rw [abs_div, abs_of_pos hk6_pos]
        calc |ε ^ (6 - k) - ε ^ 12| / ((k : ℝ) + 6)
            ≤ 1 / 6 := div_le_div₀ zero_le_one hnum (by norm_num) hk6_ge
          _ ≤ (1 / 6) * (1 / ε ^ l) := le_mul_of_one_le_right (by norm_num) hεl_ge1
      have hsub := abs_sub_le ((1 / ε ^ l - ε ^ 12) / ((l : ℝ) + 12)) 0
        ((ε ^ (6 - k) - ε ^ 12) / ((k : ℝ) + 6))
      rw [sub_zero, zero_sub, abs_neg] at hsub
      have hsum_le : |(1 / ε ^ l - ε ^ 12) / ((l : ℝ) + 12)
          - (ε ^ (6 - k) - ε ^ 12) / ((k : ℝ) + 6)| ≤ 1 / ε ^ l := by linarith
      exact mul_le_mul h18 hsum_le (abs_nonneg _) (by norm_num)
    rw [abs_mul]
    calc |2 * ε ^ 6 * multQ k l ε| * |chiTheta (ε ^ 6) x|
        ≤ (9 * (1 / ε ^ l)) * (1800 * (ε ^ 6) ^ 2 * (1 + x ^ 4)) :=
          mul_le_mul hq_le hc (abs_nonneg _) (by positivity)
      _ = 16200 * ε ^ (12 - l) * (1 + x ^ 4) := by
          rcases hl with rfl | rfl | rfl | rfl | rfl
          · norm_num; ring
          · norm_num; field_simp [hε0.ne']; ring
          · norm_num; field_simp [hε0.ne']; ring
          · norm_num; field_simp [hε0.ne']; ring
          · norm_num; field_simp [hε0.ne']; ring
      _ ≤ 16200 * √ε * (1 + x ^ 4) := by
          have hp_le : ε ^ (12 - l) ≤ ε := by
            rcases hl with rfl | rfl | rfl | rfl | rfl <;>
              (norm_num; exact pow_le_of_le_one hε0.le (by linarith) (by decide))
          have h1 : 16200 * ε ^ (12 - l) ≤ 16200 * √ε := by linarith
          exact mul_le_mul_of_nonneg_right h1 (by positivity)
  -- Endpoint `z = 1 - ε`:
  have h_hi : |2 * (1 - ε) ^ 6 * multQ k l (1 - ε) * chiTheta ((1 - ε) ^ 6) x|
      ≤ 3600000 * √ε * (1 + x ^ 4) := by
    set z := 1 - ε
    have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
    have hz_hi : z < 1 := by dsimp only [z]; linarith
    have hz0 : 0 < z := by linarith
    let fW (t : ℝ) : ℝ := (9 / ((l : ℝ) + 6 - (k : ℝ)))
      * ((1 - t ^ (l + 12)) / ((l : ℝ) + 12)
        - (t ^ (l + 6 - k) - t ^ (l + 12)) / ((k : ℝ) + 6))
    let fW' (t : ℝ) : ℝ := (9 / ((l : ℝ) + 6 - (k : ℝ)))
      * (-t ^ (l + 11)
        - (((l + 6 - k : ℕ) : ℝ) * t ^ (l + 5 - k) - ((l + 12 : ℕ) : ℝ) * t ^ (l + 11))
            / ((k : ℝ) + 6))
    let fW'' (t : ℝ) : ℝ := (9 / ((l : ℝ) + 6 - (k : ℝ)))
      * (-((l + 11 : ℕ) : ℝ) * t ^ (l + 10)
        - (((l + 6 - k : ℕ) : ℝ) * ((l + 5 - k : ℕ) : ℝ) * t ^ (l + 4 - k)
            - ((l + 12 : ℕ) : ℝ) * ((l + 11 : ℕ) : ℝ) * t ^ (l + 10))
            / ((k : ℝ) + 6))
    have hfW_bound : |fW z| ≤ 500 * ε ^ 2 := by
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [← h1z]
      refine abs_le_sq_one_sub_of_deriv2 (f := fW) (f' := fW') (f'' := fW'')
        (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi.le
      · dsimp only [fW]; simp
      · dsimp only [fW']
        rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
      · intro t _
        dsimp only [fW, fW']
        exact ((hda_sub ((hda_sub (hda_const 1 t) (hda_pow (l + 12) t)).div_const ((l : ℝ) + 12))
          ((hda_sub (hda_pow (l + 6 - k) t) (hda_pow (l + 12) t)).div_const
            ((k : ℝ) + 6))).const_mul (9 / ((l : ℝ) + 6 - (k : ℝ)))).congr_deriv
          (by rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
            (norm_num; ring))
      · intro t _
        dsimp only [fW', fW'']
        exact ((hda_sub (hda_neg (hda_pow (l + 11) t))
          ((hda_sub ((hda_pow (l + 5 - k) t).const_mul ((l + 6 - k : ℕ) : ℝ))
            ((hda_pow (l + 11) t).const_mul ((l + 12 : ℕ) : ℝ))).div_const
            ((k : ℝ) + 6))).const_mul (9 / ((l : ℝ) + 6 - (k : ℝ)))).congr_deriv
          (by rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
            (norm_num; ring))
      · intro t ht
        have ht0 : 0 ≤ t := by linarith [ht.1]
        have ht1 : t ≤ 1 := ht.2
        have hp_a : 0 ≤ t ^ (l + 10) ∧ t ^ (l + 10) ≤ 1 :=
          ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
        have hp_b : 0 ≤ t ^ (l + 4 - k) ∧ t ^ (l + 4 - k) ≤ 1 :=
          ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
        rw [abs_le]
        dsimp only [fW'']
        rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
        all_goals
          simp only [Nat.reduceAdd, Nat.reduceSub] at hp_a hp_b
          norm_num
          constructor <;> linarith
    have hq_hi : |2 * z ^ 6 * multQ k l z| ≤ 256000 * ε ^ 2 := by
      have hrew : 2 * z ^ 6 * multQ k l z = -(2 / z ^ l) * fW z := by
        dsimp only [multQ, multW, fW]
        rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
          (norm_num; field_simp [hz0.ne'])
      rw [hrew, abs_mul, abs_neg, abs_of_pos (by positivity)]
      have hzl : (1 / 256 : ℝ) ≤ z ^ l := by
        rcases hl with rfl | rfl | rfl | rfl | rfl
        · norm_num
        · calc (1 / 256 : ℝ) ≤ (1 / 2 : ℝ) ^ 2 := by norm_num
            _ ≤ z ^ 2 := pow_le_pow_left₀ (by norm_num) hz_lo 2
        · calc (1 / 256 : ℝ) ≤ (1 / 2 : ℝ) ^ 4 := by norm_num
            _ ≤ z ^ 4 := pow_le_pow_left₀ (by norm_num) hz_lo 4
        · calc (1 / 256 : ℝ) ≤ (1 / 2 : ℝ) ^ 6 := by norm_num
            _ ≤ z ^ 6 := pow_le_pow_left₀ (by norm_num) hz_lo 6
        · calc (1 / 256 : ℝ) = (1 / 2 : ℝ) ^ 8 := by norm_num
            _ ≤ z ^ 8 := pow_le_pow_left₀ (by norm_num) hz_lo 8
      have h2zl : 2 / z ^ l ≤ 512 := by
        rw [div_le_iff₀ (pow_pos hz0 l)]; linarith
      calc (2 / z ^ l) * |fW z| ≤ 512 * (500 * ε ^ 2) :=
            mul_le_mul h2zl hfW_bound (abs_nonneg _) (by norm_num)
        _ = 256000 * ε ^ 2 := by ring
    have h1z6_ge : ε ≤ 1 - z ^ 6 := by
      have hfac : 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
      have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
        have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by positivity
        linarith
      have h1z : 1 - z = ε := by dsimp only [z]; ring
      rw [hfac, h1z]
      exact le_mul_of_one_le_right hε0.le hsum
    have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0.le hz_hi (by decide)
    have hchi_hi : |chiTheta (z ^ 6) x| ≤ (14 / √ε ^ 3) * (1 + x ^ 4) := by
      have hc := abs_chiTheta_le_rough (pow_nonneg hz0.le 6) hz6_lt1 x
      have hs3_le : 7 / √(1 - z ^ 6) ^ 3 ≤ 7 / √ε ^ 3 := by
        refine div_le_div_of_nonneg_left (by norm_num) (pow_pos (Real.sqrt_pos.2 hε0) 3)
          (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z6_ge) 3)
      obtain ⟨_, hx2, _⟩ := abs_pow_le_one_add_four x
      have h2_le : 1 + x ^ 2 ≤ 2 * (1 + x ^ 4) := by
        have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
        linarith
      calc |chiTheta (z ^ 6) x|
          ≤ (7 / √(1 - z ^ 6) ^ 3) * (1 + x ^ 2) := hc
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
    calc |2 * z ^ 6 * multQ k l z| * |chiTheta (z ^ 6) x|
        ≤ (256000 * ε ^ 2) * ((14 / √ε ^ 3) * (1 + x ^ 4)) := hmul
      _ = 256000 * (ε ^ 2 * (14 / √ε ^ 3)) * (1 + x ^ 4) := by ring
      _ = 3584000 * √ε * (1 + x ^ 4) := by rw [hε2_div]; ring
      _ ≤ 3600000 * √ε * (1 + x ^ 4) := by
          nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) hx4_nn]
  unfold bdryStep2
  have hsub := abs_sub_le (2 * (1 - ε) ^ 6 * multQ k l (1 - ε) * chiTheta ((1 - ε) ^ 6) x) 0
    (2 * ε ^ 6 * multQ k l ε * chiTheta (ε ^ 6) x)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hx4_nn : 0 ≤ x ^ 4 := Even.pow_nonneg (by decide) x
  nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) hx4_nn]

/-! ### Section 4: Lagrange-adjoint singularity cancellation and 256-cell kernel envelopes -/

private lemma cGauss_half_le :
    cGauss / 2 ≤ (nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)) := by
  have hc := cGauss_lt; unfold nearGaussScale8 at hc ⊢; linarith

private lemma iInt_Icc {f : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (hf : ContinuousOn f (Set.Icc a b)) :
    IntervalIntegrable f MeasureTheory.volume a b :=
  hf.intervalIntegrable_of_Icc hab

private lemma ediv_le_div (a : Int) {b : Int} (hb : 0 < b) :
    ((a / b : Int) : ℝ) ≤ (a : ℝ) / (b : ℝ) := by
  have hbR : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb
  rw [le_div_iff₀ hbR]
  exact_mod_cast Int.ediv_mul_le a hb.ne'

private lemma div_le_intCeilDiv (a : Int) {b : Int} (hb : 0 < b) :
    (a : ℝ) / (b : ℝ) ≤ (intCeilDiv a b : ℝ) := by
  have hbR : (0 : ℝ) < (b : ℝ) := by exact_mod_cast hb
  rw [div_le_iff₀ hbR]
  unfold intCeilDiv
  have hdiv : (a + b - 1) / b * b + (a + b - 1) % b = a + b - 1 :=
    Int.ediv_mul_add_emod (a + b - 1) b
  have hmod : (a + b - 1) % b < b := Int.emod_lt_of_pos (a + b - 1) hb
  have hle : a ≤ (a + b - 1) / b * b := by omega
  exact_mod_cast hle

private lemma sumIntRange_eq_sum (f : ℕ → Int) : ∀ n : ℕ,
    (sumIntRange f n : ℝ) = ∑ i ∈ Finset.range n, (f i : ℝ)
  | 0 => by simp [sumIntRange]
  | n + 1 => by simp [sumIntRange, Finset.sum_range_succ, sumIntRange_eq_sum f n]

private lemma integral_zKnot_range {g : ℝ → ℝ} {m n : ℕ} (hmn : m ≤ n)
    (hcont : ContinuousOn g (Set.Icc (zKnot m) (zKnot n))) :
    ∫ z in (zKnot m)..(zKnot n), g z
      = ∑ j ∈ Finset.range (n - m), ∫ z in (zKnot (m + j))..(zKnot (m + j + 1)), g z := by
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hmn
  clear hmn
  simp only [Nat.add_sub_cancel_left]
  induction d with
  | zero => simp
  | succ d ih =>
    have h1 : zKnot m ≤ zKnot (m + d) := zKnot_mono (Nat.le_add_right m d)
    have h2 : zKnot (m + d) ≤ zKnot (m + (d + 1)) := zKnot_mono (by omega)
    have hsub1 : Set.Icc (zKnot m) (zKnot (m + d)) ⊆ Set.Icc (zKnot m) (zKnot (m + (d + 1))) :=
      fun _ ht ↦ ⟨ht.1, ht.2.trans h2⟩
    have hsub2 : Set.Icc (zKnot (m + d)) (zKnot (m + (d + 1)))
        ⊆ Set.Icc (zKnot m) (zKnot (m + (d + 1))) :=
      fun _ ht ↦ ⟨h1.trans ht.1, ht.2⟩
    rw [Finset.sum_range_succ, ← ih (hcont.mono hsub1),
      ← intervalIntegral.integral_add_adjacent_intervals
        ((hcont.mono hsub1).intervalIntegrable_of_Icc h1)
        ((hcont.mono hsub2).intervalIntegrable_of_Icc h2)]
    rfl

private lemma integral_nonneg_le_of_subinterval {g : ℝ → ℝ} {a a' b : ℝ}
    (haa' : a ≤ a') (ha'b : a' ≤ b)
    (hcont : ContinuousOn g (Set.Icc a b))
    (hnn : ∀ z ∈ Set.Icc a b, 0 ≤ g z) :
    ∫ z in a'..b, g z ≤ ∫ z in a..b, g z := by
  have hab : a ≤ b := haa'.trans ha'b
  have hsub1 : Set.Icc a a' ⊆ Set.Icc a b := fun _ ht ↦ ⟨ht.1, ht.2.trans ha'b⟩
  have hsub2 : Set.Icc a' b ⊆ Set.Icc a b := fun _ ht ↦ ⟨haa'.trans ht.1, ht.2⟩
  rw [← intervalIntegral.integral_add_adjacent_intervals
    ((hcont.mono hsub1).intervalIntegrable_of_Icc haa')
    ((hcont.mono hsub2).intervalIntegrable_of_Icc ha'b)]
  have h0 : 0 ≤ ∫ z in a..a', g z := by
    rw [intervalIntegral.integral_of_le haa']
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hnn z ⟨hz.1.le, hz.2.trans ha'b⟩
  linarith

private lemma monom_mem_Icc (c : ℝ) (p : ℕ) {a u b : ℝ}
    (ha0 : 0 ≤ a) (hau : a ≤ u) (hub : u ≤ b) :
    min (c * a ^ p) (c * b ^ p) ≤ c * u ^ p ∧ c * u ^ p ≤ max (c * a ^ p) (c * b ^ p) := by
  have hp1 : a ^ p ≤ u ^ p := pow_le_pow_left₀ ha0 hau p
  have hp2 : u ^ p ≤ b ^ p := pow_le_pow_left₀ (ha0.trans hau) hub p
  rcases le_total 0 c with hc | hc
  · exact ⟨(min_le_left _ _).trans (mul_le_mul_of_nonneg_left hp1 hc),
      (mul_le_mul_of_nonneg_left hp2 hc).trans (le_max_right _ _)⟩
  · exact ⟨(min_le_right _ _).trans (mul_le_mul_of_nonpos_left hp2 hc),
      (mul_le_mul_of_nonpos_left hp1 hc).trans (le_max_left _ _)⟩

/-- Compact-`z` two-step Ornstein–Uhlenbeck kernel `g_{k,ℓ}^{(ε)}(x)` on `[ε, 1 - ε]`. -/
def kernelJ (k l : ℕ) (ε x : ℝ) : ℝ :=
  (cGauss / 2) * ∫ z in ε..(1 - ε), 6 * z ^ 5 * multQ k l z * chiTheta'' (z ^ 6) x

/-- Polynomial numerator `z² · z¹² · multQ k l z` (degree `20`, vanishing twice at `z = 1`). -/
def pbA (k l : ℕ) (z : ℝ) : ℝ :=
  let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12));
  let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6));
  let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6));
  0 - (c1 * z ^ (8 - l) + c2 * z ^ (14 - k) + c3 * z ^ 20)

/-- Companion boundary polynomial for Lagrange-adjoint IBP (vanishing to order `2` at `z = 1`). -/
def pbPoly (k l : ℕ) (z : ℝ) : ℝ :=
  let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12));
  let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6));
  let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6));
  c1 * ((-((l : ℝ) + 6)) * z ^ (8 - l) + ((l : ℝ) + 3) * z ^ (14 - l))
    + c2 * ((-(k : ℝ)) * z ^ (14 - k) + ((k : ℝ) - 3) * z ^ (20 - k))
    + c3 * (6 * z ^ 20 - 9 * z ^ 26)

/-- Combined two-step Lagrange-adjoint boundary primitive in `z ∈ (0, 1)`. -/
def lagrangeComb (k l : ℕ) (δ x z : ℝ) : ℝ :=
  (1 / √(1 - z ^ 6) ^ 3)
    * (2 * (z ^ 6 * x ^ 2 / (1 - z ^ 6))
        * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) * (pbA k l z / z ^ 2)
      - (2 / 3) * (Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) - δ)
        * (pbPoly k l z / z ^ 2))

private lemma pbA_div_sq {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : z ≠ 0) :
    pbA k l z / z ^ 2 = z ^ 12 * multQ k l z := by
  unfold pbA multQ multW
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
    (norm_num; field_simp [hz0]; ring)

private lemma z3_mul_nearGaussK6z5 {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) {z : ℝ} (hz0 : z ≠ 0) :
    z ^ 3 * nearGaussK6z5 k l z
      = (6 / 13440 : ℝ) * (((nearGaussKCoeffs k l).1 : ℝ) * z ^ (8 - l)
          + ((nearGaussKCoeffs k l).2.1 : ℝ) * z ^ (14 - k)
          + ((nearGaussKCoeffs k l).2.2 : ℝ) * z ^ 20) := by
  unfold nearGaussK6z5
  rcases hl with rfl | rfl | rfl | rfl | rfl <;> rcases hk with rfl | rfl <;>
    (dsimp only [nearGaussKCoeffs]; norm_num; field_simp [hz0])

/-- Exact `z`-derivative of `lagrangeComb k l δ x` eliminating `(1 - z⁶)^{-5/2}`. -/
lemma hasDerivAt_lagrangeComb {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    (δ x : ℝ) {z : ℝ} (hz0 : 0 < z) (hz1 : z < 1) :
    HasDerivAt (lagrangeComb k l δ x)
      (-6 * z ^ 5 * multQ k l z * z ^ 6
          * (h4Hermite (z ^ 6 * x ^ 2 / (1 - z ^ 6)) - 3 * δ) / √(1 - z ^ 6) ^ 5
        - (nearGaussK6z5 k l z / √(1 - z ^ 6))
            * (Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) - δ)) z := by
  have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0.le hz1 (by decide)
  have h1z : 0 < 1 - z ^ 6 := sub_pos.2 hz6_lt1
  have hs_pos : 0 < √(1 - z ^ 6) := Real.sqrt_pos.2 h1z
  obtain ⟨hs2, hs3, _, hs5, hs6, _, _⟩ := sqrt_pows h1z.le
  -- 1. Derivative of `1 / √(1 - w^6)^3`:
  have hd_s3 : HasDerivAt (fun w : ℝ ↦ 1 / √(1 - w ^ 6) ^ 3)
      (9 * z ^ 5 / √(1 - z ^ 6) ^ 5) z := by
    have hd_th : HasDerivAt (fun t : ℝ ↦ 1 / √(1 - t) ^ 3)
        (3 / (2 * √(1 - z ^ 6) ^ 5)) (z ^ 6) := by
      have hd1 : HasDerivAt (fun t : ℝ ↦ 1 - t) (-1) (z ^ 6) :=
        (hda_sub (hda_const 1 (z ^ 6)) (hda_id (z ^ 6))).congr_deriv (by ring)
      have hp3 := (hd1.sqrt h1z.ne').pow 3
      refine ((hda_const 1 (z ^ 6)).div hp3 (pow_ne_zero 3 hs_pos.ne')).congr_deriv ?_
      simp only [Pi.pow_apply, zero_mul, zero_sub, one_mul]
      rw [show (3 - 1 : ℕ) = 2 from rfl,
        show (√(1 - z ^ 6) ^ 3) ^ 2 = √(1 - z ^ 6) ^ 6 by ring, hs2, hs5, hs6]
      push_cast
      field_simp [hs_pos.ne', h1z.ne']
    exact (hda_comp_pow6 hd_th).congr_deriv (by ring)
  -- 2. Derivative of `u(w) = w^6 x^2 / (1 - w^6)` and `exp(-u(w)/2)`:
  have hd_u : HasDerivAt (fun w : ℝ ↦ w ^ 6 * x ^ 2 / (1 - w ^ 6))
      (6 * z ^ 5 * x ^ 2 / (1 - z ^ 6) ^ 2) z := by
    have hn : HasDerivAt (fun w : ℝ ↦ w ^ 6 * x ^ 2) (6 * z ^ 5 * x ^ 2) z :=
      ((hda_pow 6 z).mul_const (x ^ 2)).congr_deriv (by push_cast; ring)
    have hd : HasDerivAt (fun w : ℝ ↦ 1 - w ^ 6) (-6 * z ^ 5) z :=
      (hda_sub (hda_const 1 z) (hda_pow 6 z)).congr_deriv (by push_cast; ring)
    exact (hda_div hn hd h1z.ne').congr_deriv (by field_simp [h1z.ne']; ring)
  have hd_e : HasDerivAt (fun w : ℝ ↦ Real.exp (-(w ^ 6 * x ^ 2) / (2 * (1 - w ^ 6))))
      (-(3 * z ^ 5 * x ^ 2 / (1 - z ^ 6) ^ 2)
        * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))) z := by
    have hq : HasDerivAt (fun w : ℝ ↦ -(w ^ 6 * x ^ 2) / (2 * (1 - w ^ 6)))
        (-(3 * z ^ 5 * x ^ 2 / (1 - z ^ 6) ^ 2)) z := by
      have hn : HasDerivAt (fun w : ℝ ↦ -(w ^ 6 * x ^ 2)) (-(6 * z ^ 5 * x ^ 2)) z :=
        (hda_neg ((hda_pow 6 z).mul_const (x ^ 2))).congr_deriv (by push_cast; ring)
      have hd : HasDerivAt (fun w : ℝ ↦ 2 * (1 - w ^ 6)) (-12 * z ^ 5) z :=
        ((hda_sub (hda_const 1 z) (hda_pow 6 z)).const_mul 2).congr_deriv (by push_cast; ring)
      exact (hda_div hn hd (by positivity)).congr_deriv (by field_simp [h1z.ne']; ring)
    exact hq.exp.congr_deriv (by ring)
  -- 3. Derivatives of `pbA k l w / w^2` and `pbPoly k l w / w^2`:
  set c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12))
  set c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6))
  set c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6))
  let pbA' : ℝ := -(c1 * ((8 - l : ℕ) : ℝ) * z ^ (8 - l - 1)
    + c2 * ((14 - k : ℕ) : ℝ) * z ^ (14 - k - 1) + c3 * 20 * z ^ 19)
  have hd_pbA : HasDerivAt (pbA k l) pbA' z := by
    unfold pbA
    exact (hda_sub (hda_const 0 z) (hda_add (hda_add
      ((hda_pow (8 - l) z).const_mul c1)
      ((hda_pow (14 - k) z).const_mul c2))
      ((hda_pow 20 z).const_mul c3))).congr_deriv
      (by dsimp only [pbA', c1, c2, c3]; push_cast; ring)
  let pbPoly' : ℝ :=
    c1 * ((-((l : ℝ) + 6)) * ((8 - l : ℕ) : ℝ) * z ^ (8 - l - 1)
      + ((l : ℝ) + 3) * ((14 - l : ℕ) : ℝ) * z ^ (14 - l - 1))
    + c2 * ((-(k : ℝ)) * ((14 - k : ℕ) : ℝ) * z ^ (14 - k - 1)
      + ((k : ℝ) - 3) * ((20 - k : ℕ) : ℝ) * z ^ (20 - k - 1))
    + c3 * (6 * 20 * z ^ 19 - 9 * 26 * z ^ 25)
  have hd_pbPoly : HasDerivAt (pbPoly k l) pbPoly' z := by
    unfold pbPoly
    have hp1 := (hda_add ((hda_pow (8 - l) z).const_mul (-((l : ℝ) + 6)))
      ((hda_pow (14 - l) z).const_mul ((l : ℝ) + 3))).const_mul c1
    have hp2 := (hda_add ((hda_pow (14 - k) z).const_mul (-(k : ℝ)))
      ((hda_pow (20 - k) z).const_mul ((k : ℝ) - 3))).const_mul c2
    have hp3 := (hda_sub ((hda_pow 20 z).const_mul 6)
      ((hda_pow 26 z).const_mul 9)).const_mul c3
    exact (hda_add (hda_add hp1 hp2) hp3).congr_deriv
      (by dsimp only [pbPoly', c1, c2, c3]; push_cast; ring)
  have hd_z2 : HasDerivAt (fun w : ℝ ↦ w ^ 2) (2 * z) z :=
    (hda_pow 2 z).congr_deriv (by push_cast; ring)
  have hd_qA := hda_div hd_pbA hd_z2 (pow_ne_zero 2 hz0.ne')
  have hd_qB := hda_div hd_pbPoly hd_z2 (pow_ne_zero 2 hz0.ne')
  -- 4. Combine and clear denominators once before case-splitting on `(k, l)`:
  unfold lagrangeComb
  have hd_t1 := hda_mul (hda_mul (hd_u.const_mul 2) hd_e) hd_qA
  have hd_t2 := hda_mul ((hda_sub hd_e (hda_const δ z)).const_mul (2 / 3)) hd_qB
  refine (hda_mul hd_s3 (hda_sub hd_t1 hd_t2)).congr_deriv ?_
  unfold h4Hermite
  have hexp_eq : Real.exp (-(z ^ 6 * x ^ 2 / (1 - z ^ 6)) / 2)
      = Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) := by
    congr 1; field_simp [h1z.ne']
  have hQ_eq : multQ k l z = pbA k l z / z ^ 14 := by
    have h1 := pbA_div_sq hk hl hz0.ne'
    field_simp [hz0.ne'] at h1 ⊢
    linarith
  have hK_eq : nearGaussK6z5 k l z
      = (6 / 13440 : ℝ) * (((nearGaussKCoeffs k l).1 : ℝ) * z ^ (8 - l)
          + ((nearGaussKCoeffs k l).2.1 : ℝ) * z ^ (14 - k)
          + ((nearGaussKCoeffs k l).2.2 : ℝ) * z ^ 20) / z ^ 3 := by
    have h1 := z3_mul_nearGaussK6z5 hk hl hz0.ne'
    field_simp [hz0.ne'] at h1 ⊢
    linarith
  rw [hexp_eq, hQ_eq, hK_eq, hs3, hs5]
  set E := Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
  field_simp [hz0.ne', h1z.ne', hs_pos.ne']
  dsimp only [pbA', pbPoly', c1, c2, c3]
  unfold pbA pbPoly
  rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
    (dsimp only [nearGaussKCoeffs]; norm_num; ring)

private lemma abs_pbA_hi {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |pbA k l (1 - ε)| ≤ 200 * ε ^ 2 := by
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z ≤ 1 := by dsimp only [z]; linarith
  have h1z : 1 - z = ε := by dsimp only [z]; ring
  rw [← h1z]
  let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12))
  let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6))
  let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6))
  let f1 (t : ℝ) : ℝ := -(c1 * ((8 - l : ℕ) : ℝ) * t ^ (8 - l - 1)
    + c2 * ((14 - k : ℕ) : ℝ) * t ^ (14 - k - 1) + c3 * 20 * t ^ 19)
  let f2 (t : ℝ) : ℝ := -(c1 * ((8 - l : ℕ) : ℝ) * ((7 - l : ℕ) : ℝ) * t ^ (6 - l)
    + c2 * ((14 - k : ℕ) : ℝ) * ((13 - k : ℕ) : ℝ) * t ^ (12 - k) + c3 * 380 * t ^ 18)
  refine abs_le_sq_one_sub_of_deriv2 (f := pbA k l) (f' := f1) (f'' := f2)
    (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi
  · unfold pbA; rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  · dsimp only [f1, c1, c2, c3]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  · intro t _
    unfold pbA; dsimp only [f1, c1, c2, c3]
    exact (hda_sub (hda_const 0 t) (hda_add (hda_add
      ((hda_pow (8 - l) t).const_mul c1)
      ((hda_pow (14 - k) t).const_mul c2))
      ((hda_pow 20 t).const_mul c3))).congr_deriv (by dsimp only [c1, c2, c3]; push_cast; ring)
  · intro t _
    dsimp only [f1, f2, c1, c2, c3]
    exact (hda_neg (hda_add (hda_add
      ((hda_pow (8 - l - 1) t).const_mul (c1 * ((8 - l : ℕ) : ℝ)))
      ((hda_pow (14 - k - 1) t).const_mul (c2 * ((14 - k : ℕ) : ℝ))))
      ((hda_pow 19 t).const_mul (c3 * 20)))).congr_deriv
      (by dsimp only [c1, c2, c3]; rcases hk with rfl | rfl <;>
        rcases hl with rfl | rfl | rfl | rfl | rfl <;> (norm_num; ring))
  · intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1]
    have ht1 : t ≤ 1 := ht.2
    have p1 : 0 ≤ t ^ (6 - l) ∧ t ^ (6 - l) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p2 : 0 ≤ t ^ (12 - k) ∧ t ^ (12 - k) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p3 : 0 ≤ t ^ 18 ∧ t ^ 18 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    rw [abs_le]
    dsimp only [f2, c1, c2, c3]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2; norm_num; constructor <;> linarith

private lemma abs_pbPoly_hi {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |pbPoly k l (1 - ε)| ≤ 1500 * ε ^ 2 := by
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z ≤ 1 := by dsimp only [z]; linarith
  have h1z : 1 - z = ε := by dsimp only [z]; ring
  rw [← h1z]
  let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12))
  let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6))
  let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6))
  let f1 (t : ℝ) : ℝ :=
    c1 * ((-((l : ℝ) + 6)) * ((8 - l : ℕ) : ℝ) * t ^ (8 - l - 1)
      + ((l : ℝ) + 3) * ((14 - l : ℕ) : ℝ) * t ^ (14 - l - 1))
    + c2 * ((-(k : ℝ)) * ((14 - k : ℕ) : ℝ) * t ^ (14 - k - 1)
      + ((k : ℝ) - 3) * ((20 - k : ℕ) : ℝ) * t ^ (20 - k - 1))
    + c3 * (120 * t ^ 19 - 234 * t ^ 25)
  let f2 (t : ℝ) : ℝ :=
    c1 * ((-((l : ℝ) + 6)) * ((8 - l : ℕ) : ℝ) * ((7 - l : ℕ) : ℝ) * t ^ (6 - l)
      + ((l : ℝ) + 3) * ((14 - l : ℕ) : ℝ) * ((13 - l : ℕ) : ℝ) * t ^ (12 - l))
    + c2 * ((-(k : ℝ)) * ((14 - k : ℕ) : ℝ) * ((13 - k : ℕ) : ℝ) * t ^ (12 - k)
      + ((k : ℝ) - 3) * ((20 - k : ℕ) : ℝ) * ((19 - k : ℕ) : ℝ) * t ^ (18 - k))
    + c3 * (2280 * t ^ 18 - 5850 * t ^ 24)
  refine abs_le_sq_one_sub_of_deriv2 (f := pbPoly k l) (f' := f1) (f'' := f2)
    (by norm_num) ?_ ?_ ?_ ?_ (by fun_prop) ?_ hz_lo hz_hi
  · unfold pbPoly
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  · dsimp only [f1, c1, c2, c3]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;> norm_num
  · intro t _
    unfold pbPoly; dsimp only [f1, c1, c2, c3]
    have hp1 := (hda_add ((hda_pow (8 - l) t).const_mul (-((l : ℝ) + 6)))
      ((hda_pow (14 - l) t).const_mul ((l : ℝ) + 3))).const_mul c1
    have hp2 := (hda_add ((hda_pow (14 - k) t).const_mul (-(k : ℝ)))
      ((hda_pow (20 - k) t).const_mul ((k : ℝ) - 3))).const_mul c2
    have hp3 := (hda_sub ((hda_pow 20 t).const_mul 6)
      ((hda_pow 26 t).const_mul 9)).const_mul c3
    exact (hda_add (hda_add hp1 hp2) hp3).congr_deriv (by push_cast; ring)
  · intro t _
    dsimp only [f1, f2, c1, c2, c3]
    have hp1 := (hda_add
      ((hda_pow (8 - l - 1) t).const_mul ((-((l : ℝ) + 6)) * ((8 - l : ℕ) : ℝ)))
      ((hda_pow (14 - l - 1) t).const_mul (((l : ℝ) + 3) * ((14 - l : ℕ) : ℝ)))).const_mul c1
    have hp2 := (hda_add
      ((hda_pow (14 - k - 1) t).const_mul ((-(k : ℝ)) * ((14 - k : ℕ) : ℝ)))
      ((hda_pow (20 - k - 1) t).const_mul (((k : ℝ) - 3) * ((20 - k : ℕ) : ℝ)))).const_mul c2
    have hp3 := (hda_sub ((hda_pow 19 t).const_mul 120)
      ((hda_pow 25 t).const_mul 234)).const_mul c3
    exact (hda_add (hda_add hp1 hp2) hp3).congr_deriv
      (by rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl <;>
        (norm_num; ring))
  · intro t ht
    have ht0 : 0 ≤ t := by linarith [ht.1]
    have ht1 : t ≤ 1 := ht.2
    have p1 : 0 ≤ t ^ (6 - l) ∧ t ^ (6 - l) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p2 : 0 ≤ t ^ (12 - l) ∧ t ^ (12 - l) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p3 : 0 ≤ t ^ (12 - k) ∧ t ^ (12 - k) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p4 : 0 ≤ t ^ (18 - k) ∧ t ^ (18 - k) ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p5 : 0 ≤ t ^ 18 ∧ t ^ 18 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    have p6 : 0 ≤ t ^ 24 ∧ t ^ 24 ≤ 1 := ⟨pow_nonneg ht0 _, pow_le_one₀ ht0 ht1⟩
    rw [abs_le]
    dsimp only [f2, c1, c2, c3]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 p3 p4; norm_num; constructor <;> linarith

private lemma abs_lagrangeComb_hi {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |lagrangeComb k l (if l ≤ 5 then 0 else 1) x (1 - ε)| ≤ 7200 * √ε * (1 + x ^ 2) := by
  set δ : ℝ := if l ≤ 5 then 0 else 1
  set z := 1 - ε
  have hz_lo : 1 / 2 ≤ z := by dsimp only [z]; linarith
  have hz_hi : z < 1 := by dsimp only [z]; linarith
  have hz0 : 0 < z := by linarith
  have hz6_lt1 : z ^ 6 < 1 := pow_lt_one₀ hz0.le hz_hi (by decide)
  have h1z6_pos : 0 < 1 - z ^ 6 := sub_pos.2 hz6_lt1
  have h1z6_ge : ε ≤ 1 - z ^ 6 := by
    have hfac : 1 - z ^ 6 = (1 - z) * (1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5) := by ring
    have hsum : 1 ≤ 1 + z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by
      have : 0 ≤ z + z ^ 2 + z ^ 3 + z ^ 4 + z ^ 5 := by positivity
      linarith
    have h1z : 1 - z = ε := by dsimp only [z]; ring
    rw [hfac, h1z]; exact le_mul_of_one_le_right hε0.le hsum
  have hs3_le : 1 / √(1 - z ^ 6) ^ 3 ≤ 1 / √ε ^ 3 :=
    one_div_le_one_div_of_le (pow_pos (Real.sqrt_pos.2 hε0) 3)
      (pow_le_pow_left₀ (Real.sqrt_nonneg _) (Real.sqrt_le_sqrt h1z6_ge) 3)
  have hz2_ge : (1 / 4 : ℝ) ≤ z ^ 2 := by nlinarith
  have hqA : |pbA k l z / z ^ 2| ≤ 800 * ε ^ 2 := by
    rw [abs_div, abs_of_pos (pow_pos hz0 2), div_le_iff₀ (pow_pos hz0 2)]
    have hbA := abs_pbA_hi hk hl hε0 hε4
    have h1 : 800 * ε ^ 2 * (1 / 4 : ℝ) ≤ 800 * ε ^ 2 * z ^ 2 :=
      mul_le_mul_of_nonneg_left hz2_ge (by positivity)
    linarith
  have hqB : |pbPoly k l z / z ^ 2| ≤ 6000 * ε ^ 2 := by
    rw [abs_div, abs_of_pos (pow_pos hz0 2), div_le_iff₀ (pow_pos hz0 2)]
    have hbB := abs_pbPoly_hi hk hl hε0 hε4
    have h1 : 6000 * ε ^ 2 * (1 / 4 : ℝ) ≤ 6000 * ε ^ 2 * z ^ 2 :=
      mul_le_mul_of_nonneg_left hz2_ge (by positivity)
    linarith
  set u := z ^ 6 * x ^ 2 / (1 - z ^ 6)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have he_eq : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) = Real.exp (-u / 2) := by
    dsimp only [u]; congr 1; field_simp [h1z6_pos.ne']
  have hue_le : 2 * u * Real.exp (-u / 2) ≤ 4 := by linarith [mul_exp_neg_half_le hu0]
  have he_dlt : |Real.exp (-u / 2) - δ| ≤ 1 := by
    have he0 : 0 ≤ Real.exp (-u / 2) := (Real.exp_pos _).le
    have he1 : Real.exp (-u / 2) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    dsimp only [δ]; split_ifs <;> (rw [abs_le]; constructor <;> linarith)
  unfold lagrangeComb
  rw [show z ^ 6 * x ^ 2 / (1 - z ^ 6) = u from rfl, he_eq, abs_mul,
    abs_of_pos (one_div_pos.2 (pow_pos (Real.sqrt_pos.2 h1z6_pos) 3))]
  have ht1 : |2 * u * Real.exp (-u / 2) * (pbA k l z / z ^ 2)| ≤ 3200 * ε ^ 2 := by
    rw [abs_mul, abs_of_nonneg (by positivity)]
    calc 2 * u * Real.exp (-u / 2) * |pbA k l z / z ^ 2|
        ≤ 4 * (800 * ε ^ 2) := mul_le_mul hue_le hqA (abs_nonneg _) (by norm_num)
      _ = 3200 * ε ^ 2 := by ring
  have ht2 : |(2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly k l z / z ^ 2)| ≤ 4000 * ε ^ 2 := by
    rw [mul_assoc, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3), abs_mul]
    calc (2 / 3 : ℝ) * (|Real.exp (-u / 2) - δ| * |pbPoly k l z / z ^ 2|)
        ≤ (2 / 3) * (1 * (6000 * ε ^ 2)) :=
          mul_le_mul_of_nonneg_left
            (mul_le_mul he_dlt hqB (abs_nonneg _) zero_le_one) (by norm_num)
      _ = 4000 * ε ^ 2 := by ring
  have hsub := abs_sub_le (2 * u * Real.exp (-u / 2) * (pbA k l z / z ^ 2)) 0
    ((2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly k l z / z ^ 2))
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hnum_le : |2 * u * Real.exp (-u / 2) * (pbA k l z / z ^ 2)
      - (2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly k l z / z ^ 2)| ≤ 7200 * ε ^ 2 := by linarith
  have hε2_div : (1 / √ε ^ 3) * (7200 * ε ^ 2) = 7200 * √ε := by
    have hs0 : √ε ≠ 0 := (Real.sqrt_pos.2 hε0).ne'
    have hsq2 : √ε ^ 2 = ε := Real.sq_sqrt hε0.le
    have hε2 : ε ^ 2 = √ε ^ 4 := by
      calc ε ^ 2 = (√ε ^ 2) ^ 2 := by rw [hsq2]
        _ = √ε ^ 4 := by ring
    rw [hε2]; field_simp [hs0]
  calc (1 / √(1 - z ^ 6) ^ 3) * |2 * u * Real.exp (-u / 2) * (pbA k l z / z ^ 2)
          - (2 / 3) * (Real.exp (-u / 2) - δ) * (pbPoly k l z / z ^ 2)|
      ≤ (1 / √ε ^ 3) * (7200 * ε ^ 2) :=
        mul_le_mul hs3_le hnum_le (abs_nonneg _) (by positivity)
    _ = 7200 * √ε := hε2_div
    _ ≤ 7200 * √ε * (1 + x ^ 2) :=
        le_mul_of_one_le_right (by positivity) (by linarith [sq_nonneg x])

private lemma abs_lagrangeComb_lo_ht2_low {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 0)
      * (pbPoly k l ε / ε ^ 2)| ≤ 10 * √ε * (1 + x ^ 2) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε6 : (1 / 2 : ℝ) ≤ 1 - ε ^ 6 := by
    have : ε ^ 6 ≤ (1 / 4 : ℝ) ^ 6 := pow_le_pow_left₀ hε0.le hε4 6
    linarith [show (1 / 4 : ℝ) ^ 6 ≤ 1 / 2 by norm_num]
  have he_le1 : Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) ≤ 1 :=
    Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.2 (mul_nonneg (pow_nonneg hε0.le 6) (sq_nonneg x))) (by linarith))
  have h23e : (2 / 3 : ℝ) * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) ≤ 1 := by linarith
  rw [sub_zero, abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3),
    abs_of_pos (Real.exp_pos _)]
  have hε2_le : ε ^ 2 ≤ √ε := (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
  have hq_lo : |pbPoly k l ε / ε ^ 2| ≤ 10 * ε ^ 2 := by
    rcases hl with rfl | rfl | rfl
    · have hrew : pbPoly k 0 ε / ε ^ 2 = ε ^ 2 * (9 / ((6 - (k : ℝ)) * 12)
            * (-6 * ε ^ 4 + 3 * ε ^ 10)
          + (-9 / ((6 - (k : ℝ)) * ((k : ℝ) + 6)))
            * (-(k : ℝ) * ε ^ (10 - k) + ((k : ℝ) - 3) * ε ^ (16 - k))
          + (9 / (12 * ((k : ℝ) + 6))) * (6 * ε ^ 16 - 9 * ε ^ 22)) := by
        unfold pbPoly; rcases hk with rfl | rfl <;> (norm_num; field_simp [hε0.ne'])
      rw [hrew, abs_mul, abs_of_nonneg (sq_nonneg ε), mul_comm]
      refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg ε)
      have p1 := pow_le_one₀ hε0.le hε1 (n := 4)
      have p2 := pow_le_one₀ hε0.le hε1 (n := 10)
      have p3 := pow_le_one₀ hε0.le hε1 (n := 10 - k)
      have p4 := pow_le_one₀ hε0.le hε1 (n := 16 - k)
      have p5 := pow_le_one₀ hε0.le hε1 (n := 16)
      have p6 := pow_le_one₀ hε0.le hε1 (n := 22)
      have q1 := pow_nonneg hε0.le 4
      have q2 := pow_nonneg hε0.le 10
      have q3 := pow_nonneg hε0.le (10 - k)
      have q4 := pow_nonneg hε0.le (16 - k)
      have q5 := pow_nonneg hε0.le 16
      have q6 := pow_nonneg hε0.le 22
      rw [abs_le]
      rcases hk with rfl | rfl <;>
        (simp only [Nat.reduceSub] at p3 p4 q3 q4; norm_num; constructor <;> linarith)
    · have hrew : pbPoly k 2 ε / ε ^ 2 = ε ^ 2 * (9 / ((8 - (k : ℝ)) * 14)
            * (-8 * ε ^ 2 + 5 * ε ^ 8)
          + (-9 / ((8 - (k : ℝ)) * ((k : ℝ) + 6)))
            * (-(k : ℝ) * ε ^ (10 - k) + ((k : ℝ) - 3) * ε ^ (16 - k))
          + (9 / (14 * ((k : ℝ) + 6))) * (6 * ε ^ 16 - 9 * ε ^ 22)) := by
        unfold pbPoly; rcases hk with rfl | rfl <;> (norm_num; field_simp [hε0.ne'])
      rw [hrew, abs_mul, abs_of_nonneg (sq_nonneg ε), mul_comm]
      refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg ε)
      have p1 := pow_le_one₀ hε0.le hε1 (n := 2)
      have p2 := pow_le_one₀ hε0.le hε1 (n := 8)
      have p3 := pow_le_one₀ hε0.le hε1 (n := 10 - k)
      have p4 := pow_le_one₀ hε0.le hε1 (n := 16 - k)
      have p5 := pow_le_one₀ hε0.le hε1 (n := 16)
      have p6 := pow_le_one₀ hε0.le hε1 (n := 22)
      have q1 := pow_nonneg hε0.le 2
      have q2 := pow_nonneg hε0.le 8
      have q3 := pow_nonneg hε0.le (10 - k)
      have q4 := pow_nonneg hε0.le (16 - k)
      have q5 := pow_nonneg hε0.le 16
      have q6 := pow_nonneg hε0.le 22
      rw [abs_le]
      rcases hk with rfl | rfl <;>
        (simp only [Nat.reduceSub] at p3 p4 q3 q4; norm_num; constructor <;> linarith)
    · have hrew : pbPoly k 4 ε / ε ^ 2 = ε ^ 2 * (9 / ((10 - (k : ℝ)) * 16)
            * (-10 + 7 * ε ^ 6)
          + (-9 / ((10 - (k : ℝ)) * ((k : ℝ) + 6)))
            * (-(k : ℝ) * ε ^ (10 - k) + ((k : ℝ) - 3) * ε ^ (16 - k))
          + (9 / (16 * ((k : ℝ) + 6))) * (6 * ε ^ 16 - 9 * ε ^ 22)) := by
        unfold pbPoly; rcases hk with rfl | rfl <;> (norm_num; field_simp [hε0.ne'])
      rw [hrew, abs_mul, abs_of_nonneg (sq_nonneg ε), mul_comm]
      refine mul_le_mul_of_nonneg_right ?_ (sq_nonneg ε)
      have p2 := pow_le_one₀ hε0.le hε1 (n := 6)
      have p3 := pow_le_one₀ hε0.le hε1 (n := 10 - k)
      have p4 := pow_le_one₀ hε0.le hε1 (n := 16 - k)
      have p5 := pow_le_one₀ hε0.le hε1 (n := 16)
      have p6 := pow_le_one₀ hε0.le hε1 (n := 22)
      have q2 := pow_nonneg hε0.le 6
      have q3 := pow_nonneg hε0.le (10 - k)
      have q4 := pow_nonneg hε0.le (16 - k)
      have q5 := pow_nonneg hε0.le 16
      have q6 := pow_nonneg hε0.le 22
      rw [abs_le]
      rcases hk with rfl | rfl <;>
        (simp only [Nat.reduceSub] at p3 p4 q3 q4; norm_num; constructor <;> linarith)
  calc (2 / 3 : ℝ) * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * |pbPoly k l ε / ε ^ 2|
      ≤ 1 * (10 * ε ^ 2) := mul_le_mul h23e hq_lo (abs_nonneg _) zero_le_one
    _ ≤ 10 * √ε * (1 + x ^ 2) := by
        nlinarith [sq_nonneg x, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma abs_lagrangeComb_lo_ht2_high {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 6 ∨ l = 8) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 1)
      * (pbPoly k l ε / ε ^ 2)| ≤ 10 * √ε * (1 + x ^ 2) := by
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε6 : (1 / 2 : ℝ) ≤ 1 - ε ^ 6 := by
    have : ε ^ 6 ≤ (1 / 4 : ℝ) ^ 6 := pow_le_pow_left₀ hε0.le hε4 6
    linarith [show (1 / 4 : ℝ) ^ 6 ≤ 1 / 2 by norm_num]
  set u := ε ^ 6 * x ^ 2 / (1 - ε ^ 6)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have hu_le : u ≤ 2 * ε ^ 6 * x ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by linarith)]
    nlinarith [mul_nonneg (pow_nonneg hε0.le 6) (sq_nonneg x)]
  rw [abs_mul, abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2 / 3),
    abs_div, abs_of_pos (pow_pos hε0 2)]
  have he_sub : |Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 1| ≤ ε ^ 6 * x ^ 2 := by
    have he_eq : Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) = Real.exp (-u / 2) := by
      dsimp only [u]; congr 1; field_simp [(show (0 : ℝ) < 1 - ε ^ 6 by linarith).ne']
    rw [he_eq, abs_of_nonpos (by linarith [Real.exp_le_one_iff.2 (by linarith : -u / 2 ≤ 0)])]
    linarith [Real.add_one_le_exp (-u / 2), hu_le]
  have hbB : |pbPoly k l ε| ≤ 10 := by
    rcases hl with rfl | rfl
    · have p1 := pow_le_one₀ hε0.le hε1 (n := 2)
      have p2 := pow_le_one₀ hε0.le hε1 (n := 8)
      have p3 := pow_le_one₀ hε0.le hε1 (n := 14 - k)
      have p4 := pow_le_one₀ hε0.le hε1 (n := 20 - k)
      have p5 := pow_le_one₀ hε0.le hε1 (n := 20)
      have p6 := pow_le_one₀ hε0.le hε1 (n := 26)
      have q1 := pow_nonneg hε0.le 2
      have q2 := pow_nonneg hε0.le 8
      have q3 := pow_nonneg hε0.le (14 - k)
      have q4 := pow_nonneg hε0.le (20 - k)
      have q5 := pow_nonneg hε0.le 20
      have q6 := pow_nonneg hε0.le 26
      rw [abs_le]; unfold pbPoly
      rcases hk with rfl | rfl <;>
        (simp only [Nat.reduceSub] at p3 p4 q3 q4; norm_num; constructor <;> linarith)
    · have p2 := pow_le_one₀ hε0.le hε1 (n := 6)
      have p3 := pow_le_one₀ hε0.le hε1 (n := 14 - k)
      have p4 := pow_le_one₀ hε0.le hε1 (n := 20 - k)
      have p5 := pow_le_one₀ hε0.le hε1 (n := 20)
      have p6 := pow_le_one₀ hε0.le hε1 (n := 26)
      have q2 := pow_nonneg hε0.le 6
      have q3 := pow_nonneg hε0.le (14 - k)
      have q4 := pow_nonneg hε0.le (20 - k)
      have q5 := pow_nonneg hε0.le 20
      have q6 := pow_nonneg hε0.le 26
      rw [abs_le]; unfold pbPoly
      rcases hk with rfl | rfl <;>
        (simp only [Nat.reduceSub] at p3 p4 q3 q4; norm_num; constructor <;> linarith)
  have hε4_le : ε ^ 4 ≤ √ε := (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
  have h1 : (2 / 3 : ℝ) * |Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 1|
      ≤ ε ^ 6 * x ^ 2 := by
    have ha0 := abs_nonneg (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 1)
    linarith
  calc (2 / 3 : ℝ) * |Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - 1|
        * (|pbPoly k l ε| / ε ^ 2)
      ≤ (ε ^ 6 * x ^ 2) * (10 / ε ^ 2) :=
        mul_le_mul h1 (div_le_div_of_nonneg_right hbB (by positivity))
          (by positivity) (by positivity)
    _ = 10 * ε ^ 4 * x ^ 2 := by rw [mul_div_assoc', div_eq_iff (pow_ne_zero 2 hε0.ne')]; ring
    _ ≤ 10 * √ε * (1 + x ^ 2) :=
        mul_le_mul (by linarith) (by linarith) (sq_nonneg x) (by positivity)

private lemma abs_lagrangeComb_lo {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |lagrangeComb k l (if l ≤ 5 then 0 else 1) x ε| ≤ 200 * √ε * (1 + x ^ 2) := by
  set δ : ℝ := if l ≤ 5 then 0 else 1
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  have hε1 : ε ≤ 1 := by linarith
  have h1ε6 : (1 / 2 : ℝ) ≤ 1 - ε ^ 6 := by
    have : ε ^ 6 ≤ (1 / 4 : ℝ) ^ 6 := pow_le_pow_left₀ hε0.le hε4 6
    linarith [show (1 / 4 : ℝ) ^ 6 ≤ 1 / 2 by norm_num]
  have hs_ge : (1 / 2 : ℝ) ≤ √(1 - ε ^ 6) := by
    rw [← Real.sqrt_sq (by norm_num : (0 : ℝ) ≤ 1 / 2)]
    exact Real.sqrt_le_sqrt (by linarith)
  have hs3_le8 : 1 / √(1 - ε ^ 6) ^ 3 ≤ 8 := by
    have hs3_ge : (1 / 8 : ℝ) ≤ √(1 - ε ^ 6) ^ 3 := by
      rw [show (1 / 8 : ℝ) = (1 / 2 : ℝ) ^ 3 by norm_num]
      exact pow_le_pow_left₀ (by norm_num) hs_ge 3
    rw [div_le_iff₀ (pow_pos (by linarith) 3)]; linarith
  have hbA_lo : |pbA k l ε| ≤ 2 := by
    have p1 : 0 ≤ ε ^ (8 - l) ∧ ε ^ (8 - l) ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    have p2 : 0 ≤ ε ^ (14 - k) ∧ ε ^ (14 - k) ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    have p3 : 0 ≤ ε ^ 20 ∧ ε ^ 20 ≤ 1 := ⟨pow_nonneg hε0.le _, pow_le_one₀ hε0.le hε1⟩
    rw [abs_le]; unfold pbA
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2; norm_num; constructor <;> linarith
  set u := ε ^ 6 * x ^ 2 / (1 - ε ^ 6)
  have hu0 : 0 ≤ u := by dsimp only [u]; positivity
  have hu_le : u ≤ 2 * ε ^ 6 * x ^ 2 := by
    dsimp only [u]; rw [div_le_iff₀ (by linarith)]
    nlinarith [mul_nonneg (pow_nonneg hε0.le 6) (sq_nonneg x)]
  have he_le1 : Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) ≤ 1 :=
    Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.2 (mul_nonneg (pow_nonneg hε0.le 6) (sq_nonneg x))) (by linarith))
  have ht1 : |2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * (pbA k l ε / ε ^ 2)|
      ≤ 8 * √ε * (1 + x ^ 2) := by
    rw [abs_mul, abs_mul, abs_of_nonneg (by positivity), abs_of_pos (Real.exp_pos _),
      abs_div, abs_of_pos (pow_pos hε0 2)]
    have h1 : 2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) ≤ 4 * ε ^ 6 * x ^ 2 := by
      nlinarith [Real.exp_pos (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6)))]
    have h2 : |pbA k l ε| / ε ^ 2 ≤ 2 / ε ^ 2 :=
      div_le_div_of_nonneg_right hbA_lo (by positivity)
    have hε4_le : ε ^ 4 ≤ √ε :=
      (pow_le_of_le_one hε0.le hε1 (by decide)).trans hε_le_sq
    calc 2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * (|pbA k l ε| / ε ^ 2)
        ≤ (4 * ε ^ 6 * x ^ 2) * (2 / ε ^ 2) :=
          mul_le_mul h1 h2 (by positivity) (by positivity)
      _ = 8 * ε ^ 4 * x ^ 2 := by rw [mul_div_assoc', div_eq_iff (pow_ne_zero 2 hε0.ne')]; ring
      _ ≤ 8 * √ε * (1 + x ^ 2) := by
          have hx2 : x ^ 2 ≤ 1 + x ^ 2 := by linarith
          exact mul_le_mul (by linarith) hx2 (sq_nonneg x) (by positivity)
  have ht2 : |(2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - δ)
      * (pbPoly k l ε / ε ^ 2)| ≤ 10 * √ε * (1 + x ^ 2) := by
    dsimp only [δ]
    rcases hl with rfl | rfl | rfl | rfl | rfl
    · simpa using abs_lagrangeComb_lo_ht2_low hk (Or.inl rfl) hε0 hε4 x
    · simpa using abs_lagrangeComb_lo_ht2_low hk (Or.inr (Or.inl rfl)) hε0 hε4 x
    · simpa using abs_lagrangeComb_lo_ht2_low hk (Or.inr (Or.inr rfl)) hε0 hε4 x
    · simpa using abs_lagrangeComb_lo_ht2_high hk (Or.inl rfl) hε0 hε4 x
    · simpa using abs_lagrangeComb_lo_ht2_high hk (Or.inr rfl) hε0 hε4 x
  unfold lagrangeComb
  rw [show ε ^ 6 * x ^ 2 / (1 - ε ^ 6) = u from rfl, abs_mul,
    abs_of_pos (one_div_pos.2 (pow_pos (by linarith) 3))]
  have hsub := abs_sub_le
    (2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * (pbA k l ε / ε ^ 2)) 0
    ((2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - δ) * (pbPoly k l ε / ε ^ 2))
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hsum18 : |2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * (pbA k l ε / ε ^ 2)
      - (2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - δ)
        * (pbPoly k l ε / ε ^ 2)| ≤ 18 * √ε * (1 + x ^ 2) := by linarith
  calc (1 / √(1 - ε ^ 6) ^ 3)
        * |2 * u * Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) * (pbA k l ε / ε ^ 2)
          - (2 / 3) * (Real.exp (-(ε ^ 6 * x ^ 2) / (2 * (1 - ε ^ 6))) - δ)
            * (pbPoly k l ε / ε ^ 2)|
      ≤ 8 * (18 * √ε * (1 + x ^ 2)) :=
        mul_le_mul hs3_le8 hsum18 (abs_nonneg _) (by norm_num)
    _ ≤ 200 * √ε * (1 + x ^ 2) := by
        nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma abs_lagrangeComb_diff_le {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |(cGauss / 2) * (lagrangeComb k l (if l ≤ 5 then 0 else 1) x (1 - ε)
        - lagrangeComb k l (if l ≤ 5 then 0 else 1) x ε)|
      ≤ 10000 * √ε * (1 + x ^ 2) := by
  have hc_lt1 : cGauss / 2 ≤ 1 := by
    have hc := cGauss_lt; unfold nearGaussCHi nearGaussScale8 at hc; linarith
  have h_hi := abs_lagrangeComb_hi hk hl hε0 hε4 x
  have h_lo := abs_lagrangeComb_lo hk hl hε0 hε4 x
  rw [abs_mul, abs_of_pos (div_pos cGauss_pos two_pos)]
  have hsub := abs_sub_le (lagrangeComb k l (if l ≤ 5 then 0 else 1) x (1 - ε)) 0
    (lagrangeComb k l (if l ≤ 5 then 0 else 1) x ε)
  rw [sub_zero, zero_sub, abs_neg] at hsub
  have hdiff : |lagrangeComb k l (if l ≤ 5 then 0 else 1) x (1 - ε)
      - lagrangeComb k l (if l ≤ 5 then 0 else 1) x ε| ≤ 7400 * √ε * (1 + x ^ 2) := by linarith
  calc (cGauss / 2) * |lagrangeComb k l (if l ≤ 5 then 0 else 1) x (1 - ε)
          - lagrangeComb k l (if l ≤ 5 then 0 else 1) x ε|
      ≤ 1 * (7400 * √ε * (1 + x ^ 2)) :=
        mul_le_mul hc_lt1 hdiff (abs_nonneg _) zero_le_one
    _ ≤ 10000 * √ε * (1 + x ^ 2) := by
        nlinarith [Real.sqrt_pos.2 hε0, mul_nonneg (Real.sqrt_nonneg ε) (sq_nonneg x)]

private lemma integral_multQ_poly_low {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) :
    |(cGauss / 2) * (∫ z in ε..(1 - ε), (-18 * z ^ 11 * multQ k l z))
        - (9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))| ≤ 100 * √ε := by
  let P (z : ℝ) : ℝ :=
    let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12))
    let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6))
    let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6))
    18 * (c1 * z ^ (5 - l) + c2 * z ^ (11 - k) + c3 * z ^ 17)
  let F (z : ℝ) : ℝ :=
    let c1 : ℝ := 9 / (((l : ℝ) + 6 - (k : ℝ)) * ((l : ℝ) + 12))
    let c2 : ℝ := -9 / (((l : ℝ) + 6 - (k : ℝ)) * ((k : ℝ) + 6))
    let c3 : ℝ := 9 / (((l : ℝ) + 12) * ((k : ℝ) + 6))
    18 * (c1 * z ^ (6 - l) / ((6 - l : ℕ) : ℝ)
      + c2 * z ^ (12 - k) / ((12 - k : ℕ) : ℝ) + c3 * z ^ 18 / 18)
  have hP_eq : ∀ z ∈ Set.uIcc ε (1 - ε), -18 * z ^ 11 * multQ k l z = P z := fun z hz ↦ by
    rw [Set.uIcc_of_le (by linarith)] at hz
    have hz0 : z ≠ 0 := (lt_of_lt_of_le hε0 hz.1).ne'
    dsimp only [P]; unfold multQ multW
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;>
      (norm_num; field_simp [hz0]; ring)
  have hdF : ∀ z : ℝ, HasDerivAt F (P z) z := fun z ↦ by
    dsimp only [F, P]
    exact ((hda_add (hda_add
      (((hda_pow (6 - l) z).const_mul _).div_const _)
      (((hda_pow (12 - k) z).const_mul _).div_const _))
      (((hda_pow 18 z).const_mul _).div_const 18)).const_mul 18).congr_deriv
      (by rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> (norm_num; ring))
  have hcontP : Continuous P := by dsimp only [P]; fun_prop
  have hftc_full := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := 1)
    (f := F) (fun z _ ↦ hdF z) (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 1)
  have hF01 : F 1 - F 0 = 9 / ((6 - (l : ℝ)) * (12 - (k : ℝ))) := by
    dsimp only [F]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> norm_num
  rw [hF01] at hftc_full
  have hadj1 := intervalIntegral.integral_add_adjacent_intervals
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 ε)
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) ε (1 - ε))
  have hadj2 := intervalIntegral.integral_add_adjacent_intervals
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) 0 (1 - ε))
    (hcontP.intervalIntegrable (μ := MeasureTheory.volume) (1 - ε) 1)
  have hsplit : (∫ z in ε..(1 - ε), P z) - 9 / ((6 - (l : ℝ)) * (12 - (k : ℝ)))
      = -(∫ z in (0 : ℝ)..ε, P z) - ∫ z in (1 - ε)..1, P z := by
    linarith [hftc_full, hadj1, hadj2]
  have hP_le : ∀ z ∈ Set.Icc (0 : ℝ) 1, |P z| ≤ 50 := fun z hz ↦ by
    have p1 := pow_le_one₀ hz.1 hz.2 (n := 5 - l)
    have p2 := pow_le_one₀ hz.1 hz.2 (n := 11 - k)
    have p3 := pow_le_one₀ hz.1 hz.2 (n := 17)
    have q1 := pow_nonneg hz.1 (5 - l)
    have q2 := pow_nonneg hz.1 (11 - k)
    have q3 := pow_nonneg hz.1 17
    rw [abs_le]; dsimp only [P]
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl
    all_goals simp only [Nat.reduceSub] at p1 p2 q1 q2; norm_num; constructor <;> linarith
  have hb1 : |∫ z in (0 : ℝ)..ε, P z| ≤ 50 * ε := by
    have hn := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := ε) (f := P)
      (C := 50) fun z hz ↦ by
        rw [Set.uIoc_of_le hε0.le] at hz
        rw [Real.norm_eq_abs]; exact hP_le z ⟨hz.1.le, hz.2.trans (by linarith)⟩
    simpa [Real.norm_eq_abs, sub_zero, abs_of_pos hε0] using hn
  have hb2 : |∫ z in (1 - ε)..1, P z| ≤ 50 * ε := by
    have hn := intervalIntegral.norm_integral_le_of_norm_le_const (a := 1 - ε) (b := 1) (f := P)
      (C := 50) fun z hz ↦ by
        rw [Set.uIoc_of_le (by linarith)] at hz
        rw [Real.norm_eq_abs]; exact hP_le z ⟨by linarith [hz.1], hz.2⟩
    have hlen : |(1 : ℝ) - (1 - ε)| = ε := by ring_nf; exact abs_of_pos hε0
    rw [Real.norm_eq_abs, hlen] at hn; exact hn
  rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) hP_eq]
  have hrew : (cGauss / 2) * (∫ z in ε..(1 - ε), P z)
        - (9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))
      = (cGauss / 2) * ((∫ z in ε..(1 - ε), P z) - 9 / ((6 - (l : ℝ)) * (12 - (k : ℝ)))) := by
    rcases hk with rfl | rfl <;> rcases hl with rfl | rfl | rfl <;> (norm_num; ring)
  rw [hrew, hsplit, abs_mul, abs_of_pos (div_pos cGauss_pos two_pos)]
  have hsub := abs_sub_le (-(∫ z in (0 : ℝ)..ε, P z)) 0 (∫ z in (1 - ε)..1, P z)
  rw [sub_zero, zero_sub, abs_neg, abs_neg] at hsub
  have hc_lt1 : cGauss / 2 ≤ 1 := by
    have hc := cGauss_lt; unfold nearGaussCHi nearGaussScale8 at hc; linarith
  have hε_le_sq : ε ≤ √ε := by
    have hsq : √ε * √ε = ε := Real.mul_self_sqrt hε0.le
    have hs1 : √ε ≤ 1 := Real.sqrt_le_one.2 (by linarith)
    nlinarith [Real.sqrt_pos.2 hε0]
  calc (cGauss / 2) * |-(∫ z in (0 : ℝ)..ε, P z) - ∫ z in (1 - ε)..1, P z|
      ≤ 1 * (100 * ε) := mul_le_mul hc_lt1 (by linarith) (abs_nonneg _) zero_le_one
    _ ≤ 100 * √ε := by linarith

lemma continuousOn_multQ {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {a b : ℝ} (ha : 0 < a) :
    ContinuousOn (multQ k l) (Set.Icc a b) := by
  have hEq : Set.EqOn (fun z : ℝ ↦ pbA k l z / z ^ 14) (multQ k l) (Set.Icc a b) := by
    intro z hz
    have hz0 : z ≠ 0 := (lt_of_lt_of_le ha hz.1).ne'
    have h1 := pbA_div_sq hk hl hz0
    field_simp [hz0] at h1 ⊢
    linarith
  refine (ContinuousOn.div (by unfold pbA; fun_prop) (by fun_prop) ?_).congr hEq.symm
  intro z hz
  exact pow_ne_zero 14 (lt_of_lt_of_le ha hz.1).ne'

lemma continuousOn_chiTheta2 {a b : ℝ} (ha : 0 ≤ a) (hb : b < 1) (y : ℝ) :
    ContinuousOn (fun z : ℝ ↦ chiTheta'' (z ^ 6) y) (Set.Icc a b) := by
  unfold chiTheta'' h4Hermite
  have hs_c : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 6) ^ 5) (Set.Icc a b) :=
    ContinuousOn.div continuousOn_const ((ContinuousOn.sqrt (by fun_prop)).pow 5)
      fun z hz ↦ pow_ne_zero 5 (Real.sqrt_pos.2 (sub_pos.2
        (pow_lt_one₀ (ha.trans hz.1) (hz.2.trans_lt hb) (by decide)))).ne'
  have hu_c : ContinuousOn (fun z : ℝ ↦ z ^ 6 * y ^ 2 / (1 - z ^ 6)) (Set.Icc a b) :=
    ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
      (sub_pos.2 (pow_lt_one₀ (ha.trans hz.1) (hz.2.trans_lt hb) (by decide))).ne'
  have hh_c : ContinuousOn (fun z : ℝ ↦
      ((z ^ 6 * y ^ 2 / (1 - z ^ 6)) ^ 2 - 6 * (z ^ 6 * y ^ 2 / (1 - z ^ 6)) + 3)
        * Real.exp (-(z ^ 6 * y ^ 2 / (1 - z ^ 6)) / 2)) (Set.Icc a b) :=
    (((hu_c.pow 2).sub (continuousOn_const.mul hu_c)).add continuousOn_const).mul
      (ContinuousOn.rexp (hu_c.neg.div_const 2))
  exact (ContinuousOn.pow (by fun_prop) 6).mul ((hs_c.mul hh_c).sub continuousOn_const)

/-- Decomposition of `kernelJ k l ε x` for `ℓ ∈ {0, 2, 4}` into `g_∞ - I_ε(x) + O(√ε (1 + x²))`. -/
private lemma kernelJ_decomp_low {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |kernelJ k l ε x - ((9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))
        - (cGauss / 2) * ∫ z in ε..(1 - ε), (nearGaussK6z5 k l z / √(1 - z ^ 6))
            * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))|
      ≤ 20000 * √ε * (1 + x ^ 2) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hl5 : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by
    rcases hl with rfl | rfl | rfl <;> simp
  let fChi (z : ℝ) : ℝ := 6 * z ^ 5 * multQ k l z * chiTheta'' (z ^ 6) x
  let fK (z : ℝ) : ℝ := (nearGaussK6z5 k l z / √(1 - z ^ 6))
    * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
  let fP (z : ℝ) : ℝ := -18 * z ^ 11 * multQ k l z
  have hcont_chi : ContinuousOn fChi (Set.Icc ε (1 - ε)) :=
    ((ContinuousOn.mul (by fun_prop) (continuousOn_multQ hk hl5 hε0))).mul
      (continuousOn_chiTheta2 hε0.le (by linarith) x)
  have hcont_K : ContinuousOn fK (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
        (by linarith [hz.2]) (by decide)))).ne')
      (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
        mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne'))
    unfold nearGaussK6z5
    rcases hl with rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  have hcont_P : ContinuousOn fP (Set.Icc ε (1 - ε)) :=
    ContinuousOn.mul (by fun_prop) (continuousOn_multQ hk hl5 hε0)
  have hi_chi := iInt_Icc hab hcont_chi
  have hi_K := iInt_Icc hab hcont_K
  have hi_P := iInt_Icc hab hcont_P
  have hftcL := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
    (f := lagrangeComb k l 0 x)
    (f' := fun z ↦ -fChi z - fK z + fP z)
    (fun z hz ↦ by
      rw [Set.uIcc_of_le hab] at hz
      refine (hasDerivAt_lagrangeComb hk hl5 0 x (lt_of_lt_of_le hε0 hz.1)
        (by linarith [hz.2])).congr_deriv ?_
      have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))
      have hs0 : √(1 - z ^ 6) ≠ 0 := (Real.sqrt_pos.2 h1z6).ne'
      dsimp only [fChi, fK, fP]; unfold chiTheta''; field_simp [hs0]; ring)
    (((hi_chi.neg).sub hi_K).add hi_P)
  have had1 := intervalIntegral.integral_add ((hi_chi.neg).sub hi_K) hi_P
  have had2 := intervalIntegral.integral_sub hi_chi.neg hi_K
  have had3 : ∫ z in ε..(1 - ε), -fChi z = -(∫ z in ε..(1 - ε), fChi z) :=
    intervalIntegral.integral_neg
  simp only [Pi.neg_apply] at had1 had2
  have hid_J : kernelJ k l ε x - ((9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))
        - (cGauss / 2) * ∫ z in ε..(1 - ε), fK z)
      = -((cGauss / 2) * (lagrangeComb k l 0 x (1 - ε) - lagrangeComb k l 0 x ε))
        + ((cGauss / 2) * (∫ z in ε..(1 - ε), fP z)
            - (9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ)))) := by
    unfold kernelJ; dsimp only [fChi] at hftcL had1 had2 had3
    linear_combination -(cGauss / 2) * hftcL + (cGauss / 2) * had1
      + (cGauss / 2) * had2 + (cGauss / 2) * had3
  dsimp only [fK] at hid_J
  rw [hid_J]
  have hbL := abs_lagrangeComb_diff_le hk hl5 hε0 hε4 x
  have hl_ite : (if l ≤ 5 then (0 : ℝ) else 1) = 0 := by
    rcases hl with rfl | rfl | rfl <;> norm_num
  rw [hl_ite] at hbL
  have hbP := integral_multQ_poly_low hk hl hε0 hε4
  dsimp only [fP]
  have hadd := abs_add_le
    (-((cGauss / 2) * (lagrangeComb k l 0 x (1 - ε) - lagrangeComb k l 0 x ε)))
    ((cGauss / 2) * (∫ z in ε..(1 - ε), (-18 * z ^ 11 * multQ k l z))
      - (9 * cGauss) / (2 * (6 - (l : ℝ)) * (12 - (k : ℝ))))
  rw [abs_neg] at hadd
  have hs0 : 0 ≤ √ε := Real.sqrt_nonneg ε
  have hsx : 0 ≤ √ε * x ^ 2 := mul_nonneg hs0 (sq_nonneg x)
  linarith

/-- Decomposition of `kernelJ k l ε x` for `ℓ ∈ {6, 8}` into `kernelJ k l ε 0 + I_ε(x) + O(√ε)`. -/
private lemma kernelJ_decomp_high {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 6 ∨ l = 8) {ε : ℝ} (hε0 : 0 < ε) (hε4 : ε ≤ 1 / 4) (x : ℝ) :
    |kernelJ k l ε x - (kernelJ k l ε 0
        + (cGauss / 2) * ∫ z in ε..(1 - ε), (nearGaussK6z5 k l z / √(1 - z ^ 6))
            * (1 - Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))))|
      ≤ 20000 * √ε * (1 + x ^ 2) := by
  have hab : ε ≤ 1 - ε := by linarith
  have hl5 : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8 := by
    rcases hl with rfl | rfl <;> simp
  let fChi (y z : ℝ) : ℝ := 6 * z ^ 5 * multQ k l z * chiTheta'' (z ^ 6) y
  let fK (z : ℝ) : ℝ := (nearGaussK6z5 k l z / √(1 - z ^ 6))
    * (1 - Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
  have hcont_chi : ∀ y : ℝ, ContinuousOn (fChi y) (Set.Icc ε (1 - ε)) := fun y ↦
    ((ContinuousOn.mul (by fun_prop) (continuousOn_multQ hk hl5 hε0))).mul
      (continuousOn_chiTheta2 hε0.le (by linarith) y)
  have hcont_K : ContinuousOn fK (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
        (by linarith [hz.2]) (by decide)))).ne')
      (continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
        fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne')))
    unfold nearGaussK6z5
    rcases hl with rfl | rfl <;>
      (simp only [Nat.reduceLeDiff, ↓reduceIte];
       refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
         (by fun_prop));
       exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
         pow_ne_zero _ (lt_of_lt_of_le hε0 hz.1).ne')
  have hi_x := iInt_Icc hab (hcont_chi x)
  have hi_0 := iInt_Icc hab (hcont_chi 0)
  have hi_K := iInt_Icc hab hcont_K
  have hftcL := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := ε) (b := 1 - ε)
    (f := lagrangeComb k l 1 x)
    (f' := fun z ↦ -(fChi x z - fChi 0 z) + fK z)
    (fun z hz ↦ by
      rw [Set.uIcc_of_le hab] at hz
      refine (hasDerivAt_lagrangeComb hk hl5 1 x (lt_of_lt_of_le hε0 hz.1)
        (by linarith [hz.2])).congr_deriv ?_
      have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2
        (pow_lt_one₀ (by linarith [hz.1]) (by linarith [hz.2]) (by decide))
      have hs0 : √(1 - z ^ 6) ≠ 0 := (Real.sqrt_pos.2 h1z6).ne'
      dsimp only [fChi, fK]; unfold chiTheta''
      have hh0 : h4Hermite (z ^ 6 * 0 ^ 2 / (1 - z ^ 6)) = 3 := by simp [h4Hermite]
      rw [hh0]; field_simp [hs0]; ring)
    (((hi_x.sub hi_0).neg).add hi_K)
  have had1 := intervalIntegral.integral_add ((hi_x.sub hi_0).neg) hi_K
  have had2 : ∫ z in ε..(1 - ε), -(fChi x z - fChi 0 z)
      = -(∫ z in ε..(1 - ε), (fChi x z - fChi 0 z)) := intervalIntegral.integral_neg
  have had3 := intervalIntegral.integral_sub hi_x hi_0
  simp only [Pi.neg_apply] at had1
  have hid_J : kernelJ k l ε x - (kernelJ k l ε 0 + (cGauss / 2) * ∫ z in ε..(1 - ε), fK z)
      = -((cGauss / 2) * (lagrangeComb k l 1 x (1 - ε) - lagrangeComb k l 1 x ε)) := by
    unfold kernelJ; dsimp only [fChi] at hftcL had1 had2 had3
    linear_combination -(cGauss / 2) * hftcL + (cGauss / 2) * had1
      + (cGauss / 2) * had2 - (cGauss / 2) * had3
  dsimp only [fK] at hid_J
  rw [hid_J, abs_neg]
  have hbL := abs_lagrangeComb_diff_le hk hl5 hε0 hε4 x
  have hl_ite : (if l ≤ 5 then (0 : ℝ) else 1) = 1 := by rcases hl with rfl | rfl <;> norm_num
  rw [hl_ite] at hbL
  have hs0 : 0 ≤ √ε := Real.sqrt_nonneg ε
  have hsx : 0 ≤ √ε * x ^ 2 := mul_nonneg hs0 (sq_nonneg x)
  linarith

/-- Deterministic centering scalar `c_{k,ℓ}^{(ε)}` (independent of `x`) for `kernelJ k l ε`. -/
def cCenter (k l : ℕ) (ε : ℝ) : ℝ :=
  if l = 0 then
    let sumPos := sumIntRange (cellLowPos k 0) nearGaussN
    let sumNeg := sumIntRange (cellLowNeg k 0) nearGaussN
    let denM : Int := 2 * nearGaussScale8 * 13440 * nearGaussD ^ 18
    let ipMesh := intCeilDiv (nearGaussCHi * 1023 * sumPos) denM
    let inMesh := intCeilDiv (nearGaussCHi * 1023 * sumNeg) denM
    let (k1, k2, k3) := nearGaussKCoeffs k 0
    let dt : Int := 1024
    let t1aT := k1 * 1023 ^ 5 * dt ^ 12
    let t1bT := k1 * 1024 ^ 5 * dt ^ 12
    let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
    let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
    let ktHi := 6 * (max t1aT t1bT + max t2aT t2bT + k3 * 1024 ^ 17)
    let ipTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
      (2 * nearGaussScale8 * 13440 * dt ^ 17)
    let gDen : Int := 2 * 6 * (12 - (k : Int)) * 100
    let gLo : Int := (9 * nearGaussCLo) / gDen
    let gHi : Int := intCeilDiv (9 * nearGaussCHi) gDen
    let loE : Int := gLo - (ipMesh + ipTail)
    let hiE : Int := gHi + inMesh
    ((loE : ℝ) + (hiE : ℝ)) / (2 * (nearGaussScale6 : ℝ))
  else if l ≤ 5 then
    ((nearGaussEnv k l).2.2 : ℝ) / (nearGaussScale6 : ℝ)
  else
    let idxCut : ℕ := if l = 6 then 128 else 129
    let sumTail := sumIntRange (cellHighTail k l idxCut) (nearGaussN - idxCut)
    let denM : Int := 2 * nearGaussScale8 * 13440 * nearGaussD ^ 18
    let itMesh := intCeilDiv (nearGaussCHi * 1023 * sumTail) denM
    let (k1, k2, k3) := nearGaussKCoeffs k l
    let dt : Int := 1024
    let t1HiT := intCeilDiv (k1 * dt ^ (17 + l - 5)) (1023 ^ (l - 5))
    let t2aT := k2 * 1023 ^ (11 - k) * dt ^ (6 + k)
    let t2bT := k2 * 1024 ^ (11 - k) * dt ^ (6 + k)
    let ktHi := 6 * (t1HiT + max t2aT t2bT + k3 * 1024 ^ 17)
    let itTail := intCeilDiv (nearGaussCHi * ktHi * nearGaussTailFacUb)
      (2 * nearGaussScale8 * 13440 * dt ^ 17)
    kernelJ k l ε 0 + ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ))

lemma cCenter_eq_of_mem_24 (k : ℕ) {l : ℕ} (hl : l = 2 ∨ l = 4) (ε : ℝ) :
    cCenter k l ε = ((nearGaussEnv k l).2.2 : ℝ) / (nearGaussScale6 : ℝ) := by
  unfold cCenter; rcases hl with rfl | rfl <;> simp

private lemma checkNearGaussEnvelopes_parts :
    checkEnvLow 2 0 = true ∧ checkEnvLow 2 2 = true ∧ checkEnvLow 2 4 = true ∧
    checkEnvLow 4 0 = true ∧ checkEnvLow 4 2 = true ∧ checkEnvLow 4 4 = true ∧
    checkEnvHigh 2 6 128 = true ∧ checkEnvHigh 4 6 128 = true ∧
    checkEnvHigh 2 8 129 = true ∧ checkEnvHigh 4 8 129 = true := by
  have h := checkNearGaussEnvelopes_ok
  unfold checkNearGaussEnvelopes at h
  simp only [Bool.and_eq_true] at h
  exact ⟨h.1.1.1.1.1.1.1.1.1, h.1.1.1.1.1.1.1.1.2, h.1.1.1.1.1.1.1.2,
    h.1.1.1.1.1.1.2, h.1.1.1.1.1.2, h.1.1.1.1.2,
    h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩

private lemma cellLow_mesh_bounds {k l' : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 0 ∨ l' = 2 ∨ l' = 4)
    (hk3_pos : 0 < (nearGaussKCoeffs k l').2.2) :
    (cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024),
        max (nearGaussK6z5 k l' z) 0 / √(1 - z ^ 6))
      ≤ (intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowPos k l') nearGaussN)
          (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18) : ℝ) / (nearGaussScale6 : ℝ) ∧
    (cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024),
        max (-nearGaussK6z5 k l' z) 0 / √(1 - z ^ 6))
      ≤ (intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowNeg k l') nearGaussN)
          (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18) : ℝ) / (nearGaussScale6 : ℝ) := by
  have hc_pos : 0 < cGauss := cGauss_pos
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hS6_pos : (0 : ℝ) < (nearGaussScale6 : ℝ) := by unfold nearGaussScale6; norm_num
  set kc := nearGaussKCoeffs k l'
  let fK (z : ℝ) : ℝ := nearGaussK6z5 k l' z
  have hfK_cont : Continuous fK := by
    dsimp only [fK]; unfold nearGaussK6z5
    rcases hl' with rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  let fPos (z : ℝ) : ℝ := max (fK z) 0 / √(1 - z ^ 6)
  let fNeg (z : ℝ) : ℝ := max (-fK z) 0 / √(1 - z ^ 6)
  have hfPos_cont : ContinuousOn fPos (Set.Icc 0 (1023 / 1024)) := by
    refine ContinuousOn.div (hfK_cont.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hfNeg_cont : ContinuousOn fNeg (Set.Icc 0 (1023 / 1024)) := by
    refine ContinuousOn.div (hfK_cont.neg.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hcell_low : ∀ i < 256,
      (∫ z in (zKnot i)..(zKnot (i + 1)), fPos z)
        ≤ (1023 * (cellLowPos k l' i : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) ∧
      (∫ z in (zKnot i)..(zKnot (i + 1)), fNeg z)
        ≤ (1023 * (cellLowNeg k l' i : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) := fun i hi ↦ by
    have hzi_le : zKnot i ≤ zKnot (i + 1) := zKnot_mono (Nat.le_succ i)
    have hsub_i : Set.Icc (zKnot i) (zKnot (i + 1)) ⊆ Set.Icc 0 (1023 / 1024) :=
      fun _ hz ↦ ⟨(by unfold zKnot; positivity : 0 ≤ zKnot i).trans hz.1,
        hz.2.trans ((zKnot_mono (by omega : i + 1 ≤ 256)).trans (by rw [zKnot_end]))⟩
    have hpt_i : ∀ z ∈ Set.Icc (zKnot i) (zKnot (i + 1)),
        fPos z ≤ (cellLowPos k l' i : ℝ)
            / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) ∧
        fNeg z ≤ (cellLowNeg k l' i : ℝ)
            / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) := fun z hz ↦ by
      set D : ℝ := (nearGaussD : ℝ)
      have hD_val : D = 262144 := by dsimp only [D, nearGaussD]; norm_num
      set u := z * D
      have hu_lo : 1023 * (i : ℝ) ≤ u := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]; linarith [hz.1]
      have hu_hi : u ≤ 1023 * ((i : ℝ) + 1) := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]
        have : ((i + 1 : ℕ) : ℝ) = (i : ℝ) + 1 := Nat.cast_succ i
        linarith [hz.2]
      have hua0 : 0 ≤ 1023 * (i : ℝ) := by positivity
      have h1 := monom_mem_Icc ((kc.1 : ℝ) * D ^ (12 + l')) (5 - l') hua0 hu_lo hu_hi
      have h2 := monom_mem_Icc ((kc.2.1 : ℝ) * D ^ (6 + k)) (11 - k) hua0 hu_lo hu_hi
      have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
      have h3_lo : (kc.2.2 : ℝ) * (1023 * (i : ℝ)) ^ 17 ≤ (kc.2.2 : ℝ) * u ^ 17 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hua0 hu_lo 17) hk3R.le
      have h3_hi : (kc.2.2 : ℝ) * u ^ 17 ≤ (kc.2.2 : ℝ) * (1023 * ((i : ℝ) + 1)) ^ 17 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua0.trans hu_lo) hu_hi 17) hk3R.le
      have hfK_u : (13440 * D ^ 17) * fK z
          = 6 * (((kc.1 : ℝ) * D ^ (12 + l')) * u ^ (5 - l')
            + ((kc.2.1 : ℝ) * D ^ (6 + k)) * u ^ (11 - k) + (kc.2.2 : ℝ) * u ^ 17) := by
        dsimp only [fK, u, kc]; rw [hD_val]; unfold nearGaussK6z5
        rcases hl' with rfl | rfl | rfl <;> rcases hk with rfl | rfl <;> (norm_num; ring)
      have hw := inv_sqrt_one_sub_z6_le (by omega : i + 1 ≤ 256)
        ((by unfold zKnot; positivity : 0 ≤ zKnot i).trans hz.1) hz.2
      unfold cellLowPos cellLowNeg
      dsimp only [kc] at hfK_u h1 h2 h3_lo h3_hi
      set hiI : Int := 6 * (max ((nearGaussKCoeffs k l').1 * (1023 * (i : Int)) ^ (5 - l')
            * nearGaussD ^ (12 + l'))
          ((nearGaussKCoeffs k l').1 * (1023 * ((i : Int) + 1)) ^ (5 - l')
            * nearGaussD ^ (12 + l'))
        + max ((nearGaussKCoeffs k l').2.1 * (1023 * (i : Int)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
          ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : Int) + 1)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
        + (nearGaussKCoeffs k l').2.2 * (1023 * ((i : Int) + 1)) ^ 17)
      set loI : Int := 6 * (min ((nearGaussKCoeffs k l').1 * (1023 * (i : Int)) ^ (5 - l')
            * nearGaussD ^ (12 + l'))
          ((nearGaussKCoeffs k l').1 * (1023 * ((i : Int) + 1)) ^ (5 - l')
            * nearGaussD ^ (12 + l'))
        + min ((nearGaussKCoeffs k l').2.1 * (1023 * (i : Int)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
          ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : Int) + 1)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
        + (nearGaussKCoeffs k l').2.2 * (1023 * (i : Int)) ^ 17)
      have hhiR : (13440 * D ^ 17) * fK z ≤ (hiI : ℝ) := by
        rw [hfK_u]; dsimp only [hiI, D]; push_cast
        have hm1 : ((nearGaussKCoeffs k l').1 : ℝ) * (nearGaussD : ℝ) ^ (12 + l') * u ^ (5 - l')
            ≤ max ((nearGaussKCoeffs k l').1 * (1023 * (i : ℝ)) ^ (5 - l')
                * (nearGaussD : ℝ) ^ (12 + l'))
              ((nearGaussKCoeffs k l').1 * (1023 * ((i : ℝ) + 1)) ^ (5 - l')
                * (nearGaussD : ℝ) ^ (12 + l')) := by
          simpa [mul_assoc, mul_comm, mul_left_comm] using h1.2
        have hm2 : ((nearGaussKCoeffs k l').2.1 : ℝ) * (nearGaussD : ℝ) ^ (6 + k) * u ^ (11 - k)
            ≤ max ((nearGaussKCoeffs k l').2.1 * (1023 * (i : ℝ)) ^ (11 - k)
                * (nearGaussD : ℝ) ^ (6 + k))
              ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : ℝ) + 1)) ^ (11 - k)
                * (nearGaussD : ℝ) ^ (6 + k)) := by
          simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
        linarith
      have hloR : (loI : ℝ) ≤ (13440 * D ^ 17) * fK z := by
        rw [hfK_u]; dsimp only [loI, D]; push_cast
        have hm1 : min ((nearGaussKCoeffs k l').1 * (1023 * (i : ℝ)) ^ (5 - l')
              * (nearGaussD : ℝ) ^ (12 + l'))
            ((nearGaussKCoeffs k l').1 * (1023 * ((i : ℝ) + 1)) ^ (5 - l')
              * (nearGaussD : ℝ) ^ (12 + l'))
            ≤ ((nearGaussKCoeffs k l').1 : ℝ) * (nearGaussD : ℝ) ^ (12 + l') * u ^ (5 - l') := by
          simpa [mul_assoc, mul_comm, mul_left_comm] using h1.1
        have hm2 : min ((nearGaussKCoeffs k l').2.1 * (1023 * (i : ℝ)) ^ (11 - k)
              * (nearGaussD : ℝ) ^ (6 + k))
            ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : ℝ) + 1)) ^ (11 - k)
              * (nearGaussD : ℝ) ^ (6 + k))
            ≤ ((nearGaussKCoeffs k l').2.1 : ℝ) * (nearGaussD : ℝ) ^ (6 + k) * u ^ (11 - k) := by
          simpa [mul_assoc, mul_comm, mul_left_comm] using h2.1
        linarith
      have hD17_pos : 0 < 13440 * D ^ 17 := by rw [hD_val]; norm_num
      have hinv_nn : 0 ≤ 1 / √(1 - z ^ 6) := one_div_nonneg.2 (Real.sqrt_nonneg _)
      constructor
      · dsimp only [fPos]
        split_ifs with hpos_hi
        · have hhi_posR : (0 : ℝ) < (hiI : ℝ) := by exact_mod_cast hpos_hi
          have hquot_nn : 0 ≤ (hiI : ℝ) / (13440 * D ^ 17) := div_nonneg hhi_posR.le hD17_pos.le
          have hmax_le : max (fK z) 0 ≤ (hiI : ℝ) / (13440 * D ^ 17) :=
            max_le (by rw [le_div_iff₀ hD17_pos]; linarith) hquot_nn
          rw [div_eq_mul_one_div]
          calc max (fK z) 0 * (1 / √(1 - z ^ 6))
              ≤ ((hiI : ℝ) / (13440 * D ^ 17))
                * ((nearGaussWUb.getD (i + 1) 0 : ℝ) / (nearGaussScale6 : ℝ)) :=
                mul_le_mul hmax_le hw hinv_nn hquot_nn
            _ = ((hiI * nearGaussWUb.getD (i + 1) 0 : Int) : ℝ)
                / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) := by
                dsimp only [D]; push_cast; ring
        · have hhi_np : (hiI : ℝ) ≤ 0 := by exact_mod_cast not_lt.1 hpos_hi
          have hfK_np : fK z ≤ 0 := by nlinarith
          rw [max_eq_right hfK_np, zero_div, Int.cast_zero, zero_div]
      · dsimp only [fNeg]
        split_ifs with hneg_lo
        · have hlo_negR : (loI : ℝ) < 0 := by exact_mod_cast hneg_lo
          have hquot_nn : 0 ≤ (-(loI : ℝ)) / (13440 * D ^ 17) :=
            div_nonneg (by linarith) hD17_pos.le
          have hmax_le : max (-fK z) 0 ≤ (-(loI : ℝ)) / (13440 * D ^ 17) :=
            max_le (by rw [le_div_iff₀ hD17_pos]; linarith) hquot_nn
          rw [div_eq_mul_one_div]
          calc max (-fK z) 0 * (1 / √(1 - z ^ 6))
              ≤ ((-(loI : ℝ)) / (13440 * D ^ 17))
                * ((nearGaussWUb.getD (i + 1) 0 : ℝ) / (nearGaussScale6 : ℝ)) :=
                mul_le_mul hmax_le hw hinv_nn hquot_nn
            _ = ((-loI * nearGaussWUb.getD (i + 1) 0 : Int) : ℝ)
                / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) := by
                dsimp only [D]; push_cast; ring
        · have hlo_nn : (0 : ℝ) ≤ (loI : ℝ) := by exact_mod_cast not_lt.1 hneg_lo
          have hfK_nn : 0 ≤ fK z := by nlinarith
          rw [max_eq_right (by linarith), zero_div, Int.cast_zero, zero_div]
    constructor
    · have hm := intervalIntegral.integral_mono_on hzi_le
        (iInt_Icc hzi_le (hfPos_cont.mono hsub_i))
        (iInt_Icc hzi_le continuousOn_const) fun z hz ↦ (hpt_i z hz).1
      rw [intervalIntegral.integral_const, smul_eq_mul, zKnot_sub] at hm
      exact hm.trans_eq (by unfold nearGaussD; push_cast; ring)
    · have hm := intervalIntegral.integral_mono_on hzi_le
        (iInt_Icc hzi_le (hfNeg_cont.mono hsub_i))
        (iInt_Icc hzi_le continuousOn_const) fun z hz ↦ (hpt_i z hz).2
      rw [intervalIntegral.integral_const, smul_eq_mul, zKnot_sub] at hm
      exact hm.trans_eq (by unfold nearGaussD; push_cast; ring)
  constructor
  · change (cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024), fPos z) ≤ _
    rw [← zKnot_zero, ← zKnot_end,
      integral_zKnot_range (by decide : 0 ≤ 256)
        (by rw [zKnot_zero, zKnot_end]; exact hfPos_cont)]
    simp only [Nat.sub_zero, zero_add]
    have hsum_le : (∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fPos z)
        ≤ (1023 * (sumIntRange (cellLowPos k l') nearGaussN : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) := by
      unfold nearGaussN; rw [sumIntRange_eq_sum, Finset.mul_sum, Finset.sum_div]
      exact Finset.sum_le_sum fun i hi ↦ (hcell_low i (Finset.mem_range.1 hi)).1
    have hnn_int : 0 ≤ ∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fPos z :=
      Finset.sum_nonneg fun i _ ↦ by
        rw [intervalIntegral.integral_of_le (zKnot_mono (Nat.le_succ i))]
        exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
          div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have h1 : (cGauss / 2) * (∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fPos z)
        ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
            * ((1023 * (sumIntRange (cellLowPos k l') nearGaussN : ℝ))
              / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ))) :=
      mul_le_mul cGauss_half_le hsum_le hnn_int (by unfold nearGaussCHi nearGaussScale8; positivity)
    refine h1.trans ?_
    have hrew : ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * ((1023 * (sumIntRange (cellLowPos k l') nearGaussN : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)))
        = (((nearGaussCHi * 1023 * sumIntRange (cellLowPos k l') nearGaussN : Int) : ℝ)
            / ((2 * nearGaussScale8 * 13440 * nearGaussD ^ 18 : Int) : ℝ))
            / (nearGaussScale6 : ℝ) := by push_cast; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv _ (by unfold nearGaussScale8 nearGaussD; norm_num)) hS6_pos.le
  · change (cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024), fNeg z) ≤ _
    rw [← zKnot_zero, ← zKnot_end,
      integral_zKnot_range (by decide : 0 ≤ 256)
        (by rw [zKnot_zero, zKnot_end]; exact hfNeg_cont)]
    simp only [Nat.sub_zero, zero_add]
    have hsum_le : (∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fNeg z)
        ≤ (1023 * (sumIntRange (cellLowNeg k l') nearGaussN : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) := by
      unfold nearGaussN; rw [sumIntRange_eq_sum, Finset.mul_sum, Finset.sum_div]
      exact Finset.sum_le_sum fun i hi ↦ (hcell_low i (Finset.mem_range.1 hi)).2
    have hnn_int : 0 ≤ ∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fNeg z :=
      Finset.sum_nonneg fun i _ ↦ by
        rw [intervalIntegral.integral_of_le (zKnot_mono (Nat.le_succ i))]
        exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
          div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have h1 : (cGauss / 2) * (∑ j ∈ Finset.range 256, ∫ z in (zKnot j)..(zKnot (j + 1)), fNeg z)
        ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
            * ((1023 * (sumIntRange (cellLowNeg k l') nearGaussN : ℝ))
              / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ))) :=
      mul_le_mul cGauss_half_le hsum_le hnn_int (by unfold nearGaussCHi nearGaussScale8; positivity)
    refine h1.trans ?_
    have hrew : ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * ((1023 * (sumIntRange (cellLowNeg k l') nearGaussN : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)))
        = (((nearGaussCHi * 1023 * sumIntRange (cellLowNeg k l') nearGaussN : Int) : ℝ)
            / ((2 * nearGaussScale8 * 13440 * nearGaussD ^ 18 : Int) : ℝ))
            / (nearGaussScale6 : ℝ) := by push_cast; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv _ (by unfold nearGaussScale8 nearGaussD; norm_num)) hS6_pos.le

private lemma checkEnvLow_int_bounds {k l' : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 0 ∨ l' = 2 ∨ l' = 4)
    (hk3_pos : 0 < (nearGaussKCoeffs k l').2.2)
    (hktLo_nn : 0 ≤ 6 * (min ((nearGaussKCoeffs k l').1 * 1023 ^ (5 - l') * 1024 ^ (12 + l'))
        ((nearGaussKCoeffs k l').1 * 1024 ^ (5 - l') * 1024 ^ (12 + l'))
      + min ((nearGaussKCoeffs k l').2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k))
        ((nearGaussKCoeffs k l').2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
      + (nearGaussKCoeffs k l').2.2 * 1023 ^ 17))
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    let kc := nearGaussKCoeffs k l'
    let ktHiI : Int := 6 * (max (kc.1 * 1023 ^ (5 - l') * 1024 ^ (12 + l'))
          (kc.1 * 1024 ^ (5 - l') * 1024 ^ (12 + l'))
        + max (kc.2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k))
          (kc.2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
        + kc.2.2 * 1024 ^ 17)
    (cGauss / 2) * (∫ z in ε..(1 - ε),
          (nearGaussK6z5 k l' z / √(1 - z ^ 6))
            * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
      ≤ (intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowPos k l') nearGaussN)
            (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18) : ℝ) / (nearGaussScale6 : ℝ)
        + (intCeilDiv (nearGaussCHi * ktHiI * nearGaussTailFacUb)
            (2 * nearGaussScale8 * 13440 * 1024 ^ 17) : ℝ) / (nearGaussScale6 : ℝ) ∧
    -((intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowNeg k l') nearGaussN)
            (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18) : ℝ) / (nearGaussScale6 : ℝ))
      ≤ (cGauss / 2) * (∫ z in ε..(1 - ε),
            (nearGaussK6z5 k l' z / √(1 - z ^ 6))
              * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))) := by
  intro kc ktHiI
  have hε1024 : ε < 1 / 1024 := by linarith
  have hS6_pos : (0 : ℝ) < (nearGaussScale6 : ℝ) := by unfold nearGaussScale6; norm_num
  obtain ⟨hmesh_pos, hmesh_neg⟩ := cellLow_mesh_bounds hk hl' hk3_pos
  let fK (z : ℝ) : ℝ := nearGaussK6z5 k l' z
  have hfK_cont : Continuous fK := by
    dsimp only [fK]; unfold nearGaussK6z5
    rcases hl' with rfl | rfl | rfl <;> (simp only [Nat.reduceLeDiff, ↓reduceIte]; fun_prop)
  let fPos (z : ℝ) : ℝ := max (fK z) 0 / √(1 - z ^ 6)
  let fNeg (z : ℝ) : ℝ := max (-fK z) 0 / √(1 - z ^ 6)
  have hfPos_cont : ContinuousOn fPos (Set.Icc 0 (1 - ε)) := by
    refine ContinuousOn.div (hfK_cont.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hfNeg_cont : ContinuousOn fNeg (Set.Icc 0 (1 - ε)) := by
    refine ContinuousOn.div (hfK_cont.neg.max continuous_const).continuousOn
      (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2
          (pow_lt_one₀ hz.1 (by linarith [hz.2]) (by decide)))).ne'
  have hfK_exp_cont : ContinuousOn (fun z : ℝ ↦
      (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
      (Set.Icc ε (1 - ε)) := by
    refine ContinuousOn.mul
      (ContinuousOn.div hfK_cont.continuousOn (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide)))).ne')
      (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦
        mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne'))
  have hab : ε ≤ 1 - ε := by linarith
  have hsub_Icc : Set.Icc ε (1 - ε) ⊆ Set.Icc 0 (1 - ε) :=
    fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩
  have hI_upper_fPos : ∫ z in ε..(1 - ε),
        (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
      ≤ ∫ z in (0 : ℝ)..(1 - ε), fPos z := by
    have hm := intervalIntegral.integral_mono_on hab
      (iInt_Icc hab hfK_exp_cont)
      (iInt_Icc hab (hfPos_cont.mono hsub_Icc)) fun z hz ↦ by
        have hz0 : 0 ≤ z := hε0.le.trans hz.1
        have h1z : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0 (by linarith [hz.2]) (by decide))
        have he1 : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
          Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
            (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 6) (sq_nonneg x))) (by positivity))
        dsimp only [fPos]
        calc (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
            ≤ (max (fK z) 0 / √(1 - z ^ 6)) * 1 :=
              mul_le_mul (div_le_div_of_nonneg_right (le_max_left _ _) (Real.sqrt_nonneg _))
                he1 (Real.exp_pos _).le (div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _))
          _ = max (fK z) 0 / √(1 - z ^ 6) := mul_one _
    exact hm.trans (integral_nonneg_le_of_subinterval hε0.le hab hfPos_cont fun _ _ ↦
      div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _))
  have htail_bounds : ∀ z ∈ Set.Icc (1023 / 1024 : ℝ) (1 - ε),
      0 ≤ fK z ∧ fK z ≤ (ktHiI : ℝ) / (13440 * (1024 : ℝ) ^ 17) := fun z hz ↦ by
    set u := z * 1024
    have hu_lo : (1023 : ℝ) ≤ u := by dsimp only [u]; linarith [hz.1]
    have hu_hi : u ≤ 1024 := by dsimp only [u]; linarith [hz.2]
    have h1 := monom_mem_Icc ((kc.1 : ℝ) * (1024 : ℝ) ^ (12 + l')) (5 - l')
      (by norm_num) hu_lo hu_hi
    have h2 := monom_mem_Icc ((kc.2.1 : ℝ) * (1024 : ℝ) ^ (6 + k)) (11 - k)
      (by norm_num) hu_lo hu_hi
    have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
    have h3_lo : (kc.2.2 : ℝ) * (1023 : ℝ) ^ 17 ≤ (kc.2.2 : ℝ) * u ^ 17 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by norm_num) hu_lo 17) hk3R.le
    have h3_hi : (kc.2.2 : ℝ) * u ^ 17 ≤ (kc.2.2 : ℝ) * (1024 : ℝ) ^ 17 :=
      mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hu_hi 17) hk3R.le
    have hfK_u : (13440 * (1024 : ℝ) ^ 17) * fK z
        = 6 * (((kc.1 : ℝ) * (1024 : ℝ) ^ (12 + l')) * u ^ (5 - l')
          + ((kc.2.1 : ℝ) * (1024 : ℝ) ^ (6 + k)) * u ^ (11 - k)
          + (kc.2.2 : ℝ) * u ^ 17) := by
      dsimp only [fK, u, kc]; unfold nearGaussK6z5
      rcases hl' with rfl | rfl | rfl <;> rcases hk with rfl | rfl <;> (norm_num; ring)
    have hktLoR : (0 : ℝ) ≤ (6 * (min (kc.1 * 1023 ^ (5 - l') * 1024 ^ (12 + l'))
          (kc.1 * 1024 ^ (5 - l') * 1024 ^ (12 + l'))
        + min (kc.2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k))
          (kc.2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
        + kc.2.2 * 1023 ^ 17) : Int) := by exact_mod_cast hktLo_nn
    dsimp only [ktHiI, kc] at hktLoR ⊢
    push_cast at hktLoR ⊢
    have hmul_lo : (0 : ℝ) ≤ (13440 * (1024 : ℝ) ^ 17) * fK z := by
      rw [hfK_u]; dsimp only [kc]
      have hm1 : min ((nearGaussKCoeffs k l').1 * 1023 ^ (5 - l') * 1024 ^ (12 + l') : ℝ)
          ((nearGaussKCoeffs k l').1 * 1024 ^ (5 - l') * 1024 ^ (12 + l'))
          ≤ ((nearGaussKCoeffs k l').1 : ℝ) * 1024 ^ (12 + l') * u ^ (5 - l') := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h1.1
      have hm2 : min ((nearGaussKCoeffs k l').2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k) : ℝ)
          ((nearGaussKCoeffs k l').2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
          ≤ ((nearGaussKCoeffs k l').2.1 : ℝ) * 1024 ^ (6 + k) * u ^ (11 - k) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.1
      dsimp only [kc] at h3_lo
      linarith
    constructor
    · nlinarith [show (0 : ℝ) < 13440 * (1024 : ℝ) ^ 17 by norm_num]
    · rw [le_div_iff₀ (by norm_num : (0 : ℝ) < 13440 * (1024 : ℝ) ^ 17), mul_comm, hfK_u]
      dsimp only [kc] at h3_hi ⊢
      have hm1 : ((nearGaussKCoeffs k l').1 : ℝ) * 1024 ^ (12 + l') * u ^ (5 - l')
          ≤ max ((nearGaussKCoeffs k l').1 * 1023 ^ (5 - l') * 1024 ^ (12 + l') : ℝ)
            ((nearGaussKCoeffs k l').1 * 1024 ^ (5 - l') * 1024 ^ (12 + l')) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h1.2
      have hm2 : ((nearGaussKCoeffs k l').2.1 : ℝ) * 1024 ^ (6 + k) * u ^ (11 - k)
          ≤ max ((nearGaussKCoeffs k l').2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k) : ℝ)
            ((nearGaussKCoeffs k l').2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k)) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      linarith
  have hI_lower_fNeg : -(∫ z in (0 : ℝ)..(1023 / 1024), fNeg z)
      ≤ ∫ z in ε..(1 - ε),
          (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) := by
    have hm := intervalIntegral.integral_mono_on hab
      (iInt_Icc hab ((hfNeg_cont.mono hsub_Icc).neg))
      (iInt_Icc hab hfK_exp_cont) fun z hz ↦ by
        have hz0 : 0 ≤ z := hε0.le.trans hz.1
        have h1z : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0 (by linarith [hz.2]) (by decide))
        have he1 : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
          Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
            (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0 6) (sq_nonneg x))) (by positivity))
        simp only [Pi.neg_apply]
        dsimp only [fNeg]
        have hle_neg : -fK z ≤ max (-fK z) 0 := le_max_left _ _
        have hprod : (-fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
            ≤ (max (-fK z) 0 / √(1 - z ^ 6)) * 1 :=
          mul_le_mul (div_le_div_of_nonneg_right hle_neg (Real.sqrt_nonneg _))
            he1 (Real.exp_pos _).le (div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _))
        linarith [show (-fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
          = -((fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))) by ring]
    dsimp only [Pi.neg_apply] at hm
    rw [intervalIntegral.integral_neg] at hm
    have htail_zero : ∫ z in (1023 / 1024 : ℝ)..(1 - ε), fNeg z = 0 := by
      have hc0 : ∀ z ∈ Set.uIcc (1023 / 1024 : ℝ) (1 - ε), fNeg z = 0 := fun z hz ↦ by
        rw [Set.uIcc_of_le (by linarith)] at hz
        dsimp only [fNeg]
        rw [max_eq_right (by linarith [(htail_bounds z hz).1]), zero_div]
      rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) hc0,
        intervalIntegral.integral_zero]
    have hsubA : Set.Icc (0 : ℝ) (1023 / 1024) ⊆ Set.Icc 0 (1 - ε) :=
      fun _ ht ↦ ⟨ht.1, ht.2.trans (by linarith)⟩
    have hsubB : Set.Icc (1023 / 1024 : ℝ) (1 - ε) ⊆ Set.Icc 0 (1 - ε) :=
      fun _ ht ↦ ⟨by linarith [ht.1], ht.2⟩
    have hsplit_neg := intervalIntegral.integral_add_adjacent_intervals
      (iInt_Icc (by norm_num) (hfNeg_cont.mono hsubA))
      (iInt_Icc (by linarith) (hfNeg_cont.mono hsubB))
    have hle_full := integral_nonneg_le_of_subinterval hε0.le hab hfNeg_cont fun _ _ ↦
      div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    linarith
  have htail_pos : (cGauss / 2) * (∫ z in (1023 / 1024 : ℝ)..(1 - ε), fPos z)
      ≤ (intCeilDiv (nearGaussCHi * ktHiI * nearGaussTailFacUb)
          (2 * nearGaussScale8 * 13440 * 1024 ^ 17) : ℝ) / (nearGaussScale6 : ℝ) := by
    have hhab_t : (1023 / 1024 : ℝ) ≤ 1 - ε := by linarith
    have hcont_inv : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 6))
        (Set.Icc (1023 / 1024) (1 - ε)) :=
      ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide)))).ne'
    have hsubT : Set.Icc (1023 / 1024 : ℝ) (1 - ε) ⊆ Set.Icc 0 (1 - ε) :=
      fun _ hz ↦ ⟨by linarith [hz.1], hz.2⟩
    have hm := intervalIntegral.integral_mono_on hhab_t
      (iInt_Icc hhab_t (hfPos_cont.mono hsubT))
      (iInt_Icc hhab_t (continuousOn_const.mul hcont_inv)) fun z hz ↦ by
        dsimp only [fPos]
        rw [max_eq_left (htail_bounds z hz).1, div_eq_mul_one_div]
        exact mul_le_mul_of_nonneg_right (htail_bounds z hz).2 (by positivity)
    dsimp only [Pi.mul_apply] at hm
    rw [intervalIntegral.integral_const_mul] at hm
    have hktHi_nn : 0 ≤ (ktHiI : ℝ) / (13440 * (1024 : ℝ) ^ 17) :=
      (htail_bounds (1023 / 1024) ⟨le_rfl, hhab_t⟩).1.trans
        (htail_bounds (1023 / 1024) ⟨le_rfl, hhab_t⟩).2
    have htail_int := tail_integral_inv_sqrt_le hε0 hε1024
    have hnn_fPos : 0 ≤ ∫ z in (1023 / 1024 : ℝ)..(1 - ε), fPos z := by
      rw [intervalIntegral.integral_of_le hhab_t]
      exact setIntegral_nonneg measurableSet_Ioc fun _ _ ↦
        div_nonneg (le_max_right _ _) (Real.sqrt_nonneg _)
    have h1 : (cGauss / 2) * (∫ z in (1023 / 1024 : ℝ)..(1 - ε), fPos z)
        ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * (((ktHiI : ℝ) / (13440 * (1024 : ℝ) ^ 17))
            * ((nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ))) :=
      mul_le_mul cGauss_half_le
        (hm.trans (mul_le_mul_of_nonneg_left htail_int hktHi_nn))
        hnn_fPos (by unfold nearGaussCHi nearGaussScale8; positivity)
    refine h1.trans ?_
    have hrew : ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * (((ktHiI : ℝ) / (13440 * (1024 : ℝ) ^ 17))
            * ((nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ)))
        = (((nearGaussCHi * ktHiI * nearGaussTailFacUb : Int) : ℝ)
            / ((2 * nearGaussScale8 * 13440 * 1024 ^ 17 : Int) : ℝ))
            / (nearGaussScale6 : ℝ) := by push_cast; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv _ (by unfold nearGaussScale8; norm_num)) hS6_pos.le
  have hsubP1 : Set.Icc (0 : ℝ) (1023 / 1024) ⊆ Set.Icc 0 (1 - ε) :=
    fun _ hz ↦ ⟨hz.1, hz.2.trans (by linarith)⟩
  have hsubP2 : Set.Icc (1023 / 1024 : ℝ) (1 - ε) ⊆ Set.Icc 0 (1 - ε) :=
    fun _ hz ↦ ⟨by linarith [hz.1], hz.2⟩
  have hsplit_pos := intervalIntegral.integral_add_adjacent_intervals
    (iInt_Icc (by norm_num) (hfPos_cont.mono hsubP1))
    (iInt_Icc (by linarith) (hfPos_cont.mono hsubP2))
  have hI_sum : ∫ z in ε..(1 - ε),
        (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
      ≤ (∫ z in (0 : ℝ)..(1023 / 1024), fPos z)
        + ∫ z in (1023 / 1024 : ℝ)..(1 - ε), fPos z := by
    linarith [hI_upper_fPos, hsplit_pos]
  have hI_le : (cGauss / 2) * ∫ z in ε..(1 - ε),
        (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
      ≤ (cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024), fPos z)
        + (cGauss / 2) * (∫ z in (1023 / 1024 : ℝ)..(1 - ε), fPos z) := by
    simpa [mul_add] using mul_le_mul_of_nonneg_left hI_sum (div_nonneg cGauss_pos.le zero_le_two)
  have hI_ge : -(cGauss / 2) * (∫ z in (0 : ℝ)..(1023 / 1024), fNeg z)
      ≤ (cGauss / 2) * ∫ z in ε..(1 - ε),
          (fK z / √(1 - z ^ 6)) * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) := by
    have hm := mul_le_mul_of_nonneg_left hI_lower_fNeg (div_nonneg cGauss_pos.le zero_le_two)
    linarith
  dsimp only [fK, fPos, fNeg] at hI_le hI_ge hmesh_pos hmesh_neg htail_pos
  exact ⟨by linarith, by linarith⟩

private lemma checkEnvLow_sound {k l' : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 0 ∨ l' = 2 ∨ l' = 4) (hchk : checkEnvLow k l' = true)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ k l' ε x - cCenter k l' ε|
      ≤ (((nearGaussEnv k l').1 : ℝ) + ((nearGaussEnv k l').2.1 : ℝ) * |x|)
          / (nearGaussScale6 : ℝ)
        + 20000 * √ε * (1 + x ^ 2) := by
  have hε4 : ε ≤ 1 / 4 := by linarith
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hc_gt : (nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ) < cGauss := cGauss_gt
  have hS6_pos : (0 : ℝ) < (nearGaussScale6 : ℝ) := by unfold nearGaussScale6; norm_num
  unfold checkEnvLow at hchk
  set kc := nearGaussKCoeffs k l'
  set env := nearGaussEnv k l'
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hchk
  obtain ⟨⟨⟨⟨hk3_pos, hktLo_nn⟩, _⟩, hB_zero⟩, hfin⟩ := hchk
  obtain ⟨hI_upper, hI_lower⟩ := checkEnvLow_int_bounds hk hl' hk3_pos hktLo_nn hε0 hε_hi x
  set ktHiI : Int := 6 * (max (kc.1 * 1023 ^ (5 - l') * 1024 ^ (12 + l'))
        (kc.1 * 1024 ^ (5 - l') * 1024 ^ (12 + l'))
      + max (kc.2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k))
        (kc.2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
      + kc.2.2 * 1024 ^ 17)
  set gDen : Int := 2 * (6 - (l' : Int)) * (12 - (k : Int)) * 100
  have hgDen_pos : 0 < gDen := by
    dsimp only [gDen]; rcases hk with rfl | rfl <;> rcases hl' with rfl | rfl | rfl <;> decide
  have hg_lo : (((9 * nearGaussCLo) / gDen : Int) : ℝ) / (nearGaussScale6 : ℝ)
      ≤ (9 * cGauss) / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ))) := by
    have h1 := ediv_le_div (9 * nearGaussCLo) hgDen_pos
    have h2 := div_le_div_of_nonneg_right h1 hS6_pos.le
    refine h2.trans ?_
    have hrew : ((9 * nearGaussCLo : Int) : ℝ) / (gDen : ℝ) / (nearGaussScale6 : ℝ)
        = 9 * ((nearGaussCLo : ℝ) / (nearGaussScale8 : ℝ))
            / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ))) := by
      dsimp only [gDen]; unfold nearGaussCLo nearGaussScale6 nearGaussScale8
      rcases hk with rfl | rfl <;> rcases hl' with rfl | rfl | rfl <;> (push_cast; norm_num)
    rw [hrew]
    have hden_pos : 0 < 2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)) := by
      rcases hk with rfl | rfl <;> rcases hl' with rfl | rfl | rfl <;> norm_num
    exact div_le_div_of_nonneg_right (by linarith) hden_pos.le
  have hg_hi : (9 * cGauss) / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)))
      ≤ (intCeilDiv (9 * nearGaussCHi) gDen : ℝ) / (nearGaussScale6 : ℝ) := by
    have hden_pos : 0 < 2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)) := by
      rcases hk with rfl | rfl <;> rcases hl' with rfl | rfl | rfl <;> norm_num
    have h1 : (9 * cGauss) / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)))
        ≤ 9 * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
            / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ))) :=
      div_le_div_of_nonneg_right (by linarith) hden_pos.le
    refine h1.trans ?_
    have hrew : 9 * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
          / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)))
        = ((9 * nearGaussCHi : Int) : ℝ) / (gDen : ℝ) / (nearGaussScale6 : ℝ) := by
      dsimp only [gDen]; unfold nearGaussCHi nearGaussScale6 nearGaussScale8
      rcases hk with rfl | rfl <;> rcases hl' with rfl | rfl | rfl <;> (push_cast; norm_num)
    rw [hrew]
    exact div_le_div_of_nonneg_right (div_le_intCeilDiv _ hgDen_pos) hS6_pos.le
  set core := (9 * cGauss) / (2 * (6 - (l' : ℝ)) * (12 - (k : ℝ)))
    - (cGauss / 2) * ∫ z in ε..(1 - ε),
        (nearGaussK6z5 k l' z / √(1 - z ^ 6))
          * Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
  have hcore_diff := kernelJ_decomp_low hk hl' hε0 hε4 x
  set loE : Int := (9 * nearGaussCLo) / gDen
    - (intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowPos k l') nearGaussN)
        (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18)
      + intCeilDiv (nearGaussCHi * ktHiI * nearGaussTailFacUb)
        (2 * nearGaussScale8 * 13440 * 1024 ^ 17))
  set hiE : Int := intCeilDiv (9 * nearGaussCHi) gDen
    + intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellLowNeg k l') nearGaussN)
        (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18)
  have hcore_lo : (loE : ℝ) / (nearGaussScale6 : ℝ) ≤ core := by
    dsimp only [loE, core]; push_cast
    rw [sub_div, add_div]
    linarith [hg_lo, hI_upper]
  have hcore_hi : core ≤ (hiE : ℝ) / (nearGaussScale6 : ℝ) := by
    dsimp only [hiE, core]; push_cast
    rw [add_div]
    linarith [hg_hi, hI_lower]
  have hcore_env : |core - cCenter k l' ε|
      ≤ ((env.1 : ℝ) + (env.2.1 : ℝ) * |x|) / (nearGaussScale6 : ℝ) := by
    rw [hB_zero, Int.cast_zero, zero_mul, add_zero]
    rcases hl' with rfl | rfl | rfl
    · simp only [↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hfin
      have h2A : (hiE : ℝ) - (loE : ℝ) ≤ 2 * (env.1 : ℝ) := by exact_mod_cast hfin.2
      have hc0 : cCenter k 0 ε = ((loE : ℝ) + (hiE : ℝ)) / (2 * (nearGaussScale6 : ℝ)) := by
        unfold cCenter; dsimp only [loE, hiE, gDen, ktHiI, kc]; simp
      rw [hc0, abs_le]
      have h1 : -((env.1 : ℝ) / (nearGaussScale6 : ℝ))
          ≤ (loE : ℝ) / (nearGaussScale6 : ℝ)
            - ((loE : ℝ) + (hiE : ℝ)) / (2 * (nearGaussScale6 : ℝ)) := by
        field_simp [hS6_pos.ne']; linarith
      have h2 : (hiE : ℝ) / (nearGaussScale6 : ℝ)
            - ((loE : ℝ) + (hiE : ℝ)) / (2 * (nearGaussScale6 : ℝ))
          ≤ (env.1 : ℝ) / (nearGaussScale6 : ℝ) := by
        field_simp [hS6_pos.ne']; linarith
      constructor <;> linarith
    · simp only [OfNat.ofNat_ne_zero, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hfin
      have hh1 : (hiE : ℝ) - (env.2.2 : ℝ) ≤ (env.1 : ℝ) := by exact_mod_cast hfin.1
      have hh2 : (env.2.2 : ℝ) - (loE : ℝ) ≤ (env.1 : ℝ) := by exact_mod_cast hfin.2
      rw [cCenter_eq_of_mem_24 k (Or.inl rfl) ε, abs_le]
      dsimp only [env] at hh1 hh2 ⊢
      constructor
      · have : -(((nearGaussEnv k 2).1 : ℝ) / (nearGaussScale6 : ℝ))
            ≤ (loE : ℝ) / (nearGaussScale6 : ℝ)
              - ((nearGaussEnv k 2).2.2 : ℝ) / (nearGaussScale6 : ℝ) := by
          field_simp [hS6_pos.ne']; linarith
        linarith
      · have : (hiE : ℝ) / (nearGaussScale6 : ℝ)
              - ((nearGaussEnv k 2).2.2 : ℝ) / (nearGaussScale6 : ℝ)
            ≤ ((nearGaussEnv k 2).1 : ℝ) / (nearGaussScale6 : ℝ) := by
          field_simp [hS6_pos.ne']; linarith
        linarith
    · simp only [OfNat.ofNat_ne_zero, ↓reduceIte, Bool.and_eq_true, decide_eq_true_eq] at hfin
      have hh1 : (hiE : ℝ) - (env.2.2 : ℝ) ≤ (env.1 : ℝ) := by exact_mod_cast hfin.1
      have hh2 : (env.2.2 : ℝ) - (loE : ℝ) ≤ (env.1 : ℝ) := by exact_mod_cast hfin.2
      rw [cCenter_eq_of_mem_24 k (Or.inr rfl) ε, abs_le]
      dsimp only [env] at hh1 hh2 ⊢
      constructor
      · have : -(((nearGaussEnv k 4).1 : ℝ) / (nearGaussScale6 : ℝ))
            ≤ (loE : ℝ) / (nearGaussScale6 : ℝ)
              - ((nearGaussEnv k 4).2.2 : ℝ) / (nearGaussScale6 : ℝ) := by
          field_simp [hS6_pos.ne']; linarith
        linarith
      · have : (hiE : ℝ) / (nearGaussScale6 : ℝ)
              - ((nearGaussEnv k 4).2.2 : ℝ) / (nearGaussScale6 : ℝ)
            ≤ ((nearGaussEnv k 4).1 : ℝ) / (nearGaussScale6 : ℝ) := by
          field_simp [hS6_pos.ne']; linarith
        linarith
  have htri := abs_sub_le (kernelJ k l' ε x) core (cCenter k l' ε)
  linarith

private lemma cellHigh_head_sum {k l' idxCut : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 6 ∨ l' = 8) (hidx_lt : idxCut < 256)
    (hk1_pos : 0 < (nearGaussKCoeffs k l').1)
    (hk3_pos : 0 < (nearGaussKCoeffs k l').2.2) :
    let kc := nearGaussKCoeffs k l'
    let gHead (z : ℝ) : ℝ :=
      ((6 / 13440 : ℝ) * ((kc.1 : ℝ) * z ^ (8 - l') + (kc.2.1 : ℝ) * z ^ (14 - k)
        + (kc.2.2 : ℝ) * z ^ 20)) / (1 - z ^ 6)
    ContinuousOn gHead (Set.Icc 0 (zKnot idxCut)) ∧
    (∀ z ∈ Set.Icc 0 (zKnot idxCut), 0 ≤ gHead z) ∧
    (∫ z in (0 : ℝ)..(zKnot idxCut), gHead z)
      ≤ (6 * 1023 * (sumIntRange (cellHighHead k l') idxCut : ℝ))
          / (13440 * (nearGaussD : ℝ) ^ 21 * (nearGaussScale6 : ℝ) ^ 2) := by
  intro kc gHead
  set zCut := zKnot idxCut
  have hzCut_end : zCut ≤ 1023 / 1024 := by rw [← zKnot_end]; exact zKnot_mono hidx_lt.le
  have hl468 : l' = 4 ∨ l' = 6 ∨ l' = 8 := by rcases hl' with rfl | rfl <;> simp
  have hl5 : l' = 0 ∨ l' = 2 ∨ l' = 4 ∨ l' = 6 ∨ l' = 8 := by rcases hl' with rfl | rfl <;> simp
  have hgHead_cont : ContinuousOn gHead (Set.Icc 0 zCut) := by
    dsimp only [gHead]
    refine ContinuousOn.div (by fun_prop) (by fun_prop) fun z hz ↦ ?_
    have hz_lt1 : z < 1 := hz.2.trans_lt (by linarith)
    exact (sub_pos.2 (pow_lt_one₀ hz.1 hz_lt1 (by decide))).ne'
  have hgHead_nn : ∀ z ∈ Set.Icc 0 zCut, 0 ≤ gHead z := fun z hz ↦ by
    rcases hz.1.eq_or_lt with rfl | hz_pos
    · dsimp only [gHead]
      have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
      rcases hl' with rfl | rfl
      · rcases hk with rfl | rfl <;> norm_num
      · rcases hk with rfl | rfl <;> (norm_num; linarith)
    · have hz_lt1 : z < 1 := hz.2.trans_lt (by linarith)
      have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz_pos.le hz_lt1 (by decide))
      have hK_pos := nearGaussK6z5_pos hk hl468 hz_pos hz_lt1.le
      dsimp only [gHead, kc]
      rw [← z3_mul_nearGaussK6z5 hk hl5 hz_pos.ne']
      positivity
  have hhead_cell : ∀ i < idxCut,
      ∫ z in (zKnot i)..(zKnot (i + 1)), gHead z
        ≤ (6 * 1023 * (cellHighHead k l' i : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 21 * (nearGaussScale6 : ℝ) ^ 2) := fun i hi ↦ by
    have hzi_le : zKnot i ≤ zKnot (i + 1) := zKnot_mono (Nat.le_succ i)
    have hsub_i : Set.Icc (zKnot i) (zKnot (i + 1)) ⊆ Set.Icc 0 zCut :=
      fun _ hz ↦ ⟨(by unfold zKnot; positivity : 0 ≤ zKnot i).trans hz.1,
        hz.2.trans (zKnot_mono (by omega : i + 1 ≤ idxCut))⟩
    have hpt : ∀ z ∈ Set.Icc (zKnot i) (zKnot (i + 1)),
        gHead z ≤ (6 * (cellHighHead k l' i : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 20 * (nearGaussScale6 : ℝ) ^ 2) := fun z hz ↦ by
      set D : ℝ := (nearGaussD : ℝ)
      have hD_val : D = 262144 := by dsimp only [D, nearGaussD]; norm_num
      set u := z * D
      have hu_lo : 1023 * (i : ℝ) ≤ u := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]; linarith [hz.1]
      have hu_hi : u ≤ 1023 * ((i : ℝ) + 1) := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]
        have : ((i + 1 : ℕ) : ℝ) = (i : ℝ) + 1 := Nat.cast_succ i
        linarith [hz.2]
      have hua0 : 0 ≤ 1023 * (i : ℝ) := by positivity
      have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
      have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
      have h1_hi : (kc.1 : ℝ) * D ^ (12 + l') * u ^ (8 - l')
          ≤ (kc.1 : ℝ) * (1023 * ((i : ℝ) + 1)) ^ (8 - l') * D ^ (12 + l') := by
        have hp := pow_le_pow_left₀ (hua0.trans hu_lo) hu_hi (8 - l')
        have hcD : 0 ≤ (kc.1 : ℝ) * D ^ (12 + l') :=
          mul_nonneg hk1R.le (pow_nonneg (by rw [hD_val]; norm_num) _)
        calc (kc.1 : ℝ) * D ^ (12 + l') * u ^ (8 - l')
            ≤ (kc.1 : ℝ) * D ^ (12 + l') * (1023 * ((i : ℝ) + 1)) ^ (8 - l') :=
              mul_le_mul_of_nonneg_left hp hcD
          _ = (kc.1 : ℝ) * (1023 * ((i : ℝ) + 1)) ^ (8 - l') * D ^ (12 + l') := by ring
      have h2 := monom_mem_Icc ((kc.2.1 : ℝ) * D ^ (6 + k)) (14 - k) hua0 hu_lo hu_hi
      have h3_hi : (kc.2.2 : ℝ) * u ^ 20 ≤ (kc.2.2 : ℝ) * (1023 * ((i : ℝ) + 1)) ^ 20 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua0.trans hu_lo) hu_hi 20) hk3R.le
      have hnum_u : D ^ 20 * ((kc.1 : ℝ) * z ^ (8 - l') + (kc.2.1 : ℝ) * z ^ (14 - k)
            + (kc.2.2 : ℝ) * z ^ 20)
          = (kc.1 : ℝ) * D ^ (12 + l') * u ^ (8 - l')
            + ((kc.2.1 : ℝ) * D ^ (6 + k)) * u ^ (14 - k) + (kc.2.2 : ℝ) * u ^ 20 := by
        dsimp only [u]; rw [hD_val]
        rcases hl' with rfl | rfl <;> rcases hk with rfl | rfl <;> (norm_num; ring)
      have hw := inv_sqrt_one_sub_z6_le (by omega : i + 1 ≤ 256)
        ((by unfold zKnot; positivity : 0 ≤ zKnot i).trans hz.1) hz.2
      have hz_lt1 : z < 1 := (hsub_i hz).2.trans_lt (by linarith)
      have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2
        (pow_lt_one₀ ((hsub_i hz).1) hz_lt1 (by decide))
      have hw2 : 1 / (1 - z ^ 6)
          ≤ ((nearGaussWUb.getD (i + 1) 0 : ℝ) / (nearGaussScale6 : ℝ)) ^ 2 := by
        have hsq : 1 / (1 - z ^ 6) = (1 / √(1 - z ^ 6)) ^ 2 := by
          rw [div_pow, one_pow, Real.sq_sqrt h1z6.le]
        rw [hsq]; exact pow_le_pow_left₀ (by positivity) hw 2
      unfold cellHighHead
      dsimp only [gHead, kc] at hnum_u h1_hi h2 h3_hi ⊢
      set numHiI : Int := (nearGaussKCoeffs k l').1 * (1023 * ((i : Int) + 1)) ^ (8 - l')
          * nearGaussD ^ (12 + l')
        + max ((nearGaussKCoeffs k l').2.1 * (1023 * (i : Int)) ^ (14 - k)
            * nearGaussD ^ (6 + k))
          ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : Int) + 1)) ^ (14 - k)
            * nearGaussD ^ (6 + k))
        + (nearGaussKCoeffs k l').2.2 * (1023 * ((i : Int) + 1)) ^ 20
      have hnum_le : ((nearGaussKCoeffs k l').1 : ℝ) * z ^ (8 - l')
            + ((nearGaussKCoeffs k l').2.1 : ℝ) * z ^ (14 - k)
            + ((nearGaussKCoeffs k l').2.2 : ℝ) * z ^ 20
          ≤ (numHiI : ℝ) / D ^ 20 := by
        rw [le_div_iff₀ (by rw [hD_val]; positivity), mul_comm, hnum_u]
        dsimp only [numHiI, D]; push_cast
        have hm2 : ((nearGaussKCoeffs k l').2.1 : ℝ) * (nearGaussD : ℝ) ^ (6 + k) * u ^ (14 - k)
            ≤ max ((nearGaussKCoeffs k l').2.1 * (1023 * (i : ℝ)) ^ (14 - k)
                * (nearGaussD : ℝ) ^ (6 + k))
              ((nearGaussKCoeffs k l').2.1 * (1023 * ((i : ℝ) + 1)) ^ (14 - k)
                * (nearGaussD : ℝ) ^ (6 + k)) := by
          simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
        linarith
      have hnum_nn : 0 ≤ (6 / 13440 : ℝ) * (((nearGaussKCoeffs k l').1 : ℝ) * z ^ (8 - l')
          + ((nearGaussKCoeffs k l').2.1 : ℝ) * z ^ (14 - k)
          + ((nearGaussKCoeffs k l').2.2 : ℝ) * z ^ 20) := by
        have hg0 := hgHead_nn z (hsub_i hz)
        dsimp only [gHead, kc] at hg0
        exact ((div_nonneg_iff.1 hg0).resolve_right
          fun h ↦ absurd h.2 (not_le_of_gt h1z6)).1
      rw [div_eq_mul_one_div]
      calc (6 / 13440 : ℝ) * (((nearGaussKCoeffs k l').1 : ℝ) * z ^ (8 - l')
              + ((nearGaussKCoeffs k l').2.1 : ℝ) * z ^ (14 - k)
              + ((nearGaussKCoeffs k l').2.2 : ℝ) * z ^ 20) * (1 / (1 - z ^ 6))
          ≤ ((6 / 13440 : ℝ) * ((numHiI : ℝ) / D ^ 20))
            * (((nearGaussWUb.getD (i + 1) 0 : ℝ) / (nearGaussScale6 : ℝ)) ^ 2) :=
            mul_le_mul (mul_le_mul_of_nonneg_left hnum_le (by norm_num)) hw2
              (by positivity)
              (le_trans hnum_nn (mul_le_mul_of_nonneg_left hnum_le (by norm_num)))
        _ = (6 * ((numHiI * nearGaussWUb.getD (i + 1) 0 ^ 2 : Int) : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 20 * (nearGaussScale6 : ℝ) ^ 2) := by
            dsimp only [D]; push_cast; ring
    have hm := intervalIntegral.integral_mono_on hzi_le
      (iInt_Icc hzi_le (hgHead_cont.mono hsub_i))
      (iInt_Icc hzi_le continuousOn_const) hpt
    rw [intervalIntegral.integral_const, smul_eq_mul, zKnot_sub] at hm
    exact hm.trans_eq (by unfold nearGaussD; push_cast; ring)
  refine ⟨hgHead_cont, hgHead_nn, ?_⟩
  rw [← zKnot_zero, integral_zKnot_range (Nat.zero_le idxCut)
    (by rw [zKnot_zero]; exact hgHead_cont)]
  simp only [Nat.sub_zero, zero_add]
  rw [sumIntRange_eq_sum, Finset.mul_sum, Finset.sum_div]
  exact Finset.sum_le_sum fun i hi ↦ hhead_cell i (Finset.mem_range.1 hi)

private lemma cellHigh_tail_mesh {k l' idxCut : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 6 ∨ l' = 8) (hidx_pos : 0 < idxCut) (hidx_lt : idxCut < 256)
    (hk1_pos : 0 < (nearGaussKCoeffs k l').1)
    (hk3_pos : 0 < (nearGaussKCoeffs k l').2.2) :
    (cGauss / 2) * (∫ z in (zKnot idxCut)..(1023 / 1024),
        nearGaussK6z5 k l' z / √(1 - z ^ 6))
      ≤ (intCeilDiv (nearGaussCHi * 1023 * sumIntRange (cellHighTail k l' idxCut)
          (nearGaussN - idxCut))
          (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18) : ℝ) / (nearGaussScale6 : ℝ) := by
  have hc_pos : 0 < cGauss := cGauss_pos
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hS6_pos : (0 : ℝ) < (nearGaussScale6 : ℝ) := by unfold nearGaussScale6; norm_num
  set kc := nearGaussKCoeffs k l'
  set zCut := zKnot idxCut
  have hzCut_pos : 0 < zCut := by
    dsimp only [zCut]; unfold zKnot
    have : (0 : ℝ) < (idxCut : ℝ) := Nat.cast_pos.2 hidx_pos
    positivity
  have hzCut_end : zCut ≤ 1023 / 1024 := by rw [← zKnot_end]; exact zKnot_mono hidx_lt.le
  have hl468 : l' = 4 ∨ l' = 6 ∨ l' = 8 := by rcases hl' with rfl | rfl <;> simp
  have hl5 : l' = 0 ∨ l' = 2 ∨ l' = 4 ∨ l' = 6 ∨ l' = 8 := by rcases hl' with rfl | rfl <;> simp
  let fTail (z : ℝ) : ℝ := nearGaussK6z5 k l' z / √(1 - z ^ 6)
  have hfTail_cont : ContinuousOn fTail (Set.Icc zCut (1023 / 1024)) := by
    dsimp only [fTail]
    refine ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (hzCut_pos.le.trans hz.1)
        (by linarith [hz.2]) (by decide)))).ne'
    unfold nearGaussK6z5
    rcases hl' with rfl | rfl <;>
      (simp only [Nat.reduceLeDiff, ↓reduceIte];
       refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
         (by fun_prop));
       exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
         pow_ne_zero _ (lt_of_lt_of_le hzCut_pos hz.1).ne')
  have htail_cell : ∀ j < 256 - idxCut,
      ∫ z in (zKnot (idxCut + j))..(zKnot (idxCut + j + 1)), fTail z
        ≤ (1023 * (cellHighTail k l' idxCut j : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) := fun j hj ↦ by
    set i := idxCut + j
    have hi_pos : 0 < i := by omega
    have hi_lt : i < 256 := by omega
    have hzi_le : zKnot i ≤ zKnot (i + 1) := zKnot_mono (Nat.le_succ i)
    have hsub_i : Set.Icc (zKnot i) (zKnot (i + 1)) ⊆ Set.Icc zCut (1023 / 1024) :=
      fun _ hz ↦ ⟨(zKnot_mono (Nat.le_add_right idxCut j)).trans hz.1,
        hz.2.trans ((zKnot_mono (by omega : i + 1 ≤ 256)).trans (by rw [zKnot_end]))⟩
    have hpt : ∀ z ∈ Set.Icc (zKnot i) (zKnot (i + 1)),
        fTail z ≤ (cellHighTail k l' idxCut j : ℝ)
            / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) := fun z hz ↦ by
      set D : ℝ := (nearGaussD : ℝ)
      have hD_val : D = 262144 := by dsimp only [D, nearGaussD]; norm_num
      set u := z * D
      have hu_lo : 1023 * (i : ℝ) ≤ u := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]; linarith [hz.1]
      have hu_hi : u ≤ 1023 * ((i : ℝ) + 1) := by
        dsimp only [u]; unfold zKnot at hz; rw [hD_val]
        have : ((i + 1 : ℕ) : ℝ) = (i : ℝ) + 1 := Nat.cast_succ i
        linarith [hz.2]
      have hua_pos : 0 < 1023 * (i : ℝ) := by
        have : (0 : ℝ) < (i : ℝ) := Nat.cast_pos.2 hi_pos; positivity
      have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
      have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
      have ht1_le : (kc.1 : ℝ) * D ^ (17 + l' - 5) / u ^ (l' - 5)
          ≤ (intCeilDiv (kc.1 * nearGaussD ^ (17 + l' - 5))
              ((1023 * (i : Int)) ^ (l' - 5)) : ℝ) := by
        have hupow : (1023 * (i : ℝ)) ^ (l' - 5) ≤ u ^ (l' - 5) :=
          pow_le_pow_left₀ hua_pos.le hu_lo (l' - 5)
        have h1 : (kc.1 : ℝ) * D ^ (17 + l' - 5) / u ^ (l' - 5)
            ≤ (kc.1 : ℝ) * D ^ (17 + l' - 5) / (1023 * (i : ℝ)) ^ (l' - 5) :=
          div_le_div_of_nonneg_left (by rw [hD_val]; positivity)
            (pow_pos hua_pos _) hupow
        refine h1.trans ?_
        have hden_int_pos : 0 < (1023 * (i : Int)) ^ (l' - 5) :=
          pow_pos (by omega : 0 < 1023 * (i : Int)) _
        have hcast : (kc.1 : ℝ) * D ^ (17 + l' - 5) / (1023 * (i : ℝ)) ^ (l' - 5)
            = ((kc.1 * nearGaussD ^ (17 + l' - 5) : Int) : ℝ)
                / (((1023 * (i : Int)) ^ (l' - 5) : Int) : ℝ) := by
          dsimp only [D]; push_cast; rfl
        rw [hcast]
        exact div_le_intCeilDiv _ hden_int_pos
      have h2 := monom_mem_Icc ((kc.2.1 : ℝ) * D ^ (6 + k)) (11 - k) hua_pos.le hu_lo hu_hi
      have h3_hi : (kc.2.2 : ℝ) * u ^ 17 ≤ (kc.2.2 : ℝ) * (1023 * ((i : ℝ) + 1)) ^ 17 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (hua_pos.le.trans hu_lo) hu_hi 17) hk3R.le
      have hz_pos : 0 < z := lt_of_lt_of_le hzCut_pos (hsub_i hz).1
      have hfK_u : (13440 * D ^ 17) * nearGaussK6z5 k l' z
          = 6 * ((kc.1 : ℝ) * D ^ (17 + l' - 5) / u ^ (l' - 5)
            + ((kc.2.1 : ℝ) * D ^ (6 + k)) * u ^ (11 - k) + (kc.2.2 : ℝ) * u ^ 17) := by
        have h3z := z3_mul_nearGaussK6z5 hk hl5 hz_pos.ne'
        dsimp only [u, kc] at h3z ⊢; rw [hD_val]
        rcases hl' with rfl | rfl <;> rcases hk with rfl | rfl <;>
          (norm_num at h3z ⊢; field_simp [hz_pos.ne'] at h3z ⊢; linarith)
      have hw := inv_sqrt_one_sub_z6_le (by omega : i + 1 ≤ 256) hz_pos.le hz.2
      unfold cellHighTail
      dsimp only [fTail, kc, i] at hfK_u ht1_le h2 h3_hi ⊢
      set hiI : Int := 6 * (intCeilDiv ((nearGaussKCoeffs k l').1 * nearGaussD ^ (17 + l' - 5))
            ((1023 * ((idxCut + j : ℕ) : Int)) ^ (l' - 5))
        + max ((nearGaussKCoeffs k l').2.1 * (1023 * ((idxCut + j : ℕ) : Int)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
          ((nearGaussKCoeffs k l').2.1 * (1023 * (((idxCut + j : ℕ) : Int) + 1)) ^ (11 - k)
            * nearGaussD ^ (6 + k))
        + (nearGaussKCoeffs k l').2.2 * (1023 * (((idxCut + j : ℕ) : Int) + 1)) ^ 17)
      have hK_le : nearGaussK6z5 k l' z ≤ (hiI : ℝ) / (13440 * D ^ 17) := by
        rw [le_div_iff₀ (by rw [hD_val]; norm_num), mul_comm, hfK_u]
        dsimp only [hiI, D]; push_cast
        have hm2 : ((nearGaussKCoeffs k l').2.1 : ℝ) * (nearGaussD : ℝ) ^ (6 + k) * u ^ (11 - k)
            ≤ max ((nearGaussKCoeffs k l').2.1 * (1023 * ((idxCut : ℝ) + (j : ℝ))) ^ (11 - k)
                * (nearGaussD : ℝ) ^ (6 + k))
              ((nearGaussKCoeffs k l').2.1 * (1023 * ((idxCut : ℝ) + (j : ℝ) + 1)) ^ (11 - k)
                * (nearGaussD : ℝ) ^ (6 + k)) := by
          simpa [i, Nat.cast_add, mul_assoc, mul_comm, mul_left_comm] using h2.2
        have h3' : ((nearGaussKCoeffs k l').2.2 : ℝ) * u ^ 17
            ≤ ((nearGaussKCoeffs k l').2.2 : ℝ) * (1023 * ((idxCut : ℝ) + (j : ℝ) + 1)) ^ 17 := by
          simpa [i, Nat.cast_add] using h3_hi
        have ht1' : ((nearGaussKCoeffs k l').1 : ℝ) * (nearGaussD : ℝ) ^ (17 + l' - 5)
              / u ^ (l' - 5)
            ≤ (intCeilDiv ((nearGaussKCoeffs k l').1 * nearGaussD ^ (17 + l' - 5))
                ((1023 * ((idxCut : Int) + (j : Int))) ^ (l' - 5)) : ℝ) := by
          simpa [i, D, Nat.cast_add] using ht1_le
        linarith
      have hK_pos := nearGaussK6z5_pos hk hl468 hz_pos ((hsub_i hz).2.trans (by norm_num))
      rw [div_eq_mul_one_div]
      calc nearGaussK6z5 k l' z * (1 / √(1 - z ^ 6))
          ≤ ((hiI : ℝ) / (13440 * D ^ 17))
            * ((nearGaussWUb.getD (idxCut + j + 1) 0 : ℝ) / (nearGaussScale6 : ℝ)) :=
            mul_le_mul hK_le hw (one_div_nonneg.2 (Real.sqrt_nonneg _)) (hK_pos.le.trans hK_le)
        _ = ((hiI * nearGaussWUb.getD (idxCut + j + 1) 0 : Int) : ℝ)
            / (13440 * (nearGaussD : ℝ) ^ 17 * (nearGaussScale6 : ℝ)) := by
            dsimp only [D]; push_cast; ring
    have hm := intervalIntegral.integral_mono_on hzi_le
      (iInt_Icc hzi_le (hfTail_cont.mono hsub_i))
      (iInt_Icc hzi_le continuousOn_const) hpt
    rw [intervalIntegral.integral_const, smul_eq_mul, zKnot_sub] at hm
    exact hm.trans_eq (by unfold nearGaussD; push_cast; ring)
  change (cGauss / 2) * (∫ z in zCut..(1023 / 1024), fTail z) ≤ _
  rw [← zKnot_end,
    integral_zKnot_range hidx_lt.le (by rw [zKnot_end]; exact hfTail_cont)]
  have hsum_le : (∑ j ∈ Finset.range (256 - idxCut),
        ∫ z in (zKnot (idxCut + j))..(zKnot (idxCut + j + 1)), fTail z)
      ≤ (1023 * (sumIntRange (cellHighTail k l' idxCut) (nearGaussN - idxCut) : ℝ))
          / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)) := by
    unfold nearGaussN; rw [sumIntRange_eq_sum, Finset.mul_sum, Finset.sum_div]
    exact Finset.sum_le_sum fun j hj ↦ htail_cell j (Finset.mem_range.1 hj)
  have hnn_int : 0 ≤ ∑ j ∈ Finset.range (256 - idxCut),
      ∫ z in (zKnot (idxCut + j))..(zKnot (idxCut + j + 1)), fTail z :=
    Finset.sum_nonneg fun j hj ↦ by
      have hj' : j < 256 - idxCut := Finset.mem_range.1 hj
      rw [intervalIntegral.integral_of_le (zKnot_mono (Nat.le_succ _))]
      refine setIntegral_nonneg measurableSet_Ioc fun z hz ↦ ?_
      have hz0 : 0 < z := lt_of_lt_of_le hzCut_pos
        ((zKnot_mono (Nat.le_add_right idxCut j)).trans hz.1.le)
      have hz1 : z ≤ 1 := hz.2.trans
        ((zKnot_mono (by omega : idxCut + j + 1 ≤ 256)).trans (by rw [zKnot_end]; norm_num))
      exact div_nonneg (nearGaussK6z5_pos hk hl468 hz0 hz1).le (Real.sqrt_nonneg _)
  have h1 : (cGauss / 2) * (∑ j ∈ Finset.range (256 - idxCut),
        ∫ z in (zKnot (idxCut + j))..(zKnot (idxCut + j + 1)), fTail z)
      ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * ((1023 * (sumIntRange (cellHighTail k l' idxCut) (nearGaussN - idxCut) : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ))) :=
    mul_le_mul cGauss_half_le hsum_le hnn_int (by unfold nearGaussCHi nearGaussScale8; positivity)
  refine h1.trans ?_
  have hrew : ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
        * ((1023 * (sumIntRange (cellHighTail k l' idxCut) (nearGaussN - idxCut) : ℝ))
          / (13440 * (nearGaussD : ℝ) ^ 18 * (nearGaussScale6 : ℝ)))
      = (((nearGaussCHi * 1023
            * sumIntRange (cellHighTail k l' idxCut) (nearGaussN - idxCut) : Int) : ℝ)
          / ((2 * nearGaussScale8 * 13440 * nearGaussD ^ 18 : Int) : ℝ))
          / (nearGaussScale6 : ℝ) := by push_cast; ring
  rw [hrew]
  exact div_le_div_of_nonneg_right
    (div_le_intCeilDiv _ (by unfold nearGaussScale8 nearGaussD; norm_num)) hS6_pos.le

private lemma checkEnvHigh_sound {k l' : ℕ} (hk : k = 2 ∨ k = 4)
    (hl' : l' = 6 ∨ l' = 8)
    (hchk : checkEnvHigh k l' (if l' = 6 then 128 else 129) = true)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ k l' ε x - cCenter k l' ε|
      ≤ (((nearGaussEnv k l').1 : ℝ) + ((nearGaussEnv k l').2.1 : ℝ) * |x|)
          / (nearGaussScale6 : ℝ)
        + 20000 * √ε * (1 + x ^ 2) := by
  have hε4 : ε ≤ 1 / 4 := by linarith
  have hε1024 : ε < 1 / 1024 := by linarith
  have hc_pos : 0 < cGauss := cGauss_pos
  have hc_lt : cGauss < (nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ) := cGauss_lt
  have hS6_pos : (0 : ℝ) < (nearGaussScale6 : ℝ) := by unfold nearGaussScale6; norm_num
  have hS8_pos : (0 : ℝ) < (nearGaussScale8 : ℝ) := by unfold nearGaussScale8; norm_num
  set idxCut : ℕ := if l' = 6 then 128 else 129
  have hidx_pos : 0 < idxCut := by dsimp only [idxCut]; split_ifs <;> decide
  have hidx_lt : idxCut < 256 := by dsimp only [idxCut]; split_ifs <;> decide
  unfold checkEnvHigh at hchk
  set kc := nearGaussKCoeffs k l'
  set env := nearGaussEnv k l'
  dsimp only at hchk
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at hchk
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, hk1_pos⟩, hk3_pos⟩, _⟩, hsumH_nn⟩, hsumT_nn⟩, hktHi_nn⟩, hB_ineq⟩,
    hA_ineq⟩ := hchk
  set zCut := zKnot idxCut
  have hε_zCut : ε ≤ zCut := by
    dsimp only [zCut, idxCut]; unfold zKnot; split_ifs <;> linarith
  have hzCut_end : zCut ≤ 1023 / 1024 := by
    rw [← zKnot_end]; exact zKnot_mono hidx_lt.le
  have hzCut_hi : zCut ≤ 1 - ε := hzCut_end.trans (by linarith)
  have hl468 : l' = 4 ∨ l' = 6 ∨ l' = 8 := by rcases hl' with rfl | rfl <;> simp
  have hl5 : l' = 0 ∨ l' = 2 ∨ l' = 4 ∨ l' = 6 ∨ l' = 8 := by
    rcases hl' with rfl | rfl <;> simp
  let fInt (z : ℝ) : ℝ := (nearGaussK6z5 k l' z / √(1 - z ^ 6))
    * (1 - Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
  have hfInt_cont : ContinuousOn fInt (Set.Icc ε (1 - ε)) := by
    dsimp only [fInt]
    refine ContinuousOn.mul (ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
        (by linarith [hz.2]) (by decide)))).ne')
      (continuousOn_const.sub (ContinuousOn.rexp (ContinuousOn.div (by fun_prop) (by fun_prop)
        fun z hz ↦ mul_ne_zero two_ne_zero (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide))).ne')))
    unfold nearGaussK6z5
    rcases hl' with rfl | rfl <;>
      (simp only [Nat.reduceLeDiff, ↓reduceIte];
       refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
         (by fun_prop));
       exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
         pow_ne_zero _ (lt_of_lt_of_le hε0 hz.1).ne')
  have hfInt_nn : ∀ z ∈ Set.Icc ε (1 - ε), 0 ≤ fInt z := fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z < 1 := by linarith [hz.2]
    have hK_pos := nearGaussK6z5_pos hk hl468 hz0 hz1.le
    have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))
    have he1 : Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))) ≤ 1 :=
      Real.exp_le_one_iff.2 (div_nonpos_of_nonpos_of_nonneg
        (neg_nonpos.2 (mul_nonneg (pow_nonneg hz0.le 6) (sq_nonneg x))) (by positivity))
    dsimp only [fInt]
    exact mul_nonneg (div_nonneg hK_pos.le (Real.sqrt_nonneg _)) (sub_nonneg.2 he1)
  have hsubM1 : Set.Icc ε zCut ⊆ Set.Icc ε (1 - ε) := fun _ hz ↦ ⟨hz.1, hz.2.trans hzCut_hi⟩
  have hsubM2 : Set.Icc zCut (1 - ε) ⊆ Set.Icc ε (1 - ε) := fun _ hz ↦ ⟨hε_zCut.trans hz.1, hz.2⟩
  have hsplit_main := intervalIntegral.integral_add_adjacent_intervals
    (iInt_Icc hε_zCut (hfInt_cont.mono hsubM1))
    (iInt_Icc hzCut_hi (hfInt_cont.mono hsubM2))
  -- 1. Head bound `0 ≤ (cGauss / 2) * ∫_ε^{zCut} fInt ≤ (B / 10^6) * |x|`:
  obtain ⟨hgHead_cont, hgHead_nn, hg_sum⟩ :=
    cellHigh_head_sum hk hl' hidx_lt hk1_pos hk3_pos
  let gHead (z : ℝ) : ℝ :=
    ((6 / 13440 : ℝ) * ((kc.1 : ℝ) * z ^ (8 - l') + (kc.2.1 : ℝ) * z ^ (14 - k)
      + (kc.2.2 : ℝ) * z ^ 20)) / (1 - z ^ 6)
  have hhead_pt : ∀ z ∈ Set.Icc ε zCut,
      fInt z ≤ ((16 / 25 : ℝ) * (1 / √2) * |x|) * gHead z := fun z hz ↦ by
    have hz0 : 0 < z := lt_of_lt_of_le hε0 hz.1
    have hz1 : z < 1 := hz.2.trans_lt (by linarith)
    have h1z6 : 0 < 1 - z ^ 6 := sub_pos.2 (pow_lt_one₀ hz0.le hz1 (by decide))
    have hK_pos := nearGaussK6z5_pos hk hl468 hz0 hz1.le
    have hsub_exp : 1 - Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))
        ≤ (16 / 25 : ℝ) * √(z ^ 6 * x ^ 2 / (2 * (1 - z ^ 6))) := by
      simpa [neg_div] using one_sub_exp_neg_le_sqrt
        (by positivity : 0 ≤ z ^ 6 * x ^ 2 / (2 * (1 - z ^ 6)))
    have hsq_id : √(z ^ 6 * x ^ 2 / (2 * (1 - z ^ 6)))
        = z ^ 3 * |x| / (√2 * √(1 - z ^ 6)) := by
      have hz6_sq : z ^ 6 * x ^ 2 = (z ^ 3 * x) ^ 2 := by ring
      rw [Real.sqrt_div (by positivity), hz6_sq, Real.sqrt_sq_eq_abs, abs_mul,
        abs_of_pos (pow_pos hz0 3), Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 2)]
    dsimp only [fInt, gHead, kc]
    rw [← z3_mul_nearGaussK6z5 hk hl5 hz0.ne']
    calc (nearGaussK6z5 k l' z / √(1 - z ^ 6))
          * (1 - Real.exp (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6))))
        ≤ (nearGaussK6z5 k l' z / √(1 - z ^ 6))
          * ((16 / 25 : ℝ) * (z ^ 3 * |x| / (√2 * √(1 - z ^ 6)))) :=
          mul_le_mul_of_nonneg_left (hsub_exp.trans_eq (by rw [hsq_id])) (by positivity)
      _ = ((16 / 25 : ℝ) * (1 / √2) * |x|)
          * ((z ^ 3 * nearGaussK6z5 k l' z) / (1 - z ^ 6)) := by
          have hs2 : √(1 - z ^ 6) * √(1 - z ^ 6) = 1 - z ^ 6 := Real.mul_self_sqrt h1z6.le
          have hs0 : √(1 - z ^ 6) ≠ 0 := (Real.sqrt_pos.2 h1z6).ne'
          have h20 : (√2 : ℝ) ≠ 0 := by positivity
          field_simp [hs0, h20, h1z6.ne']
          rw [show √(1 - z ^ 6) ^ 2 = √(1 - z ^ 6) * √(1 - z ^ 6) by ring, hs2]
  have hhead_bound : (cGauss / 2) * (∫ z in ε..zCut, fInt z)
      ≤ ((env.2.1 : ℝ) * |x|) / (nearGaussScale6 : ℝ) := by
    have hsubH : Set.Icc ε zCut ⊆ Set.Icc 0 zCut := fun _ hz ↦ ⟨hε0.le.trans hz.1, hz.2⟩
    have hm1 := intervalIntegral.integral_mono_on hε_zCut
      (iInt_Icc hε_zCut (hfInt_cont.mono hsubM1))
      (iInt_Icc hε_zCut (continuousOn_const.mul (hgHead_cont.mono hsubH)))
      hhead_pt
    dsimp only [Pi.mul_apply] at hm1
    rw [intervalIntegral.integral_const_mul] at hm1
    have hm2 := integral_nonneg_le_of_subinterval hε0.le hε_zCut hgHead_cont hgHead_nn
    have hinv2 := inv_sqrt_two_le_ub
    have hsumH_nnR : (0 : ℝ) ≤ (sumIntRange (cellHighHead k l') idxCut : ℝ) := by
      exact_mod_cast hsumH_nn
    have hB_R : (48 : ℝ) * (nearGaussCHi : ℝ) * (nearGaussInvSqrt2Ub : ℝ) * 1023
          * (sumIntRange (cellHighHead k l') idxCut : ℝ)
        ≤ (25 * nearGaussScale8 * nearGaussScale6 ^ 2 * 13440 * nearGaussD ^ 21 : ℝ)
          * (env.2.1 : ℝ) := by
      exact_mod_cast hB_ineq
    have hprod_c : (cGauss / 2) * ((16 / 25 : ℝ) * (1 / √2))
        ≤ (8 / 25 : ℝ) * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
            * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)) := by
      have h1 := cGauss_half_le
      have h2 : (16 / 25 : ℝ) * (1 / √2)
          ≤ (16 / 25 : ℝ) * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)) :=
        mul_le_mul_of_nonneg_left hinv2 (by norm_num)
      calc (cGauss / 2) * ((16 / 25 : ℝ) * (1 / √2))
          ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
              * ((16 / 25 : ℝ) * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ))) :=
            mul_le_mul h1 h2 (by positivity) (by unfold nearGaussCHi nearGaussScale8; positivity)
        _ = (8 / 25 : ℝ) * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
              * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)) := by ring
    have hg_int_nn : 0 ≤ ∫ z in ε..zCut, gHead z := by
      rw [intervalIntegral.integral_of_le hε_zCut]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        hgHead_nn z ⟨hε0.le.trans hz.1.le, hz.2⟩
    calc (cGauss / 2) * (∫ z in ε..zCut, fInt z)
        ≤ (cGauss / 2) * (((16 / 25 : ℝ) * (1 / √2) * |x|) * ∫ z in (0 : ℝ)..zCut, gHead z) :=
          mul_le_mul_of_nonneg_left
            (hm1.trans (mul_le_mul_of_nonneg_left hm2 (by positivity))) (by positivity)
      _ = ((cGauss / 2) * ((16 / 25 : ℝ) * (1 / √2))) * (∫ z in (0 : ℝ)..zCut, gHead z) * |x| := by
          ring
      _ ≤ (((8 / 25 : ℝ) * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
            * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)))
          * ((6 * 1023 * (sumIntRange (cellHighHead k l') idxCut : ℝ))
            / (13440 * (nearGaussD : ℝ) ^ 21 * (nearGaussScale6 : ℝ) ^ 2))) * |x| := by
          refine mul_le_mul_of_nonneg_right ?_ (abs_nonneg x)
          exact mul_le_mul hprod_c hg_sum (hg_int_nn.trans hm2)
            (by unfold nearGaussCHi nearGaussScale8 nearGaussInvSqrt2Ub nearGaussScale6; positivity)
      _ ≤ ((env.2.1 : ℝ) * |x|) / (nearGaussScale6 : ℝ) := by
          rw [show ((env.2.1 : ℝ) * |x|) / (nearGaussScale6 : ℝ)
            = ((env.2.1 : ℝ) / (nearGaussScale6 : ℝ)) * |x| by ring]
          refine mul_le_mul_of_nonneg_right ?_ (abs_nonneg x)
          have hden_pos : (0 : ℝ) < 25 * nearGaussScale8 * nearGaussScale6 ^ 2
              * 13440 * nearGaussD ^ 21 := by
            unfold nearGaussScale8 nearGaussScale6 nearGaussD; norm_num
          have hrew : ((8 / 25 : ℝ) * ((nearGaussCHi : ℝ) / (nearGaussScale8 : ℝ))
                * ((nearGaussInvSqrt2Ub : ℝ) / (nearGaussScale6 : ℝ)))
              * ((6 * 1023 * (sumIntRange (cellHighHead k l') idxCut : ℝ))
                / (13440 * (nearGaussD : ℝ) ^ 21 * (nearGaussScale6 : ℝ) ^ 2))
              = ((48 : ℝ) * (nearGaussCHi : ℝ) * (nearGaussInvSqrt2Ub : ℝ) * 1023
                  * (sumIntRange (cellHighHead k l') idxCut : ℝ))
                / ((25 * nearGaussScale8 * nearGaussScale6 ^ 2 * 13440 * nearGaussD ^ 21 : ℝ)
                  * (nearGaussScale6 : ℝ)) := by ring
          rw [hrew, div_le_div_iff₀ (mul_pos hden_pos hS6_pos) hS6_pos]
          nlinarith [hB_R]
  -- 2. Tail bound `0 ≤ (cGauss / 2) * ∫_{zCut}^{1 - ε} fInt ≤ (itMesh + itTail) / 10^6`:
  let fTail (z : ℝ) : ℝ := nearGaussK6z5 k l' z / √(1 - z ^ 6)
  have hfTail_cont : ContinuousOn fTail (Set.Icc zCut (1 - ε)) := by
    dsimp only [fTail]
    refine ContinuousOn.div ?_ (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
      (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hε_zCut, hz.1])
        (by linarith [hz.2]) (by decide)))).ne'
    unfold nearGaussK6z5
    rcases hl' with rfl | rfl <;>
      (simp only [Nat.reduceLeDiff, ↓reduceIte];
       refine continuousOn_const.mul (ContinuousOn.add (ContinuousOn.add ?_ (by fun_prop))
         (by fun_prop));
       exact ContinuousOn.div continuousOn_const (by fun_prop) fun z hz ↦
         pow_ne_zero _ (lt_of_lt_of_le hε0 (hε_zCut.trans hz.1)).ne')
  have htail_dom : ∫ z in zCut..(1 - ε), fInt z ≤ ∫ z in zCut..(1 - ε), fTail z := by
    refine intervalIntegral.integral_mono_on hzCut_hi
      (iInt_Icc hzCut_hi (hfInt_cont.mono hsubM2))
      (iInt_Icc hzCut_hi hfTail_cont) fun z hz ↦ ?_
    have hz0 : 0 < z := lt_of_lt_of_le hε0 (hε_zCut.trans hz.1)
    have hz1 : z < 1 := by linarith [hz.2]
    have hK_pos := nearGaussK6z5_pos hk hl468 hz0 hz1.le
    dsimp only [fInt, fTail]
    exact mul_le_of_le_one_right (div_nonneg hK_pos.le (Real.sqrt_nonneg _))
      (by linarith [Real.exp_pos (-(z ^ 6 * x ^ 2) / (2 * (1 - z ^ 6)))])
  have hsubT1 : Set.Icc zCut (1023 / 1024) ⊆ Set.Icc zCut (1 - ε) :=
    fun _ hz ↦ ⟨hz.1, hz.2.trans (by linarith)⟩
  have hsubT2 : Set.Icc (1023 / 1024 : ℝ) (1 - ε) ⊆ Set.Icc zCut (1 - ε) :=
    fun _ hz ↦ ⟨hzCut_end.trans hz.1, hz.2⟩
  have hsplit_tail := intervalIntegral.integral_add_adjacent_intervals
    (iInt_Icc hzCut_end (hfTail_cont.mono hsubT1))
    (iInt_Icc (by linarith) (hfTail_cont.mono hsubT2))
  have htail_mesh := cellHigh_tail_mesh hk hl' hidx_pos hidx_lt hk1_pos hk3_pos
  set ktHiT : Int := 6 * (intCeilDiv (kc.1 * 1024 ^ (17 + l' - 5)) (1023 ^ (l' - 5))
      + max (kc.2.1 * 1023 ^ (11 - k) * 1024 ^ (6 + k))
        (kc.2.1 * 1024 ^ (11 - k) * 1024 ^ (6 + k))
      + kc.2.2 * 1024 ^ 17)
  have htail_end : (cGauss / 2) * (∫ z in (1023 / 1024 : ℝ)..(1 - ε), fTail z)
      ≤ (intCeilDiv (nearGaussCHi * ktHiT * nearGaussTailFacUb)
          (2 * nearGaussScale8 * 13440 * 1024 ^ 17) : ℝ) / (nearGaussScale6 : ℝ) := by
    have hhab_t : (1023 / 1024 : ℝ) ≤ 1 - ε := by linarith
    have hpt_t : ∀ z ∈ Set.Icc (1023 / 1024 : ℝ) (1 - ε),
        nearGaussK6z5 k l' z ≤ (ktHiT : ℝ) / (13440 * (1024 : ℝ) ^ 17) := fun z hz ↦ by
      set u := z * 1024
      have hu_lo : (1023 : ℝ) ≤ u := by dsimp only [u]; linarith [hz.1]
      have hu_hi : u ≤ 1024 := by dsimp only [u]; linarith [hz.2]
      have hk1R : (0 : ℝ) < (kc.1 : ℝ) := by exact_mod_cast hk1_pos
      have hk3R : (0 : ℝ) < (kc.2.2 : ℝ) := by exact_mod_cast hk3_pos
      have ht1_le : (kc.1 : ℝ) * (1024 : ℝ) ^ (17 + l' - 5) / u ^ (l' - 5)
          ≤ (intCeilDiv (kc.1 * 1024 ^ (17 + l' - 5)) (1023 ^ (l' - 5)) : ℝ) := by
        have h1 : (kc.1 : ℝ) * (1024 : ℝ) ^ (17 + l' - 5) / u ^ (l' - 5)
            ≤ (kc.1 : ℝ) * (1024 : ℝ) ^ (17 + l' - 5) / (1023 : ℝ) ^ (l' - 5) :=
          div_le_div_of_nonneg_left (by positivity) (by positivity)
            (pow_le_pow_left₀ (by norm_num) hu_lo (l' - 5))
        refine h1.trans ?_
        have hcast : (kc.1 : ℝ) * (1024 : ℝ) ^ (17 + l' - 5) / (1023 : ℝ) ^ (l' - 5)
            = ((kc.1 * 1024 ^ (17 + l' - 5) : Int) : ℝ) / ((1023 ^ (l' - 5) : Int) : ℝ) := by
          push_cast; rfl
        rw [hcast]
        exact div_le_intCeilDiv _ (pow_pos (by decide : (0 : Int) < 1023) _)
      have h2 := monom_mem_Icc ((kc.2.1 : ℝ) * (1024 : ℝ) ^ (6 + k)) (11 - k)
        (by norm_num) hu_lo hu_hi
      have h3_hi : (kc.2.2 : ℝ) * u ^ 17 ≤ (kc.2.2 : ℝ) * (1024 : ℝ) ^ 17 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by linarith) hu_hi 17) hk3R.le
      have hz_pos : 0 < z := by linarith [hz.1]
      have hfK_u : (13440 * (1024 : ℝ) ^ 17) * nearGaussK6z5 k l' z
          = 6 * ((kc.1 : ℝ) * (1024 : ℝ) ^ (17 + l' - 5) / u ^ (l' - 5)
            + ((kc.2.1 : ℝ) * (1024 : ℝ) ^ (6 + k)) * u ^ (11 - k)
            + (kc.2.2 : ℝ) * u ^ 17) := by
        have h3z := z3_mul_nearGaussK6z5 hk hl5 hz_pos.ne'
        dsimp only [u, kc] at h3z ⊢
        rcases hl' with rfl | rfl <;> rcases hk with rfl | rfl <;>
          (norm_num at h3z ⊢; field_simp [hz_pos.ne'] at h3z ⊢; linarith)
      rw [le_div_iff₀ (by norm_num), mul_comm, hfK_u]
      dsimp only [ktHiT]; push_cast
      have hm2 : ((kc.2.1 : ℝ) * 1024 ^ (6 + k)) * u ^ (11 - k)
          ≤ max ((kc.2.1 : ℝ) * 1023 ^ (11 - k) * 1024 ^ (6 + k))
            ((kc.2.1 : ℝ) * 1024 ^ (11 - k) * 1024 ^ (6 + k)) := by
        simpa [mul_assoc, mul_comm, mul_left_comm] using h2.2
      linarith
    have hcont_inv : ContinuousOn (fun z : ℝ ↦ 1 / √(1 - z ^ 6))
        (Set.Icc (1023 / 1024) (1 - ε)) :=
      ContinuousOn.div continuousOn_const (ContinuousOn.sqrt (by fun_prop)) fun z hz ↦
        (Real.sqrt_pos.2 (sub_pos.2 (pow_lt_one₀ (by linarith [hz.1])
          (by linarith [hz.2]) (by decide)))).ne'
    have hm := intervalIntegral.integral_mono_on hhab_t
      (iInt_Icc hhab_t (hfTail_cont.mono hsubT2))
      (iInt_Icc hhab_t (continuousOn_const.mul hcont_inv)) fun z hz ↦ by
        dsimp only [fTail]
        rw [div_eq_mul_one_div]
        exact mul_le_mul_of_nonneg_right (hpt_t z hz) (by positivity)
    dsimp only [Pi.mul_apply] at hm
    rw [intervalIntegral.integral_const_mul] at hm
    have hktHi_nnR : 0 ≤ (ktHiT : ℝ) / (13440 * (1024 : ℝ) ^ 17) :=
      div_nonneg (by exact_mod_cast hktHi_nn) (by norm_num)
    have htail_int := tail_integral_inv_sqrt_le hε0 hε1024
    have hnn_fTail : 0 ≤ ∫ z in (1023 / 1024 : ℝ)..(1 - ε), fTail z := by
      rw [intervalIntegral.integral_of_le hhab_t]
      exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦
        div_nonneg (nearGaussK6z5_pos hk hl468 (by linarith [hz.1]) (by linarith [hz.2])).le
          (Real.sqrt_nonneg _)
    have h1 : (cGauss / 2) * (∫ z in (1023 / 1024 : ℝ)..(1 - ε), fTail z)
        ≤ ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * (((ktHiT : ℝ) / (13440 * (1024 : ℝ) ^ 17))
            * ((nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ))) :=
      mul_le_mul cGauss_half_le
        (hm.trans (mul_le_mul_of_nonneg_left htail_int hktHi_nnR))
        hnn_fTail (by unfold nearGaussCHi nearGaussScale8; positivity)
    refine h1.trans ?_
    have hrew : ((nearGaussCHi : ℝ) / (2 * (nearGaussScale8 : ℝ)))
          * (((ktHiT : ℝ) / (13440 * (1024 : ℝ) ^ 17))
            * ((nearGaussTailFacUb : ℝ) / (nearGaussScale6 : ℝ)))
        = (((nearGaussCHi * ktHiT * nearGaussTailFacUb : Int) : ℝ)
            / ((2 * nearGaussScale8 * 13440 * 1024 ^ 17 : Int) : ℝ))
            / (nearGaussScale6 : ℝ) := by push_cast; ring
    rw [hrew]
    exact div_le_div_of_nonneg_right
      (div_le_intCeilDiv _ (by unfold nearGaussScale8; norm_num)) hS6_pos.le
  -- 3. Combine head, tail, and centering `cCenter k l' ε`:
  set itMesh : Int := intCeilDiv
    (nearGaussCHi * 1023 * sumIntRange (cellHighTail k l' idxCut) (nearGaussN - idxCut))
    (2 * nearGaussScale8 * 13440 * nearGaussD ^ 18)
  set itTail : Int := intCeilDiv (nearGaussCHi * ktHiT * nearGaussTailFacUb)
    (2 * nearGaussScale8 * 13440 * 1024 ^ 17)
  have hhead_nn : 0 ≤ (cGauss / 2) * (∫ z in ε..zCut, fInt z) := by
    refine mul_nonneg (by positivity) ?_
    rw [intervalIntegral.integral_of_le hε_zCut]
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hfInt_nn z ⟨hz.1.le, hz.2.trans hzCut_hi⟩
  have htail_nn : 0 ≤ (cGauss / 2) * (∫ z in zCut..(1 - ε), fInt z) := by
    refine mul_nonneg (by positivity) ?_
    rw [intervalIntegral.integral_of_le hzCut_hi]
    exact setIntegral_nonneg measurableSet_Ioc fun z hz ↦ hfInt_nn z ⟨hε_zCut.trans hz.1.le, hz.2⟩
  have htail_ub : (cGauss / 2) * (∫ z in zCut..(1 - ε), fInt z)
      ≤ ((itMesh : ℝ) + (itTail : ℝ)) / (nearGaussScale6 : ℝ) := by
    have hdom_sum : ∫ z in zCut..(1 - ε), fInt z
        ≤ (∫ z in zCut..(1023 / 1024), fTail z)
          + ∫ z in (1023 / 1024 : ℝ)..(1 - ε), fTail z := by
      linarith [htail_dom, hsplit_tail]
    have hm := mul_le_mul_of_nonneg_left hdom_sum (by positivity : 0 ≤ cGauss / 2)
    rw [mul_add] at hm
    rw [add_div]
    linarith [hm, htail_mesh, htail_end]
  have h2A_R : (itMesh : ℝ) + (itTail : ℝ) ≤ 2 * (env.1 : ℝ) := by exact_mod_cast hA_ineq
  have hc_high : cCenter k l' ε
      = kernelJ k l' ε 0 + ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ)) := by
    unfold cCenter
    rcases hl' with rfl | rfl <;>
      (dsimp only [itMesh, itTail, ktHiT, kc, idxCut]; simp)
  set core := kernelJ k l' ε 0 + (cGauss / 2) * ∫ z in ε..(1 - ε), fInt z
  have hcore_diff := kernelJ_decomp_high hk hl' hε0 hε4 x
  have hcore_env : |core - cCenter k l' ε|
      ≤ ((env.1 : ℝ) + (env.2.1 : ℝ) * |x|) / (nearGaussScale6 : ℝ) := by
    have hcore_sub : core - cCenter k l' ε
        = (cGauss / 2) * (∫ z in ε..zCut, fInt z)
          + ((cGauss / 2) * (∫ z in zCut..(1 - ε), fInt z)
            - ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ))) := by
      dsimp only [core]; rw [hc_high, ← hsplit_main]; ring
    rw [add_div, hcore_sub]
    have h1 := abs_add_le ((cGauss / 2) * (∫ z in ε..zCut, fInt z))
      ((cGauss / 2) * (∫ z in zCut..(1 - ε), fInt z)
        - ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ)))
    rw [abs_of_nonneg hhead_nn] at h1
    have h2 : |(cGauss / 2) * (∫ z in zCut..(1 - ε), fInt z)
          - ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ))|
        ≤ (env.1 : ℝ) / (nearGaussScale6 : ℝ) := by
      rw [abs_le]
      have hhalf : ((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ))
          ≤ (env.1 : ℝ) / (nearGaussScale6 : ℝ) := by
        field_simp [hS6_pos.ne']; linarith
      have heq_two : ((itMesh : ℝ) + (itTail : ℝ)) / (nearGaussScale6 : ℝ)
          = 2 * (((itMesh : ℝ) + (itTail : ℝ)) / (2 * (nearGaussScale6 : ℝ))) := by ring
      constructor <;> linarith
    linarith
  have htri := abs_sub_le (kernelJ k l' ε x) core (cCenter k l' ε)
  linarith

/-- **Main 256-cell certified linear envelope** for `kernelJ k l ε x` across all 10 modes
`(k, ℓ) ∈ {2, 4} × {0, 2, 4, 6, 8}` and all `0 < ε ≤ 1 / 262144`. -/
theorem kernelJ_envelope {k l : ℕ} (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8)
    {ε : ℝ} (hε0 : 0 < ε) (hε_hi : ε ≤ 1 / 262144) (x : ℝ) :
    |kernelJ k l ε x - cCenter k l ε|
      ≤ (((nearGaussEnv k l).1 : ℝ) + ((nearGaussEnv k l).2.1 : ℝ) * |x|)
          / (nearGaussScale6 : ℝ)
        + 20000 * √ε * (1 + x ^ 2) := by
  have hp := checkNearGaussEnvelopes_parts
  rcases hl with rfl | rfl | rfl | rfl | rfl
  · exact checkEnvLow_sound hk (Or.inl rfl)
      (by rcases hk with rfl | rfl; exacts [hp.1, hp.2.2.2.1]) hε0 hε_hi x
  · exact checkEnvLow_sound hk (Or.inr (Or.inl rfl))
      (by rcases hk with rfl | rfl; exacts [hp.2.1, hp.2.2.2.2.1]) hε0 hε_hi x
  · exact checkEnvLow_sound hk (Or.inr (Or.inr rfl))
      (by rcases hk with rfl | rfl; exacts [hp.2.2.1, hp.2.2.2.2.2.1]) hε0 hε_hi x
  · exact checkEnvHigh_sound hk (Or.inl rfl)
      (by rcases hk with rfl | rfl; exacts [hp.2.2.2.2.2.2.1, hp.2.2.2.2.2.2.2.1]) hε0 hε_hi x
  · exact checkEnvHigh_sound hk (Or.inr rfl)
      (by rcases hk with rfl | rfl; exacts [hp.2.2.2.2.2.2.2.2.1, hp.2.2.2.2.2.2.2.2.2]) hε0 hε_hi x

end

end Grothe.Chaos.Third
