import Grothe.Upper.Kernel.Basic
import Grothe.Upper.Kernel.TaylorHardy

set_option warningAsError true

/-!
# Piecewise-`j` Simpson quadrature and Parseval head-energy kernels

Mathlib-free computational definitions for:
1. Piecewise / per-step `j(s)` Q1 Taylor-Hardy Simpson quadrature across sub-arcs along `s ∈ [0, 1]`
   for smoothed `2 × 2` and 1D antisymmetric channels (with channel polynomial/smoothing
   Taylor-model data hoisted outside the per-arc `jQ` loop);
2. Downward-rounded 128-bit fixed-point Parseval head-square accumulation `headParsevalLo`.

Analytic soundness is proved in `Grothe.Upper.Bivariate.SubArcSound`.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper.Bivariate

open Grothe.Upper.Kernel Grothe.Upper.Kernel.TaylorHardy

/-- Dyadic Q1 grid unit `D64N / (2 * 2^k)`. -/
abbrev q1Unit (k : Nat) : Nat := Nat.div D64N (Nat.mul 2 (Nat.pow 2 k))

/-- Per-leaf integrand enclosure for a smoothed `2 × 2` channel, hoisting `mkSmoothedTMData`. -/
def smoothedLeafInv (ctQ stQ seQ : Rat) (pl ql : List Rat) (rhoQ : Rat) :
    Rat → Int → Int → Option TM2 :=
  let dat := mkSmoothedTMData ctQ stQ seQ pl ql
  let rhoTM := ofRatTM rhoQ
  fun jQ ↦
    let jTM := ofRatTM jQ
    let j16sq := ofRatTM (16 * jQ * jQ)
    fun sm h ↦
      match circleTM rhoTM sm h with
      | none => none
      | some (t, onePs2) =>
        match gauss2x2DenTM (evalRSmoothed dat t) jTM j16sq with
        | none => none
        | some den => tmInvPos (tmMul onePs2 den)

/-- Per-leaf integrand enclosure for an antisymmetric channel `R = diag(-r, r)`, hoisting `rl`. -/
def antiLeafInv (rl : List Rat) (rhoQ : Rat) : Rat → Int → Int → Option TM2 :=
  let R := rl.map ofRatTM
  let rhoTM := ofRatTM rhoQ
  fun jQ ↦
    let jTM := ofRatTM jQ
    let omjTM := ofRatTM (1 - jQ)
    let om2jTM := ofRatTM (1 - 2 * jQ)
    let j2TM := ofRatTM (jQ * jQ)
    let j16sq := ofRatTM (16 * jQ * jQ)
    fun sm h ↦
      match circleTM rhoTM sm h with
      | none => none
      | some (t, onePs2) =>
        match gauss1DFactorTM (evalOddPoly R t) jTM omjTM om2jTM j2TM with
        | none => none
        | some f => tmInvPos (tmMul onePs2 (tmMul j16sq (tmMul f f)))

/-- Total dyadic step width across a list of `(jQ, steps)` sub-arcs. -/
def sumArcSteps : List (Rat × List Nat) → Nat
  | [] => 0
  | (_, steps) :: rest => Nat.add (sumNatList steps) (sumArcSteps rest)

/-- Accumulate Q1 Simpson upper bounds across `(jQ, steps)` sub-arcs with `0 < jQ` gates. -/
def sumSimpsonArcs (unit : Nat) (leafByJ : Rat → Int → Int → Option TM2) :
    Nat → List (Rat × List Nat) → Int → Option Int
  | _, [], acc => some acc
  | pos, (jQ, steps) :: rest, acc =>
    match iPos jQ.num with
    | false => none
    | true =>
      match sumSimpsonPart unit (leafByJ jQ) pos steps acc with
      | none => none
      | some mid => sumSimpsonArcs unit leafByJ (Nat.add pos (sumNatList steps)) rest mid

/-- Concatenate two certified `sumSimpsonArcs` chunk evaluations along `xs ++ ys`. -/
theorem sumSimpsonArcs_chain {unit : Nat} {leafByJ : Rat → Int → Int → Option TM2}
    {pos : Nat} {xs ys : List (Rat × List Nat)} {acc mid out : Int}
    (h1 : sumSimpsonArcs unit leafByJ pos xs acc = some mid)
    (h2 : sumSimpsonArcs unit leafByJ (Nat.add pos (sumArcSteps xs)) ys mid = some out) :
    sumSimpsonArcs unit leafByJ pos (xs ++ ys) acc = some out := by
  induction xs generalizing pos acc with
  | nil =>
    cases h1
    have hp : Nat.add pos 0 = pos := Nat.add_zero pos
    exact hp ▸ h2
  | cons p rest ih =>
    rcases p with ⟨jQ, steps⟩
    dsimp only [List.cons_append, sumSimpsonArcs] at h1 ⊢
    revert h1
    cases iPos jQ.num with
    | false =>
      intro h1
      cases h1
    | true =>
      cases sumSimpsonPart unit (leafByJ jQ) pos steps acc with
      | none =>
        intro h1
        cases h1
      | some acc1 =>
        intro h1
        dsimp only at h1 ⊢
        have had : Nat.add pos (sumArcSteps ((jQ, steps) :: rest)) =
            Nat.add (Nat.add pos (sumNatList steps)) (sumArcSteps rest) :=
          (Nat.add_assoc pos (sumNatList steps) (sumArcSteps rest)).symm
        exact ih h1 (had ▸ h2)

/-- Generic piecewise-`j` Q1 Simpson budget check for any `leafByJ` family. -/
def meanQ1ArcsCore (leafByJ : Rat → Int → Int → Option TM2) (budgetQ : Rat)
    (k : Nat) (arcs : List (Rat × List Nat)) : Bool :=
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  let cap := iMul (Int.ofNat (Nat.mul 3 M)) (ofRatDown64 (piLo20Q * budgetQ))
  match decide (k ≤ 63) && decide (sumArcSteps arcs = M) with
  | false => false
  | true =>
    match sumSimpsonArcs unit leafByJ 0 arcs 0 with
    | none => false
    | some acc => iLe (iMul 4 acc) cap

/-- Close `meanQ1ArcsCore` from a chained `sumSimpsonArcs` total and the final cap check. -/
theorem meanQ1ArcsCore_of_acc {leafByJ : Rat → Int → Int → Option TM2}
    {budgetQ : Rat} {k : Nat} {arcs : List (Rat × List Nat)} {acc : Int}
    (hsum : sumSimpsonArcs (q1Unit k) leafByJ 0 arcs 0 = some acc)
    (hcap : (decide (k ≤ 63) && decide (sumArcSteps arcs = Nat.pow 2 k) &&
      iLe (iMul 4 acc) (iMul (Int.ofNat (Nat.mul 3 (Nat.pow 2 k)))
        (ofRatDown64 (piLo20Q * budgetQ)))) = true) :
    meanQ1ArcsCore leafByJ budgetQ k arcs = true := by
  rcases Bool.and_eq_true_iff.mp hcap with ⟨hks, hle⟩
  unfold meanQ1ArcsCore q1Unit at *
  dsimp only
  rw [hks, hsum]
  exact hle

/-- Piecewise-`j` Q1 circle-mean check for a smoothed `2 × 2` channel. -/
abbrev meanQ1SmoothedArcsOK (ctQ stQ seQ : Rat) (pl ql : List Rat)
    (rhoQ budgetQ : Rat) (k : Nat) (arcs : List (Rat × List Nat)) : Bool :=
  meanQ1ArcsCore (smoothedLeafInv ctQ stQ seQ pl ql rhoQ) budgetQ k arcs

/-- Piecewise-`j` Q1 circle-mean check for an antisymmetric 1D channel `R = diag(-r, r)`. -/
abbrev meanQ1AntiArcsOK (rl : List Rat) (rhoQ budgetQ : Rat)
    (k : Nat) (arcs : List (Rat × List Nat)) : Bool :=
  meanQ1ArcsCore (antiLeafInv rl rhoQ) budgetQ k arcs

/-- Per-leaf integrand enclosure for a diagonal channel `R = diag(t P(t²), t Q(t²))` with two
independent odd polynomials (e.g. the reflected pair `(−R_p, R_r)` with separate rates). -/
def diagLeafInv (pl ql : List Rat) (rhoQ : Rat) : Rat → Int → Int → Option TM2 :=
  let P := pl.map ofRatTM
  let Q := ql.map ofRatTM
  let rhoTM := ofRatTM rhoQ
  fun jQ ↦
    let jTM := ofRatTM jQ
    let omjTM := ofRatTM (1 - jQ)
    let om2jTM := ofRatTM (1 - 2 * jQ)
    let j2TM := ofRatTM (jQ * jQ)
    let j16sq := ofRatTM (16 * jQ * jQ)
    fun sm h ↦
      match circleTM rhoTM sm h with
      | none => none
      | some (t, onePs2) =>
        match gauss1DFactorTM (evalOddPoly P t) jTM omjTM om2jTM j2TM with
        | none => none
        | some f =>
          match gauss1DFactorTM (evalOddPoly Q t) jTM omjTM om2jTM j2TM with
          | none => none
          | some g => tmInvPos (tmMul onePs2 (tmMul j16sq (tmMul f g)))

/-- Piecewise-`j` Simpson budget check for a diagonal channel `diag(t P(t²), t Q(t²))`. -/
abbrev meanQ1DiagArcsOK (pl ql : List Rat) (rhoQ budgetQ : Rat)
    (k : Nat) (arcs : List (Rat × List Nat)) : Bool :=
  meanQ1ArcsCore (diagLeafInv pl ql rhoQ) budgetQ k arcs

/-- Per-leaf boundary positivity test for a smoothed `2 × 2` channel on `|t| = regRQ`. -/
def regSmoothedLeafOK (ctQ stQ seQ : Rat) (pl ql : List Rat) (regRQ : Rat) :
    Int → Int → Bool :=
  let dat := mkSmoothedTMData ctQ stQ seQ pl ql
  let rTM := ofRatTM regRQ
  fun sm h ↦
    match circleTM rTM sm h with
    | none => false
    | some (t, _) => reContractive2x2 (evalRSmoothed dat t)

/-- Per-leaf boundary positivity test for a 1D / antisymmetric channel on `|t| = regRQ`. -/
def regDiagLeafOK (pl : List Rat) (regRQ : Rat) : Int → Int → Bool :=
  let P := pl.map ofRatTM
  let rTM := ofRatTM regRQ
  fun sm h ↦
    match circleTM rTM sm h with
    | none => false
    | some (t, _) => reContractive1D (evalOddPoly P t)

/-- Concatenate two certified `checkPartBool` chunk evaluations along `xs ++ ys`. -/
theorem checkPartBool_chain {unit : Nat} {leafOK : Int → Int → Bool}
    {pos : Nat} {xs ys : List Nat}
    (h1 : checkPartBool unit leafOK pos xs = true)
    (h2 : checkPartBool unit leafOK (Nat.add pos (sumNatList xs)) ys = true) :
    checkPartBool unit leafOK pos (xs ++ ys) = true := by
  induction xs generalizing pos with
  | nil =>
    have hp : Nat.add pos 0 = pos := Nat.add_zero pos
    exact hp ▸ h2
  | cons w rest ih =>
    dsimp only [List.cons_append, checkPartBool] at h1 ⊢
    rcases Bool.and_eq_true_iff.mp h1 with ⟨hw, hrest⟩
    have had : Nat.add pos (sumNatList (w :: rest)) =
        Nat.add (Nat.add pos w) (sumNatList rest) :=
      (Nat.add_assoc pos w (sumNatList rest)).symm
    exact Bool.and_eq_true_iff.mpr ⟨hw, ih hrest (had ▸ h2)⟩

/-- Close `regQ1SmoothedOK` from a chained `checkPartBool` proof and the width check. -/
theorem regQ1SmoothedOK_of_parts {ctQ stQ seQ : Rat} {pl ql : List Rat} {regRQ : Rat}
    {k : Nat} {steps : List Nat}
    (hchk : checkPartBool (q1Unit k)
      (regSmoothedLeafOK ctQ stQ seQ pl ql regRQ) 0 steps = true)
    (hcap : (decide (k ≤ 63) && decide (sumNatList steps = Nat.pow 2 k)) = true) :
    regQ1SmoothedOK ctQ stQ seQ pl ql regRQ k steps = true := by
  unfold regQ1SmoothedOK regSmoothedLeafOK q1Unit at *
  exact Bool.and_eq_true_iff.mpr ⟨hcap, hchk⟩

/-- Close `regQ1DiagOK` from a chained `checkPartBool` proof and the width check. -/
theorem regQ1DiagOK_of_parts {pl : List Rat} {regRQ : Rat} {k : Nat} {steps : List Nat}
    (hchk : checkPartBool (q1Unit k)
      (regDiagLeafOK pl regRQ) 0 steps = true)
    (hcap : (decide (k ≤ 63) && decide (sumNatList steps = Nat.pow 2 k)) = true) :
    regQ1DiagOK pl regRQ k steps = true := by
  unfold regQ1DiagOK regDiagLeafOK q1Unit at *
  exact Bool.and_eq_true_iff.mpr ⟨hcap, hchk⟩

/-- Scaled lower bound for `|x|` over an interval `a`, clamped at `0`. -/
def absLower (a : Ival) : Int := max (max a.lo (-a.hi)) 0

/-- Tail-recursive downward fixed-point (`D = 2^128`) accumulator for `∑ h_n² ρ^(4n + 2)`. -/
def headParsevalAux (r4Lo : Int) : List Ival → Int → Int → Int
  | [], _, acc => acc
  | a :: rest, powLo, acc =>
    let al := absLower a
    let sqLo := shDown (al * al)
    let termLo := shDown (sqLo * powLo)
    headParsevalAux r4Lo rest (shDown (powLo * r4Lo)) (acc + termLo)

/-- Certified `D = 2^128` fixed-point lower bound on `∑_{n < L.length} h_n² ρ^(2(2n + 1))`. -/
def headParsevalLo (L : List Ival) (rhoQ : Rat) : Int :=
  let r2Lo := ofRatLo (rhoQ * rhoQ)
  let r4Lo := shDown (r2Lo * r2Lo)
  headParsevalAux r4Lo L r2Lo 0

end Grothe.Upper.Bivariate
