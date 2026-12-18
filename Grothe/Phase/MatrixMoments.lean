-- Grothe/Phase/MatrixMoments.lean
import Grothe.Phase.MatrixCertificate
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Analysis.InnerProductSpace.Basic

/-!
# From the spectral moments to the objective bound

The spectral laws can be different for every covariance eigenvector, on
both sides of the matrix. Each law has its own two moment identities,
whereas only the sum of the Stein inequalities is required. The spectral
reduction and Gaussian integration by parts are hypotheses here.
-/

namespace Grothe.Phase

open MeasureTheory MatrixCertificate

noncomputable section

/-- Scalar objective on a singular value. -/
def matrixPayoff (y : ℝ) : ℝ :=
  2*y*clip y - 2*(214/1000)*(clip y)^2 - y^2

/-- One spectral law and the two moments at a stationary point. -/
structure SpectralMoments (μ : Measure ℝ) (r : ℝ) : Prop where
  lower : 0 ≤ r
  upper : r ≤ 1
  support : ∀ᵐ y ∂μ, 0 ≤ y
  second : Integrable (fun y => y^2) μ
  first : Integrable (fun y => y*clip y) μ
  payoff : Integrable matrixPayoff μ
  primitive : Integrable (fun y => potential (y^2) knots) μ
  derivative : Integrable (fun y => slope (y^2) knots) μ
  second_eq : ∫ y, y^2 ∂μ = r
  first_eq : ∫ y, y*clip y ∂μ = r

theorem SpectralMoments.bound {μ : Measure ℝ} [IsProbabilityMeasure μ]
    {r : ℝ} (h : SpectralMoments μ r) :
    (∫ y, matrixPayoff y ∂μ) + r*(∫ y, slope (y^2) knots ∂μ) -
      (∫ y, potential (y^2) knots ∂μ) ≤ 375431/1000000 := by
  obtain ⟨u,v,henv⟩ := matrix_envelope h.lower h.upper
  have ha := h.payoff.add (h.derivative.const_mul r)
  have hb := ha.sub h.primitive
  have hc := (integrable_const (μ := μ) r).sub h.second
  have hd := (integrable_const (μ := μ) r).sub h.first
  have he := hb.add (hc.const_mul u)
  have hg := he.add (hd.const_mul v)
  have hi := integral_mono_ae hg (integrable_const (375431/1000000 : ℝ))
    (h.support.mono henv)
  rw [integral_add' he (hd.const_mul v),integral_add' hb (hc.const_mul u),
    integral_sub' ha h.primitive,integral_add' h.payoff (h.derivative.const_mul r),
    integral_const_mul,integral_const_mul,integral_const_mul,
    integral_sub' (integrable_const r) h.second,
    integral_sub' (integrable_const r) h.first,h.first_eq,h.second_eq] at hi
  simpa using hi

/-- Conditional objective bound. Only the averaged Gaussian inequality `stein`
is needed, so covariance eigenvectors on the left and right can be combined. -/
theorem matrix_objective {ι : Type*} [Fintype ι] (μ : ι → Measure ℝ)
    [∀ i, IsProbabilityMeasure (μ i)] (r : ι → ℝ)
    (h : ∀ i, SpectralMoments (μ i) (r i))
    (stein : (∑ i, ∫ y, potential (y^2) knots ∂μ i) ≤
      ∑ i, r i*(∫ y, slope (y^2) knots ∂μ i)) :
    (∑ i, ∫ y, matrixPayoff y ∂μ i) ≤ (Fintype.card ι : ℝ)*(375431/1000000) := by
  have hp := Finset.sum_le_sum (s := Finset.univ) (fun i _ => (h i).bound)
  rw [Finset.sum_sub_distrib,Finset.sum_add_distrib,Finset.sum_const,
    Finset.card_univ,nsmul_eq_mul] at hp
  linarith only [hp,stein]

private theorem primitive_chord {x y : ℝ} (h : x ≤ y) (ks : Knots) :
    2*(potential y ks - potential x ks) ≤ (y-x)*(slope x ks + slope y ks) := by
  induction ks with
  | nil => simp [potential,slope]
  | cons k ks ih =>
    obtain ⟨t,p⟩ := k
    let a : ℝ := (t/10^5 : ℝ)^2
    have hc : max 0 (a-x) - max 0 (a-y) ≤ y-x := by
      have hh := le_max_right (0 : ℝ) (a-y)
      have hh' := le_max_left (0 : ℝ) (a-y)
      rw [sub_le_iff_le_add, max_le_iff]
      constructor <;> linarith
    have hp := mul_le_mul_of_nonneg_right hc (show 0 ≤
        (p:ℝ)/10^10*(max 0 (a-x) + max 0 (a-y)) from
      mul_nonneg (by positivity) (add_nonneg (le_max_left _ _) (le_max_left _ _)))
    simp only [potential,slope]
    unfold a at hp
    linarith only [ih,hp]

/-- The diagonal uses the prescribed derivative. -/
def divided (x y : ℝ) (ks : Knots) : ℝ :=
  if x = y then slope x ks else (potential x ks - potential y ks)/(x-y)

/-- The divided-difference estimate for every nonnegative combination
of the squared positive parts, including repeated singular values. -/
theorem matrix_chord (x y : ℝ) (ks : Knots) :
    divided x y ks ≤ (slope x ks + slope y ks)/2 := by
  unfold divided
  split_ifs with h
  · rw [h]; linarith
  rcases lt_or_gt_of_ne h with h | h
  · rw [div_le_iff_of_neg (sub_neg.mpr h)]
    linarith only [primitive_chord h.le ks]
  · rw [div_le_iff₀ (sub_pos.mpr h)]
    linarith only [primitive_chord h.le ks]

/-- Row and column weights may differ. The two sides of the Hermite–Hadamard
bound therefore pair with different spectral measures. -/
theorem matrix_stein_sum {ι : Type*} [Fintype ι] (x : ι → ℝ) (w : ι → ι → ℝ)
    (hw : ∀ i j, 0 ≤ w i j) (ks : Knots) :
    2*(∑ i, ∑ j, w i j * divided (x i) (x j) ks) ≤
      (∑ i, (∑ j, w i j) * slope (x i) ks) +
      (∑ j, (∑ i, w i j) * slope (x j) ks) := by
  simp only [Finset.sum_mul,Finset.mul_sum]
  rw [Finset.sum_comm (f := fun j i => w i j * slope (x j) ks),
    ← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i _
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro j _
  linarith only [mul_le_mul_of_nonneg_left (matrix_chord (x i) (x j) ks) (hw i j)]

open scoped ComplexConjugate

/-- Convert the penalized objective on all rotated midpoints into a bilinear bound.
For orthogonal projections one can write the numerator with the projection on
just one argument. -/
theorem matrix_midpoint {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (P : H →ₗ[ℂ] H) (F G : H) (hF : ‖F‖ = 1) (hG : ‖G‖ = 1)
    (h : ∀ z : ℂ, ‖z‖ = 1 →
      let W := (1/2 : ℂ) • (F + z • G)
      ‖P W‖^2 - 2*(214/1000 : ℝ)*‖W‖^2 ≤ 375431/1000000) :
    ‖inner ℂ (P F) (P G) - (214/1000) * inner ℂ F G‖ / (1-214/1000) ≤
      196477/262000 := by
  let a := inner ℂ (P F) (P G) - (214/1000) * inner ℂ F G
  by_cases ha : a = 0
  · change ‖a‖ / _ ≤ _
    rw [ha,norm_zero]
    norm_num
  let z := conj a / (‖a‖:ℂ)
  have hn : ‖z‖ = 1 := by simp [z,ha]
  have hz : z*a = (‖a‖:ℂ) := by
    unfold z
    rw [div_mul_eq_mul_div, mul_comm, Complex.mul_conj']
    simp [sq,ha]
  have hs : (z * inner ℂ (P F) (P G)).re - 214/1000 * (z * inner ℂ F G).re = ‖a‖ := by
    have hh := congrArg Complex.re hz
    unfold a at hh ⊢
    rw [mul_sub,mul_left_comm z (214/1000),Complex.sub_re,Complex.ofReal_re] at hh
    simpa [Complex.mul_re] using hh
  have hp := h z hn
  dsimp only at hp
  have he := sq_nonneg ‖P F - z • P G‖
  have hh : ‖(1/2:ℂ)‖ = 1/2 := by norm_num
  rw [map_smul,map_add,map_smul,norm_smul,norm_smul,hh,mul_pow,mul_pow,norm_add_sq (𝕜 := ℂ),
    norm_add_sq (𝕜 := ℂ),inner_smul_right,inner_smul_right,
    norm_smul,norm_smul,hn,hG,hF] at hp
  rw [norm_sub_sq (𝕜 := ℂ),inner_smul_right,norm_smul,hn] at he
  change ‖a‖ / _ ≤ _
  simp only [RCLike.re_to_complex] at hp he
  rw [div_le_iff₀ (by norm_num)]
  linarith only [hp,he,hs]

end

end Grothe.Phase
