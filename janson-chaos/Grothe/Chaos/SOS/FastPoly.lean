import Grothe.Chaos.SOS.Poly

/-!
# Pure-GMP canonical signed integer (`CInt`) polynomial & Bernstein accelerator

Lean 4's kernel reduces `Nat.add`, `Nat.sub`, `Nat.mul`, `Nat.ble`, and `Nat.beq` natively via
GMP, whereas `Int.subNatNat` unfolds typeclass subtraction (`HSub.hSub`) and `Nat.succ` pattern
matches. This zero-analysis module implements canonical signed `Nat` arithmetic (`CInt`),
polynomial operations (`cpAdd`, `cpSub`, `cpScale`, `cpMul`), staged `4 × 4` minors (`cpMinors4`),
and Bernstein segment/ray checkers (`cpCheckBernCols`, `cpCheckBernRayNat`) purely over `Nat`
kernel primitives (`~3.3×` faster in `decide +kernel`), together with exact coefficientwise
equivalence proofs bridging directly back to `Grothe.Chaos.SOS.Poly`.
-/

namespace Grothe.Chaos.SOS

/-! ### Section 1: Canonical signed GMP integer `CInt` -/

/-- Canonical signed integer backed directly by GMP `Nat` primitives. -/
inductive CInt where
  | zero
  | pos (n : Nat)
  | neg (n : Nat)
  deriving DecidableEq, Repr

/-- Interpretation of `CInt` as `Int`. -/
def cintToInt : CInt → Int
  | .zero => Int.ofNat 0
  | .pos n => Int.ofNat n
  | .neg n => Int.neg (Int.ofNat n)

/-- Normalize a nonnegative `Nat` into `CInt` using kernel primitive `Nat.beq`. -/
def cintPosNat (n : Nat) : CInt :=
  match Nat.beq n 0 with
  | true => .zero
  | false => .pos n

/-- Normalize a negated `Nat` into `CInt` using kernel primitive `Nat.beq`. -/
def cintNegNat (n : Nat) : CInt :=
  match Nat.beq n 0 with
  | true => .zero
  | false => .neg n

/-- Exact `a - b` on `Nat` into `CInt` using only `Nat.ble` and `Nat.sub`. -/
def cintSubNat (a b : Nat) : CInt :=
  match Nat.ble b a with
  | true => cintPosNat (Nat.sub a b)
  | false => cintNegNat (Nat.sub b a)

/-- Convert `Int` into `CInt`. -/
def cintOfInt : Int → CInt
  | .ofNat n => cintPosNat n
  | .negSucc n => cintNegNat (Nat.add n 1)

/-- Pure-GMP addition on `CInt`. -/
def cintAdd : CInt → CInt → CInt
  | .zero, b => b
  | a, .zero => a
  | .pos a, .pos b => cintPosNat (Nat.add a b)
  | .neg a, .neg b => cintNegNat (Nat.add a b)
  | .pos a, .neg b => cintSubNat a b
  | .neg a, .pos b => cintSubNat b a

/-- Pure-GMP negation on `CInt`. -/
def cintNeg : CInt → CInt
  | .zero => .zero
  | .pos a => .neg a
  | .neg a => .pos a

/-- Pure-GMP subtraction on `CInt`. -/
def cintSub (a b : CInt) : CInt := cintAdd a (cintNeg b)

/-- Pure-GMP single-multiplication product on `CInt`. -/
def cintMul : CInt → CInt → CInt
  | .zero, _ => .zero
  | _, .zero => .zero
  | .pos a, .pos b => cintPosNat (Nat.mul a b)
  | .neg a, .neg b => cintPosNat (Nat.mul a b)
  | .pos a, .neg b => cintNegNat (Nat.mul a b)
  | .neg a, .pos b => cintNegNat (Nat.mul a b)

/-- Pure-GMP multiplication of `CInt` by `Nat`. -/
def cintMulNat (a : CInt) (w : Nat) : CInt :=
  match Nat.beq w 0 with
  | true => .zero
  | false =>
    match a with
    | .zero => .zero
    | .pos n => cintPosNat (Nat.mul n w)
    | .neg n => cintNegNat (Nat.mul n w)

/-- Unconditional positivity test matching `intPos (cintToInt a)`. -/
def cintIsPos : CInt → Bool
  | .pos n => Nat.ble 1 n
  | _ => false

/-- Unconditional zero test matching `intIsZero (cintToInt a)`. -/
def cintIsZero : CInt → Bool
  | .zero => true
  | .pos n => Nat.beq n 0
  | .neg n => Nat.beq n 0

/-! ### Section 2: `CInt` homomorphism lemmas -/

lemma cintToInt_cintPosNat (n : Nat) : cintToInt (cintPosNat n) = Int.ofNat n := by
  unfold cintPosNat
  cases h : Nat.beq n 0 with
  | true =>
    have hn : n = 0 := Nat.eq_of_beq_eq_true h
    subst hn; rfl
  | false => rfl

lemma cintToInt_cintNegNat (n : Nat) : cintToInt (cintNegNat n) = Int.neg (Int.ofNat n) := by
  unfold cintNegNat
  cases h : Nat.beq n 0 with
  | true =>
    have hn : n = 0 := Nat.eq_of_beq_eq_true h
    subst hn; rfl
  | false => rfl

lemma cintToInt_cintSubNat (a b : Nat) :
    cintToInt (cintSubNat a b) = Int.sub (Int.ofNat a) (Int.ofNat b) := by
  unfold cintSubNat
  cases h : Nat.ble b a with
  | true =>
    have hle : b ≤ a := Nat.le_of_ble_eq_true h
    rw [cintToInt_cintPosNat]
    change ((a - b : Nat) : Int) = (a : Int) - (b : Int)
    omega
  | false =>
    have hlt : a < b := Nat.lt_of_not_le (fun hle ↦ by rw [Nat.ble_eq_true_of_le hle] at h; cases h)
    rw [cintToInt_cintNegNat]
    change -((b - a : Nat) : Int) = (a : Int) - (b : Int)
    omega

lemma cintToInt_cintOfInt (x : Int) : cintToInt (cintOfInt x) = x := by
  cases x with
  | ofNat n => exact cintToInt_cintPosNat n
  | negSucc n =>
    simp only [cintOfInt, cintToInt_cintNegNat]
    change -((n + 1 : Nat) : Int) = Int.negSucc n
    omega

lemma cintToInt_cintNeg (a : CInt) : cintToInt (cintNeg a) = Int.neg (cintToInt a) := by
  cases a with
  | zero => rfl
  | pos n => rfl
  | neg n =>
    simp only [cintNeg, cintToInt]
    change (n : Int) = -(-(n : Int))
    omega

lemma cintToInt_cintAdd (a b : CInt) :
    cintToInt (cintAdd a b) = Int.add (cintToInt a) (cintToInt b) := by
  cases a with
  | zero =>
    cases b <;> simp [cintAdd, cintToInt]
  | pos m =>
    cases b with
    | zero => simp [cintAdd, cintToInt]
    | pos n => rw [cintAdd, cintToInt_cintPosNat]; rfl
    | neg n =>
      rw [cintAdd, cintToInt_cintSubNat]
      change (m : Int) - (n : Int) = (m : Int) + -(n : Int)
      omega
  | neg m =>
    cases b with
    | zero => simp [cintAdd, cintToInt]
    | pos n =>
      rw [cintAdd, cintToInt_cintSubNat]
      change (n : Int) - (m : Int) = -(m : Int) + (n : Int)
      omega
    | neg n =>
      rw [cintAdd, cintToInt_cintNegNat]
      change -((m + n : Nat) : Int) = -(m : Int) + -(n : Int)
      omega

lemma cintToInt_cintSub (a b : CInt) :
    cintToInt (cintSub a b) = Int.sub (cintToInt a) (cintToInt b) := by
  rw [cintSub, cintToInt_cintAdd, cintToInt_cintNeg]
  change cintToInt a + -cintToInt b = cintToInt a - cintToInt b
  omega

lemma cintToInt_cintMul (a b : CInt) :
    cintToInt (cintMul a b) = Int.mul (cintToInt a) (cintToInt b) := by
  cases a with
  | zero => simp [cintMul, cintToInt]
  | pos m =>
    cases b with
    | zero => simp [cintMul, cintToInt]
    | pos n => rw [cintMul, cintToInt_cintPosNat]; rfl
    | neg n =>
      rw [cintMul, cintToInt_cintNegNat]; simp only [cintToInt]
      change -(↑(m * n) : Int) = (m : Int) * -(n : Int)
      simp [Int.mul_neg]
  | neg m =>
    cases b with
    | zero => simp [cintMul, cintToInt]
    | pos n =>
      rw [cintMul, cintToInt_cintNegNat]; simp only [cintToInt]
      change -(↑(m * n) : Int) = -(m : Int) * (n : Int)
      simp [Int.neg_mul]
    | neg n =>
      rw [cintMul, cintToInt_cintPosNat]; simp only [cintToInt]
      change (↑(m * n) : Int) = -(m : Int) * -(n : Int)
      simp [Int.neg_mul_neg]

lemma cintToInt_cintMulNat (a : CInt) (w : Nat) :
    cintToInt (cintMulNat a w) = Int.mul (cintToInt a) (Int.ofNat w) := by
  unfold cintMulNat
  cases hw : Nat.beq w 0 with
  | true =>
    have h0 : w = 0 := Nat.eq_of_beq_eq_true hw
    subst h0
    simp [cintToInt]
  | false =>
    cases a with
    | zero => simp [cintToInt]
    | pos n => rw [cintToInt_cintPosNat]; rfl
    | neg n =>
      rw [cintToInt_cintNegNat]; simp only [cintToInt]
      change -(↑(n * w) : Int) = -(n : Int) * (w : Int)
      simp [Int.neg_mul]

lemma cintIsPos_eq (a : CInt) : cintIsPos a = intPos (cintToInt a) := by
  cases a with
  | zero => rfl
  | pos n =>
    cases n with
    | zero => rfl
    | succ k => rfl
  | neg n =>
    cases n with
    | zero => rfl
    | succ k => rfl

lemma cintIsZero_eq (a : CInt) : cintIsZero a = intIsZero (cintToInt a) := by
  cases a with
  | zero => rfl
  | pos n =>
    cases n with
    | zero => rfl
    | succ k => rfl
  | neg n =>
    cases n with
    | zero => rfl
    | succ k => rfl

/-! ### Section 3: Pure-GMP `List CInt` polynomials, `cpMinors4`, and Bernstein checkers -/

def cpOfListInt : List Int → List CInt
  | [] => []
  | x :: xs =>
    match cintOfInt x, cpOfListInt xs with
    | c, rest => c :: rest

def cpToInt (p : List CInt) : List Int := p.map cintToInt

def cpAdd : List CInt → List CInt → List CInt
  | [], q => q
  | p, [] => p
  | a :: p, b :: q =>
    match cintAdd a b, cpAdd p q with
    | s, rest => s :: rest

def cpNeg : List CInt → List CInt
  | [] => []
  | a :: p =>
    match cintNeg a, cpNeg p with
    | s, rest => s :: rest

def cpSub : List CInt → List CInt → List CInt
  | [], q => cpNeg q
  | p, [] => p
  | a :: p, b :: q =>
    match cintSub a b, cpSub p q with
    | s, rest => s :: rest

def cpScale : CInt → List CInt → List CInt
  | .zero, _ => []
  | _, [] => []
  | c, a :: p =>
    match cintMul c a, cpScale c p with
    | s, rest => s :: rest

def cpMul : List CInt → List CInt → List CInt
  | [], _ => []
  | .zero :: p, q => .zero :: cpMul p q
  | a :: p, q =>
    match cpScale a q, cpMul p q with
    | aq, pq => cpAdd aq (.zero :: pq)

def cpAllZero : List CInt → Bool
  | [] => true
  | a :: p => if cintIsZero a then cpAllZero p else false

def cpAllPos : List CInt → Bool
  | [] => true
  | a :: p => if cintIsPos a then cpAllPos p else false

def cpAddScaledCol (c : CInt) : List CInt → List Nat → List CInt
  | a :: acc, w :: ws =>
    match w with
    | 0 => a :: cpAddScaledCol c acc ws
    | _ =>
      match cintAdd a (cintMulNat c w), cpAddScaledCol c acc ws with
      | v, rest => v :: rest
  | acc, _ => acc

def cpToBernColsAux : List CInt → List (List Nat) → List CInt → Option (List CInt)
  | [], _, acc => some acc
  | p, [], acc => if cpAllZero p then some acc else none
  | c :: p, col :: cols, acc =>
    if cintIsZero c then cpToBernColsAux p cols acc
    else
      match cpAddScaledCol c acc col with
      | acc1 => cpToBernColsAux p cols acc1

def cpToBernCols (p : List CInt) (cols : List (List Nat)) : Option (List CInt) :=
  cpToBernColsAux p cols (List.replicate cols.length .zero)

def cpToBernRayNat : List CInt → List Nat → Option (List CInt)
  | [], [] => some []
  | [], _ :: ws =>
    match cpToBernRayNat [] ws with
    | some rest => some (.zero :: rest)
    | none => none
  | p, [] => if cpAllZero p then some [] else none
  | c :: p, w :: ws =>
    match cintMulNat c w, cpToBernRayNat p ws with
    | v, some rest => some (v :: rest)
    | _, none => none

def natPow2 : Nat → Nat
  | 0 => 1
  | k + 1 => Nat.mul 2 (natPow2 k)

def cpDcStep : List CInt → List CInt
  | x :: y :: rest =>
    match cintAdd x y, cpDcStep (y :: rest) with
    | s, tail => s :: tail
  | _ => []

def cpDcSplitAux : Nat → List CInt → List CInt → List CInt × List CInt
  | 0, cur, rAcc =>
    let x := cur.headD .zero
    ([x], x :: rAcc)
  | k + 1, cur, rAcc =>
    let p2 := natPow2 (k + 1)
    let h := cur.headD .zero
    let l := cur.getLastD .zero
    match cintMulNat h p2, cintMulNat l p2, cpDcStep cur with
    | hp, lp, nxt =>
      match cpDcSplitAux k nxt (lp :: rAcc) with
      | (ls, rs) => (hp :: ls, rs)

def cpDcSplit : List CInt → List CInt × List CInt
  | [] => ([], [])
  | x :: xs => cpDcSplitAux xs.length (x :: xs) []

def cpBernAuto : Nat → List CInt → Bool
  | depth, b =>
    if cpAllPos b then true
    else
      match b with
      | [] => false
      | h :: _ =>
        if !cintIsPos h || !cintIsPos (b.getLastD .zero) then false
        else
          match depth with
          | 0 => false
          | d1 + 1 =>
            match cpDcSplit b with
            | (bl, br) => cpBernAuto d1 bl && cpBernAuto d1 br

def cpCheckBernCols (depth : Nat) (cols : List (List Nat)) (p : List CInt) : Bool :=
  match cpToBernCols p cols with
  | some b => cpBernAuto depth b
  | none => false

def cpCheckBernRayNat (depth : Nat) (wts : List Nat) (p : List CInt) : Bool :=
  match cpToBernRayNat p wts with
  | some b => cpBernAuto depth b
  | none => false

/-- Pure-GMP staged `4 × 4` symmetric trailing minors `(m1, m2, m3, m4)`. -/
def cpMinors4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List CInt) :
    List CInt × List CInt × List CInt × List CInt :=
  match cpSub (cpMul a22 a33) (cpMul a23 a23),
        cpSub (cpMul a12 a33) (cpMul a13 a23),
        cpSub (cpMul a12 a23) (cpMul a13 a22),
        cpSub (cpMul a02 a13) (cpMul a03 a12),
        cpSub (cpMul a02 a23) (cpMul a03 a22),
        cpSub (cpMul a02 a33) (cpMul a03 a23) with
  | p23, p12, p13, q01, q02, q03 =>
    match cpAdd (cpSub (cpMul p23 a11) (cpMul p12 a12)) (cpMul p13 a13),
          cpAdd (cpSub (cpMul p23 a01) (cpMul q03 a12)) (cpMul q02 a13),
          cpAdd (cpSub (cpMul p12 a01) (cpMul q03 a11)) (cpMul q01 a13),
          cpAdd (cpSub (cpMul p13 a01) (cpMul q02 a11)) (cpMul q01 a12) with
    | c0, c1, c2, c3 =>
      match cpSub (cpAdd (cpSub (cpMul c0 a00) (cpMul c1 a01)) (cpMul c2 a02)) (cpMul c3 a03) with
      | m4 => (a33, p23, c0, m4)

/-! ### Section 4: Coefficientwise equivalence `pEquiv` and exact soundness bridges -/

/-- Two `List Int` polynomials agree up to trailing zeros. -/
def pEquiv (p q : List Int) : Prop :=
  ∀ k : Nat, p.getD k 0 = q.getD k 0

lemma pEquiv.refl (p : List Int) : pEquiv p p := fun _ ↦ rfl
lemma pEquiv.symm {p q : List Int} (h : pEquiv p q) : pEquiv q p := fun k ↦ (h k).symm
lemma pEquiv.trans {p q r : List Int} (h1 : pEquiv p q) (h2 : pEquiv q r) : pEquiv p r :=
  fun k ↦ (h1 k).trans (h2 k)

lemma getD_cons_zero (a : Int) (p : List Int) : (a :: p).getD 0 0 = a := rfl
lemma getD_cons_succ (a : Int) (p : List Int) (k : Nat) : (a :: p).getD (k + 1) 0 = p.getD k 0 := rfl
lemma getD_nil_zero (k : Nat) : ([] : List Int).getD k 0 = 0 := by cases k <;> rfl

lemma pEquiv_nil_iff (p : List Int) : pEquiv p [] ↔ allZero p = true := by
  induction p with
  | nil => simp [pEquiv, allZero]
  | cons a p ih =>
    constructor
    · intro h
      have h0 : a = 0 := by simpa [getD_cons_zero, getD_nil_zero] using h 0
      subst h0
      simp only [allZero, intIsZero]
      exact ih.1 fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using h (k + 1)
    · intro h k
      simp only [allZero] at h
      split at h
      · rename_i hz
        have ha : a = 0 := by
          cases a with
          | ofNat n =>
            cases n with
            | zero => rfl
            | succ _ => cases hz
          | negSucc _ => cases hz
        subst ha
        cases k with
        | zero => rfl
        | succ k => exact ih.2 h k
      · cases h

lemma getD_pAdd : ∀ (p q : List Int) (k : Nat),
    (pAdd p q).getD k 0 = Int.add (p.getD k 0) (q.getD k 0)
  | [], q, k => by simp [pAdd]
  | p, [], k => by cases p <;> simp [pAdd]
  | a :: p, b :: q, 0 => rfl
  | a :: p, b :: q, k + 1 => getD_pAdd p q k

lemma getD_pNeg : ∀ (p : List Int) (k : Nat),
    (pNeg p).getD k 0 = Int.neg (p.getD k 0)
  | [], k => by rw [pNeg, getD_nil_zero]; rfl
  | a :: p, 0 => rfl
  | a :: p, k + 1 => getD_pNeg p k

lemma getD_pSub : ∀ (p q : List Int) (k : Nat),
    (pSub p q).getD k 0 = Int.sub (p.getD k 0) (q.getD k 0)
  | [], q, k => by
    rw [pSub, getD_pNeg, getD_nil_zero]
    change -q.getD k 0 = (0 : Int) - q.getD k 0
    omega
  | a :: p, [], k => by
    change (a :: p).getD k 0 = Int.sub ((a :: p).getD k 0) (([] : List Int).getD k 0)
    rw [getD_nil_zero]
    change (a :: p).getD k 0 = (a :: p).getD k 0 - (0 : Int)
    omega
  | a :: p, b :: q, 0 => rfl
  | a :: p, b :: q, k + 1 => getD_pSub p q k

lemma getD_pScale : ∀ (c : Int) (p : List Int) (k : Nat),
    (pScale c p).getD k 0 = Int.mul c (p.getD k 0)
  | c, [], k => by simp [pScale]
  | c, a :: p, 0 => rfl
  | c, a :: p, k + 1 => getD_pScale c p k

lemma pEquiv_pAdd {p₁ p₂ q₁ q₂ : List Int} (hp : pEquiv p₁ p₂) (hq : pEquiv q₁ q₂) :
    pEquiv (pAdd p₁ q₁) (pAdd p₂ q₂) := fun k ↦ by
  rw [getD_pAdd, getD_pAdd, hp k, hq k]

lemma pEquiv_pNeg {p₁ p₂ : List Int} (hp : pEquiv p₁ p₂) :
    pEquiv (pNeg p₁) (pNeg p₂) := fun k ↦ by
  rw [getD_pNeg, getD_pNeg, hp k]

lemma pEquiv_pSub {p₁ p₂ q₁ q₂ : List Int} (hp : pEquiv p₁ p₂) (hq : pEquiv q₁ q₂) :
    pEquiv (pSub p₁ q₁) (pSub p₂ q₂) := fun k ↦ by
  rw [getD_pSub, getD_pSub, hp k, hq k]

lemma pEquiv_pScale (c : Int) {p₁ p₂ : List Int} (hp : pEquiv p₁ p₂) :
    pEquiv (pScale c p₁) (pScale c p₂) := fun k ↦ by
  rw [getD_pScale, getD_pScale, hp k]

lemma pEquiv_pMul_right : ∀ (p : List Int) {q₁ q₂ : List Int}, pEquiv q₁ q₂ →
    pEquiv (pMul p q₁) (pMul p q₂)
  | [], _, _, _ => pEquiv.refl []
  | a :: p, q₁, q₂, hq => by
    have hr := pEquiv_pMul_right p hq
    intro k
    simp only [pMul, getD_pAdd, getD_pScale, hq k]
    cases k with
    | zero => rfl
    | succ k => simp only [getD_cons_succ, hr k]

lemma pEquiv_pMul_nil_left : ∀ (p q : List Int), pEquiv p [] → pEquiv (pMul p q) []
  | [], q, _ => pEquiv.refl []
  | a :: p, q, hp => by
    have ha : a = 0 := by simpa [getD_cons_zero, getD_nil_zero] using hp 0
    subst ha
    have hr := pEquiv_pMul_nil_left p q fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using hp (k + 1)
    intro k
    simp only [pMul, getD_pAdd, getD_pScale, getD_nil_zero]
    cases k with
    | zero =>
      rw [getD_cons_zero]
      change (0 : Int) * q.getD 0 0 + 0 = 0
      omega
    | succ k =>
      have hk := hr k
      rw [getD_nil_zero] at hk
      rw [getD_cons_succ, hk]
      change (0 : Int) * q.getD (k + 1) 0 + 0 = 0
      omega

lemma pEquiv_pMul_left : ∀ (p₁ p₂ q : List Int), pEquiv p₁ p₂ →
    pEquiv (pMul p₁ q) (pMul p₂ q)
  | [], p₂, q, h => (pEquiv_pMul_nil_left p₂ q h.symm).symm
  | a :: p₁, [], q, h => pEquiv_pMul_nil_left (a :: p₁) q h
  | a :: p₁, b :: p₂, q, h => by
    have hab : a = b := by simpa [getD_cons_zero] using h 0
    subst hab
    have hr := pEquiv_pMul_left p₁ p₂ q fun k ↦ by simpa [getD_cons_succ] using h (k + 1)
    intro k
    simp only [pMul, getD_pAdd, getD_pScale]
    cases k with
    | zero => rfl
    | succ k => simp only [getD_cons_succ, hr k]

lemma pEquiv_pMul {p₁ p₂ q₁ q₂ : List Int} (hp : pEquiv p₁ p₂) (hq : pEquiv q₁ q₂) :
    pEquiv (pMul p₁ q₁) (pMul p₂ q₂) :=
  (pEquiv_pMul_left p₁ p₂ q₁ hp).trans (pEquiv_pMul_right p₂ hq)

lemma cpToInt_cpOfListInt : ∀ p : List Int, cpToInt (cpOfListInt p) = p
  | [] => rfl
  | x :: xs => by
    simp only [cpOfListInt, cpToInt, List.map_cons, cintToInt_cintOfInt]
    exact congrArg (x :: ·) (cpToInt_cpOfListInt xs)

lemma cpToInt_cpAdd : ∀ p q : List CInt, cpToInt (cpAdd p q) = pAdd (cpToInt p) (cpToInt q)
  | [], q => rfl
  | a :: p, [] => rfl
  | a :: p, b :: q => by
    simp only [cpAdd, cpToInt, List.map_cons, pAdd, cintToInt_cintAdd]
    exact congrArg _ (cpToInt_cpAdd p q)

lemma cpToInt_cpNeg : ∀ p : List CInt, cpToInt (cpNeg p) = pNeg (cpToInt p)
  | [] => rfl
  | a :: p => by
    simp only [cpNeg, cpToInt, List.map_cons, pNeg, cintToInt_cintNeg]
    exact congrArg _ (cpToInt_cpNeg p)

lemma cpToInt_cpSub : ∀ p q : List CInt, cpToInt (cpSub p q) = pSub (cpToInt p) (cpToInt q)
  | [], q => cpToInt_cpNeg q
  | a :: p, [] => rfl
  | a :: p, b :: q => by
    simp only [cpSub, cpToInt, List.map_cons, pSub, cintToInt_cintSub]
    exact congrArg _ (cpToInt_cpSub p q)

lemma cpToInt_cpScale (c : CInt) (p : List CInt) :
    pEquiv (cpToInt (cpScale c p)) (pScale (cintToInt c) (cpToInt p)) := by
  cases c with
  | zero =>
    intro k
    rw [cpScale, cpToInt, List.map_nil, getD_nil_zero, getD_pScale]
    exact (Int.zero_mul _).symm
  | pos n =>
    induction p with
    | nil => exact pEquiv.refl []
    | cons a p ih =>
      intro k
      cases k with
      | zero => simp [cpScale, cpToInt, pScale, cintToInt_cintMul]
      | succ k => simpa [cpScale, cpToInt, pScale, getD_cons_succ] using ih k
  | neg n =>
    induction p with
    | nil => exact pEquiv.refl []
    | cons a p ih =>
      intro k
      cases k with
      | zero => simp [cpScale, cpToInt, pScale, cintToInt_cintMul]
      | succ k => simpa [cpScale, cpToInt, pScale, getD_cons_succ] using ih k

lemma cpToInt_cpMul : ∀ p q : List CInt,
    pEquiv (cpToInt (cpMul p q)) (pMul (cpToInt p) (cpToInt q))
  | [], _ => pEquiv.refl []
  | .zero :: p, q => by
    have ih := cpToInt_cpMul p q
    intro k
    change (0 :: cpToInt (cpMul p q)).getD k 0 =
      (pAdd (pScale 0 (cpToInt q)) (0 :: pMul (cpToInt p) (cpToInt q))).getD k 0
    rw [getD_pAdd, getD_pScale]
    cases k with
    | zero =>
      rw [getD_cons_zero, getD_cons_zero]
      change (0 : Int) = 0 * (cpToInt q).getD 0 0 + 0
      omega
    | succ k =>
      rw [getD_cons_succ, getD_cons_succ, ih k]
      change (pMul (cpToInt p) (cpToInt q)).getD k 0 =
        0 * (cpToInt q).getD (k + 1) 0 + (pMul (cpToInt p) (cpToInt q)).getD k 0
      omega
  | .pos n :: p, q => by
    have ih := cpToInt_cpMul p q
    have hsc := cpToInt_cpScale (.pos n) q
    intro k
    change (cpToInt (cpAdd (cpScale (.pos n) q) (.zero :: cpMul p q))).getD k 0 =
      (pAdd (pScale (cintToInt (.pos n)) (cpToInt q)) (0 :: pMul (cpToInt p) (cpToInt q))).getD k 0
    rw [cpToInt_cpAdd, getD_pAdd, getD_pAdd, hsc k]
    cases k with
    | zero => rfl
    | succ k =>
      change Int.add _ ((cpToInt (cpMul p q)).getD k 0) =
        Int.add _ ((pMul (cpToInt p) (cpToInt q)).getD k 0)
      rw [ih k]
  | .neg n :: p, q => by
    have ih := cpToInt_cpMul p q
    have hsc := cpToInt_cpScale (.neg n) q
    intro k
    change (cpToInt (cpAdd (cpScale (.neg n) q) (.zero :: cpMul p q))).getD k 0 =
      (pAdd (pScale (cintToInt (.neg n)) (cpToInt q)) (0 :: pMul (cpToInt p) (cpToInt q))).getD k 0
    rw [cpToInt_cpAdd, getD_pAdd, getD_pAdd, hsc k]
    cases k with
    | zero => rfl
    | succ k =>
      change Int.add _ ((cpToInt (cpMul p q)).getD k 0) =
        Int.add _ ((pMul (cpToInt p) (cpToInt q)).getD k 0)
      rw [ih k]

lemma cpAllZero_eq : ∀ p : List CInt, cpAllZero p = allZero (cpToInt p)
  | [] => rfl
  | a :: p => by
    change (if cintIsZero a then cpAllZero p else false) =
      (if intIsZero (cintToInt a) then allZero (cpToInt p) else false)
    rw [cintIsZero_eq, cpAllZero_eq p]

lemma cpAllPos_eq : ∀ p : List CInt, cpAllPos p = allPos (cpToInt p)
  | [] => rfl
  | a :: p => by
    change (if cintIsPos a then cpAllPos p else false) =
      (if intPos (cintToInt a) then allPos (cpToInt p) else false)
    rw [cintIsPos_eq, cpAllPos_eq p]

lemma cpToInt_cpAddScaledCol (c : CInt) : ∀ (acc : List CInt) (col : List Nat),
    cpToInt (cpAddScaledCol c acc col) = addScaledCol (cintToInt c) (cpToInt acc) col
  | [], _ => rfl
  | _ :: _, [] => rfl
  | a :: acc, w :: ws => by
    cases w with
    | zero =>
      simp only [cpAddScaledCol, addScaledCol, cpToInt, List.map_cons]
      exact congrArg _ (cpToInt_cpAddScaledCol c acc ws)
    | succ k =>
      simp only [cpAddScaledCol, addScaledCol, cpToInt, List.map_cons, cintToInt_cintAdd,
        cintToInt_cintMulNat]
      exact congrArg _ (cpToInt_cpAddScaledCol c acc ws)

lemma cpToBernColsAux_eq : ∀ (p : List CInt) (cols : List (List Nat)) (acc : List CInt),
    (cpToBernColsAux p cols acc).map cpToInt = toBernColsAux (cpToInt p) cols (cpToInt acc)
  | [], _, acc => rfl
  | a :: p, [], acc => by
    change (if cpAllZero (a :: p) then some acc else none).map cpToInt =
      if allZero (cpToInt (a :: p)) then some (cpToInt acc) else none
    rw [cpAllZero_eq]
    split <;> rfl
  | c :: p, col :: cols, acc => by
    change (if cintIsZero c then cpToBernColsAux p cols acc
            else cpToBernColsAux p cols (cpAddScaledCol c acc col)).map cpToInt =
      if intIsZero (cintToInt c) then toBernColsAux (cpToInt p) cols (cpToInt acc)
      else toBernColsAux (cpToInt p) cols (addScaledCol (cintToInt c) (cpToInt acc) col)
    rw [cintIsZero_eq]
    split
    · exact cpToBernColsAux_eq p cols acc
    · rw [← cpToInt_cpAddScaledCol]
      exact cpToBernColsAux_eq p cols (cpAddScaledCol c acc col)

lemma cpToInt_replicate_zero (n : Nat) :
    cpToInt (List.replicate n .zero) = List.replicate n (Int.ofNat 0) := by
  induction n with
  | zero => rfl
  | succ k ih => simp only [List.replicate_succ, cpToInt, List.map_cons, cintToInt]; exact congrArg _ ih

lemma cpToBernCols_eq (p : List CInt) (cols : List (List Nat)) :
    (cpToBernCols p cols).map cpToInt = toBernCols (cpToInt p) cols := by
  unfold cpToBernCols toBernCols
  rw [cpToBernColsAux_eq, cpToInt_replicate_zero]

lemma cpToBernRayNat_eq : ∀ (p : List CInt) (wts : List Nat),
    (cpToBernRayNat p wts).map cpToInt = toBernRayNat (cpToInt p) wts
  | [], [] => rfl
  | [], w :: ws => by
    have ih := cpToBernRayNat_eq [] ws
    change (match cpToBernRayNat [] ws with
      | some rest => some (CInt.zero :: rest)
      | none => none).map cpToInt =
      match toBernRayNat (cpToInt []) ws with
      | some rest => some (Int.ofNat 0 :: rest)
      | none => none
    cases h : cpToBernRayNat [] ws with
    | none => rw [h] at ih; dsimp at ih; rw [← ih]; rfl
    | some rest => rw [h] at ih; dsimp at ih; rw [← ih]; rfl
  | a :: p, [] => by
    change (if cpAllZero (a :: p) then some [] else none).map cpToInt =
      if allZero (cpToInt (a :: p)) then some [] else none
    rw [cpAllZero_eq]
    split <;> rfl
  | c :: p, w :: ws => by
    have ih := cpToBernRayNat_eq p ws
    change (match cintMulNat c w, cpToBernRayNat p ws with
      | v, some rest => some (v :: rest)
      | _, none => none).map cpToInt =
      match toBernRayNat (cpToInt p) ws with
      | some rest => some (Int.mul (cintToInt c) (Int.ofNat w) :: rest)
      | none => none
    cases h : cpToBernRayNat p ws with
    | none => rw [h] at ih; dsimp at ih; rw [← ih]; rfl
    | some rest =>
      rw [h] at ih; dsimp at ih; rw [← ih]
      simp only [Option.map_some, cpToInt, List.map_cons, cintToInt_cintMulNat]

lemma natPow2_eq (k : Nat) : Int.ofNat (natPow2 k) = intPow2 k := by
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [natPow2, intPow2, ← ih]
    rfl

lemma cpToInt_headD (cur : List CInt) :
    cintToInt (cur.headD .zero) = (cpToInt cur).headD (Int.ofNat 0) := by
  cases cur <;> rfl

lemma cpToInt_getLastD : ∀ cur : List CInt,
    cintToInt (cur.getLastD .zero) = (cpToInt cur).getLastD (Int.ofNat 0)
  | [] => rfl
  | [_] => rfl
  | _ :: y :: rest => cpToInt_getLastD (y :: rest)

lemma cpToInt_cpDcStep : ∀ cur : List CInt,
    cpToInt (cpDcStep cur) = dcStep (cpToInt cur)
  | [] => rfl
  | [_] => rfl
  | x :: y :: rest => by
    simp only [cpDcStep, dcStep, cpToInt, List.map_cons, cintToInt_cintAdd]
    exact congrArg _ (cpToInt_cpDcStep (y :: rest))

lemma cpDcSplitAux_eq : ∀ (k : Nat) (cur rAcc : List CInt),
    let (ls, rs) := cpDcSplitAux k cur rAcc
    (cpToInt ls, cpToInt rs) = dcSplitAux k (cpToInt cur) (cpToInt rAcc)
  | 0, cur, rAcc => by
    change ([cintToInt (cur.headD .zero)], cintToInt (cur.headD .zero) :: cpToInt rAcc) =
      ([(cpToInt cur).headD (Int.ofNat 0)], (cpToInt cur).headD (Int.ofNat 0) :: cpToInt rAcc)
    rw [cpToInt_headD]
  | k + 1, cur, rAcc => by
    simp only [cpDcSplitAux, dcSplitAux]
    have ih := cpDcSplitAux_eq k (cpDcStep cur)
      (cintMulNat (cur.getLastD .zero) (natPow2 (k + 1)) :: rAcc)
    rw [cpToInt_cpDcStep] at ih
    have hl : cpToInt (cintMulNat (cur.getLastD .zero) (natPow2 (k + 1)) :: rAcc) =
        Int.mul ((cpToInt cur).getLastD (Int.ofNat 0)) (intPow2 (k + 1)) :: cpToInt rAcc := by
      change cintToInt (cintMulNat (cur.getLastD .zero) (natPow2 (k + 1))) :: cpToInt rAcc = _
      rw [cintToInt_cintMulNat, cpToInt_getLastD, natPow2_eq]
    rw [hl] at ih
    cases h : cpDcSplitAux k (cpDcStep cur)
        (cintMulNat (cur.getLastD .zero) (natPow2 (k + 1)) :: rAcc) with
    | mk ls rs =>
      simp only [h] at ih ⊢
      rw [← ih]
      change (cintToInt (cintMulNat (cur.headD .zero) (natPow2 (k + 1))) :: cpToInt ls,
        cpToInt rs) = _
      rw [cintToInt_cintMulNat, cpToInt_headD, natPow2_eq]

lemma cpDcSplit_eq (b : List CInt) :
    let (bl, br) := cpDcSplit b
    (cpToInt bl, cpToInt br) = dcSplit (cpToInt b) := by
  cases b with
  | nil => rfl
  | cons x xs =>
    simp only [cpDcSplit, dcSplit, cpToInt, List.map_cons, List.length_map]
    exact cpDcSplitAux_eq xs.length (x :: xs) []

lemma cpBernAuto_eq : ∀ (depth : Nat) (b : List CInt),
    cpBernAuto depth b = bernAutoStrictOK depth (cpToInt b)
  | depth, b => by
    unfold cpBernAuto bernAutoStrictOK
    rw [cpAllPos_eq]
    split
    · rfl
    · cases b with
      | nil => rfl
      | cons h t =>
        have hgl := cpToInt_getLastD (h :: t)
        have hpos1 := cintIsPos_eq h
        have hpos2 := cintIsPos_eq ((h :: t).getLastD .zero)
        change (if !cintIsPos h || !cintIsPos ((h :: t).getLastD .zero) then false else _) =
          (if !intPos (cintToInt h) || !intPos ((cpToInt (h :: t)).getLastD (Int.ofNat 0))
           then false else _)
        rw [hpos1, hpos2, hgl]
        split
        · rfl
        · cases depth with
          | zero => rfl
          | succ d1 =>
            have hsp := cpDcSplit_eq (h :: t)
            cases hs : cpDcSplit (h :: t) with
            | mk bl br =>
              simp only [hs] at hsp ⊢
              change (cpBernAuto d1 bl && cpBernAuto d1 br) =
                (bernAutoStrictOK d1 (dcSplit (cpToInt (h :: t))).1 &&
                 bernAutoStrictOK d1 (dcSplit (cpToInt (h :: t))).2)
              rw [← hsp]
              simp only [cpBernAuto_eq d1 bl, cpBernAuto_eq d1 br]

lemma cpCheckBernCols_eq (depth : Nat) (cols : List (List Nat)) (p : List CInt) :
    cpCheckBernCols depth cols p = checkBernCols depth cols (cpToInt p) := by
  unfold cpCheckBernCols checkBernCols
  have h := cpToBernCols_eq p cols
  cases ht : cpToBernCols p cols with
  | none => simp [ht] at h; simp [← h]
  | some b => simp [ht] at h; rw [← h]; exact cpBernAuto_eq depth b

lemma cpCheckBernRayNat_eq (depth : Nat) (wts : List Nat) (p : List CInt) :
    cpCheckBernRayNat depth wts p = checkBernRayNat depth wts (cpToInt p) := by
  unfold cpCheckBernRayNat checkBernRayNat
  have h := cpToBernRayNat_eq p wts
  cases ht : cpToBernRayNat p wts with
  | none => simp [ht] at h; simp [← h]
  | some b => simp [ht] at h; rw [← h]; exact cpBernAuto_eq depth b

lemma toBernColsAux_eq_of_pEquiv : ∀ (cols : List (List Nat)) {p q : List Int} (acc : List Int),
    pEquiv p q → toBernColsAux p cols acc = toBernColsAux q cols acc
  | [], p, q, acc, h => by
    cases p with
    | nil =>
      cases q with
      | nil => rfl
      | cons b qs =>
        have hqz : allZero (b :: qs) = true := (pEquiv_nil_iff _).1 h.symm
        simp [toBernColsAux, hqz]
    | cons a ps =>
      cases q with
      | nil =>
        have hpz : allZero (a :: ps) = true := (pEquiv_nil_iff _).1 h
        simp [toBernColsAux, hpz]
      | cons b qs =>
        have hiff : allZero (a :: ps) = true ↔ allZero (b :: qs) = true := by
          rw [← pEquiv_nil_iff, ← pEquiv_nil_iff]
          exact ⟨fun hp ↦ h.symm.trans hp, fun hq ↦ h.trans hq⟩
        have heq : allZero (a :: ps) = allZero (b :: qs) := Bool.eq_iff_iff.2 hiff
        simp [toBernColsAux, heq]
  | col :: cols, p, q, acc, h => by
    cases p with
    | nil =>
      cases q with
      | nil => rfl
      | cons b qs =>
        have hb : b = 0 := by simpa [getD_cons_zero, getD_nil_zero] using (h 0).symm
        subst hb
        have htail : pEquiv [] qs := fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using h (k + 1)
        simp only [toBernColsAux, intIsZero]
        exact toBernColsAux_eq_of_pEquiv cols acc htail
    | cons a ps =>
      cases q with
      | nil =>
        have ha : a = 0 := by simpa [getD_cons_zero, getD_nil_zero] using h 0
        subst ha
        have htail : pEquiv ps [] := fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using h (k + 1)
        simp only [toBernColsAux, intIsZero]
        exact toBernColsAux_eq_of_pEquiv cols acc htail
      | cons b qs =>
        have hab : a = b := by simpa [getD_cons_zero] using h 0
        subst hab
        have htail : pEquiv ps qs := fun k ↦ by simpa [getD_cons_succ] using h (k + 1)
        simp only [toBernColsAux]
        split
        · exact toBernColsAux_eq_of_pEquiv cols acc htail
        · exact toBernColsAux_eq_of_pEquiv cols (addScaledCol a acc col) htail

lemma checkBernCols_eq_of_pEquiv (depth : Nat) (cols : List (List Nat)) {p q : List Int}
    (h : pEquiv p q) : checkBernCols depth cols p = checkBernCols depth cols q := by
  unfold checkBernCols toBernCols
  rw [toBernColsAux_eq_of_pEquiv cols _ h]

lemma toBernRayNat_eq_of_pEquiv : ∀ (wts : List Nat) {p q : List Int},
    pEquiv p q → toBernRayNat p wts = toBernRayNat q wts
  | [], p, q, h => by
    cases p with
    | nil =>
      cases q with
      | nil => rfl
      | cons b qs =>
        have hqz : allZero (b :: qs) = true := (pEquiv_nil_iff _).1 h.symm
        simp [toBernRayNat, hqz]
    | cons a ps =>
      cases q with
      | nil =>
        have hpz : allZero (a :: ps) = true := (pEquiv_nil_iff _).1 h
        simp [toBernRayNat, hpz]
      | cons b qs =>
        have hiff : allZero (a :: ps) = true ↔ allZero (b :: qs) = true := by
          rw [← pEquiv_nil_iff, ← pEquiv_nil_iff]
          exact ⟨fun hp ↦ h.symm.trans hp, fun hq ↦ h.trans hq⟩
        have heq : allZero (a :: ps) = allZero (b :: qs) := Bool.eq_iff_iff.2 hiff
        simp [toBernRayNat, heq]
  | w :: ws, p, q, h => by
    cases p with
    | nil =>
      cases q with
      | nil => rfl
      | cons b qs =>
        have hb : b = 0 := by simpa [getD_cons_zero, getD_nil_zero] using (h 0).symm
        subst hb
        have htail : pEquiv [] qs := fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using h (k + 1)
        have h0 : Int.mul 0 (Int.ofNat w) = Int.ofNat 0 := Int.zero_mul _
        simp only [toBernRayNat, toBernRayNat_eq_of_pEquiv ws htail, h0]
    | cons a ps =>
      cases q with
      | nil =>
        have ha : a = 0 := by simpa [getD_cons_zero, getD_nil_zero] using h 0
        subst ha
        have htail : pEquiv ps [] := fun k ↦ by simpa [getD_cons_succ, getD_nil_zero] using h (k + 1)
        have h0 : Int.mul 0 (Int.ofNat w) = Int.ofNat 0 := Int.zero_mul _
        simp only [toBernRayNat, toBernRayNat_eq_of_pEquiv ws htail, h0]
      | cons b qs =>
        have hab : a = b := by simpa [getD_cons_zero] using h 0
        subst hab
        have htail : pEquiv ps qs := fun k ↦ by simpa [getD_cons_succ] using h (k + 1)
        simp only [toBernRayNat, toBernRayNat_eq_of_pEquiv ws htail]

lemma checkBernRayNat_eq_of_pEquiv (depth : Nat) (wts : List Nat) {p q : List Int}
    (h : pEquiv p q) : checkBernRayNat depth wts p = checkBernRayNat depth wts q := by
  unfold checkBernRayNat
  rw [toBernRayNat_eq_of_pEquiv wts h]

/-- `cpMinors4` computes the exact same four trailing minors as `pSymMinors4` up to trailing zeros. -/
lemma cpMinors4_pEquiv (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List CInt) :
    let (cm1, cm2, cm3, cm4) := cpMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33
    let (m1, m2, m3, m4) := pSymMinors4 (cpToInt a00) (cpToInt a01) (cpToInt a02) (cpToInt a03)
      (cpToInt a11) (cpToInt a12) (cpToInt a13) (cpToInt a22) (cpToInt a23) (cpToInt a33)
    pEquiv (cpToInt cm1) m1 ∧ pEquiv (cpToInt cm2) m2 ∧
    pEquiv (cpToInt cm3) m3 ∧ pEquiv (cpToInt cm4) m4 := by
  simp only [cpMinors4, pSymMinors4, pSymDet4From2x2]
  have hp23 : pEquiv (cpToInt (cpSub (cpMul a22 a33) (cpMul a23 a23)))
      (pSub (pMul (cpToInt a22) (cpToInt a33)) (pMul (cpToInt a23) (cpToInt a23))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hp12 : pEquiv (cpToInt (cpSub (cpMul a12 a33) (cpMul a13 a23)))
      (pSub (pMul (cpToInt a12) (cpToInt a33)) (pMul (cpToInt a13) (cpToInt a23))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hp13 : pEquiv (cpToInt (cpSub (cpMul a12 a23) (cpMul a13 a22)))
      (pSub (pMul (cpToInt a12) (cpToInt a23)) (pMul (cpToInt a13) (cpToInt a22))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hq01 : pEquiv (cpToInt (cpSub (cpMul a02 a13) (cpMul a03 a12)))
      (pSub (pMul (cpToInt a02) (cpToInt a13)) (pMul (cpToInt a03) (cpToInt a12))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hq02 : pEquiv (cpToInt (cpSub (cpMul a02 a23) (cpMul a03 a22)))
      (pSub (pMul (cpToInt a02) (cpToInt a23)) (pMul (cpToInt a03) (cpToInt a22))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hq03 : pEquiv (cpToInt (cpSub (cpMul a02 a33) (cpMul a03 a23)))
      (pSub (pMul (cpToInt a02) (cpToInt a33)) (pMul (cpToInt a03) (cpToInt a23))) := by
    rw [cpToInt_cpSub]; exact pEquiv_pSub (cpToInt_cpMul _ _) (cpToInt_cpMul _ _)
  have hc0 : pEquiv
      (cpToInt (cpAdd (cpSub (cpMul (cpSub (cpMul a22 a33) (cpMul a23 a23)) a11)
        (cpMul (cpSub (cpMul a12 a33) (cpMul a13 a23)) a12))
        (cpMul (cpSub (cpMul a12 a23) (cpMul a13 a22)) a13)))
      (pAdd (pSub (pMul (pSub (pMul (cpToInt a22) (cpToInt a33)) (pMul (cpToInt a23) (cpToInt a23)))
        (cpToInt a11))
        (pMul (pSub (pMul (cpToInt a12) (cpToInt a33)) (pMul (cpToInt a13) (cpToInt a23)))
        (cpToInt a12)))
        (pMul (pSub (pMul (cpToInt a12) (cpToInt a23)) (pMul (cpToInt a13) (cpToInt a22)))
        (cpToInt a13))) := by
    rw [cpToInt_cpAdd, cpToInt_cpSub]
    exact pEquiv_pAdd
      (pEquiv_pSub ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp23 (pEquiv.refl _)))
        ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp12 (pEquiv.refl _))))
      ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp13 (pEquiv.refl _)))
  have hc1 : pEquiv
      (cpToInt (cpAdd (cpSub (cpMul (cpSub (cpMul a22 a33) (cpMul a23 a23)) a01)
        (cpMul (cpSub (cpMul a02 a33) (cpMul a03 a23)) a12))
        (cpMul (cpSub (cpMul a02 a23) (cpMul a03 a22)) a13)))
      (pAdd (pSub (pMul (pSub (pMul (cpToInt a22) (cpToInt a33)) (pMul (cpToInt a23) (cpToInt a23)))
        (cpToInt a01))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a33)) (pMul (cpToInt a03) (cpToInt a23)))
        (cpToInt a12)))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a23)) (pMul (cpToInt a03) (cpToInt a22)))
        (cpToInt a13))) := by
    rw [cpToInt_cpAdd, cpToInt_cpSub]
    exact pEquiv_pAdd
      (pEquiv_pSub ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp23 (pEquiv.refl _)))
        ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq03 (pEquiv.refl _))))
      ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq02 (pEquiv.refl _)))
  have hc2 : pEquiv
      (cpToInt (cpAdd (cpSub (cpMul (cpSub (cpMul a12 a33) (cpMul a13 a23)) a01)
        (cpMul (cpSub (cpMul a02 a33) (cpMul a03 a23)) a11))
        (cpMul (cpSub (cpMul a02 a13) (cpMul a03 a12)) a13)))
      (pAdd (pSub (pMul (pSub (pMul (cpToInt a12) (cpToInt a33)) (pMul (cpToInt a13) (cpToInt a23)))
        (cpToInt a01))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a33)) (pMul (cpToInt a03) (cpToInt a23)))
        (cpToInt a11)))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a13)) (pMul (cpToInt a03) (cpToInt a12)))
        (cpToInt a13))) := by
    rw [cpToInt_cpAdd, cpToInt_cpSub]
    exact pEquiv_pAdd
      (pEquiv_pSub ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp12 (pEquiv.refl _)))
        ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq03 (pEquiv.refl _))))
      ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq01 (pEquiv.refl _)))
  have hc3 : pEquiv
      (cpToInt (cpAdd (cpSub (cpMul (cpSub (cpMul a12 a23) (cpMul a13 a22)) a01)
        (cpMul (cpSub (cpMul a02 a23) (cpMul a03 a22)) a11))
        (cpMul (cpSub (cpMul a02 a13) (cpMul a03 a12)) a12)))
      (pAdd (pSub (pMul (pSub (pMul (cpToInt a12) (cpToInt a23)) (pMul (cpToInt a13) (cpToInt a22)))
        (cpToInt a01))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a23)) (pMul (cpToInt a03) (cpToInt a22)))
        (cpToInt a11)))
        (pMul (pSub (pMul (cpToInt a02) (cpToInt a13)) (pMul (cpToInt a03) (cpToInt a12)))
        (cpToInt a12))) := by
    rw [cpToInt_cpAdd, cpToInt_cpSub]
    exact pEquiv_pAdd
      (pEquiv_pSub ((cpToInt_cpMul _ _).trans (pEquiv_pMul hp13 (pEquiv.refl _)))
        ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq02 (pEquiv.refl _))))
      ((cpToInt_cpMul _ _).trans (pEquiv_pMul hq01 (pEquiv.refl _)))
  refine ⟨pEquiv.refl _, hp23, hc0, ?_⟩
  rw [cpToInt_cpSub, cpToInt_cpAdd, cpToInt_cpSub]
  exact pEquiv_pSub
    (pEquiv_pAdd
      (pEquiv_pSub ((cpToInt_cpMul _ _).trans (pEquiv_pMul hc0 (pEquiv.refl _)))
        ((cpToInt_cpMul _ _).trans (pEquiv_pMul hc1 (pEquiv.refl _))))
      ((cpToInt_cpMul _ _).trans (pEquiv_pMul hc2 (pEquiv.refl _))))
    ((cpToInt_cpMul _ _).trans (pEquiv_pMul hc3 (pEquiv.refl _)))

/-- Fast `CInt` `4 × 4` segment positivity check on `w ∈ [0, 1]`. -/
def cpCheck4x4Seg (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int)
    (c1 c2 c3 c4 : List (List Nat)) (depth : Nat := 10) : Bool :=
  match cpMinors4 (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02) (cpOfListInt a03)
      (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13) (cpOfListInt a22)
      (cpOfListInt a23) (cpOfListInt a33) with
  | (m1, m2, m3, m4) =>
    cpCheckBernCols depth c1 m1 && cpCheckBernCols depth c2 m2 &&
    cpCheckBernCols depth c3 m3 && cpCheckBernCols depth c4 m4

/-- Fast `CInt` `4 × 4` ray positivity check on `y ∈ [0, ∞)`. -/
def cpCheck4x4Ray (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int)
    (depth : Nat := 14) : Bool :=
  match cpMinors4 (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02) (cpOfListInt a03)
      (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13) (cpOfListInt a22)
      (cpOfListInt a23) (cpOfListInt a33) with
  | (m1, m2, m3, m4) =>
    cpCheckBernRayNat depth rayWts2 m1 && cpCheckBernRayNat depth rayWts4 m2 &&
    cpCheckBernRayNat depth rayWts6 m3 && cpCheckBernRayNat depth rayWts12 m4

/-- Exact equivalence between `cpCheck4x4Seg` and `checkBernCols` on `pSymMinors4`. -/
theorem cpCheck4x4Seg_eq (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int)
    (c1 c2 c3 c4 : List (List Nat)) (depth : Nat) :
    cpCheck4x4Seg a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 c1 c2 c3 c4 depth =
    (match pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with
     | (m1, m2, m3, m4) =>
       checkBernCols depth c1 m1 && checkBernCols depth c2 m2 &&
       checkBernCols depth c3 m3 && checkBernCols depth c4 m4) := by
  have heq := cpMinors4_pEquiv (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02)
    (cpOfListInt a03) (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13)
    (cpOfListInt a22) (cpOfListInt a23) (cpOfListInt a33)
  simp only [cpToInt_cpOfListInt] at heq
  unfold cpCheck4x4Seg
  rcases h1 : cpMinors4 (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02) (cpOfListInt a03)
    (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13) (cpOfListInt a22)
    (cpOfListInt a23) (cpOfListInt a33) with ⟨cm1, cm2, cm3, cm4⟩
  rcases h2 : pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with ⟨m1, m2, m3, m4⟩
  rw [h1, h2] at heq
  obtain ⟨e1, e2, e3, e4⟩ := heq
  dsimp only at e1 e2 e3 e4 ⊢
  rw [cpCheckBernCols_eq, cpCheckBernCols_eq, cpCheckBernCols_eq, cpCheckBernCols_eq,
    checkBernCols_eq_of_pEquiv depth c1 e1, checkBernCols_eq_of_pEquiv depth c2 e2,
    checkBernCols_eq_of_pEquiv depth c3 e3, checkBernCols_eq_of_pEquiv depth c4 e4]

/-- Exact equivalence between `cpCheck4x4Ray` and `checkBernRayNat` on `pSymMinors4`. -/
theorem cpCheck4x4Ray_eq (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) (depth : Nat) :
    cpCheck4x4Ray a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 depth =
    (match pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with
     | (m1, m2, m3, m4) =>
       checkBernRayNat depth rayWts2 m1 && checkBernRayNat depth rayWts4 m2 &&
       checkBernRayNat depth rayWts6 m3 && checkBernRayNat depth rayWts12 m4) := by
  have heq := cpMinors4_pEquiv (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02)
    (cpOfListInt a03) (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13)
    (cpOfListInt a22) (cpOfListInt a23) (cpOfListInt a33)
  simp only [cpToInt_cpOfListInt] at heq
  unfold cpCheck4x4Ray
  rcases h1 : cpMinors4 (cpOfListInt a00) (cpOfListInt a01) (cpOfListInt a02) (cpOfListInt a03)
    (cpOfListInt a11) (cpOfListInt a12) (cpOfListInt a13) (cpOfListInt a22)
    (cpOfListInt a23) (cpOfListInt a33) with ⟨cm1, cm2, cm3, cm4⟩
  rcases h2 : pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 with ⟨m1, m2, m3, m4⟩
  rw [h1, h2] at heq
  obtain ⟨e1, e2, e3, e4⟩ := heq
  dsimp only at e1 e2 e3 e4 ⊢
  rw [cpCheckBernRayNat_eq, cpCheckBernRayNat_eq, cpCheckBernRayNat_eq, cpCheckBernRayNat_eq,
    checkBernRayNat_eq_of_pEquiv depth rayWts2 e1, checkBernRayNat_eq_of_pEquiv depth rayWts4 e2,
    checkBernRayNat_eq_of_pEquiv depth rayWts6 e3, checkBernRayNat_eq_of_pEquiv depth rayWts12 e4]

end Grothe.Chaos.SOS
