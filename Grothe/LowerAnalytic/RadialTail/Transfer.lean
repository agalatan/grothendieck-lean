import Grothe.LowerAnalytic.Witness
import Grothe.LowerAnalytic.RadialTail.Mix
import Grothe.LowerAnalytic.RadialTail.Separation

/-!
# From a separation penalty to a finite-matrix bound

The perturbation adds ν times the identity before normalizing the first
eigenvalue. On a unimodular pair its cost is the mean separation of the two
phases. The scalar hypothesis below is in the units of the original cubic test.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

variable {n : ℕ} {f g : L2G n}

def meanSeparation (f g : L2G n) : ℝ :=
  ∫ x, separation (f x) (g x) ∂stdGaussian (n+n)

theorem separation_pair (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) :
    1 - 2*meanSeparation f g = (inner ℂ f g).re := by
  have hf' : ∀ᵐ x ∂stdGaussian (n+n), ‖f x‖ = 1 := hf
  have hg' : ∀ᵐ x ∂stdGaussian (n+n), ‖g x‖ = 1 := hg
  have hi : Integrable (fun x ↦ conj (f x)*g x) (stdGaussian (n+n)) := by
    refine (integrable_const (1 : ℝ)).mono' ?_ ?_
    · have hfm := (Lp.stronglyMeasurable f).measurable
      have hgm := (Lp.stronglyMeasurable g).measurable
      exact (show Measurable (fun x ↦ conj (f x)*g x) by fun_prop).aestronglyMeasurable
    filter_upwards [hf',hg'] with x hx hy
    simp [hx, hy]
  have h : (fun x ↦ separation (f x) (g x)) =ᵐ[stdGaussian (n+n)]
      fun x ↦ (1-(conj (f x)*g x).re)/2 := by
    filter_upwards [hf',hg'] with x hx hy
    exact separation_eq hx hy
  erw [meanSeparation, integral_congr_ae h, integral_div, integral_sub (integrable_const _) hi.re,
    integral_re hi, ← inner_L2]
  simp
  ring

def cubicWeight : ℝ := ((e : ℝ)-nu)/(1+nu)
def tailWeight : ℝ := (nu : ℝ)/(1+nu)

theorem normalize (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) :
    (1+(nu : ℝ))*(inner ℂ f (witness n cubicWeight tailWeight g)).re =
      (inner ℂ f (witness n e 0 g)).re - 2*nu*meanSeparation f g + nu := by
  have h := separation_pair hf hg
  simp only [witness, witnessOf_apply, inner_add_right, inner_sub_right,
    inner_smul_right, Complex.sub_re, Complex.add_re, Complex.mul_re,
    Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero, cubicWeight, tailWeight]
  norm_num [nu] at *
  linarith only [h]

def PairCap : Prop :=
  ∀ n : ℕ, 2 ≤ n → ∀ f ∈ Unimod (stdGaussian (n+n)), ∀ g ∈ Unimod (stdGaussian (n+n)),
    (inner ℂ f (witness n e 0 g)).re - 2*nu*meanSeparation f g ≤ target

theorem scalar_cap (h : PairCap) (hn : 2 ≤ n) :
    WitnessCap n cubicWeight tailWeight cap := by
  intro f hf g hg
  let w := inner ℂ f (witness n cubicWeight tailWeight g)
  let θ := Complex.exp (w.arg*Complex.I)
  have hθ : ‖θ⁻¹‖ = 1 := by simp [θ, Complex.norm_exp]
  have hu : θ⁻¹ • g ∈ Unimod (stdGaussian (n+n)) := by
    have hg' : ∀ᵐ x ∂stdGaussian (n+n), ‖g x‖ = 1 := hg
    show ∀ᵐ x ∂stdGaussian (n+n), ‖(θ⁻¹ • g) x‖ = 1
    filter_upwards [Lp.coeFn_smul θ⁻¹ g, hg'] with x hx hy
    rw [hx, Pi.smul_apply, norm_smul, hθ, hy, one_mul]
  have hw : θ⁻¹*w = ‖w‖ := by
    rw [inv_mul_eq_iff_eq_mul₀ (show θ ≠ 0 from Complex.exp_ne_zero _), mul_comm θ]
    exact (Complex.norm_mul_exp_arg_mul_I w).symm
  have hc := (normalize hf hu).trans_le (add_le_add (h n hn f hf _ hu) le_rfl)
  rw [map_smul, inner_smul_right, hw, Complex.ofReal_re] at hc
  change ‖w‖ ≤ (cap : ℝ)
  norm_num [target, cap, nu] at hc ⊢
  linarith only [hc]

theorem lower_of_pair_cap (h : PairCap) {K : ℝ} (hK : IsGrothendieckBound K) :
    100000000000/71313546549 ≤ K := by
  have hT := transferInputs_of_witnessCap (by norm_num [cubicWeight,e,nu])
    (by norm_num [tailWeight,nu]) 2 (fun _ hn ↦ scalar_cap h hn)
  refine le_trans ?_ (transfer_lower hT hK)
  norm_num [cap]

end Grothe.LowerAnalytic.RadialTail
