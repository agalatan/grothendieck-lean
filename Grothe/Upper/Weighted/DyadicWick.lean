import Grothe.Upper.Weighted.SymmetricPower
import Grothe.Upper.Rounding.WideCell

set_option warningAsError true
set_option maxRecDepth 2000

/-!
# Dyadic Cell Maps, Normalized Laguerre Contractions, and Exact Wick-to-Frobenius Bridge

Connects the executable dyadic cell maps (`WideCell`), the weighted Wick projection identities
(`PhaseSplit`), the weighted Schur Hardy tails (`ProjectionTail`), and the symmetric-power /
descending-Horner Frobenius error machinery (`SymmetricPower`) into an end-to-end certified
upper-bound pipeline:

1. Rescaled wide cell maps `scaledWideCellFn`, polynomial convolution identities (`polyConvR`,
   `polyConvC`), algebraic unit-disk soundness for the 33-mode quartic 4-sine map
   (`1 + 2 i θ - 2 θ² - (6/5) i θ³ + (2/5) θ⁴`, denominator `2^{88}`) and the 82-mode
   phase-corrected reflected map (`(1 + i ψ)(1 - ψ²/2)` times a 64-mode SOS-certified polynomial,
   denominator `2^{78}`);
2. Weighted radial bin masses `weightedBinMass` and normalized Laguerre bin matrices `normLagBin`
   on `muAlpha α` (`α > 0`), proving Bessel operator-norm contraction (`OpNormLe N K ... 1`) and
   row `ℓ¹` contraction (`∑_{b < K} |normLagBin ...| ≤ 1`) via `integral_norm_orthProj_sq`;
3. Exact 2D weighted-Wick overlap formula `coeffAlpha2_scaledWideCellFn`, Parseval total mode
   energy bound (`≤ 1`), smoothed quartic bidegree energy identification with `exactQuarticRot`,
   and unsmoothed reflected bidegree energy identification with `exactReflEnergy`;
4. Weighted residual enclosures (`quartic_residual`, 2D bilinear projection credit, 1st-coordinate
   conditional projection `full - low` bound) and signed reflected two-radius Hardy tail
   `neg_reflected_two_radius_tail_le`;
5. Multi-cutoff `ℓ¹`-perturbed convex Haagerup slope transfer `multi_cutoff_l1_transfer`.
-/

namespace Grothe.Upper.Weighted

open MeasureTheory ProbabilityTheory Finset Polynomial Complex Real
open Grothe.Upper Grothe.Upper.Optima Grothe.Upper.Kernel
open Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open scoped ComplexConjugate InnerProductSpace

noncomputable section

/-! ### 1. Rescaled wide cell maps and quartic / reflected unit-disk soundness -/

/-- Wide-mode dyadic charge-one cell map with an additional power-of-two denominator `2 ^ shExtra`
(total Fourier denominator `2 ^ (24 + shExtra)`). -/
def scaledWideCellFn (shExtra : ℕ) (u1 u2 lut1 lut2 : Array ℕ)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) (u : ℂ × ℂ) : ℂ :=
  wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u /
    (((2 : ℝ) ^ shExtra : ℝ) : ℂ)

theorem measurable_scaledWideCellFn (shExtra : ℕ) (u1 u2 lut1 lut2 : Array ℕ)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) :
    Measurable (scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr) :=
  (measurable_wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr).div_const _

theorem scaledWideCellFn_rot2 (shExtra : ℕ) (u1 u2 lut1 lut2 : Array ℕ)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int)
    {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr (rot2 c u) =
      c * scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u := by
  unfold scaledWideCellFn
  rw [wideCellFn_rot2 u1 u2 lut1 lut2 nModes mCenter creArr cimArr hc u, mul_div_assoc]

/-- Integer polynomial Cauchy product of lengths `m` and `n` (`m + n - 1` output slots). -/
def polyConvR (m n : ℕ) (A B : ℕ → ℤ) (k : ℕ) : ℤ :=
  ∑ a ∈ range m, if a ≤ k ∧ k - a < n then A a * B (k - a) else 0

lemma polyConvR_eval (m n : ℕ) (hm : 0 < m) (hn : 0 < n) (A B : ℕ → ℤ) (w : ℂ) :
    (∑ k ∈ range (m + n - 1), ((polyConvR m n A B k : ℤ) : ℂ) * w ^ k) =
      (∑ a ∈ range m, ((A a : ℤ) : ℂ) * w ^ a) *
        (∑ b ∈ range n, ((B b : ℤ) : ℂ) * w ^ b) := by
  have hlhs : (∑ k ∈ range (m + n - 1), ((polyConvR m n A B k : ℤ) : ℂ) * w ^ k) =
      ∑ a ∈ range m, ∑ k ∈ range (m + n - 1),
        ((if a ≤ k ∧ k - a < n then A a * B (k - a) else 0 : ℤ) : ℂ) * w ^ k := by
    unfold polyConvR
    simp_rw [Int.cast_sum, sum_mul]
    rw [sum_comm]
  rw [hlhs, sum_mul]
  refine sum_congr rfl fun a ha ↦ ?_
  have ham : a < m := mem_range.1 ha
  rw [mul_sum]
  have hinner : ∑ k ∈ range (m + n - 1),
        ((if a ≤ k ∧ k - a < n then A a * B (k - a) else 0 : ℤ) : ℂ) * w ^ k =
      ∑ b ∈ range n, ((A a * B b : ℤ) : ℂ) * w ^ (a + b) := by
    let φ : ℕ → ℕ := fun b ↦ a + b
    have hinj : Set.InjOn φ (range n : Set ℕ) :=
      fun b₁ _ b₂ _ h ↦ by dsimp [φ] at h; omega
    have hsub : (range n).image φ ⊆ range (m + n - 1) := by
      intro k hk
      rcases mem_image.1 hk with ⟨b, hb, rfl⟩
      have hbn : b < n := mem_range.1 hb
      exact mem_range.2 (by dsimp [φ]; omega)
    rw [← sum_subset hsub]
    · rw [sum_image hinj]
      refine sum_congr rfl fun b hb ↦ ?_
      have hbn : b < n := mem_range.1 hb
      dsimp only [φ]
      rw [ite_eq_left ⟨Nat.le_add_right a b, by omega⟩, Nat.add_sub_cancel_left]
    · intro k _ hknot
      have hnot : ¬(a ≤ k ∧ k - a < n) := by
        rintro ⟨h1, h2⟩
        exact hknot (mem_image.2 ⟨k - a, mem_range.2 h2, by dsimp [φ]; omega⟩)
      rw [ite_eq_right hnot, Int.cast_zero, zero_mul]
  rw [hinner]
  refine sum_congr rfl fun b _ ↦ ?_
  rw [Int.cast_mul, pow_add]; ring

/-- Complex-integer (`(re, im)`) polynomial Cauchy product of lengths `m` and `n`. -/
def polyConvC (m n : ℕ) (A B : ℕ → ℤ × ℤ) (k : ℕ) : ℤ × ℤ :=
  (∑ a ∈ range m,
      if a ≤ k ∧ k - a < n then (A a).1 * (B (k - a)).1 - (A a).2 * (B (k - a)).2 else 0,
   ∑ a ∈ range m,
      if a ≤ k ∧ k - a < n then (A a).1 * (B (k - a)).2 + (A a).2 * (B (k - a)).1 else 0)

lemma polyConvC_eval (m n : ℕ) (hm : 0 < m) (hn : 0 < n) (A B : ℕ → ℤ × ℤ) (w : ℂ) :
    (∑ k ∈ range (m + n - 1),
        cellIntC (fun k ↦ (polyConvC m n A B k).1)
          (fun k ↦ (polyConvC m n A B k).2) k * w ^ k) =
      (∑ a ∈ range m, cellIntC (fun a ↦ (A a).1) (fun a ↦ (A a).2) a * w ^ a) *
        (∑ b ∈ range n, cellIntC (fun b ↦ (B b).1) (fun b ↦ (B b).2) b * w ^ b) := by
  have hterm : ∀ k,
      cellIntC (fun k ↦ (polyConvC m n A B k).1) (fun k ↦ (polyConvC m n A B k).2) k =
        ∑ a ∈ range m,
          if a ≤ k ∧ k - a < n then
            cellIntC (fun x ↦ (A x).1) (fun x ↦ (A x).2) a *
              cellIntC (fun y ↦ (B y).1) (fun y ↦ (B y).2) (k - a)
          else 0 := fun k ↦ by
    unfold cellIntC polyConvC
    dsimp only
    push_cast
    rw [sum_mul, ← sum_add_distrib]
    refine sum_congr rfl fun a _ ↦ ?_
    split_ifs
    · push_cast
      linear_combination -(((A a).2 : ℂ) * ((B (k - a)).2 : ℂ)) * Complex.I_mul_I
    · simp
  have hlhs : (∑ k ∈ range (m + n - 1),
        cellIntC (fun k ↦ (polyConvC m n A B k).1)
          (fun k ↦ (polyConvC m n A B k).2) k * w ^ k) =
      ∑ a ∈ range m, ∑ k ∈ range (m + n - 1),
        (if a ≤ k ∧ k - a < n then
          cellIntC (fun x ↦ (A x).1) (fun x ↦ (A x).2) a *
            cellIntC (fun y ↦ (B y).1) (fun y ↦ (B y).2) (k - a)
        else 0) * w ^ k := by
    simp_rw [hterm, sum_mul]
    rw [sum_comm]
  rw [hlhs, sum_mul]
  refine sum_congr rfl fun a ha ↦ ?_
  have ham : a < m := mem_range.1 ha
  rw [mul_sum]
  let φ : ℕ → ℕ := fun b ↦ a + b
  have hinj : Set.InjOn φ (range n : Set ℕ) := fun b₁ _ b₂ _ h ↦ by dsimp [φ] at h; omega
  have hsub : (range n).image φ ⊆ range (m + n - 1) := by
    intro k hk
    rcases mem_image.1 hk with ⟨b, hb, rfl⟩
    have hbn : b < n := mem_range.1 hb
    exact mem_range.2 (by dsimp [φ]; omega)
  rw [← sum_subset hsub]
  · rw [sum_image hinj]
    refine sum_congr rfl fun b hb ↦ ?_
    have hbn : b < n := mem_range.1 hb
    dsimp only [φ]
    rw [ite_eq_left ⟨Nat.le_add_right a b, by omega⟩, Nat.add_sub_cancel_left, pow_add]
    ring
  · intro k _ hknot
    have hnot : ¬(a ≤ k ∧ k - a < n) := by
      rintro ⟨h1, h2⟩
      exact hknot (mem_image.2 ⟨k - a, mem_range.2 h2, by dsimp [φ]; omega⟩)
    rw [ite_eq_right hnot, zero_mul]

/-- 9-slot antisymmetric sine-mode seed
`[-s₄, -s₃, -s₂, -s₁, 0, s₁, s₂, s₃, s₄]`. -/
def quarticBase9 (s1 s2 s3 s4 : ℤ) : ℕ → ℤ
  | 0 => -s4
  | 1 => -s3
  | 2 => -s2
  | 3 => -s1
  | 4 => 0
  | 5 => s1
  | 6 => s2
  | 7 => s3
  | 8 => s4
  | _ => 0

/-- Exact 33-mode (`m = k - 15 ∈ [-15, 17]`) integer Fourier coefficient at scale `2 ^ 88`
matching `bridge.coefficients` (`cr[2..34]`). -/
def quarticMode33 (s1 s2 s3 s4 : ℤ) (k : ℕ) : ℤ :=
  let u1 := quarticBase9 s1 s2 s3 s4
  let u2 := polyConvR 9 9 u1 u1
  let u3 := polyConvR 17 9 u2 u1
  let u4 := polyConvR 25 9 u3 u1
  (if k = 16 then (2 ^ 88 : ℤ) else 0) +
    (if 12 ≤ k ∧ k < 21 then 10 * (2 ^ 66 : ℤ) * u1 (k - 12) else 0) +
    (if 8 ≤ k ∧ k < 25 then 50 * (2 ^ 44 : ℤ) * u2 (k - 8) else 0) +
    (if 4 ≤ k ∧ k < 29 then 150 * (2 ^ 22 : ℤ) * u3 (k - 4) else 0) +
    (if k < 33 then 250 * u4 k else 0)

/-- Sixth-order unit-disk inequality `‖1 + 2 i θ - 2 θ² - (6/5) i θ³ + (2/5) θ⁴‖ ≤ 1`
for real `θ ∈ [-1, 1]` (`bridge §2`). -/
theorem norm_quartic_four_sine_le_one {θ : ℝ} (hθ : |θ| ≤ 1) :
    ‖(1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
      (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4‖ ≤ 1 := by
  set z : ℂ := (1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
    (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4
  have hsq1 : θ ^ 2 ≤ 1 := by
    rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg θ) hθ
  have hre : z.re = 1 - 2 * θ ^ 2 + (2 / 5 : ℝ) * θ ^ 4 := by
    dsimp only [z]
    have h2 : ((θ : ℂ) ^ 2).re = θ ^ 2 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have h3 : ((θ : ℂ) ^ 3).re = θ ^ 3 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have h4 : ((θ : ℂ) ^ 4).re = θ ^ 4 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have i2 : ((θ : ℂ) ^ 2).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    have i3 : ((θ : ℂ) ^ 3).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    have i4 : ((θ : ℂ) ^ 4).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    simp [Complex.mul_re, Complex.mul_im, h2, h3, h4, i2, i3, i4]
  have him : z.im = 2 * θ - (6 / 5 : ℝ) * θ ^ 3 := by
    dsimp only [z]
    have h2 : ((θ : ℂ) ^ 2).re = θ ^ 2 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have h3 : ((θ : ℂ) ^ 3).re = θ ^ 3 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have h4 : ((θ : ℂ) ^ 4).re = θ ^ 4 := by rw [← Complex.ofReal_pow, Complex.ofReal_re]
    have i2 : ((θ : ℂ) ^ 2).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    have i3 : ((θ : ℂ) ^ 3).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    have i4 : ((θ : ℂ) ^ 4).im = 0 := by rw [← Complex.ofReal_pow, Complex.ofReal_im]
    simp [Complex.mul_re, Complex.mul_im, h2, h3, h4, i2, i3, i4]
  have hns : ‖z‖ ^ 2 ≤ 1 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, hre, him]
    have hid : (1 - 2 * θ ^ 2 + 2 / 5 * θ ^ 4) * (1 - 2 * θ ^ 2 + 2 / 5 * θ ^ 4) +
        (2 * θ - 6 / 5 * θ ^ 3) * (2 * θ - 6 / 5 * θ ^ 3) =
        1 - (4 / 25 : ℝ) * (θ ^ 2) ^ 3 * (1 - θ ^ 2) := by ring
    rw [hid]
    have hnn : 0 ≤ (4 / 25 : ℝ) * (θ ^ 2) ^ 3 * (1 - θ ^ 2) :=
      mul_nonneg (mul_nonneg (by norm_num) (pow_nonneg (sq_nonneg θ) 3)) (sub_nonneg.2 hsq1)
    linarith
  exact (sq_le_one_iff₀ (norm_nonneg z)).1 hns

private lemma conj_pow_eq_re_sub_im (w : ℂ) (d : ℕ) :
    (conj w) ^ d = (((w ^ d).re : ℝ) : ℂ) - (((w ^ d).im : ℝ) : ℂ) * Complex.I := by
  rw [← map_pow]
  apply Complex.ext <;> simp [-map_pow]

private lemma sub_inv_pow_eq_two_I_im (w : ℂ) (d : ℕ) :
    w ^ d - (conj w) ^ d = 2 * Complex.I * (((w ^ d).im : ℝ) : ℂ) := by
  have hz1 : w ^ d = (((w ^ d).re : ℝ) : ℂ) + (((w ^ d).im : ℝ) : ℂ) * Complex.I :=
    (Complex.re_add_im (w ^ d)).symm
  linear_combination hz1 - conj_pow_eq_re_sub_im w d

/-- Unit-disk soundness for the 33-mode quartic 4-sine cell map (`scaledWideCellFn 64 ... 33 15`):
whenever each cell's 33 real Fourier modes come from `(s₁, s₂, s₃, s₄)` with
`10 * (|s₁| + |s₂| + |s₃| + |s₄|) ≤ 2 ^ 22` and zero imaginary part, `‖F u‖ ≤ 1`
everywhere. -/
theorem norm_scaledWideCellFn_quartic_le_one {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (cre33 cim33 : Array Int)
    (hcells : ∀ cell < (u1.size - 1) * (u2.size - 1),
      ∃ s1 s2 s3 s4 : ℤ,
        10 * (|s1| + |s2| + |s3| + |s4|) ≤ (2 ^ 22 : ℤ) ∧
        ∀ k < 33,
          getWideCoeff ((u1.size - 1) * (u2.size - 1)) cre33 k cell =
            quarticMode33 s1 s2 s3 s4 k ∧
          getWideCoeff ((u1.size - 1) * (u2.size - 1)) cim33 k cell = 0)
    (u : ℂ × ℂ) :
    ‖scaledWideCellFn 64 u1 u2 lut1 lut2 33 15 cre33 cim33 u‖ ≤ 1 := by
  unfold scaledWideCellFn wideCellFn
  split_ifs with h
  · simp
  · push Not at h
    obtain ⟨hz1, hz2, hlt1, hlt2⟩ := h
    set n1B := u1.size - 1
    set n2B := u2.size - 1
    set nCells := n1B * n2B
    set cell := wideCellIdx n2B lut1 lut2 u.1 u.2
    have hb1 := (dyadBin256_spec hu1 hlut1 hlt1).1
    have hb2 := (dyadBin256_spec hu2 hlut2 hlt2).1
    have hcell_lt : cell < nCells := by
      dsimp only [cell, wideCellIdx, nCells, n1B, n2B]; nlinarith
    obtain ⟨s1, s2, s3, s4, hs_sum, hcoeff⟩ := hcells cell hcell_lt
    set w := ph u.1 * conj (ph u.2)
    have hph1 : ‖ph u.1‖ = 1 := by
      rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
        div_self (norm_ne_zero_iff.2 hz1)]
    have hph2 : ‖ph u.2‖ = 1 := by
      rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
        div_self (norm_ne_zero_iff.2 hz2)]
    have hw1 : ‖w‖ = 1 := by
      dsimp only [w]; rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw1]; simp
    -- Evaluate `U1(w) = ∑_{j < 9} quarticBase9 j * w^j = w^4 * (2 i ∑_{d=1}^4 s_d Im(w^d))`
    let θ : ℝ := (10 : ℝ) / ((2 : ℝ) ^ 22) *
      ((s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
        (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)
    have hθ_abs : |θ| ≤ 1 := by
      have him_le : ∀ d : ℕ, |(w ^ d).im| ≤ 1 := fun d ↦
        (Complex.abs_im_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw1, one_pow])
      have hsum_im : |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
          (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im| ≤
          |(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)| := by
        calc |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
                (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im|
            ≤ |(s1 : ℝ) * (w ^ 1).im| + |(s2 : ℝ) * (w ^ 2).im| +
                |(s3 : ℝ) * (w ^ 3).im| + |(s4 : ℝ) * (w ^ 4).im| := by
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              exact abs_add_le _ _
          _ ≤ |(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)| := by
              simp only [abs_mul]
              have m1 := mul_le_of_le_one_right (abs_nonneg (s1 : ℝ)) (him_le 1)
              have m2 := mul_le_of_le_one_right (abs_nonneg (s2 : ℝ)) (him_le 2)
              have m3 := mul_le_of_le_one_right (abs_nonneg (s3 : ℝ)) (him_le 3)
              have m4 := mul_le_of_le_one_right (abs_nonneg (s4 : ℝ)) (him_le 4)
              linarith
      have hsR : (10 : ℝ) * (|(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)|) ≤
          (2 : ℝ) ^ 22 := by
        have hcast :
            ((10 * (|s1| + |s2| + |s3| + |s4|) : ℤ) : ℝ) ≤ (((2 : ℤ) ^ 22 : ℤ) : ℝ) :=
          Int.cast_le.2 hs_sum
        simpa only [Int.cast_mul, Int.cast_add, Int.cast_abs, Int.cast_ofNat, Int.cast_pow]
          using hcast
      dsimp only [θ]
      rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 10 / (2 : ℝ) ^ 22)]
      calc (10 / (2 : ℝ) ^ 22) *
              |(s1 : ℝ) * (w ^ 1).im + (s2 : ℝ) * (w ^ 2).im +
                (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im|
          ≤ (10 / (2 : ℝ) ^ 22) * (|(s1 : ℝ)| + |(s2 : ℝ)| + |(s3 : ℝ)| + |(s4 : ℝ)|) :=
            mul_le_mul_of_nonneg_left hsum_im (by positivity)
        _ ≤ 1 := by linarith
    set u1_fn := quarticBase9 s1 s2 s3 s4
    set u2_fn := polyConvR 9 9 u1_fn u1_fn
    set u3_fn := polyConvR 17 9 u2_fn u1_fn
    set u4_fn := polyConvR 25 9 u3_fn u1_fn
    have hU1_eval : ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j =
        w ^ 4 * (Complex.I * (((2 : ℝ) ^ 22 / 5 : ℝ) : ℂ) * (θ : ℂ)) := by
      have h9 : ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j =
          (-(s4 : ℂ)) * w ^ 0 + (-(s3 : ℂ)) * w ^ 1 + (-(s2 : ℂ)) * w ^ 2 +
            (-(s1 : ℂ)) * w ^ 3 + 0 * w ^ 4 + (s1 : ℂ) * w ^ 5 + (s2 : ℂ) * w ^ 6 +
            (s3 : ℂ) * w ^ 7 + (s4 : ℂ) * w ^ 8 := by
        iterate 9 rw [sum_range_succ]
        simp [u1_fn, quarticBase9]
      rw [h9]
      have hw_inv : ∀ a b : ℕ, a + b = 4 → w ^ a = w ^ 4 * (conj w) ^ b := fun a b hab ↦ by
        calc w ^ a = w ^ a * (w * conj w) ^ b := by rw [hwc, one_pow, mul_one]
          _ = w ^ (a + b) * (conj w) ^ b := by rw [mul_pow w (conj w) b, ← mul_assoc, ← pow_add]
          _ = w ^ 4 * (conj w) ^ b := by rw [hab]
      rw [hw_inv 0 4 rfl, hw_inv 1 3 rfl, hw_inv 2 2 rfl, hw_inv 3 1 rfl]
      have hfactor : (-(s4 : ℂ)) * (w ^ 4 * conj w ^ 4) + (-(s3 : ℂ)) * (w ^ 4 * conj w ^ 3) +
            (-(s2 : ℂ)) * (w ^ 4 * conj w ^ 2) + (-(s1 : ℂ)) * (w ^ 4 * conj w ^ 1) +
            0 * w ^ 4 + (s1 : ℂ) * w ^ 5 + (s2 : ℂ) * w ^ 6 +
            (s3 : ℂ) * w ^ 7 + (s4 : ℂ) * w ^ 8 =
          w ^ 4 * ((s1 : ℂ) * (w ^ 1 - conj w ^ 1) + (s2 : ℂ) * (w ^ 2 - conj w ^ 2) +
            (s3 : ℂ) * (w ^ 3 - conj w ^ 3) + (s4 : ℂ) * (w ^ 4 - conj w ^ 4)) := by ring
      rw [hfactor, sub_inv_pow_eq_two_I_im w 1, sub_inv_pow_eq_two_I_im w 2,
        sub_inv_pow_eq_two_I_im w 3, sub_inv_pow_eq_two_I_im w 4]
      dsimp only [θ]
      push_cast; ring
    have hU2_eval : ∑ j ∈ range 17, ((u2_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 2 := by
      simpa only [sq] using polyConvR_eval 9 9 (by norm_num) (by norm_num) u1_fn u1_fn w
    have hU3_eval : ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 3 := by
      have h := polyConvR_eval 17 9 (by norm_num) (by norm_num) u2_fn u1_fn w
      change ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j = _ at h
      rw [h, hU2_eval]; ring
    have hU4_eval : ∑ j ∈ range 33, ((u4_fn j : ℤ) : ℂ) * w ^ j =
        (∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j) ^ 4 := by
      have h := polyConvR_eval 25 9 (by norm_num) (by norm_num) u3_fn u1_fn w
      change ∑ j ∈ range 33, ((u4_fn j : ℤ) : ℂ) * w ^ j = _ at h
      rw [h, hU3_eval]; ring
    -- Shift sums inside `range 33`
    have hshift_sum : ∀ (sh len : ℕ) (f : ℕ → ℤ), sh + len ≤ 33 →
        (∑ k ∈ range 33,
          ((if sh ≤ k ∧ k < sh + len then f (k - sh) else 0 : ℤ) : ℂ) * w ^ k) =
        w ^ sh * ∑ j ∈ range len, ((f j : ℤ) : ℂ) * w ^ j := by
      intro sh len f hle
      rw [mul_sum]
      let φ : ℕ → ℕ := fun j ↦ sh + j
      have hinj : Set.InjOn φ (range len : Set ℕ) := fun a _ b _ h ↦ by dsimp [φ] at h; omega
      have hsub : (range len).image φ ⊆ range 33 := by
        intro k hk
        rcases mem_image.1 hk with ⟨j, hj, rfl⟩
        have := mem_range.1 hj
        exact mem_range.2 (by dsimp [φ]; omega)
      rw [← sum_subset hsub]
      · rw [sum_image hinj]
        refine sum_congr rfl fun j hj ↦ ?_
        have hjl : j < len := mem_range.1 hj
        dsimp only [φ]
        rw [ite_eq_left ⟨Nat.le_add_right sh j, by omega⟩, Nat.add_sub_cancel_left, pow_add]
        ring
      · intro k _ hknot
        have hnot : ¬(sh ≤ k ∧ k < sh + len) := by
          rintro ⟨h1, h2⟩
          exact hknot (mem_image.2 ⟨k - sh, mem_range.2 (by omega), by dsimp [φ]; omega⟩)
        rw [ite_eq_right hnot, Int.cast_zero, zero_mul]
    have hpoly_sum : ∑ k ∈ range 33, wideCoeffC nCells cre33 cim33 k cell * w ^ k =
        (((2 : ℝ) ^ 64 : ℝ) : ℂ) * w ^ 16 *
          ((1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
            (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) := by
      have hterm : ∀ k ∈ range 33,
          wideCoeffC nCells cre33 cim33 k cell * w ^ k =
            (((quarticMode33 s1 s2 s3 s4 k : ℤ) : ℂ) * w ^ k) /
              (((2 : ℝ) ^ 24 : ℝ) : ℂ) := by
        intro k hk
        obtain ⟨hcr, hci⟩ := hcoeff k (mem_range.1 hk)
        unfold wideCoeffC
        rw [hcr, hci]
        simp [div_mul_eq_mul_div]
      rw [sum_congr rfl hterm, ← sum_div]
      have hnum : ∑ k ∈ range 33, ((quarticMode33 s1 s2 s3 s4 k : ℤ) : ℂ) * w ^ k =
          (((2 : ℝ) ^ 88 : ℝ) : ℂ) * w ^ 16 *
            ((1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
              (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) := by
        unfold quarticMode33
        dsimp only
        simp_rw [Int.cast_add, add_mul]
        rw [sum_add_distrib, sum_add_distrib, sum_add_distrib, sum_add_distrib]
        have s0 : ∑ k ∈ range 33,
            ((if k = 16 then (2 ^ 88 : ℤ) else 0 : ℤ) : ℂ) * w ^ k =
            (((2 : ℝ) ^ 88 : ℝ) : ℂ) * w ^ 16 := by
          rw [sum_eq_single 16]
          · simp; norm_num
          · intro k _ hne; rw [ite_eq_right hne, Int.cast_zero, zero_mul]
          · intro hnot; exfalso; exact hnot (mem_range.2 (by norm_num))
        have s_u1 := hshift_sum 12 9 (fun j ↦ 10 * (2 ^ 66 : ℤ) * u1_fn j) (by norm_num)
        have s_u2 := hshift_sum 8 17 (fun j ↦ 50 * (2 ^ 44 : ℤ) * u2_fn j) (by norm_num)
        have s_u3 := hshift_sum 4 25 (fun j ↦ 150 * (2 ^ 22 : ℤ) * u3_fn j) (by norm_num)
        have s_u4 : ∑ k ∈ range 33,
            ((if k < 33 then 250 * u4_fn k else 0 : ℤ) : ℂ) * w ^ k =
            (250 : ℂ) * ∑ k ∈ range 33, ((u4_fn k : ℤ) : ℂ) * w ^ k := by
          rw [mul_sum]
          refine sum_congr rfl fun k hk ↦ ?_
          rw [ite_eq_left (mem_range.1 hk), Int.cast_mul]; ring
        have f1 : ∑ j ∈ range 9, ((10 * (2 ^ 66 : ℤ) * u1_fn j : ℤ) : ℂ) * w ^ j =
            ((10 * (2 : ℝ) ^ 66 : ℝ) : ℂ) *
              ∑ j ∈ range 9, ((u1_fn j : ℤ) : ℂ) * w ^ j := by
          rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
        have f2 : ∑ j ∈ range 17, ((50 * (2 ^ 44 : ℤ) * u2_fn j : ℤ) : ℂ) * w ^ j =
            ((50 * (2 : ℝ) ^ 44 : ℝ) : ℂ) *
              ∑ j ∈ range 17, ((u2_fn j : ℤ) : ℂ) * w ^ j := by
          rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
        have f3 : ∑ j ∈ range 25, ((150 * (2 ^ 22 : ℤ) * u3_fn j : ℤ) : ℂ) * w ^ j =
            ((150 * (2 : ℝ) ^ 22 : ℝ) : ℂ) *
              ∑ j ∈ range 25, ((u3_fn j : ℤ) : ℂ) * w ^ j := by
          rw [mul_sum]; refine sum_congr rfl fun j _ ↦ ?_; push_cast; ring
        rw [s0, s_u1, s_u2, s_u3, s_u4, f1, f2, f3, hU4_eval, hU3_eval, hU2_eval, hU1_eval]
        have hI2 : Complex.I * Complex.I = -1 := Complex.I_mul_I
        push_cast
        linear_combination
          ((2 : ℂ) ^ 88 * w ^ 16 *
            (2 * (θ : ℂ) ^ 2 + (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 +
              (2 / 5 : ℂ) * (θ : ℂ) ^ 4 * (Complex.I * Complex.I - 1))) * hI2
      rw [hnum]
      have h24_ne : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
      have h88 : (((2 : ℝ) ^ 88 : ℝ) : ℂ) =
          (((2 : ℝ) ^ 64 : ℝ) : ℂ) * (((2 : ℝ) ^ 24 : ℝ) : ℂ) := by push_cast; norm_num
      rw [h88]
      field_simp [h24_ne]
    dsimp only [n1B, n2B, nCells, w, cell] at hpoly_sum ⊢
    rw [hpoly_sum]
    have h64_ne : (((2 : ℝ) ^ 64 : ℝ) : ℂ) ≠ 0 := by norm_num
    have hdiv : ph u.2 * conj w ^ 15 *
        ((((2 : ℝ) ^ 64 : ℝ) : ℂ) * w ^ 16 *
          ((1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
            (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4)) /
        (((2 : ℝ) ^ 64 : ℝ) : ℂ) =
        ph u.2 * conj w ^ 15 * w ^ 16 *
          ((1 : ℂ) + 2 * Complex.I * (θ : ℂ) - 2 * (θ : ℂ) ^ 2 -
            (6 / 5 : ℂ) * Complex.I * (θ : ℂ) ^ 3 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) := by
      field_simp [h64_ne]
    rw [hdiv, norm_mul, norm_mul, norm_mul, hph2, norm_pow, Complex.norm_conj, hw1,
      norm_pow, hw1, one_pow, one_pow, one_mul, one_mul, one_mul]
    exact norm_quartic_four_sine_le_one hθ_abs

/-- 7-slot purely imaginary phase-perturbation Laurent polynomial `U₀` matching `certify.py`
(`phase_cells`, lines 66–70). -/
def reflPhaseU0 (c0 c1 c2 c3 c4 c5 c6 : ℤ) : ℕ → ℤ × ℤ
  | 0 => (c6, c5)
  | 1 => (c4, c3)
  | 2 => (c2, c1)
  | 3 => (0, c0)
  | 4 => (-c2, c1)
  | 5 => (-c4, c3)
  | 6 => (-c6, c5)
  | _ => (0, 0)

/-- 7-slot linear factor `U = B_ph * w^3 + U₀` matching `certify.py` line 72. -/
def reflPhaseU (B_ph c0 c1 c2 c3 c4 c5 c6 : ℤ) (k : ℕ) : ℤ × ℤ :=
  let p := reflPhaseU0 c0 c1 c2 c3 c4 c5 c6 k
  (p.1 + if k = 3 then B_ph else 0, p.2)

/-- 13-slot quadratic factor `V = 2 * B_ph² * w^6 + U₀ * U₀` matching `certify.py`
lines 71 & 73. -/
def reflPhaseV (B_ph c0 c1 c2 c3 c4 c5 c6 : ℤ) (k : ℕ) : ℤ × ℤ :=
  let u0 := reflPhaseU0 c0 c1 c2 c3 c4 c5 c6
  let p := polyConvC 7 7 u0 u0 k
  (p.1 + if k = 6 then 2 * B_ph * B_ph else 0, p.2)

/-- 82-mode phase-corrected complex integer coefficients `((U * V) * Z)` matching `certify.py`
line 75 (`nModes = 82`, `mCenter = 40`, denominator `2 * B_ph³ * 2^{32} = 2^{78}` at
`B_ph = 2^{15}`). -/
def reflPhaseMode82 (B_ph c0 c1 c2 c3 c4 c5 c6 : ℤ)
    (z64 : ℕ → ℤ × ℤ) (k : ℕ) : ℤ × ℤ :=
  let uv19 := polyConvC 7 13
    (reflPhaseU B_ph c0 c1 c2 c3 c4 c5 c6)
    (reflPhaseV B_ph c0 c1 c2 c3 c4 c5 c6)
  polyConvC 19 64 uv19 z64 k

/-- Fourth-order phase-update unit-disk inequality `‖(1 + i ψ)(1 - ψ² / 2)‖ ≤ 1` for
`|ψ| ≤ 1`. -/
theorem norm_refl_phase_factor_le_one {ψ : ℝ} (hψ : |ψ| ≤ 1) :
    ‖((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)‖ ≤ 1 := by
  have hψ2 : ψ ^ 2 ≤ 1 := by rw [← sq_abs]; exact pow_le_one₀ (abs_nonneg ψ) hψ
  have hsq :
      ‖((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)‖ ^ 2 ≤ 1 := by
    rw [norm_mul, mul_pow, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
    have n1 : Complex.normSq ((1 : ℂ) + Complex.I * (ψ : ℂ)) = 1 + ψ ^ 2 := by
      simp [Complex.normSq_apply, sq]
    have n2 : Complex.normSq ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2) = (1 - ψ ^ 2 / 2) ^ 2 := by
      have : (1 : ℂ) - (ψ : ℂ) ^ 2 / 2 = ((1 - ψ ^ 2 / 2 : ℝ) : ℂ) := by push_cast; ring
      rw [this, Complex.normSq_ofReal]; ring
    rw [n1, n2]
    have hid : (1 + ψ ^ 2) * (1 - ψ ^ 2 / 2) ^ 2 =
        1 - (1 / 4 : ℝ) * (ψ ^ 2) ^ 2 * (3 - ψ ^ 2) := by ring
    rw [hid]
    have hnn : 0 ≤ (1 / 4 : ℝ) * (ψ ^ 2) ^ 2 * (3 - ψ ^ 2) :=
      mul_nonneg (mul_nonneg (by norm_num) (sq_nonneg _)) (by linarith)
    linarith
  exact (sq_le_one_iff₀ (norm_nonneg _)).1 hsq

/-- Unit-disk soundness for the 82-mode phase-corrected reflected cell map
(`scaledWideCellFn 54 ... 82 40`, denominator `2 ^ 78`): combines the 64-mode SOS check
`sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell ≤ 2 ^ 64` with the 7-parameter linear bound
`|c₀| + 2 * (|c₁| + |c₂| + |c₃| + |c₄| + |c₅| + |c₆|) ≤ 2 ^ 15`. -/
theorem norm_scaledWideCellFn_reflPhase_le_one {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (cre64 cim64 qre64 qim64 cre82 cim82 : Array Int)
    (hcells : ∀ cell < (u1.size - 1) * (u2.size - 1),
      sosCellTotWide 64 ((u1.size - 1) * (u2.size - 1)) cre64 cim64 qre64 qim64 cell ≤
        (2 ^ 64 : ℤ) ∧
      ∃ c0 c1 c2 c3 c4 c5 c6 : ℤ,
        |c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) ≤ (2 ^ 15 : ℤ) ∧
        ∀ k < 82,
          (getWideCoeff ((u1.size - 1) * (u2.size - 1)) cre82 k cell,
           getWideCoeff ((u1.size - 1) * (u2.size - 1)) cim82 k cell) =
            reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
              (fun j ↦ (getWideCoeff ((u1.size - 1) * (u2.size - 1)) cre64 j cell,
                        getWideCoeff ((u1.size - 1) * (u2.size - 1)) cim64 j cell)) k)
    (u : ℂ × ℂ) :
    ‖scaledWideCellFn 54 u1 u2 lut1 lut2 82 40 cre82 cim82 u‖ ≤ 1 := by
  unfold scaledWideCellFn wideCellFn
  split_ifs with h
  · simp
  · push Not at h
    obtain ⟨hz1, hz2, hlt1, hlt2⟩ := h
    set n1B := u1.size - 1
    set n2B := u2.size - 1
    set nCells := n1B * n2B
    set cell := wideCellIdx n2B lut1 lut2 u.1 u.2
    have hb1 := (dyadBin256_spec hu1 hlut1 hlt1).1
    have hb2 := (dyadBin256_spec hu2 hlut2 hlt2).1
    have hcell_lt : cell < nCells := by
      dsimp only [cell, wideCellIdx, nCells, n1B, n2B]; nlinarith
    obtain ⟨hsos64, c0, c1, c2, c3, c4, c5, c6, hc_sum, hcoeff82⟩ := hcells cell hcell_lt
    set w := ph u.1 * conj (ph u.2)
    have hph1 : ‖ph u.1‖ = 1 := by
      rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
        div_self (norm_ne_zero_iff.2 hz1)]
    have hph2 : ‖ph u.2‖ = 1 := by
      rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
        div_self (norm_ne_zero_iff.2 hz2)]
    have hw1 : ‖w‖ = 1 := by
      dsimp only [w]; rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw1]; simp
    -- 1. Base 64-mode polynomial bound `‖Z64(w)‖ ≤ 2 ^ 32`
    let z64 : ℕ → ℤ × ℤ := fun j ↦
      (getWideCoeff nCells cre64 j cell, getWideCoeff nCells cim64 j cell)
    have hZ64_norm :
        ‖∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j‖ ≤
          (2 : ℝ) ^ 32 := by
      have hsos := norm_sq_poly_pair_le_sos_wide 64
        (fun j ↦ getWideCoeff nCells cre64 j cell)
        (fun j ↦ getWideCoeff nCells cim64 j cell)
        (fun j ↦ getWideCoeff nCells qre64 j cell)
        (fun j ↦ getWideCoeff nCells qim64 j cell) hw1
      have hcap : ((sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell : ℤ) : ℝ) ≤
          ((2 : ℝ) ^ 32) ^ 2 := by
        have : ((sosCellTotWide 64 nCells cre64 cim64 qre64 qim64 cell : ℤ) : ℝ) ≤
            ((2 ^ 64 : ℤ) : ℝ) := Int.cast_le.2 hsos64
        refine this.trans_eq ?_
        push_cast; norm_num
      exact le_of_sq_le_sq (hsos.trans hcap) (by positivity)
    -- 2. Phase perturbation `ψ ∈ [-1, 1]` and `U₀(w) = w^3 * (i * 2^15 * ψ)`
    let ψ : ℝ := ((c0 : ℝ) + 2 * ((c1 : ℝ) * (w ^ 1).re - (c2 : ℝ) * (w ^ 1).im +
      (c3 : ℝ) * (w ^ 2).re - (c4 : ℝ) * (w ^ 2).im +
      (c5 : ℝ) * (w ^ 3).re - (c6 : ℝ) * (w ^ 3).im)) / ((2 : ℝ) ^ 15)
    have hψ_abs : |ψ| ≤ 1 := by
      have hre_le : ∀ d : ℕ, |(w ^ d).re| ≤ 1 := fun d ↦
        (Complex.abs_re_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw1, one_pow])
      have him_le : ∀ d : ℕ, |(w ^ d).im| ≤ 1 := fun d ↦
        (Complex.abs_im_le_norm (w ^ d)).trans_eq (by rw [norm_pow, hw1, one_pow])
      have hterm_le : ∀ (c : ℝ) (x : ℝ), |x| ≤ 1 → |c * x| ≤ |c| := fun c x hx ↦ by
        rw [abs_mul]; exact mul_le_of_le_one_right (abs_nonneg c) hx
      have h6_le : |(c1 : ℝ) * (w ^ 1).re - (c2 : ℝ) * (w ^ 1).im +
          (c3 : ℝ) * (w ^ 2).re - (c4 : ℝ) * (w ^ 2).im +
          (c5 : ℝ) * (w ^ 3).re - (c6 : ℝ) * (w ^ 3).im| ≤
          |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
            |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)| := by
        set a1 := (c1 : ℝ) * (w ^ 1).re
        set a2 := -((c2 : ℝ) * (w ^ 1).im)
        set a3 := (c3 : ℝ) * (w ^ 2).re
        set a4 := -((c4 : ℝ) * (w ^ 2).im)
        set a5 := (c5 : ℝ) * (w ^ 3).re
        set a6 := -((c6 : ℝ) * (w ^ 3).im)
        have hrew : a1 - (c2 : ℝ) * (w ^ 1).im + a3 - (c4 : ℝ) * (w ^ 2).im +
            a5 - (c6 : ℝ) * (w ^ 3).im = a1 + a2 + a3 + a4 + a5 + a6 := by
          dsimp only [a2, a4, a6]; ring
        rw [hrew]
        calc |a1 + a2 + a3 + a4 + a5 + a6|
            ≤ |a1| + |a2| + |a3| + |a4| + |a5| + |a6| := by
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              refine (abs_add_le _ _).trans (add_le_add ?_ le_rfl)
              exact abs_add_le _ _
          _ ≤ |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
                |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)| := by
              dsimp only [a1, a2, a3, a4, a5, a6]
              simp only [abs_neg]
              linarith [hterm_le c1 _ (hre_le 1), hterm_le c2 _ (him_le 1),
                hterm_le c3 _ (hre_le 2), hterm_le c4 _ (him_le 2),
                hterm_le c5 _ (hre_le 3), hterm_le c6 _ (him_le 3)]
      have hcR : |(c0 : ℝ)| + 2 * (|(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)| +
          |(c4 : ℝ)| + |(c5 : ℝ)| + |(c6 : ℝ)|) ≤ (2 : ℝ) ^ 15 := by
        have hcast : ((|c0| + 2 * (|c1| + |c2| + |c3| + |c4| + |c5| + |c6|) : ℤ) : ℝ) ≤
            (((2 : ℤ) ^ 15 : ℤ) : ℝ) := Int.cast_le.2 hc_sum
        simpa only [Int.cast_add, Int.cast_mul, Int.cast_abs, Int.cast_ofNat, Int.cast_pow]
          using hcast
      dsimp only [ψ]
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < (2 : ℝ) ^ 15),
        div_le_one (by positivity)]
      refine (abs_add_le _ _).trans ?_
      rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2)]
      linarith
    set u0_fn := reflPhaseU0 c0 c1 c2 c3 c4 c5 c6
    have hU0_eval :
        ∑ k ∈ range 7, cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k =
          w ^ 3 * (Complex.I * (((2 : ℝ) ^ 15 : ℝ) : ℂ) * (ψ : ℂ)) := by
      have h7 : ∑ k ∈ range 7,
            cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k =
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 0 * w ^ 0 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 1 * w ^ 1 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 2 * w ^ 2 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 3 * w ^ 3 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 4 * w ^ 4 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 5 * w ^ 5 +
          cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) 6 * w ^ 6 := by
        iterate 7 rw [sum_range_succ]
        ring
      rw [h7]
      have hw_inv : ∀ a b : ℕ, a + b = 3 → w ^ a = w ^ 3 * (conj w) ^ b := fun a b hab ↦ by
        calc w ^ a = w ^ a * (w * conj w) ^ b := by rw [hwc, one_pow, mul_one]
          _ = w ^ (a + b) * (conj w) ^ b := by rw [mul_pow w (conj w) b, ← mul_assoc, ← pow_add]
          _ = w ^ 3 * (conj w) ^ b := by rw [hab]
      rw [hw_inv 0 3 rfl, hw_inv 1 2 rfl, hw_inv 2 1 rfl]
      have hpair : ∀ (cx cy : ℤ) (d : ℕ),
          (((-cy : ℤ) : ℂ) + (cx : ℂ) * Complex.I) * w ^ d +
            ((cy : ℂ) + (cx : ℂ) * Complex.I) * (conj w) ^ d =
          2 * Complex.I * ((cx : ℂ) * (((w ^ d).re : ℝ) : ℂ) -
            (cy : ℂ) * (((w ^ d).im : ℝ) : ℂ)) := fun cx cy d ↦ by
        have hz1 : w ^ d = (((w ^ d).re : ℝ) : ℂ) + (((w ^ d).im : ℝ) : ℂ) * Complex.I :=
          (Complex.re_add_im (w ^ d)).symm
        push_cast
        linear_combination (-(cy : ℂ) + (cx : ℂ) * Complex.I) * hz1 +
          ((cy : ℂ) + (cx : ℂ) * Complex.I) * conj_pow_eq_re_sub_im w d
      dsimp only [u0_fn, reflPhaseU0, cellIntC]
      push_cast
      have hfactor :
          ((c6 : ℂ) + (c5 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 3) +
          ((c4 : ℂ) + (c3 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 2) +
          ((c2 : ℂ) + (c1 : ℂ) * Complex.I) * (w ^ 3 * conj w ^ 1) +
          (0 + (c0 : ℂ) * Complex.I) * w ^ 3 +
          (-(c2 : ℂ) + (c1 : ℂ) * Complex.I) * w ^ 4 +
          (-(c4 : ℂ) + (c3 : ℂ) * Complex.I) * w ^ 5 +
          (-(c6 : ℂ) + (c5 : ℂ) * Complex.I) * w ^ 6 =
          w ^ 3 * ((c0 : ℂ) * Complex.I +
            ((((-(c2 : ℤ) : ℤ) : ℂ) + (c1 : ℂ) * Complex.I) * w ^ 1 +
              ((c2 : ℂ) + (c1 : ℂ) * Complex.I) * conj w ^ 1) +
            ((((-(c4 : ℤ) : ℤ) : ℂ) + (c3 : ℂ) * Complex.I) * w ^ 2 +
              ((c4 : ℂ) + (c3 : ℂ) * Complex.I) * conj w ^ 2) +
            ((((-(c6 : ℤ) : ℤ) : ℂ) + (c5 : ℂ) * Complex.I) * w ^ 3 +
              ((c6 : ℂ) + (c5 : ℂ) * Complex.I) * conj w ^ 3)) := by push_cast; ring
      rw [hfactor, hpair c1 c2 1, hpair c3 c4 2, hpair c5 c6 3]
      dsimp only [ψ]
      push_cast; ring
    -- 3. Evaluate `U(w)`, `V(w)`, and the 82-mode convolution
    set u_fn := reflPhaseU (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
    set v_fn := reflPhaseV (2 ^ 15) c0 c1 c2 c3 c4 c5 c6
    have hU_eval :
        ∑ k ∈ range 7, cellIntC (fun k ↦ (u_fn k).1) (fun k ↦ (u_fn k).2) k * w ^ k =
          w ^ 3 * (((2 : ℝ) ^ 15 : ℝ) : ℂ) * ((1 : ℂ) + Complex.I * (ψ : ℂ)) := by
      have hadd : ∀ k ∈ range 7,
          cellIntC (fun k ↦ (u_fn k).1) (fun k ↦ (u_fn k).2) k * w ^ k =
            cellIntC (fun k ↦ (u0_fn k).1) (fun k ↦ (u0_fn k).2) k * w ^ k +
              (if k = 3 then (((2 : ℝ) ^ 15 : ℝ) : ℂ) * w ^ 3 else 0) := by
        intro k _
        dsimp only [u_fn, reflPhaseU, cellIntC]
        split_ifs with hk3
        · subst hk3; push_cast; ring
        · push_cast; ring
      rw [sum_congr rfl hadd, sum_add_distrib, hU0_eval,
        sum_ite_eq' (range 7) 3, ite_eq_left (mem_range.2 (by norm_num))]
      ring
    have hV_eval :
        ∑ k ∈ range 13, cellIntC (fun k ↦ (v_fn k).1) (fun k ↦ (v_fn k).2) k * w ^ k =
          w ^ 6 * ((2 * ((2 : ℝ) ^ 15) ^ 2 : ℝ) : ℂ) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2) := by
      have hadd : ∀ k ∈ range 13,
          cellIntC (fun k ↦ (v_fn k).1) (fun k ↦ (v_fn k).2) k * w ^ k =
            cellIntC (fun k ↦ (polyConvC 7 7 u0_fn u0_fn k).1)
              (fun k ↦ (polyConvC 7 7 u0_fn u0_fn k).2) k * w ^ k +
              (if k = 6 then ((2 * ((2 : ℝ) ^ 15) ^ 2 : ℝ) : ℂ) * w ^ 6 else 0) := by
        intro k _
        dsimp only [v_fn, reflPhaseV, cellIntC]
        split_ifs with hk6
        · subst hk6; push_cast; ring
        · push_cast; ring
      have hconv7 := polyConvC_eval 7 7 (by norm_num) (by norm_num) u0_fn u0_fn w
      change ∑ k ∈ range 13, _ = _ at hconv7
      rw [sum_congr rfl hadd, sum_add_distrib, hconv7, hU0_eval,
        sum_ite_eq' (range 13) 6, ite_eq_left (mem_range.2 (by norm_num))]
      have hI2 : Complex.I * Complex.I = -1 := Complex.I_mul_I
      push_cast
      linear_combination (w ^ 6 * ((2 : ℂ) ^ 15) ^ 2 * (ψ : ℂ) ^ 2) * hI2
    have h82_eval :
        ∑ k ∈ range 82, wideCoeffC nCells cre82 cim82 k cell * w ^ k =
          (((2 : ℝ) ^ 22 : ℝ) : ℂ) * w ^ 9 *
            (((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)) *
            ∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j := by
      have hterm : ∀ k ∈ range 82,
          wideCoeffC nCells cre82 cim82 k cell * w ^ k =
            (cellIntC
              (fun k ↦ (reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6 z64 k).1)
              (fun k ↦ (reflPhaseMode82 (2 ^ 15) c0 c1 c2 c3 c4 c5 c6 z64 k).2) k * w ^ k) /
            (((2 : ℝ) ^ 24 : ℝ) : ℂ) := by
        intro k hk
        have hpair := hcoeff82 k (mem_range.1 hk)
        have h1 := congrArg Prod.fst hpair
        have h2 := congrArg Prod.snd hpair
        dsimp only at h1 h2
        unfold wideCoeffC cellIntC
        rw [h1, h2]
        ring
      rw [sum_congr rfl hterm, ← sum_div]
      unfold reflPhaseMode82
      have hc1 := polyConvC_eval 19 64 (by norm_num) (by norm_num)
        (polyConvC 7 13 u_fn v_fn) z64 w
      have hc2 := polyConvC_eval 7 13 (by norm_num) (by norm_num) u_fn v_fn w
      change ∑ k ∈ range 82, _ = _ at hc1
      change ∑ k ∈ range 19, _ = _ at hc2
      rw [hc1, hc2, hU_eval, hV_eval]
      have h24_ne : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
      push_cast
      field_simp [h24_ne]
    dsimp only [n1B, n2B, nCells, w, cell] at h82_eval ⊢
    rw [h82_eval]
    have h54_ne : (((2 : ℝ) ^ 54 : ℝ) : ℂ) ≠ 0 := by norm_num
    have h54_split : (((2 : ℝ) ^ 54 : ℝ) : ℂ) =
        (((2 : ℝ) ^ 22 : ℝ) : ℂ) * (((2 : ℝ) ^ 32 : ℝ) : ℂ) := by push_cast; norm_num
    rw [h54_split]
    have h22_ne : (((2 : ℝ) ^ 22 : ℝ) : ℂ) ≠ 0 := by norm_num
    have h32_ne : (((2 : ℝ) ^ 32 : ℝ) : ℂ) ≠ 0 := by norm_num
    have hdiv : ph u.2 * conj w ^ 40 *
        ((((2 : ℝ) ^ 22 : ℝ) : ℂ) * w ^ 9 *
          (((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)) *
          ∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j) /
        ((((2 : ℝ) ^ 22 : ℝ) : ℂ) * (((2 : ℝ) ^ 32 : ℝ) : ℂ)) =
        (ph u.2 * conj w ^ 40 * w ^ 9) *
          (((1 : ℂ) + Complex.I * (ψ : ℂ)) * ((1 : ℂ) - (ψ : ℂ) ^ 2 / 2)) *
          ((∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j) /
            (((2 : ℝ) ^ 32 : ℝ) : ℂ)) := by
      field_simp [h22_ne, h32_ne]
    rw [hdiv, norm_mul, norm_mul, norm_mul, norm_mul, hph2, norm_pow, Complex.norm_conj, hw1,
      norm_pow, hw1, one_pow, one_pow, one_mul, one_mul, one_mul, norm_div, Complex.norm_real,
      Real.norm_of_nonneg (by positivity)]
    have hZ1 :
        ‖∑ j ∈ range 64, cellIntC (fun j ↦ (z64 j).1) (fun j ↦ (z64 j).2) j * w ^ j‖ /
          (2 : ℝ) ^ 32 ≤ 1 := (div_le_one (by positivity)).2 hZ64_norm
    exact (mul_le_mul (norm_refl_phase_factor_le_one hψ_abs) hZ1
      (by positivity) zero_le_one).trans_eq (one_mul 1)

/-! ### 2. Weighted radial bin masses and normalized Laguerre bin contractions on `muAlpha α` -/

/-- Weighted Gaussian annulus probability `exp(-α (u_b / 256)²) - exp(-α (u_{b+1} / 256)²)`
on `muAlpha α`. -/
def weightedBinMass (α : ℝ) (uArr : Array ℕ) (b : ℕ) : ℝ :=
  Real.exp (-α * ((uArr.getD b 0 : ℝ) / 256) ^ 2) -
    Real.exp (-α * ((uArr.getD (b + 1) 0 : ℝ) / 256) ^ 2)

/-- Weighted Laguerre radial bin integral on `muAlpha α` (`α > 0`): equals `dyadLagInt` at
`α = 1`. -/
def weightedDyadLagInt (α : ℝ) (uArr : Array ℕ) (a n b : ℕ) : ℝ :=
  ∫ r in (√α * ((uArr.getD b 0 : ℝ) / 256))..(√α * ((uArr.getD (b + 1) 0 : ℝ) / 256)),
    2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2)

/-- Normalized Laguerre radial bin matrix entry
`weightedDyadLagInt α uArr a n b / √(risingFact n a)` (`0` for `b ≥ uArr.size - 1`). -/
def normLagBin (α : ℝ) (uArr : Array ℕ) (a n b : ℕ) : ℝ :=
  if b < uArr.size - 1 then
    weightedDyadLagInt α uArr a n b / √(risingFact n a : ℝ)
  else 0

lemma weightedDyadLagInt_one_eq (uArr : Array ℕ) (a n b : ℕ) :
    weightedDyadLagInt 1 uArr a n b = dyadLagInt uArr a n b := by
  unfold weightedDyadLagInt dyadLagInt
  rw [Real.sqrt_one, one_mul, one_mul]

lemma weightedDyadLagInt_zero_zero_eq_mass {α : ℝ} (hα : 0 < α) (uArr : Array ℕ) (b : ℕ) :
    weightedDyadLagInt α uArr 0 0 b = weightedBinMass α uArr b := by
  unfold weightedDyadLagInt weightedBinMass
  simp only [rTilde, eval_one, mul_one, zero_add, pow_one]
  set r₀ := √α * ((uArr.getD b 0 : ℝ) / 256)
  set r₁ := √α * ((uArr.getD (b + 1) 0 : ℝ) / 256)
  have hderiv : ∀ r ∈ Set.uIcc r₀ r₁,
      HasDerivAt (fun x : ℝ ↦ -Real.exp (-x ^ 2)) (2 * r * Real.exp (-r ^ 2)) r := by
    intro r _
    have h1 : HasDerivAt (fun x : ℝ ↦ -x ^ 2) (-(2 * r)) r := by
      convert (hasDerivAt_pow 2 r).const_mul (-1 : ℝ) using 1
      · ext x; ring
      · ring
    have h2 := (Real.hasDerivAt_exp (-r ^ 2)).comp r h1
    convert h2.const_mul (-1 : ℝ) using 1
    · ext x; simp
    · ring
  have hint : IntervalIntegrable (fun r : ℝ ↦ 2 * r * Real.exp (-r ^ 2)) volume r₀ r₁ :=
    (by fun_prop : Continuous fun r : ℝ ↦ 2 * r * Real.exp (-r ^ 2)).intervalIntegrable
      r₀ r₁
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
  have hs0 : -r₀ ^ 2 = -α * ((uArr.getD b 0 : ℝ) / 256) ^ 2 := by
    dsimp only [r₀]; rw [mul_pow, Real.sq_sqrt hα.le]; ring
  have hs1 : -r₁ ^ 2 = -α * ((uArr.getD (b + 1) 0 : ℝ) / 256) ^ 2 := by
    dsimp only [r₁]; rw [mul_pow, Real.sq_sqrt hα.le]; ring
  rw [hs0, hs1]; ring

/-- Annulus indicator on `ℂ \ {0}` for radial bin `[u_b / 256, u_{b+1} / 256)`. -/
def dyadBinAtom (uArr : Array ℕ) (b : ℕ) (m : ℤ) (z : ℂ) : ℂ :=
  (if z = 0 then 0
   else (Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)).indicator
     (fun _ ↦ (1 : ℂ)) ‖z‖) * ph z ^ m

lemma measurable_dyadBinAtom (uArr : Array ℕ) (b : ℕ) (m : ℤ) :
    Measurable (dyadBinAtom uArr b m) := by
  unfold dyadBinAtom
  refine (Measurable.ite (measurableSet_singleton 0) measurable_const
    (measurable_const.indicator (measurableSet_Ico.preimage continuous_norm.measurable))).mul ?_
  cases m with
  | ofNat n =>
    simp only [Int.ofNat_eq_natCast, zpow_natCast]
    exact measurable_ph.pow_const n
  | negSucc n =>
    simp only [zpow_negSucc]
    exact (measurable_ph.pow_const (n + 1)).inv

lemma norm_dyadBinAtom_le (uArr : Array ℕ) (b : ℕ) (m : ℤ) (z : ℂ) :
    ‖dyadBinAtom uArr b m z‖ ≤ 1 := by
  unfold dyadBinAtom
  by_cases hz : z = 0
  · simp [hz]
  · rw [ite_eq_right hz]
    by_cases hm :
        ‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)
    · rw [Set.indicator_of_mem hm, one_mul, norm_zpow]
      have hn : ‖ph z‖ = 1 := by
        rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
          div_self (norm_ne_zero_iff.2 hz)]
      rw [hn, one_zpow]
    · rw [Set.indicator_of_notMem hm, zero_mul, norm_zero]
      exact zero_le_one

lemma dyadBinAtom_disjoint {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b₁ b₂ : ℕ} (hb₁ : b₁ < uArr.size - 1) (hb₂ : b₂ < uArr.size - 1)
    (hne : b₁ ≠ b₂) (m₁ m₂ : ℤ) (z : ℂ) :
    dyadBinAtom uArr b₁ m₁ z = 0 ∨ dyadBinAtom uArr b₂ m₂ z = 0 := by
  obtain ⟨_, _, _, hmono⟩ := dyadEdges256_strictMono hu
  by_cases hz : z = 0
  · left; simp [dyadBinAtom, hz]
  · by_cases hm1 :
        ‖z‖ ∈ Set.Ico ((uArr.getD b₁ 0 : ℝ) / 256) ((uArr.getD (b₁ + 1) 0 : ℝ) / 256)
    · right
      unfold dyadBinAtom
      rw [ite_eq_right hz]
      suffices hnot : ‖z‖ ∉
          Set.Ico ((uArr.getD b₂ 0 : ℝ) / 256) ((uArr.getD (b₂ + 1) 0 : ℝ) / 256) by
        rw [Set.indicator_of_notMem hnot, zero_mul]
      intro hm2
      rcases lt_trichotomy b₁ b₂ with hlt | rfl | hgt
      · have hle_u : uArr.getD (b₁ + 1) 0 ≤ uArr.getD b₂ 0 := by
          rcases Nat.eq_or_lt_of_le (show b₁ + 1 ≤ b₂ by omega) with heq | hlt'
          · rw [heq]
          · exact (hmono hlt' (by omega)).le
        have hleR : (uArr.getD (b₁ + 1) 0 : ℝ) ≤ (uArr.getD b₂ 0 : ℝ) := by
          exact_mod_cast hle_u
        linarith [hm1.2, hm2.1]
      · exact hne rfl
      · have hle_u : uArr.getD (b₂ + 1) 0 ≤ uArr.getD b₁ 0 := by
          rcases Nat.eq_or_lt_of_le (show b₂ + 1 ≤ b₁ by omega) with heq | hlt'
          · rw [heq]
          · exact (hmono hlt' (by omega)).le
        have hleR : (uArr.getD (b₂ + 1) 0 : ℝ) ≤ (uArr.getD b₁ 0 : ℝ) := by
          exact_mod_cast hle_u
        linarith [hm2.2, hm1.1]
    · left
      unfold dyadBinAtom
      rw [ite_eq_right hz, Set.indicator_of_notMem hm1, zero_mul]

private lemma integral_exp_int_Ioo_dw (d : ℤ) :
    ∫ θ in Set.Ioo (-Real.pi) Real.pi, Complex.exp ((d : ℂ) * (θ * Complex.I)) =
      if d = 0 then ((2 * Real.pi : ℝ) : ℂ) else 0 := by
  rw [← MeasureTheory.integral_Ioc_eq_integral_Ioo,
    ← intervalIntegral.integral_of_le (by linarith [Real.pi_pos] : -Real.pi ≤ Real.pi)]
  split_ifs with hd
  · subst hd
    simp only [Int.cast_zero, zero_mul, Complex.exp_zero, intervalIntegral.integral_const,
      Complex.real_smul, mul_one]
    push_cast; ring
  · have hc : ((d : ℂ) * Complex.I) ≠ 0 :=
      mul_ne_zero (by exact_mod_cast hd) Complex.I_ne_zero
    have he : ∀ θ : ℝ, Complex.exp ((d : ℂ) * (θ * Complex.I)) =
        Complex.exp (((d : ℂ) * Complex.I) * θ) := fun _ ↦ by ring_nf
    simp_rw [he]
    rw [integral_exp_mul_complex hc]
    have hper : Complex.exp (((d : ℂ) * Complex.I) * (Real.pi : ℂ)) =
        Complex.exp (((d : ℂ) * Complex.I) * (-(Real.pi : ℂ))) := by
      have hadd : ((d : ℂ) * Complex.I) * (Real.pi : ℂ) =
          ((d : ℂ) * Complex.I) * (-(Real.pi : ℂ)) +
            (d : ℂ) * (2 * Real.pi * Complex.I) := by ring
      rw [hadd, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
    simp [hper]

private lemma integral_gaussC_polar_compact_dw {R₀ : ℝ} (hR₀ : 0 < R₀)
    (F : ℂ → ℂ) (hFm : Measurable F)
    (hsupp : ∀ z : ℂ, R₀ ≤ ‖z‖ → F z = 0)
    {M : ℝ} (hM : ∀ z : ℂ, ‖F z‖ ≤ M) :
    ∫ z, F z ∂gaussC =
      ∫ p in Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
        ((p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2)) : ℝ) : ℂ) *
          F (Complex.polarCoord.symm p) := by
  set T := Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi
  set B := Set.Ioo (0 : ℝ) R₀ ×ˢ Set.Ioo (-Real.pi) Real.pi
  set w : ℝ × ℝ → ℝ := fun p ↦ p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2))
  have hFi : Integrable F gaussC :=
    (integrable_const M).mono' hFm.aestronglyMeasurable (Filter.Eventually.of_forall hM)
  have hp_meas : Measurable (⇑Complex.polarCoord.symm) := by
    rw [show (⇑Complex.polarCoord.symm) =
      fun p : ℝ × ℝ ↦ (p.1 : ℂ) * ((Real.cos p.2 : ℂ) + (Real.sin p.2 : ℂ) * Complex.I)
      from _root_.funext Complex.polarCoord_symm_apply]
    fun_prop
  have hwF_meas : Measurable fun p : ℝ × ℝ ↦ (w p : ℂ) * F (Complex.polarCoord.symm p) :=
    ((by unfold w; fun_prop : Measurable w).complex_ofReal).mul (hFm.comp hp_meas)
  have hB_fin : volume B < ⊤ := by
    rw [Measure.volume_eq_prod, Measure.prod_prod]
    exact ENNReal.mul_lt_top (by simp) (by simp)
  have hB_int : IntegrableOn (fun p ↦ (w p : ℂ) * F (Complex.polarCoord.symm p)) B volume := by
    refine Measure.integrableOn_of_bounded hB_fin.ne hwF_meas.aestronglyMeasurable
      (M := R₀ * Real.pi⁻¹ * M)
      (ae_restrict_of_forall_mem (measurableSet_Ioo.prod measurableSet_Ioo) fun p hp ↦ ?_)
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (by dsimp only [w]; have := hp.1.1; positivity)]
    have hexp1 : Real.exp (-p.1 ^ 2) ≤ 1 := Real.exp_le_one_iff.2 (by nlinarith)
    have hw_le : w p ≤ R₀ * Real.pi⁻¹ := by
      have hp0 : 0 ≤ p.1 := hp.1.1.le
      have hpR : p.1 ≤ R₀ := hp.1.2.le
      dsimp only [w]
      calc p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2))
          ≤ R₀ * (Real.pi⁻¹ * 1) := by gcongr
        _ = R₀ * Real.pi⁻¹ := by ring
    exact mul_le_mul hw_le (hM _) (norm_nonneg _) (by positivity)
  have hT_eq_B : ∀ p ∈ T, p ∉ B → (w p : ℂ) * F (Complex.polarCoord.symm p) = 0 := by
    intro p hp hpB
    have hge : R₀ ≤ p.1 := by
      by_contra hlt
      exact hpB ⟨⟨hp.1, not_le.1 hlt⟩, hp.2⟩
    have hn : R₀ ≤ ‖Complex.polarCoord.symm p‖ := by
      rw [norm_polarCoord_symm_of_mem hp]; exact hge
    rw [hsupp _ hn, mul_zero]
  have hT_int : IntegrableOn (fun p ↦ (w p : ℂ) * F (Complex.polarCoord.symm p)) T volume := by
    have hsub : B ⊆ T := Set.prod_mono (fun _ hr ↦ hr.1) Set.Subset.rfl
    rw [← integrable_indicator_iff (measurableSet_Ioi.prod measurableSet_Ioo)]
    have heq : T.indicator (fun p ↦ (w p : ℂ) * F (Complex.polarCoord.symm p)) =
        B.indicator (fun p ↦ (w p : ℂ) * F (Complex.polarCoord.symm p)) := by
      funext p
      by_cases hpB : p ∈ B
      · rw [Set.indicator_of_mem (hsub hpB), Set.indicator_of_mem hpB]
      · rw [Set.indicator_of_notMem hpB]
        by_cases hpT : p ∈ T
        · rw [Set.indicator_of_mem hpT, hT_eq_B p hpT hpB]
        · rw [Set.indicator_of_notMem hpT]
    rw [heq]
    exact (integrable_indicator_iff (measurableSet_Ioo.prod measurableSet_Ioo)).2 hB_int
  apply RCLike.ext
  · rw [← integral_re hFi, ← integral_re hT_int,
      show (fun z : ℂ ↦ RCLike.re (F z)) = (fun z : ℂ ↦ (F z).re) from rfl,
      integral_gaussC_polar (fun z ↦ (F z).re) (Complex.continuous_re.measurable.comp hFm)]
    refine setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) fun p _ ↦ ?_
    exact (Complex.re_ofReal_mul (w p) (F (Complex.polarCoord.symm p))).symm
  · rw [← integral_im hFi, ← integral_im hT_int,
      show (fun z : ℂ ↦ RCLike.im (F z)) = (fun z : ℂ ↦ (F z).im) from rfl,
      integral_gaussC_polar (fun z ↦ (F z).im) (Complex.continuous_im.measurable.comp hFm)]
    refine setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) fun p _ ↦ ?_
    exact (Complex.im_ofReal_mul (w p) (F (Complex.polarCoord.symm p))).symm

/-- Exact 1D weighted Wick inner product of `dyadBinAtom uArr b mTarget` against
`hfunAlpha α (p, q)` on `muAlpha α` (`α > 0`): equals
`normLagBin α uArr |(p : ℤ) - q| (min p q) b` when `mTarget = (p : ℤ) - q`, and `0`
otherwise. -/
theorem integral_hfunAlpha_dyadBinAtom {α : ℝ} (hα : 0 < α)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (p q b : ℕ) (hb : b < uArr.size - 1) (mTarget : ℤ) :
    ∫ z, conj (hfunAlpha α (p, q) z) * dyadBinAtom uArr b mTarget z ∂(muAlpha α) =
      if mTarget = (p : ℤ) - q then
        ((normLagBin α uArr ((p : ℤ) - q).natAbs (min p q) b : ℝ) : ℂ)
      else 0 := by
  have hsα : 0 < √α := Real.sqrt_pos.2 hα
  set ra := √α * ((uArr.getD b 0 : ℝ) / 256)
  set rb := √α * ((uArr.getD (b + 1) 0 : ℝ) / 256)
  set R₀ := √α * 6 + 1
  have hR₀ : 0 < R₀ := by dsimp only [R₀]; positivity
  -- Push `muAlpha α` forward to `gaussC` via `scaleC_MeasurableEquiv hα`
  let e := scaleC_MeasurableEquiv hα
  let G : ℂ → ℂ := fun w ↦
    conj (hfun (p, q) w) *
      ((if w = 0 then 0
        else (Set.Ico ra rb).indicator (fun _ ↦ (1 : ℂ)) ‖w‖) * ph w ^ mTarget)
  have hpush : ∫ z, conj (hfunAlpha α (p, q) z) * dyadBinAtom uArr b mTarget z ∂(muAlpha α) =
      ∫ w, G w ∂gaussC := by
    have h1 := integral_map_equiv e G (μ := muAlpha α)
    rw [map_scaleC_MeasurableEquiv hα] at h1
    refine Eq.trans ?_ h1.symm
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [e, scaleC_MeasurableEquiv, MeasurableEquiv.coe_mk, Equiv.coe_fn_mk,
      G, hfunAlpha, dyadBinAtom]
    have hph_sc : ph (scaleC √α z) = ph z := by
      unfold scaleC ph
      by_cases hz0 : z = 0
      · simp [hz0]
      · rw [norm_mul, Complex.norm_of_nonneg hsα.le]
        have hsC : (√α : ℂ) ≠ 0 := Complex.ofReal_ne_zero.2 hsα.ne'
        push_cast; field_simp [hsC]
    have hz_zero : (scaleC √α z = 0) ↔ (z = 0) := by
      unfold scaleC
      simp [Complex.ofReal_ne_zero.2 hsα.ne']
    rw [hph_sc]
    by_cases hz : z = 0
    · simp [hz, scaleC]
    · rw [ite_eq_right (mt hz_zero.1 hz), ite_eq_right hz]
      have hmem_iff : (‖scaleC √α z‖ ∈ Set.Ico ra rb) ↔
          (‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256)
            ((uArr.getD (b + 1) 0 : ℝ) / 256)) := by
        unfold scaleC
        rw [norm_mul, Complex.norm_of_nonneg hsα.le]
        dsimp only [ra, rb]
        simp only [Set.mem_Ico]
        exact ⟨fun ⟨h1, h2⟩ ↦
            ⟨le_of_mul_le_mul_left h1 hsα, lt_of_mul_lt_mul_left h2 hsα.le⟩,
          fun ⟨h1, h2⟩ ↦
            ⟨mul_le_mul_of_nonneg_left h1 hsα.le, mul_lt_mul_of_pos_left h2 hsα⟩⟩
      by_cases hm :
          ‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)
      · rw [Set.indicator_of_mem (hmem_iff.2 hm), Set.indicator_of_mem hm]
      · rw [Set.indicator_of_notMem (mt hmem_iff.1 hm), Set.indicator_of_notMem hm]
  rw [hpush]
  -- Evaluate `∫ w, G w ∂gaussC` in polar coordinates
  have hrb_le : rb ≤ √α * 6 := by
    dsimp only [rb]
    have hub := dyadEdges256_le_1536 hu (show b + 1 < uArr.size by omega)
    have hubR : (uArr.getD (b + 1) 0 : ℝ) / 256 ≤ 6 := by
      have : (uArr.getD (b + 1) 0 : ℝ) ≤ 1536 := by exact_mod_cast hub
      linarith
    exact mul_le_mul_of_nonneg_left hubR hsα.le
  have hsupp_G : ∀ w : ℂ, R₀ ≤ ‖w‖ → G w = 0 := fun w hw ↦ by
    dsimp only [G]
    split_ifs with hw0
    · simp
    · have hnot : ‖w‖ ∉ Set.Ico ra rb := fun hm ↦ by
        dsimp only [R₀] at hw; linarith [hm.2, hrb_le]
      rw [Set.indicator_of_notMem hnot, zero_mul, mul_zero]
  have hGm : Measurable G := by
    refine (Complex.continuous_conj.measurable.comp (measurable_hfun (p, q))).mul ?_
    refine (Measurable.ite (measurableSet_singleton 0) measurable_const
      (measurable_const.indicator (measurableSet_Ico.preimage continuous_norm.measurable))).mul ?_
    cases mTarget with
    | ofNat n =>
      simp only [Int.ofNat_eq_natCast, zpow_natCast]; exact measurable_ph.pow_const n
    | negSucc n =>
      simp only [zpow_negSucc]; exact (measurable_ph.pow_const (n + 1)).inv
  obtain ⟨M0, hM0⟩ := (isCompact_closedBall (0 : ℂ) R₀).exists_bound_of_continuousOn
    (Complex.continuous_conj.comp (continuous_ev (H p q))).continuousOn
  have hM_G : ∀ w : ℂ, ‖G w‖ ≤ |nrm p q| * max M0 0 := fun w ↦ by
    by_cases hwR : R₀ ≤ ‖w‖
    · rw [hsupp_G w hwR, norm_zero]; positivity
    · have hmem : w ∈ Metric.closedBall (0 : ℂ) R₀ := by
        rw [Metric.mem_closedBall, dist_zero_right]; linarith
      dsimp only [G, hfun]
      rw [map_mul, Complex.conj_ofReal, norm_mul, norm_mul, Complex.norm_real, Real.norm_eq_abs]
      have hatom1 :
          ‖(if w = 0 then (0 : ℂ) else (Set.Ico ra rb).indicator (fun _ ↦ 1) ‖w‖) *
            ph w ^ mTarget‖ ≤ 1 := by
        by_cases hw0 : w = 0
        · simp [hw0]
        · rw [ite_eq_right hw0]
          by_cases hm : ‖w‖ ∈ Set.Ico ra rb
          · rw [Set.indicator_of_mem hm, one_mul, norm_zpow]
            have hn : ‖ph w‖ = 1 := by
              rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg w),
                div_self (norm_ne_zero_iff.2 hw0)]
            rw [hn, one_zpow]
          · rw [Set.indicator_of_notMem hm, zero_mul, norm_zero]; exact zero_le_one
      calc |nrm p q| * ‖conj (ev w (H p q))‖ * _
          ≤ |nrm p q| * max M0 0 * 1 :=
            mul_le_mul
              (mul_le_mul_of_nonneg_left ((hM0 w hmem).trans (le_max_left _ _)) (abs_nonneg _))
              hatom1 (norm_nonneg _) (by positivity)
        _ = |nrm p q| * max M0 0 := mul_one _
  rw [integral_gaussC_polar_compact_dw hR₀ G hGm hsupp_G hM_G]
  set a := ((p : ℤ) - q).natAbs
  set m := min p q
  obtain ⟨_, _, _, hmono⟩ := dyadEdges256_strictMono hu
  have hub_lt : uArr.getD b 0 < uArr.getD (b + 1) 0 := hmono (Nat.lt_succ_self b) (by omega)
  have hra0 : 0 ≤ ra := by dsimp only [ra]; positivity
  have hrab : ra ≤ rb := by
    dsimp only [ra, rb]
    exact mul_le_mul_of_nonneg_left (by
      have : (uArr.getD b 0 : ℝ) ≤ (uArr.getD (b + 1) 0 : ℝ) := by exact_mod_cast hub_lt.le
      linarith) hsα.le
  set fR : ℝ → ℂ := fun r ↦
    (Set.Ico ra rb).indicator
      (fun r ↦ ((nrm p q * (r * (Real.pi⁻¹ * Real.exp (-r ^ 2)) *
        ((m.factorial : ℝ) * (r ^ a * (rTilde m a).eval (r ^ 2)))) : ℝ) : ℂ)) r
  set fTh : ℝ → ℂ := fun θ ↦
    Complex.exp (((mTarget - ((p : ℤ) - q) : ℤ) : ℂ) * (θ * Complex.I))
  have hcongr : ∀ pt ∈ Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
      ((pt.1 * (Real.pi⁻¹ * Real.exp (-pt.1 ^ 2)) : ℝ) : ℂ) *
          G (Complex.polarCoord.symm pt) =
        fR pt.1 * fTh pt.2 := by
    intro pt hpt
    have hnorm := norm_polarCoord_symm_of_mem hpt
    have hne : Complex.polarCoord.symm pt ≠ 0 := fun h0 ↦ by
      rw [h0, norm_zero] at hnorm; exact hpt.1.ne hnorm
    have hpol : Complex.polarCoord.symm pt = (pt.1 : ℂ) * Complex.exp (pt.2 * Complex.I) := by
      rw [Complex.polarCoord_symm_apply, Complex.ofReal_cos, Complex.ofReal_sin,
        ← Complex.exp_mul_I]
    have hph_pol : ph (Complex.polarCoord.symm pt) = Complex.exp (pt.2 * Complex.I) := by
      rw [ph, hnorm, hpol, mul_div_cancel_left₀ _ (by exact_mod_cast hpt.1.ne')]
    dsimp only [G, hfun, fR, fTh, a, m]
    rw [ite_eq_right hne, hnorm, hph_pol, ← Complex.exp_int_mul, map_mul, Complex.conj_ofReal,
      hpol, ev_H_polar p q hpt.1]
    by_cases hr : pt.1 ∈ Set.Ico ra rb
    · rw [Set.indicator_of_mem hr, Set.indicator_of_mem hr]
      push_cast
      have hexp' :
          Complex.exp (-((p : ℂ) - (q : ℂ)) * ((pt.2 : ℂ) * Complex.I)) *
            Complex.exp ((mTarget : ℂ) * ((pt.2 : ℂ) * Complex.I)) =
          Complex.exp (((mTarget : ℂ) - ((p : ℂ) - (q : ℂ))) *
            ((pt.2 : ℂ) * Complex.I)) := by
        rw [← Complex.exp_add]; congr 1; ring
      rw [← hexp']
      ring
    · rw [Set.indicator_of_notMem hr, Set.indicator_of_notMem hr]; simp
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hcongr,
    Measure.volume_eq_prod, setIntegral_prod_mul, integral_exp_int_Ioo_dw]
  have hsub0 : mTarget - ((p : ℤ) - q) = 0 ↔ mTarget = (p : ℤ) - q := sub_eq_zero
  rw [ite_congr (propext hsub0) (fun _ ↦ rfl) (fun _ ↦ rfl)]
  split_ifs with hm_eq
  · have hIco_sub : Set.Ico ra rb ⊆ Set.Ici 0 := fun _ hr ↦ hra0.trans hr.1
    have hR_val : ∫ r in Set.Ioi (0 : ℝ), fR r =
        ((Real.pi⁻¹ * nrm p q * (m.factorial : ℝ) *
          (weightedDyadLagInt α uArr a m b / 2) : ℝ) : ℂ) := by
      dsimp only [fR]
      rw [← MeasureTheory.integral_Ici_eq_integral_Ioi,
        MeasureTheory.setIntegral_indicator measurableSet_Ico,
        Set.inter_eq_right.2 hIco_sub,
        integral_complex_ofReal,
        MeasureTheory.integral_Ico_eq_integral_Ioc,
        ← intervalIntegral.integral_of_le hrab]
      congr 1
      have he : ∀ r : ℝ, nrm p q * (r * (Real.pi⁻¹ * Real.exp (-r ^ 2)) *
          ((m.factorial : ℝ) * (r ^ a * (rTilde m a).eval (r ^ 2)))) =
          (Real.pi⁻¹ * nrm p q * (m.factorial : ℝ) / 2) *
            (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde m a).eval (r ^ 2)) := fun r ↦ by
        rw [pow_succ']; ring
      simp_rw [he]
      rw [intervalIntegral.integral_const_mul]
      dsimp only [weightedDyadLagInt, ra, rb]
      ring
    rw [hR_val]
    unfold normLagBin
    rw [ite_eq_left hb]
    -- Simplify `nrm p q * m! = 1 / √(risingFact m a)`
    have hnrm_fac : nrm p q * (m.factorial : ℝ) = (√(risingFact m a : ℝ))⁻¹ := by
      unfold nrm
      have hfac_prod : p.factorial * q.factorial = m.factorial ^ 2 * risingFact m a := by
        dsimp only [m, a]
        rcases le_or_gt q p with hqp | hpq
        · have hp_eq : p = q + (p - q) := by omega
          have hna : ((p : ℤ) - q).natAbs = p - q := by omega
          rw [Nat.min_eq_right hqp, hna]
          conv_lhs => rw [hp_eq]
          rw [← factorial_mul_risingFact q (p - q)]
          ring
        · have hq_eq : q = p + (q - p) := by omega
          have hna : ((p : ℤ) - q).natAbs = q - p := by omega
          rw [Nat.min_eq_left hpq.le, hna]
          conv_lhs => rw [hq_eq]
          rw [← factorial_mul_risingFact p (q - p)]
          ring
      have hfacR : ((p.factorial * q.factorial : ℕ) : ℝ) =
          (m.factorial : ℝ) ^ 2 * (risingFact m a : ℝ) := by exact_mod_cast hfac_prod
      have hmf_pos : (0 : ℝ) < (m.factorial : ℝ) := Nat.cast_pos.2 (Nat.factorial_pos m)
      rw [hfacR, Real.sqrt_mul (sq_nonneg _), Real.sqrt_sq hmf_pos.le, mul_inv,
        mul_right_comm, inv_mul_cancel₀ hmf_pos.ne', one_mul]
    rw [← Complex.ofReal_mul]
    congr 1
    have hcancel : (Real.pi⁻¹ * nrm p q * (m.factorial : ℝ) *
          (weightedDyadLagInt α uArr a m b / 2)) * (2 * Real.pi) =
        (nrm p q * (m.factorial : ℝ)) * weightedDyadLagInt α uArr a m b := by
      field_simp [Real.pi_ne_zero]
    rw [hcancel, hnrm_fac, inv_mul_eq_div]
  · simp

/-- Exact 1D weighted mass of `dyadBinAtom uArr b 0`:
`∫ z, ‖dyadBinAtom uArr b m z‖ ^ 2 ∂(muAlpha α) = weightedBinMass α uArr b`. -/
lemma integral_norm_dyadBinAtom_sq {α : ℝ} (hα : 0 < α)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b : ℕ} (hb : b < uArr.size - 1) (m : ℤ) :
    ∫ z, ‖dyadBinAtom uArr b m z‖ ^ 2 ∂(muAlpha α) = weightedBinMass α uArr b := by
  have h1 := integral_hfunAlpha_dyadBinAtom hα hu 0 0 b hb 0
  simp only [Nat.cast_zero, sub_self, ↓reduceIte, Int.natAbs_zero, min_self,
    normLagBin, hb, risingFact, Nat.cast_one, Real.sqrt_one, div_one,
    weightedDyadLagInt_zero_zero_eq_mass hα] at h1
  have hpt : ∀ z : ℂ,
      (conj (hfunAlpha α (0, 0) z) * dyadBinAtom uArr b 0 z).re =
        ‖dyadBinAtom uArr b m z‖ ^ 2 := fun z ↦ by
    have hh00 : hfunAlpha α (0, 0) z = 1 := by
      simp [hfunAlpha, hfun, nrm, H_zero_zero, ev]
    rw [hh00, map_one, one_mul]
    unfold dyadBinAtom
    by_cases hz : z = 0
    · simp [hz]
    · rw [ite_eq_right hz]
      by_cases hm :
          ‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)
      · rw [Set.indicator_of_mem hm, zpow_zero, mul_one, one_mul, Complex.one_re, norm_zpow]
        have hn : ‖ph z‖ = 1 := by
          rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
            div_self (norm_ne_zero_iff.2 hz)]
        rw [hn, one_zpow, one_pow]
      · rw [Set.indicator_of_notMem hm, zero_mul, zero_mul, Complex.zero_re, norm_zero,
          zero_pow (by norm_num)]
  have := isProbabilityMeasure_muAlpha hα
  have hint : Integrable (fun z ↦ conj (hfunAlpha α (0, 0) z) * dyadBinAtom uArr b 0 z)
      (muAlpha α) :=
    (memLp_hfunAlpha hα (0, 0)).star.integrable_mul
      (MemLp.of_bound (p := 2) (measurable_dyadBinAtom uArr b 0).aestronglyMeasurable 1
        (Filter.Eventually.of_forall (norm_dyadBinAtom_le uArr b 0)))
  have hre := congrArg Complex.re h1
  rw [Complex.ofReal_re] at hre
  have hre_int := integral_re hint
  simp only [RCLike.re_to_complex] at hre_int
  rw [← hre, ← hre_int]
  exact integral_congr_ae (Filter.Eventually.of_forall fun z ↦ (hpt z).symm)

/-- **Bessel `ℓ² → ℓ²` operator-norm contraction for `normLagBin`** (`prism §3`):
for any `α > 0`, valid dyadic mesh `uArr`, angular order `a`, radial degree cutoff `N`, and bin
dimension `K` (`uArr.size - 1 ≤ K`, e.g. `K = 160`), `OpNormLe N K (normLagBin α uArr a) 1`. -/
theorem opNormLe_normLagBin {α : ℝ} (hα : 0 < α)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (a N K : ℕ) :
    OpNormLe N K (normLagBin α uArr a) 1 := by
  have := isProbabilityMeasure_muAlpha hα
  refine ⟨zero_le_one, fun v ↦ ?_⟩
  rw [one_pow, one_mul]
  set nB := min K (uArr.size - 1)
  -- Step function `g(z) = ∑_{b < nB} v b * dyadBinAtom uArr b a z` in `L²(muAlpha α)`
  let g : ℂ → ℂ := fun z ↦
    ∑ b ∈ range nB, ((v b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) z
  have hgm : Measurable g :=
    Finset.measurable_sum _ fun b _ ↦
      measurable_const.mul (measurable_dyadBinAtom uArr b (a : ℤ))
  have hg_pt_sq : ∀ z : ℂ, ‖g z‖ ^ 2 ≤ ∑ l ∈ range K, v l ^ 2 := fun z ↦ by
    by_cases hex : ∃ b ∈ range nB, dyadBinAtom uArr b (a : ℤ) z ≠ 0
    · obtain ⟨b₀, hb₀, hne₀⟩ := hex
      have hsingle : g z = ((v b₀ : ℝ) : ℂ) * dyadBinAtom uArr b₀ (a : ℤ) z := by
        dsimp only [g]
        refine sum_eq_single b₀ (fun b hb hne ↦ ?_) (fun hnot ↦ (hnot hb₀).elim)
        have hb₀_lt : b₀ < uArr.size - 1 :=
          lt_of_lt_of_le (mem_range.1 hb₀) (min_le_right _ _)
        have hb_lt : b < uArr.size - 1 :=
          lt_of_lt_of_le (mem_range.1 hb) (min_le_right _ _)
        rcases dyadBinAtom_disjoint hu hb₀_lt hb_lt (Ne.symm hne) (a : ℤ) (a : ℤ) z
          with h0 | h0
        · exact (hne₀ h0).elim
        · rw [h0, mul_zero]
      rw [hsingle, norm_mul, Complex.norm_real, Real.norm_eq_abs, mul_pow, sq_abs]
      have hat1 : ‖dyadBinAtom uArr b₀ (a : ℤ) z‖ ^ 2 ≤ 1 :=
        pow_le_one₀ (norm_nonneg _) (norm_dyadBinAtom_le uArr b₀ (a : ℤ) z)
      have hb₀K : b₀ ∈ range K :=
        mem_range.2 (lt_of_lt_of_le (mem_range.1 hb₀) (min_le_left _ _))
      calc v b₀ ^ 2 * ‖dyadBinAtom uArr b₀ (a : ℤ) z‖ ^ 2
          ≤ v b₀ ^ 2 * 1 := mul_le_mul_of_nonneg_left hat1 (sq_nonneg _)
        _ = v b₀ ^ 2 := mul_one _
        _ ≤ ∑ l ∈ range K, v l ^ 2 := single_le_sum (fun _ _ ↦ sq_nonneg _) hb₀K
    · push Not at hex
      have hg0 : g z = 0 := sum_eq_zero fun b hb ↦ by rw [hex b hb, mul_zero]
      rw [hg0, norm_zero, zero_pow (by norm_num)]
      exact sum_nonneg fun _ _ ↦ sq_nonneg _
  have hgL : MemLp g 2 (muAlpha α) :=
    MemLp.of_bound hgm.aestronglyMeasurable (√(∑ l ∈ range K, v l ^ 2))
      (Filter.Eventually.of_forall fun z ↦
        le_of_sq_le_sq ((hg_pt_sq z).trans_eq
          (Real.sq_sqrt (sum_nonneg fun _ _ ↦ sq_nonneg _)).symm) (Real.sqrt_nonneg _))
  -- Apply `integral_norm_orthProj_sq` against `e n = hfunAlpha α (n + a, n)`
  let e : ℕ → ℂ → ℂ := fun n z ↦ hfunAlpha α (n + a, n) z
  have horth : ∀ i ∈ range N, ∀ j ∈ range N,
      ∫ z, conj (e i z) * e j z ∂(muAlpha α) = if i = j then 1 else 0 := by
    intro i _ j _
    dsimp only [e]
    rw [integral_hfunAlpha_mul hα]
    by_cases h : i = j
    · simp [h]
    · have hne : (i + a, i) ≠ (j + a, j) := fun hp ↦ h (congrArg Prod.snd hp)
      simp [h, hne]
  obtain ⟨_, hR⟩ := integral_norm_orthProj_sq (S := range N) (e := e) hgL
    (fun n _ ↦ memLp_hfunAlpha hα (n + a, n)) horth
  have hR_nn : 0 ≤ ∫ z,
      ‖g z - ∑ n ∈ range N, (∫ y, conj (e n y) * g y ∂(muAlpha α)) * e n z‖ ^ 2
        ∂(muAlpha α) := integral_nonneg fun _ ↦ sq_nonneg _
  have hg_int_le : ∫ z, ‖g z‖ ^ 2 ∂(muAlpha α) ≤ ∑ l ∈ range K, v l ^ 2 := by
    calc ∫ z, ‖g z‖ ^ 2 ∂(muAlpha α)
        ≤ ∫ _z, (∑ l ∈ range K, v l ^ 2) ∂(muAlpha α) :=
          integral_mono (hgL.integrable_norm_pow (by norm_num)) (integrable_const _) hg_pt_sq
      _ = ∑ l ∈ range K, v l ^ 2 := by simp
  have hinner_eq : ∀ n : ℕ,
      ∫ y, conj (e n y) * g y ∂(muAlpha α) =
        ((∑ l ∈ range K, normLagBin α uArr a n l * v l : ℝ) : ℂ) := fun n ↦ by
    dsimp only [e, g]
    simp_rw [mul_sum]
    have hint_b : ∀ b ∈ range nB, Integrable
        (fun y ↦ conj (hfunAlpha α (n + a, n) y) *
          (((v b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y))
        (muAlpha α) := fun b _ ↦ by
      have hm_b :
          MemLp (fun y ↦ ((v b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y) 2 (muAlpha α) :=
        (MemLp.of_bound (measurable_dyadBinAtom uArr b (a : ℤ)).aestronglyMeasurable 1
          (Filter.Eventually.of_forall (norm_dyadBinAtom_le uArr b (a : ℤ)))).const_mul _
      exact (memLp_hfunAlpha hα (n + a, n)).star.integrable_mul hm_b
    rw [integral_finsetSum (range nB) hint_b]
    have hsum_nB : ∑ b ∈ range nB,
          ∫ y, conj (hfunAlpha α (n + a, n) y) *
            (((v b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y) ∂(muAlpha α) =
        ∑ b ∈ range nB, ((normLagBin α uArr a n b * v b : ℝ) : ℂ) := by
      refine sum_congr rfl fun b hb ↦ ?_
      have hb_lt : b < uArr.size - 1 := lt_of_lt_of_le (mem_range.1 hb) (min_le_right _ _)
      have hrew : ∀ y, conj (hfunAlpha α (n + a, n) y) *
          (((v b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y) =
          ((v b : ℝ) : ℂ) *
            (conj (hfunAlpha α (n + a, n) y) * dyadBinAtom uArr b (a : ℤ) y) :=
        fun _ ↦ by ring
      simp_rw [hrew]
      rw [integral_const_mul, integral_hfunAlpha_dyadBinAtom hα hu (n + a) n b hb_lt (a : ℤ)]
      have hdiff : ((n + a : ℕ) : ℤ) - (n : ℤ) = (a : ℤ) := by omega
      have hna : (((n + a : ℕ) : ℤ) - (n : ℤ)).natAbs = a := by omega
      have hmin : min (n + a) n = n := Nat.min_eq_right (Nat.le_add_right n a)
      rw [ite_eq_left hdiff.symm, hna, hmin]
      push_cast; ring
    rw [hsum_nB, Complex.ofReal_sum]
    refine sum_subset (range_subset_range.2 (min_le_left _ _)) fun l hl hlnot ↦ ?_
    have hl_ge : uArr.size - 1 ≤ l := by
      have := mem_range.1 hl; rw [mem_range] at hlnot; dsimp only [nB] at hlnot; omega
    unfold normLagBin
    rw [ite_eq_right (by omega), zero_mul, Complex.ofReal_zero]
  have hsum_proj : ∑ n ∈ range N, (∑ l ∈ range K, normLagBin α uArr a n l * v l) ^ 2 =
      ∑ n ∈ range N, ‖∫ y, conj (e n y) * g y ∂(muAlpha α)‖ ^ 2 := by
    refine sum_congr rfl fun n _ ↦ ?_
    rw [hinner_eq n, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  linarith

/-- **Row `ℓ¹` contraction for `normLagBin`**:
`∑_{b < K} |normLagBin α uArr a n b| ≤ 1` for every `α > 0`, valid dyadic mesh `uArr`,
angular order `a`, radial degree `n`, and bin count `K`. -/
theorem sum_abs_normLagBin_le_one {α : ℝ} (hα : 0 < α)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (a n K : ℕ) :
    ∑ b ∈ range K, |normLagBin α uArr a n b| ≤ 1 := by
  have := isProbabilityMeasure_muAlpha hα
  set nB := min K (uArr.size - 1)
  let sgn : ℕ → ℝ := fun b ↦ if 0 ≤ normLagBin α uArr a n b then 1 else -1
  have hsgn_abs : ∀ b, |sgn b| = 1 := fun b ↦ by dsimp only [sgn]; split_ifs <;> norm_num
  have hsgn_mul : ∀ b,
      normLagBin α uArr a n b * sgn b = |normLagBin α uArr a n b| := fun b ↦ by
    dsimp only [sgn]
    split_ifs with h0
    · rw [mul_one, abs_of_nonneg h0]
    · push Not at h0; rw [mul_neg_one, abs_of_neg h0]
  let g : ℂ → ℂ := fun z ↦
    ∑ b ∈ range nB, ((sgn b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) z
  have hgm : Measurable g :=
    Finset.measurable_sum _ fun b _ ↦
      measurable_const.mul (measurable_dyadBinAtom uArr b (a : ℤ))
  have hg1 : ∀ z : ℂ, ‖g z‖ ≤ 1 := fun z ↦ by
    by_cases hex : ∃ b ∈ range nB, dyadBinAtom uArr b (a : ℤ) z ≠ 0
    · obtain ⟨b₀, hb₀, hne₀⟩ := hex
      have hsingle : g z = ((sgn b₀ : ℝ) : ℂ) * dyadBinAtom uArr b₀ (a : ℤ) z := by
        dsimp only [g]
        refine sum_eq_single b₀ (fun b hb hne ↦ ?_) (fun hnot ↦ (hnot hb₀).elim)
        have hb₀_lt : b₀ < uArr.size - 1 :=
          lt_of_lt_of_le (mem_range.1 hb₀) (min_le_right _ _)
        have hb_lt : b < uArr.size - 1 :=
          lt_of_lt_of_le (mem_range.1 hb) (min_le_right _ _)
        rcases dyadBinAtom_disjoint hu hb₀_lt hb_lt (Ne.symm hne) (a : ℤ) (a : ℤ) z
          with h0 | h0
        · exact (hne₀ h0).elim
        · rw [h0, mul_zero]
      rw [hsingle, norm_mul, Complex.norm_real, Real.norm_eq_abs, hsgn_abs, one_mul]
      exact norm_dyadBinAtom_le uArr b₀ (a : ℤ) z
    · push Not at hex
      have hg0 : g z = 0 := sum_eq_zero fun b hb ↦ by rw [hex b hb, mul_zero]
      rw [hg0, norm_zero]; exact zero_le_one
  have hgL : MemLp g 2 (muAlpha α) :=
    MemLp.of_bound hgm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hg1)
  have hinner : ∫ y, conj (hfunAlpha α (n + a, n) y) * g y ∂(muAlpha α) =
      ((∑ b ∈ range K, |normLagBin α uArr a n b| : ℝ) : ℂ) := by
    dsimp only [g]
    simp_rw [mul_sum]
    have hint_b : ∀ b ∈ range nB, Integrable
        (fun y ↦ conj (hfunAlpha α (n + a, n) y) *
          (((sgn b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y)) (muAlpha α) := fun b _ ↦
      (memLp_hfunAlpha hα (n + a, n)).star.integrable_mul
        ((MemLp.of_bound (p := 2) (measurable_dyadBinAtom uArr b (a : ℤ)).aestronglyMeasurable 1
          (Filter.Eventually.of_forall (norm_dyadBinAtom_le uArr b (a : ℤ)))).const_mul _)
    rw [integral_finsetSum (range nB) hint_b]
    have hsum_nB : ∑ b ∈ range nB,
          ∫ y, conj (hfunAlpha α (n + a, n) y) *
            (((sgn b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y) ∂(muAlpha α) =
        ∑ b ∈ range nB, ((|normLagBin α uArr a n b| : ℝ) : ℂ) := by
      refine sum_congr rfl fun b hb ↦ ?_
      have hb_lt : b < uArr.size - 1 := lt_of_lt_of_le (mem_range.1 hb) (min_le_right _ _)
      have hrew : ∀ y, conj (hfunAlpha α (n + a, n) y) *
          (((sgn b : ℝ) : ℂ) * dyadBinAtom uArr b (a : ℤ) y) =
          ((sgn b : ℝ) : ℂ) *
            (conj (hfunAlpha α (n + a, n) y) * dyadBinAtom uArr b (a : ℤ) y) :=
        fun _ ↦ by ring
      simp_rw [hrew]
      rw [integral_const_mul, integral_hfunAlpha_dyadBinAtom hα hu (n + a) n b hb_lt (a : ℤ)]
      have hdiff : ((n + a : ℕ) : ℤ) - (n : ℤ) = (a : ℤ) := by omega
      have hna : (((n + a : ℕ) : ℤ) - (n : ℤ)).natAbs = a := by omega
      have hmin : min (n + a) n = n := Nat.min_eq_right (Nat.le_add_right n a)
      rw [ite_eq_left hdiff.symm, hna, hmin, ← hsgn_mul b]
      push_cast; ring
    rw [hsum_nB, Complex.ofReal_sum]
    refine sum_subset (range_subset_range.2 (min_le_left _ _)) fun l hl hlnot ↦ ?_
    have hl_ge : uArr.size - 1 ≤ l := by
      have := mem_range.1 hl; rw [mem_range] at hlnot; dsimp only [nB] at hlnot; omega
    unfold normLagBin
    rw [ite_eq_right (by omega), abs_zero, Complex.ofReal_zero]
  -- Cauchy–Schwarz on `muAlpha α`: `‖∫ conj(e) * g‖ ^ 2 ≤ ∫ ‖g‖ ^ 2 ≤ 1`
  have horth_1 : ∀ i ∈ ({0} : Finset ℕ), ∀ j ∈ ({0} : Finset ℕ),
      ∫ z, conj (hfunAlpha α (n + a, n) z) * hfunAlpha α (n + a, n) z ∂(muAlpha α) =
        if i = j then 1 else 0 := by
    intro i hi j hj
    rw [mem_singleton.1 hi, mem_singleton.1 hj, ite_eq_left rfl, integral_hfunAlpha_mul hα,
      ite_eq_left rfl]
  obtain ⟨_, hR⟩ := integral_norm_orthProj_sq (S := ({0} : Finset ℕ))
    (e := fun _ ↦ hfunAlpha α (n + a, n)) hgL
    (fun _ _ ↦ memLp_hfunAlpha hα (n + a, n)) horth_1
  simp only [sum_singleton] at hR
  have hR_nn : 0 ≤ ∫ x,
      ‖g x - (∫ y, conj (hfunAlpha α (n + a, n) y) * g y ∂(muAlpha α)) *
        hfunAlpha α (n + a, n) x‖ ^ 2 ∂(muAlpha α) :=
    integral_nonneg fun _ ↦ sq_nonneg _
  have hg_sq1 : ∫ x, ‖g x‖ ^ 2 ∂(muAlpha α) ≤ 1 := by
    calc ∫ x, ‖g x‖ ^ 2 ∂(muAlpha α)
        ≤ ∫ _x, (1 : ℝ) ^ 2 ∂(muAlpha α) :=
          integral_mono (hgL.integrable_norm_pow (by norm_num)) (integrable_const _)
            fun x ↦ pow_le_pow_left₀ (norm_nonneg _) (hg1 x) 2
      _ = 1 := by simp
  have hsq_le1 : (∑ b ∈ range K, |normLagBin α uArr a n b|) ^ 2 ≤ 1 := by
    have hnorm_sq : ‖∫ y, conj (hfunAlpha α (n + a, n) y) * g y ∂(muAlpha α)‖ ^ 2 =
        (∑ b ∈ range K, |normLagBin α uArr a n b|) ^ 2 := by
      rw [hinner, Complex.norm_real, Real.norm_of_nonneg (sum_nonneg fun _ _ ↦ abs_nonneg _)]
    linarith
  exact (sq_le_one_iff₀ (sum_nonneg fun _ _ ↦ abs_nonneg _)).1 hsq_le1

/-! ### 3. Weighted 2D Wick overlaps and exact bridge to `SymmetricPower` -/

lemma dyadBinAtom_of_lt_six {uArr lut : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (hlut : binLUT256OK uArr lut = true) {z : ℂ} (hz0 : z ≠ 0) (hz6 : ‖z‖ < 6)
    {b : ℕ} (_hb : b < uArr.size - 1) (m : ℤ) :
    dyadBinAtom uArr b m z = if b = dyadBin256 lut z then ph z ^ m else 0 := by
  unfold dyadBinAtom
  rw [ite_eq_right hz0]
  obtain ⟨_, hmem0⟩ := dyadBin256_spec hu hlut hz6
  obtain ⟨_, _, _, hmono⟩ := dyadEdges256_strictMono hu
  set b0 := dyadBin256 lut z
  by_cases hbb : b = b0
  · subst hbb
    rw [ite_eq_left rfl, Set.indicator_of_mem hmem0, one_mul]
  · rw [ite_eq_right hbb, Set.indicator_of_notMem, zero_mul]
    intro hmem
    rcases lt_trichotomy b b0 with hlt | rfl | hgt
    · have hle_u : uArr.getD (b + 1) 0 ≤ uArr.getD b0 0 := by
        rcases Nat.eq_or_lt_of_le (show b + 1 ≤ b0 by omega) with heq | hlt'
        · rw [heq]
        · exact (hmono hlt' (by omega)).le
      have hleR : (uArr.getD (b + 1) 0 : ℝ) ≤ (uArr.getD b0 0 : ℝ) := by exact_mod_cast hle_u
      linarith [hmem.2, hmem0.1]
    · exact hbb rfl
    · have hle_u : uArr.getD (b0 + 1) 0 ≤ uArr.getD b 0 := by
        rcases Nat.eq_or_lt_of_le (show b0 + 1 ≤ b by omega) with heq | hlt'
        · rw [heq]
        · exact (hmono hlt' (by omega)).le
      have hleR : (uArr.getD (b0 + 1) 0 : ℝ) ≤ (uArr.getD b 0 : ℝ) := by exact_mod_cast hle_u
      linarith [hmem.1, hmem0.2]

lemma dyadBinAtom_eq_zero_of_ge_six {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b : ℕ} (hb : b < uArr.size - 1) {z : ℂ} (hz : 6 ≤ ‖z‖) (m : ℤ) :
    dyadBinAtom uArr b m z = 0 := by
  unfold dyadBinAtom
  split_ifs with h0
  · simp
  · have hnot : ‖z‖ ∉
        Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256) := fun hm ↦ by
      have hub := dyadEdges256_le_1536 hu (show b + 1 < uArr.size by omega)
      have hubR : (uArr.getD (b + 1) 0 : ℝ) ≤ 1536 := by exact_mod_cast hub
      linarith [hm.2]
    rw [Set.indicator_of_notMem hnot, zero_mul]

/-- Atom decomposition of `scaledWideCellFn`. -/
lemma scaledWideCellFn_eq_sum_atoms (shExtra : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) (u : ℂ × ℂ) :
    let n1B := u1.size - 1
    let n2B := u2.size - 1
    scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u =
      ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          (dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1 *
            dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2) := by
  dsimp only
  unfold scaledWideCellFn wideCellFn
  split_ifs with h
  · rw [zero_div]
    symm
    refine sum_eq_zero fun k _ ↦ sum_eq_zero fun b1 hb1 ↦ sum_eq_zero fun b2 hb2 ↦ ?_
    rcases h with h1 | h2 | h3 | h4
    · simp [dyadBinAtom, h1]
    · simp [dyadBinAtom, h2]
    · rw [dyadBinAtom_eq_zero_of_ge_six hu1 (mem_range.1 hb1) h3]; simp
    · rw [dyadBinAtom_eq_zero_of_ge_six hu2 (mem_range.1 hb2) h4]; simp
  · push Not at h
    obtain ⟨hz1, hz2, hlt1, hlt2⟩ := h
    have hb1_lt := (dyadBin256_spec hu1 hlut1 hlt1).1
    have hb2_lt := (dyadBin256_spec hu2 hlut2 hlt2).1
    have hunit : ∀ {z : ℂ}, z ≠ 0 → ph z ≠ 0 ∧ conj (ph z) = (ph z)⁻¹ :=
      fun {z} hz ↦ by
      have hn : ‖ph z‖ = 1 := by
        rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
          div_self (norm_ne_zero_iff.2 hz)]
      have hne : ph z ≠ 0 := fun h0 ↦ by simp [h0] at hn
      refine ⟨hne, eq_inv_of_mul_eq_one_left ?_⟩
      rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hn]; simp
    obtain ⟨hu1_ne, hc1⟩ := hunit hz1
    obtain ⟨hu2_ne, hc2⟩ := hunit hz2
    dsimp only
    rw [mul_sum, sum_div]
    refine sum_congr rfl fun k _ ↦ ?_
    set n1B := u1.size - 1
    set n2B := u2.size - 1
    have hinner : ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          (dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1 *
            dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2) =
        (wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          (ph u.1 ^ ((k : ℤ) - (mCenter : ℤ)) *
            ph u.2 ^ (1 - ((k : ℤ) - (mCenter : ℤ)))) := by
      rw [sum_eq_single (dyadBin256 lut1 u.1)]
      · rw [sum_eq_single (dyadBin256 lut2 u.2)]
        · simp [dyadBinAtom_of_lt_six hu1 hlut1 hz1 hlt1 hb1_lt,
            dyadBinAtom_of_lt_six hu2 hlut2 hz2 hlt2 hb2_lt, wideCellIdx]
        · intro b2 hb2 hb2ne
          simp [dyadBinAtom_of_lt_six hu2 hlut2 hz2 hlt2 (mem_range.1 hb2), hb2ne]
        · intro hmem; exact (hmem (mem_range.2 hb2_lt)).elim
      · intro b1 hb1 hb1ne
        refine sum_eq_zero fun b2 _ ↦ ?_
        simp [dyadBinAtom_of_lt_six hu1 hlut1 hz1 hlt1 (mem_range.1 hb1), hb1ne]
      · intro hmem; exact (hmem (mem_range.2 hb1_lt)).elim
    rw [hinner]
    have hph_zpow : ph u.2 * conj (ph u.1 * conj (ph u.2)) ^ mCenter *
        (ph u.1 * conj (ph u.2)) ^ k =
        ph u.1 ^ ((k : ℤ) - (mCenter : ℤ)) * ph u.2 ^ (1 - ((k : ℤ) - (mCenter : ℤ))) := by
      set x₁ := ph u.1
      set x₂ := ph u.2
      rw [map_mul, Complex.conj_conj, hc1, mul_pow, mul_pow, inv_pow, hc2, inv_pow,
        ← zpow_natCast x₁ mCenter, ← zpow_neg, ← zpow_natCast x₂ mCenter,
        ← zpow_natCast x₁ k, ← zpow_natCast x₂ k, ← zpow_neg]
      calc x₂ * (x₁ ^ (-(mCenter : ℤ)) * x₂ ^ (mCenter : ℤ)) *
              (x₁ ^ (k : ℤ) * x₂ ^ (-(k : ℤ)))
          = (x₁ ^ (-(mCenter : ℤ)) * x₁ ^ (k : ℤ)) *
              ((x₂ ^ (1 : ℤ) * x₂ ^ (mCenter : ℤ)) * x₂ ^ (-(k : ℤ))) := by
            rw [zpow_one]; ring
        _ = x₁ ^ ((k : ℤ) - (mCenter : ℤ)) * x₂ ^ (1 - ((k : ℤ) - (mCenter : ℤ))) := by
            rw [← zpow_add₀ hu1_ne, ← zpow_add₀ hu2_ne, ← zpow_add₀ hu2_ne]
            congr 2 <;> ring
    calc ph u.2 * conj (ph u.1 * conj (ph u.2)) ^ mCenter *
          (wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) *
            (ph u.1 * conj (ph u.2)) ^ k) / (((2 : ℝ) ^ shExtra : ℝ) : ℂ)
        = (wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          (ph u.2 * conj (ph u.1 * conj (ph u.2)) ^ mCenter *
            (ph u.1 * conj (ph u.2)) ^ k) := by ring
      _ = _ := by rw [hph_zpow]

/-- Exact cell-matrix slice `(getWideCoeff nCells arr idxM (n2B * b1 + b2)) / 2 ^ (24 + shExtra)`
padded with `0` outside `b1 < n1B ∧ b2 < n2B`. -/
def cellSliceReal (shExtra n1B n2B : ℕ) (arr : Array Int) (idxM b1 b2 : ℕ) : ℝ :=
  if b1 < n1B ∧ b2 < n2B then
    (getWideCoeff (n1B * n2B) arr idxM (n2B * b1 + b2) : ℝ) / ((2 : ℝ) ^ (24 + shExtra))
  else 0

/-- **Exact 2D weighted-Wick overlap formula for `scaledWideCellFn`** on `muAlpha2 α₁ α₂`
(`α₁ > 0`, `α₂ > 0`), bridging directly to `exactMode` of `SymmetricPower.lean` for
`u1.size - 1 ≤ 160`, `u2.size - 1 ≤ 160`, and `min i.1.1 i.1.2 + min i.2.1 i.2.2 < N`. -/
theorem coeffAlpha2_scaledWideCellFn {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra N : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_160 : u1.size - 1 ≤ 160) (hu2_160 : u2.size - 1 ≤ 160)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) (i : Idx2)
    (hpq : min i.1.1 i.1.2 + min i.2.1 i.2.2 < N) :
    coeffAlpha2 α₁ α₂
        (scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr) i =
      if i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1 then
        let mSigned : ℤ := (i.1.1 : ℤ) - i.1.2
        if -(mCenter : ℤ) ≤ mSigned ∧ mSigned < (nModes : ℤ) - (mCenter : ℤ) then
          let idxM := (mSigned + (mCenter : ℤ)).toNat
          let a := mSigned.natAbs
          let b := (1 - mSigned).natAbs
          let p := min i.1.1 i.1.2
          let q := min i.2.1 i.2.2
          ((exactMode N (normLagBin α₁ u1 a)
              (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) creArr idxM)
              (normLagBin α₂ u2 b) p q : ℝ) : ℂ) +
            ((exactMode N (normLagBin α₁ u1 a)
              (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) cimArr idxM)
              (normLagBin α₂ u2 b) p q : ℝ) : ℂ) * Complex.I
        else 0
      else 0 := by
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  set n1B := u1.size - 1
  set n2B := u2.size - 1
  unfold coeffAlpha2
  have hpt : ∀ u : ℂ × ℂ,
      conj (hfunAlpha2 α₁ α₂ i u) *
          scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u =
        ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
          (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
            ((conj (hfunAlpha α₁ i.1 u.1) *
                dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
              (conj (hfunAlpha α₂ i.2 u.2) *
                dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)) := fun u ↦ by
    rw [scaledWideCellFn_eq_sum_atoms shExtra hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr u,
      hfunAlpha2, map_mul, mul_sum]
    refine sum_congr rfl fun k _ ↦ ?_
    rw [mul_sum]
    refine sum_congr rfl fun b1 _ ↦ ?_
    rw [mul_sum]
    exact sum_congr rfl fun b2 _ ↦ by ring
  simp_rw [hpt]
  have hint_term : ∀ k : ℕ, ∀ b1 ∈ range n1B, ∀ b2 ∈ range n2B,
      Integrable (fun u : ℂ × ℂ ↦
        (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          ((conj (hfunAlpha α₁ i.1 u.1) * dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
            (conj (hfunAlpha α₂ i.2 u.2) *
              dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)))
        (muAlpha2 α₁ α₂) := by
    intro k b1 _ b2 _
    have hi1 : Integrable
        (fun z₁ ↦ conj (hfunAlpha α₁ i.1 z₁) *
          dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁)
        (muAlpha α₁) :=
      (memLp_hfunAlpha hα₁ i.1).star.integrable_mul
        (MemLp.of_bound (p := 2)
          (measurable_dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ))).aestronglyMeasurable 1
          (Filter.Eventually.of_forall (norm_dyadBinAtom_le u1 b1 ((k : ℤ) - (mCenter : ℤ)))))
    have hi2 : Integrable
        (fun z₂ ↦ conj (hfunAlpha α₂ i.2 z₂) *
          dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂)
        (muAlpha α₂) :=
      (memLp_hfunAlpha hα₂ i.2).star.integrable_mul
        (MemLp.of_bound (p := 2)
          (measurable_dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ)))).aestronglyMeasurable 1
          (Filter.Eventually.of_forall
            (norm_dyadBinAtom_le u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))))))
    exact (hi1.mul_prod hi2).const_mul _
  rw [integral_finsetSum _ fun k _ ↦ integrable_finsetSum _ fun b1 hb1 ↦
    integrable_finsetSum _ fun b2 hb2 ↦ hint_term k b1 hb1 b2 hb2]
  have hk_eval : ∀ k ∈ range nModes,
      (∫ u, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          ((conj (hfunAlpha α₁ i.1 u.1) * dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
            (conj (hfunAlpha α₂ i.2 u.2) *
              dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2))
        ∂(muAlpha2 α₁ α₂)) =
      if (k : ℤ) - (mCenter : ℤ) = (i.1.1 : ℤ) - i.1.2 ∧
          1 - ((k : ℤ) - (mCenter : ℤ)) = (i.2.1 : ℤ) - i.2.2 then
        let a := ((k : ℤ) - (mCenter : ℤ)).natAbs
        let b := (1 - ((k : ℤ) - (mCenter : ℤ))).natAbs
        ((exactMode N (normLagBin α₁ u1 a) (cellSliceReal shExtra n1B n2B creArr k)
            (normLagBin α₂ u2 b) (min i.1.1 i.1.2) (min i.2.1 i.2.2) : ℝ) : ℂ) +
          ((exactMode N (normLagBin α₁ u1 a) (cellSliceReal shExtra n1B n2B cimArr k)
            (normLagBin α₂ u2 b) (min i.1.1 i.1.2) (min i.2.1 i.2.2) : ℝ) : ℂ) *
            Complex.I
      else 0 := by
    intro k _
    rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
      hint_term k b1 hb1 b2 hb2]
    have hb_eval : ∀ b1 ∈ range n1B,
        (∫ u, ∑ b2 ∈ range n2B,
          (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
            ((conj (hfunAlpha α₁ i.1 u.1) *
                dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
              (conj (hfunAlpha α₂ i.2 u.2) *
                dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2))
          ∂(muAlpha2 α₁ α₂)) =
        ∑ b2 ∈ range n2B,
          (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
            ((∫ z₁, conj (hfunAlpha α₁ i.1 z₁) *
                dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁ ∂(muAlpha α₁)) *
              (∫ z₂, conj (hfunAlpha α₂ i.2 z₂) *
                dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂
                  ∂(muAlpha α₂))) := by
      intro b1 hb1
      rw [integral_finsetSum _ fun b2 hb2 ↦ hint_term k b1 hb1 b2 hb2]
      refine sum_congr rfl fun b2 _ ↦ ?_
      rw [integral_const_mul, muAlpha2,
        integral_prod_mul
          (fun z₁ ↦ conj (hfunAlpha α₁ i.1 z₁) *
            dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁)
          (fun z₂ ↦ conj (hfunAlpha α₂ i.2 z₂) *
            dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂)]
    rw [sum_congr rfl hb_eval]
    by_cases hcond : (k : ℤ) - (mCenter : ℤ) = (i.1.1 : ℤ) - i.1.2 ∧
        1 - ((k : ℤ) - (mCenter : ℤ)) = (i.2.1 : ℤ) - i.2.2
    · rw [ite_eq_left hcond]
      dsimp only
      set a := ((k : ℤ) - (mCenter : ℤ)).natAbs
      set b := (1 - ((k : ℤ) - (mCenter : ℤ))).natAbs
      set p := min i.1.1 i.1.2
      set q := min i.2.1 i.2.2
      -- Extend `range n1B` and `range n2B` to `range 160`
      have hpad : ∀ arr : Array Int,
          exactMode N (normLagBin α₁ u1 a) (cellSliceReal shExtra n1B n2B arr k)
              (normLagBin α₂ u2 b) p q =
            ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
              normLagBin α₁ u1 a p b1 *
                ((getWideCoeff (n1B * n2B) arr k (n2B * b1 + b2) : ℝ) /
                  ((2 : ℝ) ^ (24 + shExtra))) *
                normLagBin α₂ u2 b q b2 := fun arr ↦ by
        unfold exactMode cellSliceReal
        rw [ite_eq_left hpq]
        simp_rw [sum_mul]
        rw [sum_comm]
        symm
        refine (sum_congr rfl fun b1 hb1 ↦ ?_).trans
          (sum_subset (range_subset_range.2 hu1_160) fun b1 _ hb1not ↦ ?_)
        · have hb1_lt : b1 < n1B := mem_range.1 hb1
          refine (sum_congr rfl fun b2 hb2 ↦ ?_).trans
            (sum_subset (range_subset_range.2 hu2_160) fun b2 _ hb2not ↦ ?_)
          · rw [ite_eq_left ⟨hb1_lt, mem_range.1 hb2⟩]
          · rw [mem_range] at hb2not
            rw [ite_eq_right (fun h ↦ hb2not h.2), mul_zero, zero_mul]
        · rw [mem_range] at hb1not
          exact sum_eq_zero fun b2 _ ↦ by
            rw [ite_eq_right (fun h ↦ hb1not h.1), mul_zero, zero_mul]
      rw [hpad creArr, hpad cimArr, Complex.ofReal_sum, Complex.ofReal_sum, sum_mul,
        ← sum_add_distrib]
      refine sum_congr rfl fun b1 hb1 ↦ ?_
      rw [Complex.ofReal_sum, Complex.ofReal_sum, sum_mul, ← sum_add_distrib]
      refine sum_congr rfl fun b2 hb2 ↦ ?_
      rw [integral_hfunAlpha_dyadBinAtom hα₁ hu1 i.1.1 i.1.2 b1 (mem_range.1 hb1),
        ite_eq_left hcond.1,
        integral_hfunAlpha_dyadBinAtom hα₂ hu2 i.2.1 i.2.2 b2 (mem_range.1 hb2),
        ite_eq_left hcond.2,
        show ((i.1.1 : ℤ) - i.1.2).natAbs = a by dsimp [a]; rw [hcond.1],
        show ((i.2.1 : ℤ) - i.2.2).natAbs = b by dsimp [b]; rw [hcond.2]]
      unfold wideCoeffC
      rw [pow_add (2 : ℝ) 24 shExtra]
      have h24 : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
      have hsh : (((2 : ℝ) ^ shExtra : ℝ) : ℂ) ≠ 0 :=
        Complex.ofReal_ne_zero.2 (by positivity)
      push_cast
      field_simp [h24, hsh]
      ring
    · rw [ite_eq_right hcond]
      refine sum_eq_zero fun b1 hb1 ↦ sum_eq_zero fun b2 hb2 ↦ ?_
      rw [integral_hfunAlpha_dyadBinAtom hα₁ hu1 i.1.1 i.1.2 b1 (mem_range.1 hb1),
        integral_hfunAlpha_dyadBinAtom hα₂ hu2 i.2.1 i.2.2 b2 (mem_range.1 hb2)]
      by_cases h1 : (k : ℤ) - (mCenter : ℤ) = (i.1.1 : ℤ) - i.1.2
      · have h2 : ¬(1 - ((k : ℤ) - (mCenter : ℤ)) = (i.2.1 : ℤ) - i.2.2) :=
          fun h2 ↦ hcond ⟨h1, h2⟩
        rw [ite_eq_right h2, mul_zero, mul_zero]
      · rw [ite_eq_right h1, zero_mul, mul_zero]
  rw [sum_congr rfl hk_eval]
  split_ifs with hch hrange
  · set mSigned : ℤ := (i.1.1 : ℤ) - i.1.2
    set idxM := (mSigned + (mCenter : ℤ)).toNat
    have hidxM_lt : idxM < nModes := by omega
    rw [sum_eq_single idxM]
    · have hc1 : (idxM : ℤ) - (mCenter : ℤ) = mSigned := by omega
      have hc2 : 1 - ((idxM : ℤ) - (mCenter : ℤ)) = (i.2.1 : ℤ) - i.2.2 := by omega
      rw [ite_eq_left ⟨hc1, hc2⟩]
      dsimp only
      rw [hc1]
    · intro k _ hkne
      exact ite_eq_right fun ⟨h1, _⟩ ↦ hkne (by omega)
    · intro hnot; exact (hnot (mem_range.2 hidxM_lt)).elim
  · refine sum_eq_zero fun k hk ↦ ite_eq_right fun ⟨h1, _⟩ ↦ hrange ?_
    have := mem_range.1 hk; omega
  · refine sum_eq_zero fun k _ ↦ ite_eq_right fun ⟨h1, h2⟩ ↦ hch ?_
    omega

/-- Charge-one 2D Hermite basis index for angular slot `idxM` (centered at `mCenter`) and radial
degrees `(p, q)`. -/
def wideIdxOf (mCenter idxM p q : ℕ) : Idx2 :=
  let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  let a := mSigned.natAbs
  let b := (1 - mSigned).natAbs
  (if 0 ≤ mSigned then (p + a, p) else (p, p + a),
   if mSigned ≤ 1 then (q + b, q) else (q, q + b))

lemma wideIdxOf_props (mCenter idxM p q : ℕ) :
    let i := wideIdxOf mCenter idxM p q
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1 ∧
      (i.1.1 : ℤ) - i.1.2 = mSigned ∧
      min i.1.1 i.1.2 = p ∧
      min i.2.1 i.2.2 = q ∧
      bideg i = (2 * p + mSigned.natAbs, 2 * q + (1 - mSigned).natAbs) := by
  dsimp only [wideIdxOf, bideg]
  split_ifs <;> refine ⟨by omega, by omega, by omega, by omega, ?_⟩ <;> ext <;> simp <;> omega

lemma wideIdxOf_inj (mCenter : ℕ) :
    Function.Injective (fun t : ℕ × ℕ × ℕ ↦ wideIdxOf mCenter t.1 t.2.1 t.2.2) := by
  intro ⟨m₁, p₁, q₁⟩ ⟨m₂, p₂, q₂⟩ heq
  have pr1 := wideIdxOf_props mCenter m₁ p₁ q₁
  have pr2 := wideIdxOf_props mCenter m₂ p₂ q₂
  dsimp only at pr1 pr2 heq
  rw [heq] at pr1
  have hm : (m₁ : ℤ) - (mCenter : ℤ) = (m₂ : ℤ) - (mCenter : ℤ) :=
    pr1.2.1.symm.trans pr2.2.1
  have hp : p₁ = p₂ := pr1.2.2.1.symm.trans pr2.2.2.1
  have hq : q₁ = q₂ := pr1.2.2.2.1.symm.trans pr2.2.2.2.1
  exact Prod.ext (by omega) (Prod.ext hp hq)

/-- **Parseval total mode Frobenius bound (`≤ 1`)** on `muAlpha2 α₁ α₂` for
`scaledWideCellFn`:
whenever `‖F u‖ ≤ 1`, the sum over all `idxM < nModes` of
`frobSq N N (re_true idxM) + frobSq N N (im_true idxM)` is at most `1` (proving `hM_norm` of
`quartic_energy_l1_err_le` and `hnorm` of `refl_head_total_l1_err_le` at `α₁ = α₂ = 1`). -/
theorem sum_frobSq_exactMode_scaledWideCellFn_le_one
    {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra N : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_160 : u1.size - 1 ≤ 160) (hu2_160 : u2.size - 1 ≤ 160)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int)
    (hF1 : ∀ u,
      ‖scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u‖ ≤ 1) :
    let re_true := fun (idxM : ℕ) ↦
      let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
      exactMode N (normLagBin α₁ u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) creArr idxM)
        (normLagBin α₂ u2 (1 - mSigned).natAbs)
    let im_true := fun (idxM : ℕ) ↦
      let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
      exactMode N (normLagBin α₁ u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) cimArr idxM)
        (normLagBin α₂ u2 (1 - mSigned).natAbs)
    ∑ idxM ∈ range nModes, (frobSq N N (re_true idxM) + frobSq N N (im_true idxM)) ≤ 1 := by
  intro re_true im_true
  have := isProbabilityMeasure_muAlpha2 hα₁ hα₂
  set F := scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
  have hFm : Measurable F :=
    measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
  have hFL : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  let T_dom : Finset (ℕ × ℕ × ℕ) := range nModes ×ˢ (range N ×ˢ range N)
  let φ : ℕ × ℕ × ℕ → Idx2 := fun t ↦ wideIdxOf mCenter t.1 t.2.1 t.2.2
  let S_idx : Finset Idx2 := T_dom.image φ
  have horth : ∀ i ∈ S_idx, ∀ j ∈ S_idx,
      ∫ u, conj (hfunAlpha2 α₁ α₂ i u) * hfunAlpha2 α₁ α₂ j u
          ∂(muAlpha2 α₁ α₂) =
        if i = j then 1 else 0 :=
    fun i _ j _ ↦ integral_hfunAlpha2_mul hα₁ hα₂ i j
  obtain ⟨_, hR⟩ := integral_norm_orthProj_sq (S := S_idx) (e := hfunAlpha2 α₁ α₂) hFL
    (fun i _ ↦ memLp_hfunAlpha2 hα₁ hα₂ i) horth
  have hR_nn : 0 ≤ ∫ x,
      ‖F x - ∑ i ∈ S_idx,
        (∫ y, conj (hfunAlpha2 α₁ α₂ i y) * F y ∂(muAlpha2 α₁ α₂)) *
          hfunAlpha2 α₁ α₂ i x‖ ^ 2
      ∂(muAlpha2 α₁ α₂) := integral_nonneg fun _ ↦ sq_nonneg _
  have hF_sq1 : ∫ x, ‖F x‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤ 1 := by
    calc ∫ x, ‖F x‖ ^ 2 ∂(muAlpha2 α₁ α₂)
        ≤ ∫ _x, (1 : ℝ) ^ 2 ∂(muAlpha2 α₁ α₂) :=
          integral_mono (hFL.integrable_norm_pow (by norm_num)) (integrable_const _)
            fun x ↦ pow_le_pow_left₀ (norm_nonneg _) (hF1 x) 2
      _ = 1 := by simp
  have hsum_S_le : ∑ i ∈ S_idx, ‖coeffAlpha2 α₁ α₂ F i‖ ^ 2 ≤ 1 := by
    change ∑ i ∈ S_idx,
      ‖∫ y, conj (hfunAlpha2 α₁ α₂ i y) * F y ∂(muAlpha2 α₁ α₂)‖ ^ 2 ≤ 1
    linarith
  have hdom_eq : ∑ i ∈ S_idx, ‖coeffAlpha2 α₁ α₂ F i‖ ^ 2 =
      ∑ idxM ∈ range nModes, ∑ p ∈ range N, ∑ q ∈ range N,
        ‖coeffAlpha2 α₁ α₂ F (wideIdxOf mCenter idxM p q)‖ ^ 2 := by
    dsimp only [S_idx, T_dom]
    rw [sum_image (fun x _ y _ h ↦ wideIdxOf_inj mCenter h)]
    simp_rw [sum_product]
  rw [hdom_eq] at hsum_S_le
  refine (sum_le_sum fun idxM hM ↦ ?_).trans hsum_S_le
  have hM_lt : idxM < nModes := mem_range.1 hM
  unfold frobSq
  rw [← sum_add_distrib]
  refine sum_le_sum fun p _ ↦ ?_
  rw [← sum_add_distrib]
  refine sum_le_sum fun q _ ↦ ?_
  by_cases hpq : p + q < N
  · obtain ⟨hch, hm, hp_min, hq_min, _⟩ := wideIdxOf_props mCenter idxM p q
    have hpq_idx : min (wideIdxOf mCenter idxM p q).1.1 (wideIdxOf mCenter idxM p q).1.2 +
        min (wideIdxOf mCenter idxM p q).2.1 (wideIdxOf mCenter idxM p q).2.2 < N := by
      rwa [hp_min, hq_min]
    rw [coeffAlpha2_scaledWideCellFn hα₁ hα₂ shExtra N hu1 hu2 hlut1 hlut2 hu1_160 hu2_160
      nModes mCenter creArr cimArr (wideIdxOf mCenter idxM p q) hpq_idx,
      ite_eq_left hch]
    dsimp only
    rw [hm, ite_eq_left ⟨by omega, by omega⟩,
      show (((idxM : ℤ) - (mCenter : ℤ) + (mCenter : ℤ)).toNat) = idxM by omega,
      hp_min, hq_min, ← Complex.normSq_eq_norm_sq]
    have hns : ∀ x y : ℝ, Complex.normSq ((x : ℂ) + (y : ℂ) * Complex.I) = x ^ 2 + y ^ 2 :=
      fun x y ↦ by simp [Complex.normSq_apply, sq]
    exact le_of_eq (hns (re_true idxM p q) (im_true idxM p q)).symm
  · have hre0 : re_true idxM p q = 0 := by
      dsimp only [re_true]; unfold exactMode; exact ite_eq_right hpq
    have him0 : im_true idxM p q = 0 := by
      dsimp only [im_true]; unfold exactMode; exact ite_eq_right hpq
    rw [hre0, him0, zero_pow (by norm_num), add_zero]
    exact sq_nonneg _

lemma coeffAlpha2_one_one_eq_inner {F : ℂ × ℂ → ℂ} (hFL : MemLp F 2 mu2) (i : Idx2) :
    coeffAlpha2 1 1 F i = ⟪hvec2 i, hFL.toLp F⟫_ℂ := by
  rw [inner_hvec2_left]
  unfold coeffAlpha2 muAlpha2
  rw [muAlpha_one]
  change (∫ u, conj (hfunAlpha2 1 1 i u) * F u ∂mu2) =
    (nrm2 i : ℂ) * ∫ u, conj (H2 i u) * (hFL.toLp F) u ∂mu2
  have hae : (∫ u, conj (H2 i u) * (hFL.toLp F) u ∂mu2) =
      ∫ u, conj (H2 i u) * F u ∂mu2 := by
    refine integral_congr_ae ?_
    filter_upwards [hFL.coeFn_toLp] with u hu; rw [hu]
  rw [hae, ← integral_const_mul]
  refine integral_congr_ae (Filter.Eventually.of_forall fun u ↦ ?_)
  simp only [hfunAlpha2, hfunAlpha, Real.sqrt_one, scaleC_one, hfun, H2, nrm2, fac2, nrm,
    map_mul, Complex.conj_ofReal]
  rw [Nat.cast_mul (i.1.1.factorial * i.1.2.factorial) (i.2.1.factorial * i.2.2.factorial),
    Real.sqrt_mul (Nat.cast_nonneg _), mul_inv]
  push_cast; ring

/-- **Exact smoothed quartic bidegree energy bridge** (`ChaosRealise` → `SymmetricPower`):
for any 33-mode real (`cimArr = #[]`) dyadic cell map
`F = scaledWideCellFn shExtra u1 u2 lut1 lut2 33 15 creArr #[]` with `‖F u‖ ≤ 1`, smoothing
angles `ct² + st² = 1`, `se² + ce² = 1`, grade `k < N`, and `v < min (2 * k + 2) (N - k)`,
`energy G_smooth (2 * k + 1 - v, v)` equals the grade-antidiagonal squared sum of
`exactQuarticRot N ct st (exactQuarticWick M_true se)`. -/
theorem smoothed_quartic_energy_eq_exactQuarticRot
    {ct st se ce : ℝ} (hcs : ct ^ 2 + st ^ 2 = 1) (hse : se ^ 2 + ce ^ 2 = 1)
    (shExtra N : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_160 : u1.size - 1 ≤ 160) (hu2_160 : u2.size - 1 ≤ 160)
    (creArr : Array Int)
    (hF1 : ∀ u, ‖scaledWideCellFn shExtra u1 u2 lut1 lut2 33 15 creArr #[] u‖ ≤ 1)
    {k v : ℕ} (hk : k < N) (hv : v < min (2 * k + 2) (N - k)) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 33 15 creArr #[]
    let hGsm : MemLp (smoothMap ct st se ce F) 2 mu2 :=
      memLp_smoothMap ct st se ce
        (measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 33 15 creArr #[]) hF1
    let M_true := fun (m : ℕ) ↦
      let mSigned : ℤ := (m : ℤ) - 15
      exactMode N (normLagBin 1 u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) creArr m)
        (normLagBin 1 u2 (1 - mSigned).natAbs)
    let Z_true := exactQuarticRot N ct st (exactQuarticWick M_true se)
    energy (hGsm.toLp (smoothMap ct st se ce F)) (2 * k + 1 - v, v) =
      ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
        if p₂ + q₂ = v then Z_true k p₂ q₂ ^ 2 else 0 := by
  intro F hGsm M_true Z_true
  have hFm : Measurable F :=
    measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 33 15 creArr #[]
  have hFL : MemLp F 2 mu2 :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  set d₁ := 2 * k + 1 - v
  set G := hGsm.toLp (smoothMap ct st se ce F)
  rw [energy_eq_sum_bidegFinset G (d₁, v)]
  -- Bijection between charge-1 indices in `bidegFinset (d₁, v)` and `p₂ + q₂ = v`
  let P2Set : Finset (ℕ × ℕ) :=
    (range (k + 2) ×ˢ range (k + 1)).filter fun pq ↦ pq.1 + pq.2 = v
  let ι : ℕ × ℕ → Idx2 := fun pq ↦ ((k + 1 - pq.1, k - pq.2), (pq.1, pq.2))
  have hι_mem : ∀ pq ∈ P2Set, ι pq ∈ bidegFinset (d₁, v) := by
    intro ⟨p₂, q₂⟩ hpq
    simp only [P2Set, mem_filter, mem_product, mem_range] at hpq
    rw [mem_bidegFinset]
    simp only [ι, bideg, Prod.ext_iff, d₁]
    omega
  have hι_inj : Set.InjOn ι (P2Set : Set (ℕ × ℕ)) := by
    intro ⟨a1, a2⟩ _ ⟨b1, b2⟩ _ h
    simp only [ι, Prod.mk.injEq] at h
    exact Prod.ext h.2.1 h.2.2
  have hzero_out : ∀ i ∈ bidegFinset (d₁, v), i ∉ P2Set.image ι →
      ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 = 0 := by
    intro i hi hnot
    have hbi := mem_bidegFinset.1 hi
    by_cases hch : i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1
    · exfalso
      apply hnot
      rw [mem_image]
      refine ⟨(i.2.1, i.2.2), ?_, ?_⟩
      · simp only [P2Set, mem_filter, mem_product, mem_range]
        simp only [bideg, Prod.ext_iff, d₁] at hbi
        omega
      · simp only [ι]
        simp only [bideg, Prod.ext_iff, d₁] at hbi
        ext <;> simp <;> omega
    · rw [inner_hvec2_left]
      have hint : ∫ u, conj (H2 i u) * G u ∂mu2 =
          ∫ u, conj (H2 i u) * smoothMap ct st se ce F u ∂mu2 := by
        refine integral_congr_ae ?_
        filter_upwards [hGsm.coeFn_toLp] with u hu; rw [hu]
      rw [hint, integral_H2_charge_one hGsm
        (fun c x hc ↦ smoothMap_rot2 ct st se ce
          (fun c' y hc' ↦ scaledWideCellFn_rot2 shExtra u1 u2 lut1 lut2 33 15 creArr #[] hc' y)
          hc x) hch]
      simp
  rw [← sum_subset (image_subset_iff.2 hι_mem) hzero_out, sum_image hι_inj]
  have hsum_P2 : ∑ pq ∈ P2Set, ‖⟪hvec2 (ι pq), G⟫_ℂ‖ ^ 2 =
      ∑ pq ∈ P2Set, Z_true k pq.1 pq.2 ^ 2 := by
    refine sum_congr rfl fun ⟨p₂, q₂⟩ hpq ↦ ?_
    simp only [P2Set, mem_filter, mem_product, mem_range] at hpq
    obtain ⟨⟨hp₂_lt, hq₂_lt⟩, hpq_eq⟩ := hpq
    have hp₂_le : p₂ ≤ k + 1 := Nat.lt_succ_iff.1 hp₂_lt
    have hq₂_le : q₂ ≤ k := Nat.lt_succ_iff.1 hq₂_lt
    have hk_pq : k + p₂ + q₂ < N := by omega
    set p₁ := k + 1 - p₂
    set q₁ := k - q₂
    have hp_sum : p₁ + p₂ = k + 1 := by omega
    have hq_sum : q₁ + q₂ = k := by omega
    -- Compute `⟪hvec2 ((p₁, q₁), (p₂, q₂)), G⟫_ℂ = (Z_true k p₂ q₂ : ℂ)`
    suffices hinner_eq :
        ⟪hvec2 ((p₁, q₁), (p₂, q₂)), G⟫_ℂ = ((Z_true k p₂ q₂ : ℝ) : ℂ) by
      change ‖⟪hvec2 ((p₁, q₁), (p₂, q₂)), G⟫_ℂ‖ ^ 2 = Z_true k p₂ q₂ ^ 2
      rw [hinner_eq, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    rw [inner_hvec2_left]
    have hint : ∫ u, conj (H2 ((p₁, q₁), (p₂, q₂)) u) * G u ∂mu2 =
        ∫ u, conj (H2 ((p₁, q₁), (p₂, q₂)) u) * smoothMap ct st se ce F u ∂mu2 := by
      refine integral_congr_ae ?_
      filter_upwards [hGsm.coeFn_toLp] with u hu; rw [hu]
    rw [hint, integral_H2_smoothMap hcs hse hFm hF1 ((p₁, q₁), (p₂, q₂))]
    dsimp only
    rw [hp_sum, hq_sum, show k + 1 + 1 = k + 2 from rfl, mul_sum]
    -- Swap `j₁ ∈ range (k + 2)` and `j₂ ∈ range (k + 1)` to match `exactQuarticRot`
    dsimp only [Z_true, exactQuarticRot]
    rw [ite_eq_left ⟨hk, hp₂_le, hq₂_le, hk_pq⟩, Complex.ofReal_sum]
    simp_rw [mul_sum]
    rw [sum_comm]
    refine sum_congr rfl fun j₂ hj₂ ↦ ?_
    have hj₂_le : j₂ ≤ k := Nat.lt_succ_iff.1 (mem_range.1 hj₂)
    rw [Complex.ofReal_mul, Complex.ofReal_sum, sum_mul]
    refine sum_congr rfl fun j₁ hj₁ ↦ ?_
    have hj₁_le : j₁ ≤ k + 1 := Nat.lt_succ_iff.1 (mem_range.1 hj₁)
    -- Relate `∫ conj (H2 j_idx) * F ∂mu2` to `(nrm2 j_idx)⁻¹ * coeffAlpha2 1 1 F j_idx`
    set j_idx : Idx2 := ((j₁, j₂), (k + 1 - j₁, k - j₂))
    have hnrm_j_ne : (nrm2 j_idx : ℂ) ≠ 0 :=
      Complex.ofReal_ne_zero.2 (nrm2_pos j_idx).ne'
    have hF_j : ∫ w, conj (H2 j_idx w) * F w ∂mu2 =
        (coeffAlpha2 1 1 F j_idx) / (nrm2 j_idx : ℂ) := by
      rw [coeffAlpha2_one_one_eq_inner hFL j_idx, inner_hvec2_left]
      have hae : ∫ u, conj (H2 j_idx u) * (hFL.toLp F) u ∂mu2 =
          ∫ u, conj (H2 j_idx u) * F u ∂mu2 := by
        refine integral_congr_ae ?_
        filter_upwards [hFL.coeFn_toLp] with u hu; rw [hu]
      rw [hae, mul_div_cancel_left₀ _ hnrm_j_ne]
    -- Evaluate `coeffAlpha2 1 1 F j_idx * se^(2k+1-j₁-j₂)`
    have hwick_eq : coeffAlpha2 1 1 F j_idx * ((se ^ (2 * k + 1 - j₁ - j₂) : ℝ) : ℂ) =
        ((exactQuarticWick M_true se k j₁ j₂ : ℝ) : ℂ) := by
      have hpq_j : min j_idx.1.1 j_idx.1.2 + min j_idx.2.1 j_idx.2.2 < N := by
        dsimp only [j_idx]; omega
      rw [coeffAlpha2_scaledWideCellFn zero_lt_one zero_lt_one shExtra N hu1 hu2 hlut1 hlut2
        hu1_160 hu2_160 33 15 creArr #[] j_idx hpq_j]
      have hch_j : j_idx.1.1 + j_idx.2.1 = j_idx.1.2 + j_idx.2.2 + 1 := by
        dsimp only [j_idx]; omega
      rw [ite_eq_left hch_j]
      dsimp only [j_idx]
      unfold exactQuarticWick
      by_cases hband : j₂ ≤ j₁ + 15 ∧ j₁ ≤ j₂ + 17
      · have hrange : -((15 : ℕ) : ℤ) ≤ (j₁ : ℤ) - j₂ ∧
            (j₁ : ℤ) - j₂ < ((33 : ℕ) : ℤ) - ((15 : ℕ) : ℤ) := by omega
        rw [ite_eq_left hrange, ite_eq_left ⟨hj₁_le, hj₂_le, hband.1, hband.2⟩]
        have htoNat : (((j₁ : ℤ) - (j₂ : ℤ) + ((15 : ℕ) : ℤ)).toNat) = j₁ + 15 - j₂ := by
          omega
        have him_zero : exactMode N
            (normLagBin 1 u1 ((j₁ : ℤ) - j₂).natAbs)
            (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) #[] (j₁ + 15 - j₂))
            (normLagBin 1 u2 (1 - ((j₁ : ℤ) - j₂)).natAbs)
            (min j₁ j₂) (min (k + 1 - j₁) (k - j₂)) = 0 := by
          unfold exactMode cellSliceReal getWideCoeff
          split_ifs <;> simp
        rw [htoNat, him_zero, Complex.ofReal_zero, zero_mul, add_zero]
        have hna1 : ((j₁ : ℤ) - j₂).natAbs =
            (((j₁ + 15 - j₂ : ℕ) : ℤ) - 15).natAbs := by
          congr 1; omega
        have hna2 : (1 - ((j₁ : ℤ) - j₂)).natAbs =
            (1 - (((j₁ + 15 - j₂ : ℕ) : ℤ) - 15)).natAbs := by
          congr 1; omega
        rw [hna1, hna2, ← Complex.ofReal_mul]
      · have hrange : ¬(-((15 : ℕ) : ℤ) ≤ (j₁ : ℤ) - j₂ ∧
            (j₁ : ℤ) - j₂ < ((33 : ℕ) : ℤ) - ((15 : ℕ) : ℤ)) := by omega
        have hband4 :
            ¬(j₁ ≤ k + 1 ∧ j₂ ≤ k ∧ j₂ ≤ j₁ + 15 ∧ j₁ ≤ j₂ + 17) :=
          fun h ↦ hband ⟨h.2.2.1, h.2.2.2⟩
        rw [ite_eq_right hrange, ite_eq_right hband4, zero_mul, Complex.ofReal_zero]
    rw [hF_j]
    -- Factor out `se` powers from `bCoeff` using `bCoeff_scale`
    have hb1 := (bCoeff_scale ct st se p₁ p₂ j₁ (by omega)).symm
    have hb2 := (bCoeff_scale ct st se q₁ q₂ j₂ (by omega)).symm
    rw [hb1, hb2]
    have hpow_se :
        se ^ (p₁ + p₂ - j₁) * se ^ (q₁ + q₂ - j₂) = se ^ (2 * k + 1 - j₁ - j₂) := by
      rw [← pow_add]; congr 1; omega
    -- Relate `nrm2 ((p₁, q₁), (p₂, q₂)) / nrm2 j_idx` to binomial square roots in `uSym`
    have hnrm_ratio : nrm2 ((p₁, q₁), (p₂, q₂)) / nrm2 j_idx =
        √(((k + 1).choose p₂ : ℝ) / ((k + 1).choose j₁ : ℝ)) *
          √((k.choose q₂ : ℝ) / (k.choose j₂ : ℝ)) := by
      unfold nrm2
      rw [inv_div_inv]
      have hfp : 0 < (fac2 ((p₁, q₁), (p₂, q₂)) : ℝ) := fac2_pos _
      rw [← Real.sqrt_div (fac2_pos j_idx).le,
        ← Real.sqrt_mul
          (by positivity : (0 : ℝ) ≤ ((k + 1).choose p₂ : ℝ) / ((k + 1).choose j₁ : ℝ))]
      congr 1
      have c_p₂ := Nat.choose_mul_factorial_mul_factorial hp₂_le
      have c_q₂ := Nat.choose_mul_factorial_mul_factorial hq₂_le
      have c_j₁ := Nat.choose_mul_factorial_mul_factorial hj₁_le
      have c_j₂ := Nat.choose_mul_factorial_mul_factorial hj₂_le
      have cp₂R : (((k + 1).choose p₂ : ℕ) : ℝ) * (p₂.factorial : ℝ) *
          (p₁.factorial : ℝ) = ((k + 1).factorial : ℝ) := by exact_mod_cast c_p₂
      have cq₂R : ((k.choose q₂ : ℕ) : ℝ) * (q₂.factorial : ℝ) *
          (q₁.factorial : ℝ) = (k.factorial : ℝ) := by exact_mod_cast c_q₂
      have cj₁R : (((k + 1).choose j₁ : ℕ) : ℝ) * (j₁.factorial : ℝ) *
          ((k + 1 - j₁).factorial : ℝ) = ((k + 1).factorial : ℝ) := by exact_mod_cast c_j₁
      have cj₂R : ((k.choose j₂ : ℕ) : ℝ) * (j₂.factorial : ℝ) *
          ((k - j₂).factorial : ℝ) = (k.factorial : ℝ) := by exact_mod_cast c_j₂
      have hj1_pos : (0 : ℝ) < ((k + 1).choose j₁ : ℝ) :=
        Nat.cast_pos.2 (Nat.choose_pos hj₁_le)
      have hj2_pos : (0 : ℝ) < (k.choose j₂ : ℝ) :=
        Nat.cast_pos.2 (Nat.choose_pos hj₂_le)
      have hP1_pos : (0 : ℝ) < (p₁.factorial : ℝ) * (p₂.factorial : ℝ) := by positivity
      have hP2_pos : (0 : ℝ) < (q₁.factorial : ℝ) * (q₂.factorial : ℝ) := by positivity
      have hr1 : ((j₁.factorial : ℝ) * ((k + 1 - j₁).factorial : ℝ)) /
            ((p₁.factorial : ℝ) * (p₂.factorial : ℝ)) =
          (((k + 1).choose p₂ : ℕ) : ℝ) / (((k + 1).choose j₁ : ℕ) : ℝ) := by
        rw [div_eq_div_iff hP1_pos.ne' hj1_pos.ne']
        linear_combination cj₁R - cp₂R
      have hr2 : ((j₂.factorial : ℝ) * ((k - j₂).factorial : ℝ)) /
            ((q₁.factorial : ℝ) * (q₂.factorial : ℝ)) =
          ((k.choose q₂ : ℕ) : ℝ) / ((k.choose j₂ : ℕ) : ℝ) := by
        rw [div_eq_div_iff hP2_pos.ne' hj2_pos.ne']
        linear_combination cj₂R - cq₂R
      unfold fac2
      dsimp only [j_idx]
      push_cast
      calc ((j₁.factorial : ℝ) * (j₂.factorial : ℝ) *
              (((k + 1 - j₁).factorial : ℝ) * ((k - j₂).factorial : ℝ))) /
            ((p₁.factorial : ℝ) * (q₁.factorial : ℝ) *
              ((p₂.factorial : ℝ) * (q₂.factorial : ℝ)))
          = (((j₁.factorial : ℝ) * ((k + 1 - j₁).factorial : ℝ)) /
              ((p₁.factorial : ℝ) * (p₂.factorial : ℝ))) *
            (((j₂.factorial : ℝ) * ((k - j₂).factorial : ℝ)) /
              ((q₁.factorial : ℝ) * (q₂.factorial : ℝ))) := by ring
        _ = _ := by rw [hr1, hr2]
    unfold uSym
    rw [ite_eq_left ⟨hp₂_le, hj₁_le⟩, ite_eq_left ⟨hq₂_le, hj₂_le⟩]
    have hrearrange :
        (nrm2 ((p₁, q₁), (p₂, q₂)) : ℂ) *
          (((bCoeff ct (-st) st ct p₁ p₂ j₁ * se ^ (p₁ + p₂ - j₁) *
              (bCoeff ct (-st) st ct q₁ q₂ j₂ * se ^ (q₁ + q₂ - j₂)) : ℝ) : ℂ) *
            (coeffAlpha2 1 1 F j_idx / (nrm2 j_idx : ℂ))) =
        (((nrm2 ((p₁, q₁), (p₂, q₂)) / nrm2 j_idx) *
            bCoeff ct (-st) st ct p₁ p₂ j₁ *
            bCoeff ct (-st) st ct q₁ q₂ j₂ : ℝ) : ℂ) *
          (coeffAlpha2 1 1 F j_idx * ((se ^ (2 * k + 1 - j₁ - j₂) : ℝ) : ℂ)) := by
      have h1 : bCoeff ct (-st) st ct p₁ p₂ j₁ * se ^ (p₁ + p₂ - j₁) *
          (bCoeff ct (-st) st ct q₁ q₂ j₂ * se ^ (q₁ + q₂ - j₂)) =
          bCoeff ct (-st) st ct p₁ p₂ j₁ * bCoeff ct (-st) st ct q₁ q₂ j₂ *
            se ^ (2 * k + 1 - j₁ - j₂) := by
        rw [← hpow_se]; ring
      rw [h1]
      push_cast
      field_simp [hnrm_j_ne]
    rw [hrearrange, hwick_eq, hnrm_ratio]
    dsimp only [p₁, q₁]
    push_cast; ring
  rw [hsum_P2]
  dsimp only [P2Set]
  rw [sum_filter, sum_product]

/-- **Exact unsmoothed reflected bidegree energy bridge** (`WideCell` → `SymmetricPower`):
for `F = scaledWideCellFn shExtra u1 u2 lut1 lut2 82 40 creArr cimArr` with `‖F u‖ ≤ 1`,
`δ < 2`, and `i + j < N`,
`energy F_lp (2 * i + δ, 2 * j + 1 - δ) = exactReflEnergy N re_true im_true δ i j`
(proving `hμ_eq` of `refl_head_total_l1_err_le`). -/
theorem reflected_energy_eq_exactReflEnergy
    (shExtra N : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_160 : u1.size - 1 ≤ 160) (hu2_160 : u2.size - 1 ≤ 160)
    (creArr cimArr : Array Int)
    (hF1 : ∀ u, ‖scaledWideCellFn shExtra u1 u2 lut1 lut2 82 40 creArr cimArr u‖ ≤ 1)
    {δ i j : ℕ} (hδ : δ < 2) (hij : i + j < N) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 82 40 creArr cimArr
    let hFL : MemLp F 2 mu2 :=
      MemLp.of_bound
        (measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 82 40 creArr
          cimArr).aestronglyMeasurable
        1 (Filter.Eventually.of_forall hF1)
    let re_true := fun (m_idx : ℕ) ↦
      let mSigned : ℤ := (m_idx : ℤ) - 40
      exactMode N (normLagBin 1 u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) creArr m_idx)
        (normLagBin 1 u2 (1 - mSigned).natAbs)
    let im_true := fun (m_idx : ℕ) ↦
      let mSigned : ℤ := (m_idx : ℤ) - 40
      exactMode N (normLagBin 1 u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) cimArr m_idx)
        (normLagBin 1 u2 (1 - mSigned).natAbs)
    energy (hFL.toLp F) (2 * i + δ, 2 * j + 1 - δ) =
      exactReflEnergy N re_true im_true δ i j := by
  intro F hFL re_true im_true
  set d₁ := 2 * i + δ
  set d₂ := 2 * j + 1 - δ
  rw [energy_eq_sum_bidegFinset (hFL.toLp F) (d₁, d₂)]
  unfold exactReflEnergy
  rw [ite_eq_left ⟨hδ, hij⟩]
  let MSet : Finset ℕ := (range 82).filter fun m_idx ↦
    let a := ((m_idx : ℤ) - 40).natAbs
    let b := (41 - (m_idx : ℤ)).natAbs
    a % 2 = δ ∧ a / 2 ≤ i ∧ b / 2 ≤ j
  let ψ : ℕ → Idx2 := fun m_idx ↦
    let a := ((m_idx : ℤ) - 40).natAbs
    let b := (41 - (m_idx : ℤ)).natAbs
    wideIdxOf 40 m_idx (i - a / 2) (j - b / 2)
  have h1m : ∀ m_idx : ℕ, (1 - ((m_idx : ℤ) - 40)).natAbs = (41 - (m_idx : ℤ)).natAbs :=
    fun m_idx ↦ by congr 1; omega
  have hψ_mem : ∀ m_idx ∈ MSet, ψ m_idx ∈ bidegFinset (d₁, d₂) := by
    intro m_idx hm
    simp only [MSet, mem_filter, mem_range] at hm
    rw [mem_bidegFinset]
    have hpr := (wideIdxOf_props 40 m_idx
      (i - ((m_idx : ℤ) - 40).natAbs / 2) (j - (41 - (m_idx : ℤ)).natAbs / 2)).2.2.2.2
    push_cast at hpr
    dsimp only [ψ]
    rw [hpr, h1m m_idx]
    simp only [Prod.ext_iff, d₁, d₂]
    omega
  have hψ_inj : Set.InjOn ψ (MSet : Set ℕ) := by
    intro m₁ _ m₂ _ heq
    have := wideIdxOf_inj 40 (a₁ := (m₁, i - ((m₁ : ℤ) - 40).natAbs / 2,
        j - (41 - (m₁ : ℤ)).natAbs / 2))
      (a₂ := (m₂, i - ((m₂ : ℤ) - 40).natAbs / 2,
        j - (41 - (m₂ : ℤ)).natAbs / 2)) heq
    exact (Prod.mk.inj this).1
  have hzero_out : ∀ idx ∈ bidegFinset (d₁, d₂), idx ∉ MSet.image ψ →
      ‖⟪hvec2 idx, hFL.toLp F⟫_ℂ‖ ^ 2 = 0 := by
    intro idx hidx hnot
    have hbi := mem_bidegFinset.1 hidx
    have hpq_idx : min idx.1.1 idx.1.2 + min idx.2.1 idx.2.2 < N := by
      simp only [bideg, Prod.ext_iff, d₁, d₂] at hbi; omega
    rw [← coeffAlpha2_one_one_eq_inner hFL idx,
      coeffAlpha2_scaledWideCellFn zero_lt_one zero_lt_one shExtra N hu1 hu2 hlut1 hlut2
        hu1_160 hu2_160 82 40 creArr cimArr idx hpq_idx]
    by_cases hch : idx.1.1 + idx.2.1 = idx.1.2 + idx.2.2 + 1
    · rw [ite_eq_left hch]
      dsimp only
      set mSigned : ℤ := (idx.1.1 : ℤ) - idx.1.2
      by_cases hrange :
          -((40 : ℕ) : ℤ) ≤ mSigned ∧ mSigned < ((82 : ℕ) : ℤ) - ((40 : ℕ) : ℤ)
      · exfalso
        apply hnot
        set m_idx := (mSigned + 40).toNat
        rw [mem_image]
        refine ⟨m_idx, ?_, ?_⟩
        · simp only [MSet, mem_filter, mem_range]
          simp only [bideg, Prod.ext_iff, d₁, d₂] at hbi
          omega
        · dsimp only [ψ, wideIdxOf]
          simp only [bideg, Prod.ext_iff, d₁, d₂] at hbi
          split_ifs <;> ext <;> simp <;> omega
      · rw [ite_eq_right hrange, norm_zero, zero_pow (by norm_num)]
    · rw [ite_eq_right hch, norm_zero, zero_pow (by norm_num)]
  rw [← sum_subset (image_subset_iff.2 hψ_mem) hzero_out, sum_image hψ_inj]
  have hval : ∀ m_idx ∈ MSet,
      ‖⟪hvec2 (ψ m_idx), hFL.toLp F⟫_ℂ‖ ^ 2 =
        re_true m_idx (i - ((m_idx : ℤ) - 40).natAbs / 2)
            (j - (41 - (m_idx : ℤ)).natAbs / 2) ^ 2 +
          im_true m_idx (i - ((m_idx : ℤ) - 40).natAbs / 2)
            (j - (41 - (m_idx : ℤ)).natAbs / 2) ^ 2 := by
    intro m_idx hm
    simp only [MSet, mem_filter, mem_range] at hm
    obtain ⟨hm82, _⟩ := hm
    obtain ⟨hch, hm_eq, hp_min, hq_min, _⟩ := wideIdxOf_props 40 m_idx
      (i - ((m_idx : ℤ) - 40).natAbs / 2) (j - (41 - (m_idx : ℤ)).natAbs / 2)
    dsimp only [ψ] at hch hm_eq hp_min hq_min ⊢
    have hpq_ψ : min (ψ m_idx).1.1 (ψ m_idx).1.2 + min (ψ m_idx).2.1 (ψ m_idx).2.2 < N := by
      rw [hp_min, hq_min]; omega
    rw [← coeffAlpha2_one_one_eq_inner hFL (ψ m_idx),
      coeffAlpha2_scaledWideCellFn zero_lt_one zero_lt_one shExtra N hu1 hu2 hlut1 hlut2
        hu1_160 hu2_160 82 40 creArr cimArr (ψ m_idx) hpq_ψ,
      ite_eq_left hch]
    dsimp only
    rw [hm_eq, ite_eq_left ⟨by omega, by omega⟩,
      show (((m_idx : ℤ) - (40 : ℕ) + (40 : ℕ)).toNat) = m_idx by omega,
      hp_min, hq_min, ← Complex.normSq_eq_norm_sq]
    have hns : ∀ x y : ℝ, Complex.normSq ((x : ℂ) + (y : ℂ) * Complex.I) = x ^ 2 + y ^ 2 :=
      fun x y ↦ by simp [Complex.normSq_apply, sq]
    rw [hns]
    dsimp only [re_true, im_true]
    push_cast
    rw [h1m m_idx]
  rw [sum_congr rfl hval]
  dsimp only [MSet]
  rw [sum_filter]

/-! ### 4. Weighted residual enclosures and signed reflected two-radius Hardy tail -/

private lemma conj_ph_mul_dyadBinAtom (uArr : Array ℕ) (b : ℕ) (m : ℤ) (z : ℂ) :
    conj (ph z) * dyadBinAtom uArr b m z = dyadBinAtom uArr b (m - 1) z := by
  unfold dyadBinAtom
  by_cases hz : z = 0
  · simp [hz]
  · rw [ite_eq_right hz]
    have hunit : ph z ≠ 0 ∧ conj (ph z) = (ph z)⁻¹ := by
      have hn : ‖ph z‖ = 1 := by
        rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
          div_self (norm_ne_zero_iff.2 hz)]
      have hne : ph z ≠ 0 := fun h0 ↦ by simp [h0] at hn
      refine ⟨hne, eq_inv_of_mul_eq_one_left ?_⟩
      rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hn]; simp
    by_cases hm :
        ‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)
    · rw [Set.indicator_of_mem hm, one_mul, one_mul, hunit.2, zpow_sub₀ hunit.1, zpow_one]
      ring
    · rw [Set.indicator_of_notMem hm, zero_mul, mul_zero, zero_mul]

private lemma conj_dyadBinAtom_mul_self_mode {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b₁ b₂ : ℕ} (hb₁ : b₁ < uArr.size - 1) (hb₂ : b₂ < uArr.size - 1)
    (m₁ m₂ : ℤ) (z : ℂ) :
    conj (dyadBinAtom uArr b₁ m₁ z) * dyadBinAtom uArr b₂ m₂ z =
      if b₁ = b₂ then dyadBinAtom uArr b₁ (m₂ - m₁) z else 0 := by
  by_cases hbb : b₁ = b₂
  · subst hbb
    rw [ite_eq_left rfl]
    unfold dyadBinAtom
    by_cases hz : z = 0
    · simp [hz]
    · rw [ite_eq_right hz]
      have hunit : ph z ≠ 0 ∧ conj (ph z) = (ph z)⁻¹ := by
        have hn : ‖ph z‖ = 1 := by
          rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
            div_self (norm_ne_zero_iff.2 hz)]
        have hne : ph z ≠ 0 := fun h0 ↦ by simp [h0] at hn
        refine ⟨hne, eq_inv_of_mul_eq_one_left ?_⟩
        rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hn]; simp
      by_cases hm :
          ‖z‖ ∈ Set.Ico ((uArr.getD b₁ 0 : ℝ) / 256) ((uArr.getD (b₁ + 1) 0 : ℝ) / 256)
      · rw [Set.indicator_of_mem hm, one_mul, one_mul, one_mul, map_zpow₀, hunit.2,
          inv_zpow, ← zpow_neg, ← zpow_add₀ hunit.1]
        congr 1; ring
      · rw [Set.indicator_of_notMem hm, zero_mul, map_zero, zero_mul, zero_mul]
  · rw [ite_eq_right hbb]
    rcases dyadBinAtom_disjoint hu hb₁ hb₂ hbb m₁ m₂ z with h0 | h0
    · rw [h0, map_zero, zero_mul]
    · rw [h0, mul_zero]

private lemma integral_dyadBinAtom_muAlpha {α : ℝ} (hα : 0 < α)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b : ℕ} (hb : b < uArr.size - 1) (m : ℤ) :
    ∫ z, dyadBinAtom uArr b m z ∂(muAlpha α) =
      if m = 0 then ((weightedBinMass α uArr b : ℝ) : ℂ) else 0 := by
  have h1 := integral_hfunAlpha_dyadBinAtom hα hu 0 0 b hb m
  have hh00 : ∀ z, conj (hfunAlpha α (0, 0) z) * dyadBinAtom uArr b m z =
      dyadBinAtom uArr b m z := fun z ↦ by
    have : hfunAlpha α (0, 0) z = 1 := by simp [hfunAlpha, hfun, nrm, H_zero_zero, ev]
    rw [this, map_one, one_mul]
  simp_rw [hh00] at h1
  rw [h1]
  simp only [Nat.cast_zero, sub_self, Int.natAbs_zero, min_self, normLagBin, hb, ↓reduceIte,
    risingFact, Nat.cast_one, Real.sqrt_one, div_one, weightedDyadLagInt_zero_zero_eq_mass hα]

/-- **Exact `phase2` correlation & non-phase residual upper bound** (`quartic_residual` in
`check.py`, lines 104–118): for `F = scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter
creArr cimArr` with `‖F u‖ ≤ 1` and `mCenter + 1 < nModes`,
`∫ ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂)` is at most
`2 * (1 - ∑_{b₁, b₂} p₁(b₁) * C_re(mCenter + 1) * p₂(b₂))`. -/
theorem integral_norm_sub_phase2_scaledWideCellFn_le
    {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    {nModes mCenter : ℕ} (hmC : mCenter + 1 < nModes)
    (creArr cimArr : Array Int)
    (hF1 : ∀ u,
      ‖scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u‖ ≤ 1) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
    let n1B := u1.size - 1
    let n2B := u2.size - 1
    ∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤
      2 * (1 - ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        weightedBinMass α₁ u1 b1 *
          ((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) /
            ((2 : ℝ) ^ (24 + shExtra))) *
          weightedBinMass α₂ u2 b2) := by
  intro F n1B n2B
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  have hFm : Measurable F :=
    measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
  have hbase := integral_norm_sub_phase2_sq_le hα₁ hα₂ hFm hF1
  suffices hcorr :
      (∫ u, conj (phase2 u) * F u ∂(muAlpha2 α₁ α₂)).re =
        ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
          weightedBinMass α₁ u1 b1 *
            ((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) /
              ((2 : ℝ) ^ (24 + shExtra))) *
            weightedBinMass α₂ u2 b2 by
    linarith
  have hpt : ∀ u : ℂ × ℂ,
      conj (phase2 u) * F u =
        ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
          (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
            (dyadBinAtom u1 b1 (((k : ℤ) - (mCenter : ℤ)) - 1) u.1 *
              dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2) := fun u ↦ by
    dsimp only [F, phase2, n1B, n2B]
    rw [scaledWideCellFn_eq_sum_atoms shExtra hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr u,
      mul_sum]
    refine sum_congr rfl fun k _ ↦ ?_
    rw [mul_sum]
    refine sum_congr rfl fun b1 _ ↦ ?_
    rw [mul_sum]
    refine sum_congr rfl fun b2 _ ↦ ?_
    rw [← conj_ph_mul_dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1]
    ring
  simp_rw [hpt]
  have hint : ∀ k : ℕ, ∀ b1 ∈ range n1B, ∀ b2 ∈ range n2B,
      Integrable (fun u : ℂ × ℂ ↦
        (wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
          (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
          (dyadBinAtom u1 b1 (((k : ℤ) - (mCenter : ℤ)) - 1) u.1 *
            dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)) (muAlpha2 α₁ α₂) := by
    intro k b1 _ b2 _
    let m1 : ℤ := ((k : ℤ) - (mCenter : ℤ)) - 1
    let m2 : ℤ := 1 - ((k : ℤ) - (mCenter : ℤ))
    have hi1 : Integrable (dyadBinAtom u1 b1 m1) (muAlpha α₁) :=
      (MemLp.of_bound (p := 2) (measurable_dyadBinAtom u1 b1 m1).aestronglyMeasurable 1
        (Filter.Eventually.of_forall (norm_dyadBinAtom_le u1 b1 m1))).integrable one_le_two
    have hi2 : Integrable (dyadBinAtom u2 b2 m2) (muAlpha α₂) :=
      (MemLp.of_bound (p := 2) (measurable_dyadBinAtom u2 b2 m2).aestronglyMeasurable 1
        (Filter.Eventually.of_forall (norm_dyadBinAtom_le u2 b2 m2))).integrable one_le_two
    exact (hi1.mul_prod hi2).const_mul _
  rw [integral_finsetSum _ fun k _ ↦ integrable_finsetSum _ fun b1 hb1 ↦
    integrable_finsetSum _ fun b2 hb2 ↦ hint k b1 hb1 b2 hb2]
  rw [sum_eq_single (mCenter + 1)]
  · rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
      hint (mCenter + 1) b1 hb1 b2 hb2]
    rw [Complex.re_sum]
    refine sum_congr rfl fun b1 hb1 ↦ ?_
    rw [integral_finsetSum _ fun b2 hb2 ↦ hint (mCenter + 1) b1 hb1 b2 hb2, Complex.re_sum]
    refine sum_congr rfl fun b2 hb2 ↦ ?_
    rw [integral_const_mul, muAlpha2,
      integral_prod_mul (dyadBinAtom u1 b1 ((((mCenter + 1 : ℕ) : ℤ) - (mCenter : ℤ)) - 1))
        (dyadBinAtom u2 b2 (1 - (((mCenter + 1 : ℕ) : ℤ) - (mCenter : ℤ)))),
      integral_dyadBinAtom_muAlpha hα₁ hu1 (mem_range.1 hb1),
      integral_dyadBinAtom_muAlpha hα₂ hu2 (mem_range.1 hb2),
      ite_eq_left (by omega), ite_eq_left (by omega)]
    unfold wideCoeffC
    rw [pow_add (2 : ℝ) 24 shExtra]
    have h1 : ((((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) : ℂ) +
        ((getWideCoeff (n1B * n2B) cimArr (mCenter + 1) (n2B * b1 + b2) : ℝ) : ℂ) *
          Complex.I) /
        (((2 : ℝ) ^ 24 : ℝ) : ℂ) / (((2 : ℝ) ^ shExtra : ℝ) : ℂ) *
        (((weightedBinMass α₁ u1 b1 : ℝ) : ℂ) *
          ((weightedBinMass α₂ u2 b2 : ℝ) : ℂ))).re =
        weightedBinMass α₁ u1 b1 *
          ((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) /
            ((2 : ℝ) ^ 24 * (2 : ℝ) ^ shExtra)) *
          weightedBinMass α₂ u2 b2 := by
      have hsc : (((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) : ℂ) +
          ((getWideCoeff (n1B * n2B) cimArr (mCenter + 1) (n2B * b1 + b2) : ℝ) : ℂ) *
            Complex.I) /
          (((2 : ℝ) ^ 24 : ℝ) : ℂ) / (((2 : ℝ) ^ shExtra : ℝ) : ℂ) *
          (((weightedBinMass α₁ u1 b1 : ℝ) : ℂ) *
            ((weightedBinMass α₂ u2 b2 : ℝ) : ℂ)) =
          ((weightedBinMass α₁ u1 b1 *
              ((getWideCoeff (n1B * n2B) creArr (mCenter + 1) (n2B * b1 + b2) : ℝ) /
                ((2 : ℝ) ^ 24 * (2 : ℝ) ^ shExtra)) *
              weightedBinMass α₂ u2 b2 : ℝ) : ℂ) +
            ((weightedBinMass α₁ u1 b1 *
              ((getWideCoeff (n1B * n2B) cimArr (mCenter + 1) (n2B * b1 + b2) : ℝ) /
                ((2 : ℝ) ^ 24 * (2 : ℝ) ^ shExtra)) *
              weightedBinMass α₂ u2 b2 : ℝ) : ℂ) * Complex.I := by
        have h24 : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
        have hsh : (((2 : ℝ) ^ shExtra : ℝ) : ℂ) ≠ 0 :=
          Complex.ofReal_ne_zero.2 (by positivity)
        push_cast; field_simp [h24, hsh]
      rw [hsc, Complex.add_re, Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
        Complex.I_re, Complex.I_im]
      ring
    exact h1
  · intro k _ hkne
    rw [integral_finsetSum _ fun b1 hb1 ↦
      integrable_finsetSum _ fun b2 hb2 ↦ hint k b1 hb1 b2 hb2]
    refine sum_eq_zero fun b1 hb1 ↦ ?_
    rw [integral_finsetSum _ fun b2 hb2 ↦ hint k b1 hb1 b2 hb2]
    refine sum_eq_zero fun b2 hb2 ↦ ?_
    rw [integral_const_mul, muAlpha2,
      integral_prod_mul (dyadBinAtom u1 b1 (((k : ℤ) - (mCenter : ℤ)) - 1))
        (dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ)))),
      integral_dyadBinAtom_muAlpha hα₁ hu1 (mem_range.1 hb1),
      ite_eq_right (by omega), zero_mul, mul_zero]
  · intro hnot; exact (hnot (mem_range.2 hmC)).elim

/-- **2D weighted-Wick projected residual identity + admissibility of `S_idx`** for
`scaledWideCellFn` (`verify_quartic_tail` in `check.py`, lines 223–257):
for any subset `M_proj` of `(idxM, p, q)` with `idxM < nModes`, `idxM ≠ mCenter + 1`, and
total degree `≤ d`, `S_idx = M_proj.image (wideIdxOf mCenter)` satisfies the three structural
conditions of `quartic_projected_tail_le` (`i.1.1 ≠ i.1.2 + 1`, degree `≤ d`, charge `1`) and
subtracts `∑_{(m, p, q) ∈ M_proj} (re_m(p, q)² + im_m(p, q)²)` from
`‖F - phase2‖_{α₁, α₂}²`. -/
theorem integral_norm_resE2_scaledWideCellFn_eq
    {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra N d : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hu1_160 : u1.size - 1 ≤ 160) (hu2_160 : u2.size - 1 ≤ 160)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int)
    (hF1 : ∀ u,
      ‖scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr u‖ ≤ 1)
    {M_proj : Finset (ℕ × ℕ × ℕ)}
    (hM_lt : ∀ t ∈ M_proj, t.1 < nModes)
    (hM_ne : ∀ t ∈ M_proj, t.1 ≠ mCenter + 1)
    (hM_N : ∀ t ∈ M_proj, t.2.1 + t.2.2 < N)
    (hM_deg : ∀ t ∈ M_proj,
      2 * (t.2.1 + t.2.2) + ((t.1 : ℤ) - (mCenter : ℤ)).natAbs +
        (1 - ((t.1 : ℤ) - (mCenter : ℤ))).natAbs ≤ d) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
    let S_idx : Finset Idx2 := M_proj.image (fun t ↦ wideIdxOf mCenter t.1 t.2.1 t.2.2)
    let re_α := fun (idxM : ℕ) ↦
      let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
      exactMode N (normLagBin α₁ u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) creArr idxM)
        (normLagBin α₂ u2 (1 - mSigned).natAbs)
    let im_α := fun (idxM : ℕ) ↦
      let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
      exactMode N (normLagBin α₁ u1 mSigned.natAbs)
        (cellSliceReal shExtra (u1.size - 1) (u2.size - 1) cimArr idxM)
        (normLagBin α₂ u2 (1 - mSigned).natAbs)
    (∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1) ∧
    (∀ i ∈ S_idx, i.1.1 + i.1.2 + i.2.1 + i.2.2 ≤ d) ∧
    (∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1) ∧
    (∫ u, ‖resE2 α₁ α₂ S_idx F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      (∫ u, ‖F u - phase2 u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) -
        ∑ t ∈ M_proj, (re_α t.1 t.2.1 t.2.2 ^ 2 + im_α t.1 t.2.1 t.2.2 ^ 2)) := by
  intro F S_idx re_α im_α
  have := isProbabilityMeasure_muAlpha2 hα₁ hα₂
  have hS_no_ph : ∀ i ∈ S_idx, i.1.1 ≠ i.1.2 + 1 := by
    intro i hi
    rcases mem_image.1 hi with ⟨t, ht, rfl⟩
    have hpr := (wideIdxOf_props mCenter t.1 t.2.1 t.2.2).2.1
    have hne := hM_ne t ht
    omega
  have hS_deg : ∀ i ∈ S_idx, i.1.1 + i.1.2 + i.2.1 + i.2.2 ≤ d := by
    intro i hi
    rcases mem_image.1 hi with ⟨t, ht, rfl⟩
    have hbi := (wideIdxOf_props mCenter t.1 t.2.1 t.2.2).2.2.2.2
    have hdeg := hM_deg t ht
    simp only [bideg, Prod.ext_iff] at hbi
    omega
  have hS_ch : ∀ i ∈ S_idx, i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1 := by
    intro i hi
    rcases mem_image.1 hi with ⟨t, _, rfl⟩
    exact (wideIdxOf_props mCenter t.1 t.2.1 t.2.2).1
  have hFm : Measurable F :=
    measurable_scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
  have hFL : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  obtain ⟨_, hres⟩ := integral_norm_resE2_sq hα₁ hα₂ hS_no_ph hFL
  refine ⟨hS_no_ph, hS_deg, hS_ch, hres.trans ?_⟩
  congr 1
  dsimp only [S_idx]
  rw [sum_image (fun x _ y _ h ↦ wideIdxOf_inj mCenter h)]
  refine sum_congr rfl fun t ht ↦ ?_
  have hlt := hM_lt t ht
  obtain ⟨hch, hm, hp_min, hq_min, _⟩ := wideIdxOf_props mCenter t.1 t.2.1 t.2.2
  have hpq_t : min (wideIdxOf mCenter t.1 t.2.1 t.2.2).1.1
      (wideIdxOf mCenter t.1 t.2.1 t.2.2).1.2 +
      min (wideIdxOf mCenter t.1 t.2.1 t.2.2).2.1
        (wideIdxOf mCenter t.1 t.2.1 t.2.2).2.2 < N := by
    rw [hp_min, hq_min]; exact hM_N t ht
  rw [coeffAlpha2_scaledWideCellFn hα₁ hα₂ shExtra N hu1 hu2 hlut1 hlut2 hu1_160 hu2_160
    nModes mCenter creArr cimArr (wideIdxOf mCenter t.1 t.2.1 t.2.2) hpq_t,
    ite_eq_left hch]
  dsimp only
  rw [hm, ite_eq_left ⟨by omega, by omega⟩,
    show (((t.1 : ℤ) - (mCenter : ℤ) + (mCenter : ℤ)).toNat) = t.1 by omega,
    hp_min, hq_min, ← Complex.normSq_eq_norm_sq]
  simp [Complex.normSq_apply, sq, re_α, im_α]

/-- **Exact weighted `L²(muAlpha2 α₁ α₂)` squared norm of `scaledWideCellFn`**
(`full` in `verify_reflected_tail` of `check.py`, line 357):
by angular Fourier orthogonality on each radial cell `(b₁, b₂)` and
`integral_dyadBinAtom_muAlpha`, `∫ ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂)` equals the bin-mass-weighted
sum of squared Fourier coefficients. -/
theorem integral_norm_scaledWideCellFn_sq
    {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
    let n1B := u1.size - 1
    let n2B := u2.size - 1
    ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) =
      ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        weightedBinMass α₁ u1 b1 * weightedBinMass α₂ u2 b2 *
          ∑ k ∈ range nModes,
            (cellSliceReal shExtra n1B n2B creArr k b1 b2 ^ 2 +
              cellSliceReal shExtra n1B n2B cimArr k b1 b2 ^ 2) := by
  intro F n1B n2B
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  -- Expand `‖F u‖ ^ 2 = (conj (F u) * F u).re` using disjointness of `(b1, b2)` cells
  let coeffC : ℕ → ℕ → ℕ → ℂ := fun k b1 b2 ↦
    wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) / (((2 : ℝ) ^ shExtra : ℝ) : ℂ)
  have hpt : ∀ u : ℂ × ℂ,
      (‖F u‖ ^ 2 : ℝ) =
        (∑ k1 ∈ range nModes, ∑ k2 ∈ range nModes,
          ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
            (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
              (dyadBinAtom u1 b1
                  (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))) u.1 *
                dyadBinAtom u2 b2
                  ((1 - ((k2 : ℤ) - (mCenter : ℤ))) -
                    (1 - ((k1 : ℤ) - (mCenter : ℤ)))) u.2)).re := by
    intro u
    have hns : ((‖F u‖ ^ 2 : ℝ) : ℂ) = conj (F u) * F u := by
      rw [mul_comm, Complex.mul_conj, Complex.normSq_eq_norm_sq]
    have hre := congrArg Complex.re hns
    rw [Complex.ofReal_re] at hre
    rw [hre]
    congr 1
    dsimp only [F, n1B, n2B]
    rw [scaledWideCellFn_eq_sum_atoms shExtra hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr u]
    change conj (∑ k1 ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        coeffC k1 b1 b2 *
          (dyadBinAtom u1 b1 ((k1 : ℤ) - (mCenter : ℤ)) u.1 *
            dyadBinAtom u2 b2 (1 - ((k1 : ℤ) - (mCenter : ℤ))) u.2)) *
      (∑ k2 ∈ range nModes, ∑ b1' ∈ range n1B, ∑ b2' ∈ range n2B,
        coeffC k2 b1' b2' *
          (dyadBinAtom u1 b1' ((k2 : ℤ) - (mCenter : ℤ)) u.1 *
            dyadBinAtom u2 b2' (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2)) = _
    rw [map_sum, sum_mul]
    refine sum_congr rfl fun k1 _ ↦ ?_
    rw [mul_sum]
    refine sum_congr rfl fun k2 _ ↦ ?_
    rw [map_sum, sum_mul]
    refine sum_congr rfl fun b1 hb1 ↦ ?_
    have hb1_lt : b1 < n1B := mem_range.1 hb1
    rw [map_sum, sum_mul]
    have hcollapse : ∀ b2 ∈ range n2B,
        conj (coeffC k1 b1 b2 *
            (dyadBinAtom u1 b1 ((k1 : ℤ) - (mCenter : ℤ)) u.1 *
              dyadBinAtom u2 b2 (1 - ((k1 : ℤ) - (mCenter : ℤ))) u.2)) *
          (∑ b1' ∈ range n1B, ∑ b2' ∈ range n2B,
            coeffC k2 b1' b2' *
              (dyadBinAtom u1 b1' ((k2 : ℤ) - (mCenter : ℤ)) u.1 *
                dyadBinAtom u2 b2' (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2)) =
        (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
          (dyadBinAtom u1 b1 (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))) u.1 *
            dyadBinAtom u2 b2
              ((1 - ((k2 : ℤ) - (mCenter : ℤ))) -
                (1 - ((k1 : ℤ) - (mCenter : ℤ)))) u.2) := by
      intro b2 hb2
      have hb2_lt : b2 < n2B := mem_range.1 hb2
      rw [mul_sum]
      rw [sum_eq_single b1]
      · rw [mul_sum, sum_eq_single b2]
        · simp only [map_mul]
          have hpair :
              (conj (coeffC k1 b1 b2) *
                (conj (dyadBinAtom u1 b1 ((k1 : ℤ) - (mCenter : ℤ)) u.1) *
                  conj (dyadBinAtom u2 b2 (1 - ((k1 : ℤ) - (mCenter : ℤ))) u.2))) *
              (coeffC k2 b1 b2 *
                (dyadBinAtom u1 b1 ((k2 : ℤ) - (mCenter : ℤ)) u.1 *
                  dyadBinAtom u2 b2 (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2)) =
              (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
                ((conj (dyadBinAtom u1 b1 ((k1 : ℤ) - (mCenter : ℤ)) u.1) *
                    dyadBinAtom u1 b1 ((k2 : ℤ) - (mCenter : ℤ)) u.1) *
                  (conj (dyadBinAtom u2 b2 (1 - ((k1 : ℤ) - (mCenter : ℤ))) u.2) *
                    dyadBinAtom u2 b2 (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2)) := by ring
          rw [hpair,
            conj_dyadBinAtom_mul_self_mode hu1 hb1_lt hb1_lt, ite_eq_left rfl,
            conj_dyadBinAtom_mul_self_mode hu2 hb2_lt hb2_lt, ite_eq_left rfl]
        · intro b2' hb2' hne2
          simp only [map_mul]
          have hz2 := conj_dyadBinAtom_mul_self_mode hu2 hb2_lt (mem_range.1 hb2')
            (1 - ((k1 : ℤ) - (mCenter : ℤ))) (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2
          rw [ite_eq_right (Ne.symm hne2)] at hz2
          linear_combination (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2' *
            conj (dyadBinAtom u1 b1 ((k1 : ℤ) - (mCenter : ℤ)) u.1) *
            dyadBinAtom u1 b1 ((k2 : ℤ) - (mCenter : ℤ)) u.1) * hz2
        · intro hnot; exact (hnot hb2).elim
      · intro b1' hb1' hne1
        rw [mul_sum]
        refine sum_eq_zero fun b2' _ ↦ ?_
        simp only [map_mul]
        have hz1 := conj_dyadBinAtom_mul_self_mode hu1 hb1_lt (mem_range.1 hb1')
          ((k1 : ℤ) - (mCenter : ℤ)) ((k2 : ℤ) - (mCenter : ℤ)) u.1
        rw [ite_eq_right (Ne.symm hne1)] at hz1
        linear_combination (conj (coeffC k1 b1 b2) * coeffC k2 b1' b2' *
          conj (dyadBinAtom u2 b2 (1 - ((k1 : ℤ) - (mCenter : ℤ))) u.2) *
          dyadBinAtom u2 b2' (1 - ((k2 : ℤ) - (mCenter : ℤ))) u.2) * hz1
      · intro hnot; exact (hnot hb1).elim
    exact sum_congr rfl hcollapse
  simp_rw [hpt]
  have hint : ∀ k1 k2 : ℕ, ∀ b1 ∈ range n1B, ∀ b2 ∈ range n2B,
      Integrable (fun u : ℂ × ℂ ↦
        (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
          (dyadBinAtom u1 b1 (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))) u.1 *
            dyadBinAtom u2 b2
              ((1 - ((k2 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ)))) u.2))
        (muAlpha2 α₁ α₂) := by
    intro k1 k2 b1 _ b2 _
    let m1 : ℤ := ((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))
    let m2 : ℤ := (1 - ((k2 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ)))
    have hi1 : Integrable (dyadBinAtom u1 b1 m1) (muAlpha α₁) :=
      (MemLp.of_bound (p := 2) (measurable_dyadBinAtom u1 b1 m1).aestronglyMeasurable 1
        (Filter.Eventually.of_forall (norm_dyadBinAtom_le u1 b1 m1))).integrable one_le_two
    have hi2 : Integrable (dyadBinAtom u2 b2 m2) (muAlpha α₂) :=
      (MemLp.of_bound (p := 2) (measurable_dyadBinAtom u2 b2 m2).aestronglyMeasurable 1
        (Filter.Eventually.of_forall (norm_dyadBinAtom_le u2 b2 m2))).integrable one_le_two
    exact (hi1.mul_prod hi2).const_mul _
  have hsum_int : Integrable (fun u : ℂ × ℂ ↦
      ∑ k1 ∈ range nModes, ∑ k2 ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
          (dyadBinAtom u1 b1 (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))) u.1 *
            dyadBinAtom u2 b2
              ((1 - ((k2 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ)))) u.2))
      (muAlpha2 α₁ α₂) :=
    integrable_finsetSum _ fun k1 _ ↦ integrable_finsetSum _ fun k2 _ ↦
      integrable_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
        hint k1 k2 b1 hb1 b2 hb2
  have hre_int := integral_re hsum_int
  simp only [RCLike.re_to_complex] at hre_int
  rw [hre_int, integral_finsetSum _ fun k1 _ ↦ integrable_finsetSum _ fun k2 _ ↦
    integrable_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
      hint k1 k2 b1 hb1 b2 hb2]
  -- Only `k1 = k2` survives angular integration
  have hk_diag : ∀ k1 ∈ range nModes,
      (∫ u, ∑ k2 ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        (conj (coeffC k1 b1 b2) * coeffC k2 b1 b2) *
          (dyadBinAtom u1 b1 (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))) u.1 *
            dyadBinAtom u2 b2
              ((1 - ((k2 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ)))) u.2)
        ∂(muAlpha2 α₁ α₂)) =
      ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        ((weightedBinMass α₁ u1 b1 * weightedBinMass α₂ u2 b2 *
          (cellSliceReal shExtra n1B n2B creArr k1 b1 b2 ^ 2 +
            cellSliceReal shExtra n1B n2B cimArr k1 b1 b2 ^ 2) : ℝ) : ℂ) := by
    intro k1 hk1
    rw [integral_finsetSum _ fun k2 _ ↦ integrable_finsetSum _ fun b1 hb1 ↦
      integrable_finsetSum _ fun b2 hb2 ↦ hint k1 k2 b1 hb1 b2 hb2]
    rw [sum_eq_single k1]
    · rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
        hint k1 k1 b1 hb1 b2 hb2]
      refine sum_congr rfl fun b1 hb1 ↦ ?_
      have hb1_lt : b1 < n1B := mem_range.1 hb1
      rw [integral_finsetSum _ fun b2 hb2 ↦ hint k1 k1 b1 hb1 b2 hb2]
      refine sum_congr rfl fun b2 hb2 ↦ ?_
      have hb2_lt : b2 < n2B := mem_range.1 hb2
      rw [integral_const_mul, muAlpha2,
        integral_prod_mul
          (dyadBinAtom u1 b1 (((k1 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))))
          (dyadBinAtom u2 b2
            ((1 - ((k1 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ))))),
        integral_dyadBinAtom_muAlpha hα₁ hu1 hb1_lt,
        integral_dyadBinAtom_muAlpha hα₂ hu2 hb2_lt,
        ite_eq_left (by omega), ite_eq_left (by omega)]
      have hnormC : conj (coeffC k1 b1 b2) * coeffC k1 b1 b2 =
          ((cellSliceReal shExtra n1B n2B creArr k1 b1 b2 ^ 2 +
            cellSliceReal shExtra n1B n2B cimArr k1 b1 b2 ^ 2 : ℝ) : ℂ) := by
        rw [mul_comm, Complex.mul_conj]
        dsimp only [coeffC, wideCoeffC, cellSliceReal]
        rw [ite_eq_left ⟨hb1_lt, hb2_lt⟩, ite_eq_left ⟨hb1_lt, hb2_lt⟩,
          pow_add (2 : ℝ) 24 shExtra]
        set cr := (getWideCoeff (n1B * n2B) creArr k1 (n2B * b1 + b2) : ℝ)
        set ci := (getWideCoeff (n1B * n2B) cimArr k1 (n2B * b1 + b2) : ℝ)
        have hsplit : ((cr : ℂ) + (ci : ℂ) * Complex.I) / (((2 : ℝ) ^ 24 : ℝ) : ℂ) /
            (((2 : ℝ) ^ shExtra : ℝ) : ℂ) =
            ((cr / ((2 : ℝ) ^ 24 * (2 : ℝ) ^ shExtra) : ℝ) : ℂ) +
              ((ci / ((2 : ℝ) ^ 24 * (2 : ℝ) ^ shExtra) : ℝ) : ℂ) * Complex.I := by
          have h24 : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
          have hsh : (((2 : ℝ) ^ shExtra : ℝ) : ℂ) ≠ 0 :=
            Complex.ofReal_ne_zero.2 (by positivity)
          push_cast; field_simp [h24, hsh]
        rw [hsplit]
        congr 1
        simp only [Complex.normSq_apply, Complex.add_re, Complex.add_im, Complex.mul_re,
          Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, Complex.I_re, Complex.I_im]
        ring
      rw [hnormC]
      push_cast; ring
    · intro k2 _ hkne
      rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
        hint k1 k2 b1 hb1 b2 hb2]
      refine sum_eq_zero fun b1 hb1 ↦ ?_
      rw [integral_finsetSum _ fun b2 hb2 ↦ hint k1 k2 b1 hb1 b2 hb2]
      refine sum_eq_zero fun b2 _ ↦ ?_
      rw [integral_const_mul, muAlpha2,
        integral_prod_mul
          (dyadBinAtom u1 b1 (((k2 : ℤ) - (mCenter : ℤ)) - ((k1 : ℤ) - (mCenter : ℤ))))
          (dyadBinAtom u2 b2
            ((1 - ((k2 : ℤ) - (mCenter : ℤ))) - (1 - ((k1 : ℤ) - (mCenter : ℤ))))),
        integral_dyadBinAtom_muAlpha hα₁ hu1 (mem_range.1 hb1),
        ite_eq_right (by omega), zero_mul, mul_zero]
    · intro hnot; exact (hnot hk1).elim
  rw [sum_congr rfl hk_diag]
  simp_rw [← Complex.ofReal_sum]
  rw [Complex.ofReal_re]
  rw [sum_comm]
  refine sum_congr rfl fun b1 _ ↦ ?_
  rw [sum_comm]
  refine sum_congr rfl fun b2 _ ↦ ?_
  rw [← mul_sum]

/-- **Exact 1st-coordinate conditional projection energy formula** for `scaledWideCellFn`
(`low` in `verify_reflected_tail` of `check.py`, lines 318–359):
for any `i₁ = (p₁, q₁)` whose charge `(p₁ : ℤ) - q₁` lies in
`[-mCenter, nModes - mCenter)`, `∫ ‖condCoeff1 α₁ i₁ F z₂‖ ^ 2 ∂(muAlpha α₂)` equals the
`u₂`-bin-mass-weighted sum of squared 1D Laguerre contractions along `u₁`. -/
theorem integral_norm_condCoeff1_scaledWideCellFn_sq
    {α₁ α₂ : ℝ} (hα₁ : 0 < α₁) (hα₂ : 0 < α₂)
    (shExtra : ℕ) {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) (i₁ : ℕ × ℕ)
    (hrange : -(mCenter : ℤ) ≤ (i₁.1 : ℤ) - i₁.2 ∧
      (i₁.1 : ℤ) - i₁.2 < (nModes : ℤ) - (mCenter : ℤ)) :
    let F := scaledWideCellFn shExtra u1 u2 lut1 lut2 nModes mCenter creArr cimArr
    let n1B := u1.size - 1
    let n2B := u2.size - 1
    let mSigned : ℤ := (i₁.1 : ℤ) - i₁.2
    let idxM := (mSigned + (mCenter : ℤ)).toNat
    let a := mSigned.natAbs
    let n1 := min i₁.1 i₁.2
    ∫ z₂, ‖condCoeff1 α₁ i₁ F z₂‖ ^ 2 ∂(muAlpha α₂) =
      ∑ b2 ∈ range n2B, weightedBinMass α₂ u2 b2 *
        ((∑ b1 ∈ range n1B,
            normLagBin α₁ u1 a n1 b1 *
              cellSliceReal shExtra n1B n2B creArr idxM b1 b2) ^ 2 +
          (∑ b1 ∈ range n1B,
            normLagBin α₁ u1 a n1 b1 *
              cellSliceReal shExtra n1B n2B cimArr idxM b1 b2) ^ 2) := by
  intro F n1B n2B mSigned idxM a n1
  have := isProbabilityMeasure_muAlpha hα₁
  have := isProbabilityMeasure_muAlpha hα₂
  have hidxM_lt : idxM < nModes := by omega
  -- Compute `condCoeff1 α₁ i₁ F z₂` explicitly as a disjoint sum over `b2 ∈ range n2B`
  let c_b2 : ℕ → ℂ := fun b2 ↦
    ((∑ b1 ∈ range n1B,
        normLagBin α₁ u1 a n1 b1 *
          cellSliceReal shExtra n1B n2B creArr idxM b1 b2 : ℝ) : ℂ) +
      ((∑ b1 ∈ range n1B,
        normLagBin α₁ u1 a n1 b1 *
          cellSliceReal shExtra n1B n2B cimArr idxM b1 b2 : ℝ) : ℂ) *
        Complex.I
  have hcond_eq : ∀ z₂ : ℂ,
      condCoeff1 α₁ i₁ F z₂ =
        ∑ b2 ∈ range n2B, c_b2 b2 * dyadBinAtom u2 b2 (1 - mSigned) z₂ := fun z₂ ↦ by
    unfold condCoeff1
    have hpt : ∀ z₁ : ℂ,
        conj (hfunAlpha α₁ i₁ z₁) * F (z₁, z₂) =
          ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
            ((wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
                (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
              dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂) *
              (conj (hfunAlpha α₁ i₁ z₁) *
                dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁) := fun z₁ ↦ by
      dsimp only [F, n1B, n2B]
      rw [scaledWideCellFn_eq_sum_atoms shExtra hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr
        (z₁, z₂), mul_sum]
      refine sum_congr rfl fun k _ ↦ ?_
      rw [mul_sum]
      refine sum_congr rfl fun b1 _ ↦ ?_
      rw [mul_sum]
      exact sum_congr rfl fun b2 _ ↦ by ring
    simp_rw [hpt]
    have hint1 : ∀ k : ℕ, ∀ b1 ∈ range n1B, ∀ b2 ∈ range n2B,
        Integrable (fun z₁ ↦
          ((wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) /
              (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
            dyadBinAtom u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂) *
            (conj (hfunAlpha α₁ i₁ z₁) *
              dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁)) (muAlpha α₁) := by
      intro k b1 _ b2 _
      exact ((memLp_hfunAlpha hα₁ i₁).star.integrable_mul
        (MemLp.of_bound (p := 2)
          (measurable_dyadBinAtom u1 b1 ((k : ℤ) - (mCenter : ℤ))).aestronglyMeasurable 1
          (Filter.Eventually.of_forall
            (norm_dyadBinAtom_le u1 b1 ((k : ℤ) - (mCenter : ℤ)))))).const_mul _
    rw [integral_finsetSum _ fun k _ ↦ integrable_finsetSum _ fun b1 hb1 ↦
      integrable_finsetSum _ fun b2 hb2 ↦ hint1 k b1 hb1 b2 hb2]
    rw [sum_eq_single idxM]
    · rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
        hint1 idxM b1 hb1 b2 hb2]
      have hm_idx : (idxM : ℤ) - (mCenter : ℤ) = mSigned := by omega
      have hb1_eval : ∀ b1 ∈ range n1B,
          (∫ z₁, ∑ b2 ∈ range n2B,
            ((wideCoeffC (n1B * n2B) creArr cimArr idxM (n2B * b1 + b2) /
                (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
              dyadBinAtom u2 b2 (1 - ((idxM : ℤ) - (mCenter : ℤ))) z₂) *
              (conj (hfunAlpha α₁ i₁ z₁) *
                dyadBinAtom u1 b1 ((idxM : ℤ) - (mCenter : ℤ)) z₁) ∂(muAlpha α₁)) =
          ∑ b2 ∈ range n2B,
            ((normLagBin α₁ u1 a n1 b1 : ℝ) : ℂ) *
              (wideCoeffC (n1B * n2B) creArr cimArr idxM (n2B * b1 + b2) /
                (((2 : ℝ) ^ shExtra : ℝ) : ℂ)) *
              dyadBinAtom u2 b2 (1 - mSigned) z₂ := by
        intro b1 hb1
        rw [integral_finsetSum _ fun b2 hb2 ↦ hint1 idxM b1 hb1 b2 hb2]
        refine sum_congr rfl fun b2 _ ↦ ?_
        rw [integral_const_mul,
          integral_hfunAlpha_dyadBinAtom hα₁ hu1 i₁.1 i₁.2 b1 (mem_range.1 hb1),
          ite_eq_left hm_idx, hm_idx]
        dsimp only [a, n1, mSigned]
        ring
      rw [sum_congr rfl hb1_eval, sum_comm]
      refine sum_congr rfl fun b2 hb2 ↦ ?_
      have hb2_lt : b2 < n2B := mem_range.1 hb2
      rw [← sum_mul]
      congr 1
      dsimp only [c_b2, wideCoeffC, cellSliceReal]
      rw [Complex.ofReal_sum, Complex.ofReal_sum, sum_mul, ← sum_add_distrib]
      refine sum_congr rfl fun b1 hb1 ↦ ?_
      have hb1_lt : b1 < n1B := mem_range.1 hb1
      rw [ite_eq_left ⟨hb1_lt, hb2_lt⟩, ite_eq_left ⟨hb1_lt, hb2_lt⟩,
        pow_add (2 : ℝ) 24 shExtra]
      have h24 : (((2 : ℝ) ^ 24 : ℝ) : ℂ) ≠ 0 := by norm_num
      have hsh : (((2 : ℝ) ^ shExtra : ℝ) : ℂ) ≠ 0 :=
        Complex.ofReal_ne_zero.2 (by positivity)
      push_cast; field_simp [h24, hsh]
    · intro k _ hkne
      rw [integral_finsetSum _ fun b1 hb1 ↦ integrable_finsetSum _ fun b2 hb2 ↦
        hint1 k b1 hb1 b2 hb2]
      refine sum_eq_zero fun b1 hb1 ↦ ?_
      rw [integral_finsetSum _ fun b2 hb2 ↦ hint1 k b1 hb1 b2 hb2]
      refine sum_eq_zero fun b2 _ ↦ ?_
      rw [integral_const_mul,
        integral_hfunAlpha_dyadBinAtom hα₁ hu1 i₁.1 i₁.2 b1 (mem_range.1 hb1),
        ite_eq_right (by omega), mul_zero]
    · intro hnot; exact (hnot (mem_range.2 hidxM_lt)).elim
  -- Square and integrate over `z₂ ~ muAlpha α₂` using disjointness of `dyadBinAtom u2 b2`
  have hsq_pt : ∀ z₂ : ℂ,
      ‖condCoeff1 α₁ i₁ F z₂‖ ^ 2 =
        ∑ b2 ∈ range n2B,
          ‖c_b2 b2‖ ^ 2 * ‖dyadBinAtom u2 b2 (1 - mSigned) z₂‖ ^ 2 := by
    intro z₂
    rw [hcond_eq z₂]
    by_cases hex : ∃ b2 ∈ range n2B, dyadBinAtom u2 b2 (1 - mSigned) z₂ ≠ 0
    · obtain ⟨b₀, hb₀, hne₀⟩ := hex
      have hsingle1 : ∑ b2 ∈ range n2B, c_b2 b2 * dyadBinAtom u2 b2 (1 - mSigned) z₂ =
          c_b2 b₀ * dyadBinAtom u2 b₀ (1 - mSigned) z₂ := by
        refine sum_eq_single b₀ (fun b2 hb2 hne ↦ ?_) (fun hnot ↦ (hnot hb₀).elim)
        rcases dyadBinAtom_disjoint hu2 (mem_range.1 hb₀) (mem_range.1 hb2) (Ne.symm hne)
          (1 - mSigned) (1 - mSigned) z₂ with h0 | h0
        · exact (hne₀ h0).elim
        · rw [h0, mul_zero]
      have hsingle2 : ∑ b2 ∈ range n2B,
            ‖c_b2 b2‖ ^ 2 * ‖dyadBinAtom u2 b2 (1 - mSigned) z₂‖ ^ 2 =
          ‖c_b2 b₀‖ ^ 2 * ‖dyadBinAtom u2 b₀ (1 - mSigned) z₂‖ ^ 2 := by
        refine sum_eq_single b₀ (fun b2 hb2 hne ↦ ?_) (fun hnot ↦ (hnot hb₀).elim)
        rcases dyadBinAtom_disjoint hu2 (mem_range.1 hb₀) (mem_range.1 hb2) (Ne.symm hne)
          (1 - mSigned) (1 - mSigned) z₂ with h0 | h0
        · exact (hne₀ h0).elim
        · rw [h0, norm_zero, zero_pow (by norm_num), mul_zero]
      rw [hsingle1, hsingle2, norm_mul, mul_pow]
    · push Not at hex
      have hs1 : ∑ b2 ∈ range n2B, c_b2 b2 * dyadBinAtom u2 b2 (1 - mSigned) z₂ = 0 :=
        sum_eq_zero fun b2 hb2 ↦ by rw [hex b2 hb2, mul_zero]
      have hs2 : ∑ b2 ∈ range n2B,
          ‖c_b2 b2‖ ^ 2 * ‖dyadBinAtom u2 b2 (1 - mSigned) z₂‖ ^ 2 = 0 :=
        sum_eq_zero fun b2 hb2 ↦ by rw [hex b2 hb2, norm_zero, zero_pow (by norm_num), mul_zero]
      rw [hs1, hs2, norm_zero, zero_pow (by norm_num)]
  simp_rw [hsq_pt]
  have hint_b2 : ∀ b2 ∈ range n2B,
      Integrable (fun z₂ ↦ ‖c_b2 b2‖ ^ 2 * ‖dyadBinAtom u2 b2 (1 - mSigned) z₂‖ ^ 2)
        (muAlpha α₂) := fun b2 _ ↦
    ((MemLp.of_bound (p := 2)
      (measurable_dyadBinAtom u2 b2 (1 - mSigned)).aestronglyMeasurable 1
      (Filter.Eventually.of_forall (norm_dyadBinAtom_le u2 b2 (1 - mSigned)))).integrable_norm_pow
      (by norm_num)).const_mul _
  rw [integral_finsetSum (range n2B) hint_b2]
  refine sum_congr rfl fun b2 hb2 ↦ ?_
  rw [integral_const_mul, integral_norm_dyadBinAtom_sq hα₂ hu2 (mem_range.1 hb2) (1 - mSigned)]
  have hnorm_c : ‖c_b2 b2‖ ^ 2 =
      (∑ b1 ∈ range n1B,
          normLagBin α₁ u1 a n1 b1 * cellSliceReal shExtra n1B n2B creArr idxM b1 b2) ^ 2 +
        (∑ b1 ∈ range n1B,
          normLagBin α₁ u1 a n1 b1 * cellSliceReal shExtra n1B n2B cimArr idxM b1 b2) ^ 2 := by
    dsimp only [c_b2]
    rw [← Complex.normSq_eq_norm_sq]
    simp [Complex.normSq_apply, sq]
  rw [hnorm_c, mul_comm]

lemma RtGen_neg_reflPoly (s₁ s₂ : ℝ) (z : ℂ) :
    RtGen 1 0 1 (-reflPoly s₁) (reflPoly s₂) z =
      ⟨-reflCubic s₁ z, 0, reflCubic s₂ z⟩ := by
  simp only [RtGen, reflPoly, reflCubic, map_neg, map_sub, map_mul, Polynomial.aeval_C,
    Polynomial.aeval_X, Complex.coe_algebraMap]
  congr 1 <;> (push_cast; ring)

lemma l1_neg_eq (P : ℝ[X]) : l1 (-P) = l1 P := by
  have h : -P = C (-1 : ℝ) * P := by simp
  have h1 : l1 (-P) ≤ l1 P := by
    rw [h]; exact (l1_mul_le _ _).trans_eq (by rw [l1_C]; norm_num)
  have h2 : l1 P ≤ l1 (-P) := by
    conv_lhs => rw [← neg_neg P]
    have h' : -(-P) = C (-1 : ℝ) * (-P) := by simp
    rw [h']; exact (l1_mul_le _ _).trans_eq (by rw [l1_C]; norm_num)
  exact le_antisymm h1 h2

private lemma norm_polyKernel_real_le_one_dw {P : ℝ[X]} (hP : l1 P ≤ 1)
    {t : ℝ} (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    ‖polyKernel P (t : ℂ)‖ ≤ 1 := by
  rw [HardyReal.polyKernel_real P ht0, Complex.norm_real, Real.norm_eq_abs]
  exact (HardyReal.abs_mul_eval_le hP ht0 ht1).trans ht1

private lemma detCost1_pos_dw {α : ℝ} (hα0 : 0 < α) (hα2 : α < 2) (u : ℝ) :
    0 < detCost1 α u := by
  unfold detCost1
  have h1 : 0 < 1 - α / 2 := by linarith
  have h2 : 0 ≤ α / 2 * u ^ 2 := by positivity
  positivity

private lemma tsum_abs_two_split_le_dw (K : ℕ) {f g₁ g₂ : ℕ → ℝ}
    (hsplit : ∀ j, f j = g₁ j + g₂ j)
    (hs₁ : Summable fun j ↦ |g₁ j|) (hs₂ : Summable fun j ↦ |g₂ j|)
    {T₁ T₂ : ℝ}
    (hT₁ : ∑' n, |g₁ (n + K)| ≤ T₁) (hT₂ : ∑' n, |g₂ (n + K)| ≤ T₂) :
    ∑' n, |f (n + K)| ≤ T₁ + T₂ := by
  have hs₁' : Summable fun n ↦ |g₁ (n + K)| := (summable_nat_add_iff K).2 hs₁
  have hs₂' : Summable fun n ↦ |g₂ (n + K)| := (summable_nat_add_iff K).2 hs₂
  have hpt : ∀ n, |f (n + K)| ≤ |g₁ (n + K)| + |g₂ (n + K)| := fun n ↦ by
    rw [hsplit]; exact abs_add_le _ _
  have hst : Summable fun n ↦ |f (n + K)| :=
    Summable.of_nonneg_of_le (fun _ ↦ abs_nonneg _) hpt (hs₁'.add hs₂')
  exact (hst.tsum_le_tsum hpt (hs₁'.add hs₂')).trans
    ((hs₁'.tsum_add hs₂').le.trans (add_le_add hT₁ hT₂))

/-- **Signed reflected two-radius Hardy tail theorem** (`joint-cells §4`, `check.py`
`verify_reflected_tail`): exact signed counterpart of `reflected_two_radius_tail_le` for
`bivarKernel (-reflPoly s₁) (reflPoly s₂) (energy (hFL.toLp F))`, using the negative-sign branch
`(reflCubic_sphere_admissible1_and_detCost1 ...).2.1 : Admissible1 α₁ (-reflCubic s₁ z)`. -/
theorem neg_reflected_two_radius_tail_le
    {s₁ s₂ α₁ α₂ α' ρ ρ' : ℝ}
    (hs₁0 : 0 ≤ s₁) (hs₁1 : s₁ ≤ 1) (hs₂0 : 0 ≤ s₂) (hs₂1 : s₂ ≤ 1)
    (hα₁0 : 0 < α₁) (hα₁1 : α₁ < 1)
    (hα₂0 : 0 < α₂) (hα₂1 : α₂ < 1)
    (hα'0 : 0 < α') (hα'1 : α' < 1)
    (hρ1 : 1 < ρ) (hρ'1 : 1 < ρ')
    (hb₁_0 : 0 < (1 - s₁) * ρ ^ 3) (hba₁ : (1 - s₁) * ρ ^ 3 < s₁ * ρ)
    (hab₁_1 : s₁ * ρ - (1 - s₁) * ρ ^ 3 < 1)
    (hgate₁ : 4 * α₁ * (s₁ * ρ) * ((1 - s₁) * ρ ^ 3) ≤
      (1 - α₁) * (s₁ * ρ - 9 * ((1 - s₁) * ρ ^ 3)))
    (hb₂_0 : 0 < (1 - s₂) * ρ ^ 3) (hba₂ : (1 - s₂) * ρ ^ 3 < s₂ * ρ)
    (hab₂_1 : s₂ * ρ - (1 - s₂) * ρ ^ 3 < 1)
    (hgate₂ : 4 * α₂ * (s₂ * ρ) * ((1 - s₂) * ρ ^ 3) ≤
      (1 - α₂) * (s₂ * ρ - 9 * ((1 - s₂) * ρ ^ 3)))
    (hb'_0 : 0 < (1 - s₂) * ρ' ^ 3) (hba' : (1 - s₂) * ρ' ^ 3 < s₂ * ρ')
    (hab'_1 : s₂ * ρ' - (1 - s₂) * ρ' ^ 3 < 1)
    (hgate' : 4 * α' * (s₂ * ρ') * ((1 - s₂) * ρ' ^ 3) ≤
      (1 - α') * (s₂ * ρ' - 9 * ((1 - s₂) * ρ' ^ 3)))
    {F : ℂ × ℂ → ℂ} (hFm : Measurable F) (hF1 : ∀ u, ‖F u‖ ≤ 1)
    (hFch : ∀ c u, ‖c‖ = 1 → F (rot2 c u) = c * F u)
    {d K : ℕ} {S₁ : Finset (ℕ × ℕ)} (hS₁_deg : ∀ i ∈ S₁, i.1 + i.2 ≤ d)
    {D_cap E_res C_poly T_res T_poly : ℝ}
    (hD0 : 0 ≤ D_cap) (hTres0 : 0 ≤ T_res) (hTpoly0 : 0 ≤ T_poly)
    (hD_le : detCost1 α₁ (s₁ * ρ - (1 - s₁) * ρ ^ 3) *
      detCost1 α₂ (s₂ * ρ - (1 - s₂) * ρ ^ 3) ≤ D_cap)
    (hEres : ∫ u, ‖condRes1 α₁ S₁ F u‖ ^ 2 ∂(muAlpha2 α₁ α₂) ≤ E_res)
    (hCpoly_le : 3 * (detCost1 α' 0 / α₁) ≤ C_poly)
    (hcmp_res : (D_cap * E_res) ^ 2 * ρ⁻¹ ^ (2 * (2 * K + 1)) ≤
      T_res ^ 2 * (1 - ρ⁻¹ ^ 4))
    (hcmp_poly : (C_poly * (s₁ * ρ' + (1 - s₁) * ρ' ^ 3) ^ d) ^ 2 *
        ρ'⁻¹ ^ (2 * (2 * K + 1)) ≤
      T_poly ^ 2 * (1 - ρ'⁻¹ ^ 4)) :
    let hFL : MemLp F 2 mu2 :=
      MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
    ∑' n, |bivarKernel (-reflPoly s₁) (reflPoly s₂) (energy (hFL.toLp F)) (n + K)| ≤
      T_res + T_poly := by
  intro hFL
  let P₁ := -reflPoly s₁
  let P₂ := reflPoly s₂
  have hP₁ : l1 P₁ ≤ 1 := by
    dsimp only [P₁]; rw [l1_neg_eq]; exact l1_reflPoly_le_one hs₁0 hs₁1
  have hP₂ : l1 P₂ ≤ 1 := l1_reflPoly_le_one hs₂0 hs₂1
  have hρ0 : 0 < ρ := zero_lt_one.trans hρ1
  have hρ'0 : 0 < ρ' := zero_lt_one.trans hρ'1
  have hdiff_neg_rc1 : Differentiable ℂ (fun z ↦ -reflCubic s₁ z) :=
    (differentiable_reflCubic s₁).neg
  let L : ℂ × ℂ → ℂ := condProj1 α₁ S₁ F
  let E : ℂ × ℂ → ℂ := condRes1 α₁ S₁ F
  have hLm : Measurable L := measurable_condProj1 α₁ S₁ hFm
  have hEm : Measurable E := measurable_condRes1 α₁ S₁ hFm
  have := isProbabilityMeasure_muAlpha2 hα₁0 hα₂0
  obtain ⟨hc_int_2, _, _⟩ :=
    integral_norm_condRes1_sq (α₂ := α₂) hα₁0 hα₂0 S₁ hFm hF1
  have hLL_12 : MemLp L 2 (muAlpha2 α₁ α₂) := by
    refine memLp_sum_finset S₁ _ fun i hi ↦ ?_
    have := isProbabilityMeasure_muAlpha hα₂0
    have hci : MemLp (condCoeff1 α₁ i F) 2 (muAlpha α₂) :=
      (memLp_two_iff_integrable_sq_norm
        (measurable_condCoeff1 α₁ i hFm).aestronglyMeasurable).2 (hc_int_2 i hi)
    have hp := memLp_prod_mul (memLp_hfunAlpha hα₁0 i) hci
    unfold muAlpha2
    simpa only [mul_comm] using hp
  have hFL_12 : MemLp F 2 (muAlpha2 α₁ α₂) :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hEL_12 : MemLp E 2 (muAlpha2 α₁ α₂) := hFL_12.sub hLL_12
  have hEi_12 : Integrable (fun u ↦ ‖E u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hEL_12.integrable_norm_pow (by norm_num)
  have hEL_mu2 : MemLp E 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm hEm.aestronglyMeasurable).2
      (integral_norm_sq_mu2_le hα₁0 hα₁1.le hα₂0 hα₂1.le hEm hEi_12).1
  have hLi_12 : Integrable (fun u ↦ ‖L u‖ ^ 2) (muAlpha2 α₁ α₂) :=
    hLL_12.integrable_norm_pow (by norm_num)
  have hLL_mu2 : MemLp L 2 mu2 :=
    (memLp_two_iff_integrable_sq_norm hLm.aestronglyMeasurable).2
      (integral_norm_sq_mu2_le hα₁0 hα₁1.le hα₂0 hα₂1.le hLm hLi_12).1
  have := isProbabilityMeasure_muAlpha2 hα₁0 hα'0
  obtain ⟨hc_int_', _, _⟩ := integral_norm_condRes1_sq (α₂ := α') hα₁0 hα'0 S₁ hFm hF1
  have hLL_1' : MemLp L 2 (muAlpha2 α₁ α') := by
    refine memLp_sum_finset S₁ _ fun i hi ↦ ?_
    have := isProbabilityMeasure_muAlpha hα'0
    have hci : MemLp (condCoeff1 α₁ i F) 2 (muAlpha α') :=
      (memLp_two_iff_integrable_sq_norm
        (measurable_condCoeff1 α₁ i hFm).aestronglyMeasurable).2 (hc_int_' i hi)
    have hp := memLp_prod_mul (memLp_hfunAlpha hα₁0 i) hci
    unfold muAlpha2
    simpa only [mul_comm] using hp
  have hLi_1' : Integrable (fun u ↦ ‖L u‖ ^ 2) (muAlpha2 α₁ α') :=
    hLL_1'.integrable_norm_pow (by norm_num)
  have hFL_1' : MemLp F 2 (muAlpha2 α₁ α') :=
    MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
  have hFi_1' : Integrable (fun u ↦ ‖F u‖ ^ 2) (muAlpha2 α₁ α') :=
    hFL_1'.integrable_norm_pow (by norm_num)
  have hF_norm_1' : ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α') ≤ 1 := by
    calc ∫ u, ‖F u‖ ^ 2 ∂(muAlpha2 α₁ α')
        ≤ ∫ _u, (1 : ℝ) ^ 2 ∂(muAlpha2 α₁ α') :=
          integral_mono hFi_1' (integrable_const _)
            fun u ↦ pow_le_pow_left₀ (norm_nonneg _) (hF1 u) 2
      _ = 1 := by simp
  have hL_norm_1' : ∫ u, ‖L u‖ ^ 2 ∂(muAlpha2 α₁ α') ≤ 1 :=
    (integral_norm_condProj1_sq_le hα₁0 hα'0 S₁ hFm hF1).trans hF_norm_1'
  let F_lp := hFL.toLp F
  let E_lp := hEL_mu2.toLp E
  let L_lp := hLL_mu2.toLp L
  have hF_lp_eq : F_lp = E_lp + L_lp := by
    rw [← MemLp.toLp_add hEL_mu2 hLL_mu2]
    exact MemLp.toLp_congr hFL (hEL_mu2.add hLL_mu2)
      (Filter.Eventually.of_forall fun u ↦ by dsimp only [Pi.add_apply, E, L, condRes1]; ring)
  have hE_ch : ChargeOne E_lp :=
    chargeOne_toLp hEL_mu2 fun c u hc ↦ condRes1_rot2 hα₁0 S₁ hFch hc u
  have hL_ch : ChargeOne L_lp :=
    chargeOne_toLp hLL_mu2 fun c u hc ↦ condProj1_rot2 hα₁0 S₁ hFch hc u
  have hbk_split : ∀ j, bivarKernel P₁ P₂ (energy F_lp) j =
      bivarKernel P₁ P₂ (energy E_lp) j +
        bivarKernel P₁ P₂ (polyCross L_lp F_lp) j := fun j ↦ by
    have h := bivarKernel_energy_add P₁ P₂ hP₁ hP₂ E_lp L_lp j
    rwa [← hF_lp_eq] at h
  -- Part 1: residual `energy E_lp` on `sphere 0 ρ`
  have hs_res : Summable fun j ↦ |bivarKernel P₁ P₂ (energy E_lp) j| :=
    summable_abs_bivarKernel P₁ P₂ hP₁ hP₂ _ (summable_abs_energy E_lp)
  have hsph_r1 := reflCubic_sphere_admissible1_and_detCost1 hα₁0 hα₁1 hρ0
    hb₁_0 hba₁ hab₁_1 hgate₁
  have hsph_r2 := reflCubic_sphere_admissible1_and_detCost1 hα₂0 hα₂1 hρ0
    hb₂_0 hba₂ hab₂_1 hgate₂
  obtain ⟨r₁, hr₁, hadm_r1⟩ := exists_ball_admissible1_of_sphere hρ0
    hdiff_neg_rc1 fun z hz ↦ (hsph_r1 z hz).2.1
  obtain ⟨r₂, hr₂, hadm_r2⟩ := exists_ball_admissible1_of_sphere hρ0
    (differentiable_reflCubic s₂) fun z hz ↦ (hsph_r2 z hz).1
  let r_res := min r₁ r₂
  have hρ_rres : ρ < r_res := lt_min hr₁ hr₂
  have hdiff_res : DifferentiableOn ℂ
      (fun z ↦ HholPair E E ⟨-reflCubic s₁ z, 0, reflCubic s₂ z⟩)
      (Metric.ball 0 r_res) :=
    differentiableOn_HholPair_diag_weighted hα₁0 hα₂0 Metric.isOpen_ball
      hdiff_neg_rc1.differentiableOn
      (differentiable_reflCubic s₂).differentiableOn
      (fun z hz ↦ hadm_r1 z (Metric.ball_subset_ball (min_le_left _ _) hz))
      (fun z hz ↦ hadm_r2 z (Metric.ball_subset_ball (min_le_right _ _) hz))
      hEm hEm hEi_12 hEi_12
  have hTres_bound : ∑' n, |bivarKernel P₁ P₂ (energy E_lp) (n + K)| ≤ T_res := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hρ1 hρ_rres hTres0 hdiff_res hs_res
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp_res
    · have hp := norm_polyKernel_real_le_one_dw hP₁ ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one_dw hP₂ ht0.le ht1.le
      have hz : ‖(t : ℂ)‖ ≤ 1 := by
        rw [Complex.norm_real, Real.norm_of_nonneg ht0.le]; exact ht1.le
      have hBm := Bm_polyKernel hE_ch hP₁ hP₂ hz hp hq
      have hId := Bm_eq_HholPair_unsmoothed hEm hEm hEL_mu2 hEL_mu2 hP₁ hP₂ ht0 ht1 hp hq
      rw [RtGen_neg_reflPoly] at hId
      have hs := hasSum_radialKernel_real hs_res ht0.le ht1.le
      rwa [← hBm, hId] at hs
    · obtain ⟨-, ha1_neg, hdc1⟩ := hsph_r1 z hz
      obtain ⟨ha2, -, hdc2⟩ := hsph_r2 z hz
      have hschur := norm_HholPair_diag_le hα₁0 hα₂0 ha1_neg ha2 hEm hEm hEi_12 hEi_12
      rw [norm_neg] at hschur
      have hdc_prod :
          detCost1 α₁ ‖reflCubic s₁ z‖ * detCost1 α₂ ‖reflCubic s₂ z‖ ≤ D_cap :=
        (mul_le_mul hdc1 hdc2 (detCost1_pos_dw hα₂0 (by linarith) _).le
          (detCost1_pos_dw hα₁0 (by linarith) _).le).trans hD_le
      have hA0 : 0 ≤ ∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂) :=
        integral_nonneg fun _ ↦ sq_nonneg _
      calc ‖HholPair E E ⟨-reflCubic s₁ z, 0, reflCubic s₂ z⟩‖
          ≤ (detCost1 α₁ ‖reflCubic s₁ z‖ * detCost1 α₂ ‖reflCubic s₂ z‖) *
              (√(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) *
                √(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) := by
            simpa only [mul_assoc] using hschur
        _ ≤ D_cap *
              (√(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂)) *
                √(∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂))) :=
            mul_le_mul_of_nonneg_right hdc_prod (by positivity)
        _ = D_cap * ∫ u, ‖E u‖ ^ 2 ∂(muAlpha2 α₁ α₂) := by rw [Real.mul_self_sqrt hA0]
        _ ≤ D_cap * E_res := mul_le_mul_of_nonneg_left hEres hD0
  -- Part 2: polynomial block `polyCross L_lp F_lp` on `sphere 0 ρ'`
  have hs_poly : Summable fun j ↦ |bivarKernel P₁ P₂ (polyCross L_lp F_lp) j| :=
    summable_abs_bivarKernel P₁ P₂ hP₁ hP₂ _ (summable_abs_polyCross L_lp F_lp).1
  have hsph_p := reflCubic_sphere_admissible1_and_detCost1 hα'0 hα'1 hρ'0
    hb'_0 hba' hab'_1 hgate'
  obtain ⟨r_p, hr_p, hadm_p⟩ := exists_ball_admissible1_of_sphere hρ'0
    (differentiable_reflCubic s₂) fun z hz ↦ (hsph_p z hz).1
  let f_poly : ℂ → ℂ := fun z ↦
    wick1Pair (deg1Finset d) L F (-reflCubic s₁ z) (reflCubic s₂ z) +
      wick1Pair (deg1Finset d) F L (-reflCubic s₁ z) (reflCubic s₂ z) -
      wick1Pair (deg1Finset d) L L (-reflCubic s₁ z) (reflCubic s₂ z)
  have hdiff_poly : DifferentiableOn ℂ f_poly (Metric.ball 0 r_p) :=
    ((differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball
        (deg1Finset d)
        hdiff_neg_rc1.differentiableOn
        (differentiable_reflCubic s₂).differentiableOn hadm_p hLm hFm hLi_1' hFi_1').add
      (differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball
        (deg1Finset d)
        hdiff_neg_rc1.differentiableOn
        (differentiable_reflCubic s₂).differentiableOn hadm_p hFm hLm hFi_1' hLi_1')).sub
    (differentiableOn_wick1Pair_weighted hα₁0 hα₁1.le hα'0 Metric.isOpen_ball
      (deg1Finset d)
      hdiff_neg_rc1.differentiableOn
      (differentiable_reflCubic s₂).differentiableOn hadm_p hLm hLm hLi_1' hLi_1')
  have hvan_L : ∀ j : ℕ × ℕ, d < j.1 + j.2 → ∀ z₂, wickCoeff1 j L z₂ = 0 :=
    fun j hj z₂ ↦ wickCoeff1_condProj1_eq_zero_of_gt α₁ hS₁_deg F hj z₂
  have hTpoly_bound : ∑' n, |bivarKernel P₁ P₂ (polyCross L_lp F_lp) (n + K)| ≤ T_poly := by
    refine tsum_abs_odd_tail_le_of_sphere_bound hρ'1 hr_p hTpoly0 hdiff_poly hs_poly
      (fun t ht0 ht1 ↦ ?_) (fun z hz ↦ ?_) hcmp_poly
    · have hp := norm_polyKernel_real_le_one_dw hP₁ ht0.le ht1.le
      have hq := norm_polyKernel_real_le_one_dw hP₂ ht0.le ht1.le
      have hs := hasSum_bivarKernel_polyCross_real hE_ch hL_ch hP₁ hP₂ ht0.le ht1.le hp hq
      rw [← hF_lp_eq] at hs
      let pv := t * P₁.eval (t ^ 2)
      let qv := t * P₂.eval (t ^ 2)
      have hpR : polyKernel P₁ (t : ℂ) = (pv : ℂ) := HardyReal.polyKernel_real P₁ ht0.le
      have hqR : polyKernel P₂ (t : ℂ) = (qv : ℂ) := HardyReal.polyKernel_real P₂ ht0.le
      have hp1 : ‖(pv : ℂ)‖ ≤ 1 := by rwa [← hpR]
      have hq1 : ‖(qv : ℂ)‖ ≤ 1 := by rwa [← hqR]
      have hq_lt : |qv| < 1 :=
        lt_of_le_of_lt (HardyReal.abs_mul_eval_le hP₂ ht0.le ht1.le) ht1
      have hBm_cast : ∀ (A B : Lp ℂ 2 mu2), Bm hp hq A B = Bm hp1 hq1 A B := fun A B ↦ by
        have h1 := mehler_L2 hp hq A B
        have h2 := mehler_L2 hp1 hq1 A B
        refine h1.unique (h2.congr_fun fun i ↦ ?_)
        simp only [lam, hpR, hqR]
      rw [hBm_cast L_lp F_lp, hBm_cast F_lp L_lp, hBm_cast L_lp L_lp] at hs
      obtain ⟨hwLF, hwFL⟩ := Bm_eq_wick1Pair_real hLm hFm hLL_mu2 hFL hvan_L hp1 hq_lt hq1
      obtain ⟨hwLL, _⟩ := Bm_eq_wick1Pair_real hLm hLm hLL_mu2 hLL_mu2 hvan_L hp1 hq_lt hq1
      have hrc1 : (pv : ℂ) = -reflCubic s₁ (t : ℂ) := by
        dsimp only [pv, P₁, reflPoly, reflCubic]
        simp only [Polynomial.eval_neg, Polynomial.eval_sub, Polynomial.eval_mul,
          Polynomial.eval_C, Polynomial.eval_X]
        push_cast; ring
      have hrc2 : (qv : ℂ) = reflCubic s₂ (t : ℂ) := by
        dsimp only [qv, P₂, reflPoly, reflCubic]
        simp only [Polynomial.eval_sub, Polynomial.eval_mul, Polynomial.eval_C, Polynomial.eval_X]
        push_cast; ring
      rw [hwLF, hwFL, hwLL, hrc1, hrc2] at hs
      exact hs
    · obtain ⟨ha_p, -, -⟩ := hsph_p z hz
      let G := s₁ * ρ' + (1 - s₁) * ρ' ^ 3
      have hG1 : 1 ≤ G := by
        have hρ'3 : 1 ≤ ρ' ^ 3 := one_le_pow₀ hρ'1.le
        dsimp only [G]
        nlinarith [sub_nonneg.2 hs₁1]
      have hrc1_le : ‖-reflCubic s₁ z‖ ≤ G := by
        rw [norm_neg]
        rw [Metric.mem_sphere, dist_zero_right] at hz
        unfold reflCubic
        refine (norm_sub_le _ _).trans ?_
        rw [norm_mul, norm_mul, norm_pow, Complex.norm_of_nonneg hs₁0,
          Complex.norm_of_nonneg (sub_nonneg.2 hs₁1), hz]
      have hdeg_S : ∀ i ∈ deg1Finset d, i.1 + i.2 ≤ d := fun _ hi ↦ mem_deg1Finset_iff.1 hi
      have hα'2 : α' < 2 := by linarith
      have hdc0_pos : 0 < detCost1 α' 0 := detCost1_pos_dw hα'0 hα'2 0
      have hG0 : 0 ≤ G ^ d := pow_nonneg (zero_le_one.trans hG1) d
      have hw1 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hLm hFm hLi_1' hFi_1'
      have hw2 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hFm hLm hFi_1' hLi_1'
      have hw3 := norm_wick1Pair_le hα₁0 hα₁1.le hα'0 hα'2 hdeg_S hG1 hrc1_le ha_p
        hLm hLm hLi_1' hLi_1'
      have havg_le : ∀ {x y : ℝ}, x ≤ 1 → y ≤ 1 →
          detCost1 α' 0 * G ^ d * (α₁⁻¹ * (x + y) / 2) ≤
            (detCost1 α' 0 / α₁) * G ^ d :=
        fun {x y} hx hy ↦ by
          have hxy : α₁⁻¹ * (x + y) / 2 ≤ α₁⁻¹ := by
            have : (x + y) / 2 ≤ 1 := by linarith
            calc α₁⁻¹ * (x + y) / 2 = α₁⁻¹ * ((x + y) / 2) := by ring
              _ ≤ α₁⁻¹ * 1 := mul_le_mul_of_nonneg_left this (inv_nonneg.2 hα₁0.le)
              _ = α₁⁻¹ := mul_one _
          calc detCost1 α' 0 * G ^ d * (α₁⁻¹ * (x + y) / 2)
              ≤ detCost1 α' 0 * G ^ d * α₁⁻¹ :=
                mul_le_mul_of_nonneg_left hxy (mul_nonneg hdc0_pos.le hG0)
            _ = (detCost1 α' 0 / α₁) * G ^ d := by ring
      have hb1 : ‖wick1Pair (deg1Finset d) L F (-reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw1.trans (havg_le hL_norm_1' hF_norm_1')
      have hb2 : ‖wick1Pair (deg1Finset d) F L (-reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw2.trans (havg_le hF_norm_1' hL_norm_1')
      have hb3 : ‖wick1Pair (deg1Finset d) L L (-reflCubic s₁ z) (reflCubic s₂ z)‖ ≤
          (detCost1 α' 0 / α₁) * G ^ d := hw3.trans (havg_le hL_norm_1' hL_norm_1')
      dsimp only [f_poly]
      calc ‖wick1Pair (deg1Finset d) L F (-reflCubic s₁ z) (reflCubic s₂ z) +
              wick1Pair (deg1Finset d) F L (-reflCubic s₁ z) (reflCubic s₂ z) -
              wick1Pair (deg1Finset d) L L (-reflCubic s₁ z) (reflCubic s₂ z)‖
          ≤ ‖wick1Pair (deg1Finset d) L F (-reflCubic s₁ z) (reflCubic s₂ z) +
              wick1Pair (deg1Finset d) F L (-reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) L L (-reflCubic s₁ z) (reflCubic s₂ z)‖ :=
            norm_sub_le _ _
        _ ≤ ‖wick1Pair (deg1Finset d) L F (-reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) F L (-reflCubic s₁ z) (reflCubic s₂ z)‖ +
              ‖wick1Pair (deg1Finset d) L L (-reflCubic s₁ z) (reflCubic s₂ z)‖ :=
            add_le_add (norm_add_le _ _) le_rfl
        _ ≤ (detCost1 α' 0 / α₁) * G ^ d + (detCost1 α' 0 / α₁) * G ^ d +
              (detCost1 α' 0 / α₁) * G ^ d :=
            add_le_add (add_le_add hb1 hb2) hb3
        _ = (3 * (detCost1 α' 0 / α₁)) * G ^ d := by ring
        _ ≤ C_poly * G ^ d := mul_le_mul_of_nonneg_right hCpoly_le hG0
  exact tsum_abs_two_split_le_dw K hbk_split hs_res hs_poly hTres_bound hTpoly_bound

/-! ### 5. Multi-cutoff `ℓ¹`-perturbed convex Haagerup slope transfer -/

lemma isBound_mono {B₁ B₂ : ℝ} (hB : IsBound B₁) (hle : B₁ ≤ B₂) : IsBound B₂ := by
  intro m n A
  have hS0 : 0 ≤ scalarOpt A :=
    Real.sSup_nonneg fun _ ⟨_, _, _, _, hr⟩ ↦ hr ▸ norm_nonneg _
  exact (hB m n A).trans (mul_le_mul_of_nonneg_right hle hS0)

/-- **Multi-cutoff `ℓ¹`-perturbed convex Haagerup slope transfer**
(`verify_transfer_budgets` in `check.py`, lines 438–459):
combines `k` dominated channels `h p` with channel-specific head cutoffs `K p ≤ K_top`
(`0 < K_top`), approximate heads `h_hat p` (`h_hat p n = 0` for `K p ≤ n`), `ℓ¹` head error
budgets `∑_{n < K p} |h_hat p n - h p n| ≤ err p`, and Hardy tail caps
`∑'_n |h p (n + K p)| ≤ tl p` to certify `IsBound U` (`complexGrothendieckConstant ≤ U`). -/
theorem multi_cutoff_l1_transfer {k K_top : ℕ} (hKtop : 0 < K_top)
    {w : Fin k → ℝ} {K : Fin k → ℕ}
    {h h_hat : Fin k → ℕ → ℝ} {err tl : Fin k → ℝ}
    {lin_floor loss_ceil cost_ceil U : ℝ}
    (hw0 : ∀ p, 0 ≤ w p) (hw1 : ∑ p, w p = 1)
    (hK_le : ∀ p, K p ≤ K_top)
    (hs : ∀ p, Summable fun n ↦ |h p n|)
    (hdom : ∀ p, DominatedKernel (radialKernel (h p)))
    (hhat_zero : ∀ p n, K p ≤ n → h_hat p n = 0)
    (herr : ∀ p, ∑ n ∈ range (K p), |h_hat p n - h p n| ≤ err p)
    (htail : ∀ p, ∑' n, |h p (n + K p)| ≤ tl p)
    (hlin : lin_floor ≤ ∑ p, w p * h_hat p 0)
    (hloss : ∑ n ∈ Ico 1 K_top, |∑ p, w p * h_hat p n| ≤ loss_ceil)
    (hcost : ∑ p, w p * (err p + tl p) ≤ cost_ceil)
    (hslope_pos : 0 < lin_floor - loss_ceil - cost_ceil)
    (hU : 1 / (lin_floor - loss_ceil - cost_ceil) ≤ U) :
    IsBound U := by
  let H : ℕ → ℝ := fun n ↦ ∑ p, w p * h p n
  let H_hat : ℕ → ℝ := fun n ↦ ∑ p, w p * h_hat p n
  have hsH : Summable fun n ↦ |H n| := summable_convex_comb w hs
  have hdomH : DominatedKernel (radialKernel H) :=
    dominatedKernel_congr_ball (dominatedKernel_convex_comb hw0 hw1 hdom) fun _ hz ↦
      (radialKernel_convex_comb w hs hz).symm
  -- Per-channel unified budget at `K_top`
  have hchan_tot : ∀ p : Fin k,
      (∑ n ∈ range K_top, |h_hat p n - h p n|) + (∑' n, |h p (n + K_top)|) ≤
        err p + tl p := fun p ↦ by
    have hsplit_range : ∑ n ∈ range K_top, |h_hat p n - h p n| =
        (∑ n ∈ range (K p), |h_hat p n - h p n|) +
          ∑ n ∈ Ico (K p) K_top, |h p n| := by
      rw [← sum_range_add_sum_Ico _ (hK_le p)]
      congr 1
      refine sum_congr rfl fun n hn ↦ ?_
      rw [hhat_zero p n (mem_Ico.1 hn).1, zero_sub, abs_neg]
    have hsplit_tail : (∑ n ∈ Ico (K p) K_top, |h p n|) + (∑' n, |h p (n + K_top)|) =
        ∑' n, |h p (n + K p)| := by
      set d := K_top - K p
      have hKd : K_top = d + K p := by have := hK_le p; dsimp [d]; omega
      have hIco : ∑ n ∈ Ico (K p) K_top, |h p n| = ∑ m ∈ range d, |h p (m + K p)| := by
        rw [hKd, add_comm d (K p), sum_Ico_eq_sum_range, Nat.add_sub_cancel_left]
        exact sum_congr rfl fun m _ ↦ by rw [add_comm]
      have hts : (∑' n, |h p (n + K_top)|) = ∑' n, |h p ((n + d) + K p)| :=
        tsum_congr fun n ↦ by rw [hKd, add_assoc]
      rw [hIco, hts]
      exact ((summable_nat_add_iff (K p)).2 (hs p)).sum_add_tsum_nat_add d
    rw [hsplit_range, add_assoc, hsplit_tail]
    exact add_le_add (herr p) (htail p)
  -- Sum over channels weighted by `w p ≥ 0`
  have hcomb_err : (∑ n ∈ range K_top, |H_hat n - H n|) + (∑' n, |H (n + K_top)|) ≤
      cost_ceil := by
    have h1 : ∑ n ∈ range K_top, |H_hat n - H n| ≤
        ∑ p, w p * ∑ n ∈ range K_top, |h_hat p n - h p n| := by
      calc ∑ n ∈ range K_top, |H_hat n - H n|
          ≤ ∑ n ∈ range K_top, ∑ p, w p * |h_hat p n - h p n| := by
            refine sum_le_sum fun n _ ↦ ?_
            have hsub : H_hat n - H n = ∑ p, w p * (h_hat p n - h p n) := by
              dsimp only [H_hat, H]; rw [← sum_sub_distrib]
              exact sum_congr rfl fun p _ ↦ (mul_sub (w p) _ _).symm
            rw [hsub]
            refine (abs_sum_le_sum_abs _ _).trans (le_of_eq ?_)
            exact sum_congr rfl fun p _ ↦ by rw [abs_mul, abs_of_nonneg (hw0 p)]
        _ = ∑ p, w p * ∑ n ∈ range K_top, |h_hat p n - h p n| := by
            rw [sum_comm]; exact sum_congr rfl fun p _ ↦ (mul_sum ..).symm
    have h2 : ∑' n, |H (n + K_top)| ≤ ∑ p, w p * ∑' n, |h p (n + K_top)| := by
      refine Real.tsum_le_of_sum_range_le (fun _ ↦ abs_nonneg _) fun J ↦ ?_
      calc ∑ n ∈ range J, |H (n + K_top)|
          ≤ ∑ n ∈ range J, ∑ p, w p * |h p (n + K_top)| :=
            sum_le_sum fun n _ ↦ (abs_sum_le_sum_abs _ _).trans
              (le_of_eq (sum_congr rfl fun p _ ↦ by rw [abs_mul, abs_of_nonneg (hw0 p)]))
        _ = ∑ p, w p * ∑ n ∈ range J, |h p (n + K_top)| := by
            rw [sum_comm]; exact sum_congr rfl fun p _ ↦ (mul_sum ..).symm
        _ ≤ ∑ p, w p * ∑' n, |h p (n + K_top)| :=
            sum_le_sum fun p _ ↦ mul_le_mul_of_nonneg_left
              (((summable_nat_add_iff K_top).2 (hs p)).sum_le_tsum (range J)
                fun _ _ ↦ abs_nonneg _) (hw0 p)
    calc (∑ n ∈ range K_top, |H_hat n - H n|) + (∑' n, |H (n + K_top)|)
        ≤ (∑ p, w p * ∑ n ∈ range K_top, |h_hat p n - h p n|) +
            (∑ p, w p * ∑' n, |h p (n + K_top)|) := add_le_add h1 h2
      _ = ∑ p, w p *
            ((∑ n ∈ range K_top, |h_hat p n - h p n|) +
              (∑' n, |h p (n + K_top)|)) := by
          rw [← sum_add_distrib]; exact sum_congr rfl fun p _ ↦ (mul_add ..).symm
      _ ≤ ∑ p, w p * (err p + tl p) :=
          sum_le_sum fun p _ ↦ mul_le_mul_of_nonneg_left (hchan_tot p) (hw0 p)
      _ ≤ cost_ceil := hcost
  -- Apply `transfer` with `c := H_hat 0` and `δ := loss_ceil + cost_ceil`
  set c := H_hat 0
  set δ := loss_ceil + cost_ceil
  have hδ_lt_c : δ < c := by dsimp only [c, δ, H_hat]; linarith
  have hres_le : |H 0 - c| + ∑' n, |H (n + 1)| ≤ δ := by
    obtain ⟨M, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hKtop.ne'
    rw [residual_split H hsH c M]
    have hhead_split :
        ∑ n ∈ range (M + 1), |H n - if n = 0 then c else 0| ≤
          (∑ n ∈ Ico 1 (M + 1), |H_hat n|) + ∑ n ∈ range (M + 1), |H_hat n - H n| := by
      rw [sum_range_succ' _ M, sum_range_succ' (fun n ↦ |H_hat n - H n|) M]
      have hIco1 : ∑ n ∈ Ico 1 (M + 1), |H_hat n| = ∑ m ∈ range M, |H_hat (m + 1)| := by
        rw [sum_Ico_eq_sum_range, show M + 1 - 1 = M by omega]
        exact sum_congr rfl fun m _ ↦ by rw [add_comm 1 m]
      rw [hIco1]
      have h0 : |H 0 - if (0 : ℕ) = 0 then c else 0| = |H_hat 0 - H 0| := by
        rw [ite_eq_left rfl, abs_sub_comm]
      rw [h0]
      have hsum_m : ∑ m ∈ range M, |H (m + 1) - if m + 1 = 0 then c else 0| ≤
          (∑ m ∈ range M, |H_hat (m + 1)|) +
            ∑ m ∈ range M, |H_hat (m + 1) - H (m + 1)| := by
        rw [← sum_add_distrib]
        refine sum_le_sum fun m _ ↦ ?_
        rw [ite_eq_right (Nat.succ_ne_zero m), sub_zero]
        calc |H (m + 1)| = |H_hat (m + 1) - (H_hat (m + 1) - H (m + 1))| := by ring_nf
          _ ≤ |H_hat (m + 1)| + |H_hat (m + 1) - H (m + 1)| := abs_sub _ _
      linarith
    dsimp only [δ]
    linarith [hhead_split, hloss, hcomb_err]
  have hB1 : IsBound (1 / (c - δ)) := transfer H hsH hdomH hδ_lt_c hres_le
  refine isBound_mono hB1 (le_trans ?_ hU)
  refine one_div_le_one_div_of_le hslope_pos ?_
  dsimp only [c, δ, H_hat]
  linarith

end

end Grothe.Upper.Weighted
