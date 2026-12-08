import Grothe.LowerAnalytic.HalfTiltFamily
import Grothe.LowerAnalytic.HalfTiltCorrection

/-!
# Reduction of the corrected trial to one complex Gaussian coordinate

The six coefficients may be arbitrary square-integrable functions on the
remote space. All terms below are sections of actual Gaussian L² functions,
so integrability of the section costs follows directly from Fubini.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory
open scoped ComplexConjugate

noncomputable section

variable {n : ℕ}

/-- The corrected cubic on a fibre with coefficients `d`. -/
def sectionTrial (a : TiltRow) (d : Fin 6 → ℂ) (z : ℂ) : ℂ :=
  (∑ j, d j * fibreB j z) - (((-1 / 2 : ℝ) : ℂ) * (d 1 + ((a.ρ : ℝ) : ℂ) * conj (d 2)) +
    ((a.α : ℝ) : ℂ) * (d 4 * z))

/-- The expected moduli at the two signs of the corrected cubic on one fibre. -/
def sectionCost (a : TiltRow) (d : Fin 6 → ℂ) : ℝ :=
  (∫ z, ‖Lf a.l a.β z + sectionTrial a d z‖ ∂gaussC) +
    ∫ z, ‖Lf a.l a.β z - sectionTrial a d z‖ ∂gaussC

private theorem pieces_ae (r : Fin 6 → L2G n) :
    ⇑(∑ j, T n j (r j)) =ᵐ[stdGaussian ((n + 1) + (n + 1))]
      fun x ↦ ∑ j, tensorFn n (fibreB j) ⇑(r j) x := by
  have ht : ∀ᵐ x ∂(stdGaussian ((n + 1) + (n + 1))), ∀ j,
      T n j (r j) x = tensorFn n (fibreB j) ⇑(r j) x :=
    ae_all_iff.mpr fun j ↦ Tfun_ae j (r j)
  filter_upwards [Lp.coeFn_fun_finsetSum Finset.univ (fun j ↦ T n j (r j)), ht] with x hx h
  exact hx.trans (Finset.sum_congr rfl fun j _ ↦ h j)

private theorem sectionTrial_ae (a : TiltRow) (r : Fin 6 → L2G n) :
    ∀ᵐ y ∂(stdGaussian (n + n)), ∀ᵐ z ∂gaussC,
      ((∑ j, T n j (r j)) - correction a.ρ a.α r) (joinR z y) =
        sectionTrial a (fun j ↦ r j y) z := by
  let c := ((-1 / 2 : ℝ) : ℂ) • (r 1 + ((a.ρ : ℝ) : ℂ) • conjL (r 2))
  have hc : ⇑c =ᵐ[stdGaussian (n + n)] fun y ↦
      ((-1 / 2 : ℝ) : ℂ) * (r 1 y + ((a.ρ : ℝ) : ℂ) * conj (r 2 y)) := by
    unfold c
    filter_upwards [Lp.coeFn_smul ((-1 / 2 : ℝ) : ℂ) (r 1 + ((a.ρ : ℝ) : ℂ) • conjL (r 2)),
      Lp.coeFn_add (r 1) (((a.ρ : ℝ) : ℂ) • conjL (r 2)),
      Lp.coeFn_smul ((a.ρ : ℝ) : ℂ) (conjL (r 2)), conjL_ae (r 2)] with y h₁ h₂ h₃ h₄
    rw [h₁, Pi.smul_apply, h₂, Pi.add_apply, h₃, Pi.smul_apply, h₄, smul_eq_mul, smul_eq_mul]
  have hcorr := (Lp.coeFn_add (T n 0 c) (((a.α : ℝ) : ℂ) • T n 3 (r 4))).trans
    ((T_ae 0 c hc).add (smul_T_ae ((a.α : ℝ) : ℂ) 3 (r 4) (Filter.EventuallyEq.refl _ _)))
  have he := (Lp.coeFn_sub (∑ j, T n j (r j)) (correction a.ρ a.α r)).trans
    ((pieces_ae r).sub hcorr)
  filter_upwards [ae_split2 he] with y hy
  filter_upwards [hy] with z hz
  rw [hz]
  simp only [Pi.sub_apply, Pi.add_apply, tensorFn_joinR, sectionTrial,
    show fibreB 0 z = 1 from rfl, show fibreB 3 z = z from rfl, mul_one]

private theorem norm_sections_int (u : L2G (n + 1)) :
    Integrable (fun y ↦ ∫ z, ‖u (joinR z y)‖ ∂gaussC) (stdGaussian (n + n)) := by
  have hm := measurePreserving_split2 (n := n)
  have hi : Integrable (fun p ↦ ‖u (split2.symm p)‖) (μS n) :=
    ((hm.symm split2).integrable_comp_emb split2.symm.measurableEmbedding).mpr
      ((Lp.memLp u).integrable one_le_two).norm
  exact hi.integral_prod_left

private theorem sections (a : TiltRow) (r : Fin 6 → L2G n) :
    Integrable (fun y ↦ sectionCost a (fun j ↦ r j y)) (stdGaussian (n + n)) ∧
    trialModuli (visible n a.l a.β) ((∑ j, T n j (r j)) - correction a.ρ a.α r) =
      ∫ y, sectionCost a (fun j ↦ r j y) ∂(stdGaussian (n + n)) := by
  let L := visible n a.l a.β
  let D := (∑ j, T n j (r j)) - correction a.ρ a.α r
  have hL : ⇑L =ᵐ[stdGaussian ((n + 1) + (n + 1))] Lfun n a.l a.β := Lvec_ae _ _
  have he : (fun y ↦ (∫ z, ‖(L + D) (joinR z y)‖ ∂gaussC) +
      ∫ z, ‖(L - D) (joinR z y)‖ ∂gaussC) =ᵐ[stdGaussian (n + n)]
      fun y ↦ sectionCost a (fun j ↦ r j y) := by
    filter_upwards [ae_split2 hL, sectionTrial_ae a r, ae_split2 (Lp.coeFn_add L D),
      ae_split2 (Lp.coeFn_sub L D)] with y hl hd ha hs
    change ∀ᵐ z ∂gaussC, D (joinR z y) = sectionTrial a (fun j ↦ r j y) z at hd
    refine congrArg₂ (· + ·) (integral_congr_ae ?_) (integral_congr_ae ?_)
    · filter_upwards [hl, hd, ha] with z h₁ h₂ h₃
      rw [h₃, Pi.add_apply, h₁, Lfun_joinR, h₂]
    · filter_upwards [hl, hd, hs] with z h₁ h₂ h₃
      rw [h₃, Pi.sub_apply, h₁, Lfun_joinR, h₂]
  have hp := norm_sections_int (L + D)
  have hm := norm_sections_int (L - D)
  refine ⟨(hp.add hm).congr he, ?_⟩
  change trialModuli L D = _
  rw [trialModuli, integral_split2 _ ((Lp.memLp (L + D)).integrable one_le_two).norm,
    integral_split2 _ ((Lp.memLp (L - D)).integrable one_le_two).norm, ← integral_add hp hm]
  exact integral_congr_ae he

/-- The section cost is integrable even for arbitrary square-integrable coefficients. -/
theorem sectionCost_int (a : TiltRow) (r : Fin 6 → L2G n) :
    Integrable (fun y ↦ sectionCost a (fun j ↦ r j y)) (stdGaussian (n + n)) :=
  (sections a r).1

/-- The original Gaussian trial equals the average of its one-coordinate costs. -/
theorem sectionCost_eq (a : TiltRow) (r : Fin 6 → L2G n) :
    trialModuli (visible n a.l a.β) ((∑ j, T n j (r j)) - correction a.ρ a.α r) =
      ∫ y, sectionCost a (fun j ↦ r j y) ∂(stdGaussian (n + n)) :=
  (sections a r).2

end

end Grothe.LowerAnalytic.HalfTilt
