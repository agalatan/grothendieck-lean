import Grothe.LowerAnalytic.HalfTiltSectorAlgebra
import Mathlib.Data.List.Sort

/-!
# Collecting terms before taking higher powers

The comparison key can have collisions. The proof uses the permutation
of the terms and checks equality of the complete monomial before adding
coefficients.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

namespace Term

def ordered (t : Term) : Term :=
  {t with word := t.word.mergeSort (fun i j ↦ decide (i ≤ j))}

def mon (t : Term) : Term := {t with q := 1}

def key (t : Term) : ℕ :=
  let fields := ((((t.half * 8 + t.imag) * 32 + t.radial) * 32 +
    (t.freq + 12).toNat) * 8 + t.shift) * 8 + t.amp
  fields * 11^6 + t.word.foldl (fun u i ↦ u * 11 + i.val + 1) 0

def join (t u : Term) : Term := {t with q := t.q + u.q}

@[simp] theorem eval_ordered (t : Term) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    t.ordered.eval x w s z = t.eval x w s z := by
  have he := ((List.mergeSort_perm t.word (fun i j ↦ decide (i ≤ j))).map x).prod_eq
  simp only [eval, factor, ordered, he]

theorem eval_coeff (t : Term) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    t.eval x w s z = (t.q : ℂ) * t.mon.eval x w s z := by
  simp only [eval, factor, mon, Complex.ofReal_mul, Complex.ofReal_ratCast, Rat.cast_one,
    Complex.ofReal_one]
  ring

theorem eval_join {t u : Term} (h : t.mon = u.mon) (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ) :
    (t.join u).eval x w s z = t.eval x w s z + u.eval x w s z := by
  rw [eval_coeff (t.join u), eval_coeff t, eval_coeff u, ← h]
  change ((↑(t.q + u.q) : ℂ) * t.mon.eval x w s z) = _
  rw [Rat.cast_add, add_mul]

end Term

namespace Fourier

def push (t : Term) : Fourier → Fourier
  | [] => [t]
  | u :: p => if t.mon = u.mon then t.join u :: p else t :: u :: p

def collect (p : Fourier) : Fourier :=
  ((p.map Term.ordered).mergeSort (fun t u ↦ decide (t.key ≤ u.key))).foldr push []

def product (p q : Fourier) : Fourier := collect (mul p q)

def square (p : Fourier) : Fourier := product p p

variable (x : Fin 10 → ℝ) (w s : ℝ) (z : ℂ)

theorem eval_push (t : Term) (p : Fourier) :
    eval (push t p) x w s z = t.eval x w s z + eval p x w s z := by
  cases p with
  | nil => simp [push]
  | cons u p =>
    rw [push]
    split_ifs with h
    · rw [eval_cons, Term.eval_join h, eval_cons, add_assoc]
    · rw [eval_cons]

private theorem eval_fold (p : Fourier) :
    eval (p.foldr push []) x w s z = eval p x w s z := by
  induction p with
  | nil => rfl
  | cons t p ih => rw [List.foldr_cons, eval_push, eval_cons, ih]

@[simp] theorem eval_collect (p : Fourier) :
    eval (collect p) x w s z = eval p x w s z := by
  rw [collect, eval_fold]
  have hp := List.mergeSort_perm (p.map Term.ordered) (fun t u ↦ decide (t.key ≤ u.key))
  unfold eval
  rw [(hp.map (fun t ↦ t.eval x w s z)).sum_eq]
  simp only [List.map_map, Function.comp_def, Term.eval_ordered]

@[simp] theorem eval_product (p q : Fourier) :
    eval (product p q) x w s z = eval p x w s z * eval q x w s z := by
  rw [product, eval_collect, eval_mul]

@[simp] theorem eval_square (p : Fourier) :
    eval (square p) x w s z = eval p x w s z ^ 2 := by rw [square, eval_product, sq]

end Fourier

end Grothe.LowerAnalytic.HalfTilt.Sector
