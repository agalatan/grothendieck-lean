import Grothe.Chaos.Fourth.WickJ4cData.CertB12S0
import Grothe.Chaos.Fourth.WickJ4cData.CertB12S1

namespace Grothe.Chaos.Fourth.WickJ4cData

def blkVec_12 : IVec 8 :=
  IVec.add sliceVec_12_s0 (
  sliceVec_12_s1)

private lemma rows_12_concat :
    (rows_12_s0 ++
    rows_12_s1) = List.finRange dim_12 := by
  decide +kernel

private lemma blkLens_12_ok :
    (∀ i : Fin dim_12, (FonesCol_12 i).length = 24) ∧
    (∀ i : Fin dim_12, Dbig_12.length = (FbigCol_12 i).length) := by
  decide +kernel

lemma blkVec_12_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_12.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_12_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_12, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_12 i j, ic.1 < 256) ∧
      (normDen_12 : ℝ) * gramVal F H χ (eds_12 i) (legs_12 i)
        (eds_12 j) (legs_12 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_12 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_12 legs_12 normDen_12 kL_12 kR_12 legsL8_12 tsL8_12 trLen_12
      (hpair F) (gramRowFn_12 i.1) i (gramRowFn_12_ok i) j hij
  have hnn := block_sos_int_split_nonneg F H χ hχ eds_12 legs_12 normDen_12 gramInt_12
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_12 24 FonesCol_12 blkLens_12_ok.1 Dbig_12 FbigCol_12 blkLens_12_ok.2
  rw [← rows_12_concat] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_12 legs_12 normDen_12 gramInt_12
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [sliceVec_12_s0_eq] at hnn
  rw [sliceVec_12_s1_eq] at hnn
  unfold blkVec_12
  simp only [IVec.eval_add]
  exact hnn

end Grothe.Chaos.Fourth.WickJ4cData
