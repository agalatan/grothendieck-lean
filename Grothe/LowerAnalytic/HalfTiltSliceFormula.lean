import Grothe.LowerAnalytic.HalfTiltOrdinate
import Grothe.LowerAnalytic.HalfTiltSliceJet

/-!
# Signed kernel integrands and their rational extensions

All three functions use the same radial inverse. In the first two
probe columns the factor 2 accounts for the two signs of y. The
divided difference is already a half-line integral. This is the
normalization of §4 of the half-tilt calculation, with π absorbed
in both probe columns and in the density derivative.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real SliceBox

structure SliceValues (R : Type) where
  density : R
  first : R
  second : R

namespace SliceParam

/-- Write the rational interval extension and the real formula with
the same operations. The reciprocal is only evaluated on A and B. -/
def formula {R : Type} [Add R] [Mul R] [Sub R] (P : SliceParam) (q : ℚ → R)
    (inv : R → R) (t e j u s : R) : SliceValues R :=
  let a := q P.a
  let b := q P.b
  let A := inv (a + b*t)
  let B₀ := a + q 3*b*t
  let B := inv B₀
  let d := A*B
  let R₀ := B₀*A
  let x := b*A
  let y := q 3*b*B
  let θ := q 1 + x + y
  let m := (q 2*θ - q 1)*θ + x*x + y*y
  let z := a*b*A*A
  let F := e*d*d
  let J := (j + q 2*y*e*q (1/3))*A*A*A*A
  let C := θ + u*d*m
  let L := q 1 + θ*(q 1+R₀)*q (1/2) - z + u*d*(q 3*θ - q 1 + m*q (1/2))
  let M := q 1 + q (3/2)*R₀ + u*d*(q 3*θ - q 1 + (θ+q 2*x)*R₀)
  ⟨q 2*F*θ, q 2*F*(L - t*C) - J*q (1/2),
    q 2*s*F*(M - t*C) - q P.rho*(F*C + J*q (1/2))⟩

noncomputable def values (P : SliceParam) (u t : ℝ) : SliceValues ℝ :=
  P.formula (fun r => (r : ℝ)) (fun r => 1/r) t (exp (-t)) (sliceJet t) u (1/√2)

def sqrtBox : SliceBox := ⟨0.707106,0.707107⟩

def box (P : SliceParam) (u : ℚ) (T : SliceBox) : SliceValues SliceBox :=
  P.formula pt recip T T.expRange T.jetRange (pt u) sqrtBox

theorem sqrtBox_has : sqrtBox.Has (1/√2) := by
  have hs := Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 2)
  have he : (1 / √2)^2 = 1/2 := by rw [div_pow, hs, one_pow]
  have hp : 0 < 1 / √2 := by positivity
  rw [one_div] at he hp
  norm_num [Has, sqrtBox]
  constructor <;> nlinarith only [he, hp]

theorem box_has {P : SliceParam} (h : P.Good) {T : SliceBox} (hT : 0 ≤ T.lo)
    {t : ℝ} (ht : T.Has t) (u : ℚ) :
    (P.box u T).density.Has (P.values u t).density ∧
    (P.box u T).first.Has (P.values u t).first ∧
    (P.box u T).second.Has (P.values u t).second := by
  have ha : (0.54 : ℝ) ≤ P.a := by
    have hl := Rat.cast_le (K := ℝ) |>.mpr h.1
    norm_num at hl ⊢
    exact hl
  have hb := h.b_pos
  have hn : 0 ≤ t := (show (0 : ℝ) ≤ T.lo by exact_mod_cast hT).trans ht.1
  have A := ((point P.a).add ((point P.b).mul ht)).recip
    (by linarith only [ha, mul_nonneg hb.le hn])
  have B₀ := (point P.a).add (((point 3).mul (point P.b)).mul ht)
  have B := B₀.recip (by push_cast; linarith only [ha, mul_nonneg hb.le hn])
  have d := A.mul B
  have R₀ := B₀.mul A
  have x := (point P.b).mul A
  have y := ((point 3).mul (point P.b)).mul B
  have θ := ((point 1).add x).add y
  have m := (((((point 2).mul θ).sub (point 1)).mul θ).add (x.mul x)).add (y.mul y)
  have z := (((point P.a).mul (point P.b)).mul A).mul A
  have e := ht.expRange hT
  have F := (e.mul d).mul d
  have j := ht.jetRange hT
  have J := ((((j.add ((((point 2).mul y).mul e).mul (point (1/3)))).mul A).mul A).mul A).mul A
  have U := (point u).mul d
  have C := θ.add (U.mul m)
  have S := ((point 3).mul θ).sub (point 1)
  have L := (((point 1).add ((θ.mul ((point 1).add R₀)).mul (point (1/2)))).sub z).add
      (U.mul (S.add (m.mul (point (1/2)))))
  have M := ((point 1).add ((point (3/2)).mul R₀)).add
      (U.mul (S.add ((θ.add ((point 2).mul x)).mul R₀)))
  have J₂ := J.mul (point (1/2))
  have N := ht.mul C
  exact ⟨((point 2).mul F).mul θ, (((point 2).mul F).mul (L.sub N)).sub J₂,
    ((((point 2).mul sqrtBox_has).mul F).mul (M.sub N)).sub
      ((point P.rho).mul ((F.mul C).add J₂))⟩

end SliceParam

end Grothe.LowerAnalytic.HalfTilt
