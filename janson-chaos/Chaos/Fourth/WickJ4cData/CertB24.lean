import Chaos.Fourth.WickJ4cData.CertBase
import Chaos.Fourth.WickJ4cData.Orb3
import Chaos.Fourth.WickJ4cData.Gram13

namespace Chaos.Fourth.WickJ4cData

private def gramRowFn_24 (i j : ℕ) : List (ℕ × Int) :=
  gramSliceFn_24_0_10 i j

private def gramInt_24 (i j : Fin dim_24) : List (ℕ × Int) :=
  gramRowFn_24 i.1 j.1

private lemma gramRowFn_24_ok (i : Fin dim_24) :
    checkGramRow q_24 dim_24 kL_24 kR_24 legsL8_24 tsL8_24 trLen_24
      (gramRowFn_24 i.1) i = true := by
  exact gramSlice_24_0_10_ok i (by omega) i.2

private def denOne_24 : ℕ := 1

private def FonesCol_24_0 : List Int :=
  [1723, 222, -9844, -463, 2733, -2461, 62, -2568, 14106, -33560]
private def FonesCol_24_1 : List Int :=
  [6394, -2192, 2664, 537, 2077, 547, -2179, -356, 24068, 18444]
private def FonesCol_24_2 : List Int :=
  [-701, -221, 2213, -1013, 5928, -15066, -1773, 5405, 43240, -95950]
private def FonesCol_24_3 : List Int :=
  [-630, 145, -271, -6115, -1104, 226, 2944, 939, 145707, 115211]
private def FonesCol_24_4 : List Int :=
  [-10, 72, 620, 551, -3078, 7865, 438, -4563, 85925, -196401]
private def FonesCol_24_5 : List Int :=
  [-719, 443, -521, 12139, 853, -511, -4336, 2901, 72710, 57632]
private def FonesCol_24_6 : List Int :=
  [914, 226, -584, 93, -13315, -8484, -6915, -4371, -449, -2334]
private def FonesCol_24_7 : List Int :=
  [851, 5797, 1352, 349, 2220, -1667, 1776, -29018, 2562, 12929]
private def FonesCol_24_8 : List Int :=
  [-931, -506, -121, -2856, 3260, 3502, -22916, -6382, 1733, 9371]
private def FonesCol_24_9 : List Int :=
  [1338, 6187, 157, -1125, -476, 1841, -3885, 26809, -2281, -11482]

private def FonesCol_24 (i : Fin dim_24) : List Int :=
  match i.1 with
  | 0 => FonesCol_24_0
  | 1 => FonesCol_24_1
  | 2 => FonesCol_24_2
  | 3 => FonesCol_24_3
  | 4 => FonesCol_24_4
  | 5 => FonesCol_24_5
  | 6 => FonesCol_24_6
  | 7 => FonesCol_24_7
  | 8 => FonesCol_24_8
  | _ => FonesCol_24_9

private def Dbig_24 : List ℕ := []

private def FbigCol_24_0 : List Int := []
private def FbigCol_24_1 : List Int := []
private def FbigCol_24_2 : List Int := []
private def FbigCol_24_3 : List Int := []
private def FbigCol_24_4 : List Int := []
private def FbigCol_24_5 : List Int := []
private def FbigCol_24_6 : List Int := []
private def FbigCol_24_7 : List Int := []
private def FbigCol_24_8 : List Int := []
private def FbigCol_24_9 : List Int := []

private def FbigCol_24 (i : Fin dim_24) : List Int :=
  match i.1 with
  | 0 => FbigCol_24_0
  | 1 => FbigCol_24_1
  | 2 => FbigCol_24_2
  | 3 => FbigCol_24_3
  | 4 => FbigCol_24_4
  | 5 => FbigCol_24_5
  | 6 => FbigCol_24_6
  | 7 => FbigCol_24_7
  | 8 => FbigCol_24_8
  | _ => FbigCol_24_9

private def blkVec_24_e0 : List (ℕ × Int) := [
  (0, 388303041454),
  (2, 11594313330),
  (3, (-10930875818 : Int)),
  (6, 7236756220),
  (8, 7236756220),
  (9, (-29396360440 : Int)),
  (12, 16852104124),
  (15, (-21934936440 : Int)),
  (16, 13371305196),
  (18, (-207544320510 : Int)),
  (44, 28133879794),
  (69, (-647749419920 : Int)),
  (71, (-735279565606 : Int)),
  (72, (-1436486198452 : Int)),
  (79, (-2720991603956 : Int)),
  (90, 3426615084542),
  (91, 29874279258),
  (93, 210962251778),
  (105, 1154482821554),
  (106, 567687909116),
  (135, (-62040061602 : Int)),
  (136, (-54690971492 : Int)),
  (137, 64693811650),
  (179, 109390953672),
  (180, 134920499184),
  (181, (-237015121752 : Int)),
  (187, (-4141877784 : Int)),
  (188, (-17781313608 : Int)),
  (190, (-427547832024 : Int)),
  (191, 442157593272)
]

private def blkVec_24_e1 : List (ℕ × Int) := [
  (202, 446751371856),
  (206, (-432124511568 : Int)),
  (215, (-14609761248 : Int))
]

def blkVec_24 : IVec 8 :=
  ivecOfList (
    blkVec_24_e0
    ++ blkVec_24_e1)

set_option maxRecDepth 16384 in
private lemma blkVec_24_eq :
    accumBlockSplitRows dim_24 (List.finRange dim_24) gramInt_24
      denOne_24 FonesCol_24 Dbig_24 FbigCol_24 = blkVec_24 := by
  decide +kernel

private lemma blkLens_24_ok :
    (∀ i : Fin dim_24, (FonesCol_24 i).length = 10) ∧
    (∀ i : Fin dim_24, Dbig_24.length = (FbigCol_24 i).length) := by
  decide +kernel

lemma blkVec_24_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_24.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_24_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_24, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_24 i j, ic.1 < 256) ∧
      (normDen_24 : ℝ) * gramVal F H χ (eds_24 i) (legs_24 i)
        (eds_24 j) (legs_24 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_24 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_24 legs_24 normDen_24 kL_24 kR_24 legsL8_24 tsL8_24 trLen_24
      (hpair F) (gramRowFn_24 i.1) i (gramRowFn_24_ok i) j hij
  rw [← blkVec_24_eq]
  exact block_sos_int_split_nonneg F H χ hχ eds_24 legs_24 normDen_24 gramInt_24
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_24 10 FonesCol_24 blkLens_24_ok.1 Dbig_24 FbigCol_24 blkLens_24_ok.2

end Chaos.Fourth.WickJ4cData
