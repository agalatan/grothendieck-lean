import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S03C000

/-!
# Certified sharp fourth-chaos SOS slab 03 (`s ∈ [3 / 20000, 1 / 2000]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab03SLo : ℚ := 3 / 20000
abbrev sharpSlab03SHi : ℚ := 1 / 2000

private abbrev Slab03ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab03N000 : SharpSOSTree := .leaf s03c000Box

def sharpSlabTree03 : SharpSOSTree := slab03N000

theorem sharpSlabTree03_valid :
    sharpSlabTree03.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s03c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree03_box_ok :
    checkSharpSOSTreeBox sharpSlabTree03
      sharpSlab03SLo sharpSlab03SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab03_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab03ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 03 (`s ∈ [3 / 20000, 1 / 2000]`). -/
theorem chaos4_slab03_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab03SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab03SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree03_box_ok
    (slab03_allBoxes_certified sharpSlabTree03_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
