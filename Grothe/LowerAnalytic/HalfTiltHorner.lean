import Grothe.Lower.Poly
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul

/-!
# Clearing the denominator of a radial approximation

Use homogeneous Horner evaluation for both a polynomial and its Euler
derivative. The same positive power of the denominator clears both
expressions, so the residual test is an ordinary polynomial sign test.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Grothe.Lower

abbrev Coeff := List ℚ

noncomputable def val (p : Coeff) (x : ℝ) : ℝ := evalL (p.map Rat.cast) x

@[simp] theorem val_nil (x : ℝ) : val [] x = 0 := rfl
@[simp] theorem val_cons (a : ℚ) (p : Coeff) (x : ℝ) :
    val (a :: p) x = a + x * val p x := rfl

@[simp] theorem val_add (p q : Coeff) (x : ℝ) :
    val (addLq p q) x = val p x + val q x := evalL_addLq p q x

@[simp] theorem val_scale (c : ℚ) (p : Coeff) (x : ℝ) :
    val (scaleL c p) x = c * val p x := evalL_scaleL c p x

def mul : Coeff → Coeff → Coeff
  | [], _ => []
  | a :: p, q => addLq (scaleL a q) (0 :: mul p q)

@[simp] theorem val_mul (p q : Coeff) (x : ℝ) :
    val (mul p q) x = val p x * val q x := by
  induction p with
  | nil => simp [mul]
  | cons a p ih => simp only [mul, val_add, val_scale, val_cons, ih, Rat.cast_zero]; ring

noncomputable def slope : Coeff → ℝ → ℝ
  | [], _ => 0
  | _ :: p, x => val p x + x * slope p x

theorem hasDerivAt_val (p : Coeff) (x : ℝ) : HasDerivAt (val p) (slope p x) x := by
  induction p with
  | nil => exact hasDerivAt_const _ _
  | cons a p ih =>
    refine (((hasDerivAt_id' x).mul ih).const_add (a : ℝ)).congr_deriv ?_
    simp only [slope, one_mul]

structure Hom where
  den : Coeff
  num : Coeff
  jet : Coeff

def pull (u d : Coeff) : Coeff → Hom
  | [] => ⟨[1], [], []⟩
  | a :: p =>
    let r := pull u d p
    let D := mul d r.den
    ⟨D, addLq (scaleL a D) (mul u r.num), mul u (addLq r.num r.jet)⟩

theorem pull_spec (u d p : Coeff) (x z : ℝ) (hz : val u x = val d x * z) :
    let r := pull u d p
    val r.den x = val d x ^ p.length ∧
    val r.num x = val r.den x * val p z ∧
    val r.jet x = val r.den x * (z * slope p z) := by
  induction p with
  | nil => simp [pull, slope]
  | cons a p ih =>
    obtain ⟨hd,hp,hj⟩ := ih
    simp only [pull, val_add, val_mul, val_scale, val_cons, slope, List.length_cons, hp, hj,
      hd, hz, pow_succ]
    exact ⟨by ring, by ring, by ring⟩

/-- Bisection permits the same checker to test every interval in the
doubling sequence from two to sixty-four. -/
def positive (p : Coeff) : Bool := posOn p 5 0 64 && taylorNonneg p 64

theorem positive_sound {p : Coeff} (h : positive p = true) {x : ℝ} (hx : 0 ≤ x) :
    0 ≤ val p x := by
  rw [positive, Bool.and_eq_true] at h
  rcases le_total x ((64 : ℚ) : ℝ) with hl | hl
  · exact posOn_sound p 5 0 64 (by decide) h.1 x (by simpa using hx) hl
  · exact taylor_sound p 64 h.2 x hl

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
