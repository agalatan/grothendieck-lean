import Grothe.LowerAnalytic.HalfTiltHorner
import Grothe.LowerAnalytic.HalfTiltODE
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.Log.Deriv
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# Scalar radial approximation by an ODE residual

Write `z = 4/(4+t A²)` and factor out `(√z)^q` before applying the
comparison lemma. The derivative of the rescaled weight has a common
positive denominator. The hypotheses on `W` and the residual have this
denominator cleared, so both reduce to rational polynomial tests.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real

noncomputable section

def den (a b t : ℝ) : ℝ := 4 + t*(a+b*t)^2
def z (a b t : ℝ) : ℝ := 4 / den a b t

def W (a b : ℝ) (i j q : ℕ) (t : ℝ) : ℝ :=
  2*den a b t*((a+b*t)*(a+3*b*t) + i*b*(a+3*b*t) + 3*j*b*(a+b*t)) -
    q*((a+b*t)*(a+3*b*t))^2

private def damp (a b : ℝ) (i j q : ℕ) (t : ℝ) : ℝ :=
  W a b i j q t / (2 * den a b t * ((a+b*t)*(a+3*b*t)))

private def normal (a b : ℝ) (i j q : ℕ) (t : ℝ) : ℝ :=
  exp (-t - i*log (a+b*t) - j*log (a+3*b*t) - q*(log (z a b t) / 2))

variable {a b ε t : ℝ} {i j q : ℕ} {p : Coeff}

theorem den_pos (a b : ℝ) (ht : 0 ≤ t) : 0 < den a b t := by
  unfold den
  positivity

theorem z_pos (a b : ℝ) (ht : 0 ≤ t) : 0 < z a b t :=
  div_pos (by norm_num) (den_pos a b ht)

private theorem affine_deriv (a b t : ℝ) : HasDerivAt (fun x ↦ a+b*x) b t := by
  simpa only [mul_one] using! ((hasDerivAt_id' t).const_mul b).const_add a

theorem z_deriv (a b : ℝ) (ht : 0 ≤ t) :
    HasDerivAt (z a b) (-((a+b*t)*(a+3*b*t)) / den a b t * z a b t) t := by
  have hd : HasDerivAt (den a b) ((a+b*t)*(a+3*b*t)) t := by
    refine (((hasDerivAt_id' t).mul ((affine_deriv a b t).pow 2)).const_add 4).congr_deriv ?_
    simp only [Nat.cast_ofNat, Nat.reduceSub, pow_one, Pi.pow_apply]
    ring
  have hn := (den_pos a b ht).ne'
  refine ((hasDerivAt_const t (4 : ℝ)).fun_div hd hn).congr_deriv ?_
  unfold z
  field_simp
  ring

private theorem normal_eq (ha : 0 < a) (hb : 0 < b) (ht : 0 ≤ t) :
    normal a b i j q t =
      exp (-t) / ((a+b*t)^i * (a+3*b*t)^j) / (√(z a b t))^q := by
  have hz := z_pos a b ht
  rw [normal, ← log_sqrt hz.le, exp_sub, exp_sub, exp_sub, exp_nat_mul,
    exp_nat_mul, exp_nat_mul, exp_log (by positivity), exp_log (by positivity),
    exp_log (by positivity), div_div (exp (-t)) ((a+b*t)^i) ((a+3*b*t)^j)]

private theorem log_algebra {A B D : ℝ}
    (hA : 0 < A) (hB : 0 < B) (hD : 0 < D) (b i j q : ℝ) :
    -1 - i * (b/A) - j * (3*b/B) - q * ((-(A*B)/D)/2) =
      -((2*D*(A*B + i*b*B + 3*j*b*A) - q*(A*B)^2) / (2*D*(A*B))) := by
  field_simp
  ring

private theorem normal_deriv (ha : 0 < a) (hb : 0 < b) (ht : 0 ≤ t) :
    HasDerivAt (normal a b i j q) (-(damp a b i j q t) * normal a b i j q t) t := by
  have hA : 0 < a+b*t := by positivity
  have hB : 0 < a+3*b*t := by positivity
  have hu := ((affine_deriv a b t).log hA.ne').const_mul (i : ℝ)
  have hv := ((affine_deriv a (3*b) t).log hB.ne').const_mul (j : ℝ)
  have hz := (z_pos a b ht).ne'
  have hw := (z_deriv a b ht).log hz
  rw [mul_div_cancel_right₀ _ hz] at hw
  have hd := (((hasDerivAt_id' t).neg.sub hu).sub hv).sub
    ((hw.div_const 2).const_mul (q : ℝ))
  refine hd.exp.congr_deriv ?_
  rw [mul_comm (-(damp a b i j q t))]
  exact congrArg (normal a b i j q t * ·)
    (log_algebra hA hB (den_pos a b ht) b i j q)

private theorem residual_div {D U : ℝ} (hD : 0 < D) (hU : 0 < U)
    (w y y' v : ℝ) (h : |w*y - 2*U^2*(v*y')| ≤ w*ε) :
    |y' * (-U/D*v) + w/(2*D*U)*y| ≤ w/(2*D*U)*ε := by
  have hpos : 0 < 2*D*U := by positivity
  have he : y' * (-U/D*v) + w/(2*D*U)*y = (w*y - 2*U^2*(v*y'))/(2*D*U) := by
    field_simp
    ring
  rw [he, abs_div, abs_of_pos hpos, div_mul_eq_mul_div]
  exact div_le_div_of_nonneg_right h hpos.le

theorem radial_error (ha : 0 < a) (hb : 0 < b)
    (h₀ : |1 / (a^i * a^j) - val p 1| ≤ ε)
    (hw : ∀ x, 0 ≤ x → 0 < W a b i j q x)
    (hr : ∀ x, 0 ≤ x →
      |W a b i j q x * val p (z a b x) -
        2 * ((a+b*x)*(a+3*b*x))^2 * (z a b x * slope p (z a b x))| ≤ W a b i j q x * ε)
    (ht : 0 ≤ t) :
    |exp (-t) / ((a+b*t)^i * (a+3*b*t)^j) - val p (z a b t) * (√(z a b t))^q| ≤
      ε * (√(z a b t))^q := by
  have he : |normal a b i j q t - val p (z a b t)| ≤ ε := by
    refine abs_sub_le_of_ode (p := val p ∘ z a b)
      (p' := fun x ↦ slope p (z a b x) * (-((a+b*x)*(a+3*b*x)) / den a b x * z a b x))
      (d := damp a b i j q) (fun x hx ↦ (normal_deriv ha hb hx).hasDerivWithinAt)
      (fun x hx ↦ ((hasDerivAt_val p _).comp x (z_deriv a b hx)).hasDerivWithinAt)
      ?_ ?_ ?_ ht
    · intro x hx
      exact div_pos (hw x hx) (mul_pos (mul_pos (by norm_num) (den_pos a b hx)) (by positivity))
    · rw [normal_eq ha hb le_rfl]
      simpa [Function.comp_apply, z, den] using h₀
    · intro x hx
      exact residual_div (den_pos a b hx) (U := (a+b*x)*(a+3*b*x)) (by positivity)
        _ _ _ _ (hr x hx)
  rw [normal_eq ha hb ht] at he
  have hz := z_pos a b ht
  have hpos : 0 < (√(z a b t))^q := by positivity
  have h := mul_le_mul_of_nonneg_right he hpos.le
  rwa [← abs_of_pos hpos, ← abs_mul, abs_of_pos hpos, sub_mul, div_mul_cancel₀ _ hpos.ne'] at h

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
