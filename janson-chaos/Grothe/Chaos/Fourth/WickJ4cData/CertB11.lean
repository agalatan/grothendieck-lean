import Grothe.Chaos.Fourth.WickJ4cData.CertB11S0
import Grothe.Chaos.Fourth.WickJ4cData.CertB11S1
import Grothe.Chaos.Fourth.WickJ4cData.CertB11S2
import Grothe.Chaos.Fourth.WickJ4cData.CertB11S3
import Grothe.Chaos.Fourth.WickJ4cData.CertB11S4

namespace Grothe.Chaos.Fourth.WickJ4cData

def blkVec_11 : IVec 8 :=
  IVec.add sliceVec_11_s0 (
  IVec.add sliceVec_11_s1 (
  IVec.add sliceVec_11_s2 (
  IVec.add sliceVec_11_s3 (
  sliceVec_11_s4))))

private lemma rows_11_concat :
    (rows_11_s0 ++
    (rows_11_s1 ++
    (rows_11_s2 ++
    (rows_11_s3 ++
    rows_11_s4)))) = List.finRange dim_11 := by
  decide +kernel

private lemma blkLens_11_ok :
    (∀ i : Fin dim_11, (FonesCol_11 i).length = 50) ∧
    (∀ i : Fin dim_11, Dbig_11.length = (FbigCol_11 i).length) := by
  decide +kernel

lemma blkVec_11_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_11.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_11_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_11, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_11 i j, ic.1 < 256) ∧
      (normDen_11 : ℝ) * gramVal F H χ (eds_11 i) (legs_11 i)
        (eds_11 j) (legs_11 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_11 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_11 legs_11 normDen_11 kL_11 kR_11 legsL8_11 tsL8_11 trLen_11
      (hpair F) (gramRowFn_11 i.1) i (gramRowFn_11_ok i) j hij
  have hnn := block_sos_int_split_nonneg F H χ hχ eds_11 legs_11 normDen_11 gramInt_11
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_11 50 FonesCol_11 blkLens_11_ok.1 Dbig_11 FbigCol_11 blkLens_11_ok.2
  rw [← rows_11_concat] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_11 legs_11 normDen_11 gramInt_11
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_11 legs_11 normDen_11 gramInt_11
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_11 legs_11 normDen_11 gramInt_11
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_11 legs_11 normDen_11 gramInt_11
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [sliceVec_11_s0_eq] at hnn
  rw [sliceVec_11_s1_eq] at hnn
  rw [sliceVec_11_s2_eq] at hnn
  rw [sliceVec_11_s3_eq] at hnn
  rw [sliceVec_11_s4_eq] at hnn
  unfold blkVec_11
  simp only [IVec.eval_add]
  exact hnn

end Grothe.Chaos.Fourth.WickJ4cData
