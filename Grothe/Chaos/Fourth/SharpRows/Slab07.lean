import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S07C000
import Grothe.Chaos.Fourth.SharpRows.S07C001
import Grothe.Chaos.Fourth.SharpRows.S07C002

/-!
# Certified sharp fourth-chaos SOS slab 07 (`s ∈ [1 / 20, 1 / 5]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab07SLo : ℚ := 1 / 20
abbrev sharpSlab07SHi : ℚ := 1 / 5

private abbrev Slab07ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab07N000 : SharpSOSTree := .leaf s07c000Box
private def slab07N001 : SharpSOSTree := .leaf s07c001Box
private def slab07N002 : SharpSOSTree :=
  .split .a1 (1111111 / 25000000) slab07N000 slab07N001
private theorem slab07P002 : slab07N002.AllBoxes Slab07ValidCell :=
  ⟨s07c000_valid, s07c001_valid⟩
private def slab07N003 : SharpSOSTree := .leaf s07c002Box
private def slab07N004 : SharpSOSTree :=
  .split .a2 (6666667 / 100000000) slab07N002 slab07N003
private theorem slab07P004 : slab07N004.AllBoxes Slab07ValidCell :=
  ⟨slab07P002, s07c002_valid⟩

def sharpSlabTree07 : SharpSOSTree := slab07N004

theorem sharpSlabTree07_valid :
    sharpSlabTree07.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab07P004

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree07_box_ok :
    checkSharpSOSTreeBox sharpSlabTree07
      sharpSlab07SLo sharpSlab07SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab07_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab07ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 07 (`s ∈ [1 / 20, 1 / 5]`). -/
theorem chaos4_slab07_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab07SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab07SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree07_box_ok
    (slab07_allBoxes_certified sharpSlabTree07_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
