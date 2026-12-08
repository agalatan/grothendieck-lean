import Chaos.Fourth.GaussianCore
import Chaos.Core.WickGraph

/-!
# Wick multigraph engine for quadratic (`Chaos2`) and quartic (`Chaos4`) chaoses

This standalone module proves the certified edge-step contractions (`gval_step_cert2`,
`gval_step_cert4`) and closed-multigraph evaluations (`gval_full2`, `gval_full4`) consumed by
`Chaos/Fourth/WickGraphData.lean`.
-/

open MvPolynomial

namespace Chaos.Fourth

export Chaos.Core.WickGraph (
  dw dw_nil dw_cons dw_perm cw cw_perm addE gsum gsum_nil gsum_cons
  degE degE_nil degE_cons length_addE gsum_congr PermInv addE_perm gsum_congr_perm
  addE_comm gsum_perm normP addE_normP gsum_map_normP addE_relabel gsum_relabel
  edgeLE relabelSort isoOK gsum_iso phiE phiE_permInv phiE_relabel gval gval_empty
  phiC pderiv_prod degE_append_single
  stepOKGen phiE_step_gen gsum_step_gen gsum_eq_zero_of_deg_gen gval_step_cert_gen
)

noncomputable section

variable {ι : Type*} [Fintype ι]

section chaos_dw

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

omit [DecidableEq ι] in
lemma Chaos2.dw_two (hF : Chaos2 F) {w : List ι} (hw : w.length = 2) :
    dw F w = C (cw F w) :=
  Core.WickGraph.dw_eq_C hF.toWienerChaos hw

omit [DecidableEq ι] in
lemma Chaos2.dw_eq_zero (hF : Chaos2 F) {w : List ι} (hw : 3 ≤ w.length) : dw F w = 0 :=
  Core.WickGraph.dw_eq_zero hF.toWienerChaos hw

lemma Chaos2.ouL_dw (hF : Chaos2 F) (w : List ι) :
    ouL (dw F w) = -(C (2 - (w.length : ℝ)) * dw F w) := by
  simpa using Core.WickGraph.ouL_dw hF.toWienerChaos w

omit [DecidableEq ι] in
lemma Chaos4.dw_four (hF : Chaos4 F) {w : List ι} (hw : w.length = 4) :
    dw F w = C (cw F w) :=
  Core.WickGraph.dw_eq_C hF.toWienerChaos hw

omit [DecidableEq ι] in
lemma Chaos4.dw_eq_zero (hF : Chaos4 F) {w : List ι} (hw : 5 ≤ w.length) : dw F w = 0 :=
  Core.WickGraph.dw_eq_zero hF.toWienerChaos hw

lemma Chaos4.ouL_dw (hF : Chaos4 F) (w : List ι) :
    ouL (dw F w) = -(C (4 - (w.length : ℝ)) * dw F w) := by
  simpa using Core.WickGraph.ouL_dw hF.toWienerChaos w

end chaos_dw

variable {N : ℕ}

section gen_step

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
  {F : MvPolynomial ι ℝ}
include hE

/-- Certified edge step for `Chaos2`. -/
theorem gval_step_cert2 [DecidableEq ι] (hF : Chaos2 F) {es : List (Fin N × Fin N)} {v₀ : Fin N}
    {k : ℕ} {succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))}
    (h : stepOKGen 2 es v₀ k succ) :
    (k : ℝ) * gval E F es = (succ.map fun x ↦ gval E F x.2.2).sum :=
  Core.WickGraph.gval_step_cert hE hF.toWienerChaos h

/-- Certified edge step for `Chaos4`. -/
theorem gval_step_cert4 [DecidableEq ι] (hF : Chaos4 F) {es : List (Fin N × Fin N)} {v₀ : Fin N}
    {k : ℕ} {succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))}
    (h : stepOKGen 4 es v₀ k succ) :
    (k : ℝ) * gval E F es = (succ.map fun x ↦ gval E F x.2.2).sum :=
  Core.WickGraph.gval_step_cert hE hF.toWienerChaos h

theorem gval_full2 (hF : Chaos2 F) (es : List (Fin N × Fin N)) (h : ∀ v, degE es v = 2) :
    gval E F es = gsum (phiC F) es (fun _ ↦ []) :=
  Core.WickGraph.gval_full hE hF.toWienerChaos es h

theorem gval_full4 (hF : Chaos4 F) (es : List (Fin N × Fin N)) (h : ∀ v, degE es v = 4) :
    gval E F es = gsum (phiC F) es (fun _ ↦ []) :=
  Core.WickGraph.gval_full hE hF.toWienerChaos es h

end gen_step

end

end Chaos.Fourth
