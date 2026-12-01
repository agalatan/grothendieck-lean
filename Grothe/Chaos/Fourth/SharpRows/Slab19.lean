import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S19C000
import Grothe.Chaos.Fourth.SharpRows.S19C001
import Grothe.Chaos.Fourth.SharpRows.S19C002
import Grothe.Chaos.Fourth.SharpRows.S19C003

/-!
# Certified sharp fourth-chaos SOS slab 19 (`s ∈ [100, 180]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab19SLo : ℚ := 100
abbrev sharpSlab19SHi : ℚ := 180

private abbrev Slab19ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab19N000 : SharpSOSTree := .leaf s19c000Box
private def slab19N001 : SharpSOSTree := .leaf s19c001Box
private def slab19N002 : SharpSOSTree :=
  .split .a2 (3050909091 / 50000000) slab19N000 slab19N001
private theorem slab19P002 : slab19N002.AllBoxes Slab19ValidCell :=
  ⟨s19c000_valid, s19c001_valid⟩
private def slab19N003 : SharpSOSTree := .leaf s19c002Box
private def slab19N004 : SharpSOSTree :=
  .split .a1 (8) slab19N002 slab19N003
private theorem slab19P004 : slab19N004.AllBoxes Slab19ValidCell :=
  ⟨slab19P002, s19c002_valid⟩
private def slab19N005 : SharpSOSTree := .leaf s19c003Box
private def slab19N006 : SharpSOSTree :=
  .split .a1 (16) slab19N004 slab19N005
private theorem slab19P006 : slab19N006.AllBoxes Slab19ValidCell :=
  ⟨slab19P004, s19c003_valid⟩

def sharpSlabTree19 : SharpSOSTree := slab19N006

theorem sharpSlabTree19_valid :
    sharpSlabTree19.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab19P006

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree19_box_ok :
    checkSharpSOSTreeBox sharpSlabTree19
      sharpSlab19SLo sharpSlab19SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab19_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab19ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 19 (`s ∈ [100, 180]`). -/
theorem chaos4_slab19_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab19SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab19SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree19_box_ok
    (slab19_allBoxes_certified sharpSlabTree19_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
