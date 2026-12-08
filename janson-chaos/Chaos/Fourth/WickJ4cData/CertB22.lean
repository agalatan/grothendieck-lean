import Chaos.Fourth.WickJ4cData.CertBase
import Chaos.Fourth.WickJ4cData.Orb3
import Chaos.Fourth.WickJ4cData.Gram05

namespace Chaos.Fourth.WickJ4cData

private def gramRowFn_22 (i j : ℕ) : List (ℕ × Int) :=
  gramSliceFn_22_0_21 i j

private def gramInt_22 (i j : Fin dim_22) : List (ℕ × Int) :=
  gramRowFn_22 i.1 j.1

private lemma gramRowFn_22_ok (i : Fin dim_22) :
    checkGramRow q_22 dim_22 kL_22 kR_22 legsL8_22 tsL8_22 trLen_22
      (gramRowFn_22 i.1) i = true := by
  exact gramSlice_22_0_21_ok i (by omega) i.2

private def denOne_22 : ℕ := 1

private def FonesCol_22_0 : List Int :=
  [-150, -133, -346, 204, 762, 149, -2705, 7734, 2490, 3190, -1756, 958, -1387, 2000, 454, 2729,
    -1323, -617, 12752, 1958, -31211]
private def FonesCol_22_1 : List Int :=
  [-87, -320, -5, 56, 6558, -477, 1267, -449, 180, -1304, -1933, -207, 961, -1537, 2310, 811,
    -433, -1020, -10360, 30352, 4989]
private def FonesCol_22_2 : List Int :=
  [-2990, 236, 357, -230, -130, 122, 97, -475, -101, 469, 115, -167, -462, 892, 717, -226, -102,
    -714, 11891, -220, 22708]
private def FonesCol_22_3 : List Int :=
  [-2, -122, -36, 41, 650, 573, -172, -781, -1251, 320, 8109, 11970, -2416, 2592, 2403, 6774,
    5816, -529, 38452, 1407, -93641]
private def FonesCol_22_4 : List Int :=
  [33, 2, -98, 72, -529, 908, -594, 283, -3743, 2348, 1464, -1260, -410, 3468, 11297, -852, 224,
    2416, -64507, 178488, 22016]
private def FonesCol_22_5 : List Int :=
  [5, -25, -153, -68, -261, 585, 504, -766, 653, -979, -3419, -4435, 110, 2526, 10832, -7435,
    -1885, 4382, 77401, -1622, -187014]
private def FonesCol_22_6 : List Int :=
  [-59, -95, -249, -196, -887, 226, 776, -444, 8047, -4701, -2464, 5871, -2364, 2228, 1678,
    -3742, -1925, -2846, -31121, 88795, 14866]
private def FonesCol_22_7 : List Int :=
  [317, -81, -189, 38, 69, 666, -96, 195, -330, -201, -337, 1497, -859, 2241, 8074, -3197, 502,
    -5005, 107219, -4193, 204200]
private def FonesCol_22_8 : List Int :=
  [-153, 2, -318, 194, -227, 587, -572, 2929, -4128, -9603, 1582, -492, -874, 1871, 3359, 471,
    -4302, 2404, -28721, -57461, 7391]
private def FonesCol_22_9 : List Int :=
  [28, -165, -132, -122, 473, 139, 79, -241, 4093, 1820, 8446, -4581, -1502, 670, 10069, -4128,
    1617, -3633, -55398, -118103, 22434]
private def FonesCol_22_10 : List Int :=
  [7, 6, -55, 24, -56, 927, 75, -842, -1708, 2498, -8714, 7699, 41, 4106, 6037, -3141, 3229,
    6130, -57501, -119309, 14619]
private def FonesCol_22_11 : List Int :=
  [-100, -81, -2084, 1128, -535, 223, 192, -1446, 1511, -368, -2695, -3266, 303, 1007, 4586,
    22422, 2766, -1068, 1718, -12876, 4815]
private def FonesCol_22_12 : List Int :=
  [26, 7, -236, 94, 546, 3632, -3556, -1973, -166, 440, -199, 346, 1870, 1519, -2261, -519,
    -23260, -19927, -5672, -9236, -20406]
private def FonesCol_22_13 : List Int :=
  [-30, -2683, -256, -236, -16, -479, 584, -661, -1233, 699, -920, -2115, -12387, 5265, -3924,
    -547, -4517, -1190, -144, -3157, -765]
private def FonesCol_22_14 : List Int :=
  [-6, -158, -105, 7, 852, 3410, -4417, -1615, 1395, -1131, 556, -2392, -1318, 1026, -4249,
    -1907, 17175, 21116, 5904, 8942, 21006]
private def FonesCol_22_15 : List Int :=
  [-139, -90, -2623, 1465, 320, -820, 1173, 34, -241, 706, 2458, 215, 5852, 12266, -6202, -9126,
    -1195, 3862, 1422, 4984, 5377]
private def FonesCol_22_16 : List Int :=
  [-209, 99, -2478, 1385, -143, -265, -903, -127, -1066, 366, -245, 2248, -4651, -15419, 1286,
    -8798, 2310, -3251, -3050, 7055, -9941]
private def FonesCol_22_17 : List Int :=
  [-192, -3127, 318, 102, -760, 114, -518, 369, 366, -480, 353, 1679, 10595, -5508, 2595, -48,
    2795, 195, -145, 2896, -271]
private def FonesCol_22_18 : List Int :=
  [-7, -52, -245, -82, -80, 3635, 4112, 1203, 669, 1384, 1755, 682, -268, -4527, -1058, 2082,
    -18511, 21924, 6279, -2018, 20769]
private def FonesCol_22_19 : List Int :=
  [1, -56, -6, 111, -141, 4259, 3643, 1566, -663, -58, -795, -1676, -135, 471, -3096, -1591,
    20408, -19927, -6110, 3104, -20181]
private def FonesCol_22_20 : List Int :=
  [6, 37, -2222, -4362, 63, -122, -152, 159, -616, 99, -14, 153, 1569, -721, -379, 448, 1645,
    -965, -216, 287, -688]

private def FonesCol_22 (i : Fin dim_22) : List Int :=
  match i.1 with
  | 0 => FonesCol_22_0
  | 1 => FonesCol_22_1
  | 2 => FonesCol_22_2
  | 3 => FonesCol_22_3
  | 4 => FonesCol_22_4
  | 5 => FonesCol_22_5
  | 6 => FonesCol_22_6
  | 7 => FonesCol_22_7
  | 8 => FonesCol_22_8
  | 9 => FonesCol_22_9
  | 10 => FonesCol_22_10
  | 11 => FonesCol_22_11
  | 12 => FonesCol_22_12
  | 13 => FonesCol_22_13
  | 14 => FonesCol_22_14
  | 15 => FonesCol_22_15
  | 16 => FonesCol_22_16
  | 17 => FonesCol_22_17
  | 18 => FonesCol_22_18
  | 19 => FonesCol_22_19
  | _ => FonesCol_22_20

private def Dbig_22 : List ℕ := []

private def FbigCol_22_0 : List Int := []
private def FbigCol_22_1 : List Int := []
private def FbigCol_22_2 : List Int := []
private def FbigCol_22_3 : List Int := []
private def FbigCol_22_4 : List Int := []
private def FbigCol_22_5 : List Int := []
private def FbigCol_22_6 : List Int := []
private def FbigCol_22_7 : List Int := []
private def FbigCol_22_8 : List Int := []
private def FbigCol_22_9 : List Int := []
private def FbigCol_22_10 : List Int := []
private def FbigCol_22_11 : List Int := []
private def FbigCol_22_12 : List Int := []
private def FbigCol_22_13 : List Int := []
private def FbigCol_22_14 : List Int := []
private def FbigCol_22_15 : List Int := []
private def FbigCol_22_16 : List Int := []
private def FbigCol_22_17 : List Int := []
private def FbigCol_22_18 : List Int := []
private def FbigCol_22_19 : List Int := []
private def FbigCol_22_20 : List Int := []

private def FbigCol_22 (i : Fin dim_22) : List Int :=
  match i.1 with
  | 0 => FbigCol_22_0
  | 1 => FbigCol_22_1
  | 2 => FbigCol_22_2
  | 3 => FbigCol_22_3
  | 4 => FbigCol_22_4
  | 5 => FbigCol_22_5
  | 6 => FbigCol_22_6
  | 7 => FbigCol_22_7
  | 8 => FbigCol_22_8
  | 9 => FbigCol_22_9
  | 10 => FbigCol_22_10
  | 11 => FbigCol_22_11
  | 12 => FbigCol_22_12
  | 13 => FbigCol_22_13
  | 14 => FbigCol_22_14
  | 15 => FbigCol_22_15
  | 16 => FbigCol_22_16
  | 17 => FbigCol_22_17
  | 18 => FbigCol_22_18
  | 19 => FbigCol_22_19
  | _ => FbigCol_22_20

private def blkVec_22_e0 : List (ℕ × Int) := [
  (0, 1514296691352),
  (2, 35298770786),
  (3, (-31237396802 : Int)),
  (6, 52901461712),
  (8, 35687017484),
  (9, (-45638558456 : Int)),
  (12, 34749739836),
  (15, (-110228973088 : Int)),
  (16, 71070645432),
  (18, 120579377624),
  (44, 65817406398),
  (69, 354818719200),
  (71, (-115311036092 : Int)),
  (72, (-275696780928 : Int)),
  (79, 431405802816),
  (90, 13535828454084),
  (91, 90768029670),
  (93, (-1471428372508 : Int)),
  (105, (-8970727369384 : Int)),
  (106, (-4487968345684 : Int)),
  (135, (-52889842494 : Int)),
  (136, (-139067642028 : Int)),
  (137, 70335900014),
  (179, 635638152964),
  (180, 608999931200),
  (181, (-1264418848756 : Int)),
  (187, (-68476955692 : Int)),
  (188, (-71261295108 : Int)),
  (190, (-2442416735284 : Int)),
  (191, 2456255096884)
]

private def blkVec_22_e1 : List (ℕ × Int) := [
  (202, 2502463185144),
  (206, (-2511407427016 : Int)),
  (215, (-100278446448 : Int))
]

def blkVec_22 : IVec 8 :=
  ivecOfList (
    blkVec_22_e0
    ++ blkVec_22_e1)

set_option maxRecDepth 16384 in
private lemma blkVec_22_eq :
    accumBlockSplitRows dim_22 (List.finRange dim_22) gramInt_22
      denOne_22 FonesCol_22 Dbig_22 FbigCol_22 = blkVec_22 := by
  decide +kernel

private lemma blkLens_22_ok :
    (∀ i : Fin dim_22, (FonesCol_22 i).length = 21) ∧
    (∀ i : Fin dim_22, Dbig_22.length = (FbigCol_22 i).length) := by
  decide +kernel

lemma blkVec_22_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_22.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_22_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_22, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_22 i j, ic.1 < 256) ∧
      (normDen_22 : ℝ) * gramVal F H χ (eds_22 i) (legs_22 i)
        (eds_22 j) (legs_22 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_22 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_22 legs_22 normDen_22 kL_22 kR_22 legsL8_22 tsL8_22 trLen_22
      (hpair F) (gramRowFn_22 i.1) i (gramRowFn_22_ok i) j hij
  rw [← blkVec_22_eq]
  exact block_sos_int_split_nonneg F H χ hχ eds_22 legs_22 normDen_22 gramInt_22
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_22 21 FonesCol_22 blkLens_22_ok.1 Dbig_22 FbigCol_22 blkLens_22_ok.2

end Chaos.Fourth.WickJ4cData
