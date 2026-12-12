import Grothe.Chaos.Third.Moments
import Grothe.Chaos.Third.NearGaussCheck

/-!
# Hermite raising operators and Wiener–Itô product contractions on `V₂ ⊕ V₄`

This module formalizes the multiple Wiener–Itô chaos decomposition and contraction norm bounds
needed for the near-Gaussian Stein resolvent on `V₃(ℝᵈ)` using pure structural recursion on `ℕ`
and `List ι`:

* `raise a P = X a * P - pderiv a P` and `wickSum k T`: `k`-fold Hermite raising operator sum,
  satisfying `ouL (wickSum k T) = -k · wickSum k T` (`ouL_wickSum`).
* `gE_wickSum_sq_le` and `gE_wickSum_symm_sq`: `gaussE d (wickSum k T ^ 2) ≤ k! · normSqSum k T`
  for arbitrary `T`, with equality when `T` is permutation-invariant (`IsPermInv T`).
* `wickSum_mul_symm`: Pascal-triangle Wiener–Itô product expansion of `wickSum j A * wickSum k B`
  for permutation-invariant `A, B`, with contraction norm bound
  `normSqSum ((j - r) + (k - r)) (conPQ (j - r) r A B) ≤ normSqSum j A * normSqSum k B`.
* Specialization to `u2P F = 6 (η_F - 1)` and `u4P F = 3 τ_F - 6 η_F + 3` for unit-variance
  `Chaos3 F`: exact norm identities, `u_j * u_k = ∑_{ℓ ∈ {0,2,4,6,8}} prodProj F j k ℓ`,
  `L²` contraction bounds matching `nearGaussContrSqExact`, and `L⁴` bounds
  `E[U₂⁴] ≤ 15 E[U₂²]²` and `E[U₄⁴] ≤ 639 E[U₄²]²`.
-/

open Finset MvPolynomial
open MeasureTheory hiding integrable_eval

namespace Grothe.Chaos.Third

open Grothe.LowerAnalytic


noncomputable section

section raising

variable {ι : Type*} [Fintype ι]

omit [Fintype ι] in
private lemma pderiv_X_ite' [DecidableEq ι] (i j : ι) :
    pderiv i (X j : MvPolynomial ι ℝ) = C (if j = i then 1 else 0) := by
  rw [pderiv_X, Pi.single_apply]; split_ifs <;> simp

/-- Single-variable Hermite raising operator `(X_a - ∂_a) P`. -/
def raise (a : ι) (P : MvPolynomial ι ℝ) : MvPolynomial ι ℝ :=
  X a * P - pderiv a P

omit [Fintype ι] in
lemma raise_zero (a : ι) : raise a (0 : MvPolynomial ι ℝ) = 0 := by
  simp [raise]

omit [Fintype ι] in
lemma raise_add (a : ι) (P Q : MvPolynomial ι ℝ) :
    raise a (P + Q) = raise a P + raise a Q := by
  unfold raise; rw [map_add]; ring

omit [Fintype ι] in
lemma raise_C_mul (a : ι) (c : ℝ) (P : MvPolynomial ι ℝ) :
    raise a (C c * P) = C c * raise a P := by
  unfold raise; rw [pderiv_C_mul]; ring

omit [Fintype ι] in
lemma raise_sum {κ : Type*} (a : ι) (s : Finset κ) (f : κ → MvPolynomial ι ℝ) :
    raise a (∑ x ∈ s, f x) = ∑ x ∈ s, raise a (f x) := by
  unfold raise; rw [Finset.mul_sum, map_sum, ← Finset.sum_sub_distrib]

omit [Fintype ι] in
lemma raise_comm [DecidableEq ι] (a b : ι) (P : MvPolynomial ι ℝ) :
    raise a (raise b P) = raise b (raise a P) := by
  unfold raise
  simp only [map_sub, pderiv_mul, pderiv_X_ite', pderiv_pderiv_comm a b P]
  by_cases hab : a = b
  · subst hab; simp
  · have hba : b ≠ a := Ne.symm hab
    simp only [hab, hba, ↓reduceIte, map_zero, zero_mul]
    ring

omit [Fintype ι] in
/-- Leibniz product step `(X_a - ∂_a) Q · R = (X_a - ∂_a)(Q R) + Q · ∂_a R`. -/
lemma raise_mul_eq (a : ι) (Q R : MvPolynomial ι ℝ) :
    raise a Q * R = raise a (Q * R) + Q * pderiv a R := by
  unfold raise; rw [pderiv_mul]; ring

omit [Fintype ι] in
lemma pderiv_raise [DecidableEq ι] (c a : ι) (P : MvPolynomial ι ℝ) :
    pderiv c (raise a P) = raise a (pderiv c P) + (if a = c then P else 0) := by
  unfold raise
  rw [map_sub, pderiv_mul, pderiv_X_ite', pderiv_pderiv_comm c a P]
  by_cases hac : a = c
  · subst hac; simp; ring
  · simp [hac]

lemma ouL_raise [DecidableEq ι] (a : ι) (P : MvPolynomial ι ℝ) :
    ouL (raise a P) = raise a (ouL P) - raise a P := by
  have hX : ouL (X a : MvPolynomial ι ℝ) = -X a := by
    rw [ouL_apply]
    have h1 : ∀ i, pderiv i (pderiv i (X a : MvPolynomial ι ℝ)) - X i * pderiv i (X a)
        = if a = i then -X a else 0 := fun i ↦ by
      rw [pderiv_X_ite', pderiv_C]
      by_cases hai : a = i
      · subst hai; simp
      · simp [hai]
    simp_rw [h1]
    simp
  have hgam : gam (X a) P = pderiv a P := by
    unfold gam
    have h1 : ∀ i, pderiv i (X a : MvPolynomial ι ℝ) * pderiv i P
        = if a = i then pderiv a P else 0 := fun i ↦ by
      rw [pderiv_X_ite']
      by_cases hai : a = i
      · subst hai; simp
      · simp [hai]
    simp_rw [h1]
    simp
  unfold raise
  rw [map_sub, ouL_mul, hX, hgam, ouL_pderiv]
  ring

/-- Iterated Hermite polynomial along a word `l : List ι`. -/
def wick : List ι → MvPolynomial ι ℝ
  | [] => 1
  | a :: l => raise a (wick l)

omit [Fintype ι] in
lemma wick_perm [DecidableEq ι] {l₁ l₂ : List ι} (h : l₁.Perm l₂) : wick l₁ = wick l₂ := by
  induction h with
  | nil => rfl
  | cons a _ ih => simp [wick, ih]
  | swap a b l => simp only [wick]; exact raise_comm b a (wick l)
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- `k`-fold Hermite polynomial sum `∑_{a₁,…,a_k} T [a₁,…,a_k] · wick [a₁,…,a_k]`. -/
def wickSum : ℕ → (List ι → ℝ) → MvPolynomial ι ℝ
  | 0, T => C (T [])
  | k + 1, T => ∑ a : ι, raise a (wickSum k (fun l ↦ T (a :: l)))

/-- Linear sum over all words of length `k`. -/
def sumWords : ℕ → (List ι → ℝ) → ℝ
  | 0, f => f []
  | k + 1, f => ∑ a : ι, sumWords k (fun l ↦ f (a :: l))

/-- Squared `ℓ²` norm `∑_{|l|=k} (T l)²`. -/
def normSqSum : ℕ → (List ι → ℝ) → ℝ
  | 0, T => (T []) ^ 2
  | k + 1, T => ∑ a : ι, normSqSum k (fun l ↦ T (a :: l))

lemma normSqSum_eq_sumWords : ∀ (k : ℕ) (T : List ι → ℝ),
    normSqSum k T = sumWords k (fun l ↦ (T l) ^ 2)
  | 0, _ => rfl
  | k + 1, T => Finset.sum_congr rfl fun a _ ↦ normSqSum_eq_sumWords k (fun l ↦ T (a :: l))

lemma sumWords_mono : ∀ (k : ℕ) {f g : List ι → ℝ},
    (∀ l, l.length = k → f l ≤ g l) → sumWords k f ≤ sumWords k g
  | 0, _, _, h => h [] rfl
  | k + 1, _, _, h => Finset.sum_le_sum fun a _ ↦
      sumWords_mono k fun l hl ↦ h (a :: l) (by simp [hl])

lemma sumWords_mul_split : ∀ (p q : ℕ) (f g : List ι → ℝ),
    sumWords (p + q) (fun l ↦ f (l.take p) * g (l.drop p)) = sumWords p f * sumWords q g
  | 0, q, f, g => by
    have hsmul : ∀ (m : ℕ) (c : ℝ) (h : List ι → ℝ),
        sumWords m (fun l ↦ c * h l) = c * sumWords m h := by
      intro m c h; induction m generalizing h with
      | zero => rfl
      | succ m ih => simp only [sumWords, ih, ← Finset.mul_sum]
    simp only [zero_add, List.take_zero, List.drop_zero, hsmul q (f []), sumWords]
  | p + 1, q, f, g => by
    rw [Nat.succ_add, sumWords]
    simp only [List.take_succ_cons, List.drop_succ_cons]
    have h1 : ∀ a : ι, sumWords (p + q) (fun l ↦ f (a :: l.take p) * g (l.drop p))
        = sumWords p (fun u ↦ f (a :: u)) * sumWords q g :=
      fun a ↦ sumWords_mul_split p q (fun u ↦ f (a :: u)) g
    simp only [h1, ← Finset.sum_mul, sumWords]

lemma sumWords_append : ∀ (p r : ℕ) (f : List ι → ℝ),
    sumWords p (fun u ↦ sumWords r (fun w ↦ f (u ++ w))) = sumWords (p + r) f
  | 0, r, f => by simp [sumWords]
  | p + 1, r, f => by
    rw [Nat.succ_add, sumWords, sumWords]
    exact Finset.sum_congr rfl fun a _ ↦ sumWords_append p r (fun u ↦ f (a :: u))

lemma wickSum_congr : ∀ (k : ℕ) {T₁ T₂ : List ι → ℝ},
    (∀ l, l.length = k → T₁ l = T₂ l) → wickSum k T₁ = wickSum k T₂
  | 0, _, _, h => by simp [wickSum, h [] rfl]
  | k + 1, _, _, h => by
    simp only [wickSum]
    exact Finset.sum_congr rfl fun a _ ↦ congrArg (raise a)
      (wickSum_congr k fun l hl ↦ h (a :: l) (by simp [hl]))

lemma wickSum_eq_of_eq {m₁ m₂ : ℕ} (hm : m₁ = m₂) {T₁ T₂ : List ι → ℝ}
    (hT : ∀ l, l.length = m₁ → T₁ l = T₂ l) : wickSum m₁ T₁ = wickSum m₂ T₂ := by
  subst hm; exact wickSum_congr m₁ hT

lemma normSqSum_nonneg : ∀ (k : ℕ) (T : List ι → ℝ), 0 ≤ normSqSum k T
  | 0, _ => sq_nonneg _
  | k + 1, T => Finset.sum_nonneg fun a _ ↦ normSqSum_nonneg k (fun l ↦ T (a :: l))

lemma wickSum_zero : ∀ (k : ℕ), wickSum k (fun _ : List ι ↦ 0) = 0
  | 0 => by simp [wickSum]
  | k + 1 => by simp [wickSum, wickSum_zero k, raise_zero]

lemma wickSum_add : ∀ (k : ℕ) (T₁ T₂ : List ι → ℝ),
    wickSum k (fun l ↦ T₁ l + T₂ l) = wickSum k T₁ + wickSum k T₂
  | 0, _, _ => by simp [wickSum, map_add]
  | k + 1, T₁, T₂ => by
    simp only [wickSum, wickSum_add k, raise_add, Finset.sum_add_distrib]

lemma wickSum_finset_sum {κ : Type*} (s : Finset κ) : ∀ (k : ℕ) (F : κ → List ι → ℝ),
    wickSum k (fun l ↦ ∑ x ∈ s, F x l) = ∑ x ∈ s, wickSum k (F x)
  | 0, F => by simp [wickSum, map_sum]
  | k + 1, F => by
    simp only [wickSum, wickSum_finset_sum s k, raise_sum]
    exact Finset.sum_comm

lemma wickSum_smul : ∀ (k : ℕ) (c : ℝ) (T : List ι → ℝ),
    wickSum k (fun l ↦ c * T l) = C c * wickSum k T
  | 0, c, T => by simp [wickSum]
  | k + 1, c, T => by
    simp only [wickSum, wickSum_smul k c, raise_C_mul, ← Finset.mul_sum]

lemma wickSum_eq_sum_ofFn : ∀ (k : ℕ) (T : List ι → ℝ),
    wickSum k T = ∑ f : Fin k → ι, C (T (List.ofFn f)) * wick (List.ofFn f)
  | 0, T => by
    have huniq : (Finset.univ : Finset (Fin 0 → ι)) = {Fin.elim0} := by
      ext f
      simp only [Finset.mem_univ, Finset.mem_singleton, true_iff]
      exact Subsingleton.elim f Fin.elim0
    rw [huniq, Finset.sum_singleton]; simp [wickSum, wick]
  | k + 1, T => by
    rw [wickSum]
    simp only [wickSum_eq_sum_ofFn k, raise_sum, raise_C_mul]
    let e : ι × (Fin k → ι) ≃ (Fin (k + 1) → ι) :=
      { toFun := fun p ↦ Fin.cons p.1 p.2
        invFun := fun f ↦ (f 0, Fin.tail f)
        left_inv := fun ⟨x, f⟩ ↦ by ext <;> simp
        right_inv := fun f ↦ Fin.cons_self_tail f }
    rw [← e.sum_comp, Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun g _ ↦ ?_
    simp [e, List.ofFn_succ, wick]

/-- `wickSum k T` is an `ouL`-eigenfunction with eigenvalue `-k`. -/
lemma ouL_wickSum [DecidableEq ι] : ∀ (k : ℕ) (T : List ι → ℝ),
    ouL (wickSum k T) = -(C (k : ℝ) * wickSum k T)
  | 0, T => by simp [wickSum, ouL_C]
  | k + 1, T => by
    simp only [wickSum, map_sum, ouL_raise, ouL_wickSum k, Nat.cast_add, Nat.cast_one, map_add,
      map_one]
    have hneg : ∀ a : ι, raise a (-(C (k : ℝ) * wickSum k (fun l ↦ T (a :: l))))
        = -(C (k : ℝ) * raise a (wickSum k (fun l ↦ T (a :: l)))) := fun a ↦ by
      have h1 : -(C (k : ℝ) * wickSum k (fun l ↦ T (a :: l)))
          = C (-(k : ℝ)) * wickSum k (fun l ↦ T (a :: l)) := by simp
      rw [h1, raise_C_mul]; simp
    simp only [hneg, Finset.mul_sum, ← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun a _ ↦ by ring

/-- Distinct `ouL` eigenspaces are orthogonal under any Gaussian expectation. -/
lemma ouL_eigen_orthog {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
    {P Q : MvPolynomial ι ℝ} {a b : ℝ}
    (hP : ouL P = -(C a * P)) (hQ : ouL Q = -(C b * Q)) (hne : a ≠ b) :
    E (P * Q) = 0 := by
  have h1 := gE_mul_ouL hE P Q
  have h2 := gE_mul_ouL hE Q P
  rw [hQ, show P * -(C b * Q) = C (-b) * (P * Q) by simp; ring, C_mul_apply] at h1
  rw [hP, show Q * -(C a * P) = C (-a) * (P * Q) by simp; ring, C_mul_apply, gam_comm] at h2
  have hsub : (a - b) * E (P * Q) = 0 := by linarith
  exact (mul_eq_zero.1 hsub).resolve_left (sub_ne_zero.2 hne)

/-- Slot insertion `insertAt p c T [a₁,…,a_k] = T [a₁,…,a_p, c, a_{p+1},…,a_k]`. -/
def insertAt : ℕ → ι → (List ι → ℝ) → List ι → ℝ
  | 0, c, T, l => T (c :: l)
  | _ + 1, _, _, [] => 0
  | p + 1, c, T, a :: l => insertAt p c (fun u ↦ T (a :: u)) l

lemma pderiv_wickSum [DecidableEq ι] : ∀ (k : ℕ) (c : ι) (T : List ι → ℝ),
    pderiv c (wickSum (k + 1) T) = ∑ p ∈ Finset.range (k + 1), wickSum k (insertAt p c T)
  | 0, c, T => by
    simp only [wickSum, map_sum, pderiv_C, raise, sub_zero]
    have h1 : ∀ a : ι, pderiv c (X a * C (T [a]))
        = if a = c then C (T [a]) else 0 := fun a ↦ by
      rw [pderiv_mul, pderiv_X_ite', pderiv_C, mul_zero, add_zero]
      by_cases hac : a = c
      · subst hac; simp
      · simp [hac]
    simp_rw [h1]
    simp [insertAt]
  | k + 1, c, T => by
    conv_lhs => rw [wickSum]
    simp only [map_sum, pderiv_raise, pderiv_wickSum k c]
    rw [Finset.sum_add_distrib, Finset.sum_range_succ']
    have h0 : (∑ a : ι, if a = c then wickSum (k + 1) (fun l ↦ T (a :: l)) else 0)
        = wickSum (k + 1) (insertAt 0 c T) := by
      rw [Finset.sum_eq_single c]
      · simp [insertAt]
      · intro a _ hac; simp [hac]
      · simp
    have hrest : (∑ a : ι, raise a (∑ p ∈ Finset.range (k + 1),
          wickSum k (insertAt p c (fun l ↦ T (a :: l)))))
        = ∑ p ∈ Finset.range (k + 1), wickSum (k + 1) (insertAt (p + 1) c T) := by
      simp only [raise_sum]
      rw [Finset.sum_comm]
      exact Finset.sum_congr rfl fun p _ ↦ rfl
    rw [h0, hrest]

lemma sum_normSqSum_insertAt : ∀ (k p : ℕ) (_hp : p < k + 1) (T : List ι → ℝ),
    (∑ c : ι, normSqSum k (insertAt p c T)) = normSqSum (k + 1) T
  | 0, 0, _, _ => rfl
  | 0, _ + 1, hp, _ => by omega
  | _ + 1, 0, _, _ => rfl
  | k + 1, p + 1, hp, T => by
    conv_rhs => rw [normSqSum]
    conv_lhs => enter [2, c]; rw [show insertAt (p + 1) c T = _ from rfl, normSqSum]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun a _ ↦
      sum_normSqSum_insertAt k p (by omega) (fun u ↦ T (a :: u))

/-- Permutation invariance on `List ι`. -/
def IsPermInv (T : List ι → ℝ) : Prop :=
  ∀ {l₁ l₂ : List ι}, l₁.Perm l₂ → T l₁ = T l₂

omit [Fintype ι] in
lemma IsPermInv.cons {T : List ι → ℝ} (hT : IsPermInv T) (a : ι) :
    IsPermInv (fun l ↦ T (a :: l)) :=
  fun h ↦ hT (h.cons a)

omit [Fintype ι] in
lemma insertAt_eq_of_permInv {T : List ι → ℝ} (hT : IsPermInv T) :
    ∀ (p : ℕ) (c : ι) (l : List ι), p ≤ l.length → insertAt p c T l = T (c :: l)
  | 0, _, _, _ => rfl
  | _ + 1, _, [], hp => by simp at hp
  | p + 1, c, a :: l, hp => by
    simp only [List.length_cons] at hp
    rw [insertAt, insertAt_eq_of_permInv (hT.cons a) p c l (by omega)]
    exact hT (List.Perm.swap c a l)

lemma pderiv_wickSum_permInv [DecidableEq ι] {k : ℕ} {B : List ι → ℝ} (hB : IsPermInv B) (c : ι) :
    pderiv c (wickSum (k + 1) B) = C ((k + 1 : ℕ) : ℝ) * wickSum k (fun l ↦ B (c :: l)) := by
  rw [pderiv_wickSum k c B]
  have h1 : ∀ p ∈ Finset.range (k + 1),
      wickSum k (insertAt p c B) = wickSum k (fun l ↦ B (c :: l)) := fun p hp ↦
    wickSum_congr k fun l hl ↦
      insertAt_eq_of_permInv hB p c l (by have := Finset.mem_range.1 hp; omega)
  rw [Finset.sum_congr rfl h1, Finset.sum_const, Finset.card_range, nsmul_eq_mul, map_natCast]

end raising

/-! ### `L²` norm bound and symmetric isometry -/

section l2_bound

lemma gE_wickSum_sq_le (d : ℕ) : ∀ (k : ℕ) (T : List (Fin d) → ℝ),
    gaussE d (wickSum k T ^ 2) ≤ (Nat.factorial k : ℝ) * normSqSum k T
  | 0, T => by
    have hE := gaussE_isGaussianExpectation d
    rw [wickSum, sq, ← C_mul, gE_C hE, normSqSum, Nat.factorial_zero, Nat.cast_one, one_mul, sq]
  | k + 1, T => by
    have hE := gaussE_isGaussianExpectation d
    set I := wickSum (k + 1) T
    have hou := gE_mul_ouL hE I I
    rw [ouL_wickSum (k + 1) T,
      show I * -(C ((k + 1 : ℕ) : ℝ) * I) = C (-((k + 1 : ℕ) : ℝ)) * I ^ 2 by simp [sq]; ring,
      C_mul_apply] at hou
    have hgam_eq : gaussE d (gam I I) = ∑ c : Fin d, gaussE d (pderiv c I ^ 2) := by
      unfold gam; simp only [map_sum, sq]
    have hI_eq : ((k + 1 : ℕ) : ℝ) * gaussE d (I ^ 2)
        = ∑ c : Fin d, gaussE d (pderiv c I ^ 2) := by linarith only [hou, hgam_eq]
    have hpd_le : ∀ c : Fin d, gaussE d (pderiv c I ^ 2)
        ≤ ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
            gaussE d (wickSum k (insertAt p c T) ^ 2) := fun c ↦ by
      rw [pderiv_wickSum k c T]
      set S_p := ∑ p ∈ Finset.range (k + 1), wickSum k (insertAt p c T)
      set R_p := C ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
        wickSum k (insertAt p c T) ^ 2
      have hpt : ∀ x : Fin d → ℝ, eval x (S_p ^ 2) ≤ eval x R_p := fun x ↦ by
        simp only [S_p, R_p, map_pow, map_mul, eval_C, map_sum]
        have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.range (k + 1)) (fun _ ↦ (1 : ℝ))
          (fun p ↦ eval x (wickSum k (insertAt p c T)))
        simpa using hcs
      have hle := integral_mono (integrable_eval (S_p ^ 2)) (integrable_eval R_p) hpt
      simp only [← gaussE_apply, R_p, C_mul_apply, map_sum] at hle
      exact hle
    have hsum_le : ((k + 1 : ℕ) : ℝ) * gaussE d (I ^ 2)
        ≤ ((k + 1 : ℕ) : ℝ) * (((k + 1 : ℕ) : ℝ) * ((Nat.factorial k : ℝ)
            * normSqSum (k + 1) T)) := by
      rw [hI_eq]
      calc ∑ c : Fin d, gaussE d (pderiv c I ^ 2)
          ≤ ∑ c : Fin d, ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              gaussE d (wickSum k (insertAt p c T) ^ 2) :=
            Finset.sum_le_sum fun c _ ↦ hpd_le c
        _ = ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              ∑ c : Fin d, gaussE d (wickSum k (insertAt p c T) ^ 2) := by
            rw [← Finset.mul_sum, Finset.sum_comm]
        _ ≤ ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              ∑ c : Fin d, (Nat.factorial k : ℝ) * normSqSum k (insertAt p c T) := by
            refine mul_le_mul_of_nonneg_left (Finset.sum_le_sum fun p _ ↦
              Finset.sum_le_sum fun c _ ↦ gE_wickSum_sq_le d k _) (Nat.cast_nonneg _)
        _ = ((k + 1 : ℕ) : ℝ) * ∑ p ∈ Finset.range (k + 1),
              (Nat.factorial k : ℝ) * normSqSum (k + 1) T := by
            congr 1
            refine Finset.sum_congr rfl fun p hp ↦ ?_
            rw [← Finset.mul_sum, sum_normSqSum_insertAt k p (Finset.mem_range.1 hp) T]
        _ = ((k + 1 : ℕ) : ℝ) * (((k + 1 : ℕ) : ℝ) * ((Nat.factorial k : ℝ)
              * normSqSum (k + 1) T)) := by
            simp [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    have hpos : (0 : ℝ) < ((k + 1 : ℕ) : ℝ) := by positivity
    have hdiv := le_of_mul_le_mul_left hsum_le hpos
    simpa only [Nat.factorial_succ, Nat.cast_mul, mul_assoc] using hdiv

lemma gE_wickSum_symm_sq {ι : Type*} [Fintype ι] [DecidableEq ι]
    {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E) :
    ∀ (k : ℕ) {S : List ι → ℝ}, IsPermInv S →
    E (wickSum k S ^ 2) = (Nat.factorial k : ℝ) * normSqSum k S
  | 0, S, _ => by rw [wickSum, sq, ← C_mul, gE_C hE, normSqSum]; ring
  | k + 1, S, hS => by
    set I := wickSum (k + 1) S
    have hou := gE_mul_ouL hE I I
    rw [ouL_wickSum (k + 1) S,
      show I * -(C ((k + 1 : ℕ) : ℝ) * I) = C (-((k + 1 : ℕ) : ℝ)) * I ^ 2 by simp [sq]; ring,
      C_mul_apply] at hou
    have hgam_eq : E (gam I I) = ∑ c : ι, E (pderiv c I ^ 2) := by
      unfold gam; simp only [map_sum, sq]
    have hI_eq : ((k + 1 : ℕ) : ℝ) * E (I ^ 2) = ∑ c : ι, E (pderiv c I ^ 2) := by
      linarith only [hou, hgam_eq]
    have hpd : ∀ c : ι, E (pderiv c I ^ 2) = ((k + 1 : ℕ) : ℝ) ^ 2
        * ((Nat.factorial k : ℝ) * normSqSum k (fun l ↦ S (c :: l))) := fun c ↦ by
      rw [pderiv_wickSum_permInv hS c, mul_pow, ← C_pow, C_mul_apply,
        gE_wickSum_symm_sq hE k (hS.cons c)]
    simp only [hpd, ← Finset.mul_sum] at hI_eq
    have hpos : ((k + 1 : ℕ) : ℝ) ≠ 0 := Nat.cast_ne_zero.2 (Nat.succ_ne_zero k)
    have hmul : ((k + 1 : ℕ) : ℝ) * E (I ^ 2)
        = ((k + 1 : ℕ) : ℝ) * ((Nat.factorial (k + 1) : ℝ) * normSqSum (k + 1) S) := by
      rw [hI_eq, Nat.factorial_succ, Nat.cast_mul, normSqSum]; ring
    exact mul_left_cancel₀ hpos hmul

end l2_bound

/-! ### Contractions and Pascal Wiener–Itô product formula -/

section product

variable {ι : Type*} [Fintype ι]

/-- `r`-fold Euclidean inner product on words of length `r`. -/
def innerR : ℕ → (List ι → ℝ) → (List ι → ℝ) → ℝ
  | 0, f, g => f [] * g []
  | r + 1, f, g => ∑ c : ι, innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))

lemma innerR_congr : ∀ (r : ℕ) {f₁ f₂ g₁ g₂ : List ι → ℝ},
    (∀ w, w.length = r → f₁ w = f₂ w) → (∀ w, w.length = r → g₁ w = g₂ w) →
    innerR r f₁ g₁ = innerR r f₂ g₂
  | 0, _, _, _, _, hf, hg => by simp [innerR, hf [] rfl, hg [] rfl]
  | r + 1, _, _, _, _, hf, hg => Finset.sum_congr rfl fun c _ ↦
      innerR_congr r (fun w hw ↦ hf (c :: w) (by simp [hw]))
        (fun w hw ↦ hg (c :: w) (by simp [hw]))

lemma innerR_sq_le : ∀ (r : ℕ) (f g : List ι → ℝ),
    (innerR r f g) ^ 2 ≤ normSqSum r f * normSqSum r g
  | 0, f, g => by simp [innerR, normSqSum, mul_pow]
  | r + 1, f, g => by
    simp only [innerR, normSqSum]
    have h1 : (∑ c : ι, innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))) ^ 2
        ≤ (∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|) ^ 2 := by
      have habs := Finset.abs_sum_le_sum_abs
        (fun c : ι ↦ innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))) Finset.univ
      rw [← sq_abs]
      exact pow_le_pow_left₀ (abs_nonneg _) habs 2
    have h2 : ∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|
        ≤ ∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w)))
            * √(normSqSum r (fun w ↦ g (c :: w))) := by
      refine Finset.sum_le_sum fun c _ ↦ ?_
      have hi := innerR_sq_le r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))
      rw [← Real.sqrt_sq_eq_abs]
      exact (Real.sqrt_le_sqrt hi).trans_eq (Real.sqrt_mul (normSqSum_nonneg r _) _)
    have h2_sq : (∑ c : ι, |innerR r (fun w ↦ f (c :: w)) (fun w ↦ g (c :: w))|) ^ 2
        ≤ (∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w)))
            * √(normSqSum r (fun w ↦ g (c :: w)))) ^ 2 :=
      pow_le_pow_left₀ (Finset.sum_nonneg fun _ _ ↦ abs_nonneg _) h2 2
    have hcs := Finset.sum_mul_sq_le_sq_mul_sq (Finset.univ : Finset ι)
      (fun c ↦ √(normSqSum r (fun w ↦ f (c :: w))))
      (fun c ↦ √(normSqSum r (fun w ↦ g (c :: w))))
    have hsq_f : (∑ c : ι, √(normSqSum r (fun w ↦ f (c :: w))) ^ 2)
        = ∑ c : ι, normSqSum r (fun w ↦ f (c :: w)) :=
      Finset.sum_congr rfl fun c _ ↦ Real.sq_sqrt (normSqSum_nonneg r _)
    have hsq_g : (∑ c : ι, √(normSqSum r (fun w ↦ g (c :: w))) ^ 2)
        = ∑ c : ι, normSqSum r (fun w ↦ g (c :: w)) :=
      Finset.sum_congr rfl fun c _ ↦ Real.sq_sqrt (normSqSum_nonneg r _)
    rw [hsq_f, hsq_g] at hcs
    exact (h1.trans h2_sq).trans hcs

/-- Contraction kernel `(A ⊗_r B)` with `p` free slots from `A` and `q` free slots from `B`. -/
def conPQ (p r : ℕ) (A B : List ι → ℝ) (l : List ι) : ℝ :=
  innerR r (fun w ↦ A (l.take p ++ w)) (fun w ↦ B (l.drop p ++ w))

lemma normSqSum_conPQ_le (p q r : ℕ) (A B : List ι → ℝ) :
    normSqSum (p + q) (conPQ p r A B) ≤ normSqSum (p + r) A * normSqSum (q + r) B := by
  have h1 : normSqSum (p + q) (conPQ p r A B)
      ≤ sumWords (p + q) (fun l ↦
          normSqSum r (fun w ↦ A (l.take p ++ w)) * normSqSum r (fun w ↦ B (l.drop p ++ w))) := by
    rw [normSqSum_eq_sumWords]
    exact sumWords_mono _ fun _ _ ↦ innerR_sq_le r _ _
  have h2 : sumWords (p + q) (fun l ↦
        normSqSum r (fun w ↦ A (l.take p ++ w)) * normSqSum r (fun w ↦ B (l.drop p ++ w)))
      = sumWords p (fun u ↦ normSqSum r (fun w ↦ A (u ++ w)))
        * sumWords q (fun v ↦ normSqSum r (fun w ↦ B (v ++ w))) :=
    sumWords_mul_split p q (fun u ↦ normSqSum r (fun w ↦ A (u ++ w)))
      (fun v ↦ normSqSum r (fun w ↦ B (v ++ w)))
  have h3 : sumWords p (fun u ↦ normSqSum r (fun w ↦ A (u ++ w))) = normSqSum (p + r) A := by
    simp_rw [normSqSum_eq_sumWords]
    exact sumWords_append p r (fun w ↦ (A w) ^ 2)
  have h4 : sumWords q (fun v ↦ normSqSum r (fun w ↦ B (v ++ w))) = normSqSum (q + r) B := by
    simp_rw [normSqSum_eq_sumWords]
    exact sumWords_append q r (fun w ↦ (B w) ^ 2)
  rw [h2, h3, h4] at h1
  exact h1

/-- Wiener–Itô contraction coefficient `r! C(j, r) C(k, r)`. -/
def prodCoeff (j k r : ℕ) : ℝ :=
  ((Nat.factorial r * Nat.choose j r * Nat.choose k r : ℕ) : ℝ)

/-- `r`-contraction summand in `wickSum j A * wickSum k B`. -/
def wickProdTerm (j k r : ℕ) (A B : List ι → ℝ) : MvPolynomial ι ℝ :=
  if r ≤ j ∧ r ≤ k then
    C (prodCoeff j k r) * wickSum ((j - r) + (k - r)) (conPQ (j - r) r A B)
  else 0

omit [Fintype ι] in
private lemma perm_cons_append_cons (a : ι) (u w : List ι) :
    (a :: (u ++ w)).Perm (u ++ (a :: w)) := by
  induction u with
  | nil => exact List.Perm.refl _
  | cons x u ih => exact (List.Perm.swap x a (u ++ w)).trans ((ih).cons x)

private lemma succ_mul_choose_succ_eq : ∀ (k' r' : ℕ),
    (r' + 1) * Nat.choose (k' + 1) (r' + 1) = (k' + 1) * Nat.choose k' r'
  | 0, 0 => by simp
  | 0, _ + 1 => by
    rw [Nat.choose_eq_zero_of_lt (by omega), Nat.choose_eq_zero_of_lt (by omega)]; rfl
  | k' + 1, 0 => by simp
  | k' + 1, r'' + 1 => by
    have ih1 := succ_mul_choose_succ_eq k' r''
    have ih2 := succ_mul_choose_succ_eq k' (r'' + 1)
    have hc1 := Nat.choose_succ_succ (k' + 1) (r'' + 1)
    have hc2 := Nat.choose_succ_succ k' r''
    calc (r'' + 1 + 1) * Nat.choose (k' + 1 + 1) (r'' + 1 + 1)
        = (r'' + 1) * Nat.choose (k' + 1) (r'' + 1) + Nat.choose (k' + 1) (r'' + 1)
          + (r'' + 1 + 1) * Nat.choose (k' + 1) (r'' + 1 + 1) := by rw [hc1]; ring
      _ = (k' + 1) * Nat.choose k' r'' + (Nat.choose k' r'' + Nat.choose k' (r'' + 1))
          + (k' + 1) * Nat.choose k' (r'' + 1) := by rw [ih1, ih2, hc2]
      _ = (k' + 1 + 1) * Nat.choose (k' + 1) (r'' + 1) := by rw [hc2]; ring

private lemma prodCoeff_pascal (j k' r' : ℕ) :
    prodCoeff j (k' + 1) (r' + 1) + ((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r'
      = prodCoeff (j + 1) (k' + 1) (r' + 1) := by
  unfold prodCoeff
  have h1 := succ_mul_choose_succ_eq k' r'
  have hnat : Nat.factorial (r' + 1) * Nat.choose j (r' + 1) * Nat.choose (k' + 1) (r' + 1)
        + (k' + 1) * (Nat.factorial r' * Nat.choose j r' * Nat.choose k' r')
      = Nat.factorial (r' + 1) * Nat.choose (j + 1) (r' + 1) * Nat.choose (k' + 1) (r' + 1) := by
    rw [Nat.choose_succ_succ j r', Nat.factorial_succ]
    calc (r' + 1) * Nat.factorial r' * Nat.choose j (r' + 1) * Nat.choose (k' + 1) (r' + 1)
          + (k' + 1) * (Nat.factorial r' * Nat.choose j r' * Nat.choose k' r')
        = Nat.factorial r' * Nat.choose j (r' + 1) * ((r' + 1) * Nat.choose (k' + 1) (r' + 1))
          + Nat.factorial r' * Nat.choose j r' * ((k' + 1) * Nat.choose k' r') := by ring
      _ = Nat.factorial r' * Nat.choose j (r' + 1) * ((r' + 1) * Nat.choose (k' + 1) (r' + 1))
          + Nat.factorial r' * Nat.choose j r' * ((r' + 1) * Nat.choose (k' + 1) (r' + 1)) := by
          rw [h1]
      _ = (r' + 1) * Nat.factorial r' * (Nat.choose j r' + Nat.choose j (r' + 1))
          * Nat.choose (k' + 1) (r' + 1) := by ring
  exact_mod_cast hnat

/-- **Nourdin–Peccati Wiener–Itô product formula**: for permutation-invariant `A, B`,
`wickSum j A * wickSum k B = ∑_{r = 0}^j wickProdTerm j k r A B`. -/
theorem wickSum_mul_symm [DecidableEq ι] : ∀ (j k : ℕ) {A B : List ι → ℝ},
    IsPermInv A → IsPermInv B →
    wickSum j A * wickSum k B = ∑ r ∈ Finset.range (j + 1), wickProdTerm j k r A B
  | 0, k, A, B, _, _ => by
    simp only [Finset.range_one, Finset.sum_singleton, wickProdTerm, le_refl, Nat.zero_le,
      and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero, Nat.choose_zero_right, mul_one,
      Nat.cast_one, map_one, one_mul, Nat.sub_zero, zero_add]
    conv_lhs => rw [wickSum]
    rw [← wickSum_smul]
    exact wickSum_congr k fun l _ ↦ by simp [conPQ, innerR]
  | j + 1, 0, A, B, _, _ => by
    rw [Finset.sum_range_succ']
    have htail : ∑ r' ∈ Finset.range (j + 1), wickProdTerm (j + 1) 0 (r' + 1) A B = 0 :=
      Finset.sum_eq_zero fun r' _ ↦ by simp [wickProdTerm]
    rw [htail, zero_add]
    simp only [wickProdTerm, Nat.zero_le, and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero,
      Nat.choose_zero_right, mul_one, Nat.cast_one, map_one, one_mul, Nat.sub_zero, add_zero]
    conv_lhs => rw [show wickSum 0 B = C (B []) from rfl]
    rw [mul_comm, ← wickSum_smul]
    refine wickSum_congr (j + 1) fun l hl ↦ ?_
    simp [conPQ, innerR, List.take_of_length_le (le_of_eq hl),
      List.drop_eq_nil_of_le (le_of_eq hl), mul_comm]
  | j + 1, k' + 1, A, B, hA, hB => by
    conv_lhs => rw [wickSum]
    rw [Finset.sum_mul]
    simp only [raise_mul_eq]
    rw [Finset.sum_add_distrib]
    have hsum1 : (∑ a : ι, raise a (wickSum j (fun l ↦ A (a :: l)) * wickSum (k' + 1) B))
        = ∑ r ∈ Finset.range (j + 1),
            if r ≤ k' + 1 then
              C (prodCoeff j (k' + 1) r)
                * wickSum ((j + 1 - r) + (k' + 1 - r)) (conPQ (j + 1 - r) r A B)
            else 0 := by
      have hih : ∀ a : ι, wickSum j (fun l ↦ A (a :: l)) * wickSum (k' + 1) B
          = ∑ r ∈ Finset.range (j + 1), wickProdTerm j (k' + 1) r (fun l ↦ A (a :: l)) B :=
        fun a ↦ wickSum_mul_symm j (k' + 1) (hA.cons a) hB
      simp only [hih, raise_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r hr ↦ ?_
      have hrj : r ≤ j := Nat.lt_succ_iff.1 (Finset.mem_range.1 hr)
      simp only [wickProdTerm, hrj, true_and]
      by_cases hrk : r ≤ k' + 1
      · simp only [hrk, ↓reduceIte, raise_C_mul, ← Finset.mul_sum]
        congr 1
        have hm : ((j - r) + (k' + 1 - r)) + 1 = (j + 1 - r) + (k' + 1 - r) := by omega
        let Tnext : List ι → ℝ := fun l' ↦ match l' with
          | [] => 0
          | a :: l => conPQ (j - r) r (fun u ↦ A (a :: u)) B l
        change (∑ a : ι, raise a (wickSum ((j - r) + (k' + 1 - r)) (fun l ↦ Tnext (a :: l)))) = _
        rw [show (∑ a : ι, raise a (wickSum ((j - r) + (k' + 1 - r)) (fun l ↦ Tnext (a :: l))))
          = wickSum (((j - r) + (k' + 1 - r)) + 1) Tnext from rfl]
        refine wickSum_eq_of_eq hm fun l' hl' ↦ ?_
        cases l' with
        | nil => simp at hl'
        | cons a l =>
          have hsub : j + 1 - r = (j - r) + 1 := by omega
          simp [Tnext, conPQ, hsub]
      · simp [hrk, raise_zero]
    have hsum2 : (∑ a : ι, wickSum j (fun l ↦ A (a :: l)) * pderiv a (wickSum (k' + 1) B))
        = ∑ r' ∈ Finset.range (j + 1),
            if r' ≤ k' then
              C (((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r')
                * wickSum ((j - r') + (k' - r')) (conPQ (j - r') (r' + 1) A B)
            else 0 := by
      simp only [pderiv_wickSum_permInv hB]
      have hmul : ∀ a : ι, wickSum j (fun l ↦ A (a :: l))
            * (C ((k' + 1 : ℕ) : ℝ) * wickSum k' (fun l ↦ B (a :: l)))
          = C ((k' + 1 : ℕ) : ℝ)
            * ∑ r' ∈ Finset.range (j + 1),
                wickProdTerm j k' r' (fun l ↦ A (a :: l)) (fun l ↦ B (a :: l)) := fun a ↦ by
        rw [← mul_assoc, mul_comm (wickSum j _) (C _), mul_assoc,
          wickSum_mul_symm j k' (hA.cons a) (hB.cons a)]
      simp only [hmul, Finset.mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r' hr' ↦ ?_
      have hrj : r' ≤ j := Nat.lt_succ_iff.1 (Finset.mem_range.1 hr')
      simp only [wickProdTerm, hrj, true_and]
      by_cases hrk : r' ≤ k'
      · simp only [hrk, ↓reduceIte, ← mul_assoc, ← C_mul, ← Finset.mul_sum]
        congr 1
        rw [← wickSum_finset_sum]
        refine wickSum_congr ((j - r') + (k' - r')) fun l _ ↦ ?_
        unfold conPQ
        change (∑ a : ι, innerR r'
            (fun w ↦ A (a :: (l.take (j - r') ++ w)))
            (fun w ↦ B (a :: (l.drop (j - r') ++ w))))
          = ∑ a : ι, innerR r'
            (fun w ↦ A (l.take (j - r') ++ (a :: w)))
            (fun w ↦ B (l.drop (j - r') ++ (a :: w)))
        exact Finset.sum_congr rfl fun a _ ↦ innerR_congr r'
          (fun w _ ↦ hA (perm_cons_append_cons a _ w))
          (fun w _ ↦ hB (perm_cons_append_cons a _ w))
      · simp [hrk]
    rw [hsum1, hsum2, Finset.sum_range_succ' _ (j + 1), Finset.sum_range_succ']
    have hr0 : (if 0 ≤ k' + 1 then
          C (prodCoeff j (k' + 1) 0)
            * wickSum ((j + 1 - 0) + (k' + 1 - 0)) (conPQ (j + 1 - 0) 0 A B)
        else 0) = wickProdTerm (j + 1) (k' + 1) 0 A B := by
      simp [wickProdTerm, prodCoeff]
    rw [hr0]
    have hcomb : (∑ k ∈ Finset.range j,
            if k + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (k + 1))
                * wickSum ((j + 1 - (k + 1)) + (k' + 1 - (k + 1)))
                    (conPQ (j + 1 - (k + 1)) (k + 1) A B)
            else 0)
          + (∑ r' ∈ Finset.range (j + 1),
              if r' ≤ k' then
                C (((k' + 1 : ℕ) : ℝ) * prodCoeff j k' r')
                  * wickSum ((j - r') + (k' - r')) (conPQ (j - r') (r' + 1) A B)
              else 0)
        = ∑ r' ∈ Finset.range (j + 1), wickProdTerm (j + 1) (k' + 1) (r' + 1) A B := by
      -- Extend the first sum from `range j` to `range (j + 1)` (`choose j (j + 1) = 0`):
      have hext : (∑ r' ∈ Finset.range j,
            if r' + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (r' + 1))
                * wickSum ((j + 1 - (r' + 1)) + (k' + 1 - (r' + 1)))
                    (conPQ (j + 1 - (r' + 1)) (r' + 1) A B)
            else 0)
          = ∑ r' ∈ Finset.range (j + 1),
            if r' + 1 ≤ k' + 1 then
              C (prodCoeff j (k' + 1) (r' + 1))
                * wickSum ((j + 1 - (r' + 1)) + (k' + 1 - (r' + 1)))
                    (conPQ (j + 1 - (r' + 1)) (r' + 1) A B)
            else 0 := by
        rw [Finset.sum_range_succ]
        have hz : prodCoeff j (k' + 1) (j + 1) = 0 := by
          unfold prodCoeff
          rw [Nat.choose_eq_zero_of_lt (Nat.lt_succ_self j)]
          simp
        simp [hz]
      rw [hext, ← Finset.sum_add_distrib]
      refine Finset.sum_congr rfl fun r' hr' ↦ ?_
      have hrj : r' + 1 ≤ j + 1 := Nat.succ_le_succ (Nat.lt_succ_iff.1 (Finset.mem_range.1 hr'))
      simp only [wickProdTerm, hrj, true_and, Nat.succ_sub_succ_eq_sub]
      by_cases hrk : r' ≤ k'
      · have hrk1 : r' + 1 ≤ k' + 1 := Nat.succ_le_succ hrk
        simp only [hrk, hrk1, ↓reduceIte, ← add_mul, ← C_add, prodCoeff_pascal]
      · have hrk1 : ¬ (r' + 1 ≤ k' + 1) := by omega
        simp [hrk, hrk1]
    linear_combination hcomb

end product

/-! ### Multiset symmetrization and `U₂`, `U₄` decomposition for `Chaos3` -/

section chaos3_u

variable {d : ℕ}

/-- Fiber-average symmetrization of `T : List (Fin d) → ℝ` on words of length `k`. -/
def symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) (m : Multiset (Fin d)) : ℝ :=
  let fib := Finset.univ.filter fun f : Fin k → Fin d ↦ Multiset.ofList (List.ofFn f) = m
  if fib.card = 0 then 0 else (∑ f ∈ fib, T (List.ofFn f)) / (fib.card : ℝ)

lemma isPermInv_symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) :
    IsPermInv (fun l ↦ symmMultiset k T (Multiset.ofList l)) :=
  fun h ↦ congrArg (symmMultiset k T) (Multiset.coe_eq_coe.2 h)

lemma wickSum_symmMultiset (k : ℕ) (T : List (Fin d) → ℝ) :
    wickSum k (fun l ↦ symmMultiset k T (Multiset.ofList l)) = wickSum k T := by
  rw [wickSum_eq_sum_ofFn, wickSum_eq_sum_ofFn]
  let φ : (Fin k → Fin d) → Multiset (Fin d) := fun f ↦ Multiset.ofList (List.ofFn f)
  rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (t := Finset.univ.image φ)
    (fun x _ ↦ Finset.mem_image_of_mem φ (Finset.mem_univ x))]
  rw [← Finset.sum_fiberwise_of_maps_to (g := φ) (t := Finset.univ.image φ)
    (fun x _ ↦ Finset.mem_image_of_mem φ (Finset.mem_univ x))]
  refine Finset.sum_congr rfl fun m _ ↦ ?_
  set fib := Finset.univ.filter fun f : Fin k → Fin d ↦ φ f = m
  rcases Finset.eq_empty_or_nonempty fib with hemp | ⟨f0, hf0⟩
  · simp [hemp]
  · have hcard0 : fib.card ≠ 0 := Finset.card_ne_zero.2 ⟨f0, hf0⟩
    have hf0_m : φ f0 = m := (Finset.mem_filter.1 hf0).2
    have hwick_eq : ∀ f ∈ fib, wick (List.ofFn f) = wick (List.ofFn f0) := fun f hf ↦ by
      have hfm : φ f = m := (Finset.mem_filter.1 hf).2
      exact wick_perm (Multiset.coe_eq_coe.1 (hfm.trans hf0_m.symm))
    have hlhs : ∑ f ∈ fib, C (symmMultiset k T (φ f)) * wick (List.ofFn f)
        = ∑ _f ∈ fib, C (((∑ g ∈ fib, T (List.ofFn g)) / (fib.card : ℝ)))
            * wick (List.ofFn f0) := by
      refine Finset.sum_congr rfl fun f hf ↦ ?_
      have hfm : φ f = m := (Finset.mem_filter.1 hf).2
      rw [hfm, hwick_eq f hf]
      simp [symmMultiset, φ, fib, hcard0]
    have hrhs : ∑ f ∈ fib, C (T (List.ofFn f)) * wick (List.ofFn f)
        = (∑ g ∈ fib, C (T (List.ofFn g))) * wick (List.ofFn f0) := by
      rw [Finset.sum_mul]
      exact Finset.sum_congr rfl fun f hf ↦ by rw [hwick_eq f hf]
    rw [hlhs, hrhs, Finset.sum_const, ← map_sum]
    have hc : (fib.card : ℕ) • (C ((∑ g ∈ fib, T (List.ofFn g)) / (fib.card : ℝ))
          * wick (List.ofFn f0))
        = C (∑ g ∈ fib, T (List.ofFn g)) * wick (List.ofFn f0) := by
      rw [nsmul_eq_mul, ← mul_assoc, ← C_eq_natCast, ← C_mul,
        mul_div_cancel₀ _ (Nat.cast_ne_zero.2 hcard0)]
    exact hc

/-- Second-chaos component `U₂(F) = 6 (η_F - E[F²])` of `‖DF‖² - 3 E[F²]`. -/
def u2P (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  6 * (etaP F - C (gaussE d (F * F)))

/-- Fourth-chaos component `U₄(F) = 3 τ_F - 6 η_F + 3 E[F²]` (`= J₄(F)`). -/
def u4P (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  3 * tauP F - 6 * etaP F + 3 * C (gaussE d (F * F))

/-- Total centered carré du champ `U(F) = 3 (τ_F - E[F²]) = U₂(F) + U₄(F)`. -/
def uTotP (F : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ :=
  3 * (tauP F - C (gaussE d (F * F)))

lemma uTotP_eq_add (F : MvPolynomial (Fin d) ℝ) : uTotP F = u2P F + u4P F := by
  unfold uTotP u2P u4P; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.ouL_u2P {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ouL (u2P F) = -(C 2 * u2P F) := by
  have hE := gaussE_isGaussianExpectation d
  unfold u2P
  rw [ofNat_mul_apply, map_sub, hF.ouL_etaP hE, ouL_C, sub_zero, map_ofNat]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.ouL_u4P {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    ouL (u4P F) = -(C 4 * u4P F) := by
  have hE := gaussE_isGaussianExpectation d
  unfold u4P
  rw [map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.ouL_tauP, hF.ouL_etaP hE, ouL_C, map_ofNat]
  ring

/-- Symmetric length-2 kernel `kerU2 F` representing `u2P F = wickSum 2 (kerU2 F)`. -/
def rawKerU2 (F : MvPolynomial (Fin d) ℝ) : List (Fin d) → ℝ
  | [i, j] => 6 * gramM F i j
  | _ => 0

def kerU2 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  symmMultiset 2 (rawKerU2 F) (Multiset.ofList l)

lemma isPermInv_kerU2 (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU2 F) :=
  isPermInv_symmMultiset 2 (rawKerU2 F)

lemma _root_.Grothe.LowerAnalytic.Chaos3.u2P_eq_wickSum
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    u2P F = wickSum 2 (kerU2 F) := by
  have hE := gaussE_isGaussianExpectation d
  change u2P F = wickSum 2 (fun l ↦ symmMultiset 2 (rawKerU2 F) (Multiset.ofList l))
  rw [wickSum_symmMultiset]
  simp only [wickSum, rawKerU2, raise, pderiv_C, sub_zero]
  simp only [Finset.mul_sum, map_sum, pderiv_mul, pderiv_C, pderiv_X_ite',
    mul_zero, add_zero]
  rw [u2P, hF.etaP_eq_quad, ← hF.trace_gramM hE]
  have hdiag : ∀ i : Fin d, (∑ j : Fin d,
      (C (if j = i then (1 : ℝ) else 0) : MvPolynomial (Fin d) ℝ) * C (6 * gramM F i j))
      = C (6 * gramM F i i) := fun i ↦ by
    rw [Finset.sum_eq_single i]
    · simp
    · intro j _ hji; simp [hji]
    · simp
  have hexp : ∑ a : Fin d, (∑ b : Fin d, X a * (X b * C (6 * gramM F a b))
        - ∑ b : Fin d, C (if b = a then (1 : ℝ) else 0) * C (6 * gramM F a b))
      = (∑ a : Fin d, ∑ b : Fin d, C (6 * gramM F a b) * (X a * X b))
        - ∑ a : Fin d, C (6 * gramM F a a) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    congr 1
    · exact Finset.sum_congr rfl fun b _ ↦ by ring
    · exact hdiag a
  rw [hexp, map_sum]
  simp only [← map_ofNat C 6, mul_sub, Finset.mul_sum, ← mul_assoc, ← C_mul]

/-- Symmetric length-2 kernel `kerDF F i` representing `pderiv i F = wickSum 2 (kerDF F i)`. -/
def rawKerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) : List (Fin d) → ℝ
  | [a, b] => 3 * cubicKernel F b a i
  | _ => 0

def kerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) (l : List (Fin d)) : ℝ :=
  symmMultiset 2 (rawKerDF F i) (Multiset.ofList l)

lemma isPermInv_kerDF (F : MvPolynomial (Fin d) ℝ) (i : Fin d) : IsPermInv (kerDF F i) :=
  isPermInv_symmMultiset 2 (rawKerDF F i)

lemma kerDF_pair (F : MvPolynomial (Fin d) ℝ) (i c b : Fin d) :
    kerDF F i [c, b] = 3 * cubicKernel F b c i := by
  obtain ⟨h12, _, _⟩ := cubicKernel_symm_all F
  unfold kerDF symmMultiset
  set fib := Finset.univ.filter fun f : Fin 2 → Fin d ↦
    Multiset.ofList (List.ofFn f) = Multiset.ofList [c, b]
  have hf0_mem : (![c, b] : Fin 2 → Fin d) ∈ fib := by
    simp [fib, List.ofFn_succ]
  have hcard0 : fib.card ≠ 0 := Finset.card_ne_zero.2 ⟨![c, b], hf0_mem⟩
  have hval : ∀ f ∈ fib, rawKerDF F i (List.ofFn f) = 3 * cubicKernel F b c i := fun f hf ↦ by
    have hperm : (List.ofFn f).Perm [c, b] := Multiset.coe_eq_coe.1 (Finset.mem_filter.1 hf).2
    have hlen : List.ofFn f = [f 0, f 1] := by simp [List.ofFn_succ]
    rw [hlen] at hperm ⊢
    have hmem0 : f 0 = c ∨ f 0 = b := by
      simpa using (hperm.mem_iff (a := f 0)).1 (by simp)
    rcases hmem0 with h0 | h0
    · rw [h0] at hperm ⊢
      have h1_perm : [f 1].Perm [b] := hperm.cons_inv
      have h1 : f 1 = b := by simpa using (h1_perm.mem_iff (a := f 1)).1 (by simp)
      rw [h1]; rfl
    · rw [h0] at hperm ⊢
      have hperm' : [b, f 1].Perm [b, c] := hperm.trans (List.Perm.swap b c [])
      have h1_perm : [f 1].Perm [c] := hperm'.cons_inv
      have h1 : f 1 = c := by simpa using (h1_perm.mem_iff (a := f 1)).1 (by simp)
      rw [h1, rawKerDF, h12 c b i]
  simp only [hcard0, ↓reduceIte]
  rw [Finset.sum_congr rfl hval, Finset.sum_const, nsmul_eq_mul,
    mul_div_cancel_left₀ _ (Nat.cast_ne_zero.2 hcard0)]

lemma _root_.Grothe.LowerAnalytic.Chaos3.pderiv_eq_wickSum2
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) (i : Fin d) :
    pderiv i F = wickSum 2 (kerDF F i) := by
  set D := pderiv i F - wickSum 2 (kerDF F i)
  have hou : ouL D = -(2 * D) := by
    dsimp only [D]
    have h2 : C ((2 : ℕ) : ℝ) = (2 : MvPolynomial (Fin d) ℝ) := by
      rw [Nat.cast_ofNat, map_ofNat]
    rw [map_sub, hF.ouL_pderiv i, ouL_wickSum 2, h2]
    ring
  have hpd0 : ∀ c : Fin d, pderiv c D = 0 := fun c ↦ by
    dsimp only [D]
    rw [map_sub, hF.pderiv2_eq_sum c i, pderiv_wickSum_permInv (isPermInv_kerDF F i) c]
    simp only [wickSum, raise, pderiv_C, sub_zero, Finset.mul_sum]
    rw [sub_eq_zero]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    have h2 : (C ((1 + 1 : ℕ) : ℝ) : MvPolynomial (Fin d) ℝ) = C 2 := by norm_num
    rw [kerDF_pair F i c b, h2]
    calc C (6 * cubicKernel F b c i) * X b
        = (C 2 * C (3 * cubicKernel F b c i)) * X b := by rw [← C_mul]; congr 2; ring
      _ = C 2 * (X b * C (3 * cubicKernel F b c i)) := by ring
  have hou0 : ouL D = 0 := by simp [ouL_apply, hpd0]
  rw [hou0] at hou
  have hzero : D = 0 := by
    have h2 : (2 : MvPolynomial (Fin d) ℝ) * D = 0 := neg_eq_zero.1 hou.symm
    have hhalf : C (1 / 2 : ℝ) * ((2 : MvPolynomial (Fin d) ℝ) * D) = D := by
      rw [← map_ofNat C 2, ← mul_assoc, ← C_mul]; norm_num
    rw [← hhalf, h2, mul_zero]
  exact sub_eq_zero.1 hzero

def rawKerU4 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  ∑ i : Fin d, conPQ 2 0 (kerDF F i) (kerDF F i) l

def kerU4 (F : MvPolynomial (Fin d) ℝ) (l : List (Fin d)) : ℝ :=
  symmMultiset 4 (rawKerU4 F) (Multiset.ofList l)

lemma isPermInv_kerU4 (F : MvPolynomial (Fin d) ℝ) : IsPermInv (kerU4 F) :=
  isPermInv_symmMultiset 4 (rawKerU4 F)

lemma _root_.Grothe.LowerAnalytic.Chaos3.u4P_eq_wickSum
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    u4P F = wickSum 4 (kerU4 F) := by
  change u4P F = wickSum 4 (fun l ↦ symmMultiset 4 (rawKerU4 F) (Multiset.ofList l))
  rw [wickSum_symmMultiset]
  -- Decompose `gam F F` in two ways into `V_4 ⊕ V_2 ⊕ V_0` and apply `P ↦ ouL (ouL P + 2 * P)`:
  have hgam1 : gam F F = u4P F + u2P F + C (3 * gaussE d (F * F)) := by
    unfold u4P u2P tauP
    have h3 : (3 : MvPolynomial (Fin d) ℝ) * (C (1 / 3) * gam F F) = gam F F := by
      rw [← map_ofNat C 3, ← mul_assoc, ← C_mul]; norm_num
    rw [C_mul, map_ofNat]; linear_combination -h3
  have hgam2 : gam F F = wickSum 4 (rawKerU4 F)
      + ∑ i : Fin d, wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
      + ∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i) := by
    unfold gam
    have hterm : ∀ i : Fin d, pderiv i F * pderiv i F
        = wickProdTerm 2 2 0 (kerDF F i) (kerDF F i)
          + wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
          + wickProdTerm 2 2 2 (kerDF F i) (kerDF F i) := fun i ↦ by
      rw [hF.pderiv_eq_wickSum2 i,
        wickSum_mul_symm 2 2 (isPermInv_kerDF F i) (isPermInv_kerDF F i)]
      simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add]
    simp only [hterm, Finset.sum_add_distrib]
    congr 2
    simp only [wickProdTerm, Nat.zero_le, and_self, ↓reduceIte, prodCoeff, Nat.factorial_zero,
      Nat.choose_zero_right, mul_one, Nat.cast_one, map_one, one_mul, Nat.sub_zero]
    exact (wickSum_finset_sum Finset.univ 4 _).symm
  -- Apply linear operator `L₄ P := ouL (ouL P + 2 * P)` (`L₄ = 8` on `V₄`, `0` on `V₂` and `V₀`):
  let L4 (P : MvPolynomial (Fin d) ℝ) : MvPolynomial (Fin d) ℝ := ouL (ouL P + 2 * P)
  have hL4_add : ∀ P Q, L4 (P + Q) = L4 P + L4 Q := fun P Q ↦ by
    dsimp only [L4]
    have hlin : ouL (P + Q) + 2 * (P + Q) = (ouL P + 2 * P) + (ouL Q + 2 * Q) := by
      rw [map_add]; ring
    rw [hlin, map_add]
  have hL4_v0 : ∀ c : ℝ, L4 (C c) = 0 := fun c ↦ by
    dsimp only [L4]; rw [ouL_C, zero_add, ← map_ofNat C 2, ← C_mul, ouL_C]
  have hL4_v2 : ∀ P, ouL P = -(C 2 * P) → L4 P = 0 := fun P hP ↦ by
    dsimp only [L4]; rw [hP, map_ofNat, show -(2 * P) + 2 * P = 0 by ring, map_zero]
  have hL4_v4 : ∀ P, ouL P = -(C 4 * P) → L4 P = 8 * P := fun P hP ↦ by
    dsimp only [L4]
    have h1 : ouL P + 2 * P = -(2 * P) := by rw [hP, map_ofNat]; ring
    rw [h1, map_neg, ofNat_mul_apply, hP, map_ofNat]; ring
  have heq_gam := congrArg L4 (hgam1.symm.trans hgam2)
  rw [hL4_add, hL4_add, hL4_v4 _ hF.ouL_u4P, hL4_v2 _ hF.ouL_u2P, hL4_v0, add_zero, add_zero]
    at heq_gam
  have hr1 : L4 (∑ i : Fin d, wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)) = 0 := by
    refine hL4_v2 _ ?_
    simp only [map_sum, Finset.mul_sum]
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    have hterm_i : wickProdTerm 2 2 1 (kerDF F i) (kerDF F i)
        = C (prodCoeff 2 2 1) * wickSum 2 (conPQ 1 1 (kerDF F i) (kerDF F i)) := by
      simp [wickProdTerm]
    rw [hterm_i, ouL_C_mul, ouL_wickSum 2, Nat.cast_ofNat]; ring
  have hr2 : L4 (∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i)) = 0 := by
    have hconst : ∃ c, (∑ i : Fin d, wickProdTerm 2 2 2 (kerDF F i) (kerDF F i)) = C c := by
      refine ⟨∑ i : Fin d, prodCoeff 2 2 2 * conPQ 0 2 (kerDF F i) (kerDF F i) [], ?_⟩
      simp [wickProdTerm, wickSum, map_sum, C_mul]
    obtain ⟨c, hc⟩ := hconst
    rw [hc, hL4_v0]
  rw [hL4_add, hL4_add, hL4_v4 _ (ouL_wickSum 4 _), hr1, hr2, add_zero, add_zero] at heq_gam
  have h8 : C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * u4P F)
      = C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * wickSum 4 (rawKerU4 F)) :=
    congrArg (C (1 / 8 : ℝ) * ·) heq_gam
  have hcancel :
      ∀ P : MvPolynomial (Fin d) ℝ, C (1 / 8 : ℝ) * ((8 : MvPolynomial (Fin d) ℝ) * P) = P :=
    fun P ↦ by rw [← map_ofNat C 8, ← mul_assoc, ← C_mul]; norm_num
  rwa [hcancel, hcancel] at h8

/-- Exact `L²` norms and cumulant relation for `u2P F`, `u4P F`, `uTotP F`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_u2P_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u2P F ^ 2) = 72 * invM F := by
  have hE := gaussE_isGaussianExpectation d
  unfold u2P
  have h6sq : (6 : MvPolynomial (Fin d) ℝ) ^ 2 = C 36 := by
    rw [← map_ofNat C 6, ← C_pow]; norm_num
  rw [mul_pow, h6sq, C_mul_apply, hF.gE_eta_sub_sq hE]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_u4P_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 2) = 54 * invU F := by
  have hE := gaussE_isGaussianExpectation d
  set dt := tauP F - C (gaussE d (F * F))
  set de := etaP F - C (gaussE d (F * F))
  have hu4 : u4P F ^ 2 = 9 * dt ^ 2 - 36 * (dt * de) + 36 * de ^ 2 := by
    have h1 : u4P F = 3 * dt - 6 * de := by unfold u4P dt de; ring
    rw [h1]; ring
  rw [hu4, map_add, map_sub, ofNat_mul_apply, ofNat_mul_apply, ofNat_mul_apply,
    hF.gE_tau_sub_sq hE, hF.gE_tau_eta_sub hE, hF.gE_eta_sub_sq hE]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_uTotP_sq {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (uTotP F ^ 2) = gaussE d (u2P F ^ 2) + gaussE d (u4P F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have horth : gaussE d (u2P F * u4P F) = 0 :=
    ouL_eigen_orthog hE hF.ouL_u2P hF.ouL_u4P (by norm_num)
  rw [uTotP_eq_add, show (u2P F + u4P F) ^ 2 = u2P F ^ 2 + 2 * (u2P F * u4P F) + u4P F ^ 2 by ring,
    map_add, map_add, ofNat_mul_apply, horth]
  ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.kappa4_eq_u2_u4
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (F ^ 4) - 3 * gaussE d (F ^ 2) ^ 2
      = 1 / 2 * gaussE d (u2P F ^ 2) + gaussE d (u4P F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  rw [hF.wick4_inv hE, hF.gE_u2P_sq, hF.gE_u4P_sq]; ring

lemma _root_.Grothe.LowerAnalytic.Chaos3.u4P_sq_le {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 2) ≤ 3 / 4 * gaussE d (u2P F ^ 2) := by
  rw [hF.gE_u4P_sq, hF.gE_u2P_sq]
  linarith [invU_le_invM F]

/-- Mode-`ℓ` chaos projection `Π_ℓ(u_j * u_k)` for `j, k ∈ {2, 4}` and `ℓ ∈ {0, 2, 4, 6, 8}`. -/
def prodProj (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) : MvPolynomial (Fin d) ℝ :=
  let uKer (m : ℕ) : List (Fin d) → ℝ := if m = 2 then kerU2 F else kerU4 F
  if j + k ≥ l ∧ (j + k - l) % 2 = 0 then
    wickProdTerm j k ((j + k - l) / 2) (uKer j) (uKer k)
  else 0

lemma ouL_prodProj (F : MvPolynomial (Fin d) ℝ) (j k l : ℕ) :
    ouL (prodProj F j k l) = -(C (l : ℝ) * prodProj F j k l) := by
  unfold prodProj
  split_ifs with h
  · unfold wickProdTerm
    split_ifs with hr
    · have hm : (j - (j + k - l) / 2) + (k - (j + k - l) / 2) = l := by omega
      rw [ouL_C_mul, hm, ouL_wickSum l]; ring
    · simp
  · simp

lemma _root_.Grothe.LowerAnalytic.Chaos3.u_mul_eq_sum_prodProj
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    {j k : ℕ} (hj : j = 2 ∨ j = 4) (hk : k = 2 ∨ k = 4) :
    (if j = 2 then u2P F else u4P F) * (if k = 2 then u2P F else u4P F)
      = prodProj F j k 0 + prodProj F j k 2 + prodProj F j k 4
        + prodProj F j k 6 + prodProj F j k 8 := by
  rcases hj with rfl | rfl <;> rcases hk with rfl | rfl
  · simp only [↓reduceIte, hF.u2P_eq_wickSum,
      wickSum_mul_symm 2 2 (isPermInv_kerU2 F) (isPermInv_kerU2 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u2P_eq_wickSum, hF.u4P_eq_wickSum,
      wickSum_mul_symm 2 4 (isPermInv_kerU2 F) (isPermInv_kerU4 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u2P_eq_wickSum, hF.u4P_eq_wickSum,
      wickSum_mul_symm 4 2 (isPermInv_kerU4 F) (isPermInv_kerU2 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring
  · simp only [↓reduceIte, show ¬ (4 = 2) by decide, hF.u4P_eq_wickSum,
      wickSum_mul_symm 4 4 (isPermInv_kerU4 F) (isPermInv_kerU4 F),
      Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, zero_add, prodProj]
    norm_num [wickProdTerm]
    ring

/-- Contraction `L²` bound matching `nearGaussContrSqExact`. -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_prodProj_sq_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    {j k l : ℕ} (hj : j = 2 ∨ j = 4) (hk : k = 2 ∨ k = 4)
    (hl : l = 0 ∨ l = 2 ∨ l = 4 ∨ l = 6 ∨ l = 8) :
    gaussE d (prodProj F j k l ^ 2)
      ≤ (nearGaussContrSqExact j k l : ℝ)
        * gaussE d ((if j = 2 then u2P F else u4P F) ^ 2)
        * gaussE d ((if k = 2 then u2P F else u4P F) ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have hu2_norm : gaussE d (u2P F ^ 2) = 2 * normSqSum 2 (kerU2 F) := by
    have h := gE_wickSum_symm_sq hE 2 (isPermInv_kerU2 F)
    rw [← hF.u2P_eq_wickSum] at h; norm_num [Nat.factorial] at h; exact h
  have hu4_norm : gaussE d (u4P F ^ 2) = 24 * normSqSum 4 (kerU4 F) := by
    have h := gE_wickSum_symm_sq hE 4 (isPermInv_kerU4 F)
    rw [← hF.u4P_eq_wickSum] at h; norm_num [Nat.factorial] at h; exact h
  -- General helper on admissible `(j, k, r, l)`:
  have hbound : ∀ (j' k' r' l' : ℕ) (A B : List (Fin d) → ℝ),
      r' ≤ j' → r' ≤ k' → (j' - r') + (k' - r') = l' →
      gaussE d (wickProdTerm j' k' r' A B ^ 2)
        ≤ (prodCoeff j' k' r') ^ 2 * (Nat.factorial l' : ℝ)
            * (normSqSum j' A * normSqSum k' B) := by
    intro j' k' r' l' A B hrj hrk hsum
    simp only [wickProdTerm, hrj, hrk, and_self, ↓reduceIte, mul_pow, ← C_pow, C_mul_apply]
    have h1 := gE_wickSum_sq_le d ((j' - r') + (k' - r')) (conPQ (j' - r') r' A B)
    have h2 := normSqSum_conPQ_le (j' - r') (k' - r') r' A B
    have hj_eq : (j' - r') + r' = j' := Nat.sub_add_cancel hrj
    have hk_eq : (k' - r') + r' = k' := Nat.sub_add_cancel hrk
    rw [hj_eq, hk_eq, hsum] at h2
    have h12 : gaussE d (wickSum ((j' - r') + (k' - r')) (conPQ (j' - r') r' A B) ^ 2)
        ≤ (Nat.factorial l' : ℝ) * (normSqSum j' A * normSqSum k' B) := by
      rw [hsum]
      rw [hsum] at h1
      exact h1.trans (mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg _))
    rw [mul_assoc]
    exact mul_le_mul_of_nonneg_left h12 (sq_nonneg _)
  rcases hj with rfl | rfl <;> rcases hk with rfl | rfl <;>
    rcases hl with rfl | rfl | rfl | rfl | rfl
  all_goals
    simp only [↓reduceIte, show ¬ (4 = 2) by decide, prodProj, nearGaussContrSqExact]
    try (norm_num [wickProdTerm]; done)
  -- Remaining 14 nonzero `(j, k, l)` triples:
  · have hb := hbound 2 2 2 0 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 2 1 2 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 2 0 4 (kerU2 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 2 2 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 1 4 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 2 4 0 6 (kerU2 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 2 2 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 1 4 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 2 0 6 (kerU4 F) (kerU2 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu2_norm, hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 4 0 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 3 2 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 2 4 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 1 6 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)
  · have hb := hbound 4 4 0 8 (kerU4 F) (kerU4 F) (by decide) (by decide) (by decide)
    norm_num [prodCoeff, Nat.factorial, Nat.choose] at hb ⊢
    rw [hu4_norm]; exact hb.trans_eq (by ring)

/-- Orthogonality of a 5-component `(0, 2, 4, 6, 8)` chaos sum. -/
private lemma gE_five_chaos_sq (P0 P2 P4 P6 P8 : MvPolynomial (Fin d) ℝ)
    (h0 : ouL P0 = -(C ((0 : ℕ) : ℝ) * P0)) (h2 : ouL P2 = -(C ((2 : ℕ) : ℝ) * P2))
    (h4 : ouL P4 = -(C ((4 : ℕ) : ℝ) * P4)) (h6 : ouL P6 = -(C ((6 : ℕ) : ℝ) * P6))
    (h8 : ouL P8 = -(C ((8 : ℕ) : ℝ) * P8)) :
    gaussE d ((P0 + P2 + P4 + P6 + P8) ^ 2)
      = gaussE d (P0 ^ 2) + gaussE d (P2 ^ 2) + gaussE d (P4 ^ 2)
        + gaussE d (P6 ^ 2) + gaussE d (P8 ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have o02 := ouL_eigen_orthog hE h0 h2 (by norm_num)
  have o04 := ouL_eigen_orthog hE h0 h4 (by norm_num)
  have o06 := ouL_eigen_orthog hE h0 h6 (by norm_num)
  have o08 := ouL_eigen_orthog hE h0 h8 (by norm_num)
  have o24 := ouL_eigen_orthog hE h2 h4 (by norm_num)
  have o26 := ouL_eigen_orthog hE h2 h6 (by norm_num)
  have o28 := ouL_eigen_orthog hE h2 h8 (by norm_num)
  have o46 := ouL_eigen_orthog hE h4 h6 (by norm_num)
  have o48 := ouL_eigen_orthog hE h4 h8 (by norm_num)
  have o68 := ouL_eigen_orthog hE h6 h8 (by norm_num)
  have hexp : (P0 + P2 + P4 + P6 + P8) ^ 2
      = P0 ^ 2 + P2 ^ 2 + P4 ^ 2 + P6 ^ 2 + P8 ^ 2
        + ((P0 * P2 + P0 * P2) + (P0 * P4 + P0 * P4) + (P0 * P6 + P0 * P6)
            + (P0 * P8 + P0 * P8) + (P2 * P4 + P2 * P4) + (P2 * P6 + P2 * P6)
            + (P2 * P8 + P2 * P8) + (P4 * P6 + P4 * P6) + (P4 * P8 + P4 * P8)
            + (P6 * P8 + P6 * P8)) := by ring
  rw [hexp]
  simp only [map_add, o02, o04, o06, o08, o24, o26, o28, o46, o48, o68, add_zero]

/-- `E[U₂⁴] ≤ 15 E[U₂²]²` (`1 + 8 + 6 = 15`). -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_u2P_four_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u2P F ^ 4) ≤ 15 * gaussE d (u2P F ^ 2) ^ 2 := by
  have hmul := hF.u_mul_eq_sum_prodProj (Or.inl rfl) (Or.inl rfl)
  simp only [↓reduceIte] at hmul
  rw [show u2P F ^ 4 = (u2P F * u2P F) ^ 2 by ring, hmul,
    gE_five_chaos_sq _ _ _ _ _ (ouL_prodProj F 2 2 0) (ouL_prodProj F 2 2 2)
      (ouL_prodProj F 2 2 4) (ouL_prodProj F 2 2 6) (ouL_prodProj F 2 2 8)]
  have b0 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inl rfl)
  have b2 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inr (Or.inl rfl))
  have b4 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl) (Or.inr (Or.inr (Or.inl rfl)))
  have b6 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl)
    (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
  have b8 := hF.gE_prodProj_sq_le (Or.inl rfl) (Or.inl rfl)
    (Or.inr (Or.inr (Or.inr (Or.inr rfl))))
  simp only [↓reduceIte, nearGaussContrSqExact] at b0 b2 b4 b6 b8
  norm_num at b0 b2 b4 b6 b8
  linarith [b0, b2, b4, b6, b8,
    show gaussE d (u2P F ^ 2) * gaussE d (u2P F ^ 2) = gaussE d (u2P F ^ 2) ^ 2 from (sq _).symm]

/-- `E[U₄⁴] ≤ 639 E[U₄²]²` (`1 + 32 + 216 + 320 + 70 = 639`). -/
lemma _root_.Grothe.LowerAnalytic.Chaos3.gE_u4P_four_le
    {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F) :
    gaussE d (u4P F ^ 4) ≤ 639 * gaussE d (u4P F ^ 2) ^ 2 := by
  have hmul := hF.u_mul_eq_sum_prodProj (Or.inr rfl) (Or.inr rfl)
  simp only [show ¬ (4 = 2) by decide, ↓reduceIte] at hmul
  rw [show u4P F ^ 4 = (u4P F * u4P F) ^ 2 by ring, hmul,
    gE_five_chaos_sq _ _ _ _ _ (ouL_prodProj F 4 4 0) (ouL_prodProj F 4 4 2)
      (ouL_prodProj F 4 4 4) (ouL_prodProj F 4 4 6) (ouL_prodProj F 4 4 8)]
  have b0 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inl rfl)
  have b2 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inr (Or.inl rfl))
  have b4 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl) (Or.inr (Or.inr (Or.inl rfl)))
  have b6 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl)
    (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
  have b8 := hF.gE_prodProj_sq_le (Or.inr rfl) (Or.inr rfl)
    (Or.inr (Or.inr (Or.inr (Or.inr rfl))))
  simp only [show ¬ (4 = 2) by decide, ↓reduceIte, nearGaussContrSqExact] at b0 b2 b4 b6 b8
  norm_num at b0 b2 b4 b6 b8
  linarith [b0, b2, b4, b6, b8,
    show gaussE d (u4P F ^ 2) * gaussE d (u4P F ^ 2) = gaussE d (u4P F ^ 2) ^ 2 from (sq _).symm]

end chaos3_u

end

end Grothe.Chaos.Third
