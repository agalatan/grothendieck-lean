import Grothe.LowerAnalytic.HalfTiltSectorAlgebra
import Grothe.LowerAnalytic.HalfTiltSectorMoments

/-!
# Integrating sparse Fourier polynomials against a sector price

The reflected table kills the sine term. The remaining real scalar
coefficient is independent of the two interpolation parameters and of
all ten direction coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Complex

noncomputable section

structure Weighted where
  j : ℕ
  t : Term
  deriving DecidableEq, Repr

namespace Weighted

def scalar (v : Weighted) (m n : Price) : ℝ :=
  (v.t.q : ℝ) * Real.sqrt 2 ^ v.t.half * (I^v.t.imag).re *
    cosMoment m n v.j v.t.radial v.t.freq

def value (v : Weighted) (m n : Price) (x : Fin 10 → ℝ) (w s : ℝ) : ℝ :=
  v.scalar m n * (v.t.word.map x).prod * w^v.t.shift * s^v.t.amp

def integrand (v : Weighted) (m n : Price) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) : ℝ :=
  W v.j (m.eval z) (n.eval z) * (v.t.eval x w s z).re

theorem integral (v : Weighted) (m n : Price) (x : Fin 10 → ℝ) (w s : ℝ) :
    Integrable (v.integrand m n x w s) gaussC ∧
    (∫ z, v.integrand m n x w s z ∂gaussC) = v.value m n x w s := by
  let a := v.t.factor x w s * (I^v.t.imag).re
  let b := v.t.factor x w s * (I^v.t.imag).im
  have he : v.integrand m n x w s = fun z ↦
      a * (W v.j (m.eval z) (n.eval z) * (‖z‖^v.t.radial * Real.cos (v.t.freq*z.arg))) -
      b * (W v.j (m.eval z) (n.eval z) * (‖z‖^v.t.radial * Real.sin (v.t.freq*z.arg))) := by
    funext z
    simp only [integrand, Term.eval, Term.phase, ← Complex.ofReal_pow,
      Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im, a, b]
    ring
  have hc := (integrable_cos m n v.j v.t.radial v.t.freq).const_mul a
  have hs := (integrable_sin m n v.j v.t.radial v.t.freq).const_mul b
  rw [he]
  refine ⟨hc.sub' hs, ?_⟩
  rw [integral_sub hc hs, integral_const_mul, integral_const_mul, integral_sin_eq_zero]
  dsimp only [value, scalar, a, Term.factor, cosMoment]
  ring

end Weighted

def total (p : List Weighted) (m n : Price) (x : Fin 10 → ℝ) (w s : ℝ) : ℝ :=
  (p.map fun v ↦ v.value m n x w s).sum

theorem integral_fourier (j : ℕ) (p : Fourier) (m n : Price)
    (x : Fin 10 → ℝ) (w s : ℝ) :
    let F (z : ℂ) := W j (m.eval z) (n.eval z) * (Fourier.eval p x w s z).re
    Integrable F gaussC ∧
      (∫ z, F z ∂gaussC) = total (p.map (Weighted.mk j)) m n x w s := by
  induction p with
  | nil => simp [total]
  | cons t p ih =>
    let v := Weighted.mk j t
    let G (z : ℂ) := W j (m.eval z) (n.eval z) * (Fourier.eval p x w s z).re
    have he : (fun z ↦ W j (m.eval z) (n.eval z) * (Fourier.eval (t :: p) x w s z).re) =
        fun z ↦ v.integrand m n x w s z + G z := by
      funext z
      rw [Fourier.eval_cons, Complex.add_re, mul_add]
      rfl
    have hh := v.integral m n x w s
    dsimp only at ih ⊢
    rw [he]
    refine ⟨hh.1.add ih.1, ?_⟩
    rw [integral_add hh.1 ih.1, hh.2, ih.2]
    simp only [total, List.map_cons, List.sum_cons, v]

end

end Grothe.LowerAnalytic.HalfTilt.Sector
