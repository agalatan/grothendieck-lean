import QuantumXY.Refined
import QuantumXY.Series

/-! Two matching contributions to the normalized lower bound. -/
noncomputable section
namespace QuantumXY.Refined

def S (σ : ℝ) : ℝ := J*ρ*σ + 8*(c-c0)

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R] (G : Graph V)

def lower (v : V → R) (m M : ℝ) : ℝ :=
  (1-c)*(α*(1+G.arc (corr v))+θ*G.arc (fun i j => excess signedMoment (corr v i j))+M)
    +c*(1+2*m)

end QuantumXY.Refined
