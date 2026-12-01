import Grothe.Chaos.Fourth.SharpSOSExt
import Grothe.Chaos.Fourth.SharpRows.S15C000
import Grothe.Chaos.Fourth.SharpRows.S15C001
import Grothe.Chaos.Fourth.SharpRows.S15C002
import Grothe.Chaos.Fourth.SharpRows.S15C003
import Grothe.Chaos.Fourth.SharpRows.S15C004
import Grothe.Chaos.Fourth.SharpRows.S15C005
import Grothe.Chaos.Fourth.SharpRows.S15C006
import Grothe.Chaos.Fourth.SharpRows.S15C007
import Grothe.Chaos.Fourth.SharpRows.S15C008
import Grothe.Chaos.Fourth.SharpRows.S15C009
import Grothe.Chaos.Fourth.SharpRows.S15C010
import Grothe.Chaos.Fourth.SharpRows.S15C011
import Grothe.Chaos.Fourth.SharpRows.S15C012
import Grothe.Chaos.Fourth.SharpRows.S15C013
import Grothe.Chaos.Fourth.SharpRows.S15C014
import Grothe.Chaos.Fourth.SharpRows.S15C015
import Grothe.Chaos.Fourth.SharpRows.S15C016
import Grothe.Chaos.Fourth.SharpRows.S15C017
import Grothe.Chaos.Fourth.SharpRows.S15C018

/-!
# Certified sharp fourth-chaos SOS slab 15 (`s ∈ [13, 22]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab15SLo : ℚ := 13
abbrev sharpSlab15SHi : ℚ := 22

private abbrev Slab15ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCellExt c = true

private def slab15N000 : SharpSOSTree := .leaf s15c000Box
private def slab15N001 : SharpSOSTree := .leaf s15c001Box
private def slab15N002 : SharpSOSTree := .leaf s15c002Box
private def slab15N003 : SharpSOSTree :=
  .split .a3 (11 / 8) slab15N001 slab15N002
private theorem slab15P003 : slab15N003.AllBoxes Slab15ValidCell :=
  ⟨s15c001_valid, s15c002_valid⟩
private def slab15N004 : SharpSOSTree := .leaf s15c003Box
private def slab15N005 : SharpSOSTree := .leaf s15c004Box
private def slab15N006 : SharpSOSTree :=
  .split .a1 (7008547 / 5000000) slab15N004 slab15N005
private theorem slab15P006 : slab15N006.AllBoxes Slab15ValidCell :=
  ⟨s15c003_valid, s15c004_valid⟩
private def slab15N007 : SharpSOSTree :=
  .split .a2 (11 / 2) slab15N003 slab15N006
private theorem slab15P007 : slab15N007.AllBoxes Slab15ValidCell :=
  ⟨slab15P003, slab15P006⟩
private def slab15N008 : SharpSOSTree := .leaf s15c005Box
private def slab15N009 : SharpSOSTree := .leaf s15c006Box
private def slab15N010 : SharpSOSTree :=
  .split .a1 (4821047 / 3125000) slab15N008 slab15N009
private theorem slab15P010 : slab15N010.AllBoxes Slab15ValidCell :=
  ⟨s15c005_valid, s15c006_valid⟩
private def slab15N011 : SharpSOSTree := .leaf s15c007Box
private def slab15N012 : SharpSOSTree := .leaf s15c008Box
private def slab15N013 : SharpSOSTree :=
  .split .a1 (14366453 / 10000000) slab15N011 slab15N012
private theorem slab15P013 : slab15N013.AllBoxes Slab15ValidCell :=
  ⟨s15c007_valid, s15c008_valid⟩
private def slab15N014 : SharpSOSTree := .leaf s15c009Box
private def slab15N015 : SharpSOSTree :=
  .split .s (424639423 / 25000000) slab15N013 slab15N014
private theorem slab15P015 : slab15N015.AllBoxes Slab15ValidCell :=
  ⟨slab15P013, s15c009_valid⟩
private def slab15N016 : SharpSOSTree :=
  .split .a2 (11 / 2) slab15N010 slab15N015
private theorem slab15P016 : slab15N016.AllBoxes Slab15ValidCell :=
  ⟨slab15P010, slab15P015⟩
private def slab15N017 : SharpSOSTree :=
  .split .a3 (11 / 4) slab15N007 slab15N016
private theorem slab15P017 : slab15N017.AllBoxes Slab15ValidCell :=
  ⟨slab15P007, slab15P016⟩
private def slab15N018 : SharpSOSTree := .leaf s15c010Box
private def slab15N019 : SharpSOSTree :=
  .split .a1 (12991453 / 5000000) slab15N017 slab15N018
private theorem slab15P019 : slab15N019.AllBoxes Slab15ValidCell :=
  ⟨slab15P017, s15c010_valid⟩
private def slab15N020 : SharpSOSTree :=
  .split .a2 (183333333 / 50000000) slab15N000 slab15N019
private theorem slab15P020 : slab15N020.AllBoxes Slab15ValidCell :=
  ⟨s15c000_valid, slab15P019⟩
private def slab15N021 : SharpSOSTree := .leaf s15c011Box
private def slab15N022 : SharpSOSTree := .leaf s15c012Box
private def slab15N023 : SharpSOSTree :=
  .split .a2 (385737179 / 100000000) slab15N021 slab15N022
private theorem slab15P023 : slab15N023.AllBoxes Slab15ValidCell :=
  ⟨s15c011_valid, s15c012_valid⟩
private def slab15N024 : SharpSOSTree :=
  .split .a3 (11 / 2) slab15N020 slab15N023
private theorem slab15P024 : slab15N024.AllBoxes Slab15ValidCell :=
  ⟨slab15P020, slab15P023⟩
private def slab15N025 : SharpSOSTree := .leaf s15c013Box
private def slab15N026 : SharpSOSTree :=
  .split .a1 (499145299 / 100000000) slab15N024 slab15N025
private theorem slab15P026 : slab15N026.AllBoxes Slab15ValidCell :=
  ⟨slab15P024, s15c013_valid⟩
private def slab15N027 : SharpSOSTree := .leaf s15c014Box
private def slab15N028 : SharpSOSTree := .leaf s15c015Box
private def slab15N029 : SharpSOSTree :=
  .split .a3 (6918239 / 2500000) slab15N027 slab15N028
private theorem slab15P029 : slab15N029.AllBoxes Slab15ValidCell :=
  ⟨s15c014_valid, s15c015_valid⟩
private def slab15N030 : SharpSOSTree := .leaf s15c016Box
private def slab15N031 : SharpSOSTree :=
  .split .a1 (48888889 / 20000000) slab15N029 slab15N030
private theorem slab15P031 : slab15N031.AllBoxes Slab15ValidCell :=
  ⟨slab15P029, s15c016_valid⟩
private def slab15N032 : SharpSOSTree := .leaf s15c017Box
private def slab15N033 : SharpSOSTree :=
  .split .a2 (11) slab15N031 slab15N032
private theorem slab15P033 : slab15N033.AllBoxes Slab15ValidCell :=
  ⟨slab15P031, s15c017_valid⟩
private def slab15N034 : SharpSOSTree := .leaf s15c018Box
private def slab15N035 : SharpSOSTree :=
  .split .a3 (6918239 / 1250000) slab15N033 slab15N034
private theorem slab15P035 : slab15N035.AllBoxes Slab15ValidCell :=
  ⟨slab15P033, s15c018_valid⟩
private def slab15N036 : SharpSOSTree :=
  .split .a2 (733333333 / 100000000) slab15N026 slab15N035
private theorem slab15P036 : slab15N036.AllBoxes Slab15ValidCell :=
  ⟨slab15P026, slab15P035⟩

def sharpSlabTree15 : SharpSOSTree := slab15N036

theorem sharpSlabTree15_valid :
    sharpSlabTree15.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCellExt c = true) :=
  slab15P036

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree15_box_ok :
    checkSharpSOSTreeBox sharpSlabTree15
      sharpSlab15SLo sharpSlab15SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab15_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab15ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 15 (`s ∈ [13, 22]`). -/
theorem chaos4_slab15_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab15SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab15SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree15_box_ok
    (slab15_allBoxes_certified sharpSlabTree15_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
