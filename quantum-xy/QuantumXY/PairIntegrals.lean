import QuantumXY.Parity
import QuantumXY.AngularCoefficients

/-! The two angular integrals computed on the open interval by the
exponential series and at the endpoints by collinearity. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Real

private lemma split_series {g : ℕ → ℝ} {a : ℝ} (h : HasSum g a) :
    ∃ b d, HasSum (fun n => g (2*n)) b ∧ HasSum (fun n => g (2*n+1)) d ∧ a = b+d := by
  have he : Summable (fun n : ℕ => g (2*n)) :=
    h.summable.comp_injective (i := fun n => 2*n) (by intro i j hij; dsimp at hij; omega)
  have ho : Summable (fun n : ℕ => g (2*n+1)) :=
    h.summable.comp_injective (i := fun n => 2*n+1) (by intro i j hij; dsimp at hij; omega)
  exact ⟨_,_,he.hasSum,ho.hasSum,h.unique (he.hasSum.even_add_odd ho.hasSum)⟩

private lemma difference {g : ℕ → ℝ} {a : ℝ} (h : HasSum g a) (x : ℝ) :
    HasSum (fun n => g (n+1)-x*g n) ((1-x)*a - g 0) := by
  have hs := (hasSum_nat_add_iff' 1).2 h
  rw [Finset.sum_range_one] at hs
  convert hs.sub (h.mul_left x) using 1
  ring

variable {t : ℝ}

private lemma signed_series (ht : |t| < 1) :
    HasSum (fun k : ℕ => raw (2*k+1)*t^(2*k+1))
      (∫ p, kernel t p * cosine p.1 p.2 ∂mu2) := by
  obtain ⟨b,d,he,ho,ha⟩ := split_series (expansion ht measurable_id (fun _ h => h))
  simp only [signed_even,mul_zero] at he
  have hb := he.unique (hasSum_zero (α := ℝ))
  rw [hb,zero_add] at ha
  change (∫ p, kernel t p * cosine p.1 p.2 ∂mu2) = d at ha
  rw [ha]
  convert ho using 1
  funext k
  rw [signed_odd,raw,mul_pow]
  ring

private lemma absolute_series (ht : |t| < 1) :
    HasSum (fun k : ℕ => raw (2*k)*t^(2*k))
      (∫ p, kernel t p * |cosine p.1 p.2| ∂mu2) := by
  obtain ⟨b,d,he,ho,ha⟩ := split_series
    (expansion ht (f := abs) continuous_abs.measurable (fun _ h => by rwa [abs_abs]))
  simp only [absolute_odd,mul_zero] at ho
  have hd := ho.unique (hasSum_zero (α := ℝ))
  rw [hd,add_zero] at ha
  rw [ha]
  convert he using 1
  funext k
  rw [absolute_even,raw,mul_pow]
  ring

theorem signed_interior (ht : |t| < 1) :
    (∫ p, sample t p ∂mu2) = signedMoment t := by
  have hs := difference (signed_series ht) (t^2)
  have ht' := abs_le.mp ht.le
  have hv := (hasSum_nat_add_iff' 1).2 (signed_phase.series t ht'.1 ht'.2)
  rw [Finset.sum_range_one] at hv
  have hd (k : ℕ) : raw (2*(k+1)+1)*t^(2*(k+1)+1) - t^2*(raw (2*k+1)*t^(2*k+1)) =
      π/4 * coeff (k+1) * t^(2*(k+1)+1) := by
    rw [raw_odd,raw_odd,coeff,show 2*(k+1)+1 = (2*k+1)+2 by omega,pow_add]
    push_cast
    field_simp
    ring
  simp_rw [hd] at hs
  have he := hs.unique hv
  rw [raw_odd 0] at he
  norm_num only [Nat.cast_zero, mul_zero, zero_add, one_pow, one_mul] at he
  have h := tilt ht measurable_id (fun _ h => h)
  simp only [id_eq] at h
  linarith only [he,h]

theorem absolute_interior (ht : |t| < 1) :
    (∫ p, |sample t p| ∂mu2) = absoluteMoment t := by
  have hs := difference (absolute_series ht) (t^2)
  have ht' := abs_le.mp ht.le
  have hv := absolute_phase t ht'.1 ht'.2
  have hd (k : ℕ) : raw (2*(k+1))*t^(2*(k+1)) - t^2*(raw (2*k)*t^(2*k)) =
      (absCoeff (k+1)-absCoeff k) * t^(2*(k+1)) := by
    rw [raw_even,raw_even,show 2*(k+1) = 2*k+2 by omega,pow_add]
    ring
  simp_rw [hd] at hs
  have he := hs.unique hv
  rw [raw_even,absCoeff, Nat.mul_zero,pow_zero,mul_one] at he
  rw [tilt ht (f := abs) continuous_abs.measurable (fun _ h => by rwa [abs_abs])]
  linarith only [he]

end QuantumXY.Gaussian
