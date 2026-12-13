import QuantumXY.Compact

/-! A rational variation of a maximizing vector family. Perturb each
vertex in an orthogonal copy of the ambient space, preserving unit norms
exactly. The coefficient at second order is the full dual quadratic form. -/
noncomputable section
namespace QuantumXY.Graph
open Filter Topology

variable {V H : Type*} [Fintype V] [NormedAddCommGroup H] [InnerProductSpace ℝ H]

private def vary (w f : V → H) (t : ℝ) (i : V) : WithLp 2 (H × H) :=
  WithLp.toLp 2 (((1-t^2*‖f i‖^2)/(1+t^2*‖f i‖^2)) • w i,
                 (2*t/(1+t^2*‖f i‖^2)) • f i)

private def slope (w f : V → H) (t : ℝ) (i j : V) :=
  (2*inner ℝ (f i) (f j)+(‖f i‖^2+‖f j‖^2)*corr w i j) /
    ((1+t^2*‖f i‖^2)*(1+t^2*‖f j‖^2))

omit [Fintype V] in
private lemma vary_eq (w f : V → H) (t : ℝ) (i j : V) :
    corr w i j - corr (vary w f t) i j = 2*t^2*slope w f t i j := by
  simp only [corr,vary,slope,WithLp.prod_inner_apply,
    real_inner_smul_left,real_inner_smul_right]
  field_simp
  ring

omit [Fintype V] in
private lemma vary_unit {w : V → H} (hw : ∀ i, ‖w i‖ = 1) (f : V → H) (t : ℝ) (i : V) :
    ‖vary w f t i‖ = 1 := by
  have h := vary_eq w f t i i
  have he : slope w f t i i = 0 := by
    unfold slope corr
    rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq,hw]
    ring
  rw [he,mul_zero] at h
  unfold corr at h
  rw [real_inner_self_eq_norm_sq,real_inner_self_eq_norm_sq,hw] at h
  nlinarith [norm_nonneg (vary w f t i)]

variable (G : Graph V)

private lemma slope_zero (w f : V → H) :
    G.arc (slope w f 0) = 2*G.form (G.localX w) f f := by
  let d := fun i j => ‖f i‖^2*corr w i j
  have hs : slope w f 0 = fun i j => 2*inner ℝ (f i) (f j) + d i j + d j i := by
    funext i j
    unfold slope d corr
    rw [real_inner_comm (w j) (w i)]
    ring
  have hd : G.arc d = mean G.μ (fun i => G.localX w i * inner ℝ (f i) (f i)) := by
    unfold arc d localX
    congr 1
    funext i
    rw [mean_mul,real_inner_self_eq_norm_sq,mul_comm]
  rw [hs,arc_add,arc_add,G.swap d,hd,arc_mul,form_expand]
  ring

/-- Dual positivity follows from optimality, by evaluating the continuous
difference quotient at zero. -/
theorem optimal_psd {w : V → EuclideanSpace ℝ V} (hw : ∀ i, ‖w i‖ = 1)
    (best : ∀ v : V → EuclideanSpace ℝ V, (∀ i, ‖v i‖ = 1) →
      G.arc (corr v) ≤ G.arc (corr w)) (f : V → EuclideanSpace ℝ V) :
    0 ≤ G.form (G.localX w) f f := by
  have nonneg : ∀ t : ℝ, 0 < t → 0 ≤ G.arc (slope w f t) := by
    intro t ht
    obtain ⟨z,hz,hinner⟩ := compress (vary w f t)
    have h := best z (fun i => (hz i).trans (vary_unit hw f t i))
    have he : corr z = corr (vary w f t) := by
      funext i j
      exact congrArg Neg.neg (hinner i j)
    rw [he] at h
    have hh := sub_nonneg.mpr h
    rw [← arc_sub] at hh
    simp only [vary_eq,arc_mul] at hh
    exact nonneg_of_mul_nonneg_right hh (by positivity : 0 < 2*t^2)
  have hc : Continuous (fun t => G.arc (slope w f t)) := by
    have hs : ∀ i j, Continuous (fun t => slope w f t i j) := by
      intro i j
      have hc : Continuous (fun t : ℝ => (1+t^2*‖f i‖^2)*(1+t^2*‖f j‖^2)) := by
        fun_prop
      have hn : ∀ t : ℝ, (1+t^2*‖f i‖^2)*(1+t^2*‖f j‖^2) ≠ 0 := by
        intro t
        positivity
      exact (continuous_const (y := 2*inner ℝ (f i) (f j)+(‖f i‖^2+‖f j‖^2)*corr w i j)).div hc hn
    unfold arc mean
    exact continuous_finsetSum _ (fun i _ => continuous_const.mul (continuous_finsetSum _
      (fun j _ => continuous_const.mul (hs i j))))
  have h := ge_of_tendsto ((hc.continuousAt (x := 0)).tendsto.mono_left
    (nhdsWithin_le_nhds (s := Set.Ioi (0 : ℝ)))) (eventually_mem_nhdsWithin.mono fun t ht => nonneg t ht)
  rw [slope_zero] at h
  linarith

end QuantumXY.Graph
