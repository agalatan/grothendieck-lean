import Grothe.Upper.Kernel.WideCellKernel
import Grothe.Upper.Kernel.SmoothedStages

set_option warningAsError true

/-!
# Closed-Form Rational-Chebyshev & Algebraic Unit-Disk Kernel (`CayleyCellKernel`)

Pure `Init` + `WideCellKernel` + `SmoothedStages` kernel supporting:
1. Closed-form rational-Chebyshev radial basis evaluator `evalChebBasis32` on dyadic midpoints
   `r_i = (u_i + u_{i+1}) / 512`:
   `φ_p(r) = (36 / (36 + r⁴)) · T_p((5 r - 6) / (5 r + 6))`;
2. Rank-`R` separable harmonic generator `evalRankHarm16` producing the 7 integer harmonic
   slices `(d0, a1, b1, a2, b2, a3, b3)` at scale `2¹⁶ = 65536`, certified by `harmBoundOK`
   (`|d0| + 2(|a1| + |b1| + |a2| + |b2| + |a3| + |b3|) ≤ 65536`);
3. Exact algebraic unit-disk polynomial expander `expandCayleyK1_64` computing the 36 Fourier
   slices (scale `2⁶⁴`, supported on `m ∈ {-11, …, +13}`) of
   `ph(z₁) · (1 + i Θ(w))² · (1 - Θ(w)²)` whose modulus on `S¹` is identically `|1 - Θ(w)⁴| ≤ 1`
   with zero Fejér–Riesz SOS witness and zero megabyte lookup tables;
4. Parametric 1280-bit `computeCayleySmoothedRowsK` feeding `lagTableDyad256_1280 uArr 18 kMax`
   and `modeOverlapsWideK` into 1280-bit smoothed-row assembly (`gammaCellsK`, `kBlocks1280`,
   `smoothedRows1280`), plus 32-bit (`2³²`, `CAP = 2⁶⁴`) `sosAllOKWide32` and `tigMuWideCheck32`
   for `WideTiger`.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper.Kernel.CayleyCell

open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell

/-! ### 1. Exact shift constants (`2³²`, `2⁴⁸`, `2⁶⁴`, `2²²⁴`) -/

def sh16 : Int := 65536
def sh32 : Int := (2 : Int) ^ 32
def sh48_c : Int := (2 : Int) ^ 48
def sh64_c : Int := (2 : Int) ^ 64
def sh224 : Int := (2 : Int) ^ 224
def sosCap32 : Int := (2 : Int) ^ 64
def c36_512_4 : Int := 36 * (512 ^ 4)

/-! ### 2. Closed-form rational-Chebyshev basis & rank-`R` harmonic evaluator -/

private def chebStepLoop (numU denU : Int) : Nat → Int → Int → Array Int → Array Int
  | 0, _, _, acc => acc
  | rem + 1, tPrev, tCur, acc =>
    let tNxt := (2 * numU * tCur) / denU - tPrev
    chebStepLoop numU denU rem tCur tNxt (acc.push tNxt)

/-- Evaluate `φ_p(r_i)` (`p < pMax`, `i < uArr.size - 1`) in `2³²` integer arithmetic. -/
def evalChebBasis32 (uArr : Array Nat) (pMax : Nat) : Array (Array Int) :=
  let nBins := uArr.size - 1
  let cols : Array (Array Int) := Array.ofFn fun (iIdx : Fin nBins) =>
    let i := iIdx.val
    let m : Int := Int.ofNat (uArr.getD i 0 + uArr.getD (i + 1) 0)
    let numU : Int := 5 * m - 3072
    let denU : Int := 5 * m + 3072
    let m2 := m * m
    let denEnv : Int := c36_512_4 + m2 * m2
    let tArr : Array Int :=
      if pMax == 0 then #[]
      else if pMax == 1 then #[sh32]
      else
        let t1 := (sh32 * numU) / denU
        chebStepLoop numU denU (pMax - 2) sh32 t1 #[sh32, t1]
    Array.ofFn fun (pIdx : Fin pMax) =>
      (tArr.getD pIdx.val 0 * c36_512_4) / denEnv
  Array.ofFn fun (pIdx : Fin pMax) =>
    Array.ofFn fun (iIdx : Fin nBins) =>
      (cols.getD iIdx.val #[]).getD pIdx.val 0

/-- Evaluate 7 harmonic slices `harm16[h][cell]` (`h < 7`, `cell < nBins²`) from full `pMax × pMax`
integer matrices `wMat32[h][p][q]` (zero SVD truncation error!). -/
def evalFullHarm16 (nBins pMax : Nat) (phi32 : Array (Array Int))
    (wMat32 : Array (Array (Array Int))) : Array (Array Int) :=
  Array.ofFn fun (hIdx : Fin 7) =>
    let wh := wMat32.getD hIdx.val #[]
    let mTmp : Array (Array Int) := Array.ofFn fun (pIdx : Fin pMax) =>
      let wp := wh.getD pIdx.val #[]
      Array.ofFn fun (jIdx : Fin nBins) =>
        let j := jIdx.val
        (sumInt pMax fun q => wp.getD q 0 * (phi32.getD q #[]).getD j 0) / sh32
    Array.ofFn fun (cIdx : Fin (nBins * nBins)) =>
      let i := cIdx.val / nBins
      let j := cIdx.val % nBins
      (sumInt pMax fun p =>
        (phi32.getD p #[]).getD i 0 * (mTmp.getD p #[]).getD j 0) / sh48_c

/-- Check `|d0| + 2(|a1| + |b1| + |a2| + |b2| + |a3| + |b3|) ≤ 65536` on every cell. -/
def harmBoundOK (nCells : Nat) (harm16 : Array (Array Int)) : Bool :=
  decide (harm16.size == 7) &&
    (List.range 7).all (fun h => decide ((harm16.getD h #[]).size == nCells)) &&
    (List.range nCells).all fun cell =>
      let d0 := (harm16.getD 0 #[]).getD cell 0
      let a1 := (harm16.getD 1 #[]).getD cell 0
      let b1 := (harm16.getD 2 #[]).getD cell 0
      let a2 := (harm16.getD 3 #[]).getD cell 0
      let b2 := (harm16.getD 4 #[]).getD cell 0
      let a3 := (harm16.getD 5 #[]).getD cell 0
      let b3 := (harm16.getD 6 #[]).getD cell 0
      let l1Nat := d0.natAbs +
        2 * (a1.natAbs + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs)
      decide (l1Nat ≤ 65536)

/-! ### 3. Exact 7-harmonic → 36-mode (`2⁶⁴`) algebraic unit-disk polynomial expansion -/

/-- Compute the 25 complex taps `(kr, ki)` (`v ∈ 0..24`) of `(65536 + i P)² (65536² - P²)` on one cell. -/
def expandCellK1_25 (d0 a1 b1 a2 b2 a3 b3 : Int) : Array (Int × Int) :=
  let pr : Array Int := #[a3, a2, a1, d0, a1, a2, a3]
  let pi : Array Int := #[b3, b2, b1, 0, -b1, -b2, -b3]
  let f12 : Array ((Int × Int) × (Int × Int)) := Array.ofFn fun (uIdx : Fin 13) =>
    let u := uIdx.val
    let sLo := if u ≤ 6 then 0 else u - 6
    let sHi := min 6 u
    let cnt := sHi + 1 - sLo
    let qr := sumInt cnt fun off =>
      let s := sLo + off
      let t := u - s
      pr.getD s 0 * pr.getD t 0 - pi.getD s 0 * pi.getD t 0
    let qi := sumInt cnt fun off =>
      let s := sLo + off
      let t := u - s
      pr.getD s 0 * pi.getD t 0 + pi.getD s 0 * pr.getD t 0
    let f2r := (if u == 6 then sh32 else 0) - qr
    let f2i := -qi
    let f1r := f2r + (if decide (3 ≤ u ∧ u ≤ 9) then -2 * sh16 * pi.getD (u - 3) 0 else 0)
    let f1i := f2i + (if decide (3 ≤ u ∧ u ≤ 9) then 2 * sh16 * pr.getD (u - 3) 0 else 0)
    ((f1r, f1i), (f2r, f2i))
  Array.ofFn fun (vIdx : Fin 25) =>
    let v := vIdx.val
    let uLo := if v ≤ 12 then 0 else v - 12
    let uHi := min 12 v
    let cnt := uHi + 1 - uLo
    let kr := sumInt cnt fun off =>
      let u := uLo + off
      let t := v - u
      let p1 := (f12.getD u ((0, 0), (0, 0))).1
      let p2 := (f12.getD t ((0, 0), (0, 0))).2
      p1.1 * p2.1 - p1.2 * p2.2
    let ki := sumInt cnt fun off =>
      let u := uLo + off
      let t := v - u
      let p1 := (f12.getD u ((0, 0), (0, 0))).1
      let p2 := (f12.getD t ((0, 0), (0, 0))).2
      p1.1 * p2.2 + p1.2 * p2.1
    (kr, ki)

/-- Expand `harm16` across `nCells` into `(creArr64, cimArr64)` of length `36 * nCells`
(`idxM = v + 6 ∈ 6..30`, zeros outside). -/
def expandCayleyK1_64 (nCells : Nat) (harm16 : Array (Array Int)) : Array Int × Array Int :=
  let h0 := harm16.getD 0 #[]
  let h1 := harm16.getD 1 #[]
  let h2 := harm16.getD 2 #[]
  let h3 := harm16.getD 3 #[]
  let h4 := harm16.getD 4 #[]
  let h5 := harm16.getD 5 #[]
  let h6 := harm16.getD 6 #[]
  let cellTaps : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    expandCellK1_25 (h0.getD c 0) (h1.getD c 0) (h2.getD c 0)
      (h3.getD c 0) (h4.getD c 0) (h5.getD c 0) (h6.getD c 0)
  let creArr := Array.ofFn fun (idx : Fin (36 * nCells)) =>
    let k := idx.val / nCells
    let c := idx.val % nCells
    if decide (6 ≤ k ∧ k ≤ 30) then
      ((cellTaps.getD c #[]).getD (k - 6) (0, 0)).1
    else 0
  let cimArr := Array.ofFn fun (idx : Fin (36 * nCells)) =>
    let k := idx.val / nCells
    let c := idx.val % nCells
    if decide (6 ≤ k ∧ k ≤ 30) then
      ((cellTaps.getD c #[]).getD (k - 6) (0, 0)).2
    else 0
  (creArr, cimArr)

/-! ### 4. 32-bit `WideTiger` RLE decoder and checkers -/

/-- 6-byte base-64 RLE decoder (`u < 2³⁵` decodes signed `u - 2³⁴`; `u ≥ 2³⁵` appends `u - 2³⁵ + 1` zeros)
for 32-bit (`2³²`) SOS witnesses. -/
private def decodeRLE32Loop (ba : ByteArray) (nTok : Nat) : Nat → Array Int → Array Int
  | 0, acc => acc
  | rem + 1, acc =>
    let idx := nTok - (rem + 1)
    let off := 6 * idx
    let b0 := decByte64 (ba.get! off)
    let b1 := decByte64 (ba.get! (off + 1))
    let b2 := decByte64 (ba.get! (off + 2))
    let b3 := decByte64 (ba.get! (off + 3))
    let b4 := decByte64 (ba.get! (off + 4))
    let b5 := decByte64 (ba.get! (off + 5))
    let u := b0 + (b1 <<< 6) + (b2 <<< 12) + (b3 <<< 18) + (b4 <<< 24) + (b5 <<< 30)
    if u < 34359738368 then
      decodeRLE32Loop ba nTok rem (acc.push ((Int.ofNat u) - 17179869184))
    else
      let runLen := u - 34359738368 + 1
      decodeRLE32Loop ba nTok rem (acc ++ Array.replicate runLen 0)

def decodeWideTable32 (expectedSize : Nat) (ss : List String) : Array Int :=
  ss.foldl (fun acc s =>
    let ba := s.toUTF8
    decodeRLE32Loop ba (ba.size / 6) (ba.size / 6) acc) (Array.mkEmpty expectedSize)

/-- 32-bit Fejér–Riesz SOS unit-disk check (`SH = 32`, `CAP = 2⁶⁴`). -/
def sosAllOKWide32 (nModes nCells : Nat) (creArr cimArr qreArr qimArr : Array Int) : Bool :=
  decide (creArr.size == nModes * nCells) &&
    decide (cimArr.size == nModes * nCells) &&
    decide (qreArr.size == nModes * nCells) &&
    decide (qimArr.size == nModes * nCells) &&
    (List.range nCells).all fun cell =>
      decide (sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap32)

/-- Compute 251 reflected moments `mu_0 .. mu_250` for 32-bit (`2³²`) `WideTiger`. -/
def computeTigMuWide32 (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) : Bool × List Ival :=
  let n1Bins := u1.size - 1
  let n2Bins := u2.size - 1
  let tbl1 := lagTableDyad256 u1 aMax
  let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 aMax
  let (widthOK, ov) :=
    modeOverlapsWide nModes mCenter n1Bins n2Bins aMax sh832 sh224 creArr cimArr tbl1 tbl2
  let boundsOK :=
    dyadEdges256OK u1 && dyadEdges256OK u2 &&
    (List.range nModes).all fun idxM =>
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      decide (mSigned.natAbs ≤ aMax ∧ (1 - mSigned).natAbs ≤ aMax)
  let muList := List.ofFn fun (kkIdx : Fin 251) =>
    let kk := kkIdx.val
    sumIval nModes fun idxM =>
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      let evenM : Bool := decide (mSigned % 2 == 0)
      if kk < k0 then zeroI
      else
        let mArr := ov.getD idxM #[]
        sumIval (kk - k0 + 1) fun n1 =>
          let n2 := kk - k0 - n1
          let (reIv, imIv) := (mArr.getD n1 #[]).getD n2 ((0, 0), (0, 0))
          let sr := sqIntIval reIv.1 reIv.2
          let si := sqIntIval imIv.1 imIv.2
          let na := Int.ofNat (risingFact n1 a)
          let nb := Int.ofNat (risingFact n2 b)
          let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
          if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩
  (boundsOK && widthOK, muList)

def tigMuWideCheck32 (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) : Bool :=
  let res := computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr
  res.1 && ivalListEq res.2 expected

theorem tigMuWideCheck32_iff (u1 u2 : Array Nat) (nModes mCenter aMax : Nat)
    (creArr cimArr : Array Int) (expected : List Ival) :
    tigMuWideCheck32 u1 u2 nModes mCenter aMax creArr cimArr expected = true ↔
      computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr = (true, expected) := by
  unfold tigMuWideCheck32
  cases computeTigMuWide32 u1 u2 nModes mCenter aMax creArr cimArr with
  | mk b l =>
    simp only [Bool.and_eq_true, ivalListEq_iff, Prod.mk.injEq]

/-! ### 5. Parametric 1280-bit (`dLag1280 = 2¹²⁸⁰`) `kMax` smoothed row evaluator (`kMax > 250`) -/

def dLag1280 : Int := (2 : Int) ^ 1280
def sh544_k : Int := (2 : Int) ^ 544
def sh640_k : Int := (2 : Int) ^ 640
def sh704_k : Int := (2 : Int) ^ 704
def sh752_k : Int := (2 : Int) ^ 752
def sh848_k : Int := (2 : Int) ^ 848

/-- Exact binomial table `binomArrK mMax[n][k] = n.choose k` for `0 ≤ k ≤ n ≤ mMax`. -/
def binomArrK (mMax : Nat) : Array (Array Nat) :=
  binomRowsLoop mMax #[1] #[#[1]]

/-- Rigorous 1280-bit interval enclosure of `exp(-u² / 65536)` for `u ≤ 1536` (`s ≤ 36`). -/
def expNegU256_1280 (u : Nat) : Int × Int :=
  if u == 0 then (dLag1280, dLag1280)
  else
    let sNum := Int.ofNat (u * u)
    let (termLast, acc) := expPosLoop256 sNum 480 1 (dLag1280, dLag1280) (dLag1280, dLag1280)
    let remHi := 2 * (-((-termLast.2 * sNum) / Int.ofNat (65536 * 481)))
    let accHi := acc.2 + remHi
    ((dLag1280 * dLag1280) / accHi, -((-(dLag1280 * dLag1280)) / acc.1))

def expNegArr256_1280 (uArr : Array Nat) : Array (Int × Int) :=
  Array.ofFn fun (idx : Fin uArr.size) => expNegU256_1280 (uArr.getD idx.val 0)

/-- Full 1280-bit Laguerre cell table `I_tilde[a][n][i]` for `a ≤ aMax`, `n ≤ kMax`, `i < nBins`. -/
def lagTableDyad256_1280 (uArr : Array Nat) (aMax kMax : Nat) :
    Array (Array (Array (Int × Int))) :=
  let expArr := expNegArr256_1280 uArr
  let nPts := uArr.size
  let nBins := nPts - 1
  Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
    let a := aIdx.val
    let fb := Array.ofFn fun (iIdx : Fin nPts) => f0AndBdy0_256 uArr expArr a iIdx.val
    let j0 := Array.ofFn fun (iIdx : Fin nBins) =>
      ivSubL (fb.getD (iIdx.val + 1) ((0, 0), (0, 0))).1 (fb.getD iIdx.val ((0, 0), (0, 0))).1
    let bdy0 := Array.ofFn fun (iIdx : Fin nPts) => (fb.getD iIdx.val ((0, 0), (0, 0))).2
    let bdym1 := Array.replicate nPts (0, 0)
    lagRecLoop256 uArr a kMax 0 j0 bdym1 bdy0 #[j0]

def extractMidTableK (kMax nBins aMax : Nat) (shLag : Int)
    (tbl : Array (Array (Array (Int × Int)))) :
    Bool × Array (Array (Array Int × Int)) :=
  let p : Array (Array (Bool × Array Int × Int)) :=
    Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
      let ta := tbl.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin (kMax + 1)) =>
        let row := ta.getD nIdx.val #[]
        let mRow : Array (Bool × Int) := Array.ofFn fun (iIdx : Fin nBins) =>
          toMid (row.getD iIdx.val (0, 0)) shLag
        let okRow := (List.range nBins).all fun i => (mRow.getD i (false, 0)).1
        let ints := Array.ofFn fun (iIdx : Fin nBins) => (mRow.getD iIdx.val (false, 0)).2
        let sAbs := sumInt nBins fun i => Int.ofNat (ints.getD i 0).natAbs
        (okRow, ints, sAbs)
  let okAll := (List.range (aMax + 1)).all fun a =>
    (List.range (kMax + 1)).all fun n => ((p.getD a #[]).getD n (false, #[], 0)).1
  let mids := Array.ofFn fun (aIdx : Fin (aMax + 1)) =>
    Array.ofFn fun (nIdx : Fin (kMax + 1)) =>
      ((p.getD aIdx.val #[]).getD nIdx.val (false, #[], 0)).2
  (okAll, mids)

def modeOverlapsWideK (kMax nModes mCenter n1Bins n2Bins aMax : Nat) (shLag shDot : Int)
    (creArr cimArr : Array Int)
    (tbl1 tbl2 : Array (Array (Array (Int × Int)))) :
    Bool × Array (Array (Array ((Int × Int) × (Int × Int)))) :=
  let nCells := n1Bins * n2Bins
  let (ok1, mids1) := extractMidTableK kMax n1Bins aMax shLag tbl1
  let (ok2, mids2) := extractMidTableK kMax n2Bins aMax shLag tbl2
  let out : Array (Array (Array ((Int × Int) × (Int × Int)))) :=
    Array.ofFn fun (mIdx : Fin nModes) =>
      let idxM := mIdx.val
      let mSigned : Int := Int.ofNat idxM - Int.ofNat mCenter
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      if kMax < k0 then #[]
      else
        let nr := kMax - k0
        let maRows := mids1.getD a #[]
        let mbRows := mids2.getD b #[]
        let gRe : Array (Array Int) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let ma := (maRows.getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2Bins) =>
            let j := jIdx.val
            sumInt n1Bins fun i =>
              mulSkipZero (getWideCoeff nCells creArr idxM (n2Bins * i + j)) (ma.getD i 0)
        let gIm : Array (Array Int) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let ma := (maRows.getD n1Idx.val (#[], 0)).1
          Array.ofFn fun (jIdx : Fin n2Bins) =>
            let j := jIdx.val
            sumInt n1Bins fun i =>
              mulSkipZero (getWideCoeff nCells cimArr idxM (n2Bins * i + j)) (ma.getD i 0)
        let sumCre :=
          sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells creArr idxM cell).natAbs
        let sumCim :=
          sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells cimArr idxM cell).natAbs
        let maxCre := maxAbsInt nCells fun cell => getWideCoeff nCells creArr idxM cell
        let maxCim := maxAbsInt nCells fun cell => getWideCoeff nCells cimArr idxM cell
        Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
          let n1 := n1Idx.val
          let sma := (maRows.getD n1 (#[], 0)).2
          let grRow := gRe.getD n1 #[]
          let giRow := gIm.getD n1 #[]
          Array.ofFn fun (n2Idx : Fin (nr + 1 - n1)) =>
            let n2 := n2Idx.val
            let smb := (mbRows.getD n2 (#[], 0)).2
            let mb := (mbRows.getD n2 (#[], 0)).1
            let pre := sumInt n2Bins fun j => mulSkipZero (grRow.getD j 0) (mb.getD j 0)
            let pim := sumInt n2Bins fun j => mulSkipZero (giRow.getD j 0) (mb.getD j 0)
            let errRe := maxCre * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCre
            let errIm := maxCim * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCim
            (ivDivPosL (pre - errRe, pre + errRe) shDot,
             ivDivPosL (pim - errIm, pim + errIm) shDot)
  (ok1 && ok2, out)

def gammaCellsK (kMax : Nat) (binom : Array (Array Nat)) (ov : OverlapBox) : GammaCells :=
  Array.ofFn fun (mIdx : Fin 36) =>
    let idxM := mIdx.val
    let mSigned : Int := Int.ofNat idxM - 17
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    if kMax < k0 then #[]
    else
      let nr := kMax - k0
      Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
        let n1 := n1Idx.val
        Array.ofFn fun (n2Idx : Fin (nr + 1 - n1)) =>
          gammaCell binom ov idxM n1 n2Idx.val

def gammaOKK (kMax : Nat) (gAndOk : GammaCells) : Bool :=
  (List.range 36).all fun idxM =>
    let mSigned : Int := Int.ofNat idxM - 17
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    if kMax < k0 then true
    else
      let nr := kMax - k0
      (List.range (nr + 1)).all fun n1 =>
        (List.range (nr + 1 - n1)).all fun n2 =>
          (((gAndOk.getD idxM #[]).getD n1 #[]).getD n2 (false, 0, 0)).1

def gammaMidsK (kMax : Nat) (gAndOk : GammaCells) : GammaMids :=
  Array.ofFn fun (mIdx : Fin 36) =>
    let idxM := mIdx.val
    let mSigned : Int := Int.ofNat idxM - 17
    let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
    if kMax < k0 then #[]
    else
      let nr := kMax - k0
      Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
        let n1 := n1Idx.val
        Array.ofFn fun (n2Idx : Fin (nr + 1 - n1)) =>
          (((gAndOk.getD idxM #[]).getD n1 #[]).getD n2Idx.val (false, 0, 0)).2

/-- 1280-bit enclosure table `bTable1280K kMax[b][a][j]` covering `b ≤ (2 kMax + 1)/3` and
`a ≤ kMax + 1 - b`. -/
def bTable1280K (kMax : Nat) (u0N u1N v0N v1N denM : Int) :
    Array (Array (Array (Int × Int))) :=
  let mw := (2 * kMax + 1) / 3
  let row0s := bRowsLoop v0N v1N denM mw #[(dLag1280, dLag1280)] #[#[(dLag1280, dLag1280)]]
  Array.ofFn fun (bIdx : Fin (mw + 1)) =>
    let b := bIdx.val
    let base := row0s.getD b #[]
    bRowsLoop u0N u1N denM (kMax + 1 - b) base #[base]

/-- Extract `(allWidthOK, rows640, rows528)` from `bTable1280K kMax`. -/
def extractBMids1280K (kMax : Nat) (bt : Array (Array (Array (Int × Int)))) :
    Bool × MidTable × MidTable :=
  let mw := (2 * kMax + 1) / 3
  let pHi : Array (Array (Bool × Array Int × Int)) :=
    Array.ofFn fun (bIdx : Fin (mw + 1)) =>
      let b := bIdx.val
      let tb := bt.getD b #[]
      Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
        let a := aIdx.val
        let d := a + b
        let row := tb.getD a #[]
        let mr := Array.ofFn fun (jIdx : Fin (d + 1)) => toMid (row.getD jIdx.val (0, 0)) sh640_k
        let ok := (List.range (d + 1)).all fun j => (mr.getD j (false, 0)).1
        let ints := Array.ofFn fun (jIdx : Fin (d + 1)) => (mr.getD jIdx.val (false, 0)).2
        let sa := sumInt (d + 1) fun j => Int.ofNat (ints.getD j 0).natAbs
        (ok, ints, sa)
  let pLo : Array (Array (Bool × Array Int × Int)) :=
    Array.ofFn fun (bIdx : Fin (mw + 1)) =>
      let b := bIdx.val
      let tb := bt.getD b #[]
      Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
        let a := aIdx.val
        let d := a + b
        let row := tb.getD a #[]
        let mr := Array.ofFn fun (jIdx : Fin (d + 1)) => toMid (row.getD jIdx.val (0, 0)) sh752_k
        let ok := (List.range (d + 1)).all fun j => (mr.getD j (false, 0)).1
        let ints := Array.ofFn fun (jIdx : Fin (d + 1)) => (mr.getD jIdx.val (false, 0)).2
        let sa := sumInt (d + 1) fun j => Int.ofNat (ints.getD j 0).natAbs
        (ok, ints, sa)
  let okHi := (List.range (mw + 1)).all fun b =>
    (List.range (kMax + 2 - b)).all fun a => ((pHi.getD b #[]).getD a (false, #[], 0)).1
  let okLo := (List.range (mw + 1)).all fun b =>
    (List.range (kMax + 2 - b)).all fun a => ((pLo.getD b #[]).getD a (false, #[], 0)).1
  let mHi := Array.ofFn fun (bIdx : Fin (mw + 1)) =>
    let b := bIdx.val
    Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
      ((pHi.getD b #[]).getD aIdx.val (false, #[], 0)).2
  let mLo := Array.ofFn fun (bIdx : Fin (mw + 1)) =>
    let b := bIdx.val
    Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
      ((pLo.getD b #[]).getD aIdx.val (false, #[], 0)).2
  (okHi && okLo, mHi, mLo)

def dotCells1280 (gMid : GammaMids) (k : Nat) (sgRe sgIm b2Row : Array Int) (sb2 : Int) :
    Array (Bool × Int × Int) :=
  Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    let j1 := j1Idx.val
    let dotRe := sumInt (k + 1) fun j2 =>
      mulSkipZero (gLookup704 gMid k j1 j2).1 (b2Row.getD j2 0)
    let dotIm := sumInt (k + 1) fun j2 =>
      mulSkipZero (gLookup704 gMid k j1 j2).2 (b2Row.getD j2 0)
    let errRe := sgRe.getD j1 0 + sb2 + Int.ofNat (k + 1)
    let errIm := sgIm.getD j1 0 + sb2 + Int.ofNat (k + 1)
    let mr := toMid (dotRe - errRe, dotRe + errRe) sh752_k
    let mi := toMid (dotIm - errIm, dotIm + errIm) sh752_k
    (mr.1 && mi.1, mr.2, mi.2)

def qBlock1280 (gMid : GammaMids) (bMidHi : MidTable) (k q2 : Nat) (sgRe sgIm : Array Int) :
    QBlock :=
  let q1 := k - q2
  let (b2Row, sb2) := (bMidHi.getD q2 #[]).getD q1 (#[], 0)
  let t1Cells := dotCells1280 gMid k sgRe sgIm b2Row sb2
  let okQ2 := (List.range (k + 2)).all fun j1 => (t1Cells.getD j1 (false, 0, 0)).1
  let rArr := Array.ofFn fun (j1Idx : Fin (k + 2)) => (t1Cells.getD j1Idx.val (false, 0, 0)).2.1
  let iArr := Array.ofFn fun (j1Idx : Fin (k + 2)) => (t1Cells.getD j1Idx.val (false, 0, 0)).2.2
  let srAbs := sumInt (k + 2) fun j1 => Int.ofNat (rArr.getD j1 0).natAbs
  let siAbs := sumInt (k + 2) fun j1 => Int.ofNat (iArr.getD j1 0).natAbs
  (okQ2, (rArr, srAbs), (iArr, siAbs))

def kBlock1280 (kMax : Nat) (gMid : GammaMids) (bMidHi : MidTable) (k : Nat) : KBlock :=
  let mw := (2 * kMax + 1) / 3
  let maxD2 := min mw (kMax - k)
  let sgRe : Array Int := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gMid k j1Idx.val j2).1.natAbs
  let sgIm : Array Int := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gMid k j1Idx.val j2).2.natAbs
  let rowsQ2 : Array QBlock :=
    Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
      qBlock1280 gMid bMidHi k q2Idx.val sgRe sgIm
  let okK := (List.range (maxD2 + 1)).all fun q2 =>
    (rowsQ2.getD q2 (false, (#[], 0), (#[], 0))).1
  let reQ2 := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
    (rowsQ2.getD q2Idx.val (false, (#[], 0), (#[], 0))).2.1
  let imQ2 := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
    (rowsQ2.getD q2Idx.val (false, (#[], 0), (#[], 0))).2.2
  (okK, reQ2, imQ2)

def kBlocks1280 (kMax : Nat) (gMid : GammaMids) (bMidHi : MidTable) : Array KBlock :=
  Array.ofFn fun (k : Fin (kMax + 1)) => kBlock1280 kMax gMid bMidHi k.val

def smoothedTerm1280 (binom : Array (Array Nat)) (bMidLo : MidTable) (reQ2 imQ2 : Array MidRow)
    (k d2 p2 : Nat) : Ival :=
  let q2 := d2 - p2
  if decide (p2 ≤ k + 1 ∧ q2 ≤ k) then
    let p1 := k + 1 - p2
    let q1 := k - q2
    let (b1Row, sb1) := (bMidLo.getD p2 #[]).getD p1 (#[], 0)
    let (t1Re, stRe) := reQ2.getD q2 (#[], 0)
    let (t1Im, stIm) := imQ2.getD q2 (#[], 0)
    let dotRe := sumInt (k + 2) fun j1 => b1Row.getD j1 0 * t1Re.getD j1 0
    let dotIm := sumInt (k + 2) fun j1 => b1Row.getD j1 0 * t1Im.getD j1 0
    let errRe := sb1 + stRe + Int.ofNat (k + 2)
    let errIm := sb1 + stIm + Int.ofNat (k + 2)
    let cRe := ivDivPosL (dotRe - errRe, dotRe + errRe) sh640_k
    let cIm := ivDivPosL (dotIm - errIm, dotIm + errIm) sh640_k
    let sr := sqIntIval cRe.1 cRe.2
    let si := sqIntIval cIm.1 cIm.2
    let binomProd : Int :=
      Int.ofNat (getBinom binom (k + 1) p1 * getBinom binom k q1)
    let numLo := (sr.1 + si.1) * binomProd
    let numHi := (sr.2 + si.2) * binomProd
    let vIv := ivDivPosL (numLo, numHi) (Int.ofNat (k + 1) * sh704_k)
    ⟨vIv.1, vIv.2⟩
  else zeroI

def smoothedRowEntry1280 (binom : Array (Array Nat)) (bMidLo : MidTable) (kData : Array KBlock)
    (d1 d2 : Nat) : Nat × Ival :=
  let k := (d1 + d2 - 1) / 2
  let (_, reQ2, imQ2) := kData.getD k (false, #[], #[])
  (d1, sumIval (d2 + 1) (smoothedTerm1280 binom bMidLo reQ2 imQ2 k d2))

def smoothedRows1280 (kMax : Nat) (binom : Array (Array Nat)) (bMidLo : MidTable)
    (kData : Array KBlock) : List RowI :=
  let nTot := 2 * kMax + 1
  let mw := nTot / 3
  List.ofFn fun (m : Fin (mw + 1)) =>
    let d2 := m.val
    let start := 1 - d2 % 2
    (d2, List.ofFn fun (t : Fin ((nTot - 3 * d2 - start) / 2 + 1)) =>
      smoothedRowEntry1280 binom bMidLo kData (start + 2 * t.val) d2)

/-- Compute `(allOK, rows)` enclosing `energy (toLp (smoothMap ct st se ce fCayley))` on
`headIdx (2 * kMax + 1)` using 1280-bit intermediate arithmetic. -/
def computeCayleySmoothedRowsK (kMax : Nat) (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se _ce ehyp : Nat) : Bool × List RowI :=
  let nBins := uArr.size - 1
  let nCells := nBins * nBins
  let binom := binomArrK (kMax + 1)
  let tbl := lagTableDyad256_1280 uArr 18 kMax
  let pair := expandCayleyK1_64 nCells harm16
  let (lagOK, ov688) :=
    modeOverlapsWideK kMax 36 17 nBins nBins 18 sh544_k sh848_k pair.1 pair.2 tbl tbl
  let g := gammaCellsK kMax binom ov688
  let gm := gammaMidsK kMax g
  let denM : Int := Int.ofNat (ehyp * chyp)
  let u0N : Int := Int.ofNat (ehyp * cn)
  let u1N : Int := -(Int.ofNat (se * sn))
  let v0N : Int := Int.ofNat (ehyp * sn)
  let v1N : Int := Int.ofNat (se * cn)
  let (bOK, bMid640, bMid528) := extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM)
  let ks := kBlocks1280 kMax gm bMid640
  let rows := smoothedRows1280 kMax binom bMid528 ks
  let ok := (List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1
  let meshOK := dyadEdges256OK uArr && harmBoundOK nCells harm16
  (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) && meshOK && lagOK &&
      gammaOKK kMax g && bOK && ok,
    rows)

def cayleySmoothedRowsCheckK (kMax : Nat) (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se ce ehyp : Nat) (expected : List RowI) : Bool :=
  let res := computeCayleySmoothedRowsK kMax uArr harm16 cn sn chyp se ce ehyp
  res.1 && rowListEq res.2 expected

theorem cayleySmoothedRowsCheckK_iff (kMax : Nat) (uArr : Array Nat) (harm16 : Array (Array Int))
    (cn sn chyp se ce ehyp : Nat) (expected : List RowI) :
    cayleySmoothedRowsCheckK kMax uArr harm16 cn sn chyp se ce ehyp expected = true ↔
      computeCayleySmoothedRowsK kMax uArr harm16 cn sn chyp se ce ehyp = (true, expected) := by
  unfold cayleySmoothedRowsCheckK
  cases computeCayleySmoothedRowsK kMax uArr harm16 cn sn chyp se ce ehyp with
  | mk b l =>
    simp only [Bool.and_eq_true, rowListEq_iff, Prod.mk.injEq]

/-! ### 6. 22-bit 4-sine algebraic Cayley & 15-bit 3-harmonic phase-corrected `WideTiger` -/

def sh15_c : Int := 32768
def sh22_c : Int := 4194304
def sh44_c : Int := (2 : Int) ^ 44
def sh270 : Int := (2 : Int) ^ 270
def sh872_k : Int := (2 : Int) ^ 872

private def cumsum2DRowLoop (n2 : Nat) (deltas : Array Int) (base : Nat) :
    Nat → Int → Array Int → Array Int → Array Int × Array Int
  | 0, _, col, acc => (col, acc)
  | rem + 1, rowAcc, col, acc =>
    let j := n2 - (rem + 1)
    let rowNxt := rowAcc + deltas.getD (base + j) 0
    let colNxt := col.getD j 0 + rowNxt
    cumsum2DRowLoop n2 deltas base rem rowNxt (col.set! j colNxt) (acc.push colNxt)

private def cumsum2DLoop (n1 n2 : Nat) (deltas : Array Int) (blockOff : Nat) :
    Nat → Array Int → Array Int → Array Int
  | 0, _, acc => acc
  | rem + 1, col, acc =>
    let i := n1 - (rem + 1)
    let (col', acc') := cumsum2DRowLoop n2 deltas (blockOff + i * n2) n2 0 col acc
    cumsum2DLoop n1 n2 deltas blockOff rem col' acc'

/-- Reconstruct `nBlocks` flat `n1 × n2` integer grids from RLE32 mixed first differences. -/
def decodeCumsumBlocks (nBlocks n1 n2 : Nat) (ss : List String) : Array (Array Int) :=
  let nCells := n1 * n2
  let deltas := decodeWideTable32 (nBlocks * nCells) ss
  Array.ofFn fun (bIdx : Fin nBlocks) =>
    cumsum2DLoop n1 n2 deltas (bIdx.val * nCells) n1
      (Array.replicate n2 0) (Array.mkEmpty nCells)

/-- Check `10 * (|s1| + |s2| + |s3| + |s4|) ≤ 2²²` (`4194304`) on every cell `c < nCells`. -/
def sine4BoundOK (nCells : Nat) (sArr : Array (Array Int)) : Bool :=
  decide (sArr.size == 4) &&
    (List.range 4).all (fun h => decide ((sArr.getD h #[]).size == nCells)) &&
    (List.range nCells).all fun cell =>
      let s1 := (sArr.getD 0 #[]).getD cell 0
      let s2 := (sArr.getD 1 #[]).getD cell 0
      let s3 := (sArr.getD 2 #[]).getD cell 0
      let s4 := (sArr.getD 3 #[]).getD cell 0
      let l1Nat := 10 * (s1.natAbs + s2.natAbs + s3.natAbs + s4.natAbs)
      decide (l1Nat ≤ 4194304)

/-- Compute the 33 purely real taps (`v ∈ 0..32`, scale `2⁸⁸`) of the sixth-order-loss quartic
disk polynomial `D⁴ w¹⁶ + 10 D³ w¹² U + 50 D² w⁸ U² + 150 D w⁴ U³ + 250 U⁴`
(`= (D² w⁸ + 5 D w⁴ U + 15 U²)² + (5 U²)(5 U² - D² w⁸)`, `D = 2²²`)
where `U(w) = ∑_{r=1}^4 s_r (w^{4+r} - w^{4-r})`. -/
def expandCellSine4_33 (s1 s2 s3 s4 : Int) : Array Int :=
  let uArr9 : Array Int := #[-s4, -s3, -s2, -s1, 0, s1, s2, s3, s4]
  let f12 : Array (Int × (Int × Int)) := Array.ofFn fun (uIdx : Fin 17) =>
    let u := uIdx.val
    let sLo := if u ≤ 8 then 0 else u - 8
    let sHi := min 8 u
    let cnt := sHi + 1 - sLo
    let q := sumInt cnt fun off =>
      let s := sLo + off
      let t := u - s
      uArr9.getD s 0 * uArr9.getD t 0
    let d8 := if u == 8 then sh44_c else 0
    let lin := if decide (4 ≤ u ∧ u ≤ 12) then 5 * sh22_c * uArr9.getD (u - 4) 0 else 0
    (d8 + lin + 15 * q, (5 * q, 5 * q - d8))
  Array.ofFn fun (vIdx : Fin 33) =>
    let v := vIdx.val
    let uLo := if v ≤ 16 then 0 else v - 16
    let uHi := min 16 v
    let cnt := uHi + 1 - uLo
    sumInt cnt fun off =>
      let u := uLo + off
      let t := v - u
      let lu := f12.getD u (0, (0, 0))
      let rt := f12.getD t (0, (0, 0))
      lu.1 * rt.1 + lu.2.1 * rt.2.2

/-- Expand 22-bit 4-sine `sArr` across `nCells` into `(creArr88, cimArr88)` of length `36 * nCells`
(`idxM = v + 2 ∈ 2..34`, `cimArr88 ≡ 0`). -/
def expandCayleySine4_88 (nCells : Nat) (sArr : Array (Array Int)) : Array Int × Array Int :=
  let h0 := sArr.getD 0 #[]
  let h1 := sArr.getD 1 #[]
  let h2 := sArr.getD 2 #[]
  let h3 := sArr.getD 3 #[]
  let cellTaps : Array (Array Int) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    expandCellSine4_33 (h0.getD c 0) (h1.getD c 0) (h2.getD c 0) (h3.getD c 0)
  let creArr := Array.ofFn fun (idx : Fin (36 * nCells)) =>
    let k := idx.val / nCells
    let c := idx.val % nCells
    if decide (2 ≤ k ∧ k ≤ 34) then
      (cellTaps.getD c #[]).getD (k - 2) 0
    else 0
  let cimArr := Array.replicate (36 * nCells) 0
  (creArr, cimArr)

/-- 1280-bit parametric-`kMax` smoothed row evaluator for the 22-bit 4-sine Cayley map. -/
def computeCayleySine4SmoothedRowsK (kMax : Nat) (uArr : Array Nat) (sArr : Array (Array Int))
    (cn sn chyp se _ce ehyp : Nat) : Bool × List RowI :=
  let nBins := uArr.size - 1
  let nCells := nBins * nBins
  let binom := binomArrK (kMax + 1)
  let tbl := lagTableDyad256_1280 uArr 18 kMax
  let pair := expandCayleySine4_88 nCells sArr
  let (lagOK, ov688) :=
    modeOverlapsWideK kMax 36 17 nBins nBins 18 sh544_k sh872_k pair.1 pair.2 tbl tbl
  let g := gammaCellsK kMax binom ov688
  let gm := gammaMidsK kMax g
  let denM : Int := Int.ofNat (ehyp * chyp)
  let u0N : Int := Int.ofNat (ehyp * cn)
  let u1N : Int := -(Int.ofNat (se * sn))
  let v0N : Int := Int.ofNat (ehyp * sn)
  let v1N : Int := Int.ofNat (se * cn)
  let (bOK, bMid640, bMid528) := extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM)
  let ks := kBlocks1280 kMax gm bMid640
  let rows := smoothedRows1280 kMax binom bMid528 ks
  let ok := (List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1
  let meshOK := dyadEdges256OK uArr && sine4BoundOK nCells sArr
  (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) && meshOK && lagOK &&
      gammaOKK kMax g && bOK && ok,
    rows)

def cayleySine4SmoothedRowsCheckK (kMax : Nat) (uArr : Array Nat) (sArr : Array (Array Int))
    (cn sn chyp se ce ehyp : Nat) (expected : List RowI) : Bool :=
  let res := computeCayleySine4SmoothedRowsK kMax uArr sArr cn sn chyp se ce ehyp
  res.1 && rowListEq res.2 expected

theorem cayleySine4SmoothedRowsCheckK_iff (kMax : Nat) (uArr : Array Nat)
    (sArr : Array (Array Int)) (cn sn chyp se ce ehyp : Nat) (expected : List RowI) :
    cayleySine4SmoothedRowsCheckK kMax uArr sArr cn sn chyp se ce ehyp expected = true ↔
      computeCayleySine4SmoothedRowsK kMax uArr sArr cn sn chyp se ce ehyp = (true, expected) := by
  unfold cayleySine4SmoothedRowsCheckK
  cases computeCayleySine4SmoothedRowsK kMax uArr sArr cn sn chyp se ce ehyp with
  | mk b l =>
    simp only [Bool.and_eq_true, rowListEq_iff, Prod.mk.injEq]

/-- Check `|d0| + 2(|a1| + |b1| + |a2| + |b2| + |a3| + |b3|) ≤ 32768` (`2¹⁵`) on every cell. -/
def phase3BoundOK (nCells : Nat) (ph15 : Array (Array Int)) : Bool :=
  decide (ph15.size == 7) &&
    (List.range 7).all (fun h => decide ((ph15.getD h #[]).size == nCells)) &&
    (List.range nCells).all fun cell =>
      let d0 := (ph15.getD 0 #[]).getD cell 0
      let a1 := (ph15.getD 1 #[]).getD cell 0
      let b1 := (ph15.getD 2 #[]).getD cell 0
      let a2 := (ph15.getD 3 #[]).getD cell 0
      let b2 := (ph15.getD 4 #[]).getD cell 0
      let a3 := (ph15.getD 5 #[]).getD cell 0
      let b3 := (ph15.getD 6 #[]).getD cell 0
      let l1Nat := d0.natAbs +
        2 * (a1.natAbs + b1.natAbs + a2.natAbs + b2.natAbs + a3.natAbs + b3.natAbs)
      decide (l1Nat ≤ 32768)

/-- Compute the 19 complex taps (`v ∈ 0..18`, scale `2 · (2¹⁵)³ = 2⁴⁶`) of
`(32768 + U)(2 · 32768² + U²)` where `U = i · w³ · θ_int`. -/
def expandCellPhase19 (d0 a1 b1 a2 b2 a3 b3 : Int) : Array (Int × Int) :=
  let ur : Array Int := #[b3, b2, b1, 0, -b1, -b2, -b3]
  let ui : Array Int := #[a3, a2, a1, d0, a1, a2, a3]
  let ur' : Array Int := #[b3, b2, b1, sh15_c, -b1, -b2, -b3]
  let vp : Array (Int × Int) := Array.ofFn fun (tIdx : Fin 13) =>
    let t := tIdx.val
    let sLo := if t ≤ 6 then 0 else t - 6
    let sHi := min 6 t
    let cnt := sHi + 1 - sLo
    let qr := sumInt cnt fun off =>
      let s := sLo + off
      let r := t - s
      ur.getD s 0 * ur.getD r 0 - ui.getD s 0 * ui.getD r 0
    let qi := sumInt cnt fun off =>
      let s := sLo + off
      let r := t - s
      ur.getD s 0 * ui.getD r 0 + ui.getD s 0 * ur.getD r 0
    ((if t == 6 then 2 * sh15_c * sh15_c else 0) + qr, qi)
  Array.ofFn fun (vIdx : Fin 19) =>
    let v := vIdx.val
    let sLo := if v ≤ 12 then 0 else v - 12
    let sHi := min 6 v
    let cnt := sHi + 1 - sLo
    let kr := sumInt cnt fun off =>
      let s := sLo + off
      let t := v - s
      let p2 := vp.getD t (0, 0)
      ur'.getD s 0 * p2.1 - ui.getD s 0 * p2.2
    let ki := sumInt cnt fun off =>
      let s := sLo + off
      let t := v - s
      let p2 := vp.getD t (0, 0)
      ur'.getD s 0 * p2.2 + ui.getD s 0 * p2.1
    (kr, ki)

/-- Multiply 64-mode `(cre32, cim32)` (`mCenter = 31`, scale `2³²`) by 19-mode `expandCellPhase19`
(`center = 9`, scale `2⁴⁶`) across `nCells`, giving 82-mode `(cre78, cim78)` (`mCenter = 40`). -/
def expandWidePhase78 (nCells : Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) : Array Int × Array Int :=
  let p0 := ph15.getD 0 #[]
  let p1 := ph15.getD 1 #[]
  let p2 := ph15.getD 2 #[]
  let p3 := ph15.getD 3 #[]
  let p4 := ph15.getD 4 #[]
  let p5 := ph15.getD 5 #[]
  let p6 := ph15.getD 6 #[]
  let facCells : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    expandCellPhase19 (p0.getD c 0) (p1.getD c 0) (p2.getD c 0)
      (p3.getD c 0) (p4.getD c 0) (p5.getD c 0) (p6.getD c 0)
  let prodCells : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    let fac := facCells.getD c #[]
    Array.ofFn fun (mIdx : Fin 82) =>
      let m := mIdx.val
      let sLo := if m ≤ 63 then 0 else m - 63
      let sHi := min 18 m
      let cnt := sHi + 1 - sLo
      let pr := sumInt cnt fun off =>
        let s := sLo + off
        let t := m - s
        let f := fac.getD s (0, 0)
        let zr := getWideCoeff nCells cre32 t c
        let zi := getWideCoeff nCells cim32 t c
        mulSkipZero f.1 zr - mulSkipZero f.2 zi
      let pi := sumInt cnt fun off =>
        let s := sLo + off
        let t := m - s
        let f := fac.getD s (0, 0)
        let zr := getWideCoeff nCells cre32 t c
        let zi := getWideCoeff nCells cim32 t c
        mulSkipZero f.1 zi + mulSkipZero f.2 zr
      (pr, pi)
  let cre78 := Array.ofFn fun (idx : Fin (82 * nCells)) =>
    let m := idx.val / nCells
    let c := idx.val % nCells
    ((prodCells.getD c #[]).getD m (0, 0)).1
  let cim78 := Array.ofFn fun (idx : Fin (82 * nCells)) =>
    let m := idx.val / nCells
    let c := idx.val % nCells
    ((prodCells.getD c #[]).getD m (0, 0)).2
  (cre78, cim78)

/-- Compute `(allOK, muList)` enclosing `muTigWideOf78` (`82` modes, `mCenter = 40`,
`aMax = 41`). -/
def computeTigMuWide78 (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) : Bool × List Ival :=
  let n1Bins := u1.size - 1
  let n2Bins := u2.size - 1
  let nCells := n1Bins * n2Bins
  let pair78 := expandWidePhase78 nCells cre32 cim32 ph15
  let tbl1 := lagTableDyad256 u1 41
  let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 41
  let (widthOK, ov) :=
    modeOverlapsWide 82 40 n1Bins n2Bins 41 sh832 sh270 pair78.1 pair78.2 tbl1 tbl2
  let boundsOK :=
    dyadEdges256OK u1 && dyadEdges256OK u2 && phase3BoundOK nCells ph15
  let muList := List.ofFn fun (kkIdx : Fin 251) =>
    let kk := kkIdx.val
    sumIval 82 fun idxM =>
      let mSigned : Int := Int.ofNat idxM - 40
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      let evenM : Bool := decide (mSigned % 2 == 0)
      if kk < k0 then zeroI
      else
        let mArr := ov.getD idxM #[]
        sumIval (kk - k0 + 1) fun n1 =>
          let n2 := kk - k0 - n1
          let (reIv, imIv) := (mArr.getD n1 #[]).getD n2 ((0, 0), (0, 0))
          let sr := sqIntIval reIv.1 reIv.2
          let si := sqIntIval imIv.1 imIv.2
          let na := Int.ofNat (risingFact n1 a)
          let nb := Int.ofNat (risingFact n2 b)
          let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
          if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩
  (boundsOK && widthOK, muList)

def tigMuWideCheck78 (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (expected : List Ival) : Bool :=
  let res := computeTigMuWide78 u1 u2 cre32 cim32 ph15
  res.1 && ivalListEq res.2 expected

theorem tigMuWideCheck78_iff (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (expected : List Ival) :
    tigMuWideCheck78 u1 u2 cre32 cim32 ph15 expected = true ↔
      computeTigMuWide78 u1 u2 cre32 cim32 ph15 = (true, expected) := by
  unfold tigMuWideCheck78
  cases computeTigMuWide78 u1 u2 cre32 cim32 ph15 with
  | mk b l =>
    simp only [Bool.and_eq_true, ivalListEq_iff, Prod.mk.injEq]

end Grothe.Upper.Kernel.CayleyCell
