import Grothe.Upper.Kernel.CayleyCellKernel
import Grothe.Upper.Rounding.WideCell
import Grothe.Upper.Rounding.CellOverlap

set_option warningAsError true
set_option maxRecDepth 4096
set_option exponentiation.threshold 2048

/-!
# Soundness of Closed-Form Algebraic `cayleyCellFn` & 32-Bit `wideCellFn32`

Proves from standard Lean axioms only:
1. 32-bit (`2³²`, `CAP = 2⁶⁴`) `WideTiger` soundness:
   `measurable_wideCellFn32`, `wideCellFn32_rot2`, `norm_wideCellFn32_le`, `memLp_wideCellFn32`,
   `tig_bivarKernel_eq_wide32`, and `mem_muTigWideOf32`;
2. Closed-form algebraic unit-disk `cayleyCellFn` soundness (zero `sosAllOK`, zero megabyte tables):
   * `norm_algK1_le_one : |θ| ≤ 1 → ‖((1 : ℂ) + I * θ)² * (1 - θ²)‖ ≤ 1` (`= 1 - θ⁴`);
   * `norm_cayleyCellFn_le` & `memLp_cayleyCellFn` from `harmBoundOK` alone;
   * `mem_bivarT_cayleySmoothedK` enclosing all `K ≤ kMax + 1` smoothed-channel head coefficients
     via 1280-bit `cayleySmoothedRowsCheckK`.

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

/-! ### 3. Exact Hermite-Laguerre smoothed energy formula for `cayleyCellFn` -/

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

private def gammaAbsC (gm : GammaMids) (k : Nat) (f : Int × Int → Int) : Array Int :=
  Array.ofFn fun (j1 : Fin (k + 2)) => sumInt (k + 1) fun j2 =>
    Int.ofNat (f (gLookup704 gm k j1.val j2)).natAbs

/-! ### 4. Parametric 1280-bit (`dLag1280 = 2¹²⁸⁰`) `cayleySmoothedRowsCheckK` & `mem_bivarT_cayleySmoothedK` -/

def memLag1280 (x : ℝ) (iv : Int × Int) : Prop :=
  memLag (x * (2 : ℝ) ^ 256) iv

private lemma dLag1280_eq : (dLag1280 : ℝ) = (2 : ℝ) ^ 256 * (dLag : ℝ) := by
  unfold dLag1280 dLag; push_cast; ring

private lemma memLag1280_iff {x : ℝ} {iv : Int × Int} :
    memLag1280 x iv ↔ (iv.1 : ℝ) ≤ x * (dLag1280 : ℝ) ∧ x * (dLag1280 : ℝ) ≤ (iv.2 : ℝ) := by
  unfold memLag1280 memLag
  rw [dLag1280_eq, ← mul_assoc]

private lemma dLag1280_pos : (0 : ℝ) < (dLag1280 : ℝ) := by unfold dLag1280; positivity

private lemma dLag1280_pos_int : (0 : ℤ) < dLag1280 := by unfold dLag1280; positivity

private lemma ivAddL_sound_1280 {x y : ℝ} {a b : Int × Int}
    (hx : memLag1280 x a) (hy : memLag1280 y b) :
    memLag1280 (x + y) (ivAddL a b) := by
  unfold memLag1280 at *; rw [add_mul]; exact ivAddL_sound hx hy

private lemma ivSubL_sound_1280 {x y : ℝ} {a b : Int × Int}
    (hx : memLag1280 x a) (hy : memLag1280 y b) :
    memLag1280 (x - y) (ivSubL a b) := by
  unfold memLag1280 at *; rw [sub_mul]; exact ivSubL_sound hx hy

private lemma ivMulIntL_sound_1280 {x : ℝ} {a : Int × Int} (hx : memLag1280 x a) (c : ℤ) :
    memLag1280 (x * (c : ℝ)) (ivMulIntL a c) := by
  unfold memLag1280 at *; rw [mul_right_comm]; exact ivMulIntL_sound hx c

private lemma ivDivPosL_sound_1280 {x : ℝ} {a : Int × Int} (hx : memLag1280 x a)
    {d : ℤ} (hd : 0 < d) :
    memLag1280 (x / (d : ℝ)) (ivDivPosL a d) := by
  unfold memLag1280 at *; rw [div_mul_eq_mul_div]; exact ivDivPosL_sound hx hd

private lemma toMid_sound_lag1280 {x : ℝ} {iv : Int × Int} {bOut : ℕ} (hb : bOut ≤ 1280)
    {sh : ℤ} (hsh : sh = (2 : ℤ) ^ (1280 - bOut))
    (hx : memLag1280 x iv) (hok : (toMid iv sh).1 = true) :
    |x * (2 : ℝ) ^ bOut - (((toMid iv sh).2 : ℤ) : ℝ)| ≤ 1 := by
  subst hsh
  unfold toMid at hok ⊢
  dsimp only at hok ⊢
  rw [decide_eq_true_eq] at hok
  have hsh_pos : (0 : ℤ) < (2 : ℤ) ^ (1280 - bOut) := by positivity
  have hbp := memLag1280_iff.1 (ivDivPosL_sound_1280 hx hsh_pos)
  have hsc : x / (((2 : ℤ) ^ (1280 - bOut) : ℤ) : ℝ) * (dLag1280 : ℝ) = x * (2 : ℝ) ^ bOut := by
    unfold dLag1280
    have hp : (2 : ℝ) ^ bOut * (2 : ℝ) ^ (1280 - bOut) = (2 : ℝ) ^ 1280 := by
      rw [← pow_add]; congr 1; omega
    push_cast
    have h2ne : ((2 : ℝ) ^ (1280 - bOut)) ≠ 0 := by positivity
    rw [div_mul_eq_mul_div, div_eq_iff h2ne]
    linear_combination x * hp.symm
  rw [hsc] at hbp
  exact midpoint_err_le_one hbp.1 hbp.2 hok

private lemma binomRowsLoop_sound_k :
    ∀ (rem n : ℕ) (cur : Array ℕ) (acc : Array (Array ℕ)),
      acc.size = n + 1 →
      cur.size = n + 1 →
      (∀ m ≤ n, ∀ k ≤ m, (acc.getD m #[]).getD k 0 = m.choose k) →
      (∀ k ≤ n, cur.getD k 0 = n.choose k) →
      let out := binomRowsLoop rem cur acc
      out.size = n + 1 + rem ∧
        ∀ m ≤ n + rem, ∀ k ≤ m, (out.getD m #[]).getD k 0 = m.choose k
  | 0, n, _, acc, hsize, _, hacc, _ => by
    simp only [binomRowsLoop, add_zero]; exact ⟨hsize, hacc⟩
  | rem + 1, n, cur, acc, hsize, hcur_sz, hacc, hcur => by
    simp only [binomRowsLoop]
    set nxt := binomNextRow cur
    have hnxt_sz : nxt.size = n + 2 := by simp [nxt, binomNextRow, hcur_sz]
    have hnxt : ∀ k ≤ n + 1, nxt.getD k 0 = (n + 1).choose k := by
      intro k hk
      dsimp only [nxt]
      rw [binomNextRow, array_ofFn_getD _ k 0 (by omega)]
      dsimp only
      simp only [hcur_sz]
      rcases Nat.eq_zero_or_pos k with rfl | hk_pos
      · simp
      · rw [show (k == 0) = false from beq_false_of_ne hk_pos.ne']
        by_cases hkn : k = n + 1
        · subst hkn; simp
        · rw [show (k == n + 1) = false from beq_false_of_ne hkn]
          obtain ⟨j, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hk_pos.ne'
          change cur.getD j 0 + cur.getD (j + 1) 0 = (n + 1).choose (j + 1)
          rw [hcur j (by omega), hcur (j + 1) (by omega), Nat.choose_succ_succ]
    have hacc' : ∀ m ≤ n + 1, ∀ k ≤ m, ((acc.push nxt).getD m #[]).getD k 0 = m.choose k := by
      intro m hm k hk
      rcases Nat.of_le_succ hm with hle | rfl
      · rw [array_push_getD_lt_wide acc nxt #[] (by omega)]; exact hacc m hle k hk
      · rw [array_push_getD_eq_wide acc nxt #[] hsize]; exact hnxt k hk
    have ih := binomRowsLoop_sound_k rem (n + 1) nxt (acc.push nxt) (by simp [hsize])
      hnxt_sz hacc' hnxt
    simpa [show n + 1 + rem = n + (rem + 1) by omega,
      show n + 1 + 1 + rem = n + 1 + (rem + 1) by omega] using ih

private lemma getBinom_binomArrK {mMax n k : ℕ} (hn : n ≤ mMax) (hk : k ≤ n) :
    getBinom (binomArrK mMax) n k = n.choose k := by
  have h0 : ∀ m ≤ 0, ∀ j ≤ m, (#[#[1]].getD m #[]).getD j 0 = m.choose j := by
    intro m hm j hj; obtain rfl := Nat.le_zero.1 hm; obtain rfl := Nat.le_zero.1 hj; rfl
  have hc0 : ∀ j ≤ 0, (#[1] : Array ℕ).getD j 0 = (0 : ℕ).choose j := by
    intro j hj; obtain rfl := Nat.le_zero.1 hj; rfl
  have hb := (binomRowsLoop_sound_k mMax 0 #[1] #[#[1]] rfl rfl h0 hc0).2 n (by omega) k hk
  unfold getBinom binomArrK
  generalize binomRowsLoop mMax #[1] #[#[1]] = tbl at hb ⊢
  exact hb

private lemma expPosLoop256_sound_1280 {u : ℕ} (sNum : ℤ) (hsNum : sNum = Int.ofNat (u * u)) :
    ∀ (rem k : ℕ) (term acc : Int × Int),
      1 ≤ k →
      memLag1280 ((((u : ℝ) ^ 2 / 65536) ^ (k - 1)) / ((k - 1).factorial : ℝ)) term →
      memLag1280 (∑ j ∈ range k, (((u : ℝ) ^ 2 / 65536) ^ j) / (j.factorial : ℝ)) acc →
      let res := expPosLoop256 sNum rem k term acc
      memLag1280 ((((u : ℝ) ^ 2 / 65536) ^ (k - 1 + rem)) / ((k - 1 + rem).factorial : ℝ)) res.1 ∧
        memLag1280 (∑ j ∈ range (k + rem), (((u : ℝ) ^ 2 / 65536) ^ j) / (j.factorial : ℝ)) res.2
  | 0, k, term, acc, _, hterm, hacc => by
    simp only [expPosLoop256, add_zero]; exact ⟨hterm, hacc⟩
  | rem + 1, k, term, acc, hk1, hterm, hacc => by
    simp only [expPosLoop256]
    set s : ℝ := (u : ℝ) ^ 2 / 65536
    have hsNumR : (sNum : ℝ) = (u : ℝ) ^ 2 := by
      rw [hsNum]; push_cast [Int.ofNat_eq_natCast]; ring
    have hden_pos : (0 : ℤ) < Int.ofNat (65536 * k) := by
      simp only [Int.ofNat_eq_natCast]; omega
    have hmul : memLag1280 ((s ^ (k - 1) / ((k - 1).factorial : ℝ)) * (sNum : ℝ))
        (term.1 * sNum, term.2 * sNum) := by
      have hm := ivMulIntL_sound_1280 hterm sNum
      have hs0 : 0 ≤ sNum := by rw [hsNum]; simp only [Int.ofNat_eq_natCast]; positivity
      simpa [ivMulIntL, hs0] using hm
    have hdiv := ivDivPosL_sound_1280 hmul hden_pos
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
    have hacc' : memLag1280 (∑ j ∈ range (k + 1), s ^ j / (j.factorial : ℝ))
        (ivAddL acc (ivDivPosL (term.1 * sNum, term.2 * sNum) (Int.ofNat (65536 * k)))) := by
      rw [sum_range_succ]; exact ivAddL_sound_1280 hacc hdiv
    have ih := expPosLoop256_sound_1280 sNum hsNum rem (k + 1) _ _ (by omega)
      (by simpa using hdiv) hacc'
    simpa [show k + (rem + 1) = k + 1 + rem by omega,
      show k - 1 + (rem + 1) = k + rem by omega] using ih

private lemma expNegU256_1280_sound {u : ℕ} (hu : u ≤ 1536) :
    memLag1280 (Real.exp (-((u : ℝ) / 256) ^ 2)) (expNegU256_1280 u) := by
  unfold expNegU256_1280
  rcases Nat.eq_zero_or_pos u with rfl | hu_pos
  · simp [memLag1280_iff]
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
    have hd1 : memLag1280 (s ^ 0 / ((0 : ℕ).factorial : ℝ)) (dLag1280, dLag1280) := by
      simp [memLag1280_iff]
    have hd2 : memLag1280 (∑ j ∈ range 1, s ^ j / (j.factorial : ℝ)) (dLag1280, dLag1280) := by
      simp [memLag1280_iff]
    obtain ⟨hterm, hacc⟩ := expPosLoop256_sound_1280 (u := u) (Int.ofNat (u * u)) rfl 480 1
      (dLag1280, dLag1280) (dLag1280, dLag1280) le_rfl hd1 hd2
    set termLast :=
      (expPosLoop256 (Int.ofNat (u * u)) 480 1 (dLag1280, dLag1280) (dLag1280, dLag1280)).1
    set acc :=
      (expPosLoop256 (Int.ofNat (u * u)) 480 1 (dLag1280, dLag1280) (dLag1280, dLag1280)).2
    change memLag1280 (s ^ 480 / ((480 : ℕ).factorial : ℝ)) termLast at hterm
    have hterm' := memLag1280_iff.1 hterm
    have hacc' := memLag1280_iff.1 hacc
    obtain ⟨hexp_lo, hexp_hi⟩ := exp_taylor_480_bounds_wide hs0 hs36
    have hacc1_ge : dLag1280 ≤ acc.1 := by
      have hloop_ge : ∀ (rem k : ℕ) (t a : Int × Int), 0 ≤ t.1 → dLag1280 ≤ a.1 →
          dLag1280 ≤ (expPosLoop256 (Int.ofNat (u * u)) rem k t a).2.1 := by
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
      exact hloop_ge 480 1 (dLag1280, dLag1280) (dLag1280, dLag1280) dLag1280_pos_int.le le_rfl
    have hacc1_pos : 0 < acc.1 := dLag1280_pos_int.trans_le hacc1_ge
    set sNum : ℤ := Int.ofNat (u * u)
    set remHi : ℤ := 2 * (-((-termLast.2 * sNum) / Int.ofNat (65536 * 481)))
    have hrem_le : 2 * (s ^ 481 / ((481 : ℕ).factorial : ℝ)) * (dLag1280 : ℝ) ≤ (remHi : ℝ) := by
      have hden_pos : (0 : ℤ) < Int.ofNat (65536 * 481) := by
        simp only [Int.ofNat_eq_natCast]; positivity
      have hsNum_nonneg : (0 : ℝ) ≤ (sNum : ℝ) := by
        dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have ht_hi : (s ^ 480 / ((480 : ℕ).factorial : ℝ)) * (sNum : ℝ) * (dLag1280 : ℝ) ≤
          ((termLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right hterm'.2 hsNum_nonneg
        linarith [mul_right_comm (s ^ 480 / ((480 : ℕ).factorial : ℝ)) (dLag1280 : ℝ) (sNum : ℝ)]
      have hval481 : (s ^ 481 / ((481 : ℕ).factorial : ℝ)) * (dLag1280 : ℝ) *
          ((Int.ofNat (65536 * 481) : ℤ) : ℝ) =
          (s ^ 480 / ((480 : ℕ).factorial : ℝ)) * (sNum : ℝ) * (dLag1280 : ℝ) := by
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
    have hexp_s_hi : Real.exp s * (dLag1280 : ℝ) ≤ (accHi : ℝ) := by
      have h1 : expPartialW 480 s * (dLag1280 : ℝ) ≤ (acc.2 : ℝ) := hacc'.2
      have h2 := mul_le_mul_of_nonneg_right hexp_hi dLag1280_pos.le
      rw [add_mul] at h2
      dsimp only [accHi]; push_cast; linarith
    have hexp_s_lo : (acc.1 : ℝ) ≤ Real.exp s * (dLag1280 : ℝ) :=
      hacc'.1.trans (mul_le_mul_of_nonneg_right hexp_lo dLag1280_pos.le)
    have haccHi_pos : 0 < accHi := by
      have hposR : (0 : ℝ) < (accHi : ℝ) :=
        (mul_pos (Real.exp_pos s) dLag1280_pos).trans_le hexp_s_hi
      exact_mod_cast hposR
    rw [Real.exp_neg, memLag1280_iff]
    refine ⟨ediv_le_of_mul haccHi_pos ?_, le_neg_ediv_neg_of_mul hacc1_pos ?_⟩
    · have hm := mul_le_mul_of_nonneg_left hexp_s_hi
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) dLag1280_pos.le)
      push_cast
      calc ((dLag1280 : ℝ) * dLag1280)
          = (Real.exp s)⁻¹ * (dLag1280 : ℝ) * (Real.exp s * (dLag1280 : ℝ)) := by
            field_simp [(Real.exp_pos s).ne']
        _ ≤ (Real.exp s)⁻¹ * (dLag1280 : ℝ) * (accHi : ℝ) := hm
    · have hm := mul_le_mul_of_nonneg_left hexp_s_lo
        (mul_nonneg (inv_nonneg.2 (Real.exp_pos s).le) dLag1280_pos.le)
      push_cast
      calc (Real.exp s)⁻¹ * (dLag1280 : ℝ) * (acc.1 : ℝ)
          ≤ (Real.exp s)⁻¹ * (dLag1280 : ℝ) * (Real.exp s * (dLag1280 : ℝ)) := hm
        _ = (dLag1280 : ℝ) * dLag1280 := by field_simp [(Real.exp_pos s).ne']

private lemma gamSeriesLoop256_sound_1280 {a u : ℕ} (sNum : ℤ) (hs : sNum = Int.ofNat (u * u)) :
    ∀ (rem k : ℕ) (t s : Int × Int),
      1 ≤ k →
      memLag1280 (gamTermW a (k - 1) ((u : ℝ) / 256)) t →
      memLag1280 (∑ j ∈ range k, gamTermW a j ((u : ℝ) / 256)) s →
      let res := gamSeriesLoop256 sNum a rem k t s
      memLag1280 (gamTermW a (k - 1 + rem) ((u : ℝ) / 256)) res.1 ∧
        memLag1280 (∑ j ∈ range (k + rem), gamTermW a j ((u : ℝ) / 256)) res.2
  | 0, k, t, s, _, ht, hsAcc => by
    simp only [gamSeriesLoop256, add_zero]; exact ⟨ht, hsAcc⟩
  | rem + 1, k, t, s, hk1, ht, hsAcc => by
    simp only [gamSeriesLoop256]
    set r : ℝ := (u : ℝ) / 256
    have hden_pos : (0 : ℤ) < Int.ofNat (32768 * (a + 2 + 2 * k)) := by
      simp only [Int.ofNat_eq_natCast]; positivity
    have hmul : memLag1280 (gamTermW a (k - 1) r * (sNum : ℝ)) (t.1 * sNum, t.2 * sNum) := by
      have hm := ivMulIntL_sound_1280 ht sNum
      have hs0 : 0 ≤ sNum := by rw [hs]; simp only [Int.ofNat_eq_natCast]; positivity
      simpa [ivMulIntL, hs0] using hm
    have hdiv := ivDivPosL_sound_1280 hmul hden_pos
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
    have hsAcc' : memLag1280 (∑ j ∈ range (k + 1), gamTermW a j r)
        (ivAddL s (ivDivPosL (t.1 * sNum, t.2 * sNum) (Int.ofNat (32768 * (a + 2 + 2 * k))))) := by
      rw [sum_range_succ]; exact ivAddL_sound_1280 hsAcc hdiv
    have ih := gamSeriesLoop256_sound_1280 sNum hs rem (k + 1) _ _ (by omega)
      (by simpa using hdiv) hsAcc'
    simpa [show k + (rem + 1) = k + 1 + rem by omega,
      show k - 1 + (rem + 1) = k + rem by omega] using ih

private lemma f0AndBdy0_256_1280_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (a : ℕ) {i : ℕ} (hi : i < uArr.size) :
    let res := f0AndBdy0_256 uArr (expNegArr256_1280 uArr) a i
    memLag1280 (F0Val a ((uArr.getD i 0 : ℝ) / 256)) res.1 ∧
      memLag1280 (bdyVal a 0 ((uArr.getD i 0 : ℝ) / 256)) res.2 := by
  dsimp only
  unfold f0AndBdy0_256
  set u := uArr.getD i 0
  have hu1536 : u ≤ 1536 := dyadEdges256_le_1536 hu hi
  rcases Nat.eq_zero_or_pos u with h0 | hu_pos
  · rw [h0]; simp [F0Val, bdyVal, rTilde, memLag1280_iff, zero_pow (by omega : a + 2 ≠ 0)]
  · have hub : (u == 0) = false := beq_false_of_ne hu_pos.ne'
    dsimp only
    change memLag1280 (F0Val a ((u : ℝ) / 256))
        (if (u == 0) = true then ((0, 0), (0, 0)) else _).1 ∧
      memLag1280 (bdyVal a 0 ((u : ℝ) / 256)) (if (u == 0) = true then ((0, 0), (0, 0)) else _).2
    rw [hub, ite_eq_right Bool.false_ne_true]; dsimp only
    set r : ℝ := (u : ℝ) / 256
    have hr0 : 0 ≤ r := by dsimp only [r]; positivity
    have hr6 : r ≤ 6 := by
      dsimp only [r]
      have huR : (u : ℝ) ≤ 1536 := by exact_mod_cast hu1536
      linarith
    have hexp : memLag1280 (Real.exp (-r ^ 2)) ((expNegArr256_1280 uArr).getD i (0, 0)) := by
      unfold expNegArr256_1280
      rw [array_ofFn_getD _ i (0, 0) hi]
      exact expNegU256_1280_sound hu1536
    set rPowNum : ℤ := Int.ofNat (u ^ (a + 2))
    set rPowDen : ℤ := (2 : ℤ) ^ (8 * (a + 2))
    set e := (expNegArr256_1280 uArr).getD i (0, 0)
    set pref := ivDivPosL (e.1 * rPowNum, e.2 * rPowNum) rPowDen
    have hpref : memLag1280 (bdyVal a 0 r) pref := by
      have hm := ivMulIntL_sound_1280 hexp rPowNum
      have hn0 : 0 ≤ rPowNum := by
        dsimp only [rPowNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have hm' : memLag1280 (Real.exp (-r ^ 2) * (rPowNum : ℝ)) (e.1 * rPowNum, e.2 * rPowNum) := by
        simpa [ivMulIntL, hn0] using hm
      have hd_pos : 0 < rPowDen := by dsimp only [rPowDen]; positivity
      have hdiv := ivDivPosL_sound_1280 hm' hd_pos
      have hbdy_eq : Real.exp (-r ^ 2) * (rPowNum : ℝ) / (rPowDen : ℝ) = bdyVal a 0 r := by
        have hrpow : r ^ (a + 2) = (rPowNum : ℝ) / (rPowDen : ℝ) := by
          dsimp only [r, rPowNum, rPowDen]
          push_cast [Int.ofNat_eq_natCast]
          rw [div_pow, show (256 : ℝ) = 2 ^ 8 by norm_num, ← pow_mul]
        unfold bdyVal rTilde
        simp only [eval_one, mul_one, hrpow]; ring
      rwa [hbdy_eq] at hdiv
    set t0 := ivDivPosL (pref.1 * 2, pref.2 * 2) (Int.ofNat (a + 2))
    have ht0 : memLag1280 (gamTermW a 0 r) t0 := by
      have hm := ivMulIntL_sound_1280 hpref 2
      have hm' : memLag1280 (bdyVal a 0 r * 2) (pref.1 * 2, pref.2 * 2) := by
        simpa [ivMulIntL] using hm
      have hdiv := ivDivPosL_sound_1280 hm'
        (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (a + 2))
      have heq : bdyVal a 0 r * 2 / ((Int.ofNat (a + 2) : ℤ) : ℝ) = gamTermW a 0 r := by
        unfold bdyVal gamTermW gamCoeffW rTilde
        simp only [eval_one, mul_one, mul_zero, add_zero]
        push_cast [Int.ofNat_eq_natCast]; ring
      rwa [heq] at hdiv
    have hs0 : memLag1280 (∑ j ∈ range 1, gamTermW a j r) t0 := by simpa using ht0
    set sNum : ℤ := Int.ofNat (u * u)
    obtain ⟨htLast, hsAcc⟩ := gamSeriesLoop256_sound_1280 (a := a) (u := u) sNum rfl 480 1 t0 t0
      le_rfl ht0 hs0
    change memLag1280 (gamTermW a 480 r) (gamSeriesLoop256 sNum a 480 1 t0 t0).1 at htLast
    change memLag1280 (∑ j ∈ range 481, gamTermW a j r)
      (gamSeriesLoop256 sNum a 480 1 t0 t0).2 at hsAcc
    generalize gamSeriesLoop256 sNum a 480 1 t0 t0 = gs at htLast hsAcc ⊢
    rcases gs with ⟨tLast, sAcc⟩
    dsimp only at htLast hsAcc ⊢
    have htLast' := memLag1280_iff.1 htLast
    have hsAcc' := memLag1280_iff.1 hsAcc
    obtain ⟨hF_lo, hF_hi⟩ := F0Val_series_480_bounds_wide a hr0 hr6
    set rem : ℤ := 2 * (-((-tLast.2 * sNum) / Int.ofNat (32768 * (a + 2 + 2 * 481))))
    have hrem : 2 * gamTermW a 481 r * (dLag1280 : ℝ) ≤ (rem : ℝ) := by
      have hden_pos : (0 : ℤ) < Int.ofNat (32768 * (a + 2 + 2 * 481)) := by
        simp only [Int.ofNat_eq_natCast]; positivity
      have hs_nonneg : (0 : ℝ) ≤ (sNum : ℝ) := by
        dsimp only [sNum]; simp only [Int.ofNat_eq_natCast]; positivity
      have ht_hi : gamTermW a 480 r * (sNum : ℝ) * (dLag1280 : ℝ) ≤ ((tLast.2 * sNum : ℤ) : ℝ) := by
        push_cast
        have := mul_le_mul_of_nonneg_right htLast'.2 hs_nonneg
        linarith [show gamTermW a 480 r * (dLag1280 : ℝ) * (sNum : ℝ) =
          gamTermW a 480 r * (sNum : ℝ) * (dLag1280 : ℝ) by ring]
      have hval481 : gamTermW a 481 r * (dLag1280 : ℝ) *
          ((Int.ofNat (32768 * (a + 2 + 2 * 481)) : ℤ) : ℝ) =
          gamTermW a 480 r * (sNum : ℝ) * (dLag1280 : ℝ) := by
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
    refine ⟨memLag1280_iff.2
      ⟨hsAcc'.1.trans (mul_le_mul_of_nonneg_right hF_lo dLag1280_pos.le), ?_⟩, hpref⟩
    have h2 := mul_le_mul_of_nonneg_right hF_hi dLag1280_pos.le
    rw [add_mul] at h2; push_cast; linarith [hsAcc'.2]

private lemma lagRecLoop256_1280_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true) (a : ℕ) :
    let nBins := uArr.size - 1
    ∀ (rem n : ℕ) (jc bdym1 bdy0 : Array (Int × Int)) (acc : Array (Array (Int × Int))),
      acc.size = n + 1 →
      (∀ k ≤ n, ∀ i < nBins, memLag1280 (dyadLagInt uArr a k i) ((acc.getD k #[]).getD i (0, 0))) →
      (∀ i < nBins, memLag1280 (dyadLagInt uArr a n i) (jc.getD i (0, 0))) →
      (∀ i < uArr.size,
        memLag1280 (if n = 0 then 0 else bdyVal a (n - 1) ((uArr.getD i 0 : ℝ) / 256))
          (bdym1.getD i (0, 0))) →
      (∀ i < uArr.size, memLag1280 (bdyVal a n ((uArr.getD i 0 : ℝ) / 256)) (bdy0.getD i (0, 0))) →
      let out := lagRecLoop256 uArr a rem n jc bdym1 bdy0 acc
      out.size = n + 1 + rem ∧
        ∀ k ≤ n + rem, ∀ i < nBins,
          memLag1280 (dyadLagInt uArr a k i) ((out.getD k #[]).getD i (0, 0))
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
    have hjn : ∀ i < nBins, memLag1280 (dyadLagInt uArr a (n + 1) i) (jn.getD i (0, 0)) := by
      intro i hi
      rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
      have ht1 := ivMulIntL_sound_1280 (hjc i hi) (-(Int.ofNat (2 * n + a)))
      have ht2 := ivMulIntL_sound_1280
        (ivSubL_sound_1280 (hb0 (i + 1) (by omega)) (hb0 i (by omega))) (-2)
      have hdiv := ivDivPosL_sound_1280 (ivAddL_sound_1280 ht1 ht2)
        (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (2 * (n + 1)))
      rw [dyadLagInt_succ]
      convert hdiv using 2 <;> (push_cast [Int.ofNat_eq_natCast]; ring)
    have hbNext : ∀ i < uArr.size, memLag1280 (bdyVal a (n + 1) ((uArr.getD i 0 : ℝ) / 256))
        (bdyNext.getD i (0, 0)) := by
      intro i hi
      rw [array_ofFn_getD _ i (0, 0) hi]; dsimp only
      set u := uArr.getD i 0
      rw [bdyVal_succ_256 a n u]
      rcases Nat.eq_zero_or_pos u with hu0 | hu_pos
      · rw [hu0]; simp [memLag1280_iff]
      · rw [ite_eq_right hu_pos.ne', show (u == 0) = false from beq_false_of_ne hu_pos.ne',
          ite_eq_right Bool.false_ne_true]
        set numS : ℤ := Int.ofNat (u * u) - Int.ofNat (65536 * (2 * n + 1 + a))
        have hp1 := ivDivPosL_sound_1280 (ivMulIntL_sound_1280 (hb0 i hi) numS)
          (by norm_num : (0 : ℤ) < 65536)
        have hp2 := ivMulIntL_sound_1280 (hbm1 i hi) (-(Int.ofNat (n + a)))
        have hdiv := ivDivPosL_sound_1280 (ivAddL_sound_1280 hp1 hp2)
          (by simp only [Int.ofNat_eq_natCast]; positivity : (0 : ℤ) < Int.ofNat (n + 1))
        dsimp only [numS] at hdiv
        convert hdiv using 2 <;> (push_cast [Int.ofNat_eq_natCast]; ring)
    have hacc_push : ∀ k ≤ n + 1, ∀ i < nBins,
        memLag1280 (dyadLagInt uArr a k i) (((acc.push jn).getD k #[]).getD i (0, 0)) := by
      intro k hk i hi
      rcases Nat.of_le_succ hk with hle | rfl
      · rw [array_push_getD_lt_wide acc jn #[] (by omega)]; exact hacc k hle i hi
      · rw [array_push_getD_eq_wide acc jn #[] hsize]; exact hjn i hi
    have ih := lagRecLoop256_1280_sound hu a rem (n + 1) jn bdy0 bdyNext (acc.push jn)
      (by simp [hsize]) hacc_push hjn
      (fun i hi => by simp only [Nat.add_eq_zero_iff, one_ne_zero, and_false, ↓reduceIte,
        Nat.add_sub_cancel]; exact hb0 i hi)
      hbNext
    simpa [show n + 1 + rem = n + (rem + 1) by omega,
      show n + 1 + 1 + rem = n + 1 + (rem + 1) by omega] using ih

private theorem lagTableDyad256_1280_sound {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    {aMax kMax a n i : ℕ} (ha : a ≤ aMax) (hn : n ≤ kMax) (hi : i < uArr.size - 1) :
    memLag1280 (dyadLagInt uArr a n i)
      ((((lagTableDyad256_1280 uArr aMax kMax).getD a #[]).getD n #[]).getD i (0, 0)) := by
  unfold lagTableDyad256_1280
  rw [array_ofFn_getD _ a #[] (by omega)]; dsimp only
  set nPts := uArr.size
  set nBins := nPts - 1
  set fb := Array.ofFn fun (iIdx : Fin nPts) =>
    f0AndBdy0_256 uArr (expNegArr256_1280 uArr) a iIdx.val
  set j0 := Array.ofFn fun (iIdx : Fin nBins) =>
    ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
  set bdy0 := Array.ofFn fun (iIdx : Fin nPts) => (fb.getD iIdx.val ((0, 0), (0, 0))).2
  set bdym1 := Array.replicate nPts ((0 : ℤ), (0 : ℤ))
  have hfb : ∀ m < nPts,
      memLag1280 (F0Val a ((uArr.getD m 0 : ℝ) / 256)) (fb.getD m ((0, 0), (0, 0))).1 ∧
        memLag1280 (bdyVal a 0 ((uArr.getD m 0 : ℝ) / 256)) (fb.getD m ((0, 0), (0, 0))).2 := by
    intro m hm
    rw [array_ofFn_getD _ m ((0, 0), (0, 0)) hm]
    exact f0AndBdy0_256_1280_sound hu a hm
  have hj0 : ∀ m < nBins, memLag1280 (dyadLagInt uArr a 0 m) (j0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm, dyadLagInt_zero]
    exact ivSubL_sound_1280 (hfb (m + 1) (by omega)).1 (hfb m (by omega)).1
  have hb0 : ∀ m < nPts,
      memLag1280 (bdyVal a 0 ((uArr.getD m 0 : ℝ) / 256)) (bdy0.getD m (0, 0)) := by
    intro m hm
    rw [array_ofFn_getD _ m (0, 0) hm]
    exact (hfb m hm).2
  have hbm1 : ∀ m < nPts, memLag1280 (0 : ℝ) (bdym1.getD m (0, 0)) := by
    intro m hm
    rw [array_getD_lt_cayley bdym1 m (0, 0) (by simp [bdym1, hm])]
    simp [bdym1, memLag1280_iff]
  have hacc0 : ∀ k ≤ 0, ∀ m < nBins,
      memLag1280 (dyadLagInt uArr a k m) ((#[j0].getD k #[]).getD m (0, 0)) := by
    intro k hk m hm; obtain rfl := Nat.le_zero.1 hk; exact hj0 m hm
  have hout := lagRecLoop256_1280_sound hu a kMax 0 j0 bdym1 bdy0 #[j0] rfl hacc0 hj0
    (fun m hm => by simpa using hbm1 m hm) hb0
  exact hout.2 n (by omega) i hi

section
attribute [local irreducible] Array.ofFn sumInt maxAbsInt

set_option maxHeartbeats 800000 in
private theorem modeOverlapsWideK_sound {u1 u2 : Array ℕ} {kMax nModes mCenter aMax bLag : ℕ}
    (hbLag : bLag ≤ 1280)
    {shLag shDot : ℤ} (hshLag : shLag = (2 : ℤ) ^ (1280 - bLag)) (hshDot : 0 < shDot)
    {tbl1 tbl2 : Array (Array (Array (Int × Int)))}
    (htbl1 : ∀ a ≤ aMax, ∀ n ≤ kMax, ∀ i < u1.size - 1,
      memLag1280 (dyadLagInt u1 a n i) (((tbl1.getD a #[]).getD n #[]).getD i (0, 0)))
    (htbl2 : ∀ a ≤ aMax, ∀ n ≤ kMax, ∀ j < u2.size - 1,
      memLag1280 (dyadLagInt u2 a n j) (((tbl2.getD a #[]).getD n #[]).getD j (0, 0)))
    (creArr cimArr : Array Int)
    {ov : Array (Array (Array ((Int × Int) × (Int × Int))))}
    (hcomp : modeOverlapsWideK kMax nModes mCenter (u1.size - 1) (u2.size - 1) aMax shLag shDot
      creArr cimArr tbl1 tbl2 = (true, ov))
    {idxM : ℕ} (hM : idxM < nModes)
    (haMax : ((idxM : ℤ) - (mCenter : ℤ)).natAbs ≤ aMax ∧
      (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs ≤ aMax) :
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    k0 ≤ kMax →
    ∀ n1 ≤ kMax - k0, ∀ n2 ≤ kMax - k0 - n1,
      let p := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
      let scale : ℝ := (2 : ℝ) ^ (2 * bLag + 24) / (shDot : ℝ)
      (p.1.1 : ℝ) ≤ (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * scale ∧
        (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re * scale ≤ (p.1.2 : ℝ) ∧
        (p.2.1 : ℝ) ≤ (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * scale ∧
        (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im * scale ≤ (p.2.2 : ℝ) := by
  dsimp only
  set n1B := u1.size - 1
  set n2B := u2.size - 1
  have hok_both :
      (modeOverlapsWideK kMax nModes mCenter n1B n2B aMax shLag shDot creArr cimArr tbl1 tbl2).1 =
        true := congrArg Prod.fst hcomp
  have hov :
      (modeOverlapsWideK kMax nModes mCenter n1B n2B aMax shLag shDot creArr cimArr tbl1 tbl2).2 =
        ov := congrArg Prod.snd hcomp
  unfold modeOverlapsWideK at hok_both hov
  dsimp only at hok_both hov
  simp only [Bool.and_eq_true] at hok_both
  obtain ⟨hok1, hok2⟩ := hok_both
  have hextract_sound : ∀ (nB : ℕ) (uA : Array ℕ) (tbl : Array (Array (Array (Int × Int))))
      (htbl : ∀ a ≤ aMax, ∀ n ≤ kMax, ∀ i < nB,
        memLag1280 (dyadLagInt uA a n i) (((tbl.getD a #[]).getD n #[]).getD i (0, 0)))
      (hok : (extractMidTableK kMax nB aMax shLag tbl).1 = true),
      ∀ a ≤ aMax, ∀ n < kMax + 1,
        (∀ i < nB, |dyadLagInt uA a n i * (2 : ℝ) ^ bLag -
          ((((extractMidTableK kMax nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).1.getD i 0 :
            ℝ)| ≤ 1) ∧
        (((extractMidTableK kMax nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).2 =
          sumInt nB fun i => Int.ofNat
            ((((extractMidTableK kMax nB aMax shLag tbl).2.getD a #[]).getD n (#[], 0)).1.getD
              i 0).natAbs := by
    intro nB uA tbl htbl hok a ha n hn
    unfold extractMidTableK at hok ⊢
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
    exact toMid_sound_lag1280 hbLag hshLag (htbl a ha n (by omega) i hi) hi_ok
  set mids1 := (extractMidTableK kMax n1B aMax shLag tbl1).2
  set mids2 := (extractMidTableK kMax n2B aMax shLag tbl2).2
  set mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  set a := mSigned.natAbs
  set b := (1 - mSigned).natAbs
  set k0 := (a + b - 1) / 2
  intro hk0_le n1 hn1 n2 hn2
  have hn1_lt : n1 < kMax + 1 := by omega
  have hn2_lt : n2 < kMax + 1 := by omega
  obtain ⟨hm1_err, hm1_s⟩ := hextract_sound n1B u1 tbl1 htbl1 hok1 a haMax.1 n1 hn1_lt
  obtain ⟨hm2_err, hm2_s⟩ := hextract_sound n2B u2 tbl2 htbl2 hok2 b haMax.2 n2 hn2_lt
  rw [← hov, array_ofFn_getD _ idxM #[] hM]
  dsimp only
  simp only [Int.ofNat_eq_natCast, show (idxM : ℤ) - (mCenter : ℤ) = mSigned from rfl,
    show mSigned.natAbs = a from rfl, show (1 - mSigned).natAbs = b from rfl]
  rw [ite_eq_right (show ¬kMax < k0 by omega)]
  rw [array_ofFn_getD _ n1 #[] (show n1 < kMax - k0 + 1 by omega),
    array_ofFn_getD _ n2 ((0, 0), (0, 0)) (show n2 < kMax - k0 + 1 - n1 by omega)]
  dsimp only
  set ma := ((mids1.getD a #[]).getD n1 (#[], 0)).1
  set mb := ((mids2.getD b #[]).getD n2 (#[], 0)).1
  have hpre_eq : ∀ arr : Array Int,
      (sumInt n2B fun j =>
        mulSkipZero (((Array.ofFn fun (n1Idx : Fin (kMax - k0 + 1)) =>
          let ma0 := ((mids1.getD a #[]).getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2B) =>
            sumInt n1B fun i =>
              mulSkipZero (getWideCoeff (n1B * n2B) arr idxM (n2B * i + jIdx.val))
                (ma0.getD i 0)).getD n1 #[]).getD j 0)
          (mb.getD j 0)) =
      sumInt n2B fun j =>
        mulSkipZero (sumInt n1B fun i =>
          mulSkipZero (getWideCoeff (n1B * n2B) arr idxM (n2B * i + j)) (ma.getD i 0))
          (mb.getD j 0) := by
    intro arr
    apply sumInt_congr_lt_wide
    intro j hj
    rw [array_ofFn_getD _ n1 #[] (show n1 < kMax - k0 + 1 by omega), array_ofFn_getD _ j 0 hj]
  erw [hpre_eq creArr, hpre_eq cimArr]
  have hover_re : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re *
        (2 : ℝ) ^ (2 * bLag + 24) =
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
  have hover_im : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im *
        (2 : ℝ) ^ (2 * bLag + 24) =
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
      (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).re *
        (2 : ℝ) ^ (2 * bLag + 24) := by field_simp
  have hsc_im : (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im *
      ((2 : ℝ) ^ (2 * bLag + 24) / (shDot : ℝ)) * (shDot : ℝ) =
      (wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2).im *
        (2 : ℝ) ^ (2 * bLag + 24) := by field_simp
  have interval {x y : ℝ} {c r : ℤ} (hscale : y * (shDot : ℝ) = x)
      (h : -(r : ℝ) ≤ x - (c : ℝ) ∧ x - (c : ℝ) ≤ (r : ℝ)) :
      (((ivDivPosL (c - r, c + r) shDot).1 : ℤ) : ℝ) ≤ y ∧
        y ≤ (((ivDivPosL (c - r, c + r) shDot).2 : ℤ) : ℝ) :=
    ⟨ediv_le_of_mul hshDot (by rw [hscale, Int.cast_sub]; linarith only [h.1]),
      le_neg_ediv_neg_of_mul hshDot (by rw [hscale, Int.cast_add]; linarith only [h.2])⟩
  have hre := interval hsc_re herr_re
  have him := interval hsc_im herr_im
  exact ⟨hre.1, hre.2, him.1, him.2⟩

end

private lemma bStepRow_sound_1280 {c0N c1N denM : ℤ} (hden : 0 < denM)
    {d : ℕ} {prev : Array (Int × Int)} (hsz : prev.size = d + 1)
    {f : ℕ → ℝ} (hf0 : ∀ j, d < j → f j = 0)
    (hprev : ∀ j ≤ d, memLag1280 (f j) (prev.getD j (0, 0))) :
    let nxt := bStepRow c0N c1N denM prev
    nxt.size = d + 2 ∧
      ∀ j ≤ d + 1,
        memLag1280 (((c0N : ℝ) / (denM : ℝ)) * (if j = 0 then 0 else f (j - 1)) +
          ((c1N : ℝ) / (denM : ℝ)) * f j) (nxt.getD j (0, 0)) := by
  dsimp only
  have hsz_out : (bStepRow c0N c1N denM prev).size = d + 2 := by simp [bStepRow, hsz]
  refine ⟨hsz_out, fun j hj => ?_⟩
  unfold bStepRow
  rw [array_ofFn_getD _ j (0, 0) (by omega)]
  dsimp only
  simp only [hsz, Nat.add_sub_cancel]
  have ht0 : memLag1280 ((if j = 0 then 0 else f (j - 1)) * (c0N : ℝ))
      (if j == 0 then (0, 0) else ivMulIntL (prev.getD (j - 1) (0, 0)) c0N) := by
    rcases Nat.eq_zero_or_pos j with rfl | hj_pos
    · simp [memLag1280_iff]
    · rw [ite_eq_right hj_pos.ne', show (j == 0) = false from beq_false_of_ne hj_pos.ne',
        ite_eq_right Bool.false_ne_true]
      exact ivMulIntL_sound_1280 (hprev (j - 1) (by omega)) c0N
  have ht1 : memLag1280 (f j * (c1N : ℝ))
      (if d < j then (0, 0) else ivMulIntL (prev.getD j (0, 0)) c1N) := by
    by_cases hgt : d < j
    · rw [ite_eq_left hgt, hf0 j hgt]; simp [memLag1280_iff]
    · rw [ite_eq_right hgt]; exact ivMulIntL_sound_1280 (hprev j (by omega)) c1N
  have hdiv := ivDivPosL_sound_1280 (ivAddL_sound_1280 ht0 ht1) hden
  have hdenR : (denM : ℝ) ≠ 0 := by exact_mod_cast hden.ne'
  convert hdiv using 1
  field_simp

private lemma bRowsLoop_sound_1280 {c0N c1N denM : ℤ} (hden : 0 < denM)
    (F : ℕ → ℕ → ℝ) (d0 : ℕ)
    (hF_gt : ∀ s j, d0 + s < j → F s j = 0)
    (hF_step : ∀ s j, j ≤ d0 + s + 1 →
      F (s + 1) j = ((c0N : ℝ) / (denM : ℝ)) * (if j = 0 then 0 else F s (j - 1)) +
        ((c1N : ℝ) / (denM : ℝ)) * F s j) :
    ∀ (rem s : ℕ) (cur : Array (Int × Int)) (acc : Array (Array (Int × Int))),
      acc.size = s + 1 →
      cur.size = d0 + s + 1 →
      (∀ t ≤ s, ∀ j ≤ d0 + t, memLag1280 (F t j) ((acc.getD t #[]).getD j (0, 0))) →
      (∀ j ≤ d0 + s, memLag1280 (F s j) (cur.getD j (0, 0))) →
      let out := bRowsLoop c0N c1N denM rem cur acc
      out.size = s + 1 + rem ∧
        ∀ t ≤ s + rem, ∀ j ≤ d0 + t, memLag1280 (F t j) ((out.getD t #[]).getD j (0, 0))
  | 0, s, _, acc, hsa, _, hacc, _ => by
    simp only [bRowsLoop, add_zero]; exact ⟨hsa, hacc⟩
  | rem + 1, s, cur, acc, hsa, hcur_sz, hacc, hcur => by
    simp only [bRowsLoop]
    obtain ⟨hnxt_sz, hnxt0⟩ := bStepRow_sound_1280 hden hcur_sz (hF_gt s) hcur
    have hnxt : ∀ j ≤ d0 + (s + 1),
        memLag1280 (F (s + 1) j) ((bStepRow c0N c1N denM cur).getD j (0, 0)) := by
      intro j hj
      rw [hF_step s j (by omega)]
      exact hnxt0 j (by omega)
    have hacc' : ∀ t ≤ s + 1, ∀ j ≤ d0 + t,
        memLag1280 (F t j) (((acc.push (bStepRow c0N c1N denM cur)).getD t #[]).getD j (0, 0)) := by
      intro t ht j hj
      rcases Nat.of_le_succ ht with hle | rfl
      · rw [array_push_getD_lt_wide acc _ #[] (by omega)]; exact hacc t hle j hj
      · rw [array_push_getD_eq_wide acc _ #[] hsa]; exact hnxt j hj
    have ih := bRowsLoop_sound_1280 hden F d0 hF_gt hF_step rem (s + 1) _ _
      (by simp [hsa]) (by omega) hacc' hnxt
    simpa [show s + 1 + rem = s + (rem + 1) by omega,
      show s + 1 + 1 + rem = s + 1 + (rem + 1) by omega] using ih

private theorem bTable1280K_sound {kMax : ℕ} {u0N u1N v0N v1N denM : ℤ} (hden : 0 < denM)
    {b a j : ℕ} (hb : b ≤ (2 * kMax + 1) / 3) (ha : a ≤ kMax + 1 - b) (hj : j ≤ a + b) :
    memLag1280 (bCoeff ((u0N : ℝ) / denM) ((u1N : ℝ) / denM) ((v0N : ℝ) / denM)
      ((v1N : ℝ) / denM) a b j)
      ((((bTable1280K kMax u0N u1N v0N v1N denM).getD b #[]).getD a #[]).getD j (0, 0)) := by
  set mw := (2 * kMax + 1) / 3
  set u0 := (u0N : ℝ) / denM; set u1 := (u1N : ℝ) / denM
  set v0 := (v0N : ℝ) / denM; set v1 := (v1N : ℝ) / denM
  have hrow0s := bRowsLoop_sound_1280 (c0N := v0N) (c1N := v1N) hden
    (fun s k => bCoeff u0 u1 v0 v1 0 s k) 0
    (fun s k hk => bCoeff_eq_zero_of_gt u0 u1 v0 v1 0 s k (by omega))
    (fun _ k _ => by simp only [bCoeff, v0, v1])
    mw 0 #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]] rfl rfl
    (fun t ht k hk => by
      obtain rfl := Nat.le_zero.1 ht; obtain rfl := Nat.le_zero.1 hk
      simp [bCoeff, memLag1280_iff])
    (fun k hk => by obtain rfl := Nat.le_zero.1 hk; simp [bCoeff, memLag1280_iff])
  have hb_sz_loop : ∀ rem s (cur : Array (Int × Int)) (acc : Array (Array (Int × Int))),
      acc.size = s + 1 → cur.size = s + 1 →
      (∀ t ≤ s, (acc.getD t #[]).size = t + 1) →
      ∀ t ≤ s + rem, ((bRowsLoop v0N v1N denM rem cur acc).getD t #[]).size = t + 1 := by
    intro rem; induction rem with
    | zero => intro s _ acc _ _ hacc t ht; exact hacc t ht
    | succ rem ih =>
      intro s cur acc hsa hcs hacc t ht
      simp only [bRowsLoop]
      have hnxt : (bStepRow v0N v1N denM cur).size = s + 2 := by simp [bStepRow, hcs]
      refine ih (s + 1) _ _ (by simp [hsa]) hnxt (fun r hr => ?_) t (by omega)
      rcases Nat.of_le_succ hr with hle | rfl
      · rw [array_push_getD_lt_wide acc _ #[] (by omega)]; exact hacc r hle
      · rw [array_push_getD_eq_wide acc _ #[] hsa]; exact hnxt
  have hbase_sz :
      ((bRowsLoop v0N v1N denM mw #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]]).getD
        b #[]).size = b + 1 :=
    hb_sz_loop mw 0 #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]] rfl rfl
      (fun t ht => by obtain rfl := Nat.le_zero.1 ht; rfl) b (by omega)
  have hbase_mem : ∀ k ≤ b, memLag1280 (bCoeff u0 u1 v0 v1 0 b k)
      (((bRowsLoop v0N v1N denM mw #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]]).getD
        b #[]).getD k (0, 0)) :=
    fun k hk => hrow0s.2 b (by omega) k (by omega)
  unfold bTable1280K
  dsimp only
  change memLag1280 _
    ((((Array.ofFn fun (bIdx : Fin (mw + 1)) =>
      let b0 := bIdx.val
      let base := (bRowsLoop v0N v1N denM mw #[(dLag1280, dLag1280)]
        #[#[(dLag1280, dLag1280)]]).getD b0 #[]
      bRowsLoop u0N u1N denM (kMax + 1 - b0) base #[base]).getD b #[]).getD a #[]).getD j (0, 0))
  generalize bRowsLoop v0N v1N denM mw #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]] = r0s
    at hbase_sz hbase_mem ⊢
  rw [array_ofFn_getD _ b #[] (by omega)]
  dsimp only
  have ha_loop := bRowsLoop_sound_1280 (c0N := u0N) (c1N := u1N) hden
    (fun s k => bCoeff u0 u1 v0 v1 s b k) b
    (fun s k hk => bCoeff_eq_zero_of_gt u0 u1 v0 v1 s b k (by omega))
    (fun _ k _ => by simp only [bCoeff, u0, u1])
    (kMax + 1 - b) 0 (r0s.getD b #[]) #[r0s.getD b #[]] rfl (by omega)
    (fun t ht k hk => by obtain rfl := Nat.le_zero.1 ht; exact hbase_mem k (by omega))
    (fun k hk => hbase_mem k (by omega))
  exact ha_loop.2 a (by omega) j (by omega)

private lemma extractBMids1280K_sound {kMax : ℕ} {u0N u1N v0N v1N denM : ℤ} (hden : 0 < denM)
    {m640 m528 : MidTable}
    (hext : extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM) = (true, m640, m528))
    {b a : ℕ} (hb : b ≤ (2 * kMax + 1) / 3) (ha : a ≤ kMax + 1 - b) :
    let u0 := (u0N : ℝ) / denM; let u1 := (u1N : ℝ) / denM
    let v0 := (v0N : ℝ) / denM; let v1 := (v1N : ℝ) / denM
    let p640 := (m640.getD b #[]).getD a (#[], 0)
    let p528 := (m528.getD b #[]).getD a (#[], 0)
    (∀ j ≤ a + b, |bCoeff u0 u1 v0 v1 a b j * (2 : ℝ) ^ 640 - ((p640.1.getD j 0 : ℤ) : ℝ)| ≤ 1) ∧
      p640.2 = (sumInt (a + b + 1) fun j => Int.ofNat (p640.1.getD j 0).natAbs) ∧
      (∀ j ≤ a + b, |bCoeff u0 u1 v0 v1 a b j * (2 : ℝ) ^ 528 - ((p528.1.getD j 0 : ℤ) : ℝ)| ≤ 1) ∧
      p528.2 = (sumInt (a + b + 1) fun j => Int.ofNat (p528.1.getD j 0).natAbs) := by
  dsimp only
  have hbt : ∀ {j : ℕ}, j ≤ a + b →
      memLag1280 (bCoeff ((u0N : ℝ) / denM) ((u1N : ℝ) / denM) ((v0N : ℝ) / denM)
        ((v1N : ℝ) / denM) a b j)
        ((((bTable1280K kMax u0N u1N v0N v1N denM).getD b #[]).getD a #[]).getD j (0, 0)) :=
    fun hj => bTable1280K_sound hden hb ha hj
  generalize bTable1280K kMax u0N u1N v0N v1N denM = bt at hext hbt
  unfold extractBMids1280K at hext
  simp only [Prod.mk.injEq] at hext
  obtain ⟨hok, hm1, hm2⟩ := hext
  rw [Bool.and_eq_true] at hok
  obtain ⟨hokHi, hokLo⟩ := hok
  rw [← hm1, ← hm2]
  have h1a := (List.all_eq_true.1 hokHi) b (List.mem_range.2 (by omega))
  have h1 := (List.all_eq_true.1 h1a) a (List.mem_range.2 (by omega))
  rw [array_ofFn_getD _ b #[] (by omega)] at h1; dsimp only at h1
  rw [array_ofFn_getD _ a (false, #[], 0) (by omega)] at h1; dsimp only at h1
  have h2a := (List.all_eq_true.1 hokLo) b (List.mem_range.2 (by omega))
  have h2 := (List.all_eq_true.1 h2a) a (List.mem_range.2 (by omega))
  rw [array_ofFn_getD _ b #[] (by omega)] at h2; dsimp only at h2
  rw [array_ofFn_getD _ a (false, #[], 0) (by omega)] at h2; dsimp only at h2
  rw [array_ofFn_getD _ b #[] (by omega)]; dsimp only
  rw [array_ofFn_getD _ a (#[], 0) (by omega)]; dsimp only
  rw [array_ofFn_getD _ b #[] (by omega)]; dsimp only
  rw [array_ofFn_getD _ a (false, #[], 0) (by omega)]; dsimp only
  rw [array_ofFn_getD _ b #[] (by omega)]; dsimp only
  rw [array_ofFn_getD _ a (#[], 0) (by omega)]; dsimp only
  rw [array_ofFn_getD _ b #[] (by omega)]; dsimp only
  rw [array_ofFn_getD _ a (false, #[], 0) (by omega)]; dsimp only
  refine ⟨fun j hj => ?_, rfl, fun j hj => ?_, rfl⟩
  · have hj_ok := (List.all_eq_true.1 h1) j (List.mem_range.2 (by omega))
    rw [array_ofFn_getD _ j (false, 0) (by omega)] at hj_ok
    rw [array_ofFn_getD _ j 0 (by omega), array_ofFn_getD _ j (false, 0) (by omega)]
    exact toMid_sound_lag1280 (bOut := 640) (by omega) (by unfold sh640_k; rfl) (hbt hj) hj_ok
  · have hj_ok := (List.all_eq_true.1 h2) j (List.mem_range.2 (by omega))
    rw [array_ofFn_getD _ j (false, 0) (by omega)] at hj_ok
    rw [array_ofFn_getD _ j 0 (by omega), array_ofFn_getD _ j (false, 0) (by omega)]
    exact toMid_sound_lag1280 (bOut := 528) (by omega) (by unfold sh752_k; rfl) (hbt hj) hj_ok

private lemma flatIdx_ofFn_props_k (kMax : ℕ)
    {entryFn : (m : Fin ((2 * kMax + 1) / 3 + 1)) →
      Fin (((2 * kMax + 1) - 3 * m.val - (1 - m.val % 2)) / 2 + 1) → ℕ × Ival}
    {rows : List RowI}
    (hrows : (List.ofFn fun (mIdx : Fin ((2 * kMax + 1) / 3 + 1)) =>
      let d2 := mIdx.val
      let nStart := 1 - d2 % 2
      let nCount := ((2 * kMax + 1) - 3 * d2 - nStart) / 2 + 1
      (d2, List.ofFn fun (tIdx : Fin nCount) => entryFn mIdx tIdx)) = rows)
    (h1 : ∀ d2 t, (entryFn d2 t).1 = 1 - d2.val % 2 + 2 * t.val) :
    (flatIdx rows).Nodup ∧
      (∀ p : ℕ × ℕ, p ∈ flatIdx rows ↔ (p.1 + p.2) % 2 = 1 ∧ p ∈ headIdx (2 * kMax + 1)) ∧
      ∀ r ∈ rows, r.1 ≤ (2 * kMax + 1) / 3 ∧ ∀ e ∈ r.2, e.1 ≤ 2 * kMax + 1 ∧
        ∃ (m : Fin ((2 * kMax + 1) / 3 + 1))
          (t : Fin (((2 * kMax + 1) - 3 * m.val - (1 - m.val % 2)) / 2 + 1)),
          r.1 = m.val ∧ e = entryFn m t := by
  subst hrows
  set rows : List RowI := List.ofFn fun (mIdx : Fin ((2 * kMax + 1) / 3 + 1)) =>
    let d2 := mIdx.val
    let nStart := 1 - d2 % 2
    let nCount := ((2 * kMax + 1) - 3 * d2 - nStart) / 2 + 1
    (d2, List.ofFn fun (tIdx : Fin nCount) => entryFn mIdx tIdx)
  have hflat_eq : flatIdx rows =
      (List.ofFn fun (mIdx : Fin ((2 * kMax + 1) / 3 + 1)) =>
        let d2 := mIdx.val
        let nStart := 1 - d2 % 2
        let nCount := ((2 * kMax + 1) - 3 * d2 - nStart) / 2 + 1
        List.ofFn fun (tIdx : Fin nCount) => (nStart + 2 * tIdx.val, d2)).flatten := by
    dsimp only [rows]
    unfold flatIdx
    rw [List.flatMap_def, List.map_ofFn]
    apply congrArg List.flatten
    apply congrArg List.ofFn
    funext mIdx
    simp only [Function.comp_apply, List.map_ofFn]
    apply congrArg List.ofFn
    funext tIdx
    simp only [Function.comp_apply, h1]
  refine ⟨?_, ?_, ?_⟩
  · rw [hflat_eq, List.nodup_flatten]
    refine ⟨?_, ?_⟩
    · intro l hl
      rw [List.mem_ofFn] at hl
      obtain ⟨mIdx, rfl⟩ := hl
      exact List.nodup_ofFn.2 fun i j hij => Fin.ext (by injection hij; omega)
    · rw [List.pairwise_ofFn]
      intro i j hij p hp1 hp2
      rw [List.mem_ofFn] at hp1 hp2
      obtain ⟨ti, rfl⟩ := hp1
      obtain ⟨tj, heq⟩ := hp2
      injection heq with _ hm
      exact absurd (Fin.ext hm.symm) hij.ne
  · rintro ⟨d1, d2⟩
    rw [hflat_eq, List.mem_flatten, mem_headIdx]
    dsimp only
    constructor
    · rintro ⟨l, hl, hp⟩
      rw [List.mem_ofFn] at hl
      obtain ⟨mIdx, rfl⟩ := hl
      rw [List.mem_ofFn] at hp
      obtain ⟨tIdx, heq⟩ := hp
      injection heq with hd1 hd2
      have hm := mIdx.isLt; have ht := tIdx.isLt
      omega
    · rintro ⟨hodd, hbound⟩
      have hd2_lt : d2 < (2 * kMax + 1) / 3 + 1 := by omega
      set nStart := 1 - d2 % 2
      set nCount := ((2 * kMax + 1) - 3 * d2 - nStart) / 2 + 1
      set t := (d1 - nStart) / 2
      have ht_lt : t < nCount := by dsimp only [t, nStart, nCount]; omega
      refine ⟨_, List.mem_ofFn.2 ⟨⟨d2, hd2_lt⟩, rfl⟩, List.mem_ofFn.2 ⟨⟨t, ht_lt⟩, ?_⟩⟩
      exact Prod.ext (by dsimp only [t, nStart]; omega) rfl
  · intro r hr
    dsimp only [rows] at hr
    rw [List.mem_ofFn] at hr
    obtain ⟨mIdx, rfl⟩ := hr
    have hm := mIdx.isLt
    refine ⟨by omega, fun e he_mem => ?_⟩
    dsimp only at he_mem
    rw [List.mem_ofFn] at he_mem
    obtain ⟨tIdx, rfl⟩ := he_mem
    have ht := tIdx.isLt
    exact ⟨by rw [h1]; omega, mIdx, tIdx, rfl, rfl⟩

private def energyBox1280 (k binom : Nat) (r e i f : Int) : Ival :=
  let cr := ivDivPosL (r - e, r + e) sh640_k
  let ci := ivDivPosL (i - f, i + f) sh640_k
  let sr := sqIntIval cr.1 cr.2
  let si := sqIntIval ci.1 ci.2
  let v := ivDivPosL ((sr.1 + si.1) * Int.ofNat binom, (sr.2 + si.2) * Int.ofNat binom)
    (Int.ofNat (k + 1) * sh704_k)
  ⟨v.1, v.2⟩

private lemma shrinkDot1280 {x : ℝ} {dot err : ℤ}
    (h : |x * (2 : ℝ) ^ 1056 - (dot : ℝ)| ≤ (err : ℝ)) :
    let iv := ivDivPosL (dot - err, dot + err) sh640_k
    (iv.1 : ℝ) ≤ x * 2 ^ 416 ∧ x * 2 ^ 416 ≤ (iv.2 : ℝ) := by
  have hp : (0 : ℤ) < sh640_k := by unfold sh640_k; positivity
  have hs : x * 2 ^ 416 * (sh640_k : ℝ) = x * 2 ^ 1056 := by unfold sh640_k; push_cast; ring
  obtain ⟨hl, hu⟩ := abs_le.mp h
  exact ⟨ediv_le_of_mul hp (by rw [hs, Int.cast_sub]; linarith),
    le_neg_ediv_neg_of_mul hp (by rw [hs, Int.cast_add]; linarith)⟩

private theorem energyBox1280_sound {z : ℂ} (k b : ℕ) {r e i f : ℤ}
    (hr : |z.re * (2 : ℝ) ^ 1056 - (r : ℝ)| ≤ (e : ℝ))
    (hi : |z.im * (2 : ℝ) ^ 1056 - (i : ℝ)| ≤ (f : ℝ)) :
    mem ((b : ℝ) * ‖z‖ ^ 2 / (k + 1 : ℝ)) (energyBox1280 k b r e i f) := by
  obtain ⟨rl, ru⟩ := shrinkDot1280 hr
  obtain ⟨il, iu⟩ := shrinkDot1280 hi
  have sr := sqIntIval_sound rl ru
  have si := sqIntIval_sound il iu
  have hn : (z.re * 2 ^ 416) ^ 2 + (z.im * 2 ^ 416) ^ 2 = ‖z‖ ^ 2 * 2 ^ 832 := by
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  have hlo := add_le_add sr.1 si.1
  have hhi := add_le_add sr.2 si.2
  rw [hn] at hlo hhi
  have hb : (0 : ℝ) ≤ b := Nat.cast_nonneg b
  have h1 := mul_le_mul_of_nonneg_right hlo hb
  have h2 := mul_le_mul_of_nonneg_right hhi hb
  have hp : (0 : ℤ) < Int.ofNat (k + 1) * sh704_k := by
    unfold sh704_k; simp only [Int.ofNat_eq_natCast]; positivity
  have hs : ((b : ℝ) * ‖z‖ ^ 2 / (k + 1 : ℝ)) * D * ((Int.ofNat (k + 1) * sh704_k : ℤ) : ℝ) =
      (‖z‖ ^ 2 * 2 ^ 832) * b := by
    have hk : (k + 1 : ℝ) ≠ 0 := by positivity
    unfold D K sh704_k
    push_cast [Int.ofNat_eq_natCast]
    field_simp; ring
  refine ⟨ediv_le_of_mul hp ?_, le_neg_ediv_neg_of_mul hp ?_⟩
  · rw [hs, Int.cast_mul, Int.cast_add, Int.ofNat_eq_natCast, Int.cast_natCast]; exact h1
  · rw [hs, Int.cast_mul, Int.cast_add, Int.ofNat_eq_natCast, Int.cast_natCast]; exact h2

private theorem smoothedTerm1280_box_c (binom : Array (Array Nat)) (bt : MidTable)
    (re im : Array MidRow) (k d2 p : Nat) (h : p ≤ k + 1 ∧ d2 - p ≤ k) :
    let p1 := k + 1 - p
    let q := d2 - p
    let q1 := k - q
    let b1 := (bt.getD p #[]).getD p1 (#[], 0)
    let r := re.getD q (#[], 0)
    let i := im.getD q (#[], 0)
    smoothedTerm1280 binom bt re im k d2 p =
      energyBox1280 k (getBinom binom (k + 1) p1 * getBinom binom k q1)
        (rowDot k b1 r) (rowError k b1 r) (rowDot k b1 i) (rowError k b1 i) := by
  dsimp only
  unfold smoothedTerm1280
  simp only [decide_eq_true h, ite_true]
  unfold energyBox1280 rowDot rowError
  rfl

private def tableEnclosesK (kMax : ℕ) (ct st se sc : ℝ) (bt : MidTable) : Prop :=
  ∀ b ≤ (2 * kMax + 1) / 3, ∀ a ≤ kMax + 1 - b,
    rowEncloses (bCoeff ct (-(se * st)) st (se * ct) a b) sc (a + b + 1)
      ((bt.getD b #[]).getD a (#[], 0))

private def stageQC1280 (gm : GammaMids) (bt : MidTable) (k q : Nat) : QBlock :=
  qBlock1280 gm bt k q (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)

section
attribute [local irreducible] Array.ofFn List.ofFn List.flatten sumInt sumIval
  binomArrK lagTableDyad256_1280 modeOverlapsWideK expandCayleyK1_64
  bTable1280K extractBMids1280K gammaCellsK gammaMidsK gammaOKK
  kBlock1280 kBlocks1280 qBlock1280 dotCells1280 smoothedTerm1280 flatIdx headIdx energyBox1280

private lemma dividedMidC1280 {x : ℝ} {iv : ℤ × ℤ} {d : ℕ} (hd : 0 < d)
    (hl : (iv.1 : ℝ) ≤ x * 2 ^ 688) (hu : x * 2 ^ 688 ≤ (iv.2 : ℝ))
    (hok : (toMid iv (Int.ofNat d * sh48)).1 = true) :
    |x / (d : ℝ) * 2 ^ 640 - ((toMid iv (Int.ofNat d * sh48)).2 : ℝ)| ≤ 1 := by
  have hden : (0 : ℤ) < Int.ofNat d * sh48 := by
    unfold sh48; simp only [Int.ofNat_eq_natCast]; positivity
  have hdR : (d : ℝ) ≠ 0 := by exact_mod_cast hd.ne'
  have hs : x / (d : ℝ) * 2 ^ 640 * ((Int.ofNat d * sh48 : ℤ) : ℝ) = x * 2 ^ 688 := by
    unfold sh48; push_cast [Int.ofNat_eq_natCast]; field_simp; ring
  exact midpoint_err_le_one (ediv_le_of_mul hden (by rw [hs]; exact hl))
    (le_neg_ediv_neg_of_mul hden (by rw [hs]; exact hu)) (of_decide_eq_true hok)

private lemma gammaLookup_cayley_1280_sound {kMax : ℕ} (hk18 : 18 ≤ kMax)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (harm16 : Array (Array Int)) {ov : OverlapBox}
    (hcomp : modeOverlapsWideK kMax 36 17 (uArr.size - 1) (uArr.size - 1) 18 sh544_k sh848_k
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).1
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).2
      (lagTableDyad256_1280 uArr 18 kMax) (lagTableDyad256_1280 uArr 18 kMax) = (true, ov))
    (hg : gammaOKK kMax (gammaCellsK kMax (binomArrK (kMax + 1)) ov) = true)
    {k j1 j2 : ℕ} (hk : k ≤ kMax) (hj1 : j1 ≤ k + 1) (hj2 : j2 ≤ k) :
    let gm := gammaMidsK kMax (gammaCellsK kMax (binomArrK (kMax + 1)) ov)
    |(gScaledCayley uArr harm16 k j1 j2).re * 2 ^ 640 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
    |(gScaledCayley uArr harm16 k j1 j2).im * 2 ^ 640 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1 := by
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
    have hk0_le18 : k0 ≤ 18 := by rw [hk0_eq]; omega
    have hk0_le : k0 ≤ kMax := hk0_le18.trans hk18
    have hnot_lt : ¬kMax < k0 := by omega
    have hsum_k : n1 + n2 + k0 = k := by rw [hk0_eq]; dsimp only [n1, n2, mSigned]; omega
    have hn1_le : n1 ≤ kMax - k0 := by omega
    have hn2_le : n2 ≤ kMax - k0 - n1 := by omega
    have htbl_s : ∀ a ≤ 18, ∀ n ≤ kMax, ∀ i < uArr.size - 1,
        memLag1280 (dyadLagInt uArr a n i)
          ((((lagTableDyad256_1280 uArr 18 kMax).getD a #[]).getD n #[]).getD i (0, 0)) :=
      fun _ ha _ hn _ hi => lagTableDyad256_1280_sound hu ha hn hi
    have hov_s := modeOverlapsWideK_sound (bLag := 736) (by decide)
      (by unfold sh544_k; rfl) (by unfold sh848_k; positivity) htbl_s htbl_s
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).1
      (expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16).2
      hcomp hM (by omega) hk0_le n1 hn1_le n2 hn2_le
    dsimp only at hov_s
    have hsc648 : (2 : ℝ) ^ (2 * 736 + 24) / (sh848_k : ℝ) = (2 : ℝ) ^ 648 := by
      unfold sh848_k; push_cast; ring
    rw [hsc648] at hov_s
    set pair := expandCayleyK1_64 ((uArr.size - 1) * (uArr.size - 1)) harm16
    set wov := wideModeOverlap uArr uArr 17 pair.1 pair.2 idxM n1 n2
    set binom := binomArrK (kMax + 1)
    have hn1_lt_raw :
        n1 < kMax - (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 + 1 := by
      dsimp only [k0] at hn1_le; omega
    have hn2_lt_raw :
        n2 < kMax - (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 + 1 -
          n1 := by
      dsimp only [k0] at hn2_le; omega
    have hgm_at : (((gammaMidsK kMax (gammaCellsK kMax binom ov)).getD idxM #[]).getD n1 #[]).getD
        n2 (0, 0) = (gammaCell binom ov idxM n1 n2).2 := by
      unfold gammaMidsK gammaCellsK
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt]
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (0, 0) hn2_lt_raw]
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      simp only [show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt]
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (false, 0, 0) hn2_lt_raw]
    have hg_ok : (gammaCell binom ov idxM n1 n2).1 = true := by
      unfold gammaOKK at hg
      have h0 := List.all_eq_true.mp hg idxM (List.mem_range.mpr hM)
      dsimp only at h0
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt] at h0
      have h1 := List.all_eq_true.mp h0 n1 (List.mem_range.mpr (by omega))
      have h2 := List.all_eq_true.mp h1 n2 (List.mem_range.mpr (by omega))
      unfold gammaCellsK at h2
      rw [array_ofFn_getD _ idxM #[] hM] at h2; dsimp only at h2
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt] at h2
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (false, 0, 0) hn2_lt_raw] at h2
      exact h2
    rw [hgm_at, ← hk0_eq]
    set denGNat := (n1 + n2).choose n1 * risingFact (n1 + n2) k0
    have hd : 0 < denGNat := mul_pos (Nat.choose_pos (by omega)) (risingFact_pos _ _)
    have hbino := getBinom_binomArrK (mMax := kMax + 1) (n := n1 + n2) (k := n1)
      (by omega) (by omega)
    unfold gammaCell at hg_ok ⊢
    simp only [Int.ofNat_eq_natCast] at hg_ok ⊢
    rw [show (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl,
      hbino] at hg_ok ⊢
    let iv := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
    change ((toMid iv.1 (Int.ofNat denGNat * sh48)).1 &&
      (toMid iv.2 (Int.ofNat denGNat * sh48)).1) = true at hg_ok
    rw [Bool.and_eq_true] at hg_ok
    have hre688 : ((((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wov).re * 2 ^ 688 = wov.re * 2 ^ 648 := by
      rw [← Complex.ofReal_inv, Complex.re_ofReal_mul]; ring
    have him688 : ((((2 : ℝ) ^ 40 : ℝ) : ℂ)⁻¹ * wov).im * 2 ^ 688 = wov.im * 2 ^ 648 := by
      rw [← Complex.ofReal_inv, Complex.im_ofReal_mul]; ring
    have hre_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).re = z.re / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.re_ofReal_mul, div_eq_mul_inv,
        mul_comm]
    have him_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).im = z.im / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.im_ofReal_mul, div_eq_mul_inv,
        mul_comm]
    rw [show (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ) = ((denGNat : ℝ) : ℂ) by
      dsimp only [denGNat]; push_cast; rfl, hre_div, him_div]
    exact ⟨dividedMidC1280 hd (by rw [hre688]; exact hov_s.1) (by rw [hre688]; exact hov_s.2.1)
        hg_ok.1,
      dividedMidC1280 hd (by rw [him688]; exact hov_s.2.2.1) (by rw [him688]; exact hov_s.2.2.2)
        hg_ok.2⟩
  · rw [ite_eq_right hrange, ite_eq_right (mt of_decide_eq_true hrange)]
    simp

private theorem kBlock1280_at_c (kMax : Nat) (gm : GammaMids) (bt : MidTable) (k q : Nat)
    (hq : q ≤ min ((2 * kMax + 1) / 3) (kMax - k)) (hok : (kBlock1280 kMax gm bt k).1 = true) :
    (stageQC1280 gm bt k q).1 = true ∧
      (kBlock1280 kMax gm bt k).2.1.getD q (#[], 0) = (stageQC1280 gm bt k q).2.1 ∧
      (kBlock1280 kMax gm bt k).2.2.getD q (#[], 0) = (stageQC1280 gm bt k q).2.2 := by
  unfold kBlock1280 at hok ⊢
  set maxD2 := min ((2 * kMax + 1) / 3) (kMax - k)
  let rows := Array.ofFn fun (u : Fin (maxD2 + 1)) => stageQC1280 gm bt k u.val
  let d : QBlock := (false, (#[], 0), (#[], 0))
  change ((List.range (maxD2 + 1)).all fun u => (rows.getD u d).1) = true at hok
  have h := List.all_eq_true.mp hok q (List.mem_range.mpr (Nat.lt_succ_of_le hq))
  have atq : rows.getD q d = stageQC1280 gm bt k q := array_ofFn_getD _ _ _ (Nat.lt_succ_of_le hq)
  rw [atq] at h
  refine ⟨h, ?_, ?_⟩
  · change (Array.ofFn (fun u : Fin (maxD2 + 1) => (rows.getD u.val d).2.1)).getD q _ = _
    rw [array_ofFn_getD _ q _ (Nat.lt_succ_of_le hq), atq]
  · change (Array.ofFn (fun u : Fin (maxD2 + 1) => (rows.getD u.val d).2.2)).getD q _ = _
    rw [array_ofFn_getD _ q _ (Nat.lt_succ_of_le hq), atq]

private lemma t1Cell_sound_c1280 {gFn : ℕ → ℕ → ℕ → ℂ} {gm : GammaMids}
    {ct st seR : ℝ} {k q1 q2 j1 : ℕ} {b2Row : Array Int} {sb2 : ℤ}
    (hgL : ∀ j2 < k + 1,
      |(gFn k j1 j2).re * (2 : ℝ) ^ 640 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
      |(gFn k j1 j2).im * (2 : ℝ) ^ 640 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1)
    (hb2 : ∀ j2 < k + 1,
      |bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 640 -
        ((b2Row.getD j2 0 : ℤ) : ℝ)| ≤ 1)
    (hsb2 : sb2 = sumInt (k + 1) fun j2 => Int.ofNat (b2Row.getD j2 0).natAbs)
    (hok : ((dotCells1280 gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)
        b2Row sb2).getD j1 (false, 0, 0)).1 = true)
    (hj1 : j1 < k + 2) :
    let cell := (dotCells1280 gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd)
      b2Row sb2).getD j1 (false, 0, 0)
    |(∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).re *
      (2 : ℝ) ^ 528 - (cell.2.1 : ℝ)| ≤ 1 ∧
    |(∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).im *
      (2 : ℝ) ^ 528 - (cell.2.2 : ℝ)| ≤ 1 := by
  dsimp only
  unfold dotCells1280 at hok ⊢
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
    (fun j2 => (gFn k j1 j2).re * (2 : ℝ) ^ 640)
    (fun j2 => bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 640)
    (fun j2 => (gLookup704 gm k j1 j2).1) (fun j2 => b2Row.getD j2 0)
    (fun j2 hj2 => (hgL j2 hj2).1) hb2
  have hd_im := dotMidErr (k + 1)
    (fun j2 => (gFn k j1 j2).im * (2 : ℝ) ^ 640)
    (fun j2 => bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 640)
    (fun j2 => (gLookup704 gm k j1 j2).2) (fun j2 => b2Row.getD j2 0)
    (fun j2 hj2 => (hgL j2 hj2).2) hb2
  rw [← hsb2, abs_le] at hd_re hd_im
  have hre_sum : (∑ j2 ∈ range (k + 1),
      gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).re *
      (2 : ℝ) ^ 1280 =
      ∑ j2 ∈ range (k + 1), ((gFn k j1 j2).re * (2 : ℝ) ^ 640) *
        (bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 640) := by
    rw [Complex.re_sum, sum_mul]
    refine sum_congr rfl fun j2 _ => ?_
    simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]; ring
  have him_sum : (∑ j2 ∈ range (k + 1),
      gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)).im *
      (2 : ℝ) ^ 1280 =
      ∑ j2 ∈ range (k + 1), ((gFn k j1 j2).im * (2 : ℝ) ^ 640) *
        (bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 * (2 : ℝ) ^ 640) := by
    rw [Complex.im_sum, sum_mul]
    refine sum_congr rfl fun j2 _ => ?_
    simp only [Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im, mul_zero]; ring
  rw [← hre_sum] at hd_re
  rw [← him_sum] at hd_im
  have hsh752_pos : (0 : ℤ) < sh752_k := by unfold sh752_k; positivity
  unfold toMid at hok ⊢
  dsimp only at hok ⊢
  rw [decide_eq_true_eq, decide_eq_true_eq] at hok
  set S_val := ∑ j2 ∈ range (k + 1),
    gFn k j1 j2 * ((bCoeff ct (-(seR * st)) st (seR * ct) q1 q2 j2 : ℝ) : ℂ)
  have hsc_re : S_val.re * (2 : ℝ) ^ 528 * (sh752_k : ℝ) = S_val.re * (2 : ℝ) ^ 1280 := by
    unfold sh752_k; push_cast; ring
  have hsc_im : S_val.im * (2 : ℝ) ^ 528 * (sh752_k : ℝ) = S_val.im * (2 : ℝ) ^ 1280 := by
    unfold sh752_k; push_cast; ring
  exact ⟨midpoint_err_le_one
      (ediv_le_of_mul hsh752_pos (by rw [hsc_re, Int.cast_sub]; linarith [hd_re.1]))
      (le_neg_ediv_neg_of_mul hsh752_pos (by rw [hsc_re, Int.cast_add]; linarith [hd_re.2]))
      hok.1,
    midpoint_err_le_one
      (ediv_le_of_mul hsh752_pos (by rw [hsc_im, Int.cast_sub]; linarith [hd_im.1]))
      (le_neg_ediv_neg_of_mul hsh752_pos (by rw [hsc_im, Int.cast_add]; linarith [hd_im.2]))
      hok.2⟩

private theorem smoothedTerms_cayley_1280_sound {kMax : ℕ} {gFn : ℕ → ℕ → ℕ → ℂ} {gm : GammaMids}
    {bt640 bt528 : MidTable} {ct st se : ℝ} {k d2 : ℕ}
    (hk : k ≤ kMax) (hd : d2 ≤ min ((2 * kMax + 1) / 3) (kMax - k))
    (hg : ∀ j1 < k + 2, ∀ j2 < k + 1,
      |(gFn k j1 j2).re * 2 ^ 640 - ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
      |(gFn k j1 j2).im * 2 ^ 640 - ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1)
    (hb640 : tableEnclosesK kMax ct st se (2 ^ 640) bt640)
    (hb528 : tableEnclosesK kMax ct st se (2 ^ 528) bt528)
    (hok : (kBlock1280 kMax gm bt640 k).1 = true) (p : Nat) (hp : p < d2 + 1) :
    let q := d2 - p
    let p1 := k + 1 - p
    let q1 := k - q
    let z := ∑ j1 ∈ range (k + 2),
      ((bCoeff ct (-(se * st)) st (se * ct) p1 p j1 : ℝ) : ℂ) *
        ∑ j2 ∈ range (k + 1),
          gFn k j1 j2 * ((bCoeff ct (-(se * st)) st (se * ct) q1 q j2 : ℝ) : ℂ)
    let block := kBlock1280 kMax gm bt640 k
    mem (if p ≤ k + 1 ∧ q ≤ k then
        ((((k + 1).choose p1 * k.choose q1 : Nat) : ℝ) * ‖z‖ ^ 2 / (k + 1 : ℝ)) else 0)
      (smoothedTerm1280 (binomArrK (kMax + 1)) bt528 block.2.1 block.2.2 k d2 p) := by
  dsimp only
  by_cases h : p ≤ k + 1 ∧ d2 - p ≤ k
  · rw [ite_eq_left h, smoothedTerm1280_box_c _ _ _ _ _ _ _ h]
    let p1 := k + 1 - p
    let q := d2 - p
    let q1 := k - q
    have hq_le : q ≤ min ((2 * kMax + 1) / 3) (kMax - k) := by dsimp only [q]; omega
    have hb1 := hb528 p (by omega) p1 (by omega)
    have hb2 := hb640 q (by dsimp only [q]; omega) q1 (by omega)
    rw [show p1 + p = k + 1 by dsimp only [p1]; omega] at hb1
    rw [show q1 + q = k by dsimp only [q1, q]; omega] at hb2
    obtain ⟨ok, hr, hi⟩ := kBlock1280_at_c kMax gm bt640 k q hq_le hok
    rw [hr, hi]
    unfold stageQC1280 qBlock1280 at ok ⊢
    rw [show k - q = q1 by dsimp only [q1]] at ok ⊢
    cases eq2 : (bt640.getD q #[]).getD q1 (#[], 0) with
    | mk br sb =>
      simp only [eq2] at ok hb2 ⊢
      let cells := dotCells1280 gm k (gammaAbsC gm k Prod.fst) (gammaAbsC gm k Prod.snd) br sb
      change ((List.range (k + 2)).all fun j => (cells.getD j (false, 0, 0)).1) = true at ok
      let x := bCoeff ct (-(se * st)) st (se * ct) p1 p
      let f : ℕ → ℂ := fun j1 => ∑ j2 ∈ range (k + 1),
        gFn k j1 j2 * ((bCoeff ct (-(se * st)) st (se * ct) q1 q j2 : ℝ) : ℂ)
      let fScaled : ℕ → ℂ := fun j1 => (((2 : ℝ) ^ 128 : ℝ) : ℂ) * f j1
      have hdot := dotT1_sound (k := k) (b1F := fun j => x j * 2 ^ 528) (innerF := fScaled)
        hb1.1 hb1.2 ok (fun j hj hc => by
          have ht1 := t1Cell_sound_c1280 (hg j hj) hb2.1 hb2.2 hc hj
          have hre_sc : (fScaled j).re * (2 : ℝ) ^ 400 = (f j).re * (2 : ℝ) ^ 528 := by
            dsimp only [fScaled]; rw [Complex.re_ofReal_mul]; ring
          have him_sc : (fScaled j).im * (2 : ℝ) ^ 400 = (f j).im * (2 : ℝ) ^ 528 := by
            dsimp only [fScaled]; rw [Complex.im_ofReal_mul]; ring
          rwa [hre_sc, him_sc])
      set z := ∑ j1 ∈ range (k + 2), ((x j1 : ℝ) : ℂ) * f j1
      have hre : z.re * 2 ^ 1056 =
          ∑ j ∈ range (k + 2), (x j * 2 ^ 528) * ((fScaled j).re * 2 ^ 400) := by
        dsimp only [z, fScaled]; rw [Complex.re_sum, sum_mul]
        refine sum_congr rfl fun j _ => ?_
        rw [Complex.re_ofReal_mul, Complex.re_ofReal_mul]; ring
      have him : z.im * 2 ^ 1056 =
          ∑ j ∈ range (k + 2), (x j * 2 ^ 528) * ((fScaled j).im * 2 ^ 400) := by
        dsimp only [z, fScaled]; rw [Complex.im_sum, sum_mul]
        refine sum_congr rfl fun j _ => ?_
        rw [Complex.im_ofReal_mul, Complex.im_ofReal_mul]; ring
      rw [← hre] at hdot
      rw [← him] at hdot
      rw [getBinom_binomArrK (mMax := kMax + 1) (n := k + 1) (k := p1) (by omega) (by omega),
        getBinom_binomArrK (mMax := kMax + 1) (n := k) (k := q1) (by omega) (by omega)]
      exact energyBox1280_sound _ _ hdot.1 hdot.2
  · rw [ite_eq_right h]
    simp only [smoothedTerm1280, decide_eq_false h, Bool.false_eq_true, ite_false]
    exact mem_zero

theorem cayleySmoothedRowsCheckK_table_sound {kMax : ℕ}
    {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySmoothedRowsCheckK kMax uArr harm16 cn sn chyp se ce ehyp rows = true) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm)).toLp
        (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
    (∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → energy G p = 0) ∧
    (flatIdx rows).Nodup ∧
    (∀ p ∈ flatIdx rows, p ∈ headIdx (2 * kMax + 1)) ∧
    (∀ p ∈ headIdx (2 * kMax + 1), p ∉ flatIdx rows → energy G p = 0) ∧
    (∀ r ∈ rows, r.1 ≤ (2 * kMax + 1) / 3 ∧
      ∀ e ∈ r.2, e.1 ≤ 2 * kMax + 1 ∧ mem (energy G (e.1, r.1)) e.2) := by
  let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
  let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
  let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
    (norm_cayleyCellFn_le hu hlut hharm)).toLp
      (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
  have hc := (cayleySmoothedRowsCheckK_iff _ _ _ _ _ _ _ _ _ _).mp hcheck
  unfold computeCayleySmoothedRowsK at hc
  dsimp (config := { iota := false, proj := false, zetaDelta := false }) only at hc
  set nBins := uArr.size - 1
  set nCells := nBins * nBins
  set binom := binomArrK (kMax + 1)
  set tbl := lagTableDyad256_1280 uArr 18 kMax
  set pair := expandCayleyK1_64 nCells harm16
  generalize hv : modeOverlapsWideK kMax 36 17 nBins nBins 18 sh544_k sh848_k pair.1 pair.2
    tbl tbl = overlap at hc
  obtain ⟨okv, ov⟩ := overlap
  let denM : ℤ := Int.ofNat (ehyp * chyp)
  let u0N : ℤ := Int.ofNat (ehyp * cn)
  let u1N : ℤ := -(Int.ofNat (se * sn))
  let v0N : ℤ := Int.ofNat (ehyp * sn)
  let v1N : ℤ := Int.ofNat (se * cn)
  generalize hx : extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM) = mids at hc
  obtain ⟨okx, b640, b528⟩ := mids
  let gc := gammaCellsK kMax binom ov
  let gm := gammaMidsK kMax gc
  let ks := kBlocks1280 kMax gm b640
  change (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) &&
      (dyadEdges256OK uArr && harmBoundOK nCells harm16) &&
      okv && gammaOKK kMax gc && okx &&
      ((List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1),
      smoothedRows1280 kMax binom b528 ks) = (true, rows) at hc
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨⟨⟨⟨hk18, hpos⟩, _, _⟩, rfl⟩, hg⟩, rfl⟩, hk⟩, hrows⟩ := hc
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
  have bs : tableEnclosesK kMax ct st seR (2 ^ 640) b640 ∧
      tableEnclosesK kMax ct st seR (2 ^ 528) b528 := by
    have row {a b : ℕ} (hb : b ≤ (2 * kMax + 1) / 3) (ha : a ≤ kMax + 1 - b) :=
      extractBMids1280K_sound hdM hx hb ha
    constructor <;> intro b hb a ha <;> have h := row hb ha <;>
      dsimp only at h <;> rw [ratios.1, ratios.2.1, ratios.2.2.1, ratios.2.2.2] at h
    · exact ⟨fun j hj => h.1 j (by omega), h.2.1⟩
    · exact ⟨fun j hj => h.2.2.1 j (by omega), h.2.2.2⟩
  have hpar := energy_eq_zero_of_even
    (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm))
    (fun c x hc' => smoothMap_rot2 ct st seR ceR
      (fun _ v hcv => cayleyCellFn_rot2 uArr lut harm16 hcv v) hc' x)
  have hentry_eq : ∀ d1 d2, smoothedRowEntry1280 binom b528 ks d1 d2 =
      (d1, sumIval (d2 + 1) (smoothedTerm1280 binom b528
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.1
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.2 ((d1 + d2 - 1) / 2) d2)) := by
    intro d1 d2; unfold smoothedRowEntry1280; dsimp only
  have shape := flatIdx_ofFn_props_k kMax hrows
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
  have he1 : (smoothedRowEntry1280 binom b528 ks d1 d2).1 = d1 :=
    congrArg Prod.fst (hentry_eq d1 d2)
  change mem (energy G ((smoothedRowEntry1280 binom b528 ks d1 d2).1, r.1)) _
  rw [he1, heq, hentry_eq]
  dsimp only
  have hdeg : d1 + 3 * d2 ≤ 2 * kMax + 1 := by
    have ht := t.isLt; have hm := m.isLt; dsimp only [d1, d2] at ht hm ⊢; omega
  have ho : (d1 + d2) % 2 = 1 := by dsimp only [d1]; omega
  rw [cayley_smoothed_energy_eq hd he hu hlut hharm ho]
  let k := (d1 + d2 - 1) / 2
  have hk_le : k ≤ kMax := by dsimp only [k]; omega
  have hdm : d2 ≤ min ((2 * kMax + 1) / 3) (kMax - k) := by dsimp only [k]; omega
  have hat : ks.getD k (false, #[], #[]) = kBlock1280 kMax gm b640 k := by
    dsimp only [ks]; unfold kBlocks1280; exact array_ofFn_getD _ k _ (by omega : k < kMax + 1)
  have hgood := List.all_eq_true.mp hk k (List.mem_range.mpr (by omega))
  rw [hat] at hgood ⊢
  apply mem_sumIval
  intro p hp
  exact smoothedTerms_cayley_1280_sound hk_le hdm
    (fun _ ha _ hb =>
      gammaLookup_cayley_1280_sound hk18 hu harm16 hv hg hk_le (by omega) (by omega))
    bs.1 bs.2 hgood p hp

theorem mem_bivarT_cayleySmoothedK {kMax : ℕ} {uArr lut : Array ℕ} {harm16 : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hharm : harmBoundOK ((uArr.size - 1) * (uArr.size - 1)) harm16 = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySmoothedRowsCheckK kMax uArr harm16 cn sn chyp se ce ehyp rows = true)
    {K : ℕ} (hK : K ≤ kMax + 1)
    {P Q : ℝ[X]} {PI QI : List Ival}
    (hQ0 : Q.coeff 0 = 0) (hP : memB K P PI) (hQ : memB K Q QI) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleyCellFn uArr lut harm16)
      (norm_cayleyCellFn_le hu hlut hharm)).toLp
        (smoothMap ct st seR ceR (cayleyCellFn uArr lut harm16))
    ∀ j < K, mem (bivarKernel P Q (energy G) j)
      ((bivarT K rows PI QI (2 * kMax + 1) ((2 * kMax + 1) / 3)).getD j zeroI) := by
  obtain ⟨hpar, hnod, hsub, hcov, hrow⟩ :=
    cayleySmoothedRowsCheckK_table_sound hu hlut hharm hd he hcheck
  exact mem_bivarT_of_table (N := 2 * kMax + 1) (K := K) (NZ := 2 * kMax + 1)
    (MW := (2 * kMax + 1) / 3) (by omega) hQ0 hP hQ _ hpar hnod hsub hcov hrow

end

/-! ### 4. Soundness of 22-bit 4-sine `cayleySine4CellFn` & 78-bit phase-corrected `wideCellFn78` -/

private lemma sumInt_eq_sum_range : ∀ (n : ℕ) (f : ℕ → ℤ), sumInt n f = ∑ k ∈ range n, f k
  | 0, _ => by simp [sumInt]
  | n + 1, f => by simp [sumInt, Finset.sum_range_succ, sumInt_eq_sum_range n f]

private lemma cauchy_sum_range_mul_eq (M N : ℕ) (A B : ℕ → ℂ) (w : ℂ) :
    (∑ s ∈ range (M + 1), A s * w ^ s) * (∑ t ∈ range (N + 1), B t * w ^ t) =
      ∑ m ∈ range (M + N + 1),
        (let sLo := if m ≤ N then 0 else m - N
         let sHi := min M m
         let cnt := sHi + 1 - sLo
         ∑ off ∈ range cnt, A (sLo + off) * B (m - (sLo + off))) * w ^ m := by
  rw [Finset.sum_mul_sum, ← Finset.sum_product']
  have hrhs :
      (∑ m ∈ range (M + N + 1),
        (∑ off ∈ range (min M m + 1 - (if m ≤ N then 0 else m - N)),
          A ((if m ≤ N then 0 else m - N) + off) *
            B (m - ((if m ≤ N then 0 else m - N) + off))) * w ^ m) =
      ∑ x ∈ (range (M + N + 1)).sigma
          (fun m => range (min M m + 1 - (if m ≤ N then 0 else m - N))),
        (A ((if x.1 ≤ N then 0 else x.1 - N) + x.2) *
          B (x.1 - ((if x.1 ≤ N then 0 else x.1 - N) + x.2))) * w ^ x.1 := by
    simp_rw [Finset.sum_mul]
    exact Finset.sum_sigma' (range (M + N + 1))
      (fun m => range (min M m + 1 - (if m ≤ N then 0 else m - N)))
      (fun m off => (A ((if m ≤ N then 0 else m - N) + off) *
        B (m - ((if m ≤ N then 0 else m - N) + off))) * w ^ m)
  dsimp only
  rw [hrhs]
  refine Finset.sum_bij
    (fun (p : ℕ × ℕ) _ =>
      (⟨p.1 + p.2, p.1 - (if p.1 + p.2 ≤ N then 0 else p.1 + p.2 - N)⟩ : (_ : ℕ) × ℕ))
    (fun p hp => ?_) (fun p₁ hp₁ p₂ hp₂ h => ?_) (fun x hx => ?_) (fun p hp => ?_)
  · rcases p with ⟨p1, p2⟩
    rw [Finset.mem_product, Finset.mem_range, Finset.mem_range] at hp
    rw [Finset.mem_sigma, Finset.mem_range, Finset.mem_range]
    dsimp only
    split_ifs <;> omega
  · rcases p₁ with ⟨p11, p12⟩
    rcases p₂ with ⟨p21, p22⟩
    rw [Finset.mem_product, Finset.mem_range, Finset.mem_range] at hp₁ hp₂
    rcases Sigma.mk.inj_iff.1 h with ⟨h1, h2⟩
    have h2' : p11 - (if p11 + p12 ≤ N then 0 else p11 + p12 - N) =
        p21 - (if p21 + p22 ≤ N then 0 else p21 + p22 - N) := eq_of_heq h2
    dsimp only at h1 h2'
    split_ifs at h2' <;> exact Prod.ext (by omega) (by omega)
  · rcases x with ⟨x1, x2⟩
    rw [Finset.mem_sigma, Finset.mem_range, Finset.mem_range] at hx
    dsimp only at hx ⊢
    let sLo := if x1 ≤ N then 0 else x1 - N
    refine ⟨(sLo + x2, x1 - (sLo + x2)), ?_, ?_⟩
    · rw [Finset.mem_product, Finset.mem_range, Finset.mem_range]
      dsimp only [sLo]
      split_ifs at hx ⊢ <;> omega
    · have hsum : sLo + x2 + (x1 - (sLo + x2)) = x1 := by
        by_cases hN : x1 ≤ N <;> (simp only [sLo, hN, ↓reduceIte] at hx ⊢; omega)
      refine Sigma.ext hsum (heq_of_eq ?_)
      rw [hsum]
      by_cases hN : x1 ≤ N <;> (simp only [sLo, hN, ↓reduceIte] at hx ⊢; omega)
  · rcases p with ⟨p1, p2⟩
    rw [Finset.mem_product, Finset.mem_range, Finset.mem_range] at hp
    dsimp only
    have hs : (if p1 + p2 ≤ N then 0 else p1 + p2 - N) +
        (p1 - (if p1 + p2 ≤ N then 0 else p1 + p2 - N)) = p1 := by
      split_ifs <;> omega
    have ht : p1 + p2 - p1 = p2 := by omega
    rw [hs, ht, pow_add]
    ring

/-- 22-bit 4-sine closed-form algebraic unit-disk rounding map (`2⁸⁸ = 2⁶⁴ · 2²⁴`). -/
def cayleySine4CellFn (uArr lut : Array ℕ) (sArr : Array (Array Int)) (u : ℂ × ℂ) : ℂ :=
  let nBins := uArr.size - 1
  let pair := expandCayleySine4_88 (nBins * nBins) sArr
  (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * wideCellFn uArr uArr lut lut 36 17 pair.1 pair.2 u

theorem measurable_cayleySine4CellFn (uArr lut : Array ℕ) (sArr : Array (Array Int)) :
    Measurable (cayleySine4CellFn uArr lut sArr) :=
  measurable_const.mul (measurable_wideCellFn _ _ _ _ _ _ _ _)

theorem cayleySine4CellFn_rot2 (uArr lut : Array ℕ) (sArr : Array (Array Int))
    {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    cayleySine4CellFn uArr lut sArr (rot2 c u) = c * cayleySine4CellFn uArr lut sArr u := by
  simp only [cayleySine4CellFn, wideCellFn_rot2 _ _ _ _ _ _ _ _ hc u]
  ring

private lemma sine_pair_unit_pow {w : ℂ} (hwc : w * conj w = 1) (s : ℝ) (k : ℕ) (hk : k ≤ 4) :
    (-(s : ℂ)) * w ^ (4 - k) + (s : ℂ) * w ^ (4 + k) =
      w ^ 4 * (Complex.I * ((2 * (s * (w ^ k).im) : ℝ) : ℂ)) := by
  have hw_pow : w ^ k * conj (w ^ k) = 1 := by rw [map_pow, ← mul_pow, hwc, one_pow]
  have h1 : w ^ (4 - k) = w ^ 4 * conj (w ^ k) := by
    have hsplit : w ^ 4 = w ^ (4 - k) * w ^ k := by rw [← pow_add]; congr 1; omega
    calc w ^ (4 - k) = w ^ (4 - k) * (w ^ k * conj (w ^ k)) := by rw [hw_pow, mul_one]
      _ = (w ^ (4 - k) * w ^ k) * conj (w ^ k) := by ring
      _ = w ^ 4 * conj (w ^ k) := by rw [← hsplit]
  have h2 : w ^ (4 + k) = w ^ 4 * w ^ k := pow_add w 4 k
  rw [h1, h2]
  have hz : ∀ z : ℂ, -(s : ℂ) * conj z + (s : ℂ) * z =
      Complex.I * ((2 * (s * z.im) : ℝ) : ℂ) := fun z => by
    apply Complex.ext <;> simp
    ring
  linear_combination w ^ 4 * hz (w ^ k)

/-- Core algebraic unit-disk identity for the sixth-order-loss quartic disk polynomial:
for `θ ∈ [-1, 1]`,
`‖(1 - 2 θ² + (2/5) θ⁴) + i (2 θ - (6/5) θ³)‖² = 1 - (4/25) θ⁶ (1 - θ²) ≤ 1`. -/
private lemma norm_algQuartic_le_one {θ : ℝ} (hθ : |θ| ≤ 1) :
    ‖((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
      Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3)‖ ≤ 1 := by
  have hz : ((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
      Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3) =
      ((1 - 2 * θ ^ 2 + 2 / 5 * θ ^ 4 : ℝ) : ℂ) +
        Complex.I * ((2 * θ - 6 / 5 * θ ^ 3 : ℝ) : ℂ) := by
    push_cast; ring
  have hsq : ‖((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
      Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3)‖ ^ 2 =
      1 - 4 / 25 * θ ^ 6 * (1 - θ ^ 2) := by
    rw [hz, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    simp only [Complex.add_re, Complex.add_im, Complex.ofReal_re, Complex.ofReal_im,
      Complex.mul_re, Complex.mul_im, Complex.I_re, Complex.I_im]
    ring
  have hθ2 : θ ^ 2 ≤ 1 := by
    have := sq_le_sq.2 (by simpa using hθ : |θ| ≤ |1|)
    linarith
  have hθ6 : 0 ≤ θ ^ 6 := by positivity
  have hle : 1 - 4 / 25 * θ ^ 6 * (1 - θ ^ 2) ≤ 1 ^ 2 := by nlinarith
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) (by norm_num : 2 ≠ 0)).1
    (hsq.trans_le hle)

private lemma expandCellSine4_33_eval_eq (s1 s2 s3 s4 : Int) {w : ℂ} (hw : ‖w‖ = 1) :
    let taps := expandCellSine4_33 s1 s2 s3 s4
    let thInt : ℝ := 2 * ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im +
      (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)
    ∑ v ∈ range 33, (((taps.getD v 0 : ℤ) : ℝ) : ℂ) * w ^ v =
      w ^ 16 * ((4194304 : ℂ) ^ 4 +
        10 * (4194304 : ℂ) ^ 3 * (Complex.I * (thInt : ℂ)) -
        50 * (4194304 : ℂ) ^ 2 * (thInt : ℂ) ^ 2 -
        150 * (4194304 : ℂ) * Complex.I * (thInt : ℂ) ^ 3 +
        250 * (thInt : ℂ) ^ 4) := by
  have hwc : w * conj w = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
  dsimp only [expandCellSine4_33]
  set uArr9 : Array Int := #[-s4, -s3, -s2, -s1, 0, s1, s2, s3, s4]
  set f12 : Array (Int × (Int × Int)) := Array.ofFn fun (uIdx : Fin 17) =>
    let u := uIdx.val
    let sLo := if u ≤ 8 then 0 else u - 8
    let sHi := min 8 u
    let cnt := sHi + 1 - sLo
    let q := sumInt cnt fun off =>
      let s := sLo + off; let t := u - s
      uArr9.getD s 0 * uArr9.getD t 0
    let d8 := if u == 8 then sh44_c else 0
    let lin := if decide (4 ≤ u ∧ u ≤ 12) then 5 * sh22_c * uArr9.getD (u - 4) 0 else 0
    (d8 + lin + 15 * q, (5 * q, 5 * q - d8))
  have htap_sum :
      ∑ v ∈ range 33,
        ((((Array.ofFn fun (vIdx : Fin 33) =>
          let v := vIdx.val
          let uLo := if v ≤ 16 then 0 else v - 16
          let uHi := min 16 v
          let cnt := uHi + 1 - uLo
          sumInt cnt fun off =>
            let u := uLo + off; let t := v - u
            let lu := f12.getD u (0, (0, 0))
            let rt := f12.getD t (0, (0, 0))
            lu.1 * rt.1 + lu.2.1 * rt.2.2).getD v 0 : ℤ) : ℝ) : ℂ) * w ^ v =
      (∑ u ∈ range 17, ((((f12.getD u (0, (0, 0))).1 : ℤ) : ℝ) : ℂ) * w ^ u) *
        (∑ t ∈ range 17, ((((f12.getD t (0, (0, 0))).1 : ℤ) : ℝ) : ℂ) * w ^ t) +
      (∑ u ∈ range 17, ((((f12.getD u (0, (0, 0))).2.1 : ℤ) : ℝ) : ℂ) * w ^ u) *
        (∑ t ∈ range 17, ((((f12.getD t (0, (0, 0))).2.2 : ℤ) : ℝ) : ℂ) * w ^ t) := by
    rw [cauchy_sum_range_mul_eq 16 16
          (fun u => ((((f12.getD u (0, (0, 0))).1 : ℤ) : ℝ) : ℂ))
          (fun t => ((((f12.getD t (0, (0, 0))).1 : ℤ) : ℝ) : ℂ)) w,
        cauchy_sum_range_mul_eq 16 16
          (fun u => ((((f12.getD u (0, (0, 0))).2.1 : ℤ) : ℝ) : ℂ))
          (fun t => ((((f12.getD t (0, (0, 0))).2.2 : ℤ) : ℝ) : ℂ)) w,
        ← sum_add_distrib]
    refine sum_congr rfl fun v hv => ?_
    rw [array_ofFn_getD _ v 0 (mem_range.1 hv)]
    dsimp only
    rw [sumInt_eq_sum_range]
    push_cast
    rw [sum_add_distrib, add_mul]
  rw [htap_sum]
  set U9 : ℂ := ∑ s ∈ range 9, (((uArr9.getD s 0 : ℤ) : ℝ) : ℂ) * w ^ s
  set thInt : ℝ := 2 * ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im +
    (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)
  have hU9_eq : U9 = w ^ 4 * (Complex.I * (thInt : ℂ)) := by
    have hs1 := sine_pair_unit_pow hwc (s1 : ℝ) 1 (by omega)
    have hs2 := sine_pair_unit_pow hwc (s2 : ℝ) 2 (by omega)
    have hs3 := sine_pair_unit_pow hwc (s3 : ℝ) 3 (by omega)
    have hs4 := sine_pair_unit_pow hwc (s4 : ℝ) 4 (by omega)
    simp only [pow_one] at hs1
    have hu0 : uArr9.getD 0 0 = -s4 := rfl
    have hu1 : uArr9.getD 1 0 = -s3 := rfl
    have hu2 : uArr9.getD 2 0 = -s2 := rfl
    have hu3 : uArr9.getD 3 0 = -s1 := rfl
    have hu4 : uArr9.getD 4 0 = 0 := rfl
    have hu5 : uArr9.getD 5 0 = s1 := rfl
    have hu6 : uArr9.getD 6 0 = s2 := rfl
    have hu7 : uArr9.getD 7 0 = s3 := rfl
    have hu8 : uArr9.getD 8 0 = s4 := rfl
    dsimp only [U9, thInt]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      hu0, hu1, hu2, hu3, hu4, hu5, hu6, hu7, hu8]
    push_cast at hs1 hs2 hs3 hs4 ⊢
    linear_combination hs1 + hs2 + hs3 + hs4
  set qAt : ℕ → ℤ := fun t =>
    let sLo := if t ≤ 8 then 0 else t - 8
    let sHi := min 8 t
    let cnt := sHi + 1 - sLo
    sumInt cnt fun off => uArr9.getD (sLo + off) 0 * uArr9.getD (t - (sLo + off)) 0
  have hq_sum : ∑ t ∈ range 17, (((qAt t : ℤ) : ℝ) : ℂ) * w ^ t = U9 ^ 2 := by
    dsimp only [U9, qAt]
    rw [sq, cauchy_sum_range_mul_eq 8 8
      (fun s => (((uArr9.getD s 0 : ℤ) : ℝ) : ℂ))
      (fun s => (((uArr9.getD s 0 : ℤ) : ℝ) : ℂ)) w]
    refine sum_congr rfl fun t _ => ?_
    dsimp only; rw [sumInt_eq_sum_range]; push_cast; rfl
  have hd8_sum : ∑ t ∈ range 17, ((((if t == 8 then sh44_c else 0 : ℤ) : ℝ) : ℂ) * w ^ t) =
      (4194304 : ℂ) ^ 2 * w ^ 8 := by
    unfold sh44_c
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      Nat.reduceBEq, ↓reduceIte, Bool.false_eq_true]
    push_cast; norm_num
  have hlin_sum : ∑ u ∈ range 17,
      ((((if decide (4 ≤ u ∧ u ≤ 12) then 5 * sh22_c * uArr9.getD (u - 4) 0 else 0 :
        ℤ) : ℝ) : ℂ) * w ^ u) =
      5 * (4194304 : ℂ) * w ^ 4 * U9 := by
    dsimp only [U9]; unfold sh22_c
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      Nat.reduceLeDiff, Nat.reduceSub, false_and, and_false, and_self,
      decide_false, decide_true, Bool.false_eq_true, ↓reduceIte]
    push_cast; ring
  have hf1 : ∑ u ∈ range 17, ((((f12.getD u (0, (0, 0))).1 : ℤ) : ℝ) : ℂ) * w ^ u =
      (4194304 : ℂ) ^ 2 * w ^ 8 + 5 * (4194304 : ℂ) * w ^ 4 * U9 + 15 * U9 ^ 2 := by
    have hsplit : ∀ u ∈ range 17,
        ((((f12.getD u (0, (0, 0))).1 : ℤ) : ℝ) : ℂ) * w ^ u =
        ((((if u == 8 then sh44_c else 0 : ℤ) : ℝ) : ℂ) * w ^ u +
          ((((if decide (4 ≤ u ∧ u ≤ 12) then 5 * sh22_c * uArr9.getD (u - 4) 0 else 0 :
            ℤ) : ℝ) : ℂ) * w ^ u)) +
          (15 : ℂ) * ((((qAt u : ℤ) : ℝ) : ℂ) * w ^ u) := fun u hu => by
      dsimp only [f12, qAt]
      rw [array_ofFn_getD _ u (0, (0, 0)) (mem_range.1 hu)]
      dsimp only; push_cast; ring
    rw [sum_congr rfl hsplit, sum_add_distrib, sum_add_distrib, ← mul_sum,
      hd8_sum, hlin_sum, hq_sum]
  have hf21 : ∑ u ∈ range 17, ((((f12.getD u (0, (0, 0))).2.1 : ℤ) : ℝ) : ℂ) * w ^ u =
      5 * U9 ^ 2 := by
    have hsplit : ∀ u ∈ range 17,
        ((((f12.getD u (0, (0, 0))).2.1 : ℤ) : ℝ) : ℂ) * w ^ u =
        (5 : ℂ) * ((((qAt u : ℤ) : ℝ) : ℂ) * w ^ u) := fun u hu => by
      dsimp only [f12, qAt]
      rw [array_ofFn_getD _ u (0, (0, 0)) (mem_range.1 hu)]
      dsimp only; push_cast; ring
    rw [sum_congr rfl hsplit, ← mul_sum, hq_sum]
  have hf22 : ∑ t ∈ range 17, ((((f12.getD t (0, (0, 0))).2.2 : ℤ) : ℝ) : ℂ) * w ^ t =
      5 * U9 ^ 2 - (4194304 : ℂ) ^ 2 * w ^ 8 := by
    have hsplit : ∀ t ∈ range 17,
        ((((f12.getD t (0, (0, 0))).2.2 : ℤ) : ℝ) : ℂ) * w ^ t =
        (5 : ℂ) * ((((qAt t : ℤ) : ℝ) : ℂ) * w ^ t) -
          ((((if t == 8 then sh44_c else 0 : ℤ) : ℝ) : ℂ) * w ^ t) := fun t ht => by
      dsimp only [f12, qAt]
      rw [array_ofFn_getD _ t (0, (0, 0)) (mem_range.1 ht)]
      dsimp only; push_cast; ring
    rw [sum_congr rfl hsplit, sum_sub_distrib, ← mul_sum, hq_sum, hd8_sum]
  rw [hf1, hf21, hf22, hU9_eq]
  have hI2 : Complex.I ^ 2 = -1 := Complex.I_sq
  have hI3 : Complex.I ^ 3 = -Complex.I := by
    calc Complex.I ^ 3 = Complex.I ^ 2 * Complex.I := by ring
      _ = -Complex.I := by rw [hI2]; ring
  have hI4 : Complex.I ^ 4 = 1 := by
    calc Complex.I ^ 4 = (Complex.I ^ 2) ^ 2 := by ring
      _ = 1 := by rw [hI2]; ring
  ring_nf
  simp only [hI2, hI3, hI4]
  ring

theorem norm_cayleySine4CellFn_le {uArr lut : Array ℕ} {sArr : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hsine : sine4BoundOK ((uArr.size - 1) * (uArr.size - 1)) sArr = true)
    (u : ℂ × ℂ) :
    ‖cayleySine4CellFn uArr lut sArr u‖ ≤ 1 := by
  unfold cayleySine4CellFn wideCellFn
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
    set s1 := (sArr.getD 0 #[]).getD cell 0
    set s2 := (sArr.getD 1 #[]).getD cell 0
    set s3 := (sArr.getD 2 #[]).getD cell 0
    set s4 := (sArr.getD 3 #[]).getD cell 0
    have hl1_le : 10 * (s1.natAbs + s2.natAbs + s3.natAbs + s4.natAbs) ≤ 4194304 := by
      unfold sine4BoundOK at hsine
      simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hsine
      exact hsine.2 cell hcell
    set taps := expandCellSine4_33 s1 s2 s3 s4
    have hsum36 : ∑ k ∈ range 36,
        wideCoeffC nCells (expandCayleySine4_88 nCells sArr).1
          (expandCayleySine4_88 nCells sArr).2 k cell * w ^ k =
        (w ^ 2 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
          ∑ v ∈ range 33, (((taps.getD v 0 : ℤ) : ℝ) : ℂ) * w ^ v := by
      have hget : ∀ k < 36,
          getWideCoeff nCells (expandCayleySine4_88 nCells sArr).1 k cell =
            (if decide (2 ≤ k ∧ k ≤ 34) then taps.getD (k - 2) 0 else 0) ∧
          getWideCoeff nCells (expandCayleySine4_88 nCells sArr).2 k cell = 0 := fun k hk => by
        have hidx : k * nCells + cell < 36 * nCells := by nlinarith
        have hdiv : (k * nCells + cell) / nCells = k := by
          rw [mul_comm k nCells, Nat.mul_add_div hnCells_pos, Nat.div_eq_of_lt hcell, add_zero]
        have hmod : (k * nCells + cell) % nCells = cell := by
          rw [mul_comm k nCells, Nat.mul_add_mod, Nat.mod_eq_of_lt hcell]
        unfold getWideCoeff expandCayleySine4_88
        dsimp only
        rw [array_ofFn_getD _ (k * nCells + cell) 0 hidx, hdiv, hmod]
        have hrep : (Array.replicate (36 * nCells) (0 : Int)).getD (k * nCells + cell) 0 = 0 := by
          rw [array_getD_lt_cayley _ _ _ (by simpa using hidx)]; simp
        rw [hrep]
        by_cases hk2 : 2 ≤ k ∧ k ≤ 34
        · simp only [decide_eq_true hk2, ↓reduceIte, and_true]
          rw [array_ofFn_getD _ cell (#[] : Array Int) hcell]
        · simp [decide_eq_false hk2]
      have hterm : ∀ k ∈ range 36,
          wideCoeffC nCells (expandCayleySine4_88 nCells sArr).1
            (expandCayleySine4_88 nCells sArr).2 k cell * w ^ k =
          if 2 ≤ k ∧ k ≤ 34 then
            (w ^ 2 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
              ((((taps.getD (k - 2) 0 : ℤ) : ℝ) : ℂ) * w ^ (k - 2))
          else 0 := fun k hk => by
        obtain ⟨hr, hi⟩ := hget k (mem_range.1 hk)
        unfold wideCoeffC
        rw [hr, hi]
        by_cases hk2 : 2 ≤ k ∧ k ≤ 34
        · rw [ite_eq_left hk2, decide_eq_true hk2]
          simp only [↓reduceIte, Int.cast_zero, Complex.ofReal_zero, zero_mul, add_zero]
          have hpow : w ^ k = w ^ 2 * w ^ (k - 2) := by rw [← pow_add]; congr 1; omega
          rw [hpow]; ring
        · rw [ite_eq_right hk2, decide_eq_false hk2]; simp
      rw [sum_congr rfl hterm, Finset.mul_sum]
      simp only [Finset.sum_range_succ, Finset.sum_range_zero]
      norm_num
    set thInt : ℝ := 2 * ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im +
      (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)
    set θ : ℝ := 5 * thInt / 4194304
    have hθ_abs : |θ| ≤ 1 := by
      dsimp only [θ]
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < 4194304), div_le_one (by positivity)]
      have him_le : ∀ m : ℕ, |(w ^ m).im| ≤ 1 := fun m => by
        have hm : ‖w ^ m‖ = 1 := by rw [norm_pow, hw, one_pow]
        exact (Complex.abs_im_le_norm _).trans_eq hm
      have b_term : ∀ (c : ℤ) (x : ℝ), |x| ≤ 1 → |(c : ℝ) * x| ≤ (c.natAbs : ℝ) :=
        fun c x hx => by
          have hc : |(c : ℝ)| = (c.natAbs : ℝ) := by
            rw [← Int.cast_natCast, ← Int.abs_eq_natAbs, Int.cast_abs]
          calc |(c : ℝ) * x| = |(c : ℝ)| * |x| := abs_mul _ _
            _ = (c.natAbs : ℝ) * |x| := by rw [hc]
            _ ≤ (c.natAbs : ℝ) * 1 := mul_le_mul_of_nonneg_left hx (Nat.cast_nonneg _)
            _ = (c.natAbs : ℝ) := mul_one _
      have hs1' := b_term s1 w.im (by simpa using him_le 1)
      have hs2' := b_term s2 (w ^ 2).im (him_le 2)
      have hs3' := b_term s3 (w ^ 3).im (him_le 3)
      have hs4' := b_term s4 (w ^ 4).im (him_le 4)
      have hsum_nat : 10 * ((s1.natAbs : ℝ) + s2.natAbs + s3.natAbs + s4.natAbs) ≤ 4194304 := by
        exact_mod_cast hl1_le
      dsimp only [thInt]
      have h52 : (5 : ℝ) * (2 * ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im +
          (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im)) =
          10 * ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im +
            (s3 : ℝ) * (w ^ 3).im + (s4 : ℝ) * (w ^ 4).im) := by ring
      rw [h52, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 10)]
      have t1 := abs_add_le ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im + (s3 : ℝ) * (w ^ 3).im)
        ((s4 : ℝ) * (w ^ 4).im)
      have t2 := abs_add_le ((s1 : ℝ) * w.im + (s2 : ℝ) * (w ^ 2).im) ((s3 : ℝ) * (w ^ 3).im)
      have t3 := abs_add_le ((s1 : ℝ) * w.im) ((s2 : ℝ) * (w ^ 2).im)
      linarith
    rw [hsum36, expandCellSine4_33_eval_eq s1 s2 s3 s4 hw]
    have hth_eq : (thInt : ℂ) = ((4194304 : ℂ) / 5) * (θ : ℂ) := by
      dsimp only [θ]; push_cast; ring
    have hw_cancel : conj w ^ 17 * w ^ 2 * w ^ 16 = w := by
      calc conj w ^ 17 * w ^ 2 * w ^ 16
          = conj w ^ 17 * w ^ 18 := by ring
        _ = (w * conj w) ^ 17 * w := by ring
        _ = w := by rw [hwc, one_pow, one_mul]
    have hpoly : (4194304 : ℂ) ^ 4 +
        10 * (4194304 : ℂ) ^ 3 * (Complex.I * (((4194304 : ℂ) / 5) * (θ : ℂ))) -
        50 * (4194304 : ℂ) ^ 2 * (((4194304 : ℂ) / 5) * (θ : ℂ)) ^ 2 -
        150 * (4194304 : ℂ) * Complex.I * (((4194304 : ℂ) / 5) * (θ : ℂ)) ^ 3 +
        250 * (((4194304 : ℂ) / 5) * (θ : ℂ)) ^ 4 =
      (4194304 : ℂ) ^ 4 * (((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
        Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3)) := by ring
    have hmain_eq : (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ *
        (ph u.2 * conj w ^ 17 * ((w ^ 2 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
          (w ^ 16 * ((4194304 : ℂ) ^ 4 +
            10 * (4194304 : ℂ) ^ 3 * (Complex.I * (thInt : ℂ)) -
            50 * (4194304 : ℂ) ^ 2 * (thInt : ℂ) ^ 2 -
            150 * (4194304 : ℂ) * Complex.I * (thInt : ℂ) ^ 3 +
            250 * (thInt : ℂ) ^ 4)))) =
        ph u.2 * w * (((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
          Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3)) := by
      rw [hth_eq, hpoly]
      calc (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ *
            (ph u.2 * conj w ^ 17 * ((w ^ 2 / (((2 : ℝ) ^ 24 : ℝ) : ℂ)) *
              (w ^ 16 * ((4194304 : ℂ) ^ 4 *
                (((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
                  Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3))))))
          = (ph u.2 * (conj w ^ 17 * w ^ 2 * w ^ 16)) *
              ((((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * (((2 : ℝ) ^ 24 : ℝ) : ℂ)⁻¹ * (4194304 : ℂ) ^ 4 *
                (((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
                  Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3))) := by
            rw [div_eq_mul_inv (w ^ 2)]; ring
        _ = ph u.2 * w * (((1 : ℂ) - 2 * (θ : ℂ) ^ 2 + (2 / 5 : ℂ) * (θ : ℂ) ^ 4) +
              Complex.I * (2 * (θ : ℂ) - (6 / 5 : ℂ) * (θ : ℂ) ^ 3)) := by
            rw [hw_cancel]; norm_num
    rw [hmain_eq, norm_mul, norm_mul, hph2, hw, one_mul, one_mul]
    exact norm_algQuartic_le_one hθ_abs

theorem memLp_cayleySine4CellFn {uArr lut : Array ℕ} {sArr : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hsine : sine4BoundOK ((uArr.size - 1) * (uArr.size - 1)) sArr = true) :
    MemLp (cayleySine4CellFn uArr lut sArr) 2 mu2 :=
  MemLp.of_bound (measurable_cayleySine4CellFn uArr lut sArr).aestronglyMeasurable 1
    (Filter.Eventually.of_forall (norm_cayleySine4CellFn_le hu hlut hsine))

def gScaledCayleySine4 (uArr : Array ℕ) (sArr : Array (Array Int)) (k j1 j2 : ℕ) : ℂ :=
  let mSigned : ℤ := (j1 : ℤ) - j2
  if -17 ≤ mSigned ∧ mSigned ≤ 18 then
    let idxM := (mSigned + 17).toNat
    let n1 := min j1 j2
    let n2 := min (k + 1 - j1) (k - j2)
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    let nBins := uArr.size - 1
    let pair := expandCayleySine4_88 (nBins * nBins) sArr
    (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * wideModeOverlap uArr uArr 17 pair.1 pair.2 idxM n1 n2 /
      (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ)
  else 0

private lemma integral_H2_cayleySine4CellFn_eq {uArr lut : Array ℕ}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (sArr : Array (Array Int)) (k j1 j2 : ℕ) (_hj1 : j1 ≤ k + 1) (_hj2 : j2 ≤ k) :
    ∫ w, conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) *
        cayleySine4CellFn uArr lut sArr w ∂mu2 =
      ((k.factorial : ℕ) : ℂ) * gScaledCayleySine4 uArr sArr k j1 j2 := by
  have hch : j1 + (k + 1 - j1) = j2 + (k - j2) + 1 := by omega
  set nBins := uArr.size - 1
  set pair := expandCayleySine4_88 (nBins * nBins) sArr
  have hmul : (fun w => conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) *
        cayleySine4CellFn uArr lut sArr w) =
      fun w => (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ *
        (conj (H2 ((j1, j2), (k + 1 - j1, k - j2)) w) *
          wideCellFn uArr uArr lut lut 36 17 pair.1 pair.2 w) := by
    funext w; unfold cayleySine4CellFn; dsimp only [nBins, pair]; ring
  rw [hmul, integral_const_mul,
    integral_H2_wideCellFn_charge_one hu hu hlut hlut 36 17 pair.1 pair.2 hch]
  dsimp only [gScaledCayleySine4, nBins, pair]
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
    rw [hfacC]; field_simp; norm_num
  · rw [ite_eq_right (by omega), ite_eq_right hrange]; simp

private theorem cayleySine4_smoothed_energy_eq {ct st se ce : ℝ} (hd : ct ^ 2 + st ^ 2 = 1)
    (he : se ^ 2 + ce ^ 2 = 1) {uArr lut : Array ℕ} {sArr : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hsine : sine4BoundOK ((uArr.size - 1) * (uArr.size - 1)) sArr = true)
    {d1 d2 : ℕ} (hodd : (d1 + d2) % 2 = 1) :
    let G := (memLp_smoothMap ct st se ce (measurable_cayleySine4CellFn uArr lut sArr)
      (norm_cayleySine4CellFn_le hu hlut hsine)).toLp
        (smoothMap ct st se ce (cayleySine4CellFn uArr lut sArr))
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
                  gScaledCayleySine4 uArr sArr k j1 j2 *
                    ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ)‖ ^ 2 /
            (k + 1 : ℝ)
        else 0 := by
  dsimp only
  set F := cayleySine4CellFn uArr lut sArr
  set hLP := memLp_smoothMap ct st se ce (measurable_cayleySine4CellFn uArr lut sArr)
    (norm_cayleySine4CellFn_le hu hlut hsine)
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
          (fun _ v hc' => cayleySine4CellFn_rot2 uArr lut sArr hc' v) hc x) hch]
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
  rw [hint, integral_H2_smoothMap hd he (measurable_cayleySine4CellFn uArr lut sArr)
    (norm_cayleySine4CellFn_le hu hlut hsine)]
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
              gScaledCayleySine4 uArr sArr k j1 j2 *
                ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ) := by
    rw [show k + 1 + 1 = k + 2 from rfl, mul_sum]
    refine sum_congr rfl fun j1 hj1 => ?_
    rw [mul_sum, mul_sum]
    refine sum_congr rfl fun j2 hj2 => ?_
    rw [integral_H2_cayleySine4CellFn_eq hu hlut sArr k j1 j2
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
  have h1 : (((fac2 ((p1, q1), (p2, q2)) : ℕ) : ℝ)⁻¹ * ((k.factorial : ℕ) : ℝ) ^ 2) *
      (k + 1 : ℝ) = (((k + 1).choose p1 * k.choose q1 : ℕ) : ℝ) := by
    rw [inv_mul_eq_div, div_mul_eq_mul_div, div_eq_iff hfac2_ne]; linarith [hbinomR]
  set S := ‖∑ j1 ∈ range (k + 2),
      ((bCoeff ct (-(se * st)) st (se * ct) p1 p2 j1 : ℝ) : ℂ) *
        ∑ j2 ∈ range (k + 1),
          gScaledCayleySine4 uArr sArr k j1 j2 *
            ((bCoeff ct (-(se * st)) st (se * ct) q1 q2 j2 : ℝ) : ℂ)‖ ^ 2
  linear_combination S * h1

/-- Core algebraic unit-disk identity for the 3-harmonic phase factor:
for `θ ∈ [-1, 1]`, `‖(1 + i θ) (1 - θ² / 2)‖² = 1 - (3/4) θ⁴ + (1/4) θ⁶ ≤ 1`. -/
theorem norm_algPhase3_le_one {θ : ℝ} (hθ : |θ| ≤ 1) :
    ‖((1 : ℂ) + Complex.I * (θ : ℂ)) * (1 - (θ : ℂ) ^ 2 / 2)‖ ≤ 1 := by
  have hsq : ‖((1 : ℂ) + Complex.I * (θ : ℂ)) * (1 - (θ : ℂ) ^ 2 / 2)‖ ^ 2 =
      1 - θ ^ 4 * (3 - θ ^ 2) / 4 := by
    rw [norm_mul, mul_pow, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
    have h1 : Complex.normSq ((1 : ℂ) + Complex.I * (θ : ℂ)) = 1 + θ ^ 2 := by
      rw [Complex.normSq_apply]; simp; ring
    have h2 : Complex.normSq (1 - (θ : ℂ) ^ 2 / 2) = (1 - θ ^ 2 / 2) ^ 2 := by
      have hc : (1 : ℂ) - (θ : ℂ) ^ 2 / 2 = ((1 - θ ^ 2 / 2 : ℝ) : ℂ) := by push_cast; rfl
      rw [hc, Complex.normSq_ofReal]; ring
    rw [h1, h2]; ring
  have hθ2 : θ ^ 2 ≤ 1 := by
    have := sq_le_sq.2 (by simpa using hθ : |θ| ≤ |1|)
    linarith
  have hθ4 : 0 ≤ θ ^ 4 := by positivity
  have hle : 1 - θ ^ 4 * (3 - θ ^ 2) / 4 ≤ 1 ^ 2 := by nlinarith
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) (by norm_num : 2 ≠ 0)).1
    (hsq.trans_le hle)

/-- 78-bit (`2⁷⁸ = 2⁵⁴ · 2²⁴`, `82` modes `mCenter = 40`) phase-corrected wide tiger map. -/
def wideCellFn78 (u1 u2 lut1 lut2 : Array ℕ) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (u : ℂ × ℂ) : ℂ :=
  let nCells := (u1.size - 1) * (u2.size - 1)
  let pair78 := expandWidePhase78 nCells cre32 cim32 ph15
  (((2 : ℝ) ^ 54 : ℝ) : ℂ)⁻¹ * wideCellFn u1 u2 lut1 lut2 82 40 pair78.1 pair78.2 u

theorem measurable_wideCellFn78 (u1 u2 lut1 lut2 : Array ℕ) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) :
    Measurable (wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15) :=
  measurable_const.mul (measurable_wideCellFn _ _ _ _ _ _ _ _)

theorem wideCellFn78_rot2 (u1 u2 lut1 lut2 : Array ℕ) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15 (rot2 c u) =
      c * wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15 u := by
  simp only [wideCellFn78, wideCellFn_rot2 _ _ _ _ _ _ _ _ hc u]
  ring

private lemma phase_pair_unit_pow {w : ℂ} (hwc : w * conj w = 1) (a b : ℝ) (k : ℕ) (hk : k ≤ 3) :
    (((b : ℂ) + (a : ℂ) * Complex.I) * w ^ (3 - k)) +
      ((-(b : ℂ) + (a : ℂ) * Complex.I) * w ^ (3 + k)) =
      w ^ 3 * (Complex.I * ((2 * (a * (w ^ k).re - b * (w ^ k).im) : ℝ) : ℂ)) := by
  have hw_pow : w ^ k * conj (w ^ k) = 1 := by rw [map_pow, ← mul_pow, hwc, one_pow]
  have h1 : w ^ (3 - k) = w ^ 3 * conj (w ^ k) := by
    have hsplit : w ^ 3 = w ^ (3 - k) * w ^ k := by rw [← pow_add]; congr 1; omega
    calc w ^ (3 - k) = w ^ (3 - k) * (w ^ k * conj (w ^ k)) := by rw [hw_pow, mul_one]
      _ = (w ^ (3 - k) * w ^ k) * conj (w ^ k) := by ring
      _ = w ^ 3 * conj (w ^ k) := by rw [← hsplit]
  have h2 : w ^ (3 + k) = w ^ 3 * w ^ k := pow_add w 3 k
  rw [h1, h2]
  have hz : ∀ z : ℂ, ((b : ℂ) + (a : ℂ) * Complex.I) * conj z +
      (-(b : ℂ) + (a : ℂ) * Complex.I) * z =
      Complex.I * ((2 * (a * z.re - b * z.im) : ℝ) : ℂ) := fun z => by
    apply Complex.ext <;> simp
    ring
  linear_combination w ^ 3 * hz (w ^ k)

private lemma expandCellPhase19_eval_eq (d0 a1 b1 a2 b2 a3 b3 : Int) {w : ℂ} (hw : ‖w‖ = 1) :
    let fac := expandCellPhase19 d0 a1 b1 a2 b2 a3 b3
    let thInt : ℝ := (d0 : ℝ) +
      2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
        (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im)
    ∑ s ∈ range 19,
        ((((fac.getD s (0, 0)).1 : ℤ) : ℝ) : ℂ) * w ^ s +
      ∑ s ∈ range 19,
        ((((fac.getD s (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I * w ^ s =
      w ^ 9 * (((32768 : ℂ) + Complex.I * (thInt : ℂ)) *
        (2 * (32768 : ℂ) ^ 2 - (thInt : ℂ) ^ 2)) := by
  have hwc : w * conj w = 1 := by
    rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
  dsimp only [expandCellPhase19]
  set ur : Array Int := #[b3, b2, b1, 0, -b1, -b2, -b3]
  set ui : Array Int := #[a3, a2, a1, d0, a1, a2, a3]
  set ur' : Array Int := #[b3, b2, b1, sh15_c, -b1, -b2, -b3]
  set vp : Array (Int × Int) := Array.ofFn fun (tIdx : Fin 13) =>
    let t := tIdx.val
    let sLo := if t ≤ 6 then 0 else t - 6
    let sHi := min 6 t
    let cnt := sHi + 1 - sLo
    let qr := sumInt cnt fun off =>
      let s := sLo + off; let r := t - s
      ur.getD s 0 * ur.getD r 0 - ui.getD s 0 * ui.getD r 0
    let qi := sumInt cnt fun off =>
      let s := sLo + off; let r := t - s
      ur.getD s 0 * ui.getD r 0 + ui.getD s 0 * ur.getD r 0
    ((if t == 6 then 2 * sh15_c * sh15_c else 0) + qr, qi)
  set out19 : Array (Int × Int) := Array.ofFn fun (vIdx : Fin 19) =>
    let v := vIdx.val
    let sLo := if v ≤ 12 then 0 else v - 12
    let sHi := min 6 v
    let cnt := sHi + 1 - sLo
    let kr := sumInt cnt fun off =>
      let s := sLo + off; let t := v - s; let p2 := vp.getD t (0, 0)
      ur'.getD s 0 * p2.1 - ui.getD s 0 * p2.2
    let ki := sumInt cnt fun off =>
      let s := sLo + off; let t := v - s; let p2 := vp.getD t (0, 0)
      ur'.getD s 0 * p2.2 + ui.getD s 0 * p2.1
    (kr, ki)
  rw [← sum_add_distrib]
  have hcomb :
      ∑ v ∈ range 19,
        (((((out19.getD v (0, 0)).1 : ℤ) : ℝ) : ℂ) * w ^ v +
          ((((out19.getD v (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I * w ^ v) =
      (∑ s ∈ range 7,
        ((((ur'.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ s) *
      (∑ t ∈ range 13,
        (((((vp.getD t (0, 0)).1 : ℤ) : ℝ) : ℂ) +
          ((((vp.getD t (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ t) := by
    rw [cauchy_sum_range_mul_eq 6 12
      (fun s => ((((ur'.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I))
      (fun t => (((((vp.getD t (0, 0)).1 : ℤ) : ℝ) : ℂ) +
        ((((vp.getD t (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I)) w]
    refine sum_congr rfl fun v hv => ?_
    dsimp only [out19]
    rw [array_ofFn_getD _ v (0, 0) (mem_range.1 hv)]
    dsimp only
    rw [sumInt_eq_sum_range, sumInt_eq_sum_range]
    push_cast
    rw [← add_mul, Finset.sum_mul, ← sum_add_distrib]
    refine congrArg (· * w ^ v) (sum_congr rfl fun off _ => ?_)
    linear_combination
      ((((ui.getD ((if v ≤ 12 then 0 else v - 12) + off) 0 : ℤ) : ℝ) : ℂ) *
        ((((vp.getD (v - ((if v ≤ 12 then 0 else v - 12) + off)) (0, 0)).2 : ℤ) : ℝ) : ℂ)) *
        (-Complex.I_sq)
  rw [hcomb]
  set U7 : ℂ := ∑ s ∈ range 7,
    ((((ur.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ s
  set thInt : ℝ := (d0 : ℝ) +
    2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
      (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
      (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im)
  have hU7_eq : U7 = w ^ 3 * (Complex.I * (thInt : ℂ)) := by
    have hp1 := phase_pair_unit_pow hwc (a1 : ℝ) (b1 : ℝ) 1 (by omega)
    have hp2 := phase_pair_unit_pow hwc (a2 : ℝ) (b2 : ℝ) 2 (by omega)
    have hp3 := phase_pair_unit_pow hwc (a3 : ℝ) (b3 : ℝ) 3 (by omega)
    simp only [pow_one] at hp1
    have hr0 : ur.getD 0 0 = b3 := rfl; have hi0 : ui.getD 0 0 = a3 := rfl
    have hr1 : ur.getD 1 0 = b2 := rfl; have hi1 : ui.getD 1 0 = a2 := rfl
    have hr2 : ur.getD 2 0 = b1 := rfl; have hi2 : ui.getD 2 0 = a1 := rfl
    have hr3 : ur.getD 3 0 = 0 := rfl; have hi3 : ui.getD 3 0 = d0 := rfl
    have hr4 : ur.getD 4 0 = -b1 := rfl; have hi4 : ui.getD 4 0 = a1 := rfl
    have hr5 : ur.getD 5 0 = -b2 := rfl; have hi5 : ui.getD 5 0 = a2 := rfl
    have hr6 : ur.getD 6 0 = -b3 := rfl; have hi6 : ui.getD 6 0 = a3 := rfl
    dsimp only [U7, thInt]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      hr0, hi0, hr1, hi1, hr2, hi2, hr3, hi3, hr4, hi4, hr5, hi5, hr6, hi6]
    push_cast at hp1 hp2 hp3 ⊢
    linear_combination hp1 + hp2 + hp3
  have hU7'_eq : (∑ s ∈ range 7,
      ((((ur'.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ s) =
      (32768 : ℂ) * w ^ 3 + U7 := by
    dsimp only [U7, ur', ur, sh15_c]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add]
    have h0 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 0 0 = b3 := rfl
    have h1 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 1 0 = b2 := rfl
    have h2 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 2 0 = b1 := rfl
    have h3 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 3 0 = 32768 := rfl
    have h4 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 4 0 = -b1 := rfl
    have h5 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 5 0 = -b2 := rfl
    have h6 : (#[b3, b2, b1, (32768 : Int), -b1, -b2, -b3] : Array Int).getD 6 0 = -b3 := rfl
    have g0 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 0 0 = b3 := rfl
    have g1 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 1 0 = b2 := rfl
    have g2 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 2 0 = b1 := rfl
    have g3 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 3 0 = 0 := rfl
    have g4 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 4 0 = -b1 := rfl
    have g5 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 5 0 = -b2 := rfl
    have g6 : (#[b3, b2, b1, (0 : Int), -b1, -b2, -b3] : Array Int).getD 6 0 = -b3 := rfl
    rw [h0, h1, h2, h3, h4, h5, h6, g0, g1, g2, g3, g4, g5, g6]
    push_cast; ring
  have hvp_eq : (∑ t ∈ range 13,
      (((((vp.getD t (0, 0)).1 : ℤ) : ℝ) : ℂ) +
        ((((vp.getD t (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ t) =
      2 * (32768 : ℂ) ^ 2 * w ^ 6 + U7 ^ 2 := by
    have hsq : U7 ^ 2 = ∑ t ∈ range 13,
        (let sLo := if t ≤ 6 then 0 else t - 6
         let sHi := min 6 t
         let cnt := sHi + 1 - sLo
         ((((sumInt cnt fun off =>
           ur.getD (sLo + off) 0 * ur.getD (t - (sLo + off)) 0 -
             ui.getD (sLo + off) 0 * ui.getD (t - (sLo + off)) 0 : ℤ) : ℝ) : ℂ) +
          (((sumInt cnt fun off =>
           ur.getD (sLo + off) 0 * ui.getD (t - (sLo + off)) 0 +
             ui.getD (sLo + off) 0 * ur.getD (t - (sLo + off)) 0 : ℤ) : ℝ) : ℂ) *
            Complex.I)) * w ^ t := by
      dsimp only [U7]
      rw [sq, cauchy_sum_range_mul_eq 6 6
        (fun s => ((((ur.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I))
        (fun s => ((((ur.getD s 0 : ℤ) : ℝ) : ℂ) + (((ui.getD s 0 : ℤ) : ℝ) : ℂ) * Complex.I)) w]
      refine sum_congr rfl fun t _ => ?_
      dsimp only
      rw [sumInt_eq_sum_range, sumInt_eq_sum_range]
      push_cast
      refine congrArg (· * w ^ t) ?_
      rw [Finset.sum_mul, ← sum_add_distrib]
      refine sum_congr rfl fun off _ => ?_
      linear_combination
        ((((ui.getD ((if t ≤ 6 then 0 else t - 6) + off) 0 : ℤ) : ℝ) : ℂ) *
          (((ui.getD (t - ((if t ≤ 6 then 0 else t - 6) + off)) 0 : ℤ) : ℝ) : ℂ)) *
          Complex.I_sq
    rw [hsq]
    have hsplit : ∀ t ∈ range 13,
        (((((vp.getD t (0, 0)).1 : ℤ) : ℝ) : ℂ) +
          ((((vp.getD t (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ t =
        ((((if t == 6 then 2 * sh15_c * sh15_c else 0 : ℤ) : ℝ) : ℂ) * w ^ t) +
        (let sLo := if t ≤ 6 then 0 else t - 6
         let sHi := min 6 t
         let cnt := sHi + 1 - sLo
         ((((sumInt cnt fun off =>
           ur.getD (sLo + off) 0 * ur.getD (t - (sLo + off)) 0 -
             ui.getD (sLo + off) 0 * ui.getD (t - (sLo + off)) 0 : ℤ) : ℝ) : ℂ) +
          (((sumInt cnt fun off =>
           ur.getD (sLo + off) 0 * ui.getD (t - (sLo + off)) 0 +
             ui.getD (sLo + off) 0 * ur.getD (t - (sLo + off)) 0 : ℤ) : ℝ) : ℂ) *
            Complex.I)) * w ^ t := fun t ht => by
      dsimp only [vp]
      rw [array_ofFn_getD _ t (0, 0) (mem_range.1 ht)]
      dsimp only; push_cast; ring
    rw [sum_congr rfl hsplit, sum_add_distrib]
    refine congrArg (· + _) ?_
    unfold sh15_c
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
      Nat.reduceBEq, ↓reduceIte, Bool.false_eq_true]
    push_cast; norm_num
  rw [hU7'_eq, hvp_eq, hU7_eq]
  linear_combination (w ^ 9 * ((32768 : ℂ) + Complex.I * (thInt : ℂ)) * (thInt : ℂ) ^ 2) *
    Complex.I_sq

theorem norm_wideCellFn78_le {u1 u2 lut1 lut2 : Array ℕ}
    {cre32 cim32 qre32 qim32 : Array Int} {ph15 : Array (Array Int)}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide32 64 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 qre32 qim32 = true)
    (hph : phase3BoundOK ((u1.size - 1) * (u2.size - 1)) ph15 = true)
    (u : ℂ × ℂ) :
    ‖wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15 u‖ ≤ 1 := by
  have hbase_le : ‖wideCellFn32 u1 u2 lut1 lut2 64 31 cre32 cim32 u‖ ≤ 1 :=
    norm_wideCellFn32_le hu1 hu2 hlut1 hlut2 hsos u
  unfold wideCellFn32 wideCellFn at hbase_le
  unfold wideCellFn78 wideCellFn
  dsimp only at hbase_le ⊢
  split_ifs at hbase_le ⊢ with h
  · simp
  · push Not at h
    obtain ⟨hz1, hz2, hr1, hr2⟩ := h
    have hph1 : ‖ph u.1‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz1)]
    have hph2 : ‖ph u.2‖ = 1 := by simp [ph, div_self (norm_ne_zero_iff.2 hz2)]
    set w := ph u.1 * conj (ph u.2)
    have hw : ‖w‖ = 1 := by rw [norm_mul, Complex.norm_conj, hph1, hph2, mul_one]
    have hwc : w * conj w = 1 := by
      rw [mul_comm, ← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hw]; simp
    have hb1 := (dyadBin256_spec hu1 hlut1 hr1).1
    have hb2 := (dyadBin256_spec hu2 hlut2 hr2).1
    set n1Bins := u1.size - 1
    set n2Bins := u2.size - 1
    set nCells := n1Bins * n2Bins
    set cell := wideCellIdx n2Bins lut1 lut2 u.1 u.2
    have hcell : cell < nCells := by dsimp only [cell, wideCellIdx, nCells]; nlinarith
    have hnCells_pos : 0 < nCells := by omega
    set d0 := (ph15.getD 0 #[]).getD cell 0
    set a1 := (ph15.getD 1 #[]).getD cell 0
    set b1 := (ph15.getD 2 #[]).getD cell 0
    set a2 := (ph15.getD 3 #[]).getD cell 0
    set b2 := (ph15.getD 4 #[]).getD cell 0
    set a3 := (ph15.getD 5 #[]).getD cell 0
    set b3 := (ph15.getD 6 #[]).getD cell 0
    have hl1_le : d0.natAbs +
        2 * (a1.natAbs + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs) ≤ 32768 := by
      unfold phase3BoundOK at hph
      simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range, decide_eq_true_eq] at hph
      exact hph.2 cell hcell
    set fac := expandCellPhase19 d0 a1 b1 a2 b2 a3 b3
    have hsum82 : ∑ m ∈ range 82,
        wideCoeffC nCells (expandWidePhase78 nCells cre32 cim32 ph15).1
          (expandWidePhase78 nCells cre32 cim32 ph15).2 m cell * w ^ m =
        (∑ s ∈ range 19,
          (((((fac.getD s (0, 0)).1 : ℤ) : ℝ) : ℂ) +
            ((((fac.getD s (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ s) *
        (∑ t ∈ range 64, wideCoeffC nCells cre32 cim32 t cell * w ^ t) := by
      rw [cauchy_sum_range_mul_eq 18 63
        (fun s => (((((fac.getD s (0, 0)).1 : ℤ) : ℝ) : ℂ) +
          ((((fac.getD s (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I))
        (fun t => wideCoeffC nCells cre32 cim32 t cell) w]
      refine sum_congr rfl fun m hm => ?_
      have hm_lt : m < 82 := mem_range.1 hm
      have hidx : m * nCells + cell < 82 * nCells := by nlinarith
      have hdiv : (m * nCells + cell) / nCells = m := by
        rw [mul_comm m nCells, Nat.mul_add_div hnCells_pos, Nat.div_eq_of_lt hcell, add_zero]
      have hmod : (m * nCells + cell) % nCells = cell := by
        rw [mul_comm m nCells, Nat.mul_add_mod, Nat.mod_eq_of_lt hcell]
      unfold wideCoeffC getWideCoeff expandWidePhase78
      dsimp only
      rw [array_ofFn_getD _ (m * nCells + cell) 0 hidx,
        array_ofFn_getD _ (m * nCells + cell) 0 hidx, hdiv, hmod,
        array_ofFn_getD _ cell #[] hcell, array_ofFn_getD _ m (0, 0) hm_lt]
      dsimp only
      rw [array_ofFn_getD _ cell #[] hcell, sumInt_eq_sum_range, sumInt_eq_sum_range]
      simp_rw [mulSkipZero_eq]
      push_cast
      refine congrArg (· * w ^ m) ?_
      rw [div_eq_mul_inv, add_mul, mul_right_comm _ Complex.I _,
        Finset.sum_mul, Finset.sum_mul, Finset.sum_mul, ← sum_add_distrib]
      refine sum_congr rfl fun off _ => ?_
      unfold getWideCoeff
      dsimp only [fac, d0, a1, b1, a2, b2, a3, b3]
      rw [div_eq_mul_inv]
      ring_nf
      simp only [Complex.I_sq]
      ring
    have hfac_eval : (∑ s ∈ range 19,
        (((((fac.getD s (0, 0)).1 : ℤ) : ℝ) : ℂ) +
          ((((fac.getD s (0, 0)).2 : ℤ) : ℝ) : ℂ) * Complex.I) * w ^ s) =
        w ^ 9 * (((32768 : ℂ) + Complex.I *
          (((d0 : ℝ) + 2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
            (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
            (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im) : ℝ) : ℂ)) *
          (2 * (32768 : ℂ) ^ 2 -
            (((d0 : ℝ) + 2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
              (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
              (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im) : ℝ) : ℂ) ^ 2)) := by
      rw [← expandCellPhase19_eval_eq d0 a1 b1 a2 b2 a3 b3 hw, ← sum_add_distrib]
      exact sum_congr rfl fun s _ => by ring
    set thInt : ℝ := (d0 : ℝ) +
      2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
        (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im)
    set θ : ℝ := thInt / 32768
    have hθ_abs : |θ| ≤ 1 := by
      dsimp only [θ]
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < 32768), div_le_one (by positivity)]
      have hre_le : ∀ m : ℕ, |(w ^ m).re| ≤ 1 ∧ |(w ^ m).im| ≤ 1 := fun m => by
        have hm : ‖w ^ m‖ = 1 := by rw [norm_pow, hw, one_pow]
        exact ⟨(Complex.abs_re_le_norm _).trans_eq hm, (Complex.abs_im_le_norm _).trans_eq hm⟩
      have b_term : ∀ (c : ℤ) (x : ℝ), |x| ≤ 1 → |(c : ℝ) * x| ≤ (c.natAbs : ℝ) :=
        fun c x hx => by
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
          32768 := by exact_mod_cast hl1_le
      dsimp only [thInt]
      have t1 := abs_add_le (d0 : ℝ) (2 * ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im +
        (a3 : ℝ) * (w ^ 3).re - (b3 : ℝ) * (w ^ 3).im))
      rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 2)] at t1
      have t2 := abs_sub ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im + (a3 : ℝ) * (w ^ 3).re)
        ((b3 : ℝ) * (w ^ 3).im)
      have t3 := abs_add_le ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im +
        (a2 : ℝ) * (w ^ 2).re - (b2 : ℝ) * (w ^ 2).im) ((a3 : ℝ) * (w ^ 3).re)
      have t4 := abs_sub ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im + (a2 : ℝ) * (w ^ 2).re)
        ((b2 : ℝ) * (w ^ 2).im)
      have t5 := abs_add_le ((a1 : ℝ) * w.re - (b1 : ℝ) * w.im) ((a2 : ℝ) * (w ^ 2).re)
      have t6 := abs_sub ((a1 : ℝ) * w.re) ((b1 : ℝ) * w.im)
      linarith
    rw [hsum82, hfac_eval]
    have hth_eq : (thInt : ℂ) = (32768 : ℂ) * (θ : ℂ) := by
      dsimp only [θ]; push_cast; ring
    have hw_cancel : conj w ^ 40 * w ^ 9 = conj w ^ 31 := by
      calc conj w ^ 40 * w ^ 9 = conj w ^ 31 * (w * conj w) ^ 9 := by ring
        _ = conj w ^ 31 := by rw [hwc, one_pow, mul_one]
    have hprod_eq :
        (((2 : ℝ) ^ 54 : ℝ) : ℂ)⁻¹ *
          (ph u.2 * conj w ^ 40 *
            ((w ^ 9 * (((32768 : ℂ) + Complex.I * (thInt : ℂ)) *
              (2 * (32768 : ℂ) ^ 2 - (thInt : ℂ) ^ 2))) *
              ∑ t ∈ range 64, wideCoeffC nCells cre32 cim32 t cell * w ^ t)) =
        (((256 : ℝ) : ℂ)⁻¹ *
          (ph u.2 * conj w ^ 31 * ∑ t ∈ range 64, wideCoeffC nCells cre32 cim32 t cell * w ^ t)) *
        (((1 : ℂ) + Complex.I * (θ : ℂ)) * (1 - (θ : ℂ) ^ 2 / 2)) := by
      rw [hth_eq]
      calc (((2 : ℝ) ^ 54 : ℝ) : ℂ)⁻¹ *
            (ph u.2 * conj w ^ 40 *
              ((w ^ 9 * (((32768 : ℂ) + Complex.I * ((32768 : ℂ) * (θ : ℂ))) *
                (2 * (32768 : ℂ) ^ 2 - ((32768 : ℂ) * (θ : ℂ)) ^ 2))) *
                ∑ t ∈ range 64, wideCoeffC nCells cre32 cim32 t cell * w ^ t))
          = (ph u.2 * (conj w ^ 40 * w ^ 9) *
              ∑ t ∈ range 64, wideCoeffC nCells cre32 cim32 t cell * w ^ t) *
            ((((2 : ℝ) ^ 54 : ℝ) : ℂ)⁻¹ * (2 * (32768 : ℂ) ^ 3) *
              (((1 : ℂ) + Complex.I * (θ : ℂ)) * (1 - (θ : ℂ) ^ 2 / 2))) := by ring
        _ = _ := by rw [hw_cancel]; norm_num; ring
    rw [hprod_eq, norm_mul]
    simpa only [one_mul] using
      mul_le_mul hbase_le (norm_algPhase3_le_one hθ_abs) (norm_nonneg _) zero_le_one

theorem memLp_wideCellFn78 {u1 u2 lut1 lut2 : Array ℕ}
    {cre32 cim32 qre32 qim32 : Array Int} {ph15 : Array (Array Int)}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide32 64 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 qre32 qim32 = true)
    (hph : phase3BoundOK ((u1.size - 1) * (u2.size - 1)) ph15 = true) :
    MemLp (wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15) 2 mu2 :=
  MemLp.of_bound (measurable_wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15).aestronglyMeasurable 1
    (Filter.Eventually.of_forall (norm_wideCellFn78_le hu1 hu2 hlut1 hlut2 hsos hph))

def muTigWideOf78 (u1 u2 : Array ℕ) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (k : ℕ) : ℝ :=
  let nCells := (u1.size - 1) * (u2.size - 1)
  let pair78 := expandWidePhase78 nCells cre32 cim32 ph15
  ((2 : ℝ) ^ 108)⁻¹ * muTigWideOf u1 u2 82 40 pair78.1 pair78.2 k

private lemma memLp_raw_of_wide78 {u1 u2 lut1 lut2 : Array ℕ}
    {cre32 cim32 qre32 qim32 : Array Int} {ph15 : Array (Array Int)}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide32 64 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 qre32 qim32 = true)
    (hph : phase3BoundOK ((u1.size - 1) * (u2.size - 1)) ph15 = true) :
    let pair78 := expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15
    MemLp (wideCellFn u1 u2 lut1 lut2 82 40 pair78.1 pair78.2) 2 mu2 := by
  dsimp only
  set pair78 := expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15
  refine MemLp.of_bound
    (measurable_wideCellFn u1 u2 lut1 lut2 82 40 pair78.1 pair78.2).aestronglyMeasurable
    ((2 : ℝ) ^ 54) (Filter.Eventually.of_forall fun u => ?_)
  have h1 := norm_wideCellFn78_le hu1 hu2 hlut1 hlut2 hsos hph u
  have heq : wideCellFn u1 u2 lut1 lut2 82 40 pair78.1 pair78.2 u =
      (((2 : ℝ) ^ 54 : ℝ) : ℂ) * wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15 u := by
    unfold wideCellFn78; dsimp only [pair78]; rw [← mul_assoc]; norm_num
  rw [heq, norm_mul, Complex.norm_of_nonneg (by positivity)]
  nlinarith

theorem tig_bivarKernel_eq_wide78 {u1 u2 lut1 lut2 : Array ℕ}
    {cre32 cim32 qre32 qim32 : Array Int} {ph15 : Array (Array Int)}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hsos : sosAllOKWide32 64 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 qre32 qim32 = true)
    (hph : phase3BoundOK ((u1.size - 1) * (u2.size - 1)) ph15 = true)
    (R : ℝ[X]) (j : ℕ) :
    bivarKernel (-R) R (energy ((memLp_wideCellFn78 hu1 hu2 hlut1 hlut2 hsos hph).toLp
      (wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15))) j =
      bivarKernel R 0 (onedTable (muTigWideOf78 u1 u2 cre32 cim32 ph15)) j := by
  set pair78 := expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15
  set hLP78 := memLp_wideCellFn78 hu1 hu2 hlut1 hlut2 hsos hph
  set hLP24 := memLp_raw_of_wide78 hu1 hu2 hlut1 hlut2 hsos hph
  set G78 := hLP78.toLp (wideCellFn78 u1 u2 lut1 lut2 cre32 cim32 ph15)
  set G24 := hLP24.toLp (wideCellFn u1 u2 lut1 lut2 82 40 pair78.1 pair78.2)
  have hG_eq : G78 = ((((2 : ℝ) ^ 54)⁻¹ : ℝ) : ℂ) • G24 := by
    rw [← sub_eq_zero, Lp.eq_zero_iff_ae_eq_zero]
    filter_upwards [Lp.coeFn_sub G78 (((((2 : ℝ) ^ 54)⁻¹ : ℝ) : ℂ) • G24),
      hLP78.coeFn_toLp, Lp.coeFn_smul ((((2 : ℝ) ^ 54)⁻¹ : ℝ) : ℂ) G24,
      hLP24.coeFn_toLp] with u hsub hu78 hus hu24
    rw [Pi.zero_apply, hsub, Pi.sub_apply, hu78, hus, Pi.smul_apply, hu24, smul_eq_mul]
    unfold wideCellFn78; dsimp only [pair78]; push_cast; exact sub_self _
  have hen : energy G78 = fun p => ((2 : ℝ) ^ 108)⁻¹ * energy G24 p := by
    funext p
    rw [energy_eq_sum_bidegFinset, energy_eq_sum_bidegFinset, Finset.mul_sum, hG_eq]
    refine sum_congr rfl fun i _ => ?_
    rw [inner_smul_right, norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]
    norm_num
  have hbk : bivarKernel (-R) R (energy G78) j =
      ((2 : ℝ) ^ 108)⁻¹ * bivarKernel (-R) R (energy G24) j := by
    rw [hen]; unfold bivarKernel; simp_rw [mul_assoc]; exact tsum_mul_left
  rw [hbk, tig_bivarKernel_eq_wide_of_memLp hu1 hu2 hlut1 hlut2 hLP24 R j,
    bivarKernel_oned_eq_head R 0 _ (Nat.lt_succ_self j),
    bivarKernel_oned_eq_head R 0 _ (Nat.lt_succ_self j), Finset.mul_sum]
  refine sum_congr rfl fun k _ => ?_
  unfold muTigWideOf78; dsimp only [pair78]; ring

theorem mem_muTigWideOf78 {u1 u2 : Array ℕ} {cre32 cim32 : Array Int}
    {ph15 : Array (Array Int)} {tigMuList : List Ival}
    (hcheck : tigMuWideCheck78 u1 u2 cre32 cim32 ph15 tigMuList = true)
    {k : ℕ} (hk : k < 251) :
    mem (muTigWideOf78 u1 u2 cre32 cim32 ph15 k) (tigMuList.getD k zeroI) := by
  have hcomp := (tigMuWideCheck78_iff u1 u2 cre32 cim32 ph15 tigMuList).1 hcheck
  unfold computeTigMuWide78 at hcomp
  set n1Bins := u1.size - 1
  set n2Bins := u2.size - 1
  set pair78 := expandWidePhase78 (n1Bins * n2Bins) cre32 cim32 ph15
  set tbl1 := lagTableDyad256 u1 41
  set tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 41
  cases hov_eq : modeOverlapsWide 82 40 n1Bins n2Bins 41 sh832 sh270
      pair78.1 pair78.2 tbl1 tbl2 with
  | mk widthOK ov =>
    dsimp only at hcomp
    change (match modeOverlapsWide 82 40 n1Bins n2Bins 41 sh832 sh270
        pair78.1 pair78.2 tbl1 tbl2 with | (widthOK, ov) => _) = (true, tigMuList) at hcomp
    rw [hov_eq] at hcomp
    simp only [Prod.mk.injEq, Bool.and_eq_true] at hcomp
    obtain ⟨⟨⟨⟨hu1, hu2⟩, _⟩, hw_ok⟩, hlist⟩ := hcomp
    subst hw_ok
    have htbl1_s : ∀ a ≤ 41, ∀ n ≤ 250, ∀ i < n1Bins,
        memLag (dyadLagInt u1 a n i) (((tbl1.getD a #[]).getD n #[]).getD i (0, 0)) :=
      fun _ ha _ hn _ hi => lagTableDyad256_sound hu1 ha hn hi
    have htbl2_s : ∀ a ≤ 41, ∀ n ≤ 250, ∀ j < n2Bins,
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
    unfold muTigWideOf78 muTigWideOf
    dsimp only [n1Bins, n2Bins, pair78]
    rw [Finset.mul_sum]
    refine mem_sumIval 82 _ _ fun idxM hM => ?_
    simp only [Int.ofNat_eq_natCast, Nat.cast_ofNat]
    set mSigned : ℤ := (idxM : ℤ) - 40
    set a := mSigned.natAbs
    set b := (1 - mSigned).natAbs
    set k0 := (a + b - 1) / 2
    by_cases hlt : k < k0
    · change k < (((idxM : ℤ) - 40).natAbs + (1 - ((idxM : ℤ) - 40)).natAbs - 1) / 2 at hlt
      simp only [ite_eq_left hlt, mul_zero]
      exact mem_zero
    · change ¬k < (((idxM : ℤ) - 40).natAbs + (1 - ((idxM : ℤ) - 40)).natAbs - 1) / 2 at hlt
      simp only [ite_eq_right hlt, Finset.mul_sum]
      have ha_ok : ((idxM : ℤ) - (40 : ℕ)).natAbs ≤ 41 ∧
          (1 - ((idxM : ℤ) - (40 : ℕ))).natAbs ≤ 41 := by omega
      refine mem_sumIval (k - k0 + 1) _ _ fun n1 hn1 => ?_
      set n2 := k - k0 - n1
      have hov_s := modeOverlapsWide_sound (bLag := 192) (by omega)
        (by unfold sh832; rfl) (by unfold sh270; positivity) htbl1_s htbl2_s pair78.1 pair78.2
        hov_eq hM ha_ok (by omega) n1 (by omega) n2 (by omega)
      dsimp only at hov_s
      have hsc138 : (2 : ℝ) ^ (2 * 192 + 24) / (sh270 : ℝ) = (2 : ℝ) ^ 138 := by
        unfold sh270; push_cast; ring
      rw [hsc138] at hov_s
      let pair := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
      let reIv := pair.1
      let imIv := pair.2
      have hsr := sqIntIval_sound hov_s.1 hov_s.2.1
      have hsi := sqIntIval_sound hov_s.2.2.1 hov_s.2.2.2
      have hnorm_sq :
          ‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 276 =
          ((wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2).re * (2 : ℝ) ^ 138) ^ 2 +
            ((wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2).im * (2 : ℝ) ^ 138) ^ 2 := by
        rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
      set na : ℤ := (risingFact n1 a : ℤ)
      set nb : ℤ := (risingFact n2 b : ℤ)
      have hden_pos : (0 : ℤ) < sh256 * na * nb := by
        unfold sh256; dsimp only [na, nb]
        have := risingFact_pos n1 a; have := risingFact_pos n2 b; positivity
      set sr := sqIntIval reIv.1 reIv.2
      set si := sqIntIval imIv.1 imIv.2
      set vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
      have hvIv : (vIv.1 : ℝ) ≤ (((2 : ℝ) ^ 108)⁻¹ *
            (‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 /
              ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) ∧
          (((2 : ℝ) ^ 108)⁻¹ *
            (‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 /
              ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) ≤ (vIv.2 : ℝ) := by
        have hsc : (((2 : ℝ) ^ 108)⁻¹ *
              (‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 /
                ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))) * (D : ℝ) *
              ((sh256 * na * nb : ℤ) : ℝ) =
            ‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 * (2 : ℝ) ^ 276 := by
          unfold D K sh256; dsimp only [na, nb]
          have hna : (risingFact n1 a : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n1 a).ne'
          have hnb : (risingFact n2 b : ℝ) ≠ 0 := by exact_mod_cast (risingFact_pos n2 b).ne'
          push_cast; field_simp [hna, hnb]; ring
        exact ⟨ediv_le_of_mul hden_pos (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.1, hsi.1]),
          le_neg_ediv_neg_of_mul hden_pos
            (by rw [hsc, hnorm_sq]; push_cast; linarith [hsr.2, hsi.2])⟩
      change mem (((2 : ℝ) ^ 108)⁻¹ * ((if mSigned % 2 = 0 then (1 : ℝ) else -1) *
          (‖wideModeOverlap u1 u2 40 pair78.1 pair78.2 idxM n1 n2‖ ^ 2 /
            ((risingFact n1 a * risingFact n2 b : ℕ) : ℝ))))
        (if decide ((mSigned % 2 == 0) = true) then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩)
      by_cases hev : mSigned % 2 = 0
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = true := by simp [hev]
        rw [ite_eq_left hev, hb_ev, ite_eq_left rfl, one_mul]; exact hvIv
      · have hb_ev : decide ((mSigned % 2 == 0) = true) = false := by simp [hev]
        rw [ite_eq_right hev, hb_ev]
        simp only [Bool.false_eq_true, ↓reduceIte, mem, Int.cast_neg]
        exact ⟨by linarith [hvIv.2], by linarith [hvIv.1]⟩

section
attribute [local irreducible] Array.ofFn List.ofFn List.flatten sumInt sumIval
  binomArrK lagTableDyad256_1280 modeOverlapsWideK expandCayleySine4_88
  bTable1280K extractBMids1280K gammaCellsK gammaMidsK gammaOKK
  kBlock1280 kBlocks1280 qBlock1280 dotCells1280 smoothedTerm1280 flatIdx headIdx energyBox1280

private lemma gammaLookup_cayleySine4_1280_sound {kMax : ℕ} (hk18 : 18 ≤ kMax)
    {uArr : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (sArr : Array (Array Int)) {ov : OverlapBox}
    (hcomp : modeOverlapsWideK kMax 36 17 (uArr.size - 1) (uArr.size - 1) 18 sh544_k sh872_k
      (expandCayleySine4_88 ((uArr.size - 1) * (uArr.size - 1)) sArr).1
      (expandCayleySine4_88 ((uArr.size - 1) * (uArr.size - 1)) sArr).2
      (lagTableDyad256_1280 uArr 18 kMax) (lagTableDyad256_1280 uArr 18 kMax) = (true, ov))
    (hg : gammaOKK kMax (gammaCellsK kMax (binomArrK (kMax + 1)) ov) = true)
    {k j1 j2 : ℕ} (hk : k ≤ kMax) (_hj1 : j1 ≤ k + 1) (_hj2 : j2 ≤ k) :
    let gm := gammaMidsK kMax (gammaCellsK kMax (binomArrK (kMax + 1)) ov)
    |(gScaledCayleySine4 uArr sArr k j1 j2).re * 2 ^ 640 -
      ((gLookup704 gm k j1 j2).1 : ℝ)| ≤ 1 ∧
    |(gScaledCayleySine4 uArr sArr k j1 j2).im * 2 ^ 640 -
      ((gLookup704 gm k j1 j2).2 : ℝ)| ≤ 1 := by
  unfold gScaledCayleySine4 gLookup704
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
    have hk0_le18 : k0 ≤ 18 := by rw [hk0_eq]; omega
    have hk0_le : k0 ≤ kMax := hk0_le18.trans hk18
    have hnot_lt : ¬kMax < k0 := by omega
    have hsum_k : n1 + n2 + k0 = k := by rw [hk0_eq]; dsimp only [n1, n2, mSigned]; omega
    have hn1_le : n1 ≤ kMax - k0 := by omega
    have hn2_le : n2 ≤ kMax - k0 - n1 := by omega
    have htbl_s : ∀ a ≤ 18, ∀ n ≤ kMax, ∀ i < uArr.size - 1,
        memLag1280 (dyadLagInt uArr a n i)
          ((((lagTableDyad256_1280 uArr 18 kMax).getD a #[]).getD n #[]).getD i (0, 0)) :=
      fun _ ha _ hn _ hi => lagTableDyad256_1280_sound hu ha hn hi
    have hov_s := modeOverlapsWideK_sound (bLag := 736) (by decide)
      (by unfold sh544_k; rfl) (by unfold sh872_k; positivity) htbl_s htbl_s
      (expandCayleySine4_88 ((uArr.size - 1) * (uArr.size - 1)) sArr).1
      (expandCayleySine4_88 ((uArr.size - 1) * (uArr.size - 1)) sArr).2
      hcomp hM (by omega) hk0_le n1 hn1_le n2 hn2_le
    dsimp only at hov_s
    have hsc624 : (2 : ℝ) ^ (2 * 736 + 24) / (sh872_k : ℝ) = (2 : ℝ) ^ 624 := by
      unfold sh872_k; push_cast; ring
    rw [hsc624] at hov_s
    set pair := expandCayleySine4_88 ((uArr.size - 1) * (uArr.size - 1)) sArr
    set wov := wideModeOverlap uArr uArr 17 pair.1 pair.2 idxM n1 n2
    set binom := binomArrK (kMax + 1)
    have hn2_lt_raw :
        n2 < kMax - (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 + 1 -
          n1 := by
      dsimp only [k0] at hn2_le; omega
    have hgm_at : (((gammaMidsK kMax (gammaCellsK kMax binom ov)).getD idxM #[]).getD n1 #[]).getD
        n2 (0, 0) = (gammaCell binom ov idxM n1 n2).2 := by
      unfold gammaMidsK gammaCellsK
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt]
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (0, 0) hn2_lt_raw]
      rw [array_ofFn_getD _ idxM #[] hM]; dsimp only
      simp only [show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt]
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (false, 0, 0) hn2_lt_raw]
    have hg_ok : (gammaCell binom ov idxM n1 n2).1 = true := by
      unfold gammaOKK at hg
      have h0 := List.all_eq_true.mp hg idxM (List.mem_range.mpr hM)
      dsimp only at h0
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt] at h0
      have h1 := List.all_eq_true.mp h0 n1 (List.mem_range.mpr (by omega))
      have h2 := List.all_eq_true.mp h1 n2 (List.mem_range.mpr (by omega))
      unfold gammaCellsK at h2
      rw [array_ofFn_getD _ idxM #[] hM] at h2; dsimp only at h2
      simp only [Int.ofNat_eq_natCast, show (((idxM : ℤ) - 17).natAbs +
        (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl, ite_eq_right hnot_lt] at h2
      rw [array_ofFn_getD _ n1 #[] (by omega), array_ofFn_getD _ n2 (false, 0, 0) hn2_lt_raw] at h2
      exact h2
    rw [hgm_at, ← hk0_eq]
    set denGNat := (n1 + n2).choose n1 * risingFact (n1 + n2) k0
    have hd : 0 < denGNat := mul_pos (Nat.choose_pos (by omega)) (risingFact_pos _ _)
    have hbino := getBinom_binomArrK (mMax := kMax + 1) (n := n1 + n2) (k := n1)
      (by omega) (by omega)
    unfold gammaCell at hg_ok ⊢
    simp only [Int.ofNat_eq_natCast] at hg_ok ⊢
    rw [show (((idxM : ℤ) - 17).natAbs + (1 - ((idxM : ℤ) - 17)).natAbs - 1) / 2 = k0 from rfl,
      hbino] at hg_ok ⊢
    let iv := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
    change ((toMid iv.1 (Int.ofNat denGNat * sh48)).1 &&
      (toMid iv.2 (Int.ofNat denGNat * sh48)).1) = true at hg_ok
    rw [Bool.and_eq_true] at hg_ok
    have hre688 : ((((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * wov).re * 2 ^ 688 = wov.re * 2 ^ 624 := by
      rw [← Complex.ofReal_inv, Complex.re_ofReal_mul]; ring
    have him688 : ((((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * wov).im * 2 ^ 688 = wov.im * 2 ^ 624 := by
      rw [← Complex.ofReal_inv, Complex.im_ofReal_mul]; ring
    have hre_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).re = z.re / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.re_ofReal_mul, div_eq_mul_inv,
        mul_comm]
    have him_div : ∀ z : ℂ, (z / ((denGNat : ℝ) : ℂ)).im = z.im / (denGNat : ℝ) := fun z => by
      rw [div_eq_mul_inv, ← Complex.ofReal_inv, mul_comm, Complex.im_ofReal_mul, div_eq_mul_inv,
        mul_comm]
    rw [show (((n1 + n2).choose n1 * risingFact (n1 + n2) k0 : ℕ) : ℂ) = ((denGNat : ℝ) : ℂ) by
      dsimp only [denGNat]; push_cast; rfl, hre_div, him_div]
    have hdiv_mid : ∀ {x : ℝ} {iv0 : ℤ × ℤ},
        (iv0.1 : ℝ) ≤ x * 2 ^ 688 → x * 2 ^ 688 ≤ (iv0.2 : ℝ) →
        (toMid iv0 (Int.ofNat denGNat * sh48)).1 = true →
        |x / (denGNat : ℝ) * 2 ^ 640 - ((toMid iv0 (Int.ofNat denGNat * sh48)).2 : ℝ)| ≤ 1 := by
      intro x iv0 hl hu hok
      have hden : (0 : ℤ) < Int.ofNat denGNat * sh48 := by
        unfold sh48; simp only [Int.ofNat_eq_natCast]; positivity
      have hdR : (denGNat : ℝ) ≠ 0 := by exact_mod_cast hd.ne'
      have hs : x / (denGNat : ℝ) * 2 ^ 640 * ((Int.ofNat denGNat * sh48 : ℤ) : ℝ) =
          x * 2 ^ 688 := by
        unfold sh48; push_cast [Int.ofNat_eq_natCast]; field_simp; ring
      exact midpoint_err_le_one (ediv_le_of_mul hden (by rw [hs]; exact hl))
        (le_neg_ediv_neg_of_mul hden (by rw [hs]; exact hu)) (of_decide_eq_true hok)
    exact ⟨hdiv_mid (by rw [hre688]; exact hov_s.1) (by rw [hre688]; exact hov_s.2.1) hg_ok.1,
      hdiv_mid (by rw [him688]; exact hov_s.2.2.1) (by rw [him688]; exact hov_s.2.2.2) hg_ok.2⟩
  · rw [ite_eq_right hrange, ite_eq_right (mt of_decide_eq_true hrange)]
    simp

end

section
attribute [local irreducible] Array.ofFn List.ofFn List.flatten sumInt sumIval
  binomArrK lagTableDyad256_1280 modeOverlapsWideK expandCayleySine4_88
  bTable1280K extractBMids1280K gammaCellsK gammaMidsK gammaOKK
  kBlock1280 kBlocks1280 qBlock1280 dotCells1280 smoothedTerm1280 flatIdx headIdx energyBox1280

theorem cayleySine4SmoothedRowsCheckK_table_sound {kMax : ℕ}
    {uArr lut : Array ℕ} {sArr : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hsine : sine4BoundOK ((uArr.size - 1) * (uArr.size - 1)) sArr = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySine4SmoothedRowsCheckK kMax uArr sArr cn sn chyp se ce ehyp rows = true) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleySine4CellFn uArr lut sArr)
      (norm_cayleySine4CellFn_le hu hlut hsine)).toLp
        (smoothMap ct st seR ceR (cayleySine4CellFn uArr lut sArr))
    (∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → energy G p = 0) ∧
    (flatIdx rows).Nodup ∧
    (∀ p ∈ flatIdx rows, p ∈ headIdx (2 * kMax + 1)) ∧
    (∀ p ∈ headIdx (2 * kMax + 1), p ∉ flatIdx rows → energy G p = 0) ∧
    (∀ r ∈ rows, r.1 ≤ (2 * kMax + 1) / 3 ∧
      ∀ e ∈ r.2, e.1 ≤ 2 * kMax + 1 ∧ mem (energy G (e.1, r.1)) e.2) := by
  let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
  let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
  let G := (memLp_smoothMap ct st seR ceR (measurable_cayleySine4CellFn uArr lut sArr)
    (norm_cayleySine4CellFn_le hu hlut hsine)).toLp
      (smoothMap ct st seR ceR (cayleySine4CellFn uArr lut sArr))
  have hc := (cayleySine4SmoothedRowsCheckK_iff _ _ _ _ _ _ _ _ _ _).mp hcheck
  unfold computeCayleySine4SmoothedRowsK at hc
  dsimp (config := { iota := false, proj := false, zetaDelta := false }) only at hc
  set nBins := uArr.size - 1
  set nCells := nBins * nBins
  set binom := binomArrK (kMax + 1)
  set tbl := lagTableDyad256_1280 uArr 18 kMax
  set pair := expandCayleySine4_88 nCells sArr
  generalize hv : modeOverlapsWideK kMax 36 17 nBins nBins 18 sh544_k sh872_k pair.1 pair.2
    tbl tbl = overlap at hc
  obtain ⟨okv, ov⟩ := overlap
  let denM : ℤ := Int.ofNat (ehyp * chyp)
  let u0N : ℤ := Int.ofNat (ehyp * cn)
  let u1N : ℤ := -(Int.ofNat (se * sn))
  let v0N : ℤ := Int.ofNat (ehyp * sn)
  let v1N : ℤ := Int.ofNat (se * cn)
  generalize hx : extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM) = mids at hc
  obtain ⟨okx, b640, b528⟩ := mids
  let gc := gammaCellsK kMax binom ov
  let gm := gammaMidsK kMax gc
  let ks := kBlocks1280 kMax gm b640
  change (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) &&
      (dyadEdges256OK uArr && sine4BoundOK nCells sArr) &&
      okv && gammaOKK kMax gc && okx &&
      ((List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1),
      smoothedRows1280 kMax binom b528 ks) = (true, rows) at hc
  simp only [Prod.mk.injEq, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨⟨⟨⟨hk18, hpos⟩, _, _⟩, rfl⟩, hg⟩, rfl⟩, hk⟩, hrows⟩ := hc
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
  have bs : tableEnclosesK kMax ct st seR (2 ^ 640) b640 ∧
      tableEnclosesK kMax ct st seR (2 ^ 528) b528 := by
    have row {a b : ℕ} (hb : b ≤ (2 * kMax + 1) / 3) (ha : a ≤ kMax + 1 - b) :=
      extractBMids1280K_sound hdM hx hb ha
    constructor <;> intro b hb a ha <;> have h := row hb ha <;>
      dsimp only at h <;> rw [ratios.1, ratios.2.1, ratios.2.2.1, ratios.2.2.2] at h
    · exact ⟨fun j hj => h.1 j (by omega), h.2.1⟩
    · exact ⟨fun j hj => h.2.2.1 j (by omega), h.2.2.2⟩
  have hpar := energy_eq_zero_of_even
    (memLp_smoothMap ct st seR ceR (measurable_cayleySine4CellFn uArr lut sArr)
      (norm_cayleySine4CellFn_le hu hlut hsine))
    (fun c x hc' => smoothMap_rot2 ct st seR ceR
      (fun _ v hcv => cayleySine4CellFn_rot2 uArr lut sArr hcv v) hc' x)
  have hentry_eq : ∀ d1 d2, smoothedRowEntry1280 binom b528 ks d1 d2 =
      (d1, sumIval (d2 + 1) (smoothedTerm1280 binom b528
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.1
        (ks.getD ((d1 + d2 - 1) / 2) (false, #[], #[])).2.2 ((d1 + d2 - 1) / 2) d2)) := by
    intro d1 d2; unfold smoothedRowEntry1280; dsimp only
  have shape := flatIdx_ofFn_props_k kMax hrows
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
  have he1 : (smoothedRowEntry1280 binom b528 ks d1 d2).1 = d1 :=
    congrArg Prod.fst (hentry_eq d1 d2)
  change mem (energy G ((smoothedRowEntry1280 binom b528 ks d1 d2).1, r.1)) _
  rw [he1, heq, hentry_eq]
  dsimp only
  have hdeg : d1 + 3 * d2 ≤ 2 * kMax + 1 := by
    have ht := t.isLt; have hm := m.isLt; dsimp only [d1, d2] at ht hm ⊢; omega
  have ho : (d1 + d2) % 2 = 1 := by dsimp only [d1]; omega
  rw [cayleySine4_smoothed_energy_eq hd he hu hlut hsine ho]
  let k := (d1 + d2 - 1) / 2
  have hk_le : k ≤ kMax := by dsimp only [k]; omega
  have hdm : d2 ≤ min ((2 * kMax + 1) / 3) (kMax - k) := by dsimp only [k]; omega
  have hat : ks.getD k (false, #[], #[]) = kBlock1280 kMax gm b640 k := by
    dsimp only [ks]; unfold kBlocks1280; exact array_ofFn_getD _ k _ (by omega : k < kMax + 1)
  have hgood := List.all_eq_true.mp hk k (List.mem_range.mpr (by omega))
  rw [hat] at hgood ⊢
  apply mem_sumIval
  intro p hp
  exact smoothedTerms_cayley_1280_sound hk_le hdm
    (fun _ ha _ hb =>
      gammaLookup_cayleySine4_1280_sound hk18 hu sArr hv hg hk_le (by omega) (by omega))
    bs.1 bs.2 hgood p hp

theorem mem_bivarT_cayleySine4SmoothedK {kMax : ℕ} {uArr lut : Array ℕ} {sArr : Array (Array Int)}
    (hu : dyadEdges256OK uArr = true) (hlut : binLUT256OK uArr lut = true)
    (hsine : sine4BoundOK ((uArr.size - 1) * (uArr.size - 1)) sArr = true)
    {cn sn chyp se ce ehyp : ℕ}
    (hd : ((cn : ℝ) / chyp) ^ 2 + ((sn : ℝ) / chyp) ^ 2 = 1)
    (he : ((se : ℝ) / ehyp) ^ 2 + ((ce : ℝ) / ehyp) ^ 2 = 1)
    {rows : List RowI}
    (hcheck : cayleySine4SmoothedRowsCheckK kMax uArr sArr cn sn chyp se ce ehyp rows = true)
    {K : ℕ} (hK : K ≤ kMax + 1)
    {P Q : ℝ[X]} {PI QI : List Ival}
    (hQ0 : Q.coeff 0 = 0) (hP : memB K P PI) (hQ : memB K Q QI) :
    let ct := (cn : ℝ) / chyp; let st := (sn : ℝ) / chyp
    let seR := (se : ℝ) / ehyp; let ceR := (ce : ℝ) / ehyp
    let G := (memLp_smoothMap ct st seR ceR (measurable_cayleySine4CellFn uArr lut sArr)
      (norm_cayleySine4CellFn_le hu hlut hsine)).toLp
        (smoothMap ct st seR ceR (cayleySine4CellFn uArr lut sArr))
    ∀ j < K, mem (bivarKernel P Q (energy G) j)
      ((bivarT K rows PI QI (2 * kMax + 1) ((2 * kMax + 1) / 3)).getD j zeroI) := by
  obtain ⟨hpar, hnod, hsub, hcov, hrow⟩ :=
    cayleySine4SmoothedRowsCheckK_table_sound hu hlut hsine hd he hcheck
  exact mem_bivarT_of_table (N := 2 * kMax + 1) (K := K) (NZ := 2 * kMax + 1)
    (MW := (2 * kMax + 1) / 3) (by omega) hQ0 hP hQ _ hpar hnod hsub hcov hrow

end

end

end Grothe.Upper
