import Chaos.Fourth.WickProd
import Chaos.Fourth.WickJ4cData.Raw
import Chaos.Fourth.WickJ4cData.CertB00
import Chaos.Fourth.WickJ4cData.CertB01
import Chaos.Fourth.WickJ4cData.CertB02
import Chaos.Fourth.WickJ4cData.CertB03
import Chaos.Fourth.WickJ4cData.CertB04
import Chaos.Fourth.WickJ4cData.CertB05
import Chaos.Fourth.WickJ4cData.CertB06
import Chaos.Fourth.WickJ4cData.CertB07
import Chaos.Fourth.WickJ4cData.CertB08
import Chaos.Fourth.WickJ4cData.CertB09
import Chaos.Fourth.WickJ4cData.CertB10
import Chaos.Fourth.WickJ4cData.CertB11
import Chaos.Fourth.WickJ4cData.CertB12
import Chaos.Fourth.WickJ4cData.CertB13
import Chaos.Fourth.WickJ4cData.CertB14
import Chaos.Fourth.WickJ4cData.CertB15
import Chaos.Fourth.WickJ4cData.CertB16
import Chaos.Fourth.WickJ4cData.CertB17
import Chaos.Fourth.WickJ4cData.CertB18
import Chaos.Fourth.WickJ4cData.CertB19
import Chaos.Fourth.WickJ4cData.CertB20
import Chaos.Fourth.WickJ4cData.CertB21
import Chaos.Fourth.WickJ4cData.CertB22
import Chaos.Fourth.WickJ4cData.CertB23
import Chaos.Fourth.WickJ4cData.CertB24
import Chaos.Fourth.WickJ4cData.CertB25

/-!
# Extended fourth-chaos moment bounds: Wiener–Itô cross-quartics and 8-vertex Gram-SOS `J₄c⁴`

This additive module proves two families of sharp fourth-moment bounds for `Chaos4 F`:

1. **Exact Wiener–Itô Parseval cross-quartic bounds**:
   * `Chaos4.gE_J2_sq_J4c_sq_le`: `E[J₂² J₄c²] ≤ (53 / 576) a₁ a₂`
   * `Chaos4.gE_J2_sq_J6_sq_le`: `E[J₂² J₆²] ≤ (115 / 256) a₁ a₃`
   * `Chaos4.gE_J4c_sq_J6_sq_le`: `E[J₄c² J₆²] ≤ (3239 / 576) a₂ a₃`
2. **8-vertex `D₄`-symmetrized Gram-SOS bound on `E[J₄c⁴]`** (`Chaos4.J4c_pow4_le_poly`):
   pure `Finset.sum_nonneg fun _ _ ↦ sq_nonneg _` + `decide +kernel` over 4-vertex half-graphs.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MvPolynomial

namespace Chaos.Fourth

set_option Elab.async false

noncomputable section

/-! ### Part A: Exact Wiener–Itô Parseval cross-quartic bounds -/

section cross_quartics

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ}

private lemma Chaos4.gE_uMode4P_mul_sq_le (hF : Chaos4 F) {j k : ℕ}
    (hj : j = 2 ∨ j = 4 ∨ j = 6) (hk : k = 2 ∨ k = 4 ∨ k = 6) :
    gaussE d ((uMode4P F j * uMode4P F k) ^ 2)
      ≤ ((contrSqExact4 j k 0 + contrSqExact4 j k 2 + contrSqExact4 j k 4 + contrSqExact4 j k 6
          + contrSqExact4 j k 8 + contrSqExact4 j k 10 + contrSqExact4 j k 12 : ℕ) : ℝ)
        * gaussE d (uMode4P F j ^ 2) * gaussE d (uMode4P F k ^ 2) := by
  rw [← hF.gE_prodProj4_parseval hj hk]
  have b0 := hF.gE_prodProj4_sq_le hj hk (Or.inl rfl)
  have b2 := hF.gE_prodProj4_sq_le hj hk (Or.inr (Or.inl rfl))
  have b4 := hF.gE_prodProj4_sq_le hj hk (Or.inr (Or.inr (Or.inl rfl)))
  have b6 := hF.gE_prodProj4_sq_le hj hk (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
  have b8 := hF.gE_prodProj4_sq_le hj hk (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl)))))
  have b10 := hF.gE_prodProj4_sq_le hj hk
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))))
  have b12 := hF.gE_prodProj4_sq_le hj hk
    (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl))))))
  push_cast
  linarith

/-- **Exact Wiener–Itô Parseval cross-quartic bound**: `E[J₂² J₄c²] ≤ (53 / 576) a₁ a₂`. -/
theorem Chaos4.gE_J2_sq_J4c_sq_le (hF : Chaos4 F) :
    gaussE d (J2 (gaussE d) F ^ 2 * J4c (gaussE d) F ^ 2)
      ≤ (53 / 576 : ℝ) * a1Param F * a2Param F := by
  have h := hF.gE_uMode4P_mul_sq_le (Or.inl rfl) (Or.inr (Or.inl rfl))
  have hc : contrSqExact4 2 4 0 + contrSqExact4 2 4 2 + contrSqExact4 2 4 4
      + contrSqExact4 2 4 6 + contrSqExact4 2 4 8 + contrSqExact4 2 4 10
      + contrSqExact4 2 4 12 = 53 := by decide +kernel
  rw [hc] at h
  simp only [uMode4P, ↓reduceIte, show ¬(4 = 2) by decide, Nat.cast_ofNat] at h
  rw [gE_u2cP_sq, gE_u4cP_sq] at h
  have hlhs : gaussE d ((u2cP F * u4cP F) ^ 2)
      = 20736 * gaussE d (J2 (gaussE d) F ^ 2 * J4c (gaussE d) F ^ 2) := by
    unfold u2cP u4cP
    rw [show (C 12 * J2 (gaussE d) F * (C 12 * J4c (gaussE d) F)) ^ 2
        = C 20736 * (J2 (gaussE d) F ^ 2 * J4c (gaussE d) F ^ 2) by
      simp only [map_ofNat]; ring, C_mul_apply]
  linarith

/-- **Exact Wiener–Itô Parseval cross-quartic bound**: `E[J₂² J₆²] ≤ (115 / 256) a₁ a₃`. -/
theorem Chaos4.gE_J2_sq_J6_sq_le (hF : Chaos4 F) :
    gaussE d (J2 (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2)
      ≤ (115 / 256 : ℝ) * a1Param F * a3Param F := by
  have h := hF.gE_uMode4P_mul_sq_le (Or.inl rfl) (Or.inr (Or.inr rfl))
  have hc : contrSqExact4 2 6 0 + contrSqExact4 2 6 2 + contrSqExact4 2 6 4
      + contrSqExact4 2 6 6 + contrSqExact4 2 6 8 + contrSqExact4 2 6 10
      + contrSqExact4 2 6 12 = 115 := by decide +kernel
  rw [hc] at h
  simp only [uMode4P, ↓reduceIte, show ¬(6 = 2) by decide, show ¬(6 = 4) by decide,
    Nat.cast_ofNat] at h
  rw [gE_u2cP_sq, gE_u6cP_sq] at h
  have hlhs : gaussE d ((u2cP F * u6cP F) ^ 2)
      = 2304 * gaussE d (J2 (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2) := by
    unfold u2cP u6cP
    rw [show (C 12 * J2 (gaussE d) F * (C 4 * J6 (gaussE d) F)) ^ 2
        = C 2304 * (J2 (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2) by
      simp only [map_ofNat]; ring, C_mul_apply]
  linarith

/-- **Exact Wiener–Itô Parseval cross-quartic bound**: `E[J₄c² J₆²] ≤ (3239 / 576) a₂ a₃`. -/
theorem Chaos4.gE_J4c_sq_J6_sq_le (hF : Chaos4 F) :
    gaussE d (J4c (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2)
      ≤ (3239 / 576 : ℝ) * a2Param F * a3Param F := by
  have h := hF.gE_uMode4P_mul_sq_le (Or.inr (Or.inl rfl)) (Or.inr (Or.inr rfl))
  have hc : contrSqExact4 4 6 0 + contrSqExact4 4 6 2 + contrSqExact4 4 6 4
      + contrSqExact4 4 6 6 + contrSqExact4 4 6 8 + contrSqExact4 4 6 10
      + contrSqExact4 4 6 12 = 3239 := by decide +kernel
  rw [hc] at h
  simp only [uMode4P, ↓reduceIte, show ¬(4 = 2) by decide, show ¬(6 = 2) by decide,
    show ¬(6 = 4) by decide, Nat.cast_ofNat] at h
  rw [gE_u4cP_sq, gE_u6cP_sq] at h
  have hlhs : gaussE d ((u4cP F * u6cP F) ^ 2)
      = 2304 * gaussE d (J4c (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2) := by
    unfold u4cP u6cP
    rw [show (C 12 * J4c (gaussE d) F * (C 4 * J6 (gaussE d) F)) ^ 2
        = C 2304 * (J4c (gaussE d) F ^ 2 * J6 (gaussE d) F ^ 2) by
      simp only [map_ofNat]; ring, C_mul_apply]
  linarith

end cross_quartics

/-! ### Part B: Exact 8-vertex `D_4`-symmetrized Gram-SOS bound `Chaos4.J4c_pow4_le_poly` -/

section j4c_pow4_sos8

open Chaos.Fourth.WickJ4cData

private def scaleDenJ4c : ℕ :=
  5760000000000000 * denGlobal

private def slackJ4c : Fin 10 → ℚ
  | 0 => (500047 : ℚ) / 5000000
  | 1 => (1000063 : ℚ) / 10000000
  | 2 => (50011 : ℚ) / 500000
  | 3 => (509183 : ℚ) / 5000000
  | 4 => (1000037 : ℚ) / 10000000
  | 5 => (15627 : ℚ) / 156250
  | 6 => (1078313 : ℚ) / 10000000
  | 7 => (1000441 : ℚ) / 10000000
  | 8 => (1075377 : ℚ) / 10000000
  | 9 => (1057441 : ℚ) / 10000000

private lemma slackJ4c_nonneg : ∀ i : Fin 10, 0 ≤ slackJ4c i := by
  decide +kernel

private lemma scaleDenJ4c_pos : 0 < scaleDenJ4c := by
  decide +kernel

private def scaledBlk_00 : IVec 8 := IVec.scale (Int.ofNat 5760) blkVec_00
private def scaledBlk_01 : IVec 8 := IVec.scale (Int.ofNat 2880) blkVec_01
private def scaledBlk_02 : IVec 8 := IVec.scale (Int.ofNat 720) blkVec_02
private def scaledBlk_03 : IVec 8 := IVec.scale (Int.ofNat 720) blkVec_03
private def scaledBlk_04 : IVec 8 := IVec.scale (Int.ofNat 720) blkVec_04
private def scaledBlk_05 : IVec 8 := IVec.scale (Int.ofNat 720) blkVec_05
private def scaledBlk_06 : IVec 8 := IVec.scale (Int.ofNat 1440) blkVec_06
private def scaledBlk_07 : IVec 8 := IVec.scale (Int.ofNat 8) blkVec_07
private def scaledBlk_08 : IVec 8 := IVec.scale (Int.ofNat 120) blkVec_08
private def scaledBlk_09 : IVec 8 := IVec.scale (Int.ofNat 80) blkVec_09
private def scaledBlk_10 : IVec 8 := IVec.scale (Int.ofNat 80) blkVec_10
private def scaledBlk_11 : IVec 8 := IVec.scale (Int.ofNat 360) blkVec_11
private def scaledBlk_12 : IVec 8 := IVec.scale (Int.ofNat 360) blkVec_12
private def scaledBlk_13 : IVec 8 := IVec.scale (Int.ofNat 5) blkVec_13
private def scaledBlk_14 : IVec 8 := IVec.scale (Int.ofNat 5) blkVec_14
private def scaledBlk_15 : IVec 8 := IVec.scale (Int.ofNat 8) blkVec_15
private def scaledBlk_16 : IVec 8 := IVec.scale (Int.ofNat 4) blkVec_16
private def scaledBlk_17 : IVec 8 := IVec.scale (Int.ofNat (45 * denGlobal)) blkVec_17
private def scaledBlk_18 : IVec 8 := IVec.scale (Int.ofNat 45) blkVec_18
private def scaledBlk_19 : IVec 8 := IVec.scale (Int.ofNat 45) blkVec_19
private def scaledBlk_20 : IVec 8 := IVec.scale (Int.ofNat 45) blkVec_20
private def scaledBlk_21 : IVec 8 := IVec.scale (Int.ofNat 90) blkVec_21
private def scaledBlk_22 : IVec 8 := IVec.scale (Int.ofNat (40 * denGlobal)) blkVec_22
private def scaledBlk_23 : IVec 8 := IVec.scale (Int.ofNat 40) blkVec_23
private def scaledBlk_24 : IVec 8 := IVec.scale (Int.ofNat (40 * denGlobal)) blkVec_24
private def scaledBlk_25 : IVec 8 := IVec.scale (Int.ofNat 40) blkVec_25

private def rhsGrp_0 : IVec 8 :=
  scaledBlk_00
    |>.add scaledBlk_01
    |>.add scaledBlk_02
    |>.add scaledBlk_03
    |>.add scaledBlk_04
    |>.add scaledBlk_05
    |>.add scaledBlk_06

private def rhsGrp_1 : IVec 8 :=
  scaledBlk_07
    |>.add scaledBlk_08
    |>.add scaledBlk_09
    |>.add scaledBlk_10
    |>.add scaledBlk_11
    |>.add scaledBlk_12

private def rhsGrp_2 : IVec 8 :=
  scaledBlk_13
    |>.add scaledBlk_14
    |>.add scaledBlk_15
    |>.add scaledBlk_16
    |>.add scaledBlk_17
    |>.add scaledBlk_18
    |>.add scaledBlk_19

private def rhsGrp_3 : IVec 8 :=
  scaledBlk_20
    |>.add scaledBlk_21
    |>.add scaledBlk_22
    |>.add scaledBlk_23
    |>.add scaledBlk_24
    |>.add scaledBlk_25

private def rhsIJ4c : IVec 8 :=
  (rhsGrp_0.add rhsGrp_1).add (rhsGrp_2.add rhsGrp_3)

private lemma rhsIJ4c_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    0 ≤ rhsIJ4c.eval (fun k ↦ gval8 F (canonGraph232 k)) := by
  have hsc : ∀ (m : ℕ) (v : IVec 8),
      0 ≤ v.eval (fun k ↦ gval8 F (canonGraph232 k)) →
      0 ≤ (IVec.scale (Int.ofNat m) v).eval (fun k ↦ gval8 F (canonGraph232 k)) := by
    intro m v hv
    rw [IVec.eval_scale]
    simp only [Int.ofNat_eq_natCast, Int.cast_natCast]
    exact mul_nonneg (Nat.cast_nonneg m) hv
  have h00 := hsc 5760 blkVec_00 (blkVec_00_nonneg F)
  have h01 := hsc 2880 blkVec_01 (blkVec_01_nonneg F)
  have h02 := hsc 720 blkVec_02 (blkVec_02_nonneg F)
  have h03 := hsc 720 blkVec_03 (blkVec_03_nonneg F)
  have h04 := hsc 720 blkVec_04 (blkVec_04_nonneg F)
  have h05 := hsc 720 blkVec_05 (blkVec_05_nonneg F)
  have h06 := hsc 1440 blkVec_06 (blkVec_06_nonneg F)
  have h07 := hsc 8 blkVec_07 (blkVec_07_nonneg F)
  have h08 := hsc 120 blkVec_08 (blkVec_08_nonneg F)
  have h09 := hsc 80 blkVec_09 (blkVec_09_nonneg F)
  have h10 := hsc 80 blkVec_10 (blkVec_10_nonneg F)
  have h11 := hsc 360 blkVec_11 (blkVec_11_nonneg F)
  have h12 := hsc 360 blkVec_12 (blkVec_12_nonneg F)
  have h13 := hsc 5 blkVec_13 (blkVec_13_nonneg F)
  have h14 := hsc 5 blkVec_14 (blkVec_14_nonneg F)
  have h15 := hsc 8 blkVec_15 (blkVec_15_nonneg F)
  have h16 := hsc 4 blkVec_16 (blkVec_16_nonneg F)
  have h17 := hsc (45 * denGlobal) blkVec_17 (blkVec_17_nonneg F)
  have h18 := hsc 45 blkVec_18 (blkVec_18_nonneg F)
  have h19 := hsc 45 blkVec_19 (blkVec_19_nonneg F)
  have h20 := hsc 45 blkVec_20 (blkVec_20_nonneg F)
  have h21 := hsc 90 blkVec_21 (blkVec_21_nonneg F)
  have h22 := hsc (40 * denGlobal) blkVec_22 (blkVec_22_nonneg F)
  have h23 := hsc 40 blkVec_23 (blkVec_23_nonneg F)
  have h24 := hsc (40 * denGlobal) blkVec_24 (blkVec_24_nonneg F)
  have h25 := hsc 40 blkVec_25 (blkVec_25_nonneg F)
  unfold rhsIJ4c rhsGrp_0 rhsGrp_1 rhsGrp_2 rhsGrp_3
  simp only [IVec.eval_add]
  unfold scaledBlk_00 scaledBlk_01 scaledBlk_02 scaledBlk_03 scaledBlk_04 scaledBlk_05
    scaledBlk_06 scaledBlk_07 scaledBlk_08 scaledBlk_09 scaledBlk_10 scaledBlk_11
    scaledBlk_12 scaledBlk_13 scaledBlk_14 scaledBlk_15 scaledBlk_16 scaledBlk_17
    scaledBlk_18 scaledBlk_19 scaledBlk_20 scaledBlk_21 scaledBlk_22 scaledBlk_23
    scaledBlk_24 scaledBlk_25
  linarith

private lemma rhsIJ4c_match :
    let c : Fin 10 → ℚ := fun i ↦ cpJ4c i - slackJ4c i
    let k := polyQuadCoeffs c
    let polyTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
      [ (k 0, disj44 e4H3 e4H3), (k 1, disj44 e4H3 e4H2), (k 2, disj44 e4H3 e4H1),
        (k 3, disj44 e4H2 e4H2), (k 4, disj44 e4H2 e4H1), (k 5, disj44 e4H1 e4H1) ]
    let j4cTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
      (allSp4List.map fun sp4 ↦ (-(4 / 3 : ℚ), bt4Edges sp4 pDisc4)) ++
      (allSp4List.map fun sp4 ↦ (-(128 / 3 : ℚ), bt4Edges sp4 pH34)) ++
      (allSp4List.map fun sp4 ↦ (-(48 : ℚ), bt4Edges sp4 pH24)) ++
      (allSp4List.map fun sp4 ↦ (-(192 : ℚ), bt4Edges sp4 pH14))
    let resQ := (polyTerms ++ j4cTerms).foldl
      (fun acc we ↦ acc.addAt (lookupRaw rawRoot (graphKey8 we.2)) we.1) (VecTree.zero 8)
    (polyTerms ++ j4cTerms).all (fun we ↦
      decide (we.2.length < 32) && we.2.all (fun e ↦ e.1 != e.2) &&
      Nat.ble (lookupRaw rawRoot (graphKey8 we.2)) 231) = true ∧
    (∀ i : Fin 232, (scaleDenJ4c : ℚ) * resQ.getQ i.1 = (rhsIJ4c.getI i.1 : ℚ)) ∧
    (∀ i : Fin 256, 232 ≤ i.1 → resQ.getQ i.1 = 0 ∧ rhsIJ4c.getI i.1 = 0) := by
  decide +kernel

end j4c_pow4_sos8

/-- Exact 8-vertex `D_4`-symmetrized Gram-SOS bound for `E[(J₄c F)^4]` on fourth-chaos
polynomials `F`. -/
theorem Chaos4.J4c_pow4_le_poly {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ 8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
        + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
        + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 :=
  Chaos.Fourth.WickJ4cData.j4c_pow4_le_poly_of_ivec hF
    Chaos.Fourth.WickJ4cData.rawRoot
    (Chaos.Fourth.WickJ4cData.rawRoot_sound F)
    scaleDenJ4c scaleDenJ4c_pos slackJ4c slackJ4c_nonneg rhsIJ4c rhsIJ4c_match
    (rhsIJ4c_nonneg F)

end

end Chaos.Fourth
