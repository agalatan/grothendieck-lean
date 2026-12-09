import Grothe.LowerAnalytic.HalfTiltSectorPanelShift
import Grothe.LowerAnalytic.HalfTiltSectorPanelAlgebra
import Grothe.LowerAnalytic.HalfTiltSectorPair

/-!
# A shifted cubic majorant for the reflected pair

Projecting the ten tangent fields onto the reference gives a bound for
the scalar argument of the cubic. The odd part can be rescaled in this
argument independently of its coefficient in the field itself. With
unit odd scaling, the same four kernels as for the small panels suffice,
plus a constant and a linear term.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open Grothe.Lower Finset

noncomputable section

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

private theorem projected (X : ℂ) (x : ι → ℝ) (e : ι → ℂ) :
    hre X (expansion x e) = ∑ i, x i * hre X (e i) := by
  simp only [hre, expansion, mul_sum, Complex.re_sum]
  refine sum_congr rfl fun i _ ↦ ?_
  rw [mul_left_comm, Complex.re_ofReal_mul]

theorem projected_bound (X : ℂ) (e : ι → ℂ) (o : κ → ℂ) (x : ι → ℝ) (y : κ → ℝ)
    (hxy : (∑ i, x i^2) + (∑ j, y j^2) = 1) (s q : ℝ) :
    (s*(hre X (expansion x e) + q*hre X (expansion y o)))^2 ≤
      s^2*((∑ i, hre X (e i)^2) + q^2 * ∑ j, hre X (o j)^2) := by
  have hc := sum_mul_sq_le_sq_mul_sq (univ : Finset (ι ⊕ κ)) (Sum.elim x y)
    (Sum.elim (fun i ↦ hre X (e i)) (fun j ↦ q * hre X (o j)))
  simp only [Fintype.sum_sum_type, Sum.elim_inl, Sum.elim_inr, hxy, one_mul] at hc
  rw [mul_pow, projected, projected]
  apply mul_le_mul_of_nonneg_left _ (sq_nonneg s)
  simpa only [mul_pow, mul_sum, mul_left_comm q] using hc

/-- A common test controls both signs. -/
theorem projected_pair (X : ℂ) (e : ι → ℂ) (o : κ → ℂ) (x : ι → ℝ) (y : κ → ℝ)
    (hxy : (∑ i, x i^2) + (∑ j, y j^2) = 1) (s q : ℝ) {V : ℝ}
    (hv : s^2*((∑ i, hre X (e i)^2) + q^2 * ∑ j, hre X (o j)^2) ≤ V) :
    (s*(hre X (expansion x e) + q*hre X (expansion y o)))^2 ≤ V ∧
    (s*(hre X (expansion x e) - q*hre X (expansion y o)))^2 ≤ V := by
  refine ⟨(projected_bound X e o x y hxy s q).trans hv, ?_⟩
  have h := projected_bound X e o x y hxy s (-q)
  rw [neg_mul, ← sub_eq_add_neg, neg_sq] at h
  exact h.trans hv

/-- The factor L is included on both sides to avoid division in the price. -/
def ShiftBound (L g V A B C D : ℝ) : Prop :=
  ∀ c y : ℝ, c^2 ≤ V → L*(2*y) ≤ (1-g*c)*y^2 + L*(A+B*c+C*c^2+D*c^3)

variable {L g V h K A B C D : ℝ}

theorem shiftBound_of_K (hL : 0 < L) (hV : g^2*V < 1)
    (hK : 0 ≤ K) (hk : L*g^4 ≤ K*((1-g^2*V)*(1-g*h)^2)) :
    let A := L+K*V*h^2
    let B := g*A-2*K*V*h
    let C := g*B+K*(V-h^2)
    let D := g*C+2*K*h
    ShiftBound L g V A B C D := by
  intro A B C D c y hc
  have hu := mul_le_mul_of_nonneg_left (shiftPoly_bound hL hc hV hK hk y) hL.le
  rw [mul_add, mul_div_cancel₀ _ hL.ne'] at hu
  exact hu

private theorem sq_add (X d : ℂ) :
    ‖X+d‖^2 = ‖X‖^2 + 2*hre X d + ‖d‖^2 := by
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im, hre_eq]
  ring

private theorem sq_pair (X U W : ℂ) (s : ℝ) :
    ‖X+s*(U+W)‖^2 = ‖X‖^2 + 2*s*(hre X U + hre X W) +
      s^2*(‖U‖^2 + ‖W‖^2 + 2*hre U W) := by
  simp only [Complex.sq_norm, Complex.normSq_apply, Complex.add_re, Complex.add_im,
    Complex.re_ofReal_mul, Complex.im_ofReal_mul, hre_eq]
  ring

private theorem hre_neg (X d : ℂ) : hre X (-d) = -hre X d := by simp [hre]

set_option maxHeartbeats 600000 in
/-- Polynomial in the amplitude, also valid at amplitude zero. -/
theorem shift_pair (hb : ShiftBound L g V A B C D) (X U W : ℂ) (s q : ℝ)
    (hp : (s*(hre X U + q*hre X W))^2 ≤ V)
    (hm : (s*(hre X U - q*hre X W))^2 ≤ V) :
    let E := hre X U
    let F := hre X W
    let m := ‖U‖^2 + ‖W‖^2
    L*(‖X+s*(U+W)‖ + ‖X+s*(U-W)‖) ≤
      ‖X‖^2+L*A + s*(2-g*‖X‖^2+L*B)*E +
      s^2*(m+(L*C-2*g)*E^2+(L*C*q^2-2*g*q)*F^2) +
      s^3*(L*D*(E^3+3*q^2*E*F^2)-g*(E*m+2*q*F*hre U W)) := by
  have h₁ := hb _ ‖X+s*(U+W)‖ hp
  have h₂ := hb _ ‖X+s*(U-W)‖ hm
  rw [sq_pair] at h₁
  rw [sub_eq_add_neg U W, sq_pair, norm_neg, hre_neg, hre_neg, ← sub_eq_add_neg U W] at h₂
  dsimp only
  linarith only [h₁,h₂]

theorem shift_panel (hb : ShiftBound L g V A B C D) (X d : ℂ) (hc : (hre X d)^2 ≤ V) :
    L*(2*‖X+d‖) ≤ ‖X‖^2+L*A + (2-g*‖X‖^2+L*B)*hre X d +
      panelForm 1 (L*C-2*g) (-g) (L*D) X d := by
  have h := hb _ ‖X+d‖ hc
  rw [sq_add] at h
  rw [form_identity]
  linarith only [h]

theorem shift_panel_pair (hb : ShiftBound L g V A B C D) (X d e : ℂ)
    (hd : (hre X d)^2 ≤ V) (he : (hre X e)^2 ≤ V) :
    L*(‖X+d‖+‖X+e‖) ≤ ‖X‖^2+L*A + (2-g*‖X‖^2+L*B)*((hre X d+hre X e)/2) +
      (panelForm 1 (L*C-2*g) (-g) (L*D) X d + panelForm 1 (L*C-2*g) (-g) (L*D) X e)/2 := by
  linarith only [shift_panel hb X d hd, shift_panel hb X e he]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
