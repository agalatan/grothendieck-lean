import Grothe.Upper.Kernel.TaylorHardy

set_option warningAsError true

/-!
# Mathlib-free Q1 degree-2 Taylor-model contour checkers for weighted `1 × 1`, `2 × 1`, and `2 × 2`

Provides Mathlib-free boolean checkers (`decide +kernel` / `native_decide`) on the first-quadrant
half-angle circle chart `t(s) = ρ ((1 - s²) + 2 i s) / (1 + s²)`, `s ∈ [0, 1]`, certifying the
three weighted Gaussian Schur contour tests of `two-bounds §3`, `projection §3`, and
`joint-cells §3` (`contour_test` for `k = 1, 2, 3`).
-/

namespace Grothe.Upper.Weighted.ContourKernel

open Grothe.Upper.Kernel
open Grothe.Upper.Kernel.TaylorHardy

/-- Split a list into even-indexed and odd-indexed elements for binary-tree (Estrin) evaluation. -/
def splitEvenOdd {α : Type} : List α → List α × List α
  | [] => ([], [])
  | [a] => ([a], [])
  | a :: b :: rest =>
    let p := splitEvenOdd rest
    (a :: p.1, b :: p.2)

/-- Balanced binary-tree (Estrin) evaluation of `c₀ + x c₁ + x² c₂ + …` on a `TMC` up to tree
depth `d` (falling back to `tmcHorner` at depth `0`), keeping `TM2` error depth `O(d)` instead of
`O(cs.length)` for high-degree polynomials. -/
def tmcEstrin : Nat → TMC → List TM2 → TMC
  | _, _, [] => ⟨tmZero, tmZero⟩
  | _, _, [c] => tmcOfR c
  | 0, x, cs => tmcHorner x cs
  | d + 1, x, cs =>
    let p := splitEvenOdd cs
    let x2 := tmcMul x x
    tmcAdd (tmcEstrin d x2 p.1) (tmcMul x (tmcEstrin d x2 p.2))

/-- Evaluate `R(t) = M diag(t P(t²), t Q(t²)) M` on a `TMC` using depth-10 `tmcEstrin`. -/
def evalRSmoothedEstrin (dat : SmoothedTMData) (t : TMC) : SCT :=
  let t2 := tmcMul t t
  let p := tmcMul t (tmcEstrin 10 t2 dat.P)
  let q := tmcMul t (tmcEstrin 10 t2 dat.Q)
  let lc := fun (a b : TM2) ↦
    (⟨tmAdd (tmMul a p.re) (tmMul b q.re), tmAdd (tmMul a p.im) (tmMul b q.im)⟩ : TMC)
  ⟨lc dat.c00 dat.c01sq, lc dat.c0001 dat.c0111, lc dat.c01sq dat.c11⟩

/-- `k = 1` leaf check (`Admissible1 (2 j) z` and `detCost1 (2 j) ‖z‖ ≤ M` for
`z = ct² R.a + 2 ct st R.b + st² R.c`). -/
def weightedBlock1LeafOK (ctTM stTM jTM gTM uTM twojTM mTM : TM2) (R : SCT) : Bool :=
  let x : TMC :=
    ⟨tmAdd (tmMul ctTM R.a.re) (tmMul stTM R.b.re),
     tmAdd (tmMul ctTM R.a.im) (tmMul stTM R.b.im)⟩
  let y : TMC :=
    ⟨tmAdd (tmMul ctTM R.b.re) (tmMul stTM R.c.re),
     tmAdd (tmMul ctTM R.b.im) (tmMul stTM R.c.im)⟩
  let z : TMC :=
    ⟨tmAdd (tmMul ctTM x.re) (tmMul stTM y.re),
     tmAdd (tmMul ctTM x.im) (tmMul stTM y.im)⟩
  let twojz : TMC := ⟨tmMul twojTM z.re, tmMul twojTM z.im⟩
  let zp : TMC := ⟨tmAdd gTM twojz.re, twojz.im⟩
  let zm : TMC := ⟨tmSub gTM twojz.re, tmNeg twojz.im⟩
  let det1 : TM2 := tmAdd uTM (tmMul jTM (tmcNormSq z))
  let lhs1 : TM2 := tmMul mTM (tmMul twojTM det1)
  iPos (tmLo (tmSub tmOne (tmcNormSq zp))) &&
    iPos (tmLo (tmSub tmOne (tmcNormSq zm))) &&
    iPos (tmLo (tmSub lhs1 tmOne))

/-- `k = 2` leaf check (`Admissible21 (2 j) (x, y)` and `detCost21 (2 j) (x, y) ≤ M` for
`x = ct R.a + st R.b`, `y = ct R.b + st R.c`). -/
def weightedBlock2LeafOK (ctTM stTM jTM gTM uTM twojTM mTM : TM2) (R : SCT) : Bool :=
  let x : TMC :=
    ⟨tmAdd (tmMul ctTM R.a.re) (tmMul stTM R.b.re),
     tmAdd (tmMul ctTM R.a.im) (tmMul stTM R.b.im)⟩
  let y : TMC :=
    ⟨tmAdd (tmMul ctTM R.b.re) (tmMul stTM R.c.re),
     tmAdd (tmMul ctTM R.b.im) (tmMul stTM R.c.im)⟩
  let p : TMC := ⟨tmMul twojTM x.re, tmMul twojTM x.im⟩
  let q : TMC := ⟨tmMul twojTM y.re, tmMul twojTM y.im⟩
  let g2 : TM2 := tmMul gTM gTM
  let np : TM2 := tmcNormSq p
  let nq : TM2 := tmcNormSq q
  let A : TM2 := tmSub (tmSub (tmSub tmOne g2) np) nq
  let Bm : TM2 := tmSub (tmSub tmOne g2) np
  let Cm : TM2 := tmSub (tmSub tmOne g2) nq
  let X : TM2 := tmDouble (tmMul gTM p.re)
  let Y : TM2 := tmDouble (tmMul gTM q.re)
  let Zre : TM2 := tmNeg (tmAdd (tmMul p.re q.re) (tmMul p.im q.im))
  let Zim : TM2 := tmSub (tmMul p.im q.re) (tmMul p.re q.im)
  let nZ : TM2 := tmAdd (tmMul Zre Zre) (tmMul Zim Zim)
  let det3 : TM2 :=
    tmAdd
      (tmSub
        (tmSub
          (tmSub (tmMul (tmMul A Bm) Cm) (tmMul A nZ))
          (tmMul Bm (tmMul Y Y)))
        (tmMul Cm (tmMul X X)))
      (tmDouble (tmMul (tmMul X Y) Zre))
  let g21 : TM2 := tmAdd uTM (tmMul jTM (tmAdd (tmcNormSq x) (tmcNormSq y)))
  let detG : TM2 := tmMul uTM (tmMul g21 g21)
  let lhs2 : TM2 := tmMul (tmMul mTM mTM) (tmMul (tmMul twojTM (tmMul twojTM twojTM)) detG)
  iPos (tmLo A) &&
    iPos (tmLo (tmSub (tmMul A Bm) (tmMul X X))) &&
    iPos (tmLo det3) &&
    iPos (tmLo (tmSub lhs2 tmOne))

/-- `2 × 2` strict contractivity check `1 - |a|² - |b|² > 0` and
`(1 - |a|² - |b|²)(1 - |c|² - |b|²) > |conj a * b + conj b * c|²` in `TM2`. -/
def contractive2TM (a b c : TMC) : Bool :=
  let na := tmcNormSq a
  let nb := tmcNormSq b
  let nc := tmcNormSq c
  let x0 := tmSub (tmSub tmOne na) nb
  let y0 := tmSub (tmSub tmOne nc) nb
  let w := tmcAdd (tmcMul ⟨a.re, tmNeg a.im⟩ b) (tmcMul ⟨b.re, tmNeg b.im⟩ c)
  iPos (tmLo x0) && iPos (tmLo (tmSub (tmMul x0 y0) (tmcNormSq w)))

/-- `k = 3` leaf check (`Admissible22 (2 j) R` and `detCost22 (2 j) R ≤ M`). -/
def weightedBlock3LeafOK (jTM gTM uTM twojTM mTM : TM2) (R : SCT) : Bool :=
  let ma : TMC := ⟨tmMul twojTM R.a.re, tmMul twojTM R.a.im⟩
  let mb : TMC := ⟨tmMul twojTM R.b.re, tmMul twojTM R.b.im⟩
  let mc : TMC := ⟨tmMul twojTM R.c.re, tmMul twojTM R.c.im⟩
  let sp_a : TMC := ⟨tmAdd gTM ma.re, ma.im⟩
  let sp_c : TMC := ⟨tmAdd gTM mc.re, mc.im⟩
  let sm_a : TMC := ⟨tmSub gTM ma.re, tmNeg ma.im⟩
  let sm_b : TMC := tmcNeg mb
  let sm_c : TMC := ⟨tmSub gTM mc.re, tmNeg mc.im⟩
  let detR : TMC := tmcSub (tmcMul R.a R.c) (tmcMul R.b R.b)
  let trR2 : TM2 := tmAdd (tmAdd (tmcNormSq R.a) (tmDouble (tmcNormSq R.b))) (tmcNormSq R.c)
  let detG : TM2 :=
    tmAdd
      (tmAdd (tmMul uTM uTM) (tmMul (tmMul uTM jTM) trR2))
      (tmMul (tmMul jTM jTM) (tmcNormSq detR))
  let lhs3 : TM2 := tmMul mTM (tmMul (tmMul twojTM twojTM) detG)
  contractive2TM sp_a mb sp_c &&
    contractive2TM sm_a sm_b sm_c &&
    iPos (tmLo (tmSub lhs3 tmOne))

/-- Certify `k = 1` weighted contour test across the Q1 dyadic partition `steps` (`∑ steps = 2^k`)
at circle radius `rhoQ`, half-weight `jQ = α / 2`, and cost ceiling `mQ`. -/
def weightedQ1Block1OK (ctQ stQ seQ : Rat) (pl ql : List Rat) (rhoQ jQ mQ : Rat)
    (k : Nat) (steps : List Nat) : Bool :=
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  let dat := mkSmoothedTMData ctQ stQ seQ pl ql
  let rhoTM := ofRatTM rhoQ
  let ctTM := ofRatTM ctQ
  let stTM := ofRatTM stQ
  let jTM := ofRatTM jQ
  let gTM := ofRatTM (1 - 2 * jQ)
  let uTM := ofRatTM (1 - jQ)
  let twojTM := ofRatTM (2 * jQ)
  let mTM := ofRatTM mQ
  decide (k ≤ 63) && decide (sumNatList steps = M) &&
    checkPartBool unit (fun sm h ↦
      match circleTM rhoTM sm h with
      | none => false
      | some (t, _) =>
        weightedBlock1LeafOK ctTM stTM jTM gTM uTM twojTM mTM (evalRSmoothedEstrin dat t))
      0 steps

/-- Certify `k = 2` (`2 × 1` mixed) weighted contour test across the Q1 dyadic partition `steps`
(`∑ steps = 2^k`) at circle radius `rhoQ`, half-weight `jQ = α / 2`, and cost ceiling `mQ`. -/
def weightedQ1Block2OK (ctQ stQ seQ : Rat) (pl ql : List Rat) (rhoQ jQ mQ : Rat)
    (k : Nat) (steps : List Nat) : Bool :=
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  let dat := mkSmoothedTMData ctQ stQ seQ pl ql
  let rhoTM := ofRatTM rhoQ
  let ctTM := ofRatTM ctQ
  let stTM := ofRatTM stQ
  let jTM := ofRatTM jQ
  let gTM := ofRatTM (1 - 2 * jQ)
  let uTM := ofRatTM (1 - jQ)
  let twojTM := ofRatTM (2 * jQ)
  let mTM := ofRatTM mQ
  decide (k ≤ 63) && decide (sumNatList steps = M) &&
    checkPartBool unit (fun sm h ↦
      match circleTM rhoTM sm h with
      | none => false
      | some (t, _) =>
        weightedBlock2LeafOK ctTM stTM jTM gTM uTM twojTM mTM (evalRSmoothedEstrin dat t))
      0 steps

/-- Certify `k = 3` (`2 × 2` residual) weighted contour test across the Q1 dyadic partition `steps`
(`∑ steps = 2^k`) at circle radius `rhoQ`, half-weight `jQ = α / 2`, and cost ceiling `mQ`. -/
def weightedQ1Block3OK (ctQ stQ seQ : Rat) (pl ql : List Rat) (rhoQ jQ mQ : Rat)
    (k : Nat) (steps : List Nat) : Bool :=
  let M := Nat.pow 2 k
  let unit := Nat.div D64N (Nat.mul 2 M)
  let dat := mkSmoothedTMData ctQ stQ seQ pl ql
  let rhoTM := ofRatTM rhoQ
  let jTM := ofRatTM jQ
  let gTM := ofRatTM (1 - 2 * jQ)
  let uTM := ofRatTM (1 - jQ)
  let twojTM := ofRatTM (2 * jQ)
  let mTM := ofRatTM mQ
  decide (k ≤ 63) && decide (sumNatList steps = M) &&
    checkPartBool unit (fun sm h ↦
      match circleTM rhoTM sm h with
      | none => false
      | some (t, _) => weightedBlock3LeafOK jTM gTM uTM twojTM mTM (evalRSmoothedEstrin dat t))
      0 steps

end Grothe.Upper.Weighted.ContourKernel
