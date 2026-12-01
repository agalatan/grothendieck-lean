import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S18C000
import Grothe.Chaos.Fourth.SharpRows.S18C001
import Grothe.Chaos.Fourth.SharpRows.S18C002
import Grothe.Chaos.Fourth.SharpRows.S18C003
import Grothe.Chaos.Fourth.SharpRows.S18C004
import Grothe.Chaos.Fourth.SharpRows.S18C005
import Grothe.Chaos.Fourth.SharpRows.S18C006
import Grothe.Chaos.Fourth.SharpRows.S18C007
import Grothe.Chaos.Fourth.SharpRows.S18C008
import Grothe.Chaos.Fourth.SharpRows.S18C009
import Grothe.Chaos.Fourth.SharpRows.S18C010
import Grothe.Chaos.Fourth.SharpRows.S18C011

/-!
# Certified sharp fourth-chaos SOS slab 18 (`s ∈ [60, 100]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab18SLo : ℚ := 60
abbrev sharpSlab18SHi : ℚ := 100

private abbrev Slab18ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab18N000 : SharpSOSTree := .leaf s18c000Box
private def slab18N001 : SharpSOSTree := .leaf s18c001Box
private def slab18N002 : SharpSOSTree :=
  .split .a2 (1493333333 / 50000000) slab18N000 slab18N001
private theorem slab18P002 : slab18N002.AllBoxes Slab18ValidCell :=
  ⟨s18c000_valid, s18c001_valid⟩
private def slab18N003 : SharpSOSTree := .leaf s18c002Box
private def slab18N004 : SharpSOSTree :=
  .split .s (799 / 10) slab18N002 slab18N003
private theorem slab18P004 : slab18N004.AllBoxes Slab18ValidCell :=
  ⟨slab18P002, s18c002_valid⟩
private def slab18N005 : SharpSOSTree := .leaf s18c003Box
private def slab18N006 : SharpSOSTree := .leaf s18c004Box
private def slab18N007 : SharpSOSTree :=
  .split .a1 (6) slab18N005 slab18N006
private theorem slab18P007 : slab18N007.AllBoxes Slab18ValidCell :=
  ⟨s18c003_valid, s18c004_valid⟩
private def slab18N008 : SharpSOSTree := .leaf s18c005Box
private def slab18N009 : SharpSOSTree :=
  .split .s (1908333333 / 25000000) slab18N007 slab18N008
private theorem slab18P009 : slab18N009.AllBoxes Slab18ValidCell :=
  ⟨slab18P007, s18c005_valid⟩
private def slab18N010 : SharpSOSTree := .leaf s18c006Box
private def slab18N011 : SharpSOSTree := .leaf s18c007Box
private def slab18N012 : SharpSOSTree :=
  .split .a1 (6) slab18N010 slab18N011
private theorem slab18P012 : slab18N012.AllBoxes Slab18ValidCell :=
  ⟨s18c006_valid, s18c007_valid⟩
private def slab18N013 : SharpSOSTree := .leaf s18c008Box
private def slab18N014 : SharpSOSTree :=
  .split .s (80) slab18N012 slab18N013
private theorem slab18P014 : slab18N014.AllBoxes Slab18ValidCell :=
  ⟨slab18P012, s18c008_valid⟩
private def slab18N015 : SharpSOSTree :=
  .split .a2 (1373333333 / 50000000) slab18N009 slab18N014
private theorem slab18P015 : slab18N015.AllBoxes Slab18ValidCell :=
  ⟨slab18P009, slab18P014⟩
private def slab18N016 : SharpSOSTree :=
  .split .a1 (4) slab18N004 slab18N015
private theorem slab18P016 : slab18N016.AllBoxes Slab18ValidCell :=
  ⟨slab18P004, slab18P015⟩
private def slab18N017 : SharpSOSTree := .leaf s18c009Box
private def slab18N018 : SharpSOSTree :=
  .split .a2 (4053333333 / 100000000) slab18N016 slab18N017
private theorem slab18P018 : slab18N018.AllBoxes Slab18ValidCell :=
  ⟨slab18P016, s18c009_valid⟩
private def slab18N019 : SharpSOSTree := .leaf s18c010Box
private def slab18N020 : SharpSOSTree :=
  .split .a1 (8) slab18N018 slab18N019
private theorem slab18P020 : slab18N020.AllBoxes Slab18ValidCell :=
  ⟨slab18P018, s18c010_valid⟩
private def slab18N021 : SharpSOSTree := .leaf s18c011Box
private def slab18N022 : SharpSOSTree :=
  .split .a1 (16) slab18N020 slab18N021
private theorem slab18P022 : slab18N022.AllBoxes Slab18ValidCell :=
  ⟨slab18P020, s18c011_valid⟩

def sharpSlabTree18 : SharpSOSTree := slab18N022

theorem sharpSlabTree18_valid :
    sharpSlabTree18.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab18P022

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree18_box_ok :
    checkSharpSOSTreeBox sharpSlabTree18
      sharpSlab18SLo sharpSlab18SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab18_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab18ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 18 (`s ∈ [60, 100]`). -/
theorem chaos4_slab18_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab18SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab18SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree18_box_ok
    (slab18_allBoxes_certified sharpSlabTree18_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
