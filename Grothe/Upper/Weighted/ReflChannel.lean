import Grothe.Upper.Rounding.Data.WideTigerData
import Grothe.Upper.Weighted.DyadicWick
import Grothe.Upper.Weighted.FastTransformSound

set_option warningAsError true

/-!
# Reflected channel head error from the sharded fast kernel

Combines the soundness of `fastReflSameParityHorner` (block streaming, `46`-tap contraction, slow
Horner evaluation), the energy identification of the packed reflected modes, the dyadic mode
Frobenius errors and the Parseval/energy bridges of `DyadicWick` into a certified `ℓ¹` head error
for `bivarKernel (-reflPoly a_q) (reflPoly b_q) (energy F)` with
`F = scaledWideCellFn 54 wideTigU1 wideTigU2 … 82 40 cre82 cim82`.

Agent-ID: gemini-753f
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial MeasureTheory
open Grothe.Upper Grothe.Upper.Data Grothe.Upper.Kernel Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Weighted.LaguerreKernel Grothe.Upper.Weighted.FastTransformKernel

noncomputable section

lemma wideTigU1_size : wideTigU1.size - 1 = 112 := by decide +kernel
lemma wideTigU2_size : wideTigU2.size - 1 = 144 := by decide +kernel

/-- The reflected wide-cell map `F` of the channel. -/
def reflChannelFn (cre82 cim82 : Array Int) : ℂ × ℂ → ℂ :=
  scaledWideCellFn 54 wideTigU1 wideTigU2 wideTigLut1 wideTigLut2 82 40 cre82 cim82

/-- Exact real part of reflected mode `m` (rate-one Laguerre tables). -/
def reflTrueRe (N : ℕ) (cre82 : Array Int) (m : ℕ) : ℕ → ℕ → ℝ :=
  exactMode N (normLagBin 1 wideTigU1 ((m : ℤ) - ((40 : ℕ) : ℤ)).natAbs)
    (cellSliceReal 54 (wideTigU1.size - 1) (wideTigU2.size - 1) cre82 m)
    (normLagBin 1 wideTigU2 (1 - ((m : ℤ) - ((40 : ℕ) : ℤ))).natAbs)

/-- Exact imaginary part of reflected mode `m`. -/
def reflTrueIm (N : ℕ) (cim82 : Array Int) (m : ℕ) : ℕ → ℕ → ℝ :=
  exactMode N (normLagBin 1 wideTigU1 ((m : ℤ) - ((40 : ℕ) : ℤ)).natAbs)
    (cellSliceReal 54 (wideTigU1.size - 1) (wideTigU2.size - 1) cim82 m)
    (normLagBin 1 wideTigU2 (1 - ((m : ℤ) - ((40 : ℕ) : ℤ))).natAbs)

private lemma natAbs_one_sub (m : ℕ) :
    (1 - ((m : ℤ) - ((40 : ℕ) : ℤ))).natAbs = (41 - (m : ℤ)).natAbs := by
  congr 1; push_cast; ring

private lemma natAbs_sub_forty (m : ℕ) :
    ((m : ℤ) - ((40 : ℕ) : ℤ)).natAbs = ((m : ℤ) - 40).natAbs := by
  congr 1

private lemma reflModeTerm_congr {re₁ im₁ re₂ im₂ : ℕ → ℕ → ℕ → ℤ} {m : ℕ}
    (hre : re₁ m = re₂ m) (him : im₁ m = im₂ m) (i j : ℕ) :
    reflModeTerm re₁ im₁ m i j = reflModeTerm re₂ im₂ m i j := by
  unfold reflModeTerm; rw [hre, him]

/-- Fixed reflected mode cell columns of the channel. -/
def reflModeColsOf (cParams : Array Int) : ℕ → Array (Array Int) × Array (Array Int) :=
  buildReflModeCols82 20 112 144 cParams wideTigCreArr wideTigCimArr

private lemma reflModeCols_spec {cParams cre82 cim82 : Array Int}
    (hcells : buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr = (true, cre82, cim82))
    (hcoef : ∀ k < 82, ∀ cell < 16128,
      |getWideCoeff 16128 cre82 k cell| ≤ (2 ^ 78 : ℤ) ∧
        |getWideCoeff 16128 cim82 k cell| ≤ (2 ^ 78 : ℤ))
    {m : ℕ} (hm : m < 82) :
    (∀ l < 160, ∀ p < 160,
      |((reflModeColsOf cParams m).1.getD l #[]).getD p 0| ≤ b58Int ∧
      |((((reflModeColsOf cParams m).1.getD l #[]).getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        cellSliceReal 54 112 144 cre82 m p l| ≤ 1 / ((2 : ℝ) ^ 58)) ∧
    (∀ l < 160, ∀ p < 160,
      |((reflModeColsOf cParams m).2.getD l #[]).getD p 0| ≤ b58Int ∧
      |((((reflModeColsOf cParams m).2.getD l #[]).getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        cellSliceReal 54 112 144 cim82 m p l| ≤ 1 / ((2 : ℝ) ^ 58)) ∧
    (∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((reflModeColsOf cParams m).1.getD l #[]).getD p 0 = 0) ∧
    (∀ l, 144 ≤ l → l < 160 → ∀ p < 160, ((reflModeColsOf cParams m).2.getD l #[]).getD p 0 = 0) := by
  have heq := buildReflModeCols82_eq 20 112 144 cParams wideTigCreArr wideTigCimArr hm
  have h16 : (112 * 144 : ℕ) = 16128 := by norm_num
  simp only [h16, hcells] at heq
  have hc1 : ∀ cell < 112 * 144, |getWideCoeff (112 * 144) cre82 m cell| ≤ (2 : ℤ) ^ (58 + 20) :=
    fun cell hc ↦ by rw [h16]; exact (hcoef m hm cell (by omega)).1
  have hc2 : ∀ cell < 112 * 144, |getWideCoeff (112 * 144) cim82 m cell| ≤ (2 : ℤ) ^ (58 + 20) :=
    fun cell hc ↦ by rw [h16]; exact (hcoef m hm cell (by omega)).2
  have e1 : (reflModeColsOf cParams m).1 = shiftCellCols 20 112 144 cre82 m := by
    unfold reflModeColsOf; rw [heq]
  have e2 : (reflModeColsOf cParams m).2 = shiftCellCols 20 112 144 cim82 m := by
    unfold reflModeColsOf; rw [heq]
  rw [e1, e2]
  refine ⟨fun l hl p hp ↦ ?_, fun l hl p hp ↦ ?_, fun l h1 h2 p hp ↦ ?_, fun l h1 h2 p hp ↦ ?_⟩
  · obtain ⟨h1, _, h3⟩ := shiftCellCols_spec 20 112 144 cre82 m hc1 l p hl hp
    exact ⟨h1, abs_le.2 h3⟩
  · obtain ⟨h1, _, h3⟩ := shiftCellCols_spec 20 112 144 cim82 m hc2 l p hl hp
    exact ⟨h1, abs_le.2 h3⟩
  · exact (shiftCellCols_spec 20 112 144 cre82 m hc1 l p h2 hp).2.1 h1
  · exact (shiftCellCols_spec 20 112 144 cim82 m hc2 l p h2 hp).2.1 h1

/-- Total reflected head error budget: per-shard floor/weight/tail plus mode and flooring
errors. -/
def reflHeadErr (S N L_ref : ℕ) : ℝ :=
  (S : ℝ) * (2 * (N : ℝ) ^ 2 + (92 / ((2 : ℝ) ^ 96) +
      2 * (5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) * (82 * 2 ^ 91 * (N : ℝ) ^ 2)) /
      ((2 : ℝ) ^ 90) +
    (3 * (((13 * L_ref : ℕ) : ℝ) / ((2 ^ 58 : ℤ) : ℝ)) + ((82 * N ^ 2 : ℕ) : ℝ) / ((2 : ℝ) ^ 90))

/-- **Reflected channel head error** for one slow rate `b` (fast rate `19995 / 20000`):
the summed shard outputs approximate `bivarKernel (-reflPoly a_q) (reflPoly b_q) (energy F)`. -/
theorem refl_channel_head_err {ι : Type*} [Fintype ι] (σ : ℕ → ι) (odd : ι → Bool)
    (ms : ι → List ℕ) (U1 U2 : ι → ℕ → Array (Array Int))
    {cParams cre82 cim82 : Array Int}
    (hcells : buildReflCreCim82 16128 cParams wideTigCreArr wideTigCimArr = (true, cre82, cim82))
    {N L_err : ℕ} (hN : N ≤ 10000) (hNL : N * 160 ≤ L_err ^ 2)
    (hBl : 13 * (L_err * 160 + 2 * 160 + L_err + 161 * L_err + N) ≤ 2 ^ 58)
    (hσ : ∀ m < 82, m ∈ ms (σ m))
    (hms : ∀ s, ∀ m ∈ ms s, m < 82 ∧ σ m = s)
    (hnodup : ∀ s, (ms s).Nodup)
    (hpar : ∀ s, ∀ m ∈ ms s, (((m : ℤ) - 40).natAbs % 2 = 1 ↔ odd s = true))
    (hU1 : ∀ s a i, ∀ p < 160, |((U1 s a).getD i #[]).getD p 0| ≤ b58Int)
    (hU2 : ∀ s b v, ∀ l < 160, |((U2 s b).getD v #[]).getD l 0| ≤ b58Int)
    (hU1enc : ∀ s, ∀ m ∈ ms s, ∀ i < N, ∀ p < 160,
      |((((U1 s ((m : ℤ) - 40).natAbs).getD i #[]).getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin 1 wideTigU1 ((m : ℤ) - 40).natAbs i p| ≤ 1 / ((2 : ℝ) ^ 58))
    (hU2enc : ∀ s, ∀ m ∈ ms s, ∀ j < N, ∀ l < 160,
      |((((U2 s (41 - (m : ℤ)).natAbs).getD j #[]).getD l 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin 1 wideTigU2 (41 - (m : ℤ)).natAbs j l| ≤ 1 / ((2 : ℝ) ^ 58))
    {b : ℕ} (hb : b ≤ 20000) (out : ι → Array Int)
    (hout : ∀ s, ∀ k < N, (out s).getD k 0 = (if odd s then -1 else 1) *
      evalSlow (20000 : ℤ) N (19995 : ℤ) (b : ℤ) (odd s)
        (fastShardCols 11 144 N (buildTreeMasks 128 11)
          (reflModePacks 11 N (ms s) (U1 s) (U2 s) (reflModeColsOf cParams))
          (buildReflFastWeights96 N 20000 19995 45)) k) :
    let F := reflChannelFn cre82 cim82
    let hFm : Measurable F :=
      measurable_scaledWideCellFn 54 wideTigU1 wideTigU2 wideTigLut1 wideTigLut2 82 40 cre82 cim82
    ∃ hF1 : ∀ u, ‖F u‖ ≤ 1,
    let hFL : MemLp F 2 mu2 :=
      MemLp.of_bound hFm.aestronglyMeasurable 1 (Filter.Eventually.of_forall hF1)
    ∑ k ∈ range N,
      |((∑ s, (out s).getD k 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (-reflPoly (((19995 : ℤ) : ℝ) / ((20000 : ℤ) : ℝ)))
          (reflPoly (((b : ℤ) : ℝ) / ((20000 : ℤ) : ℝ))) (energy (hFL.toLp F)) k| ≤
      reflHeadErr (Fintype.card ι) N (L_err * 160 + 2 * 160 + L_err + 161 * L_err + N) := by
  intro F hFm
  have hsz16 : (wideTigU1.size - 1) * (wideTigU2.size - 1) = 16128 := by
    rw [wideTigU1_size, wideTigU2_size]
  obtain ⟨hF1, hcoef⟩ := buildReflCreCim82_sound wide_tig_u1_ok wide_tig_u2_ok
    wide_tig_lut1_ok wide_tig_lut2_ok (cParams := cParams)
    (qre64 := wideTigQreArr) (qim64 := wideTigQimArr)
    (by rw [hsz16]; exact wide_tig_sos_bound_ok) (by rw [hsz16]; exact hcells)
  refine ⟨hF1, ?_⟩
  intro hFL
  rw [hsz16] at hcoef
  set B : ℤ := 2 ^ 58 with hBdef
  set mc := reflModeColsOf cParams with hmc
  have hmcSpec : ∀ m < 82, _ := fun m hm ↦ reflModeCols_spec hcells hcoef hm
  -- Global dyadic modes
  let re_int : ℕ → ℕ → ℕ → ℤ := fun m ↦ reflModeRe N (U1 (σ m)) (U2 (σ m)) mc m
  let im_int : ℕ → ℕ → ℕ → ℤ := fun m ↦ reflModeIm N (U1 (σ m)) (U2 (σ m)) mc m
  let re_true := reflTrueRe N cre82
  let im_true := reflTrueIm N cim82
  set L_ref := L_err * 160 + 2 * 160 + L_err + 161 * L_err + N with hLref
  have hBR : ((2 ^ 58 : ℤ) : ℝ) = (2 : ℝ) ^ 58 := by push_cast; ring
  -- Mode errors
  have hmode_err : ∀ m < 82, ∀ (C : Array Int) (Cmode : Array (Array Int)),
      (∀ l < 160, ∀ p < 160, |(Cmode.getD l #[]).getD p 0| ≤ b58Int ∧
        |(((Cmode.getD l #[]).getD p 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
          cellSliceReal 54 112 144 C m p l| ≤ 1 / ((2 : ℝ) ^ 58)) →
      (∀ k < 82, ∀ cell < 16128, |getWideCoeff 16128 C k cell| ≤ (2 ^ 78 : ℤ)) →
      frobNorm N N (fun u v ↦
        ((dyadicMode (2 ^ 58) N
          (fun i' p ↦ ((U1 (σ m) ((m : ℤ) - 40).natAbs).getD i' #[]).getD p 0)
          (fun p l ↦ (Cmode.getD l #[]).getD p 0)
          (fun j' l ↦ ((U2 (σ m) (41 - (m : ℤ)).natAbs).getD j' #[]).getD l 0) u v : ℤ) : ℝ) /
            ((2 ^ 58 : ℤ) : ℝ) -
        exactMode N (normLagBin 1 wideTigU1 ((m : ℤ) - ((40 : ℕ) : ℤ)).natAbs)
          (cellSliceReal 54 (wideTigU1.size - 1) (wideTigU2.size - 1) C m)
          (normLagBin 1 wideTigU2 (1 - ((m : ℤ) - ((40 : ℕ) : ℤ))).natAbs) u v) ≤
        (L_ref : ℝ) / ((2 ^ 58 : ℤ) : ℝ) := by
    intro m hm C Cmode hCm hC78
    have hmem := hσ m hm
    rw [natAbs_sub_forty, natAbs_one_sub, wideTigU1_size, wideTigU2_size]
    have hH : (0 : ℤ) < 2 ^ 57 := by norm_num
    have hB2 : ((2 ^ 58 : ℤ)) = 2 * (2 ^ 57 : ℤ) := by norm_num
    have hBl' : ((L_err * 160 + 2 * 160 + L_err : ℕ) : ℝ) ≤ ((2 ^ 58 : ℤ) : ℝ) := by
      rw [hBR]
      have : L_err * 160 + 2 * 160 + L_err ≤ 2 ^ 58 := by omega
      exact_mod_cast this
    have hC1 : ∀ p < 160, ∀ l < 160, |cellSliceReal 54 112 144 C m p l| ≤ 1 := by
      intro p hp l hl
      unfold cellSliceReal
      split_ifs with hpl
      · rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < (2 : ℝ) ^ (24 + 54)),
          div_le_one (by positivity)]
        have hc := hC78 m hm (144 * p + l) (by omega)
        rw [← Int.cast_abs]
        have : ((2 ^ 78 : ℤ) : ℝ) = (2 : ℝ) ^ (24 + 54) := by push_cast; norm_num
        rw [← this]
        exact_mod_cast hc
      · simp
    exact frobNorm_dyadicMode_sub_le hH hB2 hNL hBl'
      (L_int := fun i' p ↦ ((U1 (σ m) ((m : ℤ) - 40).natAbs).getD i' #[]).getD p 0)
      (C_int := fun p l ↦ (Cmode.getD l #[]).getD p 0)
      (R_int := fun j' l ↦ ((U2 (σ m) (41 - (m : ℤ)).natAbs).getD j' #[]).getD l 0)
      (opNormLe_normLagBin zero_lt_one wide_tig_u1_ok _ N 160)
      (opNormLe_normLagBin zero_lt_one wide_tig_u2_ok _ N 160)
      (fun i _ ↦ sum_abs_normLagBin_le_one zero_lt_one wide_tig_u1_ok _ i 160)
      (fun j _ ↦ sum_abs_normLagBin_le_one zero_lt_one wide_tig_u2_ok _ j 160)
      hC1
      (fun i hi p hp ↦ by rw [hBR]; exact hU1enc (σ m) m hmem i hi p hp)
      (fun j hj l hl ↦ by rw [hBR]; exact hU2enc (σ m) m hmem j hj l hl)
      (fun p hp l hl ↦ by rw [hBR]; exact (hCm l hl p hp).2)
  have hre_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((re_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - re_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ) := by
    intro m hm
    exact hmode_err m hm cre82 (mc m).1 (hmcSpec m hm).1 (fun k hk c hc ↦ (hcoef k hk c hc).1)
  have him_err : ∀ m_idx < 82,
      frobNorm N N (fun u v ↦ ((im_int m_idx u v : ℤ) : ℝ) / (B : ℝ) - im_true m_idx u v) ≤
        (L_ref : ℝ) / (B : ℝ) := by
    intro m hm
    exact hmode_err m hm cim82 (mc m).2 (hmcSpec m hm).2.1 (fun k hk c hc ↦ (hcoef k hk c hc).2)
  have hnorm := sum_frobSq_exactMode_scaledWideCellFn_le_one zero_lt_one zero_lt_one 54 N
    wide_tig_u1_ok wide_tig_u2_ok wide_tig_lut1_ok wide_tig_lut2_ok
    (by rw [wideTigU1_size]; norm_num) (by rw [wideTigU2_size]; norm_num) 82 40 cre82 cim82 hF1
  -- Energies and parity
  have hparE : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → energy (hFL.toLp F) p = 0 :=
    fun p hp ↦ energy_eq_zero_of_even hFL
      (fun c u hc ↦ scaledWideCellFn_rot2 54 _ _ _ _ 82 40 cre82 cim82 hc u) p hp
  have hμ_eq : ∀ δ < 2, ∀ i j, i + j < N →
      energy (hFL.toLp F) (2 * i + δ, 2 * j + 1 - δ) = exactReflEnergy N re_true im_true δ i j :=
    fun δ hδ i j hij ↦ reflected_energy_eq_exactReflEnergy 54 N wide_tig_u1_ok wide_tig_u2_ok
      wide_tig_lut1_ok wide_tig_lut2_ok (by rw [wideTigU1_size]; norm_num)
      (by rw [wideTigU2_size]; norm_num) cre82 cim82 hF1 hδ hij
  -- Shard energies
  let E : ι → ℕ → ℕ → ℕ := fun s j i ↦ fastShardEnergy 11 144 N (buildTreeMasks 128 11)
    (reflModePacks 11 N (ms s) (U1 s) (U2 s) mc) j i
  have hlen : ∀ s, (ms s).length ≤ 82 := by
    intro s
    have hsub : (ms s).toFinset ⊆ range 82 := fun m hm ↦
      mem_range.2 (hms s m (List.mem_toFinset.1 hm)).1
    have := card_le_card hsub
    rw [List.toFinset_card_of_nodup (hnodup s), card_range] at this
    exact this
  have hpsz : ∀ s, (reflModePacks 11 N (ms s) (U1 s) (U2 s) mc).size ≤ 82 := by
    intro s; unfold reflModePacks; simpa using hlen s
  have hE_bdd : ∀ s j i, E s j i ≤ 82 * 2 ^ 91 :=
    fun s j i ↦ fastShardEnergy_le _ _ _ _ _ (hpsz s) j i
  have hE_term : ∀ s j i, i + j < N →
      ((E s j i : ℕ) : ℤ) = ∑ m ∈ (ms s).toFinset, reflModeTerm re_int im_int m i j := by
    intro s j i hij
    have h := fastShardEnergy_reflModePacks (d := 11) (N := N) (mIdxs := ms s)
      (lagU1Map := U1 s) (lagU2Map := U2 s) (modeCols := mc) (hU1 s)
      (fun b' v l hl ↦ hU2 s b' v l (by omega))
      (fun m hm l hl p hp ↦ ((hmcSpec m (hms s m hm).1).1 l hl p hp).1)
      (fun m hm l hl p hp ↦ ((hmcSpec m (hms s m hm).1).2.1 l hl p hp).1)
      (fun m hm l h1 h2 p hp ↦ (hmcSpec m (hms s m hm).1).2.2.1 l h1 h2 p hp)
      (fun m hm l h1 h2 p hp ↦ (hmcSpec m (hms s m hm).1).2.2.2 l h1 h2 p hp) hij
    change ((fastShardEnergy 11 144 N (buildTreeMasks 128 11)
      (reflModePacks 11 N (ms s) (U1 s) (U2 s) mc) j i : ℕ) : ℤ) = _
    rw [h, List.sum_toFinset _ (hnodup s)]
    refine congrArg List.sum (List.map_congr_left fun m hm ↦ ?_)
    have hσm : σ m = s := (hms s m hm).2
    exact reflModeTerm_congr (re₁ := reflModeRe N (U1 s) (U2 s) mc)
      (im₁ := reflModeIm N (U1 s) (U2 s) mc) (by simp only [re_int, hσm])
      (by simp only [im_int, hσm]) i j
  have hE_par : ∀ (δ : ℕ) (hδ : δ < 2) (o : Bool), (o = true ↔ δ = 1) → ∀ j i, i + j < N →
      ∑ s ∈ univ.filter (fun s ↦ odd s = o), ((E s j i : ℕ) : ℤ) =
        dyadicReflEnergy N re_int im_int δ i j := by
    intro δ hδ o ho j i hij
    rw [dyadicReflEnergy_eq_sum_term N re_int im_int hδ hij, ← sum_filter]
    rw [sum_congr rfl fun s _ ↦ hE_term s j i hij]
    rw [← sum_biUnion]
    · refine sum_congr ?_ fun _ _ ↦ rfl
      ext m
      simp only [mem_biUnion, mem_filter, mem_univ, true_and, List.mem_toFinset, mem_range]
      constructor
      · rintro ⟨s, hos, hm⟩
        obtain ⟨hm82, _⟩ := hms s m hm
        refine ⟨hm82, ?_⟩
        have hp := hpar s m hm
        rcases Nat.mod_two_eq_zero_or_one ((m : ℤ) - 40).natAbs with h0 | h1
        · have : odd s ≠ true := fun h ↦ by have := hp.2 h; omega
          have ho' : o ≠ true := by rw [← hos]; exact this
          have : δ ≠ 1 := fun h ↦ ho' (ho.2 h)
          omega
        · have : odd s = true := hp.1 h1
          rw [hos] at this
          have := ho.1 this
          omega
      · rintro ⟨hm82, hδm⟩
        refine ⟨σ m, ?_, hσ m hm82⟩
        have hp := hpar (σ m) m (hσ m hm82)
        by_cases h1 : ((m : ℤ) - 40).natAbs % 2 = 1
        · rw [hp.1 h1, ho.2 (by omega)]
        · have h2 : odd (σ m) = false := by
            cases h : odd (σ m)
            · rfl
            · exact absurd (hp.2 h) h1
          have h3 : o = false := by
            cases o
            · rfl
            · exact absurd (ho.1 rfl) (by omega)
          rw [h2, h3]
    · intro s₁ _ s₂ _ hne
      simp only [Function.onFun]
      rw [Finset.disjoint_left]
      intro m h1 h2
      exact hne ((hms s₁ m (List.mem_toFinset.1 h1)).2.symm.trans
        (hms s₂ m (List.mem_toFinset.1 h2)).2)
  -- Weights
  have h5 : (2 * (N : ℝ)) * (1 - ((19995 : ℕ) : ℝ) / ((20000 : ℕ) : ℝ)) ≤ 5 := by
    have : (N : ℝ) ≤ 10000 := by exact_mod_cast hN
    norm_num; linarith
  obtain ⟨_, hW⟩ := buildReflFastWeights96_sound hN (by norm_num : 0 < 20000)
    (by norm_num : 19995 ≤ 20000) h5
  have haq : ((19995 : ℕ) : ℝ) / ((20000 : ℕ) : ℝ) = ((19995 : ℤ) : ℝ) / ((20000 : ℤ) : ℝ) := by
    push_cast; ring
  rw [haq] at hW
  have hres := refl_shards_total_l1_err_le (univ : Finset ι) odd (B := B) (R_DEN := 20000)
    (a := 19995) (b := (b : ℤ)) rfl (by norm_num) (by norm_num) (by norm_num)
    (by positivity) (by exact_mod_cast hb) (N := N) (L_ref := L_ref)
    (by rw [hBdef]; push_cast; exact_mod_cast hBl) hnorm hre_err him_err hparE hμ_eq
    (T := 2 * (5 : ℝ) ^ 46 / ((46 : ℕ).factorial : ℝ)) (by positivity)
    (fun i r ↦ ((buildReflFastWeights96 N 20000 19995 45).getD i #[]).getD r 0)
    (fun i hi r hr ↦ (hW i hi).2.1 r hr) (fun i hi ↦ (hW i hi).2.2)
    E hE_bdd (hE_par 0 (by norm_num) false (by simp))
    (hE_par 1 (by norm_num) true (by simp))
    (fun s k ↦ (out s).getD k 0) (fun s _ k hk ↦ hout s k hk)
  unfold reflHeadErr
  rw [← card_univ]
  exact hres

end

end Grothe.Upper.Weighted
