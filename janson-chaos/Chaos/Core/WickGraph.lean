import Chaos.Core.Gaussian

/-!
# Wick graph recursion in arbitrary Wiener chaos

A word at each vertex records the directions of the derivatives of a polynomial.
An edge appends one common summation index at both endpoints. Gaussian integration
by parts expresses a partial graph as a sum over possible next edges. At degree
`d` the derivatives are constant and further differentiation gives zero.

For `WienerChaos d F`, `gval_step_cert` checks one recursion step up to graph
isomorphism and `gval_full` evaluates the resulting regular graphs. The order
and the number of vertices are independent.
-/

open MvPolynomial

namespace Chaos.Core.WickGraph

noncomputable section

variable {ι : Type*}

/-! ### Iterated derivatives -/

/-- The iterated partial derivative `∂_{i₁} ⋯ ∂_{iᵣ} F` along a word. -/
def dw (F : MvPolynomial ι ℝ) : List ι → MvPolynomial ι ℝ
  | [] => F
  | j :: w => pderiv j (dw F w)

@[simp] lemma dw_nil (F : MvPolynomial ι ℝ) : dw F [] = F := rfl

@[simp] lemma dw_cons (F : MvPolynomial ι ℝ) (j : ι) (w : List ι) :
    dw F (j :: w) = pderiv j (dw F w) := rfl

lemma dw_perm (F : MvPolynomial ι ℝ) {w w' : List ι} (h : w.Perm w') : dw F w = dw F w' := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp [ih]
  | swap x y l => simp only [dw_cons]; exact pderiv_pderiv_comm _ _ _
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- The constant term of an iterated derivative. -/
def cw (F : MvPolynomial ι ℝ) (w : List ι) : ℝ := constantCoeff (dw F w)

lemma cw_perm (F : MvPolynomial ι ℝ) {w w' : List ι} (h : w.Perm w') : cw F w = cw F w' := by
  unfold cw; rw [dw_perm F h]

private lemma degree_dw (F : MvPolynomial ι ℝ) (w : List ι) :
    (dw F w).totalDegree ≤ F.totalDegree - w.length := by
  induction w with
  | nil => simp
  | cons j w ih =>
    rw [dw_cons, List.length_cons]
    exact (totalDegree_pderiv_le j (dw F w)).trans (by omega)

variable [Fintype ι]

section derivatives

variable {d : ℕ} {F : MvPolynomial ι ℝ} (hF : WienerChaos d F)
include hF

/-- At the chaos order, every iterated derivative is constant. -/
lemma dw_eq_C {w : List ι} (hw : w.length = d) : dw F w = C (cw F w) := by
  unfold cw
  apply eq_C_of_totalDegree_eq_zero
  have hdeg := degree_dw F w
  have hFdeg := hF.deg
  omega

/-- A word longer than the chaos order differentiates the polynomial to zero. -/
lemma dw_eq_zero {w : List ι} (hw : d + 1 ≤ w.length) : dw F w = 0 := by
  cases w with
  | nil => simp at hw
  | cons j w =>
    have h : (dw F w).totalDegree = 0 := by
      simp only [List.length_cons] at hw
      have hdeg := degree_dw F w
      have hFdeg := hF.deg
      omega
    rw [dw_cons, eq_C_of_totalDegree_eq_zero h, pderiv_C]

/-- Every derivative shifts the Ornstein–Uhlenbeck eigenvalue by one. -/
lemma ouL_dw [DecidableEq ι] (w : List ι) :
    ouL (dw F w) = -(C ((d : ℝ) - (w.length : ℝ)) * dw F w) := by
  induction w with
  | nil => simp [hF.eig]
  | cons j w ih =>
    rw [dw_cons, ouL_pderiv, ih, map_neg, pderiv_C_mul, List.length_cons, Nat.cast_succ]
    simp only [map_sub, map_add, map_one]
    ring

end derivatives

/-! ### Partial graphs and their nested sums -/

variable {N : ℕ}

/-- Attach the index `j` of a new edge `(a, b)` to the words of its endpoints. -/
def addE (a b : Fin N) (j : ι) (w : Fin N → List ι) : Fin N → List ι := fun v =>
  (if v = a then [j] else []) ++ ((if v = b then [j] else []) ++ w v)

/-- The nested edge sum of a partial graph. -/
def gsum (φ : (Fin N → List ι) → ℝ) : List (Fin N × Fin N) → (Fin N → List ι) → ℝ
  | [], w => φ w
  | e :: es, w => ∑ j, gsum φ es (addE e.1 e.2 j w)

omit [Fintype ι] in
lemma addE_apply (a b : Fin N) (j : ι) (w : Fin N → List ι) (v : Fin N) :
    addE a b j w v = (if v = a then [j] else []) ++ ((if v = b then [j] else []) ++ w v) := rfl

@[simp] lemma gsum_nil (φ : (Fin N → List ι) → ℝ) (w : Fin N → List ι) : gsum φ [] w = φ w := rfl

@[simp] lemma gsum_cons (φ : (Fin N → List ι) → ℝ) (e : Fin N × Fin N)
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) :
    gsum φ (e :: es) w = ∑ j, gsum φ es (addE e.1 e.2 j w) := rfl

/-- The degree of a vertex in an edge list. -/
def degE (es : List (Fin N × Fin N)) (v : Fin N) : ℕ :=
  es.countP (fun e => decide (e.1 = v)) + es.countP (fun e => decide (e.2 = v))

@[simp] lemma degE_nil (v : Fin N) : degE ([] : List (Fin N × Fin N)) v = 0 := rfl

lemma degE_cons (e : Fin N × Fin N) (es : List (Fin N × Fin N)) (v : Fin N) :
    degE (e :: es) v = degE es v + (if e.1 = v then 1 else 0) + (if e.2 = v then 1 else 0) := by
  simp only [degE, List.countP_cons, decide_eq_true_eq]
  split_ifs <;> omega

omit [Fintype ι] in
lemma length_addE (a b : Fin N) (j : ι) (w : Fin N → List ι) (v : Fin N) :
    (addE a b j w v).length
      = (w v).length + (if a = v then 1 else 0) + (if b = v then 1 else 0) := by
  unfold addE
  simp only [List.length_append, eq_comm (a := a), eq_comm (a := b)]
  split_ifs <;> simp <;> omega

/-- Agreement of two summands on all words of the final lengths. -/
lemma gsum_congr {φ ψ : (Fin N → List ι) → ℝ} (es : List (Fin N × Fin N)) (w : Fin N → List ι)
    (h : ∀ w' : Fin N → List ι, (∀ v, (w' v).length = (w v).length + degE es v) → φ w' = ψ w') :
    gsum φ es w = gsum ψ es w := by
  induction es generalizing w with
  | nil => exact h w (fun v => by simp)
  | cons e es ih =>
    simp only [gsum_cons]
    refine Finset.sum_congr rfl fun j _ => ih _ fun w' hw' => h w' fun v => ?_
    rw [hw' v, length_addE, degE_cons]
    split_ifs <;> omega

/-! ### Invariance under isomorphism -/

/-- A summand that only depends on the words up to permutation. -/
def PermInv (φ : (Fin N → List ι) → ℝ) : Prop :=
  ∀ w w' : Fin N → List ι, (∀ v, (w v).Perm (w' v)) → φ w = φ w'

omit [Fintype ι] in
lemma addE_perm {w w' : Fin N → List ι} (h : ∀ v, (w v).Perm (w' v)) (a b : Fin N) (j : ι)
    (v : Fin N) : (addE a b j w v).Perm (addE a b j w' v) :=
  ((h v).append_left _).append_left _

lemma gsum_congr_perm {φ : (Fin N → List ι) → ℝ} (hφ : PermInv φ) (es : List (Fin N × Fin N))
    {w w' : Fin N → List ι} (h : ∀ v, (w v).Perm (w' v)) : gsum φ es w = gsum φ es w' := by
  induction es generalizing w w' with
  | nil => exact hφ w w' h
  | cons e es ih =>
    simp only [gsum_cons]
    exact Finset.sum_congr rfl fun j _ => ih (addE_perm h _ _ j)

omit [Fintype ι] in
lemma addE_comm (a b c d : Fin N) (j j' : ι) (w : Fin N → List ι) (v : Fin N) :
    (addE a b j (addE c d j' w) v).Perm (addE c d j' (addE a b j w) v) := by
  classical
  rw [List.perm_iff_count]
  intro x
  unfold addE
  split_ifs <;> simp only [List.count_cons, List.count_append, List.count_nil] <;> omega

lemma gsum_perm {φ : (Fin N → List ι) → ℝ} (hφ : PermInv φ) {es es' : List (Fin N × Fin N)}
    (h : es.Perm es') (w : Fin N → List ι) : gsum φ es w = gsum φ es' w := by
  induction h generalizing w with
  | nil => rfl
  | cons e _ ih => simp only [gsum_cons]; exact Finset.sum_congr rfl fun j _ => ih _
  | swap x y l =>
    simp only [gsum_cons]
    rw [Finset.sum_comm]
    exact Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun j' _ =>
      gsum_congr_perm hφ l (addE_comm _ _ _ _ _ _ _)
  | trans _ _ ih1 ih2 => exact (ih1 w).trans (ih2 w)

/-- Normalise an edge so that its first endpoint is the smaller one. -/
def normP (e : Fin N × Fin N) : Fin N × Fin N := if e.1 ≤ e.2 then e else (e.2, e.1)

omit [Fintype ι] in
lemma addE_normP (e : Fin N × Fin N) (j : ι) (w : Fin N → List ι) (v : Fin N) :
    (addE (normP e).1 (normP e).2 j w v).Perm (addE e.1 e.2 j w v) := by
  unfold normP
  split_ifs
  · exact List.Perm.refl _
  · classical
    rw [List.perm_iff_count]
    intro x
    unfold addE
    split_ifs <;> simp only [List.count_cons, List.count_append, List.count_nil] <;> omega

lemma gsum_map_normP {φ : (Fin N → List ι) → ℝ} (hφ : PermInv φ) (es : List (Fin N × Fin N))
    (w : Fin N → List ι) : gsum φ (es.map normP) w = gsum φ es w := by
  induction es generalizing w with
  | nil => rfl
  | cons e es ih =>
    simp only [List.map_cons, gsum_cons]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [ih]
    exact gsum_congr_perm hφ es (addE_normP e j w)

omit [Fintype ι] in
lemma addE_relabel (π : Fin N ≃ Fin N) (a b : Fin N) (j : ι) (w : Fin N → List ι) :
    (addE (π a) (π b) j w) ∘ π = addE a b j (w ∘ π) := by
  funext v
  simp only [Function.comp, addE, π.apply_eq_iff_eq]

lemma gsum_relabel {φ : (Fin N → List ι) → ℝ} (π : Fin N ≃ Fin N) (hφ : ∀ w, φ (w ∘ π) = φ w)
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) :
    gsum φ (es.map fun e => (π e.1, π e.2)) w = gsum φ es (w ∘ π) := by
  induction es generalizing w with
  | nil => exact (hφ w).symm
  | cons e es ih =>
    simp only [List.map_cons, gsum_cons]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [ih, addE_relabel]

/-- The lexicographic order on edges used to sort edge lists. -/
def edgeLE (e e' : Fin N × Fin N) : Prop := e.1 < e'.1 ∨ (e.1 = e'.1 ∧ e.2 ≤ e'.2)

instance : DecidableRel (edgeLE (N := N)) := fun _ _ => by unfold edgeLE; infer_instance

/-- The canonical form of an edge list after a relabelling `π`. -/
def relabelSort (π : Fin N → Fin N) (es : List (Fin N × Fin N)) : List (Fin N × Fin N) :=
  List.insertionSort edgeLE ((es.map fun e => (π e.1, π e.2)).map normP)

/-- The isomorphism certificate: `π` is injective and maps `es` onto `es'` (as normalised
sorted edge lists). -/
def isoOK (π : Fin N → Fin N) (es es' : List (Fin N × Fin N)) : Prop :=
  (∀ a b, π a = π b → a = b) ∧ relabelSort π es = es'

instance (π : Fin N → Fin N) (es es' : List (Fin N × Fin N)) : Decidable (isoOK π es es') := by
  unfold isoOK; infer_instance

/-- **Isomorphism invariance** of the closed value of a partial graph. -/
theorem gsum_iso {φ : (Fin N → List ι) → ℝ} (hφ : PermInv φ)
    (hφπ : ∀ (π : Fin N ≃ Fin N) w, φ (w ∘ π) = φ w) {π : Fin N → Fin N}
    {es es' : List (Fin N × Fin N)} (h : isoOK π es es') :
    gsum φ es (fun _ => []) = gsum φ es' (fun _ => []) := by
  obtain ⟨hinj, hsort⟩ := h
  have hbij : Function.Bijective π := Finite.injective_iff_bijective.mp fun a b => hinj a b
  set σ : Fin N ≃ Fin N := Equiv.ofBijective π hbij
  rw [← hsort, relabelSort, gsum_perm hφ (List.perm_insertionSort _ _), gsum_map_normP hφ]
  exact (gsum_relabel σ (hφπ σ) es (fun _ => [])).symm

/-! ### The Gaussian value and the edge step -/

/-- The Gaussian summand `E[∏_v ∂_{w_v} F]`. -/
def phiE (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) (w : Fin N → List ι) : ℝ :=
  E (∏ v, dw F (w v))

omit [Fintype ι] in
lemma phiE_permInv (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) :
    PermInv (phiE (N := N) E F) := fun w w' h => by
  unfold phiE
  rw [Finset.prod_congr rfl fun v _ => dw_perm F (h v)]

omit [Fintype ι] in
lemma phiE_relabel (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) (π : Fin N ≃ Fin N)
    (w : Fin N → List ι) : phiE E F (w ∘ π) = phiE E F w := by
  unfold phiE
  congr 1
  exact Equiv.prod_comp π (fun v => dw F (w v))

/-- The value of a partial graph. -/
def gval (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) (es : List (Fin N × Fin N)) : ℝ :=
  gsum (phiE E F) es (fun _ => [])

lemma gval_empty (E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ) (F : MvPolynomial ι ℝ) :
    gval E F ([] : List (Fin N × Fin N)) = E (F ^ N) := by
  simp [gval, phiE]

/-- The summand of a closed graph: the product of the constants `∂_{w_v} F`. -/
def phiC (F : MvPolynomial ι ℝ) (w : Fin N → List ι) : ℝ := ∏ v, cw F (w v)

omit [Fintype ι] in
lemma phiC_permInv (F : MvPolynomial ι ℝ) : PermInv (phiC (N := N) F) := fun w w' h => by
  unfold phiC
  rw [Finset.prod_congr rfl fun v _ => cw_perm F (h v)]

omit [Fintype ι] in
lemma phiC_relabel (F : MvPolynomial ι ℝ) (π : Fin N ≃ Fin N) (w : Fin N → List ι) :
    phiC F (w ∘ π) = phiC F w := Equiv.prod_comp π (fun v => cw F (w v))

omit [Fintype ι] in
/-- The Leibniz rule for a finite product. -/
lemma pderiv_prod {α : Type*} [DecidableEq α] (j : ι) (P : α → MvPolynomial ι ℝ) (s : Finset α) :
    pderiv j (∏ v ∈ s, P v) = ∑ t ∈ s, ∏ v ∈ s, (if v = t then pderiv j (P v) else P v) := by
  induction s using Finset.induction_on with
  | empty => simp
  | insert a s ha ih =>
    have h1 : ∏ v ∈ insert a s, (if v = a then pderiv j (P v) else P v)
        = pderiv j (P a) * ∏ v ∈ s, P v := by
      rw [Finset.prod_insert ha, ite_eq_left rfl]
      congr 1
      exact Finset.prod_congr rfl fun v hv ↦ ite_eq_right fun (h : v = a) ↦ ha (h ▸ hv)
    have h2 : ∀ t ∈ s, ∏ v ∈ insert a s, (if v = t then pderiv j (P v) else P v)
        = P a * ∏ v ∈ s, (if v = t then pderiv j (P v) else P v) := fun t ht ↦ by
      rw [Finset.prod_insert ha, ite_eq_right fun (h : a = t) ↦ ha (h ▸ ht)]
    rw [Finset.prod_insert ha, pderiv_mul, ih, Finset.sum_insert ha, h1, Finset.sum_congr rfl h2,
      ← Finset.mul_sum]

/-- A certified step lists every unsaturated target other than the chosen vertex exactly
once, together with an isomorphism identifying its successor graph. -/
def stepOKGen (degTarget : ℕ) (es : List (Fin N × Fin N)) (v₀ : Fin N) (k : ℕ)
    (succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))) : Prop :=
  degE es v₀ + k = degTarget ∧ (succ.map Prod.fst).Nodup ∧
    (∀ t, (t ≠ v₀ ∧ degE es t < degTarget) ↔ t ∈ succ.map Prod.fst) ∧
    ∀ x ∈ succ, isoOK x.2.1 (es ++ [(v₀, x.1)]) x.2.2

instance (d : ℕ) (es : List (Fin N × Fin N)) (v₀ : Fin N) (k : ℕ)
    (succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))) :
    Decidable (stepOKGen d es v₀ k succ) := by
  unfold stepOKGen; infer_instance

lemma degE_append_single (es : List (Fin N × Fin N)) (a b v : Fin N) :
    degE (es ++ [(a, b)]) v = degE es v + (if a = v then 1 else 0) + (if b = v then 1 else 0) := by
  simp only [degE, List.countP_append, List.countP_cons, List.countP_nil, decide_eq_true_eq]
  split_ifs <;> omega

section gen_step

variable {E : MvPolynomial ι ℝ →ₗ[ℝ] ℝ} (hE : IsGaussianExpectation E)
  {F : MvPolynomial ι ℝ}
include hE

lemma phiE_step_gen (degTarget : ℕ)
    (hdw : ∀ w : List ι, ouL (dw F w) = -(C ((degTarget : ℝ) - (w.length : ℝ)) * dw F w))
    (w : Fin N → List ι) (v₀ : Fin N) :
    ((degTarget : ℝ) - ((w v₀).length : ℝ)) * phiE E F w
      = ∑ t ∈ Finset.univ.erase v₀, ∑ j, phiE E F (addE v₀ t j w) := by
  set k : ℝ := (degTarget : ℝ) - ((w v₀).length : ℝ)
  set P : MvPolynomial ι ℝ := dw F (w v₀)
  set X : MvPolynomial ι ℝ := ∏ v ∈ Finset.univ.erase v₀, dw F (w v)
  have hprod : ∏ v, dw F (w v) = P * X := (Finset.mul_prod_erase _ _ (Finset.mem_univ v₀)).symm
  have hP : ouL P = -(C k * P) := hdw (w v₀)
  have h1 : k * E (X * P) = E (gam X P) := by
    have h := hE.ibp_ouL X P
    rw [hP, mul_neg, map_neg, mul_left_comm, C_mul_apply] at h
    linarith
  have h2 : gam X P = ∑ j, ∑ t ∈ Finset.univ.erase v₀,
      ∏ v, dw F (addE v₀ t j w v) := by
    unfold gam
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [pderiv_prod, Finset.sum_mul]
    refine Finset.sum_congr rfl fun t ht ↦ ?_
    have htv : t ≠ v₀ := Finset.ne_of_mem_erase ht
    rw [← Finset.mul_prod_erase _ _ (Finset.mem_univ v₀), mul_comm]
    congr 1
    · simp [addE, htv.symm, P]
    · refine Finset.prod_congr rfl fun v hv ↦ ?_
      have hv0 : v ≠ v₀ := Finset.ne_of_mem_erase hv
      by_cases hvt : v = t
      · subst hvt; simp [addE, hv0]
      · simp [addE, hv0, hvt]
  unfold phiE
  rw [hprod, mul_comm P X, h1, h2, map_sum, Finset.sum_comm]
  refine Finset.sum_congr rfl fun t _ ↦ ?_
  rw [map_sum]

lemma gsum_step_gen (degTarget : ℕ)
    (hdw : ∀ w : List ι, ouL (dw F w) = -(C ((degTarget : ℝ) - (w.length : ℝ)) * dw F w))
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) (v₀ : Fin N) :
    ((degTarget : ℝ) - (((w v₀).length + degE es v₀ : ℕ) : ℝ)) * gsum (phiE E F) es w
      = ∑ t ∈ Finset.univ.erase v₀, gsum (phiE E F) (es ++ [(v₀, t)]) w := by
  induction es generalizing w with
  | nil =>
    simp only [degE_nil, add_zero, gsum_nil, List.nil_append, gsum_cons]
    exact phiE_step_gen hE degTarget hdw w v₀
  | cons e es ih =>
    simp only [gsum_cons, List.cons_append, Finset.mul_sum]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ ↦ ?_
    rw [← ih]
    congr 3
    rw [length_addE, degE_cons]
    split_ifs <;> simp_all <;> omega

omit hE in
lemma gsum_eq_zero_of_deg_gen (degTarget : ℕ)
    (hz : ∀ w : List ι, degTarget + 1 ≤ w.length → dw F w = 0)
    (es : List (Fin N × Fin N)) (w : Fin N → List ι) (v : Fin N)
    (hv : degTarget + 1 ≤ (w v).length + degE es v) : gsum (phiE E F) es w = 0 := by
  induction es generalizing w with
  | nil =>
    simp only [degE_nil, add_zero] at hv
    simp only [gsum_nil, phiE]
    rw [Finset.prod_eq_zero (Finset.mem_univ v) (hz _ hv), map_zero]
  | cons e es ih =>
    simp only [gsum_cons]
    refine Finset.sum_eq_zero fun j _ ↦ ih _ ?_
    rw [length_addE]
    rw [degE_cons] at hv
    split_ifs at hv ⊢ <;> simp_all <;> omega

lemma gval_step_cert_gen (degTarget : ℕ)
    (hdw : ∀ w : List ι, ouL (dw F w) = -(C ((degTarget : ℝ) - (w.length : ℝ)) * dw F w))
    (hz : ∀ w : List ι, degTarget + 1 ≤ w.length → dw F w = 0)
    {es : List (Fin N × Fin N)} {v₀ : Fin N} {k : ℕ}
    {succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))}
    (h : stepOKGen degTarget es v₀ k succ) :
    (k : ℝ) * gval E F es = (succ.map fun x ↦ gval E F x.2.2).sum := by
  obtain ⟨hk, hnd, hset, hiso⟩ := h
  have hstep := gsum_step_gen hE degTarget hdw es (fun _ ↦ []) v₀
  simp only [List.length_nil, zero_add] at hstep
  have hk' : (degTarget : ℝ) - ((degE es v₀ : ℕ) : ℝ) = k := by
    have : ((degE es v₀ : ℕ) : ℝ) + k = degTarget := by exact_mod_cast hk
    linarith
  rw [hk'] at hstep
  unfold gval
  rw [hstep]
  have hfilter : ∑ t ∈ Finset.univ.erase v₀, gsum (phiE E F) (es ++ [(v₀, t)]) (fun _ ↦ [])
      = ∑ t ∈ (succ.map Prod.fst).toFinset, gsum (phiE E F) (es ++ [(v₀, t)]) (fun _ ↦ []) := by
    symm
    apply Finset.sum_subset
    · intro t ht
      rw [List.mem_toFinset, ← hset] at ht
      exact Finset.mem_erase.mpr ⟨ht.1, Finset.mem_univ _⟩
    · intro t ht hn
      rw [List.mem_toFinset, ← hset] at hn
      have htv : t ≠ v₀ := Finset.ne_of_mem_erase ht
      have hdeg : degTarget ≤ degE es t := by
        by_contra hc; exact hn ⟨htv, by omega⟩
      refine gsum_eq_zero_of_deg_gen degTarget hz _ _ t ?_
      rw [degE_append_single, ite_eq_right (Ne.symm htv), ite_eq_left rfl]
      simp only [List.length_nil, zero_add]
      omega
  rw [hfilter, List.sum_toFinset _ hnd, List.map_map]
  congr 1
  refine List.map_congr_left fun x hx ↦ ?_
  exact gsum_iso (phiE_permInv E F) (phiE_relabel E F) (hiso x hx)

/-- Apply a certified edge step at any order using only Wiener chaos membership. -/
theorem gval_step_cert [DecidableEq ι] {d : ℕ} (hF : WienerChaos d F)
    {es : List (Fin N × Fin N)} {v₀ : Fin N} {k : ℕ}
    {succ : List (Fin N × (Fin N → Fin N) × List (Fin N × Fin N))}
    (h : stepOKGen d es v₀ k succ) :
    (k : ℝ) * gval E F es = (succ.map fun x ↦ gval E F x.2.2).sum :=
  gval_step_cert_gen hE d (ouL_dw hF) (fun _ hw ↦ dw_eq_zero hF hw) h

/-- In a regular graph of degree `d`, the expectation factors into constant derivatives. -/
theorem gval_full {d : ℕ} (hF : WienerChaos d F) (es : List (Fin N × Fin N))
    (h : ∀ v, degE es v = d) : gval E F es = gsum (phiC F) es (fun _ ↦ []) := by
  unfold gval
  refine gsum_congr es _ fun w' hw' ↦ ?_
  have hd : ∀ v, (w' v).length = d := fun v ↦ by simp only [hw' v, h v, List.length_nil, zero_add]
  unfold phiE phiC
  rw [Finset.prod_congr rfl fun v _ ↦ dw_eq_C hF (hd v), ← map_prod, hE.const]

end gen_step

end

end Chaos.Core.WickGraph
