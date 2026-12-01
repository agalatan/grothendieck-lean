import Grothe.Chaos.Fourth.WickProd

/-!
# Shared 8-vertex multigraph & `D_4`-symmetrized Gram-SOS engine for `WickJ4cExt`
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MvPolynomial

namespace Grothe.Chaos.Fourth.WickJ4cData


private lemma phiC_relabel {ι : Type*} {N : ℕ} (F : MvPolynomial ι ℝ) (π : Fin N ≃ Fin N)
    (w : Fin N → List ι) : phiC F (w ∘ π) = phiC F w := by
  unfold phiC
  exact Equiv.prod_comp π (fun v ↦ cw F (w v))

private def finConsEquiv (n : ℕ) (α : Type*) : (α × (Fin n → α)) ≃ (Fin (n + 1) → α) where
  toFun p := Fin.cases p.1 p.2
  invFun g := (g 0, fun k ↦ g k.succ)
  left_inv p := by ext <;> simp
  right_inv g := by
    ext i
    refine Fin.cases ?_ ?_ i <;> simp

private def finAppendEquiv {m n : ℕ} (α : Type*) :
    ((Fin m → α) × (Fin n → α)) ≃ (Fin (m + n) → α) where
  toFun p := Fin.append p.1 p.2
  invFun f := (fun i ↦ f (Fin.castAdd n i), fun j ↦ f (Fin.natAdd m j))
  left_inv p := by
    ext i <;> simp [Fin.append_left, Fin.append_right]
  right_inv f := by
    ext k
    refine Fin.addCases (fun i ↦ ?_) (fun j ↦ ?_) k <;>
      simp [Fin.append_left, Fin.append_right]

private def finAppendCastEquiv {m n k : ℕ} (h : m + n = k) (α : Type*) :
    ((Fin m → α) × (Fin n → α)) ≃ (Fin k → α) :=
  (finAppendEquiv α).trans (Equiv.arrowCongr (finCongr h) (Equiv.refl α))

private lemma finAppendCastEquiv_apply {m n k : ℕ} (h : m + n = k) {α : Type*}
    (u : Fin m → α) (v : Fin n → α) :
    finAppendCastEquiv h α (u, v) = Fin.append u v ∘ Fin.cast h.symm := rfl

private def incidentWords {d N : ℕ} :
    (es : List (Fin N × Fin N)) → (Fin es.length → Fin d) → (Fin N → List (Fin d))
  | [], _ => fun _ ↦ []
  | e :: es, idx => addE e.1 e.2 (idx 0) (incidentWords es fun k ↦ idx k.succ)

private lemma incidentWords_perm_addE {α : Type*} {N : ℕ} (a b : Fin N) (j : α)
    (w₁ w₂ : Fin N → List α) (v : Fin N) :
    (w₁ v ++ addE a b j w₂ v).Perm (addE a b j w₁ v ++ w₂ v) := by
  simp only [addE]
  have h1 : (w₁ v ++ ((if v = a then [j] else []) ++ (if v = b then [j] else []))).Perm
      (((if v = a then [j] else []) ++ (if v = b then [j] else [])) ++ w₁ v) :=
    List.perm_append_comm
  simpa only [List.append_assoc] using h1.append_right (w₂ v)

private lemma gsum_phiC_eq_sum_incident_aux {d N : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    ∀ (es : List (Fin N × Fin N)) (w : Fin N → List (Fin d)),
      gsum (phiC F) es w
        = ∑ idx : Fin es.length → Fin d, phiC F (fun v ↦ incidentWords es idx v ++ w v)
  | [], w => by
    simp only [gsum_nil, List.length_nil, incidentWords, List.nil_append]
    exact (Fintype.sum_unique (fun _ : Fin 0 → Fin d ↦ phiC F w)).symm
  | e :: es, w => by
    simp only [gsum_cons]
    simp_rw [gsum_phiC_eq_sum_incident_aux F es]
    rw [← Fintype.sum_prod_type (fun p : Fin d × (Fin es.length → Fin d) ↦
      phiC F fun v ↦ incidentWords es p.2 v ++ addE e.1 e.2 p.1 w v)]
    refine Fintype.sum_equiv (finConsEquiv es.length (Fin d)) _ _ fun p ↦ ?_
    refine phiC_permInv F _ _ fun v ↦ ?_
    have h0 : finConsEquiv es.length (Fin d) p 0 = p.1 := rfl
    have hs : (fun k : Fin es.length ↦ finConsEquiv es.length (Fin d) p k.succ) = p.2 := rfl
    simp only [incidentWords, h0, hs]
    exact incidentWords_perm_addE e.1 e.2 p.1 (incidentWords es p.2) w v

private lemma gsum_phiC_eq_sum_incident {d N : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es : List (Fin N × Fin N)) :
    gsum (phiC F) es (fun _ ↦ [])
      = ∑ idx : Fin es.length → Fin d, ∏ v : Fin N, cw F (incidentWords es idx v) := by
  rw [gsum_phiC_eq_sum_incident_aux]
  refine Finset.sum_congr rfl fun idx _ ↦ ?_
  simp [phiC]

private lemma incidentWords_append {d N : ℕ} (L₁ L₂ : List (Fin N × Fin N))
    (idx₁ : Fin L₁.length → Fin d) (idx₂ : Fin L₂.length → Fin d) (v : Fin N) :
    incidentWords (L₁ ++ L₂) (Fin.append idx₁ idx₂ ∘ Fin.cast List.length_append) v
      = incidentWords L₁ idx₁ v ++ incidentWords L₂ idx₂ v := by
  induction L₁ with
  | nil =>
    simp only [List.nil_append, incidentWords]
    congr 1
    funext k
    simp only [Function.comp_apply]
    have hcast : Fin.cast (List.length_append (as := []) (bs := L₂)) k
        = Fin.natAdd ([] : List (Fin N × Fin N)).length k := by ext; simp
    rw [hcast, Fin.append_right]
  | cons e L₁ ih =>
    simp only [List.cons_append, incidentWords]
    have h0 : (Fin.append idx₁ idx₂ ∘ Fin.cast (List.length_append (as := e :: L₁) (bs := L₂)))
          (0 : Fin ((L₁ ++ L₂).length + 1))
        = idx₁ 0 := by
      simp only [Function.comp_apply]
      have hc : Fin.cast (List.length_append (as := e :: L₁) (bs := L₂))
            (0 : Fin ((L₁ ++ L₂).length + 1))
          = Fin.castAdd L₂.length (0 : Fin (e :: L₁).length) := by
        ext; simp
      rw [hc, Fin.append_left]
    have ht : (fun k : Fin (L₁ ++ L₂).length ↦
          (Fin.append idx₁ idx₂ ∘ Fin.cast (List.length_append (as := e :: L₁) (bs := L₂)))
            k.succ)
        = Fin.append (fun k ↦ idx₁ k.succ) idx₂ ∘ Fin.cast List.length_append := by
      funext k
      simp only [Function.comp_apply]
      by_cases hlt : k.1 < L₁.length
      · have hc1 : Fin.cast (List.length_append (as := e :: L₁) (bs := L₂)) k.succ
            = Fin.castAdd L₂.length (Fin.succ ⟨k.1, hlt⟩) := by ext; simp
        have hc2 : Fin.cast (List.length_append (as := L₁) (bs := L₂)) k
            = Fin.castAdd L₂.length ⟨k.1, hlt⟩ := by ext; simp
        rw [hc1, hc2, Fin.append_left, Fin.append_left]
      · have hsub : k.1 - L₁.length < L₂.length := by
          have hk : k.1 < L₁.length + L₂.length := by simpa [List.length_append] using k.2
          omega
        have hc1 : Fin.cast (List.length_append (as := e :: L₁) (bs := L₂)) k.succ
            = Fin.natAdd (e :: L₁).length ⟨k.1 - L₁.length, hsub⟩ := by
          ext; simp; omega
        have hc2 : Fin.cast (List.length_append (as := L₁) (bs := L₂)) k
            = Fin.natAdd L₁.length ⟨k.1 - L₁.length, hsub⟩ := by
          ext; simp; omega
        rw [hc1, hc2, Fin.append_right, Fin.append_right]
    rw [h0, ht]
    simp only [addE, ih, List.append_assoc]

private lemma sum_incident_append {d N : ℕ} (L₁ L₂ : List (Fin N × Fin N))
    (g : (Fin N → List (Fin d)) → ℝ) :
    (∑ idx : Fin (L₁ ++ L₂).length → Fin d, g (incidentWords (L₁ ++ L₂) idx))
      = ∑ i₁ : Fin L₁.length → Fin d, ∑ i₂ : Fin L₂.length → Fin d,
          g (fun v ↦ incidentWords L₁ i₁ v ++ incidentWords L₂ i₂ v) := by
  let e := finAppendCastEquiv (List.length_append (as := L₁) (bs := L₂)).symm (Fin d)
  rw [← Fintype.sum_equiv e _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun i₁ _ ↦ Finset.sum_congr rfl fun i₂ _ ↦ ?_
  congr 1; funext v
  exact incidentWords_append L₁ L₂ i₁ i₂ v

private lemma incidentWords_ofFn {d N : ℕ} :
    ∀ {n : ℕ} (f : Fin n → Fin N × Fin N) (_hf : ∀ t, (f t).1 ≠ (f t).2)
      (idx : Fin n → Fin d) {hL : (List.ofFn f).length = n} (v : Fin N),
      incidentWords (List.ofFn f) (idx ∘ Fin.cast hL) v
        = ((List.finRange n).filter fun t ↦ (f t).1 == v || (f t).2 == v).map idx
  | 0, f, _, idx, hL, v => by
    have h0 : List.ofFn f = [] := List.ofFn_zero
    have hsub : ∀ (L : List (Fin N × Fin N)) (h : L = []) (heq : L.length = 0),
        incidentWords L (idx ∘ Fin.cast heq) v = [] := by
      intro L h _; subst h; rfl
    rw [hsub (List.ofFn f) h0 hL]; simp
  | n + 1, f, hf, idx, hL, v => by
    have hof : List.ofFn f = f 0 :: List.ofFn (f ∘ Fin.succ) := List.ofFn_succ
    have hrew : incidentWords (List.ofFn f) (idx ∘ Fin.cast hL) v
        = addE (f 0).1 (f 0).2 (idx 0)
            (incidentWords (List.ofFn (f ∘ Fin.succ))
              ((fun k ↦ idx k.succ) ∘ Fin.cast List.length_ofFn)) v := by
      have hsub : ∀ (L : List (Fin N × Fin N)) (h : L = f 0 :: List.ofFn (f ∘ Fin.succ))
          (hEq : L.length = n + 1),
          incidentWords L (idx ∘ Fin.cast hEq) v
            = addE (f 0).1 (f 0).2 (idx 0)
                (incidentWords (List.ofFn (f ∘ Fin.succ))
                  ((fun k ↦ idx k.succ) ∘ Fin.cast List.length_ofFn)) v := by
        intro L h _; subst h; rfl
      exact hsub (List.ofFn f) hof hL
    rw [hrew]
    simp only [addE]
    rw [incidentWords_ofFn (f ∘ Fin.succ) (fun t ↦ hf t.succ)
      (fun k ↦ idx k.succ) (hL := List.length_ofFn) v]
    rw [List.finRange_succ, List.filter_cons, List.filter_map]
    simp only [Function.comp_def]
    have hne : (f 0).1 ≠ (f 0).2 := hf 0
    by_cases h1 : v = (f 0).1
    · subst h1; simp [hne]
    · by_cases h2 : v = (f 0).2
      · subst h2; simp [hne.symm]
      · simp [h1, h2, Ne.symm h1, Ne.symm h2]

def castL8 (v : Fin 4) : Fin 8 := ⟨v.1, by omega⟩
def castR8 (v : Fin 4) : Fin 8 := ⟨v.1 + 4, by omega⟩

lemma castL8_inj {u v : Fin 4} (h : castL8 u = castL8 v) : u = v :=
  Fin.ext (congrArg (fun x : Fin 8 ↦ x.1) h)

lemma castR8_inj {u v : Fin 4} (h : castR8 u = castR8 v) : u = v := by
  have := congrArg (fun x : Fin 8 ↦ x.1) h; dsimp [castR8] at this; exact Fin.ext (by omega)

lemma castL8_ne_castR8 (u v : Fin 4) : castL8 u ≠ castR8 v := by
  intro h; have := congrArg (fun x : Fin 8 ↦ x.1) h; dsimp [castL8, castR8] at this; omega

private lemma incidentWords_map_castL8 {d : ℕ} :
    ∀ (es : List (Fin 4 × Fin 4)) (idx : Fin es.length → Fin d)
      {hL : (es.map fun e ↦ (castL8 e.1, castL8 e.2)).length = es.length} (v : Fin 8),
      incidentWords (es.map fun e ↦ (castL8 e.1, castL8 e.2)) (idx ∘ Fin.cast hL) v
        = if h : v.1 < 4 then incidentWords es idx ⟨v.1, h⟩ else []
  | [], _, _, v => by
    change incidentWords [] _ v = if h : v.1 < 4 then incidentWords [] _ ⟨v.1, h⟩ else []
    simp [incidentWords]
  | e :: es, idx, hL, v => by
    have hrew : incidentWords ((e :: es).map fun e ↦ (castL8 e.1, castL8 e.2))
          (idx ∘ Fin.cast hL) v
        = addE (castL8 e.1) (castL8 e.2) (idx 0)
            (incidentWords (es.map fun e ↦ (castL8 e.1, castL8 e.2))
              ((fun k ↦ idx k.succ) ∘ Fin.cast (List.length_map _))) v := rfl
    rw [hrew]
    simp only [incidentWords, addE]
    rw [incidentWords_map_castL8 es (fun k ↦ idx k.succ) (hL := List.length_map _) v]
    by_cases hv : v.1 < 4
    · simp only [hv, ↓reduceDIte]
      have h1 : (v = castL8 e.1) ↔ (⟨v.1, hv⟩ : Fin 4) = e.1 := by
        constructor
        · intro h; exact Fin.ext (congrArg (fun x : Fin 8 ↦ x.1) h)
        · intro h; exact Fin.ext (congrArg (fun x : Fin 4 ↦ x.1) h)
      have h2 : (v = castL8 e.2) ↔ (⟨v.1, hv⟩ : Fin 4) = e.2 := by
        constructor
        · intro h; exact Fin.ext (congrArg (fun x : Fin 8 ↦ x.1) h)
        · intro h; exact Fin.ext (congrArg (fun x : Fin 4 ↦ x.1) h)
      simp only [h1, h2]
    · simp only [hv, ↓reduceDIte]
      have h1 : v ≠ castL8 e.1 := fun h ↦ hv (by rw [h]; exact e.1.2)
      have h2 : v ≠ castL8 e.2 := fun h ↦ hv (by rw [h]; exact e.2.2)
      simp [h1, h2]

private lemma incidentWords_map_castR8 {d : ℕ} :
    ∀ (es : List (Fin 4 × Fin 4)) (idx : Fin es.length → Fin d)
      {hL : (es.map fun e ↦ (castR8 e.1, castR8 e.2)).length = es.length} (v : Fin 8),
      incidentWords (es.map fun e ↦ (castR8 e.1, castR8 e.2)) (idx ∘ Fin.cast hL) v
        = if h : 4 ≤ v.1 then incidentWords es idx ⟨v.1 - 4, by omega⟩ else []
  | [], _, _, v => by
    change incidentWords [] _ v = if h : 4 ≤ v.1 then incidentWords [] _ ⟨v.1 - 4, by omega⟩ else []
    simp [incidentWords]
  | e :: es, idx, hL, v => by
    have hrew : incidentWords ((e :: es).map fun e ↦ (castR8 e.1, castR8 e.2))
          (idx ∘ Fin.cast hL) v
        = addE (castR8 e.1) (castR8 e.2) (idx 0)
            (incidentWords (es.map fun e ↦ (castR8 e.1, castR8 e.2))
              ((fun k ↦ idx k.succ) ∘ Fin.cast (List.length_map _))) v := rfl
    rw [hrew]
    simp only [incidentWords, addE]
    rw [incidentWords_map_castR8 es (fun k ↦ idx k.succ) (hL := List.length_map _) v]
    by_cases hv : 4 ≤ v.1
    · simp only [hv, ↓reduceDIte]
      have h1 : (v = castR8 e.1) ↔ (⟨v.1 - 4, by omega⟩ : Fin 4) = e.1 := by
        constructor
        · intro h; have hv' : v.1 = e.1.1 + 4 := congrArg (fun x : Fin 8 ↦ x.1) h
          exact Fin.ext (by dsimp; omega)
        · intro h; have hv' : v.1 - 4 = e.1.1 := congrArg (fun x : Fin 4 ↦ x.1) h
          exact Fin.ext (by dsimp [castR8]; omega)
      have h2 : (v = castR8 e.2) ↔ (⟨v.1 - 4, by omega⟩ : Fin 4) = e.2 := by
        constructor
        · intro h; have hv' : v.1 = e.2.1 + 4 := congrArg (fun x : Fin 8 ↦ x.1) h
          exact Fin.ext (by dsimp; omega)
        · intro h; have hv' : v.1 - 4 = e.2.1 := congrArg (fun x : Fin 4 ↦ x.1) h
          exact Fin.ext (by dsimp [castR8]; omega)
      simp only [h1, h2]
    · simp only [hv, ↓reduceDIte]
      have h1 : v ≠ castR8 e.1 := fun h ↦ hv (by rw [h]; dsimp [castR8]; omega)
      have h2 : v ≠ castR8 e.2 := fun h ↦ hv (by rw [h]; dsimp [castR8]; omega)
      simp [h1, h2]

/-- Normalized 8-vertex graph evaluation `(1 / 24^4) * gsum (phiC F) es (fun _ ↦ [])`. -/
noncomputable def gval8 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (es : List (Fin 8 × Fin 8)) : ℝ :=
  (1 / 331776 : ℝ) * gsum (phiC F) es (fun _ ↦ [])

/-- Disjoint union of two 4-vertex multigraphs on vertices `{0,1,2,3}` and `{4,5,6,7}`. -/
def disj44 (e1 e2 : List (Fin 4 × Fin 4)) : List (Fin 8 × Fin 8) :=
  e1.map (fun e ↦ (castL8 e.1, castL8 e.2)) ++ e2.map (fun e ↦ (castR8 e.1, castR8 e.2))

private lemma prod_fin8_eq_split (f : Fin 8 → ℝ) :
    (∏ v : Fin 8, f v) = (∏ u : Fin 4, f (castL8 u)) * (∏ u : Fin 4, f (castR8 u)) := by
  simp only [Fin.prod_univ_eight, Fin.prod_univ_four]
  change f 0 * f 1 * f 2 * f 3 * f 4 * f 5 * f 6 * f 7
    = f 0 * f 1 * f 2 * f 3 * (f 4 * f 5 * f 6 * f 7)
  ring

lemma gval8_disj44 {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (e1 e2 : List (Fin 4 × Fin 4)) :
    gval8 F (disj44 e1 e2)
      = ((1 / 576 : ℝ) * gsum (phiC F) e1 (fun _ ↦ []))
        * ((1 / 576 : ℝ) * gsum (phiC F) e2 (fun _ ↦ [])) := by
  unfold gval8 disj44
  rw [gsum_phiC_eq_sum_incident, gsum_phiC_eq_sum_incident, gsum_phiC_eq_sum_incident]
  rw [sum_incident_append (g := fun w ↦ ∏ v : Fin 8, cw F (w v))]
  let eq1 : (Fin (e1.map fun e ↦ (castL8 e.1, castL8 e.2)).length → Fin d)
      ≃ (Fin e1.length → Fin d) :=
    Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
  let eq2 : (Fin (e2.map fun e ↦ (castR8 e.1, castR8 e.2)).length → Fin d)
      ≃ (Fin e2.length → Fin d) :=
    Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
  have hsum :
      (∑ i₁ : Fin (e1.map fun e ↦ (castL8 e.1, castL8 e.2)).length → Fin d,
        ∑ i₂ : Fin (e2.map fun e ↦ (castR8 e.1, castR8 e.2)).length → Fin d,
          ∏ v : Fin 8, cw F
            (incidentWords (e1.map fun e ↦ (castL8 e.1, castL8 e.2)) i₁ v
              ++ incidentWords (e2.map fun e ↦ (castR8 e.1, castR8 e.2)) i₂ v))
      = (∑ j₁ : Fin e1.length → Fin d, ∏ u : Fin 4, cw F (incidentWords e1 j₁ u))
        * (∑ j₂ : Fin e2.length → Fin d, ∏ u : Fin 4, cw F (incidentWords e2 j₂ u)) := by
    rw [Finset.sum_mul_sum]
    rw [← Fintype.sum_equiv eq1.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun j₁ _ ↦ ?_
    rw [← Fintype.sum_equiv eq2.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun j₂ _ ↦ ?_
    rw [prod_fin8_eq_split]
    congr 1
    · refine Finset.prod_congr rfl fun u _ ↦ ?_
      change cw F (incidentWords (e1.map fun e ↦ (castL8 e.1, castL8 e.2))
            (j₁ ∘ Fin.cast (List.length_map _)) (castL8 u)
          ++ incidentWords (e2.map fun e ↦ (castR8 e.1, castR8 e.2))
            (j₂ ∘ Fin.cast (List.length_map _)) (castL8 u)) = _
      rw [incidentWords_map_castL8, incidentWords_map_castR8]
      have hlt : (castL8 u).1 < 4 := u.2
      have hge : ¬(4 ≤ (castL8 u).1) := by omega
      simp only [hlt, hge, ↓reduceDIte, List.append_nil]
      rfl
    · refine Finset.prod_congr rfl fun u _ ↦ ?_
      change cw F (incidentWords (e1.map fun e ↦ (castL8 e.1, castL8 e.2))
            (j₁ ∘ Fin.cast (List.length_map _)) (castR8 u)
          ++ incidentWords (e2.map fun e ↦ (castR8 e.1, castR8 e.2))
            (j₂ ∘ Fin.cast (List.length_map _)) (castR8 u)) = _
      rw [incidentWords_map_castL8, incidentWords_map_castR8]
      have hlt : ¬((castR8 u).1 < 4) := by dsimp [castR8]; omega
      have hge : 4 ≤ (castR8 u).1 := by dsimp [castR8]; omega
      simp only [hlt, hge, ↓reduceDIte, List.nil_append]
      have hsub : (⟨(castR8 u).1 - 4, by omega⟩ : Fin 4) = u := by ext; dsimp [castR8]; omega
      rw [hsub]
  rw [hsum]; ring

/-! #### 4-vertex base graphs and `M2, B2, Bt2, Ct2` identities -/

def e4H3 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 2), (1, 3), (2, 3), (2, 3), (2, 3)]

def e4H2 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3), (1, 3), (2, 3), (2, 3)]

def e4H1 : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3), (2, 3)]

def e4Disc : List (Fin 4 × Fin 4) :=
  [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 3)]

private lemma gsum_e4H3 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    (1 / 576 : ℝ) * gsum (phiC F) e4H3 (fun _ ↦ []) = invH3 F := by
  rw [gsum_phiC_eq_sum_incident]
  let eq8 : ((Fin d × Fin d) × (Fin d × Fin d × Fin d) × (Fin d × Fin d × Fin d))
      ≃ (Fin e4H3.length → Fin d) :=
    { toFun := fun p k ↦ match k.1 with
        | 0 => p.2.1.1 | 1 => p.2.1.2.1 | 2 => p.2.1.2.2
        | 3 => p.1.1 | 4 => p.1.2
        | 5 => p.2.2.1 | 6 => p.2.2.2.1 | _ => p.2.2.2.2
      invFun := fun f ↦
        ((f ⟨3, by decide⟩, f ⟨4, by decide⟩),
         (f ⟨0, by decide⟩, f ⟨1, by decide⟩, f ⟨2, by decide⟩),
         (f ⟨5, by decide⟩, f ⟨6, by decide⟩, f ⟨7, by decide⟩))
      left_inv := fun ⟨⟨_, _⟩, ⟨_, _, _⟩, ⟨_, _, _⟩⟩ ↦ rfl
      right_inv := fun f ↦ by ext k; fin_cases k <;> rfl }
  rw [← Fintype.sum_equiv eq8 _ _ fun _ ↦ rfl]
  simp_rw [Fintype.sum_prod_type]
  have hinner : ∀ i j : Fin d,
      (∑ a1 : Fin d, ∑ a2 : Fin d, ∑ a3 : Fin d,
        ∑ b1 : Fin d, ∑ b2 : Fin d, ∑ b3 : Fin d,
          ∏ v : Fin 4, cw F (incidentWords e4H3 (eq8 ((i, j), (a1, a2, a3), (b1, b2, b3))) v))
      = (24 * matM F i j) * (24 * matM F i j) := fun i j ↦ by
    have hpt : ∀ a1 a2 a3 b1 b2 b3 : Fin d,
        (∏ v : Fin 4, cw F (incidentWords e4H3 (eq8 ((i, j), (a1, a2, a3), (b1, b2, b3))) v))
        = (cw F [i, a1, a2, a3] * cw F [j, a1, a2, a3])
          * (cw F [i, b1, b2, b3] * cw F [j, b1, b2, b3]) := fun a1 a2 a3 b1 b2 b3 ↦ by
      simp only [Fin.prod_univ_four]
      change cw F [a1, a2, a3, i] * cw F [a1, a2, a3, j] * cw F [i, b1, b2, b3]
          * cw F [j, b1, b2, b3] = _
      have hp1 : ([a1, a2, a3, i] : List (Fin d)).Perm [i, a1, a2, a3] := by
        simpa using (List.perm_append_comm (l₁ := [a1, a2, a3]) (l₂ := [i]))
      have hp2 : ([a1, a2, a3, j] : List (Fin d)).Perm [j, a1, a2, a3] := by
        simpa using (List.perm_append_comm (l₁ := [a1, a2, a3]) (l₂ := [j]))
      rw [cw_perm F hp1, cw_perm F hp2]; ring
    simp_rw [hpt, ← Finset.mul_sum, ← Finset.sum_mul]
    have hm : (∑ a1 : Fin d, ∑ a2 : Fin d, ∑ a3 : Fin d,
        cw F [i, a1, a2, a3] * cw F [j, a1, a2, a3]) = 24 * matM F i j := by
      unfold matM
      rw [← mul_assoc]; norm_num
      refine Finset.sum_congr rfl fun a1 _ ↦ Finset.sum_congr rfl fun a2 _ ↦
        Finset.sum_congr rfl fun a3 _ ↦ ?_
      have hp : ∀ x : Fin d, ([x, a1, a2, a3] : List (Fin d)).Perm [x, a3, a2, a1] := fun x ↦
        List.Perm.cons x (List.reverse_perm [a1, a2, a3]).symm
      rw [cw_perm F (hp i), cw_perm F (hp j)]
    rw [hm]
  simp_rw [hinner]
  unfold invH3
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun j _ ↦ by ring

private lemma gsum_e4H2 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    (1 / 576 : ℝ) * gsum (phiC F) e4H2 (fun _ ↦ []) = invH2 F := by
  rw [gsum_phiC_eq_sum_incident]
  let eq8 : ((Fin d × Fin d × Fin d × Fin d) × (Fin d × Fin d) × (Fin d × Fin d))
      ≃ (Fin e4H2.length → Fin d) :=
    { toFun := fun p k ↦ match k.1 with
        | 0 => p.2.1.1 | 1 => p.2.1.2
        | 2 => p.1.1 | 3 => p.1.2.1 | 4 => p.1.2.2.1 | 5 => p.1.2.2.2
        | 6 => p.2.2.1 | _ => p.2.2.2
      invFun := fun f ↦
        ((f ⟨2, by decide⟩, f ⟨3, by decide⟩, f ⟨4, by decide⟩, f ⟨5, by decide⟩),
         (f ⟨0, by decide⟩, f ⟨1, by decide⟩), (f ⟨6, by decide⟩, f ⟨7, by decide⟩))
      left_inv := fun ⟨⟨_, _, _, _⟩, ⟨_, _⟩, ⟨_, _⟩⟩ ↦ rfl
      right_inv := fun f ↦ by ext k; fin_cases k <;> rfl }
  rw [← Fintype.sum_equiv eq8 _ _ fun _ ↦ rfl]
  simp_rw [Fintype.sum_prod_type]
  have hinner : ∀ a b c e : Fin d,
      (∑ u1 : Fin d, ∑ u2 : Fin d, ∑ v1 : Fin d, ∑ v2 : Fin d,
        ∏ w : Fin 4, cw F (incidentWords e4H2 (eq8 ((a, b, c, e), (u1, u2), (v1, v2))) w))
      = (24 * tenB F a b c e) * (24 * tenB F a b c e) := fun a b c e ↦ by
    have hpt : ∀ u1 u2 v1 v2 : Fin d,
        (∏ w : Fin 4, cw F (incidentWords e4H2 (eq8 ((a, b, c, e), (u1, u2), (v1, v2))) w))
        = (cw F [a, b, u1, u2] * cw F [c, e, u1, u2])
          * (cw F [a, b, v1, v2] * cw F [c, e, v1, v2]) := fun u1 u2 v1 v2 ↦ by
      simp only [Fin.prod_univ_four]
      change cw F [u1, u2, a, b] * cw F [u1, u2, c, e] * cw F [a, b, v1, v2]
          * cw F [c, e, v1, v2] = _
      have hp1 : ([u1, u2, a, b] : List (Fin d)).Perm [a, b, u1, u2] := by
        simpa using (List.perm_append_comm (l₁ := [u1, u2]) (l₂ := [a, b]))
      have hp2 : ([u1, u2, c, e] : List (Fin d)).Perm [c, e, u1, u2] := by
        simpa using (List.perm_append_comm (l₁ := [u1, u2]) (l₂ := [c, e]))
      rw [cw_perm F hp1, cw_perm F hp2]; ring
    simp_rw [hpt, ← Finset.mul_sum, ← Finset.sum_mul]
    have hb : (∑ u1 : Fin d, ∑ u2 : Fin d, cw F [a, b, u1, u2] * cw F [c, e, u1, u2])
        = 24 * tenB F a b c e := by unfold tenB; ring
    rw [hb]
  simp_rw [hinner]
  unfold invH2
  simp_rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ by ring

private lemma gsum_e4H1 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    (1 / 576 : ℝ) * gsum (phiC F) e4H1 (fun _ ↦ []) = invH1 F := by
  rw [gsum_phiC_eq_sum_incident]
  let eq8 : ((Fin d × Fin d × Fin d × Fin d) × (Fin d × Fin d) × (Fin d × Fin d))
      ≃ (Fin e4H1.length → Fin d) :=
    { toFun := fun p k ↦ match k.1 with
        | 0 => p.2.1.1 | 1 => p.2.1.2
        | 2 => p.1.1 | 3 => p.1.2.1 | 4 => p.1.2.2.1 | 5 => p.1.2.2.2
        | 6 => p.2.2.1 | _ => p.2.2.2
      invFun := fun f ↦
        ((f ⟨2, by decide⟩, f ⟨3, by decide⟩, f ⟨4, by decide⟩, f ⟨5, by decide⟩),
         (f ⟨0, by decide⟩, f ⟨1, by decide⟩), (f ⟨6, by decide⟩, f ⟨7, by decide⟩))
      left_inv := fun ⟨⟨_, _, _, _⟩, ⟨_, _⟩, ⟨_, _⟩⟩ ↦ rfl
      right_inv := fun f ↦ by ext k; fin_cases k <;> rfl }
  rw [← Fintype.sum_equiv eq8 _ _ fun _ ↦ rfl]
  simp_rw [Fintype.sum_prod_type]
  have hinner : ∀ a b c e : Fin d,
      (∑ u1 : Fin d, ∑ u2 : Fin d, ∑ v1 : Fin d, ∑ v2 : Fin d,
        ∏ w : Fin 4, cw F (incidentWords e4H1 (eq8 ((a, b, c, e), (u1, u2), (v1, v2))) w))
      = (24 * tenB F a b c e) * (24 * tenB F a c b e) := fun a b c e ↦ by
    have hpt : ∀ u1 u2 v1 v2 : Fin d,
        (∏ w : Fin 4, cw F (incidentWords e4H1 (eq8 ((a, b, c, e), (u1, u2), (v1, v2))) w))
        = (cw F [a, b, u1, u2] * cw F [c, e, u1, u2])
          * (cw F [a, c, v1, v2] * cw F [b, e, v1, v2]) := fun u1 u2 v1 v2 ↦ by
      simp only [Fin.prod_univ_four]
      change cw F [u1, u2, a, b] * cw F [u1, u2, c, e] * cw F [a, c, v1, v2]
          * cw F [b, e, v1, v2] = _
      have hp1 : ([u1, u2, a, b] : List (Fin d)).Perm [a, b, u1, u2] := by
        simpa using (List.perm_append_comm (l₁ := [u1, u2]) (l₂ := [a, b]))
      have hp2 : ([u1, u2, c, e] : List (Fin d)).Perm [c, e, u1, u2] := by
        simpa using (List.perm_append_comm (l₁ := [u1, u2]) (l₂ := [c, e]))
      rw [cw_perm F hp1, cw_perm F hp2]; ring
    simp_rw [hpt, ← Finset.mul_sum, ← Finset.sum_mul]
    have hb1 : (∑ u1 : Fin d, ∑ u2 : Fin d, cw F [a, b, u1, u2] * cw F [c, e, u1, u2])
        = 24 * tenB F a b c e := by unfold tenB; ring
    have hb2 : (∑ v1 : Fin d, ∑ v2 : Fin d, cw F [a, c, v1, v2] * cw F [b, e, v1, v2])
        = 24 * tenB F a c b e := by unfold tenB; ring
    rw [hb1, hb2]
  simp_rw [hinner]
  unfold invH1
  simp_rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ by ring

private lemma gsum_e4Disc {d : ℕ} {G : MvPolynomial (Fin d) ℝ} (hG : Chaos4 G) :
    (1 / 576 : ℝ) * gsum (phiC G) e4Disc (fun _ ↦ []) = (gaussE d (G ^ 2)) ^ 2 := by
  have hE := gaussE_isGaussianExpectation d
  have hn := normSqList_four_eq hE hG
  rw [normSqList_eq_sum_pi] at hn
  simp only [List.append_nil] at hn
  rw [gsum_phiC_eq_sum_incident]
  let eq8 : ((Fin 4 → Fin d) × (Fin 4 → Fin d)) ≃ (Fin e4Disc.length → Fin d) :=
    { toFun := fun p k ↦ match k.1 with
        | 0 => p.1 0 | 1 => p.1 1 | 2 => p.1 2 | 3 => p.1 3
        | 4 => p.2 0 | 5 => p.2 1 | 6 => p.2 2 | _ => p.2 3
      invFun := fun f ↦
        (fun i ↦ f ⟨i.1, by change i.1 < 8; omega⟩,
         fun i ↦ f ⟨i.1 + 4, by change i.1 + 4 < 8; omega⟩)
      left_inv := fun ⟨u, v⟩ ↦ by ext i <;> fin_cases i <;> rfl
      right_inv := fun f ↦ by ext k; fin_cases k <;> rfl }
  rw [← Fintype.sum_equiv eq8 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
  have hpt : ∀ u v : Fin 4 → Fin d,
      (∏ w : Fin 4, cw G (incidentWords e4Disc (eq8 (u, v)) w))
      = (cw G ((List.finRange 4).map u)) ^ 2 * (cw G ((List.finRange 4).map v)) ^ 2 := fun u v ↦ by
    have hfr : (List.finRange 4 : List (Fin 4)) = [0, 1, 2, 3] := by decide
    rw [hfr]
    simp only [Fin.prod_univ_four, List.map_cons, List.map_nil]
    change cw G [u 0, u 1, u 2, u 3] * cw G [u 0, u 1, u 2, u 3]
        * cw G [v 0, v 1, v 2, v 3] * cw G [v 0, v 1, v 2, v 3] = _
    ring
  simp_rw [hpt, ← Finset.mul_sum, ← Finset.sum_mul]
  rw [hn]
  ring

/-! #### Exact 8-vertex expansion of `E[(J₄c F)^4]` -/

private def btSplitVert (sp : Fin 3) (b s : Fin 4) : Fin 8 :=
  let onFirst : Bool :=
    match sp.1 with
    | 0 => s.1 == 0 || s.1 == 1
    | 1 => s.1 == 0 || s.1 == 2
    | _ => s.1 == 0 || s.1 == 3
  if onFirst then ⟨2 * b.1, by omega⟩ else ⟨2 * b.1 + 1, by omega⟩

private def bt4IntEdges : List (Fin 8 × Fin 8) :=
  [(0, 1), (0, 1), (2, 3), (2, 3), (4, 5), (4, 5), (6, 7), (6, 7)]

def bt4Edges (sp4 : Fin 4 → Fin 3)
    (pairings : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4))) : List (Fin 8 × Fin 8) :=
  bt4IntEdges ++ pairings.map fun p ↦
    (btSplitVert (sp4 p.1.1) p.1.1 p.1.2, btSplitVert (sp4 p.2.1) p.2.1 p.2.2)

def pDisc4 : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4)) :=
  [((0, 0), (1, 0)), ((0, 1), (1, 1)), ((0, 2), (1, 2)), ((0, 3), (1, 3)),
   ((2, 0), (3, 0)), ((2, 1), (3, 1)), ((2, 2), (3, 2)), ((2, 3), (3, 3))]

def pH34 : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4)) :=
  [((0, 0), (1, 0)), ((0, 1), (1, 1)), ((0, 2), (1, 2)), ((2, 0), (3, 0)),
   ((2, 1), (3, 1)), ((2, 2), (3, 2)), ((0, 3), (2, 3)), ((1, 3), (3, 3))]

def pH24 : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4)) :=
  [((0, 2), (1, 2)), ((0, 3), (1, 3)), ((2, 2), (3, 2)), ((2, 3), (3, 3)),
   ((0, 0), (2, 0)), ((0, 1), (2, 1)), ((1, 0), (3, 0)), ((1, 1), (3, 1))]

def pH14 : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4)) :=
  [((0, 2), (1, 2)), ((0, 3), (1, 3)), ((2, 2), (3, 2)), ((2, 3), (3, 3)),
   ((0, 0), (2, 0)), ((0, 1), (3, 0)), ((1, 0), (2, 1)), ((1, 1), (3, 1))]

private lemma cw_J4c_eq_sum_fin3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (x : Fin 4 → Fin d) :
    cw (J4c (gaussE d) F) [x 0, x 1, x 2, x 3]
      = (1 / 6 : ℝ) * ∑ sp : Fin 3, ∑ uv : Fin 2 → Fin d,
          cw F ([uv 0, uv 1] ++ ((List.finRange 4).filter fun s ↦
            btSplitVert sp 0 s == 0).map x)
          * cw F ([uv 0, uv 1] ++ ((List.finRange 4).filter fun s ↦
            btSplitVert sp 0 s == 1).map x) := by
  rw [hF.cw_J4c_eq_tenB]
  rw [Fin.sum_univ_three]
  have h0a : ((List.finRange 4).filter fun s ↦ btSplitVert 0 0 s == 0) = [0, 1] := by decide
  have h0b : ((List.finRange 4).filter fun s ↦ btSplitVert 0 0 s == 1) = [2, 3] := by decide
  have h1a : ((List.finRange 4).filter fun s ↦ btSplitVert 1 0 s == 0) = [0, 2] := by decide
  have h1b : ((List.finRange 4).filter fun s ↦ btSplitVert 1 0 s == 1) = [1, 3] := by decide
  have h2a : ((List.finRange 4).filter fun s ↦ btSplitVert 2 0 s == 0) = [0, 3] := by decide
  have h2b : ((List.finRange 4).filter fun s ↦ btSplitVert 2 0 s == 1) = [1, 2] := by decide
  rw [h0a, h0b, h1a, h1b, h2a, h2b]
  have hten : ∀ a b c e : Fin d,
      (∑ uv : Fin 2 → Fin d, cw F [uv 0, uv 1, a, b] * cw F [uv 0, uv 1, c, e])
        = 24 * tenB F a b c e := fun a b c e ↦ by
    let e2 : (Fin d × Fin d) ≃ (Fin 2 → Fin d) :=
      { toFun := fun p i ↦ match i with | 0 => p.1 | 1 => p.2
        invFun := fun u ↦ (u 0, u 1)
        left_inv := fun ⟨_, _⟩ ↦ rfl
        right_inv := fun u ↦ by ext i; fin_cases i <;> rfl }
    rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    have hp : ∀ u v y z : Fin d, ([u, v, y, z] : List (Fin d)).Perm [y, z, u, v] := fun u v y z ↦ by
      simpa using (List.perm_append_comm (l₁ := [u, v]) (l₂ := [y, z]))
    have hpt : ∀ u v : Fin d,
        cw F [e2 (u, v) 0, e2 (u, v) 1, a, b] * cw F [e2 (u, v) 0, e2 (u, v) 1, c, e]
          = cw F [a, b, u, v] * cw F [c, e, u, v] := fun u v ↦ by
      change cw F [u, v, a, b] * cw F [u, v, c, e] = _
      rw [cw_perm F (hp u v a b), cw_perm F (hp u v c e)]
    simp_rw [hpt]
    unfold tenB; ring
  simp only [List.map_cons, List.map_nil, List.cons_append, List.nil_append, hten]
  ring

private def isValidPairing4 (P : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4))) : Bool :=
  P.length == 8 &&
  P.all (fun p ↦ p.1.1 != p.2.1) &&
  (List.finRange 4).all fun b ↦
    (List.finRange 4).all fun s ↦
      (P.countP fun p ↦ (p.1 == (b, s)) || (p.2 == (b, s))) == 1

private lemma btSplitVert_div2 (sp : Fin 3) (v s : Fin 4) : (btSplitVert sp v s).1 / 2 = v.1 := by
  dsimp only [btSplitVert]; split_ifs <;> dsimp <;> omega

private lemma btSplitVert_eq_iff (sp : Fin 3) (v b s : Fin 4) (r : Fin 2) :
    btSplitVert sp v s = ⟨2 * b.1 + r.1, by omega⟩ ↔
    v = b ∧ btSplitVert sp 0 s = ⟨r.1, by omega⟩ := by
  dsimp only [btSplitVert]
  split_ifs
  · constructor
    · intro h; have hv := congrArg (fun x : Fin 8 ↦ x.1) h; dsimp at hv
      exact ⟨Fin.ext (by omega), Fin.ext (by dsimp; omega)⟩
    · rintro ⟨rfl, hr⟩; have hrv := congrArg (fun x : Fin 8 ↦ x.1) hr; dsimp at hrv
      exact Fin.ext (by dsimp; omega)
  · constructor
    · intro h; have hv := congrArg (fun x : Fin 8 ↦ x.1) h; dsimp at hv
      exact ⟨Fin.ext (by omega), Fin.ext (by dsimp; omega)⟩
    · rintro ⟨rfl, hr⟩; have hrv := congrArg (fun x : Fin 8 ↦ x.1) hr; dsimp at hrv
      exact Fin.ext (by dsimp; omega)

private def eqUV42 {d : ℕ} : (Fin bt4IntEdges.length → Fin d) ≃ (Fin 4 → Fin 2 → Fin d) where
  toFun := fun f b i ↦ f ⟨2 * b.1 + i.1, by change 2 * b.1 + i.1 < 8; omega⟩
  invFun := fun uv k ↦ uv ⟨k.1 / 2, by have := k.2; change k.1 < 8 at this; omega⟩
    ⟨k.1 % 2, Nat.mod_lt _ (by decide)⟩
  left_inv := fun f ↦ by funext k; exact congrArg f (Fin.ext (by dsimp; omega))
  right_inv := fun uv ↦ by
    funext b i; dsimp
    have hb : (⟨(2 * b.1 + i.1) / 2, by omega⟩ : Fin 4) = b := Fin.ext (by dsimp; omega)
    have hi : (⟨(2 * b.1 + i.1) % 2, Nat.mod_lt _ (by decide)⟩ : Fin 2) = i :=
      Fin.ext (by dsimp; omega)
    rw [hb, hi]

private lemma incidentWords_bt4IntEdges_even {d : ℕ} (uv : Fin 4 → Fin 2 → Fin d) (b : Fin 4) :
    incidentWords bt4IntEdges (eqUV42.symm uv) ⟨2 * b.1, by omega⟩ = [uv b 0, uv b 1] := by
  fin_cases b <;> rfl

private lemma incidentWords_bt4IntEdges_odd {d : ℕ} (uv : Fin 4 → Fin 2 → Fin d) (b : Fin 4) :
    incidentWords bt4IntEdges (eqUV42.symm uv) ⟨2 * b.1 + 1, by omega⟩ = [uv b 0, uv b 1] := by
  fin_cases b <;> rfl

set_option maxHeartbeats 400000 in
private lemma gsum_J4c_eq_bt4 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (P : List ((Fin 4 × Fin 4) × (Fin 4 × Fin 4))) (hP : isValidPairing4 P = true) :
    (1 / 576 : ℝ) * gsum (phiC (J4c (gaussE d) F)) (P.map fun p ↦ (p.1.1, p.2.1)) (fun _ ↦ [])
      = (36 / 81 : ℝ) * ∑ sp4 : Fin 4 → Fin 3, gval8 F (bt4Edges sp4 P) := by
  have hlenP : P.length = 8 := by
    unfold isValidPairing4 at hP; simp only [Bool.and_eq_true, beq_iff_eq] at hP; exact hP.1.1
  have hneP : ∀ p ∈ P, p.1.1 ≠ p.2.1 := by
    unfold isValidPairing4 at hP
    simp only [Bool.and_eq_true, List.all_eq_true, bne_iff_ne] at hP
    exact hP.1.2
  have hcntP : ∀ b s : Fin 4, (P.countP fun p ↦ (p.1 == (b, s)) || (p.2 == (b, s))) = 1 := by
    unfold isValidPairing4 at hP
    simp only [Bool.and_eq_true, List.all_eq_true, beq_iff_eq] at hP
    intro b s; exact hP.2 b (List.mem_finRange b) s (List.mem_finRange s)
  -- Helper: extract the unique edge index carrying slot `(b, s)`.
  have hex : ∀ b s : Fin 4, ∃ t : Fin P.length,
      (P[t.1].1 = (b, s) ∨ P[t.1].2 = (b, s)) := fun b s ↦ by
    have hc := hcntP b s
    have hpos : 0 < P.countP fun p ↦ (p.1 == (b, s)) || (p.2 == (b, s)) := by omega
    rw [List.countP_pos_iff] at hpos
    rcases hpos with ⟨p, hp_mem, hp_cond⟩
    rcases List.getElem_of_mem hp_mem with ⟨i, hi, rfl⟩
    refine ⟨⟨i, hi⟩, ?_⟩
    simpa [Bool.or_eq_true, beq_iff_eq] using hp_cond
  -- Choose the unique edge index for each `(b, s)` as an opaque function.
  obtain ⟨edgeOf, hedgeOf_spec⟩ : ∃ edgeOf : Fin 4 → Fin 4 → Fin P.length,
      ∀ b s : Fin 4, P[(edgeOf b s).1].1 = (b, s) ∨ P[(edgeOf b s).1].2 = (b, s) :=
    ⟨fun b s ↦ (hex b s).choose, fun b s ↦ (hex b s).choose_spec⟩
  have huniq : ∀ b s : Fin 4, ∀ t : Fin P.length,
      (P[t.1].1 = (b, s) ∨ P[t.1].2 = (b, s)) → t = edgeOf b s := by
    intro b s t ht
    by_contra hne
    have hge2 : 2 ≤ P.countP fun p ↦ (p.1 == (b, s)) || (p.2 == (b, s)) := by
      have hidx : (List.finRange P.length).countP
          (fun k ↦ (P[k.1].1 == (b, s)) || (P[k.1].2 == (b, s)))
          = P.countP (fun p ↦ (p.1 == (b, s)) || (p.2 == (b, s))) := by
        have hmap : P = (List.finRange P.length).map fun k ↦ P[k.1] := by
          apply List.ext_getElem <;> simp
        conv_rhs => rw [hmap]
        rw [List.countP_map]; rfl
      have ht_mem : t ∈ (List.finRange P.length).filter
          fun k ↦ (P[k.1].1 == (b, s)) || (P[k.1].2 == (b, s)) := by
        rw [List.mem_filter]
        refine ⟨List.mem_finRange t, ?_⟩
        simpa [Bool.or_eq_true, beq_iff_eq] using ht
      have he_mem : edgeOf b s ∈ (List.finRange P.length).filter
          fun k ↦ (P[k.1].1 == (b, s)) || (P[k.1].2 == (b, s)) := by
        rw [List.mem_filter]
        refine ⟨List.mem_finRange _, ?_⟩
        simpa [Bool.or_eq_true, beq_iff_eq] using hedgeOf_spec b s
      have hcard : 2 ≤ ((List.finRange P.length).filter
          fun k ↦ (P[k.1].1 == (b, s)) || (P[k.1].2 == (b, s))).length := by
        have hfs : ({t, edgeOf b s} : Finset (Fin P.length)) ⊆
            ((List.finRange P.length).filter
              fun k ↦ (P[k.1].1 == (b, s)) || (P[k.1].2 == (b, s))).toFinset := by
          intro k hk
          simp only [Finset.mem_insert, Finset.mem_singleton] at hk
          rw [List.mem_toFinset]
          rcases hk with rfl | rfl <;> assumption
        have h1 := Finset.card_le_card hfs
        rw [Finset.card_pair hne] at h1
        exact h1.trans (List.toFinset_card_le _)
      rw [← hidx, List.countP_eq_length_filter]
      exact hcard
    have := hcntP b s
    omega
  -- Now prove the main identity!
  rw [gsum_phiC_eq_sum_incident]
  let eqP : (Fin (P.map fun p ↦ (p.1.1, p.2.1)).length → Fin d) ≃ (Fin P.length → Fin d) :=
    Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
  have hsum_eqP :
      (∑ idx : Fin (P.map fun p ↦ (p.1.1, p.2.1)).length → Fin d,
        ∏ v : Fin 4, cw (J4c (gaussE d) F) (incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) idx v))
      = ∑ idx : Fin P.length → Fin d,
        ∏ v : Fin 4, cw (J4c (gaussE d) F)
          (incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) (eqP.symm idx) v) :=
    Fintype.sum_equiv eqP _ _ fun idx ↦ by
      simp only [Equiv.symm_apply_apply]
  rw [hsum_eqP]
  -- Rewrite `incidentWords (P.map ...) idx b` as a permutation of `[idx (edgeOf b 0), ..., 3]`.
  have hinc_base : ∀ (idx : Fin P.length → Fin d) (b : Fin 4),
      (incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) (eqP.symm idx) b).Perm
        [idx (edgeOf b 0), idx (edgeOf b 1), idx (edgeOf b 2), idx (edgeOf b 3)] := by
    intro idx b
    have hof : P.map (fun p ↦ (p.1.1, p.2.1)) = List.ofFn fun t : Fin P.length ↦
        (P[t.1].1.1, P[t.1].2.1) := by
      apply List.ext_getElem <;> simp
    have hcast : ∀ (L : List (Fin 4 × Fin 4)) (hL : L = List.ofFn fun t : Fin P.length ↦
        (P[t.1].1.1, P[t.1].2.1)) (hLen : L.length = P.length),
        incidentWords L (idx ∘ Fin.cast hLen) b
          = ((List.finRange P.length).filter fun t ↦
              P[t.1].1.1 == b || P[t.1].2.1 == b).map idx := by
      intro L hL hLen
      subst hL
      exact incidentWords_ofFn (fun t : Fin P.length ↦ (P[t.1].1.1, P[t.1].2.1))
        (fun t ↦ hneP P[t.1] (List.getElem_mem t.2)) idx b
    have heq_inc : incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) (eqP.symm idx) b
        = ((List.finRange P.length).filter fun t ↦
            P[t.1].1.1 == b || P[t.1].2.1 == b).map idx :=
      hcast _ hof (List.length_map _)
    rw [heq_inc]
    have hperm_idx : ((List.finRange P.length).filter fun t ↦
          P[t.1].1.1 == b || P[t.1].2.1 == b).Perm
        [edgeOf b 0, edgeOf b 1, edgeOf b 2, edgeOf b 3] := by
      have hnd1 : ((List.finRange P.length).filter fun t ↦
          P[t.1].1.1 == b || P[t.1].2.1 == b).Nodup := (List.nodup_finRange _).filter _
      have hinj_e : Function.Injective (edgeOf b) := fun s1 s2 heq ↦ by
        have h1 := hedgeOf_spec b s1
        have h2 := hedgeOf_spec b s2
        simp only [heq] at h1
        have hne_b := hneP P[(edgeOf b s2).1] (List.getElem_mem (edgeOf b s2).2)
        rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
        · have := h1.symm.trans h2; exact congrArg Prod.snd this
        · exfalso; exact hne_b (by rw [h1, h2])
        · exfalso; exact hne_b (by rw [h1, h2])
        · have := h1.symm.trans h2; exact congrArg Prod.snd this
      have hnd2 :
          ([edgeOf b 0, edgeOf b 1, edgeOf b 2, edgeOf b 3] : List (Fin P.length)).Nodup := by
        have hfr : ([edgeOf b 0, edgeOf b 1, edgeOf b 2, edgeOf b 3] : List (Fin P.length))
            = (List.finRange 4).map (edgeOf b) := by
          rw [show (List.finRange 4 : List (Fin 4)) = [0, 1, 2, 3] by decide]; rfl
        rw [hfr]
        exact (List.nodup_finRange 4).map hinj_e
      rw [List.perm_ext_iff_of_nodup hnd1 hnd2]
      intro t
      simp only [List.mem_filter, List.mem_finRange, true_and, Bool.or_eq_true, beq_iff_eq,
        List.mem_cons, List.not_mem_nil, or_false]
      constructor
      · intro h
        rcases h with h1 | h2
        · have hslot : P[t.1].1 = (b, P[t.1].1.2) := Prod.ext h1 rfl
          have ht := huniq b P[t.1].1.2 t (Or.inl hslot)
          generalize P[t.1].1.2 = s at ht
          fin_cases s <;> simp [ht]
        · have hslot : P[t.1].2 = (b, P[t.1].2.2) := Prod.ext h2 rfl
          have ht := huniq b P[t.1].2.2 t (Or.inr hslot)
          generalize P[t.1].2.2 = s at ht
          fin_cases s <;> simp [ht]
      · intro h
        rcases h with rfl | rfl | rfl | rfl
        all_goals
          rcases hedgeOf_spec b _ with hs | hs
          · exact Or.inl (congrArg Prod.fst hs)
          · exact Or.inr (congrArg Prod.fst hs)
    exact hperm_idx.map idx
  -- Expand each `cw (J4c F)` via `cw_J4c_eq_sum_fin3`.
  have hprod_expand : ∀ idx : Fin P.length → Fin d,
      (∏ b : Fin 4, cw (J4c (gaussE d) F)
        (incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) (eqP.symm idx) b))
      = (1 / 1296 : ℝ) * ∑ sp4 : Fin 4 → Fin 3, ∑ uv : Fin 4 → Fin 2 → Fin d,
          ∏ b : Fin 4,
            cw F ([uv b 0, uv b 1] ++ ((List.finRange 4).filter fun s ↦
              btSplitVert (sp4 b) 0 s == 0).map (fun s ↦ idx (edgeOf b s)))
            * cw F ([uv b 0, uv b 1] ++ ((List.finRange 4).filter fun s ↦
              btSplitVert (sp4 b) 0 s == 1).map (fun s ↦ idx (edgeOf b s))) := fun idx ↦ by
    have hpt : ∀ b : Fin 4,
        cw (J4c (gaussE d) F) (incidentWords (P.map fun p ↦ (p.1.1, p.2.1)) (eqP.symm idx) b)
        = (1 / 6 : ℝ) * ∑ sp : Fin 3, ∑ u : Fin 2 → Fin d,
            cw F ([u 0, u 1] ++ ((List.finRange 4).filter fun s ↦
              btSplitVert sp 0 s == 0).map (fun s ↦ idx (edgeOf b s)))
            * cw F ([u 0, u 1] ++ ((List.finRange 4).filter fun s ↦
              btSplitVert sp 0 s == 1).map (fun s ↦ idx (edgeOf b s))) := fun b ↦ by
      rw [cw_perm _ (hinc_base idx b)]
      exact cw_J4c_eq_sum_fin3 hF (fun s ↦ idx (edgeOf b s))
    simp_rw [hpt, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_univ, Fintype.card_fin]
    rw [show ((1 / 6 : ℝ) ^ 4) = (1 / 1296 : ℝ) by norm_num]
    congr 1
    rw [Fintype.prod_sum]
    refine Finset.sum_congr rfl fun sp4 _ ↦ ?_
    rw [Fintype.prod_sum]
    exact Finset.sum_congr rfl fun uv _ ↦ Finset.prod_mul_distrib
  simp_rw [hprod_expand]
  rw [← Finset.mul_sum, Finset.sum_comm]
  -- Match each `sp4` with `gval8 F (bt4Edges sp4 P)`.
  have hsp : ∀ sp4 : Fin 4 → Fin 3,
      (∑ idx : Fin P.length → Fin d, ∑ uv : Fin 4 → Fin 2 → Fin d,
        ∏ b : Fin 4,
          cw F ([uv b 0, uv b 1] ++ ((List.finRange 4).filter fun s ↦
            btSplitVert (sp4 b) 0 s == 0).map (fun s ↦ idx (edgeOf b s)))
          * cw F ([uv b 0, uv b 1] ++ ((List.finRange 4).filter fun s ↦
            btSplitVert (sp4 b) 0 s == 1).map (fun s ↦ idx (edgeOf b s))))
      = gsum (phiC F) (bt4Edges sp4 P) (fun _ ↦ []) := fun sp4 ↦ by
    rw [gsum_phiC_eq_sum_incident, bt4Edges]
    rw [sum_incident_append (g := fun w ↦ ∏ v : Fin 8, cw F (w v)), Finset.sum_comm]
    let eqE : (Fin (P.map fun p ↦
          (btSplitVert (sp4 p.1.1) p.1.1 p.1.2, btSplitVert (sp4 p.2.1) p.2.1 p.2.2)).length
          → Fin d) ≃ (Fin P.length → Fin d) :=
      Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
    rw [← Fintype.sum_equiv eqUV42.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun uv _ ↦ ?_
    rw [← Fintype.sum_equiv eqE.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun idx _ ↦ ?_
    -- Split `∏ v : Fin 8` into `∏ b : Fin 4, f (2b) * f (2b + 1)`.
    have hprod8 : ∀ g : Fin 8 → ℝ,
        (∏ v : Fin 8, g v) = ∏ b : Fin 4, g ⟨2 * b.1, by omega⟩ * g ⟨2 * b.1 + 1, by omega⟩ := by
      intro g
      simp only [Fin.prod_univ_eight, Fin.prod_univ_four]
      change g 0 * g 1 * g 2 * g 3 * g 4 * g 5 * g 6 * g 7
        = g 0 * g 1 * (g 2 * g 3) * (g 4 * g 5) * (g 6 * g 7)
      ring
    rw [hprod8]
    refine Finset.prod_congr rfl fun b _ ↦ ?_
    have hne_sp : ∀ t : Fin P.length,
        btSplitVert (sp4 P[t.1].1.1) P[t.1].1.1 P[t.1].1.2 ≠
        btSplitVert (sp4 P[t.1].2.1) P[t.1].2.1 P[t.1].2.2 := fun t ↦ by
      have hne := hneP P[t.1] (List.getElem_mem t.2)
      intro h
      have hv := congrArg (fun x : Fin 8 ↦ x.1 / 2) h
      rw [btSplitVert_div2, btSplitVert_div2] at hv
      exact hne (Fin.ext hv)
    let fE : Fin P.length → Fin 8 × Fin 8 := fun t ↦
      (btSplitVert (sp4 P[t.1].1.1) P[t.1].1.1 P[t.1].1.2,
       btSplitVert (sp4 P[t.1].2.1) P[t.1].2.1 P[t.1].2.2)
    have hof_sp : (P.map fun p ↦
          (btSplitVert (sp4 p.1.1) p.1.1 p.1.2, btSplitVert (sp4 p.2.1) p.2.1 p.2.2))
        = List.ofFn fE := by
      apply List.ext_getElem <;> simp [fE]
    have hinc_sp : ∀ v : Fin 8,
        incidentWords (P.map fun p ↦
            (btSplitVert (sp4 p.1.1) p.1.1 p.1.2, btSplitVert (sp4 p.2.1) p.2.1 p.2.2))
          (eqE.symm idx) v
        = ((List.finRange P.length).filter fun t ↦
            (fE t).1 == v || (fE t).2 == v).map idx := fun v ↦ by
      have hcast : ∀ (L : List (Fin 8 × Fin 8)) (hL : L = List.ofFn fE)
          (hLen : L.length = P.length),
          incidentWords L (idx ∘ Fin.cast hLen) v
            = ((List.finRange P.length).filter fun t ↦ (fE t).1 == v || (fE t).2 == v).map idx := by
        intro L hL hLen
        subst hL
        exact incidentWords_ofFn fE hne_sp idx (hL := List.length_ofFn) v
      exact hcast _ hof_sp (List.length_map _)
    have hsplit_eq : ∀ (r : Fin 2),
        (((List.finRange 4).filter fun s ↦ btSplitVert (sp4 b) 0 s == ⟨r.1, by omega⟩).map
            (fun s ↦ idx (edgeOf b s))).Perm
          (incidentWords (P.map fun p ↦
              (btSplitVert (sp4 p.1.1) p.1.1 p.1.2, btSplitVert (sp4 p.2.1) p.2.1 p.2.2))
            (eqE.symm idx) ⟨2 * b.1 + r.1, by omega⟩) := fun r ↦ by
      rw [hinc_sp]
      change (((List.finRange 4).filter fun s ↦ btSplitVert (sp4 b) 0 s == ⟨r.1, by omega⟩).map
          (idx ∘ edgeOf b)).Perm _
      rw [← List.map_map]
      refine List.Perm.map idx ?_
      have hinj_e : Function.Injective (edgeOf b) := fun s1 s2 heq ↦ by
        have h1 := hedgeOf_spec b s1; have h2 := hedgeOf_spec b s2; simp only [heq] at h1
        have hne_b := hneP P[(edgeOf b s2).1] (List.getElem_mem (edgeOf b s2).2)
        rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
        · exact congrArg Prod.snd (h1.symm.trans h2)
        · exact False.elim (hne_b (by rw [h1, h2]))
        · exact False.elim (hne_b (by rw [h1, h2]))
        · exact congrArg Prod.snd (h1.symm.trans h2)
      have hnd1 : (((List.finRange 4).filter fun s ↦
          btSplitVert (sp4 b) 0 s == ⟨r.1, by omega⟩).map (edgeOf b)).Nodup :=
        ((List.nodup_finRange 4).filter _).map hinj_e
      have hnd2 : ((List.finRange P.length).filter fun t ↦
          (fE t).1 == ⟨2 * b.1 + r.1, by omega⟩ ||
          (fE t).2 == ⟨2 * b.1 + r.1, by omega⟩).Nodup :=
        (List.nodup_finRange _).filter _
      rw [List.perm_ext_iff_of_nodup hnd1 hnd2]
      intro t
      simp only [List.mem_map, List.mem_filter, List.mem_finRange, true_and, beq_iff_eq,
        Bool.or_eq_true, fE]
      constructor
      · rintro ⟨s, hs, rfl⟩
        rcases hedgeOf_spec b s with h1 | h2
        · left; rw [h1]; exact (btSplitVert_eq_iff (sp4 b) b b s r).2 ⟨rfl, hs⟩
        · right; rw [h2]; exact (btSplitVert_eq_iff (sp4 b) b b s r).2 ⟨rfl, hs⟩
      · intro ht
        rcases ht with h1 | h2
        · obtain ⟨hb, hs⟩ := (btSplitVert_eq_iff _ _ b _ r).1 h1
          rw [hb] at hs
          have hslot : P[t.1].1 = (b, P[t.1].1.2) := Prod.ext hb rfl
          exact ⟨P[t.1].1.2, hs, (huniq b P[t.1].1.2 t (Or.inl hslot)).symm⟩
        · obtain ⟨hb, hs⟩ := (btSplitVert_eq_iff _ _ b _ r).1 h2
          rw [hb] at hs
          have hslot : P[t.1].2 = (b, P[t.1].2.2) := Prod.ext hb rfl
          exact ⟨P[t.1].2.2, hs, (huniq b P[t.1].2.2 t (Or.inr hslot)).symm⟩
    dsimp only
    rw [incidentWords_bt4IntEdges_even, incidentWords_bt4IntEdges_odd]
    have hp0 := hsplit_eq 0
    have hp1 := hsplit_eq 1
    simp only [Fin.val_zero, add_zero, Fin.val_one] at hp0 hp1
    have h0 : (⟨0, by omega⟩ : Fin 8) = 0 := rfl
    have h1 : (⟨1, by omega⟩ : Fin 8) = 1 := rfl
    rw [h0] at hp0; rw [h1] at hp1
    rw [cw_perm F (hp0.append_left [uv b 0, uv b 1]),
      cw_perm F (hp1.append_left [uv b 0, uv b 1])]
  simp_rw [hsp]
  unfold gval8
  rw [← Finset.mul_sum]
  ring

lemma J4c_pow4_eq_gval8 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gaussE d (J4c (gaussE d) F ^ 4)
      = (4 / 3 : ℝ) * (∑ sp4 : Fin 4 → Fin 3, gval8 F (bt4Edges sp4 pDisc4))
        + (128 / 3 : ℝ) * (∑ sp4 : Fin 4 → Fin 3, gval8 F (bt4Edges sp4 pH34))
        + 48 * (∑ sp4 : Fin 4 → Fin 3, gval8 F (bt4Edges sp4 pH24))
        + 192 * (∑ sp4 : Fin 4 → Fin 3, gval8 F (bt4Edges sp4 pH14)) := by
  have hE := gaussE_isGaussianExpectation d
  have hG : Chaos4 (J4c (gaussE d) F) := hF.J4c_chaos4 hE
  have h4 := hG.fourth_cumulant_eq_invH
  have hdisc := gsum_J4c_eq_bt4 hF pDisc4 (by decide +kernel)
  have hh3 := gsum_J4c_eq_bt4 hF pH34 (by decide +kernel)
  have hh2 := gsum_J4c_eq_bt4 hF pH24 (by decide +kernel)
  have hh1 := gsum_J4c_eq_bt4 hF pH14 (by decide +kernel)
  have hpd : gsum (phiC (J4c (gaussE d) F)) (pDisc4.map fun p ↦ (p.1.1, p.2.1)) (fun _ ↦ [])
      = gsum (phiC (J4c (gaussE d) F)) e4Disc (fun _ ↦ []) := rfl
  have hp3 : gsum (phiC (J4c (gaussE d) F)) (pH34.map fun p ↦ (p.1.1, p.2.1)) (fun _ ↦ [])
      = gsum (phiC (J4c (gaussE d) F)) e4H3 (fun _ ↦ []) :=
    gsum_perm (phiC_permInv _) (by decide) _
  have hp2 : gsum (phiC (J4c (gaussE d) F)) (pH24.map fun p ↦ (p.1.1, p.2.1)) (fun _ ↦ [])
      = gsum (phiC (J4c (gaussE d) F)) e4H2 (fun _ ↦ []) :=
    gsum_perm (phiC_permInv _) (by decide) _
  have hp1 : gsum (phiC (J4c (gaussE d) F)) (pH14.map fun p ↦ (p.1.1, p.2.1)) (fun _ ↦ [])
      = gsum (phiC (J4c (gaussE d) F)) e4H1 (fun _ ↦ []) :=
    gsum_perm (phiC_permInv _) (by decide) _
  rw [hpd, gsum_e4Disc hG] at hdisc
  rw [hp3, gsum_e4H3] at hh3
  rw [hp2, gsum_e4H2] at hh2
  rw [hp1, gsum_e4H1] at hh1
  linarith

/-! #### 8-vertex base-32 `graphKey8`, `Perm8` relabeling, and balanced `VecTree` -/

def pairCode8 (e : Fin 8 × Fin 8) : ℕ :=
  let a := min e.1.1 e.2.1
  let b := max e.1.1 e.2.1
  if a < b then a * (15 - a) / 2 + (b - a - 1) else 28

def pairOfCode8 (k : Fin 28) : Fin 8 × Fin 8 :=
  match k.1 with
  | 0 => (0, 1)  | 1 => (0, 2)  | 2 => (0, 3)  | 3 => (0, 4)  | 4 => (0, 5)  | 5 => (0, 6)
  | 6 => (0, 7)  | 7 => (1, 2)  | 8 => (1, 3)  | 9 => (1, 4)  | 10 => (1, 5) | 11 => (1, 6)
  | 12 => (1, 7) | 13 => (2, 3) | 14 => (2, 4) | 15 => (2, 5) | 16 => (2, 6) | 17 => (2, 7)
  | 18 => (3, 4) | 19 => (3, 5) | 20 => (3, 6) | 21 => (3, 7) | 22 => (4, 5) | 23 => (4, 6)
  | 24 => (4, 7) | 25 => (5, 6) | 26 => (5, 7) | _ => (6, 7)

def pow32Table (k : ℕ) : ℕ := 1 <<< (5 * k)

private lemma pow32Table_eq (k : ℕ) : pow32Table k = 32 ^ k := by
  unfold pow32Table
  rw [Nat.shiftLeft_eq, one_mul, show (32 : ℕ) = 2 ^ 5 by decide, ← pow_mul]

private lemma pairCode8_spec : ∀ e : Fin 8 × Fin 8, e.1 ≠ e.2 →
    ∃ k : Fin 28, pairCode8 e = k.1 ∧ normP e = pairOfCode8 k := by
  decide +kernel

private lemma pairOfCode8_inj : ∀ k₁ k₂ : Fin 28, pairOfCode8 k₁ = pairOfCode8 k₂ → k₁ = k₂ := by
  decide +kernel

def graphKey8 (es : List (Fin 8 × Fin 8)) : ℕ :=
  es.foldl (fun acc e ↦ acc + pow32Table (pairCode8 e)) 0

private lemma graphKey8_foldl (es : List (Fin 8 × Fin 8)) (a : ℕ) :
    es.foldl (fun acc e ↦ acc + pow32Table (pairCode8 e)) a = a + graphKey8 es := by
  induction es generalizing a with
  | nil => simp [graphKey8]
  | cons e es ih =>
    simp only [graphKey8, List.foldl_cons, zero_add] at ih ⊢
    rw [ih (a + pow32Table (pairCode8 e)), ih (pow32Table (pairCode8 e))]
    omega

private lemma graphKey8_cons (e : Fin 8 × Fin 8) (es : List (Fin 8 × Fin 8)) :
    graphKey8 (e :: es) = pow32Table (pairCode8 e) + graphKey8 es := by
  simp only [graphKey8, List.foldl_cons, zero_add]
  exact graphKey8_foldl es (pow32Table (pairCode8 e))

lemma graphKey8_eq_sum_count (es : List (Fin 8 × Fin 8)) (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    graphKey8 es = ∑ k : Fin 28, (es.map normP).count (pairOfCode8 k) * 32 ^ k.1 := by
  induction es with
  | nil => simp [graphKey8]
  | cons e es ih =>
    have he : e.1 ≠ e.2 := hloop e List.mem_cons_self
    have hes : ∀ x ∈ es, x.1 ≠ x.2 := fun x hx ↦ hloop x (List.mem_cons_of_mem e hx)
    obtain ⟨k₀, hk₀, hp₀⟩ := pairCode8_spec e he
    rw [graphKey8_cons, ih hes, hk₀, pow32Table_eq k₀.1]
    simp only [List.map_cons, List.count_cons, hp₀]
    have hsplit : ∀ k : Fin 28,
        ((es.map normP).count (pairOfCode8 k)
            + if pairOfCode8 k₀ == pairOfCode8 k then 1 else 0) * 32 ^ k.1
        = (es.map normP).count (pairOfCode8 k) * 32 ^ k.1
          + (if k = k₀ then 32 ^ k₀.1 else 0) := fun k ↦ by
      by_cases hkk : k = k₀
      · subst hkk; simp; ring
      · have hne : (pairOfCode8 k₀ == pairOfCode8 k) = false :=
          beq_false_of_ne fun h ↦ hkk (pairOfCode8_inj k₀ k h).symm
        simp [hkk, hne]
    simp_rw [hsplit, Finset.sum_add_distrib]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
    omega

private lemma base32_inj : ∀ {n : ℕ} {f g : Fin n → ℕ},
    (∀ i, f i < 32) → (∀ i, g i < 32) →
    (∑ i : Fin n, f i * 32 ^ i.1) = (∑ i : Fin n, g i * 32 ^ i.1) →
    ∀ i, f i = g i
  | 0, _, _, _, _, _, i => Fin.elim0 i
  | n + 1, f, g, hf, hg, heq, i => by
    rw [Fin.sum_univ_succ, Fin.sum_univ_succ] at heq
    have hpow : ∀ k : Fin n, 32 ^ (k.succ : ℕ) = 32 * 32 ^ k.1 := fun k ↦ by
      simp [pow_succ, mul_comm]
    simp_rw [hpow, ← mul_assoc, mul_comm _ 32, mul_assoc, ← Finset.mul_sum] at heq
    simp only [Fin.val_zero, pow_zero, mul_one] at heq
    have h0 : f 0 = g 0 := by
      have hf0 := hf 0; have hg0 := hg 0
      have hmod := congrArg (· % 32) heq
      simp [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hf0, Nat.mod_eq_of_lt hg0] at hmod
      exact hmod
    have hrest : ∑ k : Fin n, f k.succ * 32 ^ k.1 = ∑ k : Fin n, g k.succ * 32 ^ k.1 := by
      omega
    refine Fin.cases h0 (fun k ↦ ?_) i
    exact base32_inj (fun j ↦ hf j.succ) (fun j ↦ hg j.succ) hrest k

lemma gval8_eq_of_relabelKey {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {es es' : List (Fin 8 × Fin 8)} {π : Fin 8 → Fin 8}
    (hlen : es.length < 32) (hlen' : es'.length < 32)
    (hl : ∀ e ∈ es, e.1 ≠ e.2) (hl' : ∀ e ∈ es', e.1 ≠ e.2)
    (hinj : ∀ a b : Fin 8, π a = π b → a = b)
    (hkey : graphKey8 (es.map fun e ↦ (π e.1, π e.2)) = graphKey8 es') :
    gval8 F es = gval8 F es' := by
  unfold gval8; congr 1
  have hbij : Function.Bijective π := Finite.injective_iff_bijective.mp fun a b ↦ hinj a b
  let σ : Fin 8 ≃ Fin 8 := Equiv.ofBijective π hbij
  let esπ := es.map fun e ↦ (π e.1, π e.2)
  have hlπ : ∀ e ∈ esπ, e.1 ≠ e.2 := by
    intro e he
    rcases List.mem_map.mp he with ⟨x, hx, rfl⟩
    exact fun h ↦ hl x hx (hinj x.1 x.2 h)
  have hsum : ∑ k : Fin 28, (esπ.map normP).count (pairOfCode8 k) * 32 ^ k.1
      = ∑ k : Fin 28, (es'.map normP).count (pairOfCode8 k) * 32 ^ k.1 := by
    rw [← graphKey8_eq_sum_count esπ hlπ, ← graphKey8_eq_sum_count es' hl']
    exact hkey
  have hcnt_lt1 : ∀ k : Fin 28, (esπ.map normP).count (pairOfCode8 k) < 32 := fun k ↦ by
    have h1 := List.count_le_length (a := pairOfCode8 k) (l := esπ.map normP)
    simp only [List.length_map] at h1
    have hlenπ : esπ.length = es.length := List.length_map _
    omega
  have hcnt_lt2 : ∀ k : Fin 28, (es'.map normP).count (pairOfCode8 k) < 32 := fun k ↦ by
    have h1 := List.count_le_length (a := pairOfCode8 k) (l := es'.map normP)
    simp only [List.length_map] at h1
    omega
  have hcnt_eq := base32_inj hcnt_lt1 hcnt_lt2 hsum
  have hperm : (esπ.map normP).Perm (es'.map normP) := by
    rw [List.perm_iff_count]
    intro p
    by_cases hp : ∃ k : Fin 28, p = pairOfCode8 k
    · rcases hp with ⟨k, rfl⟩; exact hcnt_eq k
    · have hc1 : (esπ.map normP).count p = 0 := by
        rw [List.count_eq_zero]
        intro hmem
        rcases List.mem_map.mp hmem with ⟨e, he, rfl⟩
        obtain ⟨k, _, hpk⟩ := pairCode8_spec e (hlπ e he)
        exact hp ⟨k, hpk⟩
      have hc2 : (es'.map normP).count p = 0 := by
        rw [List.count_eq_zero]
        intro hmem
        rcases List.mem_map.mp hmem with ⟨e, he, rfl⟩
        obtain ⟨k, _, hpk⟩ := pairCode8_spec e (hl' e he)
        exact hp ⟨k, hpk⟩
      rw [hc1, hc2]
  calc gsum (phiC F) es (fun _ ↦ [])
      = gsum (phiC F) esπ (fun _ ↦ []) :=
        (gsum_relabel σ (phiC_relabel F σ) es (fun _ ↦ [])).symm
    _ = gsum (phiC F) (esπ.map normP) (fun _ ↦ []) := (gsum_map_normP (phiC_permInv F) esπ _).symm
    _ = gsum (phiC F) (es'.map normP) (fun _ ↦ []) := gsum_perm (phiC_permInv F) hperm _
    _ = gsum (phiC F) es' (fun _ ↦ []) := gsum_map_normP (phiC_permInv F) es' _

/-- Compact 8-tuple encoding of a vertex permutation `Fin 8 → Fin 8`. -/
abbrev Perm8 := Fin 8 × Fin 8 × Fin 8 × Fin 8 × Fin 8 × Fin 8 × Fin 8 × Fin 8

def applyPerm8 (p : Perm8) : Fin 8 → Fin 8
  | 0 => p.1
  | 1 => p.2.1
  | 2 => p.2.2.1
  | 3 => p.2.2.2.1
  | 4 => p.2.2.2.2.1
  | 5 => p.2.2.2.2.2.1
  | 6 => p.2.2.2.2.2.2.1
  | 7 => p.2.2.2.2.2.2.2

def isInjPerm8 (p : Perm8) : Bool :=
  (List.finRange 8).all fun i ↦
    (List.finRange 8).all fun j ↦
      if i == j then true else applyPerm8 p i != applyPerm8 p j

lemma inj_of_isInjPerm8 {p : Perm8} (h : isInjPerm8 p = true) :
    ∀ x y : Fin 8, applyPerm8 p x = applyPerm8 p y → x = y := by
  unfold isInjPerm8 at h
  simp only [List.all_eq_true] at h
  intro x y hxy
  by_contra hne
  have h1 := h x (List.mem_finRange x) y (List.mem_finRange y)
  have hbeq : (x == y) = false := beq_false_of_ne hne
  rw [hbeq] at h1
  simp only [Bool.false_eq_true, ↓reduceIte, bne_iff_ne] at h1
  exact h1 hxy

/-! #### 4-vertex half-graphs, gluing, and finite-group projection SOS -/

noncomputable def halfGraphVal {d : ℕ} (F : MvPolynomial (Fin d) ℝ) {q : ℕ}
    (intEd : List (Fin 4 × Fin 4)) (leg : Fin q → Fin 4) (x : Fin q → Fin d) : ℝ :=
  (1 / 576 : ℝ) * ∑ idx : Fin intEd.length → Fin d,
    ∏ v : Fin 4, cw F (incidentWords intEd idx v
      ++ ((List.finRange q).filter fun t ↦ leg t == v).map x)

def glueHalfGraphs {q : ℕ} (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) : List (Fin 8 × Fin 8) :=
  (edL.map (fun e ↦ (castL8 e.1, castL8 e.2)) ++ edR.map (fun e ↦ (castR8 e.1, castR8 e.2)))
    ++ List.ofFn (fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))

private lemma sum_halfGraphVal_mul {d : ℕ} (F : MvPolynomial (Fin d) ℝ) {q : ℕ}
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) :
    (∑ x : Fin q → Fin d, halfGraphVal F edL legL x * halfGraphVal F edR legR x)
      = gval8 F (glueHalfGraphs edL legL edR legR) := by
  unfold halfGraphVal gval8 glueHalfGraphs
  rw [gsum_phiC_eq_sum_incident]
  rw [sum_incident_append (g := fun w ↦ ∏ v : Fin 8, cw F (w v))]
  have hsplitLR :
      (∑ i₁ : Fin (edL.map (fun e ↦ (castL8 e.1, castL8 e.2))
            ++ edR.map (fun e ↦ (castR8 e.1, castR8 e.2))).length → Fin d,
        ∑ i₂ : Fin (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t))).length → Fin d,
          ∏ v : Fin 8, cw F
            (incidentWords (edL.map (fun e ↦ (castL8 e.1, castL8 e.2))
              ++ edR.map (fun e ↦ (castR8 e.1, castR8 e.2))) i₁ v
              ++ incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
                i₂ v))
      = ∑ iL : Fin (edL.map fun e ↦ (castL8 e.1, castL8 e.2)).length → Fin d,
        ∑ iR : Fin (edR.map fun e ↦ (castR8 e.1, castR8 e.2)).length → Fin d,
        ∑ iQ : Fin (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t))).length → Fin d,
          ∏ v : Fin 8, cw F
            ((incidentWords (edL.map fun e ↦ (castL8 e.1, castL8 e.2)) iL v
              ++ incidentWords (edR.map fun e ↦ (castR8 e.1, castR8 e.2)) iR v)
              ++ incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
                iQ v) :=
    sum_incident_append (edL.map fun e ↦ (castL8 e.1, castL8 e.2))
      (edR.map fun e ↦ (castR8 e.1, castR8 e.2))
      (fun w ↦ ∑ iQ : Fin (List.ofFn fun t : Fin q ↦
          (castL8 (legL t), castR8 (legR t))).length → Fin d,
        ∏ v : Fin 8, cw F (w v
          ++ incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t))) iQ v))
  rw [hsplitLR]
  let eqL : (Fin (edL.map fun e ↦ (castL8 e.1, castL8 e.2)).length → Fin d)
      ≃ (Fin edL.length → Fin d) :=
    Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
  let eqR : (Fin (edR.map fun e ↦ (castR8 e.1, castR8 e.2)).length → Fin d)
      ≃ (Fin edR.length → Fin d) :=
    Equiv.arrowCongr (finCongr (List.length_map _)) (Equiv.refl _)
  let eqQ : (Fin (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t))).length → Fin d)
      ≃ (Fin q → Fin d) :=
    Equiv.arrowCongr (finCongr List.length_ofFn) (Equiv.refl _)
  have h1 : ∀ x : Fin q → Fin d,
      ((1 / 576 : ℝ) * ∑ iL : Fin edL.length → Fin d,
          ∏ v : Fin 4, cw F (incidentWords edL iL v
            ++ ((List.finRange q).filter fun t ↦ legL t == v).map x))
        * ((1 / 576 : ℝ) * ∑ iR : Fin edR.length → Fin d,
          ∏ v : Fin 4, cw F (incidentWords edR iR v
            ++ ((List.finRange q).filter fun t ↦ legR t == v).map x))
      = (1 / 331776 : ℝ) * ∑ iL : Fin edL.length → Fin d, ∑ iR : Fin edR.length → Fin d,
          (∏ v : Fin 4, cw F (incidentWords edL iL v
            ++ ((List.finRange q).filter fun t ↦ legL t == v).map x))
          * (∏ v : Fin 4, cw F (incidentWords edR iR v
            ++ ((List.finRange q).filter fun t ↦ legR t == v).map x)) := fun x ↦ by
    rw [show (1 / 331776 : ℝ) = (1 / 576 : ℝ) * (1 / 576 : ℝ) by norm_num,
      ← Finset.sum_mul_sum]; ring
  simp_rw [h1]
  rw [← Finset.mul_sum]
  congr 1
  rw [Finset.sum_comm]
  trans ∑ iL : Fin edL.length → Fin d, ∑ iR : Fin edR.length → Fin d, ∑ x : Fin q → Fin d,
      (∏ v : Fin 4, cw F (incidentWords edL iL v
        ++ ((List.finRange q).filter fun t ↦ legL t == v).map x))
      * (∏ v : Fin 4, cw F (incidentWords edR iR v
        ++ ((List.finRange q).filter fun t ↦ legR t == v).map x))
  · refine Finset.sum_congr rfl fun iL _ ↦ Finset.sum_comm
  · rw [← Fintype.sum_equiv eqL.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun jL _ ↦ ?_
    rw [← Fintype.sum_equiv eqR.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun jR _ ↦ ?_
    rw [← Fintype.sum_equiv eqQ.symm _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun x _ ↦ ?_
    rw [prod_fin8_eq_split]
    have hofQ : ∀ v : Fin 8,
        incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
          (eqQ.symm x) v
          = ((List.finRange q).filter fun t ↦
              castL8 (legL t) == v || castR8 (legR t) == v).map x := fun v ↦
      incidentWords_ofFn (fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
        (fun t ↦ castL8_ne_castR8 (legL t) (legR t)) x (hL := List.length_ofFn) v
    congr 1
    · refine Finset.prod_congr rfl fun u _ ↦ ?_
      change _ = cw F ((incidentWords (edL.map fun e ↦ (castL8 e.1, castL8 e.2))
            (jL ∘ Fin.cast (List.length_map _)) (castL8 u)
          ++ incidentWords (edR.map fun e ↦ (castR8 e.1, castR8 e.2))
            (jR ∘ Fin.cast (List.length_map _)) (castL8 u))
          ++ incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
            (eqQ.symm x) (castL8 u))
      rw [incidentWords_map_castL8, incidentWords_map_castR8, hofQ]
      have hlt : (castL8 u).1 < 4 := u.2
      have hge : ¬(4 ≤ (castL8 u).1) := by omega
      simp only [hlt, hge, ↓reduceDIte, List.append_nil]
      have hfilt : ((List.finRange q).filter fun t ↦
            castL8 (legL t) == castL8 u || castR8 (legR t) == castL8 u)
          = ((List.finRange q).filter fun t ↦ legL t == u) := by
        refine List.filter_congr fun t _ ↦ ?_
        have hne : (castR8 (legR t) == castL8 u) = false :=
          beq_false_of_ne (castL8_ne_castR8 u (legR t)).symm
        rw [hne, Bool.or_false]
        by_cases h : legL t = u
        · subst h; simp
        · have h' : castL8 (legL t) ≠ castL8 u := fun hc ↦ h (castL8_inj hc)
          simp [h, h']
      rw [hfilt]; rfl
    · refine Finset.prod_congr rfl fun u _ ↦ ?_
      change _ = cw F ((incidentWords (edL.map fun e ↦ (castL8 e.1, castL8 e.2))
            (jL ∘ Fin.cast (List.length_map _)) (castR8 u)
          ++ incidentWords (edR.map fun e ↦ (castR8 e.1, castR8 e.2))
            (jR ∘ Fin.cast (List.length_map _)) (castR8 u))
          ++ incidentWords (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t)))
            (eqQ.symm x) (castR8 u))
      rw [incidentWords_map_castL8, incidentWords_map_castR8, hofQ]
      have hlt : ¬((castR8 u).1 < 4) := by dsimp [castR8]; omega
      have hge : 4 ≤ (castR8 u).1 := by dsimp [castR8]; omega
      simp only [hlt, hge, ↓reduceDIte, List.nil_append]
      have hfilt : ((List.finRange q).filter fun t ↦
            castL8 (legL t) == castR8 u || castR8 (legR t) == castR8 u)
          = ((List.finRange q).filter fun t ↦ legR t == u) := by
        refine List.filter_congr fun t _ ↦ ?_
        have hne : (castL8 (legL t) == castR8 u) = false :=
          beq_false_of_ne (castL8_ne_castR8 (legL t) u)
        rw [hne, Bool.false_or]
        by_cases h : legR t = u
        · subst h; simp
        · have h' : castR8 (legR t) ≠ castR8 u := fun hc ↦ h (castR8_inj hc)
          simp [h, h']
      rw [hfilt]
      have hsub : (⟨(castR8 u).1 - 4, by omega⟩ : Fin 4) = u := by ext; dsimp [castR8]; omega
      rw [hsub]

/-- Balanced binary tree of depth `k` holding `2^k` coefficients for `O(k)` kernel updates. -/
inductive VecTree (α : Type) : ℕ → Type
  | leaf (v : α) : VecTree α 0
  | node {k : ℕ} (l r : VecTree α k) : VecTree α (k + 1)
  deriving DecidableEq

def VecTree.zero : (k : ℕ) → VecTree ℚ k
  | 0 => .leaf 0
  | k + 1 => .node (VecTree.zero k) (VecTree.zero k)

def VecTree.addAt : ∀ {k : ℕ}, VecTree ℚ k → ℕ → ℚ → VecTree ℚ k
  | 0, .leaf v, _, w => .leaf (v + w)
  | _ + 1, .node l r, i, w =>
    if i % 2 == 0 then .node (l.addAt (i / 2) w) r else .node l (r.addAt (i / 2) w)

def VecTree.eval : ∀ {k : ℕ}, (ℕ → ℝ) → VecTree ℚ k → ℝ
  | 0, g, .leaf v => (v : ℝ) * g 0
  | _ + 1, g, .node l r => l.eval (fun j ↦ g (2 * j)) + r.eval (fun j ↦ g (2 * j + 1))

lemma VecTree.eval_zero : ∀ (k : ℕ) (g : ℕ → ℝ), (VecTree.zero k).eval g = 0
  | 0, g => by simp [VecTree.zero, VecTree.eval]
  | k + 1, g => by simp [VecTree.zero, VecTree.eval, VecTree.eval_zero k]

lemma VecTree.eval_addAt : ∀ {k : ℕ} (g : ℕ → ℝ) (t : VecTree ℚ k) (i : ℕ),
    i < 2 ^ k → ∀ (w : ℚ), (t.addAt i w).eval g = t.eval g + (w : ℝ) * g i
  | 0, g, .leaf v, i, hi, w => by
    have hi0 : i = 0 := by omega
    subst hi0
    simp only [VecTree.addAt, VecTree.eval, Rat.cast_add]; ring
  | k + 1, g, .node l r, i, hi, w => by
    simp only [VecTree.addAt]
    by_cases hev : i % 2 = 0
    · have hbeq : (i % 2 == 0) = true := beq_iff_eq.2 hev
      rw [hbeq]; simp only [↓reduceIte, VecTree.eval]
      have hdiv : i / 2 < 2 ^ k := by rw [pow_succ] at hi; omega
      rw [VecTree.eval_addAt (fun j ↦ g (2 * j)) l (i / 2) hdiv w]
      have hi_eq : 2 * (i / 2) = i := by omega
      rw [hi_eq]; ring
    · have hbeq : (i % 2 == 0) = false := beq_false_of_ne hev
      rw [hbeq]; simp only [Bool.false_eq_true, ↓reduceIte, VecTree.eval]
      have hdiv : i / 2 < 2 ^ k := by rw [pow_succ] at hi; omega
      rw [VecTree.eval_addAt (fun j ↦ g (2 * j + 1)) r (i / 2) hdiv w]
      have hi_eq : 2 * (i / 2) + 1 = i := by omega
      rw [hi_eq]; ring

private lemma polyJ4c_eq_gval8 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
      + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
      + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2
      = (11249 / 5 : ℝ) * gval8 F (disj44 e4H3 e4H3)
        + (10 / 3 : ℝ) * gval8 F (disj44 e4H3 e4H2)
        + (302914 / 15 : ℝ) * gval8 F (disj44 e4H3 e4H1)
        + (734 / 9 : ℝ) * gval8 F (disj44 e4H2 e4H2)
        + (2750 / 9 : ℝ) * gval8 F (disj44 e4H2 e4H1)
        + (19777 / 45 : ℝ) * gval8 F (disj44 e4H1 e4H1) := by
  dsimp only
  rw [hF.a1_add_two_a2_sub_a3_eq_invH2, hF.a1Param_eq_invH3,
    hF.a2Param_eq_invH2_invH1, hF.a3Param_eq_invH3_invH1,
    gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44,
    gsum_e4H3, gsum_e4H2, gsum_e4H1]
  ring

private lemma halfGraphVal_comp_perm {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (intEd : List (Fin 4 × Fin 4)) (leg : Fin q → Fin 4) (σ : Equiv.Perm (Fin q))
    (x : Fin q → Fin d) :
    halfGraphVal F intEd leg (x ∘ σ) = halfGraphVal F intEd (leg ∘ σ.symm) x := by
  unfold halfGraphVal
  congr 1
  refine Finset.sum_congr rfl fun idx _ ↦ Finset.prod_congr rfl fun v _ ↦ ?_
  refine cw_perm F (List.Perm.append_left _ ?_)
  have hmap : (((List.finRange q).filter fun t ↦ leg t == v).map (x ∘ σ))
      = (((List.finRange q).filter fun t ↦ leg t == v).map σ).map x := by
    rw [List.map_map]
  rw [hmap]
  refine List.Perm.map x ?_
  have hnd1 : (((List.finRange q).filter fun t ↦ leg t == v).map σ).Nodup :=
    ((List.nodup_finRange q).filter _).map σ.injective
  have hnd2 : ((List.finRange q).filter fun t ↦ (leg ∘ σ.symm) t == v).Nodup :=
    (List.nodup_finRange q).filter _
  rw [List.perm_ext_iff_of_nodup hnd1 hnd2]
  intro t
  simp only [List.mem_map, List.mem_filter, List.mem_finRange, true_and, beq_iff_eq,
    Function.comp_apply]
  constructor
  · rintro ⟨s, hs, rfl⟩; simpa using hs
  · intro ht; exact ⟨σ.symm t, ht, σ.apply_symm_apply t⟩

private lemma sum_projG_sq_eq {d q : ℕ} (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H]
    (χ : H →* ℝ) (hχ : ∀ g : H, χ g * χ g = 1) (f : (Fin q → Fin d) → ℝ) :
    ∑ x : Fin q → Fin d, (∑ g : H, χ g * f (x ∘ (g : Equiv.Perm (Fin q)))) ^ 2
      = (Fintype.card H : ℝ) * ∑ h : H, χ h * ∑ x : Fin q → Fin d,
          f x * f (x ∘ (h : Equiv.Perm (Fin q))) := by
  have hχ_inv : ∀ g : H, χ g⁻¹ = χ g := fun g ↦ by
    have h1 : χ g⁻¹ * χ g = 1 := by rw [← map_mul, inv_mul_cancel, map_one]
    have h2 : χ g * χ g = 1 := hχ g
    have hne : χ g ≠ 0 := fun hz ↦ by rw [hz, zero_mul] at h2; norm_num at h2
    exact mul_right_cancel₀ hne (h1.trans h2.symm)
  have hsq : ∀ x : Fin q → Fin d,
      (∑ g : H, χ g * f (x ∘ (g : Equiv.Perm (Fin q)))) ^ 2
        = ∑ g1 : H, ∑ g2 : H, (χ g1 * χ g2)
            * (f (x ∘ (g1 : Equiv.Perm (Fin q))) * f (x ∘ (g2 : Equiv.Perm (Fin q)))) := fun x ↦ by
    rw [sq, Finset.sum_mul_sum]
    refine Finset.sum_congr rfl fun g1 _ ↦ Finset.sum_congr rfl fun g2 _ ↦ by ring
  simp_rw [hsq]
  rw [Finset.sum_comm]
  have hswap : ∀ g1 : H,
      (∑ x : Fin q → Fin d, ∑ g2 : H, (χ g1 * χ g2)
        * (f (x ∘ (g1 : Equiv.Perm (Fin q))) * f (x ∘ (g2 : Equiv.Perm (Fin q)))))
      = ∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ (h : Equiv.Perm (Fin q))) := fun g1 ↦ by
    rw [Finset.sum_comm]
    refine Fintype.sum_equiv (Equiv.mulLeft g1).symm _ _ fun g2 ↦ ?_
    rw [← Finset.mul_sum]
    have hχeq : χ g1 * χ g2 = χ ((Equiv.mulLeft g1).symm g2) := by
      simp only [Equiv.mulLeft_symm_apply, map_mul, hχ_inv]
    rw [hχeq]
    congr 1
    let eX : (Fin q → Fin d) ≃ (Fin q → Fin d) :=
      Equiv.arrowCongr (g1 : Equiv.Perm (Fin q)).symm (Equiv.refl _)
    refine Fintype.sum_equiv eX _ _ fun x ↦ ?_
    have he1 : x ∘ (g1 : Equiv.Perm (Fin q)) = eX x := rfl
    have he2 : x ∘ (g2 : Equiv.Perm (Fin q))
        = (eX x) ∘ (((Equiv.mulLeft g1).symm g2 : H) : Equiv.Perm (Fin q)) := by
      funext t
      change x (g2.1 t) = x (g1.1 (g1.1.symm (g2.1 t)))
      rw [Equiv.apply_symm_apply]
    rw [he1, he2]
  simp_rw [hswap, Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

private lemma sum_projG_sq_nonneg {d q : ℕ} (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H]
    (χ : H →* ℝ) (hχ : ∀ g : H, χ g * χ g = 1) (f : (Fin q → Fin d) → ℝ) :
    0 ≤ ∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ (h : Equiv.Perm (Fin q))) := by
  have hnn : 0 ≤ ∑ x : Fin q → Fin d, (∑ g : H, χ g * f (x ∘ (g : Equiv.Perm (Fin q)))) ^ 2 :=
    Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  rw [sum_projG_sq_eq H χ hχ f] at hnn
  have hpos : (0 : ℝ) < (Fintype.card H : ℝ) := by
    exact_mod_cast Fintype.card_pos (α := H)
  nlinarith

/-! #### Balanced `KeyTree8` oracle and Young-subgroup × outer-character orbit averaging -/

private inductive KeyTree8 where
  | leaf
  | node (k : ℕ) (idx : ℕ) (p : Perm8) (l r : KeyTree8)

private def buildKeyTree8 : ℕ → List (ℕ × ℕ × Perm8) → KeyTree8
  | 0, _ => .leaf
  | _ + 1, [] => .leaf
  | fuel + 1, xs =>
    let mid := xs.length / 2
    match xs.drop mid with
    | [] => .leaf
    | (k, idx, p) :: rs =>
      .node k idx p (buildKeyTree8 fuel (xs.take mid)) (buildKeyTree8 fuel rs)

private def lookupTree8 : KeyTree8 → ℕ → ℕ × Perm8
  | .leaf, _ => (0, (0, 1, 2, 3, 4, 5, 6, 7))
  | .node k idx p l r, q =>
    if q < k then lookupTree8 l q
    else if k < q then lookupTree8 r q
    else (idx, p)

private def checkAddGraph8 (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (acc : VecTree ℚ 8) (w : ℚ) (es : List (Fin 8 × Fin 8)) : Option (VecTree ℚ 8) :=
  if w == 0 then some acc
  else
    let (idx, p) := lookupTree8 tree (graphKey8 es)
    if decide (idx < M) && decide (es.length == 16) && es.all (fun e ↦ e.1 != e.2) &&
       isInjPerm8 p &&
       decide (graphKey8 (es.map fun e ↦ (applyPerm8 p e.1, applyPerm8 p e.2)) == canonKey idx)
    then some (acc.addAt idx w)
    else none

private lemma checkAddGraph8_sound {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hM : M ≤ 256)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (acc res : VecTree ℚ 8) (w : ℚ) (es : List (Fin 8 × Fin 8))
    (hok : checkAddGraph8 tree canonKey M acc w es = some res) :
    res.eval (fun i ↦ gval8 F (canonGraph i))
      = acc.eval (fun i ↦ gval8 F (canonGraph i)) + (w : ℝ) * gval8 F es := by
  unfold checkAddGraph8 at hok
  split_ifs at hok with hw
  · simp only [beq_iff_eq] at hw
    simp only [Option.some.injEq] at hok
    subst hok; subst hw; simp
  · set lp := lookupTree8 tree (graphKey8 es)
    rcases lp with ⟨idx, p⟩
    dsimp only at hok
    split_ifs at hok with hcond
    · simp only [Option.some.injEq] at hok
      subst hok
      simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true,
        bne_iff_ne] at hcond
      obtain ⟨⟨⟨⟨hidx, hlen⟩, hloop⟩, hinj⟩, hkey⟩ := hcond
      rw [hck idx hidx] at hkey
      have hge := gval8_eq_of_relabelKey F (es := es) (es' := canonGraph idx)
        (π := applyPerm8 p) (by omega) (hclen idx hidx) hloop
        (hcloop idx hidx) (inj_of_isInjPerm8 hinj) hkey
      rw [VecTree.eval_addAt (fun i ↦ gval8 F (canonGraph i)) acc idx (by omega) w, hge]

private def youngSubgroup {q : ℕ} (blockOf : Fin q → ℕ) : Subgroup (Equiv.Perm (Fin q)) where
  carrier := {σ | ∀ t, blockOf (σ t) = blockOf t}
  mul_mem' {σ τ} hσ hτ t := (hσ (τ t)).trans (hτ t)
  one_mem' _ := rfl
  inv_mem' {σ} hσ t := by
    have := hσ (σ.symm t)
    simpa [Equiv.apply_symm_apply] using this.symm

def sameHist {q : ℕ} (blockOf : Fin q → ℕ) (u v : Fin q → Fin 4) : Bool :=
  (List.finRange q).all fun b ↦
    (List.finRange 4).all fun c ↦
      ((List.finRange q).countP fun t ↦ blockOf t == blockOf b && u t == c) ==
      ((List.finRange q).countP fun t ↦ blockOf t == blockOf b && v t == c)

private lemma countP_finRange_eq_card {q : ℕ} (p : Fin q → Bool) :
    (List.finRange q).countP p = (Finset.univ.filter fun t : Fin q ↦ p t = true).card := by
  rw [List.countP_eq_length_filter]
  have hnd : ((List.finRange q).filter p).Nodup := (List.nodup_finRange q).filter p
  rw [← List.toFinset_card_of_nodup hnd]
  congr 1
  ext t
  simp

private lemma exists_young_of_sameHist {q : ℕ} (blockOf : Fin q → ℕ) (u v : Fin q → Fin 4)
    (h : sameHist blockOf u v = true) :
    ∃ τ : youngSubgroup blockOf, u ∘ τ.1 = v := by
  classical
  unfold sameHist at h
  simp only [List.all_eq_true, beq_iff_eq] at h
  have hcard : ∀ (bk : ℕ) (c : Fin 4),
      (Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ v t = c).card
        = (Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ u t = c).card := fun bk c ↦ by
    by_cases hex : ∃ b : Fin q, blockOf b = bk
    · rcases hex with ⟨b, rfl⟩
      have hb := h b (List.mem_finRange b) c (List.mem_finRange c)
      rw [countP_finRange_eq_card, countP_finRange_eq_card] at hb
      simpa [Bool.and_eq_true, beq_iff_eq] using hb.symm
    · have he1 : (Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ v t = c) = ∅ := by
        ext t; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
          iff_false, not_and]
        intro hbt _; exact hex ⟨t, hbt⟩
      have he2 : (Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ u t = c) = ∅ := by
        ext t; simp only [Finset.mem_filter, Finset.mem_univ, true_and, Finset.notMem_empty,
          iff_false, not_and]
        intro hbt _; exact hex ⟨t, hbt⟩
      rw [he1, he2]
  let sv (bk : ℕ) (c : Fin 4) := Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ v t = c
  let su (bk : ℕ) (c : Fin 4) := Finset.univ.filter fun t : Fin q ↦ blockOf t = bk ∧ u t = c
  let e (bk : ℕ) (c : Fin 4) : (sv bk c) ≃ (su bk c) :=
    Fintype.equivOfCardEq (by simp only [Fintype.card_coe]; exact hcard bk c)
  let fwd (t : Fin q) : Fin q :=
    (e (blockOf t) (v t) ⟨t, by simp [sv]⟩).1
  let bwd (t : Fin q) : Fin q :=
    ((e (blockOf t) (u t)).symm ⟨t, by simp [su]⟩).1
  have hfwd_mem : ∀ t : Fin q, blockOf (fwd t) = blockOf t ∧ u (fwd t) = v t := fun t ↦
    (Finset.mem_filter.1 (e (blockOf t) (v t) ⟨t, by simp [sv]⟩).2).2
  have hbwd_mem : ∀ t : Fin q, blockOf (bwd t) = blockOf t ∧ v (bwd t) = u t := fun t ↦
    (Finset.mem_filter.1 ((e (blockOf t) (u t)).symm ⟨t, by simp [su]⟩).2).2
  let σ : Equiv.Perm (Fin q) :=
    { toFun := fwd
      invFun := bwd
      left_inv := fun t ↦ by
        obtain ⟨hb, hu⟩ := hfwd_mem t
        dsimp only [bwd]
        have hstep : ∀ (bk : ℕ) (c : Fin 4) (h1 : bk = blockOf t) (h2 : c = v t)
            (x : su bk c),
            x.1 = (e (blockOf t) (v t) ⟨t, by simp [sv]⟩).1 →
            ((e bk c).symm x).1 = t := by
          rintro _ _ rfl rfl x hx
          have hx' : x = e (blockOf t) (v t) ⟨t, by simp [sv]⟩ := Subtype.ext hx
          rw [hx', Equiv.symm_apply_apply]
        exact hstep _ _ hb hu _ rfl
      right_inv := fun t ↦ by
        obtain ⟨hb, hv⟩ := hbwd_mem t
        dsimp only [fwd]
        have hstep : ∀ (bk : ℕ) (c : Fin 4) (h1 : bk = blockOf t) (h2 : c = u t)
            (x : sv bk c),
            x.1 = ((e (blockOf t) (u t)).symm ⟨t, by simp [su]⟩).1 →
            (e bk c x).1 = t := by
          rintro _ _ rfl rfl x hx
          have hx' : x = (e (blockOf t) (u t)).symm ⟨t, by simp [su]⟩ := Subtype.ext hx
          rw [hx', Equiv.apply_symm_apply]
        exact hstep _ _ hb hv _ rfl }
  refine ⟨⟨σ, fun t ↦ (hfwd_mem t).1⟩, ?_⟩
  funext t; exact (hfwd_mem t).2

def ginCard {q : ℕ} (blockOf : Fin q → ℕ) : ℕ :=
  let bks := ((List.finRange q).map blockOf).dedup
  bks.foldl (fun acc bk ↦ acc * ((List.finRange q).countP fun t ↦ blockOf t == bk).factorial) 1

def stabCard {q : ℕ} (blockOf : Fin q → ℕ) (u : Fin q → Fin 4) : ℕ :=
  let bks := ((List.finRange q).map blockOf).dedup
  bks.foldl (fun acc bk ↦
    acc * (List.finRange 4).foldl (fun a2 c ↦
      a2 * ((List.finRange q).countP fun t ↦ blockOf t == bk && u t == c).factorial) 1) 1

private lemma foldl_mul_eq_prod {α : Type*} (f : α → ℕ) :
    ∀ (L : List α) (a : ℕ), L.foldl (fun acc x ↦ acc * f x) a = a * (L.map f).prod
  | [], a => by simp
  | x :: L, a => by
    simp only [List.foldl_cons, List.map_cons, List.prod_cons, foldl_mul_eq_prod f L]
    ring

private lemma youngSubgroup_card_eq {q : ℕ} (blockOf : Fin q → ℕ)
    [Fintype (youngSubgroup blockOf)] :
    Fintype.card (youngSubgroup blockOf) = ginCard blockOf := by
  classical
  let bks : Finset ℕ := Finset.univ.image blockOf
  let fiberB (bk : bks) := {t : Fin q // blockOf t = bk.1}
  let e : youngSubgroup blockOf ≃ ∀ bk : bks, Equiv.Perm (fiberB bk) :=
    { toFun := fun τ bk ↦
        { toFun := fun x ↦ ⟨τ.1 x.1, by rw [τ.2, x.2]⟩
          invFun := fun x ↦ ⟨τ.1.symm x.1, by
            have := τ.2 (τ.1.symm x.1)
            simpa [Equiv.apply_symm_apply, x.2] using this.symm⟩
          left_inv := fun x ↦ Subtype.ext (τ.1.symm_apply_apply x.1)
          right_inv := fun x ↦ Subtype.ext (τ.1.apply_symm_apply x.1) }
      invFun := fun f ↦
        ⟨{ toFun := fun t ↦ (f ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩
              ⟨t, rfl⟩).1
           invFun := fun t ↦ ((f ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩).symm
              ⟨t, rfl⟩).1
           left_inv := fun t ↦ by
             set bk : bks := ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩
             have hm : blockOf (f bk ⟨t, rfl⟩).1 = bk.1 := (f bk ⟨t, rfl⟩).2
             have hstep : ∀ (bk' : bks) (hbk : bk' = bk) (x : fiberB bk'),
                 x.1 = (f bk ⟨t, rfl⟩).1 → ((f bk').symm x).1 = t := by
               rintro _ rfl x hx
               have hx' : x = f bk ⟨t, rfl⟩ := Subtype.ext hx
               rw [hx', Equiv.symm_apply_apply]
             exact hstep _ (Subtype.ext hm) _ rfl
           right_inv := fun t ↦ by
             set bk : bks := ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩
             have hm : blockOf ((f bk).symm ⟨t, rfl⟩).1 = bk.1 := ((f bk).symm ⟨t, rfl⟩).2
             have hstep : ∀ (bk' : bks) (hbk : bk' = bk) (x : fiberB bk'),
                 x.1 = ((f bk).symm ⟨t, rfl⟩).1 → (f bk' x).1 = t := by
               rintro _ rfl x hx
               have hx' : x = (f bk).symm ⟨t, rfl⟩ := Subtype.ext hx
               rw [hx', Equiv.apply_symm_apply]
             exact hstep _ (Subtype.ext hm) _ rfl },
         fun t ↦ (f ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩ ⟨t, rfl⟩).2⟩
      left_inv := fun τ ↦ Subtype.ext (Equiv.ext fun _ ↦ rfl)
      right_inv := fun f ↦ by
        funext bk; exact Equiv.ext fun ⟨t, ht⟩ ↦ Subtype.ext <| by
          dsimp
          have hstep : ∀ (bk' : bks) (hbk : bk' = bk) (x : fiberB bk'),
              x.1 = t → (f bk' x).1 = (f bk ⟨t, ht⟩).1 := by
            rintro _ rfl x hx
            have hx' : x = ⟨t, ht⟩ := Subtype.ext hx
            rw [hx']
          exact hstep ⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩
            (Subtype.ext ht) ⟨t, rfl⟩ rfl }
  rw [Fintype.card_congr e, Fintype.card_pi]
  simp_rw [Fintype.card_perm]
  unfold ginCard
  rw [foldl_mul_eq_prod, one_mul]
  have hnd : (((List.finRange q).map blockOf).dedup).Nodup := List.nodup_dedup _
  have hto : (((List.finRange q).map blockOf).dedup).toFinset = bks := by
    ext bk; simp [bks]
  rw [← List.prod_toFinset _ hnd, hto]
  rw [← Finset.prod_attach bks]
  refine Finset.prod_congr rfl fun bk _ ↦ ?_
  rw [countP_finRange_eq_card]
  congr 1
  rw [Fintype.card_subtype]
  exact congrArg Finset.card (by ext t; simp)

private lemma stab_card_eq {q : ℕ} (blockOf : Fin q → ℕ) (u : Fin q → Fin 4)
    [Fintype {τ : youngSubgroup blockOf // u ∘ τ.1 = u}] :
    Fintype.card {τ : youngSubgroup blockOf // u ∘ τ.1 = u} = stabCard blockOf u := by
  classical
  let bks : Finset ℕ := Finset.univ.image blockOf
  let fiberBC (p : bks × Fin 4) := {t : Fin q // blockOf t = p.1.1 ∧ u t = p.2}
  let e : {τ : youngSubgroup blockOf // u ∘ τ.1 = u}
      ≃ ∀ p : bks × Fin 4, Equiv.Perm (fiberBC p) :=
    { toFun := fun τ p ↦
        { toFun := fun x ↦ ⟨τ.1.1 x.1, ⟨by rw [τ.1.2, x.2.1],
            by have := congrFun τ.2 x.1; simpa [x.2.2] using this⟩⟩
          invFun := fun x ↦ ⟨τ.1.1.symm x.1,
            ⟨by have := τ.1.2 (τ.1.1.symm x.1)
                simpa [Equiv.apply_symm_apply, x.2.1] using this.symm,
             by have := congrFun τ.2 (τ.1.1.symm x.1)
                simpa [Equiv.apply_symm_apply, x.2.2] using this.symm⟩⟩
          left_inv := fun x ↦ Subtype.ext (τ.1.1.symm_apply_apply x.1)
          right_inv := fun x ↦ Subtype.ext (τ.1.1.apply_symm_apply x.1) }
      invFun := fun f ↦
        let mkP (t : Fin q) : bks × Fin 4 :=
          (⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩, u t)
        ⟨⟨{ toFun := fun t ↦ (f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩).1
            invFun := fun t ↦ ((f (mkP t)).symm ⟨t, ⟨rfl, rfl⟩⟩).1
            left_inv := fun t ↦ by
              have hm := (f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩).2
              have hstep : ∀ (p' : bks × Fin 4) (hp : p' = mkP t) (x : fiberBC p'),
                  x.1 = (f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩).1 → ((f p').symm x).1 = t := by
                rintro _ rfl x hx
                have hx' : x = f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩ := Subtype.ext hx
                rw [hx', Equiv.symm_apply_apply]
              exact hstep _ (Prod.ext (Subtype.ext hm.1) hm.2) _ rfl
            right_inv := fun t ↦ by
              have hm := ((f (mkP t)).symm ⟨t, ⟨rfl, rfl⟩⟩).2
              have hstep : ∀ (p' : bks × Fin 4) (hp : p' = mkP t) (x : fiberBC p'),
                  x.1 = ((f (mkP t)).symm ⟨t, ⟨rfl, rfl⟩⟩).1 → (f p' x).1 = t := by
                rintro _ rfl x hx
                have hx' : x = (f (mkP t)).symm ⟨t, ⟨rfl, rfl⟩⟩ := Subtype.ext hx
                rw [hx', Equiv.apply_symm_apply]
              exact hstep _ (Prod.ext (Subtype.ext hm.1) hm.2) _ rfl },
          fun t ↦ (f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩).2.1⟩,
         funext fun t ↦ (f (mkP t) ⟨t, ⟨rfl, rfl⟩⟩).2.2⟩
      left_inv := fun τ ↦ Subtype.ext (Subtype.ext (Equiv.ext fun _ ↦ rfl))
      right_inv := fun f ↦ by
        funext p; exact Equiv.ext fun ⟨t, ht1, ht2⟩ ↦ Subtype.ext <| by
          dsimp
          have hstep : ∀ (p' : bks × Fin 4) (hp : p' = p) (x : fiberBC p'),
              x.1 = t → (f p' x).1 = (f p ⟨t, ⟨ht1, ht2⟩⟩).1 := by
            rintro _ rfl x hx
            have hx' : x = ⟨t, ⟨ht1, ht2⟩⟩ := Subtype.ext hx
            rw [hx']
          exact hstep (⟨blockOf t, Finset.mem_image_of_mem _ (Finset.mem_univ t)⟩, u t)
            (Prod.ext (Subtype.ext ht1) ht2) ⟨t, ⟨rfl, rfl⟩⟩ rfl }
  rw [Fintype.card_congr e, Fintype.card_pi]
  simp_rw [Fintype.card_perm]
  rw [Fintype.prod_prod_type]
  unfold stabCard
  rw [foldl_mul_eq_prod, one_mul]
  have hnd : (((List.finRange q).map blockOf).dedup).Nodup := List.nodup_dedup _
  have hto : (((List.finRange q).map blockOf).dedup).toFinset = bks := by
    ext bk; simp [bks]
  rw [← List.prod_toFinset _ hnd, hto, ← Finset.prod_attach bks]
  refine Finset.prod_congr rfl fun bk _ ↦ ?_
  rw [foldl_mul_eq_prod, one_mul]
  rw [← List.prod_toFinset _ (List.nodup_finRange 4)]
  have hfr : (List.finRange 4).toFinset = (Finset.univ : Finset (Fin 4)) := by
    ext c; simp
  rw [hfr]
  refine Finset.prod_congr rfl fun c _ ↦ ?_
  rw [countP_finRange_eq_card]
  congr 1
  rw [Fintype.card_subtype]
  exact congrArg Finset.card (by ext t; simp [Bool.and_eq_true, beq_iff_eq])

private lemma young_avg_eq_orbit_avg {q : ℕ} (blockOf : Fin q → ℕ)
    [Fintype (youngSubgroup blockOf)] (u : Fin q → Fin 4) (orb : List (Fin q → Fin 4))
    (hnd : orb.Nodup)
    (hsame : ∀ v ∈ orb, sameHist blockOf u v = true)
    (hcard : orb.length * stabCard blockOf u = ginCard blockOf)
    (g : (Fin q → Fin 4) → ℝ) :
    (1 / (Fintype.card (youngSubgroup blockOf) : ℝ))
      * ∑ τ : youngSubgroup blockOf, g (u ∘ τ.1)
      = (1 / (orb.length : ℝ)) * (orb.map g).sum := by
  classical
  let fiberU : Finset (Fin q → Fin 4) := Finset.univ.filter fun v ↦ sameHist blockOf u v = true
  have hmem_fib : ∀ τ : youngSubgroup blockOf, u ∘ τ.1 ∈ fiberU := fun τ ↦ by
    simp only [fiberU, Finset.mem_filter, Finset.mem_univ, true_and, sameHist,
      List.all_eq_true, beq_iff_eq]
    intro b _ c _
    rw [countP_finRange_eq_card, countP_finRange_eq_card]
    refine Finset.card_bij (fun t _ ↦ τ.1.symm t) ?_ ?_ ?_
    · intro t ht
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, Bool.and_eq_true, beq_iff_eq,
        Function.comp_apply] at ht ⊢
      have hbt := τ.2 (τ.1.symm t)
      simp only [Equiv.apply_symm_apply] at hbt
      exact ⟨by rw [← hbt, ht.1], by simpa using ht.2⟩
    · intro t1 _ t2 _ h; exact τ.1.symm.injective h
    · intro t ht
      simp only [Finset.mem_filter, Finset.mem_univ, true_and, Bool.and_eq_true, beq_iff_eq,
        Function.comp_apply] at ht ⊢
      refine ⟨τ.1 t, ⟨by rw [τ.2, ht.1], ht.2⟩, τ.1.symm_apply_apply t⟩
  have hfib_card : ∀ v ∈ fiberU,
      (Finset.univ.filter fun τ : youngSubgroup blockOf ↦ u ∘ τ.1 = v).card
        = stabCard blockOf u := fun v hv ↦ by
    simp only [fiberU, Finset.mem_filter, Finset.mem_univ, true_and] at hv
    obtain ⟨τ₀, hτ₀⟩ := exists_young_of_sameHist blockOf u v hv
    rw [← stab_card_eq blockOf u]
    rw [Fintype.card_subtype]
    refine Finset.card_bij (fun τ _ ↦ τ * τ₀⁻¹) ?_ ?_ ?_
    · intro τ hτ
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hτ ⊢
      funext t
      have h1 := congrFun hτ (τ₀.1.symm t)
      have h2 := congrFun hτ₀ (τ₀.1.symm t)
      simp only [Function.comp_apply, Equiv.apply_symm_apply] at h1 h2
      change u (τ.1 (τ₀.1.symm t)) = u t
      rw [h1, ← h2]
    · intro τ1 _ τ2 _ h; exact mul_right_cancel h
    · intro τ hτ
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hτ ⊢
      refine ⟨τ * τ₀, ?_, by simp⟩
      funext t
      change u (τ.1 (τ₀.1 t)) = v t
      have h1 := congrFun hτ (τ₀.1 t)
      have h2 := congrFun hτ₀ t
      simp only [Function.comp_apply] at h1 h2
      rw [h1, h2]
  have hsub : orb.toFinset ⊆ fiberU := by
    intro v hv
    rw [List.mem_toFinset] at hv
    simp [fiberU, hsame v hv]
  have hfib_tot : fiberU.card * stabCard blockOf u = ginCard blockOf := by
    rw [← youngSubgroup_card_eq blockOf]
    have hsum1 : ∑ v ∈ fiberU,
        (Finset.univ.filter fun τ : youngSubgroup blockOf ↦ u ∘ τ.1 = v).card
        = Fintype.card (youngSubgroup blockOf) := by
      rw [← Finset.card_biUnion]
      · congr 1; ext τ; simp [hmem_fib τ]
      · intro v1 _ v2 _ hne
        change Disjoint _ _
        rw [Finset.disjoint_left]
        intro τ h1 h2
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at h1 h2
        exact hne (h1.symm.trans h2)
    rw [Finset.sum_congr rfl hfib_card, Finset.sum_const, smul_eq_mul] at hsum1
    exact hsum1
  have hstab_pos : 0 < stabCard blockOf u := by
    rw [← stab_card_eq blockOf u]
    exact Fintype.card_pos_iff.2 ⟨⟨1, rfl⟩⟩
  have hlen_eq : orb.toFinset.card = fiberU.card := by
    rw [List.toFinset_card_of_nodup hnd]
    exact Nat.eq_of_mul_eq_mul_right hstab_pos (hcard.trans hfib_tot.symm)
  have horb_eq : orb.toFinset = fiberU := Finset.eq_of_subset_of_card_le hsub hlen_eq.ge
  have hsum_g : (∑ τ : youngSubgroup blockOf, g (u ∘ τ.1))
      = (stabCard blockOf u : ℝ) * ∑ v ∈ fiberU, g v := by
    rw [Finset.mul_sum]
    have hpart := Finset.sum_fiberwise_of_maps_to
      (s := (Finset.univ : Finset (youngSubgroup blockOf)))
      (t := fiberU) (g := fun τ : youngSubgroup blockOf ↦ u ∘ τ.1) (fun τ _ ↦ hmem_fib τ)
      (fun τ ↦ g (u ∘ τ.1))
    rw [← hpart]
    refine Finset.sum_congr rfl fun v hv ↦ ?_
    have hconst : ∑ τ ∈ Finset.univ.filter (fun τ : youngSubgroup blockOf ↦ u ∘ τ.1 = v),
        g (u ∘ τ.1)
        = ∑ _τ ∈ Finset.univ.filter (fun τ : youngSubgroup blockOf ↦ u ∘ τ.1 = v), g v :=
      Finset.sum_congr rfl fun τ hτ ↦ by
        simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hτ
        rw [hτ]
    rw [hconst, Finset.sum_const, hfib_card v hv, nsmul_eq_mul]
  rw [hsum_g, youngSubgroup_card_eq blockOf, ← hcard, ← horb_eq, List.sum_toFinset _ hnd]
  have hstabR : (stabCard blockOf u : ℝ) ≠ 0 := by exact_mod_cast hstab_pos.ne'
  push_cast
  field_simp [hstabR]

/-! #### Outer-group × Young-subgroup character Gram-SOS block engine -/

def VecTree.add : ∀ {k : ℕ}, VecTree ℚ k → VecTree ℚ k → VecTree ℚ k
  | 0, .leaf a, .leaf b => .leaf (a + b)
  | _ + 1, .node l1 r1, .node l2 r2 => .node (l1.add l2) (r1.add r2)

lemma VecTree.eval_add : ∀ {k : ℕ} (g : ℕ → ℝ) (t1 t2 : VecTree ℚ k),
    (t1.add t2).eval g = t1.eval g + t2.eval g
  | 0, g, .leaf a, .leaf b => by simp only [VecTree.add, VecTree.eval, Rat.cast_add]; ring
  | _ + 1, g, .node l1 r1, .node l2 r2 => by
    simp only [VecTree.add, VecTree.eval, VecTree.eval_add]; ring

def applyPermList {q : ℕ} (p : List (Fin q)) (t : Fin q) : Fin q :=
  p.getD t.1 t

private lemma applyPermList_inj {q : ℕ} (p : List (Fin q))
    (hlen : p.length = q) (hnd : p.Nodup) :
    Function.Injective (applyPermList p) := by
  intro i j hij
  have hi : i.1 < p.length := by omega
  have hj : j.1 < p.length := by omega
  simp only [applyPermList, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi,
    List.getElem?_eq_getElem hj, Option.getD_some] at hij
  exact Fin.ext ((List.Nodup.getElem_inj_iff hnd).1 hij)

private noncomputable def permOfList {q : ℕ} (p : List (Fin q))
    (hlen : p.length = q) (hnd : p.Nodup) : Equiv.Perm (Fin q) :=
  Equiv.ofBijective (applyPermList p)
    (Finite.injective_iff_bijective.1 (applyPermList_inj p hlen hnd))

def isValidOuter {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) : Bool :=
  decide (0 < outer.length) &&
  outer.all (fun ps ↦
    (ps.2 == 1 || ps.2 == -1) &&
    decide (ps.1.length == q) &&
    decide ps.1.Nodup &&
    (List.finRange q).all fun t1 ↦
      (List.finRange q).all fun t2 ↦
        (blockOf t1 == blockOf t2) ==
        (blockOf (applyPermList ps.1 t1) == blockOf (applyPermList ps.1 t2))) &&
  outer.any (fun ps ↦
    (List.finRange q).all (fun t ↦ applyPermList ps.1 t == t) && ps.2 == 1) &&
  outer.all (fun ps1 ↦
    outer.all fun ps2 ↦
      outer.any fun ps3 ↦
        (List.finRange q).all
          (fun t ↦ applyPermList ps3.1 t == applyPermList ps1.1 (applyPermList ps2.1 t)) &&
        ps3.2 == ps1.2 * ps2.2) &&
  outer.all (fun ps ↦
    outer.any fun ps' ↦
      (List.finRange q).all (fun t ↦ applyPermList ps.1 (applyPermList ps'.1 t) == t) &&
      ps'.2 == ps.2) &&
  decide ((outer.map fun ps ↦
    (List.finRange q).map fun t ↦ blockOf (applyPermList ps.1 t)).Nodup)

def listToLeg {q : ℕ} (v : List (Fin 4)) : Fin q → Fin 4 :=
  fun t ↦ v.getD t.1 0

private lemma listToLeg_inj {q : ℕ} {v1 v2 : List (Fin 4)}
    (h1 : v1.length = q) (h2 : v2.length = q)
    (heq : (listToLeg v1 : Fin q → Fin 4) = listToLeg v2) : v1 = v2 := by
  refine List.ext_getElem (h1.trans h2.symm) fun i hi1 hi2 ↦ ?_
  have h := congrFun heq ⟨i, by omega⟩
  simp only [listToLeg, List.getD_eq_getElem?_getD, List.getElem?_eq_getElem hi1,
    List.getElem?_eq_getElem hi2, Option.getD_some] at h
  exact h

def checkOrbitGroup {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) (leg : Fin q → Fin 4)
    (idxs : List (Fin outer.length)) (orb : List (List (Fin 4))) : Bool :=
  match idxs with
  | [] => false
  | k0 :: _ =>
    let u0 : Fin q → Fin 4 := fun t ↦ leg (applyPermList (outer[k0]).1 t)
    let sSum : Int := (idxs.map fun k ↦ (outer[k]).2).sum
    idxs.all (fun k ↦ sameHist blockOf u0 (fun t ↦ leg (applyPermList (outer[k]).1 t))) &&
    if sSum == 0 then orb.isEmpty
    else
      decide orb.Nodup &&
      orb.all (fun v ↦ decide (v.length == q) && sameHist blockOf u0 (listToLeg v)) &&
      decide (orb.length * stabCard blockOf u0 == ginCard blockOf)

def checkOrbitGroups {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) (leg : Fin q → Fin 4)
    (groups : List (List (Fin outer.length) × List (List (Fin 4)))) : Bool :=
  let flat := groups.flatMap Prod.fst
  decide flat.Nodup &&
  decide (flat.length == outer.length) &&
  groups.all fun g ↦ checkOrbitGroup blockOf outer leg g.1 g.2

def buildTermsR {q : ℕ} (outer : List (List (Fin q) × Int))
    (groups : List (List (Fin outer.length) × List (List (Fin 4)))) :
    List ((Fin q → Fin 4) × ℚ) :=
  groups.flatMap fun g ↦
    let sSum : Int := (g.1.map fun k ↦ (outer[k]).2).sum
    if sSum == 0 then []
    else
      let w : ℚ := (sSum : ℚ) / ((outer.length * g.2.length : ℕ) : ℚ)
      g.2.map fun v ↦ (listToLeg v, w)

noncomputable def gramVal {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) : ℝ :=
  (1 / (Fintype.card H : ℝ)) * ∑ h : H, χ h *
    gval8 F (glueHalfGraphs edL legL edR (legR ∘ h.1))

private lemma gramVal_eq_sum_half {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) :
    gramVal F H χ edL legL edR legR
      = (1 / (Fintype.card H : ℝ)) * ∑ h : H, χ h *
          ∑ x : Fin q → Fin d,
            halfGraphVal F edL legL x * halfGraphVal F edR legR (x ∘ h.1.symm) := by
  unfold gramVal
  congr 1
  refine Finset.sum_congr rfl fun h _ ↦ ?_
  congr 1
  rw [← sum_halfGraphVal_mul]
  refine Finset.sum_congr rfl fun x _ ↦ ?_
  rw [halfGraphVal_comp_perm F edR legR h.1.symm x]
  rfl

lemma gramVal_symm {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (hχ : ∀ g : H, χ g * χ g = 1)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) :
    gramVal F H χ edL legL edR legR = gramVal F H χ edR legR edL legL := by
  have hχ_inv : ∀ g : H, χ g⁻¹ = χ g := fun g ↦ by
    have h1 : χ g⁻¹ * χ g = 1 := by rw [← map_mul, inv_mul_cancel, map_one]
    have h2 : χ g * χ g = 1 := hχ g
    have hne : χ g ≠ 0 := fun hz ↦ by rw [hz, zero_mul] at h2; norm_num at h2
    exact mul_right_cancel₀ hne (h1.trans h2.symm)
  rw [gramVal_eq_sum_half, gramVal_eq_sum_half]
  congr 1
  refine Fintype.sum_equiv (Equiv.inv H) _ _ fun h ↦ ?_
  simp only [Equiv.inv_apply, hχ_inv]
  congr 1
  let eX : (Fin q → Fin d) ≃ (Fin q → Fin d) :=
    Equiv.arrowCongr h.1 (Equiv.refl _)
  refine Fintype.sum_equiv eX _ _ fun x ↦ ?_
  have h1 : x ∘ h.1.symm = eX x := rfl
  have h2 : (eX x) ∘ (h⁻¹ : H).1.symm = x := by
    funext t
    change x (h.1.symm (h.1 t)) = x t
    rw [Equiv.symm_apply_apply]
  rw [h1, h2, mul_comm]

lemma gramVal_quad_nonneg {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (hχ : ∀ g : H, χ g * χ g = 1)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (c : Fin dim → ℝ) :
    0 ≤ ∑ i : Fin dim, ∑ j : Fin dim,
          c i * c j * gramVal F H χ (eds i) (legs i) (eds j) (legs j) := by
  have hχ_inv : ∀ g : H, χ g⁻¹ = χ g := fun g ↦ by
    have h1 : χ g⁻¹ * χ g = 1 := by rw [← map_mul, inv_mul_cancel, map_one]
    have h2 : χ g * χ g = 1 := hχ g
    have hne : χ g ≠ 0 := fun hz ↦ by rw [hz, zero_mul] at h2; norm_num at h2
    exact mul_right_cancel₀ hne (h1.trans h2.symm)
  let f : (Fin q → Fin d) → ℝ := fun x ↦ ∑ i : Fin dim, c i * halfGraphVal F (eds i) (legs i) x
  have hnn := sum_projG_sq_nonneg H χ hχ f
  have hinv_eq :
      (∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ (h : Equiv.Perm (Fin q))))
        = ∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ h.1.symm) := by
    refine Fintype.sum_equiv (Equiv.inv H) _ _ fun h ↦ ?_
    simp only [Equiv.inv_apply, hχ_inv]
    rfl
  rw [hinv_eq] at hnn
  have hexp :
      (∑ i : Fin dim, ∑ j : Fin dim,
        c i * c j * gramVal F H χ (eds i) (legs i) (eds j) (legs j))
      = (1 / (Fintype.card H : ℝ)) *
          ∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ h.1.symm) := by
    simp_rw [gramVal_eq_sum_half]
    have h1 : ∀ i j : Fin dim,
        c i * c j * ((1 / (Fintype.card H : ℝ)) * ∑ h : H, χ h *
          ∑ x : Fin q → Fin d,
            halfGraphVal F (eds i) (legs i) x *
              halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm))
        = (1 / (Fintype.card H : ℝ)) * ∑ h : H, χ h * ∑ x : Fin q → Fin d,
            (c i * halfGraphVal F (eds i) (legs i) x) *
              (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm)) := fun i j ↦ by
      rw [← mul_assoc, mul_comm (c i * c j), mul_assoc, Finset.mul_sum]
      congr 1; refine Finset.sum_congr rfl fun h _ ↦ ?_
      rw [← mul_assoc, mul_comm (c i * c j), mul_assoc, Finset.mul_sum]
      congr 1; refine Finset.sum_congr rfl fun x _ ↦ by ring
    simp_rw [h1, ← Finset.mul_sum]
    congr 1
    calc
      ∑ i : Fin dim, ∑ j : Fin dim, ∑ h : H, χ h * ∑ x : Fin q → Fin d,
          (c i * halfGraphVal F (eds i) (legs i) x) *
            (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm))
          = ∑ i : Fin dim, ∑ h : H, ∑ j : Fin dim, χ h * ∑ x : Fin q → Fin d,
              (c i * halfGraphVal F (eds i) (legs i) x) *
                (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm)) :=
            Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
      _ = ∑ h : H, ∑ i : Fin dim, ∑ j : Fin dim, χ h * ∑ x : Fin q → Fin d,
              (c i * halfGraphVal F (eds i) (legs i) x) *
                (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm)) :=
            Finset.sum_comm
      _ = ∑ h : H, χ h * ∑ x : Fin q → Fin d, f x * f (x ∘ h.1.symm) := by
            refine Finset.sum_congr rfl fun h _ ↦ ?_
            simp_rw [← Finset.mul_sum]
            congr 1
            calc
              ∑ i : Fin dim, ∑ j : Fin dim, ∑ x : Fin q → Fin d,
                  (c i * halfGraphVal F (eds i) (legs i) x) *
                    (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm))
                  = ∑ i : Fin dim, ∑ x : Fin q → Fin d, ∑ j : Fin dim,
                      (c i * halfGraphVal F (eds i) (legs i) x) *
                        (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm)) :=
                    Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
              _ = ∑ x : Fin q → Fin d, ∑ i : Fin dim, ∑ j : Fin dim,
                      (c i * halfGraphVal F (eds i) (legs i) x) *
                        (c j * halfGraphVal F (eds j) (legs j) (x ∘ h.1.symm)) :=
                    Finset.sum_comm
              _ = ∑ x : Fin q → Fin d, f x * f (x ∘ h.1.symm) := by
                    refine Finset.sum_congr rfl fun x _ ↦ ?_
                    dsimp only [f]
                    rw [Finset.sum_mul_sum]
  rw [hexp]
  have hpos : (0 : ℝ) ≤ 1 / (Fintype.card H : ℝ) := by positivity
  exact mul_nonneg hpos hnn

lemma outerYoung_exists {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int))
    (hvo : isValidOuter blockOf outer = true) :
    ∃ (H : Subgroup (Equiv.Perm (Fin q))) (_ : Fintype H) (χ : H →* ℝ),
      (∀ g : H, χ g * χ g = 1) ∧
      (∀ {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
          (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
          (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4)
          (groups : List (List (Fin outer.length) × List (List (Fin 4)))),
          checkOrbitGroups blockOf outer legR groups = true →
          gramVal F H χ edL legL edR legR
            = ((buildTermsR outer groups).map fun vw ↦
                (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum) := by
  classical
  unfold isValidOuter at hvo
  simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.any_eq_true,
    Bool.or_eq_true, beq_iff_eq] at hvo
  obtain ⟨⟨⟨⟨⟨hpos, hall⟩, ⟨ps0, hps0_mem, hps0_id, hps0_s⟩⟩, hmul⟩, hinv⟩, hcoset⟩ := hvo
  have hlen_k : ∀ k : Fin outer.length, (outer[k]).1.length = q := fun k ↦
    ((hall (outer[k]) (List.getElem_mem k.2)).1.1.2)
  have hnd_k : ∀ k : Fin outer.length, (outer[k]).1.Nodup := fun k ↦
    ((hall (outer[k]) (List.getElem_mem k.2)).1.2)
  have hsgn_k : ∀ k : Fin outer.length, (outer[k]).2 = 1 ∨ (outer[k]).2 = -1 := fun k ↦
    ((hall (outer[k]) (List.getElem_mem k.2)).1.1.1)
  have hnorm_k : ∀ (k : Fin outer.length) (t1 t2 : Fin q),
      (blockOf t1 = blockOf t2) ↔
      (blockOf (applyPermList (outer[k]).1 t1) = blockOf (applyPermList (outer[k]).1 t2)) :=
    fun k t1 t2 ↦ by
      have h := (hall (outer[k]) (List.getElem_mem k.2)).2 t1 (List.mem_finRange t1)
        t2 (List.mem_finRange t2)
      simpa [beq_iff_eq] using congrArg (· = true) h
  let poPerm (k : Fin outer.length) : Equiv.Perm (Fin q) :=
    permOfList (outer[k]).1 (hlen_k k) (hnd_k k)
  have hpo_app : ∀ (k : Fin outer.length) (t : Fin q),
      poPerm k t = applyPermList (outer[k]).1 t := fun _ _ ↦ rfl
  let poSgn (k : Fin outer.length) : Int := (outer[k]).2
  have hcoset_inj : ∀ k1 k2 : Fin outer.length,
      (∀ t : Fin q, blockOf (poPerm k1 t) = blockOf (poPerm k2 t)) → k1 = k2 := fun k1 k2 heq ↦ by
    have hk1 : k1.1 < (outer.map fun ps ↦
        (List.finRange q).map fun t ↦ blockOf (applyPermList ps.1 t)).length := by simp [k1.2]
    have hk2 : k2.1 < (outer.map fun ps ↦
        (List.finRange q).map fun t ↦ blockOf (applyPermList ps.1 t)).length := by simp [k2.2]
    have helem : (outer.map fun ps ↦
          (List.finRange q).map fun t ↦ blockOf (applyPermList ps.1 t))[k1.1]'hk1
        = (outer.map fun ps ↦
          (List.finRange q).map fun t ↦ blockOf (applyPermList ps.1 t))[k2.1]'hk2 := by
      simp only [List.getElem_map]
      refine List.ext_getElem (by simp) fun i hi1 hi2 ↦ ?_
      simp only [List.getElem_map, List.getElem_finRange]
      exact heq ⟨i, by simpa using hi1⟩
    exact Fin.ext ((List.Nodup.getElem_inj_iff hcoset).1 helem)
  have hnorm_in : ∀ (k : Fin outer.length) (τ : youngSubgroup blockOf),
      (poPerm k)⁻¹ * τ.1 * poPerm k ∈ youngSubgroup blockOf := fun k τ t ↦ by
    change blockOf ((poPerm k).symm (τ.1 (poPerm k t))) = blockOf t
    rw [hnorm_k k]
    change blockOf (poPerm k ((poPerm k).symm (τ.1 (poPerm k t)))) = blockOf (poPerm k t)
    rw [Equiv.apply_symm_apply, τ.2]
  have hnorm_in' : ∀ (k : Fin outer.length) (τ : youngSubgroup blockOf),
      poPerm k * τ.1 * (poPerm k)⁻¹ ∈ youngSubgroup blockOf := fun k τ t ↦ by
    change blockOf (poPerm k (τ.1 ((poPerm k).symm t))) = blockOf t
    have h := (hnorm_k k (τ.1 ((poPerm k).symm t)) ((poPerm k).symm t)).1 (τ.2 _)
    change blockOf (poPerm k (τ.1 ((poPerm k).symm t)))
      = blockOf (poPerm k ((poPerm k).symm t)) at h
    simpa [Equiv.apply_symm_apply] using h
  have hex_id : ∃ k0 : Fin outer.length, poPerm k0 = 1 ∧ poSgn k0 = 1 := by
    obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.1 hps0_mem
    refine ⟨⟨i, hi⟩, ?_, hps0_s⟩
    exact Equiv.ext fun t ↦ hps0_id t (List.mem_finRange t)
  have hex_mul : ∀ k1 k2 : Fin outer.length,
      ∃ k3 : Fin outer.length, poPerm k3 = poPerm k1 * poPerm k2 ∧
        poSgn k3 = poSgn k1 * poSgn k2 := fun k1 k2 ↦ by
    obtain ⟨ps3, hps3_mem, hps3_eq, hps3_s⟩ :=
      hmul (outer[k1]) (List.getElem_mem k1.2) (outer[k2]) (List.getElem_mem k2.2)
    obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.1 hps3_mem
    refine ⟨⟨i, hi⟩, ?_, hps3_s⟩
    exact Equiv.ext fun t ↦ hps3_eq t (List.mem_finRange t)
  have hex_inv : ∀ k : Fin outer.length,
      ∃ k' : Fin outer.length, poPerm k' = (poPerm k)⁻¹ ∧ poSgn k' = poSgn k := fun k ↦ by
    obtain ⟨ps', hps'_mem, hps'_eq, hps'_s⟩ := hinv (outer[k]) (List.getElem_mem k.2)
    obtain ⟨i, hi, rfl⟩ := List.mem_iff_getElem.1 hps'_mem
    refine ⟨⟨i, hi⟩, ?_, hps'_s⟩
    have hmul1 : poPerm k * poPerm ⟨i, hi⟩ = 1 :=
      Equiv.ext fun t ↦ hps'_eq t (List.mem_finRange t)
    exact eq_inv_of_mul_eq_one_right hmul1
  let H : Subgroup (Equiv.Perm (Fin q)) :=
    { carrier := {h | ∃ (k : Fin outer.length) (τ : youngSubgroup blockOf), h = poPerm k * τ.1}
      one_mem' := by
        obtain ⟨k0, hk0, _⟩ := hex_id
        exact ⟨k0, 1, by
          change (1 : Equiv.Perm (Fin q)) = poPerm k0 * (1 : Equiv.Perm (Fin q))
          rw [hk0, mul_one]⟩
      mul_mem' := by
        rintro _ _ ⟨k1, τ1, rfl⟩ ⟨k2, τ2, rfl⟩
        obtain ⟨k3, hk3, _⟩ := hex_mul k1 k2
        refine ⟨k3, ⟨(poPerm k2)⁻¹ * τ1.1 * poPerm k2, hnorm_in k2 τ1⟩ * τ2, ?_⟩
        change (poPerm k1 * τ1.1) * (poPerm k2 * τ2.1)
          = poPerm k3 * (((poPerm k2)⁻¹ * τ1.1 * poPerm k2) * τ2.1)
        rw [hk3]; group
      inv_mem' := by
        rintro _ ⟨k, τ, rfl⟩
        obtain ⟨k', hk', _⟩ := hex_inv k
        refine ⟨k', ⟨poPerm k * τ.1⁻¹ * (poPerm k)⁻¹, hnorm_in' k τ⁻¹⟩, ?_⟩
        change (poPerm k * τ.1)⁻¹ = poPerm k' * (poPerm k * τ.1⁻¹ * (poPerm k)⁻¹)
        rw [hk']; group }
  have huniq : ∀ (k1 k2 : Fin outer.length) (τ1 τ2 : youngSubgroup blockOf),
      poPerm k1 * τ1.1 = poPerm k2 * τ2.1 → k1 = k2 ∧ τ1 = τ2 := fun k1 k2 τ1 τ2 heq ↦ by
    have hk : k1 = k2 := hcoset_inj k1 k2 fun t ↦ by
      have h1 : blockOf (poPerm k1 (τ1.1 t)) = blockOf (poPerm k1 t) :=
        (hnorm_k k1 (τ1.1 t) t).1 (τ1.2 t)
      have h2 : blockOf (poPerm k2 (τ2.1 t)) = blockOf (poPerm k2 t) :=
        (hnorm_k k2 (τ2.1 t) t).1 (τ2.2 t)
      have h3 : poPerm k1 (τ1.1 t) = poPerm k2 (τ2.1 t) := by
        simpa [Equiv.Perm.mul_apply] using congrArg (fun σ : Equiv.Perm (Fin q) ↦ σ t) heq
      rw [← h1, h3, h2]
    subst hk
    exact ⟨rfl, Subtype.ext (mul_left_cancel heq)⟩
  let eH : (Fin outer.length × youngSubgroup blockOf) ≃ H :=
    Equiv.ofBijective
      (fun p ↦ ⟨poPerm p.1 * p.2.1, ⟨p.1, p.2, rfl⟩⟩)
      ⟨fun ⟨k1, τ1⟩ ⟨k2, τ2⟩ heq ↦ by
         have h := huniq k1 k2 τ1 τ2 (congrArg Subtype.val heq)
         exact Prod.ext h.1 h.2,
       fun ⟨h, k, τ, hh⟩ ↦ ⟨(k, τ), Subtype.ext hh.symm⟩⟩
  let χ : H →* ℝ :=
    { toFun := fun h ↦ (poSgn (eH.symm h).1 : ℝ)
      map_one' := by
        obtain ⟨k0, hk0, hs0⟩ := hex_id
        have he1 : eH (k0, 1) = 1 := Subtype.ext (by
          change poPerm k0 * (1 : Equiv.Perm (Fin q)) = 1
          rw [hk0, mul_one])
        have hsym : eH.symm 1 = (k0, 1) := by rw [← he1, Equiv.symm_apply_apply]
        rw [hsym]; exact_mod_cast hs0
      map_mul' := fun h1 h2 ↦ by
        rcases he1 : eH.symm h1 with ⟨k1, τ1⟩
        rcases he2 : eH.symm h2 with ⟨k2, τ2⟩
        have hh1 : h1 = eH (k1, τ1) := (Equiv.symm_apply_eq eH).1 he1
        have hh2 : h2 = eH (k2, τ2) := (Equiv.symm_apply_eq eH).1 he2
        obtain ⟨k3, hk3, hs3⟩ := hex_mul k1 k2
        let τ3 : youngSubgroup blockOf :=
          ⟨(poPerm k2)⁻¹ * τ1.1 * poPerm k2, hnorm_in k2 τ1⟩ * τ2
        have hmul_eq : h1 * h2 = eH (k3, τ3) := by
          rw [hh1, hh2]
          apply Subtype.ext
          change (poPerm k1 * τ1.1) * (poPerm k2 * τ2.1) = poPerm k3 * τ3.1
          rw [hk3]; dsimp only [τ3]; change _ = _ * (((poPerm k2)⁻¹ * τ1.1 * poPerm k2) * τ2.1)
          group
        have hsym : eH.symm (h1 * h2) = (k3, τ3) := by
          rw [hmul_eq, Equiv.symm_apply_apply]
        rw [hsym]; dsimp only; rw [hs3]; push_cast; rfl }
  refine ⟨H, inferInstance, χ, ?_, ?_⟩
  · intro h
    dsimp only [χ, MonoidHom.coe_mk, OneHom.coe_mk, poSgn]
    rcases hsgn_k (eH.symm h).1 with h1 | h1 <;> rw [h1] <;> norm_num
  · intro d F edL legL edR legR groups hcg
    unfold checkOrbitGroups at hcg
    simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true] at hcg
    obtain ⟨⟨hflat_nd, hflat_len⟩, hgrps⟩ := hcg
    let gFun : (Fin q → Fin 4) → ℝ := fun v ↦ gval8 F (glueHalfGraphs edL legL edR v)
    have hcardH : Fintype.card H = outer.length * Fintype.card (youngSubgroup blockOf) := by
      rw [← Fintype.card_congr eH, Fintype.card_prod, Fintype.card_fin]
    have hgram_split :
        gramVal F H χ edL legL edR legR
          = (1 / (outer.length : ℝ)) * ∑ k : Fin outer.length, (poSgn k : ℝ) *
              ((1 / (Fintype.card (youngSubgroup blockOf) : ℝ)) *
                ∑ τ : youngSubgroup blockOf, gFun ((legR ∘ poPerm k) ∘ τ.1)) := by
      unfold gramVal
      rw [← Equiv.sum_comp eH, Fintype.sum_prod_type, hcardH]
      have hterm : ∀ (k : Fin outer.length) (τ : youngSubgroup blockOf),
          χ (eH (k, τ)) * gval8 F (glueHalfGraphs edL legL edR (legR ∘ (eH (k, τ)).1))
            = (poSgn k : ℝ) * gFun ((legR ∘ poPerm k) ∘ τ.1) := fun k τ ↦ by
        have hχe : χ (eH (k, τ)) = (poSgn k : ℝ) := by
          change (poSgn (eH.symm (eH (k, τ))).1 : ℝ) = (poSgn k : ℝ)
          rw [Equiv.symm_apply_apply]
        rw [hχe]
        rfl
      simp_rw [hterm, ← Finset.mul_sum]
      have hout_pos : (outer.length : ℝ) ≠ 0 := by exact_mod_cast hpos.ne'
      have hy_pos : (Fintype.card (youngSubgroup blockOf) : ℝ) ≠ 0 := by
        exact_mod_cast (Fintype.card_pos (α := youngSubgroup blockOf)).ne'
      rw [Finset.mul_sum, Finset.mul_sum]
      push_cast
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      field_simp [hout_pos, hy_pos]
    rw [hgram_split]
    let avgY : Fin outer.length → ℝ := fun k ↦
      (1 / (Fintype.card (youngSubgroup blockOf) : ℝ)) *
        ∑ τ : youngSubgroup blockOf, gFun ((legR ∘ poPerm k) ∘ τ.1)
    let termK : Fin outer.length → ℝ := fun k ↦ (poSgn k : ℝ) * avgY k
    have hflat_toFinset : (groups.flatMap Prod.fst).toFinset = Finset.univ := by
      refine Finset.eq_univ_of_card _ ?_
      rw [List.toFinset_card_of_nodup hflat_nd, hflat_len, Fintype.card_fin]
    have hsum_flatMap : ∀ (L : List (List (Fin outer.length) × List (List (Fin 4))))
        (f : List (Fin outer.length) × List (List (Fin 4)) → List ℝ),
        (L.flatMap f).sum = (L.map fun a ↦ (f a).sum).sum := by
      intro L f
      induction L with
      | nil => simp
      | cons hd tl ih => simp [ih]
    have hsum_flat : (∑ k : Fin outer.length, termK k)
        = (groups.map fun gr ↦ (gr.1.map termK).sum).sum := by
      rw [← hflat_toFinset, List.sum_toFinset _ hflat_nd, List.map_flatMap,
        hsum_flatMap groups (fun gr ↦ gr.1.map termK)]
    rw [hsum_flat]
    unfold buildTermsR
    rw [List.map_flatMap, hsum_flatMap groups, ← List.sum_map_mul_left]
    congr 1
    refine List.map_congr_left fun gr hgr ↦ ?_
    have hcg_gr := hgrps gr hgr
    rcases gr with ⟨idxs, orb⟩
    unfold checkOrbitGroup at hcg_gr
    cases idxs with
    | nil => simp at hcg_gr
    | cons k0 rest =>
      dsimp only at hcg_gr ⊢
      simp only [Bool.and_eq_true] at hcg_gr
      obtain ⟨hsame_idxs, horb_cond⟩ := hcg_gr
      simp only [List.all_eq_true] at hsame_idxs
      have havg_eq : ∀ k ∈ k0 :: rest, avgY k = avgY k0 := fun k hk ↦ by
        have hsh := hsame_idxs k hk
        obtain ⟨τ₀, hτ₀⟩ :=
          exists_young_of_sameHist blockOf (legR ∘ poPerm k0) (legR ∘ poPerm k) hsh
        dsimp only [avgY]
        congr 1
        refine Fintype.sum_equiv (Equiv.mulLeft τ₀) _ _ fun τ ↦ ?_
        have hcomp : (legR ∘ poPerm k) ∘ τ.1 = (legR ∘ poPerm k0) ∘ (τ₀ * τ).1 := by
          rw [← hτ₀]; rfl
        rw [hcomp]
        rfl
      have hgrp_sum : ((k0 :: rest).map termK).sum
          = (((k0 :: rest).map fun k ↦ poSgn k).sum : ℝ) * avgY k0 := by
        have hm : ((k0 :: rest).map termK)
            = ((k0 :: rest).map fun k ↦ (poSgn k : ℝ) * avgY k0) :=
          List.map_congr_left fun k hk ↦ by simp only [termK, havg_eq k hk]
        rw [hm, List.sum_map_mul_right]
        push_cast; rw [List.map_map]; rfl
      rw [hgrp_sum]
      set sSum : Int := ((k0 :: rest).map fun k ↦ poSgn k).sum
      by_cases hs0 : sSum = 0
      · have hbeq : (sSum == 0) = true := beq_iff_eq.2 hs0
        simp only [hbeq, ↓reduceIte, List.map_nil, List.sum_nil]
        rw [hs0]; simp
      · have hbeq : (sSum == 0) = false := beq_false_of_ne hs0
        simp only [hbeq, Bool.false_eq_true, ↓reduceIte] at horb_cond ⊢
        simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true] at horb_cond
        obtain ⟨⟨horb_nd, horb_all⟩, horb_card⟩ := horb_cond
        have hmap_nd : (orb.map (listToLeg (q := q))).Nodup := by
          refine List.Nodup.map_on ?_ horb_nd
          intro v1 hv1 v2 hv2 heq
          exact listToLeg_inj (horb_all v1 hv1).1 (horb_all v2 hv2).1 heq
        have hmap_same : ∀ v ∈ orb.map (listToLeg (q := q)),
            sameHist blockOf (legR ∘ poPerm k0) v = true := by
          intro v hv
          rcases List.mem_map.1 hv with ⟨l, hl, rfl⟩
          exact (horb_all l hl).2
        have hmap_card : (orb.map (listToLeg (q := q))).length
            * stabCard blockOf (legR ∘ poPerm k0) = ginCard blockOf := by
          rw [List.length_map]
          exact horb_card
        have hyavg := young_avg_eq_orbit_avg blockOf (legR ∘ poPerm k0)
          (orb.map (listToLeg (q := q))) hmap_nd hmap_same hmap_card gFun
        dsimp only [avgY]
        rw [hyavg, List.length_map, List.map_map, List.map_map]
        rw [← List.sum_map_mul_left]
        have hw_eq : ∀ v : List (Fin 4),
            (1 / (outer.length : ℝ)) * ((sSum : ℝ) * ((1 / (orb.length : ℝ)) * gFun (listToLeg v)))
              = ((((sSum : ℚ) / ((outer.length * orb.length : ℕ) : ℚ) : ℚ) : ℝ))
                  * gFun (listToLeg v) := fun v ↦ by
          push_cast; ring
        have hmap_eq : (orb.map fun v ↦
            (1 / (outer.length : ℝ)) * ((sSum : ℝ) * ((1 / (orb.length : ℝ)) * gFun (listToLeg v))))
          = orb.map fun v ↦
              ((((sSum : ℚ) / ((outer.length * orb.length : ℕ) : ℚ) : ℚ) : ℝ))
                * gFun (listToLeg v) :=
          List.map_congr_left fun v _ ↦ hw_eq v
        rw [← List.sum_map_mul_left, ← List.sum_map_mul_left]
        simpa [Function.comp_def, gFun] using congrArg List.sum hmap_eq

private def addSparse (idx : ℕ) (w : ℚ) : List (ℕ × ℚ) → List (ℕ × ℚ)
  | [] => [(idx, w)]
  | (i, c) :: rest =>
    if i == idx then (i, c + w) :: rest
    else (i, c) :: addSparse idx w rest

private def evalSparse (g : ℕ → ℝ) (sp : List (ℕ × ℚ)) : ℝ :=
  (sp.map fun ic ↦ (ic.2 : ℝ) * g ic.1).sum

private lemma evalSparse_addSparse (g : ℕ → ℝ) (idx : ℕ) (w : ℚ) :
    ∀ sp : List (ℕ × ℚ), evalSparse g (addSparse idx w sp) = evalSparse g sp + (w : ℝ) * g idx
  | [] => by simp [addSparse, evalSparse]
  | (i, c) :: rest => by
    unfold addSparse
    by_cases h : i = idx
    · subst h; simp [evalSparse, Rat.cast_add]; ring
    · have hbf : (i == idx) = false := beq_false_of_ne h
      simp only [hbf, Bool.false_eq_true, ↓reduceIte, evalSparse, List.map_cons, List.sum_cons]
      have ih := evalSparse_addSparse g idx w rest
      dsimp only [evalSparse] at ih
      rw [ih]; ring

private def checkAddGraphSparse (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (acc : List (ℕ × ℚ)) (w : ℚ) (es : List (Fin 8 × Fin 8)) : Option (List (ℕ × ℚ)) :=
  if w == 0 then some acc
  else
    let (idx, p) := lookupTree8 tree (graphKey8 es)
    if decide (idx < M) && decide (es.length == 16) && es.all (fun e ↦ e.1 != e.2) &&
       isInjPerm8 p &&
       decide (graphKey8 (es.map fun e ↦ (applyPerm8 p e.1, applyPerm8 p e.2)) == canonKey idx)
    then some (addSparse idx w acc)
    else none

private lemma checkAddGraphSparse_sound {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (acc res : List (ℕ × ℚ)) (w : ℚ) (es : List (Fin 8 × Fin 8))
    (hok : checkAddGraphSparse tree canonKey M acc w es = some res) :
    evalSparse (fun i ↦ gval8 F (canonGraph i)) res
      = evalSparse (fun i ↦ gval8 F (canonGraph i)) acc + (w : ℝ) * gval8 F es := by
  unfold checkAddGraphSparse at hok
  split_ifs at hok with hw
  · simp only [beq_iff_eq] at hw
    simp only [Option.some.injEq] at hok
    subst hok; subst hw; simp
  · set lp := lookupTree8 tree (graphKey8 es)
    rcases lp with ⟨idx, p⟩
    dsimp only at hok
    split_ifs at hok with hcond
    · simp only [Option.some.injEq] at hok
      subst hok
      simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true,
        bne_iff_ne] at hcond
      obtain ⟨⟨⟨⟨hidx, hlen⟩, hloop⟩, hinj⟩, hkey⟩ := hcond
      rw [hck idx hidx] at hkey
      have hge := gval8_eq_of_relabelKey F (es := es) (es' := canonGraph idx)
        (π := applyPerm8 p) (by omega) (hclen idx hidx) hloop
        (hcloop idx hidx) (inj_of_isInjPerm8 hinj) hkey
      rw [evalSparse_addSparse, hge]

private lemma checkAddGraphSparse_idx_lt (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (acc res : List (ℕ × ℚ)) (w : ℚ) (es : List (Fin 8 × Fin 8))
    (hacc : ∀ ic ∈ acc, ic.1 < M)
    (hok : checkAddGraphSparse tree canonKey M acc w es = some res) :
    ∀ ic ∈ res, ic.1 < M := by
  unfold checkAddGraphSparse at hok
  split_ifs at hok with hw
  · simp only [Option.some.injEq] at hok; subst hok; exact hacc
  · set lp := lookupTree8 tree (graphKey8 es)
    rcases lp with ⟨idx, p⟩
    dsimp only at hok
    split_ifs at hok with hcond
    · simp only [Option.some.injEq] at hok; subst hok
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hcond
      have hidx : idx < M := hcond.1.1.1.1
      have hadd : ∀ l : List (ℕ × ℚ), (∀ ic ∈ l, ic.1 < M) →
          ∀ ic ∈ addSparse idx w l, ic.1 < M := by
        intro l hl
        induction l with
        | nil => intro ic hic; simp [addSparse] at hic; rcases hic with rfl; exact hidx
        | cons hd tl ih =>
          intro ic hic
          unfold addSparse at hic
          split_ifs at hic with heq
          · simp only [List.mem_cons] at hic
            rcases hic with rfl | htl
            · exact hl hd (List.mem_cons_self ..)
            · exact hl ic (List.mem_cons_of_mem _ htl)
          · simp only [List.mem_cons] at hic
            rcases hic with rfl | htl
            · exact hl hd (List.mem_cons_self ..)
            · exact ih (fun x hx ↦ hl x (List.mem_cons_of_mem _ hx)) ic htl
      exact hadd acc hacc

private def addTermsRSparse {q : ℕ} (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4) (edR : List (Fin 4 × Fin 4)) :
    List ((Fin q → Fin 4) × ℚ) → List (ℕ × ℚ) → Option (List (ℕ × ℚ))
  | [], acc => some acc
  | (legR, wR) :: rest, acc =>
    match checkAddGraphSparse tree canonKey M acc wR (glueHalfGraphs edL legL edR legR) with
    | none => none
    | some acc' => addTermsRSparse tree canonKey M edL legL edR rest acc'

private lemma addTermsRSparse_sound {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4) (edR : List (Fin 4 × Fin 4)) :
    ∀ (ts : List ((Fin q → Fin 4) × ℚ)) (acc res : List (ℕ × ℚ)),
      (∀ ic ∈ acc, ic.1 < M) →
      addTermsRSparse tree canonKey M edL legL edR ts acc = some res →
      (∀ ic ∈ res, ic.1 < M) ∧
      evalSparse (fun i ↦ gval8 F (canonGraph i)) res
        = evalSparse (fun i ↦ gval8 F (canonGraph i)) acc +
            (ts.map fun vw ↦ (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum
  | [], acc, res, hacc, hok => by
    simp only [addTermsRSparse, Option.some.injEq] at hok
    subst hok; exact ⟨hacc, by simp⟩
  | (legR, wR) :: rest, acc, res, hacc, hok => by
    unfold addTermsRSparse at hok
    cases h1 : checkAddGraphSparse tree canonKey M acc wR (glueHalfGraphs edL legL edR legR) with
    | none => simp [h1] at hok
    | some acc' =>
      simp only [h1] at hok
      have hacc' := checkAddGraphSparse_idx_lt tree canonKey M acc acc' wR _ hacc h1
      have hev1 := checkAddGraphSparse_sound F tree canonGraph canonKey M hck hclen hcloop
        acc acc' wR _ h1
      obtain ⟨hres_lt, hev2⟩ := addTermsRSparse_sound F tree canonGraph canonKey M hck hclen hcloop
        edL legL edR rest acc' res hacc' hok
      refine ⟨hres_lt, ?_⟩
      rw [hev2, hev1]; simp only [List.map_cons, List.sum_cons]; ring

private def addScaledSparse (scale : ℚ) (sp : List (ℕ × ℚ)) (t : VecTree ℚ 8) : VecTree ℚ 8 :=
  sp.foldl (fun acc ic ↦ acc.addAt ic.1 (scale * ic.2)) t

private lemma eval_addScaledSparse (g : ℕ → ℝ) (scale : ℚ) :
    ∀ (sp : List (ℕ × ℚ)) (t : VecTree ℚ 8),
      (∀ ic ∈ sp, ic.1 < 256) →
      (addScaledSparse scale sp t).eval g = t.eval g + (scale : ℝ) * evalSparse g sp
  | [], t, _ => by simp [addScaledSparse, evalSparse]
  | (i, c) :: rest, t, hlt => by
    unfold addScaledSparse
    simp only [List.foldl_cons]
    have hi : i < 256 := hlt (i, c) (List.mem_cons_self ..)
    have hrest : ∀ ic ∈ rest, ic.1 < 256 := fun ic hic ↦ hlt ic (List.mem_cons_of_mem _ hic)
    have ih := eval_addScaledSparse g scale rest (t.addAt i (scale * c)) hrest
    dsimp only [addScaledSparse] at ih
    rw [ih, VecTree.eval_addAt g t i hi (scale * c)]
    simp only [evalSparse, List.map_cons, List.sum_cons, Rat.cast_mul]
    ring

private def checkBlockLDLT (dim : ℕ) (G : Fin dim → Fin dim → ℚ)
    (D : List ℚ) (Frows : List (List ℚ)) : Bool :=
  decide (D.length == Frows.length) &&
  D.all (fun d ↦ decide (0 ≤ d)) &&
  (List.finRange dim).all fun i ↦
    (List.finRange dim).all fun j ↦
      if i.1 ≤ j.1 then
        let s : ℚ := ((List.finRange D.length).map fun k ↦
          D.getD k.1 0 * (Frows.getD k.1 []).getD i.1 0 * (Frows.getD k.1 []).getD j.1 0).sum
        G i j == s
      else true

private def accumBlockUpper {q dim : ℕ} (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (termsR : Fin dim → List ((Fin q → Fin 4) × ℚ))
    (G : Fin dim → Fin dim → ℚ) : Option (VecTree ℚ 8) :=
  (List.finRange dim).foldlM (fun acc i ↦
    (List.finRange dim).foldlM (fun acc2 j ↦
      if i.1 ≤ j.1 then
        let gij := G i j
        if gij == 0 then some acc2
        else
          let mult : ℚ := if i.1 == j.1 then gij else 2 * gij
          match addTermsRSparse tree canonKey M (eds i) (legs i) (eds j) (termsR j) [] with
          | none => none
          | some sp => some (addScaledSparse mult sp acc2)
      else some acc2) acc) (VecTree.zero 8)

private lemma foldlM_option_eval {α : Type*} (g : ℕ → ℝ)
    (step : VecTree ℚ 8 → α → Option (VecTree ℚ 8))
    (val : α → ℝ)
    (hstep : ∀ t a res, step t a = some res → res.eval g = t.eval g + val a) :
    ∀ (L : List α) (t res : VecTree ℚ 8),
      L.foldlM step t = some res → res.eval g = t.eval g + (L.map val).sum
  | [], t, res, h => by
    simp only [List.foldlM_nil, Option.pure_def, Option.some.injEq] at h
    subst h; simp
  | a :: rest, t, res, h => by
    simp only [List.foldlM_cons, Option.bind_eq_bind] at h
    cases h1 : step t a with
    | none => simp [h1] at h
    | some t' =>
      simp only [h1, Option.bind_some] at h
      have ih := foldlM_option_eval g step val hstep rest t' res h
      rw [ih, hstep t a t' h1, List.map_cons, List.sum_cons]; ring

private lemma block_sos_nonneg {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hM : M ≤ 256)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (blockOf : Fin q → ℕ) (outer : List (List (Fin q) × Int))
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (groups : Fin dim → List (List (Fin outer.length) × List (List (Fin 4))))
    (G : Fin dim → Fin dim → ℚ) (D : List ℚ) (Frows : List (List ℚ))
    (res : VecTree ℚ 8)
    (hvo : isValidOuter blockOf outer = true)
    (horb : ∀ j : Fin dim, checkOrbitGroups blockOf outer (legs j) (groups j) = true)
    (hldlt : checkBlockLDLT dim G D Frows = true)
    (hacc : accumBlockUpper tree canonKey M eds legs
      (fun j ↦ buildTermsR outer (groups j)) G = some res) :
    0 ≤ res.eval (fun i ↦ gval8 F (canonGraph i)) := by
  obtain ⟨H, hFH, χ, hχ, hgram_eq⟩ := outerYoung_exists blockOf outer hvo
  let gv (i j : Fin dim) : ℝ := gramVal F H χ (eds i) (legs i) (eds j) (legs j)
  let Gsym (i j : Fin dim) : ℚ := if i.1 ≤ j.1 then G i j else G j i
  have hgv_symm : ∀ i j : Fin dim, gv i j = gv j i := fun i j ↦
    gramVal_symm F H χ hχ (eds i) (legs i) (eds j) (legs j)
  have hGsym_symm : ∀ i j : Fin dim, Gsym i j = Gsym j i := fun i j ↦ by
    dsimp only [Gsym]; split_ifs with h1 h2
    · have : i = j := Fin.ext (by omega); subst this; rfl
    · rfl
    · rfl
    · omega
  have heval_res :
      res.eval (fun i ↦ gval8 F (canonGraph i))
        = ∑ i : Fin dim, ∑ j : Fin dim,
            if i.1 ≤ j.1 then (if i.1 = j.1 then (G i j : ℝ) else 2 * (G i j : ℝ)) * gv i j
            else 0 := by
    let gC (i : ℕ) : ℝ := gval8 F (canonGraph i)
    let innerStep (i : Fin dim) (acc2 : VecTree ℚ 8) (j : Fin dim) : Option (VecTree ℚ 8) :=
      if i.1 ≤ j.1 then
        let gij := G i j
        if gij == 0 then some acc2
        else
          let mult : ℚ := if i.1 == j.1 then gij else 2 * gij
          match addTermsRSparse tree canonKey M (eds i) (legs i) (eds j)
              (buildTermsR outer (groups j)) [] with
          | none => none
          | some sp => some (addScaledSparse mult sp acc2)
      else some acc2
    let innerVal (i j : Fin dim) : ℝ :=
      if i.1 ≤ j.1 then (if i.1 = j.1 then (G i j : ℝ) else 2 * (G i j : ℝ)) * gv i j else 0
    have hinner_step : ∀ (i : Fin dim) (t : VecTree ℚ 8) (j : Fin dim) (r : VecTree ℚ 8),
        innerStep i t j = some r → r.eval gC = t.eval gC + innerVal i j := by
      intro i t j r hr
      dsimp only [innerStep, innerVal] at hr ⊢
      by_cases hle : i.1 ≤ j.1
      · simp only [hle, ↓reduceIte] at hr ⊢
        by_cases hg0 : G i j = 0
        · have hbg : (G i j == 0) = true := beq_iff_eq.2 hg0
          simp only [hbg, ↓reduceIte, Option.some.injEq] at hr
          subst hr; simp [hg0]
        · have hbg : (G i j == 0) = false := beq_false_of_ne hg0
          simp only [hbg, Bool.false_eq_true, ↓reduceIte] at hr
          cases hsp : addTermsRSparse tree canonKey M (eds i) (legs i) (eds j)
              (buildTermsR outer (groups j)) [] with
          | none => simp [hsp] at hr
          | some sp =>
            simp only [hsp, Option.some.injEq] at hr; subst hr
            obtain ⟨hsp_lt, hsp_ev⟩ := addTermsRSparse_sound F tree canonGraph canonKey M
              hck hclen hcloop (eds i) (legs i) (eds j) (buildTermsR outer (groups j)) [] sp
              (by simp) hsp
            have hsp_lt256 : ∀ ic ∈ sp, ic.1 < 256 := fun ic hic ↦ by
              have := hsp_lt ic hic; omega
            rw [eval_addScaledSparse gC _ sp t hsp_lt256]
            have hsp_ev' : evalSparse gC sp
                = ((buildTermsR outer (groups j)).map fun vw ↦
                    (vw.2 : ℝ) * gval8 F (glueHalfGraphs (eds i) (legs i) (eds j) vw.1)).sum := by
              simpa [gC, evalSparse] using hsp_ev
            rw [hsp_ev', ← hgram_eq F (eds i) (legs i) (eds j) (legs j) (groups j) (horb j)]
            by_cases hij : i.1 = j.1
            · simp [hij, gv]
            · simp [hij, gv]
      · simp only [hle, ↓reduceIte, Option.some.injEq] at hr ⊢
        subst hr; ring
    have houter := foldlM_option_eval gC
      (fun acc i ↦ (List.finRange dim).foldlM (innerStep i) acc)
      (fun i ↦ ((List.finRange dim).map (innerVal i)).sum)
      (fun t i r hr ↦ foldlM_option_eval gC (innerStep i) (innerVal i) (hinner_step i)
        (List.finRange dim) t r hr)
      (List.finRange dim) (VecTree.zero 8) res hacc
    rw [houter, VecTree.eval_zero, zero_add]
    have hfin : ∀ (f : Fin dim → ℝ), ((List.finRange dim).map f).sum = ∑ i : Fin dim, f i := by
      intro f
      rw [← List.sum_toFinset _ (List.nodup_finRange dim)]
      have : (List.finRange dim).toFinset = Finset.univ := by ext x; simp
      rw [this]
    rw [hfin]
    refine Finset.sum_congr rfl fun i _ ↦ hfin (innerVal i)
  have hfull_eq_upper :
      (∑ i : Fin dim, ∑ j : Fin dim, (Gsym i j : ℝ) * gv i j)
        = ∑ i : Fin dim, ∑ j : Fin dim,
            if i.1 ≤ j.1 then (if i.1 = j.1 then (G i j : ℝ) else 2 * (G i j : ℝ)) * gv i j
            else 0 := by
    have hsplit : ∀ i j : Fin dim,
        (Gsym i j : ℝ) * gv i j
          = (if i.1 = j.1 then (G i j : ℝ) * gv i j else 0)
            + (if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
            + (if j.1 < i.1 then (G j i : ℝ) * gv j i else 0) := fun i j ↦ by
      dsimp only [Gsym]
      split_ifs <;> first | omega | (rw [hgv_symm i j]; ring)
    simp_rw [hsplit, Finset.sum_add_distrib]
    have hswap :
        (∑ i : Fin dim, ∑ j : Fin dim, if j.1 < i.1 then (G j i : ℝ) * gv j i else 0)
          = ∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then (G i j : ℝ) * gv i j else 0 := by
      rw [Finset.sum_comm]
    rw [hswap]
    have hcomb : ∀ i j : Fin dim,
        (if i.1 = j.1 then (G i j : ℝ) * gv i j else 0)
          + (if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
          + (if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
          = if i.1 ≤ j.1 then (if i.1 = j.1 then (G i j : ℝ) else 2 * (G i j : ℝ)) * gv i j
            else 0 := fun i j ↦ by
      split_ifs <;> first | omega | ring
    calc
      (∑ i : Fin dim, ∑ j : Fin dim, if i.1 = j.1 then (G i j : ℝ) * gv i j else 0)
          + (∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
          + (∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
          = ∑ i : Fin dim, ∑ j : Fin dim,
              ((if i.1 = j.1 then (G i j : ℝ) * gv i j else 0)
                + (if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)
                + (if i.1 < j.1 then (G i j : ℝ) * gv i j else 0)) := by
            simp_rw [Finset.sum_add_distrib]
      _ = _ := Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ hcomb i j
  rw [heval_res, ← hfull_eq_upper]
  unfold checkBlockLDLT at hldlt
  simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true] at hldlt
  obtain ⟨⟨_, hD_nn⟩, hG_eq⟩ := hldlt
  have hGsym_eq : ∀ i j : Fin dim,
      (Gsym i j : ℝ)
        = ∑ k : Fin D.length,
            (D.getD k.1 0 : ℝ) * ((Frows.getD k.1 []).getD i.1 0 : ℝ) *
              ((Frows.getD k.1 []).getD j.1 0 : ℝ) := fun i j ↦ by
    have hfinD : ∀ (f : Fin D.length → ℚ),
        ((List.finRange D.length).map f).sum = ∑ k : Fin D.length, f k := fun f ↦ by
      rw [← List.sum_toFinset _ (List.nodup_finRange D.length)]
      have : (List.finRange D.length).toFinset = Finset.univ := by ext x; simp
      rw [this]
    have hle_eq : ∀ a b : Fin dim, a.1 ≤ b.1 →
        G a b = ∑ k : Fin D.length,
          D.getD k.1 0 * (Frows.getD k.1 []).getD a.1 0 * (Frows.getD k.1 []).getD b.1 0 := by
      intro a b hab
      have h := hG_eq a (List.mem_finRange a) b (List.mem_finRange b)
      simp only [hab, ↓reduceIte, beq_iff_eq] at h
      rw [h, hfinD]
    dsimp only [Gsym]
    split_ifs with hab
    · rw [hle_eq i j hab]; push_cast; rfl
    · have hba : j.1 ≤ i.1 := by omega
      rw [hle_eq j i hba]; push_cast
      refine Finset.sum_congr rfl fun k _ ↦ by ring
  simp_rw [hGsym_eq, Finset.sum_mul]
  rw [Finset.sum_comm]
  have hswap2 :
      (∑ i : Fin dim, ∑ k : Fin D.length, ∑ j : Fin dim,
        (D.getD k.1 0 : ℝ) * ((Frows.getD k.1 []).getD i.1 0 : ℝ) *
          ((Frows.getD k.1 []).getD j.1 0 : ℝ) * gv i j)
      = ∑ k : Fin D.length, (D.getD k.1 0 : ℝ) *
          ∑ i : Fin dim, ∑ j : Fin dim,
            ((Frows.getD k.1 []).getD i.1 0 : ℝ) *
              ((Frows.getD k.1 []).getD j.1 0 : ℝ) * gv i j := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun k _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun i _ ↦ ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ ↦ by ring
  have hstep1 :
      (∑ j : Fin dim, ∑ i : Fin dim, ∑ k : Fin D.length,
        (D.getD k.1 0 : ℝ) * ((Frows.getD k.1 []).getD i.1 0 : ℝ) *
          ((Frows.getD k.1 []).getD j.1 0 : ℝ) * gv i j)
      = ∑ i : Fin dim, ∑ k : Fin D.length, ∑ j : Fin dim,
          (D.getD k.1 0 : ℝ) * ((Frows.getD k.1 []).getD i.1 0 : ℝ) *
            ((Frows.getD k.1 []).getD j.1 0 : ℝ) * gv i j := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ ↦ Finset.sum_comm
  rw [hstep1, hswap2]
  refine Finset.sum_nonneg fun k _ ↦ mul_nonneg ?_ ?_
  · have hdmem : D.getD k.1 0 ∈ D := by
      simp only [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem k.2, Option.getD_some]
      exact List.getElem_mem k.2
    exact_mod_cast hD_nn (D.getD k.1 0) hdmem
  · exact gramVal_quad_nonneg F H χ hχ eds legs (fun i ↦ ((Frows.getD k.1 []).getD i.1 0 : ℝ))

/-! #### Copositive-slack polynomial expansion and final `J4c_pow4_le_poly` assembly -/

private def mkSp4 (a b c d : Fin 3) : Fin 4 → Fin 3 := fun i ↦
  match i.1 with | 0 => a | 1 => b | 2 => c | _ => d

def allSp4List : List (Fin 4 → Fin 3) :=
  ([0, 1, 2] : List (Fin 3)).flatMap fun a ↦
    ([0, 1, 2] : List (Fin 3)).flatMap fun b ↦
      ([0, 1, 2] : List (Fin 3)).flatMap fun c ↦
        ([0, 1, 2] : List (Fin 3)).map fun d ↦ mkSp4 a b c d

lemma sum_sp4_eq_list (f : (Fin 4 → Fin 3) → ℝ) :
    (∑ sp4 : Fin 4 → Fin 3, f sp4) = (allSp4List.map f).sum := by
  let e : (Fin 4 → Fin 3) ≃ Fin 3 × Fin 3 × Fin 3 × Fin 3 :=
    { toFun := fun g ↦ (g 0, g 1, g 2, g 3)
      invFun := fun p ↦ mkSp4 p.1 p.2.1 p.2.2.1 p.2.2.2
      left_inv := fun g ↦ by
        funext i; fin_cases i <;> rfl
      right_inv := fun ⟨_, _, _, _⟩ ↦ rfl }
  rw [Fintype.sum_equiv e _ (fun p ↦ f (mkSp4 p.1 p.2.1 p.2.2.1 p.2.2.2))
    (fun g ↦ congrArg f (e.left_inv g).symm)]
  simp only [Fintype.sum_prod_type, Fin.sum_univ_three, allSp4List,
    List.flatMap_cons, List.flatMap_nil,
    List.map_cons, List.map_nil, List.append_nil, List.sum_cons, List.sum_nil,
    List.sum_append, List.map_append]
  ring

def polyQuadCoeffs (c : Fin 10 → ℚ) : Fin 6 → ℚ := fun i ↦
  match i.1 with
  | 0 => c 0 + c 3 / 10 + c 9 / 100
  | 1 => c 1 + c 2 / 3 + c 6 / 10 + c 8 / 30
  | 2 => 2 * c 2 / 3 + 9 * c 3 / 10 + c 8 / 15 + 9 * c 9 / 50
  | 3 => c 4 + c 5 / 3 + c 7 / 9
  | 4 => 2 * c 5 / 3 + 9 * c 6 / 10 + 4 * c 7 / 9 + 3 * c 8 / 10
  | _ => 4 * c 7 / 9 + 3 * c 8 / 5 + 81 * c 9 / 100

def evalPolyQuad (c : Fin 10 → ℚ) (M2 B2 Bt2 Ct2 : ℝ) : ℝ :=
  (c 0 : ℝ) * M2 ^ 2 + (c 1 : ℝ) * M2 * B2 + (c 2 : ℝ) * M2 * Bt2 + (c 3 : ℝ) * M2 * Ct2
  + (c 4 : ℝ) * B2 ^ 2 + (c 5 : ℝ) * B2 * Bt2 + (c 6 : ℝ) * B2 * Ct2
  + (c 7 : ℝ) * Bt2 ^ 2 + (c 8 : ℝ) * Bt2 * Ct2 + (c 9 : ℝ) * Ct2 ^ 2

lemma evalPolyQuad_eq_gval8 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (c : Fin 10 → ℚ) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    let k := polyQuadCoeffs c
    evalPolyQuad c M2 B2 Bt2 Ct2
      = (k 0 : ℝ) * gval8 F (disj44 e4H3 e4H3)
        + (k 1 : ℝ) * gval8 F (disj44 e4H3 e4H2)
        + (k 2 : ℝ) * gval8 F (disj44 e4H3 e4H1)
        + (k 3 : ℝ) * gval8 F (disj44 e4H2 e4H2)
        + (k 4 : ℝ) * gval8 F (disj44 e4H2 e4H1)
        + (k 5 : ℝ) * gval8 F (disj44 e4H1 e4H1) := by
  have hk0 : polyQuadCoeffs c 0 = c 0 + c 3 / 10 + c 9 / 100 := rfl
  have hk1 : polyQuadCoeffs c 1 = c 1 + c 2 / 3 + c 6 / 10 + c 8 / 30 := rfl
  have hk2 : polyQuadCoeffs c 2 = 2 * c 2 / 3 + 9 * c 3 / 10 + c 8 / 15 + 9 * c 9 / 50 := rfl
  have hk3 : polyQuadCoeffs c 3 = c 4 + c 5 / 3 + c 7 / 9 := rfl
  have hk4 : polyQuadCoeffs c 4 = 2 * c 5 / 3 + 9 * c 6 / 10 + 4 * c 7 / 9 + 3 * c 8 / 10 := rfl
  have hk5 : polyQuadCoeffs c 5 = 4 * c 7 / 9 + 3 * c 8 / 5 + 81 * c 9 / 100 := rfl
  dsimp only [evalPolyQuad]
  rw [hk0, hk1, hk2, hk3, hk4, hk5,
    hF.a1_add_two_a2_sub_a3_eq_invH2, hF.a1Param_eq_invH3,
    hF.a2Param_eq_invH2_invH1, hF.a3Param_eq_invH3_invH1,
    gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44, gval8_disj44,
    gsum_e4H3, gsum_e4H2, gsum_e4H1]
  push_cast
  ring

def cpJ4c : Fin 10 → ℚ := fun i ↦
  match i.1 with
  | 0 => 8 | 1 => 2 | 2 => 2 | 3 => 22400 | 4 => 4
  | 5 => 16 | 6 => 4 | 7 => 650 | 8 => 8 | _ => 180

private def buildRhsTree (tree : KeyTree8) (canonKey : ℕ → ℕ) (M : ℕ)
    (s : Fin 10 → ℚ) : Option (VecTree ℚ 8) :=
  let c : Fin 10 → ℚ := fun i ↦ cpJ4c i - s i
  let k := polyQuadCoeffs c
  let polyTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
    [ (k 0, disj44 e4H3 e4H3), (k 1, disj44 e4H3 e4H2), (k 2, disj44 e4H3 e4H1),
      (k 3, disj44 e4H2 e4H2), (k 4, disj44 e4H2 e4H1), (k 5, disj44 e4H1 e4H1) ]
  let j4cTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
    (allSp4List.map fun sp4 ↦ (-(4 / 3 : ℚ), bt4Edges sp4 pDisc4)) ++
    (allSp4List.map fun sp4 ↦ (-(128 / 3 : ℚ), bt4Edges sp4 pH34)) ++
    (allSp4List.map fun sp4 ↦ (-(48 : ℚ), bt4Edges sp4 pH24)) ++
    (allSp4List.map fun sp4 ↦ (-(192 : ℚ), bt4Edges sp4 pH14))
  (polyTerms ++ j4cTerms).foldlM
    (fun acc we ↦ checkAddGraph8 tree canonKey M acc we.1 we.2) (VecTree.zero 8)

private lemma eval_buildRhsTree {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hM : M ≤ 256)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (s : Fin 10 → ℚ) (rhsT : VecTree ℚ 8)
    (hrhs : buildRhsTree tree canonKey M s = some rhsT) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    rhsT.eval (fun i ↦ gval8 F (canonGraph i))
      = evalPolyQuad (fun i ↦ cpJ4c i - s i) M2 B2 Bt2 Ct2
        - gaussE d (J4c (gaussE d) F ^ 4) := by
  dsimp only
  unfold buildRhsTree at hrhs
  have hfold := foldlM_option_eval (fun i ↦ gval8 F (canonGraph i))
    (fun acc (we : ℚ × List (Fin 8 × Fin 8)) ↦ checkAddGraph8 tree canonKey M acc we.1 we.2)
    (fun we ↦ (we.1 : ℝ) * gval8 F we.2)
    (fun t we res hok ↦ checkAddGraph8_sound F tree canonGraph canonKey M hM hck hclen hcloop
      t res we.1 we.2 hok)
    _ (VecTree.zero 8) rhsT hrhs
  rw [hfold, VecTree.eval_zero, zero_add]
  rw [evalPolyQuad_eq_gval8 hF, J4c_pow4_eq_gval8 hF]
  simp only [List.map_append, List.sum_append, List.map_cons, List.sum_cons, List.map_nil,
    List.sum_nil, List.map_map, Function.comp_def, add_zero]
  simp only [List.sum_map_mul_left, ← sum_sp4_eq_list]
  push_cast
  ring

private lemma j4c_pow4_le_poly_of_cert {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (tree : KeyTree8) (canonGraph : ℕ → List (Fin 8 × Fin 8)) (canonKey : ℕ → ℕ) (M : ℕ)
    (hM : M ≤ 256)
    (hck : ∀ i < M, canonKey i = graphKey8 (canonGraph i))
    (hclen : ∀ i < M, (canonGraph i).length < 32)
    (hcloop : ∀ i < M, ∀ e ∈ canonGraph i, e.1 ≠ e.2)
    (s : Fin 10 → ℚ) (rhsT : VecTree ℚ 8) (blockTrees : List (VecTree ℚ 8))
    (hslack : ∀ i : Fin 10, 0 ≤ s i)
    (hrhs : buildRhsTree tree canonKey M s = some rhsT)
    (hblks : ∀ t ∈ blockTrees, 0 ≤ t.eval (fun i ↦ gval8 F (canonGraph i)))
    (heq : blockTrees.foldl VecTree.add (VecTree.zero 8) = rhsT) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ 8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
        + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
        + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := by
  dsimp only
  let gC : ℕ → ℝ := fun i ↦ gval8 F (canonGraph i)
  have hfold_nn : ∀ (L : List (VecTree ℚ 8)) (acc : VecTree ℚ 8),
      0 ≤ acc.eval gC → (∀ t ∈ L, 0 ≤ t.eval gC) → 0 ≤ (L.foldl VecTree.add acc).eval gC := by
    intro L
    induction L with
    | nil => intro acc hacc _; exact hacc
    | cons hd tl ih =>
      intro acc hacc hall
      simp only [List.foldl_cons]
      refine ih (acc.add hd) ?_ (fun t ht ↦ hall t (List.mem_cons_of_mem _ ht))
      rw [VecTree.eval_add]
      exact add_nonneg hacc (hall hd (List.mem_cons_self ..))
  have hrhs_nn : 0 ≤ rhsT.eval gC := by
    rw [← heq]
    exact hfold_nn blockTrees (VecTree.zero 8) (by rw [VecTree.eval_zero]) hblks
  have hev := eval_buildRhsTree hF tree canonGraph canonKey M hM hck hclen hcloop s rhsT hrhs
  change rhsT.eval gC = _ at hev
  rw [hev] at hrhs_nn
  set M2 := a1Param F / 32
  set B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
  set Bt2 := a2Param F / 216
  set Ct2 := a3Param F / 320
  have hM2_nn : 0 ≤ M2 := by
    dsimp only [M2]; rw [hF.a1Param_eq_invH3]; linarith [invH3_nonneg (F := F)]
  have hB2_nn : 0 ≤ B2 := by
    dsimp only [B2]; linarith [hF.a1_add_two_a2_sub_a3_nonneg]
  have hBt2_nn : 0 ≤ Bt2 := by
    dsimp only [Bt2]; linarith [gE_u4cP_sq (F := F), gaussE_sq_nonneg (d := d) (u4cP F)]
  have hCt2_nn : 0 ≤ Ct2 := by
    dsimp only [Ct2]; linarith [gE_u6cP_sq (F := F), gaussE_sq_nonneg (d := d) (u6cP F)]
  have hsR : ∀ i : Fin 10, (0 : ℝ) ≤ (s i : ℝ) := fun i ↦ by exact_mod_cast hslack i
  have hslack_nn : 0 ≤ evalPolyQuad s M2 B2 Bt2 Ct2 := by
    unfold evalPolyQuad
    have h0 := hsR 0; have h1 := hsR 1; have h2 := hsR 2; have h3 := hsR 3; have h4 := hsR 4
    have h5 := hsR 5; have h6 := hsR 6; have h7 := hsR 7; have h8 := hsR 8; have h9 := hsR 9
    positivity
  have hsplit : evalPolyQuad cpJ4c M2 B2 Bt2 Ct2
      = evalPolyQuad (fun i ↦ cpJ4c i - s i) M2 B2 Bt2 Ct2 + evalPolyQuad s M2 B2 Bt2 Ct2 := by
    unfold evalPolyQuad; push_cast; ring
  have hcp_eq : evalPolyQuad cpJ4c M2 B2 Bt2 Ct2
      = 8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
        + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
        + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := by
    unfold evalPolyQuad cpJ4c; norm_num
  linarith


/-! #### Fast binary-tree tables, 232 canonical graphs, `RawNode`, `checkPairGo`, and `IVec` -/

def canonGraph232 (idx : ℕ) : List (Fin 8 × Fin 8) :=
  match idx with
  | 0 =>
    [(0, 6), (0, 7), (0, 7), (0, 7), (1, 6), (1, 6), (1, 6), (1, 7),
     (2, 4), (2, 5), (2, 5), (2, 5), (3, 4), (3, 4), (3, 4), (3, 5)]
  | 1 =>
    [(0, 6), (0, 7), (0, 7), (0, 7), (1, 5), (1, 6), (1, 6), (1, 6),
     (2, 4), (2, 5), (2, 5), (2, 5), (3, 4), (3, 4), (3, 4), (3, 7)]
  | 2 =>
    [(0, 6), (0, 6), (0, 7), (0, 7), (1, 6), (1, 6), (1, 7), (1, 7),
     (2, 4), (2, 4), (2, 5), (2, 5), (3, 4), (3, 4), (3, 5), (3, 5)]
  | 3 =>
    [(0, 6), (0, 6), (0, 7), (0, 7), (1, 5), (1, 5), (1, 7), (1, 7),
     (2, 4), (2, 4), (2, 6), (2, 6), (3, 4), (3, 4), (3, 5), (3, 5)]
  | 4 =>
    [(0, 6), (0, 6), (0, 7), (0, 7), (1, 5), (1, 5), (1, 7), (1, 7),
     (2, 3), (2, 3), (2, 4), (2, 4), (3, 4), (3, 4), (5, 6), (5, 6)]
  | 5 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 5), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 4), (2, 5), (2, 5), (3, 4), (3, 4), (3, 7), (4, 6)]
  | 6 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 4), (2, 5), (2, 5), (2, 7), (3, 4), (3, 4), (3, 5), (3, 6)]
  | 7 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 4), (2, 5), (2, 5), (2, 6), (3, 4), (3, 4), (3, 5), (3, 7)]
  | 8 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 5), (2, 7), (3, 4), (3, 4), (3, 6), (4, 5)]
  | 9 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 5), (2, 7), (3, 4), (3, 4), (3, 5), (4, 6)]
  | 10 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 5), (2, 6), (3, 4), (3, 4), (3, 7), (4, 5)]
  | 11 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 5), (2, 6), (3, 4), (3, 4), (3, 5), (4, 7)]
  | 12 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 4), (2, 5), (2, 5), (3, 4), (3, 4), (3, 5), (6, 7)]
  | 13 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 6), (1, 6), (1, 7),
     (2, 3), (2, 3), (2, 5), (2, 6), (3, 4), (3, 7), (4, 5), (4, 5)]
  | 14 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 5), (1, 6), (1, 6),
     (2, 3), (2, 4), (2, 5), (2, 5), (3, 4), (3, 4), (3, 7), (6, 7)]
  | 15 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 4), (1, 4), (1, 5), (1, 6),
     (2, 3), (2, 3), (2, 4), (2, 7), (3, 4), (3, 7), (5, 6), (5, 6)]
  | 16 =>
    [(0, 5), (0, 6), (0, 7), (0, 7), (1, 2), (1, 3), (1, 4), (1, 4),
     (2, 3), (2, 3), (2, 4), (3, 4), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 17 =>
    [(0, 5), (0, 5), (0, 5), (0, 7), (1, 4), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 3), (2, 7), (3, 6), (4, 6), (5, 6), (6, 7)]
  | 18 =>
    [(0, 5), (0, 5), (0, 5), (0, 7), (1, 4), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 3), (2, 6), (3, 6), (4, 7), (5, 6), (6, 7)]
  | 19 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 4), (1, 5), (1, 6), (1, 7),
     (2, 4), (2, 5), (2, 6), (2, 7), (3, 4), (3, 5), (3, 6), (3, 7)]
  | 20 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 4), (1, 5), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 6), (2, 7), (3, 4), (3, 6), (3, 7), (4, 5)]
  | 21 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 3), (1, 5), (1, 6), (1, 7),
     (2, 3), (2, 4), (2, 6), (2, 7), (3, 5), (3, 7), (4, 5), (4, 6)]
  | 22 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 3), (1, 5), (1, 6), (1, 7),
     (2, 3), (2, 4), (2, 6), (2, 7), (3, 4), (3, 5), (4, 5), (6, 7)]
  | 23 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 2), (1, 3), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 7), (3, 4), (3, 7), (4, 5), (4, 6), (5, 6)]
  | 24 =>
    [(0, 4), (0, 5), (0, 6), (0, 7), (1, 2), (1, 3), (1, 6), (1, 7),
     (2, 3), (2, 5), (2, 7), (3, 4), (3, 6), (4, 5), (4, 6), (5, 7)]
  | 25 =>
    [(0, 4), (0, 5), (0, 5), (0, 7), (1, 3), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 5), (2, 7), (3, 6), (4, 6), (5, 6), (6, 7)]
  | 26 =>
    [(0, 4), (0, 5), (0, 5), (0, 7), (1, 3), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 5), (2, 6), (3, 7), (4, 6), (5, 6), (6, 7)]
  | 27 =>
    [(0, 4), (0, 5), (0, 5), (0, 7), (1, 3), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 5), (2, 6), (3, 6), (4, 7), (5, 6), (6, 7)]
  | 28 =>
    [(0, 4), (0, 5), (0, 5), (0, 7), (1, 3), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 5), (2, 6), (3, 6), (4, 6), (5, 7), (6, 7)]
  | 29 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 6), (2, 7), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 30 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 6), (2, 7), (3, 5), (3, 7), (4, 5), (4, 6), (6, 7), (6, 7)]
  | 31 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 6), (2, 7), (3, 4), (3, 5), (4, 7), (5, 6), (6, 7), (6, 7)]
  | 32 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 5), (2, 7), (3, 4), (3, 7), (4, 6), (5, 6), (6, 7), (6, 7)]
  | 33 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 5), (2, 7), (3, 4), (3, 6), (4, 7), (5, 6), (6, 7), (6, 7)]
  | 34 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 5), (2, 7), (3, 4), (3, 6), (4, 6), (5, 7), (6, 7), (6, 7)]
  | 35 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 3), (2, 7), (3, 7), (4, 5), (4, 6), (5, 6), (6, 7), (6, 7)]
  | 36 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 3), (2, 7), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 37 =>
    [(0, 4), (0, 4), (0, 5), (0, 5), (1, 2), (1, 2), (1, 3), (1, 3),
     (2, 3), (2, 7), (3, 6), (4, 5), (4, 7), (5, 6), (6, 7), (6, 7)]
  | 38 =>
    [(0, 3), (0, 5), (0, 5), (0, 7), (1, 2), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 6), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 39 =>
    [(0, 3), (0, 5), (0, 5), (0, 7), (1, 2), (1, 4), (1, 4), (1, 6),
     (2, 3), (2, 3), (2, 7), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 40 =>
    [(0, 3), (0, 5), (0, 5), (0, 7), (1, 2), (1, 4), (1, 4), (1, 6),
     (2, 3), (2, 3), (2, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 41 =>
    [(0, 3), (0, 4), (0, 5), (0, 5), (1, 2), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 7), (3, 6), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 42 =>
    [(0, 3), (0, 4), (0, 5), (0, 5), (1, 2), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 6), (3, 7), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 43 =>
    [(0, 3), (0, 4), (0, 5), (0, 5), (1, 2), (1, 4), (1, 4), (1, 7),
     (2, 3), (2, 3), (2, 6), (3, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 44 =>
    [(0, 3), (0, 3), (0, 7), (0, 7), (1, 2), (1, 2), (1, 6), (1, 6),
     (2, 5), (2, 5), (3, 4), (3, 4), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 45 =>
    [(0, 3), (0, 3), (0, 7), (0, 7), (1, 2), (1, 2), (1, 6), (1, 6),
     (2, 5), (2, 5), (3, 4), (3, 4), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 46 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 6), (1, 7),
     (2, 4), (2, 5), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 47 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 6), (1, 7),
     (2, 4), (2, 5), (3, 4), (3, 5), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 48 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 5), (1, 7),
     (2, 4), (2, 6), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 49 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 5), (1, 7),
     (2, 4), (2, 6), (3, 4), (3, 5), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 50 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 5), (1, 7),
     (2, 4), (2, 5), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 51 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 5), (1, 7),
     (2, 4), (2, 5), (3, 4), (3, 6), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 52 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 4), (1, 6),
     (2, 4), (2, 5), (3, 4), (3, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 53 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 4), (1, 5),
     (2, 4), (2, 5), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 54 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 4), (1, 5),
     (2, 4), (2, 5), (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 55 =>
    [(0, 3), (0, 3), (0, 6), (0, 7), (1, 2), (1, 2), (1, 4), (1, 5),
     (2, 4), (2, 5), (3, 4), (3, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 56 =>
    [(0, 3), (0, 3), (0, 5), (0, 6), (1, 2), (1, 2), (1, 4), (1, 7),
     (2, 4), (2, 6), (3, 4), (3, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 57 =>
    [(0, 3), (0, 3), (0, 5), (0, 6), (1, 2), (1, 2), (1, 4), (1, 6),
     (2, 4), (2, 5), (3, 4), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 58 =>
    [(0, 3), (0, 3), (0, 5), (0, 5), (1, 2), (1, 2), (1, 4), (1, 4),
     (2, 3), (2, 7), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 59 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 4), (1, 5), (1, 6), (1, 6),
     (2, 3), (2, 5), (2, 5), (2, 6), (3, 7), (4, 7), (5, 7), (6, 7)]
  | 60 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 2), (1, 5), (1, 6), (1, 6),
     (2, 5), (2, 5), (2, 6), (3, 4), (3, 7), (4, 7), (5, 7), (6, 7)]
  | 61 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 2), (1, 5), (1, 6), (1, 6),
     (2, 4), (2, 5), (2, 5), (3, 6), (3, 7), (4, 7), (5, 7), (6, 7)]
  | 62 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 2), (1, 4), (1, 6), (1, 6),
     (2, 3), (2, 5), (2, 5), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 63 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 2), (1, 2), (1, 5), (1, 6),
     (2, 3), (2, 4), (3, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 64 =>
    [(0, 3), (0, 3), (0, 4), (0, 4), (1, 2), (1, 2), (1, 4), (1, 6),
     (2, 3), (2, 5), (3, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 65 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 7),
     (2, 7), (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 6), (5, 6)]
  | 66 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 7),
     (2, 6), (3, 6), (4, 5), (4, 5), (4, 7), (4, 7), (5, 6), (5, 6)]
  | 67 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 7),
     (2, 6), (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 68 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 6), (3, 7), (4, 5), (4, 5), (4, 7), (4, 7), (5, 6), (5, 6)]
  | 69 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 70 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 5), (3, 4), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7)]
  | 71 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 5), (3, 4), (4, 6), (4, 6), (4, 7), (5, 6), (5, 7), (5, 7)]
  | 72 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 5), (3, 4), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 73 =>
    [(0, 3), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 5), (3, 4), (4, 5), (4, 6), (4, 6), (5, 7), (5, 7), (6, 7)]
  | 74 =>
    [(0, 3), (0, 3), (0, 3), (0, 6), (1, 2), (1, 2), (1, 2), (1, 5),
     (2, 7), (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 7), (6, 7)]
  | 75 =>
    [(0, 3), (0, 3), (0, 3), (0, 6), (1, 2), (1, 2), (1, 2), (1, 5),
     (2, 4), (3, 4), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 76 =>
    [(0, 3), (0, 3), (0, 3), (0, 6), (1, 2), (1, 2), (1, 2), (1, 4),
     (2, 4), (3, 5), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 77 =>
    [(0, 3), (0, 3), (0, 3), (0, 5), (1, 2), (1, 2), (1, 2), (1, 7),
     (2, 7), (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 6), (6, 7)]
  | 78 =>
    [(0, 3), (0, 3), (0, 3), (0, 4), (1, 2), (1, 2), (1, 2), (1, 7),
     (2, 6), (3, 6), (4, 5), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 79 =>
    [(0, 3), (0, 3), (0, 3), (0, 4), (1, 2), (1, 2), (1, 2), (1, 6),
     (2, 6), (3, 7), (4, 5), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 80 =>
    [(0, 2), (0, 3), (0, 4), (0, 4), (1, 4), (1, 5), (1, 5), (1, 7),
     (2, 3), (2, 3), (2, 7), (3, 6), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 81 =>
    [(0, 2), (0, 3), (0, 4), (0, 4), (1, 4), (1, 5), (1, 5), (1, 7),
     (2, 3), (2, 3), (2, 6), (3, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 82 =>
    [(0, 2), (0, 3), (0, 4), (0, 4), (1, 3), (1, 3), (1, 4), (1, 7),
     (2, 5), (2, 5), (2, 7), (3, 6), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 83 =>
    [(0, 2), (0, 3), (0, 4), (0, 4), (1, 3), (1, 3), (1, 4), (1, 7),
     (2, 5), (2, 5), (2, 6), (3, 7), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 84 =>
    [(0, 2), (0, 3), (0, 4), (0, 4), (1, 3), (1, 3), (1, 4), (1, 7),
     (2, 5), (2, 5), (2, 6), (3, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 85 =>
    [(0, 2), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 3), (1, 7),
     (2, 6), (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 86 =>
    [(0, 2), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 3), (1, 6),
     (2, 7), (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 87 =>
    [(0, 2), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 3), (1, 6),
     (2, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 88 =>
    [(0, 2), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 3), (1, 6),
     (2, 5), (3, 4), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 89 =>
    [(0, 2), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (1, 3),
     (4, 6), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (5, 7)]
  | 90 =>
    [(0, 2), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (1, 3),
     (4, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 91 =>
    [(0, 2), (0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (1, 3),
     (4, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 92 =>
    [(0, 1), (0, 5), (0, 5), (0, 5), (1, 4), (1, 4), (1, 4), (2, 3),
     (2, 3), (2, 3), (2, 7), (3, 7), (4, 6), (5, 6), (6, 7), (6, 7)]
  | 93 =>
    [(0, 1), (0, 5), (0, 5), (0, 5), (1, 4), (1, 4), (1, 4), (2, 3),
     (2, 3), (2, 3), (2, 7), (3, 6), (4, 7), (5, 6), (6, 7), (6, 7)]
  | 94 =>
    [(0, 1), (0, 3), (0, 5), (0, 5), (1, 2), (1, 4), (1, 4), (2, 3),
     (2, 3), (2, 7), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 95 =>
    [(0, 1), (0, 3), (0, 5), (0, 5), (1, 2), (1, 3), (1, 3), (2, 4),
     (2, 4), (2, 7), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 96 =>
    [(0, 1), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 6), (2, 4),
     (2, 5), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 97 =>
    [(0, 1), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 5), (2, 4),
     (2, 6), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 98 =>
    [(0, 1), (0, 3), (0, 3), (0, 7), (1, 2), (1, 2), (1, 5), (2, 4),
     (2, 5), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 99 =>
    [(0, 1), (0, 3), (0, 3), (0, 5), (1, 2), (1, 2), (1, 5), (2, 4),
     (2, 7), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 100 =>
    [(0, 1), (0, 3), (0, 3), (0, 5), (1, 2), (1, 2), (1, 4), (2, 6),
     (2, 7), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 101 =>
    [(0, 1), (0, 3), (0, 3), (0, 5), (1, 2), (1, 2), (1, 4), (2, 5),
     (2, 7), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 102 =>
    [(0, 1), (0, 3), (0, 3), (0, 5), (1, 2), (1, 2), (1, 4), (2, 4),
     (2, 7), (3, 5), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 103 =>
    [(0, 1), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 7),
     (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 104 =>
    [(0, 1), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 7), (4, 7), (5, 6), (5, 6), (6, 7)]
  | 105 =>
    [(0, 1), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 106 =>
    [(0, 1), (0, 3), (0, 3), (0, 3), (1, 2), (1, 2), (1, 2), (2, 5),
     (3, 4), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 107 =>
    [(0, 1), (0, 2), (0, 5), (0, 5), (1, 4), (1, 4), (1, 7), (2, 3),
     (2, 3), (2, 6), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 108 =>
    [(0, 1), (0, 2), (0, 5), (0, 5), (1, 2), (1, 4), (1, 4), (2, 3),
     (2, 3), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 109 =>
    [(0, 1), (0, 2), (0, 5), (0, 5), (1, 2), (1, 2), (1, 7), (2, 6),
     (3, 4), (3, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 110 =>
    [(0, 1), (0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 7), (2, 6),
     (3, 4), (3, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 111 =>
    [(0, 1), (0, 2), (0, 3), (0, 3), (1, 2), (1, 2), (1, 3), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 112 =>
    [(0, 1), (0, 1), (0, 6), (0, 6), (1, 5), (1, 5), (2, 3), (2, 3),
     (2, 4), (2, 4), (3, 6), (3, 7), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 113 =>
    [(0, 1), (0, 1), (0, 6), (0, 6), (1, 5), (1, 5), (2, 3), (2, 3),
     (2, 4), (2, 4), (3, 4), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 114 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 5), (2, 6),
     (2, 7), (3, 5), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (6, 7)]
  | 115 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 5), (2, 6),
     (2, 7), (3, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 116 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 5), (2, 6),
     (2, 7), (3, 4), (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 117 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 5), (2, 6),
     (2, 7), (3, 4), (3, 5), (3, 7), (4, 6), (4, 7), (5, 6), (6, 7)]
  | 118 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 3), (2, 6),
     (2, 7), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 119 =>
    [(0, 1), (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 3), (2, 6),
     (2, 7), (3, 5), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (6, 7)]
  | 120 =>
    [(0, 1), (0, 1), (0, 4), (0, 4), (1, 2), (1, 2), (2, 3), (2, 7),
     (3, 5), (3, 5), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 121 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 5), (1, 6), (2, 3), (2, 4),
     (2, 6), (2, 6), (3, 7), (4, 5), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 122 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 3), (1, 6), (2, 4), (2, 5),
     (2, 6), (2, 6), (3, 7), (4, 5), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 123 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 7), (2, 4), (2, 4),
     (2, 7), (3, 5), (3, 6), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 124 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 7), (2, 4), (2, 4),
     (2, 6), (3, 5), (3, 7), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 125 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 7), (2, 4), (2, 4),
     (2, 6), (3, 5), (3, 6), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 126 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 6), (2, 5), (2, 6),
     (2, 6), (3, 4), (3, 7), (4, 5), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 127 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 6), (2, 4), (2, 5),
     (2, 5), (3, 5), (3, 7), (4, 6), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 128 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 6), (2, 3), (2, 5),
     (2, 5), (3, 7), (4, 5), (4, 6), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 129 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 3), (2, 5), (2, 6),
     (2, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 130 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 131 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 5), (3, 7), (4, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6)]
  | 132 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7)]
  | 133 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 5), (4, 7), (4, 7), (5, 6), (5, 6), (6, 7)]
  | 134 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 135 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 5), (4, 5), (4, 7), (5, 6), (6, 7), (6, 7)]
  | 136 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 5), (2, 5),
     (3, 4), (3, 4), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7), (6, 7)]
  | 137 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7)]
  | 138 =>
    [(0, 1), (0, 1), (0, 3), (0, 3), (1, 2), (1, 2), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 139 =>
    [(0, 1), (0, 1), (0, 2), (0, 4), (1, 2), (1, 3), (2, 6), (2, 7),
     (3, 5), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 140 =>
    [(0, 1), (0, 1), (0, 2), (0, 4), (1, 2), (1, 3), (2, 6), (2, 7),
     (3, 4), (3, 5), (3, 7), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 141 =>
    [(0, 1), (0, 1), (0, 2), (0, 4), (1, 2), (1, 3), (2, 4), (2, 7),
     (3, 5), (3, 6), (3, 7), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 142 =>
    [(0, 1), (0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 143 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 7), (1, 7), (2, 6), (2, 6),
     (3, 4), (3, 4), (3, 5), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 144 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 7), (1, 7), (2, 6), (2, 6),
     (3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 145 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 6), (1, 7), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 5), (3, 6), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 146 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 6), (1, 7), (2, 5), (2, 6),
     (3, 4), (3, 4), (3, 5), (3, 7), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 147 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 5), (1, 6), (2, 5), (2, 6),
     (3, 4), (3, 4), (3, 6), (3, 7), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 148 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 5), (1, 6), (2, 3), (2, 4),
     (3, 6), (3, 6), (3, 7), (4, 5), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 149 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 5), (1, 6), (2, 3), (2, 4),
     (3, 5), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 150 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 5), (1, 6), (2, 3), (2, 4),
     (3, 4), (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 151 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 5), (1, 6), (2, 3), (2, 4),
     (3, 4), (3, 4), (3, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 152 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 4), (1, 4), (2, 3), (2, 3),
     (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 153 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 3), (1, 5), (2, 3), (2, 4),
     (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 154 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 7), (2, 7), (3, 4),
     (3, 4), (3, 5), (3, 6), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 155 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 7), (2, 6), (3, 4),
     (3, 4), (3, 5), (3, 7), (4, 5), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 156 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 6), (2, 5), (3, 4),
     (3, 6), (3, 6), (3, 7), (4, 5), (4, 5), (4, 7), (5, 7), (6, 7)]
  | 157 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 4), (2, 3), (3, 5),
     (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 158 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2), (3, 5), (3, 6),
     (3, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 159 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2), (3, 4), (3, 5),
     (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 160 =>
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2), (3, 4), (3, 4),
     (3, 5), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7), (6, 7)]
  | 161 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 7), (2, 3), (2, 3), (2, 5),
     (2, 5), (3, 4), (3, 6), (4, 5), (4, 6), (4, 6), (5, 7), (6, 7)]
  | 162 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 7), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 6), (3, 6), (4, 5), (4, 5), (5, 6), (5, 7), (6, 7)]
  | 163 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 7), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 4), (3, 6), (4, 5), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 164 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 4), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 7), (4, 6), (5, 6), (6, 7)]
  | 165 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 4), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 6), (4, 7), (5, 6), (6, 7)]
  | 166 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 4), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 6), (4, 6), (5, 7), (6, 7)]
  | 167 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 3), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 168 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 3), (2, 4), (2, 5),
     (2, 5), (3, 4), (3, 4), (3, 7), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 169 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 3), (2, 3), (2, 5),
     (2, 5), (3, 4), (3, 4), (4, 7), (4, 7), (5, 6), (5, 6), (6, 7)]
  | 170 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 3), (2, 3), (2, 5),
     (2, 5), (3, 4), (3, 4), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 171 =>
    [(0, 1), (0, 1), (0, 1), (0, 7), (1, 6), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 4), (3, 4), (5, 6), (5, 6), (5, 7), (5, 7), (6, 7)]
  | 172 =>
    [(0, 1), (0, 1), (0, 1), (0, 6), (1, 6), (2, 4), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 7), (4, 7), (5, 6), (6, 7)]
  | 173 =>
    [(0, 1), (0, 1), (0, 1), (0, 6), (1, 6), (2, 3), (2, 5), (2, 5),
     (2, 7), (3, 4), (3, 4), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 174 =>
    [(0, 1), (0, 1), (0, 1), (0, 6), (1, 6), (2, 3), (2, 4), (2, 5),
     (2, 5), (3, 4), (3, 4), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 175 =>
    [(0, 1), (0, 1), (0, 1), (0, 6), (1, 5), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 176 =>
    [(0, 1), (0, 1), (0, 1), (0, 6), (1, 5), (2, 3), (2, 3), (2, 3),
     (2, 7), (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 7), (6, 7)]
  | 177 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 5), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 178 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 6), (2, 6), (2, 7),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 5), (4, 7), (5, 6), (6, 7)]
  | 179 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 5), (2, 5), (2, 7),
     (2, 7), (3, 4), (3, 4), (3, 6), (3, 6), (4, 7), (5, 6), (6, 7)]
  | 180 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 5), (2, 5), (2, 7),
     (2, 7), (3, 4), (3, 4), (3, 6), (3, 6), (4, 6), (5, 7), (6, 7)]
  | 181 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 7),
     (2, 7), (3, 6), (3, 6), (4, 5), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 182 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 6),
     (2, 7), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 183 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 6),
     (2, 7), (3, 4), (3, 6), (4, 5), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 184 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 6),
     (2, 7), (3, 4), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 185 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 6),
     (2, 6), (3, 4), (3, 4), (4, 7), (5, 6), (5, 7), (5, 7), (6, 7)]
  | 186 =>
    [(0, 1), (0, 1), (0, 1), (0, 5), (1, 4), (2, 3), (2, 3), (2, 5),
     (2, 7), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 187 =>
    [(0, 1), (0, 1), (0, 1), (0, 4), (1, 4), (2, 6), (2, 6), (2, 7),
     (2, 7), (3, 4), (3, 4), (3, 5), (3, 5), (5, 6), (5, 7), (6, 7)]
  | 188 =>
    [(0, 1), (0, 1), (0, 1), (0, 4), (1, 4), (2, 3), (2, 3), (2, 6),
     (2, 6), (3, 5), (3, 5), (4, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 189 =>
    [(0, 1), (0, 1), (0, 1), (0, 4), (1, 4), (2, 3), (2, 3), (2, 5),
     (2, 7), (3, 5), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 190 =>
    [(0, 1), (0, 1), (0, 1), (0, 4), (1, 3), (2, 5), (2, 5), (2, 6),
     (2, 6), (3, 4), (3, 4), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 191 =>
    [(0, 1), (0, 1), (0, 1), (0, 4), (1, 3), (2, 3), (2, 3), (2, 5),
     (2, 5), (3, 7), (4, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 192 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 7), (2, 5), (2, 5), (2, 6),
     (2, 6), (3, 4), (3, 4), (3, 7), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 193 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 7), (2, 4), (2, 4), (2, 5),
     (2, 5), (3, 6), (3, 6), (3, 7), (4, 5), (4, 6), (5, 7), (6, 7)]
  | 194 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 7), (2, 4), (2, 4), (2, 5),
     (2, 5), (3, 5), (3, 6), (3, 6), (4, 6), (4, 7), (5, 7), (6, 7)]
  | 195 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 7), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 7), (4, 5), (4, 6), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 196 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 7), (2, 3), (2, 3), (2, 4),
     (2, 4), (3, 6), (4, 5), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 197 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 6), (2, 7), (2, 7),
     (3, 5), (3, 6), (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 7)]
  | 198 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 6), (2, 7), (2, 7),
     (3, 5), (3, 5), (3, 6), (4, 5), (4, 6), (4, 6), (4, 7), (5, 7)]
  | 199 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 5), (3, 5), (4, 6), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 200 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 5), (3, 5), (4, 5), (4, 6), (4, 6), (5, 7), (6, 7)]
  | 201 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 5), (2, 6), (2, 7),
     (3, 4), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 202 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 5), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 203 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 3), (2, 7), (2, 7),
     (3, 6), (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 204 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 3), (2, 6), (2, 7),
     (3, 4), (3, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 205 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 3), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7)]
  | 206 =>
    [(0, 1), (0, 1), (0, 1), (0, 3), (1, 2), (2, 3), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 207 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 6), (2, 5), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 208 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 6), (2, 4), (2, 4), (2, 7),
     (3, 4), (3, 5), (3, 5), (3, 7), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 209 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 6), (2, 4), (2, 4), (2, 7),
     (3, 4), (3, 5), (3, 5), (3, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 210 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 6), (2, 4), (2, 4), (2, 6),
     (3, 4), (3, 5), (3, 5), (3, 7), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 211 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 6), (2, 3), (2, 5), (2, 5),
     (3, 4), (3, 4), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 212 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 4), (2, 3), (2, 3), (2, 7),
     (3, 5), (3, 6), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 213 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2), (2, 7), (2, 7), (3, 5),
     (3, 6), (3, 6), (3, 7), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6)]
  | 214 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2), (2, 6), (2, 7), (3, 4),
     (3, 5), (3, 6), (3, 7), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 215 =>
    [(0, 1), (0, 1), (0, 1), (0, 2), (1, 2), (2, 5), (2, 5), (3, 4),
     (3, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 216 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 6), (2, 7), (2, 7), (2, 7),
     (3, 5), (3, 6), (3, 6), (3, 6), (4, 5), (4, 5), (4, 5), (4, 7)]
  | 217 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 6), (2, 6), (2, 7), (2, 7),
     (3, 5), (3, 5), (3, 7), (3, 7), (4, 5), (4, 5), (4, 6), (4, 6)]
  | 218 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 6), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 4), (3, 5), (3, 5), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 219 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 6), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 7), (5, 6), (6, 7)]
  | 220 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 6), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 5), (6, 7), (6, 7)]
  | 221 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 5), (2, 6), (2, 7), (2, 7),
     (3, 4), (3, 6), (3, 6), (3, 7), (4, 5), (4, 5), (4, 6), (5, 7)]
  | 222 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 5), (2, 5), (2, 6), (2, 7),
     (3, 4), (3, 4), (3, 6), (3, 7), (4, 6), (4, 7), (5, 6), (5, 7)]
  | 223 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 5), (2, 5), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 4), (3, 7), (4, 6), (5, 6), (6, 7), (6, 7)]
  | 224 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 5), (2, 5), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 4), (3, 6), (4, 6), (5, 7), (6, 7), (6, 7)]
  | 225 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 5), (2, 5), (2, 7),
     (3, 4), (3, 4), (3, 6), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 226 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 5), (2, 5),
     (3, 4), (3, 4), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7), (6, 7)]
  | 227 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 4), (2, 4),
     (3, 6), (3, 7), (4, 5), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | 228 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 7),
     (3, 7), (4, 5), (4, 5), (4, 6), (4, 6), (5, 6), (5, 7), (6, 7)]
  | 229 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 7), (4, 7), (5, 6), (5, 6), (6, 7)]
  | 230 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 7),
     (3, 6), (4, 5), (4, 5), (4, 6), (4, 7), (5, 6), (5, 7), (6, 7)]
  | 231 =>
    [(0, 1), (0, 1), (0, 1), (0, 1), (2, 3), (2, 3), (2, 3), (2, 5),
     (3, 4), (4, 6), (4, 7), (4, 7), (5, 6), (5, 6), (5, 7), (6, 7)]
  | _ => []

def canonKey232 (idx : ℕ) : ℕ :=
  (match Nat.ble idx 115 with
  | true => (match Nat.ble idx 57 with
    | true => (match Nat.ble idx 28 with
      | true => (match Nat.ble idx 13 with
        | true => (match Nat.ble idx 6 with
          | true => (match Nat.ble idx 2 with
            | true => (match Nat.ble idx 0 with
              | true => 43328015893636527109284298752
              | false => (match Nat.ble idx 1 with
                | true => 40568533141938693410602314891264
                | false => 81704120514259966097954439168))
            | false => (match Nat.ble idx 4 with
              | true => (match Nat.ble idx 3 with
                | true => 81706462807965663647756189696
                | false => 85070591732710498381692724948643086336)
              | false => (match Nat.ble idx 5 with
                | true => 41578942163442779514792194822111232
                | false => 1309779323929840359893797699584)))
          | false => (match Nat.ble idx 9 with
            | true => (match Nat.ble idx 7 with
              | true => 40606910454304543752787181174784
              | false => (match Nat.ble idx 8 with
                | true => 1299344379875235917191151115829248
                | false => 41538416997001178941069797736054784))
            | false => (match Nat.ble idx 11 with
              | true => (match Nat.ble idx 10 with
                | true => 1338641511005610620584044499304448
                | false => 1329228037876161730408579382966747136)
              | false => (match Nat.ble idx 12 with
                | true => 43556142965922213361424226529677254066176
                | false => 2636714487661536203961583939878912))))
        | false => (match Nat.ble idx 20 with
          | true => (match Nat.ble idx 16 with
            | true => (match Nat.ble idx 14 with
              | true => 43556143006447418487469283413170284658688
              | false => (match Nat.ble idx 15 with
                | true => 85070632296330450089113370241035927552
                | false => 45002343025295349734324955881643292229632))
            | false => (match Nat.ble idx 18 with
              | true => (match Nat.ble idx 17 with
                | true => 43598719801387798195832190382297286967296
                | false => 43600007491008677356383657891882517659648)
              | false => (match Nat.ble idx 19 with
                | true => 41873361762340748676287228313600
                | false => 1339907962313646825507544546443264)))
          | false => (match Nat.ble idx 24 with
            | true => (match Nat.ble idx 22 with
              | true => (match Nat.ble idx 21 with
                | true => 42877053556096659130862215738982400
                | false => 43556144263995229874085996901891832840192)
              | false => (match Nat.ble idx 23 with
                | true => 42578172880296091046725401367865753600
                | false => 1361172305401764029892190558768168206336))
            | false => (match Nat.ble idx 26 with
              | true => (match Nat.ble idx 25 with
                | true => 43598719801387798233574228723022168096768
                | false => 43598719840684929363948932115915551571968)
              | false => (match Nat.ble idx 27 with
                | true => 43600007491008677394125696232607398789120
                | false => 44917313973206397302794397273315854024704)))))
      | false => (match Nat.ble idx 42 with
        | true => (match Nat.ble idx 35 with
          | true => (match Nat.ble idx 31 with
            | true => (match Nat.ble idx 29 with
              | true => 1405035571752034058363969841108673953792
              | false => (match Nat.ble idx 30 with
                | true => 87112328808813802742064355180849162944512
                | false => 87156150455662040786278189969624094801920))
            | false => (match Nat.ble idx 33 with
              | true => (match Nat.ble idx 32 with
                | true => 87154862806566328103925635333960165818368
                | false => 87156150456890076134102399450652013035520)
              | false => (match Nat.ble idx 34 with
                | true => 88473456939087796042771100491360468271104
                | false => 87154864104639304759851218711499606392832)))
          | false => (match Nat.ble idx 38 with
            | true => (match Nat.ble idx 36 with
              | true => 44961178497067336965483652617998746845184
              | false => (match Nat.ble idx 37 with
                | true => 87156151754963052790027982828191453609984
                | false => 1405035531187176165509341291016460698624))
            | false => (match Nat.ble idx 40 with
              | true => (match Nat.ble idx 39 with
                | true => 1405035531187213642208632451813288707072
                | false => 1405035570484344772583335844706672182272)
              | false => (match Nat.ble idx 41 with
                | true => 44959849269071552049648795288725853602816
                | false => 44959849308368683180023498681619237078016))))
        | false => (match Nat.ble idx 49 with
          | true => (match Nat.ble idx 45 with
            | true => (match Nat.ble idx 43 with
              | true => 44961136958692431210200262798311084295168
              | false => (match Nat.ble idx 44 with
                | true => 1405035529922000311916858850815984535552
                | false => 44917315270015436045129890101717146535936))
            | false => (match Nat.ble idx 47 with
              | true => (match Nat.ble idx 46 with
                | true => 1405035529960376416537482289804654675968
                | false => 43600008787856092241081812499997361440768)
              | false => (match Nat.ble idx 48 with
                | true => 1405035529960377587684335138579555551232
                | false => 44917315270053813320897366389480717551616)))
          | false => (match Nat.ble idx 53 with
            | true => (match Nat.ble idx 51 with
              | true => (match Nat.ble idx 50 with
                | true => 1405035531188412935508544619607473784832
                | false => 44917315271281848668721575870508635785216)
              | false => (match Nat.ble idx 52 with
                | true => 44961136957465631461227250910780117223424
                | false => 1405035571751994202771447200906842474496))
            | false => (match Nat.ble idx 55 with
              | true => (match Nat.ble idx 54 with
                | true => 43600008829647710027315777411099549239296
                | false => 44961136958693667980198313240582936332288)
              | false => (match Nat.ble idx 56 with
                | true => 44961136957465632632375255555158645409792
                | false => 44961136997990836587273459589876775127040))))))
    | false => (match Nat.ble idx 86 with
      | true => (match Nat.ble idx 71 with
        | true => (match Nat.ble idx 64 with
          | true => (match Nat.ble idx 60 with
            | true => (match Nat.ble idx 58 with
              | true => 44961178497067336965483652686168467703808
              | false => (match Nat.ble idx 59 with
                | true => 44918601702124482584862342883317420984320
                | false => 44918601702125720524864734740294888654848))
            | false => (match Nat.ble idx 62 with
              | true => (match Nat.ble idx 61 with
                | true => 44918601703392131977308450767604929333248
                | false => 44961136997989598683869443968751670200320)
              | false => (match Nat.ble idx 63 with
                | true => 45003672293854715917425058751436604639232
                | false => 45003672293854715954023397902960820291584)))
          | false => (match Nat.ble idx 67 with
            | true => (match Nat.ble idx 65 with
              | true => 85156305193258333452435842684227161088
              | false => (match Nat.ble idx 66 with
                | true => 87731645137885524180667468961305070592
                | false => 1405038127335605432849368509669760306176))
            | false => (match Nat.ble idx 69 with
              | true => (match Nat.ble idx 68 with
                | true => 87731684435054131254662022651516554240
                | false => 1405038166632774039923363063359971789824)
              | false => (match Nat.ble idx 70 with
                | true => 1448900053781664557904431211809442106368
                | false => 2766206535979384466573132252517897341952))))
        | false => (match Nat.ble idx 78 with
          | true => (match Nat.ble idx 74 with
            | true => (match Nat.ble idx 72 with
              | true => 44961179793875100291117462462710604106752
              | false => (match Nat.ble idx 73 with
                | true => 46278486276072820199786163503419059342336
                | false => 44917358147026900894750888576213948828672))
            | false => (match Nat.ble idx 76 with
              | true => (match Nat.ble idx 75 with
                | true => 45005001481286919565996977573967236697088
                | false => 45005001481325295707214823271773574794240)
              | false => (match Nat.ble idx 77 with
                | true => 43598763975208264348831463768020514507776
                | false => 44961139554840860477540290016964383902720)))
          | false => (match Nat.ble idx 82 with
            | true => (match Nat.ble idx 80 with
              | true => (match Nat.ble idx 79 with
                | true => 44961139594138029084614284570654595386368
                | false => 44959849269071552049648797505306933396512)
              | false => (match Nat.ble idx 81 with
                | true => 44961136958692431210200265014892164088864
                | false => 44959849269071552125132872005325628179488))
            | false => (match Nat.ble idx 84 with
              | true => (match Nat.ble idx 83 with
                | true => 44959849308368683255507575398219011654688
                | false => 44961136958692431285684339514910858871840)
              | false => (match Nat.ble idx 85 with
                | true => 1405038127335605432849368510734912194592
                | false => 1405038127335642909548659671531740203040)))))
      | false => (match Nat.ble idx 100 with
        | true => (match Nat.ble idx 93 with
          | true => (match Nat.ble idx 89 with
            | true => (match Nat.ble idx 87 with
              | true => 1405038166632774039923363064425123678240
              | false => (match Nat.ble idx 88 with
                | true => 44961179793875100291117462463775755995168
                | false => 2810071059839048712560704614576506801184))
            | false => (match Nat.ble idx 91 with
              | true => (match Nat.ble idx 90 with
                | true => 45005044317734764537105034824769213565984
                | false => 45005044317734764537105034825834365454400)
              | false => (match Nat.ble idx 92 with
                | true => 87154862806565090126218098658455736811521
                | false => 87156150456888838156394862775147584028673)))
          | false => (match Nat.ble idx 96 with
            | true => (match Nat.ble idx 94 with
              | true => 44961178497067336965520546174281527067649
              | false => (match Nat.ble idx 95 with
                | true => 44961178497067336967807942371251790545921
                | false => 44961178495840499739848279119566345340929))
            | false => (match Nat.ble idx 98 with
              | true => (match Nat.ble idx 97 with
                | true => 44961178495840500910995131968341246216193
                | false => 44961178497068536258819341449369164449793)
              | false => (match Nat.ble idx 99 with
                | true => 44961178497068574906666637254544520644609
                | false => 44961178495840539595440766925040818063361))))
        | false => (match Nat.ble idx 107 with
          | true => (match Nat.ble idx 103 with
            | true => (match Nat.ble idx 101 with
              | true => 44961178497068574943264976406068736296961
              | false => (match Nat.ble idx 102 with
                | true => 44961178497106951047884482952350858741761
                | false => 44959893442892018202683809276242979458049))
            | false => (match Nat.ble idx 105 with
              | true => (match Nat.ble idx 104 with
                | true => 43643874611018046324191872352226371439617
                | false => 44961181093215766232860573392934826675201)
              | false => (match Nat.ble idx 106 with
                | true => 45005043019661787881216344934277680466945
                | false => 1405035571751995372812682138875529789473)))
          | false => (match Nat.ble idx 111 with
            | true => (match Nat.ble idx 109 with
              | true => (match Nat.ble idx 108 with
                | true => 44961178537632117487197659354042439041057
                | false => 1405035571754471252817465852830465130529)
              | false => (match Nat.ble idx 110 with
                | true => 44961179793914715543522599275851543480353
                | false => 44961181093215766232860573393999978563617))
            | false => (match Nat.ble idx 113 with
              | true => (match Nat.ble idx 112 with
                | true => 44918603001466346536711801839598513946626
                | false => 44961136997990836550748872511681598586882)
              | false => (match Nat.ble idx 114 with
                | true => 43557515072197114972632470499963104690178
                | false => 1405035571753272036182187083206862340098)))))))
  | false => (match Nat.ble idx 173 with
    | true => (match Nat.ble idx 144 with
      | true => (match Nat.ble idx 129 with
        | true => (match Nat.ble idx 122 with
          | true => (match Nat.ble idx 118 with
            | true => (match Nat.ble idx 116 with
              | true => 43600008829648987860726517293399569104898
              | false => (match Nat.ble idx 117 with
                | true => 43600049068721604986669541172046189330434
                | false => 1405036869826248692107770460746302914562))
            | false => (match Nat.ble idx 120 with
              | true => (match Nat.ble idx 119 with
                | true => 43600050366794581642595124549585629904898
                | false => 44961178497146565127997916953393265442818)
              | false => (match Nat.ble idx 121 with
                | true => 44918604298272912986824668594016457066498
                | false => 44918604298272913024566705844025804457986)))
          | false => (match Nat.ble idx 125 with
            | true => (match Nat.ble idx 123 with
              | true => 44959850567185380766900230784917945976834
              | false => (match Nat.ble idx 124 with
                | true => 44959850606482511897274934177811329452034
                | false => 44961138256806259927451698294503176669186))
            | false => (match Nat.ble idx 127 with
              | true => (match Nat.ble idx 126 with
                | true => 44918604298274150963425399602518140389378
                | false => 44918684778913832015579372868149339752450)
              | false => (match Nat.ble idx 128 with
                | true => 44918686076948432566885449699406657882114
                | false => 44918645836647781302007106438516367689730))))
        | false => (match Nat.ble idx 136 with
          | true => (match Nat.ble idx 132 with
            | true => (match Nat.ble idx 130 with
              | true => 1405038167900463325777784104157813147650
              | false => (match Nat.ble idx 131 with
                | true => 87771924775360543052106942095978137602
                | false => 1448900053821318495934642771579365230594))
            | false => (match Nat.ble idx 134 with
              | true => (match Nat.ble idx 133 with
                | true => 43643873311717034320478972981772071995394
                | false => 44961179793914754229147674022480527230978)
              | false => (match Nat.ble idx 135 with
                | true => 87156153051810470053692004232673233995778
                | false => 88517321461682246958540686295752461256706)))
          | false => (match Nat.ble idx 140 with
            | true => (match Nat.ble idx 138 with
              | true => (match Nat.ble idx 137 with
                | true => 1448901353122330499684435630146724038658
                | false => 44961181093215766232897466881047886039042)
              | false => (match Nat.ble idx 139 with
                | true => 1405036869865862773328009141395654737954
                | false => 44959850606483788520578111064379901378594))
            | false => (match Nat.ble idx 142 with
              | true => (match Nat.ble idx 141 with
                | true => 44959850607750199973021827091689942056994
                | false => 44961179793914754229147674023545679119394)
              | false => (match Nat.ble idx 143 with
                | true => 1405035530001230816727132477097863282754
                | false => 43600008787896946641271462687290570047554)))))
      | false => (match Nat.ble idx 158 with
        | true => (match Nat.ble idx 151 with
          | true => (match Nat.ble idx 147 with
            | true => (match Nat.ble idx 145 with
              | true => 44917315271322739374463664369823771525186
              | false => (match Nat.ble idx 146 with
                | true => 44917315310619870504838367762717155000386
                | false => 44918603001468823661060188762902032810050))
            | false => (match Nat.ble idx 149 with
              | true => (match Nat.ble idx 148 with
                | true => 44918604300808211769429488167751514062914
                | false => 44918644539880828895372512046398134288450)
              | false => (match Nat.ble idx 150 with
                | true => 44961138297332701783466558839834598703170
                | false => 45003672293857191797503629511917683343426)))
          | false => (match Nat.ble idx 154 with
            | true => (match Nat.ble idx 152 with
              | true => 45003673593196581150216460068590496776258
              | false => (match Nat.ble idx 153 with
                | true => 44961179835706332122048265675832826003522
                | false => 44959850567187856644617618304032921616450))
            | false => (match Nat.ble idx 156 with
              | true => (match Nat.ble idx 155 with
                | true => 44959850606484987774992321696926305091650
                | false => 44918604300809449746030219176253197385794)
              | false => (match Nat.ble idx 157 with
                | true => 44961179835745946202124805132131500032066
                | false => 44918645839222694128090126317025883062338))))
        | false => (match Nat.ble idx 165 with
          | true => (match Nat.ble idx 161 with
            | true => (match Nat.ble idx 159 with
              | true => 44961179835747184142127196989108967702594
              | false => (match Nat.ble idx 160 with
                | true => 88517321461761475045497086907431681785922
                | false => 44917356809656716984014730207045198282755))
            | false => (match Nat.ble idx 163 with
              | true => (match Nat.ble idx 162 with
                | true => 44959810328112724955404766214399287361539
                | false => 45002344324637214969441836886482372001795)
              | false => (match Nat.ble idx 164 with
                | true => 43598719840727056840869662641970426675203
                | false => 43600007491050804871046426758662273892355)))
          | false => (match Nat.ble idx 169 with
            | true => (match Nat.ble idx 167 with
              | true => (match Nat.ble idx 166 with
                | true => 44917313973248524779715127799370729127939
                | false => 1405035531189689597808173379726885257219)
              | false => (match Nat.ble idx 168 with
                | true => 44959849308371157927876694722914556051459
                | false => 43643872013604403726633858508801886388227))
            | false => (match Nat.ble idx 171 with
              | true => (match Nat.ble idx 170 with
                | true => 44961178495802123635302559549510341623811
                | false => 46363472492980341529398367269655970578435)
              | false => (match Nat.ble idx 172 with
                | true => 43600007530347973478121538205059033071619
                | false => 1405035570486858204883284826123644436483))))))
    | false => (match Nat.ble idx 202 with
      | true => (match Nat.ble idx 187 with
        | true => (match Nat.ble idx 180 with
          | true => (match Nat.ble idx 176 with
            | true => (match Nat.ble idx 174 with
              | true => 44961136997992074565128570286003162447875
              | false => (match Nat.ble idx 175 with
                | true => 44961138297331463844644722539627544576003
                | false => 44917358147026900894861569040553126920195))
            | false => (match Nat.ble idx 178 with
              | true => (match Nat.ble idx 177 with
                | true => 44961178537632117489558843650974063525891
                | false => 43600007489822809378814705083108828381187)
              | false => (match Nat.ble idx 179 with
                | true => 43600007492278880074463124045164664848387
                | false => 44917313974476599983131825085873120083971)))
          | false => (match Nat.ble idx 183 with
            | true => (match Nat.ble idx 181 with
              | true => 43600010088424833386314290800243545997315
              | false => (match Nat.ble idx 182 with
                | true => 1405036869826248692144663982944222707715
                | false => 44961138256767922469571530022620316565507))
            | false => (match Nat.ble idx 185 with
              | true => (match Nat.ble idx 184 with
                | true => 44961178495840539595514553901266936791043
                | false => 46322266425111011552828769244997087133699)
              | false => (match Nat.ble idx 186 with
                | true => 44961178497068574943338763382294855024643
                | false => 44959807729510778316795299705775619866627))))
        | false => (match Nat.ble idx 194 with
          | true => (match Nat.ble idx 190 with
            | true => (match Nat.ble idx 188 with
              | true => 44962466185499794897283868199374039318531
              | false => (match Nat.ble idx 189 with
                | true => 44961178497106951084556610170816726859779
                | false => 44961136997992076981762688378699140595715))
            | false => (match Nat.ble idx 192 with
              | true => (match Nat.ble idx 191 with
                | true => 44961220074739335241148321853127098662915
                | false => 44917315310580257670285951042709700477955)
              | false => (match Nat.ble idx 193 with
                | true => 44917315313113080575173383097329781834755
                | false => 44918643202509445731293171092668249277443)))
          | false => (match Nat.ble idx 198 with
            | true => (match Nat.ble idx 196 with
              | true => (match Nat.ble idx 195 with
                | true => 45002385902308013915098691196574832264195
                | false => 45003673552631761945275455313266679481347)
              | false => (match Nat.ble idx 197 with
                | true => 1362502832777830177653110668727045587971
                | false => 1362543071850447303596134547373665813507))
            | false => (match Nat.ble idx 200 with
              | true => (match Nat.ble idx 199 with
                | true => 1405077068374937317633205219456750453763
                | false => 44917356808468373050846236470357912454147)
              | false => (match Nat.ble idx 201 with
                | true => 1405036869827486669889094214731431937027
                | false => 44961178497069812921083193614082064253955)))))
      | false => (match Nat.ble idx 216 with
        | true => (match Nat.ble idx 209 with
          | true => (match Nat.ble idx 205 with
            | true => (match Nat.ble idx 203 with
              | true => 1405038128603332195439974199377489036291
              | false => (match Nat.ble idx 204 with
                | true => 44961179793914754229184567510593586594819
                | false => 1448901353122330499721329118259783402499))
            | false => (match Nat.ble idx 207 with
              | true => (match Nat.ble idx 206 with
                | true => 44961181093215766232934360369160945402883
                | false => 1405035571754508805074620739472894984227)
              | false => (match Nat.ble idx 208 with
                | true => 44959849308449186761563735755021386514467
                | false => 44961136958772934791740499871713233731619)))
          | false => (match Nat.ble idx 212 with
            | true => (match Nat.ble idx 210 with
              | true => 44961136998070065922115203264606617206819
              | false => (match Nat.ble idx 211 with
                | true => 44961178536366942842569006909256351350819
                | false => 44961179795181165680484585440483647422499))
            | false => (match Nat.ble idx 214 with
              | true => (match Nat.ble idx 213 with
                | true => 43908701524011630110055298194271633443
                | false => 1405036869867100713367294520571042201635)
              | false => (match Nat.ble idx 215 with
                | true => 44961178537634593442760306793842976227363
                | false => 1333126061111964739948197249355350020))))
        | false => (match Nat.ble idx 223 with
          | true => (match Nat.ble idx 219 with
            | true => (match Nat.ble idx 217 with
              | true => 85754107112190880911352097511833604
              | false => (match Nat.ble idx 218 with
                | true => 1405035530001308187977281970355830784004
                | false => 43600008787897024012521612180548537548804))
            | false => (match Nat.ble idx 221 with
              | true => (match Nat.ble idx 220 with
                | true => 87112288527990459745734643431449699549188
                | false => 1361173645308488365644632783962196934660)
              | false => (match Nat.ble idx 222 with
                | true => 1405035571754510014000404325305050726404
                | false => 87154862806568804059562069818156542590980)))
          | false => (match Nat.ble idx 227 with
            | true => (match Nat.ble idx 225 with
              | true => (match Nat.ble idx 224 with
                | true => 88473456939090271998407534975556845043716
                | false => 44961178497069812921120087102195123617796)
              | false => (match Nat.ble idx 226 with
                | true => 88517321461682246958614473271978579984388
                | false => 45003673593196581152577643239656575205380))
            | false => (match Nat.ble idx 229 with
              | true => (match Nat.ble idx 228 with
                | true => 44959893442892018202794489740582157549572
                | false => 43643874611018046324302552816565549531140)
              | false => (match Nat.ble idx 230 with
                | true => 44961181093215766232971253857274004766724
                | false => 45005043019661787881327025398616858558468))))))))

lemma canonKey232_eq : ∀ i : Fin 232, canonKey232 i.1 = graphKey8 (canonGraph232 i.1) := by
  decide +kernel

lemma canonGraph232_len : ∀ i : Fin 232, (canonGraph232 i.1).length < 32 := by
  decide +kernel

lemma canonGraph232_loop : ∀ i : Fin 232,
    (canonGraph232 i.1).all (fun e ↦ e.1 != e.2) = true := by
  decide +kernel

def pow32Bin (k : ℕ) : ℕ :=
  (match Nat.ble k 13 with
  | true => (match Nat.ble k 6 with
    | true => (match Nat.ble k 2 with
      | true => (match Nat.ble k 0 with
        | true => 1
        | false => (match Nat.ble k 1 with
          | true => 32
          | false => 1024))
      | false => (match Nat.ble k 4 with
        | true => (match Nat.ble k 3 with
          | true => 32768
          | false => 1048576)
        | false => (match Nat.ble k 5 with
          | true => 33554432
          | false => 1073741824)))
    | false => (match Nat.ble k 9 with
      | true => (match Nat.ble k 7 with
        | true => 34359738368
        | false => (match Nat.ble k 8 with
          | true => 1099511627776
          | false => 35184372088832))
      | false => (match Nat.ble k 11 with
        | true => (match Nat.ble k 10 with
          | true => 1125899906842624
          | false => 36028797018963968)
        | false => (match Nat.ble k 12 with
          | true => 1152921504606846976
          | false => 36893488147419103232))))
  | false => (match Nat.ble k 20 with
    | true => (match Nat.ble k 16 with
      | true => (match Nat.ble k 14 with
        | true => 1180591620717411303424
        | false => (match Nat.ble k 15 with
          | true => 37778931862957161709568
          | false => 1208925819614629174706176))
      | false => (match Nat.ble k 18 with
        | true => (match Nat.ble k 17 with
          | true => 38685626227668133590597632
          | false => 1237940039285380274899124224)
        | false => (match Nat.ble k 19 with
          | true => 39614081257132168796771975168
          | false => 1267650600228229401496703205376)))
    | false => (match Nat.ble k 23 with
      | true => (match Nat.ble k 21 with
        | true => 40564819207303340847894502572032
        | false => (match Nat.ble k 22 with
          | true => 1298074214633706907132624082305024
          | false => 41538374868278621028243970633760768))
      | false => (match Nat.ble k 25 with
        | true => (match Nat.ble k 24 with
          | true => 1329227995784915872903807060280344576
          | false => 42535295865117307932921825928971026432)
        | false => (match Nat.ble k 26 with
          | true => 1361129467683753853853498429727072845824
          | false => 43556142965880123323311949751266331066368)))))

def pairOf28Bin (k : ℕ) : Fin 8 × Fin 8 :=
  (match Nat.ble k 13 with
  | true => (match Nat.ble k 6 with
    | true => (match Nat.ble k 2 with
      | true => (match Nat.ble k 0 with
        | true => (0, 1)
        | false => (match Nat.ble k 1 with
          | true => (0, 2)
          | false => (0, 3)))
      | false => (match Nat.ble k 4 with
        | true => (match Nat.ble k 3 with
          | true => (0, 4)
          | false => (0, 5))
        | false => (match Nat.ble k 5 with
          | true => (0, 6)
          | false => (0, 7))))
    | false => (match Nat.ble k 9 with
      | true => (match Nat.ble k 7 with
        | true => (1, 2)
        | false => (match Nat.ble k 8 with
          | true => (1, 3)
          | false => (1, 4)))
      | false => (match Nat.ble k 11 with
        | true => (match Nat.ble k 10 with
          | true => (1, 5)
          | false => (1, 6))
        | false => (match Nat.ble k 12 with
          | true => (1, 7)
          | false => (2, 3)))))
  | false => (match Nat.ble k 20 with
    | true => (match Nat.ble k 16 with
      | true => (match Nat.ble k 14 with
        | true => (2, 4)
        | false => (match Nat.ble k 15 with
          | true => (2, 5)
          | false => (2, 6)))
      | false => (match Nat.ble k 18 with
        | true => (match Nat.ble k 17 with
          | true => (2, 7)
          | false => (3, 4))
        | false => (match Nat.ble k 19 with
          | true => (3, 5)
          | false => (3, 6))))
    | false => (match Nat.ble k 23 with
      | true => (match Nat.ble k 21 with
        | true => (3, 7)
        | false => (match Nat.ble k 22 with
          | true => (4, 5)
          | false => (4, 6)))
      | false => (match Nat.ble k 25 with
        | true => (match Nat.ble k 24 with
          | true => (4, 7)
          | false => (5, 6))
        | false => (match Nat.ble k 26 with
          | true => (5, 7)
          | false => (6, 7))))))

private lemma pow32Bin_eq : ∀ k : Fin 28, pow32Bin k.1 = 32 ^ k.1 := by
  decide +kernel

private lemma pairOf28Bin_eq : ∀ k : Fin 28, pairOf28Bin k.1 = pairOfCode8 k := by
  decide +kernel

def relabelKey8Go (p : Perm8) : ℕ → ℕ → ℕ → ℕ
  | 0, _, acc => acc
  | n + 1, rem, acc =>
    let m := Nat.mod rem 32
    let acc1 := match Nat.beq m 0 with
      | true => acc
      | false =>
        let uv := pairOf28Bin (27 - n)
        Nat.add acc
          (Nat.mul m (pow32Bin (pairCode8 (applyPerm8 p uv.1, applyPerm8 p uv.2))))
    relabelKey8Go p n (Nat.div rem 32) acc1

def relabelKey8 (p : Perm8) (k : ℕ) : ℕ :=
  relabelKey8Go p 28 k 0

private lemma pairCode8_symm (a b : Fin 8) : pairCode8 (a, b) = pairCode8 (b, a) := by
  unfold pairCode8; simp [min_comm, max_comm]

private lemma pairCode8_lt28 {a b : Fin 8} (hne : a ≠ b) : pairCode8 (a, b) < 28 := by
  have h : a.1 ≠ b.1 := fun heq ↦ hne (Fin.ext heq)
  unfold pairCode8
  have ha := a.2; have hb := b.2
  have hlt : min a.1 b.1 < max a.1 b.1 := by omega
  simp only [hlt, ↓reduceIte]
  set u := min a.1 b.1; set v := max a.1 b.1
  have hu : u < 7 := by omega
  have hv : v < 8 := by omega
  interval_cases u <;> omega

private lemma graphKey8_eq_sum_map (es : List (Fin 8 × Fin 8))
    (hl : ∀ e ∈ es, e.1 ≠ e.2) :
    graphKey8 es = (es.map fun e ↦ 32 ^ pairCode8 e).sum := by
  unfold graphKey8
  have hfold : ∀ (L : List (Fin 8 × Fin 8)) (acc : ℕ),
      (∀ e ∈ L, e.1 ≠ e.2) →
      L.foldl (fun a e ↦ a + pow32Table (pairCode8 e)) acc
        = acc + (L.map fun e ↦ 32 ^ pairCode8 e).sum := by
    intro L
    induction L with
    | nil => intro acc _; simp
    | cons hd tl ih =>
      intro acc hL
      simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      rw [ih _ (fun e he ↦ hL e (List.mem_cons_of_mem _ he))]
      have hlt : pairCode8 hd < 28 := pairCode8_lt28 (hL hd (List.mem_cons_self ..))
      have hp : pow32Table (pairCode8 hd) = 32 ^ pairCode8 hd := by
        have h28 : ∀ k : Fin 28, pow32Table k.1 = 32 ^ k.1 := by decide +kernel
        exact h28 ⟨pairCode8 hd, hlt⟩
      rw [hp]; omega
  simpa using hfold es 0 hl

private lemma relabelKey8Go_eq (p : Perm8) (hinj : isInjPerm8 p = true)
    (d : ℕ → ℕ) (hd : ∀ c, d c < 32) :
    ∀ (n : ℕ) (_hn : n ≤ 28) (acc : ℕ),
      relabelKey8Go p n (∑ c ∈ Finset.range n, d (28 - n + c) * 32 ^ c) acc
        = acc + ∑ c ∈ Finset.range n,
            d (28 - n + c) *
              32 ^ pairCode8
                (applyPerm8 p (pairOf28Bin (28 - n + c)).1,
                 applyPerm8 p (pairOf28Bin (28 - n + c)).2)
  | 0, _, acc => by simp [relabelKey8Go]
  | n + 1, _hn, acc => by
    have hsplit : ∑ c ∈ Finset.range (n + 1), d (28 - (n + 1) + c) * 32 ^ c
        = d (27 - n) + 32 * ∑ c ∈ Finset.range n, d (28 - n + c) * 32 ^ c := by
      rw [Finset.sum_range_succ']
      have h0 : 28 - (n + 1) + 0 = 27 - n := by omega
      simp only [h0, pow_zero, mul_one]
      rw [add_comm, Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun c _ ↦ ?_
      have hc : 28 - (n + 1) + (c + 1) = 28 - n + c := by omega
      rw [hc, pow_succ']; ring
    have hrem_mod : Nat.mod (d (27 - n) + 32 * ∑ c ∈ Finset.range n, d (28 - n + c) * 32 ^ c) 32
        = d (27 - n) := by
      change (d (27 - n) + 32 * _) % 32 = d (27 - n)
      rw [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (hd _)]
    have hrem_div : Nat.div (d (27 - n) + 32 * ∑ c ∈ Finset.range n, d (28 - n + c) * 32 ^ c) 32
        = ∑ c ∈ Finset.range n, d (28 - n + c) * 32 ^ c := by
      change (d (27 - n) + 32 * _) / 32 = _
      rw [Nat.add_mul_div_left _ _ (by decide), Nat.div_eq_of_lt (hd _), zero_add]
    rw [hsplit]
    unfold relabelKey8Go
    rw [hrem_mod, hrem_div]
    rw [relabelKey8Go_eq p hinj d hd n (by omega)]
    have hrhs : ∑ c ∈ Finset.range (n + 1),
          d (28 - (n + 1) + c) *
            32 ^ pairCode8
              (applyPerm8 p (pairOf28Bin (28 - (n + 1) + c)).1,
               applyPerm8 p (pairOf28Bin (28 - (n + 1) + c)).2)
        = d (27 - n) *
            32 ^ pairCode8
              (applyPerm8 p (pairOf28Bin (27 - n)).1,
               applyPerm8 p (pairOf28Bin (27 - n)).2)
          + ∑ c ∈ Finset.range n,
              d (28 - n + c) *
                32 ^ pairCode8
                  (applyPerm8 p (pairOf28Bin (28 - n + c)).1,
                   applyPerm8 p (pairOf28Bin (28 - n + c)).2) := by
      rw [Finset.sum_range_succ', add_comm]
      have h0 : 28 - (n + 1) + 0 = 27 - n := by omega
      simp only [h0]
      congr 1
      refine Finset.sum_congr rfl fun c _ ↦ ?_
      have hc : 28 - (n + 1) + (c + 1) = 28 - n + c := by omega
      rw [hc]
    rw [hrhs]
    have huv_ne : (pairOf28Bin (27 - n)).1 ≠ (pairOf28Bin (27 - n)).2 := by
      have h27 : 27 - n < 28 := by omega
      rw [pairOf28Bin_eq ⟨27 - n, h27⟩]
      have hall : ∀ c : Fin 28, (pairOfCode8 c).1 ≠ (pairOfCode8 c).2 := by decide +kernel
      exact hall ⟨27 - n, h27⟩
    have hp_ne : applyPerm8 p (pairOf28Bin (27 - n)).1
        ≠ applyPerm8 p (pairOf28Bin (27 - n)).2 :=
      fun heq ↦ huv_ne (inj_of_isInjPerm8 hinj _ _ heq)
    have hpc_lt : pairCode8 (applyPerm8 p (pairOf28Bin (27 - n)).1,
        applyPerm8 p (pairOf28Bin (27 - n)).2) < 28 := pairCode8_lt28 hp_ne
    have hpow := pow32Bin_eq ⟨_, hpc_lt⟩
    cases hbeq : Nat.beq (d (27 - n)) 0 with
    | true =>
      have hz : d (27 - n) = 0 := Nat.eq_of_beq_eq_true hbeq
      simp [hz]
    | false =>
      change (acc + d (27 - n) * pow32Bin _) + _ = _
      have hpow' : pow32Bin (pairCode8 (applyPerm8 p (pairOf28Bin (27 - n)).1,
          applyPerm8 p (pairOf28Bin (27 - n)).2))
        = 32 ^ pairCode8 (applyPerm8 p (pairOf28Bin (27 - n)).1,
            applyPerm8 p (pairOf28Bin (27 - n)).2) := hpow
      rw [hpow']; omega

lemma relabelKey8_eq (p : Perm8) (hinj : isInjPerm8 p = true)
    (es : List (Fin 8 × Fin 8)) (hlen : es.length < 32)
    (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    relabelKey8 p (graphKey8 es)
      = graphKey8 (es.map fun e ↦ (applyPerm8 p e.1, applyPerm8 p e.2)) := by
  let d : ℕ → ℕ := fun c ↦
    if h : c < 28 then (es.map normP).count (pairOfCode8 ⟨c, h⟩) else 0
  have hd : ∀ c, d c < 32 := fun c ↦ by
    dsimp only [d]; split_ifs with hc
    · have h1 := List.count_le_length (a := pairOfCode8 ⟨c, hc⟩) (l := es.map normP)
      simp only [List.length_map] at h1; omega
    · omega
  have hgk : graphKey8 es = ∑ c ∈ Finset.range 28, d (28 - 28 + c) * 32 ^ c := by
    rw [graphKey8_eq_sum_count es hloop, ← Fin.sum_univ_eq_sum_range]
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    simp [d, c.2]
  unfold relabelKey8
  rw [hgk, relabelKey8Go_eq p hinj d hd 28 le_rfl 0, zero_add]
  have hloop' : ∀ e ∈ es.map (fun e ↦ (applyPerm8 p e.1, applyPerm8 p e.2)), e.1 ≠ e.2 := by
    intro e he
    rcases List.mem_map.1 he with ⟨x, hx, rfl⟩
    exact fun h ↦ hloop x hx (inj_of_isInjPerm8 hinj _ _ h)
  rw [graphKey8_eq_sum_map _ hloop', List.map_map]
  rw [← Fin.sum_univ_eq_sum_range]
  have hnorm_pc : ∀ e : Fin 8 × Fin 8,
      pairCode8 (applyPerm8 p e.1, applyPerm8 p e.2)
        = pairCode8 (applyPerm8 p (normP e).1, applyPerm8 p (normP e).2) := fun e ↦ by
    unfold normP; split_ifs
    · rfl
    · exact pairCode8_symm _ _
  have hsum_eq :
      (∑ c : Fin 28, d (28 - 28 + c.1) *
          32 ^ pairCode8 (applyPerm8 p (pairOf28Bin (28 - 28 + c.1)).1,
            applyPerm8 p (pairOf28Bin (28 - 28 + c.1)).2))
        = ∑ c : Fin 28, (es.map normP).count (pairOfCode8 c) *
            32 ^ pairCode8 (applyPerm8 p (pairOfCode8 c).1, applyPerm8 p (pairOfCode8 c).2) := by
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    simp only [Nat.sub_self, zero_add, d, c.2, ↓reduceDIte, pairOf28Bin_eq]
  rw [hsum_eq]
  have hpair_inv : ∀ (e : Fin 8 × Fin 8) (hne : e.1 ≠ e.2),
      pairOfCode8 ⟨pairCode8 e, pairCode8_lt28 hne⟩ = normP e := by
    intro e hne
    have h : ∀ (a b : Fin 8) (hab : a ≠ b),
        pairOfCode8 ⟨pairCode8 (a, b), pairCode8_lt28 hab⟩ = normP (a, b) := by
      decide +kernel
    exact h e.1 e.2 hne
  clear hgk hsum_eq d hd hloop'
  dsimp only [Function.comp_def]
  induction es with
  | nil => simp
  | cons hd tl ih =>
    have hhd : hd.1 ≠ hd.2 := hloop hd (List.mem_cons_self ..)
    have htl : ∀ e ∈ tl, e.1 ≠ e.2 := fun e he ↦ hloop e (List.mem_cons_of_mem _ he)
    simp only [List.map_cons, List.sum_cons]
    rw [← ih (by simp at hlen; omega) htl]
    let c0 : Fin 28 := ⟨pairCode8 hd, pairCode8_lt28 hhd⟩
    have hc0_eq : pairOfCode8 c0 = normP hd := hpair_inv hd hhd
    have hstep : ∀ c : Fin 28,
        (normP hd :: tl.map normP).count (pairOfCode8 c) *
            32 ^ pairCode8 (applyPerm8 p (pairOfCode8 c).1, applyPerm8 p (pairOfCode8 c).2)
          = (if c = c0 then 32 ^ pairCode8 (applyPerm8 p hd.1, applyPerm8 p hd.2) else 0)
            + (tl.map normP).count (pairOfCode8 c) *
                32 ^ pairCode8 (applyPerm8 p (pairOfCode8 c).1, applyPerm8 p (pairOfCode8 c).2) :=
      fun c ↦ by
        rw [List.count_cons]
        by_cases hcc : c = c0
        · subst hcc
          simp only [hc0_eq, beq_self_eq_true, ↓reduceIte, hnorm_pc hd]; ring
        · have hne : pairOfCode8 c ≠ normP hd := by
            intro heq
            have hinjP : Function.Injective pairOfCode8 := by decide +kernel
            exact hcc (hinjP (heq.trans hc0_eq.symm))
          have hbf : (normP hd == pairOfCode8 c) = false := beq_false_of_ne hne.symm
          simp only [hbf, Bool.false_eq_true, ↓reduceIte, hcc, zero_add]
          ring
    simp_rw [hstep, Finset.sum_add_distrib, Finset.sum_ite_eq']
    simp only [Finset.mem_univ, ↓reduceIte]

inductive RawNode where
  | leaf
  | node (k : ℕ) (idx : ℕ) (l r : RawNode)

def lookupRaw : RawNode → ℕ → ℕ
  | .leaf, _ => 999
  | .node k idx l r, q =>
    match Nat.ble q k with
    | true => match Nat.beq q k with | true => idx | false => lookupRaw l q
    | false => lookupRaw r q

def checkRawEntry (k idx : ℕ) (p : Perm8) : Bool :=
  Nat.ble idx 231 && isInjPerm8 p && Nat.beq (relabelKey8 p k) (canonKey232 idx)

lemma gval8_eq_canon_of_checkRaw {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (es : List (Fin 8 × Fin 8)) (hlen : es.length < 32) (hloop : ∀ e ∈ es, e.1 ≠ e.2)
    (idx : ℕ) (p : Perm8) (hok : checkRawEntry (graphKey8 es) idx p = true) :
    gval8 F es = gval8 F (canonGraph232 idx) := by
  unfold checkRawEntry at hok
  simp only [Bool.and_eq_true] at hok
  obtain ⟨⟨hidx, hinj⟩, hrel⟩ := hok
  have hlt : idx < 232 := by
    have := Nat.le_of_ble_eq_true hidx; omega
  have hkey := Nat.eq_of_beq_eq_true hrel
  rw [relabelKey8_eq p hinj es hlen hloop, canonKey232_eq ⟨idx, hlt⟩] at hkey
  have hcloop : ∀ e ∈ canonGraph232 idx, e.1 ≠ e.2 := by
    have h := canonGraph232_loop ⟨idx, hlt⟩
    simp only [List.all_eq_true, bne_iff_ne] at h
    exact h
  exact gval8_eq_of_relabelKey F hlen (canonGraph232_len ⟨idx, hlt⟩) hloop hcloop
    (inj_of_isInjPerm8 hinj) hkey

def checkRawTree : RawNode → List Perm8 → Option (List Perm8)
  | .leaf, ps => some ps
  | .node k idx l r, p :: ps =>
    if checkRawEntry k idx p then
      match checkRawTree l ps with
      | some ps' => checkRawTree r ps'
      | none => none
    else none
  | .node _ _ _ _, [] => none

lemma lookupRaw_node_sound {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (k idx0 : ℕ) (p : Perm8) (l r : RawNode)
    (hok : checkRawEntry k idx0 p = true)
    (hl : ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw l (graphKey8 es) = idx → gval8 F es = gval8 F (canonGraph232 idx))
    (hr : ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw r (graphKey8 es) = idx → gval8 F es = gval8 F (canonGraph232 idx)) :
    ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw (.node k idx0 l r) (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx) := by
  intro es hlen hloop idx hidx hlook
  unfold lookupRaw at hlook
  cases hle : Nat.ble (graphKey8 es) k with
  | true =>
    simp only [hle] at hlook
    cases heq : Nat.beq (graphKey8 es) k with
    | true =>
      simp only [heq] at hlook
      have hgk : graphKey8 es = k := Nat.eq_of_beq_eq_true heq
      subst hlook; rw [← hgk] at hok
      exact gval8_eq_canon_of_checkRaw F es hlen hloop idx0 p hok
    | false =>
      simp only [heq] at hlook
      exact hl es hlen hloop idx hidx hlook
  | false =>
    simp only [hle] at hlook
    exact hr es hlen hloop idx hidx hlook

lemma lookupRaw_sound_of_checkRawTree {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    ∀ (t : RawNode) (ps ps' : List Perm8), checkRawTree t ps = some ps' →
    ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx < 232, lookupRaw t (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx)
  | .leaf, _, _, _ => by
    intro _ _ _ idx hidx hlook; unfold lookupRaw at hlook; omega
  | .node _ _ _ _, [], _, hok => by
    simp [checkRawTree] at hok
  | .node k idx0 l r, p :: ps, ps', hok => by
    unfold checkRawTree at hok
    cases hc : checkRawEntry k idx0 p with
    | false => simp [hc] at hok
    | true =>
      simp only [hc, ↓reduceIte] at hok
      cases hl : checkRawTree l ps with
      | none => simp [hl] at hok
      | some ps1 =>
        simp only [hl] at hok
        exact lookupRaw_node_sound F k idx0 p l r hc
          (lookupRaw_sound_of_checkRawTree F l ps ps1 hl)
          (lookupRaw_sound_of_checkRawTree F r ps1 ps' hok)

structure L8 where
  v0 : ℕ
  v1 : ℕ
  v2 : ℕ
  v3 : ℕ
  v4 : ℕ
  v5 : ℕ
  v6 : ℕ
  v7 : ℕ
  deriving DecidableEq

def crossP (a b : ℕ) : ℕ :=
  match a with
  | 0 =>
    match b with
    | 0 => 32768
    | 1 => 1048576
    | 2 => 33554432
    | _ => 1073741824
  | 1 =>
    match b with
    | 0 => 35184372088832
    | 1 => 1125899906842624
    | 2 => 36028797018963968
    | _ => 1152921504606846976
  | 2 =>
    match b with
    | 0 => 1180591620717411303424
    | 1 => 37778931862957161709568
    | 2 => 1208925819614629174706176
    | _ => 38685626227668133590597632
  | _ =>
    match b with
    | 0 => 1237940039285380274899124224
    | 1 => 39614081257132168796771975168
    | 2 => 1267650600228229401496703205376
    | _ => 40564819207303340847894502572032

def crossQ (q : ℕ) (a b : L8) : ℕ :=
  match q with
  | 0 => 0
  | 2 => Nat.add (crossP a.v0 b.v0) (crossP a.v1 b.v1)
  | 4 =>
    Nat.add (Nat.add (crossP a.v0 b.v0) (crossP a.v1 b.v1))
            (Nat.add (crossP a.v2 b.v2) (crossP a.v3 b.v3))
  | 6 =>
    Nat.add (Nat.add (Nat.add (crossP a.v0 b.v0) (crossP a.v1 b.v1))
                     (Nat.add (crossP a.v2 b.v2) (crossP a.v3 b.v3)))
            (Nat.add (crossP a.v4 b.v4) (crossP a.v5 b.v5))
  | _ =>
    Nat.add (Nat.add (Nat.add (crossP a.v0 b.v0) (crossP a.v1 b.v1))
                     (Nat.add (crossP a.v2 b.v2) (crossP a.v3 b.v3)))
            (Nat.add (Nat.add (crossP a.v4 b.v4) (crossP a.v5 b.v5))
                     (Nat.add (crossP a.v6 b.v6) (crossP a.v7 b.v7)))

def toL8 {q : ℕ} (leg : Fin q → Fin 4) : L8 :=
  let get (k : ℕ) : ℕ := if h : k < q then (leg ⟨k, h⟩).1 else 0
  ⟨get 0, get 1, get 2, get 3, get 4, get 5, get 6, get 7⟩

def listToL8 (v : List (Fin 4)) : L8 :=
  let get (k : ℕ) : ℕ := (v.getD k 0).1
  ⟨get 0, get 1, get 2, get 3, get 4, get 5, get 6, get 7⟩

private lemma crossP_eq (a b : Fin 4) :
    crossP a.1 b.1 = 32 ^ pairCode8 (castL8 a, castR8 b) := by
  fin_cases a <;> fin_cases b <;> decide +kernel

lemma graphKey8_append (L1 L2 : List (Fin 8 × Fin 8)) :
    graphKey8 (L1 ++ L2) = graphKey8 L1 + graphKey8 L2 := by
  unfold graphKey8
  rw [List.foldl_append]
  have hadd : ∀ (L : List (Fin 8 × Fin 8)) (a : ℕ),
      L.foldl (fun acc e ↦ acc + pow32Table (pairCode8 e)) a
        = a + L.foldl (fun acc e ↦ acc + pow32Table (pairCode8 e)) 0 := by
    intro L
    induction L with
    | nil => intro a; simp
    | cons hd tl ih =>
      intro a
      simp only [List.foldl_cons, zero_add]
      rw [ih (a + _), ih (pow32Table _)]; omega
  exact hadd L2 _

lemma graphKey8_glueHalfGraphs {q : ℕ} (hq : q = 0 ∨ q = 2 ∨ q = 4 ∨ q = 6 ∨ q = 8)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) :
    graphKey8 (glueHalfGraphs edL legL edR legR)
      = Nat.add (Nat.add (graphKey8 (edL.map fun e ↦ (castL8 e.1, castL8 e.2)))
                         (graphKey8 (edR.map fun e ↦ (castR8 e.1, castR8 e.2))))
                (crossQ q (toL8 legL) (toL8 legR)) := by
  unfold glueHalfGraphs
  rw [graphKey8_append, graphKey8_append]
  change (_ : ℕ) + _ + _ = (_ + _) + _
  congr 1
  have hl_cross : ∀ e ∈ (List.ofFn fun t : Fin q ↦ (castL8 (legL t), castR8 (legR t))),
      e.1 ≠ e.2 := by
    intro e he
    rcases List.mem_ofFn.1 he with ⟨t, rfl⟩
    exact castL8_ne_castR8 _ _
  rw [graphKey8_eq_sum_map _ hl_cross]
  rcases hq with rfl | rfl | rfl | rfl | rfl
  · simp [crossQ]
  · simp only [List.ofFn_succ, List.ofFn_zero, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, add_zero, crossQ, toL8]
    change _ + _ = crossP (legL 0).1 (legR 0).1 + crossP (legL 1).1 (legR 1).1
    simp only [crossP_eq]; rfl
  · simp only [List.ofFn_succ, List.ofFn_zero, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, add_zero, crossQ, toL8]
    change _ + (_ + (_ + _))
      = (crossP (legL 0).1 (legR 0).1 + crossP (legL 1).1 (legR 1).1)
        + (crossP (legL 2).1 (legR 2).1 + crossP (legL 3).1 (legR 3).1)
    simp only [crossP_eq]
    have h4 : ∀ a b c d : ℕ, a + (b + (c + d)) = (a + b) + (c + d) := fun _ _ _ _ ↦ by omega
    exact h4 _ _ _ _
  · simp only [List.ofFn_succ, List.ofFn_zero, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, add_zero, crossQ, toL8]
    change _ + (_ + (_ + (_ + (_ + _))))
      = ((crossP (legL 0).1 (legR 0).1 + crossP (legL 1).1 (legR 1).1)
          + (crossP (legL 2).1 (legR 2).1 + crossP (legL 3).1 (legR 3).1))
        + (crossP (legL 4).1 (legR 4).1 + crossP (legL 5).1 (legR 5).1)
    simp only [crossP_eq]
    have h6 : ∀ a b c d e f : ℕ,
        a + (b + (c + (d + (e + f)))) = ((a + b) + (c + d)) + (e + f) :=
      fun _ _ _ _ _ _ ↦ by omega
    exact h6 _ _ _ _ _ _
  · simp only [List.ofFn_succ, List.ofFn_zero, List.map_cons, List.map_nil, List.sum_cons,
      List.sum_nil, add_zero, crossQ, toL8]
    change _ + (_ + (_ + (_ + (_ + (_ + (_ + _))))))
      = ((crossP (legL 0).1 (legR 0).1 + crossP (legL 1).1 (legR 1).1)
          + (crossP (legL 2).1 (legR 2).1 + crossP (legL 3).1 (legR 3).1))
        + ((crossP (legL 4).1 (legR 4).1 + crossP (legL 5).1 (legR 5).1)
          + (crossP (legL 6).1 (legR 6).1 + crossP (legL 7).1 (legR 7).1))
    simp only [crossP_eq]
    have h8 : ∀ a b c d e f g h : ℕ,
        a + (b + (c + (d + (e + (f + (g + h))))))
          = ((a + b) + (c + d)) + ((e + f) + (g + h)) :=
      fun _ _ _ _ _ _ _ _ ↦ by omega
    exact h8 _ _ _ _ _ _ _ _

lemma glueHalfGraphs_len {q : ℕ} (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4) :
    (glueHalfGraphs edL legL edR legR).length = edL.length + edR.length + q := by
  simp [glueHalfGraphs]; omega

lemma glueHalfGraphs_loop {q : ℕ} (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4)
    (hL : ∀ e ∈ edL, e.1 ≠ e.2) (hR : ∀ e ∈ edR, e.1 ≠ e.2) :
    ∀ e ∈ glueHalfGraphs edL legL edR legR, e.1 ≠ e.2 := by
  intro e he
  simp only [glueHalfGraphs, List.mem_append, List.mem_map, List.mem_ofFn] at he
  rcases he with (⟨x, hx, rfl⟩ | ⟨x, hx, rfl⟩) | ⟨t, rfl⟩
  · exact fun h ↦ hL x hx (castL8_inj h)
  · exact fun h ↦ hR x hx (castR8_inj h)
  · exact castL8_ne_castR8 _ _

def intIsZero : Int → Bool
  | Int.ofNat 0 => true
  | _ => false

lemma intIsZero_eq_true {x : Int} (h : intIsZero x = true) : x = 0 := by
  cases x with
  | ofNat n =>
    cases n with
    | zero => rfl
    | succ _ => exact False.elim (Bool.false_ne_true h)
  | negSucc _ => exact False.elim (Bool.false_ne_true h)

def addSp (idx : ℕ) (w : Int) : List (ℕ × Int) → List (ℕ × Int)
  | [] => match intIsZero w with | true => [] | false => [(idx, w)]
  | (i, c) :: rest =>
    match Nat.beq i idx with
    | true =>
      let s := Int.add c w
      match intIsZero s with
      | true => rest
      | false => (i, s) :: rest
    | false => (i, c) :: addSp idx w rest

def evalSp (g : ℕ → ℝ) (sp : List (ℕ × Int)) : ℝ :=
  (sp.map fun ic ↦ (ic.2 : ℝ) * g ic.1).sum

lemma evalSp_addSp (g : ℕ → ℝ) (idx : ℕ) (w : Int) :
    ∀ sp : List (ℕ × Int), evalSp g (addSp idx w sp) = evalSp g sp + (w : ℝ) * g idx
  | [] => by
    unfold addSp
    cases h : intIsZero w with
    | true =>
      have hw : w = 0 := intIsZero_eq_true h
      subst hw; simp [evalSp]
    | false => simp [evalSp]
  | (i, c) :: rest => by
    unfold addSp
    cases hbeq : Nat.beq i idx with
    | true =>
      have hi : i = idx := Nat.eq_of_beq_eq_true hbeq
      subst hi
      dsimp only
      cases hs : intIsZero (Int.add c w) with
      | true =>
        have hcw : c + w = 0 := intIsZero_eq_true hs
        have hcwR : (c : ℝ) + (w : ℝ) = 0 := by exact_mod_cast hcw
        simp only [evalSp, List.map_cons, List.sum_cons]
        have hmul : (c : ℝ) * g i + (w : ℝ) * g i = 0 := by
          rw [← add_mul, hcwR, zero_mul]
        linarith
      | false =>
        simp only [evalSp, List.map_cons, List.sum_cons]
        change ((c + w : Int) : ℝ) * g i + _ = _
        push_cast; ring
    | false =>
      simp only [evalSp, List.map_cons, List.sum_cons]
      have ih := evalSp_addSp g idx w rest
      dsimp only [evalSp] at ih
      rw [ih]; ring

def checkPairGo (root : RawNode) (q kb : ℕ) (li : L8) :
    List (ℕ × Int) → List (L8 × Int) → Bool
  | acc, [] => acc.isEmpty
  | acc, (v, w) :: rest =>
    let idx := lookupRaw root (Nat.add kb (crossQ q li v))
    match Nat.ble idx 231 with
    | true => checkPairGo root q kb li (addSp idx w acc) rest
    | false => false

lemma checkPairGo_sound {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (root : RawNode)
    (hroot : ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx, idx < 232 → lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx))
    (hq : q = 0 ∨ q = 2 ∨ q = 4 ∨ q = 6 ∨ q = 8)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4))
    (hlen : edL.length + edR.length + q < 32)
    (hL : ∀ e ∈ edL, e.1 ≠ e.2) (hR : ∀ e ∈ edR, e.1 ≠ e.2)
    (kb : ℕ)
    (hkb : kb = Nat.add (graphKey8 (edL.map fun e ↦ (castL8 e.1, castL8 e.2)))
                        (graphKey8 (edR.map fun e ↦ (castR8 e.1, castR8 e.2))))
    (ts : List ((Fin q → Fin 4) × Int)) (tsL8 : List (L8 × Int))
    (hts : tsL8 = ts.map fun vw ↦ (toL8 vw.1, vw.2))
    (expected : List (ℕ × Int))
    (hok : checkPairGo root q kb (toL8 legL)
      (expected.map fun ic ↦ (ic.1, -ic.2)) tsL8 = true) :
    (ts.map fun vw ↦ (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum
      = evalSp (fun i ↦ gval8 F (canonGraph232 i)) expected := by
  let gC : ℕ → ℝ := fun i ↦ gval8 F (canonGraph232 i)
  have hgo : ∀ (ts' : List ((Fin q → Fin 4) × Int)) (acc : List (ℕ × Int)),
      checkPairGo root q kb (toL8 legL) acc (ts'.map fun vw ↦ (toL8 vw.1, vw.2)) = true →
      evalSp gC acc +
        (ts'.map fun vw ↦ (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum = 0 := by
    intro ts'
    induction ts' with
    | nil =>
      intro acc h
      simp only [List.map_nil, checkPairGo] at h
      cases acc with
      | nil => simp [evalSp]
      | cons _ _ => simp at h
    | cons hd tl ih =>
      intro acc h
      rcases hd with ⟨v, w⟩
      simp only [List.map_cons, checkPairGo] at h ⊢
      set idx := lookupRaw root (Nat.add kb (crossQ q (toL8 legL) (toL8 v))) with hidx_def
      cases hble : Nat.ble idx 231 with
      | false => simp [hble] at h
      | true =>
        simp only [hble] at h
        have hlt : idx < 232 := by have := Nat.le_of_ble_eq_true hble; omega
        have hgk : graphKey8 (glueHalfGraphs edL legL edR v)
            = Nat.add kb (crossQ q (toL8 legL) (toL8 v)) := by
          rw [hkb]; exact graphKey8_glueHalfGraphs hq edL legL edR v
        have hge : gval8 F (glueHalfGraphs edL legL edR v) = gC idx := by
          apply hroot _ (by rw [glueHalfGraphs_len]; exact hlen)
            (glueHalfGraphs_loop edL legL edR v hL hR) idx hlt
          rw [hgk, ← hidx_def]
        have hrec := ih (addSp idx w acc) h
        rw [evalSp_addSp gC idx w acc] at hrec
        rw [List.sum_cons, hge]
        linarith only [hrec]
  rw [hts] at hok
  have hres := hgo ts (expected.map fun ic ↦ (ic.1, -ic.2)) hok
  have hneg : ∀ L : List (ℕ × Int),
      evalSp gC (L.map fun ic ↦ (ic.1, -ic.2)) = -evalSp gC L := by
    intro L
    unfold evalSp
    rw [List.map_map]
    induction L with
    | nil => simp
    | cons hd tl ih =>
      simp only [List.map_cons, List.sum_cons, Function.comp_def, Int.cast_neg] at ih ⊢
      linarith
  change _ = evalSp gC expected
  linarith only [hres, hneg expected]

def buildTermsRInt {q : ℕ} (blockOf : Fin q → ℕ) (outer : List (List (Fin q) × Int))
    (groups : List (List (Fin outer.length) × List (List (Fin 4)))) :
    List ((Fin q → Fin 4) × Int) :=
  groups.flatMap fun gr ↦
    let sSum : Int := (gr.1.map fun k ↦ outer[k].2).sum
    if sSum == 0 then []
    else
      let w : Int := sSum * Int.ofNat (ginCard blockOf / gr.2.length)
      gr.2.map fun v ↦ (listToLeg v, w)

lemma normDen_mul_buildTermsR_eq_buildTermsRInt {d q : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (blockOf : Fin q → ℕ) (outer : List (List (Fin q) × Int))
    (hout : isValidOuter blockOf outer = true)
    (edL : List (Fin 4 × Fin 4)) (legL : Fin q → Fin 4)
    (edR : List (Fin 4 × Fin 4)) (legR : Fin q → Fin 4)
    (groups : List (List (Fin outer.length) × List (List (Fin 4))))
    (hcg : checkOrbitGroups blockOf outer legR groups = true) :
    ((ginCard blockOf * outer.length : ℕ) : ℝ) *
      ((buildTermsR outer groups).map fun vw ↦
        (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum
    = ((buildTermsRInt blockOf outer groups).map fun vw ↦
        (vw.2 : ℝ) * gval8 F (glueHalfGraphs edL legL edR vw.1)).sum := by
  classical
  have hout_pos : 0 < outer.length := by
    unfold isValidOuter at hout
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hout
    exact hout.1.1.1.1.1
  have hgin_pos : 0 < ginCard blockOf := by
    rw [← youngSubgroup_card_eq blockOf]
    exact Fintype.card_pos
  unfold checkOrbitGroups at hcg
  simp only [Bool.and_eq_true, List.all_eq_true] at hcg
  have hgrps := hcg.2
  have hsum_flatMap : ∀ (L : List (List (Fin outer.length) × List (List (Fin 4))))
      (f : List (Fin outer.length) × List (List (Fin 4)) → List ℝ),
      (L.flatMap f).sum = (L.map fun a ↦ (f a).sum).sum := by
    intro L f
    induction L with
    | nil => simp
    | cons hd tl ih => simp [ih]
  unfold buildTermsR buildTermsRInt
  rw [List.map_flatMap, List.map_flatMap, hsum_flatMap, hsum_flatMap, ← List.sum_map_mul_left]
  congr 1
  refine List.map_congr_left fun gr hgr ↦ ?_
  have hcg_gr := hgrps gr hgr
  rcases gr with ⟨idxs, orb⟩
  unfold checkOrbitGroup at hcg_gr
  cases idxs with
  | nil => simp at hcg_gr
  | cons k0 rest =>
    dsimp only at hcg_gr ⊢
    simp only [Bool.and_eq_true] at hcg_gr
    set sSum : Int := ((k0 :: rest).map fun k ↦ outer[k].2).sum
    by_cases hs0 : sSum = 0
    · have hbeq : (sSum == 0) = true := beq_iff_eq.2 hs0
      simp only [hbeq, ↓reduceIte, List.map_nil, List.sum_nil, mul_zero]
    · have hbeq : (sSum == 0) = false := beq_false_of_ne hs0
      have horb_cond := hcg_gr.2
      simp only [hbeq, Bool.false_eq_true, ↓reduceIte] at horb_cond ⊢
      simp only [Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at horb_cond
      have horb_card : orb.length * stabCard blockOf
          (fun t ↦ legR (applyPermList outer[k0].1 t)) = ginCard blockOf := horb_cond.2
      have horb_pos : 0 < orb.length := by
        by_contra h0
        have hlen0 : orb.length = 0 := by omega
        rw [hlen0, zero_mul] at horb_card
        omega
      have hdiv_eq : orb.length * (ginCard blockOf / orb.length) = ginCard blockOf := by
        rw [← horb_card, Nat.mul_div_right _ horb_pos]
      rw [List.map_map, List.map_map, ← List.sum_map_mul_left]
      congr 1
      refine List.map_congr_left fun v _ ↦ ?_
      dsimp only [Function.comp_def]
      have hout_ne : (outer.length : ℝ) ≠ 0 := by exact_mod_cast hout_pos.ne'
      have horb_ne : (orb.length : ℝ) ≠ 0 := by exact_mod_cast horb_pos.ne'
      have hdivR : (orb.length : ℝ) * ((ginCard blockOf / orb.length : ℕ) : ℝ)
          = (ginCard blockOf : ℝ) := by exact_mod_cast hdiv_eq
      push_cast
      rw [← hdivR]
      simp only [Int.ofNat_eq_natCast, Int.cast_natCast]
      field_simp [hout_ne, horb_ne]

def legKey4 : List (Fin 4) → ℕ
  | [] => 0
  | x :: xs => Nat.add x.1 (Nat.mul 4 (legKey4 xs))

def isSortedStrictLeg : List (List (Fin 4)) → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest =>
    Nat.ble (Nat.add (legKey4 a) 1) (legKey4 b) && isSortedStrictLeg (b :: rest)

private lemma pairwise_lt_of_isSortedStrictLeg : ∀ L : List (List (Fin 4)),
    isSortedStrictLeg L = true → L.Pairwise (fun a b ↦ legKey4 a < legKey4 b)
  | [] => fun _ ↦ List.Pairwise.nil
  | [_] => fun _ ↦ List.pairwise_singleton _ _
  | a :: b :: rest => fun h ↦ by
    simp only [isSortedStrictLeg, Bool.and_eq_true] at h
    have hab : legKey4 a < legKey4 b := by
      have := Nat.le_of_ble_eq_true h.1; change legKey4 a + 1 ≤ legKey4 b at this; omega
    have htl := pairwise_lt_of_isSortedStrictLeg (b :: rest) h.2
    refine List.Pairwise.cons (fun c hc ↦ ?_) htl
    rcases List.mem_cons.1 hc with rfl | hcr
    · exact hab
    · exact lt_trans hab ((List.pairwise_cons.1 htl).1 c hcr)

lemma nodup_of_isSortedStrictLeg {L : List (List (Fin 4))} (h : isSortedStrictLeg L = true) :
    L.Nodup :=
  (pairwise_lt_of_isSortedStrictLeg L h).imp fun hlt heq ↦ by rw [heq] at hlt; omega

def checkOrbitGroupFast {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) (legR : Fin q → Fin 4)
    (idxs : List (Fin outer.length)) (orb : List (List (Fin 4))) : Bool :=
  match idxs with
  | [] => false
  | k0 :: rest =>
    let v0 : Fin q → Fin 4 := fun t ↦ legR (applyPermList outer[k0].1 t)
    let allSame := (k0 :: rest).all fun k ↦
      sameHist blockOf v0 (fun t ↦ legR (applyPermList outer[k].1 t))
    let sSum : Int := ((k0 :: rest).map fun k ↦ outer[k].2).sum
    if sSum == 0 then
      allSame && orb.isEmpty
    else
      allSame &&
      isSortedStrictLeg orb &&
      orb.all (fun v ↦ decide (v.length == q) && sameHist blockOf v0 (listToLeg v)) &&
      decide (orb.length * stabCard blockOf v0 == ginCard blockOf)

def checkOrbitGroupsFast {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) (legR : Fin q → Fin 4)
    (groups : List (List (Fin outer.length) × List (List (Fin 4)))) : Bool :=
  let flat := groups.flatMap Prod.fst
  decide flat.Nodup &&
  decide (flat.length == outer.length) &&
  groups.all fun gr ↦ checkOrbitGroupFast blockOf outer legR gr.1 gr.2

lemma checkOrbitGroups_of_fast {q : ℕ} (blockOf : Fin q → ℕ)
    (outer : List (List (Fin q) × Int)) (legR : Fin q → Fin 4)
    (groups : List (List (Fin outer.length) × List (List (Fin 4))))
    (h : checkOrbitGroupsFast blockOf outer legR groups = true) :
    checkOrbitGroups blockOf outer legR groups = true := by
  unfold checkOrbitGroupsFast at h
  unfold checkOrbitGroups
  simp only [Bool.and_eq_true, List.all_eq_true] at h ⊢
  refine ⟨h.1, fun gr hgr ↦ ?_⟩
  have hg := h.2 gr hgr
  rcases gr with ⟨idxs, orb⟩
  unfold checkOrbitGroupFast at hg
  unfold checkOrbitGroup
  cases idxs with
  | nil => exact hg
  | cons k0 rest =>
    dsimp only at hg ⊢
    cases hs : (((k0 :: rest).map fun k ↦ outer[k].2).sum == 0) with
    | true => simp only [hs, ↓reduceIte] at hg ⊢; exact hg
    | false =>
      simp only [hs, Bool.false_eq_true, ↓reduceIte, Bool.and_eq_true] at hg ⊢
      exact ⟨hg.1.1.1, ⟨⟨decide_eq_true (nodup_of_isSortedStrictLeg hg.1.1.2), hg.1.2⟩, hg.2⟩⟩

/-! #### Strict integer vector tree `IVec` for Stage 3 block-SOS summation -/

inductive IVec : ℕ → Type
  | leaf (v : Int) : IVec 0
  | node {k : ℕ} (l r : IVec k) : IVec (k + 1)
  deriving DecidableEq

def IVec.zero : (k : ℕ) → IVec k
  | 0 => .leaf 0
  | k + 1 => .node (IVec.zero k) (IVec.zero k)

def IVec.addAtStrict : ∀ {k : ℕ}, IVec k → ℕ → Int → IVec k
  | 0, .leaf v, _, w =>
    let s := Int.add v w
    match intIsZero s with | true => .leaf 0 | false => .leaf s
  | 1, .node l r, i, w =>
    match Nat.beq (Nat.mod i 2) 0 with
    | true => match l.addAtStrict (Nat.div i 2) w with | .leaf v => .node (.leaf v) r
    | false => match r.addAtStrict (Nat.div i 2) w with | .leaf v => .node l (.leaf v)
  | _ + 2, .node l r, i, w =>
    match Nat.beq (Nat.mod i 2) 0 with
    | true => match l.addAtStrict (Nat.div i 2) w with | .node ll lr => .node (.node ll lr) r
    | false => match r.addAtStrict (Nat.div i 2) w with | .node rl rr => .node l (.node rl rr)

def IVec.add : ∀ {k : ℕ}, IVec k → IVec k → IVec k
  | 0, .leaf a, .leaf b => .leaf (Int.add a b)
  | _ + 1, .node l1 r1, .node l2 r2 => .node (l1.add l2) (r1.add r2)

def IVec.scale (s : Int) : ∀ {k : ℕ}, IVec k → IVec k
  | 0, .leaf a => .leaf (Int.mul s a)
  | _ + 1, .node l r => .node (IVec.scale s l) (IVec.scale s r)

def IVec.eval : ∀ {k : ℕ}, (ℕ → ℝ) → IVec k → ℝ
  | 0, g, .leaf v => (v : ℝ) * g 0
  | _ + 1, g, .node l r => l.eval (fun j ↦ g (2 * j)) + r.eval (fun j ↦ g (2 * j + 1))

def VecTree.getQ : ∀ {m : ℕ}, VecTree ℚ m → ℕ → ℚ
  | 0, .leaf v, _ => v
  | _ + 1, .node l r, j => if j % 2 == 0 then l.getQ (j / 2) else r.getQ (j / 2)

def IVec.getI : ∀ {m : ℕ}, IVec m → ℕ → Int
  | 0, .leaf v, _ => v
  | _ + 1, .node l r, j => if j % 2 == 0 then l.getI (j / 2) else r.getI (j / 2)

lemma IVec.eval_zero : ∀ (k : ℕ) (g : ℕ → ℝ), (IVec.zero k).eval g = 0
  | 0, g => by simp [IVec.zero, IVec.eval]
  | k + 1, g => by simp [IVec.zero, IVec.eval, IVec.eval_zero k]

lemma IVec.eval_add : ∀ {k : ℕ} (g : ℕ → ℝ) (t1 t2 : IVec k),
    (t1.add t2).eval g = t1.eval g + t2.eval g
  | 0, g, .leaf a, .leaf b => by
    change ((a + b : Int) : ℝ) * g 0 = (a : ℝ) * g 0 + (b : ℝ) * g 0
    push_cast; ring
  | _ + 1, g, .node l1 r1, .node l2 r2 => by
    simp only [IVec.add, IVec.eval, IVec.eval_add]; ring

lemma IVec.eval_scale (s : Int) : ∀ {k : ℕ} (g : ℕ → ℝ) (t : IVec k),
    (IVec.scale s t).eval g = (s : ℝ) * t.eval g
  | 0, g, .leaf a => by
    change ((s * a : Int) : ℝ) * g 0 = (s : ℝ) * ((a : ℝ) * g 0)
    push_cast; ring
  | _ + 1, g, .node l r => by
    simp only [IVec.scale, IVec.eval, IVec.eval_scale]; ring

lemma IVec.eval_addAtStrict : ∀ {k : ℕ} (g : ℕ → ℝ) (t : IVec k) (i : ℕ),
    i < 2 ^ k → ∀ (w : Int), (t.addAtStrict i w).eval g = t.eval g + (w : ℝ) * g i
  | 0, g, .leaf v, i, hi, w => by
    have hi0 : i = 0 := by omega
    subst hi0
    unfold IVec.addAtStrict
    dsimp only
    cases hs : intIsZero (Int.add v w) with
    | true =>
      have hvw : v + w = 0 := intIsZero_eq_true hs
      have hvwR : (v : ℝ) + (w : ℝ) = 0 := by exact_mod_cast hvw
      simp only [IVec.eval, Int.cast_zero, zero_mul]
      have hmul : (v : ℝ) * g 0 + (w : ℝ) * g 0 = 0 := by
        rw [← add_mul, hvwR, zero_mul]
      linarith
    | false =>
      simp only [IVec.eval]
      change ((v + w : Int) : ℝ) * g 0 = _
      push_cast; ring
  | 1, g, .node l r, i, hi, w => by
    unfold IVec.addAtStrict
    cases hmod : Nat.beq (Nat.mod i 2) 0 with
    | true =>
      have hev : i % 2 = 0 := Nat.eq_of_beq_eq_true hmod
      have hdiv : Nat.div i 2 < 2 ^ 0 := by change i / 2 < 1; omega
      have hrec := IVec.eval_addAtStrict (fun j ↦ g (2 * j)) l (Nat.div i 2) hdiv w
      simp only [hmod]
      cases hst : l.addAtStrict (Nat.div i 2) w with
      | leaf v =>
        rw [hst] at hrec
        simp only [IVec.eval] at hrec ⊢
        have hi_eq : 2 * Nat.div i 2 = i := by change 2 * (i / 2) = i; omega
        rw [hrec, hi_eq]; ring
    | false =>
      have hne : i % 2 ≠ 0 := fun h ↦ by
        have h1 : Nat.beq (Nat.mod i 2) 0 = true := by change (i % 2 == 0) = true; simp [h]
        simp [hmod] at h1
      have hdiv : Nat.div i 2 < 2 ^ 0 := by change i / 2 < 1; omega
      have hrec := IVec.eval_addAtStrict (fun j ↦ g (2 * j + 1)) r (Nat.div i 2) hdiv w
      simp only [hmod]
      cases hst : r.addAtStrict (Nat.div i 2) w with
      | leaf v =>
        rw [hst] at hrec
        simp only [IVec.eval] at hrec ⊢
        have hi_eq : 2 * Nat.div i 2 + 1 = i := by change 2 * (i / 2) + 1 = i; omega
        rw [hrec, hi_eq]; ring
  | k + 2, g, .node l r, i, hi, w => by
    unfold IVec.addAtStrict
    cases hmod : Nat.beq (Nat.mod i 2) 0 with
    | true =>
      have hev : i % 2 = 0 := Nat.eq_of_beq_eq_true hmod
      have hdiv : Nat.div i 2 < 2 ^ (k + 1) := by change i / 2 < _; rw [pow_succ] at hi; omega
      have hrec := IVec.eval_addAtStrict (fun j ↦ g (2 * j)) l (Nat.div i 2) hdiv w
      simp only [hmod]
      cases hst : l.addAtStrict (Nat.div i 2) w with
      | node ll lr =>
        rw [hst] at hrec
        simp only [IVec.eval] at hrec ⊢
        have hi_eq : 2 * Nat.div i 2 = i := by change 2 * (i / 2) = i; omega
        rw [hrec, hi_eq]; ring
    | false =>
      have hne : i % 2 ≠ 0 := fun h ↦ by
        have h1 : Nat.beq (Nat.mod i 2) 0 = true := by change (i % 2 == 0) = true; simp [h]
        simp [hmod] at h1
      have hdiv : Nat.div i 2 < 2 ^ (k + 1) := by change i / 2 < _; rw [pow_succ] at hi; omega
      have hrec := IVec.eval_addAtStrict (fun j ↦ g (2 * j + 1)) r (Nat.div i 2) hdiv w
      simp only [hmod]
      cases hst : r.addAtStrict (Nat.div i 2) w with
      | node rl rr =>
        rw [hst] at hrec
        simp only [IVec.eval] at hrec ⊢
        have hi_eq : 2 * Nat.div i 2 + 1 = i := by change 2 * (i / 2) + 1 = i; omega
        rw [hrec, hi_eq]; ring

def addScaledSpInt (scale : Int) (sp : List (ℕ × Int)) (t : IVec 8) : IVec 8 :=
  sp.foldl (fun acc ic ↦ acc.addAtStrict ic.1 (Int.mul scale ic.2)) t

lemma eval_addScaledSpInt (g : ℕ → ℝ) (scale : Int) :
    ∀ (sp : List (ℕ × Int)) (t : IVec 8),
      (∀ ic ∈ sp, ic.1 < 256) →
      (addScaledSpInt scale sp t).eval g = t.eval g + (scale : ℝ) * evalSp g sp
  | [], t, _ => by simp [addScaledSpInt, evalSp]
  | (i, c) :: rest, t, hlt => by
    unfold addScaledSpInt
    simp only [List.foldl_cons]
    have hi : i < 256 := hlt (i, c) (List.mem_cons_self ..)
    have hrest : ∀ ic ∈ rest, ic.1 < 256 := fun ic hic ↦ hlt ic (List.mem_cons_of_mem _ hic)
    have ih := eval_addScaledSpInt g scale rest (t.addAtStrict i (Int.mul scale c)) hrest
    dsimp only [addScaledSpInt] at ih
    rw [ih, IVec.eval_addAtStrict g t i hi (Int.mul scale c)]
    simp only [evalSp, List.map_cons, List.sum_cons]
    change _ + ((scale * c : Int) : ℝ) * g i + _ = _
    push_cast; ring

def strictAddInt (a b : Int) : Int :=
  let s := Int.add a b
  match intIsZero s with | true => 0 | false => s

lemma strictAddInt_eq (a b : Int) : strictAddInt a b = a + b := by
  unfold strictAddInt
  dsimp only
  cases h : intIsZero (Int.add a b) with
  | true => exact (intIsZero_eq_true h).symm
  | false => rfl

def dotFColOneGo (acc : Int) : List Int → List Int → Int
  | [], _ => acc
  | _, [] => acc
  | fi :: ci, fj :: cj => dotFColOneGo (strictAddInt acc (Int.mul fi fj)) ci cj

def dotFColBigGo (acc : Int) : List ℕ → List Int → List Int → Int
  | [], _, _ => acc
  | _, [], _ => acc
  | _, _, [] => acc
  | dk :: ds, fi :: ci, fj :: cj =>
    dotFColBigGo (strictAddInt acc (Int.mul (Int.ofNat dk) (Int.mul fi fj))) ds ci cj

def dotFColSplit (denOne : ℕ) (ci1 cj1 : List Int)
    (Dbig : List ℕ) (ciB cjB : List Int) : Int :=
  let s1 := dotFColOneGo 0 ci1 cj1
  let base := match intIsZero s1 with | true => 0 | false => Int.mul (Int.ofNat denOne) s1
  dotFColBigGo base Dbig ciB cjB

lemma dotFColOneGo_eq : ∀ (ci cj : List Int), ci.length = cj.length → ∀ (acc : Int),
    (dotFColOneGo acc ci cj : ℝ)
      = (acc : ℝ) + ∑ k : Fin ci.length, ((ci.getD k.1 0 : ℝ) * (cj.getD k.1 0 : ℝ))
  | [], [], _, acc => by simp [dotFColOneGo]
  | [], _ :: _, hlen, _ => by simp at hlen
  | _ :: _, [], hlen, _ => by simp at hlen
  | fi :: ci, fj :: cj, hlen, acc => by
    simp only [List.length_cons, Nat.succ.injEq] at hlen
    change (dotFColOneGo (strictAddInt acc (Int.mul fi fj)) ci cj : ℝ) = _
    rw [dotFColOneGo_eq ci cj hlen, strictAddInt_eq]
    have hsum : (∑ k : Fin (fi :: ci).length,
          ((fi :: ci).getD k.1 0 : ℝ) * ((fj :: cj).getD k.1 0 : ℝ))
        = (fi : ℝ) * (fj : ℝ)
          + ∑ k : Fin ci.length, (ci.getD k.1 0 : ℝ) * (cj.getD k.1 0 : ℝ) := by
      simp only [List.length_cons]
      rw [Fin.sum_univ_succ]; simp
    rw [hsum]
    change ((acc + fi * fj : Int) : ℝ) + _ = _
    push_cast; ring

lemma dotFColBigGo_eq : ∀ (ds : List ℕ) (ci cj : List Int),
    ds.length = ci.length → ds.length = cj.length → ∀ (acc : Int),
    (dotFColBigGo acc ds ci cj : ℝ)
      = (acc : ℝ) + ∑ k : Fin ds.length,
          ((ds.getD k.1 0 : ℕ) : ℝ) * (ci.getD k.1 0 : ℝ) * (cj.getD k.1 0 : ℝ)
  | [], [], [], _, _, acc => by simp [dotFColBigGo]
  | [], _ :: _, _, h1, _, _ => by simp at h1
  | [], [], _ :: _, _, h2, _ => by simp at h2
  | _ :: _, [], _, h1, _, _ => by simp at h1
  | _ :: _, _ :: _, [], _, h2, _ => by simp at h2
  | d0 :: dt, fi :: ci, fj :: cj, h1, h2, acc => by
    simp only [List.length_cons, Nat.succ.injEq] at h1 h2
    change (dotFColBigGo (strictAddInt acc (Int.mul (Int.ofNat d0) (Int.mul fi fj)))
      dt ci cj : ℝ) = _
    rw [dotFColBigGo_eq dt ci cj h1 h2, strictAddInt_eq]
    have hsum : (∑ k : Fin (d0 :: dt).length,
          (((d0 :: dt).getD k.1 0 : ℕ) : ℝ) * ((fi :: ci).getD k.1 0 : ℝ)
            * ((fj :: cj).getD k.1 0 : ℝ))
        = (d0 : ℝ) * (fi : ℝ) * (fj : ℝ)
          + ∑ k : Fin dt.length,
              ((dt.getD k.1 0 : ℕ) : ℝ) * (ci.getD k.1 0 : ℝ) * (cj.getD k.1 0 : ℝ) := by
      simp only [List.length_cons]
      rw [Fin.sum_univ_succ]; simp
    rw [hsum]
    change ((acc + (d0 : Int) * (fi * fj) : Int) : ℝ) + _ = _
    push_cast; ring

lemma dotFColSplit_eq (denOne n1 : ℕ) (ci1 cj1 : List Int)
    (h1i : ci1.length = n1) (h1j : cj1.length = n1)
    (Dbig : List ℕ) (ciB cjB : List Int)
    (hBi : Dbig.length = ciB.length) (hBj : Dbig.length = cjB.length) :
    (dotFColSplit denOne ci1 cj1 Dbig ciB cjB : ℝ)
      = (denOne : ℝ) * (∑ k : Fin n1, (ci1.getD k.1 0 : ℝ) * (cj1.getD k.1 0 : ℝ))
        + ∑ k : Fin Dbig.length,
            ((Dbig.getD k.1 0 : ℕ) : ℝ) * (ciB.getD k.1 0 : ℝ) * (cjB.getD k.1 0 : ℝ) := by
  unfold dotFColSplit
  dsimp only
  rw [dotFColBigGo_eq Dbig ciB cjB hBi hBj]
  have hs1 : (dotFColOneGo 0 ci1 cj1 : ℝ)
      = ∑ k : Fin n1, (ci1.getD k.1 0 : ℝ) * (cj1.getD k.1 0 : ℝ) := by
    subst h1i
    simpa using dotFColOneGo_eq ci1 cj1 h1j.symm 0
  have hbase : ((match intIsZero (dotFColOneGo 0 ci1 cj1) with
      | true => (0 : Int)
      | false => Int.mul (Int.ofNat denOne) (dotFColOneGo 0 ci1 cj1) : Int) : ℝ)
      = (denOne : ℝ) * (dotFColOneGo 0 ci1 cj1 : ℝ) := by
    cases hz : intIsZero (dotFColOneGo 0 ci1 cj1) with
    | true =>
      have h0 : dotFColOneGo 0 ci1 cj1 = 0 := intIsZero_eq_true hz
      simp [h0]
    | false =>
      change (((denOne : Int) * dotFColOneGo 0 ci1 cj1 : Int) : ℝ) = _
      push_cast; rfl
  rw [hbase, hs1]

def accumBlockSplitRows (dim : ℕ) (rows : List (Fin dim))
    (gramInt : Fin dim → Fin dim → List (ℕ × Int))
    (denOne : ℕ) (FonesCol : Fin dim → List Int)
    (Dbig : List ℕ) (FbigCol : Fin dim → List Int) : IVec 8 :=
  rows.foldl (fun acc i ↦
    let ci1 := FonesCol i
    let ciB := FbigCol i
    (List.finRange dim).foldl (fun acc2 j ↦
      if i.1 ≤ j.1 then
        let gij := dotFColSplit denOne ci1 (FonesCol j) Dbig ciB (FbigCol j)
        match intIsZero gij with
        | true => acc2
        | false =>
          let mult : Int := if i.1 == j.1 then gij else Int.mul 2 gij
          addScaledSpInt mult (gramInt i j) acc2
      else acc2) acc) (IVec.zero 8)

lemma eval_accumBlockSplitRows {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (normDen : ℕ)
    (gramInt : Fin dim → Fin dim → List (ℕ × Int))
    (hlt : ∀ i j : Fin dim, i.1 ≤ j.1 → ∀ ic ∈ gramInt i j, ic.1 < 256)
    (hgram : ∀ i j : Fin dim, i.1 ≤ j.1 →
      (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt i j))
    (denOne : ℕ) (FonesCol : Fin dim → List Int)
    (Dbig : List ℕ) (FbigCol : Fin dim → List Int)
    (rows : List (Fin dim)) :
    (accumBlockSplitRows dim rows gramInt denOne FonesCol Dbig FbigCol).eval
        (fun k ↦ gval8 F (canonGraph232 k))
      = (rows.map fun i ↦ ∑ j : Fin dim,
          if i.1 ≤ j.1 then
            (if i.1 = j.1 then
              (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j) : ℝ)
             else
              2 * (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j) : ℝ))
              * ((normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j))
          else 0).sum := by
  let gC : ℕ → ℝ := fun k ↦ gval8 F (canonGraph232 k)
  let gv (i j : Fin dim) : ℝ :=
    (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
  let innerVal (i j : Fin dim) : ℝ :=
    if i.1 ≤ j.1 then
      (if i.1 = j.1 then
        (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j) : ℝ)
       else
        2 * (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j) : ℝ))
        * gv i j
    else 0
  have hfold_eval : ∀ (step : IVec 8 → Fin dim → IVec 8) (val : Fin dim → ℝ),
      (∀ t a, (step t a).eval gC = t.eval gC + val a) →
      ∀ (L : List (Fin dim)) (t : IVec 8),
        (L.foldl step t).eval gC = t.eval gC + (L.map val).sum := by
    intro step val hstep L
    induction L with
    | nil => intro t; simp
    | cons a tl ih =>
      intro t; simp only [List.foldl_cons, List.map_cons, List.sum_cons]
      rw [ih (step t a), hstep t a]; ring
  have hinner : ∀ (i : Fin dim) (t : IVec 8) (j : Fin dim),
      (if i.1 ≤ j.1 then
        let gij := dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j)
        match intIsZero gij with
        | true => t
        | false =>
          let mult : Int := if i.1 == j.1 then gij else Int.mul 2 gij
          addScaledSpInt mult (gramInt i j) t
      else t).eval gC = t.eval gC + innerVal i j := fun i t j ↦ by
    dsimp only [innerVal]
    by_cases hle : i.1 ≤ j.1
    · simp only [hle, ↓reduceIte]
      cases hz : intIsZero
          (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j)) with
      | true =>
        have h0 := intIsZero_eq_true hz
        simp [h0]
      | false =>
        rw [eval_addScaledSpInt gC _ (gramInt i j) t (hlt i j hle), ← hgram i j hle]
        by_cases hij : i.1 = j.1
        · simp [hij, gv]
        · have hbf : (i.1 == j.1) = false := beq_false_of_ne hij
          simp only [hij, hbf, Bool.false_eq_true, ↓reduceIte]
          change _ + ((2 * dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig
            (FbigCol i) (FbigCol j) : Int) : ℝ) * gv i j = _
          push_cast; ring
    · simp [hle]
  unfold accumBlockSplitRows
  rw [hfold_eval _ (fun i ↦ ((List.finRange dim).map (innerVal i)).sum)
    (fun t i ↦ hfold_eval _ (innerVal i) (hinner i) (List.finRange dim) t)
    rows (IVec.zero 8), IVec.eval_zero, zero_add]
  have hfin : ∀ (f : Fin dim → ℝ), ((List.finRange dim).map f).sum = ∑ i : Fin dim, f i := by
    intro f
    rw [← List.sum_toFinset _ (List.nodup_finRange dim)]
    have : (List.finRange dim).toFinset = Finset.univ := by ext x; simp
    rw [this]
  exact congrArg List.sum (List.map_congr_left fun i _ ↦ hfin (innerVal i))

lemma eval_accumBlockSplitRows_append {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (normDen : ℕ)
    (gramInt : Fin dim → Fin dim → List (ℕ × Int))
    (hlt : ∀ i j : Fin dim, i.1 ≤ j.1 → ∀ ic ∈ gramInt i j, ic.1 < 256)
    (hgram : ∀ i j : Fin dim, i.1 ≤ j.1 →
      (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt i j))
    (denOne : ℕ) (FonesCol : Fin dim → List Int)
    (Dbig : List ℕ) (FbigCol : Fin dim → List Int)
    (r1 r2 : List (Fin dim)) :
    (accumBlockSplitRows dim (r1 ++ r2) gramInt denOne FonesCol Dbig FbigCol).eval
        (fun k ↦ gval8 F (canonGraph232 k))
      = (accumBlockSplitRows dim r1 gramInt denOne FonesCol Dbig FbigCol).eval
          (fun k ↦ gval8 F (canonGraph232 k))
        + (accumBlockSplitRows dim r2 gramInt denOne FonesCol Dbig FbigCol).eval
          (fun k ↦ gval8 F (canonGraph232 k)) := by
  rw [eval_accumBlockSplitRows F H χ eds legs normDen gramInt hlt hgram,
    eval_accumBlockSplitRows F H χ eds legs normDen gramInt hlt hgram,
    eval_accumBlockSplitRows F H χ eds legs normDen gramInt hlt hgram,
    List.map_append, List.sum_append]

lemma block_sos_int_split_nonneg {d q dim : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (H : Subgroup (Equiv.Perm (Fin q))) [Fintype H] (χ : H →* ℝ)
    (hχ : ∀ g : H, χ g * χ g = 1)
    (eds : Fin dim → List (Fin 4 × Fin 4)) (legs : Fin dim → Fin q → Fin 4)
    (normDen : ℕ)
    (gramInt : Fin dim → Fin dim → List (ℕ × Int))
    (hlt : ∀ i j : Fin dim, i.1 ≤ j.1 → ∀ ic ∈ gramInt i j, ic.1 < 256)
    (hgram : ∀ i j : Fin dim, i.1 ≤ j.1 →
      (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
        = evalSp (fun k ↦ gval8 F (canonGraph232 k)) (gramInt i j))
    (denOne n1 : ℕ) (FonesCol : Fin dim → List Int) (h1 : ∀ i, (FonesCol i).length = n1)
    (Dbig : List ℕ) (FbigCol : Fin dim → List Int) (hB : ∀ i, Dbig.length = (FbigCol i).length) :
    0 ≤ (accumBlockSplitRows dim (List.finRange dim) gramInt denOne FonesCol Dbig FbigCol).eval
          (fun k ↦ gval8 F (canonGraph232 k)) := by
  let gv (i j : Fin dim) : ℝ :=
    (normDen : ℝ) * gramVal F H χ (eds i) (legs i) (eds j) (legs j)
  have hgv_symm : ∀ i j : Fin dim, gv i j = gv j i := fun i j ↦ by
    dsimp only [gv]; rw [gramVal_symm F H χ hχ]
  let dval (i j : Fin dim) : ℝ :=
    (dotFColSplit denOne (FonesCol i) (FonesCol j) Dbig (FbigCol i) (FbigCol j) : ℝ)
  let innerVal (i j : Fin dim) : ℝ :=
    if i.1 ≤ j.1 then (if i.1 = j.1 then dval i j else 2 * dval i j) * gv i j else 0
  rw [eval_accumBlockSplitRows F H χ eds legs normDen gramInt hlt hgram]
  have hfin : ∀ (f : Fin dim → ℝ), ((List.finRange dim).map f).sum = ∑ i : Fin dim, f i := by
    intro f
    rw [← List.sum_toFinset _ (List.nodup_finRange dim)]
    have : (List.finRange dim).toFinset = Finset.univ := by ext x; simp
    rw [this]
  change 0 ≤ ((List.finRange dim).map fun i ↦ ∑ j : Fin dim, innerVal i j).sum
  rw [hfin]
  let Gsym (i j : Fin dim) : ℝ := if i.1 ≤ j.1 then dval i j else dval j i
  have hfull_eq_upper :
      (∑ i : Fin dim, ∑ j : Fin dim, Gsym i j * gv i j)
        = ∑ i : Fin dim, ∑ j : Fin dim, innerVal i j := by
    have hsplit : ∀ i j : Fin dim,
        Gsym i j * gv i j
          = (if i.1 = j.1 then dval i j * gv i j else 0)
            + (if i.1 < j.1 then dval i j * gv i j else 0)
            + (if j.1 < i.1 then dval j i * gv j i else 0) := fun i j ↦ by
      dsimp only [Gsym]
      split_ifs <;> first | omega | (rw [hgv_symm i j]; ring)
    simp_rw [hsplit, Finset.sum_add_distrib]
    have hswap :
        (∑ i : Fin dim, ∑ j : Fin dim, if j.1 < i.1 then dval j i * gv j i else 0)
          = ∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then dval i j * gv i j else 0 :=
      Finset.sum_comm
    rw [hswap]
    have hcomb : ∀ i j : Fin dim,
        (if i.1 = j.1 then dval i j * gv i j else 0)
          + (if i.1 < j.1 then dval i j * gv i j else 0)
          + (if i.1 < j.1 then dval i j * gv i j else 0)
          = innerVal i j := fun i j ↦ by
      dsimp only [innerVal]; split_ifs <;> first | omega | ring
    calc
      (∑ i : Fin dim, ∑ j : Fin dim, if i.1 = j.1 then dval i j * gv i j else 0)
          + (∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then dval i j * gv i j else 0)
          + (∑ i : Fin dim, ∑ j : Fin dim, if i.1 < j.1 then dval i j * gv i j else 0)
          = ∑ i : Fin dim, ∑ j : Fin dim,
              ((if i.1 = j.1 then dval i j * gv i j else 0)
                + (if i.1 < j.1 then dval i j * gv i j else 0)
                + (if i.1 < j.1 then dval i j * gv i j else 0)) := by
            simp_rw [Finset.sum_add_distrib]
      _ = _ := Finset.sum_congr rfl fun i _ ↦ Finset.sum_congr rfl fun j _ ↦ hcomb i j
  rw [← hfull_eq_upper]
  have hGsym_eq : ∀ i j : Fin dim,
      Gsym i j
        = (denOne : ℝ) * (∑ k : Fin n1,
            ((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ))
          + ∑ k : Fin Dbig.length,
              ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((FbigCol i).getD k.1 0 : ℝ) *
                ((FbigCol j).getD k.1 0 : ℝ) := fun i j ↦ by
    dsimp only [Gsym, dval]; split_ifs
    · exact dotFColSplit_eq denOne n1 _ _ (h1 i) (h1 j) Dbig _ _ (hB i) (hB j)
    · rw [dotFColSplit_eq denOne n1 _ _ (h1 j) (h1 i) Dbig _ _ (hB j) (hB i)]
      refine congrArg₂ (· + ·) ?_ ?_
      · exact congrArg ((denOne : ℝ) * ·) (Finset.sum_congr rfl fun k _ ↦ by ring)
      · exact Finset.sum_congr rfl fun k _ ↦ by ring
  simp_rw [hGsym_eq, add_mul, Finset.sum_add_distrib]
  refine add_nonneg ?_ ?_
  · have hreord1 :
        (∑ i : Fin dim, ∑ j : Fin dim,
          (denOne : ℝ) * (∑ k : Fin n1,
            ((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ)) * gv i j)
        = (denOne : ℝ) * ((normDen : ℝ) * ∑ k : Fin n1,
            ∑ i : Fin dim, ∑ j : Fin dim,
              ((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ) *
                gramVal F H χ (eds i) (legs i) (eds j) (legs j)) := by
      have h1' : ∀ i j : Fin dim,
          (denOne : ℝ) * (∑ k : Fin n1,
            ((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ)) * gv i j
          = ∑ k : Fin n1, (denOne : ℝ) * (normDen : ℝ) *
              (((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ) *
                gramVal F H χ (eds i) (legs i) (eds j) (legs j)) := fun i j ↦ by
        rw [Finset.mul_sum, Finset.sum_mul]
        exact Finset.sum_congr rfl fun k _ ↦ by dsimp only [gv]; ring
      simp_rw [h1']
      calc
        ∑ i : Fin dim, ∑ j : Fin dim, ∑ k : Fin n1, (denOne : ℝ) * (normDen : ℝ) *
            (((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ) *
              gramVal F H χ (eds i) (legs i) (eds j) (legs j))
            = ∑ i : Fin dim, ∑ k : Fin n1, ∑ j : Fin dim, (denOne : ℝ) * (normDen : ℝ) *
                (((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ) *
                  gramVal F H χ (eds i) (legs i) (eds j) (legs j)) :=
              Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
        _ = ∑ k : Fin n1, ∑ i : Fin dim, ∑ j : Fin dim, (denOne : ℝ) * (normDen : ℝ) *
              (((FonesCol i).getD k.1 0 : ℝ) * ((FonesCol j).getD k.1 0 : ℝ) *
                gramVal F H χ (eds i) (legs i) (eds j) (legs j)) := Finset.sum_comm
        _ = _ := by
              rw [Finset.mul_sum, Finset.mul_sum]
              refine Finset.sum_congr rfl fun k _ ↦ ?_
              rw [Finset.mul_sum, Finset.mul_sum]
              refine Finset.sum_congr rfl fun i _ ↦ ?_
              rw [Finset.mul_sum, Finset.mul_sum]
              refine Finset.sum_congr rfl fun j _ ↦ by ring
    rw [hreord1]
    refine mul_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) ?_)
    refine Finset.sum_nonneg fun k _ ↦ ?_
    exact gramVal_quad_nonneg F H χ hχ eds legs (fun i ↦ ((FonesCol i).getD k.1 0 : ℝ))
  · have hreord2 :
        (∑ i : Fin dim, ∑ j : Fin dim,
          (∑ k : Fin Dbig.length,
            ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((FbigCol i).getD k.1 0 : ℝ) *
              ((FbigCol j).getD k.1 0 : ℝ)) * gv i j)
        = ∑ k : Fin Dbig.length, ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((normDen : ℝ) *
            ∑ i : Fin dim, ∑ j : Fin dim,
              ((FbigCol i).getD k.1 0 : ℝ) * ((FbigCol j).getD k.1 0 : ℝ) *
                gramVal F H χ (eds i) (legs i) (eds j) (legs j)) := by
      simp_rw [Finset.sum_mul]
      calc
        ∑ i : Fin dim, ∑ j : Fin dim, ∑ k : Fin Dbig.length,
            ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((FbigCol i).getD k.1 0 : ℝ) *
              ((FbigCol j).getD k.1 0 : ℝ) * gv i j
            = ∑ i : Fin dim, ∑ k : Fin Dbig.length, ∑ j : Fin dim,
                ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((FbigCol i).getD k.1 0 : ℝ) *
                  ((FbigCol j).getD k.1 0 : ℝ) * gv i j :=
              Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
        _ = ∑ k : Fin Dbig.length, ∑ i : Fin dim, ∑ j : Fin dim,
                ((Dbig.getD k.1 0 : ℕ) : ℝ) * ((FbigCol i).getD k.1 0 : ℝ) *
                  ((FbigCol j).getD k.1 0 : ℝ) * gv i j := Finset.sum_comm
        _ = _ := by
              refine Finset.sum_congr rfl fun k _ ↦ ?_
              rw [Finset.mul_sum, Finset.mul_sum]
              refine Finset.sum_congr rfl fun i _ ↦ ?_
              rw [Finset.mul_sum, Finset.mul_sum]
              refine Finset.sum_congr rfl fun j _ ↦ by dsimp only [gv]; ring
    rw [hreord2]
    refine Finset.sum_nonneg fun k _ ↦
      mul_nonneg (Nat.cast_nonneg _) (mul_nonneg (Nat.cast_nonneg _) ?_)
    exact gramVal_quad_nonneg F H χ hχ eds legs (fun i ↦ ((FbigCol i).getD k.1 0 : ℝ))

lemma j4c_pow4_le_poly_of_ivec {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (root : RawNode)
    (hroot : ∀ (es : List (Fin 8 × Fin 8)), es.length < 32 → (∀ e ∈ es, e.1 ≠ e.2) →
      ∀ idx, idx < 232 → lookupRaw root (graphKey8 es) = idx →
      gval8 F es = gval8 F (canonGraph232 idx))
    (scaleDen : ℕ) (hscale : 0 < scaleDen)
    (s : Fin 10 → ℚ) (hslack : ∀ i : Fin 10, 0 ≤ s i)
    (rhsI : IVec 8)
    (hrhs :
      let c : Fin 10 → ℚ := fun i ↦ cpJ4c i - s i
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
        (fun acc we ↦ acc.addAt (lookupRaw root (graphKey8 we.2)) we.1) (VecTree.zero 8)
      (polyTerms ++ j4cTerms).all (fun we ↦
        decide (we.2.length < 32) && we.2.all (fun e ↦ e.1 != e.2) &&
        Nat.ble (lookupRaw root (graphKey8 we.2)) 231) = true ∧
      (∀ i : Fin 232, (scaleDen : ℚ) * resQ.getQ i.1 = (rhsI.getI i.1 : ℚ)) ∧
      (∀ i : Fin 256, 232 ≤ i.1 → resQ.getQ i.1 = 0 ∧ rhsI.getI i.1 = 0))
    (hrhs_nn : 0 ≤ rhsI.eval (fun k ↦ gval8 F (canonGraph232 k))) :
    let M2 := a1Param F / 32
    let B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
    let Bt2 := a2Param F / 216
    let Ct2 := a3Param F / 320
    gaussE d (J4c (gaussE d) F ^ 4)
      ≤ 8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
        + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
        + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := by
  dsimp only at hrhs ⊢
  obtain ⟨hall_ok, hmatch232, hzero256⟩ := hrhs
  let gC : ℕ → ℝ := fun k ↦ gval8 F (canonGraph232 k)
  let c : Fin 10 → ℚ := fun i ↦ cpJ4c i - s i
  let k := polyQuadCoeffs c
  let polyTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
    [ (k 0, disj44 e4H3 e4H3), (k 1, disj44 e4H3 e4H2), (k 2, disj44 e4H3 e4H1),
      (k 3, disj44 e4H2 e4H2), (k 4, disj44 e4H2 e4H1), (k 5, disj44 e4H1 e4H1) ]
  let j4cTerms : List (ℚ × List (Fin 8 × Fin 8)) :=
    (allSp4List.map fun sp4 ↦ (-(4 / 3 : ℚ), bt4Edges sp4 pDisc4)) ++
    (allSp4List.map fun sp4 ↦ (-(128 / 3 : ℚ), bt4Edges sp4 pH34)) ++
    (allSp4List.map fun sp4 ↦ (-(48 : ℚ), bt4Edges sp4 pH24)) ++
    (allSp4List.map fun sp4 ↦ (-(192 : ℚ), bt4Edges sp4 pH14))
  let terms := polyTerms ++ j4cTerms
  let resQ := terms.foldl
    (fun acc we ↦ acc.addAt (lookupRaw root (graphKey8 we.2)) we.1) (VecTree.zero 8)
  have hev_resQ : resQ.eval gC
      = evalPolyQuad c (a1Param F / 32) ((a1Param F + 2 * a2Param F - a3Param F) / 144)
          (a2Param F / 216) (a3Param F / 320)
        - gaussE d (J4c (gaussE d) F ^ 4) := by
    have hfold : ∀ (L : List (ℚ × List (Fin 8 × Fin 8))) (t : VecTree ℚ 8),
        L.all (fun we ↦ decide (we.2.length < 32) && we.2.all (fun e ↦ e.1 != e.2) &&
          Nat.ble (lookupRaw root (graphKey8 we.2)) 231) = true →
        (L.foldl (fun acc we ↦ acc.addAt (lookupRaw root (graphKey8 we.2)) we.1) t).eval gC
          = t.eval gC + (L.map fun we ↦ (we.1 : ℝ) * gval8 F we.2).sum := by
      intro L
      induction L with
      | nil => intro t _; simp
      | cons we tl ih =>
        intro t hL
        rw [List.all_cons, Bool.and_eq_true] at hL
        obtain ⟨hwe, htl⟩ := hL
        simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, bne_iff_ne] at hwe
        obtain ⟨⟨hlen, hloop⟩, hble⟩ := hwe
        have hlt : lookupRaw root (graphKey8 we.2) < 232 := by
          have := Nat.le_of_ble_eq_true hble; omega
        simp only [List.foldl_cons, List.map_cons, List.sum_cons]
        rw [ih _ htl, VecTree.eval_addAt gC t _ (by omega) we.1,
          hroot we.2 hlen hloop _ hlt rfl]
        ring
    rw [hfold terms (VecTree.zero 8) hall_ok, VecTree.eval_zero, zero_add]
    rw [evalPolyQuad_eq_gval8 hF, J4c_pow4_eq_gval8 hF]
    simp only [terms, polyTerms, j4cTerms, List.map_append, List.sum_append, List.map_cons,
      List.sum_cons, List.map_nil, List.sum_nil, List.map_map, Function.comp_def, add_zero]
    simp only [List.sum_map_mul_left, ← sum_sp4_eq_list]
    push_cast; ring
  have hvec_eq : ∀ {m : ℕ} (g : ℕ → ℝ) (vq : VecTree ℚ m) (vi : IVec m),
      (∀ j : Fin (2 ^ m), (scaleDen : ℚ) * vq.getQ j.1 = (vi.getI j.1 : ℚ)) →
      (scaleDen : ℝ) * vq.eval g = vi.eval g := by
    intro m
    induction m with
    | zero =>
      intro g vq vi h
      cases vq with | leaf qv =>
      cases vi with | leaf iv =>
      have h0 := h ⟨0, by decide⟩
      simp only [VecTree.getQ, IVec.getI] at h0
      simp only [VecTree.eval, IVec.eval]
      have h0R : (scaleDen : ℝ) * (qv : ℝ) = (iv : ℝ) := by exact_mod_cast h0
      rw [← mul_assoc, h0R]
    | succ m ih =>
      intro g vq vi h
      cases vq with | node lq rq =>
      cases vi with | node li ri =>
      simp only [VecTree.eval, IVec.eval, mul_add]
      have hl : (scaleDen : ℝ) * lq.eval (fun j ↦ g (2 * j)) = li.eval (fun j ↦ g (2 * j)) := by
        refine ih (fun j ↦ g (2 * j)) lq li fun j ↦ ?_
        have hj := h ⟨2 * j.1, by rw [pow_succ]; omega⟩
        have hqE : (VecTree.node lq rq).getQ (2 * j.1) = lq.getQ j.1 := by
          change (if (2 * j.1 % 2 == 0) then lq.getQ (2 * j.1 / 2) else rq.getQ (2 * j.1 / 2))
            = lq.getQ j.1
          have hmod : (2 * j.1 % 2 == 0) = true := by simp
          have hdiv : 2 * j.1 / 2 = j.1 := by omega
          simp only [hmod, ↓reduceIte, hdiv]
        have hiE : (IVec.node li ri).getI (2 * j.1) = li.getI j.1 := by
          change (if (2 * j.1 % 2 == 0) then li.getI (2 * j.1 / 2) else ri.getI (2 * j.1 / 2))
            = li.getI j.1
          have hmod : (2 * j.1 % 2 == 0) = true := by simp
          have hdiv : 2 * j.1 / 2 = j.1 := by omega
          simp only [hmod, ↓reduceIte, hdiv]
        rw [hqE, hiE] at hj; exact hj
      have hr : (scaleDen : ℝ) * rq.eval (fun j ↦ g (2 * j + 1))
          = ri.eval (fun j ↦ g (2 * j + 1)) := by
        refine ih (fun j ↦ g (2 * j + 1)) rq ri fun j ↦ ?_
        have hj := h ⟨2 * j.1 + 1, by rw [pow_succ]; omega⟩
        have hqE : (VecTree.node lq rq).getQ (2 * j.1 + 1) = rq.getQ j.1 := by
          change (if ((2 * j.1 + 1) % 2 == 0) then lq.getQ ((2 * j.1 + 1) / 2)
            else rq.getQ ((2 * j.1 + 1) / 2)) = rq.getQ j.1
          have hmod : ((2 * j.1 + 1) % 2 == 0) = false :=
            beq_false_of_ne (by omega)
          have hdiv : (2 * j.1 + 1) / 2 = j.1 := by omega
          simp only [hmod, Bool.false_eq_true, ↓reduceIte, hdiv]
        have hiE : (IVec.node li ri).getI (2 * j.1 + 1) = ri.getI j.1 := by
          change (if ((2 * j.1 + 1) % 2 == 0) then li.getI ((2 * j.1 + 1) / 2)
            else ri.getI ((2 * j.1 + 1) / 2)) = ri.getI j.1
          have hmod : ((2 * j.1 + 1) % 2 == 0) = false :=
            beq_false_of_ne (by omega)
          have hdiv : (2 * j.1 + 1) / 2 = j.1 := by omega
          simp only [hmod, Bool.false_eq_true, ↓reduceIte, hdiv]
        rw [hqE, hiE] at hj; exact hj
      rw [hl, hr]
  have hscaled_eq : (scaleDen : ℝ) * resQ.eval gC = rhsI.eval gC := by
    refine hvec_eq gC resQ rhsI fun j ↦ ?_
    by_cases hlt : j.1 < 232
    · exact hmatch232 ⟨j.1, hlt⟩
    · have hge : 232 ≤ j.1 := by omega
      obtain ⟨hq0, hi0⟩ := hzero256 j hge
      change resQ.getQ j.1 = 0 at hq0
      rw [hq0, hi0]; ring
  have hresQ_nn : 0 ≤ resQ.eval gC := by
    have hsp : (0 : ℝ) < (scaleDen : ℝ) := by exact_mod_cast hscale
    nlinarith
  rw [hev_resQ] at hresQ_nn
  set M2 := a1Param F / 32
  set B2 := (a1Param F + 2 * a2Param F - a3Param F) / 144
  set Bt2 := a2Param F / 216
  set Ct2 := a3Param F / 320
  have hM2_nn : 0 ≤ M2 := by
    dsimp only [M2]; rw [hF.a1Param_eq_invH3]; linarith [invH3_nonneg (F := F)]
  have hB2_nn : 0 ≤ B2 := by
    dsimp only [B2]; linarith [hF.a1_add_two_a2_sub_a3_nonneg]
  have hBt2_nn : 0 ≤ Bt2 := by
    dsimp only [Bt2]; linarith [gE_u4cP_sq (F := F), gaussE_sq_nonneg (d := d) (u4cP F)]
  have hCt2_nn : 0 ≤ Ct2 := by
    dsimp only [Ct2]; linarith [gE_u6cP_sq (F := F), gaussE_sq_nonneg (d := d) (u6cP F)]
  have hsR : ∀ i : Fin 10, (0 : ℝ) ≤ (s i : ℝ) := fun i ↦ by exact_mod_cast hslack i
  have hslack_nn : 0 ≤ evalPolyQuad s M2 B2 Bt2 Ct2 := by
    unfold evalPolyQuad
    have h0 := hsR 0; have h1 := hsR 1; have h2 := hsR 2; have h3 := hsR 3; have h4 := hsR 4
    have h5 := hsR 5; have h6 := hsR 6; have h7 := hsR 7; have h8 := hsR 8; have h9 := hsR 9
    positivity
  have hsplit : evalPolyQuad cpJ4c M2 B2 Bt2 Ct2
      = evalPolyQuad c M2 B2 Bt2 Ct2 + evalPolyQuad s M2 B2 Bt2 Ct2 := by
    unfold evalPolyQuad; dsimp only [c]; push_cast; ring
  have hcp_eq : evalPolyQuad cpJ4c M2 B2 Bt2 Ct2
      = 8 * M2 ^ 2 + 2 * M2 * B2 + 2 * M2 * Bt2 + 22400 * M2 * Ct2
        + 4 * B2 ^ 2 + 16 * B2 * Bt2 + 4 * B2 * Ct2
        + 650 * Bt2 ^ 2 + 8 * Bt2 * Ct2 + 180 * Ct2 ^ 2 := by
    unfold evalPolyQuad cpJ4c; norm_num
  linarith

end Grothe.Chaos.Fourth.WickJ4cData
