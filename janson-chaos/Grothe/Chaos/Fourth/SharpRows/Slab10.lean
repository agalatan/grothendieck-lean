import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S10C000
import Grothe.Chaos.Fourth.SharpRows.S10C001
import Grothe.Chaos.Fourth.SharpRows.S10C002
import Grothe.Chaos.Fourth.SharpRows.S10C003
import Grothe.Chaos.Fourth.SharpRows.S10C004
import Grothe.Chaos.Fourth.SharpRows.S10C005
import Grothe.Chaos.Fourth.SharpRows.S10C006
import Grothe.Chaos.Fourth.SharpRows.S10C007
import Grothe.Chaos.Fourth.SharpRows.S10C008
import Grothe.Chaos.Fourth.SharpRows.S10C009
import Grothe.Chaos.Fourth.SharpRows.S10C010
import Grothe.Chaos.Fourth.SharpRows.S10C011
import Grothe.Chaos.Fourth.SharpRows.S10C012
import Grothe.Chaos.Fourth.SharpRows.S10C013
import Grothe.Chaos.Fourth.SharpRows.S10C014
import Grothe.Chaos.Fourth.SharpRows.S10C015
import Grothe.Chaos.Fourth.SharpRows.S10C016
import Grothe.Chaos.Fourth.SharpRows.S10C017
import Grothe.Chaos.Fourth.SharpRows.S10C018
import Grothe.Chaos.Fourth.SharpRows.S10C019
import Grothe.Chaos.Fourth.SharpRows.S10C020
import Grothe.Chaos.Fourth.SharpRows.S10C021
import Grothe.Chaos.Fourth.SharpRows.S10C022
import Grothe.Chaos.Fourth.SharpRows.S10C023
import Grothe.Chaos.Fourth.SharpRows.S10C024
import Grothe.Chaos.Fourth.SharpRows.S10C025
import Grothe.Chaos.Fourth.SharpRows.S10C026
import Grothe.Chaos.Fourth.SharpRows.S10C027
import Grothe.Chaos.Fourth.SharpRows.S10C028
import Grothe.Chaos.Fourth.SharpRows.S10C029
import Grothe.Chaos.Fourth.SharpRows.S10C030
import Grothe.Chaos.Fourth.SharpRows.S10C031
import Grothe.Chaos.Fourth.SharpRows.S10C032
import Grothe.Chaos.Fourth.SharpRows.S10C033
import Grothe.Chaos.Fourth.SharpRows.S10C034
import Grothe.Chaos.Fourth.SharpRows.S10C035

/-!
# Certified sharp fourth-chaos SOS slab 10 (`s ∈ [1, 17 / 10]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab10SLo : ℚ := 1
abbrev sharpSlab10SHi : ℚ := 17 / 10

private abbrev Slab10ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab10N000 : SharpSOSTree := .leaf s10c000Box
private def slab10N001 : SharpSOSTree := .leaf s10c001Box
private def slab10N002 : SharpSOSTree :=
  .split .a1 (3268563 / 12500000) slab10N000 slab10N001
private theorem slab10P002 : slab10N002.AllBoxes Slab10ValidCell :=
  ⟨s10c000_valid, s10c001_valid⟩
private def slab10N003 : SharpSOSTree := .leaf s10c002Box
private def slab10N004 : SharpSOSTree :=
  .split .a3 (35416667 / 100000000) slab10N002 slab10N003
private theorem slab10P004 : slab10N004.AllBoxes Slab10ValidCell :=
  ⟨slab10P002, s10c002_valid⟩
private def slab10N005 : SharpSOSTree := .leaf s10c003Box
private def slab10N006 : SharpSOSTree := .leaf s10c004Box
private def slab10N007 : SharpSOSTree :=
  .split .a3 (17 / 80) slab10N005 slab10N006
private theorem slab10P007 : slab10N007.AllBoxes Slab10ValidCell :=
  ⟨s10c003_valid, s10c004_valid⟩
private def slab10N008 : SharpSOSTree := .leaf s10c005Box
private def slab10N009 : SharpSOSTree := .leaf s10c006Box
private def slab10N010 : SharpSOSTree :=
  .split .a1 (5395299 / 50000000) slab10N008 slab10N009
private theorem slab10P010 : slab10N010.AllBoxes Slab10ValidCell :=
  ⟨s10c005_valid, s10c006_valid⟩
private def slab10N011 : SharpSOSTree := .leaf s10c007Box
private def slab10N012 : SharpSOSTree :=
  .split .a3 (17 / 80) slab10N010 slab10N011
private theorem slab10P012 : slab10N012.AllBoxes Slab10ValidCell :=
  ⟨slab10P010, s10c007_valid⟩
private def slab10N013 : SharpSOSTree :=
  .split .a2 (17 / 40) slab10N007 slab10N012
private theorem slab10P013 : slab10N013.AllBoxes Slab10ValidCell :=
  ⟨slab10P007, slab10P012⟩
private def slab10N014 : SharpSOSTree := .leaf s10c008Box
private def slab10N015 : SharpSOSTree :=
  .split .s (130985577 / 100000000) slab10N013 slab10N014
private theorem slab10P015 : slab10N015.AllBoxes Slab10ValidCell :=
  ⟨slab10P013, s10c008_valid⟩
private def slab10N016 : SharpSOSTree := .leaf s10c009Box
private def slab10N017 : SharpSOSTree := .leaf s10c010Box
private def slab10N018 : SharpSOSTree :=
  .split .a3 (17 / 160) slab10N016 slab10N017
private theorem slab10P018 : slab10N018.AllBoxes Slab10ValidCell :=
  ⟨s10c009_valid, s10c010_valid⟩
private def slab10N019 : SharpSOSTree := .leaf s10c011Box
private def slab10N020 : SharpSOSTree :=
  .split .a2 (35416667 / 100000000) slab10N018 slab10N019
private theorem slab10P020 : slab10N020.AllBoxes Slab10ValidCell :=
  ⟨slab10P018, s10c011_valid⟩
private def slab10N021 : SharpSOSTree := .leaf s10c012Box
private def slab10N022 : SharpSOSTree := .leaf s10c013Box
private def slab10N023 : SharpSOSTree :=
  .split .a2 (35416667 / 100000000) slab10N021 slab10N022
private theorem slab10P023 : slab10N023.AllBoxes Slab10ValidCell :=
  ⟨s10c012_valid, s10c013_valid⟩
private def slab10N024 : SharpSOSTree :=
  .split .s (47 / 40) slab10N020 slab10N023
private theorem slab10P024 : slab10N024.AllBoxes Slab10ValidCell :=
  ⟨slab10P020, slab10P023⟩
private def slab10N025 : SharpSOSTree := .leaf s10c014Box
private def slab10N026 : SharpSOSTree :=
  .split .a1 (3661859 / 12500000) slab10N024 slab10N025
private theorem slab10P026 : slab10N026.AllBoxes Slab10ValidCell :=
  ⟨slab10P024, s10c014_valid⟩
private def slab10N027 : SharpSOSTree := .leaf s10c015Box
private def slab10N028 : SharpSOSTree :=
  .split .a3 (17 / 80) slab10N026 slab10N027
private theorem slab10P028 : slab10N028.AllBoxes Slab10ValidCell :=
  ⟨slab10P026, s10c015_valid⟩
private def slab10N029 : SharpSOSTree := .leaf s10c016Box
private def slab10N030 : SharpSOSTree := .leaf s10c017Box
private def slab10N031 : SharpSOSTree :=
  .split .a3 (8717949 / 50000000) slab10N029 slab10N030
private theorem slab10P031 : slab10N031.AllBoxes Slab10ValidCell :=
  ⟨s10c016_valid, s10c017_valid⟩
private def slab10N032 : SharpSOSTree :=
  .split .a2 (17 / 40) slab10N028 slab10N031
private theorem slab10P032 : slab10N032.AllBoxes Slab10ValidCell :=
  ⟨slab10P028, slab10P031⟩
private def slab10N033 : SharpSOSTree := .leaf s10c018Box
private def slab10N034 : SharpSOSTree := .leaf s10c019Box
private def slab10N035 : SharpSOSTree :=
  .split .a1 (31565171 / 100000000) slab10N033 slab10N034
private theorem slab10P035 : slab10N035.AllBoxes Slab10ValidCell :=
  ⟨s10c018_valid, s10c019_valid⟩
private def slab10N036 : SharpSOSTree := .leaf s10c020Box
private def slab10N037 : SharpSOSTree :=
  .split .a3 (17 / 80) slab10N035 slab10N036
private theorem slab10P037 : slab10N037.AllBoxes Slab10ValidCell :=
  ⟨slab10P035, s10c020_valid⟩
private def slab10N038 : SharpSOSTree := .leaf s10c021Box
private def slab10N039 : SharpSOSTree := .leaf s10c022Box
private def slab10N040 : SharpSOSTree :=
  .split .a1 (3661859 / 12500000) slab10N038 slab10N039
private theorem slab10P040 : slab10N040.AllBoxes Slab10ValidCell :=
  ⟨s10c021_valid, s10c022_valid⟩
private def slab10N041 : SharpSOSTree := .leaf s10c023Box
private def slab10N042 : SharpSOSTree :=
  .split .a3 (17 / 80) slab10N040 slab10N041
private theorem slab10P042 : slab10N042.AllBoxes Slab10ValidCell :=
  ⟨slab10P040, s10c023_valid⟩
private def slab10N043 : SharpSOSTree :=
  .split .a2 (17 / 40) slab10N037 slab10N042
private theorem slab10P043 : slab10N043.AllBoxes Slab10ValidCell :=
  ⟨slab10P037, slab10P042⟩
private def slab10N044 : SharpSOSTree :=
  .split .s (27 / 20) slab10N032 slab10N043
private theorem slab10P044 : slab10N044.AllBoxes Slab10ValidCell :=
  ⟨slab10P032, slab10P043⟩
private def slab10N045 : SharpSOSTree :=
  .split .a1 (4008547 / 20000000) slab10N015 slab10N044
private theorem slab10P045 : slab10N045.AllBoxes Slab10ValidCell :=
  ⟨slab10P015, slab10P044⟩
private def slab10N046 : SharpSOSTree := .leaf s10c024Box
private def slab10N047 : SharpSOSTree :=
  .split .a3 (17 / 40) slab10N045 slab10N046
private theorem slab10P047 : slab10N047.AllBoxes Slab10ValidCell :=
  ⟨slab10P045, s10c024_valid⟩
private def slab10N048 : SharpSOSTree :=
  .split .a2 (14166667 / 50000000) slab10N004 slab10N047
private theorem slab10P048 : slab10N048.AllBoxes Slab10ValidCell :=
  ⟨slab10P004, slab10P047⟩
private def slab10N049 : SharpSOSTree := .leaf s10c025Box
private def slab10N050 : SharpSOSTree :=
  .split .a1 (38547009 / 100000000) slab10N048 slab10N049
private theorem slab10P050 : slab10N050.AllBoxes Slab10ValidCell :=
  ⟨slab10P048, s10c025_valid⟩
private def slab10N051 : SharpSOSTree := .leaf s10c026Box
private def slab10N052 : SharpSOSTree := .leaf s10c027Box
private def slab10N053 : SharpSOSTree :=
  .split .a3 (668239 / 3125000) slab10N051 slab10N052
private theorem slab10P053 : slab10N053.AllBoxes Slab10ValidCell :=
  ⟨s10c026_valid, s10c027_valid⟩
private def slab10N054 : SharpSOSTree := .leaf s10c028Box
private def slab10N055 : SharpSOSTree :=
  .split .a2 (35416667 / 50000000) slab10N053 slab10N054
private theorem slab10P055 : slab10N055.AllBoxes Slab10ValidCell :=
  ⟨slab10P053, s10c028_valid⟩
private def slab10N056 : SharpSOSTree := .leaf s10c029Box
private def slab10N057 : SharpSOSTree :=
  .split .s (27 / 20) slab10N055 slab10N056
private theorem slab10P057 : slab10N057.AllBoxes Slab10ValidCell :=
  ⟨slab10P055, s10c029_valid⟩
private def slab10N058 : SharpSOSTree := .leaf s10c030Box
private def slab10N059 : SharpSOSTree := .leaf s10c031Box
private def slab10N060 : SharpSOSTree :=
  .split .a1 (28333333 / 100000000) slab10N058 slab10N059
private theorem slab10P060 : slab10N060.AllBoxes Slab10ValidCell :=
  ⟨s10c030_valid, s10c031_valid⟩
private def slab10N061 : SharpSOSTree := .leaf s10c032Box
private def slab10N062 : SharpSOSTree :=
  .split .a3 (668239 / 3125000) slab10N060 slab10N061
private theorem slab10P062 : slab10N062.AllBoxes Slab10ValidCell :=
  ⟨slab10P060, s10c032_valid⟩
private def slab10N063 : SharpSOSTree := .leaf s10c033Box
private def slab10N064 : SharpSOSTree :=
  .split .a2 (35416667 / 50000000) slab10N062 slab10N063
private theorem slab10P064 : slab10N064.AllBoxes Slab10ValidCell :=
  ⟨slab10P062, s10c033_valid⟩
private def slab10N065 : SharpSOSTree :=
  .split .a1 (18888889 / 100000000) slab10N057 slab10N064
private theorem slab10P065 : slab10N065.AllBoxes Slab10ValidCell :=
  ⟨slab10P057, slab10P064⟩
private def slab10N066 : SharpSOSTree := .leaf s10c034Box
private def slab10N067 : SharpSOSTree :=
  .split .a3 (668239 / 1562500) slab10N065 slab10N066
private theorem slab10P067 : slab10N067.AllBoxes Slab10ValidCell :=
  ⟨slab10P065, s10c034_valid⟩
private def slab10N068 : SharpSOSTree := .leaf s10c035Box
private def slab10N069 : SharpSOSTree :=
  .split .a2 (17 / 20) slab10N067 slab10N068
private theorem slab10P069 : slab10N069.AllBoxes Slab10ValidCell :=
  ⟨slab10P067, s10c035_valid⟩
private def slab10N070 : SharpSOSTree :=
  .split .a2 (56666667 / 100000000) slab10N050 slab10N069
private theorem slab10P070 : slab10N070.AllBoxes Slab10ValidCell :=
  ⟨slab10P050, slab10P069⟩

def sharpSlabTree10 : SharpSOSTree := slab10N070

theorem sharpSlabTree10_valid :
    sharpSlabTree10.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab10P070

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree10_box_ok :
    checkSharpSOSTreeBox sharpSlabTree10
      sharpSlab10SLo sharpSlab10SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab10_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab10ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 10 (`s ∈ [1, 17 / 10]`). -/
theorem chaos4_slab10_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab10SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab10SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree10_box_ok
    (slab10_allBoxes_certified sharpSlabTree10_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
