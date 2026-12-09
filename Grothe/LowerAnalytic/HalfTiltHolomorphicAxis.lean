import Grothe.LowerAnalytic.HalfTiltHolomorphicSpectral

/-!
# Wick pairing with a linear direction

For a unit real axis carried by coordinates of weight one, multiplication
by its linear form is adjoint to Q times the directional derivative,
up to the contraction in its own argument. Applying this identity twice
leaves the two derivative pairings with coefficients 1 and Q².

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n : ℕ} {w : Fin n → ℕ} {d : ℕ} {P Q : MvPolynomial (Fin n) ℂ}

structure Axis (w : Fin n → ℕ) where
  a : Fin n → ℝ
  unit : ∑ i, a i ^ 2 = 1
  support : ∀ i, a i ≠ 0 → w i = 1

namespace Axis

variable (v : Axis w)

def L := ∑ i, C (v.a i : ℂ) * X i
def D (P : MvPolynomial (Fin n) ℂ) := ∑ i, C (v.a i : ℂ) * pderiv i P

theorem D_mul (P Q : MvPolynomial (Fin n) ℂ) :
    v.D (P*Q) = v.D P * Q + P * v.D Q := by
  simp only [D, pderiv_mul, Finset.sum_mul, Finset.mul_sum, ← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun _ _ ↦ by ring

theorem partial_L (i : Fin n) : pderiv i v.L = C (v.a i : ℂ) := by
  unfold L
  rw [map_sum, Finset.sum_eq_single i]
  · simp
  · intro j _ hj
    simp [pderiv_X_of_ne hj]
  · simp

theorem D_L : v.D v.L = 1 := by
  simp only [D, partial_L, ← sq, ← map_pow, ← map_sum, ← ofReal_pow, ← ofReal_sum,
    v.unit, ofReal_one, map_one]

theorem D_eigen (h : Eigen w (d + 1) P) : Eigen w d (v.D P) := by
  have he (i : Fin n) : Eigen w d (C (v.a i : ℂ) * pderiv i P) := by
    by_cases hz : v.a i = 0
    · simp [Eigen, generator, hz]
    have hi := v.support i hz
    have hu : Eigen w d (pderiv i P) := by
      simpa only [hi, Nat.add_sub_cancel] using h.lower (i := i) (by omega)
    have hmul : generator w (C (v.a i : ℂ) * pderiv i P) =
        C (v.a i : ℂ) * generator w (pderiv i P) := by
      simp only [generator, pderiv_mul, pderiv_C, zero_mul, zero_add, Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ ↦ by ring
    unfold Eigen at hu ⊢
    rw [hmul, hu]
    ring
  unfold D
  generalize (Finset.univ : Finset (Fin n)) = s
  induction s using Finset.induction_on with
  | empty => simp [Eigen, generator]
  | insert i s hi ih =>
    rw [Finset.sum_insert hi]
    have ha (R S : MvPolynomial (Fin n) ℂ) :
        generator w (R + S) = generator w R + generator w S := by
      simp only [generator, map_add, ← Finset.sum_add_distrib]
      exact Finset.sum_congr rfl fun _ _ ↦ by ring
    have hj := he i
    unfold Eigen at hj ih ⊢
    rw [ha, hj, ih, mul_add]

end Axis

namespace Flow

variable (f : Flow n) {q : ℝ} (v : Axis f.w)

theorem inner_sum {ι : Type*} (s : Finset ι) (G : ι → MvPolynomial (Fin n) ℂ)
    (Q : MvPolynomial (Fin n) ℂ) :
    f.inner q (∑ i ∈ s, G i) Q = ∑ i ∈ s, f.inner q (G i) Q := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [inner, val]
  | insert i s hi ih => rw [Finset.sum_insert hi, Finset.sum_insert hi, inner_add, ih]

theorem inner_axis (hq : 1 ≤ q) (P Q : MvPolynomial (Fin n) ℂ) :
    f.inner q (v.L * P) Q = f.inner q (v.D P) Q + (q : ℂ) * f.inner q P (v.D Q) := by
  rw [← f.inner_swap q (v.D Q), Axis.L, Axis.D, Axis.D, Finset.sum_mul,
    inner_sum, inner_sum, inner_sum, map_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [mul_assoc, inner_const, inner_const, inner_const, map_mul, conj_ofReal, inner_swap]
  by_cases ha : v.a i = 0
  · simp [ha]
  have h := f.inner_raise q P Q hq i
  rw [inner_sub, v.support i ha, pow_one] at h
  linear_combination (v.a i : ℂ) * h

theorem axis_square (hq : 1 ≤ q) (hP : Eigen f.w 3 P) :
    f.inner q (v.L * P) (v.L * P) =
      (q : ℂ) * f.inner q P P + (1 + (q : ℂ)^2) * f.inner q (v.D P) (v.D P) := by
  have hd : Eigen f.w 2 (v.D P) := v.D_eigen hP
  have he : Eigen f.w 1 (v.D (v.D P)) := v.D_eigen hd
  have hz : f.inner q P (v.D (v.D P)) = 0 := f.inner_orthogonal hq hP he (by decide)
  have he₁ : f.inner q (v.D P) (v.L * P) = f.inner q (v.D P) (v.D P) := by
    rw [← inner_swap, inner_axis _ _ hq, hz, mul_zero, add_zero, inner_swap]
  have he₂ : f.inner q P (v.L * v.D P) = (q : ℂ) * f.inner q (v.D P) (v.D P) := by
    rw [← inner_swap, inner_axis _ _ hq, map_add, map_mul, conj_ofReal, inner_swap,
      inner_swap, hz, zero_add]
  have hadd (R S : MvPolynomial (Fin n) ℂ) :
      f.inner q P (R + S) = f.inner q P R + f.inner q P S := by
    rw [← inner_swap, inner_add, map_add, inner_swap, inner_swap]
  rw [inner_axis _ _ hq, he₁, v.D_mul, v.D_L, one_mul, hadd, he₂]
  ring

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
