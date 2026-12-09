import Grothe.LowerAnalytic.HalfTiltProjectionReflection
import Grothe.LowerAnalytic.HalfTiltProjectionRotation

/-!
# Real projections of both remote responses

The phase test is projected before the visible coordinate is integrated out.
The simultaneous rotation acts on the entire product law, so the two tests
need not be independent of the cubic.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Real Grothe.Lower
open scoped ComplexConjugate

variable {n : ℕ}

theorem projected_pair {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
    {W Z : Ω → ℂ} (hw : Measurable W) (hz : Measurable Z) (hi : Integrable Z μ)
    (ht : ∀ c : ℂ, ‖c‖ = 1 → ∃ T : Ω → Ω, MeasurePreserving T μ μ ∧
      ∀ᵐ p ∂μ, W (T p) = c * W p ∧ Z (T p) = c * Z p) :
    (∫ p, hre (W p) (Z p) / ‖W p‖ ∂μ) =
      π/2 * ∫ p, (Z p).re * Real.sign (W p).re ∂μ := by
  apply signed_projection hw hz hi
  intro c hc
  obtain ⟨T, hm, he⟩ := ht c hc
  let G (p : Ω) := (Z p).re * Real.sign (W p).re
  have hg : Measurable G := (Complex.continuous_re.measurable.comp hz).mul
    (projection_sign_measurable.comp (Complex.continuous_re.measurable.comp hw))
  have hh := integral_map hm.measurable.aemeasurable
    (hg.aestronglyMeasurable (μ := μ.map T))
  rw [hm.map_eq] at hh
  refine Eq.trans ?_ hh.symm
  refine integral_congr_ae ?_
  filter_upwards [he] with p hp
  dsimp only [G]
  rw [hp.1, hp.2]

theorem field_turn (a : TiltRow) {c : ℂ} (hc : ‖c‖ = 1) (u v z : ℂ) :
    projectionField a (c*u) (conj c*v) (c*z) = c * projectionField a u v z := by
  unfold projectionField
  rw [fB1_rot hc, fB2_rot, map_mul, starRingEnd_self_apply]
  linear_combination (c * v * fB2 z) * conj_mul_self_of_norm hc

private theorem projected_weight_int (a : TiltRow) (q x : L2G n) {U : ℂ → ℝ}
    (hi : Integrable U gaussC) :
    Integrable (fun y ↦ (x y).re * ∫ z,
      U z * Real.sign ((Lf a.l a.β z).re + (q y).re) ∂gaussC) (stdGaussian (n+n)) := by
  have hq := (Lp.stronglyMeasurable q).measurable
  have hm : Measurable (fun p : (Fin (n+n) → ℝ) × ℂ ↦
      (Lf a.l a.β p.2).re + (q p.1).re) :=
    ((Complex.continuous_re.comp (continuous_Lf _ _)).measurable.comp measurable_snd).add
      (Complex.continuous_re.measurable.comp (hq.comp measurable_fst))
  have hx : Integrable (fun y ↦ (x y).re) (stdGaussian (n+n)) :=
    ((Lp.memLp x).integrable one_le_two).re
  have hh := signed_int (hx.mul_prod hi) hm
  refine hh.integral_prod_left.congr (Filter.Eventually.of_forall fun y ↦ ?_)
  dsimp only
  rw [← integral_const_mul]
  exact integral_congr_ae (Filter.Eventually.of_forall fun z ↦ mul_assoc _ _ _)

theorem projectionOne_int (a : TiltRow) (q u : L2G n) :
    Integrable (fun y ↦ (u y).re * projectionOne a (q y).re) (stdGaussian (n+n)) :=
  projected_weight_int a q u projection_one_weight_int

theorem projectionTwo_int (a : TiltRow) (q v : L2G n) :
    Integrable (fun y ↦ (v y).re * projectionTwo a (q y).re) (stdGaussian (n+n)) :=
  projected_weight_int a q v (projection_two_weight_int a)

/-- The real parts of the remote tests are sufficient, with the exact half-turn factor. -/
theorem response_projection (a : TiltRow) {q u v : L2G n} (hq : q ∈ H21 n)
    (hu : u ∈ H10 n) (hv : v ∈ Kspace n 2) :
    response a q u v = π/2 *
      ((∫ y, (u y).re * projectionOne a (q y).re ∂stdGaussian (n+n)) +
       (∫ y, (v y).re * projectionTwo a (q y).re ∂stdGaussian (n+n))) := by
  let μ := (stdGaussian (n+n)).prod gaussC
  let W (p : (Fin (n+n) → ℝ) × ℂ) := Lf a.l a.β p.2 + q p.1
  let Z (p : (Fin (n+n) → ℝ) × ℂ) := projectionField a (u p.1) (v p.1) p.2
  have hq' := (Lp.memLp q).integrable one_le_two
  have hu' := (Lp.memLp u).integrable one_le_two
  have hv' := (Lp.memLp v).integrable one_le_two
  have hc : Integrable (fun y ↦ conj (v y)) (stdGaussian (n+n)) :=
    hv'.norm.mono' (Complex.continuous_conj.comp_aestronglyMeasurable hv'.1)
      (Filter.Eventually.of_forall fun _ ↦ by simp)
  have he := ((hu'.add (hc.const_mul ((a.ρ : ℝ) : ℂ))).div_const 2).comp_fst gaussC
  have hw : Integrable W μ :=
    ((integrable_Lf a.l a.β).comp_snd (stdGaussian (n+n))).add (hq'.comp_fst gaussC)
  have hz : Integrable Z μ :=
    ((hu'.mul_prod integrable_fB1).add (hv'.mul_prod integrable_fB2)).add he
  have hw' : Measurable W :=
    ((continuous_Lf _ _).measurable.comp measurable_snd).add
      ((Lp.stronglyMeasurable q).measurable.comp measurable_fst)
  have hz' : Measurable Z := by
    have hu'' := (Lp.stronglyMeasurable u).measurable
    have hv'' := (Lp.stronglyMeasurable v).measurable
    have hb := continuous_fB1.measurable
    have hd := continuous_fB2.measurable
    unfold Z projectionField
    fun_prop
  have h := projected_pair hw' hz' hz (by
    intro c hcn
    obtain ⟨T, hm, ht⟩ := projection_rotation hq hu hv hcn
    refine ⟨T, hm, ?_⟩
    filter_upwards [ht] with p hp
    dsimp only [W, Z]
    rw [hp.1, hp.2.1, hp.2.2.1, hp.2.2.2, Lf_rot hcn, field_turn a hcn, mul_add]
    exact ⟨rfl, rfl⟩)
  have hzre : Integrable (fun p ↦ (Z p).re) μ := hz.re
  have hsg : Integrable (fun p ↦ (Z p).re * Real.sign (W p).re) μ :=
    signed_int hzre (Complex.continuous_re.measurable.comp hw')
  rw [integral_prod _ (normalized_int hw hz), integral_prod _ hsg] at h
  rw [← integral_add (projectionOne_int a q u) (projectionTwo_int a q v)]
  refine Eq.trans h (congrArg (π/2 * ·) (integral_congr_ae ?_))
  filter_upwards with y
  simp only [W, Z, Complex.add_re]
  exact projection_reflection a (q y).re (u y) (v y)

end Grothe.LowerAnalytic.HalfTilt
