import Grothe.LowerAnalytic.HalfTiltSectorCoordinates
import Grothe.LowerAnalytic.HalfTiltReflect

/-!
# Convexity at fixed direction

Once the direction is fixed the two complex fields are affine in the
translation and amplitude. The triangle inequality can therefore be
integrated separately at the two signs.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

structure Plane where
  p : ℚ
  q : ℚ
  r : ℚ
  deriving DecidableEq, Repr

noncomputable section

def Plane.eval (P : Plane) (x : Fin 10 → ℝ) : ℝ :=
  (P.p : ℝ) + P.q*x 0 + P.r*x 1

def Plane.Bound (P : Plane) (a : TiltRow) (w s : ℚ) : Prop :=
  ∀ x : Fin 10 → ℝ, (∑ i, x i^2) = 1 →
    sectionCost a (rebuild a ((w : ℝ) : ℂ) s x) ≤ P.eval x

private def field (a : TiltRow) (x : Fin 10 → ℝ) (σ : ℂ) (w s : ℝ) (z : ℂ) :=
  translated a (rebuild a w s x 0) z + HalfTilt.expansion (perturb a (rebuild a w s x) σ) z

private theorem field_int (a : TiltRow) (x : Fin 10 → ℝ) (σ : ℂ) (w s : ℝ) :
    Integrable (fun z ↦ ‖field a x σ w s z‖) gaussC :=
  ((translated_int a (rebuild a w s x 0)).add
    (expansion_int (perturb a (rebuild a w s x) σ))).norm

private theorem field_affine (a : TiltRow) (x : Fin 10 → ℝ) (σ : ℂ) (w s : ℝ) (z : ℂ) :
    field a x σ w s z = Lf a.l a.β z + (w : ℂ) +
      (s : ℂ) * HalfTilt.expansion (perturb a (rebuild a 0 1 x) σ) z := by
  simp only [field, translated, rebuild_zero]
  congr 1
  have he (d : Fin 6 → ℂ) : HalfTilt.expansion (perturb a d σ) z =
      evenLinear a d / 2 + d 1 * fB1 z + d 2 * fB2 z +
      σ * (d 3 - ((a.α : ℝ) : ℂ) * d 4) * z + σ * d 4 * fB4 z + σ * d 5 * conj z := by
    simp [HalfTilt.expansion, perturb, Fin.sum_univ_six, fibreB]
  rw [he, he, rebuild_three, rebuild_three, rebuild_four, rebuild_four, rebuild_five, rebuild_five]
  simp [evenLinear, rebuild_one, rebuild_two]
  ring

private theorem convex_signed (a : TiltRow) (x : Fin 10 → ℝ) (σ : ℂ)
    {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (w s u v : ℝ) :
    signedCost a (rebuild a (((1-t)*w+t*u : ℝ) : ℂ) ((1-t)*s+t*v) x) σ ≤
      (1-t)*signedCost a (rebuild a w s x) σ + t*signedCost a (rebuild a u v x) σ := by
  have hh : 0 ≤ 1-t := sub_nonneg.mpr ht'
  have hi := field_int a x σ
  have h (z : ℂ) : ‖field a x σ ((1-t)*w+t*u) ((1-t)*s+t*v) z‖ ≤
      (1-t)*‖field a x σ w s z‖ + t*‖field a x σ u v z‖ := by
    have e : field a x σ ((1-t)*w+t*u) ((1-t)*s+t*v) z =
        ((1-t : ℝ) : ℂ)*field a x σ w s z + (t : ℂ)*field a x σ u v z := by
      rw [field_affine, field_affine, field_affine]
      push_cast
      ring
    rw [e]
    refine (norm_add_le _ _).trans_eq ?_
    rw [norm_mul, norm_mul, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs,
      Real.norm_eq_abs, abs_of_nonneg hh, abs_of_nonneg ht]
  have hl := (hi w s).const_mul (1-t)
  have hr := (hi u v).const_mul t
  have hc := integral_mono (hi _ _) (hl.add hr) h
  simp only [Pi.add_apply] at hc
  rw [integral_add hl hr, integral_const_mul, integral_const_mul] at hc
  exact hc

theorem convex_cost (a : TiltRow) (x : Fin 10 → ℝ)
    {t : ℝ} (ht : 0 ≤ t) (ht' : t ≤ 1) (w s u v : ℝ) :
    sectionCost a (rebuild a (((1-t)*w+t*u : ℝ) : ℂ) ((1-t)*s+t*v) x) ≤
      (1-t)*sectionCost a (rebuild a w s x) + t*sectionCost a (rebuild a u v x) := by
  rw [← signedCost_sum, ← signedCost_sum, ← signedCost_sum]
  linarith only [convex_signed a x 1 ht ht' w s u v, convex_signed a x (-1) ht ht' w s u v]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
