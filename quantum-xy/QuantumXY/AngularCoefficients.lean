import QuantumXY.Radial
import QuantumXY.Series

/-! Evaluation of the angular coefficients. Multiplication by the
normalizing factor 1−t² takes the first difference of each sequence. -/
noncomputable section
namespace QuantumXY.Gaussian
open Real

def raw (n : ℕ) : ℝ := 2^n / n.factorial * (radius n ^2 * circle (n+1))

lemma raw_even (k : ℕ) : raw (2*k) = absCoeff k := by
  induction k with
  | zero => norm_num [raw,radius_even,show radius 0 = 1 by simpa using radius_even 0,
      circle_one,absCoeff]
  | succ k ih =>
    rw [absCoeff,← ih]
    unfold raw
    rw [radius_even,radius_even,Nat.factorial_succ,
      show 2*(k+1) = 2*k+2 by omega, show 2*k+2+1 = 2*k+1+2 by omega, circle_step,
      Nat.factorial_succ,Nat.factorial_succ, pow_add]
    push_cast
    field_simp
    ring

lemma raw_odd (k : ℕ) :
    raw (2*k+1) = π/4 * ((2*(k:ℝ)+1)^2 * coeff k) := by
  induction k with
  | zero =>
    have hg : Real.Gamma (3/2) = √π/2 := by
      rw [show (3:ℝ)/2 = 1/2+1 by norm_num,Real.Gamma_add_one (by norm_num),
        Real.Gamma_one_half_eq]
      ring
    have hc : circle 2 = 1/2 := by simpa [circle_zero] using circle_step 0
    rw [raw,radius_odd]
    norm_num [coeff,hg,hc,div_pow,Real.sq_sqrt Real.pi_pos.le]
    ring
  | succ k ih =>
    rw [show 2*(k+1)+1 = 2*k+1+2 by omega,coeff]
    have hr : radius (2*k+1+2) = ((k:ℝ)+3/2) * radius (2*k+1) := by
      rw [show 2*k+1+2 = 2*(k+1)+1 by omega,radius_odd,radius_odd,Nat.cast_succ,
        show (k:ℝ)+1+3/2 = k+3/2+1 by ring,Real.Gamma_add_one (by positivity)]
    calc
      raw (2*k+1+2) = raw (2*k+1) * ((2*(k:ℝ)+3)^2 / (4*(k+1)*(k+2))) := by
        unfold raw
        rw [hr,show 2*k+1+2+1 = 2*k+1+1+2 by omega,circle_step,Nat.factorial_succ,
          Nat.factorial_succ,pow_add]
        push_cast
        field_simp
        ring
      _ = _ := by rw [ih]; push_cast; ring

end QuantumXY.Gaussian
