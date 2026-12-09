import Grothe.LowerAnalytic.HalfTiltHolomorphicRegular
import Grothe.LowerAnalytic.HalfTiltHolomorphicSecond

/-!
# Regularity of the radial second insertion

Each additional factor is either an elliptic polynomial or a continuous
scalar on the fixed compact interval. The envelopes for the first
insertion therefore give all differentiated integrals.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

open MeasureTheory Complex Filter
open scoped ComplexConjugate Topology

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow

variable {n : ℕ} (f : Flow n) {s : Set ℝ} {q : ℝ}

private theorem pos₂ {q : ℝ} (h : 1 ≤ q) : 0 < q := by linarith

private theorem scale₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q (_ : Sample n) ↦ (factor q : ℂ)) := by
  refine Regular.of_continuousOn hs ?_
  simp only [factor, ofReal_inv, ofReal_pow]
  exact ContinuousOn.inv₀ (by fun_prop) fun t ht ↦
    pow_ne_zero _ (ofReal_ne_zero.mpr (pos₂ (hl t ht)).ne')

variable (h : f.test.Bounded)
include h

theorem regular_G₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) : Regular s f.G₂ :=
  ((f.regular_G h hs hl).mul (scale₂ hs hl)).mul (f.regular_val hs f.P).conj

theorem regular_U₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.U₂ i) :=
  ((f.regular_U h hs hl i).mul (scale₂ hs hl)).mul (f.regular_val hs f.P).conj

theorem regular_B₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.B₂ i) := by
  have he := scale₂ (n := n) hs hl
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  exact (((f.regular_B h hs hl i).mul he).mul (f.regular_val hs f.P).conj).add
    (((f.regular_G h hs hl).mul he).mul hu.conj)

theorem regular_T₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.T₂ i) := by
  have he := scale₂ (n := n) hs hl
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  exact (((f.regular_T h hs hl i).mul he).mul (f.regular_val hs f.P).conj).add
    (((f.regular_U h hs hl i).mul he).mul hu.conj)

theorem regular_D₂ (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.D₂ i) := by
  have he := scale₂ (n := n) hs hl
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  have hv := f.regular_val hs (MvPolynomial.pderiv i (MvPolynomial.pderiv i f.P))
  exact ((((f.regular_D h hs hl i).mul he).mul (f.regular_val hs f.P).conj).add
    ((Regular.const 2).mul (((f.regular_B h hs hl i).mul he).mul hu.conj))).add
      (((f.regular_G h hs hl).mul he).mul hv.conj)

theorem regular_G₂' (hs : IsCompact s) (hl : ∀ t ∈ s, 1 < t) : Regular s f.G₂' := by
  have hl' : ∀ t ∈ s, 1 ≤ t := fun t ht ↦ (hl t ht).le
  have hr : Regular s (fun q (_ : Sample n) ↦ (factor' q : ℂ)) := by
    have ha : Continuous (fun q : ℝ ↦ -(3 * q ^ 2)) := by fun_prop
    have hb : Continuous (fun q : ℝ ↦ (q ^ 3) ^ 2) := by fun_prop
    have hc : ContinuousOn factor' s :=
      ha.continuousOn.div₀ hb.continuousOn fun t ht ↦
        pow_ne_zero 2 (pow_ne_zero 3 (pos₂ (hl' t ht)).ne')
    exact Regular.of_continuousOn hs (Complex.continuous_ofReal.comp_continuousOn hc)
  have hh := f.regular_val hs f.H
  have hp := f.regular_val hs f.P
  refine ((((hh.mul hr).mul (scale₂ hs hl')).mul (hp.conj.pow 2)).mul
    ((f.regular_psi h hs hl').add (f.regular_g h hs hl'))).add ?_
  refine Regular.sum Finset.univ (F := fun i q x ↦ f.V q x i * f.U₂ i q x +
    conj (f.V q x i) * f.B₂ i q x) fun i _ ↦ ?_
  have hv := Regular.speed hs hl f.w f.hw i
  exact (hv.mul (f.regular_U₂ h hs hl' i)).add (hv.conj.mul (f.regular_B₂ h hs hl' i))

theorem hasDerivAt_mean₂ (hq : 1 < q) :
    HasDerivAt (fun t ↦ ∫ x, f.G₂ t x ∂law n) (∫ x, f.G₂' q x ∂law n) q := by
  obtain ⟨r, hr, hrq⟩ := exists_between hq
  have hs : Set.Icc r (q + 1) ∈ 𝓝 q := Icc_mem_nhds hrq (by linarith)
  have hl : ∀ t ∈ Set.Icc r (q + 1), 1 < t := fun _ ht ↦ hr.trans_le ht.1
  have hg := f.regular_G₂ h isCompact_Icc (fun t ht ↦ (hl t ht).le)
  have hd := f.regular_G₂' h isCompact_Icc hl
  exact hg.bound.hasDerivAt_integral hd.bound hs hg.2 (hd.continuous (mem_of_mem_nhds hs))
    (fun x t ht ↦ f.hasDerivAt_G₂ (hl t ht) x)

end Grothe.LowerAnalytic.HalfTilt.Holomorphic.Flow
