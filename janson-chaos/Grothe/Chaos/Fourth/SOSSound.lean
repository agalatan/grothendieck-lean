import Grothe.Chaos.Fourth.Stein

/-!
# Analytic soundness of the pure-integer fourth-chaos SOS slab checker

This standalone module proves `chaos4SOSRow_sound`: whenever `checkChaos4SOSRow r = true` for a
certificate row `r : Chaos4SOSRow`, every unit-variance real fourth-chaos polynomial
`F ∈ V₄(ℝᵈ)` (`Chaos4 F`, `gaussE d (F ^ 2) = 1`) whose excess fourth cumulant
`s = gaussE d (F ^ 4) - 3` lies in `[r.sLo, r.sHi]` satisfies the strict Gaussian `L¹` bound
`∫ x, |eval x F| ∂(stdGaussian d) < (r.bound : ℝ)`.
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MeasureTheory MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

set_option allowUnsafeReducibility true in
attribute [local irreducible]
  bernAutoStrictOK unitSegStrictOK unitRayStrictOK pSymDet3 pSymDet4

/-! ### Section 1: List, `prefixSums`, and `negSuffixSums` knot-table lemmas -/

private lemma getD_eq_of_lt {α : Type*} (l : List α) {k : ℕ} (hk : k < l.length) (d₁ d₂ : α) :
    l.getD k d₁ = l.getD k d₂ := by
  rw [List.getD_eq_getElem _ _ hk, List.getD_eq_getElem _ _ hk]

private lemma map_range_getD (f : ℕ → Int) {K m : ℕ} (hm : m < K) :
    ((List.range K).map f).getD m 0 = f m := by
  have hlt : m < ((List.range K).map f).length := by simp [hm]
  rw [List.getD_eq_getElem _ _ hlt]
  simp

lemma prefixSumsAux_length : ∀ (acc : Int) (ds : List Int),
    (prefixSumsAux acc ds).length = ds.length + 1
  | _, [] => rfl
  | acc, d :: ds => by simp [prefixSumsAux, prefixSumsAux_length (acc + d) ds]

lemma prefixSumsAux_getD_zero (acc : Int) (ds : List Int) :
    (prefixSumsAux acc ds).getD 0 0 = acc := by
  cases ds <;> rfl

lemma prefixSumsAux_getD_succ : ∀ (acc : Int) (ds : List Int) (k : ℕ), k < ds.length →
    (prefixSumsAux acc ds).getD (k + 1) 0
      = (prefixSumsAux acc ds).getD k 0 + ds.getD k 0
  | _, [], _, hk => absurd hk (Nat.not_lt_zero _)
  | acc, d :: ds, 0, _ => by cases ds <;> rfl
  | acc, d :: ds, k + 1, hk => by
    simp only [List.length_cons] at hk
    simp only [prefixSumsAux, List.getD_cons_succ]
    exact prefixSumsAux_getD_succ (acc + d) ds k (by omega)

lemma prefixSums_getD_zero (ds : List Int) : (prefixSums ds).getD 0 0 = 0 :=
  prefixSumsAux_getD_zero 0 ds

lemma prefixSums_getD_succ {ds : List Int} {k : ℕ} (hk : k < ds.length) :
    (prefixSums ds).getD (k + 1) 0 = (prefixSums ds).getD k 0 + ds.getD k 0 :=
  prefixSumsAux_getD_succ 0 ds k hk

lemma negSuffixSums_headD (ds : List Int) :
    (negSuffixSums ds).headD 0 = (negSuffixSums ds).getD 0 0 := by
  cases ds <;> rfl

lemma negSuffixSums_length : ∀ ds : List Int, (negSuffixSums ds).length = ds.length + 1
  | [] => rfl
  | _ :: ds => by simp [negSuffixSums, negSuffixSums_length ds]

lemma negSuffixSums_getD_succ : ∀ (ds : List Int) (k : ℕ), k < ds.length →
    (negSuffixSums ds).getD (k + 1) 0 = (negSuffixSums ds).getD k 0 + ds.getD k 0
  | [], _, hk => absurd hk (Nat.not_lt_zero _)
  | d :: ds, 0, _ => by
    simp only [negSuffixSums, List.getD_cons_succ, List.getD_cons_zero, negSuffixSums_headD]
    ring
  | d :: ds, k + 1, hk => by
    simp only [List.length_cons] at hk
    simp only [negSuffixSums, List.getD_cons_succ]
    exact negSuffixSums_getD_succ ds k (by omega)

lemma negSuffixSums_getD_end : ∀ ds : List Int, (negSuffixSums ds).getD ds.length 0 = 0
  | [] => rfl
  | _ :: ds => by
    simp only [List.length_cons, negSuffixSums, List.getD_cons_succ]
    exact negSuffixSums_getD_end ds

lemma g0Knots120_getD_zero (knots : List ℕ) (phi0 b2 : List Int) (K : ℕ) :
    (g0Knots120 knots phi0 b2 K).getD 0 0 = 0 :=
  prefixSums_getD_zero _

lemma g0Knots120_getD_succ (knots : List ℕ) (phi0 b2 : List Int) {K m : ℕ} (hm : m < K) :
    (g0Knots120 knots phi0 b2 K).getD (m + 1) 0
      = (g0Knots120 knots phi0 b2 K).getD m 0
        + ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
          * (3 * (phi0.getD m 0 + phi0.getD (m + 1) 0) + b2.getD m 0) := by
  unfold g0Knots120
  rw [prefixSums_getD_succ (by simp [hm]), map_range_getD _ hm]

lemma gLinKnots40_getD_zero (knots : List ℕ) (arr : List Int) (K : ℕ) :
    (gLinKnots40 knots arr K).getD 0 0 = 0 :=
  prefixSums_getD_zero _

lemma gLinKnots40_getD_succ (knots : List ℕ) (arr : List Int) {K m : ℕ} (hm : m < K) :
    (gLinKnots40 knots arr K).getD (m + 1) 0
      = (gLinKnots40 knots arr K).getD m 0
        + ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
          * (arr.getD m 0 + arr.getD (m + 1) 0) := by
  unfold gLinKnots40
  rw [prefixSums_getD_succ (by simp [hm]), map_range_getD _ hm]

lemma hLinKnots40_getD_end (knots : List ℕ) (arr : List Int) (K : ℕ) :
    (hLinKnots40 knots arr K).getD K 0 = 0 := by
  unfold hLinKnots40
  have hlen : ((List.range K).map fun m ↦
      ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
        * (arr.getD m 0 + arr.getD (m + 1) 0)).length = K := by simp
  simpa [hlen] using negSuffixSums_getD_end
    ((List.range K).map fun m ↦
      ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
        * (arr.getD m 0 + arr.getD (m + 1) 0))

lemma hLinKnots40_getD_succ (knots : List ℕ) (arr : List Int) {K m : ℕ} (hm : m < K) :
    (hLinKnots40 knots arr K).getD (m + 1) 0
      = (hLinKnots40 knots arr K).getD m 0
        + ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
          * (arr.getD m 0 + arr.getD (m + 1) 0) := by
  unfold hLinKnots40
  rw [negSuffixSums_getD_succ _ m (by simp [hm]), map_range_getD _ hm]

lemma h9Knots2400_getD_end (knots : List ℕ) (phi8 g8 : List Int) (K : ℕ) :
    (h9Knots2400 knots phi8 g8 K).getD K 0 = 0 := by
  unfold h9Knots2400
  set L := (List.range K).map fun m ↦
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    3 * dm * g8.getD m 0 + dm * dm * (2 * phi8.getD m 0 + phi8.getD (m + 1) 0)
  have hlen : L.length = K := by simp [L]
  rw [← hlen]
  exact negSuffixSums_getD_end L

lemma h9Knots2400_getD_succ (knots : List ℕ) (phi8 g8 : List Int) {K m : ℕ} (hm : m < K) :
    (h9Knots2400 knots phi8 g8 K).getD (m + 1) 0
      = (h9Knots2400 knots phi8 g8 K).getD m 0
        + (let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
           3 * dm * g8.getD m 0 + dm * dm * (2 * phi8.getD m 0 + phi8.getD (m + 1) 0)) := by
  unfold h9Knots2400
  rw [negSuffixSums_getD_succ _ m (by simp [hm]), map_range_getD _ hm]

/-! ### Section 2: Piecewise-polynomial `C¹` spline gluing -/

def glueFrom (a : ℕ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ) : ℕ → ℝ → ℝ
  | 0, t => P K t
  | m + 1, t =>
    let k := K - (m + 1)
    if t < a (k + 1) then P k t else glueFrom a P K m t

private lemma mono_of_step {a : ℕ → ℝ} {K : ℕ} (ha : ∀ i < K, a i < a (i + 1)) :
    ∀ {i j : ℕ}, i ≤ j → j ≤ K → a i ≤ a j
  | i, j, hij, hj => by
    induction j, hij using Nat.le_induction with
    | base => exact le_rfl
    | succ l _ ihl => exact (ihl (by omega)).trans (ha l (by omega)).le

lemma glueFrom_deriv_and_val (a : ℕ → ℝ) (P P' : ℕ → ℝ → ℝ) (K : ℕ)
    (ha : ∀ k < K, a k < a (k + 1))
    (hd : ∀ k ≤ K, ∀ t, HasDerivAt (P k) (P' k t) t)
    (hv_match : ∀ k < K, P k (a (k + 1)) = P (k + 1) (a (k + 1)))
    (hd_match : ∀ k < K, P' k (a (k + 1)) = P' (k + 1) (a (k + 1))) :
    ∀ m ≤ K,
      (∀ t, HasDerivAt (glueFrom a P K m) (glueFrom a P' K m t) t) ∧
      glueFrom a P K m (a (K - m)) = P (K - m) (a (K - m)) ∧
      glueFrom a P' K m (a (K - m)) = P' (K - m) (a (K - m)) ∧
      (∀ k, K - m ≤ k → k < K → ∀ t, a k ≤ t → t ≤ a (k + 1) →
        glueFrom a P K m t = P k t ∧ glueFrom a P' K m t = P' k t) ∧
      (∀ t, a K ≤ t → glueFrom a P K m t = P K t ∧ glueFrom a P' K m t = P' K t)
  | 0, _ => by
    dsimp only [glueFrom, Nat.sub_zero]
    refine ⟨hd K le_rfl, rfl, rfl, fun k hk1 hk2 ↦ absurd hk2 (not_lt.2 hk1), fun _ _ ↦ ⟨rfl, rfl⟩⟩
  | m + 1, hm => by
    obtain ⟨ih_d, ih_v0, ih_d0, ih_seg, ih_tail⟩ :=
      glueFrom_deriv_and_val a P P' K ha hd hv_match hd_match m (by omega)
    set k0 := K - (m + 1)
    have hk0_lt : k0 < K := by omega
    have hk0_succ : K - m = k0 + 1 := by omega
    rw [hk0_succ] at ih_v0 ih_d0 ih_seg
    have hv_knot : P k0 (a (k0 + 1)) = glueFrom a P K m (a (k0 + 1)) :=
      (hv_match k0 hk0_lt).trans ih_v0.symm
    have hd_knot : P' k0 (a (k0 + 1)) = glueFrom a P' K m (a (k0 + 1)) :=
      (hd_match k0 hk0_lt).trans ih_d0.symm
    have hderiv : ∀ t, HasDerivAt (glueFrom a P K (m + 1)) (glueFrom a P' K (m + 1) t) t :=
      fun t ↦ hasDerivAt_glue (a (k0 + 1)) (hd k0 hk0_lt.le) ih_d hv_knot hd_knot t
    have hak0 : a k0 < a (k0 + 1) := ha k0 hk0_lt
    have hv_at : glueFrom a P K (m + 1) (a k0) = P k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P k0 (a k0) else _) = _; simp [hak0]
    have hd_at : glueFrom a P' K (m + 1) (a k0) = P' k0 (a k0) := by
      change (if a k0 < a (k0 + 1) then P' k0 (a k0) else _) = _; simp [hak0]
    refine ⟨hderiv, hv_at, hd_at, fun k hk_ge hk_lt t hlo hhi ↦ ?_, fun t htK ↦ ?_⟩
    · by_cases hkeq : k = k0
      · subst hkeq
        change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P k0 t) ∧
          ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' k0 t)
        rcases hhi.lt_or_eq with hlt | rfl
        · simp [hlt]
        · simp [hv_knot.symm, hd_knot.symm]
      · have hk_ge' : k0 + 1 ≤ k := by omega
        have hmono : a (k0 + 1) ≤ a k := mono_of_step ha hk_ge' hk_lt.le
        have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans hlo)
        change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P k t) ∧
          ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' k t)
        simp only [hnot_lt, ↓reduceIte]
        exact ih_seg k hk_ge' hk_lt t hlo hhi
    · have hmono : a (k0 + 1) ≤ a K := mono_of_step ha hk0_lt le_rfl
      have hnot_lt : ¬ t < a (k0 + 1) := not_lt.2 (hmono.trans htK)
      change ((if t < a (k0 + 1) then P k0 t else glueFrom a P K m t) = P K t) ∧
        ((if t < a (k0 + 1) then P' k0 t else glueFrom a P' K m t) = P' K t)
      simp only [hnot_lt, ↓reduceIte]
      exact ih_tail t htK

lemma glueFrom_polyBound (a : ℕ → ℝ) (P : ℕ → ℝ → ℝ) (K : ℕ)
    (hb : ∀ k ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |P k t| ≤ M * (1 + t ^ 4)) :
    ∀ m ≤ K, ∃ M ≥ 0, ∀ t : ℝ, |glueFrom a P K m t| ≤ M * (1 + t ^ 4)
  | 0, _ => hb K le_rfl
  | m + 1, hm => by
    obtain ⟨M1, hM1, hb1⟩ := hb (K - (m + 1)) (by omega)
    obtain ⟨M2, hM2, hb2⟩ := glueFrom_polyBound a P K hb m (by omega)
    refine ⟨M1 + M2, add_nonneg hM1 hM2, fun t ↦ ?_⟩
    simp only [glueFrom]
    have h1t : 0 ≤ 1 + t ^ 4 := by positivity
    split_ifs
    · exact (hb1 t).trans (by nlinarith)
    · exact (hb2 t).trans (by nlinarith)

private lemma one_add_abs_pow4_le (t : ℝ) : (1 + |t|) ^ 4 ≤ 8 * (1 + t ^ 4) := by
  have hsq : |t| ^ 2 = t ^ 2 := sq_abs t
  have h4 : |t| ^ 4 = t ^ 4 := by rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hsq, ← pow_mul]
  have hid : 8 * (1 + t ^ 4) - (1 + |t|) ^ 4
      = (|t| - 1) ^ 2 * (7 * |t| ^ 2 + 10 * |t| + 7) := by
    nlinarith [hsq, h4]
  nlinarith [sq_nonneg (|t| - 1), sq_nonneg |t|, abs_nonneg t]

private lemma evalInt_deg3_bound (c : ℝ) (c0 c1 c2 c3 : Int) (u0 h : ℝ) (hh : 0 < h) :
    ∃ M ≥ 0, ∀ t : ℝ,
      |c * evalInt [c0, c1, c2, c3] ((t - u0) / h)| ≤ M * (1 + t ^ 4) := by
  set B : ℝ := (1 + |u0|) / h
  have hB : 0 ≤ B := div_nonneg (by positivity) hh.le
  set Bmax : ℝ := 1 + B
  have hBmax1 : 1 ≤ Bmax := by simp [Bmax]; positivity
  set Csum : ℝ := |c| * (|(c0 : ℝ)| + |(c1 : ℝ)| + |(c2 : ℝ)| + |(c3 : ℝ)|)
  refine ⟨8 * Csum * Bmax ^ 4, by positivity, fun t ↦ ?_⟩
  set w := (t - u0) / h
  have hw_le : |w| ≤ Bmax * (1 + |t|) := by
    have h1 : |t - u0| ≤ (1 + |u0|) * (1 + |t|) :=
      (abs_sub _ _).trans (by nlinarith [abs_nonneg t, abs_nonneg u0])
    have h2 : |w| = |t - u0| / h := by simp [w, abs_div, abs_of_pos hh]
    rw [h2, div_le_iff₀ hh]
    have hhB : B * (1 + |t|) * h = (1 + |u0|) * (1 + |t|) := by
      simp only [B]; field_simp [hh.ne']
    have hBB : B * (1 + |t|) * h ≤ Bmax * (1 + |t|) * h := by
      simp only [Bmax]; nlinarith [abs_nonneg t, hh.le]
    linarith
  have h1t : 1 ≤ 1 + |t| := by linarith [abs_nonneg t]
  have hw_pow : ∀ j ≤ 4, |w| ^ j ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := fun j hj ↦ by
    have hj_le : |w| ^ j ≤ (Bmax * (1 + |t|)) ^ j := pow_le_pow_left₀ (abs_nonneg w) hw_le j
    rw [mul_pow] at hj_le
    exact hj_le.trans (mul_le_mul (pow_le_pow_right₀ hBmax1 hj)
      (pow_le_pow_right₀ h1t hj) (by positivity) (by positivity))
  have hw0 : 1 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := by simpa using hw_pow 0 (by omega)
  have hw1 : |w| ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := by simpa using hw_pow 1 (by omega)
  have hw2 : |w| ^ 2 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := hw_pow 2 (by omega)
  have hw3 : |w| ^ 3 ≤ Bmax ^ 4 * (1 + |t|) ^ 4 := hw_pow 3 (by omega)
  have heval : evalInt [c0, c1, c2, c3] w
      = (c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3 := by
    simp [evalInt]; ring
  rw [abs_mul, heval]
  have htri : |(c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2 + (c3 : ℝ) * w ^ 3|
      ≤ |(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2 + |(c3 : ℝ)| * |w| ^ 3 := by
    have a1 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w + (c2 : ℝ) * w ^ 2) ((c3 : ℝ) * w ^ 3)
    have a2 := abs_add_le ((c0 : ℝ) + (c1 : ℝ) * w) ((c2 : ℝ) * w ^ 2)
    have a3 := abs_add_le (c0 : ℝ) ((c1 : ℝ) * w)
    rw [abs_mul, abs_pow] at a1 a2
    rw [abs_mul] at a3
    linarith
  have hmul := mul_le_mul_of_nonneg_left htri (abs_nonneg c)
  have hstep : |c| * (|(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2 + |(c3 : ℝ)| * |w| ^ 3)
      ≤ Csum * (Bmax ^ 4 * (1 + |t|) ^ 4) := by
    set P4 := Bmax ^ 4 * (1 + |t|) ^ 4
    have b0 := mul_le_mul_of_nonneg_left hw0 (mul_nonneg (abs_nonneg c) (abs_nonneg (c0 : ℝ)))
    have b1 := mul_le_mul_of_nonneg_left hw1 (mul_nonneg (abs_nonneg c) (abs_nonneg (c1 : ℝ)))
    have b2 := mul_le_mul_of_nonneg_left hw2 (mul_nonneg (abs_nonneg c) (abs_nonneg (c2 : ℝ)))
    have b3 := mul_le_mul_of_nonneg_left hw3 (mul_nonneg (abs_nonneg c) (abs_nonneg (c3 : ℝ)))
    have heqL : |c| * (|(c0 : ℝ)| + |(c1 : ℝ)| * |w| + |(c2 : ℝ)| * |w| ^ 2 + |(c3 : ℝ)| * |w| ^ 3)
        = (|c| * |(c0 : ℝ)|) * 1 + (|c| * |(c1 : ℝ)|) * |w|
          + (|c| * |(c2 : ℝ)|) * |w| ^ 2 + (|c| * |(c3 : ℝ)|) * |w| ^ 3 := by ring
    have heqR : Csum * P4 = (|c| * |(c0 : ℝ)|) * P4 + (|c| * |(c1 : ℝ)|) * P4
        + (|c| * |(c2 : ℝ)|) * P4 + (|c| * |(c3 : ℝ)|) * P4 := by simp only [Csum]; ring
    linarith
  have h8 := one_add_abs_pow4_le t
  have hCB : 0 ≤ Csum * Bmax ^ 4 := by positivity
  exact hmul.trans (hstep.trans (by nlinarith))

private lemma hasDerivAt_scaled_deg3 (c : ℝ) (c0 c1 c2 c3 : Int) (u0 h : ℝ)
    (hh : h ≠ 0) (t : ℝ) :
    HasDerivAt
      (fun y ↦ c * evalInt [c0, c1, c2, c3] ((y - u0) / h))
      ((c / h) * evalInt [c1, 2 * c2, 3 * c3] ((t - u0) / h)) t := by
  set w : ℝ → ℝ := fun y ↦ (y - u0) / h
  have hw : HasDerivAt w (1 / h) t := by
    have h1 := ((hasDerivAt_id' t).sub_const u0).div_const h
    simpa [w, div_eq_mul_inv] using h1
  have hpoly : ∀ x : ℝ, HasDerivAt
      (fun z : ℝ ↦ (c0 : ℝ) + (c1 : ℝ) * z + (c2 : ℝ) * z ^ 2 + (c3 : ℝ) * z ^ 3)
      ((c1 : ℝ) + 2 * (c2 : ℝ) * x + 3 * (c3 : ℝ) * x ^ 2) x := fun x ↦ by
    have d1 := ((hasDerivAt_id' x).const_mul (c1 : ℝ)).const_add (c0 : ℝ)
    have d2 := (hasDerivAt_pow 2 x).const_mul (c2 : ℝ)
    have d3 := (hasDerivAt_pow 3 x).const_mul (c3 : ℝ)
    exact ((d1.add d2).add d3).congr_deriv (by ring)
  have hcomp := ((hpoly (w t)).comp t hw).const_mul c
  refine (hcomp.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
  · dsimp only [Function.comp_apply]
    simp only [evalInt_cons, evalInt_nil]
    ring
  · simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_ofNat, w]
    field_simp [hh]
    ring

def knotR (knots : List ℕ) (k : ℕ) : ℝ :=
  (knots.getD k 0 : ℝ) / 20

lemma knotR_sub (knots : List ℕ) (m : ℕ) :
    knotR knots (m + 1) - knotR knots m
      = (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ) / 20 := by
  unfold knotR
  push_cast
  ring

private lemma scalarScale_pos : (0 : ℝ) < (chaos4ScalarScale : ℝ) := by
  norm_num [chaos4ScalarScale]

private lemma scalarScale_ne : (chaos4ScalarScale : ℝ) ≠ 0 :=
  scalarScale_pos.ne'

private lemma mq_pos : (0 : ℝ) < (chaos4MQ : ℝ) := by
  norm_num [chaos4MQ]

private lemma omScale_pos : (0 : ℝ) < (chaos4OmScale : ℝ) := by
  norm_num [chaos4OmScale]

section splines

variable (knots : List ℕ) (K : ℕ)

/-- Piecewise-quadratic / piecewise-linear `C¹` spline pair `(G, φ)` supported on `[0, a_K]`
with scale `40 * S` (covers `Gk[0..2]`, `G82`, `G83`, and `Hk[0..2]`). -/
def linPiece (arr : List Int) (m : ℕ) (t : ℝ) : ℝ :=
  if m < K then
    (1 / (chaos4ScalarScale : ℝ))
      * evalInt (pLinW (arr.getD m 0) (arr.getD (m + 1) 0))
          ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
  else 0

def quadPrimPiece (arr prim40 : List Int) (m : ℕ) (t : ℝ) : ℝ :=
  if m < K then
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    (1 / (40 * (chaos4ScalarScale : ℝ)))
      * evalInt [prim40.getD m 0, 2 * dm * arr.getD m 0, dm * (arr.getD (m + 1) 0 - arr.getD m 0)]
          ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
  else 0

def linSpline (arr : List Int) : ℝ → ℝ :=
  glueFrom (knotR knots) (linPiece knots K arr) K K

def quadPrimSpline (arr prim40 : List Int) : ℝ → ℝ :=
  glueFrom (knotR knots) (quadPrimPiece knots K arr prim40) K K

lemma quadPrimSpline_spec {arr prim40 : List Int}
    (hknots : ∀ m < K, knots.getD m 0 < knots.getD (m + 1) 0)
    (hstep : ∀ m < K, prim40.getD (m + 1) 0
      = prim40.getD m 0
        + ((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int))
          * (arr.getD m 0 + arr.getD (m + 1) 0))
    (hprimK : prim40.getD K 0 = 0) (harrK : arr.getD K 0 = 0) :
    (∀ t, HasDerivAt (quadPrimSpline knots K arr prim40) (linSpline knots K arr t) t) ∧
    quadPrimSpline knots K arr prim40 (knotR knots 0)
      = (prim40.getD 0 0 : ℝ) / (40 * (chaos4ScalarScale : ℝ)) ∧
    linSpline knots K arr (knotR knots 0)
      = (arr.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ) ∧
    (∀ m < K, ∀ t, knotR knots m ≤ t → t ≤ knotR knots (m + 1) →
      quadPrimSpline knots K arr prim40 t = quadPrimPiece knots K arr prim40 m t ∧
      linSpline knots K arr t = linPiece knots K arr m t) ∧
    (∀ t, knotR knots K ≤ t →
      quadPrimSpline knots K arr prim40 t = 0 ∧ linSpline knots K arr t = 0) ∧
    (∃ M ≥ 0, ∀ t, |quadPrimSpline knots K arr prim40 t| ≤ M * (1 + t ^ 4)) ∧
    (∃ M ≥ 0, ∀ t, |linSpline knots K arr t| ≤ M * (1 + t ^ 4)) := by
  have ha : ∀ m < K, knotR knots m < knotR knots (m + 1) := fun m hm ↦ by
    unfold knotR
    have hlt : (knots.getD m 0 : ℝ) < (knots.getD (m + 1) 0 : ℝ) := by exact_mod_cast hknots m hm
    linarith
  have hd : ∀ m ≤ K, ∀ t, HasDerivAt (quadPrimPiece knots K arr prim40 m)
      (linPiece knots K arr m t) t := fun m hm t ↦ by
    rcases hm.lt_or_eq with hlt | heq
    · set dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
      have hdm_pos : (0 : Int) < dm := by
        have := hknots m hlt; omega
      have hdm_ne : (dm : ℝ) ≠ 0 := by exact_mod_cast hdm_pos.ne'
      have hh_eq : knotR knots (m + 1) - knotR knots m = (dm : ℝ) / 20 := knotR_sub knots m
      have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := by
        rw [hh_eq]; exact div_ne_zero hdm_ne (by norm_num)
      have hd0 := hasDerivAt_scaled_deg3 (1 / (40 * (chaos4ScalarScale : ℝ)))
        (prim40.getD m 0) (2 * dm * arr.getD m 0) (dm * (arr.getD (m + 1) 0 - arr.getD m 0)) 0
        (knotR knots m) (knotR knots (m + 1) - knotR knots m) hh_ne t
      refine (hd0.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [quadPrimPiece, dm]
        simp only [hlt, ↓reduceIte, evalInt_cons, evalInt_nil]
        ring
      · dsimp only [linPiece]
        rw [ite_eq_left hlt, hh_eq]
        simp only [pLinW, evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_sub, Int.cast_ofNat]
        field_simp [hdm_ne, scalarScale_ne]
        ring
    · subst m
      change HasDerivAt (fun y : ℝ ↦ quadPrimPiece knots K arr prim40 K y)
        (linPiece knots K arr K t) t
      simp only [quadPrimPiece, linPiece, lt_irrefl, ↓reduceIte]
      exact hasDerivAt_const t (0 : ℝ)
  have hv_match : ∀ m < K, quadPrimPiece knots K arr prim40 m (knotR knots (m + 1))
      = quadPrimPiece knots K arr prim40 (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [quadPrimPiece, hm, ↓reduceIte, div_self hh_ne]
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      rw [hstep m hm]
      push_cast; ring
    · have hmK : m + 1 = K := by omega
      simp only [hm1, ↓reduceIte, evalInt_cons, evalInt_nil]
      have h0 : prim40.getD (m + 1) 0 = 0 := hmK ▸ hprimK
      have h1 := hstep m hm
      rw [h0] at h1
      have hsum0 : (prim40.getD m 0 : ℝ)
          + (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ)
            * ((arr.getD m 0 : ℝ) + (arr.getD (m + 1) 0 : ℝ)) = 0 := by
        exact_mod_cast h1.symm
      push_cast at hsum0 ⊢
      rw [show (prim40.getD m 0 : ℝ) + 1 * (2 * ((knots.getD (m + 1) 0 : ℝ) - (knots.getD m 0 : ℝ))
        * (arr.getD m 0 : ℝ) + 1 * (((knots.getD (m + 1) 0 : ℝ) - (knots.getD m 0 : ℝ))
          * ((arr.getD (m + 1) 0 : ℝ) - (arr.getD m 0 : ℝ)) + 1 * 0)) = 0 by linarith, mul_zero]
  have hd_match : ∀ m < K, linPiece knots K arr m (knotR knots (m + 1))
      = linPiece knots K arr (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [linPiece, hm, ↓reduceIte, div_self hh_ne]
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, pLinW, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hmK : m + 1 = K := by omega
      simp only [hm1, ↓reduceIte, pLinW, evalInt_cons, evalInt_nil]
      have haK : arr.getD (m + 1) 0 = 0 := hmK ▸ harrK
      rw [haK]; push_cast; ring
  obtain ⟨hderiv, hv0, hd0, hseg, htail⟩ :=
    glueFrom_deriv_and_val (knotR knots) (quadPrimPiece knots K arr prim40)
      (linPiece knots K arr) K ha hd hv_match hd_match K le_rfl
  simp only [Nat.sub_self] at hv0 hd0 hseg
  have hv0' : quadPrimSpline knots K arr prim40 (knotR knots 0)
      = (prim40.getD 0 0 : ℝ) / (40 * (chaos4ScalarScale : ℝ)) := by
    rw [quadPrimSpline, hv0]
    by_cases hK0 : 0 < K
    · simp only [quadPrimPiece, hK0, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      ring
    · have hKeq : K = 0 := by omega
      subst K
      simp only [quadPrimPiece, lt_irrefl, ↓reduceIte, hprimK, Int.cast_zero, zero_div]
  have hd0' : linSpline knots K arr (knotR knots 0)
      = (arr.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ) := by
    rw [linSpline, hd0]
    by_cases hK0 : 0 < K
    · simp only [linPiece, hK0, ↓reduceIte, sub_self, zero_div, pLinW, evalInt_cons, evalInt_nil]
      ring
    · have hKeq : K = 0 := by omega
      subst K
      simp only [linPiece, lt_irrefl, ↓reduceIte, harrK, Int.cast_zero, zero_div]
  have htail' : ∀ t, knotR knots K ≤ t →
      quadPrimSpline knots K arr prim40 t = 0 ∧ linSpline knots K arr t = 0 := fun t ht ↦ by
    have ht0 := htail t ht
    simpa [quadPrimSpline, linSpline, quadPrimPiece, linPiece] using ht0
  have hbG : ∃ M ≥ 0, ∀ t, |quadPrimSpline knots K arr prim40 t| ≤ M * (1 + t ^ 4) := by
    refine glueFrom_polyBound _ _ K (fun k hk ↦ ?_) K le_rfl
    rcases hk.lt_or_eq with hlt | rfl
    · obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (40 * (chaos4ScalarScale : ℝ)))
        (prim40.getD k 0)
        (2 * ((knots.getD (k + 1) 0 : Int) - (knots.getD k 0 : Int)) * arr.getD k 0)
        (((knots.getD (k + 1) 0 : Int) - (knots.getD k 0 : Int))
          * (arr.getD (k + 1) 0 - arr.getD k 0)) 0
        (knotR knots k) (knotR knots (k + 1) - knotR knots k) (sub_pos.2 (ha k hlt))
      refine ⟨M, hM, fun t ↦ ?_⟩
      simpa [quadPrimPiece, hlt, evalInt] using hb t
    · exact ⟨0, le_rfl, fun t ↦ by simp [quadPrimPiece]⟩
  have hbPhi : ∃ M ≥ 0, ∀ t, |linSpline knots K arr t| ≤ M * (1 + t ^ 4) := by
    refine glueFrom_polyBound _ _ K (fun k hk ↦ ?_) K le_rfl
    rcases hk.lt_or_eq with hlt | rfl
    · obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (chaos4ScalarScale : ℝ))
        (arr.getD k 0) (arr.getD (k + 1) 0 - arr.getD k 0) 0 0
        (knotR knots k) (knotR knots (k + 1) - knotR knots k) (sub_pos.2 (ha k hlt))
      refine ⟨M, hM, fun t ↦ ?_⟩
      simpa [linPiece, hlt, pLinW, evalInt] using hb t
    · exact ⟨0, le_rfl, fun t ↦ by simp [linPiece]⟩
  exact ⟨hderiv, hv0', hd0', fun m hm t hlo hhi ↦ hseg m (Nat.zero_le _) hm t hlo hhi,
    htail', hbG, hbPhi⟩

/-- Cubic primitive `H9` of `G8` (`quadPrimSpline`) with scale `2400 * S` (covers `H92, H93`). -/
def cubH9Piece (phi8 g8_40 h9_2400 : List Int) (m : ℕ) (t : ℝ) : ℝ :=
  if m < K then
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    (1 / (2400 * (chaos4ScalarScale : ℝ)))
      * evalInt [h9_2400.getD m 0, 3 * dm * g8_40.getD m 0,
          3 * dm * dm * phi8.getD m 0, dm * dm * (phi8.getD (m + 1) 0 - phi8.getD m 0)]
          ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
  else 0

def cubH9Spline (phi8 g8_40 h9_2400 : List Int) : ℝ → ℝ :=
  glueFrom (knotR knots) (cubH9Piece knots K phi8 g8_40 h9_2400) K K

lemma cubH9Spline_spec {phi8 : List Int}
    (hknots : ∀ m < K, knots.getD m 0 < knots.getD (m + 1) 0)
    (hg8K : (gLinKnots40 knots phi8 K).getD K 0 = 0)
    (_hphi8K : phi8.getD K 0 = 0) :
    let g8_40 := gLinKnots40 knots phi8 K
    let h9_2400 := h9Knots2400 knots phi8 g8_40 K
    (∀ t, HasDerivAt (cubH9Spline knots K phi8 g8_40 h9_2400)
      (quadPrimSpline knots K phi8 g8_40 t) t) ∧
    (∀ m < K, ∀ t, knotR knots m ≤ t → t ≤ knotR knots (m + 1) →
      cubH9Spline knots K phi8 g8_40 h9_2400 t
        = cubH9Piece knots K phi8 g8_40 h9_2400 m t) ∧
    (∀ t, knotR knots K ≤ t → cubH9Spline knots K phi8 g8_40 h9_2400 t = 0) ∧
    (∃ M ≥ 0, ∀ t, |cubH9Spline knots K phi8 g8_40 h9_2400 t| ≤ M * (1 + t ^ 4)) := by
  set g8_40 := gLinKnots40 knots phi8 K
  set h9_2400 := h9Knots2400 knots phi8 g8_40 K
  have ha : ∀ m < K, knotR knots m < knotR knots (m + 1) := fun m hm ↦ by
    unfold knotR
    have hlt : (knots.getD m 0 : ℝ) < (knots.getD (m + 1) 0 : ℝ) := by exact_mod_cast hknots m hm
    linarith
  have hd : ∀ m ≤ K, ∀ t, HasDerivAt (cubH9Piece knots K phi8 g8_40 h9_2400 m)
      (quadPrimPiece knots K phi8 g8_40 m t) t := fun m hm t ↦ by
    rcases hm.lt_or_eq with hlt | heq
    · set dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
      have hdm_pos : (0 : Int) < dm := by have := hknots m hlt; omega
      have hdm_ne : (dm : ℝ) ≠ 0 := by exact_mod_cast hdm_pos.ne'
      have hh_eq : knotR knots (m + 1) - knotR knots m = (dm : ℝ) / 20 := knotR_sub knots m
      have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := by
        rw [hh_eq]; exact div_ne_zero hdm_ne (by norm_num)
      have hd0 := hasDerivAt_scaled_deg3 (1 / (2400 * (chaos4ScalarScale : ℝ)))
        (h9_2400.getD m 0) (3 * dm * g8_40.getD m 0) (3 * dm * dm * phi8.getD m 0)
        (dm * dm * (phi8.getD (m + 1) 0 - phi8.getD m 0))
        (knotR knots m) (knotR knots (m + 1) - knotR knots m) hh_ne t
      refine (hd0.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [cubH9Piece, dm]
        rw [ite_eq_left hlt]
      · dsimp only [quadPrimPiece]
        rw [ite_eq_left hlt]
        change _ = (1 / (40 * (chaos4ScalarScale : ℝ)))
          * evalInt [g8_40.getD m 0, 2 * dm * phi8.getD m 0,
              dm * (phi8.getD (m + 1) 0 - phi8.getD m 0)]
              ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
        set w := (t - knotR knots m) / (knotR knots (m + 1) - knotR knots m)
        rw [hh_eq]
        simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_sub, Int.cast_ofNat]
        field_simp [hdm_ne, scalarScale_ne]
        ring
    · subst m
      change HasDerivAt (fun y : ℝ ↦ cubH9Piece knots K phi8 g8_40 h9_2400 K y)
        (quadPrimPiece knots K phi8 g8_40 K t) t
      simp only [cubH9Piece, quadPrimPiece, lt_irrefl, ↓reduceIte]
      exact hasDerivAt_const t (0 : ℝ)
  have hv_match : ∀ m < K, cubH9Piece knots K phi8 g8_40 h9_2400 m (knotR knots (m + 1))
      = cubH9Piece knots K phi8 g8_40 h9_2400 (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [cubH9Piece, hm, ↓reduceIte, div_self hh_ne]
    have hst := h9Knots2400_getD_succ knots phi8 g8_40 hm
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      change _ = (1 / (2400 * (chaos4ScalarScale : ℝ))) * ((h9_2400.getD (m + 1) 0 : ℝ) + _)
      rw [hst]; push_cast; ring
    · have hmK : m + 1 = K := by omega
      simp only [hm1, ↓reduceIte, evalInt_cons, evalInt_nil]
      have hend : h9_2400.getD (m + 1) 0 = 0 := hmK ▸ h9Knots2400_getD_end knots phi8 g8_40 K
      rw [hend] at hst
      have h0 : (h9_2400.getD m 0 : ℝ)
          + (3 * (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ)
              * (g8_40.getD m 0 : ℝ)
            + (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ)
              * (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ)
              * (2 * (phi8.getD m 0 : ℝ) + (phi8.getD (m + 1) 0 : ℝ))) = 0 := by
        exact_mod_cast hst.symm
      push_cast at h0 ⊢
      set dR : ℝ := (knots.getD (m + 1) 0 : ℝ) - (knots.getD m 0 : ℝ)
      rw [show (h9_2400.getD m 0 : ℝ) + 1 * (3 * dR * (g8_40.getD m 0 : ℝ)
        + 1 * (3 * dR * dR * (phi8.getD m 0 : ℝ)
          + 1 * (dR * dR * ((phi8.getD (m + 1) 0 : ℝ) - (phi8.getD m 0 : ℝ)) + 1 * 0))) = 0
        by linarith, mul_zero]
  have hd_match : ∀ m < K, quadPrimPiece knots K phi8 g8_40 m (knotR knots (m + 1))
      = quadPrimPiece knots K phi8 g8_40 (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [quadPrimPiece, hm, ↓reduceIte, div_self hh_ne]
    have hst := gLinKnots40_getD_succ knots phi8 hm
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      change _ = (1 / (40 * (chaos4ScalarScale : ℝ))) * ((g8_40.getD (m + 1) 0 : ℝ) + _)
      rw [hst]; push_cast; ring
    · have hmK : m + 1 = K := by omega
      simp only [hm1, ↓reduceIte, evalInt_cons, evalInt_nil]
      have hend : g8_40.getD (m + 1) 0 = 0 := hmK ▸ hg8K
      rw [hend] at hst
      have h0 : (g8_40.getD m 0 : ℝ)
          + (((knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int) : Int) : ℝ)
            * ((phi8.getD m 0 : ℝ) + (phi8.getD (m + 1) 0 : ℝ)) = 0 := by
        exact_mod_cast hst.symm
      push_cast at h0 ⊢
      set dR : ℝ := (knots.getD (m + 1) 0 : ℝ) - (knots.getD m 0 : ℝ)
      rw [show (g8_40.getD m 0 : ℝ) + 1 * (2 * dR * (phi8.getD m 0 : ℝ)
        + 1 * (dR * ((phi8.getD (m + 1) 0 : ℝ) - (phi8.getD m 0 : ℝ)) + 1 * 0)) = 0
        by linarith, mul_zero]
  obtain ⟨hderiv, _, _, hseg, htail⟩ :=
    glueFrom_deriv_and_val (knotR knots) (cubH9Piece knots K phi8 g8_40 h9_2400)
      (quadPrimPiece knots K phi8 g8_40) K ha hd hv_match hd_match K le_rfl
  simp only [Nat.sub_self] at hseg
  have hbH : ∃ M ≥ 0, ∀ t, |cubH9Spline knots K phi8 g8_40 h9_2400 t| ≤ M * (1 + t ^ 4) := by
    refine glueFrom_polyBound _ _ K (fun k hk ↦ ?_) K le_rfl
    rcases hk.lt_or_eq with hlt | heq
    · set dm : Int := (knots.getD (k + 1) 0 : Int) - (knots.getD k 0 : Int)
      obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (2400 * (chaos4ScalarScale : ℝ)))
        (h9_2400.getD k 0) (3 * dm * g8_40.getD k 0) (3 * dm * dm * phi8.getD k 0)
        (dm * dm * (phi8.getD (k + 1) 0 - phi8.getD k 0))
        (knotR knots k) (knotR knots (k + 1) - knotR knots k) (sub_pos.2 (ha k hlt))
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [cubH9Piece]
      rw [ite_eq_left hlt]
      exact hb t
    · subst k
      exact ⟨0, le_rfl, fun t ↦ by simp [cubH9Piece]⟩
  exact ⟨hderiv, fun m hm t hlo hhi ↦ (hseg m (Nat.zero_le _) hm t hlo hhi).1,
    fun t ht ↦ by simpa [cubH9Spline, cubH9Piece] using (htail t ht).1, hbH⟩

/-- Primary `(G0, φ0)` cubic/quadratic spline with linear tail on `[a_K, ∞)`. -/
def phi0Piece (phi0 b2 : List Int) (m : ℕ) (t : ℝ) : ℝ :=
  if m < K then
    (1 / (chaos4ScalarScale : ℝ))
      * evalInt [phi0.getD m 0, phi0.getD (m + 1) 0 - phi0.getD m 0 + b2.getD m 0, -b2.getD m 0]
          ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
  else
    (phi0.getD K 0 : ℝ) / (chaos4ScalarScale : ℝ)

def g0Piece (phi0 b2 g0_120 : List Int) (m : ℕ) (t : ℝ) : ℝ :=
  if m < K then
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    (1 / (120 * (chaos4ScalarScale : ℝ)))
      * evalInt [g0_120.getD m 0, 6 * dm * phi0.getD m 0,
          3 * dm * (phi0.getD (m + 1) 0 - phi0.getD m 0 + b2.getD m 0), -2 * dm * b2.getD m 0]
          ((t - knotR knots m) / (knotR knots (m + 1) - knotR knots m))
  else
    (1 / (120 * (chaos4ScalarScale : ℝ)))
      * evalInt [g0_120.getD K 0, 480 * phi0.getD K 0] ((t - knotR knots K) / 4)

def phi0Spline (phi0 b2 : List Int) : ℝ → ℝ :=
  glueFrom (knotR knots) (phi0Piece knots K phi0 b2) K K

def g0Spline (phi0 b2 g0_120 : List Int) : ℝ → ℝ :=
  glueFrom (knotR knots) (g0Piece knots K phi0 b2 g0_120) K K

lemma g0Spline_spec (phi0 b2 : List Int)
    (hknots : ∀ m < K, knots.getD m 0 < knots.getD (m + 1) 0) :
    let g0_120 := g0Knots120 knots phi0 b2 K
    (∀ t, HasDerivAt (g0Spline knots K phi0 b2 g0_120) (phi0Spline knots K phi0 b2 t) t) ∧
    g0Spline knots K phi0 b2 g0_120 (knotR knots 0) = 0 ∧
    (∀ m < K, ∀ t, knotR knots m ≤ t → t ≤ knotR knots (m + 1) →
      g0Spline knots K phi0 b2 g0_120 t = g0Piece knots K phi0 b2 g0_120 m t ∧
      phi0Spline knots K phi0 b2 t = phi0Piece knots K phi0 b2 m t) ∧
    (∀ t, knotR knots K ≤ t →
      g0Spline knots K phi0 b2 g0_120 t = g0Piece knots K phi0 b2 g0_120 K t ∧
      phi0Spline knots K phi0 b2 t = phi0Piece knots K phi0 b2 K t) ∧
    (∃ M ≥ 0, ∀ t, |g0Spline knots K phi0 b2 g0_120 t| ≤ M * (1 + t ^ 4)) ∧
    (∃ M ≥ 0, ∀ t, |phi0Spline knots K phi0 b2 t| ≤ M * (1 + t ^ 4)) := by
  set g0_120 := g0Knots120 knots phi0 b2 K
  have ha : ∀ m < K, knotR knots m < knotR knots (m + 1) := fun m hm ↦ by
    unfold knotR
    have hlt : (knots.getD m 0 : ℝ) < (knots.getD (m + 1) 0 : ℝ) := by exact_mod_cast hknots m hm
    linarith
  have hd : ∀ m ≤ K, ∀ t, HasDerivAt (g0Piece knots K phi0 b2 g0_120 m)
      (phi0Piece knots K phi0 b2 m t) t := fun m hm t ↦ by
    rcases hm.lt_or_eq with hlt | heq
    · set dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
      have hdm_pos : (0 : Int) < dm := by have := hknots m hlt; omega
      have hdm_ne : (dm : ℝ) ≠ 0 := by exact_mod_cast hdm_pos.ne'
      have hh_eq : knotR knots (m + 1) - knotR knots m = (dm : ℝ) / 20 := knotR_sub knots m
      have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := by
        rw [hh_eq]; exact div_ne_zero hdm_ne (by norm_num)
      have hd0 := hasDerivAt_scaled_deg3 (1 / (120 * (chaos4ScalarScale : ℝ)))
        (g0_120.getD m 0) (6 * dm * phi0.getD m 0)
        (3 * dm * (phi0.getD (m + 1) 0 - phi0.getD m 0 + b2.getD m 0)) (-2 * dm * b2.getD m 0)
        (knotR knots m) (knotR knots (m + 1) - knotR knots m) hh_ne t
      refine (hd0.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [g0Piece, dm]
        rw [ite_eq_left hlt]
      · dsimp only [phi0Piece]
        rw [ite_eq_left hlt, hh_eq]
        simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_sub, Int.cast_add,
          Int.cast_neg, Int.cast_ofNat]
        field_simp [hdm_ne, scalarScale_ne]
        ring
    · subst m
      have hd0 := hasDerivAt_scaled_deg3 (1 / (120 * (chaos4ScalarScale : ℝ)))
        (g0_120.getD K 0) (480 * phi0.getD K 0) 0 0 (knotR knots K) 4 (by norm_num) t
      refine (hd0.congr_of_eventuallyEq (Filter.Eventually.of_forall fun y ↦ ?_)).congr_deriv ?_
      · dsimp only [g0Piece]
        rw [ite_eq_right (lt_irrefl K)]
        simp only [evalInt_cons, evalInt_nil]
        ring
      · dsimp only [phi0Piece]
        rw [ite_eq_right (lt_irrefl K)]
        simp only [evalInt_cons, evalInt_nil, Int.cast_mul, Int.cast_ofNat]
        field_simp [scalarScale_ne]
        ring
  have hv_match : ∀ m < K, g0Piece knots K phi0 b2 g0_120 m (knotR knots (m + 1))
      = g0Piece knots K phi0 b2 g0_120 (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [g0Piece, hm, ↓reduceIte, div_self hh_ne]
    have hst := g0Knots120_getD_succ knots phi0 b2 hm
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      change _ = (1 / (120 * (chaos4ScalarScale : ℝ))) * ((g0_120.getD (m + 1) 0 : ℝ) + _)
      rw [hst]; push_cast; ring
    · have hmK : m + 1 = K := by omega
      rw [ite_eq_right hm1, ← hmK]
      simp only [sub_self, zero_div, evalInt_cons, evalInt_nil]
      rw [hst]; push_cast; ring
  have hd_match : ∀ m < K, phi0Piece knots K phi0 b2 m (knotR knots (m + 1))
      = phi0Piece knots K phi0 b2 (m + 1) (knotR knots (m + 1)) := fun m hm ↦ by
    have hh_ne : knotR knots (m + 1) - knotR knots m ≠ 0 := (sub_pos.2 (ha m hm)).ne'
    simp only [phi0Piece, hm, ↓reduceIte, div_self hh_ne]
    by_cases hm1 : m + 1 < K
    · simp only [hm1, ↓reduceIte, sub_self, zero_div, evalInt_cons, evalInt_nil]
      push_cast; ring
    · have hmK : m + 1 = K := by omega
      rw [ite_eq_right hm1, ← hmK]
      simp only [evalInt_cons, evalInt_nil]
      push_cast; ring
  obtain ⟨hderiv, hv0, _, hseg, htail⟩ :=
    glueFrom_deriv_and_val (knotR knots) (g0Piece knots K phi0 b2 g0_120)
      (phi0Piece knots K phi0 b2) K ha hd hv_match hd_match K le_rfl
  simp only [Nat.sub_self] at hv0 hseg
  have hv0' : g0Spline knots K phi0 b2 g0_120 (knotR knots 0) = 0 := by
    rw [g0Spline, hv0]
    have hg0 : g0_120.getD 0 0 = 0 := g0Knots120_getD_zero knots phi0 b2 K
    by_cases hK0 : 0 < K
    · dsimp only [g0Piece]
      rw [ite_eq_left hK0, sub_self, zero_div]
      simp only [evalInt_cons, evalInt_nil, hg0, Int.cast_zero]
      ring
    · have hKeq : K = 0 := by omega
      subst K
      dsimp only [g0Piece]
      rw [ite_eq_right (lt_irrefl 0), sub_self, zero_div]
      simp only [evalInt_cons, evalInt_nil, hg0, Int.cast_zero]
      ring
  have hbG : ∃ M ≥ 0, ∀ t, |g0Spline knots K phi0 b2 g0_120 t| ≤ M * (1 + t ^ 4) := by
    refine glueFrom_polyBound _ _ K (fun k hk ↦ ?_) K le_rfl
    rcases hk.lt_or_eq with hlt | heq
    · set dm : Int := (knots.getD (k + 1) 0 : Int) - (knots.getD k 0 : Int)
      obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (120 * (chaos4ScalarScale : ℝ)))
        (g0_120.getD k 0) (6 * dm * phi0.getD k 0)
        (3 * dm * (phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0)) (-2 * dm * b2.getD k 0)
        (knotR knots k) (knotR knots (k + 1) - knotR knots k) (sub_pos.2 (ha k hlt))
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [g0Piece]
      rw [ite_eq_left hlt]
      exact hb t
    · subst k
      obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (120 * (chaos4ScalarScale : ℝ)))
        (g0_120.getD K 0) (480 * phi0.getD K 0) 0 0 (knotR knots K) 4 (by norm_num)
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [g0Piece]
      rw [ite_eq_right (lt_irrefl K)]
      simpa [evalInt] using hb t
  have hbPhi : ∃ M ≥ 0, ∀ t, |phi0Spline knots K phi0 b2 t| ≤ M * (1 + t ^ 4) := by
    refine glueFrom_polyBound _ _ K (fun k hk ↦ ?_) K le_rfl
    rcases hk.lt_or_eq with hlt | heq
    · obtain ⟨M, hM, hb⟩ := evalInt_deg3_bound (1 / (chaos4ScalarScale : ℝ))
        (phi0.getD k 0) (phi0.getD (k + 1) 0 - phi0.getD k 0 + b2.getD k 0) (-b2.getD k 0) 0
        (knotR knots k) (knotR knots (k + 1) - knotR knots k) (sub_pos.2 (ha k hlt))
      refine ⟨M, hM, fun t ↦ ?_⟩
      dsimp only [phi0Piece]
      rw [ite_eq_left hlt]
      simpa [evalInt] using hb t
    · subst k
      refine ⟨|(phi0.getD K 0 : ℝ) / (chaos4ScalarScale : ℝ)|, abs_nonneg _, fun t ↦ ?_⟩
      dsimp only [phi0Piece]
      rw [ite_eq_right (lt_irrefl K)]
      have ht4 : 0 ≤ t ^ 4 := by positivity
      nlinarith [abs_nonneg ((phi0.getD K 0 : ℝ) / (chaos4ScalarScale : ℝ))]
  exact ⟨hderiv, hv0', fun m hm t hlo hhi ↦ hseg m (Nat.zero_le _) hm t hlo hhi,
    htail, hbG, hbPhi⟩

end splines

/-! ### Section 3: Symbolic evaluation of `PMat4` and `schur4From6` -/

private lemma vec4_get_set {α : Type*} (v : Vector α 4) (a u : Fin 4) (x : α) :
    (v.set a x).get u = if a = u then x else v.get u := by
  rcases v with ⟨⟨l⟩, hl⟩
  change l.length = 4 at hl
  rcases l with _ | ⟨x0, _ | ⟨x1, _ | ⟨x2, _ | ⟨x3, _ | ⟨_, _⟩⟩⟩⟩⟩ <;>
    try (simp only [List.length_cons, List.length_nil] at hl; omega)
  fin_cases a <;> fin_cases u <;> rfl

private lemma vec4_get_ofFn {α : Type*} (f : Fin 4 → α) (i : Fin 4) :
    (Vector.ofFn f).get i = f i := by
  fin_cases i <;> rfl

private lemma vec4_get_replicate {α : Type*} (x : α) (i : Fin 4) :
    (Vector.replicate 4 x).get i = x := by
  fin_cases i <;> rfl

def pCoord (z0 z1 z2 z3 : ℝ) : Fin 4 → ℝ
  | 0 => z0
  | 1 => z1
  | 2 => z2
  | 3 => z3

def tCoord (z0 z1 z2 z3 : ℝ) : Fin 4 → ℝ
  | 0 => z0
  | 1 => z0 + z1
  | 2 => z0 + z2
  | 3 => z0 + z3

def evalPMat4 (M : PMat4) (w z0 z1 z2 z3 : ℝ) : ℝ :=
  evalInt (getPM M 0 0) w * z0 ^ 2
    + evalInt (getPM M 1 1) w * z1 ^ 2
    + evalInt (getPM M 2 2) w * z2 ^ 2
    + evalInt (getPM M 3 3) w * z3 ^ 2
    + 2 * evalInt (getPM M 0 1) w * (z0 * z1)
    + 2 * evalInt (getPM M 0 2) w * (z0 * z2)
    + 2 * evalInt (getPM M 0 3) w * (z0 * z3)
    + 2 * evalInt (getPM M 1 2) w * (z1 * z2)
    + 2 * evalInt (getPM M 1 3) w * (z1 * z3)
    + 2 * evalInt (getPM M 2 3) w * (z2 * z3)

lemma evalPMat4_zero (w z0 z1 z2 z3 : ℝ) :
    evalPMat4 zeroPMat4 w z0 z1 z2 z3 = 0 := by
  unfold evalPMat4 zeroPMat4 getPM
  simp only [vec4_get_replicate, evalInt_nil]
  ring

private lemma getPM_set_row (M : PMat4) (a b u v : Fin 4) (q : List Int) :
    getPM (M.set a ((M.get a).set b q)) u v
      = if a = u then (if b = v then q else getPM M a v) else getPM M u v := by
  dsimp only [getPM]
  rw [vec4_get_set]
  by_cases h : a = u
  · subst h
    simp only [↓reduceIte]
    exact vec4_get_set (M.get a) b v q
  · simp only [h, ↓reduceIte]

private lemma fin4_cases (i : Fin 4) : i = 0 ∨ i = 1 ∨ i = 2 ∨ i = 3 := by
  fin_cases i <;> decide

private lemma addSymPM_eq (M : PMat4) (i j : Fin 4) (p : List Int) :
    addSymPM M i j p =
      if i.1 ≤ j.1 then M.set i ((M.get i).set j (pAdd (getPM M i j) p))
      else M.set j ((M.get j).set i (pAdd (getPM M j i) p)) := by
  by_cases h : i.1 ≤ j.1 <;> simp only [addSymPM, getPM, h, ↓reduceIte]

lemma evalPMat4_addSymPM (M : PMat4) (i j : Fin 4) (p : List Int) (w z0 z1 z2 z3 : ℝ) :
    evalPMat4 (addSymPM M i j p) w z0 z1 z2 z3
      = evalPMat4 M w z0 z1 z2 z3
        + (if i = j then 1 else 2) * evalInt p w
          * (pCoord z0 z1 z2 z3 i * pCoord z0 z1 z2 z3 j) := by
  rw [addSymPM_eq]
  rcases fin4_cases i with rfl | rfl | rfl | rfl <;>
    rcases fin4_cases j with rfl | rfl | rfl | rfl <;>
    (first | rw [ite_eq_left (by decide)] | rw [ite_eq_right (by decide)];
     first | rw [ite_eq_left (by decide)] | rw [ite_eq_right (by decide)];
     unfold evalPMat4 pCoord;
     simp only [getPM_set_row, Fin.isValue, Fin.reduceEq, ↓reduceIte, evalInt_add];
     ring)

lemma evalPMat4_addTProdPM (M : PMat4) (k1 k2 : Fin 4) (p : List Int) (sc : Int)
    (w z0 z1 z2 z3 : ℝ) :
    evalPMat4 (addTProdPM M k1 k2 p sc) w z0 z1 z2 z3
      = evalPMat4 M w z0 z1 z2 z3
        + (sc : ℝ) * (chaos4MQ : ℝ) * evalInt p w
          * tCoord z0 z1 z2 z3 k1 * tCoord z0 z1 z2 z3 k2 := by
  rcases fin4_cases k1 with rfl | rfl | rfl | rfl <;>
    rcases fin4_cases k2 with rfl | rfl | rfl | rfl <;>
    (unfold addTProdPM;
     dsimp only [];
     repeat (first | rw [ite_eq_left (by decide)] | rw [ite_eq_right (by decide)]);
     dsimp only [tCoord, chaos4MQ];
     repeat rw [evalPMat4_addSymPM];
     repeat (first | rw [ite_eq_left (by decide)] | rw [ite_eq_right (by decide)]);
     dsimp only [pCoord];
     repeat rw [evalInt_scale];
     push_cast;
     ring)

lemma schur4From6_quad_nonneg (M : PMat4) (q4Two q5Two : Vector (List Int) 4)
    {qu24 qu34 : Int} {x z0 z1 z2 z3 z4 z5 : ℝ}
    (hqu24 : 0 < qu24) (hqu34 : 0 < qu34)
    (hd1 : 0 < evalInt (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 1) x)
    (hd2 : 0 < evalInt (pSub
        (pMul (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 1)
              (getPM (schur4From6 M q4Two q5Two qu24 qu34) 2 2))
        (pMul (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 2)
              (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 2))) x)
    (hd3 : 0 < evalInt (pSymDet3
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 1)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 2)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 3)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 2 2)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 2 3)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 3 3)) x)
    (hd4 : 0 ≤ evalInt (pSymDet4
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 0 0)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 0 1)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 0 2)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 0 3)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 1)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 2)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 1 3)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 2 2)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 2 3)
        (getPM (schur4From6 M q4Two q5Two qu24 qu34) 3 3)) x) :
    0 ≤ evalPMat4 M x z0 z1 z2 z3
      + (chaos4MQ : ℝ)
        * ((evalInt (q4Two.get 0) x * z0 + evalInt (q4Two.get 1) x * z1
              + evalInt (q4Two.get 2) x * z2 + evalInt (q4Two.get 3) x * z3) * z4
            + (qu24 : ℝ) * z4 ^ 2
            + (evalInt (q5Two.get 0) x * z0 + evalInt (q5Two.get 1) x * z1
              + evalInt (q5Two.get 2) x * z2 + evalInt (q5Two.get 3) x * z3) * z5
            + (qu34 : ℝ) * z5 ^ 2) := by
  set QT := schur4From6 M q4Two q5Two qu24 qu34
  rw [evalInt_sub, evalInt_mul, evalInt_mul, ← sq] at hd2
  rw [evalInt_eq_symDet3] at hd3
  rw [evalInt_eq_symDet4] at hd4
  have hq4 := quad4_perm1230_nonneg (x0 := z0) (x1 := z1) (x2 := z2) (x3 := z3) hd1 hd2 hd3 hd4
  have hget : ∀ (i j : Fin 4), i.1 ≤ j.1 →
      evalInt (getPM QT i j) x
        = (qu24 : ℝ) * (qu34 : ℝ) * evalInt (getPM M i j) x
          - ((chaos4MQ : ℝ) / 4)
            * ((qu34 : ℝ) * evalInt (q4Two.get i) x * evalInt (q4Two.get j) x
              + (qu24 : ℝ) * evalInt (q5Two.get i) x * evalInt (q5Two.get j) x) := by
    intro i j hij
    dsimp only [QT, schur4From6, getPM]
    rw [vec4_get_ofFn, vec4_get_ofFn, ite_eq_left hij]
    simp only [evalInt_sub, evalInt_scale, evalInt_add, evalInt_mul, Int.cast_mul, chaos4MQ,
      Int.cast_ofNat]
    ring
  rw [hget 0 0 (by decide), hget 0 1 (by decide), hget 0 2 (by decide), hget 0 3 (by decide),
    hget 1 1 (by decide), hget 1 2 (by decide), hget 1 3 (by decide),
    hget 2 2 (by decide), hget 2 3 (by decide), hget 3 3 (by decide)] at hq4
  have h24 : (0 : ℝ) < (qu24 : ℝ) := by exact_mod_cast hqu24
  have h34 : (0 : ℝ) < (qu34 : ℝ) := by exact_mod_cast hqu34
  exact schur6_quad_nonneg mq_pos h24 h34 hq4

set_option allowUnsafeReducibility true in
attribute [local irreducible] zeroPMat4 addSymPM addTProdPM schur4From6

/-! ### Section 4: Pointwise majorant soundness (`[a_m, a_{m+1}]` and `[a_K, ∞)`) -/

def basePoly (r : Chaos4SOSRow) {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    MvPolynomial (Fin d) ℝ :=
  let S : ℝ := (chaos4ScalarScale : ℝ)
  C (((r.c0 - r.b2 + 3 * r.c4 - 15 * r.mr6 : Int) : ℝ) / S)
    + C (((r.b2 + 3 * r.lst1 : Int) : ℝ) / S) * F ^ 2
    + C (((-r.c4 - r.lst1 : Int) : ℝ) / S) * F ^ 4
    + C ((r.mr6 : ℝ) / S) * F ^ 6
    + C ((3 * (r.lst1 : ℝ)) / S) * (F ^ 2 * u1Poly F)
    + C ((r.ru2 : ℝ) / S) * (F ^ 2 * u2Poly F)
    + C ((r.ru3 : ℝ) / S) * (F ^ 2 * u3Poly F)
    + C ((r.mu.getD 0 0 : ℝ) / S) * u1Poly F ^ 2
    + C ((2 * (r.mu.getD 1 0 : ℝ)) / S) * (u1Poly F * u2Poly F)
    + C ((r.mu.getD 2 0 : ℝ) / S) * u2Poly F ^ 2
    + C ((2 * (r.mu.getD 3 0 : ℝ)) / S) * (u1Poly F * u3Poly F)
    + C ((2 * (r.mu.getD 4 0 : ℝ)) / S) * (u2Poly F * u3Poly F)
    + C ((r.mu.getD 5 0 : ℝ) / S) * u3Poly F ^ 2
    + C ((r.mw.getD 0 0 : ℝ) / S) * gam (u1Poly F) (u1Poly F)
    + C ((2 * (r.mw.getD 1 0 : ℝ)) / S) * gam (u1Poly F) (u2Poly F)
    + C ((r.mw.getD 2 0 : ℝ) / S) * gam (u2Poly F) (u2Poly F)
    + C ((2 * (r.mw.getD 3 0 : ℝ)) / S) * gam (u1Poly F) (u3Poly F)
    + C ((2 * (r.mw.getD 4 0 : ℝ)) / S) * gam (u2Poly F) (u3Poly F)
    + C ((r.mw.getD 5 0 : ℝ) / S) * gam (u3Poly F) (u3Poly F)
    + C ((r.qu24 : ℝ) / S) * u2Poly F ^ 4
    + C ((r.qu34 : ℝ) / S) * u3Poly F ^ 4
    + C (((r.lu33P - r.lu33M : Int) : ℝ) / S) * u3Poly F ^ 3

def totalBrackets (r : Chaos4SOSRow) {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (x : Fin d → ℝ) : ℝ :=
  let K := r.knots.length - 1
  let g0_120 := g0Knots120 r.knots r.phi0 r.phi0B2 K
  let G0 := g0Spline r.knots K r.phi0 r.phi0B2 g0_120
  let φ0 := phi0Spline r.knots K r.phi0 r.phi0B2
  let ph0 := r.phik.getD 0 []; let ph1 := r.phik.getD 1 []; let ph2 := r.phik.getD 2 []
  let ps0 := r.psik.getD 0 []; let ps1 := r.psik.getD 1 []; let ps2 := r.psik.getD 2 []
  let Gk0 := quadPrimSpline r.knots K ph0 (gLinKnots40 r.knots ph0 K)
  let φk0 := linSpline r.knots K ph0
  let Gk1 := quadPrimSpline r.knots K ph1 (gLinKnots40 r.knots ph1 K)
  let φk1 := linSpline r.knots K ph1
  let Gk2 := quadPrimSpline r.knots K ph2 (gLinKnots40 r.knots ph2 K)
  let φk2 := linSpline r.knots K ph2
  let Hk0 := quadPrimSpline r.knots K ps0 (hLinKnots40 r.knots ps0 K)
  let ψk0 := linSpline r.knots K ps0
  let Hk1 := quadPrimSpline r.knots K ps1 (hLinKnots40 r.knots ps1 K)
  let ψk1 := linSpline r.knots K ps1
  let Hk2 := quadPrimSpline r.knots K ps2 (hLinKnots40 r.knots ps2 K)
  let ψk2 := linSpline r.knots K ps2
  let g82_40 := gLinKnots40 r.knots r.phi82 K
  let g83_40 := gLinKnots40 r.knots r.phi83 K
  let G82 := quadPrimSpline r.knots K r.phi82 g82_40
  let φ82 := linSpline r.knots K r.phi82
  let H92 := cubH9Spline r.knots K r.phi82 g82_40 (h9Knots2400 r.knots r.phi82 g82_40 K)
  let G83 := quadPrimSpline r.knots K r.phi83 g83_40
  let φ83 := linSpline r.knots K r.phi83
  let H93 := cubH9Spline r.knots K r.phi83 g83_40 (h9Knots2400 r.knots r.phi83 g83_40 K)
  let rx := |eval x F|
  let t1 := eval x (tau1 F)
  let br0 := (4 * t1 * φ0 rx - 4 * rx * G0 rx) * eval x (1 : MvPolynomial (Fin d) ℝ)
    + sgnR (eval x F) * eval x (gam F 1) * G0 rx
  let br1 := (4 * t1 * φk0 rx - 4 * rx * Gk0 rx) * eval x (u1Poly F)
    + sgnR (eval x F) * eval x (gam F (u1Poly F)) * Gk0 rx
  let br2 := (4 * t1 * φk1 rx - 4 * rx * Gk1 rx) * eval x (u2Poly F)
    + sgnR (eval x F) * eval x (gam F (u2Poly F)) * Gk1 rx
  let br3 := (4 * t1 * φk2 rx - 4 * rx * Gk2 rx) * eval x (u3Poly F)
    + sgnR (eval x F) * eval x (gam F (u3Poly F)) * Gk2 rx
  let ou1 := sgnR (eval x F) * eval x (gam F (u1Poly F)) * ψk0 rx
    + eval x (ouL (u1Poly F)) * Hk0 rx
  let ou2 := sgnR (eval x F) * eval x (gam F (u2Poly F)) * ψk1 rx
    + eval x (ouL (u2Poly F)) * Hk1 rx
  let ou3 := sgnR (eval x F) * eval x (gam F (u3Poly F)) * ψk2 rx
    + eval x (ouL (u3Poly F)) * Hk2 rx
  let br82 := (4 * t1 * φ82 rx - 4 * rx * G82 rx) * (eval x (u2Poly F)) ^ 2
    - eval x (ouL (u2Poly F ^ 2)) * H92 rx
  let br83 := (4 * t1 * φ83 rx - 4 * rx * G83 rx) * (eval x (u3Poly F)) ^ 2
    - eval x (ouL (u3Poly F ^ 2)) * H93 rx;
  -(br0 + br1 + br2 + br3 + ou1 + ou2 + ou3 + br82 + br83)

private lemma lin_interp_nonneg {v0 v1 : Int} {w : ℝ}
    (hv0 : 0 ≤ v0) (hv1 : 0 ≤ v1) (hw0 : 0 ≤ w) (hw1 : w ≤ 1) :
    0 ≤ evalInt (pLinW v0 v1) w := by
  have hw1' : 0 ≤ 1 - w := sub_nonneg.2 hw1
  have h0 : (0 : ℝ) ≤ (v0 : ℝ) := by exact_mod_cast hv0
  have h1 : (0 : ℝ) ≤ (v1 : ℝ) := by exact_mod_cast hv1
  have heq : evalInt (pLinW v0 v1) w = (1 - w) * (v0 : ℝ) + w * (v1 : ℝ) := by
    simp [pLinW, evalInt]; ring
  rw [heq]; positivity

private lemma eval_ouL_u2_sq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (x : Fin d → ℝ) :
    eval x (ouL (u2Poly F ^ 2))
      = 2 * eval x (gam (u2Poly F) (u2Poly F))
        - 8 * ((eval x (u2Poly F)) ^ 2 - eval x (u2Poly F) * eval x (u3Poly F)) := by
  rw [sq, ouL_mul, ouL_u2Poly hF]
  simp only [map_add, map_mul, map_neg, map_sub, map_ofNat]
  ring

private lemma eval_ouL_u3_sq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (hunit : gaussE d (F ^ 2) = 1) (x : Fin d → ℝ) :
    eval x (ouL (u3Poly F ^ 2))
      = 2 * eval x (gam (u3Poly F) (u3Poly F)) - 4 * (eval x (u3Poly F)) ^ 2 := by
  rw [sq, ouL_mul, ouL_u3Poly hF hunit]
  simp only [map_add, map_mul, map_neg, map_ofNat]
  ring

private lemma pos_of_sub_one_ge_one {n : ℕ} (h : 1 ≤ n - 1) : 0 < n :=
  Nat.pos_of_ne_zero fun h0 ↦ by subst h0; cases h

private lemma sub3_len {L : List (List Int)} {K : ℕ} (hL : L.length = 3)
    (hall : ∀ a ∈ L, a.length = K + 1) {j : ℕ} (hj : j < 3) :
    (L.getD j []).length = K + 1 := by
  have hj' : j < L.length := hL.symm ▸ hj
  rw [List.getD_eq_getElem _ _ hj']
  exact hall L[j] (List.getElem_mem hj')

private lemma getD_K_zero_of_one {L : List Int} {K : ℕ}
    (hlen : L.length = K + 1) (h1 : L.getD K 1 = 0) :
    L.getD K 0 = 0 :=
  (getD_eq_of_lt L (hlen.symm ▸ Nat.lt_succ_self K) 0 1).trans h1

private lemma getD_zero_zero_of_one {L : List Int} {K : ℕ}
    (hlen : L.length = K + 1) (h1 : L.getD 0 1 = 0) :
    L.getD 0 0 = 0 :=
  (getD_eq_of_lt L (hlen.symm ▸ Nat.zero_lt_succ K) 0 1).trans h1

private lemma gLinKnots40_length (knots : List ℕ) (arr : List Int) (K : ℕ) :
    (gLinKnots40 knots arr K).length = K + 1 := by
  simp [gLinKnots40, prefixSums, prefixSumsAux_length]

private lemma cone2_int_interp_nonneg
    (a0 b0 l0 a1 b1 l1 : Int) {c w X Y S : ℝ}
    (hc : 0 ≤ c) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (ha0 : 0 ≤ a0) (hb0 : 0 ≤ b0) (hl0 : c * (l0 : ℝ) * (l0 : ℝ) ≤ (a0 : ℝ) * (b0 : ℝ))
    (ha1 : 0 ≤ a1) (hb1 : 0 ≤ b1) (hl1 : c * (l1 : ℝ) * (l1 : ℝ) ≤ (a1 : ℝ) * (b1 : ℝ))
    (hX : 0 ≤ X) (hY : 0 ≤ Y) (hS : S ^ 2 ≤ c * X * Y) :
    0 ≤ evalInt (pLinW a0 a1) w * X + evalInt (pLinW b0 b1) w * Y
      - 2 * evalInt (pLinW l0 l1) w * S := by
  have h := cone2_interp_nonneg (a0 := (a0 : ℝ)) (b0 := (b0 : ℝ)) (l0 := (l0 : ℝ))
    (a1 := (a1 : ℝ)) (b1 := (b1 : ℝ)) (l1 := (l1 : ℝ)) hc hw0 hw1
    (by exact_mod_cast ha0) (by exact_mod_cast hb0)
    (by linarith [show c * (l0 : ℝ) ^ 2 = c * (l0 : ℝ) * (l0 : ℝ) by ring])
    (by exact_mod_cast ha1) (by exact_mod_cast hb1)
    (by linarith [show c * (l1 : ℝ) ^ 2 = c * (l1 : ℝ) * (l1 : ℝ) by ring])
    hX hY hS
  refine h.trans_eq ?_
  simp only [pLinW, evalInt_cons, evalInt_nil, Int.cast_sub]
  ring

private lemma om_cone_bound {omOp a b l : Int}
    (h : 4 * omOp * l * l ≤ chaos4OmScale * a * b) :
    (4 * ((omOp : ℝ) / (chaos4OmScale : ℝ))) * (l : ℝ) * (l : ℝ) ≤ (a : ℝ) * (b : ℝ) := by
  have hR : 4 * (omOp : ℝ) * (l : ℝ) * (l : ℝ) ≤ (chaos4OmScale : ℝ) * (a : ℝ) * (b : ℝ) := by
    exact_mod_cast h
  have hpos : (0 : ℝ) < (chaos4OmScale : ℝ) := omScale_pos
  rw [show (4 * ((omOp : ℝ) / (chaos4OmScale : ℝ))) * (l : ℝ) * (l : ℝ)
    = (4 * (omOp : ℝ) * (l : ℝ) * (l : ℝ)) / (chaos4OmScale : ℝ) by ring]
  exact (div_le_iff₀ hpos).2 (by linarith)

private lemma vec4_mk_get0 {α : Type*} (x0 x1 x2 x3 : α) :
    (#v[x0, x1, x2, x3] : Vector α 4).get 0 = x0 := rfl

private lemma vec4_mk_get1 {α : Type*} (x0 x1 x2 x3 : α) :
    (#v[x0, x1, x2, x3] : Vector α 4).get 1 = x1 := rfl

private lemma vec4_mk_get2 {α : Type*} (x0 x1 x2 x3 : α) :
    (#v[x0, x1, x2, x3] : Vector α 4).get 2 = x2 := rfl

private lemma vec4_mk_get3 {α : Type*} (x0 x1 x2 x3 : α) :
    (#v[x0, x1, x2, x3] : Vector α 4).get 3 = x3 := rfl

private lemma add4_reassoc (a b c d e : ℝ) :
    (((a + b) + c) + d) + e = a + ((b + c) + (d + e)) := by ring

private def segmentConeSlackSum (r : Chaos4SOSRow) {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (m : ℕ) (w : ℝ) (x : Fin d → ℝ) : ℝ :=
  let S : ℝ := (chaos4ScalarScale : ℝ)
  let om : ℝ := (r.omegaOp : ℝ) / (chaos4OmScale : ℝ)
  let t1 := 1 + eval x (u1Poly F)
  let t2 := 1 + eval x (u2Poly F)
  let t3 := 1 + eval x (u3Poly F)
  let cB1 := (evalInt (pLinW (r.a1.getD m 0) (r.a1.getD (m + 1) 0)) w * t2
      + evalInt (pLinW (r.b1.getD m 0) (r.b1.getD (m + 1) 0)) w * t1 ^ 2
      - 2 * evalInt (pLinW (r.lB1.getD m 0) (r.lB1.getD (m + 1) 0)) w * s1Val F x) / S
  let cB2a := (evalInt (pLinW (r.a2a.getD m 0) (r.a2a.getD (m + 1) 0)) w * (t1 * t2)
      + evalInt (pLinW (r.b2a.getD m 0) (r.b2a.getD (m + 1) 0)) w * t3
      - 2 * evalInt (pLinW (r.lB2a.getD m 0) (r.lB2a.getD (m + 1) 0)) w * s2Val F x) / S
  let cB2b := (evalInt (pLinW (r.a2b.getD m 0) (r.a2b.getD (m + 1) 0)) w * (t2 * t3)
      + evalInt (pLinW (r.b2b.getD m 0) (r.b2b.getD (m + 1) 0)) w * t1
      - 2 * evalInt (pLinW (r.lB2b.getD m 0) (r.lB2b.getD (m + 1) 0)) w * s2Val F x) / S
  let cB3 := (evalInt (pLinW (r.a3.getD m 0) (r.a3.getD (m + 1) 0)) w * t1
      + evalInt (pLinW (r.b3.getD m 0) (r.b3.getD (m + 1) 0)) w * t3
      - 2 * evalInt (pLinW (r.lB3.getD m 0) (r.lB3.getD (m + 1) 0)) w * s3Val F x) / S
  let xi := (evalInt (pLinW (r.xiw3.getD m 0) (r.xiw3.getD (m + 1) 0)) w / S)
      * (4 * om * t3 - eval x (gam (u3Poly F) (u3Poly F)))
  let st :=
      (evalInt (pLinW ((r.stk.getD 0 []).getD m 0) ((r.stk.getD 0 []).getD (m + 1) 0)) w / S) * t1
    + (evalInt (pLinW ((r.stk.getD 1 []).getD m 0) ((r.stk.getD 1 []).getD (m + 1) 0)) w / S) * t2
    + (evalInt (pLinW ((r.stk.getD 2 []).getD m 0) ((r.stk.getD 2 []).getD (m + 1) 0)) w / S) * t3
    + (evalInt (pLinW ((r.stij.getD 0 []).getD m 0) ((r.stij.getD 0 []).getD (m + 1) 0)) w / S)
        * (t1 * t2)
    + (evalInt (pLinW ((r.stij.getD 1 []).getD m 0) ((r.stij.getD 1 []).getD (m + 1) 0)) w / S)
        * (t1 * t3)
    + (evalInt (pLinW ((r.stij.getD 2 []).getD m 0) ((r.stij.getD 2 []).getD (m + 1) 0)) w / S)
        * (t2 * t3)
    + (evalInt (pLinW ((r.stu22.getD 0 []).getD m 0) ((r.stu22.getD 0 []).getD (m + 1) 0)) w / S)
        * (t1 * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu22.getD 1 []).getD m 0) ((r.stu22.getD 1 []).getD (m + 1) 0)) w / S)
        * (t2 * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu22.getD 2 []).getD m 0) ((r.stu22.getD 2 []).getD (m + 1) 0)) w / S)
        * (t3 * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 0 []).getD m 0) ((r.stu32.getD 0 []).getD (m + 1) 0)) w / S)
        * (t1 * (eval x (u3Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 1 []).getD m 0) ((r.stu32.getD 1 []).getD (m + 1) 0)) w / S)
        * (t2 * (eval x (u3Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 2 []).getD m 0) ((r.stu32.getD 2 []).getD (m + 1) 0)) w / S)
        * (t3 * (eval x (u3Poly F)) ^ 2)
  ((cB1 + cB2a) + (cB2b + cB3)) + (xi + st)

private lemma segment_cones_slacks_nonneg {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hshape : checkShapeOK r = true) (hscal : checkScalarsAndKnotsOK r = true)
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hsHi : sParam F ≤ (r.sHi : ℝ))
    {m : ℕ} (hm : m < r.knots.length - 1) {w : ℝ} (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (x : Fin d → ℝ) :
    0 < r.mw.getD 0 0 ∧ 0 < r.qu24 ∧ 0 < r.qu34 ∧ 0 ≤ segmentConeSlackSum r F m w x := by
  set K := r.knots.length - 1
  simp only [checkShapeOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hshape
  rcases hshape with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    hxiw3_len⟩, ha1_len⟩, hb1_len⟩, _⟩, ha2a_len⟩, hb2a_len⟩, _⟩,
    ha2b_len⟩, hb2b_len⟩, _⟩, ha3_len⟩, hb3_len⟩, _⟩,
    hstk_len⟩, hstk_all⟩, hstij_len⟩, hstij_all⟩, hstu22_len⟩, hstu22_all⟩,
    hstu32_len⟩, hstu32_all⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩
  simp only [checkScalarsAndKnotsOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hscal
  rcases hscal with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, hom_nn⟩, hom_sqQ⟩,
    hqu24_pos⟩, hqu34_pos⟩, _⟩, _⟩, _⟩, _⟩, hmw0_pos⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, hknot_cones⟩, _⟩
  set om : ℝ := (r.omegaOp : ℝ) / (chaos4OmScale : ℝ)
  have hom : 0 ≤ om := div_nonneg (by exact_mod_cast hom_nn) omScale_pos.le
  have hom_sq : a1Param F / 32 ≤ om ^ 2 := by
    have ha1_le := a1Param_le_min hF hunit hsHi
    have hq_cast : (min (32 : ℝ) ((4 / 9 : ℝ) * (r.sHi : ℝ))) / 32 ≤ om ^ 2 := by
      have h1 : ((min (32 : ℚ) ((4 / 9 : ℚ) * r.sHi) / 32 : ℚ) : ℝ)
          ≤ (((r.omegaOp : ℚ) / (chaos4OmScale : ℚ))
              * ((r.omegaOp : ℚ) / (chaos4OmScale : ℚ)) : ℚ) := by
        exact_mod_cast hom_sqQ
      push_cast [Rat.cast_min] at h1
      rw [sq]
      exact h1
    linarith
  have hkm0 := hknot_cones m (List.mem_range.2 (Nat.lt_succ_of_lt hm))
  have hkm1 := hknot_cones (m + 1) (List.mem_range.2 (Nat.succ_lt_succ hm))
  have hget0 : ∀ (L : List Int), L.length = K + 1 →
      L.getD m (-1) = L.getD m 0 ∧ L.getD (m + 1) (-1) = L.getD (m + 1) 0 := fun L hL ↦
    ⟨getD_eq_of_lt L (hL.symm ▸ Nat.lt_succ_of_lt hm) (-1) 0,
     getD_eq_of_lt L (hL.symm ▸ Nat.succ_lt_succ hm) (-1) 0⟩
  rw [(hget0 r.xiw3 hxiw3_len).1, (hget0 r.a1 ha1_len).1, (hget0 r.b1 hb1_len).1,
    (hget0 r.a2a ha2a_len).1, (hget0 r.b2a hb2a_len).1,
    (hget0 r.a2b ha2b_len).1, (hget0 r.b2b hb2b_len).1,
    (hget0 r.a3 ha3_len).1, (hget0 r.b3 hb3_len).1] at hkm0
  rw [(hget0 r.xiw3 hxiw3_len).2, (hget0 r.a1 ha1_len).2, (hget0 r.b1 hb1_len).2,
    (hget0 r.a2a ha2a_len).2, (hget0 r.b2a hb2a_len).2,
    (hget0 r.a2b ha2b_len).2, (hget0 r.b2b hb2b_len).2,
    (hget0 r.a3 ha3_len).2, (hget0 r.b3 hb3_len).2] at hkm1
  rcases hkm0 with ⟨⟨hxi0, hslk0⟩, ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨ha1_0, hb1_0⟩, hl1_0⟩,
    ha2a_0⟩, hb2a_0⟩, hl2a_0⟩, ha2b_0⟩, hb2b_0⟩, hl2b_0⟩, ha3_0⟩, hb3_0⟩, hl3_0⟩⟩
  rcases hkm1 with ⟨⟨hxi1, hslk1⟩, ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨ha1_1, hb1_1⟩, hl1_1⟩,
    ha2a_1⟩, hb2a_1⟩, hl2a_1⟩, ha2b_1⟩, hb2b_1⟩, hl2b_1⟩, ha3_1⟩, hb3_1⟩, hl3_1⟩⟩
  obtain ⟨htau1_nn, htau2_nn, htau3_nn⟩ := tau_eval_nonneg F x
  have hcB1 := div_nonneg (cone2_int_interp_nonneg
    (r.a1.getD m 0) (r.b1.getD m 0) (r.lB1.getD m 0)
    (r.a1.getD (m + 1) 0) (r.b1.getD (m + 1) 0) (r.lB1.getD (m + 1) 0)
    (c := 12) (w := w) (X := eval x (tau2 F)) (Y := (eval x (tau1 F)) ^ 2) (S := s1Val F x)
    (by norm_num) hw0 hw1 ha1_0 hb1_0 (by exact_mod_cast hl1_0)
    ha1_1 hb1_1 (by exact_mod_cast hl1_1)
    htau2_nn (sq_nonneg _) (by linarith [s1Val_sq_le F x])) scalarScale_pos.le
  have hcB2a := div_nonneg (cone2_int_interp_nonneg
    (r.a2a.getD m 0) (r.b2a.getD m 0) (r.lB2a.getD m 0)
    (r.a2a.getD (m + 1) 0) (r.b2a.getD (m + 1) 0) (r.lB2a.getD (m + 1) 0)
    (c := 8) (w := w) (X := eval x (tau1 F) * eval x (tau2 F)) (Y := eval x (tau3 F))
    (S := s2Val F x)
    (by norm_num) hw0 hw1 ha2a_0 hb2a_0 (by exact_mod_cast hl2a_0)
    ha2a_1 hb2a_1 (by exact_mod_cast hl2a_1)
    (mul_nonneg htau1_nn htau2_nn) htau3_nn (by linarith [s2Val_sq_le F x])) scalarScale_pos.le
  have hcB2b := div_nonneg (cone2_int_interp_nonneg
    (r.a2b.getD m 0) (r.b2b.getD m 0) (r.lB2b.getD m 0)
    (r.a2b.getD (m + 1) 0) (r.b2b.getD (m + 1) 0) (r.lB2b.getD (m + 1) 0)
    (c := 8) (w := w) (X := eval x (tau2 F) * eval x (tau3 F)) (Y := eval x (tau1 F))
    (S := s2Val F x)
    (by norm_num) hw0 hw1 ha2b_0 hb2b_0 (by exact_mod_cast hl2b_0)
    ha2b_1 hb2b_1 (by exact_mod_cast hl2b_1)
    (mul_nonneg htau2_nn htau3_nn) htau1_nn
    (by have hs2 := s2Val_sq_le F x
        have : 8 * eval x (tau1 F) * eval x (tau2 F) * eval x (tau3 F)
            = 8 * (eval x (tau2 F) * eval x (tau3 F)) * eval x (tau1 F) := by ring
        linarith)) scalarScale_pos.le
  have hcB3 := div_nonneg (cone2_int_interp_nonneg
    (r.a3.getD m 0) (r.b3.getD m 0) (r.lB3.getD m 0)
    (r.a3.getD (m + 1) 0) (r.b3.getD (m + 1) 0) (r.lB3.getD (m + 1) 0)
    (c := 4 * om) (w := w) (X := eval x (tau1 F)) (Y := eval x (tau3 F)) (S := s3Val F x)
    (mul_nonneg (by norm_num) hom) hw0 hw1 ha3_0 hb3_0 (om_cone_bound hl3_0)
    ha3_1 hb3_1 (om_cone_bound hl3_1)
    htau1_nn htau3_nn (s3Val_sq_le hF hom hom_sq x)) scalarScale_pos.le
  have hxi_nn : 0 ≤ (evalInt (pLinW (r.xiw3.getD m 0) (r.xiw3.getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ))
      * (4 * om * eval x (tau3 F) - eval x (gam (u3Poly F) (u3Poly F))) :=
    mul_nonneg (div_nonneg (lin_interp_nonneg hxi0 hxi1 hw0 hw1) scalarScale_pos.le)
      (sub_nonneg.2 (w33_eval_le hF hom hom_sq x))
  have hslk_j : ∀ (L : List (List Int)) (hL : L.length = 3)
      (hall : ∀ a ∈ L, a.length = K + 1) (j : ℕ), j < 3 →
      (∀ idx < 3, 0 ≤ (L.getD idx []).getD m (-1) ∧ 0 ≤ (L.getD idx []).getD (m + 1) (-1)) →
      0 ≤ evalInt (pLinW ((L.getD j []).getD m 0) ((L.getD j []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ) := by
    intro L hL hall j hj hboth
    have hlenj := sub3_len hL hall hj
    have hb := hboth j hj
    rw [(hget0 (L.getD j []) hlenj).1] at hb
    rw [(hget0 (L.getD j []) hlenj).2] at hb
    exact div_nonneg (lin_interp_nonneg hb.1 hb.2 hw0 hw1) scalarScale_pos.le
  have hall_stk : ∀ j < 3, 0 ≤ (r.stk.getD j []).getD m (-1)
      ∧ 0 ≤ (r.stk.getD j []).getD (m + 1) (-1) := fun j hj ↦
    ⟨(hslk0 j (List.mem_range.2 hj)).1.1.1, (hslk1 j (List.mem_range.2 hj)).1.1.1⟩
  have hall_stij : ∀ j < 3, 0 ≤ (r.stij.getD j []).getD m (-1)
      ∧ 0 ≤ (r.stij.getD j []).getD (m + 1) (-1) := fun j hj ↦
    ⟨(hslk0 j (List.mem_range.2 hj)).1.1.2, (hslk1 j (List.mem_range.2 hj)).1.1.2⟩
  have hall_stu2 : ∀ j < 3, 0 ≤ (r.stu22.getD j []).getD m (-1)
      ∧ 0 ≤ (r.stu22.getD j []).getD (m + 1) (-1) := fun j hj ↦
    ⟨(hslk0 j (List.mem_range.2 hj)).1.2, (hslk1 j (List.mem_range.2 hj)).1.2⟩
  have hall_stu3 : ∀ j < 3, 0 ≤ (r.stu32.getD j []).getD m (-1)
      ∧ 0 ≤ (r.stu32.getD j []).getD (m + 1) (-1) := fun j hj ↦
    ⟨(hslk0 j (List.mem_range.2 hj)).2, (hslk1 j (List.mem_range.2 hj)).2⟩
  have hst_sum_nn : 0 ≤
      (evalInt (pLinW ((r.stk.getD 0 []).getD m 0) ((r.stk.getD 0 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * eval x (tau1 F)
    + (evalInt (pLinW ((r.stk.getD 1 []).getD m 0) ((r.stk.getD 1 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * eval x (tau2 F)
    + (evalInt (pLinW ((r.stk.getD 2 []).getD m 0) ((r.stk.getD 2 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * eval x (tau3 F)
    + (evalInt (pLinW ((r.stij.getD 0 []).getD m 0) ((r.stij.getD 0 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau1 F) * eval x (tau2 F))
    + (evalInt (pLinW ((r.stij.getD 1 []).getD m 0) ((r.stij.getD 1 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau1 F) * eval x (tau3 F))
    + (evalInt (pLinW ((r.stij.getD 2 []).getD m 0) ((r.stij.getD 2 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau2 F) * eval x (tau3 F))
    + (evalInt (pLinW ((r.stu22.getD 0 []).getD m 0) ((r.stu22.getD 0 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau1 F) * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu22.getD 1 []).getD m 0) ((r.stu22.getD 1 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau2 F) * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu22.getD 2 []).getD m 0) ((r.stu22.getD 2 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau3 F) * (eval x (u2Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 0 []).getD m 0) ((r.stu32.getD 0 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau1 F) * (eval x (u3Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 1 []).getD m 0) ((r.stu32.getD 1 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau2 F) * (eval x (u3Poly F)) ^ 2)
    + (evalInt (pLinW ((r.stu32.getD 2 []).getD m 0) ((r.stu32.getD 2 []).getD (m + 1) 0)) w
        / (chaos4ScalarScale : ℝ)) * (eval x (tau3 F) * (eval x (u3Poly F)) ^ 2) := by
    have k0 := hslk_j r.stk hstk_len hstk_all 0 (by decide) hall_stk
    have k1 := hslk_j r.stk hstk_len hstk_all 1 (by decide) hall_stk
    have k2 := hslk_j r.stk hstk_len hstk_all 2 (by decide) hall_stk
    have ij0 := hslk_j r.stij hstij_len hstij_all 0 (by decide) hall_stij
    have ij1 := hslk_j r.stij hstij_len hstij_all 1 (by decide) hall_stij
    have ij2 := hslk_j r.stij hstij_len hstij_all 2 (by decide) hall_stij
    have u20 := hslk_j r.stu22 hstu22_len hstu22_all 0 (by decide) hall_stu2
    have u21 := hslk_j r.stu22 hstu22_len hstu22_all 1 (by decide) hall_stu2
    have u22 := hslk_j r.stu22 hstu22_len hstu22_all 2 (by decide) hall_stu2
    have u30 := hslk_j r.stu32 hstu32_len hstu32_all 0 (by decide) hall_stu3
    have u31 := hslk_j r.stu32 hstu32_len hstu32_all 1 (by decide) hall_stu3
    have u32 := hslk_j r.stu32 hstu32_len hstu32_all 2 (by decide) hall_stu3
    exact add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg (add_nonneg
      (add_nonneg (add_nonneg (add_nonneg (add_nonneg
        (mul_nonneg k0 htau1_nn) (mul_nonneg k1 htau2_nn)) (mul_nonneg k2 htau3_nn))
        (mul_nonneg ij0 (mul_nonneg htau1_nn htau2_nn)))
        (mul_nonneg ij1 (mul_nonneg htau1_nn htau3_nn)))
        (mul_nonneg ij2 (mul_nonneg htau2_nn htau3_nn)))
        (mul_nonneg u20 (mul_nonneg htau1_nn (sq_nonneg _))))
        (mul_nonneg u21 (mul_nonneg htau2_nn (sq_nonneg _))))
        (mul_nonneg u22 (mul_nonneg htau3_nn (sq_nonneg _))))
        (mul_nonneg u30 (mul_nonneg htau1_nn (sq_nonneg _))))
        (mul_nonneg u31 (mul_nonneg htau2_nn (sq_nonneg _))))
        (mul_nonneg u32 (mul_nonneg htau3_nn (sq_nonneg _)))
  have htau1_u : eval x (tau1 F) = 1 + eval x (u1Poly F) := by
    unfold u1Poly; simp only [map_sub, map_one]; ring
  have htau2_u : eval x (tau2 F) = 1 + eval x (u2Poly F) := by
    unfold u2Poly; simp only [map_sub, map_one]; ring
  have htau3_u : eval x (tau3 F) = 1 + eval x (u3Poly F) := by
    unfold u3Poly; simp only [map_sub, map_one]; ring
  simp only [htau1_u, htau2_u, htau3_u] at hcB1 hcB2a hcB2b hcB3 hxi_nn hst_sum_nn
  refine ⟨hmw0_pos, hqu24_pos, hqu34_pos, ?_⟩
  unfold segmentConeSlackSum
  exact add_nonneg (add_nonneg (add_nonneg hcB1 hcB2a) (add_nonneg hcB2b hcB3))
    (add_nonneg hxi_nn hst_sum_nn)

private def segmentPieceBrackets (r : Chaos4SOSRow) {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (K : ℕ) (g0_120 gk0 gk1 gk2 hk0 hk1 hk2 g82_40 g83_40 h92_2400 h93_2400 : List Int)
    (m : ℕ) (rx : ℝ) (x : Fin d → ℝ) : ℝ :=
  let ph0 := r.phik.getD 0 []; let ph1 := r.phik.getD 1 []; let ph2 := r.phik.getD 2 []
  let ps0 := r.psik.getD 0 []; let ps1 := r.psik.getD 1 []; let ps2 := r.psik.getD 2 []
  let t1 := eval x (tau1 F)
  ((4 * t1 * phi0Piece r.knots K r.phi0 r.phi0B2 m rx
      - 4 * rx * g0Piece r.knots K r.phi0 r.phi0B2 g0_120 m rx) * eval x 1
    + sgnR (eval x F) * eval x (gam F 1) * g0Piece r.knots K r.phi0 r.phi0B2 g0_120 m rx)
  + ((4 * t1 * linPiece r.knots K ph0 m rx
      - 4 * rx * quadPrimPiece r.knots K ph0 gk0 m rx) * eval x (u1Poly F)
    + sgnR (eval x F) * eval x (gam F (u1Poly F)) * quadPrimPiece r.knots K ph0 gk0 m rx)
  + ((4 * t1 * linPiece r.knots K ph1 m rx
      - 4 * rx * quadPrimPiece r.knots K ph1 gk1 m rx) * eval x (u2Poly F)
    + sgnR (eval x F) * eval x (gam F (u2Poly F)) * quadPrimPiece r.knots K ph1 gk1 m rx)
  + ((4 * t1 * linPiece r.knots K ph2 m rx
      - 4 * rx * quadPrimPiece r.knots K ph2 gk2 m rx) * eval x (u3Poly F)
    + sgnR (eval x F) * eval x (gam F (u3Poly F)) * quadPrimPiece r.knots K ph2 gk2 m rx)
  + (sgnR (eval x F) * eval x (gam F (u1Poly F)) * linPiece r.knots K ps0 m rx
    + eval x (ouL (u1Poly F)) * quadPrimPiece r.knots K ps0 hk0 m rx)
  + (sgnR (eval x F) * eval x (gam F (u2Poly F)) * linPiece r.knots K ps1 m rx
    + eval x (ouL (u2Poly F)) * quadPrimPiece r.knots K ps1 hk1 m rx)
  + (sgnR (eval x F) * eval x (gam F (u3Poly F)) * linPiece r.knots K ps2 m rx
    + eval x (ouL (u3Poly F)) * quadPrimPiece r.knots K ps2 hk2 m rx)
  + ((4 * t1 * linPiece r.knots K r.phi82 m rx
      - 4 * rx * quadPrimPiece r.knots K r.phi82 g82_40 m rx) * (eval x (u2Poly F)) ^ 2
    - eval x (ouL (u2Poly F ^ 2)) * cubH9Piece r.knots K r.phi82 g82_40 h92_2400 m rx)
  + ((4 * t1 * linPiece r.knots K r.phi83 m rx
      - 4 * rx * quadPrimPiece r.knots K r.phi83 g83_40 m rx) * (eval x (u3Poly F)) ^ 2
    - eval x (ouL (u3Poly F ^ 2)) * cubH9Piece r.knots K r.phi83 g83_40 h93_2400 m rx)

private lemma pointwise_segment_pieces_le (r : Chaos4SOSRow) {d : ℕ}
    (F : MvPolynomial (Fin d) ℝ) (K : ℕ)
    (g0_120 gk0 gk1 gk2 hk0 hk1 hk2 g82_40 g83_40 h92_2400 h93_2400 : List Int)
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hmw0_pos : 0 < r.mw.getD 0 0) (hqu24_pos : 0 < r.qu24) (hqu34_pos : 0 < r.qu34)
    (m : ℕ) (hm : m < K) (dm : Int)
    (hdm : (r.knots.getD (m + 1) 0 : Int) - (r.knots.getD m 0 : Int) = dm)
    (rx w : ℝ) (hw0 : 0 ≤ w) (hw1 : w ≤ 1)
    (hw_eq : (rx - knotR r.knots m) / (knotR r.knots (m + 1) - knotR r.knots m) = w)
    (hrx_w : rx = ((r.knots.getD m 0 : ℝ) + (dm : ℝ) * w) / 20)
    (x : Fin d → ℝ) (hrx2 : rx ^ 2 = (eval x F) ^ 2)
    (hseg : checkSegmentOK r g0_120 #v[gk0, gk1, gk2] #v[hk0, hk1, hk2]
      g82_40 g83_40 h92_2400 h93_2400 m = true)
    (hc_sum : 0 ≤ segmentConeSlackSum r F m w x) :
    0 ≤ eval x (basePoly r F)
      - segmentPieceBrackets r F K g0_120 gk0 gk1 gk2 hk0 hk1 hk2
          g82_40 g83_40 h92_2400 h93_2400 m rx x - rx := by
  dsimp only [checkSegmentOK] at hseg
  simp only [Bool.and_eq_true,
    show (#v[gk0, gk1, gk2] : Vector (List Int) 3).get 0 = gk0 from rfl,
    show (#v[gk0, gk1, gk2] : Vector (List Int) 3).get 1 = gk1 from rfl,
    show (#v[gk0, gk1, gk2] : Vector (List Int) 3).get 2 = gk2 from rfl,
    show (#v[hk0, hk1, hk2] : Vector (List Int) 3).get 0 = hk0 from rfl,
    show (#v[hk0, hk1, hk2] : Vector (List Int) 3).get 1 = hk1 from rfl,
    show (#v[hk0, hk1, hk2] : Vector (List Int) 3).get 2 = hk2 from rfl,
    hdm] at hseg
  rcases hseg with ⟨⟨⟨⟨⟨⟨hmA2, hmA3⟩, hmA4⟩, hq11⟩, hmQ2⟩, hmQ3⟩, hmQ4⟩
  set ph0 := r.phik.getD 0 []; set ph1 := r.phik.getD 1 []; set ph2 := r.phik.getD 2 []
  set ps0 := r.psik.getD 0 []; set ps1 := r.psik.getD 1 []; set ps2 := r.psik.getD 2 []
  set gkW0 : List Int := [gk0.getD m 0, 2 * dm * ph0.getD m 0,
    dm * (ph0.getD (m + 1) 0 - ph0.getD m 0)]
  set gkW1 : List Int := [gk1.getD m 0, 2 * dm * ph1.getD m 0,
    dm * (ph1.getD (m + 1) 0 - ph1.getD m 0)]
  set gkW2 : List Int := [gk2.getD m 0, 2 * dm * ph2.getD m 0,
    dm * (ph2.getD (m + 1) 0 - ph2.getD m 0)]
  set h92W : List Int := [h92_2400.getD m 0, 3 * dm * g82_40.getD m 0,
    3 * dm * dm * r.phi82.getD m 0, dm * dm * (r.phi82.getD (m + 1) 0 - r.phi82.getD m 0)]
  set h93W : List Int := [h93_2400.getD m 0, 3 * dm * g83_40.getD m 0,
    3 * dm * dm * r.phi83.getD m 0, dm * dm * (r.phi83.getD (m + 1) 0 - r.phi83.getD m 0)]
  set lr0 := pSub (pAdd gkW0 (pScale 40 (pLinW (ps0.getD m 0) (ps0.getD (m + 1) 0))))
    (pScale 40 (pLinW (r.lB1.getD m 0) (r.lB1.getD (m + 1) 0)))
  set lr1 := pSub (pAdd gkW1 (pScale 40 (pLinW (ps1.getD m 0) (ps1.getD (m + 1) 0))))
    (pScale 40 (pAdd (pLinW (r.lB2a.getD m 0) (r.lB2a.getD (m + 1) 0))
                     (pLinW (r.lB2b.getD m 0) (r.lB2b.getD (m + 1) 0))))
  set lr2 := pSub (pAdd gkW2 (pScale 40 (pLinW (ps2.getD m 0) (ps2.getD (m + 1) 0))))
    (pScale 40 (pLinW (r.lB3.getD m 0) (r.lB3.getD (m + 1) 0)))
  set a00 := pScale 1200 (r.t0W.getD m [])
  set a01 := pScale (-15) lr0
  set a02 := pScale (-15) lr1
  set a03 := pScale (-15) lr2
  set a11 : List Int := [1200 * r.mw.getD 0 0]
  set a12 : List Int := [1200 * r.mw.getD 1 0]
  set a13 : List Int := [1200 * r.mw.getD 3 0]
  set a22 := pAdd [1200 * r.mw.getD 2 0] h92W
  set a23 : List Int := [1200 * r.mw.getD 4 0]
  set a33 := pAdd [1200 * r.mw.getD 5 0]
    (pAdd h93W (pScale 1200 (pLinW (r.xiw3.getD m 0) (r.xiw3.getD (m + 1) 0))))
  have ha11_pos : 0 < evalInt a11 w := by
    simp only [a11, evalInt_cons, evalInt_nil, mul_zero, add_zero, Int.cast_mul, Int.cast_ofNat]
    have : (0 : ℝ) < (r.mw.getD 0 0 : ℝ) := by exact_mod_cast hmw0_pos
    linarith
  have hmA2_pos : 0 < evalInt a11 w * evalInt a22 w - evalInt a12 w ^ 2 := by
    have h := unitSegStrictOK_sound hmA2 hw0 hw1
    rwa [evalInt_sub, evalInt_mul, evalInt_mul, ← sq] at h
  have hmA3_pos : 0 < symDet3 (evalInt a11 w) (evalInt a12 w) (evalInt a13 w)
      (evalInt a22 w) (evalInt a23 w) (evalInt a33 w) := by
    have h := unitSegStrictOK_sound hmA3 hw0 hw1
    rwa [evalInt_eq_symDet3] at h
  have hmA4_nn : 0 ≤ symDet4 (evalInt a00 w) (evalInt a01 w) (evalInt a02 w) (evalInt a03 w)
      (evalInt a11 w) (evalInt a12 w) (evalInt a13 w)
      (evalInt a22 w) (evalInt a23 w) (evalInt a33 w) := by
    have h := (unitSegStrictOK_sound hmA4 hw0 hw1).le
    rwa [evalInt_eq_symDet4] at h
  have hgramA := div_nonneg (gram4_eval_nonneg F x ha11_pos hmA2_pos hmA3_pos hmA4_nn)
    (mul_pos (by norm_num : (0 : ℝ) < 1200) scalarScale_pos).le
  have hQ_nn := div_nonneg (schur4From6_quad_nonneg _ _ _
    (z0 := 1) (z1 := eval x (u1Poly F)) (z2 := eval x (u2Poly F)) (z3 := eval x (u3Poly F))
    (z4 := (eval x (u2Poly F)) ^ 2) (z5 := (eval x (u3Poly F)) ^ 2)
    hqu24_pos hqu34_pos
    (unitSegStrictOK_sound hq11 hw0 hw1)
    (unitSegStrictOK_sound hmQ2 hw0 hw1)
    (unitSegStrictOK_sound hmQ3 hw0 hw1)
    (unitSegStrictOK_sound hmQ4 hw0 hw1).le)
    (mul_pos mq_pos scalarScale_pos).le
  have hrx4 : rx ^ 4 = (eval x F) ^ 4 := by
    rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hrx2, ← pow_mul]
  have hrx6 : rx ^ 6 = (eval x F) ^ 6 := by
    rw [show (6 : ℕ) = 2 * 3 from rfl, pow_mul, hrx2, ← pow_mul]
  have htau1_u : eval x (tau1 F) = 1 + eval x (u1Poly F) := by
    unfold u1Poly; simp only [map_sub, map_one]; ring
  have hs1_eq : sgnR (eval x F) * eval x (gam F (u1Poly F)) = 2 * s1Val F x := by
    unfold s1Val; ring
  have hs2_eq : sgnR (eval x F) * eval x (gam F (u2Poly F)) = 2 * s2Val F x := by
    unfold s2Val; ring
  have hs3_eq : sgnR (eval x F) * eval x (gam F (u3Poly F)) = 2 * s3Val F x := by
    unfold s3Val; ring
  have hou1 : eval x (ouL (u1Poly F)) = -6 * (eval x (u1Poly F) - eval x (u2Poly F)) := by
    rw [ouL_u1Poly hF]; simp only [map_neg, map_mul, map_sub, map_ofNat]; ring
  have hou2 : eval x (ouL (u2Poly F)) = -4 * (eval x (u2Poly F) - eval x (u3Poly F)) := by
    rw [ouL_u2Poly hF]; simp only [map_neg, map_mul, map_sub, map_ofNat]; ring
  have hou3 : eval x (ouL (u3Poly F)) = -2 * eval x (u3Poly F) := by
    rw [ouL_u3Poly hF hunit]; simp only [map_neg, map_mul, map_ofNat]; ring
  have hou22 := eval_ouL_u2_sq hF x
  have hou33 := eval_ouL_u3_sq hF hunit x
  have hgamF1 : eval x (gam F 1) = 0 := by
    rw [show (1 : MvPolynomial (Fin d) ℝ) = C 1 from rfl, gam_C_right, map_zero]
  simp only [evalPMat4_addSymPM, evalPMat4_addTProdPM, evalPMat4_zero, pCoord, tCoord,
    Fin.isValue, Fin.reduceEq, ↓reduceIte, vec4_mk_get0, vec4_mk_get1, vec4_mk_get2, vec4_mk_get3,
    evalInt_scale, evalInt_sub, evalInt_add, evalInt_mul, add4_reassoc] at hQ_nn
  simp only [a00, a01, a02, a03, a11, a12, a13, a22, a23, a33, lr0, lr1, lr2,
    gkW0, gkW1, gkW2, h92W, h93W, evalInt_scale, evalInt_sub, evalInt_add, htau1_u] at hgramA
  unfold segmentConeSlackSum at hc_sum
  simp only [add4_reassoc] at hc_sum
  unfold basePoly segmentPieceBrackets
  simp only [g0Piece, phi0Piece, quadPrimPiece, linPiece, cubH9Piece, hm, ↓reduceIte, hw_eq, hdm,
    map_add, map_mul, map_pow, eval_C, map_one, hgamF1, hs1_eq, hs2_eq, hs3_eq,
    hou1, hou2, hou3, hou22, hou33, htau1_u, ← hrx2, ← hrx4, ← hrx6, add4_reassoc]
  rw [hrx_w]
  dsimp only [gkW0, gkW1, gkW2, h92W, h93W, ph0, ph1, ph2, ps0, ps1, ps2] at hQ_nn hgramA
  refine (add_nonneg (add_nonneg hgramA hQ_nn) hc_sum).trans_eq ?_
  simp only [evalInt_cons, evalInt_nil, pLinW, chaos4MQ, chaos4ScalarScale, chaos4OmScale,
    Int.cast_sub, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_ofNat, Int.cast_natCast]
  ring

private lemma pointwise_segment_le {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hshape : checkShapeOK r = true) (hscal : checkScalarsAndKnotsOK r = true)
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) (hsHi : sParam F ≤ (r.sHi : ℝ))
    {m : ℕ} (hm : m < r.knots.length - 1)
    (hseg : checkSegmentOK r
      (g0Knots120 r.knots r.phi0 r.phi0B2 (r.knots.length - 1))
      #v[gLinKnots40 r.knots (r.phik.getD 0 []) (r.knots.length - 1),
         gLinKnots40 r.knots (r.phik.getD 1 []) (r.knots.length - 1),
         gLinKnots40 r.knots (r.phik.getD 2 []) (r.knots.length - 1)]
      #v[hLinKnots40 r.knots (r.psik.getD 0 []) (r.knots.length - 1),
         hLinKnots40 r.knots (r.psik.getD 1 []) (r.knots.length - 1),
         hLinKnots40 r.knots (r.psik.getD 2 []) (r.knots.length - 1)]
      (gLinKnots40 r.knots r.phi82 (r.knots.length - 1))
      (gLinKnots40 r.knots r.phi83 (r.knots.length - 1))
      (h9Knots2400 r.knots r.phi82 (gLinKnots40 r.knots r.phi82 (r.knots.length - 1))
        (r.knots.length - 1))
      (h9Knots2400 r.knots r.phi83 (gLinKnots40 r.knots r.phi83 (r.knots.length - 1))
        (r.knots.length - 1)) m = true)
    (x : Fin d → ℝ)
    (hlo : knotR r.knots m ≤ |eval x F|) (hhi : |eval x F| ≤ knotR r.knots (m + 1)) :
    |eval x F| ≤ eval x (basePoly r F) + totalBrackets r F x := by
  set K := r.knots.length - 1
  have hshape0 := hshape
  have hscal0 := hscal
  simp only [checkShapeOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hshape
  rcases hshape with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_,
    _⟩, _⟩, hknots_all⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    hphik_len⟩, hphik_all⟩, hpsik_len⟩, hpsik_all⟩, hphi82_len⟩, hphi83_len⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩
  have hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0 :=
    fun k hk ↦ hknots_all k (List.mem_range.2 hk)
  simp only [checkScalarsAndKnotsOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hscal
  rcases hscal with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    hph0K⟩, hph1K⟩, hph2K⟩, _⟩, hps0K⟩, _⟩, hps1K⟩, _⟩, hps2K⟩,
    hphi82K⟩, hphi83K⟩, hgk0K⟩, hgk1K⟩, hgk2K⟩, hg82K⟩, hg83K⟩, _⟩, _⟩
  set ph0 := r.phik.getD 0 []; set ph1 := r.phik.getD 1 []; set ph2 := r.phik.getD 2 []
  set ps0 := r.psik.getD 0 []; set ps1 := r.psik.getD 1 []; set ps2 := r.psik.getD 2 []
  have hph0K' : ph0.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hphik_len hphik_all (by decide)) hph0K
  have hph1K' : ph1.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hphik_len hphik_all (by decide)) hph1K
  have hph2K' : ph2.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hphik_len hphik_all (by decide)) hph2K
  have hps0K' : ps0.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hpsik_len hpsik_all (by decide)) hps0K
  have hps1K' : ps1.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hpsik_len hpsik_all (by decide)) hps1K
  have hps2K' : ps2.getD K 0 = 0 :=
    getD_K_zero_of_one (sub3_len hpsik_len hpsik_all (by decide)) hps2K
  have hphi82K' : r.phi82.getD K 0 = 0 := getD_K_zero_of_one hphi82_len hphi82K
  have hphi83K' : r.phi83.getD K 0 = 0 := getD_K_zero_of_one hphi83_len hphi83K
  have hgk0K' : (gLinKnots40 r.knots ph0 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph0 K) hgk0K
  have hgk1K' : (gLinKnots40 r.knots ph1 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph1 K) hgk1K
  have hgk2K' : (gLinKnots40 r.knots ph2 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph2 K) hgk2K
  have hg82K' : (gLinKnots40 r.knots r.phi82 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi82 K) hg82K
  have hg83K' : (gLinKnots40 r.knots r.phi83 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi83 K) hg83K
  set rx := |eval x F|
  have hm_lt_pos : knotR r.knots m < knotR r.knots (m + 1) := by
    unfold knotR
    have : (r.knots.getD m 0 : ℝ) < (r.knots.getD (m + 1) 0 : ℝ) := by exact_mod_cast hknots m hm
    linarith
  set hstep_m := knotR r.knots (m + 1) - knotR r.knots m
  have hh_pos : 0 < hstep_m := sub_pos.2 hm_lt_pos
  set w := (rx - knotR r.knots m) / hstep_m
  have hw0 : 0 ≤ w := div_nonneg (sub_nonneg.2 hlo) hh_pos.le
  have hw1 : w ≤ 1 := (div_le_one hh_pos).2 (sub_le_sub_right hhi _)
  set dm : Int := (r.knots.getD (m + 1) 0 : Int) - (r.knots.getD m 0 : Int)
  have hrx_w : rx = ((r.knots.getD m 0 : ℝ) + (dm : ℝ) * w) / 20 := by
    have hh_eq : hstep_m = (dm : ℝ) / 20 := knotR_sub r.knots m
    have hdm_ne : (dm : ℝ) ≠ 0 := by
      have hpos : (0 : Int) < dm := Int.sub_pos.2 (Int.ofNat_lt.2 (hknots m hm))
      exact_mod_cast hpos.ne'
    simp only [w, hh_eq, knotR]
    field_simp [hdm_ne]
    ring
  obtain ⟨_, _, hseg0, _, _, _⟩ := g0Spline_spec r.knots K r.phi0 r.phi0B2 hknots
  obtain ⟨_, _, _, hsegk0, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph0 hk) hgk0K' hph0K'
  obtain ⟨_, _, _, hsegk1, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph1 hk) hgk1K' hph1K'
  obtain ⟨_, _, _, hsegk2, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph2 hk) hgk2K' hph2K'
  obtain ⟨_, _, _, hsegh0, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps0 hk) (hLinKnots40_getD_end r.knots ps0 K) hps0K'
  obtain ⟨_, _, _, hsegh1, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps1 hk) (hLinKnots40_getD_end r.knots ps1 K) hps1K'
  obtain ⟨_, _, _, hsegh2, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps2 hk) (hLinKnots40_getD_end r.knots ps2 K) hps2K'
  obtain ⟨_, _, _, hseg82, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi82 hk) hg82K' hphi82K'
  obtain ⟨_, _, _, hseg83, _, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi83 hk) hg83K' hphi83K'
  obtain ⟨_, hseg92, _, _⟩ := cubH9Spline_spec r.knots K hknots hg82K' hphi82K'
  obtain ⟨_, hseg93, _, _⟩ := cubH9Spline_spec r.knots K hknots hg83K' hphi83K'
  have e0 := hseg0 m hm rx hlo hhi
  have ek0 := hsegk0 m hm rx hlo hhi
  have ek1 := hsegk1 m hm rx hlo hhi
  have ek2 := hsegk2 m hm rx hlo hhi
  have eh0 := hsegh0 m hm rx hlo hhi
  have eh1 := hsegh1 m hm rx hlo hhi
  have eh2 := hsegh2 m hm rx hlo hhi
  have e82 := hseg82 m hm rx hlo hhi
  have e83 := hseg83 m hm rx hlo hhi
  have e92 := hseg92 m hm rx hlo hhi
  have e93 := hseg93 m hm rx hlo hhi
  obtain ⟨hmw0_pos, hqu24_pos, hqu34_pos, hc_sum⟩ :=
    segment_cones_slacks_nonneg hshape0 hscal0 hF hunit hsHi hm hw0 hw1 x
  have hpieces := pointwise_segment_pieces_le r F K
    (g0Knots120 r.knots r.phi0 r.phi0B2 K)
    (gLinKnots40 r.knots ph0 K) (gLinKnots40 r.knots ph1 K) (gLinKnots40 r.knots ph2 K)
    (hLinKnots40 r.knots ps0 K) (hLinKnots40 r.knots ps1 K) (hLinKnots40 r.knots ps2 K)
    (gLinKnots40 r.knots r.phi82 K) (gLinKnots40 r.knots r.phi83 K)
    (h9Knots2400 r.knots r.phi82 (gLinKnots40 r.knots r.phi82 K) K)
    (h9Knots2400 r.knots r.phi83 (gLinKnots40 r.knots r.phi83 K) K)
    hF hunit hmw0_pos hqu24_pos hqu34_pos m hm dm rfl rx w hw0 hw1 rfl hrx_w x
    (sq_abs (eval x F)) hseg hc_sum
  have htb : totalBrackets r F x
      = -segmentPieceBrackets r F K
          (g0Knots120 r.knots r.phi0 r.phi0B2 K)
          (gLinKnots40 r.knots ph0 K) (gLinKnots40 r.knots ph1 K) (gLinKnots40 r.knots ph2 K)
          (hLinKnots40 r.knots ps0 K) (hLinKnots40 r.knots ps1 K) (hLinKnots40 r.knots ps2 K)
          (gLinKnots40 r.knots r.phi82 K) (gLinKnots40 r.knots r.phi83 K)
          (h9Knots2400 r.knots r.phi82 (gLinKnots40 r.knots r.phi82 K) K)
          (h9Knots2400 r.knots r.phi83 (gLinKnots40 r.knots r.phi83 K) K)
          m rx x := by
    unfold totalBrackets segmentPieceBrackets
    dsimp only [K, ph0, ph1, ph2, ps0, ps1, ps2, rx]
    rw [e0.1, e0.2, ek0.1, ek0.2, ek1.1, ek1.2, ek2.1, ek2.2,
      eh0.1, eh0.2, eh1.1, eh1.2, eh2.1, eh2.2, e82.1, e82.2, e83.1, e83.2, e92, e93]
  rw [htb]
  linarith

private lemma evalInt_pos_of_trim0 {p : List Int} (htrim : pTrimOK 0 p = true)
    (h0 : 0 < p.getD 0 0) (y : ℝ) : 0 < evalInt p y := by
  rw [evalInt_eq_sum_of_trim htrim, show 0 + 1 = 1 from rfl,
    Finset.range_one, Finset.sum_singleton, pow_zero, mul_one]
  exact_mod_cast h0

private lemma pointwise_tail_le {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hshape : checkShapeOK r = true) (hscal : checkScalarsAndKnotsOK r = true)
    (_hF : Chaos4 F) (_hunit : gaussE d (F ^ 2) = 1)
    (htail : checkTailRayOK r
      ((g0Knots120 r.knots r.phi0 r.phi0B2 (r.knots.length - 1)).getD
        (r.knots.length - 1) 0) = true)
    (x : Fin d → ℝ) (htK : knotR r.knots (r.knots.length - 1) ≤ |eval x F|) :
    |eval x F| ≤ eval x (basePoly r F) + totalBrackets r F x := by
  set K := r.knots.length - 1
  simp only [checkShapeOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hshape
  rcases hshape with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hK1,
    _⟩, hkK⟩, hknots_all⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    hphik_len⟩, hphik_all⟩, hpsik_len⟩, hpsik_all⟩, hphi82_len⟩, hphi83_len⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    htk0_len⟩, htk2_len⟩, htij_len⟩, htu22_len⟩, htu32_len⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩
  have hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0 :=
    fun k hk ↦ hknots_all k (List.mem_range.2 hk)
  simp only [checkScalarsAndKnotsOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hscal
  rcases hscal with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, _⟩, _⟩,
    hqu24_pos⟩, hqu34_pos⟩, _⟩, _⟩, _⟩, _⟩, hmw0_pos⟩, hmw2_pos⟩, hdet3Mw_pos⟩,
    hph0K⟩, hph1K⟩, hph2K⟩, _⟩, hps0K⟩, _⟩, hps1K⟩, _⟩, hps2K⟩,
    hphi82K⟩, hphi83K⟩, hgk0K⟩, hgk1K⟩, hgk2K⟩, hg82K⟩, hg83K⟩, _⟩, htail_slk⟩
  set g0_120 := g0Knots120 r.knots r.phi0 r.phi0B2 K
  set ph0 := r.phik.getD 0 []; set ph1 := r.phik.getD 1 []; set ph2 := r.phik.getD 2 []
  set ps0 := r.psik.getD 0 []; set ps1 := r.psik.getD 1 []; set ps2 := r.psik.getD 2 []
  set g82_40 := gLinKnots40 r.knots r.phi82 K
  set g83_40 := gLinKnots40 r.knots r.phi83 K
  set h92_2400 := h9Knots2400 r.knots r.phi82 g82_40 K
  set h93_2400 := h9Knots2400 r.knots r.phi83 g83_40 K
  have hph0_len : ph0.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hph1_len : ph1.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hph2_len : ph2.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hps0_len : ps0.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hps1_len : ps1.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hps2_len : ps2.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hph0K' : ph0.getD K 0 = 0 := getD_K_zero_of_one hph0_len hph0K
  have hph1K' : ph1.getD K 0 = 0 := getD_K_zero_of_one hph1_len hph1K
  have hph2K' : ph2.getD K 0 = 0 := getD_K_zero_of_one hph2_len hph2K
  have hps0K' : ps0.getD K 0 = 0 := getD_K_zero_of_one hps0_len hps0K
  have hps1K' : ps1.getD K 0 = 0 := getD_K_zero_of_one hps1_len hps1K
  have hps2K' : ps2.getD K 0 = 0 := getD_K_zero_of_one hps2_len hps2K
  have hphi82K' : r.phi82.getD K 0 = 0 := getD_K_zero_of_one hphi82_len hphi82K
  have hphi83K' : r.phi83.getD K 0 = 0 := getD_K_zero_of_one hphi83_len hphi83K
  have hgk0K' : (gLinKnots40 r.knots ph0 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph0 K) hgk0K
  have hgk1K' : (gLinKnots40 r.knots ph1 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph1 K) hgk1K
  have hgk2K' : (gLinKnots40 r.knots ph2 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph2 K) hgk2K
  have hg82K' : g82_40.getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi82 K) hg82K
  have hg83K' : g83_40.getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi83 K) hg83K
  set rx := |eval x F|
  set y := (rx - knotR r.knots K) / 4
  have hy_nn : 0 ≤ y := div_nonneg (sub_nonneg.2 htK) (by norm_num)
  -- Evaluate all splines on `[a_K, ∞)`:
  obtain ⟨_, _, _, ht0, _, _⟩ := g0Spline_spec r.knots K r.phi0 r.phi0B2 hknots
  obtain ⟨_, _, _, _, htk0, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph0 hk) hgk0K' hph0K'
  obtain ⟨_, _, _, _, htk1, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph1 hk) hgk1K' hph1K'
  obtain ⟨_, _, _, _, htk2, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots ph2 hk) hgk2K' hph2K'
  obtain ⟨_, _, _, _, hth0, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps0 hk) (hLinKnots40_getD_end r.knots ps0 K) hps0K'
  obtain ⟨_, _, _, _, hth1, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps1 hk) (hLinKnots40_getD_end r.knots ps1 K) hps1K'
  obtain ⟨_, _, _, _, hth2, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ hLinKnots40_getD_succ r.knots ps2 hk) (hLinKnots40_getD_end r.knots ps2 K) hps2K'
  obtain ⟨_, _, _, _, ht82, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi82 hk) hg82K' hphi82K'
  obtain ⟨_, _, _, _, ht83, _, _⟩ := quadPrimSpline_spec r.knots K hknots
    (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi83 hk) hg83K' hphi83K'
  obtain ⟨_, _, ht92, _⟩ := cubH9Spline_spec r.knots K hknots hg82K' hphi82K'
  obtain ⟨_, _, ht93, _⟩ := cubH9Spline_spec r.knots K hknots hg83K' hphi83K'
  have e0 := ht0 rx htK
  have ek0 := htk0 rx htK; have ek1 := htk1 rx htK; have ek2 := htk2 rx htK
  have eh0 := hth0 rx htK; have eh1 := hth1 rx htK; have eh2 := hth2 rx htK
  have e82 := ht82 rx htK; have e83 := ht83 rx htK
  have e92 := ht92 rx htK; have e93 := ht93 rx htK
  -- 1. `3 × 3` `(Du_1, Du_2, Du_3)` tail Gram form on `Mw` (divided by `S`):
  have hgram3 := div_nonneg (gram3_eval_nonneg F x
    (m0 := (r.mw.getD 0 0 : ℝ)) (m1 := (r.mw.getD 1 0 : ℝ)) (m2 := (r.mw.getD 2 0 : ℝ))
    (m3 := (r.mw.getD 3 0 : ℝ)) (m4 := (r.mw.getD 4 0 : ℝ)) (m5 := (r.mw.getD 5 0 : ℝ))
    (by exact_mod_cast hmw0_pos)
    (by have : (0 : ℝ) < (r.mw.getD 0 0 : ℝ) * (r.mw.getD 2 0 : ℝ)
            - (r.mw.getD 1 0 : ℝ) * (r.mw.getD 1 0 : ℝ) := by exact_mod_cast hmw2_pos
        linarith [show (r.mw.getD 1 0 : ℝ) ^ 2 = (r.mw.getD 1 0 : ℝ) * (r.mw.getD 1 0 : ℝ) by ring])
    (by have : (0 : ℝ) < (r.mw.getD 0 0 : ℝ)
              * ((r.mw.getD 2 0 : ℝ) * (r.mw.getD 5 0 : ℝ)
                - (r.mw.getD 4 0 : ℝ) * (r.mw.getD 4 0 : ℝ))
            - (r.mw.getD 1 0 : ℝ)
              * ((r.mw.getD 1 0 : ℝ) * (r.mw.getD 5 0 : ℝ)
                - (r.mw.getD 4 0 : ℝ) * (r.mw.getD 3 0 : ℝ))
            + (r.mw.getD 3 0 : ℝ)
              * ((r.mw.getD 1 0 : ℝ) * (r.mw.getD 4 0 : ℝ)
                - (r.mw.getD 2 0 : ℝ) * (r.mw.getD 3 0 : ℝ)) := by exact_mod_cast hdet3Mw_pos
        unfold symDet3; linarith [show (r.mw.getD 4 0 : ℝ) ^ 2
          = (r.mw.getD 4 0 : ℝ) * (r.mw.getD 4 0 : ℝ) by ring]))
    scalarScale_pos.le
  -- 2. Unpack `checkTailRayOK` and apply `schur4From6_quad_nonneg` at `y ≥ 0`:
  dsimp only [checkTailRayOK] at htail
  simp only [Bool.and_eq_true, decide_eq_true_eq] at htail
  rcases htail with ⟨⟨⟨⟨ht11_trim, ht11_pos0⟩, hmT2⟩, hmT3⟩, hmT4⟩
  have hT_nn := div_nonneg (schur4From6_quad_nonneg _ _ _
    (z0 := 1) (z1 := eval x (u1Poly F)) (z2 := eval x (u2Poly F)) (z3 := eval x (u3Poly F))
    (z4 := (eval x (u2Poly F)) ^ 2) (z5 := (eval x (u3Poly F)) ^ 2)
    hqu24_pos hqu34_pos (evalInt_pos_of_trim0 ht11_trim ht11_pos0 y)
    (unitRayStrictOK_sound hmT2 hy_nn)
    (unitRayStrictOK_sound hmT3 hy_nn)
    (unitRayStrictOK_sound hmT4 hy_nn).le)
    (mul_pos mq_pos scalarScale_pos).le
  -- 3. Tail `τ` and `u^2` slack nonnegativity on `rx ≥ a_K ≥ 0`:
  obtain ⟨htau1_nn, htau2_nn, htau3_nn⟩ := tau_eval_nonneg F x
  have haK_nn : 0 ≤ knotR r.knots K := by
    unfold knotR; positivity
  have hrx_sq_sub : 0 ≤ rx ^ 2 - (knotR r.knots K) ^ 2 := by
    have : (knotR r.knots K) ^ 2 ≤ rx ^ 2 := pow_le_pow_left₀ haK_nn htK 2
    linarith
  have htslk_get : ∀ (L : List Int) (hL : L.length = 3) (j : ℕ), j < 3 →
      (∀ idx < 3, 0 ≤ L.getD idx (-1)) → 0 ≤ (L.getD j 0 : ℝ) / (chaos4ScalarScale : ℝ) := by
    intro L hL j hj hall
    have h0 := hall j hj
    rw [getD_eq_of_lt L (hL.symm ▸ hj) (-1) 0] at h0
    exact div_nonneg (by exact_mod_cast h0) scalarScale_pos.le
  have htail_slk_nn : 0 ≤
      ((r.tailTk0.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ)
        + ((r.tailTk2.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ))
          * (rx ^ 2 - (knotR r.knots K) ^ 2)) * eval x (tau1 F)
    + ((r.tailTk0.getD 1 0 : ℝ) / (chaos4ScalarScale : ℝ)
        + ((r.tailTk2.getD 1 0 : ℝ) / (chaos4ScalarScale : ℝ))
          * (rx ^ 2 - (knotR r.knots K) ^ 2)) * eval x (tau2 F)
    + ((r.tailTk0.getD 2 0 : ℝ) / (chaos4ScalarScale : ℝ)
        + ((r.tailTk2.getD 2 0 : ℝ) / (chaos4ScalarScale : ℝ))
          * (rx ^ 2 - (knotR r.knots K) ^ 2)) * eval x (tau3 F)
    + ((r.tailTij.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau1 F) * eval x (tau2 F))
    + ((r.tailTij.getD 1 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau1 F) * eval x (tau3 F))
    + ((r.tailTij.getD 2 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau2 F) * eval x (tau3 F))
    + ((r.tailTu22.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau1 F) * (eval x (u2Poly F)) ^ 2)
    + ((r.tailTu22.getD 1 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau2 F) * (eval x (u2Poly F)) ^ 2)
    + ((r.tailTu22.getD 2 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau3 F) * (eval x (u2Poly F)) ^ 2)
    + ((r.tailTu32.getD 0 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau1 F) * (eval x (u3Poly F)) ^ 2)
    + ((r.tailTu32.getD 1 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau2 F) * (eval x (u3Poly F)) ^ 2)
    + ((r.tailTu32.getD 2 0 : ℝ) / (chaos4ScalarScale : ℝ))
        * (eval x (tau3 F) * (eval x (u3Poly F)) ^ 2) := by
    have tk0_0 := htslk_get r.tailTk0 htk0_len 0 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.1
    have tk0_1 := htslk_get r.tailTk0 htk0_len 1 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.1
    have tk0_2 := htslk_get r.tailTk0 htk0_len 2 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.1
    have tk2_0 := htslk_get r.tailTk2 htk2_len 0 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.2
    have tk2_1 := htslk_get r.tailTk2 htk2_len 1 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.2
    have tk2_2 := htslk_get r.tailTk2 htk2_len 2 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.1.2
    have tij_0 := htslk_get r.tailTij htij_len 0 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.2
    have tij_1 := htslk_get r.tailTij htij_len 1 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.2
    have tij_2 := htslk_get r.tailTij htij_len 2 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.1.2
    have tu2_0 := htslk_get r.tailTu22 htu22_len 0 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.2
    have tu2_1 := htslk_get r.tailTu22 htu22_len 1 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.2
    have tu2_2 := htslk_get r.tailTu22 htu22_len 2 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).1.2
    have tu3_0 := htslk_get r.tailTu32 htu32_len 0 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).2
    have tu3_1 := htslk_get r.tailTu32 htu32_len 1 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).2
    have tu3_2 := htslk_get r.tailTu32 htu32_len 2 (by decide)
      fun j hj ↦ (htail_slk j (List.mem_range.2 hj)).2
    positivity
  -- 4. Tail coordinate identities (`rx^2 = F(x)^2`, `τ_k = 1 + u_k`):
  have hrx2 : rx ^ 2 = (eval x F) ^ 2 := sq_abs (eval x F)
  have hrx4 : rx ^ 4 = (eval x F) ^ 4 := by
    rw [show (4 : ℕ) = 2 * 2 from rfl, pow_mul, hrx2, ← pow_mul]
  have hrx6 : rx ^ 6 = (eval x F) ^ 6 := by
    rw [show (6 : ℕ) = 2 * 3 from rfl, pow_mul, hrx2, ← pow_mul]
  have htau1_u : eval x (tau1 F) = 1 + eval x (u1Poly F) := by
    unfold u1Poly; simp only [map_sub, map_one]; ring
  have htau2_u : eval x (tau2 F) = 1 + eval x (u2Poly F) := by
    unfold u2Poly; simp only [map_sub, map_one]; ring
  have htau3_u : eval x (tau3 F) = 1 + eval x (u3Poly F) := by
    unfold u3Poly; simp only [map_sub, map_one]; ring
  have hgamF1 : eval x (gam F 1) = 0 := by
    rw [show (1 : MvPolynomial (Fin d) ℝ) = C 1 from rfl, gam_C_right, map_zero]
  simp only [evalPMat4_addSymPM, evalPMat4_addTProdPM, evalPMat4_zero, pCoord, tCoord,
    Fin.isValue, Fin.reduceEq, ↓reduceIte,
    show (#v[r.q04TailY, [-r.tailTu22.getD 0 0], [-r.tailTu22.getD 1 0],
        [-r.tailTu22.getD 2 0]] : Vector (List Int) 4).get 0 = r.q04TailY from rfl,
    show (#v[r.q04TailY, [-r.tailTu22.getD 0 0], [-r.tailTu22.getD 1 0],
        [-r.tailTu22.getD 2 0]] : Vector (List Int) 4).get 1 = [-r.tailTu22.getD 0 0] from rfl,
    show (#v[r.q04TailY, [-r.tailTu22.getD 0 0], [-r.tailTu22.getD 1 0],
        [-r.tailTu22.getD 2 0]] : Vector (List Int) 4).get 2 = [-r.tailTu22.getD 1 0] from rfl,
    show (#v[r.q04TailY, [-r.tailTu22.getD 0 0], [-r.tailTu22.getD 1 0],
        [-r.tailTu22.getD 2 0]] : Vector (List Int) 4).get 3 = [-r.tailTu22.getD 2 0] from rfl,
    show (#v[r.q05TailY, [-r.tailTu32.getD 0 0], [-r.tailTu32.getD 1 0],
        [r.lu33P - r.lu33M - r.tailTu32.getD 2 0]] : Vector (List Int) 4).get 0
      = r.q05TailY from rfl,
    show (#v[r.q05TailY, [-r.tailTu32.getD 0 0], [-r.tailTu32.getD 1 0],
        [r.lu33P - r.lu33M - r.tailTu32.getD 2 0]] : Vector (List Int) 4).get 1
      = [-r.tailTu32.getD 0 0] from rfl,
    show (#v[r.q05TailY, [-r.tailTu32.getD 0 0], [-r.tailTu32.getD 1 0],
        [r.lu33P - r.lu33M - r.tailTu32.getD 2 0]] : Vector (List Int) 4).get 2
      = [-r.tailTu32.getD 1 0] from rfl,
    show (#v[r.q05TailY, [-r.tailTu32.getD 0 0], [-r.tailTu32.getD 1 0],
        [r.lu33P - r.lu33M - r.tailTu32.getD 2 0]] : Vector (List Int) 4).get 3
      = [r.lu33P - r.lu33M - r.tailTu32.getD 2 0] from rfl,
    evalInt_scale, evalInt_sub, evalInt_add, evalInt_mul] at hT_nn
  have hgoal_diff : 0 ≤ eval x (basePoly r F) + totalBrackets r F x - rx := by
    unfold basePoly totalBrackets
    dsimp only []
    change 0 ≤ eval x _ + -(
      ((4 * eval x (tau1 F) * phi0Spline r.knots K r.phi0 r.phi0B2 rx
          - 4 * rx * g0Spline r.knots K r.phi0 r.phi0B2 g0_120 rx) * eval x 1
        + sgnR (eval x F) * eval x (gam F 1) * g0Spline r.knots K r.phi0 r.phi0B2 g0_120 rx)
      + ((4 * eval x (tau1 F) * linSpline r.knots K ph0 rx
          - 4 * rx * quadPrimSpline r.knots K ph0 (gLinKnots40 r.knots ph0 K) rx)
          * eval x (u1Poly F)
        + sgnR (eval x F) * eval x (gam F (u1Poly F))
          * quadPrimSpline r.knots K ph0 (gLinKnots40 r.knots ph0 K) rx)
      + ((4 * eval x (tau1 F) * linSpline r.knots K ph1 rx
          - 4 * rx * quadPrimSpline r.knots K ph1 (gLinKnots40 r.knots ph1 K) rx)
          * eval x (u2Poly F)
        + sgnR (eval x F) * eval x (gam F (u2Poly F))
          * quadPrimSpline r.knots K ph1 (gLinKnots40 r.knots ph1 K) rx)
      + ((4 * eval x (tau1 F) * linSpline r.knots K ph2 rx
          - 4 * rx * quadPrimSpline r.knots K ph2 (gLinKnots40 r.knots ph2 K) rx)
          * eval x (u3Poly F)
        + sgnR (eval x F) * eval x (gam F (u3Poly F))
          * quadPrimSpline r.knots K ph2 (gLinKnots40 r.knots ph2 K) rx)
      + (sgnR (eval x F) * eval x (gam F (u1Poly F)) * linSpline r.knots K ps0 rx
        + eval x (ouL (u1Poly F)) * quadPrimSpline r.knots K ps0 (hLinKnots40 r.knots ps0 K) rx)
      + (sgnR (eval x F) * eval x (gam F (u2Poly F)) * linSpline r.knots K ps1 rx
        + eval x (ouL (u2Poly F)) * quadPrimSpline r.knots K ps1 (hLinKnots40 r.knots ps1 K) rx)
      + (sgnR (eval x F) * eval x (gam F (u3Poly F)) * linSpline r.knots K ps2 rx
        + eval x (ouL (u3Poly F)) * quadPrimSpline r.knots K ps2 (hLinKnots40 r.knots ps2 K) rx)
      + ((4 * eval x (tau1 F) * linSpline r.knots K r.phi82 rx
          - 4 * rx * quadPrimSpline r.knots K r.phi82 g82_40 rx) * (eval x (u2Poly F)) ^ 2
        - eval x (ouL (u2Poly F ^ 2)) * cubH9Spline r.knots K r.phi82 g82_40 h92_2400 rx)
      + ((4 * eval x (tau1 F) * linSpline r.knots K r.phi83 rx
          - 4 * rx * quadPrimSpline r.knots K r.phi83 g83_40 rx) * (eval x (u3Poly F)) ^ 2
        - eval x (ouL (u3Poly F ^ 2)) * cubH9Spline r.knots K r.phi83 g83_40 h93_2400 rx)) - rx
    rw [e0.1, e0.2, ek0.1, ek0.2, ek1.1, ek1.2, ek2.1, ek2.2,
      eh0.1, eh0.2, eh1.1, eh1.2, eh2.1, eh2.2, e82.1, e82.2, e83.1, e83.2, e92, e93]
    simp only [g0Piece, phi0Piece, lt_irrefl, ↓reduceIte, map_add, map_mul, map_pow, eval_C,
      map_one, hgamF1, ← hrx2, ← hrx4, ← hrx6]
    simp only [htau1_u, htau2_u, htau3_u] at htail_slk_nn ⊢
    have hid_sum := add_nonneg (add_nonneg hgram3 hT_nn) htail_slk_nn
    refine hid_sum.trans_eq ?_
    simp only [evalInt_cons, evalInt_nil, y, knotR, chaos4MQ, chaos4ScalarScale,
      Int.cast_sub, Int.cast_add, Int.cast_mul, Int.cast_neg, Int.cast_ofNat, Int.cast_natCast]
    ring
  linarith

private lemma find_knot_seg {a : ℕ → ℝ} {r0 : ℝ} (ha0 : a 0 ≤ r0) :
    ∀ K : ℕ, r0 < a K → (∀ m < K, a m ≤ a (m + 1)) → ∃ m < K, a m ≤ r0 ∧ r0 ≤ a (m + 1)
  | 0, hlt, _ => absurd hlt (not_lt.2 ha0)
  | k + 1, hlt, hmono => by
    by_cases hk : r0 < a k
    · obtain ⟨m, hm, hlo, hhi⟩ := find_knot_seg ha0 k hk fun m hm ↦ hmono m (by omega)
      exact ⟨m, by omega, hlo, hhi⟩
    · exact ⟨k, by omega, not_lt.1 hk, hlt.le⟩

/-! ### Section 5: Stein bracket integration, Farkas LP, and `chaos4SOSRow_sound` -/

private lemma odd_bracket_int_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {G φ : ℝ → ℝ} (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ t, HasDerivAt G (φ t) t) (hG0 : G 0 = 0)
    {M1 M2 : ℝ} (hM1 : 0 ≤ M1) (hM2 : 0 ≤ M2)
    (hb1 : ∀ t, |G t| ≤ M1 * (1 + t ^ 4)) (hb2 : ∀ t, |φ t| ≤ M2 * (1 + t ^ 4)) :
    Integrable (fun x ↦ (4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|)
        * eval x W + sgnR (eval x F) * eval x (gam F W) * G |eval x F|) (stdGaussian d)
      ∧ ∫ x, ((4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * eval x W
        + sgnR (eval x F) * eval x (gam F W) * G |eval x F|) ∂(stdGaussian d) = 0 := by
  have hM : 0 ≤ M1 + M2 := add_nonneg hM1 hM2
  have hbG : ∀ r0, 0 ≤ r0 → |G r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |G r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb1 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hM2) (by positivity))
  have hbP : ∀ r0, 0 ≤ r0 → |φ r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |φ r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb2 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hM1)
      (by positivity) |>.trans_eq (by ring))
  have hg := polyBoundC1_oddExt hG hG0 hM hbG hbP
  have hint : Integrable (fun x ↦
      (4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * eval x W
        + sgnR (eval x F) * eval x (gam F W) * G |eval x F|) (stdGaussian d) := by
    refine (((hg.integrable' (4 * tau1 F * W) F).sub
      (hg.integrable (4 * F * W) F)).add (hg.integrable (gam F W) F)).congr
      (Filter.Eventually.of_forall fun x ↦ ?_)
    have hmul : eval x F * oddExt G (eval x F) = |eval x F| * G |eval x F| := by
      unfold oddExt; rw [← mul_assoc, mul_sgnR_eq_abs]
    simp only [Pi.add_apply, Pi.sub_apply, map_mul, map_ofNat]
    unfold oddExt at *; linear_combination -4 * eval x W * hmul
  exact ⟨hint, chaos4_odd_bracket hF.eig W hG hG0 hM hbG hbP⟩

private lemma even_bracket_int_zero {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {H ψ : ℝ → ℝ} (W : MvPolynomial (Fin d) ℝ)
    (hH : ∀ t, HasDerivAt H (ψ t) t) (hψ0 : ψ 0 = 0)
    {M1 M2 : ℝ} (hM1 : 0 ≤ M1) (hM2 : 0 ≤ M2)
    (hb1 : ∀ t, |H t| ≤ M1 * (1 + t ^ 4)) (hb2 : ∀ t, |ψ t| ≤ M2 * (1 + t ^ 4)) :
    Integrable (fun x ↦ sgnR (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) (stdGaussian d)
      ∧ ∫ x, (sgnR (eval x F) * eval x (gam F W) * ψ |eval x F|
        + eval x (ouL W) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  have hM : 0 ≤ M1 + M2 := add_nonneg hM1 hM2
  have hbH : ∀ r0, 0 ≤ r0 → |H r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |H r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb1 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hM2) (by positivity))
  have hbQ : ∀ r0, 0 ≤ r0 → |ψ r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |ψ r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb2 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_left hM1) (by positivity))
  have hg := polyBoundC1_evenExt hH hψ0 hM hbH hbQ
  have hint : Integrable (fun x ↦ sgnR (eval x F) * eval x (gam F W) * ψ |eval x F|
      + eval x (ouL W) * H |eval x F|) (stdGaussian d) :=
    ((hg.integrable' (gam F W) F).add (hg.integrable (ouL W) F)).congr
      (Filter.Eventually.of_forall fun x ↦ by simp only [Pi.add_apply, evenExt]; ring)
  exact ⟨hint, chaos4_even_bracket F W hH hψ0 hM hbH hbQ⟩

private lemma sq_bracket_int_zero {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    {G φ H : ℝ → ℝ} (W : MvPolynomial (Fin d) ℝ)
    (hG : ∀ t, HasDerivAt G (φ t) t) (hG0 : G 0 = 0) (hH : ∀ t, HasDerivAt H (G t) t)
    {M1 M2 M3 : ℝ} (hM1 : 0 ≤ M1) (hM2 : 0 ≤ M2) (hM3 : 0 ≤ M3)
    (hb1 : ∀ t, |G t| ≤ M1 * (1 + t ^ 4)) (hb2 : ∀ t, |φ t| ≤ M2 * (1 + t ^ 4))
    (hb3 : ∀ t, |H t| ≤ M3 * (1 + t ^ 4)) :
    Integrable (fun x ↦
        (4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * (eval x W) ^ 2
          - eval x (ouL (W ^ 2)) * H |eval x F|) (stdGaussian d)
      ∧ ∫ x, ((4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|)
          * (eval x W) ^ 2 - eval x (ouL (W ^ 2)) * H |eval x F|) ∂(stdGaussian d) = 0 := by
  obtain ⟨hi1, _⟩ := odd_bracket_int_zero hF (W ^ 2) hG hG0 hM1 hM2 hb1 hb2
  obtain ⟨hi2, _⟩ := even_bracket_int_zero F (W ^ 2) hH hG0 hM3 hM1 hb3 hb1
  have hint : Integrable (fun x ↦
      (4 * eval x (tau1 F) * φ |eval x F| - 4 * |eval x F| * G |eval x F|) * (eval x W) ^ 2
        - eval x (ouL (W ^ 2)) * H |eval x F|) (stdGaussian d) :=
    (hi1.sub hi2).congr (Filter.Eventually.of_forall fun x ↦ by
      simp only [Pi.sub_apply, map_pow]; ring)
  have hM12 : 0 ≤ M1 + M2 := add_nonneg hM1 hM2
  have hM13 : 0 ≤ M1 + M3 := add_nonneg hM1 hM3
  have hbG12 : ∀ r0, 0 ≤ r0 → |G r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |G r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb1 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hM2) (by positivity))
  have hbP12 : ∀ r0, 0 ≤ r0 → |φ r0| ≤ (M1 + M2) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |φ r0| ≤ (M1 + M2) * (1 + r0 ^ 4)
    exact (hb2 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_left hM1) (by positivity))
  have hbH13 : ∀ r0, 0 ≤ r0 → |H r0| ≤ (M1 + M3) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |H r0| ≤ (M1 + M3) * (1 + r0 ^ 4)
    exact (hb3 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_left hM1) (by positivity))
  have hbG13 : ∀ r0, 0 ≤ r0 → |G r0| ≤ (M1 + M3) * (1 + r0 ^ (2 * 2)) := fun r0 _ ↦ by
    change |G r0| ≤ (M1 + M3) * (1 + r0 ^ 4)
    exact (hb1 r0).trans (mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hM3) (by positivity))
  exact ⟨hint, chaos4_combined_sq_bracket hF.eig W hG hG0 hH hM12 hM13 hbG12 hbP12 hbH13 hbG13⟩

private lemma int_zero_add {α : Type*} [MeasurableSpace α] {μ : Measure α} {f g : α → ℝ}
    (hf : Integrable f μ ∧ ∫ x, f x ∂μ = 0) (hg : Integrable g μ ∧ ∫ x, g x ∂μ = 0) :
    Integrable (fun x ↦ f x + g x) μ ∧ ∫ x, (f x + g x) ∂μ = 0 :=
  ⟨hf.1.add hg.1, by rw [integral_add hf.1 hg.1, hf.2, hg.2, add_zero]⟩

private lemma gaussE_basePoly_lt {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (r.sLo : ℝ) ≤ sParam F) (hsHi : sParam F ≤ (r.sHi : ℝ))
    (hfarkas : checkFarkasOK r = true)
    (heta_len : r.eta.length = 6) (heta_nn : ∀ x ∈ r.eta, 0 ≤ x)
    (hom_nn : 0 ≤ r.omegaOp)
    (hom_sqQ : (min (32 : ℚ) ((4 / 9 : ℚ) * r.sHi)) / 32
      ≤ ((r.omegaOp : ℚ) / (chaos4OmScale : ℚ)) * ((r.omegaOp : ℚ) / (chaos4OmScale : ℚ)))
    (hqu24_pos : 0 < r.qu24) (hqu34_pos : 0 < r.qu34)
    (hlu33P_nn : 0 ≤ r.lu33P) (hlu33M_nn : 0 ≤ r.lu33M) (hmr6_nn : 0 ≤ r.mr6) :
    gaussE d (basePoly r F) < (r.bound : ℝ) := by
  set S : ℝ := (chaos4ScalarScale : ℝ)
  set om : ℝ := (r.omegaOp : ℝ) / (chaos4OmScale : ℝ)
  have hom : 0 ≤ om := div_nonneg (by exact_mod_cast hom_nn) omScale_pos.le
  have hom_sq : a1Param F / 32 ≤ om ^ 2 := by
    have ha1_le := a1Param_le_min hF hunit hsHi
    have hq_cast : (min (32 : ℝ) ((4 / 9 : ℝ) * (r.sHi : ℝ))) / 32 ≤ om ^ 2 := by
      have h1 : ((min (32 : ℚ) ((4 / 9 : ℚ) * r.sHi) / 32 : ℚ) : ℝ)
          ≤ (((r.omegaOp : ℚ) / (chaos4OmScale : ℚ)) * ((r.omegaOp : ℚ) / (chaos4OmScale : ℚ)) :
              ℚ) := by
        exact_mod_cast hom_sqQ
      push_cast [Rat.cast_min] at h1
      rw [sq]
      exact h1
    linarith
  have hE := gaussE_isGaussianExpectation d
  have hF6 : gaussE d (F ^ 6) ≤ 4464675 := by
    have h6 := hF.sixth_moment_le_4464675 hE (gaussE_sq_nonneg F)
    rw [hunit] at h6
    linarith
  have hF4_eq : gaussE d (F ^ 4) = sParam F + 3 := by unfold sParam; ring
  have hlst : 3 * 1 - (sParam F + 3) + 3 * gaussE d (F ^ 2 * u1Poly F) = 0 := by
    have hz := gE_lst1_zero hF
    rw [map_add, map_sub, mul_assoc (3 : MvPolynomial (Fin d) ℝ),
      ofNat_mul_apply, ofNat_mul_apply, hunit, hF4_eq] at hz
    linarith
  obtain ⟨ha1_nn, ha1_32, ha2_nn, ha2_216, ha3_nn, ha3_10⟩ := a_polytope_bounds hF hunit
  set a1Max : ℝ := min 32 ((4 / 9 : ℝ) * (r.sHi : ℝ))
  set a2Max : ℝ := min 216 ((2 / 3 : ℝ) * (r.sHi : ℝ))
  have ha1_max : a1Param F ≤ a1Max := a1Param_le_min hF hunit hsHi
  have ha2_max : a2Param F ≤ a2Max := a2Param_le_min hF hunit hsHi
  have hu24_le : gaussE d (u2Poly F ^ 4)
      ≤ (405 / 16 : ℝ) * a1Max * a1Param F + (213 / 128 : ℝ) * a2Max * a2Param F := by
    have h4 := gE_u2_pow4_le hF hunit
    have h1 : (a1Param F) ^ 2 ≤ a1Max * a1Param F := by
      rw [sq]; exact mul_le_mul_of_nonneg_right ha1_max ha1_nn
    have h2 : (a2Param F) ^ 2 ≤ a2Max * a2Param F := by
      rw [sq]; exact mul_le_mul_of_nonneg_right ha2_max ha2_nn
    linarith
  have hu34_le : gaussE d (u3Poly F ^ 4) ≤ (15 / 256 : ℝ) * a1Max * a1Param F := by
    have h4 := gE_u3_pow4_le hF hunit
    have h1 : (a1Param F) ^ 2 ≤ a1Max * a1Param F := by
      rw [sq]; exact mul_le_mul_of_nonneg_right ha1_max ha1_nn
    linarith
  have hu33_nn := gE_u3_pow3_nonneg hF hunit
  have hu33_le := gE_u3_pow3_le hF hunit hom hom_sq
  have hmr6_term : ((r.mr6 : ℝ) / S) * gaussE d (F ^ 6)
      ≤ ((r.mr6 : ℝ) / S) * 4464675 :=
    mul_le_mul_of_nonneg_left hF6 (div_nonneg (by exact_mod_cast hmr6_nn) scalarScale_pos.le)
  have hqu24_term : ((r.qu24 : ℝ) / S) * gaussE d (u2Poly F ^ 4)
      ≤ ((r.qu24 : ℝ) / S)
        * ((405 / 16 : ℝ) * a1Max * a1Param F + (213 / 128 : ℝ) * a2Max * a2Param F) :=
    mul_le_mul_of_nonneg_left hu24_le
      (div_nonneg (by exact_mod_cast hqu24_pos.le) scalarScale_pos.le)
  have hqu34_term : ((r.qu34 : ℝ) / S) * gaussE d (u3Poly F ^ 4)
      ≤ ((r.qu34 : ℝ) / S) * ((15 / 256 : ℝ) * a1Max * a1Param F) :=
    mul_le_mul_of_nonneg_left hu34_le
      (div_nonneg (by exact_mod_cast hqu34_pos.le) scalarScale_pos.le)
  have hlu33_term : (((r.lu33P - r.lu33M : Int) : ℝ) / S) * gaussE d (u3Poly F ^ 3)
      ≤ ((r.lu33P : ℝ) / S) * ((om / 4) * a1Param F) := by
    have h1 : (((r.lu33P - r.lu33M : Int) : ℝ) / S) * gaussE d (u3Poly F ^ 3)
        ≤ ((r.lu33P : ℝ) / S) * gaussE d (u3Poly F ^ 3) := by
      refine mul_le_mul_of_nonneg_right ?_ hu33_nn
      have hm_nn : (0 : ℝ) ≤ (r.lu33M : ℝ) := by exact_mod_cast hlu33M_nn
      rw [Int.cast_sub, sub_div]
      linarith [div_nonneg hm_nn scalarScale_pos.le]
    exact h1.trans (mul_le_mul_of_nonneg_left hu33_le
      (div_nonneg (by exact_mod_cast hlu33P_nn) scalarScale_pos.le))
  have hbase_eval : gaussE d (basePoly r F)
      ≤ (((r.c0 + 4464660 * r.mr6 : Int) : ℝ) / S)
        + (-(r.c4 : ℝ) / S + (r.mu.getD 0 0 : ℝ) / (12 * S)
            + (r.mw.getD 0 0 : ℝ) / (2 * S)) * sParam F
        + (((r.qu24 : ℝ) / S) * (405 / 16 : ℝ) * a1Max
            + ((r.qu34 : ℝ) / S) * (15 / 256 : ℝ) * a1Max
            + ((r.lu33P : ℝ) / S) * (om / 4)
            + (r.ru2 : ℝ) / (2 * S) + (r.ru3 : ℝ) / (4 * S)
            + (6 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 4 * (r.mu.getD 2 0 : ℝ)
              + 6 * (r.mu.getD 3 0 : ℝ) + 4 * (r.mu.getD 4 0 : ℝ) + (r.mu.getD 5 0 : ℝ))
              / (16 * S)
            + (12 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ) + 6 * (r.mw.getD 3 0 : ℝ)
              + 4 * (r.mw.getD 4 0 : ℝ) + (r.mw.getD 5 0 : ℝ)) / (8 * S)) * a1Param F
        + (((r.qu24 : ℝ) / S) * (213 / 128 : ℝ) * a2Max
            + (r.ru2 : ℝ) / (6 * S)
            + (9 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 2 * (r.mu.getD 2 0 : ℝ))
              / (72 * S)
            + (9 * (r.mw.getD 0 0 : ℝ) + 24 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ))
              / (36 * S)) * a2Param F := by
    have hu12 : gaussE d (u1Poly F * u2Poly F)
        = (6 / 16 : ℝ) * a1Param F + (6 / 72 : ℝ) * a2Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_u1_u2 hF hunit
    have hu13 : gaussE d (u1Poly F * u3Poly F) = (3 / 16 : ℝ) * a1Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_u1_u3 hF hunit
    have hu23 : gaussE d (u2Poly F * u3Poly F) = (2 / 16 : ℝ) * a1Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_u2_u3 hF hunit
    have hw12 : gaussE d (gam (u1Poly F) (u2Poly F))
        = (6 / 8 : ℝ) * a1Param F + (12 / 36 : ℝ) * a2Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_w12 hF hunit
    have hw13 : gaussE d (gam (u1Poly F) (u3Poly F)) = (3 / 8 : ℝ) * a1Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_w13 hF hunit
    have hw23 : gaussE d (gam (u2Poly F) (u3Poly F)) = (2 / 8 : ℝ) * a1Param F := by
      linear_combination (1 / 2 : ℝ) * gE_two_w23 hF hunit
    have hlst' : ((r.lst1 : ℝ) / S) * (3 * 1 - (sParam F + 3)
        + 3 * gaussE d (F ^ 2 * u1Poly F)) = 0 := by
      rw [hlst, mul_zero]
    have hlin_id :
        (((r.c0 - r.b2 + 3 * r.c4 - 15 * r.mr6 : Int) : ℝ) / S)
          + (((r.b2 + 3 * r.lst1 : Int) : ℝ) / S) * 1
          + (((-r.c4 - r.lst1 : Int) : ℝ) / S) * (sParam F + 3)
          + ((r.mr6 : ℝ) / S) * 4464675
          + ((3 * (r.lst1 : ℝ)) / S) * gaussE d (F ^ 2 * u1Poly F)
          + ((r.ru2 : ℝ) / S) * ((1 / 2 : ℝ) * a1Param F + (1 / 6 : ℝ) * a2Param F)
          + ((r.ru3 : ℝ) / S) * ((1 / 4 : ℝ) * a1Param F)
          + ((r.mu.getD 0 0 : ℝ) / S)
            * ((1 / 12 : ℝ) * sParam F + (6 / 16 : ℝ) * a1Param F + (9 / 72 : ℝ) * a2Param F)
          + ((2 * (r.mu.getD 1 0 : ℝ)) / S)
            * ((6 / 16 : ℝ) * a1Param F + (6 / 72 : ℝ) * a2Param F)
          + ((r.mu.getD 2 0 : ℝ) / S) * ((4 / 16 : ℝ) * a1Param F + (2 / 72 : ℝ) * a2Param F)
          + ((2 * (r.mu.getD 3 0 : ℝ)) / S) * ((3 / 16 : ℝ) * a1Param F)
          + ((2 * (r.mu.getD 4 0 : ℝ)) / S) * ((2 / 16 : ℝ) * a1Param F)
          + ((r.mu.getD 5 0 : ℝ) / S) * ((1 / 16 : ℝ) * a1Param F)
          + ((r.mw.getD 0 0 : ℝ) / S) * ((1 / 2 : ℝ) * sParam F + (9 / 36 : ℝ) * a2Param F)
          + ((2 * (r.mw.getD 1 0 : ℝ)) / S)
            * ((6 / 8 : ℝ) * a1Param F + (12 / 36 : ℝ) * a2Param F)
          + ((r.mw.getD 2 0 : ℝ) / S) * ((4 / 8 : ℝ) * a1Param F + (4 / 36 : ℝ) * a2Param F)
          + ((2 * (r.mw.getD 3 0 : ℝ)) / S) * ((3 / 8 : ℝ) * a1Param F)
          + ((2 * (r.mw.getD 4 0 : ℝ)) / S) * ((2 / 8 : ℝ) * a1Param F)
          + ((r.mw.getD 5 0 : ℝ) / S) * ((1 / 8 : ℝ) * a1Param F)
          - ((r.lst1 : ℝ) / S) * (3 * 1 - (sParam F + 3) + 3 * gaussE d (F ^ 2 * u1Poly F))
        = (((r.c0 + 4464660 * r.mr6 : Int) : ℝ) / S)
          + (-(r.c4 : ℝ) / S + (r.mu.getD 0 0 : ℝ) / (12 * S)
              + (r.mw.getD 0 0 : ℝ) / (2 * S)) * sParam F
          + ((r.ru2 : ℝ) / (2 * S) + (r.ru3 : ℝ) / (4 * S)
              + (6 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 4 * (r.mu.getD 2 0 : ℝ)
                + 6 * (r.mu.getD 3 0 : ℝ) + 4 * (r.mu.getD 4 0 : ℝ) + (r.mu.getD 5 0 : ℝ))
                / (16 * S)
              + (12 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ) + 6 * (r.mw.getD 3 0 : ℝ)
                + 4 * (r.mw.getD 4 0 : ℝ) + (r.mw.getD 5 0 : ℝ)) / (8 * S)) * a1Param F
          + ((r.ru2 : ℝ) / (6 * S)
              + (9 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 2 * (r.mu.getD 2 0 : ℝ))
                / (72 * S)
              + (9 * (r.mw.getD 0 0 : ℝ) + 24 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ))
                / (36 * S)) * a2Param F := by
      push_cast
      field_simp [scalarScale_ne]
      ring
    unfold basePoly
    dsimp only []
    repeat rw [map_add]
    repeat rw [C_mul_apply (E := gaussE d)]
    rw [gE_C hE, hunit, hF4_eq,
      gE_F2_u2 hF hunit, gE_F2_u3 hF hunit, gE_u1_sq hF hunit, gE_u2_sq hF hunit,
      gE_u3_sq hunit, gE_w11 hF hunit, gE_w22 hF hunit, gE_w33 hF hunit,
      hu12, hu13, hu23, hw12, hw13, hw23]
    change _ ≤ _
    linarith
  -- Farkas LP certificate (`checkFarkasOK r = true`):
  dsimp only [checkFarkasOK] at hfarkas
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hfarkas
  rcases hfarkas with ⟨⟨⟨hf_s, hf_a1⟩, hf_a2⟩, hf_top⟩
  have hf_sR : -(r.c4 : ℝ) / S + (r.mu.getD 0 0 : ℝ) / (12 * S) + (r.mw.getD 0 0 : ℝ) / (2 * S)
      ≤ (-(r.eta.getD 0 0 : ℝ) + (r.eta.getD 1 0 : ℝ)
          - 4 * (r.eta.getD 4 0 : ℝ) + 4 * (r.eta.getD 5 0 : ℝ)) / S := by
    have h := (Rat.cast_le (K := ℝ)).2 hf_s
    push_cast at h
    exact h
  have hf_a1R : ((r.qu24 : ℝ) / S) * (405 / 16 : ℝ) * a1Max
        + ((r.qu34 : ℝ) / S) * (15 / 256 : ℝ) * a1Max
        + ((r.lu33P : ℝ) / S) * (om / 4)
        + (r.ru2 : ℝ) / (2 * S) + (r.ru3 : ℝ) / (4 * S)
        + (6 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 4 * (r.mu.getD 2 0 : ℝ)
          + 6 * (r.mu.getD 3 0 : ℝ) + 4 * (r.mu.getD 4 0 : ℝ) + (r.mu.getD 5 0 : ℝ)) / (16 * S)
        + (12 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ) + 6 * (r.mw.getD 3 0 : ℝ)
          + 4 * (r.mw.getD 4 0 : ℝ) + (r.mw.getD 5 0 : ℝ)) / (8 * S)
      ≤ ((r.eta.getD 2 0 : ℝ) + 9 * (r.eta.getD 4 0 : ℝ) - 39 * (r.eta.getD 5 0 : ℝ)) / S := by
    have h := (Rat.cast_le (K := ℝ)).2 hf_a1
    push_cast [Rat.cast_min] at h
    exact h
  have hf_a2R : ((r.qu24 : ℝ) / S) * (213 / 128 : ℝ) * a2Max
        + (r.ru2 : ℝ) / (6 * S)
        + (9 * (r.mu.getD 0 0 : ℝ) + 12 * (r.mu.getD 1 0 : ℝ) + 2 * (r.mu.getD 2 0 : ℝ)) / (72 * S)
        + (9 * (r.mw.getD 0 0 : ℝ) + 24 * (r.mw.getD 1 0 : ℝ) + 4 * (r.mw.getD 2 0 : ℝ)) / (36 * S)
      ≤ ((r.eta.getD 3 0 : ℝ) + 6 * (r.eta.getD 4 0 : ℝ) - 6 * (r.eta.getD 5 0 : ℝ)) / S := by
    have h := (Rat.cast_le (K := ℝ)).2 hf_a2
    push_cast [Rat.cast_min] at h
    exact h
  have hf_topR : (((r.c0 + 4464660 * r.mr6 : Int) : ℝ) / S)
        + (-(r.eta.getD 0 0 : ℝ) * (r.sLo : ℝ) + (r.eta.getD 1 0 : ℝ) * (r.sHi : ℝ)
            + 32 * (r.eta.getD 2 0 : ℝ) + 216 * (r.eta.getD 3 0 : ℝ)) / S
      < (r.bound : ℝ) := by
    have h := (Rat.cast_lt (K := ℝ)).2 hf_top
    push_cast at h ⊢
    exact h
  have heta_idx : ∀ j < 6, 0 ≤ (r.eta.getD j 0 : ℝ) := fun j hj ↦ by
    have hj' : j < r.eta.length := heta_len.symm ▸ hj
    rw [List.getD_eq_getElem _ _ hj']
    exact_mod_cast heta_nn r.eta[j] (List.getElem_mem hj')
  have he1 := div_nonneg (heta_idx 0 (by decide)) scalarScale_pos.le
  have he2 := div_nonneg (heta_idx 1 (by decide)) scalarScale_pos.le
  have he4 := div_nonneg (heta_idx 2 (by decide)) scalarScale_pos.le
  have he6 := div_nonneg (heta_idx 3 (by decide)) scalarScale_pos.le
  have he7 := div_nonneg (heta_idx 4 (by decide)) scalarScale_pos.le
  have he8 := div_nonneg (heta_idx 5 (by decide)) scalarScale_pos.le
  have hs_eq := sParam_eq hF hunit
  have hs_nn : 0 ≤ sParam F := by linarith
  have hp1 := mul_le_mul_of_nonneg_right hf_sR hs_nn
  have hp2 := mul_le_mul_of_nonneg_right hf_a1R ha1_nn
  have hp3 := mul_le_mul_of_nonneg_right hf_a2R ha2_nn
  have hd1 := mul_nonneg he1 (sub_nonneg.2 hsLo)
  have hd2 := mul_nonneg he2 (sub_nonneg.2 hsHi)
  have hd4 := mul_nonneg he4 (sub_nonneg.2 ha1_32)
  have hd6 := mul_nonneg he6 (sub_nonneg.2 ha2_216)
  have hd7 : 0 ≤ ((r.eta.getD 4 0 : ℝ) / S) * (4 * sParam F - 9 * a1Param F - 6 * a2Param F) :=
    mul_nonneg he7 (by linarith)
  have hd8 : 0 ≤ ((r.eta.getD 5 0 : ℝ) / S) * (-4 * sParam F + 39 * a1Param F + 6 * a2Param F) :=
    mul_nonneg he8 (by linarith)
  have hcancel :
      ((-(r.eta.getD 0 0 : ℝ) + (r.eta.getD 1 0 : ℝ)
            - 4 * (r.eta.getD 4 0 : ℝ) + 4 * (r.eta.getD 5 0 : ℝ)) / S) * sParam F
        + (((r.eta.getD 2 0 : ℝ) + 9 * (r.eta.getD 4 0 : ℝ) - 39 * (r.eta.getD 5 0 : ℝ)) / S)
          * a1Param F
        + (((r.eta.getD 3 0 : ℝ) + 6 * (r.eta.getD 4 0 : ℝ) - 6 * (r.eta.getD 5 0 : ℝ)) / S)
          * a2Param F
        + ((r.eta.getD 0 0 : ℝ) / S) * (sParam F - (r.sLo : ℝ))
        + ((r.eta.getD 1 0 : ℝ) / S) * ((r.sHi : ℝ) - sParam F)
        + ((r.eta.getD 2 0 : ℝ) / S) * (32 - a1Param F)
        + ((r.eta.getD 3 0 : ℝ) / S) * (216 - a2Param F)
        + ((r.eta.getD 4 0 : ℝ) / S) * (4 * sParam F - 9 * a1Param F - 6 * a2Param F)
        + ((r.eta.getD 5 0 : ℝ) / S) * (-4 * sParam F + 39 * a1Param F + 6 * a2Param F)
      = (-(r.eta.getD 0 0 : ℝ) * (r.sLo : ℝ) + (r.eta.getD 1 0 : ℝ) * (r.sHi : ℝ)
          + 32 * (r.eta.getD 2 0 : ℝ) + 216 * (r.eta.getD 3 0 : ℝ)) / S := by
    field_simp [scalarScale_ne]
    ring
  linarith

theorem chaos4SOSRow_sound {r : Chaos4SOSRow} {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hok : checkChaos4SOSRow r = true)
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1)
    (hsLo : (r.sLo : ℝ) ≤ sParam F) (hsHi : sParam F ≤ (r.sHi : ℝ)) :
    ∫ x, |eval x F| ∂(stdGaussian d) < (r.bound : ℝ) := by
  dsimp only [checkChaos4SOSRow] at hok
  simp only [Bool.and_eq_true, List.all_eq_true] at hok
  rcases hok with ⟨⟨⟨⟨hshape, hscal⟩, hsegs⟩, htail⟩, hfarkas⟩
  set K := r.knots.length - 1
  -- Extract knot monotonicity and `a_0 = 0`:
  have hshape_copy := hshape
  simp only [checkShapeOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hshape_copy
  rcases hshape_copy with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨hK1,
    hk0⟩, _⟩, hknots_all⟩, _⟩, _⟩, heta_len⟩, _⟩, _⟩,
    hphik_len⟩, hphik_all⟩, hpsik_len⟩, hpsik_all⟩, hphi82_len⟩, hphi83_len⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩,
    _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩, _⟩
  have hknots : ∀ k < K, r.knots.getD k 0 < r.knots.getD (k + 1) 0 :=
    fun k hk ↦ hknots_all k (List.mem_range.2 hk)
  have ha0_eq : knotR r.knots 0 = 0 := by
    unfold knotR
    have hlen_knots : 0 < r.knots.length := pos_of_sub_one_ge_one hK1
    rw [getD_eq_of_lt r.knots hlen_knots 0 1, hk0]
    norm_num
  -- 1. Pointwise bound `|eval x F| ≤ eval x (basePoly r F) + totalBrackets r F x` for ALL `x`:
  have hpt : ∀ x : Fin d → ℝ, |eval x F| ≤ eval x (basePoly r F) + totalBrackets r F x := by
    intro x
    by_cases htK : knotR r.knots K ≤ |eval x F|
    · exact pointwise_tail_le hshape hscal hF hunit htail x htK
    · have hltK : |eval x F| < knotR r.knots K := not_le.1 htK
      have ha0_le : knotR r.knots 0 ≤ |eval x F| := by rw [ha0_eq]; exact abs_nonneg _
      have hmono : ∀ m < K, knotR r.knots m ≤ knotR r.knots (m + 1) := fun m hm ↦ by
        unfold knotR
        have : (r.knots.getD m 0 : ℝ) < (r.knots.getD (m + 1) 0 : ℝ) := by
          exact_mod_cast hknots m hm
        linarith
      obtain ⟨m, hm, hlo, hhi⟩ := find_knot_seg ha0_le K hltK hmono
      exact pointwise_segment_le hshape hscal hF hunit hsHi hm
        (hsegs m (List.mem_range.2 hm)) x hlo hhi
  -- 2. Integrability & zero-expectation of `totalBrackets r F`:
  have hscal_copy := hscal
  simp only [checkScalarsAndKnotsOK, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq,
    beq_iff_eq] at hscal_copy
  rcases hscal_copy with ⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, hom_nn⟩, hom_sqQ⟩,
    hqu24_pos⟩, hqu34_pos⟩, hlu33P_nn⟩, hlu33M_nn⟩, hmr6_nn⟩, heta_nn⟩, _⟩, _⟩, _⟩,
    hph0K⟩, hph1K⟩, hph2K⟩, hps00⟩, hps0K⟩, hps10⟩, hps1K⟩, hps20⟩, hps2K⟩,
    hphi82K⟩, hphi83K⟩, hgk0K⟩, hgk1K⟩, hgk2K⟩, hg82K⟩, hg83K⟩, _⟩, _⟩
  set ph0 := r.phik.getD 0 []; set ph1 := r.phik.getD 1 []; set ph2 := r.phik.getD 2 []
  set ps0 := r.psik.getD 0 []; set ps1 := r.psik.getD 1 []; set ps2 := r.psik.getD 2 []
  have hph0_len : ph0.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hph1_len : ph1.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hph2_len : ph2.length = K + 1 := sub3_len hphik_len hphik_all (by decide)
  have hps0_len : ps0.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hps1_len : ps1.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hps2_len : ps2.length = K + 1 := sub3_len hpsik_len hpsik_all (by decide)
  have hph0K' : ph0.getD K 0 = 0 := getD_K_zero_of_one hph0_len hph0K
  have hph1K' : ph1.getD K 0 = 0 := getD_K_zero_of_one hph1_len hph1K
  have hph2K' : ph2.getD K 0 = 0 := getD_K_zero_of_one hph2_len hph2K
  have hps00' : ps0.getD 0 0 = 0 := getD_zero_zero_of_one hps0_len hps00
  have hps0K' : ps0.getD K 0 = 0 := getD_K_zero_of_one hps0_len hps0K
  have hps10' : ps1.getD 0 0 = 0 := getD_zero_zero_of_one hps1_len hps10
  have hps1K' : ps1.getD K 0 = 0 := getD_K_zero_of_one hps1_len hps1K
  have hps20' : ps2.getD 0 0 = 0 := getD_zero_zero_of_one hps2_len hps20
  have hps2K' : ps2.getD K 0 = 0 := getD_K_zero_of_one hps2_len hps2K
  have hphi82K' : r.phi82.getD K 0 = 0 := getD_K_zero_of_one hphi82_len hphi82K
  have hphi83K' : r.phi83.getD K 0 = 0 := getD_K_zero_of_one hphi83_len hphi83K
  have hgk0K' : (gLinKnots40 r.knots ph0 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph0 K) hgk0K
  have hgk1K' : (gLinKnots40 r.knots ph1 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph1 K) hgk1K
  have hgk2K' : (gLinKnots40 r.knots ph2 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots ph2 K) hgk2K
  have hg82K' : (gLinKnots40 r.knots r.phi82 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi82 K) hg82K
  have hg83K' : (gLinKnots40 r.knots r.phi83 K).getD K 0 = 0 :=
    getD_K_zero_of_one (gLinKnots40_length r.knots r.phi83 K) hg83K
  obtain ⟨hd0, hv0_0, _, _, ⟨MG0, hMG0, hbG0⟩, ⟨MP0, hMP0, hbP0⟩⟩ :=
    g0Spline_spec r.knots K r.phi0 r.phi0B2 hknots
  obtain ⟨hdk0, hvk0_0, _, _, _, ⟨MGk0, hMGk0, hbGk0⟩, ⟨MPk0, hMPk0, hbPk0⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ gLinKnots40_getD_succ r.knots ph0 hk)
      hgk0K' hph0K'
  obtain ⟨hdk1, hvk1_0, _, _, _, ⟨MGk1, hMGk1, hbGk1⟩, ⟨MPk1, hMPk1, hbPk1⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ gLinKnots40_getD_succ r.knots ph1 hk)
      hgk1K' hph1K'
  obtain ⟨hdk2, hvk2_0, _, _, _, ⟨MGk2, hMGk2, hbGk2⟩, ⟨MPk2, hMPk2, hbPk2⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ gLinKnots40_getD_succ r.knots ph2 hk)
      hgk2K' hph2K'
  obtain ⟨hdh0, _, hdh0_0, _, _, ⟨MHk0, hMHk0, hbHk0⟩, ⟨MQk0, hMQk0, hbQk0⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ hLinKnots40_getD_succ r.knots ps0 hk)
      (hLinKnots40_getD_end r.knots ps0 K) hps0K'
  obtain ⟨hdh1, _, hdh1_0, _, _, ⟨MHk1, hMHk1, hbHk1⟩, ⟨MQk1, hMQk1, hbQk1⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ hLinKnots40_getD_succ r.knots ps1 hk)
      (hLinKnots40_getD_end r.knots ps1 K) hps1K'
  obtain ⟨hdh2, _, hdh2_0, _, _, ⟨MHk2, hMHk2, hbHk2⟩, ⟨MQk2, hMQk2, hbQk2⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ hLinKnots40_getD_succ r.knots ps2 hk)
      (hLinKnots40_getD_end r.knots ps2 K) hps2K'
  obtain ⟨hd82, hv82_0, _, _, _, ⟨MG82, hMG82, hbG82⟩, ⟨MP82, hMP82, hbP82⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi82 hk)
      hg82K' hphi82K'
  obtain ⟨hd83, hv83_0, _, _, _, ⟨MG83, hMG83, hbG83⟩, ⟨MP83, hMP83, hbP83⟩⟩ :=
    quadPrimSpline_spec r.knots K hknots (fun k hk ↦ gLinKnots40_getD_succ r.knots r.phi83 hk)
      hg83K' hphi83K'
  obtain ⟨hd92, _, _, ⟨MH92, hMH92, hbH92⟩⟩ := cubH9Spline_spec r.knots K hknots hg82K' hphi82K'
  obtain ⟨hd93, _, _, ⟨MH93, hMH93, hbH93⟩⟩ := cubH9Spline_spec r.knots K hknots hg83K' hphi83K'
  rw [ha0_eq] at hv0_0 hvk0_0 hvk1_0 hvk2_0 hdh0_0 hdh1_0 hdh2_0 hv82_0 hv83_0
  rw [gLinKnots40_getD_zero, Int.cast_zero, zero_div] at hvk0_0 hvk1_0 hvk2_0 hv82_0 hv83_0
  rw [hps00', Int.cast_zero, zero_div] at hdh0_0
  rw [hps10', Int.cast_zero, zero_div] at hdh1_0
  rw [hps20', Int.cast_zero, zero_div] at hdh2_0
  have hb0 := odd_bracket_int_zero hF 1 hd0 hv0_0 hMG0 hMP0 hbG0 hbP0
  have hbk0 := odd_bracket_int_zero hF (u1Poly F) hdk0 hvk0_0 hMGk0 hMPk0 hbGk0 hbPk0
  have hbk1 := odd_bracket_int_zero hF (u2Poly F) hdk1 hvk1_0 hMGk1 hMPk1 hbGk1 hbPk1
  have hbk2 := odd_bracket_int_zero hF (u3Poly F) hdk2 hvk2_0 hMGk2 hMPk2 hbGk2 hbPk2
  have hou0 := even_bracket_int_zero F (u1Poly F) hdh0 hdh0_0 hMHk0 hMQk0 hbHk0 hbQk0
  have hou1 := even_bracket_int_zero F (u2Poly F) hdh1 hdh1_0 hMHk1 hMQk1 hbHk1 hbQk1
  have hou2 := even_bracket_int_zero F (u3Poly F) hdh2 hdh2_0 hMHk2 hMQk2 hbHk2 hbQk2
  have h82 := sq_bracket_int_zero hF (u2Poly F) hd82 hv82_0 hd92 hMG82 hMP82 hMH92
    hbG82 hbP82 hbH92
  have h83 := sq_bracket_int_zero hF (u3Poly F) hd83 hv83_0 hd93 hMG83 hMP83 hMH93
    hbG83 hbP83 hbH93
  obtain ⟨hi_sum, hz_sum⟩ := int_zero_add (int_zero_add (int_zero_add (int_zero_add (int_zero_add
    (int_zero_add (int_zero_add (int_zero_add hb0 hbk0) hbk1) hbk2) hou0) hou1) hou2) h82) h83
  have hi_tot : Integrable (totalBrackets r F) (stdGaussian d) := by
    unfold totalBrackets
    exact hi_sum.neg
  have hz_tot : ∫ x, totalBrackets r F x ∂(stdGaussian d) = 0 := by
    unfold totalBrackets
    rw [integral_neg, hz_sum, neg_zero]
  have hint_abs : Integrable (fun x ↦ |eval x F|) (stdGaussian d) := (integrable_eval F).norm
  have hint_base : Integrable (fun x ↦ eval x (basePoly r F)) (stdGaussian d) :=
    integrable_eval (basePoly r F)
  have hint_le : ∫ x, |eval x F| ∂(stdGaussian d) ≤ gaussE d (basePoly r F) := by
    have hm := integral_mono hint_abs (hint_base.add hi_tot) hpt
    dsimp only [Pi.add_apply] at hm
    rw [integral_add hint_base hi_tot, hz_tot, add_zero, ← gaussE_apply] at hm
    exact hm
  exact hint_le.trans_lt (gaussE_basePoly_lt hF hunit hsLo hsHi hfarkas heta_len heta_nn
    hom_nn hom_sqQ hqu24_pos hqu34_pos hlu33P_nn hlu33M_nn hmr6_nn)

end

end Grothe.Chaos.Fourth
