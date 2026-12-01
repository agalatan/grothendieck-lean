import Mathlib.Data.Rat.Defs
import Mathlib.Data.Nat.Choose.Basic

/-!
# Computable pure-integer Bernstein checker for real fourth-chaos SOS slab certificates

This standalone module verifies each of the 16 real fourth-chaos (`Chaos4`) Malliavin–Stein SOS
slab witnesses (`Grothe/Chaos/Fourth/Rows/Row00.lean`..`Row15.lean`) via proof-producing kernel
reduction (`decide +kernel`) with zero heavy analysis imports.

Every finite-segment check (`m = 0, …, K - 1`) is performed in pure `List Int` arithmetic in the
unit coordinate `w = (r - a_m) / h_m ∈ [0, 1]`, and the `6 × 6` quartic-`(u_2, u_3)` SOS matrix
`Q(w)` is reduced without division to its `4 × 4` Schur complement `QT(w)` over the positive
constant diagonal `(4, 5)` block `diag(qu24, qu34)`.

Analytic soundness (`chaos4SOSRow_sound`) is proved in `Grothe/Chaos/Fourth/SOSSound.lean`.
-/

namespace Grothe.Chaos.Fourth

/-! ### Pure-integer univariate polynomial operations and Bernstein subdivision -/

def pTrim : List Int → List Int
  | [] => []
  | a :: p =>
    match pTrim p with
    | [] => if a == 0 then [] else [a]
    | q => a :: q

def pAdd : List Int → List Int → List Int
  | [], q => q
  | p, [] => p
  | a :: p, b :: q => (a + b) :: pAdd p q

def pSub : List Int → List Int → List Int
  | [], q => q.map (- ·)
  | p, [] => p
  | a :: p, b :: q => (a - b) :: pSub p q

def pScale (c : Int) (p : List Int) : List Int :=
  if c == 0 then [] else p.map (c * ·)

def pMul : List Int → List Int → List Int
  | [], _ => []
  | a :: p, q => pAdd (pScale a q) (0 :: pMul p q)

/-- Check that all coefficients past degree `d` vanish. -/
def pTrimOK (d : ℕ) (p : List Int) : Bool :=
  (p.drop (d + 1)).all (· == 0)

/-- `lcm_{k ≤ d} C(d, k)`. -/
def lcmChoose (d : ℕ) : ℕ :=
  (List.range (d + 1)).foldl (fun acc j ↦ Nat.lcm acc (d.choose j)) 1

/-- Scaled integer Bernstein coefficients of `p(w)` on `w ∈ [0, 1]` (scale `lcmChoose d`). -/
def toBernUnit (p : List Int) (d : ℕ) : List Int :=
  let M := lcmChoose d
  (List.range (d + 1)).map fun m ↦
    (List.range (m + 1)).foldl (fun acc k ↦
      acc + p.getD k 0 * ((m.choose k * (M / d.choose k) : ℕ) : Int)) 0

/-- Scaled integer Bernstein coefficients of `(1 - t)^d p(t / (1 - t))` on `t ∈ [0, 1)`. -/
def toBernRayUnit (p : List Int) (d : ℕ) : List Int :=
  let M := lcmChoose d
  (List.range (d + 1)).map fun k ↦
    p.getD k 0 * ((M / d.choose k : ℕ) : Int)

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

/-- Auto-bisecting strict pure-integer Bernstein positivity check (`0 < b_i` on every leaf). -/
def bernAutoStrictOK : ℕ → List Int → Bool
  | 0, b => !b.isEmpty && b.all (fun x => decide (0 < x))
  | depth + 1, b =>
    (!b.isEmpty && b.all (fun x => decide (0 < x))) ||
      let (bl, br) := dcSplit b
      bernAutoStrictOK depth bl && bernAutoStrictOK depth br

/-- Verify `0 < evalInt p w` for all `w ∈ [0, 1]`. -/
def unitSegStrictOK (d : ℕ) (p : List Int) (depth : ℕ := 6) : Bool :=
  pTrimOK d p && bernAutoStrictOK depth (toBernUnit p d)

/-- Verify `0 < evalInt p y` for all `y ∈ [0, ∞)` via `y = t / (1 - t)`, `t ∈ [0, 1)`. -/
def unitRayStrictOK (d : ℕ) (p : List Int) (depth : ℕ := 6) : Bool :=
  pTrimOK d p && bernAutoStrictOK depth (toBernRayUnit p d)

/-! ### Polynomial `3 × 3` and `4 × 4` symmetric determinants over `List Int` -/

def pSymDet3 (a00 a01 a02 a11 a12 a22 : List Int) : List Int :=
  pAdd
    (pSub
      (pMul a00 (pSub (pMul a11 a22) (pMul a12 a12)))
      (pMul a01 (pSub (pMul a01 a22) (pMul a12 a02))))
    (pMul a02 (pSub (pMul a01 a12) (pMul a11 a02)))

def pSymDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) : List Int :=
  let t0 := pMul a00 (pSymDet3 a11 a12 a13 a22 a23 a33)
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

/-! ### Fixed integer scales and `Chaos4SOSRow` certificate structure -/

/-- Scale `10^12` for all row scalar parameters, knot arrays, and `w`- and `y`-polynomials. -/
def chaos4ScalarScale : Int := 1000000000000

/-- Scale `10^6` for `omegaOp`. -/
def chaos4OmScale : Int := 1000000

/-- Universal polynomial denominator multiplier `3 * 20^6 = 192,000,000`. -/
def chaos4MQ : Int := 192000000

/-- Prefix sums `[acc, acc + d_0, acc + d_0 + d_1, …]`. -/
def prefixSumsAux : Int → List Int → List Int
  | acc, [] => [acc]
  | acc, d :: ds => acc :: prefixSumsAux (acc + d) ds

def prefixSums (ds : List Int) : List Int :=
  prefixSumsAux 0 ds

/-- Suffix sums `[-∑_{j≥0} d_j, -∑_{j≥1} d_j, …, 0]` so `H(r_K) = 0` and `H_{m+1} - H_m = d_m`. -/
def negSuffixSums : List Int → List Int
  | [] => [0]
  | d :: ds =>
    let rest := negSuffixSums ds
    (rest.headD 0 - d) :: rest

/-- One slab certificate for real fourth chaos `s = E(F^4) - 3 ∈ [sLo, sHi]`. -/
structure Chaos4SOSRow where
  sLo : ℚ
  sHi : ℚ
  bound : ℚ
  knots : List ℕ
  omegaOp : Int
  c0 : Int
  b2 : Int
  c4 : Int
  lst1 : Int
  ru2 : Int
  ru3 : Int
  mu : List Int
  mw : List Int
  qu24 : Int
  qu34 : Int
  lu33P : Int
  lu33M : Int
  mr6 : Int
  eta : List Int
  phi0 : List Int
  phi0B2 : List Int
  phik : List (List Int)
  psik : List (List Int)
  phi82 : List Int
  phi83 : List Int
  xiw3 : List Int
  a1 : List Int
  b1 : List Int
  lB1 : List Int
  a2a : List Int
  b2a : List Int
  lB2a : List Int
  a2b : List Int
  b2b : List Int
  lB2b : List Int
  a3 : List Int
  b3 : List Int
  lB3 : List Int
  stk : List (List Int)
  stij : List (List Int)
  stu22 : List (List Int)
  stu32 : List (List Int)
  tailTk0 : List Int
  tailTk2 : List Int
  tailTij : List Int
  tailTu22 : List Int
  tailTu32 : List Int
  t0W : List (List Int)
  q04W : List (List Int)
  q05W : List (List Int)
  q04TailY : List Int
  q05TailY : List Int

/-! ### Knot primitive tables in exact integer units -/

def g0Knots120 (knots : List ℕ) (phi0 b2 : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    dm * (3 * (phi0.getD m 0 + phi0.getD (m + 1) 0) + b2.getD m 0)

def gLinKnots40 (knots : List ℕ) (arr : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    dm * (arr.getD m 0 + arr.getD (m + 1) 0)

def hLinKnots40 (knots : List ℕ) (arr : List Int) (K : ℕ) : List Int :=
  negSuffixSums <| (List.range K).map fun m ↦
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    dm * (arr.getD m 0 + arr.getD (m + 1) 0)

def h9Knots2400 (knots : List ℕ) (phi8 g8_40 : List Int) (K : ℕ) : List Int :=
  negSuffixSums <| (List.range K).map fun m ↦
    let dm : Int := (knots.getD (m + 1) 0 : Int) - (knots.getD m 0 : Int)
    3 * dm * g8_40.getD m 0 + dm * dm * (2 * phi8.getD m 0 + phi8.getD (m + 1) 0)

def pLinW (v0 v1 : Int) : List Int :=
  [v0, v1 - v0]

/-! ### `4 × 4` symmetric polynomial matrix operations and Schur complement -/

abbrev PMat4 := Vector (Vector (List Int) 4) 4

def zeroPMat4 : PMat4 :=
  Vector.replicate 4 (Vector.replicate 4 [])

def getPM (M : PMat4) (i j : Fin 4) : List Int :=
  (M.get i).get j

def addSymPM (M : PMat4) (i j : Fin 4) (p : List Int) : PMat4 :=
  let a : Fin 4 := if i.1 ≤ j.1 then i else j
  let b : Fin 4 := if i.1 ≤ j.1 then j else i
  let rowA := M.get a
  M.set a (rowA.set b (pAdd (rowA.get b) p))

def addTProdPM (M : PMat4) (k1 k2 : Fin 4) (p : List Int) (sc : Int) : PMat4 :=
  let ps := pScale (sc * chaos4MQ) p
  let ph := pScale (sc * (chaos4MQ / 2)) p
  if k1.1 == 0 && k2.1 == 0 then
    addSymPM M 0 0 ps
  else if k1.1 == 0 then
    addSymPM (addSymPM M 0 0 ps) 0 k2 ph
  else if k2.1 == 0 then
    addSymPM (addSymPM M 0 0 ps) 0 k1 ph
  else
    let M1 := addSymPM (addSymPM (addSymPM M 0 0 ps) 0 k1 ph) 0 k2 ph
    if k1 == k2 then addSymPM M1 k1 k1 ps else addSymPM M1 k1 k2 ph

def schur4From6 (M : PMat4) (q4Two q5Two : Vector (List Int) 4) (qu24 qu34 : Int) : PMat4 :=
  let d45 := qu24 * qu34
  let halfScale := chaos4MQ / 4
  Vector.ofFn fun i ↦ Vector.ofFn fun j ↦
    if i.1 ≤ j.1 then
      pSub (pScale d45 (getPM M i j))
        (pScale halfScale
          (pAdd (pScale qu34 (pMul (q4Two.get i) (q4Two.get j)))
                (pScale qu24 (pMul (q5Two.get i) (q5Two.get j)))))
    else []

/-! ### Segment, tail-ray, knot, and Farkas LP checks -/

def checkShapeOK (r : Chaos4SOSRow) : Bool :=
  let K := r.knots.length - 1
  decide (1 ≤ K) &&
  decide (r.knots.getD 0 1 == 0) &&
  decide (r.knots.getD K 0 == 480) &&
  (List.range K).all (fun m ↦ decide (r.knots.getD m 0 < r.knots.getD (m + 1) 0)) &&
  decide (r.mu.length == 6) && decide (r.mw.length == 6) && decide (r.eta.length == 6) &&
  decide (r.phi0.length == K + 1) && decide (r.phi0B2.length == K) &&
  decide (r.phik.length == 3) && r.phik.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.psik.length == 3) && r.psik.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.phi82.length == K + 1) && decide (r.phi83.length == K + 1) &&
  decide (r.xiw3.length == K + 1) &&
  decide (r.a1.length == K + 1) && decide (r.b1.length == K + 1) &&
  decide (r.lB1.length == K + 1) &&
  decide (r.a2a.length == K + 1) && decide (r.b2a.length == K + 1) &&
  decide (r.lB2a.length == K + 1) &&
  decide (r.a2b.length == K + 1) && decide (r.b2b.length == K + 1) &&
  decide (r.lB2b.length == K + 1) &&
  decide (r.a3.length == K + 1) && decide (r.b3.length == K + 1) &&
  decide (r.lB3.length == K + 1) &&
  decide (r.stk.length == 3) && r.stk.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.stij.length == 3) && r.stij.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.stu22.length == 3) && r.stu22.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.stu32.length == 3) && r.stu32.all (fun a ↦ decide (a.length == K + 1)) &&
  decide (r.tailTk0.length == 3) && decide (r.tailTk2.length == 3) &&
  decide (r.tailTij.length == 3) && decide (r.tailTu22.length == 3) &&
  decide (r.tailTu32.length == 3) &&
  decide (r.t0W.length == K) && r.t0W.all (fun p ↦ decide (p.length ≤ 5)) &&
  decide (r.q04W.length == K) && r.q04W.all (fun p ↦ decide (p.length ≤ 4)) &&
  decide (r.q05W.length == K) && r.q05W.all (fun p ↦ decide (p.length ≤ 4)) &&
  decide (r.q04TailY.length ≤ 3) && decide (r.q05TailY.length ≤ 3)

def checkScalarsAndKnotsOK (r : Chaos4SOSRow) : Bool :=
  let K := r.knots.length - 1
  let a1Max : ℚ := min 32 ((4 / 9 : ℚ) * r.sHi)
  let omQ : ℚ := (r.omegaOp : ℚ) / (chaos4OmScale : ℚ)
  let mw0 := r.mw.getD 0 0; let mw1 := r.mw.getD 1 0; let mw2 := r.mw.getD 2 0
  let mw3 := r.mw.getD 3 0; let mw4 := r.mw.getD 4 0; let mw5 := r.mw.getD 5 0
  let det3Mw := mw0 * (mw2 * mw5 - mw4 * mw4)
    - mw1 * (mw1 * mw5 - mw4 * mw3) + mw3 * (mw1 * mw4 - mw2 * mw3)
  let gk0 := gLinKnots40 r.knots (r.phik.getD 0 []) K
  let gk1 := gLinKnots40 r.knots (r.phik.getD 1 []) K
  let gk2 := gLinKnots40 r.knots (r.phik.getD 2 []) K
  let g82 := gLinKnots40 r.knots r.phi82 K
  let g83 := gLinKnots40 r.knots r.phi83 K
  decide (0 ≤ r.sLo) && decide (r.sLo < r.sHi) && decide (0 < r.bound) &&
  decide (0 ≤ r.omegaOp) && decide (a1Max / 32 ≤ omQ * omQ) &&
  decide (0 < r.qu24) && decide (0 < r.qu34) &&
  decide (0 ≤ r.lu33P) && decide (0 ≤ r.lu33M) && decide (0 ≤ r.mr6) &&
  r.eta.all (fun e ↦ decide (0 ≤ e)) &&
  decide (0 < mw0) && decide (0 < mw0 * mw2 - mw1 * mw1) && decide (0 < det3Mw) &&
  decide ((r.phik.getD 0 []).getD K 1 == 0) &&
  decide ((r.phik.getD 1 []).getD K 1 == 0) &&
  decide ((r.phik.getD 2 []).getD K 1 == 0) &&
  decide ((r.psik.getD 0 []).getD 0 1 == 0) && decide ((r.psik.getD 0 []).getD K 1 == 0) &&
  decide ((r.psik.getD 1 []).getD 0 1 == 0) && decide ((r.psik.getD 1 []).getD K 1 == 0) &&
  decide ((r.psik.getD 2 []).getD 0 1 == 0) && decide ((r.psik.getD 2 []).getD K 1 == 0) &&
  decide (r.phi82.getD K 1 == 0) && decide (r.phi83.getD K 1 == 0) &&
  decide (gk0.getD K 1 == 0) && decide (gk1.getD K 1 == 0) && decide (gk2.getD K 1 == 0) &&
  decide (g82.getD K 1 == 0) && decide (g83.getD K 1 == 0) &&
  (List.range (K + 1)).all (fun k ↦
    decide (0 ≤ r.xiw3.getD k (-1)) &&
    (List.range 3).all (fun j ↦
      decide (0 ≤ (r.stk.getD j []).getD k (-1)) &&
      decide (0 ≤ (r.stij.getD j []).getD k (-1)) &&
      decide (0 ≤ (r.stu22.getD j []).getD k (-1)) &&
      decide (0 ≤ (r.stu32.getD j []).getD k (-1))) &&
    let a1k := r.a1.getD k (-1); let b1k := r.b1.getD k (-1); let l1k := r.lB1.getD k 0
    let a2ak := r.a2a.getD k (-1); let b2ak := r.b2a.getD k (-1); let l2ak := r.lB2a.getD k 0
    let a2bk := r.a2b.getD k (-1); let b2bk := r.b2b.getD k (-1); let l2bk := r.lB2b.getD k 0
    let a3k := r.a3.getD k (-1); let b3k := r.b3.getD k (-1); let l3k := r.lB3.getD k 0
    decide (0 ≤ a1k) && decide (0 ≤ b1k) && decide (12 * l1k * l1k ≤ a1k * b1k) &&
    decide (0 ≤ a2ak) && decide (0 ≤ b2ak) && decide (8 * l2ak * l2ak ≤ a2ak * b2ak) &&
    decide (0 ≤ a2bk) && decide (0 ≤ b2bk) && decide (8 * l2bk * l2bk ≤ a2bk * b2bk) &&
    decide (0 ≤ a3k) && decide (0 ≤ b3k) &&
    decide (4 * r.omegaOp * l3k * l3k ≤ chaos4OmScale * a3k * b3k)) &&
  (List.range 3).all fun j ↦
    decide (0 ≤ r.tailTk0.getD j (-1)) && decide (0 ≤ r.tailTk2.getD j (-1)) &&
    decide (0 ≤ r.tailTij.getD j (-1)) && decide (0 ≤ r.tailTu22.getD j (-1)) &&
    decide (0 ≤ r.tailTu32.getD j (-1))

def checkSegmentOK (r : Chaos4SOSRow) (g0_120 : List Int)
    (gk40 hk40 : Vector (List Int) 3) (g82_40 g83_40 h92_2400 h93_2400 : List Int)
    (m : ℕ) : Bool :=
  let um : Int := (r.knots.getD m 0 : Int)
  let dm : Int := (r.knots.getD (m + 1) 0 : Int) - um
  let r20 : List Int := [um, dm]
  let r20_2 := pMul r20 r20
  let r20_4 := pMul r20_2 r20_2
  let r20_6 := pMul r20_4 r20_2
  let ph0 := r.phik.getD 0 []; let ph1 := r.phik.getD 1 []; let ph2 := r.phik.getD 2 []
  let ps0 := r.psik.getD 0 []; let ps1 := r.psik.getD 1 []; let ps2 := r.psik.getD 2 []
  let gkW0 : List Int := [(gk40.get 0).getD m 0, 2 * dm * ph0.getD m 0,
    dm * (ph0.getD (m + 1) 0 - ph0.getD m 0)]
  let gkW1 : List Int := [(gk40.get 1).getD m 0, 2 * dm * ph1.getD m 0,
    dm * (ph1.getD (m + 1) 0 - ph1.getD m 0)]
  let gkW2 : List Int := [(gk40.get 2).getD m 0, 2 * dm * ph2.getD m 0,
    dm * (ph2.getD (m + 1) 0 - ph2.getD m 0)]
  let hkW0 : List Int := [(hk40.get 0).getD m 0, 2 * dm * ps0.getD m 0,
    dm * (ps0.getD (m + 1) 0 - ps0.getD m 0)]
  let hkW1 : List Int := [(hk40.get 1).getD m 0, 2 * dm * ps1.getD m 0,
    dm * (ps1.getD (m + 1) 0 - ps1.getD m 0)]
  let hkW2 : List Int := [(hk40.get 2).getD m 0, 2 * dm * ps2.getD m 0,
    dm * (ps2.getD (m + 1) 0 - ps2.getD m 0)]
  let h92W : List Int := [h92_2400.getD m 0, 3 * dm * g82_40.getD m 0,
    3 * dm * dm * r.phi82.getD m 0, dm * dm * (r.phi82.getD (m + 1) 0 - r.phi82.getD m 0)]
  let h93W : List Int := [h93_2400.getD m 0, 3 * dm * g83_40.getD m 0,
    3 * dm * dm * r.phi83.getD m 0, dm * dm * (r.phi83.getD (m + 1) 0 - r.phi83.getD m 0)]
  let lr0 := pSub (pAdd gkW0 (pScale 40 (pLinW (ps0.getD m 0) (ps0.getD (m + 1) 0))))
    (pScale 40 (pLinW (r.lB1.getD m 0) (r.lB1.getD (m + 1) 0)))
  let lr1 := pSub (pAdd gkW1 (pScale 40 (pLinW (ps1.getD m 0) (ps1.getD (m + 1) 0))))
    (pScale 40 (pAdd (pLinW (r.lB2a.getD m 0) (r.lB2a.getD (m + 1) 0))
                     (pLinW (r.lB2b.getD m 0) (r.lB2b.getD (m + 1) 0))))
  let lr2 := pSub (pAdd gkW2 (pScale 40 (pLinW (ps2.getD m 0) (ps2.getD (m + 1) 0))))
    (pScale 40 (pLinW (r.lB3.getD m 0) (r.lB3.getD (m + 1) 0)))
  let t0Wm := r.t0W.getD m []
  let q04Wm := r.q04W.getD m []
  let q05Wm := r.q05W.getD m []
  let a00 := pScale 1200 t0Wm
  let a01 := pScale (-15) lr0
  let a02 := pScale (-15) lr1
  let a03 := pScale (-15) lr2
  let a11 : List Int := [1200 * r.mw.getD 0 0]
  let a12 : List Int := [1200 * r.mw.getD 1 0]
  let a13 : List Int := [1200 * r.mw.getD 3 0]
  let a22 := pAdd [1200 * r.mw.getD 2 0] h92W
  let a23 : List Int := [1200 * r.mw.getD 4 0]
  let a33 := pAdd [1200 * r.mw.getD 5 0]
    (pAdd h93W (pScale 1200 (pLinW (r.xiw3.getD m 0) (r.xiw3.getD (m + 1) 0))))
  let mA2 := pSub (pMul a11 a22) (pMul a12 a12)
  let mA3 := pSymDet3 a11 a12 a13 a22 a23 a33
  let mA4 := pSymDet4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33
  let okA := unitSegStrictOK 3 mA2 && unitSegStrictOK 6 mA3 && unitSegStrictOK 10 mA4
  -- Assemble 4x4 top block of Q(w) scaled by M_Q * S:
  let pPhi0 : List Int :=
    [r.phi0.getD m 0, r.phi0.getD (m + 1) 0 - r.phi0.getD m 0 + r.phi0B2.getD m 0,
     -r.phi0B2.getD m 0]
  let g0W : List Int :=
    [g0_120.getD m 0, 6 * dm * r.phi0.getD m 0,
     3 * dm * (r.phi0.getD (m + 1) 0 - r.phi0.getD m 0 + r.phi0B2.getD m 0),
     -2 * dm * r.phi0B2.getD m 0]
  let pPk0 := pLinW (ph0.getD m 0) (ph0.getD (m + 1) 0)
  let pPk1 := pLinW (ph1.getD m 0) (ph1.getD (m + 1) 0)
  let pPk2 := pLinW (ph2.getD m 0) (ph2.getD (m + 1) 0)
  let pP82 := pLinW (r.phi82.getD m 0) (r.phi82.getD (m + 1) 0)
  let g82W : List Int := [g82_40.getD m 0, 2 * dm * r.phi82.getD m 0,
    dm * (r.phi82.getD (m + 1) 0 - r.phi82.getD m 0)]
  let pP83 := pLinW (r.phi83.getD m 0) (r.phi83.getD (m + 1) 0)
  let g83W : List Int := [g83_40.getD m 0, 2 * dm * r.phi83.getD m 0,
    dm * (r.phi83.getD (m + 1) 0 - r.phi83.getD m 0)]
  let pXiw3 := pLinW (r.xiw3.getD m 0) (r.xiw3.getD (m + 1) 0)
  let M0 := zeroPMat4
  let M0 := addSymPM M0 0 0 [chaos4MQ * (r.c0 - r.b2 + 3 * r.c4 - 15 * r.mr6)]
  let M0 := addSymPM M0 0 0 (pScale (-chaos4MQ * chaos4ScalarScale / 20) r20)
  let M0 := addSymPM M0 0 0 (pScale ((chaos4MQ / 400) * (r.b2 + 3 * r.lst1)) r20_2)
  let M0 := addSymPM M0 0 0 (pScale ((chaos4MQ / 160000) * (-r.c4 - r.lst1)) r20_4)
  let M0 := addSymPM M0 0 0 (pScale ((chaos4MQ / 64000000) * r.mr6) r20_6)
  let M0 := addSymPM M0 0 1 (pScale (3 * (chaos4MQ / 800) * r.lst1) r20_2)
  let M0 := addSymPM M0 0 2 (pScale ((chaos4MQ / 800) * r.ru2) r20_2)
  let M0 := addSymPM M0 0 3 (pScale ((chaos4MQ / 800) * r.ru3) r20_2)
  let M0 := addSymPM M0 1 1 [chaos4MQ * r.mu.getD 0 0]
  let M0 := addSymPM M0 1 2 [chaos4MQ * r.mu.getD 1 0]
  let M0 := addSymPM M0 2 2 [chaos4MQ * r.mu.getD 2 0]
  let M0 := addSymPM M0 1 3 [chaos4MQ * r.mu.getD 3 0]
  let M0 := addSymPM M0 2 3 [chaos4MQ * r.mu.getD 4 0]
  let M0 := addSymPM M0 3 3 [chaos4MQ * r.mu.getD 5 0]
  let M0 := addSymPM M0 2 2 (pScale (-chaos4MQ) q04Wm)
  let M0 := addSymPM M0 3 3 (pScale (-chaos4MQ) q05Wm)
  let M0 := addSymPM M0 0 0
    (pSub (pScale (chaos4MQ / 600) (pMul r20 g0W)) (pScale (4 * chaos4MQ) pPhi0))
  let M0 := addSymPM M0 0 1 (pScale (-2 * chaos4MQ) pPhi0)
  let M0 := addSymPM M0 0 1
    (pSub (pScale (chaos4MQ / 400) (pMul r20 gkW0)) (pScale (2 * chaos4MQ) pPk0))
  let M0 := addSymPM M0 1 1 (pScale (-4 * chaos4MQ) pPk0)
  let M0 := addSymPM M0 0 2
    (pSub (pScale (chaos4MQ / 400) (pMul r20 gkW1)) (pScale (2 * chaos4MQ) pPk1))
  let M0 := addSymPM M0 1 2 (pScale (-2 * chaos4MQ) pPk1)
  let M0 := addSymPM M0 0 3
    (pSub (pScale (chaos4MQ / 400) (pMul r20 gkW2)) (pScale (2 * chaos4MQ) pPk2))
  let M0 := addSymPM M0 1 3 (pScale (-2 * chaos4MQ) pPk2)
  let M0 := addSymPM M0 0 2 (pScale (-3 * (chaos4MQ / 40)) hkW0)
  let M0 := addSymPM M0 0 1 (pScale (3 * (chaos4MQ / 40)) hkW0)
  let M0 := addSymPM M0 0 3 (pScale (-2 * (chaos4MQ / 40)) hkW1)
  let M0 := addSymPM M0 0 2 (pScale (2 * (chaos4MQ / 40)) hkW1)
  let M0 := addSymPM M0 0 3 (pScale (chaos4MQ / 40) hkW2)
  let M0 := addSymPM M0 2 2
    (pSub (pSub (pScale (chaos4MQ / 200) (pMul r20 g82W)) (pScale (4 * chaos4MQ) pP82))
          (pScale (chaos4MQ / 300) h92W))
  let M0 := addSymPM M0 2 3 (pScale (chaos4MQ / 600) h92W)
  let M0 := addSymPM M0 3 3
    (pSub (pSub (pScale (chaos4MQ / 200) (pMul r20 g83W)) (pScale (4 * chaos4MQ) pP83))
          (pScale (chaos4MQ / 600) h93W))
  let M0 := addSymPM M0 0 0 (pScale (-4 * (chaos4MQ / chaos4OmScale) * r.omegaOp) pXiw3)
  let M0 := addSymPM M0 0 3 (pScale (-2 * (chaos4MQ / chaos4OmScale) * r.omegaOp) pXiw3)
  let M0 := addTProdPM M0 1 0 t0Wm (-4)
  let M0 := addTProdPM M0 2 0 (pLinW (r.a1.getD m 0) (r.a1.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 1 1 (pLinW (r.b1.getD m 0) (r.b1.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 1 2 (pLinW (r.a2a.getD m 0) (r.a2a.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 3 0 (pLinW (r.b2a.getD m 0) (r.b2a.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 2 3 (pLinW (r.a2b.getD m 0) (r.a2b.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 1 0 (pLinW (r.b2b.getD m 0) (r.b2b.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 1 0 (pLinW (r.a3.getD m 0) (r.a3.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 3 0 (pLinW (r.b3.getD m 0) (r.b3.getD (m + 1) 0)) (-1)
  let stk0 := r.stk.getD 0 []; let stk1 := r.stk.getD 1 []; let stk2 := r.stk.getD 2 []
  let sij0 := r.stij.getD 0 []; let sij1 := r.stij.getD 1 []; let sij2 := r.stij.getD 2 []
  let su20 := r.stu22.getD 0 []; let su21 := r.stu22.getD 1 []; let su22 := r.stu22.getD 2 []
  let su30 := r.stu32.getD 0 []; let su31 := r.stu32.getD 1 []; let su32 := r.stu32.getD 2 []
  let pSu20 := pLinW (su20.getD m 0) (su20.getD (m + 1) 0)
  let pSu21 := pLinW (su21.getD m 0) (su21.getD (m + 1) 0)
  let pSu22 := pLinW (su22.getD m 0) (su22.getD (m + 1) 0)
  let pSu30 := pLinW (su30.getD m 0) (su30.getD (m + 1) 0)
  let pSu31 := pLinW (su31.getD m 0) (su31.getD (m + 1) 0)
  let pSu32 := pLinW (su32.getD m 0) (su32.getD (m + 1) 0)
  let M0 := addTProdPM M0 1 0 (pLinW (stk0.getD m 0) (stk0.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 2 0 (pLinW (stk1.getD m 0) (stk1.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 3 0 (pLinW (stk2.getD m 0) (stk2.getD (m + 1) 0)) (-1)
  let M0 := addSymPM M0 2 2 (pScale (-chaos4MQ) (pAdd pSu20 (pAdd pSu21 pSu22)))
  let M0 := addSymPM M0 3 3 (pScale (-chaos4MQ) (pAdd pSu30 (pAdd pSu31 pSu32)))
  let M0 := addTProdPM M0 1 2 (pLinW (sij0.getD m 0) (sij0.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 1 3 (pLinW (sij1.getD m 0) (sij1.getD (m + 1) 0)) (-1)
  let M0 := addTProdPM M0 2 3 (pLinW (sij2.getD m 0) (sij2.getD (m + 1) 0)) (-1)
  let q4Two : Vector (List Int) 4 :=
    #v[q04Wm, pSub (pScale (-4) pP82) pSu20, pScale (-1) pSu21, pScale (-1) pSu22]
  let q5Two : Vector (List Int) 4 :=
    #v[q05Wm, pSub (pScale (-4) pP83) pSu30, pScale (-1) pSu31,
       pSub [r.lu33P - r.lu33M] pSu32]
  let QT := schur4From6 M0 q4Two q5Two r.qu24 r.qu34
  let q00 := getPM QT 0 0; let q01 := getPM QT 0 1
  let q02 := getPM QT 0 2; let q03 := getPM QT 0 3
  let q11 := getPM QT 1 1; let q12 := getPM QT 1 2; let q13 := getPM QT 1 3
  let q22 := getPM QT 2 2; let q23 := getPM QT 2 3; let q33 := getPM QT 3 3
  let mQ2 := pSub (pMul q11 q22) (pMul q12 q12)
  let mQ3 := pSymDet3 q11 q12 q13 q22 q23 q33
  let mQ4 := pSymDet4 q00 q01 q02 q03 q11 q12 q13 q22 q23 q33
  okA && unitSegStrictOK 2 q11 && unitSegStrictOK 5 mQ2 &&
    unitSegStrictOK 8 mQ3 && unitSegStrictOK 14 mQ4

def checkTailRayOK (r : Chaos4SOSRow) (g0_120K : Int) : Bool :=
  let K := r.knots.length - 1
  let uK : Int := (r.knots.getD K 0 : Int)
  let r20Y : List Int := [uK, 80]
  let r20Y2 := pMul r20Y r20Y
  let r20Y4 := pMul r20Y2 r20Y2
  let r20Y6 := pMul r20Y4 r20Y2
  let phi0K := r.phi0.getD K 0
  let g0TailY : List Int := [g0_120K, 480 * phi0K]
  let uKSq := uK * uK
  let pTk0 := pSub (pScale (r.tailTk2.getD 0 0) (pSub [uKSq] r20Y2)) [400 * r.tailTk0.getD 0 0]
  let pTk1 := pSub (pScale (r.tailTk2.getD 1 0) (pSub [uKSq] r20Y2)) [400 * r.tailTk0.getD 1 0]
  let pTk2 := pSub (pScale (r.tailTk2.getD 2 0) (pSub [uKSq] r20Y2)) [400 * r.tailTk0.getD 2 0]
  let T0 := zeroPMat4
  let T0 := addSymPM T0 0 0 [chaos4MQ * (r.c0 - r.b2 + 3 * r.c4 - 15 * r.mr6)]
  let T0 := addSymPM T0 0 0 (pScale (-chaos4MQ * chaos4ScalarScale / 20) r20Y)
  let T0 := addSymPM T0 0 0 (pScale ((chaos4MQ / 400) * (r.b2 + 3 * r.lst1)) r20Y2)
  let T0 := addSymPM T0 0 0 (pScale ((chaos4MQ / 160000) * (-r.c4 - r.lst1)) r20Y4)
  let T0 := addSymPM T0 0 0 (pScale ((chaos4MQ / 64000000) * r.mr6) r20Y6)
  let T0 := addSymPM T0 0 1 (pScale (3 * (chaos4MQ / 800) * r.lst1) r20Y2)
  let T0 := addSymPM T0 0 2 (pScale ((chaos4MQ / 800) * r.ru2) r20Y2)
  let T0 := addSymPM T0 0 3 (pScale ((chaos4MQ / 800) * r.ru3) r20Y2)
  let T0 := addSymPM T0 1 1 [chaos4MQ * r.mu.getD 0 0]
  let T0 := addSymPM T0 1 2 [chaos4MQ * r.mu.getD 1 0]
  let T0 := addSymPM T0 2 2 [chaos4MQ * r.mu.getD 2 0]
  let T0 := addSymPM T0 1 3 [chaos4MQ * r.mu.getD 3 0]
  let T0 := addSymPM T0 2 3 [chaos4MQ * r.mu.getD 4 0]
  let T0 := addSymPM T0 3 3 [chaos4MQ * r.mu.getD 5 0]
  let T0 := addSymPM T0 2 2 (pScale (-chaos4MQ) r.q04TailY)
  let T0 := addSymPM T0 3 3 (pScale (-chaos4MQ) r.q05TailY)
  let T0 := addSymPM T0 0 0
    (pSub (pScale (chaos4MQ / 600) (pMul r20Y g0TailY)) [4 * chaos4MQ * phi0K])
  let T0 := addSymPM T0 0 1 [-2 * chaos4MQ * phi0K]
  let T0 := addSymPM T0 0 0 (pScale (chaos4MQ / 400) (pAdd pTk0 (pAdd pTk1 pTk2)))
  let T0 := addSymPM T0 0 1 (pScale (chaos4MQ / 800) pTk0)
  let T0 := addSymPM T0 0 2 (pScale (chaos4MQ / 800) pTk1)
  let T0 := addSymPM T0 0 3 (pScale (chaos4MQ / 800) pTk2)
  let tu2Sum := r.tailTu22.getD 0 0 + r.tailTu22.getD 1 0 + r.tailTu22.getD 2 0
  let tu3Sum := r.tailTu32.getD 0 0 + r.tailTu32.getD 1 0 + r.tailTu32.getD 2 0
  let T0 := addSymPM T0 2 2 [-chaos4MQ * tu2Sum]
  let T0 := addSymPM T0 3 3 [-chaos4MQ * tu3Sum]
  let T0 := addTProdPM T0 1 2 [r.tailTij.getD 0 0] (-1)
  let T0 := addTProdPM T0 1 3 [r.tailTij.getD 1 0] (-1)
  let T0 := addTProdPM T0 2 3 [r.tailTij.getD 2 0] (-1)
  let t4Two : Vector (List Int) 4 :=
    #v[r.q04TailY, [-r.tailTu22.getD 0 0], [-r.tailTu22.getD 1 0], [-r.tailTu22.getD 2 0]]
  let t5Two : Vector (List Int) 4 :=
    #v[r.q05TailY, [-r.tailTu32.getD 0 0], [-r.tailTu32.getD 1 0],
       [r.lu33P - r.lu33M - r.tailTu32.getD 2 0]]
  let TT := schur4From6 T0 t4Two t5Two r.qu24 r.qu34
  let t00 := getPM TT 0 0; let t01 := getPM TT 0 1
  let t02 := getPM TT 0 2; let t03 := getPM TT 0 3
  let t11 := getPM TT 1 1; let t12 := getPM TT 1 2; let t13 := getPM TT 1 3
  let t22 := getPM TT 2 2; let t23 := getPM TT 2 3; let t33 := getPM TT 3 3
  let mT2 := pSub (pMul t11 t22) (pMul t12 t12)
  let mT3 := pSymDet3 t11 t12 t13 t22 t23 t33
  let mT4 := pSymDet4 t00 t01 t02 t03 t11 t12 t13 t22 t23 t33
  pTrimOK 0 t11 && decide (0 < t11.getD 0 0) &&
    unitRayStrictOK 2 mT2 && unitRayStrictOK 4 mT3 && unitRayStrictOK 10 mT4

def checkFarkasOK (r : Chaos4SOSRow) : Bool :=
  let S : ℚ := (chaos4ScalarScale : ℚ)
  let omQ : ℚ := (r.omegaOp : ℚ) / (chaos4OmScale : ℚ)
  let a1Max : ℚ := min 32 ((4 / 9 : ℚ) * r.sHi)
  let a2Max : ℚ := min 216 ((2 / 3 : ℚ) * r.sHi)
  let mu0 := (r.mu.getD 0 0 : ℚ); let mu1 := (r.mu.getD 1 0 : ℚ); let mu2 := (r.mu.getD 2 0 : ℚ)
  let mu3 := (r.mu.getD 3 0 : ℚ); let mu4 := (r.mu.getD 4 0 : ℚ); let mu5 := (r.mu.getD 5 0 : ℚ)
  let mw0 := (r.mw.getD 0 0 : ℚ); let mw1 := (r.mw.getD 1 0 : ℚ); let mw2 := (r.mw.getD 2 0 : ℚ)
  let mw3 := (r.mw.getD 3 0 : ℚ); let mw4 := (r.mw.getD 4 0 : ℚ); let mw5 := (r.mw.getD 5 0 : ℚ)
  let e1 := (r.eta.getD 0 0 : ℚ); let e2 := (r.eta.getD 1 0 : ℚ)
  let e4 := (r.eta.getD 2 0 : ℚ); let e6 := (r.eta.getD 3 0 : ℚ)
  let e7 := (r.eta.getD 4 0 : ℚ); let e8 := (r.eta.getD 5 0 : ℚ)
  let c0Q : ℚ := ((r.c0 + 4464660 * r.mr6 : Int) : ℚ) / S
  let csQ : ℚ := (-(r.c4 : ℚ)) / S + mu0 / (12 * S) + mw0 / (2 * S)
  let ca1Q : ℚ := ((r.qu24 : ℚ) / S) * (405 / 16 : ℚ) * a1Max
    + ((r.qu34 : ℚ) / S) * (15 / 256 : ℚ) * a1Max
    + ((r.lu33P : ℚ) / S) * (omQ / 4)
    + (r.ru2 : ℚ) / (2 * S) + (r.ru3 : ℚ) / (4 * S)
    + (6 * mu0 + 12 * mu1 + 4 * mu2 + 6 * mu3 + 4 * mu4 + mu5) / (16 * S)
    + (12 * mw1 + 4 * mw2 + 6 * mw3 + 4 * mw4 + mw5) / (8 * S)
  let ca2Q : ℚ := ((r.qu24 : ℚ) / S) * (213 / 128 : ℚ) * a2Max
    + (r.ru2 : ℚ) / (6 * S)
    + (9 * mu0 + 12 * mu1 + 2 * mu2) / (72 * S)
    + (9 * mw0 + 24 * mw1 + 4 * mw2) / (36 * S)
  let topQ : ℚ := c0Q + (-e1 * r.sLo + e2 * r.sHi + 32 * e4 + 216 * e6) / S
  decide (csQ ≤ (-e1 + e2 - 4 * e7 + 4 * e8) / S) &&
  decide (ca1Q ≤ (e4 + 9 * e7 - 39 * e8) / S) &&
  decide (ca2Q ≤ (e6 + 6 * e7 - 6 * e8) / S) &&
  decide (topQ < r.bound)

/-- Master computable check for one real fourth-chaos SOS slab certificate. -/
def checkChaos4SOSRow (r : Chaos4SOSRow) : Bool :=
  let K := r.knots.length - 1
  let g0_120 := g0Knots120 r.knots r.phi0 r.phi0B2 K
  let gk40 : Vector (List Int) 3 :=
    #v[gLinKnots40 r.knots (r.phik.getD 0 []) K,
       gLinKnots40 r.knots (r.phik.getD 1 []) K,
       gLinKnots40 r.knots (r.phik.getD 2 []) K]
  let hk40 : Vector (List Int) 3 :=
    #v[hLinKnots40 r.knots (r.psik.getD 0 []) K,
       hLinKnots40 r.knots (r.psik.getD 1 []) K,
       hLinKnots40 r.knots (r.psik.getD 2 []) K]
  let g82_40 := gLinKnots40 r.knots r.phi82 K
  let g83_40 := gLinKnots40 r.knots r.phi83 K
  let h92_2400 := h9Knots2400 r.knots r.phi82 g82_40 K
  let h93_2400 := h9Knots2400 r.knots r.phi83 g83_40 K
  checkShapeOK r &&
  checkScalarsAndKnotsOK r &&
  (List.range K).all (fun m ↦
    checkSegmentOK r g0_120 gk40 hk40 g82_40 g83_40 h92_2400 h93_2400 m) &&
  checkTailRayOK r (g0_120.getD K 0) &&
  checkFarkasOK r

end Grothe.Chaos.Fourth
