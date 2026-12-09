import Grothe.LowerAnalytic.HalfTiltHolomorphicAverage

/-!
# The unit linear direction for a genuine real cubic

At the real end the lift has mean square two. Of its weighted gradient
mass six, exactly three come from the distinguished coordinate. Cauchy
therefore bounds the directional energy on the original coordinates by three.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory ProbabilityTheory MvPolynomial Complex
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

variable {n : ℕ} (F : MvPolynomial (Fin n) ℝ) (α : Fin n → ℝ)

def form : MvPolynomial (Fin n) ℝ := ∑ i, C (α i) * X i

def unitAxis (ha : ∑ i, α i ^ 2 = 1) : Axis (freshWeight n 3) where
  a := Fin.cons 0 α
  unit := by simp [Fin.sum_univ_succ, ha]
  support i := by cases i using Fin.cases <;> simp [freshWeight]

theorem partial_form (i : Fin n) : pderiv i (form α) = C (α i) := by
  unfold form
  rw [map_sum, Finset.sum_eq_single i]
  · simp
  · intro j _ hj
    simp [pderiv_X_of_ne hj]
  · simp

theorem form_eigen : ouL (form α) = -form α := by
  rw [ouL_apply]
  simp only [partial_form, pderiv_C, zero_sub, Finset.sum_neg_distrib]
  exact congrArg Neg.neg (Finset.sum_congr rfl fun _ _ ↦ mul_comm _ _)

theorem form_lift (ha : ∑ i, α i ^ 2 = 1) :
    oldVars n (form α) = (unitAxis α ha).L := by
  simp only [form, map_sum, map_mul, oldVars_X, Axis.L, unitAxis,
    Fin.sum_univ_succ, Fin.cons_zero, Fin.cons_succ, ofReal_zero, map_zero, zero_mul, zero_add]
  exact Finset.sum_congr rfl fun i _ ↦ by simp [oldVars]

variable (hF : ouL F = -(3 * F)) (t : Test)

set_option maxHeartbeats 800000 in
theorem lift_second (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1) :
    let f := cubicFlow F (form α) hF t
    f.inner 1 f.P f.P = 2 := by
  let f := cubicFlow F (form α) hF t
  let R (x : Fin (n+1) → ℝ) := ‖eval (fun i ↦ (x i : ℂ)) f.P‖^2
  have he : (fun x ↦ ‖f.val f.P 1 x‖^2) = fun x ↦ R x.1 := by
    funext x
    have hz : f.Z 1 x = fun i ↦ (x.1 i : ℂ) := funext fun i ↦ ellipse_one _ _ _
    simp only [Flow.val, hz, R]
  have hmp : MeasurePreserving (MeasurableEquiv.piFinSuccAbove (fun _ ↦ ℝ) (0 : Fin (n+1))).symm
      ((gaussianReal 0 1).prod (stdGaussian n)) (stdGaussian (n + 1)) :=
    (measurePreserving_piFinSuccAbove (fun _ ↦ gaussianReal 0 1) (0 : Fin (n+1))).symm _
  have hx : Integrable (fun x ↦ eval x F ^ 2) (stdGaussian n) := by
    exact (integrable_eval (F^2)).congr (Filter.Eventually.of_forall fun x ↦ map_pow (eval x) F 2)
  have he' (z : ℝ × (Fin n → ℝ)) : R (Fin.insertNth 0 z.1 z.2) = eval z.2 F ^ 2 + z.1^2 := by
    unfold R
    rw [(cubicSection F (form α) hF t).poly z.1 z.2,
      ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    simp [sq]
  have hh : (∫ x, R x ∂stdGaussian (n+1)) = 2 := by
    rw [← hmp.integral_comp' (f := (MeasurableEquiv.piFinSuccAbove
      (fun _ ↦ ℝ) (0 : Fin (n+1))).symm) R]
    change (∫ z, R (Fin.insertNth 0 z.1 z.2) ∂(gaussianReal 0 1).prod (stdGaussian n)) = _
    simp only [he']
    rw [integral_add (hx.comp_snd _) ((integrable_pow_gaussian 2).comp_fst _),
      integral_fun_fst (fun x : ℝ ↦ x^2), integral_fun_snd (fun x ↦ eval x F ^ 2), hn, integral_sq_gaussianReal]
    norm_num
  change f.inner 1 f.P f.P = 2
  rw [Flow.inner_norm, he, law, integral_fun_fst R, hh]
  norm_num

theorem lift_energy (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (ha : ∑ i, α i ^ 2 = 1) :
    let f := cubicFlow F (form α) hF t
    f.energy (unitAxis α ha) ≤ 3 := by
  let f := cubicFlow F (form α) hF t
  let v : Axis f.w := unitAxis α ha
  let U (i : Fin n) := pderiv i.succ f.P
  have he := f.inner_eigen le_rfl f.cubic_eigen f.P
  have hP : f.inner 1 f.P f.P = 2 := lift_second F α hF t hn
  have hm : f.inner 1 (pderiv 0 f.P) (pderiv 0 f.P) = 1 := by
    rw [show pderiv 0 f.P = C I from pderiv_freshPoly_zero F, Flow.inner_norm]
    simp [Flow.val]
  have hw : f.w 0 = 3 := rfl
  have hw' (i : Fin n) : f.w i.succ = 1 := by simp [f, cubicFlow, freshWeight]
  rw [hP, Fin.sum_univ_succ, hm, hw] at he
  simp only [hw', Nat.cast_one, ofReal_one, one_pow, one_mul] at he
  have hsum : ∑ i, f.inner 1 (U i) (U i) = 3 := by
    unfold U
    push_cast at he
    linear_combination -he
  have hi (P : MvPolynomial (Fin (n+1)) ℂ) : Integrable
      (fun x ↦ ‖f.val P 1 x‖^2) (law (n+1)) := by
    simpa only [norm_mul, norm_conj, sq] using (f.inner_int 1 P P).norm
  have hnorm : (∫ x, ∑ i, ‖f.val (U i) 1 x‖^2 ∂law (n+1)) = 3 := by
    rw [integral_finsetSum _ (fun i _ ↦ hi _)]
    apply Complex.ofReal_injective
    simpa only [ofReal_sum, ofReal_ofNat, Flow.inner_norm] using hsum
  change (∫ x, ‖f.val (v.D f.P) 1 x‖^2 ∂law (n+1)) ≤ 3
  rw [← hnorm]
  refine integral_mono (hi _) (integrable_finsetSum _ fun i _ ↦ hi _) fun x ↦ ?_
  have hd : f.val (v.D f.P) 1 x = ∑ i, (α i : ℂ) * f.val (U i) 1 x := by
    simp only [Flow.val, Axis.D, map_sum, map_mul, eval_C, Fin.sum_univ_succ, v,
      unitAxis, Fin.cons_zero, Fin.cons_succ, ofReal_zero, map_zero, zero_mul, zero_add, U]
  rw [hd]
  refine (pow_le_pow_left₀ (norm_nonneg _) (norm_sum_le _ _) 2).trans ?_
  simp only [norm_mul, norm_real, Real.norm_eq_abs]
  have hc := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ (fun i ↦ |α i|)
    (fun i ↦ ‖f.val (U i) 1 x‖)
  simpa only [sq_abs, ha, one_mul] using hc

/-- The linear probe and the averaged budget cost are certified together. -/
def unitDirection (hn : (∫ x, eval x F ^ 2 ∂stdGaussian n) = 1)
    (ha : ∑ i, α i ^ 2 = 1) (p : Profile) (c : ℝ) (b : Budget) :=
  (cubicFlow F (form α) hF t).direction (unitAxis α ha) c b p
    (linear_degree _ (form_eigen α)) (lift_second F α hF t hn) (form_lift α ha)
    (lift_energy F α hF t hn ha)

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
