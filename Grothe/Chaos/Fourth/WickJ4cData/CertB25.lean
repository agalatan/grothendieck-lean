import Grothe.Chaos.Fourth.WickJ4cData.CertB25S0
import Grothe.Chaos.Fourth.WickJ4cData.CertB25S1

namespace Grothe.Chaos.Fourth.WickJ4cData

def blkVec_25 : IVec 8 :=
  IVec.add sliceVec_25_s0 (
  sliceVec_25_s1)

private lemma rows_25_concat :
    (rows_25_s0 ++
    rows_25_s1) = List.finRange dim_25 := by
  decide +kernel

private lemma blkLens_25_ok :
    (∀ i : Fin dim_25, (FonesCol_25 i).length = 50) ∧
    (∀ i : Fin dim_25, Dbig_25.length = (FbigCol_25 i).length) := by
  decide +kernel

lemma blkVec_25_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ blkVec_25.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  obtain ⟨H, hfin, χ, hχ, hpair⟩ := block_25_setup rawRoot (fun F ↦ rawRoot_sound F)
  have hrow : ∀ i j : Fin dim_25, i.1 ≤ j.1 →
      (∀ ic ∈ gramInt_25 i j, ic.1 < 256) ∧
      (normDen_25 : ℝ) * gramVal F H χ (eds_25 i) (legs_25 i)
        (eds_25 j) (legs_25 j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt_25 i j) :=
    fun i j hij ↦ checkGramRow_sound F H χ hχ
      eds_25 legs_25 normDen_25 kL_25 kR_25 legsL8_25 tsL8_25 trLen_25
      (hpair F) (gramRowFn_25 i.1) i (gramRowFn_25_ok i) j hij
  have hnn := block_sos_int_split_nonneg F H χ hχ eds_25 legs_25 normDen_25 gramInt_25
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)
    denOne_25 50 FonesCol_25 blkLens_25_ok.1 Dbig_25 FbigCol_25 blkLens_25_ok.2
  rw [← rows_25_concat] at hnn
  rw [eval_accumBlockSplitRows_append F H χ eds_25 legs_25 normDen_25 gramInt_25
    (fun i j hij ↦ (hrow i j hij).1) (fun i j hij ↦ (hrow i j hij).2)] at hnn
  rw [sliceVec_25_s0_eq] at hnn
  rw [sliceVec_25_s1_eq] at hnn
  unfold blkVec_25
  simp only [IVec.eval_add]
  exact hnn

end Grothe.Chaos.Fourth.WickJ4cData
