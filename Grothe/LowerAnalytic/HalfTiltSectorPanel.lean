import Grothe.LowerAnalytic.HalfTiltSectorBall

/-!
# Polynomial prices on a sector panel

A single reciprocal parameter controls both perturbations throughout a cell.
A quadratic polynomial in the squared distance bounds the inverse distance
outside a small disk. Inside the disk the missing weight is triangular after
the radial Jacobian has been included.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower Real

noncomputable section

/-- A common squared radius for the three normalized frames. -/
def radiusCap (t : ℝ) : ℝ := 0.356 + 1.351*t + 0.95*t^2 + 0.417*t^3

theorem cap_weight {t a b : ℝ} (ht : 0 ≤ t) (ha : 0.543 ≤ a) (hb : 0.134 ≤ b) :
    exp (-t) * radiusCap t / ((a+b*t)*(a+3*b*t)) ≤ 1.94 := by
  have ha' : 0 < a := by linarith only [ha]
  have hb' : 0 < b := by linarith only [hb]
  have hx : 1 + t + t^2/2 + t^3/6 ≤ exp t := by
    refine le_trans (le_of_eq ?_) (sum_le_exp_of_nonneg ht 4)
    norm_num [Finset.sum_range_succ, Nat.factorial]
  have hu : radiusCap t ≤
      1.94 * ((0.543+0.134*t)*(0.543+3*0.134*t)) * (1+t+t^2/2+t^3/6) := by
    unfold radiusCap
    linarith only [sq_nonneg (t^2-0.25), sq_nonneg (t-1.4), sq_nonneg t, pow_nonneg ht 3,
      pow_nonneg ht 4, pow_nonneg ht 5]
  rw [div_le_iff₀ (by positivity), exp_neg, inv_mul_eq_div, div_le_iff₀ (exp_pos _)]
  refine hu.trans ?_
  gcongr

/-- Interpolate the inverse square root at l² with a double node at m². -/
def panelInv (l m u : ℝ) : ℝ :=
  1/m - (u-m^2)/(2*m^3) + (2*m+l)*(u-m^2)^2/(2*l*m^3*(l+m)^2)

set_option maxHeartbeats 600000 in
theorem panelInv_far {l m r : ℝ} (hl : 0 < l) (hm : l ≤ m) (hr : l ≤ r) :
    1 ≤ r * panelInv l m (r^2) := by
  have hm' := hl.trans_le hm
  have hr' := hl.trans_le hr
  have hh : (r * panelInv l m (r^2) - 1) * (2*l*m^3*(l+m)^2) =
      (r-l)*(r-m)^2 * (2*l^2*m + l^2*r + 4*l*m^2 + 4*l*m*r + l*r^2 +
        2*m^3 + 4*m^2*r + 2*m*r^2) := by
    unfold panelInv
    field_simp
    ring
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_left _ (by positivity : 0 < 2*l*m^3*(l+m)^2)
  rw [hh]
  have hrl := sub_nonneg.mpr hr
  positivity

theorem panelInv_near {l m r : ℝ} (hl : 0 < l) (hm : l ≤ m) (hr : 0 ≤ r) (hr' : r ≤ l) :
    r / l ≤ r * panelInv l m (r^2) := by
  have hm' := hl.trans_le hm
  have hd : 0 ≤ l^2-r^2 := sub_nonneg.mpr (by gcongr)
  have he : 0 ≤ 2*m^2-r^2-l^2 := by
    have hu : l^2 ≤ m^2 := by gcongr
    linarith only [hd, hu]
  have hi : panelInv l m (l^2) ≤ panelInv l m (r^2) := by
    rw [← sub_nonneg, show panelInv l m (r^2) - panelInv l m (l^2) =
      (l^2-r^2)/(2*m^3) + (2*m+l)*(l^2-r^2)*(2*m^2-r^2-l^2)/(2*l*m^3*(l+m)^2) by
        unfold panelInv
        ring]
    positivity
  have h := (panelInv_far hl hm le_rfl).trans (mul_le_mul_of_nonneg_left hi hl.le)
  rw [div_le_iff₀ hl]
  linarith only [mul_le_mul_of_nonneg_left h hr]

/-- Here u is the squared reference norm and V bounds the squared perturbation v. -/
def panelPrice (g u c v V : ℝ) : ℝ :=
  v - (2*g-(u+V)*g^2)*c^2 - g*c*v + (2*g^2-u*g^3)*c^3

theorem panelPrice_gap {g r c v V t f : ℝ} (hf : f = 2*r*t-2*c) (hv : v = f+t^2) :
    panelPrice g (r^2) c v V - f = (1-g*c)*(t-g*c*r)^2 + (g*c)^2*t^2 +
      (g*c)^2*(V-v) := by
  have h := ballPrice_gap (g := g) hf hv
  unfold panelPrice
  unfold ballPrice at h
  linear_combination h

theorem panelPrice_bound {x d : ℂ} {g V : ℝ} (hx : 0 < ‖x‖) (hg : 0 ≤ g)
    (hv : ‖d‖^2 ≤ V) (hc : g*(‖x‖^2+V) ≤ 2) :
    ‖x‖ * excess x d ≤ panelPrice g (‖x‖^2) (hre x d) (‖d‖^2) V := by
  have h₁ : 2*hre x d ≤ ‖x‖^2+V := by
    linarith only [(le_abs_self _).trans (abs_hre_le x d), sq_nonneg (‖x‖-‖d‖), hv]
  have hh : 0 ≤ 1 - g*hre x d := by
    linarith only [(mul_le_mul_of_nonneg_left h₁ hg).trans hc]
  have hd := sub_nonneg.mpr hv
  have hf : ‖x‖ * excess x d = 2*‖x‖*(‖x+d‖-‖x‖)-2*hre x d := by
    rw [mul_comm, excess, sub_mul, mul_assoc, div_mul_cancel₀ _ hx.ne']
    ring
  have he : ‖d‖^2 = ‖x‖ * excess x d + (‖x+d‖-‖x‖)^2 := by
    rw [hf]
    have h : ‖x+d‖^2 = ‖x‖^2 + 2*hre x d + ‖d‖^2 := by
      simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
      ring
    linarith only [h]
  rw [← sub_nonneg, panelPrice_gap hf he]
  positivity

/-- A clipped lower node only charges the missing triangular weight. -/
theorem panel_excess {x d : ℂ} {g V l m δ : ℝ} (hx : 0 < ‖x‖) (hg : 0 ≤ g)
    (hv : ‖d‖^2 ≤ V) (hc : g*(‖x‖^2+V) ≤ 2) (hl : 0 < l) (hm : l ≤ m)
    (hr : l ≤ ‖x‖ ∨ (l = δ ∧ g = 0)) :
    ‖x‖ * max (excess x d -
      panelInv l m (‖x‖^2) * panelPrice g (‖x‖^2) (hre x d) (‖d‖^2) V) 0 ≤
      ‖d‖^2 * max (1-‖x‖/δ) 0 := by
  have hb := panelPrice_bound hx hg hv hc
  have h0 := mul_nonneg (sq_nonneg ‖d‖) (le_max_right (1-‖x‖/δ) 0)
  rw [mul_max_of_nonneg _ _ hx.le, mul_zero, max_le_iff]
  refine ⟨?_, h0⟩
  by_cases ht : l ≤ ‖x‖
  · have hf : 0 ≤ ‖x‖ * excess x d := by
      rw [mul_comm, excess, sub_mul, mul_assoc, div_mul_cancel₀ _ hx.ne']
      have hh := (le_abs_self _).trans (abs_hre_le x (x+d))
      rw [show hre x (x+d) = ‖x‖^2 + hre x d by
        rw [← hre_self, hre, hre, hre, mul_add, Complex.add_re]] at hh
      linarith only [hh]
    have hp := mul_le_mul_of_nonneg_right (panelInv_far hl hm ht) (hf.trans hb)
    linarith only [hp, hb, h0]
  obtain ⟨rfl, rfl⟩ := hr.resolve_left ht
  simp only [panelPrice, zero_mul, zero_pow (by decide : 2 ≠ 0),
    zero_pow (by decide : 3 ≠ 0), mul_zero, sub_zero, add_zero] at hb ⊢
  have hd := mul_le_mul_of_nonneg_right (panelInv_near hl hm hx.le (le_of_not_ge ht))
    (sq_nonneg ‖d‖)
  refine le_trans ?_ (mul_le_mul_of_nonneg_left (le_max_left _ _) (sq_nonneg ‖d‖))
  linarith only [hb, hd]

end

end Grothe.LowerAnalytic.HalfTilt.Sector
