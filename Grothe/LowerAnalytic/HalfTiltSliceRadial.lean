import Grothe.LowerAnalytic.HalfTiltSliceMarginal

/-!
# Derivatives of the radial weights

The weights include a single Jacobian. Every prime denotes differentiation
after the Gaussian factor is inserted, in the squared output coordinate.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Set Real

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

def invSq (P : SliceParam) (t : ℝ) := (P.A t)⁻¹ * (P.A t)⁻¹
def invSq' (P : SliceParam) (t : ℝ) := (-1 - 2*P.b*(P.A t)⁻¹) * P.invSq t * P.jac t
def widthWeight (P : SliceParam) (t : ℝ) := P.invSq t * P.jac t
def widthWeight' (P : SliceParam) (t : ℝ) :=
  (-P.score t - 2*P.b*(P.A t)⁻¹) * P.widthWeight t * P.jac t
def radialWeight (P : SliceParam) (t : ℝ) := t * P.jac t
def radialWeight' (P : SliceParam) (t : ℝ) := (1 - t*P.score t) * P.jac t * P.jac t
def lost (P : SliceParam) (t : ℝ) :=
  P.b*(P.A t)⁻¹ * (P.b*(P.A t)⁻¹) + 3*P.b*(P.B t)⁻¹ * (3*P.b*(P.B t)⁻¹)
def curve (P : SliceParam) (t : ℝ) := (2*P.score t - 1)*P.score t + P.lost t
def curvature (P : SliceParam) (t : ℝ) := P.curve t * P.jac t * P.jac t * P.jac t
def radialWeight'' (P : SliceParam) (t : ℝ) :=
  (1-3*P.score t + t*P.curve t) * P.jac t * P.jac t * P.jac t

open RationalPart

theorem inv_raw (P : SliceParam) : P.RationalPart P.invSq := ia.mul ia
theorem inv'_raw (P : SliceParam) : P.RationalPart P.invSq' :=
  (((scalar _).sub ((scalar _).mul ia)).mul P.inv_raw).mul .jac
theorem width_raw (P : SliceParam) : P.RationalPart P.widthWeight := P.inv_raw.mul .jac
theorem width'_raw (P : SliceParam) : P.RationalPart P.widthWeight' := by
  unfold widthWeight'
  simp_rw [← neg_one_mul (P.score _)]
  exact ((((scalar _).mul P.score_raw).sub ((scalar _).mul ia)).mul P.width_raw).mul .jac
theorem radial_raw (P : SliceParam) : P.RationalPart P.radialWeight := RationalPart.radius.mul .jac
theorem radial'_raw (P : SliceParam) : P.RationalPart P.radialWeight' :=
  (((scalar _).sub (RationalPart.radius.mul P.score_raw)).mul .jac).mul .jac
theorem curve_raw (P : SliceParam) : P.RationalPart P.curve :=
  ((((scalar _).mul P.score_raw).sub (scalar _)).mul P.score_raw).add
    ((((scalar _).mul ia).mul ((scalar _).mul ia)).add (((scalar _).mul ib).mul ((scalar _).mul ib)))
theorem curvature_raw (P : SliceParam) : P.RationalPart P.curvature :=
  ((P.curve_raw.mul .jac).mul .jac).mul .jac
theorem radial''_raw (P : SliceParam) : P.RationalPart P.radialWeight'' :=
  (((((scalar _).sub ((scalar _).mul P.score_raw)).add
    (RationalPart.radius.mul P.curve_raw)).mul .jac).mul .jac).mul .jac

variable {t : ℝ}

theorem Good.inv_deriv (h : P.Good) (ht : 0 ≤ t) :
    HasDerivAt P.invSq (-2*P.b*(P.A t)⁻¹ * P.invSq t) t := by
  have hd := (P.deriv_A t).inv (h.A_pos ht).ne'
  refine (hd.mul hd).congr_deriv ?_
  rw [div_eq_mul_inv, ← inv_pow, invSq, Pi.inv_apply]
  ring

theorem Good.inv_decays (h : P.Good) : P.Decays P.invSq P.invSq' := by
  intro t ht
  refine ⟨_, h.inv_deriv ht, ?_⟩
  unfold invSq'
  ring

theorem Good.width_decays (h : P.Good) : P.Decays P.widthWeight P.widthWeight' := by
  intro t ht
  refine ⟨_, (h.inv_deriv ht).mul (h.jac_deriv ht), ?_⟩
  unfold widthWeight' widthWeight
  ring

theorem Good.score_deriv (h : P.Good) (ht : 0 ≤ t) : HasDerivAt P.score (-P.lost t) t := by
  have ha := ((P.deriv_A t).inv (h.A_pos ht).ne').const_mul (P.b : ℝ)
  have hb := ((P.deriv_B t).inv (h.B_pos ht).ne').const_mul (3*(P.b : ℝ))
  refine ((ha.const_add 1).add hb).congr_deriv ?_
  simp only [lost, div_eq_mul_inv, ← inv_pow]
  ring

theorem Good.slope_decays (h : P.Good) : P.Decays P.slope P.curvature := by
  intro t ht
  have hd := h.jac_deriv ht
  refine ⟨_, (((h.score_deriv ht).neg.mul hd).mul hd), ?_⟩
  simp only [curvature, curve, slope, Pi.neg_apply, Pi.mul_apply]
  ring

theorem Good.radial_decays (h : P.Good) : P.Decays P.radialWeight P.radialWeight' := by
  intro t ht
  refine ⟨_, (hasDerivAt_id' t).mul (h.jac_deriv ht), ?_⟩
  unfold radialWeight' radialWeight
  ring

theorem Good.radial'_decays (h : P.Good) : P.Decays P.radialWeight' P.radialWeight'' := by
  intro t ht
  have hd := h.jac_deriv ht
  have hs := ((hasDerivAt_id' t).mul (h.score_deriv ht)).const_sub 1
  refine ⟨_, (hs.mul hd).mul hd, ?_⟩
  simp only [radialWeight'', curve, radialWeight', Pi.mul_apply]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
