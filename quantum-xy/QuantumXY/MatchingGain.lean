import QuantumXY.Refined
import QuantumXY.Series

/-! Two matching contributions to the normalized lower bound. -/
noncomputable section
namespace QuantumXY.Refined

def S (σ : ℝ) : ℝ := J*ρ*σ

lemma race_bounds {q r : ℝ} (hq : 0 ≤ q) (hr : 0 ≤ r) (hr' : r ≤ 1) :
    0 ≤ race q r ∧ race q r ≤ q := by
  have hd : r ≤ q+r-q*r := by nlinarith
  unfold race
  rcases (hr.trans hd).eq_or_lt with h | h
  · rw [← h, div_zero]
    exact ⟨le_rfl, hq⟩
  exact ⟨by positivity, (div_le_iff₀ h).mpr (mul_le_mul_of_nonneg_left hd hq)⟩

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R] (G : Graph V)

def lower (v : V → R) (m M : ℝ) : ℝ :=
  (1-c)*(α*(1+G.arc (corr v))+θ*G.arc (fun i j => excess signedMoment (corr v i j))+M)
    +c*(1+2*m)

end QuantumXY.Refined
