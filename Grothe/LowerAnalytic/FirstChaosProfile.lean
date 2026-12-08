import Grothe.Lower.Cert.FirstChaos
import Grothe.Lower.Cert.Row06Reserve
import Grothe.LowerAnalytic.SparseSteinBound
import Grothe.LowerAnalytic.CoupledRows.Envelope

set_option warningAsError true

/-! # First-chaos retuning of the identity-tail witness

The first-chaos payoff on the same pair is bounded by its visible amplitude squared.
Below `t = 2133 / 2560` the sparse row schedule controls this amplitude and the identity-tail
payoff jointly; from `t = 2133 / 2560` upward the coupled pairs `(row07, row09)` and
`(row09, row13)` close the remaining physical range `t ≤ √π / 2 < 8862269255 / 10^10`.

Agent-ID: codex-a7c4
-/

namespace Grothe.LowerAnalytic.FirstChaosProfile

open Grothe.Lower

private abbrev a : ℚ := CoupledRows.coeffA
private abbrev b : ℚ := CoupledRows.coeffB
private abbrev c : ℚ := CoupledRows.coeffC

/-- The extra row-06 expectation bound and the exact scalar check it finances.
An alternative proof may use another pair of coefficients, with no change to the
witness, the high-amplitude check or the finite-matrix transfer. Agent-ID: codex-a6e3. -/
def Reserve : Prop :=
  ∃ A B : ℚ, SparseOuter.Row6Bound A B ∧ 0 < row06.cap - A ∧
    0 < (B-row06.kappa)*row06.delta^2 ∧
    SparseEnvelope.riceMixedCheckAtOfPrice (SparseOuter.priceWith A B)
      CoupledRows.cutLow a b c FirstChaos.cap = true

set_option maxHeartbeats 2000000 in
/-- The root package discharges the reserve from its own moment and Stein data. -/
theorem reserve : Reserve := by
  refine ⟨1308946/1000000, 10825/10000, ?_, by decide +kernel,
    by decide +kernel, by decide +kernel⟩
  intro d F G x σ Ψ _ _ hM hS hσ hmax hc hi
  push_cast
  rcases le_total σ (225/1000) with h | h
  · have hb := SparseOuter.law_bound hM hσ (Ψ := fun s ↦ Ψ s-capPad)
      (A := 1306702479/1000000000) (B := 563/500)
      (fun s hs ↦ SparseOuter.cap6 hc hs) hi
    linarith only [hb, pow_le_pow_left₀ hσ h 2]
  · exact row06_reserve (Ψ := fun s ↦ Ψ s-capPad) hM hS hc h hmax hi

/-- Convex mixing with the first-chaos projector scales the cubic and tail coefficients. -/
theorem payoff_split (n : ℕ) (w : ℝ) (f g : L2G n) :
    VOf n ((1-w)*(191/250)) ((1-w)*(47/2000)) f g =
      (1-w)*VOf n (191/250) (47/2000) f g + w*(tOf n f g ^ 2 - ‖PkOf n f g‖^2) := by
  rw [VOf_eq, VOf_eq]
  ring

/-- The coupled physical row schedule bounds the retuned payoff on every unimodular pair. -/
theorem phase_budget_of_reserve (hr : Reserve) (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n)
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
    · obtain ⟨A,B,hbound,hh,hk,hcheck⟩ := hr
      exact SparseEnvelope.rice_mixed_profile_below_at_of_price (SparseOuter.priceWith A B)
        CoupledRows.cutLow a b c FirstChaos.cap
        (by decide +kernel) hcheck hv (norm_nonneg _) (tOf_le (m+1) hf hg) ht
        (SparseOuter.actual_deductions_of_bound hbound hh hk hold)
        (tight_scalar_rows _ _ _ v hm hold)
        (fun l hl hc ↦ SparseStein.actual_deductions_band (SparseEnvelope.riceBand l) hrice
          (fun _ h0 h93 hp ↦ SparseEnvelope.scale_le_of_checked hc hl h0 h93 hp))
    · exact CoupledRows.coupled_bound_above hv (le_of_not_gt ht) hred
  dsimp only
  rw [payoff_split,VOf_eq_hat (m+1) _ (by norm_num) hf hg]
  norm_num [a, b, c, CoupledRows.coeffA, CoupledRows.coeffB, CoupledRows.coeffC,
    FirstChaos.weight] at bound ⊢
  simp only [tOf] at bound ⊢
  linarith only [bound,sq_nonneg ‖PkOf (m+1) f g‖]

theorem phase_budget (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n)
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n))) :
    let w : ℝ := FirstChaos.weight
    VOf n ((1-w)*(191/250)) ((1-w)*(47/2000)) f g ≤ (FirstChaos.cap : ℝ) :=
  phase_budget_of_reserve reserve hcaps hn hf hg

/-- A unimodular phase rotation converts the real payoff budget into the complex scalar cap. -/
theorem scalar_cap_of_reserve (hr : Reserve) (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n) :
    let w : ℝ := FirstChaos.weight
    WitnessCap n ((1-w)*(191/250)) ((1-w)*(47/2000)) FirstChaos.cap := by
  dsimp only
  intro f hf g hg
  obtain ⟨θ,hθ,hθw⟩ := exists_phase
    (inner ℂ f (witness n ((1-(FirstChaos.weight:ℝ))*(191/250))
      ((1-(FirstChaos.weight:ℝ))*(47/2000)) g))
  have hg' := smul_mem_unimod n hθ hg
  have hh := phase_budget_of_reserve hr hcaps hn hf hg'
  dsimp only at hh
  rwa [VOf,map_smul,inner_smul_right,hθw,Complex.ofReal_re] at hh

theorem scalar_cap (hcaps : TailNodeCaps (nuHat (47/2000))) {n : ℕ} (hn : 2 ≤ n) :
    let w : ℝ := FirstChaos.weight
    WitnessCap n ((1-w)*(191/250)) ((1-w)*(47/2000)) FirstChaos.cap :=
  scalar_cap_of_reserve reserve hcaps hn

end Grothe.LowerAnalytic.FirstChaosProfile

namespace Grothe.Statement

open Grothe.Lower Grothe.LowerAnalytic

/-- The retuned witness gives its exact finite-matrix endpoint from the original node caps. -/
theorem firstChaosEndpoint_of_reserve (hr : FirstChaosProfile.Reserve)
    (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hne : ∃ K, IsBound K) : (FirstChaos.endpoint : ℝ) ≤ complexGrothendieckConstant := by
  have hT := transferInputs_of_witnessCap (by norm_num [FirstChaos.weight])
    (by norm_num [FirstChaos.weight]) 2 (fun _ hn ↦ FirstChaosProfile.scalar_cap_of_reserve hr hcaps hn)
  rw [FirstChaos.endpoint,Rat.cast_div,Rat.cast_one]
  exact le_csInf hne fun _ hK ↦ transfer_lower hT (isBound_iff.mp hK)

theorem firstChaosEndpoint_le_of_tailNodeCaps (hcaps : TailNodeCaps (nuHat (47/2000)))
    (hne : ∃ K, IsBound K) : (FirstChaos.endpoint : ℝ) ≤ complexGrothendieckConstant :=
  firstChaosEndpoint_of_reserve FirstChaosProfile.reserve hcaps hne

end Grothe.Statement
