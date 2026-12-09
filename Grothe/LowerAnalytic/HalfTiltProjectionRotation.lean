import Grothe.LowerAnalytic.Frame
import Grothe.LowerAnalytic.FibreRot

/-!
# Simultaneous rotation of the visible and remote Gaussians

A scalar unitary on the remote coordinates acts by its scalar on the full
charge-one space. It acts by the conjugate scalar on the conjugated linear
test. These almost-everywhere identities hold jointly under the product law.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Set
open scoped ComplexConjugate

noncomputable section

variable {n : ℕ} {c : ℂ}

private def scalarFrame (n : ℕ) (hc : ‖c‖ = 1) :
    EuclideanSpace ℂ (Fin n) ≃ₗᵢ[ℂ] EuclideanSpace ℂ (Fin n) where
  toLinearEquiv := LinearEquiv.smulOfNeZero ℂ _ c (by rintro rfl; simp at hc)
  norm_map' x := by
    change ‖c • x‖ = ‖x‖
    rw [norm_smul, hc, one_mul]

private theorem coordinate_turn (hc : ‖c‖ = 1) (j : Fin n) (x : Fin (n+n) → ℝ) :
    zc n j (Phi (scalarFrame n hc) x) = c * zc n j x := by
  rw [zc_Phi]
  rfl

private theorem turns_span {S : Set (L2G n)} {k : ℂ} (hc : ‖c‖ = 1)
    (h : ∀ F ∈ S, ∃ f : (Fin (n+n) → ℝ) → ℂ, ⇑F =ᵐ[stdGaussian (n+n)] f ∧
      ∀ x, f (Phi (scalarFrame n hc) x) = k * f x)
    {F : L2G n} (hF : F ∈ Submodule.span ℂ S) :
    ∀ᵐ x ∂stdGaussian (n+n), F (Phi (scalarFrame n hc) x) = k * F x := by
  let W := scalarFrame n hc
  have he : Submodule.span ℂ S ≤
      LinearMap.ker ((Cop W).toLinearMap - k • (LinearMap.id : L2G n →ₗ[ℂ] L2G n)) := by
    refine Submodule.span_le.mpr ?_
    intro G hG
    obtain ⟨g, hg, hrot⟩ := h G hG
    apply LinearMap.mem_ker.mpr
    rw [LinearMap.sub_apply, sub_eq_zero]
    change Cop W G = k • G
    apply Lp.ext
    filter_upwards [Cop_ae W G, comp_ae W hg, Lp.coeFn_smul k G, hg] with x hx hy hz ht
    rw [hx, hy, hz, Pi.smul_apply, smul_eq_mul, ht]
    exact hrot x
  have he' := he hF
  rw [LinearMap.mem_ker, LinearMap.sub_apply, sub_eq_zero] at he'
  change Cop W F = k • F at he'
  filter_upwards [Cop_ae W F, Lp.coeFn_smul k F] with x hx hy
  rw [he', hy, Pi.smul_apply, smul_eq_mul] at hx
  exact hx.symm

private theorem charge_turn (hc : ‖c‖ = 1) {q : L2G n} (hq : q ∈ chargeOne3 n) :
    ∀ᵐ x ∂stdGaussian (n+n), q (Phi (scalarFrame n hc) x) = c * q x := by
  refine turns_span hc ?_ hq
  rintro _ (⟨j, rfl⟩ | ⟨⟨i,j,k⟩, rfl⟩)
  · exact ⟨_, zL_ae n j, coordinate_turn hc j⟩
  · refine ⟨wc n i j k, MemLp.coeFn_toLp (memLp_wc n i j k), ?_⟩
    intro x
    simp only [wc, coordinate_turn hc, map_mul]
    linear_combination (c * zc n i x * zc n j x * conj (zc n k x)) *
      conj_mul_self_of_norm hc

/-- A common probability-preserving rotation for both fields and both tests. -/
theorem projection_rotation {q u v : L2G n} (hq : q ∈ H21 n) (hu : u ∈ H10 n)
    (hv : v ∈ Kspace n 2) (hc : ‖c‖ = 1) :
    let μ := (stdGaussian (n+n)).prod gaussC
    ∃ T : (Fin (n+n) → ℝ) × ℂ → (Fin (n+n) → ℝ) × ℂ, MeasurePreserving T μ μ ∧
      ∀ᵐ p ∂μ, (T p).2 = c * p.2 ∧ q (T p).1 = c * q p.1 ∧
        u (T p).1 = c * u p.1 ∧ v (T p).1 = conj c * v p.1 := by
  intro μ
  have hu' : u ∈ chargeOne3 n :=
    Submodule.span_mono (subset_union_left (t := Set.range fun p : Fin n × Fin n × Fin n ↦
      wL n p.1 p.2.1 p.2.2)) hu
  have hv' : ∀ᵐ x ∂stdGaussian (n+n), v (Phi (scalarFrame n hc) x) = conj c * v x := by
    change v ∈ Submodule.span ℂ (Set.range (zbL n)) at hv
    refine turns_span hc ?_ hv
    rintro _ ⟨j, rfl⟩
    refine ⟨_, zbL_ae n j, fun x ↦ ?_⟩
    rw [coordinate_turn hc, map_mul]
  have hz : MeasurePreserving (fun z : ℂ ↦ c*z) gaussC gaussC :=
    ⟨by fun_prop, map_rot_gaussC c hc⟩
  refine ⟨_, (measurePreserving_Phi (scalarFrame n hc)).prod hz, ?_⟩
  filter_upwards [Measure.quasiMeasurePreserving_fst.ae (charge_turn hc hq.1),
    Measure.quasiMeasurePreserving_fst.ae (charge_turn hc hu'),
    Measure.quasiMeasurePreserving_fst.ae hv'] with p hp hp' hp''
  exact ⟨rfl, hp, hp', hp''⟩

end

end Grothe.LowerAnalytic.HalfTilt
