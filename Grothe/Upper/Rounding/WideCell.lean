import Grothe.Upper.Kernel.WideCellKernel
import Grothe.Upper.Rounding.CellOverlapCore

set_option warningAsError true
set_option maxRecDepth 2000
set_option exponentiation.threshold 1024

/-!
# Soundness of `wideCellFn`, `sosAllOKWide`, `lagTableDyad256`, and `tigMuWideCheck`

Proves for arbitrary non-uniform dyadic radial meshes `u1, u2` (`r_i = u_i / 256 ∈ [0, 6]`) and
arbitrary Fourier mode counts `nModes` centered at `mCenter`:
* `measurable_wideCellFn : Measurable (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)`;
* `wideCellFn_rot2 : ‖c‖ = 1 → wideCellFn … (rot2 c u) = c * wideCellFn … u`;
* `norm_wideCellFn_le` & `memLp_wideCellFn` from `sosAllOKWide` and `binLUT256OK`;
* `tig_bivarKernel_eq_wide` reducing `bivarKernel (-R) R` to `onedTable (muTigWideOf …)`;
* `mem_muTigWideOf` enclosing all 251 moments via 1024-bit square-root-free Laguerre intervals.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper

open MeasureTheory ProbabilityTheory Finset Polynomial Complex Real
open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open scoped ComplexConjugate InnerProductSpace

noncomputable section

/-! ### 1. Dyadic radial bin lookup and `wideCellFn` definition -/

/-- Fine radial bin `⌊256 ‖z‖⌋₊` (`< 1536` when `‖z‖ < 6`). -/
def fineBin256 (z : ℂ) : ℕ := Nat.floor ((256 : ℝ) * ‖z‖)

/-- Non-uniform dyadic radial bin via precomputed `1536`-entry lookup table `lut`. -/
def dyadBin256 (lut : Array ℕ) (z : ℂ) : ℕ := lut.getD (fineBin256 z) 0

/-- Flattened cell index `n2Bins * dyadBin256 lut1 z₁ + dyadBin256 lut2 z₂`. -/
def wideCellIdx (n2Bins : ℕ) (lut1 lut2 : Array ℕ) (z₁ z₂ : ℂ) : ℕ :=
  n2Bins * dyadBin256 lut1 z₁ + dyadBin256 lut2 z₂

/-- Scaled complex Fourier coefficient `(cr + i ci) / 2²⁴` on `nCells` cells. -/
def wideCoeffC (nCells : ℕ) (creArr cimArr : Array Int) (k cell : ℕ) : ℂ :=
  (((getWideCoeff nCells creArr k cell : ℝ) : ℂ) +
    ((getWideCoeff nCells cimArr k cell : ℝ) : ℂ) * Complex.I) /
    (((2 : ℝ) ^ 24 : ℝ) : ℂ)

/-- Parametric wide-mode, non-uniform dyadic charge-one rounding map `wideCellFn`. -/
def wideCellFn (_u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) (u : ℂ × ℂ) : ℂ :=
  if u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖ then 0
  else
    let n1Bins := _u1.size - 1
    let n2Bins := u2.size - 1
    let nCells := n1Bins * n2Bins
    let w := ph u.1 * conj (ph u.2)
    let cell := wideCellIdx n2Bins lut1 lut2 u.1 u.2
    ph u.2 * conj w ^ mCenter * ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k

/-! ### 2. Measurability and Charge One -/

lemma measurable_fineBin256 : Measurable fineBin256 :=
  (measurable_const.mul continuous_norm.measurable).nat_floor

lemma measurable_dyadBin256 (lut : Array ℕ) : Measurable (dyadBin256 lut) :=
  (measurable_of_countable fun f => lut.getD f 0).comp measurable_fineBin256

lemma measurable_wideCellIdx (n2Bins : ℕ) (lut1 lut2 : Array ℕ) :
    Measurable fun u : ℂ × ℂ => wideCellIdx n2Bins lut1 lut2 u.1 u.2 := by
  unfold wideCellIdx
  exact (measurable_const.mul ((measurable_dyadBin256 lut1).comp measurable_fst)).add
    ((measurable_dyadBin256 lut2).comp measurable_snd)

theorem measurable_wideCellFn (u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) :
    Measurable (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) := by
  unfold wideCellFn
  have hS : MeasurableSet {u : ℂ × ℂ | u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖} := by
    have h1 : MeasurableSet {u : ℂ × ℂ | u.1 = 0} :=
      isClosed_eq continuous_fst continuous_const |>.measurableSet
    have h2 : MeasurableSet {u : ℂ × ℂ | u.2 = 0} :=
      isClosed_eq continuous_snd continuous_const |>.measurableSet
    have h3 : MeasurableSet {u : ℂ × ℂ | 6 ≤ ‖u.1‖} :=
      isClosed_le continuous_const (continuous_norm.comp continuous_fst) |>.measurableSet
    have h4 : MeasurableSet {u : ℂ × ℂ | 6 ≤ ‖u.2‖} :=
      isClosed_le continuous_const (continuous_norm.comp continuous_snd) |>.measurableSet
    exact h1.union (h2.union (h3.union h4))
  refine Measurable.ite hS measurable_const ?_
  have hph1 : Measurable fun u : ℂ × ℂ => ph u.1 := measurable_ph.comp measurable_fst
  have hph2 : Measurable fun u : ℂ × ℂ => ph u.2 := measurable_ph.comp measurable_snd
  have hw : Measurable fun u : ℂ × ℂ => ph u.1 * conj (ph u.2) :=
    hph1.mul (Complex.continuous_conj.measurable.comp hph2)
  set nCells := (u1.size - 1) * (u2.size - 1)
  set n2Bins := u2.size - 1
  have hsum : Measurable fun u : ℂ × ℂ =>
      ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k (wideCellIdx n2Bins lut1 lut2 u.1 u.2) *
        (ph u.1 * conj (ph u.2)) ^ k := by
    refine Finset.measurable_sum (range nModes) fun k _ => ?_
    have hc : Measurable fun u : ℂ × ℂ =>
        wideCoeffC nCells creArr cimArr k (wideCellIdx n2Bins lut1 lut2 u.1 u.2) :=
      (measurable_of_countable (wideCoeffC nCells creArr cimArr k)).comp
        (measurable_wideCellIdx n2Bins lut1 lut2)
    exact hc.mul (hw.pow_const k)
  exact (hph2.mul ((Complex.continuous_conj.measurable.comp hw).pow_const mCenter)).mul hsum

theorem wideCellFn_rot2 (u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr (rot2 c u) =
      c * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u := by
  have hc0 : c ≠ 0 := fun h0 => by simp [h0] at hc
  have hcc : c * conj c = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hc]; simp
  have hcond : (c * u.1 = 0 ∨ c * u.2 = 0 ∨ 6 ≤ ‖c * u.1‖ ∨ 6 ≤ ‖c * u.2‖) ↔
      (u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖) := by
    simp [mul_eq_zero, hc0, hc]
  have hbin : ∀ lut z, dyadBin256 lut (c * z) = dyadBin256 lut z := fun lut z => by
    simp [dyadBin256, fineBin256, hc]
  have hcell : ∀ n2B, wideCellIdx n2B lut1 lut2 (c * u.1) (c * u.2) =
      wideCellIdx n2B lut1 lut2 u.1 u.2 := fun n2B => by
    simp [wideCellIdx, hbin]
  have hph : ∀ z : ℂ, ph (c * z) = c * ph z := fun z => by
    simp only [ph, norm_mul, hc, one_mul]; ring
  have hw : ph (c * u.1) * conj (ph (c * u.2)) = ph u.1 * conj (ph u.2) := by
    rw [hph, hph, map_mul]
    calc (c * ph u.1) * (conj c * conj (ph u.2))
        = (c * conj c) * (ph u.1 * conj (ph u.2)) := by ring
      _ = ph u.1 * conj (ph u.2) := by rw [hcc, one_mul]
  unfold wideCellFn rot2
  dsimp only
  by_cases h : u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖
  · rw [ite_eq_left (hcond.2 h), ite_eq_left h, mul_zero]
  · rw [ite_eq_right (mt hcond.1 h), ite_eq_right h, hcell, hw, hph u.2]
    ring

/-! ### 3. Parametric Fejér–Riesz SOS Unit-Disk Soundness -/

private lemma norm_sq_poly_pair_le_sos_wide (nModes : ℕ) (cr ci qr qi : ℕ → ℤ) {w : ℂ} (hw : ‖w‖ = 1) :
    ‖∑ k ∈ range nModes, cellIntC cr ci k * w ^ k‖ ^ 2 ≤
      ((sumInt nModes (fun k =>
          mulSkipZero (cr k) (cr k) + mulSkipZero (ci k) (ci k) +
            mulSkipZero (qr k) (qr k) + mulSkipZero (qi k) (qi k)) +
        sumInt (nModes - 1) (fun m0 =>
          let m := m0 + 1
          let re_m := sumInt (nModes - m) fun d =>
            mulSkipZero (cr (d + m)) (cr d) + mulSkipZero (ci (d + m)) (ci d) +
              mulSkipZero (qr (d + m)) (qr d) + mulSkipZero (qi (d + m)) (qi d)
          let im_m := sumInt (nModes - m) fun d =>
            mulSkipZero (ci (d + m)) (cr d) - mulSkipZero (cr (d + m)) (ci d) +
              mulSkipZero (qi (d + m)) (qr d) - mulSkipZero (qr (d + m)) (qi d)
          2 * (Int.ofNat re_m.natAbs + Int.ofNat im_m.natAbs)) : ℤ) : ℝ) := by
  simp only [mulSkipZero_eq]
  set C := cellIntC cr ci
  set Q := cellIntC qr qi
  have hwc : w * conj w = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
  have hnorm_sum : ∀ F : ℕ → ℂ, ‖∑ k ∈ range nModes, F k * w ^ k‖ ^ 2 =
      ∑ a ∈ range nModes, ∑ b ∈ range nModes, ((F a * conj (F b)) * (w ^ a * conj w ^ b)).re := fun F => by
    rw [← Complex.normSq_eq_norm_sq]
    have h1 : Complex.normSq (∑ k ∈ range nModes, F k * w ^ k) =
        ((∑ k ∈ range nModes, F k * w ^ k) * conj (∑ k ∈ range nModes, F k * w ^ k)).re := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re]
    rw [h1]
    have hmul : (∑ k ∈ range nModes, F k * w ^ k) * conj (∑ k ∈ range nModes, F k * w ^ k) =
        ∑ a ∈ range nModes, ∑ b ∈ range nModes, (F a * conj (F b)) * (w ^ a * conj w ^ b) := by
      rw [sum_mul]
      refine sum_congr rfl fun a _ => ?_
      rw [map_sum, mul_sum]
      refine sum_congr rfl fun b _ => ?_
      rw [map_mul, map_pow]; ring
    rw [hmul, Complex.re_sum]
    exact sum_congr rfl fun a _ => Complex.re_sum _ _
  have hpair : ‖∑ k ∈ range nModes, C k * w ^ k‖ ^ 2 + ‖∑ k ∈ range nModes, Q k * w ^ k‖ ^ 2 =
      ∑ a ∈ range nModes, ∑ b ∈ range nModes,
        ((C a * conj (C b) + Q a * conj (Q b)) * (w ^ a * conj w ^ b)).re := by
    rw [hnorm_sum C, hnorm_sum Q, ← sum_add_distrib]
    refine sum_congr rfl fun a _ => ?_
    rw [← sum_add_distrib]
    refine sum_congr rfl fun b _ => ?_
    rw [← Complex.add_re, add_mul]
  set term : ℕ → ℕ → ℝ := fun a b =>
    ((C a * conj (C b) + Q a * conj (Q b)) * (w ^ a * conj w ^ b)).re
  have hsymm : ∀ a b, term b a = term a b := fun a b => by
    dsimp only [term]
    rw [← Complex.conj_re]
    congr 1
    simp only [map_mul, map_add, map_pow, Complex.conj_conj]
    ring
  have hsplit : ∑ a ∈ range nModes, ∑ b ∈ range nModes, term a b =
      (∑ k ∈ range nModes, term k k) +
        2 * ∑ m0 ∈ range (nModes - 1), ∑ d ∈ range (nModes - (m0 + 1)), term (d + (m0 + 1)) d := by
    suffices hgen : ∀ K : ℕ, ∑ a ∈ range K, ∑ b ∈ range K, term a b =
        (∑ k ∈ range K, term k k) +
          2 * ∑ m0 ∈ range (K - 1), ∑ d ∈ range (K - (m0 + 1)), term (d + (m0 + 1)) d from hgen nModes
    intro K
    induction K with
    | zero => simp
    | succ N ih =>
      rcases Nat.eq_zero_or_pos N with rfl | hN
      · simp
      · rw [sum_range_succ]
        have hrow : ∑ a ∈ range N, ∑ b ∈ range (N + 1), term a b =
            (∑ a ∈ range N, ∑ b ∈ range N, term a b) + ∑ a ∈ range N, term a N := by
          rw [← sum_add_distrib]
          exact sum_congr rfl fun a _ => sum_range_succ _ N
        have hlast : ∑ b ∈ range (N + 1), term N b = (∑ b ∈ range N, term N b) + term N N :=
          sum_range_succ _ N
        have hlast_symm : ∑ a ∈ range N, term a N = ∑ b ∈ range N, term N b :=
          sum_congr rfl fun b _ => hsymm N b
        rw [hrow, hlast, hlast_symm, ih, sum_range_succ (fun k => term k k) N]
        obtain ⟨M, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hN.ne'
        simp only [Nat.add_sub_cancel]
        rw [sum_range_succ (fun m0 => ∑ d ∈ range (M + 2 - (m0 + 1)), term (d + (m0 + 1)) d) M]
        have hM_last : ∑ d ∈ range (M + 2 - (M + 1)), term (d + (M + 1)) d = term (M + 1) 0 := by
          have : M + 2 - (M + 1) = 1 := by omega
          rw [this, sum_range_one, zero_add]
        have hM_prev : ∑ m0 ∈ range M, ∑ d ∈ range (M + 2 - (m0 + 1)), term (d + (m0 + 1)) d =
            (∑ m0 ∈ range M, ∑ d ∈ range (M + 1 - (m0 + 1)), term (d + (m0 + 1)) d) +
              ∑ m0 ∈ range M, term (M + 1) (M - m0) := by
          rw [← sum_add_distrib]
          refine sum_congr rfl fun m0 hm0 => ?_
          have := mem_range.1 hm0
          have hlen : M + 2 - (m0 + 1) = (M + 1 - (m0 + 1)) + 1 := by omega
          rw [hlen, sum_range_succ]
          congr 2 <;> omega
        have hrev : (∑ m0 ∈ range M, term (M + 1) (M - m0)) + term (M + 1) 0 =
            ∑ b ∈ range (M + 1), term (M + 1) b := by
          have h1 : ∑ m0 ∈ range M, term (M + 1) (M - m0) =
              ∑ k ∈ range M, term (M + 1) (k + 1) := by
            conv_lhs => rw [← sum_range_reflect]
            refine sum_congr rfl fun k hk => ?_
            have := mem_range.1 hk
            congr 1; omega
          rw [h1, ← sum_range_succ' (fun b => term (M + 1) b) M]
        simp only [Nat.succ_eq_add_one, Nat.add_sub_cancel] at ih hrow hlast hlast_symm ⊢
        rw [hM_last, hM_prev]
        linarith [hrev]
  have hdiag : ∀ k, term k k =
      ((cr k * cr k + ci k * ci k + qr k * qr k + qi k * qi k : ℤ) : ℝ) := fun k => by
    dsimp only [term, C, Q, cellIntC]
    have hwp : w ^ k * conj w ^ k = 1 := by rw [← mul_pow, hwc, one_pow]
    rw [hwp, mul_one]
    simp only [map_add, map_mul, Complex.conj_ofReal, Complex.conj_I,
      Complex.add_re, Complex.add_im, Complex.mul_re, Complex.mul_im,
      Complex.ofReal_re, Complex.ofReal_im,
      Complex.I_re, Complex.I_im, Complex.neg_re, Complex.neg_im]
    push_cast; ring
  have hoff : ∀ m0 ∈ range (nModes - 1),
      ∑ d ∈ range (nModes - (m0 + 1)), term (d + (m0 + 1)) d ≤
        (((Int.ofNat (sumInt (nModes - (m0 + 1)) fun d =>
            cr (d + (m0 + 1)) * cr d + ci (d + (m0 + 1)) * ci d +
              qr (d + (m0 + 1)) * qr d + qi (d + (m0 + 1)) * qi d).natAbs +
          Int.ofNat (sumInt (nModes - (m0 + 1)) fun d =>
            ci (d + (m0 + 1)) * cr d - cr (d + (m0 + 1)) * ci d +
              qi (d + (m0 + 1)) * qr d - qr (d + (m0 + 1)) * qi d).natAbs) : ℤ) : ℝ) := by
    intro m0 _
    set m := m0 + 1
    have hpow : ∀ d, w ^ (d + m) * conj w ^ d = w ^ m := fun d => by
      rw [pow_add, mul_right_comm, ← mul_pow, hwc, one_pow, one_mul]
    have hterm_d : ∀ d, term (d + m) d =
        (((cr (d + m) * cr d + ci (d + m) * ci d + qr (d + m) * qr d + qi (d + m) * qi d : ℤ) : ℝ) *
          (w ^ m).re -
         ((ci (d + m) * cr d - cr (d + m) * ci d + qi (d + m) * qr d - qr (d + m) * qi d : ℤ) : ℝ) *
          (w ^ m).im) := fun d => by
      dsimp only [term, C, Q, cellIntC]
      rw [hpow d]
      simp only [map_add, map_mul, Complex.conj_ofReal, Complex.conj_I,
        Complex.mul_re, Complex.mul_im, Complex.add_re, Complex.add_im,
        Complex.ofReal_re, Complex.ofReal_im,
        Complex.I_re, Complex.I_im, Complex.neg_re, Complex.neg_im]
      push_cast; ring
    simp_rw [hterm_d]
    rw [sum_sub_distrib, ← sum_mul, ← sum_mul, ← sumInt_cast, ← sumInt_cast]
    set R_int := sumInt (nModes - m) fun d =>
      cr (d + m) * cr d + ci (d + m) * ci d + qr (d + m) * qr d + qi (d + m) * qi d
    set I_int := sumInt (nModes - m) fun d =>
      ci (d + m) * cr d - cr (d + m) * ci d + qi (d + m) * qr d - qr (d + m) * qi d
    have hwm : ‖w ^ m‖ = 1 := by rw [norm_pow, hw, one_pow]
    have hre1 : |(w ^ m).re| ≤ 1 := (Complex.abs_re_le_norm (w ^ m)).trans_eq hwm
    have him1 : |(w ^ m).im| ≤ 1 := (Complex.abs_im_le_norm (w ^ m)).trans_eq hwm
    have habsR : ((Int.ofNat R_int.natAbs : ℤ) : ℝ) = |(R_int : ℝ)| := by
      rw [Int.ofNat_eq_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
    have habsI : ((Int.ofNat I_int.natAbs : ℤ) : ℝ) = |(I_int : ℝ)| := by
      rw [Int.ofNat_eq_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
    push_cast
    rw [habsR, habsI]
    have b1 : (R_int : ℝ) * (w ^ m).re ≤ |(R_int : ℝ)| := by
      calc (R_int : ℝ) * (w ^ m).re ≤ |(R_int : ℝ) * (w ^ m).re| := le_abs_self _
        _ = |(R_int : ℝ)| * |(w ^ m).re| := abs_mul _ _
        _ ≤ |(R_int : ℝ)| * 1 := mul_le_mul_of_nonneg_left hre1 (abs_nonneg _)
        _ = |(R_int : ℝ)| := mul_one _
    have b2 : -((I_int : ℝ) * (w ^ m).im) ≤ |(I_int : ℝ)| := by
      calc -((I_int : ℝ) * (w ^ m).im) ≤ |(I_int : ℝ) * (w ^ m).im| := neg_le_abs _
        _ = |(I_int : ℝ)| * |(w ^ m).im| := abs_mul _ _
        _ ≤ |(I_int : ℝ)| * 1 := mul_le_mul_of_nonneg_left him1 (abs_nonneg _)
        _ = |(I_int : ℝ)| := mul_one _
    linarith
  have hQ_nn : 0 ≤ ‖∑ k ∈ range nModes, Q k * w ^ k‖ ^ 2 := sq_nonneg _
  calc ‖∑ k ∈ range nModes, C k * w ^ k‖ ^ 2
      ≤ ‖∑ k ∈ range nModes, C k * w ^ k‖ ^ 2 + ‖∑ k ∈ range nModes, Q k * w ^ k‖ ^ 2 := by linarith
    _ = (∑ k ∈ range nModes, term k k) +
          2 * ∑ m0 ∈ range (nModes - 1), ∑ d ∈ range (nModes - (m0 + 1)), term (d + (m0 + 1)) d := by
        rw [hpair, hsplit]
    _ ≤ (∑ k ∈ range nModes, ((cr k * cr k + ci k * ci k + qr k * qr k + qi k * qi k : ℤ) : ℝ)) +
          2 * ∑ m0 ∈ range (nModes - 1),
            (((Int.ofNat (sumInt (nModes - (m0 + 1)) fun d =>
                cr (d + (m0 + 1)) * cr d + ci (d + (m0 + 1)) * ci d +
                  qr (d + (m0 + 1)) * qr d + qi (d + (m0 + 1)) * qi d).natAbs +
              Int.ofNat (sumInt (nModes - (m0 + 1)) fun d =>
                ci (d + (m0 + 1)) * cr d - cr (d + (m0 + 1)) * ci d +
                  qi (d + (m0 + 1)) * qr d - qr (d + (m0 + 1)) * qi d).natAbs) : ℤ) : ℝ) := by
        exact add_le_add (le_of_eq (sum_congr rfl fun k _ => hdiag k))
          (mul_le_mul_of_nonneg_left (sum_le_sum hoff) (by norm_num))
    _ = _ := by
        rw [Int.cast_add, sumInt_cast, sumInt_cast, mul_sum]
        exact congrArg (_ + ·) (sum_congr rfl fun m0 _ => by push_cast; ring)

lemma dyadEdges256_strictMono {u : Array ℕ} (hu : dyadEdges256OK u = true) :
    2 ≤ u.size ∧ u.getD 0 1 = 0 ∧ u.getD (u.size - 1) 0 = 1536 ∧
      ∀ ⦃i j : ℕ⦄, i < j → j < u.size → u.getD i 0 < u.getD j 0 := by
  unfold dyadEdges256OK at hu
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true, List.mem_range] at hu
  obtain ⟨⟨⟨h2, h0⟩, hlast⟩, hstep⟩ := hu
  refine ⟨h2, h0, hlast, ?_⟩
  intro i j hij hj
  induction j with
  | zero => omega
  | succ k ih =>
    rcases Nat.lt_or_eq_of_le (Nat.lt_succ_iff.1 hij) with hlt | rfl
    · exact (ih hlt (by omega)).trans (hstep k (by omega))
    · exact hstep i (by omega)

lemma dyadEdges256_le_1536 {u : Array ℕ} (hu : dyadEdges256OK u = true) {i : ℕ} (hi : i < u.size) :
    u.getD i 0 ≤ 1536 := by
  obtain ⟨h2, _, hlast, hmono⟩ := dyadEdges256_strictMono hu
  rcases Nat.eq_or_lt_of_le (Nat.lt_succ_iff.1 (show i < (u.size - 1) + 1 by omega)) with rfl | hlt
  · exact hlast.le
  · exact (hmono hlt (by omega)).le.trans hlast.le

private lemma array_getD_lt_wide {α : Type*} (xs : Array α) (i : ℕ) (d : α) (h : i < xs.size) :
    xs.getD i d = xs[i] := by
  simp [Array.getD, h]

lemma dyadBin256_spec {u lut : Array ℕ} (_hu : dyadEdges256OK u = true) (hlut : binLUT256OK u lut = true)
    {z : ℂ} (hz6 : ‖z‖ < 6) :
    let b := dyadBin256 lut z
    b < u.size - 1 ∧
      ((u.getD b 0 : ℝ) / 256 ≤ ‖z‖ ∧ ‖z‖ < (u.getD (b + 1) 0 : ℝ) / 256) := by
  dsimp only
  unfold binLUT256OK at hlut
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true, List.mem_range] at hlut
  obtain ⟨hlut_sz, hall⟩ := hlut
  set f := fineBin256 z
  have hf_lt : f < 1536 := by
    change fineBin256 z < 1536
    unfold fineBin256
    exact (Nat.floor_lt (mul_nonneg (by positivity) (norm_nonneg z))).2 (by push_cast; linarith)
  have hspec := hall f hf_lt
  have hget : lut.getD f (u.size - 1) = lut.getD f 0 := by
    rw [array_getD_lt_wide lut f _ (by omega), array_getD_lt_wide lut f _ (by omega)]
  rw [hget] at hspec
  obtain ⟨hb_lt, hub_le, hf_ub1⟩ := hspec
  have hub_eq : u.getD (lut.getD f 0) 1537 = u.getD (lut.getD f 0) 0 := by
    rw [array_getD_lt_wide u _ _ (by omega), array_getD_lt_wide u _ _ (by omega)]
  rw [hub_eq] at hub_le
  have hfl1 : (f : ℝ) ≤ 256 * ‖z‖ := Nat.floor_le (mul_nonneg (by positivity) (norm_nonneg z))
  have hfl2 : 256 * ‖z‖ < (f : ℝ) + 1 := Nat.lt_floor_add_one (256 * ‖z‖)
  have hubR : (u.getD (lut.getD f 0) 0 : ℝ) ≤ (f : ℝ) := by exact_mod_cast hub_le
  have hub1R : (f : ℝ) + 1 ≤ (u.getD (lut.getD f 0 + 1) 0 : ℝ) := by exact_mod_cast hf_ub1
  change lut.getD f 0 < u.size - 1 ∧
    ((u.getD (lut.getD f 0) 0 : ℝ) / 256 ≤ ‖z‖ ∧ ‖z‖ < (u.getD (lut.getD f 0 + 1) 0 : ℝ) / 256)
  exact ⟨hb_lt, ⟨by linarith, by linarith⟩⟩

theorem norm_wideCellFn_le {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos_ok : sosAllOKWide nModes ((u1.size - 1) * (u2.size - 1)) creArr cimArr qreArr qimArr = true)
    (u : ℂ × ℂ) :
    ‖wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u‖ ≤ 1 := by
  unfold wideCellFn
  split_ifs with h
  · simp
  · push Not at h
    obtain ⟨hz1, hz2, hr1, hr2⟩ := h
    have hph1 : ‖ph u.1‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz1)]
    have hph2 : ‖ph u.2‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz2)]
    set w := ph u.1 * conj (ph u.2)
    have hw : ‖w‖ = 1 := by rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
    have hb1 := (dyadBin256_spec hu1 hlut1 hr1).1
    have hb2 := (dyadBin256_spec hu2 hlut2 hr2).1
    set n1Bins := u1.size - 1
    set n2Bins := u2.size - 1
    set nCells := n1Bins * n2Bins
    set cell := wideCellIdx n2Bins lut1 lut2 u.1 u.2
    have hcell : cell < nCells := by
      dsimp only [cell, wideCellIdx, nCells]
      nlinarith
    have hsos : sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap := by
      unfold sosAllOKWide at hsos_ok
      simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hsos_ok
      exact hsos_ok.2 cell hcell
    have hsosR : ((sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell : ℤ) : ℝ) ≤
        ((2 : ℝ) ^ 24) ^ 2 := by
      have h1 : ((sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell : ℤ) : ℝ) ≤
          (sosCap : ℝ) := by exact_mod_cast hsos
      exact h1.trans_eq (by norm_num [sosCap])
    have hscale : ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k =
        (∑ k ∈ range nModes, cellIntC (fun k => getWideCoeff nCells creArr k cell)
          (fun k => getWideCoeff nCells cimArr k cell) k * w ^ k) / (((2 : ℝ) ^ 24 : ℝ) : ℂ) := by
      rw [div_eq_mul_inv, Finset.sum_mul]
      refine sum_congr rfl fun k _ => ?_
      simp only [wideCoeffC, cellIntC, div_eq_mul_inv]; ring
    rw [norm_mul, norm_mul, norm_pow, Complex.norm_conj, hph2, hw, one_pow, mul_one, one_mul,
      hscale, norm_div, Complex.norm_of_nonneg (by positivity), div_le_one (by positivity)]
    have hsq := (norm_sq_poly_pair_le_sos_wide nModes
      (fun k => getWideCoeff nCells creArr k cell) (fun k => getWideCoeff nCells cimArr k cell)
      (fun k => getWideCoeff nCells qreArr k cell) (fun k => getWideCoeff nCells qimArr k cell) hw).trans hsosR
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) (by norm_num : 2 ≠ 0)).1 hsq

theorem memLp_wideCellFn {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos_ok : sosAllOKWide nModes ((u1.size - 1) * (u2.size - 1)) creArr cimArr qreArr qimArr = true) :
    MemLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2 :=
  MemLp.of_bound (measurable_wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr).aestronglyMeasurable 1
    (Filter.Eventually.of_forall (norm_wideCellFn_le hu1 hu2 hlut1 hlut2 hsos_ok))

/-! ### 4. Polar Hermite–Laguerre Overlaps and `tig_bivarKernel_eq_wide` -/

def dyadLagInt (uArr : Array ℕ) (a n i : ℕ) : ℝ :=
  ∫ r in ((uArr.getD i 0 : ℝ) / 256)..((uArr.getD (i + 1) 0 : ℝ) / 256),
    2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2)

def wideModeOverlap (u1 u2 : Array ℕ) (mCenter : ℕ) (creArr cimArr : Array Int) (idxM n1 n2 : ℕ) : ℂ :=
  let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  let a := mSigned.natAbs
  let b := (1 - mSigned).natAbs
  let n1B := u1.size - 1
  let n2B := u2.size - 1
  let nCells := n1B * n2B
  ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
    wideCoeffC nCells creArr cimArr idxM (n2B * b1 + b2) *
      ((dyadLagInt u1 a n1 b1 * dyadLagInt u2 b n2 b2 : ℝ) : ℂ)

def muTigWideOf (u1 u2 : Array ℕ) (nModes mCenter : ℕ) (creArr cimArr : Array Int) (k : ℕ) : ℝ :=
  ∑ idxM ∈ range nModes,
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    let a := mSigned.natAbs
    let b := (1 - mSigned).natAbs
    let k0 := (a + b - 1) / 2
    if k < k0 then 0
    else
      ∑ n1 ∈ range (k - k0 + 1),
        let n2 := k - k0 - n1
        (if mSigned % 2 = 0 then (1 : ℝ) else -1) *
          (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))

private lemma integral_exp_int_Ioo_wide (d : ℤ) :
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
        Complex.exp (((d : ℂ) * Complex.I) * θ) := fun θ => by ring_nf
    simp_rw [he]
    rw [integral_exp_mul_complex hc]
    have hper : Complex.exp (((d : ℂ) * Complex.I) * (Real.pi : ℂ)) =
        Complex.exp (((d : ℂ) * Complex.I) * (-(Real.pi : ℂ))) := by
      have hadd : ((d : ℂ) * Complex.I) * (Real.pi : ℂ) =
          ((d : ℂ) * Complex.I) * (-(Real.pi : ℂ)) + (d : ℂ) * (2 * Real.pi * Complex.I) := by ring
      rw [hadd, Complex.exp_add, Complex.exp_int_mul_two_pi_mul_I, mul_one]
    simp [hper]

private lemma integral_gaussC_polar_finSupport_wide (F : ℂ → ℂ) (hFm : Measurable F)
    (hsupp : ∀ z : ℂ, 6 ≤ ‖z‖ → F z = 0) {M : ℝ} (hM : ∀ z : ℂ, ‖F z‖ ≤ M) :
    ∫ z, F z ∂gaussC =
      ∫ p in Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
        ((p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2)) : ℝ) : ℂ) * F (Complex.polarCoord.symm p) := by
  set T := Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi
  set B := Set.Ioo (0 : ℝ) 6 ×ˢ Set.Ioo (-Real.pi) Real.pi
  set w : ℝ × ℝ → ℝ := fun p => p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2))
  have hFi : Integrable F gaussC :=
    (integrable_const M).mono' hFm.aestronglyMeasurable (Filter.Eventually.of_forall hM)
  have hp_meas : Measurable (⇑Complex.polarCoord.symm) := by
    rw [show (⇑Complex.polarCoord.symm) =
      fun p : ℝ × ℝ => (p.1 : ℂ) * ((Real.cos p.2 : ℂ) + (Real.sin p.2 : ℂ) * Complex.I)
      from _root_.funext Complex.polarCoord_symm_apply]
    fun_prop
  have hwF_meas : Measurable fun p : ℝ × ℝ => (w p : ℂ) * F (Complex.polarCoord.symm p) :=
    ((by unfold w; fun_prop : Measurable w).complex_ofReal).mul (hFm.comp hp_meas)
  have hB_fin : volume B < ⊤ := by
    rw [Measure.volume_eq_prod, Measure.prod_prod]
    exact ENNReal.mul_lt_top (by simp) (by simp)
  have hB_int : IntegrableOn (fun p => (w p : ℂ) * F (Complex.polarCoord.symm p)) B volume := by
    refine Measure.integrableOn_of_bounded hB_fin.ne hwF_meas.aestronglyMeasurable
      (M := 6 * Real.pi⁻¹ * M)
      (ae_restrict_of_forall_mem (measurableSet_Ioo.prod measurableSet_Ioo) fun p hp => ?_)
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_nonneg (by dsimp only [w]; have := hp.1.1; positivity)]
    have hexp1 : Real.exp (-p.1 ^ 2) ≤ 1 := Real.exp_le_one_iff.2 (by nlinarith)
    have hw_le : w p ≤ 6 * Real.pi⁻¹ := by
      have hp0 : 0 ≤ p.1 := hp.1.1.le
      have hp6 : p.1 ≤ 6 := hp.1.2.le
      dsimp only [w]
      calc p.1 * (Real.pi⁻¹ * Real.exp (-p.1 ^ 2))
          ≤ 6 * (Real.pi⁻¹ * 1) := by gcongr
        _ = 6 * Real.pi⁻¹ := by ring
    exact mul_le_mul hw_le (hM _) (norm_nonneg _) (by positivity)
  have hT_eq_B : ∀ p ∈ T, p ∉ B → (w p : ℂ) * F (Complex.polarCoord.symm p) = 0 := by
    intro p hp hpB
    have h6 : 6 ≤ p.1 := by
      by_contra hlt
      exact hpB ⟨⟨hp.1, not_le.1 hlt⟩, hp.2⟩
    have hn : 6 ≤ ‖Complex.polarCoord.symm p‖ := by
      rw [norm_polarCoord_symm_of_mem hp]; exact h6
    rw [hsupp _ hn, mul_zero]
  have hT_int : IntegrableOn (fun p => (w p : ℂ) * F (Complex.polarCoord.symm p)) T volume := by
    have hsub : B ⊆ T := Set.prod_mono (fun _ hr => hr.1) Set.Subset.rfl
    rw [← integrable_indicator_iff (measurableSet_Ioi.prod measurableSet_Ioo)]
    have heq : T.indicator (fun p => (w p : ℂ) * F (Complex.polarCoord.symm p)) =
        B.indicator (fun p => (w p : ℂ) * F (Complex.polarCoord.symm p)) := by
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
      show (fun z : ℂ => RCLike.re (F z)) = (fun z : ℂ => (F z).re) from rfl,
      integral_gaussC_polar (fun z => (F z).re) (Complex.continuous_re.measurable.comp hFm)]
    refine setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) fun p _ => ?_
    exact (Complex.re_ofReal_mul (w p) (F (Complex.polarCoord.symm p))).symm
  · rw [← integral_im hFi, ← integral_im hT_int,
      show (fun z : ℂ => RCLike.im (F z)) = (fun z : ℂ => (F z).im) from rfl,
      integral_gaussC_polar (fun z => (F z).im) (Complex.continuous_im.measurable.comp hFm)]
    refine setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) fun p _ => ?_
    exact (Complex.im_ofReal_mul (w p) (F (Complex.polarCoord.symm p))).symm

private lemma polarCoord_symm_eq_exp_wide {p : ℝ × ℝ}
    (hp : p ∈ Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi) :
    Complex.polarCoord.symm p = (p.1 : ℂ) * Complex.exp (p.2 * Complex.I) ∧
      ph (Complex.polarCoord.symm p) = Complex.exp (p.2 * Complex.I) := by
  have heq : Complex.polarCoord.symm p = (p.1 : ℂ) * Complex.exp (p.2 * Complex.I) := by
    rw [Complex.polarCoord_symm_apply, Complex.ofReal_cos, Complex.ofReal_sin, ← Complex.exp_mul_I]
  refine ⟨heq, ?_⟩
  rw [ph, norm_polarCoord_symm_of_mem hp, heq, mul_div_cancel_left₀ _ (by exact_mod_cast hp.1.ne')]

private lemma one_coord_dyad_integral {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (p q b : ℕ) (hb : b < uArr.size - 1) (mTarget : ℤ) :
    ∫ pt in Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
      ((pt.1 * (Real.pi⁻¹ * Real.exp (-pt.1 ^ 2)) : ℝ) : ℂ) *
        ((Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)).indicator
          (fun _ => (1 : ℂ)) pt.1 *
          conj (ev (Complex.polarCoord.symm pt) (H p q)) *
          Complex.exp ((mTarget : ℂ) * (pt.2 * Complex.I))) =
      if mTarget = (p : ℤ) - q then
        (((min p q).factorial : ℝ) * dyadLagInt uArr ((p : ℤ) - q).natAbs (min p q) b : ℂ)
      else 0 := by
  set a := ((p : ℤ) - q).natAbs
  set m := min p q
  set ra := (uArr.getD b 0 : ℝ) / 256
  set rb := (uArr.getD (b + 1) 0 : ℝ) / 256
  have hra0 : 0 ≤ ra := by dsimp only [ra]; positivity
  obtain ⟨_, _, _, hmono⟩ := dyadEdges256_strictMono hu
  have hub_lt : uArr.getD b 0 < uArr.getD (b + 1) 0 := hmono (Nat.lt_succ_self b) (by omega)
  have hrab : ra ≤ rb := by
    dsimp only [ra, rb]
    have : (uArr.getD b 0 : ℝ) ≤ (uArr.getD (b + 1) 0 : ℝ) := by exact_mod_cast hub_lt.le
    linarith
  set fR : ℝ → ℂ := fun r =>
    (Set.Ico ra rb).indicator
      (fun r => ((r * (Real.pi⁻¹ * Real.exp (-r ^ 2)) *
        ((m.factorial : ℝ) * (r ^ a * (rTilde m a).eval (r ^ 2))) : ℝ) : ℂ)) r
  set fTh : ℝ → ℂ := fun θ => Complex.exp (((mTarget - ((p : ℤ) - q) : ℤ) : ℂ) * (θ * Complex.I))
  have hcongr : ∀ pt ∈ Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
      ((pt.1 * (Real.pi⁻¹ * Real.exp (-pt.1 ^ 2)) : ℝ) : ℂ) *
        ((Set.Ico ra rb).indicator (fun _ => (1 : ℂ)) pt.1 *
          conj (ev (Complex.polarCoord.symm pt) (H p q)) *
          Complex.exp ((mTarget : ℂ) * (pt.2 * Complex.I))) = fR pt.1 * fTh pt.2 := by
    intro pt hpt
    rw [(polarCoord_symm_eq_exp_wide hpt).1, ev_H_polar p q hpt.1]
    dsimp only [fR, fTh, a, m]
    by_cases hr : pt.1 ∈ Set.Ico ra rb
    · rw [Set.indicator_of_mem hr, Set.indicator_of_mem hr]
      have hexp : Complex.exp ((-(((p : ℤ) - q : ℤ) : ℂ)) * (pt.2 * Complex.I)) *
          Complex.exp ((mTarget : ℂ) * (pt.2 * Complex.I)) =
          Complex.exp (((mTarget - ((p : ℤ) - q) : ℤ) : ℂ) * (pt.2 * Complex.I)) := by
        rw [← Complex.exp_add]; congr 1; push_cast; ring
      rw [show ∀ u v e1 e2 : ℂ, u * (1 * (v * e1) * e2) = u * v * (e1 * e2)
        from fun _ _ _ _ => by ring, hexp]
      push_cast; ring
    · rw [Set.indicator_of_notMem hr, Set.indicator_of_notMem hr]; simp
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hcongr,
    Measure.volume_eq_prod, setIntegral_prod_mul, integral_exp_int_Ioo_wide]
  have hsub0 : mTarget - ((p : ℤ) - q) = 0 ↔ mTarget = (p : ℤ) - q := sub_eq_zero
  rw [ite_congr (propext hsub0) (fun _ => rfl) (fun _ => rfl)]
  split_ifs with hm
  · have hIco_sub : Set.Ico ra rb ⊆ Set.Ici 0 := fun _ hr => hra0.trans hr.1
    have hR_val : ∫ r in Set.Ioi (0 : ℝ), fR r =
        ((Real.pi⁻¹ * (m.factorial : ℝ) * (dyadLagInt uArr a m b / 2) : ℝ) : ℂ) := by
      dsimp only [fR]
      rw [← MeasureTheory.integral_Ici_eq_integral_Ioi,
        MeasureTheory.setIntegral_indicator measurableSet_Ico,
        Set.inter_eq_right.2 hIco_sub,
        integral_complex_ofReal,
        MeasureTheory.integral_Ico_eq_integral_Ioc,
        ← intervalIntegral.integral_of_le hrab]
      congr 1
      have he : ∀ r : ℝ, r * (Real.pi⁻¹ * Real.exp (-r ^ 2)) *
          ((m.factorial : ℝ) * (r ^ a * (rTilde m a).eval (r ^ 2))) =
          (Real.pi⁻¹ * (m.factorial : ℝ) / 2) *
            (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde m a).eval (r ^ 2)) := fun r => by
        rw [pow_succ']; ring
      simp_rw [he]
      rw [intervalIntegral.integral_const_mul, dyadLagInt]
      ring
    rw [hR_val]
    have hpi : (Real.pi : ℂ) ≠ 0 := by exact_mod_cast Real.pi_ne_zero
    push_cast; field_simp
  · simp

private def dyadInd (uArr : Array ℕ) (b : ℕ) (z : ℂ) : ℂ :=
  if z = 0 then 0
  else (Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)).indicator
    (fun _ => (1 : ℂ)) ‖z‖

private def dyadAtom1D (uArr : Array ℕ) (b : ℕ) (m : ℤ) (z : ℂ) : ℂ :=
  dyadInd uArr b z * ph z ^ m

private lemma measurable_dyadInd (uArr : Array ℕ) (b : ℕ) : Measurable (dyadInd uArr b) := by
  unfold dyadInd
  refine Measurable.ite (measurableSet_singleton 0) measurable_const ?_
  exact measurable_const.indicator (measurableSet_Ico.preimage continuous_norm.measurable)

private lemma measurable_dyadAtom1D (uArr : Array ℕ) (b : ℕ) (m : ℤ) :
    Measurable (dyadAtom1D uArr b m) := by
  refine (measurable_dyadInd uArr b).mul ?_
  cases m with
  | ofNat n =>
    simp only [Int.ofNat_eq_natCast, zpow_natCast]
    exact measurable_ph.pow_const n
  | negSucc n =>
    simp only [zpow_negSucc]
    exact (measurable_ph.pow_const (n + 1)).inv

private lemma dyadInd_eq_zero_of_ge_six {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {b : ℕ} (hb : b < uArr.size - 1) {z : ℂ} (hz : 6 ≤ ‖z‖) :
    dyadInd uArr b z = 0 := by
  unfold dyadInd
  split_ifs with h0
  · rfl
  · refine Set.indicator_of_notMem (f := fun _ => (1 : ℂ)) fun hmem => ?_
    have hlt := hmem.2
    have hub_le := dyadEdges256_le_1536 hu (show b + 1 < uArr.size by omega)
    have hubR : (uArr.getD (b + 1) 0 : ℝ) ≤ 1536 := by exact_mod_cast hub_le
    linarith

private lemma norm_dyadAtom1D_le (uArr : Array ℕ) (b : ℕ) (m : ℤ) (z : ℂ) :
    ‖dyadAtom1D uArr b m z‖ ≤ 1 := by
  unfold dyadAtom1D dyadInd
  by_cases hz : z = 0
  · simp [hz]
  · rw [ite_eq_right hz]
    by_cases hm : ‖z‖ ∈ Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)
    · rw [Set.indicator_of_mem hm, one_mul, norm_zpow]
      have hn : ‖ph z‖ = 1 := by
        rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
          div_self (norm_ne_zero_iff.2 hz)]
      rw [hn, one_zpow]
    · rw [Set.indicator_of_notMem hm, zero_mul, norm_zero]
      exact zero_le_one

private lemma dyadInd_of_lt_six {uArr lut : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (hlut : binLUT256OK uArr lut = true) {z : ℂ} (hz0 : z ≠ 0) (hz6 : ‖z‖ < 6)
    {b : ℕ} (hb : b < uArr.size - 1) :
    dyadInd uArr b z = if b = dyadBin256 lut z then 1 else 0 := by
  unfold dyadInd
  rw [ite_eq_right hz0]
  obtain ⟨hb0_lt, hmem0⟩ := dyadBin256_spec hu hlut hz6
  obtain ⟨_, _, _, hmono⟩ := dyadEdges256_strictMono hu
  set b0 := dyadBin256 lut z
  by_cases hbb : b = b0
  · subst hbb
    rw [ite_eq_left rfl, Set.indicator_of_mem hmem0]
  · rw [ite_eq_right hbb, Set.indicator_of_notMem]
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

private lemma ph_zpow_decomp_wide {z₁ z₂ : ℂ} (hz₁ : z₁ ≠ 0) (hz₂ : z₂ ≠ 0) (mCenter k : ℕ) :
    ph z₂ * conj (ph z₁ * conj (ph z₂)) ^ mCenter * (ph z₁ * conj (ph z₂)) ^ k =
      ph z₁ ^ ((k : ℤ) - (mCenter : ℤ)) * ph z₂ ^ (1 - ((k : ℤ) - (mCenter : ℤ))) := by
  have hunit : ∀ {z : ℂ}, z ≠ 0 → ph z ≠ 0 ∧ conj (ph z) = (ph z)⁻¹ := fun {z} hz => by
    have hn : ‖ph z‖ = 1 := by
      rw [ph, norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg z),
        div_self (norm_ne_zero_iff.2 hz)]
    have hne : ph z ≠ 0 := fun h0 => by simp [h0] at hn
    refine ⟨hne, eq_inv_of_mul_eq_one_left ?_⟩
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hn]; simp
  obtain ⟨hu₁, hc₁⟩ := hunit hz₁
  obtain ⟨hu₂, hc₂⟩ := hunit hz₂
  set u₁ := ph z₁
  set u₂ := ph z₂
  rw [map_mul, Complex.conj_conj, hc₁, mul_pow, mul_pow, inv_pow, hc₂, inv_pow,
    ← zpow_natCast u₁ mCenter, ← zpow_neg, ← zpow_natCast u₂ mCenter,
    ← zpow_natCast u₁ k, ← zpow_natCast u₂ k, ← zpow_neg]
  calc u₂ * (u₁ ^ (-(mCenter : ℤ)) * u₂ ^ (mCenter : ℤ)) * (u₁ ^ (k : ℤ) * u₂ ^ (-(k : ℤ)))
      = (u₁ ^ (-(mCenter : ℤ)) * u₁ ^ (k : ℤ)) *
          ((u₂ ^ (1 : ℤ) * u₂ ^ (mCenter : ℤ)) * u₂ ^ (-(k : ℤ))) := by
        rw [zpow_one]; ring
    _ = u₁ ^ ((k : ℤ) - (mCenter : ℤ)) * u₂ ^ (1 - ((k : ℤ) - (mCenter : ℤ))) := by
        rw [← zpow_add₀ hu₁, ← zpow_add₀ hu₂, ← zpow_add₀ hu₂]
        congr 2 <;> ring

private lemma wideCellFn_eq_sum_atoms {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) (u : ℂ × ℂ) :
    let n1B := u1.size - 1
    let n2B := u2.size - 1
    wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u =
      ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
          (dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1 *
            dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2) := by
  dsimp only
  unfold wideCellFn
  split_ifs with h
  · symm
    refine sum_eq_zero fun k _ => sum_eq_zero fun b1 hb1 => sum_eq_zero fun b2 hb2 => ?_
    rcases h with h1 | h2 | h3 | h4
    · simp [dyadAtom1D, dyadInd, h1]
    · simp [dyadAtom1D, dyadInd, h2]
    · rw [dyadAtom1D, dyadInd_eq_zero_of_ge_six hu1 (mem_range.1 hb1) h3]; simp
    · rw [dyadAtom1D, dyadAtom1D, dyadInd_eq_zero_of_ge_six hu2 (mem_range.1 hb2) h4]; simp
  · push Not at h
    obtain ⟨hz1, hz2, hlt1, hlt2⟩ := h
    have hb1_lt := (dyadBin256_spec hu1 hlut1 hlt1).1
    have hb2_lt := (dyadBin256_spec hu2 hlut2 hlt2).1
    dsimp only
    rw [mul_sum]
    refine sum_congr rfl fun k _ => ?_
    set n1B := u1.size - 1
    set n2B := u2.size - 1
    have hinner : ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
          (dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1 *
            dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2) =
        wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) *
          (ph u.1 ^ ((k : ℤ) - (mCenter : ℤ)) * ph u.2 ^ (1 - ((k : ℤ) - (mCenter : ℤ)))) := by
      rw [sum_eq_single (dyadBin256 lut1 u.1)]
      · rw [sum_eq_single (dyadBin256 lut2 u.2)]
        · simp [dyadAtom1D, dyadInd_of_lt_six hu1 hlut1 hz1 hlt1 hb1_lt,
            dyadInd_of_lt_six hu2 hlut2 hz2 hlt2 hb2_lt, wideCellIdx]
        · intro b2 hb2 hb2ne
          simp [dyadAtom1D, dyadInd_of_lt_six hu2 hlut2 hz2 hlt2 (mem_range.1 hb2), hb2ne]
        · intro hmem; exact (hmem (mem_range.2 hb2_lt)).elim
      · intro b1 hb1 hb1ne
        refine sum_eq_zero fun b2 _ => ?_
        simp [dyadAtom1D, dyadInd_of_lt_six hu1 hlut1 hz1 hlt1 (mem_range.1 hb1), hb1ne]
      · intro hmem; exact (hmem (mem_range.2 hb1_lt)).elim
    rw [hinner]
    calc ph u.2 * conj (ph u.1 * conj (ph u.2)) ^ mCenter *
          (wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) *
            (ph u.1 * conj (ph u.2)) ^ k)
        = wideCoeffC (n1B * n2B) creArr cimArr k (wideCellIdx n2B lut1 lut2 u.1 u.2) *
          (ph u.2 * conj (ph u.1 * conj (ph u.2)) ^ mCenter * (ph u.1 * conj (ph u.2)) ^ k) := by ring
      _ = _ := by rw [ph_zpow_decomp_wide hz1 hz2 mCenter k]

private lemma bound_ev_H_dyadAtom1D {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (p q b : ℕ) (hb : b < uArr.size - 1) (mTarget : ℤ) :
    ∃ M : ℝ, 0 ≤ M ∧ ∀ z : ℂ, ‖conj (ev z (H p q)) * dyadAtom1D uArr b mTarget z‖ ≤ M := by
  obtain ⟨M0, hM0⟩ := isCompact_closedBall (0 : ℂ) 6 |>.exists_bound_of_continuousOn
    (Complex.continuous_conj.comp (continuous_ev (H p q))).continuousOn
  refine ⟨max M0 0, le_max_right _ _, fun z => ?_⟩
  by_cases hz : 6 ≤ ‖z‖
  · rw [dyadAtom1D, dyadInd_eq_zero_of_ge_six hu hb hz, zero_mul, mul_zero, norm_zero]
    exact le_max_right _ _
  · have hmem : z ∈ Metric.closedBall (0 : ℂ) 6 := by
      rw [Metric.mem_closedBall, dist_zero_right]; linarith
    rw [norm_mul]
    calc ‖conj (ev z (H p q))‖ * ‖dyadAtom1D uArr b mTarget z‖
        ≤ max M0 0 * 1 := mul_le_mul ((hM0 z hmem).trans (le_max_left _ _))
          (norm_dyadAtom1D_le uArr b mTarget z) (norm_nonneg _) (le_max_right _ _)
      _ = max M0 0 := mul_one _

private lemma integral_ev_H_dyadAtom1D {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (p q b : ℕ) (hb : b < uArr.size - 1) (mTarget : ℤ) :
    ∫ z, conj (ev z (H p q)) * dyadAtom1D uArr b mTarget z ∂gaussC =
      if mTarget = (p : ℤ) - q then
        (((min p q).factorial : ℝ) * dyadLagInt uArr ((p : ℤ) - q).natAbs (min p q) b : ℂ)
      else 0 := by
  set F : ℂ → ℂ := fun z => conj (ev z (H p q)) * dyadAtom1D uArr b mTarget z
  have hFm : Measurable F :=
    (Complex.continuous_conj.comp (continuous_ev (H p q))).measurable.mul
      (measurable_dyadAtom1D uArr b mTarget)
  have hsupp : ∀ z : ℂ, 6 ≤ ‖z‖ → F z = 0 := fun z hz => by
    dsimp only [F]; rw [dyadAtom1D, dyadInd_eq_zero_of_ge_six hu hb hz, zero_mul, mul_zero]
  obtain ⟨M, _, hM⟩ := bound_ev_H_dyadAtom1D hu p q b hb mTarget
  rw [integral_gaussC_polar_finSupport_wide F hFm hsupp hM]
  have hcongr : ∀ pt ∈ Set.Ioi (0 : ℝ) ×ˢ Set.Ioo (-Real.pi) Real.pi,
      ((pt.1 * (Real.pi⁻¹ * Real.exp (-pt.1 ^ 2)) : ℝ) : ℂ) * F (Complex.polarCoord.symm pt) =
      ((pt.1 * (Real.pi⁻¹ * Real.exp (-pt.1 ^ 2)) : ℝ) : ℂ) *
        ((Set.Ico ((uArr.getD b 0 : ℝ) / 256) ((uArr.getD (b + 1) 0 : ℝ) / 256)).indicator
          (fun _ => (1 : ℂ)) pt.1 *
          conj (ev (Complex.polarCoord.symm pt) (H p q)) *
          Complex.exp ((mTarget : ℂ) * (pt.2 * Complex.I))) := by
    intro pt hpt
    dsimp only [F, dyadAtom1D, dyadInd]
    have hnorm := norm_polarCoord_symm_of_mem hpt
    have hne : Complex.polarCoord.symm pt ≠ 0 := fun h0 => by
      rw [h0, norm_zero] at hnorm; exact hpt.1.ne hnorm
    rw [ite_eq_right hne, hnorm, (polarCoord_symm_eq_exp_wide hpt).2, ← Complex.exp_int_mul]
    ring
  rw [setIntegral_congr_fun (measurableSet_Ioi.prod measurableSet_Ioo) hcongr]
  exact one_coord_dyad_integral hu p q b hb mTarget

theorem integral_H2_wideCellFn_charge_one {u1 u2 lut1 lut2 : Array ℕ}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (nModes mCenter : ℕ) (creArr cimArr : Array Int) {i : Idx2}
    (hch : i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1) :
    ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 =
      let mSigned : ℤ := (i.1.1 : ℤ) - i.1.2
      if -(mCenter : ℤ) ≤ mSigned ∧ mSigned < (nModes : ℤ) - (mCenter : ℤ) then
        (((min i.1.1 i.1.2).factorial * (min i.2.1 i.2.2).factorial : ℕ) : ℂ) *
          wideModeOverlap u1 u2 mCenter creArr cimArr (mSigned + (mCenter : ℤ)).toNat
            (min i.1.1 i.1.2) (min i.2.1 i.2.2)
      else 0 := by
  set n1B := u1.size - 1
  set n2B := u2.size - 1
  have hfun : ∀ u : ℂ × ℂ, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u =
      ∑ k ∈ range nModes, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
          ((conj (ev u.1 (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
            (conj (ev u.2 (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)) := fun u => by
    rw [wideCellFn_eq_sum_atoms hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr u, H2, map_mul, mul_sum]
    refine sum_congr rfl fun k _ => ?_
    rw [mul_sum]
    refine sum_congr rfl fun b1 _ => ?_
    rw [mul_sum]
    refine sum_congr rfl fun b2 _ => by ring
  simp_rw [hfun]
  have hint_term : ∀ k : ℕ, ∀ b1 ∈ range n1B, ∀ b2 ∈ range n2B,
      Integrable (fun u : ℂ × ℂ => wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
        ((conj (ev u.1 (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
          (conj (ev u.2 (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2))) mu2 := by
    intro k b1 hb1 b2 hb2
    obtain ⟨M1, hM10, hM1⟩ := bound_ev_H_dyadAtom1D hu1 i.1.1 i.1.2 b1 (mem_range.1 hb1) ((k : ℤ) - (mCenter : ℤ))
    obtain ⟨M2, _, hM2⟩ := bound_ev_H_dyadAtom1D hu2 i.2.1 i.2.2 b2 (mem_range.1 hb2) (1 - ((k : ℤ) - (mCenter : ℤ)))
    have hm1 : Measurable fun u : ℂ × ℂ =>
        conj (ev u.1 (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1 :=
      ((Complex.continuous_conj.comp (continuous_ev _)).measurable.mul
        (measurable_dyadAtom1D u1 _ _)).comp measurable_fst
    have hm2 : Measurable fun u : ℂ × ℂ =>
        conj (ev u.2 (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2 :=
      ((Complex.continuous_conj.comp (continuous_ev _)).measurable.mul
        (measurable_dyadAtom1D u2 _ _)).comp measurable_snd
    refine Integrable.const_mul ?_ _
    refine (integrable_const (M1 * M2)).mono' (hm1.mul hm2).aestronglyMeasurable
      (Filter.Eventually.of_forall fun u => ?_)
    rw [norm_mul]
    exact mul_le_mul (hM1 u.1) (hM2 u.2) (norm_nonneg _) hM10
  rw [integral_finsetSum _ fun k _ => integrable_finsetSum _ fun b1 hb1 =>
    integrable_finsetSum _ fun b2 hb2 => hint_term k b1 hb1 b2 hb2]
  have hk_eval : ∀ k ∈ range nModes,
      (∫ u, ∑ b1 ∈ range n1B, ∑ b2 ∈ range n2B,
        wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
          ((conj (ev u.1 (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
            (conj (ev u.2 (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)) ∂mu2) =
      if (k : ℤ) - (mCenter : ℤ) = (i.1.1 : ℤ) - i.1.2 then
        (((min i.1.1 i.1.2).factorial * (min i.2.1 i.2.2).factorial : ℕ) : ℂ) *
          wideModeOverlap u1 u2 mCenter creArr cimArr k (min i.1.1 i.1.2) (min i.2.1 i.2.2)
      else 0 := by
    intro k _
    rw [integral_finsetSum _ fun b1 hb1 => integrable_finsetSum _ fun b2 hb2 =>
      hint_term k b1 hb1 b2 hb2]
    have hb_eval : ∀ b1 ∈ range n1B,
        (∫ u, ∑ b2 ∈ range n2B,
          wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
            ((conj (ev u.1 (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) u.1) *
              (conj (ev u.2 (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) u.2)) ∂mu2) =
        ∑ b2 ∈ range n2B, wideCoeffC (n1B * n2B) creArr cimArr k (n2B * b1 + b2) *
          ((∫ z₁, conj (ev z₁ (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁ ∂gaussC) *
            (∫ z₂, conj (ev z₂ (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂ ∂gaussC)) := by
      intro b1 hb1
      rw [integral_finsetSum _ fun b2 hb2 => hint_term k b1 hb1 b2 hb2]
      refine sum_congr rfl fun b2 _ => ?_
      rw [integral_const_mul, show mu2 = gaussC.prod gaussC from rfl,
        integral_prod_mul
          (fun z₁ => conj (ev z₁ (H i.1.1 i.1.2)) * dyadAtom1D u1 b1 ((k : ℤ) - (mCenter : ℤ)) z₁)
          (fun z₂ => conj (ev z₂ (H i.2.1 i.2.2)) * dyadAtom1D u2 b2 (1 - ((k : ℤ) - (mCenter : ℤ))) z₂)]
    rw [sum_congr rfl hb_eval]
    by_cases hk : (k : ℤ) - (mCenter : ℤ) = (i.1.1 : ℤ) - i.1.2
    · have hk2 : 1 - ((k : ℤ) - (mCenter : ℤ)) = (i.2.1 : ℤ) - i.2.2 := by omega
      rw [ite_eq_left hk]
      unfold wideModeOverlap
      dsimp only [n1B, n2B]
      rw [mul_sum]
      refine sum_congr rfl fun b1 hb1 => ?_
      rw [mul_sum]
      refine sum_congr rfl fun b2 hb2 => ?_
      rw [integral_ev_H_dyadAtom1D hu1 _ _ b1 (mem_range.1 hb1), ite_eq_left hk,
        integral_ev_H_dyadAtom1D hu2 _ _ b2 (mem_range.1 hb2), ite_eq_left hk2,
        show ((i.1.1 : ℤ) - i.1.2).natAbs = ((k : ℤ) - (mCenter : ℤ)).natAbs by rw [hk],
        show ((i.2.1 : ℤ) - i.2.2).natAbs = (1 - ((k : ℤ) - (mCenter : ℤ))).natAbs by rw [hk2]]
      push_cast; ring
    · rw [ite_eq_right hk]
      refine sum_eq_zero fun b1 hb1 => sum_eq_zero fun b2 _ => ?_
      rw [integral_ev_H_dyadAtom1D hu1 _ _ b1 (mem_range.1 hb1), ite_eq_right hk, zero_mul, mul_zero]
  rw [sum_congr rfl hk_eval]
  set mSigned : ℤ := (i.1.1 : ℤ) - i.1.2
  split_ifs with hrange
  · set k0 := (mSigned + (mCenter : ℤ)).toNat
    have hk0_lt : k0 < nModes := by omega
    rw [sum_eq_single k0]
    · rw [ite_eq_left (by omega)]
    · intro k _ hkne
      rw [ite_eq_right (by omega)]
    · intro hmem; exact (hmem (mem_range.2 hk0_lt)).elim
  · refine sum_eq_zero fun k hk => ?_
    have := mem_range.1 hk
    rw [ite_eq_right (by omega)]

private def mkWideIdx (mCenter idxM n1 n2 : ℕ) : Idx2 :=
  let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  let a := mSigned.natAbs
  let b := (1 - mSigned).natAbs
  (if 0 ≤ mSigned then (n1 + a, n1) else (n1, n1 + a),
   if mSigned ≤ 1 then (n2 + b, n2) else (n2, n2 + b))

private lemma mkWideIdx_props (mCenter idxM n1 n2 : ℕ) :
    let i := mkWideIdx mCenter idxM n1 n2
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1 ∧
      (i.1.1 : ℤ) - i.1.2 = mSigned ∧
      min i.1.1 i.1.2 = n1 ∧
      min i.2.1 i.2.2 = n2 ∧
      bideg i = (2 * n1 + mSigned.natAbs, 2 * n2 + (1 - mSigned).natAbs) := by
  dsimp only [mkWideIdx, bideg]
  split_ifs <;> refine ⟨by omega, by omega, by omega, by omega, ?_⟩ <;> ext <;> simp <;> omega

private lemma fac2_mkWideIdx (mCenter idxM n1 n2 : ℕ) :
    fac2 (mkWideIdx mCenter idxM n1 n2) =
      (n1.factorial * n2.factorial) ^ 2 *
        (risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
          risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs) := by
  unfold fac2 mkWideIdx
  dsimp only
  split_ifs <;> simp only [← factorial_mul_risingFact] <;> ring

private lemma norm_inner_mkWideIdx_sq {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide nModes ((u1.size - 1) * (u2.size - 1)) creArr cimArr qreArr qimArr = true)
    {idxM : ℕ} (hM : idxM < nModes) (n1 n2 : ℕ) :
    ‖⟪hvec2 (mkWideIdx mCenter idxM n1 n2),
        (memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).toLp
          (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)⟫_ℂ‖ ^ 2 =
      ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
        ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
          risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ) := by
  set i := mkWideIdx mCenter idxM n1 n2
  obtain ⟨hch, hm, hmin1, hmin2, _⟩ := mkWideIdx_props mCenter idxM n1 n2
  rw [inner_hvec2_left]
  have hint : ∫ u, conj (H2 i u) *
        ((memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).toLp
          (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)) u ∂mu2 =
      ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 := by
    refine integral_congr_ae ?_
    filter_upwards [(memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).coeFn_toLp] with u hu; rw [hu]
  rw [hint, integral_H2_wideCellFn_charge_one hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr hch]
  dsimp only
  rw [hm, ite_eq_left (by omega),
    show (((idxM : ℤ) - (mCenter : ℤ) + (mCenter : ℤ)).toNat) = idxM by omega, hmin1, hmin2]
  rw [norm_mul, norm_mul, Complex.norm_real, Real.norm_of_nonneg (nrm2_pos i).le,
    Complex.norm_natCast, mul_pow, mul_pow]
  have hnrm : nrm2 i ^ 2 = ((fac2 i : ℕ) : ℝ)⁻¹ := by
    rw [nrm2, inv_pow, Real.sq_sqrt (fac2_pos i).le]
  rw [hnrm, fac2_mkWideIdx]
  have hfac_ne : (((n1.factorial * n2.factorial) ^ 2 : ℕ) : ℝ) ≠ 0 := by
    have := Nat.factorial_pos n1; have := Nat.factorial_pos n2; positivity
  push_cast at hfac_ne ⊢
  have hrf_ne : ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
      risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ) ≠ 0 := by
    have := risingFact_pos n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs
    have := risingFact_pos n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs
    positivity
  push_cast at hrf_ne
  field_simp

private lemma neg_one_pow_mode_wide (n1 : ℕ) (mSigned : ℤ) :
    (-1 : ℝ) ^ (2 * n1 + mSigned.natAbs) = if mSigned % 2 = 0 then 1 else -1 := by
  rw [pow_add, pow_mul, neg_one_sq, one_pow, one_mul]
  split_ifs with h
  · rw [show mSigned.natAbs = 2 * (mSigned.natAbs / 2) by omega, pow_mul, neg_one_sq, one_pow]
  · rw [show mSigned.natAbs = 2 * (mSigned.natAbs / 2) + 1 by omega,
      pow_add, pow_mul, neg_one_sq, one_pow, one_mul, pow_one]

theorem tig_bivarKernel_eq_wide {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide nModes ((u1.size - 1) * (u2.size - 1)) creArr cimArr qreArr qimArr = true)
    (R : ℝ[X]) (j : ℕ) :
    bivarKernel (-R) R (energy ((memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).toLp
      (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr))) j =
      bivarKernel R 0 (onedTable (muTigWideOf u1 u2 nModes mCenter creArr cimArr)) j := by
  rw [bivarKernel_oned_eq_head R 0 (muTigWideOf u1 u2 nModes mCenter creArr cimArr) (Nat.lt_succ_self j)]
  set G := (memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).toLp
    (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)
  have hpar := energy_eq_zero_of_even (memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos)
    (fun _ u hc => wideCellFn_rot2 u1 u2 lut1 lut2 nModes mCenter creArr cimArr hc u)
  set S : Finset (ℕ × ℕ) :=
    (range (2 * j + 2) ×ˢ range (2 * j + 2)).filter fun p =>
      (p.1 + p.2) % 2 = 1 ∧ p.1 + p.2 ≤ 2 * j + 1
  unfold bivarKernel
  rw [tsum_eq_sum (s := S)]
  · simp_rw [energy_eq_sum_bidegFinset G, sum_mul]
    have hdisj : (S : Set (ℕ × ℕ)).PairwiseDisjoint bidegFinset := fun p _ q _ hpq =>
      Finset.disjoint_left.2 fun i hip hiq =>
        hpq ((mem_bidegFinset.1 hip).symm.trans (mem_bidegFinset.1 hiq))
    have hbiU : ∑ p ∈ S, ∑ i ∈ bidegFinset p, ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 * (termOf (-R) R p).coeff j =
        ∑ i ∈ S.biUnion bidegFinset, ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 * (termOf (-R) R (bideg i)).coeff j := by
      rw [sum_biUnion hdisj]
      refine sum_congr rfl fun p _ => sum_congr rfl fun i hi => ?_
      rw [mem_bidegFinset.1 hi]
    rw [hbiU]
    set k0Of : ℕ → ℕ := fun idxM =>
      (((idxM : ℤ) - (mCenter : ℤ)).natAbs + (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs - 1) / 2
    set T : Finset (ℕ × ℕ × ℕ) :=
      (range nModes ×ˢ (range (j + 1) ×ˢ range (j + 1))).filter fun t =>
        k0Of t.1 ≤ t.2.1 ∧ t.2.2 ≤ t.2.1 - k0Of t.1
    set ψ : ℕ × ℕ × ℕ → Idx2 := fun t => mkWideIdx mCenter t.1 t.2.2 (t.2.1 - k0Of t.1 - t.2.2)
    have hψ_mem : ∀ t ∈ T, ψ t ∈ S.biUnion bidegFinset := by
      intro t ht
      simp only [T, mem_filter, mem_product, mem_range] at ht
      obtain ⟨⟨_, _, _⟩, hk0, hn1⟩ := ht
      rw [mem_biUnion]
      refine ⟨bideg (ψ t), ?_, mem_bidegFinset.2 rfl⟩
      have hp := (mkWideIdx_props mCenter t.1 t.2.2 (t.2.1 - k0Of t.1 - t.2.2)).2.2.2.2
      simp only [ψ] at hp ⊢
      rw [hp]
      simp only [S, mem_filter, mem_product, mem_range, k0Of] at hk0 hn1 ⊢
      omega
    have hψ_inj : ∀ t₁ ∈ T, ∀ t₂ ∈ T, ψ t₁ = ψ t₂ → t₁ = t₂ := by
      intro t₁ ht₁ t₂ ht₂ heq
      simp only [T, mem_filter, mem_product, mem_range] at ht₁ ht₂
      have p1 := mkWideIdx_props mCenter t₁.1 t₁.2.2 (t₁.2.1 - k0Of t₁.1 - t₁.2.2)
      have p2 := mkWideIdx_props mCenter t₂.1 t₂.2.2 (t₂.2.1 - k0Of t₂.1 - t₂.2.2)
      dsimp only [ψ] at heq
      rw [heq] at p1
      have hm_eq : (t₁.1 : ℤ) - (mCenter : ℤ) = (t₂.1 : ℤ) - (mCenter : ℤ) := p1.2.1.symm.trans p2.2.1
      have hidx : t₁.1 = t₂.1 := by omega
      have hn1_eq : t₁.2.2 = t₂.2.2 := p1.2.2.1.symm.trans p2.2.2.1
      have hn2_eq : t₁.2.1 - k0Of t₁.1 - t₁.2.2 = t₂.2.1 - k0Of t₂.1 - t₂.2.2 :=
        p1.2.2.2.1.symm.trans p2.2.2.2.1
      rw [hidx, hn1_eq] at hn2_eq ht₁
      have hk_eq : t₁.2.1 = t₂.2.1 := by omega
      exact Prod.ext hidx (Prod.ext hk_eq hn1_eq)
    have hzero_out : ∀ i ∈ S.biUnion bidegFinset, i ∉ T.image ψ →
        ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 * (termOf (-R) R (bideg i)).coeff j = 0 := by
      intro i hi hnot
      rw [mem_biUnion] at hi
      obtain ⟨p, hpS, hip⟩ := hi
      simp only [S, mem_filter, mem_product, mem_range] at hpS
      have hbi := mem_bidegFinset.1 hip
      by_cases hch : i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1
      · set mSigned : ℤ := (i.1.1 : ℤ) - i.1.2
        by_cases hrange : -(mCenter : ℤ) ≤ mSigned ∧ mSigned < (nModes : ℤ) - (mCenter : ℤ)
        · exfalso
          apply hnot
          set idxM := (mSigned + (mCenter : ℤ)).toNat
          set k := (p.1 + p.2 - 1) / 2
          set n1 := min i.1.1 i.1.2
          rw [Finset.mem_image]
          refine ⟨(idxM, k, n1), ?_, ?_⟩
          · simp only [T, mem_filter, mem_product, mem_range, k0Of, idxM, k, n1, mSigned]
            simp only [bideg, Prod.ext_iff] at hbi
            omega
          · simp only [ψ, mkWideIdx, k0Of, idxM, k, n1, mSigned]
            simp only [bideg, Prod.ext_iff] at hbi
            split_ifs <;> ext <;> simp <;> omega
        · rw [inner_hvec2_left]
          have hint : ∫ u, conj (H2 i u) * G u ∂mu2 =
              ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 := by
            refine integral_congr_ae ?_
            filter_upwards [(memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).coeFn_toLp] with u hu; rw [hu]
          rw [hint, integral_H2_wideCellFn_charge_one hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr hch]
          dsimp only
          rw [ite_eq_right hrange]; simp
      · rw [inner_hvec2_left]
        have hint : ∫ u, conj (H2 i u) * G u ∂mu2 =
            ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 := by
          refine integral_congr_ae ?_
          filter_upwards [(memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos).coeFn_toLp] with u hu; rw [hu]
        rw [hint, integral_H2_charge_one (memLp_wideCellFn hu1 hu2 hlut1 hlut2 hsos)
          (fun _ u hc => wideCellFn_rot2 u1 u2 lut1 lut2 nModes mCenter creArr cimArr hc u) hch]
        simp
    rw [← sum_subset (image_subset_iff.2 hψ_mem) hzero_out, sum_image hψ_inj]
    have hterm_val : ∀ t ∈ T,
        ‖⟪hvec2 (ψ t), G⟫_ℂ‖ ^ 2 * (termOf (-R) R (bideg (ψ t))).coeff j =
        (if ((t.1 : ℤ) - (mCenter : ℤ)) % 2 = 0 then (1 : ℝ) else -1) *
          (‖wideModeOverlap u1 u2 mCenter creArr cimArr t.1 t.2.2 (t.2.1 - k0Of t.1 - t.2.2)‖ ^ 2 /
            ((risingFact t.2.2 ((t.1 : ℤ) - (mCenter : ℤ)).natAbs *
              risingFact (t.2.1 - k0Of t.1 - t.2.2) (1 - ((t.1 : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ)) *
          (X ^ t.2.1 * R ^ (2 * t.2.1 + 1)).coeff j := by
      intro t ht
      simp only [T, mem_filter, mem_product, mem_range] at ht
      obtain ⟨⟨hM, _, _⟩, hk0, hn1⟩ := ht
      dsimp only [ψ]
      rw [norm_inner_mkWideIdx_sq hu1 hu2 hlut1 hlut2 hsos hM,
        (mkWideIdx_props mCenter t.1 t.2.2 (t.2.1 - k0Of t.1 - t.2.2)).2.2.2.2]
      set mSigned : ℤ := (t.1 : ℤ) - (mCenter : ℤ)
      set d1 := 2 * t.2.2 + mSigned.natAbs
      set d2 := 2 * (t.2.1 - k0Of t.1 - t.2.2) + (1 - mSigned).natAbs
      have hsum_d : d1 + d2 = 2 * t.2.1 + 1 := by dsimp only [d1, d2, k0Of, mSigned] at *; omega
      have hsh_d : shiftOf (d1, d2) = t.2.1 := by unfold shiftOf; dsimp only [d1, d2, k0Of, mSigned] at *; omega
      have hpoly : termOf (-R) R (d1, d2) =
          C ((-1 : ℝ) ^ d1) * (X ^ t.2.1 * R ^ (2 * t.2.1 + 1)) := by
        rw [termOf, hsh_d, show (-R : ℝ[X]) = C (-1 : ℝ) * R by simp, mul_pow, ← C_pow]
        calc X ^ t.2.1 * (C ((-1 : ℝ) ^ d1) * R ^ d1 * R ^ d2)
            = C ((-1 : ℝ) ^ d1) * (X ^ t.2.1 * (R ^ d1 * R ^ d2)) := by ring
          _ = C ((-1 : ℝ) ^ d1) * (X ^ t.2.1 * R ^ (2 * t.2.1 + 1)) := by rw [← pow_add, hsum_d]
      rw [hpoly, coeff_C_mul, neg_one_pow_mode_wide t.2.2 mSigned]
      ring
    rw [sum_congr rfl hterm_val]
    symm
    calc ∑ k ∈ range (j + 1), muTigWideOf u1 u2 nModes mCenter creArr cimArr k *
          (X ^ k * R ^ (2 * k + 1)).coeff j
        = ∑ idxM ∈ range nModes, ∑ k ∈ range (j + 1),
            (if k < k0Of idxM then 0
             else ∑ n1 ∈ range (k - k0Of idxM + 1),
               (if ((idxM : ℤ) - (mCenter : ℤ)) % 2 = 0 then (1 : ℝ) else -1) *
                 (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 (k - k0Of idxM - n1)‖ ^ 2 /
                   ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
                     risingFact (k - k0Of idxM - n1) (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ)) *
                 (X ^ k * R ^ (2 * k + 1)).coeff j) := by
          conv_lhs =>
            arg 2; ext k
            rw [muTigWideOf, sum_mul]
          rw [sum_comm]
          refine sum_congr rfl fun idxM _ => sum_congr rfl fun k _ => ?_
          dsimp only [k0Of]
          by_cases hlt : k < (((idxM : ℤ) - (mCenter : ℤ)).natAbs + (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs - 1) / 2
          · rw [ite_eq_left hlt, zero_mul, ite_eq_left hlt]
          · rw [ite_eq_right hlt, sum_mul, ite_eq_right hlt]
      _ = ∑ idxM ∈ range nModes, ∑ k ∈ range (j + 1), ∑ n1 ∈ range (j + 1),
            if k0Of idxM ≤ k ∧ n1 ≤ k - k0Of idxM then
              (if ((idxM : ℤ) - (mCenter : ℤ)) % 2 = 0 then (1 : ℝ) else -1) *
                (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 (k - k0Of idxM - n1)‖ ^ 2 /
                  ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
                    risingFact (k - k0Of idxM - n1) (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ)) *
                (X ^ k * R ^ (2 * k + 1)).coeff j
            else 0 := by
          refine sum_congr rfl fun idxM _ => sum_congr rfl fun k hk => ?_
          have hkj := mem_range.1 hk
          by_cases hlt : k < k0Of idxM
          · rw [ite_eq_left hlt]
            symm
            exact sum_eq_zero fun n1 _ => ite_eq_right (by omega)
          · rw [ite_eq_right hlt]
            rw [← sum_filter, show (range (j + 1)).filter (fun n1 => k0Of idxM ≤ k ∧ n1 ≤ k - k0Of idxM) =
              range (k - k0Of idxM + 1) by ext n1; simp only [mem_filter, mem_range]; omega]
      _ = _ := by
          rw [sum_filter]
          simp_rw [sum_product]
  · intro p hp
    rcases Nat.even_or_odd (p.1 + p.2) with ⟨k, hk⟩ | ⟨k, hk⟩
    · rw [hpar p (by omega), zero_mul]
    · have hgt : 2 * j + 1 < p.1 + p.2 := by
        by_contra hle
        apply hp
        simp only [S, mem_filter, mem_product, mem_range]
        omega
      have hsh : j < shiftOf p := by unfold shiftOf; omega
      rw [termOf, coeff_X_pow_mul']
      split_ifs with h
      · omega
      · rw [mul_zero]

/-! ### 5. 1024-bit Soundness of `lagTableDyad256`, `modeOverlapsWide`, and `tigMuWideCheck` -/

private def expPartialW (M : ℕ) (x : ℝ) : ℝ :=
  ∑ k ∈ range (M + 1), x ^ k / (k.factorial : ℝ)

private lemma hasDerivAt_expPartialW : ∀ M : ℕ, ∀ x : ℝ,
    HasDerivAt (expPartialW M) (∑ k ∈ range M, x ^ k / (k.factorial : ℝ)) x
  | 0, x => by
    have he : expPartialW 0 = fun _ => (1 : ℝ) := by funext t; simp [expPartialW]
    rw [he, sum_range_zero]
    exact hasDerivAt_const x 1
  | M + 1, x => by
    have he : expPartialW (M + 1) =
        fun t => expPartialW M t + t ^ (M + 1) / ((M + 1).factorial : ℝ) := by
      funext t; simp [expPartialW, sum_range_succ]
    rw [he, sum_range_succ]
    refine (hasDerivAt_expPartialW M x).add ?_
    refine ((hasDerivAt_pow (M + 1) x).div_const ((M + 1).factorial : ℝ)).congr_deriv ?_
    rw [Nat.factorial_succ]
    push_cast
    have hne : (M : ℝ) + 1 ≠ 0 := by positivity
    field_simp

private lemma expPartialW_zero (M : ℕ) : expPartialW M 0 = 1 := by
  rw [expPartialW, sum_eq_single 0]
  · simp
  · intro k _ hk; simp [zero_pow hk]
  · simp

private lemma exp_taylor_480_bounds_wide {s : ℝ} (hs0 : 0 ≤ s) (hs36 : s ≤ 36) :
    expPartialW 480 s ≤ Real.exp s ∧
      Real.exp s ≤ expPartialW 480 s + 2 * (s ^ 481 / ((481 : ℕ).factorial : ℝ)) := by
  have hd_neg_exp : ∀ x : ℝ, HasDerivAt (fun t => Real.exp (-t)) (-Real.exp (-x)) x := fun x =>
    ((Real.hasDerivAt_exp (-x)).comp x (hasDerivAt_id x).neg).congr_deriv (by ring)
  set h1 : ℝ → ℝ := fun x => Real.exp (-x) * expPartialW 480 x
  set h1' : ℝ → ℝ := fun x => -Real.exp (-x) * (x ^ 480 / ((480 : ℕ).factorial : ℝ))
  have hd1 : ∀ x : ℝ, HasDerivAt h1 (h1' x) x := fun x => by
    refine ((hd_neg_exp x).mul (hasDerivAt_expPartialW 480 x)).congr_deriv ?_
    dsimp only [expPartialW, h1']
    rw [sum_range_succ]
    generalize ((480 : ℕ).factorial : ℝ) = f480
    generalize (∑ k ∈ range 480, x ^ k / (k.factorial : ℝ)) = s480
    ring
  have hint1 : IntervalIntegrable h1' MeasureTheory.volume 0 s :=
    (by unfold h1'; fun_prop : Continuous h1').intervalIntegrable 0 s
  have hftc1 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hd1 x) hint1
  have hle1 : ∫ x in (0 : ℝ)..s, h1' x ≤ 0 := by
    have hnn : 0 ≤ ∫ x in (0 : ℝ)..s, -h1' x := by
      refine intervalIntegral.integral_nonneg hs0 fun x hx => ?_
      dsimp only [h1']
      have hx0 := hx.1
      have := Nat.factorial_pos 480
      rw [neg_mul, neg_neg]
      positivity
    rw [intervalIntegral.integral_neg] at hnn
    linarith
  have hh1_0 : h1 0 = 1 := by simp [h1, expPartialW_zero]
  have hlow : expPartialW 480 s ≤ Real.exp s := by
    have hle : Real.exp (-s) * expPartialW 480 s ≤ 1 := by dsimp only [h1] at hftc1; linarith
    have hm := mul_le_mul_of_nonneg_left hle (Real.exp_pos s).le
    rwa [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul, mul_one] at hm
  set h2 : ℝ → ℝ := fun x =>
    Real.exp (-x) * (expPartialW 480 x + 2 * (x ^ 481 / ((481 : ℕ).factorial : ℝ)))
  set h2' : ℝ → ℝ := fun x =>
    Real.exp (-x) * (x ^ 480 / ((480 : ℕ).factorial : ℝ)) * (1 - 2 * x / 481)
  have hd2 : ∀ x : ℝ, HasDerivAt h2 (h2' x) x := fun x => by
    have hd_last : HasDerivAt (fun t : ℝ => 2 * (t ^ 481 / ((481 : ℕ).factorial : ℝ)))
        (2 * (x ^ 480 / ((480 : ℕ).factorial : ℝ))) x := by
      refine (((hasDerivAt_pow 481 x).div_const ((481 : ℕ).factorial : ℝ)).const_mul 2).congr_deriv ?_
      rw [show (481 : ℕ) = 480 + 1 from rfl, Nat.factorial_succ]
      generalize hfac_eq : (480 : ℕ).factorial = f480
      have hf_pos : 0 < f480 := hfac_eq ▸ Nat.factorial_pos 480
      have hf_ne : (f480 : ℝ) ≠ 0 := by exact_mod_cast hf_pos.ne'
      push_cast; field_simp
    refine ((hd_neg_exp x).mul ((hasDerivAt_expPartialW 480 x).add hd_last)).congr_deriv ?_
    dsimp only [Pi.add_apply, expPartialW, h2']
    rw [sum_range_succ _ 480, show (481 : ℕ) = 480 + 1 from rfl, Nat.factorial_succ, pow_succ]
    generalize hfac_eq : (480 : ℕ).factorial = f480
    have hf_pos : 0 < f480 := hfac_eq ▸ Nat.factorial_pos 480
    have hf_ne : (f480 : ℝ) ≠ 0 := by exact_mod_cast hf_pos.ne'
    generalize (∑ k ∈ range 480, x ^ k / (k.factorial : ℝ)) = s480
    push_cast; field_simp; ring
  have hint2 : IntervalIntegrable h2' MeasureTheory.volume 0 s :=
    (by unfold h2'; fun_prop : Continuous h2').intervalIntegrable 0 s
  have hftc2 := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun x _ => hd2 x) hint2
  have hge2 : 0 ≤ ∫ x in (0 : ℝ)..s, h2' x := by
    refine intervalIntegral.integral_nonneg hs0 fun x hx => ?_
    dsimp only [h2']
    have hx0 := hx.1
    have hxs : x ≤ 36 := hx.2.trans hs36
    have h1x : 0 ≤ 1 - 2 * x / 481 := by linarith
    have hf_pos := Nat.factorial_pos 480
    generalize (480 : ℕ).factorial = f480 at hf_pos ⊢
    positivity
  have hh2_0 : h2 0 = 1 := by simp [h2, expPartialW_zero, zero_pow (by omega : (481 : ℕ) ≠ 0)]
  have hhigh : Real.exp s ≤ expPartialW 480 s + 2 * (s ^ 481 / ((481 : ℕ).factorial : ℝ)) := by
    have hge : 1 ≤ h2 s := by linarith
    have hm := mul_le_mul_of_nonneg_left hge (Real.exp_pos s).le
    dsimp only [h2] at hm
    rwa [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul, mul_one] at hm
  exact ⟨hlow, hhigh⟩

private lemma expPosLoop256_sound {u : ℕ} (sNum : ℤ) (hsNum : sNum = Int.ofNat (u * u)) :
    ∀ (rem k : ℕ) (term acc : Int × Int),
      1 ≤ k →
      memLag ((((u : ℝ) ^ 2 / 65536) ^ (k - 1)) / ((k - 1).factorial : ℝ)) term →
      memLag (∑ j ∈ range k, (((u : ℝ) ^ 2 / 65536) ^ j) / (j.factorial : ℝ)) acc →
      let res := expPosLoop256 sNum rem k term acc
      memLag ((((u : ℝ) ^ 2 / 65536) ^ (k - 1 + rem)) / ((k - 1 + rem).factorial : ℝ)) res.1 ∧
        memLag (∑ j ∈ range (k + rem), (((u : ℝ) ^ 2 / 65536) ^ j) / (j.factorial : ℝ)) res.2
  | 0, k, term, acc, _, hterm, hacc => by
    simp only [expPosLoop256, add_zero]; exact ⟨hterm, hacc⟩
  | rem + 1, k, term, acc, hk1, hterm, hacc => by
    simp only [expPosLoop256]
    set s : ℝ := (u : ℝ) ^ 2 / 65536
    have hsNumR : (sNum : ℝ) = (u : ℝ) ^ 2 := by
      rw [hsNum]; push_cast [Int.ofNat_eq_natCast]; ring
    have hden_pos : (0 : ℤ) < Int.ofNat (65536 * k) := by
      simp only [Int.ofNat_eq_natCast]; omega
    have hmul : memLag ((s ^ (k - 1) / ((k - 1).factorial : ℝ)) * (sNum : ℝ))
        (term.1 * sNum, term.2 * sNum) := by
      have hm := ivMulIntL_sound hterm sNum
      have hs0 : 0 ≤ sNum := by rw [hsNum]; simp only [Int.ofNat_eq_natCast]; positivity
      simpa [ivMulIntL, hs0] using hm
    have hdiv := ivDivPosL_sound hmul hden_pos
    have hval : (s ^ (k - 1) / ((k - 1).factorial : ℝ)) * (sNum : ℝ) /
        ((Int.ofNat (65536 * k) : ℤ) : ℝ) = s ^ k / (k.factorial : ℝ) := by
      rcases k with _ | m
      · omega
      rw [Nat.add_sub_cancel, Nat.factorial_succ]
      have hs65536 : (u : ℝ) ^ 2 = s * 65536 := by dsimp only [s]; ring
      rw [hsNumR, hs65536, pow_succ s m]
      push_cast [Int.ofNat_eq_natCast]
      have hmfac : (m.factorial : ℝ) ≠ 0 := by exact_mod_cast (Nat.factorial_pos m).ne'
      have hm1 : (m : ℝ) + 1 ≠ 0 := by positivity
      field_simp
    rw [hval] at hdiv
    have hacc' : memLag (∑ j ∈ range (k + 1), s ^ j / (j.factorial : ℝ))
        (ivAddL acc (ivDivPosL (term.1 * sNum, term.2 * sNum) (Int.ofNat (65536 * k)))) := by
      rw [sum_range_succ]; exact ivAddL_sound hacc hdiv
    have ih := expPosLoop256_sound sNum hsNum rem (k + 1) _ _ (by omega)
      (by simpa using hdiv) hacc'
    simpa [show k + (rem + 1) = k + 1 + rem by omega,
      show k - 1 + (rem + 1) = k + rem by omega] using ih

theorem expNegU256_sound {u : ℕ} (hu : u ≤ 1536) :
    memLag (Real.exp (-((u : ℝ) / 256) ^ 2)) (expNegU256 u) := by
  unfold expNegU256
  rcases Nat.eq_zero_or_pos u with rfl | hu_pos
  · simp [memLag]
  · have hub : (u == 0) = false := beq_false_of_ne hu_pos.ne'
    rw [hub]; dsimp only
    set s : ℝ := (u : ℝ) ^ 2 / 65536
    have hs_eq : ((u : ℝ) / 256) ^ 2 = s := by dsimp only [s]; ring
    rw [hs_eq]
    have hs0 : 0 ≤ s := by dsimp only [s]; positivity
    have hs36 : s ≤ 36 := by
      dsimp only [s]
      have huR : (u : ℝ) ≤ 1536 := by exact_mod_cast hu
      nlinarith [show (0 : ℝ) ≤ u by positivity]
    have hd1 : memLag (s ^ 0 / ((0 : ℕ).factorial : ℝ)) (dLag, dLag) := by simp [memLag]
    have hd2 : memLag (∑ j ∈ range 1, s ^ j / (j.factorial : ℝ)) (dLag, dLag) := by simp [memLag]
    obtain ⟨hterm, hacc⟩ := expPosLoop256_sound (u := u) (Int.ofNat (u * u)) rfl 480 1
      (dLag, dLag) (dLag, dLag) le_rfl hd1 hd2
    set termLast := (expPosLoop256 (Int.ofNat (u * u)) 480 1 (dLag, dLag) (dLag, dLag)).1
    set acc := (expPosLoop256 (Int.ofNat (u * u)) 480 1 (dLag, dLag) (dLag, dLag)).2
    change memLag (s ^ 480 / ((480 : ℕ).factorial : ℝ)) termLast at hterm
    obtain ⟨hexp_lo, hexp_hi⟩ := exp_taylor_480_bounds_wide hs0 hs36
    have hacc1_ge : dLag ≤ acc.1 := by
      have hloop_ge : ∀ (rem k : ℕ) (t a : Int × Int), 0 ≤ t.1 → dLag ≤ a.1 →
          dLag ≤ (expPosLoop256 (Int.ofNat (u * u)) rem k t a).2.1 := by
        intro rem
        induction rem with
        | zero => intro _ _ a _ ha; exact ha
        | succ rem ih =>
          intro k t a ht ha
          simp only [expPosLoop256]
          have hmul0 : 0 ≤ t.1 * Int.ofNat (u * u) :=
            mul_nonneg ht (by simp only [Int.ofNat_eq_natCast]; positivity)
          have hdiv0 : 0 ≤ (ivDivPosL (t.1 * Int.ofNat (u * u), t.2 * Int.ofNat (u * u))
              (Int.ofNat (65536 * k))).1 :=
            Int.ediv_nonneg hmul0 (by simp only [Int.ofNat_eq_natCast]; positivity)
          exact ih (k + 1) _ _ hdiv0 (by simp only [ivAddL]; omega)
      exact hloop_ge 480 1 (dLag, dLag) (dLag, dLag) dLag_pos_int.le le_rfl
    have hacc1_pos : 0 < acc.1 := dLag_pos_int.trans_le hacc1_ge
    set sNum : ℤ := Int.ofNat (u * u)
    set remHi : ℤ := 2 * (-((-termLast.2 * sNum) / Int.ofNat (65536 * 481)))
    have hrem_le : 2 * (s ^ 481 / ((481 : ℕ).factorial : ℝ)) * (dLag : ℝ) ≤ (remHi : ℝ) := by
      have hden_pos : (0 : ℤ) < Int.ofNat (65536 * 481) := by
        simp only [Int.ofNat_eq_natCast]; positivity
      have hsNum_nonneg : (0 : ℝ) ≤ (sNum : ℝ) := by
        dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have ht_hi : (s ^ 480 / ((480 : ℕ).factorial : ℝ)) * (sNum : ℝ) * (dLag : ℝ) ≤
          ((termLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right hterm.2 hsNum_nonneg
        linarith [mul_right_comm (s ^ 480 / ((480 : ℕ).factorial : ℝ)) (dLag : ℝ) (sNum : ℝ)]
      have hval481 : (s ^ 481 / ((481 : ℕ).factorial : ℝ)) * (dLag : ℝ) *
          ((Int.ofNat (65536 * 481) : ℤ) : ℝ) =
          (s ^ 480 / ((480 : ℕ).factorial : ℝ)) * (sNum : ℝ) * (dLag : ℝ) := by
        have hsNumR : (sNum : ℝ) = s * 65536 := by
          dsimp only [sNum, s]; push_cast [Int.ofNat_eq_natCast]; ring
        rw [show (481 : ℕ) = 480 + 1 from rfl, Nat.factorial_succ, pow_succ s 480, hsNumR]
        generalize hfac_eq : (480 : ℕ).factorial = f480
        have hf_pos : 0 < f480 := hfac_eq ▸ Nat.factorial_pos 480
        have hf_ne : (f480 : ℝ) ≠ 0 := by exact_mod_cast hf_pos.ne'
        generalize s ^ 480 = sp480
        push_cast [Int.ofNat_eq_natCast]; field_simp; ring
      have hceil := le_neg_ediv_neg_of_mul hden_pos (hval481.trans_le ht_hi)
      dsimp only [remHi]
      rw [show -termLast.2 * sNum = -(termLast.2 * sNum) by ring]
      push_cast at hceil ⊢; linarith
    set accHi : ℤ := acc.2 + remHi
    have hexp_s_hi : Real.exp s * (dLag : ℝ) ≤ (accHi : ℝ) := by
      have h1 : expPartialW 480 s * (dLag : ℝ) ≤ (acc.2 : ℝ) := hacc.2
      have h2 := mul_le_mul_of_nonneg_right hexp_hi dLag_pos.le
      rw [add_mul] at h2
      dsimp only [accHi]; push_cast; linarith
    have hexp_s_lo : (acc.1 : ℝ) ≤ Real.exp s * (dLag : ℝ) :=
      hacc.1.trans (mul_le_mul_of_nonneg_right hexp_lo dLag_pos.le)
    have haccHi_pos : 0 < accHi := by
      have hposR : (0 : ℝ) < (accHi : ℝ) := (mul_pos (Real.exp_pos s) dLag_pos).trans_le hexp_s_hi
      exact_mod_cast hposR
    rw [Real.exp_neg]
    refine ⟨ediv_le_of_mul haccHi_pos ?_, le_neg_ediv_neg_of_mul hacc1_pos ?_⟩
    · have hm := mul_le_mul_of_nonneg_left hexp_s_hi
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) dLag_pos.le)
      push_cast
      calc ((dLag : ℝ) * dLag)
          = (Real.exp s)⁻¹ * (dLag : ℝ) * (Real.exp s * (dLag : ℝ)) := by
            field_simp [(Real.exp_pos s).ne']
        _ ≤ (Real.exp s)⁻¹ * (dLag : ℝ) * (accHi : ℝ) := hm
    · have hm := mul_le_mul_of_nonneg_left hexp_s_lo
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) dLag_pos.le)
      push_cast
      calc (Real.exp s)⁻¹ * (dLag : ℝ) * (acc.1 : ℝ)
          ≤ (Real.exp s)⁻¹ * (dLag : ℝ) * (Real.exp s * (dLag : ℝ)) := hm
        _ = (dLag : ℝ) * dLag := by field_simp [(Real.exp_pos s).ne']

private def gamCoeffW (a : ℕ) : ℕ → ℝ
  | 0 => 2 / (a + 2 : ℝ)
  | k + 1 => gamCoeffW a k * (2 / (a + 2 + 2 * (k + 1) : ℝ))

private lemma gamCoeffW_pos (a : ℕ) : ∀ k : ℕ, 0 < gamCoeffW a k
  | 0 => by unfold gamCoeffW; positivity
  | k + 1 => by unfold gamCoeffW; have := gamCoeffW_pos a k; positivity

private def gamTermW (a k : ℕ) (r : ℝ) : ℝ :=
  gamCoeffW a k * r ^ (a + 2 + 2 * k) * Real.exp (-r ^ 2)

private lemma hasDerivAt_gamTermW (a k : ℕ) (r : ℝ) :
    HasDerivAt (gamTermW a k)
      (((a + 2 + 2 * k : ℝ) * gamCoeffW a k * r ^ (a + 1 + 2 * k) -
        2 * gamCoeffW a k * r ^ (a + 3 + 2 * k)) * Real.exp (-r ^ 2)) r := by
  unfold gamTermW
  have hd_pow : HasDerivAt (fun t : ℝ => gamCoeffW a k * t ^ (a + 2 + 2 * k))
      (gamCoeffW a k * ((a + 2 + 2 * k : ℕ) : ℝ) * r ^ (a + 1 + 2 * k)) r := by
    refine ((hasDerivAt_pow (a + 2 + 2 * k) r).const_mul (gamCoeffW a k)).congr_deriv ?_
    rw [show a + 2 + 2 * k - 1 = a + 1 + 2 * k by omega]; ring
  have hd_exp : HasDerivAt (fun t : ℝ => Real.exp (-t ^ 2)) (-2 * r * Real.exp (-r ^ 2)) r := by
    refine ((Real.hasDerivAt_exp (-r ^ 2)).comp r (hasDerivAt_pow 2 r).neg).congr_deriv ?_
    ring
  refine (hd_pow.mul hd_exp).congr_deriv ?_
  have hpow : r ^ (a + 2 + 2 * k) * r = r ^ (a + 3 + 2 * k) := by
    rw [← pow_succ, show a + 2 + 2 * k + 1 = a + 3 + 2 * k by omega]
  push_cast
  linear_combination (-2 * gamCoeffW a k * Real.exp (-r ^ 2)) * hpow

private lemma hasDerivAt_gamPartialW (a : ℕ) : ∀ M : ℕ, ∀ r : ℝ,
    HasDerivAt (fun t => ∑ k ∈ range (M + 1), gamTermW a k t)
      ((2 * r ^ (a + 1) - 2 * gamCoeffW a M * r ^ (a + 3 + 2 * M)) * Real.exp (-r ^ 2)) r
  | 0, r => by
    have he : (fun t => ∑ k ∈ range 1, gamTermW a k t) = gamTermW a 0 := by funext t; simp
    rw [he]
    refine (hasDerivAt_gamTermW a 0 r).congr_deriv ?_
    simp only [gamCoeffW, Nat.cast_zero, mul_zero, add_zero]
    have hne : (a : ℝ) + 2 ≠ 0 := by positivity
    rw [mul_div_cancel₀ 2 hne]
  | M + 1, r => by
    have he : (fun t => ∑ k ∈ range (M + 2), gamTermW a k t) =
        fun t => (∑ k ∈ range (M + 1), gamTermW a k t) + gamTermW a (M + 1) t := by
      funext t; exact sum_range_succ _ (M + 1)
    rw [he]
    refine ((hasDerivAt_gamPartialW a M r).add (hasDerivAt_gamTermW a (M + 1) r)).congr_deriv ?_
    have hc : (a + 2 + 2 * (M + 1 : ℕ) : ℝ) * gamCoeffW a (M + 1) = 2 * gamCoeffW a M := by
      conv_lhs => rw [gamCoeffW]
      have hne : (a : ℝ) + 2 + 2 * ((M : ℝ) + 1) ≠ 0 := by positivity
      push_cast; field_simp
    have h1 : a + 1 + 2 * (M + 1) = a + 3 + 2 * M := by omega
    rw [h1]
    linear_combination (r ^ (a + 3 + 2 * M) * Real.exp (-r ^ 2)) * hc

private lemma F0Val_series_480_bounds_wide (a : ℕ) {r : ℝ} (hr0 : 0 ≤ r) (hr6 : r ≤ 6) :
    (∑ k ∈ range 481, gamTermW a k r) ≤ F0Val a r ∧
      F0Val a r ≤ (∑ k ∈ range 481, gamTermW a k r) + 2 * gamTermW a 481 r := by
  set S : ℝ → ℝ := fun t => ∑ k ∈ range 481, gamTermW a k t
  set S' : ℝ → ℝ := fun t =>
    (2 * t ^ (a + 1) - 2 * gamCoeffW a 480 * t ^ (a + 3 + 2 * 480)) * Real.exp (-t ^ 2)
  have hS0 : S 0 = 0 := sum_eq_zero fun k _ => by
    simp [gamTermW, zero_pow (by omega : a + 2 + 2 * k ≠ 0)]
  have hintS : IntervalIntegrable S' MeasureTheory.volume 0 r :=
    (by unfold S'; fun_prop : Continuous S').intervalIntegrable 0 r
  have hintF : IntervalIntegrable (fun t : ℝ => 2 * t ^ (a + 1) * Real.exp (-t ^ 2))
      MeasureTheory.volume 0 r :=
    (by fun_prop : Continuous fun t : ℝ => 2 * t ^ (a + 1) * Real.exp (-t ^ 2)).intervalIntegrable 0 r
  have hftcS := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun t _ => hasDerivAt_gamPartialW a 480 t) hintS
  have hlow : S r ≤ F0Val a r := by
    have hle := intervalIntegral.integral_mono_on hr0 hintS hintF fun t ht => by
      dsimp only [S']
      have ht0 := ht.1
      have hpos : 0 ≤ 2 * gamCoeffW a 480 * t ^ (a + 3 + 2 * 480) * Real.exp (-t ^ 2) := by
        have hg := gamCoeffW_pos a 480
        generalize gamCoeffW a 480 = g480 at hg ⊢; positivity
      linarith
    unfold F0Val; linarith
  set U : ℝ → ℝ := fun t => S t + 2 * gamTermW a 481 t
  set U' : ℝ → ℝ := fun t =>
    (2 * t ^ (a + 1) +
      gamCoeffW a 481 * ((a + 964 : ℝ) - 4 * t ^ 2) * t ^ (a + 963)) * Real.exp (-t ^ 2)
  have hdU : ∀ t : ℝ, HasDerivAt U (U' t) t := fun t => by
    refine ((hasDerivAt_gamPartialW a 480 t).add ((hasDerivAt_gamTermW a 481 t).const_mul 2)).congr_deriv ?_
    dsimp only [U']
    have hc : (a + 2 + 2 * (481 : ℕ) : ℝ) * gamCoeffW a 481 = 2 * gamCoeffW a 480 := by
      rw [show (481 : ℕ) = 480 + 1 from rfl]
      conv_lhs => rw [gamCoeffW]
      generalize gamCoeffW a 480 = g480
      have hne : (a : ℝ) + 2 + 2 * ((480 : ℝ) + 1) ≠ 0 := by positivity
      push_cast; field_simp; ring
    have hpow : t ^ (a + 3 + 2 * 481) = t ^ 2 * t ^ (a + 963) := by
      rw [← pow_add, show a + 3 + 2 * 481 = 2 + (a + 963) by omega]
    have h1 : a + 3 + 2 * 480 = a + 963 := by omega
    have h2 : a + 1 + 2 * 481 = a + 963 := by omega
    rw [h1, h2, hpow]
    push_cast at hc
    generalize gamCoeffW a 480 = g480 at hc ⊢
    generalize gamCoeffW a 481 = g481 at hc ⊢
    linear_combination (t ^ (a + 963) * Real.exp (-t ^ 2)) * hc
  have hintU : IntervalIntegrable U' MeasureTheory.volume 0 r :=
    (by unfold U'; fun_prop : Continuous U').intervalIntegrable 0 r
  have hftcU := intervalIntegral.integral_eq_sub_of_hasDerivAt (fun t _ => hdU t) hintU
  have hU0 : U 0 = 0 := by
    simp [U, hS0, gamTermW, zero_pow (by omega : a + 2 + 2 * 481 ≠ 0)]
  have hhigh : F0Val a r ≤ U r := by
    have hle := intervalIntegral.integral_mono_on hr0 hintF hintU fun t ht => by
      dsimp only [U']
      have ht0 := ht.1
      have htr : t ≤ 6 := ht.2.trans hr6
      have hcoef : 0 ≤ (a + 964 : ℝ) - 4 * t ^ 2 := by nlinarith
      have hpos : 0 ≤ gamCoeffW a 481 * ((a + 964 : ℝ) - 4 * t ^ 2) *
          t ^ (a + 963) * Real.exp (-t ^ 2) := by
        have hg := gamCoeffW_pos a 481
        generalize gamCoeffW a 481 = g481 at hg ⊢; positivity
      linarith
    unfold F0Val; linarith
  exact ⟨hlow, hhigh⟩

private lemma gamSeriesLoop256_sound {a u : ℕ} (sNum : ℤ) (hs : sNum = Int.ofNat (u * u)) :
    ∀ (rem k : ℕ) (t s : Int × Int),
      1 ≤ k →
      memLag (gamTermW a (k - 1) ((u : ℝ) / 256)) t →
      memLag (∑ j ∈ range k, gamTermW a j ((u : ℝ) / 256)) s →
      let res := gamSeriesLoop256 sNum a rem k t s
      memLag (gamTermW a (k - 1 + rem) ((u : ℝ) / 256)) res.1 ∧
        memLag (∑ j ∈ range (k + rem), gamTermW a j ((u : ℝ) / 256)) res.2
  | 0, k, t, s, _, ht, hsAcc => by
    simp only [gamSeriesLoop256, add_zero]; exact ⟨ht, hsAcc⟩
  | rem + 1, k, t, s, hk1, ht, hsAcc => by
    simp only [gamSeriesLoop256]
    set r : ℝ := (u : ℝ) / 256
    have hden_pos : (0 : ℤ) < Int.ofNat (32768 * (a + 2 + 2 * k)) := by
      simp only [Int.ofNat_eq_natCast]; positivity
    have hmul : memLag (gamTermW a (k - 1) r * (sNum : ℝ)) (t.1 * sNum, t.2 * sNum) := by
      have hm := ivMulIntL_sound ht sNum
      have hs0 : 0 ≤ sNum := by rw [hs]; simp only [Int.ofNat_eq_natCast]; positivity
      simpa [ivMulIntL, hs0] using hm
    have hdiv := ivDivPosL_sound hmul hden_pos
    have hval : gamTermW a (k - 1) r * (sNum : ℝ) /
        ((Int.ofNat (32768 * (a + 2 + 2 * k)) : ℤ) : ℝ) = gamTermW a k r := by
      rcases k with _ | m
      · omega
      rw [Nat.add_sub_cancel]
      unfold gamTermW
      conv_rhs => rw [gamCoeffW]
      rw [hs]
      generalize gamCoeffW a m = gm
      have hpow : r ^ (a + 2 + 2 * (m + 1)) = r ^ (a + 2 + 2 * m) * r ^ 2 := by
        rw [← pow_add, show a + 2 + 2 * (m + 1) = a + 2 + 2 * m + 2 by omega]
      have hr2 : r ^ 2 = (u : ℝ) ^ 2 / 65536 := by dsimp only [r]; ring
      rw [hpow, hr2]
      generalize r ^ (a + 2 + 2 * m) = rp
      push_cast [Int.ofNat_eq_natCast]
      have hne : (a : ℝ) + 2 + 2 * ((m : ℝ) + 1) ≠ 0 := by positivity
      field_simp; ring
    rw [hval] at hdiv
    have hsAcc' : memLag (∑ j ∈ range (k + 1), gamTermW a j r)
        (ivAddL s (ivDivPosL (t.1 * sNum, t.2 * sNum) (Int.ofNat (32768 * (a + 2 + 2 * k))))) := by
      rw [sum_range_succ]; exact ivAddL_sound hsAcc hdiv
    have ih := gamSeriesLoop256_sound sNum hs rem (k + 1) _ _ (by omega)
      (by simpa using hdiv) hsAcc'
    simpa [show k + (rem + 1) = k + 1 + rem by omega,
      show k - 1 + (rem + 1) = k + rem by omega] using ih

private lemma f0AndBdy0_256_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (a : ℕ) {i : ℕ} (hi : i < uArr.size) :
    let res := f0AndBdy0_256 uArr (expNegArr256 uArr) a i
    memLag (F0Val a ((uArr.getD i 0 : ℝ) / 256)) res.1 ∧
      memLag (bdyVal a 0 ((uArr.getD i 0 : ℝ) / 256)) res.2 := by
  dsimp only
  unfold f0AndBdy0_256
  set u := uArr.getD i 0
  have hu1536 : u ≤ 1536 := dyadEdges256_le_1536 hu hi
  rcases Nat.eq_zero_or_pos u with h0 | hu_pos
  · rw [h0]; simp [F0Val, bdyVal, rTilde, memLag, zero_pow (by omega : a + 2 ≠ 0)]
  · have hub : (u == 0) = false := beq_false_of_ne hu_pos.ne'
    dsimp only
    change memLag (F0Val a ((u : ℝ) / 256)) (if (u == 0) = true then ((0, 0), (0, 0)) else _).1 ∧
      memLag (bdyVal a 0 ((u : ℝ) / 256)) (if (u == 0) = true then ((0, 0), (0, 0)) else _).2
    rw [hub, ite_eq_right Bool.false_ne_true]; dsimp only
    set r : ℝ := (u : ℝ) / 256
    have hr0 : 0 ≤ r := by dsimp only [r]; positivity
    have hr6 : r ≤ 6 := by
      dsimp only [r]
      have huR : (u : ℝ) ≤ 1536 := by exact_mod_cast hu1536
      linarith
    have hexp : memLag (Real.exp (-r ^ 2)) ((expNegArr256 uArr).getD i (0, 0)) := by
      unfold expNegArr256
      rw [array_ofFn_getD _ i (0, 0) hi]
      exact expNegU256_sound hu1536
    set rPowNum : ℤ := Int.ofNat (u ^ (a + 2))
    set rPowDen : ℤ := (2 : ℤ) ^ (8 * (a + 2))
    set e := (expNegArr256 uArr).getD i (0, 0)
    set pref := ivDivPosL (e.1 * rPowNum, e.2 * rPowNum) rPowDen
    have hpref : memLag (bdyVal a 0 r) pref := by
      have hm := ivMulIntL_sound hexp rPowNum
      have hn0 : 0 ≤ rPowNum := by
        dsimp only [rPowNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have hm' : memLag (Real.exp (-r ^ 2) * (rPowNum : ℝ)) (e.1 * rPowNum, e.2 * rPowNum) := by
        simpa [ivMulIntL, hn0] using hm
      have hd_pos : 0 < rPowDen := by dsimp only [rPowDen]; positivity
      have hdiv := ivDivPosL_sound hm' hd_pos
      have hbdy_eq : Real.exp (-r ^ 2) * (rPowNum : ℝ) / (rPowDen : ℝ) = bdyVal a 0 r := by
        have hrpow : r ^ (a + 2) = (rPowNum : ℝ) / (rPowDen : ℝ) := by
          dsimp only [r, rPowNum, rPowDen]
          push_cast [Int.ofNat_eq_natCast]
          rw [div_pow, show (256 : ℝ) = 2 ^ 8 by norm_num, ← pow_mul]
        unfold bdyVal rTilde
        simp only [eval_one, mul_one, hrpow]; ring
      rwa [hbdy_eq] at hdiv
    set t0 := ivDivPosL (pref.1 * 2, pref.2 * 2) (Int.ofNat (a + 2))
    have ht0 : memLag (gamTermW a 0 r) t0 := by
      have hm := ivMulIntL_sound hpref 2
      have hm' : memLag (bdyVal a 0 r * 2) (pref.1 * 2, pref.2 * 2) := by simpa [ivMulIntL] using hm
      have hdiv := ivDivPosL_sound hm'
        (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (a + 2))
      have heq : bdyVal a 0 r * 2 / ((Int.ofNat (a + 2) : ℤ) : ℝ) = gamTermW a 0 r := by
        unfold bdyVal gamTermW gamCoeffW rTilde
        simp only [eval_one, mul_one, mul_zero, add_zero]
        push_cast [Int.ofNat_eq_natCast]; ring
      rwa [heq] at hdiv
    have hs0 : memLag (∑ j ∈ range 1, gamTermW a j r) t0 := by simpa using ht0
    set sNum : ℤ := Int.ofNat (u * u)
    obtain ⟨htLast, hsAcc⟩ := gamSeriesLoop256_sound (a := a) (u := u) sNum rfl 480 1 t0 t0
      le_rfl ht0 hs0
    change memLag (gamTermW a 480 r) (gamSeriesLoop256 sNum a 480 1 t0 t0).1 at htLast
    change memLag (∑ j ∈ range 481, gamTermW a j r) (gamSeriesLoop256 sNum a 480 1 t0 t0).2 at hsAcc
    generalize gamSeriesLoop256 sNum a 480 1 t0 t0 = gs at htLast hsAcc ⊢
    rcases gs with ⟨tLast, sAcc⟩
    dsimp only at htLast hsAcc ⊢
    obtain ⟨hF_lo, hF_hi⟩ := F0Val_series_480_bounds_wide a hr0 hr6
    set rem : ℤ := 2 * (-((-tLast.2 * sNum) / Int.ofNat (32768 * (a + 2 + 2 * 481))))
    have hrem : 2 * gamTermW a 481 r * (dLag : ℝ) ≤ (rem : ℝ) := by
      have hden_pos : (0 : ℤ) < Int.ofNat (32768 * (a + 2 + 2 * 481)) := by
        simp only [Int.ofNat_eq_natCast]; positivity
      have hs_nonneg : (0 : ℝ) ≤ (sNum : ℝ) := by
        dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have ht_hi : gamTermW a 480 r * (sNum : ℝ) * (dLag : ℝ) ≤ ((tLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right htLast.2 hs_nonneg
        linarith [show gamTermW a 480 r * (dLag : ℝ) * (sNum : ℝ) =
          gamTermW a 480 r * (sNum : ℝ) * (dLag : ℝ) by ring]
      have hval481 : gamTermW a 481 r * (dLag : ℝ) *
          ((Int.ofNat (32768 * (a + 2 + 2 * 481)) : ℤ) : ℝ) =
          gamTermW a 480 r * (sNum : ℝ) * (dLag : ℝ) := by
        rw [show (481 : ℕ) = 480 + 1 from rfl]
        unfold gamTermW
        conv_lhs => rw [gamCoeffW]
        generalize gamCoeffW a 480 = g480
        have hpow : r ^ (a + 2 + 2 * (480 + 1)) = r ^ (a + 2 + 2 * 480) * r ^ 2 := by
          rw [← pow_add, show a + 2 + 2 * (480 + 1) = a + 2 + 2 * 480 + 2 by omega]
        have hr2 : r ^ 2 = (u : ℝ) ^ 2 / 65536 := by dsimp only [r]; ring
        have hsR : (sNum : ℝ) = (u : ℝ) ^ 2 := by
          dsimp only [sNum]; push_cast [Int.ofNat_eq_natCast]; ring
        rw [hpow, hr2, hsR]
        generalize r ^ (a + 2 + 2 * 480) = rp
        generalize Real.exp (-((u : ℝ) ^ 2 / 65536)) = ex
        push_cast [Int.ofNat_eq_natCast]
        have hne : (a : ℝ) + 2 + 2 * ((480 : ℝ) + 1) ≠ 0 := by
          linarith [Nat.cast_nonneg (α := ℝ) a]
        field_simp; ring
      have hceil := le_neg_ediv_neg_of_mul hden_pos (hval481.trans_le ht_hi)
      dsimp only [rem]
      rw [show -tLast.2 * sNum = -(tLast.2 * sNum) by ring]
      push_cast at hceil ⊢; linarith
    refine ⟨⟨hsAcc.1.trans (mul_le_mul_of_nonneg_right hF_lo dLag_pos.le), ?_⟩, hpref⟩
    have h2 := mul_le_mul_of_nonneg_right hF_hi dLag_pos.le
    rw [add_mul] at h2; push_cast; linarith [hsAcc.2]

private lemma dyadLagInt_zero (uArr : Array ℕ) (a i : ℕ) :
    dyadLagInt uArr a 0 i =
      F0Val a ((uArr.getD (i + 1) 0 : ℝ) / 256) - F0Val a ((uArr.getD i 0 : ℝ) / 256) := by
  unfold dyadLagInt F0Val
  simp only [rTilde, eval_one, mul_one]
  have hint : ∀ u v : ℝ, IntervalIntegrable
      (fun t : ℝ => 2 * t ^ (a + 1) * Real.exp (-t ^ 2)) MeasureTheory.volume u v :=
    fun u v => (by fun_prop : Continuous fun t : ℝ => 2 * t ^ (a + 1) * Real.exp (-t ^ 2)).intervalIntegrable u v
  exact (intervalIntegral.integral_interval_sub_left (hint _ _) (hint _ _)).symm

private lemma hasDerivAt_neg_bdyVal_wide (a n : ℕ) (r : ℝ) :
    HasDerivAt (fun t => -bdyVal a n t)
      ((n + 1 : ℝ) * (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde (n + 1) a).eval (r ^ 2)) +
        ((2 * n + a : ℝ) / 2) * (2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2))) r := by
  have hd_pow : HasDerivAt (fun t : ℝ => t ^ (a + 2)) (((a + 2 : ℕ) : ℝ) * r ^ (a + 1)) r := by
    simpa using hasDerivAt_pow (a + 2) r
  have hd_exp : HasDerivAt (fun t : ℝ => Real.exp (-t ^ 2)) (-2 * r * Real.exp (-r ^ 2)) r := by
    refine ((Real.hasDerivAt_exp (-r ^ 2)).comp r (hasDerivAt_pow 2 r).neg).congr_deriv ?_
    ring
  have hd_poly : HasDerivAt (fun t : ℝ => (rTilde n a).eval (t ^ 2))
      ((rTilde n a).derivative.eval (r ^ 2) * (2 * r)) r := by
    have heq : (fun t : ℝ => (rTilde n a).eval (t ^ 2)) =
        fun t => ((rTilde n a).comp (X * X)).eval t := by funext t; simp [sq]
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
      2 * ((rTilde n a).eval (r ^ 2) - (rTilde n (a + 1)).eval (r ^ 2)) * Real.exp (-r ^ 2)) * hpow +
    (2 * r ^ (a + 1) * Real.exp (-r ^ 2)) * h2

private lemma dyadLagInt_succ (uArr : Array ℕ) (a n i : ℕ) :
    dyadLagInt uArr a (n + 1) i =
      ((dyadLagInt uArr a n i * (-(2 * (n : ℝ) + a)) +
        (bdyVal a n ((uArr.getD (i + 1) 0 : ℝ) / 256) -
          bdyVal a n ((uArr.getD i 0 : ℝ) / 256)) * (-2)) /
        (2 * ((n : ℝ) + 1))) := by
  set ra := (uArr.getD i 0 : ℝ) / 256
  set rb := (uArr.getD (i + 1) 0 : ℝ) / 256
  set g1 : ℝ → ℝ := fun r => 2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde (n + 1) a).eval (r ^ 2)
  set g0 : ℝ → ℝ := fun r => 2 * r ^ (a + 1) * Real.exp (-r ^ 2) * (rTilde n a).eval (r ^ 2)
  have hg1 : IntervalIntegrable g1 MeasureTheory.volume ra rb :=
    (by unfold g1; fun_prop : Continuous g1).intervalIntegrable ra rb
  have hg0 : IntervalIntegrable g0 MeasureTheory.volume ra rb :=
    (by unfold g0; fun_prop : Continuous g0).intervalIntegrable ra rb
  have hcomb : IntervalIntegrable
      (fun r => (n + 1 : ℝ) * g1 r + ((2 * n + a : ℝ) / 2) * g0 r) MeasureTheory.volume ra rb :=
    (hg1.const_mul _).add (hg0.const_mul _)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun r _ => hasDerivAt_neg_bdyVal_wide a n r) hcomb
  rw [intervalIntegral.integral_add (hg1.const_mul _) (hg0.const_mul _),
    intervalIntegral.integral_const_mul, intervalIntegral.integral_const_mul] at hftc
  change (n + 1 : ℝ) * dyadLagInt uArr a (n + 1) i + ((2 * n + a : ℝ) / 2) * dyadLagInt uArr a n i =
    -bdyVal a n rb - -bdyVal a n ra at hftc
  have hne : 2 * ((n : ℝ) + 1) ≠ 0 := by positivity
  rw [eq_div_iff hne]; linarith

private lemma bdyVal_succ_256 (a n u : ℕ) :
    bdyVal a (n + 1) ((u : ℝ) / 256) =
      if u = 0 then 0
      else
        ((bdyVal a n ((u : ℝ) / 256) *
            (((u : ℝ) ^ 2 - 65536 * (2 * (n : ℝ) + 1 + a)) / 65536)) +
          (if n = 0 then 0 else bdyVal a (n - 1) ((u : ℝ) / 256)) * (-(n + a : ℝ))) /
          ((n : ℝ) + 1) := by
  by_cases hu0 : u = 0
  · subst hu0; simp [bdyVal, zero_pow (by omega : a + 2 ≠ 0)]
  · rw [ite_eq_right hu0]
    set r : ℝ := (u : ℝ) / 256
    have hr2 : ((u : ℝ) ^ 2 - 65536 * (2 * (n : ℝ) + 1 + a)) / 65536 =
        r ^ 2 - (2 * (n : ℝ) + 1 + a) := by dsimp only [r]; ring
    rw [hr2]
    have hne : ((n : ℝ) + 1) ≠ 0 := by positivity
    rw [eq_div_iff hne]
    cases n with
    | zero =>
      simp only [↓reduceIte, zero_mul, add_zero, Nat.cast_zero]
      unfold bdyVal
      simp only [rTilde, eval_sub, eval_X, eval_C, eval_one, mul_one]; ring
    | succ m =>
      simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte, Nat.add_sub_cancel]
      have hrec := congrArg (Polynomial.eval (r ^ 2)) (rTilde_rec_succ m a)
      simp only [eval_mul, eval_sub, eval_X, eval_C] at hrec
      unfold bdyVal
      push_cast at hrec ⊢
      linear_combination (r ^ (a + 2) * Real.exp (-r ^ 2)) * hrec

private lemma array_push_getD_lt_wide {α : Type*} (xs : Array α) (x d : α) {i : ℕ} (h : i < xs.size) :
    (xs.push x).getD i d = xs.getD i d := by
  rw [array_getD_lt_wide (xs.push x) i d (by rw [Array.size_push]; omega),
    Array.getElem_push_lt h, array_getD_lt_wide xs i d h]

private lemma array_push_getD_eq_wide {α : Type*} (xs : Array α) (x d : α) {i : ℕ} (h : xs.size = i) :
    (xs.push x).getD i d = x := by
  subst h
  rw [array_getD_lt_wide (xs.push x) xs.size d (by rw [Array.size_push]; omega), Array.getElem_push_eq]

private lemma lagRecLoop256_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true) (a : ℕ) :
    let nBins := uArr.size - 1
    ∀ (rem n : ℕ) (jc bdym1 bdy0 : Array (Int × Int)) (acc : Array (Array (Int × Int))),
      acc.size = n + 1 →
      (∀ k ≤ n, ∀ i < nBins, memLag (dyadLagInt uArr a k i) ((acc.getD k #[]).getD i (0, 0))) →
      (∀ i < nBins, memLag (dyadLagInt uArr a n i) (jc.getD i (0, 0))) →
      (∀ i < uArr.size, memLag (if n = 0 then 0 else bdyVal a (n - 1) ((uArr.getD i 0 : ℝ) / 256))
        (bdym1.getD i (0, 0))) →
      (∀ i < uArr.size, memLag (bdyVal a n ((uArr.getD i 0 : ℝ) / 256)) (bdy0.getD i (0, 0))) →
      let out := lagRecLoop256 uArr a rem n jc bdym1 bdy0 acc
      out.size = n + 1 + rem ∧
        ∀ k ≤ n + rem, ∀ i < nBins, memLag (dyadLagInt uArr a k i) ((out.getD k #[]).getD i (0, 0))
  | 0, n, _, _, _, acc, hsize, hacc, _, _, _ => by
    simp only [lagRecLoop256, add_zero]; exact ⟨hsize, hacc⟩
  | rem + 1, n, jc, bdym1, bdy0, acc, hsize, hacc, hjc, hbm1, hb0 => by
    obtain ⟨hsz2, _, _, _⟩ := dyadEdges256_strictMono hu
    simp only [lagRecLoop256]
    set nBins := uArr.size - 1
    set jn : Array (Int × Int) := Array.ofFn fun (idx : Fin nBins) =>
      let i := idx.val
      let t1 := ivMulIntL (jc.getD i (0, 0)) (-(Int.ofNat (2 * n + a)))
      let t2 := ivMulIntL (ivSubL (bdy0.getD (i + 1) (0, 0)) (bdy0.getD i (0, 0))) (-2)
      ivDivPosL (ivAddL t1 t2) (Int.ofNat (2 * (n + 1)))
    set bdyNext : Array (Int × Int) := Array.ofFn fun (idx : Fin uArr.size) =>
      let i := idx.val
      let u := uArr.getD i 0
      if u == 0 then (0, 0)
      else
        let numS : Int := Int.ofNat (u * u) - Int.ofNat (65536 * (2 * n + 1 + a))
        let p1 := ivDivPosL (ivMulIntL (bdy0.getD i (0, 0)) numS) 65536
        let p2 := ivMulIntL (bdym1.getD i (0, 0)) (-(Int.ofNat (n + a)))
        ivDivPosL (ivAddL p1 p2) (Int.ofNat (n + 1))
    have hjn : ∀ i < nBins, memLag (dyadLagInt uArr a (n + 1) i) (jn.getD i (0, 0)) := by
      intro i hi
      rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
      have ht1 := ivMulIntL_sound (hjc i hi) (-(Int.ofNat (2 * n + a)))
      have ht2 := ivMulIntL_sound (ivSubL_sound (hb0 (i + 1) (by omega)) (hb0 i (by omega))) (-2)
      have hdiv := ivDivPosL_sound (ivAddL_sound ht1 ht2)
        (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (2 * (n + 1)))
      rw [dyadLagInt_succ]
      convert hdiv using 2 <;> (push_cast [Int.ofNat_eq_natCast]; ring)
    have hbNext : ∀ i < uArr.size, memLag (bdyVal a (n + 1) ((uArr.getD i 0 : ℝ) / 256))
        (bdyNext.getD i (0, 0)) := by
      intro i hi
      rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
      set u := uArr.getD i 0
      rw [bdyVal_succ_256 a n u]
      rcases Nat.eq_zero_or_pos u with hu0 | hu_pos
      · rw [hu0]; simp [memLag]
      · rw [ite_eq_right hu_pos.ne', show (u == 0) = false from beq_false_of_ne hu_pos.ne',
          ite_eq_right Bool.false_ne_true]
        set numS : ℤ := Int.ofNat (u * u) - Int.ofNat (65536 * (2 * n + 1 + a))
        have hp1 := ivDivPosL_sound (ivMulIntL_sound (hb0 i hi) numS) (by norm_num : (0 : ℤ) < 65536)
        have hp2 := ivMulIntL_sound (hbm1 i hi) (-(Int.ofNat (n + a)))
        have hdiv := ivDivPosL_sound (ivAddL_sound hp1 hp2)
          (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (n + 1))
        dsimp only [numS] at hdiv
        convert hdiv using 2 <;> (push_cast [Int.ofNat_eq_natCast]; ring)
    have hacc_push : ∀ k ≤ n + 1, ∀ i < nBins,
        memLag (dyadLagInt uArr a k i) (((acc.push jn).getD k #[]).getD i (0, 0)) := by
      intro k hk i hi
      rcases Nat.of_le_succ hk with hle | rfl
      · rw [array_push_getD_lt_wide acc jn #[] (by omega)]; exact hacc k hle i hi
      · rw [array_push_getD_eq_wide acc jn #[] hsize]; exact hjn i hi
    have ih := lagRecLoop256_sound hu a rem (n + 1) jn bdy0 bdyNext (acc.push jn)
      (by simp [hsize]) hacc_push hjn
      (fun i hi => by simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte,
        Nat.add_sub_cancel]; exact hb0 i hi)
      hbNext
    simpa [show n + 1 + rem = n + (rem + 1) by omega,
      show n + 1 + 1 + rem = n + 1 + (rem + 1) by omega] using ih

theorem lagTableDyad256_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {aMax a n i : ℕ} (ha : a ≤ aMax) (hn : n ≤ 250) (hi : i < uArr.size - 1) :
    memLag (dyadLagInt uArr a n i)
      ((((lagTableDyad256 uArr aMax).getD a #[]).getD n #[]).getD i (0, 0)) := by
  unfold lagTableDyad256
  rw [array_ofFn_getD _ a #[] (by omega)]; dsimp only
  set nPts := uArr.size
  set nBins := nPts - 1
  set fb := Array.ofFn fun (iIdx : Fin nPts) => f0AndBdy0_256 uArr (expNegArr256 uArr) a iIdx.val
  set j0 := Array.ofFn fun (iIdx : Fin nBins) =>
    ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
  set bdy0 := Array.ofFn fun (iIdx : Fin nPts) => (fb.getD iIdx.val ((0, 0), (0, 0))).2
  set bdym1 := Array.replicate nPts ((0 : ℤ), (0 : ℤ))
  have hfb : ∀ m < nPts,
      memLag (F0Val a ((uArr.getD m 0 : ℝ) / 256)) (fb.getD m ((0, 0), (0, 0))).1 ∧
        memLag (bdyVal a 0 ((uArr.getD m 0 : ℝ) / 256)) (fb.getD m ((0, 0), (0, 0))).2 := by
    intro m hm
    rw [array_ofFn_getD _ m ((0, 0), (0, 0)) hm]
    exact f0AndBdy0_256_sound hu a hm
  have hj0 : ∀ m < nBins, memLag (dyadLagInt uArr a 0 m) (j0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm, dyadLagInt_zero]
    exact ivSubL_sound (hfb (m + 1) (by omega)).1 (hfb m (by omega)).1
  have hb0 : ∀ m < nPts, memLag (bdyVal a 0 ((uArr.getD m 0 : ℝ) / 256)) (bdy0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm]
    exact (hfb m hm).2
  have hbm1 : ∀ m < nPts, memLag (0 : ℝ) (bdym1.getD m (0, 0)) := by
    intro m hm
    rw [array_getD_lt_wide bdym1 m (0, 0) (by simp [bdym1, hm])]
    simp [bdym1, memLag]
  have hacc0 : ∀ k ≤ 0, ∀ m < nBins, memLag (dyadLagInt uArr a k m) ((#[j0].getD k #[]).getD m (0, 0)) := by
    intro k hk m hm; obtain rfl := Nat.le_zero.1 hk; exact hj0 m hm
  have hout := lagRecLoop256_sound hu a 250 0 j0 bdym1 bdy0 #[j0] rfl hacc0 hj0
    (fun m hm => by simpa using hbm1 m hm) hb0
  exact hout.2 n (by omega) i hi

private lemma maxAbsInt_ge_wide (n : ℕ) (f : ℕ → ℤ) :
    ∀ k < n, |(f k : ℝ)| ≤ ((maxAbsInt n f : ℤ) : ℝ) := by
  induction n with
  | zero => intro _ hk; omega
  | succ n ih =>
    intro k hk
    simp only [maxAbsInt, Int.cast_max]
    rcases Nat.eq_or_lt_of_le (Nat.lt_succ_iff.1 hk) with rfl | hlt
    · refine le_trans ?_ (le_max_right _ _)
      rw [Int.ofNat_eq_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
    · exact (ih k hlt).trans (le_max_left _ _)

private lemma bilinear_midpoint_error_wide (n1B n2B : ℕ)
    (x y : ℕ → ℝ) (ma mb : ℕ → ℤ) (c : ℕ → ℤ)
    (hx : ∀ i < n1B, |x i - (ma i : ℝ)| ≤ 1)
    (hy : ∀ j < n2B, |y j - (mb j : ℝ)| ≤ 1) :
    |∑ i ∈ range n1B, ∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) * x i * y j -
      ((sumInt n2B fun j =>
        mulSkipZero (sumInt n1B fun i => mulSkipZero (c (n2B * i + j)) (ma i)) (mb j) : ℤ) : ℝ)| ≤
      (((maxAbsInt (n1B * n2B) c) *
        (Int.ofNat n2B * (sumInt n1B fun i => Int.ofNat (ma i).natAbs) +
         Int.ofNat n1B * (sumInt n2B fun j => Int.ofNat (mb j).natAbs)) +
        (sumInt (n1B * n2B) fun cell => Int.ofNat (c cell).natAbs) : ℤ) : ℝ) := by
  simp only [mulSkipZero_eq]
  have hmat : ((sumInt n2B fun j =>
      (sumInt n1B fun i => c (n2B * i + j) * ma i) * mb j : ℤ) : ℝ) =
      ∑ i ∈ range n1B, ∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) * (ma i : ℝ) * (mb j : ℝ) := by
    rw [sumInt_cast]
    simp_rw [Int.cast_mul, sumInt_cast, sum_mul]
    rw [sum_comm]
    refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
    push_cast; ring
  rw [hmat, ← sum_sub_distrib]
  have hrow_diff : ∀ i ∈ range n1B,
      (∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) * x i * y j -
       ∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) * (ma i : ℝ) * (mb j : ℝ)) =
      ∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) *
        ((ma i : ℝ) * (y j - (mb j : ℝ)) +
         (x i - (ma i : ℝ)) * (mb j : ℝ) +
         (x i - (ma i : ℝ)) * (y j - (mb j : ℝ))) := fun i _ => by
    rw [← sum_sub_distrib]
    exact sum_congr rfl fun j _ => by ring
  rw [sum_congr rfl hrow_diff]
  set M := ((maxAbsInt (n1B * n2B) c : ℤ) : ℝ)
  have hc_le : ∀ i < n1B, ∀ j < n2B, |(c (n2B * i + j) : ℝ)| ≤ M := fun i hi j hj =>
    maxAbsInt_ge_wide (n1B * n2B) c (n2B * i + j) (by nlinarith)
  have habs_int : ∀ z : ℤ, ((Int.ofNat z.natAbs : ℤ) : ℝ) = |(z : ℝ)| := fun z => by
    rw [Int.ofNat_eq_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
  calc |∑ i ∈ range n1B, ∑ j ∈ range n2B, (c (n2B * i + j) : ℝ) *
          ((ma i : ℝ) * (y j - (mb j : ℝ)) +
           (x i - (ma i : ℝ)) * (mb j : ℝ) +
           (x i - (ma i : ℝ)) * (y j - (mb j : ℝ)))|
      ≤ ∑ i ∈ range n1B, ∑ j ∈ range n2B,
          |(c (n2B * i + j) : ℝ)| * (|(ma i : ℝ)| + |(mb j : ℝ)| + 1) := by
        refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun i hi => ?_)
        refine (abs_sum_le_sum_abs _ _).trans (sum_le_sum fun j hj => ?_)
        rw [abs_mul]
        refine mul_le_mul_of_nonneg_left ?_ (abs_nonneg _)
        have h1 : |(ma i : ℝ) * (y j - (mb j : ℝ)) + (x i - (ma i : ℝ)) * (mb j : ℝ) +
            (x i - (ma i : ℝ)) * (y j - (mb j : ℝ))| ≤
            |(ma i : ℝ) * (y j - (mb j : ℝ))| + |(x i - (ma i : ℝ)) * (mb j : ℝ)| +
              |(x i - (ma i : ℝ)) * (y j - (mb j : ℝ))| :=
          (abs_add_le _ _).trans (add_le_add (abs_add_le _ _) le_rfl)
        rw [abs_mul, abs_mul, abs_mul] at h1
        have hyj := hy j (mem_range.1 hj)
        have hxi := hx i (mem_range.1 hi)
        have hxy : |x i - (ma i : ℝ)| * |y j - (mb j : ℝ)| ≤ 1 :=
          (mul_le_mul hxi hyj (abs_nonneg _) zero_le_one).trans_eq (one_mul 1)
        have hmy : |(ma i : ℝ)| * |y j - (mb j : ℝ)| ≤ |(ma i : ℝ)| :=
          mul_le_of_le_one_right (abs_nonneg _) hyj
        have hxm : |x i - (ma i : ℝ)| * |(mb j : ℝ)| ≤ |(mb j : ℝ)| :=
          mul_le_of_le_one_left (abs_nonneg _) hxi
        linarith
    _ = (∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)| * |(ma i : ℝ)|) +
        (∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)| * |(mb j : ℝ)|) +
        (∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)|) := by
        simp_rw [mul_add, mul_one, sum_add_distrib]
    _ ≤ M * ((n2B : ℝ) * ∑ i ∈ range n1B, |(ma i : ℝ)|) +
        M * ((n1B : ℝ) * ∑ j ∈ range n2B, |(mb j : ℝ)|) +
        ∑ cell ∈ range (n1B * n2B), |(c cell : ℝ)| := by
        have ht1 : ∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)| * |(ma i : ℝ)| ≤
            M * ((n2B : ℝ) * ∑ i ∈ range n1B, |(ma i : ℝ)|) := by
          calc _ ≤ ∑ i ∈ range n1B, ∑ _j ∈ range n2B, M * |(ma i : ℝ)| :=
                sum_le_sum fun i hi => sum_le_sum fun j hj =>
                  mul_le_mul_of_nonneg_right (hc_le i (mem_range.1 hi) j (mem_range.1 hj)) (abs_nonneg _)
            _ = _ := by simp [sum_const, nsmul_eq_mul, ← mul_sum]; ring
        have ht2 : ∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)| * |(mb j : ℝ)| ≤
            M * ((n1B : ℝ) * ∑ j ∈ range n2B, |(mb j : ℝ)|) := by
          calc _ ≤ ∑ i ∈ range n1B, ∑ j ∈ range n2B, M * |(mb j : ℝ)| :=
                sum_le_sum fun i hi => sum_le_sum fun j hj =>
                  mul_le_mul_of_nonneg_right (hc_le i (mem_range.1 hi) j (mem_range.1 hj)) (abs_nonneg _)
            _ = _ := by rw [sum_comm]; simp [sum_const, nsmul_eq_mul, ← mul_sum]; ring
        have ht3 : (∑ i ∈ range n1B, ∑ j ∈ range n2B, |(c (n2B * i + j) : ℝ)|) =
            ∑ cell ∈ range (n1B * n2B), |(c cell : ℝ)| := by
          rcases Nat.eq_zero_or_pos n2B with rfl | hn2_pos
          · simp
          · rw [← sum_product']
            refine sum_nbij' (fun p => n2B * p.1 + p.2) (fun cell => (cell / n2B, cell % n2B))
              (fun p hp => by simp only [mem_product, mem_range] at hp ⊢; nlinarith)
              (fun cell hc => by
                simp only [mem_product, mem_range] at hc ⊢
                exact ⟨Nat.div_lt_of_lt_mul (by linarith), Nat.mod_lt _ hn2_pos⟩)
              (fun p hp => by
                simp only [mem_product, mem_range] at hp
                ext <;> dsimp only
                · rw [Nat.mul_add_div hn2_pos, Nat.div_eq_of_lt hp.2, add_zero]
                · rw [Nat.mul_add_mod, Nat.mod_eq_of_lt hp.2])
              (fun cell _ => Nat.div_add_mod cell n2B)
              (fun _ _ => rfl)
        linarith
    _ = _ := by
        push_cast [Int.ofNat_eq_natCast]
        simp only [sumInt_cast, Int.cast_abs, M]
        ring

private theorem sumInt_congr_lt_wide {n : ℕ} {f g : ℕ → ℤ} (h : ∀ i < n, f i = g i) :
    sumInt n f = sumInt n g := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [sumInt, sumInt, ih (fun i hi => h i (by omega)), h n (by omega)]

section
attribute [local irreducible] Array.ofFn sumInt maxAbsInt

set_option maxHeartbeats 800000 in
theorem modeOverlapsWide_sound {u1 u2 : Array ℕ} {nModes mCenter aMax bLag : ℕ}
    (hbLag : bLag ≤ 1024)
    {shLag shDot : ℤ} (hshLag : shLag = (2 : ℤ) ^ (1024 - bLag)) (hshDot : 0 < shDot)
    {tbl1 tbl2 : Array (Array (Array (Int × Int)))}
    (htbl1 : ∀ a ≤ aMax, ∀ n ≤ 250, ∀ i < u1.size - 1,
      memLag (dyadLagInt u1 a n i) (((tbl1.getD a #[]).getD n #[]).getD i (0, 0)))
    (htbl2 : ∀ a ≤ aMax, ∀ n ≤ 250, ∀ j < u2.size - 1,
      memLag (dyadLagInt u2 a n j) (((tbl2.getD a #[]).getD n #[]).getD j (0, 0)))
    (creArr cimArr : Array Int)
    {ov : Array (Array (Array ((Int × Int) × (Int × Int))))}
    (hcomp : modeOverlapsWide nModes mCenter (u1.size - 1) (u2.size - 1) aMax shLag shDot
      creArr cimArr tbl1 tbl2 = (true, ov))
    {idxM : ℕ} (hM : idxM < nModes)
    (haMax : ((idxM : ℤ) - (mCenter : ℤ)).natAbs ≤ aMax ∧
      (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs ≤ aMax) :
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    k0 ≤ 250 →
    ∀ n1 ≤ 250 - k0, ∀ n2 ≤ 250 - k0 - n1,
      let p := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
      let scale : ℝ := (2 : ℝ) ^ (2 * bLag + 24) / (shDot : ℝ)
      (p.1.1 : ℝ) ≤ (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * scale ∧
        (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * scale ≤ (p.1.2 : ℝ) ∧
        (p.2.1 : ℝ) ≤ (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * scale ∧
        (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * scale ≤ (p.2.2 : ℝ) := by
  dsimp only
  set n1B := u1.size - 1
  set n2B := u2.size - 1
  set nCells := n1B * n2B
  have hok_both : (modeOverlapsWide nModes mCenter n1B n2B aMax shLag shDot creArr cimArr tbl1 tbl2).1 = true :=
    congrArg Prod.fst hcomp
  have hov : (modeOverlapsWide nModes mCenter n1B n2B aMax shLag shDot creArr cimArr tbl1 tbl2).2 = ov :=
    congrArg Prod.snd hcomp
  unfold modeOverlapsWide at hok_both hov
  dsimp only at hok_both hov
  simp only [Bool.and_eq_true] at hok_both
  obtain ⟨hok1, hok2⟩ := hok_both
  have hextract_sound : ∀ (nB : ℕ) (uA : Array ℕ) (tbl : Array (Array (Array (Int × Int))))
      (htbl : ∀ a ≤ aMax, ∀ n ≤ 250, ∀ i < nB,
        memLag (dyadLagInt uA a n i) (((tbl.getD a #[]).getD n #[]).getD i (0, 0)))
      (hok : (Grothe.Upper.Kernel.WideCell.extractMidTable nB aMax shLag tbl).1 = true),
      ∀ a ≤ aMax, ∀ n < 251,
        (∀ i < nB, |dyadLagInt uA a n i * (2 : ℝ) ^ bLag -
          ((((Grothe.Upper.Kernel.WideCell.extractMidTable nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).1.getD i 0 : ℝ)| ≤ 1) ∧
        (((Grothe.Upper.Kernel.WideCell.extractMidTable nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).2 =
          sumInt nB fun i => Int.ofNat
            ((((Grothe.Upper.Kernel.WideCell.extractMidTable nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).1.getD i 0).natAbs := by
    intro nB uA tbl htbl hok a ha n hn
    unfold Grothe.Upper.Kernel.WideCell.extractMidTable at hok ⊢
    dsimp only at hok ⊢
    simp only [List.all_eq_true, List.mem_range] at hok
    have hokRow := hok a (by omega) n hn
    rw [array_ofFn_getD _ a #[] (by omega), array_ofFn_getD _ n (false, #[], 0) hn] at hokRow
    rw [array_ofFn_getD _ a #[] (by omega), array_ofFn_getD _ n (#[], 0) hn]
    rw [array_ofFn_getD _ a #[] (by omega), array_ofFn_getD _ n (false, #[], 0) hn]
    dsimp only at hokRow ⊢
    refine ⟨fun i hi => ?_, rfl⟩
    have hi_ok := (List.all_eq_true.1 hokRow) i (List.mem_range.2 hi)
    rw [array_ofFn_getD _ i (false, 0) hi] at hi_ok
    rw [array_ofFn_getD _ i 0 hi, array_ofFn_getD _ i (false, 0) hi]
    exact toMid_sound_lag hbLag hshLag (htbl a ha n (by omega) i hi) hi_ok
  set mids1 := (Grothe.Upper.Kernel.WideCell.extractMidTable n1B aMax shLag tbl1).2
  set mids2 := (Grothe.Upper.Kernel.WideCell.extractMidTable n2B aMax shLag tbl2).2
  set mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  set a := mSigned.natAbs
  set b := (1 - mSigned).natAbs
  set k0 := (a + b - 1) / 2
  intro hk0_le n1 hn1 n2 hn2
  have hn1_251 : n1 < 251 := by omega
  have hn2_251 : n2 < 251 := by omega
  obtain ⟨hm1_err, hm1_s⟩ := hextract_sound n1B u1 tbl1 htbl1 hok1 a haMax.1 n1 hn1_251
  obtain ⟨hm2_err, hm2_s⟩ := hextract_sound n2B u2 tbl2 htbl2 hok2 b haMax.2 n2 hn2_251
  rw [← hov, array_ofFn_getD _ idxM #[] hM]
  dsimp only
  simp only [Int.ofNat_eq_natCast, show (idxM : ℤ) - (mCenter : ℤ) = mSigned from rfl,
    show mSigned.natAbs = a from rfl, show (1 - mSigned).natAbs = b from rfl]
  rw [ite_eq_right (show ¬250 < k0 by omega)]
  rw [array_ofFn_getD _ n1 #[] (show n1 < 250 - k0 + 1 by omega),
    array_ofFn_getD _ n2 ((0, 0), (0, 0)) (show n2 < 250 - k0 + 1 - n1 by omega)]
  dsimp only
  set ma := ((mids1.getD a #[]).getD n1 (#[], 0)).1
  set mb := ((mids2.getD b #[]).getD n2 (#[], 0)).1
  have hpre_eq : ∀ arr : Array Int,
      (sumInt n2B fun j =>
        mulSkipZero (((Array.ofFn fun (n1Idx : Fin (250 - k0 + 1)) =>
          let ma0 := ((mids1.getD a #[]).getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2B) =>
            sumInt n1B fun i =>
              mulSkipZero (getWideCoeff (n1B * n2B) arr idxM (n2B * i + jIdx.val)) (ma0.getD i 0)).getD n1 #[]).getD j 0)
          (mb.getD j 0)) =
      sumInt n2B fun j =>
        mulSkipZero (sumInt n1B fun i =>
          mulSkipZero (getWideCoeff (n1B * n2B) arr idxM (n2B * i + j)) (ma.getD i 0)) (mb.getD j 0) := by
    intro arr
    apply sumInt_congr_lt_wide
    intro j hj
    rw [array_ofFn_getD _ n1 #[] (show n1 < 250 - k0 + 1 by omega), array_ofFn_getD _ j 0 hj]
  erw [hpre_eq creArr, hpre_eq cimArr]
  have hover_re : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * (2 : ℝ) ^ (2 * bLag + 24) =
      ∑ i ∈ range n1B, ∑ j ∈ range n2B,
        (getWideCoeff (n1B * n2B) creArr idxM (n2B * i + j) : ℝ) *
          (dyadLagInt u1 a n1 i * (2 : ℝ) ^ bLag) * (dyadLagInt u2 b n2 j * (2 : ℝ) ^ bLag) := by
    unfold wideModeOverlap wideCoeffC
    dsimp only [mSigned, a, b, n1B, n2B]
    rw [Complex.re_sum, sum_mul]
    refine sum_congr rfl fun i _ => ?_
    rw [Complex.re_sum, sum_mul]
    refine sum_congr rfl fun j _ => ?_
    rw [Complex.re_mul_ofReal, Complex.div_ofReal_re, Complex.add_re,
      Complex.re_ofReal_mul, Complex.ofReal_re, Complex.I_re, mul_zero, add_zero]
    have hp : (2 : ℝ) ^ (2 * bLag + 24) = (2 : ℝ) ^ bLag * (2 : ℝ) ^ bLag * (2 : ℝ) ^ 24 := by
      rw [← pow_add, ← pow_add]; congr 1; omega
    rw [hp]; field_simp
  have hover_im : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * (2 : ℝ) ^ (2 * bLag + 24) =
      ∑ i ∈ range n1B, ∑ j ∈ range n2B,
        (getWideCoeff (n1B * n2B) cimArr idxM (n2B * i + j) : ℝ) *
          (dyadLagInt u1 a n1 i * (2 : ℝ) ^ bLag) * (dyadLagInt u2 b n2 j * (2 : ℝ) ^ bLag) := by
    unfold wideModeOverlap wideCoeffC
    dsimp only [mSigned, a, b, n1B, n2B]
    rw [Complex.im_sum, sum_mul]
    refine sum_congr rfl fun i _ => ?_
    rw [Complex.im_sum, sum_mul]
    refine sum_congr rfl fun j _ => ?_
    rw [Complex.im_mul_ofReal, Complex.div_ofReal_im, Complex.add_im,
      Complex.im_ofReal_mul, Complex.ofReal_im, Complex.I_im, mul_one, zero_add]
    have hp : (2 : ℝ) ^ (2 * bLag + 24) = (2 : ℝ) ^ bLag * (2 : ℝ) ^ bLag * (2 : ℝ) ^ 24 := by
      rw [← pow_add, ← pow_add]; congr 1; omega
    rw [hp]; field_simp
  have herr_re := bilinear_midpoint_error_wide n1B n2B
    (fun i => dyadLagInt u1 a n1 i * (2 : ℝ) ^ bLag)
    (fun j => dyadLagInt u2 b n2 j * (2 : ℝ) ^ bLag)
    (fun i => ma.getD i 0) (fun j => mb.getD j 0)
    (getWideCoeff (n1B * n2B) creArr idxM) hm1_err hm2_err
  have herr_im := bilinear_midpoint_error_wide n1B n2B
    (fun i => dyadLagInt u1 a n1 i * (2 : ℝ) ^ bLag)
    (fun j => dyadLagInt u2 b n2 j * (2 : ℝ) ^ bLag)
    (fun i => ma.getD i 0) (fun j => mb.getD j 0)
    (getWideCoeff (n1B * n2B) cimArr idxM) hm1_err hm2_err
  dsimp only [ma, mb] at herr_re herr_im
  rw [← hover_re, ← hm1_s, ← hm2_s, abs_le] at herr_re
  rw [← hover_im, ← hm1_s, ← hm2_s, abs_le] at herr_im
  have hshR : (shDot : ℝ) ≠ 0 := by exact_mod_cast hshDot.ne'
  have hsc_re : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re *
      ((2 : ℝ) ^ (2 * bLag + 24) / (shDot : ℝ)) * (shDot : ℝ) =
      (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * (2 : ℝ) ^ (2 * bLag + 24) := by field_simp
  have hsc_im : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im *
      ((2 : ℝ) ^ (2 * bLag + 24) / (shDot : ℝ)) * (shDot : ℝ) =
      (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * (2 : ℝ) ^ (2 * bLag + 24) := by field_simp
  have interval {x y : ℝ} {c r : ℤ} (hscale : y * (shDot : ℝ) = x)
      (h : -(r : ℝ) ≤ x - (c : ℝ) ∧ x - (c : ℝ) ≤ (r : ℝ)) :
      (((ivDivPosL (c - r, c + r) shDot).1 : ℤ) : ℝ) ≤ y ∧
        y ≤ (((ivDivPosL (c - r, c + r) shDot).2 : ℤ) : ℝ) := by
    exact ⟨ediv_le_of_mul hshDot (by rw [hscale, Int.cast_sub]; linarith only [h.1]),
      le_neg_ediv_neg_of_mul hshDot (by rw [hscale, Int.cast_add]; linarith only [h.2])⟩
  have hre := interval hsc_re herr_re
  have him := interval hsc_im herr_im
  exact ⟨hre.1, hre.2, him.1, him.2⟩

end

private lemma list_ofFn_getD_wide {α : Type*} {n : ℕ} (f : Fin n → α) (i : ℕ) (d : α) (h : i < n) :
    (List.ofFn f).getD i d = f ⟨i, h⟩ := by
  simp [List.getD, h, List.getElem_ofFn]

theorem mem_muTigWideOf {u1 u2 : Array ℕ} {nModes mCenter aMax : ℕ}
    {creArr cimArr : Array Int} {tigMuList : List Ival}
    (hcheck : tigMuWideCheck u1 u2 nModes mCenter aMax creArr cimArr tigMuList = true)
    {k : ℕ} (hk : k < 251) :
    mem (muTigWideOf u1 u2 nModes mCenter creArr cimArr k) (tigMuList.getD k zeroI) := by
  have hcomp := (tigMuWideCheck_iff u1 u2 nModes mCenter aMax creArr cimArr tigMuList).1 hcheck
  unfold computeTigMuWide at hcomp
  set tbl1 := lagTableDyad256 u1 aMax
  set tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 aMax
  cases hov_eq : modeOverlapsWide nModes mCenter (u1.size - 1) (u2.size - 1) aMax sh832 sh216
      creArr cimArr tbl1 tbl2 with
  | mk widthOK ov =>
    dsimp only at hcomp
    change (match modeOverlapsWide nModes mCenter (u1.size - 1) (u2.size - 1) aMax sh832 sh216
        creArr cimArr tbl1 tbl2 with | (widthOK, ov) => _) = (true, tigMuList) at hcomp
    rw [hov_eq] at hcomp
    simp only [Prod.mk.injEq, Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hcomp
    obtain ⟨⟨⟨⟨hu1, hu2⟩, haMax_all⟩, hw_ok⟩, hlist⟩ := hcomp
    subst hw_ok
    have htbl1_s : ∀ a ≤ aMax, ∀ n ≤ 250, ∀ i < u1.size - 1,
        memLag (dyadLagInt u1 a n i) (((tbl1.getD a #[]).getD n #[]).getD i (0, 0)) :=
      fun _ ha _ hn _ hi => lagTableDyad256_sound hu1 ha hn hi
    have htbl2_s : ∀ a ≤ aMax, ∀ n ≤ 250, ∀ j < u2.size - 1,
        memLag (dyadLagInt u2 a n j) (((tbl2.getD a #[]).getD n #[]).getD j (0, 0)) := by
      intro a ha n hn j hj
      dsimp only [tbl2]
      by_cases heq : (u1 == u2) = true
      · have hu_eq : u1 = u2 := beq_iff_eq.1 heq
        subst hu_eq
        simp only [beq_self_eq_true, ↓reduceIte]
        exact htbl1_s a ha n hn j hj
      · rw [ite_eq_right heq]
        exact lagTableDyad256_sound hu2 ha hn hj
    rw [← hlist, list_ofFn_getD_wide _ k zeroI hk]
    unfold muTigWideOf
    refine mem_sumIval nModes _ _ fun idxM hM => ?_
    dsimp only
    simp only [Int.ofNat_eq_natCast]
    set mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    set a := mSigned.natAbs
    set b := (1 - mSigned).natAbs
    set k0 := (a + b - 1) / 2
    by_cases hlt : k < k0
    · change k < (((idxM : ℤ) - (mCenter : ℤ)).natAbs +
        (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs - 1) / 2 at hlt
      simp only [ite_eq_left hlt]
      exact mem_zero
    · change ¬k < (((idxM : ℤ) - (mCenter : ℤ)).natAbs +
        (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs - 1) / 2 at hlt
      simp only [ite_eq_right hlt]
      have ha_ok := haMax_all idxM hM
      simp only [Int.ofNat_eq_natCast] at ha_ok
      refine mem_sumIval (k - k0 + 1) _ _ fun n1 hn1 => ?_
      set n2 := k - k0 - n1
      have hov_s := modeOverlapsWide_sound (bLag := 192) (by omega)
        (by unfold sh832; rfl) (by unfold sh216; positivity) htbl1_s htbl2_s creArr cimArr
        hov_eq hM ha_ok (by omega) n1 (by omega) n2 (by omega)
      dsimp only at hov_s
      have hsc192 : (2 : ℝ) ^ (2 * 192 + 24) / (sh216 : ℝ) = (2 : ℝ) ^ 192 := by
        unfold sh216; push_cast; ring
      rw [hsc192] at hov_s
      let pair := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
      let reIv := pair.1
      let imIv := pair.2
      have hsr := sqIntIval_sound hov_s.1 hov_s.2.1
      have hsi := sqIntIval_sound hov_s.2.2.1 hov_s.2.2.2
      have hnorm_sq : ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 384 =
          ((wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * (2 : ℝ) ^ 192) ^ 2 +
            ((wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * (2 : ℝ) ^ 192) ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      set na : ℤ := (risingFact n1 a : ℤ)
      set nb : ℤ := (risingFact n2 b : ℤ)
      have hden_pos : (0 : ℤ) < sh256 * na * nb := by
        unfold sh256; dsimp only [na, nb]
        have := risingFact_pos n1 a; have := risingFact_pos n2 b; positivity
      set sr := sqIntIval reIv.1 reIv.2
      set si := sqIntIval imIv.1 imIv.2
      set vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
      have hvIv : (vIv.1 : ℝ) ≤ (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ)) * (D : ℝ) ∧
          (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ)) * (D : ℝ) ≤ (vIv.2 : ℝ) := by
        have hsc : (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
              ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ)) * (D : ℝ) *
              ((sh256 * na * nb : ℤ) : ℝ) =
            ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 384 := by
          unfold D K sh256; dsimp only [na, nb]
          have hna : (risingFact n1 a : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n1 a).ne'
          have hnb : (risingFact n2 b : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n2 b).ne'
          push_cast; field_simp [hna, hnb]; ring
        exact ⟨ediv_le_of_mul hden_pos (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.1, hsi.1]),
          le_neg_ediv_neg_of_mul hden_pos (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.2, hsi.2])⟩
      change mem ((if mSigned % 2 = 0 then (1 : ℝ) else -1) *
          (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ)))
        (if decide ((mSigned % 2 == 0) = true) then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩)
      by_cases hev : mSigned % 2 = 0
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = true := by simp [hev]
        rw [ite_eq_left hev, hb_ev, ite_eq_left rfl, one_mul]; exact hvIv
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = false := by simp [hev]
        rw [ite_eq_right hev, hb_ev]
        simp only [Bool.false_eq_true, ↓reduceIte, neg_one_mul, mem, Int.cast_neg]
        exact ⟨by linarith [hvIv.2], by linarith [hvIv.1]⟩

end

end Grothe.Upper
