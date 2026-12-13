import Grothe.Upper.Weighted.LaguerreKernel
import Grothe.Upper.Weighted.DyadicWick

set_option warningAsError true
set_option maxRecDepth 2000
set_option exponentiation.threshold 2048

/-!
# Soundness of the Parametric Rational-Weight Laguerre Kernel (`LaguerreSound`)

Proves kernel-checked soundness theorems connecting `LaguerreKernel` (`expNegWeighted`,
`weightedBinMassArr`, `normLagOrderWithExp58`, `normLagOrder58`, `normLagMulti58`) to
`weightedBinMass` and `normLagBin` in `Grothe.Upper.Weighted.DyadicWick`:

1. `weightedBinMassArr_sound`: `weightedBinMassArr shLag p q uArr` encloses
   `weightedBinMass ((p : ℝ) / q) uArr b` at scale `2 ^ shLag` for every `b < uArr.size - 1`;
2. `normLagOrderWithExp58_sound` / `normLagOrder58_sound` / `normLagMulti58_sound`:
   whenever the kernel boolean check succeeds, every entry `(rows.getD n #[]).getD b 0`
   (`n < count`, `b < 160`) lies in `[-2^58, 2^58]` and approximates
   `normLagBin ((p : ℝ) / q) uArr a n b` within `1 / 2^58`.
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial Real MeasureTheory
open Grothe.Upper Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Weighted.LaguerreKernel

noncomputable section

/-- Interval membership at arbitrary binary precision `2 ^ shLag`. -/
def memLagW (shLag : ℕ) (x : ℝ) (iv : Int × Int) : Prop :=
  (iv.1 : ℝ) ≤ x * ((2 : ℝ) ^ shLag) ∧ x * ((2 : ℝ) ^ shLag) ≤ (iv.2 : ℝ)

lemma dLagW_cast (shLag : ℕ) : ((dLagW shLag : ℤ) : ℝ) = (2 : ℝ) ^ shLag := by
  unfold dLagW; push_cast; rfl

lemma dLagW_pos_int (shLag : ℕ) : (0 : ℤ) < dLagW shLag := by
  unfold dLagW; positivity

lemma dLagW_pos (shLag : ℕ) : (0 : ℝ) < (2 : ℝ) ^ shLag := by positivity

lemma ivAddL_soundW {shLag : ℕ} {x y : ℝ} {a b : Int × Int}
    (hx : memLagW shLag x a) (hy : memLagW shLag y b) :
    memLagW shLag (x + y) (ivAddL a b) := by
  unfold memLagW ivAddL at *
  push_cast
  exact ⟨by linarith [hx.1, hy.1], by linarith [hx.2, hy.2]⟩

lemma ivSubL_soundW {shLag : ℕ} {x y : ℝ} {a b : Int × Int}
    (hx : memLagW shLag x a) (hy : memLagW shLag y b) :
    memLagW shLag (x - y) (ivSubL a b) := by
  unfold memLagW ivSubL at *
  push_cast
  exact ⟨by linarith [hx.1, hy.2], by linarith [hx.2, hy.1]⟩

lemma ivMulIntL_soundW {shLag : ℕ} {x : ℝ} {a : Int × Int}
    (hx : memLagW shLag x a) (c : ℤ) :
    memLagW shLag (x * (c : ℝ)) (ivMulIntL a c) := by
  unfold memLagW ivMulIntL at *
  split_ifs with hc
  · have hcR : (0 : ℝ) ≤ (c : ℝ) := by exact_mod_cast hc
    push_cast
    exact ⟨(mul_le_mul_of_nonneg_right hx.1 hcR).trans_eq (by ring),
      (le_of_eq (by ring)).trans (mul_le_mul_of_nonneg_right hx.2 hcR)⟩
  · have hcR : (c : ℝ) ≤ 0 := by exact_mod_cast (not_le.1 hc).le
    push_cast
    exact ⟨(mul_le_mul_of_nonpos_right hx.2 hcR).trans_eq (by ring),
      (le_of_eq (by ring)).trans (mul_le_mul_of_nonpos_right hx.1 hcR)⟩

lemma ivDivPosL_soundW {shLag : ℕ} {x : ℝ} {a : Int × Int}
    (hx : memLagW shLag x a) {d : ℤ} (hd : 0 < d) :
    memLagW shLag (x / (d : ℝ)) (ivDivPosL a d) := by
  unfold memLagW ivDivPosL at *
  have hdR : (0 : ℝ) < (d : ℝ) := by exact_mod_cast hd
  have heq : x / (d : ℝ) * ((2 : ℝ) ^ shLag) * (d : ℝ) = x * ((2 : ℝ) ^ shLag) := by field_simp
  exact ⟨ediv_le_of_mul hd (heq ▸ hx.1), le_neg_ediv_neg_of_mul hd (heq.symm ▸ hx.2)⟩

lemma ivMulNonnegR_sound {sh₁ sh₂ : ℕ} {x y : ℝ} {a s : Int × Int}
    (hx : memLagW sh₁ x a) (hy : memLagW sh₂ y s) (hs0 : 0 ≤ s.1) (hy0 : 0 ≤ y) :
    memLagW (sh₁ + sh₂) (x * y) (ivMulNonnegR a s) := by
  unfold memLagW ivMulNonnegR at *
  have hs0R : (0 : ℝ) ≤ (s.1 : ℝ) := by exact_mod_cast hs0
  have hyS : 0 ≤ y * ((2 : ℝ) ^ sh₂) := mul_nonneg hy0 (by positivity)
  have hs2R : (0 : ℝ) ≤ (s.2 : ℝ) := le_trans hyS hy.2
  have hpow : (x * y) * ((2 : ℝ) ^ (sh₁ + sh₂)) =
      (x * ((2 : ℝ) ^ sh₁)) * (y * ((2 : ℝ) ^ sh₂)) := by
    rw [pow_add]; ring
  rw [hpow]
  dsimp only
  set X := x * ((2 : ℝ) ^ sh₁)
  set Y := y * ((2 : ℝ) ^ sh₂)
  refine ⟨?_, ?_⟩
  · split_ifs with ha1
    · have ha1R : (0 : ℝ) ≤ (a.1 : ℝ) := by exact_mod_cast ha1
      push_cast
      exact mul_le_mul hx.1 hy.1 hs0R (ha1R.trans hx.1)
    · have ha1R : (a.1 : ℝ) ≤ 0 := by exact_mod_cast (not_le.1 ha1).le
      push_cast
      calc (a.1 : ℝ) * (s.2 : ℝ) ≤ (a.1 : ℝ) * Y :=
            mul_le_mul_of_nonpos_left hy.2 ha1R
        _ ≤ X * Y := mul_le_mul_of_nonneg_right hx.1 hyS
  · split_ifs with ha2
    · have ha2R : (0 : ℝ) ≤ (a.2 : ℝ) := by exact_mod_cast ha2
      push_cast
      calc X * Y ≤ (a.2 : ℝ) * Y := mul_le_mul_of_nonneg_right hx.2 hyS
        _ ≤ (a.2 : ℝ) * (s.2 : ℝ) := mul_le_mul_of_nonneg_left hy.2 ha2R
    · have ha2R : (a.2 : ℝ) ≤ 0 := by exact_mod_cast (not_le.1 ha2).le
      have hX0 : X ≤ 0 := hx.2.trans ha2R
      push_cast
      calc X * Y ≤ X * (s.1 : ℝ) := mul_le_mul_of_nonpos_left hy.1 hX0
        _ ≤ (a.2 : ℝ) * (s.1 : ℝ) := mul_le_mul_of_nonneg_right hx.2 hs0R

/-! ### 1. Soundness of `expNegWeighted` and `weightedBinMassArr` -/

private lemma hasDerivAt_expPartialW_m : ∀ M : ℕ, ∀ x : ℝ,
    HasDerivAt (expPartialW M) (∑ k ∈ range M, x ^ k / (k.factorial : ℝ)) x
  | 0, x => by
    have he : expPartialW 0 = fun _ ↦ (1 : ℝ) := by funext t; simp [expPartialW]
    rw [he, sum_range_zero]
    exact hasDerivAt_const x 1
  | M + 1, x => by
    have he : expPartialW (M + 1) =
        fun t ↦ expPartialW M t + t ^ (M + 1) / ((M + 1).factorial : ℝ) := by
      funext t; simp [expPartialW, sum_range_succ]
    rw [he, sum_range_succ]
    refine (hasDerivAt_expPartialW_m M x).add ?_
    refine ((hasDerivAt_pow (M + 1) x).div_const ((M + 1).factorial : ℝ)).congr_deriv ?_
    rw [Nat.factorial_succ]
    push_cast
    have hne : (M : ℝ) + 1 ≠ 0 := by positivity
    field_simp

private lemma expPartialW_zero_m (M : ℕ) : expPartialW M 0 = 1 := by
  rw [expPartialW, sum_eq_single 0]
  · simp
  · intro k _ hk; simp [zero_pow hk]
  · simp

private lemma exp_taylor_M_bounds {M : ℕ} (hM : 72 ≤ M) {s : ℝ} (hs0 : 0 ≤ s) (hs36 : s ≤ 36) :
    expPartialW M s ≤ Real.exp s ∧
      Real.exp s ≤ expPartialW M s + 2 * (s ^ (M + 1) / (((M + 1).factorial : ℕ) : ℝ)) := by
  have hd_neg_exp : ∀ x : ℝ, HasDerivAt (fun t ↦ Real.exp (-t)) (-Real.exp (-x)) x := fun x ↦
    ((Real.hasDerivAt_exp (-x)).comp x (hasDerivAt_id x).neg).congr_deriv (by ring)
  set h1 : ℝ → ℝ := fun x ↦ Real.exp (-x) * expPartialW M x
  set h1' : ℝ → ℝ := fun x ↦ -Real.exp (-x) * (x ^ M / (M.factorial : ℝ))
  have hd1 : ∀ x : ℝ, HasDerivAt h1 (h1' x) x := fun x ↦ by
    refine ((hd_neg_exp x).mul (hasDerivAt_expPartialW_m M x)).congr_deriv ?_
    dsimp only [expPartialW, h1']
    rw [sum_range_succ]
    ring
  have hint1 : IntervalIntegrable h1' MeasureTheory.volume 0 s :=
    (by unfold h1'; fun_prop : Continuous h1').intervalIntegrable 0 s
  have hftc1 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ ↦ hd1 x) hint1
  have hle1 : ∫ x in (0 : ℝ)..s, h1' x ≤ 0 := by
    have hnn : 0 ≤ ∫ x in (0 : ℝ)..s, -h1' x := by
      refine intervalIntegral.integral_nonneg hs0 fun x hx ↦ ?_
      dsimp only [h1']
      have hx0 := hx.1
      rw [neg_mul, neg_neg]
      positivity
    rw [intervalIntegral.integral_neg] at hnn
    linarith
  have hh1_0 : h1 0 = 1 := by simp [h1, expPartialW_zero_m]
  have hlow : expPartialW M s ≤ Real.exp s := by
    have hle : Real.exp (-s) * expPartialW M s ≤ 1 := by dsimp only [h1] at hftc1; linarith
    have hm := mul_le_mul_of_nonneg_left hle (Real.exp_pos s).le
    rwa [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul, mul_one] at hm
  set h2 : ℝ → ℝ := fun x ↦
    Real.exp (-x) * (expPartialW M x + 2 * (x ^ (M + 1) / ((M + 1).factorial : ℝ)))
  set h2' : ℝ → ℝ := fun x ↦
    Real.exp (-x) * (x ^ M / (M.factorial : ℝ)) * (1 - 2 * x / ((M : ℝ) + 1))
  have hd2 : ∀ x : ℝ, HasDerivAt h2 (h2' x) x := fun x ↦ by
    have hd_last : HasDerivAt (fun t : ℝ ↦ 2 * (t ^ (M + 1) / ((M + 1).factorial : ℝ)))
        (2 * (x ^ M / (M.factorial : ℝ))) x := by
      refine (((hasDerivAt_pow (M + 1) x).div_const
        ((M + 1).factorial : ℝ)).const_mul 2).congr_deriv ?_
      rw [Nat.factorial_succ]
      have hf_ne : (M.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos M).ne'
      have hm1_ne : (M : ℝ) + 1 ≠ 0 := by positivity
      push_cast; field_simp
    refine ((hd_neg_exp x).mul ((hasDerivAt_expPartialW_m M x).add hd_last)).congr_deriv ?_
    dsimp only [Pi.add_apply, expPartialW, h2']
    rw [sum_range_succ _ M, Nat.factorial_succ, pow_succ]
    have hf_ne : (M.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos M).ne'
    have hm1_ne : (M : ℝ) + 1 ≠ 0 := by positivity
    push_cast; field_simp; ring
  have hint2 : IntervalIntegrable h2' MeasureTheory.volume 0 s :=
    (by unfold h2'; fun_prop : Continuous h2').intervalIntegrable 0 s
  have hftc2 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ ↦ hd2 x) hint2
  have hge2 : 0 ≤ ∫ x in (0 : ℝ)..s, h2' x := by
    refine intervalIntegral.integral_nonneg hs0 fun x hx ↦ ?_
    dsimp only [h2']
    have hx0 := hx.1
    have hxs : x ≤ 36 := hx.2.trans hs36
    have hMR : (72 : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
    have h1x : 0 ≤ 1 - 2 * x / ((M : ℝ) + 1) := by
      rw [sub_nonneg, div_le_one (by positivity)]; linarith
    positivity
  have hh2_0 : h2 0 = 1 := by simp [h2, expPartialW_zero_m, zero_pow (by omega : M + 1 ≠ 0)]
  have hhigh : Real.exp s ≤ expPartialW M s + 2 * (s ^ (M + 1) / ((M + 1).factorial : ℝ)) := by
    have hge : 1 ≤ h2 s := by linarith
    have hm := mul_le_mul_of_nonneg_left hge (Real.exp_pos s).le
    dsimp only [h2] at hm
    rwa [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul, mul_one] at hm
  exact ⟨hlow, hhigh⟩

private lemma expPosLoopW_sound (shLag : ℕ) {sNum sDen : ℤ} (hsNum0 : 0 ≤ sNum)
    (hsDen : 0 < sDen) :
    let s : ℝ := (sNum : ℝ) / (sDen : ℝ)
    ∀ (rem k : ℕ) (term acc : Int × Int),
      1 ≤ k →
      memLagW shLag (s ^ (k - 1) / ((k - 1).factorial : ℝ)) term →
      memLagW shLag (∑ j ∈ range k, s ^ j / (j.factorial : ℝ)) acc →
      let res := expPosLoopW sNum sDen rem k term acc
      memLagW shLag (s ^ (k - 1 + rem) / ((k - 1 + rem).factorial : ℝ)) res.1 ∧
        memLagW shLag (∑ j ∈ range (k + rem), s ^ j / (j.factorial : ℝ)) res.2
  | 0, k, term, acc, _, hterm, hacc => by
    simp only [expPosLoopW, add_zero]; exact ⟨hterm, hacc⟩
  | rem + 1, k, term, acc, hk1, hterm, hacc => by
    simp only [expPosLoopW]
    set s : ℝ := (sNum : ℝ) / (sDen : ℝ)
    have hsDenR : (0 : ℝ) < (sDen : ℝ) := by exact_mod_cast hsDen
    have hk_pos : (0 : ℤ) < Int.ofNat k := by simp only [Int.ofNat_eq_natCast]; omega
    have hden_pos : (0 : ℤ) < sDen * Int.ofNat k := mul_pos hsDen hk_pos
    have hmul : memLagW shLag ((s ^ (k - 1) / ((k - 1).factorial : ℝ)) * (sNum : ℝ))
        (term.1 * sNum, term.2 * sNum) := by
      simpa [ivMulIntL, hsNum0] using ivMulIntL_soundW hterm sNum
    have hdiv := ivDivPosL_soundW hmul hden_pos
    have hval : (s ^ (k - 1) / ((k - 1).factorial : ℝ)) * (sNum : ℝ) /
        (((sDen * Int.ofNat k : ℤ) : ℝ)) = s ^ k / (k.factorial : ℝ) := by
      rcases k with _ | m
      · omega
      rw [Nat.add_sub_cancel, Nat.factorial_succ, pow_succ s m]
      have hsNum_eq : (sNum : ℝ) = s * (sDen : ℝ) := by
        dsimp only [s]; field_simp [hsDenR.ne']
      rw [hsNum_eq]
      push_cast [Int.ofNat_eq_natCast]
      have hmfac : (m.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m).ne'
      have hm1 : (m : ℝ) + 1 ≠ 0 := by positivity
      field_simp [hsDenR.ne']
    rw [hval] at hdiv
    have hacc' : memLagW shLag (∑ j ∈ range (k + 1), s ^ j / (j.factorial : ℝ))
        (ivAddL acc (ivDivPosL (term.1 * sNum, term.2 * sNum) (sDen * Int.ofNat k))) := by
      rw [sum_range_succ]; exact ivAddL_soundW hacc hdiv
    have ih := expPosLoopW_sound shLag hsNum0 hsDen rem (k + 1) _ _ (by omega)
      (by simpa using hdiv) hacc'
    simpa [show k + (rem + 1) = k + 1 + rem by omega,
      show k - 1 + (rem + 1) = k + rem by omega] using ih

theorem expNegWeighted_sound (shLag : ℕ) {p q u : ℕ} (hp : 0 < p) (hpq : p ≤ q)
    (hu : u ≤ 1536) :
    memLagW shLag (Real.exp (-(((p : ℝ) / (q : ℝ)) * ((u : ℝ) / 256) ^ 2)))
      (expNegWeighted shLag p q u) := by
  have hq : 0 < q := lt_of_lt_of_le hp hpq
  have hqR : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.2 hq
  unfold expNegWeighted
  set dL := dLagW shLag
  have hdLC : ((dL : ℤ) : ℝ) = (2 : ℝ) ^ shLag := dLagW_cast shLag
  have hdL_pos_int : (0 : ℤ) < dL := dLagW_pos_int shLag
  have hdL_pos : (0 : ℝ) < (2 : ℝ) ^ shLag := dLagW_pos shLag
  rcases Nat.eq_zero_or_pos u with rfl | hu_pos
  · simp [memLagW, hdLC]
  · have hub : (u == 0) = false := beq_false_of_ne hu_pos.ne'
    rw [hub]; dsimp only
    set sNum : ℤ := Int.ofNat (p * (u * u))
    set sDen : ℤ := Int.ofNat (65536 * q)
    have hsNum0 : 0 ≤ sNum := by dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
    have hsDen_pos : 0 < sDen := by
      dsimp only [sDen]; simp only [Int.ofNat_eq_natCast]; positivity
    have hsDenR : (0 : ℝ) < (sDen : ℝ) := by exact_mod_cast hsDen_pos
    set s : ℝ := (sNum : ℝ) / (sDen : ℝ)
    have hs_eq : ((p : ℝ) / (q : ℝ)) * ((u : ℝ) / 256) ^ 2 = s := by
      dsimp only [s, sNum, sDen]
      push_cast [Int.ofNat_eq_natCast]
      field_simp [hqR.ne']; ring
    rw [hs_eq]
    have hs0 : 0 ≤ s := div_nonneg (by exact_mod_cast hsNum0) hsDenR.le
    have hs36 : s ≤ 36 := by
      rw [ ← hs_eq]
      have hpq1 : (p : ℝ) / (q : ℝ) ≤ 1 := (div_le_one hqR).2 (Nat.cast_le.2 hpq)
      have hu6 : ((u : ℝ) / 256) ^ 2 ≤ 36 := by
        have huR : (u : ℝ) ≤ 1536 := by exact_mod_cast hu
        nlinarith [Nat.cast_nonneg (α := ℝ) u]
      calc ((p : ℝ) / (q : ℝ)) * ((u : ℝ) / 256) ^ 2
          ≤ 1 * 36 := mul_le_mul hpq1 hu6 (sq_nonneg _) zero_le_one
        _ = 36 := one_mul 36
    have hd1 : memLagW shLag (s ^ 0 / ((0 : ℕ).factorial : ℝ)) (dL, dL) := by
      simp [memLagW, hdLC]
    have hd2 : memLagW shLag (∑ j ∈ range 1, s ^ j / (j.factorial : ℝ)) (dL, dL) := by
      simp [memLagW, hdLC]
    set mTerms := lagTaylorTerms shLag
    have hm72 : 72 ≤ mTerms := le_trans (by decide : 72 ≤ 480) (Nat.le_max_left 480 _)
    obtain ⟨hterm, hacc⟩ := expPosLoopW_sound shLag hsNum0 hsDen_pos mTerms 1 (dL, dL) (dL, dL)
      le_rfl hd1 hd2
    set termLast := (expPosLoopW sNum sDen mTerms 1 (dL, dL) (dL, dL)).1
    set acc := (expPosLoopW sNum sDen mTerms 1 (dL, dL) (dL, dL)).2
    have hterm' : memLagW shLag (s ^ mTerms / (mTerms.factorial : ℝ)) termLast := by
      simpa [show 1 - 1 + mTerms = mTerms by omega] using hterm
    have hacc' : memLagW shLag (expPartialW mTerms s) acc := by
      simpa [expPartialW, Nat.add_comm 1 mTerms] using hacc
    obtain ⟨hexp_lo, hexp_hi⟩ := exp_taylor_M_bounds hm72 hs0 hs36
    have hacc1_ge : dL ≤ acc.1 := by
      have hloop_ge : ∀ (rem k : ℕ) (t a : Int × Int), 0 ≤ t.1 → dL ≤ a.1 →
          dL ≤ (expPosLoopW sNum sDen rem k t a).2.1 := by
        intro rem
        induction rem with
        | zero => intro _ _ a _ ha; exact ha
        | succ rem ih =>
          intro k t a ht ha
          simp only [expPosLoopW]
          have hmul0 : 0 ≤ t.1 * sNum := mul_nonneg ht hsNum0
          have hk0 : (0 : ℤ) ≤ Int.ofNat k := by simp only [Int.ofNat_eq_natCast]; positivity
          have hdiv0 : 0 ≤ (ivDivPosL (t.1 * sNum, t.2 * sNum) (sDen * Int.ofNat k)).1 :=
            Int.ediv_nonneg hmul0 (mul_nonneg hsDen_pos.le hk0)
          exact ih (k + 1) _ _ hdiv0 (by simp only [ivAddL]; omega)
      exact hloop_ge mTerms 1 (dL, dL) (dL, dL) hdL_pos_int.le le_rfl
    have hacc1_pos : 0 < acc.1 := hdL_pos_int.trans_le hacc1_ge
    set remHi : ℤ := 2 * (-((-termLast.2 * sNum) / (sDen * Int.ofNat (mTerms + 1))))
    have hrem_le :
        2 * (s ^ (mTerms + 1) / ((mTerms + 1).factorial : ℝ)) * ((2 : ℝ) ^ shLag) ≤
          (remHi : ℝ) := by
      have hden_pos : (0 : ℤ) < sDen * Int.ofNat (mTerms + 1) := by
        simp only [Int.ofNat_eq_natCast]; positivity
      have hsNumR0 : (0 : ℝ) ≤ (sNum : ℝ) := by exact_mod_cast hsNum0
      have ht_hi : (s ^ mTerms / (mTerms.factorial : ℝ)) * (sNum : ℝ) * ((2 : ℝ) ^ shLag) ≤
          ((termLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right hterm'.2 hsNumR0
        linarith [mul_right_comm (s ^ mTerms / (mTerms.factorial : ℝ))
          ((2 : ℝ) ^ shLag) (sNum : ℝ)]
      have hvalM : (s ^ (mTerms + 1) / ((mTerms + 1).factorial : ℝ)) * ((2 : ℝ) ^ shLag) *
          (((sDen * Int.ofNat (mTerms + 1) : ℤ) : ℝ)) =
          (s ^ mTerms / (mTerms.factorial : ℝ)) * (sNum : ℝ) * ((2 : ℝ) ^ shLag) := by
        have hsNumR : (sNum : ℝ) = s * (sDen : ℝ) := by
          dsimp only [s]; field_simp [hsDenR.ne']
        rw [Nat.factorial_succ, pow_succ s mTerms, hsNumR]
        have hf_ne : (mTerms.factorial : ℝ) ≠ 0 :=
          by exact_mod_cast (Nat.factorial_pos mTerms).ne'
        have hm1_ne : (mTerms : ℝ) + 1 ≠ 0 := by positivity
        push_cast [Int.ofNat_eq_natCast]; field_simp [hsDenR.ne', hm1_ne]
      have hceil := le_neg_ediv_neg_of_mul hden_pos (hvalM.trans_le ht_hi)
      dsimp only [remHi]
      rw [show -termLast.2 * sNum = -(termLast.2 * sNum) by ring]
      push_cast at hceil ⊢; linarith
    set accHi : ℤ := acc.2 + remHi
    have hexp_s_hi : Real.exp s * ((2 : ℝ) ^ shLag) ≤ (accHi : ℝ) := by
      have h1 : expPartialW mTerms s * ((2 : ℝ) ^ shLag) ≤ (acc.2 : ℝ) := hacc'.2
      have h2 := mul_le_mul_of_nonneg_right hexp_hi hdL_pos.le
      rw [add_mul] at h2
      dsimp only [accHi]; push_cast; linarith
    have hexp_s_lo : (acc.1 : ℝ) ≤ Real.exp s * ((2 : ℝ) ^ shLag) :=
      hacc'.1.trans (mul_le_mul_of_nonneg_right hexp_lo hdL_pos.le)
    have haccHi_pos : 0 < accHi := by
      have hposR : (0 : ℝ) < (accHi : ℝ) :=
        (mul_pos (Real.exp_pos s) hdL_pos).trans_le hexp_s_hi
      exact_mod_cast hposR
    rw [Real.exp_neg]
    refine ⟨ediv_le_of_mul haccHi_pos ?_, le_neg_ediv_neg_of_mul hacc1_pos ?_⟩
    · have hm := mul_le_mul_of_nonneg_left hexp_s_hi
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) hdL_pos.le)
      push_cast; rw [hdLC]
      calc (((2 : ℝ) ^ shLag) * ((2 : ℝ) ^ shLag))
          = (Real.exp s)⁻¹ * ((2 : ℝ) ^ shLag) * (Real.exp s * ((2 : ℝ) ^ shLag)) := by
            field_simp [(Real.exp_pos s).ne']
        _ ≤ (Real.exp s)⁻¹ * ((2 : ℝ) ^ shLag) * (accHi : ℝ) := hm
    · have hm := mul_le_mul_of_nonneg_left hexp_s_lo
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) hdL_pos.le)
      push_cast; rw [hdLC]
      calc (Real.exp s)⁻¹ * ((2 : ℝ) ^ shLag) * (acc.1 : ℝ)
          ≤ (Real.exp s)⁻¹ * ((2 : ℝ) ^ shLag) * (Real.exp s * ((2 : ℝ) ^ shLag)) := hm
        _ = ((2 : ℝ) ^ shLag) * ((2 : ℝ) ^ shLag) := by field_simp [(Real.exp_pos s).ne']

theorem weightedBinMassArr_sound (shLag : ℕ) {p q : ℕ} (hp : 0 < p) (hpq : p ≤ q)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true) {b : ℕ} (hb : b < uArr.size - 1) :
    memLagW shLag (weightedBinMass ((p : ℝ) / (q : ℝ)) uArr b)
      ((weightedBinMassArr shLag p q uArr).getD b (0, 0)) := by
  unfold weightedBinMassArr weightedBinMass
  rw [array_ofFn_getD _ b (0, 0) hb]; dsimp only
  have hb0 : b < uArr.size := by omega
  have hb1 : b + 1 < uArr.size := by omega
  have he0 : memLagW shLag (Real.exp (-(((p : ℝ) / (q : ℝ)) * ((uArr.getD b 0 : ℝ) / 256) ^ 2)))
      ((expNegWeightedArr shLag p q uArr).getD b (0, 0)) := by
    unfold expNegWeightedArr
    rw [array_ofFn_getD _ b (0, 0) hb0]
    exact expNegWeighted_sound shLag hp hpq (dyadEdges256_le_1536 hu hb0)
  have he1 : memLagW shLag
      (Real.exp (-(((p : ℝ) / (q : ℝ)) * ((uArr.getD (b + 1) 0 : ℝ) / 256) ^ 2)))
      ((expNegWeightedArr shLag p q uArr).getD (b + 1) (0, 0)) := by
    unfold expNegWeightedArr
    rw [array_ofFn_getD _ (b + 1) (0, 0) hb1]
    exact expNegWeighted_sound shLag hp hpq (dyadEdges256_le_1536 hu hb1)
  have hneg0 : -((p : ℝ) / (q : ℝ)) * ((uArr.getD b 0 : ℝ) / 256) ^ 2 =
      -(((p : ℝ) / (q : ℝ)) * ((uArr.getD b 0 : ℝ) / 256) ^ 2) := by ring
  have hneg1 : -((p : ℝ) / (q : ℝ)) * ((uArr.getD (b + 1) 0 : ℝ) / 256) ^ 2 =
      -(((p : ℝ) / (q : ℝ)) * ((uArr.getD (b + 1) 0 : ℝ) / 256) ^ 2) := by ring
  rw [hneg0, hneg1]
  exact ivSubL_soundW he0 he1

/-! ### 2. Soundness of `f0AndBdy0Weighted`, `sqrtRatioIval512`, and `normLagOrder58` -/

private lemma gamCoeffW_pos_m (a : ℕ) : ∀ k : ℕ, 0 < gamCoeffW a k
  | 0 => by unfold gamCoeffW; positivity
  | k + 1 => by unfold gamCoeffW; have := gamCoeffW_pos_m a k; positivity

private lemma hasDerivAt_gamTermW_m (a k : ℕ) (r : ℝ) :
    HasDerivAt (gamTermW a k)
      (((a + 2 + 2 * k : ℝ) * gamCoeffW a k * r ^ (a + 1 + 2 * k) -
        2 * gamCoeffW a k * r ^ (a + 3 + 2 * k)) * Real.exp (-r ^ 2)) r := by
  unfold gamTermW
  have hd_pow : HasDerivAt (fun t : ℝ ↦ gamCoeffW a k * t ^ (a + 2 + 2 * k))
      (gamCoeffW a k * ((a + 2 + 2 * k : ℕ) : ℝ) * r ^ (a + 1 + 2 * k)) r := by
    refine ((hasDerivAt_pow (a + 2 + 2 * k) r).const_mul (gamCoeffW a k)).congr_deriv ?_
    rw [show a + 2 + 2 * k - 1 = a + 1 + 2 * k by omega]; ring
  have hd_exp : HasDerivAt (fun t : ℝ ↦ Real.exp (-t ^ 2)) (-2 * r * Real.exp (-r ^ 2)) r := by
    refine ((Real.hasDerivAt_exp (-r ^ 2)).comp r (hasDerivAt_pow 2 r).neg).congr_deriv ?_
    ring
  refine (hd_pow.mul hd_exp).congr_deriv ?_
  have hpow : r ^ (a + 2 + 2 * k) * r = r ^ (a + 3 + 2 * k) := by
    rw [← pow_succ, show a + 2 + 2 * k + 1 = a + 3 + 2 * k by omega]
  push_cast
  linear_combination (-2 * gamCoeffW a k * Real.exp (-r ^ 2)) * hpow

private lemma hasDerivAt_gamPartialW_m (a : ℕ) : ∀ M : ℕ, ∀ r : ℝ,
    HasDerivAt (fun t ↦ ∑ k ∈ range (M + 1), gamTermW a k t)
      ((2 * r ^ (a + 1) - 2 * gamCoeffW a M * r ^ (a + 3 + 2 * M)) * Real.exp (-r ^ 2)) r
  | 0, r => by
    have he : (fun t ↦ ∑ k ∈ range 1, gamTermW a k t) = gamTermW a 0 := by funext t; simp
    rw [he]
    refine (hasDerivAt_gamTermW_m a 0 r).congr_deriv ?_
    simp only [gamCoeffW, Nat.cast_zero, mul_zero, add_zero]
    have hne : (a : ℝ) + 2 ≠ 0 := by positivity
    rw [mul_div_cancel₀ 2 hne]
  | M + 1, r => by
    have he : (fun t ↦ ∑ k ∈ range (M + 2), gamTermW a k t) =
        fun t ↦ (∑ k ∈ range (M + 1), gamTermW a k t) + gamTermW a (M + 1) t := by
      funext t; exact sum_range_succ _ (M + 1)
    rw [he]
    refine ((hasDerivAt_gamPartialW_m a M r).add
      (hasDerivAt_gamTermW_m a (M + 1) r)).congr_deriv ?_
    have hc : (a + 2 + 2 * (M + 1 : ℕ) : ℝ) * gamCoeffW a (M + 1) = 2 * gamCoeffW a M := by
      conv_lhs => rw [gamCoeffW]
      have hne : (a : ℝ) + 2 + 2 * ((M : ℝ) + 1) ≠ 0 := by positivity
      push_cast; field_simp
    have h1 : a + 1 + 2 * (M + 1) = a + 3 + 2 * M := by omega
    rw [h1]
    linear_combination (r ^ (a + 3 + 2 * M) * Real.exp (-r ^ 2)) * hc

private lemma F0Val_series_M_bounds (a : ℕ) {M : ℕ} (hM : 72 ≤ M) {r : ℝ}
    (hr0 : 0 ≤ r) (hr6 : r ≤ 6) :
    (∑ k ∈ range (M + 1), gamTermW a k r) ≤ F0Val a r ∧
      F0Val a r ≤ (∑ k ∈ range (M + 1), gamTermW a k r) + 2 * gamTermW a (M + 1) r := by
  set S : ℝ → ℝ := fun t ↦ ∑ k ∈ range (M + 1), gamTermW a k t
  set S' : ℝ → ℝ := fun t ↦
    (2 * t ^ (a + 1) - 2 * gamCoeffW a M * t ^ (a + 3 + 2 * M)) * Real.exp (-t ^ 2)
  have hS0 : S 0 = 0 := sum_eq_zero fun k _ ↦ by
    simp [gamTermW, zero_pow (by omega : a + 2 + 2 * k ≠ 0)]
  have hintS : IntervalIntegrable S' MeasureTheory.volume 0 r :=
    (by unfold S'; fun_prop : Continuous S').intervalIntegrable 0 r
  have hintF : IntervalIntegrable (fun t : ℝ ↦ 2 * t ^ (a + 1) * Real.exp (-t ^ 2))
      MeasureTheory.volume 0 r :=
    (by fun_prop : Continuous fun t : ℝ ↦
      2 * t ^ (a + 1) * Real.exp (-t ^ 2)).intervalIntegrable 0 r
  have hftcS := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun t _ ↦ hasDerivAt_gamPartialW_m a M t) hintS
  have hlow : S r ≤ F0Val a r := by
    have hle := intervalIntegral.integral_mono_on hr0 hintS hintF fun t ht ↦ by
      dsimp only [S']
      have ht0 := ht.1
      have hpos : 0 ≤ 2 * gamCoeffW a M * t ^ (a + 3 + 2 * M) * Real.exp (-t ^ 2) := by
        have hg := gamCoeffW_pos_m a M
        positivity
      linarith
    unfold F0Val; linarith
  set U : ℝ → ℝ := fun t ↦ S t + 2 * gamTermW a (M + 1) t
  set U' : ℝ → ℝ := fun t ↦
    (2 * t ^ (a + 1) +
      gamCoeffW a (M + 1) * ((a + 2 + 2 * (M + 1 : ℕ) : ℝ) - 4 * t ^ 2) *
        t ^ (a + 3 + 2 * M)) * Real.exp (-t ^ 2)
  have hdU : ∀ t : ℝ, HasDerivAt U (U' t) t := fun t ↦ by
    refine ((hasDerivAt_gamPartialW_m a M t).add
      ((hasDerivAt_gamTermW_m a (M + 1) t).const_mul 2)).congr_deriv ?_
    dsimp only [U']
    have hc : (a + 2 + 2 * (M + 1 : ℕ) : ℝ) * gamCoeffW a (M + 1) = 2 * gamCoeffW a M := by
      conv_lhs => rw [gamCoeffW]
      have hne : (a : ℝ) + 2 + 2 * ((M : ℝ) + 1) ≠ 0 := by positivity
      push_cast; field_simp
    have hpow : t ^ (a + 3 + 2 * (M + 1)) = t ^ 2 * t ^ (a + 3 + 2 * M) := by
      rw [← pow_add, show a + 3 + 2 * (M + 1) = 2 + (a + 3 + 2 * M) by omega]
    have h2 : a + 1 + 2 * (M + 1) = a + 3 + 2 * M := by omega
    rw [h2, hpow]
    linear_combination (t ^ (a + 3 + 2 * M) * Real.exp (-t ^ 2)) * hc
  have hintU : IntervalIntegrable U' MeasureTheory.volume 0 r :=
    (by unfold U'; fun_prop : Continuous U').intervalIntegrable 0 r
  have hftcU := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ ↦ hdU t) hintU
  have hU0 : U 0 = 0 := by
    simp [U, hS0, gamTermW, zero_pow (by omega : a + 2 + 2 * (M + 1) ≠ 0)]
  have hhigh : F0Val a r ≤ U r := by
    have hle := intervalIntegral.integral_mono_on hr0 hintF hintU fun t ht ↦ by
      dsimp only [U']
      have ht0 := ht.1
      have htr : t ≤ 6 := ht.2.trans hr6
      have hMR : (72 : ℝ) ≤ (M : ℝ) := by exact_mod_cast hM
      have hcoef : 0 ≤ (a + 2 + 2 * (M + 1 : ℕ) : ℝ) - 4 * t ^ 2 := by
        push_cast; nlinarith [Nat.cast_nonneg (α := ℝ) a]
      have hpos : 0 ≤ gamCoeffW a (M + 1) *
          ((a + 2 + 2 * (M + 1 : ℕ) : ℝ) - 4 * t ^ 2) *
          t ^ (a + 3 + 2 * M) * Real.exp (-t ^ 2) := by
        have hg := gamCoeffW_pos_m a (M + 1)
        positivity
      linarith
    unfold F0Val; linarith
  exact ⟨hlow, hhigh⟩

private lemma gamSeriesLoopW_sound (shLag : ℕ) {p q a u : ℕ} (hp : 0 < p) (hq : 0 < q)
    (hu_pos : 0 < u) :
    let α : ℝ := (p : ℝ) / (q : ℝ)
    let κ : ℝ := (√α) ^ (a + 2)
    let r_α : ℝ := √α * ((u : ℝ) / 256)
    let sNum : ℤ := Int.ofNat (p * (u * u))
    let halfSDen : ℤ := Int.ofNat (32768 * q)
    ∀ (rem k : ℕ) (t s : Int × Int),
      1 ≤ k →
      memLagW shLag (gamTermW a (k - 1) r_α / κ) t →
      memLagW shLag (∑ j ∈ range k, gamTermW a j r_α / κ) s →
      let res := gamSeriesLoopW sNum halfSDen a rem k t s
      memLagW shLag (gamTermW a (k - 1 + rem) r_α / κ) res.1 ∧
        memLagW shLag (∑ j ∈ range (k + rem), gamTermW a j r_α / κ) res.2
  | 0, k, t, s, _, ht, hsAcc => by
    simp only [gamSeriesLoopW, add_zero]; exact ⟨ht, hsAcc⟩
  | rem + 1, k, t, s, hk1, ht, hsAcc => by
    simp only [gamSeriesLoopW]
    have hα0 : (0 : ℝ) < (p : ℝ) / (q : ℝ) := by positivity
    have hqR : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.2 hq
    let α : ℝ := (p : ℝ) / (q : ℝ)
    let κ : ℝ := (√α) ^ (a + 2)
    have hκ_pos : 0 < κ := pow_pos (Real.sqrt_pos.2 hα0) (a + 2)
    let r_α : ℝ := √α * ((u : ℝ) / 256)
    let sNum : ℤ := Int.ofNat (p * (u * u))
    let halfSDen : ℤ := Int.ofNat (32768 * q)
    have hsNum0 : 0 ≤ sNum := Int.natCast_nonneg _
    have hden_pos : (0 : ℤ) < halfSDen * Int.ofNat (a + 2 + 2 * k) := by
      dsimp only [halfSDen]; simp only [Int.ofNat_eq_natCast]; positivity
    have hmul : memLagW shLag ((gamTermW a (k - 1) r_α / κ) * (sNum : ℝ))
        (t.1 * sNum, t.2 * sNum) := by
      have hm := ivMulIntL_soundW ht sNum
      rwa [ivMulIntL, ite_eq_left hsNum0] at hm
    have hdiv := ivDivPosL_soundW hmul hden_pos
    have hval : (gamTermW a (k - 1) r_α / κ) * (sNum : ℝ) /
        (((halfSDen * Int.ofNat (a + 2 + 2 * k) : ℤ) : ℝ)) = gamTermW a k r_α / κ := by
      rcases k with _ | m
      · omega
      rw [Nat.add_sub_cancel]
      unfold gamTermW
      conv_rhs => rw [gamCoeffW]
      have hpow : r_α ^ (a + 2 + 2 * (m + 1)) = r_α ^ (a + 2 + 2 * m) * r_α ^ 2 := by
        rw [← pow_add, show a + 2 + 2 * (m + 1) = a + 2 + 2 * m + 2 by omega]
      have hr2 : r_α ^ 2 = ((p : ℝ) * (u : ℝ) ^ 2) / (65536 * (q : ℝ)) := by
        dsimp only [r_α]
        rw [mul_pow, Real.sq_sqrt hα0.le]
        field_simp [hqR.ne']; ring
      rw [hpow, hr2]
      dsimp only [sNum, halfSDen]
      generalize gamCoeffW a m = gm
      generalize r_α ^ (a + 2 + 2 * m) = rp
      push_cast [Int.ofNat_eq_natCast]
      have hne : (a : ℝ) + 2 + 2 * ((m : ℝ) + 1) ≠ 0 := by positivity
      field_simp [hκ_pos.ne', hqR.ne', hne]; ring
    rw [hval] at hdiv
    have hsAcc' : memLagW shLag (∑ j ∈ range (k + 1), gamTermW a j r_α / κ)
        (ivAddL s (ivDivPosL (t.1 * sNum, t.2 * sNum)
          (halfSDen * Int.ofNat (a + 2 + 2 * k)))) := by
      rw [sum_range_succ]; exact ivAddL_soundW hsAcc hdiv
    have ih := gamSeriesLoopW_sound shLag hp hq hu_pos rem (k + 1) _ _ (by omega)
      (by simpa only [Nat.add_sub_cancel] using hdiv) hsAcc'
    rwa [show k + 1 + rem = k + (rem + 1) by omega,
      show k + 1 - 1 + rem = k - 1 + (rem + 1) by omega] at ih

private lemma f0AndBdy0Weighted_sound (shLag : ℕ) {p q : ℕ} (hp : 0 < p) (hpq : p ≤ q)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {expArr : Array (Int × Int)} (hexp : expArr = expNegWeightedArr shLag p q uArr)
    (a : ℕ) {i : ℕ} (hi : i < uArr.size) :
    let α : ℝ := (p : ℝ) / (q : ℝ)
    let κ : ℝ := (√α) ^ (a + 2)
    let r_α : ℝ := √α * ((uArr.getD i 0 : ℝ) / 256)
    let res := f0AndBdy0Weighted shLag p q uArr expArr a i
    memLagW shLag (F0Val a r_α / κ) res.1 ∧
      memLagW shLag (bdyVal a 0 r_α / κ) res.2 := by
  have hq : 0 < q := lt_of_lt_of_le hp hpq
  have hqR : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.2 hq
  set α : ℝ := (p : ℝ) / (q : ℝ)
  have hα0 : 0 < α := by dsimp [α]; positivity
  have hα1 : α ≤ 1 := (div_le_one hqR).2 (Nat.cast_le.2 hpq)
  set κ : ℝ := (√α) ^ (a + 2)
  have hκ_pos : 0 < κ := pow_pos (Real.sqrt_pos.2 hα0) (a + 2)
  dsimp only
  unfold f0AndBdy0Weighted
  set u := uArr.getD i 0
  have hu1536 : u ≤ 1536 := dyadEdges256_le_1536 hu hi
  rcases Nat.eq_zero_or_pos u with h0 | hu_pos
  · rw [h0]; simp [F0Val, bdyVal, rTilde, memLagW, zero_pow (by omega : a + 2 ≠ 0)]
  · have hub : (u == 0) = false := beq_false_of_ne hu_pos.ne'
    dsimp only
    change memLagW shLag (F0Val a (√α * ((u : ℝ) / 256)) / κ)
        (if (u == 0) = true then ((0, 0), (0, 0)) else _).1 ∧
      memLagW shLag (bdyVal a 0 (√α * ((u : ℝ) / 256)) / κ)
        (if (u == 0) = true then ((0, 0), (0, 0)) else _).2
    rw [hub, ite_eq_right Bool.false_ne_true]; dsimp only
    set r_α : ℝ := √α * ((u : ℝ) / 256)
    have hr0 : 0 ≤ r_α := by
      dsimp only [r_α]; exact mul_nonneg (Real.sqrt_nonneg _) (by positivity)
    have hr6 : r_α ≤ 6 := by
      dsimp only [r_α]
      have hs1 : √α ≤ 1 := Real.sqrt_le_one.2 hα1
      have huR : (u : ℝ) ≤ 1536 := by exact_mod_cast hu1536
      calc √α * ((u : ℝ) / 256) ≤ 1 * 6 :=
            mul_le_mul hs1 (by linarith) (by positivity) zero_le_one
        _ = 6 := one_mul 6
    have hr2_eq : -r_α ^ 2 = -(α * ((u : ℝ) / 256) ^ 2) := by
      dsimp only [r_α]; rw [mul_pow, Real.sq_sqrt hα0.le]
    have hexp_i : memLagW shLag (Real.exp (-r_α ^ 2)) (expArr.getD i (0, 0)) := by
      rw [hexp, hr2_eq]
      unfold expNegWeightedArr
      rw [array_ofFn_getD _ i (0, 0) hi]
      exact expNegWeighted_sound shLag hp hpq hu1536
    set rPowNum : ℤ := Int.ofNat (u ^ (a + 2))
    set rPowDen : ℤ := (2 : ℤ) ^ (8 * (a + 2))
    set e := expArr.getD i (0, 0)
    set pref := ivDivPosL (e.1 * rPowNum, e.2 * rPowNum) rPowDen
    have hpref : memLagW shLag (bdyVal a 0 r_α / κ) pref := by
      have hn0 : 0 ≤ rPowNum := by
        dsimp only [rPowNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have hm' : memLagW shLag (Real.exp (-r_α ^ 2) * (rPowNum : ℝ))
          (e.1 * rPowNum, e.2 * rPowNum) := by
        simpa [ivMulIntL, hn0] using ivMulIntL_soundW hexp_i rPowNum
      have hd_pos : 0 < rPowDen := by dsimp only [rPowDen]; positivity
      have hdiv := ivDivPosL_soundW hm' hd_pos
      have hbdy_eq : Real.exp (-r_α ^ 2) * (rPowNum : ℝ) / (rPowDen : ℝ) =
          bdyVal a 0 r_α / κ := by
        have hrpow : r_α ^ (a + 2) / κ = (rPowNum : ℝ) / (rPowDen : ℝ) := by
          dsimp only [r_α, κ, rPowNum, rPowDen]
          rw [mul_pow, mul_div_cancel_left₀ _ hκ_pos.ne']
          push_cast [Int.ofNat_eq_natCast]
          rw [div_pow, show (256 : ℝ) = 2 ^ 8 by norm_num, ← pow_mul]
        unfold bdyVal rTilde
        simp only [eval_one, mul_one]
        rw [mul_div_assoc, ← hrpow]; ring
      rwa [hbdy_eq] at hdiv
    set t0 := ivDivPosL (pref.1 * 2, pref.2 * 2) (Int.ofNat (a + 2))
    have ht0 : memLagW shLag (gamTermW a 0 r_α / κ) t0 := by
      have hm' : memLagW shLag ((bdyVal a 0 r_α / κ) * 2) (pref.1 * 2, pref.2 * 2) := by
        simpa [ivMulIntL] using ivMulIntL_soundW hpref 2
      have hdiv := ivDivPosL_soundW hm'
        (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (a + 2))
      have heq : (bdyVal a 0 r_α / κ) * 2 / ((Int.ofNat (a + 2) : ℤ) : ℝ) =
          gamTermW a 0 r_α / κ := by
        unfold bdyVal gamTermW gamCoeffW rTilde
        simp only [eval_one, mul_one, mul_zero, add_zero]
        push_cast [Int.ofNat_eq_natCast]; ring
      rwa [heq] at hdiv
    have hs0 : memLagW shLag (∑ j ∈ range 1, gamTermW a j r_α / κ) t0 := by simpa using ht0
    set mTerms := lagTaylorTerms shLag
    have hm72 : 72 ≤ mTerms := le_trans (by decide : 72 ≤ 480) (Nat.le_max_left 480 _)
    set sNum : ℤ := Int.ofNat (p * (u * u))
    set halfSDen : ℤ := Int.ofNat (32768 * q)
    obtain ⟨htLast, hsAcc⟩ :=
      gamSeriesLoopW_sound shLag hp hq hu_pos mTerms 1 t0 t0 le_rfl ht0 hs0
    have htLast' : memLagW shLag (gamTermW a mTerms r_α / κ)
        (gamSeriesLoopW sNum halfSDen a mTerms 1 t0 t0).1 := by
      simpa only [show 1 - 1 + mTerms = mTerms by omega] using htLast
    have hsAcc' : memLagW shLag (∑ j ∈ range (mTerms + 1), gamTermW a j r_α / κ)
        (gamSeriesLoopW sNum halfSDen a mTerms 1 t0 t0).2 := by
      simpa only [Nat.add_comm 1 mTerms] using hsAcc
    generalize gamSeriesLoopW sNum halfSDen a mTerms 1 t0 t0 = gs at htLast' hsAcc' ⊢
    rcases gs with ⟨tLast, sAcc⟩
    dsimp only at htLast' hsAcc' ⊢
    obtain ⟨hF_lo, hF_hi⟩ := F0Val_series_M_bounds a hm72 hr0 hr6
    have hF_lo' : (∑ j ∈ range (mTerms + 1), gamTermW a j r_α / κ) ≤ F0Val a r_α / κ := by
      rw [← sum_div]; exact div_le_div_of_nonneg_right hF_lo hκ_pos.le
    have hF_hi' : F0Val a r_α / κ ≤
        (∑ j ∈ range (mTerms + 1), gamTermW a j r_α / κ) +
          2 * (gamTermW a (mTerms + 1) r_α / κ) := by
      have h1 := div_le_div_of_nonneg_right hF_hi hκ_pos.le
      rwa [add_div, sum_div, mul_div_assoc] at h1
    set rem : ℤ :=
      2 * (-((-tLast.2 * sNum) / (halfSDen * Int.ofNat (a + 2 + 2 * (mTerms + 1)))))
    have hrem : 2 * (gamTermW a (mTerms + 1) r_α / κ) * ((2 : ℝ) ^ shLag) ≤ (rem : ℝ) := by
      have hden_pos : (0 : ℤ) < halfSDen * Int.ofNat (a + 2 + 2 * (mTerms + 1)) := by
        dsimp only [halfSDen]; simp only [Int.ofNat_eq_natCast]; positivity
      have hs_nonneg : (0 : ℝ) ≤ (sNum : ℝ) := by
        dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have ht_hi : (gamTermW a mTerms r_α / κ) * (sNum : ℝ) * ((2 : ℝ) ^ shLag) ≤
          ((tLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right htLast'.2 hs_nonneg
        linarith [show (gamTermW a mTerms r_α / κ) * ((2 : ℝ) ^ shLag) * (sNum : ℝ) =
          (gamTermW a mTerms r_α / κ) * (sNum : ℝ) * ((2 : ℝ) ^ shLag) by ring]
      have hvalM : (gamTermW a (mTerms + 1) r_α / κ) * ((2 : ℝ) ^ shLag) *
          (((halfSDen * Int.ofNat (a + 2 + 2 * (mTerms + 1)) : ℤ) : ℝ)) =
          (gamTermW a mTerms r_α / κ) * (sNum : ℝ) * ((2 : ℝ) ^ shLag) := by
        unfold gamTermW
        conv_lhs => rw [gamCoeffW]
        have hpow : r_α ^ (a + 2 + 2 * (mTerms + 1)) = r_α ^ (a + 2 + 2 * mTerms) * r_α ^ 2 := by
          rw [← pow_add, show a + 2 + 2 * (mTerms + 1) = a + 2 + 2 * mTerms + 2 by omega]
        have hr2 : r_α ^ 2 = ((p : ℝ) * (u : ℝ) ^ 2) / (65536 * (q : ℝ)) := by
          dsimp only [r_α]
          rw [mul_pow, Real.sq_sqrt hα0.le]
          dsimp only [α]
          field_simp [hqR.ne']; ring
        rw [hpow, hr2]
        dsimp only [sNum, halfSDen]
        push_cast [Int.ofNat_eq_natCast]
        have hne : (a : ℝ) + 2 + 2 * ((mTerms : ℝ) + 1) ≠ 0 := by positivity
        field_simp [hκ_pos.ne', hqR.ne', hne]; ring
      have hceil := le_neg_ediv_neg_of_mul hden_pos (hvalM.trans_le ht_hi)
      dsimp only [rem]
      rw [show -tLast.2 * sNum = -(tLast.2 * sNum) by ring]
      push_cast at hceil ⊢; linarith
    have hdL_pos := dLagW_pos shLag
    refine ⟨⟨hsAcc'.1.trans (mul_le_mul_of_nonneg_right hF_lo' hdL_pos.le), ?_⟩, hpref⟩
    have h2 := mul_le_mul_of_nonneg_right hF_hi' hdL_pos.le
    rw [add_mul] at h2; push_cast; linarith [hsAcc'.2]

private lemma weightedDyadLagInt_zero (α : ℝ) (uArr : Array ℕ) (a i : ℕ) :
    weightedDyadLagInt α uArr a 0 i =
      F0Val a (√α * ((uArr.getD (i + 1) 0 : ℝ) / 256)) -
        F0Val a (√α * ((uArr.getD i 0 : ℝ) / 256)) := by
  unfold weightedDyadLagInt F0Val
  simp only [rTilde, eval_one, mul_one]
  have hint : ∀ u v : ℝ, IntervalIntegrable
      (fun t : ℝ ↦ 2 * t ^ (a + 1) * Real.exp (-t ^ 2)) MeasureTheory.volume u v :=
    fun u v ↦
      (by fun_prop : Continuous fun t : ℝ ↦ 2 * t ^ (a + 1) * Real.exp (-t ^ 2)).intervalIntegrable
        u v
  exact (intervalIntegral.integral_interval_sub_left (hint _ _) (hint _ _)).symm

private lemma hasDerivAt_neg_bdyVal_w (a n : ℕ) (r : ℝ) :
    HasDerivAt (fun t ↦ -bdyVal a n t)
      ((n + 1 : ℝ) * (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde (n + 1) a).eval (r ^ 2)) +
        ((2 * n + a : ℝ) / 2) *
          (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2))) r := by
  have hd_pow : HasDerivAt (fun t : ℝ ↦ t ^ (a + 2)) (((a + 2 : ℕ) : ℝ) * r ^ (a + 1)) r := by
    simpa using hasDerivAt_pow (a + 2) r
  have hd_exp : HasDerivAt (fun t : ℝ ↦ Real.exp (-t ^ 2)) (-2 * r * Real.exp (-r ^ 2)) r := by
    refine ((Real.hasDerivAt_exp (-r ^ 2)).comp r (hasDerivAt_pow 2 r).neg).congr_deriv ?_
    ring
  have hd_poly : HasDerivAt (fun t : ℝ ↦ (rTilde n a).eval (t ^ 2))
      ((rTilde n a).derivative.eval (r ^ 2) * (2 * r)) r := by
    have heq : (fun t : ℝ ↦ (rTilde n a).eval (t ^ 2)) =
        fun t ↦ ((rTilde n a).comp (X * X)).eval t := by funext t; simp [sq]
    rw [heq]
    refine (((rTilde n a).comp (X * X)).hasDerivAt r).congr_deriv ?_
    rw [derivative_comp, derivative_mul, derivative_X]; simp [sq]; ring
  refine (((hd_pow.mul hd_exp).mul hd_poly).neg).congr_deriv ?_
  dsimp only [Pi.mul_apply]
  have h1 := congrArg (Polynomial.eval (r ^ 2)) (rTilde_sub_deriv n a)
  simp only [eval_sub] at h1
  have h2 := congrArg (Polynomial.eval (r ^ 2)) (X_mul_rTilde_succ_a n a)
  simp only [eval_mul, eval_X, eval_add, eval_C] at h2
  have hderiv_eval : (rTilde n a).derivative.eval (r ^ 2) =
      (rTilde n a).eval (r ^ 2) - (rTilde n (a + 1)).eval (r ^ 2) := by linarith
  have hpow : r ^ (a + 2) * r = r ^ (a + 1) * r ^ 2 := by rw [pow_succ]; ring
  rw [hderiv_eval]
  push_cast
  linear_combination
    (2 * (rTilde n a).eval (r ^ 2) * Real.exp (-r ^ 2) -
      2 * ((rTilde n a).eval (r ^ 2) - (rTilde n (a + 1)).eval (r ^ 2)) *
        Real.exp (-r ^ 2)) * hpow +
    (2 * r ^ (a + 1) * Real.exp (-r ^ 2)) * h2

private lemma weightedDyadLagInt_succ (α : ℝ) (uArr : Array ℕ) (a n i : ℕ) :
    weightedDyadLagInt α uArr a (n + 1) i =
      ((weightedDyadLagInt α uArr a n i * (-(2 * (n : ℝ) + a)) +
        (bdyVal a n (√α * ((uArr.getD (i + 1) 0 : ℝ) / 256)) -
          bdyVal a n (√α * ((uArr.getD i 0 : ℝ) / 256))) * (-2)) /
        (2 * ((n : ℝ) + 1))) := by
  set ra := √α * ((uArr.getD i 0 : ℝ) / 256)
  set rb := √α * ((uArr.getD (i + 1) 0 : ℝ) / 256)
  set g1 : ℝ → ℝ := fun r ↦ 2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde (n + 1) a).eval (r ^ 2)
  set g0 : ℝ → ℝ := fun r ↦ 2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2)
  have hg1 : IntervalIntegrable g1 MeasureTheory.volume ra rb :=
    (by unfold g1; fun_prop : Continuous g1).intervalIntegrable ra rb
  have hg0 : IntervalIntegrable g0 MeasureTheory.volume ra rb :=
    (by unfold g0; fun_prop : Continuous g0).intervalIntegrable ra rb
  have hcomb : IntervalIntegrable
      (fun r ↦ (n + 1 : ℝ) * g1 r + ((2 * n + a : ℝ) / 2) * g0 r) MeasureTheory.volume ra rb :=
    (hg1.const_mul _).add (hg0.const_mul _)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun r _ ↦ hasDerivAt_neg_bdyVal_w a n r) hcomb
  rw [intervalIntegral.integral_add (hg1.const_mul _) (hg0.const_mul _),
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul] at hftc
  change (n + 1 : ℝ) * weightedDyadLagInt α uArr a (n + 1) i +
      ((2 * n + a : ℝ) / 2) * weightedDyadLagInt α uArr a n i =
    -bdyVal a n rb - -bdyVal a n ra at hftc
  have hne : 2 * ((n : ℝ) + 1) ≠ 0 := by positivity
  rw [eq_div_iff hne]; linarith

private lemma bdyVal_succ_weighted {p q : ℕ} (hp : 0 < p) (hq : 0 < q) (a n u : ℕ) :
    let α : ℝ := (p : ℝ) / (q : ℝ)
    let r_α : ℝ := √α * ((u : ℝ) / 256)
    let sDen : ℝ := 65536 * (q : ℝ)
    bdyVal a (n + 1) r_α =
      if u = 0 then 0
      else
        (bdyVal a n r_α * ((p : ℝ) * (u : ℝ) ^ 2 - sDen * (2 * (n : ℝ) + 1 + a)) +
          (if n = 0 then 0 else bdyVal a (n - 1) r_α) * (-(sDen * (n + a : ℝ)))) /
          (sDen * ((n : ℝ) + 1)) := by
  intro α r_α sDen
  have hα0 : 0 < α := by dsimp [α]; positivity
  have hqR : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.2 hq
  by_cases hu0 : u = 0
  · subst hu0; simp [r_α, bdyVal, zero_pow (by omega : a + 2 ≠ 0)]
  · rw [ite_eq_right hu0]
    have hr2 : ((p : ℝ) * (u : ℝ) ^ 2 - sDen * (2 * (n : ℝ) + 1 + a)) / sDen =
        r_α ^ 2 - (2 * (n : ℝ) + 1 + a) := by
      dsimp only [r_α, sDen]
      rw [mul_pow, Real.sq_sqrt hα0.le]
      dsimp only [α]
      field_simp [hqR.ne']; ring
    have hsDen_ne : sDen ≠ 0 := by dsimp [sDen]; positivity
    have hn1_ne : (n : ℝ) + 1 ≠ 0 := by positivity
    have hprod_ne : sDen * ((n : ℝ) + 1) ≠ 0 := mul_ne_zero hsDen_ne hn1_ne
    rw [eq_div_iff hprod_ne]
    cases n with
    | zero =>
      simp only [↓reduceIte, zero_mul, add_zero, Nat.cast_zero] at hr2 ⊢
      unfold bdyVal
      simp only [rTilde, eval_sub, eval_X, eval_C, eval_one, mul_one]
      have h1 : (p : ℝ) * (u : ℝ) ^ 2 - sDen * (2 * (0 : ℝ) + 1 + a) =
          (r_α ^ 2 - (2 * (0 : ℝ) + 1 + a)) * sDen :=
        (div_eq_iff hsDen_ne).1 hr2
      rw [h1]; ring
    | succ m =>
      simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte, Nat.add_sub_cancel]
      have hrec := congrArg (Polynomial.eval (r_α ^ 2)) (rTilde_rec_succ m a)
      simp only [eval_mul, eval_sub, eval_X, eval_C] at hrec
      have h1 : (p : ℝ) * (u : ℝ) ^ 2 - sDen * (2 * ((m + 1 : ℕ) : ℝ) + 1 + a) =
          (r_α ^ 2 - (2 * ((m + 1 : ℕ) : ℝ) + 1 + a)) * sDen :=
        (div_eq_iff hsDen_ne).1 hr2
      rw [h1]
      unfold bdyVal
      push_cast at hrec ⊢
      linear_combination (sDen * r_α ^ (a + 2) * Real.exp (-r_α ^ 2)) * hrec

private lemma risingFact_pos_w (n a : ℕ) : 0 < risingFact n a := by
  induction a with
  | zero => simp [risingFact]
  | succ r ih => simp only [risingFact]; exact Nat.mul_pos ih (by omega)

private lemma sqrtRatioIval512_sound {p q : ℕ} (hp : 0 < p) (hq : 0 < q) (a n : ℕ) :
    let sqIv := sqrtRatioIval512 p q a n
    let val := √(((p ^ (a + 2) : ℕ) : ℝ) / (((q ^ (a + 2) * risingFact n a : ℕ) : ℝ)))
    0 ≤ sqIv.1 ∧ 0 ≤ val ∧ memLagW 512 val sqIv := by
  intro sqIv val
  have hden_pos : 0 < q ^ (a + 2) * risingFact n a :=
    Nat.mul_pos (Nat.pow_pos hq) (risingFact_pos_w n a)
  have hdenR : (0 : ℝ) < ((q ^ (a + 2) * risingFact n a : ℕ) : ℝ) := Nat.cast_pos.2 hden_pos
  unfold sqIv sqrtRatioIval512
  dsimp only
  generalize hpow1024 : (2 : ℕ) ^ 1024 = p1024
  have hp1024_R : (p1024 : ℝ) = ((2 : ℝ) ^ 512) ^ 2 := by
    rw [← hpow1024, Nat.cast_pow, Nat.cast_ofNat, ← pow_mul (2 : ℝ) 512 2]
  generalize hnum_eq : p ^ (a + 2) * p1024 = num
  generalize hden_eq : q ^ (a + 2) * risingFact n a = den at hden_pos hdenR ⊢
  set qLo := num / den
  set qHi := (num + den - 1) / den
  refine ⟨Int.natCast_nonneg _, Real.sqrt_nonneg _, ?_⟩
  unfold memLagW
  have hval_sq : (val * ((2 : ℝ) ^ 512)) ^ 2 = (num : ℝ) / (den : ℝ) := by
    dsimp only [val]
    rw [hden_eq, mul_pow, Real.sq_sqrt (by positivity), ← hp1024_R, ← mul_div_right_comm,
      ← Nat.cast_mul, hnum_eq]
  have h1 : ((Nat.sqrt qLo : ℕ) : ℝ) ^ 2 ≤ (num : ℝ) / (den : ℝ) := by
    have hsq_le : Nat.sqrt qLo * Nat.sqrt qLo ≤ qLo := Nat.sqrt_le qLo
    have hqLo_le : qLo * den ≤ num := Nat.div_mul_le_self num den
    have hR1 : ((Nat.sqrt qLo : ℕ) : ℝ) ^ 2 ≤ (qLo : ℝ) := by
      rw [sq]; exact_mod_cast hsq_le
    have hR2 : (qLo : ℝ) ≤ (num : ℝ) / (den : ℝ) := by
      rw [le_div_iff₀ hdenR]; exact_mod_cast hqLo_le
    exact hR1.trans hR2
  have h2 : (num : ℝ) / (den : ℝ) ≤ ((Nat.sqrt qHi + 1 : ℕ) : ℝ) ^ 2 := by
    have hnum_le : num ≤ qHi * den := by
      dsimp only [qHi]
      clear hnum_eq hpow1024 hp1024_R hden_eq hval_sq h1
      have hdm := Nat.div_add_mod (num + den - 1) den
      rw [Nat.mul_comm] at hdm
      have hlt := Nat.mod_lt (num + den - 1) hden_pos
      omega
    have hsq_gt : qHi < (Nat.sqrt qHi + 1) * (Nat.sqrt qHi + 1) := Nat.lt_succ_sqrt qHi
    have hR1 : (num : ℝ) / (den : ℝ) ≤ (qHi : ℝ) := by
      rw [div_le_iff₀ hdenR]; exact_mod_cast hnum_le
    have hR2 : (qHi : ℝ) ≤ ((Nat.sqrt qHi + 1 : ℕ) : ℝ) ^ 2 := by
      rw [sq]; exact_mod_cast hsq_gt.le
    exact hR1.trans hR2
  have hnn : 0 ≤ val * ((2 : ℝ) ^ 512) := mul_nonneg (Real.sqrt_nonneg _) (by positivity)
  rw [← hval_sq] at h1 h2
  simp only [Int.ofNat_eq_natCast]
  exact ⟨le_of_sq_le_sq h1 hnn, le_of_sq_le_sq h2 (by positivity)⟩

private lemma roundCheck58_sound {shLag : ℕ} {x : ℝ} {pIv : Int × Int} {k : ℤ}
    (hx : memLagW (shLag + 512) x pIv) (hok : roundCheck58 shLag pIv = (true, k)) :
    |k| ≤ (2 ^ 58 : ℤ) ∧
      |((k : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - x| ≤ 1 / ((2 : ℝ) ^ 58) := by
  unfold roundCheck58 at hok
  simp only [Prod.mk.injEq, decide_eq_true_eq] at hok
  obtain ⟨⟨hk1, hk2, hlo, hhi⟩, hk_eq⟩ := hok
  subst hk_eq
  set unit : ℤ := (2 : ℤ) ^ (shLag + 454)
  have hunitR : (unit : ℝ) = (2 : ℝ) ^ (shLag + 454) := by dsimp [unit]; push_cast; rfl
  have hpow : (2 : ℝ) ^ (shLag + 512) = ((2 : ℝ) ^ 58) * (unit : ℝ) := by
    rw [hunitR, ← pow_add, show 58 + (shLag + 454) = shLag + 512 by omega]
  unfold memLagW at hx
  rw [hpow] at hx
  have hloR : (((((pIv.1 + pIv.2 + unit) / (2 * unit)) - 1) * unit : ℤ) : ℝ) ≤ (pIv.1 : ℝ) :=
    Int.cast_le.2 hlo
  have hhiR : (pIv.2 : ℝ) ≤ (((((pIv.1 + pIv.2 + unit) / (2 * unit)) + 1) * unit : ℤ) : ℝ) :=
    Int.cast_le.2 hhi
  set kval : ℤ := (pIv.1 + pIv.2 + unit) / (2 * unit)
  change |kval| ≤ (2 ^ 58 : ℤ) ∧ |((kval : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - x| ≤ 1 / ((2 : ℝ) ^ 58)
  have hk_abs : |kval| ≤ (2 ^ 58 : ℤ) := abs_le.2 ⟨by simpa [b58Int] using hk1,
    by simpa [b58Int] using hk2⟩
  refine ⟨hk_abs, ?_⟩
  push_cast at hloR hhiR
  have hu_pos : (0 : ℝ) < (unit : ℝ) := by rw [hunitR]; positivity
  have h58_pos : (0 : ℝ) < (2 : ℝ) ^ 58 := by positivity
  have hbu_pos : (0 : ℝ) < ((2 : ℝ) ^ 58) * (unit : ℝ) := mul_pos h58_pos hu_pos
  have hdiff_le : |(kval : ℝ) * (unit : ℝ) - x * (((2 : ℝ) ^ 58) * (unit : ℝ))| ≤ (unit : ℝ) :=
    abs_le.2 ⟨by linarith [hx.2], by linarith [hx.1]⟩
  have hrew : (kval : ℝ) / ((2 : ℝ) ^ 58) - x =
      ((kval : ℝ) * (unit : ℝ) - x * (((2 : ℝ) ^ 58) * (unit : ℝ))) /
        (((2 : ℝ) ^ 58) * (unit : ℝ)) := by
    field_simp [h58_pos.ne', hu_pos.ne']
  rw [hrew, abs_div, abs_of_pos hbu_pos]
  calc |(kval : ℝ) * (unit : ℝ) - x * (((2 : ℝ) ^ 58) * (unit : ℝ))| /
          (((2 : ℝ) ^ 58) * (unit : ℝ))
      ≤ (unit : ℝ) / (((2 : ℝ) ^ 58) * (unit : ℝ)) :=
        div_le_div_of_nonneg_right hdiff_le hbu_pos.le
    _ = 1 / ((2 : ℝ) ^ 58) := by field_simp [hu_pos.ne']

private lemma normLagBin_eq_scaled_mul_sqrtRatio {p q : ℕ} (hp : 0 < p) (hq : 0 < q)
    {uArr : Array ℕ} (a n : ℕ) {b : ℕ} (hbn : b < uArr.size - 1) :
    (weightedDyadLagInt ((p : ℝ) / (q : ℝ)) uArr a n b /
        (√((p : ℝ) / (q : ℝ))) ^ (a + 2)) *
      √(((p ^ (a + 2) : ℕ) : ℝ) / (((q ^ (a + 2) * risingFact n a : ℕ) : ℝ))) =
    normLagBin ((p : ℝ) / (q : ℝ)) uArr a n b := by
  unfold normLagBin
  rw [ite_eq_left hbn]
  have hα0 : (0 : ℝ) < (p : ℝ) / (q : ℝ) := by positivity
  have hκ_pos : (0 : ℝ) < (√((p : ℝ) / (q : ℝ))) ^ (a + 2) :=
    pow_pos (Real.sqrt_pos.2 hα0) (a + 2)
  have hrf_pos : (0 : ℝ) < (risingFact n a : ℝ) := Nat.cast_pos.2 (risingFact_pos_w n a)
  have hratio : √(((p ^ (a + 2) : ℕ) : ℝ) / (((q ^ (a + 2) * risingFact n a : ℕ) : ℝ))) =
      ((√((p : ℝ) / (q : ℝ))) ^ (a + 2)) / √(risingFact n a : ℝ) := by
    have hrhs_nn : 0 ≤ ((√((p : ℝ) / (q : ℝ))) ^ (a + 2)) / √(risingFact n a : ℝ) := by positivity
    rw [Real.sqrt_eq_iff_eq_sq (by positivity) hrhs_nn, div_pow,
      Real.sq_sqrt hrf_pos.le, ← pow_mul, mul_comm (a + 2) 2, pow_mul,
      Real.sq_sqrt hα0.le, div_pow, div_div]
    push_cast; rfl
  rw [hratio]
  field_simp [hκ_pos.ne', (Real.sqrt_pos.2 hrf_pos).ne']

private lemma emitNormRow58_sound {shLag p q : ℕ} (hp : 0 < p) (hq : 0 < q)
    {uArr : Array ℕ} (a n : ℕ) {jc : Array (Int × Int)}
    (hjc : ∀ b < uArr.size - 1,
      memLagW shLag
        (weightedDyadLagInt ((p : ℝ) / (q : ℝ)) uArr a n b /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (jc.getD b (0, 0)))
    {row : Array Int}
    (hok : emitNormRow58 shLag p q a n (uArr.size - 1) jc = (true, row)) :
    row.size = 160 ∧
    ∀ b < 160,
      let k := row.getD b 0
      |k| ≤ (2 ^ 58 : ℤ) ∧
      |((k : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin ((p : ℝ) / (q : ℝ)) uArr a n b| ≤
        1 / ((2 : ℝ) ^ 58) := by
  unfold emitNormRow58 at hok
  simp only [Prod.mk.injEq] at hok
  obtain ⟨hok_all, hrow_eq⟩ := hok
  subst hrow_eq
  refine ⟨Array.size_ofFn, fun b hb ↦ ?_⟩
  rw [array_ofFn_getD _ b 0 hb]; dsimp only
  have hpair_ok := List.all_eq_true.1 hok_all b (List.mem_range.2 hb)
  rw [array_ofFn_getD _ b (false, 0) hb] at hpair_ok ⊢
  dsimp only at hpair_ok ⊢
  by_cases hbn : b < uArr.size - 1
  · rw [ite_eq_left hbn] at hpair_ok ⊢
    obtain ⟨hsq0, hval0, hsq_mem⟩ := sqrtRatioIval512_sound hp hq a n
    have hmul := ivMulNonnegR_sound (hjc b hbn) hsq_mem hsq0 hval0
    rw [normLagBin_eq_scaled_mul_sqrtRatio hp hq a n hbn] at hmul
    generalize hrc : roundCheck58 shLag
      (ivMulNonnegR (jc.getD b (0, 0)) (sqrtRatioIval512 p q a n)) = rc at hpair_ok ⊢
    have hrc_eq : roundCheck58 shLag
        (ivMulNonnegR (jc.getD b (0, 0)) (sqrtRatioIval512 p q a n)) = (true, rc.2) :=
      hrc.trans (Prod.ext hpair_ok rfl)
    exact roundCheck58_sound hmul hrc_eq
  · rw [ite_eq_right hbn]
    unfold normLagBin
    rw [ite_eq_right hbn]
    simp only [Int.cast_zero, zero_div, sub_zero, abs_zero]
    exact ⟨by positivity, by positivity⟩

private lemma lagStepWeighted_sound {shLag p q : ℕ} (hp : 0 < p) (hq : 0 < q)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true) (a n : ℕ)
    {jc bdym1 bdy0 : Array (Int × Int)}
    (hjc : ∀ i < uArr.size - 1,
      memLagW shLag
        (weightedDyadLagInt ((p : ℝ) / (q : ℝ)) uArr a n i /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (jc.getD i (0, 0)))
    (hbm1 : ∀ i < uArr.size,
      memLagW shLag
        ((if n = 0 then 0
          else bdyVal a (n - 1) (√((p : ℝ) / (q : ℝ)) * ((uArr.getD i 0 : ℝ) / 256))) /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (bdym1.getD i (0, 0)))
    (hb0 : ∀ i < uArr.size,
      memLagW shLag
        (bdyVal a n (√((p : ℝ) / (q : ℝ)) * ((uArr.getD i 0 : ℝ) / 256)) /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (bdy0.getD i (0, 0))) :
    let (jn, bdyNext) := lagStepWeighted p q uArr a n jc bdym1 bdy0
    (∀ i < uArr.size - 1,
      memLagW shLag
        (weightedDyadLagInt ((p : ℝ) / (q : ℝ)) uArr a (n + 1) i /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (jn.getD i (0, 0))) ∧
    (∀ i < uArr.size,
      memLagW shLag
        (bdyVal a (n + 1) (√((p : ℝ) / (q : ℝ)) * ((uArr.getD i 0 : ℝ) / 256)) /
          (√((p : ℝ) / (q : ℝ))) ^ (a + 2))
        (bdyNext.getD i (0, 0))) := by
  obtain ⟨hsz2, _, _, _⟩ := dyadEdges256_strictMono hu
  set α : ℝ := (p : ℝ) / (q : ℝ)
  have hα0 : 0 < α := by dsimp [α]; positivity
  set κ : ℝ := (√α) ^ (a + 2)
  have hκ_pos : 0 < κ := pow_pos (Real.sqrt_pos.2 hα0) (a + 2)
  unfold lagStepWeighted; dsimp only
  refine ⟨fun i hi ↦ ?_, fun i hi ↦ ?_⟩
  · rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
    have ht1 := ivMulIntL_soundW (hjc i hi) (-(Int.ofNat (2 * n + a)))
    have ht2 := ivMulIntL_soundW (ivSubL_soundW (hb0 (i + 1) (by omega)) (hb0 i (by omega))) (-2)
    have hdiv := ivDivPosL_soundW (ivAddL_soundW ht1 ht2)
      (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (2 * (n + 1)))
    have hval : ((weightedDyadLagInt α uArr a n i / κ * ((-(Int.ofNat (2 * n + a)) : ℤ) : ℝ) +
          (bdyVal a n (√α * ((uArr.getD (i + 1) 0 : ℝ) / 256)) / κ -
            bdyVal a n (√α * ((uArr.getD i 0 : ℝ) / 256)) / κ) * ((-2 : ℤ) : ℝ)) /
          ((Int.ofNat (2 * (n + 1)) : ℤ) : ℝ)) =
        weightedDyadLagInt α uArr a (n + 1) i / κ := by
      rw [weightedDyadLagInt_succ]
      have hn1 : 2 * ((n : ℝ) + 1) ≠ 0 := by positivity
      push_cast [Int.ofNat_eq_natCast]
      field_simp [hκ_pos.ne', hn1]
    rwa [hval] at hdiv
  · rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
    set u := uArr.getD i 0
    rcases Nat.eq_zero_or_pos u with hu0 | hu_pos
    · rw [bdyVal_succ_weighted hp hq a n u, hu0]; simp [memLagW]
    · rw [show (u == 0) = false from beq_false_of_ne hu_pos.ne',
        ite_eq_right Bool.false_ne_true]
      set sDenZ : ℤ := Int.ofNat (65536 * q)
      set numS : ℤ := Int.ofNat (p * (u * u)) - sDenZ * Int.ofNat (2 * n + 1 + a)
      have hp1 := ivMulIntL_soundW (hb0 i hi) numS
      have hp2 := ivMulIntL_soundW (hbm1 i hi) (-(sDenZ * Int.ofNat (n + a)))
      have hden_pos : (0 : ℤ) < sDenZ * Int.ofNat (n + 1) := by
        dsimp only [sDenZ]; simp only [Int.ofNat_eq_natCast]; positivity
      have hdiv := ivDivPosL_soundW (ivAddL_soundW hp1 hp2) hden_pos
      have hval : ((bdyVal a n (√α * ((u : ℝ) / 256)) / κ * (numS : ℝ) +
            (if n = 0 then 0 else bdyVal a (n - 1) (√α * ((u : ℝ) / 256))) / κ *
              ((-(sDenZ * Int.ofNat (n + a)) : ℤ) : ℝ)) /
            (((sDenZ * Int.ofNat (n + 1) : ℤ) : ℝ))) =
          bdyVal a (n + 1) (√α * ((u : ℝ) / 256)) / κ := by
        have hbs := bdyVal_succ_weighted hp hq a n u
        dsimp only at hbs
        change bdyVal a (n + 1) (√α * ((u : ℝ) / 256)) = _ at hbs
        rw [hbs, ite_eq_right hu_pos.ne']
        have hqR : (0 : ℝ) < (q : ℝ) := Nat.cast_pos.2 hq
        have hn1 : (n : ℝ) + 1 ≠ 0 := by positivity
        dsimp only [numS, sDenZ, α]
        push_cast [Int.ofNat_eq_natCast]
        field_simp [hκ_pos.ne', hqR.ne', hn1]
      rwa [hval] at hdiv

private lemma lagStreamLoop_sound {shLag p q : ℕ} (hp : 0 < p) (hq : 0 < q)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true) (a : ℕ) :
    let α : ℝ := (p : ℝ) / (q : ℝ)
    let κ : ℝ := (√α) ^ (a + 2)
    let nBins := uArr.size - 1
    ∀ (rem n : ℕ) (jc bdym1 bdy0 : Array (Int × Int)) (okAcc : Bool)
      (out rows : Array (Array Int)),
      out.size = n →
      (okAcc = true →
        ∀ k < n, (out.getD k #[]).size = 160 ∧
          ∀ b < 160,
            let v := (out.getD k #[]).getD b 0
            |v| ≤ (2 ^ 58 : ℤ) ∧
            |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin α uArr a k b| ≤ 1 / ((2 : ℝ) ^ 58)) →
      (∀ i < nBins,
        memLagW shLag (weightedDyadLagInt α uArr a n i / κ) (jc.getD i (0, 0))) →
      (∀ i < uArr.size,
        memLagW shLag
          ((if n = 0 then 0 else bdyVal a (n - 1) (√α * ((uArr.getD i 0 : ℝ) / 256))) / κ)
          (bdym1.getD i (0, 0))) →
      (∀ i < uArr.size,
        memLagW shLag (bdyVal a n (√α * ((uArr.getD i 0 : ℝ) / 256)) / κ) (bdy0.getD i (0, 0))) →
      lagStreamLoop shLag p q uArr a rem n jc bdym1 bdy0 okAcc out = (true, rows) →
      rows.size = n + rem ∧
      ∀ k < n + rem, (rows.getD k #[]).size = 160 ∧
        ∀ b < 160,
          let v := (rows.getD k #[]).getD b 0
          |v| ≤ (2 ^ 58 : ℤ) ∧
          |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin α uArr a k b| ≤ 1 / ((2 : ℝ) ^ 58)
  | 0, n, _, _, _, okAcc, out, rows, hsize, hout, _, _, _, hloop => by
    simp only [lagStreamLoop, Prod.mk.injEq] at hloop
    obtain ⟨hok, rfl⟩ := hloop
    simpa [add_zero, hsize] using hout hok
  | rem + 1, n, jc, bdym1, bdy0, okAcc, out, rows, hsize, hout, hjc, hbm1, hb0, hloop => by
    simp only [lagStreamLoop] at hloop
    generalize her : emitNormRow58 shLag p q a n (uArr.size - 1) jc = er at hloop
    generalize hst : lagStepWeighted p q uArr a n jc bdym1 bdy0 = st at hloop
    have hok_true : (okAcc && er.1) = true := by
      by_contra hfalse
      have hf : (okAcc && er.1) = false := Bool.eq_false_iff.2 hfalse
      rw [hf] at hloop
      have h_preserve_false : ∀ (r m : ℕ) (j bm b0 : Array (Int × Int)) (acc : Array (Array Int)),
          (lagStreamLoop shLag p q uArr a r m j bm b0 false acc).1 = false := by
        intro r
        induction r with
        | zero => intros; rfl
        | succ r ih => intros; simp only [lagStreamLoop, Bool.false_and]; exact ih ..
      have h1 := congrArg Prod.fst hloop
      rw [h_preserve_false] at h1
      exact Bool.false_ne_true h1
    obtain ⟨hokAcc_t, her_t⟩ := Bool.and_eq_true_iff.1 hok_true
    have her_eq : emitNormRow58 shLag p q a n (uArr.size - 1) jc = (true, er.2) :=
      her.trans (Prod.ext her_t rfl)
    obtain ⟨hrow_sz, hrow_ok⟩ := emitNormRow58_sound hp hq a n hjc her_eq
    have hstep := lagStepWeighted_sound hp hq hu a n hjc hbm1 hb0
    rw [hst] at hstep
    obtain ⟨hjn, hbNext⟩ := hstep
    have hout' : (okAcc && er.1) = true →
        ∀ k < n + 1, ((out.push er.2).getD k #[]).size = 160 ∧
          ∀ b < 160,
            let v := ((out.push er.2).getD k #[]).getD b 0
            |v| ≤ (2 ^ 58 : ℤ) ∧
            |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
                normLagBin ((p : ℝ) / (q : ℝ)) uArr a k b| ≤ 1 / ((2 : ℝ) ^ 58) := by
      intro _ k hk
      rcases Nat.lt_succ_iff_lt_or_eq.1 hk with hlt | rfl
      · rw [array_push_getD_lt_wide out er.2 #[] (by omega)]
        exact hout hokAcc_t k hlt
      · rw [array_push_getD_eq_wide out er.2 #[] hsize]
        exact ⟨hrow_sz, hrow_ok⟩
    have ih := lagStreamLoop_sound hp hq hu a rem (n + 1) st.1 bdy0 st.2 (okAcc && er.1)
      (out.push er.2) rows (by simp [hsize]) hout' hjn
      (fun i hi ↦ by
        simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte, Nat.add_sub_cancel]
        exact hb0 i hi)
      hbNext hloop
    simpa [show n + 1 + rem = n + (rem + 1) by omega] using ih

/-- Soundness of `normLagOrderWithExp58` sharing a precomputed `expNegWeightedArr`. -/
theorem normLagOrderWithExp58_sound {shLag p q : ℕ}
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {expArr : Array (Int × Int)} (hexp : expArr = expNegWeightedArr shLag p q uArr)
    {a count : ℕ} {rows : Array (Array Int)}
    (hok : normLagOrderWithExp58 shLag p q uArr expArr a count = (true, rows)) :
    0 < p ∧ p ≤ q ∧ uArr.size - 1 ≤ 160 ∧ rows.size = count ∧
    ∀ n < count, (rows.getD n #[]).size = 160 ∧
      ∀ b < 160,
        let v := (rows.getD n #[]).getD b 0
        |v| ≤ (2 ^ 58 : ℤ) ∧
        |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin ((p : ℝ) / (q : ℝ)) uArr a n b| ≤
          1 / ((2 : ℝ) ^ 58) := by
  unfold normLagOrderWithExp58 at hok
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hok
  obtain ⟨⟨⟨hp, hpq, hnBins⟩, hloop_ok⟩, hrows_eq⟩ := hok
  have hq : 0 < q := lt_of_lt_of_le hp hpq
  set nPts := uArr.size
  set nBins := nPts - 1
  set fb := Array.ofFn fun (iIdx : Fin nPts) ↦ f0AndBdy0Weighted shLag p q uArr expArr a iIdx.val
  set j0 := Array.ofFn fun (iIdx : Fin nBins) ↦
    ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
  set bdy0 := Array.ofFn fun (iIdx : Fin nPts) ↦ (fb.getD iIdx.val ((0, 0), (0, 0))).2
  set bdym1 := Array.replicate nPts ((0 : ℤ), (0 : ℤ))
  set α : ℝ := (p : ℝ) / (q : ℝ)
  have hα0 : 0 < α := by dsimp [α]; positivity
  set κ : ℝ := (√α) ^ (a + 2)
  have hfb : ∀ m < nPts,
      memLagW shLag (F0Val a (√α * ((uArr.getD m 0 : ℝ) / 256)) / κ)
        (fb.getD m ((0, 0), (0, 0))).1 ∧
      memLagW shLag (bdyVal a 0 (√α * ((uArr.getD m 0 : ℝ) / 256)) / κ)
        (fb.getD m ((0, 0), (0, 0))).2 := by
    intro m hm
    rw [array_ofFn_getD _ m ((0, 0), (0, 0)) hm]
    exact f0AndBdy0Weighted_sound shLag hp hpq hu hexp a hm
  have hj0 : ∀ m < nBins,
      memLagW shLag (weightedDyadLagInt α uArr a 0 m / κ) (j0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm, weightedDyadLagInt_zero, sub_div]
    exact ivSubL_soundW (hfb (m + 1) (by omega)).1 (hfb m (by omega)).1
  have hb0 : ∀ m < nPts,
      memLagW shLag (bdyVal a 0 (√α * ((uArr.getD m 0 : ℝ) / 256)) / κ) (bdy0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm]
    exact (hfb m hm).2
  have hbm1 : ∀ m < nPts, memLagW shLag (0 / κ) (bdym1.getD m (0, 0)) := by
    intro m hm
    simp [bdym1, Array.getD, hm, memLagW]
  have hres_eq : lagStreamLoop shLag p q uArr a count 0 j0 bdym1 bdy0 true
      (Array.mkEmpty count) = (true, rows) := Prod.ext hloop_ok hrows_eq
  obtain ⟨hsz, hall⟩ := lagStreamLoop_sound hp hq hu a count 0 j0 bdym1 bdy0 true
    (Array.mkEmpty count) rows (by simp) (fun _ k hk ↦ (Nat.not_lt_zero k hk).elim)
    hj0 (fun m hm ↦ by simpa using hbm1 m hm) hb0 hres_eq
  exact ⟨hp, hpq, hnBins, by simpa using hsz, by simpa using hall⟩

/-- Soundness of `normLagOrder58` for a single angular order `a`. -/
theorem normLagOrder58_sound {shLag p q : ℕ}
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {a count : ℕ} {rows : Array (Array Int)}
    (hok : normLagOrder58 shLag p q uArr a count = (true, rows)) :
    0 < p ∧ p ≤ q ∧ uArr.size - 1 ≤ 160 ∧ rows.size = count ∧
    ∀ n < count, (rows.getD n #[]).size = 160 ∧
      ∀ b < 160,
        let v := (rows.getD n #[]).getD b 0
        |v| ≤ (2 ^ 58 : ℤ) ∧
        |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin ((p : ℝ) / (q : ℝ)) uArr a n b| ≤
          1 / ((2 : ℝ) ^ 58) :=
  normLagOrderWithExp58_sound hu rfl hok

/-- Soundness of `normLagMulti58` across a list of `(a, count)` pairs. -/
theorem normLagMulti58_sound {shLag p q : ℕ}
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {orders : List (ℕ × ℕ)} {allRows : Array (Array (Array Int))}
    (hok : normLagMulti58 shLag p q uArr orders = (true, allRows)) :
    allRows.size = orders.length ∧
    ∀ idx < orders.length,
      let ac := orders.getD idx (0, 0)
      let rows := allRows.getD idx #[]
      0 < p ∧ p ≤ q ∧ uArr.size - 1 ≤ 160 ∧ rows.size = ac.2 ∧
      ∀ n < ac.2, (rows.getD n #[]).size = 160 ∧
        ∀ b < 160,
          let v := (rows.getD n #[]).getD b 0
          |v| ≤ (2 ^ 58 : ℤ) ∧
          |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin ((p : ℝ) / (q : ℝ)) uArr ac.1 n b| ≤
            1 / ((2 : ℝ) ^ 58) := by
  unfold normLagMulti58 at hok
  set expArr := expNegWeightedArr shLag p q uArr
  suffices hfold : ∀ (rem : List (ℕ × ℕ)) (okInit : Bool) (accInit : Array (Array (Array Int))),
      rem.foldl
        (fun (acc : Bool × Array (Array (Array Int))) (ac : ℕ × ℕ) ↦
          let (ok, rows) := normLagOrderWithExp58 shLag p q uArr expArr ac.1 ac.2
          (acc.1 && ok, acc.2.push rows))
        (okInit, accInit) = (true, allRows) →
      (∀ j < accInit.size, allRows.getD j #[] = accInit.getD j #[]) ∧
      allRows.size = accInit.size + rem.length ∧
      okInit = true ∧
      ∀ k < rem.length,
        let ac := rem.getD k (0, 0)
        let rows := allRows.getD (accInit.size + k) #[]
        0 < p ∧ p ≤ q ∧ uArr.size - 1 ≤ 160 ∧ rows.size = ac.2 ∧
        ∀ n < ac.2, (rows.getD n #[]).size = 160 ∧
          ∀ b < 160,
            let v := (rows.getD n #[]).getD b 0
            |v| ≤ (2 ^ 58 : ℤ) ∧
            |((v : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - normLagBin ((p : ℝ) / (q : ℝ)) uArr ac.1 n b| ≤
              1 / ((2 : ℝ) ^ 58) by
    obtain ⟨_, hsz, _, hall⟩ := hfold orders true #[] hok
    exact ⟨by simpa using hsz, fun idx hidx ↦ by simpa using hall idx hidx⟩
  intro rem
  induction rem with
  | nil =>
    intro okInit accInit h
    simp only [List.foldl_nil, Prod.mk.injEq, List.length_nil, add_zero] at h ⊢
    obtain ⟨rfl, rfl⟩ := h
    exact ⟨fun _ _ ↦ rfl, rfl, rfl, fun k hk ↦ (Nat.not_lt_zero k hk).elim⟩
  | cons ac rest ih =>
    intro okInit accInit h
    simp only [List.foldl_cons] at h
    generalize hnr : normLagOrderWithExp58 shLag p q uArr expArr ac.1 ac.2 = nr at h
    obtain ⟨hprefix, hsz, hok_both, hrest⟩ := ih (okInit && nr.1) (accInit.push nr.2) h
    obtain ⟨hokInit, hnr1⟩ := Bool.and_eq_true_iff.1 hok_both
    have hnr_eq : normLagOrderWithExp58 shLag p q uArr expArr ac.1 ac.2 = (true, nr.2) :=
      hnr.trans (Prod.ext hnr1 rfl)
    have hac_sound := normLagOrderWithExp58_sound hu rfl hnr_eq
    refine ⟨fun j hj ↦ ?_, by simpa [Array.size_push, Nat.add_assoc, Nat.add_comm 1] using hsz,
      hokInit, fun k hk ↦ ?_⟩
    · rw [hprefix j (by rw [Array.size_push]; omega),
        array_push_getD_lt_wide accInit nr.2 #[] hj]
    · cases k with
      | zero =>
        simp only [Nat.add_zero, List.getD_cons_zero]
        have hget : allRows.getD accInit.size #[] = nr.2 := by
          rw [hprefix accInit.size (by rw [Array.size_push]; omega),
            array_push_getD_eq_wide accInit nr.2 #[] rfl]
        rwa [hget]
      | succ k' =>
        have hk' : k' < rest.length := by simpa [List.length_cons] using hk
        have hr := hrest k' hk'
        simpa [Array.size_push, List.getD_cons_succ,
          show accInit.size + (k' + 1) = accInit.size + 1 + k' by omega] using hr

end

end Grothe.Upper.Weighted

