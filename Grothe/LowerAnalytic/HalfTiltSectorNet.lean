import Grothe.LowerAnalytic.HalfTiltSectorBernstein
import Grothe.LowerAnalytic.HalfTiltSectorBox
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.FieldSimp

/-!
# Interval polynomials on a rectangle times the direction sphere

An entry contributes a signed midpoint monomial and subtracts an error
times its absolute value. Coefficients need not be independent. Each
of the 49 Bernstein controls has its own reserve and Gram matrices.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SectorSOS

open Finset

structure Window where
  a : ℚ
  b : ℚ
  c : ℚ
  d : ℚ

structure Entry where
  word : Word
  mid : ℚ
  err : ℚ
  shift : ℕ
  amp : ℕ

namespace Entry

noncomputable def lower (t : Entry) (x : Fin 10 → ℝ) : ℝ :=
  t.mid * Word.eval t.word x - t.err * |Word.eval t.word x|

def control (i k : ℕ) (a b : ℚ) : ℚ :=
  ∑ r ∈ range (k+1), ∑ l ∈ range (6-k+1),
    if r+l = i then b^r * a^(k-r) * (k.choose r : ℚ) * ((6-k).choose l : ℚ) else 0

theorem cast_control (i k : ℕ) (a b : ℚ) :
    (control i k a b : ℝ) = Sextic.control 6 k i a b := by
  simp [control, Sextic.control, apply_ite Rat.cast]

def factor (B : Window) (j k : ℕ) (t : Entry) : ℚ :=
  control j t.shift B.a B.b * control k t.amp B.c B.d

def midpoint (B : Window) (j k : ℕ) (t : Entry) : Word × ℚ :=
  (t.word, t.mid * factor B j k t)

def radius (B : Window) (j k : ℕ) (t : Entry) : Word × ℚ :=
  (t.word, |t.err * factor B j k t|)

noncomputable def value (ts : List Entry) (x : Fin 10 → ℝ) (w s : ℝ) : ℝ :=
  (ts.map fun t ↦ t.lower x * w^t.shift * s^t.amp).sum

private theorem enclosure (ts : List Entry) (B : Window) (j k : ℕ) (x : Fin 10 → ℝ) :
    |(ts.map fun t ↦ t.lower x * Sextic.control 6 t.shift j B.a B.b *
      Sextic.control 6 t.amp k B.c B.d).sum - Poly.eval (ts.map (midpoint B j k)) x| ≤
      Poly.eval (ts.map (radius B j k)) (fun i ↦ |x i|) := by
  induction ts with
  | nil => simp
  | cons t ts ih =>
    simp only [List.map_cons, List.sum_cons, Poly.eval_cons, add_sub_add_comm]
    refine (abs_add_le _ _).trans (add_le_add ?_ ih)
    simp only [midpoint, radius, factor, lower, Rat.cast_mul, Rat.cast_abs, cast_control,
      Word.eval_abs]
    rw [show ∀ m e a u v : ℝ, (m*a-e*|a|)*u*v-m*(u*v)*a = -(e*(u*v))*|a|
      from fun _ _ _ _ _ ↦ by ring, abs_mul, abs_neg, abs_abs]

structure Proof where
  reserve : ℚ
  blocks : List GramPiece

def check (ts : List Entry) (B : Window) (g : Fin 7 → Fin 7 → Proof) : Bool :=
  ts.all (fun t ↦ decide (t.shift ≤ 6 ∧ t.amp ≤ 6)) &&
  decide (∀ j k : Fin 7, Poly.checkBox (ts.map (midpoint B j k)) (ts.map (radius B j k))
    (g j k).reserve (g j k).blocks = true)

private theorem param {a b w : ℝ} (h : w ∈ Set.Icc a b) :
    ∃ t : ℝ, 0 ≤ t ∧ t ≤ 1 ∧ (1-t)*a+t*b = w := by
  obtain ⟨hl,hu⟩ := h
  rcases (hl.trans hu).eq_or_lt with he | he
  · exact ⟨0, le_rfl, zero_le_one, by rw [← hl.antisymm (hu.trans_eq he.symm)]; ring⟩
  have hd := sub_pos.mpr he
  exact ⟨(w-a)/(b-a), div_nonneg (sub_nonneg.mpr hl) hd.le,
    (div_le_one hd).mpr (sub_le_sub hu le_rfl), by field_simp; ring⟩

theorem sound (ts : List Entry) (B : Window) (g : Fin 7 → Fin 7 → Proof)
    (h : check ts B g = true) (x : Fin 10 → ℝ) (hx : ∑ i, x i ^ 2 = 1)
    {w s : ℝ} (hw : w ∈ Set.Icc (B.a : ℝ) B.b) (hs : s ∈ Set.Icc (B.c : ℝ) B.d) :
    0 ≤ value ts x w s := by
  simp only [check, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨t,ht,ht',rfl⟩ := param hw
  obtain ⟨u,hu,hu',rfl⟩ := param hs
  rw [value, ← Fin.sum_univ_fun_getElem]
  refine Sextic.rectangle_nonneg univ (fun i : Fin ts.length ↦ ts[i.val].lower x)
    (fun i ↦ ts[i.val].shift) (fun i ↦ ts[i.val].amp)
    (m := 6) (n := 6) (fun i _ ↦ (h.1 _ (List.getElem_mem i.isLt)).1)
    (fun i _ ↦ (h.1 _ (List.getElem_mem i.isLt)).2) ht ht' hu hu' ?_
  intro j hj k hk
  let J : Fin 7 := ⟨j, mem_range.mp hj⟩
  let K : Fin 7 := ⟨k, mem_range.mp hk⟩
  have hc := Poly.soundBox _ _ _ _ (h.2 J K) x hx _ (enclosure ts B j k x)
  rw [← Fin.sum_univ_fun_getElem] at hc
  exact hc

end Entry

end Grothe.LowerAnalytic.HalfTilt.SectorSOS
