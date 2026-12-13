import Grothe.LowerAnalytic.HalfTiltProjectionDeficit
import Grothe.LowerAnalytic.HalfTiltProjectionPolynomial
import Grothe.LowerAnalytic.RadialTail.Comparison
import Grothe.LowerAnalytic.RadialTail.Transfer

/-!
# The separation estimate for the actual remote projection

The two phases are pulled back through the Gaussian coordinate splitting.
The modulus term and the absolute deficit then add up to the Rice value at
the variance of the same cubic. No independent maximization is involved.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

noncomputable section

namespace Grothe.LowerAnalytic.RadialTail

open MeasureTheory HalfTilt Grothe.Lower
open scoped ComplexConjugate

variable {n : ℕ}

theorem separation_norm {f g : L2G n} (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) :
    meanSeparation f g = ‖kOf n f g‖ ^ 2 := by
  linarith only [separation_pair hf hg, normSq_hOf_add_normSq_kOf n hf hg,
    re_inner_eq_normSq_hOf_sub n f g]

private lemma turn {q : L2G n} (hq : q ∈ H21 n) (a : ℂ) (ha : ‖a‖ = 1) :
    (stdGaussian (n+n)).map (fun y ↦ q y*a) = (stdGaussian (n+n)).map q := by
  obtain ⟨S,hS,he⟩ := projection_rotation hq (Submodule.zero_mem (H10 n))
    (Submodule.zero_mem (Kspace n 2)) ha
  have hm := (Lp.stronglyMeasurable q).measurable
  have hf : (μS n).map Prod.fst = stdGaussian (n+n) := by simp [μS]
  refine (congrArg (Measure.map (fun y ↦ q y*a)) hf).symm.trans ?_
  rw [Measure.map_map (hm.mul_const a) measurable_fst]
  have hw : ((fun y ↦ q y*a) ∘ Prod.fst) =ᵐ[μS n] (⇑q ∘ Prod.fst) ∘ S :=
    he.mono fun p hp ↦ (mul_comm _ _).trans hp.2.1.symm
  erw [Measure.map_congr hw, ← Measure.map_map (hm.comp measurable_fst) hS.measurable,
    hS.map_eq, ← Measure.map_map hm measurable_fst, hf]

private lemma peak_eq (z : ℂ) :
    Lf TiltRow.peak.l TiltRow.peak.β z = Angle.field z := by
  rw [Lf, Angle.field, Complex.normSq_eq_norm_sq]
  congr 2
  norm_num [TiltRow.peak]
  ring

private lemma reference_eq (u : ℂ) :
    (∫ z, ‖Angle.field z+u‖ + ‖Angle.field z-u‖ ∂gaussC) = reference TiltRow.peak u := by
  let L := Lf TiltRow.peak.l TiltRow.peak.β
  have hi : Integrable L gaussC := integrable_Lf _ _
  have hs : (∫ z, ‖L z-u‖ ∂gaussC) = ∫ z, ‖L z+u‖ ∂gaussC := by
    have hu : ‖(-1:ℂ)‖ = 1 := by simp
    rw [← integral_rot_gaussC (-1) hu (fun z ↦ ‖L z-u‖)]
    refine integral_congr_ae (Filter.Eventually.of_forall fun z ↦ ?_)
    dsimp only [L]
    rw [Lf_rot hu, neg_one_mul]
    change ‖-L z-u‖ = ‖L z+u‖
    rw [show -L z-u = -(L z+u) by ring, norm_neg]
  simp_rw [← peak_eq]
  change (∫ z, ‖L z+u‖ + ‖L z-u‖ ∂gaussC) = 2 * ∫ z, ‖L z+u‖ ∂gaussC
  have ha : Integrable (fun z ↦ ‖L z+u‖) gaussC := (hi.add (integrable_const u)).norm
  have hb : Integrable (fun z ↦ ‖L z-u‖) gaussC := (hi.sub (integrable_const u)).norm
  rw [integral_add ha hb, hs, two_mul]

private lemma add_deficit {q : L2G n} (hq : q ∈ H21 n)
    {c : ℝ} (hc : 0 < c) (hv : ‖q‖^2 = 2*c^2) :
    (∫ p, ‖Angle.field p.2+q p.1‖ + ‖Angle.field p.2-q p.1‖ ∂μS n) +
      absoluteDeficit q c = rice TiltRow.peak.l TiltRow.peak.β (‖q‖^2) := by
  have hD : absoluteDeficit q c = deficit TiltRow.peak q := by
    rw [deficit_projection _ hq hc hv]
    simp_rw [peak_eq]
    rfl
  have hl : Integrable Angle.field gaussC := by
    simp_rw [← show Lf TiltRow.peak.l TiltRow.peak.β = Angle.field from funext peak_eq]
    exact integrable_Lf _ _
  have hu := ((Lp.memLp q).integrable one_le_two).comp_fst gaussC
  have hm := hl.comp_snd (stdGaussian (n+n))
  have hsum : Integrable (fun p ↦ ‖Angle.field p.2+q p.1‖ + ‖Angle.field p.2-q p.1‖) (μS n) :=
    (hm.add hu).norm.add (hm.sub hu).norm
  rw [integral_prod _ hsum, hD, deficit]
  simp_rw [reference_eq]
  ring

private lemma pairing_int (A f : L2G n) (hf : f ∈ Unimod (stdGaussian (n+n))) :
    Integrable (fun x ↦ conj (A x)*f x) (stdGaussian (n+n)) := by
  have hA := (Lp.stronglyMeasurable A).measurable
  have hfm := (Lp.stronglyMeasurable f).measurable
  refine ((Lp.memLp A).integrable one_le_two).norm.mono' (by fun_prop) ?_
  have hu : ∀ᵐ x ∂stdGaussian (n+n), ‖f x‖ = 1 := hf
  filter_upwards [hu] with x hx
  simp [hx]

private lemma pairing (L U f g : L2G n) (hf : f ∈ Unimod (stdGaussian (n+n)))
    (hg : g ∈ Unimod (stdGaussian (n+n))) :
    (∫ x, (conj ((L+U) x)*f x).re + (conj ((L-U) x)*g x).re ∂stdGaussian (n+n)) =
      2*((inner ℂ L (hOf n f g)).re + (inner ℂ U (kOf n f g)).re) := by
  have ha := pairing_int (L+U) f hf
  have hb := pairing_int (L-U) g hg
  erw [integral_add ha.re hb.re, integral_re ha, integral_re hb, ← inner_L2, ← inner_L2]
  change (inner ℂ (L+U) f).re + (inner ℂ (L-U) g).re = _
  conv_lhs =>
    lhs
    rw [← hOf_add_kOf n f g]
  conv_lhs =>
    rhs
    rw [← hOf_sub_kOf n f g]
  simp only [inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    Complex.add_re, Complex.sub_re]
  ring

set_option maxHeartbeats 900000 in
/-- Price a remote cubic at its actual variance and retain the separation of f and g. -/
theorem remote_support (hn : 0 < n) {U : L2G (n+1)} (hu : U ∈ remote n)
    (hu' : 0 < ‖U‖^2) {f g : L2G (n+1)}
    (hf : f ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : g ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    {α : ℝ} (hα : 0 ≤ α) (hα' : α ≤ 0.00144) :
    2*((inner ℂ (visible n TiltRow.peak.l TiltRow.peak.β) (hOf (n+1) f g)).re +
      (inner ℂ U (kOf (n+1) f g)).re) - α*‖kOf (n+1) f g‖^2 ≤
      rice TiltRow.peak.l TiltRow.peak.β (‖U‖^2) -
        α*(benchmark (‖U‖^2)-0.0001-α*3.18/4) := by
  obtain ⟨q,hq,rfl⟩ := Submodule.mem_map.mp hu
  have he : ‖T n 0 q‖^2 = ‖q‖^2 := by
    rw [← re_inner_self, inner_T, ite_eq_left rfl, mul_one, re_inner_self]
  rw [he] at hu' ⊢
  let c := Real.sqrt (‖q‖^2/2)
  have hc : 0 < c := by unfold c; positivity
  have hv : ‖q‖^2 = 2*c^2 := by unfold c; rw [Real.sq_sqrt (by positivity)]; ring
  obtain ⟨F,hF,hN,hE⟩ := projection_cubic hn hq hc hv
  have hs := (measurePreserving_split2 (n := n)).symm split2
  have hfm : Measurable (⇑f ∘ split2.symm) :=
    (Lp.stronglyMeasurable f).measurable.comp split2.symm.measurable
  have hgm : Measurable (⇑g ∘ split2.symm) :=
    (Lp.stronglyMeasurable g).measurable.comp split2.symm.measurable
  have hf' : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), ‖f x‖ = 1 := hf
  have hg' : ∀ᵐ x ∂stdGaussian ((n+1)+(n+1)), ‖g x‖ = 1 := hg
  have hb := cubic_support (Lp.stronglyMeasurable q).measurable
    ((Lp.memLp q).integrable one_le_two) hc (turn hq) F hF hN hE hfm hgm
    (hs.quasiMeasurePreserving.ae hf') (hs.quasiMeasurePreserving.ae hg') hα hα'
  dsimp only at hb
  rw [add_deficit hq hc hv, ← hv] at hb
  let L := visible n TiltRow.peak.l TiltRow.peak.β
  let U := T n 0 q
  have hL : ⇑L =ᵐ[stdGaussian ((n+1)+(n+1))] Lfun n TiltRow.peak.l TiltRow.peak.β :=
    Lvec_ae _ _
  have hU : ⇑U =ᵐ[stdGaussian ((n+1)+(n+1))] tensorFn n (fibreB 0) ⇑q := Tfun_ae 0 q
  rw [← separation_norm hf hg, ← pairing L U f g hf hg, meanSeparation,
    ← hs.integral_comp', ← hs.integral_comp' (fun x ↦ separation (f x) (g x))]
  refine le_trans (le_of_eq (congrArg (fun x : ℝ ↦ x - _) ?_)) hb
  apply integral_congr_ae
  filter_upwards [hs.quasiMeasurePreserving.ae hL, hs.quasiMeasurePreserving.ae hU,
    hs.quasiMeasurePreserving.ae (Lp.coeFn_add L U),
    hs.quasiMeasurePreserving.ae (Lp.coeFn_sub L U)] with p hl hu ha hm
  change (conj ((L+U) (joinR p.2 p.1))*f (joinR p.2 p.1)).re +
    (conj ((L-U) (joinR p.2 p.1))*g (joinR p.2 p.1)).re = _
  change L (joinR p.2 p.1) = Lfun n _ _ (joinR p.2 p.1) at hl
  change U (joinR p.2 p.1) = tensorFn n _ _ (joinR p.2 p.1) at hu
  change (L+U) (joinR p.2 p.1) = L (joinR p.2 p.1)+U (joinR p.2 p.1) at ha
  change (L-U) (joinR p.2 p.1) = L (joinR p.2 p.1)-U (joinR p.2 p.1) at hm
  rw [ha, hm, hl, hu, Lfun_joinR, tensorFn_joinR, peak_eq, show fibreB 0 p.2 = 1 from rfl, mul_one]
  rfl

end Grothe.LowerAnalytic.RadialTail
