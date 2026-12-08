import Grothe.LowerAnalytic.SparseOuterCaps

set_option warningAsError true
set_option maxRecDepth 50000
set_option maxHeartbeats 2400000

/-!
# A clipped quadratic upper bound for row 06

A chord ending at or below the threshold uses the original quadratic. All other
chords use the stronger, untruncated right-hand quadratic over the whole chord.
This also covers the chord crossing the threshold. On the final ray we compare
the derivative of this quadratic with the Lipschitz bound at its left endpoint.

Agent-ID: codex-a6e3 · #1251
-/

namespace Grothe.Lower.SparseOuter

namespace ClipSix

private def stepOK (A B C R : ℚ) (p q : ℚ × ℚ) : Bool :=
  let s := (q.2 - p.2) / (q.1 - p.1)
  let c := if q.1 ≤ R then 0 else C
  decide (p.1 < q.1 ∧
    quadMax (p.2 - s * p.1 + c * R ^ 2) (s - 2 * c * R) (c - B) p.1 q.1 ≤ A)

private def chainOK (A B C R L : ℚ) (p : ℚ × ℚ) : List (ℚ × ℚ) → Bool
  | [] => decide (0 ≤ B - C ∧ L ≤ 2 * (B - C) * p.1 + 2 * C * R ∧
      p.2 ≤ A + B * p.1 ^ 2 - C * (p.1 - R) ^ 2)
  | q :: qs => stepOK A B C R p q && chainOK A B C R L q qs

private lemma of_right {x y A B C R : ℝ} (hc : 0 ≤ C)
    (h : y ≤ A + B * x ^ 2 - C * (x - R) ^ 2) :
    y ≤ A + B * x ^ 2 - C * max (x - R) 0 ^ 2 := by
  rcases le_total (x - R) 0 with hxr | hxr
  · rw [max_eq_right hxr, zero_pow (by decide : 2 ≠ 0), mul_zero, sub_zero]
    exact h.trans (sub_le_self _ (mul_nonneg hc (sq_nonneg _)))
  · rwa [max_eq_left hxr]

private theorem chain_sound {Ψ : ℝ → ℝ} {nodes : List (ℚ × ℚ)} {L : ℚ}
    (h : CapsHold Ψ nodes L) (A B C R : ℚ) (hC : 0 ≤ (C : ℝ))
    (qs : List (ℚ × ℚ)) (p : ℚ × ℚ)
    (hc : chainOK A B C R L p qs = true) (hmem : ∀ n ∈ p :: qs, n ∈ nodes)
    (hp : 0 ≤ (p.1 : ℝ)) {t : ℝ} (ht : (p.1 : ℝ) ≤ t) :
    Ψ t ≤ (A : ℝ) + B * t ^ 2 - C * max (t - R) 0 ^ 2 := by
  have hcap := h.caps p (hmem p (by simp))
  induction qs generalizing p with
  | nil =>
    obtain ⟨hB, hL, hA⟩ := of_decide_eq_true hc
    have b : 0 ≤ (B : ℝ) - C := by exact_mod_cast hB
    have l : (L : ℝ) ≤ 2 * ((B : ℝ) - C) * p.1 + 2 * C * R := by exact_mod_cast hL
    have a : (p.2 : ℝ) ≤ (A : ℝ) + B * (p.1 : ℝ) ^ 2 - C * ((p.1 : ℝ) - R) ^ 2 := by
      exact_mod_cast hA
    have hlip := h.lip p.1 t hp ht
    apply of_right hC
    nlinarith only [hlip, hcap, a, mul_le_mul_of_nonneg_right l (sub_nonneg.mpr ht),
      mul_nonneg b (sq_nonneg (t - (p.1 : ℝ)))]
  | cons q qs ih =>
    obtain ⟨hstep, htail⟩ := Bool.and_eq_true_iff.mp hc
    obtain ⟨hpq, hmax⟩ := of_decide_eq_true hstep
    have pq : (p.1 : ℝ) < q.1 := by exact_mod_cast hpq
    by_cases htq : t ≤ (q.1 : ℝ)
    · have hch := chord_le Ψ h.convex p.1 q.1 p.2 q.2 t hp pq ht htq hcap
          (h.caps q (hmem q (by simp)))
      let s := (q.2 - p.2) / (q.1 - p.1)
      let c := if q.1 ≤ R then (0 : ℚ) else C
      have hm := (quadVal_le_quadMax (p.2 - s * p.1 + c * R ^ 2) (s - 2 * c * R)
        (c - B) p.1 q.1 t ht htq).trans ((Rat.cast_le (K := ℝ)).mpr hmax)
      push_cast at hm
      have hs : (s : ℝ) = ((q.2 : ℝ) - p.2) / (q.1 - p.1) := by simp [s]
      rw [← hs] at hch
      have hpoly : Ψ t ≤ (A : ℝ) + B * t ^ 2 - c * (t - R) ^ 2 := by
        linarith only [hch, hm]
      by_cases hq : q.1 ≤ R
      · have htR : t ≤ (R : ℝ) := htq.trans (by exact_mod_cast hq)
        rw [max_eq_right (sub_nonpos.mpr htR)]
        simpa only [c, ite_eq_left hq, Rat.cast_zero, zero_mul, zero_pow (by decide : 2 ≠ 0),
          mul_zero] using hpoly
      · apply of_right hC
        simpa only [c, ite_eq_right hq] using hpoly
    · exact ih q htail (fun n hn ↦ hmem n (List.mem_cons_of_mem _ hn)) (hp.trans pq.le)
        (le_of_not_ge htq) (h.caps q (hmem q (by simp)))

private def codes6 : List RowParser.NodeCode := eval% row06.nodeList.map fun (x,y) ↦
  ((x.num.natAbs,x.den), (y.num.natAbs,y.den))

private def decoded6 : List (ℚ × ℚ) := eval% row06.nodeList

private theorem decoded6_eq : row06.nodeList = decoded6 := by
  calc
    _ = codes6.map RowParser.nodeValue :=
      RowParser.decodeRow (by rfl) (by decide +kernel) (by decide +kernel)
    _ = decoded6 := by decide +kernel

private def tail6 : List (ℚ × ℚ) := eval%
  ([1, 2, 4, 6, 10, 14, 18, 21, 24, 27, 29, 30, 31, 32, 33, 34, 35, 36, 38, 41,
    48, 56, 65, 76, 104] : List ℕ).map (fun i ↦ (row06.nodeList)[i]!)

private def start6 : ℚ × ℚ := eval% row06.nodeList[0]!

end ClipSix

open ClipSix

/-- The row-06 cap with a reduced quadratic coefficient past radius 0.22446. -/
theorem cap6_clip {Ψ : ℝ → ℝ} (h : CapsHold Ψ row06.nodeList row06.smax)
    {x : ℝ} (hx : 0 ≤ x) :
    Ψ x ≤ 1306662 / 1000000 + (113162 / 100000) * x ^ 2 -
      (11843 / 100000) * max (x - 22446 / 100000) 0 ^ 2 := by
  have hc : chainOK (1306662 / 1000000) (113162 / 100000) (11843 / 100000)
      (22446 / 100000) row06.smax start6 tail6 = true := by decide +kernel
  have subset : ∀ n ∈ start6 :: tail6, n ∈ decoded6 := by decide +kernel
  have hzero : start6.1 = 0 := by decide +kernel
  have result := chain_sound h (1306662 / 1000000) (113162 / 100000) (11843 / 100000)
    (22446 / 100000) (by norm_num) tail6 start6 hc (by rw [decoded6_eq]; exact subset)
    (by simp [hzero]) (t := x) (by simpa only [hzero, Rat.cast_zero] using hx)
  simpa only [Rat.cast_div, Rat.cast_ofNat] using result

end Grothe.Lower.SparseOuter
