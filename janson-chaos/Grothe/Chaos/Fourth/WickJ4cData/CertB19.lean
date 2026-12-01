import Grothe.Chaos.Fourth.WickJ4cData.CertB19S0
import Grothe.Chaos.Fourth.WickJ4cData.CertB19S1
import Grothe.Chaos.Fourth.WickJ4cData.CertB19S2

namespace Grothe.Chaos.Fourth.WickJ4cData

def blkVec_19 : IVec 8 :=
  IVec.add sliceVec_19_s0 (
  IVec.add sliceVec_19_s1 (
  sliceVec_19_s2))

private lemma rows_19_concat :
    (rows_19_s0 ++
    (rows_19_s1 ++
    rows_19_s2)) = List.finRange dim_19 := by
  decide +kernel

private lemma blkLens_19_ok :
    (∀ i : Fin dim_19, (FonesCol_19 i).length = 52) ∧
    (∀ i : Fin dim_19, Dbig_19.length = (FbigCol_19 i).length) := by
  decide +kernel

lemma blkVec_19_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_19.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_19_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_19, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_19 i j, ic.1 < 256) ∧
      (normDen_19 : ℝ) * gramVal F H χ (eds_19 i) (legs_19 i)
        (eds_19 j) (legs_19 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_19 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_19 legs_19 normDen_19 kL_19 kR_19 legsL8_19 tsL8_19 trLen_19
      (hpair F) (gramRowFn_19 i.1) i (gramRowFn_19_ok i) j hij
  have hnn := block_sos_int_split_nonneg F H χ hχ eds_19 legs_19 normDen_19 gramInt_19
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_19 52 FonesCol_19 blkLens_19_ok.1 Dbig_19 FbigCol_19 blkLens_19_ok.2
  rw [← rows_19_concat] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_19 legs_19 normDen_19 gramInt_19
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_19 legs_19 normDen_19 gramInt_19
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [sliceVec_19_s0_eq] at hnn
  rw [sliceVec_19_s1_eq] at hnn
  rw [sliceVec_19_s2_eq] at hnn
  unfold blkVec_19
  simp only [IVec.eval_add]
  exact hnn

end Grothe.Chaos.Fourth.WickJ4cData
