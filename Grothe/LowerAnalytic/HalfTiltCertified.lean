import Grothe.LowerAnalytic.HalfTiltEnclosure
import Mathlib.Data.List.Dedup

/-!
# Certification of the Gaussian benchmark samples

There are fourteen distinct sphere trials, eight distinct peak triples
and one extra endpoint. The checker shares the two bounds returned by
each quadrature, and removes repeated trials before evaluating them.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

private def sphereKey (j : GridTrial) : ℚ × ℚ := (j.w, j.B)

private def sphereOK (j : ℚ × ℚ) : Bool :=
  decide (validPrice 0.8129036 0.1346442 (j.1^2) ∧
    upperPrice 0.8129036 0.1346442 (j.1^2) ≤ j.2)

/-- The first two upper bands have the same data for their three samples. -/
private structure Peak where
  l : ℚ
  b : ℚ
  scale : ℚ
  x : ℚ
  step : ℚ
  cap : ℚ
  deriving DecidableEq

private def peakKey (b : Band) : Peak :=
  ⟨b.baseLinear, b.baseCubic, b.scale, b.tangent.x, b.step, b.tangent.value⟩

private def priced (p : Peak) (v : ℚ) : ℚ × ℚ :=
  let bounds := enclosure p.l p.b v
  let cost := p.scale / (7519/10000) * v
  (bounds.1 - cost, bounds.2 - cost)

private def peakOK (p : Peak) : Bool :=
  let left := priced p (p.x - p.step)
  let mid := priced p p.x
  let right := priced p (p.x + p.step)
  decide (validPrice p.l p.b (p.x - p.step) ∧ validPrice p.l p.b p.x ∧
    validPrice p.l p.b (p.x + p.step) ∧
    left.2 ≤ mid.1 ∧ right.2 ≤ mid.1 ∧
    2 * mid.2 - left.1 ≤ p.cap ∧ 2 * mid.2 - right.1 ≤ p.cap)

private def endpointOK (b : Band) : Bool :=
  if 1 < b.stretch then
    decide (validPrice b.baseLinear b.baseCubic b.energy ∧
      (priced (peakKey b) b.energy).2 ≤ riceEndpoint)
  else true

/-- All numerical comparisons, with repeated input rows removed. -/
def checkSamples : Bool :=
  (gridTrials.map sphereKey).dedup.all sphereOK &&
    ((bands.drop 12).map peakKey).dedup.all peakOK &&
    (bands.drop 12).all endpointOK

private noncomputable def target (p : Peak) (v : ℝ) : ℝ :=
  sample p.l p.b v - (p.scale : ℝ) / (7519/10000) * v

private theorem priced_sound (p : Peak) {v : ℚ} (hv : validPrice p.l p.b v) :
    ((priced p v).1 : ℝ) ≤ target p v ∧ target p v ≤ ((priced p v).2 : ℝ) := by
  obtain ⟨hl, hu⟩ := price_sound hv
  simp only [priced, target, Rat.cast_sub, Rat.cast_mul, Rat.cast_div, Rat.cast_ofNat]
  exact ⟨sub_le_sub hl le_rfl, sub_le_sub hu le_rfl⟩

private theorem peak_sound (p : Peak) (h : peakOK p = true) :
    ThreeValues (target p) p.x p.step p.cap := by
  unfold peakOK at h
  dsimp only at h
  obtain ⟨hl, hm, hr, h₁, h₂, h₃, h₄⟩ := of_decide_eq_true h
  have L := priced_sound p hl
  have M := priced_sound p hm
  have R := priced_sound p hr
  rw [Rat.cast_sub] at L
  rw [Rat.cast_add] at R
  have h₃' := (Rat.cast_le (K := ℝ)).mpr h₃
  have h₄' := (Rat.cast_le (K := ℝ)).mpr h₄
  push_cast at h₃' h₄'
  refine ⟨L.2.trans (((Rat.cast_le (K := ℝ)).mpr h₁).trans M.1),
    R.2.trans (((Rat.cast_le (K := ℝ)).mpr h₂).trans M.1), ?_, ?_⟩
  · linarith only [M.2, L.1, h₃']
  · linarith only [M.2, R.1, h₄']

theorem riceSamples_checked : checkSamples = true := by
  native_decide

/-- The finite integral bounds needed to certify every Rice price. -/
theorem riceSamples_cert : RiceSamples := by
  have h := riceSamples_checked
  simp only [checkSamples, Bool.and_eq_true, List.all_eq_true, List.mem_dedup] at h
  obtain ⟨⟨hs, hp⟩, he⟩ := h
  constructor
  · intro j hj
    have hc := hs (sphereKey j) (List.mem_map_of_mem hj)
    unfold sphereOK sphereKey at hc
    obtain ⟨hv, hu⟩ := of_decide_eq_true hc
    have h' := (price_sound hv).2.trans ((Rat.cast_le (K := ℝ)).mpr hu)
    norm_num at h' ⊢
    exact h'
  · intro b hb
    exact peak_sound (peakKey b) (hp _ (List.mem_map_of_mem hb))
  · intro b hb hcut
    have hc := he b hb
    rw [endpointOK, ite_eq_left hcut] at hc
    obtain ⟨hv, hu⟩ := of_decide_eq_true hc
    exact (priced_sound (peakKey b) hv).2.trans ((Rat.cast_le (K := ℝ)).mpr hu)

end Grothe.LowerAnalytic.HalfTilt
