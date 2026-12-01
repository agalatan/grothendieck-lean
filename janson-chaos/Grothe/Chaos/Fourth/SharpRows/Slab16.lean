import Grothe.Chaos.Fourth.SharpSOSSound
import Grothe.Chaos.Fourth.SharpRows.S16C000
import Grothe.Chaos.Fourth.SharpRows.S16C001
import Grothe.Chaos.Fourth.SharpRows.S16C002
import Grothe.Chaos.Fourth.SharpRows.S16C003
import Grothe.Chaos.Fourth.SharpRows.S16C004
import Grothe.Chaos.Fourth.SharpRows.S16C005
import Grothe.Chaos.Fourth.SharpRows.S16C006
import Grothe.Chaos.Fourth.SharpRows.S16C007
import Grothe.Chaos.Fourth.SharpRows.S16C008
import Grothe.Chaos.Fourth.SharpRows.S16C009
import Grothe.Chaos.Fourth.SharpRows.S16C010
import Grothe.Chaos.Fourth.SharpRows.S16C011
import Grothe.Chaos.Fourth.SharpRows.S16C012
import Grothe.Chaos.Fourth.SharpRows.S16C013
import Grothe.Chaos.Fourth.SharpRows.S16C014
import Grothe.Chaos.Fourth.SharpRows.S16C015
import Grothe.Chaos.Fourth.SharpRows.S16C016
import Grothe.Chaos.Fourth.SharpRows.S16C017
import Grothe.Chaos.Fourth.SharpRows.S16C018
import Grothe.Chaos.Fourth.SharpRows.S16C019
import Grothe.Chaos.Fourth.SharpRows.S16C020
import Grothe.Chaos.Fourth.SharpRows.S16C021
import Grothe.Chaos.Fourth.SharpRows.S16C022
import Grothe.Chaos.Fourth.SharpRows.S16C023
import Grothe.Chaos.Fourth.SharpRows.S16C024
import Grothe.Chaos.Fourth.SharpRows.S16C025
import Grothe.Chaos.Fourth.SharpRows.S16C026
import Grothe.Chaos.Fourth.SharpRows.S16C027
import Grothe.Chaos.Fourth.SharpRows.S16C028

/-!
# Certified sharp fourth-chaos SOS slab 16 (`s ∈ [22, 36]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab16SLo : ℚ := 22
abbrev sharpSlab16SHi : ℚ := 36

private abbrev Slab16ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true

private def slab16N000 : SharpSOSTree := .leaf s16c000Box
private def slab16N001 : SharpSOSTree := .leaf s16c001Box
private def slab16N002 : SharpSOSTree := .leaf s16c002Box
private def slab16N003 : SharpSOSTree := .leaf s16c003Box
private def slab16N004 : SharpSOSTree := .leaf s16c004Box
private def slab16N005 : SharpSOSTree :=
  .split .a3 (18449211 / 6250000) slab16N003 slab16N004
private theorem slab16P005 : slab16N005.AllBoxes Slab16ValidCell :=
  ⟨s16c003_valid, s16c004_valid⟩
private def slab16N006 : SharpSOSTree := .leaf s16c005Box
private def slab16N007 : SharpSOSTree := .leaf s16c006Box
private def slab16N008 : SharpSOSTree :=
  .split .a1 (91666667 / 50000000) slab16N006 slab16N007
private theorem slab16P008 : slab16N008.AllBoxes Slab16ValidCell :=
  ⟨s16c005_valid, s16c006_valid⟩
private def slab16N009 : SharpSOSTree := .leaf s16c007Box
private def slab16N010 : SharpSOSTree :=
  .split .a3 (271597633 / 100000000) slab16N008 slab16N009
private theorem slab16P010 : slab16N010.AllBoxes Slab16ValidCell :=
  ⟨slab16P008, s16c007_valid⟩
private def slab16N011 : SharpSOSTree :=
  .split .a2 (1096923077 / 100000000) slab16N005 slab16N010
private theorem slab16P011 : slab16N011.AllBoxes Slab16ValidCell :=
  ⟨slab16P005, slab16P010⟩
private def slab16N012 : SharpSOSTree := .leaf s16c008Box
private def slab16N013 : SharpSOSTree :=
  .split .s (95 / 4) slab16N011 slab16N012
private theorem slab16P013 : slab16N013.AllBoxes Slab16ValidCell :=
  ⟨slab16P011, s16c008_valid⟩
private def slab16N014 : SharpSOSTree :=
  .split .a1 (33974359 / 25000000) slab16N002 slab16N013
private theorem slab16P014 : slab16N014.AllBoxes Slab16ValidCell :=
  ⟨s16c002_valid, slab16P013⟩
private def slab16N015 : SharpSOSTree := .leaf s16c009Box
private def slab16N016 : SharpSOSTree :=
  .split .a3 (271597633 / 50000000) slab16N014 slab16N015
private theorem slab16P016 : slab16N016.AllBoxes Slab16ValidCell :=
  ⟨slab16P014, s16c009_valid⟩
private def slab16N017 : SharpSOSTree :=
  .split .a2 (496923077 / 50000000) slab16N001 slab16N016
private theorem slab16P017 : slab16N017.AllBoxes Slab16ValidCell :=
  ⟨s16c001_valid, slab16P016⟩
private def slab16N018 : SharpSOSTree := .leaf s16c010Box
private def slab16N019 : SharpSOSTree :=
  .split .s (51 / 2) slab16N017 slab16N018
private theorem slab16P019 : slab16N019.AllBoxes Slab16ValidCell :=
  ⟨slab16P017, s16c010_valid⟩
private def slab16N020 : SharpSOSTree := .leaf s16c011Box
private def slab16N021 : SharpSOSTree := .leaf s16c012Box
private def slab16N022 : SharpSOSTree := .leaf s16c013Box
private def slab16N023 : SharpSOSTree :=
  .split .a1 (162820513 / 50000000) slab16N021 slab16N022
private theorem slab16P023 : slab16N023.AllBoxes Slab16ValidCell :=
  ⟨s16c012_valid, s16c013_valid⟩
private def slab16N024 : SharpSOSTree :=
  .split .a2 (496923077 / 50000000) slab16N020 slab16N023
private theorem slab16P024 : slab16N024.AllBoxes Slab16ValidCell :=
  ⟨s16c011_valid, slab16P023⟩
private def slab16N025 : SharpSOSTree := .leaf s16c014Box
private def slab16N026 : SharpSOSTree :=
  .split .s (51 / 2) slab16N024 slab16N025
private theorem slab16P026 : slab16N026.AllBoxes Slab16ValidCell :=
  ⟨slab16P024, s16c014_valid⟩
private def slab16N027 : SharpSOSTree :=
  .split .a1 (230769231 / 100000000) slab16N019 slab16N026
private theorem slab16P027 : slab16N027.AllBoxes Slab16ValidCell :=
  ⟨slab16P019, slab16P026⟩
private def slab16N028 : SharpSOSTree :=
  .split .a2 (787692307 / 100000000) slab16N000 slab16N027
private theorem slab16P028 : slab16N028.AllBoxes Slab16ValidCell :=
  ⟨s16c000_valid, slab16P027⟩
private def slab16N029 : SharpSOSTree := .leaf s16c015Box
private def slab16N030 : SharpSOSTree :=
  .split .s (29) slab16N028 slab16N029
private theorem slab16P030 : slab16N030.AllBoxes Slab16ValidCell :=
  ⟨slab16P028, s16c015_valid⟩
private def slab16N031 : SharpSOSTree := .leaf s16c016Box
private def slab16N032 : SharpSOSTree :=
  .split .a1 (420512821 / 100000000) slab16N030 slab16N031
private theorem slab16P032 : slab16N032.AllBoxes Slab16ValidCell :=
  ⟨slab16P030, s16c016_valid⟩
private def slab16N033 : SharpSOSTree := .leaf s16c017Box
private def slab16N034 : SharpSOSTree := .leaf s16c018Box
private def slab16N035 : SharpSOSTree := .leaf s16c019Box
private def slab16N036 : SharpSOSTree := .leaf s16c020Box
private def slab16N037 : SharpSOSTree :=
  .split .a1 (136111111 / 50000000) slab16N035 slab16N036
private theorem slab16P037 : slab16N037.AllBoxes Slab16ValidCell :=
  ⟨s16c019_valid, s16c020_valid⟩
private def slab16N038 : SharpSOSTree :=
  .split .s (193 / 8) slab16N034 slab16N037
private theorem slab16P038 : slab16N038.AllBoxes Slab16ValidCell :=
  ⟨s16c018_valid, slab16P037⟩
private def slab16N039 : SharpSOSTree := .leaf s16c021Box
private def slab16N040 : SharpSOSTree := .leaf s16c022Box
private def slab16N041 : SharpSOSTree :=
  .split .a1 (3) slab16N039 slab16N040
private theorem slab16P041 : slab16N041.AllBoxes Slab16ValidCell :=
  ⟨s16c021_valid, s16c022_valid⟩
private def slab16N042 : SharpSOSTree := .leaf s16c023Box
private def slab16N043 : SharpSOSTree :=
  .split .a2 (1416666667 / 100000000) slab16N041 slab16N042
private theorem slab16P043 : slab16N043.AllBoxes Slab16ValidCell :=
  ⟨slab16P041, s16c023_valid⟩
private def slab16N044 : SharpSOSTree :=
  .split .s (103 / 4) slab16N038 slab16N043
private theorem slab16P044 : slab16N044.AllBoxes Slab16ValidCell :=
  ⟨slab16P038, slab16P043⟩
private def slab16N045 : SharpSOSTree :=
  .split .a1 (2) slab16N033 slab16N044
private theorem slab16P045 : slab16N045.AllBoxes Slab16ValidCell :=
  ⟨s16c017_valid, slab16P044⟩
private def slab16N046 : SharpSOSTree := .leaf s16c024Box
private def slab16N047 : SharpSOSTree := .leaf s16c025Box
private def slab16N048 : SharpSOSTree :=
  .split .a1 (21025641 / 10000000) slab16N046 slab16N047
private theorem slab16P048 : slab16N048.AllBoxes Slab16ValidCell :=
  ⟨s16c024_valid, s16c025_valid⟩
private def slab16N049 : SharpSOSTree :=
  .split .s (29) slab16N045 slab16N048
private theorem slab16P049 : slab16N049.AllBoxes Slab16ValidCell :=
  ⟨slab16P045, slab16P048⟩
private def slab16N050 : SharpSOSTree := .leaf s16c026Box
private def slab16N051 : SharpSOSTree :=
  .split .a2 (18) slab16N049 slab16N050
private theorem slab16P051 : slab16N051.AllBoxes Slab16ValidCell :=
  ⟨slab16P049, s16c026_valid⟩
private def slab16N052 : SharpSOSTree := .leaf s16c027Box
private def slab16N053 : SharpSOSTree :=
  .split .a1 (4) slab16N051 slab16N052
private theorem slab16P053 : slab16N053.AllBoxes Slab16ValidCell :=
  ⟨slab16P051, s16c027_valid⟩
private def slab16N054 : SharpSOSTree :=
  .split .a2 (12) slab16N032 slab16N053
private theorem slab16P054 : slab16N054.AllBoxes Slab16ValidCell :=
  ⟨slab16P032, slab16P053⟩
private def slab16N055 : SharpSOSTree := .leaf s16c028Box
private def slab16N056 : SharpSOSTree :=
  .split .a1 (8) slab16N054 slab16N055
private theorem slab16P056 : slab16N056.AllBoxes Slab16ValidCell :=
  ⟨slab16P054, s16c028_valid⟩

def sharpSlabTree16 : SharpSOSTree := slab16N056

theorem sharpSlabTree16_valid :
    sharpSlabTree16.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCell, sharpCellBox c = b ∧ checkSharpSOSCell c = true) :=
  slab16P056

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree16_box_ok :
    checkSharpSOSTreeBox sharpSlabTree16
      sharpSlab16SLo sharpSlab16SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab16_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab16ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCell_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 16 (`s ∈ [22, 36]`). -/
theorem chaos4_slab16_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab16SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab16SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree16_box_ok
    (slab16_allBoxes_certified sharpSlabTree16_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
