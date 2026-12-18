import QuantumXY.IntegerCheck

/-! The verifier of `IntegerCheck` in the form that the kernel evaluates fastest. It reads the
same words and accepts exactly the same subtrees: `checkFast_eq`.

The kernel computes `Nat.add`, `Nat.mul`, `Nat.ble` and the other binary operations directly
on literals. `max`, `min`, `if`, `decide`, `&&` and structure fields reach them only after
unfolding instances, which costs many times more than the operation. Functions with the suffix
`F` restate a test with the primitive operations and the recursors of `Bool` and `Nat` only.
Each one is proved equal to the function of `IntegerCheck` that the soundness proofs use.

The box is passed as ten numbers, and every coordinate is a literal. Cases are selected by a
recursor that returns a function, and the function is applied afterwards; the kernel then
substitutes the arguments only in the selected case. Like `IntegerCheck`, this file depends
only on Lean's core library. -/
namespace QuantumXY.Refined.Cert
noncomputable section

def maxF (a b : Nat) : Nat := Nat.add a (Nat.sub b a)
def minF (a b : Nat) : Nat := Nat.sub a (Nat.sub a b)
def sel {α : Type} (c : Bool) (t e : α) : α := Bool.rec (motive := fun _ => α) e t c
def band (a b : Bool) : Bool := Bool.rec (motive := fun _ => Bool) false b a
def bor (a b : Bool) : Bool := Bool.rec (motive := fun _ => Bool) b true a

/-- Evaluate `x` before `k` reads it: the recursor reduces `x+1` to a literal and passes its
predecessor. Calls with equal arguments then become equal terms, which the kernel
computes once in each theorem. -/
def forceN {α : Type} (x : Nat) (k : Nat → α) : α :=
  Nat.rec (motive := fun _ => α) (k 0) (fun n _ => k n) (Nat.succ x)

theorem maxF_eq (a b : Nat) : maxF a b = max a b := by
  change a + (b - a) = max a b
  omega

theorem minF_eq (a b : Nat) : minF a b = min a b := by
  change a - (a - b) = min a b
  omega

theorem forceN_eq {α : Type} (x : Nat) (k : Nat → α) : forceN x k = k x := rfl
theorem band_eq (a b : Bool) : band a b = (a && b) := by cases a <;> rfl
theorem bor_eq (a b : Bool) : bor a b = (a || b) := by cases a <;> rfl

theorem ble_eq_decide (a b : Nat) : Nat.ble a b = decide (a ≤ b) :=
  Bool.eq_iff_iff.mpr (by simp)

theorem ble_succ_eq_decide (a b : Nat) : Nat.ble (Nat.succ a) b = decide (a < b) :=
  ble_eq_decide _ _

theorem beq_eq_decide (a b : Nat) : Nat.beq a b = decide (a = b) :=
  Bool.eq_iff_iff.mpr (by simp)

theorem sel_decide {α : Type} (p : Prop) [Decidable p] (t e : α) :
    sel (decide p) t e = if p then t else e := by
  by_cases h : p <;> simp [sel, h]

/-! The same enclosures in the form that the kernel evaluates directly . -/

private def cDenF (a b : Nat) : Nat :=
  Nat.mul 4450000000 (Nat.add (Nat.add (Nat.mul 2 U) a) b)
private def cPlusF (a b : Nat) : Nat :=
  Nat.add (Nat.mul (Nat.mul 1904688279 (Nat.add U a)) (Nat.add U b)) (Nat.mul (Nat.mul
  7921000000 U) U)
private def cMinusF (a b : Nat) : Nat :=
  Nat.mul (Nat.mul 3657900000 U) (Nat.add (Nat.add (Nat.mul 2 U) a) b)
private def creditAtF (a b : Nat) : Nat :=
  Nat.div (Nat.sub (cPlusF a b) (cMinusF a b)) (cDenF a b)
/-- The part of the numerator of the debt that does not depend on q. -/
private def debtBaseF (a b : Nat) : Nat :=
  Nat.add (Nat.mul U (cDenF a b)) (cMinusF a b)
private def debtAtF (a b q : Nat) : Nat :=
  Nat.add 1 (Nat.div (Nat.sub (Nat.add (debtBaseF a b) (Nat.mul 15842000000000000 q)) (cPlusF a
  b)) (cDenF a b))

def creditLoF (l h : Nat) : Nat :=
  minF (creditAtF l l) (minF (creditAtF l h) (creditAtF h h))

def debtHiF (l h q : Nat) : Nat :=
  maxF (debtAtF l l q) (maxF (debtAtF l h q) (debtAtF h h q))

private def denF (a b t : Nat) : Nat :=
  Nat.sub (Nat.add (Nat.add (Nat.mul (Nat.mul 2 U) U) (Nat.mul (Nat.add a b) U)) 1) (Nat.mul
  (Nat.add a b) t)
private def capAtF (a b t : Nat) : Nat :=
  Nat.add 1 (Nat.div (Nat.mul U (Nat.sub (Nat.add (Nat.add (Nat.mul U U) (Nat.mul 40 U)) 1)
  (Nat.mul a b))) (denF a b t))

def capF (l h t : Nat) : Nat :=
  minF (Nat.add 1 (Nat.div (Nat.add U h) 2)) (maxF (capAtF l l t) (maxF (capAtF l h t) (capAtF h h t)))

theorem creditLoF_eq (l h : Nat) : creditLoF l h = creditLo l h := by
  simp only [creditLoF, minF_eq]
  rfl

private theorem debtAtF_eq (a b q : Nat) : debtAtF a b q = debtAt a b q := by
  have h : U*cDen a b + cMinus a b + 15842000000000000*q =
      U*cDen a b + 15842000000*q*U + cMinus a b := by
    simp only [U]
    omega
  change 1 + (U*cDen a b + cMinus a b + 15842000000000000*q - cPlus a b) / cDen a b = _
  rw [h]
  rfl

theorem debtHiF_eq (l h q : Nat) : debtHiF l h q = debtHi l h q := by
  simp only [debtHiF, maxF_eq, debtAtF_eq]
  rfl

theorem capF_eq (l h t : Nat) : capF l h t = cap l h t := by
  simp only [capF, maxF_eq, minF_eq]
  rfl

/-! The same bounds in the form that the kernel evaluates directly . -/

private def phAtF (x : Nat) : Nat :=
  Nat.div (Nat.mul 6366197 (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul 1091475
  (Nat.pow U 10)) (Nat.mul (Nat.mul 363825 (Nat.pow x 2)) (Nat.pow U 8))) (Nat.mul (Nat.mul
  97020 (Nat.pow x 4)) (Nat.pow U 6))) (Nat.mul (Nat.mul 44352 (Nat.pow x 6)) (Nat.pow U 4)))
  (Nat.mul (Nat.mul 25344 (Nat.pow x 8)) (Nat.pow U 2))) (Nat.mul 16384 (Nat.pow x 10))))
  (Nat.mul 10914750000000 (Nat.pow U 9))

def phF (l h : Nat) : Nat := phAtF (maxF (Nat.sub l U) (Nat.sub U h))

private def slopeNumF (r : Nat) : Nat :=
  Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul 527071776342016
  (Nat.pow U 14)) (Nat.mul (Nat.mul 197651916128256 (Nat.pow r 2)) (Nat.pow U 12))) (Nat.mul
  (Nat.mul 123532447580160 (Nat.pow r 4)) (Nat.pow U 10))) (Nat.mul (Nat.mul 90075743027200
  (Nat.pow r 6)) (Nat.pow U 8))) (Nat.mul (Nat.mul 70934647633920 (Nat.pow r 8)) (Nat.pow U
  6))) (Nat.mul (Nat.mul 58521084297984 (Nat.pow r 10)) (Nat.pow U 4))) (Nat.mul (Nat.mul
  49812589610784 (Nat.pow r 12)) (Nat.pow U 2))) (Nat.mul 43363638277245 (Nat.pow r 14))

private def dropNumF (r : Nat) : Nat :=
  Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul (Nat.mul 131767944085504
  (Nat.pow r 3)) (Nat.pow U 12)) (Nat.mul (Nat.mul 98825958064128 (Nat.pow r 5)) (Nat.pow U
  10))) (Nat.mul (Nat.mul 77207779737600 (Nat.pow r 7)) (Nat.pow U 8))) (Nat.mul (Nat.mul
  63053020119040 (Nat.pow r 9)) (Nat.pow U 6))) (Nat.mul (Nat.mul 53200985725440 (Nat.pow r
  11)) (Nat.pow U 4))) (Nat.mul (Nat.mul 45980851948416 (Nat.pow r 13)) (Nat.pow U 2)))
  (Nat.mul 40472729058762 (Nat.pow r 15))

private def endpointF (r x : Nat) : Nat :=
  Nat.div (Nat.mul 333544 (Nat.sub (Nat.add (Nat.mul 43687870464000 (Nat.pow U 15)) (Nat.mul
  (slopeNumF r) x)) (Nat.add (dropNumF r) (Nat.mul (Nat.mul 627400769536000 (Nat.pow U 14))
  x)))) (Nat.mul (Nat.mul 100000 671088640000000) (Nat.pow U 14))

private def positiveAtF (r a b : Nat) : Nat := minF (endpointF r a) (endpointF r b)

private def positiveF (a b : Nat) : Nat := positiveAtF (maxF a (minF 616400 b)) a b

private def negativeF (l : Nat) : Nat :=
  Nat.div (Nat.mul 217137144 l) 1000000000

def exF (l h : Nat) : Nat :=
  sel (Nat.ble h U) (negativeF l) (sel (Nat.ble U l) (positiveF (Nat.sub l U) (Nat.sub h U))
    (minF (negativeF l) (positiveF (Nat.sub l U) (Nat.sub h U))))

theorem phF_eq (l h : Nat) : phF l h = ph l h := by
  simp only [phF, maxF_eq]
  rfl

private theorem positiveF_eq (a b : Nat) : positiveF a b = positive a b := by
  simp only [positiveF, positiveAtF, maxF_eq, minF_eq]
  rfl

theorem exF_eq (l h : Nat) : exF l h = ex l h := by
  simp only [exF, ble_eq_decide, sel_decide, minF_eq, positiveF_eq]
  rfl

/-! The same bounds in the form that the kernel evaluates directly . -/

private def dkF (k : Nat) : Nat :=
  Nat.add 1000000 (Nat.mul k k)
private def slkF (k : Nat) : Nat :=
  Nat.sub (Nat.mul (Nat.mul 2 (dkF k)) 9349) (Nat.mul 10000 (Nat.mul k k))
private def mkF (k : Nat) : Nat :=
  Nat.mul (Nat.mul (Nat.mul 2 (dkF k)) 651) U
private def pyF (k yh : Nat) : Nat :=
  Nat.add (Nat.mul (slkF k) yh) (Nat.mul (Nat.mul (Nat.mul 10000 U) k) k)

private def cPosF (k yh u : Nat) : Nat :=
  sel (Nat.ble (mkF k) (pyF k yh))
    (Nat.add 1 (Nat.div (Nat.mul U (Nat.sub (pyF k yh) (mkF k))) (Nat.mul (Nat.mul 20000 (dkF k)) u))) 0

private def cNegF (k yh a : Nat) : Nat :=
  sel (Nat.ble (mkF k) (pyF k yh)) 0
    (Nat.div (Nat.mul U (Nat.sub (mkF k) (pyF k yh))) (Nat.mul (Nat.mul 20000 (dkF k)) a))

private def bonusAtF (r k : Nat) : Nat :=
  Nat.div (Nat.mul (Nat.mul 7 (Nat.mul (Nat.mul 2 k) k)) (Nat.sub (Nat.mul U U) (Nat.mul r r)))
  (Nat.mul (Nat.mul 10 (dkF k)) U)

def bonusF (l h k : Nat) : Nat := bonusAtF (maxF (Nat.sub U l) (Nat.sub h U)) k

private def gainAtF (p l u a yh w b vh k : Nat) : Nat :=
  Nat.div (Nat.sub
    (Nat.add (Nat.mul (Nat.mul (Nat.mul 20000000 k) (dkF k)) p) (Nat.mul (Nat.mul (Nat.mul 2 k) k) (Nat.add (Nat.add (Nat.mul (Nat.mul 10000 (dkF k)) (Nat.add (cNegF k yh a) (cNegF k vh b))) (Nat.mul (slkF k) l)) (Nat.mul (Nat.mul (Nat.mul 20000 U) k) k))))
    (Nat.mul (Nat.mul (Nat.mul 2 k) k) (Nat.add (Nat.mul (Nat.mul 10000 (dkF k)) (Nat.add (cPosF k yh u) (cPosF k vh w))) (Nat.mul (Nat.mul 20000 (dkF k)) U))))
    (Nat.mul (Nat.mul 10000 (dkF k)) (dkF k))

def gainF (p l u a yh w b vh k : Nat) : Nat :=
  sel (Nat.beq u 0) 0 (sel (Nat.beq w 0) 0 (sel (Nat.beq k 0) 0 (sel (Nat.ble 270 k) 0
    (gainAtF p l u a yh w b vh k))))

def specLoF (sc : Nat) : Nat :=
  Nat.add (Nat.div (Nat.mul (Nat.mul 401024 U) sc) 250000) (Nat.mul 280000 U)

theorem bonusF_eq (l h k : Nat) : bonusF l h k = bonus l h k := by
  simp only [bonusF, maxF_eq]
  rfl

private theorem cPosF_eq (k yh u : Nat) : cPosF k yh u = cPos k yh u := by
  simp only [cPosF, ble_eq_decide, sel_decide]
  rfl

private theorem cNegF_eq (k yh a : Nat) : cNegF k yh a = cNeg k yh a := by
  simp only [cNegF, ble_eq_decide, sel_decide]
  rfl

theorem gainF_eq (p l u a yh w b vh k : Nat) :
    gainF p l u a yh w b vh k = gain p l u a yh w b vh k := by
  have body : gainAtF p l u a yh w b vh k =
      (20000000*k*dk k*p +
        2*k*k*(10000*dk k*(cNeg k yh a + cNeg k vh b) + slk k * l + 20000*U*k*k) -
        2*k*k*(10000*dk k*(cPos k yh u + cPos k vh w) + 20000*dk k*U)) / (10000*dk k*dk k) := by
    simp only [gainAtF, cPosF_eq, cNegF_eq]
    rfl
  simp only [gainF, gain, body, beq_eq_decide, ble_eq_decide, sel_decide]
  by_cases hu : u = 0
  · rw [ite_eq_left hu, ite_eq_left (by simp [hu])]
  by_cases hw : w = 0
  · rw [ite_eq_right hu, ite_eq_left hw, ite_eq_left (by simp [hw])]
  by_cases hk : k = 0
  · rw [ite_eq_right hu, ite_eq_right hw, ite_eq_left hk, ite_eq_left (by simp [hk])]
  by_cases hl : 270 ≤ k
  · have h : 269 < k := hl
    rw [ite_eq_right hu, ite_eq_right hw, ite_eq_right hk, ite_eq_left hl, ite_eq_left (by simp [h])]
  · have h : k ≤ 269 := by omega
    rw [ite_eq_right hu, ite_eq_right hw, ite_eq_right hk, ite_eq_right hl, ite_eq_right (by simp [hu, hw, hk, h])]
    rfl

theorem specLoF_eq (sc : Nat) : specLoF sc = specLo sc := rfl

private def shareLoF (i j u : Nat) : Nat :=
  Nat.div (Nat.mul (Nat.sub (Nat.mul 189 U) (Nat.mul 89 i)) u) (Nat.sub (Nat.add (Nat.mul 100
  U) 890) (Nat.mul 89 j))

/-- The same bound in the form that the kernel evaluates directly . -/
def tiltLoF (i j k u w : Nat) : Nat := minF (shareLoF i j u) (shareLoF i k w)

theorem tiltLoF_eq (i j k u w : Nat) : tiltLoF i j k u w = tiltLo i j k u w := by
  simp only [tiltLoF, minF_eq]
  rfl

/-- The same product in the form that the kernel evaluates directly . -/
def cutLoF (p sc : Nat) : Nat :=
  Nat.div (Nat.mul (Nat.mul 562976 p) sc) 500000

theorem cutLoF_eq (p sc : Nat) : cutLoF p sc = cutLo p sc := rfl

/-! The six tests of `clearsBox` in the form that the kernel evaluates directly . Each quantity of a tile is a function of the numbers it depends on. Leaves of a
subtree often repeat a tile, and the kernel then computes its quantities once. -/

private def tPos (d f x : Nat) : Nat := Nat.mul (Nat.mul (Nat.mul 2 d) f) x
private def tNeg (d n X : Nat) : Nat := Nat.mul (Nat.mul (Nat.mul 2 d) n) X
private def tCost (d f n : Nat) : Nat := Nat.mul d (Nat.add (Nat.mul f f) (Nat.mul n n))
private def tUp (d f a : Nat) : Nat := Nat.mul (Nat.mul d f) a
private def tDn (d n u : Nat) : Nat := Nat.mul (Nat.mul d n) u
private def tLeast (d f u : Nat) : Nat := Nat.mul (Nat.mul d f) u
private def tMost (d n a : Nat) : Nat := Nat.mul (Nat.mul d n) a
private def tBonus (d l u x n f : Nat) : Nat :=
  Nat.div (Nat.mul (Nat.mul d l) (Nat.pow (Nat.sub (Nat.add (Nat.add u x) n) f) 2)) (Nat.mul 2
  U)
private def tCapAt (d l e bonus : Nat) : Nat :=
  sel (Nat.ble (Nat.mul (Nat.mul 2 l) e) (Nat.mul U U))
    (Nat.div (Nat.mul (Nat.mul d l) (Nat.pow e 2)) (Nat.mul 2 U)) bonus
private def tCap (d l a x n f bonus : Nat) : Nat := tCapAt d l (Nat.sub (Nat.add (Nat.add a x) n) f) bonus
private def tRisk (d l u : Nat) : Nat :=
  Nat.add 1 (Nat.div (Nat.mul (Nat.mul d l) (Nat.pow (Nat.sub U u) 2)) (Nat.mul 4 (Nat.sub U
  l)))

private def clearsT (l pos neg cost up dn least most bonus capBonus risk
    l' pos' neg' cost' up' dn' least' most' bonus' capBonus' risk' D W S Z : Nat) : Bool :=
  band (Nat.ble (Nat.succ l) U) (band (Nat.ble (Nat.succ l') U)
  (band (Nat.ble (Nat.mul 2 (Nat.add most most'))
    (Nat.add (Nat.add (Nat.mul 2 (Nat.add least least')) bonus) bonus'))
  (band (Nat.ble (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add up up') cost) cost') risk) risk')
    (Nat.add (Nat.add (Nat.mul (Nat.add W Z) U) dn) dn'))
  (band (Nat.ble (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul D U) neg) neg') cost) cost')
    (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul W U) pos) pos') capBonus) capBonus'))
  (Nat.ble
    (Nat.add (Nat.add (Nat.add (Nat.add (Nat.add (Nat.mul D U) neg) neg') cost) cost') (Nat.mul 2 (Nat.add up up')))
    (Nat.add (Nat.add (Nat.add (Nat.mul (Nat.add W S) U) pos) pos') (Nat.mul 2 (Nat.add dn dn'))))))))

def clearsF (u a d x X f n l u' a' d' x' X' f' n' l' D W S Z : Nat) : Bool :=
  clearsT l (tPos d f x) (tNeg d n X) (tCost d f n) (tUp d f a)
    (tDn d n u) (tLeast d f u) (tMost d n a) (tBonus d l u x n f)
    (tCap d l a x n f (tBonus d l u x n f)) (tRisk d l u)
    l' (tPos d' f' x') (tNeg d' n' X') (tCost d' f' n') (tUp d' f' a')
    (tDn d' n' u') (tLeast d' f' u') (tMost d' n' a') (tBonus d' l' u' x' n' f')
    (tCap d' l' a' x' n' f' (tBonus d' l' u' x' n' f')) (tRisk d' l' u')
    D W S Z

theorem clearsF_eq (u a d x X f n l u' a' d' x' X' f' n' l' D W S Z : Nat) :
    clearsF u a d x X f n l u' a' d' x' X' f' n' l' D W S Z =
      clearsBox ⟨u,a,d,x,X,f,n,l⟩ ⟨u',a',d',x',X',f',n',l'⟩ D W S Z := by
  simp only [clearsF, clearsT, tPos, tNeg, tCost, tUp, tDn, tLeast, tMost, tBonus, tCap, tCapAt,
    tRisk, clearsBox, Tile.pos, Tile.neg, Tile.cost, Tile.up, Tile.dn, Tile.least, Tile.most,
    Tile.bonus, Tile.capBonus, Tile.risk, band_eq, ble_eq_decide, sel_decide, Bool.and_assoc]
  rfl

def limitF (m x : Nat) : Nat :=
  Nat.rec (motive := fun _ => Nat) U (fun _ _ => Nat.add 1 (Nat.div m x)) x

/-- The first value if f is even, the second otherwise. -/
def evenF (f a b : Nat) : Nat := Nat.rec (motive := fun _ => Nat) a (fun _ _ => b) (Nat.mod f 2)

def valueF (tl th u a yh rl d vh k : Nat) : Nat :=
  (fun g => sel (Nat.beq k 511) (sel (Nat.ble 1300000 tl) (sel (Nat.ble 400000 u)
    (sel (Nat.ble vh 50000) 100000 g) g) g) g)
    (gainF (Nat.add (phF tl th) (bonusF tl th k)) tl u a yh rl d vh k)

def owedF (yl yh vl vh a d : Nat) : Nat :=
  Nat.mul (Nat.sub (Nat.add (debtHiF yl yh a) (debtHiF vl vh d)) 2004000) U

def cutF (tl th yl yh vl vh u a rl d k : Nat) : Nat :=
  cutLoF (tiltLoF th yl vl u rl) (valueF tl th u a yh rl d vh k)

/-- The last test of a leaf that pays the whole price from the matching budget. -/
def plainF (tl th yl yh vl vh u a rl d k : Nat) : Bool :=
  Nat.ble (Nat.sub (owedF yl yh vl vh a d) (cutF tl th yl yh vl vh u a rl d k))
    (Nat.add (Nat.mul U (exF tl th)) (cutF tl th yl yh vl vh u a rl d k))

/-- The triplet test with the two shifts and the two multipliers of the witness. -/
def witnessF (tl th yl yh vl vh u a rl d k f g l l' : Nat) : Bool :=
  clearsF
    u a (lower yl yh) (mid yl yh) (midHi yl yh)
      (evenF f (Nat.div f 2) 0) (evenF f 0 (Nat.div f 2)) l
    rl d (lower vl vh) (mid vl vh) (midHi vl vh)
      (evenF g (Nat.div g 2) 0) (evenF g 0 (Nat.div g 2)) l'
    (Nat.sub (owedF yl yh vl vh a d) (cutF tl th yl yh vl vh u a rl d k))
    (Nat.add (Nat.mul U (exF tl th)) (cutF tl th yl yh vl vh u a rl d k))
    (specLoF (valueF tl th u a yh rl d vh k))
    (Nat.mul (Nat.add (creditLoF yl yh) (creditLoF vl vh)) U)

/-- The last test of a leaf with a triplet witness at each endpoint. -/
def tripletF (tl th yl yh vl vh u a rl d code k : Nat) : Bool :=
  forceN (Nat.mod (Nat.shiftRight code 12) 2097152) fun f =>
  forceN (Nat.mod (Nat.shiftRight code 33) 2097152) fun g =>
  forceN (Nat.mod (Nat.shiftRight code 54) 1048576) fun l =>
  forceN (Nat.mod (Nat.shiftRight code 74) 1048576) (witnessF tl th yl yh vl vh u a rl d k f g l)

/-- The three kinds of leaf. Tag 0 fixes the profile 0. -/
def plainZero (tl th yl yh vl vh u a rl d _code : Nat) : Bool := plainF tl th yl yh vl vh u a rl d 0

def plainAt (tl th yl yh vl vh u a rl d code : Nat) : Bool :=
  forceN (Nat.mod (Nat.shiftRight code 3) 512) (plainF tl th yl yh vl vh u a rl d)

def tripletAt (tl th yl yh vl vh u a rl d code : Nat) : Bool :=
  forceN (Nat.mod (Nat.shiftRight code 3) 512) (tripletF tl th yl yh vl vh u a rl d code)

def tailF (tl th yl yh vl vh u a rl d code : Nat) : Bool :=
  Nat.rec (motive := fun _ => Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) plainZero
    (fun t _ => Nat.rec (motive := fun _ => Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) plainAt
      (fun t _ => Nat.rec (motive := fun _ => Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) tripletAt (fun _ _ => plainAt) t) t)
    (Nat.mod code 8) tl th yl yh vl vh u a rl d code

def narrowF (tl th yl yh vl vh rl code m u a d : Nat) : Bool :=
  bor (Nat.ble (Nat.succ a) u) (bor (Nat.ble (Nat.succ d) rl)
    (bor (Nat.ble (Nat.succ m) (Nat.mul u rl)) (tailF tl th yl yh vl vh u a rl d code)))

def leafF (tl th yl yh vl vh ql qh rl rh code : Nat) : Bool :=
  band (Nat.ble yh U) (band (Nat.ble vh U) (band (Nat.ble th (Nat.mul 2 U))
    (forceN (maxF ql rl) fun u =>
      forceN (minF qh (minF (capF yl yh th) (limitF (Nat.mul yh vh) rl))) fun a =>
      forceN (minF rh (minF a (minF (capF vl vh th) (limitF (Nat.mul yh vh) u))))
        (narrowF tl th yl yh vl vh rl code (Nat.mul yh vh) u a))))

/-- A verifier of the subtrees below a node. -/
abbrev Walk : Type := Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool

def cut3 (ih : Walk) (tl th yl yh vl vh ql qh rl rh p wl wr : Nat) : Bool :=
  band (ih tl p yl yh vl vh ql qh rl rh wl) (ih p th yl yh vl vh ql qh rl rh wr)
def cut4 (ih : Walk) (tl th yl yh vl vh ql qh rl rh p wl wr : Nat) : Bool :=
  band (ih tl th yl p vl vh ql qh rl rh wl) (ih tl th p yh vl vh ql qh rl rh wr)
def cut5 (ih : Walk) (tl th yl yh vl vh ql qh rl rh p wl wr : Nat) : Bool :=
  band (ih tl th yl yh vl p ql qh rl rh wl) (ih tl th yl yh p vh ql qh rl rh wr)
def cut6 (ih : Walk) (tl th yl yh vl vh ql qh rl rh p wl wr : Nat) : Bool :=
  band (ih tl th yl yh vl vh ql p rl rh wl) (ih tl th yl yh vl vh p qh rl rh wr)
def cut7 (ih : Walk) (tl th yl yh vl vh ql qh rl rh p wl wr : Nat) : Bool :=
  band (ih tl th yl yh vl vh ql qh rl p wl) (ih tl th yl yh vl vh ql qh p rh wr)

/-- Read the cut, then split along the axis i+3. Every axis above 6 is read as 7. -/
def splitF (i : Nat) (ih : Walk) (tl th yl yh vl vh ql qh rl rh w : Nat) : Bool :=
  forceN (Nat.mod (Nat.shiftRight w 3) 2097152) fun p =>
    Nat.rec (motive := fun _ => Walk → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) cut3
      (fun i _ => Nat.rec (motive := fun _ => Walk → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) cut4
        (fun i _ => Nat.rec (motive := fun _ => Walk → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) cut5
          (fun i _ => Nat.rec (motive := fun _ => Walk → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Nat → Bool) cut6
            (fun _ _ => cut7) i) i) i) i
      ih tl th yl yh vl vh ql qh rl rh p (Nat.shiftRight w 40)
      (Nat.shiftRight w (Nat.add 40 (Nat.mod (Nat.shiftRight w 24) 65536)))

def leafW (_ih : Walk) (tl th yl yh vl vh ql qh rl rh w : Nat) : Bool := leafF tl th yl yh vl vh ql qh rl rh w

def nodeF (ih : Walk) (tl th yl yh vl vh ql qh rl rh w : Nat) : Bool :=
  Nat.rec (motive := fun _ => Walk → Walk) leafW
    (fun i _ => Nat.rec (motive := fun _ => Walk → Walk) leafW
      (fun i _ => Nat.rec (motive := fun _ => Walk → Walk) leafW (fun i _ => splitF i) i) i)
    (Nat.mod w 8) ih tl th yl yh vl vh ql qh rl rh w

/-- The recursor is applied directly: the kernel then needs one reduction for each level. -/
def checkF (n : Nat) : Walk :=
  Nat.rec (motive := fun _ => Walk) (fun _ _ _ _ _ _ _ _ _ _ _ => false) (fun _ ih => nodeF ih) n

/-- The verifier that the generated files call. It evaluates the ten coordinates of the box
and then follows the tree. -/
def checkFast (n : Nat) (b : Box) (w : Nat) : Bool :=
  forceN b.tl fun tl => forceN b.th fun th => forceN b.yl fun yl => forceN b.yh fun yh =>
  forceN b.vl fun vl => forceN b.vh fun vh => forceN b.ql fun ql => forceN b.qh fun qh =>
  forceN b.rl fun rl => forceN b.rh fun rh => checkF n tl th yl yh vl vh ql qh rl rh w

/-! The quantities of a box that the test of a leaf reads, as functions of the box. -/

private def Box.u (b : Box) := max b.ql b.rl
private def Box.a (b : Box) := min b.qh (min (cap b.yl b.yh b.th) (limit (b.yh*b.vh) b.rl))
private def Box.d (b : Box) := min b.rh
  (min b.a (min (cap b.vl b.vh b.th) (limit (b.yh*b.vh) b.u)))
private def Box.owed (b : Box) := (debtHi b.yl b.yh b.a + debtHi b.vl b.vh b.d - 2004000)*U
private def Box.value (b : Box) (k : Nat) :=
  if k = 511 ∧ 1300000 ≤ b.tl ∧ 400000 ≤ b.u ∧ b.vh ≤ 50000 then 100000
  else gain (ph b.tl b.th + bonus b.tl b.th k) b.tl b.u b.a b.yh b.rl b.d b.vh k
private def Box.cut (b : Box) (k : Nat) := cutLo (tiltLo b.th b.yl b.vl b.u b.rl) (b.value k)
private def Box.cash (b : Box) (k : Nat) := U*ex b.tl b.th + b.cut k
private def Box.due (b : Box) (k : Nat) := b.owed - b.cut k
private def Box.reserve (b : Box) := (creditLo b.yl b.yh + creditLo b.vl b.vh)*U
private def Box.first (b : Box) (code : Nat) :=
  tile b.u b.a b.yl b.yh ((code >>> 12)%2097152) ((code >>> 54)%1048576)
private def Box.second (b : Box) (code : Nat) :=
  tile b.rl b.d b.vl b.vh ((code >>> 33)%2097152) ((code >>> 74)%1048576)

/-- The test of a leaf in terms of these quantities, by unfolding. -/
private theorem leaf_box (b : Box) (code : Nat) : leaf b code =
    (decide (b.yh ≤ U) && decide (b.vh ≤ U) && decide (b.th ≤ 2*U) &&
    (decide (b.a < b.u) || decide (b.d < b.rl) || decide (b.yh*b.vh < b.u*b.rl) ||
      if code % 8 = 2 then
        clearsBox (b.first code) (b.second code)
          (b.due (if code % 8 = 0 then 0 else (code >>> 3) % 512))
          (b.cash (if code % 8 = 0 then 0 else (code >>> 3) % 512))
          (specLo (b.value (if code % 8 = 0 then 0 else (code >>> 3) % 512))) b.reserve
      else decide (b.due (if code % 8 = 0 then 0 else (code >>> 3) % 512) ≤
        b.cash (if code % 8 = 0 then 0 else (code >>> 3) % 512)))) := by rfl

theorem limitF_eq (m x : Nat) : limitF m x = limit m x := by
  cases x <;> simp [limitF, limit]
  rfl

theorem evenF_eq (f a b : Nat) : evenF f a b = if f % 2 = 0 then a else b := by
  unfold evenF
  change Nat.rec (motive := fun _ => Nat) a (fun _ _ => b) (f % 2) = _
  rcases Nat.mod_two_eq_zero_or_one f with h | h <;> rw [h] <;> rfl

private theorem valueF_eq (b : Box) (k : Nat) :
    valueF b.tl b.th b.u b.a b.yh b.rl b.d b.vh k = b.value k := by
  simp only [valueF, Box.value, beq_eq_decide, ble_eq_decide, sel_decide, gainF_eq, phF_eq,
    bonusF_eq]
  by_cases h1 : k = 511 <;> by_cases h2 : 1300000 ≤ b.tl <;> by_cases h3 : 400000 ≤ b.u <;>
    by_cases h4 : b.vh ≤ 50000 <;> simp [h1, h2, h3, h4]

private theorem cutF_eq (b : Box) (k : Nat) :
    cutF b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d k = b.cut k := by
  simp only [cutF, Box.cut, valueF_eq, cutLoF_eq, tiltLoF_eq]

private theorem owedF_eq (b : Box) : owedF b.yl b.yh b.vl b.vh b.a b.d = b.owed := by
  simp only [owedF, debtHiF_eq]
  rfl

private theorem plainF_eq (b : Box) (k : Nat) :
    plainF b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d k = decide (b.due k ≤ b.cash k) := by
  simp only [plainF, cutF_eq, owedF_eq, exF_eq, ble_eq_decide]
  rfl

private theorem tripletF_eq (b : Box) (code k : Nat) :
    tripletF b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code k =
      clearsBox (b.first code) (b.second code) (b.due k) (b.cash k) (specLo (b.value k))
        b.reserve := by
  unfold tripletF
  rw [forceN_eq, forceN_eq, forceN_eq, forceN_eq]
  simp only [witnessF, clearsF_eq, evenF_eq, cutF_eq, owedF_eq, exF_eq, valueF_eq, specLoF_eq,
    creditLoF_eq]
  rfl

private theorem tailF_eq (b : Box) (code : Nat) :
    tailF b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code =
      if code % 8 = 2 then
        clearsBox (b.first code) (b.second code)
          (b.due (if code % 8 = 0 then 0 else (code >>> 3) % 512))
          (b.cash (if code % 8 = 0 then 0 else (code >>> 3) % 512))
          (specLo (b.value (if code % 8 = 0 then 0 else (code >>> 3) % 512))) b.reserve
      else decide (b.due (if code % 8 = 0 then 0 else (code >>> 3) % 512) ≤
        b.cash (if code % 8 = 0 then 0 else (code >>> 3) % 512)) := by
  have hc : code % 8 = 0 ∨ code % 8 = 1 ∨ code % 8 = 2 ∨ code % 8 = (code % 8 - 3) + 3 := by
    omega
  obtain h | h | h | h := hc
  all_goals
    have h' : Nat.mod code 8 = _ := h
    unfold tailF
    rw [h', h]
  · change plainZero b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code = _
    rw [ite_eq_right (show ¬ (0 : Nat) = 2 by decide), ite_eq_left (show (0 : Nat) = 0 from rfl)]
    exact plainF_eq b 0
  · change plainAt b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code = _
    rw [ite_eq_right (show ¬ (1 : Nat) = 2 by decide), ite_eq_right (show ¬ (1 : Nat) = 0 by decide)]
    unfold plainAt
    rw [forceN_eq, plainF_eq]
    rfl
  · change tripletAt b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code = _
    rw [ite_eq_left (show (2 : Nat) = 2 from rfl), ite_eq_right (show ¬ (2 : Nat) = 0 by decide)]
    unfold tripletAt
    rw [forceN_eq, tripletF_eq]
    rfl
  · change plainAt b.tl b.th b.yl b.yh b.vl b.vh b.u b.a b.rl b.d code = _
    rw [ite_eq_right (show ¬ code % 8 - 3 + 3 = 2 by omega),
      ite_eq_right (show ¬ code % 8 - 3 + 3 = 0 by omega)]
    unfold plainAt
    rw [forceN_eq, plainF_eq]
    rfl

theorem leafF_eq (b : Box) (code : Nat) :
    leafF b.tl b.th b.yl b.yh b.vl b.vh b.ql b.qh b.rl b.rh code = leaf b code := by
  have hu : maxF b.ql b.rl = b.u := maxF_eq _ _
  have ha : minF b.qh (minF (capF b.yl b.yh b.th) (limitF (Nat.mul b.yh b.vh) b.rl)) = b.a := by
    simp only [minF_eq, capF_eq, limitF_eq]
    rfl
  have hd : minF b.rh (minF b.a (minF (capF b.vl b.vh b.th) (limitF (Nat.mul b.yh b.vh) b.u))) =
      b.d := by
    simp only [minF_eq, capF_eq, limitF_eq]
    rfl
  unfold leafF
  rw [forceN_eq, hu, forceN_eq, ha, forceN_eq, hd]
  simp only [narrowF, tailF_eq, band_eq, bor_eq, ble_eq_decide, leaf_box, Bool.and_assoc,
    Bool.or_assoc]
  rfl

private theorem nodeF_leaf (ih : Walk) (b : Box) {w : Nat} (h : w % 8 < 3) :
    nodeF ih b.tl b.th b.yl b.yh b.vl b.vh b.ql b.qh b.rl b.rh w = leaf b w := by
  rw [← leafF_eq]
  obtain h | h | h : w % 8 = 0 ∨ w % 8 = 1 ∨ w % 8 = 2 := by omega
  all_goals
    have h' : Nat.mod w 8 = _ := h
    unfold nodeF
    rw [h']
    rfl

private theorem nodeF_split (ih : Walk) (tl th yl yh vl vh ql qh rl rh : Nat) {w i : Nat} (h : w % 8 = i + 3) :
    nodeF ih tl th yl yh vl vh ql qh rl rh w = splitF i ih tl th yl yh vl vh ql qh rl rh w := by
  have h' : Nat.mod w 8 = i + 3 := h
  unfold nodeF
  rw [h']

private theorem and_congr2 {a b c d : Bool} (h1 : a = c) (h2 : b = d) :
    (a && b) = (c && d) := by rw [h1, h2]

theorem checkF_eq (n : Nat) (b : Box) (w : Nat) :
    checkF n b.tl b.th b.yl b.yh b.vl b.vh b.ql b.qh b.rl b.rh w = check n b w := by
  induction n generalizing b w with
  | zero => rfl
  | succ n ih =>
    change nodeF (checkF n) b.tl b.th b.yl b.yh b.vl b.vh b.ql b.qh b.rl b.rh w = _
    have hw := Nat.mod_lt w (by decide : 0 < 8)
    have e : check (n+1) b w = if w % 8 < 3 then leaf b w else
        (check n (leftBox b (w % 8) (w >>> 3 % 2097152)) (w >>> 40) &&
          check n (rightBox b (w % 8) (w >>> 3 % 2097152)) (w >>> (40 + w >>> 24 % 65536))) := rfl
    by_cases h : w % 8 < 3
    · rw [nodeF_leaf _ _ h, e]
      simp only [h, ite_true]
    obtain h3 | h3 | h3 | h3 | h3 :
        w % 8 = 0 + 3 ∨ w % 8 = 1 + 3 ∨ w % 8 = 2 + 3 ∨ w % 8 = 3 + 3 ∨ w % 8 = 4 + 3 := by
      omega
    all_goals
      rw [nodeF_split _ _ _ _ _ _ _ _ _ _ _ h3, e]
      simp only [h, ite_false]
      refine (band_eq _ _).trans (and_congr2 ?_ ?_)
      · rw [← ih (leftBox b (w % 8) (w >>> 3 % 2097152)) (w >>> 40), h3]
        rfl
      · rw [← ih (rightBox b (w % 8) (w >>> 3 % 2097152)) (w >>> (40 + w >>> 24 % 65536)), h3]
        rfl

theorem checkFast_eq (n : Nat) (b : Box) (w : Nat) : checkFast n b w = check n b w :=
  checkF_eq n b w

/-- A subtree accepted by the direct verifier is covered. -/
theorem Cover.fast {b : Box} (n w : Nat) (h : checkFast n b w = true) : Cover b :=
  Cover.verified n w (checkFast_eq n b w ▸ h)

end
end QuantumXY.Refined.Cert
