import Grothe.Upper.Kernel.CayleyCellKernel
import Grothe.Upper.Rounding.WideCell
import Grothe.Upper.Rounding.CellOverlap

set_option warningAsError true
set_option maxRecDepth 4096
set_option exponentiation.threshold 2048

/-!
# Soundness of Closed-Form Algebraic `cayleyCellFn` & 32-Bit `wideCellFn32`

Proves with zero `sorry`s and standard Lean axioms only:
1. 32-bit (`2³²`, `CAP = 2⁶⁴`) `WideTiger` soundness:
   `measurable_wideCellFn32`, `wideCellFn32_rot2`, `norm_wideCellFn32_le`, `memLp_wideCellFn32`,
   `tig_bivarKernel_eq_wide32`, and `mem_muTigWideOf32`;
2. Closed-form algebraic unit-disk `cayleyCellFn` soundness (zero `sosAllOK`, zero megabyte tables):
   * `norm_algK1_le_one : |θ| ≤ 1 → ‖((1 : ℂ) + I * θ)² * (1 - θ²)‖ ≤ 1` (`= 1 - θ⁴`);
   * `norm_cayleyCellFn_le` & `memLp_cayleyCellFn` from `harmBoundOK` alone;
   * `mem_bivarT_cayleySmoothed` enclosing all 251 smoothed-channel head coefficients via
     `cayleySmoothedRowsCheck`.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper

open MeasureTheory ProbabilityTheory Finset Polynomial Complex Real
open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Kernel.CayleyCell
open scoped ComplexConjugate InnerProductSpace

noncomputable section

private lemma array_getD_lt_cayley {α : Type*} (xs : Array α) (i : ℕ) (d : α) (h : i < xs.size) :
    xs.getD i d = xs[i] := by
  simp [Array.getD, h]

/-! ### 1. 32-bit (`2³²`, `CAP = 2⁶⁴`) `wideCellFn32` & `tigMuWideCheck32` -/

/-- 32-bit (`2³² = 256 · 2²⁴`) scaled dyadic cell rounding map. -/
def wideCellFn32 (u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) (u : ℂ × ℂ) : ℂ :=
  ((256 : ℝ) : ℂ)⁻¹ * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u

theorem measurable_wideCellFn32 (u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) :
    Measurable (wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr) :=
  measurable_const.mul (measurable_wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)

theorem wideCellFn32_rot2 (u1 u2 lut1 lut2 : Array ℕ) (nModes mCenter : ℕ)
    (creArr cimArr : Array Int) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr (rot2 c u) =
      c * wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr u := by
  simp only [wideCellFn32, wideCellFn_rot2 u1 u2 lut1 lut2 nModes mCenter creArr cimArr hc u]
  ring

theorem norm_wideCellFn32_le {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos_ok : sosAllOKWide32 nModes ((u1.size - 1) * (u2.size - 1))
      creArr cimArr qreArr qimArr = true)
    (u : ℂ × ℂ) :
    ‖wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr u‖ ≤ 1 := by
  unfold wideCellFn32 wideCellFn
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
    have hcell : cell < nCells := by dsimp only [cell, wideCellIdx, nCells]; nlinarith
    have hsos : sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap32 := by
      unfold sosAllOKWide32 at hsos_ok
      simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hsos_ok
      exact hsos_ok.2 cell hcell
    have hsosR : ((sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell : ℤ) : ℝ) ≤
        ((2 : ℝ) ^ 32) ^ 2 := by
      have h1 : ((sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell : ℤ) : ℝ) ≤
          (sosCap32 : ℝ) := by exact_mod_cast hsos
      exact h1.trans_eq (by norm_num [sosCap32])
    have hcoeff : ∀ k, ((256 : ℝ) : ℂ)⁻¹ * wideCoeffC nCells creArr cimArr k cell =
        cellIntC (fun k => getWideCoeff nCells creArr k cell)
          (fun k => getWideCoeff nCells cimArr k cell) k / (((2 : ℝ) ^ 32 : ℝ) : ℂ) := fun k => by
      unfold wideCoeffC cellIntC
      rw [div_eq_mul_inv, div_eq_mul_inv]
      norm_num
      ring
    have hscale : ((256 : ℝ) : ℂ)⁻¹ *
          (ph u.2 * conj w ^ mCenter *
            ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k) =
        ph u.2 * conj w ^ mCenter *
          ((∑ k ∈ range nModes, cellIntC (fun k => getWideCoeff nCells creArr k cell)
            (fun k => getWideCoeff nCells cimArr k cell) k * w ^ k) / (((2 : ℝ) ^ 32 : ℝ) : ℂ)) := by
      calc ((256 : ℝ) : ℂ)⁻¹ * (ph u.2 * conj w ^ mCenter *
              ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k)
          = ph u.2 * conj w ^ mCenter *
              ∑ k ∈ range nModes, (((256 : ℝ) : ℂ)⁻¹ * wideCoeffC nCells creArr cimArr k cell) * w ^ k := by
            rw [show ((256 : ℝ) : ℂ)⁻¹ * (ph u.2 * conj w ^ mCenter *
                ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k) =
              ph u.2 * conj w ^ mCenter * (((256 : ℝ) : ℂ)⁻¹ *
                ∑ k ∈ range nModes, wideCoeffC nCells creArr cimArr k cell * w ^ k) by ring,
              Finset.mul_sum]
            exact congrArg _ (sum_congr rfl fun k _ => by ring)
        _ = _ := by
            simp_rw [hcoeff, div_eq_mul_inv, Finset.sum_mul]
            exact congrArg _ (sum_congr rfl fun k _ => by ring)
    rw [hscale, norm_mul, norm_mul, norm_pow, Complex.norm_conj, hph2, hw, one_pow, mul_one,
      one_mul, norm_div, Complex.norm_of_nonneg (by positivity), div_le_one (by positivity)]
    have hsq := (norm_sq_poly_pair_le_sos_wide nModes
      (fun k => getWideCoeff nCells creArr k cell) (fun k => getWideCoeff nCells cimArr k cell)
      (fun k => getWideCoeff nCells qreArr k cell) (fun k => getWideCoeff nCells qimArr k cell)
      hw).trans hsosR
    exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) (by norm_num : 2 ≠ 0)).1 hsq

theorem memLp_wideCellFn32 {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos_ok : sosAllOKWide32 nModes ((u1.size - 1) * (u2.size - 1))
      creArr cimArr qreArr qimArr = true) :
    MemLp (wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2 :=
  MemLp.of_bound (measurable_wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr).aestronglyMeasurable
    1 (Filter.Eventually.of_forall (norm_wideCellFn32_le hu1 hu2 hlut1 hlut2 hsos_ok))

def muTigWideOf32 (u1 u2 : Array ℕ) (nModes mCenter : ℕ) (creArr cimArr : Array Int) (k : ℕ) : ℝ :=
  (65536 : ℝ)⁻¹ * muTigWideOf u1 u2 nModes mCenter creArr cimArr k

private lemma memLp_raw_of_sos32 {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos_ok : sosAllOKWide32 nModes ((u1.size - 1) * (u2.size - 1))
      creArr cimArr qreArr qimArr = true) :
    MemLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2 := by
  refine MemLp.of_bound
    (measurable_wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr).aestronglyMeasurable 256
    (Filter.Eventually.of_forall fun u => ?_)
  have h1 := norm_wideCellFn32_le (mCenter := mCenter) hu1 hu2 hlut1 hlut2 hsos_ok u
  have heq : wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u =
      ((256 : ℝ) : ℂ) * wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr u := by
    unfold wideCellFn32; rw [← mul_assoc]; norm_num
  rw [heq, norm_mul, Complex.norm_of_nonneg (by positivity)]
  linarith

theorem tig_bivarKernel_eq_wide32 {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr qreArr qimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide32 nModes ((u1.size - 1) * (u2.size - 1))
      creArr cimArr qreArr qimArr = true)
    (R : ℝ[X]) (j : ℕ) :
    bivarKernel (-R) R (energy ((memLp_wideCellFn32 hu1 hu2 hlut1 hlut2 hsos).toLp
      (wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr))) j =
      bivarKernel R 0 (onedTable (muTigWideOf32 u1 u2 nModes mCenter creArr cimArr)) j := by
  set hLP32 := memLp_wideCellFn32 (mCenter := mCenter) hu1 hu2 hlut1 hlut2 hsos
  set hLP24 := memLp_raw_of_sos32 (mCenter := mCenter) hu1 hu2 hlut1 hlut2 hsos
  set G32 := hLP32.toLp (wideCellFn32 u1 u2 lut1 lut2 nModes mCenter creArr cimArr)
  set G24 := hLP24.toLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)
  have hG_eq : G32 = (((256 : ℝ)⁻¹ : ℝ) : ℂ) • G24 := by
    rw [← sub_eq_zero, Lp.eq_zero_iff_ae_eq_zero]
    filter_upwards [Lp.coeFn_sub G32 ((((256 : ℝ)⁻¹ : ℝ) : ℂ) • G24),
      hLP32.coeFn_toLp, Lp.coeFn_smul (((256 : ℝ)⁻¹ : ℝ) : ℂ) G24,
      hLP24.coeFn_toLp] with u hsub hu32 hus hu24
    rw [Pi.zero_apply, hsub, Pi.sub_apply, hu32, hus, Pi.smul_apply, hu24, smul_eq_mul,
      Complex.ofReal_inv, Complex.ofReal_ofNat]
    exact sub_self _
  have hen : energy G32 = fun p => (65536 : ℝ)⁻¹ * energy G24 p := by
    funext p
    rw [energy_eq_sum_bidegFinset, energy_eq_sum_bidegFinset, Finset.mul_sum, hG_eq]
    refine sum_congr rfl fun i _ => ?_
    rw [inner_smul_right, norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    norm_num
  have hbk : bivarKernel (-R) R (energy G32) j =
      (65536 : ℝ)⁻¹ * bivarKernel (-R) R (energy G24) j := by
    rw [hen]
    unfold bivarKernel
    simp_rw [mul_assoc]
    exact tsum_mul_left
  rw [hbk, tig_bivarKernel_eq_wide_of_memLp hu1 hu2 hlut1 hlut2 hLP24 R j,
    bivarKernel_oned_eq_head R 0 _ (Nat.lt_succ_self j),
    bivarKernel_oned_eq_head R 0 _ (Nat.lt_succ_self j), Finset.mul_sum]
  refine sum_congr rfl fun k _ => ?_
  unfold muTigWideOf32; ring

theorem mem_muTigWideOf32 {u1 u2 : Array ℕ} {nModes mCenter aMax : ℕ}
    {creArr cimArr : Array Int} {tigMuList : List Ival}
    (hcheck : tigMuWideCheck32 u1 u2 nModes mCenter aMax creArr cimArr tigMuList = true)
    {k : ℕ} (hk : k < 251) :
    mem (muTigWideOf32 u1 u2 nModes mCenter creArr cimArr k) (tigMuList.getD k zeroI) := by
  have hcomp := (tigMuWideCheck32_iff u1 u2 nModes mCenter aMax creArr cimArr tigMuList).1 hcheck
  unfold computeTigMuWide32 at hcomp
  set tbl1 := lagTableDyad256 u1 aMax
  set tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 aMax
  cases hov_eq : modeOverlapsWide nModes mCenter (u1.size - 1) (u2.size - 1) aMax sh832 sh224
      creArr cimArr tbl1 tbl2 with
  | mk widthOK ov =>
    dsimp only at hcomp
    change (match modeOverlapsWide nModes mCenter (u1.size - 1) (u2.size - 1) aMax sh832 sh224
        creArr cimArr tbl1 tbl2 with | (widthOK, ov) => _) = (true, tigMuList) at hcomp
    rw [hov_eq] at hcomp
    simp only [Prod.mk.injEq, Bool.and_eq_true, List.all_eq_true, List.mem_range,
      decide_eq_true_eq] at hcomp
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
    unfold muTigWideOf32 muTigWideOf
    rw [Finset.mul_sum]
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
      simp only [ite_eq_left hlt, mul_zero]
      exact mem_zero
    · change ¬k < (((idxM : ℤ) - (mCenter : ℤ)).natAbs +
        (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs - 1) / 2 at hlt
      simp only [ite_eq_right hlt, Finset.mul_sum]
      have ha_ok := haMax_all idxM hM
      simp only [Int.ofNat_eq_natCast] at ha_ok
      refine mem_sumIval (k - k0 + 1) _ _ fun n1 hn1 => ?_
      set n2 := k - k0 - n1
      have hov_s := modeOverlapsWide_sound (bLag := 192) (by omega)
        (by unfold sh832; rfl) (by unfold sh224; positivity) htbl1_s htbl2_s creArr cimArr
        hov_eq hM ha_ok (by omega) n1 (by omega) n2 (by omega)
      dsimp only at hov_s
      have hsc184 : (2 : ℝ) ^ (2 * 192 + 24) / (sh224 : ℝ) = (2 : ℝ) ^ 184 := by
        unfold sh224; push_cast; ring
      rw [hsc184] at hov_s
      let pair := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
      let reIv := pair.1
      let imIv := pair.2
      have hsr := sqIntIval_sound hov_s.1 hov_s.2.1
      have hsi := sqIntIval_sound hov_s.2.2.1 hov_s.2.2.2
      have hnorm_sq : ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 368 =
          ((wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * (2 : ℝ) ^ 184) ^ 2 +
            ((wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * (2 : ℝ) ^ 184) ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      set na : ℤ := (risingFact n1 a : ℤ)
      set nb : ℤ := (risingFact n2 b : ℤ)
      have hden_pos : (0 : ℤ) < sh256 * na * nb := by
        unfold sh256; dsimp only [na, nb]
        have := risingFact_pos n1 a; have := risingFact_pos n2 b; positivity
      set sr := sqIntIval reIv.1 reIv.2
      set si := sqIntIval imIv.1 imIv.2
      set vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
      have hvIv : (vIv.1 : ℝ) ≤ ((65536 : ℝ)⁻¹ *
            (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
              ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) ∧
          ((65536 : ℝ)⁻¹ *
            (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
              ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) ≤ (vIv.2 : ℝ) := by
        have hsc : ((65536 : ℝ)⁻¹ *
              (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
                ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) *
              ((sh256 * na * nb : ℤ) : ℝ) =
            ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 368 := by
          unfold D K sh256; dsimp only [na, nb]
          have hna : (risingFact n1 a : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n1 a).ne'
          have hnb : (risingFact n2 b : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n2 b).ne'
          push_cast; field_simp [hna, hnb]; ring
        exact ⟨ediv_le_of_mul hden_pos (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.1, hsi.1]),
          le_neg_ediv_neg_of_mul hden_pos (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.2, hsi.2])⟩
      change mem ((65536 : ℝ)⁻¹ * ((if mSigned % 2 = 0 then (1 : ℝ) else -1) *
          (‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))))
        (if decide ((mSigned % 2 == 0) = true) then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩)
      by_cases hev : mSigned % 2 = 0
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = true := by simp [hev]
        rw [ite_eq_left hev, hb_ev, ite_eq_left rfl, one_mul]; exact hvIv
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = false := by simp [hev]
        rw [ite_eq_right hev, hb_ev]
        simp only [Bool.false_eq_true, ↓reduceIte, mem, Int.cast_neg]
        exact ⟨by linarith [hvIv.2], by linarith [hvIv.1]⟩

/-! ### 2. Closed-form algebraic unit-disk `cayleyCellFn` (`|F| = |1 - Θ⁴| ≤ 1`) -/

/-- Closed-form algebraic unit-disk rounding map (`2⁶⁴ = 2⁴⁰ · 2²⁴`). -/
def cayleyCellFn (uArr lut : Array ℕ) (harm16 : Array (Array Int)) (u : ℂ × ℂ) : ℂ :=
  let nBins := uArr.size - 1
  let pair := expandCayleyK1_64 (nBins * nBins) harm16
  (((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wideCellFn uArr uArr lut lut 36 17 pair.1 pair.2 u

theorem measurable_cayleyCellFn (uArr lut : Array ℕ) (harm16 : Array (Array Int)) :
    Measurable (cayleyCellFn uArr lut harm16) :=
  measurable_const.mul (measurable_wideCellFn _ _ _ _ _ _ _ _)

theorem cayleyCellFn_rot2 (uArr lut : Array ℕ) (harm16 : Array (Array Int))
    {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    cayleyCellFn uArr lut harm16 (rot2 c u) = c * cayleyCellFn uArr lut harm16 u := by
  simp only [cayleyCellFn, wideCellFn_rot2 _ _ _ _ _ _ _ _ hc u]
  ring

/-- Core algebraic unit-disk identity: for `θ ∈ [-1, 1]`, `‖(1 + i θ)² (1 - θ²)‖ = 1 - θ⁴ ≤ 1`. -/
theorem norm_algK1_le_one {θ : ℝ} (hθ : |θ| ≤ 1) :
    ‖((1 : ℂ) + Complex.I * (θ : ℂ)) ^ 2 * (1 - (θ : ℂ) ^ 2)‖ ≤ 1 := by
  have hsq : ‖((1 : ℂ) + Complex.I * (θ : ℂ)) ^ 2 * (1 - (θ : ℂ) ^ 2)‖ ^ 2 = (1 - θ ^ 4) ^ 2 := by
    rw [norm_mul, norm_pow, mul_pow, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
    have h1 : Complex.normSq ((1 : ℂ) + Complex.I * (θ : ℂ)) = 1 + θ ^ 2 := by
      rw [Complex.normSq_apply]; simp; ring
    have h2 : Complex.normSq (1 - (θ : ℂ) ^ 2) = (1 - θ ^ 2) ^ 2 := by
      have hc : (1 : ℂ) - (θ : ℂ) ^ 2 = ((1 - θ ^ 2 : ℝ) : ℂ) := by push_cast; rfl
      rw [hc, Complex.normSq_ofReal]; ring
    rw [h1, h2]; ring
  have hθ2 : θ ^ 2 ≤ 1 := by
    have := sq_le_sq.2 (by simpa using hθ : |θ| ≤ |1|)
    linarith
  have hθ4_0 : 0 ≤ θ ^ 4 := by positivity
  have hθ4_1 : θ ^ 4 ≤ 1 := by nlinarith [sq_nonneg θ]
  have hle : (1 - θ ^ 4) ^ 2 ≤ 1 ^ 2 := by nlinarith
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) (by norm_num : 2 ≠ 0)).1
    (hsq.trans_le hle)

private lemma conv7_sq_eq (pr pi : Array Int) (w : ℂ) :
    (∑ s ∈ range 7, (((pr.getD s 0 : ℝ) : ℂ) + ((pi.getD s 0 : ℝ) : ℂ) * Complex.I) * w ^ s) ^ 2 =
      ∑ u ∈ range 13,
        (let sLo := if u ≤ 6 then 0 else u - 6
         let sHi := min 6 u
         let cnt := sHi + 1 - sLo
         let qr := sumInt cnt fun off =>
           let s := sLo + off; let t := u - s
           pr.getD s 0 * pr.getD t 0 - pi.getD s 0 * pi.getD t 0
         let qi := sumInt cnt fun off =>
           let s := sLo + off; let t := u - s
           pr.getD s 0 * pi.getD t 0 + pi.getD s 0 * pr.getD t 0
         (((qr : ℤ) : ℝ) : ℂ) + (((qi : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ u := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, Nat.reduceLeDiff,
    ↓reduceIte, Nat.reduceAdd, Nat.reduceSub, Nat.min_def, sumInt]
  push_cast
  ring_nf
  simp only [Complex.I_sq]
  ring

set_option maxHeartbeats 800000 in
private lemma conv13_mul_eq (f12 : Array ((Int × Int) × (Int × Int))) (w : ℂ) :
    (∑ u ∈ range 13,
        ((((f12.getD u ((0, 0), (0, 0))).1.1 : ℝ) : ℂ) +
          (((f12.getD u ((0, 0), (0, 0))).1.2 : ℝ) : ℂ) * Complex.I) * w ^ u) *
      (∑ t ∈ range 13,
        ((((f12.getD t ((0, 0), (0, 0))).2.1 : ℝ) : ℂ) +
          (((f12.getD t ((0, 0), (0, 0))).2.2 : ℝ) : ℂ) * Complex.I) * w ^ t) =
      ∑ v ∈ range 25,
        (let uLo := if v ≤ 12 then 0 else v - 12
         let uHi := min 12 v
         let cnt := uHi + 1 - uLo
         let kr := sumInt cnt fun off =>
           let u := uLo + off; let t := v - u
           let p1 := (f12.getD u ((0, 0), (0, 0))).1
           let p2 := (f12.getD t ((0, 0), (0, 0))).2
           p1.1 * p2.1 - p1.2 * p2.2
         let ki := sumInt cnt fun off =>
           let u := uLo + off; let t := v - u
           let p1 := (f12.getD u ((0, 0), (0, 0))).1
           let p2 := (f12.getD t ((0, 0), (0, 0))).2
           p1.1 * p2.2 + p1.2 * p2.1
         (((kr : ℤ) : ℝ) : ℂ) + (((ki : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ v := by
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, Nat.reduceLeDiff,
    ↓reduceIte, Nat.reduceAdd, Nat.reduceSub, Nat.min_def, sumInt]
  push_cast
  ring_nf
  simp only [Complex.I_sq]
  ring

private lemma conj_pair_unit_pow {w : ℂ} (hwc : w * conj w = 1) (a b : ℝ) (k : ℕ) (hk : k ≤ 3) :
    (((a : ℂ) + (b : ℂ) * Complex.I) * w ^ (3 - k)) +
      (((a : ℂ) - (b : ℂ) * Complex.I) * w ^ (3 + k)) =
      w ^ 3 * ((2 * (a * (w ^ k).re + b * (w ^ k).im) : ℝ) : ℂ) := by
  have hw_pow : w ^ k * conj (w ^ k) = 1 := by rw [map_pow, ← mul_pow, hwc, one_pow]
  have h1 : w ^ (3 - k) = w ^ 3 * conj (w ^ k) := by
    have hsplit : w ^ 3 = w ^ (3 - k) * w ^ k := by rw [← pow_add]; congr 1; omega
    calc w ^ (3 - k) = w ^ (3 - k) * (w ^ k * conj (w ^ k)) := by rw [hw_pow, mul_one]
      _ = (w ^ (3 - k) * w ^ k) * conj (w ^ k) := by ring
      _ = w ^ 3 * conj (w ^ k) := by rw [← hsplit]
  have h2 : w ^ (3 + k) = w ^ 3 * w ^ k := pow_add w 3 k
  rw [h1, h2]
  have hz : ∀ z : ℂ, ((a : ℂ) + (b : ℂ) * Complex.I) * conj z +
      ((a : ℂ) - (b : ℂ) * Complex.I) * z = ((2 * (a * z.re + b * z.im) : ℝ) : ℂ) := fun z => by
    apply Complex.ext <;> simp <;> ring
  linear_combination w ^ 3 * hz (w ^ k)

set_option maxHeartbeats 800000 in
private lemma expandCellK1_25_eval_eq (d0 a1 b1 a2 b2 a3 b3 : Int) {w : ℂ} (hw : ‖w‖ = 1) :
    let taps := expandCellK1_25 d0 a1 b1 a2 b2 a3 b3
    let thInt : ℝ := (d0 : ℝ) +
      2 * ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im +
        (a3 : ℝ) * (w ^ 3).re + (b3 : ℝ) * (w ^ 3).im)
    ∑ v ∈ range 25,
        ((((taps.getD v (0, 0)).1 : ℝ) : ℂ) + (((taps.getD v (0, 0)).2 : ℝ) : ℂ) * Complex.I) * w ^ v =
      w ^ 12 * (((65536 : ℂ) + Complex.I * (thInt : ℂ)) ^ 2 *
        ((65536 : ℂ) ^ 2 - (thInt : ℂ) ^ 2)) := by
  have hwc : w * conj w = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
  dsimp only [expandCellK1_25]
  set pr : Array Int := #[a3, a2, a1, d0, a1, a2, a3]
  set pi : Array Int := #[b3, b2, b1, 0, -b1, -b2, -b3]
  set f12 : Array ((Int × Int) × (Int × Int)) := Array.ofFn fun (uIdx : Fin 13) =>
    let u := uIdx.val
    let sLo := if u ≤ 6 then 0 else u - 6
    let sHi := min 6 u
    let cnt := sHi + 1 - sLo
    let qr := sumInt cnt fun off =>
      let s := sLo + off; let t := u - s
      pr.getD s 0 * pr.getD t 0 - pi.getD s 0 * pi.getD t 0
    let qi := sumInt cnt fun off =>
      let s := sLo + off; let t := u - s
      pr.getD s 0 * pi.getD t 0 + pi.getD s 0 * pr.getD t 0
    let f2r := (if u == 6 then sh32 else 0) - qr
    let f2i := -qi
    let f1r := f2r + (if decide (3 ≤ u ∧ u ≤ 9) then -2 * sh16 * pi.getD (u - 3) 0 else 0)
    let f1i := f2i + (if decide (3 ≤ u ∧ u ≤ 9) then 2 * sh16 * pr.getD (u - 3) 0 else 0)
    ((f1r, f1i), (f2r, f2i))
  have htap_sum : ∑ v ∈ range 25,
      (((((Array.ofFn fun (vIdx : Fin 25) =>
          let v := vIdx.val
          let uLo := if v ≤ 12 then 0 else v - 12
          let uHi := min 12 v
          let cnt := uHi + 1 - uLo
          let kr := sumInt cnt fun off =>
            let u := uLo + off; let t := v - u
            let p1 := (f12.getD u ((0, 0), (0, 0))).1
            let p2 := (f12.getD t ((0, 0), (0, 0))).2
            p1.1 * p2.1 - p1.2 * p2.2
          let ki := sumInt cnt fun off =>
            let u := uLo + off; let t := v - u
            let p1 := (f12.getD u ((0, 0), (0, 0))).1
            let p2 := (f12.getD t ((0, 0), (0, 0))).2
            p1.1 * p2.2 + p1.2 * p2.1
          (kr, ki)).getD v (0, 0)).1 : ℝ) : ℂ) +
        ((((Array.ofFn fun (vIdx : Fin 25) =>
          let v := vIdx.val
          let uLo := if v ≤ 12 then 0 else v - 12
          let uHi := min 12 v
          let cnt := uHi + 1 - uLo
          let kr := sumInt cnt fun off =>
            let u := uLo + off; let t := v - u
            let p1 := (f12.getD u ((0, 0), (0, 0))).1
            let p2 := (f12.getD t ((0, 0), (0, 0))).2
            p1.1 * p2.1 - p1.2 * p2.2
          let ki := sumInt cnt fun off =>
            let u := uLo + off; let t := v - u
            let p1 := (f12.getD u ((0, 0), (0, 0))).1
            let p2 := (f12.getD t ((0, 0), (0, 0))).2
            p1.1 * p2.2 + p1.2 * p2.1
          (kr, ki)).getD v (0, 0)).2 : ℝ) : ℂ) * Complex.I) * w ^ v =
      (∑ u ∈ range 13,
        ((((f12.getD u ((0, 0), (0, 0))).1.1 : ℝ) : ℂ) +
          (((f12.getD u ((0, 0), (0, 0))).1.2 : ℝ) : ℂ) * Complex.I) * w ^ u) *
      (∑ t ∈ range 13,
        ((((f12.getD t ((0, 0), (0, 0))).2.1 : ℝ) : ℂ) +
          (((f12.getD t ((0, 0), (0, 0))).2.2 : ℝ) : ℂ) * Complex.I) * w ^ t) := by
    rw [conv13_mul_eq f12 w]
    refine sum_congr rfl fun v hv => ?_
    rw [array_ofFn_getD _ v (0, 0) (mem_range.1 hv)]
  rw [htap_sum]
  set P7 : ℂ := ∑ s ∈ range 7, (((pr.getD s 0 : ℝ) : ℂ) + ((pi.getD s 0 : ℝ) : ℂ) * Complex.I) * w ^ s
  set thInt : ℝ := (d0 : ℝ) +
    2 * ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
      (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im +
      (a3 : ℝ) * (w ^ 3).re + (b3 : ℝ) * (w ^ 3).im)
  have hP7_eq : P7 = w ^ 3 * (thInt : ℂ) := by
    have hc1 := conj_pair_unit_pow hwc (a1 : ℝ) (b1 : ℝ) 1 (by omega)
    have hc2 := conj_pair_unit_pow hwc (a2 : ℝ) (b2 : ℝ) 2 (by omega)
    have hc3 := conj_pair_unit_pow hwc (a3 : ℝ) (b3 : ℝ) 3 (by omega)
    simp only [pow_one] at hc1
    have hp0 : pr.getD 0 0 = a3 := rfl
    have hp1 : pr.getD 1 0 = a2 := rfl
    have hp2 : pr.getD 2 0 = a1 := rfl
    have hp3 : pr.getD 3 0 = d0 := rfl
    have hp4 : pr.getD 4 0 = a1 := rfl
    have hp5 : pr.getD 5 0 = a2 := rfl
    have hp6 : pr.getD 6 0 = a3 := rfl
    have hq0 : pi.getD 0 0 = b3 := rfl
    have hq1 : pi.getD 1 0 = b2 := rfl
    have hq2 : pi.getD 2 0 = b1 := rfl
    have hq3 : pi.getD 3 0 = 0 := rfl
    have hq4 : pi.getD 4 0 = -b1 := rfl
    have hq5 : pi.getD 5 0 = -b2 := rfl
    have hq6 : pi.getD 6 0 = -b3 := rfl
    dsimp only [P7, thInt]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      hp0, hp1, hp2, hp3, hp4, hp5, hp6, hq0, hq1, hq2, hq3, hq4, hq5, hq6]
    push_cast at hc1 hc2 hc3 ⊢
    linear_combination hc1 + hc2 + hc3
  have hf2_eq : ∑ t ∈ range 13,
      ((((f12.getD t ((0, 0), (0, 0))).2.1 : ℝ) : ℂ) +
        (((f12.getD t ((0, 0), (0, 0))).2.2 : ℝ) : ℂ) * Complex.I) * w ^ t =
      (65536 : ℂ) ^ 2 * w ^ 6 - P7 ^ 2 := by
    have hsq := conv7_sq_eq pr pi w
    change _ = (65536 : ℂ) ^ 2 * w ^ 6 - _
    rw [hsq]
    dsimp only [f12, sh32]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, array_ofFn_getD,
      Nat.reduceLT, Nat.reduceBEq, ↓reduceIte, Bool.false_eq_true]
    push_cast; norm_num; ring
  have hf1_eq : ∑ u ∈ range 13,
      ((((f12.getD u ((0, 0), (0, 0))).1.1 : ℝ) : ℂ) +
        (((f12.getD u ((0, 0), (0, 0))).1.2 : ℝ) : ℂ) * Complex.I) * w ^ u =
      ((65536 : ℂ) ^ 2 * w ^ 6 - P7 ^ 2) + 2 * (65536 : ℂ) * Complex.I * w ^ 3 * P7 := by
    have hsplit_u : ∀ u ∈ range 13,
        ((((f12.getD u ((0, 0), (0, 0))).1.1 : ℝ) : ℂ) +
          (((f12.getD u ((0, 0), (0, 0))).1.2 : ℝ) : ℂ) * Complex.I) * w ^ u =
        ((((f12.getD u ((0, 0), (0, 0))).2.1 : ℝ) : ℂ) +
          (((f12.getD u ((0, 0), (0, 0))).2.2 : ℝ) : ℂ) * Complex.I) * w ^ u +
        (((((if decide (3 ≤ u ∧ u ≤ 9) then -2 * sh16 * pi.getD (u - 3) 0 else 0 : ℤ) : ℝ) : ℂ) +
          (((if decide (3 ≤ u ∧ u ≤ 9) then 2 * sh16 * pr.getD (u - 3) 0 else 0 : ℤ) : ℝ) : ℂ) *
            Complex.I) * w ^ u) := fun u hu => by
      have hu_lt : u < 13 := mem_range.1 hu
      have h12 : (f12.getD u ((0, 0), (0, 0))).1 =
          ((f12.getD u ((0, 0), (0, 0))).2.1 +
            (if decide (3 ≤ u ∧ u ≤ 9) then -2 * sh16 * pi.getD (u - 3) 0 else 0),
           (f12.getD u ((0, 0), (0, 0))).2.2 +
            (if decide (3 ≤ u ∧ u ≤ 9) then 2 * sh16 * pr.getD (u - 3) 0 else 0)) := by
        dsimp only [f12]
        rw [array_ofFn_getD _ u ((0, 0), (0, 0)) hu_lt]
      rw [congrArg Prod.fst h12, congrArg Prod.snd h12]
      push_cast; ring
    rw [sum_congr rfl hsplit_u, sum_add_distrib, hf2_eq]
    refine congrArg (((65536 : ℂ) ^ 2 * w ^ 6 - P7 ^ 2) + ·) ?_
    have hterm_s : ∀ s : ℕ,
        ((((-2 * sh16 * pi.getD s 0 : ℤ) : ℝ) : ℂ) +
          (((2 * sh16 * pr.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ (s + 3) =
        2 * (65536 : ℂ) * Complex.I * w ^ 3 *
          ((((pr.getD s 0 : ℝ) : ℂ) + ((pi.getD s 0 : ℝ) : ℂ) * Complex.I) * w ^ s) := fun s => by
      rw [pow_add w s 3]
      have h1 : ((((-2 * sh16 * pi.getD s 0 : ℤ) : ℝ) : ℂ) +
          (((2 * sh16 * pr.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I) =
          2 * (65536 : ℂ) * Complex.I *
            (((pr.getD s 0 : ℝ) : ℂ) + ((pi.getD s 0 : ℝ) : ℂ) * Complex.I) := by
        unfold sh16; push_cast
        linear_combination (2 * 65536 * ((pi.getD s 0 : ℝ) : ℂ)) * (-Complex.I_sq)
      rw [h1]; ring
    dsimp only [P7]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      Nat.reduceLeDiff, Nat.reduceSub, false_and, and_false, and_self,
      decide_false, decide_true, Bool.false_eq_true, ↓reduceIte,
      Int.cast_zero, Complex.ofReal_zero, zero_mul, add_zero]
    rw [show w ^ 3 = w ^ (0 + 3) from rfl, hterm_s 0,
      show w ^ 4 = w ^ (1 + 3) from rfl, hterm_s 1,
      show w ^ 5 = w ^ (2 + 3) from rfl, hterm_s 2,
      show w ^ 6 = w ^ (3 + 3) from rfl, hterm_s 3,
      show w ^ 7 = w ^ (4 + 3) from rfl, hterm_s 4,
      show w ^ 8 = w ^ (5 + 3) from rfl, hterm_s 5,
      show w ^ 9 = w ^ (6 + 3) from rfl, hterm_s 6]
    ring
  rw [hf1_eq, hf2_eq, hP7_eq]
  have hI2 : Complex.I ^ 2 = -1 := Complex.I_sq
  linear_combination (w ^ 12 * (thInt : ℂ) ^ 2 * ((65536 : ℂ) ^ 2 - (thInt : ℂ) ^ 2)) * (-hI2)

theorem norm_cayleyCellFn_le {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    (u : ℂ × ℂ) :
    ‖cayleyCellFn uArr lut harm16 u‖ ≤ 1 := by
  unfold cayleyCellFn wideCellFn
  dsimp only
  split_ifs with h
  · simp
  · push Not at h
    obtain ⟨hz1, hz2, hr1, hr2⟩ := h
    have hph1 : ‖ph u.1‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz1)]
    have hph2 : ‖ph u.2‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz2)]
    set w := ph u.1 * conj (ph u.2)
    have hw : ‖w‖ = 1 := by rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
    have hb1 := (dyadBin256_spec hu hlut hr1).1
    have hb2 := (dyadBin256_spec hu hlut hr2).1
    set nBins := uArr.size - 1
    set nCells := nBins * nBins
    set cell := wideCellIdx nBins lut lut u.1 u.2
    have hcell : cell < nCells := by dsimp only [cell, wideCellIdx, nCells]; nlinarith
    have hnCells_pos : 0 < nCells := by omega
    set d0 := (harm16.getD 0 #[]).getD cell 0
    set a1 := (harm16.getD 1 #[]).getD cell 0
    set b1 := (harm16.getD 2 #[]).getD cell 0
    set a2 := (harm16.getD 3 #[]).getD cell 0
    set b2 := (harm16.getD 4 #[]).getD cell 0
    set a3 := (harm16.getD 5 #[]).getD cell 0
    set b3 := (harm16.getD 6 #[]).getD cell 0
    have hl1_le : d0.natAbs +
        2 * (a1.natAbs + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs) ≤ 65536 := by
      unfold harmBoundOK at hharm
      simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hharm
      exact hharm.2 cell hcell
    set taps := expandCellK1_25 d0 a1 b1 a2 b2 a3 b3
    have hsum36 : ∑ k ∈ range 36,
        wideCoeffC nCells (expandCayleyK1_64 nCells harm16).1
          (expandCayleyK1_64 nCells harm16).2 k cell * w ^ k =
        (w ^ 6 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
          ∑ v ∈ range 25,
            ((((taps.getD v (0, 0)).1 : ℝ) : ℂ) +
              (((taps.getD v (0, 0)).2 : ℝ) : ℂ) * Complex.I) * w ^ v := by
      have hget : ∀ k < 36,
          getWideCoeff nCells (expandCayleyK1_64 nCells harm16).1 k cell =
            (if decide (6 ≤ k ∧ k ≤ 30) then (taps.getD (k - 6) (0, 0)).1 else 0) ∧
          getWideCoeff nCells (expandCayleyK1_64 nCells harm16).2 k cell =
            (if decide (6 ≤ k ∧ k ≤ 30) then (taps.getD (k - 6) (0, 0)).2 else 0) := fun k hk => by
        have hidx : k * nCells + cell < 36 * nCells := by nlinarith
        have hdiv : (k * nCells + cell) / nCells = k := by
          rw [mul_comm k nCells, Nat.mul_add_div hnCells_pos, Nat.div_eq_of_lt hcell, add_zero]
        have hmod : (k * nCells + cell) % nCells = cell := by
          rw [mul_comm k nCells, Nat.mul_add_mod, Nat.mod_eq_of_lt hcell]
        unfold getWideCoeff expandCayleyK1_64
        dsimp only
        rw [array_ofFn_getD _ (k * nCells + cell) 0 hidx,
          array_ofFn_getD _ (k * nCells + cell) 0 hidx, hdiv, hmod]
        by_cases hk6 : 6 ≤ k ∧ k ≤ 30
        · simp only [decide_eq_true hk6, ↓reduceIte, array_ofFn_getD _ cell #[] hcell]
          exact ⟨rfl, rfl⟩
        · simp [decide_eq_false hk6]
      have hterm : ∀ k ∈ range 36,
          wideCoeffC nCells (expandCayleyK1_64 nCells harm16).1
            (expandCayleyK1_64 nCells harm16).2 k cell * w ^ k =
          if 6 ≤ k ∧ k ≤ 30 then
            (w ^ 6 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
              (((((taps.getD (k - 6) (0, 0)).1 : ℝ) : ℂ) +
                (((taps.getD (k - 6) (0, 0)).2 : ℝ) : ℂ) * Complex.I) * w ^ (k - 6))
          else 0 := fun k hk => by
        obtain ⟨hr, hi⟩ := hget k (mem_range.1 hk)
        unfold wideCoeffC
        rw [hr, hi]
        by_cases hk6 : 6 ≤ k ∧ k ≤ 30
        · rw [ite_eq_left hk6, decide_eq_true hk6]
          simp only [↓reduceIte]
          have hpow : w ^ k = w ^ 6 * w ^ (k - 6) := by rw [← pow_add]; congr 1; omega
          rw [hpow]; ring
        · rw [ite_eq_right hk6, decide_eq_false hk6]; simp
      rw [sum_congr rfl hterm, Finset.mul_sum]
      simp only [Finset.sum_range_succ, Finset.sum_range_zero]
      norm_num
    set thInt : ℝ := (d0 : ℝ) +
      2 * ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im +
        (a3 : ℝ) * (w ^ 3).re + (b3 : ℝ) * (w ^ 3).im)
    set θ : ℝ := thInt / 65536
    have hθ_abs : |θ| ≤ 1 := by
      dsimp only [θ]
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < 65536), div_le_one (by positivity)]
      have hre_le : ∀ m : ℕ, |(w ^ m).re| ≤ 1 ∧ |(w ^ m).im| ≤ 1 := fun m => by
        have hm : ‖w ^ m‖ = 1 := by rw [norm_pow, hw, one_pow]
        exact ⟨(Complex.abs_re_le_norm _).trans_eq hm, (Complex.abs_im_le_norm _).trans_eq hm⟩
      have b_term : ∀ (c : ℤ) (x : ℝ), |x| ≤ 1 → |(c : ℝ) * x| ≤ (c.natAbs : ℝ) := fun c x hx => by
        have hc : |(c : ℝ)| = (c.natAbs : ℝ) := by
          rw [← Int.cast_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
        calc |(c : ℝ) * x| = |(c : ℝ)| * |x| := abs_mul _ _
          _ = (c.natAbs : ℝ) * |x| := by rw [hc]
          _ ≤ (c.natAbs : ℝ) * 1 := mul_le_mul_of_nonneg_left hx (Nat.cast_nonneg _)
          _ = (c.natAbs : ℝ) := mul_one _
      have hd0 : |(d0 : ℝ)| ≤ (d0.natAbs : ℝ) := by
        rw [← Int.cast_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
      have ha1 := b_term a1 w.re (by simpa using (hre_le 1).1)
      have hb1' := b_term b1 w.im (by simpa using (hre_le 1).2)
      have ha2 := b_term a2 (w ^ 2).re (hre_le 2).1
      have hb2' := b_term b2 (w ^ 2).im (hre_le 2).2
      have ha3 := b_term a3 (w ^ 3).re (hre_le 3).1
      have hb3' := b_term b3 (w ^ 3).im (hre_le 3).2
      have hsum_nat : (d0.natAbs : ℝ) +
          2 * ((a1.natAbs : ℝ) + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs) ≤
          65536 := by exact_mod_cast hl1_le
      dsimp only [thInt]
      have htri : |(d0 : ℝ) + 2 * ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
          (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im +
          (a3 : ℝ) * (w ^ 3).re + (b3 : ℝ) * (w ^ 3).im)| ≤
          |(d0 : ℝ)| + 2 * (|(a1 : ℝ) * w.re| + |(b1 : ℝ) * w.im| +
            |(a2 : ℝ) * (w ^ 2).re| + |(b2 : ℝ) * (w ^ 2).im| +
            |(a3 : ℝ) * (w ^ 3).re| + |(b3 : ℝ) * (w ^ 3).im|) := by
        have t1 := abs_add_le (d0 : ℝ) (2 * ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
          (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im +
          (a3 : ℝ) * (w ^ 3).re + (b3 : ℝ) * (w ^ 3).im))
        rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 2)] at t1
        have t2 := abs_add_le ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
          (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im + (a3 : ℝ) * (w ^ 3).re)
          ((b3 : ℝ) * (w ^ 3).im)
        have t3 := abs_add_le ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im +
          (a2 : ℝ) * (w ^ 2).re + (b2 : ℝ) * (w ^ 2).im) ((a3 : ℝ) * (w ^ 3).re)
        have t4 := abs_add_le ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im + (a2 : ℝ) * (w ^ 2).re)
          ((b2 : ℝ) * (w ^ 2).im)
        have t5 := abs_add_le ((a1 : ℝ) * w.re + (b1 : ℝ) * w.im) ((a2 : ℝ) * (w ^ 2).re)
        have t6 := abs_add_le ((a1 : ℝ) * w.re) ((b1 : ℝ) * w.im)
        linarith
      linarith
    rw [hsum36, expandCellK1_25_eval_eq d0 a1 b1 a2 b2 a3 b3 hw]
    have hth_eq : (thInt : ℂ) = (65536 : ℂ) * (θ : ℂ) := by
      dsimp only [θ]; push_cast; ring
    have hw_cancel : conj w ^ 17 * w ^ 6 * w ^ 12 = w := by
      calc conj w ^ 17 * w ^ 6 * w ^ 12
          = conj w ^ 17 * w ^ 18 := by ring
        _ = (w * conj w) ^ 17 * w := by ring
        _ = w := by rw [hwc, one_pow, one_mul]
    have hmain_eq : (((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ *
        (ph u.2 * conj w ^ 17 * ((w ^ 6 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
          (w ^ 12 * (((65536 : ℂ) + Complex.I * (thInt : ℂ)) ^ 2 *
            ((65536 : ℂ) ^ 2 - (thInt : ℂ) ^ 2))))) =
        ph u.2 * w * (((1 : ℂ) + Complex.I * (θ : ℂ)) ^ 2 * (1 - (θ : ℂ) ^ 2)) := by
      rw [hth_eq]
      calc (((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ *
            (ph u.2 * conj w ^ 17 * ((w ^ 6 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
              (w ^ 12 * (((65536 : ℂ) + Complex.I * ((65536 : ℂ) * (θ : ℂ))) ^ 2 *
                ((65536 : ℂ) ^ 2 - ((65536 : ℂ) * (θ : ℂ)) ^ 2)))))
          = (ph u.2 * (conj w ^ 17 * w ^ 6 * w ^ 12)) *
              ((((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * (((2 : ℝ) ^ 24 : ℝ) : ℂ)⁻¹ * (65536 : ℂ) ^ 4 *
                (((1 : ℂ) + Complex.I * (θ : ℂ)) ^ 2 * (1 - (θ : ℂ) ^ 2))) := by
            rw [div_eq_mul_inv]; ring
        _ = ph u.2 * w * (((1 : ℂ) + Complex.I * (θ : ℂ)) ^ 2 * (1 - (θ : ℂ) ^ 2)) := by
            rw [hw_cancel]; norm_num
    rw [hmain_eq, norm_mul, norm_mul, hph2, hw, one_mul, one_mul]
    exact norm_algK1_le_one hθ_abs

theorem memLp_cayleyCellFn {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true) :
    MemLp (cayleyCellFn uArr lut harm16) 2 mu2 :=
  MemLp.of_bound (measurable_cayleyCellFn uArr lut harm16).aestronglyMeasurable 1
    (Filter.Eventually.of_forall (norm_cayleyCellFn_le hu hlut hharm))

/-! ### 3. Soundness of `cayleySmoothedRowsCheck` & `mem_bivarT_cayleySmoothed` -/

def gScaledCayley (uArr : Array ℕ) (harm16 : Array (Array Int)) (k j1 j2 : ℕ) : ℂ :=
  let mSigned : ℤ := (j1 : ℤ) - j2
  if -17 ≤ mSigned ∧ mSigned ≤ 18 then
    let idxM := (mSigned + 17).toNat
    let n1 := min j1 j2
    let n2 := min (k + 1 - j1) (k - j2)
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    let nBins := uArr.size - 1
    let pair := expandCayleyK1_64 (nBins * nBins) harm16
    (((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wideModeOverlap uArr uArr 17 pair.1 pair.2 idxM n1 n2 /
      (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ)
  else 0

private lemma integral_H2_cayleyCellFn_eq {uArr lut : Array ℕ}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (harm16 : Array (Array Int)) (k j1 j2 : ℕ) (hj1 : j1 ≤ k + 1) (hj2 : j2 ≤ k) :
    ∫ w, conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) * cayleyCellFn uArr lut harm16 w ∂mu2 =
      ((k.factorial : ℕ) : ℂ) * gScaledCayley uArr harm16 k j1 j2 := by
  have hch : j1 + (k + 1 - j1) = j2 + (k - j2) + 1 := by omega
  set nBins := uArr.size - 1
  set pair := expandCayleyK1_64 (nBins * nBins) harm16
  have hmul : (fun w => conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) *
        cayleyCellFn uArr lut harm16 w) =
      fun w => (((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ *
        (conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) *
          wideCellFn uArr uArr lut lut 36 17 pair.1 pair.2 w) := by
    funext w; unfold cayleyCellFn; dsimp only [nBins, pair]; ring
  rw [hmul, integral_const_mul,
    integral_H2_wideCellFn_charge_one hu hu hlut hlut 36 17 pair.1 pair.2 hch]
  dsimp only [gScaledCayley, nBins, pair]
  set mSigned : ℤ := (j1 : ℤ) - j2
  by_cases hrange : -17 ≤ mSigned ∧ mSigned ≤ 18
  · rw [ite_eq_left (by omega), ite_eq_left hrange]
    set n1 := min j1 j2
    set n2 := min (k + 1 - j1) (k - j2)
    set k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    have hsum_k : n1 + n2 + k0 = k := by dsimp only [n1, n2, k0, mSigned]; omega
    have hfac_eq : n1.factorial * n2.factorial *
        ((n1 + n2).choose n1 * risingFact (n1 + n2) k0) = k.factorial := by
      have hch_fac := Nat.choose_mul_factorial_mul_factorial (Nat.le_add_right n1 n2)
      rw [Nat.add_sub_cancel_left] at hch_fac
      calc n1.factorial * n2.factorial * ((n1 + n2).choose n1 * risingFact (n1 + n2) k0)
          = ((n1 + n2).choose n1 * n1.factorial * n2.factorial) * risingFact (n1 + n2) k0 := by ring
        _ = (n1 + n2).factorial * risingFact (n1 + n2) k0 := by rw [hch_fac]
        _ = (n1 + n2 + k0).factorial := factorial_mul_risingFact (n1 + n2) k0
        _ = k.factorial := by rw [hsum_k]
    have hden_pos : 0 < (n1 + n2).choose n1 * risingFact (n1 + n2) k0 :=
      mul_pos (Nat.choose_pos (Nat.le_add_right n1 n2)) (risingFact_pos (n1 + n2) k0)
    have hden_ne : (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ) ≠ 0 := by
      exact_mod_cast hden_pos.ne'
    have hfacC : ((k.factorial : ℕ) : ℂ) =
        ((n1.factorial * n2.factorial : ℕ) : ℂ) *
          (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ) := by
      exact_mod_cast hfac_eq.symm
    rw [hfacC]
    field_simp
    norm_num
  · rw [ite_eq_right (by omega), ite_eq_right hrange]
    simp

private theorem cayley_smoothed_energy_eq {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    {d1 d2 : ℕ} (hodd : (d1 + d2) % 2 = 1) :
    let G := (memLp_smoothMap ct st se ce (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm)).toLp
        (smoothMap ct st se ce (cayleyCellFn uArr lut harm16))
    let k := (d1 + d2 - 1) / 2
    energy G (d1, d2) =
      ∑ p2 ∈ range (d2 + 1),
        if p2 ≤ k + 1 ∧ d2 - p2 ≤ k then
          let q2 := d2 - p2
          let p1 := k + 1 - p2
          let q1 := k - q2
          (((k + 1).choose p1 * k.choose q1 : ℕ) : ℝ) *
            ‖∑ j1 ∈ range (k + 2),
              ((bCoeff ct (-(se * st)) st (se * ct) p1 p2 j1 : ℝ) : ℂ) *
                ∑ j2 ∈ range (k + 1),
                  gScaledCayley uArr harm16 k j1 j2 *
                    ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ)‖ ^ 2 /
            (k + 1 : ℝ)
        else 0 := by
  dsimp only
  set F := cayleyCellFn uArr lut harm16
  set hLP := memLp_smoothMap ct st se ce (measurable_cayleyCellFn uArr lut harm16)
    (norm_cayleyCellFn_le hu hlut hharm)
  set G := hLP.toLp (smoothMap ct st se ce F)
  set k := (d1 + d2 - 1) / 2
  rw [energy_eq_sum_bidegFinset G (d1, d2)]
  set P2Set : Finset ℕ := (range (d2 + 1)).filter fun p2 => p2 ≤ k + 1 ∧ d2 - p2 ≤ k
  set ι : ℕ → Idx2 := fun p2 => ((k + 1 - p2, k - (d2 - p2)), (p2, d2 - p2))
  have hι_mem : ∀ p2 ∈ P2Set, ι p2 ∈ bidegFinset (d1, d2) := fun p2 hp2 => by
    simp only [P2Set, mem_filter, mem_range] at hp2
    rw [mem_bidegFinset]; simp only [ι, bideg, Prod.ext_iff]; omega
  have hι_inj : ∀ a ∈ P2Set, ∀ b ∈ P2Set, ι a = ι b → a = b := fun a _ b _ hab => by
    simp only [ι, Prod.mk.injEq] at hab; exact hab.2.1
  have hzero_out : ∀ i ∈ bidegFinset (d1, d2), i ∉ P2Set.image ι → ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 = 0 := by
    intro i hi hnot
    have hbi := mem_bidegFinset.1 hi
    by_cases hch : i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1
    · exfalso; apply hnot; rw [Finset.mem_image]
      refine ⟨i.2.1, ?_, ?_⟩
      · simp only [P2Set, mem_filter, mem_range]; simp only [bideg, Prod.ext_iff] at hbi; omega
      · simp only [ι]; simp only [bideg, Prod.ext_iff] at hbi; ext <;> simp <;> omega
    · rw [inner_hvec2_left]
      have hint : ∫ u, conj (H2 i u) * G u ∂mu2 =
          ∫ u, conj (H2 i u) * smoothMap ct st se ce F u ∂mu2 := by
        refine integral_congr_ae ?_; filter_upwards [hLP.coeFn_toLp] with u hu'; rw [hu']
      rw [hint, integral_H2_charge_one hLP
        (fun c x hc => smoothMap_rot2 ct st se ce
          (fun _ v hc' => cayleyCellFn_rot2 uArr lut harm16 hc' v) hc x) hch]
      simp
  rw [← sum_subset (image_subset_iff.2 hι_mem) hzero_out, sum_image hι_inj, ← sum_filter]
  refine sum_congr rfl fun p2 hp2 => ?_
  simp only [mem_filter, mem_range] at hp2
  obtain ⟨_, hp2_le, hq2_le⟩ := hp2
  set q2 := d2 - p2; set p1 := k + 1 - p2; set q1 := k - q2
  have hp_sum : p1 + p2 = k + 1 := by omega
  have hq_sum : q1 + q2 = k := by omega
  dsimp only [ι]
  change ‖⟪hvec2 ((p1, q1), (p2, q2)), G⟫_ℂ‖ ^ 2 = _
  rw [inner_hvec2_left]
  have hint : ∫ u, conj (H2 ((p1, q1), (p2, q2)) u) * G u ∂mu2 =
      ∫ u, conj (H2 ((p1, q1), (p2, q2)) u) * smoothMap ct st se ce F u ∂mu2 := by
    refine integral_congr_ae ?_; filter_upwards [hLP.coeFn_toLp] with u hu'; rw [hu']
  rw [hint, integral_H2_smoothMap hd he (measurable_cayleyCellFn uArr lut harm16)
    (norm_cayleyCellFn_le hu hlut hharm)]
  dsimp only
  rw [hp_sum, hq_sum]
  have hsum_eq :
      (∑ j1 ∈ range (k + 1 + 1), ∑ j2 ∈ range (k + 1),
        ((bCoeff ct (-(se * st)) st (se * ct) p1 p2 j1 *
          bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ) *
          ∫ w, conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) * F w ∂mu2) =
      ((k.factorial : ℕ) : ℂ) *
        ∑ j1 ∈ range (k + 2),
          ((bCoeff ct (-(se * st)) st (se * ct) p1 p2 j1 : ℝ) : ℂ) *
            ∑ j2 ∈ range (k + 1),
              gScaledCayley uArr harm16 k j1 j2 *
                ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ) := by
    rw [show k + 1 + 1 = k + 2 from rfl, mul_sum]
    refine sum_congr rfl fun j1 hj1 => ?_
    rw [mul_sum, mul_sum]
    refine sum_congr rfl fun j2 hj2 => ?_
    rw [integral_H2_cayleyCellFn_eq hu hlut harm16 k j1 j2
      (by have := mem_range.1 hj1; omega) (by have := mem_range.1 hj2; omega)]
    push_cast; ring
  rw [hsum_eq, norm_mul, norm_mul, Complex.norm_real,
    Real.norm_of_nonneg (nrm2_pos ((p1, q1), (p2, q2))).le, Complex.norm_natCast,
    mul_pow, mul_pow]
  have hnrm : nrm2 ((p1, q1), (p2, q2)) ^ 2 = ((fac2 ((p1, q1), (p2, q2)) : ℕ) : ℝ)⁻¹ := by
    rw [nrm2, inv_pow, Real.sq_sqrt (fac2_pos _).le]
  rw [hnrm]
  have hbinom_fac : fac2 ((p1, q1), (p2, q2)) * ((k + 1).choose p1 * k.choose q1) =
      (k + 1) * k.factorial ^ 2 := by
    have hc1' := Nat.choose_mul_factorial_mul_factorial (show p1 ≤ k + 1 by omega)
    have hc2' := Nat.choose_mul_factorial_mul_factorial (show q1 ≤ k by omega)
    rw [show k + 1 - p1 = p2 by omega] at hc1'
    rw [show k - q1 = q2 by omega] at hc2'
    unfold fac2; dsimp only
    calc p1.factorial * q1.factorial * (p2.factorial * q2.factorial) *
            ((k + 1).choose p1 * k.choose q1)
        = ((k + 1).choose p1 * p1.factorial * p2.factorial) *
            (k.choose q1 * q1.factorial * q2.factorial) := by ring
      _ = (k + 1).factorial * k.factorial := by rw [hc1', hc2']
      _ = (k + 1) * k.factorial ^ 2 := by rw [Nat.factorial_succ]; ring
  have hfac2_ne : ((fac2 ((p1, q1), (p2, q2)) : ℕ) : ℝ) ≠ 0 := by
    exact_mod_cast (fac2_pos ((p1, q1), (p2, q2))).ne'
  have hk1_ne : (k + 1 : ℝ) ≠ 0 := by positivity
  have hbinomR : ((fac2 ((p1, q1), (p2, q2)) : ℕ) : ℝ) *
      (((k + 1).choose p1 * k.choose q1 : ℕ) : ℝ) =
      (k + 1 : ℝ) * ((k.factorial : ℕ) : ℝ) ^ 2 := by exact_mod_cast hbinom_fac
  rw [eq_div_iff hk1_ne]
  have h1 : (((fac2 ((p1, q1), (p2, q2)) : ℕ) : ℝ)⁻¹ * ((k.factorial : ℕ) : ℝ) ^ 2) * (k + 1 : ℝ) =
      (((k + 1).choose p1 * k.choose q1 : ℕ) : ℝ) := by
    rw [inv_mul_eq_div, div_mul_eq_mul_div, div_eq_iff hfac2_ne]; linarith [hbinomR]
  set S := ‖∑ j1 ∈ range (k + 2),
      ((bCoeff ct (-(se * st)) st (se * ct) p1 p2 j1 : ℝ) : ℂ) *
        ∑ j2 ∈ range (k + 1),
          gScaledCayley uArr harm16 k j1 j2 *
            ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ)‖ ^ 2
  linear_combination S * h1

private theorem smoothedTerm_box_c (binom : Array (Array Nat)) (bt : MidTable)
    (re im : Array MidRow) (k d2 p : Nat) (h : p ≤ k + 1 ∧ d2 - p ≤ k) :
    let p1 := k + 1 - p
    let q := d2 - p
    let q1 := k - q
    let b1 := (bt.getD p #[]).getD p1 (#[], 0)
    let r := re.getD q (#[], 0)
    let i := im.getD q (#[], 0)
    smoothedTerm binom bt re im k d2 p =
      energyBox k (getBinom binom (k + 1) p1 * getBinom binom k q1)
        (rowDot k b1 r) (rowError k b1 r) (rowDot k b1 i) (rowError k b1 i) := by
  dsimp only
  unfold smoothedTerm
  simp only [decide_eq_true h, ite_true]
  unfold energyBox rowDot rowError
  rfl

private def gammaAbsC (gm : GammaMids) (k : Nat) (f : Int × Int → Int) : Array Int :=
  Array.ofFn fun (j1 : Fin (k + 2)) => sumInt (k + 1) fun j2 =>
    Int.ofNat (f (gLookup704 gm k j1.val j2)).natAbs

private def stageQC (gm : GammaMids) (bt : MidTable) (k q : Nat) : QBlock :=
  qBlock gm bt k q (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)

section
attribute [local irreducible] Array.ofFn List.ofFn List.flatten sumInt sumIval
  binomArr251 lagTableDyad256 modeOverlapsWide expandCayleyK1_64
  bTable1024 extractBMids gammaCells gammaMids gammaOK kBlock kBlocks qBlock dotCells
  smoothedTerm flatIdx headIdx energyBox

private lemma dividedMidC {x : ℝ} {iv : ℤ × ℤ} {d : ℕ} (hd : 0 < d)
    (hl : (iv.1 : ℝ) ≤ x * 2 ^ 560) (hu : x * 2 ^ 560 ≤ (iv.2 : ℝ))
    (hok : (toMid iv (Int.ofNat d * sh48)).1 = true) :
    |x / (d : ℝ) * 2 ^ 512 - ((toMid iv (Int.ofNat d * sh48)).2 : ℝ)| ≤ 1 := by
  have hden : (0 : ℤ) < Int.ofNat d * sh48 := by
    unfold sh48; simp only [Int.ofNat_eq_natCast]; positivity
  have hdR : (d : ℝ) ≠ 0 := by exact_mod_cast hd.ne'
  have hs : x / (d : ℝ) * 2 ^ 512 * ((Int.ofNat d * sh48 : ℤ) : ℝ) = x * 2 ^ 560 := by
    unfold sh48; push_cast [Int.ofNat_eq_natCast]; field_simp; ring
  exact midpoint_err_le_one (ediv_le_of_mul hden (by rw [hs]; exact hl))
    (le_neg_ediv_neg_of_mul hden (by rw [hs]; exact hu)) (of_decide_eq_true hok)

private lemma gammaLookup_cayley_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (harm16 : Array (Array Int)) {ov : OverlapBox}
    (hcomp : modeOverlapsWide 36 17 (uArr.size - 1) (uArr.size - 1) 18 sh416 sh720
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).1
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).2
      (lagTableDyad256 uArr 18) (lagTableDyad256 uArr 18) = (true, ov))
    (hg : gammaOK (gammaCells binomArr251 ov) = true)
    {k j1 j2 : ℕ} (hk : k ≤ 250) (hj1 : j1 ≤ k + 1) (hj2 : j2 ≤ k) :
    let gm := gammaMids (gammaCells binomArr251 ov)
    |(gScaledCayley uArr harm16 k j1 j2).re * 2 ^ 512 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
    |(gScaledCayley uArr harm16 k j1 j2).im * 2 ^ 512 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1 := by
  unfold gScaledCayley gLookup704
  dsimp only
  simp only [Int.ofNat_eq_natCast]
  set mSigned : ℤ := (j1 : ℤ) - j2
  by_cases hrange : -17 ≤ mSigned ∧ mSigned ≤ 18
  · rw [ite_eq_left hrange, ite_eq_left (decide_eq_true hrange)]
    set idxM := (mSigned + 17).toNat
    set n1 := min j1 j2
    set n2 := min (k + 1 - j1) (k - j2)
    set k0 := (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2
    have hM : idxM < 36 := by omega
    have hms_eq : (idxM : ℤ) - 17 = mSigned := by omega
    have hk0_eq : k0 = (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2 := by
      dsimp only [k0]; rw [hms_eq]
    have hsum_k : n1 + n2 + k0 = k := by rw [hk0_eq]; dsimp only [n1, n2, mSigned]; omega
    have hn1_le : n1 ≤ 250 - k0 := by omega
    have hn2_le : n2 ≤ 250 - k0 - n1 := by omega
    have htbl_s : ∀ a ≤ 18, ∀ n ≤ 250, ∀ i < uArr.size - 1,
        memLag (dyadLagInt uArr a n i)
          ((((lagTableDyad256 uArr 18).getD a #[]).getD n #[]).getD i (0, 0)) :=
      fun _ ha _ hn _ hi => lagTableDyad256_sound hu ha hn hi
    have hov_s := modeOverlapsWide_sound (bLag := 608) (by decide)
      (by unfold sh416; rfl) (by unfold sh720; positivity) htbl_s htbl_s
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).1
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).2
      hcomp hM (by omega) (by omega) n1 hn1_le n2 hn2_le
    dsimp only at hov_s
    have hsc520 : (2 : ℝ) ^ (2 * 608 + 24) / (sh720 : ℝ) = (2 : ℝ) ^ 520 := by
      unfold sh720; push_cast; ring
    rw [hsc520] at hov_s
    set pair := expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16
    set wov := wideModeOverlap uArr uArr 17 pair.1 pair.2 idxM n1 n2
    have hgm_at : (((gammaMids (gammaCells binomArr251 ov)).getD idxM #[]).getD n1 #[]).getD n2
        (0, 0) = (gammaCell binomArr251 ov idxM n1 n2).2 := by
      unfold gammaMids gammaCells
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      rw [array_ofFn_getD _ n1 #[] (by simp only [Int.ofNat_eq_natCast]; change n1 < 250 - k0 + 1; omega)]
      dsimp only
      rw [array_ofFn_getD _ n2 (0, 0) (by simp only [Int.ofNat_eq_natCast]; change n2 < 250 - k0 + 1 - n1; omega)]
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      rw [array_ofFn_getD _ n1 #[] (by simp only [Int.ofNat_eq_natCast]; change n1 < 250 - k0 + 1; omega)]
      dsimp only
      rw [array_ofFn_getD _ n2 (false, 0, 0) (by simp only [Int.ofNat_eq_natCast]; change n2 < 250 - k0 + 1 - n1; omega)]
    have hg_ok : (gammaCell binomArr251 ov idxM n1 n2).1 = true := by
      unfold gammaOK at hg
      have h0 := List.all_eq_true.mp hg idxM (List.mem_range.mpr hM)
      simp only [Int.ofNat_eq_natCast] at h0
      change ((List.range (250 - k0 + 1)).all _) = true at h0
      have h1 := List.all_eq_true.mp h0 n1 (List.mem_range.mpr (by omega))
      change ((List.range (250 - k0 + 1 - n1)).all _) = true at h1
      have h2 := List.all_eq_true.mp h1 n2 (List.mem_range.mpr (by omega))
      unfold gammaCells at h2
      rw [array_ofFn_getD _ idxM #[] hM] at h2; dsimp only at h2
      rw [array_ofFn_getD _ n1 #[] (by simp only [Int.ofNat_eq_natCast]; change n1 < 250 - k0 + 1; omega)] at h2
      dsimp only at h2
      rw [array_ofFn_getD _ n2 (false, 0, 0) (by simp only [Int.ofNat_eq_natCast]; change n2 < 250 - k0 + 1 - n1; omega)] at h2
      exact h2
    rw [hgm_at, ← hk0_eq]
    set denGNat := (n1 + n2).choose n1 * risingFact (n1 + n2) k0
    have hd : 0 < denGNat := mul_pos (Nat.choose_pos (by omega)) (risingFact_pos _ _)
    have hbino := getBinom_binomArr251 (n := n1 + n2) (k := n1) (by omega) (by omega)
    unfold gammaCell at hg_ok ⊢
    simp only [Int.ofNat_eq_natCast] at hg_ok ⊢
    rw [show (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl,
      hbino] at hg_ok ⊢
    let iv := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
    change ((toMid iv.1 (Int.ofNat denGNat * sh48)).1 &&
      (toMid iv.2 (Int.ofNat denGNat * sh48)).1) = true at hg_ok
    rw [Bool.and_eq_true] at hg_ok
    have hre560 : ((((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wov).re * 2 ^ 560 = wov.re * 2 ^ 520 := by
      rw [← Complex.ofReal_inv, Complex.re_ofReal_mul]; ring
    have him560 : ((((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wov).im * 2 ^ 560 = wov.im * 2 ^ 520 := by
      rw [← Complex.ofReal_inv, Complex.im_ofReal_mul]; ring
    have hre_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).re = z.re / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.re_ofReal_mul, div_eq_mul_inv, mul_comm]
    have him_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).im = z.im / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.im_ofReal_mul, div_eq_mul_inv, mul_comm]
    rw [show (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ) = ((denGNat : ℝ) : ℂ) by
      dsimp only [denGNat]; push_cast; rfl, hre_div, him_div]
    exact ⟨dividedMidC hd (by rw [hre560]; exact hov_s.1) (by rw [hre560]; exact hov_s.2.1) hg_ok.1,
      dividedMidC hd (by rw [him560]; exact hov_s.2.2.1) (by rw [him560]; exact hov_s.2.2.2) hg_ok.2⟩
  · rw [ite_eq_right hrange, ite_eq_right (mt of_decide_eq_true hrange)]
    simp

private theorem kBlock_at_c (gm : GammaMids) (bt : MidTable) (k q : Nat)
    (hq : q ≤ min 167 (250 - k)) (hok : (kBlock gm bt k).1 = true) :
    (stageQC gm bt k q).1 = true ∧
      (kBlock gm bt k).2.1.getD q (#[], 0) = (stageQC gm bt k q).2.1 ∧
      (kBlock gm bt k).2.2.getD q (#[], 0) = (stageQC gm bt k q).2.2 := by
  unfold kBlock at hok ⊢
  let rows := Array.ofFn fun (u : Fin (min 167 (250 - k) + 1)) => stageQC gm bt k u.val
  let d : QBlock := (false, (#[], 0), (#[], 0))
  change ((List.range (min 167 (250 - k) + 1)).all fun u => (rows.getD u d).1) = true at hok
  have h := List.all_eq_true.mp hok q (List.mem_range.mpr (Nat.lt_succ_of_le hq))
  have atq : rows.getD q d = stageQC gm bt k q := array_ofFn_getD _ _ _ (Nat.lt_succ_of_le hq)
  rw [atq] at h
  refine ⟨h, ?_, ?_⟩
  · change (Array.ofFn (fun u : Fin (min 167 (250 - k) + 1) => (rows.getD u.val d).2.1)).getD q _ = _
    rw [array_ofFn_getD _ q _ (Nat.lt_succ_of_le hq), atq]
  · change (Array.ofFn (fun u : Fin (min 167 (250 - k) + 1) => (rows.getD u.val d).2.2)).getD q _ = _
    rw [array_ofFn_getD _ q _ (Nat.lt_succ_of_le hq), atq]

private lemma t1Cell_sound_c {gFn : ℕ → ℕ → ℕ → ℂ} {gm : GammaMids}
    {ct st seR : ℝ} {k q1 q2 j1 : ℕ} {b2Row : Array Int} {sb2 : ℤ}
    (hgL : ∀ j2 < k + 1,
      |(gFn k j1 j2).re * (2 : ℝ) ^ 512 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
      |(gFn k j1 j2).im * (2 : ℝ) ^ 512 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1)
    (hb2 : ∀ j2 < k + 1,
      |bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 512 -
        ((b2Row.getD j2 0 : ℤ) : ℝ)| ≤ 1)
    (hsb2 : sb2 = sumInt (k + 1) fun j2 => Int.ofNat (b2Row.getD j2 0).natAbs)
    (hok : ((dotCells gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)
        b2Row sb2).getD j1 (false, 0, 0)).1 = true)
    (hj1 : j1 < k + 2) :
    let cell := (dotCells gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)
      b2Row sb2).getD j1 (false, 0, 0)
    |(∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).re *
      (2 : ℝ) ^ 400 - (cell.2.1 : ℝ)| ≤ 1 ∧
    |(∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).im *
      (2 : ℝ) ^ 400 - (cell.2.2 : ℝ)| ≤ 1 := by
  dsimp only
  unfold dotCells at hok ⊢
  rw [array_ofFn_getD _ j1 (false, 0, 0) hj1] at hok ⊢
  have hsg1 : (gammaAbsC gm k Prod.fst).getD j1 0 =
      sumInt (k + 1) fun v => Int.ofNat (gLookup704 gm k j1 v).1.natAbs :=
    array_ofFn_getD _ j1 0 hj1
  have hsg2 : (gammaAbsC gm k Prod.snd).getD j1 0 =
      sumInt (k + 1) fun v => Int.ofNat (gLookup704 gm k j1 v).2.natAbs :=
    array_ofFn_getD _ j1 0 hj1
  dsimp only at hok ⊢
  rw [hsg1, hsg2] at hok ⊢
  simp only [mulSkipZero_eq, Bool.and_eq_true] at hok ⊢
  have hd_re := dotMidErr (k + 1)
    (fun j2 => (gFn k j1 j2).re * (2 : ℝ) ^ 512)
    (fun j2 => bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 512)
    (fun j2 => (gLookup704 gm k j1 j2).1) (fun j2 => b2Row.getD j2 0)
    (fun j2 hj2 => (hgL j2 hj2).1) hb2
  have hd_im := dotMidErr (k + 1)
    (fun j2 => (gFn k j1 j2).im * (2 : ℝ) ^ 512)
    (fun j2 => bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 512)
    (fun j2 => (gLookup704 gm k j1 j2).2) (fun j2 => b2Row.getD j2 0)
    (fun j2 hj2 => (hgL j2 hj2).2) hb2
  rw [← hsb2, abs_le] at hd_re hd_im
  have hre_sum : (∑ j2 ∈ range (k + 1),
      gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).re *
      (2 : ℝ) ^ 1024 =
      ∑ j2 ∈ range (k + 1), ((gFn k j1 j2).re * (2 : ℝ) ^ 512) *
        (bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 512) := by
    rw [Complex.re_sum, sum_mul]
    refine sum_congr rfl fun j2 _ => ?_
    simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]; ring
  have him_sum : (∑ j2 ∈ range (k + 1),
      gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).im *
      (2 : ℝ) ^ 1024 =
      ∑ j2 ∈ range (k + 1), ((gFn k j1 j2).im * (2 : ℝ) ^ 512) *
        (bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 512) := by
    rw [Complex.im_sum, sum_mul]
    refine sum_congr rfl fun j2 _ => ?_
    simp only [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, mul_zero]; ring
  rw [← hre_sum] at hd_re
  rw [← him_sum] at hd_im
  have hsh624_pos : (0 : ℤ) < sh624 := by unfold sh624; positivity
  unfold toMid at hok ⊢
  dsimp only at hok ⊢
  rw [decide_eq_true_eq, decide_eq_true_eq] at hok
  set S_val := ∑ j2 ∈ range (k + 1),
    gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)
  have hsc_re : S_val.re * (2 : ℝ) ^ 400 * (sh624 : ℝ) = S_val.re * (2 : ℝ) ^ 1024 := by
    unfold sh624; push_cast; ring
  have hsc_im : S_val.im * (2 : ℝ) ^ 400 * (sh624 : ℝ) = S_val.im * (2 : ℝ) ^ 1024 := by
    unfold sh624; push_cast; ring
  exact ⟨midpoint_err_le_one
      (ediv_le_of_mul hsh624_pos (by rw [hsc_re, Int.cast_sub]; linarith [hd_re.1]))
      (le_neg_ediv_neg_of_mul hsh624_pos (by rw [hsc_re, Int.cast_add]; linarith [hd_re.2])) hok.1,
    midpoint_err_le_one
      (ediv_le_of_mul hsh624_pos (by rw [hsc_im, Int.cast_sub]; linarith [hd_im.1]))
      (le_neg_ediv_neg_of_mul hsh624_pos (by rw [hsc_im, Int.cast_add]; linarith [hd_im.2])) hok.2⟩

private theorem smoothedTerms_cayley_sound {gFn : ℕ → ℕ → ℕ → ℂ} {gm : GammaMids}
    {bt512 bt400 : MidTable} {ct st se : ℝ} {k d2 : ℕ} (hk : k ≤ 250) (hd : d2 ≤ min 167 (250 - k))
    (hg : ∀ j1 < k + 2, ∀ j2 < k + 1,
      |(gFn k j1 j2).re * 2 ^ 512 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
      |(gFn k j1 j2).im * 2 ^ 512 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1)
    (hb512 : tableEncloses ct st se (2 ^ 512) bt512)
    (hb400 : tableEncloses ct st se (2 ^ 400) bt400)
    (hok : (kBlock gm bt512 k).1 = true) (p : Nat) (hp : p < d2 + 1) :
    let q := d2 - p
    let p1 := k + 1 - p
    let q1 := k - q
    let z := ∑ j1 ∈ range (k + 2),
      ((bCoeff ct (-(se * st)) st (se * ct) p1 p j1 : ℝ) : ℂ) *
        ∑ j2 ∈ range (k + 1),
          gFn k j1 j2 * ((bCoeff ct (-(se * st)) st (se * ct) q1 q j2 : ℝ) : ℂ)
    let block := kBlock gm bt512 k
    mem (if p ≤ k + 1 ∧ q ≤ k then
        ((((k + 1).choose p1 * k.choose q1 : Nat) : ℝ) * ‖z‖ ^ 2 / (k + 1 : ℝ)) else 0)
      (smoothedTerm binomArr251 bt400 block.2.1 block.2.2 k d2 p) := by
  dsimp only
  by_cases h : p ≤ k + 1 ∧ d2 - p ≤ k
  · rw [ite_eq_left h, smoothedTerm_box_c _ _ _ _ _ _ _ h]
    let p1 := k + 1 - p
    let q := d2 - p
    let q1 := k - q
    have hq_le : q ≤ min 167 (250 - k) := by dsimp only [q]; omega
    have hb1 := hb400 p (by omega) p1 (by omega)
    have hb2 := hb512 q (by dsimp only [q]; omega) q1 (by omega)
    rw [show p1 + p = k + 1 by dsimp only [p1]; omega] at hb1
    rw [show q1 + q = k by dsimp only [q1, q]; omega] at hb2
    obtain ⟨ok, hr, hi⟩ := kBlock_at_c gm bt512 k q hq_le hok
    rw [hr, hi]
    unfold stageQC qBlock at ok ⊢
    rw [show k - q = q1 by dsimp only [q1]] at ok ⊢
    cases eq2 : (bt512.getD q #[]).getD q1 (#[], 0) with
    | mk br sb =>
      simp only [eq2] at ok hb2 ⊢
      let cells := dotCells gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd) br sb
      change ((List.range (k + 2)).all fun j => (cells.getD j (false, 0, 0)).1) = true at ok
      let x := bCoeff ct (-(se * st)) st (se * ct) p1 p
      let f : ℕ → ℂ := fun j1 => ∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(se * st)) st (se * ct) q1 q j2 : ℝ) : ℂ)
      have hdot := dotT1_sound (k := k) (b1F := fun j => x j * 2 ^ 400) (innerF := f)
        hb1.1 hb1.2 ok (fun j hj hc => t1Cell_sound_c (hg j hj) hb2.1 hb2.2 hc hj)
      set z := ∑ j1 ∈ range (k + 2), ((x j1 : ℝ) : ℂ) * f j1
      have hre : z.re * 2 ^ 800 = ∑ j ∈ range (k + 2), (x j * 2 ^ 400) * ((f j).re * 2 ^ 400) := by
        dsimp only [z]; rw [Complex.re_sum, sum_mul]
        refine sum_congr rfl fun j _ => ?_
        rw [Complex.re_ofReal_mul]; ring
      have him : z.im * 2 ^ 800 = ∑ j ∈ range (k + 2), (x j * 2 ^ 400) * ((f j).im * 2 ^ 400) := by
        dsimp only [z]; rw [Complex.im_sum, sum_mul]
        refine sum_congr rfl fun j _ => ?_
        rw [Complex.im_ofReal_mul]; ring
      rw [← hre] at hdot
      rw [← him] at hdot
      rw [getBinom_binomArr251 (n := k + 1) (k := p1) (by omega) (by omega),
        getBinom_binomArr251 (n := k) (k := q1) (by omega) (by omega)]
      exact energyBox_sound _ _ hdot.1 hdot.2
  · rw [ite_eq_right h]
    simp only [smoothedTerm, decide_eq_false h, Bool.false_eq_true, ite_false]
    exact mem_zero

theorem cayleySmoothedRowsCheck_table_sound {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySmoothedRowsCheck uArr harm16 cn sn chyp se ce ehyp rows = true) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm)).toLp
        (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
    (∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → energy G p = 0) ∧
    (flatIdx rows).Nodup ∧
    (∀ p ∈ flatIdx rows, p ∈ headIdx 501) ∧
    (∀ p ∈ headIdx 501, p ∉ flatIdx rows → energy G p = 0) ∧
    (∀ r ∈ rows, r.1 ≤ 167 ∧ ∀ e ∈ r.2, e.1 ≤ 501 ∧ mem (energy G (e.1, r.1)) e.2) := by
  let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
  let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
  let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
    (norm_cayleyCellFn_le hu hlut hharm)).toLp
      (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
  have hc := (cayleySmoothedRowsCheck_iff _ _ _ _ _ _ _ _ _).mp hcheck
  unfold computeCayleySmoothedRows at hc
  dsimp (config := { iota := false, proj := false, zetaDelta := false }) only at hc
  set nBins := uArr.size - 1
  set nCells := nBins * nBins
  set tbl := lagTableDyad256 uArr 18
  set pair := expandCayleyK1_64 nCells harm16
  generalize hv : modeOverlapsWide 36 17 nBins nBins 18 sh416 sh720 pair.1 pair.2 tbl tbl =
    overlap at hc
  obtain ⟨okv, ov⟩ := overlap
  let denM : ℤ := Int.ofNat (ehyp * chyp)
  let u0N : ℤ := Int.ofNat (ehyp * cn)
  let u1N : ℤ := -(Int.ofNat (se * sn))
  let v0N : ℤ := Int.ofNat (ehyp * sn)
  let v1N : ℤ := Int.ofNat (se * cn)
  generalize hx : extractBMids (bTable1024 u0N u1N v0N v1N denM) = mids at hc
  obtain ⟨okx, b512, b400⟩ := mids
  let gc := gammaCells binomArr251 ov
  let gm := gammaMids gc
  let ks := kBlocks gm b512
  change (decide (0 < ehyp * chyp) && (dyadEdges256OK uArr && harmBoundOK nCells harm16) &&
      okv && gammaOK gc && okx &&
      ((List.range 251).all fun k => (ks.getD k (false, #[], #[])).1),
      smoothedRows binomArr251 b400 ks) = (true, rows) at hc
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨⟨⟨hpos, _, _⟩, rfl⟩, hg⟩, rfl⟩, hk⟩, hrows⟩ := hc
  have hdM : (0 : ℤ) < denM := by dsimp [denM]; exact_mod_cast hpos
  have hehyp : 0 < ehyp := Nat.pos_of_mul_pos_right hpos
  have hchyp : 0 < chyp := Nat.pos_of_mul_pos_left hpos
  have ratios : (u0N : ℝ) / denM = ct ∧ (u1N : ℝ) / denM = -(seR * st) ∧
      (v0N : ℝ) / denM = st ∧ (v1N : ℝ) / denM = seR * ct := by
    have h1 : (ehyp : ℝ) ≠ 0 := by positivity
    have h2 : (chyp : ℝ) ≠ 0 := by positivity
    dsimp only [u0N, u1N, v0N, v1N, denM, ct, st, seR]
    push_cast [Int.ofNat_eq_natCast]
    exact ⟨by field_simp, by field_simp, by field_simp, by field_simp⟩
  have bs : tableEncloses ct st seR (2 ^ 512) b512 ∧ tableEncloses ct st seR (2 ^ 400) b400 := by
    have row {a b : ℕ} (hb : b ≤ 167) (ha : a ≤ 251 - b) := extractBMids_sound hdM hx hb ha
    constructor <;> intro b hb a ha <;> have h := row hb ha <;>
      dsimp only at h <;> rw [ratios.1, ratios.2.1, ratios.2.2.1, ratios.2.2.2] at h
    · exact ⟨fun j hj => h.1 j (by omega), h.2.1⟩
    · exact ⟨fun j hj => h.2.2.1 j (by omega), h.2.2.2⟩
  have hpar := energy_eq_zero_of_even
    (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm))
    (fun c x hc' => smoothMap_rot2 ct st seR ceR
      (fun _ v hcv => cayleyCellFn_rot2 uArr lut harm16 hcv v) hc' x)
  have hentry_eq : ∀ d1 d2, smoothedRowEntry binomArr251 b400 ks d1 d2 =
      (d1, sumIval (d2 + 1) (smoothedTerm binomArr251 b400
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.1
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.2 ((d1 + d2 - 1) / 2) d2)) := by
    intro d1 d2; unfold smoothedRowEntry; dsimp only
  have shape := flatIdx_ofFn_props (M := 168) rfl hrows
    (fun m t => congrArg Prod.fst (hentry_eq (1 - m.val % 2 + 2 * t.val) m.val))
  obtain ⟨hnod, hiff, hrow⟩ := shape
  refine ⟨hpar, hnod, fun p hp => ((hiff p).1 hp).2, fun p hp hn => hpar p (by
      have : (p.1 + p.2) % 2 ≠ 1 := fun h => hn ((hiff p).2 ⟨h, hp⟩)
      omega), fun r hr => ?_⟩
  obtain ⟨hd2, ent⟩ := hrow r hr
  refine ⟨hd2, fun e he' => ?_⟩
  obtain ⟨hle, m, t, heq, rfl⟩ := ent e he'
  refine ⟨hle, ?_⟩
  let d2 := m.val
  let d1 := 1 - d2 % 2 + 2 * t.val
  have he1 : (smoothedRowEntry binomArr251 b400 ks d1 d2).1 = d1 :=
    congrArg Prod.fst (hentry_eq d1 d2)
  change mem (energy G ((smoothedRowEntry binomArr251 b400 ks d1 d2).1, r.1)) _
  rw [he1, heq, hentry_eq]
  dsimp only
  have hdeg : d1 + 3 * d2 ≤ 501 := by
    have := t.isLt; have := m.isLt; dsimp only [d1, d2]; omega
  have ho : (d1 + d2) % 2 = 1 := by dsimp only [d1]; omega
  rw [cayley_smoothed_energy_eq hd he hu hlut hharm ho]
  let k := (d1 + d2 - 1) / 2
  have hk_le : k ≤ 250 := by dsimp only [k]; omega
  have hdm : d2 ≤ min 167 (250 - k) := by dsimp only [k]; omega
  have hat : ks.getD k (false, #[], #[]) = kBlock gm b512 k := by
    dsimp only [ks]; unfold kBlocks; exact array_ofFn_getD _ k _ (by omega : k < 251)
  have hgood := List.all_eq_true.mp hk k (List.mem_range.mpr (by omega))
  rw [hat] at hgood ⊢
  apply mem_sumIval
  intro p hp
  exact smoothedTerms_cayley_sound hk_le hdm
    (fun _ ha _ hb => gammaLookup_cayley_sound hu harm16 hv hg hk_le (by omega) (by omega))
    bs.1 bs.2 hgood p hp

theorem mem_bivarT_cayleySmoothed {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySmoothedRowsCheck uArr harm16 cn sn chyp se ce ehyp rows = true)
    {P Q : ℝ[X]} {PI QI : List Ival}
    (hQ0 : Q.coeff 0 = 0) (hP : memB 251 P PI) (hQ : memB 251 Q QI) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm)).toLp
        (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
    ∀ j < 251, mem (bivarKernel P Q (energy G) j) ((bivarT 251 rows PI QI 501 167).getD j zeroI) := by
  obtain ⟨hpar, hnod, hsub, hcov, hrow⟩ :=
    cayleySmoothedRowsCheck_table_sound hu hlut hharm hd he hcheck
  exact mem_bivarT_of_table (N := 501) (K := 251) (NZ := 501) (MW := 167)
    (by omega) hQ0 hP hQ _ hpar hnod hsub hcov hrow

end

end

end Grothe.Upper
