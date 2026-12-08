import Chaos.Fourth.WickJ4cData.CertBase
import Chaos.Fourth.WickJ4cData.Orb2
import Chaos.Fourth.WickJ4cData.Gram07

namespace Chaos.Fourth.WickJ4cData

private def gramRowFn_17 (i j : ℕ) : List (ℕ × Int) :=
  gramSliceFn_17_0_26 i j

private def gramInt_17 (i j : Fin dim_17) : List (ℕ × Int) :=
  gramRowFn_17 i.1 j.1

private lemma gramRowFn_17_ok (i : Fin dim_17) :
    checkGramRow q_17 dim_17 kL_17 kR_17 legsL8_17 tsL8_17 trLen_17
      (gramRowFn_17 i.1) i = true := by
  exact gramSlice_17_0_26_ok i (by omega) i.2

private def denOne_17 : ℕ := 1

private def FonesCol_17_0 : List Int :=
  [8, 50, 19, 90, 33, -916, -1090, 693, 4300, -5482, -1332, -1109, -272, -385, -1201, 1624, 82,
    -2741, 1644, -3270, 2344, -1132, 453, -665, 11035, -80676]
private def FonesCol_17_1 : List Int :=
  [-1, 23, 8, 40, -8, -238, -45, 415, 403, -253, 70, -247, 1132, 144, 1427, 1844, -3026, 5571,
    -2304, -7970, -118, -15158, 4858, 1822, -135540, 57205]
private def FonesCol_17_2 : List Int :=
  [1, 10, -11, 63, 13, 225, 554, 516, -435, 1201, -2038, 3537, 3254, -126, 3225, -4597, 2217,
    -846, 1045, -8627, 1666, -2474, 14, 1491, 23390, -160743]
private def FonesCol_17_3 : List Int :=
  [16, 41, 14, 155, -200, -348, -333, 214, 455, -161, 2384, 4488, -3531, 695, 5880, 5697, -480,
    -2939, 716, -3964, 847, -383, -2623, -396, 55031, 48181]
private def FonesCol_17_4 : List Int :=
  [13, -2, 4, 183, -197, -29, 346, 288, 463, -754, 2504, 5442, -1384, -4099, -6535, -2594, 1359,
    764, -1884, -2084, -2642, -548, -3974, 1137, -34176, 12750]
private def FonesCol_17_5 : List Int :=
  [12, 68, 145, 50, 6, 106, 274, 805, -25, 950, -5570, -107, -6783, -1626, 451, -1871, 1786,
    2340, 706, -2004, 273, 876, -268, -5167, -31486, 13812]
private def FonesCol_17_6 : List Int :=
  [-2, -4, 0, 62, -4, 120, 239, 567, -191, 504, -1625, 500, 1754, 1258, -3813, 2681, 680, 4693,
    9167, -7684, 4252, -444, 1889, 3463, 113185, 100529]
private def FonesCol_17_7 : List Int :=
  [0, -10, 71, 1, -205, -90, 154, 231, -1788, 1552, 2803, -3097, -3176, 162, -2894, 3880, -1750,
    1472, -1728, -8442, 2909, 182, 32, 137, 22551, -158130]
private def FonesCol_17_8 : List Int :=
  [1, -9, 23, 23, -107, -84, 73, 417, -473, 213, 433, -701, 688, 1093, -210, -302, 2254, -6491,
    2123, -8956, 6870, 12739, -2, 5265, -134549, 63483]
private def FonesCol_17_9 : List Int :=
  [0, 13, 56, -13, -68, -296, 49, 406, 76, -545, 571, -2267, -139, -1855, 782, -5304, -439,
    -2720, -9903, -8340, 1791, -1184, 4835, -741, 111000, 102620]
private def FonesCol_17_10 : List Int :=
  [991, 338, 114, -641, 147, 1038, 3608, -74, 887, -1001, 289, -426, -198, 224, 250, 762, -584,
    -983, 244, 215, 165, -618, 260, -109, 886, 478]
private def FonesCol_17_11 : List Int :=
  [-26, -23, 15, 2726, -308, 309, 755, 92, -136, 932, -25, -813, -734, -548, -882, -1738, -4777,
    -7625, 5208, 1555, 4, -7698, 1605, 1161, 2491, 5151]
private def FonesCol_17_12 : List Int :=
  [32, -14, 15, 2662, -647, 369, 846, -759, 133, -1453, -81, -127, 923, 931, 1060, 2093, 5523,
    6700, -5159, -608, -635, 6628, -239, -2635, -2443, -4463]
private def FonesCol_17_13 : List Int :=
  [1, 63, 35, 78, -48, -388, 147, 3012, 2785, 3032, 790, -67, 1365, -979, -242, 1626, -22, -356,
    362, -285, -5919, 4330, 14408, -23436, -7271, -2319]
private def FonesCol_17_14 : List Int :=
  [2, -44, -3, 220, -70, 20, 136, 3592, 2802, 2708, -21, -946, 524, -505, 287, 872, 625, 1037,
    -3018, 3010, 3181, -568, -18215, 19731, 7133, 3123]
private def FonesCol_17_15 : List Int :=
  [13, 1836, 819, 106, 36, -17, -617, -552, -1334, 393, -2285, 335, 2150, -4374, -535, 5098,
    -1312, -2560, -3075, 258, 174, 959, -1783, 850, 3146, -510]
private def FonesCol_17_16 : List Int :=
  [1044, -250, -114, 596, -101, -976, -3446, 90, -837, 1048, -113, 231, 181, 43, -277, -1180,
    330, 751, 273, -29, -143, 133, -48, 273, -913, -291]
private def FonesCol_17_17 : List Int :=
  [-48, 1895, 566, 126, -12, -155, -503, 514, 867, -120, 2727, -495, -1672, 3842, 652, -5638,
    1723, 3136, 3865, 320, -26, -798, 630, 744, -3336, 774]
private def FonesCol_17_18 : List Int :=
  [4, 6, 50, -654, -2682, -160, 15, 138, -544, 358, -169, -943, 53, 795, -916, 1422, 8929, -4352,
    295, 1213, -2512, -8744, 751, -801, 1433, 8399]
private def FonesCol_17_19 : List Int :=
  [1, -16, 73, 30, -143, -113, 158, 3199, -2998, -2290, -124, 329, 887, 1708, -327, -491, -1810,
    -152, -799, 1319, 5388, -1807, -16864, -23091, -4838, 13203]
private def FonesCol_17_20 : List Int :=
  [1, 18, 32, 14, -236, -3292, 1114, -321, -664, -228, -642, -785, 408, 757, 297, -399, -2080,
    19, 1661, -4386, -16057, 3362, -10943, 3417, 1717, 8288]
private def FonesCol_17_21 : List Int :=
  [6, -787, 1805, -26, 53, 2, 39, 560, -657, -940, 1973, -1748, 279, -5306, 2815, -1219, 2232,
    2430, 6020, 473, 158, 261, -657, 855, -3026, 2721]
private def FonesCol_17_22 : List Int :=
  [5, 6, 48, -355, -2945, 326, -79, -321, 746, -245, -394, 695, 256, -776, 900, -1771, -8649,
    3459, 537, 736, 3474, 6645, 1703, 1776, -1121, -8523]
private def FonesCol_17_23 : List Int :=
  [1, 25, -38, 73, 7, 43, 113, 3998, -2848, -2323, -422, 901, -474, 896, -7, 650, -610, -128,
    -1050, 3145, -4603, 2018, 18152, 18080, 4401, -14365]
private def FonesCol_17_24 : List Int :=
  [1, 20, 29, 90, 77, -3882, 1348, -412, -195, 770, 53, 873, -56, -486, -187, -135, 957, 971,
    -899, 5758, 13702, -1543, 8293, 391, -1108, -8528]
private def FonesCol_17_25 : List Int :=
  [5, -605, 2042, -8, 90, 64, -105, -562, 819, 757, -1341, 1777, -71, 5485, -2425, 569, -1876,
    -1914, -4935, 141, -611, -417, 1640, 563, 2762, -2945]

private def FonesCol_17 (i : Fin dim_17) : List Int :=
  match i.1 with
  | 0 => FonesCol_17_0
  | 1 => FonesCol_17_1
  | 2 => FonesCol_17_2
  | 3 => FonesCol_17_3
  | 4 => FonesCol_17_4
  | 5 => FonesCol_17_5
  | 6 => FonesCol_17_6
  | 7 => FonesCol_17_7
  | 8 => FonesCol_17_8
  | 9 => FonesCol_17_9
  | 10 => FonesCol_17_10
  | 11 => FonesCol_17_11
  | 12 => FonesCol_17_12
  | 13 => FonesCol_17_13
  | 14 => FonesCol_17_14
  | 15 => FonesCol_17_15
  | 16 => FonesCol_17_16
  | 17 => FonesCol_17_17
  | 18 => FonesCol_17_18
  | 19 => FonesCol_17_19
  | 20 => FonesCol_17_20
  | 21 => FonesCol_17_21
  | 22 => FonesCol_17_22
  | 23 => FonesCol_17_23
  | 24 => FonesCol_17_24
  | _ => FonesCol_17_25

private def Dbig_17 : List ℕ := []

private def FbigCol_17_0 : List Int := []
private def FbigCol_17_1 : List Int := []
private def FbigCol_17_2 : List Int := []
private def FbigCol_17_3 : List Int := []
private def FbigCol_17_4 : List Int := []
private def FbigCol_17_5 : List Int := []
private def FbigCol_17_6 : List Int := []
private def FbigCol_17_7 : List Int := []
private def FbigCol_17_8 : List Int := []
private def FbigCol_17_9 : List Int := []
private def FbigCol_17_10 : List Int := []
private def FbigCol_17_11 : List Int := []
private def FbigCol_17_12 : List Int := []
private def FbigCol_17_13 : List Int := []
private def FbigCol_17_14 : List Int := []
private def FbigCol_17_15 : List Int := []
private def FbigCol_17_16 : List Int := []
private def FbigCol_17_17 : List Int := []
private def FbigCol_17_18 : List Int := []
private def FbigCol_17_19 : List Int := []
private def FbigCol_17_20 : List Int := []
private def FbigCol_17_21 : List Int := []
private def FbigCol_17_22 : List Int := []
private def FbigCol_17_23 : List Int := []
private def FbigCol_17_24 : List Int := []
private def FbigCol_17_25 : List Int := []

private def FbigCol_17 (i : Fin dim_17) : List Int :=
  match i.1 with
  | 0 => FbigCol_17_0
  | 1 => FbigCol_17_1
  | 2 => FbigCol_17_2
  | 3 => FbigCol_17_3
  | 4 => FbigCol_17_4
  | 5 => FbigCol_17_5
  | 6 => FbigCol_17_6
  | 7 => FbigCol_17_7
  | 8 => FbigCol_17_8
  | 9 => FbigCol_17_9
  | 10 => FbigCol_17_10
  | 11 => FbigCol_17_11
  | 12 => FbigCol_17_12
  | 13 => FbigCol_17_13
  | 14 => FbigCol_17_14
  | 15 => FbigCol_17_15
  | 16 => FbigCol_17_16
  | 17 => FbigCol_17_17
  | 18 => FbigCol_17_18
  | 19 => FbigCol_17_19
  | 20 => FbigCol_17_20
  | 21 => FbigCol_17_21
  | 22 => FbigCol_17_22
  | 23 => FbigCol_17_23
  | 24 => FbigCol_17_24
  | _ => FbigCol_17_25

private def blkVec_17_e0 : List (ℕ × Int) := [
  (0, 865195386740),
  (2, 41600820836),
  (3, (-35694019164 : Int)),
  (6, 58597112212),
  (8, 18853859432),
  (9, 19669250040),
  (12, (-19583441312 : Int)),
  (15, (-116000377680 : Int)),
  (16, 78048610548),
  (18, 414640783708),
  (44, 39046570544),
  (69, 1272728141712),
  (71, 967289944124),
  (72, 1856096239728),
  (79, 4346388872648),
  (90, 7709391224236),
  (91, 82147019256),
  (93, (-1671795706196 : Int)),
  (105, (-10127307237620 : Int)),
  (106, (-5067512907192 : Int)),
  (135, 50996785184),
  (136, (-107304129912 : Int)),
  (137, (-41427128912 : Int)),
  (179, 453829290256),
  (180, 402667369408),
  (181, (-894621900848 : Int)),
  (187, (-26422129960 : Int)),
  (188, (-69944200600 : Int)),
  (190, (-1652595309592 : Int)),
  (191, 1667712295064)
]

private def blkVec_17_e1 : List (ℕ × Int) := [
  (202, 1756112426648),
  (206, (-1785196293784 : Int)),
  (215, (-78130112864 : Int))
]

def blkVec_17 : IVec 8 :=
  ivecOfList (
    blkVec_17_e0
    ++ blkVec_17_e1)

set_option maxRecDepth 16384 in
private lemma blkVec_17_eq :
    accumBlockSplitRows dim_17 (List.finRange dim_17) gramInt_17
      denOne_17 FonesCol_17 Dbig_17 FbigCol_17 = blkVec_17 := by
  decide +kernel

private lemma blkLens_17_ok :
    (∀ i : Fin dim_17, (FonesCol_17 i).length = 26) ∧
    (∀ i : Fin dim_17, Dbig_17.length = (FbigCol_17 i).length) := by
  decide +kernel

lemma blkVec_17_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_17.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_17_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_17, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_17 i j, ic.1 < 256) ∧
      (normDen_17 : ℝ) * gramVal F H χ (eds_17 i) (legs_17 i)
        (eds_17 j) (legs_17 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_17 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_17 legs_17 normDen_17 kL_17 kR_17 legsL8_17 tsL8_17 trLen_17
      (hpair F) (gramRowFn_17 i.1) i (gramRowFn_17_ok i) j hij
  rw [← blkVec_17_eq]
  exact block_sos_int_split_nonneg F H χ hχ eds_17 legs_17 normDen_17 gramInt_17
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_17 26 FonesCol_17 blkLens_17_ok.1 Dbig_17 FbigCol_17 blkLens_17_ok.2

end Chaos.Fourth.WickJ4cData
