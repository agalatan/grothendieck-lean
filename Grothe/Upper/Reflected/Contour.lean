-- Grothe/Upper/Reflected/Contour.lean
import Mathlib.Analysis.Complex.AbsMax
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# An exact disk test for the reflected cubic

On the circle the difference of the endpoint square and the current
square factors through 1 - Re z. This avoids discretizing either arc.
Agent-ID: codex-0ee5, #1346.
-/

set_option warningAsError true

namespace Grothe.Upper.Reflected

noncomputable def cubic (r : ℝ) (t : ℂ) : ℂ := r*t - ((1-r : ℝ) : ℂ)*t^3

def Test (α r ρ : ℝ) : Prop :=
  let a := r*ρ
  let b := (1-r)*ρ^3
  0 < ρ ∧ 0 < α ∧ α ≤ 1 ∧ 0 < b ∧ b < a ∧ a-b < 1 ∧
    4*α*a*b ≤ (1-α)*(a-9*b)

private theorem circle_identity (α a b : ℝ) {z : ℂ} (hz : ‖z‖ = 1) :
    (1-α+α*(a-b))^2 -
      ‖((1-α : ℝ) : ℂ) + α*((a : ℂ)*z - (b : ℂ)*z^3)‖^2 =
    2*α*(1-z.re)*((1-α)*(a-b*(2*z.re+1)^2) - 2*α*a*b*(1+z.re)) := by
  have hn : Complex.normSq z = 1 := by rw [← Complex.sq_norm, hz, one_pow]
  have hi : z.im*z.im = 1-z.re*z.re := by
    rw [Complex.normSq_apply] at hn
    linarith only [hn]
  have h2 : (z^2).re = 2*z.re^2 - 1 := by
    rw [sq, Complex.mul_re, hi]
    ring
  have h3 : (z^3).re = 4*z.re^3 - 3*z.re := by
    rw [pow_succ, Complex.mul_re, h2, sq z, Complex.mul_im]
    linear_combination -2*z.re * hi
  have hs : Complex.normSq ((a : ℂ)*z - (b : ℂ)*z^3) =
      a^2 + b^2 - 2*a*b*(2*z.re^2-1) := by
    rw [show (a : ℂ)*z - (b : ℂ)*z^3 = ((a : ℂ) - (b : ℂ)*z^2)*z by ring,
      map_mul, hn, mul_one, Complex.normSq_sub, Complex.normSq_ofReal, map_mul,
      Complex.normSq_ofReal, map_pow, hn, Complex.re_ofReal_mul, Complex.conj_re,
      Complex.re_ofReal_mul, h2]
    ring
  rw [Complex.sq_norm, Complex.normSq_add, Complex.normSq_ofReal, map_mul,
    Complex.normSq_ofReal, hs, Complex.re_ofReal_mul, Complex.conj_re,
    Complex.re_ofReal_mul, Complex.sub_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul, h3]
  ring

private theorem on_circle {α a b : ℝ} (hα : 0 < α) (hα' : α ≤ 1) (hb : 0 < b)
    (ha : b < a) (hc : 4*α*a*b ≤ (1-α)*(a-9*b)) {z : ℂ} (hz : ‖z‖ = 1) :
    ‖((1-α : ℝ) : ℂ) + α*((a : ℂ)*z - (b : ℂ)*z^3)‖ ≤ 1-α+α*(a-b) := by
  have hx := (Complex.abs_re_le_norm z).trans_eq hz
  obtain ⟨hl,hu⟩ := abs_le.mp hx
  have hpos : 0 < a := hb.trans ha
  have h9 : (2*z.re+1)^2 ≤ 9 := by
    nlinarith only [hl,hu,mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hu)]
  have he : 0 ≤ (1-α)*(a-b*(2*z.re+1)^2) - 2*α*a*b*(1+z.re) := by
    linarith only [hc, mul_le_mul_of_nonneg_left h9 (mul_nonneg (sub_nonneg.mpr hα') hb.le),
      mul_le_mul_of_nonneg_left hu (show 0 ≤ α*a*b by positivity)]
  have hsq := mul_nonneg (mul_nonneg (by positivity : 0 ≤ 2*α) (sub_nonneg.mpr hu)) he
  rw [← circle_identity α a b hz] at hsq
  exact le_of_sq_le_sq (sub_nonneg.mp hsq)
    (add_nonneg (sub_nonneg.mpr hα') (mul_nonneg hα.le (sub_nonneg.mpr ha.le)))

/-- Both signs hold on the entire closed disk, with strict slack, including
the boundary. -/
theorem Test.disk {α r ρ : ℝ} (h : Test α r ρ) {t : ℂ} (ht : ‖t‖ ≤ ρ) :
    ‖((1-α : ℝ) : ℂ) + α*cubic r t‖ < 1 ∧
    ‖((1-α : ℝ) : ℂ) - α*cubic r t‖ < 1 := by
  obtain ⟨hρ,hα,hα',hb,ha,hlt,hc⟩ := h
  let f (z : ℂ) := ((1-α : ℝ) : ℂ) + α*cubic r z
  have hd : Differentiable ℂ f := by unfold f cubic; fun_prop
  have hfront : ∀ z ∈ frontier (Metric.ball (0 : ℂ) ρ),
      ‖f z‖ ≤ 1-α+α*(r*ρ-(1-r)*ρ^3) := by
    intro z hz
    have hs := Metric.frontier_ball_subset_sphere hz
    rw [Metric.mem_sphere, dist_zero_right] at hs
    have hn : ‖z / (ρ : ℂ)‖ = 1 := by
      rw [norm_div, hs, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hρ, div_self hρ.ne']
    have hscale : cubic r z = ((r*ρ : ℝ) : ℂ)*(z/ρ) -
        (((1-r)*ρ^3 : ℝ) : ℂ)*(z/ρ)^3 := by
      have hne : (ρ : ℂ) ≠ 0 := by exact_mod_cast hρ.ne'
      unfold cubic
      push_cast
      field_simp
    unfold f
    rw [hscale]
    exact on_circle hα hα' hb ha hc hn
  have hmax {z : ℂ} (hz : ‖z‖ ≤ ρ) : ‖f z‖ < 1 := by
    have hcl : z ∈ closure (Metric.ball (0 : ℂ) ρ) := by
      rwa [closure_ball (0 : ℂ) (ne_of_gt hρ), Metric.mem_closedBall, dist_zero_right]
    refine lt_of_le_of_lt (Complex.norm_le_of_forall_mem_frontier_norm_le Metric.isBounded_ball
      hd.diffContOnCl hfront hcl) ?_
    linarith only [mul_lt_mul_of_pos_left hlt hα]
  refine ⟨hmax ht, ?_⟩
  have hn := hmax (z := -t) (by rwa [norm_neg])
  rw [show f (-t) = ((1-α : ℝ) : ℂ) - α*cubic r t by unfold f cubic; ring] at hn
  exact hn

/-- For a high degree in the first factor the cubic-only estimate
ρ^(3d) loses most of the available decay. Retain the actual two weights. -/
theorem cubic_sharp {r ρ : ℝ} (hr : 0 ≤ r) (hr' : r ≤ 1) {t : ℂ} (ht : ‖t‖ ≤ ρ) :
    ‖cubic r t‖ ≤ r*ρ+(1-r)*ρ^3 := by
  refine (norm_sub_le _ _).trans ?_
  rw [norm_mul, norm_mul, norm_pow, Complex.norm_real, Complex.norm_real, Real.norm_eq_abs,
    Real.norm_eq_abs, abs_of_nonneg hr, abs_of_nonneg (sub_nonneg.mpr hr')]
  exact add_le_add (mul_le_mul_of_nonneg_left ht hr)
    (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (norm_nonneg _) ht 3) (sub_nonneg.mpr hr'))

def SecondRate (r : ℝ) : Prop := r = 928/1000 ∨ r = 929/1000 ∨ r = 930/1000

def small : ℚ := 100200804/100000000
def large : ℚ := 118/100
def growth : ℚ := (999/1000)*large + (1/1000)*large^3

theorem first_test : Test (95/100) (999/1000) small := by norm_num [Test, small]

theorem SecondRate.tests {r : ℝ} (h : SecondRate r) :
    Test (1/2) r small ∧ Test (4/100) r large := by
  rcases h with rfl | rfl | rfl <;> norm_num [Test, small, large]

theorem first_growth {t : ℂ} (ht : ‖t‖ ≤ large) :
    ‖-cubic (999/1000) t‖ ≤ (growth : ℝ) := by
  rw [norm_neg]
  refine (cubic_sharp (r := 999/1000) (by norm_num) (by norm_num) ht).trans ?_
  norm_num [growth,large]

end Grothe.Upper.Reflected
