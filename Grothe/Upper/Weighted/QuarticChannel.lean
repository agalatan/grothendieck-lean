import Grothe.Upper.Rounding.Data.CayleyTCellData
import Grothe.Upper.Weighted.DyadicWick
import Grothe.Upper.Weighted.FastTransformSound

set_option warningAsError true

/-!
# Quartic channel head error from the sharded symmetric-power kernel

Combines `fastQuarticEnergyShard_sound`, `quarticHeadShardNumerators_spec`, the stacked quartic
Frobenius/energy error theorem and the order-`13` binomial truncation into a certified `ℓ¹` head
error for `bivarKernel (ofListQ pl) (ofListQ ql) (energy G_sm)` on `n < 1920`.

Agent-ID: gemini-753f
-/

namespace Grothe.Upper.Weighted

open Finset Polynomial MeasureTheory
open Grothe.Upper Grothe.Upper.Data Grothe.Upper.Kernel Grothe.Upper.Kernel.WideCell
open Grothe.Upper.Weighted.LaguerreKernel Grothe.Upper.Weighted.FastTransformKernel

noncomputable section

lemma cayleyTCellU_size : cayleyTCellU.size - 1 = 160 := by decide +kernel

/-- The quartic channel cell map. -/
def quarticChannelFn (cre33 : Array Int) : ℂ × ℂ → ℂ :=
  scaledWideCellFn 64 cayleyTCellU cayleyTCellU cayleyTCellLut cayleyTCellLut 33 15 cre33 #[]

lemma norm_toLp_le_one_of_bound {f : ℂ × ℂ → ℂ} (hf : MemLp f 2 mu2) (h1 : ∀ u, ‖f u‖ ≤ 1) :
    ‖hf.toLp f‖ ≤ 1 := by
  have h := Lp.norm_le_of_ae_bound (μ := mu2) (f := hf.toLp f) zero_le_one
    (by filter_upwards [hf.coeFn_toLp] with u hu; rw [hu]; exact h1 u)
  have hu : measureUnivNNReal mu2 = 1 := by simp [measureUnivNNReal]
  rw [hu] at h
  simpa using h

/-- Finite sums of energies over distinct bidegrees are at most `‖G‖² ≤ 1`. -/
lemma sum_energy_grade_le_one (G : Lp ℂ 2 mu2) (hG : ‖G‖ ≤ 1) (N : ℕ) :
    ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), energy G (2 * k + 1 - v, v) ≤ 1 := by
  let S : Finset (ℕ × ℕ) :=
    (range N ×ˢ range (2 * N + 2)).filter fun kv ↦ kv.2 < min (2 * kv.1 + 2) (N - kv.1)
  let φ : ℕ × ℕ → ℕ × ℕ := fun kv ↦ (2 * kv.1 + 1 - kv.2, kv.2)
  have hinj : Set.InjOn φ (S : Set (ℕ × ℕ)) := by
    intro ⟨k₁, v₁⟩ h₁ ⟨k₂, v₂⟩ h₂ heq
    simp only [S, Finset.mem_coe, mem_filter, mem_product, mem_range] at h₁ h₂
    simp only [φ, Prod.mk.injEq] at heq
    have : k₁ = k₂ := by omega
    ext <;> simp [this, heq.2]
  have hsum : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)), energy G (2 * k + 1 - v, v) =
      ∑ p ∈ S.image φ, energy G p := by
    rw [sum_image hinj]
    have h1 : ∑ k ∈ range N, ∑ v ∈ range (min (2 * k + 2) (N - k)),
          energy G (2 * k + 1 - v, v) =
        ∑ k ∈ range N, ∑ v ∈ range (2 * N + 2),
          if v < min (2 * k + 2) (N - k) then energy G (2 * k + 1 - v, v) else 0 := by
      refine sum_congr rfl fun k hk ↦ ?_
      have hkN : k < N := mem_range.1 hk
      refine (sum_congr rfl fun v hv ↦ ?_).trans
        (sum_subset (range_subset_range.2 (by omega)) fun v _ hvnot ↦ ?_)
      · rw [ite_eq_left (mem_range.1 hv)]
      · rw [mem_range] at hvnot; exact ite_eq_right hvnot
    rw [h1, ← sum_product', sum_filter]
  rw [hsum]
  have hs := hasSum_energy_bideg G
  calc ∑ p ∈ S.image φ, energy G p ≤ ‖G‖ ^ 2 :=
        sum_le_hasSum _ (fun p _ ↦ energy_nonneg G p) hs
    _ ≤ 1 := by
        have h0 : 0 ≤ ‖G‖ := norm_nonneg _
        nlinarith


private lemma abs_le_one_of_sq_add_sq_eq_one {x y : ℝ} (h : x ^ 2 + y ^ 2 = 1) : |x| ≤ 1 := by
  have h2 : x ^ 2 ≤ 1 := by nlinarith [sq_nonneg y]
  exact abs_le.2 ⟨by nlinarith [sq_nonneg (x + 1)], by nlinarith [sq_nonneg (x - 1)]⟩

private lemma le_two_of_le_add {a b c ε : ℝ} (h : a ≤ b + c) (hb : b ≤ 1) (hc : c ≤ ε)
    (hε : ε ≤ 1) : a ≤ 2 := by linarith

private lemma floor_scale_err (z : ℤ) :
    |((z / ((2 : ℤ) ^ 26 * (10 : ℤ) ^ 195) : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
      (z : ℝ) / (((2 : ℝ) ^ 116) * ((10 : ℝ) ^ 15) ^ 13)| ≤ 1 / ((2 : ℝ) ^ 90) := by
  set D : ℤ := (2 : ℤ) ^ 26 * (10 : ℤ) ^ 195 with hDdef
  have hD : (0 : ℤ) < D := by positivity
  have h := abs_ediv_sub_div_le_one z hD
  have hS : (0 : ℝ) < (2 : ℝ) ^ 90 := by positivity
  have hDR : ((D : ℤ) : ℝ) * (2 : ℝ) ^ 90 = ((2 : ℝ) ^ 116) * ((10 : ℝ) ^ 15) ^ 13 := by
    rw [hDdef]; push_cast; ring
  set q : ℝ := ((z / D : ℤ) : ℝ)
  have heq : q / ((2 : ℝ) ^ 90) - (z : ℝ) / (((2 : ℝ) ^ 116) * ((10 : ℝ) ^ 15) ^ 13) =
      (q - (z : ℝ) / ((D : ℤ) : ℝ)) / ((2 : ℝ) ^ 90) := by
    rw [← hDR]
    have hD0 : ((D : ℤ) : ℝ) ≠ 0 := by exact_mod_cast hD.ne'
    field_simp
  rw [heq, abs_div, abs_of_pos hS]
  exact div_le_div_of_nonneg_right h hS.le

private lemma sum_shardHeadApprox (cut : ℕ → ℕ) (N : ℕ) (ΔP ΔQ : ℝ[X]) (E_hat : ℕ → ℕ → ℝ)
    (hmono : ∀ a b, a ≤ b → b ≤ 15 → cut a ≤ cut b) :
    ∀ t ≤ 15, ∑ s ∈ range t, quarticShardHeadApprox N 13 (cut s) (cut (s + 1)) ΔP ΔQ E_hat =
      quarticShardHeadApprox N 13 (cut 0) (cut t) ΔP ΔQ E_hat
  | 0, _ => by
    rw [sum_range_zero]
    unfold quarticShardHeadApprox
    simp
  | t + 1, ht => by
    rw [sum_range_succ, sum_shardHeadApprox cut N ΔP ΔQ E_hat hmono t (by omega)]
    exact quarticShardHeadApprox_add N 13 (hmono 0 t (by omega) (by omega))
      (hmono t (t + 1) (by omega) ht) ΔP ΔQ E_hat

/-- **Quartic channel head error** from `15` grade shards `[cut s, cut (s + 1))` of
`fastQuarticEnergyShard` whose numerators were floor-divided to scale `2 ^ 90`. -/
theorem quartic_channel_head_err (cut σq : ℕ → ℕ)
    (hcut0 : cut 0 = 0) (hcut15 : cut 15 = 1920)
    (hmono : ∀ a b, a ≤ b → b ≤ 15 → cut a ≤ cut b)
    (hσq : ∀ k < 1920, σq k < 15 ∧ cut (σq k) ≤ k ∧ k < cut (σq k + 1))
    {sines cre33 : Array Int} (hcre : buildQuarticCre33 25600 sines = (true, cre33))
    {lag18 : Array (Array (Array Int))}
    (hlag : normLagMulti58 3584 1 1 cayleyTCellU ((List.range 18).map fun a ↦ (a, 1920)) =
      (true, lag18))
    {cNum sNum hDen seNum ceNum eDen : ℕ}
    (hcs : (cNum : ℝ) ^ 2 + (sNum : ℝ) ^ 2 = (hDen : ℝ) ^ 2) (hh : 0 < hDen)
    (hse : (seNum : ℝ) ^ 2 + (ceNum : ℝ) ^ 2 = (eDen : ℝ) ^ 2) (he : 0 < eDen)
    {cInt sInt nuInt : ℤ}
    (hc_abs : |cInt| ≤ b58Int) (hs_abs : |sInt| ≤ b58Int) (hnu_abs : |nuInt| ≤ b58Int)
    (hc_err : |((cInt : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - (cNum : ℝ) / (hDen : ℝ)| ≤ 1 / ((2 : ℝ) ^ 58))
    (hs_err : |((sInt : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - (sNum : ℝ) / (hDen : ℝ)| ≤ 1 / ((2 : ℝ) ^ 58))
    (hnu_err : |((nuInt : ℤ) : ℝ) / ((2 : ℝ) ^ 58) - (seNum : ℝ) / (eDen : ℝ)| ≤
      1 / ((2 : ℝ) ^ 58))
    {pInts qInts : Array Int} (hp_sz : 0 < pInts.size) (hq_sz : 1 < qInts.size)
    (en : ℕ → Array (Array Int)) (nums : ℕ → Array Int)
    (hen : ∀ s < 15, fastQuarticEnergyShard 1920 60 (cut s) (cut (s + 1)) cNum sNum hDen
      cInt sInt nuInt (buildQuarticBand33 8 1920 lag18 cre33) = (true, en s))
    (hnums : ∀ s < 15, ∀ n < 1920, (nums s).getD n 0 =
      (quarticHeadShardNumerators 1920 (cut s) (cut (s + 1)) pInts qInts (en s)).getD n 0 /
        ((2 : ℤ) ^ 26 * (10 : ℤ) ^ 195))
    {β : ℝ} (hβ0 : 0 ≤ β) (hβ_half : β ≤ 1 / 2) :
    let d15 : ℝ := (10 : ℝ) ^ 15
    let ΔP : ℝ[X] := (arrToPoly pInts.size pInts - C d15) * C (d15⁻¹)
    let ΔQ : ℝ[X] :=
      (-(∑ j ∈ range (qInts.size - 1), C ((qInts.getD (j + 1) 0 : ℤ) : ℝ) * X ^ j) - C d15) *
        C (d15⁻¹)
    let εq : ℝ := ((6 * (555 * 160 + 2 * 160 + 555 + 161 * 555 + 1920) + 4 * 1920 +
      4 * (18 * 1921 ^ 2) + 4 * 1920 ^ 2 : ℕ) : ℝ) / ((2 ^ 58 : ℤ) : ℝ)
    let ct : ℝ := (cNum : ℝ) / (hDen : ℝ)
    let st : ℝ := (sNum : ℝ) / (hDen : ℝ)
    let se : ℝ := (seNum : ℝ) / (eDen : ℝ)
    let ce : ℝ := (ceNum : ℝ) / (eDen : ℝ)
    let F := quarticChannelFn cre33
    ∃ hF1 : ∀ u, ‖F u‖ ≤ 1,
    let hGsm : MemLp (smoothMap ct st se ce F) 2 mu2 :=
      memLp_smoothMap ct st se ce
        (measurable_scaledWideCellFn 64 cayleyTCellU cayleyTCellU cayleyTCellLut
          cayleyTCellLut 33 15 cre33 #[]) hF1
    (l1 (1 + ΔP) ≤ 1 → l1 (-X * (1 + ΔQ)) ≤ 1 →
      (2 * (1920 : ℝ)) * l1 ΔP ≤ β → (2 * (1920 : ℝ)) * (l1 ΔQ / 3) ≤ β → 3 * εq ≤ 1 →
      ∑ n ∈ range 1920,
        |((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
          bivarKernel (1 + ΔP) (-X * (1 + ΔQ))
            (energy (hGsm.toLp (smoothMap ct st se ce F))) n| ≤
        15 * 1920 / ((2 : ℝ) ^ 90) + (3 * εq + 4 * β ^ 14 / ((14 : ℕ).factorial : ℝ))) := by
  intro d15 ΔP ΔQ εq ct st se ce F
  have hsz : (cayleyTCellU.size - 1) * (cayleyTCellU.size - 1) = 25600 := by
    rw [cayleyTCellU_size]
  obtain ⟨hF1, hcoef⟩ := buildQuarticCre33_sound cayley_u_ok cayley_u_ok cayley_lut_ok
    cayley_lut_ok (by rw [hsz]; exact hcre)
  rw [hsz] at hcoef
  refine ⟨hF1, ?_⟩
  intro hGsm hP1 hQ1 hΔP hΔQ hε1
  set G := hGsm.toLp (smoothMap ct st se ce F) with hGdef
  set μ := energy G with hμdef
  have hhR : (0 : ℝ) < (hDen : ℝ) := Nat.cast_pos.2 hh
  have heR : (0 : ℝ) < (eDen : ℝ) := Nat.cast_pos.2 he
  have hcsR : ct ^ 2 + st ^ 2 = 1 := by
    dsimp only [ct, st]; rw [div_pow, div_pow, ← add_div, hcs, div_self (pow_ne_zero 2 hhR.ne')]
  have hseR : se ^ 2 + ce ^ 2 = 1 := by
    dsimp only [se, ce]; rw [div_pow, div_pow, ← add_div, hse, div_self (pow_ne_zero 2 heR.ne')]
  have hcsN : (cNum : ℝ) ^ 2 + (sNum : ℝ) ^ 2 = (hDen : ℝ) ^ 2 := hcs
  -- Shard soundness
  have hsh := fun s (hs : s < 15) ↦ fastQuarticEnergyShard_sound (le_refl 1920) 60 (cut s)
    (cut (s + 1)) cNum sNum hDen cInt sInt nuInt (buildQuarticBand33 8 1920 lag18 cre33) (hen s hs)
  -- Global symmetric-power success and error
  have hok_all : ∀ n ≤ 1920, (globalUSymArr 60 cNum sNum hDen cInt sInt n).1 = true := by
    intro n hn
    by_cases hn' : n < 1920
    · obtain ⟨h1, h2, h3⟩ := hσq n hn'
      exact (hsh (σq n) h1).2.2.2.2.1 n h2 h3.le
    · have hn1 : n = 1920 := by omega
      have h := (hsh 14 (by norm_num)).2.2.2.2.1 n
      rw [hcut15] at h
      exact h (by rw [hn1]; exact hmono 14 15 (by norm_num) le_rfl |>.trans (by rw [hcut15]))
        (by omega)
  have hU := globalUSymInt_frobNorm_le 60 cNum sNum hDen 1920 cInt sInt hcsN hh hc_abs hs_abs
    hc_err hs_err hok_all
  -- Band errors
  obtain ⟨_, hlag_rows⟩ := normLagMulti58_sound cayley_u_ok hlag
  have hlag_sz : ∀ a < 18, (lag18.getD a #[]).size = 1920 := by
    intro a ha
    have h := hlag_rows a (by simp; omega)
    simp only [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range ha,
      Option.map_some, Option.getD_some] at h
    exact h.2.2.2.1
  have hlag_a : ∀ a < 18, ∀ n < 1920, ∀ b < 160,
      |(((lag18.getD a #[]).getD n #[]).getD b 0 : ℤ)| ≤ b58Int ∧
      |((((lag18.getD a #[]).getD n #[]).getD b 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 58) -
        normLagBin 1 cayleyTCellU a n b| ≤ 1 / ((2 : ℝ) ^ 58) := by
    intro a ha n hn b hb
    have h := hlag_rows a (by simp; omega)
    simp only [List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_range ha,
      Option.map_some, Option.getD_some] at h
    obtain ⟨hbd, herr⟩ := (h.2.2.2.2 n hn).2 b hb
    refine ⟨by rw [b58Int_eq]; exact hbd, ?_⟩
    simpa using herr
  obtain ⟨_, hband⟩ := buildQuarticBand33_spec 8 1920 (L_err := 555) (by norm_num)
    (by norm_num) cayley_u_ok lag18 cre33 hlag_sz hlag_a hcoef
  -- Quartic energy error theorem
  set bandFn := fun m p q ↦ ((((buildQuarticBand33 8 1920 lag18 cre33).getD m #[]).getD p
    #[]).getD q 0 : ℤ)
  let M_true := fun (m : ℕ) ↦
    let mSigned : ℤ := (m : ℤ) - 15
    exactMode 1920 (normLagBin 1 cayleyTCellU mSigned.natAbs)
      (cellSliceReal 64 (cayleyTCellU.size - 1) (cayleyTCellU.size - 1) cre33 m)
      (normLagBin 1 cayleyTCellU (1 - mSigned).natAbs)
  have hM_norm : ∑ m ∈ range 33, frobSq 1920 1920 (M_true m) ≤ 1 := by
    have h := sum_frobSq_exactMode_scaledWideCellFn_le_one zero_lt_one zero_lt_one 64 1920
      cayley_u_ok cayley_u_ok cayley_lut_ok cayley_lut_ok (by rw [cayleyTCellU_size])
      (by rw [cayleyTCellU_size]) 33 15 cre33 #[] hF1
    refine le_trans (sum_le_sum fun m _ ↦ le_add_of_nonneg_right (frobSq_nonneg _ _ _)) h
  have hB2 : (b58Int : ℤ) = 2 * 2 ^ 57 := by rw [b58Int_eq]; norm_num
  have hBR : ((b58Int : ℤ) : ℝ) = (2 : ℝ) ^ 58 := by rw [b58Int_eq]; push_cast; ring
  have hqe := quartic_energy_l1_err_le (B := b58Int) (H := 2 ^ 57) (by norm_num) hB2
    (N := 1920) (M_err := 555 * 160 + 2 * 160 + 555 + 161 * 555 + 1920) (R_err := 18 * 1921 ^ 2)
    (by rw [hBR]; norm_num) hcsR (nu₀ := se)
    (abs_le_one_of_sq_add_sq_eq_one hseR)
    (nu_int := nuInt) hnu_abs (by rw [hBR]; exact hnu_err) (M_true := M_true) (band := bandFn)
    hM_norm
    (fun m hm ↦ by
      have h := (hband m hm).2
      rw [hBR]
      simpa only [M_true, cayleyTCellU_size, Int.ofNat_eq_natCast] using h)
    (U_int := globalUSymInt 60 cNum sNum hDen cInt sInt)
    (fun n hn ↦ by
      have h := (hU n hn).2
      rw [hBR]
      refine h.trans (div_le_div_of_nonneg_right ?_ (by positivity))
      have : ((n + 1 : ℕ) : ℝ) ^ 2 ≤ (1921 : ℝ) ^ 2 := by
        have : ((n + 1 : ℕ) : ℝ) ≤ 1921 := by exact_mod_cast (by omega : n + 1 ≤ 1921)
        exact pow_le_pow_left₀ (by positivity) this 2
      push_cast at this ⊢; linarith)
  obtain ⟨_, hqe2⟩ := hqe
  set W_int := dyadicQuarticWick b58Int bandFn (dyadicAtten b58Int nuInt) with hWdef
  set U_int := globalUSymInt 60 cNum sNum hDen cInt sInt with hUdef
  -- Shard uniqueness
  have huniq : ∀ s < 15, ∀ k, cut s ≤ k → k < cut (s + 1) → σq k = s := by
    intro s hs k h1 h2
    have hk : k < 1920 := by
      have := hmono (s + 1) 15 (by omega) le_rfl; rw [hcut15] at this; omega
    obtain ⟨hσ1, hσ2, hσ3⟩ := hσq k hk
    by_contra hne
    rcases Nat.lt_or_gt_of_ne hne with hlt | hgt
    · have := hmono (σq k + 1) s (by omega) (by omega); omega
    · have := hmono (s + 1) (σq k) (by omega) (by omega); omega
  -- Global normalized energies
  let E_hat : ℕ → ℕ → ℝ := fun k v ↦
    ((((en (σq k)).getD (k - cut (σq k)) #[]).getD v 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 116)
  have hE_shard : ∀ s < 15, ∀ k, cut s ≤ k → k < cut (s + 1) → ∀ v < min (2 * k + 2) (1920 - k),
      E_hat k v = ((((en s).getD (k - cut s) #[]).getD v 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 116) := by
    intro s hs k h1 h2 v _
    simp only [E_hat, huniq s hs k h1 h2]
  have hEdyad : ∀ k < 1920, ∀ v < min (2 * k + 2) (1920 - k),
      0 ≤ E_hat k v ∧ E_hat k v = ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
        if p₂ + q₂ = v then
          (((dyadicQuarticRot b58Int 1920 U_int W_int k p₂ q₂ : ℤ) : ℝ) / ((b58Int : ℤ) : ℝ)) ^ 2
        else 0 := by
    intro k hk v hv
    obtain ⟨hs1, hs2, hs3⟩ := hσq k hk
    obtain ⟨_, _, _, _, _, _, hrows⟩ := hsh (σq k) hs1
    obtain ⟨_, hval⟩ := hrows k hs2 hs3
    obtain ⟨h0, heq⟩ := hval v hv
    refine ⟨div_nonneg (by exact_mod_cast h0) (by positivity), ?_⟩
    simp only [E_hat]
    rw [heq, Int.cast_sum, sum_div]
    refine sum_congr rfl fun p₂ _ ↦ ?_
    rw [Int.cast_sum, sum_div]
    refine sum_congr rfl fun q₂ _ ↦ ?_
    split_ifs
    · rw [hBR]; push_cast; ring
    · simp
  -- Energies of the smoothed map
  have hμ_eq : ∀ k < 1920, ∀ v < min (2 * k + 2) (1920 - k),
      μ (2 * k + 1 - v, v) = ∑ p₂ ∈ range (k + 2), ∑ q₂ ∈ range (k + 1),
        if p₂ + q₂ = v then exactQuarticRot 1920 ct st (exactQuarticWick M_true se) k p₂ q₂ ^ 2
        else 0 :=
    fun k hk v hv ↦ smoothed_quartic_energy_eq_exactQuarticRot hcsR hseR 64 1920 cayley_u_ok
      cayley_u_ok cayley_lut_ok cayley_lut_ok (by rw [cayleyTCellU_size])
      (by rw [cayleyTCellU_size]) cre33 hF1 hk hv
  have hE_err : ∑ k ∈ range 1920, ∑ v ∈ range (min (2 * k + 2) (1920 - k)),
      |E_hat k v - μ (2 * k + 1 - v, v)| ≤ 3 * εq := by
    have hεq : εq = ((6 * (555 * 160 + 2 * 160 + 555 + 161 * 555 + 1920) + 4 * 1920 +
        4 * (18 * 1921 ^ 2) + 4 * 1920 ^ 2 : ℕ) : ℝ) / ((b58Int : ℤ) : ℝ) := by
      rw [hBR]; simp only [εq]; push_cast; ring
    rw [hεq]
    refine le_trans (le_of_eq ?_) hqe2
    refine sum_congr rfl fun k hk ↦ sum_congr rfl fun v hv ↦ ?_
    rw [(hEdyad k (mem_range.1 hk) v (mem_range.1 hv)).2,
      hμ_eq k (mem_range.1 hk) v (mem_range.1 hv)]
  have hE0 : ∀ k < 1920, ∀ v < min (2 * k + 2) (1920 - k), 0 ≤ E_hat k v :=
    fun k hk v hv ↦ (hEdyad k hk v hv).1
  have hGn : ‖G‖ ≤ 1 := norm_toLp_le_one_of_bound hGsm (norm_smoothMap_le ct st se ce hF1)
  have hμ1 := sum_energy_grade_le_one G hGn 1920
  have hmass : ∑ k ∈ range 1920, ∑ v ∈ range (min (2 * k + 2) (1920 - k)), E_hat k v ≤ 2 := by
    have hle : ∑ k ∈ range 1920, ∑ v ∈ range (min (2 * k + 2) (1920 - k)), E_hat k v ≤
        ∑ k ∈ range 1920, ∑ v ∈ range (min (2 * k + 2) (1920 - k)), μ (2 * k + 1 - v, v) +
          ∑ k ∈ range 1920, ∑ v ∈ range (min (2 * k + 2) (1920 - k)),
            |E_hat k v - μ (2 * k + 1 - v, v)| := by
      rw [← sum_add_distrib]
      refine sum_le_sum fun k _ ↦ ?_
      rw [← sum_add_distrib]
      exact sum_le_sum fun v _ ↦ by linarith [le_abs_self (E_hat k v - μ (2 * k + 1 - v, v))]
    exact le_two_of_le_add hle hμ1 hE_err hε1
  have hparμ : ∀ p : ℕ × ℕ, (p.1 + p.2) % 2 = 0 → μ p = 0 :=
    fun p hp ↦ energy_eq_zero_of_even hGsm
      (fun c u hc ↦ smoothMap_rot2 ct st se ce
        (fun _ v hc' ↦ scaledWideCellFn_rot2 64 _ _ _ _ 33 15 cre33 #[] hc' v) hc u) p hp
  have htot := quartic_head_total_l1_err_le (N := 1920) (h := 13) hP1 hQ1 hβ0 hβ_half hΔP hΔQ
    hparμ hE0 hmass hE_err
  -- Shard numerators
  have hshard_coeff : ∀ s < 15, ∀ n < 1920,
      |(((nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        (quarticShardHeadApprox 1920 13 (cut s) (cut (s + 1)) ΔP ΔQ E_hat).coeff n| ≤
        1 / ((2 : ℝ) ^ 90) := by
    intro s hs n hn
    have hspec := quarticHeadShardNumerators_spec (hmono s (s + 1) (by omega) (by omega))
      (by have := hmono (s + 1) 15 (by omega) le_rfl; rw [hcut15] at this; exact this)
      pInts qInts hp_sz hq_sz (en s) E_hat (hE_shard s hs)
    rw [← hspec.2 n hn, hnums s hs n hn]
    exact floor_scale_err _
  have hsum_shards : ∀ n, ∑ s ∈ range 15,
      (quarticShardHeadApprox 1920 13 (cut s) (cut (s + 1)) ΔP ΔQ E_hat).coeff n =
      (quarticHeadApprox 1920 13 ΔP ΔQ E_hat).coeff n := by
    intro n
    rw [← finsetSum_coeff, sum_shardHeadApprox cut 1920 ΔP ΔQ E_hat hmono 15 le_rfl, hcut0,
      hcut15, quarticShardHeadApprox_full]
  have hpt : ∀ n ∈ range 1920,
      |((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n| ≤
        15 / ((2 : ℝ) ^ 90) +
          |(quarticHeadApprox 1920 13 ΔP ΔQ E_hat).coeff n -
            bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n| := by
    intro n hn
    have hnN := mem_range.1 hn
    rw [← hsum_shards n, Int.cast_sum, sum_div]
    have h1 : |∑ s ∈ range 15, ((((nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        (quarticShardHeadApprox 1920 13 (cut s) (cut (s + 1)) ΔP ΔQ E_hat).coeff n)| ≤
        15 / ((2 : ℝ) ^ 90) := by
      refine (abs_sum_le_sum_abs _ _).trans ?_
      calc _ ≤ ∑ _s ∈ range 15, 1 / ((2 : ℝ) ^ 90) :=
            sum_le_sum fun s hs ↦ hshard_coeff s (mem_range.1 hs) n hnN
        _ = 15 / ((2 : ℝ) ^ 90) := by simp; ring
    rw [sum_sub_distrib] at h1
    exact (abs_sub_le _ _ _).trans (add_le_add h1 le_rfl)
  calc ∑ n ∈ range 1920, |((∑ s ∈ range 15, (nums s).getD n 0 : ℤ) : ℝ) / ((2 : ℝ) ^ 90) -
        bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n|
      ≤ ∑ n ∈ range 1920, (15 / ((2 : ℝ) ^ 90) +
          |(quarticHeadApprox 1920 13 ΔP ΔQ E_hat).coeff n -
            bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n|) := sum_le_sum hpt
    _ = 15 * 1920 / ((2 : ℝ) ^ 90) + ∑ n ∈ range 1920,
          |(quarticHeadApprox 1920 13 ΔP ΔQ E_hat).coeff n -
            bivarKernel (1 + ΔP) (-X * (1 + ΔQ)) μ n| := by
        rw [sum_add_distrib]; simp; ring
    _ ≤ 15 * 1920 / ((2 : ℝ) ^ 90) + (3 * εq + 4 * β ^ 14 / ((14 : ℕ).factorial : ℝ)) :=
        add_le_add le_rfl htot

end

end Grothe.Upper.Weighted
