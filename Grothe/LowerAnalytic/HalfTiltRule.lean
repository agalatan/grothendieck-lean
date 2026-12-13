import Grothe.LowerAnalytic.HalfTiltDisk
import Grothe.LowerAnalytic.HalfTiltMoments
import Grothe.LowerAnalytic.HalfTiltPanels
import Grothe.LowerAnalytic.HalfTiltShift

/-!
# One-dimensional quadrature for each coordinate of the Rice density

The horizontal panels have width 3/10, the vertical panels 3/5.
The same thirteen nodes suffice on both axes because the corresponding
complex circles each increase the negative exponent by at most one.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Set

noncomputable section

def rule (n : ℕ) (f : ℝ → ℝ) : ℝ := panelMean n node weight f

private lemma point {n : ℕ} (i : Fin n) (t : ℝ) :
    (panelPoint n i 0 : ℂ) + (3 / (n:ℂ)) * (t : ℂ) = (panelPoint n i t : ℂ) := by
  unfold panelPoint
  push_cast
  ring

private lemma radius {n : ℕ} (i : Fin n) {z : ℂ} (hz : z ∈ Metric.sphere (0 : ℂ) 2) :
    ‖(panelPoint n i 0 : ℂ) + (3 / (n:ℂ)) * z - panelPoint n i 0‖ =
      3 / (n:ℝ) * 2 := by
  rw [Metric.mem_sphere, dist_zero_right] at hz
  rw [add_sub_cancel_left, norm_mul, norm_div, hz]
  norm_num

variable {a b v : ℝ}

/-- The parameters needed for the uniform quadrature error. -/
structure Window (a b v : ℝ) : Prop where
  ha : 1/2 ≤ a
  ha' : a ≤ 3/5
  hb : 0 ≤ b
  hb' : b ≤ 3/20
  hv : 0 < v
  hv' : v ≤ 1/10

theorem rule_x (h : Window a b v) {y : ℝ} (hy : y ∈ Icc (0 : ℝ) 6) :
    |(∫ x in (0 : ℝ)..6, densityKernel a b v x y) / 6 -
      rule 20 (fun x => densityKernel a b v x y)| ≤ 133 / 10^16 := by
  refine panelMean_bound (by decide : 0 < 20) node weight
    (by unfold densityKernel; fun_prop) ?_
  intro i
  let x := panelPoint 20 i 0
  have hx : x ∈ Icc (0 : ℝ) 6 := panelPoint_mem i (by norm_num)
  let f := fun z : ℂ => complexKernel a b v (x + (3/((20:ℕ):ℂ))*z) y
  have hd : Differentiable ℂ f := by unfold f complexKernel; fun_prop
  have hb (z : ℂ) (hz : z ∈ Metric.sphere (0 : ℂ) 2) : ‖f z‖ ≤ 780 := by
    refine complexKernel_bound (by linarith [h.ha]) h.ha' h.hb h.hb' h.hv.le h.hv'
      hx.1 hy.1 (X := x+3/10) (Y := y) ?_ ?_ (by linarith [hx.2]) (by linarith [hy.2])
      (shift_x h.ha h.ha' h.hb h.hb' h.hv.le h.hv' hx.1 hx.2 hy.1 hy.2)
    · rw [radius i hz, add_sub_cancel_left]
      norm_num
    · simp
  have H := quadrature15 hd (by norm_num) hb
  have he (t : ℝ) : (f t).re = densityKernel a b v (panelPoint 20 i t) y := by
    unfold f x
    rw [point, complexKernel_real]
  simp only [he] at H
  exact H.trans (by norm_num)

theorem rule_y (h : Window a b v) {x : ℝ} (hx : x ∈ Icc (0 : ℝ) 6) :
    |(∫ y in (0 : ℝ)..6, densityKernel a b v x y) / 6 -
      rule 10 (densityKernel a b v x)| ≤ 133 / 10^16 := by
  refine panelMean_bound (by decide : 0 < 10) node weight
    (by unfold densityKernel; fun_prop) ?_
  intro i
  let y := panelPoint 10 i 0
  have hy : y ∈ Icc (0 : ℝ) 6 := panelPoint_mem i (by norm_num)
  let f := fun z : ℂ => complexKernel a b v x (y + (3/((10:ℕ):ℂ))*z)
  have hd : Differentiable ℂ f := by unfold f complexKernel; fun_prop
  have hb (z : ℂ) (hz : z ∈ Metric.sphere (0 : ℂ) 2) : ‖f z‖ ≤ 780 := by
    refine complexKernel_bound (by linarith [h.ha]) h.ha' h.hb h.hb' h.hv.le h.hv'
      hx.1 hy.1 (X := x) (Y := y+3/5) ?_ ?_ (by linarith [hx.2]) (by linarith [hy.2])
      (shift_y h.ha h.ha' h.hb h.hb' h.hv.le h.hv' hx.1 hx.2 hy.1 hy.2)
    · simp
    · rw [radius i hz, add_sub_cancel_left]
      norm_num
  have H := quadrature15 hd (by norm_num) hb
  have he (t : ℝ) : (f t).re = densityKernel a b v x (panelPoint 10 i t) := by
    unfold f y
    rw [point, complexKernel_real]
  simp only [he] at H
  exact H.trans (by norm_num)

end

end Grothe.LowerAnalytic.HalfTilt
