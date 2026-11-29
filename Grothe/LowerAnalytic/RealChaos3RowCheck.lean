import Grothe.LowerAnalytic.RadiusRowCheck

/-!
# Computable Uniform-Integer Bernstein Checker for Real Third-Chaos SOS Rows

Lightweight computable module (importing only `Grothe.LowerAnalytic.RadiusRowCheck`, zero heavy
analysis imports) that checks one slab row of the Cubic-Bubble Quartic-`η` Malliavin–Stein SOS
hierarchy on `V₃(ℝᵈ)` via `decide +kernel`.

* **Interior `[0, r_K]` (`K = 40` cells in `(1/20) ℕ`):** all 20 continuous knot arrays, cubic
  `φ₁` bubble coefficients, and cell polynomials are stored as exact `Int`s at uniform scale
  `scale : ℕ`, with `sqrt_m_ub = sqrtM / mScale`; all 9 sub-cone and `4 × 4` Sylvester-minor
  positivity checks on normalized cell coordinate `w ∈ [0, 1]` run in pure `Int` arithmetic via
  `segOK deg 0 1 cov p`.
* **Tail ray `[r_K, ∞)` (`R = 20 r ≥ K_40`):** `3 × 3` tail minors run in pure `Int` arithmetic via
  `rayOK deg K_40 cov p`.
* **4-corner `(s_*, θ_*) ∈ {s_lo, s_hi} × {0, 1}` envelope on `x ∈ [x_lo, 1]`:** builds `N(x)` and
  `N(x)² - R(x)² (36 + 54 x²)` on `u ∈ [0, 1]` (`x = x_lo + (1 - x_lo) u`), scales to exact `Int`
  via `cScale` / `cScale²`, and checks `0 ≤ N` and strict `0 < N² - R² q` via `segOK`.

Analytic soundness (`realChaos3Row_sound`) is proved in `Grothe/LowerAnalytic/RealChaos3Sound.lean`.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic

/-! ### Integer Polynomial Determinants -/

def pDet2 (a00 a01 a10 a11 : List Int) : List Int :=
  pSub (pMul a00 a11) (pMul a01 a10)

def pDet3 (a00 a01 a02 a10 a11 a12 a20 a21 a22 : List Int) : List Int :=
  let t0 := pMul a00 (pDet2 a11 a12 a21 a22)
  let t1 := pMul a01 (pDet2 a10 a12 a20 a22)
  let t2 := pMul a02 (pDet2 a10 a11 a20 a21)
  pAdd (pSub t0 t1) t2

def pDet4Sym (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) : List Int :=
  let m0 := pMul a00 (pDet3 a11 a12 a13 a12 a22 a23 a13 a23 a33)
  let m1 := pMul a01 (pDet3 a01 a12 a13 a02 a22 a23 a03 a23 a33)
  let m2 := pMul a02 (pDet3 a01 a11 a13 a02 a12 a23 a03 a13 a33)
  let m3 := pMul a03 (pDet3 a01 a11 a12 a02 a12 a22 a03 a13 a23)
  pSub (pAdd (pSub m0 m1) m2) m3

/-! ### Unreduced Fractions (`UFrac`, Zero `Nat.gcd`) for the 4-Corner Envelope -/

/-- Unreduced fraction `num / (denPred + 1)`, avoiding `Nat.gcd` (`WellFounded.fix`) in
`decide +kernel`. -/
structure UFrac where
  num : Int
  denPred : ℕ
  deriving DecidableEq, Repr

def UFrac.den (a : UFrac) : ℕ := a.denPred + 1

def ufMk (n : Int) (d : ℕ) : UFrac := ⟨n, d - 1⟩

def ufOfInt (n : Int) : UFrac := ⟨n, 0⟩

def ufOfRat (q : ℚ) : UFrac := ufMk q.num q.den

def ufNeg (a : UFrac) : UFrac := ⟨-a.num, a.denPred⟩

def ufAdd (a b : UFrac) : UFrac :=
  ufMk (a.num * (b.den : Int) + b.num * (a.den : Int)) (a.den * b.den)

def ufSub (a b : UFrac) : UFrac :=
  ufMk (a.num * (b.den : Int) - b.num * (a.den : Int)) (a.den * b.den)

def ufMul (a b : UFrac) : UFrac :=
  ufMk (a.num * b.num) (a.den * b.den)

def ufLe (a b : UFrac) : Bool :=
  decide (a.num * (b.den : Int) ≤ b.num * (a.den : Int))

def ufLt (a b : UFrac) : Bool :=
  decide (a.num * (b.den : Int) < b.num * (a.den : Int))

def pAddUF : List UFrac → List UFrac → List UFrac
  | [], q => q
  | p, [] => p
  | a :: p, b :: q => ufAdd a b :: pAddUF p q

def pSubUF : List UFrac → List UFrac → List UFrac
  | [], q => q.map ufNeg
  | p, [] => p
  | a :: p, b :: q => ufSub a b :: pSubUF p q

def pScaleUF (c : UFrac) (p : List UFrac) : List UFrac :=
  p.map (ufMul c)

def pMulUF : List UFrac → List UFrac → List UFrac
  | [], _ => []
  | a :: p, q => pAddUF (pScaleUF a q) (ufOfInt 0 :: pMulUF p q)

def pAffineUFAux (p : List UFrac) (a w : UFrac) : ℕ → List UFrac → List UFrac
  | 0, acc => acc
  | j + 1, acc =>
      pAffineUFAux p a w j (pAddUF (pMulUF acc [a, w]) [p.getD j (ufOfInt 0)])

def pAffineUF (p : List UFrac) (d : ℕ) (a w : UFrac) : List UFrac :=
  pAffineUFAux p a w (d + 1) []

/-- Check that every coefficient of `p * scale` is an integer and extract the `List Int`
via pure `Int` division/modulo (zero `Nat.gcd`). -/
def ufPolyToInt (scale : ℕ) (p : List UFrac) : Option (List Int) :=
  let sI : Int := (scale : Int)
  if p.all (fun f ↦ (f.num * sI) % (f.den : Int) == 0) then
    some (p.map fun f ↦ (f.num * sI) / (f.den : Int))
  else
    none

/-! ### Row Certificate Data Structures -/

/-- Values of the 20 continuous knot arrays at knot `K_i = 20 r_i`, scaled by `row.scale`. -/
structure RC3Knot where
  k : ℕ
  phi1 : Int
  phi2 : Int
  phi3 : Int
  phi8 : Int
  psi4 : Int
  psi7 : Int
  psi9 : Int
  lB : Int
  ae : Int
  t2 : Int
  lnu0 : Int
  lnuOp : Int
  alphaOp : Int
  alpha1 : Int
  xiWe : Int
  st : Int
  se : Int
  ste : Int
  see2 : Int
  ste2 : Int
  deriving DecidableEq, Repr

/-- One radial cell `[K_k / 20, K_{k+1} / 20]` with normalized coordinate `w ∈ [0, 1]`. -/
structure RC3Cell where
  next : RC3Knot
  b2 : Int
  b3 : Int
  tau3 : List Int
  nu0Sq : List Int
  opC : List Int
  c1Nu1 : List Int
  q03 : List Int
  cDB : ℕ × Cover1
  cNu0 : ℕ × Cover1
  cOp : ℕ × Cover1
  cNu1 : ℕ × Cover1
  cDw : ℕ × Cover1
  cGram : ℕ × Cover1
  cM2 : ℕ × Cover1
  cM3 : ℕ × Cover1
  cM4 : ℕ × Cover1
  deriving DecidableEq, Repr

/-- Running integral primitives scaled by `240 * row.scale` at the current knot. -/
structure RC3Prims where
  g1 : Int
  g2 : Int
  g3 : Int
  g8 : Int
  h4 : Int
  h7 : Int
  h9 : Int
  deriving DecidableEq, Repr

/-- Complete certified slab row for `s(F) ∈ [sLo, sHi]`. -/
structure RealChaos3Row where
  sLo : ℚ
  sHi : ℚ
  bound : ℚ
  sigLo : ℚ
  sigHi : ℚ
  rAnch : ℚ
  xLo : ℚ
  scale : ℕ
  mScale : ℕ
  sqrtM : Int
  cScale : ℕ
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
  lamE3 : Int
  lamE4 : Int
  deltaM11 : Int
  xt0Tail : Int
  xt2Tail : Int
  xe0Tail : Int
  xe2Tail : Int
  xteTail : Int
  h4Init : Int
  h7Init : Int
  h9Init : Int
  knot0 : RC3Knot
  cells : List RC3Cell
  tailCov : ℕ × Cover1
  cornerCovs : List ((ℕ × Cover1) × (ℕ × Cover1))
  deriving DecidableEq, Repr

/-! ### Interior Cell, Tail Ray, and 4-Corner Verification -/

def rc3KnotSignsOK (kn : RC3Knot) : Bool :=
  decide (0 < kn.ae) && decide (0 < kn.alphaOp) && decide (0 < kn.alpha1) &&
    decide (0 ≤ kn.xiWe) && decide (0 ≤ kn.st) && decide (0 ≤ kn.se) &&
    decide (0 ≤ kn.ste) && decide (0 ≤ kn.see2) && decide (0 ≤ kn.ste2)

def seg01DC (dc : ℕ × Cover1) (p : List Int) : Bool :=
  segOK dc.1 0 1 dc.2 p

/-- Check all 9 cone and Sylvester-minor polynomials on one cell `[curr.k, cell.next.k]`. -/
def checkRC3OneCell (r : RealChaos3Row) (curr : RC3Knot) (pr : RC3Prims)
    (c : RC3Cell) : Bool :=
  let nx := c.next
  let dK : Int := (nx.k : Int) - (curr.k : Int)
  let S : Int := (r.scale : Int)
  let M : Int := (r.mScale : Int)
  let C192 : Int := 192000000
  let r20 : List Int := [(curr.k : Int), dK]
  let r20_2 := pMul r20 r20
  let r20_4 := pMul r20_2 r20_2
  let r20_6 := pMul r20_4 r20_2
  let linW (a0 a1 : Int) : List Int := [a0, a1 - a0]
  let primLinW (g0 a0 a1 : Int) : List Int := [g0, 12 * dK * a0, 6 * dK * (a1 - a0)]
  let c1_p1 := nx.phi1 - curr.phi1 + c.b2 - c.b3
  let c2_p1 := -c.b2 + 3 * c.b3
  let c3_p1 := -2 * c.b3
  let p1W : List Int := [curr.phi1, c1_p1, c2_p1, c3_p1]
  let g1_240 : List Int :=
    [pr.g1, 12 * dK * curr.phi1, 6 * dK * c1_p1, 4 * dK * c2_p1, 3 * dK * c3_p1]
  let p2W := linW curr.phi2 nx.phi2
  let p3W := linW curr.phi3 nx.phi3
  let p8W := linW curr.phi8 nx.phi8
  let ps4W := linW curr.psi4 nx.psi4
  let ps7W := linW curr.psi7 nx.psi7
  let ps9W := linW curr.psi9 nx.psi9
  let lbW := linW curr.lB nx.lB
  let aeW := linW curr.ae nx.ae
  let t2W := linW curr.t2 nx.t2
  let lnu0W := linW curr.lnu0 nx.lnu0
  let lnuOpW := linW curr.lnuOp nx.lnuOp
  let alopW := linW curr.alphaOp nx.alphaOp
  let al1W := linW curr.alpha1 nx.alpha1
  let xiWeW := linW curr.xiWe nx.xiWe
  let stW := linW curr.st nx.st
  let seW := linW curr.se nx.se
  let steW := linW curr.ste nx.ste
  let see2W := linW curr.see2 nx.see2
  let ste2W := linW curr.ste2 nx.ste2
  let g2_240 := primLinW pr.g2 curr.phi2 nx.phi2
  let g3_240 := primLinW pr.g3 curr.phi3 nx.phi3
  let g8_240 := primLinW pr.g8 curr.phi8 nx.phi8
  let h4_240 := primLinW pr.h4 curr.psi4 nx.psi4
  let h7_240 := primLinW pr.h7 curr.psi7 nx.psi7
  let h9_240 := primLinW pr.h9 curr.psi9 nx.psi9
  -- 6 scalar / Gram sub-cones:
  let dbW := pSub (pScale 2 (pMul aeW t2W)) (pScale 3 (pMul lbW lbW))
  let dnu0W := pSub (pScale (4 * r.lamNu2) c.nu0Sq) (pMul lnu0W lnu0W)
  let dopW := pSub (pScale 4 (pMul alopW c.opC)) (pMul lnuOpW lnuOpW)
  let lnu1_60 := pAdd g8_240 (pScale 120 ps9W)
  let dnu1W := pSub (pScale 14400 (pMul al1W c.c1Nu1)) (pMul lnu1_60 lnu1_60)
  let mu11t_240 := pAdd (pScale 240 (pAdd [r.mu11] xiWeW)) h9_240
  let dwExact := pSub (pScale r.mu00 mu11t_240) [240 * r.mu01 * r.mu01]
  let dwStrict := pSub dwExact [1]
  let lA_120 := pAdd g2_240 (pScale 120 (pSub (pScale 2 ps4W) lbW))
  let lnuRem_120 := pAdd g3_240 (pScale 120 (pSub (pScale 2 ps7W) (pAdd lnu0W lnuOpW)))
  let quadGram := pAdd
    (pSub (pMul mu11t_240 (pMul lA_120 lA_120))
      (pScale (480 * r.mu01) (pMul lA_120 lnuRem_120)))
    (pScale (240 * r.mu00) (pMul lnuRem_120 lnuRem_120))
  let dgramW := pSub (pScale 230400 (pMul dwExact c.tau3)) (pScale 3 quadGram)
  -- `4 × 4` Quartic-`η` SOS matrix `A = 3 S M D (2 Q_perm) D` (`D = diag(1, 1, 40, 8000)`):
  let A00 : List Int := [6 * M * r.lamE4]
  let A01 := pScale (3 * M) (pSub (pScale 3 p8W) ste2W)
  let A11 := pScale (6 * M) (pSub (pAdd [r.m00] (pScale 3 p2W)) t2W)
  let A02 := pScale 120 (pSub [M * r.lamE3]
    (pAdd (pScale (3 * r.sqrtM) al1W) (pScale M see2W)))
  let A12 := pScale 120 (pSub (pScale M (pAdd [2 * r.m01] (pScale 3 p3W)))
    (pAdd (pScale (3 * r.sqrtM) alopW) (pScale M steW)))
  let A22 := pSub
    (pSub (pAdd [9600 * M * r.m11] (pScale (28800 * M) p8W))
      (pAdd (pScale (6 * M) (pMul r20 g8_240)) (pScale (80 * M) h9_240)))
    (pAdd (pScale (28800 * r.sqrtM) al1W)
      (pAdd (pScale (9600 * M) (pAdd see2W ste2W)) (pScale (19200 * M) c.q03)))
  let A03 := pScale (48000 * M) c.q03
  let pTm1_4800 := pSub
    (pSub (pAdd (pScale (12 * M * r.gvt) r20_2) (pScale (14400 * M) (pAdd p1W p2W)))
      (pAdd (pScale (3 * M) (pMul r20 g2_240)) (pScale (80 * M) h4_240)))
    (pAdd (pScale (4800 * M) (pAdd c.tau3 (pAdd c.c1Nu1
        (pAdd (pScale 2 t2W) (pAdd stW steW)))))
      (pScale (14400 * r.sqrtM) alopW))
  let pEm1_4800 := pSub
    (pAdd (pAdd (pScale (12 * M * r.gve) r20_2) (pScale (14400 * M) p3W))
      (pSub (pScale (80 * M) h4_240)
        (pAdd (pScale (3 * M) (pMul r20 g3_240)) (pScale (40 * M) h7_240))))
    (pAdd (pScale (4800 * M) (pAdd aeW (pAdd seW steW)))
      (pScale (4800 * r.sqrtM) (pAdd (pScale 3 alopW) (pScale 4 xiWeW))))
  let A13 := pScale 5 pTm1_4800
  let A23 := pScale 200 pEm1_4800
  let p0_U := pSub
    (pAdd
      (pAdd
        (pSub [C192 * M * r.lam0] (pScale (9600000 * S * M) r20))
        (pAdd (pScale (480000 * M * r.lam1) r20_2)
          (pAdd (pScale (1200 * M * r.lam2) r20_4) (pScale (3 * M * r.lam3) r20_6))))
      (pSub (pScale (3 * C192 * M) p1W) (pScale (120000 * M) (pMul r20 g1_240))))
    (pAdd
      (pScale (C192 * M) (pAdd c.nu0Sq (pAdd c.opC (pAdd c.c1Nu1
        (pAdd c.tau3 (pAdd aeW (pAdd t2W (pAdd stW (pAdd seW steW)))))))))
      (pScale (C192 * r.sqrtM) (pAdd (pScale 3 alopW) (pScale 4 xiWeW))))
  let A33 := pScale 2 p0_U
  let m2Strict := pSub (pDet2 A00 A01 A01 A11) [1]
  let m3Strict := pSub (pDet3 A00 A01 A02 A01 A11 A12 A02 A12 A22) [1]
  let m4Nonneg := pDet4Sym A00 A01 A02 A03 A11 A12 A13 A22 A23 A33
  seg01DC c.cDB dbW && seg01DC c.cNu0 dnu0W && seg01DC c.cOp dopW &&
    seg01DC c.cNu1 dnu1W && seg01DC c.cDw dwStrict && seg01DC c.cGram dgramW &&
    seg01DC c.cM2 m2Strict && seg01DC c.cM3 m3Strict && seg01DC c.cM4 m4Nonneg

def stepRC3Prims (curr nx : RC3Knot) (b2 : Int) (pr : RC3Prims) : RC3Prims :=
  let dK : Int := (nx.k : Int) - (curr.k : Int)
  { g1 := pr.g1 + dK * (6 * (curr.phi1 + nx.phi1) + 2 * b2)
    g2 := pr.g2 + 6 * dK * (curr.phi2 + nx.phi2)
    g3 := pr.g3 + 6 * dK * (curr.phi3 + nx.phi3)
    g8 := pr.g8 + 6 * dK * (curr.phi8 + nx.phi8)
    h4 := pr.h4 + 6 * dK * (curr.psi4 + nx.psi4)
    h7 := pr.h7 + 6 * dK * (curr.psi7 + nx.psi7)
    h9 := pr.h9 + 6 * dK * (curr.psi9 + nx.psi9) }

/-- Check the infinite tail ray `[r_K, ∞)` at the terminal knot `last`. -/
def checkRC3Tail (r : RealChaos3Row) (last : RC3Knot) (pr : RC3Prims) : Bool :=
  let KK : Int := (last.k : Int)
  let S : Int := (r.scale : Int)
  let m11Eff : Int := r.m11 - r.deltaM11
  let t00 : List Int := [6 * r.m00]
  let t01 : List Int := [6 * r.m01 - 3 * r.xteTail]
  let t11 : List Int := [6 * m11Eff]
  let m2TailPos := decide (0 < 36 * r.m00 * m11Eff - (6 * r.m01 - 3 * r.xteTail) ^ 2)
  let t02 : List Int :=
    [24000 * (-2 * r.m00 - 2 * r.m01 + 3 * last.phi1 - r.xt0Tail)
      + 60 * r.xt2Tail * KK * KK, 0, 60 * (r.gvt - r.xt2Tail)]
  let t12 : List Int :=
    [24000 * (-2 * r.m01 - 2 * m11Eff - r.xe0Tail)
      + 60 * r.xe2Tail * KK * KK, 0, 60 * (r.gve - r.xe2Tail)]
  let t22 : List Int :=
    [384000000 * (r.lam0 + r.m00 + 2 * r.m01 + m11Eff),
     -19200000 * S - 240000 * (pr.g1 - 12 * KK * last.phi1),
     960000 * (r.lam1 - r.gvt - r.gve) - 2880000 * last.phi1,
     0,
     2400 * r.lam2,
     0,
     6 * r.lam3]
  let m3Tail := pDet3 t00 t01 t02 t01 t11 t12 t02 t12 t22
  m2TailPos && rayOK r.tailCov.1 last.k r.tailCov.2 m3Tail

/-- Single-pass recursive check across all cells and the terminal tail ray. -/
def checkRC3Chain (r : RealChaos3Row) : RC3Knot → RC3Prims → List RC3Cell → Bool
  | last, pr, [] =>
      rc3KnotSignsOK last &&
        (last.phi2 == 0) && (last.phi3 == 0) && (last.phi8 == 0) &&
        (last.psi4 == 0) && (last.psi7 == 0) && (last.psi9 == 0) &&
        (pr.g2 == 0) && (pr.g3 == 0) && (pr.g8 == 0) &&
        (pr.h4 == 0) && (pr.h7 == 0) && (pr.h9 == 0) &&
        checkRC3Tail r last pr
  | curr, pr, c :: rest =>
      decide (curr.k < c.next.k) && rc3KnotSignsOK curr &&
        checkRC3OneCell r curr pr c &&
        checkRC3Chain r c.next (stepRC3Prims curr c.next c.b2 pr) rest

/-- Unreduced-fraction polynomials `(nx, rx)` in `x` for one `(s_*, θ_*)` corner. -/
def rc3CornerNRUF (r : RealChaos3Row) (sEp sigSec : UFrac) (theta : Int) :
    List UFrac × List UFrac :=
  let c0I : Int := r.lam0 + r.lam1 + 3 * r.lam2 + 15 * r.lam3
  let cs3I : Int := 3 * r.lam2 + 45 * r.lam3 + r.gvt
  let cmI : Int := 8 * r.m00 + 8 * r.m01 + 2 * r.m11
    + 16 * r.mu00 + 16 * r.mu01 + 4 * r.mu11 + 6 * r.gve
  let cuI : Int := 6 * r.m00 + 24 * r.mu00
  let le3PosI : Int := if 0 < r.lamE3 then r.lamE3 else 0
  let le3NegI : Int := if r.lamE3 < 0 then -r.lamE3 else 0
  let c0 : UFrac := ufMk c0I r.scale
  let cs : UFrac := ufMk cs3I (3 * r.scale)
  let cm : UFrac := ufMk cmI r.scale
  let cu : UFrac := ufMk cuI r.scale
  let sLoU : UFrac := ufOfRat r.sLo
  let sHiU : UFrac := ufOfRat r.sHi
  let sSum : UFrac := ufAdd sLoU sHiU
  let rAnchU : UFrac := ufOfRat r.rAnch
  let rAnch3 : UFrac := ufMul (ufMul rAnchU rAnchU) rAnchU
  let sigTan : UFrac := ufMul (ufMk 1 2)
    (ufSub (ufMul (ufOfInt 3) (ufMul rAnchU sEp)) rAnch3)
  let ssqSec : UFrac := ufSub (ufMul sSum sEp) (ufMul sLoU sHiU)
  let ssqTan : UFrac := ufSub (ufMul sSum sEp)
    (ufMul (ufMk 1 4) (ufMul sSum sSum))
  let qx : List UFrac := ([36, 0, 54] : List Int).map ufOfInt
  let qx2 : List UFrac := ([1296, 0, 3888, 0, 2916] : List Int).map ufOfInt
  let qx3 : List UFrac := ([46656, 0, 209952, 0, 314928, 0, 157464] : List Int).map ufOfInt
  let p6x : List UFrac := ([0, 32400, 9720, 14580] : List Int).map ufOfInt
  let cA : UFrac := ufSub (ufSub (ufOfRat r.bound) c0) (ufMul sEp cs)
  let cB : UFrac := ufMul sEp cm
  let cC : UFrac := ufMul sEp cu
  let cD : UFrac := ufSub
    (ufMul (ufMk ((1 - theta) * (4320 * r.lam3 + 8 * le3NegI)) r.scale) ssqTan)
    (ufMul (ufMk ((1 - theta) * (9 * r.lamNu2 + 8 * le3PosI)
      + (12 + 48 * theta) * r.lamE4) r.scale) ssqSec)
  let cE : UFrac := ufMul (ufMk r.lam3 r.scale) sigSec
  let cF : UFrac := ufSub
    (ufMul (ufMk (r.lamNu2 * (6 + 9 * theta) + 8 * theta * le3PosI) r.scale) sigSec)
    (ufMul (ufMk (theta * (4320 * r.lam3 + 8 * le3NegI)) r.scale) sigTan)
  let cG : UFrac := ufMul (ufMk ((1 - theta) * 48 * r.lamE4) r.scale) (ufMul sEp sigSec)
  let nx : List UFrac := pAddUF
    (pSubUF (pScaleUF cA qx3) (pMulUF [cB, ufOfInt 0, cC] qx2))
    (pScaleUF cD qx)
  let rx : List UFrac := pAddUF (pMulUF (pAddUF (pScaleUF cE p6x) [cF]) qx) [cG]
  (nx, rx)

/-- Check one `(s_*, θ_*)` corner on `x ∈ [xLo, 1]` using integer polynomial squaring. -/
def checkRC3Corner (r : RealChaos3Row) (sEp sigSec : UFrac) (theta : Int)
    (covN covD : ℕ × Cover1) : Bool :=
  let (nx, rx) := rc3CornerNRUF r sEp sigSec theta
  let xNum : Int := r.xLo.num
  let xDenNat : ℕ := r.xLo.den
  let xDen : Int := (xDenNat : Int)
  let xLoU : UFrac := ufMk xNum xDenNat
  let hU : UFrac := ufMk (xDen - xNum) xDenNat
  let nxU := pAffineUF nx 6 xLoU hU
  let rxU := pAffineUF rx 5 xLoU hU
  if r.cScale % xDenNat == 0 then
    let rxScale : ℕ := r.cScale / xDenNat
    match ufPolyToInt r.cScale nxU, ufPolyToInt rxScale rxU with
    | some nxInt, some rxInt =>
        let qxUInt := pAffine [36 * xDen * xDen, 0, 54] 2 xNum (xDen - xNum)
        let dxInt := pSub (pMul nxInt nxInt) (pMul (pMul rxInt rxInt) qxUInt)
        seg01DC covN nxInt && seg01DC covD (pSub dxInt [1])
    | _, _ => false
  else
    false

/-- Complete computable check of one `RealChaos3Row` against `claimBound` (zero `Nat.gcd`). -/
def checkRealChaos3Row (r : RealChaos3Row) (claimBound : ℚ) : Bool :=
  let m11Eff : Int := r.m11 - r.deltaM11
  let sLoU := ufOfRat r.sLo
  let sHiU := ufOfRat r.sHi
  let sigLoU := ufOfRat r.sigLo
  let sigHiU := ufOfRat r.sigHi
  let rAnchU := ufOfRat r.rAnch
  let xLoU := ufOfRat r.xLo
  let sqrtMUbU := ufMk r.sqrtM r.mScale
  let sLo3 := ufMul (ufMul sLoU sLoU) sLoU
  let sHi3 := ufMul (ufMul sHiU sHiU) sHiU
  let rAnch2 := ufMul rAnchU rAnchU
  ufLe (ufOfInt 0) sLoU && ufLt sLoU sHiU && ufLe sHiU (ufOfInt 90) &&
    ufLe (ufOfRat r.bound) (ufOfRat claimBound) &&
    decide (0 < r.scale) && decide (0 < r.mScale) && decide (0 < r.cScale) &&
    decide (0 < r.sqrtM) &&
    ufLe sHiU (ufMul (ufOfInt 36) (ufMul sqrtMUbU sqrtMUbU)) &&
    ufLe (ufOfInt 0) sigLoU && ufLe sLo3 (ufMul sigLoU sigLoU) &&
    ufLe (ufOfInt 0) sigHiU && ufLe sHi3 (ufMul sigHiU sigHiU) &&
    ufLe (ufOfInt 0) rAnchU && ufLe sLoU rAnch2 && ufLe rAnch2 sHiU &&
    ufLe (ufOfInt 0) xLoU && ufLt xLoU (ufOfInt 1) &&
    (decide (r.xLo.num == 0) ||
      ufLe (ufAdd (ufOfInt 36) (ufMul (ufOfInt 54) (ufMul xLoU xLoU))) sLoU) &&
    decide (0 < r.lam3) && decide (0 < r.lamNu2) &&
    decide (0 < r.lamE4) && decide (0 ≤ r.deltaM11) &&
    decide (r.lamE3 * r.lamE3 ≤ 4 * r.lamE4 * r.deltaM11) &&
    decide (0 < r.m00) && decide (0 < m11Eff) &&
    decide (r.m01 * r.m01 < r.m00 * m11Eff) &&
    decide (0 < r.mu00) && decide (0 < r.mu11) &&
    decide (r.mu01 * r.mu01 < r.mu00 * r.mu11) &&
    decide (0 ≤ r.xt0Tail) && decide (0 ≤ r.xt2Tail) &&
    decide (0 ≤ r.xe0Tail) && decide (0 ≤ r.xe2Tail) && decide (0 ≤ r.xteTail) &&
    (r.knot0.k == 0) && (r.knot0.psi4 == 0) && (r.knot0.psi7 == 0) && (r.knot0.psi9 == 0) &&
    !r.cells.isEmpty &&
    checkRC3Chain r r.knot0
      ⟨0, 0, 0, 0, r.h4Init, r.h7Init, r.h9Init⟩ r.cells &&
    match r.cornerCovs with
    | [(cN0, cD0), (cN1, cD1), (cN2, cD2), (cN3, cD3)] =>
        checkRC3Corner r sLoU sigLoU 0 cN0 cD0 &&
          checkRC3Corner r sLoU sigLoU 1 cN1 cD1 &&
          checkRC3Corner r sHiU sigHiU 0 cN2 cD2 &&
          checkRC3Corner r sHiU sigHiU 1 cN3 cD3
    | _ => false

end Grothe.LowerAnalytic
