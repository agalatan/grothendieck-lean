import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S06C000
import Grothe.Chaos.Fourth.SharpRows.S06C001
import Grothe.Chaos.Fourth.SharpRows.S06C002
import Grothe.Chaos.Fourth.SharpRows.S06C003
import Grothe.Chaos.Fourth.SharpRows.S06C004

/-!
# Certified sharp fourth-chaos SOS slab 06 (`s ∈ [1 / 100, 1 / 20]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab06SLo : ℚ := 1 / 100
abbrev sharpSlab06SHi : ℚ := 1 / 20

private abbrev Slab06ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab06N000 : SharpSOSTree := .leaf s06c000Box
private def slab06N001 : SharpSOSTree := .leaf s06c001Box
private def slab06N002 : SharpSOSTree :=
  .split .a2 (416667 / 50000000) slab06N000 slab06N001
private theorem slab06P002 : slab06N002.AllBoxes Slab06ValidCell :=
  ⟨s06c000_valid, s06c001_valid⟩
private def slab06N003 : SharpSOSTree := .leaf s06c002Box
private def slab06N004 : SharpSOSTree :=
  .split .s (3 / 100) slab06N002 slab06N003
private theorem slab06P004 : slab06N004.AllBoxes Slab06ValidCell :=
  ⟨slab06P002, s06c002_valid⟩
private def slab06N005 : SharpSOSTree := .leaf s06c003Box
private def slab06N006 : SharpSOSTree :=
  .split .a1 (1111111 / 100000000) slab06N004 slab06N005
private theorem slab06P006 : slab06N006.AllBoxes Slab06ValidCell :=
  ⟨slab06P004, s06c003_valid⟩
private def slab06N007 : SharpSOSTree := .leaf s06c004Box
private def slab06N008 : SharpSOSTree :=
  .split .a2 (1666667 / 100000000) slab06N006 slab06N007
private theorem slab06P008 : slab06N008.AllBoxes Slab06ValidCell :=
  ⟨slab06P006, s06c004_valid⟩

def sharpSlabTree06 : SharpSOSTree := slab06N008

theorem sharpSlabTree06_valid :
    sharpSlabTree06.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab06P008

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree06_box_ok :
    checkSharpSOSTreeBox sharpSlabTree06
      sharpSlab06SLo sharpSlab06SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab06_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab06ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 06 (`s ∈ [1 / 100, 1 / 20]`). -/
theorem chaos4_slab06_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab06SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab06SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree06_box_ok
    (slab06_allBoxes_certified sharpSlabTree06_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
