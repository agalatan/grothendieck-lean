import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S14C000
import Grothe.Chaos.Fourth.SharpRows.S14C001
import Grothe.Chaos.Fourth.SharpRows.S14C002
import Grothe.Chaos.Fourth.SharpRows.S14C003
import Grothe.Chaos.Fourth.SharpRows.S14C004
import Grothe.Chaos.Fourth.SharpRows.S14C005
import Grothe.Chaos.Fourth.SharpRows.S14C006
import Grothe.Chaos.Fourth.SharpRows.S14C007
import Grothe.Chaos.Fourth.SharpRows.S14C008
import Grothe.Chaos.Fourth.SharpRows.S14C009
import Grothe.Chaos.Fourth.SharpRows.S14C010
import Grothe.Chaos.Fourth.SharpRows.S14C011
import Grothe.Chaos.Fourth.SharpRows.S14C012
import Grothe.Chaos.Fourth.SharpRows.S14C013
import Grothe.Chaos.Fourth.SharpRows.S14C014
import Grothe.Chaos.Fourth.SharpRows.S14C015
import Grothe.Chaos.Fourth.SharpRows.S14C016
import Grothe.Chaos.Fourth.SharpRows.S14C017
import Grothe.Chaos.Fourth.SharpRows.S14C018
import Grothe.Chaos.Fourth.SharpRows.S14C019
import Grothe.Chaos.Fourth.SharpRows.S14C020
import Grothe.Chaos.Fourth.SharpRows.S14C021

/-!
# Certified sharp fourth-chaos SOS slab 14 (`s ∈ [8, 13]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab14SLo : ℚ := 8
abbrev sharpSlab14SHi : ℚ := 13

private abbrev Slab14ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab14N000 : SharpSOSTree := .leaf s14c000Box
private def slab14N001 : SharpSOSTree := .leaf s14c001Box
private def slab14N002 : SharpSOSTree := .leaf s14c002Box
private def slab14N003 : SharpSOSTree := .leaf s14c003Box
private def slab14N004 : SharpSOSTree :=
  .split .a1 (85683761 / 100000000) slab14N002 slab14N003
private theorem slab14P004 : slab14N004.AllBoxes Slab14ValidCell :=
  ⟨s14c002_valid, s14c003_valid⟩
private def slab14N005 : SharpSOSTree :=
  .split .a2 (162860577 / 50000000) slab14N001 slab14N004
private theorem slab14P005 : slab14N005.AllBoxes Slab14ValidCell :=
  ⟨s14c001_valid, slab14P004⟩
private def slab14N006 : SharpSOSTree := .leaf s14c004Box
private def slab14N007 : SharpSOSTree :=
  .split .s (37 / 4) slab14N005 slab14N006
private theorem slab14P007 : slab14N007.AllBoxes Slab14ValidCell :=
  ⟨slab14P005, s14c004_valid⟩
private def slab14N008 : SharpSOSTree := .leaf s14c005Box
private def slab14N009 : SharpSOSTree := .leaf s14c006Box
private def slab14N010 : SharpSOSTree :=
  .split .a2 (13 / 4) slab14N008 slab14N009
private theorem slab14P010 : slab14N010.AllBoxes Slab14ValidCell :=
  ⟨s14c005_valid, s14c006_valid⟩
private def slab14N011 : SharpSOSTree := .leaf s14c007Box
private def slab14N012 : SharpSOSTree :=
  .split .s (37 / 4) slab14N010 slab14N011
private theorem slab14P012 : slab14N012.AllBoxes Slab14ValidCell :=
  ⟨slab14P010, s14c007_valid⟩
private def slab14N013 : SharpSOSTree :=
  .split .a3 (13 / 8) slab14N007 slab14N012
private theorem slab14P013 : slab14N013.AllBoxes Slab14ValidCell :=
  ⟨slab14P007, slab14P012⟩
private def slab14N014 : SharpSOSTree := .leaf s14c008Box
private def slab14N015 : SharpSOSTree :=
  .split .a1 (77991453 / 50000000) slab14N013 slab14N014
private theorem slab14P015 : slab14N015.AllBoxes Slab14ValidCell :=
  ⟨slab14P013, s14c008_valid⟩
private def slab14N016 : SharpSOSTree :=
  .split .a2 (216666667 / 100000000) slab14N000 slab14N015
private theorem slab14P016 : slab14N016.AllBoxes Slab14ValidCell :=
  ⟨s14c000_valid, slab14P015⟩
private def slab14N017 : SharpSOSTree := .leaf s14c009Box
private def slab14N018 : SharpSOSTree := .leaf s14c010Box
private def slab14N019 : SharpSOSTree := .leaf s14c011Box
private def slab14N020 : SharpSOSTree :=
  .split .a1 (183012821 / 100000000) slab14N018 slab14N019
private theorem slab14P020 : slab14N020.AllBoxes Slab14ValidCell :=
  ⟨s14c010_valid, s14c011_valid⟩
private def slab14N021 : SharpSOSTree :=
  .split .a2 (262980769 / 100000000) slab14N017 slab14N020
private theorem slab14P021 : slab14N021.AllBoxes Slab14ValidCell :=
  ⟨s14c009_valid, slab14P020⟩
private def slab14N022 : SharpSOSTree :=
  .split .s (21 / 2) slab14N016 slab14N021
private theorem slab14P022 : slab14N022.AllBoxes Slab14ValidCell :=
  ⟨slab14P016, slab14P021⟩
private def slab14N023 : SharpSOSTree := .leaf s14c012Box
private def slab14N024 : SharpSOSTree :=
  .split .a3 (13 / 4) slab14N022 slab14N023
private theorem slab14P024 : slab14N024.AllBoxes Slab14ValidCell :=
  ⟨slab14P022, s14c012_valid⟩
private def slab14N025 : SharpSOSTree := .leaf s14c013Box
private def slab14N026 : SharpSOSTree :=
  .split .a1 (296581197 / 100000000) slab14N024 slab14N025
private theorem slab14P026 : slab14N026.AllBoxes Slab14ValidCell :=
  ⟨slab14P024, s14c013_valid⟩
private def slab14N027 : SharpSOSTree := .leaf s14c014Box
private def slab14N028 : SharpSOSTree := .leaf s14c015Box
private def slab14N029 : SharpSOSTree :=
  .split .s (37 / 4) slab14N027 slab14N028
private theorem slab14P029 : slab14N029.AllBoxes Slab14ValidCell :=
  ⟨s14c014_valid, s14c015_valid⟩
private def slab14N030 : SharpSOSTree := .leaf s14c016Box
private def slab14N031 : SharpSOSTree :=
  .split .a3 (40880503 / 25000000) slab14N029 slab14N030
private theorem slab14P031 : slab14N031.AllBoxes Slab14ValidCell :=
  ⟨slab14P029, s14c016_valid⟩
private def slab14N032 : SharpSOSTree := .leaf s14c017Box
private def slab14N033 : SharpSOSTree :=
  .split .a2 (566666667 / 100000000) slab14N031 slab14N032
private theorem slab14P033 : slab14N033.AllBoxes Slab14ValidCell :=
  ⟨slab14P031, s14c017_valid⟩
private def slab14N034 : SharpSOSTree := .leaf s14c018Box
private def slab14N035 : SharpSOSTree := .leaf s14c019Box
private def slab14N036 : SharpSOSTree :=
  .split .a1 (74145299 / 50000000) slab14N034 slab14N035
private theorem slab14P036 : slab14N036.AllBoxes Slab14ValidCell :=
  ⟨s14c018_valid, s14c019_valid⟩
private def slab14N037 : SharpSOSTree := .leaf s14c020Box
private def slab14N038 : SharpSOSTree :=
  .split .a2 (13 / 2) slab14N036 slab14N037
private theorem slab14P038 : slab14N038.AllBoxes Slab14ValidCell :=
  ⟨slab14P036, s14c020_valid⟩
private def slab14N039 : SharpSOSTree :=
  .split .s (21 / 2) slab14N033 slab14N038
private theorem slab14P039 : slab14N039.AllBoxes Slab14ValidCell :=
  ⟨slab14P033, slab14P038⟩
private def slab14N040 : SharpSOSTree := .leaf s14c021Box
private def slab14N041 : SharpSOSTree :=
  .split .a3 (13081761 / 4000000) slab14N039 slab14N040
private theorem slab14P041 : slab14N041.AllBoxes Slab14ValidCell :=
  ⟨slab14P039, s14c021_valid⟩
private def slab14N042 : SharpSOSTree :=
  .split .a2 (433333333 / 100000000) slab14N026 slab14N041
private theorem slab14P042 : slab14N042.AllBoxes Slab14ValidCell :=
  ⟨slab14P026, slab14P041⟩

def sharpSlabTree14 : SharpSOSTree := slab14N042

theorem sharpSlabTree14_valid :
    sharpSlabTree14.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab14P042

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree14_box_ok :
    checkSharpSOSTreeBox sharpSlabTree14
      sharpSlab14SLo sharpSlab14SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab14_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab14ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 14 (`s ∈ [8, 13]`). -/
theorem chaos4_slab14_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab14SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab14SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree14_box_ok
    (slab14_allBoxes_certified sharpSlabTree14_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
