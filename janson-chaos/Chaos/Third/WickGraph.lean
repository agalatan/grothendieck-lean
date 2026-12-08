import Chaos.Third.GaussianCore
import Chaos.Core.WickGraph

/-!
# Wick graphs: Gaussian moments of products of a cubic chaos as multigraph sums

For a polynomial `F` in the third chaos and a Gaussian expectation `E`, the moment
`E[∏_{v < N} F]` is computed by integration by parts one edge at a time.  A *partial graph* on
the vertices `Fin N` is a list of edges `es : List (Fin N × Fin N)`; each edge carries a summed
index `j : ι`, and every vertex `v` carries the word of the indices of its edges.  The value of
the partial graph is the nested sum (`gsum`)

  `Σ_{j₁} … Σ_{jₘ} E[∏_v ∂_{w_v} F]`,      `∂_{[i₁, …, iᵣ]} F = ∂_{i₁} ⋯ ∂_{iᵣ} F` (`dw`).

* `gsum_step` (**the edge step**): for a vertex `v₀` of degree `d`, with `k = 3 − d`,
  `k · val es = Σ_{t ≠ v₀} val (es ++ [(v₀, t)])`.  The polynomial `∂_{w_{v₀}} F` is an
  eigenfunction of the Ornstein–Uhlenbeck generator with eigenvalue `−k` (`ouL_dw`), so
  `k E[P X] = E Γ(X, P) = Σⱼ E[∂ⱼX ∂ⱼP]`, and `∂ⱼX` is expanded by the Leibniz rule.
* `gsum_eq_zero_of_deg`: a vertex of degree `≥ 4` makes the value vanish.
* `gval_full`: when every vertex has degree three the value is the multigraph sum of the
  constants `∂_{w_v} F` (the kernel `kern F`).
* The value only depends on the isomorphism class of the multigraph: it is invariant under
  permutations of the edge list (`gsum_perm`), under flipping edges (`gsum_map_normP`) and
  under relabelling the vertices (`gsum_relabel`).  `gsum_iso` packages these with a decidable
  certificate (`isoOK`: a relabelling after which the normalised sorted edge lists agree), and
  `gval_step_cert` packages the edge step with such certificates for every successor
  (`stepOK`), so that a moment computation is a finite list of `decide`-checked steps.
-/

open MvPolynomial

namespace Chaos.Third

export Chaos.Core.WickGraph (
  dw dw_nil dw_cons dw_perm cw cw_perm addE addE_apply gsum gsum_nil gsum_cons
  degE degE_nil degE_cons length_addE gsum_congr PermInv addE_perm gsum_congr_perm
  addE_comm gsum_perm normP addE_normP gsum_map_normP addE_relabel gsum_relabel
  edgeLE relabelSort isoOK gsum_iso phiE phiE_permInv phiE_relabel gval gval_empty
  phiC phiC_permInv phiC_relabel pderiv_prod degE_append_single
)

noncomputable section

variable {ι : Type*}

/-! ### Iterated derivatives -/

/-- The constant term of an iterated derivative as a function of the multiset of directions. -/
def cwm (F : MvPolynomial ι ℝ) : Multiset ι → ℝ := Quot.lift (cw F) (fun _ _ h => cw_perm F h)

lemma cw3_eq (F : MvPolynomial ι ℝ) (a b c : ι) :
    cw F [a, b, c] = cwm F (a ::ₘ b ::ₘ c ::ₘ 0) := rfl

lemma cubicKernel_eq_cwm (F : MvPolynomial ι ℝ) (a b c : ι) :
    cubicKernel F a b c = cwm F (a ::ₘ b ::ₘ c ::ₘ 0) / 6 := rfl

variable [Fintype ι]

section chaos

variable [DecidableEq ι] {F : MvPolynomial ι ℝ}

omit [DecidableEq ι] in
lemma Chaos3.dw_three (hF : Chaos3 F) {w : List ι} (hw : w.length = 3) :
    dw F w = C (cw F w) :=
  Core.WickGraph.dw_eq_C hF.toWienerChaos hw

omit [DecidableEq ι] in
lemma Chaos3.dw_eq_zero (hF : Chaos3 F) {w : List ι} (hw : 4 ≤ w.length) : dw F w = 0 :=
  Core.WickGraph.dw_eq_zero hF.toWienerChaos hw

/-- `∂_w F` lies in the chaos of order `3 − |w|`. -/
lemma Chaos3.ouL_dw (hF : Chaos3 F) (w : List ι) :
    ouL (dw F w) = -(C (3 - (w.length : ℝ)) * dw F w) := by
  simpa using Core.WickGraph.ouL_dw hF.toWienerChaos w

end chaos

/-! ### Partial graphs and their nested sums -/

variable {N : ℕ}

section step

variable [DecidableEq ι]

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) {F : MvPolynomial ι ℝ}
  (hF : Chaos3 F)
include hE hF

/-- The base case of the edge step. -/
lemma phiE_step (w : Fin N → List ι) (v₀ : Fin N) :
    (3 - ((w v₀).length : ℝ)) * phiE E F w
      = ∑ t ∈ Finset.univ.erase v₀, ∑ j, phiE E F (addE v₀ t j w) := by
  simpa using Core.WickGraph.phiE_step_gen hE 3 (Core.WickGraph.ouL_dw hF.toWienerChaos) w v₀

/-- **The edge step**: `(3 − deg v₀) · val es = Σ_{t ≠ v₀} val (es ++ [(v₀, t)])`. -/
theorem gsum_step (es : List (Fin N × Fin N)) (w : Fin N → List ι) (v₀ : Fin N) :
    (3 - (((w v₀).length + degE es v₀ : ℕ) : ℝ)) * gsum (phiE E F) es w
      = ∑ t ∈ Finset.univ.erase v₀, gsum (phiE E F) (es ++ [(v₀, t)]) w := by
  simpa using Core.WickGraph.gsum_step_gen hE 3 (Core.WickGraph.ouL_dw hF.toWienerChaos) es w v₀

omit hE [DecidableEq ι] in
/-- A vertex of degree at least four kills the value. -/
theorem gsum_eq_zero_of_deg (es : List (Fin N × Fin N)) (w : Fin N → List ι) (v : Fin N)
    (hv : 4 ≤ (w v).length + degE es v) : gsum (phiE E F) es w = 0 :=
  Core.WickGraph.gsum_eq_zero_of_deg_gen 3 (fun _ hw ↦ hF.dw_eq_zero hw) es w v hv

omit [DecidableEq ι] in
/-- **Closed graphs**: if every vertex has degree three, the value is the multigraph sum. -/
theorem gval_full (es : List (Fin N × Fin N)) (h : ∀ v, degE es v = 3) :
    gval E F es = gsum (phiC F) es (fun _ => []) :=
  Core.WickGraph.gval_full hE hF.toWienerChaos es h

end step

/-! ### Certified steps -/

/-- Number of a vertex's free slots. -/
def slack (es : List (Fin N × Fin N)) (v : Fin N) : ℕ := 3 - degE es v

/-- The certificate of one edge step at `v₀`: the listed successors `(t, π, es')` are exactly the
vertices `t ≠ v₀` of degree `< 3`, without repetition, and `es ++ [(v₀, t)]` is isomorphic to
`es'` through `π`. -/
def stepOK (es : List (Fin N × Fin N)) (v₀ : Fin N) (k : ℕ)
    (succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))) : Prop :=
  Core.WickGraph.stepOKGen 3 es v₀ k succ

instance (es : List (Fin N × Fin N)) (v₀ : Fin N) (k : ℕ)
    (succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))) :
    Decidable (stepOK es v₀ k succ) := by
  unfold stepOK; infer_instance

section cert

variable [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
  {F : MvPolynomial ι ℝ} (hF : Chaos3 F)
include hE hF

/-- **A certified edge step**: `k · val es = Σ val es'` over the certified successors. -/
theorem gval_step_cert {es : List (Fin N × Fin N)} {v₀ : Fin N} {k : ℕ}
    {succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))} (h : stepOK es v₀ k succ) :
    (k : ℝ) * gval E F es = (succ.map fun x => gval E F x.2.2).sum :=
  Core.WickGraph.gval_step_cert hE hF.toWienerChaos h

end cert

end

end Chaos.Third
