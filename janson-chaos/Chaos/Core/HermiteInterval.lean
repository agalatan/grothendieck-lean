import Chaos.Core.HermiteFlux
import Chaos.Core.HermiteTilt

/-!
# Hermite square mass on centered intervals

Two successive boundary terms combine to a sum of squares. In particular,
each positive degree has a strictly smaller normalized mass than degree zero
on every nondegenerate centered interval.

Agent-ID: codex-8dc2 · #1062
-/

open Chaos.GaussianHilbertCompat MeasureTheory ProbabilityTheory Polynomial

namespace Chaos.Core.Hermite

private noncomputable def flux (n : ℕ) (x : ℝ) :=
  gaussianPDFReal 0 1 x * (hermiteEval n x * hermiteEval (n + 1) x)

private noncomputable def mass (n : ℕ) (r : ℝ) :=
  ∫ x in Set.Ioc (-r) r, hermiteEval n x ^ 2 ∂gaussianReal 0 1

private noncomputable def gap (n : ℕ) (r : ℝ) :=
  (n.factorial : ℝ) * mass 0 r - mass n r

variable {r : ℝ}

private lemma mass_step (hr : 0 ≤ r) (n : ℕ) :
    ((n : ℝ) + 1) * mass n r - mass (n + 1) r = flux n r - flux n (-r) := by
  have hi (j : ℕ) : IntegrableOn (fun x ↦ hermiteEval j x ^ 2) (Set.Ioc (-r) r)
      (gaussianReal 0 1) := by
    simpa only [one_mul] using (integrable_square 1 j).integrableOn (s := Set.Ioc (-r) r)
  have hc : Continuous (fun x ↦ gaussianPDFReal 0 1 x *
      (((n : ℝ) + 1) * hermiteEval n x ^ 2 - hermiteEval (n + 1) x ^ 2)) := by
    unfold gaussianPDFReal hermiteEval
    fun_prop
  unfold mass
  rw [← integral_const_mul, ← integral_sub ((hi n).integrable.const_mul _) (hi (n + 1)),
    ← integral_indicator measurableSet_Ioc, integral_gaussianReal_eq_integral_smul one_ne_zero]
  simp_rw [smul_eq_mul, ← Set.indicator_mul_right]
  rw [integral_indicator measurableSet_Ioc, ← intervalIntegral.integral_of_le (show -r ≤ r by linarith)]
  exact intervalIntegral.integral_eq_sub_of_hasDerivAt
    (fun x _ ↦ flux_deriv n x) (hc.intervalIntegrable _ _)

private lemma gap_step (hr : 0 ≤ r) (n : ℕ) :
    gap (n + 1) r = ((n : ℝ) + 1) * gap n r + (flux n r - flux n (-r)) := by
  rw [← mass_step hr n, gap, gap, Nat.factorial_succ, Nat.cast_mul, Nat.cast_add, Nat.cast_one]
  ring

private lemma flux_step (n : ℕ) (x : ℝ) :
    flux (n + 1) x + ((n : ℝ) + 1) * flux n x =
      x * gaussianPDFReal 0 1 x * hermiteEval (n + 1) x ^ 2 := by
  have h : hermiteEval (n + 2) x =
      x * hermiteEval (n + 1) x - ((n : ℝ) + 1) * hermiteEval n x := by
    unfold hermiteEval
    rw [hermite_succ (n + 1), hermite_derivative, Polynomial.map_sub, Polynomial.map_mul,
      Polynomial.map_mul, Polynomial.map_natCast, map_X, eval_sub, eval_mul, eval_X,
      eval_mul, eval_natCast, Nat.cast_add, Nat.cast_one]
  unfold flux
  rw [h]
  ring

private lemma gap_growth (hr : 0 ≤ r) (n : ℕ) :
    gap (n + 1) r + ((n : ℝ) + 1) ^ 2 * gap n r ≤ gap (n + 2) r := by
  have he := gap_step hr (n + 1)
  push_cast at he
  have h (x : ℝ) : 0 ≤ r * gaussianPDFReal 0 1 x * hermiteEval (n + 1) x ^ 2 :=
    mul_nonneg (mul_nonneg hr (gaussianPDFReal_nonneg _ _ _)) (sq_nonneg _)
  linarith only [he, congrArg (fun z : ℝ ↦ ((n : ℝ) + 1) * z) (gap_step hr n),
    flux_step n r, flux_step n (-r), h r, h (-r)]

private lemma gap_pair (hr : 0 ≤ r) (n : ℕ) :
    ((n + 1).factorial : ℝ) * (r * gaussianPDFReal 0 1 r) ≤ gap (n + 1) r ∧
    ((n + 2).factorial : ℝ) * (r * gaussianPDFReal 0 1 r) ≤ gap (n + 2) r := by
  induction n with
  | zero =>
    have hz : gap 0 r = 0 := by simp [gap]
    have hpdf : gaussianPDFReal 0 1 (-r) = gaussianPDFReal 0 1 r := by
      simp [gaussianPDFReal_def]
    have h1 : gap 1 r = 2 * (r * gaussianPDFReal 0 1 r) := by
      rw [gap_step hr 0, hz]
      have hzero (x : ℝ) : hermiteEval 0 x = 1 := by simp [hermiteEval]
      have hone (x : ℝ) : hermiteEval 1 x = x := by simp [hermiteEval]
      simp only [flux, hpdf, hzero, hone, Nat.zero_add]
      ring
    have h2 := gap_growth hr 0
    norm_num [hz, h1, Nat.factorial] at h2 ⊢
    exact ⟨by linarith [mul_nonneg hr (gaussianPDFReal_nonneg 0 1 r)], h2⟩
  | succ n ih =>
    refine ⟨ih.2, le_trans ?_ (gap_growth hr (n + 1))⟩
    refine le_trans (le_of_eq ?_) (add_le_add ih.2
      (mul_le_mul_of_nonneg_left ih.1 (sq_nonneg _)))
    rw [Nat.factorial_succ (n + 2), Nat.factorial_succ (n + 1)]
    push_cast
    ring

/-- The gap after normalization by n! is at least r times the Gaussian density,
uniformly in every positive Hermite order. -/
theorem interval_sq_le (n : ℕ) (hn : 0 < n) (hr : 0 ≤ r) :
    (∫ x in Set.Ioc (-r) r, hermiteEval n x ^ 2 ∂gaussianReal 0 1) +
      (n.factorial : ℝ) * (r * gaussianPDFReal 0 1 r) ≤
      (n.factorial : ℝ) * (gaussianReal 0 1).real (Set.Ioc (-r) r) := by
  obtain ⟨m, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
  have h := (gap_pair hr m).1
  have h0 : mass 0 r = (gaussianReal 0 1).real (Set.Ioc (-r) r) := by
    simp [mass, hermiteEval]
  rw [gap, h0, le_sub_iff_add_le, add_comm] at h
  exact h

end Chaos.Core.Hermite
