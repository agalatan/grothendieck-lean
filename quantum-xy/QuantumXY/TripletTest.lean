import QuantumXY.TiltedPacking
import QuantumXY.ZZCredit
import QuantumXY.Menu

/-! State-independent edge comparison for the triplet projection. -/
noncomputable section
namespace QuantumXY.Refined

def Project (y q x z V : ℝ) : Prop :=
  ∀ κ l : ℝ, 0 ≤ l → l < 1 →
    2*κ*(center y*z-q*x)-κ^2 + l*(q+center y-κ)^2*((1+z-2*x)/4)
      - l/(1-l)*((1-q)^2/2)*((1-z)/2) ≤ V

def pot (t a b q r σ : ℝ) : ℝ :=
  J*(θ*excess signedMoment t + (1-ρ)*tiltRace t a b q r*σ)

/-- The row estimates a,b are the computed primal row means. -/
def Clears (t y v q r : ℝ) : Prop :=
  ∀ a b : ℝ, a ≤ 1 → b ≤ 1 → y-1/100000 ≤ a → v-1/100000 ≤ b →
    q*(3-2*t) ≤ 3-2*a → r*(3-2*t) ≤ 3-2*b →
    ∀ x z V W : ℝ, 0 ≤ z → z ≤ 1 → 2*x ≤ 1+z → Project y q x z V → Project v r x z W →
    (price y q + price v r - 4*(c + zeta y + zeta v))*z ≤
      scale y*V + scale v*W + (zzCredit y q + zzCredit v r)*(1-z) +
      pot t a b q r (score t q r y v) + S (score t q r y v)*singlet x z

end QuantumXY.Refined
