import Grothe.Lower.Cert.Row03
import Grothe.Lower.Cert.Row04

/-!
# Stein prices at three remote thresholds

For remote norm `τ` above the specified threshold, choose a Stein node from the same moment cell
as the normalized residual. The resulting upper bound retains the coupling
`−2στ` between the chosen scale and the actual remote norm.

Agent-ID: codex-4db8, #1245. Generalized by codex-c71e, #1296.
-/

set_option warningAsError true

open MeasureTheory

namespace Grothe.Lower

/-- Subtract the cost of completing the square in the three coupling coefficients. -/
def Row.discounted (r : Row) (d : ℚ) : Sym3 :=
  ⟨r.E.m11 - r.b1 ^ 2 / d, r.E.m12 - r.b1 * r.b2 / d, r.E.m13 - r.b1 * r.b3 / d,
   r.E.m22 - r.b2 ^ 2 / d, r.E.m23 - r.b2 * r.b3 / d, r.E.m33 - r.b3 ^ 2 / d⟩

inductive TiltPrice where
  | third
  | low
  | high

namespace TiltPrice

def row : TiltPrice → Row
  | .third => row03
  | .low | .high => row04

def discount : TiltPrice → ℚ
  | .third => 183 / 10000
  | .low | .high => 1268 / 10000

/-- Left endpoint of the ray on which the price holds. -/
def cut : TiltPrice → ℚ
  | .third => 22 / 100
  | .low => 15 / 100
  | .high => 364 / 1000

def radius : TiltPrice → ℚ
  | .third => 24 / 100
  | .low => 18 / 100
  | .high => 28 / 100

def intercept : TiltPrice → ℚ
  | .third => 1161927 / 1000000
  | .low => 1265170 / 1000000
  | .high => 1326134 / 1000000

theorem discounted_psd (a : TiltPrice) : (a.row.discounted a.discount).psdOK = true := by
  cases a <;> decide +kernel

/-- The selected node costs at most the proposed price at the threshold.
Its slope is at most that of the proposed line on the rest of the ray. -/
def covers (a : TiltPrice) (c : XCell) : Bool :=
  c.nodes.any fun n ↦ decide (a.radius ≤ n.sigma ∧
    nodeW n c.xlo c.xhi + a.discount * n.sigma ^ 2 -
      2 * a.cut * (n.sigma - a.radius) ≤ a.intercept)

theorem nodes_checked :
    row03.cellList.all third.covers = true ∧
    row04.cellList.all low.covers = true ∧
    row04.cellList.all high.covers = true := by
  native_decide

private theorem cells (a : TiltPrice) : a.row.cellList.all a.covers = true := by
  obtain ⟨h₁, h₂, h₃⟩ := nodes_checked
  cases a
  · exact h₁
  · exact h₂
  · exact h₃

/-- Integrated potential bound before applying the Gaussian fibre inequality.
The majorant `TB` can be integrated using `TB.integral` once the potential is integrable. -/
theorem node (a : TiltPrice) {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω) [IsProbabilityMeasure μ]
    {U : Ω → ℝ} {x τ : ℝ} {Ψ : ℝ → ℝ} (hM : Moments μ U x) (hS : SteinCut μ U)
    (hΨ : CapsHold Ψ a.row.nodeList a.row.smax) (hτ : (a.cut : ℝ) ≤ τ) :
    ∃ σ : ℝ, 0 ≤ σ ∧
      TB μ U Ψ σ ((a.intercept : ℝ) - 2 * a.radius * τ + 2 * σ * τ - a.discount * σ ^ 2) := by
  have h : checkRow a.row = true := by
    cases a
    · exact certRow03
    · exact certRow04
    · exact certRow04
  simp only [checkRow, allPar_eq, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨⟨⟨-, hmesh⟩, hchain⟩, hcells⟩ := h
  obtain ⟨c, hc, hc1, hc2⟩ :=
    chainTo_sound XCell.xlo XCell.xhi a.row.cellList 0 xMax hchain x (by simpa using hM.x0) hM.x1
  have hcell := hcells c hc
  simp only [checkCell, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hcell
  obtain ⟨⟨⟨hx0, -⟩, -⟩, hnodes⟩ := hcell
  have hcovers := List.all_eq_true.mp a.cells c hc
  simp only [covers, List.any_eq_true, decide_eq_true_eq] at hcovers
  obtain ⟨n, hn, hσ, hcost⟩ := hcovers
  obtain ⟨htb, -⟩ := node_tb μ hM hS hΨ a.row.vs hmesh c.bank n (hnodes n hn)
    c.xlo c.xhi hx0 hc1 hc2
  have hs := Rat.cast_le (K := ℝ) |>.mpr hσ
  have hprice := Rat.cast_le (K := ℝ) |>.mpr hcost
  push_cast at hprice
  have hr : 0 ≤ a.radius := by cases a <;> decide +kernel
  refine ⟨n.sigma, Rat.cast_nonneg.mpr (hr.trans hσ), htb.mono ?_⟩
  linarith only [hprice, mul_nonneg (sub_nonneg.mpr hs) (sub_nonneg.mpr hτ)]

end TiltPrice

end Grothe.Lower
