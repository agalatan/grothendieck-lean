# P14 for squared Gaussian coordinates with nonorthogonal coefficients

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Use the [game and normalization](PROOF.md)
and the [coupled defender bound](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained).

**Theorem.** Let $X,Y$ be independent standard circular complex Gaussian
vectors of any finite dimensions. Allow arbitrary complex vectors $c_i$
in the output space, with $\sum_i\|c_i\|^2=1$. Put
$$
 R=Y^*\sum_i c_i X_i^2/\sqrt2,\qquad
 \rho=\mathbb E|R|^4/2-1.
$$
For $t\in[0.824892,0.834936]$ and $e_R$ the distance of the even
cubic part of $k$ to $\mathbb C R$, we have $0\le\rho\le5$ and
$$
 V<\frac{1000}{1403}-10^{-6}\min(15+15\rho,28+8.5\rho)
                         +\frac45 e_R^2.                         \tag{1}
$$
In particular, $e_R\le0.0043$ suffices for $V<1000/1403$, increasing to
$0.0061,0.0075,0.0081,0.0093$ when $\rho\ge1,2,3,5$ respectively.

For example, the two squared coordinates in
$(X_1^2\overline{Y_1}+X_2^2(\overline{Y_1}+\overline{Y_2}))/\sqrt6$
use neither parallel nor orthogonal output vectors. Here $\rho=3$.
The theorem also allows any family of quadratics simultaneously
diagonal in one unitary basis. Products of disjoint pairs are included
by writing $X_i X_j$ as half the difference of the squares of
$(X_i+X_j)/\sqrt2$ and $(X_i-X_j)/\sqrt2$.

The proof needs the degree-two projection in $X$ of a matrix depending
on all the quadratics. We preserve its coefficients by differentiating
a Gaussian mixture in the individual input scales. This is stronger
than identifying the law of $R$ alone.

## 1. Conditional variance and its third moment

Take the $0.8400$ row of the graph proof. Write $\sigma$ for $4/5$
times the absolute projection coefficient of the even cubic along $R$.
Absorb the phase into the output vectors. Set
$$
 z_i=\sigma c_i,\quad A_i=z_i z_i^*,\quad a_i=\|z_i\|^2,\quad
 H=\sum_i A_i,\quad A=\sum_i a_i^2,\quad B=\operatorname{tr}H^2,
$$
$$
 Z=\sum_i z_i X_i^2/\sqrt2,\qquad v=\|Z\|^2,\qquad
 u=\mathbb E v=\sigma^2\le0.0676.
$$
The last inequality is the joint radius bound used in the graph proof.
In particular $\mathbb E ZZ^*=H$ and $A\le B\le u^2$. The conditional
law of $\sigma R$ given $X$ is circular Gaussian of variance $v$.
Consequently $J=\operatorname{Var}v=\rho u^2$.

Let $S_i$ be independent chi-squared variables with one degree of
freedom, and $G_i$ fresh independent standard circular complex Gaussians.
The variables $X_i^2/\sqrt2$ and $\sqrt{S_i}G_i$ have the same law.
Both are circular and their real parts have characteristic function
$(1+r^2/2)^{-1/2}$ at $r$. For the first variable use the difference
of the squared real and imaginary parts. For the second, average
$\exp(-r^2 S_i/4)$. Thus we may compute expectations of functions of
$Z$ using $\widetilde Z=\sum_i z_i\sqrt{S_i}G_i$, which given $S$
is Gaussian of covariance $M=\sum_i S_i A_i$.

We give a direct moment calculation for this class. Conditionally,
$\|\widetilde Z\|^2$ is a sum of independent mean-one exponentials
weighted by the eigenvalues of $M$. Its conditional mean, variance and
centered third moment are $s=\operatorname{tr}M$, $\operatorname{tr}M^2$
and $2\operatorname{tr}M^3$. Since $S_i-1$ have variance two and third
moment eight,
$$
 J=4A+B,\qquad
 \mathbb E(v-u)^3=48\sum_i a_i^3+
   24\sum_i a_i\operatorname{tr}(A_i H)+2\operatorname{tr}H^3.     \tag{2}
$$
Indeed, the three contributions to the third moment are
$\mathbb E(s-u)^3=8\sum a_i^3$,
$3\mathbb E[(s-u)\operatorname{tr}M^2]$ and $2\mathbb E\operatorname{tr}M^3$.
Expanding $M=H+\sum_i(S_i-1)A_i$ and using $A_i^2=a_i A_i$ gives
$4\sum_i a_i\operatorname{tr}(A_i H)+8\sum_i a_i^3$ before the factor
three in the second term, and
$\operatorname{tr}H^3+6\sum_i a_i\operatorname{tr}(A_i H)+8\sum_i a_i^3$
before the factor two in the third.

Thus $J\le5u^2$ and the centered moment is at most
$u(72A+2B)\le (74/5)uJ$. For $\rho$ and the example, use the same
calculation with $\sigma=1$. In the example $A=5/9$ and $B=7/9$,
so $4A+B=3$. This gives the weighted moment bound
$\mathbb E[v(v-u)^2]\le(79/5)uJ$ of [#1279](https://github.com/agalatan/grothendieck-lean/pull/1279)
directly. The Taylor remainder argument there gives
$$
 \tfrac12 J W_*(89u/15)\le\mathcal D:=\psi(u)-\mathbb E\psi(v)
          \le0.8J,\qquad W_*(w)=1.52/(1+3.2w)^{3/2}.              \tag{3}
$$
Indeed weight $X$ by $(v-u)^2/J$ and independently take $t'$ of
density $2(1-t')$ on $[0,1]$. The mean of $u+t'(v-u)$ is at most
$u+(74/15)u$. Apply Jensen to the convex decreasing $W_*\le-\psi''$.
If $J=0$ the difference is zero.

## 2. A covariance derivative bound

Use the [profile bounds (3)](PROOF.md#2-the-graph-and-its-conditional-variance)
and put $g=-f_0'$, $h=f_0''$, $m=2.025$, $d=9/16$. For $w\ge0$,
$$
 0\le g(w)\le m/(1+4w),\quad
 0\le w h(w)\le\min\left(\tfrac32 g(w),d,\tfrac94(1-g(w)/m)\right).   \tag{4}
$$
The first upper bound on $wh$ follows from the
[derivative integrals (23)](../coupled-p14-codex-4db8/DIAGONAL.md#4-checking-the-scalar-bounds-on-the-half-line).
The integrand for $w^2 h$ is that for $wg$ multiplied by
$3/2$ minus a square, and the latter integrand is nonnegative.
The other two bounds follow from $h\le9/(1+4w)^2$.

For a complex Gaussian $\xi$ of covariance $M$ define
$$
 F(M)=\mathbb E f_0(\|\xi\|^2),\qquad
 N(M)=\mathbb E[g(\|\xi\|^2)\xi\xi^*].
$$
We use the Hilbert–Schmidt norm. For any vector $z$, with $a=\|z\|^2$,
write $r=-DF(M)[zz^*]$. We claim
$$
 r\ge0,\qquad
 \|DN(M)[zz^*]\|\le0.367a+0.825r.                                \tag{5}
$$
We may restrict to the span of the $z_i$ when $M$ is as in §1 and
$z=z_i$. There $M$ is positive definite almost surely if $u>0$.

Work first in a basis where $M$ is diagonal with distinct positive
eigenvalues $\lambda_j$. For independent mean-one exponentials $T_j$
put $w=\sum_j\lambda_jT_j$, $U=\sum_j|z_j|^2T_j$ (here $z_j$ denotes
a coordinate of the single test vector $z$), and $d_j=\mathbb E[g(w)T_j]$.
In this basis $N$ has entries $\lambda_jd_j$ on the diagonal. Thus
$r=\sum_j |z_j|^2d_j$ and
$$
 DN(M)[zz^*]=P-C,\qquad
 P_{jj}=|z_j|^2d_j,\quad C_{jj}=\lambda_j\mathbb E[h(w)T_j U],
$$
where $C$ is diagonal and, for $j\ne k$,
$$
 P_{jk}=z_j\bar z_k\frac{\lambda_j d_j-\lambda_k d_k}{\lambda_j-\lambda_k}
       =z_j\bar z_k\,\mathbb E[g(w)T_jT_k].
$$
The diagonal derivative follows by varying the eigenvalues. The
off-diagonal one follows by differentiating unitary conjugation of
$M$ and $N(M)$ along the same skew-Hermitian generator. For the last
equality, integrate by parts in $T_k$ to get
$\lambda_j\mathbb E[T_j(1-T_k)g(w)]=
 \lambda_j\lambda_k\mathbb E[T_jT_k h(w)]$ and interchange $j,k$.
The result extends to repeated eigenvalues by continuity of the
derivatives, also obtained by differentiating the Gaussian density
locally on the positive definite cone.

Since $g$ decreases, the expectation in $P_{jk}$ is at most
$\min(d_j,d_k)$ by conditioning on all but one exponential.
Consequently $\|P\|^2\le r^2$. Its diagonal is nonnegative, so
$\operatorname{tr}(PC)\ge0$. With $c=\operatorname{tr}C=\mathbb E[wh(w)U]$
we obtain $\|P-C\|^2\le r^2+c^2$. By (4), for $a>0$ the point
$(r/a,c/a)$ lies in the closed polygon with vertices
$$
 (0,0),\quad(3/8,d),\quad(243/160,d),\quad(m,0).
$$
At all four vertices $\sqrt{x^2+y^2}\le0.367+0.825x$.
Convexity proves (5) throughout the polygon. For $a=0$ it is immediate.

## 3. The projection with two degrees in each block

Let $P_2,P_4$ denote the balanced projections of total degrees two
and four in $X$. Write $r_X=P_2 f_0(v)$. The mixed part $b_{XY}$ of
$b_0$ in [the graph proof](PROOF.md#3-accounting-for-all-shared-endpoints)
is the degree-two projection in $X$ of the matrix $-g(v)ZZ^*$,
up to transpose. This follows by conditioning on $X$ and projecting
along the single direction of $Z$ in the $Y$ block. The matrix norm
is the coefficient norm because $Y_j\bar Y_k-\delta_{jk}$ are
orthonormal. Independent sign changes of the $X_i$ imply that only
the orthonormal factors $|X_i|^2-1$ can contribute to either projection.

To recover these factors after the Gaussian substitution, scale
$z_i$ by $\lambda>0$ and differentiate at $\lambda=1$. In the original
law, changing variables in the exponential density of $|X_i|^2$
inserts $|X_i|^2-1$. In the substituted law, scaling $z_i$ replaces
$S_i$ by $\lambda^2 S_i$, so the derivative of the covariance is
$2S_i A_i$. The two expectation identities hold for every scale.
The bounded derivatives in (4), the Gaussian moments and (5) justify
differentiation under the integrals near one. Hence the coefficient
of $r_X$ is $-R_i$, where $R_i=2\mathbb E[S_i(-DF(M)[A_i])]$,
and that of $b_{XY}$ is $-2\mathbb E[S_i DN(M)[A_i]]$.

By (5) the latter norm is bounded by $0.367(2a_i)+0.825R_i$.
Completing a square and using $0.367^2/(1-0.825^2)<0.426$ gives
$$
 \|b_{XY}\|^2\le\|r_X\|^2+0.426\cdot4A.                            \tag{6}
$$
The linear majorant in (5) is important here. It allows averaging
before squaring, without requiring the eigenbases of $M$ at different
values of $S$ to agree.

## 4. Paying for the output projections together

This step holds for any vector $Z$ independent of $Y$, with
$H=\mathbb E ZZ^*$ and $B=\operatorname{tr}H^2$. Let
$$
 L=\mathbb E[g(v)ZZ^*],\qquad D=\mathbb E[v h(v) ZZ^*].
$$
In this section $L$ denotes only this matrix. Let $w_Y$ be the $Y$
part of $b_2+0.576r_0$. Under the same matrix identification the $Y$
part of $r_0$ is $-L$, and $w_Y=\mathbb E[(f_2'(v)-0.576g(v))ZZ^*]$.
By the graph profile bounds,
$$
 -L/2-0.12H\le w_Y\le L/2+0.12H.
$$
The trace of the product of the two positive semidefinite differences
is nonnegative, giving $\|w_Y\|^2\le\|L/2+0.12H\|^2$.

Let $b_{YY}$ denote the pure degree-four part in $Y$. By the
[conditional Laguerre formula (8)](PROOF.md#3-accounting-for-all-shared-endpoints),
with $Z'$ an independent copy and $v'=\|Z'\|^2$,
$$
 4\|b_{YY}\|^2=\mathbb E[h(v)h(v')|Z^*Z'|^4]
             \le\mathbb E[h(v)h(v')vv'|Z^*Z'|^2]=\|D\|^2.
$$
Here $h\ge0$. Both estimates share the same $H$. In fact (4) gives
$$
 0\le L\le mH,\qquad
 0\le D\le dH,\qquad D\le(10/9)(mH-L).
$$
Thus $\|D\|^2\le d\operatorname{tr}(DH)\le(10d/9)(mB-\operatorname{tr}(LH))$.
Using $\|L\|^2\le m\operatorname{tr}(LH)$ and $\alpha=0.209$ yields
$$
\begin{aligned}
 \|b_{YY}\|^2+\|w_Y\|^2-\alpha\|L\|^2
 &\le (0.0144+cm)B+((1/4-\alpha)m+0.12-c)\operatorname{tr}(LH)\\
 &\le 0.426 B,\qquad c=10d/36.                                   \tag{7}
\end{aligned}
$$
The coefficient of $\operatorname{tr}(LH)$ is positive and
$\operatorname{tr}(LH)\le mB$. Using the two bounds for $D$ together
ensures that large second-order response leaves less room at degree four.

## 5. The game and the interval check

The separate block rotations have charges $(2,-1)$, just as in the
graph proof. Thus the frequency-two profiles have no projection
through degree four. Denote the remote gain in the coupled bound by
$\mathcal L$. By [graph (4)](PROOF.md#2-the-graph-and-its-conditional-variance),
$$
 4\mu\mathcal L\le\|b_0\|^2-\alpha\|r_0\|^2+
                                     \|b_2+0.576r_0\|^2,\qquad \mu=2.039.
$$
The $X$-only part of $b_0$ has squared norm
$\|P_4 f_0(v)\|^2\le\operatorname{Var}f_0(v)-\|r_X\|^2$.
The negative term cancels the first term of (6). For
$w_X=P_2(f_2+0.576 f_0)$ the square completion
$\|w_X\|^2-\alpha\|r_X\|^2\le
\alpha\|w_X+0.4r_X\|^2/(\alpha-0.16)$ is valid. Together with (6),
(7) and $J=4A+B$, this gives
$$
 4\mu\mathcal L\le
 \mathbb E\|\Phi(v)-\Phi(u)\|^2+0.426J,
 \qquad \Phi=(f_0,\sqrt{\alpha/(\alpha-0.16)}(f_2+0.976 f_0)).
$$

Use the quantities $X(u),S(u),B_t(u)$ of
[graph §4](PROOF.md#4-paying-for-9-with-the-support-deficit).
Its estimate (10) is pointwise before averaging and applies unchanged.
The scalar calculation uses only (3), the profile bounds and
$\mathbb Ev^2\le6u^2$. Consequently
$$
 V-\tfrac45 e_R^2
 \le B_t(u)-(1-X(u)-S(u))\mathcal D+\frac{0.426}{4\mu}\rho u^2.    \tag{8}
$$
This includes $\sigma=0$ by continuity.

The [replay](../../code/overlap-p14-codex-4db8/columns.py) checks (5) at all
polygon vertices and tests the covariance derivative for the model
$g(w)=e^{-w}$ using $N(M)=\det(I+M)^{-1}M(I+M)^{-1}$, including a
repeated eigenvalue. For the actual profiles it runs the
graph proof's visible quadrature and profile checks with the same
stored H8GEN curvature input. On each $[x,y]$ of width $10^{-4}$
in $[0,0.0676]$ it computes the lower margin for $B_t$ and upper
bounds on $X,S$ as in [graph §5](PROOF.md#5-interval-checks).
If $g_*$ is one minus these two upper bounds, add to the margin
$$
 \rho\left[\min\left(\tfrac12x^2 W_*(89y/15)g_*,
                        0.8 y^2 g_*\right)-\frac{0.426 y^2}{4\mu}\right].
$$
This follows from (3) for either sign of $g_*$. Every resulting bound
is affine in $\rho$. At $\rho=0,2,5$ the margins exceed $15,45,70.5$
parts per million, respectively. Linear interpolation proves (1).

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/columns.py
~~~

The sign symmetry in §3 is specific to the squared input coordinates.
General quadratic maps can have off-diagonal degree-two coefficients
in $X$. Arbitrary shared input and output coordinates and mixed cubic
coefficients beyond the residual allowance remain open.
