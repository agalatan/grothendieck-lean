import Grothe.LowerAnalytic.HalfTiltHolomorphicPair

/-!
# Exact scaling of weighted Gaussian chaoses

Repeated integration by parts lowers the weight of the two arguments
by the same amount. Diagonal norms on the ellipse scale by Q^d and
distinct eigenvalues remain orthogonal.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n : ℕ} {w : Fin n → ℕ} {d e : ℕ} {P Q : MvPolynomial (Fin n) ℂ}

def generator (w : Fin n → ℕ) (P : MvPolynomial (Fin n) ℂ) :=
  ∑ i, C (w i : ℂ) * (X i * pderiv i P - pderiv i (pderiv i P))

def Eigen (w : Fin n → ℕ) (d : ℕ) (P : MvPolynomial (Fin n) ℂ) :=
  generator w P = C (d : ℂ) * P

theorem Eigen.lower (h : Eigen w d P) {i : Fin n} (hi : w i ≤ d) :
    Eigen w (d - w i) (pderiv i P) := by
  have he : pderiv i (generator w P) = generator w (pderiv i P) +
      C (w i : ℂ) * pderiv i P := by
    unfold generator
    rw [map_sum]
    have hh : C (w i : ℂ) * pderiv i P =
        ∑ j : Fin n, if j = i then C (w j : ℂ) * pderiv j P else 0 := by simp
    rw [hh]
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [pderiv_mul, pderiv_C, map_sub, pderiv_mul, pderiv_comm i j P,
      pderiv_comm i j (pderiv j P), pderiv_comm i j P]
    by_cases hj : j = i
    · subst j
      simp
      ring
    · simp [hj, pderiv_X_of_ne hj]
  unfold Eigen at h ⊢
  rw [h, pderiv_mul, pderiv_C, zero_mul, zero_add] at he
  rw [Nat.cast_sub hi, map_sub, sub_mul, he]
  ring

theorem Eigen.constant (hw : ∀ i, 0 < w i) (h : Eigen w 0 P) :
    P = C (P.coeff 0) := by
  have hd := wDeg_of_eigen hw h
  ext m
  by_cases hm : m = 0
  · subst m
    simp
  rw [coeff_C_of_ne_zero hm]
  by_contra hn
  have hs := hd m (mem_support_iff.mpr hn)
  apply hm
  ext i
  have he : w i * m i = 0 := Nat.eq_zero_of_le_zero
    ((Finset.single_le_sum (f := fun j ↦ w j * m j) (fun _ _ ↦ Nat.zero_le _)
      (Finset.mem_univ i)).trans hs)
  exact (Nat.mul_eq_zero.mp he).resolve_left (hw i).ne'

namespace Flow

variable (f : Flow n) {q : ℝ}

theorem inner_eigen (hq : 1 ≤ q) (h : Eigen f.w d P) (Q : MvPolynomial (Fin n) ℂ) :
    (d : ℂ) * f.inner q P Q = ∑ i, (f.w i : ℂ) * ((q : ℂ)^f.w i *
      f.inner q (pderiv i P) (pderiv i Q)) := by
  let L (i : Fin n) := C (f.w i : ℂ) * (X i * pderiv i P - pderiv i (pderiv i P))
  have hs (s : Finset (Fin n)) :
      f.inner q (∑ i ∈ s, L i) Q = ∑ i ∈ s, f.inner q (L i) Q := by
    induction s using Finset.induction_on with
    | empty => simp [inner, val]
    | insert i s hi ih => rw [Finset.sum_insert hi, Finset.sum_insert hi, inner_add, ih]
  rw [← f.inner_const, ← (show generator f.w P = _ from h), generator, hs Finset.univ]
  exact Finset.sum_congr rfl fun i _ ↦ by
    unfold L
    rw [inner_const, f.inner_raise q _ _ hq]

theorem inner_orthogonal (hq : 1 ≤ q) (hP : Eigen f.w d P) (hQ : Eigen f.w e Q)
    (hne : d ≠ e) : f.inner q P Q = 0 := by
  have he := congrArg (starRingEnd ℂ) (f.inner_eigen hq hQ P)
  simp only [map_mul, map_sum, map_pow, map_natCast, conj_ofReal, inner_swap] at he
  have h := (f.inner_eigen hq hP Q).trans he.symm
  exact (mul_eq_mul_right_iff.mp h).resolve_left (by exact_mod_cast hne)

theorem inner_scale (hq : 1 ≤ q) (hP : Eigen f.w d P) :
    f.inner q P P = (q : ℂ)^d * f.inner 1 P P := by
  induction d using Nat.strong_induction_on generalizing P with
  | ind d ih =>
    by_cases hd : d = 0
    · subst d
      rw [hP.constant f.hw]
      simp only [inner, val, eval_C, pow_zero, one_mul]
    apply mul_left_cancel₀ (show (d : ℂ) ≠ 0 by exact_mod_cast hd)
    rw [f.inner_eigen hq hP, mul_left_comm (d : ℂ), f.inner_eigen le_rfl hP,
      Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    simp only [ofReal_one, one_pow, one_mul]
    by_cases hi : f.w i ≤ d
    · have hlt : d - f.w i < d := Nat.sub_lt (Nat.pos_of_ne_zero hd) (f.hw i)
      rw [ih _ hlt (hP.lower hi), ← mul_assoc ((q : ℂ)^f.w i), ← pow_add,
        Nat.add_sub_of_le hi]
      ring
    · have hz := (wDeg_of_eigen f.hw hP).pderiv_eq_zero (lt_of_not_ge hi)
      simp [hz, inner, val]

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
