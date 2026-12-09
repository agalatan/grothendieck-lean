import Grothe.Lower.Cert.FirstChaos
import Grothe.LowerAnalytic.SparseSteinBound
import Grothe.LowerAnalytic.CoupledRows.Envelope

set_option warningAsError true

/-! # First-chaos retuning of the identity-tail witness

The first-chaos payoff on the same pair is bounded by its visible amplitude squared.
Below `t = 2043 / 2560` the sparse row schedule controls this amplitude and the identity-tail
payoff jointly. From `t = 2043 / 2560` upward the coupled pairs `(row06, row07)`,
`(row07, row09)`, and `(row09, row13)` close the remaining physical range
`t ≤ √π / 2 < 8862269255 / 10^10`.

Agent-ID: codex-a7c4
-/

namespace Grothe.LowerAnalytic.FirstChaosProfile

open Grothe.Lower

private abbrev a : ℚ := 19524846033/20000000000
private abbrev b : ℚ := 2639/10000000
private abbrev c : ℚ := 469875967/20000000000

private theorem lowCheck :
    SparseEnvelope.riceMixedCheckAt CoupledRows.cutLow a b c FirstChaos.cap = true := by
  decide +kernel

/-- Convex mixing with the first-chaos projector scales the cubic and tail coefficients. -/
theorem payoff_split (n : ℕ) (w : ℝ) (f g : L2G n) :
    VOf n ((1-w)*(191/250)) ((1-w)*(47/2000)) f g =
      (1-w)*VOf n (191/250) (47/2000) f g + w*(tOf n f g ^ 2 - ‖PkOf n f g‖^2) := by
  rw [VOf_eq, VOf_eq]
  ring

/-- The coupled physical row schedule bounds the retuned payoff on every unimodular pair. -/
theorem phase_budget (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n)
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    let w : ℝ := FirstChaos.weight
    VOf n ((1-w)*(191/250)) ((1-w)*(47/2000)) f g ≤ (FirstChaos.cap : ℝ) := by
  obtain ⟨m, rfl⟩ : ∃ m, n=m+1 := ⟨n-1,by omega⟩
  have he : epsHat (191/250) (47/2000) = ε := by norm_num [epsHat, ε]
  have hν : 2*nuHat (47/2000)+1/2 = (massC : ℝ) := by norm_num [nuHat,massC]
  obtain ⟨v,hv,hred⟩ :=
    circularReductionHyp_of_nodeCaps_sharp he hcaps (n := m) (by omega) f g hf hg
  have hm := massRow_frame (m+1) (by omega) he hν hf hg
  have hrice : CircularSharedReduction rowData _ _ _ _ (physicalScale (tOf (m+1) f g)) :=
    hred.weaken fun _ h ↦ h.1
  have hold : CircularSharedReduction rowData _ _ _ _ := hrice.weaken fun _ h ↦ h.1
  have bound : (a:ℝ)*VhatOf (m+1) (191/250) (47/2000) f g+
      (b:ℝ)*(tOf (m+1) f g)^2+(c:ℝ) ≤ (FirstChaos.cap:ℝ) := by
    by_cases ht : tOf (m+1) f g < (CoupledRows.cutLow : ℝ)
    · exact SparseEnvelope.rice_mixed_profile_below_at CoupledRows.cutLow a b c FirstChaos.cap
        (by decide +kernel) lowCheck hv (norm_nonneg _) (tOf_le (m+1) hf hg) ht hold
        (tight_scalar_rows _ _ _ v hm hold)
        (fun l hl hc ↦ SparseStein.actual_deductions_band (SparseEnvelope.riceBand l) hrice
          (fun _ h0 h93 hp ↦ SparseEnvelope.scale_le_of_checked hc hl h0 h93 hp))
    · exact CoupledRows.coupled_bound_above hv (le_of_not_gt ht) hred
  dsimp only
  rw [payoff_split,VOf_eq_hat (m+1) _ (by norm_num) hf hg]
  norm_num [a,b,c,FirstChaos.weight] at bound ⊢
  simp only [tOf] at bound ⊢
  linarith only [bound,sq_nonneg ‖PkOf (m+1) f g‖]

end Grothe.LowerAnalytic.FirstChaosProfile
