import QuantumXY.TiltBound
import QuantumXY.TripletTest
import QuantumXY.ScoreBounds

/-! The symmetric share contributes once at z = 0 and twice at z = 1.
The second copy reduces the coefficient of z in the triplet test. -/
namespace QuantumXY.Refined.Cert

def cutLo (p sc : ℕ) : ℕ := 562976*p*sc/500000

theorem pot_bounds {t q r y v a b z : ℝ} {e p sc : ℕ}
    (he : val e ≤ J*θ*excess signedMoment t) (hp : val p ≤ tiltShare t a b q r)
    (hs : val sc ≤ score t q r y v) (hz : 0 ≤ z) :
    val2 (U*e + cutLo p sc) + val2 (cutLo p sc)*z ≤ pot t a b q r (score t q r y v) z ∧
    val2 (specLo sc) ≤ S (score t q r y v) := by
  have hc := mul_le_mul hp hs (val_nonneg _) ((val_nonneg _).trans hp)
  constructor
  · have hm : ((562976*p*sc/500000 : ℕ) : ℝ) * 500000 ≤ ((562976*p*sc : ℕ) : ℝ) := by
      exact_mod_cast Nat.div_mul_le_self (562976*p*sc) 500000
    have hu : val2 (cutLo p sc) ≤ J*(1-ρ)*tiltShare t a b q r * score t q r y v/2 := by
      simp only [cutLo, val2, val_eq, J, c, ρ] at hc ⊢
      push_cast at hm
      linarith only [hm, hc]
    have h := mul_le_mul_of_nonneg_right hu hz
    unfold pot
    have hadd : val2 (U*e + cutLo p sc) = val e + val2 (cutLo p sc) := by
      simp only [val_eq, val2, U, Nat.cast_add, Nat.cast_mul]
      push_cast
      ring
    rw [hadd]
    linarith only [hu, h, he]
  · refine (spec_bound sc).trans ?_
    unfold S J c c0 ρ
    linarith only [hs]

end QuantumXY.Refined.Cert
