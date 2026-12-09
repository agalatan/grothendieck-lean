import Grothe.LowerAnalytic.HalfTiltSliceFormula
import Mathlib.MeasureTheory.Integral.DominatedConvergence

/-!
# Continuity of the slice integrands, including the origin

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open Real Set

theorem sliceJet_continuous : Continuous sliceJet :=
  intervalIntegral.continuous_parametric_intervalIntegral_of_continuous'
    (f := fun t x : ℝ => x * exp (-(t*x))) (by unfold Function.uncurry; fun_prop) 0 1

namespace SliceParam

variable {P : SliceParam}

theorem Good.continuous_values (h : P.Good) {v : ℝ} (hv : 0 ≤ v) (u : ℝ) :
    Continuous (fun y => (P.values u (h.radius v y)).density) ∧
    Continuous (fun y => (P.values u (h.radius v y)).first) ∧
    Continuous (fun y => (P.values u (h.radius v y)).second) := by
  have q (r : ℚ) : Continuous (fun _ : ℝ => (r : ℝ)) := continuous_const
  have one : Continuous (fun _ : ℝ => (1 : ℝ)) := continuous_const
  have t := h.radius_continuous v
  have ha := h.a_pos
  have hb := h.b_pos
  have A := one.div ((q P.a).add ((q P.b).mul t))
    (fun y => by
      change (P.a : ℝ) + P.b * h.radius v y ≠ 0
      have := h.radius_nonneg hv y
      positivity)
  have B₀ := (q P.a).add (((q 3).mul (q P.b)).mul t)
  have B := one.div B₀ (fun y => by
    change (P.a : ℝ) + ((3 : ℚ) : ℝ) * P.b * h.radius v y ≠ 0
    have := h.radius_nonneg hv y
    positivity)
  have d := A.mul B
  have R₀ := B₀.mul A
  have x := (q P.b).mul A
  have y := ((q 3).mul (q P.b)).mul B
  have θ := ((q 1).add x).add y
  have m := (((((q 2).mul θ).sub (q 1)).mul θ).add (x.mul x)).add (y.mul y)
  have z := (((q P.a).mul (q P.b)).mul A).mul A
  have e := t.neg.rexp
  have F := (e.mul d).mul d
  have j := sliceJet_continuous.comp t
  have J := ((((j.add ((((q 2).mul y).mul e).mul (q (1/3)))).mul A).mul A).mul A).mul A
  have U := (continuous_const (y := u)).mul d
  have C := θ.add (U.mul m)
  have S := ((q 3).mul θ).sub (q 1)
  have L := (((q 1).add ((θ.mul ((q 1).add R₀)).mul (q (1/2)))).sub z).add
      (U.mul (S.add (m.mul (q (1/2)))))
  have M := ((q 1).add ((q (3/2)).mul R₀)).add
      (U.mul (S.add ((θ.add ((q 2).mul x)).mul R₀)))
  have J₂ := J.mul (q (1/2))
  have N := t.mul C
  have hs : Continuous (fun _ : ℝ => 1/√2) := continuous_const
  exact ⟨((q 2).mul F).mul θ, (((q 2).mul F).mul (L.sub N)).sub J₂,
    ((((q 2).mul hs).mul F).mul (M.sub N)).sub
      ((q P.rho).mul ((F.mul C).add J₂))⟩

theorem Good.density_nonneg (h : P.Good) {t : ℝ} (ht : 0 ≤ t) (u : ℝ) :
    0 ≤ (P.values u t).density := by
  have ha := h.a_pos
  have hb := h.b_pos
  dsimp only [values, formula]
  positivity

end SliceParam

end Grothe.LowerAnalytic.HalfTilt
