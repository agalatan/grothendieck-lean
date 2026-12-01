import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S21C000

/-!
# Certified sharp fourth-chaos SOS slab 21 (`s ∈ [330, 636]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab21SLo : ℚ := 330
abbrev sharpSlab21SHi : ℚ := 636

private abbrev Slab21ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab21N000 : SharpSOSTree := .leaf s21c000Box

def sharpSlabTree21 : SharpSOSTree := slab21N000

theorem sharpSlabTree21_valid :
    sharpSlabTree21.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s21c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree21_box_ok :
    checkSharpSOSTreeBox sharpSlabTree21
      sharpSlab21SLo sharpSlab21SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab21_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab21ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 21 (`s ∈ [330, 636]`). -/
theorem chaos4_slab21_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab21SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab21SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree21_box_ok
    (slab21_allBoxes_certified sharpSlabTree21_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
