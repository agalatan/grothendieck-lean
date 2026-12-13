import Grothe.Upper.Kernel.WideCellKernel

set_option warningAsError true

/-!
# Parametric Rational-Weight Laguerre & Bin-Mass Enclosure Kernel (`LaguerreKernel`)

Mathlib-free arbitrary-precision (`2 ^ shLag`) integer-interval kernel generalizing
`WideCellKernel` from unit Gaussian weight `α = 1` to any rational Gaussian weight `α = p / q`
(`0 < p ≤ q`) on dyadic radial meshes `r_i = u_i / 256 ≤ 6` (`0 = u_0 < … < u_K = 1536`),
for arbitrary radial truncation orders `count` (up to `NREF = 10000` at `shLag = 16640`):

1. `expNegWeighted` / `weightedBinMassArr`: `max 480 (shLag / 4)`-term Taylor enclosure of
   `exp(-(p / q) (u_i / 256)²)` and `weightedBinMass (p / q) uArr b` at scale `2 ^ shLag`;
2. `f0AndBdy0Weighted` + streaming 3-term Laguerre recurrence `lagStreamLoop`:
   factors out `κ = (√(p / q))^{a + 2}` so the entire `F_0`, boundary, and 3-term recurrence run
   in pure rational integer intervals without square roots, then multiplies each step `n` by the
   `2 ^ 512` `Nat.sqrt` enclosure `sqrtRatioIval512 p q a n` of
   `√(p^{a + 2} / (q^{a + 2} · risingFact n a))` and rounds/verifies to `58`-bit fixed point
   (`B = 2 ^ 58`) on the fly without retaining multi-kilobyte interval rows in memory.
-/

namespace Grothe.Upper.Weighted.LaguerreKernel

open Grothe.Upper.Kernel.Cell
open Grothe.Upper.Kernel.WideCell

/-- Fixed-point scale `B = 2 ^ 58`. -/
def b58Int : Int := (2 : Int) ^ 58

/-- Arbitrary power-of-two interval denominator `2 ^ shLag`. -/
def dLagW (shLag : Nat) : Int := (2 : Int) ^ shLag

/-- Multiply an arbitrary interval `iv` by a nonnegative interval `s` (`0 ≤ s.1 ≤ s.2`). -/
@[inline] def ivMulNonnegR (iv s : Int × Int) : Int × Int :=
  let lo := if 0 ≤ iv.1 then iv.1 * s.1 else iv.1 * s.2
  let hi := if 0 ≤ iv.2 then iv.2 * s.2 else iv.2 * s.1
  (lo, hi)

/-- Taylor truncation order `max 480 (shLag / 4)` (`≥ 480`) scaling with `shLag`. -/
@[inline] def lagTaylorTerms (shLag : Nat) : Nat :=
  max 480 (shLag / 4)

/-- Positive exponential Taylor loop for `s = sNum / sDen ∈ [0, 36]`. -/
def expPosLoopW (sNum sDen : Int) :
    Nat → Nat → (Int × Int) → (Int × Int) → (Int × Int) × (Int × Int)
  | 0, _, term, acc => (term, acc)
  | rem + 1, k, term, acc =>
    let den := sDen * Int.ofNat k
    let term' := ivDivPosL (term.1 * sNum, term.2 * sNum) den
    expPosLoopW sNum sDen rem (k + 1) term' (ivAddL acc term')

/-- Rigorous `2 ^ shLag` interval enclosure of `exp(-(p / q) (u / 256)²)` for `0 < p ≤ q`
and `u ≤ 1536` (`s = p u² / (65536 q) ≤ 36`). -/
def expNegWeighted (shLag p q u : Nat) : Int × Int :=
  let dL := dLagW shLag
  if u == 0 then (dL, dL)
  else
    let mTerms := lagTaylorTerms shLag
    let sNum := Int.ofNat (p * (u * u))
    let sDen := Int.ofNat (65536 * q)
    let (termLast, acc) := expPosLoopW sNum sDen mTerms 1 (dL, dL) (dL, dL)
    let remHi := 2 * (-((-termLast.2 * sNum) / (sDen * Int.ofNat (mTerms + 1))))
    let accHi := acc.2 + remHi
    ((dL * dL) / accHi, -((-(dL * dL)) / acc.1))

/-- Array of `exp(-(p / q) (u_i / 256)²)` enclosures across `i < uArr.size`. -/
def expNegWeightedArr (shLag p q : Nat) (uArr : Array Nat) : Array (Int × Int) :=
  Array.ofFn fun (idx : Fin uArr.size) ↦ expNegWeighted shLag p q (uArr.getD idx.val 0)

/-- Array of `weightedBinMass (p / q) uArr b` enclosures across `b < uArr.size - 1` at scale
`2 ^ shLag`. -/
def weightedBinMassArr (shLag p q : Nat) (uArr : Array Nat) : Array (Int × Int) :=
  let expArr := expNegWeightedArr shLag p q uArr
  let nBins := uArr.size - 1
  Array.ofFn fun (idx : Fin nBins) ↦
    ivSubL (expArr.getD idx.val (0, 0)) (expArr.getD (idx.val + 1) (0, 0))

/-- Lower incomplete gamma series loop `k = 1 .. 480` at rational weight `s = p u² / (65536 q)`
(`halfSDen = 32768 * q`). -/
def gamSeriesLoopW (sNum halfSDen : Int) (a : Nat) :
    Nat → Nat → (Int × Int) → (Int × Int) → (Int × Int) × (Int × Int)
  | 0, _, t, s => (t, s)
  | rem + 1, k, t, s =>
    let den := halfSDen * Int.ofNat (a + 2 + 2 * k)
    let t' := ivDivPosL (t.1 * sNum, t.2 * sNum) den
    gamSeriesLoopW sNum halfSDen a rem (k + 1) t' (ivAddL s t')

/-- Enclose `(F0Val a (√(p/q) r_i) / (√(p/q))^{a+2}, bdyVal a 0 (√(p/q) r_i) / (√(p/q))^{a+2})`
at scale `2 ^ shLag`, where `r_i = u_i / 256`. -/
def f0AndBdy0Weighted (shLag p q : Nat) (uArr : Array Nat) (expArr : Array (Int × Int))
    (a i : Nat) : (Int × Int) × (Int × Int) :=
  let u := uArr.getD i 0
  if u == 0 then ((0, 0), (0, 0))
  else
    let mTerms := lagTaylorTerms shLag
    let rPowNum := Int.ofNat (u ^ (a + 2))
    let rPowDen := (2 : Int) ^ (8 * (a + 2))
    let e := expArr.getD i (0, 0)
    let pref := ivDivPosL (e.1 * rPowNum, e.2 * rPowNum) rPowDen
    let t0 := ivDivPosL (pref.1 * 2, pref.2 * 2) (Int.ofNat (a + 2))
    let sNum := Int.ofNat (p * (u * u))
    let halfSDen := Int.ofNat (32768 * q)
    let (tLast, sAcc) := gamSeriesLoopW sNum halfSDen a mTerms 1 t0 t0
    let rem := 2 * (-((-tLast.2 * sNum) / (halfSDen * Int.ofNat (a + 2 + 2 * (mTerms + 1)))))
    ((sAcc.1, sAcc.2 + rem), pref)

/-- `2 ^ 512`-scaled integer interval `[sqLo, sqHi]` enclosing
`√(p^{a + 2} / (q^{a + 2} · risingFact n a))` via `Nat.sqrt`. -/
def sqrtRatioIval512 (p q a n : Nat) : Int × Int :=
  let num := (p ^ (a + 2)) * (2 ^ 1024)
  let den := (q ^ (a + 2)) * risingFact n a
  let qLo := num / den
  let qHi := (num + den - 1) / den
  (Int.ofNat (Nat.sqrt qLo), Int.ofNat (Nat.sqrt qHi + 1))

/-- Round an interval `pIv` at scale `2 ^ (shLag + 512)` to nearest `58`-bit integer `k` and
certify `-2^58 ≤ k ≤ 2^58` and `|k / 2^58 - x| ≤ 1 / 2^58` for all `x` enclosed by `pIv`. -/
@[inline] def roundCheck58 (shLag : Nat) (pIv : Int × Int) : Bool × Int :=
  let unit : Int := (2 : Int) ^ (shLag + 454)
  let k : Int := (pIv.1 + pIv.2 + unit) / (2 * unit)
  let ok :=
    decide (-b58Int ≤ k ∧ k ≤ b58Int ∧ (k - 1) * unit ≤ pIv.1 ∧ pIv.2 ≤ (k + 1) * unit)
  (ok, k)

/-- Convert one `nBins`-element scaled Laguerre row `jc` (at scale `2 ^ shLag`) into a `160`-entry
`58`-bit integer row (zero-padded on `nBins ≤ b < 160`) and certify `1 / 2^58` accuracy. -/
def emitNormRow58 (shLag p q a n nBins : Nat) (jc : Array (Int × Int)) :
    Bool × Array Int :=
  let sqIv := sqrtRatioIval512 p q a n
  let pairs : Array (Bool × Int) := Array.ofFn fun (bIdx : Fin 160) ↦
    let b := bIdx.val
    if b < nBins then
      roundCheck58 shLag (ivMulNonnegR (jc.getD b (0, 0)) sqIv)
    else
      (true, 0)
  let okRow := (List.range 160).all fun b ↦ (pairs.getD b (false, 0)).1
  let row := Array.ofFn fun (bIdx : Fin 160) ↦ (pairs.getD bIdx.val (false, 0)).2
  (okRow, row)

/-- Advance `(jc, bdym1, bdy0)` from radial degree `n` to `n + 1` at rational weight `p / q`. -/
def lagStepWeighted (p q : Nat) (uArr : Array Nat) (a n : Nat)
    (jc bdym1 bdy0 : Array (Int × Int)) : Array (Int × Int) × Array (Int × Int) :=
  let nBins := uArr.size - 1
  let sDen : Int := Int.ofNat (65536 * q)
  let jn : Array (Int × Int) := Array.ofFn fun (idx : Fin nBins) ↦
    let i := idx.val
    let t1 := ivMulIntL (jc.getD i (0, 0)) (-(Int.ofNat (2 * n + a)))
    let t2 := ivMulIntL (ivSubL (bdy0.getD (i + 1) (0, 0)) (bdy0.getD i (0, 0))) (-2)
    ivDivPosL (ivAddL t1 t2) (Int.ofNat (2 * (n + 1)))
  let bdyNext : Array (Int × Int) := Array.ofFn fun (idx : Fin uArr.size) ↦
    let i := idx.val
    let u := uArr.getD i 0
    if u == 0 then (0, 0)
    else
      let numS : Int := Int.ofNat (p * (u * u)) - sDen * Int.ofNat (2 * n + 1 + a)
      let p1 := ivMulIntL (bdy0.getD i (0, 0)) numS
      let p2 := ivMulIntL (bdym1.getD i (0, 0)) (-(sDen * Int.ofNat (n + a)))
      ivDivPosL (ivAddL p1 p2) (sDen * Int.ofNat (n + 1))
  (jn, bdyNext)

/-- Streaming loop emitting `count` rows (`Array (Array Int)`, each of size `160`) of
`normLagBin (p / q) uArr a`. -/
def lagStreamLoop (shLag p q : Nat) (uArr : Array Nat) (a : Nat) :
    Nat → Nat → Array (Int × Int) → Array (Int × Int) → Array (Int × Int) →
    Bool → Array (Array Int) → Bool × Array (Array Int)
  | 0, _, _, _, _, okAcc, out => (okAcc, out)
  | rem + 1, n, jc, bdym1, bdy0, okAcc, out =>
    let nBins := uArr.size - 1
    let (okRow, row) := emitNormRow58 shLag p q a n nBins jc
    let (jn, bdyNext) := lagStepWeighted p q uArr a n jc bdym1 bdy0
    lagStreamLoop shLag p q uArr a rem (n + 1) jn bdy0 bdyNext (okAcc && okRow) (out.push row)

/-- Compute and certify the `count × 160` `58`-bit integer rows for `normLagBin (p / q) uArr a`
using a precomputed `expArr = expNegWeightedArr shLag p q uArr`. -/
def normLagOrderWithExp58 (shLag p q : Nat) (uArr : Array Nat) (expArr : Array (Int × Int))
    (a count : Nat) : Bool × Array (Array Int) :=
  let nPts := uArr.size
  let nBins := nPts - 1
  let okParams := decide (0 < p ∧ p ≤ q ∧ nBins ≤ 160)
  let fb := Array.ofFn fun (iIdx : Fin nPts) ↦ f0AndBdy0Weighted shLag p q uArr expArr a iIdx.val
  let j0 := Array.ofFn fun (iIdx : Fin nBins) ↦
    ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
  let bdy0 := Array.ofFn fun (iIdx : Fin nPts) ↦ (fb.getD iIdx.val ((0, 0), (0, 0))).2
  let bdym1 := Array.replicate nPts ((0 : Int), (0 : Int))
  let (okLoop, rows) :=
    lagStreamLoop shLag p q uArr a count 0 j0 bdym1 bdy0 true (Array.mkEmpty count)
  (okParams && okLoop, rows)

/-- Compute and certify `(ok, rows)` for a single angular order `a` and radial cutoff `count`. -/
def normLagOrder58 (shLag p q : Nat) (uArr : Array Nat) (a count : Nat) :
    Bool × Array (Array Int) :=
  let expArr := expNegWeightedArr shLag p q uArr
  normLagOrderWithExp58 shLag p q uArr expArr a count

/-- Compute and certify multiple `(a, count)` orders sharing one exponential table `expArr`. -/
def normLagMulti58 (shLag p q : Nat) (uArr : Array Nat) (orders : List (Nat × Nat)) :
    Bool × Array (Array (Array Int)) :=
  let expArr := expNegWeightedArr shLag p q uArr
  orders.foldl
    (fun (acc : Bool × Array (Array (Array Int))) (ac : Nat × Nat) ↦
      let (ok, rows) := normLagOrderWithExp58 shLag p q uArr expArr ac.1 ac.2
      (acc.1 && ok, acc.2.push rows))
    (true, #[])

end Grothe.Upper.Weighted.LaguerreKernel
