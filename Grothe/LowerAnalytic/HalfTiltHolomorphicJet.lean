import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Tactic.Ring

/-!
# Real path derivatives of the polarized radial test

The insertion H is holomorphic. For s = e ‖P‖² the test is
H e conj(P) g(s). Its bar derivative uses (s g)′, and the second
bar derivative uses (s g)″. There is no bar derivative of H.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

open Complex
open scoped ComplexConjugate

/-- A twice differentiable real test. Only its values and derivatives on
the nonnegative axis are used in the flow. -/
structure Test where
  g : ℝ → ℝ
  dg : ℝ → ℝ
  ddg : ℝ → ℝ
  first : ∀ s, HasDerivAt g (dg s) s
  second : ∀ s, HasDerivAt dg (ddg s) s

namespace Test

variable (f : Test)

def psi (s : ℝ) : ℝ := f.g s + s * f.dg s

def kernel (s : ℝ) : ℝ := 2 * f.dg s + s * f.ddg s

theorem psi_deriv (s : ℝ) : HasDerivAt f.psi (f.kernel s) s := by
  refine ((f.first s).add ((hasDerivAt_id' s).mul (f.second s))).congr_deriv ?_
  unfold kernel
  ring

def value (e : ℝ) (P H : ℂ) : ℂ := H * e * conj P * f.g (e * ‖P‖^2)

def front (e : ℝ) (P H u b : ℂ) : ℂ :=
  b * e * conj P * f.g (e * ‖P‖^2) +
    H * (e : ℂ)^2 * conj P ^ 2 * f.dg (e * ‖P‖^2) * u

def back (e : ℝ) (P H u : ℂ) : ℂ :=
  H * e * f.psi (e * ‖P‖^2) * conj u

def cross (e : ℝ) (P H u b : ℂ) : ℂ :=
  (b * e * f.psi (e * ‖P‖^2) +
    H * (e : ℂ)^2 * f.kernel (e * ‖P‖^2) * conj P * u) * conj u

def diagonal (e : ℝ) (P H u v : ℂ) : ℂ :=
  H * (e : ℂ)^2 * P * f.kernel (e * ‖P‖^2) * conj u ^ 2 + f.back e P H v

private theorem conj_path {P : ℝ → ℂ} {p : ℂ} {t : ℝ} (hp : HasDerivAt P p t) :
    HasDerivAt (fun s ↦ conj (P s)) (conj p) t :=
  conjCLE.toContinuousLinearMap.hasFDerivAt.comp_hasDerivAt t hp

variable {P H U : ℝ → ℂ} {e : ℝ → ℝ} {p h u b v r : ℂ} {t de : ℝ}

private theorem radial {g : ℝ → ℝ} {dg : ℝ}
    (he : HasDerivAt e de t) (hp : HasDerivAt P p t)
    (hg : HasDerivAt g dg (e t * ‖P t‖^2)) :
    HasDerivAt (fun s ↦ (g (e s * ‖P s‖^2) : ℂ))
      ((dg : ℂ) * (de * P t * conj (P t) +
        e t * (p * conj (P t) + P t * conj p))) t := by
  let d : ℂ := de * P t * conj (P t) + e t * (p * conj (P t) + P t * conj p)
  have hc : HasDerivAt (fun s ↦ ((e s * ‖P s‖^2 : ℝ) : ℂ)) d t := by
    have h := he.ofReal_comp.mul (hp.mul (conj_path hp))
    simp only [Pi.mul_apply, ← mul_assoc] at h
    simpa only [ofReal_mul, ofReal_pow, ← mul_conj', d, ← mul_assoc] using! h
  have ha : HasDerivAt (fun s ↦ e s * ‖P s‖^2) d.re t :=
    reCLM.hasFDerivAt.comp_hasDerivAt t hc
  have hd : (d.re : ℂ) = d := ha.ofReal_comp.unique hc
  simpa only [Function.comp_apply, ofReal_mul, hd, d] using (hg.comp t ha).ofReal_comp

/-- Derivative along a simultaneous change in both polynomials and in the scale. -/
theorem value_path (he : HasDerivAt e de t) (hp : HasDerivAt P p t)
    (hh : HasDerivAt H h t) :
    HasDerivAt (fun s ↦ f.value (e s) (P s) (H s))
      (H t * de * conj (P t) * f.psi (e t * ‖P t‖^2) +
        f.front (e t) (P t) (H t) p h + f.back (e t) (P t) (H t) p) t := by
  refine ((((hh.mul he.ofReal_comp).mul (conj_path hp)).mul
    (radial he hp (f.first _)))).congr_deriv ?_
  unfold front back psi
  simp only [Pi.mul_apply, ofReal_add, ofReal_mul, ofReal_pow, ← mul_conj']
  ring

theorem spatial_path {a : ℝ} (hp : HasDerivAt P (u * r) t) (hh : HasDerivAt H (b * r) t) :
    HasDerivAt (fun s ↦ f.value a (P s) (H s))
      (r * f.front a (P t) (H t) u b + conj r * f.back a (P t) (H t) u) t := by
  refine (f.value_path (hasDerivAt_const t a) hp hh).congr_deriv ?_
  unfold front back
  rw [map_mul, ofReal_zero]
  ring

/-- Ordinary real directional derivative of the first bar derivative. -/
theorem back_path {a : ℝ} (hp : HasDerivAt P (U t * r) t) (hh : HasDerivAt H (b * r) t)
    (hu : HasDerivAt U (v * r) t) :
    HasDerivAt (fun s ↦ f.back a (P s) (H s) (U s))
      (r * f.cross a (P t) (H t) (U t) b + conj r * f.diagonal a (P t) (H t) (U t) v) t := by
  refine (((hh.mul_const (a : ℂ)).mul (radial (hasDerivAt_const t a) hp
    (f.psi_deriv _))).mul (conj_path hu)).congr_deriv ?_
  unfold cross diagonal back
  simp only [Pi.mul_apply, map_mul, ofReal_zero]
  ring

end Test

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
