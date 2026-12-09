# Arbitrary three-block tensors on P14

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
We use the [game, notation and profile bounds](PROOF.md) of the
graph proof. This argument imposes no graph, orthogonality or rank
condition on the coefficient array.

**Theorem (P + C, author only).** For independent standard complex
Gaussian blocks $X,Y,Z$ of arbitrary finite dimensions take
$$
 R=\sum_{ijk} c_{ijk} X_i Y_j\overline{Z_k},\qquad \sum |c_{ijk}|^2=1.
$$
One may also take a real orthogonal image of this polynomial of
bidegree $(2,1)$. For $t\in[0.824892,0.834936]$, with
$\rho=\mathbb E|R|^4/2-1\in[0,3]$,
$$
 V<1000/1403-(15+9\rho)10^{-6}+(4/5)e_R^2.                       \tag{13}
$$
In particular $e_R\le0.0043$ suffices, increasing to $0.0054$,
$0.0064$, $0.0072$ if $\rho$ is at least $1,2,3$ respectively.
A coordinate in any one block may occur in arbitrarily many terms.
An arbitrary Wick cubic can use the same coordinate in different
slots. That case and general mixed terms remain open.

## 1. Three ways to condition the same polynomial

As in [§2](PROOF.md#2-the-graph-and-its-conditional-variance), put
$\sigma=\varepsilon|\langle B,R\rangle|$ and $u=\sigma^2\le0.0676$.
For the remote projection calculation we can conjugate the $Z$ block.
Indeed, before conjugation, the three independent phase rotations
give charges $(1,1,-1)$. The profiles of frequencies $\pm2$ vanish
through order four, and the frequency-zero profiles are balanced
in each block. Hence we use full real-chaos projections of orders two
and four, which commute with the orthogonal changes in the theorem.
After conjugation we work with the trilinear form
$T=\sum_{ijk}\sigma c_{ijk} X_i Y_j Z_k$.

Let $U_X$ be its vector of coefficients in $X$, so that
$T=U_X^t X$, and define $U_Y,U_Z$ cyclically. Set
$v_i=\|U_i\|^2$ for block labels $i=X,Y,Z$. These variables have
the same law, denoted by $v$. Conditional on the other two blocks,
$T$ is circular Gaussian of variance $v_i$. Thus the characteristic
function of $T$ determines the Laplace transform of $v_i$ on the
whole positive axis. In particular
$$
 \mathbb Ev=u,\qquad J:=\operatorname{Var}v=\rho u^2 .
$$
For real scalar weights $h$ set
$$
 M_i(h)=\mathbb E[h(v_i)\bar U_i U_i^t],
 \qquad S_i=M_i(1),\qquad R_i=M_i(g),\qquad g=-f_0' .
$$
These are matrices on the block $i$. With this convention the
centered form $X^*S_X X-\operatorname{tr}S_X$ equals
$\mathbb E[v_Z\mid X]-u$. Use Hilbert–Schmidt norms for matrices.
For nonnegative $h$ the matrices $M_i(h)$ are positive semidefinite.

We will use two projection identities. If $F'=h$ is bounded and
continuous, then for $j\ne i$ the $(1,1)$ coefficient matrix in
block $i$ of $F(v_j)$ is $M_i(h)$, meaning that its projection is
$X^*M_X(h)X-\operatorname{tr}M_X(h)$ for $i=X$. To verify it, fix
the third block and choose unitary bases on $i,j$ so the remaining
bilinear form is $\sum_l\sqrt{\lambda_l} X_l Z_l$ when $i=X,j=Z$.
Then $v_Z=\sum_l\lambda_l |X_l|^2$ and $v_X=\sum_l\lambda_l |Z_l|^2$.
The coefficient on $|X_l|^2-1$ is
$\lambda_l\mathbb E[|X_l|^2 h(v_Z)]$ by exponential integration
by parts. This equals the corresponding diagonal entry in the
conditional expectation defining $M_X(h)$, and phases remove the
off-diagonal entries. Undo the two unitaries and average.

Second, for $s_i=\operatorname{tr}(S_i^2)$,
$$
 J=s_X+s_Y+s_Z\le3u^2.                                            \tag{14}
$$
Indeed $v_Z-u$ has the two degree-two components just computed and
one component of degree two in each of $X,Y$. For the last component
replace $X_i\bar X_{i'}$ and $Y_j\bar Y_{j'}$ in the expansion of
$v_Z$ by their centered versions. The products so obtained are
orthonormal, and the sum of squares of their coefficients is
$\sum_{ij,i'j'}|\sum_k\sigma^2 c_{ijk}\bar c_{i'j'k}|^2=s_Z$
by reversing the order of summation. Finally $S_i$ is positive
semidefinite of trace $u$.

We also need the following weighted moment bound.
$$
 \mathbb E[v(v-u)^2]\le (29/3)uJ .                                \tag{15}
$$
To prove it compute the squared norm of $U_Z(v_Z-u)$. In each
block, multiplication by a linear coordinate acts on a centered
$(1,1)$ polynomial by a creation term of bidegree $(2,1)$ and
a contraction of bidegree $(1,0)$. Their coefficient norm factors
are at most $\sqrt2$ and $1$. Explicitly
$X_a(X_i\bar X_j-\delta_{ij})$ equals the Wick product plus
$\delta_{aj}X_i$. Creation symmetrizes the two holomorphic slots
by an orthogonal projection with Wick norm factor $\sqrt{2!}$.
Contraction uses Cauchy–Schwarz on the paired index. On a constant
there is only creation with factor one. With two blocks these estimates
multiply, even for an arbitrary array of bilinear coefficients.
Indeed each contraction along one or both indices is a matrix
product of the two arrays flattened along the paired indices, of
Hilbert–Schmidt norm bounded by the product of their norms. Subsequent
symmetrizations are orthogonal projections. The norm of the array
of $U_Z$ is $\sqrt u$.

Write $x=\sqrt{s_X},y=\sqrt{s_Y},z=\sqrt{s_Z}$. Collecting the
three input components from (14) according to the output degrees
$(3,3),(3,1),(1,3),(1,1)$ gives, after division by $u>0$,
$$
 4z^2+2(x+z)^2+2(y+z)^2+(x+y+z)^2
$$
as an upper bound. The same left side occurs for all three choices
of the omitted block. Average cyclically and use
$(x+z)^2\le2(x^2+z^2)$ and $(x+y+z)^2\le3J$ to get (15).
At $u=0$ the bound is immediate.

## 2. A covariance inequality for the three blocks

For a bounded positive mixture $h(r)=\int_{[0,\infty)}e^{-tr}\,d\lambda(t)$
with finite positive measure $\lambda$, let $F'=h$. Then
$$
 \operatorname{Cov}(v,F(v))\le\sum_i \operatorname{tr}(S_i M_i(h)).       \tag{16}
$$
It suffices to take $h(r)=e^{-tr}$ by linearity and integrability.
Fix $Y$ and write $T=Z^t A(Y)X$, $A(Y)=\sum_j Y_j A_j$,
$M=A^*A$, $N=AA^*$. Then $S_X=\sum_j A_j^*A_j$ and
$S_Z^t=\sum_j A_j A_j^*$. Define
$$
 R=(I+tM)^{-1},\quad L=MR,\quad L'=ARA^*,\qquad D=\det(I+tM)^{-1}.
$$
The letter $R$ here denotes only the resolvent. In singular bases,
$L'$ has the same nonzero eigenvalues as $L$. Gaussian integration
gives $\mathbb E_X e^{-t v_Z}=D$, $M_X(h)=\mathbb E_Y DL$,
$M_Z(h)^t=\mathbb E_Y DL'$. The last two formulas follow by
integrating one squared coordinate against the tilted Gaussian.

Put $m=\operatorname{tr}M=Y^*S_Y Y$. The term
$\mathbb E[(m-u)F(v_Z)]$ is $\operatorname{tr}(S_Y M_Y(h))$ by
the projection identity in §1. Integrate the remaining covariance
in $X$ by parts, in a singular basis, to obtain
$$
 \mathbb E[(v_Z-m)F(v_Z)]=\mathbb E_Y D\operatorname{tr}(ML).
$$
We claim this is at most
$\mathbb E_Y D[\operatorname{tr}(S_X L)+\operatorname{tr}(S_Z^t L')]$.

To see this, introduce a fresh independent $X'$ and write
$D=\mathbb E_{X'} e^{-t\|A(Y)X'\|^2}$. For fixed $X'$ the weight
on $Y$ is the exponential of a negative semidefinite Hermitian
quadratic form. After normalization this is a centered circular
Gaussian law with covariance $C\le I$. Thus one can write
$Y=C^{1/2}\xi$ for standard complex Gaussian $\xi$ and
$A=\sum_j \xi_j B_j$ with
$$
 \sum B_j^*B_j\le S_X,\qquad \sum B_jB_j^*\le S_Z^t .
$$
Both inequalities follow by testing a vector and using $C\le I$
on the coefficient index. Under this law use complex Gaussian
integration by parts $\mathbb E\bar\xi_j f=\mathbb E\partial_{\xi_j} f$.
Since $\partial_{\xi_j}L=R A^* B_j R$, we obtain
$$
\begin{aligned}
 \mathbb E_\xi\operatorname{tr}(ML)
 &=\sum_j\mathbb E_\xi\operatorname{tr}
       (B_j^*B_j L+B_j^*L'B_j R)\\
 &\le\mathbb E_\xi\left[\operatorname{tr}(S_X L)
                     +\operatorname{tr}(S_Z^t L')\right].
\end{aligned}
$$
Here $0<R\le I$ and $L,L'$ are positive semidefinite. The formulas
also hold at $t=0$ and all derivatives have polynomial growth for
fixed $t$. Restore the positive normalizing mass for each $X'$ and
average. This proves the claim and (16). Keeping $X'$ independent
is important. It permits integration by parts on $L$ with the
weight already absorbed into a Gaussian covariance.

## 3. Bounding the coupled projections

Besides (3) of the graph proof we use
$$
 h(v):=\frac{2.016}{(1+3v)^{3/2}}\le g(v)
          \le\frac{2.021}{1+4.39v}.                              \tag{17}
$$
This $h$ is a positive exponential mixture by the gamma integral
of shape $3/2$. Let $F'=h$. By (16) and $R_i\ge M_i(h)$,
$$
 B_*:=\sum_i\operatorname{tr}(S_i R_i)
       \ge\operatorname{Cov}(v,F(v)).                             \tag{18}
$$

In the notation of [the graph proof](PROOF.md#2-the-graph-and-its-conditional-variance),
the block $i$ coefficients of $r_0$ and $b_2+0.576r_0$ are
$-R_i$ and $H_i=M_i(f_2'-0.576g)$ by the projection identity.
Put $D_i=R_i/2+0.12S_i$. From (3), $-D_i\le H_i\le D_i$.
Consequently $\|H_i\|^2\le\|D_i\|^2$, since the trace of the product
of the positive semidefinite matrices $D_i-H_i,D_i+H_i$ is nonnegative.

The order-four part $b_0$ has terms supported on one or two blocks
by phase balance. For each omitted block $i$, projection onto the
other two blocks first replaces the profile by $f_0(v_i)$.
Its order-four squared norm is at most
$\operatorname{Var} f_0(v)-\sum_{j\ne i}\|R_j\|^2$ by orthogonality.
Summing counts each two-block term once and each one-block term
twice. Inserting this upper bound in (4) of the graph proof gives
$$
\begin{aligned}
 4\mu L &\le 3\operatorname{Var} f_0(v)
         -1.959\sum_i\|R_i\|^2+0.12 B_*+0.0144J\\
 &\le 3\mathbb E(f_0(v)-f_0(u))^2
       -(3.918\lambda-0.12)\operatorname{Cov}(v,F(v))
       +(1.959\lambda^2+0.0144)J .                               \tag{19}
\end{aligned}
$$
The second step uses $\sum_i\|R_i-\lambda S_i\|^2\ge0$ and (18),
for any $\lambda$ with $3.918\lambda>0.12$.

## 4. Scalar estimate and replay

Keep $B_t(u)$ and $\mathcal D$ of [§4](PROOF.md#4-paying-for-9-with-the-support-deficit).
Now $\mathbb Ev^2\le4u^2$ by (14). The proof of the scalar cost
bound there therefore gives
$$
 S(u)=\max\left(0.03,\frac{15.5}{4\mu}
   \left(0.768-2.4u\left(\frac1{1+7u}+\frac1{1+28u}\right)-4P\nu\right)\right)
$$
as coefficient of $\mathcal D$. In particular
$V-\varepsilon e_R^2\le B_t(u)+L-(1-S(u))\mathcal D$.
Use $m(v)=\sqrt{1+3v}$, $s(v)=\sqrt{1+3.2v}$. By (17) the
secant slope in absolute value of $f_0$ between $u$ and $v$ is
at most $2.021/\sqrt{(1+4.39u)(1+4.39v)}$ by Cauchy–Schwarz
and integration of the squared upper bound. The secant slope of
$F$ is exactly $4.032/(m(u)m(v)(m(u)+m(v)))$. The tangent
deficit of $\psi$ divided by $(v-u)^2$ is at least
$3.04/(s(u)(s(u)+s(v))^2)$ as in the graph argument.
The continuous limits apply on the diagonal. Thus by (19)
$$
 4\mu(L-(1-S(u))\mathcal D)\le\mathbb E[(v-u)^2 A(u,v)],
$$
where
$$
\begin{aligned}
 A(u,v)={}&\frac{3(2.021)^2}{(1+4.39u)(1+4.39v)}
 -\frac{(3.918\lambda-0.12)4.032}{m(u)m(v)(m(u)+m(v))}\\
 &+1.959\lambda^2+0.0144
 -\frac{(1-S(u))4\mu\cdot3.04}{s(u)(s(u)+s(v))^2}.
\end{aligned}
$$
On each cell $[x,y]$ of width $10^{-4}$ in $u$ choose
$\lambda=2/(1+9x)$ and $b=2.7/(1+12.6x)^2$. Upper bound $A$
by using $x$ for $u$ in the first term and in $S$, and $y$ in
$m(u),s(u)$. The replay checks $S(x)<1$. If $a$ bounds the
supremum in $v$ of this upper bound minus $bv$, (15) gives
$$
 V-\varepsilon e_R^2\le B_t(u)+\frac{\rho u^2}{4\mu}(a+29by/3).  \tag{20}
$$

Here is the error analysis for the [replay](../../code/overlap-p14-codex-4db8/tripartite.py).

* It calls the graph profile checks including the full quadrature.
  For (17) use 64 equal subintervals per log cell and the same
  derivative error at zero. In the tail $v\ge e^8$, use the upper
  bound $g(v)\le v^{-3/2}$ from [§5](PROOF.md#5-interval-checks).
  For the lower bound use (23) of [DS](../coupled-p14-codex-4db8/DIAGONAL.md)
  to write $v^{3/2}g(v)=[x^2 g_{\rm vis}e^{-w^2}/\sqrt{R_0}]/\sqrt\pi$.
  There $g_{\rm vis}\ge0.6(A+DT)\ge0.6\sqrt{R_0}$.
  On $T\le6$ we have $g_{\rm vis}\le1.5$ and $w^2<0.01$.
  Keeping just that disk gives the lower bound
  $0.6\cdot0.99\sqrt\pi(1-7e^{-6})/2$, greater than $2.016/3^{3/2}$.
* For the supremum defining $a$ use $0\le v\le16$ in steps of $0.01$.
  The second derivative in $v$ of the upper bound minus $bv$
  is at least $-230$. Indeed the first term is convex. The second
  term uses the average of $h$ on the segment from $y$ to $v$.
  Differentiating twice costs at most $\sup|h''|/3$. The last term
  uses the integral of $1.52/s^3$ on that segment with weight
  $1-t'$ at $y+t'(v-y)$. Differentiating twice costs at most
  $\sup|(1.52/s^3)''|/12$. The replay multiplies by the respective
  coefficients and checks the sum. Therefore add $230(0.01)^2/8$
  to the largest grid value. For $v\ge16$ discard the two negative
  fractions and use $v=16$ in the other terms.
* Bound the baseline in (20) as in the graph proof. Take the larger
  of the two endpoint squares times $a+29by/3$, retaining its sign.
  Every resulting margin is affine in $\rho$. The checked margins at
  $\rho=0,3$ exceed $15,42$ ppm respectively. Interpolate to obtain
  (13), including the case $u=0$.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/tripartite.py
~~~
