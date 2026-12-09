import Grothe.LowerAnalytic.HalfTiltHolomorphicDilate

/-!
# Canonical lift of a real cubic and a linear insertion

The distinguished coordinate has weight three and enters only through
the term iX₀. Its contribution to the gradient square is −3. The other
coordinates carry the original real cubic and the linear polynomial.

Adapted from `janson-chaos/Chaos/Core/EntropyFresh.lean` by codex-a6e3.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

open MvPolynomial Complex
open scoped ComplexConjugate

noncomputable section

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n d : ℕ} (F : MvPolynomial (Fin n) ℝ)

/-- Embed the old coordinates and extend the coefficients to the complex numbers. -/
def oldVars (n : ℕ) : MvPolynomial (Fin n) ℝ →+* MvPolynomial (Fin (n + 1)) ℂ :=
  (rename Fin.succ).toRingHom.comp (MvPolynomial.map Complex.ofRealHom)

/-- The fresh coordinate has the order of the old chaos as its weight. -/
def freshWeight (n d : ℕ) : Fin (n + 1) → ℕ := Fin.cons d (fun _ ↦ 1)

/-- The complex polynomial used in the real-scale entropy argument. -/
def freshPoly : MvPolynomial (Fin (n + 1)) ℂ := oldVars n F + C I * X 0

theorem freshWeight_pos (n : ℕ) (hd : 0 < d) (i : Fin (n + 1)) :
    0 < freshWeight n d i := by
  cases i using Fin.cases <;> simp [freshWeight, hd]

theorem oldVars_X (i : Fin n) : oldVars n (X i) = X i.succ := by
  simp [oldVars]

theorem pderiv_oldVars_succ (i : Fin n) :
    pderiv i.succ (oldVars n F) = oldVars n (pderiv i F) := by
  change pderiv i.succ (rename Fin.succ (MvPolynomial.map Complex.ofRealHom F)) = _
  rw [pderiv_rename (fun _ _ h ↦ Fin.succ_inj.mp h), pderiv_map]
  rfl

theorem pderiv_oldVars_zero : pderiv 0 (oldVars n F) = 0 := by
  induction F using MvPolynomial.induction_on with
  | C a => simp [oldVars]
  | add p q hp hq => simp [hp, hq]
  | mul_X p i hp => simp [oldVars_X, hp, pderiv_X_of_ne (Fin.succ_ne_zero i)]

theorem pderiv_freshPoly_zero : pderiv 0 (freshPoly F) = C I := by
  simp [freshPoly, pderiv_oldVars_zero]

theorem pderiv_freshPoly_succ (i : Fin n) :
    pderiv i.succ (freshPoly F) = oldVars n (pderiv i F) := by
  simp [freshPoly, pderiv_oldVars_succ, pderiv_X_of_ne (Fin.succ_ne_zero i).symm]

/-- The weighted complex OU equation with the positive eigenvalue convention. -/
theorem freshPoly_eigen (hF : ouL F = -((d : MvPolynomial (Fin n) ℝ) * F)) :
    ∑ i, C (freshWeight n d i : ℂ) *
        (X i * pderiv i (freshPoly F) - pderiv i (pderiv i (freshPoly F))) =
      C (d : ℂ) * freshPoly F := by
  have hold : ∑ i, (X (Fin.succ i) * oldVars n (pderiv i F) -
      oldVars n (pderiv i (pderiv i F))) = (d : MvPolynomial (Fin (n + 1)) ℂ) * oldVars n F := by
    have h := congrArg (oldVars n) (neg_eq_iff_eq_neg.mpr hF)
    simpa only [ouL_apply, ← Finset.sum_neg_distrib, neg_sub, map_sum, map_sub, map_mul,
      oldVars_X, map_natCast] using h
  rw [Fin.sum_univ_succ]
  simp only [freshWeight, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, pderiv_oldVars_succ, pderiv_C, sub_zero, Nat.cast_one, map_one,
    one_mul, hold, map_natCast]
  unfold freshPoly
  ring

/-- The imaginary derivative contributes minus d, without conjugation. -/
theorem freshPoly_square (d : ℕ) :
    ∑ i, C (freshWeight n d i : ℂ) * (pderiv i (freshPoly F)) ^ 2 =
      oldVars n (gam F F) - d := by
  rw [Fin.sum_univ_succ]
  simp only [freshWeight, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, Nat.cast_one, map_one, one_mul, gam, map_sum, map_mul,
    ← map_pow, Complex.I_sq, map_neg, map_natCast]
  simp only [sq, map_mul]
  ring

/-- Evaluation on real old variables is independent of the added complex variable. -/
theorem eval_oldVars (x : Fin n → ℝ) (g : ℂ) :
    eval (Fin.cons g (fun i ↦ (x i : ℂ))) (oldVars n F) = (eval x F : ℂ) := by
  change eval _ (rename Fin.succ (MvPolynomial.map Complex.ofRealHom F)) = Complex.ofRealHom _
  rw [eval_rename, eval_map, eval₂_comp]
  congr 1

theorem eval_freshPoly (x : Fin n → ℝ) (g : ℂ) :
    eval (Fin.cons g (fun i ↦ (x i : ℂ))) (freshPoly F) = (eval x F : ℂ) + I * g := by
  simp [freshPoly, eval_oldVars]

variable (H : MvPolynomial (Fin n) ℝ)

/-- The linear insertion needs no dependence on the fresh coordinate. -/
theorem linear_degree (hH : ouL H = -H) : WDeg (freshWeight n 3) 1 (oldVars n H) := by
  refine wDeg_of_eigen (freshWeight_pos n (by decide)) ?_
  have hold : ∑ i, (X (Fin.succ i) * oldVars n (pderiv i H) -
      oldVars n (pderiv i (pderiv i H))) = oldVars n H := by
    have h := congrArg (oldVars n) (neg_eq_iff_eq_neg.mpr hH)
    simpa only [ouL_apply, ← Finset.sum_neg_distrib, neg_sub, map_sum, map_sub, map_mul,
      oldVars_X] using h
  rw [Fin.sum_univ_succ]
  simp only [freshWeight, Fin.cons_zero, Fin.cons_succ, pderiv_oldVars_zero,
    pderiv_oldVars_succ, map_zero, mul_zero, sub_zero, zero_add, Nat.cast_one, map_one,
    one_mul, hold]

def cubicFlow (hF : ouL F = -(3 * F)) (t : Test) : Flow (n+1) where
  w := freshWeight n 3
  hw := freshWeight_pos n (by decide)
  P := freshPoly F
  H := oldVars n H
  eigen := by simpa using freshPoly_eigen F (d := 3) (by simpa using hF)
  test := t

theorem cubicSection (hF : ouL F = -(3 * F)) (t : Test) :
    (cubicFlow F H hF t).RealSection (fun x ↦ eval x F) (fun x ↦ eval x H) 0 := by
  have he (z : ℝ) (x : Fin n → ℝ) :
      (fun i ↦ ((@Fin.insertNth n (fun _ ↦ ℝ) 0 z x i : ℝ) : ℂ)) =
        Fin.cons (z : ℂ) (fun i ↦ (x i : ℂ)) := by
    funext i
    cases i using Fin.cases <;> simp [Fin.insertNth_zero']
  constructor
  · intro z x
    rw [he]
    exact eval_freshPoly F x z
  · intro z x
    rw [he]
    exact eval_oldVars H x z

open ProbabilityTheory MeasureTheory

/-- The physical identity (4) for a genuine real cubic and any real
first-chaos insertion. No flow identities are assumptions. -/
theorem inserted_cubic (hF : ouL F = -(3 * F)) (hH : ouL H = -H) (p : Profile) (c : ℝ) :
    let f := cubicFlow F H hF (p.dilate c).test
    (∫ x, eval x H * eval x F * (-2 * (c * p.h (c^2 * eval x F ^ 2))) ∂stdGaussian n) =
      ((c : ℂ)^3 * ∫ r in (0 : ℝ)..1, (r : ℂ) * ∫ x,
        f.liftedH r x * conj (f.liftedA r x) * f.liftedP r x *
          ((∫ z, p.physical (c^2 * (‖f.liftedP r x‖^2 + z^2)) (2*c^2)
            ∂gaussianReal 0 1 : ℝ) : ℂ) ∂law (n+1)).re :=
  p.inserted _ c _ _ (cubicSection F H hF (p.dilate c).test) rfl (linear_degree H hH)

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
