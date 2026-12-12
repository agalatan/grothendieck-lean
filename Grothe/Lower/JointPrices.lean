-- Grothe/Lower/JointPrices.lean
import Grothe.Lower.ClippedLaw
import Grothe.Lower.JointData
import Grothe.Lower.RowData

/-!
# Undiscounted trials for the joint Schur complement

The scale can vary independently on each of the two rows. Prices refer
to the row potential minus capPad. No coupling term has been traded away.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory
namespace Grothe.Lower.Joint

def Trial.row (a : Trial) : Row := rowData.getD a.idx row01

def Trial.valid (a : Trial) : Bool :=
  decide (a.idx < rowData.length ∧ 0 ≤ a.sigma) &&
    if a.sigma = 0 then decide ((0, a.price) ∈ a.row.nodeList)
    else SteinProfile.valid a.row.nodeList a.row.smax Clipped.meanCap a.sigma a.price a.records

def trials : List Trial := trials1 ++ trials2 ++ trials3

/-- 38 complete nonzero-scale sweeps and the three zero-scale row nodes. -/
theorem checked : trials.all Trial.valid = true := by native_decide

theorem trial_price {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ]
    {U : Ω → ℝ} {y : ℝ} (hM : Moments μ U y) (hS : SteinCut μ U)
    (hm : ∫ ω, √(U ω) ∂μ ≤ Clipped.meanCap)
    {a : Trial} (ha : a ∈ trials) {Ψ : ℝ → ℝ}
    (hc : a.idx < rowData.length → CapsHold Ψ a.row.nodeList a.row.smax) :
    TB μ U Ψ a.sigma a.price := by
  have h := List.all_eq_true.mp checked a ha
  simp only [Trial.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  have caps := hc h.1.1
  by_cases h0 : a.sigma = 0
  · have hh : (0, a.price) ∈ a.row.nodeList := by simpa [h0] using h.2
    rw [h0, Rat.cast_zero]
    apply TB.zero
    simpa using caps.caps _ hh
  · exact SteinProfile.sound hM hS hm caps (by simpa [h0] using h.2)

end Grothe.Lower.Joint
