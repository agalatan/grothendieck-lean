import Grothe.Upper.Rounding.WideCell

set_option warningAsError true

/-!
# Bidegree-resolved Wick energies of wide cell maps

For a cell map `wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr` on valid dyadic grids,
the Wick energy `energy G (a, b)` of each bidegree `(a, b)` (total degree `a` in the first
coordinate, `b` in the second) is an explicit finite sum of squared mode overlaps
(`energy_wideCellFn`). The collapsed list of `tig_bivarKernel_eq_wide_of_memLp` adds these
energies along `a + b = 2k + 1` with the signs of the covariance pair `(−R, R)`; the bidegree
form keeps them apart, as covariance pairs `(P, Q)` with different rates on the two coordinates
require (`bivarKernel_wideCellFn`). A constant factor in front of the map scales every energy by
its squared modulus (`energy_toLp_const_mul`).

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper.Reflected

open MeasureTheory Finset Polynomial
open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell
open scoped ComplexConjugate InnerProductSpace

noncomputable section

/-! ### 1. Scaling -/

/-- The Wick energies of `c · F` are `‖c‖²` times those of `F`. -/
theorem energy_toLp_const_mul {F : ℂ × ℂ → ℂ} (hF : MemLp F 2 mu2) (c : ℂ)
    (hcF : MemLp (fun u ↦ c * F u) 2 mu2) (p : ℕ × ℕ) :
    energy (hcF.toLp fun u ↦ c * F u) p = ‖c‖ ^ 2 * energy (hF.toLp F) p := by
  have hterm : ∀ i : Idx2,
      ‖⟪hvec2 i, hcF.toLp fun u ↦ c * F u⟫_ℂ‖ ^ 2 = ‖c‖ ^ 2 * ‖⟪hvec2 i, hF.toLp F⟫_ℂ‖ ^ 2 := by
    intro i
    rw [inner_hvec2_left, inner_hvec2_left]
    have h1 : ∫ u, conj (H2 i u) * (hcF.toLp fun u ↦ c * F u) u ∂mu2 =
        c * ∫ u, conj (H2 i u) * F u ∂mu2 := by
      rw [← integral_const_mul]
      refine integral_congr_ae ?_
      filter_upwards [hcF.coeFn_toLp] with u hu
      rw [hu]; ring
    have h2 : ∫ u, conj (H2 i u) * (hF.toLp F) u ∂mu2 = ∫ u, conj (H2 i u) * F u ∂mu2 := by
      refine integral_congr_ae ?_
      filter_upwards [hF.coeFn_toLp] with u hu
      rw [hu]
    rw [h1, h2, norm_mul, norm_mul, norm_mul]
    ring
  rw [energy_eq_sum_bidegFinset, energy_eq_sum_bidegFinset, mul_sum]
  exact sum_congr rfl fun i _ ↦ hterm i

/-! ### 2. The Hermite index of a mode -/

/-- The Hermite index with angular charges `(m, 1 − m)`, `m = idxM − mCenter`, and radial orders
`n1`, `n2` (minimum of the holomorphic and antiholomorphic degrees in each coordinate). -/
def wideIdx (mCenter idxM n1 n2 : ℕ) : Idx2 :=
  let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
  let a := mSigned.natAbs
  let b := (1 - mSigned).natAbs
  (if 0 ≤ mSigned then (n1 + a, n1) else (n1, n1 + a),
   if mSigned ≤ 1 then (n2 + b, n2) else (n2, n2 + b))

lemma wideIdx_props (mCenter idxM n1 n2 : ℕ) :
    let i := wideIdx mCenter idxM n1 n2
    let mSigned : ℤ := (idxM : ℤ) - (mCenter : ℤ)
    i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1 ∧
      (i.1.1 : ℤ) - i.1.2 = mSigned ∧
      min i.1.1 i.1.2 = n1 ∧
      min i.2.1 i.2.2 = n2 ∧
      bideg i = (2 * n1 + mSigned.natAbs, 2 * n2 + (1 - mSigned).natAbs) := by
  dsimp only [wideIdx, bideg]
  split_ifs <;> refine ⟨by omega, by omega, by omega, by omega, ?_⟩ <;> ext <;> simp <;> omega

lemma fac2_wideIdx (mCenter idxM n1 n2 : ℕ) :
    fac2 (wideIdx mCenter idxM n1 n2) =
      (n1.factorial * n2.factorial) ^ 2 *
        (risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
          risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs) := by
  unfold fac2 wideIdx
  dsimp only
  split_ifs <;> simp only [← factorial_mul_risingFact] <;> ring

/-- Squared Hermite coefficient of a wide cell map at the index of a mode. -/
theorem norm_inner_wideIdx_sq {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hLP : MemLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2)
    {idxM : ℕ} (hM : idxM < nModes) (n1 n2 : ℕ) :
    ‖⟪hvec2 (wideIdx mCenter idxM n1 n2),
        hLP.toLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)⟫_ℂ‖ ^ 2 =
      ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM n1 n2‖ ^ 2 /
        ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
          risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ) := by
  set i := wideIdx mCenter idxM n1 n2
  obtain ⟨hch, hm, hmin1, hmin2, _⟩ := wideIdx_props mCenter idxM n1 n2
  rw [inner_hvec2_left]
  have hint : ∫ u, conj (H2 i u) *
        (hLP.toLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)) u ∂mu2 =
      ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 := by
    refine integral_congr_ae ?_
    filter_upwards [hLP.coeFn_toLp] with u hu; rw [hu]
  rw [hint, integral_H2_wideCellFn_charge_one hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr hch]
  dsimp only
  rw [hm, ite_eq_left (by omega),
    show (((idxM : ℤ) - (mCenter : ℤ) + (mCenter : ℤ)).toNat) = idxM by omega, hmin1, hmin2]
  rw [norm_mul, norm_mul, Complex.norm_real, Real.norm_of_nonneg (nrm2_pos i).le,
    Complex.norm_natCast, mul_pow, mul_pow]
  have hnrm : nrm2 i ^ 2 = ((fac2 i : ℕ) : ℝ)⁻¹ := by
    rw [nrm2, inv_pow, Real.sq_sqrt (fac2_pos i).le]
  rw [hnrm, fac2_wideIdx]
  have hfac_ne : (((n1.factorial * n2.factorial) ^ 2 : ℕ) : ℝ) ≠ 0 := by
    have := Nat.factorial_pos n1; have := Nat.factorial_pos n2; positivity
  push_cast at hfac_ne ⊢
  have hrf_ne : ((risingFact n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
      risingFact n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ) ≠ 0 := by
    have := risingFact_pos n1 ((idxM : ℤ) - (mCenter : ℤ)).natAbs
    have := risingFact_pos n2 (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs
    positivity
  push_cast at hrf_ne
  field_simp

/-! ### 3. Energies by bidegree -/

/-- Whether the mode `idxM` (charges `(m, 1 − m)`) reaches the bidegree `p`. -/
def modeReaches (mCenter idxM : ℕ) (p : ℕ × ℕ) : Prop :=
  ((idxM : ℤ) - (mCenter : ℤ)).natAbs ≤ p.1 ∧ (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs ≤ p.2 ∧
    (p.1 - ((idxM : ℤ) - (mCenter : ℤ)).natAbs) % 2 = 0 ∧
    (p.2 - (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs) % 2 = 0

instance (mCenter idxM : ℕ) (p : ℕ × ℕ) : Decidable (modeReaches mCenter idxM p) := by
  unfold modeReaches; infer_instance

/-- Radial order in the first coordinate of mode `idxM` at bidegree `p`. -/
def ordA (mCenter idxM : ℕ) (p : ℕ × ℕ) : ℕ := (p.1 - ((idxM : ℤ) - (mCenter : ℤ)).natAbs) / 2

/-- Radial order in the second coordinate of mode `idxM` at bidegree `p`. -/
def ordB (mCenter idxM : ℕ) (p : ℕ × ℕ) : ℕ := (p.2 - (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs) / 2

/-- Energy of the mode `idxM` at bidegree `p`: squared overlap over the two rising factorials. -/
def wideModeEnergy (u1 u2 : Array ℕ) (mCenter : ℕ) (creArr cimArr : Array Int) (idxM : ℕ)
    (p : ℕ × ℕ) : ℝ :=
  if modeReaches mCenter idxM p then
    ‖wideModeOverlap u1 u2 mCenter creArr cimArr idxM (ordA mCenter idxM p) (ordB mCenter idxM p)‖ ^ 2 /
      ((risingFact (ordA mCenter idxM p) ((idxM : ℤ) - (mCenter : ℤ)).natAbs *
        risingFact (ordB mCenter idxM p) (1 - ((idxM : ℤ) - (mCenter : ℤ))).natAbs : ℕ) : ℝ)
  else 0

/-- Bidegree energy table of a wide cell map: the sum of the mode energies. -/
def wideEnergy (u1 u2 : Array ℕ) (nModes mCenter : ℕ) (creArr cimArr : Array Int)
    (p : ℕ × ℕ) : ℝ :=
  ∑ idxM ∈ range nModes, wideModeEnergy u1 u2 mCenter creArr cimArr idxM p

lemma wideIdx_ord_bideg {mCenter idxM : ℕ} {p : ℕ × ℕ} (h : modeReaches mCenter idxM p) :
    bideg (wideIdx mCenter idxM (ordA mCenter idxM p) (ordB mCenter idxM p)) = p := by
  rw [(wideIdx_props mCenter idxM (ordA mCenter idxM p) (ordB mCenter idxM p)).2.2.2.2]
  unfold modeReaches at h
  unfold ordA ordB
  ext <;> dsimp only <;> omega

/-- **Bidegree energies of a wide cell map.** -/
theorem energy_wideCellFn {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hLP : MemLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2)
    (p : ℕ × ℕ) :
    energy (hLP.toLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)) p =
      wideEnergy u1 u2 nModes mCenter creArr cimArr p := by
  set G := hLP.toLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr)
  set T := (range nModes).filter fun idxM ↦ modeReaches mCenter idxM p
  set ψ : ℕ → Idx2 := fun idxM ↦
    wideIdx mCenter idxM (ordA mCenter idxM p) (ordB mCenter idxM p)
  have hψ_mem : ∀ idxM ∈ T, ψ idxM ∈ bidegFinset p := fun idxM h ↦
    mem_bidegFinset.2 (wideIdx_ord_bideg (mem_filter.1 h).2)
  have hψ_inj : ∀ x ∈ T, ∀ y ∈ T, ψ x = ψ y → x = y := by
    intro x _ y _ hxy
    have p1 := (wideIdx_props mCenter x (ordA mCenter x p) (ordB mCenter x p)).2.1
    have p2 := (wideIdx_props mCenter y (ordA mCenter y p) (ordB mCenter y p)).2.1
    dsimp only [ψ] at hxy
    rw [hxy] at p1
    omega
  have hzero : ∀ i ∈ bidegFinset p, i ∉ T.image ψ → ‖⟪hvec2 i, G⟫_ℂ‖ ^ 2 = 0 := by
    intro i hi hnot
    have hbi := mem_bidegFinset.1 hi
    have hint : ∫ u, conj (H2 i u) * G u ∂mu2 =
        ∫ u, conj (H2 i u) * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u ∂mu2 := by
      refine integral_congr_ae ?_
      filter_upwards [hLP.coeFn_toLp] with u hu; rw [hu]
    rw [inner_hvec2_left, hint]
    by_cases hch : i.1.1 + i.2.1 = i.1.2 + i.2.2 + 1
    · by_cases hrange : -(mCenter : ℤ) ≤ (i.1.1 : ℤ) - i.1.2 ∧
          (i.1.1 : ℤ) - i.1.2 < (nModes : ℤ) - (mCenter : ℤ)
      · exfalso
        apply hnot
        rw [Finset.mem_image]
        simp only [bideg, Prod.ext_iff] at hbi
        refine ⟨(((i.1.1 : ℤ) - i.1.2) + (mCenter : ℤ)).toNat,
          mem_filter.2 ⟨mem_range.2 (by omega), by unfold modeReaches; omega⟩, ?_⟩
        simp only [ψ, wideIdx, ordA, ordB]
        split_ifs <;> ext <;> simp <;> omega
      · rw [integral_H2_wideCellFn_charge_one hu1 hu2 hlut1 hlut2 nModes mCenter creArr cimArr hch]
        dsimp only
        rw [ite_eq_right hrange]; simp
    · rw [integral_H2_charge_one hLP
        (fun _ u hc ↦ wideCellFn_rot2 u1 u2 lut1 lut2 nModes mCenter creArr cimArr hc u) hch]
      simp
  rw [energy_eq_sum_bidegFinset, ← sum_subset (image_subset_iff.2 hψ_mem) hzero,
    sum_image hψ_inj, wideEnergy, ← sum_filter_add_sum_filter_not (range nModes)
      (fun idxM ↦ modeReaches mCenter idxM p)]
  have hnot : ∑ idxM ∈ (range nModes).filter (fun idxM ↦ ¬ modeReaches mCenter idxM p),
      wideModeEnergy u1 u2 mCenter creArr cimArr idxM p = 0 :=
    sum_eq_zero fun idxM h ↦ by
      rw [wideModeEnergy, ite_eq_right (mem_filter.1 h).2]
  rw [hnot, add_zero]
  refine sum_congr rfl fun idxM h ↦ ?_
  obtain ⟨hM, hreach⟩ := mem_filter.1 h
  rw [wideModeEnergy, ite_eq_left hreach]
  exact norm_inner_wideIdx_sq hu1 hu2 hlut1 hlut2 hLP (mem_range.1 hM) _ _

/-- The bivariate kernel of a scaled wide cell map, for **any** covariance pair `(P, Q)`, in terms
of the bidegree energy table. -/
theorem bivarKernel_wideCellFn {u1 u2 lut1 lut2 : Array ℕ} {nModes mCenter : ℕ}
    {creArr cimArr : Array Int}
    (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (hlut1 : binLUT256OK u1 lut1 = true) (hlut2 : binLUT256OK u2 lut2 = true)
    (hLP : MemLp (wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr) 2 mu2) (c : ℂ)
    (hcLP : MemLp (fun u ↦ c * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u) 2 mu2)
    (P Q : ℝ[X]) :
    bivarKernel P Q
        (energy (hcLP.toLp fun u ↦ c * wideCellFn u1 u2 lut1 lut2 nModes mCenter creArr cimArr u)) =
      bivarKernel P Q (fun p ↦ ‖c‖ ^ 2 * wideEnergy u1 u2 nModes mCenter creArr cimArr p) := by
  funext j
  unfold bivarKernel
  congr 1
  funext p
  rw [energy_toLp_const_mul hLP c hcLP, energy_wideCellFn hu1 hu2 hlut1 hlut2 hLP]

end

end Grothe.Upper.Reflected
