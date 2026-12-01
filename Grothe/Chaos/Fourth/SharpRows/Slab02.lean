import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S02C000

/-!
# Certified sharp fourth-chaos SOS slab 02 (`s ∈ [3 / 50000, 3 / 20000]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab02SLo : ℚ := 3 / 50000
abbrev sharpSlab02SHi : ℚ := 3 / 20000

private abbrev Slab02ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab02N000 : SharpSOSTree := .leaf s02c000Box

def sharpSlabTree02 : SharpSOSTree := slab02N000

theorem sharpSlabTree02_valid :
    sharpSlabTree02.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s02c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree02_box_ok :
    checkSharpSOSTreeBox sharpSlabTree02
      sharpSlab02SLo sharpSlab02SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab02_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab02ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 02 (`s ∈ [3 / 50000, 3 / 20000]`). -/
theorem chaos4_slab02_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab02SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab02SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree02_box_ok
    (slab02_allBoxes_certified sharpSlabTree02_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
