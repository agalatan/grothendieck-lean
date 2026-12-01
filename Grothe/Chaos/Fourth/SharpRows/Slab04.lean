import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S04C000
import Grothe.Chaos.Fourth.SharpRows.S04C001
import Grothe.Chaos.Fourth.SharpRows.S04C002

/-!
# Certified sharp fourth-chaos SOS slab 04 (`s ∈ [1 / 2000, 1 / 500]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab04SLo : ℚ := 1 / 2000
abbrev sharpSlab04SHi : ℚ := 1 / 500

private abbrev Slab04ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab04N000 : SharpSOSTree := .leaf s04c000Box
private def slab04N001 : SharpSOSTree := .leaf s04c001Box
private def slab04N002 : SharpSOSTree :=
  .split .a1 (1111111 / 2500000000) slab04N000 slab04N001
private theorem slab04P002 : slab04N002.AllBoxes Slab04ValidCell :=
  ⟨s04c000_valid, s04c001_valid⟩
private def slab04N003 : SharpSOSTree := .leaf s04c002Box
private def slab04N004 : SharpSOSTree :=
  .split .a2 (6666667 / 10000000000) slab04N002 slab04N003
private theorem slab04P004 : slab04N004.AllBoxes Slab04ValidCell :=
  ⟨slab04P002, s04c002_valid⟩

def sharpSlabTree04 : SharpSOSTree := slab04N004

theorem sharpSlabTree04_valid :
    sharpSlabTree04.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab04P004

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree04_box_ok :
    checkSharpSOSTreeBox sharpSlabTree04
      sharpSlab04SLo sharpSlab04SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab04_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab04ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 04 (`s ∈ [1 / 2000, 1 / 500]`). -/
theorem chaos4_slab04_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab04SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab04SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree04_box_ok
    (slab04_allBoxes_certified sharpSlabTree04_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
