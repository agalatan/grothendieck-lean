import QuantumXY.PairIntegrals

/-! The boundary of the correlation interval. No use of an exponential
density at a singular covariance is necessary. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory

lemma first_nonzero : ∀ᵐ p ∂mu2, p.1 ≠ 0 :=
  Measure.quasiMeasurePreserving_fst.ae nonzero

variable {t : ℝ}

lemma boundary (ht : |t| = 1) : ∀ᵐ p ∂mu2, sample t p = t := by
  have hs : t^2 = 1 := by rw [← sq_abs,ht,one_pow]
  filter_upwards [first_nonzero] with p hp
  rw [sample,hs,sub_self,Real.sqrt_zero,zero_smul,add_zero,cosine,real_inner_smul_right,
    real_inner_self_eq_norm_sq,norm_smul,Real.norm_eq_abs,ht,one_mul,← sq,
    mul_div_cancel_right₀ _ (by positivity : ‖p.1‖^2 ≠ 0)]

lemma signed_boundary (ht : |t| = 1) : signedMoment t = t := by
  have hs : t^2 = 1 := by rw [← sq_abs,ht,one_pow]
  unfold signedMoment
  have he (k : ℕ) : t^(2*k+1) = t := by rw [pow_succ,pow_mul,hs,one_pow,one_mul]
  simp_rw [he]
  exact (signed_sum.mul_right t).tsum_eq.trans (one_mul _)

lemma absolute_boundary (ht : |t| = 1) : absoluteMoment t = 1 := by
  have hs : t^2 = 1 := by rw [← sq_abs,ht,one_pow]
  unfold absoluteMoment
  simp only [pow_mul,hs,one_pow,mul_one,abs_sum.tsum_eq]
  ring

theorem signed_eq (ht : |t| ≤ 1) :
    (∫ p, sample t p ∂mu2) = signedMoment t := by
  rcases ht.eq_or_lt with he | hl
  · rw [integral_congr_ae (g := fun _ => t) (boundary he),integral_const,
      probReal_univ,one_smul,signed_boundary he]
  exact signed_interior hl

theorem absolute_eq (ht : |t| ≤ 1) :
    (∫ p, |sample t p| ∂mu2) = absoluteMoment t := by
  rcases ht.eq_or_lt with he | hl
  · have hh : (fun p => |sample t p|) =ᵐ[mu2] (fun _ => |t|) :=
      (boundary he).mono fun _ h => congrArg abs h
    rw [integral_congr_ae hh,integral_const,probReal_univ,one_smul,he,absolute_boundary he]
  exact absolute_interior hl

end QuantumXY.Gaussian
