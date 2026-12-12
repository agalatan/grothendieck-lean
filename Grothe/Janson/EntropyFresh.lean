-- janson-chaos/Chaos/Core/EntropyFresh.lean and Grothe/Janson/EntropyFresh.lean
import Grothe.Janson.Weighted

/-!
# Adding an independent imaginary coordinate to a real chaos

Copied from `janson-chaos/Chaos/Core/EntropyFresh.lean` (namespace `Chaos.Core` renamed
`Grothe.Janson`) so that the main proof uses no separate package; the package `janson-chaos/`
stays the reference for the article.

The variable at zero has weight `d`, and the old variables move to successors with their original weights.
The weighted sum of complex derivative squares is independent of the new coordinate. Its minus
sign is essential in the phase boundary formula.

Agent-ID: codex-a6e3 · #1207
-/

open MvPolynomial Complex

noncomputable section

namespace Grothe.Janson.Entropy

variable {n d : ℕ} {w : Fin n → ℕ} (F : MvPolynomial (Fin n) ℝ)

/-- Embed the old coordinates and extend the coefficients to the complex numbers. -/
def oldVars (n : ℕ) : MvPolynomial (Fin n) ℝ →+* MvPolynomial (Fin (n + 1)) ℂ :=
  (rename Fin.succ).toRingHom.comp (MvPolynomial.map Complex.ofRealHom)

/-- The fresh coordinate has the order of the old chaos as its weight. -/
def weightedFreshWeight (w : Fin n → ℕ) (d : ℕ) : Fin (n + 1) → ℕ := Fin.cons d w

/-- The complex polynomial used in the real-scale entropy argument. -/
def freshPoly : MvPolynomial (Fin (n + 1)) ℂ := oldVars n F + C I * X 0

theorem weightedFreshWeight_pos (hw : ∀ i, 0 < w i) (hd : 0 < d) (i : Fin (n + 1)) :
    0 < weightedFreshWeight w d i := by
  cases i using Fin.cases <;> simp [weightedFreshWeight, hd, hw]

def freshWeight (n d : ℕ) : Fin (n + 1) → ℕ := Fin.cons d (fun _ ↦ 1)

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
theorem freshPoly_eigen (hF : WeightedChaos w d F) :
    ∑ i, C (weightedFreshWeight w d i : ℂ) *
        (X i * pderiv i (freshPoly F) - pderiv i (pderiv i (freshPoly F))) =
      C (d : ℂ) * freshPoly F := by
  have hold : ∑ i, (w i : MvPolynomial (Fin (n + 1)) ℂ) * (X (Fin.succ i) * oldVars n (pderiv i F) -
      oldVars n (pderiv i (pderiv i F))) = (d : MvPolynomial (Fin (n + 1)) ℂ) * oldVars n F := by
    have h := congrArg (oldVars n) hF.eig
    simpa only [weightedNumber, map_sum, map_sub, map_mul,
      oldVars_X, map_natCast] using h
  rw [Fin.sum_univ_succ]
  simp only [weightedFreshWeight, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, pderiv_oldVars_succ, pderiv_C, sub_zero, map_natCast, hold]
  unfold freshPoly
  ring

/-- The imaginary derivative contributes minus d, without conjugation. -/
theorem freshPoly_square (w : Fin n → ℕ) (d : ℕ) :
    ∑ i, C (weightedFreshWeight w d i : ℂ) * (pderiv i (freshPoly F)) ^ 2 =
      oldVars n (weightedEnergy w F) - d := by
  rw [Fin.sum_univ_succ]
  simp only [weightedFreshWeight, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, weightedEnergy, map_sum, map_mul,
    ← map_pow, Complex.I_sq, map_neg, map_one, map_natCast]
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

theorem eval_freshPoly_square (w : Fin n → ℕ) (d : ℕ) (x : Fin n → ℝ) (g : ℂ) :
    ∑ i, (weightedFreshWeight w d i : ℂ) *
      eval (Fin.cons g (fun j ↦ (x j : ℂ))) (pderiv i (freshPoly F)) ^ 2 =
        ((eval x (weightedEnergy w F) - d : ℝ) : ℂ) := by
  have h := congrArg (eval (Fin.cons g (fun j ↦ (x j : ℂ)))) (freshPoly_square F w d)
  simpa only [map_sum, map_mul, eval_C, map_pow, map_sub, eval_oldVars, map_natCast,
    Complex.ofReal_sub, Complex.ofReal_natCast] using h

open MeasureTheory ProbabilityTheory

/-- Split the standard Gaussian law with the fresh variable at zero. -/
theorem integral_fresh (G : (Fin (n + 1) → ℝ) → ℝ) :
    (∫ z, G z ∂stdGaussian (n + 1)) =
      ∫ p : (Fin n → ℝ) × ℝ, G (Fin.cons p.2 p.1)
        ∂(stdGaussian n).prod (gaussianReal 0 1) := by
  let E := (MeasurableEquiv.prodComm : ((Fin n → ℝ) × ℝ) ≃ᵐ (ℝ × (Fin n → ℝ))).trans
    (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) (0 : Fin (n + 1))).symm
  have hp : MeasurePreserving (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ)
      (0 : Fin (n + 1))).symm ((gaussianReal 0 1).prod (stdGaussian n)) (stdGaussian (n + 1)) :=
    (measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) (0 : Fin (n + 1))).symm _
  have he : MeasurePreserving E ((stdGaussian n).prod (gaussianReal 0 1)) (stdGaussian (n + 1)) :=
    hp.comp Measure.measurePreserving_swap
  rw [← he.integral_comp' G]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  exact congrArg G (Fin.insertNth_zero' p.2 p.1)

/-- Specialize an arbitrary real test of the complex value and its derivative square to
the product law used by the real boundary calculation. -/
theorem integral_freshPoly (w : Fin n → ℕ) (d : ℕ) (g : ℂ → ℂ → ℝ) :
    (∫ z, g (eval (fun i ↦ (z i : ℂ)) (freshPoly F))
      (∑ i, (weightedFreshWeight w d i : ℂ) * eval (fun j ↦ (z j : ℂ)) (pderiv i (freshPoly F)) ^ 2)
        ∂stdGaussian (n + 1)) =
    ∫ p : (Fin n → ℝ) × ℝ, g ((eval p.1 F : ℂ) + I * p.2) ((eval p.1 (weightedEnergy w F) - d : ℝ) : ℂ)
      ∂(stdGaussian n).prod (gaussianReal 0 1) := by
  rw [integral_fresh]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  have h : (fun i ↦ ((Fin.cons p.2 p.1 : Fin (n + 1) → ℝ) i : ℂ)) =
      Fin.cons (p.2 : ℂ) (fun i ↦ (p.1 i : ℂ)) := by
    funext i
    cases i using Fin.cases <;> simp
  simp only [h, eval_freshPoly, eval_freshPoly_square]

end Grothe.Janson.Entropy
