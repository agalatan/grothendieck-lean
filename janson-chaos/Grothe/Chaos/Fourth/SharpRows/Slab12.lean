import Grothe.Chaos.Fourth.SharpSOSExt2
import Grothe.Chaos.Fourth.SharpRows.S12C000
import Grothe.Chaos.Fourth.SharpRows.S12C001
import Grothe.Chaos.Fourth.SharpRows.S12C002
import Grothe.Chaos.Fourth.SharpRows.S12C003
import Grothe.Chaos.Fourth.SharpRows.S12C004
import Grothe.Chaos.Fourth.SharpRows.S12C005
import Grothe.Chaos.Fourth.SharpRows.S12C006
import Grothe.Chaos.Fourth.SharpRows.S12C007
import Grothe.Chaos.Fourth.SharpRows.S12C008
import Grothe.Chaos.Fourth.SharpRows.S12C009
import Grothe.Chaos.Fourth.SharpRows.S12C010
import Grothe.Chaos.Fourth.SharpRows.S12C011
import Grothe.Chaos.Fourth.SharpRows.S12C012
import Grothe.Chaos.Fourth.SharpRows.S12C013
import Grothe.Chaos.Fourth.SharpRows.S12C014
import Grothe.Chaos.Fourth.SharpRows.S12C015
import Grothe.Chaos.Fourth.SharpRows.S12C016
import Grothe.Chaos.Fourth.SharpRows.S12C017
import Grothe.Chaos.Fourth.SharpRows.S12C018
import Grothe.Chaos.Fourth.SharpRows.S12C019
import Grothe.Chaos.Fourth.SharpRows.S12C020
import Grothe.Chaos.Fourth.SharpRows.S12C021
import Grothe.Chaos.Fourth.SharpRows.S12C022
import Grothe.Chaos.Fourth.SharpRows.S12C023
import Grothe.Chaos.Fourth.SharpRows.S12C024
import Grothe.Chaos.Fourth.SharpRows.S12C025
import Grothe.Chaos.Fourth.SharpRows.S12C026
import Grothe.Chaos.Fourth.SharpRows.S12C027
import Grothe.Chaos.Fourth.SharpRows.S12C028
import Grothe.Chaos.Fourth.SharpRows.S12C029
import Grothe.Chaos.Fourth.SharpRows.S12C030
import Grothe.Chaos.Fourth.SharpRows.S12C031
import Grothe.Chaos.Fourth.SharpRows.S12C032
import Grothe.Chaos.Fourth.SharpRows.S12C033
import Grothe.Chaos.Fourth.SharpRows.S12C034
import Grothe.Chaos.Fourth.SharpRows.S12C035
import Grothe.Chaos.Fourth.SharpRows.S12C036
import Grothe.Chaos.Fourth.SharpRows.S12C037
import Grothe.Chaos.Fourth.SharpRows.S12C038
import Grothe.Chaos.Fourth.SharpRows.S12C039
import Grothe.Chaos.Fourth.SharpRows.S12C040
import Grothe.Chaos.Fourth.SharpRows.S12C041
import Grothe.Chaos.Fourth.SharpRows.S12C042
import Grothe.Chaos.Fourth.SharpRows.S12C043
import Grothe.Chaos.Fourth.SharpRows.S12C044
import Grothe.Chaos.Fourth.SharpRows.S12C045
import Grothe.Chaos.Fourth.SharpRows.S12C046
import Grothe.Chaos.Fourth.SharpRows.S12C047
import Grothe.Chaos.Fourth.SharpRows.S12C048
import Grothe.Chaos.Fourth.SharpRows.S12C049
import Grothe.Chaos.Fourth.SharpRows.S12C050
import Grothe.Chaos.Fourth.SharpRows.S12C051
import Grothe.Chaos.Fourth.SharpRows.S12C052
import Grothe.Chaos.Fourth.SharpRows.S12C053
import Grothe.Chaos.Fourth.SharpRows.S12C054
import Grothe.Chaos.Fourth.SharpRows.S12C055
import Grothe.Chaos.Fourth.SharpRows.S12C056
import Grothe.Chaos.Fourth.SharpRows.S12C057
import Grothe.Chaos.Fourth.SharpRows.S12C058
import Grothe.Chaos.Fourth.SharpRows.S12C059

/-!
# Certified sharp fourth-chaos SOS slab 12 (`s ∈ [3, 5]`)
-/

open MeasureTheory MvPolynomial Real

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.Fourth.SharpRows

noncomputable section

abbrev sharpSlab12SLo : ℚ := 3
abbrev sharpSlab12SHi : ℚ := 5

private abbrev Slab12ValidCell (b : SharpBox) : Prop :=
  ∃ c : SharpSOSCellExt2, sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true

private def slab12N000 : SharpSOSTree := .leaf s12c000Box
private def slab12N001 : SharpSOSTree := .leaf s12c001Box
private def slab12N002 : SharpSOSTree :=
  .split .a1 (37446581 / 50000000) slab12N000 slab12N001
private theorem slab12P002 : slab12N002.AllBoxes Slab12ValidCell :=
  ⟨s12c000_valid, s12c001_valid⟩
private def slab12N003 : SharpSOSTree := .leaf s12c002Box
private def slab12N004 : SharpSOSTree := .leaf s12c003Box
private def slab12N005 : SharpSOSTree :=
  .split .a2 (110136217 / 100000000) slab12N003 slab12N004
private theorem slab12P005 : slab12N005.AllBoxes Slab12ValidCell :=
  ⟨s12c002_valid, s12c003_valid⟩
private def slab12N006 : SharpSOSTree := .leaf s12c004Box
private def slab12N007 : SharpSOSTree :=
  .split .s (161147837 / 50000000) slab12N005 slab12N006
private theorem slab12P007 : slab12N007.AllBoxes Slab12ValidCell :=
  ⟨slab12P005, s12c004_valid⟩
private def slab12N008 : SharpSOSTree := .leaf s12c005Box
private def slab12N009 : SharpSOSTree := .leaf s12c006Box
private def slab12N010 : SharpSOSTree := .leaf s12c007Box
private def slab12N011 : SharpSOSTree :=
  .split .a1 (11071047 / 25000000) slab12N009 slab12N010
private theorem slab12P011 : slab12N011.AllBoxes Slab12ValidCell :=
  ⟨s12c006_valid, s12c007_valid⟩
private def slab12N012 : SharpSOSTree :=
  .split .a2 (104166667 / 100000000) slab12N008 slab12N011
private theorem slab12P012 : slab12N012.AllBoxes Slab12ValidCell :=
  ⟨s12c005_valid, slab12P011⟩
private def slab12N013 : SharpSOSTree := .leaf s12c008Box
private def slab12N014 : SharpSOSTree :=
  .split .s (13 / 4) slab12N012 slab12N013
private theorem slab12P014 : slab12N014.AllBoxes Slab12ValidCell :=
  ⟨slab12P012, s12c008_valid⟩
private def slab12N015 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N007 slab12N014
private theorem slab12P015 : slab12N015.AllBoxes Slab12ValidCell :=
  ⟨slab12P007, slab12P014⟩
private def slab12N016 : SharpSOSTree := .leaf s12c009Box
private def slab12N017 : SharpSOSTree := .leaf s12c010Box
private def slab12N018 : SharpSOSTree := .leaf s12c011Box
private def slab12N019 : SharpSOSTree := .leaf s12c012Box
private def slab12N020 : SharpSOSTree := .leaf s12c013Box
private def slab12N021 : SharpSOSTree :=
  .split .a1 (22916667 / 50000000) slab12N019 slab12N020
private theorem slab12P021 : slab12N021.AllBoxes Slab12ValidCell :=
  ⟨s12c012_valid, s12c013_valid⟩
private def slab12N022 : SharpSOSTree := .leaf s12c014Box
private def slab12N023 : SharpSOSTree :=
  .split .a2 (145833333 / 100000000) slab12N021 slab12N022
private theorem slab12P023 : slab12N023.AllBoxes Slab12ValidCell :=
  ⟨slab12P021, s12c014_valid⟩
private def slab12N024 : SharpSOSTree :=
  .split .s (13 / 4) slab12N018 slab12N023
private theorem slab12P024 : slab12N024.AllBoxes Slab12ValidCell :=
  ⟨s12c011_valid, slab12P023⟩
private def slab12N025 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N017 slab12N024
private theorem slab12P025 : slab12N025.AllBoxes Slab12ValidCell :=
  ⟨s12c010_valid, slab12P024⟩
private def slab12N026 : SharpSOSTree :=
  .split .a1 (16132479 / 50000000) slab12N016 slab12N025
private theorem slab12P026 : slab12N026.AllBoxes Slab12ValidCell :=
  ⟨s12c009_valid, slab12P025⟩
private def slab12N027 : SharpSOSTree :=
  .split .a2 (5 / 4) slab12N015 slab12N026
private theorem slab12P027 : slab12N027.AllBoxes Slab12ValidCell :=
  ⟨slab12P015, slab12P026⟩
private def slab12N028 : SharpSOSTree := .leaf s12c015Box
private def slab12N029 : SharpSOSTree := .leaf s12c016Box
private def slab12N030 : SharpSOSTree := .leaf s12c017Box
private def slab12N031 : SharpSOSTree := .leaf s12c018Box
private def slab12N032 : SharpSOSTree :=
  .split .a1 (4150641 / 10000000) slab12N030 slab12N031
private theorem slab12P032 : slab12N032.AllBoxes Slab12ValidCell :=
  ⟨s12c017_valid, s12c018_valid⟩
private def slab12N033 : SharpSOSTree := .leaf s12c019Box
private def slab12N034 : SharpSOSTree :=
  .split .s (15 / 4) slab12N032 slab12N033
private theorem slab12P034 : slab12N034.AllBoxes Slab12ValidCell :=
  ⟨slab12P032, s12c019_valid⟩
private def slab12N035 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N029 slab12N034
private theorem slab12P035 : slab12N035.AllBoxes Slab12ValidCell :=
  ⟨s12c016_valid, slab12P034⟩
private def slab12N036 : SharpSOSTree :=
  .split .a2 (69911859 / 50000000) slab12N028 slab12N035
private theorem slab12P036 : slab12N036.AllBoxes Slab12ValidCell :=
  ⟨s12c015_valid, slab12P035⟩
private def slab12N037 : SharpSOSTree :=
  .split .s (7 / 2) slab12N027 slab12N036
private theorem slab12P037 : slab12N037.AllBoxes Slab12ValidCell :=
  ⟨slab12P027, slab12P036⟩
private def slab12N038 : SharpSOSTree := .leaf s12c020Box
private def slab12N039 : SharpSOSTree :=
  .split .a3 (5 / 8) slab12N037 slab12N038
private theorem slab12P039 : slab12N039.AllBoxes Slab12ValidCell :=
  ⟨slab12P037, s12c020_valid⟩
private def slab12N040 : SharpSOSTree := .leaf s12c021Box
private def slab12N041 : SharpSOSTree := .leaf s12c022Box
private def slab12N042 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N040 slab12N041
private theorem slab12P042 : slab12N042.AllBoxes Slab12ValidCell :=
  ⟨s12c021_valid, s12c022_valid⟩
private def slab12N043 : SharpSOSTree := .leaf s12c023Box
private def slab12N044 : SharpSOSTree :=
  .split .a1 (15940171 / 20000000) slab12N042 slab12N043
private theorem slab12P044 : slab12N044.AllBoxes Slab12ValidCell :=
  ⟨slab12P042, s12c023_valid⟩
private def slab12N045 : SharpSOSTree := .leaf s12c024Box
private def slab12N046 : SharpSOSTree :=
  .split .a2 (113782051 / 100000000) slab12N044 slab12N045
private theorem slab12P046 : slab12N046.AllBoxes Slab12ValidCell :=
  ⟨slab12P044, s12c024_valid⟩
private def slab12N047 : SharpSOSTree := .leaf s12c025Box
private def slab12N048 : SharpSOSTree := .leaf s12c026Box
private def slab12N049 : SharpSOSTree := .leaf s12c027Box
private def slab12N050 : SharpSOSTree := .leaf s12c028Box
private def slab12N051 : SharpSOSTree :=
  .split .a1 (36485043 / 50000000) slab12N049 slab12N050
private theorem slab12P051 : slab12N051.AllBoxes Slab12ValidCell :=
  ⟨s12c027_valid, s12c028_valid⟩
private def slab12N052 : SharpSOSTree :=
  .split .a2 (104166667 / 100000000) slab12N048 slab12N051
private theorem slab12P052 : slab12N052.AllBoxes Slab12ValidCell :=
  ⟨s12c026_valid, slab12P051⟩
private def slab12N053 : SharpSOSTree := .leaf s12c029Box
private def slab12N054 : SharpSOSTree :=
  .split .s (15 / 4) slab12N052 slab12N053
private theorem slab12P054 : slab12N054.AllBoxes Slab12ValidCell :=
  ⟨slab12P052, s12c029_valid⟩
private def slab12N055 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N047 slab12N054
private theorem slab12P055 : slab12N055.AllBoxes Slab12ValidCell :=
  ⟨s12c025_valid, slab12P054⟩
private def slab12N056 : SharpSOSTree := .leaf s12c030Box
private def slab12N057 : SharpSOSTree :=
  .split .a1 (43269231 / 50000000) slab12N055 slab12N056
private theorem slab12P057 : slab12N057.AllBoxes Slab12ValidCell :=
  ⟨slab12P055, s12c030_valid⟩
private def slab12N058 : SharpSOSTree := .leaf s12c031Box
private def slab12N059 : SharpSOSTree := .leaf s12c032Box
private def slab12N060 : SharpSOSTree := .leaf s12c033Box
private def slab12N061 : SharpSOSTree :=
  .split .a1 (76923077 / 100000000) slab12N059 slab12N060
private theorem slab12P061 : slab12N061.AllBoxes Slab12ValidCell :=
  ⟨s12c032_valid, s12c033_valid⟩
private def slab12N062 : SharpSOSTree :=
  .split .s (15 / 4) slab12N058 slab12N061
private theorem slab12P062 : slab12N062.AllBoxes Slab12ValidCell :=
  ⟨s12c031_valid, slab12P061⟩
private def slab12N063 : SharpSOSTree := .leaf s12c034Box
private def slab12N064 : SharpSOSTree :=
  .split .a3 (5 / 16) slab12N062 slab12N063
private theorem slab12P064 : slab12N064.AllBoxes Slab12ValidCell :=
  ⟨slab12P062, s12c034_valid⟩
private def slab12N065 : SharpSOSTree :=
  .split .a2 (5 / 4) slab12N057 slab12N064
private theorem slab12P065 : slab12N065.AllBoxes Slab12ValidCell :=
  ⟨slab12P057, slab12P064⟩
private def slab12N066 : SharpSOSTree :=
  .split .s (7 / 2) slab12N046 slab12N065
private theorem slab12P066 : slab12N066.AllBoxes Slab12ValidCell :=
  ⟨slab12P046, slab12P065⟩
private def slab12N067 : SharpSOSTree := .leaf s12c035Box
private def slab12N068 : SharpSOSTree :=
  .split .a3 (5 / 8) slab12N066 slab12N067
private theorem slab12P068 : slab12N068.AllBoxes Slab12ValidCell :=
  ⟨slab12P066, s12c035_valid⟩
private def slab12N069 : SharpSOSTree :=
  .split .a1 (5940171 / 10000000) slab12N039 slab12N068
private theorem slab12P069 : slab12N069.AllBoxes Slab12ValidCell :=
  ⟨slab12P039, slab12P068⟩
private def slab12N070 : SharpSOSTree :=
  .split .a2 (41666667 / 50000000) slab12N002 slab12N069
private theorem slab12P070 : slab12N070.AllBoxes Slab12ValidCell :=
  ⟨slab12P002, slab12P069⟩
private def slab12N071 : SharpSOSTree := .leaf s12c036Box
private def slab12N072 : SharpSOSTree := .leaf s12c037Box
private def slab12N073 : SharpSOSTree := .leaf s12c038Box
private def slab12N074 : SharpSOSTree := .leaf s12c039Box
private def slab12N075 : SharpSOSTree :=
  .split .a2 (66706731 / 50000000) slab12N073 slab12N074
private theorem slab12P075 : slab12N075.AllBoxes Slab12ValidCell :=
  ⟨s12c038_valid, s12c039_valid⟩
private def slab12N076 : SharpSOSTree := .leaf s12c040Box
private def slab12N077 : SharpSOSTree :=
  .split .s (1757343 / 390625) slab12N075 slab12N076
private theorem slab12P077 : slab12N077.AllBoxes Slab12ValidCell :=
  ⟨slab12P075, s12c040_valid⟩
private def slab12N078 : SharpSOSTree :=
  .split .a3 (5 / 8) slab12N072 slab12N077
private theorem slab12P078 : slab12N078.AllBoxes Slab12ValidCell :=
  ⟨s12c037_valid, slab12P077⟩
private def slab12N079 : SharpSOSTree := .leaf s12c041Box
private def slab12N080 : SharpSOSTree := .leaf s12c042Box
private def slab12N081 : SharpSOSTree :=
  .split .a3 (5 / 8) slab12N079 slab12N080
private theorem slab12P081 : slab12N081.AllBoxes Slab12ValidCell :=
  ⟨s12c041_valid, s12c042_valid⟩
private def slab12N082 : SharpSOSTree :=
  .split .a1 (69337607 / 100000000) slab12N078 slab12N081
private theorem slab12P082 : slab12N082.AllBoxes Slab12ValidCell :=
  ⟨slab12P078, slab12P081⟩
private def slab12N083 : SharpSOSTree :=
  .split .a2 (391251 / 390625) slab12N071 slab12N082
private theorem slab12P083 : slab12N083.AllBoxes Slab12ValidCell :=
  ⟨s12c036_valid, slab12P082⟩
private def slab12N084 : SharpSOSTree :=
  .split .s (4) slab12N070 slab12N083
private theorem slab12P084 : slab12N084.AllBoxes Slab12ValidCell :=
  ⟨slab12P070, slab12P083⟩
private def slab12N085 : SharpSOSTree := .leaf s12c043Box
private def slab12N086 : SharpSOSTree :=
  .split .a3 (5 / 4) slab12N084 slab12N085
private theorem slab12P086 : slab12N086.AllBoxes Slab12ValidCell :=
  ⟨slab12P084, s12c043_valid⟩
private def slab12N087 : SharpSOSTree := .leaf s12c044Box
private def slab12N088 : SharpSOSTree :=
  .split .a1 (56837607 / 50000000) slab12N086 slab12N087
private theorem slab12P088 : slab12N088.AllBoxes Slab12ValidCell :=
  ⟨slab12P086, s12c044_valid⟩
private def slab12N089 : SharpSOSTree := .leaf s12c045Box
private def slab12N090 : SharpSOSTree := .leaf s12c046Box
private def slab12N091 : SharpSOSTree := .leaf s12c047Box
private def slab12N092 : SharpSOSTree :=
  .split .a1 (4326923 / 12500000) slab12N090 slab12N091
private theorem slab12P092 : slab12N092.AllBoxes Slab12ValidCell :=
  ⟨s12c046_valid, s12c047_valid⟩
private def slab12N093 : SharpSOSTree :=
  .split .s (7 / 2) slab12N089 slab12N092
private theorem slab12P093 : slab12N093.AllBoxes Slab12ValidCell :=
  ⟨s12c045_valid, slab12P092⟩
private def slab12N094 : SharpSOSTree := .leaf s12c048Box
private def slab12N095 : SharpSOSTree :=
  .split .a3 (31446541 / 50000000) slab12N093 slab12N094
private theorem slab12P095 : slab12N095.AllBoxes Slab12ValidCell :=
  ⟨slab12P093, s12c048_valid⟩
private def slab12N096 : SharpSOSTree := .leaf s12c049Box
private def slab12N097 : SharpSOSTree :=
  .split .a2 (216666667 / 100000000) slab12N095 slab12N096
private theorem slab12P097 : slab12N097.AllBoxes Slab12ValidCell :=
  ⟨slab12P095, s12c049_valid⟩
private def slab12N098 : SharpSOSTree := .leaf s12c050Box
private def slab12N099 : SharpSOSTree := .leaf s12c051Box
private def slab12N100 : SharpSOSTree :=
  .split .a3 (31446541 / 50000000) slab12N098 slab12N099
private theorem slab12P100 : slab12N100.AllBoxes Slab12ValidCell :=
  ⟨s12c050_valid, s12c051_valid⟩
private def slab12N101 : SharpSOSTree := .leaf s12c052Box
private def slab12N102 : SharpSOSTree := .leaf s12c053Box
private def slab12N103 : SharpSOSTree :=
  .split .a3 (31446541 / 100000000) slab12N101 slab12N102
private theorem slab12P103 : slab12N103.AllBoxes Slab12ValidCell :=
  ⟨s12c052_valid, s12c053_valid⟩
private def slab12N104 : SharpSOSTree := .leaf s12c054Box
private def slab12N105 : SharpSOSTree := .leaf s12c055Box
private def slab12N106 : SharpSOSTree :=
  .split .a1 (83974359 / 100000000) slab12N104 slab12N105
private theorem slab12P106 : slab12N106.AllBoxes Slab12ValidCell :=
  ⟨s12c054_valid, s12c055_valid⟩
private def slab12N107 : SharpSOSTree := .leaf s12c056Box
private def slab12N108 : SharpSOSTree :=
  .split .a2 (41474359 / 20000000) slab12N106 slab12N107
private theorem slab12P108 : slab12N108.AllBoxes Slab12ValidCell :=
  ⟨slab12P106, s12c056_valid⟩
private def slab12N109 : SharpSOSTree :=
  .split .s (9 / 2) slab12N103 slab12N108
private theorem slab12P109 : slab12N109.AllBoxes Slab12ValidCell :=
  ⟨slab12P103, slab12P108⟩
private def slab12N110 : SharpSOSTree := .leaf s12c057Box
private def slab12N111 : SharpSOSTree :=
  .split .a3 (31446541 / 50000000) slab12N109 slab12N110
private theorem slab12P111 : slab12N111.AllBoxes Slab12ValidCell :=
  ⟨slab12P109, s12c057_valid⟩
private def slab12N112 : SharpSOSTree :=
  .split .a1 (56837607 / 100000000) slab12N100 slab12N111
private theorem slab12P112 : slab12N112.AllBoxes Slab12ValidCell :=
  ⟨slab12P100, slab12P111⟩
private def slab12N113 : SharpSOSTree := .leaf s12c058Box
private def slab12N114 : SharpSOSTree :=
  .split .a2 (5 / 2) slab12N112 slab12N113
private theorem slab12P114 : slab12N114.AllBoxes Slab12ValidCell :=
  ⟨slab12P112, s12c058_valid⟩
private def slab12N115 : SharpSOSTree :=
  .split .s (4) slab12N097 slab12N114
private theorem slab12P115 : slab12N115.AllBoxes Slab12ValidCell :=
  ⟨slab12P097, slab12P114⟩
private def slab12N116 : SharpSOSTree := .leaf s12c059Box
private def slab12N117 : SharpSOSTree :=
  .split .a3 (31446541 / 25000000) slab12N115 slab12N116
private theorem slab12P117 : slab12N117.AllBoxes Slab12ValidCell :=
  ⟨slab12P115, s12c059_valid⟩
private def slab12N118 : SharpSOSTree :=
  .split .a2 (166666667 / 100000000) slab12N088 slab12N117
private theorem slab12P118 : slab12N118.AllBoxes Slab12ValidCell :=
  ⟨slab12P088, slab12P117⟩

def sharpSlabTree12 : SharpSOSTree := slab12N118

theorem sharpSlabTree12_valid :
    sharpSlabTree12.AllBoxes
      (fun b ↦ ∃ c : SharpSOSCellExt2,
        sharpCellBox c.base = b ∧ checkSharpSOSCellExt2 c = true) :=
  slab12P118

set_option maxHeartbeats 2000000 in
theorem sharpSlabTree12_box_ok :
    checkSharpSOSTreeBox sharpSlabTree12
      sharpSlab12SLo sharpSlab12SHi 0 32 0 216 0 320 = true :=
  by decide +kernel

private lemma slab12_allBoxes_certified {t : SharpSOSTree}
    (hv : t.AllBoxes Slab12ValidCell) : t.AllBoxes SharpBoxCertified := by
  induction t with
  | leaf b =>
    obtain ⟨c, rfl, hok⟩ := hv
    exact sharpSOSCellExt2_sound hok
  | empty _ _ => trivial
  | split _ _ _ _ ihl ihr => exact ⟨ihl hv.1, ihr hv.2⟩

/-- Sharp fourth-chaos `L¹`–`L²` bound on slab 12 (`s ∈ [3, 5]`). -/
theorem chaos4_slab12_l1_lt_sqrt_two_div_pi {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (sharpSlab12SLo : ℝ) ≤ sParam F)
    (hsHi : sParam F ≤ (sharpSlab12SHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < √(2 / Real.pi) :=
  sharpSOSSlab_sound sharpSlabTree12_box_ok
    (slab12_allBoxes_certified sharpSlabTree12_valid) hF hunit hsLo hsHi

end

end Grothe.Chaos.Fourth
