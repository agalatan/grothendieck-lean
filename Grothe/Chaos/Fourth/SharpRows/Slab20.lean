import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S20C000
import Grothe.Chaos.Fourth.SharpRows.S20C001
import Grothe.Chaos.Fourth.SharpRows.S20C002

/-!
# Certified sharp fourth-chaos SOS slab 20 (`s ∈ [180, 330]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab20SLo : ℚ := 180
abbrev sharpSlab20SHi : ℚ := 330

private abbrev Slab20ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab20N000 : SharpSOSTree := .leaf s20c000Box
private def slab20N001 : SharpSOSTree := .leaf s20c001Box
private def slab20N002 : SharpSOSTree :=
  .split .a2 (1456909091 / 20000000) slab20N000 slab20N001
private theorem slab20P002 : slab20N002.AllBoxes Slab20ValidCell :=
  ⟨s20c000_valid, s20c001_valid⟩
private def slab20N003 : SharpSOSTree := .leaf s20c002Box
private def slab20N004 : SharpSOSTree :=
  .split .s (255) slab20N002 slab20N003
private theorem slab20P004 : slab20N004.AllBoxes Slab20ValidCell :=
  ⟨slab20P002, s20c002_valid⟩

def sharpSlabTree20 : SharpSOSTree := slab20N004

theorem sharpSlabTree20_valid :
    sharpSlabTree20.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab20P004

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree20_box_ok :
    checkSharpSOSTreeBox sharpSlabTree20
      sharpSlab20SLo sharpSlab20SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab20_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab20ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 20 (`s ∈ [180, 330]`). -/
theorem chaos4_slab20_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab20SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab20SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree20_box_ok
    (slab20_allBoxes_certified sharpSlabTree20_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
