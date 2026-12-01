import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S11C000
import Grothe.Chaos.Fourth.SharpRows.S11C001
import Grothe.Chaos.Fourth.SharpRows.S11C002
import Grothe.Chaos.Fourth.SharpRows.S11C003
import Grothe.Chaos.Fourth.SharpRows.S11C004
import Grothe.Chaos.Fourth.SharpRows.S11C005
import Grothe.Chaos.Fourth.SharpRows.S11C006
import Grothe.Chaos.Fourth.SharpRows.S11C007
import Grothe.Chaos.Fourth.SharpRows.S11C008
import Grothe.Chaos.Fourth.SharpRows.S11C009
import Grothe.Chaos.Fourth.SharpRows.S11C010
import Grothe.Chaos.Fourth.SharpRows.S11C011
import Grothe.Chaos.Fourth.SharpRows.S11C012
import Grothe.Chaos.Fourth.SharpRows.S11C013
import Grothe.Chaos.Fourth.SharpRows.S11C014
import Grothe.Chaos.Fourth.SharpRows.S11C015
import Grothe.Chaos.Fourth.SharpRows.S11C016
import Grothe.Chaos.Fourth.SharpRows.S11C017
import Grothe.Chaos.Fourth.SharpRows.S11C018
import Grothe.Chaos.Fourth.SharpRows.S11C019
import Grothe.Chaos.Fourth.SharpRows.S11C020
import Grothe.Chaos.Fourth.SharpRows.S11C021
import Grothe.Chaos.Fourth.SharpRows.S11C022
import Grothe.Chaos.Fourth.SharpRows.S11C023
import Grothe.Chaos.Fourth.SharpRows.S11C024
import Grothe.Chaos.Fourth.SharpRows.S11C025
import Grothe.Chaos.Fourth.SharpRows.S11C026
import Grothe.Chaos.Fourth.SharpRows.S11C027
import Grothe.Chaos.Fourth.SharpRows.S11C028
import Grothe.Chaos.Fourth.SharpRows.S11C029
import Grothe.Chaos.Fourth.SharpRows.S11C030
import Grothe.Chaos.Fourth.SharpRows.S11C031
import Grothe.Chaos.Fourth.SharpRows.S11C032
import Grothe.Chaos.Fourth.SharpRows.S11C033
import Grothe.Chaos.Fourth.SharpRows.S11C034
import Grothe.Chaos.Fourth.SharpRows.S11C035
import Grothe.Chaos.Fourth.SharpRows.S11C036
import Grothe.Chaos.Fourth.SharpRows.S11C037
import Grothe.Chaos.Fourth.SharpRows.S11C038
import Grothe.Chaos.Fourth.SharpRows.S11C039
import Grothe.Chaos.Fourth.SharpRows.S11C040
import Grothe.Chaos.Fourth.SharpRows.S11C041
import Grothe.Chaos.Fourth.SharpRows.S11C042
import Grothe.Chaos.Fourth.SharpRows.S11C043
import Grothe.Chaos.Fourth.SharpRows.S11C044
import Grothe.Chaos.Fourth.SharpRows.S11C045
import Grothe.Chaos.Fourth.SharpRows.S11C046
import Grothe.Chaos.Fourth.SharpRows.S11C047
import Grothe.Chaos.Fourth.SharpRows.S11C048
import Grothe.Chaos.Fourth.SharpRows.S11C049
import Grothe.Chaos.Fourth.SharpRows.S11C050
import Grothe.Chaos.Fourth.SharpRows.S11C051
import Grothe.Chaos.Fourth.SharpRows.S11C052
import Grothe.Chaos.Fourth.SharpRows.S11C053
import Grothe.Chaos.Fourth.SharpRows.S11C054
import Grothe.Chaos.Fourth.SharpRows.S11C055
import Grothe.Chaos.Fourth.SharpRows.S11C056
import Grothe.Chaos.Fourth.SharpRows.S11C057
import Grothe.Chaos.Fourth.SharpRows.S11C058

/-!
# Certified sharp fourth-chaos SOS slab 11 (`s ∈ [17 / 10, 3]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab11SLo : ℚ := 17 / 10
abbrev sharpSlab11SHi : ℚ := 3

private abbrev Slab11ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab11N000 : SharpSOSTree := .leaf s11c000Box
private def slab11N001 : SharpSOSTree := .leaf s11c001Box
private def slab11N002 : SharpSOSTree :=
  .split .a1 (22270299 / 50000000) slab11N000 slab11N001
private theorem slab11P002 : slab11N002.AllBoxes Slab11ValidCell :=
  ⟨s11c000_valid, s11c001_valid⟩
private def slab11N003 : SharpSOSTree := .leaf s11c002Box
private def slab11N004 : SharpSOSTree :=
  .split .a3 (5 / 8) slab11N002 slab11N003
private theorem slab11P004 : slab11N004.AllBoxes Slab11ValidCell :=
  ⟨slab11P002, s11c002_valid⟩
private def slab11N005 : SharpSOSTree := .leaf s11c003Box
private def slab11N006 : SharpSOSTree := .leaf s11c004Box
private def slab11N007 : SharpSOSTree := .leaf s11c005Box
private def slab11N008 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N006 slab11N007
private theorem slab11P008 : slab11N008.AllBoxes Slab11ValidCell :=
  ⟨s11c004_valid, s11c005_valid⟩
private def slab11N009 : SharpSOSTree := .leaf s11c006Box
private def slab11N010 : SharpSOSTree := .leaf s11c007Box
private def slab11N011 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N009 slab11N010
private theorem slab11P011 : slab11N011.AllBoxes Slab11ValidCell :=
  ⟨s11c006_valid, s11c007_valid⟩
private def slab11N012 : SharpSOSTree :=
  .split .a2 (5 / 8) slab11N008 slab11N011
private theorem slab11P012 : slab11N012.AllBoxes Slab11ValidCell :=
  ⟨slab11P008, slab11P011⟩
private def slab11N013 : SharpSOSTree := .leaf s11c008Box
private def slab11N014 : SharpSOSTree :=
  .split .s (194543269 / 100000000) slab11N012 slab11N013
private theorem slab11P014 : slab11N014.AllBoxes Slab11ValidCell :=
  ⟨slab11P012, s11c008_valid⟩
private def slab11N015 : SharpSOSTree :=
  .split .a1 (958547 / 4000000) slab11N005 slab11N014
private theorem slab11P015 : slab11N015.AllBoxes Slab11ValidCell :=
  ⟨s11c003_valid, slab11P014⟩
private def slab11N016 : SharpSOSTree := .leaf s11c009Box
private def slab11N017 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N015 slab11N016
private theorem slab11P017 : slab11N017.AllBoxes Slab11ValidCell :=
  ⟨slab11P015, s11c009_valid⟩
private def slab11N018 : SharpSOSTree := .leaf s11c010Box
private def slab11N019 : SharpSOSTree := .leaf s11c011Box
private def slab11N020 : SharpSOSTree := .leaf s11c012Box
private def slab11N021 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N019 slab11N020
private theorem slab11P021 : slab11N021.AllBoxes Slab11ValidCell :=
  ⟨s11c011_valid, s11c012_valid⟩
private def slab11N022 : SharpSOSTree := .leaf s11c013Box
private def slab11N023 : SharpSOSTree :=
  .split .a2 (7 / 8) slab11N021 slab11N022
private theorem slab11P023 : slab11N023.AllBoxes Slab11ValidCell :=
  ⟨slab11P021, s11c013_valid⟩
private def slab11N024 : SharpSOSTree := .leaf s11c014Box
private def slab11N025 : SharpSOSTree := .leaf s11c015Box
private def slab11N026 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N024 slab11N025
private theorem slab11P026 : slab11N026.AllBoxes Slab11ValidCell :=
  ⟨s11c014_valid, s11c015_valid⟩
private def slab11N027 : SharpSOSTree := .leaf s11c016Box
private def slab11N028 : SharpSOSTree :=
  .split .a2 (7 / 8) slab11N026 slab11N027
private theorem slab11P028 : slab11N028.AllBoxes Slab11ValidCell :=
  ⟨slab11P026, s11c016_valid⟩
private def slab11N029 : SharpSOSTree :=
  .split .s (49669471 / 25000000) slab11N023 slab11N028
private theorem slab11P029 : slab11N029.AllBoxes Slab11ValidCell :=
  ⟨slab11P023, slab11P028⟩
private def slab11N030 : SharpSOSTree :=
  .split .a1 (18461539 / 100000000) slab11N018 slab11N029
private theorem slab11P030 : slab11N030.AllBoxes Slab11ValidCell :=
  ⟨s11c010_valid, slab11P029⟩
private def slab11N031 : SharpSOSTree := .leaf s11c017Box
private def slab11N032 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N030 slab11N031
private theorem slab11P032 : slab11N032.AllBoxes Slab11ValidCell :=
  ⟨slab11P030, s11c017_valid⟩
private def slab11N033 : SharpSOSTree :=
  .split .a2 (3 / 4) slab11N017 slab11N032
private theorem slab11P033 : slab11N033.AllBoxes Slab11ValidCell :=
  ⟨slab11P017, slab11P032⟩
private def slab11N034 : SharpSOSTree := .leaf s11c018Box
private def slab11N035 : SharpSOSTree := .leaf s11c019Box
private def slab11N036 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N034 slab11N035
private theorem slab11P036 : slab11N036.AllBoxes Slab11ValidCell :=
  ⟨s11c018_valid, s11c019_valid⟩
private def slab11N037 : SharpSOSTree :=
  .split .s (227355769 / 100000000) slab11N033 slab11N036
private theorem slab11P037 : slab11N037.AllBoxes Slab11ValidCell :=
  ⟨slab11P033, slab11P036⟩
private def slab11N038 : SharpSOSTree := .leaf s11c020Box
private def slab11N039 : SharpSOSTree := .leaf s11c021Box
private def slab11N040 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N038 slab11N039
private theorem slab11P040 : slab11N040.AllBoxes Slab11ValidCell :=
  ⟨s11c020_valid, s11c021_valid⟩
private def slab11N041 : SharpSOSTree := .leaf s11c022Box
private def slab11N042 : SharpSOSTree :=
  .split .a2 (5 / 8) slab11N040 slab11N041
private theorem slab11P042 : slab11N042.AllBoxes Slab11ValidCell :=
  ⟨slab11P040, s11c022_valid⟩
private def slab11N043 : SharpSOSTree := .leaf s11c023Box
private def slab11N044 : SharpSOSTree := .leaf s11c024Box
private def slab11N045 : SharpSOSTree := .leaf s11c025Box
private def slab11N046 : SharpSOSTree := .leaf s11c026Box
private def slab11N047 : SharpSOSTree :=
  .split .a1 (10769231 / 25000000) slab11N045 slab11N046
private theorem slab11P047 : slab11N047.AllBoxes Slab11ValidCell :=
  ⟨s11c025_valid, s11c026_valid⟩
private def slab11N048 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N044 slab11N047
private theorem slab11P048 : slab11N048.AllBoxes Slab11ValidCell :=
  ⟨s11c024_valid, slab11P047⟩
private def slab11N049 : SharpSOSTree :=
  .split .a2 (5 / 8) slab11N043 slab11N048
private theorem slab11P049 : slab11N049.AllBoxes Slab11ValidCell :=
  ⟨s11c023_valid, slab11P048⟩
private def slab11N050 : SharpSOSTree :=
  .split .s (81 / 40) slab11N042 slab11N049
private theorem slab11P050 : slab11N050.AllBoxes Slab11ValidCell :=
  ⟨slab11P042, slab11P049⟩
private def slab11N051 : SharpSOSTree := .leaf s11c027Box
private def slab11N052 : SharpSOSTree :=
  .split .a1 (12820513 / 25000000) slab11N050 slab11N051
private theorem slab11P052 : slab11N052.AllBoxes Slab11ValidCell :=
  ⟨slab11P050, s11c027_valid⟩
private def slab11N053 : SharpSOSTree := .leaf s11c028Box
private def slab11N054 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N052 slab11N053
private theorem slab11P054 : slab11N054.AllBoxes Slab11ValidCell :=
  ⟨slab11P052, s11c028_valid⟩
private def slab11N055 : SharpSOSTree := .leaf s11c029Box
private def slab11N056 : SharpSOSTree := .leaf s11c030Box
private def slab11N057 : SharpSOSTree :=
  .split .a1 (1116453 / 2500000) slab11N055 slab11N056
private theorem slab11P057 : slab11N057.AllBoxes Slab11ValidCell :=
  ⟨s11c029_valid, s11c030_valid⟩
private def slab11N058 : SharpSOSTree := .leaf s11c031Box
private def slab11N059 : SharpSOSTree :=
  .split .a3 (14679487 / 50000000) slab11N057 slab11N058
private theorem slab11P059 : slab11N059.AllBoxes Slab11ValidCell :=
  ⟨slab11P057, s11c031_valid⟩
private def slab11N060 : SharpSOSTree :=
  .split .a2 (3 / 4) slab11N054 slab11N059
private theorem slab11P060 : slab11N060.AllBoxes Slab11ValidCell :=
  ⟨slab11P054, slab11P059⟩
private def slab11N061 : SharpSOSTree := .leaf s11c032Box
private def slab11N062 : SharpSOSTree := .leaf s11c033Box
private def slab11N063 : SharpSOSTree :=
  .split .a1 (6852297 / 12500000) slab11N061 slab11N062
private theorem slab11P063 : slab11N063.AllBoxes Slab11ValidCell :=
  ⟨s11c032_valid, s11c033_valid⟩
private def slab11N064 : SharpSOSTree := .leaf s11c034Box
private def slab11N065 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N063 slab11N064
private theorem slab11P065 : slab11N065.AllBoxes Slab11ValidCell :=
  ⟨slab11P063, s11c034_valid⟩
private def slab11N066 : SharpSOSTree := .leaf s11c035Box
private def slab11N067 : SharpSOSTree := .leaf s11c036Box
private def slab11N068 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N066 slab11N067
private theorem slab11P068 : slab11N068.AllBoxes Slab11ValidCell :=
  ⟨s11c035_valid, s11c036_valid⟩
private def slab11N069 : SharpSOSTree := .leaf s11c037Box
private def slab11N070 : SharpSOSTree := .leaf s11c038Box
private def slab11N071 : SharpSOSTree :=
  .split .a3 (3 / 16) slab11N069 slab11N070
private theorem slab11P071 : slab11N071.AllBoxes Slab11ValidCell :=
  ⟨s11c037_valid, s11c038_valid⟩
private def slab11N072 : SharpSOSTree :=
  .split .a2 (7 / 8) slab11N068 slab11N071
private theorem slab11P072 : slab11N072.AllBoxes Slab11ValidCell :=
  ⟨slab11P068, slab11P071⟩
private def slab11N073 : SharpSOSTree := .leaf s11c039Box
private def slab11N074 : SharpSOSTree :=
  .split .s (33031851 / 12500000) slab11N072 slab11N073
private theorem slab11P074 : slab11N074.AllBoxes Slab11ValidCell :=
  ⟨slab11P072, s11c039_valid⟩
private def slab11N075 : SharpSOSTree := .leaf s11c040Box
private def slab11N076 : SharpSOSTree :=
  .split .a1 (12820513 / 25000000) slab11N074 slab11N075
private theorem slab11P076 : slab11N076.AllBoxes Slab11ValidCell :=
  ⟨slab11P074, s11c040_valid⟩
private def slab11N077 : SharpSOSTree := .leaf s11c041Box
private def slab11N078 : SharpSOSTree :=
  .split .a3 (3 / 8) slab11N076 slab11N077
private theorem slab11P078 : slab11N078.AllBoxes Slab11ValidCell :=
  ⟨slab11P076, s11c041_valid⟩
private def slab11N079 : SharpSOSTree :=
  .split .a2 (3 / 4) slab11N065 slab11N078
private theorem slab11P079 : slab11N079.AllBoxes Slab11ValidCell :=
  ⟨slab11P065, slab11P078⟩
private def slab11N080 : SharpSOSTree :=
  .split .s (47 / 20) slab11N060 slab11N079
private theorem slab11P080 : slab11N080.AllBoxes Slab11ValidCell :=
  ⟨slab11P060, slab11P079⟩
private def slab11N081 : SharpSOSTree :=
  .split .a1 (6974359 / 20000000) slab11N037 slab11N080
private theorem slab11P081 : slab11N081.AllBoxes Slab11ValidCell :=
  ⟨slab11P037, slab11P080⟩
private def slab11N082 : SharpSOSTree := .leaf s11c042Box
private def slab11N083 : SharpSOSTree :=
  .split .a3 (3 / 4) slab11N081 slab11N082
private theorem slab11P083 : slab11N083.AllBoxes Slab11ValidCell :=
  ⟨slab11P081, s11c042_valid⟩
private def slab11N084 : SharpSOSTree :=
  .split .a2 (1 / 2) slab11N004 slab11N083
private theorem slab11P084 : slab11N084.AllBoxes Slab11ValidCell :=
  ⟨slab11P004, slab11P083⟩
private def slab11N085 : SharpSOSTree := .leaf s11c043Box
private def slab11N086 : SharpSOSTree :=
  .split .a1 (16923077 / 25000000) slab11N084 slab11N085
private theorem slab11P086 : slab11N086.AllBoxes Slab11ValidCell :=
  ⟨slab11P084, s11c043_valid⟩
private def slab11N087 : SharpSOSTree := .leaf s11c044Box
private def slab11N088 : SharpSOSTree := .leaf s11c045Box
private def slab11N089 : SharpSOSTree :=
  .split .a3 (37735849 / 100000000) slab11N087 slab11N088
private theorem slab11P089 : slab11N089.AllBoxes Slab11ValidCell :=
  ⟨s11c044_valid, s11c045_valid⟩
private def slab11N090 : SharpSOSTree := .leaf s11c046Box
private def slab11N091 : SharpSOSTree :=
  .split .a2 (5 / 4) slab11N089 slab11N090
private theorem slab11P091 : slab11N091.AllBoxes Slab11ValidCell :=
  ⟨slab11P089, s11c046_valid⟩
private def slab11N092 : SharpSOSTree := .leaf s11c047Box
private def slab11N093 : SharpSOSTree := .leaf s11c048Box
private def slab11N094 : SharpSOSTree :=
  .split .a3 (37735849 / 100000000) slab11N092 slab11N093
private theorem slab11P094 : slab11N094.AllBoxes Slab11ValidCell :=
  ⟨s11c047_valid, s11c048_valid⟩
private def slab11N095 : SharpSOSTree := .leaf s11c049Box
private def slab11N096 : SharpSOSTree :=
  .split .a2 (5 / 4) slab11N094 slab11N095
private theorem slab11P096 : slab11N096.AllBoxes Slab11ValidCell :=
  ⟨slab11P094, s11c049_valid⟩
private def slab11N097 : SharpSOSTree :=
  .split .s (47 / 20) slab11N091 slab11N096
private theorem slab11P097 : slab11N097.AllBoxes Slab11ValidCell :=
  ⟨slab11P091, slab11P096⟩
private def slab11N098 : SharpSOSTree := .leaf s11c050Box
private def slab11N099 : SharpSOSTree := .leaf s11c051Box
private def slab11N100 : SharpSOSTree := .leaf s11c052Box
private def slab11N101 : SharpSOSTree :=
  .split .a3 (4716981 / 25000000) slab11N099 slab11N100
private theorem slab11P101 : slab11N101.AllBoxes Slab11ValidCell :=
  ⟨s11c051_valid, s11c052_valid⟩
private def slab11N102 : SharpSOSTree := .leaf s11c053Box
private def slab11N103 : SharpSOSTree :=
  .split .a2 (9 / 8) slab11N101 slab11N102
private theorem slab11P103 : slab11N103.AllBoxes Slab11ValidCell :=
  ⟨slab11P101, s11c053_valid⟩
private def slab11N104 : SharpSOSTree :=
  .split .s (21 / 8) slab11N098 slab11N103
private theorem slab11P104 : slab11N104.AllBoxes Slab11ValidCell :=
  ⟨s11c050_valid, slab11P103⟩
private def slab11N105 : SharpSOSTree := .leaf s11c054Box
private def slab11N106 : SharpSOSTree :=
  .split .a1 (1 / 2) slab11N104 slab11N105
private theorem slab11P106 : slab11N106.AllBoxes Slab11ValidCell :=
  ⟨slab11P104, s11c054_valid⟩
private def slab11N107 : SharpSOSTree := .leaf s11c055Box
private def slab11N108 : SharpSOSTree :=
  .split .a3 (37735849 / 100000000) slab11N106 slab11N107
private theorem slab11P108 : slab11N108.AllBoxes Slab11ValidCell :=
  ⟨slab11P106, s11c055_valid⟩
private def slab11N109 : SharpSOSTree := .leaf s11c056Box
private def slab11N110 : SharpSOSTree :=
  .split .a2 (5 / 4) slab11N108 slab11N109
private theorem slab11P110 : slab11N110.AllBoxes Slab11ValidCell :=
  ⟨slab11P108, s11c056_valid⟩
private def slab11N111 : SharpSOSTree :=
  .split .a1 (33333333 / 100000000) slab11N097 slab11N110
private theorem slab11P111 : slab11N111.AllBoxes Slab11ValidCell :=
  ⟨slab11P097, slab11P110⟩
private def slab11N112 : SharpSOSTree := .leaf s11c057Box
private def slab11N113 : SharpSOSTree :=
  .split .a3 (37735849 / 50000000) slab11N111 slab11N112
private theorem slab11P113 : slab11N113.AllBoxes Slab11ValidCell :=
  ⟨slab11P111, s11c057_valid⟩
private def slab11N114 : SharpSOSTree := .leaf s11c058Box
private def slab11N115 : SharpSOSTree :=
  .split .a2 (3 / 2) slab11N113 slab11N114
private theorem slab11P115 : slab11N115.AllBoxes Slab11ValidCell :=
  ⟨slab11P113, s11c058_valid⟩
private def slab11N116 : SharpSOSTree :=
  .split .a2 (1) slab11N086 slab11N115
private theorem slab11P116 : slab11N116.AllBoxes Slab11ValidCell :=
  ⟨slab11P086, slab11P115⟩

def sharpSlabTree11 : SharpSOSTree := slab11N116

theorem sharpSlabTree11_valid :
    sharpSlabTree11.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab11P116

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree11_box_ok :
    checkSharpSOSTreeBox sharpSlabTree11
      sharpSlab11SLo sharpSlab11SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab11_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab11ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 11 (`s ∈ [17 / 10, 3]`). -/
theorem chaos4_slab11_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab11SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab11SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree11_box_ok
    (slab11_allBoxes_certified sharpSlabTree11_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
