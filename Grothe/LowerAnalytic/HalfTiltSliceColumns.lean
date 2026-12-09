import Grothe.LowerAnalytic.HalfTiltSliceRadial
import Grothe.LowerAnalytic.HalfTiltSliceJetPrimitive

/-!
# Identification of the two scalar columns

Here the chain rule is finished pointwise. The Jacobian times the
stretch ratio is A⁻². Its derivative supplies the term involving ab
in the first column. No approximation occurs in these equalities.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

private def stretchRatio (P : SliceParam) (t : ℝ) := P.B t * (P.A t)⁻¹
private def biasTerm (P : SliceParam) (t : ℝ) :=
  (P.a : ℝ) * P.b * (P.A t)⁻¹ * (P.A t)⁻¹

variable {t : ℝ}

private theorem stretch_inv (h : P.Good) (ht : 0 ≤ t) :
    P.invSq t = stretchRatio P t * P.jac t := by
  have hb := (h.B_pos ht).ne'
  simp only [stretchRatio, jac, mul_inv, invSq]
  field_simp

private theorem stretch_deriv (h : P.Good) (ht : 0 ≤ t) :
    P.invSq' t = (2*biasTerm P t - P.score t * stretchRatio P t) * P.jac t * P.jac t := by
  rw [invSq', stretch_inv h ht]
  have ha := (h.A_pos ht).ne'
  have hb := (h.B_pos ht).ne'
  have he : (-1 - 2*P.b*(P.A t)⁻¹) * stretchRatio P t =
      2*biasTerm P t - P.score t * stretchRatio P t := by
    unfold score biasTerm stretchRatio
    field_simp
    unfold A B
    ring
  rw [← he]
  ring

private theorem jet_term (P : SliceParam) (t : ℝ) :
    (sliceJet t + 2 * (3 * P.b * (P.B t)⁻¹) * exp (-t) * (1/3)) *
      (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ = P.divided t := by
  simp only [divided, div_eq_mul_inv, ← inv_pow]
  ring

private theorem product_inv (P : SliceParam) (t : ℝ) :
    (P.A t)⁻¹ * (P.B t)⁻¹ = P.jac t := (mul_inv _ _).symm

private def rawCurve (P : SliceParam) (t : ℝ) :=
  (2*P.score t - 1)*P.score t + P.b*(P.A t)⁻¹ * (P.b*(P.A t)⁻¹) +
    3*P.b*(P.B t)⁻¹ * (3*P.b*(P.B t)⁻¹)

private theorem curve_eq (P : SliceParam) (t : ℝ) : rawCurve P t = P.curve t := by
  rw [rawCurve, curve, lost, add_assoc]

theorem Good.column₁ (h : P.Good) (ht : 0 ≤ t) (u : ℝ) :
    (P.values u t).first =
      (2*(exp (-t) * P.radialWeight' t) - exp (-t) * P.slope t) -
      u * (2*(exp (-t) * P.radialWeight'' t) - exp (-t) * P.curvature t) -
      (exp (-t) * P.invSq' t + P.divided t/2) := by
  dsimp only [values, formula]
  push_cast
  simp only [one_div]
  change 2 * (exp (-t) * ((P.A t)⁻¹ * (P.B t)⁻¹) * ((P.A t)⁻¹ * (P.B t)⁻¹)) *
    (1 + P.score t*(1+stretchRatio P t)*2⁻¹ - biasTerm P t +
      u*((P.A t)⁻¹ * (P.B t)⁻¹)*(3*P.score t - 1 + rawCurve P t*2⁻¹) -
        t*(P.score t + u*((P.A t)⁻¹ * (P.B t)⁻¹)*rawCurve P t)) -
    (sliceJet t + 2 * (3 * P.b * (P.B t)⁻¹) * exp (-t) * 3⁻¹) *
      (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ * 2⁻¹ = _
  have hj := jet_term P t
  rw [one_div] at hj
  rw [hj, curve_eq, product_inv, stretch_deriv h ht, slope, radialWeight', radialWeight'', curvature]
  ring

theorem Good.column₂ (h : P.Good) (ht : 0 ≤ t) (u : ℝ) :
    (P.values u t).second =
      ((2*(exp (-t) * P.radialWeight' t) + 2*(exp (-t) * P.widthWeight t))/√2 +
        P.rho*(exp (-t) * P.slope t)) -
      u * ((2*(exp (-t) * P.radialWeight'' t) + 2*(exp (-t) * P.widthWeight' t))/√2 +
        P.rho*(exp (-t) * P.curvature t)) -
      (-(exp (-t)*P.widthWeight t)/√2 + P.rho*P.divided t/2) := by
  dsimp only [values, formula]
  push_cast
  simp only [one_div]
  change 2 * (√2)⁻¹ * (exp (-t) * ((P.A t)⁻¹ * (P.B t)⁻¹) * ((P.A t)⁻¹ * (P.B t)⁻¹)) *
    (1 + 3/2*stretchRatio P t +
      u*((P.A t)⁻¹ * (P.B t)⁻¹)*(3*P.score t - 1 + (P.score t + 2*(P.b*(P.A t)⁻¹)) *
        stretchRatio P t) - t*(P.score t + u*((P.A t)⁻¹ * (P.B t)⁻¹)*rawCurve P t)) -
    P.rho * (exp (-t) * ((P.A t)⁻¹ * (P.B t)⁻¹) * ((P.A t)⁻¹ * (P.B t)⁻¹) *
      (P.score t + u*((P.A t)⁻¹ * (P.B t)⁻¹)*rawCurve P t) +
    (sliceJet t + 2 * (3 * P.b * (P.B t)⁻¹) * exp (-t) * 3⁻¹) *
      (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ * (P.A t)⁻¹ * 2⁻¹) = _
  have hj := jet_term P t
  rw [one_div] at hj
  rw [hj, curve_eq, product_inv, slope, radialWeight', radialWeight'', curvature, widthWeight',
    widthWeight, stretch_inv h ht]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
