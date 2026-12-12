import Grothe.Upper.Kernel.WideCellKernel
import Grothe.Upper.Kernel.SmoothedStages

set_option warningAsError true

/-!
# Algebraic Unit-Disk & 1280-Bit Parametric Smoothed Kernel (`CayleyCellKernel`)

Pure `Init` + `WideCellKernel` + `SmoothedStages` kernel supporting:
1. 32-bit (`2³²`, `CAP = 2⁶⁴`) base-64 RLE & mixed-first-difference decoders (`decodeWideTable32`,
   `decodeCumsumBlocks`) and Fejér–Riesz SOS checker `sosAllOKWide32`;
2. Parametric 1280-bit Laguerre, overlap, and smoothed-row evaluators (`lagTableDyad256_1280`,
   `modeOverlapsWideK`, `gammaCellsK`, `bTable1280K`, `kBlocks1280`, `smoothedRows1280`);
3. 22-bit 4-sine sixth-order-loss quartic unit-disk Cayley expander `expandCayleySine4_88` and
   1280-bit smoothed-row checker `cayleySine4SmoothedRowsCheckK`;
4. 15-bit 3-harmonic algebraic unit-disk phase expander `expandWidePhase78` (`82` modes) and
   reflected moment checker `tigMuWideCheck78`.

Agent-ID: gemini-40b2
-/

namespace Grothe.Upper.Kernel.CayleyCell

open Grothe.Upper.Kernel Grothe.Upper.Kernel.Cell Grothe.Upper.Kernel.WideCell

/-! ### 1. 32-bit `WideTiger` RLE decoder and SOS checker -/

def sosCap32 : Int := (2 : Int) ^ 64

/-- 6-byte base-64 RLE decoder (`u < 2³⁵` decodes signed `u - 2³⁴`;
`u ≥ 2³⁵` appends `u - 2³⁵ + 1` zeros) for 32-bit (`2³²`) SOS witnesses. -/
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

/-! ### 2. Parametric 1280-bit (`dLag1280 = 2¹²⁸⁰`) `kMax` smoothed row stages -/

def dLag1280 : Int := (2 : Int) ^ 1280
def sh616_k : Int := (2 : Int) ^ 616
def sh640_k : Int := (2 : Int) ^ 640
def sh704_k : Int := (2 : Int) ^ 704
def sh720_k : Int := (2 : Int) ^ 720
def sh784_k : Int := (2 : Int) ^ 784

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

/-- Extract `(allWidthOK, rows640, rows560)` from `bTable1280K kMax`. -/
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
        let mr := Array.ofFn fun (jIdx : Fin (d + 1)) => toMid (row.getD jIdx.val (0, 0)) sh720_k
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
    let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
    let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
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

/-! ### 3. 22-bit 4-sine algebraic Cayley & 15-bit 3-harmonic phase-corrected `WideTiger` -/

def sh15_c : Int := 32768
def sh22_c : Int := 4194304
def sh44_c : Int := (2 : Int) ^ 44
def sh270 : Int := (2 : Int) ^ 270
def sh728_k : Int := (2 : Int) ^ 728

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
    modeOverlapsWideK kMax 36 17 nBins nBins 18 sh616_k sh728_k pair.1 pair.2 tbl tbl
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

/-! ### 4. Compact base-64 row decoder, `Vec16` dot products, and parallel shard checkers -/

@[inline] private def decZigzag (u : Nat) : Int :=
  if u % 2 == 0 then Int.ofNat (u / 2) else -(Int.ofNat (u / 2 + 1))

private def decodeVarintsLoop (ba : ByteArray) (sz : Nat) :
    Nat → Nat → Array Int → Array Int
  | 0, _, acc => acc
  | rem + 1, cur, acc =>
    let idx := sz - (rem + 1)
    let v := decByte64 (ba.get! idx)
    if 32 ≤ v then
      decodeVarintsLoop ba sz rem ((cur <<< 5) + (v - 32)) acc
    else
      decodeVarintsLoop ba sz rem 0 (acc.push (decZigzag ((cur <<< 5) + v)))

private def decodeVarints (ss : List String) : Array Int :=
  ss.foldl (fun acc s =>
    let ba := s.toUTF8
    decodeVarintsLoop ba ba.size ba.size 0 acc) #[]

private def buildDecodedRowEntries (vals : Array Int) (start pos cnt : Nat) :
    List (Nat × Ival) :=
  List.ofFn fun (t : Fin cnt) =>
    let idx := 2 * (pos + t.val)
    let lo := vals.getD idx 0
    let w := vals.getD (idx + 1) 0
    (start + 2 * t.val, ⟨lo, lo + w⟩)

private def buildDecodedRows (nTot : Nat) (vals : Array Int) :
    Nat → Nat → Nat → List RowI
  | 0, _, _ => []
  | rem + 1, d2, pos =>
    let start := 1 - d2 % 2
    let cnt := (nTot - 3 * d2 - start) / 2 + 1
    (d2, buildDecodedRowEntries vals start pos cnt) ::
      buildDecodedRows nTot vals rem (d2 + 1) (pos + cnt)

/-- Reconstruct `List RowI` for `headIdx (2 * kMax + 1)` from base-64 big-endian 5-bit zigzag
varint string chunks `[lo_0, hi_0 - lo_0, lo_1, hi_1 - lo_1, …]`. -/
def decodeSmoothedRowsK (kMax : Nat) (ss : List String) : List RowI :=
  let nTot := 2 * kMax + 1
  let mw := nTot / 3
  let vals := decodeVarints ss
  buildDecodedRows nTot vals (mw + 1) 0 0

structure Vec16 where
  (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 xA xB xC xD xE xF : Int)

def zeroVec16 : Vec16 := ⟨0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0⟩

def ofFn16 (f : Nat → Int) (off : Nat) : Vec16 :=
  ⟨f (off + 0),  f (off + 1),  f (off + 2),  f (off + 3),
   f (off + 4),  f (off + 5),  f (off + 6),  f (off + 7),
   f (off + 8),  f (off + 9),  f (off + 10), f (off + 11),
   f (off + 12), f (off + 13), f (off + 14), f (off + 15)⟩

@[inline] def dotVec16 (u v : Vec16) : Int :=
  ((((u.x0 * v.x0 + u.x1 * v.x1) + (u.x2 * v.x2 + u.x3 * v.x3)) +
    ((u.x4 * v.x4 + u.x5 * v.x5) + (u.x6 * v.x6 + u.x7 * v.x7))) +
   (((u.x8 * v.x8 + u.x9 * v.x9) + (u.xA * v.xA + u.xB * v.xB)) +
    ((u.xC * v.xC + u.xD * v.xD) + (u.xE * v.xE + u.xF * v.xF))))

def packVec16s (nBlk : Nat) (f : Nat → Int) : Array Vec16 :=
  Array.ofFn fun (b : Fin nBlk) => ofFn16 f (16 * b.val)

def packFn16 (n : Nat) (f : Nat → Int) : Array Vec16 :=
  packVec16s ((n + 15) / 16) (fun j => if j < n then f j else 0)

def packArr16 (n : Nat) (a : Array Int) : Array Vec16 :=
  packFn16 n (fun j => a.getD j 0)

def dotVec16s : Nat → Array Vec16 → Array Vec16 → Int
  | 0, _, _ => 0
  | b + 1, u, v =>
    dotVec16s b u v + dotVec16 (u.getD b zeroVec16) (v.getD b zeroVec16)

def dotVec16sOff (vOff : Nat) : Nat → Array Vec16 → Array Vec16 → Int
  | 0, _, _ => 0
  | b + 1, u, v =>
    dotVec16sOff vOff b u v + dotVec16 (u.getD b zeroVec16) (v.getD (vOff + b) zeroVec16)

private theorem mulSkipZero_eq (a b : Int) : mulSkipZero a b = a * b := by
  unfold mulSkipZero
  split <;> rename_i h
  · have ha : a = 0 := beq_iff_eq.mp h
    rw [ha, Int.zero_mul]
  · rfl

private theorem sumInt_congr {n : Nat} {f g : Nat → Int}
    (h : ∀ i, i < n → f i = g i) : sumInt n f = sumInt n g := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [sumInt]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h m (Nat.lt_succ_self m)]

private theorem sumInt_zero (n : Nat) : sumInt n (fun _ => 0) = 0 := by
  induction n with
  | zero => rfl
  | succ m ih => simp [sumInt, ih]

private theorem sumInt_add (m k : Nat) (f : Nat → Int) :
    sumInt (m + k) f = sumInt m f + sumInt k (fun r => f (m + r)) := by
  induction k with
  | zero => simp [sumInt, Int.add_zero]
  | succ r ih =>
    change sumInt ((m + r) + 1) f = sumInt m f + (sumInt r (fun x => f (m + x)) + f (m + r))
    rw [sumInt, ih, Int.add_assoc]

private theorem sumInt_pad_zero {n m : Nat} (f : Nat → Int) (hnm : n ≤ m)
    (hz : ∀ j, n ≤ j → j < m → f j = 0) : sumInt m f = sumInt n f := by
  induction m with
  | zero =>
    have hn : n = 0 := Nat.eq_zero_of_le_zero hnm
    subst hn; rfl
  | succ k ih =>
    by_cases hnk : n ≤ k
    · simp only [sumInt]
      rw [ih hnk (fun j h1 h2 => hz j h1 (Nat.lt_succ_of_lt h2)),
        hz k hnk (Nat.lt_succ_self k), Int.add_zero]
    · have heq : n = k + 1 := by omega
      subst heq; rfl

private theorem getD_ofFn {α : Type} {n : Nat} (f : Fin n → α) (i : Nat) (d : α)
    (hi : i < n) : (Array.ofFn f).getD i d = f ⟨i, hi⟩ := by
  simp [Array.getD, hi]

private theorem getInternal_ofFn_ite {α : Type} {n : Nat} (f : Fin n → α) (i : Nat) (d : α)
    (hi : i < n) :
    (if h : i < (Array.ofFn f).size then (Array.ofFn f).getInternal i h else d) =
      f ⟨i, hi⟩ := by
  change (Array.ofFn f).getD i d = f ⟨i, hi⟩
  exact getD_ofFn f i d hi

private theorem dotVec16_ofFn16 (f g : Nat → Int) (off1 off2 : Nat) :
    dotVec16 (ofFn16 f off1) (ofFn16 g off2) =
      sumInt 16 (fun r => f (off1 + r) * g (off2 + r)) := by
  simp only [dotVec16, ofFn16, sumInt, Int.zero_add, Int.add_assoc]

private theorem dotVec16s_pack_le {nBlk : Nat} (f g : Nat → Int) :
    ∀ b ≤ nBlk,
      dotVec16s b (packVec16s nBlk f) (packVec16s nBlk g) =
        sumInt (16 * b) (fun j => f j * g j)
  | 0, _ => rfl
  | b + 1, hb => by
    have hlt : b < nBlk := Nat.lt_of_succ_le hb
    have hmul : 16 * (b + 1) = 16 * b + 16 := by omega
    have hu : (packVec16s nBlk f).getD b zeroVec16 = ofFn16 f (16 * b) := by
      unfold packVec16s; exact getD_ofFn _ b _ hlt
    have hv : (packVec16s nBlk g).getD b zeroVec16 = ofFn16 g (16 * b) := by
      unfold packVec16s; exact getD_ofFn _ b _ hlt
    rw [hmul, sumInt_add, dotVec16s, dotVec16s_pack_le f g b (Nat.le_of_lt hlt),
      hu, hv, dotVec16_ofFn16]

theorem dotVec16s_packFn16 (n : Nat) (f g : Nat → Int) :
    dotVec16s ((n + 15) / 16) (packFn16 n f) (packFn16 n g) =
      sumInt n (fun j => mulSkipZero (f j) (g j)) := by
  unfold packFn16
  rw [dotVec16s_pack_le _ _ _ (Nat.le_refl _)]
  rw [sumInt_pad_zero _ (by omega : n ≤ 16 * ((n + 15) / 16)) (fun j hnj _ => by
    have hnot : ¬ j < n := by omega
    simp [hnot])]
  exact sumInt_congr fun j hj => by simp [hj, mulSkipZero_eq]

theorem dotVec16s_packFn16_mul (n : Nat) (f g : Nat → Int) :
    dotVec16s ((n + 15) / 16) (packFn16 n f) (packFn16 n g) =
      sumInt n (fun j => f j * g j) := by
  rw [dotVec16s_packFn16]
  exact sumInt_congr fun _ _ => mulSkipZero_eq _ _

private theorem dotVec16_zero_right (u : Vec16) : dotVec16 u zeroVec16 = 0 := by
  simp [dotVec16, zeroVec16]

private theorem dotVec16sOff_pack {nU nV : Nat} (vOff : Nat) (f g : Nat → Int) :
    ∀ b ≤ nU,
      dotVec16sOff vOff b (packVec16s nU f)
        (packVec16s nV (fun j => if j < 16 * nV then g j else 0)) =
        sumInt (16 * b) (fun j =>
          f j * (if 16 * vOff + j < 16 * nV then g (16 * vOff + j) else 0))
  | 0, _ => rfl
  | b + 1, hb => by
    have hltU : b < nU := Nat.lt_of_succ_le hb
    have hmul : 16 * (b + 1) = 16 * b + 16 := by omega
    have hu : (packVec16s nU f).getD b zeroVec16 = ofFn16 f (16 * b) := by
      unfold packVec16s; exact getD_ofFn _ b _ hltU
    rw [hmul, sumInt_add, dotVec16sOff, dotVec16sOff_pack vOff f g b (Nat.le_of_lt hltU), hu]
    by_cases hltV : vOff + b < nV
    · have hv : (packVec16s nV (fun j => if j < 16 * nV then g j else 0)).getD
          (vOff + b) zeroVec16 =
          ofFn16 (fun j => if j < 16 * nV then g j else 0) (16 * (vOff + b)) := by
        unfold packVec16s; exact getD_ofFn _ (vOff + b) _ hltV
      rw [hv, dotVec16_ofFn16]
      refine congrArg (fun z => _ + z) (sumInt_congr fun r _ => ?_)
      have h1 : 16 * (vOff + b) + r = 16 * vOff + (16 * b + r) := by omega
      rw [h1]
    · have hge : (packVec16s nV (fun j => if j < 16 * nV then g j else 0)).getD
          (vOff + b) zeroVec16 = zeroVec16 := by
        unfold packVec16s; simp [Array.getD, hltV]
      rw [hge, dotVec16_zero_right, Int.add_zero]
      have hz : sumInt 16 (fun r =>
          f (16 * b + r) *
            (if 16 * vOff + (16 * b + r) < 16 * nV then g (16 * vOff + (16 * b + r)) else 0)) =
          0 := by
        rw [sumInt_congr (g := fun _ => 0)]
        · exact sumInt_zero 16
        · intro r _
          have hnot : ¬ (16 * vOff + (16 * b + r) < 16 * nV) := by omega
          simp [hnot]
      rw [hz, Int.add_zero]

/-! ### 4a. Fast `sosAllOKWide32Fast` (`WideTigerData` acceleration) -/

private theorem sumInt_add4 (n : Nat) (f1 f2 f3 f4 : Nat → Int) :
    sumInt n f1 + sumInt n f2 + sumInt n f3 + sumInt n f4 =
      sumInt n (fun k => f1 k + f2 k + f3 k + f4 k) := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [sumInt]
    rw [← ih]
    omega

private theorem sumInt_pm4 (n : Nat) (f1 f2 f3 f4 : Nat → Int) :
    sumInt n f1 - sumInt n f2 + sumInt n f3 - sumInt n f4 =
      sumInt n (fun k => f1 k - f2 k + f3 k - f4 k) := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [sumInt]
    rw [← ih]
    omega

def sosCellTotWideFast (nModes nCells : Nat)
    (creArr cimArr qreArr qimArr : Array Int) (cell : Nat) : Int :=
  let cr := Array.ofFn fun (k : Fin nModes) => getWideCoeff nCells creArr k.val cell
  let ci := Array.ofFn fun (k : Fin nModes) => getWideCoeff nCells cimArr k.val cell
  let qr := Array.ofFn fun (k : Fin nModes) => getWideCoeff nCells qreArr k.val cell
  let qi := Array.ofFn fun (k : Fin nModes) => getWideCoeff nCells qimArr k.val cell
  let nB0 := (nModes + 15) / 16
  let crP0 := packArr16 nModes cr
  let ciP0 := packArr16 nModes ci
  let qrP0 := packArr16 nModes qr
  let qiP0 := packArr16 nModes qi
  let e0 := dotVec16s nB0 crP0 crP0 + dotVec16s nB0 ciP0 ciP0 +
    dotVec16s nB0 qrP0 qrP0 + dotVec16s nB0 qiP0 qiP0
  let tail := sumInt (nModes - 1) fun m0 =>
    let m := m0 + 1
    let len := nModes - m
    let nBm := (len + 15) / 16
    let crL := packArr16 len cr
    let ciL := packArr16 len ci
    let qrL := packArr16 len qr
    let qiL := packArr16 len qi
    let crS := packFn16 len (fun d => cr.getD (d + m) 0)
    let ciS := packFn16 len (fun d => ci.getD (d + m) 0)
    let qrS := packFn16 len (fun d => qr.getD (d + m) 0)
    let qiS := packFn16 len (fun d => qi.getD (d + m) 0)
    let re_m := dotVec16s nBm crS crL + dotVec16s nBm ciS ciL +
      dotVec16s nBm qrS qrL + dotVec16s nBm qiS qiL
    let im_m := dotVec16s nBm ciS crL - dotVec16s nBm crS ciL +
      dotVec16s nBm qiS qrL - dotVec16s nBm qrS qiL
    2 * (Int.ofNat re_m.natAbs + Int.ofNat im_m.natAbs)
  e0 + tail

def sosAllOKWide32Fast (nModes nCells : Nat)
    (creArr cimArr qreArr qimArr : Array Int) : Bool :=
  decide (creArr.size == nModes * nCells) &&
    decide (cimArr.size == nModes * nCells) &&
    decide (qreArr.size == nModes * nCells) &&
    decide (qimArr.size == nModes * nCells) &&
    (List.range nCells).all fun cell =>
      decide (sosCellTotWideFast nModes nCells creArr cimArr qreArr qimArr cell ≤ sosCap32)

theorem sosCellTotWideFast_eq (nModes nCells : Nat)
    (creArr cimArr qreArr qimArr : Array Int) (cell : Nat) :
    sosCellTotWideFast nModes nCells creArr cimArr qreArr qimArr cell =
      sosCellTotWide nModes nCells creArr cimArr qreArr qimArr cell := by
  unfold sosCellTotWideFast sosCellTotWide packArr16
  dsimp only
  simp only [dotVec16s_packFn16, sumInt_add4, sumInt_pm4]
  have he0 : sumInt nModes (fun k =>
      mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells creArr x.val cell).getD k 0)
        ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells creArr x.val cell).getD k 0) +
      mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells cimArr x.val cell).getD k 0)
        ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells cimArr x.val cell).getD k 0) +
      mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells qreArr x.val cell).getD k 0)
        ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells qreArr x.val cell).getD k 0) +
      mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells qimArr x.val cell).getD k 0)
        ((Array.ofFn fun (x : Fin nModes) =>
        getWideCoeff nCells qimArr x.val cell).getD k 0)) =
      sumInt nModes (fun k =>
        mulSkipZero (getWideCoeff nCells creArr k cell) (getWideCoeff nCells creArr k cell) +
        mulSkipZero (getWideCoeff nCells cimArr k cell) (getWideCoeff nCells cimArr k cell) +
        mulSkipZero (getWideCoeff nCells qreArr k cell) (getWideCoeff nCells qreArr k cell) +
        mulSkipZero (getWideCoeff nCells qimArr k cell) (getWideCoeff nCells qimArr k cell)) :=
    sumInt_congr fun k hk => by simp [getD_ofFn _ k _ hk]
  have htail : sumInt (nModes - 1) (fun m0 =>
      let m := m0 + 1
      let len := nModes - m
      let re_m := sumInt len fun d =>
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells creArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells creArr x.val cell).getD d 0) +
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells cimArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells cimArr x.val cell).getD d 0) +
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qreArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qreArr x.val cell).getD d 0) +
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qimArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qimArr x.val cell).getD d 0)
      let im_m := sumInt len fun d =>
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells cimArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells creArr x.val cell).getD d 0) -
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells creArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells cimArr x.val cell).getD d 0) +
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qimArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qreArr x.val cell).getD d 0) -
        mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qreArr x.val cell).getD (d + m) 0)
          ((Array.ofFn fun (x : Fin nModes) =>
          getWideCoeff nCells qimArr x.val cell).getD d 0)
      2 * (Int.ofNat re_m.natAbs + Int.ofNat im_m.natAbs)) =
      sumInt (nModes - 1) (fun m0 =>
        let m := m0 + 1
        let re_m := sumInt (nModes - m) fun d =>
          mulSkipZero (getWideCoeff nCells creArr (d + m) cell)
            (getWideCoeff nCells creArr d cell) +
          mulSkipZero (getWideCoeff nCells cimArr (d + m) cell)
            (getWideCoeff nCells cimArr d cell) +
          mulSkipZero (getWideCoeff nCells qreArr (d + m) cell)
            (getWideCoeff nCells qreArr d cell) +
          mulSkipZero (getWideCoeff nCells qimArr (d + m) cell)
            (getWideCoeff nCells qimArr d cell)
        let im_m := sumInt (nModes - m) fun d =>
          mulSkipZero (getWideCoeff nCells cimArr (d + m) cell)
            (getWideCoeff nCells creArr d cell) -
          mulSkipZero (getWideCoeff nCells creArr (d + m) cell)
            (getWideCoeff nCells cimArr d cell) +
          mulSkipZero (getWideCoeff nCells qimArr (d + m) cell)
            (getWideCoeff nCells qreArr d cell) -
          mulSkipZero (getWideCoeff nCells qreArr (d + m) cell)
            (getWideCoeff nCells qimArr d cell)
        2 * (Int.ofNat re_m.natAbs + Int.ofNat im_m.natAbs)) := by
    refine sumInt_congr fun m0 hm0 => ?_
    let m := m0 + 1
    have hre : ∀ d < nModes - m, d < nModes ∧ d + m < nModes := by omega
    have hre_eq :
        (sumInt (nModes - m) fun d =>
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells creArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells creArr x.val cell).getD d 0) +
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells cimArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells cimArr x.val cell).getD d 0) +
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qreArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qreArr x.val cell).getD d 0) +
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qimArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qimArr x.val cell).getD d 0)) =
        sumInt (nModes - m) fun d =>
          mulSkipZero (getWideCoeff nCells creArr (d + m) cell)
            (getWideCoeff nCells creArr d cell) +
          mulSkipZero (getWideCoeff nCells cimArr (d + m) cell)
            (getWideCoeff nCells cimArr d cell) +
          mulSkipZero (getWideCoeff nCells qreArr (d + m) cell)
            (getWideCoeff nCells qreArr d cell) +
          mulSkipZero (getWideCoeff nCells qimArr (d + m) cell)
            (getWideCoeff nCells qimArr d cell) :=
      sumInt_congr fun d hd => by
        rw [getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1]
    have him_eq :
        (sumInt (nModes - m) fun d =>
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells cimArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells creArr x.val cell).getD d 0) -
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells creArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells cimArr x.val cell).getD d 0) +
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qimArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qreArr x.val cell).getD d 0) -
          mulSkipZero ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qreArr x.val cell).getD (d + m) 0)
            ((Array.ofFn fun (x : Fin nModes) =>
            getWideCoeff nCells qimArr x.val cell).getD d 0)) =
        sumInt (nModes - m) fun d =>
          mulSkipZero (getWideCoeff nCells cimArr (d + m) cell)
            (getWideCoeff nCells creArr d cell) -
          mulSkipZero (getWideCoeff nCells creArr (d + m) cell)
            (getWideCoeff nCells cimArr d cell) +
          mulSkipZero (getWideCoeff nCells qimArr (d + m) cell)
            (getWideCoeff nCells qreArr d cell) -
          mulSkipZero (getWideCoeff nCells qreArr (d + m) cell)
            (getWideCoeff nCells qimArr d cell) :=
      sumInt_congr fun d hd => by
        rw [getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1,
          getD_ofFn _ (d + m) _ (hre d hd).2, getD_ofFn _ d _ (hre d hd).1]
    dsimp only [m] at hre_eq him_eq ⊢
    rw [hre_eq, him_eq]
  rw [he0, htail]

theorem sosAllOKWide32Fast_eq (nModes nCells : Nat)
    (creArr cimArr qreArr qimArr : Array Int) :
    sosAllOKWide32Fast nModes nCells creArr cimArr qreArr qimArr =
      sosAllOKWide32 nModes nCells creArr cimArr qreArr qimArr := by
  simp only [sosAllOKWide32Fast, sosAllOKWide32, sosCellTotWideFast_eq]

/-! ### 4b. Fast mode-sharded `WideTigerOverlap` checker (`tigMuWideShards4_sound`) -/

private theorem sumIval_congr {n : Nat} {f g : Nat → Ival}
    (h : ∀ i, i < n → f i = g i) : sumIval n f = sumIval n g := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [sumIval]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h m (Nat.lt_succ_self m)]

private theorem addI_assoc (a b c : Ival) : addI (addI a b) c = addI a (addI b c) := by
  cases a; cases b; cases c
  simp [addI, Int.add_assoc]

private theorem addI_zero_right (a : Ival) : addI a zeroI = a := by
  cases a; simp [addI, zeroI, Int.add_zero]

private theorem sumIval_add (m k : Nat) (f : Nat → Ival) :
    sumIval (m + k) f = addI (sumIval m f) (sumIval k (fun r => f (m + r))) := by
  induction k with
  | zero => simp [sumIval, addI_zero_right]
  | succ r ih =>
    change sumIval ((m + r) + 1) f =
      addI (sumIval m f) (addI (sumIval r (fun x => f (m + x))) (f (m + r)))
    rw [sumIval, ih, addI_assoc]

private theorem addL_ofFn {n : Nat} (f g : Fin n → Ival) :
    addL (List.ofFn f) (List.ofFn g) = List.ofFn (fun i => addI (f i) (g i)) := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [List.ofFn_succ, addL, ih]

def tigSingleMode78Fast (n1Bins n2Bins : Nat) (cre32 cim32 : Array Int)
    (facCells : Array (Array (Int × Int)))
    (mids1 mids2 : Array (Array (Array Int × Int)))
    (pack1 pack2 : Array (Array (Array Vec16)))
    (rfTbl : Array (Array Int)) (idxM : Nat) : Array Ival :=
  let nCells := n1Bins * n2Bins
  let mSigned : Int := Int.ofNat idxM - 40
  let a := mSigned.natAbs
  let b := (1 - mSigned).natAbs
  let k0 := (a + b - 1) / 2
  let evenM : Bool := decide (mSigned % 2 == 0)
  if 250 < k0 then Array.replicate 251 zeroI
  else
    let sLo := if idxM ≤ 63 then 0 else idxM - 63
    let sHi := min 18 idxM
    let cnt := sHi + 1 - sLo
    let creM : Array Int := Array.ofFn fun (cIdx : Fin nCells) =>
      let c := cIdx.val
      let fac := facCells.getD c #[]
      sumInt cnt fun off =>
        let s := sLo + off
        let t := idxM - s
        let f := fac.getD s (0, 0)
        mulSkipZero f.1 (getWideCoeff nCells cre32 t c) -
          mulSkipZero f.2 (getWideCoeff nCells cim32 t c)
    let cimM : Array Int := Array.ofFn fun (cIdx : Fin nCells) =>
      let c := cIdx.val
      let fac := facCells.getD c #[]
      sumInt cnt fun off =>
        let s := sLo + off
        let t := idxM - s
        let f := fac.getD s (0, 0)
        mulSkipZero f.1 (getWideCoeff nCells cim32 t c) +
          mulSkipZero f.2 (getWideCoeff nCells cre32 t c)
    let nr := 250 - k0
    let nB1 := (n1Bins + 15) / 16
    let nB2 := (n2Bins + 15) / 16
    let maRows := mids1.getD a #[]
    let mbRows := mids2.getD b #[]
    let maPacks := pack1.getD a #[]
    let mbPacks := pack2.getD b #[]
    let creCols : Array (Array Vec16) := Array.ofFn fun (jIdx : Fin n2Bins) =>
      packFn16 n1Bins (fun i => creM.getD (n2Bins * i + jIdx.val) 0)
    let cimCols : Array (Array Vec16) := Array.ofFn fun (jIdx : Fin n2Bins) =>
      packFn16 n1Bins (fun i => cimM.getD (n2Bins * i + jIdx.val) 0)
    let gRePacks : Array (Array Vec16) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
      let maP := maPacks.getD n1Idx.val #[]
      packFn16 n2Bins (fun j => dotVec16s nB1 (creCols.getD j #[]) maP)
    let gImPacks : Array (Array Vec16) := Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
      let maP := maPacks.getD n1Idx.val #[]
      packFn16 n2Bins (fun j => dotVec16s nB1 (cimCols.getD j #[]) maP)
    let sumCre := sumInt nCells fun c => Int.ofNat (creM.getD c 0).natAbs
    let sumCim := sumInt nCells fun c => Int.ofNat (cimM.getD c 0).natAbs
    let maxCre := maxAbsInt nCells fun c => creM.getD c 0
    let maxCim := maxAbsInt nCells fun c => cimM.getD c 0
    let ovM : Array (Array ((Int × Int) × (Int × Int))) :=
      Array.ofFn fun (n1Idx : Fin (nr + 1)) =>
        let n1 := n1Idx.val
        let sma := (maRows.getD n1 (#[], 0)).2
        let grP := gRePacks.getD n1 #[]
        let giP := gImPacks.getD n1 #[]
        Array.ofFn fun (n2Idx : Fin (nr + 1 - n1)) =>
          let n2 := n2Idx.val
          let smb := (mbRows.getD n2 (#[], 0)).2
          let mbP := mbPacks.getD n2 #[]
          let pre := dotVec16s nB2 grP mbP
          let pim := dotVec16s nB2 giP mbP
          let errRe := maxCre * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCre
          let errIm := maxCim * (Int.ofNat n2Bins * sma + Int.ofNat n1Bins * smb) + sumCim
          (ivDivPosL (pre - errRe, pre + errRe) sh270,
           ivDivPosL (pim - errIm, pim + errIm) sh270)
    let rfA := rfTbl.getD a #[]
    let rfB := rfTbl.getD b #[]
    Array.ofFn fun (kkIdx : Fin 251) =>
      let kk := kkIdx.val
      if kk < k0 then zeroI
      else
        sumIval (kk - k0 + 1) fun n1 =>
          let n2 := kk - k0 - n1
          let pIv := (ovM.getD n1 #[]).getD n2 ((0, 0), (0, 0))
          let reIv := pIv.1
          let imIv := pIv.2
          let sr := sqIntIval reIv.1 reIv.2
          let si := sqIntIval imIv.1 imIv.2
          let na := rfA.getD n1 0
          let nb := rfB.getD n2 0
          let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
          if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩

def computeTigMuWideShard78 (mLo mHi : Nat) (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) : Bool × List Ival :=
  let n1Bins := u1.size - 1
  let n2Bins := u2.size - 1
  let nCells := n1Bins * n2Bins
  let p0 := ph15.getD 0 #[]; let p1 := ph15.getD 1 #[]; let p2 := ph15.getD 2 #[]
  let p3 := ph15.getD 3 #[]; let p4 := ph15.getD 4 #[]; let p5 := ph15.getD 5 #[]
  let p6 := ph15.getD 6 #[]
  let facCells : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
    let c := cIdx.val
    expandCellPhase19 (p0.getD c 0) (p1.getD c 0) (p2.getD c 0)
      (p3.getD c 0) (p4.getD c 0) (p5.getD c 0) (p6.getD c 0)
  let tbl1 := lagTableDyad256 u1 41
  let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 41
  let mid1 := extractMidTable n1Bins 41 sh832 tbl1
  let mid2 := extractMidTable n2Bins 41 sh832 tbl2
  let ok1 := mid1.1; let mids1 := mid1.2
  let ok2 := mid2.1; let mids2 := mid2.2
  let pack1 : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 42) =>
    let rows := mids1.getD aIdx.val #[]
    Array.ofFn fun (nIdx : Fin 251) => packArr16 n1Bins (rows.getD nIdx.val (#[], 0)).1
  let pack2 : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 42) =>
    let rows := mids2.getD aIdx.val #[]
    Array.ofFn fun (nIdx : Fin 251) => packArr16 n2Bins (rows.getD nIdx.val (#[], 0)).1
  let rfTbl : Array (Array Int) := Array.ofFn fun (aIdx : Fin 42) =>
    Array.ofFn fun (nIdx : Fin 251) => Int.ofNat (risingFact nIdx.val aIdx.val)
  let boundsOK := dyadEdges256OK u1 && dyadEdges256OK u2 && phase3BoundOK nCells ph15
  let cntM := mHi - mLo
  let modeArrs : Array (Array Ival) := Array.ofFn fun (off : Fin cntM) =>
    tigSingleMode78Fast n1Bins n2Bins cre32 cim32 facCells mids1 mids2 pack1 pack2 rfTbl
      (mLo + off.val)
  let partList := List.ofFn fun (kkIdx : Fin 251) =>
    sumIval cntM fun off => (modeArrs.getD off #[]).getD kkIdx.val zeroI
  (boundsOK && ok1 && ok2, partList)

def tigMuWideShardCheck78 (mLo mHi : Nat) (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (expectedPart : List Ival) : Bool :=
  let res := computeTigMuWideShard78 mLo mHi u1 u2 cre32 cim32 ph15
  res.1 && ivalListEq res.2 expectedPart

private theorem maxAbsInt_congr {n : Nat} {f g : Nat → Int}
    (h : ∀ i, i < n → f i = g i) : maxAbsInt n f = maxAbsInt n g := by
  induction n with
  | zero => rfl
  | succ m ih =>
    simp only [maxAbsInt]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h m (Nat.lt_succ_self m)]

private theorem dyadEdges256OK_pos {u : Array Nat} (h : dyadEdges256OK u = true) :
    0 < u.size - 1 := by
  unfold dyadEdges256OK at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 : 2 ≤ u.size := h.1.1.1
  omega

attribute [local irreducible] Array.ofFn expandCellPhase19 in
private theorem getWideCoeff_expandWidePhase78 (nCells : Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (idxM c : Nat) (hm : idxM < 82) (hc : c < nCells) :
    let p0 := ph15.getD 0 #[]; let p1 := ph15.getD 1 #[]; let p2 := ph15.getD 2 #[]
    let p3 := ph15.getD 3 #[]; let p4 := ph15.getD 4 #[]; let p5 := ph15.getD 5 #[]
    let p6 := ph15.getD 6 #[]
    let fac := expandCellPhase19 (p0.getD c 0) (p1.getD c 0) (p2.getD c 0)
      (p3.getD c 0) (p4.getD c 0) (p5.getD c 0) (p6.getD c 0)
    let sLo := if idxM ≤ 63 then 0 else idxM - 63
    let sHi := min 18 idxM
    let cnt := sHi + 1 - sLo
    getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).1 idxM c =
      (sumInt cnt fun off =>
        let s := sLo + off; let t := idxM - s; let f := fac.getD s (0, 0)
        mulSkipZero f.1 (getWideCoeff nCells cre32 t c) -
          mulSkipZero f.2 (getWideCoeff nCells cim32 t c)) ∧
    getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).2 idxM c =
      (sumInt cnt fun off =>
        let s := sLo + off; let t := idxM - s; let f := fac.getD s (0, 0)
        mulSkipZero f.1 (getWideCoeff nCells cim32 t c) +
          mulSkipZero f.2 (getWideCoeff nCells cre32 t c)) := by
  have hpos : 0 < nCells := Nat.zero_lt_of_lt hc
  have hlt : idxM * nCells + c < 82 * nCells := by
    have h1 : (idxM + 1) * nCells ≤ 82 * nCells := Nat.mul_le_mul_right nCells hm
    have h2 : idxM * nCells + c < (idxM + 1) * nCells := by
      rw [Nat.add_mul, Nat.one_mul]; omega
    exact Nat.lt_of_lt_of_le h2 h1
  have hdiv : (idxM * nCells + c) / nCells = idxM := by
    rw [Nat.add_comm, Nat.add_mul_div_right _ _ hpos, Nat.div_eq_of_lt hc, Nat.zero_add]
  have hmod : (idxM * nCells + c) % nCells = c := by
    rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hc]
  unfold expandWidePhase78 getWideCoeff
  dsimp only
  rw [getD_ofFn _ (idxM * nCells + c) _ hlt, getD_ofFn _ (idxM * nCells + c) _ hlt]
  dsimp only
  rw [hdiv, hmod, getD_ofFn _ c _ hc, getD_ofFn _ idxM _ hm]
  dsimp only
  rw [getD_ofFn _ c _ hc]
  exact ⟨rfl, rfl⟩

attribute [local irreducible] Array.ofFn lagTableDyad256 extractMidTable
  expandWidePhase78 expandCellPhase19 risingFact sh832 sh270 sh256 in
private theorem tigSingleMode78Fast_eq (u1 u2 : Array Nat) (cre32 cim32 : Array Int)
    (ph15 : Array (Array Int)) (hu1 : dyadEdges256OK u1 = true) (hu2 : dyadEdges256OK u2 = true)
    (idxM : Nat) (hm : idxM < 82) (kk : Nat) (hkk : kk < 251) :
    let n1Bins := u1.size - 1
    let n2Bins := u2.size - 1
    let nCells := n1Bins * n2Bins
    let p0 := ph15.getD 0 #[]; let p1 := ph15.getD 1 #[]; let p2 := ph15.getD 2 #[]
    let p3 := ph15.getD 3 #[]; let p4 := ph15.getD 4 #[]; let p5 := ph15.getD 5 #[]
    let p6 := ph15.getD 6 #[]
    let facCells : Array (Array (Int × Int)) := Array.ofFn fun (cIdx : Fin nCells) =>
      let c := cIdx.val
      expandCellPhase19 (p0.getD c 0) (p1.getD c 0) (p2.getD c 0)
        (p3.getD c 0) (p4.getD c 0) (p5.getD c 0) (p6.getD c 0)
    let tbl1 := lagTableDyad256 u1 41
    let tbl2 := if u1 == u2 then tbl1 else lagTableDyad256 u2 41
    let mids1 := (extractMidTable n1Bins 41 sh832 tbl1).2
    let mids2 := (extractMidTable n2Bins 41 sh832 tbl2).2
    let pack1 : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 42) =>
      let rows := mids1.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin 251) => packArr16 n1Bins (rows.getD nIdx.val (#[], 0)).1
    let pack2 : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 42) =>
      let rows := mids2.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin 251) => packArr16 n2Bins (rows.getD nIdx.val (#[], 0)).1
    let rfTbl : Array (Array Int) := Array.ofFn fun (aIdx : Fin 42) =>
      Array.ofFn fun (nIdx : Fin 251) => Int.ofNat (risingFact nIdx.val aIdx.val)
    let pair78 := expandWidePhase78 nCells cre32 cim32 ph15
    let ov := (modeOverlapsWide 82 40 n1Bins n2Bins 41 sh832 sh270 pair78.1 pair78.2 tbl1 tbl2).2
    let mSigned : Int := Int.ofNat idxM - 40
    let a := mSigned.natAbs
    let b := (1 - mSigned).natAbs
    let k0 := (a + b - 1) / 2
    let evenM : Bool := decide (mSigned % 2 == 0)
    (tigSingleMode78Fast n1Bins n2Bins cre32 cim32 facCells mids1 mids2 pack1 pack2 rfTbl
      idxM).getD kk zeroI =
      (if kk < k0 then zeroI
       else
         let mArr := ov.getD idxM #[]
         sumIval (kk - k0 + 1) fun n1 =>
           let n2 := kk - k0 - n1
           let pIv := (mArr.getD n1 #[]).getD n2 ((0, 0), (0, 0))
           let reIv := pIv.1
           let imIv := pIv.2
           let sr := sqIntIval reIv.1 reIv.2
           let si := sqIntIval imIv.1 imIv.2
           let na := Int.ofNat (risingFact n1 a)
           let nb := Int.ofNat (risingFact n2 b)
           let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
           if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩) := by
  intro n1Bins n2Bins nCells p0 p1 p2 p3 p4 p5 p6 facCells tbl1 tbl2
  have hn1 : 0 < n1Bins := dyadEdges256OK_pos hu1
  have hn2 : 0 < n2Bins := dyadEdges256OK_pos hu2
  have ha : (Int.ofNat idxM - 40).natAbs < 42 := by
    simp only [Int.ofNat_eq_natCast]; omega
  have hb : (1 - (Int.ofNat idxM - 40)).natAbs < 42 := by
    simp only [Int.ofNat_eq_natCast]; omega
  have hnot250 : ¬ (250 < ((Int.ofNat idxM - 40).natAbs +
      (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2) := by
    simp only [Int.ofNat_eq_natCast]; omega
  rcases hex1 : extractMidTable n1Bins 41 sh832 tbl1 with ⟨ok1v, mids1⟩
  rcases hex2 : extractMidTable n2Bins 41 sh832 tbl2 with ⟨ok2v, mids2⟩
  dsimp (config := { proj := false }) only [tigSingleMode78Fast, modeOverlapsWide]
  rw [hex1, hex2]
  simp only [hnot250, ↓reduceIte]
  rw [getD_ofFn _ kk _ hkk]
  by_cases hkk0 : kk < ((Int.ofNat idxM - 40).natAbs +
      (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2
  · simp only [hkk0, ↓reduceIte]
  · simp only [hkk0, ↓reduceIte]
    rw [getD_ofFn _ idxM _ hm]
    simp only [Fin.val_mk, show Int.ofNat 40 = (40 : Int) from rfl, hnot250, ↓reduceIte]
    refine sumIval_congr fun n1 hn1k => ?_
    have hn1_nr : n1 < 250 - ((Int.ofNat idxM - 40).natAbs +
        (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1 := by omega
    have hn2_nr : kk - ((Int.ofNat idxM - 40).natAbs +
        (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1 <
        250 - ((Int.ofNat idxM - 40).natAbs +
        (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1 - n1 := by omega
    have hn1_251 : n1 < 251 := by omega
    have hn2_251 : kk - ((Int.ofNat idxM - 40).natAbs +
        (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1 < 251 := by omega
    rw [getD_ofFn _ n1 (#[] : Array ((Int × Int) × (Int × Int))) hn1_nr,
      getD_ofFn _ n1 (#[] : Array ((Int × Int) × (Int × Int))) hn1_nr]
    simp only [Fin.val_mk]
    rw [getD_ofFn _ _ ((0, 0), (0, 0)) hn2_nr, getD_ofFn _ _ ((0, 0), (0, 0)) hn2_nr]
    dsimp only
    rw [getD_ofFn _ _ (#[] : Array Int) ha, getD_ofFn _ n1 (0 : Int) hn1_251,
      getD_ofFn _ _ (#[] : Array Int) hb, getD_ofFn _ _ (0 : Int) hn2_251]
    dsimp only
    have hcre (c : Nat) (hc : c < nCells) :
        getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).1 idxM c =
          (let sLo := if idxM ≤ 63 then 0 else idxM - 63
           let cnt := min 18 idxM + 1 - sLo
           sumInt cnt fun off =>
             let s := sLo + off; let t := idxM - s
             let f := (facCells.getD c #[]).getD s (0, 0)
             mulSkipZero f.1 (getWideCoeff nCells cre32 t c) -
               mulSkipZero f.2 (getWideCoeff nCells cim32 t c)) := by
      dsimp only [facCells]
      rw [getD_ofFn _ c _ hc]
      exact (getWideCoeff_expandWidePhase78 nCells cre32 cim32 ph15 idxM c hm hc).1
    have hcim (c : Nat) (hc : c < nCells) :
        getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).2 idxM c =
          (let sLo := if idxM ≤ 63 then 0 else idxM - 63
           let cnt := min 18 idxM + 1 - sLo
           sumInt cnt fun off =>
             let s := sLo + off; let t := idxM - s
             let f := (facCells.getD c #[]).getD s (0, 0)
             mulSkipZero f.1 (getWideCoeff nCells cim32 t c) +
               mulSkipZero f.2 (getWideCoeff nCells cre32 t c)) := by
      dsimp only [facCells]
      rw [getD_ofFn _ c _ hc]
      exact (getWideCoeff_expandWidePhase78 nCells cre32 cim32 ph15 idxM c hm hc).2
    have hcell_lt (i j : Nat) (hi : i < n1Bins) (hj : j < n2Bins) :
        n2Bins * i + j < nCells := by
      have h1 : n2Bins * (i + 1) ≤ n1Bins * n2Bins := by
        rw [Nat.mul_comm n1Bins n2Bins]
        exact Nat.mul_le_mul_left n2Bins hi
      have h2 : n2Bins * i + j < n2Bins * (i + 1) := by rw [Nat.mul_add, Nat.mul_one]; omega
      exact Nat.lt_of_lt_of_le h2 h1
    have hpre_eq :
        dotVec16s ((n2Bins + 15) / 16)
          ((Array.ofFn fun (x : Fin (250 - ((Int.ofNat idxM - 40).natAbs +
              (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1)) =>
            packFn16 n2Bins fun j =>
              dotVec16s ((n1Bins + 15) / 16)
                ((Array.ofFn fun (jIdx : Fin n2Bins) =>
                  packFn16 n1Bins fun i =>
                    (Array.ofFn fun (cIdx : Fin nCells) =>
                      let sLo := if idxM ≤ 63 then 0 else idxM - 63
                      sumInt (min 18 idxM + 1 - sLo) fun off =>
                        let s := sLo + off; let t := idxM - s
                        let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
                        mulSkipZero f.1 (getWideCoeff nCells cre32 t cIdx.val) -
                          mulSkipZero f.2 (getWideCoeff nCells cim32 t cIdx.val)).getD
                      (n2Bins * i + jIdx.val) 0).getD j #[])
                (((Array.ofFn fun (aIdx : Fin 42) =>
                  Array.ofFn fun (nIdx : Fin 251) =>
                    packArr16 n1Bins
                      ((mids1.getD aIdx.val #[]).getD nIdx.val (#[], 0)).1).getD
                    (Int.ofNat idxM - 40).natAbs #[]).getD x.val #[])).getD n1 #[])
          (((Array.ofFn fun (aIdx : Fin 42) =>
            Array.ofFn fun (nIdx : Fin 251) =>
              packArr16 n2Bins
                ((mids2.getD aIdx.val #[]).getD nIdx.val (#[], 0)).1).getD
              (1 - (Int.ofNat idxM - 40)).natAbs #[]).getD
            (kk - ((Int.ofNat idxM - 40).natAbs +
              (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1) #[]) =
        sumInt n2Bins fun j =>
          mulSkipZero
            ((Array.ofFn fun (x : Fin (250 - ((Int.ofNat idxM - 40).natAbs +
                (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1)) =>
              Array.ofFn fun (jIdx : Fin n2Bins) =>
                sumInt n1Bins fun i =>
                  mulSkipZero
                    (getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).1
                      idxM (n2Bins * i + jIdx.val))
                    (((mids1.getD (Int.ofNat idxM - 40).natAbs #[]).getD
                      x.val (#[], 0)).1.getD i 0)).getD
                n1 #[] |>.getD j 0)
            (((mids2.getD (1 - (Int.ofNat idxM - 40)).natAbs #[]).getD
              (kk - ((Int.ofNat idxM - 40).natAbs +
                (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1) (#[], 0)).1.getD j 0) := by
      rw [getD_ofFn _ n1 _ hn1_nr, getD_ofFn _ _ _ hb, getD_ofFn _ _ _ hn2_251,
        getD_ofFn _ _ _ ha, getD_ofFn _ n1 _ hn1_251]
      dsimp only [packArr16]
      rw [dotVec16s_packFn16]
      refine sumInt_congr fun j hj => ?_
      rw [getD_ofFn _ n1 _ hn1_nr, getD_ofFn _ j _ hj, getD_ofFn _ j _ hj]
      dsimp only
      rw [dotVec16s_packFn16]
      refine congrArg (mulSkipZero · _) (sumInt_congr fun i hi => ?_)
      rw [getD_ofFn _ (n2Bins * i + j) _ (hcell_lt i j hi hj), hcre _ (hcell_lt i j hi hj)]
    have hpim_eq :
        dotVec16s ((n2Bins + 15) / 16)
          ((Array.ofFn fun (x : Fin (250 - ((Int.ofNat idxM - 40).natAbs +
              (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1)) =>
            packFn16 n2Bins fun j =>
              dotVec16s ((n1Bins + 15) / 16)
                ((Array.ofFn fun (jIdx : Fin n2Bins) =>
                  packFn16 n1Bins fun i =>
                    (Array.ofFn fun (cIdx : Fin nCells) =>
                      let sLo := if idxM ≤ 63 then 0 else idxM - 63
                      sumInt (min 18 idxM + 1 - sLo) fun off =>
                        let s := sLo + off; let t := idxM - s
                        let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
                        mulSkipZero f.1 (getWideCoeff nCells cim32 t cIdx.val) +
                          mulSkipZero f.2 (getWideCoeff nCells cre32 t cIdx.val)).getD
                      (n2Bins * i + jIdx.val) 0).getD j #[])
                (((Array.ofFn fun (aIdx : Fin 42) =>
                  Array.ofFn fun (nIdx : Fin 251) =>
                    packArr16 n1Bins
                      ((mids1.getD aIdx.val #[]).getD nIdx.val (#[], 0)).1).getD
                    (Int.ofNat idxM - 40).natAbs #[]).getD x.val #[])).getD n1 #[])
          (((Array.ofFn fun (aIdx : Fin 42) =>
            Array.ofFn fun (nIdx : Fin 251) =>
              packArr16 n2Bins
                ((mids2.getD aIdx.val #[]).getD nIdx.val (#[], 0)).1).getD
              (1 - (Int.ofNat idxM - 40)).natAbs #[]).getD
            (kk - ((Int.ofNat idxM - 40).natAbs +
              (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1) #[]) =
        sumInt n2Bins fun j =>
          mulSkipZero
            ((Array.ofFn fun (x : Fin (250 - ((Int.ofNat idxM - 40).natAbs +
                (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 + 1)) =>
              Array.ofFn fun (jIdx : Fin n2Bins) =>
                sumInt n1Bins fun i =>
                  mulSkipZero
                    (getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).2
                      idxM (n2Bins * i + jIdx.val))
                    (((mids1.getD (Int.ofNat idxM - 40).natAbs #[]).getD
                      x.val (#[], 0)).1.getD i 0)).getD
                n1 #[] |>.getD j 0)
            (((mids2.getD (1 - (Int.ofNat idxM - 40)).natAbs #[]).getD
              (kk - ((Int.ofNat idxM - 40).natAbs +
                (1 - (Int.ofNat idxM - 40)).natAbs - 1) / 2 - n1) (#[], 0)).1.getD j 0) := by
      rw [getD_ofFn _ n1 _ hn1_nr, getD_ofFn _ _ _ hb, getD_ofFn _ _ _ hn2_251,
        getD_ofFn _ _ _ ha, getD_ofFn _ n1 _ hn1_251]
      dsimp only [packArr16]
      rw [dotVec16s_packFn16]
      refine sumInt_congr fun j hj => ?_
      rw [getD_ofFn _ n1 _ hn1_nr, getD_ofFn _ j _ hj, getD_ofFn _ j _ hj]
      dsimp only
      rw [dotVec16s_packFn16]
      refine congrArg (mulSkipZero · _) (sumInt_congr fun i hi => ?_)
      rw [getD_ofFn _ (n2Bins * i + j) _ (hcell_lt i j hi hj), hcim _ (hcell_lt i j hi hj)]
    have hsumCre :
        (sumInt nCells fun c =>
          Int.ofNat ((Array.ofFn fun (cIdx : Fin nCells) =>
            let sLo := if idxM ≤ 63 then 0 else idxM - 63
            sumInt (min 18 idxM + 1 - sLo) fun off =>
              let s := sLo + off; let t := idxM - s
              let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
              mulSkipZero f.1 (getWideCoeff nCells cre32 t cIdx.val) -
                mulSkipZero f.2 (getWideCoeff nCells cim32 t cIdx.val)).getD c 0).natAbs) =
        sumInt nCells fun c =>
          Int.ofNat (getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).1
            idxM c).natAbs :=
      sumInt_congr fun c hc => by rw [getD_ofFn _ c _ hc, hcre c hc]
    have hsumCim :
        (sumInt nCells fun c =>
          Int.ofNat ((Array.ofFn fun (cIdx : Fin nCells) =>
            let sLo := if idxM ≤ 63 then 0 else idxM - 63
            sumInt (min 18 idxM + 1 - sLo) fun off =>
              let s := sLo + off; let t := idxM - s
              let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
              mulSkipZero f.1 (getWideCoeff nCells cim32 t cIdx.val) +
                mulSkipZero f.2 (getWideCoeff nCells cre32 t cIdx.val)).getD c 0).natAbs) =
        sumInt nCells fun c =>
          Int.ofNat (getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).2
            idxM c).natAbs :=
      sumInt_congr fun c hc => by rw [getD_ofFn _ c _ hc, hcim c hc]
    have hmaxCre :
        (maxAbsInt nCells fun c =>
          (Array.ofFn fun (cIdx : Fin nCells) =>
            let sLo := if idxM ≤ 63 then 0 else idxM - 63
            sumInt (min 18 idxM + 1 - sLo) fun off =>
              let s := sLo + off; let t := idxM - s
              let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
              mulSkipZero f.1 (getWideCoeff nCells cre32 t cIdx.val) -
                mulSkipZero f.2 (getWideCoeff nCells cim32 t cIdx.val)).getD c 0) =
        maxAbsInt nCells fun c =>
          getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).1 idxM c :=
      maxAbsInt_congr fun c hc => by rw [getD_ofFn _ c _ hc, hcre c hc]
    have hmaxCim :
        (maxAbsInt nCells fun c =>
          (Array.ofFn fun (cIdx : Fin nCells) =>
            let sLo := if idxM ≤ 63 then 0 else idxM - 63
            sumInt (min 18 idxM + 1 - sLo) fun off =>
              let s := sLo + off; let t := idxM - s
              let f := (facCells.getD cIdx.val #[]).getD s (0, 0)
              mulSkipZero f.1 (getWideCoeff nCells cim32 t cIdx.val) +
                mulSkipZero f.2 (getWideCoeff nCells cre32 t cIdx.val)).getD c 0) =
        maxAbsInt nCells fun c =>
          getWideCoeff nCells (expandWidePhase78 nCells cre32 cim32 ph15).2 idxM c :=
      maxAbsInt_congr fun c hc => by rw [getD_ofFn _ c _ hc, hcim c hc]
    rw [hpre_eq, hpim_eq, hsumCre, hsumCim, hmaxCre, hmaxCim]
    rfl

attribute [local irreducible] Array.ofFn lagTableDyad256 extractMidTable
  expandWidePhase78 expandCellPhase19 risingFact sh832 sh270 sh256 in
theorem tigMuWideShards4_sound {m1 m2 m3 : Nat}
    {u1 u2 : Array Nat} {cre32 cim32 : Array Int} {ph15 : Array (Array Int)}
    {p0 p1 p2 p3 expected : List Ival}
    (hm : m1 ≤ m2 ∧ m2 ≤ m3 ∧ m3 ≤ 82)
    (h0 : tigMuWideShardCheck78 0 m1 u1 u2 cre32 cim32 ph15 p0 = true)
    (h1 : tigMuWideShardCheck78 m1 m2 u1 u2 cre32 cim32 ph15 p1 = true)
    (h2 : tigMuWideShardCheck78 m2 m3 u1 u2 cre32 cim32 ph15 p2 = true)
    (h3 : tigMuWideShardCheck78 m3 82 u1 u2 cre32 cim32 ph15 p3 = true)
    (hsum : ivalListEq (addL (addL p0 p1) (addL p2 p3)) expected = true) :
    tigMuWideCheck78 u1 u2 cre32 cim32 ph15 expected = true := by
  unfold tigMuWideShardCheck78 at h0 h1 h2 h3
  simp only [Bool.and_eq_true, ivalListEq_iff] at h0 h1 h2 h3 hsum
  obtain ⟨hok0, rfl⟩ := h0
  obtain ⟨_, rfl⟩ := h1
  obtain ⟨_, rfl⟩ := h2
  obtain ⟨_, rfl⟩ := h3
  subst hsum
  rw [tigMuWideCheck78_iff]
  have h0_ok : dyadEdges256OK u1 = true ∧ dyadEdges256OK u2 = true ∧
      phase3BoundOK ((u1.size - 1) * (u2.size - 1)) ph15 = true ∧
      (extractMidTable (u1.size - 1) 41 sh832 (lagTableDyad256 u1 41)).1 = true ∧
      (extractMidTable (u2.size - 1) 41 sh832
        (if u1 == u2 then lagTableDyad256 u1 41 else lagTableDyad256 u2 41)).1 = true := by
    unfold computeTigMuWideShard78 at hok0
    dsimp only at hok0
    simp only [Bool.and_eq_true] at hok0
    exact ⟨hok0.1.1.1.1, hok0.1.1.1.2, hok0.1.1.2, hok0.1.2, hok0.2⟩
  rcases h0_ok with ⟨hu1, hu2, hph, hok1, hok2⟩
  let ov := (modeOverlapsWide 82 40 (u1.size - 1) (u2.size - 1) 41 sh832 sh270
    (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).1
    (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).2
    (lagTableDyad256 u1 41)
    (if u1 == u2 then lagTableDyad256 u1 41 else lagTableDyad256 u2 41)).2
  let F (kk idxM : Nat) : Ival :=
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
        let pIv := (mArr.getD n1 #[]).getD n2 ((0, 0), (0, 0))
        let reIv := pIv.1
        let imIv := pIv.2
        let sr := sqIntIval reIv.1 reIv.2
        let si := sqIntIval imIv.1 imIv.2
        let na := Int.ofNat (risingFact n1 a)
        let nb := Int.ofNat (risingFact n2 b)
        let vIv := ivDivPosL (sr.1 + si.1, sr.2 + si.2) (sh256 * na * nb)
        if evenM then ⟨vIv.1, vIv.2⟩ else ⟨-vIv.2, -vIv.1⟩
  have hpart (mLo mHi : Nat) (hhi : mHi ≤ 82) :
      (computeTigMuWideShard78 mLo mHi u1 u2 cre32 cim32 ph15).2 =
        List.ofFn (fun (kk : Fin 251) =>
          sumIval (mHi - mLo) (fun off => F kk.val (mLo + off))) := by
    unfold computeTigMuWideShard78
    dsimp only
    refine congrArg List.ofFn (funext fun kk => ?_)
    refine sumIval_congr fun off hoff => ?_
    rw [getD_ofFn _ off _ hoff]
    exact tigSingleMode78Fast_eq u1 u2 cre32 cim32 ph15 hu1 hu2 (mLo + off) (by omega)
      kk.val kk.isLt
  rw [hpart 0 m1 (by omega), hpart m1 m2 (by omega),
    hpart m2 m3 hm.2.2, hpart m3 82 (Nat.le_refl _)]
  unfold computeTigMuWide78
  dsimp only
  have hwok : (modeOverlapsWide 82 40 (u1.size - 1) (u2.size - 1) 41 sh832 sh270
      (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).1
      (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).2
      (lagTableDyad256 u1 41)
      (if u1 == u2 then lagTableDyad256 u1 41 else lagTableDyad256 u2 41)).1 = true := by
    unfold modeOverlapsWide
    generalize extractMidTable (u1.size - 1) 41 sh832 (lagTableDyad256 u1 41) = r1 at hok1 ⊢
    generalize extractMidTable (u2.size - 1) 41 sh832
      (if u1 == u2 then lagTableDyad256 u1 41 else lagTableDyad256 u2 41) = r2 at hok2 ⊢
    cases r1; cases r2
    dsimp only at hok1 hok2 ⊢
    rw [hok1, hok2]; rfl
  generalize hmo : modeOverlapsWide 82 40 (u1.size - 1) (u2.size - 1) 41 sh832 sh270
    (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).1
    (expandWidePhase78 ((u1.size - 1) * (u2.size - 1)) cre32 cim32 ph15).2
    (lagTableDyad256 u1 41)
    (if u1 == u2 then lagTableDyad256 u1 41 else lagTableDyad256 u2 41) = mo at hwok ⊢
  have hmo_snd : ov = mo.2 := by dsimp only [ov]; rw [hmo]
  cases mo with
  | mk widthOK ov' =>
    dsimp only at hwok hmo_snd ⊢
    refine Prod.ext (by rw [hu1, hu2, hph, hwok]; rfl) ?_
    simp only [addL_ofFn, Nat.sub_zero, Nat.zero_add]
    refine congrArg List.ofFn (funext fun kkIdx => ?_)
    have h1 : addI (sumIval m1 (F kkIdx.val))
        (sumIval (m2 - m1) (fun r => F kkIdx.val (m1 + r))) = sumIval m2 (F kkIdx.val) := by
      have heq : m1 + (m2 - m1) = m2 := by omega
      rw [← sumIval_add, heq]
    have h2 : addI (sumIval m2 (F kkIdx.val))
        (sumIval (m3 - m2) (fun r => F kkIdx.val (m2 + r))) = sumIval m3 (F kkIdx.val) := by
      have heq : m2 + (m3 - m2) = m3 := by omega
      rw [← sumIval_add, heq]
    have h3 : addI (sumIval m3 (F kkIdx.val))
        (sumIval (82 - m3) (fun r => F kkIdx.val (m3 + r))) = sumIval 82 (F kkIdx.val) := by
      have heq : m3 + (82 - m3) = 82 := by omega
      rw [← sumIval_add, heq]
    rw [h1, ← addI_assoc, h2, h3]
    dsimp only [F]
    rw [hmo_snd]

/-! ### 4c. Fast `k`-range-sharded `CayleySmoothedTable` checker -/

private theorem sumInt_nonneg {n : Nat} {f : Nat → Int} (hf : ∀ i, i < n → 0 ≤ f i) :
    0 ≤ sumInt n f := by
  induction n with
  | zero => change 0 ≤ (0 : Int); omega
  | succ m ih =>
    simp only [sumInt]
    have h1 := ih (fun i hi => hf i (Nat.lt_succ_of_lt hi))
    have h2 := hf m (Nat.lt_succ_self m)
    omega

private theorem sumInt_natAbs_zero {n : Nat} {f : Nat → Int}
    (h : sumInt n (fun i => Int.ofNat (f i).natAbs) = 0) :
    ∀ i, i < n → f i = 0 := by
  induction n with
  | zero => intro _ hi; exact absurd hi (Nat.not_lt_zero _)
  | succ m ih =>
    simp only [sumInt] at h
    have hsum : 0 ≤ sumInt m (fun i => Int.ofNat (f i).natAbs) :=
      sumInt_nonneg fun _ _ => by simp only [Int.ofNat_eq_natCast]; exact Int.natCast_nonneg _
    have hlast : 0 ≤ Int.ofNat (f m).natAbs := by
      simp only [Int.ofNat_eq_natCast]; exact Int.natCast_nonneg _
    have h0 : sumInt m (fun i => Int.ofNat (f i).natAbs) = 0 := by omega
    have hm : Int.ofNat (f m).natAbs = 0 := by omega
    intro i hi
    by_cases him : i < m
    · exact ih h0 i him
    · have heq : i = m := by omega
      subst heq
      simp only [Int.ofNat_eq_natCast] at hm
      omega

private theorem sumInt_band_eq (N lo hi : Nat) (H : Nat → Int)
    (hlo : ∀ j, j < lo → H j = 0)
    (hhi : ∀ j, hi ≤ j → H j = 0)
    (hN : ∀ j, N ≤ j → H j = 0)
    (hle : lo ≤ hi) :
    sumInt (hi - lo) (fun off => H (lo + off)) = sumInt N H := by
  let M := max N hi
  have hNM : N ≤ M := Nat.le_max_left N hi
  have hhiM : hi ≤ M := Nat.le_max_right N hi
  have h1 : sumInt M H = sumInt N H :=
    sumInt_pad_zero H hNM (fun j hj _ => hN j hj)
  have h2 : sumInt M H = sumInt hi H :=
    sumInt_pad_zero H hhiM (fun j hj _ => hhi j hj)
  have hsplit : hi = lo + (hi - lo) := by omega
  have h3 : sumInt hi H = sumInt lo H + sumInt (hi - lo) (fun off => H (lo + off)) := by
    conv => lhs; rw [hsplit]
    exact sumInt_add lo (hi - lo) H
  have h4 : sumInt lo H = 0 := by
    rw [sumInt_congr (g := fun _ => 0) (fun j hj => hlo j hj)]
    exact sumInt_zero lo
  omega

private theorem getWideCoeff_replicate_zero (nCells len idxM cell : Nat) :
    getWideCoeff nCells (Array.replicate len (0 : Int)) idxM cell = 0 := by
  unfold getWideCoeff
  by_cases h : idxM * nCells + cell < len <;> simp [Array.getD, h]

private theorem maxAbsInt_zero (n : Nat) : maxAbsInt n (fun _ => 0) = 0 := by
  induction n with
  | zero => rfl
  | succ m ih => simp [maxAbsInt, ih]

private theorem expandCayleySine4_88_snd (nCells : Nat) (sArr : Array (Array Int)) :
    (expandCayleySine4_88 nCells sArr).2 = Array.replicate (36 * nCells) 0 := rfl

private theorem getWideCoeff_expandCayleySine4_88_snd (nCells : Nat) (sArr : Array (Array Int))
    (idxM cell : Nat) :
    getWideCoeff nCells (expandCayleySine4_88 nCells sArr).2 idxM cell = 0 := by
  rw [expandCayleySine4_88_snd, getWideCoeff_replicate_zero]

private theorem mulSkipZero_zero_left (b : Int) : mulSkipZero 0 b = 0 := rfl

private theorem natAbs_zero_int : Int.ofNat (0 : Int).natAbs = 0 := rfl

private theorem getD_ofFn_const_zero (m n i j : Nat) :
    (((Array.ofFn fun (_ : Fin m) => Array.ofFn fun (_ : Fin n) => (0 : Int)).getD i #[]).getD
      j 0) = 0 := by
  by_cases hi : i < m
  · rw [getD_ofFn _ i _ hi]
    by_cases hj : j < n
    · rw [getD_ofFn _ j _ hj]
    · simp [Array.getD, hj]
  · simp [Array.getD, hi]

def cayleyGReFast (nBins n1Lim : Nat) (creArr : Array Int)
    (maPacks : Array (Array Vec16)) (idxM : Nat) : Array (Array Vec16) :=
  let nCells := nBins * nBins
  let nB := (nBins + 15) / 16
  let creCols : Array (Array Vec16) := Array.ofFn fun (jIdx : Fin nBins) =>
    packFn16 nBins (fun i => getWideCoeff nCells creArr idxM (nBins * i + jIdx.val))
  Array.ofFn fun (n1Idx : Fin n1Lim) =>
    let maP := maPacks.getD n1Idx.val #[]
    packFn16 nBins (fun j => dotVec16s nB (creCols.getD j #[]) maP)

def cayleyGammaAtK (kMax nBins : Nat) (binom : Array (Array Nat))
    (mids : Array (Array (Array Int × Int)))
    (midPacks gReAll : Array (Array (Array Vec16)))
    (sumCres maxCres : Array Int) (k : Nat) :
    Array (Array (Bool × Int × Int)) :=
  let nB := (nBins + 15) / 16
  Array.ofFn fun (mIdx : Fin 36) =>
    let idxM := mIdx.val
    let mSigned : Int := Int.ofNat idxM - 17
    let a := mSigned.natAbs
    let b := (1 - mSigned).natAbs
    let k0 := (a + b - 1) / 2
    if decide (k < k0 ∨ kMax < k) then #[]
    else
      let maRows := mids.getD a #[]
      let mbRows := mids.getD b #[]
      let gRows := gReAll.getD idxM #[]
      let mbPacks := midPacks.getD b #[]
      let sCre := sumCres.getD idxM 0
      let mCre := maxCres.getD idxM 0
      Array.ofFn fun (n1Idx : Fin (k - k0 + 1)) =>
        let n1 := n1Idx.val
        let n2 := k - k0 - n1
        let sma := (maRows.getD n1 (#[], 0)).2
        let smb := (mbRows.getD n2 (#[], 0)).2
        let pre := dotVec16s nB (gRows.getD n1 #[]) (mbPacks.getD n2 #[])
        let errRe := mCre * (Int.ofNat nBins * sma + Int.ofNat nBins * smb) + sCre
        let reIv := ivDivPosL (pre - errRe, pre + errRe) sh728_k
        let imIv := ivDivPosL (0, 0) sh728_k
        let denG := Int.ofNat (getBinom binom (n1 + n2) n1 * risingFact (n1 + n2) k0)
        let mr := toMid reIv (denG * sh48)
        let mi := toMid imIv (denG * sh48)
        (mr.1 && mi.1, mr.2, mi.2)

@[inline] def gAtKLookup (gAtK : Array (Array (Bool × Int × Int)))
    (k j1 j2 : Nat) : Int × Int :=
  if decide (j2 ≤ k) then
    let mSigned : Int := Int.ofNat j1 - Int.ofNat j2
    if decide (-17 ≤ mSigned ∧ mSigned ≤ 18) then
      let idxM := (mSigned + 17).toNat
      ((gAtK.getD idxM #[]).getD (min j1 j2) (false, 0, 0)).2
    else (0, 0)
  else (0, 0)

def kBlock1280FromAtK (kMax : Nat) (gAtK : Array (Array (Bool × Int × Int)))
    (bMidHi : MidTable) (k : Nat) : KBlock :=
  let mw := (2 * kMax + 1) / 3
  let maxD2 := min mw (kMax - k)
  let sgRe : Array Int := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    sumInt (16 * nB) fun off =>
      Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).1.natAbs
  let sgIm : Array Int := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    sumInt (16 * nB) fun off =>
      Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).2.natAbs
  let gReBands : Array (Array Vec16) := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    packVec16s nB (fun off => (gAtKLookup gAtK k j1 (16 * bLo + off)).1)
  let gImBands : Array (Array Vec16) := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    packVec16s nB (fun off => (gAtKLookup gAtK k j1 (16 * bLo + off)).2)
  let rowsQ2 : Array QBlock :=
    Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
      let q2 := q2Idx.val
      let q1 := k - q2
      let (b2Row, sb2) := (bMidHi.getD q2 #[]).getD q1 (#[], 0)
      let b2Pack := packArr16 (k + 1) b2Row
      let t1Cells : Array (Bool × Int × Int) := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        let j1 := j1Idx.val
        let bLo := (j1 - 18) / 16
        let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
        let dotRe := dotVec16sOff bLo nB (gReBands.getD j1 #[]) b2Pack
        let sgi := sgIm.getD j1 0
        let dotIm :=
          if sgi == 0 then 0
          else dotVec16sOff bLo nB (gImBands.getD j1 #[]) b2Pack
        let errRe := sgRe.getD j1 0 + sb2 + Int.ofNat (k + 1)
        let errIm := sgi + sb2 + Int.ofNat (k + 1)
        let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
        let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
        (mr.1 && mi.1, mr.2, mi.2)
      let okQ2 := (List.range (k + 2)).all fun j1 => (t1Cells.getD j1 (false, 0, 0)).1
      let rArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        (t1Cells.getD j1Idx.val (false, 0, 0)).2.1
      let iArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        (t1Cells.getD j1Idx.val (false, 0, 0)).2.2
      let srAbs := sumInt (k + 2) fun j1 => Int.ofNat (rArr.getD j1 0).natAbs
      let siAbs := sumInt (k + 2) fun j1 => Int.ofNat (iArr.getD j1 0).natAbs
      (okQ2, (rArr, srAbs), (iArr, siAbs))
  let okK := (List.range (maxD2 + 1)).all fun q2 =>
    (rowsQ2.getD q2 (false, (#[], 0), (#[], 0))).1
  let reQ2 := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
    (rowsQ2.getD q2Idx.val (false, (#[], 0), (#[], 0))).2.1
  let imQ2 := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
    (rowsQ2.getD q2Idx.val (false, (#[], 0), (#[], 0))).2.2
  (okK, reQ2, imQ2)

def smoothedTerm1280Fast (binom : Array (Array Nat)) (bMidLo : MidTable)
    (bMidLoPacks : Array (Array (Array Vec16)))
    (reQ2 imQ2 : Array MidRow) (reQ2Packs : Array (Array Vec16))
    (k d2 p2 : Nat) : Ival :=
  let q2 := d2 - p2
  if decide (p2 ≤ k + 1 ∧ q2 ≤ k) then
    let p1 := k + 1 - p2
    let q1 := k - q2
    let (b1Row, sb1) := (bMidLo.getD p2 #[]).getD p1 (#[], 0)
    let (_, stRe) := reQ2.getD q2 (#[], 0)
    let (t1Im, stIm) := imQ2.getD q2 (#[], 0)
    let b1P := (bMidLoPacks.getD p2 #[]).getD p1 #[]
    let t1ReP := reQ2Packs.getD q2 #[]
    let dotRe := dotVec16s ((k + 2 + 15) / 16) b1P t1ReP
    let dotIm :=
      if stIm == 0 then 0
      else sumInt (k + 2) fun j1 => b1Row.getD j1 0 * t1Im.getD j1 0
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

def checkRowEntriesShard (kLo kHi d2 start : Nat) (evalAt : Nat → Nat × Ival) :
    Nat → Nat → List (Nat × Ival) → Bool
  | 0, _, [] => true
  | rem + 1, t, (nE, ivE) :: rest =>
    let d1 := start + 2 * t
    let k := (d1 + d2 - 1) / 2
    let okE :=
      if decide (kLo ≤ k ∧ k < kHi) then
        let (nA, ivA) := evalAt d1
        decide (nE = nA ∧ ivE.lo = ivA.lo ∧ ivE.hi = ivA.hi)
      else true
    okE && checkRowEntriesShard kLo kHi d2 start evalAt rem (t + 1) rest
  | _, _, _ => false

def checkRowsShard (kMax kLo kHi : Nat) (evalEntry : Nat → Nat → Nat × Ival) :
    Nat → Nat → List RowI → Bool
  | 0, _, [] => true
  | rem + 1, d2, (m, ents) :: rest =>
    let nTot := 2 * kMax + 1
    let start := 1 - d2 % 2
    let cnt := (nTot - 3 * d2 - start) / 2 + 1
    decide (m = d2) &&
      checkRowEntriesShard kLo kHi d2 start (fun d1 => evalEntry d1 d2) cnt 0 ents &&
      checkRowsShard kMax kLo kHi evalEntry rem (d2 + 1) rest
  | _, _, _ => false

def cayleySine4SmoothedShardCheckK (kMax kLo kHi : Nat)
    (uArr : Array Nat) (sArr : Array (Array Int))
    (cn sn chyp se _ce ehyp : Nat) (expected : List RowI) : Bool :=
  if ¬ decide (kLo ≤ kHi ∧ kHi ≤ kMax + 1) then false
  else
    let nBins := uArr.size - 1
    let nCells := nBins * nBins
    let binom := binomArrK (kMax + 1)
    let tbl := lagTableDyad256_1280 uArr 18 kMax
    let midRes := extractMidTableK kMax nBins 18 sh616_k tbl
    let lagOK := midRes.1
    let mids := midRes.2
    let midPacks : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 19) =>
      let rows := mids.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin (kMax + 1)) => packArr16 nBins (rows.getD nIdx.val (#[], 0)).1
    let creArr := (expandCayleySine4_88 nCells sArr).1
    let sumCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
      sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells creArr mIdx.val cell).natAbs
    let maxCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
      maxAbsInt nCells fun cell => getWideCoeff nCells creArr mIdx.val cell
    let gReAll : Array (Array (Array Vec16)) := Array.ofFn fun (mIdx : Fin 36) =>
      let idxM := mIdx.val
      let mSigned : Int := Int.ofNat idxM - 17
      let a := mSigned.natAbs
      let b := (1 - mSigned).natAbs
      let k0 := (a + b - 1) / 2
      if decide (kMax < k0 ∨ kHi ≤ k0) then #[]
      else
        let n1Lim := min (kMax - k0 + 1) (kHi - k0)
        cayleyGReFast nBins n1Lim creArr (midPacks.getD a #[]) idxM
    let denM : Int := Int.ofNat (ehyp * chyp)
    let u0N : Int := Int.ofNat (ehyp * cn)
    let u1N : Int := -(Int.ofNat (se * sn))
    let v0N : Int := Int.ofNat (ehyp * sn)
    let v1N : Int := Int.ofNat (se * cn)
    let bRes := extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM)
    let bOK := bRes.1; let bMid640 := bRes.2.1; let bMid528 := bRes.2.2
    let mw := (2 * kMax + 1) / 3
    let bMidLoPacks : Array (Array (Array Vec16)) := Array.ofFn fun (bIdx : Fin (mw + 1)) =>
      let b := bIdx.val
      let tb := bMid528.getD b #[]
      Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
        let a := aIdx.val
        packArr16 (a + b + 1) (tb.getD a (#[], 0)).1
    let cntK := kHi - kLo
    let kSlice : Array (Bool × KBlock × Array (Array Vec16)) :=
      Array.ofFn fun (kOff : Fin cntK) =>
        let k := kLo + kOff.val
        let gAtK := cayleyGammaAtK kMax nBins binom mids midPacks gReAll sumCres maxCres k
        let gOKk := (List.range 36).all fun idxM =>
          let mSigned : Int := Int.ofNat idxM - 17
          let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
          if decide (k < k0 ∨ kMax < k) then true
          else (List.range (k - k0 + 1)).all fun n1 =>
            ((gAtK.getD idxM #[]).getD n1 (false, 0, 0)).1
        let kb := kBlock1280FromAtK kMax gAtK bMid640 k
        let maxD2 := min mw (kMax - k)
        let rePacks : Array (Array Vec16) := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
          packArr16 (k + 2) (kb.2.1.getD q2Idx.val (#[], 0)).1
        (gOKk && kb.1, kb, rePacks)
    let sliceOK := (List.range cntK).all fun off =>
      (kSlice.getD off (false, (false, #[], #[]), #[])).1
    let evalEntry (d1 d2 : Nat) : Nat × Ival :=
      let k := (d1 + d2 - 1) / 2
      let sl := kSlice.getD (k - kLo) (false, (false, #[], #[]), #[])
      let kb := sl.2.1
      let rePacks := sl.2.2
      (d1, sumIval (d2 + 1)
        (smoothedTerm1280Fast binom bMid528 bMidLoPacks kb.2.1 kb.2.2 rePacks k d2))
    let rowsOK := checkRowsShard kMax kLo kHi evalEntry (mw + 1) 0 expected
    let meshOK := dyadEdges256OK uArr && sine4BoundOK nCells sArr
    decide (18 ≤ kMax) && decide (0 < ehyp * chyp) && meshOK && lagOK && bOK &&
      sliceOK && rowsOK

private theorem gammaCell_congr (binom : Array (Array Nat)) (ov : OverlapBox)
    (idxM n1 n2 : Nat) (val : (Int × Int) × (Int × Int))
    (h : ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0)) = val) :
    gammaCell binom ov idxM n1 n2 =
      (let mSigned := Int.ofNat idxM - 17
       let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
       let denG : Int := Int.ofNat (getBinom binom (n1 + n2) n1 * risingFact (n1 + n2) k0)
       let mr := toMid val.1 (denG * sh48)
       let mi := toMid val.2 (denG * sh48)
       (mr.1 && mi.1, mr.2, mi.2)) := by
  unfold gammaCell
  have h1 : (let ovN1 := (ov.getD idxM #[]).getD n1 #[]; ovN1.getD n2 ((0, 0), (0, 0))) = val := h
  change
    (let p := ((ov.getD idxM #[]).getD n1 #[]).getD n2 ((0, 0), (0, 0))
     match p with
     | (reIv, imIv) =>
       let mSigned := Int.ofNat idxM - 17
       let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
       let denG : Int := Int.ofNat (getBinom binom (n1 + n2) n1 * risingFact (n1 + n2) k0)
       let mr := toMid reIv (denG * sh48)
       let mi := toMid imIv (denG * sh48)
       (mr.1 && mi.1, mr.2, mi.2)) = _
  rw [h1]

attribute [local irreducible] Array.ofFn lagTableDyad256_1280 extractMidTableK binomArrK
  risingFact sh616_k sh728_k sh48 in
private theorem cayleyGammaAtK_eq (kMax kHi : Nat) (uArr : Array Nat)
    (sArr : Array (Array Int)) (k idxM n1 : Nat)
    (hkHi : kHi ≤ kMax + 1) (hk : k < kHi) (hm : idxM < 36)
    (hk0 : ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2 ≤ k)
    (hn1 : n1 ≤ k -
      ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2) :
    let nBins := uArr.size - 1
    let nCells := nBins * nBins
    let binom := binomArrK (kMax + 1)
    let tbl := lagTableDyad256_1280 uArr 18 kMax
    let mids := (extractMidTableK kMax nBins 18 sh616_k tbl).2
    let midPacks : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 19) =>
      let rows := mids.getD aIdx.val #[]
      Array.ofFn fun (nIdx : Fin (kMax + 1)) => packArr16 nBins (rows.getD nIdx.val (#[], 0)).1
    let pair := expandCayleySine4_88 nCells sArr
    let creArr := pair.1
    let sumCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
      sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells creArr mIdx.val cell).natAbs
    let maxCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
      maxAbsInt nCells fun cell => getWideCoeff nCells creArr mIdx.val cell
    let gReAll : Array (Array (Array Vec16)) := Array.ofFn fun (mIdx : Fin 36) =>
      let im := mIdx.val
      let ms : Int := Int.ofNat im - 17
      let k0m := (ms.natAbs + (1 - ms).natAbs - 1) / 2
      if decide (kMax < k0m ∨ kHi ≤ k0m) then #[]
      else
        let n1Lim := min (kMax - k0m + 1) (kHi - k0m)
        cayleyGReFast nBins n1Lim creArr (midPacks.getD ms.natAbs #[]) im
    let ov :=
      (modeOverlapsWideK kMax 36 17 nBins nBins 18 sh616_k sh728_k pair.1 pair.2 tbl tbl).2
    let g := gammaCellsK kMax binom ov
    let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
    ((cayleyGammaAtK kMax nBins binom mids midPacks gReAll sumCres maxCres k).getD idxM #[]).getD
      n1 (false, 0, 0) =
      ((g.getD idxM #[]).getD n1 #[]).getD (k - k0 - n1) (false, 0, 0) := by
  intro nBins nCells binom tbl
  have hkMax : k ≤ kMax := by omega
  have ha : (Int.ofNat idxM - 17).natAbs < 19 := by
    simp only [Int.ofNat_eq_natCast]; omega
  have hb : (1 - (Int.ofNat idxM - 17)).natAbs < 19 := by
    simp only [Int.ofNat_eq_natCast]; omega
  let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
  have hn1_k0 : n1 < k - k0 + 1 := by omega
  have hn1_nr : n1 < kMax - k0 + 1 := by omega
  have hn2_nr : k - k0 - n1 < kMax - k0 + 1 - n1 := by omega
  have hn1_lim : n1 < min (kMax - k0 + 1) (kHi - k0) := by omega
  have hn1_km : n1 < kMax + 1 := by omega
  have hn2_km : k - k0 - n1 < kMax + 1 := by omega
  have hnot1 : decide (k < k0 ∨ kMax < k) = false :=
    Bool.eq_false_iff.mpr fun h => by have := of_decide_eq_true h; omega
  have hnot2 : ¬ (kMax < k0) := by omega
  have hnot3 : decide (kMax < k0 ∨ kHi ≤ k0) = false :=
    Bool.eq_false_iff.mpr fun h => by have := of_decide_eq_true h; omega
  dsimp only [cayleyGammaAtK, gammaCellsK, modeOverlapsWideK]
  cases hmid : extractMidTableK kMax nBins 18 sh616_k tbl with
  | mk lagOKv mids =>
    dsimp only
    rw [getD_ofFn _ idxM _ hm, getD_ofFn _ idxM _ hm]
    dsimp only
    simp only [k0] at hnot1 hnot2 hnot3 hn1_k0 hn1_nr hn2_nr hn1_lim
    simp only [hnot1, Bool.false_eq_true, ↓reduceIte]
    rw [getD_ofFn _ n1 _ hn1_k0, getD_ofFn _ idxM _ hm, getD_ofFn _ idxM _ hm,
      getD_ofFn _ idxM _ hm]
    dsimp only
    simp only [hnot3, Bool.false_eq_true, ↓reduceIte]
    unfold cayleyGReFast
    rw [getD_ofFn _ n1 _ hn1_lim, getD_ofFn _ _ _ hb, getD_ofFn _ _ _ hn2_km,
      getD_ofFn _ _ _ ha, getD_ofFn _ n1 _ hn1_km]
    simp only [hnot2, ↓reduceIte]
    rw [getD_ofFn _ n1 _ hn1_nr]
    simp only [Fin.val_mk]
    rw [getD_ofFn _ _ _ hn2_nr]
    rw [gammaCell_congr binom _ idxM n1 _ _ rfl]
    rw [getD_ofFn _ idxM _ hm]
    simp only [Fin.val_mk, show Int.ofNat 17 = (17 : Int) from rfl, hnot2, ↓reduceIte]
    rw [getD_ofFn _ n1 _ hn1_nr]
    simp only [Fin.val_mk]
    rw [getD_ofFn _ _ _ hn2_nr]
    dsimp only [packArr16]
    have hpre :
        dotVec16s ((nBins + 15) / 16)
          (packFn16 nBins fun j =>
            dotVec16s ((nBins + 15) / 16)
              ((Array.ofFn fun (jIdx : Fin nBins) =>
                packFn16 nBins fun i =>
                  getWideCoeff nCells (expandCayleySine4_88 nCells sArr).1 idxM
                    (nBins * i + jIdx.val)).getD j #[])
              (packFn16 nBins fun j =>
                ((mids.getD (Int.ofNat idxM - 17).natAbs #[]).getD n1 (#[], 0)).1.getD j 0))
          (packFn16 nBins fun j =>
            ((mids.getD (1 - (Int.ofNat idxM - 17)).natAbs #[]).getD (k - k0 - n1)
              (#[], 0)).1.getD j 0) =
        sumInt nBins fun j =>
          mulSkipZero
            (((Array.ofFn fun (n1Idx : Fin (kMax - k0 + 1)) =>
              Array.ofFn fun (jIdx : Fin nBins) =>
                sumInt nBins fun i =>
                  mulSkipZero
                    (getWideCoeff nCells (expandCayleySine4_88 nCells sArr).1 idxM
                      (nBins * i + jIdx.val))
                    (((mids.getD (Int.ofNat idxM - 17).natAbs #[]).getD
                      n1Idx.val (#[], 0)).1.getD i 0)).getD
              n1 #[]).getD j 0)
            (((mids.getD (1 - (Int.ofNat idxM - 17)).natAbs #[]).getD (k - k0 - n1)
              (#[], 0)).1.getD j 0) := by
      rw [dotVec16s_packFn16]
      refine sumInt_congr fun j hj => ?_
      rw [getD_ofFn _ n1 _ hn1_nr, getD_ofFn _ j _ hj, getD_ofFn _ j _ hj]
      dsimp only
      rw [dotVec16s_packFn16]
    dsimp only [nCells, k0] at hpre ⊢
    rw [hpre]
    simp only [getWideCoeff_expandCayleySine4_88_snd, mulSkipZero_zero_left, sumInt_zero,
      maxAbsInt_zero, natAbs_zero_int, getD_ofFn_const_zero, Int.zero_mul,
      Int.add_zero, Int.sub_zero]
    rfl

private theorem gAtKLookup_eq_gLookup704 {kMax : Nat}
    {gAtK : Array (Array (Bool × Int × Int))} {g : GammaCells} {k : Nat}
    (hk : k ≤ kMax)
    (hg : ∀ idxM < 36,
      let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
      k0 ≤ k → ∀ n1 ≤ k - k0,
        ((gAtK.getD idxM #[]).getD n1 (false, 0, 0)) =
          ((g.getD idxM #[]).getD n1 #[]).getD (k - k0 - n1) (false, 0, 0))
    (j1 j2 : Nat) (hj1 : j1 ≤ k + 1) (hj2 : j2 ≤ k) :
    gAtKLookup gAtK k j1 j2 = gLookup704 (gammaMidsK kMax g) k j1 j2 := by
  unfold gAtKLookup gLookup704
  have hle : decide (j2 ≤ k) = true := decide_eq_true hj2
  simp only [hle, ↓reduceIte]
  by_cases hband : decide (-17 ≤ Int.ofNat j1 - Int.ofNat j2 ∧
      Int.ofNat j1 - Int.ofNat j2 ≤ 18) = true
  · simp only [hband, ↓reduceIte]
    have hband' := of_decide_eq_true hband
    let idxM := (Int.ofNat j1 - Int.ofNat j2 + 17).toNat
    have hm : idxM < 36 := by
      dsimp only [idxM]; simp only [Int.ofNat_eq_natCast] at hband' ⊢; omega
    let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
    have hk0 : k0 ≤ k := by
      dsimp only [k0, idxM]; simp only [Int.ofNat_eq_natCast] at hband' ⊢; omega
    have hn1 : min j1 j2 ≤ k - k0 := by
      dsimp only [k0, idxM]; simp only [Int.ofNat_eq_natCast] at hband' ⊢; omega
    have hn2_eq : min (k + 1 - j1) (k - j2) = k - k0 - min j1 j2 := by
      dsimp only [k0, idxM]; simp only [Int.ofNat_eq_natCast] at hband' ⊢; omega
    have hnot : ¬ (kMax < k0) := by omega
    have hn1_nr : min j1 j2 < kMax - k0 + 1 := by omega
    have hn2_nr : k - k0 - min j1 j2 < kMax - k0 + 1 - min j1 j2 := by omega
    change ((gAtK.getD idxM #[]).getD (min j1 j2) (false, 0, 0)).2 =
      (((gammaMidsK kMax g).getD idxM #[]).getD (min j1 j2) #[]).getD
        (min (k + 1 - j1) (k - j2)) (0, 0)
    rw [hg idxM hm hk0 (min j1 j2) hn1, hn2_eq]
    unfold gammaMidsK
    rw [getD_ofFn _ idxM _ hm]
    dsimp only
    simp only [k0] at hnot hn1_nr hn2_nr
    simp only [hnot, ↓reduceIte]
    rw [getD_ofFn _ (min j1 j2) _ hn1_nr, getD_ofFn _ _ _ hn2_nr]
  · have hbf : decide (-17 ≤ Int.ofNat j1 - Int.ofNat j2 ∧
        Int.ofNat j1 - Int.ofNat j2 ≤ 18) = false :=
      Bool.eq_false_iff.mpr hband
    simp only [hbf, Bool.false_eq_true, ↓reduceIte]

attribute [local irreducible] Array.ofFn in
private theorem kBlock1280FromAtK_eq (kMax : Nat)
    (gAtK : Array (Array (Bool × Int × Int))) (g : GammaCells) (bMidHi : MidTable) (k : Nat)
    (hk : k ≤ kMax)
    (hg : ∀ idxM < 36,
      let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
      k0 ≤ k → ∀ n1 ≤ k - k0,
        ((gAtK.getD idxM #[]).getD n1 (false, 0, 0)) =
          ((g.getD idxM #[]).getD n1 #[]).getD (k - k0 - n1) (false, 0, 0)) :
    kBlock1280FromAtK kMax gAtK bMidHi k =
      kBlock1280 kMax (gammaMidsK kMax g) bMidHi k := by
  let gm := gammaMidsK kMax g
  have hband_zero (j1 j2 : Nat) :
      (j2 < 16 * ((j1 - 18) / 16) ∨
        16 * ((j1 - 18) / 16 + ((min (k + 1) (j1 + 18) + 15) / 16 - (j1 - 18) / 16)) ≤ j2) →
      gAtKLookup gAtK k j1 j2 = (0, 0) := by
    intro hor
    unfold gAtKLookup
    by_cases hj2 : j2 ≤ k
    · have hd : decide (j2 ≤ k) = true := decide_eq_true hj2
      have hnb : ¬ (-17 ≤ Int.ofNat j1 - Int.ofNat j2 ∧ Int.ofNat j1 - Int.ofNat j2 ≤ 18) := by
        simp only [Int.ofNat_eq_natCast]; omega
      have hdf : decide (-17 ≤ Int.ofNat j1 - Int.ofNat j2 ∧
          Int.ofNat j1 - Int.ofNat j2 ≤ 18) = false :=
        Bool.eq_false_iff.mpr fun h => hnb (of_decide_eq_true h)
      simp only [hd, hdf, Bool.false_eq_true, ↓reduceIte]
    · have hdf : decide (j2 ≤ k) = false :=
        Bool.eq_false_iff.mpr fun h => hj2 (of_decide_eq_true h)
      simp only [hdf, Bool.false_eq_true, ↓reduceIte]
  have hN_zero (j1 j2 : Nat) (hj2 : k + 1 ≤ j2) : gAtKLookup gAtK k j1 j2 = (0, 0) := by
    unfold gAtKLookup
    have hdf : decide (j2 ≤ k) = false :=
      Bool.eq_false_iff.mpr fun h => by have := of_decide_eq_true h; omega
    simp only [hdf, Bool.false_eq_true, ↓reduceIte]
  have hsgRe :
      (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        let j1 := j1Idx.val
        let bLo := (j1 - 18) / 16
        let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
        sumInt (16 * nB) fun off =>
          Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).1.natAbs) =
      (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k j1Idx.val j2).1.natAbs) := by
    refine congrArg Array.ofFn (funext fun j1Idx => ?_)
    dsimp only
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    have hdiff : 16 * (bLo + nB) - 16 * bLo = 16 * nB := by omega
    change sumInt (16 * nB) (fun off =>
      Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).1.natAbs) = _
    rw [← hdiff]
    rw [sumInt_band_eq (k + 1) (16 * bLo) (16 * (bLo + nB))
      (fun j2 => Int.ofNat (gAtKLookup gAtK k j1 j2).1.natAbs)
      (fun j2 h => by rw [hband_zero j1 j2 (Or.inl h)]; rfl)
      (fun j2 h => by rw [hband_zero j1 j2 (Or.inr h)]; rfl)
      (fun j2 h => by rw [hN_zero j1 j2 h]; rfl)
      (by omega)]
    exact sumInt_congr fun j2 hj2 => by
      rw [gAtKLookup_eq_gLookup704 hk hg j1 j2 (by omega) (by omega)]
  have hsgIm :
      (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        let j1 := j1Idx.val
        let bLo := (j1 - 18) / 16
        let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
        sumInt (16 * nB) fun off =>
          Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).2.natAbs) =
      (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
        sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k j1Idx.val j2).2.natAbs) := by
    refine congrArg Array.ofFn (funext fun j1Idx => ?_)
    dsimp only
    let j1 := j1Idx.val
    let bLo := (j1 - 18) / 16
    let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
    have hdiff : 16 * (bLo + nB) - 16 * bLo = 16 * nB := by omega
    change sumInt (16 * nB) (fun off =>
      Int.ofNat (gAtKLookup gAtK k j1 (16 * bLo + off)).2.natAbs) = _
    rw [← hdiff]
    rw [sumInt_band_eq (k + 1) (16 * bLo) (16 * (bLo + nB))
      (fun j2 => Int.ofNat (gAtKLookup gAtK k j1 j2).2.natAbs)
      (fun j2 h => by rw [hband_zero j1 j2 (Or.inl h)]; rfl)
      (fun j2 h => by rw [hband_zero j1 j2 (Or.inr h)]; rfl)
      (fun j2 h => by rw [hN_zero j1 j2 h]; rfl)
      (by omega)]
    exact sumInt_congr fun j2 hj2 => by
      rw [gAtKLookup_eq_gLookup704 hk hg j1 j2 (by omega) (by omega)]
  unfold kBlock1280FromAtK kBlock1280 qBlock1280 dotCells1280
  dsimp only
  have hrows :
      (Array.ofFn fun (q2Idx : Fin (min ((2 * kMax + 1) / 3) (kMax - k) + 1)) =>
        let q2 := q2Idx.val
        let q1 := k - q2
        let (b2Row, sb2) := (bMidHi.getD q2 #[]).getD q1 (#[], 0)
        let b2Pack := packArr16 (k + 1) b2Row
        let t1Cells : Array (Bool × Int × Int) := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          let j1 := j1Idx.val
          let bLo := (j1 - 18) / 16
          let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
          let dotRe := dotVec16sOff bLo nB
            ((Array.ofFn fun (x : Fin (k + 2)) =>
              let jx := x.val
              let bL := (jx - 18) / 16
              let nBx := (min (k + 1) (jx + 18) + 15) / 16 - bL
              packVec16s nBx (fun off => (gAtKLookup gAtK k jx (16 * bL + off)).1)).getD j1 #[])
            b2Pack
          let sgi := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).2.natAbs).getD j1 0
          let dotIm :=
            if sgi == 0 then 0
            else dotVec16sOff bLo nB
              ((Array.ofFn fun (x : Fin (k + 2)) =>
                let jx := x.val
                let bL := (jx - 18) / 16
                let nBx := (min (k + 1) (jx + 18) + 15) / 16 - bL
                packVec16s nBx (fun off => (gAtKLookup gAtK k jx (16 * bL + off)).2)).getD j1 #[])
              b2Pack
          let errRe := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).1.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let errIm := sgi + sb2 + Int.ofNat (k + 1)
          let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
          let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
          (mr.1 && mi.1, mr.2, mi.2)
        let okQ2 := (List.range (k + 2)).all fun j1 => (t1Cells.getD j1 (false, 0, 0)).1
        let rArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          (t1Cells.getD j1Idx.val (false, 0, 0)).2.1
        let iArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          (t1Cells.getD j1Idx.val (false, 0, 0)).2.2
        let srAbs := sumInt (k + 2) fun j1 => Int.ofNat (rArr.getD j1 0).natAbs
        let siAbs := sumInt (k + 2) fun j1 => Int.ofNat (iArr.getD j1 0).natAbs
        (okQ2, (rArr, srAbs), (iArr, siAbs))) =
      (Array.ofFn fun (q2Idx : Fin (min ((2 * kMax + 1) / 3) (kMax - k) + 1)) =>
        let q2 := q2Idx.val
        let q1 := k - q2
        let (b2Row, sb2) := (bMidHi.getD q2 #[]).getD q1 (#[], 0)
        let t1Cells : Array (Bool × Int × Int) := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          let j1 := j1Idx.val
          let dotRe := sumInt (k + 1) fun j2 =>
            mulSkipZero (gLookup704 gm k j1 j2).1 (b2Row.getD j2 0)
          let dotIm := sumInt (k + 1) fun j2 =>
            mulSkipZero (gLookup704 gm k j1 j2).2 (b2Row.getD j2 0)
          let errRe := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).1.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let errIm := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).2.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
          let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
          (mr.1 && mi.1, mr.2, mi.2)
        let okQ2 := (List.range (k + 2)).all fun j1 => (t1Cells.getD j1 (false, 0, 0)).1
        let rArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          (t1Cells.getD j1Idx.val (false, 0, 0)).2.1
        let iArr := Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          (t1Cells.getD j1Idx.val (false, 0, 0)).2.2
        let srAbs := sumInt (k + 2) fun j1 => Int.ofNat (rArr.getD j1 0).natAbs
        let siAbs := sumInt (k + 2) fun j1 => Int.ofNat (iArr.getD j1 0).natAbs
        (okQ2, (rArr, srAbs), (iArr, siAbs))) := by
    refine congrArg Array.ofFn (funext fun q2Idx => ?_)
    dsimp only
    have ht1 :
        (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          let j1 := j1Idx.val
          let bLo := (j1 - 18) / 16
          let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
          let b2Row := ((bMidHi.getD q2Idx.val #[]).getD (k - q2Idx.val) (#[], 0)).1
          let sb2 := ((bMidHi.getD q2Idx.val #[]).getD (k - q2Idx.val) (#[], 0)).2
          let b2Pack := packArr16 (k + 1) b2Row
          let dotRe := dotVec16sOff bLo nB
            ((Array.ofFn fun (x : Fin (k + 2)) =>
              let jx := x.val
              let bL := (jx - 18) / 16
              let nBx := (min (k + 1) (jx + 18) + 15) / 16 - bL
              packVec16s nBx (fun off => (gAtKLookup gAtK k jx (16 * bL + off)).1)).getD j1 #[])
            b2Pack
          let sgi := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).2.natAbs).getD j1 0
          let dotIm :=
            if sgi == 0 then 0
            else dotVec16sOff bLo nB
              ((Array.ofFn fun (x : Fin (k + 2)) =>
                let jx := x.val
                let bL := (jx - 18) / 16
                let nBx := (min (k + 1) (jx + 18) + 15) / 16 - bL
                packVec16s nBx (fun off => (gAtKLookup gAtK k jx (16 * bL + off)).2)).getD j1 #[])
              b2Pack
          let errRe := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).1.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let errIm := sgi + sb2 + Int.ofNat (k + 1)
          let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
          let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
          (mr.1 && mi.1, mr.2, mi.2)) =
        (Array.ofFn fun (j1Idx : Fin (k + 2)) =>
          let j1 := j1Idx.val
          let b2Row := ((bMidHi.getD q2Idx.val #[]).getD (k - q2Idx.val) (#[], 0)).1
          let sb2 := ((bMidHi.getD q2Idx.val #[]).getD (k - q2Idx.val) (#[], 0)).2
          let dotRe := sumInt (k + 1) fun j2 =>
            mulSkipZero (gLookup704 gm k j1 j2).1 (b2Row.getD j2 0)
          let dotIm := sumInt (k + 1) fun j2 =>
            mulSkipZero (gLookup704 gm k j1 j2).2 (b2Row.getD j2 0)
          let errRe := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).1.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let errIm := (Array.ofFn fun (x : Fin (k + 2)) =>
            sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).2.natAbs).getD j1 0 +
            sb2 + Int.ofNat (k + 1)
          let mr := toMid (dotRe - errRe, dotRe + errRe) sh784_k
          let mi := toMid (dotIm - errIm, dotIm + errIm) sh784_k
          (mr.1 && mi.1, mr.2, mi.2)) := by
      refine congrArg Array.ofFn (funext fun j1Idx => ?_)
      let j1 := j1Idx.val
      let bLo := (j1 - 18) / 16
      let nB := (min (k + 1) (j1 + 18) + 15) / 16 - bLo
      let b2Row := ((bMidHi.getD q2Idx.val #[]).getD (k - q2Idx.val) (#[], 0)).1
      let nV := (k + 1 + 15) / 16
      have hb2P : packArr16 (k + 1) b2Row =
          packVec16s nV (fun j => if j < 16 * nV then
            (if j < k + 1 then b2Row.getD j 0 else 0) else 0) := by
        unfold packArr16 packFn16
        refine congrArg (packVec16s nV) (funext fun j => ?_)
        by_cases hj : j < k + 1
        · have hjV : j < 16 * nV := by omega
          simp [hj, hjV]
        · simp [hj]
      have hdiff : 16 * (bLo + nB) - 16 * bLo = 16 * nB := by omega
      have hdot_gen (sel : Int × Int → Int) (h0 : sel (0, 0) = 0) :
          dotVec16sOff bLo nB
            (packVec16s nB (fun off => sel (gAtKLookup gAtK k j1 (16 * bLo + off))))
            (packArr16 (k + 1) b2Row) =
          sumInt (k + 1) (fun j2 =>
            mulSkipZero (sel (gLookup704 gm k j1 j2)) (b2Row.getD j2 0)) := by
        rw [hb2P, dotVec16sOff_pack bLo _ _ nB (Nat.le_refl _)]
        let H (j2 : Nat) : Int :=
          sel (gAtKLookup gAtK k j1 j2) *
            (if j2 < 16 * nV then (if j2 < k + 1 then b2Row.getD j2 0 else 0) else 0)
        have hcongr1 :
            (sumInt (16 * nB) fun off =>
              sel (gAtKLookup gAtK k j1 (16 * bLo + off)) *
                (if 16 * bLo + off < 16 * nV then
                  (if 16 * bLo + off < k + 1 then b2Row.getD (16 * bLo + off) 0 else 0)
                 else 0)) =
            sumInt (16 * (bLo + nB) - 16 * bLo) (fun off => H (16 * bLo + off)) := by
          rw [hdiff]
        rw [hcongr1]
        rw [sumInt_band_eq (k + 1) (16 * bLo) (16 * (bLo + nB)) H
          (fun j2 h => by dsimp only [H]; rw [hband_zero j1 j2 (Or.inl h), h0, Int.zero_mul])
          (fun j2 h => by dsimp only [H]; rw [hband_zero j1 j2 (Or.inr h), h0, Int.zero_mul])
          (fun j2 h => by dsimp only [H]; rw [hN_zero j1 j2 h, h0, Int.zero_mul])
          (by omega)]
        refine sumInt_congr fun j2 hj2 => ?_
        dsimp only [H]
        have hjV : j2 < 16 * nV := by omega
        simp only [hjV, hj2, ↓reduceIte]
        rw [gAtKLookup_eq_gLookup704 hk hg j1 j2 (by omega) (by omega), mulSkipZero_eq]
      dsimp only
      rw [getD_ofFn _ j1 _ j1Idx.isLt, hdot_gen Prod.fst rfl]
      have hdim :
          (if ((Array.ofFn fun (x : Fin (k + 2)) =>
              sumInt (k + 1) fun j2 => Int.ofNat (gLookup704 gm k x.val j2).2.natAbs).getD
                j1 0) == 0 then 0
           else dotVec16sOff bLo nB
             ((Array.ofFn fun (x : Fin (k + 2)) =>
               let jx := x.val
               let bL := (jx - 18) / 16
               let nBx := (min (k + 1) (jx + 18) + 15) / 16 - bL
               packVec16s nBx (fun off => (gAtKLookup gAtK k jx (16 * bL + off)).2)).getD j1 #[])
             (packArr16 (k + 1) b2Row)) =
          sumInt (k + 1) (fun j2 => mulSkipZero (gLookup704 gm k j1 j2).2 (b2Row.getD j2 0)) := by
        split <;> rename_i hsgi
        · rw [getD_ofFn _ j1 _ j1Idx.isLt] at hsgi
          have hz_all := sumInt_natAbs_zero (beq_iff_eq.mp hsgi)
          rw [sumInt_congr (g := fun _ => 0)]
          · exact (sumInt_zero (k + 1)).symm
          · intro j2 hj2
            rw [hz_all j2 hj2]; rfl
        · rw [getD_ofFn _ j1 _ j1Idx.isLt]
          exact hdot_gen Prod.snd rfl
      rw [hdim]
    rw [ht1]
  rw [hsgRe, hsgIm, hrows]

attribute [local irreducible] Array.ofFn in
private theorem smoothedTerm1280Fast_eq (kMax : Nat) (binom : Array (Array Nat))
    (bMidLo : MidTable) (reQ2 imQ2 : Array MidRow) (k d2 p2 : Nat)
    (hk : k ≤ kMax) (hd2 : d2 ≤ min ((2 * kMax + 1) / 3) (kMax - k)) (hp2 : p2 ≤ d2)
    (him : ∀ q2 < min ((2 * kMax + 1) / 3) (kMax - k) + 1,
      (imQ2.getD q2 (#[], 0)).2 =
        sumInt (k + 2) fun j1 => Int.ofNat ((imQ2.getD q2 (#[], 0)).1.getD j1 0).natAbs) :
    let mw := (2 * kMax + 1) / 3
    let bMidLoPacks : Array (Array (Array Vec16)) := Array.ofFn fun (bIdx : Fin (mw + 1)) =>
      let b := bIdx.val
      let tb := bMidLo.getD b #[]
      Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
        let a := aIdx.val
        packArr16 (a + b + 1) (tb.getD a (#[], 0)).1
    let maxD2 := min mw (kMax - k)
    let reQ2Packs : Array (Array Vec16) := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
      packArr16 (k + 2) (reQ2.getD q2Idx.val (#[], 0)).1
    smoothedTerm1280Fast binom bMidLo bMidLoPacks reQ2 imQ2 reQ2Packs k d2 p2 =
      smoothedTerm1280 binom bMidLo reQ2 imQ2 k d2 p2 := by
  intro mw bMidLoPacks maxD2 reQ2Packs
  unfold smoothedTerm1280Fast smoothedTerm1280
  dsimp only
  by_cases hpq : decide (p2 ≤ k + 1 ∧ d2 - p2 ≤ k) = true
  · simp only [hpq, ↓reduceIte]
    have hpq' := of_decide_eq_true hpq
    have hp2_mw : p2 < mw + 1 := by omega
    have hp1_lt : k + 1 - p2 < kMax + 2 - p2 := by omega
    have hq2_lt : d2 - p2 < maxD2 + 1 := by omega
    have hlen : k + 1 - p2 + p2 + 1 = k + 2 := by omega
    dsimp only [bMidLoPacks, reQ2Packs]
    rw [getD_ofFn _ p2 _ hp2_mw, getD_ofFn _ (k + 1 - p2) _ hp1_lt,
      getD_ofFn _ (d2 - p2) _ hq2_lt]
    dsimp only [packArr16]
    rw [hlen, dotVec16s_packFn16_mul]
    have hdim :
        (if (imQ2.getD (d2 - p2) (#[], 0)).2 == 0 then 0
         else sumInt (k + 2) fun j1 =>
           ((bMidLo.getD p2 #[]).getD (k + 1 - p2) (#[], 0)).1.getD j1 0 *
             (imQ2.getD (d2 - p2) (#[], 0)).1.getD j1 0) =
        sumInt (k + 2) fun j1 =>
          ((bMidLo.getD p2 #[]).getD (k + 1 - p2) (#[], 0)).1.getD j1 0 *
            (imQ2.getD (d2 - p2) (#[], 0)).1.getD j1 0 := by
      split <;> rename_i hst
      · have heq0 : sumInt (k + 2)
            (fun j1 => Int.ofNat ((imQ2.getD (d2 - p2) (#[], 0)).1.getD j1 0).natAbs) = 0 := by
          rw [← him (d2 - p2) hq2_lt]
          exact beq_iff_eq.mp hst
        have hz := sumInt_natAbs_zero heq0
        rw [sumInt_congr (g := fun _ => 0)]
        · exact (sumInt_zero (k + 2)).symm
        · intro j1 hj1; rw [hz j1 hj1, Int.mul_zero]
      · rfl
    rw [hdim]
  · have hpqf : decide (p2 ≤ k + 1 ∧ d2 - p2 ≤ k) = false :=
      Bool.eq_false_iff.mpr hpq
    simp only [hpqf, Bool.false_eq_true, ↓reduceIte]

private theorem checkRowEntriesShard_combine4 {k1 k2 k3 k4 d2 start : Nat}
    {ev0 ev1 ev2 ev3 : Nat → Nat × Ival} {target : Nat → Nat × Ival}
    (hk : k1 ≤ k2 ∧ k2 ≤ k3 ∧ k3 ≤ k4) :
    ∀ (cnt t : Nat) (ents : List (Nat × Ival)),
      (∀ r < cnt, (start + 2 * (t + r) + d2 - 1) / 2 < k4) →
      (∀ r < cnt,
        let d1 := start + 2 * (t + r)
        let k := (d1 + d2 - 1) / 2
        (k < k1 → ev0 d1 = target (t + r)) ∧
        (k1 ≤ k → k < k2 → ev1 d1 = target (t + r)) ∧
        (k2 ≤ k → k < k3 → ev2 d1 = target (t + r)) ∧
        (k3 ≤ k → k < k4 → ev3 d1 = target (t + r))) →
      checkRowEntriesShard 0 k1 d2 start ev0 cnt t ents = true →
      checkRowEntriesShard k1 k2 d2 start ev1 cnt t ents = true →
      checkRowEntriesShard k2 k3 d2 start ev2 cnt t ents = true →
      checkRowEntriesShard k3 k4 d2 start ev3 cnt t ents = true →
      ents = List.ofFn (fun (r : Fin cnt) => target (t + r.val))
  | 0, _, [], _, _, _, _, _, _ => rfl
  | 0, _, _ :: _, _, _, h0, _, _, _ => by simp [checkRowEntriesShard] at h0
  | _ + 1, _, [], _, _, h0, _, _, _ => by simp [checkRowEntriesShard] at h0
  | rem + 1, t, (nE, ivE) :: rest, hlt, hev, h0, h1, h2, h3 => by
    simp only [checkRowEntriesShard, Bool.and_eq_true] at h0 h1 h2 h3
    have hk_lt : (start + 2 * t + d2 - 1) / 2 < k4 := by
      have := hlt 0 (Nat.zero_lt_succ rem); simpa [Nat.add_zero] using this
    have heq0 := hev 0 (Nat.zero_lt_succ rem)
    simp only [Nat.add_zero] at heq0
    let k := (start + 2 * t + d2 - 1) / 2
    have hhead : (nE, ivE) = target t := by
      have pair_eq {pA : Nat × Ival}
          (hok : decide (nE = pA.1 ∧ ivE.lo = pA.2.lo ∧ ivE.hi = pA.2.hi) = true) :
          (nE, ivE) = pA := by
        cases pA with
        | mk nA ivA =>
          cases ivE; cases ivA
          simp only [decide_eq_true_eq] at hok
          rcases hok with ⟨rfl, rfl, rfl⟩; rfl
      by_cases c1 : k < k1
      · have hc : decide (0 ≤ k ∧ k < k1) = true := decide_eq_true ⟨Nat.zero_le _, c1⟩
        dsimp only [k] at hc
        have hok := h0.1; rw [hc] at hok; simp only [↓reduceIte] at hok
        exact (pair_eq hok).trans (heq0.1 c1)
      · by_cases c2 : k < k2
        · have hc : decide (k1 ≤ k ∧ k < k2) = true := decide_eq_true ⟨by omega, c2⟩
          dsimp only [k] at hc
          have hok := h1.1; rw [hc] at hok; simp only [↓reduceIte] at hok
          exact (pair_eq hok).trans (heq0.2.1 (by omega) c2)
        · by_cases c3 : k < k3
          · have hc : decide (k2 ≤ k ∧ k < k3) = true := decide_eq_true ⟨by omega, c3⟩
            dsimp only [k] at hc
            have hok := h2.1; rw [hc] at hok; simp only [↓reduceIte] at hok
            exact (pair_eq hok).trans (heq0.2.2.1 (by omega) c3)
          · have hc : decide (k3 ≤ k ∧ k < k4) = true := decide_eq_true ⟨by omega, hk_lt⟩
            dsimp only [k] at hc
            have hok := h3.1; rw [hc] at hok; simp only [↓reduceIte] at hok
            exact (pair_eq hok).trans (heq0.2.2.2 (by omega) hk_lt)
    have htail := checkRowEntriesShard_combine4 hk rem (t + 1) rest
      (fun r hr => by
        have h1 : t + 1 + r = t + (r + 1) := by omega
        rw [h1]
        exact hlt (r + 1) (Nat.succ_lt_succ hr))
      (fun r hr => by
        have h1 : t + 1 + r = t + (r + 1) := by omega
        rw [h1]
        exact hev (r + 1) (Nat.succ_lt_succ hr))
      h0.2 h1.2 h2.2 h3.2
    simp only [List.ofFn_succ]
    dsimp only [Fin.val_zero, Fin.val_succ]
    rw [Nat.add_zero, hhead, htail]
    refine congrArg ((target t) :: ·) (congrArg List.ofFn (funext fun r => ?_))
    exact congrArg target (by omega)

private theorem checkRowsShard_combine4 {kMax k1 k2 k3 : Nat}
    {ev0 ev1 ev2 ev3 target : Nat → Nat → Nat × Ival}
    (hk : k1 ≤ k2 ∧ k2 ≤ k3 ∧ k3 ≤ kMax + 1)
    (hev : ∀ d1 d2, d2 ≤ (2 * kMax + 1) / 3 →
      d1 + 3 * d2 ≤ 2 * kMax + 1 →
      let k := (d1 + d2 - 1) / 2
      (k < k1 → ev0 d1 d2 = target d1 d2) ∧
      (k1 ≤ k → k < k2 → ev1 d1 d2 = target d1 d2) ∧
      (k2 ≤ k → k < k3 → ev2 d1 d2 = target d1 d2) ∧
      (k3 ≤ k → k < kMax + 1 → ev3 d1 d2 = target d1 d2)) :
    ∀ (rem d2 : Nat) (rows : List RowI),
      d2 + rem = (2 * kMax + 1) / 3 + 1 →
      checkRowsShard kMax 0 k1 ev0 rem d2 rows = true →
      checkRowsShard kMax k1 k2 ev1 rem d2 rows = true →
      checkRowsShard kMax k2 k3 ev2 rem d2 rows = true →
      checkRowsShard kMax k3 (kMax + 1) ev3 rem d2 rows = true →
      rows = List.ofFn (fun (m : Fin rem) =>
        let dm := d2 + m.val
        let start := 1 - dm % 2
        let cnt := (2 * kMax + 1 - 3 * dm - start) / 2 + 1
        (dm, List.ofFn fun (t : Fin cnt) => target (start + 2 * t.val) dm))
  | 0, _, [], _, _, _, _, _ => rfl
  | 0, _, _ :: _, _, h0, _, _, _ => by simp [checkRowsShard] at h0
  | _ + 1, _, [], _, h0, _, _, _ => by simp [checkRowsShard] at h0
  | rem + 1, d2, (m, ents) :: rest, hsum, h0, h1, h2, h3 => by
    simp only [checkRowsShard, Bool.and_eq_true, decide_eq_true_eq] at h0 h1 h2 h3
    rcases h0 with ⟨⟨rfl, he0⟩, hr0⟩
    rcases h1 with ⟨⟨_, he1⟩, hr1⟩
    rcases h2 with ⟨⟨_, he2⟩, hr2⟩
    rcases h3 with ⟨⟨_, he3⟩, hr3⟩
    have hd2 : m ≤ (2 * kMax + 1) / 3 := by omega
    let start := 1 - m % 2
    let cnt := (2 * kMax + 1 - 3 * m - start) / 2 + 1
    have hents := checkRowEntriesShard_combine4 (target := fun t => target (start + 2 * t) m)
      hk cnt 0 ents
      (fun r hr => by dsimp only [start, cnt] at hr ⊢; omega)
      (fun r hr => by
        simp only [Nat.zero_add]
        exact hev (start + 2 * r) m hd2 (by dsimp only [start, cnt] at hr ⊢; omega))
      he0 he1 he2 he3
    have hrest := checkRowsShard_combine4 hk hev rem (m + 1) rest (by omega) hr0 hr1 hr2 hr3
    have hents' : ents = List.ofFn (fun (t : Fin cnt) => target (start + 2 * t.val) m) := by
      rw [hents]
      exact congrArg List.ofFn (funext fun r => by simp [Nat.zero_add])
    rw [List.ofFn_succ]
    dsimp only [Fin.val_zero, Fin.val_succ]
    simp only [Nat.add_zero]
    rw [hents', hrest]
    refine congrArg ((m, _) :: ·) (congrArg List.ofFn (funext fun r => ?_))
    have hdm : m + 1 + r.val = m + (r.val + 1) := by omega
    dsimp only
    rw [hdm]

private theorem list_all_range_iff {n : Nat} {p : Nat → Bool} :
    (List.range n).all p = true ↔ ∀ i < n, p i = true := by
  simp [List.all_eq_true, List.mem_range]

private theorem modeOverlapsWideK_fst (kMax nBins : Nat) (cre cim : Array Int)
    (tbl : Array (Array (Array (Int × Int))))
    (hlag : (extractMidTableK kMax nBins 18 sh616_k tbl).1 = true) :
    (modeOverlapsWideK kMax 36 17 nBins nBins 18 sh616_k sh728_k cre cim tbl tbl).1 = true := by
  unfold modeOverlapsWideK
  generalize extractMidTableK kMax nBins 18 sh616_k tbl = r1 at hlag ⊢
  cases r1; dsimp only at hlag ⊢; rw [hlag]; rfl

private theorem kBlock1280_im_snd (kMax : Nat) (gm : GammaMids) (bMid640 : MidTable)
    (k : Nat) (_hk_le : k ≤ kMax) (q2 : Nat)
    (hq2 : q2 < min ((2 * kMax + 1) / 3) (kMax - k) + 1) :
    ((kBlock1280 kMax gm bMid640 k).2.2.getD q2 (#[], 0)).2 =
      sumInt (k + 2) fun j1 =>
        Int.ofNat (((kBlock1280 kMax gm bMid640 k).2.2.getD q2 (#[], 0)).1.getD j1 0).natAbs := by
  unfold kBlock1280 qBlock1280
  dsimp only
  rw [getD_ofFn _ q2 _ hq2, getD_ofFn _ q2 _ hq2]

attribute [local irreducible] Array.ofFn lagTableDyad256_1280 extractMidTableK
  bTable1280K extractBMids1280K binomArrK expandCayleySine4_88 risingFact sh616_k sh728_k sh48
  cayleyGReFast cayleyGammaAtK kBlock1280FromAtK smoothedTerm1280Fast
  kBlock1280 gammaCellsK gammaMidsK modeOverlapsWideK smoothedTerm1280 checkRowsShard in
theorem cayleySine4SmoothedShards4_sound {kMax k1 k2 k3 : Nat}
    {uArr : Array Nat} {sArr : Array (Array Int)}
    {cn sn chyp se ce ehyp : Nat} {expected : List RowI}
    (hk : k1 ≤ k2 ∧ k2 ≤ k3 ∧ k3 ≤ kMax + 1)
    (h0 : cayleySine4SmoothedShardCheckK kMax 0 k1 uArr sArr cn sn chyp se ce ehyp expected =
      true)
    (h1 : cayleySine4SmoothedShardCheckK kMax k1 k2 uArr sArr cn sn chyp se ce ehyp expected =
      true)
    (h2 : cayleySine4SmoothedShardCheckK kMax k2 k3 uArr sArr cn sn chyp se ce ehyp expected =
      true)
    (h3 : cayleySine4SmoothedShardCheckK kMax k3 (kMax + 1) uArr sArr cn sn chyp se ce ehyp
      expected = true) :
    cayleySine4SmoothedRowsCheckK kMax uArr sArr cn sn chyp se ce ehyp expected = true := by
  rw [cayleySine4SmoothedRowsCheckK_iff]
  unfold cayleySine4SmoothedShardCheckK at h0 h1 h2 h3
  have hd0 : decide (0 ≤ k1 ∧ k1 ≤ kMax + 1) = true := decide_eq_true ⟨Nat.zero_le _, by omega⟩
  have hd1 : decide (k1 ≤ k2 ∧ k2 ≤ kMax + 1) = true := decide_eq_true ⟨hk.1, by omega⟩
  have hd2 : decide (k2 ≤ k3 ∧ k3 ≤ kMax + 1) = true := decide_eq_true ⟨hk.2.1, hk.2.2⟩
  have hd3 : decide (k3 ≤ kMax + 1 ∧ kMax + 1 ≤ kMax + 1) = true :=
    decide_eq_true ⟨hk.2.2, Nat.le_refl _⟩
  rw [hd0] at h0; rw [hd1] at h1; rw [hd2] at h2; rw [hd3] at h3
  simp only [eq_self, not_true_eq_false, ↓reduceIte] at h0 h1 h2 h3
  simp only [Bool.and_eq_true, list_all_range_iff] at h0 h1 h2 h3
  have hk18 : 18 ≤ kMax := of_decide_eq_true h0.1.1.1.1.1.1
  have hpos : 0 < ehyp * chyp := of_decide_eq_true h0.1.1.1.1.1.2
  have hmesh := h0.1.1.1.1.2
  have hlag := h0.1.1.1.2
  have hbOK := h0.1.1.2
  have hsl0 := h0.1.2
  have hrow0 := h0.2
  have hsl1 := h1.1.2
  have hrow1 := h1.2
  have hsl2 := h2.1.2
  have hrow2 := h2.2
  have hsl3 := h3.1.2
  have hrow3 := h3.2
  let nBins := uArr.size - 1
  let nCells := nBins * nBins
  let binom := binomArrK (kMax + 1)
  let tbl := lagTableDyad256_1280 uArr 18 kMax
  let pair := expandCayleySine4_88 nCells sArr
  let moRes := modeOverlapsWideK kMax 36 17 nBins nBins 18 sh616_k sh728_k pair.1 pair.2 tbl tbl
  let ov := moRes.2
  let g := gammaCellsK kMax binom ov
  let gm := gammaMidsK kMax g
  let denM : Int := Int.ofNat (ehyp * chyp)
  let u0N : Int := Int.ofNat (ehyp * cn)
  let u1N : Int := -(Int.ofNat (se * sn))
  let v0N : Int := Int.ofNat (ehyp * sn)
  let v1N : Int := Int.ofNat (se * cn)
  let bRes := extractBMids1280K kMax (bTable1280K kMax u0N u1N v0N v1N denM)
  let bMid640 := bRes.2.1
  let bMid528 := bRes.2.2
  let ks := kBlocks1280 kMax gm bMid640
  let mw := (2 * kMax + 1) / 3
  let mids := (extractMidTableK kMax nBins 18 sh616_k tbl).2
  let midPacks : Array (Array (Array Vec16)) := Array.ofFn fun (aIdx : Fin 19) =>
    let rows := mids.getD aIdx.val #[]
    Array.ofFn fun (nIdx : Fin (kMax + 1)) => packArr16 nBins (rows.getD nIdx.val (#[], 0)).1
  let creArr := pair.1
  let sumCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
    sumInt nCells fun cell => Int.ofNat (getWideCoeff nCells creArr mIdx.val cell).natAbs
  let maxCres : Array Int := Array.ofFn fun (mIdx : Fin 36) =>
    maxAbsInt nCells fun cell => getWideCoeff nCells creArr mIdx.val cell
  let bMidLoPacks : Array (Array (Array Vec16)) := Array.ofFn fun (bIdx : Fin (mw + 1)) =>
    let b := bIdx.val
    let tb := bMid528.getD b #[]
    Array.ofFn fun (aIdx : Fin (kMax + 2 - b)) =>
      packArr16 (aIdx.val + b + 1) (tb.getD aIdx.val (#[], 0)).1
  let shardSlice (kLo kHi : Nat) : Array (Bool × KBlock × Array (Array Vec16)) :=
    let gReAll : Array (Array (Array Vec16)) := Array.ofFn fun (mIdx : Fin 36) =>
      let idxM := mIdx.val
      let mSigned : Int := Int.ofNat idxM - 17
      let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
      if decide (kMax < k0 ∨ kHi ≤ k0) then #[]
      else cayleyGReFast nBins (min (kMax - k0 + 1) (kHi - k0)) creArr
        (midPacks.getD mSigned.natAbs #[]) idxM
    Array.ofFn fun (kOff : Fin (kHi - kLo)) =>
      let k := kLo + kOff.val
      let gAtK := cayleyGammaAtK kMax nBins binom mids midPacks gReAll sumCres maxCres k
      let gOKk := (List.range 36).all fun idxM =>
        let mSigned : Int := Int.ofNat idxM - 17
        let k0 := (mSigned.natAbs + (1 - mSigned).natAbs - 1) / 2
        if decide (k < k0 ∨ kMax < k) then true
        else (List.range (k - k0 + 1)).all fun n1 =>
          ((gAtK.getD idxM #[]).getD n1 (false, 0, 0)).1
      let kb := kBlock1280FromAtK kMax gAtK bMid640 k
      let maxD2 := min mw (kMax - k)
      let rePacks : Array (Array Vec16) := Array.ofFn fun (q2Idx : Fin (maxD2 + 1)) =>
        packArr16 (k + 2) (kb.2.1.getD q2Idx.val (#[], 0)).1
      (gOKk && kb.1, kb, rePacks)
  have hov_ok : moRes.1 = true := modeOverlapsWideK_fst kMax nBins pair.1 pair.2 tbl hlag
  have hk_props (k : Nat) (hk_lt : k < kMax + 1) :
      (∀ idxM < 36,
        let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
        k0 ≤ k → ∀ n1 ≤ k - k0,
          (((g.getD idxM #[]).getD n1 #[]).getD (k - k0 - n1) (false, 0, 0)).1 = true) ∧
      (kBlock1280 kMax gm bMid640 k).1 = true := by
    have fromShard (kLo kHi : Nat) (hle : kHi ≤ kMax + 1) (hlo : kLo ≤ k) (hhi : k < kHi)
        (hsl : ∀ off < kHi - kLo,
          ((shardSlice kLo kHi).getD off (false, (false, #[], #[]), #[])).1 = true) :
        (∀ idxM < 36,
          let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
          k0 ≤ k → ∀ n1 ≤ k - k0,
            (((g.getD idxM #[]).getD n1 #[]).getD (k - k0 - n1) (false, 0, 0)).1 = true) ∧
        (kBlock1280 kMax gm bMid640 k).1 = true := by
      have hoff : k - kLo < kHi - kLo := by omega
      have hkp : kLo + (k - kLo) = k := by omega
      have hcell := hsl (k - kLo) hoff
      dsimp only [shardSlice] at hcell
      rw [getD_ofFn _ (k - kLo) _ hoff] at hcell
      dsimp only at hcell
      rw [hkp] at hcell
      simp only [Bool.and_eq_true, list_all_range_iff] at hcell
      have hgeq (idxM : Nat) (hm : idxM < 36)
          (hk0 : ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2 ≤ k)
          (n1 : Nat)
          (hn1 : n1 ≤ k -
            ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2) :=
        cayleyGammaAtK_eq kMax kHi uArr sArr k idxM n1 hle hhi hm hk0 hn1
      refine ⟨fun idxM hm hk0 n1 hn1 => ?_, ?_⟩
      · have hg1 := hcell.1 idxM hm
        have hnot : decide (k < ((Int.ofNat idxM - 17).natAbs +
            (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2 ∨ kMax < k) = false :=
          Bool.eq_false_iff.mpr fun h => by have := of_decide_eq_true h; omega
        rw [hnot] at hg1
        simp only [Bool.false_eq_true, ↓reduceIte, list_all_range_iff] at hg1
        have hok_n1 := hg1 n1 (by omega)
        rw [hgeq idxM hm hk0 n1 hn1] at hok_n1
        exact hok_n1
      · have hkeq := kBlock1280FromAtK_eq kMax _ g bMid640 k (by omega)
          (fun idxM hm hk0 n1 hn1 => hgeq idxM hm hk0 n1 hn1)
        rw [← hkeq]
        exact hcell.2
    by_cases c1 : k < k1
    · exact fromShard 0 k1 (by omega) (Nat.zero_le _) c1 hsl0
    · by_cases c2 : k < k2
      · exact fromShard k1 k2 (by omega) (by omega) c2 hsl1
      · by_cases c3 : k < k3
        · exact fromShard k2 k3 hk.2.2 (by omega) c3 hsl2
        · exact fromShard k3 (kMax + 1) (Nat.le_refl _) (by omega) hk_lt hsl3
  have hgOK : gammaOKK kMax g = true := by
    unfold gammaOKK
    rw [list_all_range_iff]
    intro idxM hm
    dsimp only
    split
    · rfl
    · rename_i hnot
      rw [list_all_range_iff]
      intro n1 hn1
      rw [list_all_range_iff]
      intro n2 hn2
      let k0 := ((Int.ofNat idxM - 17).natAbs + (1 - (Int.ofNat idxM - 17)).natAbs - 1) / 2
      have hk_lt : k0 + n1 + n2 < kMax + 1 := by dsimp only [k0] at *; omega
      have hpr := (hk_props (k0 + n1 + n2) hk_lt).1 idxM hm (by omega) n1 (by omega)
      have heq_n2 : k0 + n1 + n2 - k0 - n1 = n2 := by omega
      rwa [heq_n2] at hpr
  have hksOK : ((List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1) = true := by
    rw [list_all_range_iff]
    intro k hk_lt
    dsimp only [ks, kBlocks1280]
    rw [getD_ofFn _ k _ hk_lt]
    exact (hk_props k hk_lt).2
  have heval_shard (kLo kHi : Nat) (hle : kHi ≤ kMax + 1)
      (d1 d2 : Nat) (hd2 : d2 ≤ (2 * kMax + 1) / 3) (hdeg : d1 + 3 * d2 ≤ 2 * kMax + 1)
      (_hlo : kLo ≤ (d1 + d2 - 1) / 2) (hhi : (d1 + d2 - 1) / 2 < kHi) :
      let k := (d1 + d2 - 1) / 2
      let sl := (shardSlice kLo kHi).getD (k - kLo) (false, (false, #[], #[]), #[])
      let kb := sl.2.1
      let rePacks := sl.2.2
      (d1, sumIval (d2 + 1)
        (smoothedTerm1280Fast binom bMid528 bMidLoPacks kb.2.1 kb.2.2 rePacks k d2)) =
      smoothedRowEntry1280 binom bMid528 ks d1 d2 := by
    dsimp only [shardSlice]
    let k := (d1 + d2 - 1) / 2
    have hoff : k - kLo < kHi - kLo := by omega
    have hkp : kLo + (k - kLo) = k := by omega
    have hk_le : k ≤ kMax := by dsimp only [k]; omega
    have hk_lt : k < kMax + 1 := by omega
    have hd2_min : d2 ≤ min ((2 * kMax + 1) / 3) (kMax - k) := by dsimp only [k]; omega
    rw [getD_ofFn _ (k - kLo) _ hoff]
    dsimp only
    rw [hkp]
    have hkeq := kBlock1280FromAtK_eq kMax _ g bMid640 k hk_le
      (fun idxM hm hk0 n1 hn1 => cayleyGammaAtK_eq kMax kHi uArr sArr k idxM n1 hle hhi hm hk0 hn1)
    rw [hkeq]
    unfold smoothedRowEntry1280
    dsimp only [ks, kBlocks1280]
    rw [getInternal_ofFn_ite _ k _ hk_lt]
    refine congrArg (d1, ·) (sumIval_congr fun p2 hp2 => ?_)
    have him := kBlock1280_im_snd kMax gm bMid640 k hk_le
    dsimp only [gm] at him ⊢
    rcases hkb0 : kBlock1280 kMax (gammaMidsK kMax g) bMid640 k with ⟨ok_k, reQ2, imQ2⟩
    rw [hkb0] at him
    dsimp only at him ⊢
    exact smoothedTerm1280Fast_eq kMax binom bMid528 reQ2 imQ2 k d2 p2
      hk_le hd2_min (by omega) him
  have hrows_eq : expected = smoothedRows1280 kMax binom bMid528 ks := by
    have hc := checkRowsShard_combine4 (kMax := kMax)
      (target := smoothedRowEntry1280 binom bMid528 ks) hk
      (fun d1 d2 hd2 hdeg =>
        ⟨fun hlt => heval_shard 0 k1 (by omega) d1 d2 hd2 hdeg (Nat.zero_le _) hlt,
         fun hlo hlt => heval_shard k1 k2 (by omega) d1 d2 hd2 hdeg hlo hlt,
         fun hlo hlt => heval_shard k2 k3 hk.2.2 d1 d2 hd2 hdeg hlo hlt,
         fun hlo hlt => heval_shard k3 (kMax + 1) (Nat.le_refl _) d1 d2 hd2 hdeg hlo hlt⟩)
      ((2 * kMax + 1) / 3 + 1) 0 expected (Nat.zero_add _) hrow0 hrow1 hrow2 hrow3
    rw [hc]
    unfold smoothedRows1280
    refine congrArg List.ofFn (funext fun m => ?_)
    have hm0 : 0 + m.val = m.val := Nat.zero_add m.val
    dsimp only
    rw [hm0]
  unfold computeCayleySine4SmoothedRowsK
  change
    (match moRes with
     | (lagOK, ov688) =>
       let g' := gammaCellsK kMax binom ov688
       let gm' := gammaMidsK kMax g'
       match bRes with
       | (bOK, bMid640', bMid528') =>
         let ks' := kBlocks1280 kMax gm' bMid640'
         let rows' := smoothedRows1280 kMax binom bMid528' ks'
         let ok' := (List.range (kMax + 1)).all fun k => (ks'.getD k (false, #[], #[])).1
         (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) &&
           (dyadEdges256OK uArr && sine4BoundOK nCells sArr) && lagOK &&
           gammaOKK kMax g' && bOK && ok', rows')) = (true, expected)
  have hbOK' : bRes.1 = true := hbOK
  generalize hmo_eq : moRes = moVal at hov_ok ⊢
  generalize hbr_eq : bRes = brVal at hbOK' ⊢
  have hov_snd : ov = moVal.2 := by dsimp only [ov]; rw [hmo_eq]
  have hbr_21 : bMid640 = brVal.2.1 := by dsimp only [bMid640]; rw [hbr_eq]
  have hbr_22 : bMid528 = brVal.2.2 := by dsimp only [bMid528]; rw [hbr_eq]
  rcases moVal with ⟨lagOKv, ovv⟩
  rcases brVal with ⟨bOKv, bm640v, bm528v⟩
  dsimp only at hov_ok hbOK' hov_snd hbr_21 hbr_22 ⊢
  subst hov_snd; subst hbr_21; subst hbr_22
  have hbool' : (decide (18 ≤ kMax) && decide (0 < ehyp * chyp) &&
      (dyadEdges256OK uArr && sine4BoundOK nCells sArr) &&
      lagOKv && gammaOKK kMax g && bOKv &&
      ((List.range (kMax + 1)).all fun k => (ks.getD k (false, #[], #[])).1)) = true := by
    rw [decide_eq_true hk18, decide_eq_true hpos, hmesh.1, hmesh.2, hov_ok, hgOK, hbOK', hksOK]
    rfl
  exact Prod.ext hbool' hrows_eq.symm

end Grothe.Upper.Kernel.CayleyCell
