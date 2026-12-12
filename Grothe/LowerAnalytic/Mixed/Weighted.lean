-- Grothe/LowerAnalytic/Mixed/Weighted.lean
import Grothe.LowerAnalytic.Mixed.WeightedBoundary

/-!
# Weighted Janson comparison and an independent normal coordinate

The interpolation already works with positive integer weights. We extend the
fresh-coordinate calculation of codex-a6e3 and the real comparison of
codex-4db8 to nonconstant weights on the original variables. In particular
one can adjoin a real Gaussian to any homogeneous chaos without a limit
over growing dimension.

Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.Janson.Weighted

open MeasureTheory MvPolynomial Filter Complex Entropy
open scoped Topology ComplexConjugate

variable {n d : ℕ} {w : Fin n → ℕ} {F : MvPolynomial (Fin n) ℝ}

def extend (w : Fin n → ℕ) (d : ℕ) : Fin (n+1) → ℕ := Fin.cons d w

theorem extend_pos (hw : ∀ i, 0 < w i) (hd : 0 < d) (i : Fin (n+1)) :
    0 < extend w d i := by
  cases i using Fin.cases <;> simp [extend, hd, hw]

private theorem complex_eqn (hF : Eigen w d F) :
    ∑ i, C (extend w d i : ℂ) * (X i * pderiv i (freshPoly F) -
      pderiv i (pderiv i (freshPoly F))) = C (d : ℂ) * freshPoly F := by
  have hold := congrArg (oldVars n) hF.eqn
  simp only [map_sum, map_mul, map_sub, oldVars_X, map_natCast] at hold
  rw [Fin.sum_univ_succ]
  simp only [extend, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, pderiv_oldVars_succ, pderiv_C, sub_zero, map_natCast, hold]
  unfold freshPoly
  ring

private theorem complex_square (F : MvPolynomial (Fin n) ℝ) (w : Fin n → ℕ) (d : ℕ) :
    ∑ i, C (extend w d i : ℂ) * (pderiv i (freshPoly F)) ^ 2 =
      oldVars n (energy w F) - d := by
  rw [Fin.sum_univ_succ]
  simp only [extend, Fin.cons_zero, Fin.cons_succ, pderiv_freshPoly_zero,
    pderiv_freshPoly_succ, energy, map_sum, map_mul,
    ← map_pow, Complex.I_sq, map_neg, map_one, map_natCast]
  simp only [sq, map_mul]
  ring

private theorem eval_square (F : MvPolynomial (Fin n) ℝ) (w : Fin n → ℕ) (d : ℕ)
    (x : Fin n → ℝ) (g : ℂ) :
    ∑ i, (extend w d i : ℂ) *
      eval (Fin.cons g (fun j ↦ (x j : ℂ))) (pderiv i (freshPoly F)) ^ 2 =
        ((eval x (energy w F) - d : ℝ) : ℂ) := by
  have h := congrArg (eval (Fin.cons g (fun j ↦ (x j : ℂ)))) (complex_square F w d)
  simpa only [map_sum, map_mul, eval_C, map_pow, map_sub, eval_oldVars, map_natCast,
    Complex.ofReal_sub, Complex.ofReal_natCast] using h

private theorem integral_old (F : MvPolynomial (Fin n) ℝ) (w : Fin n → ℕ) (d : ℕ) (g : ℂ → ℂ → ℝ) :
    (∫ z, g (eval (fun i ↦ (z i : ℂ)) (freshPoly F))
      (∑ i, (extend w d i : ℂ) * eval (fun j ↦ (z j : ℂ)) (pderiv i (freshPoly F)) ^ 2)
        ∂stdGaussian (n + 1)) =
    ∫ p : (Fin n → ℝ) × ℝ, g ((eval p.1 F : ℂ) + I * p.2) ((eval p.1 (energy w F) - d : ℝ) : ℂ)
      ∂(stdGaussian n).prod (ProbabilityTheory.gaussianReal 0 1) := by
  rw [integral_fresh]
  refine integral_congr_ae (Filter.Eventually.of_forall fun p ↦ ?_)
  have h : (fun i ↦ ((Fin.cons p.2 p.1 : Fin (n + 1) → ℝ) i : ℂ)) =
      Fin.cons (p.2 : ℂ) (fun i ↦ (p.1 i : ℂ)) := by
    funext i
    cases i using Fin.cases <;> simp
  simp only [h, eval_freshPoly, eval_square]

def weightedFlow (hF : Eigen w d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) : Flow (n + 1) where
  w := extend w d
  hw := extend_pos hF.pos hd
  d := d
  hd := hd
  H := freshPoly F
  eigen := complex_eqn hF
  ε := ε
  hε := he

open EntropyKernel

theorem weighted_boundary (hF : Eigen w d F) (hd : 0 < d) {ε : ℝ} (he : 0 < ε) :
    (weightedFlow hF hd he).slope 1 = phaseRegularized w d F ε := by
  let f := weightedFlow hF hd he
  let g := fun H A : ℂ ↦ (A * kernel H (conj H) ε).re
  have hi : Integrable (f.G 1) (law (n + 1)) :=
    (f.regular_G (isCompact_singleton (x := (1 : ℝ))) (by simp)).integrable (by simp)
  have hz (x : Sample (n+1)) : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := by
    funext i
    exact ellipse_one _ _ _
  have hx (x : Sample (n+1)) : (f.G 1 x).re =
      g (eval (fun i ↦ (x.1 i : ℂ)) (freshPoly F))
        (∑ i, (extend w d i : ℂ) *
          eval (fun j ↦ (x.1 j : ℂ)) (pderiv i (freshPoly F)) ^ 2) := by
    simp only [Flow.G, Flow.a, Flow.h, Flow.val, hz, Flow.reg, one_pow, mul_one, Flow.A,
      map_sum, map_mul, eval_C, map_pow]
    rfl
  change f.slope 1 = _
  rw [Flow.slope, one_pow, div_one]
  rw [show (∫ z, f.G 1 z ∂law (n+1)).re = ∫ z, (f.G 1 z).re ∂law (n+1) from (integral_re hi).symm]
  simp_rw [hx]
  rw [law, integral_fun_fst (fun x : Fin (n+1) → ℝ ↦
    g (eval (fun i ↦ (x i : ℂ)) (freshPoly F))
      (∑ i, (extend w d i : ℂ) * eval (fun j ↦ (x j : ℂ)) (pderiv i (freshPoly F)) ^ 2)),
    probReal_univ, one_smul, integral_old F w d g]
  unfold phaseRegularized
  refine integral_congr_ae (Eventually.of_forall fun p ↦ ?_)
  dsimp only [g]
  rw [boundary_re]
  simp



/-- At variance one, a real Gaussian polynomial of positive weighted degree has
absolute first moment at most that of a standard normal. -/
theorem Eigen.l1_le_unit (hF : Eigen w d F) (hd : 0 < d) (hv : gaussE n (F ^ 2) = 1) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) := by
  have hpos : ∀ᶠ ε in 𝓝[>] (0 : ℝ), 0 ≤ phaseRegularized w d F ε := by
    filter_upwards [self_mem_nhdsWithin] with ε he
    rw [← weighted_boundary hF hd (show 0 < ε from he)]
    simpa only [Entropy.Flow.slope, one_pow, div_one] using
      (weightedFlow hF hd (show 0 < ε from he)).boundary_nonneg
  have h := ge_of_tendsto (hF.tendsto_phaseRegularized hv) hpos
  have hh := nonneg_of_mul_nonneg_right h (by positivity : 0 < 2 * (d : ℝ))
  exact (div_le_one (by positivity : 0 < √(2 / Real.pi))).mp (sub_nonneg.mp hh)

/-- Sharp real Gaussian first-moment comparison for all positive integer weights. -/
theorem Eigen.l1_le (hF : Eigen w d F) (hd : 0 < d) :
    (∫ x, |eval x F| ∂stdGaussian n) ≤ √(2 / Real.pi) * √(gaussE n (F ^ 2)) := by
  have hn : 0 ≤ gaussE n (F ^ 2) := by rw [sq]; exact gaussE_mul_self_nonneg F
  rcases hn.eq_or_lt with hz | hv
  · have hs : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 0 := by
      simpa only [gaussE_apply, map_pow] using hz.symm
    have hint : Integrable (fun x ↦ eval x F ^ 2) (stdGaussian n) :=
      (integrable_eval (F ^ 2)).congr (Eventually.of_forall fun x ↦ map_pow _ F 2)
    have he := (integral_eq_zero_iff_of_nonneg (fun x ↦ sq_nonneg (eval x F)) hint).mp hs
    have hi : (∫ x, |eval x F| ∂stdGaussian n) = 0 :=
      integral_eq_zero_of_ae (he.mono fun x hx ↦ by
        change eval x F ^ 2 = 0 at hx
        simp [sq_eq_zero_iff.mp hx])
    rw [hi]
    positivity
  obtain ⟨h₂, h₁⟩ := normalized_moments F hv
  have hu := (hF.scale _).l1_le_unit hd h₂
  rw [h₁] at hu
  exact (div_le_iff₀ (Real.sqrt_pos.mpr hv)).mp hu

/-- A fresh Gaussian coordinate with weight d is in the same eigenspace as
the original polynomial, even if its ordinary degree is different. -/
theorem buffer (hF : WienerChaos d F) (hd : 0 < d) (s : ℝ) :
    Eigen (freshWeight n d) d (rename Fin.succ F + C s * X 0) := by
  have hz (P : MvPolynomial (Fin n) ℝ) : pderiv 0 (rename Fin.succ P) = 0 := by
    induction P using MvPolynomial.induction_on with
    | C a => simp
    | add p q hp hq => simp [hp, hq]
    | mul_X p i hp => simp [hp, pderiv_X_of_ne (Fin.succ_ne_zero i)]
  have hs (P : MvPolynomial (Fin n) ℝ) (i : Fin n) :
      pderiv i.succ (rename Fin.succ P) = rename Fin.succ (pderiv i P) :=
    by rw [pderiv_rename (fun _ _ h ↦ Fin.succ_inj.mp h)]
  have hold : ∑ i, (X (Fin.succ i) * rename Fin.succ (pderiv i F) -
      rename Fin.succ (pderiv i (pderiv i F))) =
      (d : MvPolynomial (Fin (n+1)) ℝ) * rename Fin.succ F := by
    have h := congrArg (rename (Fin.succ : Fin n → Fin (n+1))) (neg_eq_iff_eq_neg.mpr hF.eig)
    simpa only [ouL_apply, ← Finset.sum_neg_distrib, neg_sub, map_sum, map_sub, map_mul,
      rename_X, map_natCast] using h
  refine ⟨freshWeight_pos n hd, ?_⟩
  have hs' (i : Fin n) : pderiv i.succ (rename Fin.succ F + C s * X 0) =
      rename Fin.succ (pderiv i F) := by
    simp [hs, pderiv_X_of_ne (Fin.succ_ne_zero i).symm]
  have hz' : pderiv 0 (rename Fin.succ F + C s * X 0) = C s := by simp [hz]
  rw [Fin.sum_univ_succ]
  simp only [freshWeight, Fin.cons_zero, Fin.cons_succ, hz', hs', hs, pderiv_C,
    sub_zero, Nat.cast_one, map_one, one_mul, hold, map_natCast]
  ring

theorem buffered_l1_le (hF : WienerChaos d F) (hd : 0 < d) (s : ℝ) :
    (∫ x, |eval x (rename Fin.succ F + C s * X 0)| ∂stdGaussian (n+1)) ≤
      √(2 / Real.pi) * √(gaussE (n+1) ((rename Fin.succ F + C s * X 0) ^ 2)) :=
  (buffer hF hd s).l1_le hd

end Grothe.Janson.Weighted

end
