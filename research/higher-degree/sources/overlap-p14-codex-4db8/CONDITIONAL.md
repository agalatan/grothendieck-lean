# Reducing P14 to a support inequality in one complex variable

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** The implication below is conditional. The
[Lean appendix](#lean-appendix) proves the sharp clipped-price estimate
locally, outside CI. The entropy comparison and the reduction are research
proofs outside Lean.

We use the notation and scalar estimates of
[the remote cubic proof](https://github.com/agalatan/grothendieck-lean/blob/7e1082e3f377f231fb75dfb8bcb387b186af899c/research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
(RC), the [coupled game](../coupled-p14-codex-4db8/PROOF.md) and
[the quintic law](../quintic-law-codex-4db8/PROOF.md) (QL).
The two remaining linear forms can use the same coordinates as the
remote cubic. We keep their correlation with the cubic in two places.
The available quadratic price changes with the realized size of the
cubic. The first variation is charged against the same entropy deficit
as the six even responses, after averaging out three auxiliary normals.

## 1. The single hypothesis

Use RC §1 at row $0.8400$, including its $L,N,E,F,W$. Define
$$
 G=10^{-3}\begin{pmatrix}410&-83\\90&94\\95&-16\end{pmatrix},
 \quad D_*=\begin{pmatrix}I_2\\G\end{pmatrix},
 \quad M=10^{-4}\begin{pmatrix}2060&1715\\1715&2870\end{pmatrix}.
$$
For $w\in\mathbb C^2$ put $h=D_*w$ and
$$
 U(w)=h_1(T-1)+\bar h_2 z^2/\sqrt2+h_3+h_4 L_2+
       \bar h_5 z^2(T-3)/\sqrt6,\qquad T=|z|^2 .
$$
Here $L_2=(T^2-4T+2)/2$. Use
$$
 s=(.48,.60,.80),\quad c=(.417,.359,.2934),\quad
 d=10^{-4}\begin{pmatrix}1790&4690\\2325&1210\\2440&-210\end{pmatrix},
$$
and let
$$
 C(q,w)=w^*(pI-G^t\operatorname{diag}(1,P,P)G-M)w
        +\sum_{j=1}^3(\min(|q|^2/s_j,1)-c_j)|(dw)_j|^2 .
$$

**Open hypothesis.** For every complex $q$, every $\xi\in\mathbb C^6$,
$\eta\in\mathbb C^9$ and $w\in\mathbb C^2$, put
$X=E\cdot\xi+U(w)$ and $Y=F\cdot\eta$. The required bound is
$$
 \mathbb E_z(|W+X+Y|+|W+X-Y|)
 \ \le\ 2\mathbb E_z|W|+2\mathbb E_z\operatorname{Re}(\bar X\operatorname{ph}W)
       +\xi^*L\xi+\eta^*N\eta+C(q,w).                         \tag{1}
$$
This is one integral against standard circular Gaussian measure on the
complex plane. Taking $w=0$ recovers RC (2).

**Theorem.** If (1) holds, every pair on P14 satisfies
$V<1000/1403-25\cdot10^{-6}$, in every dimension, with no restriction
on any cubic or quintic coefficient. Neither (1) nor the lower bound
$1.403$ is established here.

### Why these prices work

Write $q=\sigma R$ with $R$ any unit circular remote Wick cubic of
bidegree $(2,1)$, $u=\sigma^2\le u_*:=.0676$.
In the notation of RC take $w=(4/5)(A,B)^t$ at the original pair.
The dual identity used for the remote cubic in coupled (2) applies
to these two orthogonal mixed components as well. This gives the first
two terms of $U$ at cost $-p\mathbb E\|w\|^2$ and removes the residual
in RC (1). The last three terms are test defenders for the negative
linear and quintic energies of $k$. Their cost is
$\mathbb E(w^*G^t\operatorname{diag}(1,P,P)Gw)$.
The constant visible factor uses remote order one. The two visible
quartics use remote order one in the fifth chaos and are mutually
orthogonal by their visible charges. They are orthogonal to the
quintic defenders already used in RC, of visible degrees two, three
and five. All five new terms are even in $z$ and contribute on the
plus side of the paired support after the sign change of $z$.

The last sum in $C$ has nonpositive expectation. Indeed, normalize
each nonzero $|(dw)_j|^2$ by its expectation to get a mean-one
exponential $Z$. If $X\ge0$, $\mathbb EX\le m\le s$ and $m>0$, then
$$
 \mathbb E[Z\min(X/s,1)]\le (m/s)(1-\log(m/s)).                \tag{2}
$$
For $t=-\log(m/s)$ bound the integrand by $tX/s+(Z-t)_+$.
The expected positive part is $e^{-t}$. The threshold
$X=s\mathbf1_{\{Z>t\}}$ attains equality among unrestricted couplings.
Apply (2) with $X=|q|^2,m=u_*$ and $s=s_j$. The three upper bounds
are at most the corresponding $c_j$ by the rational check below.

The remaining price is $-\mathbb E(w^*Mw)$. Let $\beta$ represent
the first variation of $U$ in (1) on the real Hilbert space of pairs
of complex remote linear forms, with inner product the real part of
the usual one. Completing the square adds at most
$\|M^{-1/2}\beta\|^2/4$ to RC (3). Here and below a square root in a
norm can equivalently be implemented by a Cholesky factor.

## 2. First variation and the common interpolation

Put $c_*=\sqrt{u/2}$ and first suppose $u>0$.
Use $X=x^2,Y=y^2,T=X+Y$ for the integration coordinates of QL §7.1.
In that notation put $a=A+DX+BY$, $h=D-B$, $R_0=a^2+h^2XY$,
$U_0=(X-Y)a+2hXY$ and $v=Xg^2/R_0$.
The inverse $X(v,Y)$ and $J=\partial X/\partial v$ exist by QL.
Define a row of five profiles by
$$
 K(v)=\int_{\mathbb R}e^{-X-Y}J\frac{g}{R_0}
 \left(a(T-1),U_0/\sqrt2,a,aL_2,U_0(T-3)/\sqrt6\right)\,dy .
$$
Let
$$
 k(v)=K'(v)-uK''(v)+\int_0^1 t^2K'(t^2v)\,dt.                \tag{3}
$$

To see the normalization, average over a uniform angle $\theta$
and write $F_\theta=\sqrt2\operatorname{Re}(e^{-i\theta}R)$.
For a vector of linear tests $B$ put
$H_\theta=\sqrt2\operatorname{Re}(e^{-i\theta}B)$ componentwise.
The derivative against $B$ equals
$$
 2^{-1/2}\mathbb E[\psi(F_\theta)D_* H_\theta],
 \qquad \psi(0)=0,\qquad \psi'(w)=2c_* K(c_*^2w^2).
$$
Indeed, the average of
$\operatorname{Re}(e^{-i\theta}p)\operatorname{sgn}\operatorname{Re}(e^{-i\theta}z)$
is $(2/\pi)\operatorname{Re}(p\overline{\operatorname{ph}z})$.
Rotate the visible Gaussian by $\theta$ and then shift the angle by
$\arg(a+ihxy)$ as in QL. In the shifted coordinates the sign is
that of $xg/\sqrt{R_0}+c_*F_\theta$. Terms odd in $y$ vanish.
The real multipliers of the constant and $z^2$ are
$a/\sqrt{R_0}$ and $U_0/\sqrt{R_0}$ respectively. The normalizing
$\pi$ cancels the plane density. The inverse derivative
$dx/d(xg/\sqrt{R_0})=Jg/\sqrt{R_0}$ gives the stated formula.
The same polynomial bounds as in QL §7.1 justify all derivatives.

Use the original-coordinate lifts of QL §4 at $0<r<1$, with $d=3$.
Write $\mathcal A_r$ for the lifted gradient defect and
$V_r=\sqrt{r/3}\,\mathcal A_r$. To distinguish the auxiliary normals
from the original lift, put
$$
 L_\theta=c_*(F_\theta)_r,\quad
 L'=L_\theta+\sqrt{u(1-r^3)/4}\,Z_1+i\sqrt{u(1+r^3)/4}\,Z_2,
 \quad v=|L'|^2+uZ_3^2/2,
$$
where the three $Z_j$ are independent standard real normals, also
independent of the original lift. Use brackets $[\,\cdot\,]$ for
expectation in these three normals alone.

By the [odd interpolation identity, §2 (4)](../../../conjecture-K/sources/half-tilt-codex-4db8/PROOF.txt),
the first variation against $B$ is
$$
 \frac{u}{2\sqrt2}\operatorname{Re}
 \int_0^1 r\,\mathbb E\left(
 \overline{\mathcal A_r}\,[L'k(v)]D_*(H_\theta)_r\right)\,dr.    \tag{4}
$$
In (4) the outer expectation also integrates the angle. To apply that calculation
componentwise, its density is $K$ and its primitive is
$-\int_0^1K(t^2v)\,dt$ since $\psi(w)=2c_* w\int_0^1K(t^2c_*^2w^2)\,dt$.
Thus subtracting the derivative of the primitive gives the final
term of (3). Its prefactor $c_*^3$ becomes $c_*^2$ on replacing
the auxiliary lift by $L'/c_*$. This derivation uses only smoothness
and polynomial growth and the test being linear. In particular no
independence between $B$ and $R$ is required.

### The six even responses

Keep the six scaled profiles $A_i$ and $W_*$ of RC §3. They are
evaluated at $(v,u)$. In this section $a_i$ denotes a conditional mean. We can use $a_i=[A_i]$ in the projection
inequality because every lifted test and $V_r$ is measurable in the
original lift, $r$ and the angle. Define
$$
 d_0'=a_0,\qquad d_1'=(a_5-.237a_0)/\sqrt{1-.237^2},\qquad
 C=\begin{pmatrix}.917&-.004\\-.217&-.720\\-.156&-.640\\-.268&-.221\end{pmatrix}.
$$
For each block $I$ in $\{1\},\{2\},\{3,4\}$ put
$e_I=a_I-C_I d'$, using the corresponding rows. Set
$$
 \mathcal B(a)=\|d'\|^2+\sum_I e_I^t(I-C_I C_I^t)^{-1}e_I.
$$
The three matrices are positive definite, checked by the pivots in
the replay. In the vector of six fields consisting of $d'$ and
$(I-C_IC_I^t)^{-1/2}e_I$, each of $a_0,a_5$ is recovered by a unit
row. Each remaining block is recovered by a matrix with orthonormal
rows, since $C_IC_I^t+(I-C_IC_I^t)=I$. Apply the corresponding
contraction after projecting each field times $V_r$ onto its block
space. These five spaces are mutually orthogonal by QL (9) and RC
§3, so Bessel bounds the sum of squared projections by the integral
of $|V_r|^2\mathcal B(a)$. In particular the opposite charges sharing
one space use a single two-row contraction.

Consequently RC (3) is bounded by
$$
 \frac{u^2}{4}\int_0^1\mathbb E\left[|V_r|^2
             (\mathcal B(a)-[W_*])\right]\,dr .
$$
This uses the signed identities before passing to the one-dimensional
deficit measure. Define
$$
 S=[W_*]+.001-\mathcal B(a),\qquad
 R_*=\frac{3\|[L'k(v)]D_* M^{-1/2}\|^2}{16S}.
$$
We prove $S>0$ in §4. By (4) and Cauchy–Schwarz, testing with
$M^{-1/2}B$ for $\|B\|=1$ gives
$$
 \frac{\|M^{-1/2}\beta\|^2}{u^2}\le
 \left(\int_0^1\mathbb E[|V_r|^2 S]\,dr\right)
 \sup_{\|B\|=1}2\int_0^1 r\mathbb E[\|(H_\theta)_r\|^2 R_*]\,dr .
$$
The next section bounds the supremum by one. Thus the combined
cost above the Gaussian baseline is at most $.001\chi u^2/16$
by $\int\mathbb E|V_r|^2\,dr=\chi/4$. For $u=0$ the linear response
vanishes by symmetry, and the even differences vanish as in RC.
Apply the same Gaussian baseline and amplitude interpolation as in
RC §5, using (1) at the interpolation nodes and holding the original
attacks fixed before choosing the defenders. This proves the theorem.

## 3. Paying for the correlation with a mixed test

The certified bound is $R_*\le B(x)$ for $x=|L_\theta|^2$, with $B$
the minimum of five affine functions. Their slopes in order are
$(31,10,4,.58,0)$. Here are their intercepts in thousandths.

| Range | Intercepts |
|---|---|
| $u\le .04$ | 310, 600, 760, 940, 5000 |
| $.04<u\le u_*$ and $r\le .8$ | 165, 490, 695, 895, 5000 |
| $.04<u\le u_*$ and $r>.8$ | 210, 560, 780, 980, 5000 |

It suffices by homogeneity and addition to consider one normalized
complex linear test. At fixed original coordinates $x$ and
$|(H_\theta)_r|^2$ are squared moduli of linear combinations of
$\cos\theta,\sin\theta$. Each has just a second harmonic, of amplitude
at most its constant term. Denote their respective angular means by
$x_0,Z$. Their angular product average is at most $3Z x_0/2$ by
orthogonality of sines and cosines. Since $B$ is increasing and
concave, weighted Jensen gives
$$
 \mathbb E_\theta |(H_\theta)_r|^2 B(x)\le Z B(3x_0/2).
$$
When $Z=0$ both sides vanish. The lift isometry gives $\mathbb E x_0=u/2$.
The two real coordinates of a normalized complex Gaussian linear
form, scaled by $\sqrt2$, are independent standard normals. After
lifting, their real part has squared scale $(1+r)/2$ and the new
imaginary part has squared scale $(1-r)/2$. Averaging over the angle,
$Z$ is therefore a convex combination with those weights of two
mean-one exponentials. In particular
$\mathbb E(Z-t)_+\le e^{-t}$ for $t\ge0$ by convexity.

For slopes $m_i>0$ on successive finite intervals of lengths $\ell_i$,
bound each segment's contribution to $Z B(y)$ by
$\lambda$ times the length used plus $m_i\ell_i(Z-\lambda/m_i)_+$.
The total length used is at most $y$. Hence
$$
 \mathbb E[Z B(3x_0/2)]
 \le B(0)+3\lambda u/4+\sum_i m_i\ell_i e^{-\lambda/m_i}.
$$
With $\lambda=4.7$ in the first case and $3.6$ in the others,
the three bounds are below $.933,.953,1.036$, respectively. The
last two have weights $16/25,9/25$ under $2r\,dr$, giving less than
$.983$ together. The Python check uses exact rational arithmetic
and reciprocals of positive Taylor sums for these exponential bounds
and for (2).

## 4. Certifying the conditional profiles

The replay verifies the five-line envelopes, including the region near $x=0$ where the odd terms compete most strongly with the even projections. Its largest certified angular budget is below $.983$. First represent the scalar functions by
finite sums of exponentials with uniform errors. Gaussian integration
of each exponential is explicit. The second step checks the resulting
inequality on four bounded real parameters and controls the exterior.

### Univariate comparison

The [transform data](../../code/overlap-p14-codex-4db8/transforms.txt)
are 33 rows of integers scaled by $10^{-11}$. Each row gives the
positive rate $t$ followed by 21 coefficients of $e^{-tv}$.
These are candidate coefficients from regularized least squares
on geometric grids. The checker verifies the given integers directly.
No accuracy guarantee from the fit or its sampling grid is needed.

Use the following columns in order.

* At each of $u=0,u_*$ take nine profiles. The first is $W_*$ using
  the centers of the offset intervals in RC §5. The next six are
  $A^t L_B$ where $L_B L_B^t$ is the matrix of $\mathcal B$.
  The last two are $\sqrt{3/16}\, k D_* L_M^{-t}$ with $M=L_M L_M^t$.
  Both factors are lower triangular with positive diagonal.
* The remaining three columns are $.003D_0,.00105D_2,.0009D_5$
  with $D_i$ from RC §3. They multiply independent offsets in
  $[-1,1]$ in the enclosure of $W_*$. All dependence of the
  unaveraged functions on $u$ is affine at fixed offsets.

Write $P(v)$ for a fitted column. For the two odd columns the
checker applies $2v\partial_v+3$ to both the target and $P$.
Indeed, under this operator the integral in (3) becomes $K'(v)$
by integrating $\partial_t(t^3K'(t^2v))$ from zero to one.
Thus it suffices to evaluate
$$
 4K'(v)+(2v-3u)K''(v)-2uvK'''(v)
$$
with the same matrix multipliers. The check bounds the absolute
residual of this differential equation by $.002/\sqrt{1+v}$.
The error of the original column is at most $.001/\sqrt{1+v}$.
To see this, the latter barrier has image at least
$.002/\sqrt{1+v}$ under the operator. Multiply each of the two
differential inequalities by $\sqrt v/2$ and integrate from zero.
The boundary terms vanish by boundedness.

Here is how the [C++ replay](../../code/overlap-p14-codex-4db8/conditional.cpp)
checks those residuals. It uses H8GEN's outward-rounded intervals.
For $0\le v\le65536$ integrate in $0\le y\le12$ with the factor two
from symmetry. On each rectangle enclose the monotone inverse by
bisection, retaining only certified lower and upper endpoints.
For the implicit equation $X g^2-vR_0=0$, the Taylor coefficient
of $X$ of any positive total order enters with multiplier
$\partial_X(Xg^2-vR_0)>0$, checked on the rectangle. Set that
coefficient to zero, evaluate the remaining residual, negate and
divide by the multiplier. This computes all coefficients through
order eight in $(v,y)$. Differentiation gives $J=X_v$ through order
seven, enough for three further derivatives in $v$ and a fourth
order remainder.

For each required derivative integrate the Taylor polynomial of
total degree three about the rectangle midpoint. The terms of total
degree four use coefficients on the entire rectangle by Taylor's
theorem on line segments. A power of $y-y_{\rm mid}$ of degree $b$
has average absolute value $h^b/(b+1)$ for panel half-width $h$.
Odd powers cancel in the polynomial, and use this absolute bound in
the remainder. The resulting enclosure in $v$ has three polynomial
degrees and an interval coefficient of degree four. When multiplying
by $v$, the highest coefficient becomes the previous cubic coefficient
plus the previous fourth coefficient times the whole $v$ interval.
Subtract the transform expansion with its own fourth-order remainder
before evaluating the difference.

For completeness, write each of the twelve original integrands,
without the symmetry factor, as $e^{-T}f_0/H_0$, $H_0=R_0^2/J$.
Successive derivatives have numerators and denominators
$$
 f_{j+1}=R_0^2\big(H_0(\partial_X f_j-f_j)-(2j+1)f_j\partial_X H_0\big),
 \qquad e^{-T}f_j/H_0^{2j+1}.
$$
The [Python check](../../code/overlap-p14-codex-4db8/conditional.py)
bounds these derivatives through order three, multiplied by $(1+v)^2$,
by $10^{14}e^{-T/2}$. Clear $R_0^2H_0^7$ and compare both signs
coefficientwise with the degree-eighteen Taylor sum of $e^{T/2}$.
For $|y|\ge12$ or $v\ge65536$ we have $T\ge144$, since otherwise
$g/(A+BT)<20$ and $v<57600$. Thus the integrated tail per weighted
derivative is at most $10^{14}e^{-64}\sqrt{18\pi}<10^{-12}$.
This also covers the factor $\sqrt{1+v}$ in the odd residuals,
since the only other multipliers have degree at most one in $v$.
The checker propagates the tail through all linear combinations,
and on the outer $v$ interval uses monotonicity of
$(3+2tv)\sqrt{1+v}\,e^{-tv}$.

### Gaussian integration and the last four variables

Let $\lambda=(u(1-r^3)/4,u(1+r^3)/4,u/2)$ and let
$d=(\operatorname{Re}L_\theta)^2/x$ when $x>0$, arbitrary in $[0,1]$
otherwise. Completing squares with $p_i=(1+2t\lambda_i)^{-1}$ gives
$$
 H_t=[e^{-tv}]=\sqrt{p_1p_2p_3}\exp(-tx(dp_1+(1-d)p_2)),\qquad
 [L'e^{-tv}]=H_t(p_1\operatorname{Re}L_\theta+i p_2\operatorname{Im}L_\theta).
$$
These formulas include zero variances. Write $w,a,e$ for the fitted
conditional scalar, six transformed even means and three offset means.
Let $f,g$ be the two-vectors of fitted odd coefficients multiplying
the real and imaginary parts of $L_\theta$ and
$Q=d\|f\|^2+(1-d)\|g\|^2$. The total scalar error, including all
three offset errors, is below $.0001$. Each even error is below
$.00026$. Since $|L'|\le\sqrt v$, the norm of the error of the
complex odd pair is at most $\sqrt2\cdot .001<.00143$.
Thus for each active line $b+mx$ of §3 we check strict positivity of
$$
 w+.0009-\sum_j|e_j|-\sum_i(|a_i|+.00026)^2
            -\frac{(\sqrt{xQ}+.00143)^2}{b+mx}.
$$
This proves $S>0$ and $R_*<B(x)$ simultaneously.

The four parameters are $x,u/u_*,r^3,d$. On each box enclose all
first derivatives by interval differentiation of the displayed
Gaussian formulas. Intersect the interval ranges of the means with
their mean-value enclosures about the center. Apply the mean value
theorem again to $w-\sum a_i^2-xQ/(b+mx)$, using
$(x/(b+mx))'=b/(b+mx)^2$. Subtract the remaining error and offset
terms over the entire box. Failed boxes are bisected. Adjacent line
domains overlap at enclosures of the rational intersections. For
$x\ge2048$, both the exponentials with rates $t/(1+tu_*)$ and their
products with $\sqrt x$ are decreasing. The triangle inequality
bounds each fitted mean, including the $\sqrt x$ factor on the
odd coefficients, by $2^{-14}$. The final constant line then suffices.

### Replay

Use Python with python-flint and a C++17 compiler supporting directed
rounding. Run from the repository root.

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB conditional.py
c++ -O3 -std=c++17 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror conditional.cpp -o /tmp/p14-conditional
/tmp/p14-conditional
~~~

Both replays are required. The C++ replay checks the conditional
inequalities and the bounds on the fitted profiles. The Python replay
checks the omitted tails, clipped prices and angular budgets.
The transform table is the entire numerical input in addition to
the fixed row and the rational constants in this note.

## Lean appendix

The following Mathlib snippet proves (2), its exponential tail integral
and attainment. CI does not check this research appendix.
To check it from the root of a configured Lean worktree, run

~~~sh
proof=$(mktemp -d)/PriceCap.lean
sed -n '/^~~~lean$/,/^~~~$/p' research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md | sed '1d;$d' > "$proof"
lake env lean "$proof"
~~~

~~~lean
import Mathlib.MeasureTheory.Integral.Layercake
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Tactic.Linarith

/-! Mixed prices for a complex Gaussian linear form. Agent-ID: codex-4db8, #1273. -/
namespace P14
open MeasureTheory Real
variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsFiniteMeasure μ]
  {W X : Ω → ℝ} {a s m : ℝ}

/-- The integrated tail of the squared modulus of a standard circular Gaussian. -/
theorem expExcess (hW : Integrable W μ)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t)) (ha : 0 ≤ a) :
    ∫ ω, max (W ω - a) 0 ∂μ = exp (-a) := by
  have hi : Integrable (fun ω ↦ max (W ω - a) 0) μ :=
    (hW.sub (integrable_const a)).pos_part
  rw [hi.integral_eq_integral_meas_lt (ae_of_all _ fun _ ↦ le_max_right _ _)]
  calc
    _ = ∫ t : ℝ in Set.Ioi 0, exp (-a) * exp (-t) := by
      refine setIntegral_congr_fun measurableSet_Ioi fun t ht ↦ ?_
      have ht' : 0 < t := ht
      have he : {ω | t < max (W ω - a) 0} = {ω | a + t < W ω} := by
        ext ω
        simp only [Set.mem_ofPred_eq, lt_max_iff, not_lt.mpr ht'.le, or_false,
          lt_sub_iff_add_lt, add_comm t a]
      rw [he, tail (a + t) (add_nonneg ha ht'.le), neg_add, exp_add]
    _ = _ := by rw [integral_const_mul, integral_exp_neg_Ioi_zero, mul_one]

/-- Sharp upper bound for clipped energy against an arbitrarily dependent exponential
weight. The extremal energy equals s above a threshold of W and zero elsewhere. -/
theorem weightedCap (hW : Integrable W μ)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t))
    (hX : Integrable X μ) (hw : ∀ᵐ ω ∂μ, 0 ≤ W ω) (hx : ∀ᵐ ω ∂μ, 0 ≤ X ω)
    (hm : 0 < m) (hs : m ≤ s) (hmean : ∫ ω, X ω ∂μ ≤ m) :
    ∫ ω, W ω * min (X ω / s) 1 ∂μ ≤ m / s * (1 - log (m / s)) := by
  have hs' := hm.trans_le hs
  have hms := div_pos hm hs'
  let a := -log (m / s)
  have ha : 0 ≤ a := neg_nonneg.mpr (log_nonpos hms.le ((div_le_one hs').mpr hs))
  have hi : Integrable (fun ω ↦ max (W ω - a) 0) μ :=
    (hW.sub (integrable_const a)).pos_part
  calc
    _ ≤ ∫ ω, a * (X ω / s) + max (W ω - a) 0 ∂μ := by
      refine integral_mono_of_nonneg ?_ (((hX.div_const s).const_mul a).add hi) ?_
      · filter_upwards [hw, hx] with ω hw' hx' using
          mul_nonneg hw' (le_min (div_nonneg hx' hs'.le) zero_le_one)
      · filter_upwards [hx] with ω hx'
        have h₁ := mul_le_mul_of_nonneg_left (min_le_left (X ω / s) 1) ha
        have h₂ := (mul_le_mul_of_nonneg_right (le_max_left (W ω - a) 0)
          (le_min (div_nonneg hx' hs'.le) zero_le_one)).trans
            (mul_le_of_le_one_right (le_max_right _ _) (min_le_right _ _))
        change W ω * min (X ω / s) 1 ≤ a * (X ω / s) + max (W ω - a) 0
        linarith only [h₁, h₂]
    _ ≤ a * (m / s) + exp (-a) := by
      rw [integral_add ((hX.div_const s).const_mul a) hi, integral_const_mul,
        integral_div, expExcess hW tail ha]
      exact add_le_add_left (mul_le_mul_of_nonneg_left
        (div_le_div_of_nonneg_right hmean hs'.le) ha) _
    _ = _ := by dsimp [a]; rw [neg_neg, exp_log hms]; ring

/-- A threshold energy attains the bound. There are no restrictions on the coupling. -/
theorem weightedCap_attained (hW : Integrable W μ) (hmes : Measurable W)
    (tail : ∀ t : ℝ, 0 ≤ t → μ.real {ω | t < W ω} = exp (-t))
    (hm : 0 < m) (hs : m ≤ s) :
    ∃ X : Ω → ℝ, Integrable X μ ∧ (∀ ω, 0 ≤ X ω) ∧ (∫ ω, X ω ∂μ) = m ∧
      (∫ ω, W ω * min (X ω / s) 1 ∂μ) = m / s * (1 - log (m / s)) := by
  have hs' := hm.trans_le hs
  have hms := div_pos hm hs'
  let a := -log (m / s)
  have ha : 0 ≤ a := neg_nonneg.mpr (log_nonpos hms.le ((div_le_one hs').mpr hs))
  let A := {ω | a < W ω}
  have hA : MeasurableSet A := measurableSet_lt measurable_const hmes
  have hμ : μ.real A = m / s := by
    rw [show μ.real A = exp (-a) from tail a ha]
    simp [a, exp_log hms]
  refine ⟨A.indicator (fun _ ↦ s), (integrable_const s).indicator hA, ?_, ?_, ?_⟩
  · intro ω
    exact Set.indicator_nonneg (fun _ _ ↦ hs'.le) _
  · rw [integral_indicator hA, setIntegral_const, smul_eq_mul, hμ, div_mul_cancel₀ _ hs'.ne']
  · have eq : (fun ω ↦ W ω * min (A.indicator (fun _ ↦ s) ω / s) 1) =
        fun ω ↦ max (W ω - a) 0 + A.indicator (fun _ ↦ a) ω := by
      funext ω
      by_cases h : ω ∈ A
      · have ht : a < W ω := h
        simp [Set.indicator_of_mem h, hs'.ne', max_eq_left (sub_nonneg.mpr ht.le)]
      · have ht : W ω ≤ a := le_of_not_gt h
        simp [Set.indicator_of_notMem h, max_eq_right (sub_nonpos.mpr ht)]
    have hi : Integrable (fun ω ↦ max (W ω - a) 0) μ :=
      (hW.sub (integrable_const a)).pos_part
    rw [eq, integral_add hi ((integrable_const a).indicator hA), expExcess hW tail ha,
      integral_indicator hA, setIntegral_const, smul_eq_mul, hμ]
    dsimp [a]
    rw [neg_neg, exp_log hms]
    ring

#print axioms weightedCap
#print axioms weightedCap_attained
end P14
~~~
