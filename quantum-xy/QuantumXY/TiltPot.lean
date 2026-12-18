import QuantumXY.TiltRaceBound
import QuantumXY.TripletTest
import QuantumXY.ScoreBounds

/-! Integer lower estimates for the phase surplus and the two matching contributions. -/
namespace QuantumXY.Refined.Cert

/-- Here p is the tilted clock probability, already rounded down in millionths. -/
def potLo (e p sc : ℕ) : ℕ := U*e + 1853*p*sc/1250

theorem pot_bounds {t q r y v a b : ℝ} {e p sc : ℕ}
    (he : val e ≤ J*θ*excess signedMoment t) (hp : val p ≤ tiltRace t a b q r)
    (hs : val sc ≤ score t q r y v) :
    val2 (potLo e p sc) ≤ pot t a b q r (score t q r y v) ∧
    val2 (specLo sc) ≤ S (score t q r y v) := by
  have hc := mul_le_mul hp hs (val_nonneg _) ((val_nonneg _).trans hp)
  constructor
  · have hm : ((1853*p*sc/1250 : ℕ) : ℝ) * 1250 ≤ ((1853*p*sc : ℕ) : ℝ) := by
      exact_mod_cast Nat.div_mul_le_self (1853*p*sc) 1250
    simp only [potLo, val2, val_eq, U, pot, J, c, ρ] at he hc ⊢
    push_cast at hm ⊢
    linarith only [hm, he, hc]
  · refine (spec_bound sc).trans ?_
    unfold S J c ρ
    linarith only [hs]

end QuantumXY.Refined.Cert
