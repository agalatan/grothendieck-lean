import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S05C000

/-!
# Certified sharp fourth-chaos SOS slab 05 (`s ∈ [1 / 500, 1 / 100]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab05SLo : ℚ := 1 / 500
abbrev sharpSlab05SHi : ℚ := 1 / 100

private abbrev Slab05ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab05N000 : SharpSOSTree := .leaf s05c000Box

def sharpSlabTree05 : SharpSOSTree := slab05N000

theorem sharpSlabTree05_valid :
    sharpSlabTree05.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s05c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree05_box_ok :
    checkSharpSOSTreeBox sharpSlabTree05
      sharpSlab05SLo sharpSlab05SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab05_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab05ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 05 (`s ∈ [1 / 500, 1 / 100]`). -/
theorem chaos4_slab05_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab05SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab05SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree05_box_ok
    (slab05_allBoxes_certified sharpSlabTree05_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
