import Grothe.LowerAnalytic.HalfTiltSectorPanelPricing

/-!
# Measurability of the piecewise polynomial price

The branching tree only selects among measurable indicator functions.
The translated field and the two perturbations themselves are continuous.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory Grothe.Lower

noncomputable section

private theorem measurable_fold (t : Tree) (c : Cell) (i : ℕ) :
    Measurable (fun z ↦ t.fold c (fun d q ↦ d.ind z * (q.wt i : ℝ))) := by
  induction t generalizing c with
  | leaf q =>
    simp only [Tree.fold, Cell.ind]
    exact ((measurable_cellInd _ _ _ _).add (measurable_cellInd _ _ _ _)).mul_const _
  | split r x y ihx ihy =>
    simp only [Tree.fold]
    exact (ihx _).add (ihy _)

theorem Tree.weight_measurable (t : Tree) (i : ℕ) : Measurable (t.weight i) := by
  change Measurable (fun z ↦ t.weight i z)
  by_cases h : i = 0
  · simp only [Tree.weight, ite_eq_left h]
    exact (measurable_fold t Cell.root i).add (measurable_tailInd 6)
  · simpa only [Tree.weight, ite_eq_right h, add_zero] using measurable_fold t Cell.root i

private theorem form_measurable {A B C D : ℂ → ℝ} {f d : ℂ → ℂ}
    (hA : Measurable A) (hB : Measurable B) (hC : Measurable C) (hD : Measurable D)
    (hf : Measurable f) (hd : Measurable d) :
    Measurable (fun z ↦ panelForm (A z) (B z) (C z) (D z) (f z) (d z)) := by
  have hx := Complex.continuous_conj.measurable.comp hf
  have hy := Complex.continuous_conj.measurable.comp hd
  have h₁ := Complex.measurable_re.comp ((hx.pow_const 2).mul (hd.pow_const 2))
  have h₂ := Complex.measurable_re.comp ((hx.mul (hd.pow_const 2)).mul hy)
  have h₃ := Complex.measurable_re.comp ((hx.pow_const 3).mul (hd.pow_const 3))
  have hu := hf.norm.pow_const 2
  exact ((((hA.add ((hB.mul hu).div_const 2)).mul (hd.norm.pow_const 2)).add
    ((hB.div_const 2).mul h₁)).add
      ((hC.add (((hD.const_mul 3).mul hu).div_const 4)).mul h₂)).add
        ((hD.div_const 4).mul h₃)

theorem Tree.price_measurable (t : Tree) (B : Slab) (a : TiltRow) (w : ℂ) (d : Fin 6 → ℂ) :
    Measurable (fun z ↦ t.price B (translated a w z)
      (HalfTilt.expansion (perturb a d 1) z) (HalfTilt.expansion (perturb a d (-1)) z) z) := by
  have hx : Continuous (translated a w) := (continuous_Lf _ _).add continuous_const
  have hd (σ : ℂ) : Continuous (HalfTilt.expansion (perturb a d σ)) :=
    continuous_finsetSum _ fun j _ ↦ continuous_const.mul (continuous_fibreB j)
  let u (z : ℂ) := ‖translated a w z‖^2
  let V (z : ℂ) := (B.S : ℝ)^2*radiusCap (Complex.normSq z)
  have hu : Measurable u := hx.measurable.norm.pow_const 2
  have hV : Measurable V := by
    have hh : Continuous V := by unfold V radiusCap; fun_prop
    exact hh.measurable
  have h (i : ℕ) : Measurable (fun z ↦ t.param i (u z) z) :=
    ((t.weight_measurable (3*i)).add ((t.weight_measurable (3*i+1)).mul hu)).add
      ((t.weight_measurable (3*i+2)).mul (hu.pow_const 2))
  have h₁ := ((h 1).const_mul (-2)).add ((hu.add hV).mul (h 2))
  have h₂ := ((h 2).const_mul 2).sub (hu.mul (h 3))
  have h₃ (σ : ℂ) := form_measurable (h 0) h₁ (h 1).neg h₂ hx.measurable (hd σ).measurable
  exact ((h₃ 1).add (h₃ (-1))).div_const 2

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
