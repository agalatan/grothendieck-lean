import Grothe.LowerAnalytic.HalfTiltSectorPanelMoment
import Grothe.LowerAnalytic.HalfTiltSectorAlgebra

/-!
# Integrating the four panel operators against individual harmonics

The operator terms depend on the translation, and the test harmonics
depend on the direction basis. Averaging the reflected cells removes the
sine terms. A response thus only depends on the radial power, frequency
and translation degree, so it can be shared across the matrix entries.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory Complex Finset

abbrev Op := List (ℕ × Term)

def plain (p : Op) : Bool :=
  p.all fun a ↦ decide (a.2.half = 0 ∧ a.2.imag = 0 ∧ a.2.shift < 10)

def fixed (f : Fourier) : Bool := f.all fun v ↦ decide (v.shift = 0)

noncomputable section

def kernel (t : Tree) (p : Op) (w : ℝ) (z : ℂ) : ℂ :=
  (p.map fun a ↦ (t.weight a.1 z : ℂ) * a.2.eval (fun _ ↦ 1) w 1 z).sum

def response (t : Tree) (p : Op) (r : ℕ) (k : ℤ) (j : Fin 10) : ℝ :=
  (p.map fun a ↦ if a.2.shift = j.val then
    (a.2.q : ℝ) * t.moment a.1 (a.2.radial+r) (a.2.freq+k) else 0).sum

def scalar (v : Term) : ℝ := (v.q : ℝ) * Real.sqrt 2 ^ v.half * (I ^ v.imag).re

def action (t : Tree) (p : Op) (f : Fourier) (j : Fin 10) : ℝ :=
  (f.map fun v ↦ scalar v * response t p v.radial v.freq j).sum

def probe (f : Fourier) (z : ℂ) : ℂ := Fourier.eval f (fun _ ↦ 1) 0 1 z

private theorem unit_prod (l : List (Fin 10)) : (l.map (fun _ ↦ (1 : ℝ))).prod = 1 := by
  induction l <;> simp_all

private theorem mono (t : Tree) (i : ℕ) (a v : Term) (w : ℝ)
    (ha : a.half = 0 ∧ a.imag = 0 ∧ a.shift < 10) (hv : v.shift = 0) :
    let F (z : ℂ) := ((t.weight i z : ℂ) * a.eval (fun _ ↦ 1) w 1 z *
      v.eval (fun _ ↦ 1) 0 1 z).re
    Integrable F gaussC ∧ (∫ z, F z ∂gaussC) =
      scalar v * ((a.q : ℝ) * t.moment i (a.radial+v.radial) (a.freq+v.freq)) * w^a.shift := by
  intro F
  let d := a.mul v
  let A := d.factor (fun _ ↦ 1) w 1 * (I^d.imag).re
  let B := d.factor (fun _ ↦ 1) w 1 * (I^d.imag).im
  have he : F = fun z ↦
      A * (t.weight i z * (‖z‖^d.radial * Real.cos (d.freq*z.arg))) -
      B * (t.weight i z * (‖z‖^d.radial * Real.sin (d.freq*z.arg))) := by
    funext z
    have hh : v.eval (fun _ ↦ 1) 0 1 z = v.eval (fun _ ↦ 1) w 1 z := by
      simp only [Term.eval, Term.factor, hv, pow_zero]
    dsimp only [F]
    rw [hh, mul_assoc, ← Term.eval_mul]
    change ((t.weight i z : ℂ) * d.eval (fun _ ↦ 1) w 1 z).re = _
    simp only [Term.eval, Term.phase, ← Complex.ofReal_pow,
      Complex.mul_re, Complex.mul_im, Complex.ofReal_re, Complex.ofReal_im,
      Complex.exp_ofReal_mul_I_re, Complex.exp_ofReal_mul_I_im, A, B]
    ring
  have hc := (t.integrable_cos i d.radial d.freq).const_mul A
  have hs := (t.integrable_sin i d.radial d.freq).const_mul B
  rw [he]
  refine ⟨hc.sub' hs, ?_⟩
  rw [integral_sub hc hs, integral_const_mul, integral_const_mul, Tree.integral_sin_eq_zero,
    Tree.integral_cos, mul_zero, sub_zero]
  simp only [A, d, Rat.cast_mul, Term.factor, Term.mul, scalar, ha.1, ha.2.1, hv,
    unit_prod, one_pow, zero_add]
  ring

private theorem respond (t : Tree) (p : Op) (v : Term) (w : ℝ)
    (hp : plain p = true) (hv : v.shift = 0) :
    let F (z : ℂ) := (kernel t p w z * v.eval (fun _ ↦ 1) 0 1 z).re
    Integrable F gaussC ∧ (∫ z, F z ∂gaussC) =
      ∑ j : Fin 10, scalar v * response t p v.radial v.freq j * w^j.val := by
  induction p with
  | nil => simp [kernel, response]
  | cons a p ih =>
    rw [plain, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hp
    obtain ⟨hi,he⟩ := ih hp.2
    obtain ⟨hj,hf⟩ := mono t a.1 a.2 v w hp.1 hv
    have hk (z : ℂ) : kernel t (a :: p) w z =
        t.weight a.1 z * a.2.eval (fun _ ↦ 1) w 1 z + kernel t p w z := by simp [kernel]
    dsimp only
    simp only [hk, add_mul, Complex.add_re]
    refine ⟨hj.add hi, ?_⟩
    rw [integral_add hj hi, he, hf]
    have hr (j : Fin 10) : response t (a :: p) v.radial v.freq j =
        (if a.2.shift = j.val then (a.2.q : ℝ) * t.moment a.1 (a.2.radial+v.radial)
          (a.2.freq+v.freq) else 0) + response t p v.radial v.freq j := by simp [response]
    simp only [hr, mul_add, add_mul, Finset.sum_add_distrib, add_left_inj]
    let i : Fin 10 := ⟨a.2.shift,hp.1.2.2⟩
    rw [Finset.sum_eq_single i]
    · simp [i]
    · intro b _ hb
      simp [show a.2.shift ≠ b.val from fun heq ↦ hb (Fin.ext heq.symm)]
    · simp

theorem action_integral (t : Tree) (p : Op) (f : Fourier) (w : ℝ)
    (hp : plain p = true) (hf : fixed f = true) :
    let F (z : ℂ) := (kernel t p w z * probe f z).re
    Integrable F gaussC ∧ (∫ z, F z ∂gaussC) = ∑ j : Fin 10, action t p f j * w^j.val := by
  induction f with
  | nil => simp [probe, action]
  | cons v f ih =>
    rw [fixed, List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at hf
    obtain ⟨hi,he⟩ := ih hf.2
    obtain ⟨hj,hv⟩ := respond t p v w hp hf.1
    have hh (z : ℂ) : probe (v :: f) z = v.eval (fun _ ↦ 1) 0 1 z + probe f z := by
      simp [probe]
    dsimp only
    simp only [hh, mul_add, Complex.add_re]
    refine ⟨hj.add hi, ?_⟩
    rw [integral_add hj hi, hv, he, ← Finset.sum_add_distrib]
    simp only [action, List.map_cons, List.sum_cons, add_mul]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
