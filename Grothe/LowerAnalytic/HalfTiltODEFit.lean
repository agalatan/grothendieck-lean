import Grothe.LowerAnalytic.HalfTiltODEModel

/-!
# Certifying the degree-six fits on an entire interval

The residual and the error envelope have the same positive denominator.
The two Bernstein tests compare them after the rational change of
coordinates. The endpoint tests transfer this comparison to every shift
in the desired closed interval.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Grothe.Lower Set Real

structure Fit where
  lo : ℚ
  hi : ℚ
  l : ℚ
  h : ℚ
  P : Coeff
  Q : Coeff
  R : Coeff

private def close (l h : ℚ) (d n p : Coeff) : Bool :=
  let u := pull shiftNum shiftDen p
  let E := scaleL (1/33554432) (mul u.den d)
  let R := addLq (mul u.den n) (scaleL (-1) (mul u.num d))
  posCert (addLq E R) l h && posCert (addLq E (scaleL (-1) R)) l h

private theorem close_sound {l h : ℚ} {d n p : Coeff} {r x : ℝ}
    (hc : close l h d n p = true)
    (hr : r ∈ Ico (0 : ℝ) 1) (hx : r ∈ Icc (l : ℝ) h)
    (hd : 0 < val d r) (hn : val n r = val d r * x) :
    |x - val p (shift r)| ≤ 1/33554432 := by
  let u := pull shiftNum shiftDen p
  let E := scaleL (1/33554432) (mul u.den d)
  let R := addLq (mul u.den n) (scaleL (-1) (mul u.num d))
  change (posCert (addLq E R) l h && posCert (addLq E (scaleL (-1) R)) l h) = true at hc
  rw [Bool.and_eq_true] at hc
  have ha : 0 ≤ val (addLq E R) r := posCert_sound _ _ _ hc.1 r hx.1 hx.2
  have hb : 0 ≤ val (addLq E (scaleL (-1) R)) r := posCert_sound _ _ _ hc.2 r hx.1 hx.2
  have hu : val u.den r = val shiftDen r ^ p.length ∧
      val u.num r = val u.den r * val p (shift r) :=
    ⟨(pull_spec shiftNum shiftDen p r (shift r) (val_shiftNum hr)).1,
     (pull_spec shiftNum shiftDen p r (shift r) (val_shiftNum hr)).2.1⟩
  have hp : 0 < val u.den r := by
    rw [hu.1, val_shiftDen]
    exact pow_pos (shift_pos hr) _
  simp only [E, R, val_add, val_mul, val_scale, hu.2, hn,
    Rat.cast_neg, Rat.cast_div, Rat.cast_one, Rat.cast_ofNat] at ha hb
  rw [abs_le]
  constructor
  · apply le_of_mul_le_mul_left _ (mul_pos hp hd)
    linarith only [ha]
  · apply le_of_mul_le_mul_left _ (mul_pos hp hd)
    linarith only [hb]

def Fit.check (f : Fit) (m : Model) : Bool :=
  decide (0 ≤ f.lo ∧ 0 ≤ f.l ∧ f.l < 1 ∧ 0 ≤ f.h ∧ f.h < 1 ∧
    4*f.l/(1-f.l^2) ≤ f.lo ∧ f.hi ≤ 4*f.h/(1-f.h^2)) &&
  close f.l f.h m.den m.c f.P &&
  close f.l f.h m.den m.a f.Q &&
  close f.l f.h m.den m.bLo f.R &&
  close f.l f.h m.den m.bHi f.R

theorem fit_sound {ρ : ℚ} {p : Axis → Coeff} {f : Fit} {w : ℝ}
    (ha : aligned p = true) (hc : f.check (model ρ p) = true) (hw : w ∈ Icc (f.lo : ℝ) f.hi) :
    let F := fun j ↦ blend (moment j w) (p j) 0
    |2*F .mass + 4*w^2*F .sin - val f.P w| ≤ 1/33554432 ∧
    |2*w*(F .sin-F .cos) - val f.Q w| ≤ 1/33554432 ∧
    |2*w*((ρ : ℝ)*F .sin-√2*F .second) - val f.R w| ≤ 1/33554432 := by
  simp only [Fit.check, Bool.and_eq_true, decide_eq_true_eq] at hc
  obtain ⟨⟨⟨⟨⟨h₀,hl,hl',hh,hh',hu,hv⟩,hp⟩,hq⟩,hr⟩,hs⟩ := hc
  have hw₀ : 0 ≤ w := le_trans (by exact_mod_cast h₀ : (0 : ℝ) ≤ f.lo) hw.1
  have hL : (f.l : ℝ) ∈ Ico (0 : ℝ) 1 := ⟨by exact_mod_cast hl, by exact_mod_cast hl'⟩
  have hH : (f.h : ℝ) ∈ Ico (0 : ℝ) 1 := ⟨by exact_mod_cast hh, by exact_mod_cast hh'⟩
  have hA : shift (f.l : ℝ) ≤ f.lo := by unfold shift; exact_mod_cast hu
  have hB : (f.hi : ℝ) ≤ shift (f.h : ℝ) := by unfold shift; exact_mod_cast hv
  have hI := param_panel hw₀ hL hH hA hB hw
  have hm := param_mem hw₀
  obtain ⟨hd,hc',ha',hb,hb'⟩ := model_spec ρ ha hm
  have h₁ := close_sound hp hm hI hd hc'
  have h₂ := close_sound hq hm hI hd ha'
  have h₃ := interpolate_root (close_sound hr hm hI hd hb) (close_sound hs hm hI hd hb')
  rw [shift_param hw₀] at h₁ h₂ h₃
  exact ⟨h₁,h₂,h₃⟩

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
