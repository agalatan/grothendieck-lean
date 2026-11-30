import Mathlib.Data.Rat.Defs
import Mathlib.Data.Nat.Choose.Basic

/-!
# Computable pure-integer Bernstein checker for real third-chaos SOS slab certificates

This standalone module verifies each of the 24 real third-chaos (`Chaos3`) Malliavin–Stein SOS
slab witnesses (`Grothe/Chaos/Third/Rows/Row00.lean`..`Row23.lean`) via proof-producing kernel
reduction (`decide +kernel`) with zero heavy analysis imports.

Every finite-segment check (`k = 0, …, K - 1`) is performed in pure `List Int` arithmetic in the
local unit coordinate `w = (r - a_k) / h_k ∈ [0, 1]` at the universal integer scale
`chaos3SOSScale = 192 * 10^21`, completely avoiding rational GCD reduction inside the segment loop.

Analytic soundness (`chaos3SOSRow_sound`) is proved in `Grothe/Chaos/Third/SOSSound.lean`.
-/

namespace Grothe.Chaos.Third

/-! ### Pure-integer univariate polynomial operations and Bernstein subdivision -/

def pAdd : List Int → List Int → List Int
  | [], q => q
  | p, [] => p
  | a :: p, b :: q => (a + b) :: pAdd p q

def pSub : List Int → List Int → List Int
  | [], q => q.map (- ·)
  | p, [] => p
  | a :: p, b :: q => (a - b) :: pSub p q

def pScale (c : Int) (p : List Int) : List Int :=
  p.map (c * ·)

def pMul : List Int → List Int → List Int
  | [], _ => []
  | a :: p, q => pAdd (pScale a q) (0 :: pMul p q)

/-- Check that all coefficients past degree `d` vanish. -/
def pTrimOK (d : ℕ) (p : List Int) : Bool :=
  (p.drop (d + 1)).all (· == 0)

/-- Horner composition `p(a + w t)` truncated to degree `d`. -/
def pAffineAux (p : List Int) (a w : Int) : ℕ → List Int → List Int
  | 0, acc => acc
  | j + 1, acc => pAffineAux p a w j (pAdd (pMul acc [a, w]) [p.getD j 0])

def pAffine (p : List Int) (d : ℕ) (a w : Int) : List Int :=
  pAffineAux p a w (d + 1) []

/-- `D^d * p(x / D) = ∑_{k=0}^d (p_k * D^{d-k}) x^k`. -/
def pScalePow (D : Int) (d : ℕ) (p : List Int) : List Int :=
  (List.range (d + 1)).map fun k ↦ p.getD k 0 * D ^ (d - k)

/-- `lcm_{k ≤ d} C(d, k)`. -/
def lcmChoose (d : ℕ) : ℕ :=
  (List.range (d + 1)).foldl (fun acc j ↦ Nat.lcm acc (d.choose j)) 1

/-- Scaled integer Bernstein coefficients of `p(a + w t)` on `t ∈ [0, 1]` (scale `lcmChoose d`). -/
def toBernSeg (p : List Int) (d : ℕ) (a w : Int) : List Int :=
  let q := pAffine p d a w
  let M := lcmChoose d
  (List.range (d + 1)).map fun m ↦
    (List.range (m + 1)).foldl (fun acc k ↦
      acc + q.getD k 0 * ((m.choose k * (M / d.choose k) : ℕ) : Int)) 0

/-- Scaled integer Bernstein coefficients of `(1 - t)^d p(a + w t / (1 - t))` on `t ∈ [0, 1)`. -/
def toBernRay (p : List Int) (d : ℕ) (a w : Int) : List Int :=
  let q := pAffine p d a w
  let M := lcmChoose d
  (List.range (d + 1)).map fun k ↦
    q.getD k 0 * ((M / d.choose k : ℕ) : Int)

/-- One unscaled de Casteljau sum step `b_i ↦ b_i + b_{i+1}`. -/
def dcStep : List Int → List Int
  | x :: y :: rest => (x + y) :: dcStep (y :: rest)
  | _ => []

/-- Build left and right half Bernstein vectors (scaled by `2^d`) in one pass. -/
def dcSplitAux : ℕ → List Int → List Int → List Int × List Int
  | 0, [x], rAcc => ([x], x :: rAcc)
  | 0, _, rAcc => ([], rAcc)
  | k + 1, cur, rAcc =>
    let h := cur.headD 0
    let t := cur.getLastD 0
    let sh : Int := (2 : Int) ^ (k + 1)
    let (ls, rs) := dcSplitAux k (dcStep cur) ((t * sh) :: rAcc)
    ((h * sh) :: ls, rs)

def dcSplit (b : List Int) : List Int × List Int :=
  match b with
  | [] => ([], [])
  | _ :: _ => dcSplitAux (b.length - 1) b []

/-! ### Fixed integer scales -/

/-- Scale `10^15` for the 21 row scalar parameters (`lam`, `m_ker`, `m_w`, `gam`, `lam_nu2`,
`eta_high`, `tail_xi`). -/
def chaos3ScalarScale : Int := 1000000000000000

/-- Scale `10^10` for `sqrt_m_ub`. -/
def chaos3SqrtMScale : Int := 10000000000

/-- Universal polynomial coefficient scale `192 * 10^21 = 192000000 * chaos3ScalarScale`, divisible
by `64000000 * chaos3ScalarScale`, `9600 * kden`, and `chaos3SqrtMScale * kden` for every row. -/
def chaos3SOSScale : Int := 192000000000000000000000

/-- Ratio `chaos3SOSScale / chaos3ScalarScale = 192000000 = 3 * 20^6`. -/
def chaos3SOSPerScalar : Int := 192000000

/-- Common denominator `55125 * 10^34` for the 4-corner `(s_ep, θ)` envelope scalars. -/
def chaos3CornerDen : ℕ := 551250000000000000000000000000000000000

/-! ### Strict integer Bernstein positivity checks -/

/-- Auto-bisecting strict pure-integer Bernstein positivity check (`0 < b_i` on every leaf). -/
def bernAutoStrictOK : ℕ → List Int → Bool
  | 0, b => !b.isEmpty && b.all (fun x => decide (0 < x))
  | depth + 1, b =>
    (!b.isEmpty && b.all (fun x => decide (0 < x))) ||
      let (bl, br) := dcSplit b
      bernAutoStrictOK depth bl && bernAutoStrictOK depth br

/-- Verify `0 < evalInt p w` for all `w ∈ [0, 1]`. -/
def unitSegStrictOK (d : ℕ) (p : List Int) (depth : ℕ := 12) : Bool :=
  pTrimOK d p && bernAutoStrictOK depth (toBernSeg p d 0 1)

/-- Verify `0 < evalInt p r` for all `r ∈ [a, ∞)` via `r = a + w t / (1 - t)`, `t ∈ [0, 1)`. -/
def rayIntStrictOK (d : ℕ) (a w : Int) (p : List Int) (depth : ℕ := 12) : Bool :=
  decide (0 < w) && pTrimOK d p && bernAutoStrictOK depth (toBernRay p d a w)

/-- Verify `0 < evalInt p x` for all `x ∈ [lo, hi]` (exact rational endpoints `lo < hi`). -/
def segRatStrictOK (d : ℕ) (lo hi : ℚ) (p : List Int) (depth : ℕ := 12) : Bool :=
  decide (lo < hi) && pTrimOK d p &&
    let D : ℕ := Nat.lcm lo.den hi.den
    let a : Int := (lo * (D : ℚ)).num
    let w : Int := ((hi - lo) * (D : ℚ)).num
    let ps := pScalePow (D : Int) d p
    bernAutoStrictOK depth (toBernSeg ps d a w)

/-! ### Polynomial `3 × 3` and `4 × 4` symmetric determinants over `List Int` -/

/-- Exact `3 × 3` symmetric determinant over `List Int` (matching `Chaos3Stein.symDet3`). -/
def pSymDet3 (a00 a01 a02 a11 a12 a22 : List Int) : List Int :=
  pAdd
    (pSub
      (pMul a00 (pSub (pMul a11 a22) (pMul a12 a12)))
      (pMul a01 (pSub (pMul a01 a22) (pMul a12 a02))))
    (pMul a02 (pSub (pMul a01 a12) (pMul a11 a02)))

/-- Exact `4 × 4` symmetric determinant over `List Int` (matching `Chaos3Stein.symDet4`). -/
def pSymDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) : List Int :=
  let t0 := pMul a00
    (pAdd (pSub (pMul a11 (pSub (pMul a22 a33) (pMul a23 a23)))
                (pMul a12 (pSub (pMul a12 a33) (pMul a23 a13))))
          (pMul a13 (pSub (pMul a12 a23) (pMul a22 a13))))
  let t1 := pMul a01
    (pAdd (pSub (pMul a01 (pSub (pMul a22 a33) (pMul a23 a23)))
                (pMul a12 (pSub (pMul a02 a33) (pMul a23 a03))))
          (pMul a13 (pSub (pMul a02 a23) (pMul a22 a03))))
  let t2 := pMul a02
    (pAdd (pSub (pMul a01 (pSub (pMul a12 a33) (pMul a13 a23)))
                (pMul a11 (pSub (pMul a02 a33) (pMul a03 a23))))
          (pMul a13 (pSub (pMul a02 a13) (pMul a12 a03))))
  let t3 := pMul a03
    (pAdd (pSub (pMul a01 (pSub (pMul a12 a23) (pMul a22 a13)))
                (pMul a11 (pSub (pMul a02 a23) (pMul a22 a03))))
          (pMul a12 (pSub (pMul a02 a13) (pMul a12 a03))))
  pSub (pAdd (pSub t0 t1) t2) t3

/-! ### Prefix sums for spline primitives -/

/-- Prefix sums `[acc, acc + d_0, acc + d_0 + d_1, …]`. -/
def prefixSumsAux : Int → List Int → List Int
  | acc, [] => [acc]
  | acc, d :: ds => acc :: prefixSumsAux (acc + d) ds

def prefixSums (ds : List Int) : List Int :=
  prefixSumsAux 0 ds

/-! ### Row certificate data structure -/

/-- One slab certificate for real third chaos `s = E(F^4) - 3 ∈ [sLo, sHi]`.
Knots are stored as `u_k : ℕ` representing `a_k = u_k / 20`. Knot arrays are stored at integer
denominator `kden`; `sqrtMUb` is scaled by `10^10`; all other scalar parameters are scaled by
`10^15`. -/
structure Chaos3SOSRow where
  sLo : ℚ
  sHi : ℚ
  bound : ℚ
  sigLo : ℚ
  sigHi : ℚ
  rAnch : ℚ
  xLo : ℚ
  kden : ℕ
  knots : List ℕ
  lam0 : Int
  lam1 : Int
  lam2 : Int
  lam3 : Int
  m00 : Int
  m01 : Int
  m11 : Int
  mu00 : Int
  mu01 : Int
  mu11 : Int
  gvt : Int
  gve : Int
  lamNu2 : Int
  sqrtMUb : Int
  lamE3 : Int
  lamE4 : Int
  deltaM11 : Int
  xt0Tail : Int
  xt2Tail : Int
  xe0Tail : Int
  xe2Tail : Int
  xteTail : Int
  phi1 : List Int
  phi1B2 : List Int
  phi1B3 : List Int
  phi2 : List Int
  phi3 : List Int
  phi8 : List Int
  psi4 : List Int
  psi7 : List Int
  psi9 : List Int
  lB : List Int
  ae : List Int
  t2 : List Int
  lnu0 : List Int
  lnuOp : List Int
  alphaOp : List Int
  alpha1 : List Int
  xiWe : List Int
  st : List Int
  se : List Int
  ste : List Int
  see2 : List Int
  ste2 : List Int
  tau3 : List (List Int)
  nu0Sq : List (List Int)
  opC : List (List Int)
  c1Nu1 : List (List Int)
  q03 : List (List Int)

/-! ### Knot primitive tables (in units of `1 / (240 * kden)`) -/

def trapDeltas240 (knots : List ℕ) (arr : List Int) (K : ℕ) : List Int :=
  (List.range K).map fun j =>
    let dj : Int := (knots.getD (j + 1) 0 : Int) - (knots.getD j 0 : Int)
    6 * (arr.getD j 0 + arr.getD (j + 1) 0) * dj

def g1Deltas240 (knots : List ℕ) (phi1 b2 : List Int) (K : ℕ) : List Int :=
  (List.range K).map fun j =>
    let dj : Int := (knots.getD (j + 1) 0 : Int) - (knots.getD j 0 : Int)
    (6 * (phi1.getD j 0 + phi1.getD (j + 1) 0) + 2 * b2.getD j 0) * dj

def hKnots240 (knots : List ℕ) (psi : List Int) (K : ℕ) : List Int :=
  let ps := prefixSums (trapDeltas240 knots psi K)
  let tot := ps.getD K 0
  ps.map (· - tot)

/-! ### Finite-segment check (`w ∈ [0, 1]`) -/

/-- Verify all 9 sub-cone and `4 × 4` SOS minor conditions on segment `k ∈ {0, …, K - 1}`. -/
def checkChaos3Seg (r : Chaos3SOSRow) (g1Kn g2Kn g3Kn g8Kn h4Kn h7Kn h9Kn : List Int)
    (k : ℕ) : Bool :=
  let kd : Int := (r.kden : Int)
  let kMul : Int := chaos3SOSScale / kd
  let primMul : Int := chaos3SOSScale / (240 * kd)
  let rprimMul : Int := chaos3SOSScale / (4800 * kd)
  let smRatio : Int := chaos3SOSScale / (chaos3SqrtMScale * kd)
  let opMul : Int := 3 * r.sqrtMUb * smRatio
  let weMul : Int := 4 * r.sqrtMUb * smRatio
  let S : Int := chaos3SOSPerScalar
  let lam0S : Int := S * r.lam0
  let lam1V : Int := (S / 400) * r.lam1
  let lam2V : Int := (S / 160000) * r.lam2
  let lam3V : Int := (S / 64000000) * r.lam3
  let rNeg1 : Int := chaos3SOSScale / 20
  let gvtV : Int := (S / 400) * r.gvt
  let gveV : Int := (S / 400) * r.gve
  let m00S : Int := S * r.m00
  let m01S : Int := S * r.m01
  let m11S : Int := S * r.m11
  let mu00S : Int := S * r.mu00
  let mu01S : Int := S * r.mu01
  let mu11S : Int := S * r.mu11
  let lamNu2S : Int := S * r.lamNu2
  let lamE3S : Int := S * r.lamE3
  let lamE4S : Int := S * r.lamE4
  let uk : Int := (r.knots.getD k 0 : Int)
  let dk : Int := (r.knots.getD (k + 1) 0 : Int) - uk
  let Ru : List Int := [uk, dk]
  let Vu : List Int := pMul Ru Ru
  let V2u : List Int := pMul Vu Vu
  let V3u : List Int := pMul V2u Vu
  let linRaw (arr : List Int) : List Int := [arr.getD k 0, arr.getD (k + 1) 0 - arr.getD k 0]
  let linS (arr : List Int) : List Int := pScale kMul (linRaw arr)
  let prim240 (g0 : Int) (lr : List Int) : List Int :=
    [g0, 12 * dk * lr.getD 0 0, 6 * dk * lr.getD 1 0]
  let p1Raw : List Int :=
    pAdd (linRaw r.phi1)
      (pAdd (pScale (r.phi1B2.getD k 0) [0, 1, -1])
            (pScale (r.phi1B3.getD k 0) [0, -1, 3, -2]))
  let g1_240 : List Int :=
    [g1Kn.getD k 0, 12 * dk * p1Raw.getD 0 0, 6 * dk * p1Raw.getD 1 0,
     4 * dk * p1Raw.getD 2 0, 3 * dk * p1Raw.getD 3 0]
  let p1 : List Int := pScale kMul p1Raw
  let p2 : List Int := linS r.phi2
  let p3 : List Int := linS r.phi3
  let p8 : List Int := linS r.phi8
  let ps4 : List Int := linS r.psi4
  let ps7 : List Int := linS r.psi7
  let ps9 : List Int := linS r.psi9
  let lbP : List Int := linS r.lB
  let aeP : List Int := linS r.ae
  let t2P : List Int := linS r.t2
  let lnu0P : List Int := linS r.lnu0
  let lnuOpP : List Int := linS r.lnuOp
  let alphaRaw : List Int := linRaw r.alphaOp
  let alpha1Raw : List Int := linRaw r.alpha1
  let xiWeRaw : List Int := linRaw r.xiWe
  let alphaP : List Int := pScale kMul alphaRaw
  let alpha1P : List Int := pScale kMul alpha1Raw
  let xiWeP : List Int := pScale kMul xiWeRaw
  let opAlphaP : List Int := pScale opMul alphaRaw
  let opAlpha1P : List Int := pScale opMul alpha1Raw
  let weXiP : List Int := pScale weMul xiWeRaw
  let stP : List Int := linS r.st
  let seP : List Int := linS r.se
  let steP : List Int := linS r.ste
  let see2P : List Int := linS r.see2
  let ste2P : List Int := linS r.ste2
  let g2_240 : List Int := prim240 (g2Kn.getD k 0) (linRaw r.phi2)
  let g3_240 : List Int := prim240 (g3Kn.getD k 0) (linRaw r.phi3)
  let g8_240 : List Int := prim240 (g8Kn.getD k 0) (linRaw r.phi8)
  let g2 : List Int := pScale primMul g2_240
  let g3 : List Int := pScale primMul g3_240
  let g8 : List Int := pScale primMul g8_240
  let h4 : List Int := pScale primMul (prim240 (h4Kn.getD k 0) (linRaw r.psi4))
  let h7 : List Int := pScale primMul (prim240 (h7Kn.getD k 0) (linRaw r.psi7))
  let h9 : List Int := pScale primMul (prim240 (h9Kn.getD k 0) (linRaw r.psi9))
  let Rg1 : List Int := pScale rprimMul (pMul Ru g1_240)
  let Rg2 : List Int := pScale rprimMul (pMul Ru g2_240)
  let Rg3 : List Int := pScale rprimMul (pMul Ru g3_240)
  let Rg8 : List Int := pScale rprimMul (pMul Ru g8_240)
  let tau3Raw := r.tau3.getD k []
  let nu0SqRaw := r.nu0Sq.getD k []
  let opCRaw := r.opC.getD k []
  let c1Raw := r.c1Nu1.getD k []
  let q03Raw := r.q03.getD k []
  let T3P : List Int := pScale kMul tau3Raw
  let nu0SqP : List Int := pScale kMul nu0SqRaw
  let opCP : List Int := pScale kMul opCRaw
  let c1P : List Int := pScale kMul c1Raw
  let q03P : List Int := pScale kMul q03Raw
  let okLen := decide (tau3Raw.length ≤ 5) && decide (nu0SqRaw.length ≤ 3) &&
    decide (opCRaw.length ≤ 3) && decide (c1Raw.length ≤ 4) && decide (q03Raw.length ≤ 4)
  let okCB := unitSegStrictOK 2 (pSub (pScale 2 (pMul aeP t2P)) (pScale 3 (pMul lbP lbP)))
  let okNu0 := unitSegStrictOK 2 (pSub (pScale (4 * lamNu2S) nu0SqP) (pMul lnu0P lnu0P))
  let okOp := unitSegStrictOK 3 (pSub (pScale 4 (pMul alphaP opCP)) (pMul lnuOpP lnuOpP))
  let Lnu1 : List Int := pAdd (pScale 4 g8) (pScale 2 ps9)
  let okNu1 := unitSegStrictOK 4 (pSub (pScale 4 (pMul alpha1P c1P)) (pMul Lnu1 Lnu1))
  let mu11T : List Int := pAdd [mu11S] (pAdd xiWeP h9)
  let DwP : List Int := pSub (pScale mu00S mu11T) [mu01S * mu01S]
  let okDw := unitSegStrictOK 2 DwP
  let lAP : List Int := pSub (pScale 2 (pAdd g2 ps4)) lbP
  let LnuRem : List Int := pSub (pSub (pScale 2 (pAdd g3 ps7)) lnu0P) lnuOpP
  let DgP : List Int :=
    pSub (pScale 16 (pMul DwP T3P))
      (pScale 3
        (pAdd (pSub (pMul mu11T (pMul lAP lAP)) (pScale (2 * mu01S) (pMul lAP LnuRem)))
              (pScale mu00S (pMul LnuRem LnuRem))))
  let okDg := unitSegStrictOK 6 DgP
  let lamBase : List Int :=
    pAdd (pSub [lam0S] (pScale rNeg1 Ru))
      (pAdd (pScale lam1V Vu) (pAdd (pScale lam2V V2u) (pScale lam3V V3u)))
  let sumSub0 : List Int :=
    pAdd nu0SqP (pAdd opCP (pAdd c1P (pAdd T3P (pAdd aeP (pAdd t2P
      (pAdd opAlphaP (pAdd weXiP (pAdd stP (pAdd seP steP)))))))))
  let twoQ00 : List Int := pScale 2 (pSub (pAdd lamBase (pScale 3 (pSub p1 Rg1))) sumSub0)
  let twoQ01 : List Int :=
    pSub
      (pSub (pAdd (pScale gvtV Vu) (pAdd (pScale 3 p1) (pScale 3 (pSub p2 Rg2)))) (pScale 4 h4))
      (pAdd T3P (pAdd c1P (pAdd (pScale 2 t2P) (pAdd opAlphaP (pAdd stP steP)))))
  let twoQ02 : List Int :=
    pSub
      (pSub (pAdd (pScale gveV Vu) (pAdd (pScale 3 (pSub p3 Rg3)) (pScale 4 h4))) (pScale 2 h7))
      (pAdd aeP (pAdd opAlphaP (pAdd weXiP (pAdd seP steP))))
  let twoQ03 : List Int := pScale 2 q03P
  let twoQ11 : List Int := pScale 2 (pSub (pAdd [m00S] (pScale 3 p2)) t2P)
  let twoQ12 : List Int := pSub (pAdd [2 * m01S] (pScale 3 p3)) (pAdd opAlphaP steP)
  let twoQ13 : List Int := pSub (pScale 3 p8) ste2P
  let twoQ22 : List Int :=
    pScale 2
      (pSub
        (pSub (pSub (pAdd [m11S] (pScale 3 (pSub p8 Rg8))) (pScale 2 h9))
          (pAdd opAlpha1P (pAdd see2P ste2P)))
        (pScale 2 q03P))
  let twoQ23 : List Int := pSub [lamE3S] (pAdd opAlpha1P see2P)
  let twoQ33 : List Int := [2 * lamE4S]
  let okM2 := unitSegStrictOK 2 (pSub (pMul twoQ33 twoQ11) (pMul twoQ13 twoQ13))
  let okM3 := unitSegStrictOK 5 (pSymDet3 twoQ33 twoQ13 twoQ23 twoQ11 twoQ12 twoQ22)
  let okM4 := unitSegStrictOK 11
    (pSymDet4 twoQ33 twoQ13 twoQ23 twoQ03 twoQ11 twoQ12 twoQ01 twoQ22 twoQ02 twoQ00)
  okLen && okCB && okNu0 && okOp && okNu1 && okDw && okDg && okM2 && okM3 && okM4

/-! ### Tail ray check (`r ∈ [a_tail, ∞)`) -/

def checkChaos3Tail (r : Chaos3SOSRow) (g1End240 : Int) (K : ℕ) : Bool :=
  let uK : ℕ := r.knots.getD K 0
  decide (uK % 20 == 0) &&
    let aTail : Int := ((uK / 20 : ℕ) : Int)
    let rK2 : Int := aTail * aTail
    let kd : Int := (r.kden : Int)
    let kMul : Int := chaos3SOSScale / kd
    let primMul : Int := chaos3SOSScale / (240 * kd)
    let S : Int := chaos3SOSPerScalar
    let p1K : Int := kMul * r.phi1.getD K 0
    let g1Tail : List Int := [primMul * g1End240 - aTail * p1K, p1K]
    let xt0 : Int := S * r.xt0Tail
    let xt2 : Int := S * r.xt2Tail
    let xe0 : Int := S * r.xe0Tail
    let xe2 : Int := S * r.xe2Tail
    let xte : Int := S * r.xteTail
    let xtTP : List Int := [xt0 - xt2 * rK2, 0, xt2]
    let xeTP : List Int := [xe0 - xe2 * rK2, 0, xe2]
    let m00S : Int := S * r.m00
    let m01S : Int := S * r.m01
    let m11EffS : Int := S * (r.m11 - r.deltaM11)
    let gvtS : Int := S * r.gvt
    let gveS : Int := S * r.gve
    let twoP11 : List Int := [2 * m00S]
    let twoP12 : List Int := [2 * m01S - xte]
    let twoP22 : List Int := [2 * m11EffS]
    let twoP02 : List Int := pSub [-2 * m01S - 2 * m11EffS, 0, gveS] xeTP
    let twoP01 : List Int := pSub [-2 * m00S - 2 * m01S + 3 * p1K, 0, gvtS] xtTP
    let p00Raw : List Int :=
      pSub
        [S * r.lam0 + m00S + 2 * m01S + m11EffS, -chaos3SOSScale,
         S * r.lam1 - gvtS - gveS, 0, S * r.lam2, 0, S * r.lam3]
        (pScale 3 (pMul [0, 1] g1Tail))
    let twoP00 : List Int := pScale 2 p00Raw
    decide (0 < (2 * m00S) * (2 * m11EffS) - (2 * m01S - xte) ^ 2) &&
      rayIntStrictOK 6 aTail 1 (pSymDet3 twoP11 twoP12 twoP01 twoP22 twoP02 twoP00) 12

/-! ### Four-corner `(s_ep, θ)` Bernstein envelope check on `[xLo, 1]` -/

def qScaleInt (D : ℕ) (q : ℚ) : Int :=
  (q * (D : ℚ)).num

def checkChaos3Corner (r : Chaos3SOSRow) (sEp sigSec : ℚ) (theta : ℚ) : Bool :=
  let scQ (v : Int) : ℚ := (v : ℚ) / (chaos3ScalarScale : ℚ)
  let lam0 := scQ r.lam0
  let lam1 := scQ r.lam1
  let lam2 := scQ r.lam2
  let lam3 := scQ r.lam3
  let m00 := scQ r.m00
  let m01 := scQ r.m01
  let m11 := scQ r.m11
  let mu00 := scQ r.mu00
  let mu01 := scQ r.mu01
  let mu11 := scQ r.mu11
  let gvt := scQ r.gvt
  let gve := scQ r.gve
  let lamNu2 := scQ r.lamNu2
  let lamE3 := scQ r.lamE3
  let lamE4 := scQ r.lamE4
  let C0 : ℚ := lam0 + lam1 + 3 * lam2 + 15 * lam3
  let Cs : ℚ := lam2 + 15 * lam3 + gvt / 3
  let Cm : ℚ := 8 * m00 + 8 * m01 + 2 * m11 + 16 * mu00 + 16 * mu01 + 4 * mu11 + 6 * gve
  let Cu : ℚ := 6 * m00 + 24 * mu00
  let sMid : ℚ := (r.sLo + r.sHi) / 2
  let le3Pos : ℚ := if 0 < lamE3 then lamE3 else 0
  let le3Neg : ℚ := if lamE3 < 0 then -lamE3 else 0
  let sigTan : ℚ := (3 / 2 : ℚ) * r.rAnch * sEp - (1 / 2 : ℚ) * r.rAnch ^ 3
  let ssqSec : ℚ := (r.sLo + r.sHi) * sEp - r.sLo * r.sHi
  let ssqTan : ℚ := 2 * sMid * sEp - sMid * sMid
  let s52Sec : ℚ := sEp * sigSec
  let cQ1Pos : ℚ := (1 - theta) * (4320 * lam3 + 8 * le3Neg) * ssqTan
  let cQ1Neg : ℚ :=
    ((1 - theta) * (9 * lamNu2 + 8 * le3Pos) + (12 + 48 * theta) * lamE4) * ssqSec
  let cN3 : ℚ := r.bound - C0 - sEp * Cs
  let cNm : ℚ := sEp * Cm
  let cNu : ℚ := sEp * Cu
  let cNq : ℚ := cQ1Pos - cQ1Neg
  let cRp : ℚ := lam3 * sigSec
  let cR0 : ℚ :=
    (lamNu2 * (6 + 9 * theta) + 8 * theta * le3Pos) * sigSec
      - theta * (4320 * lam3 + 8 * le3Neg) * sigTan
  let cRx : ℚ := (1 - theta) * 48 * lamE4 * s52Sec
  let D := chaos3CornerDen
  let dvdOK := [cN3, cNm, cNu, cNq, cRp, cR0, cRx].all fun q => decide (q.den ∣ D)
  let qx : List Int := [36, 0, 54]
  let qx2 : List Int := pMul qx qx
  let qx3 : List Int := pMul qx2 qx
  let p6x : List Int := [0, 32400, 9720, 14580]
  let Nx : List Int :=
    pAdd
      (pSub (pScale (qScaleInt D cN3) qx3)
            (pMul [qScaleInt D cNm, 0, qScaleInt D cNu] qx2))
      (pScale (qScaleInt D cNq) qx)
  let rQ1 : List Int := pAdd (pScale (qScaleInt D cRp) p6x) [qScaleInt D cR0]
  let Rx : List Int := pAdd (pMul rQ1 qx) [qScaleInt D cRx]
  dvdOK &&
    segRatStrictOK 6 r.xLo 1 Nx 12 &&
    segRatStrictOK 12 r.xLo 1 (pSub (pMul Nx Nx) (pMul (pMul Rx Rx) qx)) 12

/-! ### Complete row checker -/

/-- Full computable verification of one `Chaos3SOSRow` certificate. -/
def checkChaos3SOSRow (r : Chaos3SOSRow) : Bool :=
  let K : ℕ := r.knots.length - 1
  let m11Eff : Int := r.m11 - r.deltaM11
  let smQ : ℚ := (r.sqrtMUb : ℚ) / (chaos3SqrtMScale : ℚ)
  let okSlab :=
    decide (0 ≤ r.sLo) && decide (r.sLo < r.sHi) && decide (r.sHi ≤ 90) && decide (0 < r.bound) &&
    decide (0 ≤ r.sigLo) && decide (r.sLo ^ 3 ≤ r.sigLo ^ 2) &&
    decide (0 ≤ r.sigHi) && decide (r.sHi ^ 3 ≤ r.sigHi ^ 2) &&
    decide (0 ≤ r.rAnch) && decide (r.sLo ≤ r.rAnch ^ 2) && decide (r.rAnch ^ 2 ≤ r.sHi) &&
    (if decide (r.sLo ≤ 36) then decide (r.xLo == 0)
     else decide (0 ≤ r.xLo) && decide (r.xLo < 1) && decide (36 + 54 * r.xLo ^ 2 ≤ r.sLo))
  let okScale :=
    decide (0 < r.kden) &&
    decide (chaos3SOSScale % (9600 * (r.kden : Int)) == 0) &&
    decide (chaos3SOSScale % (chaos3SqrtMScale * (r.kden : Int)) == 0)
  let okParams :=
    decide (0 < r.lam3) && decide (0 < r.lamNu2) && decide (0 < r.sqrtMUb) &&
    decide (r.sHi ≤ 36 * smQ ^ 2) &&
    decide (0 < r.lamE4) && decide (0 ≤ r.deltaM11) &&
    decide (0 ≤ 4 * r.lamE4 * r.deltaM11 - r.lamE3 * r.lamE3) &&
    decide (0 < r.m00) && decide (0 < m11Eff) && decide (0 < r.m00 * m11Eff - r.m01 * r.m01) &&
    decide (0 < r.mu00) && decide (0 < r.mu11) && decide (0 < r.mu00 * r.mu11 - r.mu01 * r.mu01) &&
    decide (0 ≤ r.xt0Tail) && decide (0 ≤ r.xt2Tail) &&
    decide (0 ≤ r.xe0Tail) && decide (0 ≤ r.xe2Tail) && decide (0 ≤ r.xteTail)
  let okGrid :=
    decide (2 ≤ K) && (r.knots.length == K + 1) && (r.knots.getD 0 0 == 0) &&
    (List.range K).all (fun k => decide (r.knots.getD k 0 < r.knots.getD (k + 1) 0))
  let okArrLens :=
    [r.phi1, r.phi2, r.phi3, r.phi8, r.psi4, r.psi7, r.psi9,
     r.lB, r.ae, r.t2, r.lnu0, r.lnuOp, r.alphaOp, r.alpha1, r.xiWe,
     r.st, r.se, r.ste, r.see2, r.ste2].all (·.length == K + 1) &&
    (r.phi1B2.length == K) && (r.phi1B3.length == K) &&
    (r.tau3.length == K) && (r.nu0Sq.length == K) && (r.opC.length == K) &&
    (r.c1Nu1.length == K) && (r.q03.length == K)
  let g1Kn := prefixSums (g1Deltas240 r.knots r.phi1 r.phi1B2 K)
  let g2Kn := prefixSums (trapDeltas240 r.knots r.phi2 K)
  let g3Kn := prefixSums (trapDeltas240 r.knots r.phi3 K)
  let g8Kn := prefixSums (trapDeltas240 r.knots r.phi8 K)
  let h4Kn := hKnots240 r.knots r.psi4 K
  let h7Kn := hKnots240 r.knots r.psi7 K
  let h9Kn := hKnots240 r.knots r.psi9 K
  let okBdry :=
    (r.phi2.getD K 0 == 0) && (r.phi3.getD K 0 == 0) && (r.phi8.getD K 0 == 0) &&
    (r.psi4.getD 0 0 == 0) && (r.psi4.getD K 0 == 0) &&
    (r.psi7.getD 0 0 == 0) && (r.psi7.getD K 0 == 0) &&
    (r.psi9.getD 0 0 == 0) && (r.psi9.getD K 0 == 0) &&
    (g2Kn.getD K 0 == 0) && (g3Kn.getD K 0 == 0) && (g8Kn.getD K 0 == 0)
  let okKnotSigns :=
    (List.range (K + 1)).all fun j =>
      decide (0 < r.ae.getD j 0) && decide (0 < r.t2.getD j 0) &&
      decide (0 < r.alphaOp.getD j 0) && decide (0 < r.alpha1.getD j 0) &&
      decide (0 ≤ r.xiWe.getD j 0) && decide (0 ≤ r.st.getD j 0) &&
      decide (0 ≤ r.se.getD j 0) && decide (0 ≤ r.ste.getD j 0) &&
      decide (0 ≤ r.see2.getD j 0) && decide (0 ≤ r.ste2.getD j 0)
  let okSegs :=
    (List.range K).all (checkChaos3Seg r g1Kn g2Kn g3Kn g8Kn h4Kn h7Kn h9Kn)
  let okTail := checkChaos3Tail r (g1Kn.getD K 0) K
  let okCorners :=
    checkChaos3Corner r r.sLo r.sigLo 0 &&
    checkChaos3Corner r r.sLo r.sigLo 1 &&
    checkChaos3Corner r r.sHi r.sigHi 0 &&
    checkChaos3Corner r r.sHi r.sigHi 1
  okSlab && okScale && okParams && okGrid && okArrLens && okBdry && okKnotSigns &&
    okSegs && okTail && okCorners

end Grothe.Chaos.Third
