-- Grothe/LowerAnalytic/JointBand.lean
import Grothe.LowerAnalytic.JointWitness
import Grothe.LowerAnalytic.ProjectionDefect
import Grothe.LowerAnalytic.Frame

/-!
# An all-pairs estimate for the 47.6% mixture through t = .666

The small band follows from the mass deficit. On the other band rotate
the first projection to the visible coordinate. Invariance of H32 lets us
use the two quintic directions in that frame without changing the value.
Agent-ID: codex-0ee5, #1344.
-/

set_option warningAsError true

open MeasureTheory Grothe.Lower
open scoped ComplexConjugate

namespace Grothe.LowerAnalytic.Joint

variable {m : ℕ} (W : EuclideanSpace ℂ (Fin m) ≃ₗᵢ[ℂ] EuclideanSpace ℂ (Fin m))

private lemma Cop_quinL (a b c d e : Fin m) :
    Cop W (quinL m a b c d e) = ∑ p : Idx5 m,
      (wco m W a p.1 * wco m W b p.2.1 * wco m W c p.2.2.1 *
        conj (wco m W d p.2.2.2.1) * conj (wco m W e p.2.2.2.2)) •
          quinL m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2 := by
  have hw : ∀ p : Idx5 m, ⇑(quinL m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2)
      =ᵐ[stdGaussian (m+m)] quinc m p.1 p.2.1 p.2.2.1 p.2.2.2.1 p.2.2.2.2 :=
    fun p => MemLp.coeFn_toLp _
  refine Lp.ext ((Cop_ae W _).trans ((comp_ae W
    (MemLp.coeFn_toLp (memLp_quinc m a b c d e))).trans ?_))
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

private lemma Cop_chargeOne5 : chargeOne5 m ≤ (chargeOne5 m).comap (Cop W).toLinearMap := by
  refine Submodule.span_le.2 ?_
  rintro _ (h | ⟨⟨a,b,c,d,e⟩, rfl⟩)
  · exact chargeOne3_le_chargeOne5 m (Cop_chargeOne3 W (Submodule.subset_span h))
  · show Cop W (quinL m a b c d e) ∈ chargeOne5 m
    rw [Cop_quinL]
    exact Submodule.sum_mem _ fun p _ => Submodule.smul_mem _ _
      (Submodule.subset_span (Set.mem_union_right _ ⟨p, rfl⟩))

private lemma Cop_H32 : H32 m ≤ (H32 m).comap (Cop W).toLinearMap := by
  intro x hx
  obtain ⟨h1,h2⟩ := Submodule.mem_inf.1 hx
  refine Submodule.mem_inf.2 ⟨Cop_chargeOne5 W h1, ?_⟩
  rw [Submodule.mem_orthogonal]
  intro a ha
  show inner ℂ a (Cop W x) = 0
  rw [← Cop_Cop_symm W a, LinearIsometry.inner_map_map]
  exact (Submodule.mem_orthogonal _ _).1 h2 _ (Cop_chargeOne3 W.symm ha)

theorem MVOf_Cop (e j : ℝ) (f g : L2G m) :
    MVOf m e j (Cop W f) (Cop W g) = MVOf m e j f g := by
  have hs := starProjection_Cop W (H32 m) (Cop_H32 W) (Cop_H32 W.symm)
  simp only [MVOf_eq, ShOf, SkOf, PkOf, QkOf, tOf_Cop, QhOf_Cop, hOf_Cop, kOf_Cop,
    P_Cop, Q_Cop, hs, LinearIsometry.norm_map]

theorem move_to_frame {r : ℕ} (f g : L2G (r+1)) :
    ∃ U : EuclideanSpace ℂ (Fin (r+1)) ≃ₗᵢ[ℂ] EuclideanSpace ℂ (Fin (r+1)),
      (H10 (r+1)).starProjection (hOf (r+1) (Cop U f) (Cop U g)) =
        (tOf (r+1) (Cop U f) (Cop U g) : ℂ) • zeta0 r := by
  obtain ⟨ζ,hζ,hζ1,hP⟩ := exists_frame_vector (r+1) (Nat.succ_pos r) (hOf (r+1) f g)
  obtain ⟨U,hU⟩ := exists_Cop_eq (Nat.succ_pos r) hζ hζ1
  refine ⟨U, ?_⟩
  rw [hOf_Cop, P_Cop, hP, map_smul, hU, tOf_Cop]
  rfl

/-- Every unimodular pair through .666, using only the original row caps. -/
theorem through_666 {n : ℕ} (hn : 2 ≤ n) (hcaps : TailNodeCaps (nuHat (47/2000)))
    {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n))) (hg : g ∈ Unimod (stdGaussian (n+n)))
    (ht : tOf n f g ≤ 666/1000) :
    MVOf n (7771536/10000000) (649264/10000000) f g < 712933629/1000000000 := by
  rcases le_or_gt (tOf n f g) (33/100) with he | he
  · exact small_mixed hf hg he
  obtain ⟨r,rfl⟩ : ∃ r, n = r+1 := ⟨n-1, by omega⟩
  obtain ⟨U,hp⟩ := move_to_frame f g
  have hu := Cop_unimod U hf
  have hv := Cop_unimod U hg
  rw [← MVOf_Cop U]
  refine low_mixed (measurable_trunc (Lp.stronglyMeasurable _).measurable)
    (measurable_trunc (Lp.stronglyMeasurable _).measurable)
    (norm_trunc_le _) (norm_trunc_le _) (by omega) hcaps hu hv (trunc_ae hu) (trunc_ae hv)
    hp ?_ ?_ ?_
  · rw [tOf_Cop]; linarith only [he]
  · rw [tOf_Cop]; linarith only [ht]
  · rw [tOf_Cop]
    intro h
    exact False.elim (not_lt.mpr ht h)

end Grothe.LowerAnalytic.Joint
