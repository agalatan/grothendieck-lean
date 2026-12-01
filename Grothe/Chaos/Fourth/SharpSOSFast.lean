import Grothe.Chaos.Fourth.SharpSOSCheck

/-!
# Fast depth-0 Bernstein evaluator for `SharpSOSCell` kernel certificates

`SharpSOSCheck` stays untouched while `SharpSOSSound` compiles against it. This lightweight wrapper
replaces repeated `lcmChoose` / `Nat.choose` kernel reductions inside `checkDiagDomSeg` and
`checkDiagDomTail` with closed-form integer linear combinations at degree `6` (and tail degrees
`0, 1, 2, 3, 4, 6`), cutting `decide +kernel` time per `CellXXX.lean` by more than an order of
magnitude while proving `checkSharpSOSCell c = true` via `checkSharpSOSCell_of_fast`.
-/

namespace Grothe.Chaos.Fourth

/-! ### Closed-form degree-`6` segment and degree-`{0,1,2,3,4,6}` ray Bernstein checks -/

def bernUnit6List (p : List Int) : List Int :=
  let p0 := p.getD 0 0; let p1 := p.getD 1 0; let p2 := p.getD 2 0
  let p3 := p.getD 3 0; let p4 := p.getD 4 0; let p5 := p.getD 5 0
  let p6 := p.getD 6 0
  let c0 := 60 * p0
  [c0,
   c0 + 10 * p1,
   c0 + 20 * p1 + 4 * p2,
   c0 + 30 * p1 + 12 * p2 + 3 * p3,
   c0 + 40 * p1 + 24 * p2 + 12 * p3 + 4 * p4,
   c0 + 50 * p1 + 40 * p2 + 30 * p3 + 20 * p4 + 10 * p5,
   c0 + 60 * (p1 + p2 + p3 + p4 + p5 + p6)]

def unitSegStrictOK6Fast (p : List Int) : Bool :=
  pTrimOK 6 p && (bernUnit6List p).all (fun x ↦ decide (0 < x))

def bernRayFastList (d : ℕ) (p : List Int) : List Int :=
  match d with
  | 0 => [p.getD 0 0]
  | 1 => [p.getD 0 0, p.getD 1 0]
  | 2 => [2 * p.getD 0 0, p.getD 1 0, 2 * p.getD 2 0]
  | 3 => [3 * p.getD 0 0, p.getD 1 0, p.getD 2 0, 3 * p.getD 3 0]
  | 4 => [12 * p.getD 0 0, 3 * p.getD 1 0, 2 * p.getD 2 0, 3 * p.getD 3 0, 12 * p.getD 4 0]
  | 6 => [60 * p.getD 0 0, 10 * p.getD 1 0, 4 * p.getD 2 0, 3 * p.getD 3 0,
          4 * p.getD 4 0, 10 * p.getD 5 0, 60 * p.getD 6 0]
  | _ => []

def unitRayStrictOKFast (d : ℕ) (p : List Int) : Bool :=
  match d with
  | 0 | 1 | 2 | 3 | 4 | 6 =>
    pTrimOK d p && (bernRayFastList d p).all (fun x ↦ decide (0 < x))
  | _ => false

private lemma toBernUnit_six_eq (p : List Int) : toBernUnit p 6 = bernUnit6List p := by
  have hlcm : lcmChoose 6 = 60 := by decide
  have hr7 : List.range 7 = [0, 1, 2, 3, 4, 5, 6] := by decide
  have hr1 : List.range 1 = [0] := by decide
  have hr2 : List.range 2 = [0, 1] := by decide
  have hr3 : List.range 3 = [0, 1, 2] := by decide
  have hr4 : List.range 4 = [0, 1, 2, 3] := by decide
  have hr5 : List.range 5 = [0, 1, 2, 3, 4] := by decide
  have hr6 : List.range 6 = [0, 1, 2, 3, 4, 5] := by decide
  unfold toBernUnit bernUnit6List
  rw [hlcm, hr7]
  simp only [List.map, hr1, hr2, hr3, hr4, hr5, hr6, hr7, List.foldl]
  have c00 : ((0 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c10 : ((1 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c11 : ((1 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 10 := by decide
  have c20 : ((2 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c21 : ((2 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 20 := by decide
  have c22 : ((2 : ℕ).choose 2 * (60 / (6 : ℕ).choose 2) : ℕ) = 4 := by decide
  have c30 : ((3 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c31 : ((3 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 30 := by decide
  have c32 : ((3 : ℕ).choose 2 * (60 / (6 : ℕ).choose 2) : ℕ) = 12 := by decide
  have c33 : ((3 : ℕ).choose 3 * (60 / (6 : ℕ).choose 3) : ℕ) = 3 := by decide
  have c40 : ((4 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c41 : ((4 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 40 := by decide
  have c42 : ((4 : ℕ).choose 2 * (60 / (6 : ℕ).choose 2) : ℕ) = 24 := by decide
  have c43 : ((4 : ℕ).choose 3 * (60 / (6 : ℕ).choose 3) : ℕ) = 12 := by decide
  have c44 : ((4 : ℕ).choose 4 * (60 / (6 : ℕ).choose 4) : ℕ) = 4 := by decide
  have c50 : ((5 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c51 : ((5 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 50 := by decide
  have c52 : ((5 : ℕ).choose 2 * (60 / (6 : ℕ).choose 2) : ℕ) = 40 := by decide
  have c53 : ((5 : ℕ).choose 3 * (60 / (6 : ℕ).choose 3) : ℕ) = 30 := by decide
  have c54 : ((5 : ℕ).choose 4 * (60 / (6 : ℕ).choose 4) : ℕ) = 20 := by decide
  have c55 : ((5 : ℕ).choose 5 * (60 / (6 : ℕ).choose 5) : ℕ) = 10 := by decide
  have c60 : ((6 : ℕ).choose 0 * (60 / (6 : ℕ).choose 0) : ℕ) = 60 := by decide
  have c61 : ((6 : ℕ).choose 1 * (60 / (6 : ℕ).choose 1) : ℕ) = 60 := by decide
  have c62 : ((6 : ℕ).choose 2 * (60 / (6 : ℕ).choose 2) : ℕ) = 60 := by decide
  have c63 : ((6 : ℕ).choose 3 * (60 / (6 : ℕ).choose 3) : ℕ) = 60 := by decide
  have c64 : ((6 : ℕ).choose 4 * (60 / (6 : ℕ).choose 4) : ℕ) = 60 := by decide
  have c65 : ((6 : ℕ).choose 5 * (60 / (6 : ℕ).choose 5) : ℕ) = 60 := by decide
  have c66 : ((6 : ℕ).choose 6 * (60 / (6 : ℕ).choose 6) : ℕ) = 60 := by decide
  rw [c00, c10, c11, c20, c21, c22, c30, c31, c32, c33,
      c40, c41, c42, c43, c44, c50, c51, c52, c53, c54, c55,
      c60, c61, c62, c63, c64, c65, c66]
  simp only [List.cons.injEq, and_true]
  refine ⟨by omega, by omega, by omega, by omega, by omega, by omega, by omega⟩

private lemma bernAutoStrictOK_six_of_all {b : List Int} (hne : b ≠ [])
    (hall : b.all (fun x ↦ decide (0 < x)) = true) :
    bernAutoStrictOK 6 b = true := by
  unfold bernAutoStrictOK
  have hne' : (!b.isEmpty) = true := by
    cases b with
    | nil => exact False.elim (hne rfl)
    | cons _ _ => rfl
  simp [hne', hall]

lemma unitSegStrictOK_of_fast6 {p : List Int} (h : unitSegStrictOK6Fast p = true) :
    unitSegStrictOK 6 p = true := by
  unfold unitSegStrictOK6Fast at h
  rw [Bool.and_eq_true] at h
  unfold unitSegStrictOK
  rw [toBernUnit_six_eq, Bool.and_eq_true]
  refine ⟨h.1, bernAutoStrictOK_six_of_all ?_ h.2⟩
  unfold bernUnit6List
  simp

private lemma toBernRayUnit_eq_fast (d : ℕ) (p : List Int)
    (hd : d = 0 ∨ d = 1 ∨ d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 6) :
    toBernRayUnit p d = bernRayFastList d p := by
  rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
  · have hl : lcmChoose 0 = 1 := by decide
    have hr : List.range 1 = [0] := by decide
    have c0 : (1 / (0 : ℕ).choose 0 : ℕ) = 1 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, List.cons.injEq, and_true]
    omega
  · have hl : lcmChoose 1 = 1 := by decide
    have hr : List.range 2 = [0, 1] := by decide
    have c0 : (1 / (1 : ℕ).choose 0 : ℕ) = 1 := by decide
    have c1 : (1 / (1 : ℕ).choose 1 : ℕ) = 1 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, c1, List.cons.injEq, and_true]
    exact ⟨by omega, by omega⟩
  · have hl : lcmChoose 2 = 2 := by decide
    have hr : List.range 3 = [0, 1, 2] := by decide
    have c0 : (2 / (2 : ℕ).choose 0 : ℕ) = 2 := by decide
    have c1 : (2 / (2 : ℕ).choose 1 : ℕ) = 1 := by decide
    have c2 : (2 / (2 : ℕ).choose 2 : ℕ) = 2 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, c1, c2, List.cons.injEq, and_true]
    exact ⟨by omega, by omega, by omega⟩
  · have hl : lcmChoose 3 = 3 := by decide
    have hr : List.range 4 = [0, 1, 2, 3] := by decide
    have c0 : (3 / (3 : ℕ).choose 0 : ℕ) = 3 := by decide
    have c1 : (3 / (3 : ℕ).choose 1 : ℕ) = 1 := by decide
    have c2 : (3 / (3 : ℕ).choose 2 : ℕ) = 1 := by decide
    have c3 : (3 / (3 : ℕ).choose 3 : ℕ) = 3 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, c1, c2, c3, List.cons.injEq, and_true]
    exact ⟨by omega, by omega, by omega, by omega⟩
  · have hl : lcmChoose 4 = 12 := by decide
    have hr : List.range 5 = [0, 1, 2, 3, 4] := by decide
    have c0 : (12 / (4 : ℕ).choose 0 : ℕ) = 12 := by decide
    have c1 : (12 / (4 : ℕ).choose 1 : ℕ) = 3 := by decide
    have c2 : (12 / (4 : ℕ).choose 2 : ℕ) = 2 := by decide
    have c3 : (12 / (4 : ℕ).choose 3 : ℕ) = 3 := by decide
    have c4 : (12 / (4 : ℕ).choose 4 : ℕ) = 12 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, c1, c2, c3, c4, List.cons.injEq, and_true]
    exact ⟨by omega, by omega, by omega, by omega, by omega⟩
  · have hl : lcmChoose 6 = 60 := by decide
    have hr : List.range 7 = [0, 1, 2, 3, 4, 5, 6] := by decide
    have c0 : (60 / (6 : ℕ).choose 0 : ℕ) = 60 := by decide
    have c1 : (60 / (6 : ℕ).choose 1 : ℕ) = 10 := by decide
    have c2 : (60 / (6 : ℕ).choose 2 : ℕ) = 4 := by decide
    have c3 : (60 / (6 : ℕ).choose 3 : ℕ) = 3 := by decide
    have c4 : (60 / (6 : ℕ).choose 4 : ℕ) = 4 := by decide
    have c5 : (60 / (6 : ℕ).choose 5 : ℕ) = 10 := by decide
    have c6 : (60 / (6 : ℕ).choose 6 : ℕ) = 60 := by decide
    unfold toBernRayUnit bernRayFastList; rw [hl, hr]
    simp only [List.map, c0, c1, c2, c3, c4, c5, c6, List.cons.injEq, and_true]
    exact ⟨by omega, by omega, by omega, by omega, by omega, by omega, by omega⟩

lemma unitRayStrictOK_of_fast {d : ℕ} {p : List Int} (h : unitRayStrictOKFast d p = true) :
    unitRayStrictOK d p = true := by
  have hd : d = 0 ∨ d = 1 ∨ d = 2 ∨ d = 3 ∨ d = 4 ∨ d = 6 := by
    match d with
    | 0 => exact Or.inl rfl
    | 1 => exact Or.inr (Or.inl rfl)
    | 2 => exact Or.inr (Or.inr (Or.inl rfl))
    | 3 => exact Or.inr (Or.inr (Or.inr (Or.inl rfl)))
    | 4 => exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl rfl))))
    | 6 => exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr rfl))))
    | 5 => simp [unitRayStrictOKFast] at h
    | n + 7 => simp [unitRayStrictOKFast] at h
  have hfast : (pTrimOK d p && (bernRayFastList d p).all (fun x ↦ decide (0 < x))) = true := by
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl <;> exact h
  rw [Bool.and_eq_true] at hfast
  unfold unitRayStrictOK
  rw [toBernRayUnit_eq_fast d p hd, Bool.and_eq_true]
  refine ⟨hfast.1, bernAutoStrictOK_six_of_all ?_ hfast.2⟩
  rcases hd with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [bernRayFastList]

/-! ### Fast diagonal dominance, segment, tail, and master cell checkers -/

def checkDiagDomSegFast {N : ℕ} (R : PMatN N) (rBar : List Int) : Bool :=
  decide (rBar.length == N * (N - 1) / 2) &&
  rBar.all (fun b ↦ decide (0 ≤ b)) &&
  (List.finRange N).all (fun i ↦
    let rowSum : Int := (List.finRange N).foldl (fun acc j ↦
      if i == j then acc else acc + rBar.getD (upperPairIdx i.1 j.1) 0) 0
    unitSegStrictOK6Fast (pSub (getPMN R i i) [rowSum]) &&
    (List.finRange N).all fun j ↦
      if i.1 < j.1 then
        let bij := rBar.getD (upperPairIdx i.1 j.1) 0
        let rij := getPMN R i j
        unitSegStrictOK6Fast (pSub [bij] rij) && unitSegStrictOK6Fast (pAdd [bij] rij)
      else true)

lemma checkDiagDomSeg_of_fast {N : ℕ} {R : PMatN N} {rBar : List Int}
    (h : checkDiagDomSegFast R rBar = true) :
    checkDiagDomSeg R rBar = true := by
  unfold checkDiagDomSegFast at h
  unfold checkDiagDomSeg
  simp only [Bool.and_eq_true, List.all_eq_true] at h ⊢
  refine ⟨h.1, fun i hi ↦ ?_⟩
  have hi' := h.2 i hi
  refine ⟨unitSegStrictOK_of_fast6 hi'.1, fun j hj ↦ ?_⟩
  have hj' := hi'.2 j hj
  by_cases hij : i.1 < j.1
  · simp only [hij, ↓reduceIte, Bool.and_eq_true] at hj' ⊢
    exact ⟨unitSegStrictOK_of_fast6 hj'.1, unitSegStrictOK_of_fast6 hj'.2⟩
  · simp [hij]

def checkDiagDomTailFast (R : PMatN 10) (rBar : List Int) : Bool :=
  decide (rBar.length == 45) &&
  rBar.all (fun b ↦ decide (0 ≤ b)) &&
  (List.finRange 10).all (fun i ↦
    let di2 := 2 * tailDeg10 i
    let rowSum : Int := (List.finRange 10).foldl (fun acc j ↦
      if i == j then acc else acc + rBar.getD (upperPairIdx i.1 j.1) 0) 0
    unitRayStrictOKFast di2 (pSub (getPMN R i i) (pScale rowSum (onePlusYPow di2))) &&
    (List.finRange 10).all fun j ↦
      if i.1 < j.1 then
        let dij := tailDeg10 i + tailDeg10 j
        let bij := rBar.getD (upperPairIdx i.1 j.1) 0
        let cap := pScale bij (onePlusYPow dij)
        let rij := getPMN R i j
        unitRayStrictOKFast dij (pSub cap rij) && unitRayStrictOKFast dij (pAdd cap rij)
      else true)

lemma checkDiagDomTail_of_fast {R : PMatN 10} {rBar : List Int}
    (h : checkDiagDomTailFast R rBar = true) :
    checkDiagDomTail R rBar = true := by
  unfold checkDiagDomTailFast at h
  unfold checkDiagDomTail
  simp only [Bool.and_eq_true, List.all_eq_true] at h ⊢
  refine ⟨h.1, fun i hi ↦ ?_⟩
  have hi' := h.2 i hi
  refine ⟨unitRayStrictOK_of_fast hi'.1, fun j hj ↦ ?_⟩
  have hj' := hi'.2 j hj
  by_cases hij : i.1 < j.1
  · simp only [hij, ↓reduceIte, Bool.and_eq_true] at hj' ⊢
    exact ⟨unitRayStrictOK_of_fast hj'.1, unitRayStrictOK_of_fast hj'.2⟩
  · simp [hij]

def checkSharpSegFastOK (c : SharpSOSCell) (g0 : List Int)
    (gk hk : Vector (List Int) 3) (g8 h9 : Vector (List Int) 6)
    (m : ℕ) : Bool :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let uNext := c.knots.getD (m + 1) 0
  let dm := uNext - um
  let sgn : Int := if m < c.k0Idx then -1 else 1
  let rD : List Int := [um, dm]
  let seg := c.segs.getD m ⟨[], [], [], [], [], []⟩
  let p00 := c.phi0.getD m 0; let p01 := c.phi0.getD (m + 1) 0
  let b02 := c.phi0B2.getD m 0; let b03 := c.phi0B3.getD m 0; let b04 := c.phi0B4.getD m 0
  let phi0W := pBubbleW p00 p01 b02 b03 b04
  let g0W := g0PolyW (g0.getD m 0) dm p00 p01 b02 b03 b04
  let phikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let gkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.phik.getD j.1 []; let b2 := c.phikB2.getD j.1 []; let b3 := c.phikB3.getD j.1 []
    cubPrimW ((gk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let psikW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let hkW : Vector (List Int) 3 := Vector.ofFn fun j ↦
    let v := c.psik.getD j.1 []; let b2 := c.psikB2.getD j.1 []; let b3 := c.psikB3.getD j.1 []
    cubPrimW ((hk.get j).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0)
      (b2.getD m 0) (b3.getD m 0)
  let phi8W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0
  let g8W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    cubPrimW ((g8.get q).getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0
  let h9W : Vector (List Int) 6 := Vector.ofFn fun q ↦
    let v := c.phi8.getD q.1 []; let b2 := c.phi8B2.getD q.1 []
    h9PolyW ((h9.get q).getD m 0) ((g8.get q).getD m 0) dm
      (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)
  let xiw1W := pLinW (c.xiw1.getD m 0) (c.xiw1.getD (m + 1) 0)
  let xiw2W := pLinW (c.xiw2.getD m 0) (c.xiw2.getD (m + 1) 0)
  let xiw0W := pLinW (c.xiw0.getD m 0) (c.xiw0.getD (m + 1) 0)
  let lB1W := pLinW (c.lB1.getD m 0) (c.lB1.getD (m + 1) 0)
  let lB2SumW := pAdd (pLinW (c.lB2a.getD m 0) (c.lB2a.getD (m + 1) 0))
                      (pLinW (c.lB2b.getD m 0) (c.lB2b.getD (m + 1) 0))
  let lB3W := pLinW (c.lB3.getD m 0) (c.lB3.getD (m + 1) 0)
  let lBOn0 := pAdd (pScale 3 lB1W) (pAdd (pScale 2 lB2SumW) lB3W)
  let lBOn1 := pAdd (pScale 3 lB1W) lB2SumW
  let lBOn2 := lB1W
  let t0Wm := c.t0Poly.getD m []
  let scH9 := mq / (12 * D2)
  let scGk := mq / (24 * D)
  let A := zeroPMatN 4
  let A := addUpperRawPMN A 0 0 (pScale mq t0Wm)
  let A := addUpperRawPMN A 0 1
    (pSub (pScale hMQ (pSub lBOn0 (psikW.get 0))) (pScale scGk (gkW.get 0)))
  let A := addUpperRawPMN A 0 2
    (pSub (pScale hMQ (pSub lBOn1 (psikW.get 1))) (pScale scGk (gkW.get 1)))
  let A := addUpperRawPMN A 0 3
    (pSub (pScale hMQ (pSub lBOn2 (psikW.get 2))) (pScale scGk (gkW.get 2)))
  let A := addUpperRawPMN A 1 1
    (pAdd [mq * c.mw.getD 0 0] (pAdd (pScale (2 * scH9) (h9W.get 0)) (pScale mq xiw1W)))
  let A := addUpperRawPMN A 2 2 (pAdd [mq * c.mw.getD 2 0] (pScale (2 * scH9) (h9W.get 1)))
  let A := addUpperRawPMN A 3 3 (pAdd [mq * c.mw.getD 5 0] (pScale (2 * scH9) (h9W.get 2)))
  let A := addUpperRawPMN A 1 2 (pAdd [mq * c.mw.getD 1 0] (pScale scH9 (h9W.get 3)))
  let A := addUpperRawPMN A 1 3 (pAdd [mq * c.mw.getD 3 0] (pScale scH9 (h9W.get 4)))
  let A := addUpperRawPMN A 2 3 (pAdd [mq * c.mw.getD 4 0] (pScale scH9 (h9W.get 5)))
  let A := addLinProd4PMN le_rfl A (uVec4 1) (uVec4 1) xiw2W hMQ
  let A := addLinProd4PMN le_rfl A (uVec4 0) (uVec4 0) xiw0W hMQ
  let RA := subGramRows (subGramRows A [1] decodeRowA0 seg.rowsA0) [0, 1, -1] decodeRowA1 seg.rowsA1
  let okA := checkDiagDomSegFast RA seg.rBarA
  let h4_10 : 4 ≤ 10 := by decide
  let Q := buildGlobalBase10 c rD sgn
  let Q := addUpperRawPMN Q 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rD g0W)) (pScale (4 * mq) phi0W))
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (uVec4 0) phi0W (-4 * hMQ)
  let Q := (List.finRange 3).foldl (fun acc k ↦
    let pk := phikW.get k
    let brk := pAdd (pSub (pScale (mq / (6 * D2)) (pMul rD (gkW.get k)))
                          (pScale (2 * mq) pk))
                    (pScale (((k.1 + 1 : ℕ) : Int) * (mq / (12 * D))) (hkW.get k))
    let acc1 := addUpperRawPMN acc 0 ⟨k.1 + 1, by omega⟩ brk
    let jVec : Vector Int 4 := Vector.ofFn fun u ↦ if u.1 == k.1 + 1 then 1 else 0
    addLinProd4PMN h4_10 acc1 (uVec4 0) jVec pk (-4 * hMQ)) Q
  let Q := (List.finRange 6).foldl (fun acc q ↦
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let q0cm := (c.q0cW.getD q.1 []).getD m []
    let p8 := phi8W.get q
    let eig := quadEig6 q
    let p89 := pSub (pSub (pScale (mq / (3 * D2)) (pMul rD (g8W.get q)))
                          (pScale (4 * mq) p8))
                    (pScale (eig * scH9) (h9W.get q))
    let p89Half := pSub (pSub (pScale (mq / (6 * D2)) (pMul rD (g8W.get q)))
                              (pScale (2 * mq) p8))
                        (pScale ((eig / 2) * scH9) (h9W.get q))
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ q0cm)
    let acc2 := addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
    let acc3 := addSymEntryPMN acc2 aIdx bIdx p89 p89Half
    let acc4 := addUpperRawPMN acc3 1 cCol (pScale (-6 * mq) p8)
    let acc5 := addUpperRawPMN acc4 2 cCol (pScale (-6 * mq) p8)
    addUpperRawPMN acc5 3 cCol (pScale (-2 * mq) p8)) Q
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2) xiw1W
    (-4 * ((mq / sharpOmScale) / 2) * c.omegaOp)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2) xiw2W (-8 * hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1) xiw0W (-12 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0) t0Wm (-4 * hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 1)
    (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 0)
    (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1)
    (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 0)
    (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q e0Vec4 (tauVec4 2)
    (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) (-hMQ)
  let Q := (List.finRange 3).foldl (fun acc k ↦
    let stkm := c.stk.getD k.1 []
    let acc1 := addLinProd4PMN h4_10 acc e0Vec4 (tauVec4 k)
      (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-hMQ)
    (List.finRange 3).foldl (fun acc2 bSq ↦
      let stArr := (c.stjSq.getD k.1 []).getD bSq.1 []
      let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
      let acc3 := addUpperRawPMN acc2 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        (pScale (-mq) pSt)
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc4 := addUpperRawPMN acc3 1 cSq (pScale (-uk.get 1 * hMQ) pSt)
      let acc5 := addUpperRawPMN acc4 2 cSq (pScale (-uk.get 2 * hMQ) pSt)
      addUpperRawPMN acc5 3 cSq (pScale (-uk.get 3 * hMQ) pSt)) acc1) Q
  let sij0 := c.stij.getD 0 []; let sij1 := c.stij.getD 1 []; let sij2 := c.stij.getD 2 []
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 1)
    (pLinW (sij0.getD m 0) (sij0.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 0) (tauVec4 2)
    (pLinW (sij1.getD m 0) (sij1.getD (m + 1) 0)) (-hMQ)
  let Q := addLinProd4PMN h4_10 Q (tauVec4 1) (tauVec4 2)
    (pLinW (sij2.getD m 0) (sij2.getD (m + 1) 0)) (-hMQ)
  let RQ := subGramRows (subGramRows Q [1] decodeRowQ0 seg.rowsQ0) [0, 1, -1] decodeRowQ1 seg.rowsQ1
  okA && checkDiagDomSegFast RQ seg.rBarQ

lemma checkSharpSegOK_of_fast {c : SharpSOSCell} {g0 : List Int}
    {gk hk : Vector (List Int) 3} {g8 h9 : Vector (List Int) 6} {m : ℕ}
    (h : checkSharpSegFastOK c g0 gk hk g8 h9 m = true) :
    checkSharpSegOK c g0 gk hk g8 h9 m = true := by
  unfold checkSharpSegFastOK at h
  unfold checkSharpSegOK
  dsimp only at h ⊢
  rw [Bool.and_eq_true] at h ⊢
  exact ⟨checkDiagDomSeg_of_fast h.1, checkDiagDomSeg_of_fast h.2⟩

def checkSharpTailFastOK (c : SharpSOSCell) (g0End : Int) (isRight : Bool) : Bool :=
  let D : Int := c.knotDen
  let D2 : Int := D * D
  let mq := sharpMQ D
  let hMQ := mq / 2
  let K := c.knots.length - 1
  let kEnd := if isRight then K else 0
  let sSide := if isRight then 1 else 0
  let sgn : Int := if isRight then 1 else -1
  let hD : Int := if isRight then 4 * D else -4 * D
  let uEnd := c.knots.getD kEnd 0
  let rDY : List Int := [uEnd, hD]
  let rDY2 := pMul rDY rDY
  let qTails := if isRight then c.q0cTailR else c.q0cTailL
  let tCert := if isRight then c.tailR else c.tailL
  let h4_10 : 4 ≤ 10 := by decide
  let T := buildGlobalBase10 c rDY sgn
  let T := (List.finRange 6).foldl (fun acc q ↦
    let (ai, bi, cCol) := quadPairs6.getD q.1 (0, 0, 4)
    let qy := qTails.getD q.1 []
    let aIdx : Fin 10 := ⟨ai.1 + 1, by omega⟩
    let bIdx : Fin 10 := ⟨bi.1 + 1, by omega⟩
    let acc1 := addUpperRawPMN acc 0 cCol (pScale hMQ qy)
    addSymEntryPMN acc1 aIdx bIdx (pScale (-mq) qy) (pScale (-hMQ) qy)) T
  let phi0End := c.phi0.getD kEnd 0
  let g0TailY : List Int := [g0End, 240 * D * sgn * phi0End]
  let T := addUpperRawPMN T 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rDY g0TailY)) [4 * mq * phi0End])
  let T := addLinProd4PMN h4_10 T e0Vec4 (uVec4 0) [phi0End] (-4 * hMQ)
  let x2SubSq := pSub rDY2 [uEnd * uEnd]
  let tk0 := c.tailTk0.getD sSide []
  let tk2 := c.tailTk2.getD sSide []
  let tij := c.tailTij.getD sSide []
  let tjSq := c.tailTjSq.getD sSide []
  let T := (List.finRange 3).foldl (fun acc k ↦
    let acc1 := addLinProd4PMN h4_10 acc e0Vec4 (tauVec4 k) [tk0.getD k.1 0] (-hMQ)
    let acc2 := addLinProd4PMN h4_10 acc1 e0Vec4 (tauVec4 k)
      (pScale (tk2.getD k.1 0) x2SubSq) (-(mq / (2 * D2)))
    (List.finRange 3).foldl (fun acc3 bSq ↦
      let stVal := (tjSq.getD k.1 []).getD bSq.1 0
      let acc4 := addUpperRawPMN acc3 ⟨bSq.1 + 1, by omega⟩ ⟨bSq.1 + 1, by omega⟩
        [-mq * stVal]
      let uk := uVec4 k
      let cSq : Fin 10 := ⟨4 + bSq.1, by omega⟩
      let acc5 := addUpperRawPMN acc4 1 cSq [-uk.get 1 * hMQ * stVal]
      let acc6 := addUpperRawPMN acc5 2 cSq [-uk.get 2 * hMQ * stVal]
      addUpperRawPMN acc6 3 cSq [-uk.get 3 * hMQ * stVal]) acc2) T
  let T := addLinProd4PMN h4_10 T (tauVec4 0) (tauVec4 1) [tij.getD 0 0] (-hMQ)
  let T := addLinProd4PMN h4_10 T (tauVec4 0) (tauVec4 2) [tij.getD 1 0] (-hMQ)
  let T := addLinProd4PMN h4_10 T (tauVec4 1) (tauVec4 2) [tij.getD 2 0] (-hMQ)
  let RT := subGramRows (subGramRows T [1] decodeRowT0 tCert.rowsT0) [0, 1] decodeRowT1 tCert.rowsT1
  checkDiagDomTailFast RT tCert.rBarT

lemma checkSharpTailOK_of_fast {c : SharpSOSCell} {g0End : Int} {isRight : Bool}
    (h : checkSharpTailFastOK c g0End isRight = true) :
    checkSharpTailOK c g0End isRight = true := by
  unfold checkSharpTailFastOK at h
  unfold checkSharpTailOK
  exact checkDiagDomTail_of_fast h

def checkSharpSOSCellFast (c : SharpSOSCell) : Bool :=
  let K := c.knots.length - 1
  let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
  let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
  let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
  let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
  checkSharpShapeAndConesOK c gk hk g8 h9 &&
  (List.range K).all (fun m ↦ checkSharpSegFastOK c g0 gk hk g8 h9 m) &&
  checkSharpTailFastOK c (g0.getD 0 0) false &&
  checkSharpTailFastOK c (g0.getD K 0) true &&
  checkCellFarkasOK c

theorem checkSharpSOSCell_of_fast (c : SharpSOSCell) (h : checkSharpSOSCellFast c = true) :
    checkSharpSOSCell c = true := by
  unfold checkSharpSOSCellFast at h
  unfold checkSharpSOSCell
  dsimp only at h ⊢
  simp only [Bool.and_eq_true, List.all_eq_true] at h ⊢
  refine ⟨⟨⟨⟨h.1.1.1.1, fun m hm ↦ checkSharpSegOK_of_fast (h.1.1.1.2 m hm)⟩,
    checkSharpTailOK_of_fast h.1.1.2⟩,
    checkSharpTailOK_of_fast h.1.2⟩,
    h.2⟩

def checkSharpSegRangeFastOK (c : SharpSOSCell) (lo cnt : ℕ) : Bool :=
  let K := c.knots.length - 1
  let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
  let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
  let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
  let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
  (List.range cnt).all fun d ↦ checkSharpSegFastOK c g0 gk hk g8 h9 (lo + d)

def checkSharpNonSegsFastOK (c : SharpSOSCell) : Bool :=
  let K := c.knots.length - 1
  let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  let gk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.phik.getD j.1 []) (c.phikB2.getD j.1 []) K
  let hk : Vector (List Int) 3 := Vector.ofFn fun j ↦
    buildCubPrimKnots c.knots (c.psik.getD j.1 []) (c.psikB2.getD j.1 []) K
  let g8 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildCubPrimKnots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) K
  let h9 : Vector (List Int) 6 := Vector.ofFn fun q ↦
    buildH9Knots c.knots (c.phi8.getD q.1 []) (c.phi8B2.getD q.1 []) (g8.get q) K
  checkSharpShapeAndConesOK c gk hk g8 h9 &&
  checkSharpTailFastOK c (g0.getD 0 0) false &&
  checkSharpTailFastOK c (g0.getD K 0) true &&
  checkCellFarkasOK c

theorem checkSharpSOSCell_of_batches54 (c : SharpSOSCell)
    (hlen : c.knots.length = 55)
    (h0 : checkSharpSegRangeFastOK c 0 9 = true)
    (h1 : checkSharpSegRangeFastOK c 9 9 = true)
    (h2 : checkSharpSegRangeFastOK c 18 9 = true)
    (h3 : checkSharpSegRangeFastOK c 27 9 = true)
    (h4 : checkSharpSegRangeFastOK c 36 9 = true)
    (h5 : checkSharpSegRangeFastOK c 45 9 = true)
    (hrest : checkSharpNonSegsFastOK c = true) :
    checkSharpSOSCell c = true := by
  suffices hfast : checkSharpSOSCellFast c = true from checkSharpSOSCell_of_fast c hfast
  unfold checkSharpSegRangeFastOK at h0 h1 h2 h3 h4 h5
  unfold checkSharpNonSegsFastOK at hrest
  unfold checkSharpSOSCellFast
  dsimp only at h0 h1 h2 h3 h4 h5 hrest ⊢
  simp only [Bool.and_eq_true, List.all_eq_true, List.mem_range] at h0 h1 h2 h3 h4 h5 hrest ⊢
  refine ⟨⟨⟨⟨hrest.1.1.1, fun m hm ↦ ?_⟩, hrest.1.1.2⟩, hrest.1.2⟩, hrest.2⟩
  have hm54 : m < 54 := by omega
  by_cases b0 : m < 9
  · simpa using h0 m b0
  · by_cases b1 : m < 18
    · have hd : m - 9 < 9 := by omega
      have heq : 9 + (m - 9) = m := by omega
      simpa [heq] using h1 (m - 9) hd
    · by_cases b2 : m < 27
      · have hd : m - 18 < 9 := by omega
        have heq : 18 + (m - 18) = m := by omega
        simpa [heq] using h2 (m - 18) hd
      · by_cases b3 : m < 36
        · have hd : m - 27 < 9 := by omega
          have heq : 27 + (m - 27) = m := by omega
          simpa [heq] using h3 (m - 27) hd
        · by_cases b4 : m < 45
          · have hd : m - 36 < 9 := by omega
            have heq : 36 + (m - 36) = m := by omega
            simpa [heq] using h4 (m - 36) hd
          · have hd : m - 45 < 9 := by omega
            have heq : 45 + (m - 45) = m := by omega
            simpa [heq] using h5 (m - 45) hd

theorem checkSharpSOSCell_of_batches18x3 (c : SharpSOSCell)
    (hlen : c.knots.length = 55)
    (h0 : checkSharpSegRangeFastOK c 0 3 = true)
    (h1 : checkSharpSegRangeFastOK c 3 3 = true)
    (h2 : checkSharpSegRangeFastOK c 6 3 = true)
    (h3 : checkSharpSegRangeFastOK c 9 3 = true)
    (h4 : checkSharpSegRangeFastOK c 12 3 = true)
    (h5 : checkSharpSegRangeFastOK c 15 3 = true)
    (h6 : checkSharpSegRangeFastOK c 18 3 = true)
    (h7 : checkSharpSegRangeFastOK c 21 3 = true)
    (h8 : checkSharpSegRangeFastOK c 24 3 = true)
    (h9 : checkSharpSegRangeFastOK c 27 3 = true)
    (h10 : checkSharpSegRangeFastOK c 30 3 = true)
    (h11 : checkSharpSegRangeFastOK c 33 3 = true)
    (h12 : checkSharpSegRangeFastOK c 36 3 = true)
    (h13 : checkSharpSegRangeFastOK c 39 3 = true)
    (h14 : checkSharpSegRangeFastOK c 42 3 = true)
    (h15 : checkSharpSegRangeFastOK c 45 3 = true)
    (h16 : checkSharpSegRangeFastOK c 48 3 = true)
    (h17 : checkSharpSegRangeFastOK c 51 3 = true)
    (hrest : checkSharpNonSegsFastOK c = true) :
    checkSharpSOSCell c = true := by
  have hb9 (lo : ℕ)
      (ha : checkSharpSegRangeFastOK c lo 3 = true)
      (hb : checkSharpSegRangeFastOK c (lo + 3) 3 = true)
      (hc : checkSharpSegRangeFastOK c (lo + 6) 3 = true) :
      checkSharpSegRangeFastOK c lo 9 = true := by
    unfold checkSharpSegRangeFastOK at ha hb hc ⊢
    dsimp only at ha hb hc ⊢
    simp only [List.all_eq_true, List.mem_range] at ha hb hc ⊢
    intro d hd
    by_cases d3 : d < 3
    · exact ha d d3
    · by_cases d6 : d < 6
      · have hsub : d - 3 < 3 := by omega
        have heq : lo + 3 + (d - 3) = lo + d := by omega
        simpa [heq] using hb (d - 3) hsub
      · have hsub : d - 6 < 3 := by omega
        have heq : lo + 6 + (d - 6) = lo + d := by omega
        simpa [heq] using hc (d - 6) hsub
  exact checkSharpSOSCell_of_batches54 c hlen
    (hb9 0 h0 h1 h2) (hb9 9 h3 h4 h5) (hb9 18 h6 h7 h8)
    (hb9 27 h9 h10 h11) (hb9 36 h12 h13 h14) (hb9 45 h15 h16 h17) hrest

end Grothe.Chaos.Fourth
