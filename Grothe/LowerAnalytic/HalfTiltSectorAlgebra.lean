import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Algebra.BigOperators.Ring.List
import Mathlib.Tactic.Ring

/-!
# Sparse Fourier polynomials for the sector comparison

The two external variables are translation and amplitude. Radial and
angular indices add under multiplication. Keeping powers of √2 and i
as natural numbers makes all stored coefficients rational.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Complex
open scoped ComplexConjugate

structure Term where
  q : ℚ := 1
  half : ℕ := 0
  imag : ℕ := 0
  radial : ℕ := 0
  freq : ℤ := 0
  shift : ℕ := 0
  amp : ℕ := 0
  word : List (Fin 10) := []
  deriving DecidableEq, Repr

namespace Term

def mul (u v : Term) : Term :=
  ⟨u.q*v.q, u.half+v.half, u.imag+v.imag, u.radial+v.radial, u.freq+v.freq,
    u.shift+v.shift, u.amp+v.amp, u.word ++ v.word⟩

def bar (u : Term) : Term := {u with freq := -u.freq, q := u.q * (-1)^u.imag}

noncomputable def factor (u : Term) (x : Fin 10 → ℝ) (w s : ℝ) : ℝ :=
  u.q * Real.sqrt 2 ^ u.half * w^u.shift * s^u.amp * (u.word.map x).prod

noncomputable def phase (k : ℤ) (z : ℂ) : ℂ := exp (((k : ℝ) * z.arg : ℝ) * I)

noncomputable def eval (u : Term) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) : ℂ :=
  (u.factor x w s : ℂ) * I^u.imag * (‖z‖ : ℂ)^u.radial * phase u.freq z

theorem phase_add (k l : ℤ) (z : ℂ) : phase (k+l) z = phase k z * phase l z := by
  simp only [phase, Int.cast_add, add_mul, ofReal_add, Complex.exp_add]

theorem phase_neg (k : ℤ) (z : ℂ) : phase (-k) z = conj (phase k z) := by
  simp only [phase, Int.cast_neg, neg_mul, ofReal_neg, ← Complex.exp_conj, map_mul,
    conj_ofReal, conj_I, mul_neg]

theorem factor_mul (u v : Term) (x : Fin 10 → ℝ) (w s : ℝ) :
    (u.mul v).factor x w s = u.factor x w s * v.factor x w s := by
  simp only [factor, mul, Rat.cast_mul, pow_add, List.map_append, List.prod_append]
  ring

@[simp] theorem eval_mul (u v : Term) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    (u.mul v).eval x w s z = u.eval x w s z * v.eval x w s z := by
  simp only [eval, factor_mul, ofReal_mul]
  simp only [mul, pow_add, phase_add]
  ring

theorem factor_bar (u : Term) (x : Fin 10 → ℝ) (w s : ℝ) :
    u.bar.factor x w s = u.factor x w s * (-1)^u.imag := by
  simp only [factor, bar, Rat.cast_mul, Rat.cast_pow, Rat.cast_neg, Rat.cast_one]
  ring

@[simp] theorem eval_bar (u : Term) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    u.bar.eval x w s z = conj (u.eval x w s z) := by
  simp only [eval, factor_bar, ofReal_mul, ofReal_pow, ofReal_neg, ofReal_one,
    map_mul, map_pow, conj_ofReal, conj_I]
  simp only [bar, phase_neg]
  rw [show -I = (-1 : ℂ)*I by ring, mul_pow]
  ring

end Term

abbrev Fourier := List Term

namespace Fourier

noncomputable def eval (p : Fourier) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) : ℂ :=
  (p.map fun t ↦ t.eval x w s z).sum

def add (p q : Fourier) : Fourier := p ++ q
def mul (p q : Fourier) : Fourier := p.flatMap fun t ↦ q.map t.mul
def bar (p : Fourier) : Fourier := p.map Term.bar
def scale (c : ℚ) (p : Fourier) : Fourier := mul [{ q := c }] p
def sub (p q : Fourier) : Fourier := add p (scale (-1) q)
def pow (p : Fourier) : ℕ → Fourier
  | 0 => [{}]
  | k+1 => mul (pow p k) p

variable (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ)

@[simp] theorem eval_nil : eval [] x w s z = 0 := by simp [eval]

@[simp] theorem eval_cons (t : Term) (p : Fourier) :
    eval (t :: p) x w s z = t.eval x w s z + eval p x w s z := by simp [eval]

@[simp] theorem eval_append (p q : Fourier) :
    eval (p ++ q) x w s z = eval p x w s z + eval q x w s z := by simp [eval]

@[simp] theorem eval_add (p q : Fourier) :
    eval (add p q) x w s z = eval p x w s z + eval q x w s z := eval_append x w s z p q

@[simp] theorem eval_mul (p q : Fourier) :
    eval (mul p q) x w s z = eval p x w s z * eval q x w s z := by
  induction p with
  | nil => simp [mul]
  | cons t p ih =>
    rw [show mul (t :: p) q = q.map t.mul ++ mul p q from rfl, eval_append,
      ih, eval_cons, add_mul]
    simp only [eval, List.map_map, Function.comp_def, Term.eval_mul, List.sum_map_mul_left]

@[simp] theorem eval_bar (p : Fourier) :
    eval (bar p) x w s z = conj (eval p x w s z) := by
  induction p with
  | nil => simp [bar]
  | cons t p ih =>
    rw [show bar (t :: p) = t.bar :: bar p from rfl, eval_cons, ih, eval_cons, map_add,
      Term.eval_bar]

@[simp] theorem eval_scale (c : ℚ) (p : Fourier) :
    eval (scale c p) x w s z = (c : ℂ) * eval p x w s z := by
  rw [scale, eval_mul]
  simp [Term.eval, Term.factor, Term.phase]

@[simp] theorem eval_sub (p q : Fourier) :
    eval (sub p q) x w s z = eval p x w s z - eval q x w s z := by
  simp [sub, sub_eq_add_neg]

@[simp] theorem eval_pow (p : Fourier) (k : ℕ) :
    eval (pow p k) x w s z = eval p x w s z ^ k := by
  induction k with
  | zero => simp [pow, Term.eval, Term.factor, Term.phase]
  | succ k ih => rw [pow, eval_mul, ih, pow_succ]

end Fourier

end Grothe.LowerAnalytic.HalfTilt.Sector
