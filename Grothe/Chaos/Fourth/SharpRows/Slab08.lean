import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S08C000
import Grothe.Chaos.Fourth.SharpRows.S08C001
import Grothe.Chaos.Fourth.SharpRows.S08C002
import Grothe.Chaos.Fourth.SharpRows.S08C003
import Grothe.Chaos.Fourth.SharpRows.S08C004
import Grothe.Chaos.Fourth.SharpRows.S08C005
import Grothe.Chaos.Fourth.SharpRows.S08C006
import Grothe.Chaos.Fourth.SharpRows.S08C007
import Grothe.Chaos.Fourth.SharpRows.S08C008

/-!
# Certified sharp fourth-chaos SOS slab 08 (`s ∈ [1 / 5, 1 / 2]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab08SLo : ℚ := 1 / 5
abbrev sharpSlab08SHi : ℚ := 1 / 2

private abbrev Slab08ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab08N000 : SharpSOSTree := .leaf s08c000Box
private def slab08N001 : SharpSOSTree := .leaf s08c001Box
private def slab08N002 : SharpSOSTree :=
  .split .a1 (5940171 / 100000000) slab08N000 slab08N001
private theorem slab08P002 : slab08N002.AllBoxes Slab08ValidCell :=
  ⟨s08c000_valid, s08c001_valid⟩
private def slab08N003 : SharpSOSTree := .leaf s08c002Box
private def slab08N004 : SharpSOSTree :=
  .split .s (7 / 20) slab08N002 slab08N003
private theorem slab08P004 : slab08N004.AllBoxes Slab08ValidCell :=
  ⟨slab08P002, s08c002_valid⟩
private def slab08N005 : SharpSOSTree := .leaf s08c003Box
private def slab08N006 : SharpSOSTree := .leaf s08c004Box
private def slab08N007 : SharpSOSTree :=
  .split .s (7 / 20) slab08N005 slab08N006
private theorem slab08P007 : slab08N007.AllBoxes Slab08ValidCell :=
  ⟨s08c003_valid, s08c004_valid⟩
private def slab08N008 : SharpSOSTree :=
  .split .a2 (8333333 / 100000000) slab08N004 slab08N007
private theorem slab08P008 : slab08N008.AllBoxes Slab08ValidCell :=
  ⟨slab08P004, slab08P007⟩
private def slab08N009 : SharpSOSTree := .leaf s08c005Box
private def slab08N010 : SharpSOSTree :=
  .split .a1 (11111111 / 100000000) slab08N008 slab08N009
private theorem slab08P010 : slab08N010.AllBoxes Slab08ValidCell :=
  ⟨slab08P008, s08c005_valid⟩
private def slab08N011 : SharpSOSTree := .leaf s08c006Box
private def slab08N012 : SharpSOSTree := .leaf s08c007Box
private def slab08N013 : SharpSOSTree :=
  .split .a3 (1572327 / 12500000) slab08N011 slab08N012
private theorem slab08P013 : slab08N013.AllBoxes Slab08ValidCell :=
  ⟨s08c006_valid, s08c007_valid⟩
private def slab08N014 : SharpSOSTree := .leaf s08c008Box
private def slab08N015 : SharpSOSTree :=
  .split .a2 (1 / 4) slab08N013 slab08N014
private theorem slab08P015 : slab08N015.AllBoxes Slab08ValidCell :=
  ⟨slab08P013, s08c008_valid⟩
private def slab08N016 : SharpSOSTree :=
  .split .a2 (16666667 / 100000000) slab08N010 slab08N015
private theorem slab08P016 : slab08N016.AllBoxes Slab08ValidCell :=
  ⟨slab08P010, slab08P015⟩

def sharpSlabTree08 : SharpSOSTree := slab08N016

theorem sharpSlabTree08_valid :
    sharpSlabTree08.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab08P016

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree08_box_ok :
    checkSharpSOSTreeBox sharpSlabTree08
      sharpSlab08SLo sharpSlab08SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab08_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab08ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 08 (`s ∈ [1 / 5, 1 / 2]`). -/
theorem chaos4_slab08_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab08SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab08SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree08_box_ok
    (slab08_allBoxes_certified sharpSlabTree08_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
