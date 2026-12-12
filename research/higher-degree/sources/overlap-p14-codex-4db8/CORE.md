# Eight projections and the zero of the tilted support inequality

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

Write $\Delta$ for the right side minus the left side of
[the tilted support inequality (1)](TILTED.md). Put $q=f(b)$, and
order the real coefficient vector $v$ as in [the chord proof](CHORDS.md).
Its four blocks are $\Re(\xi,w),\Im(\xi,w),\Re\eta,\Im\eta$, with
$\omega$ in place of $\Im\eta_0$. Write $N=\|v\|_2^2$.

**Theorem.** There is a fixed linear map $\Pi:\mathbb R^{34}\to\mathbb R^8$
of norm less than one such that, writing $S=\|\Pi v\|_2^2$, we have
for $0\le b\le15/16$ and $|\omega|\le3/4$
$$
 \Delta\ge \frac65\left(\frac{q^2}{100}+\frac{N}{20}-S\right),\qquad
 S\le10^{-6}\ \Longrightarrow\ \Delta\ge\frac{q^2+N}{4096}. \tag{3}
$$
There is no bound on the other 33 real coefficients in these assertions.
In particular, (1) is strict in the indicated neighborhood except at
$(q,v)=(0,0)$, where equality holds.

Together with [the exterior and adaptive cover](LIFT.md), this forces
every violation of (1) to lie in
$$
 0\le b<15/16,\quad |\omega|<3/4,\quad
 N<36/25,\quad S>\max\{10^{-6},q^2/100+N/20\}. \tag{4}
$$
In particular $\|v\|_2>\max\{1/1000,q/\sqrt{95}\}$. The closure of
(4) is compact and avoids the point of equality. The
[affine estimate](AFFINE.md) improves the threshold for $S$ from
$10^{-6}$ to $10^{-4}$. The remaining inequality is **open**. The projections give necessary conditions on a
violation. One still needs control of the other directions for a
vector satisfying (4).

## 1. The map and two estimates

Use these four matrices divided by 256, one on each successive block,
and concatenate the outputs.
$$
\begin{gathered}
\begin{pmatrix}
-30&-12&0&0&-8&5&199&154\\
-137&-58&9&11&-34&12&-139&146
\end{pmatrix},\qquad
\begin{pmatrix}
-6&-4&5&6&-1&-5&-239&-85\\
-28&-19&24&29&-7&-21&85&-233
\end{pmatrix},\\[4pt]
\begin{pmatrix}
-172&-162&37&70&25&-19&-27&25&1\\
139&-158&10&-55&-25&-7&-76&12&-103
\end{pmatrix},\qquad
\begin{pmatrix}
-193&-143&16&66&30&-9&-24&24&-2\\
124&-180&79&-56&-18&-6&-56&-20&-59
\end{pmatrix}.
\end{gathered}
$$
The diagonal pairs and off-diagonal entries of the four blocks of
$256^2\Pi\Pi^\top$ are respectively
$(64450,64272,-39)$, $(64485,64566,140)$, $(64438,64613,-35)$
and $(64447,64530,-128)$. Subtract or add the absolute off-diagonal
entry to each diagonal to get $.97 I\prec\Pi\Pi^\top\prec I$.

Let $\varepsilon$ be an independent uniform sign, $U=X+\varepsilon Y$
and $d\nu=d\mathbb P(z,\varepsilon)/|W|$. Define the raw quadratic form
$G_b(v)=\int |U|^2\,d\nu$. The left side of (1) integrates
$$
 H=2(|W||W+U|-|W|^2-\Re(\bar W U))
$$
against $\nu$. We have $H\ge0$ by $\Re(\bar W(W+U))\le|W||W+U|$.
For any real number $d$,
$$
 |U-dW|^2-(1+d)H=(|W+U|-(1+d)|W|)^2. \tag{5}
$$
Taking $d=0$ gives the raw comparison $H\le|U|^2$.

Let $P_b^a$ denote the price in (1) with $D(\omega)$ replaced by
the secant in $\omega^2$ between zero and $a^2$. By concavity,
$P_b^a$ is a lower bound when $|\omega|\le a$. Our first matrix
test on $[0,15/16]$ is
$$
 P_b^{3/4}-G_b(v)\ \ge\ .012q^2+.06N-1.2S. \tag{6}
$$
This gives the first assertion of (3). To prove the second, the
difficulty is that (6) can be negative even for arbitrarily small
nonzero $v$. An additive error in a subdivision near zero can
swamp the entire desired margin.

For $b\in[0,1/32]$ we use (5) with $d$ linear in $v$. On each
integration bin choose a row $y\in\mathbb R^8$ and put $m=y\Pi$,
$d=mv$. If $S\le10^{-6}$, then $|d|\le\|y\|_2/1000\le e$,
where $e<1$ is a certified upper bound specific to the bin. Thus
$$
 H\le\frac{|U-(mv)W|^2}{1-e}.
$$
The right hand side is quadratic in $v$. Denote its integral by
$Q_b(v)$, using $m=0$, $e=0$ beyond the last radial bin.
The second matrix test on $[0,1/32]$ is
$$
 P_b^{1/100}-Q_b(v)\ \ge\ 2^{-12}q^2+2^{-11}N. \tag{7}
$$
This suffices for (3) if $|\omega|\le1/100$. In the other cases
either $b>1/32$, so $q\ge b/2>1/64$ by [CHORDS §3](CHORDS.md),
or $N\ge\omega^2>10^{-4}$. Either inequality gives
$$
 (.012-2^{-12})q^2+(.06-2^{-12})N>1.2\cdot10^{-6}.
$$
Use (6) and $S\le10^{-6}$ to finish. This proves (3) subject to
the finite checks below.

## 2. Why eight

There is a matching lower bound for the raw comparison with the
margin $.06N$ in (6). Suppose we replace $1.2S$ there by any
correction depending on $Av$ that vanishes when $Av=0$, with $A$
linear. Even if we allow the true price in place of its secant,
$A$ must have rank at least eight.

Take $b=q=0$. Let $T_0$ be the true price with $D$ replaced by
its tangent as a function of $\omega^2$ at zero, namely
$$
 \left(\frac{.88802}{2\cdot.683}+
       \frac{1.29406}{2\cdot.789}\right)\omega^2 .
$$
This bounds the price from above and makes it homogeneous quadratic.
On the eight-dimensional space supported on the coordinates
$$
 7,8,15,16,17,18,26,27
$$
in one-based indexing, the final matrix check proves
$$
 G_0(v)+.06N-T_0(v)>0\qquad(v\ne0). \tag{8}
$$
In words the coordinates are both complex mixed coefficients and the
first two complex minus coefficients, using the specified scaling of
$\omega$. If the rank were smaller than eight, some nonzero vector
in that space would lie in the kernel of $A$. Scale it down to meet
$|\omega|\le3/4$. The proposed comparison would contradict (8).
This proves optimality for that particular use of $G_b$. The true
integral of $H$ can be strictly smaller than $G_b$, as (5) explains.

## 3. Finite checks

Use [the bin integrator](SUPPORT.md) with the .60 row, the four sign
characters, the columns, the lower bound $.51$ on $|W|/|z+b|$
and the tail charge $2^{-28}N$ of [CHORDS §3](CHORDS.md).
For (6) use fifteen successive closed intervals of length $1/16$
starting at zero, with grid parameters $(K,A)=(36,20)$. For (7) use
one interval $[0,1/32]$ with $(K,A)=(48,26)$. The panel tolerance
is $2^{-22}$. The integrator computes a cubic Bernstein enclosure
for each bin Gram on $(W,U)$ via four-point Gauss–Legendre
quadrature, with a bound on the error in operator norm. We keep
all interval entries and add that bound to every diagonal of each
of the four control matrices.

Write such a matrix as
$$
 \begin{pmatrix} c&B\\ B^\top&M\end{pmatrix}.
$$
For (7) evaluate it on $(-mv,v)$ to obtain
$$
 M-m^\top B-B^\top m+c\,m^\top m .
$$
This includes the error allowance on the first diagonal.
The same $m,e$ work on all four controls of that bin. Conjugation
and the sign flip act on the four blocks of $v$ by signs
$(1,s,t,st)$. The corresponding $d$ on the image bin is $m$ applied
to this signed vector. The norm of its eight outputs under $\Pi$
is unchanged. Thus we multiply the displayed matrix by $4/(1-e)$
and retain only entries within the same block. In (6) take $m=e=0$.

For reproducibility, the rows of the fixed map were found by seeking
two directions in each block to make (6) positive on sampled values
of $b$, followed by orthogonalization and rounding. To find a suitable
$y$ for a bin, start with the row $B/c$ suggested by minimizing
$\int |U-dW|^2\,d\nu$ there. For this proposal only, estimate the
Gram at the midpoint and regularize the denominator. Multiply that
row by the transpose of the block matrix labelled `QS` in the
[checker](../../code/overlap-p14-codex-4db8/core.cpp), divided by
4096. This matrix was fitted using the quadratic approximation to
$\Delta$ near zero. Damp the resulting row or set it to zero. All
these choices are free. The proof uses the resulting dyadic $y$
and checks $e\ge\|y\|_2/1000$, $e<1$ and the complete quadratic
form by directed rounding.

For both upper bounds take the price matrix on $(q,v)$, using
$.019$ in the first position and $h_i/2$ in the mixed entries
against $\Re w_i$. This keeps the linear and quadratic terms
in $q$ exact. Only the two clipped functions in $C(q)$ require
the Bernstein lower bounds in CHORDS §3. Subtract the desired
right side of (6) or (7), the tail charge and the sum of the bin
contributions. Each of the resulting 64 matrices passes interval
symmetric elimination with positive pivots.

For (8) use the endpoint sample at $b=0$ from the local calculation.
Subtract the operator error on the diagonal instead of adding it,
and discard the positive semidefinite tail. Retain the eight
specified coordinates and take the price at $b=0$ with the limiting
secant slope. The lower bound for (8) passes the same pivot test.

From this directory run

~~~sh
python3 -IB ../../code/overlap-p14-codex-4db8/core.py
python3 -IB ../../code/overlap-p14-codex-4db8/test_core.py
~~~

The [replay](../../code/overlap-p14-codex-4db8/core.py) requires a
C++17 compiler with directed rounding. The [regression tests](../../code/overlap-p14-codex-4db8/test_core.py)
check the slab list, the homogeneous price, the row spectrum in
rational arithmetic and a sign sum with a nonzero leading error.

## 4. Lean check of the algebra

This extract checks (5) with its upper bound, the deduction of
(3) and (4) from (6) and (7), the resulting norm restrictions and
the dimension argument given the obstruction. The Gaussian integration
and the interval certificates are external to Lean. The extract
checks with Lean 4.36.0 and the repository's Mathlib.

~~~lean
import Mathlib.LinearAlgebra.Dimension.Constructions
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-! The projected estimate in CORE.md. Agent-ID: codex-4db8 (#1289). -/
namespace TiltedCore

/-- x = |W|, y = |W + U|, a = Re (conj W * U), s = |U|². -/
theorem bin_bound {x y a s d e : ℝ} (hy : y^2 = x^2 + 2*a + s)
    (hr : 0 ≤ x*y - x^2 - a) (hd : -e ≤ d) (he : e < 1) :
    2 * (x*y - x^2 - a) ≤ (s - 2*d*a + d^2*x^2) / (1-e) := by
  apply (le_div_iff₀ (by linarith : 0 < 1-e)).2
  have hid : s - 2*d*a + d^2*x^2 - 2*(x*y - x^2 - a)*(1+d) =
      (y - (1+d)*x)^2 := by
    linarith only [hy]
  linarith only [hid, sq_nonneg (y - (1+d)*x),
    mul_nonneg hr (by linarith : 0 ≤ d+e)]

/-- N = ‖v‖², S = ‖Π v‖², Δ = price minus support. -/
theorem core {b q ω N S Δ : ℝ} (hb : b / 2 ≤ q) (hw : ω^2 ≤ N)
    (outer : 6/5 * (q^2/100 + N/20 - S) ≤ Δ)
    (inner : b ≤ 1/32 → ω^2 ≤ 1/10000 → S ≤ 1/1000000 →
      q^2/4096 + N/2048 ≤ Δ) (hS : S ≤ 1/1000000) :
    (q^2 + N)/4096 ≤ Δ := by
  have hN := le_trans (sq_nonneg ω) hw
  by_cases h : b ≤ 1/32
  · by_cases hw' : ω^2 ≤ 1/10000
    · linarith [inner h hw' hS]
    · linarith [sq_nonneg q]
  · have hq : 1/64 < q := by linarith
    have hq' : 1/4096 < q^2 := by nlinarith [sq_nonneg (q - 1/64)]
    linarith

theorem violation {b q ω N S Δ : ℝ} (hb : b / 2 ≤ q) (hw : ω^2 ≤ N)
    (outer : 6/5 * (q^2/100 + N/20 - S) ≤ Δ)
    (inner : b ≤ 1/32 → ω^2 ≤ 1/10000 → S ≤ 1/1000000 →
      q^2/4096 + N/2048 ≤ Δ) (h : Δ < 0) :
    1/1000000 < S ∧ q^2/100 + N/20 < S := by
  constructor
  · by_contra! hS
    linarith [core hb hw outer inner hS, sq_nonneg ω, sq_nonneg q]
  · linarith

theorem norm_bounds {q N S : ℝ} (h : S ≤ N)
    (bad : 1/1000000 < S ∧ q^2/100 + N/20 < S) :
    1/1000000 < N ∧ q^2/95 < N := by
  obtain ⟨hl, hr⟩ := bad
  constructor <;> linarith

/-- On the eight test coordinates F is the raw Gram plus 3N/50
    less the tangent price. A correction that vanishes on the kernel
    of A must keep A injective on these coordinates. -/
theorem rank_lower {k : ℕ} (A : (Fin 8 → ℝ) →ₗ[ℝ] (Fin k → ℝ))
    (F : (Fin 8 → ℝ) → ℝ) (pos : ∀ x, x ≠ 0 → 0 < F x)
    (bound : ∀ x, A x = 0 → F x ≤ 0) : 8 ≤ k := by
  have inj : Function.Injective A := by
    intro x y heq
    apply sub_eq_zero.mp
    by_contra h
    exact (pos (x-y) h).not_ge (bound (x-y) (by rw [map_sub, heq, sub_self]))
  simpa only [Module.finrank_pi, Fintype.card_fin] using
    LinearMap.finrank_le_finrank_of_injective inj

end TiltedCore

#print axioms TiltedCore.bin_bound
#print axioms TiltedCore.core
#print axioms TiltedCore.violation
#print axioms TiltedCore.norm_bounds
#print axioms TiltedCore.rank_lower
~~~
