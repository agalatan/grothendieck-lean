import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S17C000
import Grothe.Chaos.Fourth.SharpRows.S17C001
import Grothe.Chaos.Fourth.SharpRows.S17C002
import Grothe.Chaos.Fourth.SharpRows.S17C003
import Grothe.Chaos.Fourth.SharpRows.S17C004

/-!
# Certified sharp fourth-chaos SOS slab 17 (`s ∈ [36, 60]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab17SLo : ℚ := 36
abbrev sharpSlab17SHi : ℚ := 60

private abbrev Slab17ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab17N000 : SharpSOSTree := .leaf s17c000Box
private def slab17N001 : SharpSOSTree := .leaf s17c001Box
private def slab17N002 : SharpSOSTree :=
  .split .a1 (339487179 / 100000000) slab17N000 slab17N001
private theorem slab17P002 : slab17N002.AllBoxes Slab17ValidCell :=
  ⟨s17c000_valid, s17c001_valid⟩
private def slab17N003 : SharpSOSTree := .leaf s17c002Box
private def slab17N004 : SharpSOSTree :=
  .split .a2 (116 / 5) slab17N002 slab17N003
private theorem slab17P004 : slab17N004.AllBoxes Slab17ValidCell :=
  ⟨slab17P002, s17c002_valid⟩
private def slab17N005 : SharpSOSTree := .leaf s17c003Box
private def slab17N006 : SharpSOSTree :=
  .split .a1 (333333333 / 50000000) slab17N004 slab17N005
private theorem slab17P006 : slab17N006.AllBoxes Slab17ValidCell :=
  ⟨slab17P004, s17c003_valid⟩
private def slab17N007 : SharpSOSTree := .leaf s17c004Box
private def slab17N008 : SharpSOSTree :=
  .split .a1 (1333333333 / 100000000) slab17N006 slab17N007
private theorem slab17P008 : slab17N008.AllBoxes Slab17ValidCell :=
  ⟨slab17P006, s17c004_valid⟩

def sharpSlabTree17 : SharpSOSTree := slab17N008

theorem sharpSlabTree17_valid :
    sharpSlabTree17.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab17P008

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree17_box_ok :
    checkSharpSOSTreeBox sharpSlabTree17
      sharpSlab17SLo sharpSlab17SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab17_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab17ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 17 (`s ∈ [36, 60]`). -/
theorem chaos4_slab17_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab17SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab17SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree17_box_ok
    (slab17_allBoxes_certified sharpSlabTree17_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
