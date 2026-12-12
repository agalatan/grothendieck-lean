# Two quadratic tests down to unit displacement

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

**Theorem.** [The tilted support inequality (1)](TILTED.md) holds for
$q=f(b)$ and $b\ge1$ with all seventeen complex coefficients arbitrary.

The [previous proof](CHORDS.md) gives $b\ge5/4$. On $1\le b\le5/4$
it suffices by [the exterior estimates](TILTED.md) to work on the ball in
(2) with $|\omega|\le1$. We retain the entire mixed matrix and both
terms of the tilt. The remaining hypothesis for the amplitude result
is (1) on the [smaller region](LIFT.md) with $0\le b<15/16$,
$|\omega|<3/4$ and coefficient norm less than $6/5$. **This is open.**

## Two chords for one variable

Put $v=\omega^2$. For each of the two square roots of $D$, take
$x=\sqrt{a^2+l}$ and $y=\sqrt{a^2+h}$. On $l\le v\le h$ with $l\ge0$,
$$
\sqrt{a^2+v}-a\ \ge\
S_a(l,h;v):=\frac v{x+y}+\frac{lh}{(x+a)(y+a)(x+y)} .
$$
Indeed $(x-a)(y-a)=lh/((x+a)(y+a))$ in the [chord identity](CHORDS.md).
Write
$$
S(l,h;v)=.88802S_{.683}(l,h;v)+1.29406S_{.789}(l,h;v).
$$
We prove (1) twice on the entire coefficient ball, replacing $D(\omega)$
first by $S(0,.45^2;v)$ and then by $S(.45^2,1;v)$. For any given point,
choose the test whose interval contains $v$. The other test need not be
a lower bound on $D$ at that point.

Both tests add $.004$ to the coefficient of $\omega^2$. In the second,
the positive intercept is added to $.019q^2$ in the constant entry of
each of the four Bernstein controls. The linear term $qh\Re w$ stays
unchanged, with $h$ here the row vector of (1). All remaining entries
and the Gram enclosure are those of [the single-chord proof](CHORDS.md).

## A cover with independent signs

The two tests may use different weights, projections and partitions.
For either one, let $u$ be the real coefficient vector in (2), and
denote its successive projections by $p_j u$. The checker verifies
$\|p_j\|^2\le16$, so $|p_j u|\le64$. It also verifies the supports
of the first three projections, as listed below.

| Projection | Block | Conjugation | Reversing $\eta$ |
|---|---|---|---|
| 1 | $\Re(\xi,w)$ | $+$ | $+$ |
| 2 | $\Im(\xi,w)$ | $-$ | $+$ |
| 3 | $\Re\eta$ | $+$ | $-$ |

Conjugation includes $z$ and all coefficients, with $q$ real.
Reversing $\eta$ interchanges $W+X+Y$ and $W+X-Y$. Both transformations
preserve the law, the ball and each modified price. We can therefore
make projections 2 and 3 nonnegative simultaneously. We keep **both**
signs of every other projection, including the fourth and fifth.

A test starts without any projection constraints. It can introduce the
next projection by covering $[-64,64]$ with cuts at $-1/2,0,1/2$, using
only the two nonnegative intervals for projections 2 and 3. It can also
bisect a previous interval. Directed arithmetic checks that the stored
centers and radii cover each requested child interval. A split succeeds
only when every child succeeds. The cap is five projections on
$[1,65/64]$ and four thereafter. All remaining directions are free in
the augmented matrix test.

Numerical fitting chooses the order of the axes, the splits and candidate
weights. Acceptance uses the [same directed matrix inequalities](CHORDS.md)
for each of the four controls. Thus induction from the leaves proves
both tests on the whole ball for each closed parameter interval. The
sixteen intervals $[1+j/64,1+(j+1)/64]$, $0\le j<16$, cover $[1,5/4]$.

## Replay

From the repository root with a C++17 compiler supporting directed rounding, run

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_axes.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/axes.py
~~~

[The driver](../../code/overlap-p14-codex-4db8/axes.py) uses the pinned
integrator from the preceding proof and checks contiguity and both counts.
[The cover](../../code/overlap-p14-codex-4db8/axes.cpp) rejects a failed
matrix test or exhausted subdivision budget. The author replay used
1297 accepted boxes in total, including one box per interval on the second
chord. The count can vary with the numerical proposals.

## Lean appendix

Insert the following block immediately before `end TiltedPrice`
in the [preceding Lean appendix](CHORDS.md#lean-appendix).
The lemmas verify the intercept and the passage from two quadratic tests
to $D$. The Gaussian integration and the finite matrix checks remain
external to Lean.

~~~lean
/-- The factorized intercept used by the directed interval arithmetic. -/
noncomputable def secant (a l h v : ℝ) : ℝ :=
  let x := √(a^2+l)
  let y := √(a^2+h)
  v/(x+y) + l*h/((x+a)*(y+a)*(x+y))

theorem secant_eq {a l h v : ℝ} (ha : 0 < a) (hl : 0 ≤ l) (hh : 0 ≤ h) :
    secant a l h v = chord a l h v := by
  have shift (t : ℝ) (ht : 0 ≤ t) : √(a^2+t) - a = t/(√(a^2+t)+a) := by
    rw [eq_div_iff (add_pos_of_nonneg_of_pos (Real.sqrt_nonneg _) ha).ne']
    nlinarith only [Real.sq_sqrt (add_nonneg (sq_nonneg a) ht)]
  unfold chord
  rw [shift l hl, shift h hh]
  simp only [secant, div_eq_mul_inv, mul_inv_rev]
  ring

noncomputable def testLine (l h v : ℝ) : ℝ :=
  0.88802 * secant 0.683 l h v + 1.29406 * secant 0.789 l h v

/-- Two unrestricted quadratic tests imply the original price on |ω| ≤ 1. -/
theorem two_tests {ω U : ℝ} (hω : |ω| ≤ 1)
    (low : U ≤ testLine 0 (0.45^2) (ω^2))
    (high : U ≤ testLine (0.45^2) 1 (ω^2)) : U ≤ price ω := by
  have h {l u : ℝ} (hl : 0 ≤ l) (hu : 0 ≤ u) :
      testLine l u (ω^2) = line l u (ω^2) := by
    unfold testLine line
    rw [secant_eq (by norm_num) hl hu, secant_eq (by norm_num) hl hu]
  rw [h le_rfl (sq_nonneg _)] at low
  rw [h (sq_nonneg _) zero_le_one] at high
  rcases le_total (ω^2) (0.45^2) with hl | hr
  · exact low.trans (line_le le_rfl (sq_nonneg _) hl)
  obtain ⟨hl, hh⟩ := abs_le.mp hω
  exact high.trans (line_le (sq_nonneg _) hr (by
    nlinarith [mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hh)]))

~~~
