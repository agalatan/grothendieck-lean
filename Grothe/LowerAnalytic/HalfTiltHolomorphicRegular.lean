import Grothe.LowerAnalytic.HalfTiltHolomorphicGrowth

/-!
# Differentiating the polarized expectation

On compact parameter intervals a radial test with bounded first
and second derivatives has polynomial envelopes for all terms of the
interpolation. The scale derivative requires a compact subinterval of
the open range, so no inverse minor axis occurs at the real endpoint.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.HalfTilt.Holomorphic

open MeasureTheory Complex Filter
open scoped ComplexConjugate Topology

/-- Boundedness is only required on the physical half-line. -/
structure Test.Bounded (f : Test) : Prop where
  cont : Continuous f.ddg
  value : ∃ M : ℝ, ∀ t, 0 ≤ t → |f.g t| ≤ M * (1+t)
  first : ∃ M : ℝ, ∀ t, 0 ≤ t → |f.dg t| ≤ M
  second : ∃ M : ℝ, ∀ t, 0 ≤ t → |f.ddg t| ≤ M

namespace Flow

variable {n : ℕ} (f : Flow n) {s : Set ℝ} {q : ℝ}

theorem regular_val (hs : IsCompact s) (P : MvPolynomial (Fin n) ℂ) :
    Regular s (f.val P) :=
  Regular.eval (z := f.Z) P (Regular.ellipse hs f.w)

private theorem pos {q : ℝ} (h : 1 ≤ q) : 0 < q := by linarith

private theorem scale (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q (_ : Sample n) ↦ (factor q : ℂ)) := by
  refine Regular.of_continuousOn hs ?_
  simp only [factor, ofReal_inv, ofReal_pow]
  exact ContinuousOn.inv₀ (by fun_prop) fun t ht ↦
    pow_ne_zero _ (ofReal_ne_zero.mpr (pos (hl t ht)).ne')

private theorem test_bound (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t)
    {g : ℝ → ℝ} (hc : Continuous g) (hb : ∃ M : ℝ, ∀ t, 0 ≤ t → |g t| ≤ M) :
    Regular s (fun q x ↦ (g (factor q * ‖f.p q x‖^2) : ℂ)) := by
  obtain ⟨M, hM⟩ := hb
  refine ⟨Bound.of_le M ?_, ?_⟩
  · intro t ht x
    have := pos (hl t ht)
    rw [Complex.norm_real, Real.norm_eq_abs]
    exact hM _ (by unfold factor; positivity)
  · intro t ht
    have hp : Continuous (f.p t) := (f.regular_val hs f.P).continuous ht
    fun_prop

variable (h : f.test.Bounded)

include h

theorem bound_g (hl : ∀ t ∈ s, 1 ≤ t)
    (hb : Bound s (fun q x ↦ ((factor q * ‖f.p q x‖^2 : ℝ) : ℂ))) :
    Bound s (fun q x ↦ (f.test.g (factor q * ‖f.p q x‖^2) : ℂ)) := by
  obtain ⟨M, hM⟩ := h.value
  refine ((Bound.const (M : ℂ)).mul ((Bound.const 1).add hb)).mono fun q hq x ↦ ?_
  have hpos := pos (hl q hq)
  have ht : 0 ≤ factor q * ‖f.p q x‖^2 := by unfold factor; positivity
  rw [norm_mul, ← ofReal_one, ← ofReal_add, Complex.norm_real, Complex.norm_real,
    Complex.norm_real, Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_nonneg (add_nonneg zero_le_one ht)]
  exact (hM _ ht).trans (mul_le_mul_of_nonneg_right (le_abs_self _) (by positivity))

theorem regular_g (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q x ↦ (f.test.g (factor q * ‖f.p q x‖^2) : ℂ)) :=
  by
    have hp := f.regular_val hs f.P
    refine ⟨f.bound_g h hl ?_, ?_⟩
    · simp only [ofReal_mul, ofReal_pow, ← mul_conj']
      exact ((scale hs hl).mul (hp.mul hp.conj)).bound
    · intro t ht
      have hc : Continuous f.test.g :=
        continuous_iff_continuousAt.mpr fun z ↦ (f.test.first z).continuousAt
      have hv : Continuous (f.p t) := hp.continuous ht
      fun_prop

theorem regular_dg (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q x ↦ (f.test.dg (factor q * ‖f.p q x‖^2) : ℂ)) :=
  f.test_bound hs hl (continuous_iff_continuousAt.mpr fun t ↦ (f.test.second t).continuousAt)
    h.first

theorem regular_psi (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q x ↦ (f.test.psi (factor q * ‖f.p q x‖^2) : ℂ)) := by
  have hp := f.regular_val hs f.P
  simp only [Test.psi, ofReal_add, ofReal_mul, ofReal_pow, ← mul_conj']
  exact (f.regular_g h hs hl).add (((scale hs hl).mul (hp.mul hp.conj)).mul
    (f.regular_dg h hs hl))

theorem regular_kernel (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) :
    Regular s (fun q x ↦ (f.test.kernel (factor q * ‖f.p q x‖^2) : ℂ)) := by
  have hp := f.regular_val hs f.P
  simp only [Test.kernel, ofReal_add, ofReal_mul, ofReal_ofNat, ofReal_pow, ← mul_conj']
  exact ((Regular.const 2).mul (f.regular_dg h hs hl)).add
    (((scale hs hl).mul (hp.mul hp.conj)).mul (f.test_bound hs hl h.cont h.second))

theorem regular_G (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) : Regular s f.G :=
  (((f.regular_val hs f.H).mul (scale hs hl)).mul (f.regular_val hs f.P).conj).mul
    (f.regular_g h hs hl)

theorem regular_U (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.U i) := by
  have he := scale (n := n) hs hl
  have hp := (f.regular_val hs f.P).conj
  have hb := f.regular_val hs (MvPolynomial.pderiv i f.H)
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  exact (((hb.mul he).mul hp).mul (f.regular_g h hs hl)).add
    (((((f.regular_val hs f.H).mul (he.pow 2)).mul (hp.pow 2)).mul
      (f.regular_dg h hs hl)).mul hu)

theorem regular_B (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.B i) :=
  (((f.regular_val hs f.H).mul (scale hs hl)).mul (f.regular_psi h hs hl)).mul
    (f.regular_val hs (MvPolynomial.pderiv i f.P)).conj

theorem regular_T (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.T i) := by
  have he := scale (n := n) hs hl
  have hb := f.regular_val hs (MvPolynomial.pderiv i f.H)
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  exact (((hb.mul he).mul (f.regular_psi h hs hl)).add
    (((((f.regular_val hs f.H).mul (he.pow 2)).mul (f.regular_kernel h hs hl)).mul
      (f.regular_val hs f.P).conj).mul hu)).mul hu.conj

theorem regular_D (hs : IsCompact s) (hl : ∀ t ∈ s, 1 ≤ t) (i : Fin n) :
    Regular s (f.D i) := by
  have he := scale (n := n) hs hl
  have hu := f.regular_val hs (MvPolynomial.pderiv i f.P)
  have hv := f.regular_val hs (MvPolynomial.pderiv i (MvPolynomial.pderiv i f.P))
  have hh := f.regular_val hs f.H
  exact ((((hh.mul (he.pow 2)).mul (f.regular_val hs f.P)).mul
    (f.regular_kernel h hs hl)).mul (hu.conj.pow 2)).add
      (((hh.mul he).mul (f.regular_psi h hs hl)).mul hv.conj)

theorem regular_G' (hs : IsCompact s) (hl : ∀ t ∈ s, 1 < t) : Regular s f.G' := by
  have hl' : ∀ t ∈ s, 1 ≤ t := fun t ht ↦ (hl t ht).le
  have hr : Regular s (fun q (_ : Sample n) ↦ (factor' q : ℂ)) := by
    have ha : Continuous (fun q : ℝ ↦ -(3 * q ^ 2)) := by fun_prop
    have hb : Continuous (fun q : ℝ ↦ (q ^ 3) ^ 2) := by fun_prop
    have hc : ContinuousOn factor' s :=
      ha.continuousOn.div₀ hb.continuousOn fun t ht ↦
        pow_ne_zero 2 (pow_ne_zero 3 (pos (hl' t ht)).ne')
    exact Regular.of_continuousOn hs (Complex.continuous_ofReal.comp_continuousOn hc)
  refine ((((f.regular_val hs f.H).mul hr).mul (f.regular_val hs f.P).conj).mul
    (f.regular_psi h hs hl')).add ?_
  refine Regular.sum Finset.univ (F := fun i q x ↦ f.V q x i * f.U i q x +
    conj (f.V q x i) * f.B i q x) fun i _ ↦ ?_
  have hv := Regular.speed hs hl f.w f.hw i
  exact (hv.mul (f.regular_U h hs hl' i)).add (hv.conj.mul (f.regular_B h hs hl' i))

theorem hasDerivAt_mean (hq : 1 < q) :
    HasDerivAt (fun t ↦ ∫ x, f.G t x ∂law n) (∫ x, f.G' q x ∂law n) q := by
  obtain ⟨r, hr, hrq⟩ := exists_between hq
  have hs : Set.Icc r (q + 1) ∈ 𝓝 q := Icc_mem_nhds hrq (by linarith)
  have hl : ∀ t ∈ Set.Icc r (q + 1), 1 < t := fun _ ht ↦ hr.trans_le ht.1
  have hg := f.regular_G h isCompact_Icc (fun t ht ↦ (hl t ht).le)
  have hd := f.regular_G' h isCompact_Icc hl
  exact hg.bound.hasDerivAt_integral hd.bound hs hg.2 (hd.continuous (mem_of_mem_nhds hs))
    (fun x t ht ↦ f.hasDerivAt_G (hl t ht) x)

end Flow

end Grothe.LowerAnalytic.HalfTilt.Holomorphic
