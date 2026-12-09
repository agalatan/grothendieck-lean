import Grothe.LowerAnalytic.HalfTiltExp
import Mathlib.Algebra.Order.Floor.Ring
import Mathlib.Data.Rat.Cast.Order

/-!
# Signed rational enclosures for the radial integrands

The endpoints can have different signs. Multiplication checks all four
products. Reciprocals are only used with a known positive lower bound.
The exponential uses the same fixed-point squaring proof as the Rice rule.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

structure SliceBox where
  lo : ℚ
  hi : ℚ

namespace SliceBox

def Has (s : SliceBox) (x : ℝ) : Prop := x ∈ Icc (s.lo : ℝ) s.hi

def pt (a : ℚ) : SliceBox := ⟨a,a⟩

instance : Add SliceBox := ⟨fun s t => ⟨s.lo+t.lo, s.hi+t.hi⟩⟩
instance : Sub SliceBox := ⟨fun s t => ⟨s.lo-t.hi, s.hi-t.lo⟩⟩
instance : Mul SliceBox := ⟨fun s t =>
  ⟨min (min (s.lo*t.lo) (s.lo*t.hi)) (min (s.hi*t.lo) (s.hi*t.hi)),
   max (max (s.lo*t.lo) (s.lo*t.hi)) (max (s.hi*t.lo) (s.hi*t.hi))⟩⟩

def recip (s : SliceBox) : SliceBox := ⟨1 / s.hi, 1 / max (1/2) s.lo⟩

variable {s t : SliceBox} {x y : ℝ}

theorem point (a : ℚ) : (pt a).Has (a : ℝ) := ⟨le_rfl, le_rfl⟩

theorem Has.add (h : s.Has x) (g : t.Has y) : (s+t).Has (x+y) := by
  change x+y ∈ Icc ((s.lo+t.lo : ℚ) : ℝ) ((s.hi+t.hi : ℚ) : ℝ)
  push_cast
  exact ⟨add_le_add h.1 g.1, add_le_add h.2 g.2⟩

theorem Has.sub (h : s.Has x) (g : t.Has y) : (s-t).Has (x-y) := by
  change x-y ∈ Icc ((s.lo-t.hi : ℚ) : ℝ) ((s.hi-t.lo : ℚ) : ℝ)
  push_cast
  exact ⟨sub_le_sub h.1 g.2, sub_le_sub h.2 g.1⟩

private lemma between {l r : ℝ} (h : x ∈ Icc l r) (y : ℝ) :
    min (l*y) (r*y) ≤ x*y ∧ x*y ≤ max (l*y) (r*y) := by
  rcases le_total 0 y with hy | hy
  · exact ⟨min_le_of_left_le (mul_le_mul_of_nonneg_right h.1 hy),
      le_max_of_le_right (mul_le_mul_of_nonneg_right h.2 hy)⟩
  · exact ⟨min_le_of_right_le (mul_le_mul_of_nonpos_right h.2 hy),
      le_max_of_le_left (mul_le_mul_of_nonpos_right h.1 hy)⟩

theorem Has.mul (h : s.Has x) (g : t.Has y) : (s*t).Has (x*y) := by
  have h₀ := between h y
  have h₁ := between g (s.lo : ℝ)
  have h₂ := between g (s.hi : ℝ)
  simp only [mul_comm _ (s.lo : ℝ)] at h₁
  simp only [mul_comm _ (s.hi : ℝ)] at h₂
  change x*y ∈ Icc
    ((min (min (s.lo*t.lo) (s.lo*t.hi)) (min (s.hi*t.lo) (s.hi*t.hi)) : ℚ) : ℝ)
    ((max (max (s.lo*t.lo) (s.lo*t.hi)) (max (s.hi*t.lo) (s.hi*t.hi)) : ℚ) : ℝ)
  push_cast
  exact ⟨(min_le_min h₁.1 h₂.1).trans h₀.1, h₀.2.trans (max_le_max h₁.2 h₂.2)⟩

theorem Has.recip (h : s.Has x) (hx : 1/2 ≤ x) : s.recip.Has (1/x) := by
  simp only [Has, SliceBox.recip, Rat.cast_div, Rat.cast_one, Rat.cast_ofNat, Rat.cast_max]
  exact ⟨one_div_le_one_div_of_le (by linarith) h.2,
    one_div_le_one_div_of_le (by positivity) (max_le hx h.1)⟩

def negExp (x : ℚ) : ℚ := (expNum x.num.toNat x.den : ℚ) / 2^128

theorem negExp_error {a : ℚ} (ha : 0 ≤ a) : |(negExp a : ℝ) - exp (-(a : ℝ))| ≤ 1/10^16 := by
  have hn : 0 ≤ a.num := Rat.num_nonneg.mpr ha
  have he := expNum_error a.num.toNat a.den a.den_pos
  have heq : (a.num.toNat : ℝ) / a.den = (a : ℝ) := by
    rw [← Int.cast_natCast, Int.toNat_of_nonneg hn, Rat.cast_def]
  rw [heq] at he
  simpa only [negExp, Rat.cast_div, Rat.cast_natCast, Rat.cast_pow, Rat.cast_ofNat] using he

def expRange (s : SliceBox) : SliceBox :=
  ⟨negExp s.hi - 1/10^16, negExp s.lo + 1/10^16⟩

theorem Has.expRange (h : s.Has x) (hs : 0 ≤ s.lo) : s.expRange.Has (exp (-x)) := by
  have ht := le_trans h.1 h.2
  have ht' : s.lo ≤ s.hi := by exact_mod_cast ht
  have hu := abs_le.mp (negExp_error hs)
  have hl := abs_le.mp (negExp_error (hs.trans ht'))
  simp only [Has, SliceBox.expRange, Rat.cast_add, Rat.cast_sub, Rat.cast_div, Rat.cast_one,
    Rat.cast_pow, Rat.cast_ofNat, mem_Icc]
  constructor
  · linarith only [hl.2, exp_le_exp.mpr (neg_le_neg h.2)]
  · linarith only [hu.1, exp_le_exp.mpr (neg_le_neg h.1)]

end SliceBox

end Grothe.LowerAnalytic.HalfTilt
