import Grothe.LowerAnalytic.LowerBoundTight
import Grothe.Lower.ResponsePenalty
import Grothe.LowerAnalytic.HalfTiltGlobal

/-!
# Transport the existing identity-tail certificate to the pure cubic

Retaining the row square lets us charge the lost tail to the energy left
after projecting the half-sum onto both chaoses. This proves the low
amplitude range directly from the repository's existing node caps.

Agent-ID: codex-4db8, #1245 and #1373. Retuned by codex-c71e, #1309.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Grothe.Lower

private def ratio : ℚ := (756372 / 1000000) / ε
private def price : ℚ := 94 / 1953

private def intercept (a : EnvRow) : ℚ :=
  ratio * (a.C + price - 2 * a.beta ^ 2 * price / (ε * (ε + price)))

private def retunedMax (a : EnvRow) (l u : ℚ) : ℚ :=
  quadMax (intercept a) (-2 * ratio * a.ell) (1 - ratio * price) l u

private structure Cell where
  l : ℚ
  u : ℚ
  i : ℕ

private def cells : List Cell :=
  [⟨0, 29/100, 0⟩, ⟨29/100, 1/2, 1⟩, ⟨1/2, 63/100, 2⟩, ⟨63/100, 18/25, 3⟩,
   ⟨18/25, 726/1000, 4⟩]

/-- With the same cubic direction in both squares, taking weights 1/4 and
3/4 saves the variance of their centres. -/
private def joint (a b : EnvRow) : EnvRow :=
  ⟨(a.ell + 3*b.ell)/4, (a.beta + 3*b.beta)/4,
    (a.C + 3*b.C)/4 - 3*(a.beta-b.beta)^2/(8*ε)⟩

private theorem joint_sound {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {V t : ℝ} {x v : E} (hv : ‖v‖^2 = 2) {a b : EnvRow}
    (ha : RowOf a V t x v) (hb : RowOf b V t x v) : RowOf (joint a b) V t x v := by
  unfold RowOf RowHolds at ha hb ⊢
  simp only [norm_add_sq_real, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, hv,
    real_inner_smul_right] at ha hb ⊢
  norm_num [joint, ε] at ha hb ⊢
  linarith only [ha, hb]

private def lowRow (i : ℕ) : Option EnvRow :=
  if i = 4 then
    some (joint (getElem envRowsTight 2 (by decide)) (getElem envRowsTight 3 (by decide)))
  else envRowAtPure envRowsTight massS (1/4) i

private theorem lowRow_sound {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {V t : ℝ} {x v : E} (hv : ‖v‖^2 = 2)
    (h : ∀ k m a, envRowAtPure envRowsTight massS m k = some a → RowOf a V t x v)
    {i : ℕ} {a : EnvRow} (ha : lowRow i = some a) : RowOf a V t x v := by
  unfold lowRow at ha
  split at ha
  · cases ha
    exact joint_sound hv (h 3 (1/4) _ rfl) (h 4 (1/4) _ rfl)
  · exact h _ _ _ ha

private def checkCell (d : Cell) : Bool :=
  match lowRow d.i with
  | none => false
  | some a => decide (retunedMax a d.l d.u ≤ 17828386647/25000000000)

private theorem checked : cells.all checkCell = true := by decide +kernel

private theorem covers : chainTo Cell.l Cell.u 0 (726/1000) cells = true := by
  decide +kernel

private theorem pay_square {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]
    {x v : E} (hv : ‖v‖ ^ 2 = 2) (b : ℝ) :
    2 * b ^ 2 * (price : ℝ) / ((ε : ℝ) * (ε + (price : ℝ))) ≤
      (ε : ℝ) * ‖x + (b / (ε : ℝ)) • v‖ ^ 2 + (price : ℝ) * ‖x‖ ^ 2 := by
  have h := ResponsePenalty.complete_square ((ε : ℝ) + price) b (b ^ 2 / (ε : ℝ))
    (by norm_num [ε, price]) x v
  rw [hv] at h
  rw [norm_add_sq_real, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, hv, real_inner_smul_right]
  norm_num [price, ε] at h ⊢
  linarith only [h]

private theorem retune {n : ℕ} {f g : L2G n}
    (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    {v : L2G n} (hv : ‖v‖ ^ 2 = 2) {a : EnvRow}
    (ha : RowOf a (VhatOf n (191/250) (47/2000) f g) (tOf n f g) (QhOf n f g) v) :
    VOf n (756372/1000000) 0 f g ≤ (intercept a : ℝ)
      + ((-2 * ratio * a.ell : ℚ) : ℝ) * tOf n f g
      + ((1 - ratio * price : ℚ) : ℝ) * tOf n f g ^ 2 := by
  have hp := normSq_starProjection_add_le (H10 n) (H21 n) (H21_le_orthogonal n) (hOf n f g)
  change tOf n f g ^ 2 + ‖QhOf n f g‖ ^ 2 ≤ _ at hp
  have hk := normSq_hOf_add_normSq_kOf n hf hg
  have hs := pay_square (x := QhOf n f g) hv a.beta
  unfold RowOf RowHolds VhatOf at ha
  rw [VOf_zero]
  norm_num [intercept, ratio, price, epsHat, nuHat, ε] at ha hs ⊢
  linarith only [ha, hs, hp, hk, sq_nonneg ‖PkOf n f g‖]

/-- Every pair with amplitude at most .726 satisfies the target cap.
Only the node caps already used in the main theorem are needed. -/
theorem low_amplitude (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n)
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 726/1000) :
    VOf n (756372/1000000) 0 f g ≤ 17828386647/25000000000 := by
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1, by omega⟩
  have he : epsHat (191/250) (47/2000) = ε := by norm_num [epsHat, ε]
  have hν : 2*nuHat (47/2000)+1/2 = (massC : ℝ) := by norm_num [nuHat,massC]
  obtain ⟨v,hv,hred⟩ :=
    circularReductionHyp_of_nodeCaps he hcaps (n := m) (by omega) f g hf hg
  have hm := massRow_frame (m+1) (by omega) he hν hf hg
  obtain ⟨d,hd,hl,hu⟩ :=
    chainTo_sound Cell.l Cell.u cells 0 _ covers (tOf (m+1) f g)
      (by rw [Rat.cast_zero]; exact norm_nonneg _) (by push_cast; exact ht)
  have hc := List.all_eq_true.mp checked d hd
  unfold checkCell at hc
  cases ha : lowRow d.i with
  | none => rw [ha] at hc; contradiction
  | some a =>
    rw [ha] at hc
    have hrow := lowRow_sound hv (tight_scalar_rows _ _ _ v hm hred) ha
    refine (retune hf hg hv hrow).trans
      ((quadVal_le_quadMax _ _ _ _ _ _ hl hu).trans ?_)
    have hq : (retunedMax a d.l d.u : ℝ) ≤ ((17828386647/25000000000 : ℚ) : ℝ) :=
      Rat.cast_le.mpr (of_decide_eq_true hc)
    push_cast at hq
    exact hq

end Grothe.LowerAnalytic.HalfTilt
