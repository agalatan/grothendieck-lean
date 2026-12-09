import Grothe.LowerAnalytic.HalfTiltODEPanels
import Grothe.LowerAnalytic.HalfTiltODELoss

/-!
# Uniform reference estimates for the three rows

The coverage theorem supplies a fit at every shift. The separate error
theorem applies to any member of the row on its entire closed panel.
It therefore allows a single choice of fit on a whole rectangle.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real Set

def Supported (P : SliceParam) : Prop :=
  P = ⟨0.5436152, 0.1346442, 0.5092⟩ ∨
  P = ⟨0.5514887, 0.1395547, 0.5067⟩ ∨
  P = ⟨0.5592, 0.1432, 0.5053⟩

def panels (P : SliceParam) : List Fit :=
  if P.a = 0.5436152 then sixPanels else if P.a = 0.5514887 then sevenPanels else peakPanels

variable {P : SliceParam} {w s u v : ℝ} {f : Fit}

noncomputable def referenceValue (h : P.Good) (w u v : ℝ) : ℝ :=
  let H := fun j ↦ average j w (target h j)
  2*H .mass + 4*w^2*H .sin + u*(2*w*(H .sin-H .cos)) +
    v*(2*w*((P.rho : ℝ)*H .sin-√2*H .second))

private theorem panel_data (hP : Supported P) :
    ∃ d : Data, d.a = P.a ∧ d.b = P.b ∧ d.valid = true ∧ panelsOK d P.rho (panels P) = true := by
  have hd := verified
  have hc := panels_verified
  simp only [Bool.and_eq_true] at hd hc
  rcases hP with rfl | rfl | rfl
  · refine ⟨six,rfl,rfl,hd.1.1,?_⟩
    rw [panels, ite_eq_left rfl]
    exact hc.1.1
  · refine ⟨seven,rfl,rfl,hd.1.2,?_⟩
    rw [panels, ite_eq_right (by decide +kernel), ite_eq_left rfl]
    exact hc.1.2
  · refine ⟨peak,rfl,rfl,hd.2,?_⟩
    rw [panels, ite_eq_right (by decide +kernel), ite_eq_right (by decide +kernel)]
    exact hc.2

theorem panels_total (hP : Supported P) (hw : w ∈ Icc (0 : ℝ) 10) :
    ∃ f ∈ panels P, w ∈ Icc (f.lo : ℝ) f.hi := by
  obtain ⟨d,_,_,_,hc⟩ := panel_data hP
  obtain ⟨_,f,hf,hw',_⟩ := panels_cover hc hw
  exact ⟨f,hf,hw'⟩

theorem panel_error (h : P.Good) (hP : Supported P) (hf : f ∈ panels P)
    (hw : w ∈ Icc (0 : ℝ) 10) (hfw : w ∈ Icc (f.lo : ℝ) f.hi)
    (hs : 0.05 ≤ s) (hu : |u| ≤ 2*s) (hv : |v| ≤ 2*s) :
    |referenceValue h w u v - (val f.P w + u*val f.Q w + v*val f.R w)| ≤ 0.001*s^2 := by
  obtain ⟨d,ha,hb,hd,hc⟩ := panel_data hP
  simp only [panelsOK, Bool.and_eq_true, List.all_eq_true] at hc
  obtain ⟨h₁,h₂,h₃⟩ := fit_sound hc.1.1 (hc.2 f hf) hfw
  have hρ : (P.rho : ℝ) ∈ Icc (0 : ℝ) 1 :=
    ⟨by exact_mod_cast h.2.2.2.2.1, by
      exact_mod_cast (h.2.2.2.2.2.trans (by norm_num : (0.51 : ℚ) ≤ 1))⟩
  have he := target_error h d ha hb hd w
  rw [show (tolerance : ℝ) = 1/134217728 by norm_num [tolerance]] at he
  exact reference_loss (H := fun j ↦ average j w (target h j))
    (F := fun j ↦ blend (moment j w) (d.coeff j) 0) hw hρ hs hu hv he h₁ h₂ h₃

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
