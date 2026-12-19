/-
Copyright (c) 2026 Alin Galatan. Released under Apache 2.0 license as described in the file LICENSE.
Authors: Alin Galatan
-/
import Haagerup.LagCertificate
import Haagerup.PackedDot

/-!
# Packed overlaps of the reflected cell pair

At the coarser scale, each Laguerre midpoint has magnitude at most 2^260. The
64 × 64 double sum is at most 2^557 in absolute value, including the coefficient
bound 2^25. Thus 576-bit signed lanes suffice for all 251 degrees at once.
The array computation and the packed computation give identical endpoints,
including both rounding errors in each mode.
-/

set_option warningAsError true

namespace Haagerup.ModePacking
open HaagerupKernel.Cell Haagerup.PackedDot

/-- The order-`a` midpoint in cell `i` for degree `n`, at scale 2^192. -/
def coarse (W : ℕ → ℕ → ℕ) (a n i : ℕ) : ℤ :=
  Lag.mid (W a i) n / sh416

/-- Sum of magnitudes of one row of Laguerre midpoints. -/
def lagSum (W : ℕ → ℕ → ℕ) (a n : ℕ) : ℤ :=
  sumInt 64 fun i => Int.ofNat (coarse W a n i).natAbs

/-- The sum and maximum of absolute values over the 4096 cells of one mode. -/
def stats (C : ℕ → ℕ → ℤ) : ℤ × ℤ :=
  (sumInt 64 fun i => sumInt 64 fun j => Int.ofNat (C i j).natAbs,
   maxAbsInt 64 fun i => maxAbsInt 64 (C i))

/-- The two matrix products for a real or imaginary coefficient matrix. -/
def dot (W : ℕ → ℕ → ℕ) (a b : ℕ) (C : ℕ → ℕ → ℤ) (n₁ n₂ : ℕ) : ℤ :=
  bilinear 576 251 64 64 (coarse W a) C (coarse W b) n₁ n₂

/-- Enclose one of the two components, allowing the coefficient statistics to be reused. -/
def component (W : ℕ → ℕ → ℕ) (a b : ℕ) (C : ℕ → ℕ → ℤ) (s : ℤ × ℤ)
    (n₁ n₂ : ℕ) : ℤ × ℤ :=
  let p := dot W a b C n₁ n₂
  let e := s.2 * (64 * lagSum W a n₁ + 64 * lagSum W b n₂) + s.1
  ivDivPosL (p - e, p + e) sh216

/-- The two intervals for mode `idxM`, with one coefficient function per component. -/
def entry (W : ℕ → ℕ → ℕ) (idxM : ℕ) (Cr Ci : ℕ → ℕ → ℤ)
    (n₁ n₂ : ℕ) : (ℤ × ℤ) × (ℤ × ℤ) :=
  let m := (idxM : ℤ) - 17
  let a := m.natAbs
  let b := (1 - m).natAbs
  (component W a b Cr (stats Cr) n₁ n₂, component W a b Ci (stats Ci) n₁ n₂)

private theorem sum_congr {n : ℕ} {f g : ℕ → ℤ} (h : ∀ i < n, f i = g i) :
    sumInt n f = sumInt n g := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [sumInt, sumInt, ih (fun i hi => h i (by omega)), h n (by omega)]

private theorem max_congr {n : ℕ} {f g : ℕ → ℤ} (h : ∀ i < n, f i = g i) :
    maxAbsInt n f = maxAbsInt n g := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [maxAbsInt, maxAbsInt, ih (fun i hi => h i (by omega)), h n (by omega)]

-- Splitting at row boundaries avoids 4096-deep kernel recursion.
private theorem sum_block (rows cols : ℕ) (f : ℕ → ℤ) :
    sumInt (cols * rows) f = sumInt rows fun i => sumInt cols fun j => f (cols * i + j) := by
  have append (a b : ℕ) :
      sumInt (a + b) f = sumInt a f + sumInt b (fun j => f (a+j)) := by
    induction b with
    | zero => simp [sumInt]
    | succ b ih =>
      rw [← Nat.add_assoc, sumInt, ih, sumInt, add_assoc]
  induction rows with
  | zero => simp [sumInt]
  | succ rows ih => rw [Nat.mul_succ, append, ih, sumInt]

private theorem max_nonneg (n : ℕ) (f : ℕ → ℤ) : 0 ≤ maxAbsInt n f := by
  cases n with
  | zero => exact le_rfl
  | succ n => rw [maxAbsInt]; exact le_max_of_le_right (Int.natCast_nonneg _)

private theorem max_block (rows cols : ℕ) (f : ℕ → ℤ) :
    maxAbsInt (cols * rows) f =
      maxAbsInt rows fun i => maxAbsInt cols (fun j => f (cols * i + j)) := by
  have append (a b : ℕ) :
      maxAbsInt (a + b) f = max (maxAbsInt a f) (maxAbsInt b fun j => f (a+j)) := by
    induction b with
    | zero => simp [maxAbsInt, max_eq_left (max_nonneg a f)]
    | succ b ih =>
      rw [← Nat.add_assoc, maxAbsInt, ih, maxAbsInt, max_assoc]
  induction rows with
  | zero => simp [maxAbsInt]
  | succ rows ih =>
    rw [Nat.mul_succ, append, ih, maxAbsInt, Int.ofNat_eq_natCast,
      Int.natCast_natAbs, abs_of_nonneg (max_nonneg cols _)]

private theorem getD_ofFn {α : Type} {n : ℕ} (f : Fin n → α) (i : ℕ) (d : α) (h : i < n) :
    (Array.ofFn f).getD i d = f ⟨i, h⟩ := by
  have he : i < (Array.ofFn f).size := by rw [Array.size_ofFn]; exact h
  simp only [Array.getD, he, ↓reduceDIte]
  exact Array.getElem_ofFn he

attribute [local irreducible] Array.ofFn sumInt maxAbsInt

/-- The two statistics agree with the terms used to bound midpoint error. -/
theorem stats_eq {arr : Array ℤ} {idxM : ℕ} {C : ℕ → ℕ → ℤ}
    (hC : ∀ i < 64, ∀ j < 64, C i j = getCoeff arr idxM (64 * i + j)) :
    stats C =
      (sumInt 4096 (fun c => Int.ofNat (getCoeff arr idxM c).natAbs),
       maxAbsInt 4096 (fun c => getCoeff arr idxM c)) := by
  unfold stats
  rw [show 4096 = 64 * 64 from rfl, sum_block, max_block]
  refine Prod.ext (sum_congr fun i hi => sum_congr fun j hj => ?_)
    (max_congr fun i hi => max_congr fun j hj => hC i hi j hj)
  rw [hC i hi j hj]

variable {W : ℕ → ℕ → ℕ}
    (hw : ∀ a < 19, ∀ i < 64, Lag.stripeOK a i (W a i) = true)

include hw

set_option exponentiation.threshold 1024 in
theorem coarse_bound {a n i : ℕ} (ha : a < 19) (hn : n ≤ 250) (hi : i < 64) :
    |coarse W a n i| ≤ 2 ^ 260 := by
  have h := Lag.coarse_bound (Lag.stripeOK_spec ha hi hn (hw a ha i hi)).2.2
  have hc := Int.ofNat_le.mpr h
  rw [Int.natCast_pow, Nat.cast_ofNat, Int.natCast_natAbs] at hc
  exact hc

private theorem row_value {a n i : ℕ} (ha : a < 19) (hn : n ≤ 250) (hi : i < 64) :
    (((Lag.mAndOk sh832).getD a #[]).getD n (false, #[], 0)).2.1.getD i 0 =
      coarse W a n i := by
  rw [(Lag.mAndOk_spec ha hn (W a) (hw a ha)).2, Lag.checkedRow]
  dsimp only
  rw [getD_ofFn _ i 0 hi]
  rfl

private theorem row_sum {a n : ℕ} (ha : a < 19) (hn : n ≤ 250) :
    (((Lag.mAndOk sh832).getD a #[]).getD n (false, #[], 0)).2.2 = lagSum W a n := by
  rw [(Lag.mAndOk_spec ha hn (W a) (hw a ha)).2, Lag.checkedRow, lagSum]
  dsimp only
  refine sum_congr fun i hi => ?_
  rw [getD_ofFn _ i 0 hi]
  rfl

/-- Packed evaluation recovers the integer double sum before adding its error radius. -/
theorem dot_eq {a b n₁ n₂ : ℕ} (ha : a < 19) (hb : b < 19)
    (h₁ : n₁ ≤ 250) (h₂ : n₂ ≤ 250) (C : ℕ → ℕ → ℤ)
    (hC : ∀ i < 64, ∀ j < 64, |C i j| ≤ 2 ^ 25) :
    dot W a b C n₁ n₂ = sumInt 64 fun j =>
      (sumInt 64 fun i => coarse W a n₁ i * C i j) * coarse W b n₂ j := by
  exact bilinear_eq_of_bounds (bits := 576) (rows := 251) (m := 64) (n := 64)
    (by decide) (coarse W a) C (coarse W b) (i := n₁) (j := n₂) (by omega)
    (fun _ hr _ hi => coarse_bound hw ha (by omega) hi) hC
    (fun _ hj => coarse_bound hw hb h₂ hj) (by decide +kernel)

-- One component of the original array calculation, before packing.
private def arrayComponent (arr : Array ℤ) (idxM a b nr n₁ n₂ : ℕ) : ℤ × ℤ :=
  let maRows := (Lag.mAndOk sh832).getD a #[]
  let mbRows := (Lag.mAndOk sh832).getD b #[]
  let g := Array.ofFn fun r : Fin (nr + 1) =>
    let ma := (maRows.getD r.val (false, #[], 0)).2.1
    Array.ofFn fun j : Fin 64 =>
      sumInt 64 fun i => ma.getD i 0 * getCoeff arr idxM (64 * i + j.val)
  let gr := g.getD n₁ #[]
  let mb := (mbRows.getD n₂ (false, #[], 0)).2.1
  let p := sumInt 64 fun j => gr.getD j 0 * mb.getD j 0
  let sa := (maRows.getD n₁ (false, #[], 0)).2.2
  let sb := (mbRows.getD n₂ (false, #[], 0)).2.2
  let e := maxAbsInt 4096 (fun c => getCoeff arr idxM c) * (64 * sa + 64 * sb) +
    sumInt 4096 (fun c => Int.ofNat (getCoeff arr idxM c).natAbs)
  ivDivPosL (p - e, p + e) sh216

private theorem component_eq {idxM a b nr n₁ n₂ : ℕ} (ha : a < 19) (hb : b < 19)
    (h₁ : n₁ ≤ 250) (h₂ : n₂ ≤ 250) (hr : n₁ ≤ nr)
    {arr : Array ℤ} {C : ℕ → ℕ → ℤ}
    (hC : ∀ i < 64, ∀ j < 64, C i j = getCoeff arr idxM (64 * i + j))
    (hbound : ∀ c < 4096, |getCoeff arr idxM c| ≤ 2 ^ 25) :
    arrayComponent arr idxM a b nr n₁ n₂ = component W a b C (stats C) n₁ n₂ := by
  have hc : ∀ i < 64, ∀ j < 64, |C i j| ≤ 2 ^ 25 := by
    intro i hi j hj
    rw [hC i hi j hj]
    exact hbound _ (by omega)
  let maRows := (Lag.mAndOk sh832).getD a #[]
  let mbRows := (Lag.mAndOk sh832).getD b #[]
  let g := Array.ofFn fun r : Fin (nr + 1) =>
    let ma := (maRows.getD r.val (false, #[], 0)).2.1
    Array.ofFn fun j : Fin 64 =>
      sumInt 64 fun i => ma.getD i 0 * getCoeff arr idxM (64 * i + j.val)
  have hp :
      (sumInt 64 fun j => (g.getD n₁ #[]).getD j 0 *
        (mbRows.getD n₂ (false, #[], 0)).2.1.getD j 0) = dot W a b C n₁ n₂ := by
    rw [dot_eq hw ha hb h₁ h₂ C hc]
    refine sum_congr fun j hj => ?_
    unfold g maRows mbRows
    rw [getD_ofFn _ n₁ #[] (by omega), getD_ofFn _ j 0 hj, row_value hw hb h₂ hj]
    dsimp only
    refine congrArg (· * coarse W b n₂ j) (sum_congr fun i hi => ?_)
    rw [row_value hw ha h₁ hi, hC i hi j hj]
  unfold g maRows mbRows at hp
  unfold arrayComponent component
  dsimp only
  rw [hp, row_sum hw ha h₁, row_sum hw hb h₂, stats_eq hC]

/-- Every legal lookup of the triangular table of reflected overlaps is reproduced by
two signed packed products. The coefficient functions may use any storage layout. -/
theorem modeOverlapsAt_get (cr ci : Array ℤ) {idxM : ℕ} (hM : idxM < 36)
    (Cr Ci : ℕ → ℕ → ℤ)
    (hCr : ∀ i < 64, ∀ j < 64, Cr i j = getCoeff cr idxM (64 * i + j))
    (hCi : ∀ i < 64, ∀ j < 64, Ci i j = getCoeff ci idxM (64 * i + j))
    (hr : ∀ c < 4096, |getCoeff cr idxM c| ≤ 2 ^ 25)
    (hi : ∀ c < 4096, |getCoeff ci idxM c| ≤ 2 ^ 25) :
    let m := (idxM : ℤ) - 17
    let k₀ := (m.natAbs + (1 - m).natAbs - 1) / 2
    ∀ n₁ ≤ 250 - k₀, ∀ n₂ ≤ 250 - k₀ - n₁,
      ((((modeOverlapsAt sh832 sh216 cr ci lagTable1024).2.getD idxM #[]).getD n₁ #[]).getD
        n₂ ((0, 0), (0, 0))) = entry W idxM Cr Ci n₁ n₂ := by
  intro m k₀ n₁ h₁ n₂ h₂
  let a := m.natAbs
  let b := (1 - m).natAbs
  have ha : a < 19 := by omega
  have hb : b < 19 := by omega
  have h₁' : n₁ ≤ 250 := by omega
  have h₂' : n₂ ≤ 250 := by omega
  unfold modeOverlapsAt
  rw [getD_ofFn _ idxM #[] hM]
  dsimp only
  simp only [Int.ofNat_eq_natCast]
  rw [getD_ofFn _ n₁ #[] (show n₁ < 250 - k₀ + 1 by omega),
    getD_ofFn _ n₂ ((0, 0), (0, 0)) (show n₂ < 250 - k₀ + 1 - n₁ by omega)]
  exact Prod.ext (component_eq hw ha hb h₁' h₂' h₁ hCr hr)
    (component_eq hw ha hb h₁' h₂' h₁ hCi hi)

/-- The same identity with the original coefficient statistics left explicit. -/
theorem modeOverlapsAt_get_explicit (cr ci : Array ℤ) {idxM : ℕ} (hM : idxM < 36)
    (Cr Ci : ℕ → ℕ → ℤ)
    (hCr : ∀ i < 64, ∀ j < 64, Cr i j = getCoeff cr idxM (64 * i + j))
    (hCi : ∀ i < 64, ∀ j < 64, Ci i j = getCoeff ci idxM (64 * i + j))
    (hr : ∀ c < 4096, |getCoeff cr idxM c| ≤ 2 ^ 25)
    (hi : ∀ c < 4096, |getCoeff ci idxM c| ≤ 2 ^ 25) :
    let m := (idxM : ℤ) - 17
    let a := m.natAbs
    let b := (1 - m).natAbs
    let k₀ := (a + b - 1) / 2
    ∀ n₁ ≤ 250 - k₀, ∀ n₂ ≤ 250 - k₀ - n₁,
      let part := fun (arr : Array ℤ) (C : ℕ → ℕ → ℤ) =>
        let s := sumInt 4096 fun c => Int.ofNat (getCoeff arr idxM c).natAbs
        let peak := maxAbsInt 4096 fun c => getCoeff arr idxM c
        let p := bilinear 576 251 64 64 (coarse W a) C (coarse W b) n₁ n₂
        let e := peak * (64 * lagSum W a n₁ + 64 * lagSum W b n₂) + s
        ivDivPosL (p - e, p + e) sh216
      ((((modeOverlapsAt sh832 sh216 cr ci lagTable1024).2.getD idxM #[]).getD n₁ #[]).getD
        n₂ ((0, 0), (0, 0))) = (part cr Cr, part ci Ci) := by
  intro m a b k₀ n₁ h₁ n₂ h₂ part
  rw [modeOverlapsAt_get hw cr ci hM Cr Ci hCr hCi hr hi n₁ h₁ n₂ h₂, entry]
  rw [stats_eq hCr, stats_eq hCi]
  rfl

end Haagerup.ModePacking
