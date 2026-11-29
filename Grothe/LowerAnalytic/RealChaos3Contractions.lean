import Grothe.LowerAnalytic.RealChaos3Moments
import Grothe.LowerAnalytic.RadiusCheck
import Grothe.LowerAnalytic.CircularTensor

/-!
# Real Third-Chaos Sixth-Cumulant Bound (`≤ 67 s^{3/2}`) and Exact Iterated-`Γ` Contraction Table

Provides the algebraic and Wiener-chaos contraction inputs for the near-Gaussian (`0 < s ≤ 1/2000`)
closure on `V₃(ℝᵈ)`:

1. **Universal sixth-cumulant upper bound (`Chaos3.real_wick6_le_67`):**
   for unit-variance `Chaos3 F` (`gaussE d (F * F) = 1`),
   `gaussE d (F ^ 6) - 15 - 15 * rcS (gaussE d) F ≤ 67 * rcS (gaussE d) F * √(rcS (gaussE d) F)`.
2. **Finite chaos predicate `IsChaosOf k P` and `wordSum` isometry
   (`IsChaosOf.norm_sq_eq_wordSum`):**
   `k! * E(P * P) = wordSum k (fun u ↦ cw P u ^ 2)`.
3. **Iterated carré-du-champ ladder (`ouL_iterGam`) and explicit inclusion–exclusion chaos
   projections `chaosProjProd j k r A B` (`ℓ = j + k - 2 r`):**
   proves the universal sharp contraction bound
   `E(Π_ℓ(A * B) ^ 2) ≤ ((ℓ.choose (j - r)) ^ 2 * j! * k! / ((r!) ^ 2 * ℓ!)) * E(A ^ 2) * E(B ^ 2)`
   in one structural list induction (`wordSum_maskPick_mul`), together with
   `E(U₂ ^ 4) ≤ 15 * E(U₂ ^ 2) ^ 2` and `E(U₄ ^ 4) ≤ 639 * E(U₄ ^ 2) ^ 2`.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open Finset MvPolynomial Grothe.Lower

namespace Grothe.LowerAnalytic

/-! ### Part 1: Universal Sixth-Cumulant Bound `κ₆(F) ≤ 67 s(F)^{3/2}` -/

private def wick6DiffPoly : List Int :=
  let q : List Int := [36, 0, 54]
  let q3 := pMul (pMul q q) q
  let p6 : List Int := [0, 32400, 9720, 14580]
  pSub (pScale (67 * 67) q3) (pMul p6 p6)

private lemma wick6DiffPoly_ok :
    segOK 6 0 1 (.split .leaf (.split .leaf (.split .leaf .leaf))) wick6DiffPoly = true := by
  decide +kernel

noncomputable section

/-- **Real third-chaos sixth-cumulant upper bound (`≤ 67 s^{3/2}`):**
for every unit-variance `Chaos3 F` (`E(F * F) = 1`),
`E(F ^ 6) - 15 - 15 * rcS E F ≤ 67 * rcS E F * √(rcS E F)`. -/
theorem Chaos3.real_wick6_le_67 {ι : Type*} [Fintype ι] [DecidableEq ι]
    {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    E (F ^ 6) - 15 - 15 * rcS E F ≤ 67 * rcS E F * √(rcS E F) := by
  have hne : F ≠ 0 := by
    intro hz; rw [hz, zero_mul, map_zero] at hF2; norm_num at hF2
  have hs_pos : 0 < rcS E F := hF.rcS_pos_of_ne_zero hE hne
  have hs_eq : rcS E F = 36 * rcM F + 54 * rcU F := hF.rcS_eq hE
  have hu_le_m : rcU F ≤ rcM F := rcU_le_rcM (F := F)
  have hu_nn : 0 ≤ rcU F := rcU_nonneg (F := F)
  have hm_pos : 0 < rcM F := by linarith only [hs_pos, hs_eq, hu_le_m]
  have hsm_pos : 0 < √(rcM F) := Real.sqrt_pos.mpr hm_pos
  obtain ⟨x, hx_def⟩ : ∃ x : ℝ, x = √(rcU F) / √(rcM F) := ⟨_, rfl⟩
  have hx0 : 0 ≤ x := hx_def ▸ div_nonneg (Real.sqrt_nonneg _) hsm_pos.le
  have hx1 : x ≤ 1 := hx_def ▸ (div_le_one hsm_pos).2 (Real.sqrt_le_sqrt hu_le_m)
  have hx2 : x ^ 2 = rcU F / rcM F := by
    simp only [hx_def, div_pow, Real.sq_sqrt hu_nn, Real.sq_sqrt hm_pos.le]
  have hu_eq : rcU F = rcM F * x ^ 2 := by rw [hx2]; field_simp [hm_pos.ne']
  have hsu_eq : √(rcU F) = √(rcM F) * x := by simp only [hx_def]; field_simp [hsm_pos.ne']
  have hs_mq : rcS E F = rcM F * (36 + 54 * x ^ 2) := by rw [hs_eq, hu_eq]; ring
  have hq_nn : 0 ≤ 36 + 54 * x ^ 2 := by positivity
  have hss_eq : rcS E F * √(rcS E F)
      = (rcM F * √(rcM F)) * ((36 + 54 * x ^ 2) * √(36 + 54 * x ^ 2)) := by
    rw [hs_mq, Real.sqrt_mul hm_pos.le]
    ring
  have hbern := segOK_sound Nat.zero_lt_one wick6DiffPoly_ok (x := x)
    (by norm_num; exact hx0) (by norm_num; exact hx1)
  have hpoly_ev : evalInt wick6DiffPoly x
      = (67 : ℝ) ^ 2 * (36 + 54 * x ^ 2) ^ 3
        - (32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3) ^ 2 := by
    simp only [wick6DiffPoly, evalInt_sub, evalInt_scale, evalInt_mul, evalInt_cons, evalInt_nil]
    ring
  rw [hpoly_ev] at hbern
  have hp_le : 32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3
      ≤ 67 * ((36 + 54 * x ^ 2) * √(36 + 54 * x ^ 2)) := by
    have hrhs_nn : 0 ≤ 67 * ((36 + 54 * x ^ 2) * √(36 + 54 * x ^ 2)) := by positivity
    have hrhs_sq : (67 * ((36 + 54 * x ^ 2) * √(36 + 54 * x ^ 2))) ^ 2
        = (67 : ℝ) ^ 2 * (36 + 54 * x ^ 2) ^ 3 := by
      rw [mul_pow, mul_pow, Real.sq_sqrt hq_nn]; ring
    nlinarith only [hbern, hrhs_nn, hrhs_sq,
      sq_nonneg (67 * ((36 + 54 * x ^ 2) * √(36 + 54 * x ^ 2))
        - (32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3))]
  have hw6 := hF.real_wick6_le hE hF2
  have ht3_nn : 0 ≤ rcT3 F := rcT3_nonneg (F := F)
  have hterm_eq : 32400 * rcM F * √(rcU F) + 9720 * rcU F * √(rcM F) + 14580 * rcU F * √(rcU F)
      = (rcM F * √(rcM F)) * (32400 * x + 9720 * x ^ 2 + 14580 * x ^ 3) := by
    rw [hsu_eq, hu_eq]; ring
  have hmul := mul_le_mul_of_nonneg_left hp_le (mul_nonneg hm_pos.le hsm_pos.le)
  rw [← hterm_eq] at hmul
  rw [mul_assoc 67, hss_eq]
  linarith only [hw6, ht3_nn, hmul]

/-! ### Part 2: `wordSum`, `wordPolySum`, and Leibniz Boolean-Mask Calculus -/

private lemma list_map_C_sum {ι : Type*} :
    ∀ l : List ℝ, (l.map (C : ℝ → MvPolynomial ι ℝ)).sum = C l.sum
  | [] => (map_zero C).symm
  | a :: as => by simp only [List.map_cons, List.sum_cons, list_map_C_sum as, map_add]

private lemma pderiv_list_sum {ι : Type*} (j : ι) :
    ∀ l : List (MvPolynomial ι ℝ), pderiv j l.sum = (l.map (pderiv j)).sum
  | [] => map_zero _
  | p :: ps => by simp only [List.sum_cons, List.map_cons, map_add, pderiv_list_sum j ps]

private lemma list_sum_map_add {α β : Type*} [AddCommMonoid β] (f g : α → β) :
    ∀ l : List α, (l.map fun m ↦ f m + g m).sum = (l.map f).sum + (l.map g).sum
  | [] => by simp
  | m :: ms => by
      simp only [List.map_cons, List.sum_cons, list_sum_map_add f g ms]
      abel

section pure_word

variable {ι : Type*}

lemma dw_append (P : MvPolynomial ι ℝ) : ∀ v u : List ι, dw (dw P u) v = dw P (v ++ u)
  | [], _ => rfl
  | j :: v, u => by simp only [dw_cons, List.cons_append, dw_append P v u]

lemma dw_C_ne_nil (c : ℝ) : ∀ v : List ι, v ≠ [] → dw (C c : MvPolynomial ι ℝ) v = 0
  | [], h => absurd rfl h
  | [j], _ => by simp [dw]
  | j :: k :: v, _ => by
    rw [dw_cons, dw_C_ne_nil c (k :: v) (List.cons_ne_nil k v), map_zero]

lemma dw_zero_poly : ∀ u : List ι, dw (0 : MvPolynomial ι ℝ) u = 0
  | [] => rfl
  | _ :: u => by rw [dw_cons, dw_zero_poly u, map_zero]

lemma dw_add_poly (P Q : MvPolynomial ι ℝ) : ∀ u : List ι, dw (P + Q) u = dw P u + dw Q u
  | [] => rfl
  | _ :: u => by rw [dw_cons, dw_cons, dw_cons, dw_add_poly P Q u, map_add]

lemma dw_sub_poly (P Q : MvPolynomial ι ℝ) : ∀ u : List ι, dw (P - Q) u = dw P u - dw Q u
  | [] => rfl
  | _ :: u => by rw [dw_cons, dw_cons, dw_cons, dw_sub_poly P Q u, map_sub]

lemma dw_C_mul_poly (c : ℝ) (P : MvPolynomial ι ℝ) :
    ∀ u : List ι, dw (C c * P) u = C c * dw P u
  | [] => rfl
  | _ :: u => by rw [dw_cons, dw_cons, dw_C_mul_poly c P u, pderiv_C_mul]

lemma dw_finset_sum {α : Type*} (s : Finset α) (g : α → MvPolynomial ι ℝ) :
    ∀ u : List ι, dw (∑ a ∈ s, g a) u = ∑ a ∈ s, dw (g a) u
  | [] => rfl
  | _ :: u => by rw [dw_cons, dw_finset_sum s g u, map_sum]; rfl

/-- All boolean vectors of exact length `n`. -/
def bvecs : ℕ → List (List Bool)
  | 0 => [[]]
  | n + 1 => (bvecs n).map (true :: ·) ++ (bvecs n).map (false :: ·)

/-- Subword of `u` picked by positions where `m` equals `flag`. -/
def maskPick (flag : Bool) : List ι → List Bool → List ι
  | [], _ => []
  | _, [] => []
  | j :: u, b :: m => if b == flag then j :: maskPick flag u m else maskPick flag u m

lemma bvecs_mem_length : ∀ {n : ℕ} {m : List Bool}, m ∈ bvecs n → m.length = n
  | 0, m, hm => by simp only [bvecs, List.mem_singleton] at hm; subst hm; rfl
  | n + 1, _, hm => by
    simp only [bvecs, List.mem_append, List.mem_map] at hm
    rcases hm with ⟨m', hm', rfl⟩ | ⟨m', hm', rfl⟩ <;> simp [bvecs_mem_length hm']

lemma maskPick_length : ∀ {u : List ι} {m : List Bool}, m.length = u.length →
    (maskPick true u m).length = m.count true ∧ (maskPick false u m).length = m.count false
  | [], [], _ => by simp [maskPick]
  | _ :: _, b :: _, h => by
    simp only [List.length_cons, Nat.add_right_cancel_iff] at h
    obtain ⟨ihT, ihF⟩ := maskPick_length h
    cases b <;> simp [maskPick, ihT, ihF]

lemma count_true_add_false : ∀ m : List Bool, m.count true + m.count false = m.length
  | [] => rfl
  | true :: m => by have ih := count_true_add_false m; simp; omega
  | false :: m => by have ih := count_true_add_false m; simp; omega

/-- Iterated Leibniz rule along an arbitrary word `u : List ι`. -/
lemma dw_mul_eq_bvecs (A B : MvPolynomial ι ℝ) : ∀ u : List ι,
    dw (A * B) u = ((bvecs u.length).map fun m ↦
      dw A (maskPick true u m) * dw B (maskPick false u m)).sum
  | [] => by simp [bvecs, maskPick]
  | j :: u => by
    rw [dw_cons, dw_mul_eq_bvecs A B u, pderiv_list_sum, List.map_map]
    simp only [bvecs, List.length_cons, List.map_append, List.sum_append, List.map_map,
      Function.comp_def, maskPick, beq_self_eq_true, ↓reduceIte, Bool.false_beq, Bool.true_beq,
      pderiv_mul, ← dw_cons]
    exact list_sum_map_add _ _ (bvecs u.length)

end pure_word

/-- Masks of length `n` with exactly `p` `true` entries. -/
def bvecsK (n p : ℕ) : List (List Bool) :=
  (bvecs n).filter (fun m ↦ m.count true == p)

lemma bvecsK_length : ∀ n p : ℕ, (bvecsK n p).length = n.choose p
  | 0, 0 => rfl
  | 0, p + 1 => rfl
  | n + 1, 0 => by
    simp only [bvecsK, bvecs, List.filter_append, List.filter_map, Function.comp_def,
      Nat.choose_zero_right]
    have h1 : List.filter (fun m : List Bool ↦ (true :: m).count true == 0) (bvecs n) = [] := by
      rw [List.filter_eq_nil_iff]
      intro m _; simp
    have h2 : List.filter (fun m : List Bool ↦ (false :: m).count true == 0) (bvecs n)
        = bvecsK n 0 := rfl
    rw [h1, h2]; simp [bvecsK_length n 0]
  | n + 1, p + 1 => by
    simp only [bvecsK, bvecs, List.filter_append, List.filter_map, Function.comp_def,
      Nat.choose_succ_succ]
    have h1 : List.filter (fun m : List Bool ↦ (true :: m).count true == p + 1) (bvecs n)
        = bvecsK n p := by
      unfold bvecsK
      exact List.filter_congr fun m _ ↦ by simp
    have h2 : List.filter (fun m : List Bool ↦ (false :: m).count true == p + 1) (bvecs n)
        = bvecsK n (p + 1) := rfl
    rw [h1, h2, List.length_append, List.length_map, List.length_map,
      bvecsK_length n p, bvecsK_length n (p + 1)]

section contractions

variable {ι : Type*} [Fintype ι]

/-- Nested sum over all words `u : List ι` of exact length `n`. -/
def wordSum : ℕ → (List ι → ℝ) → ℝ
  | 0, f => f []
  | n + 1, f => ∑ i : ι, wordSum n (fun u ↦ f (i :: u))

/-- Nested polynomial sum over all words `u : List ι` of exact length `n`. -/
def wordPolySum : ℕ → (List ι → MvPolynomial ι ℝ) → MvPolynomial ι ℝ
  | 0, f => f []
  | n + 1, f => ∑ i : ι, wordPolySum n (fun u ↦ f (i :: u))

lemma wordSum_congr {n : ℕ} {f g : List ι → ℝ} (h : ∀ u, u.length = n → f u = g u) :
    wordSum n f = wordSum n g := by
  induction n generalizing f g with
  | zero => exact h [] rfl
  | succ n ih =>
    simp only [wordSum]
    exact Finset.sum_congr rfl fun i _ ↦ ih fun u hu ↦ h (i :: u) (by simp [hu])

lemma wordPolySum_congr {n : ℕ} {f g : List ι → MvPolynomial ι ℝ}
    (h : ∀ u, u.length = n → f u = g u) :
    wordPolySum n f = wordPolySum n g := by
  induction n generalizing f g with
  | zero => exact h [] rfl
  | succ n ih =>
    simp only [wordPolySum]
    exact Finset.sum_congr rfl fun i _ ↦ ih fun u hu ↦ h (i :: u) (by simp [hu])

lemma wordPolySum_zero (n : ℕ) : wordPolySum (ι := ι) n (fun _ ↦ 0) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [wordPolySum, ih]

lemma wordSum_zero (n : ℕ) : wordSum (ι := ι) n (fun _ ↦ 0) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [wordSum, ih]

lemma wordSum_add (n : ℕ) (f g : List ι → ℝ) :
    wordSum n (fun u ↦ f u + g u) = wordSum n f + wordSum n g := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih => simp only [wordSum, ih, Finset.sum_add_distrib]

lemma wordPolySum_add (n : ℕ) (f g : List ι → MvPolynomial ι ℝ) :
    wordPolySum n (fun u ↦ f u + g u) = wordPolySum n f + wordPolySum n g := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, ih, Finset.sum_add_distrib]

lemma wordPolySum_sub (n : ℕ) (f g : List ι → MvPolynomial ι ℝ) :
    wordPolySum n (fun u ↦ f u - g u) = wordPolySum n f - wordPolySum n g := by
  induction n generalizing f g with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, ih, Finset.sum_sub_distrib]

lemma wordPolySum_C_mul (n : ℕ) (c : ℝ) (f : List ι → MvPolynomial ι ℝ) :
    wordPolySum n (fun u ↦ C c * f u) = C c * wordPolySum n f := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, ih, ← Finset.mul_sum]

lemma wordPolySum_C (n : ℕ) (f : List ι → ℝ) :
    wordPolySum n (fun u ↦ (C (f u) : MvPolynomial ι ℝ)) = C (wordSum n f) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, wordSum, ih, map_sum]

lemma wordSum_const_mul (n : ℕ) (c : ℝ) (f : List ι → ℝ) :
    wordSum n (fun u ↦ c * f u) = c * wordSum n f := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordSum, ih, ← Finset.mul_sum]

lemma wordSum_nonneg {n : ℕ} {f : List ι → ℝ} (hf : ∀ u, u.length = n → 0 ≤ f u) :
    0 ≤ wordSum n f := by
  induction n generalizing f with
  | zero => exact hf [] rfl
  | succ n ih =>
    simp only [wordSum]
    exact Finset.sum_nonneg fun i _ ↦ ih fun u hu ↦ hf (i :: u) (by simp [hu])

lemma wordSum_le {n : ℕ} {f g : List ι → ℝ} (h : ∀ u, u.length = n → f u ≤ g u) :
    wordSum n f ≤ wordSum n g := by
  have hsub : 0 ≤ wordSum n (fun u ↦ g u - f u) :=
    wordSum_nonneg fun u hu ↦ sub_nonneg.mpr (h u hu)
  have heq : wordSum n g = wordSum n f + wordSum n (fun u ↦ g u - f u) := by
    rw [← wordSum_add]; exact wordSum_congr fun _ _ ↦ by ring
  linarith only [hsub, heq]

lemma wordSum_finset_sum {α : Type*} (s : Finset α) (n : ℕ) (f : α → List ι → ℝ) :
    wordSum n (fun u ↦ ∑ a ∈ s, f a u) = ∑ a ∈ s, wordSum n (fun u ↦ f a u) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordSum, ih]; exact Finset.sum_comm

lemma wordPolySum_finset_sum {α : Type*} (s : Finset α) (n : ℕ)
    (f : α → List ι → MvPolynomial ι ℝ) :
    wordPolySum n (fun u ↦ ∑ a ∈ s, f a u) = ∑ a ∈ s, wordPolySum n (fun u ↦ f a u) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, ih]; exact Finset.sum_comm

lemma wordSum_list_sum {α : Type*} (l : List α) (n : ℕ) (f : α → List ι → ℝ) :
    wordSum n (fun u ↦ (l.map fun a ↦ f a u).sum) = (l.map fun a ↦ wordSum n (f a)).sum := by
  induction l with
  | nil => simpa using wordSum_zero (ι := ι) n
  | cons a rest ih => simp only [List.map_cons, List.sum_cons, wordSum_add, ih]

lemma gE_wordPolySum (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (n : ℕ)
    (f : List ι → MvPolynomial ι ℝ) :
    E (wordPolySum n f) = wordSum n (fun u ↦ E (f u)) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, wordSum, map_sum, ih]

lemma ouL_wordPolySum (n : ℕ) (f : List ι → MvPolynomial ι ℝ) :
    ouL (wordPolySum n f) = wordPolySum n (fun u ↦ ouL (f u)) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, map_sum, ih]

lemma pderiv_wordPolySum (k : ι) (n : ℕ) (f : List ι → MvPolynomial ι ℝ) :
    pderiv k (wordPolySum n f) = wordPolySum n (fun u ↦ pderiv k (f u)) := by
  induction n generalizing f with
  | zero => rfl
  | succ n ih => simp only [wordPolySum, map_sum, ih]

lemma dw_wordPolySum : ∀ (v : List ι) (n : ℕ) (f : List ι → MvPolynomial ι ℝ),
    dw (wordPolySum n f) v = wordPolySum n (fun u ↦ dw (f u) v)
  | [], _, _ => rfl
  | k :: v, n, f => by simp only [dw_cons, dw_wordPolySum v n f, pderiv_wordPolySum]

/-- Cauchy–Schwarz for `wordSum r`: `(wordSum r (f * g))² ≤ wordSum r (f²) * wordSum r (g²)`. -/
lemma wordSum_mul_sq_le (r : ℕ) (f g : List ι → ℝ) :
    wordSum r (fun u ↦ f u * g u) ^ 2
      ≤ wordSum r (fun u ↦ f u ^ 2) * wordSum r (fun u ↦ g u ^ 2) := by
  induction r generalizing f g with
  | zero => simp only [wordSum]; ring_nf; exact le_rfl
  | succ r ih =>
    simp only [wordSum]
    set A : ι → ℝ := fun i ↦ √(wordSum r fun u ↦ f (i :: u) ^ 2)
    set B : ι → ℝ := fun i ↦ √(wordSum r fun u ↦ g (i :: u) ^ 2)
    have hterm : ∀ i : ι, |wordSum r fun u ↦ f (i :: u) * g (i :: u)| ≤ A i * B i := fun i ↦ by
      have hf0 : 0 ≤ wordSum r fun u ↦ f (i :: u) ^ 2 := wordSum_nonneg fun _ _ ↦ sq_nonneg _
      have hg0 : 0 ≤ wordSum r fun u ↦ g (i :: u) ^ 2 := wordSum_nonneg fun _ _ ↦ sq_nonneg _
      have hsq : |wordSum r fun u ↦ f (i :: u) * g (i :: u)| ^ 2 ≤ (A i * B i) ^ 2 := by
        rw [sq_abs, mul_pow, Real.sq_sqrt hf0, Real.sq_sqrt hg0]
        exact ih _ _
      have hab : 0 ≤ A i * B i := mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      nlinarith only [hsq, hab, abs_nonneg (wordSum r fun u ↦ f (i :: u) * g (i :: u)),
        sq_nonneg (A i * B i - |wordSum r fun u ↦ f (i :: u) * g (i :: u)|)]
    have hsum_le : |∑ i : ι, wordSum r fun u ↦ f (i :: u) * g (i :: u)| ≤ ∑ i : ι, A i * B i :=
      (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun i _ ↦ hterm i)
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι) A B
    have hA2 : (∑ i : ι, A i ^ 2) = ∑ i : ι, wordSum r fun u ↦ f (i :: u) ^ 2 :=
      Finset.sum_congr rfl fun i _ ↦ Real.sq_sqrt (wordSum_nonneg fun _ _ ↦ sq_nonneg _)
    have hB2 : (∑ i : ι, B i ^ 2) = ∑ i : ι, wordSum r fun u ↦ g (i :: u) ^ 2 :=
      Finset.sum_congr rfl fun i _ ↦ Real.sq_sqrt (wordSum_nonneg fun _ _ ↦ sq_nonneg _)
    rw [hA2, hB2] at hcs
    have h1 : (∑ i : ι, wordSum r fun u ↦ f (i :: u) * g (i :: u)) ^ 2
        ≤ (∑ i : ι, A i * B i) ^ 2 := by
      rw [← sq_abs (∑ i : ι, wordSum r fun u ↦ f (i :: u) * g (i :: u))]
      exact pow_le_pow_left₀ (abs_nonneg _) hsum_le 2
    exact h1.trans hcs

/-- Cauchy–Schwarz for `List.sum`: `(xs.sum)² ≤ xs.length * (xs.map (· ^ 2)).sum`. -/
lemma list_sum_sq_le (xs : List ℝ) :
    xs.sum ^ 2 ≤ (xs.length : ℝ) * (xs.map (· ^ 2)).sum := by
  induction xs with
  | nil => simp
  | cons a rest ih =>
    simp only [List.sum_cons, List.length_cons, List.map_cons, Nat.cast_add, Nat.cast_one]
    have hdiff : 0 ≤ (rest.length : ℝ) * a ^ 2 - 2 * a * rest.sum + (rest.map (· ^ 2)).sum := by
      have h1 : rest.sum ^ 2 ≤ (rest.length : ℝ) * (rest.map (· ^ 2)).sum := ih
      rcases rest.length.eq_zero_or_pos with h0 | hpos
      · have hemp : rest = [] := List.eq_nil_of_length_eq_zero h0
        subst hemp; simp
      · have hlen : 0 < (rest.length : ℝ) := Nat.cast_pos.mpr hpos
        have hmul : 0 ≤ (rest.length : ℝ)
            * ((rest.length : ℝ) * a ^ 2 - 2 * a * rest.sum + (rest.map (· ^ 2)).sum) := by
          have hid : (rest.length : ℝ)
              * ((rest.length : ℝ) * a ^ 2 - 2 * a * rest.sum + (rest.map (· ^ 2)).sum)
              = ((rest.length : ℝ) * a - rest.sum) ^ 2
                + ((rest.length : ℝ) * (rest.map (· ^ 2)).sum - rest.sum ^ 2) := by ring
          rw [hid]
          exact add_nonneg (sq_nonneg _) (sub_nonneg.mpr h1)
        exact nonneg_of_mul_nonneg_right hmul hlen
    nlinarith only [ih, hdiff]

/-! ### Boolean Masks for Iterated Leibniz Rule `dw (A * B) u` -/

/-- Structural factorization of `wordSum` along any fixed boolean mask `m`. -/
lemma wordSum_maskPick_mul (g₁ g₂ : List ι → ℝ) : ∀ m : List Bool,
    wordSum m.length (fun u ↦ g₁ (maskPick true u m) * g₂ (maskPick false u m))
      = wordSum (m.count true) g₁ * wordSum (m.count false) g₂
  | [] => by simp [wordSum, maskPick]
  | true :: m => by
    simp only [List.length_cons, List.count_cons_self,
      show (true :: m).count false = m.count false by simp, wordSum]
    have hstep : ∀ i : ι,
        wordSum m.length (fun u ↦ g₁ (maskPick true (i :: u) (true :: m))
            * g₂ (maskPick false (i :: u) (true :: m)))
          = wordSum (m.count true) (fun u₁ ↦ g₁ (i :: u₁)) * wordSum (m.count false) g₂ :=
      fun i ↦ wordSum_maskPick_mul (fun u₁ ↦ g₁ (i :: u₁)) g₂ m
    simp only [hstep, ← Finset.sum_mul]
  | false :: m => by
    simp only [List.length_cons, List.count_cons_self,
      show (false :: m).count true = m.count true by simp, wordSum]
    have hstep : ∀ i : ι,
        wordSum m.length (fun u ↦ g₁ (maskPick true (i :: u) (false :: m))
            * g₂ (maskPick false (i :: u) (false :: m)))
          = wordSum (m.count true) g₁ * wordSum (m.count false) (fun u₂ ↦ g₂ (i :: u₂)) :=
      fun i ↦ wordSum_maskPick_mul g₁ (fun u₂ ↦ g₂ (i :: u₂)) m
    simp only [hstep, ← Finset.mul_sum]

/-! ### Part 3: `IsChaosOf k P` and Iterated-`Γ` Contraction Bounds -/

/-- `P` lies in the `k`-th Wiener chaos: `ouL P = -k P` and all `k`-th partial derivatives of `P`
are constants. -/
structure IsChaosOf (k : ℕ) (P : MvPolynomial ι ℝ) : Prop where
  eig : ouL P = -(C (k : ℝ) * P)
  dw_const : ∀ w : List ι, w.length = k → ∃ t : ℝ, dw P w = C t

lemma IsChaosOf.dw_eq_C_cw {k : ℕ} {P : MvPolynomial ι ℝ} (hP : IsChaosOf k P)
    {w : List ι} (hw : w.length = k) : dw P w = C (cw P w) := by
  obtain ⟨t, ht⟩ := hP.dw_const w hw
  simp only [cw, ht, constantCoeff_C]

lemma IsChaosOf.dw_eq_zero {k : ℕ} {P : MvPolynomial ι ℝ} (hP : IsChaosOf k P)
    {w : List ι} (hw : k < w.length) : dw P w = 0 := by
  have hdrop : (w.drop (w.length - k)).length = k := by simp; omega
  have htake : w.take (w.length - k) ≠ [] := by
    intro h; have := congr_arg List.length h; simp at this; omega
  rw [← List.take_append_drop (w.length - k) w, ← dw_append,
    hP.dw_eq_C_cw hdrop, dw_C_ne_nil _ _ htake]

lemma IsChaosOf.ouL_dw [DecidableEq ι] {k : ℕ} {P : MvPolynomial ι ℝ}
    (hP : IsChaosOf k P) (w : List ι) :
    ouL (dw P w) = -(C ((k : ℝ) - (w.length : ℝ)) * dw P w) := by
  induction w with
  | nil => simp [hP.eig]
  | cons j w ih =>
    rw [dw_cons, Grothe.LowerAnalytic.ouL_pderiv, ih, map_neg, pderiv_C_mul,
      List.length_cons, Nat.cast_succ,
      show (k : ℝ) - ((w.length : ℝ) + 1) = ((k : ℝ) - (w.length : ℝ)) - 1 by ring]
    simp only [map_sub, map_one]; ring

lemma IsChaosOf.zero (k : ℕ) : IsChaosOf k (0 : MvPolynomial ι ℝ) where
  eig := by simp
  dw_const w _ := ⟨0, by rw [dw_zero_poly, map_zero]⟩

lemma IsChaosOf.add {k : ℕ} {P Q : MvPolynomial ι ℝ} (hP : IsChaosOf k P) (hQ : IsChaosOf k Q) :
    IsChaosOf k (P + Q) where
  eig := by rw [map_add, hP.eig, hQ.eig]; ring
  dw_const w hw := by
    obtain ⟨s, hs⟩ := hP.dw_const w hw
    obtain ⟨t, ht⟩ := hQ.dw_const w hw
    exact ⟨s + t, by rw [dw_add_poly, hs, ht, map_add]⟩

lemma IsChaosOf.sub {k : ℕ} {P Q : MvPolynomial ι ℝ} (hP : IsChaosOf k P) (hQ : IsChaosOf k Q) :
    IsChaosOf k (P - Q) where
  eig := by rw [map_sub, hP.eig, hQ.eig]; ring
  dw_const w hw := by
    obtain ⟨s, hs⟩ := hP.dw_const w hw
    obtain ⟨t, ht⟩ := hQ.dw_const w hw
    exact ⟨s - t, by rw [dw_sub_poly, hs, ht, map_sub]⟩

lemma IsChaosOf.const_mul {k : ℕ} {P : MvPolynomial ι ℝ} (hP : IsChaosOf k P) (c : ℝ) :
    IsChaosOf k (C c * P) where
  eig := by rw [ouL_C_mul, hP.eig]; ring
  dw_const w hw := by
    obtain ⟨t, ht⟩ := hP.dw_const w hw
    exact ⟨c * t, by rw [dw_C_mul_poly, ht, C_mul]⟩

/-- Wiener–Itô norm isometry: `k! * E(P * P) = wordSum k (fun w ↦ cw P w ^ 2)`. -/
lemma IsChaosOf.norm_sq_eq_wordSum [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {k : ℕ} {P : MvPolynomial ι ℝ} (hP : IsChaosOf k P) :
    (k.factorial : ℝ) * E (P * P) = wordSum k (fun w ↦ cw P w ^ 2) := by
  have hstep : ∀ t : ℕ, t < k →
      ((k - t : ℕ) : ℝ) * wordSum t (fun w ↦ E (dw P w * dw P w))
        = wordSum (t + 1) (fun w ↦ E (dw P w * dw P w)) := fun t ht ↦ by
    rw [← wordSum_const_mul]
    have hpt : ∀ w : List ι, w.length = t →
        ((k - t : ℕ) : ℝ) * E (dw P w * dw P w)
          = ∑ i : ι, E (dw P (i :: w) * dw P (i :: w)) := fun w hw ↦ by
      have h1 := gE_mul_ouL hE (dw P w) (dw P w)
      have hcast : (k : ℝ) - (w.length : ℝ) = ((k - t : ℕ) : ℝ) := by
        rw [hw, Nat.cast_sub ht.le]
      rw [hP.ouL_dw, hcast,
        show dw P w * -(C ((k - t : ℕ) : ℝ) * dw P w)
          = -(C ((k - t : ℕ) : ℝ) * (dw P w * dw P w)) by ring,
        map_neg, C_mul_apply] at h1
      have hgam : E (gam (dw P w) (dw P w)) = ∑ i : ι, E (dw P (i :: w) * dw P (i :: w)) := by
        unfold gam; rw [map_sum]; rfl
      linarith only [h1, hgam]
    rw [wordSum_congr hpt, wordSum_finset_sum]
    rfl
  have hind : ∀ m : ℕ, m ≤ k →
      (m.factorial : ℝ) * wordSum (k - m) (fun w ↦ E (dw P w * dw P w))
        = wordSum k (fun w ↦ E (dw P w * dw P w)) := by
    intro m hm
    induction m with
    | zero => simp
    | succ m ih =>
      have ht : k - (m + 1) < k := by omega
      have hsub1 : k - (k - (m + 1)) = m + 1 := by omega
      have hsub2 : k - (m + 1) + 1 = k - m := by omega
      calc
        ((m + 1).factorial : ℝ) * wordSum (k - (m + 1)) (fun w ↦ E (dw P w * dw P w))
          = (m.factorial : ℝ)
              * (((k - (k - (m + 1)) : ℕ) : ℝ)
                * wordSum (k - (m + 1)) (fun w ↦ E (dw P w * dw P w))) := by
              rw [hsub1, Nat.factorial_succ, Nat.cast_mul]; ring
        _ = (m.factorial : ℝ) * wordSum (k - m) (fun w ↦ E (dw P w * dw P w)) := by
              rw [hstep (k - (m + 1)) ht, hsub2]
        _ = wordSum k (fun w ↦ E (dw P w * dw P w)) := ih (by omega)
  have hk := hind k le_rfl
  simp only [Nat.sub_self, wordSum, dw_nil] at hk
  rw [hk]
  refine wordSum_congr fun w hw ↦ ?_
  rw [hP.dw_eq_C_cw hw, ← C_mul, gE_C hE, sq]

/-- `r`-th iterated carré du champ `G_r(A, B) = ∑_{|w|=r} (dw A w) (dw B w)`. -/
def iterGam (r : ℕ) (A B : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  wordPolySum r (fun w ↦ dw A w * dw B w)

lemma iterGam_zero (A B : MvPolynomial ι ℝ) : iterGam 0 A B = A * B := rfl

lemma ouL_iterGam [DecidableEq ι] {j k : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (r : ℕ) (hrj : r ≤ j) (hrk : r ≤ k) :
    ouL (iterGam r A B)
      = 2 * iterGam (r + 1) A B - C ((j + k - 2 * r : ℕ) : ℝ) * iterGam r A B := by
  unfold iterGam
  rw [ouL_wordPolySum]
  have hcongr : wordPolySum r (fun w ↦ ouL (dw A w * dw B w))
      = wordPolySum r (fun w ↦ (∑ i : ι, 2 * (dw A (i :: w) * dw B (i :: w)))
          - C ((j + k - 2 * r : ℕ) : ℝ) * (dw A w * dw B w)) := by
    refine wordPolySum_congr fun w hw ↦ ?_
    rw [ouL_mul, hA.ouL_dw, hB.ouL_dw, hw]
    have hcast : ((j : ℝ) - (r : ℝ)) + ((k : ℝ) - (r : ℝ)) = ((j + k - 2 * r : ℕ) : ℝ) := by
      have hle : 2 * r ≤ j + k := by omega
      rw [Nat.cast_sub hle, Nat.cast_add, Nat.cast_mul, Nat.cast_ofNat]; ring
    have hgam : 2 * gam (dw A w) (dw B w) = ∑ i : ι, 2 * (dw A (i :: w) * dw B (i :: w)) := by
      unfold gam; rw [Finset.mul_sum]; rfl
    rw [hgam, ← hcast, map_add]; ring
  rw [hcongr, wordPolySum_sub, wordPolySum_C_mul, wordPolySum_finset_sum]
  have h2 : (∑ i : ι, wordPolySum r (fun u ↦ 2 * (dw A (i :: u) * dw B (i :: u))))
      = 2 * wordPolySum (r + 1) (fun u ↦ dw A u * dw B u) := by
    simp only [wordPolySum, show (2 : MvPolynomial ι ℝ) = C 2 from (map_ofNat C 2).symm,
      wordPolySum_C_mul, ← Finset.mul_sum]
  rw [h2]

lemma dw_iterGam_eq_zero {j k : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (s : ℕ) {u : List ι}
    (hu : j + k < u.length + 2 * s) :
    dw (iterGam s A B) u = 0 := by
  unfold iterGam
  rw [dw_wordPolySum]
  refine (wordPolySum_congr fun w hw ↦ ?_).trans (wordPolySum_zero s)
  rw [dw_mul_eq_bvecs]
  have hall0 : ∀ m ∈ bvecs u.length,
      dw (dw A w) (maskPick true u m) * dw (dw B w) (maskPick false u m) = 0 := by
    intro m hm
    have hmlen := bvecs_mem_length hm
    obtain ⟨hT, hF⟩ := maskPick_length hmlen
    have hsum := count_true_add_false m
    rw [dw_append, dw_append]
    by_cases hgt : j < (maskPick true u m ++ w).length
    · rw [hA.dw_eq_zero hgt, zero_mul]
    · have hgtB : k < (maskPick false u m ++ w).length := by
        simp only [List.length_append, hT, hF, hw] at hgt ⊢
        omega
      rw [hB.dw_eq_zero hgtB, mul_zero]
  rw [List.sum_eq_zero]
  intro p hp
  obtain ⟨m, hm, rfl⟩ := List.mem_map.mp hp
  exact hall0 m hm

lemma dw_iterGam_top {j k r : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (hrj : r ≤ j) (hrk : r ≤ k)
    {u : List ι} (hu : u.length = j + k - 2 * r) :
    dw (iterGam r A B) u
      = C (wordSum r fun w ↦ ((bvecsK u.length (j - r)).map fun m ↦
          cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w)).sum) := by
  unfold iterGam
  rw [dw_wordPolySum, ← wordPolySum_C]
  refine wordPolySum_congr fun w hw ↦ ?_
  rw [dw_mul_eq_bvecs]
  have hfilt : ((bvecs u.length).map fun m ↦
        dw (dw A w) (maskPick true u m) * dw (dw B w) (maskPick false u m)).sum
      = ((bvecsK u.length (j - r)).map fun m ↦
        C (cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w))).sum := by
    unfold bvecsK
    have haux : ∀ l : List (List Bool), (∀ m ∈ l, m.length = u.length) →
        (l.map fun m ↦ dw (dw A w) (maskPick true u m) * dw (dw B w) (maskPick false u m)).sum
          = ((l.filter fun m ↦ m.count true == j - r).map fun m ↦
              C (cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w))).sum := by
      intro l hl
      induction l with
      | nil => simp
      | cons m ms ih =>
        have hm_len : m.length = u.length := hl m List.mem_cons_self
        have hms := ih fun m' hm' ↦ hl m' (List.mem_cons_of_mem m hm')
        obtain ⟨hT, hF⟩ := maskPick_length hm_len
        have hsum := count_true_add_false m
        by_cases hc : m.count true = j - r
        · have hlenA : (maskPick true u m ++ w).length = j := by
            simp only [List.length_append, hT, hc, hw]; omega
          have hlenB : (maskPick false u m ++ w).length = k := by
            simp only [List.length_append, hF, hw]; omega
          have hbeq : (m.count true == j - r) = true := beq_iff_eq.mpr hc
          simp only [List.map_cons, List.sum_cons, List.filter_cons, hbeq, ↓reduceIte]
          rw [hms, dw_append, dw_append, hA.dw_eq_C_cw hlenA, hB.dw_eq_C_cw hlenB, ← C_mul]
        · have hzero : dw (dw A w) (maskPick true u m) * dw (dw B w) (maskPick false u m) = 0 := by
            rw [dw_append, dw_append]
            rcases Nat.lt_or_gt_of_ne hc with hlt | hgt
            · have hgtB : k < (maskPick false u m ++ w).length := by
                simp only [List.length_append, hF, hw]; omega
              rw [hB.dw_eq_zero hgtB, mul_zero]
            · have hgtA : j < (maskPick true u m ++ w).length := by
                simp only [List.length_append, hT, hw]; omega
              rw [hA.dw_eq_zero hgtA, zero_mul]
          have hbeq : (m.count true == j - r) = false := beq_false_of_ne hc
          simp only [List.map_cons, List.sum_cons, List.filter_cons, hbeq, Bool.false_eq_true,
            ↓reduceIte, hzero, zero_add, hms]
    exact haux (bvecs u.length) fun m hm ↦ bvecs_mem_length hm
  rw [hfilt]
  have hmap : ((bvecsK u.length (j - r)).map fun m ↦
        (C (cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w)) :
          MvPolynomial ι ℝ))
      = ((bvecsK u.length (j - r)).map fun m ↦
          cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w)).map C :=
    (List.map_map ..).symm
  rw [hmap, list_map_C_sum]

/-- Explicit chaos projection `Π_{j+k-2r}(A * B)` via binomial inclusion–exclusion on `iterGam`. -/
def chaosProjProd (j k r : ℕ) (A B : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  ∑ t ∈ range (min j k - r + 1),
    C ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))) * iterGam (r + t) A B

lemma chaosProjProd_isChaosOf [DecidableEq ι] {j k r : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (hr : r ≤ min j k) :
    IsChaosOf (j + k - 2 * r) (chaosProjProd j k r A B) where
  eig := by
    set M := min j k - r
    have hrj : r ≤ j := hr.trans (Nat.min_le_left j k)
    have hrk : r ≤ k := hr.trans (Nat.min_le_right j k)
    unfold chaosProjProd
    rw [map_sum]
    have hterm : ∀ t ∈ range (M + 1),
        ouL (C ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))) * iterGam (r + t) A B)
          = -(C ((j + k - 2 * r : ℕ) : ℝ)
              * (C ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))) * iterGam (r + t) A B))
            + (C (2 * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
                * iterGam (r + t + 1) A B
              - C ((-2 * (t : ℝ)) * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
                * iterGam (r + t) A B) := by
      intro t ht
      have htM : t ≤ M := Nat.lt_succ_iff.mp (Finset.mem_range.mp ht)
      have hrt_j : r + t ≤ j := by omega
      have hrt_k : r + t ≤ k := by omega
      rw [ouL_C_mul, ouL_iterGam hA hB (r + t) hrt_j hrt_k]
      have hcast : ((j + k - 2 * (r + t) : ℕ) : ℝ)
          = ((j + k - 2 * r : ℕ) : ℝ) - 2 * (t : ℝ) := by
        have h1 : 2 * (r + t) ≤ j + k := by omega
        have h2 : 2 * r ≤ j + k := by omega
        rw [Nat.cast_sub h1, Nat.cast_sub h2, Nat.cast_add, Nat.cast_mul, Nat.cast_mul,
          Nat.cast_add, Nat.cast_ofNat]; ring
      rw [hcast, map_sub]
      have h2_eq : (2 : MvPolynomial ι ℝ) * iterGam (r + t + 1) A B
          = C 2 * iterGam (r + t + 1) A B := by simp [map_ofNat]
      have hc1 : C (2 * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
          = (C 2 : MvPolynomial ι ℝ)
            * C ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))) := C_mul ..
      have hc2 : C ((-2 * (t : ℝ)) * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
          = -(C (2 * (t : ℝ)) : MvPolynomial ι ℝ)
            * C ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))) := by
        rw [← C_neg, ← C_mul]; congr 1; ring
      rw [h2_eq, hc1, hc2]; ring
    rw [Finset.sum_congr rfl hterm, Finset.sum_add_distrib, Finset.sum_neg_distrib,
      ← Finset.mul_sum]
    have htel : (∑ t ∈ range (M + 1),
        (C (2 * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
            * iterGam (r + t + 1) A B
          - C ((-2 * (t : ℝ)) * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
            * iterGam (r + t) A B)) = 0 := by
      have hf_eq : ∀ t : ℕ,
          C ((-2 * ((t + 1 : ℕ) : ℝ))
              * ((-1 : ℝ) ^ (t + 1) / ((r.factorial : ℝ) * ((t + 1).factorial : ℝ))))
            = (C (2 * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ)))) :
                MvPolynomial ι ℝ) := fun t ↦ by
        congr 1
        rw [pow_succ, Nat.factorial_succ, Nat.cast_mul]
        have hne : ((t + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.succ_ne_zero t)
        have hr_ne : (r.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero r)
        have ht_ne : (t.factorial : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero t)
        field_simp [hne, hr_ne, ht_ne]
      rw [Finset.sum_sub_distrib]
      have h1 : (∑ t ∈ range (M + 1),
            C ((-2 * (t : ℝ)) * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
              * iterGam (r + t) A B)
          = ∑ t ∈ range M,
              C (2 * ((-1 : ℝ) ^ t / ((r.factorial : ℝ) * (t.factorial : ℝ))))
                * iterGam (r + t + 1) A B := by
        rw [Finset.sum_range_succ']
        simp only [Nat.cast_zero, mul_zero, zero_mul, map_zero, add_zero]
        refine Finset.sum_congr rfl fun t _ ↦ ?_
        rw [hf_eq t, Nat.add_assoc]
      rw [h1, Finset.sum_range_succ]
      have htop : iterGam (r + M + 1) A B = 0 := by
        unfold iterGam
        refine (wordPolySum_congr fun w hw ↦ ?_).trans (wordPolySum_zero _)
        rcases le_total j k with hjk | hkj
        · have hgt : j < w.length := by
            rw [hw]; dsimp only [M]; rw [Nat.min_eq_left hjk]; omega
          rw [hA.dw_eq_zero hgt, zero_mul]
        · have hgt : k < w.length := by
            rw [hw]; dsimp only [M]; rw [Nat.min_eq_right hkj]; omega
          rw [hB.dw_eq_zero hgt, mul_zero]
      rw [htop, mul_zero, add_zero, sub_self]
    rw [htel, add_zero]
  dw_const := fun u hu ↦ by
    have hrj : r ≤ j := hr.trans (Nat.min_le_left j k)
    have hrk : r ≤ k := hr.trans (Nat.min_le_right j k)
    unfold chaosProjProd
    rw [dw_finset_sum, Finset.sum_range_succ']
    have htail0 : (∑ k_1 ∈ range (min j k - r),
        dw (C ((-1 : ℝ) ^ (k_1 + 1) / (↑r.factorial * ↑(k_1 + 1).factorial))
          * iterGam (r + (k_1 + 1)) A B) u) = 0 := by
      refine Finset.sum_eq_zero fun t _ ↦ ?_
      rw [dw_C_mul_poly, dw_iterGam_eq_zero hA hB (r + (t + 1)) (by omega), mul_zero]
    rw [htail0, zero_add, pow_zero, Nat.factorial_zero, Nat.cast_one, mul_one, Nat.add_zero,
      dw_C_mul_poly, dw_iterGam_top hA hB hrj hrk hu, ← C_mul]
    exact ⟨_, rfl⟩

lemma cw_chaosProjProd {j k r : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (hr : r ≤ min j k)
    {u : List ι} (hu : u.length = j + k - 2 * r) :
    cw (chaosProjProd j k r A B) u
      = (1 / (r.factorial : ℝ)) * wordSum r (fun w ↦
          ((bvecsK u.length (j - r)).map fun m ↦
            cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w)).sum) := by
  have hrj : r ≤ j := hr.trans (Nat.min_le_left j k)
  have hrk : r ≤ k := hr.trans (Nat.min_le_right j k)
  change constantCoeff (dw (chaosProjProd j k r A B) u) = _
  unfold chaosProjProd
  rw [dw_finset_sum, Finset.sum_range_succ']
  have htail0 : (∑ t ∈ range (min j k - r),
      dw (C ((-1 : ℝ) ^ (t + 1) / (↑r.factorial * ↑(t + 1).factorial))
        * iterGam (r + (t + 1)) A B) u) = 0 := by
    refine Finset.sum_eq_zero fun t _ ↦ ?_
    rw [dw_C_mul_poly, dw_iterGam_eq_zero hA hB (r + (t + 1)) (by omega), mul_zero]
  rw [htail0, zero_add, pow_zero, Nat.factorial_zero, Nat.cast_one, mul_one, Nat.add_zero,
    dw_C_mul_poly, dw_iterGam_top hA hB hrj hrk hu, ← C_mul, constantCoeff_C]

/-- **Universal Wiener–Itô Contraction Bound:**
for `IsChaosOf j A`, `IsChaosOf k B`, and `r ≤ min j k` (`ℓ = j + k - 2 r`),
`E(Π_ℓ(A * B) ^ 2) ≤ ((ℓ.choose (j - r)) ^ 2 * j! * k! / ((r!) ^ 2 * ℓ!)) * E(A ^ 2) * E(B ^ 2)`. -/
theorem chaosProjProd_norm_sq_le [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {j k r : ℕ} {A B : MvPolynomial ι ℝ}
    (hA : IsChaosOf j A) (hB : IsChaosOf k B) (hr : r ≤ min j k) :
    let ℓ := j + k - 2 * r
    E (chaosProjProd j k r A B * chaosProjProd j k r A B)
      ≤ (((ℓ.choose (j - r) : ℝ) ^ 2 * (j.factorial : ℝ) * (k.factorial : ℝ))
          / ((r.factorial : ℝ) ^ 2 * (ℓ.factorial : ℝ)))
        * E (A * A) * E (B * B) := by
  intro ℓ
  have hrj : r ≤ j := hr.trans (Nat.min_le_left j k)
  have hrk : r ≤ k := hr.trans (Nat.min_le_right j k)
  have hP := chaosProjProd_isChaosOf hA hB hr
  have hiso := hP.norm_sq_eq_wordSum hE
  have hisoA := hA.norm_sq_eq_wordSum hE
  have hisoB := hB.norm_sq_eq_wordSum hE
  -- Pointwise Cauchy–Schwarz on `cw (chaosProjProd j k r A B) u ^ 2` for `|u| = ℓ`:
  have hpt : ∀ u : List ι, u.length = ℓ →
      cw (chaosProjProd j k r A B) u ^ 2
        ≤ (1 / (r.factorial : ℝ) ^ 2) * (ℓ.choose (j - r) : ℝ)
            * ((bvecsK ℓ (j - r)).map fun m ↦
                wordSum r (fun w ↦ cw A (maskPick true u m ++ w) ^ 2)
                  * wordSum r (fun w ↦ cw B (maskPick false u m ++ w) ^ 2)).sum := by
    intro u hu
    rw [cw_chaosProjProd hA hB hr hu, mul_pow, one_div_pow, mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ (by positivity : (0 : ℝ) ≤ 1 / (r.factorial : ℝ) ^ 2)
    rw [wordSum_list_sum, hu]
    set xs := (bvecsK ℓ (j - r)).map fun m ↦
      wordSum r (fun w ↦ cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w))
    have h1 := list_sum_sq_le xs
    have hlen : xs.length = ℓ.choose (j - r) := by simp [xs, bvecsK_length]
    rw [hlen, List.map_map] at h1
    refine h1.trans (mul_le_mul_of_nonneg_left ?_ (Nat.cast_nonneg _))
    have hlist_mono : ∀ l : List (List Bool),
        (l.map ((· ^ 2) ∘ fun m ↦
            wordSum r fun w ↦ cw A (maskPick true u m ++ w) * cw B (maskPick false u m ++ w))).sum
          ≤ (l.map fun m ↦
              wordSum r (fun w ↦ cw A (maskPick true u m ++ w) ^ 2)
                * wordSum r (fun w ↦ cw B (maskPick false u m ++ w) ^ 2)).sum := by
      intro l
      induction l with
      | nil => simp
      | cons m ms ih =>
        simp only [List.map_cons, List.sum_cons, Function.comp_apply]
        exact add_le_add (wordSum_mul_sq_le r _ _) ih
    exact hlist_mono (bvecsK ℓ (j - r))
  -- Sum over `|u| = ℓ` and factor each mask `m ∈ bvecsK ℓ (j - r)`:
  have hsum_le := wordSum_le hpt
  rw [wordSum_const_mul, wordSum_list_sum] at hsum_le
  have hword_split : ∀ (p : ℕ) (f : List ι → ℝ),
      wordSum p (fun u₁ ↦ wordSum r (fun w ↦ f (u₁ ++ w))) = wordSum (p + r) f := by
    intro p f
    induction p generalizing f with
    | zero => simp [wordSum]
    | succ p ih =>
      simp only [wordSum, Nat.succ_add]
      exact Finset.sum_congr rfl fun i _ ↦ ih (fun u₁ ↦ f (i :: u₁))
  have hmask_eq : ∀ m ∈ bvecsK ℓ (j - r),
      wordSum ℓ (fun u ↦ wordSum r (fun w ↦ cw A (maskPick true u m ++ w) ^ 2)
          * wordSum r (fun w ↦ cw B (maskPick false u m ++ w) ^ 2))
        = (j.factorial : ℝ) * E (A * A) * ((k.factorial : ℝ) * E (B * B)) := by
    intro m hm
    simp only [bvecsK, List.mem_filter, beq_iff_eq] at hm
    have hm_len : m.length = ℓ := bvecs_mem_length hm.1
    have hm_false : m.count false = k - r := by
      have htot := count_true_add_false m
      rw [hm_len, hm.2] at htot; omega
    have hfac := wordSum_maskPick_mul
      (fun u₁ ↦ wordSum r (fun w ↦ cw A (u₁ ++ w) ^ 2))
      (fun u₂ ↦ wordSum r (fun w ↦ cw B (u₂ ++ w) ^ 2)) m
    rw [hm_len, hm.2, hm_false] at hfac
    rw [hfac, hword_split (j - r) (fun u ↦ cw A u ^ 2),
      hword_split (k - r) (fun u ↦ cw B u ^ 2),
      Nat.sub_add_cancel hrj, Nat.sub_add_cancel hrk, ← hisoA, ← hisoB]
  have hmap_const : ((bvecsK ℓ (j - r)).map fun m ↦
        wordSum ℓ fun u ↦ wordSum r (fun w ↦ cw A (maskPick true u m ++ w) ^ 2)
          * wordSum r (fun w ↦ cw B (maskPick false u m ++ w) ^ 2)).sum
      = (ℓ.choose (j - r) : ℝ)
          * ((j.factorial : ℝ) * E (A * A) * ((k.factorial : ℝ) * E (B * B))) := by
    have hmap_eq : ((bvecsK ℓ (j - r)).map fun m ↦
          wordSum ℓ fun u ↦ wordSum r (fun w ↦ cw A (maskPick true u m ++ w) ^ 2)
            * wordSum r (fun w ↦ cw B (maskPick false u m ++ w) ^ 2))
        = List.replicate (bvecsK ℓ (j - r)).length
            ((j.factorial : ℝ) * E (A * A) * ((k.factorial : ℝ) * E (B * B))) := by
      rw [List.map_eq_replicate_iff]
      exact hmask_eq
    rw [hmap_eq, List.sum_replicate, bvecsK_length, nsmul_eq_mul]
  change (ℓ.factorial : ℝ) * E (chaosProjProd j k r A B * chaosProjProd j k r A B)
    = wordSum ℓ (fun w ↦ cw (chaosProjProd j k r A B) w ^ 2) at hiso
  rw [← hiso, hmap_const] at hsum_le
  have hℓ_pos : (0 : ℝ) < (ℓ.factorial : ℝ) := Nat.cast_pos.mpr (Nat.factorial_pos ℓ)
  have hr_pos : (0 : ℝ) < (r.factorial : ℝ) := Nat.cast_pos.mpr (Nat.factorial_pos r)
  have hdiv := div_le_div_of_nonneg_right hsum_le hℓ_pos.le
  refine (le_of_eq_of_le ?_ hdiv).trans_eq ?_
  · field_simp [hℓ_pos.ne']
  · field_simp [hℓ_pos.ne', hr_pos.ne']

/-! ### Part 4: Decomposition `A * B = ∑_r Π_{j+k-2r}(A * B)` and `L⁴` Moment Bounds -/

/-- Exact product decomposition `A * B = ∑_{r=0}^2 chaosProjProd 2 k r A B` for `k ∈ {2, 4}`. -/
lemma mul_eq_sum_chaosProjProd_two {k : ℕ} (hk : 2 ≤ k) (A B : MvPolynomial ι ℝ) :
    A * B = chaosProjProd 2 k 0 A B + chaosProjProd 2 k 1 A B + chaosProjProd 2 k 2 A B := by
  have hmin : min 2 k = 2 := Nat.min_eq_left hk
  unfold chaosProjProd
  rw [hmin]
  simp only [Nat.sub_zero, Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add,
    Nat.add_zero]
  norm_num [Nat.factorial, one_div]
  have h2 : (C (2⁻¹ : ℝ) : MvPolynomial ι ℝ) - 1 + C (2⁻¹ : ℝ) = 0 := by
    rw [show (1 : MvPolynomial ι ℝ) = C 1 from (map_one C).symm, ← C_sub, ← C_add]; norm_num
  simp only [one_div]
  rw [iterGam_zero]
  linear_combination -(iterGam 2 A B) * h2

/-- Exact product decomposition `A * B = ∑_{r=0}^4 chaosProjProd 4 4 r A B`. -/
lemma mul_eq_sum_chaosProjProd_four (A B : MvPolynomial ι ℝ) :
    A * B = chaosProjProd 4 4 0 A B + chaosProjProd 4 4 1 A B + chaosProjProd 4 4 2 A B
      + chaosProjProd 4 4 3 A B + chaosProjProd 4 4 4 A B := by
  unfold chaosProjProd
  simp only [Nat.min_self, Nat.sub_zero, Finset.sum_range_succ, Finset.range_zero,
    Finset.sum_empty, zero_add, Nat.add_zero]
  norm_num [Nat.factorial, one_div]
  have c2 : (C (2⁻¹ : ℝ) : MvPolynomial ι ℝ) - 1 + C (2⁻¹ : ℝ) = 0 := by
    rw [show (1 : MvPolynomial ι ℝ) = C 1 from (map_one C).symm, ← C_sub, ← C_add]; norm_num
  have c3 : -(C (6⁻¹ : ℝ) : MvPolynomial ι ℝ) + C (2⁻¹ : ℝ)
      - C (2⁻¹ : ℝ) + C (6⁻¹ : ℝ) = 0 := by ring
  have c4 : (C (24⁻¹ : ℝ) : MvPolynomial ι ℝ) - C (6⁻¹ : ℝ) + C (4⁻¹ : ℝ) - C (6⁻¹ : ℝ)
      + C (24⁻¹ : ℝ) = 0 := by
    rw [← C_sub, ← C_add, ← C_sub, ← C_add]; norm_num
  simp only [one_div]
  rw [iterGam_zero]
  linear_combination -(iterGam 2 A B) * c2 - (iterGam 3 A B) * c3 - (iterGam 4 A B) * c4

lemma IsChaosOf.orth {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {j k : ℕ} {P Q : MvPolynomial ι ℝ} (hjk : j ≠ k) (hP : IsChaosOf j P) (hQ : IsChaosOf k Q) :
    E (P * Q) = 0 := by
  have hcomm := gE_mul_ouL_comm hE P Q
  rw [hQ.eig, hP.eig,
    show P * -(C (k : ℝ) * Q) = -(C (k : ℝ) * (P * Q)) by ring,
    show Q * -(C (j : ℝ) * P) = -(C (j : ℝ) * (P * Q)) by ring,
    map_neg, map_neg, C_mul_apply, C_mul_apply] at hcomm
  have hne : (j : ℝ) - (k : ℝ) ≠ 0 := sub_ne_zero.mpr (Nat.cast_injective.ne hjk)
  exact mul_eq_zero.mp (show ((j : ℝ) - (k : ℝ)) * E (P * Q) = 0 by linarith only [hcomm])
    |>.resolve_left hne

/-- Fourth-moment hypercontractivity on `V₂`: `E(U₂ ^ 4) ≤ 15 * E(U₂ ^ 2) ^ 2`. -/
theorem IsChaosOf.pow_four_le_15 [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {U : MvPolynomial ι ℝ} (hU : IsChaosOf 2 U) :
    E (U ^ 4) ≤ 15 * E (U * U) ^ 2 := by
  set P4 := chaosProjProd 2 2 0 U U
  set P2 := chaosProjProd 2 2 1 U U
  set P0 := chaosProjProd 2 2 2 U U
  have c4 : IsChaosOf 4 P4 := chaosProjProd_isChaosOf hU hU (r := 0) (by decide)
  have c2 : IsChaosOf 2 P2 := chaosProjProd_isChaosOf hU hU (r := 1) (by decide)
  have c0 : IsChaosOf 0 P0 := chaosProjProd_isChaosOf hU hU (r := 2) (by decide)
  have o42 := c4.orth hE (by decide) c2
  have o40 := c4.orth hE (by decide) c0
  have o20 := c2.orth hE (by decide) c0
  have hdec := mul_eq_sum_chaosProjProd_two (le_rfl) U U
  have hU4 : E (U ^ 4) = E (P4 * P4) + E (P2 * P2) + E (P0 * P0) := by
    have hp : U ^ 4 = (P4 + P2 + P0) * (P4 + P2 + P0) := by
      rw [← hdec]; ring
    rw [hp, show (P4 + P2 + P0) * (P4 + P2 + P0)
      = P4 * P4 + P2 * P2 + P0 * P0
        + P4 * P2 + P4 * P2 + P4 * P0 + P4 * P0 + P2 * P0 + P2 * P0 by ring]
    simp only [map_add, o42, o40, o20, add_zero]
  have b4 := chaosProjProd_norm_sq_le hE hU hU (r := 0) (by decide)
  have b2 := chaosProjProd_norm_sq_le hE hU hU (r := 1) (by decide)
  have b0 := chaosProjProd_norm_sq_le hE hU hU (r := 2) (by decide)
  dsimp only [P4, P2, P0] at hU4
  norm_num [Nat.factorial, Nat.choose] at b4 b2 b0
  rw [hU4]; nlinarith only [b4, b2, b0]

/-- Fourth-moment bound on `V₄`: `E(U₄ ^ 4) ≤ 639 * E(U₄ ^ 2) ^ 2`. -/
theorem IsChaosOf.pow_four_le_639 [DecidableEq ι] {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    (hE : IsGaussianExpectation E) {U : MvPolynomial ι ℝ} (hU : IsChaosOf 4 U) :
    E (U ^ 4) ≤ 639 * E (U * U) ^ 2 := by
  set P8 := chaosProjProd 4 4 0 U U
  set P6 := chaosProjProd 4 4 1 U U
  set P4 := chaosProjProd 4 4 2 U U
  set P2 := chaosProjProd 4 4 3 U U
  set P0 := chaosProjProd 4 4 4 U U
  have c8 : IsChaosOf 8 P8 := chaosProjProd_isChaosOf hU hU (r := 0) (by decide)
  have c6 : IsChaosOf 6 P6 := chaosProjProd_isChaosOf hU hU (r := 1) (by decide)
  have c4 : IsChaosOf 4 P4 := chaosProjProd_isChaosOf hU hU (r := 2) (by decide)
  have c2 : IsChaosOf 2 P2 := chaosProjProd_isChaosOf hU hU (r := 3) (by decide)
  have c0 : IsChaosOf 0 P0 := chaosProjProd_isChaosOf hU hU (r := 4) (by decide)
  have o86 := c8.orth hE (by decide) c6
  have o84 := c8.orth hE (by decide) c4
  have o82 := c8.orth hE (by decide) c2
  have o80 := c8.orth hE (by decide) c0
  have o64 := c6.orth hE (by decide) c4
  have o62 := c6.orth hE (by decide) c2
  have o60 := c6.orth hE (by decide) c0
  have o42 := c4.orth hE (by decide) c2
  have o40 := c4.orth hE (by decide) c0
  have o20 := c2.orth hE (by decide) c0
  have hdec := mul_eq_sum_chaosProjProd_four U U
  have hU4 : E (U ^ 4)
      = E (P8 * P8) + E (P6 * P6) + E (P4 * P4) + E (P2 * P2) + E (P0 * P0) := by
    have hp : U ^ 4 = (P8 + P6 + P4 + P2 + P0) * (P8 + P6 + P4 + P2 + P0) := by
      rw [← hdec]; ring
    rw [hp, show (P8 + P6 + P4 + P2 + P0) * (P8 + P6 + P4 + P2 + P0)
      = P8 * P8 + P6 * P6 + P4 * P4 + P2 * P2 + P0 * P0
        + P8 * P6 + P8 * P6 + P8 * P4 + P8 * P4 + P8 * P2 + P8 * P2 + P8 * P0 + P8 * P0
        + P6 * P4 + P6 * P4 + P6 * P2 + P6 * P2 + P6 * P0 + P6 * P0
        + P4 * P2 + P4 * P2 + P4 * P0 + P4 * P0 + P2 * P0 + P2 * P0 by ring]
    simp only [map_add, o86, o84, o82, o80, o64, o62, o60, o42, o40, o20, add_zero]
  have b8 := chaosProjProd_norm_sq_le hE hU hU (r := 0) (by decide)
  have b6 := chaosProjProd_norm_sq_le hE hU hU (r := 1) (by decide)
  have b4 := chaosProjProd_norm_sq_le hE hU hU (r := 2) (by decide)
  have b2 := chaosProjProd_norm_sq_le hE hU hU (r := 3) (by decide)
  have b0 := chaosProjProd_norm_sq_le hE hU hU (r := 4) (by decide)
  dsimp only [P8, P6, P4, P2, P0] at hU4
  norm_num [Nat.factorial, Nat.choose] at b8 b6 b4 b2 b0
  rw [hU4]; nlinarith only [b8, b6, b4, b2, b0]

end contractions

/-! ### Part 5: `IsChaosOf` Instances for `rcU2 F = 6(η - 1)` and `rcU4 F = J₄(F)` -/

section real_chaos3_components

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- Second-chaos component `U₂ = 6(η - 1)` of `U = Γ(F, F) - 3`. -/
def rcU2 (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  6 * (rcEta F - C 1)

/-- Fourth-chaos component `U₄ = J₄(F)` of `U = Γ(F, F) - 3`. -/
def rcU4 (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  J4 E F

omit [DecidableEq ι] in
lemma Chaos3.gam_sub_three_eq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    {F : MvPolynomial ι ℝ} (_hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    gam F F - C 3 = rcU2 F + rcU4 E F := by
  unfold rcU2 rcU4 J4 rcEta
  rw [hF2, mul_one]
  have hc : (6 : MvPolynomial ι ℝ) * (C (1 / 6 : ℝ) * gam2 F) = gam2 F := by
    rw [show (6 : MvPolynomial ι ℝ) = C 6 from (map_ofNat C 6).symm, ← mul_assoc, ← C_mul]
    norm_num
  simp only [map_one, map_ofNat]
  linear_combination -hc

lemma Chaos3.isChaosOf_pderiv {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (i : ι) :
    IsChaosOf 2 (pderiv i F) where
  eig := by rw [hF.ouL_pderiv]; simp [map_ofNat]
  dw_const := fun w hw ↦ by
    match w, hw with
    | [a, b], _ => exact hF.cubic a b i

lemma Chaos3.isChaosOf_rcU2 {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    IsChaosOf 2 (rcU2 F) where
  eig := by
    unfold rcU2
    rw [ofNat_mul_apply, map_sub, hF.ouL_rcEta hE hF2, ouL_C, sub_zero]
    simp only [Nat.cast_ofNat, map_ofNat, map_one]; ring
  dw_const := fun w hw ↦ by
    match w, hw with
    | [a, b], _ =>
      refine ⟨72 * kerG (cubicKernel F) b a, ?_⟩
      unfold rcU2
      have h6 : (6 : MvPolynomial ι ℝ) * (rcEta F - C 1) = C 6 * rcEta F - C 6 := by
        simp only [map_ofNat, map_one]; ring
      rw [dw_cons, dw_cons, dw_nil, h6, map_sub, pderiv_C, sub_zero,
        pderiv_C_mul, pderiv_C_mul, hF.pderiv_rcEta, pderiv_linear, ← C_mul]
      congr 1; ring

lemma Chaos3.isChaosOf_rcU4 {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    IsChaosOf 4 (rcU4 E F) where
  eig := by rw [rcU4, hF.ouL_J4 hE]; simp [map_ofNat]
  dw_const := fun w hw ↦ by
    have hrewrite : rcU4 E F = (∑ i : ι, pderiv i F * pderiv i F) - rcU2 F - C 3 := by
      unfold rcU4 J4 rcU2 rcEta gam
      rw [hF2, mul_one]
      have hc : (6 : MvPolynomial ι ℝ) * (C (1 / 6 : ℝ) * gam2 F) = gam2 F := by
        rw [show (6 : MvPolynomial ι ℝ) = C 6 from (map_ofNat C 6).symm, ← mul_assoc, ← C_mul]
        norm_num
      simp only [map_ofNat, map_one]
      linear_combination hc
    rw [hrewrite, dw_sub_poly, dw_sub_poly, (hF.isChaosOf_rcU2 hE hF2).dw_eq_zero (by omega),
      dw_C_ne_nil 3 w (by intro h; simp [h] at hw), sub_zero, sub_zero, dw_finset_sum]
    have hterm : ∀ i : ι, ∃ t : ℝ, dw (pderiv i F * pderiv i F) w = C t := fun i ↦ by
      have hi := hF.isChaosOf_pderiv i
      have hd := chaosProjProd_isChaosOf hi hi (r := 0) (by decide)
      obtain ⟨t, ht⟩ := hd.dw_const w (by simpa using hw)
      have heq : chaosProjProd 2 2 0 (pderiv i F) (pderiv i F)
          = pderiv i F * pderiv i F - chaosProjProd 2 2 1 (pderiv i F) (pderiv i F)
            - chaosProjProd 2 2 2 (pderiv i F) (pderiv i F) := by
        have hm := mul_eq_sum_chaosProjProd_two (le_rfl) (pderiv i F) (pderiv i F)
        linear_combination -hm
      have hd1 := (chaosProjProd_isChaosOf hi hi (r := 1) (by decide)).dw_eq_zero
        (w := w) (by omega)
      have hd2 := (chaosProjProd_isChaosOf hi hi (r := 2) (by decide)).dw_eq_zero
        (w := w) (by omega)
      rw [heq, dw_sub_poly, dw_sub_poly, hd1, hd2, sub_zero, sub_zero] at ht
      exact ⟨t, ht⟩
    choose f hf using hterm
    exact ⟨∑ i : ι, f i, by simp only [hf, map_sum]⟩

lemma Chaos3.gE_rcU2_sq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    E (rcU2 F * rcU2 F) = 72 * rcM F := by
  unfold rcU2
  rw [show (6 * (rcEta F - C 1)) * (6 * (rcEta F - C 1))
      = 36 * (rcEta F - C 1) ^ 2 by ring,
    ofNat_mul_apply, hF.gE_rcEta_sub_one_sq hE hF2]
  ring

lemma Chaos3.gE_rcU4_sq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    E (rcU4 E F * rcU4 E F) = 54 * rcU F := by
  have h1 := hF.gam_sub_three_eq (E := E) hF2
  have hgam3 : gam F F - C 3 = 3 * (rcTau F - C 1) := by
    unfold rcTau
    have hc : (3 : MvPolynomial ι ℝ) * (C (1 / 3 : ℝ) * gam F F) = gam F F := by
      rw [show (3 : MvPolynomial ι ℝ) = C 3 from (map_ofNat C 3).symm, ← mul_assoc, ← C_mul]
      norm_num
    simp only [map_ofNat, map_one]
    linear_combination -hc
  have horth := (hF.isChaosOf_rcU2 hE hF2).orth hE (by decide) (hF.isChaosOf_rcU4 hE hF2)
  have hsq : E ((gam F F - C 3) * (gam F F - C 3))
      = E (rcU2 F * rcU2 F) + E (rcU4 E F * rcU4 E F) := by
    rw [h1, show (rcU2 F + rcU4 E F) * (rcU2 F + rcU4 E F)
        = rcU2 F * rcU2 F + rcU4 E F * rcU4 E F + 2 * (rcU2 F * rcU4 E F) by ring,
      map_add, map_add, ofNat_mul_apply, horth, mul_zero, add_zero]
  have hlhs : E ((gam F F - C 3) * (gam F F - C 3)) = 72 * rcM F + 54 * rcU F := by
    rw [hgam3, show (3 * (rcTau F - C 1)) * (3 * (rcTau F - C 1))
        = 9 * (rcTau F - C 1) ^ 2 by ring,
      ofNat_mul_apply, hF.gE_rcTau_sub_one_sq hE hF2]
    ring
  rw [hlhs, hF.gE_rcU2_sq hE hF2] at hsq
  linarith only [hsq]

/-- Explicit `ℓ`-th chaos projection `Π_ℓ((Γ(F, F) - 3) * U_k)` for `k ∈ {2, 4}` and
`ℓ ∈ {0, 2, 4, 6, 8}`. -/
def rcWkl (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) : ℕ → ℕ → MvPolynomial ι ℝ
  | 2, 0 => chaosProjProd 2 2 2 (rcU2 F) (rcU2 F)
  | 2, 2 => chaosProjProd 2 2 1 (rcU2 F) (rcU2 F) + chaosProjProd 2 4 2 (rcU2 F) (rcU4 E F)
  | 2, 4 => chaosProjProd 2 2 0 (rcU2 F) (rcU2 F) + chaosProjProd 2 4 1 (rcU2 F) (rcU4 E F)
  | 2, 6 => chaosProjProd 2 4 0 (rcU2 F) (rcU4 E F)
  | 4, 0 => chaosProjProd 4 4 4 (rcU4 E F) (rcU4 E F)
  | 4, 2 => chaosProjProd 2 4 2 (rcU2 F) (rcU4 E F) + chaosProjProd 4 4 3 (rcU4 E F) (rcU4 E F)
  | 4, 4 => chaosProjProd 2 4 1 (rcU2 F) (rcU4 E F) + chaosProjProd 4 4 2 (rcU4 E F) (rcU4 E F)
  | 4, 6 => chaosProjProd 2 4 0 (rcU2 F) (rcU4 E F) + chaosProjProd 4 4 1 (rcU4 E F) (rcU4 E F)
  | 4, 8 => chaosProjProd 4 4 0 (rcU4 E F) (rcU4 E F)
  | _, _ => 0

lemma Chaos3.isChaosOf_rcWkl {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) (k l : ℕ) :
    IsChaosOf l (rcWkl E F k l) := by
  have h2 := hF.isChaosOf_rcU2 hE hF2
  have h4 := hF.isChaosOf_rcU4 hE hF2
  match k with
  | 2 =>
    match l with
    | 0 => exact chaosProjProd_isChaosOf h2 h2 (r := 2) (by decide)
    | 2 =>
      exact (chaosProjProd_isChaosOf h2 h2 (r := 1) (by decide)).add
        (chaosProjProd_isChaosOf h2 h4 (r := 2) (by decide))
    | 4 =>
      exact (chaosProjProd_isChaosOf h2 h2 (r := 0) (by decide)).add
        (chaosProjProd_isChaosOf h2 h4 (r := 1) (by decide))
    | 6 => exact chaosProjProd_isChaosOf h2 h4 (r := 0) (by decide)
    | 1 | 3 | 5 | _ + 7 => exact IsChaosOf.zero _
  | 4 =>
    match l with
    | 0 => exact chaosProjProd_isChaosOf h4 h4 (r := 4) (by decide)
    | 2 =>
      exact (chaosProjProd_isChaosOf h2 h4 (r := 2) (by decide)).add
        (chaosProjProd_isChaosOf h4 h4 (r := 3) (by decide))
    | 4 =>
      exact (chaosProjProd_isChaosOf h2 h4 (r := 1) (by decide)).add
        (chaosProjProd_isChaosOf h4 h4 (r := 2) (by decide))
    | 6 =>
      exact (chaosProjProd_isChaosOf h2 h4 (r := 0) (by decide)).add
        (chaosProjProd_isChaosOf h4 h4 (r := 1) (by decide))
    | 8 => exact chaosProjProd_isChaosOf h4 h4 (r := 0) (by decide)
    | 1 | 3 | 5 | 7 | _ + 9 => exact IsChaosOf.zero _
  | 0 | 1 | 3 | _ + 5 => exact IsChaosOf.zero l

omit [DecidableEq ι] in
lemma Chaos3.gam_sub_three_mul_rcU2_eq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    (gam F F - C 3) * rcU2 F
      = rcWkl E F 2 0 + rcWkl E F 2 2 + rcWkl E F 2 4 + rcWkl E F 2 6 + rcWkl E F 2 8 := by
  have h1 := hF.gam_sub_three_eq hF2
  have d22 := mul_eq_sum_chaosProjProd_two (le_rfl) (rcU2 F) (rcU2 F)
  have d24 := mul_eq_sum_chaosProjProd_two (by decide : 2 ≤ 4) (rcU2 F) (rcU4 E F)
  simp only [rcWkl]
  linear_combination (rcU2 F) * h1 + d22 + d24

omit [DecidableEq ι] in
lemma Chaos3.gam_sub_three_mul_rcU4_eq {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ}
    {F : MvPolynomial ι ℝ} (hF : Chaos3 F) (hF2 : E (F * F) = 1) :
    (gam F F - C 3) * rcU4 E F
      = rcWkl E F 4 0 + rcWkl E F 4 2 + rcWkl E F 4 4 + rcWkl E F 4 6 + rcWkl E F 4 8 := by
  have h1 := hF.gam_sub_three_eq hF2
  have d24 := mul_eq_sum_chaosProjProd_two (by decide : 2 ≤ 4) (rcU2 F) (rcU4 E F)
  have d44 := mul_eq_sum_chaosProjProd_four (rcU4 E F) (rcU4 E F)
  simp only [rcWkl]
  linear_combination (rcU4 E F) * h1 + d24 + d44

end real_chaos3_components

end

end Grothe.LowerAnalytic
