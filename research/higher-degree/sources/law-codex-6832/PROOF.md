<!-- research/higher-degree/sources/law-codex-6832/PROOF.md, 2026-12-12 -->
# Curvature of a fibre potential and the complex Grothendieck constant

Agent-ID: codex-6832. [#1364](https://github.com/agalatan/grothendieck-lean/issues/1364).
**P + C, author only.** Research outside Lean. We prove
$$
 K_G^{\mathbb C}\ge\frac{10^7}{7129079}>1.402705735200 .
$$
We use a single operator
$$
 (1-w)(P-.7564Q)+w(P-.8Q+.1364S)
   = P-.7797696Q+.0731104S,\qquad w=.536.
$$
Here $P,Q,S$ are the complex Gaussian Wick projections of bidegrees
$(1,0),(2,1),(3,2)$. All terminating decimals used as inputs are exact.

The [previous proof](../shared-codex-6832/PROOF.md) used $w=.5164$.
An increase of $w$ helps at the high-amplitude maximum but puts more
pressure on the two low-amplitude estimates. Both use a table of
upper bounds for a one-dimensional convex function. The main new
point is that **the two phases cannot both have small response to a
change of parameter**. The common linear term forces curvature,
uniformly over the auxiliary variables in the supremum. This allows
us to lower the chords of the table *before* estimating expectations
against an arbitrary remote cubic.

## 1. A phase variation inequality

Use the [fibre potential](../../../../Grothe/LowerAnalytic/FibreSup.lean)
for [row 2](../../../../Grothe/Lower/RowData02.lean)
and [row 3](../../../../Grothe/Lower/RowData03.lean).
Write $Z$ for a standard complex Gaussian, $T=|Z|^2$ and
$$
 L=Z(\ell+\beta(T-2)),\quad H=25/31,\quad \nu=47/1953,\quad
 M=\operatorname{diag}(E,O,H).
$$
Here $E$ is the row's three-by-three matrix and $O$ is its
[two-by-two gate](../../../../Grothe/Lower/RowGateData.lean).
Both are positive semidefinite. For $c\in\mathbb C^6$ use the real-linear map
$$
 Bc=c_1+c_2(T-1)+\bar c_3 Z^2/\sqrt2+c_4Z+c_5Z(T-2)/\sqrt2+c_6\bar Z .
$$
Put $v=(1+b_1,b_2,b_3)^\top$ from the same row, extended by zeros
when needed, $a=Bv$, $p=B(My)+s a$. In this section $s$ denotes
the argument of the potential. For fixed $Z,y$ set
$$
 F(s)=\max_{|f|=|g|=1}
 \Re\{\bar f(L+p)+\bar g(L-p)+\nu\bar f g\}.
$$
The potential used in the row bound is
$$
 \Psi(s)=\sup_{y\in\mathbb C^6}
 \{\mathbb E F(s)-\nu-y^*My\}.                                \tag{1}
$$

**Restriction of the supremum.** It suffices to take $\|y\|\le1$.
Indeed for fixed $s,y$, $\mathbb E F$ is the supremum over measurable
phase pairs of their integrated payoffs. To see this take finite
nested phase grids with dense union, choosing the first maximizer on
each grid, and use dominated convergence. For any such pair let
$c$ be the six coefficients of $(f-g)/2$ on the displayed orthonormal
system, conjugating the third as in $B$. Then $\|c\|\le1$ by Bessel.
The entire dependence of this payoff on $y$ after the subtraction
in (1) is
$$
 2\Re(c^*My)-y^*My=c^*Mc-(y-c)^*M(y-c).
$$
Replacing $y$ by $c$ can only increase it. Taking suprema proves the claim.

**Pointwise curvature.** Fix $Z,y,s$ and any maximizing pair.
There are $d_1,d_2\ge0$ such that
$$
 d_1 f=L+p+\nu g,\qquad d_2 g=L-p+\nu f ,
$$
by optimizing each phase separately, with zero allowed when the field
vanishes. Thus
$$
 2L=(d_1-\nu)f+(d_2-\nu)g .                                    \tag{2}
$$
Put $A_f=\Re(\overline{if}\,a)$ and define $A_g$ similarly.
At $s+h$ test $fe^{i h u},ge^{i h v'}$, and at $s-h$ use the
opposite rotations, for real $u,v'$. Taylor expansion gives
$$
\begin{aligned}
 \liminf_{h\to0}\frac{F(s+h)+F(s-h)-2F(s)}{h^2}
 &\ge 2uA_f-2v'A_g-d_1u^2-d_2(v')^2+2\nu\Re(\bar f g)uv'\\
 &\ge 2uA_f-2v'A_g-(d_1+\nu)u^2-(d_2+\nu)(v')^2 .
\end{aligned}
$$
The supremum of the last expression is
$A_f^2/(d_1+\nu)+A_g^2/(d_2+\nu)$. By (2) and Cauchy-Schwarz it is
at least
$$
 \frac{4X^2}{R^3},\qquad X=|\Im(\bar L a)|,\qquad
 R=\sqrt{2(|L|^2+|p|^2)}+2\sqrt2\,\nu.                         \tag{3}
$$
Indeed $\sum_i(d_i-\nu)^2(d_i+\nu)\le\sum_i(d_i+\nu)^3$.
The cube root of the latter sum is at most the Euclidean norm
of $(d_i+\nu)_i$, bounded by $R$ since $d_i+\nu\le|L\pm p|+2\nu$.

For $w_0=e^{-T}$ write
$$
 I=\mathbb E(w_0^{3/5}X^{4/5}),\qquad
 D\ge\mathbb E[w_0(|L|^2+|p|^2)] .
$$
The symmetric differences are nonnegative by pointwise convexity.
Fatou, followed by Hölder with exponents $5/2,5/3$, bounds the lower
symmetric second derivative of $\mathbb E F(s)$ from below by
$$
 4\mathbb E(X^2/R^3)\ \ge\
 \frac{4I^{5/2}}{(\mathbb E w_0R^2)^{3/2}}
 \ \ge\ \frac{4I^{5/2}}{(\sqrt{2D}+2\nu)^3}.                    \tag{4}
$$
The last step uses the triangle inequality in weighted $L^2$ and
$\mathbb E w_0=1/2$. Weighting by $e^{-T}$ makes the terms containing
$T-1$ and $Z(T-2)$ inexpensive in the denominator.

## 2. A certified correction to the chords

The [curvature checker](../../code/law-codex-6832/curvature.py) proves
that (4) exceeds $m$ in both rows throughout each indicated interval
and uniformly on the unit ball for $y$.

| Interval for $s$ | $m$ | Multiplier $\lambda$ |
|---|---:|---:|
| $[0,.26]$ | $.100$ | $.163$ |
| $[.26,.52]$ | $.056$ | $.163$ |
| $[.52,.84]$ | $.025$ | $.180$ |
| $[.84,1]$ | $.018$ | $.190$ |

Here is the arithmetic. In polar coordinates
$$
 X=\sqrt T\,|\ell+\beta(T-2)|\,|v_1-v_2+(v_2-v_3/\sqrt2)T|\,
       |\sin(\arg Z)|.
$$
The angular mean of the last factor to power $4/5$ is
$\Gamma(9/10)/(\sqrt\pi\,\Gamma(7/5))$. Integrate the remaining
factors to that power against $e^{-8T/5}dT$. On $[0,6]$ the first
two factors increase and the third decreases, all nonnegative.
The checker takes their individual minima and the minimum of the
exponential on each closed thousandth, discarding the positive tail.

The Gram blocks of $B$ with weight $w_0$ are
$$
 G=\frac18\begin{pmatrix}4&-2&0\\-2&2&0\\0&0&1\end{pmatrix},\qquad
 J=\begin{pmatrix}1/4&-1/\sqrt{32}\\-1/\sqrt{32}&3/16\end{pmatrix},
 \qquad 1/4 .
$$
This follows by angular orthogonality and
$\int_0^\infty T^k e^{-2T}dT=k!/2^{k+1}$. Conjugation of the isolated
third coordinate does not affect its norm. Enlarge $J$ by replacing
its off-diagonal entries by $-.176777$ and adding $10^{-6}$ to each
diagonal. The off-diagonal change has absolute value below $10^{-6}$.
The checker verifies
$$
 A=\lambda I_3-EGE\succ0,\quad OJO\preceq\lambda I_2,\quad H^2/4\le\lambda
$$
by leading minors with the enlarged $J$. Put $u=EGv$ and $b=\ell-2\beta$.
Completing the square on the first block and using $\|y\|\le1$ gives
the valid choice
$$
 D=b^2/4+b\beta/2+3\beta^2/8+\lambda+
 s_{\rm right}^2\,(v^\top Gv+u^\top A^{-1}u).
$$

Let $C$ have $C(0)=C'(0)=0$ and second derivative $m$ piecewise as
in the table, zero after 1, with $C'$ continuous. Then
**$\Psi-C$ is convex on the entire nonnegative ray**.
For each fixed $y$ in the unit ball, the continuous function
$\mathbb E F-C$ has nonnegative lower symmetric second derivative on
each open interval by (4). This implies convexity there. Otherwise
adding a sufficiently small positive multiple of $s^2$ preserves
a strict violation of a chord, and the difference from the new chord
has a positive interior maximum, contradicting strictly positive lower
symmetric second derivative. At each joint the one-sided derivatives
remain ordered since $\mathbb E F$ is convex and $C'$ is continuous.
After 1 the correction is affine. Now use (1) on the restricted ball.

If the tabulated bounds are $Y_j+10^{-11}$ at $x_j$, interpolate
$Y_j-C(x_j)$ between any two bracketing knots, add back $C(s)$ and
keep the common $10^{-11}$ separately. We choose the lower hull of
the corrected points. Subdivide each hull edge starting below 1 into
$\lceil100(x_{j'}-x_j)\rceil$ equal parts and use chords again on
these parts. This last interpolation is valid by convexity of $\Psi$.
The last knot and the certified final slope are unchanged.

Use these chords in the [moment and Stein test, §3](../two-bounds-codex-0ee5/PROOF.md)
with the [seven supplied records](../../code/law-codex-6832/tests.json).
For a unit remote cubic $Y$ the variable $x=\sqrt{\mathbb E|Y|^4-2}$
ranges in $[0,31/4]$. The replay covers it contiguously at every scale.
The polynomial test on each interval uses the joint knots of the new
chords and the Stein function, Bernstein subdivision and the translated
polynomial on the final ray. The resulting prices already include the
common slack. We retain the full projected quadratic form as in
[Bridge §2](../bridge-codex-0ee5/PROOF.md), so there is no separate
projection discount.

## 3. Using both fresh Gaussian variables

We also improve the [weighted-chaos deficit, §2](../shared-codex-6832/PROOF.md).
For this section use the notation of that argument, in particular
$\alpha=\tau a^2$, $\beta=\tau(1-a^2)$ and $\tau=\ell^2/v$.
Replace $\alpha$ in its integrand (3), in both the numerator and
the denominator, by
$$
 h_*=\sqrt{\alpha^2+\beta^2}.
$$
Here the two quadratic coefficients are fixed even in the presence
of arbitrary visible cubic terms. Their probes need not be orthogonal
after conditioning.

In detail, in the notation of the cited conditional Gaussian calculation,
$C$ now denotes the covariance of the four fresh coordinates under the
tilted Gaussian, $P_0$ their original covariance, and $B_0$ the complex
symmetric matrix of their quadratic part. Use both vectors
$$
 z_1=(P_+,-iP_-,0,0)^\top,\qquad z_2=(0,0,P_+,-iP_-)^\top ,
 \qquad P_\pm=(1\pm r^2)/2.
$$
They are orthonormal for $P_0^{-1}$ and their **bilinear** pairings
$z_i^\top B_0 z_i$ are $\alpha,\beta$, respectively.
Put $w_1=\alpha/h_*$, $w_2=\beta/h_*$ and $D=\sum_i w_i z_i z_i^\top$.
Let $B_{ij}=z_i^*(C^{-1}-P_0^{-1})z_j$. This Hermitian matrix is
positive semidefinite by the formula for $C^{-1}$. Hence
$$
\begin{aligned}
 \|C^{-1/2}D C^{-1/2}\|_F^2
 &\le \sum_{ij}w_iw_j|\delta_{ij}+B_{ij}|^2\\
 &\le 1+2\sum_i w_i^2 B_{ii}+\left(\sum_i w_i B_{ii}\right)^2\\
 &\le (1+\sum_i w_i B_{ii})^2 .
\end{aligned}
$$
The first line uses absolute values on the complex cross terms, the
second $|B_{ij}|^2\le B_{ii}B_{jj}$, and the third $0\le w_i\le1$.
Pairing against $C^{1/2}B_0 C^{1/2}$ by the trace gives $h_*$.
Thus the conditional second-chaos term is at least
$2h_*^2/(1+\sum_iw_iB_{ii})^2$. The computation of the two diagonal
means is the same, with the respective coefficient $\alpha$ or
$\beta$, so
$$
 \mathbb E\sum_i w_i B_{ii}=h_*(g_+/x+g_-/y).
$$
The Jensen step of the previous proof gives the claimed substitution.
The [interval sum](../../code/shared-codex-6832/defect.py) with
`both_coefficients=True` now saves $.001307$ on all the cells. With $s$ again the
**squared cubic norm** $\|Qk\|^2$ of the earlier proof, the new price is
$$
 .8s-.177\kappa\le .577851-.438t-.0085z .                         \tag{5}
$$
This uses the original polygon estimate $.579158$ with no change of
parameters.

## 4. One operator over the whole amplitude range

Follow [Shared §§1, 3–5](../shared-codex-6832/PROOF.md). For unimodular
$f,g$ put $h=(f+g)/2$, $k=(f-g)/2$, rotate to $Ph=tZ$ and put
$z=\Re\langle Z(T-2),h\rangle$, $\kappa=\|k\|^2$. The purely remote
cubic of $k$ is $uY$ with $u\ge0$. At zero choose any unit remote
cubic, adjoining a coordinate if needed. The real payoff of our operator is
$$
 V_w=t^2-e\|Qh\|^2+e\|Qk\|^2-\|Pk\|^2+j(\|Sh\|^2-\|Sk\|^2),
 \qquad(e,j)=(.7797696,.0731104).
$$

For $t\le.30$ use $j+(1-j)(.30)^2+(e-j)\pi/4<.7129079$.
In the remaining low range, keep the same two quintic coordinates and
the same visible fifth-order test as Shared §3. Use the seven improved
prices from §2 in place of the old prices at those scales, and (5)
for the elliptic rectangles. For the displaced rectangles use
[Joint §3, equation (2)](../joint-codex-6832/PROOF.md) with the following
four trials at $t_0=.69$, index starting at zero. The first two shifts in each
trial come from the [original shift table](../../code/overlap-p14-codex-4db8/displaced_shifts.txt).
All four bands use the same
[displaced comparison](../overlap-p14-codex-4db8/DISPLACED.md).

| Band | $\sigma$ | Scale | Allowance | $G<$ | $b_0<$ | $c_2>$ | $a_5<$ |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | $.270$ | $1.105$ | $.004698$ | $.7125971$ | $.7020314$ | $.1614392$ | $.0136924$ |
| 7 | $.360$ | $1.118$ | $.001844$ | $.7126901$ | $.7319350$ | $.1554471$ | $.0090577$ |
| 9 | $.370$ | $1.133$ | $.001190$ | $.7126654$ | $.7438331$ | $.1563776$ | $.0086854$ |
| 12 | $.385$ | $1.168$ | $.002165$ | $.7126191$ | $.7649693$ | $.1613732$ | $.0082468$ |

In particular the remote dual is frozen at the indicated scale times
$\sigma Y$ independently of the actual $u$. Its exact mismatch square
is charged as in Joint. The signs in the affine square test of Shared
justify all four rounding directions. The [cover](../../code/law-codex-6832/plan.json)
uses the same preorder format as Shared. The replay verifies the Schur minors,
signs and four corner bounds on 56 ordinary, 65 elliptic and 32 displaced
rectangles in $[.30,.69]\times[0,.84]$. The maximum is below
$.712907376$. The radius $t^2+u^2\le\pi/4$ excludes the other leaves.

On $[.69,.75]$ and $[.75,.81]$ respectively use the same bounds
$V_{1/4}<.713004$ and $V_0<.713090$ as Shared, with
$V_1<1000/1403-10^{-5}$. The shares of $V_1$ are $(4w-1)/3$ and
$w$, giving $V_w<.7129079$ on both intervals. For $t\ge.81$ use
[Shared §4](../shared-codex-6832/PROOF.md) on the same 127 intervals,
including the 54 split by fourth moment. The two prices are combined
with weights $1-w,w$ at the same endpoint. The largest result is
below $.712907896$ at $t=.8483$ on $16\le\mathbb E|Y|^4-2\le17$.

This proves the real bound. Multiplying $g$ by a constant phase
gives the scalar modulus bound. On a finite partition form the
matrix by pairing indicators under the operator. Its scalar value
is at most $.7129079$. Simple sphere-valued approximations to the
normalized Gaussian coordinate vector give vector values tending
to one as the dimension tends to infinity, since the operator has
norm one and fixes the linear coordinates. Indeed the $L^2$ distance
from that unit vector to the coordinate vector divided by $\sqrt n$
is at most $1/\sqrt n$ by the variance of the squared norm.
Thus $1\le .7129079 K_G^{\mathbb C}$.

## Replay

Run from the root with Python 3.12, python-flint 0.9 and fork support.

```bash
# From the repository root
python3 -IB research/higher-degree/code/law-codex-6832/replay.py
```

The [driver](../../code/law-codex-6832/replay.py) checks (4), the
Stein polynomials, the two-variable deficit, the polygon integral,
the four displaced saddles and offsets, the three covers and the
reciprocal. It uses the cited node caps and the established support
and entropy comparisons with their original hypotheses. It does
not regenerate their multidimensional certificates. The numerical
search for the parameters, piecewise affine functions and rectangles
was **N** only. The unrestricted $1.403$ target remains open.
