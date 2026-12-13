import Mathlib.Analysis.Complex.Norm
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-!
# The cost of separating two unimodular phases

The reference phases maximize the two linear terms separately. Changing either phase
has an exact quadratic cost. This pays for the error in using the reference separation
in a small multiple of the identity.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

open scoped ComplexConjugate

/-- The squared modulus of the half-difference. -/
noncomputable def separation (f g : ℂ) : ℝ := ‖f - g‖ ^ 2 / 4

theorem separation_eq {f g : ℂ} (hf : ‖f‖ = 1) (hg : ‖g‖ = 1) :
    separation f g = (1 - (conj f * g).re) / 2 := by
  rw [separation, Complex.sq_norm, Complex.normSq_sub, Complex.normSq_eq_norm_sq,
    Complex.normSq_eq_norm_sq, hf, hg]
  simp [Complex.mul_re]
  ring

theorem separation_change {f g u v : ℂ} (hf : ‖f‖ = 1) (hg : ‖g‖ = 1)
    (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    separation u v - separation f g ≤ (‖f - u‖ + ‖g - v‖) / 2 := by
  have he : conj f * g - conj u * v = conj (f - u) * g + conj u * (g - v) := by
    rw [map_sub]
    ring
  have h := (Complex.re_le_norm _).trans (norm_add_le (conj (f - u) * g) (conj u * (g - v)))
  rw [← he, Complex.sub_re, Complex.norm_mul, Complex.norm_mul,
    Complex.norm_conj, Complex.norm_conj,
    hg, hu, mul_one, one_mul] at h
  rw [separation_eq hu hv, separation_eq hf hg]
  linarith

private theorem phase_cost {a : ℝ} (ha : 0 < a) {f u : ℂ} (hf : ‖f‖ = 1)
    (hu : ‖u‖ = 1) (c : ℝ) :
    a * (conj u * f).re + c * ‖f - u‖ / 2 ≤ a + c^2 / (8*a) := by
  have h : ‖f - u‖ ^ 2 = 2 - 2 * (conj u * f).re := by
    have := separation_eq hf hu
    rw [separation] at this
    simp only [Complex.mul_re, Complex.conj_re, Complex.conj_im] at this ⊢
    linarith
  have he : a * (conj u * f).re + c * ‖f-u‖ / 2 - a ≤ c^2 / (8*a) := by
    rw [le_div_iff₀ (by positivity)]
    linarith only [sq_nonneg (2*a*‖f-u‖ - c), congrArg (fun x : ℝ ↦ 4*a^2*x) h]
  linarith

/-- A pointwise support bound, retaining the separation of the two reference phases. -/
theorem priced_support {a b c : ℝ} (ha : 0 < a) (hb : 0 < b) (hc : 0 ≤ c)
    {f g u v : ℂ} (hf : ‖f‖ = 1) (hg : ‖g‖ = 1) (hu : ‖u‖ = 1) (hv : ‖v‖ = 1) :
    a * (conj u * f).re + b * (conj v * g).re - c * separation f g ≤
      a + b - c * separation u v + c^2 / 8 * (a⁻¹ + b⁻¹) := by
  have h := mul_le_mul_of_nonneg_left (separation_change hf hg hu hv) hc
  rw [show c^2 / 8 * (a⁻¹ + b⁻¹) = c^2 / (8*a) + c^2 / (8*b) by ring]
  linarith only [h, phase_cost ha hf hu c, phase_cost hb hg hv c]

end Grothe.LowerAnalytic.RadialTail
