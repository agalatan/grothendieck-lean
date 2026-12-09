import Grothe.LowerAnalytic.HalfTiltSectorPanelResult

/-!
# Scalar moments for the clipped polynomial price

Only four moment operators are needed. Their arguments have degrees two
and three in the perturbation, and they use only powers of the translated
reference and its conjugate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

/-- The four real parts on which the panel operators act. -/
def panelForm (A B C D : ℝ) (x d : ℂ) : ℝ :=
  (A+B*‖x‖^2/2)*‖d‖^2 + B/2*((conj x)^2*d^2).re +
    (C+3*D*‖x‖^2/4)*(conj x*d^2*conj d).re + D/4*((conj x)^3*d^3).re

private theorem form_identity (A B C D : ℝ) (x d : ℂ) :
    panelForm A B C D x d =
      A*‖d‖^2 + B*(hre x d)^2 + C*hre x d*‖d‖^2 + D*(hre x d)^3 := by
  simp only [panelForm, hre_eq, Complex.sq_norm, Complex.normSq_apply]
  simp only [pow_succ, pow_zero, one_mul, Complex.mul_re, Complex.mul_im,
    Complex.conj_re, Complex.conj_im]
  ring

theorem panel_form (L g V : ℝ) (x d : ℂ) :
    L * panelPrice g (‖x‖^2) (hre x d) (‖d‖^2) V =
      panelForm L (L*(-2*g+g^2*(‖x‖^2+V))) (-L*g)
        (L*(2*g^2-‖x‖^2*g^3)) x d := by
  rw [form_identity, panelPrice]
  ring

/-- Coefficients of the clipped inverse distance as a polynomial in u. -/
theorem panelInv_coeff (l m u : ℝ) (hm : 0 < m) :
    let c := (2*m+l)/(2*l*m^3*(l+m)^2)
    panelInv l m u = 3/(2*m)+c*m^4 + (-1/(2*m^3)-2*c*m^2)*u + c*u^2 := by
  have he : 1/m + m^2/(2*m^3) = 3/(2*m) := by
    field_simp
    ring
  dsimp only
  rw [panelInv, ← he]
  ring

/-- The unweighted squared perturbation is enough outside radius six. -/
theorem panel_tail {a : TiltRow} (ha : a ∈ profiles) {w z : ℂ} (hw : ‖w‖ ≤ 10)
    (hz : 6 ≤ ‖z‖) (δ K : ℝ) (d e : ℂ) :
    Priced δ K (translated a w z) d e ((‖d‖^2+‖e‖^2)/2) := by
  have hb : 0.54 ≤ (a.l : ℝ)-2*a.β ∧ 0.134 ≤ (a.β : ℝ) := by
    simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
    rcases ha with rfl | rfl | rfl <;> norm_num [TiltRow.six, TiltRow.seven, TiltRow.peak]
  have hs : 36 ≤ Complex.normSq z := by rw [Complex.normSq_eq_norm_sq]; nlinarith
  have hv : 2 ≤ |(a.l : ℝ)+a.β*(Complex.normSq z-2)| := by
    refine le_trans ?_ (le_abs_self _)
    linarith only [hb.1, mul_le_mul hb.2 hs (by norm_num) (by linarith only [hb.2])]
  have hL : 12 ≤ ‖Lf a.l a.β z‖ := by
    rw [Lf, norm_mul, Complex.norm_real, Real.norm_eq_abs]
    exact (by norm_num : (12 : ℝ) ≤ 6*2).trans (mul_le_mul hz hv (by norm_num) (norm_nonneg _))
  have h := norm_sub_norm_le (Lf a.l a.β z) (-w)
  rw [norm_neg, sub_neg_eq_add] at h
  left
  rw [translated]
  exact ⟨by linarith only [h, hL, hw], by linarith⟩

end

end Grothe.LowerAnalytic.HalfTilt.Sector
