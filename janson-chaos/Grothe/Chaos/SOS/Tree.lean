import Grothe.Chaos.SOS.Poly
import Mathlib.Data.Rat.Cast.Defs
import Mathlib.Data.List.GetD
import Mathlib.Basic.Real.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Soundness of rational convex secants, Farkas LP duals, and generic BSP tree covers

Proves real-valued soundness for the computable `secant1D`, `farkasDualGe`, `farkasInfeas`,
`RatBox`, and `BSPTree` definitions in `Grothe/Chaos/SOS/Poly.lean`.
-/

namespace Grothe.Chaos.SOS

/-! ### Section 1: Soundness of exact 1D rational secants -/

lemma secant1D_ge_of_convex {u0 u1 f0 f1 : ℚ} {f : ℝ → ℝ} {u : ℝ}
    (hu0 : (u0 : ℝ) ≤ u) (hu1 : u ≤ (u1 : ℝ))
    (hf0 : f (u0 : ℝ) ≤ (f0 : ℝ)) (hf1 : f (u1 : ℝ) ≤ (f1 : ℝ))
    (hconv : ∀ t ∈ Set.Icc (0 : ℝ) 1,
      f ((1 - t) * (u0 : ℝ) + t * (u1 : ℝ)) ≤ (1 - t) * f (u0 : ℝ) + t * f (u1 : ℝ)) :
    f u ≤ ((secant1D u0 u1 f0 f1).1 : ℝ) + ((secant1D u0 u1 f0 f1).2 : ℝ) * u := by
  unfold secant1D
  by_cases hle : u1 ≤ u0
  · simp only [hle, ↓reduceIte, Rat.cast_zero, zero_mul, add_zero]
    have hleR : (u1 : ℝ) ≤ (u0 : ℝ) := by exact_mod_cast hle
    have hu_eq : u = (u1 : ℝ) := by linarith
    rw [hu_eq]
    exact hf1
  · simp only [hle, ↓reduceIte]
    have hlt : (u0 : ℝ) < (u1 : ℝ) := by exact_mod_cast lt_of_not_ge hle
    have hden : (u1 : ℝ) - (u0 : ℝ) ≠ 0 := (sub_pos.2 hlt).ne'
    set t : ℝ := (u - (u0 : ℝ)) / ((u1 : ℝ) - (u0 : ℝ))
    have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.2 hu0) (sub_pos.2 hlt).le
    have ht1 : t ≤ 1 := (div_le_one (sub_pos.2 hlt)).2 (by linarith)
    have hu_comb : (1 - t) * (u0 : ℝ) + t * (u1 : ℝ) = u := by
      dsimp only [t]; field_simp [hden]; ring
    have h1 := hconv t ⟨ht0, ht1⟩
    rw [hu_comb] at h1
    have h2 : (1 - t) * f (u0 : ℝ) + t * f (u1 : ℝ) ≤ (1 - t) * (f0 : ℝ) + t * (f1 : ℝ) :=
      add_le_add (mul_le_mul_of_nonneg_left hf0 (sub_nonneg.2 ht1))
        (mul_le_mul_of_nonneg_left hf1 ht0)
    have h3 : (1 - t) * (f0 : ℝ) + t * (f1 : ℝ)
        = (((f0 - (f1 - f0) / (u1 - u0) * u0 : ℚ) : ℝ)
            + (((f1 - f0) / (u1 - u0) : ℚ) : ℝ) * u) := by
      push_cast
      dsimp only [t]
      field_simp [hden]
      ring
    linarith

/-! ### Section 2: Soundness of rational Farkas LP duals -/

private lemma foldl_add_eq_sum {α : Type*} (l : List α) (f : α → ℚ) (init : ℚ) :
    l.foldl (fun acc r ↦ acc + f r) init = init + (l.map f).sum := by
  induction l generalizing init with
  | nil => simp
  | cons a t ih =>
    simp only [List.foldl_cons, List.map_cons, List.sum_cons, ih]
    ring

private lemma foldl_finRange_eq_sum {m : ℕ} (f : Fin m → ℚ) :
    (List.finRange m).foldl (fun acc r ↦ acc + f r) 0 = ∑ r : Fin m, f r := by
  rw [foldl_add_eq_sum, zero_add]
  have hnodup : (List.finRange m).Nodup := List.nodup_finRange m
  have hmem : ∀ r : Fin m, r ∈ (List.finRange m).toFinset := fun r ↦
    List.mem_toFinset.2 (List.mem_finRange r)
  have hset : (List.finRange m).toFinset = Finset.univ :=
    Finset.eq_univ_of_forall hmem
  rw [← List.sum_toFinset _ hnodup, hset]

private lemma rat_cast_sum_mul {m : ℕ} (f g : Fin m → ℚ) :
    ((∑ r : Fin m, f r * g r : ℚ) : ℝ) = ∑ r : Fin m, (f r : ℝ) * (g r : ℝ) := by
  simpa only [Rat.coe_castHom] using
    (map_sum (Rat.castHom ℝ) (fun r : Fin m ↦ f r * g r) Finset.univ).trans
      (Finset.sum_congr rfl fun r _ ↦ map_mul (Rat.castHom ℝ) (f r) (g r))

lemma farkasDualGe_sound {m k : ℕ} {A : Fin m → Fin k → ℚ} {b : Fin m → ℚ}
    {scale : ℚ} (hscale : 0 < scale) {y : List Int} {c : Fin k → ℚ}
    (hok : (farkasDualGe A b scale y c).1 = true)
    {x : Fin k → ℝ} (hx_nn : ∀ j, 0 ≤ x j)
    (hfeas : ∀ r : Fin m, ∑ j : Fin k, (A r j : ℝ) * x j ≤ (b r : ℝ)) :
    ∑ j : Fin k, (c j : ℝ) * x j ≤ ((farkasDualGe A b scale y c).2 : ℝ) := by
  unfold farkasDualGe at hok ⊢
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at hok
  rcases hok with ⟨⟨hlen, hy_nn⟩, hcols⟩
  have hy_nonneg : ∀ r : Fin m, (0 : ℝ) ≤ (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ) := by
    intro r
    have hlt : r.1 < y.length := by
      have : y.length = m := by simpa using hlen
      omega
    have hmem : y.getD r.1 0 ∈ y := by
      rw [List.getD_eq_getElem _ _ hlt]
      exact List.getElem_mem hlt
    have hv : (0 : Int) ≤ y.getD r.1 0 := hy_nn _ hmem
    have hq : (0 : ℚ) ≤ (y.getD r.1 0 : ℚ) / scale :=
      div_nonneg (by exact_mod_cast hv) hscale.le
    exact_mod_cast hq
  have hcol_ge : ∀ j : Fin k,
      (c j : ℝ) ≤ ∑ r : Fin m, (A r j : ℝ) * (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ) := by
    intro j
    have hj := hcols j (List.mem_finRange j)
    rw [foldl_finRange_eq_sum] at hj
    have hjR : (c j : ℝ) ≤ ((∑ r : Fin m, A r j * ((y.getD r.1 0 : ℚ) / scale) : ℚ) : ℝ) := by
      exact_mod_cast hj
    rwa [rat_cast_sum_mul] at hjR
  have hub_eq : (((List.finRange m).foldl
      (fun acc r ↦ acc + b r * ((y.getD r.1 0 : ℚ) / scale)) 0 : ℚ) : ℝ)
      = ∑ r : Fin m, (b r : ℝ) * (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ) := by
    rw [foldl_finRange_eq_sum, rat_cast_sum_mul]
  rw [hub_eq]
  calc ∑ j : Fin k, (c j : ℝ) * x j
      ≤ ∑ j : Fin k, (∑ r : Fin m, (A r j : ℝ) * (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ)) * x j :=
        Finset.sum_le_sum fun j _ ↦ mul_le_mul_of_nonneg_right (hcol_ge j) (hx_nn j)
    _ = ∑ r : Fin m, (∑ j : Fin k, (A r j : ℝ) * x j)
          * (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ) := by
        simp_rw [Finset.sum_mul]
        rw [Finset.sum_comm]
        refine Finset.sum_congr rfl fun r _ ↦ ?_
        refine Finset.sum_congr rfl fun j _ ↦ by ring
    _ ≤ ∑ r : Fin m, (b r : ℝ) * (((y.getD r.1 0 : ℚ) / scale : ℚ) : ℝ) :=
        Finset.sum_le_sum fun r _ ↦ mul_le_mul_of_nonneg_right (hfeas r) (hy_nonneg r)

lemma farkasInfeas_sound {m k : ℕ} {A : Fin m → Fin k → ℚ} {b : Fin m → ℚ}
    {scale : ℚ} (hscale : 0 < scale) {y : List Int}
    (hok : farkasInfeas A b scale y = true)
    {x : Fin k → ℝ} (hx_nn : ∀ j, 0 ≤ x j)
    (hfeas : ∀ r : Fin m, ∑ j : Fin k, (A r j : ℝ) * x j ≤ (b r : ℝ)) : False := by
  unfold farkasInfeas at hok
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hok
  have hle := farkasDualGe_sound hscale hok.1 hx_nn hfeas
  have hzero : ∑ j : Fin k, ((0 : ℚ) : ℝ) * x j = 0 := by simp
  rw [hzero] at hle
  have hneg : ((farkasDualGe A b scale y (fun _ ↦ 0)).2 : ℝ) < 0 := by exact_mod_cast hok.2
  linarith

/-! ### Section 3: Real membership and soundness of generic BSP tree covers -/

/-- Membership of a real point `x : Fin n → ℝ` in a rational box. -/
def RatBox.mem {n : ℕ} (B : RatBox n) (x : Fin n → ℝ) : Prop :=
  ∀ i : Fin n, (B.lo i : ℝ) ≤ x i ∧ x i ≤ (B.hi i : ℝ)

lemma RatBox.mem_split {n : ℕ} {B : RatBox n} {ax : Fin n} {mid : ℚ} {x : Fin n → ℝ}
    (hx : B.mem x) : (B.splitLeft ax mid).mem x ∨ (B.splitRight ax mid).mem x := by
  by_cases h : x ax ≤ (mid : ℝ)
  · left
    intro i
    by_cases hi : i = ax
    · subst hi; exact ⟨(hx i).1, by simp [RatBox.splitLeft, h]⟩
    · simp only [RatBox.splitLeft, hi, ↓reduceIte]; exact hx i
  · right
    intro i
    by_cases hi : i = ax
    · subst hi; exact ⟨by simp [RatBox.splitRight]; linarith, (hx i).2⟩
    · simp only [RatBox.splitRight, hi, ↓reduceIte]; exact hx i

/-- Recursive validity predicate for a `BSPTree` covering a root box `B`. -/
def BSPTree.Valid {n : ℕ} {LeafData InfeasData : Type}
    (hLeaf : RatBox n → LeafData → Prop) (hEmpty : RatBox n → InfeasData → Prop) :
    BSPTree n LeafData InfeasData → RatBox n → Prop
  | BSPTree.leaf B' d, B => B' = B ∧ hLeaf B' d
  | BSPTree.empty B' w, B => B' = B ∧ hEmpty B' w
  | BSPTree.split ax mid l r, B =>
    BSPTree.Valid hLeaf hEmpty l (B.splitLeft ax mid) ∧
      BSPTree.Valid hLeaf hEmpty r (B.splitRight ax mid)

/-- Structural induction: if every leaf certifies `P x` on its box and every empty leaf refutes
membership, then `P x` holds on every point `x` in the root box `B`. -/
theorem BSPTree.cover_sound {n : ℕ} {LeafData InfeasData : Type}
    {P : (Fin n → ℝ) → Prop}
    {hLeaf : RatBox n → LeafData → Prop} {hEmpty : RatBox n → InfeasData → Prop}
    (hL : ∀ B d, hLeaf B d → ∀ x, B.mem x → P x)
    (hE : ∀ B w, hEmpty B w → ∀ x, B.mem x → False) :
    ∀ {t : BSPTree n LeafData InfeasData} {B : RatBox n},
      t.Valid hLeaf hEmpty B → ∀ x, B.mem x → P x
  | BSPTree.leaf _ d, _, ⟨rfl, hd⟩, x, hx => hL _ d hd x hx
  | BSPTree.empty _ w, _, ⟨rfl, hw⟩, x, hx => False.elim (hE _ w hw x hx)
  | BSPTree.split ax mid l r, B, ⟨hl, hr⟩, x, hx => by
    rcases B.mem_split (ax := ax) (mid := mid) hx with hxl | hxr
    · exact BSPTree.cover_sound hL hE hl x hxl
    · exact BSPTree.cover_sound hL hE hr x hxr

end Grothe.Chaos.SOS
