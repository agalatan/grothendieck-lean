import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S00C000

/-!
# Certified sharp fourth-chaos SOS slab 00 (`s ∈ [3 / 200000, 1 / 40000]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab00SLo : ℚ := 3 / 200000
abbrev sharpSlab00SHi : ℚ := 1 / 40000

private abbrev Slab00ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab00N000 : SharpSOSTree := .leaf s00c000Box

def sharpSlabTree00 : SharpSOSTree := slab00N000

theorem sharpSlabTree00_valid :
    sharpSlabTree00.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  s00c000_valid

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree00_box_ok :
    checkSharpSOSTreeBox sharpSlabTree00
      sharpSlab00SLo sharpSlab00SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab00_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab00ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 00 (`s ∈ [3 / 200000, 1 / 40000]`). -/
theorem chaos4_slab00_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab00SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab00SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree00_box_ok
    (slab00_allBoxes_certified sharpSlabTree00_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
