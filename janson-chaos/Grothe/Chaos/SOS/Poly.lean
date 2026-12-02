import Mathlib.Data.Rat.Defs
import Mathlib.Data.Nat.Choose.Basic

/-!
# Lightweight computable integer polynomials, Bernstein, Bareiss, Sylvester, and Farkas checkers

This zero-analysis computable module imports ONLY `Mathlib.Data.Rat.Defs` and
`Mathlib.Data.Nat.Choose.Basic` so every generated SOS leaf shard (`Third/Rows/`, `Fourth/Slabs/`,
`Fifth/Slabs/`) loads in `< 0.2s` and `< 80 MB` RAM.

Analytic real-valued soundness theorems live in `Grothe/Chaos/SOS/Bernstein.lean`,
`Grothe/Chaos/SOS/Sylvester.lean`, and `Grothe/Chaos/SOS/Tree.lean`.
-/

namespace Grothe.Chaos.SOS

/-! ### Section 1: Kernel-fast integer polynomial and Bernstein checkers -/

/-- Fast positivity test on `Int` without `DecidableLT` overhead. -/
def intPos : Int → Bool
  | .ofNat (.succ _) => true
  | _ => false

/-- Fast zero test on `Int` without `BEq` overhead. -/
def intIsZero : Int → Bool
  | .ofNat 0 => true
  | _ => false

/-- Fast nonnegativity test on `Int`. -/
def intNonneg : Int → Bool
  | .ofNat _ => true
  | .negSucc _ => false

/-- Polynomial addition (little-endian `List Int`). -/
def pAdd : List Int → List Int → List Int
  | [], q => q
  | p, [] => p
  | a :: p, b :: q => Int.add a b :: pAdd p q

/-- Polynomial negation (little-endian `List Int`). -/
def pNeg : List Int → List Int
  | [] => []
  | a :: p => Int.neg a :: pNeg p

/-- Polynomial subtraction (little-endian `List Int`). -/
def pSub : List Int → List Int → List Int
  | [], q => pNeg q
  | p, [] => p
  | a :: p, b :: q => Int.sub a b :: pSub p q

/-- Scalar multiplication of a polynomial (little-endian `List Int`). -/
def pScale (c : Int) : List Int → List Int
  | [] => []
  | a :: p => Int.mul c a :: pScale c p

/-- Polynomial multiplication (little-endian `List Int`). -/
def pMul : List Int → List Int → List Int
  | [], _ => []
  | a :: p, q => pAdd (pScale a q) (Int.ofNat 0 :: pMul p q)

/-- Check that all entries of a list are zero. -/
def allZero : List Int → Bool
  | [] => true
  | a :: p => if intIsZero a then allZero p else false

/-- Check that `p` has no nonzero coefficients above degree `d`. -/
def pTrimOK (d : Nat) (p : List Int) : Bool :=
  allZero (p.drop (d + 1))

/-- Horner composition `p(a + w * t)` for `deg p ≤ d`. -/
def pAffineAux (p : List Int) (a w : Int) : Nat → List Int → List Int
  | 0, acc => acc
  | j + 1, acc => pAffineAux p a w j (pAdd (pMul acc [a, w]) [p.getD j 0])

def pAffine (p : List Int) (d : Nat) (a w : Int) : List Int :=
  pAffineAux p a w (d + 1) []

/-- `lcm_{k = 0}^d C(d, k)`. -/
def lcmChoose (d : Nat) : Nat :=
  (List.range (d + 1)).foldl (fun acc k ↦ Nat.lcm acc (Nat.choose d k)) 1

/-- Column `j` of the monomial-to-Bernstein conversion matrix of degree `d`, scaled by
`lcmChoose d`: entry `k` (`0 ≤ k ≤ d`) is `C(k, j) * (lcmChoose d / C(d, j))` if `j ≤ k`, else `0`.
-/
def mkBernCol (d M j : Nat) : List Nat :=
  let scale := M / Nat.choose d j
  (List.range (d + 1)).map fun k ↦ if j ≤ k then Nat.choose k j * scale else 0

/-- Full `(d + 1) × (d + 1)` column table for `toBernCols` at degree `d`. -/
def mkBernCols (d : Nat) : List (List Nat) :=
  let M := lcmChoose d
  (List.range (d + 1)).map (mkBernCol d M)

/-- Scaled ray weights `lcmChoose d / C(d, j)` for `j = 0..d`. -/
def mkRayWts (d : Nat) : List Nat :=
  let M := lcmChoose d
  (List.range (d + 1)).map fun j ↦ M / Nat.choose d j

/-- Accumulate `c * col` into `acc` (lockstep, no `.getD`). -/
def addScaledCol (c : Int) : List Int → List Nat → List Int
  | a :: acc, w :: ws =>
    (match w with
     | 0 => a
     | _ => Int.add a (Int.mul c (Int.ofNat w))) :: addScaledCol c acc ws
  | acc, _ => acc

/-- Single-pass monomial-to-Bernstein conversion using a precomputed column table `cols`.
Returns `none` if `p` has any nonzero coefficient beyond `cols.length - 1`. -/
def toBernColsAux : List Int → List (List Nat) → List Int → Option (List Int)
  | [], _, acc => some acc
  | p, [], acc => if allZero p then some acc else none
  | c :: p, col :: cols, acc =>
    if intIsZero c then toBernColsAux p cols acc
    else toBernColsAux p cols (addScaledCol c acc col)

def toBernCols (p : List Int) (cols : List (List Nat)) : Option (List Int) :=
  toBernColsAux p cols (List.replicate cols.length (Int.ofNat 0))

/-- Single-pass ray monomial-to-Bernstein conversion on `y = t / (1 - t) ≥ 0`:
returns `some [c_j * w_j]` if `p` has no nonzero coefficient beyond `wts.length - 1`. -/
def toBernRayNat : List Int → List Nat → Option (List Int)
  | [], [] => some []
  | [], _ :: ws =>
    match toBernRayNat [] ws with
    | some rest => some (Int.ofNat 0 :: rest)
    | none => none
  | p, [] => if allZero p then some [] else none
  | c :: p, w :: ws =>
    match toBernRayNat p ws with
    | some rest => some (Int.mul c (Int.ofNat w) :: rest)
    | none => none

/-- Classical affine segment conversion `p(a + w * t)` on `t ∈ [0, 1]` for `deg p ≤ d`. -/
def toBernSeg (p : List Int) (d : Nat) (a w : Int) : List Int :=
  let q := pAffine p d a w
  let M := lcmChoose d
  (List.range (d + 1)).map fun m ↦
    (List.range (m + 1)).foldl
      (fun acc k ↦ Int.add acc (Int.mul (q.getD k 0) (Int.ofNat (m.choose k * (M / d.choose k)))))
      (Int.ofNat 0)

/-- Classical affine ray conversion `p(a + w * t / (1 - t))` on `t ∈ [0, 1)` for `deg p ≤ d`. -/
def toBernRay (p : List Int) (d : Nat) (a w : Int) : List Int :=
  let q := pAffine p d a w
  let M := lcmChoose d
  (List.range (d + 1)).map fun k ↦
    Int.mul (q.getD k 0) (Int.ofNat (M / d.choose k))

/-- One unscaled de Casteljau pairwise-sum step. -/
def dcStep : List Int → List Int
  | x :: y :: rest => Int.add x y :: dcStep (y :: rest)
  | _ => []

/-- Exact integer powers of `2` as `Int` (fast recursive helper). -/
def intPow2 : Nat → Int
  | 0 => Int.ofNat 1
  | n + 1 => Int.mul (Int.ofNat 2) (intPow2 n)

/-- Zero-zeta-blowup de Casteljau midpoint split: ALWAYS `match` on recursive call! -/
def dcSplitAux : Nat → List Int → List Int → List Int × List Int
  | 0, cur, rAcc =>
    let x := cur.headD (Int.ofNat 0)
    ([x], x :: rAcc)
  | k + 1, cur, rAcc =>
    let p2 := intPow2 (k + 1)
    let h := cur.headD (Int.ofNat 0)
    let l := cur.getLastD (Int.ofNat 0)
    match dcSplitAux k (dcStep cur) (Int.mul l p2 :: rAcc) with
    | (ls, rs) => (Int.mul h p2 :: ls, rs)

/-- Split Bernstein control polygon `b` at midpoint `1/2`, scaled by `2^(b.length - 1)`. -/
def dcSplit : List Int → List Int × List Int
  | [] => ([], [])
  | x :: xs => dcSplitAux xs.length (x :: xs) []

/-- Check that every Bernstein coefficient is strictly positive (`> 0`). -/
def allPos : List Int → Bool
  | [] => true
  | a :: rest => if intPos a then allPos rest else false

/-- Check that every Bernstein coefficient is nonnegative (`≥ 0`). -/
def allNonneg : List Int → Bool
  | [] => true
  | a :: rest => if intNonneg a then allNonneg rest else false

/-- Recursive adaptive de Casteljau strict-positivity checker (`> 0` on `[0, 1]`).
Uses `match` on `dcSplit` to avoid Lean kernel zeta-duplication. -/
def bernAutoStrictOK : Nat → List Int → Bool
  | depth, b =>
    if allPos b then true
    else
      match b with
      | [] => false
      | h :: _ =>
        if !intPos h || !intPos (b.getLastD (Int.ofNat 0)) then false
        else
          match depth with
          | 0 => false
          | d' + 1 =>
            match dcSplit b with
            | (bl, br) => bernAutoStrictOK d' bl && bernAutoStrictOK d' br

/-- Recursive adaptive de Casteljau nonnegativity checker (`≥ 0` on `[0, 1]`). -/
def bernAutoNonnegOK : Nat → List Int → Bool
  | depth, b =>
    if allNonneg b then true
    else
      match b with
      | [] => false
      | h :: _ =>
        if !intNonneg h || !intNonneg (b.getLastD (Int.ofNat 0)) then false
        else
          match depth with
          | 0 => false
          | d' + 1 =>
            match dcSplit b with
            | (bl, br) => bernAutoNonnegOK d' bl && bernAutoNonnegOK d' br

/-- Combined segment positivity check via precomputed column table `cols`. -/
def checkBernCols (depth : Nat) (cols : List (List Nat)) (p : List Int) : Bool :=
  match toBernCols p cols with
  | some b => bernAutoStrictOK depth b
  | none => false

/-- Combined ray positivity check via precomputed ray weights `wts`. -/
def checkBernRayNat (depth : Nat) (wts : List Nat) (p : List Int) : Bool :=
  match toBernRayNat p wts with
  | some b => bernAutoStrictOK depth b
  | none => false


/-- `D^d * p(x / D) = ∑_{k=0}^d (p_k * D^(d-k)) x^k`. -/
def pScalePow (D : Int) (d : Nat) (p : List Int) : List Int :=
  (List.range (d + 1)).map fun k ↦ Int.mul (p.getD k 0) (D ^ (d - k))

/-- Verify `0 < evalInt p w` on `w ∈ [0, 1]` via affine `toBernSeg`. -/
def unitSegStrictOK (d : Nat) (p : List Int) (depth : Nat := 12) : Bool :=
  pTrimOK d p && bernAutoStrictOK depth (toBernSeg p d 0 1)

/-- Verify `0 < evalInt p r` on `r ∈ [a, ∞)` via `r = a + w t / (1 - t)`, `t ∈ [0, 1)`. -/
def rayIntStrictOK (d : Nat) (a w : Int) (p : List Int) (depth : Nat := 12) : Bool :=
  decide (0 < w) && pTrimOK d p && bernAutoStrictOK depth (toBernRay p d a w)

/-- Verify `0 < evalInt p x` on `[lo, hi]` for exact rational endpoints `lo < hi`. -/
def segRatStrictOK (d : Nat) (lo hi : ℚ) (p : List Int) (depth : Nat := 12) : Bool :=
  decide (lo < hi) && pTrimOK d p &&
    let D : Nat := Nat.lcm lo.den hi.den
    let a : Int := (lo * (D : ℚ)).num
    let w : Int := ((hi - lo) * (D : ℚ)).num
    let ps := pScalePow (D : Int) d p
    bernAutoStrictOK depth (toBernSeg ps d a w)

/-! ### Precomputed literal Bernstein column tables and ray weights -/

def bernCols4 : List (List Nat) := [
  [12, 12, 12, 12, 12],
  [0, 3, 6, 9, 12],
  [0, 0, 2, 6, 12],
  [0, 0, 0, 3, 12],
  [0, 0, 0, 0, 12]
]

def bernCols8 : List (List Nat) := [
  [280, 280, 280, 280, 280, 280, 280, 280, 280],
  [0, 35, 70, 105, 140, 175, 210, 245, 280],
  [0, 0, 10, 30, 60, 100, 150, 210, 280],
  [0, 0, 0, 5, 20, 50, 100, 175, 280],
  [0, 0, 0, 0, 4, 20, 60, 140, 280],
  [0, 0, 0, 0, 0, 5, 30, 105, 280],
  [0, 0, 0, 0, 0, 0, 10, 70, 280],
  [0, 0, 0, 0, 0, 0, 0, 35, 280],
  [0, 0, 0, 0, 0, 0, 0, 0, 280]
]

def bernCols12 : List (List Nat) := [
  [27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720, 27720],
  [0, 2310, 4620, 6930, 9240, 11550, 13860, 16170, 18480, 20790, 23100, 25410, 27720],
  [0, 0, 420, 1260, 2520, 4200, 6300, 8820, 11760, 15120, 18900, 23100, 27720],
  [0, 0, 0, 126, 504, 1260, 2520, 4410, 7056, 10584, 15120, 20790, 27720],
  [0, 0, 0, 0, 56, 280, 840, 1960, 3920, 7056, 11760, 18480, 27720],
  [0, 0, 0, 0, 0, 35, 210, 735, 1960, 4410, 8820, 16170, 27720],
  [0, 0, 0, 0, 0, 0, 30, 210, 840, 2520, 6300, 13860, 27720],
  [0, 0, 0, 0, 0, 0, 0, 35, 280, 1260, 4200, 11550, 27720],
  [0, 0, 0, 0, 0, 0, 0, 0, 56, 504, 2520, 9240, 27720],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 126, 1260, 6930, 27720],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 420, 4620, 27720],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2310, 27720],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 27720]
]

def bernCols18 : List (List Nat) := [
  [
    12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240,
    12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240, 12252240,
    12252240
  ],
  [
    0, 680680, 1361360, 2042040, 2722720, 3403400, 4084080, 4764760, 5445440, 6126120, 6806800,
    7487480, 8168160, 8848840, 9529520, 10210200, 10890880, 11571560, 12252240
  ],
  [
    0, 0, 80080, 240240, 480480, 800800, 1201200, 1681680, 2242240, 2882880, 3603600, 4404400,
    5285280, 6246240, 7287280, 8408400, 9609600, 10890880, 12252240
  ],
  [
    0, 0, 0, 15015, 60060, 150150, 300300, 525525, 840840, 1261260, 1801800, 2477475, 3303300,
    4294290, 5465460, 6831825, 8408400, 10210200, 12252240
  ],
  [
    0, 0, 0, 0, 4004, 20020, 60060, 140140, 280280, 504504, 840840, 1321320, 1981980, 2862860,
    4008004, 5465460, 7287280, 9529520, 12252240
  ],
  [
    0, 0, 0, 0, 0, 1430, 8580, 30030, 80080, 180180, 360360, 660660, 1132560, 1840410, 2862860,
    4294290, 6246240, 8848840, 12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 660, 4620, 18480, 55440, 138600, 304920, 609840, 1132560, 1981980,
    3303300, 5285280, 8168160, 12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 385, 3080, 13860, 46200, 127050, 304920, 660660, 1321320, 2477475,
    4404400, 7487480, 12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 280, 2520, 12600, 46200, 138600, 360360, 840840, 1801800, 3603600,
    6806800, 12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 2520, 13860, 55440, 180180, 504504, 1261260, 2882880,
    6126120, 12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 280, 3080, 18480, 80080, 280280, 840840, 2242240, 5445440,
    12252240
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 385, 4620, 30030, 140140, 525525, 1681680, 4764760,
    12252240
  ],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 660, 8580, 60060, 300300, 1201200, 4084080, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1430, 20020, 150150, 800800, 3403400, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4004, 60060, 480480, 2722720, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15015, 240240, 2042040, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 80080, 1361360, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 680680, 12252240],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12252240]
]

def bernCols20 : List (List Nat) := [
  [
    11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360,
    11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360, 11085360,
    11085360, 11085360, 11085360
  ],
  [
    0, 554268, 1108536, 1662804, 2217072, 2771340, 3325608, 3879876, 4434144, 4988412, 5542680,
    6096948, 6651216, 7205484, 7759752, 8314020, 8868288, 9422556, 9976824, 10531092, 11085360
  ],
  [
    0, 0, 58344, 175032, 350064, 583440, 875160, 1225224, 1633632, 2100384, 2625480, 3208920,
    3850704, 4550832, 5309304, 6126120, 7001280, 7934784, 8926632, 9976824, 11085360
  ],
  [
    0, 0, 0, 9724, 38896, 97240, 194480, 340340, 544544, 816816, 1166880, 1604460, 2139280,
    2781064, 3539536, 4424420, 5445440, 6612320, 7934784, 9422556, 11085360
  ],
  [
    0, 0, 0, 0, 2288, 11440, 34320, 80080, 160160, 288288, 480480, 755040, 1132560, 1635920,
    2290288, 3123120, 4164160, 5445440, 7001280, 8868288, 11085360
  ],
  [
    0, 0, 0, 0, 0, 715, 4290, 15015, 40040, 90090, 180180, 330330, 566280, 920205, 1431430,
    2147145, 3123120, 4424420, 6126120, 8314020, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 286, 2002, 8008, 24024, 60060, 132132, 264264, 490776, 858858, 1431430,
    2290288, 3539536, 5309304, 7759752, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 143, 1144, 5148, 17160, 47190, 113256, 245388, 490776, 920205, 1635920,
    2781064, 4550832, 7205484, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 88, 792, 3960, 14520, 43560, 113256, 264264, 566280, 1132560,
    2139280, 3850704, 6651216, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 66, 660, 3630, 14520, 47190, 132132, 330330, 755040, 1604460,
    3208920, 6096948, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 60, 660, 3960, 17160, 60060, 180180, 480480, 1166880, 2625480,
    5542680, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 66, 792, 5148, 24024, 90090, 288288, 816816, 2100384,
    4988412, 11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 88, 1144, 8008, 40040, 160160, 544544, 1633632, 4434144,
    11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 143, 2002, 15015, 80080, 340340, 1225224, 3879876,
    11085360
  ],
  [
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 286, 4290, 34320, 194480, 875160, 3325608,
    11085360
  ],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 715, 11440, 97240, 583440, 2771340, 11085360],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2288, 38896, 350064, 2217072, 11085360],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 9724, 175032, 1662804, 11085360],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 58344, 1108536, 11085360],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 554268, 11085360],
  [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11085360]
]

def rayWts2 : List Nat := [2, 1, 2]
def rayWts4 : List Nat := [12, 3, 2, 3, 12]
def rayWts6 : List Nat := [60, 10, 4, 3, 4, 10, 60]
def rayWts12 : List Nat := [27720, 2310, 420, 126, 56, 35, 30, 35, 56, 126, 420, 2310, 27720]

/-! ### Section 1: Exact fraction-free Bareiss PD checker for constant integer matrices -/

/-- Check exact symmetry of an `n × n` `List (List Int)` matrix. -/
def matSymOK (M : List (List Int)) : Bool :=
  let n := M.length
  (List.range n).all fun i ↦
    let row := M.getD i []
    row.length == n &&
    (List.range n).all fun j ↦ row.getD j 0 == (M.getD j []).getD i 0

/-- Compute one exact Bareiss row `j ↦ (a * r_j - vi * v_j) / prev`, checking exact divisibility. -/
def bareissRow (prev a vi : Int) : List Int → List Int → Option (List Int)
  | [], [] => some []
  | rj :: rs, vj :: vs =>
    let num := Int.sub (Int.mul a rj) (Int.mul vi vj)
    let q := Int.tdiv num prev
    if Int.mul prev q == num then
      match bareissRow prev a vi rs vs with
      | some rest => some (q :: rest)
      | none => none
    else none
  | _, _ => none

/-- Compute the `(n-1) × (n-1)` Bareiss Schur complement with exact divisibility check. -/
def bareissMat (prev a : Int) (v : List Int) : List (List Int) → Option (List (List Int))
  | [] => some []
  | row :: rows =>
    match row with
    | [] => none
    | vi :: rtail =>
      match bareissRow prev a vi rtail v with
      | some srow =>
        match bareissMat prev a v rows with
        | some srows => some (srow :: srows)
        | none => none
      | none => none

/-- Recursive fraction-free Bareiss strict PD checker on a symmetric `Int` matrix. -/
def bareissPosDefAux : Nat → Int → List (List Int) → Bool
  | 0, _, [] => true
  | 0, _, _ => false
  | _ + 1, _, [] => true
  | fuel + 1, prev, row0 :: rows =>
    match row0 with
    | [] => false
    | a :: v =>
      if !intPos a then false
      else
        match bareissMat prev a v rows with
        | some nxt => bareissPosDefAux fuel a nxt
        | none => false

/-- Check that a constant integer matrix `M` is symmetric and strictly positive definite via
exact fraction-free Bareiss completion of squares. -/
def bareissPosDef (M : List (List Int)) : Bool :=
  matSymOK M && bareissPosDefAux M.length (Int.ofNat 1) M

/-! ### Section 2: Top-level staged polynomial Sylvester minors (`2×2` through `5×5`) -/

/-- `2 × 2` symmetric polynomial determinant `a00 * a11 - a01²`. -/
def pSymDet2 (a00 a01 a11 : List Int) : List Int :=
  pSub (pMul a00 a11) (pMul a01 a01)

/-- `3 × 3` symmetric polynomial determinant via trailing `2 × 2` minors. -/
def pSymDet3 (a00 a01 a02 a11 a12 a22 : List Int) : List Int :=
  let m12 := pSub (pMul a11 a22) (pMul a12 a12)
  let m02 := pSub (pMul a01 a22) (pMul a02 a12)
  let m01 := pSub (pMul a01 a12) (pMul a02 a11)
  pAdd (pSub (pMul m12 a00) (pMul m02 a01)) (pMul m01 a02)

/-- Top-level staged `4 × 4` symmetric determinant helper taking the six `2 × 2` minors of rows
`2, 3` as explicit arguments so Lean's kernel caches them without zeta-duplication, and using
`pMul cofactor entry` ordering. -/
def pSymDet4From2x2 (a00 a01 a02 a03 a11 a12 a13 p23 p12 p13 q01 q02 q03 : List Int) :
    List Int × List Int :=
  let c0 := pAdd (pSub (pMul p23 a11) (pMul p12 a12)) (pMul p13 a13)
  let c1 := pAdd (pSub (pMul p23 a01) (pMul q03 a12)) (pMul q02 a13)
  let c2 := pAdd (pSub (pMul p12 a01) (pMul q03 a11)) (pMul q01 a13)
  let c3 := pAdd (pSub (pMul p13 a01) (pMul q02 a11)) (pMul q01 a12)
  (c0, pSub (pAdd (pSub (pMul c0 a00) (pMul c1 a01)) (pMul c2 a02)) (pMul c3 a03))

/-- All four trailing minors `(m1, m2, m3, m4)` of a `4 × 4` symmetric polynomial matrix. -/
def pSymMinors4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) :
    List Int × List Int × List Int × List Int :=
  let p23 := pSub (pMul a22 a33) (pMul a23 a23)
  let p12 := pSub (pMul a12 a33) (pMul a13 a23)
  let p13 := pSub (pMul a12 a23) (pMul a13 a22)
  let q01 := pSub (pMul a02 a13) (pMul a03 a12)
  let q02 := pSub (pMul a02 a23) (pMul a03 a22)
  let q03 := pSub (pMul a02 a33) (pMul a03 a23)
  match pSymDet4From2x2 a00 a01 a02 a03 a11 a12 a13 p23 p12 p13 q01 q02 q03 with
  | (m3, m4) => (a33, p23, m3, m4)

/-- `4 × 4` symmetric polynomial determinant (matching `(pSymMinors4 ...).2.2.2`). -/
def pSymDet4 (a00 a01 a02 a03 a11 a12 a13 a22 a23 a33 : List Int) : List Int :=
  (pSymMinors4 a00 a01 a02 a03 a11 a12 a13 a22 a23 a33).2.2.2

/-- `5 × 5` symmetric polynomial determinant via cofactor expansion along row 0 (for `d = 5`). -/
def pSymDet5 (a00 a01 a02 a03 a04 a11 a12 a13 a14 a22 a23 a24 a33 a34 a44 : List Int) : List Int :=
  let p34 := pSub (pMul a33 a44) (pMul a34 a34)
  let p23 := pSub (pMul a23 a44) (pMul a24 a34)
  let p24 := pSub (pMul a23 a34) (pMul a24 a33)
  let p12 := pSub (pMul a13 a44) (pMul a14 a34)
  let p13 := pSub (pMul a13 a34) (pMul a14 a33)
  let p14 := pSub (pMul a13 a24) (pMul a14 a23)
  let q01 := pSub (pMul a03 a14) (pMul a04 a13)
  let q02 := pSub (pMul a03 a24) (pMul a04 a23)
  let q03 := pSub (pMul a03 a34) (pMul a04 a33)
  let q04 := pSub (pMul a03 a44) (pMul a04 a34)
  -- Cofactor of row 0 in 5x5: `c0*a00 - c1*a01 + c2*a02 - c3*a03 + c4*a04`
  -- Compute each 4x4 cofactor via rows 3, 4 Laplace pairs:
  let d0 := (pSymDet4From2x2 a11 a12 a13 a14 a22 a23 a24 p34 p23 p24 p14 p13 p12).2
  let c1_0 := pAdd (pSub (pMul p34 a22) (pMul p23 a23)) (pMul p24 a24)
  let c1_1 := pAdd (pSub (pMul p34 a12) (pMul p12 a23)) (pMul p13 a24)
  let c1_2 := pAdd (pSub (pMul p23 a12) (pMul p12 a22)) (pMul p14 a24)
  let c1_3 := pAdd (pSub (pMul p24 a12) (pMul p13 a22)) (pMul p14 a23)
  let d1 := pSub (pAdd (pSub (pMul c1_0 a01) (pMul c1_1 a02)) (pMul c1_2 a03)) (pMul c1_3 a04)
  -- Symmetric 5×5 cofactor `c1` expanded along column 0 matches `d1`:
  let c2_0 := pAdd (pSub (pMul p34 a12) (pMul p23 a13)) (pMul p24 a14)
  let c2_1 := pAdd (pSub (pMul p34 a11) (pMul p12 a13)) (pMul p13 a14)
  let c2_2 := pAdd (pSub (pMul p23 a11) (pMul p12 a12)) (pMul p14 a14)
  let c2_3 := pAdd (pSub (pMul p24 a11) (pMul p13 a12)) (pMul p14 a13)
  let d2 := pSub (pAdd (pSub (pMul c2_0 a01) (pMul c2_1 a02)) (pMul c2_2 a03)) (pMul c2_3 a04)
  let q12_3 := pSub (pMul a12 a24) (pMul a14 a22)
  let q12_4 := pSub (pMul a12 a23) (pMul a13 a22)
  let q13_4 := pSub (pMul a12 a34) (pMul a14 a23)
  let q13_3 := pSub (pMul a12 a33) (pMul a13 a23)
  let q14_4 := pSub (pMul a12 a44) (pMul a14 a24)
  -- General 4x4 determinant helper for d3, d4 via rows 2, 3:
  let det4Gen := fun (r00 r01 r02 r03 r10 r11 r12 r13 r20 r21 r22 r23 r30 r31 r32 r33 : List Int) ↦
    let m01 := pSub (pMul r20 r31) (pMul r21 r30)
    let m02 := pSub (pMul r20 r32) (pMul r22 r30)
    let m03 := pSub (pMul r20 r33) (pMul r23 r30)
    let m12 := pSub (pMul r21 r32) (pMul r22 r31)
    let m13 := pSub (pMul r21 r33) (pMul r23 r31)
    let m23 := pSub (pMul r22 r33) (pMul r23 r32)
    let k0 := pAdd (pSub (pMul m23 r11) (pMul m13 r12)) (pMul m12 r13)
    let k1 := pAdd (pSub (pMul m23 r10) (pMul m03 r12)) (pMul m02 r13)
    let k2 := pAdd (pSub (pMul m13 r10) (pMul m03 r11)) (pMul m01 r13)
    let k3 := pAdd (pSub (pMul m12 r10) (pMul m02 r11)) (pMul m01 r12)
    pSub (pAdd (pSub (pMul k0 r00) (pMul k1 r01)) (pMul k2 r02)) (pMul k3 r03)
  let _ := (q01, q02, q03, q04, q12_3, q12_4, q13_4, q13_3, q14_4)
  let d3 := det4Gen a01 a11 a12 a14 a02 a12 a22 a24 a03 a13 a23 a34 a04 a14 a24 a44
  let d4 := det4Gen a01 a11 a12 a13 a02 a12 a22 a23 a03 a13 a23 a33 a04 a14 a24 a34
  pAdd (pSub (pAdd (pSub (pMul d0 a00) (pMul d1 a01)) (pMul d2 a02)) (pMul d3 a03)) (pMul d4 a04)


/-! ### Exact 1D rational secants, Farkas LP duals, and generic `n`-D BSP trees -/

/-- Exact rational chord `(intercept, slope)` passing through `(u0, f0)` and `(u1, f1)`. -/
def secant1D (u0 u1 f0 f1 : ℚ) : ℚ × ℚ :=
  if u1 ≤ u0 then (f1, 0)
  else
    let sl := (f1 - f0) / (u1 - u0)
    (f0 - sl * u0, sl)

/-- Check that a scaled nonnegative integer vector `y : List Int` (length `m`, denominator `scale`)
satisfies `Aᵀ (y / scale) ≥ c` and return `(ok, b · (y / scale))`. -/
def farkasDualGe {m k : Nat} (A : Fin m → Fin k → ℚ) (b : Fin m → ℚ)
    (scale : ℚ) (y : List Int) (c : Fin k → ℚ) : Bool × ℚ :=
  let okLen := decide (y.length == m) && y.all (fun v ↦ decide (0 ≤ v))
  let okCols := (List.finRange k).all fun j ↦
    let lhs : ℚ := (List.finRange m).foldl
      (fun acc r ↦ acc + A r j * ((y.getD r.1 0 : ℚ) / scale)) 0
    decide (c j ≤ lhs)
  let ub : ℚ := (List.finRange m).foldl
    (fun acc r ↦ acc + b r * ((y.getD r.1 0 : ℚ) / scale)) 0
  (okLen && okCols, ub)

/-- Check that `y / scale ≥ 0` proves `A x ≤ b, x ≥ 0` infeasible (`Aᵀ (y/scale) ≥ 0` and
`b · (y/scale) < 0`). -/
def farkasInfeas {m k : Nat} (A : Fin m → Fin k → ℚ) (b : Fin m → ℚ)
    (scale : ℚ) (y : List Int) : Bool :=
  let (ok, ub) := farkasDualGe A b scale y (fun _ ↦ 0)
  ok && decide (ub < 0)

/-- Axis-aligned `n`-dimensional closed rational box `∏_i [lo i, hi i]`. -/
structure RatBox (n : Nat) where
  lo : Fin n → ℚ
  hi : Fin n → ℚ

/-- Left half of splitting `B` along axis `ax` at `mid`. -/
def RatBox.splitLeft {n : Nat} (B : RatBox n) (ax : Fin n) (mid : ℚ) : RatBox n where
  lo := B.lo
  hi := fun i ↦ if i = ax then mid else B.hi i

/-- Right half of splitting `B` along axis `ax` at `mid`. -/
def RatBox.splitRight {n : Nat} (B : RatBox n) (ax : Fin n) (mid : ℚ) : RatBox n where
  lo := fun i ↦ if i = ax then mid else B.lo i
  hi := B.hi

/-- Generic binary space partition tree over `RatBox n`. -/
inductive BSPTree (n : Nat) (LeafData InfeasData : Type) where
  | leaf (box : RatBox n) (data : LeafData)
  | empty (box : RatBox n) (witness : InfeasData)
  | split (ax : Fin n) (mid : ℚ) (left right : BSPTree n LeafData InfeasData)

end Grothe.Chaos.SOS
