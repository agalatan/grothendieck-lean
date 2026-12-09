import Grothe.LowerAnalytic.HalfTiltHolomorphicSecondRegular
import Grothe.LowerAnalytic.HalfTiltHolomorphicSecondSpatial
import Grothe.LowerAnalytic.HalfTiltHolomorphicStein

/-!
# The second-insertion derivative in expectation

The elliptic-coordinate rotation and correction integrate to zero by
the two Gaussian Stein identities. This gives the polarized differential
identity at every interior scale before either endpoint is taken.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section
namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

open MeasureTheory Complex

variable {n : ℕ} (f : Flow n) (h : f.test.Bounded) {q : ℝ}

include h

private theorem remainders₂ (hq : 1 < q) (i : Fin n) :
    Integrable (f.remainder₂ i q) (law n) ∧ (∫ x, f.remainder₂ i q x ∂law n) = 0 := by
  have hs : IsCompact ({q} : Set ℝ) := isCompact_singleton
  have hl : ∀ t ∈ ({q} : Set ℝ), 1 ≤ t := fun t ht ↦ (Set.mem_singleton_iff.mp ht).symm ▸ hq.le
  have ht : q ∈ ({q} : Set ℝ) := Set.mem_singleton q
  have hg := f.regular_G₂ h hs hl
  have hu := f.regular_U₂ h hs hl i
  have hb := f.regular_B₂ h hs hl i
  have ht' := f.regular_T₂ h hs hl i
  have hd := f.regular_D₂ h hs hl i
  let a := major (f.w i) q
  let b := minor (f.w i) q
  have hx := Regular.fst (s := ({q} : Set ℝ)) i
  have hy := Regular.snd (s := ({q} : Set ℝ)) i
  have ha := Regular.const (n := n) (s := ({q} : Set ℝ)) (a : ℂ)
  have hc := Regular.const (n := n) (s := ({q} : Set ℝ)) (I * b)
  have hyGx := (hy.mul ((ha.mul hu).add (ha.mul hb))).integrable ht
  have hxGy := (hx.mul ((hc.mul hu).sub (hc.mul hb))).integrable ht
  have hr := integral_rotation i (f.G₂ q)
    (fun x ↦ alongX a (f.U₂ i q x) (f.B₂ i q x)) (fun x ↦ alongY b (f.U₂ i q x) (f.B₂ i q x))
    ((hy.mul hg).integrable ht) ((hx.mul hg).integrable ht) hyGx hxGy
    ((hx.mul (hy.mul hg)).integrable ht) (f.G₂_fst (q := q) i) (f.G₂_snd (q := q) i)
  have hi := integral_scale i a b (f.B₂ i q)
    (fun x ↦ alongX a (f.T₂ i q x) (f.D₂ i q x)) (fun x ↦ alongY b (f.T₂ i q x) (f.D₂ i q x))
    (hb.integrable ht) (((ha.mul ht').add (ha.mul hd)).integrable ht)
    (((hc.mul ht').sub (hc.mul hd)).integrable ht)
    ((hx.mul hb).integrable ht) ((hy.mul hb).integrable ht) (f.B₂_fst (q := q) i) (f.B₂_snd (q := q) i)
  have hcorr : Integrable (fun x ↦ correction (f.w i) q (x.1 i) (x.2 i) * f.B₂ i q x)
      (law n) := by
    have hc' := (((hx.mul (Regular.const (2 * (a : ℂ))⁻¹)).add
      (((Regular.const I).mul hy).mul (Regular.const (2 * (b : ℂ))⁻¹))).mul hb).integrable ht
    simpa only [correction, div_eq_mul_inv, a, b] using hc'
  have ha0 : 0 < a := major_pos _ hq.le
  have hb0 : 0 < b := minor_pos (f.hw i) hq
  simp only [recover_bar ha0 hb0] at hi
  have hrot := (hyGx.sub' hxGy).const_mul (rotation (f.w i) q)
  have hdif := hcorr.sub' (hd.integrable ht)
  refine ⟨hrot.sub hdif, ?_⟩
  unfold remainder₂ alongX alongY
  rw [integral_sub hrot hdif, integral_const_mul, integral_sub hcorr (hd.integrable ht)]
  rw [show (∫ x, correction (f.w i) q (x.1 i) (x.2 i) * f.B₂ i q x ∂law n) =
    ∫ x, f.D₂ i q x ∂law n from hi]
  unfold a b alongX alongY at hr
  unfold law
  rw [hr, mul_zero, sub_self, sub_zero]

/-- Differentiate the product with the second copy of Q⁻³ conj(P). -/
theorem mean_identity₂ (hq : 1 < q) :
    (q : ℂ) * (∫ x, f.G₂' q x ∂law n) = -(∫ x, f.source₂ q x ∂law n) := by
  have hs : IsCompact ({q} : Set ℝ) := isCompact_singleton
  have hl : ∀ t ∈ ({q} : Set ℝ), 1 < t := by simpa
  have ht : q ∈ ({q} : Set ℝ) := Set.mem_singleton q
  have hp := ((f.regular_G₂' h hs hl).integrable ht).const_mul (q : ℂ)
  have hi (i : Fin n) := (f.remainders₂ h hq i).1.const_mul (f.w i : ℂ)
  have hj := integrable_finsetSum Finset.univ (fun i _ ↦ hi i)
  have hz : (∫ x, ∑ i, (f.w i : ℂ) * f.remainder₂ i q x ∂law n) = 0 := by
    rw [integral_finsetSum _ (fun i _ ↦ hi i)]
    exact Finset.sum_eq_zero fun i _ ↦ by
      rw [integral_const_mul, (f.remainders₂ h hq i).2, mul_zero]
  rw [← integral_const_mul, ← sub_zero (∫ x, _ ∂law n), ← hz,
    ← integral_sub hp hj, ← integral_neg]
  refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
  exact sub_eq_of_eq_add (f.second_identity hq x)

/-- A form ready to integrate with respect to the reciprocal scale r = 1/Q. -/
theorem mean_derivative₂ {r : ℝ} (hr : 0 < r) (hr' : r < 1) :
    HasDerivAt (fun t ↦ ∫ x, f.G₂ t⁻¹ x ∂law n)
      ((r⁻¹ : ℝ) * (∫ x, f.source₂ r⁻¹ x ∂law n)) r := by
  have hq : 1 < r⁻¹ := (one_lt_inv₀ hr).mpr hr'
  have he := f.mean_identity₂ h hq
  have hi := (hasDerivAt_id' r).inv hr.ne'
  refine ((f.hasDerivAt_mean₂ h hq).scomp r hi).congr_deriv ?_
  rw [Complex.real_smul, ofReal_div, ofReal_neg, ofReal_pow, ofReal_one,
    ← neg_eq_iff_eq_neg.mpr he, ofReal_inv]
  ring

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
