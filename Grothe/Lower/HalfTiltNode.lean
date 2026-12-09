import Grothe.Lower.Cert.Row03

/-!
# A second scale for the third cubic row

For remote norm `τ ≥ 0.22`, choose a Stein node from the same moment cell
as the normalized residual. The resulting upper bound retains the coupling
`−2στ` between the chosen scale and the actual remote norm.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MeasureTheory

namespace Grothe.Lower

/-- Subtract the cost of completing the square in the three coupling coefficients. -/
def Row.discounted (r : Row) (d : ℚ) : Sym3 :=
  ⟨r.E.m11 - r.b1 ^ 2 / d, r.E.m12 - r.b1 * r.b2 / d, r.E.m13 - r.b1 * r.b3 / d,
   r.E.m22 - r.b2 ^ 2 / d, r.E.m23 - r.b2 * r.b3 / d, r.E.m33 - r.b3 ^ 2 / d⟩

theorem row03_discounted_psd : (row03.discounted (183 / 10000)).psdOK = true := by
  decide +kernel

/-- At the left endpoint of the remote interval each cell already has a
suitable node. Its slope is at most `−0.48` on the rest of the interval. -/
private def covers (c : XCell) : Bool :=
  c.nodes.any fun n => decide (24 / 100 ≤ n.sigma ∧
    nodeW n c.xlo c.xhi + 183 / 10000 * n.sigma ^ 2 - 44 / 100 * (n.sigma - 24 / 100)
      ≤ 1161927 / 1000000)

theorem row03_covers : row03.cellList.all covers = true := by
  native_decide

/-- Integrated potential bound before applying the Gaussian fibre inequality.
The majorant `TB` can be integrated using `TB.integral` once the potential is integrable. -/
theorem row03_node {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {U : Ω → ℝ} {x τ : ℝ} {Ψ : ℝ → ℝ} (hM : Moments μ U x) (hS : SteinCut μ U)
    (hΨ : CapsHold Ψ row03.nodeList row03.smax) (hτ : 0.22 ≤ τ) :
    ∃ σ : ℝ, 0.24 ≤ σ ∧
      TB μ U Ψ σ (1.161927 - 0.48 * τ + 2 * σ * τ - 0.0183 * σ ^ 2) := by
  have h := certRow03
  simp only [checkRow, allPar_eq, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨⟨-, hmesh⟩, hchain⟩, hcells⟩ := h
  obtain ⟨c, hc, hc1, hc2⟩ :=
    chainTo_sound XCell.xlo XCell.xhi row03.cellList 0 xMax hchain x (by simpa using hM.x0) hM.x1
  have hcell := hcells c hc
  simp only [checkCell, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hcell
  obtain ⟨⟨⟨hx0, -⟩, -⟩, hnodes⟩ := hcell
  have hcovers := List.all_eq_true.mp row03_covers c hc
  simp only [covers, List.any_eq_true, decide_eq_true_eq] at hcovers
  obtain ⟨n, hn, hσ, hcost⟩ := hcovers
  obtain ⟨htb, -⟩ := node_tb μ hM hS hΨ row03.vs hmesh c.bank n (hnodes n hn)
    c.xlo c.xhi hx0 hc1 hc2
  have hs := Rat.cast_le (K := ℝ) |>.mpr hσ
  have hprice := Rat.cast_le (K := ℝ) |>.mpr hcost
  push_cast at hs hprice
  refine ⟨n.sigma, by norm_num at hs ⊢; exact hs, htb.mono ?_⟩
  norm_num at hτ ⊢
  linarith only [hprice, mul_nonneg (sub_nonneg.mpr hs) (sub_nonneg.mpr hτ)]

end Grothe.Lower
