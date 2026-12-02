import Grothe.Chaos.SOS.FastPoly

/-!
# Unified Zero-Gram Schur–Sylvester–Bernstein checker for fourth-chaos SOS certificates

This zero-analysis computable module verifies all 22 fourth-chaos (`Chaos4`) Malliavin–Stein
SOS slab covers (`s = E[F⁴] - 3 ∈ [3 / 200000, 636]`, bound `79788456 / 100000000 < √(2 / π)`)
via proof-producing kernel reduction (`decide +kernel`) with **zero polynomial Gram matrices**,
flat `Sym4` / `Row6` / `BRaw4` structures (zero `Vector` proof overhead and zero `pDivExact`
divisions), pure-GMP `CInt` `4 × 4` Sylvester minors (`cpCheck4x4Seg`, `cpCheck4x4Ray`), and
batched segment verification (`checkFourthSegRangeOK` + `checkFourthSOSCell_of_parts`) keeping
per-process peak memory below `1.5 GB`:

1. **Constant `12 × 12` Bareiss Schur certificate**: constructs the constant `6 × 6` lower-right
   block `C6 = buildC6Flat c` (in units of `hMQ = fourthMQ D / 2`) and verifies strict positive
   definiteness of `[[C6, 2^s I_6], [2^s I_6, U6]]` via exact fraction-free `bareissPosDef`.
2. **Direct `4 × 4` polynomial Schur complement + pure-GMP staged Sylvester minors**: assembles
   `(A_m, Q0_m, B_m)` on each segment `m` and `(T0, B_tail)` on both tail rays directly in units
   of `hMQ`, forms `S = 2^(2s) Q0 - hMQ · B U6 Bᵀ` via `schurSym4`, and checks all four trailing
   minors via `cpCheckSym4Seg` / `cpCheckSym4Ray`.
3. **Unified Farkas LP duals**: checks tightened 3D box duals, square-root / `m6` witnesses, and
   both `tr(M³) ∈ [m², m^{3/2}]` branches (selecting either the 1D quadratic secant + AM-GM bound
   or the Wiener `WickJ4c` + midpoint selector bound via `useWienerFarkas`).

Analytic soundness (`fourthSOSCell_sound`, `fourthSOSSlab_sound`) is proved in
`Grothe/Chaos/Fourth/SOSSound.lean`.
-/

namespace Grothe.Chaos.Fourth

open Grothe.Chaos.SOS

/-! ### Section 1: Fixed integer and rational scales -/

/-- Integer scale `10⁶` for `omegaOp`. -/
def fourthOmScale : Int := 1000000

/-- Universal polynomial matrix multiplier `3 * D⁶` for per-cell knot denominator `D`
(`20 ∣ D`, e.g. `D = 80` or `D = 240`). -/
def fourthMQ (D : Int) : Int :=
  let D2 := Int.mul D D
  Int.mul 3 (Int.mul D2 (Int.mul D2 D2))

/-- Integer parameter scale `3 * 10¹⁸`. -/
def fourthParamScale : Int := 3000000000000000000

/-- Integer denominator `10¹²` for LP Farkas dual multipliers. -/
def fourthFarkasScale : Int := 1000000000000

/-- Certified rational upper bound `0.79788456 < √(2 / π) = 0.7978845608...`. -/
def fourthBoundRat : ℚ := 79788456 / 100000000

/-! ### Section 2: Prefix sums, linear interpolation, and flat `Sym4` / `Row6` / `BRaw4` blocks -/

def prefixSumsAux : Int → List Int → List Int
  | acc, [] => [acc]
  | acc, d :: ds => acc :: prefixSumsAux (Int.add acc d) ds

def prefixSums (ds : List Int) : List Int :=
  prefixSumsAux (Int.ofNat 0) ds

/-- Linear segment interpolation `v0 + (v1 - v0) * w` in `w ∈ [0, 1]`. -/
def pLinW (v0 v1 : Int) : List Int :=
  [v0, Int.sub v1 v0]

/-- Flat upper-triangular `4 × 4` symmetric polynomial matrix (zero `Vector`/`Fin` overhead). -/
structure Sym4 where
  m00 : List Int
  m01 : List Int
  m02 : List Int
  m03 : List Int
  m11 : List Int
  m12 : List Int
  m13 : List Int
  m22 : List Int
  m23 : List Int
  m33 : List Int

/-- One 6-entry polynomial row of the `4 × 6` off-diagonal coupling block `B_raw`. -/
structure Row6 where
  p0 : List Int
  p1 : List Int
  p2 : List Int
  p3 : List Int
  p4 : List Int
  p5 : List Int

/-- Flat `4 × 6` off-diagonal coupling block `B_raw` (in units of `hMQ`). -/
structure BRaw4 where
  r0 : Row6
  r1 : Row6
  r2 : Row6
  r3 : Row6

def zeroRow6 : Row6 := ⟨[], [], [], [], [], []⟩
def zeroBRaw4 : BRaw4 := ⟨zeroRow6, zeroRow6, zeroRow6, zeroRow6⟩

def row6AddAt (r : Row6) (idx : Nat) (p : List Int) : Row6 :=
  if p.isEmpty then r
  else match r with
  | ⟨p0, p1, p2, p3, p4, p5⟩ =>
    match idx with
    | 0 => ⟨pAdd p0 p, p1, p2, p3, p4, p5⟩
    | 1 => ⟨p0, pAdd p1 p, p2, p3, p4, p5⟩
    | 2 => ⟨p0, p1, pAdd p2 p, p3, p4, p5⟩
    | 3 => ⟨p0, p1, p2, pAdd p3 p, p4, p5⟩
    | 4 => ⟨p0, p1, p2, p3, pAdd p4 p, p5⟩
    | _ => ⟨p0, p1, p2, p3, p4, pAdd p5 p⟩

def brawAdd (B : BRaw4) (i a : Nat) (p : List Int) : BRaw4 :=
  if p.isEmpty then B
  else match B with
  | ⟨r0, r1, r2, r3⟩ =>
    match i with
    | 0 => ⟨row6AddAt r0 a p, r1, r2, r3⟩
    | 1 => ⟨r0, row6AddAt r1 a p, r2, r3⟩
    | 2 => ⟨r0, r1, row6AddAt r2 a p, r3⟩
    | _ => ⟨r0, r1, r2, row6AddAt r3 a p⟩

def sym4AddUpper (M : Sym4) (i j : Nat) (p : List Int) : Sym4 :=
  if p.isEmpty then M
  else
    let a := min i j
    let b := max i j
    match M with
    | ⟨m00, m01, m02, m03, m11, m12, m13, m22, m23, m33⟩ =>
      match a, b with
      | 0, 0 => ⟨pAdd m00 p, m01, m02, m03, m11, m12, m13, m22, m23, m33⟩
      | 0, 1 => ⟨m00, pAdd m01 p, m02, m03, m11, m12, m13, m22, m23, m33⟩
      | 0, 2 => ⟨m00, m01, pAdd m02 p, m03, m11, m12, m13, m22, m23, m33⟩
      | 0, 3 => ⟨m00, m01, m02, pAdd m03 p, m11, m12, m13, m22, m23, m33⟩
      | 1, 1 => ⟨m00, m01, m02, m03, pAdd m11 p, m12, m13, m22, m23, m33⟩
      | 1, 2 => ⟨m00, m01, m02, m03, m11, pAdd m12 p, m13, m22, m23, m33⟩
      | 1, 3 => ⟨m00, m01, m02, m03, m11, m12, pAdd m13 p, m22, m23, m33⟩
      | 2, 2 => ⟨m00, m01, m02, m03, m11, m12, m13, pAdd m22 p, m23, m33⟩
      | 2, 3 => ⟨m00, m01, m02, m03, m11, m12, m13, m22, pAdd m23 p, m33⟩
      | _, _ => ⟨m00, m01, m02, m03, m11, m12, m13, m22, m23, pAdd m33 p⟩

def sym4AddSym (M : Sym4) (i j : Nat) (pDiag pOff : List Int) : Sym4 :=
  if i == j then sym4AddUpper M i i pDiag else sym4AddUpper M i j pOff

/-- Add `sh * ((vA · z)(vB · z) + (vB · z)(vA · z)) * p` to upper-triangular `Sym4`. -/
def sym4AddLinProd (M : Sym4) (a0 a1 a2 a3 b0 b1 b2 b3 : Int)
    (p : List Int) (sh : Int) : Sym4 :=
  if intIsZero sh || p.isEmpty then M
  else
    let sh2 := Int.mul 2 sh
    let f (M : Sym4) (i j : Nat) (c : Int) : Sym4 :=
      if intIsZero c then M else sym4AddUpper M i j (pScale c p)
    let M := f M 0 0 (Int.mul sh2 (Int.mul a0 b0))
    let M := f M 0 1 (Int.mul sh (Int.add (Int.mul a0 b1) (Int.mul a1 b0)))
    let M := f M 0 2 (Int.mul sh (Int.add (Int.mul a0 b2) (Int.mul a2 b0)))
    let M := f M 0 3 (Int.mul sh (Int.add (Int.mul a0 b3) (Int.mul a3 b0)))
    let M := f M 1 1 (Int.mul sh2 (Int.mul a1 b1))
    let M := f M 1 2 (Int.mul sh (Int.add (Int.mul a1 b2) (Int.mul a2 b1)))
    let M := f M 1 3 (Int.mul sh (Int.add (Int.mul a1 b3) (Int.mul a3 b1)))
    let M := f M 2 2 (Int.mul sh2 (Int.mul a2 b2))
    let M := f M 2 3 (Int.mul sh (Int.add (Int.mul a2 b3) (Int.mul a3 b2)))
    f M 3 3 (Int.mul sh2 (Int.mul a3 b3))

def row6Get (r : Row6) : Fin 6 → List Int
  | ⟨0, _⟩ => r.p0
  | ⟨1, _⟩ => r.p1
  | ⟨2, _⟩ => r.p2
  | ⟨3, _⟩ => r.p3
  | ⟨4, _⟩ => r.p4
  | ⟨5, _⟩ => r.p5

def brawGet (B : BRaw4) : Fin 4 → Fin 6 → List Int
  | ⟨0, _⟩, j => row6Get B.r0 j
  | ⟨1, _⟩, j => row6Get B.r1 j
  | ⟨2, _⟩, j => row6Get B.r2 j
  | ⟨3, _⟩, j => row6Get B.r3 j

def sym4Get (M : Sym4) (i j : Fin 4) : List Int :=
  match min i.1 j.1, max i.1 j.1 with
  | 0, 0 => M.m00
  | 0, 1 => M.m01
  | 0, 2 => M.m02
  | 0, 3 => M.m03
  | 1, 1 => M.m11
  | 1, 2 => M.m12
  | 1, 3 => M.m13
  | 2, 2 => M.m22
  | 2, 3 => M.m23
  | _, _ => M.m33

/-! ### Section 3: Exact integer spline polynomial builders -/

def pBubbleW (v0 v1 b2 b3 b4 : Int) : List Int :=
  [v0, Int.sub (Int.add (Int.sub v1 v0) b2) b3,
   Int.add (Int.add (Int.neg b2) (Int.mul 3 b3)) b4,
   Int.sub (Int.mul (-2) b3) (Int.mul 2 b4), b4]

def buildG0Knots (knots : List Int) (k0 : ℕ) (phi0 b2 b4 : List Int) (K : ℕ) : List Int :=
  let steps : List Int := (List.range K).map fun m ↦
    let dm := Int.sub (knots.getD (m + 1) 0) (knots.getD m 0)
    Int.mul dm (Int.add (Int.add
      (Int.mul 30 (Int.add (phi0.getD m 0) (phi0.getD (m + 1) 0)))
      (Int.mul 10 (b2.getD m 0)))
      (Int.mul 2 (b4.getD m 0)))
  let raw := prefixSums steps
  let gAtK0 := raw.getD k0 0
  raw.map (fun x ↦ Int.sub x gAtK0)

def g0PolyW (g0m dm p0 p1 b2 b3 b4 : Int) : List Int :=
  [g0m,
   Int.mul (Int.mul 60 dm) p0,
   Int.mul (Int.mul 30 dm) (Int.sub (Int.add (Int.sub p1 p0) b2) b3),
   Int.mul (Int.mul 20 dm) (Int.add (Int.add (Int.neg b2) (Int.mul 3 b3)) b4),
   Int.mul (Int.mul (-30) dm) (Int.add b3 b4),
   Int.mul (Int.mul 12 dm) b4]

def buildCubPrimKnots (knots v b2 : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm := Int.sub (knots.getD (m + 1) 0) (knots.getD m 0)
    Int.mul dm (Int.add
      (Int.mul 6 (Int.add (v.getD m 0) (v.getD (m + 1) 0)))
      (Int.mul 2 (b2.getD m 0)))

def cubPrimW (gm dm v0 v1 b2 b3 : Int) : List Int :=
  [gm,
   Int.mul (Int.mul 12 dm) v0,
   Int.mul (Int.mul 6 dm) (Int.sub (Int.add (Int.sub v1 v0) b2) b3),
   Int.mul (Int.mul 4 dm) (Int.add (Int.neg b2) (Int.mul 3 b3)),
   Int.mul (Int.mul (-6) dm) b3]

def buildH9Knots (knots p b2 g8 : List Int) (K : ℕ) : List Int :=
  prefixSums <| (List.range K).map fun m ↦
    let dm := Int.sub (knots.getD (m + 1) 0) (knots.getD m 0)
    Int.add (Int.mul dm (g8.getD m 0))
      (Int.mul (Int.mul dm dm) (Int.add (Int.add
        (Int.mul 4 (p.getD m 0)) (Int.mul 2 (p.getD (m + 1) 0))) (b2.getD m 0)))

def h9PolyW (hm gm dm p0 p1 b2 : Int) : List Int :=
  let dm2 := Int.mul dm dm
  [hm,
   Int.mul dm gm,
   Int.mul (Int.mul 6 dm2) p0,
   Int.mul (Int.mul 2 dm2) (Int.add (Int.sub p1 p0) b2),
   Int.mul (Int.neg dm2) b2]

/-! ### Section 4: Unified Zero-Gram certificate structures (`FourthSOSCell`, `FourthBox`) -/

/-- Unified Zero-Gram fourth-chaos SOS cell certificate (zero Gram matrices). -/
structure FourthSOSCell where
  sLo : ℚ
  sHi : ℚ
  a1Lo : ℚ
  a1Hi : ℚ
  a2Lo : ℚ
  a2Hi : ℚ
  a3Lo : ℚ
  a3Hi : ℚ
  tightLo : List ℚ
  tightHi : List ℚ
  boxDualsLo : List (List Int)
  boxDualsHi : List (List Int)
  smLoUb : ℚ
  smHiUb : ℚ
  qm : ℚ
  qK3 : ℚ
  sn3Ub : ℚ
  sn2Ub : ℚ
  m6Ub : ℚ
  rho12 : ℚ
  rho13 : ℚ
  rho23 : ℚ
  eta0 : List Int
  eta1 : List Int
  knotDen : ℕ
  knots : List Int
  k0Idx : ℕ
  omegaOp : Int
  c0 : Int
  x1 : Int
  b2 : Int
  k3P : Int
  k3M : Int
  c4 : Int
  lst1 : Int
  xj1 : Int
  xj3 : Int
  xj2Id : Int
  ru2 : Int
  ru3 : Int
  mj : List Int
  mw : List Int
  qj4 : List Int
  syz4 : List Int
  lj13P : Int
  lj13M : Int
  mr6 : Int
  phi0 : List Int
  phi0B2 : List Int
  phi0B3 : List Int
  phi0B4 : List Int
  phik : List (List Int)
  phikB2 : List (List Int)
  phikB3 : List (List Int)
  psik : List (List Int)
  psikB2 : List (List Int)
  psikB3 : List (List Int)
  phi8 : List (List Int)
  phi8B2 : List (List Int)
  q0cW : List (List (List Int))
  q0cTailL : List (List Int)
  q0cTailR : List (List Int)
  xiw1 : List Int
  xiw2 : List Int
  xiw0 : List Int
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
  stjSq : List (List (List Int))
  tailTk0 : List (List Int)
  tailTk2 : List (List Int)
  tailTij : List (List Int)
  tailTjSq : List (List (List Int))
  t0Poly : List (List Int)
  schurShift : ℕ
  u6 : List Int
  useWienerFarkas : Bool := true
  symM6 : Option (ℚ × ℚ × ℚ × ℚ) := none
  syz4Extra : List Int := []
  syz3W : List (List (List Int)) := []
  syz3TailL : List (List Int) := []
  syz3TailR : List (List Int) := []

/-- Axis-aligned 4D rational sub-box `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`. -/
structure FourthBox where
  sLo : ℚ
  sHi : ℚ
  a1Lo : ℚ
  a1Hi : ℚ
  a2Lo : ℚ
  a2Hi : ℚ
  a3Lo : ℚ
  a3Hi : ℚ
  deriving DecidableEq, Repr

def fourthCellBox (c : FourthSOSCell) : FourthBox :=
  ⟨c.sLo, c.sHi, c.a1Lo, c.a1Hi, c.a2Lo, c.a2Hi, c.a3Lo, c.a3Hi⟩

inductive SplitAxis where
  | s | a1 | a2 | a3
  deriving DecidableEq, Repr

/-- Binary space partition covering `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`. -/
inductive FourthSOSTree where
  | leaf (box : FourthBox)
  | empty (box : FourthBox) (yInfeas : List Int)
  | split (axis : SplitAxis) (mid : ℚ) (left right : FourthSOSTree)
  deriving DecidableEq, Repr

/-- Precomputed knot primitives and unpacked `U6` shared across segment batches of a cell. -/
structure FourthCellPre where
  g0 : List Int
  gk0 : List Int
  gk1 : List Int
  gk2 : List Int
  hk0 : List Int
  hk1 : List Int
  hk2 : List Int
  g8_0 : List Int
  g8_1 : List Int
  g8_2 : List Int
  g8_3 : List Int
  g8_4 : List Int
  g8_5 : List Int
  h9_0 : List Int
  h9_1 : List Int
  h9_2 : List Int
  h9_3 : List Int
  h9_4 : List Int
  h9_5 : List Int
  u6Mat : List (List Int)

/-- Unpack the 21-entry upper triangle `u6` into a symmetric `6 × 6` `List (List Int)`. -/
def unpackU6 (u6 : List Int) : List (List Int) :=
  let idx (a b : Nat) : Nat :=
    let lo := min a b
    let hi := max a b
    lo * (11 - lo) / 2 + hi
  (List.range 6).map fun a ↦
    (List.range 6).map fun b ↦ u6.getD (idx a b) (Int.ofNat 0)

def mkFourthCellPre (c : FourthSOSCell) : FourthCellPre :=
  let K := c.knots.length - 1
  let g0 := buildG0Knots c.knots c.k0Idx c.phi0 c.phi0B2 c.phi0B4 K
  let gk0 := buildCubPrimKnots c.knots (c.phik.getD 0 []) (c.phikB2.getD 0 []) K
  let gk1 := buildCubPrimKnots c.knots (c.phik.getD 1 []) (c.phikB2.getD 1 []) K
  let gk2 := buildCubPrimKnots c.knots (c.phik.getD 2 []) (c.phikB2.getD 2 []) K
  let hk0 := buildCubPrimKnots c.knots (c.psik.getD 0 []) (c.psikB2.getD 0 []) K
  let hk1 := buildCubPrimKnots c.knots (c.psik.getD 1 []) (c.psikB2.getD 1 []) K
  let hk2 := buildCubPrimKnots c.knots (c.psik.getD 2 []) (c.psikB2.getD 2 []) K
  let g8_0 := buildCubPrimKnots c.knots (c.phi8.getD 0 []) (c.phi8B2.getD 0 []) K
  let g8_1 := buildCubPrimKnots c.knots (c.phi8.getD 1 []) (c.phi8B2.getD 1 []) K
  let g8_2 := buildCubPrimKnots c.knots (c.phi8.getD 2 []) (c.phi8B2.getD 2 []) K
  let g8_3 := buildCubPrimKnots c.knots (c.phi8.getD 3 []) (c.phi8B2.getD 3 []) K
  let g8_4 := buildCubPrimKnots c.knots (c.phi8.getD 4 []) (c.phi8B2.getD 4 []) K
  let g8_5 := buildCubPrimKnots c.knots (c.phi8.getD 5 []) (c.phi8B2.getD 5 []) K
  let h9_0 := buildH9Knots c.knots (c.phi8.getD 0 []) (c.phi8B2.getD 0 []) g8_0 K
  let h9_1 := buildH9Knots c.knots (c.phi8.getD 1 []) (c.phi8B2.getD 1 []) g8_1 K
  let h9_2 := buildH9Knots c.knots (c.phi8.getD 2 []) (c.phi8B2.getD 2 []) g8_2 K
  let h9_3 := buildH9Knots c.knots (c.phi8.getD 3 []) (c.phi8B2.getD 3 []) g8_3 K
  let h9_4 := buildH9Knots c.knots (c.phi8.getD 4 []) (c.phi8B2.getD 4 []) g8_4 K
  let h9_5 := buildH9Knots c.knots (c.phi8.getD 5 []) (c.phi8B2.getD 5 []) g8_5 K
  ⟨g0, gk0, gk1, gk2, hk0, hk1, hk2,
   g8_0, g8_1, g8_2, g8_3, g8_4, g8_5,
   h9_0, h9_1, h9_2, h9_3, h9_4, h9_5,
   unpackU6 c.u6⟩

/-! ### Section 5: Constant `C6`, direct flat segment/tail assembly, and `4 × 4` Schur complement -/

/-- Constant `6 × 6` lower-right block `C6` of `Q` and `T` (in units of `hMQ`), identical across
every finite segment `m` and both tail rays. -/
def buildC6Flat (c : FourthSOSCell) : List (List Int) :=
  let q0 := c.qj4.getD 0 0; let q1 := c.qj4.getD 1 0; let q2 := c.qj4.getD 2 0
  let q3 := c.qj4.getD 3 0; let q4 := c.qj4.getD 4 0; let q5 := c.qj4.getD 5 0
  let s0 := c.syz4.getD 0 0; let s1 := c.syz4.getD 1 0; let s2 := c.syz4.getD 2 0
  let e0 := c.syz4Extra.getD 0 0; let e1 := c.syz4Extra.getD 1 0; let e2 := c.syz4Extra.getD 2 0
  [[Int.mul 2 q0, s0, s1, 0, 0, e0],
   [s0, Int.mul 2 q1, s2, 0, e1, 0],
   [s1, s2, Int.mul 2 q2, e2, 0, 0],
   [0, 0, e2, Int.mul 2 (Int.sub q3 s0), Int.neg e0, Int.neg e1],
   [0, e1, 0, Int.neg e0, Int.mul 2 (Int.sub q4 s1), Int.neg e2],
   [e0, 0, 0, Int.neg e1, Int.neg e2, Int.mul 2 (Int.sub q5 s2)]]

/-- Build the `12 × 12` block matrix `[[C6, 2^s I_6], [2^s I_6, U6]]`. -/
def buildSchurM12 (C6 U6 : List (List Int)) (schurShift : Nat) : List (List Int) :=
  let sHalf := intPow2 schurShift
  let top := (List.range 6).map fun i ↦
    let ci := C6.getD i []
    let ei := (List.range 6).map fun j ↦ if i == j then sHalf else Int.ofNat 0
    ci ++ ei
  let bot := (List.range 6).map fun i ↦
    let ei := (List.range 6).map fun j ↦ if i == j then sHalf else Int.ofNat 0
    let ui := U6.getD i []
    ei ++ ui
  top ++ bot

/-- Global `4 × 4` upper-left base block of `Q` / `T` for signed coordinate `rD(t) = D · r(t)`. -/
def buildGlobalBaseSym4 (c : FourthSOSCell) (rD : List Int) (sgn : Int) : Sym4 :=
  let D : Int := Int.ofNat c.knotDen
  let D2 : Int := Int.mul D D
  let mq := fourthMQ D
  let rD2 := pMul rD rD
  let rD3 := pMul rD2 rD
  let rD4 := pMul rD2 rD2
  let rD6 := pMul rD4 rD2
  let q00 := pAdd [Int.mul mq (c.c0 - c.b2 + 3 * c.c4 - 15 * c.mr6)]
    (pAdd (pScale ((mq / D) * (c.x1 - sgn * fourthParamScale)) rD)
      (pAdd (pScale ((mq / D2) * (c.b2 + 3 * c.lst1)) rD2)
        (pAdd (pScale ((mq / (D2 * D)) * (c.k3P - c.k3M + c.xj2Id)) rD3)
          (pAdd (pScale ((mq / (D2 * D2)) * (-c.c4 - c.lst1)) rD4)
                (pScale (3 * c.mr6) rD6)))))
  ⟨q00,
   pAdd (pScale ((mq / (2 * D2)) * (9 * c.lst1 + 2 * c.ru2 + c.ru3)) rD2)
        (pScale ((mq / (2 * D)) * c.xj1) rD),
   pAdd (pScale ((mq / (2 * D2)) * (9 * c.lst1 + c.ru2)) rD2)
        (pScale (-3 * (mq / D) * c.xj2Id) rD),
   pAdd (pScale ((mq / (2 * D2)) * (3 * c.lst1)) rD2)
        (pScale ((mq / (2 * D)) * c.xj3) rD),
   [Int.mul mq (c.mj.getD 0 0)],
   [Int.mul mq (c.mj.getD 1 0)],
   [Int.mul mq (c.mj.getD 3 0)],
   [Int.mul mq (c.mj.getD 2 0)],
   [Int.mul mq (c.mj.getD 4 0)],
   [Int.mul mq (c.mj.getD 5 0)]⟩

/-- Directly assemble `(A_m, Q0_m, B_raw_m)` on finite segment `m`
(zero `Vector`, zero `pDivExact`). -/
def assembleSegFlat (c : FourthSOSCell) (pre : FourthCellPre) (m : ℕ) : Sym4 × Sym4 × BRaw4 :=
  let D : Int := Int.ofNat c.knotDen
  let D2 : Int := Int.mul D D
  let mq := fourthMQ D
  let hMQ := mq / 2
  let um := c.knots.getD m 0
  let dm := Int.sub (c.knots.getD (m + 1) 0) um
  let sgn : Int := if m < c.k0Idx then -1 else 1
  let rD : List Int := [um, dm]
  let p00 := c.phi0.getD m 0; let p01 := c.phi0.getD (m + 1) 0
  let b02 := c.phi0B2.getD m 0; let b03 := c.phi0B3.getD m 0; let b04 := c.phi0B4.getD m 0
  let phi0W := pBubbleW p00 p01 b02 b03 b04
  let g0W := g0PolyW (pre.g0.getD m 0) dm p00 p01 b02 b03 b04
  let mkPh (idx : Nat) :=
    let v := c.phik.getD idx []; let b2 := c.phikB2.getD idx []; let b3 := c.phikB3.getD idx []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let mkGk (idx : Nat) (gki : List Int) :=
    let v := c.phik.getD idx []; let b2 := c.phikB2.getD idx []; let b3 := c.phikB3.getD idx []
    cubPrimW (gki.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0)
  let mkPs (idx : Nat) :=
    let v := c.psik.getD idx []; let b2 := c.psikB2.getD idx []; let b3 := c.psikB3.getD idx []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0) 0
  let mkHk (idx : Nat) (hki : List Int) :=
    let v := c.psik.getD idx []; let b2 := c.psikB2.getD idx []; let b3 := c.psikB3.getD idx []
    cubPrimW (hki.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) (b3.getD m 0)
  let mkP8 (q : Nat) :=
    let v := c.phi8.getD q []; let b2 := c.phi8B2.getD q []
    pBubbleW (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0 0
  let mkG8 (q : Nat) (g8q : List Int) :=
    let v := c.phi8.getD q []; let b2 := c.phi8B2.getD q []
    cubPrimW (g8q.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0) 0
  let mkH9 (q : Nat) (h9q g8q : List Int) :=
    let v := c.phi8.getD q []; let b2 := c.phi8B2.getD q []
    h9PolyW (h9q.getD m 0) (g8q.getD m 0) dm (v.getD m 0) (v.getD (m + 1) 0) (b2.getD m 0)
  let pk0 := mkPh 0; let pk1 := mkPh 1; let pk2 := mkPh 2
  let gkw0 := mkGk 0 pre.gk0; let gkw1 := mkGk 1 pre.gk1; let gkw2 := mkGk 2 pre.gk2
  let psk0 := mkPs 0; let psk1 := mkPs 1; let psk2 := mkPs 2
  let hkw0 := mkHk 0 pre.hk0; let hkw1 := mkHk 1 pre.hk1; let hkw2 := mkHk 2 pre.hk2
  let p80 := mkP8 0; let p81 := mkP8 1; let p82 := mkP8 2
  let p83 := mkP8 3; let p84 := mkP8 4; let p85 := mkP8 5
  let g8w0 := mkG8 0 pre.g8_0; let g8w1 := mkG8 1 pre.g8_1; let g8w2 := mkG8 2 pre.g8_2
  let g8w3 := mkG8 3 pre.g8_3; let g8w4 := mkG8 4 pre.g8_4; let g8w5 := mkG8 5 pre.g8_5
  let h9w0 := mkH9 0 pre.h9_0 pre.g8_0; let h9w1 := mkH9 1 pre.h9_1 pre.g8_1
  let h9w2 := mkH9 2 pre.h9_2 pre.g8_2; let h9w3 := mkH9 3 pre.h9_3 pre.g8_3
  let h9w4 := mkH9 4 pre.h9_4 pre.g8_4; let h9w5 := mkH9 5 pre.h9_5 pre.g8_5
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
  let A : Sym4 :=
    ⟨pScale mq t0Wm,
     pSub (pScale hMQ (pSub lBOn0 psk0)) (pScale scGk gkw0),
     pSub (pScale hMQ (pSub lBOn1 psk1)) (pScale scGk gkw1),
     pSub (pScale hMQ (pSub lBOn2 psk2)) (pScale scGk gkw2),
     pAdd [Int.mul mq (c.mw.getD 0 0)] (pAdd (pScale (2 * scH9) h9w0) (pScale mq xiw1W)),
     pAdd [Int.mul mq (c.mw.getD 1 0)] (pScale scH9 h9w3),
     pAdd [Int.mul mq (c.mw.getD 3 0)] (pScale scH9 h9w4),
     pAdd [Int.mul mq (c.mw.getD 2 0)] (pScale (2 * scH9) h9w1),
     pAdd [Int.mul mq (c.mw.getD 4 0)] (pScale scH9 h9w5),
     pAdd [Int.mul mq (c.mw.getD 5 0)] (pScale (2 * scH9) h9w2)⟩
  let A := sym4AddLinProd A 0 2 1 0 0 2 1 0 xiw2W hMQ
  let A := sym4AddLinProd A 0 3 3 1 0 3 3 1 xiw0W hMQ
  let Q0 := buildGlobalBaseSym4 c rD sgn
  let Q0 := sym4AddUpper Q0 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rD g0W)) (pScale (4 * mq) phi0W))
  let Q0 := sym4AddLinProd Q0 1 0 0 0 0 3 3 1 phi0W (-4 * hMQ)
  let addBrk (Q : Sym4) (kIdx : Nat) (pk gkw hkw : List Int) : Sym4 :=
    let brk := pAdd (pSub (pScale (mq / (6 * D2)) (pMul rD gkw)) (pScale (2 * mq) pk))
                    (pScale (Int.ofNat (kIdx + 1) * (mq / (12 * D))) hkw)
    let Q := sym4AddUpper Q 0 (kIdx + 1) brk
    match kIdx with
    | 0 => sym4AddLinProd Q 0 3 3 1 0 1 0 0 pk (-4 * hMQ)
    | 1 => sym4AddLinProd Q 0 3 3 1 0 0 1 0 pk (-4 * hMQ)
    | _ => sym4AddLinProd Q 0 3 3 1 0 0 0 1 pk (-4 * hMQ)
  let Q0 := addBrk (addBrk (addBrk Q0 0 pk0 gkw0 hkw0) 1 pk1 gkw1 hkw1) 2 pk2 gkw2 hkw2
  let B := brawAdd zeroBRaw4 1 0 [Int.sub c.lj13P c.lj13M]
  let addQuad (QB : Sym4 × BRaw4) (q ai bi : Nat) (eig : Int)
      (p8 g8w h9w : List Int) : Sym4 × BRaw4 :=
    match QB with
    | (Q, B) =>
      let q0cm := (c.q0cW.getD q []).getD m []
      let p89 := pSub (pSub (pScale (mq / (3 * D2)) (pMul rD g8w)) (pScale (4 * mq) p8))
                      (pScale (eig * scH9) h9w)
      let p89Half := pSub (pSub (pScale (mq / (6 * D2)) (pMul rD g8w)) (pScale (2 * mq) p8))
                          (pScale ((eig / 2) * scH9) h9w)
      let Q := sym4AddSym Q (ai + 1) (bi + 1) (pScale (-mq) q0cm) (pScale (-hMQ) q0cm)
      let Q := sym4AddSym Q (ai + 1) (bi + 1) p89 p89Half
      let B := brawAdd B 0 q q0cm
      let B := brawAdd B 1 q (pScale (-12) p8)
      let B := brawAdd B 2 q (pScale (-12) p8)
      let B := brawAdd B 3 q (pScale (-4) p8)
      (Q, B)
  let (Q0, B) := addQuad (Q0, B) 0 0 0 4 p80 g8w0 h9w0
  let (Q0, B) := addQuad (Q0, B) 1 1 1 8 p81 g8w1 h9w1
  let (Q0, B) := addQuad (Q0, B) 2 2 2 12 p82 g8w2 h9w2
  let (Q0, B) := addQuad (Q0, B) 3 0 1 6 p83 g8w3 h9w3
  let (Q0, B) := addQuad (Q0, B) 4 0 2 8 p84 g8w4 h9w4
  let (Q0, B) := addQuad (Q0, B) 5 1 2 10 p85 g8w5 h9w5
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 1 0 0 xiw1W
    (-4 * ((mq / fourthOmScale) / 2) * c.omegaOp)
  let Q0 := sym4AddLinProd Q0 1 2 1 0 1 1 0 0 xiw2W (-8 * hMQ)
  let Q0 := sym4AddLinProd Q0 1 3 3 1 1 2 1 0 xiw0W (-12 * hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 3 3 1 t0Wm (-4 * hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 2 1 0
    (pLinW (c.a1.getD m 0) (c.a1.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 3 3 1 1 3 3 1
    (pLinW (c.b1.getD m 0) (c.b1.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 3 3 1 1 2 1 0
    (pLinW (c.a2a.getD m 0) (c.a2a.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 1 0 0
    (pLinW (c.b2a.getD m 0) (c.b2a.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 2 1 0 1 1 0 0
    (pLinW (c.a2b.getD m 0) (c.a2b.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 3 3 1
    (pLinW (c.b2b.getD m 0) (c.b2b.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 3 3 1
    (pLinW (c.a3.getD m 0) (c.a3.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 0 0 0 1 1 0 0
    (pLinW (c.b3.getD m 0) (c.b3.getD (m + 1) 0)) (-hMQ)
  let addSt (QB : Sym4 × BRaw4) (kIdx : Nat) (t1 t2 t3 u1 u2 u3 : Int) : Sym4 × BRaw4 :=
    match QB with
    | (Q, B) =>
      let stkm := c.stk.getD kIdx []
      let Q := sym4AddLinProd Q 1 0 0 0 1 t1 t2 t3
        (pLinW (stkm.getD m 0) (stkm.getD (m + 1) 0)) (-hMQ)
      let sk := c.stjSq.getD kIdx []
      let addBSq (QB2 : Sym4 × BRaw4) (bSq : Nat) : Sym4 × BRaw4 :=
        match QB2 with
        | (Q2, B2) =>
          let stArr := sk.getD bSq []
          let pSt := pLinW (stArr.getD m 0) (stArr.getD (m + 1) 0)
          let Q2 := sym4AddUpper Q2 (bSq + 1) (bSq + 1) (pScale (-mq) pSt)
          let B2 := brawAdd B2 1 bSq (pScale (-u1) pSt)
          let B2 := brawAdd B2 2 bSq (pScale (-u2) pSt)
          let B2 := brawAdd B2 3 bSq (pScale (-u3) pSt)
          (Q2, B2)
      addBSq (addBSq (addBSq (Q, B) 0) 1) 2
  let (Q0, B) := addSt (Q0, B) 0 3 3 1 3 3 1
  let (Q0, B) := addSt (Q0, B) 1 2 1 0 2 1 0
  let (Q0, B) := addSt (Q0, B) 2 1 0 0 1 0 0
  let sij0 := c.stij.getD 0 []; let sij1 := c.stij.getD 1 []; let sij2 := c.stij.getD 2 []
  let Q0 := sym4AddLinProd Q0 1 3 3 1 1 2 1 0
    (pLinW (sij0.getD m 0) (sij0.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 3 3 1 1 1 0 0
    (pLinW (sij1.getD m 0) (sij1.getD (m + 1) 0)) (-hMQ)
  let Q0 := sym4AddLinProd Q0 1 2 1 0 1 1 0 0
    (pLinW (sij2.getD m 0) (sij2.getD (m + 1) 0)) (-hMQ)
  let B := if c.syz3W.isEmpty then B else
    let f (B : BRaw4) (idx r1 a1 r2 a2 : Nat) :=
      let pm := (c.syz3W.getD idx []).getD m []
      if pm.isEmpty then B else brawAdd (brawAdd B r1 a1 pm) r2 a2 (pNeg pm)
    f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
      4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3
  (A, Q0, B)

/-- Directly assemble `(T0, B_tail)` on left (`isRight = false`) or right (`isRight = true`) ray. -/
def assembleTailFlat (c : FourthSOSCell) (g0End : Int) (isRight : Bool) : Sym4 × BRaw4 :=
  let D : Int := Int.ofNat c.knotDen
  let D2 : Int := Int.mul D D
  let mq := fourthMQ D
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
  let T0 := buildGlobalBaseSym4 c rDY sgn
  let B := brawAdd zeroBRaw4 1 0 [Int.sub c.lj13P c.lj13M]
  let addQTail (TB : Sym4 × BRaw4) (q ai bi : Nat) : Sym4 × BRaw4 :=
    match TB with
    | (T, B) =>
      let qy := qTails.getD q []
      let T := sym4AddSym T (ai + 1) (bi + 1) (pScale (-mq) qy) (pScale (-hMQ) qy)
      let B := brawAdd B 0 q qy
      (T, B)
  let (T0, B) := addQTail (T0, B) 0 0 0
  let (T0, B) := addQTail (T0, B) 1 1 1
  let (T0, B) := addQTail (T0, B) 2 2 2
  let (T0, B) := addQTail (T0, B) 3 0 1
  let (T0, B) := addQTail (T0, B) 4 0 2
  let (T0, B) := addQTail (T0, B) 5 1 2
  let phi0End := c.phi0.getD kEnd 0
  let g0TailY : List Int := [g0End, 240 * D * sgn * phi0End]
  let T0 := sym4AddUpper T0 0 0
    (pSub (pScale (mq / (15 * D2)) (pMul rDY g0TailY)) [4 * mq * phi0End])
  let T0 := sym4AddLinProd T0 1 0 0 0 0 3 3 1 [phi0End] (-4 * hMQ)
  let x2SubSq := pSub rDY2 [Int.mul uEnd uEnd]
  let tk0 := c.tailTk0.getD sSide []
  let tk2 := c.tailTk2.getD sSide []
  let tij := c.tailTij.getD sSide []
  let tjSq := c.tailTjSq.getD sSide []
  let addTailSt (TB : Sym4 × BRaw4) (kIdx : Nat) (t1 t2 t3 u1 u2 u3 : Int) : Sym4 × BRaw4 :=
    match TB with
    | (T, B) =>
      let T := sym4AddLinProd T 1 0 0 0 1 t1 t2 t3 [tk0.getD kIdx 0] (-hMQ)
      let T := sym4AddLinProd T 1 0 0 0 1 t1 t2 t3
        (pScale (tk2.getD kIdx 0) x2SubSq) (-(mq / (2 * D2)))
      let tk := tjSq.getD kIdx []
      let addBSq (TB2 : Sym4 × BRaw4) (bSq : Nat) : Sym4 × BRaw4 :=
        match TB2 with
        | (T2, B2) =>
          let stVal := tk.getD bSq 0
          if intIsZero stVal then (T2, B2)
          else
            let T2 := sym4AddUpper T2 (bSq + 1) (bSq + 1) [Int.mul (-mq) stVal]
            let B2 := brawAdd B2 1 bSq [Int.mul (-u1) stVal]
            let B2 := brawAdd B2 2 bSq [Int.mul (-u2) stVal]
            let B2 := brawAdd B2 3 bSq [Int.mul (-u3) stVal]
            (T2, B2)
      addBSq (addBSq (addBSq (T, B) 0) 1) 2
  let (T0, B) := addTailSt (T0, B) 0 3 3 1 3 3 1
  let (T0, B) := addTailSt (T0, B) 1 2 1 0 2 1 0
  let (T0, B) := addTailSt (T0, B) 2 1 0 0 1 0 0
  let T0 := sym4AddLinProd T0 1 3 3 1 1 2 1 0 [tij.getD 0 0] (-hMQ)
  let T0 := sym4AddLinProd T0 1 3 3 1 1 1 0 0 [tij.getD 1 0] (-hMQ)
  let T0 := sym4AddLinProd T0 1 2 1 0 1 1 0 0 [tij.getD 2 0] (-hMQ)
  let s3t := if isRight then c.syz3TailR else c.syz3TailL
  let B := if s3t.isEmpty then B else
    let f (B : BRaw4) (idx r1 a1 r2 a2 : Nat) :=
      let pt := s3t.getD idx []
      if pt.isEmpty then B else brawAdd (brawAdd B r1 a1 pt) r2 a2 (pNeg pt)
    f (f (f (f (f (f (f (f B 0 2 0 1 3) 1 3 0 1 4) 2 1 1 2 3) 3 3 1 2 5)
      4 1 2 3 4) 5 2 2 3 5) 6 1 5 2 4) 7 1 5 3 3
  (T0, B)

/-! ### Section 6: Flat `4 × 4` Schur complement & pure-GMP `CInt` Sylvester–Bernstein checkers -/

def row6Comb (r : Row6) (u : List Int) : List Int :=
  match r, u with
  | ⟨p0, p1, p2, p3, p4, p5⟩, [u0, u1, u2, u3, u4, u5] =>
    let f (acc p : List Int) (c : Int) :=
      if intIsZero c || p.isEmpty then acc else pAdd acc (pScale c p)
    f (f (f (f (f (f [] p0 u0) p1 u1) p2 u2) p3 u3) p4 u4) p5 u5
  | _, _ => []

def row6MulU6 (r : Row6) (U6 : List (List Int)) : Row6 :=
  match U6 with
  | [c0, c1, c2, c3, c4, c5] =>
    ⟨row6Comb r c0, row6Comb r c1, row6Comb r c2, row6Comb r c3, row6Comb r c4, row6Comb r c5⟩
  | _ => zeroRow6

def row6Dot (w b : Row6) : List Int :=
  match w, b with
  | ⟨w0, w1, w2, w3, w4, w5⟩, ⟨b0, b1, b2, b3, b4, b5⟩ =>
    let f (acc x y : List Int) := if x.isEmpty || y.isEmpty then acc else pAdd acc (pMul x y)
    f (f (f (f (f (f [] w0 b0) w1 b1) w2 b2) w3 b3) w4 b4) w5 b5

/-- Compute `S = 2^(2s) Q0 - hMQ · B U6 Bᵀ` directly on flat `(Q0, B)` with zero `pDivExact`. -/
def schurSym4 (Q0 : Sym4) (B : BRaw4) (U6 : List (List Int)) (hMQ sDen : Int) : Sym4 :=
  match Q0, B with
  | ⟨q00, q01, q02, q03, q11, q12, q13, q22, q23, q33⟩, ⟨b0, b1, b2, b3⟩ =>
    match row6MulU6 b0 U6, row6MulU6 b1 U6, row6MulU6 b2 U6, row6MulU6 b3 U6 with
    | w0, w1, w2, w3 =>
      let mk (q d : List Int) := pSub (pScale sDen q) (pScale hMQ d)
      ⟨mk q00 (row6Dot w0 b0), mk q01 (row6Dot w0 b1), mk q02 (row6Dot w0 b2),
       mk q03 (row6Dot w0 b3), mk q11 (row6Dot w1 b1), mk q12 (row6Dot w1 b2),
       mk q13 (row6Dot w1 b3), mk q22 (row6Dot w2 b2), mk q23 (row6Dot w2 b3),
       mk q33 (row6Dot w3 b3)⟩

/-- Verify strict positive definiteness of `M : Sym4` on `w ∈ [0, 1]` via `cpCheck4x4Seg`. -/
def checkSym4Seg (M : Sym4) (c1 c2 c3 c4 : List (List Nat)) (depth : Nat := 10) : Bool :=
  match M with
  | ⟨a00, a01, a02, a03, a11, a12, a13, a22, a23, a33⟩ =>
    cpCheck4x4Seg a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 c1 c2 c3 c4 depth

/-- Verify strict positive definiteness of `M : Sym4` on `y ∈ [0, ∞)` via `cpCheck4x4Ray`. -/
def checkSym4Ray (M : Sym4) (depth : Nat := 14) : Bool :=
  match M with
  | ⟨a00, a01, a02, a03, a11, a12, a13, a22, a23, a33⟩ =>
    cpCheck4x4Ray a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 depth

/-! ### Section 7: Unified 11-inequality polytope and Farkas LP checker (standard & Wiener) -/

def polyMatRow (r : ℕ) : ℚ × ℚ × ℚ :=
  match r with
  | 0 => (-1, 0, 0)
  | 1 => (1, 0, 0)
  | 2 => (0, -1, 0)
  | 3 => (0, 1, 0)
  | 4 => (0, 0, -1)
  | 5 => (0, 0, 1)
  | 6 => (-10, 0, 1)
  | 7 => (-3, -4, 3)
  | 8 => (1, 2, -1)
  | 9 => (-9 / 4, -3 / 2, -3 / 4)
  | _ => (9 / 4, 3 / 2, 3 / 4)

def checkFarkasDualGe (bVec : List ℚ) (y : List Int) (c1 c2 c3 : ℚ) : Bool × ℚ :=
  let F : ℚ := (fourthFarkasScale : ℚ)
  let okLen := decide (y.length == 11) && y.all intNonneg
  let lhs1 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).1 * ((y.getD r 0 : ℚ) / F)) 0
  let lhs2 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).2.1 * ((y.getD r 0 : ℚ) / F)) 0
  let lhs3 : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + (polyMatRow r).2.2 * ((y.getD r 0 : ℚ) / F)) 0
  let ub : ℚ := (List.range 11).foldl
    (fun acc r ↦ acc + bVec.getD r 0 * ((y.getD r 0 : ℚ) / F)) 0
  (okLen && decide (c1 ≤ lhs1) && decide (c2 ≤ lhs2) && decide (c3 ≤ lhs3), ub)

def symM6Bound (sTop y1 sM sBt sCt sMh sBh : ℚ) : ℚ :=
  15 * sTop + 10 * y1
    + 34560 * sM ^ 2 * sBt + 69120 * sM * sBt ^ 2 + 259200 * sM * sBt * sCt
    + 115200 * sM * sCt ^ 2 + 725760 * sBt ^ 2 * sCt + 1209600 * sBt * sCt ^ 2
    + 768000 * sCt ^ 3 + 5760 * (sM * sBh) ^ 2 + 233280 * (sBt * sMh) ^ 2
    + 345600 * (sBt * sMh) * (sCt * sBh) + 116640 * (sBt * sBh) ^ 2
    + 34560 * (sBt * sBh) * (sCt * sMh) + 259200 * (sCt * sBh) ^ 2
    + 46080 * (sCt * sMh) * (sM * sMh) + 230400 * (sCt * sMh) ^ 2

def checkSymM6Ok (sTop y1 z1 sM sB m6Ub : ℚ) (opt : Option (ℚ × ℚ × ℚ × ℚ)) : Bool :=
  match opt with
  | none => false
  | some (sBt, sCt, sMh, sBh) =>
    decide (0 ≤ sBt) && decide (y1 / 216 ≤ sBt * sBt) &&
    decide (0 ≤ sCt) && decide (z1 / 320 ≤ sCt * sCt) &&
    decide (0 ≤ sMh) && decide (sM ≤ sMh * sMh) &&
    decide (0 ≤ sBh) && decide (sB ≤ sBh * sBh) &&
    decide (symM6Bound sTop y1 sM sBt sCt sMh sBh ≤ m6Ub)

def mcAffine (u0 u1 v0 v1 : ℚ) : ℚ × ℚ × ℚ :=
  (-(u1 * v0 + u0 * v1) / 2, (v0 + v1) / 2, (u0 + u1) / 2)

def aff3Add (a b : ℚ × ℚ × ℚ × ℚ) : ℚ × ℚ × ℚ × ℚ :=
  (a.1 + b.1, a.2.1 + b.2.1, a.2.2.1 + b.2.2.1, a.2.2.2 + b.2.2.2)

def aff3Scale (s : ℚ) (a : ℚ × ℚ × ℚ × ℚ) : ℚ × ℚ × ℚ × ℚ :=
  (s * a.1, s * a.2.1, s * a.2.2.1, s * a.2.2.2)

def mcAffineLin (uLo uHi vLo vHi : ℚ) (uLin vLin : ℚ × ℚ × ℚ) : ℚ × ℚ × ℚ × ℚ :=
  let (c0, cu, cv) := mcAffine uLo uHi vLo vHi
  (c0, cu * uLin.1 + cv * vLin.1, cu * uLin.2.1 + cv * vLin.2.1, cu * uLin.2.2 + cv * vLin.2.2)

def aff3EvalQ (a : ℚ × ℚ × ℚ × ℚ) (x y z : ℚ) : ℚ :=
  a.1 + a.2.1 * x + a.2.2.1 * y + a.2.2.2 * z

def amgmAff (rho : ℚ) (a b : ℚ × ℚ × ℚ × ℚ) : ℚ × ℚ × ℚ × ℚ :=
  aff3Add (aff3Scale (rho / 2) a) (aff3Scale (1 / (2 * rho)) b)

def j24PolyAff (x0 x1 y0 y1 z0 z1 : ℚ) : ℚ × ℚ × ℚ × ℚ :=
  let m0 := x0 / 32; let m1 := x1 / 32
  let b0 := max 0 ((x0 + 2 * y0 - z1) / 144)
  let b1 := min 1 ((x1 + 2 * y1 - z0) / 144)
  let bt0 := y0 / 216; let bt1 := y1 / 216
  let ct0 := z0 / 320; let ct1 := z1 / 320
  let mL : ℚ × ℚ × ℚ := (1 / 32, 0, 0)
  let bL : ℚ × ℚ × ℚ := (1 / 144, 1 / 72, -1 / 144)
  let btL : ℚ × ℚ × ℚ := (0, 1 / 216, 0)
  let ctL : ℚ × ℚ × ℚ := (0, 0, 1 / 320)
  let t0 := aff3Scale 8 (mcAffineLin m0 m1 m0 m1 mL mL)
  let t1 := aff3Scale 2 (mcAffineLin m0 m1 b0 b1 mL bL)
  let t2 := aff3Scale 2 (mcAffineLin m0 m1 bt0 bt1 mL btL)
  let t3 := aff3Scale 22400 (mcAffineLin m0 m1 ct0 ct1 mL ctL)
  let t4 := aff3Scale 4 (mcAffineLin b0 b1 b0 b1 bL bL)
  let t5 := aff3Scale 16 (mcAffineLin b0 b1 bt0 bt1 bL btL)
  let t6 := aff3Scale 4 (mcAffineLin b0 b1 ct0 ct1 bL ctL)
  let t7 := aff3Scale 650 (mcAffineLin bt0 bt1 bt0 bt1 btL btL)
  let t8 := aff3Scale 8 (mcAffineLin bt0 bt1 ct0 ct1 btL ctL)
  let t9 := aff3Scale 180 (mcAffineLin ct0 ct1 ct0 ct1 ctL ctL)
  aff3Add t0 (aff3Add t1 (aff3Add t2 (aff3Add t3 (aff3Add t4
    (aff3Add t5 (aff3Add t6 (aff3Add t7 (aff3Add t8 t9))))))))

def j24ClassicAff (y0 y1 : ℚ) : ℚ × ℚ × ℚ × ℚ :=
  let a2Sec := secant1D y0 y1 (y0 * y0) (y1 * y1)
  ((639 / 1296 : ℚ) * a2Sec.1, 0, (639 / 1296 : ℚ) * a2Sec.2, 0)

def j24AffWiener (x0 x1 y0 y1 z0 z1 : ℚ) : ℚ × ℚ × ℚ × ℚ :=
  let xm := (x0 + x1) / 2; let ym := (y0 + y1) / 2; let zm := (z0 + z1) / 2
  let jPoly := j24PolyAff x0 x1 y0 y1 z0 z1
  let jClas := j24ClassicAff y0 y1
  if decide (aff3EvalQ jPoly xm ym zm < aff3EvalQ jClas xm ym zm) then jPoly else jClas

def fourthBoxBVec (b : FourthBox) : List ℚ :=
  [-b.a1Lo, b.a1Hi, -b.a2Lo, b.a2Hi, -b.a3Lo, b.a3Hi, 0, 0, 144, -b.sLo, b.sHi]

def farkasOkBox (c : FourthSOSCell) : Bool :=
  let bVec := fourthBoxBVec (fourthCellBox c)
  decide (c.tightLo.length == 3) && decide (c.tightHi.length == 3) &&
  decide (c.boxDualsLo.length == 3) && decide (c.boxDualsHi.length == 3) &&
  (List.range 3).all fun coord ↦
    let tlo := c.tightLo.getD coord 0
    let thi := c.tightHi.getD coord 0
    let e1 : ℚ := if coord == 0 then 1 else 0
    let e2 : ℚ := if coord == 1 then 1 else 0
    let e3 : ℚ := if coord == 2 then 1 else 0
    let (okHi, ubHi) := checkFarkasDualGe bVec (c.boxDualsHi.getD coord []) e1 e2 e3
    let okLo : Bool :=
      if tlo == 0 then true
      else
        let (okL, ubNegL) := checkFarkasDualGe bVec (c.boxDualsLo.getD coord []) (-e1) (-e2) (-e3)
        okL && decide (tlo ≤ -ubNegL)
    decide (0 ≤ tlo) && decide (tlo ≤ thi) && okLo && okHi && decide (ubHi ≤ thi)

def farkasOkWits (c : FourthSOSCell) : Bool :=
  let x0 := c.tightLo.getD 0 0; let z0 := c.tightLo.getD 2 0
  let x1 := c.tightHi.getD 0 0; let y1 := c.tightHi.getD 1 0; let z1 := c.tightHi.getD 2 0
  let mLo := x0 / 32; let mHi := x1 / 32
  let omQ : ℚ := (c.omegaOp : ℚ) / (fourthOmScale : ℚ)
  let sTop : ℚ := min c.sHi ((9 / 4 : ℚ) * x1 + (3 / 2 : ℚ) * y1 + (3 / 4 : ℚ) * z1)
  let n3Max : ℚ := 18 * x1
  let n2Max : ℚ := min 576 (max 0 (4 * x1 + 8 * y1 - 4 * z0))
  let m6Formula : ℚ := min 4464660
    (15 * sTop + 10 * y1
      + (140 / 9 : ℚ) * n3Max * c.sn3Ub + (165 / 2 : ℚ) * n3Max * c.sn2Ub
      + (1395 / 8 : ℚ) * c.sn3Ub * n2Max + (795 / 16 : ℚ) * n2Max * c.sn2Ub)
  decide (0 ≤ c.smLoUb) && decide (mLo ≤ c.smLoUb * c.smLoUb) &&
  decide (0 ≤ c.smHiUb) && decide (mHi ≤ c.smHiUb * c.smHiUb) &&
  decide (0 ≤ c.qm) && decide (0 < c.qK3) &&
  decide (0 ≤ c.sn3Ub) && decide (n3Max ≤ c.sn3Ub * c.sn3Ub) &&
  decide (0 ≤ c.sn2Ub) && decide (n2Max ≤ c.sn2Ub * c.sn2Ub) &&
  (decide (m6Formula ≤ c.m6Ub) ||
    checkSymM6Ok sTop y1 z1 c.smHiUb (c.sn2Ub / 24) c.m6Ub c.symM6) &&
  decide (0 < c.rho12) && decide (0 < c.rho13) && decide (0 < c.rho23) &&
  intNonneg c.omegaOp && decide (mHi ≤ omQ * omQ)

def branchCoeffs (c : FourthSOSCell) (trLo trHi : ℚ × ℚ)
    (j14 j24 j34 j12 j13 j23 : ℚ × ℚ × ℚ × ℚ) : ℚ × ℚ × ℚ × ℚ :=
  let S : ℚ := (fourthParamScale : ℚ)
  let kap3Tan : ℚ × ℚ := (c.qK3 / 2, 1 / (2 * c.qK3))
  let pC0 := (c.c0 : ℚ) / S; let pMr6 := (c.mr6 : ℚ) / S; let pC4 := (c.c4 : ℚ) / S
  let pK3 := ((c.k3P + c.k3M : Int) : ℚ) / S
  let q0 := (c.qj4.getD 0 0 : ℚ) / S; let q1 := (c.qj4.getD 1 0 : ℚ) / S
  let q2 := (c.qj4.getD 2 0 : ℚ) / S; let q3 := (c.qj4.getD 3 0 : ℚ) / S
  let q4 := (c.qj4.getD 4 0 : ℚ) / S; let q5 := (c.qj4.getD 5 0 : ℚ) / S
  let pLjP := (c.lj13P : ℚ) / S; let pLjM := (c.lj13M : ℚ) / S
  let pRu2 := (c.ru2 : ℚ) / S; let pRu3 := (c.ru3 : ℚ) / S
  let mj0 := (c.mj.getD 0 0 : ℚ) / S; let mj2 := (c.mj.getD 2 0 : ℚ) / S
  let mj5 := (c.mj.getD 5 0 : ℚ) / S
  let mw0 := (c.mw.getD 0 0 : ℚ) / S; let mw2 := (c.mw.getD 2 0 : ℚ) / S
  let mw5 := (c.mw.getD 5 0 : ℚ) / S
  let qAff := aff3Add (aff3Scale q0 j14) (aff3Add (aff3Scale q1 j24)
    (aff3Add (aff3Scale q2 j34) (aff3Add (aff3Scale q3 j12)
      (aff3Add (aff3Scale q4 j13) (aff3Scale q5 j23)))))
  let cst : ℚ := pC0 + pMr6 * c.m6Ub + pK3 * kap3Tan.1 + qAff.1
    + 8 * pLjP * trHi.1 - 8 * pLjM * trLo.1
  let c1 : ℚ := -(9 / 4 : ℚ) * pC4 + qAff.2.1 + 8 * pLjP * trHi.2 - 8 * pLjM * trLo.2
    + (1 / 2 : ℚ) * pRu2 + (1 / 4 : ℚ) * pRu3 + (1 / 16 : ℚ) * mj0 + (1 / 8 : ℚ) * mw0
  let c2 : ℚ := -(3 / 2 : ℚ) * pC4 + pK3 * kap3Tan.2 + qAff.2.2.1
    + (1 / 6 : ℚ) * pRu2 + (1 / 36 : ℚ) * mj2 + (1 / 9 : ℚ) * mw2
  let c3 : ℚ := -(3 / 4 : ℚ) * pC4 + qAff.2.2.2 + (1 / 16 : ℚ) * mj5 + (3 / 8 : ℚ) * mw5
  (cst, c1, c2, c3)

def checkBranchAff (bVec : List ℚ) (br : ℚ × ℚ × ℚ × ℚ) (eta : List Int) : Bool :=
  let (okD, ubD) := checkFarkasDualGe bVec eta br.2.1 br.2.2.1 br.2.2.2
  okD && decide (br.1 + ubD < fourthBoundRat)

/-- Unified Farkas LP checker handling both classic 1D-secant/AM-GM (`useWienerFarkas = false`)
and Wiener `WickJ4c` + midpoint selector (`useWienerFarkas = true`). -/
def checkCellFarkasOK (c : FourthSOSCell) : Bool :=
  let bVec := fourthBoxBVec (fourthCellBox c)
  let x0 := c.tightLo.getD 0 0; let y0 := c.tightLo.getD 1 0; let z0 := c.tightLo.getD 2 0
  let x1 := c.tightHi.getD 0 0; let y1 := c.tightHi.getD 1 0; let z1 := c.tightHi.getD 2 0
  let xm := (x0 + x1) / 2; let ym := (y0 + y1) / 2; let zm := (z0 + z1) / 2
  let mLo := x0 / 32; let mHi := x1 / 32; let mMid := (mLo + mHi) / 2
  let m2Sec := secant1D x0 x1 (mLo * mLo) (mHi * mHi)
  let m15Sec := secant1D x0 x1 (mLo * c.smLoUb) (mHi * c.smHiUb)
  let m25Sec := secant1D x0 x1 (mLo * mLo * c.smLoUb) (mHi * mHi * c.smHiUb)
  let a3SqSec := secant1D z0 z1 (z0 * z0) (z1 * z1)
  let tr0Lo : ℚ × ℚ := (-(mMid * mMid), (2 * mMid) / 32)
  let tr1Lo : ℚ × ℚ := (-(1 / 2 : ℚ) * c.qm ^ 3, ((3 / 2 : ℚ) * c.qm) / 32)
  let j14_0 : ℚ × ℚ × ℚ × ℚ := (12 * m2Sec.1 + 48 * m25Sec.1, 12 * m2Sec.2 + 48 * m25Sec.2, 0, 0)
  let j14_1 : ℚ × ℚ × ℚ × ℚ := (60 * m2Sec.1, 60 * m2Sec.2, 0, 0)
  let j34Aff : ℚ × ℚ × ℚ × ℚ := ((35169 / 256 : ℚ) * a3SqSec.1, 0, 0, (35169 / 256 : ℚ) * a3SqSec.2)
  let j24Aff :=
    if c.useWienerFarkas then j24AffWiener x0 x1 y0 y1 z0 z1 else j24ClassicAff y0 y1
  let j12Wi := aff3Scale (53 / 576 : ℚ) (mcAffineLin x0 x1 y0 y1 (1, 0, 0) (0, 1, 0))
  let j13Wi := aff3Scale (115 / 256 : ℚ) (mcAffineLin x0 x1 z0 z1 (1, 0, 0) (0, 0, 1))
  let j23Wi := aff3Scale (3239 / 576 : ℚ) (mcAffineLin y0 y1 z0 z1 (0, 1, 0) (0, 0, 1))
  let j14Mid := (aff3EvalQ j14_0 xm ym zm + aff3EvalQ j14_1 xm ym zm) / 2
  let j24Mid := aff3EvalQ j24Aff xm ym zm
  let j34Mid := aff3EvalQ j34Aff xm ym zm
  let useWi12 := c.useWienerFarkas &&
    decide (aff3EvalQ j12Wi xm ym zm < (c.rho12 * j14Mid + j24Mid / c.rho12) / 2)
  let useWi13 := c.useWienerFarkas &&
    decide (aff3EvalQ j13Wi xm ym zm < (c.rho13 * j14Mid + j34Mid / c.rho13) / 2)
  let useWi23 := c.useWienerFarkas &&
    decide (aff3EvalQ j23Wi xm ym zm < (c.rho23 * j24Mid + j34Mid / c.rho23) / 2)
  let j12_0 := if useWi12 then j12Wi else amgmAff c.rho12 j14_0 j24Aff
  let j12_1 := if useWi12 then j12Wi else amgmAff c.rho12 j14_1 j24Aff
  let j13_0 := if useWi13 then j13Wi else amgmAff c.rho13 j14_0 j34Aff
  let j13_1 := if useWi13 then j13Wi else amgmAff c.rho13 j14_1 j34Aff
  let j23Aff := if useWi23 then j23Wi else amgmAff c.rho23 j24Aff j34Aff
  let br0 := branchCoeffs c tr0Lo m2Sec j14_0 j24Aff j34Aff j12_0 j13_0 j23Aff
  let br1 := branchCoeffs c tr1Lo m15Sec j14_1 j24Aff j34Aff j12_1 j13_1 j23Aff
  farkasOkBox c && farkasOkWits c &&
    checkBranchAff bVec br0 c.eta0 && checkBranchAff bVec br1 c.eta1

/-! ### Section 8: Fast shape/cones, batched segment checks, and master cell/tree verifiers -/

def allStrictInc : List Int → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => if intPos (Int.sub b a) then allStrictInc (b :: rest) else false

def allCone2x2 (coefL coefR : Int) : List Int → List Int → List Int → Bool
  | [], [], [] => true
  | a :: as, b :: bs, l :: ls =>
    if intNonneg a && intNonneg b &&
       intNonneg (Int.sub (Int.mul coefR (Int.mul a b)) (Int.mul coefL (Int.mul l l)))
    then allCone2x2 coefL coefR as bs ls else false
  | _, _, _ => false

def checkFourthShapeAndConesOK (c : FourthSOSCell) (pre : FourthCellPre) : Bool :=
  let K := c.knots.length - 1
  let mw0 := c.mw.getD 0 0; let mw1 := c.mw.getD 1 0; let mw2 := c.mw.getD 2 0
  let mw3 := c.mw.getD 3 0; let mw4 := c.mw.getD 4 0; let mw5 := c.mw.getD 5 0
  let det3Mw := Int.add
    (Int.sub (Int.mul mw0 (Int.sub (Int.mul mw2 mw5) (Int.mul mw4 mw4)))
             (Int.mul mw1 (Int.sub (Int.mul mw1 mw5) (Int.mul mw4 mw3))))
    (Int.mul mw3 (Int.sub (Int.mul mw1 mw4) (Int.mul mw2 mw3)))
  Nat.ble 1 c.knotDen && Nat.beq (c.knotDen % 20) 0 &&
  Nat.ble 2 K && Nat.ble 1 c.k0Idx && Nat.ble (c.k0Idx + 1) K &&
  intIsZero (c.knots.getD c.k0Idx 1) &&
  allStrictInc c.knots &&
  Nat.beq c.mj.length 6 && Nat.beq c.mw.length 6 &&
  Nat.beq c.qj4.length 6 && Nat.beq c.syz4.length 3 &&
  Nat.beq c.u6.length 21 &&
  Nat.beq c.phi0.length (K + 1) && Nat.beq c.phi0B2.length K &&
  Nat.beq c.phi0B3.length K && Nat.beq c.phi0B4.length K &&
  Nat.beq c.phik.length 3 && c.phik.all (fun a ↦ Nat.beq a.length (K + 1)) &&
  Nat.beq c.phikB2.length 3 && c.phikB2.all (fun a ↦ Nat.beq a.length K) &&
  Nat.beq c.phikB3.length 3 && c.phikB3.all (fun a ↦ Nat.beq a.length K) &&
  Nat.beq c.psik.length 3 && c.psik.all (fun a ↦ Nat.beq a.length (K + 1)) &&
  Nat.beq c.psikB2.length 3 && c.psikB2.all (fun a ↦ Nat.beq a.length K) &&
  Nat.beq c.psikB3.length 3 && c.psikB3.all (fun a ↦ Nat.beq a.length K) &&
  Nat.beq c.phi8.length 6 && c.phi8.all (fun a ↦ Nat.beq a.length (K + 1)) &&
  Nat.beq c.phi8B2.length 6 && c.phi8B2.all (fun a ↦ Nat.beq a.length K) &&
  Nat.beq c.q0cW.length 6 && c.q0cW.all (fun a ↦
    Nat.beq a.length K && a.all (fun p ↦ Nat.ble p.length 5)) &&
  Nat.beq c.q0cTailL.length 6 && c.q0cTailL.all (fun p ↦ Nat.ble p.length 3) &&
  Nat.beq c.q0cTailR.length 6 && c.q0cTailR.all (fun p ↦ Nat.ble p.length 3) &&
  Nat.beq c.xiw1.length (K + 1) && Nat.beq c.xiw2.length (K + 1) &&
  Nat.beq c.xiw0.length (K + 1) &&
  Nat.beq c.a1.length (K + 1) && Nat.beq c.b1.length (K + 1) && Nat.beq c.lB1.length (K + 1) &&
  Nat.beq c.a2a.length (K + 1) && Nat.beq c.b2a.length (K + 1) && Nat.beq c.lB2a.length (K + 1) &&
  Nat.beq c.a2b.length (K + 1) && Nat.beq c.b2b.length (K + 1) && Nat.beq c.lB2b.length (K + 1) &&
  Nat.beq c.a3.length (K + 1) && Nat.beq c.b3.length (K + 1) && Nat.beq c.lB3.length (K + 1) &&
  Nat.beq c.stk.length 3 && c.stk.all (fun a ↦ Nat.beq a.length (K + 1) && a.all intNonneg) &&
  Nat.beq c.stij.length 3 && c.stij.all (fun a ↦ Nat.beq a.length (K + 1) && a.all intNonneg) &&
  Nat.beq c.stjSq.length 3 && c.stjSq.all (fun a ↦
    Nat.beq a.length 3 && a.all (fun b ↦ Nat.beq b.length (K + 1) && b.all intNonneg)) &&
  Nat.beq c.tailTk0.length 2 && c.tailTk0.all (fun a ↦ Nat.beq a.length 3 && a.all intNonneg) &&
  Nat.beq c.tailTk2.length 2 && c.tailTk2.all (fun a ↦ Nat.beq a.length 3 && a.all intNonneg) &&
  Nat.beq c.tailTij.length 2 && c.tailTij.all (fun a ↦ Nat.beq a.length 3 && a.all intNonneg) &&
  Nat.beq c.tailTjSq.length 2 && c.tailTjSq.all (fun s ↦
    Nat.beq s.length 3 && s.all (fun a ↦ Nat.beq a.length 3 && a.all intNonneg)) &&
  Nat.beq c.t0Poly.length K && c.t0Poly.all (fun p ↦ Nat.ble p.length 7) &&
  intNonneg c.k3P && intNonneg c.k3M && c.qj4.all intNonneg &&
  intNonneg c.lj13P && intNonneg c.lj13M && intNonneg c.mr6 &&
  intPos mw0 && intPos (Int.sub (Int.mul mw0 mw2) (Int.mul mw1 mw1)) && intPos det3Mw &&
  c.phik.all (fun ph ↦ intIsZero (ph.getD 0 1) && intIsZero (ph.getD K 1)) &&
  intIsZero (pre.gk0.getD K 1) && intIsZero (pre.gk1.getD K 1) && intIsZero (pre.gk2.getD K 1) &&
  c.psik.all (fun ps ↦ intIsZero (ps.getD 0 1) && intIsZero (ps.getD K 1)) &&
  intIsZero (pre.hk0.getD K 1) && intIsZero (pre.hk1.getD K 1) && intIsZero (pre.hk2.getD K 1) &&
  c.phi8.all (fun p8 ↦ intIsZero (p8.getD 0 1) && intIsZero (p8.getD K 1)) &&
  intIsZero (pre.g8_0.getD K 1) && intIsZero (pre.g8_1.getD K 1) &&
  intIsZero (pre.g8_2.getD K 1) && intIsZero (pre.g8_3.getD K 1) &&
  intIsZero (pre.g8_4.getD K 1) && intIsZero (pre.g8_5.getD K 1) &&
  intIsZero (pre.h9_0.getD K 1) && intIsZero (pre.h9_1.getD K 1) &&
  intIsZero (pre.h9_2.getD K 1) && intIsZero (pre.h9_3.getD K 1) &&
  intIsZero (pre.h9_4.getD K 1) && intIsZero (pre.h9_5.getD K 1) &&
  c.xiw1.all intNonneg && c.xiw2.all intNonneg && c.xiw0.all intNonneg &&
  allCone2x2 12 1 c.a1 c.b1 c.lB1 &&
  allCone2x2 8 1 c.a2a c.b2a c.lB2a &&
  allCone2x2 8 1 c.a2b c.b2b c.lB2b &&
  allCone2x2 (Int.mul 4 c.omegaOp) fourthOmScale c.a3 c.b3 c.lB3

/-- Verify one finite segment `m` under flat Zero-Gram Schur–Sylvester–Bernstein (`CInt`). -/
def checkFourthSegOK (c : FourthSOSCell) (pre : FourthCellPre) (hMQ sDen : Int) (m : ℕ) : Bool :=
  match assembleSegFlat c pre m with
  | (A, Q0, B) =>
    checkSym4Seg A bernCols4 bernCols8 bernCols12 bernCols18 10 &&
    checkSym4Seg (schurSym4 Q0 B pre.u6Mat hMQ sDen) bernCols4 bernCols8 bernCols12 bernCols20 10

/-- Verify contiguous range `[lo, lo + cnt)` of segments (for low-RSS batched `decide +kernel`). -/
def checkFourthSegRangeOK (c : FourthSOSCell) (pre : FourthCellPre) (lo cnt : ℕ) : Bool :=
  let hMQ := fourthMQ (Int.ofNat c.knotDen) / 2
  let sDen := intPow2 (2 * c.schurShift)
  (List.range cnt).all (fun d ↦ checkFourthSegOK c pre hMQ sDen (lo + d))

/-- Verify one tail ray (`isRight = false` / `true`) under flat Zero-Gram `CInt` Schur–Sylvester. -/
def checkFourthTailOK (c : FourthSOSCell) (pre : FourthCellPre) (g0End : Int)
    (isRight : Bool) : Bool :=
  let hMQ := fourthMQ (Int.ofNat c.knotDen) / 2
  let sDen := intPow2 (2 * c.schurShift)
  match assembleTailFlat c g0End isRight with
  | (T0, B) => checkSym4Ray (schurSym4 T0 B pre.u6Mat hMQ sDen) 14

/-- Verify all non-segment checks of a cell (`12 × 12` Bareiss, shape/cones, 2 tails, Farkas LP). -/
def checkFourthNonSegsOK (c : FourthSOSCell) (pre : FourthCellPre) : Bool :=
  let K := c.knots.length - 1
  let C6 := buildC6Flat c
  bareissPosDef (buildSchurM12 C6 pre.u6Mat c.schurShift) &&
  checkFourthShapeAndConesOK c pre &&
  checkFourthTailOK c pre (pre.g0.getD 0 0) false &&
  checkFourthTailOK c pre (pre.g0.getD K 0) true &&
  checkCellFarkasOK c

/-- Master Zero-Gram pure-integer / `ℚ` verifier for a single `FourthSOSCell`. -/
def checkFourthSOSCell (c : FourthSOSCell) : Bool :=
  let pre := mkFourthCellPre c
  let K := c.knots.length - 1
  checkFourthNonSegsOK c pre && checkFourthSegRangeOK c pre 0 K

/-- Compose two adjacent verified segment ranges `[lo, lo + a)` and `[lo + a, lo + a + b)`. -/
theorem checkFourthSegRange_append (c : FourthSOSCell) (pre : FourthCellPre) (lo a b : ℕ)
    (h1 : checkFourthSegRangeOK c pre lo a = true)
    (h2 : checkFourthSegRangeOK c pre (lo + a) b = true) :
    checkFourthSegRangeOK c pre lo (a + b) = true := by
  unfold checkFourthSegRangeOK at h1 h2 ⊢
  simp only [List.all_eq_true, List.mem_range] at h1 h2 ⊢
  intro d hd
  by_cases hda : d < a
  · exact h1 d hda
  · have hdb : d - a < b := by omega
    have heq : lo + a + (d - a) = lo + d := by omega
    simpa [heq] using h2 (d - a) hdb

/-- Assemble `checkFourthSOSCell c = true` from batched segment range proofs + non-segment proof. -/
theorem checkFourthSOSCell_of_parts (c : FourthSOSCell) (pre : FourthCellPre)
    (hpre : pre = mkFourthCellPre c)
    (hrest : checkFourthNonSegsOK c pre = true)
    (hsegs : checkFourthSegRangeOK c pre 0 (c.knots.length - 1) = true) :
    checkFourthSOSCell c = true := by
  subst hpre
  unfold checkFourthSOSCell
  simp [hrest, hsegs]

/-- Check that `b` covers `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`. -/
def checkFourthBoxCovers (b : FourthBox)
    (sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi : ℚ) : Bool :=
  decide (b.sLo ≤ sLo) && decide (sHi ≤ b.sHi) &&
  decide (b.a1Lo ≤ a1Lo) && decide (a1Hi ≤ b.a1Hi) &&
  decide (b.a2Lo ≤ a2Lo) && decide (a2Hi ≤ b.a2Hi) &&
  decide (b.a3Lo ≤ a3Lo) && decide (a3Hi ≤ b.a3Hi)

/-- Check Farkas infeasibility of `b` intersected with the 11-inequality contraction polytope. -/
def checkFourthBoxEmpty (b : FourthBox) (yInfeas : List Int) : Bool :=
  let (ok, ub) := checkFarkasDualGe (fourthBoxBVec b) yInfeas 0 0 0
  ok && decide (ub < 0)

/-- Check that a binary BSP tree covers `[sLo, sHi] × [a1Lo, a1Hi] × [a2Lo, a2Hi] × [a3Lo, a3Hi]`.
-/
def checkFourthSOSTreeBox : FourthSOSTree → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → ℚ → Bool
  | .leaf b, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthBoxCovers b sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi
  | .empty b yInfeas, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthBoxCovers b sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi &&
    checkFourthBoxEmpty b yInfeas
  | .split .s mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthSOSTreeBox l sLo mid a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi &&
    checkFourthSOSTreeBox r mid sHi a1Lo a1Hi a2Lo a2Hi a3Lo a3Hi
  | .split .a1 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthSOSTreeBox l sLo sHi a1Lo mid a2Lo a2Hi a3Lo a3Hi &&
    checkFourthSOSTreeBox r sLo sHi mid a1Hi a2Lo a2Hi a3Lo a3Hi
  | .split .a2 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthSOSTreeBox l sLo sHi a1Lo a1Hi a2Lo mid a3Lo a3Hi &&
    checkFourthSOSTreeBox r sLo sHi a1Lo a1Hi mid a2Hi a3Lo a3Hi
  | .split .a3 mid l r, sLo, sHi, a1Lo, a1Hi, a2Lo, a2Hi, a3Lo, a3Hi =>
    checkFourthSOSTreeBox l sLo sHi a1Lo a1Hi a2Lo a2Hi a3Lo mid &&
    checkFourthSOSTreeBox r sLo sHi a1Lo a1Hi a2Lo a2Hi mid a3Hi

/-- Predicate asserting every non-empty `.leaf` box of `tree` satisfies `P`. -/
def FourthSOSTree.AllBoxes (P : FourthBox → Prop) : FourthSOSTree → Prop
  | .leaf b => P b
  | .empty _ _ => True
  | .split _ _ l r => l.AllBoxes P ∧ r.AllBoxes P

end Grothe.Chaos.Fourth
