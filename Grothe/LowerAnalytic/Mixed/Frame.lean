-- Grothe/LowerAnalytic/Mixed/Frame.lean
import Grothe.LowerAnalytic.Mixed.Pair
import Grothe.LowerAnalytic.Frame

/-!
# Unitary covariance of the fifth projection

The same unitary aligns the linear part of the half-sum in all three games.
Agent-ID: codex-6832, #1389.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

noncomputable section

variable {m : ℕ} (W : EuclideanSpace ℂ (Fin m) ≃ₗᵢ[ℂ] EuclideanSpace ℂ (Fin m))

lemma Cop_quinL (a b c d e : Fin m) :
    Cop W (quinL m a b c d e) = ∑ p : Idx5 m,
      (wco m W a p.1 * wco m W b p.2.1 * wco m W c p.2.2.1 *
        conj (wco m W d p.2.2.2.1) * conj (wco m W e p.2.2.2.2)) •
          quinL m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2 := by
  have hw : ∀ p : Idx5 m,
      ⇑(quinL m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2) =ᵐ[stdGaussian (m + m)]
        quinc m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2 := fun _ => MemLp.coeFn_toLp _
  refine Lp.ext ((Cop_ae W _).trans
    ((comp_ae W (MemLp.coeFn_toLp (memLp_quinc m a b c d e))).trans ?_))
  refine Filter.EventuallyEq.trans ?_ (sum_smul_ae _ _ _ hw).symm
  refine Filter.Eventually.of_forall fun x => ?_
  simp only [quinc, zc_Phi_sum, map_sum, map_mul, Idx5, Fintype.sum_prod_type, wco]
  rw [Finset.sum_mul_sum, Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Finset.sum_mul, Finset.sum_mul, Finset.sum_mul]
  refine Finset.sum_congr rfl fun j _ => ?_
  conv_lhs => lhs; lhs; rw [Finset.mul_sum]
  rw [Finset.sum_mul, Finset.sum_mul]
  refine Finset.sum_congr rfl fun k _ => ?_
  conv_lhs => lhs; rw [Finset.mul_sum]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun l _ => ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun r _ => ?_
  ring

lemma Cop_chargeOne5 : chargeOne5 m ≤ (chargeOne5 m).comap (Cop W).toLinearMap := by
  refine Submodule.span_le.2 ?_
  rintro x (hx | ⟨⟨a, b, c, d, e⟩, rfl⟩)
  · exact chargeOne3_le_chargeOne5 m (Cop_chargeOne3 W
      (show x ∈ chargeOne3 m from Submodule.subset_span hx))
  · show Cop W (quinL m a b c d e) ∈ chargeOne5 m
    rw [Cop_quinL]
    exact Submodule.sum_mem _ fun p _ => Submodule.smul_mem _ _
      (Submodule.subset_span (Set.mem_union_right _ ⟨p, rfl⟩))

lemma Cop_H32 : H32 m ≤ (H32 m).comap (Cop W).toLinearMap := by
  intro x hx
  obtain ⟨h1, h2⟩ := Submodule.mem_inf.1 hx
  refine Submodule.mem_inf.2 ⟨Cop_chargeOne5 W h1, ?_⟩
  rw [Submodule.mem_orthogonal]
  intro a ha
  show inner ℂ a (Cop W x) = 0
  rw [← Cop_Cop_symm W a, LinearIsometry.inner_map_map]
  exact (Submodule.mem_orthogonal _ _).1 h2 _ (Cop_chargeOne3 W.symm ha)

lemma S_Cop (u : L2G m) : (H32 m).starProjection (Cop W u) = Cop W ((H32 m).starProjection u) :=
  starProjection_Cop W _ (Cop_H32 W) (Cop_H32 W.symm) u

theorem MVOf_Cop (e j : ℝ) (f g : L2G m) :
    MVOf m e j (Cop W f) (Cop W g) = MVOf m e j f g := by
  simp only [MVOf_eq, tOf_Cop, QhOf_Cop, QkOf, PkOf, ShOf, SkOf, kOf_Cop, hOf_Cop,
    P_Cop, Q_Cop, S_Cop, LinearIsometry.norm_map]

end

end Grothe.LowerAnalytic
