import Chaos.Core.Gaussian

/-!
# Polynomial representatives of finite-dimensional Wiener chaos

Each fixed-degree Hermite family is finite, so its linear span is already closed in
`L²`. The polynomial generator agrees pointwise with the analytic generator on each
Hermite product. Span induction then provides an eigenpolynomial representative.

Agent-ID: codex-4db8 · #1203
-/

open MeasureTheory MvPolynomial Chaos.GaussianHilbertCompat

namespace Chaos.Core

variable {n d : ℕ}

private noncomputable def hermiteProduct (α : Fin n → ℕ) : MvPolynomial (Fin n) ℝ :=
  ∏ i, Polynomial.aeval (X i : MvPolynomial (Fin n) ℝ)
    ((Polynomial.hermite (α i)).map (Int.castRingHom ℝ))

private lemma eval_hermiteProduct (α : Fin n → ℕ) :
    (fun x ↦ eval x (hermiteProduct α)) = hermiteMultiEval α := by
  funext x
  rw [hermiteProduct, map_prod, hermiteMultiEval]
  refine Finset.prod_congr rfl fun i _ ↦ ?_
  let p := (Polynomial.hermite (α i)).map (Int.castRingHom ℝ)
  change MvPolynomial.aeval x (Polynomial.aeval (X i : MvPolynomial (Fin n) ℝ) p) =
    p.eval (x i)
  rw [← Polynomial.aeval_algHom_apply, MvPolynomial.aeval_X]
  rfl

private lemma hermiteProduct_chaos (α : Fin n → ℕ) :
    WienerChaos (MultiIndex.totalDegree α) (hermiteProduct α) := by
  have he : ouL (hermiteProduct α) =
      -((MultiIndex.totalDegree α : MvPolynomial (Fin n) ℝ) * hermiteProduct α) := by
    apply MvPolynomial.funext
    intro x
    have hx : eval x (hermiteProduct α) = hermiteMultiEval α x :=
      congrFun (eval_hermiteProduct α) x
    rw [← ouGenerator_eval_eq_ouL, eval_hermiteProduct, ouGenerator_hermiteMultiEval,
      map_neg, map_mul, map_natCast, hx, neg_mul]
  by_cases hz : hermiteProduct α = 0
  · rw [hz]
    exact WienerChaos.zero _
  exact ⟨(totalDegree_eq_of_ouL_eig he hz).le, he⟩

/-- Every member of the closed Hermite chaos in finitely many Gaussian variables
has a polynomial representative satisfying the exact eigenvalue equation. -/
theorem exists_polynomial_of_mem_wienerChaos
    {f : Lp ℝ 2 (GaussianHilbertCompat.stdGaussianFin n)}
    (hf : f ∈ GaussianHilbertCompat.wienerChaos n d) :
    ∃ F : MvPolynomial (Fin n) ℝ, WienerChaos d F ∧ (fun x ↦ eval x F) =ᵐ[stdGaussian n] f := by
  classical
  let S : Set (Lp ℝ 2 (stdGaussianFin n)) :=
    {g | ∃ α : Fin n → ℕ, MultiIndex.totalDegree α = d ∧ g = hermiteMultiLp α}
  have hs : S.Finite := by
    refine (Set.finite_range (fun b : Fin n → Fin (d + 1) ↦
      hermiteMultiLp (fun i ↦ (b i).val))).subset ?_
    rintro g ⟨α, hα, rfl⟩
    have hle (i : Fin n) : α i ≤ d := by
      rw [← hα, MultiIndex.totalDegree]
      exact Finset.single_le_sum (f := α) (fun _ _ ↦ Nat.zero_le _) (Finset.mem_univ i)
    exact ⟨fun i ↦ ⟨α i, Nat.lt_succ_of_le (hle i)⟩, rfl⟩
  have : FiniteDimensional ℝ (Submodule.span ℝ S) := FiniteDimensional.span_of_finite ℝ hs
  change f ∈ (Submodule.span ℝ S).topologicalClosure at hf
  rw [(Submodule.span ℝ S).isClosed_of_finiteDimensional.submodule_topologicalClosure_eq] at hf
  rw [stdGaussian_eq_stdGaussianFin]
  refine Submodule.span_induction (p := fun (g : Lp ℝ 2 (stdGaussianFin n)) _ ↦ ∃ F : MvPolynomial (Fin n) ℝ,
    WienerChaos d F ∧ (fun x ↦ eval x F) =ᵐ[stdGaussianFin n] g) ?_ ?_ ?_ ?_ hf
  · rintro g ⟨α, hα, rfl⟩
    refine ⟨hermiteProduct α, hα ▸ hermiteProduct_chaos α, ?_⟩
    rw [eval_hermiteProduct]
    exact (hermiteMultiLp_coeFn α).symm
  · refine ⟨0, WienerChaos.zero d, ?_⟩
    simp only [map_zero]
    exact (Lp.coeFn_zero ℝ 2 (stdGaussianFin n)).symm
  · rintro g h _ _ ⟨P, hP, hg⟩ ⟨Q, hQ, hh⟩
    refine ⟨P + Q, hP.add hQ, ?_⟩
    filter_upwards [hg, hh, Lp.coeFn_add g h] with x hx hy hz
    simp only [Pi.add_apply, map_add] at hz ⊢
    rw [hx, hy, hz]
  · rintro a g _ ⟨P, hP, hg⟩
    refine ⟨C a * P, hP.const_mul a, ?_⟩
    filter_upwards [hg, Lp.coeFn_smul a g] with x hx hy
    simp only [Pi.smul_apply, smul_eq_mul, map_mul, eval_C] at hy ⊢
    rw [hx, hy]

/-- The eigenpolynomial and closed Hermite definitions agree on every polynomial. -/
theorem mem_wienerChaos_iff_chaos (F : MvPolynomial (Fin n) ℝ) :
    (memLp_eval F).toLp (fun x ↦ eval x F) ∈ wienerChaos n d ↔ WienerChaos d F := by
  refine ⟨fun hf ↦ ?_, fun hF ↦ hF.toLp_mem_wienerChaos⟩
  obtain ⟨G, hG, he⟩ := exists_polynomial_of_mem_wienerChaos hf
  let _ : (ProbabilityTheory.gaussianReal 0 1).IsOpenPosMeasure :=
    (ProbabilityTheory.gaussianReal_absolutelyContinuous' 0 one_ne_zero).isOpenPosMeasure
  let _ : Measure.IsOpenPosMeasure (stdGaussian n) := by
    unfold stdGaussian
    infer_instance
  have ha := he.trans (MemLp.coeFn_toLp (memLp_eval F))
  have hg := Measure.eq_of_ae_eq ha (MvPolynomial.continuous_eval G) (MvPolynomial.continuous_eval F)
  have heq : G = F := MvPolynomial.funext fun x ↦ congrFun hg x
  rwa [← heq]

end Chaos.Core
