import Grothe.Chaos.Fourth.WickProd

/-!
# Symmetrized 16-term sixth-cumulant bound on `V₄(ℝᵈ)`

This standalone module formalizes the exact 16-term integer 4-clique symmetrized sixth-cumulant
inequality `Chaos4.sixth_cumulant_le_sym` for unit-variance fourth Wiener chaos polynomials
`F : MvPolynomial (Fin d) ℝ` (`Chaos4 F`, `gaussE d (F ^ 2) = 1`):

* Expresses `24 ^ 3 * (E[F^6] - 15 - 15 s - 10 (E[F^3])^2)` as an exact `ℕ`-weighted sum over the
  19 connected 4-regular 6-vertex Wick multigraphs (`wg4_6_300`..`wg4_6_319` excluding `307`).
* Defines the three symmetrized 2-vertex contraction tensors `M` (`1` split), `Bt` (`3` splits),
  `Ct` (`10` splits) and proves their exact Hilbert–Schmidt norms (`a₁/32`, `a₂/216`, `a₃/320`).
* Proves elementary `Finset` Cauchy–Schwarz bounds (zero spectral theory) for both 3-block
  contractions `⟨X₁ * X₂, X₃⟩` and 3-vertex half-graph pairings `⟨U(X₁, r₁), U(X₂, r₂)⟩`.
* Certifies the exact 16-term identity in `ℕ^19` over all 1,830 split multigraphs via a single
  `by decide +kernel` check on a base-16 `graphKey` isomorphism verifier, yielding
  `Chaos4.sixth_cumulant_le_sym` using `Real.sqrt` only (zero `Real.rpow`).
-/

open Lean Elab Command in
run_cmd do
  let pre := Name.mkNum `_private.Mathlib.Basic.Real.Basic 0 ++ `Real
  for n in [`zero, `one, `add, `neg, `mul, `inv', `lt, `le, `sup, `inf] do
    elabCommand (← `(set_option allowUnsafeReducibility true in
      attribute [local irreducible] $(mkIdent (pre ++ n))))

open Finset MvPolynomial

namespace Grothe.Chaos.Fourth

noncomputable section

/-! ### Section 1: Generic `Fin` / `List` / `gsum` helpers -/

section helpers

private lemma phiC_relabel {ι : Type*} {N : ℕ} (F : MvPolynomial ι ℝ) (π : Fin N ≃ Fin N)
    (w : Fin N → List ι) : phiC F (w ∘ π) = phiC F w := by
  unfold phiC
  exact Equiv.prod_comp π (fun v ↦ cw F (w v))

private lemma cw_rev4 {ι : Type*} (P : MvPolynomial ι ℝ) (a b c e : ι) :
    cw P [e, c, b, a] = cw P [a, b, c, e] :=
  cw_perm P (List.reverse_perm [a, b, c, e] : ([e, c, b, a] : List ι).Perm [a, b, c, e])

private lemma finset_sum_list_map_sum {α β γ : Type*} [AddCommMonoid γ] (s : Finset β)
    (h : α → β → γ) : ∀ L : List α,
    (∑ b ∈ s, (L.map fun a ↦ h a b).sum) = (L.map fun a ↦ ∑ b ∈ s, h a b).sum
  | [] => by simp
  | a :: L => by simp [Finset.sum_add_distrib, finset_sum_list_map_sum s h L]

private lemma splits_map {α β : Type*} (f : α → β) : ∀ w : List α,
    splits (w.map f) = (splits w).map fun p ↦ (p.1.map f, p.2.map f)
  | [] => rfl
  | j :: w => by
    simp only [List.map_cons, splits, splits_map f w, List.flatMap_map, List.map_flatMap]
    congr 1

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

private lemma finRange_eq_append {m n k : ℕ} (h : m + n = k) :
    List.finRange k
      = (List.finRange m).map (fun i ↦ Fin.cast h (Fin.castAdd n i))
        ++ (List.finRange n).map (fun j ↦ Fin.cast h (Fin.natAdd m j)) := by
  apply List.ext_getElem
  · simp [h]
  · intro idx h1 h2
    simp only [List.getElem_finRange, List.getElem_append, List.length_map, List.length_finRange,
      List.getElem_map]
    split_ifs with hlt
    · ext; simp
    · ext; simp; omega

private lemma ofFn_append_cast {α : Type*} {m n k : ℕ} (h : m + n = k)
    (u : Fin m → α) (v : Fin n → α) :
    List.ofFn (Fin.append u v ∘ Fin.cast h.symm) = List.ofFn u ++ List.ofFn v := by
  apply List.ext_getElem
  · simp [h]
  · intro idx h1 _
    have hk : idx < k := by simpa using h1
    simp only [List.getElem_ofFn, List.getElem_append, List.length_ofFn, Function.comp_apply]
    split_ifs with hlt
    · have hcast : Fin.cast h.symm ⟨idx, hk⟩ = Fin.castAdd n ⟨idx, hlt⟩ := by ext; rfl
      rw [hcast, Fin.append_left]
    · have hsub : idx - m < n := by omega
      have hcast : Fin.cast h.symm ⟨idx, hk⟩ = Fin.natAdd m ⟨idx - m, hsub⟩ := by
        ext; simp; omega
      rw [hcast, Fin.append_right]

private def incidentWords {d N : ℕ} :
    (es : List (Fin N × Fin N)) → (Fin es.length → Fin d) → (Fin N → List (Fin d))
  | [], _ => fun _ ↦ []
  | e :: es, idx => addE e.1 e.2 (idx 0) (incidentWords es fun k ↦ idx k.succ)

private lemma addE_append_right {α : Type*} {N : ℕ} (a b : Fin N) (j : α)
    (w₁ w₂ : Fin N → List α) (v : Fin N) :
    addE a b j (fun u ↦ w₁ u ++ w₂ u) v = addE a b j w₁ v ++ w₂ v := by
  simp only [addE, List.append_assoc]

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

private lemma sum_finAppendCast {α : Type*} {m n k : ℕ} (h : m + n = k)
    (g : (Fin k → α) → ℝ) [Fintype α] :
    (∑ u : Fin m → α, ∑ v : Fin n → α, g (Fin.append u v ∘ Fin.cast h.symm))
      = ∑ x : Fin k → α, g x := by
  rw [← Fintype.sum_prod_type (f := fun p : (Fin m → α) × (Fin n → α) ↦
    g (Fin.append p.1 p.2 ∘ Fin.cast h.symm))]
  exact Fintype.sum_equiv (finAppendCastEquiv h α) _ g
    fun p ↦ by rw [finAppendCastEquiv_apply]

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

private lemma list_mul_sum {α : Type*} (a : ℝ) (f : α → ℝ) (l : List α) :
    a * (l.map f).sum = (l.map fun x ↦ a * f x).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [mul_add, ih]

private lemma list_sum_mul {α : Type*} (b : ℝ) (f : α → ℝ) (l : List α) :
    (l.map f).sum * b = (l.map fun x ↦ f x * b).sum := by
  induction l with
  | nil => simp
  | cons x xs ih => simp [add_mul, ih]

private lemma list_sum_mul_list_sum (L₁ L₂ : List ℝ) :
    L₁.sum * L₂.sum = (L₁.map fun a ↦ (L₂.map fun b ↦ a * b).sum).sum := by
  induction L₁ with
  | nil => simp
  | cons a as ih =>
    simp only [List.sum_cons, List.map_cons, add_mul, ih]
    congr 1
    have h := list_mul_sum a (fun b ↦ b) L₂
    simp only [List.map_id'] at h
    exact h

private lemma list_sum_mul3 (L₁ L₂ L₃ : List ℝ) :
    L₁.sum * L₂.sum * L₃.sum
      = (L₁.map fun a ↦ (L₂.map fun b ↦ (L₃.map fun c ↦ a * b * c).sum).sum).sum := by
  induction L₁ with
  | nil => simp
  | cons a as ih =>
    simp only [List.sum_cons, List.map_cons, add_mul, ih]
    congr 1
    rw [mul_assoc, list_sum_mul_list_sum L₂ L₃, list_mul_sum]
    congr 1; refine List.map_congr_left fun b _ ↦ ?_
    rw [list_mul_sum]
    congr 1; refine List.map_congr_left fun c _ ↦ by ring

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
      · have hb1 : ((f 0).1 == v) = false := beq_false_of_ne (Ne.symm h1)
        have hb2 : ((f 0).2 == v) = false := beq_false_of_ne (Ne.symm h2)
        simp [h1, h2, hb1, hb2]

end helpers

/-! ### Section 2: Disconnected 6-vertex Wick graphs and `κ₆` connected-graph expansion -/

section disconnected_six

private lemma cw_add {ι : Type*} (P Q : MvPolynomial ι ℝ) : ∀ w : List ι,
    cw (P + Q) w = cw P w + cw Q w
  | [] => by simp [cw]
  | j :: w => by
    unfold cw
    have hdw : ∀ w : List ι, dw (P + Q) w = dw P w + dw Q w := by
      intro u; induction u with
      | nil => rfl
      | cons a u ih => simp [dw_cons, ih, map_add]
    rw [hdw, map_add]

private lemma cw_sub {ι : Type*} (P Q : MvPolynomial ι ℝ) : ∀ w : List ι,
    cw (P - Q) w = cw P w - cw Q w
  | [] => by simp [cw]
  | j :: w => by
    unfold cw
    have hdw : ∀ w : List ι, dw (P - Q) w = dw P w - dw Q w := by
      intro u; induction u with
      | nil => rfl
      | cons a u ih => simp [dw_cons, ih, map_sub]
    rw [hdw, map_sub]

private lemma Chaos4.inner_eq_sum_cw {d : ℕ} {F G : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hG : Chaos4 G) :
    24 * gaussE d (F * G)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          cw F [a, b, c, e] * cw G [a, b, c, e] := by
  have hE := gaussE_isGaussianExpectation d
  have hp := normSqList_four_eq hE (hF.add hG)
  have hm := normSqList_four_eq hE (hF.sub hG)
  simp only [normSqList_succ, normSqList_zero] at hp hm
  have hpol : 4 * gaussE d (F * G) = gaussE d ((F + G) ^ 2) - gaussE d ((F - G) ^ 2) := by
    have hpoly : (F + G) ^ 2 - (F - G) ^ 2 = C 4 * (F * G) := by
      simp only [map_ofNat]; ring
    have := congrArg (gaussE d) hpoly
    rw [map_sub, C_mul_apply] at this
    linarith
  have hdiff : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        (cw (F + G) [e, c, b, a]) ^ 2)
      - (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        (cw (F - G) [e, c, b, a]) ^ 2)
      = 4 * ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          cw F [a, b, c, e] * cw G [a, b, c, e] := by
    simp only [← Finset.sum_sub_distrib, Finset.mul_sum]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    rw [cw_add, cw_sub, cw_rev4 F a b c e, cw_rev4 G a b c e]
    ring
  linarith

private lemma gsum_tri3_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) ([(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)] : List (Fin 3 × Fin 3))
        (fun _ ↦ [])
      = 8 * gaussE d (F ^ 3) := by
  have hE := gaussE_isGaussianExpectation d
  have h3 := hF.third_moment_eq_six_J4c hE
  have hin := hF.inner_eq_sum_cw (hF.J4c_chaos4 hE)
  simp_rw [hF.cw_J4c_eq_tenB] at hin
  have hs1 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        cw F [a, b, c, e] * tenB F a c b e)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          cw F [a, b, c, e] * tenB F a b c e := by
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ ↦ Finset.sum_congr rfl fun c _ ↦
      Finset.sum_congr rfl fun e _ ↦ ?_
    rw [cw_perm F ((List.Perm.swap c b [e]).cons a)]
  have hs2 : (∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
        cw F [a, b, c, e] * tenB F a e b c)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          cw F [a, b, c, e] * tenB F a b c e := by
    refine Finset.sum_congr rfl fun a _ ↦ ?_
    trans ∑ b : Fin d, ∑ e : Fin d, ∑ c : Fin d, cw F [a, b, c, e] * tenB F a e b c
    · exact Finset.sum_congr rfl fun b _ ↦ Finset.sum_comm
    · rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun e _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun c _ ↦ ?_
      have hp : ([a, b, c, e] : List (Fin d)).Perm [a, e, b, c] := by
        refine List.Perm.cons a ?_
        exact (List.perm_append_singleton e [b, c]).trans (List.Perm.refl _)
      rw [cw_perm F hp]
  have hsumB : 8 * gaussE d (F ^ 3)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          ∑ u : Fin d, ∑ v : Fin d,
            cw F [a, b, c, e] * cw F [a, b, u, v] * cw F [c, e, u, v] := by
    have h1 : 24 * gaussE d (F * J4c (gaussE d) F)
        = 12 * ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
            cw F [a, b, c, e] * tenB F a b c e := by
      have hexp : ∀ a b c e : Fin d,
          cw F [a, b, c, e] * (4 * (tenB F a b c e + tenB F a c b e + tenB F a e b c))
            = 4 * (cw F [a, b, c, e] * tenB F a b c e)
              + 4 * (cw F [a, b, c, e] * tenB F a c b e)
              + 4 * (cw F [a, b, c, e] * tenB F a e b c) := fun _ _ _ _ ↦ by ring
      simp_rw [hexp, Finset.sum_add_distrib, ← Finset.mul_sum] at hin
      rw [hs1, hs2] at hin
      linarith
    have h2 : ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
          cw F [a, b, c, e] * tenB F a b c e
        = (1 / 24 : ℝ) * ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d,
            ∑ u : Fin d, ∑ v : Fin d,
              cw F [a, b, c, e] * cw F [a, b, u, v] * cw F [c, e, u, v] := by
      unfold tenB
      simp only [Finset.mul_sum]
      refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
        Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦
          Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ by ring
    linarith
  rw [hsumB]
  simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_three]
  refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
    Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦
      Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
  change cw F [e, c, b, a] * cw F [v, u, b, a] * cw F [v, u, e, c] = _
  rw [cw_rev4 F a b c e, cw_rev4 F a b u v, cw_rev4 F c e u v]

private lemma gsum_split_disj {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (P : Fin 6 → Bool) (L₁ L₂ : List (Fin 6 × Fin 6))
    (h1 : ∀ e ∈ L₁, P e.1 = true ∧ P e.2 = true)
    (h2 : ∀ e ∈ L₂, P e.1 = false ∧ P e.2 = false) :
    gsum (phiC F) (L₁ ++ L₂) (fun _ ↦ [])
      = gsum (fun w ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = true), cw F (w v)) L₁ (fun _ ↦ [])
        * gsum (fun w ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = false), cw F (w v))
            L₂ (fun _ ↦ []) := by
  have haux : ∀ (M₁ M₂ : List (Fin 6 × Fin 6)) (w : Fin 6 → List (Fin d)),
      (∀ e ∈ M₁, P e.1 = true ∧ P e.2 = true) →
      (∀ e ∈ M₂, P e.1 = false ∧ P e.2 = false) →
      gsum (phiC F) (M₁ ++ M₂) w
        = gsum (fun u ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = true), cw F (u v)) M₁ w
          * gsum (fun u ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = false), cw F (u v)) M₂ w := by
    intro M₁
    induction M₁ with
    | nil =>
      intro M₂ w _ hm2
      simp only [List.nil_append, gsum_nil]
      induction M₂ generalizing w with
      | nil =>
        simp only [gsum_nil, phiC]
        rw [← Finset.prod_filter_mul_prod_filter_not Finset.univ (fun v ↦ P v = true)]
        have hnot : Finset.univ.filter (fun v : Fin 6 ↦ ¬ P v = true)
            = Finset.univ.filter (fun v : Fin 6 ↦ P v = false) := by
          ext v; simp
        rw [hnot]
      | cons e M₂ ih =>
        obtain ⟨he1, he2⟩ := hm2 e List.mem_cons_self
        have hm2' : ∀ x ∈ M₂, P x.1 = false ∧ P x.2 = false :=
          fun x hx ↦ hm2 x (List.mem_cons_of_mem e hx)
        simp only [gsum_cons, Finset.mul_sum]
        refine Finset.sum_congr rfl fun j _ ↦ ?_
        rw [ih _ hm2']
        congr 1
        refine Finset.prod_congr rfl fun v hv ↦ ?_
        have hpv : P v = true := (Finset.mem_filter.mp hv).2
        have hva : v ≠ e.1 := fun h ↦ by simp [h, he1] at hpv
        have hvb : v ≠ e.2 := fun h ↦ by simp [h, he2] at hpv
        simp [addE, hva, hvb]
    | cons e M₁ ih =>
      intro M₂ w hm1 hm2
      obtain ⟨he1, he2⟩ := hm1 e List.mem_cons_self
      have hm1' : ∀ x ∈ M₁, P x.1 = true ∧ P x.2 = true :=
        fun x hx ↦ hm1 x (List.mem_cons_of_mem e hx)
      simp only [List.cons_append, gsum_cons, Finset.sum_mul]
      refine Finset.sum_congr rfl fun j _ ↦ ?_
      rw [ih M₂ (addE e.1 e.2 j w) hm1' hm2]
      congr 1
      have hcongr : ∀ (L : List (Fin 6 × Fin 6)) (u u' : Fin 6 → List (Fin d)),
          (∀ v, P v = false → u v = u' v) →
          gsum (fun x ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = false), cw F (x v)) L u
            = gsum (fun x ↦ ∏ v ∈ Finset.univ.filter (fun v ↦ P v = false), cw F (x v)) L u' := by
        intro L; induction L with
        | nil =>
          intro u u' hu
          simp only [gsum_nil]
          exact Finset.prod_congr rfl fun v hv ↦ by rw [hu v (Finset.mem_filter.mp hv).2]
        | cons x L ihL =>
          intro u u' hu
          simp only [gsum_cons]
          refine Finset.sum_congr rfl fun a _ ↦ ihL _ _ fun v hv ↦ ?_
          simp [addE, hu v hv]
      exact hcongr M₂ (addE e.1 e.2 j w) w fun v hv ↦ by
        have hva : v ≠ e.1 := fun h ↦ by simp [h, he1] at hv
        have hvb : v ≠ e.2 := fun h ↦ by simp [h, he2] at hv
        simp [addE, hva, hvb]
  exact haux L₁ L₂ (fun _ ↦ []) h1 h2

private lemma gsum_pair01_4 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (fun w ↦ ∏ v ∈ Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = true), cw F (w v))
        [(0, 1), (0, 1), (0, 1), (0, 1)] (fun _ ↦ [])
      = 24 * gaussE d (F ^ 2) := by
  have hE := gaussE_isGaussianExpectation d
  have hn := normSqList_four_eq hE hF
  simp only [normSqList_succ, normSqList_zero] at hn
  have hf : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = true) = {0, 1} := by decide
  rw [hf]
  simp only [gsum_cons, gsum_nil, Finset.prod_pair (show (0 : Fin 6) ≠ 1 by decide)]
  rw [← hn]
  refine Finset.sum_congr rfl fun a₁ _ ↦ Finset.sum_congr rfl fun a₂ _ ↦
    Finset.sum_congr rfl fun a₃ _ ↦ Finset.sum_congr rfl fun a₄ _ ↦ ?_
  change cw F [a₄, a₃, a₂, a₁] * cw F [a₄, a₃, a₂, a₁] = (cw F [a₄, a₃, a₂, a₁]) ^ 2
  ring

private lemma gsum_wg4_6_296_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) wg4_6_296 (fun _ ↦ []) = 13824 * (gaussE d (F ^ 2)) ^ 3 := by
  have hE := gaussE_isGaussianExpectation d
  have hn := normSqList_four_eq hE hF
  simp only [normSqList_succ, normSqList_zero] at hn
  have hsp1 := gsum_split_disj F (fun v ↦ decide (v.1 < 2))
    [(0, 1), (0, 1), (0, 1), (0, 1)]
    [(2, 3), (2, 3), (2, 3), (2, 3), (4, 5), (4, 5), (4, 5), (4, 5)] (by decide) (by decide)
  change gsum (phiC F) ([(0, 1), (0, 1), (0, 1), (0, 1)]
    ++ [(2, 3), (2, 3), (2, 3), (2, 3), (4, 5), (4, 5), (4, 5), (4, 5)]) (fun _ ↦ []) = _
  rw [hsp1, gsum_pair01_4 hF]
  have hf2 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = false) = {2, 3, 4, 5} := by
    decide
  rw [hf2]
  have hrest : gsum (fun w ↦ ∏ v ∈ ({2, 3, 4, 5} : Finset (Fin 6)), cw F (w v))
        ([(2, 3), (2, 3), (2, 3), (2, 3)] ++ [(4, 5), (4, 5), (4, 5), (4, 5)]) (fun _ ↦ [])
      = (24 * gaussE d (F ^ 2)) ^ 2 := by
    rw [gsum_append]
    simp only [gsum_cons, gsum_nil]
    have hprod4 : ∀ w : Fin 6 → List (Fin d),
        ∏ v ∈ ({2, 3, 4, 5} : Finset (Fin 6)), cw F (w v)
          = (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)) := fun w ↦ by
      rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide),
        Finset.prod_pair (by decide)]; ring
    simp_rw [hprod4]
    have hleaf : ∀ a₁ a₂ a₃ a₄ b₁ b₂ b₃ b₄ : Fin d,
        (let u := addE (4 : Fin 6) 5 b₄ (addE 4 5 b₃ (addE 4 5 b₂ (addE 4 5 b₁
          (addE 2 3 a₄ (addE 2 3 a₃ (addE 2 3 a₂ (addE 2 3 a₁ fun _ ↦ [])))))))
         (cw F (u 2) * cw F (u 3)) * (cw F (u 4) * cw F (u 5)))
        = (cw F [a₄, a₃, a₂, a₁]) ^ 2 * (cw F [b₄, b₃, b₂, b₁]) ^ 2 := by
      intro a₁ a₂ a₃ a₄ b₁ b₂ b₃ b₄
      dsimp only
      change (cw F [a₄, a₃, a₂, a₁] * cw F [a₄, a₃, a₂, a₁])
        * (cw F [b₄, b₃, b₂, b₁] * cw F [b₄, b₃, b₂, b₁]) = _
      ring
    simp_rw [hleaf, ← Finset.mul_sum, ← Finset.sum_mul, hn]; ring
  change (24 * gaussE d (F ^ 2)) * gsum _ ([(2, 3), (2, 3), (2, 3), (2, 3)]
    ++ [(4, 5), (4, 5), (4, 5), (4, 5)]) _ = _
  rw [hrest]; ring

private lemma gsum_wg4_6_297_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) wg4_6_297 (fun _ ↦ []) = 13824 * gaussE d (F ^ 2) * invH3 F := by
  have hsp := gsum_split_disj F (fun v ↦ decide (v.1 < 2))
    [(0, 1), (0, 1), (0, 1), (0, 1)]
    [(2, 3), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5), (4, 5)] (by decide) (by decide)
  change gsum (phiC F) ([(0, 1), (0, 1), (0, 1), (0, 1)]
    ++ [(2, 3), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5), (4, 5)]) (fun _ ↦ []) = _
  rw [hsp, gsum_pair01_4 hF]
  have hf2 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = false) = {2, 3, 4, 5} := by
    decide
  rw [hf2]
  have hprod4 : ∀ w : Fin 6 → List (Fin d),
      ∏ v ∈ ({2, 3, 4, 5} : Finset (Fin 6)), cw F (w v)
        = (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)) := fun w ↦ by
    rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide),
      Finset.prod_pair (by decide)]; ring
  simp_rw [hprod4]
  have hrest : gsum (fun w : Fin 6 → List (Fin d) ↦
          (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)))
        [(2, 3), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5), (4, 5)] (fun _ ↦ [])
      = 576 * invH3 F := by
    have hsplit : ([(2, 3), (2, 3), (2, 3), (2, 4), (3, 5), (4, 5), (4, 5), (4, 5)] :
          List (Fin 6 × Fin 6))
        = ([(2, 3), (2, 3), (2, 3)] ++ [(2, 4), (3, 5)]) ++ [(4, 5), (4, 5), (4, 5)] := rfl
    rw [hsplit, gsum_append, gsum_append]
    simp only [gsum_cons, gsum_nil]
    have h24 : ∀ i j : Fin d,
        (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d, cw F [a₃, a₂, a₁, i] * cw F [a₃, a₂, a₁, j])
          = 24 * matM F i j := fun i j ↦ by
      unfold matM
      have h1 : (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d,
            cw F [a₃, a₂, a₁, i] * cw F [a₃, a₂, a₁, j])
          = ∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d,
            cw F [i, a₁, a₂, a₃] * cw F [j, a₁, a₂, a₃] :=
        Finset.sum_congr rfl fun a₁ _ ↦ Finset.sum_congr rfl fun a₂ _ ↦
          Finset.sum_congr rfl fun a₃ _ ↦ by rw [cw_rev4 F i a₁ a₂ a₃, cw_rev4 F j a₁ a₂ a₃]
      have h2 : (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d,
            cw F [i, a₁, a₂, a₃] * cw F [j, a₁, a₂, a₃])
          = ∑ a₃ : Fin d, ∑ a₂ : Fin d, ∑ a₁ : Fin d,
            cw F [i, a₁, a₂, a₃] * cw F [j, a₁, a₂, a₃] := by
        trans ∑ a₂ : Fin d, ∑ a₃ : Fin d, ∑ a₁ : Fin d,
            cw F [i, a₁, a₂, a₃] * cw F [j, a₁, a₂, a₃]
        · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
        · exact Finset.sum_comm
      rw [h1, h2]; ring
    have hinner : ∀ a₁ a₂ a₃ i j : Fin d,
        (∑ b₁ : Fin d, ∑ b₂ : Fin d, ∑ b₃ : Fin d,
          let u := addE (4 : Fin 6) 5 b₃ (addE 4 5 b₂ (addE 4 5 b₁
            (addE 3 5 j (addE 2 4 i (addE 2 3 a₃ (addE 2 3 a₂ (addE 2 3 a₁ fun _ ↦ [])))))))
          (cw F (u 2) * cw F (u 3)) * (cw F (u 4) * cw F (u 5)))
        = (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j) := by
      intro a₁ a₂ a₃ i j
      change (∑ b₁ : Fin d, ∑ b₂ : Fin d, ∑ b₃ : Fin d,
        (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁])
          * (cw F [b₃, b₂, b₁, i] * cw F [b₃, b₂, b₁, j])) = _
      simp_rw [← Finset.mul_sum]
      exact congrArg _ (h24 i j)
    simp_rw [hinner]
    trans ∑ i : Fin d, ∑ j : Fin d,
        (∑ a₁ : Fin d, ∑ a₂ : Fin d, ∑ a₃ : Fin d, cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁])
          * (24 * matM F i j)
    · trans ∑ a₁, ∑ a₂, ∑ i, ∑ j, ∑ a₃,
          (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j)
      · refine Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ ?_
        rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
      · trans ∑ a₁, ∑ i, ∑ j, ∑ a₂, ∑ a₃,
            (cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁]) * (24 * matM F i j)
        · refine Finset.sum_congr rfl fun _ _ ↦ ?_
          rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
        · rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun i _ ↦ ?_
          rw [Finset.sum_comm]
          refine Finset.sum_congr rfl fun j _ ↦ ?_
          simp_rw [← Finset.sum_mul]
    · have h24' : ∀ i j : Fin d,
          (∑ a₁, ∑ a₂, ∑ a₃, cw F [i, a₃, a₂, a₁] * cw F [j, a₃, a₂, a₁])
            = 24 * matM F i j := fun _ _ ↦ by unfold matM; ring
      simp_rw [h24']; unfold invH3; simp_rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  rw [hrest]; ring

private lemma sum_comm_1_4 {α β γ δ ε : Type*} [Fintype α] [Fintype β] [Fintype γ]
    [Fintype δ] [Fintype ε] (f : α → β → γ → δ → ε → ℝ) :
    (∑ u, ∑ a, ∑ b, ∑ c, ∑ e, f u a b c e) = ∑ a, ∑ b, ∑ c, ∑ e, ∑ u, f u a b c e := by
  rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun _ _ ↦ ?_
  rw [Finset.sum_comm]; refine Finset.sum_congr rfl fun _ _ ↦ ?_
  rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm

private lemma gsum_wg4_6_298_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) wg4_6_298 (fun _ ↦ []) = 13824 * gaussE d (F ^ 2) * invH2 F := by
  have hsp := gsum_split_disj F (fun v ↦ decide (v.1 < 2))
    [(0, 1), (0, 1), (0, 1), (0, 1)]
    [(2, 3), (2, 3), (2, 4), (2, 4), (3, 5), (3, 5), (4, 5), (4, 5)] (by decide) (by decide)
  change gsum (phiC F) ([(0, 1), (0, 1), (0, 1), (0, 1)]
    ++ [(2, 3), (2, 3), (2, 4), (2, 4), (3, 5), (3, 5), (4, 5), (4, 5)]) (fun _ ↦ []) = _
  rw [hsp, gsum_pair01_4 hF]
  have hf2 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = false) = {2, 3, 4, 5} := by
    decide
  rw [hf2]
  have hprod4 : ∀ w : Fin 6 → List (Fin d),
      ∏ v ∈ ({2, 3, 4, 5} : Finset (Fin 6)), cw F (w v)
        = (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)) := fun w ↦ by
    rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide),
      Finset.prod_pair (by decide)]; ring
  simp_rw [hprod4]
  have hrest : gsum (fun w : Fin 6 → List (Fin d) ↦
          (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)))
        [(2, 3), (2, 3), (2, 4), (2, 4), (3, 5), (3, 5), (4, 5), (4, 5)] (fun _ ↦ [])
      = 576 * invH2 F := by
    simp only [gsum_cons, gsum_nil]
    have hinner : ∀ u₁ u₂ a b c e : Fin d,
        (∑ v₁ : Fin d, ∑ v₂ : Fin d,
          let u := addE (4 : Fin 6) 5 v₂ (addE 4 5 v₁
            (addE 3 5 e (addE 3 5 c (addE 2 4 b (addE 2 4 a
              (addE 2 3 u₂ (addE 2 3 u₁ fun _ ↦ [])))))))
          (cw F (u 2) * cw F (u 3)) * (cw F (u 4) * cw F (u 5)))
        = (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂]) * (24 * tenB F a b c e) := by
      intro u₁ u₂ a b c e
      have h1 : ∀ v₁ v₂ : Fin d,
          cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁] * (cw F [v₂, v₁, b, a] * cw F [v₂, v₁, e, c])
            = (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
              * (cw F [a, b, v₁, v₂] * cw F [c, e, v₁, v₂]) := fun v₁ v₂ ↦ by
        have hp : ∀ x y : Fin d, ([y, x, u₂, u₁] : List (Fin d)).Perm [x, y, u₁, u₂] := fun x y ↦
          (List.Perm.swap x y [u₂, u₁]).trans (((List.Perm.swap u₁ u₂ []).cons y).cons x)
        rw [cw_perm F (hp a b), cw_perm F (hp c e), cw_rev4 F a b v₁ v₂, cw_rev4 F c e v₁ v₂]
      change ∑ v₁, ∑ v₂, (cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁])
        * (cw F [v₂, v₁, b, a] * cw F [v₂, v₁, e, c]) = _
      simp_rw [h1, ← Finset.mul_sum]; unfold tenB; ring
    simp_rw [hinner]
    rw [Finset.sum_congr rfl fun _ _ ↦ sum_comm_1_4 _, sum_comm_1_4]
    simp_rw [← Finset.sum_mul]
    have h24 : ∀ a b c e : Fin d,
        (∑ u₁, ∑ u₂, cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
          = 24 * tenB F a b c e := fun _ _ _ _ ↦ by unfold tenB; ring
    simp_rw [h24]; unfold invH2; simp_rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
      Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  rw [hrest]; ring

private lemma gsum_wg4_6_299_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) wg4_6_299 (fun _ ↦ []) = 13824 * gaussE d (F ^ 2) * invH1 F := by
  have hsp := gsum_split_disj F (fun v ↦ decide (v.1 < 2))
    [(0, 1), (0, 1), (0, 1), (0, 1)]
    [(2, 3), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5), (4, 5)] (by decide) (by decide)
  change gsum (phiC F) ([(0, 1), (0, 1), (0, 1), (0, 1)]
    ++ [(2, 3), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5), (4, 5)]) (fun _ ↦ []) = _
  rw [hsp, gsum_pair01_4 hF]
  have hf2 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 2) = false) = {2, 3, 4, 5} := by
    decide
  rw [hf2]
  have hprod4 : ∀ w : Fin 6 → List (Fin d),
      ∏ v ∈ ({2, 3, 4, 5} : Finset (Fin 6)), cw F (w v)
        = (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)) := fun w ↦ by
    rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide),
      Finset.prod_pair (by decide)]; ring
  simp_rw [hprod4]
  have hrest : gsum (fun w : Fin 6 → List (Fin d) ↦
          (cw F (w 2) * cw F (w 3)) * (cw F (w 4) * cw F (w 5)))
        [(2, 3), (2, 3), (2, 4), (2, 5), (3, 4), (3, 5), (4, 5), (4, 5)] (fun _ ↦ [])
      = 576 * invH1 F := by
    simp only [gsum_cons, gsum_nil]
    have hinner : ∀ u₁ u₂ a b c e : Fin d,
        (∑ v₁ : Fin d, ∑ v₂ : Fin d,
          let u := addE (4 : Fin 6) 5 v₂ (addE 4 5 v₁
            (addE 3 5 e (addE 3 4 c (addE 2 5 b (addE 2 4 a
              (addE 2 3 u₂ (addE 2 3 u₁ fun _ ↦ [])))))))
          (cw F (u 2) * cw F (u 3)) * (cw F (u 4) * cw F (u 5)))
        = (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂]) * (24 * tenB F a c b e) := by
      intro u₁ u₂ a b c e
      have h1 : ∀ v₁ v₂ : Fin d,
          cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁] * (cw F [v₂, v₁, c, a] * cw F [v₂, v₁, e, b])
            = (cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
              * (cw F [a, c, v₁, v₂] * cw F [b, e, v₁, v₂]) := fun v₁ v₂ ↦ by
        have hp : ∀ x y : Fin d, ([y, x, u₂, u₁] : List (Fin d)).Perm [x, y, u₁, u₂] := fun x y ↦
          (List.Perm.swap x y [u₂, u₁]).trans (((List.Perm.swap u₁ u₂ []).cons y).cons x)
        rw [cw_perm F (hp a b), cw_perm F (hp c e), cw_rev4 F a c v₁ v₂, cw_rev4 F b e v₁ v₂]
      change ∑ v₁, ∑ v₂, (cw F [b, a, u₂, u₁] * cw F [e, c, u₂, u₁])
        * (cw F [v₂, v₁, c, a] * cw F [v₂, v₁, e, b]) = _
      simp_rw [h1, ← Finset.mul_sum]; unfold tenB; ring
    simp_rw [hinner]
    rw [Finset.sum_congr rfl fun _ _ ↦ sum_comm_1_4 _, sum_comm_1_4]
    simp_rw [← Finset.sum_mul]
    have h24 : ∀ a b c e : Fin d,
        (∑ u₁, ∑ u₂, cw F [a, b, u₁, u₂] * cw F [c, e, u₁, u₂])
          = 24 * tenB F a b c e := fun _ _ _ _ ↦ by unfold tenB; ring
    simp_rw [h24]; unfold invH1; simp_rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
      Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ by ring
  rw [hrest]; ring

private lemma gsum_wg4_6_307_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    gsum (phiC F) wg4_6_307 (fun _ ↦ []) = 64 * (gaussE d (F ^ 3)) ^ 2 := by
  have hsp := gsum_split_disj F (fun v ↦ decide (v.1 < 3))
    [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)]
    [(3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 5)] (by decide) (by decide)
  change gsum (phiC F) ([(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)]
    ++ [(3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 5)]) (fun _ ↦ []) = _
  rw [hsp]
  have hf1 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 3) = true) = {0, 1, 2} := by decide
  have hf2 : Finset.univ.filter (fun v : Fin 6 ↦ decide (v.1 < 3) = false) = {3, 4, 5} := by decide
  rw [hf1, hf2]
  have htri := gsum_tri3_eq hF
  have hl : gsum (fun w ↦ ∏ v ∈ ({0, 1, 2} : Finset (Fin 6)), cw F (w v))
        [(0, 1), (0, 1), (0, 2), (0, 2), (1, 2), (1, 2)] (fun _ ↦ [])
      = 8 * gaussE d (F ^ 3) := by
    rw [← htri]
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_three]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦
        Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
    rw [Finset.prod_insert (by decide), Finset.prod_pair (by decide)]
    change cw F [e, c, b, a] * (cw F [v, u, b, a] * cw F [v, u, e, c])
      = cw F [e, c, b, a] * cw F [v, u, b, a] * cw F [v, u, e, c]
    ring
  have hr : gsum (fun w ↦ ∏ v ∈ ({3, 4, 5} : Finset (Fin 6)), cw F (w v))
        [(3, 4), (3, 4), (3, 5), (3, 5), (4, 5), (4, 5)] (fun _ ↦ [])
      = 8 * gaussE d (F ^ 3) := by
    rw [← htri]
    simp only [gsum_cons, gsum_nil, phiC, Fin.prod_univ_three]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦
      Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦
        Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
    rw [Finset.prod_insert (by decide), Finset.prod_pair (by decide)]
    change cw F [e, c, b, a] * (cw F [v, u, b, a] * cw F [v, u, e, c])
      = cw F [e, c, b, a] * cw F [v, u, b, a] * cw F [v, u, e, c]
    ring
  rw [hl, hr]; ring

end disconnected_six

/-! ### Section 3: Base-16 `graphKey` isomorphism engine and certified `ℕ^19` identity -/

section graph_key

/-- The 19 connected 4-regular 6-vertex Wick multigraphs from `WickGraphData.lean`. -/
private def connGraph (i : Fin 19) : List (Fin 6 × Fin 6) :=
  match i.1 with
  | 0 => wg4_6_300  | 1 => wg4_6_301  | 2 => wg4_6_302  | 3 => wg4_6_303
  | 4 => wg4_6_304  | 5 => wg4_6_305  | 6 => wg4_6_306  | 7 => wg4_6_308
  | 8 => wg4_6_309  | 9 => wg4_6_310  | 10 => wg4_6_311 | 11 => wg4_6_312
  | 12 => wg4_6_313 | 13 => wg4_6_314 | 14 => wg4_6_315 | 15 => wg4_6_316
  | 16 => wg4_6_317 | 17 => wg4_6_318 | _ => wg4_6_319

private def pairCode (e : Fin 6 × Fin 6) : ℕ :=
  let a := min e.1.1 e.2.1
  let b := max e.1.1 e.2.1
  if a < b then a * (11 - a) / 2 + (b - a - 1) else 15

private def pairOfCode : Fin 15 → Fin 6 × Fin 6
  | 0 => (0, 1)  | 1 => (0, 2)  | 2 => (0, 3)  | 3 => (0, 4)  | 4 => (0, 5)
  | 5 => (1, 2)  | 6 => (1, 3)  | 7 => (1, 4)  | 8 => (1, 5)  | 9 => (2, 3)
  | 10 => (2, 4) | 11 => (2, 5) | 12 => (3, 4) | 13 => (3, 5) | 14 => (4, 5)

private def pow16Table : ℕ → ℕ
  | 0 => 1
  | 1 => 16
  | 2 => 256
  | 3 => 4096
  | 4 => 65536
  | 5 => 1048576
  | 6 => 16777216
  | 7 => 268435456
  | 8 => 4294967296
  | 9 => 68719476736
  | 10 => 1099511627776
  | 11 => 17592186044416
  | 12 => 281474976710656
  | 13 => 4503599627370496
  | 14 => 72057594037927936
  | _ => 0

private lemma pow16Table_eq (k : Fin 15) : pow16Table k.1 = 16 ^ k.1 := by
  fin_cases k <;> rfl

private lemma pairCode_spec : ∀ e : Fin 6 × Fin 6, e.1 ≠ e.2 →
    ∃ k : Fin 15, pairCode e = k.1 ∧ normP e = pairOfCode k := by
  decide

private lemma pairOfCode_inj : ∀ k₁ k₂ : Fin 15, pairOfCode k₁ = pairOfCode k₂ → k₁ = k₂ := by
  decide

private lemma normP_mem_range_pairOfCode : ∀ e : Fin 6 × Fin 6, e.1 ≠ e.2 →
    ∀ k : Fin 15, (normP e = pairOfCode k) ↔ pairCode e = k.1 := by
  decide

/-- Base-16 encoding of the 15 undirected edge multiplicities of a 6-vertex multigraph. -/
private def graphKey (es : List (Fin 6 × Fin 6)) : ℕ :=
  es.foldl (fun acc e ↦ acc + pow16Table (pairCode e)) 0

private lemma graphKey_foldl (es : List (Fin 6 × Fin 6)) (a : ℕ) :
    es.foldl (fun acc e ↦ acc + pow16Table (pairCode e)) a = a + graphKey es := by
  induction es generalizing a with
  | nil => simp [graphKey]
  | cons e es ih =>
    simp only [graphKey, List.foldl_cons, zero_add] at ih ⊢
    rw [ih (a + pow16Table (pairCode e)), ih (pow16Table (pairCode e))]
    omega

private lemma graphKey_cons (e : Fin 6 × Fin 6) (es : List (Fin 6 × Fin 6)) :
    graphKey (e :: es) = pow16Table (pairCode e) + graphKey es := by
  simp only [graphKey, List.foldl_cons, zero_add]
  exact graphKey_foldl es (pow16Table (pairCode e))

private lemma graphKey_eq_sum_count (es : List (Fin 6 × Fin 6)) (hloop : ∀ e ∈ es, e.1 ≠ e.2) :
    graphKey es = ∑ k : Fin 15, (es.map normP).count (pairOfCode k) * 16 ^ k.1 := by
  induction es with
  | nil => simp [graphKey]
  | cons e es ih =>
    have he : e.1 ≠ e.2 := hloop e List.mem_cons_self
    have hes : ∀ x ∈ es, x.1 ≠ x.2 := fun x hx ↦ hloop x (List.mem_cons_of_mem e hx)
    obtain ⟨k₀, hk₀, hp₀⟩ := pairCode_spec e he
    rw [graphKey_cons, ih hes, hk₀, pow16Table_eq k₀]
    simp only [List.map_cons, List.count_cons, hp₀]
    have hsplit : ∀ k : Fin 15,
        ((es.map normP).count (pairOfCode k) + if pairOfCode k₀ == pairOfCode k then 1 else 0)
          * 16 ^ k.1
        = (es.map normP).count (pairOfCode k) * 16 ^ k.1
          + (if k = k₀ then 16 ^ k₀.1 else 0) := fun k ↦ by
      by_cases hkk : k = k₀
      · subst hkk; simp; ring
      · have hne : (pairOfCode k₀ == pairOfCode k) = false :=
          beq_false_of_ne fun h ↦ hkk (pairOfCode_inj k₀ k h).symm
        simp [hkk, hne]
    simp_rw [hsplit, Finset.sum_add_distrib]
    simp only [Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte]
    omega

private lemma base16_inj : ∀ {n : ℕ} {f g : Fin n → ℕ},
    (∀ i, f i < 16) → (∀ i, g i < 16) →
    (∑ i : Fin n, f i * 16 ^ i.1) = (∑ i : Fin n, g i * 16 ^ i.1) →
    ∀ i, f i = g i
  | 0, _, _, _, _, _, i => Fin.elim0 i
  | n + 1, f, g, hf, hg, heq, i => by
    rw [Fin.sum_univ_succ, Fin.sum_univ_succ] at heq
    have hpow : ∀ k : Fin n, 16 ^ (k.succ : ℕ) = 16 * 16 ^ k.1 := fun k ↦ by
      simp [pow_succ, mul_comm]
    simp_rw [hpow, ← mul_assoc, mul_comm _ 16, mul_assoc, ← Finset.mul_sum] at heq
    simp only [Fin.val_zero, pow_zero, mul_one] at heq
    have h0 : f 0 = g 0 := by
      have hf0 := hf 0; have hg0 := hg 0
      have hmod := congrArg (· % 16) heq
      simp [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt hf0, Nat.mod_eq_of_lt hg0] at hmod
      exact hmod
    have hrest : ∑ k : Fin n, f k.succ * 16 ^ k.1 = ∑ k : Fin n, g k.succ * 16 ^ k.1 := by
      omega
    refine Fin.cases h0 (fun k ↦ ?_) i
    exact base16_inj (fun j ↦ hf j.succ) (fun j ↦ hg j.succ) hrest k

private lemma gsum_eq_of_relabelKey {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {es es' : List (Fin 6 × Fin 6)} {π : Fin 6 → Fin 6}
    (hlen : es.length < 16) (hlen' : es'.length < 16)
    (hl : ∀ e ∈ es, e.1 ≠ e.2) (hl' : ∀ e ∈ es', e.1 ≠ e.2)
    (hinj : ∀ a b : Fin 6, π a = π b → a = b)
    (hkey : graphKey (es.map fun e ↦ (π e.1, π e.2)) = graphKey es') :
    gsum (phiC F) es (fun _ ↦ []) = gsum (phiC F) es' (fun _ ↦ []) := by
  have hbij : Function.Bijective π := Finite.injective_iff_bijective.mp fun a b ↦ hinj a b
  let σ : Fin 6 ≃ Fin 6 := Equiv.ofBijective π hbij
  let esπ := es.map fun e ↦ (π e.1, π e.2)
  have hlπ : ∀ e ∈ esπ, e.1 ≠ e.2 := by
    intro e he
    rcases List.mem_map.mp he with ⟨x, hx, rfl⟩
    exact fun h ↦ hl x hx (hinj x.1 x.2 h)
  have hsum : ∑ k : Fin 15, (esπ.map normP).count (pairOfCode k) * 16 ^ k.1
      = ∑ k : Fin 15, (es'.map normP).count (pairOfCode k) * 16 ^ k.1 := by
    rw [← graphKey_eq_sum_count esπ hlπ, ← graphKey_eq_sum_count es' hl']
    exact hkey
  have hcnt_lt1 : ∀ k : Fin 15, (esπ.map normP).count (pairOfCode k) < 16 := fun k ↦ by
    have h1 := List.count_le_length (a := pairOfCode k) (l := esπ.map normP)
    simp only [List.length_map] at h1
    have hlenπ : esπ.length = es.length := List.length_map _
    omega
  have hcnt_lt2 : ∀ k : Fin 15, (es'.map normP).count (pairOfCode k) < 16 := fun k ↦ by
    have h1 := List.count_le_length (a := pairOfCode k) (l := es'.map normP)
    simp only [List.length_map] at h1
    omega
  have hcnt_eq := base16_inj hcnt_lt1 hcnt_lt2 hsum
  have hperm : (esπ.map normP).Perm (es'.map normP) := by
    rw [List.perm_iff_count]
    intro p
    by_cases hp : ∃ k : Fin 15, p = pairOfCode k
    · rcases hp with ⟨k, rfl⟩; exact hcnt_eq k
    · have hc1 : (esπ.map normP).count p = 0 := by
        rw [List.count_eq_zero]
        intro hmem
        rcases List.mem_map.mp hmem with ⟨e, he, rfl⟩
        obtain ⟨k, _, hpk⟩ := pairCode_spec e (hlπ e he)
        exact hp ⟨k, hpk⟩
      have hc2 : (es'.map normP).count p = 0 := by
        rw [List.count_eq_zero]
        intro hmem
        rcases List.mem_map.mp hmem with ⟨e, he, rfl⟩
        obtain ⟨k, _, hpk⟩ := pairCode_spec e (hl' e he)
        exact hp ⟨k, hpk⟩
      rw [hc1, hc2]
  calc gsum (phiC F) es (fun _ ↦ [])
      = gsum (phiC F) esπ (fun _ ↦ []) :=
        (gsum_relabel σ (phiC_relabel F σ) es (fun _ ↦ [])).symm
    _ = gsum (phiC F) (esπ.map normP) (fun _ ↦ []) := (gsum_map_normP (phiC_permInv F) esπ _).symm
    _ = gsum (phiC F) (es'.map normP) (fun _ ↦ []) := gsum_perm (phiC_permInv F) hperm _
    _ = gsum (phiC F) es' (fun _ ↦ []) := gsum_map_normP (phiC_permInv F) es' _

/-- Compact 6-tuple encoding of a vertex permutation `Fin 6 → Fin 6`. -/
private abbrev Perm6 := Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6 × Fin 6

private def applyPerm6 (p : Perm6) : Fin 6 → Fin 6
  | 0 => p.1
  | 1 => p.2.1
  | 2 => p.2.2.1
  | 3 => p.2.2.2.1
  | 4 => p.2.2.2.2.1
  | 5 => p.2.2.2.2.2

private def isInjPerm6 (p : Perm6) : Bool :=
  let (a, b, c, d, e, f) := p
  a != b && a != c && a != d && a != e && a != f &&
  b != c && b != d && b != e && b != f &&
  c != d && c != e && c != f &&
  d != e && d != f && e != f

private lemma inj_of_isInjPerm6 {p : Perm6} (h : isInjPerm6 p = true) :
    ∀ x y : Fin 6, applyPerm6 p x = applyPerm6 p y → x = y := by
  rcases p with ⟨a, b, c, d, e, f⟩
  simp only [isInjPerm6, Bool.and_eq_true, bne_iff_ne] at h
  intro x y hxy
  fin_cases x <;> fin_cases y <;> simp_all [applyPerm6]

private structure Counts19 where
  c0 : ℕ := 0
  c1 : ℕ := 0
  c2 : ℕ := 0
  c3 : ℕ := 0
  c4 : ℕ := 0
  c5 : ℕ := 0
  c6 : ℕ := 0
  c7 : ℕ := 0
  c8 : ℕ := 0
  c9 : ℕ := 0
  c10 : ℕ := 0
  c11 : ℕ := 0
  c12 : ℕ := 0
  c13 : ℕ := 0
  c14 : ℕ := 0
  c15 : ℕ := 0
  c16 : ℕ := 0
  c17 : ℕ := 0
  c18 : ℕ := 0
  deriving DecidableEq

private def Counts19.add (c : Counts19) (i : Fin 19) (w : ℕ) : Counts19 :=
  match i.1 with
  | 0 => { c with c0 := c.c0 + w }   | 1 => { c with c1 := c.c1 + w }
  | 2 => { c with c2 := c.c2 + w }   | 3 => { c with c3 := c.c3 + w }
  | 4 => { c with c4 := c.c4 + w }   | 5 => { c with c5 := c.c5 + w }
  | 6 => { c with c6 := c.c6 + w }   | 7 => { c with c7 := c.c7 + w }
  | 8 => { c with c8 := c.c8 + w }   | 9 => { c with c9 := c.c9 + w }
  | 10 => { c with c10 := c.c10 + w } | 11 => { c with c11 := c.c11 + w }
  | 12 => { c with c12 := c.c12 + w } | 13 => { c with c13 := c.c13 + w }
  | 14 => { c with c14 := c.c14 + w } | 15 => { c with c15 := c.c15 + w }
  | 16 => { c with c16 := c.c16 + w } | 17 => { c with c17 := c.c17 + w }
  | _ => { c with c18 := c.c18 + w }

private def Counts19.eval {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (c : Counts19) : ℝ :=
  (c.c0 : ℝ) * gsum (phiC F) wg4_6_300 (fun _ ↦ [])
  + (c.c1 : ℝ) * gsum (phiC F) wg4_6_301 (fun _ ↦ [])
  + (c.c2 : ℝ) * gsum (phiC F) wg4_6_302 (fun _ ↦ [])
  + (c.c3 : ℝ) * gsum (phiC F) wg4_6_303 (fun _ ↦ [])
  + (c.c4 : ℝ) * gsum (phiC F) wg4_6_304 (fun _ ↦ [])
  + (c.c5 : ℝ) * gsum (phiC F) wg4_6_305 (fun _ ↦ [])
  + (c.c6 : ℝ) * gsum (phiC F) wg4_6_306 (fun _ ↦ [])
  + (c.c7 : ℝ) * gsum (phiC F) wg4_6_308 (fun _ ↦ [])
  + (c.c8 : ℝ) * gsum (phiC F) wg4_6_309 (fun _ ↦ [])
  + (c.c9 : ℝ) * gsum (phiC F) wg4_6_310 (fun _ ↦ [])
  + (c.c10 : ℝ) * gsum (phiC F) wg4_6_311 (fun _ ↦ [])
  + (c.c11 : ℝ) * gsum (phiC F) wg4_6_312 (fun _ ↦ [])
  + (c.c12 : ℝ) * gsum (phiC F) wg4_6_313 (fun _ ↦ [])
  + (c.c13 : ℝ) * gsum (phiC F) wg4_6_314 (fun _ ↦ [])
  + (c.c14 : ℝ) * gsum (phiC F) wg4_6_315 (fun _ ↦ [])
  + (c.c15 : ℝ) * gsum (phiC F) wg4_6_316 (fun _ ↦ [])
  + (c.c16 : ℝ) * gsum (phiC F) wg4_6_317 (fun _ ↦ [])
  + (c.c17 : ℝ) * gsum (phiC F) wg4_6_318 (fun _ ↦ [])
  + (c.c18 : ℝ) * gsum (phiC F) wg4_6_319 (fun _ ↦ [])

private lemma Counts19.eval_zero {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    Counts19.eval F {} = 0 := by
  simp [Counts19.eval]

private lemma Counts19.eval_add {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (c : Counts19) (i : Fin 19) (w : ℕ) :
    (c.add i w).eval F = c.eval F + (w : ℝ) * gsum (phiC F) (connGraph i) (fun _ ↦ []) := by
  fin_cases i <;> (simp only [Counts19.eval, Counts19.add, connGraph]; push_cast; ring)

private def connKey : Fin 19 → ℕ
  | i => graphKey (connGraph i)

private lemma connGraph_len_lt16 : ∀ i : Fin 19, (connGraph i).length < 16 := by decide +kernel

private lemma connGraph_loopless : ∀ i : Fin 19, ∀ e ∈ connGraph i, e.1 ≠ e.2 := by decide +kernel

private inductive KeyTree where
  | leaf
  | node (k : ℕ) (idx : Fin 19) (p : Perm6) (l r : KeyTree)

private def buildKeyTree : ℕ → List (ℕ × Fin 19 × Perm6) → KeyTree
  | 0, _ => .leaf
  | _ + 1, [] => .leaf
  | fuel + 1, xs =>
    let mid := xs.length / 2
    match xs.drop mid with
    | [] => .leaf
    | (k, idx, p) :: rs =>
      .node k idx p (buildKeyTree fuel (xs.take mid)) (buildKeyTree fuel rs)

private def lookupTree : KeyTree → ℕ → Fin 19 × Perm6
  | .leaf, _ => (0, (0, 1, 2, 3, 4, 5))
  | .node k idx p l r, q =>
    if q < k then lookupTree l q
    else if k < q then lookupTree r q
    else (idx, p)

private def checkWeightedList (tree : KeyTree) :
    List (ℕ × List (Fin 6 × Fin 6)) → Counts19 → Option Counts19
  | [], acc => some acc
  | (w, es) :: rest, acc =>
    let (idx, p) := lookupTree tree (graphKey es)
    if es.length == 12 && es.all (fun e ↦ e.1 != e.2) && isInjPerm6 p &&
       graphKey (es.map fun e ↦ (applyPerm6 p e.1, applyPerm6 p e.2)) == connKey idx then
      checkWeightedList tree rest (acc.add idx w)
    else none

private lemma checkWeightedList_sound {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (tree : KeyTree) :
    ∀ (L : List (ℕ × List (Fin 6 × Fin 6))) (acc res : Counts19),
      checkWeightedList tree L acc = some res →
      acc.eval F + (L.map fun x ↦ (x.1 : ℝ) * gsum (phiC F) x.2 (fun _ ↦ [])).sum = res.eval F
  | [], acc, res, h => by
    simp only [checkWeightedList, Option.some.injEq] at h
    subst h; simp
  | (w, es) :: rest, acc, res, h => by
    simp only [checkWeightedList] at h
    set lp := lookupTree tree (graphKey es) with hlp
    rcases lp with ⟨idx, p⟩
    dsimp only at h
    split_ifs at h with hcond
    · simp only [Bool.and_eq_true, beq_iff_eq, List.all_eq_true, bne_iff_ne] at hcond
      obtain ⟨⟨⟨hlen, hloop⟩, hinj⟩, hkey⟩ := hcond
      have hge := gsum_eq_of_relabelKey F (es := es) (es' := connGraph idx)
        (π := applyPerm6 p) (by omega) (connGraph_len_lt16 idx) hloop
        (connGraph_loopless idx) (inj_of_isInjPerm6 hinj) hkey
      have ih := checkWeightedList_sound F tree rest (acc.add idx w) res h
      rw [Counts19.eval_add] at ih
      simp only [List.map_cons, List.sum_cons, hge]
      linarith

private def connTargetCounts : Counts19 where
  c0 := 17280
  c1 := 103680
  c2 := 34560
  c3 := 103680
  c4 := 207360
  c5 := 7680
  c6 := 207360
  c7 := 155520
  c8 := 12960
  c9 := 155520
  c10 := 77760
  c11 := 622080
  c12 := 155520
  c13 := 1244160
  c14 := 311040
  c15 := 103680
  c16 := 622080
  c17 := 103680
  c18 := 207360

private lemma kappa6_eq_connTargetCounts {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    24 ^ 3 * (gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2)
      = connTargetCounts.eval F := by
  have hE := gaussE_isGaussianExpectation d
  have hm6 := wg4_6_moment hE hF
  rw [gval_full4 hE hF wg4_6_296 (by decide), gval_full4 hE hF wg4_6_297 (by decide),
    gval_full4 hE hF wg4_6_298 (by decide), gval_full4 hE hF wg4_6_299 (by decide),
    gval_full4 hE hF wg4_6_300 (by decide), gval_full4 hE hF wg4_6_301 (by decide),
    gval_full4 hE hF wg4_6_302 (by decide), gval_full4 hE hF wg4_6_303 (by decide),
    gval_full4 hE hF wg4_6_304 (by decide), gval_full4 hE hF wg4_6_305 (by decide),
    gval_full4 hE hF wg4_6_306 (by decide), gval_full4 hE hF wg4_6_307 (by decide),
    gval_full4 hE hF wg4_6_308 (by decide), gval_full4 hE hF wg4_6_309 (by decide),
    gval_full4 hE hF wg4_6_310 (by decide), gval_full4 hE hF wg4_6_311 (by decide),
    gval_full4 hE hF wg4_6_312 (by decide), gval_full4 hE hF wg4_6_313 (by decide),
    gval_full4 hE hF wg4_6_314 (by decide), gval_full4 hE hF wg4_6_315 (by decide),
    gval_full4 hE hF wg4_6_316 (by decide), gval_full4 hE hF wg4_6_317 (by decide),
    gval_full4 hE hF wg4_6_318 (by decide), gval_full4 hE hF wg4_6_319 (by decide)] at hm6
  rw [gsum_wg4_6_296_eq hF, gsum_wg4_6_297_eq hF, gsum_wg4_6_298_eq hF,
    gsum_wg4_6_299_eq hF, gsum_wg4_6_307_eq hF, hunit] at hm6
  have hs : sParam F = 96 * invH3 F + 108 * invH2 F + 432 * invH1 F := by
    have h4 := hF.fourth_cumulant_eq_invH
    rw [hunit] at h4
    unfold sParam; linarith
  dsimp only [Counts19.eval, connTargetCounts]
  norm_num at hm6 ⊢
  linarith

end graph_key

/-! ### Section 4: Symmetrized 2-vertex contraction tensors `M`, `Bt`, `Ct` and HS norms -/

section sym_blocks

/-- The three symmetrized 2-vertex contraction blocks: `M` (2 legs), `Bt` (4), `Ct` (6). -/
private inductive BlockKind where
  | M | Bt | Ct
  deriving DecidableEq

private abbrev extDeg : BlockKind → ℕ
  | .M => 2
  | .Bt => 4
  | .Ct => 6

private abbrev intMult : BlockKind → ℕ
  | .M => 3
  | .Bt => 2
  | .Ct => 1

private def ownerSplits : (k : BlockKind) → List (Fin (extDeg k) → Fin 2)
  | .M => [![0, 1]]
  | .Bt => [![0, 0, 1, 1], ![0, 1, 0, 1], ![0, 1, 1, 0]]
  | .Ct => [
      ![0, 1, 1, 1, 0, 0], ![0, 1, 1, 0, 1, 0], ![0, 1, 0, 1, 1, 0], ![0, 0, 1, 1, 1, 0],
      ![0, 1, 1, 0, 0, 1], ![0, 1, 0, 1, 0, 1], ![0, 0, 1, 1, 0, 1], ![0, 1, 0, 0, 1, 1],
      ![0, 0, 1, 0, 1, 1], ![0, 0, 0, 1, 1, 1]]

private def legsOf {d n : ℕ} (o : Fin n → Fin 2) (b : Fin 2) (x : Fin n → Fin d) : List (Fin d) :=
  ((List.finRange n).filter fun i ↦ o i == b).map x

private lemma legsOf_append {d m n k : ℕ} (h : m + n = k)
    (o : Fin k → Fin 2) (b : Fin 2) (u : Fin m → Fin d) (v : Fin n → Fin d) :
    legsOf o b (Fin.append u v ∘ Fin.cast h.symm)
      = legsOf (fun i ↦ o (Fin.cast h (Fin.castAdd n i))) b u
        ++ legsOf (fun j ↦ o (Fin.cast h (Fin.natAdd m j))) b v := by
  unfold legsOf
  rw [finRange_eq_append h, List.filter_append, List.map_append,
    List.filter_map, List.filter_map, List.map_map, List.map_map]
  congr 1
  · refine List.map_congr_left fun i _ ↦ ?_
    simp [Fin.append_left]
  · refine List.map_congr_left fun j _ ↦ ?_
    simp [Fin.append_right]

private def blkSplit {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : BlockKind)
    (o : Fin (extDeg k) → Fin 2) (x : Fin (extDeg k) → Fin d) : ℝ :=
  (1 / 24 : ℝ) * ∑ u : Fin (intMult k) → Fin d,
    cw F (legsOf o 0 x ++ List.ofFn u) * cw F (legsOf o 1 x ++ List.ofFn u)

private def symBlk {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : BlockKind)
    (x : Fin (extDeg k) → Fin d) : ℝ :=
  ((1 : ℝ) / ((ownerSplits k).length : ℝ))
    * ((ownerSplits k).map fun o ↦ blkSplit F k o x).sum

private def symBlkNorm {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : BlockKind → ℝ
  | .M => √(a1Param F / 32)
  | .Bt => √(a2Param F / 216)
  | .Ct => √(a3Param F / 320)

private lemma symBlkNorm_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : BlockKind) :
    0 ≤ symBlkNorm F k := by
  cases k <;> exact Real.sqrt_nonneg _

private lemma symBlk_M_eq_matM {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (x : Fin 2 → Fin d) :
    symBlk F .M x = matM F (x 0) (x 1) := by
  have heq : (∑ u : Fin 3 → Fin d,
        cw F [x 0, u 0, u 1, u 2] * cw F [x 1, u 0, u 1, u 2])
      = ∑ c : Fin d, ∑ b : Fin d, ∑ a : Fin d,
          cw F [x 0, a, b, c] * cw F [x 1, a, b, c] := by
    let e3 : (Fin d × Fin d × Fin d) ≃ (Fin 3 → Fin d) :=
      { toFun := fun p i ↦ match i with | 0 => p.2.2 | 1 => p.2.1 | 2 => p.1
        invFun := fun u ↦ (u 2, u 1, u 0)
        left_inv := fun ⟨_, _, _⟩ ↦ rfl
        right_inv := fun u ↦ by ext i; fin_cases i <;> rfl }
    rw [← Fintype.sum_equiv e3 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    simp_rw [Fintype.sum_prod_type]
    rfl
  simp only [symBlk, ownerSplits, blkSplit, legsOf, List.length_cons,
    List.length_nil, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, add_zero]
  have hf0 : ((List.finRange 2).filter fun i ↦ (![0, 1] : Fin 2 → Fin 2) i == 0) = [0] := by decide
  have hf1 : ((List.finRange 2).filter fun i ↦ (![0, 1] : Fin 2 → Fin 2) i == 1) = [1] := by decide
  rw [hf0, hf1]
  have hof : ∀ u : Fin 3 → Fin d, List.ofFn u = [u 0, u 1, u 2] := fun u ↦ by
    simp [List.ofFn_succ]
  simp_rw [List.map_cons, List.map_nil, hof, List.cons_append, List.nil_append]
  rw [heq]; unfold matM; norm_num

private lemma symBlk_M_normSq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ x : Fin 2 → Fin d, (symBlk F .M x) ^ 2 = a1Param F / 32 := by
  simp_rw [symBlk_M_eq_matM]
  let e2 : (Fin d × Fin d) ≃ (Fin 2 → Fin d) :=
    { toFun := fun p i ↦ match i with | 0 => p.1 | 1 => p.2
      invFun := fun x ↦ (x 0, x 1)
      left_inv := fun ⟨_, _⟩ ↦ rfl
      right_inv := fun x ↦ by ext i; fin_cases i <;> rfl }
  rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
  have ha1 := hF.a1Param_eq_invH3
  unfold invH3 at ha1
  have hpt : ∀ x y : Fin d, (matM F (e2 (x, y) 0) (e2 (x, y) 1)) ^ 2 = (matM F x y) ^ 2 :=
    fun _ _ ↦ rfl
  simp_rw [hpt]
  linarith

private lemma blkSplit_Bt_eq {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (a b c e : Fin d) (o : Fin 4 → Fin 2) (i₀ i₁ j₀ j₁ : Fin 4)
    (h0 : ((List.finRange 4).filter fun t ↦ o t == 0) = [i₀, i₁])
    (h1 : ((List.finRange 4).filter fun t ↦ o t == 1) = [j₀, j₁])
    (x : Fin 4 → Fin d) (hx0 : x i₀ = a) (hx1 : x i₁ = b) (hx2 : x j₀ = c) (hx3 : x j₁ = e) :
    blkSplit F .Bt o x = tenB F a b c e := by
  unfold blkSplit legsOf tenB
  rw [h0, h1]
  simp only [List.map_cons, List.map_nil, hx0, hx1, hx2, hx3]
  congr 1
  let e2 : (Fin d × Fin d) ≃ (Fin 2 → Fin d) :=
    { toFun := fun p i ↦ match i with | 0 => p.1 | 1 => p.2
      invFun := fun u ↦ (u 0, u 1)
      left_inv := fun ⟨_, _⟩ ↦ rfl
      right_inv := fun u ↦ by ext i; fin_cases i <;> rfl }
  rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
  refine Finset.sum_congr rfl fun u _ ↦ Finset.sum_congr rfl fun v _ ↦ ?_
  have hof : List.ofFn (e2 (u, v)) = [u, v] := by simp [List.ofFn_succ, e2]
  rw [hof]; rfl

private lemma symBlk_Bt_eq_cw_J4c {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (x : Fin 4 → Fin d) :
    12 * symBlk F .Bt x = cw (J4c (gaussE d) F) ((List.finRange 4).map x) := by
  have hfr : (List.finRange 4 : List (Fin 4)) = [0, 1, 2, 3] := by decide
  rw [hfr, List.map_cons, List.map_cons, List.map_cons, List.map_cons, List.map_nil,
    hF.cw_J4c_eq_tenB]
  simp only [symBlk, ownerSplits, List.length_cons, List.length_nil, List.map_cons, List.map_nil,
    List.sum_cons, List.sum_nil, add_zero]
  rw [blkSplit_Bt_eq F (x 0) (x 1) (x 2) (x 3) ![0, 0, 1, 1] 0 1 2 3 (by decide) (by decide)
      x rfl rfl rfl rfl,
    blkSplit_Bt_eq F (x 0) (x 2) (x 1) (x 3) ![0, 1, 0, 1] 0 2 1 3 (by decide) (by decide)
      x rfl rfl rfl rfl,
    blkSplit_Bt_eq F (x 0) (x 3) (x 1) (x 2) ![0, 1, 1, 0] 0 3 1 2 (by decide) (by decide)
      x rfl rfl rfl rfl]
  norm_num; ring

private lemma symBlk_Bt_normSq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ x : Fin 4 → Fin d, (symBlk F .Bt x) ^ 2 = a2Param F / 216 := by
  have hE := gaussE_isGaussianExpectation d
  have hn := normSqList_four_eq hE (hF.J4c_chaos4 hE)
  rw [normSqList_eq_sum_pi] at hn
  simp only [List.append_nil] at hn
  have hrew : ∑ x : Fin 4 → Fin d, (cw (J4c (gaussE d) F) ((List.finRange 4).map x)) ^ 2
      = 144 * ∑ x : Fin 4 → Fin d, (symBlk F .Bt x) ^ 2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ ↦ ?_
    rw [← symBlk_Bt_eq_cw_J4c hF x]; ring
  unfold a2Param
  linarith

private lemma perm_filter_append_not {α : Type*} (p : α → Bool) :
    ∀ L : List α, L.Perm (L.filter p ++ L.filter fun x ↦ !p x)
  | [] => by simp
  | a :: L => by
    simp only [List.filter_cons]
    cases hpa : p a
    · simp only [Bool.false_eq_true, ↓reduceIte, Bool.not_false]
      exact ((perm_filter_append_not p L).cons a).trans List.perm_middle.symm
    · simp only [↓reduceIte, Bool.not_true, Bool.false_eq_true, List.cons_append]
      exact (perm_filter_append_not p L).cons a

private lemma symBlk_Ct_eq_cw_J6 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (x : Fin 6 → Fin d) :
    120 * symBlk F .Ct x = cw (J6 (gaussE d) F) ((List.finRange 6).map x) := by
  have hE := gaussE_isGaussianExpectation d
  have hdw := hF.J6_dw_six hE ((List.finRange 6).map x) (by simp)
  change _ = constantCoeff (dw (J6 (gaussE d) F) ((List.finRange 6).map x))
  rw [hdw, constantCoeff_C]
  set raw := (splits (List.finRange 6)).filter fun p ↦ p.1.length == 3
  set ctPairs : List (List (Fin 6) × List (Fin 6)) :=
    (ownerSplits .Ct).map fun o ↦
      ((List.finRange 6).filter fun i ↦ o i == 0, (List.finRange 6).filter fun i ↦ o i == 1)
  have hf0 : raw.filter (fun p ↦ decide ((0 : Fin 6) ∈ p.1)) = ctPairs := by decide +kernel
  have hf1 : raw.filter (fun p ↦ !decide ((0 : Fin 6) ∈ p.1))
      = (ctPairs.map Prod.swap).reverse := by decide +kernel
  have hperm : raw.Perm (ctPairs ++ (ctPairs.map Prod.swap).reverse) := by
    simpa only [hf0, hf1] using perm_filter_append_not (fun p ↦ decide ((0 : Fin 6) ∈ p.1)) raw
  have hmap_eq : ((splits ((List.finRange 6).map x)).filter fun p ↦ p.1.length == 3)
      = raw.map fun p ↦ (p.1.map x, p.2.map x) := by
    rw [splits_map, List.filter_map]
    rfl
  rw [hmap_eq]
  have hsum_u : ∀ u : Fin d,
      ((raw.map fun p ↦ (p.1.map x, p.2.map x)).map fun p ↦
          cw F (p.1 ++ [u]) * cw F (p.2 ++ [u])).sum
        = 2 * ((ownerSplits .Ct).map fun o ↦
            cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u])).sum := by
    intro u
    rw [List.map_map]
    have hp := (hperm.map fun p : List (Fin 6) × List (Fin 6) ↦
      cw F (p.1.map x ++ [u]) * cw F (p.2.map x ++ [u])).sum_eq
    change (raw.map fun p : List (Fin 6) × List (Fin 6) ↦
      cw F (p.1.map x ++ [u]) * cw F (p.2.map x ++ [u])).sum = _
    rw [hp, List.map_append, List.sum_append, List.map_reverse, List.sum_reverse]
    have hsw : ((ctPairs.map Prod.swap).map fun p : List (Fin 6) × List (Fin 6) ↦
          cw F (p.1.map x ++ [u]) * cw F (p.2.map x ++ [u])).sum
        = (ctPairs.map fun p ↦ cw F (p.1.map x ++ [u]) * cw F (p.2.map x ++ [u])).sum := by
      rw [List.map_map]
      congr 1
      refine List.map_congr_left fun p _ ↦ ?_
      simp [mul_comm]
    rw [hsw]
    have hct : (ctPairs.map fun p ↦ cw F (p.1.map x ++ [u]) * cw F (p.2.map x ++ [u])).sum
        = ((ownerSplits .Ct).map fun o ↦
            cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u])).sum := by
      simp only [ctPairs, List.map_map, Function.comp_def, legsOf]
    rw [hct]; ring
  simp_rw [hsum_u, ← Finset.mul_sum, finset_sum_list_map_sum Finset.univ
    (fun o u ↦ cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u])) (ownerSplits .Ct)]
  have hlen10 : ((ownerSplits .Ct).length : ℝ) = 10 := by
    change ((10 : ℕ) : ℝ) = 10; norm_num
  unfold symBlk
  rw [hlen10]
  have hblk : ∀ o ∈ ownerSplits .Ct,
      blkSplit F .Ct o x
        = (1 / 24 : ℝ) * ∑ u : Fin d,
            cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u]) := fun o _ ↦ by
    unfold blkSplit
    congr 1
    let e1 : Fin d ≃ (Fin 1 → Fin d) :=
      { toFun := fun u _ ↦ u
        invFun := fun f ↦ f 0
        left_inv := fun _ ↦ rfl
        right_inv := fun f ↦ by ext i; fin_cases i; rfl }
    rw [← Fintype.sum_equiv e1 _ _ fun _ ↦ rfl]
    refine Finset.sum_congr rfl fun u _ ↦ ?_
    have hof : List.ofFn (e1 u) = [u] := by simp [List.ofFn_succ, e1]
    rw [hof]
  rw [List.map_congr_left hblk]
  have hpull : ((ownerSplits .Ct).map fun o ↦
        (1 / 24 : ℝ) * ∑ u : Fin d, cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u])).sum
      = (1 / 24 : ℝ) * ((ownerSplits .Ct).map fun o ↦
          ∑ u : Fin d, cw F (legsOf o 0 x ++ [u]) * cw F (legsOf o 1 x ++ [u])).sum := by
    rw [← List.sum_map_mul_left]
  rw [hpull]
  ring

private lemma symBlk_Ct_normSq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ x : Fin 6 → Fin d, (symBlk F .Ct x) ^ 2 = a3Param F / 320 := by
  have hE := gaussE_isGaussianExpectation d
  have htop : ∀ w : List (Fin d), w.length = 6 →
      dw (J6 (gaussE d) F) w = C (cw (J6 (gaussE d) F) w) := by
    intro w hw
    change dw (J6 (gaussE d) F) w = C (constantCoeff (dw (J6 (gaussE d) F) w))
    rw [hF.J6_dw_six hE w hw, constantCoeff_C]
  have hn := factorial_mul_second_moment_eq_normSqList hE 6 (hF.J6_ouL_dw hE) htop
  have hfac : (Nat.factorial 6 : ℝ) = 720 := by norm_num [Nat.factorial]
  rw [hfac, normSqList_eq_sum_pi] at hn
  simp only [List.append_nil] at hn
  have hrew : ∑ x : Fin 6 → Fin d, (cw (J6 (gaussE d) F) ((List.finRange 6).map x)) ^ 2
      = 14400 * ∑ x : Fin 6 → Fin d, (symBlk F .Ct x) ^ 2 := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun x _ ↦ ?_
    rw [← symBlk_Ct_eq_cw_J6 hF x]; ring
  unfold a3Param
  linarith

private lemma symBlk_normSq_eq {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (k : BlockKind) :
    ∑ x : Fin (extDeg k) → Fin d, (symBlk F k x) ^ 2 = (symBlkNorm F k) ^ 2 := by
  cases k with
  | M =>
    rw [symBlk_M_normSq hF, symBlkNorm, Real.sq_sqrt]
    rw [hF.a1Param_eq_invH3]; exact div_nonneg (mul_nonneg (by norm_num) invH3_nonneg) (by norm_num)
  | Bt =>
    rw [symBlk_Bt_normSq hF, symBlkNorm, Real.sq_sqrt]
    unfold a2Param
    exact div_nonneg (mul_nonneg (by norm_num) (gaussE_sq_nonneg _)) (by norm_num)
  | Ct =>
    rw [symBlk_Ct_normSq hF, symBlkNorm, Real.sq_sqrt]
    unfold a3Param
    exact div_nonneg (mul_nonneg (by norm_num) (gaussE_sq_nonneg _)) (by norm_num)

end sym_blocks

/-! ### Section 5: Elementary Cauchy–Schwarz bounds (3-block & half-`U` operator norm) -/

section cs_bounds

/-- Elementary 3-tensor triangle Cauchy–Schwarz bound. -/
private lemma sq_triple_contr_le {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ]
    (A : α → β → ℝ) (B : α → γ → ℝ) (C : β → γ → ℝ) :
    (∑ a : α, ∑ b : β, ∑ c : γ, A a b * B a c * C b c) ^ 2
      ≤ (∑ a : α, ∑ b : β, (A a b) ^ 2) * (∑ a : α, ∑ c : γ, (B a c) ^ 2)
        * (∑ b : β, ∑ c : γ, (C b c) ^ 2) := by
  have hre : (∑ a : α, ∑ b : β, ∑ c : γ, A a b * B a c * C b c)
      = ∑ p : β × γ, C p.1 p.2 * ∑ a : α, A a p.1 * B a p.2 := by
    rw [Fintype.sum_prod_type]
    conv_lhs => rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun b _ ↦ ?_
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun c _ ↦ ?_
    rw [Finset.mul_sum]
    exact Finset.sum_congr rfl fun a _ ↦ by ring
  rw [hre]
  have hcs1 := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : β × γ ↦ C p.1 p.2) (fun p : β × γ ↦ ∑ a : α, A a p.1 * B a p.2)
  have hp2 : ∑ p : β × γ, (∑ a : α, A a p.1 * B a p.2) ^ 2
      ≤ (∑ a : α, ∑ b : β, (A a b) ^ 2) * (∑ a : α, ∑ c : γ, (B a c) ^ 2) := by
    rw [Fintype.sum_prod_type]
    have hpt : ∀ b c, (∑ a : α, A a b * B a c) ^ 2
        ≤ (∑ a : α, (A a b) ^ 2) * (∑ a : α, (B a c) ^ 2) :=
      fun _ _ ↦ Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    refine (Finset.sum_le_sum fun b _ ↦ Finset.sum_le_sum fun c _ ↦ hpt b c).trans_eq ?_
    simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
    rw [Finset.sum_comm (f := fun b a ↦ (A a b) ^ 2),
      Finset.sum_comm (f := fun c a ↦ (B a c) ^ 2)]
  have hC_nn : 0 ≤ ∑ p : β × γ, (C p.1 p.2) ^ 2 := Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  refine (hcs1.trans (mul_le_mul_of_nonneg_left hp2 hC_nn)).trans_eq ?_
  rw [Fintype.sum_prod_type]; ring

/-- Elementary `Finset` Cauchy–Schwarz operator-norm bound (zero spectral theorem):
`∑ a c, (∑ b, X a b * A b c)² ≤ (∑ a b, (X a b)²) * √(∑ b₁ b₂, (∑ c, A b₁ c * A b₂ c)²)`. -/
private lemma sum_contr_sq_le {α β γ : Type*} [Fintype α] [Fintype β] [Fintype γ]
    (X : α → β → ℝ) (A : β → γ → ℝ) :
    ∑ a : α, ∑ c : γ, (∑ b : β, X a b * A b c) ^ 2
      ≤ (∑ a : α, ∑ b : β, (X a b) ^ 2)
        * √(∑ b₁ : β, ∑ b₂ : β, (∑ c : γ, A b₁ c * A b₂ c) ^ 2) := by
  set LHS := ∑ a : α, ∑ c : γ, (∑ b : β, X a b * A b c) ^ 2
  have hLHS_nn : 0 ≤ LHS := Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hX_nn : 0 ≤ ∑ a : α, ∑ b : β, (X a b) ^ 2 :=
    Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hK_nn : 0 ≤ ∑ b₁ : β, ∑ b₂ : β, (∑ c : γ, A b₁ c * A b₂ c) ^ 2 :=
    Finset.sum_nonneg fun _ _ ↦ Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
  have hLHS_eq : LHS = ∑ p : β × β,
      (∑ a : α, X a p.1 * X a p.2) * (∑ c : γ, A p.1 c * A p.2 c) := by
    rw [Fintype.sum_prod_type]
    have hexp : ∀ a c, (∑ b : β, X a b * A b c) ^ 2
        = ∑ b₁ : β, ∑ b₂ : β, (X a b₁ * X a b₂) * (A b₁ c * A b₂ c) := fun a c ↦ by
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun b₁ _ ↦ ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun b₂ _ ↦ by ring
    dsimp only [LHS]
    simp_rw [hexp]
    trans ∑ a : α, ∑ b₁ : β, ∑ b₂ : β, ∑ c : γ, (X a b₁ * X a b₂) * (A b₁ c * A b₂ c)
    · refine Finset.sum_congr rfl fun a _ ↦ ?_
      rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
    · trans ∑ b₁ : β, ∑ b₂ : β, ∑ a : α, ∑ c : γ, (X a b₁ * X a b₂) * (A b₁ c * A b₂ c)
      · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
      · refine Finset.sum_congr rfl fun b₁ _ ↦ Finset.sum_congr rfl fun b₂ _ ↦ ?_
        simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ
    (fun p : β × β ↦ ∑ a : α, X a p.1 * X a p.2)
    (fun p : β × β ↦ ∑ c : γ, A p.1 c * A p.2 c)
  rw [← hLHS_eq] at hcs
  have hG : ∑ p : β × β, (∑ a : α, X a p.1 * X a p.2) ^ 2
      ≤ (∑ a : α, ∑ b : β, (X a b) ^ 2) ^ 2 := by
    rw [Fintype.sum_prod_type]
    have hpt : ∀ b₁ b₂ : β, (∑ a : α, X a b₁ * X a b₂) ^ 2
        ≤ (∑ a : α, (X a b₁) ^ 2) * (∑ a : α, (X a b₂) ^ 2) :=
      fun _ _ ↦ Finset.sum_mul_sq_le_sq_mul_sq Finset.univ _ _
    refine (Finset.sum_le_sum fun b₁ _ ↦ Finset.sum_le_sum fun b₂ _ ↦ hpt b₁ b₂).trans_eq ?_
    simp_rw [← Finset.mul_sum, ← Finset.sum_mul]
    rw [Finset.sum_comm (f := fun b a ↦ (X a b) ^ 2), sq]
  have hK_eq : (∑ p : β × β, (∑ c : γ, A p.1 c * A p.2 c) ^ 2)
      = ∑ b₁ : β, ∑ b₂ : β, (∑ c : γ, A b₁ c * A b₂ c) ^ 2 :=
    Fintype.sum_prod_type _
  have hsq : LHS ^ 2
      ≤ ((∑ a : α, ∑ b : β, (X a b) ^ 2)
          * √(∑ b₁ : β, ∑ b₂ : β, (∑ c : γ, A b₁ c * A b₂ c) ^ 2)) ^ 2 := by
    rw [mul_pow, Real.sq_sqrt hK_nn]
    rw [hK_eq] at hcs
    exact hcs.trans (mul_le_mul_of_nonneg_right hG hK_nn)
  rw [← Real.sqrt_sq hLHS_nn, ← Real.sqrt_sq (mul_nonneg hX_nn (Real.sqrt_nonneg _))]
  exact Real.sqrt_le_sqrt hsq

/-- Family A: 3-block symmetrized contraction `⟨X₁ * X₂, X₃⟩`. -/
private def val3Blk {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k1 k2 k3 : BlockKind)
    {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3) :
    ℝ :=
  ∑ w12 : Fin e12 → Fin d, ∑ w13 : Fin e13 → Fin d, ∑ w23 : Fin e23 → Fin d,
    symBlk F k1 (Fin.append w12 w13 ∘ Fin.cast he1.symm)
      * symBlk F k2 (Fin.append w12 w23 ∘ Fin.cast he2.symm)
      * symBlk F k3 (Fin.append w13 w23 ∘ Fin.cast he3.symm)

private lemma val3Blk_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (k1 k2 k3 : BlockKind) {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3) :
    val3Blk F k1 k2 k3 he1 he2 he3
      ≤ symBlkNorm F k1 * symBlkNorm F k2 * symBlkNorm F k3 := by
  have hsq := sq_triple_contr_le
    (fun (w12 : Fin e12 → Fin d) (w13 : Fin e13 → Fin d) ↦
      symBlk F k1 (Fin.append w12 w13 ∘ Fin.cast he1.symm))
    (fun (w12 : Fin e12 → Fin d) (w23 : Fin e23 → Fin d) ↦
      symBlk F k2 (Fin.append w12 w23 ∘ Fin.cast he2.symm))
    (fun (w13 : Fin e13 → Fin d) (w23 : Fin e23 → Fin d) ↦
      symBlk F k3 (Fin.append w13 w23 ∘ Fin.cast he3.symm))
  have hs1 : ∑ w12 : Fin e12 → Fin d, ∑ w13 : Fin e13 → Fin d,
        (symBlk F k1 (Fin.append w12 w13 ∘ Fin.cast he1.symm)) ^ 2 = (symBlkNorm F k1) ^ 2 := by
    rw [sum_finAppendCast he1 (fun x ↦ (symBlk F k1 x) ^ 2), symBlk_normSq_eq hF k1]
  have hs2 : ∑ w12 : Fin e12 → Fin d, ∑ w23 : Fin e23 → Fin d,
        (symBlk F k2 (Fin.append w12 w23 ∘ Fin.cast he2.symm)) ^ 2 = (symBlkNorm F k2) ^ 2 := by
    rw [sum_finAppendCast he2 (fun x ↦ (symBlk F k2 x) ^ 2), symBlk_normSq_eq hF k2]
  have hs3 : ∑ w13 : Fin e13 → Fin d, ∑ w23 : Fin e23 → Fin d,
        (symBlk F k3 (Fin.append w13 w23 ∘ Fin.cast he3.symm)) ^ 2 = (symBlkNorm F k3) ^ 2 := by
    rw [sum_finAppendCast he3 (fun x ↦ (symBlk F k3 x) ^ 2), symBlk_normSq_eq hF k3]
  rw [hs1, hs2, hs3] at hsq
  have hrhs_nn : 0 ≤ symBlkNorm F k1 * symBlkNorm F k2 * symBlkNorm F k3 :=
    mul_nonneg (mul_nonneg (symBlkNorm_nonneg F k1) (symBlkNorm_nonneg F k2))
      (symBlkNorm_nonneg F k3)
  refine (le_abs_self _).trans ?_
  rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
  exact Real.sqrt_le_sqrt (hsq.trans_eq (by ring))

/-- Family B half-graph `U(k, r)` (unnormalized by `√24`, paired with a `1 / 24` factor). -/
private def halfU {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (k : BlockKind) {r fX fT : ℕ}
    (hX : r + fX = extDeg k) (hT : r + fT = 4)
    (freeX : Fin fX → Fin d) (freeT : Fin fT → Fin d) : ℝ :=
  ∑ c : Fin r → Fin d,
    symBlk F k (Fin.append c freeX ∘ Fin.cast hX.symm)
      * cw F (List.ofFn (Fin.append c freeT ∘ Fin.cast hT.symm))

private def opFactor {d : ℕ} (F : MvPolynomial (Fin d) ℝ) : ℕ → ℝ
  | 2 => √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))
  | _ => √(√(a1Param F / 32))

private lemma opFactor_one {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    opFactor F 1 = √(√(a1Param F / 32)) := rfl

private lemma opFactor_two {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    opFactor F 2 = √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)) := rfl

private lemma opFactor_three {d : ℕ} (F : MvPolynomial (Fin d) ℝ) :
    opFactor F 3 = √(√(a1Param F / 32)) := rfl

private lemma opFactor_nonneg {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (r : ℕ) :
    0 ≤ opFactor F r := by
  unfold opFactor
  split <;> exact Real.sqrt_nonneg _

private lemma cw_kernel_sq_r1 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ c₁ : Fin 1 → Fin d, ∑ c₂ : Fin 1 → Fin d,
        (∑ t : Fin 3 → Fin d,
          cw F (List.ofFn (Fin.append c₁ t ∘ Fin.cast (rfl : 1 + 3 = 4).symm))
            * cw F (List.ofFn (Fin.append c₂ t ∘ Fin.cast (rfl : 1 + 3 = 4).symm))) ^ 2
      = 576 * (a1Param F / 32) := by
  let e1 : Fin d ≃ (Fin 1 → Fin d) :=
    { toFun := fun a _ ↦ a, invFun := fun f ↦ f 0,
      left_inv := fun _ ↦ rfl, right_inv := fun f ↦ by ext i; fin_cases i; rfl }
  let e3 : (Fin d × Fin d × Fin d) ≃ (Fin 3 → Fin d) :=
    { toFun := fun p i ↦ match i with | 0 => p.2.2 | 1 => p.2.1 | 2 => p.1
      invFun := fun u ↦ (u 2, u 1, u 0),
      left_inv := fun ⟨_, _, _⟩ ↦ rfl, right_inv := fun u ↦ by ext i; fin_cases i <;> rfl }
  rw [← Fintype.sum_equiv e1 _ _ fun _ ↦ rfl]
  simp_rw [← Fintype.sum_equiv e1 _ _ fun _ ↦ rfl]
  have hinner : ∀ i j : Fin d,
      (∑ t : Fin 3 → Fin d,
        cw F (List.ofFn (Fin.append (e1 i) t ∘ Fin.cast (rfl : 1 + 3 = 4).symm))
          * cw F (List.ofFn (Fin.append (e1 j) t ∘ Fin.cast (rfl : 1 + 3 = 4).symm)))
        = 24 * matM F i j := fun i j ↦ by
    rw [← Fintype.sum_equiv e3 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    simp_rw [Fintype.sum_prod_type]
    unfold matM
    have hpt : ∀ c b a : Fin d,
        cw F (List.ofFn (Fin.append (e1 i) (e3 (c, b, a)) ∘ Fin.cast (rfl : 1 + 3 = 4).symm))
          * cw F (List.ofFn (Fin.append (e1 j) (e3 (c, b, a)) ∘ Fin.cast (rfl : 1 + 3 = 4).symm))
          = cw F [i, a, b, c] * cw F [j, a, b, c] := fun c b a ↦ by
      have h1 : ∀ u : Fin d,
          List.ofFn (Fin.append (e1 u) (e3 (c, b, a)) ∘ Fin.cast (rfl : 1 + 3 = 4).symm)
            = [u, a, b, c] := fun u ↦ by
        rw [ofFn_append_cast (rfl : 1 + 3 = 4)]; simp [List.ofFn_succ, e1, e3]
      rw [h1 i, h1 j]
    simp_rw [hpt]; ring
  simp_rw [hinner, mul_pow, ← Finset.mul_sum]
  have ha1 := hF.a1Param_eq_invH3
  unfold invH3 at ha1
  linarith

private lemma cw_kernel_sq_r2 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ c₁ : Fin 2 → Fin d, ∑ c₂ : Fin 2 → Fin d,
        (∑ t : Fin 2 → Fin d,
          cw F (List.ofFn (Fin.append c₁ t ∘ Fin.cast (rfl : 2 + 2 = 4).symm))
            * cw F (List.ofFn (Fin.append c₂ t ∘ Fin.cast (rfl : 2 + 2 = 4).symm))) ^ 2
      = 576 * ((a1Param F + 2 * a2Param F - a3Param F) / 144) := by
  let e2 : (Fin d × Fin d) ≃ (Fin 2 → Fin d) :=
    { toFun := fun p i ↦ match i with | 0 => p.1 | 1 => p.2
      invFun := fun f ↦ (f 0, f 1),
      left_inv := fun ⟨_, _⟩ ↦ rfl, right_inv := fun f ↦ by ext i; fin_cases i <;> rfl }
  have hinner : ∀ a b c e : Fin d,
      (∑ t : Fin 2 → Fin d,
        cw F (List.ofFn (Fin.append (e2 (a, b)) t ∘ Fin.cast (rfl : 2 + 2 = 4).symm))
          * cw F (List.ofFn (Fin.append (e2 (c, e)) t ∘ Fin.cast (rfl : 2 + 2 = 4).symm)))
        = 24 * tenB F a b c e := fun a b c e ↦ by
    rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    unfold tenB
    have hpt : ∀ u v : Fin d,
        cw F (List.ofFn (Fin.append (e2 (a, b)) (e2 (u, v)) ∘ Fin.cast (rfl : 2 + 2 = 4).symm))
          * cw F (List.ofFn (Fin.append (e2 (c, e)) (e2 (u, v)) ∘ Fin.cast (rfl : 2 + 2 = 4).symm))
          = cw F [a, b, u, v] * cw F [c, e, u, v] := fun u v ↦ by
      have h1 : ∀ x y : Fin d,
          List.ofFn (Fin.append (e2 (x, y)) (e2 (u, v)) ∘ Fin.cast (rfl : 2 + 2 = 4).symm)
            = [x, y, u, v] := fun x y ↦ by
        rw [ofFn_append_cast (rfl : 2 + 2 = 4)]; simp [List.ofFn_succ, e2]
      rw [h1 a b, h1 c e]
    simp_rw [hpt]; ring
  have h1 : (∑ c₁ : Fin 2 → Fin d, ∑ c₂ : Fin 2 → Fin d,
        (∑ t : Fin 2 → Fin d,
          cw F (List.ofFn (Fin.append c₁ t ∘ Fin.cast (rfl : 2 + 2 = 4).symm))
            * cw F (List.ofFn (Fin.append c₂ t ∘ Fin.cast (rfl : 2 + 2 = 4).symm))) ^ 2)
      = ∑ a : Fin d, ∑ b : Fin d, ∑ c : Fin d, ∑ e : Fin d, (24 * tenB F a b c e) ^ 2 := by
    rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun a _ ↦ Finset.sum_congr rfl fun b _ ↦ ?_
    rw [← Fintype.sum_equiv e2 _ _ fun _ ↦ rfl, Fintype.sum_prod_type]
    refine Finset.sum_congr rfl fun c _ ↦ Finset.sum_congr rfl fun e _ ↦ ?_
    rw [hinner a b c e]
  rw [h1]
  simp_rw [mul_pow, ← Finset.mul_sum]
  have h2 := hF.a1_add_two_a2_sub_a3_eq_invH2
  unfold invH2 at h2
  linarith

private lemma sum_gram_sq_comm {α β : Type*} [Fintype α] [Fintype β] (G : α → β → ℝ) :
    (∑ a₁ : α, ∑ a₂ : α, (∑ b : β, G a₁ b * G a₂ b) ^ 2)
      = ∑ b₁ : β, ∑ b₂ : β, (∑ a : α, G a b₁ * G a b₂) ^ 2 := by
  trans ∑ a₁, ∑ a₂, ∑ b₁, ∑ b₂, (G a₁ b₁ * G a₂ b₁) * (G a₁ b₂ * G a₂ b₂)
  · refine Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ ?_
    rw [sq, Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.mul_sum _ _ _
  · symm
    trans ∑ b₁, ∑ b₂, ∑ a₁, ∑ a₂, (G a₁ b₁ * G a₂ b₁) * (G a₁ b₂ * G a₂ b₂)
    · refine Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ ?_
      rw [sq, Finset.sum_mul]
      refine Finset.sum_congr rfl fun _ _ ↦ ?_
      rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun _ _ ↦ by ring
    · trans ∑ b₁, ∑ a₁, ∑ a₂, ∑ b₂, (G a₁ b₁ * G a₂ b₁) * (G a₁ b₂ * G a₂ b₂)
      · refine Finset.sum_congr rfl fun _ _ ↦ ?_
        rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm
      · rw [Finset.sum_comm]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.sum_comm

private lemma cw_kernel_sq_r3 {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F) :
    ∑ c₁ : Fin 3 → Fin d, ∑ c₂ : Fin 3 → Fin d,
        (∑ t : Fin 1 → Fin d,
          cw F (List.ofFn (Fin.append c₁ t ∘ Fin.cast (rfl : 3 + 1 = 4).symm))
            * cw F (List.ofFn (Fin.append c₂ t ∘ Fin.cast (rfl : 3 + 1 = 4).symm))) ^ 2
      = 576 * (a1Param F / 32) := by
  rw [sum_gram_sq_comm (fun (c : Fin 3 → Fin d) (t : Fin 1 → Fin d) ↦
    cw F (List.ofFn (Fin.append c t ∘ Fin.cast (rfl : 3 + 1 = 4).symm)))]
  rw [← cw_kernel_sq_r1 hF]
  refine Finset.sum_congr rfl fun t₁ _ ↦ Finset.sum_congr rfl fun t₂ _ ↦ ?_
  refine congrArg (· ^ 2) (Finset.sum_congr rfl fun c _ ↦ ?_)
  have hp : ∀ t : Fin 1 → Fin d,
      cw F (List.ofFn (Fin.append c t ∘ Fin.cast (rfl : 3 + 1 = 4).symm))
        = cw F (List.ofFn (Fin.append t c ∘ Fin.cast (rfl : 1 + 3 = 4).symm)) := fun t ↦ by
    rw [ofFn_append_cast (rfl : 3 + 1 = 4), ofFn_append_cast (rfl : 1 + 3 = 4)]
    exact cw_perm F List.perm_append_comm
  rw [hp t₁, hp t₂]

private lemma halfU_normSq_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (k : BlockKind) {r fX fT : ℕ} (hr : r = 1 ∨ r = 2 ∨ r = 3)
    (hX : r + fX = extDeg k) (hT : r + fT = 4) :
    ∑ freeX : Fin fX → Fin d, ∑ freeT : Fin fT → Fin d,
        (halfU F k hX hT freeX freeT) ^ 2
      ≤ 24 * (symBlkNorm F k * opFactor F r) ^ 2 := by
  have hcs := sum_contr_sq_le
    (fun (freeX : Fin fX → Fin d) (c : Fin r → Fin d) ↦
      symBlk F k (Fin.append c freeX ∘ Fin.cast hX.symm))
    (fun (c : Fin r → Fin d) (freeT : Fin fT → Fin d) ↦
      cw F (List.ofFn (Fin.append c freeT ∘ Fin.cast hT.symm)))
  have hXsum : ∑ freeX : Fin fX → Fin d, ∑ c : Fin r → Fin d,
        (symBlk F k (Fin.append c freeX ∘ Fin.cast hX.symm)) ^ 2 = (symBlkNorm F k) ^ 2 := by
    rw [Finset.sum_comm, sum_finAppendCast hX (fun x ↦ (symBlk F k x) ^ 2), symBlk_normSq_eq hF k]
  rw [hXsum] at hcs
  have hsq576 : √(576 : ℝ) = 24 := by
    rw [show (576 : ℝ) = 24 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hker : √(∑ c₁ : Fin r → Fin d, ∑ c₂ : Fin r → Fin d,
        (∑ freeT : Fin fT → Fin d,
          cw F (List.ofFn (Fin.append c₁ freeT ∘ Fin.cast hT.symm))
            * cw F (List.ofFn (Fin.append c₂ freeT ∘ Fin.cast hT.symm))) ^ 2)
      = 24 * (opFactor F r) ^ 2 := by
    rcases hr with rfl | rfl | rfl
    · have hfT : fT = 3 := by omega
      subst hfT
      rw [cw_kernel_sq_r1 hF, Real.sqrt_mul (by norm_num), hsq576,
        opFactor_one, Real.sq_sqrt (Real.sqrt_nonneg _)]
    · have hfT : fT = 2 := by omega
      subst hfT
      rw [cw_kernel_sq_r2 hF, Real.sqrt_mul (by norm_num), hsq576,
        opFactor_two, Real.sq_sqrt (Real.sqrt_nonneg _)]
    · have hfT : fT = 1 := by omega
      subst hfT
      rw [cw_kernel_sq_r3 hF, Real.sqrt_mul (by norm_num), hsq576,
        opFactor_three, Real.sq_sqrt (Real.sqrt_nonneg _)]
  rw [hker] at hcs
  exact hcs.trans_eq (by ring)

/-- Family B: 3-vertex half-graph pairing `(1 / 24) * ⟨U(k₁, r₁), U(k₂, r₂)⟩`. -/
private def valHalfU {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (k1 k2 : BlockKind) {r1 r2 w12 w1T wT2 wTT : ℕ}
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2)
    (ht1 : r1 + (wT2 + wTT) = 4) (ht2 : r2 + (w1T + wTT) = 4) : ℝ :=
  (1 / 24 : ℝ) * ∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d,
    ∑ sT2 : Fin wT2 → Fin d, ∑ sTT : Fin wTT → Fin d,
      halfU F k1 h1 ht1 (Fin.append s12 s1T) (Fin.append sT2 sTT)
        * halfU F k2 h2 ht2 (Fin.append s12 sT2) (Fin.append s1T sTT)

private lemma valHalfU_le {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos4 F)
    (k1 k2 : BlockKind) {r1 r2 w12 w1T wT2 wTT : ℕ}
    (hr1 : r1 = 1 ∨ r1 = 2 ∨ r1 = 3) (hr2 : r2 = 1 ∨ r2 = 2 ∨ r2 = 3)
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2)
    (ht1 : r1 + (wT2 + wTT) = 4) (ht2 : r2 + (w1T + wTT) = 4) :
    valHalfU F k1 k2 h1 h2 ht1 ht2
      ≤ (symBlkNorm F k1 * opFactor F r1) * (symBlkNorm F k2 * opFactor F r2) := by
  let P := (Fin w12 → Fin d) × (Fin w1T → Fin d) × (Fin wT2 → Fin d) × (Fin wTT → Fin d)
  let f1 : P → ℝ := fun p ↦ halfU F k1 h1 ht1 (Fin.append p.1 p.2.1) (Fin.append p.2.2.1 p.2.2.2)
  let f2 : P → ℝ := fun p ↦ halfU F k2 h2 ht2 (Fin.append p.1 p.2.2.1) (Fin.append p.2.1 p.2.2.2)
  have hrew : valHalfU F k1 k2 h1 h2 ht1 ht2 = (1 / 24 : ℝ) * ∑ p : P, f1 p * f2 p := by
    unfold valHalfU; congr 1
    rw [Fintype.sum_prod_type]; simp_rw [Fintype.sum_prod_type]; rfl
  have hcs := Finset.sum_mul_sq_le_sq_mul_sq Finset.univ f1 f2
  have hs1 : ∑ p : P, (f1 p) ^ 2 ≤ 24 * (symBlkNorm F k1 * opFactor F r1) ^ 2 := by
    let eq1 : P ≃ (Fin (w12 + w1T) → Fin d) × (Fin (wT2 + wTT) → Fin d) :=
      { toFun := fun p ↦ (Fin.append p.1 p.2.1, Fin.append p.2.2.1 p.2.2.2)
        invFun := fun q ↦ ((finAppendEquiv _).symm q.1 |>.1, (finAppendEquiv _).symm q.1 |>.2,
          (finAppendEquiv _).symm q.2 |>.1, (finAppendEquiv _).symm q.2 |>.2)
        left_inv := fun ⟨a, b, c, e⟩ ↦ by
          have hA := (finAppendEquiv (Fin d)).left_inv (a, b)
          have hB := (finAppendEquiv (Fin d)).left_inv (c, e)
          simp only [P, finAppendEquiv, Equiv.coe_fn_symm_mk, Prod.mk.injEq] at hA hB ⊢
          exact ⟨hA.1, hA.2, hB.1, hB.2⟩
        right_inv := fun ⟨q1, q2⟩ ↦ by
          have hA := (finAppendEquiv (Fin d)).right_inv q1
          have hB := (finAppendEquiv (Fin d)).right_inv q2
          exact Prod.ext hA hB }
    rw [Fintype.sum_equiv eq1 (fun p ↦ (f1 p) ^ 2)
      (fun q ↦ (halfU F k1 h1 ht1 q.1 q.2) ^ 2) fun _ ↦ rfl, Fintype.sum_prod_type]
    exact halfU_normSq_le hF k1 hr1 h1 ht1
  have hs2 : ∑ p : P, (f2 p) ^ 2 ≤ 24 * (symBlkNorm F k2 * opFactor F r2) ^ 2 := by
    let eq2 : P ≃ (Fin (w12 + wT2) → Fin d) × (Fin (w1T + wTT) → Fin d) :=
      { toFun := fun p ↦ (Fin.append p.1 p.2.2.1, Fin.append p.2.1 p.2.2.2)
        invFun := fun q ↦ ((finAppendEquiv _).symm q.1 |>.1, (finAppendEquiv _).symm q.2 |>.1,
          (finAppendEquiv _).symm q.1 |>.2, (finAppendEquiv _).symm q.2 |>.2)
        left_inv := fun ⟨a, b, c, e⟩ ↦ by
          have hA := (finAppendEquiv (Fin d)).left_inv (a, c)
          have hB := (finAppendEquiv (Fin d)).left_inv (b, e)
          simp only [P, finAppendEquiv, Equiv.coe_fn_symm_mk, Prod.mk.injEq] at hA hB ⊢
          exact ⟨hA.1, hB.1, hA.2, hB.2⟩
        right_inv := fun ⟨q1, q2⟩ ↦ by
          have hA := (finAppendEquiv (Fin d)).right_inv q1
          have hB := (finAppendEquiv (Fin d)).right_inv q2
          exact Prod.ext hA hB }
    rw [Fintype.sum_equiv eq2 (fun p ↦ (f2 p) ^ 2)
      (fun q ↦ (halfU F k2 h2 ht2 q.1 q.2) ^ 2) fun _ ↦ rfl, Fintype.sum_prod_type]
    exact halfU_normSq_le hF k2 hr2 h2 ht2
  have hprod_le : (∑ p : P, f1 p * f2 p) ^ 2
      ≤ (24 * ((symBlkNorm F k1 * opFactor F r1) * (symBlkNorm F k2 * opFactor F r2))) ^ 2 := by
    have hnn1 : 0 ≤ ∑ p : P, (f2 p) ^ 2 := Finset.sum_nonneg fun _ _ ↦ sq_nonneg _
    have hnn2 : 0 ≤ 24 * (symBlkNorm F k1 * opFactor F r1) ^ 2 := by positivity
    exact (hcs.trans (mul_le_mul hs1 hs2 hnn1 hnn2)).trans_eq (by ring)
  have hrhs_nn : 0 ≤ (symBlkNorm F k1 * opFactor F r1) * (symBlkNorm F k2 * opFactor F r2) :=
    mul_nonneg (mul_nonneg (symBlkNorm_nonneg F k1) (opFactor_nonneg F r1))
      (mul_nonneg (symBlkNorm_nonneg F k2) (opFactor_nonneg F r2))
  rw [hrew]
  refine (le_abs_self _).trans ?_
  rw [← Real.sqrt_sq_eq_abs, ← Real.sqrt_sq hrhs_nn]
  refine Real.sqrt_le_sqrt ?_
  rw [mul_pow]
  have h576 : (1 / 24 : ℝ) ^ 2 * (24 * ((symBlkNorm F k1 * opFactor F r1)
      * (symBlkNorm F k2 * opFactor F r2))) ^ 2
      = ((symBlkNorm F k1 * opFactor F r1) * (symBlkNorm F k2 * opFactor F r2)) ^ 2 := by ring
  rw [← h576]
  exact mul_le_mul_of_nonneg_left hprod_le (sq_nonneg _)

end cs_bounds

/-! ### Section 6: Generic expansion of `val3Blk` and `valHalfU` into `gsum (phiC F)` -/

section graph_bridge

private def vPair (b : Fin 3) (s : Fin 2) : Fin 6 := ⟨2 * b.1 + s.1, by omega⟩

private def vHalf (side : Fin 2) (s : Fin 2) : Fin 6 := ⟨3 * side.1 + s.1, by omega⟩

private def edges3Blk {k1 k2 k3 : BlockKind} {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3)
    (o1 : Fin (extDeg k1) → Fin 2) (o2 : Fin (extDeg k2) → Fin 2)
    (o3 : Fin (extDeg k3) → Fin 2) : List (Fin 6 × Fin 6) :=
  List.ofFn (fun t : Fin e12 ↦
      (vPair 0 (o1 (Fin.cast he1 (Fin.castAdd e13 t))),
       vPair 1 (o2 (Fin.cast he2 (Fin.castAdd e23 t)))))
  ++ List.ofFn (fun t : Fin e13 ↦
      (vPair 0 (o1 (Fin.cast he1 (Fin.natAdd e12 t))),
       vPair 2 (o3 (Fin.cast he3 (Fin.castAdd e23 t)))))
  ++ List.ofFn (fun t : Fin e23 ↦
      (vPair 1 (o2 (Fin.cast he2 (Fin.natAdd e12 t))),
       vPair 2 (o3 (Fin.cast he3 (Fin.natAdd e13 t)))))
  ++ List.ofFn (fun _ : Fin (intMult k1) ↦ ((0 : Fin 6), (1 : Fin 6)))
  ++ List.ofFn (fun _ : Fin (intMult k2) ↦ ((2 : Fin 6), (3 : Fin 6)))
  ++ List.ofFn (fun _ : Fin (intMult k3) ↦ ((4 : Fin 6), (5 : Fin 6)))

private lemma vPair_ne {b1 b2 : Fin 3} (hb : b1 ≠ b2) (s1 s2 : Fin 2) :
    vPair b1 s1 ≠ vPair b2 s2 := by
  intro h; have := congrArg Fin.val h; simp [vPair] at this; omega

private lemma vPair_eq_iff (b : Fin 3) (s1 s2 : Fin 2) :
    vPair b s1 = vPair b s2 ↔ s1 = s2 := by
  constructor
  · intro h; ext; have := congrArg Fin.val h; simp [vPair] at this; omega
  · intro h; subst h; rfl

private lemma filter_ofFn_vPair_hit {d n : ℕ} (b1 b2 : Fin 3) (hb : b1 ≠ b2)
    (s1 s2 : Fin n → Fin 2) (idx : Fin n → Fin d) (c : Fin 2) :
    incidentWords (List.ofFn fun t : Fin n ↦ (vPair b1 (s1 t), vPair b2 (s2 t)))
        (idx ∘ Fin.cast List.length_ofFn) (vPair b1 c)
      = legsOf s1 c idx ∧
    incidentWords (List.ofFn fun t : Fin n ↦ (vPair b1 (s1 t), vPair b2 (s2 t)))
        (idx ∘ Fin.cast List.length_ofFn) (vPair b2 c)
      = legsOf s2 c idx := by
  rw [incidentWords_ofFn _ (fun t ↦ vPair_ne hb (s1 t) (s2 t)),
    incidentWords_ofFn _ (fun t ↦ vPair_ne hb (s1 t) (s2 t))]
  constructor
  · unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (vPair b2 (s2 t) == vPair b1 c) = false := beq_false_of_ne (vPair_ne hb.symm _ _)
    simp [hne, vPair_eq_iff]
  · unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (vPair b1 (s1 t) == vPair b2 c) = false := beq_false_of_ne (vPair_ne hb _ _)
    simp [hne, vPair_eq_iff]

private lemma filter_ofFn_vPair_miss {d n : ℕ} (b1 b2 b3 : Fin 3)
    (h12 : b1 ≠ b2) (h13 : b1 ≠ b3) (h23 : b2 ≠ b3)
    (s1 s2 : Fin n → Fin 2) (idx : Fin n → Fin d) (c : Fin 2) :
    incidentWords (List.ofFn fun t : Fin n ↦ (vPair b1 (s1 t), vPair b2 (s2 t)))
        (idx ∘ Fin.cast List.length_ofFn) (vPair b3 c) = [] := by
  rw [incidentWords_ofFn _ (fun t ↦ vPair_ne h12 (s1 t) (s2 t))]
  have hfilt : ((List.finRange n).filter fun t ↦
      vPair b1 (s1 t) == vPair b3 c || vPair b2 (s2 t) == vPair b3 c) = [] := by
    rw [List.filter_eq_nil_iff]
    intro t _
    have h1 : (vPair b1 (s1 t) == vPair b3 c) = false := beq_false_of_ne (vPair_ne h13 _ _)
    have h2 : (vPair b2 (s2 t) == vPair b3 c) = false := beq_false_of_ne (vPair_ne h23 _ _)
    simp [h1, h2]
  rw [hfilt]; rfl

private lemma incidentWords_const_ofFn {d n : ℕ} {a b : Fin 6} (hab : a ≠ b)
    (idx : Fin n → Fin d) (v : Fin 6) :
    incidentWords (List.ofFn fun _ : Fin n ↦ (a, b)) (idx ∘ Fin.cast List.length_ofFn) v
      = if v = a ∨ v = b then List.ofFn idx else [] := by
  rw [incidentWords_ofFn _ (fun _ ↦ hab)]
  split_ifs with hv
  · have hpred : (fun _ : Fin n ↦ a == v || b == v) = fun _ ↦ true := by
      funext _; rcases hv with rfl | rfl <;> simp
    rw [hpred, List.filter_true, List.ofFn_eq_map]
  · push Not at hv
    have hpred : (fun _ : Fin n ↦ a == v || b == v) = fun _ ↦ false := by
      funext _
      have h1 : (a == v) = false := beq_false_of_ne (Ne.symm hv.1)
      have h2 : (b == v) = false := beq_false_of_ne (Ne.symm hv.2)
      simp [h1, h2]
    rw [hpred, List.filter_false]; rfl

private lemma sum_cast_fin {d m n : ℕ} (h : m = n) (g : (Fin m → Fin d) → ℝ) :
    (∑ i : Fin m → Fin d, g i) = ∑ i : Fin n → Fin d, g (i ∘ Fin.cast h) :=
  (Fintype.sum_equiv (Equiv.arrowCongr (finCongr h.symm) (Equiv.refl _))
    (fun i ↦ g (i ∘ Fin.cast h)) g fun _ ↦ rfl).symm

/-- Generic 6-block sum equivalence for `gsum (phiC F) (L₁ ++ L₂ ++ L₃ ++ L₄ ++ L₅ ++ L₆)`. -/
private lemma gsum_phiC_append6 {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {n1 n2 n3 n4 n5 n6 : ℕ}
    (L1 L2 L3 L4 L5 L6 : List (Fin 6 × Fin 6))
    (h1 : L1.length = n1) (h2 : L2.length = n2) (h3 : L3.length = n3)
    (h4 : L4.length = n4) (h5 : L5.length = n5) (h6 : L6.length = n6) :
    gsum (phiC F) (L1 ++ L2 ++ L3 ++ L4 ++ L5 ++ L6) (fun _ ↦ [])
      = ∑ i1 : Fin n1 → Fin d, ∑ i2 : Fin n2 → Fin d, ∑ i3 : Fin n3 → Fin d,
          ∑ i4 : Fin n4 → Fin d, ∑ i5 : Fin n5 → Fin d, ∑ i6 : Fin n6 → Fin d,
            ∏ v : Fin 6, cw F (
              incidentWords L1 (i1 ∘ Fin.cast h1) v
              ++ incidentWords L2 (i2 ∘ Fin.cast h2) v
              ++ incidentWords L3 (i3 ∘ Fin.cast h3) v
              ++ incidentWords L4 (i4 ∘ Fin.cast h4) v
              ++ incidentWords L5 (i5 ∘ Fin.cast h5) v
              ++ incidentWords L6 (i6 ∘ Fin.cast h6) v) := by
  rw [gsum_phiC_eq_sum_incident,
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4 ++ L5) L6 (fun w ↦ ∏ v, cw F (w v)),
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4) L5
      (fun w ↦ ∑ i6, ∏ v, cw F (w v ++ incidentWords L6 i6 v)),
    sum_incident_append (L1 ++ L2 ++ L3) L4
      (fun w ↦ ∑ i5, ∑ i6, ∏ v, cw F
        (w v ++ incidentWords L5 i5 v ++ incidentWords L6 i6 v)),
    sum_incident_append (L1 ++ L2) L3
      (fun w ↦ ∑ i4, ∑ i5, ∑ i6, ∏ v, cw F
        (w v ++ incidentWords L4 i4 v ++ incidentWords L5 i5 v ++ incidentWords L6 i6 v)),
    sum_incident_append L1 L2
      (fun w ↦ ∑ i3, ∑ i4, ∑ i5, ∑ i6, ∏ v, cw F
        (w v ++ incidentWords L3 i3 v ++ incidentWords L4 i4 v
          ++ incidentWords L5 i5 v ++ incidentWords L6 i6 v))]
  rw [sum_cast_fin h1]
  refine Finset.sum_congr rfl fun i1 _ ↦ ?_
  rw [sum_cast_fin h2]
  refine Finset.sum_congr rfl fun i2 _ ↦ ?_
  rw [sum_cast_fin h3]
  refine Finset.sum_congr rfl fun i3 _ ↦ ?_
  rw [sum_cast_fin h4]
  refine Finset.sum_congr rfl fun i4 _ ↦ ?_
  rw [sum_cast_fin h5]
  refine Finset.sum_congr rfl fun i5 _ ↦ ?_
  rw [sum_cast_fin h6]

private lemma single3Blk_eq_gsum {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (k1 k2 k3 : BlockKind) {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3)
    (o1 : Fin (extDeg k1) → Fin 2) (o2 : Fin (extDeg k2) → Fin 2)
    (o3 : Fin (extDeg k3) → Fin 2) :
    24 ^ 3 * ∑ w12 : Fin e12 → Fin d, ∑ w13 : Fin e13 → Fin d, ∑ w23 : Fin e23 → Fin d,
        blkSplit F k1 o1 (Fin.append w12 w13 ∘ Fin.cast he1.symm)
          * blkSplit F k2 o2 (Fin.append w12 w23 ∘ Fin.cast he2.symm)
          * blkSplit F k3 o3 (Fin.append w13 w23 ∘ Fin.cast he3.symm)
      = gsum (phiC F) (edges3Blk he1 he2 he3 o1 o2 o3) (fun _ ↦ []) := by
  unfold edges3Blk
  rw [gsum_phiC_append6 F _ _ _ _ _ _ List.length_ofFn List.length_ofFn List.length_ofFn
    List.length_ofFn List.length_ofFn List.length_ofFn]
  unfold blkSplit
  have h24 : ∀ (a b c : ℝ),
      24 ^ 3 * (((1 / 24 : ℝ) * a) * ((1 / 24 : ℝ) * b) * ((1 / 24 : ℝ) * c))
        = a * b * c := fun _ _ _ ↦ by ring
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun w12 _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun w13 _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun w23 _ ↦ ?_
  rw [h24, Finset.sum_mul, Finset.sum_mul]
  refine Finset.sum_congr rfl fun u1 _ ↦ ?_
  conv_lhs => arg 1; rw [Finset.mul_sum]
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl fun u2 _ ↦ ?_
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun u3 _ ↦ ?_
  rw [Fin.prod_univ_six]
  have h01 := fun c ↦ filter_ofFn_vPair_hit 0 1 (by decide)
    (fun t : Fin e12 ↦ o1 (Fin.cast he1 (Fin.castAdd e13 t)))
    (fun t : Fin e12 ↦ o2 (Fin.cast he2 (Fin.castAdd e23 t))) w12 c
  have h02 := fun c ↦ filter_ofFn_vPair_hit 0 2 (by decide)
    (fun t : Fin e13 ↦ o1 (Fin.cast he1 (Fin.natAdd e12 t)))
    (fun t : Fin e13 ↦ o3 (Fin.cast he3 (Fin.castAdd e23 t))) w13 c
  have h12 := fun c ↦ filter_ofFn_vPair_hit 1 2 (by decide)
    (fun t : Fin e23 ↦ o2 (Fin.cast he2 (Fin.natAdd e12 t)))
    (fun t : Fin e23 ↦ o3 (Fin.cast he3 (Fin.natAdd e13 t))) w23 c
  have hm01 := fun c ↦ filter_ofFn_vPair_miss 0 1 2 (by decide) (by decide) (by decide)
    (fun t : Fin e12 ↦ o1 (Fin.cast he1 (Fin.castAdd e13 t)))
    (fun t : Fin e12 ↦ o2 (Fin.cast he2 (Fin.castAdd e23 t))) w12 c
  have hm02 := fun c ↦ filter_ofFn_vPair_miss 0 2 1 (by decide) (by decide) (by decide)
    (fun t : Fin e13 ↦ o1 (Fin.cast he1 (Fin.natAdd e12 t)))
    (fun t : Fin e13 ↦ o3 (Fin.cast he3 (Fin.castAdd e23 t))) w13 c
  have hm12 := fun c ↦ filter_ofFn_vPair_miss 1 2 0 (by decide) (by decide) (by decide)
    (fun t : Fin e23 ↦ o2 (Fin.cast he2 (Fin.natAdd e12 t)))
    (fun t : Fin e23 ↦ o3 (Fin.cast he3 (Fin.natAdd e13 t))) w23 c
  have hc0 : (0 : Fin 6) = vPair 0 0 := rfl
  have hc1 : (1 : Fin 6) = vPair 0 1 := rfl
  have hc2 : (2 : Fin 6) = vPair 1 0 := rfl
  have hc3 : (3 : Fin 6) = vPair 1 1 := rfl
  have hc4 : (4 : Fin 6) = vPair 2 0 := rfl
  have hc5 : (5 : Fin 6) = vPair 2 1 := rfl
  rw [legsOf_append he1 o1 0 w12 w13, legsOf_append he1 o1 1 w12 w13,
    legsOf_append he2 o2 0 w12 w23, legsOf_append he2 o2 1 w12 w23,
    legsOf_append he3 o3 0 w13 w23, legsOf_append he3 o3 1 w13 w23]
  simp only [incidentWords_const_ofFn (show (0 : Fin 6) ≠ 1 by decide),
    incidentWords_const_ofFn (show (2 : Fin 6) ≠ 3 by decide),
    incidentWords_const_ofFn (show (4 : Fin 6) ≠ 5 by decide),
    hc0, hc1, hc2, hc3, hc4, hc5,
    (h01 0).1, (h01 1).1, (h01 0).2, (h01 1).2,
    (h02 0).1, (h02 1).1, (h02 0).2, (h02 1).2,
    (h12 0).1, (h12 1).1, (h12 0).2, (h12 1).2,
    hm01 0, hm01 1, hm02 0, hm02 1, hm12 0, hm12 1]
  simp only [← hc0, ← hc1, ← hc2, ← hc3, ← hc4, ← hc5]
  simp [List.append_assoc]
  ring

private def splits3BlkList (w : ℕ) {k1 k2 k3 : BlockKind} {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3) :
    List (ℕ × List (Fin 6 × Fin 6)) :=
  (ownerSplits k1).flatMap fun o1 ↦
    (ownerSplits k2).flatMap fun o2 ↦
      (ownerSplits k3).map fun o3 ↦ (w, edges3Blk he1 he2 he3 o1 o2 o3)

private lemma list_sum_flatMap_aux {α β : Type*} [AddCommMonoid β] (f : α → List β) :
    ∀ l : List α, (l.flatMap f).sum = (l.map fun x ↦ (f x).sum).sum
  | [] => rfl
  | x :: l => by simp [List.sum_append, list_sum_flatMap_aux f l]

private lemma val3Blk_eq_splitsList {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (coeff w : ℕ) (k1 k2 k3 : BlockKind) {e12 e13 e23 : ℕ}
    (he1 : e12 + e13 = extDeg k1) (he2 : e12 + e23 = extDeg k2) (he3 : e13 + e23 = extDeg k3)
    (hcw : coeff = w * ((ownerSplits k1).length * (ownerSplits k2).length
      * (ownerSplits k3).length)) :
    24 ^ 3 * ((coeff : ℝ) * val3Blk F k1 k2 k3 he1 he2 he3)
      = ((splits3BlkList w he1 he2 he3).map fun x ↦
          (x.1 : ℝ) * gsum (phiC F) x.2 (fun _ ↦ [])).sum := by
  have hlen1 : ((ownerSplits k1).length : ℝ) ≠ 0 := by cases k1 <;> simp [ownerSplits]
  have hlen2 : ((ownerSplits k2).length : ℝ) ≠ 0 := by cases k2 <;> simp [ownerSplits]
  have hlen3 : ((ownerSplits k3).length : ℝ) ≠ 0 := by cases k3 <;> simp [ownerSplits]
  have hc_eq : (coeff : ℝ) * ((1 : ℝ) / ((ownerSplits k1).length : ℝ))
      * ((1 : ℝ) / ((ownerSplits k2).length : ℝ))
      * ((1 : ℝ) / ((ownerSplits k3).length : ℝ)) = (w : ℝ) := by
    rw [hcw]; push_cast; field_simp
  unfold val3Blk symBlk
  have hexp : ∀ w12 w13 w23,
      ((1 : ℝ) / ((ownerSplits k1).length : ℝ)
          * ((ownerSplits k1).map fun o1 ↦
              blkSplit F k1 o1 (Fin.append w12 w13 ∘ Fin.cast he1.symm)).sum)
        * ((1 : ℝ) / ((ownerSplits k2).length : ℝ)
          * ((ownerSplits k2).map fun o2 ↦
              blkSplit F k2 o2 (Fin.append w12 w23 ∘ Fin.cast he2.symm)).sum)
        * ((1 : ℝ) / ((ownerSplits k3).length : ℝ)
          * ((ownerSplits k3).map fun o3 ↦
              blkSplit F k3 o3 (Fin.append w13 w23 ∘ Fin.cast he3.symm)).sum)
      = ((1 : ℝ) / ((ownerSplits k1).length : ℝ))
        * ((1 : ℝ) / ((ownerSplits k2).length : ℝ))
        * ((1 : ℝ) / ((ownerSplits k3).length : ℝ))
        * ((ownerSplits k1).map fun o1 ↦
            ((ownerSplits k2).map fun o2 ↦
              ((ownerSplits k3).map fun o3 ↦
                blkSplit F k1 o1 (Fin.append w12 w13 ∘ Fin.cast he1.symm)
                * blkSplit F k2 o2 (Fin.append w12 w23 ∘ Fin.cast he2.symm)
                * blkSplit F k3 o3 (Fin.append w13 w23 ∘ Fin.cast he3.symm)).sum).sum).sum := by
    intro w12 w13 w23
    have hm := list_sum_mul3
      ((ownerSplits k1).map fun o1 ↦ blkSplit F k1 o1 (Fin.append w12 w13 ∘ Fin.cast he1.symm))
      ((ownerSplits k2).map fun o2 ↦ blkSplit F k2 o2 (Fin.append w12 w23 ∘ Fin.cast he2.symm))
      ((ownerSplits k3).map fun o3 ↦ blkSplit F k3 o3 (Fin.append w13 w23 ∘ Fin.cast he3.symm))
    simp only [List.map_map] at hm
    have hre : ∀ (c1 c2 c3 x1 x2 x3 : ℝ),
        (c1 * x1) * (c2 * x2) * (c3 * x3) = c1 * c2 * c3 * (x1 * x2 * x3) :=
      fun _ _ _ _ _ _ ↦ by ring
    rw [hre, hm]
    rfl
  simp_rw [hexp, ← Finset.mul_sum]
  have hfac : ∀ X : ℝ,
      24 ^ 3 * ((coeff : ℝ) * (((1 : ℝ) / ((ownerSplits k1).length : ℝ))
        * ((1 : ℝ) / ((ownerSplits k2).length : ℝ))
        * ((1 : ℝ) / ((ownerSplits k3).length : ℝ)) * X))
      = (w : ℝ) * (24 ^ 3 * X) := fun X ↦ by rw [← hc_eq]; ring
  rw [hfac]
  simp_rw [finset_sum_list_map_sum Finset.univ, list_mul_sum]
  unfold splits3BlkList
  simp only [List.map_flatMap, list_sum_flatMap_aux, List.map_map, Function.comp_def]
  congr 1; refine List.map_congr_left fun o1 _ ↦ ?_
  congr 1; refine List.map_congr_left fun o2 _ ↦ ?_
  congr 1; refine List.map_congr_left fun o3 _ ↦ ?_
  rw [← single3Blk_eq_gsum F k1 k2 k3 he1 he2 he3 o1 o2 o3]; rfl

private def edgesHalfU {k1 k2 : BlockKind} {r1 r2 w12 w1T wT2 : ℕ} (wTT : ℕ)
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2)
    (o1 : Fin (extDeg k1) → Fin 2) (o2 : Fin (extDeg k2) → Fin 2) : List (Fin 6 × Fin 6) :=
  List.ofFn (fun t : Fin r1 ↦
      (vHalf 0 (o1 (Fin.cast h1 (Fin.castAdd (w12 + w1T) t))), (2 : Fin 6)))
  ++ List.ofFn (fun t : Fin r2 ↦
      (vHalf 1 (o2 (Fin.cast h2 (Fin.castAdd (w12 + wT2) t))), (5 : Fin 6)))
  ++ List.ofFn (fun t : Fin w12 ↦
      (vHalf 0 (o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.castAdd w1T t)))),
       vHalf 1 (o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.castAdd wT2 t))))))
  ++ List.ofFn (fun t : Fin w1T ↦
      (vHalf 0 (o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.natAdd w12 t)))), (5 : Fin 6)))
  ++ List.ofFn (fun t : Fin wT2 ↦
      ((2 : Fin 6), vHalf 1 (o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.natAdd w12 t))))))
  ++ List.ofFn (fun _ : Fin wTT ↦ ((2 : Fin 6), (5 : Fin 6)))
  ++ List.ofFn (fun _ : Fin (intMult k1) ↦ ((0 : Fin 6), (1 : Fin 6)))
  ++ List.ofFn (fun _ : Fin (intMult k2) ↦ ((3 : Fin 6), (4 : Fin 6)))

private lemma vHalf_ne_two (side : Fin 2) (s : Fin 2) : vHalf side s ≠ 2 := by
  fin_cases side <;> fin_cases s <;> decide

private lemma vHalf_ne_five (side : Fin 2) (s : Fin 2) : vHalf side s ≠ 5 := by
  fin_cases side <;> fin_cases s <;> decide

private lemma vHalf_ne_other {s1 s2 : Fin 2} (hs : s1 ≠ s2) (a b : Fin 2) :
    vHalf s1 a ≠ vHalf s2 b := by
  fin_cases s1 <;> fin_cases s2 <;> fin_cases a <;> fin_cases b <;> simp_all [vHalf]

private lemma vHalf_eq_iff (side : Fin 2) (a b : Fin 2) :
    vHalf side a = vHalf side b ↔ a = b := by
  fin_cases side <;> fin_cases a <;> fin_cases b <;> decide

/-- Generic 8-block sum equivalence for `gsum (phiC F) (L1 ++ ... ++ L8)`. -/
private lemma gsum_phiC_append8 {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    {n1 n2 n3 n4 n5 n6 n7 n8 : ℕ}
    (L1 L2 L3 L4 L5 L6 L7 L8 : List (Fin 6 × Fin 6))
    (h1 : L1.length = n1) (h2 : L2.length = n2) (h3 : L3.length = n3) (h4 : L4.length = n4)
    (h5 : L5.length = n5) (h6 : L6.length = n6) (h7 : L7.length = n7) (h8 : L8.length = n8) :
    gsum (phiC F) (L1 ++ L2 ++ L3 ++ L4 ++ L5 ++ L6 ++ L7 ++ L8) (fun _ ↦ [])
      = ∑ i1 : Fin n1 → Fin d, ∑ i2 : Fin n2 → Fin d, ∑ i3 : Fin n3 → Fin d,
          ∑ i4 : Fin n4 → Fin d, ∑ i5 : Fin n5 → Fin d, ∑ i6 : Fin n6 → Fin d,
            ∑ i7 : Fin n7 → Fin d, ∑ i8 : Fin n8 → Fin d,
              ∏ v : Fin 6, cw F (
                incidentWords L1 (i1 ∘ Fin.cast h1) v
                ++ incidentWords L2 (i2 ∘ Fin.cast h2) v
                ++ incidentWords L3 (i3 ∘ Fin.cast h3) v
                ++ incidentWords L4 (i4 ∘ Fin.cast h4) v
                ++ incidentWords L5 (i5 ∘ Fin.cast h5) v
                ++ incidentWords L6 (i6 ∘ Fin.cast h6) v
                ++ incidentWords L7 (i7 ∘ Fin.cast h7) v
                ++ incidentWords L8 (i8 ∘ Fin.cast h8) v) := by
  rw [gsum_phiC_eq_sum_incident,
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4 ++ L5 ++ L6 ++ L7) L8 (fun w ↦ ∏ v, cw F (w v)),
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4 ++ L5 ++ L6) L7
      (fun w ↦ ∑ i8, ∏ v, cw F (w v ++ incidentWords L8 i8 v)),
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4 ++ L5) L6
      (fun w ↦ ∑ i7, ∑ i8, ∏ v, cw F
        (w v ++ incidentWords L7 i7 v ++ incidentWords L8 i8 v)),
    sum_incident_append (L1 ++ L2 ++ L3 ++ L4) L5
      (fun w ↦ ∑ i6, ∑ i7, ∑ i8, ∏ v, cw F
        (w v ++ incidentWords L6 i6 v ++ incidentWords L7 i7 v ++ incidentWords L8 i8 v)),
    sum_incident_append (L1 ++ L2 ++ L3) L4
      (fun w ↦ ∑ i5, ∑ i6, ∑ i7, ∑ i8, ∏ v, cw F
        (w v ++ incidentWords L5 i5 v ++ incidentWords L6 i6 v
          ++ incidentWords L7 i7 v ++ incidentWords L8 i8 v)),
    sum_incident_append (L1 ++ L2) L3
      (fun w ↦ ∑ i4, ∑ i5, ∑ i6, ∑ i7, ∑ i8, ∏ v, cw F
        (w v ++ incidentWords L4 i4 v ++ incidentWords L5 i5 v ++ incidentWords L6 i6 v
          ++ incidentWords L7 i7 v ++ incidentWords L8 i8 v)),
    sum_incident_append L1 L2
      (fun w ↦ ∑ i3, ∑ i4, ∑ i5, ∑ i6, ∑ i7, ∑ i8, ∏ v, cw F
        (w v ++ incidentWords L3 i3 v ++ incidentWords L4 i4 v ++ incidentWords L5 i5 v
          ++ incidentWords L6 i6 v ++ incidentWords L7 i7 v ++ incidentWords L8 i8 v))]
  rw [sum_cast_fin h1]
  refine Finset.sum_congr rfl fun i1 _ ↦ ?_
  rw [sum_cast_fin h2]
  refine Finset.sum_congr rfl fun i2 _ ↦ ?_
  rw [sum_cast_fin h3]
  refine Finset.sum_congr rfl fun i3 _ ↦ ?_
  rw [sum_cast_fin h4]
  refine Finset.sum_congr rfl fun i4 _ ↦ ?_
  rw [sum_cast_fin h5]
  refine Finset.sum_congr rfl fun i5 _ ↦ ?_
  rw [sum_cast_fin h6]
  refine Finset.sum_congr rfl fun i6 _ ↦ ?_
  rw [sum_cast_fin h7]
  refine Finset.sum_congr rfl fun i7 _ ↦ ?_
  rw [sum_cast_fin h8]

private lemma incident_vHalf_fixed {d n : ℕ} (side : Fin 2) (fixed : Fin 6)
    (hfix : ∀ s, vHalf side s ≠ fixed) (s : Fin n → Fin 2) (idx : Fin n → Fin d) :
    (∀ c : Fin 2, incidentWords (List.ofFn fun t ↦ (vHalf side (s t), fixed))
        (idx ∘ Fin.cast List.length_ofFn) (vHalf side c) = legsOf s c idx) ∧
    (incidentWords (List.ofFn fun t ↦ (vHalf side (s t), fixed))
        (idx ∘ Fin.cast List.length_ofFn) fixed = List.ofFn idx) ∧
    (∀ v : Fin 6, (∀ c, vHalf side c ≠ v) → fixed ≠ v →
      incidentWords (List.ofFn fun t ↦ (vHalf side (s t), fixed))
        (idx ∘ Fin.cast List.length_ofFn) v = []) := by
  refine ⟨fun c ↦ ?_, ?_, fun v hv1 hv2 ↦ ?_⟩
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (fixed == vHalf side c) = false := beq_false_of_ne (hfix c).symm
    simp [hne, vHalf_eq_iff]
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    have hpred : (fun t : Fin n ↦ vHalf side (s t) == fixed || fixed == fixed) = fun _ ↦ true := by
      funext _; simp
    rw [hpred, List.filter_true, List.ofFn_eq_map]
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    have hfilt : ((List.finRange n).filter fun t ↦ vHalf side (s t) == v || fixed == v) = [] := by
      rw [List.filter_eq_nil_iff]
      intro t _
      have h1 : (vHalf side (s t) == v) = false := beq_false_of_ne (hv1 (s t))
      have h2 : (fixed == v) = false := beq_false_of_ne hv2
      simp [h1, h2]
    rw [hfilt]; rfl

private lemma incident_fixed_vHalf {d n : ℕ} (side : Fin 2) (fixed : Fin 6)
    (hfix : ∀ s, fixed ≠ vHalf side s) (s : Fin n → Fin 2) (idx : Fin n → Fin d) :
    (∀ c : Fin 2, incidentWords (List.ofFn fun t ↦ (fixed, vHalf side (s t)))
        (idx ∘ Fin.cast List.length_ofFn) (vHalf side c) = legsOf s c idx) ∧
    (incidentWords (List.ofFn fun t ↦ (fixed, vHalf side (s t)))
        (idx ∘ Fin.cast List.length_ofFn) fixed = List.ofFn idx) ∧
    (∀ v : Fin 6, (∀ c, vHalf side c ≠ v) → fixed ≠ v →
      incidentWords (List.ofFn fun t ↦ (fixed, vHalf side (s t)))
        (idx ∘ Fin.cast List.length_ofFn) v = []) := by
  refine ⟨fun c ↦ ?_, ?_, fun v hv1 hv2 ↦ ?_⟩
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (fixed == vHalf side c) = false := beq_false_of_ne (hfix c)
    simp [hne, vHalf_eq_iff]
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    have hpred : (fun t : Fin n ↦ fixed == fixed || vHalf side (s t) == fixed) = fun _ ↦ true := by
      funext _; simp
    rw [hpred, List.filter_true, List.ofFn_eq_map]
  · rw [incidentWords_ofFn _ (fun t ↦ hfix (s t))]
    have hfilt : ((List.finRange n).filter fun t ↦ fixed == v || vHalf side (s t) == v) = [] := by
      rw [List.filter_eq_nil_iff]
      intro t _
      have h1 : (fixed == v) = false := beq_false_of_ne hv2
      have h2 : (vHalf side (s t) == v) = false := beq_false_of_ne (hv1 (s t))
      simp [h1, h2]
    rw [hfilt]; rfl

private lemma incident_vHalf01 {d n : ℕ} (s0 s1 : Fin n → Fin 2) (idx : Fin n → Fin d) :
    (∀ c : Fin 2, incidentWords (List.ofFn fun t ↦ (vHalf 0 (s0 t), vHalf 1 (s1 t)))
        (idx ∘ Fin.cast List.length_ofFn) (vHalf 0 c) = legsOf s0 c idx) ∧
    (∀ c : Fin 2, incidentWords (List.ofFn fun t ↦ (vHalf 0 (s0 t), vHalf 1 (s1 t)))
        (idx ∘ Fin.cast List.length_ofFn) (vHalf 1 c) = legsOf s1 c idx) ∧
    (∀ v : Fin 6, v = 2 ∨ v = 5 →
      incidentWords (List.ofFn fun t ↦ (vHalf 0 (s0 t), vHalf 1 (s1 t)))
        (idx ∘ Fin.cast List.length_ofFn) v = []) := by
  refine ⟨fun c ↦ ?_, fun c ↦ ?_, fun v hv ↦ ?_⟩
  · rw [incidentWords_ofFn _ (fun t ↦ vHalf_ne_other (by decide) (s0 t) (s1 t))]
    unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (vHalf 1 (s1 t) == vHalf 0 c) = false :=
      beq_false_of_ne (vHalf_ne_other (by decide) _ _)
    simp [hne, vHalf_eq_iff]
  · rw [incidentWords_ofFn _ (fun t ↦ vHalf_ne_other (by decide) (s0 t) (s1 t))]
    unfold legsOf; congr 1; refine List.filter_congr fun t _ ↦ ?_
    have hne : (vHalf 0 (s0 t) == vHalf 1 c) = false :=
      beq_false_of_ne (vHalf_ne_other (by decide) _ _)
    simp [hne, vHalf_eq_iff]
  · rw [incidentWords_ofFn _ (fun t ↦ vHalf_ne_other (by decide) (s0 t) (s1 t))]
    have hfilt : ((List.finRange n).filter fun t ↦
        vHalf 0 (s0 t) == v || vHalf 1 (s1 t) == v) = [] := by
      rw [List.filter_eq_nil_iff]
      intro t _
      rcases hv with rfl | rfl
      · simp [beq_false_of_ne (vHalf_ne_two 0 _), beq_false_of_ne (vHalf_ne_two 1 _)]
      · simp [beq_false_of_ne (vHalf_ne_five 0 _), beq_false_of_ne (vHalf_ne_five 1 _)]
    rw [hfilt]; rfl

private lemma singleHalfU_eq_gsum {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (k1 k2 : BlockKind) {r1 r2 w12 w1T wT2 wTT : ℕ}
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2)
    (ht1 : r1 + (wT2 + wTT) = 4) (ht2 : r2 + (w1T + wTT) = 4)
    (o1 : Fin (extDeg k1) → Fin 2) (o2 : Fin (extDeg k2) → Fin 2) :
    24 ^ 3 * ((1 / 24 : ℝ) * ∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d,
        ∑ sT2 : Fin wT2 → Fin d, ∑ sTT : Fin wTT → Fin d,
          (∑ c1 : Fin r1 → Fin d,
            blkSplit F k1 o1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
              * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
          * (∑ c2 : Fin r2 → Fin d,
            blkSplit F k2 o2 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
              * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))))
      = gsum (phiC F) (edgesHalfU wTT h1 h2 o1 o2) (fun _ ↦ []) := by
  unfold edgesHalfU
  rw [gsum_phiC_append8 F _ _ _ _ _ _ _ _ List.length_ofFn List.length_ofFn List.length_ofFn
    List.length_ofFn List.length_ofFn List.length_ofFn List.length_ofFn List.length_ofFn]
  unfold blkSplit
  -- Push all sums together and swap `(s12, s1T, sT2, sTT, c1, u1, c2, u2)` to
  -- `(c1, c2, s12, s1T, sT2, sTT, u1, u2)`:
  have hre : 24 ^ 3 * ((1 / 24 : ℝ) * ∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d,
        ∑ sT2 : Fin wT2 → Fin d, ∑ sTT : Fin wTT → Fin d,
          (∑ c1 : Fin r1 → Fin d,
            ((1 / 24 : ℝ) * ∑ u1 : Fin (intMult k1) → Fin d,
              cw F (legsOf o1 0 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                ++ List.ofFn u1)
              * cw F (legsOf o1 1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                ++ List.ofFn u1))
              * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
          * (∑ c2 : Fin r2 → Fin d,
            ((1 / 24 : ℝ) * ∑ u2 : Fin (intMult k2) → Fin d,
              cw F (legsOf o2 0 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                ++ List.ofFn u2)
              * cw F (legsOf o2 1 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                ++ List.ofFn u2))
              * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))))
      = ∑ c1 : Fin r1 → Fin d, ∑ c2 : Fin r2 → Fin d,
          ∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d,
            ∑ sT2 : Fin wT2 → Fin d, ∑ sTT : Fin wTT → Fin d,
              ∑ u1 : Fin (intMult k1) → Fin d, ∑ u2 : Fin (intMult k2) → Fin d,
                (cw F (legsOf o1 0 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                    ++ List.ofFn u1)
                  * cw F (legsOf o1 1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                    ++ List.ofFn u1)
                  * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
                * (cw F (legsOf o2 0 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                    ++ List.ofFn u2)
                  * cw F (legsOf o2 1 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                    ++ List.ofFn u2)
                  * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))) := by
    have hpair : ∀ (A : (Fin r1 → Fin d) → ℝ) (B : (Fin r2 → Fin d) → ℝ),
        (∑ c1, A c1) * (∑ c2, B c2) = ∑ c1, ∑ c2, A c1 * B c2 := fun A B ↦ by
      rw [Finset.sum_mul]; exact Finset.sum_congr rfl fun _ _ ↦ Finset.mul_sum _ _ _
    simp_rw [hpair]
    have h24_out : ∀ X : ℝ, 24 ^ 3 * ((1 / 24 : ℝ) * X) = 24 ^ 2 * X := fun _ ↦ by ring
    rw [h24_out]
    have bubble : ∀ {α β : Type} [Fintype α] [Fintype β] (g : α → β → ℝ),
        (∑ a, ∑ b, g a b) = ∑ b, ∑ a, g a b := fun _ ↦ Finset.sum_comm
    -- Bubble `c1` across `sTT, sT2, s1T, s12`:
    rw [show (∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d, ∑ sT2 : Fin wT2 → Fin d,
          ∑ sTT : Fin wTT → Fin d, ∑ c1 : Fin r1 → Fin d, ∑ c2 : Fin r2 → Fin d,
            (((1 / 24 : ℝ) * ∑ u1 : Fin (intMult k1) → Fin d,
                cw F (legsOf o1 0 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                  ++ List.ofFn u1)
                * cw F (legsOf o1 1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                  ++ List.ofFn u1))
              * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
            * (((1 / 24 : ℝ) * ∑ u2 : Fin (intMult k2) → Fin d,
                cw F (legsOf o2 0 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                  ++ List.ofFn u2)
                * cw F (legsOf o2 1 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                  ++ List.ofFn u2))
              * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))))
        = ∑ c1 : Fin r1 → Fin d, ∑ c2 : Fin r2 → Fin d,
          ∑ s12 : Fin w12 → Fin d, ∑ s1T : Fin w1T → Fin d,
          ∑ sT2 : Fin wT2 → Fin d, ∑ sTT : Fin wTT → Fin d,
            (((1 / 24 : ℝ) * ∑ u1 : Fin (intMult k1) → Fin d,
                cw F (legsOf o1 0 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                  ++ List.ofFn u1)
                * cw F (legsOf o1 1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                  ++ List.ofFn u1))
              * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
            * (((1 / 24 : ℝ) * ∑ u2 : Fin (intMult k2) → Fin d,
                cw F (legsOf o2 0 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                  ++ List.ofFn u2)
                * cw F (legsOf o2 1 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                  ++ List.ofFn u2))
              * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))) by
      rw [Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [bubble _]
      refine Finset.sum_congr rfl fun _ _ ↦ ?_
      rw [Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦
        Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [Finset.sum_congr rfl fun _ _ ↦ Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [Finset.sum_congr rfl fun _ _ ↦ bubble _]
      rw [bubble _]]
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun c1 _ ↦ ?_
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun c2 _ ↦ ?_
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun s12 _ ↦ ?_
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun s1T _ ↦ ?_
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun sT2 _ ↦ ?_
    rw [Finset.mul_sum]; refine Finset.sum_congr rfl fun sTT _ ↦ ?_
    have h24 : ∀ (a b c e : ℝ),
        24 ^ 2 * (((1 / 24 : ℝ) * a * b) * ((1 / 24 : ℝ) * c * e)) = (a * b) * (c * e) :=
      fun _ _ _ _ ↦ by ring
    rw [h24, Finset.sum_mul, Finset.sum_mul]
    refine Finset.sum_congr rfl fun u1 _ ↦ ?_
    rw [Finset.sum_mul, Finset.mul_sum]
  rw [hre]
  refine Finset.sum_congr rfl fun c1 _ ↦ Finset.sum_congr rfl fun c2 _ ↦
    Finset.sum_congr rfl fun s12 _ ↦ Finset.sum_congr rfl fun s1T _ ↦
      Finset.sum_congr rfl fun sT2 _ ↦ Finset.sum_congr rfl fun sTT _ ↦
        Finset.sum_congr rfl fun u1 _ ↦ Finset.sum_congr rfl fun u2 _ ↦ ?_
  rw [Fin.prod_univ_six]
  have hB1 := incident_vHalf_fixed 0 2 (vHalf_ne_two 0)
    (fun t : Fin r1 ↦ o1 (Fin.cast h1 (Fin.castAdd (w12 + w1T) t))) c1
  have hB2 := incident_vHalf_fixed 1 5 (vHalf_ne_five 1)
    (fun t : Fin r2 ↦ o2 (Fin.cast h2 (Fin.castAdd (w12 + wT2) t))) c2
  have hB3 := incident_vHalf01
    (fun t : Fin w12 ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.castAdd w1T t))))
    (fun t : Fin w12 ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.castAdd wT2 t)))) s12
  have hB4 := incident_vHalf_fixed 0 5 (vHalf_ne_five 0)
    (fun t : Fin w1T ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.natAdd w12 t)))) s1T
  have hB5 := incident_fixed_vHalf 1 2 (fun s ↦ (vHalf_ne_two 1 s).symm)
    (fun t : Fin wT2 ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.natAdd w12 t)))) sT2
  have hC6 := incidentWords_const_ofFn (show (2 : Fin 6) ≠ 5 by decide) sTT
  have hC7 := incidentWords_const_ofFn (show (0 : Fin 6) ≠ 1 by decide) u1
  have hC8 := incidentWords_const_ofFn (show (3 : Fin 6) ≠ 4 by decide) u2
  have hv0 : (0 : Fin 6) = vHalf 0 0 := rfl
  have hv1 : (1 : Fin 6) = vHalf 0 1 := rfl
  have hv3 : (3 : Fin 6) = vHalf 1 0 := rfl
  have hv4 : (4 : Fin 6) = vHalf 1 1 := rfl
  rw [legsOf_append h1 o1 0 c1 (Fin.append s12 s1T),
    legsOf_append h1 o1 1 c1 (Fin.append s12 s1T),
    legsOf_append h2 o2 0 c2 (Fin.append s12 sT2),
    legsOf_append h2 o2 1 c2 (Fin.append s12 sT2)]
  have hleg1_0 := legsOf_append (rfl : w12 + w1T = w12 + w1T)
    (fun j ↦ o1 (Fin.cast h1 (Fin.natAdd r1 j))) 0 s12 s1T
  have hleg1_1 := legsOf_append (rfl : w12 + w1T = w12 + w1T)
    (fun j ↦ o1 (Fin.cast h1 (Fin.natAdd r1 j))) 1 s12 s1T
  have hleg2_0 := legsOf_append (rfl : w12 + wT2 = w12 + wT2)
    (fun j ↦ o2 (Fin.cast h2 (Fin.natAdd r2 j))) 0 s12 sT2
  have hleg2_1 := legsOf_append (rfl : w12 + wT2 = w12 + wT2)
    (fun j ↦ o2 (Fin.cast h2 (Fin.natAdd r2 j))) 1 s12 sT2
  simp only [Fin.cast_refl, Function.comp_id, id_eq] at hleg1_0 hleg1_1 hleg2_0 hleg2_1
  rw [hleg1_0, hleg1_1, hleg2_0, hleg2_1]
  rw [ofFn_append_cast ht1 c1 (Fin.append sT2 sTT),
    ofFn_append_cast ht2 c2 (Fin.append s1T sTT)]
  have hofT1 := ofFn_append_cast (rfl : wT2 + wTT = wT2 + wTT) sT2 sTT
  have hofT2 := ofFn_append_cast (rfl : w1T + wTT = w1T + wTT) s1T sTT
  simp only [Fin.cast_refl, Function.comp_id] at hofT1 hofT2
  rw [hofT1, hofT2]
  have hmiss1 : ∀ v : Fin 6, v = 3 ∨ v = 4 ∨ v = 5 →
      (∀ c, vHalf 0 c ≠ v) ∧ (2 : Fin 6) ≠ v := by
    intro v hv
    rcases hv with rfl | rfl | rfl <;> exact ⟨fun c ↦ by fin_cases c <;> decide, by decide⟩
  have hmiss2 : ∀ v : Fin 6, v = 0 ∨ v = 1 ∨ v = 2 →
      (∀ c, vHalf 1 c ≠ v) ∧ (5 : Fin 6) ≠ v := by
    intro v hv
    rcases hv with rfl | rfl | rfl <;> exact ⟨fun c ↦ by fin_cases c <;> decide, by decide⟩
  have hmiss4 : ∀ v : Fin 6, v = 2 ∨ v = 3 ∨ v = 4 →
      (∀ c, vHalf 0 c ≠ v) ∧ (5 : Fin 6) ≠ v := by
    intro v hv
    rcases hv with rfl | rfl | rfl <;> exact ⟨fun c ↦ by fin_cases c <;> decide, by decide⟩
  have hmiss5 : ∀ v : Fin 6, v = 0 ∨ v = 1 ∨ v = 5 →
      (∀ c, vHalf 1 c ≠ v) ∧ (2 : Fin 6) ≠ v := by
    intro v hv
    rcases hv with rfl | rfl | rfl <;> exact ⟨fun c ↦ by fin_cases c <;> decide, by decide⟩
  let W (v : Fin 6) : List (Fin d) :=
    incidentWords (List.ofFn fun t : Fin r1 ↦
        (vHalf 0 (o1 (Fin.cast h1 (Fin.castAdd (w12 + w1T) t))), (2 : Fin 6)))
      (c1 ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun t : Fin r2 ↦
        (vHalf 1 (o2 (Fin.cast h2 (Fin.castAdd (w12 + wT2) t))), (5 : Fin 6)))
      (c2 ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun t : Fin w12 ↦
        (vHalf 0 (o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.castAdd w1T t)))),
         vHalf 1 (o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.castAdd wT2 t))))))
      (s12 ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun t : Fin w1T ↦
        (vHalf 0 (o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.natAdd w12 t)))), (5 : Fin 6)))
      (s1T ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun t : Fin wT2 ↦
        ((2 : Fin 6), vHalf 1 (o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.natAdd w12 t))))))
      (sT2 ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun _ : Fin wTT ↦ ((2 : Fin 6), (5 : Fin 6)))
      (sTT ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun _ : Fin (intMult k1) ↦ ((0 : Fin 6), (1 : Fin 6)))
      (u1 ∘ Fin.cast List.length_ofFn) v
    ++ incidentWords (List.ofFn fun _ : Fin (intMult k2) ↦ ((3 : Fin 6), (4 : Fin 6)))
      (u2 ∘ Fin.cast List.length_ofFn) v
  have hw0 : W 0 = legsOf (fun i ↦ o1 (Fin.cast h1 (Fin.castAdd (w12 + w1T) i))) 0 c1
      ++ (legsOf (fun i ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.castAdd w1T i)))) 0 s12
        ++ legsOf (fun j ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.natAdd w12 j)))) 0 s1T)
      ++ List.ofFn u1 := by
    dsimp only [W]
    rw [hC6 0, hC7 0, hC8 0,
      hB2.2.2 0 (hmiss2 0 (Or.inl rfl)).1 (hmiss2 0 (Or.inl rfl)).2,
      hB5.2.2 0 (hmiss5 0 (Or.inl rfl)).1 (hmiss5 0 (Or.inl rfl)).2, hv0,
      hB1.1 0, hB3.1 0, hB4.1 0]
    simp [vHalf, List.append_assoc]
  have hw1 : W 1 = legsOf (fun i ↦ o1 (Fin.cast h1 (Fin.castAdd (w12 + w1T) i))) 1 c1
      ++ (legsOf (fun i ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.castAdd w1T i)))) 1 s12
        ++ legsOf (fun j ↦ o1 (Fin.cast h1 (Fin.natAdd r1 (Fin.natAdd w12 j)))) 1 s1T)
      ++ List.ofFn u1 := by
    dsimp only [W]
    rw [hC6 1, hC7 1, hC8 1,
      hB2.2.2 1 (hmiss2 1 (Or.inr (Or.inl rfl))).1 (hmiss2 1 (Or.inr (Or.inl rfl))).2,
      hB5.2.2 1 (hmiss5 1 (Or.inr (Or.inl rfl))).1 (hmiss5 1 (Or.inr (Or.inl rfl))).2, hv1,
      hB1.1 1, hB3.1 1, hB4.1 1]
    simp [vHalf, List.append_assoc]
  have hw2 : W 2 = List.ofFn c1 ++ (List.ofFn sT2 ++ List.ofFn sTT) := by
    dsimp only [W]
    rw [hC6 2, hC7 2, hC8 2, hB1.2.1,
      hB2.2.2 2 (hmiss2 2 (Or.inr (Or.inr rfl))).1 (hmiss2 2 (Or.inr (Or.inr rfl))).2,
      hB3.2.2 2 (Or.inl rfl),
      hB4.2.2 2 (hmiss4 2 (Or.inl rfl)).1 (hmiss4 2 (Or.inl rfl)).2, hB5.2.1]
    simp [List.append_assoc]
  have hw3 : W 3 = legsOf (fun i ↦ o2 (Fin.cast h2 (Fin.castAdd (w12 + wT2) i))) 0 c2
      ++ (legsOf (fun i ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.castAdd wT2 i)))) 0 s12
        ++ legsOf (fun j ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.natAdd w12 j)))) 0 sT2)
      ++ List.ofFn u2 := by
    dsimp only [W]
    rw [hC6 3, hC7 3, hC8 3,
      hB1.2.2 3 (hmiss1 3 (Or.inl rfl)).1 (hmiss1 3 (Or.inl rfl)).2,
      hB4.2.2 3 (hmiss4 3 (Or.inr (Or.inl rfl))).1 (hmiss4 3 (Or.inr (Or.inl rfl))).2, hv3,
      hB2.1 0, hB3.2.1 0, hB5.1 0]
    simp [vHalf, List.append_assoc]
  have hw4 : W 4 = legsOf (fun i ↦ o2 (Fin.cast h2 (Fin.castAdd (w12 + wT2) i))) 1 c2
      ++ (legsOf (fun i ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.castAdd wT2 i)))) 1 s12
        ++ legsOf (fun j ↦ o2 (Fin.cast h2 (Fin.natAdd r2 (Fin.natAdd w12 j)))) 1 sT2)
      ++ List.ofFn u2 := by
    dsimp only [W]
    rw [hC6 4, hC7 4, hC8 4,
      hB1.2.2 4 (hmiss1 4 (Or.inr (Or.inl rfl))).1 (hmiss1 4 (Or.inr (Or.inl rfl))).2,
      hB4.2.2 4 (hmiss4 4 (Or.inr (Or.inr rfl))).1 (hmiss4 4 (Or.inr (Or.inr rfl))).2, hv4,
      hB2.1 1, hB3.2.1 1, hB5.1 1]
    simp [vHalf, List.append_assoc]
  have hw5 : W 5 = List.ofFn c2 ++ (List.ofFn s1T ++ List.ofFn sTT) := by
    dsimp only [W]
    rw [hC6 5, hC7 5, hC8 5,
      hB1.2.2 5 (hmiss1 5 (Or.inr (Or.inr rfl))).1 (hmiss1 5 (Or.inr (Or.inr rfl))).2,
      hB2.2.1, hB3.2.2 5 (Or.inr rfl), hB4.2.1,
      hB5.2.2 5 (hmiss5 5 (Or.inr (Or.inr rfl))).1 (hmiss5 5 (Or.inr (Or.inr rfl))).2]
    simp [List.append_assoc]
  change _ = cw F (W 0) * cw F (W 1) * cw F (W 2) * cw F (W 3) * cw F (W 4) * cw F (W 5)
  rw [hw0, hw1, hw2, hw3, hw4, hw5]
  ring

private def splitsHalfUList (w : ℕ) {k1 k2 : BlockKind} {r1 r2 w12 w1T wT2 : ℕ} (wTT : ℕ)
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2) :
    List (ℕ × List (Fin 6 × Fin 6)) :=
  (ownerSplits k1).flatMap fun o1 ↦
    (ownerSplits k2).map fun o2 ↦ (w, edgesHalfU wTT h1 h2 o1 o2)

private lemma valHalfU_eq_splitsList {d : ℕ} (F : MvPolynomial (Fin d) ℝ)
    (coeff w : ℕ) (k1 k2 : BlockKind) {r1 r2 w12 w1T wT2 wTT : ℕ}
    (h1 : r1 + (w12 + w1T) = extDeg k1) (h2 : r2 + (w12 + wT2) = extDeg k2)
    (ht1 : r1 + (wT2 + wTT) = 4) (ht2 : r2 + (w1T + wTT) = 4)
    (hcw : coeff = w * ((ownerSplits k1).length * (ownerSplits k2).length)) :
    24 ^ 3 * ((coeff : ℝ) * valHalfU F k1 k2 h1 h2 ht1 ht2)
      = ((splitsHalfUList w wTT h1 h2).map fun x ↦
          (x.1 : ℝ) * gsum (phiC F) x.2 (fun _ ↦ [])).sum := by
  have hlen1 : ((ownerSplits k1).length : ℝ) ≠ 0 := by cases k1 <;> simp [ownerSplits]
  have hlen2 : ((ownerSplits k2).length : ℝ) ≠ 0 := by cases k2 <;> simp [ownerSplits]
  have hc_eq : (coeff : ℝ) * ((1 : ℝ) / ((ownerSplits k1).length : ℝ))
      * ((1 : ℝ) / ((ownerSplits k2).length : ℝ)) = (w : ℝ) := by
    rw [hcw]; push_cast; field_simp
  unfold valHalfU halfU symBlk
  have hpull1 : ∀ (freeX : Fin (w12 + w1T) → Fin d) (freeT : Fin (wT2 + wTT) → Fin d),
      (∑ c1 : Fin r1 → Fin d,
        ((1 : ℝ) / ((ownerSplits k1).length : ℝ)
          * ((ownerSplits k1).map fun o1 ↦
              blkSplit F k1 o1 (Fin.append c1 freeX ∘ Fin.cast h1.symm)).sum)
        * cw F (List.ofFn (Fin.append c1 freeT ∘ Fin.cast ht1.symm)))
      = (1 : ℝ) / ((ownerSplits k1).length : ℝ)
        * ((ownerSplits k1).map fun o1 ↦ ∑ c1 : Fin r1 → Fin d,
            blkSplit F k1 o1 (Fin.append c1 freeX ∘ Fin.cast h1.symm)
              * cw F (List.ofFn (Fin.append c1 freeT ∘ Fin.cast ht1.symm))).sum := by
    intro freeX freeT
    simp_rw [mul_assoc, ← Finset.mul_sum]
    congr 1
    simp_rw [list_sum_mul]
    exact finset_sum_list_map_sum Finset.univ _ (ownerSplits k1)
  have hpull2 : ∀ (freeX : Fin (w12 + wT2) → Fin d) (freeT : Fin (w1T + wTT) → Fin d),
      (∑ c2 : Fin r2 → Fin d,
        ((1 : ℝ) / ((ownerSplits k2).length : ℝ)
          * ((ownerSplits k2).map fun o2 ↦
              blkSplit F k2 o2 (Fin.append c2 freeX ∘ Fin.cast h2.symm)).sum)
        * cw F (List.ofFn (Fin.append c2 freeT ∘ Fin.cast ht2.symm)))
      = (1 : ℝ) / ((ownerSplits k2).length : ℝ)
        * ((ownerSplits k2).map fun o2 ↦ ∑ c2 : Fin r2 → Fin d,
            blkSplit F k2 o2 (Fin.append c2 freeX ∘ Fin.cast h2.symm)
              * cw F (List.ofFn (Fin.append c2 freeT ∘ Fin.cast ht2.symm))).sum := by
    intro freeX freeT
    simp_rw [mul_assoc, ← Finset.mul_sum]
    congr 1
    simp_rw [list_sum_mul]
    exact finset_sum_list_map_sum Finset.univ _ (ownerSplits k2)
  simp_rw [hpull1, hpull2]
  have hexp : ∀ s12 s1T sT2 sTT,
      ((1 : ℝ) / ((ownerSplits k1).length : ℝ)
          * ((ownerSplits k1).map fun o1 ↦ ∑ c1 : Fin r1 → Fin d,
              blkSplit F k1 o1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm))).sum)
        * ((1 : ℝ) / ((ownerSplits k2).length : ℝ)
          * ((ownerSplits k2).map fun o2 ↦ ∑ c2 : Fin r2 → Fin d,
              blkSplit F k2 o2 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm))).sum)
      = ((1 : ℝ) / ((ownerSplits k1).length : ℝ)) * ((1 : ℝ) / ((ownerSplits k2).length : ℝ))
        * ((ownerSplits k1).map fun o1 ↦
            ((ownerSplits k2).map fun o2 ↦
              (∑ c1 : Fin r1 → Fin d,
                blkSplit F k1 o1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
                  * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
              * (∑ c2 : Fin r2 → Fin d,
                blkSplit F k2 o2 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
                  * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT)
                      ∘ Fin.cast ht2.symm)))).sum).sum := by
    intro s12 s1T sT2 sTT
    have hm := list_sum_mul_list_sum
      ((ownerSplits k1).map fun o1 ↦ ∑ c1 : Fin r1 → Fin d,
        blkSplit F k1 o1 (Fin.append c1 (Fin.append s12 s1T) ∘ Fin.cast h1.symm)
          * cw F (List.ofFn (Fin.append c1 (Fin.append sT2 sTT) ∘ Fin.cast ht1.symm)))
      ((ownerSplits k2).map fun o2 ↦ ∑ c2 : Fin r2 → Fin d,
        blkSplit F k2 o2 (Fin.append c2 (Fin.append s12 sT2) ∘ Fin.cast h2.symm)
          * cw F (List.ofFn (Fin.append c2 (Fin.append s1T sTT) ∘ Fin.cast ht2.symm)))
    simp only [List.map_map] at hm
    have hre : ∀ (c1 c2 x1 x2 : ℝ), (c1 * x1) * (c2 * x2) = c1 * c2 * (x1 * x2) :=
      fun _ _ _ _ ↦ by ring
    rw [hre, hm]
    rfl
  simp_rw [hexp, ← Finset.mul_sum]
  have hfac : ∀ X : ℝ,
      24 ^ 3 * ((coeff : ℝ) * ((1 / 24 : ℝ) * (((1 : ℝ) / ((ownerSplits k1).length : ℝ))
        * ((1 : ℝ) / ((ownerSplits k2).length : ℝ)) * X)))
      = (w : ℝ) * (24 ^ 3 * ((1 / 24 : ℝ) * X)) := fun X ↦ by rw [← hc_eq]; ring
  rw [hfac]
  simp_rw [finset_sum_list_map_sum Finset.univ, list_mul_sum]
  unfold splitsHalfUList
  simp only [List.map_flatMap, list_sum_flatMap_aux, List.map_map, Function.comp_def]
  congr 1; refine List.map_congr_left fun o1 _ ↦ ?_
  congr 1; refine List.map_congr_left fun o2 _ ↦ ?_
  rw [← singleHalfU_eq_gsum F k1 k2 h1 h2 ht1 ht2 o1 o2]; rfl

end graph_bridge

/-! ### Section 7: Certified 16-term `ℕ^19` identity and `Chaos4.sixth_cumulant_le_sym` -/

section main_theorem

/-- The 178 sorted `(graphKey, connIdx, perm6)` oracle entries for all 1,830 split multigraphs. -/
private def oracleEntries : List (ℕ × Fin 19 × Perm6) := [
  (5068825913524242, 7, (1, 0, 3, 4, 5, 2)),
  (5101803209293842, 9, (2, 0, 4, 3, 1, 5)),
  (5101807235764242, 14, (0, 1, 3, 5, 2, 4)),
  (5102833749786642, 14, (2, 5, 0, 4, 3, 1)),
  (5102837776257042, 15, (0, 1, 2, 5, 3, 4)),
  (5102838027911442, 17, (0, 1, 2, 3, 5, 4)),
  (5349128366325777, 6, (4, 5, 3, 0, 1, 2)),
  (5349132660178977, 6, (5, 4, 3, 0, 1, 2)),
  (5349136954032177, 5, (0, 2, 1, 5, 3, 4)),
  (9289843000606737, 11, (1, 4, 3, 2, 5, 0)),
  (9289847027077137, 16, (4, 5, 2, 0, 3, 1)),
  (9289847294459937, 15, (0, 2, 1, 5, 4, 3)),
  (9289851053547537, 11, (4, 1, 3, 2, 5, 0)),
  (9289851320930337, 11, (4, 1, 5, 2, 3, 0)),
  (9290873541099537, 11, (1, 3, 4, 2, 5, 0)),
  (9290877567569937, 13, (2, 3, 0, 4, 1, 5)),
  (9290877819224337, 13, (3, 2, 0, 4, 1, 5)),
  (9290877834952737, 11, (1, 3, 0, 5, 2, 4)),
  (9290881845694737, 11, (3, 1, 4, 2, 5, 0)),
  (9290881861423137, 7, (1, 3, 0, 4, 2, 5)),
  (9290882113077537, 10, (1, 3, 0, 4, 2, 5)),
  (9290946537652242, 14, (0, 1, 3, 5, 4, 2)),
  (9290950564122642, 9, (2, 0, 4, 3, 5, 1)),
  (9291977078145042, 6, (2, 4, 0, 3, 1, 5)),
  (9291981356269842, 3, (2, 4, 0, 3, 1, 5)),
  (9572352527499282, 9, (4, 5, 3, 0, 1, 2)),
  (9572356821352482, 8, (0, 1, 2, 5, 4, 3)),
  (13809866315407377, 6, (4, 5, 3, 0, 2, 1)),
  (13809866582790177, 6, (5, 4, 3, 0, 2, 1)),
  (13809866850172977, 5, (0, 2, 1, 5, 4, 3)),
  (13810965825982482, 4, (4, 5, 3, 0, 2, 1)),
  (13810966093365282, 3, (5, 4, 3, 0, 2, 1)),
  (72357829733908497, 13, (4, 1, 3, 0, 2, 5)),
  (72357833760378897, 16, (2, 0, 4, 1, 5, 3)),
  (72357834012033297, 18, (0, 1, 4, 2, 5, 3)),
  (72357838038503697, 16, (2, 0, 4, 3, 5, 1)),
  (72357838290158097, 13, (1, 4, 2, 0, 3, 5)),
  (72374322408263697, 13, (3, 0, 4, 1, 2, 5)),
  (72374322659918097, 13, (3, 0, 5, 2, 1, 4)),
  (72374326434734097, 17, (0, 2, 3, 4, 1, 5)),
  (72374326686388497, 16, (2, 4, 0, 3, 5, 1)),
  (72374326938042897, 14, (0, 3, 2, 1, 4, 5)),
  (72638205183262737, 13, (0, 3, 2, 5, 4, 1)),
  (72638209209733137, 16, (4, 2, 3, 0, 1, 5)),
  (72638209461387537, 16, (2, 4, 3, 0, 1, 5)),
  (72638209477115937, 13, (0, 3, 1, 4, 5, 2)),
  (72638213487857937, 13, (3, 0, 2, 5, 4, 1)),
  (72638213503586337, 17, (0, 2, 1, 5, 3, 4)),
  (72638213755240737, 14, (0, 3, 1, 2, 5, 4)),
  (72638278179815442, 11, (4, 5, 1, 0, 2, 3)),
  (72638282206285842, 10, (1, 0, 3, 5, 4, 2)),
  (72655797368193042, 14, (2, 5, 0, 3, 4, 1)),
  (72655801394663442, 17, (0, 1, 2, 5, 3, 4)),
  (72655801646317842, 15, (0, 1, 2, 3, 5, 4)),
  (72655870097362947, 3, (0, 1, 5, 4, 2, 3)),
  (76563461710151697, 17, (0, 2, 3, 4, 5, 1)),
  (76563465736622097, 13, (3, 0, 4, 1, 5, 2)),
  (76563465988276497, 16, (2, 4, 0, 3, 1, 5)),
  (76563470014746897, 13, (3, 0, 5, 2, 4, 1)),
  (76563470266401297, 14, (0, 3, 2, 1, 5, 4)),
  (76579954384506897, 16, (2, 0, 4, 1, 3, 5)),
  (76579954636161297, 16, (2, 0, 4, 3, 1, 5)),
  (76579958410977297, 13, (4, 1, 3, 0, 5, 2)),
  (76579958662631697, 18, (0, 1, 4, 2, 3, 5)),
  (76579958914286097, 13, (1, 4, 2, 0, 5, 3)),
  (76596447058862097, 14, (0, 2, 3, 5, 1, 4)),
  (76596447310516497, 13, (2, 0, 5, 3, 1, 4)),
  (76596447562170897, 6, (2, 0, 5, 4, 1, 3)),
  (76842806619013137, 15, (0, 2, 3, 5, 4, 1)),
  (76842810645483537, 16, (2, 3, 0, 1, 4, 5)),
  (76842810912866337, 11, (1, 4, 0, 2, 5, 3)),
  (76842814671953937, 15, (0, 2, 3, 5, 1, 4)),
  (76842814939336737, 11, (1, 4, 0, 2, 3, 5)),
  (76843837159505937, 16, (0, 2, 3, 4, 5, 1)),
  (76843841185976337, 18, (0, 1, 2, 5, 4, 3)),
  (76843841437630737, 18, (0, 1, 2, 4, 5, 3)),
  (76843841453359137, 16, (0, 2, 1, 4, 5, 3)),
  (76843845464101137, 16, (2, 0, 3, 4, 5, 1)),
  (76843845479829537, 13, (1, 4, 0, 3, 2, 5)),
  (76843845731483937, 13, (1, 4, 0, 2, 3, 5)),
  (76843910156058642, 13, (1, 0, 4, 5, 3, 2)),
  (76843914182529042, 11, (1, 0, 4, 5, 3, 2)),
  (76844867699998737, 15, (0, 2, 3, 4, 5, 1)),
  (76844871978123537, 16, (2, 3, 0, 4, 1, 5)),
  (76844871993851937, 11, (1, 4, 0, 5, 2, 3)),
  (76844876256248337, 15, (0, 2, 3, 1, 5, 4)),
  (76844876271976737, 11, (1, 4, 0, 3, 2, 5)),
  (76844940696551442, 13, (1, 0, 4, 3, 5, 2)),
  (76844944974676242, 11, (1, 0, 4, 3, 5, 2)),
  (76860329833861137, 18, (0, 1, 2, 5, 3, 4)),
  (76860330085515537, 16, (2, 0, 3, 4, 1, 5)),
  (76860330101243937, 13, (1, 4, 0, 3, 5, 2)),
  (76860333860331537, 16, (0, 2, 3, 4, 1, 5)),
  (76860334111985937, 18, (0, 1, 2, 4, 3, 5)),
  (76860334127714337, 16, (0, 2, 1, 4, 3, 5)),
  (76860334379368737, 13, (1, 4, 0, 2, 5, 3)),
  (76860398803943442, 11, (1, 0, 4, 5, 2, 3)),
  (76860402830413842, 13, (1, 0, 4, 5, 2, 3)),
  (76861429344436242, 16, (0, 1, 2, 4, 5, 3)),
  (76861433370906642, 16, (0, 1, 2, 4, 3, 5)),
  (76861433622561042, 16, (0, 1, 2, 3, 4, 5)),
  (76861502073606147, 4, (0, 1, 4, 5, 2, 3)),
  (76877922018791442, 13, (1, 0, 4, 3, 2, 5)),
  (76877922270445842, 11, (1, 0, 4, 3, 2, 5)),
  (76877990721490947, 1, (0, 1, 5, 3, 2, 4)),
  (77124212608860177, 14, (2, 0, 1, 4, 3, 5)),
  (77124216635330577, 13, (2, 0, 1, 4, 5, 3)),
  (77124216902713377, 13, (0, 2, 1, 4, 5, 3)),
  (77124220929183777, 14, (0, 2, 1, 4, 3, 5)),
  (77124221196566577, 6, (0, 2, 1, 3, 5, 4)),
  (77125316145905682, 12, (0, 1, 2, 4, 5, 3)),
  (77125320439758882, 9, (0, 1, 2, 4, 5, 3)),
  (77141804793790482, 13, (0, 1, 2, 5, 4, 3)),
  (77141808820260882, 13, (1, 0, 2, 5, 4, 3)),
  (77141809087643682, 11, (0, 1, 2, 5, 4, 3)),
  (77159396978720787, 6, (0, 1, 2, 5, 3, 4)),
  (77440802968567827, 0, (0, 1, 2, 4, 5, 3)),
  (81065961810104337, 16, (4, 2, 3, 0, 5, 1)),
  (81065962061758737, 13, (3, 0, 2, 5, 1, 4)),
  (81065962077487137, 17, (0, 2, 1, 5, 4, 3)),
  (81065965836574737, 13, (0, 3, 2, 5, 1, 4)),
  (81065966088229137, 16, (2, 4, 3, 0, 5, 1)),
  (81065966103957537, 13, (0, 3, 1, 4, 2, 5)),
  (81065966355611937, 14, (0, 3, 1, 2, 4, 5)),
  (81066030780186642, 10, (1, 0, 3, 5, 2, 4)),
  (81066034806657042, 11, (4, 5, 1, 0, 3, 2)),
  (81067061320679442, 17, (0, 1, 2, 5, 4, 3)),
  (81067065347149842, 14, (2, 5, 0, 3, 1, 4)),
  (81067065598804242, 15, (0, 1, 2, 3, 4, 5)),
  (81067134049849347, 3, (0, 1, 4, 5, 2, 3)),
  (81082454484459537, 13, (0, 2, 3, 5, 1, 4)),
  (81082454736113937, 13, (2, 0, 3, 5, 1, 4)),
  (81082454751842337, 14, (2, 0, 5, 3, 1, 4)),
  (81082455003496737, 6, (2, 0, 4, 5, 1, 3)),
  (81082523454541842, 7, (1, 0, 3, 5, 2, 4)),
  (81083553995034642, 13, (0, 1, 3, 4, 2, 5)),
  (81083554246689042, 11, (1, 0, 3, 4, 2, 5)),
  (81083622697734147, 1, (0, 1, 3, 5, 2, 4)),
  (81346337259458577, 13, (2, 0, 1, 4, 3, 5)),
  (81346337526841377, 14, (0, 2, 1, 4, 5, 3)),
  (81346341285928977, 14, (2, 0, 1, 4, 5, 3)),
  (81346341553311777, 13, (0, 2, 1, 4, 3, 5)),
  (81346341820694577, 6, (0, 2, 1, 3, 4, 5)),
  (81347436770033682, 13, (1, 0, 2, 5, 3, 4)),
  (81347440796504082, 13, (0, 1, 2, 5, 3, 4)),
  (81347441063886882, 11, (0, 1, 2, 5, 3, 4)),
  (81363860474306577, 14, (2, 0, 1, 3, 5, 4)),
  (81363860725960977, 13, (2, 0, 1, 5, 3, 4)),
  (81363860741689377, 13, (0, 2, 1, 5, 3, 4)),
  (81363860993343777, 14, (0, 2, 1, 3, 5, 4)),
  (81363861009072177, 6, (0, 2, 1, 5, 4, 3)),
  (81363929444388882, 12, (0, 1, 2, 4, 3, 5)),
  (81363929711771682, 9, (0, 1, 2, 4, 3, 5)),
  (81364959984881682, 13, (0, 1, 2, 4, 3, 5)),
  (81364960236536082, 13, (1, 0, 2, 4, 3, 5)),
  (81364960252264482, 11, (0, 1, 2, 4, 3, 5)),
  (81365028954963987, 4, (0, 1, 2, 4, 3, 5)),
  (85568461910056977, 6, (5, 4, 2, 0, 3, 1)),
  (85568462177439777, 6, (4, 5, 2, 0, 3, 1)),
  (85568462444822577, 5, (0, 2, 1, 3, 4, 5)),
  (85569561420632082, 4, (4, 5, 2, 0, 3, 1)),
  (85569561688014882, 3, (4, 5, 2, 0, 3, 1)),
  (85570660931207187, 2, (0, 1, 2, 4, 3, 5)),
  (144414465692012547, 2, (0, 1, 5, 4, 2, 3)),
  (148620097668255747, 2, (0, 1, 4, 5, 2, 3)),
  (148636586316140547, 0, (0, 1, 4, 5, 2, 3)),
  (148917854884860177, 13, (2, 0, 1, 3, 5, 4)),
  (148917854900588577, 14, (0, 2, 1, 5, 3, 4)),
  (148917855136514577, 14, (2, 0, 1, 5, 3, 4)),
  (148917855152242977, 13, (0, 2, 1, 3, 5, 4)),
  (148917855167971377, 6, (0, 2, 1, 4, 5, 3)),
  (148917923603288082, 13, (1, 0, 2, 3, 4, 5)),
  (148917923854942482, 13, (0, 1, 2, 3, 4, 5)),
  (148917923870670882, 11, (0, 1, 2, 3, 4, 5)),
  (148917992573370387, 6, (0, 1, 2, 4, 3, 5)),
  (148918954395435282, 12, (0, 1, 2, 3, 4, 5)),
  (148918954411163682, 9, (0, 1, 2, 3, 4, 5)),
  (153123624549613587, 3, (0, 1, 2, 4, 3, 5))]

private def allSplitList : List (ℕ × List (Fin 6 × Fin 6)) :=
  splits3BlkList 11520 (k1 := .M) (k2 := .M) (k3 := .Bt) (e12 := 0) (e13 := 2) (e23 := 2)
    rfl rfl rfl
  ++ splits3BlkList 7680 (k1 := .M) (k2 := .Bt) (k3 := .Bt) (e12 := 1) (e13 := 1) (e23 := 3)
    rfl rfl rfl
  ++ splits3BlkList 8640 (k1 := .M) (k2 := .Bt) (k3 := .Ct) (e12 := 0) (e13 := 2) (e23 := 4)
    rfl rfl rfl
  ++ splits3BlkList 1152 (k1 := .M) (k2 := .Ct) (k3 := .Ct) (e12 := 1) (e13 := 1) (e23 := 5)
    rfl rfl rfl
  ++ splits3BlkList 8064 (k1 := .Bt) (k2 := .Bt) (k3 := .Ct) (e12 := 1) (e13 := 3) (e23 := 3)
    rfl rfl rfl
  ++ splits3BlkList 4032 (k1 := .Bt) (k2 := .Ct) (k3 := .Ct) (e12 := 2) (e13 := 2) (e23 := 4)
    rfl rfl rfl
  ++ splits3BlkList 768 (k1 := .Ct) (k2 := .Ct) (k3 := .Ct) (e12 := 3) (e13 := 3) (e23 := 3)
    rfl rfl rfl
  ++ splitsHalfUList 5760 (k1 := .M) (k2 := .M) (r1 := 2) (r2 := 2)
    (w12 := 0) (w1T := 0) (wT2 := 0) 2 rfl rfl
  ++ splitsHalfUList 8640 (k1 := .Bt) (k2 := .Bt) (r1 := 1) (r2 := 1)
    (w12 := 0) (w1T := 3) (wT2 := 3) 0 rfl rfl
  ++ splitsHalfUList 17280 (k1 := .Bt) (k2 := .Bt) (r1 := 1) (r2 := 1)
    (w12 := 2) (w1T := 1) (wT2 := 1) 2 rfl rfl
  ++ splitsHalfUList 11520 (k1 := .Bt) (k2 := .Ct) (r1 := 1) (r2 := 2)
    (w12 := 1) (w1T := 2) (wT2 := 3) 0 rfl rfl
  ++ splitsHalfUList 12960 (k1 := .Bt) (k2 := .Bt) (r1 := 2) (r2 := 2)
    (w12 := 0) (w1T := 2) (wT2 := 2) 0 rfl rfl
  ++ splitsHalfUList 1152 (k1 := .Bt) (k2 := .Ct) (r1 := 2) (r2 := 3)
    (w12 := 2) (w1T := 0) (wT2 := 1) 1 rfl rfl
  ++ splitsHalfUList 2592 (k1 := .Ct) (k2 := .Ct) (r1 := 2) (r2 := 2)
    (w12 := 2) (w1T := 2) (wT2 := 2) 0 rfl rfl
  ++ splitsHalfUList 4608 (k1 := .Ct) (k2 := .M) (r1 := 3) (r2 := 1)
    (w12 := 0) (w1T := 3) (wT2 := 1) 0 rfl rfl
  ++ splitsHalfUList 2304 (k1 := .Ct) (k2 := .Ct) (r1 := 3) (r2 := 3)
    (w12 := 3) (w1T := 0) (wT2 := 0) 1 rfl rfl

private lemma checkAllSplits_ok :
    checkWeightedList (buildKeyTree 9 oracleEntries) allSplitList {} = some connTargetCounts := by
  decide +kernel

/-- **Exact 16-term 4-clique symmetrized sixth-cumulant bound on `V₄(ℝᵈ)`**.

For any unit-variance fourth Wiener chaos polynomial `F : MvPolynomial (Fin d) ℝ`
(`hF : Chaos4 F`, `hunit : gaussE d (F ^ 2) = 1`), with
`M = √(a₁/32)`, `Bt = √(a₂/216)`, `Ct = √(a₃/320)`, `B = √((a₁ + 2 a₂ - a₃)/144)`,
`Mh = √M`, `Bh = √B` (`Real.sqrt` only, zero `Real.rpow`),
the sixth cumulant satisfies the 15-monomial symmetrized Cauchy–Schwarz bound `kap6_sym_ub`. -/
theorem Chaos4.sixth_cumulant_le_sym {d : ℕ} {F : MvPolynomial (Fin d) ℝ}
    (hF : Chaos4 F) (hunit : gaussE d (F ^ 2) = 1) :
    let M := √(a1Param F / 32)
    let Bt := √(a2Param F / 216)
    let Ct := √(a3Param F / 320)
    let B := √((a1Param F + 2 * a2Param F - a3Param F) / 144)
    let Mh := √M
    let Bh := √B
    gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2 ≤
      34560 * M ^ 2 * Bt + 69120 * M * Bt ^ 2 + 259200 * M * Bt * Ct + 115200 * M * Ct ^ 2
      + 725760 * Bt ^ 2 * Ct + 1209600 * Bt * Ct ^ 2 + 768000 * Ct ^ 3
      + 5760 * (M * Bh) ^ 2 + 233280 * (Bt * Mh) ^ 2 + 345600 * (Bt * Mh) * (Ct * Bh)
      + 116640 * (Bt * Bh) ^ 2 + 34560 * (Bt * Bh) * (Ct * Mh) + 259200 * (Ct * Bh) ^ 2
      + 46080 * (Ct * Mh) * (M * Mh) + 230400 * (Ct * Mh) ^ 2 := by
  dsimp only
  have hkap := kappa6_eq_connTargetCounts hF hunit
  have hchk := checkWeightedList_sound F (buildKeyTree 9 oracleEntries) allSplitList {}
    connTargetCounts checkAllSplits_ok
  rw [Counts19.eval_zero, zero_add] at hchk
  have hid : connTargetCounts.eval F =
      24 ^ 3 * (
        (34560 : ℝ) * val3Blk F .M .M .Bt (e12 := 0) (e13 := 2) (e23 := 2) rfl rfl rfl
        + (69120 : ℝ) * val3Blk F .M .Bt .Bt (e12 := 1) (e13 := 1) (e23 := 3) rfl rfl rfl
        + (259200 : ℝ) * val3Blk F .M .Bt .Ct (e12 := 0) (e13 := 2) (e23 := 4) rfl rfl rfl
        + (115200 : ℝ) * val3Blk F .M .Ct .Ct (e12 := 1) (e13 := 1) (e23 := 5) rfl rfl rfl
        + (725760 : ℝ) * val3Blk F .Bt .Bt .Ct (e12 := 1) (e13 := 3) (e23 := 3) rfl rfl rfl
        + (1209600 : ℝ) * val3Blk F .Bt .Ct .Ct (e12 := 2) (e13 := 2) (e23 := 4) rfl rfl rfl
        + (768000 : ℝ) * val3Blk F .Ct .Ct .Ct (e12 := 3) (e13 := 3) (e23 := 3) rfl rfl rfl
        + (5760 : ℝ) * valHalfU F .M .M (r1 := 2) (r2 := 2)
            (w12 := 0) (w1T := 0) (wT2 := 0) (wTT := 2) rfl rfl rfl rfl
        + (77760 : ℝ) * valHalfU F .Bt .Bt (r1 := 1) (r2 := 1)
            (w12 := 0) (w1T := 3) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl
        + (155520 : ℝ) * valHalfU F .Bt .Bt (r1 := 1) (r2 := 1)
            (w12 := 2) (w1T := 1) (wT2 := 1) (wTT := 2) rfl rfl rfl rfl
        + (345600 : ℝ) * valHalfU F .Bt .Ct (r1 := 1) (r2 := 2)
            (w12 := 1) (w1T := 2) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl
        + (116640 : ℝ) * valHalfU F .Bt .Bt (r1 := 2) (r2 := 2)
            (w12 := 0) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl
        + (34560 : ℝ) * valHalfU F .Bt .Ct (r1 := 2) (r2 := 3)
            (w12 := 2) (w1T := 0) (wT2 := 1) (wTT := 1) rfl rfl rfl rfl
        + (259200 : ℝ) * valHalfU F .Ct .Ct (r1 := 2) (r2 := 2)
            (w12 := 2) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl
        + (46080 : ℝ) * valHalfU F .Ct .M (r1 := 3) (r2 := 1)
            (w12 := 0) (w1T := 3) (wT2 := 1) (wTT := 0) rfl rfl rfl rfl
        + (230400 : ℝ) * valHalfU F .Ct .Ct (r1 := 3) (r2 := 3)
            (w12 := 3) (w1T := 0) (wT2 := 0) (wTT := 1) rfl rfl rfl rfl) := by
    rw [← hchk]
    unfold allSplitList
    simp only [List.map_append, List.sum_append]
    rw [← val3Blk_eq_splitsList F 34560 11520 .M .M .Bt rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 69120 7680 .M .Bt .Bt rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 259200 8640 .M .Bt .Ct rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 115200 1152 .M .Ct .Ct rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 725760 8064 .Bt .Bt .Ct rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 1209600 4032 .Bt .Ct .Ct rfl rfl rfl (by decide),
      ← val3Blk_eq_splitsList F 768000 768 .Ct .Ct .Ct rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 5760 5760 .M .M (r1 := 2) (r2 := 2)
        (w12 := 0) (w1T := 0) (wT2 := 0) (wTT := 2) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 77760 8640 .Bt .Bt (r1 := 1) (r2 := 1)
        (w12 := 0) (w1T := 3) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 155520 17280 .Bt .Bt (r1 := 1) (r2 := 1)
        (w12 := 2) (w1T := 1) (wT2 := 1) (wTT := 2) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 345600 11520 .Bt .Ct (r1 := 1) (r2 := 2)
        (w12 := 1) (w1T := 2) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 116640 12960 .Bt .Bt (r1 := 2) (r2 := 2)
        (w12 := 0) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 34560 1152 .Bt .Ct (r1 := 2) (r2 := 3)
        (w12 := 2) (w1T := 0) (wT2 := 1) (wTT := 1) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 259200 2592 .Ct .Ct (r1 := 2) (r2 := 2)
        (w12 := 2) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 46080 4608 .Ct .M (r1 := 3) (r2 := 1)
        (w12 := 0) (w1T := 3) (wT2 := 1) (wTT := 0) rfl rfl rfl rfl (by decide),
      ← valHalfU_eq_splitsList F 230400 2304 .Ct .Ct (r1 := 3) (r2 := 3)
        (w12 := 3) (w1T := 0) (wT2 := 0) (wTT := 1) rfl rfl rfl rfl (by decide)]
    norm_num; ring
  have b1 := val3Blk_le hF .M .M .Bt (e12 := 0) (e13 := 2) (e23 := 2) rfl rfl rfl
  have b2 := val3Blk_le hF .M .Bt .Bt (e12 := 1) (e13 := 1) (e23 := 3) rfl rfl rfl
  have b3 := val3Blk_le hF .M .Bt .Ct (e12 := 0) (e13 := 2) (e23 := 4) rfl rfl rfl
  have b4 := val3Blk_le hF .M .Ct .Ct (e12 := 1) (e13 := 1) (e23 := 5) rfl rfl rfl
  have b5 := val3Blk_le hF .Bt .Bt .Ct (e12 := 1) (e13 := 3) (e23 := 3) rfl rfl rfl
  have b6 := val3Blk_le hF .Bt .Ct .Ct (e12 := 2) (e13 := 2) (e23 := 4) rfl rfl rfl
  have b7 := val3Blk_le hF .Ct .Ct .Ct (e12 := 3) (e13 := 3) (e23 := 3) rfl rfl rfl
  have b8 := valHalfU_le hF .M .M (r1 := 2) (r2 := 2) (w12 := 0) (w1T := 0) (wT2 := 0) (wTT := 2)
    (Or.inr (Or.inl rfl)) (Or.inr (Or.inl rfl)) rfl rfl rfl rfl
  have b9 := valHalfU_le hF .Bt .Bt (r1 := 1) (r2 := 1) (w12 := 0) (w1T := 3) (wT2 := 3) (wTT := 0)
    (Or.inl rfl) (Or.inl rfl) rfl rfl rfl rfl
  have b10 := valHalfU_le hF .Bt .Bt (r1 := 1) (r2 := 1) (w12 := 2) (w1T := 1) (wT2 := 1) (wTT := 2)
    (Or.inl rfl) (Or.inl rfl) rfl rfl rfl rfl
  have b11 := valHalfU_le hF .Bt .Ct (r1 := 1) (r2 := 2) (w12 := 1) (w1T := 2) (wT2 := 3) (wTT := 0)
    (Or.inl rfl) (Or.inr (Or.inl rfl)) rfl rfl rfl rfl
  have b12 := valHalfU_le hF .Bt .Bt (r1 := 2) (r2 := 2) (w12 := 0) (w1T := 2) (wT2 := 2) (wTT := 0)
    (Or.inr (Or.inl rfl)) (Or.inr (Or.inl rfl)) rfl rfl rfl rfl
  have b13 := valHalfU_le hF .Bt .Ct (r1 := 2) (r2 := 3) (w12 := 2) (w1T := 0) (wT2 := 1) (wTT := 1)
    (Or.inr (Or.inl rfl)) (Or.inr (Or.inr rfl)) rfl rfl rfl rfl
  have b14 := valHalfU_le hF .Ct .Ct (r1 := 2) (r2 := 2) (w12 := 2) (w1T := 2) (wT2 := 2) (wTT := 0)
    (Or.inr (Or.inl rfl)) (Or.inr (Or.inl rfl)) rfl rfl rfl rfl
  have b15 := valHalfU_le hF .Ct .M (r1 := 3) (r2 := 1) (w12 := 0) (w1T := 3) (wT2 := 1) (wTT := 0)
    (Or.inr (Or.inr rfl)) (Or.inl rfl) rfl rfl rfl rfl
  have b16 := valHalfU_le hF .Ct .Ct (r1 := 3) (r2 := 3) (w12 := 3) (w1T := 0) (wT2 := 0) (wTT := 1)
    (Or.inr (Or.inr rfl)) (Or.inr (Or.inr rfl)) rfl rfl rfl rfl
  simp only [symBlkNorm] at b1 b2 b3 b4 b5 b6 b7
  simp only [symBlkNorm, opFactor_one, opFactor_two] at b8 b9 b10 b11
  simp only [symBlkNorm, opFactor_one, opFactor_two, opFactor_three] at b12 b13 b14 b15 b16
  have h1 : gaussE d (F ^ 6) - 15 - 15 * sParam F - 10 * (gaussE d (F ^ 3)) ^ 2 =
      (34560 : ℝ) * val3Blk F .M .M .Bt (e12 := 0) (e13 := 2) (e23 := 2) rfl rfl rfl
      + (69120 : ℝ) * val3Blk F .M .Bt .Bt (e12 := 1) (e13 := 1) (e23 := 3) rfl rfl rfl
      + (259200 : ℝ) * val3Blk F .M .Bt .Ct (e12 := 0) (e13 := 2) (e23 := 4) rfl rfl rfl
      + (115200 : ℝ) * val3Blk F .M .Ct .Ct (e12 := 1) (e13 := 1) (e23 := 5) rfl rfl rfl
      + (725760 : ℝ) * val3Blk F .Bt .Bt .Ct (e12 := 1) (e13 := 3) (e23 := 3) rfl rfl rfl
      + (1209600 : ℝ) * val3Blk F .Bt .Ct .Ct (e12 := 2) (e13 := 2) (e23 := 4) rfl rfl rfl
      + (768000 : ℝ) * val3Blk F .Ct .Ct .Ct (e12 := 3) (e13 := 3) (e23 := 3) rfl rfl rfl
      + (5760 : ℝ) * valHalfU F .M .M (r1 := 2) (r2 := 2)
          (w12 := 0) (w1T := 0) (wT2 := 0) (wTT := 2) rfl rfl rfl rfl
      + (77760 : ℝ) * valHalfU F .Bt .Bt (r1 := 1) (r2 := 1)
          (w12 := 0) (w1T := 3) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl
      + (155520 : ℝ) * valHalfU F .Bt .Bt (r1 := 1) (r2 := 1)
          (w12 := 2) (w1T := 1) (wT2 := 1) (wTT := 2) rfl rfl rfl rfl
      + (345600 : ℝ) * valHalfU F .Bt .Ct (r1 := 1) (r2 := 2)
          (w12 := 1) (w1T := 2) (wT2 := 3) (wTT := 0) rfl rfl rfl rfl
      + (116640 : ℝ) * valHalfU F .Bt .Bt (r1 := 2) (r2 := 2)
          (w12 := 0) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl
      + (34560 : ℝ) * valHalfU F .Bt .Ct (r1 := 2) (r2 := 3)
          (w12 := 2) (w1T := 0) (wT2 := 1) (wTT := 1) rfl rfl rfl rfl
      + (259200 : ℝ) * valHalfU F .Ct .Ct (r1 := 2) (r2 := 2)
          (w12 := 2) (w1T := 2) (wT2 := 2) (wTT := 0) rfl rfl rfl rfl
      + (46080 : ℝ) * valHalfU F .Ct .M (r1 := 3) (r2 := 1)
          (w12 := 0) (w1T := 3) (wT2 := 1) (wTT := 0) rfl rfl rfl rfl
      + (230400 : ℝ) * valHalfU F .Ct .Ct (r1 := 3) (r2 := 3)
          (w12 := 3) (w1T := 0) (wT2 := 0) (wTT := 1) rfl rfl rfl rfl := by
    linarith [hkap, hid]
  rw [h1]
  have hsum :
      (34560 : ℝ) * (√(a1Param F / 32) * √(a1Param F / 32) * √(a2Param F / 216))
      + 69120 * (√(a1Param F / 32) * √(a2Param F / 216) * √(a2Param F / 216))
      + 259200 * (√(a1Param F / 32) * √(a2Param F / 216) * √(a3Param F / 320))
      + 115200 * (√(a1Param F / 32) * √(a3Param F / 320) * √(a3Param F / 320))
      + 725760 * (√(a2Param F / 216) * √(a2Param F / 216) * √(a3Param F / 320))
      + 1209600 * (√(a2Param F / 216) * √(a3Param F / 320) * √(a3Param F / 320))
      + 768000 * (√(a3Param F / 320) * √(a3Param F / 320) * √(a3Param F / 320))
      + 5760 * ((√(a1Param F / 32) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
        * (√(a1Param F / 32) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))))
      + 77760 * ((√(a2Param F / 216) * √(√(a1Param F / 32)))
        * (√(a2Param F / 216) * √(√(a1Param F / 32))))
      + 155520 * ((√(a2Param F / 216) * √(√(a1Param F / 32)))
        * (√(a2Param F / 216) * √(√(a1Param F / 32))))
      + 345600 * ((√(a2Param F / 216) * √(√(a1Param F / 32)))
        * (√(a3Param F / 320) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))))
      + 116640 * ((√(a2Param F / 216) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
        * (√(a2Param F / 216) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))))
      + 34560 * ((√(a2Param F / 216) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
        * (√(a3Param F / 320) * √(√(a1Param F / 32))))
      + 259200 * ((√(a3Param F / 320) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
        * (√(a3Param F / 320) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))))
      + 46080 * ((√(a3Param F / 320) * √(√(a1Param F / 32)))
        * (√(a1Param F / 32) * √(√(a1Param F / 32))))
      + 230400 * ((√(a3Param F / 320) * √(√(a1Param F / 32)))
        * (√(a3Param F / 320) * √(√(a1Param F / 32))))
      = 34560 * (√(a1Param F / 32)) ^ 2 * √(a2Param F / 216)
        + 69120 * √(a1Param F / 32) * (√(a2Param F / 216)) ^ 2
        + 259200 * √(a1Param F / 32) * √(a2Param F / 216) * √(a3Param F / 320)
        + 115200 * √(a1Param F / 32) * (√(a3Param F / 320)) ^ 2
        + 725760 * (√(a2Param F / 216)) ^ 2 * √(a3Param F / 320)
        + 1209600 * √(a2Param F / 216) * (√(a3Param F / 320)) ^ 2
        + 768000 * (√(a3Param F / 320)) ^ 3
        + 5760 * (√(a1Param F / 32) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
        + 233280 * (√(a2Param F / 216) * √(√(a1Param F / 32))) ^ 2
        + 345600 * (√(a2Param F / 216) * √(√(a1Param F / 32)))
            * (√(a3Param F / 320) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
        + 116640 * (√(a2Param F / 216) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
        + 34560 * (√(a2Param F / 216) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144)))
            * (√(a3Param F / 320) * √(√(a1Param F / 32)))
        + 259200 * (√(a3Param F / 320) * √(√((a1Param F + 2 * a2Param F - a3Param F) / 144))) ^ 2
        + 46080 * (√(a3Param F / 320) * √(√(a1Param F / 32)))
            * (√(a1Param F / 32) * √(√(a1Param F / 32)))
        + 230400 * (√(a3Param F / 320) * √(√(a1Param F / 32))) ^ 2 := by
    ring
  linarith

end main_theorem

end

end Grothe.Chaos.Fourth
