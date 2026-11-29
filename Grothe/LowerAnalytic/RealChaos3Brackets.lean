import Grothe.LowerAnalytic.RealChaos3Moments
import Grothe.LowerAnalytic.RadialCut

/-!
# Zero-Mean `C¹(ℝ)` Radial Stein and Ornstein–Uhlenbeck Brackets for Real Third Chaos

For `F : MvPolynomial (Fin d) ℝ` in the third Wiener chaos (`Chaos3 F`) with unit variance
`gaussE d (F * F) = 1`, this module constructs globally `C¹(ℝ)` piecewise-polynomial radial test
splines (`CellPoly4`, `evalSpline`, `SplineC1`) and proves that all seven radial Stein and
Ornstein–Uhlenbeck brackets (`rcBr1`, `rcBr2`, `rcBr3`, `rcBr8`, `rcBr4`, `rcBr7`, `rcBr9`) are
integrable under `stdGaussian d` and have expectation identically zero.

Agent-ID: gemini-fc45
-/

set_option warningAsError true

open MeasureTheory MvPolynomial

namespace Grothe.LowerAnalytic

noncomputable section

/-! ### Quartic Cell Polynomials and `C¹(ℝ)` Piecewise Splines -/

/-- Polynomial `c0 + c1 r + c2 r² + c3 r³ + c4 r⁴` of degree at most `4` on a radial cell. -/
structure CellPoly4 where
  c0 : ℝ
  c1 : ℝ
  c2 : ℝ
  c3 : ℝ
  c4 : ℝ

/-- Evaluate `CellPoly4` at `r`. -/
def eval4 (p : CellPoly4) (r : ℝ) : ℝ :=
  p.c0 + p.c1 * r + p.c2 * r ^ 2 + p.c3 * r ^ 3 + p.c4 * r ^ 4

/-- Formal derivative of `CellPoly4` at `r`. -/
def deriv4 (p : CellPoly4) (r : ℝ) : ℝ :=
  p.c1 + 2 * p.c2 * r + 3 * p.c3 * r ^ 2 + 4 * p.c4 * r ^ 3

lemma hasDerivAt_eval4 (p : CellPoly4) (r : ℝ) :
    HasDerivAt (eval4 p) (deriv4 p r) r := by
  unfold eval4 deriv4
  have h0 : HasDerivAt (fun _ : ℝ ↦ p.c0) 0 r := hasDerivAt_const r p.c0
  have h1 : HasDerivAt (fun x : ℝ ↦ p.c1 * x) (p.c1 * 1) r :=
    (hasDerivAt_id' r).const_mul p.c1
  have h2 : HasDerivAt (fun x : ℝ ↦ p.c2 * x ^ 2) (p.c2 * ((2 : ℕ) * r ^ (2 - 1))) r :=
    (hasDerivAt_pow 2 r).const_mul p.c2
  have h3 : HasDerivAt (fun x : ℝ ↦ p.c3 * x ^ 3) (p.c3 * ((3 : ℕ) * r ^ (3 - 1))) r :=
    (hasDerivAt_pow 3 r).const_mul p.c3
  have h4 : HasDerivAt (fun x : ℝ ↦ p.c4 * x ^ 4) (p.c4 * ((4 : ℕ) * r ^ (4 - 1))) r :=
    (hasDerivAt_pow 4 r).const_mul p.c4
  exact ((((h0.add h1).add h2).add h3).add h4).congr_deriv (by push_cast; ring)

lemma continuous_deriv4 (p : CellPoly4) : Continuous (deriv4 p) := by
  unfold deriv4; fun_prop

lemma abs_eval4_le_on (p : CellPoly4) {b r : ℝ} (hr0 : 0 ≤ r) (hrb : r ≤ b) :
    |eval4 p r| ≤ |p.c0| + |p.c1| * b + |p.c2| * b ^ 2 + |p.c3| * b ^ 3 + |p.c4| * b ^ 4 := by
  have hp2 : r ^ 2 ≤ b ^ 2 := pow_le_pow_left₀ hr0 hrb 2
  have hp3 : r ^ 3 ≤ b ^ 3 := pow_le_pow_left₀ hr0 hrb 3
  have hp4 : r ^ 4 ≤ b ^ 4 := pow_le_pow_left₀ hr0 hrb 4
  unfold eval4
  calc
    |p.c0 + p.c1 * r + p.c2 * r ^ 2 + p.c3 * r ^ 3 + p.c4 * r ^ 4|
      ≤ |p.c0 + p.c1 * r + p.c2 * r ^ 2 + p.c3 * r ^ 3| + |p.c4 * r ^ 4| := abs_add_le _ _
    _ ≤ |p.c0 + p.c1 * r + p.c2 * r ^ 2| + |p.c3 * r ^ 3| + |p.c4 * r ^ 4| := by
        linarith [abs_add_le (p.c0 + p.c1 * r + p.c2 * r ^ 2) (p.c3 * r ^ 3)]
    _ ≤ |p.c0 + p.c1 * r| + |p.c2 * r ^ 2| + |p.c3 * r ^ 3| + |p.c4 * r ^ 4| := by
        linarith [abs_add_le (p.c0 + p.c1 * r) (p.c2 * r ^ 2)]
    _ ≤ |p.c0| + |p.c1 * r| + |p.c2 * r ^ 2| + |p.c3 * r ^ 3| + |p.c4 * r ^ 4| := by
        linarith [abs_add_le p.c0 (p.c1 * r)]
    _ = |p.c0| + |p.c1| * r + |p.c2| * r ^ 2 + |p.c3| * r ^ 3 + |p.c4| * r ^ 4 := by
        simp only [abs_mul, abs_of_nonneg hr0, abs_pow]
    _ ≤ |p.c0| + |p.c1| * b + |p.c2| * b ^ 2 + |p.c3| * b ^ 3 + |p.c4| * b ^ 4 := by
        have m1 := mul_le_mul_of_nonneg_left hrb (abs_nonneg p.c1)
        have m2 := mul_le_mul_of_nonneg_left hp2 (abs_nonneg p.c2)
        have m3 := mul_le_mul_of_nonneg_left hp3 (abs_nonneg p.c3)
        have m4 := mul_le_mul_of_nonneg_left hp4 (abs_nonneg p.c4)
        linarith

lemma abs_deriv4_le_on (p : CellPoly4) {b r : ℝ} (hr0 : 0 ≤ r) (hrb : r ≤ b) :
    |deriv4 p r| ≤ |p.c1| + 2 * |p.c2| * b + 3 * |p.c3| * b ^ 2 + 4 * |p.c4| * b ^ 3 := by
  have hp2 : r ^ 2 ≤ b ^ 2 := pow_le_pow_left₀ hr0 hrb 2
  have hp3 : r ^ 3 ≤ b ^ 3 := pow_le_pow_left₀ hr0 hrb 3
  unfold deriv4
  calc
    |p.c1 + 2 * p.c2 * r + 3 * p.c3 * r ^ 2 + 4 * p.c4 * r ^ 3|
      ≤ |p.c1 + 2 * p.c2 * r + 3 * p.c3 * r ^ 2| + |4 * p.c4 * r ^ 3| := abs_add_le _ _
    _ ≤ |p.c1 + 2 * p.c2 * r| + |3 * p.c3 * r ^ 2| + |4 * p.c4 * r ^ 3| := by
        linarith [abs_add_le (p.c1 + 2 * p.c2 * r) (3 * p.c3 * r ^ 2)]
    _ ≤ |p.c1| + |2 * p.c2 * r| + |3 * p.c3 * r ^ 2| + |4 * p.c4 * r ^ 3| := by
        linarith [abs_add_le p.c1 (2 * p.c2 * r)]
    _ = |p.c1| + 2 * |p.c2| * r + 3 * |p.c3| * r ^ 2 + 4 * |p.c4| * r ^ 3 := by
        simp only [abs_mul, abs_of_nonneg hr0, abs_pow]
        norm_num
    _ ≤ |p.c1| + 2 * |p.c2| * b + 3 * |p.c3| * b ^ 2 + 4 * |p.c4| * b ^ 3 := by
        have m1 := mul_le_mul_of_nonneg_left hrb (by positivity : 0 ≤ 2 * |p.c2|)
        have m2 := mul_le_mul_of_nonneg_left hp2 (by positivity : 0 ≤ 3 * |p.c3|)
        have m3 := mul_le_mul_of_nonneg_left hp3 (by positivity : 0 ≤ 4 * |p.c4|)
        linarith

/-- Glue two continuous functions that agree at the cut point `s`. -/
lemma continuous_glue {f g : ℝ → ℝ} (s : ℝ) (hf : Continuous f) (hg : Continuous g)
    (hs : f s = g s) :
    Continuous (fun u ↦ if u < s then f u else g u) := by
  rw [continuous_iff_continuousAt]
  intro u
  rcases lt_trichotomy u s with h | rfl | h
  · refine hf.continuousAt.congr ?_
    filter_upwards [Iio_mem_nhds h] with y hy
    have hy' : y < s := hy
    simp [hy']
  · rw [← continuousWithinAt_univ, ← Set.Iic_union_Ici]
    refine ContinuousWithinAt.union ?_ ?_
    · refine hf.continuousWithinAt.congr (fun y hy ↦ ?_) ?_
      · by_cases hlt : y < u
        · simp [hlt]
        · have heq : y = u := le_antisymm hy (not_lt.mp hlt)
          subst heq; simp [hs]
      · simp [hs]
    · refine hg.continuousWithinAt.congr (fun y hy ↦ ?_) (by simp)
      have hlt : ¬ y < u := not_lt.mpr hy
      simp [hlt]
  · refine hg.continuousAt.congr ?_
    filter_upwards [Ioi_mem_nhds h] with y hy
    have hy' : ¬ y < s := not_lt.mpr (le_of_lt hy)
    simp [hy']

/-- Evaluate a piecewise-quartic spline with affine tail `(t0, t1)` (`t0 + t1 r`). -/
def evalSpline : List (ℝ × CellPoly4) → ℝ × ℝ → ℝ → ℝ
  | [], tail, r => tail.1 + tail.2 * r
  | (b, p) :: rest, tail, r => if r < b then eval4 p r else evalSpline rest tail r

/-- Evaluate the formal derivative of a piecewise-quartic spline. -/
def derivSpline : List (ℝ × CellPoly4) → ℝ × ℝ → ℝ → ℝ
  | [], tail, _ => tail.2
  | (b, p) :: rest, tail, r => if r < b then deriv4 p r else derivSpline rest tail r

/-- First-order `C¹` gluing predicate across strictly increasing knots starting above `a`. -/
def SplineC1 : ℝ → List (ℝ × CellPoly4) → ℝ × ℝ → Prop
  | _, [], _ => True
  | a, (b, p) :: rest, tail =>
      a < b ∧ eval4 p b = evalSpline rest tail b ∧ deriv4 p b = derivSpline rest tail b
        ∧ SplineC1 b rest tail

lemma SplineC1.hasDerivAt : ∀ {a : ℝ} {cells : List (ℝ × CellPoly4)} {tail : ℝ × ℝ},
    SplineC1 a cells tail → ∀ r : ℝ, HasDerivAt (evalSpline cells tail) (derivSpline cells tail r) r
  | _, [], (t0, t1), _, r => by
      simp only [evalSpline, derivSpline]
      have h1 := ((hasDerivAt_id' r).const_mul t1).const_add t0
      rwa [mul_one] at h1
  | _, (b, p) :: rest, tail, ⟨_, hv, hd, hrest⟩, r => by
      simp only [evalSpline, derivSpline]
      exact hasDerivAt_glue b (hasDerivAt_eval4 p) hrest.hasDerivAt hv hd r

lemma SplineC1.continuous_deriv : ∀ {a : ℝ} {cells : List (ℝ × CellPoly4)} {tail : ℝ × ℝ},
    SplineC1 a cells tail → Continuous (derivSpline cells tail)
  | _, [], _, _ => by simp only [derivSpline]; exact continuous_const
  | _, (b, p) :: rest, tail, ⟨_, _, hd, hrest⟩ => by
      simp only [derivSpline]
      exact continuous_glue b (continuous_deriv4 p) hrest.continuous_deriv hd

lemma SplineC1.growth : ∀ {a : ℝ} {cells : List (ℝ × CellPoly4)} {tail : ℝ × ℝ},
    0 ≤ a → SplineC1 a cells tail →
    ∃ M B : ℝ, 0 ≤ M ∧ 0 ≤ B ∧
      (∀ r : ℝ, 0 ≤ r → |evalSpline cells tail r| ≤ M + B * r) ∧
      (∀ r : ℝ, 0 ≤ r → |derivSpline cells tail r| ≤ M)
  | _, [], (t0, t1), _, _ => by
      refine ⟨|t0| + |t1|, |t1|, by positivity, abs_nonneg t1, fun r hr ↦ ?_, fun _ _ ↦ ?_⟩
      · simp only [evalSpline]
        calc
          |t0 + t1 * r| ≤ |t0| + |t1 * r| := abs_add_le _ _
          _ = |t0| + |t1| * r := by rw [abs_mul, abs_of_nonneg hr]
          _ ≤ (|t0| + |t1|) + |t1| * r := by linarith [abs_nonneg t1]
      · simp only [derivSpline]; linarith [abs_nonneg t0]
  | a, (b, p) :: rest, tail, ha0, ⟨hab, _, _, hrest⟩ => by
      have hb0 : 0 ≤ b := ha0.trans hab.le
      obtain ⟨Mr, Br, hMr, hBr, hEr, hDr⟩ := hrest.growth hb0
      let Mp := |p.c0| + |p.c1| * b + |p.c2| * b ^ 2 + |p.c3| * b ^ 3 + |p.c4| * b ^ 4
        + (|p.c1| + 2 * |p.c2| * b + 3 * |p.c3| * b ^ 2 + 4 * |p.c4| * b ^ 3)
      refine ⟨Mp + Mr, Br, by positivity, hBr, fun r hr0 ↦ ?_, fun r hr0 ↦ ?_⟩
      · simp only [evalSpline]
        split_ifs with hlt
        · have hp := abs_eval4_le_on p hr0 hlt.le
          have hMp : |eval4 p r| ≤ Mp := by
            dsimp only [Mp]; linarith [abs_nonneg p.c1, mul_nonneg (abs_nonneg p.c2) hb0,
              mul_nonneg (abs_nonneg p.c3) (sq_nonneg b),
              mul_nonneg (abs_nonneg p.c4) (pow_nonneg hb0 3)]
          have : 0 ≤ Br * r := mul_nonneg hBr hr0
          linarith
        · have hMp0 : 0 ≤ Mp := by dsimp only [Mp]; positivity
          linarith [hEr r hr0]
      · simp only [derivSpline]
        split_ifs with hlt
        · have hp := abs_deriv4_le_on p hr0 hlt.le
          have hMp : |deriv4 p r| ≤ Mp := by
            dsimp only [Mp]; linarith [abs_nonneg p.c0, mul_nonneg (abs_nonneg p.c1) hb0,
              mul_nonneg (abs_nonneg p.c2) (sq_nonneg b),
              mul_nonneg (abs_nonneg p.c3) (pow_nonneg hb0 3),
              mul_nonneg (abs_nonneg p.c4) (pow_nonneg hb0 4)]
          linarith
        · have hMp0 : 0 ≤ Mp := by dsimp only [Mp]; positivity
          linarith [hDr r hr0]

/-- On the head cell `r ≤ b`, `evalSpline` and `derivSpline` agree with `eval4 p` and `deriv4 p`
(including at the right endpoint `r = b` by `SplineC1`). -/
lemma SplineC1.head_eq {a b : ℝ} {p : CellPoly4} {rest : List (ℝ × CellPoly4)} {tail : ℝ × ℝ}
    (hc : SplineC1 a ((b, p) :: rest) tail) {r : ℝ} (hrb : r ≤ b) :
    evalSpline ((b, p) :: rest) tail r = eval4 p r
      ∧ derivSpline ((b, p) :: rest) tail r = deriv4 p r := by
  obtain ⟨_, hv, hd, _⟩ := hc
  simp only [evalSpline, derivSpline]
  rcases hrb.lt_or_eq with hlt | rfl
  · simp [hlt]
  · simp [hv, hd]

/-! ### Odd and Even `C¹(ℝ)` Extensions Across `0` -/

/-- Odd extension `g(y) = sgn(y) G(|y|)` across `0`. -/
def oddExt (G : ℝ → ℝ) (y : ℝ) : ℝ :=
  if y < 0 then -G (-y) else G y

/-- Derivative `g'(y) = φ(|y|)` of `oddExt G`. -/
def oddExt' (phi : ℝ → ℝ) (y : ℝ) : ℝ :=
  if y < 0 then phi (-y) else phi y

lemma oddExt_eq_sign {G : ℝ → ℝ} (hG0 : G 0 = 0) (y : ℝ) :
    oddExt G y = realSign y * G |y| := by
  unfold oddExt realSign
  rcases lt_trichotomy y 0 with hy | rfl | hy
  · have hpos : ¬ (0 < y) := not_lt.mpr hy.le
    simp [hy, hpos, abs_of_neg hy]
  · simp [hG0]
  · have hneg : ¬ (y < 0) := not_lt.mpr hy.le
    simp [hy, hneg, abs_of_pos hy]

lemma mul_oddExt_eq (G : ℝ → ℝ) (y : ℝ) :
    y * oddExt G y = |y| * G |y| := by
  unfold oddExt
  by_cases hy : y < 0
  · simp only [hy, ↓reduceIte, abs_of_neg hy]; ring
  · have hy0 : 0 ≤ y := not_lt.mp hy
    simp only [hy, ↓reduceIte, abs_of_nonneg hy0]

lemma oddExt'_eq (phi : ℝ → ℝ) (y : ℝ) :
    oddExt' phi y = phi |y| := by
  unfold oddExt'
  by_cases hy : y < 0
  · simp [hy, abs_of_neg hy]
  · simp [hy, abs_of_nonneg (not_lt.mp hy)]

lemma hasDerivAt_oddExt {G phi : ℝ → ℝ} (hd : ∀ r, HasDerivAt G (phi r) r) (hG0 : G 0 = 0)
    (y : ℝ) :
    HasDerivAt (oddExt G) (oddExt' phi y) y := by
  have hneg : ∀ u, HasDerivAt (fun z ↦ -G (-z)) (phi (-u)) u := fun u ↦ by
    have h := ((hd (-u)).comp u (hasDerivAt_id' u).neg).neg
    exact h.congr_deriv (by ring)
  exact hasDerivAt_glue 0 hneg hd (by simp [hG0]) (by simp) y

lemma continuous_oddExt' {phi : ℝ → ℝ} (hphi : Continuous phi) :
    Continuous (oddExt' phi) := by
  have heq : oddExt' phi = fun y ↦ phi |y| := funext (oddExt'_eq phi)
  rw [heq]; fun_prop

/-- Even extension `h(y) = H(|y|)` across `0`. -/
def evenExt (H : ℝ → ℝ) (y : ℝ) : ℝ :=
  if y < 0 then H (-y) else H y

/-- Derivative `h'(y) = sgn(y) ψ(|y|)` of `evenExt H`. -/
def evenExt' (psi : ℝ → ℝ) (y : ℝ) : ℝ :=
  if y < 0 then -psi (-y) else psi y

lemma evenExt_eq (H : ℝ → ℝ) (y : ℝ) :
    evenExt H y = H |y| := by
  unfold evenExt
  by_cases hy : y < 0
  · simp [hy, abs_of_neg hy]
  · simp [hy, abs_of_nonneg (not_lt.mp hy)]

lemma evenExt'_eq_sign {psi : ℝ → ℝ} (hpsi0 : psi 0 = 0) (y : ℝ) :
    evenExt' psi y = realSign y * psi |y| := by
  unfold evenExt' realSign
  rcases lt_trichotomy y 0 with hy | rfl | hy
  · have hpos : ¬ (0 < y) := not_lt.mpr hy.le
    simp [hy, hpos, abs_of_neg hy]
  · simp [hpsi0]
  · have hneg : ¬ (y < 0) := not_lt.mpr hy.le
    simp [hy, hneg, abs_of_pos hy]

lemma hasDerivAt_evenExt {H psi : ℝ → ℝ} (hd : ∀ r, HasDerivAt H (psi r) r)
    (hpsi0 : psi 0 = 0) (y : ℝ) :
    HasDerivAt (evenExt H) (evenExt' psi y) y := by
  have hneg : ∀ u, HasDerivAt (fun z ↦ H (-z)) (-psi (-u)) u := fun u ↦ by
    have h := (hd (-u)).comp u (hasDerivAt_id' u).neg
    exact h.congr_deriv (by ring)
  exact hasDerivAt_glue 0 hneg hd (by simp) (by simp [hpsi0]) y

lemma continuous_evenExt' {psi : ℝ → ℝ} (hpsi : Continuous psi) (hpsi0 : psi 0 = 0) :
    Continuous (evenExt' psi) :=
  continuous_glue 0 (by fun_prop) hpsi (by simp [hpsi0])

/-! ### Polynomial Domination and Master Multidimensional Stein / OU Identities -/

lemma integrable_comp_mul_eval {d : ℕ} (F P : MvPolynomial (Fin d) ℝ) {u : ℝ → ℝ}
    (hu : Continuous u) {M B : ℝ} (hM : 0 ≤ M) (hB : 0 ≤ B)
    (hgrow : ∀ y : ℝ, |u y| ≤ M + B * |y|) :
    Integrable (fun x ↦ u (eval x F) * eval x P) (stdGaussian d) := by
  refine integrable_of_abs_le_eval
    ((hu.comp (continuous_eval F)).mul (continuous_eval P)).aestronglyMeasurable
    ((C (M + B) + C B * (F * F)) * (1 + P * P)) fun x ↦ ?_
  have h1 : |u (eval x F)| ≤ M + B + B * eval x F ^ 2 := by
    have habs : |eval x F| ≤ 1 + eval x F ^ 2 := by
      nlinarith [sq_nonneg (|eval x F| - 1), sq_abs (eval x F)]
    calc
      |u (eval x F)| ≤ M + B * |eval x F| := hgrow (eval x F)
      _ ≤ M + B * (1 + eval x F ^ 2) := by
          linarith [mul_le_mul_of_nonneg_left habs hB]
      _ = M + B + B * eval x F ^ 2 := by ring
  have h2 : |eval x P| ≤ 1 + eval x P ^ 2 := by
    nlinarith [sq_nonneg (|eval x P| - 1), sq_abs (eval x P)]
  rw [abs_mul]
  have hmul := mul_le_mul h1 h2 (abs_nonneg _) (by positivity)
  simpa only [map_mul, map_add, eval_C, map_one, sq] using hmul

/-- **Master Ornstein–Uhlenbeck bracket**: for any globally `C¹(ℝ)` function `h` of at most linear
growth with continuous bounded-or-linear derivative `h'` and any polynomial `V`,
`∫ (h'(F) Γ(F, V) + h(F) ouL(V)) dγ = 0`. -/
theorem ouL_comp_ibp {d : ℕ} (F V : MvPolynomial (Fin d) ℝ) {h h' : ℝ → ℝ}
    (hh : ∀ y, HasDerivAt h (h' y) y) (hh'_cont : Continuous h')
    {M B : ℝ} (hM : 0 ≤ M) (hB : 0 ≤ B)
    (h_grow : ∀ y, |h y| ≤ M + B * |y|) (h'_grow : ∀ y, |h' y| ≤ M + B * |y|) :
    ∫ x, (h' (eval x F) * eval x (gam F V) + h (eval x F) * eval x (ouL V)) ∂(stdGaussian d)
      = 0 := by
  have hh_cont : Continuous h := continuous_iff_continuousAt.mpr fun y ↦ (hh y).continuousAt
  have hcoord : ∀ i : Fin d,
      ∫ x, (h' (eval x F) * eval x (pderiv i F * pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) ∂(stdGaussian d)
        = 0 := fun i ↦ by
    let Φ : (Fin d → ℝ) → ℝ := fun x ↦ h (eval x F) * eval x (pderiv i V)
    let D : (Fin d → ℝ) → ℝ := fun x ↦
      h' (eval x F) * eval x (pderiv i F) * eval x (pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V))
    have hΦ : Integrable Φ (stdGaussian d) :=
      integrable_comp_mul_eval F (pderiv i V) hh_cont hM hB h_grow
    have hD1 : Integrable (fun x ↦ h' (eval x F) * eval x (pderiv i F * pderiv i V))
        (stdGaussian d) :=
      integrable_comp_mul_eval F (pderiv i F * pderiv i V) hh'_cont hM hB h'_grow
    have hD2 : Integrable (fun x ↦ h (eval x F) * eval x (pderiv i (pderiv i V)))
        (stdGaussian d) :=
      integrable_comp_mul_eval F (pderiv i (pderiv i V)) hh_cont hM hB h_grow
    have hD : Integrable D (stdGaussian d) := by
      refine (hD1.add hD2).congr (Filter.Eventually.of_forall fun x ↦ ?_)
      simp only [D, Pi.add_apply, map_mul]; ring
    have hxΦ : Integrable (fun x ↦ x i * Φ x) (stdGaussian d) := by
      refine (integrable_comp_mul_eval F (X i * pderiv i V) hh_cont hM hB h_grow).congr
        (Filter.Eventually.of_forall fun x ↦ ?_)
      simp only [Φ, map_mul, eval_X]; ring
    have hslice : ∀ x, HasDerivAt (fun t ↦ Φ (Function.update x i t)) (D x) (x i) := fun x ↦ by
      have hf : HasDerivAt (fun t ↦ h (eval (Function.update x i t) F))
          (h' (eval (Function.update x i (x i)) F)
            * eval (Function.update x i (x i)) (pderiv i F)) (x i) :=
        (hh _).comp (x i) (hasDerivAt_eval_update F x i (x i))
      have hg := hasDerivAt_eval_update (pderiv i V) x i (x i)
      have hmul := hf.mul hg
      rw [Function.update_eq_self] at hmul
      exact hmul
    have hst := stein_coordinate i Φ D hΦ hD hxΦ hslice
    have hsub : ∫ x, (D x - x i * Φ x) ∂(stdGaussian d) = 0 := by
      rw [integral_sub hD hxΦ, hst, sub_self]
    rw [← hsub]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [D, Φ, map_mul, map_sub, eval_X]; ring
  have hint_each : ∀ i ∈ (Finset.univ : Finset (Fin d)),
      Integrable (fun x ↦ h' (eval x F) * eval x (pderiv i F * pderiv i V)
        + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) (stdGaussian d) :=
    fun i _ ↦ (integrable_comp_mul_eval F _ hh'_cont hM hB h'_grow).add
      (integrable_comp_mul_eval F _ hh_cont hM hB h_grow)
  have heq : (fun x ↦ h' (eval x F) * eval x (gam F V) + h (eval x F) * eval x (ouL V))
      = fun x ↦ ∑ i : Fin d, (h' (eval x F) * eval x (pderiv i F * pderiv i V)
          + h (eval x F) * eval x (pderiv i (pderiv i V) - X i * pderiv i V)) := by
    funext x
    simp only [gam, ouL_apply, map_sum, Finset.mul_sum, Finset.sum_add_distrib]
  rw [heq, integral_finsetSum _ hint_each]
  exact Finset.sum_eq_zero fun i _ ↦ hcoord i

/-- **Master radial Stein bracket** for `Chaos3 F`: for any globally `C¹(ℝ)` function `g` with
at most linear growth and any polynomial `Q`,
`∫ (3 τ g'(F) Q - 3 F g(F) Q + g(F) Γ(F, Q)) dγ = 0`. -/
theorem Chaos3.stein_radial_mul {d : ℕ} {F : MvPolynomial (Fin d) ℝ} (hF : Chaos3 F)
    (Q : MvPolynomial (Fin d) ℝ) {g g' : ℝ → ℝ}
    (hg : ∀ y, HasDerivAt g (g' y) y) (hg'_cont : Continuous g')
    {M B : ℝ} (hM : 0 ≤ M) (hB : 0 ≤ B)
    (hg_grow : ∀ y, |g y| ≤ M + B * |y|) (hg'_grow : ∀ y, |g' y| ≤ M + B * |y|) :
    ∫ x, (3 * eval x (rcTau F) * g' (eval x F) * eval x Q
      - 3 * eval x F * g (eval x F) * eval x Q
      + g (eval x F) * eval x (gam F Q)) ∂(stdGaussian d) = 0 := by
  have hg_cont : Continuous g := continuous_iff_continuousAt.mpr fun y ↦ (hg y).continuousAt
  have hcoord : ∀ i : Fin d,
      ∫ x, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))) ∂(stdGaussian d)
        = 0 := fun i ↦ by
    let U : (Fin d → ℝ) → ℝ := fun x ↦ g (eval x F) * eval x (Q * pderiv i F)
    let D : (Fin d → ℝ) → ℝ := fun x ↦
      g' (eval x F) * eval x (pderiv i F) * eval x (Q * pderiv i F)
        + g (eval x F) * eval x (pderiv i (Q * pderiv i F))
    have hU : Integrable U (stdGaussian d) :=
      integrable_comp_mul_eval F (Q * pderiv i F) hg_cont hM hB hg_grow
    have hD1 : Integrable (fun x ↦ g' (eval x F) * eval x (pderiv i F * (Q * pderiv i F)))
        (stdGaussian d) :=
      integrable_comp_mul_eval F _ hg'_cont hM hB hg'_grow
    have hD2 : Integrable (fun x ↦ g (eval x F) * eval x (pderiv i (Q * pderiv i F)))
        (stdGaussian d) :=
      integrable_comp_mul_eval F _ hg_cont hM hB hg_grow
    have hD : Integrable D (stdGaussian d) := by
      refine (hD1.add hD2).congr (Filter.Eventually.of_forall fun x ↦ ?_)
      simp only [D, Pi.add_apply, map_mul]; ring
    have hxU : Integrable (fun x ↦ x i * U x) (stdGaussian d) := by
      refine (integrable_comp_mul_eval F (X i * (Q * pderiv i F)) hg_cont hM hB hg_grow).congr
        (Filter.Eventually.of_forall fun x ↦ ?_)
      simp only [U, map_mul, eval_X]; ring
    have hslice : ∀ x, HasDerivAt (fun t ↦ U (Function.update x i t)) (D x) (x i) := fun x ↦ by
      have hf : HasDerivAt (fun t ↦ g (eval (Function.update x i t) F))
          (g' (eval (Function.update x i (x i)) F)
            * eval (Function.update x i (x i)) (pderiv i F)) (x i) :=
        (hg _).comp (x i) (hasDerivAt_eval_update F x i (x i))
      have hq := hasDerivAt_eval_update (Q * pderiv i F) x i (x i)
      have hmul := hf.mul hq
      rw [Function.update_eq_self] at hmul
      exact hmul
    have hst := stein_coordinate i U D hU hD hxU hslice
    have hsub : ∫ x, (D x - x i * U x) ∂(stdGaussian d) = 0 := by
      rw [integral_sub hD hxU, hst, sub_self]
    rw [← hsub]
    refine integral_congr_ae (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [D, U, pderiv_mul, map_add, map_mul, map_sub, eval_X]
    ring
  have hint_each : ∀ i ∈ (Finset.univ : Finset (Fin d)),
      Integrable (fun x ↦ g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F)))
        (stdGaussian d) := fun i _ ↦
    ((integrable_comp_mul_eval F _ hg'_cont hM hB hg'_grow).add
      (integrable_comp_mul_eval F _ hg_cont hM hB hg_grow)).add
      (integrable_comp_mul_eval F _ hg_cont hM hB hg_grow)
  have heq : (fun x ↦ 3 * eval x (rcTau F) * g' (eval x F) * eval x Q
      - 3 * eval x F * g (eval x F) * eval x Q
      + g (eval x F) * eval x (gam F Q))
      = fun x ↦ ∑ i : Fin d, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
          + g (eval x F) * eval x (pderiv i Q * pderiv i F)
          + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))) := by
    funext x
    have hL : eval x (ouL F) = -3 * eval x F := by
      rw [hF.eig]; simp only [map_neg, map_mul, map_ofNat]; ring
    have htau : 3 * eval x (rcTau F) = eval x (gam F F) := by
      simp only [rcTau, map_mul, eval_C]; ring
    have hmid : (∑ i : Fin d, eval x (pderiv i Q * pderiv i F)) = eval x (gam F Q) := by
      simp only [gam, map_sum, map_mul]
      exact Finset.sum_congr rfl fun i _ ↦ mul_comm _ _
    have hsum : (∑ i : Fin d, (g' (eval x F) * eval x (pderiv i F * pderiv i F * Q)
        + g (eval x F) * eval x (pderiv i Q * pderiv i F)
        + g (eval x F) * eval x (Q * (pderiv i (pderiv i F) - X i * pderiv i F))))
        = g' (eval x F) * (eval x (gam F F) * eval x Q)
          + g (eval x F) * eval x (gam F Q)
          + g (eval x F) * (eval x Q * eval x (ouL F)) := by
      simp only [Finset.sum_add_distrib, ← Finset.mul_sum, hmid]
      simp only [gam, ouL_apply, map_sum, map_mul, ← Finset.sum_mul, ← Finset.mul_sum]
    rw [hsum, hL, ← htau]
    ring
  rw [heq, integral_finsetSum _ hint_each]
  exact Finset.sum_eq_zero fun i _ ↦ hcoord i

/-! ### The Seven Radial Brackets and Their Zero-Expectation Theorems -/

/-- `Br₁(x) = 3 τ(x) φ₁(|F(x)|) - 3 |F(x)| G₁(|F(x)|)`. -/
def rcBr1 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (G1 phi1 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  3 * eval x (rcTau F) * phi1 r - 3 * r * G1 r

/-- `Br₂(x) = (3 τ φ₂(r) - 3 r G₂(r))(τ - 1) + 2 G₂(r) σ_r`. -/
def rcBr2 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (G2 phi2 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  (3 * eval x (rcTau F) * phi2 r - 3 * r * G2 r) * (eval x (rcTau F) - 1)
    + 2 * G2 r * rcSigR F x

/-- `Br₃(x) = (3 τ φ₃(r) - 3 r G₃(r))(η - 1) + 2 G₃(r) ν_r`. -/
def rcBr3 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (G3 phi3 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  (3 * eval x (rcTau F) * phi3 r - 3 * r * G3 r) * (eval x (rcEta F) - 1)
    + 2 * G3 r * rcNuR F x

/-- `Br₈(x) = (3 τ φ₈(r) - 3 r G₈(r))(η - 1)² + 4 G₈(r)(η - 1) ν_r`. -/
def rcBr8 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (G8 phi8 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  (3 * eval x (rcTau F) * phi8 r - 3 * r * G8 r) * (eval x (rcEta F) - 1) ^ 2
    + 4 * G8 r * (eval x (rcEta F) - 1) * rcNuR F x

/-- `Br₄(x) = 2 ψ₄(r) σ_r - 4 H₄(r)(τ - η)`. -/
def rcBr4 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (H4 psi4 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  2 * psi4 r * rcSigR F x - 4 * H4 r * (eval x (rcTau F) - eval x (rcEta F))

/-- `Br₇(x) = 2 ψ₇(r) ν_r - 2 H₇(r)(η - 1)`. -/
def rcBr7 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (H7 psi7 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  2 * psi7 r * rcNuR F x - 2 * H7 r * (eval x (rcEta F) - 1)

/-- `Br₉(x) = 2 ψ₉(r)(η - 1) ν_r + H₉(r)(w_η - 2(η - 1)²)`. -/
def rcBr9 {d : ℕ} (F : MvPolynomial (Fin d) ℝ) (H9 psi9 : ℝ → ℝ) (x : Fin d → ℝ) : ℝ :=
  let r := |eval x F|
  2 * psi9 r * (eval x (rcEta F) - 1) * rcNuR F x
    + H9 r * (eval x (rcWE F) - 2 * (eval x (rcEta F) - 1) ^ 2)

/-- Bundle of regularity hypotheses for an odd radial spline `(G, phi)` (`G(0) = 0`). -/
structure OddRadialSpline (G phi : ℝ → ℝ) : Prop where
  deriv : ∀ r, HasDerivAt G (phi r) r
  cont_phi : Continuous phi
  zero : G 0 = 0
  growth : ∃ M B : ℝ, 0 ≤ M ∧ 0 ≤ B ∧ (∀ r, 0 ≤ r → |G r| ≤ M + B * r)
    ∧ (∀ r, 0 ≤ r → |phi r| ≤ M)

/-- Bundle of regularity hypotheses for an even radial spline `(H, psi)` (`psi(0) = 0`). -/
structure EvenRadialSpline (H psi : ℝ → ℝ) : Prop where
  deriv : ∀ r, HasDerivAt H (psi r) r
  cont_psi : Continuous psi
  zero_psi : psi 0 = 0
  growth : ∃ M B : ℝ, 0 ≤ M ∧ 0 ≤ B ∧ (∀ r, 0 ≤ r → |H r| ≤ M + B * r)
    ∧ (∀ r, 0 ≤ r → |psi r| ≤ M)

lemma OddRadialSpline.of_splineC1 {cells : List (ℝ × CellPoly4)} {tail : ℝ × ℝ}
    (hc : SplineC1 0 cells tail) (h0 : evalSpline cells tail 0 = 0) :
    OddRadialSpline (evalSpline cells tail) (derivSpline cells tail) :=
  ⟨hc.hasDerivAt, hc.continuous_deriv, h0, hc.growth le_rfl⟩

lemma EvenRadialSpline.of_splineC1 {cells : List (ℝ × CellPoly4)} {tail : ℝ × ℝ}
    (hc : SplineC1 0 cells tail) (h0 : derivSpline cells tail 0 = 0) :
    EvenRadialSpline (evalSpline cells tail) (derivSpline cells tail) :=
  ⟨hc.hasDerivAt, hc.continuous_deriv, h0, hc.growth le_rfl⟩

lemma OddRadialSpline.ext_bounds {G phi : ℝ → ℝ} (hS : OddRadialSpline G phi) :
    ∃ M B : ℝ, 0 ≤ M ∧ 0 ≤ B ∧
      (∀ y, |oddExt G y| ≤ M + B * |y|) ∧ (∀ y, |oddExt' phi y| ≤ M + B * |y|) := by
  obtain ⟨M, B, hM, hB, hG, hP⟩ := hS.growth
  refine ⟨M, B, hM, hB, fun y ↦ ?_, fun y ↦ ?_⟩
  · rw [oddExt_eq_sign hS.zero, abs_mul]
    have hs : |realSign y| ≤ 1 := by
      have := realSign_sq_le_one y
      rw [← sq_abs] at this
      nlinarith [abs_nonneg (realSign y)]
    calc
      |realSign y| * |G (|y|)| ≤ 1 * |G (|y|)| := mul_le_mul_of_nonneg_right hs (abs_nonneg _)
      _ = |G (|y|)| := one_mul _
      _ ≤ M + B * |y| := hG |y| (abs_nonneg y)
  · rw [oddExt'_eq]
    have : 0 ≤ B * |y| := mul_nonneg hB (abs_nonneg y)
    linarith [hP |y| (abs_nonneg y)]

lemma EvenRadialSpline.ext_bounds {H psi : ℝ → ℝ} (hS : EvenRadialSpline H psi) :
    ∃ M B : ℝ, 0 ≤ M ∧ 0 ≤ B ∧
      (∀ y, |evenExt H y| ≤ M + B * |y|) ∧ (∀ y, |evenExt' psi y| ≤ M + B * |y|) := by
  obtain ⟨M, B, hM, hB, hH, hP⟩ := hS.growth
  refine ⟨M, B, hM, hB, fun y ↦ ?_, fun y ↦ ?_⟩
  · rw [evenExt_eq]; exact hH |y| (abs_nonneg y)
  · rw [evenExt'_eq_sign hS.zero_psi, abs_mul]
    have hs : |realSign y| ≤ 1 := by
      have := realSign_sq_le_one y
      rw [← sq_abs] at this
      nlinarith [abs_nonneg (realSign y)]
    have : 0 ≤ B * |y| := mul_nonneg hB (abs_nonneg y)
    calc
      |realSign y| * |psi (|y|)| ≤ 1 * |psi (|y|)| := mul_le_mul_of_nonneg_right hs (abs_nonneg _)
      _ = |psi (|y|)| := one_mul _
      _ ≤ M := hP |y| (abs_nonneg y)
      _ ≤ M + B * |y| := by linarith

section brackets

variable {d : ℕ} {F : MvPolynomial (Fin d) ℝ}

lemma integrable_stein_combo (F Q : MvPolynomial (Fin d) ℝ) {g g' : ℝ → ℝ}
    (hg_cont : Continuous g) (hg'_cont : Continuous g')
    {M B : ℝ} (hM : 0 ≤ M) (hB : 0 ≤ B)
    (hg : ∀ y, |g y| ≤ M + B * |y|) (hg' : ∀ y, |g' y| ≤ M + B * |y|) :
    Integrable (fun x ↦
      3 * eval x (rcTau F) * g' (eval x F) * eval x Q
        - 3 * eval x F * g (eval x F) * eval x Q
        + g (eval x F) * eval x (gam F Q)) (stdGaussian d) := by
  have i1 : Integrable (fun x ↦ 3 * eval x (rcTau F) * g' (eval x F) * eval x Q)
      (stdGaussian d) := by
    refine (integrable_comp_mul_eval F (3 * rcTau F * Q) hg'_cont hM hB hg').congr
      (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [map_mul, map_ofNat]; ring
  have i2 : Integrable (fun x ↦ 3 * eval x F * g (eval x F) * eval x Q) (stdGaussian d) := by
    refine (integrable_comp_mul_eval F (3 * F * Q) hg_cont hM hB hg).congr
      (Filter.Eventually.of_forall fun x ↦ ?_)
    simp only [map_mul, map_ofNat]; ring
  have i3 : Integrable (fun x ↦ g (eval x F) * eval x (gam F Q)) (stdGaussian d) :=
    integrable_comp_mul_eval F (gam F Q) hg_cont hM hB hg
  exact (i1.sub i2).add i3

theorem Chaos3.integrable_and_integral_rcBr1 (hF : Chaos3 F) {G1 phi1 : ℝ → ℝ}
    (hS : OddRadialSpline G1 phi1) :
    Integrable (rcBr1 F G1 phi1) (stdGaussian d)
      ∧ ∫ x, rcBr1 F G1 phi1 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hg1, hg1'⟩ := hS.ext_bounds
  have hg_cont : Continuous (oddExt G1) :=
    continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_oddExt hS.deriv hS.zero y).continuousAt
  have hg'_cont : Continuous (oddExt' phi1) := continuous_oddExt' hS.cont_phi
  have heq : rcBr1 F G1 phi1 = fun x ↦
      3 * eval x (rcTau F) * oddExt' phi1 (eval x F) * eval x 1
        - 3 * eval x F * oddExt G1 (eval x F) * eval x 1
        + oddExt G1 (eval x F) * eval x (gam F 1) := by
    funext x
    have hg0 : gam F 1 = 0 := by simp [gam]
    simp only [rcBr1, oddExt'_eq, hg0, map_one, map_zero, mul_one, mul_zero, add_zero]
    rw [mul_assoc 3 (eval x F), mul_oddExt_eq, ← mul_assoc]
  exact ⟨heq ▸ integrable_stein_combo F 1 hg_cont hg'_cont hM hB hg1 hg1',
    heq ▸ hF.stein_radial_mul 1 (hasDerivAt_oddExt hS.deriv hS.zero) hg'_cont hM hB hg1 hg1'⟩

lemma gam_sub_C_right {d : ℕ} (F P : MvPolynomial (Fin d) ℝ) (c : ℝ) :
    gam F (P - C c) = gam F P :=
  Finset.sum_congr rfl fun _ _ ↦ by rw [map_sub, pderiv_C, sub_zero]

theorem Chaos3.integrable_and_integral_rcBr2 (hF : Chaos3 F) {G2 phi2 : ℝ → ℝ}
    (hS : OddRadialSpline G2 phi2) :
    Integrable (rcBr2 F G2 phi2) (stdGaussian d)
      ∧ ∫ x, rcBr2 F G2 phi2 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hg, hg'⟩ := hS.ext_bounds
  have hg_cont : Continuous (oddExt G2) :=
    continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_oddExt hS.deriv hS.zero y).continuousAt
  have hg'_cont : Continuous (oddExt' phi2) := continuous_oddExt' hS.cont_phi
  have hgam : gam F (rcTau F - C 1) = 2 * rcSigPoly F := by
    rw [gam_sub_C_right]; unfold rcSigPoly
    rw [← mul_assoc, two_mul_C_half, one_mul]
  have heq : rcBr2 F G2 phi2 = fun x ↦
      3 * eval x (rcTau F) * oddExt' phi2 (eval x F) * eval x (rcTau F - C 1)
        - 3 * eval x F * oddExt G2 (eval x F) * eval x (rcTau F - C 1)
        + oddExt G2 (eval x F) * eval x (gam F (rcTau F - C 1)) := by
    funext x
    have h1 := mul_oddExt_eq G2 (eval x F)
    have h2 := oddExt_eq_sign hS.zero (eval x F)
    simp only [rcBr2, rcSigR, oddExt'_eq, hgam, map_sub, eval_C, map_mul, map_ofNat]
    rw [mul_assoc 3 (eval x F) (oddExt G2 (eval x F)), h1, h2]; ring
  exact ⟨heq ▸ integrable_stein_combo F (rcTau F - C 1) hg_cont hg'_cont hM hB hg hg',
    heq ▸ hF.stein_radial_mul (rcTau F - C 1)
      (hasDerivAt_oddExt hS.deriv hS.zero) hg'_cont hM hB hg hg'⟩

theorem Chaos3.integrable_and_integral_rcBr3 (hF : Chaos3 F) {G3 phi3 : ℝ → ℝ}
    (hS : OddRadialSpline G3 phi3) :
    Integrable (rcBr3 F G3 phi3) (stdGaussian d)
      ∧ ∫ x, rcBr3 F G3 phi3 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hg, hg'⟩ := hS.ext_bounds
  have hg_cont : Continuous (oddExt G3) :=
    continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_oddExt hS.deriv hS.zero y).continuousAt
  have hg'_cont : Continuous (oddExt' phi3) := continuous_oddExt' hS.cont_phi
  have hgam : gam F (rcEta F - C 1) = 2 * rcNuPoly F := by
    rw [gam_sub_C_right]; unfold rcNuPoly
    rw [← mul_assoc, two_mul_C_half, one_mul]
  have heq : rcBr3 F G3 phi3 = fun x ↦
      3 * eval x (rcTau F) * oddExt' phi3 (eval x F) * eval x (rcEta F - C 1)
        - 3 * eval x F * oddExt G3 (eval x F) * eval x (rcEta F - C 1)
        + oddExt G3 (eval x F) * eval x (gam F (rcEta F - C 1)) := by
    funext x
    have h1 := mul_oddExt_eq G3 (eval x F)
    have h2 := oddExt_eq_sign hS.zero (eval x F)
    simp only [rcBr3, rcNuR, oddExt'_eq, hgam, map_sub, eval_C, map_mul, map_ofNat]
    rw [mul_assoc 3 (eval x F) (oddExt G3 (eval x F)), h1, h2]; ring
  exact ⟨heq ▸ integrable_stein_combo F (rcEta F - C 1) hg_cont hg'_cont hM hB hg hg',
    heq ▸ hF.stein_radial_mul (rcEta F - C 1)
      (hasDerivAt_oddExt hS.deriv hS.zero) hg'_cont hM hB hg hg'⟩

theorem Chaos3.integrable_and_integral_rcBr8 (hF : Chaos3 F) {G8 phi8 : ℝ → ℝ}
    (hS : OddRadialSpline G8 phi8) :
    Integrable (rcBr8 F G8 phi8) (stdGaussian d)
      ∧ ∫ x, rcBr8 F G8 phi8 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hg, hg'⟩ := hS.ext_bounds
  have hg_cont : Continuous (oddExt G8) :=
    continuous_iff_continuousAt.mpr fun y ↦ (hasDerivAt_oddExt hS.deriv hS.zero y).continuousAt
  have hg'_cont : Continuous (oddExt' phi8) := continuous_oddExt' hS.cont_phi
  have hgam : gam F ((rcEta F - C 1) ^ 2) = 4 * (rcEta F - C 1) * rcNuPoly F := by
    have h1 : gam F (rcEta F - C 1) = 2 * rcNuPoly F := by
      rw [gam_sub_C_right]; unfold rcNuPoly
      rw [← mul_assoc, two_mul_C_half, one_mul]
    rw [gam_comm, sq, gam_mul_left, gam_comm _ F, h1]; ring
  have heq : rcBr8 F G8 phi8 = fun x ↦
      3 * eval x (rcTau F) * oddExt' phi8 (eval x F) * eval x ((rcEta F - C 1) ^ 2)
        - 3 * eval x F * oddExt G8 (eval x F) * eval x ((rcEta F - C 1) ^ 2)
        + oddExt G8 (eval x F) * eval x (gam F ((rcEta F - C 1) ^ 2)) := by
    funext x
    have h1 := mul_oddExt_eq G8 (eval x F)
    have h2 := oddExt_eq_sign hS.zero (eval x F)
    simp only [rcBr8, rcNuR, oddExt'_eq, hgam, map_pow, map_sub, eval_C, map_mul, map_ofNat]
    rw [mul_assoc 3 (eval x F) (oddExt G8 (eval x F)), h1, h2]; ring
  exact ⟨heq ▸ integrable_stein_combo F ((rcEta F - C 1) ^ 2) hg_cont hg'_cont hM hB hg hg',
    heq ▸ hF.stein_radial_mul ((rcEta F - C 1) ^ 2)
      (hasDerivAt_oddExt hS.deriv hS.zero) hg'_cont hM hB hg hg'⟩

theorem Chaos3.integrable_and_integral_rcBr4 (hF : Chaos3 F) {H4 psi4 : ℝ → ℝ}
    (hS : EvenRadialSpline H4 psi4) :
    Integrable (rcBr4 F H4 psi4) (stdGaussian d)
      ∧ ∫ x, rcBr4 F H4 psi4 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hh, hh'⟩ := hS.ext_bounds
  have hh_cont : Continuous (evenExt H4) :=
    continuous_iff_continuousAt.mpr fun y ↦
      (hasDerivAt_evenExt hS.deriv hS.zero_psi y).continuousAt
  have hh'_cont : Continuous (evenExt' psi4) := continuous_evenExt' hS.cont_psi hS.zero_psi
  have hgam : gam F (rcTau F) = 2 * rcSigPoly F := by
    unfold rcSigPoly
    have hc : (2 : MvPolynomial (Fin d) ℝ) * C (1 / 2 : ℝ) = 1 := two_mul_C_half
    linear_combination gam F (rcTau F) * (-hc)
  have heq : rcBr4 F H4 psi4 = fun x ↦
      evenExt' psi4 (eval x F) * eval x (gam F (rcTau F))
        + evenExt H4 (eval x F) * eval x (ouL (rcTau F)) := by
    funext x
    have h1 := evenExt'_eq_sign hS.zero_psi (eval x F)
    simp only [rcBr4, rcSigR, evenExt_eq, hgam, hF.ouL_rcTau, map_mul, map_sub, map_ofNat]
    rw [h1]; ring
  have hint : Integrable (rcBr4 F H4 psi4) (stdGaussian d) := by
    rw [heq]
    exact (integrable_comp_mul_eval F _ hh'_cont hM hB hh').add
      (integrable_comp_mul_eval F _ hh_cont hM hB hh)
  exact ⟨hint, heq ▸ ouL_comp_ibp F (rcTau F)
    (hasDerivAt_evenExt hS.deriv hS.zero_psi) hh'_cont hM hB hh hh'⟩

theorem Chaos3.integrable_and_integral_rcBr7 (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {H7 psi7 : ℝ → ℝ} (hS : EvenRadialSpline H7 psi7) :
    Integrable (rcBr7 F H7 psi7) (stdGaussian d)
      ∧ ∫ x, rcBr7 F H7 psi7 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hh, hh'⟩ := hS.ext_bounds
  have hh_cont : Continuous (evenExt H7) :=
    continuous_iff_continuousAt.mpr fun y ↦
      (hasDerivAt_evenExt hS.deriv hS.zero_psi y).continuousAt
  have hh'_cont : Continuous (evenExt' psi7) := continuous_evenExt' hS.cont_psi hS.zero_psi
  have hgam : gam F (rcEta F) = 2 * rcNuPoly F := by
    unfold rcNuPoly
    have hc : (2 : MvPolynomial (Fin d) ℝ) * C (1 / 2 : ℝ) = 1 := two_mul_C_half
    linear_combination gam F (rcEta F) * (-hc)
  have heq : rcBr7 F H7 psi7 = fun x ↦
      evenExt' psi7 (eval x F) * eval x (gam F (rcEta F))
        + evenExt H7 (eval x F) * eval x (ouL (rcEta F)) := by
    funext x
    have h1 := evenExt'_eq_sign hS.zero_psi (eval x F)
    simp only [rcBr7, rcNuR, evenExt_eq, hgam,
      hF.ouL_rcEta (gaussE_isGaussianExpectation d) hF2, map_neg, map_mul, map_sub,
      map_ofNat, eval_C]
    rw [h1]; ring
  have hint : Integrable (rcBr7 F H7 psi7) (stdGaussian d) := by
    rw [heq]
    exact (integrable_comp_mul_eval F _ hh'_cont hM hB hh').add
      (integrable_comp_mul_eval F _ hh_cont hM hB hh)
  exact ⟨hint, heq ▸ ouL_comp_ibp F (rcEta F)
    (hasDerivAt_evenExt hS.deriv hS.zero_psi) hh'_cont hM hB hh hh'⟩

theorem Chaos3.integrable_and_integral_rcBr9 (hF : Chaos3 F) (hF2 : gaussE d (F * F) = 1)
    {H9 psi9 : ℝ → ℝ} (hS : EvenRadialSpline H9 psi9) :
    Integrable (rcBr9 F H9 psi9) (stdGaussian d)
      ∧ ∫ x, rcBr9 F H9 psi9 x ∂(stdGaussian d) = 0 := by
  obtain ⟨M, B, hM, hB, hh, hh'⟩ := hS.ext_bounds
  have hh_cont : Continuous (evenExt H9) :=
    continuous_iff_continuousAt.mpr fun y ↦
      (hasDerivAt_evenExt hS.deriv hS.zero_psi y).continuousAt
  have hh'_cont : Continuous (evenExt' psi9) := continuous_evenExt' hS.cont_psi hS.zero_psi
  let V : MvPolynomial (Fin d) ℝ := C (1 / 2 : ℝ) * (rcEta F - C 1) ^ 2
  have hgam : gam F V = 2 * (rcEta F - C 1) * rcNuPoly F := by
    dsimp only [V]
    have h1 : gam F (rcEta F - C 1) = 2 * rcNuPoly F := by
      rw [gam_sub_C_right]; unfold rcNuPoly
      rw [← mul_assoc, two_mul_C_half, one_mul]
    have h2 : gam F ((rcEta F - C 1) ^ 2) = 4 * (rcEta F - C 1) * rcNuPoly F := by
      rw [gam_comm, sq, gam_mul_left, gam_comm _ F, h1]; ring
    have hc : gam F (C (1 / 2 : ℝ) * (rcEta F - C 1) ^ 2)
        = C (1 / 2 : ℝ) * gam F ((rcEta F - C 1) ^ 2) := by
      rw [gam_comm, gam_mul_left, show gam (C (1 / 2 : ℝ)) F = 0 by simp [gam], mul_zero, add_zero,
        gam_comm]
    have hc4 : C (1 / 2 : ℝ) * (4 : MvPolynomial (Fin d) ℝ) = 2 := by
      rw [show (4 : MvPolynomial (Fin d) ℝ) = C 4 from (map_ofNat C 4).symm,
        show (2 : MvPolynomial (Fin d) ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul]
      norm_num
    rw [hc, h2]
    linear_combination (rcEta F - C 1) * rcNuPoly F * hc4
  have hLV : ouL V = rcWE F - 2 * (rcEta F - C 1) ^ 2 := by
    dsimp only [V]
    rw [ouL_C_mul, hF.ouL_rcEta_sub_one_sq (gaussE_isGaussianExpectation d) hF2]
    have hc1 : C (1 / 2 : ℝ) * (2 : MvPolynomial (Fin d) ℝ) = 1 := by
      rw [mul_comm]; exact two_mul_C_half
    have hc2 : C (1 / 2 : ℝ) * (4 : MvPolynomial (Fin d) ℝ) = 2 := by
      rw [show (4 : MvPolynomial (Fin d) ℝ) = C 4 from (map_ofNat C 4).symm,
        show (2 : MvPolynomial (Fin d) ℝ) = C 2 from (map_ofNat C 2).symm, ← C_mul]
      norm_num
    linear_combination rcWE F * hc1 - (rcEta F - C 1) ^ 2 * hc2
  have heq : rcBr9 F H9 psi9 = fun x ↦
      evenExt' psi9 (eval x F) * eval x (gam F V)
        + evenExt H9 (eval x F) * eval x (ouL V) := by
    funext x
    have h1 := evenExt'_eq_sign hS.zero_psi (eval x F)
    simp only [rcBr9, rcNuR, evenExt_eq, hgam, hLV, map_mul, map_sub, map_pow, map_ofNat, eval_C]
    rw [h1]; ring
  have hint : Integrable (rcBr9 F H9 psi9) (stdGaussian d) := by
    rw [heq]
    exact (integrable_comp_mul_eval F _ hh'_cont hM hB hh').add
      (integrable_comp_mul_eval F _ hh_cont hM hB hh)
  exact ⟨hint, heq ▸ ouL_comp_ibp F V
    (hasDerivAt_evenExt hS.deriv hS.zero_psi) hh'_cont hM hB hh hh'⟩

end brackets

end

end Grothe.LowerAnalytic
