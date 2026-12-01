import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S01C000

/-!
# Certified sharp fourth-chaos SOS slab 01 (`s ∈ [1 / 40000, 3 / 50000]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab01SLo : ℚ := 1 / 40000
abbrev sharpSlab01SHi : ℚ := 3 / 50000

private abbrev Slab01ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab01N000 : SharpSOSTree := .leaf s01c000Box

def sharpSlabTree01 : SharpSOSTree := slab01N000

theorem sharpSlabTree01_valid :
    sharpSlabTree01.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s01c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree01_box_ok :
    checkSharpSOSTreeBox sharpSlabTree01
      sharpSlab01SLo sharpSlab01SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab01_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab01ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 01 (`s ∈ [1 / 40000, 3 / 50000]`). -/
theorem chaos4_slab01_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab01SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab01SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree01_box_ok
    (slab01_allBoxes_certified sharpSlabTree01_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
