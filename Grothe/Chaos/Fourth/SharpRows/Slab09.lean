import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S09C000
import Grothe.Chaos.Fourth.SharpRows.S09C001
import Grothe.Chaos.Fourth.SharpRows.S09C002
import Grothe.Chaos.Fourth.SharpRows.S09C003
import Grothe.Chaos.Fourth.SharpRows.S09C004
import Grothe.Chaos.Fourth.SharpRows.S09C005
import Grothe.Chaos.Fourth.SharpRows.S09C006
import Grothe.Chaos.Fourth.SharpRows.S09C007
import Grothe.Chaos.Fourth.SharpRows.S09C008
import Grothe.Chaos.Fourth.SharpRows.S09C009
import Grothe.Chaos.Fourth.SharpRows.S09C010
import Grothe.Chaos.Fourth.SharpRows.S09C011
import Grothe.Chaos.Fourth.SharpRows.S09C012
import Grothe.Chaos.Fourth.SharpRows.S09C013
import Grothe.Chaos.Fourth.SharpRows.S09C014
import Grothe.Chaos.Fourth.SharpRows.S09C015
import Grothe.Chaos.Fourth.SharpRows.S09C016
import Grothe.Chaos.Fourth.SharpRows.S09C017
import Grothe.Chaos.Fourth.SharpRows.S09C018
import Grothe.Chaos.Fourth.SharpRows.S09C019
import Grothe.Chaos.Fourth.SharpRows.S09C020

/-!
# Certified sharp fourth-chaos SOS slab 09 (`s ∈ [1 / 2, 1]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab09SLo : ℚ := 1 / 2
abbrev sharpSlab09SHi : ℚ := 1

private abbrev Slab09ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab09N000 : SharpSOSTree := .leaf s09c000Box
private def slab09N001 : SharpSOSTree := .leaf s09c001Box
private def slab09N002 : SharpSOSTree :=
  .split .a1 (1 / 8) slab09N000 slab09N001
private theorem slab09P002 : slab09N002.AllBoxes Slab09ValidCell :=
  ⟨s09c000_valid, s09c001_valid⟩
private def slab09N003 : SharpSOSTree := .leaf s09c002Box
private def slab09N004 : SharpSOSTree :=
  .split .s (3 / 4) slab09N002 slab09N003
private theorem slab09P004 : slab09N004.AllBoxes Slab09ValidCell :=
  ⟨slab09P002, s09c002_valid⟩
private def slab09N005 : SharpSOSTree := .leaf s09c003Box
private def slab09N006 : SharpSOSTree := .leaf s09c004Box
private def slab09N007 : SharpSOSTree :=
  .split .a2 (24999999 / 100000000) slab09N005 slab09N006
private theorem slab09P007 : slab09N007.AllBoxes Slab09ValidCell :=
  ⟨s09c003_valid, s09c004_valid⟩
private def slab09N008 : SharpSOSTree := .leaf s09c005Box
private def slab09N009 : SharpSOSTree :=
  .split .s (23 / 32) slab09N007 slab09N008
private theorem slab09P009 : slab09N009.AllBoxes Slab09ValidCell :=
  ⟨slab09P007, s09c005_valid⟩
private def slab09N010 : SharpSOSTree := .leaf s09c006Box
private def slab09N011 : SharpSOSTree := .leaf s09c007Box
private def slab09N012 : SharpSOSTree :=
  .split .a1 (8333333 / 50000000) slab09N010 slab09N011
private theorem slab09P012 : slab09N012.AllBoxes Slab09ValidCell :=
  ⟨s09c006_valid, s09c007_valid⟩
private def slab09N013 : SharpSOSTree := .leaf s09c008Box
private def slab09N014 : SharpSOSTree :=
  .split .a3 (1 / 8) slab09N012 slab09N013
private theorem slab09P014 : slab09N014.AllBoxes Slab09ValidCell :=
  ⟨slab09P012, s09c008_valid⟩
private def slab09N015 : SharpSOSTree := .leaf s09c009Box
private def slab09N016 : SharpSOSTree :=
  .split .a2 (24999999 / 100000000) slab09N014 slab09N015
private theorem slab09P016 : slab09N016.AllBoxes Slab09ValidCell :=
  ⟨slab09P014, s09c009_valid⟩
private def slab09N017 : SharpSOSTree := .leaf s09c010Box
private def slab09N018 : SharpSOSTree := .leaf s09c011Box
private def slab09N019 : SharpSOSTree := .leaf s09c012Box
private def slab09N020 : SharpSOSTree :=
  .split .a3 (1 / 8) slab09N018 slab09N019
private theorem slab09P020 : slab09N020.AllBoxes Slab09ValidCell :=
  ⟨s09c011_valid, s09c012_valid⟩
private def slab09N021 : SharpSOSTree :=
  .split .a2 (24999999 / 100000000) slab09N017 slab09N020
private theorem slab09P021 : slab09N021.AllBoxes Slab09ValidCell :=
  ⟨s09c010_valid, slab09P020⟩
private def slab09N022 : SharpSOSTree :=
  .split .s (3 / 4) slab09N016 slab09N021
private theorem slab09P022 : slab09N022.AllBoxes Slab09ValidCell :=
  ⟨slab09P016, slab09P021⟩
private def slab09N023 : SharpSOSTree :=
  .split .a1 (11111111 / 100000000) slab09N009 slab09N022
private theorem slab09P023 : slab09N023.AllBoxes Slab09ValidCell :=
  ⟨slab09P009, slab09P022⟩
private def slab09N024 : SharpSOSTree := .leaf s09c013Box
private def slab09N025 : SharpSOSTree :=
  .split .a3 (1 / 4) slab09N023 slab09N024
private theorem slab09P025 : slab09N025.AllBoxes Slab09ValidCell :=
  ⟨slab09P023, s09c013_valid⟩
private def slab09N026 : SharpSOSTree :=
  .split .a2 (8333333 / 50000000) slab09N004 slab09N025
private theorem slab09P026 : slab09N026.AllBoxes Slab09ValidCell :=
  ⟨slab09P004, slab09P025⟩
private def slab09N027 : SharpSOSTree := .leaf s09c014Box
private def slab09N028 : SharpSOSTree :=
  .split .a1 (11111111 / 50000000) slab09N026 slab09N027
private theorem slab09P028 : slab09N028.AllBoxes Slab09ValidCell :=
  ⟨slab09P026, s09c014_valid⟩
private def slab09N029 : SharpSOSTree := .leaf s09c015Box
private def slab09N030 : SharpSOSTree := .leaf s09c016Box
private def slab09N031 : SharpSOSTree := .leaf s09c017Box
private def slab09N032 : SharpSOSTree :=
  .split .a3 (1572327 / 12500000) slab09N030 slab09N031
private theorem slab09P032 : slab09N032.AllBoxes Slab09ValidCell :=
  ⟨s09c016_valid, s09c017_valid⟩
private def slab09N033 : SharpSOSTree := .leaf s09c018Box
private def slab09N034 : SharpSOSTree :=
  .split .a2 (20833333 / 50000000) slab09N032 slab09N033
private theorem slab09P034 : slab09N034.AllBoxes Slab09ValidCell :=
  ⟨slab09P032, s09c018_valid⟩
private def slab09N035 : SharpSOSTree :=
  .split .a1 (11111111 / 100000000) slab09N029 slab09N034
private theorem slab09P035 : slab09N035.AllBoxes Slab09ValidCell :=
  ⟨s09c015_valid, slab09P034⟩
private def slab09N036 : SharpSOSTree := .leaf s09c019Box
private def slab09N037 : SharpSOSTree :=
  .split .a3 (25157233 / 100000000) slab09N035 slab09N036
private theorem slab09P037 : slab09N037.AllBoxes Slab09ValidCell :=
  ⟨slab09P035, s09c019_valid⟩
private def slab09N038 : SharpSOSTree := .leaf s09c020Box
private def slab09N039 : SharpSOSTree :=
  .split .a2 (1 / 2) slab09N037 slab09N038
private theorem slab09P039 : slab09N039.AllBoxes Slab09ValidCell :=
  ⟨slab09P037, s09c020_valid⟩
private def slab09N040 : SharpSOSTree :=
  .split .a2 (33333333 / 100000000) slab09N028 slab09N039
private theorem slab09P040 : slab09N040.AllBoxes Slab09ValidCell :=
  ⟨slab09P028, slab09P039⟩

def sharpSlabTree09 : SharpSOSTree := slab09N040

theorem sharpSlabTree09_valid :
    sharpSlabTree09.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab09P040

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree09_box_ok :
    checkSharpSOSTreeBox sharpSlabTree09
      sharpSlab09SLo sharpSlab09SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab09_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab09ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 09 (`s ∈ [1 / 2, 1]`). -/
theorem chaos4_slab09_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab09SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab09SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree09_box_ok
    (slab09_allBoxes_certified sharpSlabTree09_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
