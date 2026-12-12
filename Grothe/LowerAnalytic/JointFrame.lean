-- Grothe/LowerAnalytic/JointFrame.lean
import Grothe.LowerAnalytic.JointTrials

/-!
# The undiscounted row in the Gaussian coordinate frame

The same Y is used in each trial and in both real coordinates. The trial
scale need not equal the norm u of the residual projection.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Real Grothe.Lower Grothe.Lower.Joint
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.Joint

noncomputable section

variable {n : ℕ} {ft gt : (Fin ((n + 1) + (n + 1)) → ℝ) → ℂ}
  (hfm : Measurable ft) (hgm : Measurable gt)
  (hfb : ∀ x, ‖ft x‖ ≤ 1) (hgb : ∀ x, ‖gt x‖ ≤ 1)

def frame (f g : L2G (n+1)) (Y : L2G n) (sh sk : ℝ) : Point where
  t := tOf (n+1) f g
  u := ‖pres hfm hgm hfb hgb‖
  z := (inner ℂ (vL (n+1) 0) (hOf (n+1) f g)).re
  x := (inner ℂ Y (X2e hfm hgm hfb hgb)).re
  y := (inner ℂ Y (X3e hfm hgm hfb hgb)).re
  q := ‖QhOf (n+1) f g‖^2
  p := ‖PkOf (n+1) f g‖^2
  s := ‖QkOf (n+1) f g‖^2
  mass := ‖kOf (n+1) f g‖^2
  sh := sh
  sk := sk

private theorem coupling (a : Trial) {Y : L2G n} (hY : Y ∈ H21 n) (h1 : ‖Y‖ = 1)
    (hu : pres hfm hgm hfb hgb = (‖pres hfm hgm hfb hgb‖ : ℂ) • Y) :
    (inner ℂ (((a.sigma : ℝ) : ℂ) • Y)
      (aXi a.row.b1 a.row.b2 a.row.b3 hfm hgm hfb hgb)).re =
      a.sigma * ((1+(a.row.b1 : ℝ))*‖pres hfm hgm hfb hgb‖ +
        a.row.b2*(inner ℂ Y (X2e hfm hgm hfb hgb)).re +
        a.row.b3*(inner ℂ Y (X3e hfm hgm hfb hgb)).re) := by
  have he (v : L2G n) : inner ℂ Y v = inner ℂ Y ((H21 n).starProjection v) := by
    rw [← Submodule.inner_starProjection_left_eq_right, Submodule.starProjection_eq_self_iff.mpr hY]
  have h0 : (inner ℂ Y (cK hfm hgm hfb hgb 0)).re = ‖pres hfm hgm hfb hgb‖ := by
    rw [he]
    change (inner ℂ Y (pres hfm hgm hfb hgb)).re = _
    conv_lhs => rw [hu, inner_smul_right, Complex.re_ofReal_mul, re_inner_self, h1]
    ring
  rw [aXi, inner_smul_left, Complex.conj_ofReal, inner_add_right, inner_add_right,
    inner_smul_right, inner_smul_right, inner_smul_right, he (cK _ _ _ _ 1),
    he (conjL (cK _ _ _ _ 2))]
  simp only [Complex.re_ofReal_mul, Complex.add_re, h0]

set_option maxHeartbeats 1500000 in
theorem planes (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G (n+1)} (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hfa : ⇑f =ᵐ[stdGaussian ((n+1)+(n+1))] ft)
    (hga : ⇑g =ᵐ[stdGaussian ((n+1)+(n+1))] gt)
    (hP : (H10 (n+1)).starProjection (hOf (n+1) f g) = (tOf (n+1) f g : ℂ) • zeta0 n)
    {Y : L2G n} (hY : Y ∈ H21 n) (h1 : ‖Y‖ = 1)
    (hu : pres hfm hgm hfb hgb = (‖pres hfm hgm hfb hgb‖ : ℂ) • Y) (sh sk : ℝ) :
    PlanesHold (frame hfm hgm hfb hgb f g Y sh sk) := by
  intro a ha
  obtain ⟨hE,hE1,hR,hR1,hR2⟩ := gates ha
  let r := a.row
  let R := rowR a.idx
  let ν := nuHat (47/2000)
  have hF := fibre_integrated r.E R r.ell r.beta r.b1 r.b2 r.b3 ν hfm hgm hfb hgb hE hR
    (((a.sigma : ℝ) : ℂ) • Y)
  have hb := trial_integral ha hcaps hY h1
  have hT : ν * ((∫ x, conj (ft x) * gt x ∂(stdGaussian ((n+1)+(n+1)))).re - 1)
      = -((C : ℝ) * ‖kOf (n+1) f g‖^2) := by
    have h : ∫ x, conj (ft x) * gt x ∂(stdGaussian ((n+1)+(n+1))) = inner ℂ f g := by
      rw [inner_L2]
      exact integral_congr_ae (by filter_upwards [hfa,hga] with x h₁ h₂; rw [h₁,h₂])
    rw [h, re_inner_sub_one (n+1) hf hg]
    norm_num [ν, nuHat, C]
    ring
  have hz : (inner ℂ (zeta0 n) (hOf (n+1) f g)).re = tOf (n+1) f g := by
    have heq : inner ℂ (zeta0 n) ((H10 (n+1)).starProjection (hOf (n+1) f g)) =
        inner ℂ (zeta0 n) (hOf (n+1) f g) := by
      rw [← Submodule.inner_starProjection_left_eq_right,
        Submodule.starProjection_eq_self_iff.2 zeta0_mem]
    rw [← heq, hP, inner_smul_right, Complex.re_ofReal_mul, re_inner_self, norm_zeta0]
    ring
  have hLs : (inner ℂ (((r.ell : ℝ) : ℂ) • zeta0 n + ((r.beta : ℝ) : ℂ) • vL (n+1) 0)
      (hOf (n+1) f g)).re = (∫ y, Lsec r.ell r.beta (ft := ft) (gt := gt) y
        ∂(stdGaussian (n+n))).re := by
    rw [inner_L_split r.ell r.beta (hOf (n+1) f g) (hOf_ae f g hfa hga)]
    rfl
  rw [hT, ← hLs, inner_add_left, inner_smul_left, inner_smul_left, Complex.conj_ofReal,
    Complex.conj_ofReal, Complex.add_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul, hz,
    coupling hfm hgm hfb hgb a hY h1 hu] at hF
  have hK := kside r.E R hE hE1 hR hR1 hR2 (measurable_kt hfm hgm) (norm_kt_le hfb hgb)
    (kOf (n+1) f g) (kOf_ae f g hfa hga)
  have hM := form_lower r.E hE Y (X2e hfm hgm hfb hgb) (X3e hfm hgm hfb hgb) h1
    ‖pres hfm hgm hfb hgb‖
  rw [← hu] at hM
  have hprice := hF.trans hb
  simp only [Point.cost, Trial.plane, Plane.eval, Plane.ofRow, frame, QkOf, PkOf,
    Rat.cast_add, Rat.cast_mul, Rat.cast_one]
  dsimp only [r, R, pres, X2e, X3e, cK] at hM hprice hK ⊢
  linarith only [hM,hprice,hK]

end
end Grothe.LowerAnalytic.Joint
