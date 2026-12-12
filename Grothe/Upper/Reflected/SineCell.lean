import Grothe.Upper.Reflected.Channel

set_option warningAsError true

/-!
# Sine-polynomial cell maps

On each cell of a dyadic radial grid (both coordinates on the same grid, `wideCellFn`), four
integer amplitudes `n₁, …, n₄` define the Laurent polynomial
`V(w) = ∑_{d=1}^{4} n_d (w^d − w^{−d})`, `w = e^{i(α − β)}`, and five integer weights `b₀, …, b₄`
the cell value
`F = e^{iα} · D^{−4} (b₀ D⁴ + b₁ D³ V + b₂ D² V² + b₃ D V³ + b₄ V⁴)`, `D = 2²²`.
`sinePolyCellFn` is this map, written as `2^{−64}` times a `wideCellFn` with 33 modes centred at
15 whose integer Laurent arrays (`sinePolyArr`) are computed from the amplitudes. So the Hermite
coefficients, energies and overlap tables of `wideCellFn` apply to it unchanged.

* `sinePolyCellFn_apply`: the closed form of the map inside the grid.
* The quartic of `research/upper-channels/sources/bridge-codex-0ee5/PROOF.md` §1 is the weight
  vector `(1, 10, 50, 150, 250)` (`sinePolyVal_quartic`): then `F = e^{iα} p(iθ)` with `p = quarticFactor`
  and `θ = (10/D) ∑ n_d Im(w^d)`, and the cell check `10 ∑ |n_d| ≤ D` (`sineAmpOK`) gives
  `|F| ≤ 1` (`norm_quarticCellFn_le`).

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper.Reflected

open MeasureTheory Finset
open Grothe.Upper.Kernel Grothe.Upper.Kernel.WideCell
open scoped ComplexConjugate

noncomputable section

/-! ### 1. Integer coefficient lists as polynomials -/

/-- Evaluation `∑ lᵢ xⁱ`. -/
def lval : List ℤ → ℂ → ℂ
  | [], _ => 0
  | a :: l, x => (a : ℂ) + x * lval l x

end

/-- Coefficientwise sum. -/
def ladd : List ℤ → List ℤ → List ℤ
  | [], m => m
  | a :: l, [] => a :: l
  | a :: l, b :: m => (a + b) :: ladd l m

/-- Scalar multiple. -/
def lsmul (c : ℤ) (l : List ℤ) : List ℤ := l.map (c * ·)

/-- Product (convolution). -/
def lmul : List ℤ → List ℤ → List ℤ
  | [], _ => []
  | a :: l, m => ladd (lsmul a m) (0 :: lmul l m)

/-- Power. -/
def lpow (l : List ℤ) : ℕ → List ℤ
  | 0 => [1]
  | k + 1 => lmul (lpow l k) l

/-- Multiplication by `X^k`. -/
def lshift (k : ℕ) (l : List ℤ) : List ℤ := List.replicate k 0 ++ l

lemma lval_ladd : ∀ (l m : List ℤ) (x : ℂ), lval (ladd l m) x = lval l x + lval m x
  | [], m, x => by simp [ladd, lval]
  | a :: l, [], x => by simp [ladd, lval]
  | a :: l, b :: m, x => by
    simp only [ladd, lval, lval_ladd l m x]; push_cast; ring

lemma lval_lsmul (c : ℤ) : ∀ (l : List ℤ) (x : ℂ), lval (lsmul c l) x = c * lval l x
  | [], x => by simp [lsmul, lval]
  | a :: l, x => by
    have ih := lval_lsmul c l x
    simp only [lsmul, List.map_cons, lval] at ih ⊢
    rw [ih]; push_cast; ring

lemma lval_lmul : ∀ (l m : List ℤ) (x : ℂ), lval (lmul l m) x = lval l x * lval m x
  | [], m, x => by simp [lmul, lval]
  | a :: l, m, x => by
    simp only [lmul, lval_ladd, lval_lsmul, lval, lval_lmul l m x]; push_cast; ring

lemma lval_lpow (l : List ℤ) (x : ℂ) : ∀ k, lval (lpow l k) x = lval l x ^ k
  | 0 => by simp [lpow, lval]
  | k + 1 => by rw [lpow, lval_lmul, lval_lpow l x k, pow_succ]

lemma lval_lshift (l : List ℤ) (x : ℂ) : ∀ k, lval (lshift k l) x = x ^ k * lval l x
  | 0 => by simp [lshift]
  | k + 1 => by
    have ih := lval_lshift l x k
    simp only [lshift, List.replicate_succ, List.cons_append, lval] at ih ⊢
    rw [ih]; push_cast; ring

lemma length_ladd : ∀ l m : List ℤ, (ladd l m).length = max l.length m.length
  | [], m => by simp [ladd]
  | a :: l, [] => by simp [ladd]
  | a :: l, b :: m => by simp [ladd, length_ladd l m, Nat.succ_max_succ]

lemma length_lmul_le {m : List ℤ} (hm : m ≠ []) :
    ∀ l : List ℤ, (lmul l m).length ≤ l.length + m.length - 1
  | [] => by simp [lmul]
  | a :: l => by
    have ih := length_lmul_le hm l
    have hlen : 1 ≤ m.length := List.length_pos_iff.2 hm
    simp only [lmul, length_ladd, lsmul, List.length_map, List.length_cons]
    omega

lemma length_lpow_le {l : List ℤ} (hl : l ≠ []) :
    ∀ k, (lpow l k).length ≤ k * (l.length - 1) + 1
  | 0 => by simp [lpow]
  | k + 1 => by
    have ih := length_lpow_le hl k
    have h := length_lmul_le hl (lpow l k)
    have hlen : 1 ≤ l.length := List.length_pos_iff.2 hl
    rw [lpow]
    calc (lmul (lpow l k) l).length ≤ (lpow l k).length + l.length - 1 := h
      _ ≤ (k + 1) * (l.length - 1) + 1 := by rw [add_mul, one_mul]; omega

lemma length_lshift (k : ℕ) (l : List ℤ) : (lshift k l).length = k + l.length := by
  simp [lshift]

lemma length_lsmul (c : ℤ) (l : List ℤ) : (lsmul c l).length = l.length := by
  simp [lsmul]

noncomputable section

lemma lval_eq_sum : ∀ (l : List ℤ) (N : ℕ) (x : ℂ), l.length ≤ N →
    lval l x = ∑ k ∈ range N, ((l.getD k 0 : ℤ) : ℂ) * x ^ k
  | [], N, x, _ => by simp [lval]
  | a :: l, 0, x, h => by simp at h
  | a :: l, N + 1, x, h => by
    rw [sum_range_succ', lval, lval_eq_sum l N x (by simpa using h), mul_sum]
    simp only [List.getD_cons_succ, List.getD_cons_zero, pow_zero, mul_one, pow_succ]
    rw [add_comm]
    congr 1
    refine sum_congr rfl fun k _ ↦ ?_
    ring

end

/-! ### 2. The sine Laurent polynomial and the cell polynomial -/

/-- `w⁴ ∑_{d=1}^{4} n_d (w^d − w^{−d})` as coefficients of `w⁰, …, w⁸`. -/
def sineList (n1 n2 n3 n4 : ℤ) : List ℤ := [-n4, -n3, -n2, -n1, 0, n1, n2, n3, n4]

/-- The amplitude denominator `D = 2²²`. -/
def ampD : ℤ := 2 ^ 22

/-- `w¹⁶ (b₀ D⁴ + b₁ D³ V + b₂ D² V² + b₃ D V³ + b₄ V⁴)` as coefficients of `w⁰, …, w³²`. -/
def sinePolyList (b0 b1 b2 b3 b4 n1 n2 n3 n4 : ℤ) : List ℤ :=
  let S := sineList n1 n2 n3 n4
  ladd (lshift 16 [b0 * ampD ^ 4])
    (ladd (lshift 12 (lsmul (b1 * ampD ^ 3) S))
      (ladd (lshift 8 (lsmul (b2 * ampD ^ 2) (lpow S 2)))
        (ladd (lshift 4 (lsmul (b3 * ampD) (lpow S 3))) (lsmul b4 (lpow S 4)))))

lemma length_sinePolyList (b0 b1 b2 b3 b4 n1 n2 n3 n4 : ℤ) :
    (sinePolyList b0 b1 b2 b3 b4 n1 n2 n3 n4).length ≤ 33 := by
  have hS : sineList n1 n2 n3 n4 ≠ [] := by simp [sineList]
  have hSl : (sineList n1 n2 n3 n4).length = 9 := rfl
  have h2 := length_lpow_le hS 2
  have h3 := length_lpow_le hS 3
  have h4 := length_lpow_le hS 4
  rw [hSl] at h2 h3 h4
  simp only [sinePolyList, length_ladd, length_lshift, length_lsmul, hSl, List.length_cons,
    List.length_nil]
  omega

noncomputable section

/-- `V(w) = ∑_{d=1}^{4} n_d (w^d − w^{−d})`. -/
def sineV (n1 n2 n3 n4 : ℤ) (w : ℂ) : ℂ :=
  n1 * (w - w⁻¹) + n2 * (w ^ 2 - w⁻¹ ^ 2) + n3 * (w ^ 3 - w⁻¹ ^ 3) + n4 * (w ^ 4 - w⁻¹ ^ 4)

lemma lval_sineList {w : ℂ} (hw : w ≠ 0) (n1 n2 n3 n4 : ℤ) :
    lval (sineList n1 n2 n3 n4) w = w ^ 4 * sineV n1 n2 n3 n4 w := by
  simp only [sineList, lval, sineV]
  push_cast
  field_simp
  ring

/-- The cell value `D^{−4}(b₀ D⁴ + b₁ D³ V + b₂ D² V² + b₃ D V³ + b₄ V⁴)` before the phase. -/
def sinePolyVal (b0 b1 b2 b3 b4 : ℤ) (V : ℂ) : ℂ :=
  ((ampD : ℂ) ^ 4)⁻¹ * (b0 * (ampD : ℂ) ^ 4 + b1 * (ampD : ℂ) ^ 3 * V +
    b2 * (ampD : ℂ) ^ 2 * V ^ 2 + b3 * (ampD : ℂ) * V ^ 3 + b4 * V ^ 4)

lemma lval_sinePolyList {w : ℂ} (hw : w ≠ 0) (b0 b1 b2 b3 b4 n1 n2 n3 n4 : ℤ) :
    lval (sinePolyList b0 b1 b2 b3 b4 n1 n2 n3 n4) w =
      w ^ 16 * ((ampD : ℂ) ^ 4 * sinePolyVal b0 b1 b2 b3 b4 (sineV n1 n2 n3 n4 w)) := by
  have hD : (ampD : ℂ) ≠ 0 := by simp [ampD]
  simp only [sinePolyList, lval_ladd, lval_lshift, lval_lsmul, lval_lpow, lval_sineList hw,
    sinePolyVal, lval]
  field_simp
  push_cast
  ring

/-! ### 3. Coefficient arrays and the map -/

end

/-- Amplitude `n_{d+1}` of a cell (amplitude-major flattening). -/
def ampAt (nCells : ℕ) (nArr : Array Int) (d cell : ℕ) : ℤ := nArr.getD (d * nCells + cell) 0

/-- The Laurent coefficients of a cell. -/
def cellPoly (nCells : ℕ) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ) (cell : ℕ) : List ℤ :=
  sinePolyList b0 b1 b2 b3 b4 (ampAt nCells nArr 0 cell) (ampAt nCells nArr 1 cell)
    (ampAt nCells nArr 2 cell) (ampAt nCells nArr 3 cell)

/-- The real Laurent coefficient arrays of the map, mode-major (`k * nCells + cell`). -/
def sinePolyArr (nCells : ℕ) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ) : Array Int :=
  Array.ofFn (n := 33 * nCells) fun i ↦
    (cellPoly nCells nArr b0 b1 b2 b3 b4 (i.val % nCells)).getD (i.val / nCells) 0

lemma getWideCoeff_sinePolyArr {nCells : ℕ} {nArr : Array Int} {b0 b1 b2 b3 b4 : ℤ}
    {k cell : ℕ} (hk : k < 33) (hc : cell < nCells) :
    getWideCoeff nCells (sinePolyArr nCells nArr b0 b1 b2 b3 b4) k cell =
      (cellPoly nCells nArr b0 b1 b2 b3 b4 cell).getD k 0 := by
  have hidx : k * nCells + cell < 33 * nCells := by nlinarith
  have hmod : (k * nCells + cell) % nCells = cell := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hc]
  have hdiv : (k * nCells + cell) / nCells = k := by
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ (by omega), Nat.div_eq_of_lt hc, zero_add]
  simp only [getWideCoeff, sinePolyArr, Array.getD_eq_getD_getElem?]
  rw [Array.getElem?_eq_getElem (by simpa using hidx), Array.getElem_ofFn]
  simp only [hmod, hdiv, Option.getD_some]

noncomputable section

/-- The sine-polynomial cell map. -/
def sinePolyCellFn (uArr lut : Array ℕ) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ)
    (u : ℂ × ℂ) : ℂ :=
  (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ *
    wideCellFn uArr uArr lut lut 33 15
      (sinePolyArr ((uArr.size - 1) * (uArr.size - 1)) nArr b0 b1 b2 b3 b4) #[] u

theorem measurable_sinePolyCellFn (uArr lut : Array ℕ) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ) :
    Measurable (sinePolyCellFn uArr lut nArr b0 b1 b2 b3 b4) :=
  measurable_const.mul (measurable_wideCellFn _ _ _ _ _ _ _ _)

theorem sinePolyCellFn_rot2 (uArr lut : Array ℕ) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ)
    {c : ℂ} (hc : ‖c‖ = 1) (u : ℂ × ℂ) :
    sinePolyCellFn uArr lut nArr b0 b1 b2 b3 b4 (rot2 c u) =
      c * sinePolyCellFn uArr lut nArr b0 b1 b2 b3 b4 u := by
  simp only [sinePolyCellFn, wideCellFn_rot2 _ _ _ _ _ _ _ _ hc u]
  ring

lemma ph_ne_zero {z : ℂ} (hz : z ≠ 0) : ph z ≠ 0 := by
  unfold ph
  exact div_ne_zero hz (by exact_mod_cast norm_ne_zero_iff.2 hz)

lemma norm_ph_eq_one {z : ℂ} (hz : z ≠ 0) : ‖ph z‖ = 1 := by
  unfold ph
  rw [norm_div, Complex.norm_real, Real.norm_of_nonneg (norm_nonneg _),
    div_self (norm_ne_zero_iff.2 hz)]

lemma conj_mul_self_of_norm_one {z : ℂ} (hz : ‖z‖ = 1) : conj z * z = 1 := by
  rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hz]; simp

/-- **Closed form inside the grid.** With `w = ph u₁ · conj (ph u₂)` and the amplitudes of the cell
of `u`, the map is `ph u₁ · sinePolyVal b (V(w))`. -/
theorem sinePolyCellFn_apply {uArr lut : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (hlut : binLUT256OK uArr lut = true) (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ) {u : ℂ × ℂ}
    (h1 : u.1 ≠ 0) (h2 : u.2 ≠ 0) (h16 : ‖u.1‖ < 6) (h26 : ‖u.2‖ < 6) :
    let nCells := (uArr.size - 1) * (uArr.size - 1)
    let cell := wideCellIdx (uArr.size - 1) lut lut u.1 u.2
    let w := ph u.1 * conj (ph u.2)
    sinePolyCellFn uArr lut nArr b0 b1 b2 b3 b4 u =
      ph u.1 * sinePolyVal b0 b1 b2 b3 b4
        (sineV (ampAt nCells nArr 0 cell) (ampAt nCells nArr 1 cell)
          (ampAt nCells nArr 2 cell) (ampAt nCells nArr 3 cell) w) := by
  intro nCells cell w
  have hb1 := (dyadBin256_spec hu hlut h16).1
  have hb2 := (dyadBin256_spec hu hlut h26).1
  have hcell : cell < nCells := by
    simp only [cell, nCells, wideCellIdx]
    nlinarith
  have hp1 := norm_ph_eq_one h1
  have hp2 := norm_ph_eq_one h2
  have hw1 : ‖w‖ = 1 := by simp [w, hp1, hp2]
  have hw0 : w ≠ 0 := by intro h; rw [h, norm_zero] at hw1; exact zero_ne_one hw1
  have hout : ¬ (u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖) := by
    push Not; exact ⟨h1, h2, h16, h26⟩
  have hsum : ∑ k ∈ range 33, wideCoeffC nCells
        (sinePolyArr nCells nArr b0 b1 b2 b3 b4) #[] k cell * w ^ k =
      (((2 : ℝ) ^ 24 : ℝ) : ℂ)⁻¹ * lval (cellPoly nCells nArr b0 b1 b2 b3 b4 cell) w := by
    rw [lval_eq_sum _ 33 w (by unfold cellPoly; exact length_sinePolyList _ _ _ _ _ _ _ _ _),
      mul_sum]
    refine sum_congr rfl fun k hk ↦ ?_
    rw [wideCoeffC, getWideCoeff_sinePolyArr (mem_range.1 hk) hcell]
    simp [getWideCoeff]
    ring
  unfold sinePolyCellFn wideCellFn
  rw [ite_eq_right hout]
  dsimp only
  rw [hsum, cellPoly, lval_sinePolyList hw0]
  have hD : ((ampD : ℂ) ^ 4) = (((2 : ℝ) ^ 88 : ℝ) : ℂ) := by simp [ampD]; norm_num
  have hcw : conj w ^ 15 * w ^ 16 = w := by
    rw [show w ^ 16 = w ^ 15 * w by ring, ← mul_assoc, ← mul_pow,
      conj_mul_self_of_norm_one hw1, one_pow, one_mul]
  have hphw : ph u.2 * w = ph u.1 := by
    calc ph u.2 * w = ph u.1 * (conj (ph u.2) * ph u.2) := by simp only [w]; ring
      _ = ph u.1 := by rw [conj_mul_self_of_norm_one hp2, mul_one]
  rw [hD]
  calc (((2 : ℝ) ^ 64 : ℝ) : ℂ)⁻¹ * (ph u.2 * conj w ^ 15 *
        ((((2 : ℝ) ^ 24 : ℝ) : ℂ)⁻¹ * (w ^ 16 * ((((2 : ℝ) ^ 88 : ℝ) : ℂ) *
          sinePolyVal b0 b1 b2 b3 b4 (sineV (ampAt nCells nArr 0 cell) (ampAt nCells nArr 1 cell)
            (ampAt nCells nArr 2 cell) (ampAt nCells nArr 3 cell) w)))))
      = (ph u.2 * (conj w ^ 15 * w ^ 16)) * sinePolyVal b0 b1 b2 b3 b4
          (sineV (ampAt nCells nArr 0 cell) (ampAt nCells nArr 1 cell)
            (ampAt nCells nArr 2 cell) (ampAt nCells nArr 3 cell) w) := by
        push_cast; field_simp
    _ = _ := by rw [hcw, hphw]

/-- Outside the grid (or on an axis) the map vanishes. -/
theorem sinePolyCellFn_of_out {uArr lut : Array ℕ} (nArr : Array Int) (b0 b1 b2 b3 b4 : ℤ)
    {u : ℂ × ℂ} (h : u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖) :
    sinePolyCellFn uArr lut nArr b0 b1 b2 b3 b4 u = 0 := by
  unfold sinePolyCellFn wideCellFn
  rw [ite_eq_left h, mul_zero]

/-! ### 4. The quartic map with sixth-order loss -/

/-- On the unit circle `V(w) = 2i ∑ n_d Im(w^d)`. -/
lemma sineV_of_norm_one {w : ℂ} (hw : ‖w‖ = 1) (n1 n2 n3 n4 : ℤ) :
    sineV n1 n2 n3 n4 w =
      2 * Complex.I * ((n1 * (w ^ 1).im + n2 * (w ^ 2).im + n3 * (w ^ 3).im +
        n4 * (w ^ 4).im : ℝ) : ℂ) := by
  have hinv : w⁻¹ = conj w := by
    have h := conj_mul_self_of_norm_one hw
    have hw0 : w ≠ 0 := by intro h0; rw [h0, norm_zero] at hw; exact zero_ne_one hw
    field_simp
    rw [mul_comm]; exact h.symm
  have hd : ∀ d : ℕ, w ^ d - w⁻¹ ^ d = 2 * Complex.I * (((w ^ d).im : ℝ) : ℂ) := fun d ↦ by
    have hc : conj w ^ d = conj (w ^ d) := (map_pow _ _ _).symm
    rw [hinv, hc]
    generalize w ^ d = z
    apply Complex.ext <;> simp
    ring
  simp only [sineV]
  rw [show w - w⁻¹ = w ^ 1 - w⁻¹ ^ 1 by simp, hd 1, hd 2, hd 3, hd 4]
  push_cast
  ring

/-- The weights `(1, 10, 50, 150, 250)` give the quartic
`p(U) = 1 + 2U + 2U² + (6/5)U³ + (2/5)U⁴` at `U = 5V/D`. -/
lemma sinePolyVal_quartic (V : ℂ) :
    sinePolyVal 1 10 50 150 250 V = quarticFactor (5 * V / ampD) := by
  have hD : (ampD : ℂ) ≠ 0 := by simp [ampD]
  simp only [sinePolyVal, quarticFactor]
  field_simp
  push_cast
  ring

/-- The amplitude check `10 ∑_d |n_d| ≤ D` on every cell. -/
def sineAmpOK (nCells : ℕ) (nArr : Array Int) : Bool :=
  (List.range nCells).all fun cell ↦
    decide (10 * (|ampAt nCells nArr 0 cell| + |ampAt nCells nArr 1 cell| +
      |ampAt nCells nArr 2 cell| + |ampAt nCells nArr 3 cell|) ≤ ampD)

lemma abs_im_pow_le {w : ℂ} (hw : ‖w‖ = 1) (d : ℕ) : |(w ^ d).im| ≤ 1 := by
  calc |(w ^ d).im| ≤ ‖w ^ d‖ := Complex.abs_im_le_norm _
    _ = 1 := by rw [norm_pow, hw, one_pow]

/-- **Disk bound of the quartic map** under the amplitude check. -/
theorem norm_quarticCellFn_le {uArr lut : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (hlut : binLUT256OK uArr lut = true) {nArr : Array Int}
    (hamp : sineAmpOK ((uArr.size - 1) * (uArr.size - 1)) nArr = true) (u : ℂ × ℂ) :
    ‖sinePolyCellFn uArr lut nArr 1 10 50 150 250 u‖ ≤ 1 := by
  by_cases hout : u.1 = 0 ∨ u.2 = 0 ∨ 6 ≤ ‖u.1‖ ∨ 6 ≤ ‖u.2‖
  · rw [sinePolyCellFn_of_out nArr _ _ _ _ _ hout, norm_zero]; exact zero_le_one
  push Not at hout
  obtain ⟨h1, h2, h16, h26⟩ := hout
  rw [sinePolyCellFn_apply hu hlut nArr 1 10 50 150 250 h1 h2 h16 h26]
  set nCells := (uArr.size - 1) * (uArr.size - 1)
  set cell := wideCellIdx (uArr.size - 1) lut lut u.1 u.2
  set w := ph u.1 * conj (ph u.2)
  have hw1 : ‖w‖ = 1 := by simp [w, norm_ph_eq_one h1, norm_ph_eq_one h2]
  have hcell : cell < nCells := by
    have hb1 := (dyadBin256_spec hu hlut h16).1
    have hb2 := (dyadBin256_spec hu hlut h26).1
    simp only [cell, nCells, wideCellIdx]
    nlinarith
  have hchk := of_decide_eq_true (List.all_eq_true.1 hamp cell (List.mem_range.2 hcell))
  set a0 := ampAt nCells nArr 0 cell
  set a1 := ampAt nCells nArr 1 cell
  set a2 := ampAt nCells nArr 2 cell
  set a3 := ampAt nCells nArr 3 cell
  set θ : ℝ := 10 / (ampD : ℝ) *
    (a0 * (w ^ 1).im + a1 * (w ^ 2).im + a2 * (w ^ 3).im + a3 * (w ^ 4).im)
  have hU : 5 * sineV a0 a1 a2 a3 w / ampD = (θ : ℂ) * Complex.I := by
    rw [sineV_of_norm_one hw1]
    simp only [θ]
    push_cast
    have hD : (ampD : ℂ) ≠ 0 := by simp [ampD]
    field_simp
    ring
  have hθ : |θ| ≤ 1 := by
    have hDpos : (0 : ℝ) < ampD := by simp [ampD]
    have hchkR : (10 : ℝ) * (|(a0 : ℝ)| + |(a1 : ℝ)| + |(a2 : ℝ)| + |(a3 : ℝ)|) ≤ ampD := by
      exact_mod_cast hchk
    have hsum : |(a0 : ℝ) * (w ^ 1).im + a1 * (w ^ 2).im + a2 * (w ^ 3).im + a3 * (w ^ 4).im| ≤
        |(a0 : ℝ)| + |(a1 : ℝ)| + |(a2 : ℝ)| + |(a3 : ℝ)| := by
      have e : ∀ (a : ℝ) (d : ℕ), |a * (w ^ d).im| ≤ |a| := fun a d ↦ by
        rw [abs_mul]
        exact mul_le_of_le_one_right (abs_nonneg a) (abs_im_pow_le hw1 d)
      calc _ ≤ |(a0 : ℝ) * (w ^ 1).im| + |(a1 : ℝ) * (w ^ 2).im| + |(a2 : ℝ) * (w ^ 3).im| +
            |(a3 : ℝ) * (w ^ 4).im| := by
            refine (abs_add_le _ _).trans ?_
            gcongr
            refine (abs_add_le _ _).trans ?_
            gcongr
            exact abs_add_le _ _
        _ ≤ _ := add_le_add (add_le_add (add_le_add (e _ _) (e _ _)) (e _ _)) (e _ _)
    simp only [θ]
    rw [abs_mul, abs_of_pos (by positivity : (0 : ℝ) < 10 / ampD)]
    rw [div_mul_eq_mul_div, div_le_one hDpos]
    nlinarith
  rw [sinePolyVal_quartic, hU, norm_mul]
  calc ‖ph u.1‖ * ‖quarticFactor (θ * Complex.I)‖ ≤ 1 * 1 :=
        mul_le_mul (norm_ph_le _) (norm_quarticFactor_le hθ) (norm_nonneg _) zero_le_one
    _ = 1 := one_mul 1

theorem memLp_quarticCellFn {uArr lut : Array ℕ} (hu : dyadEdges256OK uArr = true)
    (hlut : binLUT256OK uArr lut = true) {nArr : Array Int}
    (hamp : sineAmpOK ((uArr.size - 1) * (uArr.size - 1)) nArr = true) :
    MemLp (sinePolyCellFn uArr lut nArr 1 10 50 150 250) 2 mu2 :=
  memLp_of_norm_le_one (measurable_sinePolyCellFn _ _ _ _ _ _ _ _)
    (norm_quarticCellFn_le hu hlut hamp)

end

end Grothe.Upper.Reflected
