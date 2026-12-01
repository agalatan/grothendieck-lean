import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S13C000
import Grothe.Chaos.Fourth.SharpRows.S13C001
import Grothe.Chaos.Fourth.SharpRows.S13C002
import Grothe.Chaos.Fourth.SharpRows.S13C003
import Grothe.Chaos.Fourth.SharpRows.S13C004
import Grothe.Chaos.Fourth.SharpRows.S13C005
import Grothe.Chaos.Fourth.SharpRows.S13C006
import Grothe.Chaos.Fourth.SharpRows.S13C007
import Grothe.Chaos.Fourth.SharpRows.S13C008
import Grothe.Chaos.Fourth.SharpRows.S13C009
import Grothe.Chaos.Fourth.SharpRows.S13C010
import Grothe.Chaos.Fourth.SharpRows.S13C011
import Grothe.Chaos.Fourth.SharpRows.S13C012
import Grothe.Chaos.Fourth.SharpRows.S13C013
import Grothe.Chaos.Fourth.SharpRows.S13C014
import Grothe.Chaos.Fourth.SharpRows.S13C015
import Grothe.Chaos.Fourth.SharpRows.S13C016
import Grothe.Chaos.Fourth.SharpRows.S13C017
import Grothe.Chaos.Fourth.SharpRows.S13C018
import Grothe.Chaos.Fourth.SharpRows.S13C019
import Grothe.Chaos.Fourth.SharpRows.S13C020
import Grothe.Chaos.Fourth.SharpRows.S13C021
import Grothe.Chaos.Fourth.SharpRows.S13C022
import Grothe.Chaos.Fourth.SharpRows.S13C023
import Grothe.Chaos.Fourth.SharpRows.S13C024
import Grothe.Chaos.Fourth.SharpRows.S13C025
import Grothe.Chaos.Fourth.SharpRows.S13C026
import Grothe.Chaos.Fourth.SharpRows.S13C027
import Grothe.Chaos.Fourth.SharpRows.S13C028
import Grothe.Chaos.Fourth.SharpRows.S13C029
import Grothe.Chaos.Fourth.SharpRows.S13C030
import Grothe.Chaos.Fourth.SharpRows.S13C031

/-!
# Certified sharp fourth-chaos SOS slab 13 (`s ∈ [5, 8]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab13SLo : ℚ := 5
abbrev sharpSlab13SHi : ℚ := 8

private abbrev Slab13ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab13N000 : SharpSOSTree := .leaf s13c000Box
private def slab13N001 : SharpSOSTree := .leaf s13c001Box
private def slab13N002 : SharpSOSTree := .leaf s13c002Box
private def slab13N003 : SharpSOSTree :=
  .split .a3 (1 / 2) slab13N001 slab13N002
private theorem slab13P003 : slab13N003.AllBoxes Slab13ValidCell :=
  ⟨s13c001_valid, s13c002_valid⟩
private def slab13N004 : SharpSOSTree := .leaf s13c003Box
private def slab13N005 : SharpSOSTree := .leaf s13c004Box
private def slab13N006 : SharpSOSTree := .leaf s13c005Box
private def slab13N007 : SharpSOSTree :=
  .split .a3 (1 / 2) slab13N005 slab13N006
private theorem slab13P007 : slab13N007.AllBoxes Slab13ValidCell :=
  ⟨s13c004_valid, s13c005_valid⟩
private def slab13N008 : SharpSOSTree :=
  .split .a1 (26923077 / 50000000) slab13N004 slab13N007
private theorem slab13P008 : slab13N008.AllBoxes Slab13ValidCell :=
  ⟨s13c003_valid, slab13P007⟩
private def slab13N009 : SharpSOSTree :=
  .split .a2 (101282051 / 50000000) slab13N003 slab13N008
private theorem slab13P009 : slab13N009.AllBoxes Slab13ValidCell :=
  ⟨slab13P003, slab13P008⟩
private def slab13N010 : SharpSOSTree := .leaf s13c006Box
private def slab13N011 : SharpSOSTree :=
  .split .s (23 / 4) slab13N009 slab13N010
private theorem slab13P011 : slab13N011.AllBoxes Slab13ValidCell :=
  ⟨slab13P009, s13c006_valid⟩
private def slab13N012 : SharpSOSTree := .leaf s13c007Box
private def slab13N013 : SharpSOSTree := .leaf s13c008Box
private def slab13N014 : SharpSOSTree := .leaf s13c009Box
private def slab13N015 : SharpSOSTree :=
  .split .a1 (991453 / 2000000) slab13N013 slab13N014
private theorem slab13P015 : slab13N015.AllBoxes Slab13ValidCell :=
  ⟨s13c008_valid, s13c009_valid⟩
private def slab13N016 : SharpSOSTree :=
  .split .a2 (2) slab13N012 slab13N015
private theorem slab13P016 : slab13N016.AllBoxes Slab13ValidCell :=
  ⟨s13c007_valid, slab13P015⟩
private def slab13N017 : SharpSOSTree := .leaf s13c010Box
private def slab13N018 : SharpSOSTree := .leaf s13c011Box
private def slab13N019 : SharpSOSTree :=
  .split .a2 (101282051 / 50000000) slab13N017 slab13N018
private theorem slab13P019 : slab13N019.AllBoxes Slab13ValidCell :=
  ⟨s13c010_valid, s13c011_valid⟩
private def slab13N020 : SharpSOSTree :=
  .split .s (23 / 4) slab13N016 slab13N019
private theorem slab13P020 : slab13N020.AllBoxes Slab13ValidCell :=
  ⟨slab13P016, slab13P019⟩
private def slab13N021 : SharpSOSTree :=
  .split .a3 (1) slab13N011 slab13N020
private theorem slab13P021 : slab13N021.AllBoxes Slab13ValidCell :=
  ⟨slab13P011, slab13P020⟩
private def slab13N022 : SharpSOSTree := .leaf s13c012Box
private def slab13N023 : SharpSOSTree := .leaf s13c013Box
private def slab13N024 : SharpSOSTree :=
  .split .a3 (1) slab13N022 slab13N023
private theorem slab13P024 : slab13N024.AllBoxes Slab13ValidCell :=
  ⟨s13c012_valid, s13c013_valid⟩
private def slab13N025 : SharpSOSTree :=
  .split .a1 (96581197 / 100000000) slab13N021 slab13N024
private theorem slab13P025 : slab13N025.AllBoxes Slab13ValidCell :=
  ⟨slab13P021, slab13P024⟩
private def slab13N026 : SharpSOSTree :=
  .split .a2 (66666667 / 50000000) slab13N000 slab13N025
private theorem slab13P026 : slab13N026.AllBoxes Slab13ValidCell :=
  ⟨s13c000_valid, slab13P025⟩
private def slab13N027 : SharpSOSTree := .leaf s13c014Box
private def slab13N028 : SharpSOSTree := .leaf s13c015Box
private def slab13N029 : SharpSOSTree := .leaf s13c016Box
private def slab13N030 : SharpSOSTree := .leaf s13c017Box
private def slab13N031 : SharpSOSTree :=
  .split .a2 (21474359 / 10000000) slab13N029 slab13N030
private theorem slab13P031 : slab13N031.AllBoxes Slab13ValidCell :=
  ⟨s13c016_valid, s13c017_valid⟩
private def slab13N032 : SharpSOSTree := .leaf s13c018Box
private def slab13N033 : SharpSOSTree :=
  .split .s (29 / 4) slab13N031 slab13N032
private theorem slab13P033 : slab13N033.AllBoxes Slab13ValidCell :=
  ⟨slab13P031, s13c018_valid⟩
private def slab13N034 : SharpSOSTree :=
  .split .a3 (1) slab13N028 slab13N033
private theorem slab13P034 : slab13N034.AllBoxes Slab13ValidCell :=
  ⟨s13c015_valid, slab13P033⟩
private def slab13N035 : SharpSOSTree := .leaf s13c019Box
private def slab13N036 : SharpSOSTree :=
  .split .a1 (56837607 / 50000000) slab13N034 slab13N035
private theorem slab13P036 : slab13N036.AllBoxes Slab13ValidCell :=
  ⟨slab13P034, s13c019_valid⟩
private def slab13N037 : SharpSOSTree :=
  .split .a2 (162820513 / 100000000) slab13N027 slab13N036
private theorem slab13P037 : slab13N037.AllBoxes Slab13ValidCell :=
  ⟨s13c014_valid, slab13P036⟩
private def slab13N038 : SharpSOSTree :=
  .split .s (13 / 2) slab13N026 slab13N037
private theorem slab13P038 : slab13N038.AllBoxes Slab13ValidCell :=
  ⟨slab13P026, slab13P037⟩
private def slab13N039 : SharpSOSTree := .leaf s13c020Box
private def slab13N040 : SharpSOSTree :=
  .split .a3 (2) slab13N038 slab13N039
private theorem slab13P040 : slab13N040.AllBoxes Slab13ValidCell :=
  ⟨slab13P038, s13c020_valid⟩
private def slab13N041 : SharpSOSTree := .leaf s13c021Box
private def slab13N042 : SharpSOSTree :=
  .split .a1 (182905983 / 100000000) slab13N040 slab13N041
private theorem slab13P042 : slab13N042.AllBoxes Slab13ValidCell :=
  ⟨slab13P040, s13c021_valid⟩
private def slab13N043 : SharpSOSTree := .leaf s13c022Box
private def slab13N044 : SharpSOSTree := .leaf s13c023Box
private def slab13N045 : SharpSOSTree :=
  .split .a1 (11111111 / 20000000) slab13N043 slab13N044
private theorem slab13P045 : slab13N045.AllBoxes Slab13ValidCell :=
  ⟨s13c022_valid, s13c023_valid⟩
private def slab13N046 : SharpSOSTree := .leaf s13c024Box
private def slab13N047 : SharpSOSTree :=
  .split .a3 (100628931 / 100000000) slab13N045 slab13N046
private theorem slab13P047 : slab13N047.AllBoxes Slab13ValidCell :=
  ⟨slab13P045, s13c024_valid⟩
private def slab13N048 : SharpSOSTree := .leaf s13c025Box
private def slab13N049 : SharpSOSTree :=
  .split .a2 (7 / 2) slab13N047 slab13N048
private theorem slab13P049 : slab13N049.AllBoxes Slab13ValidCell :=
  ⟨slab13P047, s13c025_valid⟩
private def slab13N050 : SharpSOSTree := .leaf s13c026Box
private def slab13N051 : SharpSOSTree := .leaf s13c027Box
private def slab13N052 : SharpSOSTree :=
  .split .a3 (100628931 / 100000000) slab13N050 slab13N051
private theorem slab13P052 : slab13N052.AllBoxes Slab13ValidCell :=
  ⟨s13c026_valid, s13c027_valid⟩
private def slab13N053 : SharpSOSTree := .leaf s13c028Box
private def slab13N054 : SharpSOSTree := .leaf s13c029Box
private def slab13N055 : SharpSOSTree :=
  .split .a3 (100628931 / 100000000) slab13N053 slab13N054
private theorem slab13P055 : slab13N055.AllBoxes Slab13ValidCell :=
  ⟨s13c028_valid, s13c029_valid⟩
private def slab13N056 : SharpSOSTree :=
  .split .a1 (91452991 / 100000000) slab13N052 slab13N055
private theorem slab13P056 : slab13N056.AllBoxes Slab13ValidCell :=
  ⟨slab13P052, slab13P055⟩
private def slab13N057 : SharpSOSTree := .leaf s13c030Box
private def slab13N058 : SharpSOSTree :=
  .split .a2 (4) slab13N056 slab13N057
private theorem slab13P058 : slab13N058.AllBoxes Slab13ValidCell :=
  ⟨slab13P056, s13c030_valid⟩
private def slab13N059 : SharpSOSTree :=
  .split .s (13 / 2) slab13N049 slab13N058
private theorem slab13P059 : slab13N059.AllBoxes Slab13ValidCell :=
  ⟨slab13P049, slab13P058⟩
private def slab13N060 : SharpSOSTree := .leaf s13c031Box
private def slab13N061 : SharpSOSTree :=
  .split .a3 (100628931 / 50000000) slab13N059 slab13N060
private theorem slab13P061 : slab13N061.AllBoxes Slab13ValidCell :=
  ⟨slab13P059, s13c031_valid⟩
private def slab13N062 : SharpSOSTree :=
  .split .a2 (266666667 / 100000000) slab13N042 slab13N061
private theorem slab13P062 : slab13N062.AllBoxes Slab13ValidCell :=
  ⟨slab13P042, slab13P061⟩

def sharpSlabTree13 : SharpSOSTree := slab13N062

theorem sharpSlabTree13_valid :
    sharpSlabTree13.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab13P062

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree13_box_ok :
    checkSharpSOSTreeBox sharpSlabTree13
      sharpSlab13SLo sharpSlab13SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab13_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab13ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 13 (`s ∈ [5, 8]`). -/
theorem chaos4_slab13_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab13SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab13SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree13_box_ok
    (slab13_allBoxes_certified sharpSlabTree13_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
