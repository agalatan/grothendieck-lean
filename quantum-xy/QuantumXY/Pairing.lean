import QuantumXY.Budgets

/-! The coefficients and the series identity of the absolute angular moment. -/
noncomputable section
namespace QuantumXY

/-- Mean absolute cosine under the density proportional to cos^(2k). -/
def absCoeff : ℕ → ℝ
  | 0 => 2/Real.pi
  | k+1 => absCoeff k * (1 + 1/((2*(k : ℝ)+1)*(2*(k : ℝ)+3)))

/-- Absolute phase identity from the polar integral in the paper. -/
def AbsPhase (H : ℝ → ℝ) : Prop :=
  ∀ t : ℝ, -1 ≤ t → t ≤ 1 →
    HasSum (fun k : ℕ => (absCoeff (k+1)-absCoeff k) * t^(2*(k+1))) (H t - 2/Real.pi)

end QuantumXY
