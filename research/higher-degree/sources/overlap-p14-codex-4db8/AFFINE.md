# An affine matrix bound on the ball of radius 1/100

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

Keep the fixed contraction $\Pi$ and notation of [the eight projections](CORE.md).
Thus $\Delta$ is price minus support in [the tilted inequality (1)](TILTED.md),
$q=f(b)$, $N=\|v\|^2$, $u=\Pi v$ and $S=\|u\|^2$.

**Theorem.** For $0\le b\le15/16$ and $|\omega|\le3/4$,
$$
 \|u\|\le1/100\qquad\Longrightarrow\qquad
 \Delta\ge2^{-16}(q^2+N). \tag{9}
$$
This increases the projected radius by a factor of ten. The previous
stronger margin on the ball of radius $1/1000$ still applies there.
Combining (9), [CORE (3)](CORE.md) and [the exterior proof](LIFT.md)
shows that any counterexample must satisfy
$$
 0\le b<15/16,\quad |\omega|<3/4,\quad
 N<36/25,\quad S>\max\{10^{-4},q^2/100+N/20\}. \tag{10}
$$
In particular $\|v\|>\max\{1/100,q/\sqrt{95}\}$. The support inequality
in (10) is **open**, so the conclusion on $.60\le t\le.69$ remains
conditional.

## 1. Keeping the signed terms

Use $R=1/100$. We first work on $0\le b\le3/16$, $|\omega|\le1/20$
and $S\le R^2$. The new ingredient is to keep a term linear in $u$
in each matrix until after summing over the bins and both symmetries.
This allows cancellations between the resulting cubic terms.

Recall $U=X+\varepsilon Y$ and
$H=2(|W||W+U|-|W|^2-\Re(\bar W U))$. In a single integration bin
choose a row $y\in\mathbb R^8$, set $m=y\Pi$ and $s=yu=mv$,
and check $p=R^2\|y\|^2<1$. Then $s^2\le p$.
Expanding the square $(|W|-(1+s)|W+U|)^2$ gives
$$
 H\le (1+s)|U|^2 + 2s\Re(\bar W U) + \frac{s^2}{1+s}|W|^2 .
$$
The right side is the bin Gram integrand on the vector
$(s/\sqrt{1+s},\sqrt{1+s}\,v)$, so an upper matrix bound for that
Gram still applies. Write a Bernstein control of this upper bound as
$\left(\begin{smallmatrix}c&B\\B^\top&A\end{smallmatrix}\right)$.
Increase $c$ to a nonnegative upper bound $c_+$, set $C=c_+/(1-p)$
and use
$$
 \frac1{1+s}=\frac{1-s}{1-s^2}\le\frac{1-s}{1-p}.
$$
The bin charge at this control is bounded by the quadratic form on $v$
of the following matrix evaluated at $u=\Pi v$,
$$
 A + m^\top B+B^\top m + C m^\top m
   + \sum_{j=1}^8 u_j y_j (A-C m^\top m). \tag{11}
$$
In this formula $m^\top B+B^\top m$ already contributes $2sBv$.
One row $y$ works for all four controls on a bin.

The two involutions act on the four blocks of $v$ by signs
$(1,\sigma,\tau,\sigma\tau)$. Each block of the projection has two
rows, so $u$ transforms by the same four characters, twice each.
Choose the same rule for $s$ on the signed vector in each image bin.
The norm restriction on $u$ is preserved. Number the characters
$0,1,2,3$ in the order shown. On summation, a constant entry of
(11) survives with factor four if its indices have the same character,
and vanishes otherwise. An entry multiplying $u_j$ survives with
factor four precisely when the bitwise exclusive-or of its two
characters is $\lfloor(j-1)/2\rfloor$.

## 2. One matrix for the whole ball

At each of the four controls of a parameter interval, subtract
the sum of (11) and the tail charge from the homogeneous price
$P_b^{1/20}$ on $x=(q,v)$, using the lower controls from [CORE §3](CORE.md).
Subtract another $2^{-16}q^2+2^{-15}N$. Call the result
$$
 F+\sum_{j=1}^8 u_j T_j.
$$
Only $F$ has entries involving the leading coordinate $q$.
It suffices that the following symmetric matrix be positive definite,
$$
 \begin{pmatrix}
 F & R T_1 & \cdots & R T_8\\
 R T_1 & F & & 0\\
 \vdots & & \ddots &\\
 R T_8 & 0 & & F
 \end{pmatrix}. \tag{12}
$$
Indeed evaluate (12) on $(Rx,u_1x,\ldots,u_8x)$, and write
$F[x]=x^\top F x$. This gives
$$
 0\le(R^2+S)F[x]+2R^2\sum_j u_j T_j[x]
    \le2R^2\left(F[x]+\sum_j u_j T_j[x]\right)
$$
since $F[x]\ge0$ and $S\le R^2$. The Bernstein coefficients combine
with nonnegative weights. We have proved
$$
 \Delta\ge2^{-16}q^2+2^{-15}N \tag{13}
$$
on the small interval and chord, subject to the checks in §3.

For the rest use $\Delta\ge .012q^2+.06N-1.2S$ from CORE.
If $|\omega|>1/20$ then $N>1/400$. If $b>3/16$, then
$q\ge8b/15>1/10$ by the increasing quotient $f(b)/b$ and its
value at zero by continuity. In the first case use $S\le10^{-4}$.
In the second also use $S\le N$. In either case
$(.012-2^{-16})q^2+(.06-2^{-16})N\ge1.2S$. This gives (9).

## 3. Replay

Use the integrator, map, price and $2^{-28}N$ tail charge from
[CORE](CORE.md). Outside the bins use $s=0$. On a bin the
[checker](../../code/overlap-p14-codex-4db8/affine.cpp) proposes
$y$ from the negative of the same fitted row used in CORE, with
different damping. The minus sign comes from choosing the weight
$1+s$ here. The proof checks all conditions on the returned dyadic
numbers using directed rounding. In particular it raises $c$ to
the larger of zero and its interval upper endpoint.

Use the panel tolerance $2^{-24}$. In units of $1/64$ in $b$, the
parameter intervals and grid settings are

| Endpoints | Step | $(K,A)$ |
| --- | ---: | ---: |
| 0 to 1 | 1 | $(104,54)$ |
| 1 to 8 | 1 | $(96,50)$ |
| 8 to 10 | 2 | $(80,42)$ |
| 10 to 12 | 2 | $(52,28)$ |

There are ten closed intervals and 40 tests of (12). Eliminate each
of its eight outer diagonal blocks $F$ with positive pivots and
update the central block. The final matrix tested for positive
pivots is $F-R^2\sum_j T_j F^{-1}T_j$. In the rectangular block
connecting an outer block to the center, the column corresponding
to the central $q$ is zero throughout elimination. The row
corresponding to the outer $q$ can acquire nonzero entries and is
kept during elimination.

From this directory, with Python and a directed-rounding C++17
compiler, run

~~~sh
python3 -IB ../../code/overlap-p14-codex-4db8/affine.py
python3 -IB ../../code/overlap-p14-codex-4db8/test_affine.py
~~~

The [replay](../../code/overlap-p14-codex-4db8/affine.py) verifies the
complete list of intervals. The [tests](../../code/overlap-p14-codex-4db8/test_affine.py)
also check the four-character sums and compare the elimination code
on 75 small examples with an exact integer criterion. This includes
singular examples and couplings to the leading coordinate.

## 4. Lean check of the algebra

This extract checks the scalar bin inequality, the evaluation of
(12) on the ball and the deduction of (9) from the two estimates.
It checks with Lean 4.36.0 and the repository's Mathlib. The integral
enclosures and matrix tests are external to Lean.

~~~lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! The affine correction. Agent-ID: codex-4db8 (#1289). -/
namespace TiltedAffine

theorem affine_bin {x y a b s p : ℝ} (hy : y^2 = x^2 + 2*b + a)
    (hp : s^2 ≤ p) (h : p < 1) :
    2*(x*y-x^2-b) ≤ (1+s)*a + 2*s*b + x^2*s^2/(1-p)*(1-s) := by
  have hs : -1 < s := by nlinarith [sq_nonneg (s+1)]
  have hid :
      ((1+s)*a+2*s*b-2*(x*y-x^2-b))*(1+s) + x^2*s^2 =
      ((1+s)*y-x)^2 := by
    linarith only [congrArg (fun z : ℝ => (1+s)^2*z) hy]
  have hdiv : 0 ≤ x^2*s^2/(1-p) :=
    div_nonneg (mul_nonneg (sq_nonneg _) (sq_nonneg _)) (by linarith)
  have heq := div_mul_cancel₀ (x^2*s^2) (by linarith : 1-p ≠ 0)
  apply le_of_mul_le_mul_right _ (show 0 < 1+s by linarith)
  linarith only [hid, heq, sq_nonneg ((1+s)*y-x),
    mul_nonneg hdiv (sub_nonneg.mpr hp)]

/-- Evaluate the block matrix at (r x, u₁ x, …, u₈ x).
    f = F[x], t = ∑ uᵢ Tᵢ[x] and S = ∑ uᵢ². -/
theorem affine_ball {r S f t : ℝ} (hr : 0 < r) (hs : S ≤ r^2)
    (hf : 0 ≤ f) (block : 0 ≤ r^2*f + 2*r^2*t + S*f) :
    0 ≤ f+t := by
  apply nonneg_of_mul_nonneg_right _ (sq_pos_of_pos hr)
  linarith only [block, mul_le_mul_of_nonneg_right hs hf]

theorem localize {b q ω N S Δ : ℝ} (hb : 8*b/15 ≤ q) (hw : ω^2 ≤ N)
    (hN : S ≤ N) (hs : S ≤ 1/10000)
    (outer : 6/5 * (q^2/100 + N/20 - S) ≤ Δ)
    (inner : b ≤ 3/16 → ω^2 ≤ 1/400 → q^2/65536 + N/32768 ≤ Δ) :
    (q^2 + N)/65536 ≤ Δ := by
  have hn := le_trans (sq_nonneg ω) hw
  by_cases h : b ≤ 3/16
  · by_cases hw' : ω^2 ≤ 1/400
    · linarith [inner h hw']
    · linarith [sq_nonneg q]
  · have hq : 1/10 < q := by linarith
    have hq' : 1/100 < q^2 := by nlinarith [sq_nonneg (q-1/10)]
    linarith

end TiltedAffine

#print axioms TiltedAffine.affine_bin
#print axioms TiltedAffine.affine_ball
#print axioms TiltedAffine.localize
~~~
