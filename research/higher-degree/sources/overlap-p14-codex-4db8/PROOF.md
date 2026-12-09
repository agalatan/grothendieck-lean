# P14 with shared cubic coordinates and mixed coefficients

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
Both results below are **P + C, author only**. All dimensions are finite
and arbitrary. The two tests can be used separately.

Use the [game and normalization](../coupled-p14-codex-4db8/PROOF.md#1-statement-for-the-game)
with $t\in[0.824892,0.834936]$, $\varepsilon=4/5$, $\eta=341/2500$,
$\tau=1000/1403$. For unimodular functions take $h=(f+g)/2$,
$k=(f-g)/2$, with $P_{1,0}h=tz$. We estimate
$$
 V=t^2-\|P_{1,0}k\|^2+
 \varepsilon(\|P_{2,1}k\|^2-\|P_{2,1}h\|^2)+
 \eta(\|P_{3,2}h\|^2-\|P_{3,2}k\|^2).
$$
The part of $P_{2,1}k$ even in $z$ is
$$
 B=Q(y)+(|z|^2-1)A(y)+z^2\overline{B_1(y)}/\sqrt2,
 \qquad q=\|Q\|^2,\quad a=\|A\|^2,\quad b=\|B_1\|^2 .
$$
Here $Q$ is a remote Wick cubic of bidegree $(2,1)$, and $A,B_1$
are holomorphic linear forms. These three squared norms add. Both
results leave the odd cubic and all quintic coefficients unrestricted.

* **Mixed coefficients.** For any $Q$, a counterexample $V\ge\tau$
  must satisfy **every** inequality in §1. In particular $q>0.0225$,
  $12.47a+20.19b<1$ and $11.24a+22.11b<1$.
* **Shared coordinates.** Take any finite graph with loops and at most
  one edge per unordered pair. In orthonormal Gaussian coordinates
  $X_i$ at vertices and $Y_e$ at edges, all independent, let
  $$
    R=\sum_{e=\{i,j\}} c_e X_i X_j\overline{Y_e}/\sqrt{1+\delta_{ij}},
    \qquad \sum_e |c_e|^2=1 .
  $$
  One may also precompose this polynomial by any real orthogonal
  transformation of the remote coordinates, provided the resulting
  $R$ has bidegree $(2,1)$. In particular this covers arbitrary sums
  $\sum_{ij}c_{ij}X_{ij}Y_i\bar Z_j$ with independent coordinates
  in the three blocks, allowing both $Y_i$ and $\bar Z_j$ to recur.
  Put $e_R^2=a+b+\operatorname{dist}(Q,\mathbb C R)^2$ and
  $\rho=\mathbb E|R|^4/2-1\in[0,5]$. Then
  $$
     V<\tau-10^{-6}\min(15+45\rho,41+32\rho)+\varepsilon e_R^2. \tag{1}
  $$
  It suffices that $e_R\le0.0043$ in general, $e_R\le0.0086$
  for $\rho\ge1$, $e_R\le0.0114$ for $\rho\ge2$ or $e_R\le0.0158$
  for $\rho=5$. Every weighted star has $\rho\ge1$ by (5) below.
  Vertex degrees, cycles,
  weights and phases are unrestricted. Several terms on the same pair
  with separate independent $Y$'s can first be combined into one edge.

[The three-block estimate](TRIPARTITE.md) also allows arbitrary
coefficients of $X_iY_j\bar Z_k$ with no private variable per edge.
It gives $15+9\rho$ ppm in place of the graph margin.
For the [single-coordinate Wick cubic](SPIKE.md)
$R=w(|w|^2-2)/\sqrt2$ a direct estimate allows $e_R\le0.030$,
with larger radii on the higher amplitude intervals.

The second result extends the [disjoint block estimate](../coupled-p14-codex-4db8/DIAGONAL.md)
(hereafter DS). A general remote tensor need not have this form,
and the tests leave intermediate mixed coefficients open. These
are sufficient conditions for the game. The full P14 inequality and
the lower bound $1.403$ remain open.

## 1. Radial weights for arbitrary tensors

All entries in the first column are thousandths. Each of the first
six rows gives a necessary strict lower bound on $q$ when $V\ge\tau$.
The last two give necessary upper bounds on linear combinations of
$a,b$ under the same hypothesis.

| $(r,g,j,s)\cdot 1000$ | Necessary inequality |
|---|---|
| $(504,124,5,50)$ | $q>0.0225+0.115a+1.068b$ |
| $(493,126,5,88)$ | $q>0.0215+0.211a+1.111b$ |
| $(455,145,5,133)$ | $q>0.0173+0.348a+1.190b$ |
| $(440,150,7,160)$ | $q>0.0106+0.464a+1.286b$ |
| $(480,175,3,208)$ | $q>-0.022+0.937a+1.996b$ |
| $(560,185,2,255)$ | $q>-0.102+1.935a+3.573b$ |
| $(772,219,1,358)$ | $12.47a+20.19b<1$ |
| $(1020,166,4,206)$ | $11.24a+22.11b<1$ |

Set $T=|z|^2$, $D=\sqrt{s^2+T(r+gT+jT^2)^2}$. The exact identity
$\mathbb E D(|h|^2+|k|^2)=\mathbb E D$ allows us to charge both
functions their weighted squared norms, adding back $\mathbb E D$
once. Different orthonormal remote Wick modes and different angular
frequencies in $z$ remain orthogonal for this weight.

Here are the real radial factors in the normalized visible Wick basis.
At frequency $\pm d$ multiply by $e^{\pm id\arg z}$. Columns are
ordered by increasing visible degree, starting at $d$.
$$
\begin{array}{c|ccc}
 d & 0\text{th} & 1\text{st} & 2\text{nd}\\\hline
 0&1&T-1&(T^2-4T+2)/2\\
 1&\sqrt T&\sqrt T(T-2)/\sqrt2&\sqrt T(T^2-6T+6)/\sqrt{12}\\
 2&T/\sqrt2&T(T-3)/\sqrt6&\\
 3,4,5&T^{d/2}/\sqrt{d!}&&
\end{array}
$$
For the first $n$ factors $p$ of one row put $G=\mathbb E(pp^t/D)$.
A component with ordinary coefficients $w$ on these factors costs
at least $w^*G^{-1}w$ in weighted norm squared. Indeed the
representers for the coefficients in the weighted space have radial
factors $p/D$ and Gram matrix $G$. Projection onto their span proves
the inequality, including when there are higher coefficients.

Add the indicated diagonal costs to $G^{-1}$ and call the result $M$.
The least charge per squared modulus of the specified coefficient
(indexed from zero) is $\lambda=1/(M^{-1})_{ii}$ by completing a square.
The [replay](../../code/overlap-p14-codex-4db8/radial.py) checks positive
definiteness by all leading principal minors.

| Function and retained coefficient | Remote bidegree | $d$ | Diagonal costs | $i$ | Charge |
|---|---|---:|---|---:|---|
| $h$, visible linear | $(0,0)$ | 1 | $(0,\varepsilon,-\eta)$ | 0 | $H$ |
| $k$, remote cubic | $(2,1)$ | 0 | $(0,\eta)$ | 0 | $\lambda_Q$ |
| $k$, first mixed cubic | $(1,0)$ | 0 | $(1,0,\eta)$ | 1 | $\lambda_A$ |
| $k$, second mixed cubic | $(0,1)$ | 2 | $(0,\eta)$ | 0 | $\lambda_B$ |
| $k$, one visible factor | $(1,1)$ or $(2,0)$ | 1 | $(0,\eta)$ | 0 | $\lambda_R$ |
| $k$, visible cubic | $(0,0)$ | 1 | $(1,0,\eta)$ | 1 | $\lambda_S$ |

In the last two rows the charges exceed $\varepsilon$. This exhausts
the positive cubic terms. Every other $h$ block has at most one
positive quintic term, and $\eta G_{ii}<1$ for every radial factor.
The one-coefficient projection bound pays for it. All remaining
charges are nonnegative. Thus
$$
 V-\tau\le \mathbb ED+(1-H)t^2-\tau
       +(\varepsilon-\lambda_Q)q
       -(\lambda_A-\varepsilon)a-(\lambda_B-\varepsilon)b.       \tag{2}
$$
The replay takes the larger constant at the two endpoints of $t$.
For the first six rows $\varepsilon-\lambda_Q>0$, so divide by
this number. For the last two $\lambda_Q>\varepsilon$, so drop
the remote term and divide by the positive constant. The inequalities
in the table are rounded strictly outwards.

For the numerical proof only the six moments $\mathbb E(T^n/D)$,
$0\le n\le5$, are needed, since $\mathbb ED=\mathbb E(D^2/D)$.
Use $T=x^2$ and include the density $2xe^{-x^2}$. On each of 1024
equal subintervals of $[0,8]$ integrate the midpoint Taylor polynomial
through degree nine. Evaluate the tenth coefficient (derivative divided
by $10!$) on the whole interval and multiply by the integral of the
tenth power of the centered variable. This encloses the remainder
since that power is nonnegative. Beyond $T=64$ use $D\ge1$ and the
tail bound $n!e^{-64}\sum_{k=0}^n64^k/k!$. All operations, including
the matrix inverses, use Arb intervals. This proof is independent of
the support estimates used below.

## 2. The graph and its conditional variance

Use the row $0.8400$ of [the coupled bound](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained)
with its constants $\mu=2.039$, $P=1/\eta$, $p=1/\varepsilon$,
$\ell,\beta,\nu,\kappa$. Write $\sigma=\varepsilon|\langle B,R\rangle|$.
The radius estimate there gives $u=\sigma^2\le0.0676$.
Absorb the phases into $Y_e$ and set
$$
 a_e=u|c_e|^2,\qquad
 Z_e=\sqrt{a_e}\prod_i X_i^{d_{ie}}/\sqrt{d_{ie}!},\quad
 W_e=\prod_i T_i^{d_{ie}}/d_{ie}!,\qquad T_i=|X_i|^2,
$$
where $d_{ie}$ is the number of copies of vertex $i$ in $e$. Thus
$v_e=|Z_e|^2=a_eW_e$, $v=\sum_e v_e$, $\mathbb Ev=u$.
Given $X$, $\sigma R=\sum_e Z_e\bar Y_e$ is circular Gaussian of
variance $v$. We can omit zero terms and treat $u=0$ by continuity.

Use the conditional profiles $\psi,f_0,f_2,f_5$ from
[§6.1 of the coupled bound](../coupled-p14-codex-4db8/PROOF.md#61-project-before-replacing-the-law)
and set $g=-f_0'$, $W=-\psi''$. The following properties are from
[DS (17)](../coupled-p14-codex-4db8/DIAGONAL.md#2-coupled-projection-cost)
and the additional checks in §5. For $s(v)=\sqrt{1+3.2v}$,
$\alpha=0.209$ and $c=\alpha/(\alpha-0.4^2)$ put
$\Phi=(f_0,\sqrt c(f_2+0.976 f_0))$. Then
$$
\begin{gathered}
 0\le g\le2.025/(1+4v),\quad g(v)\ge1.16-1.18v,\quad
 0\le f_0''(v)\le 9/(1+4v)^2,\quad
 |f_2'-0.576g|\le g/2+0.12,\\
 W_*(v):=1.52/s(v)^3\le W(v)\le1.6,\quad
 -W\le f_5''\le15.5 W,\quad f_5(v)\le0.384-2.4v/(1+7v),\\
 s(v)\|\Phi'(v)\|\le 2.127-5.75z+19z^2,\quad z=\min(s(v)-1,0.104).                \tag{3}
\end{gathered}
$$

Rotating the whole $X$ block and the whole $Y$ block separately gives
$\sigma R$ charges $(2,-1)$. The profiles with frequency $\pm2$ have
total absolute charge six and vanish upon projection through degree
four. In the notation of (3)–(5) of the coupled bound, only $b_0,b_2,r_0$
remain. This argument survives the real orthogonal changes of variables
in the statement. In the initial coordinates the frequency $\pm2$
profiles have zero **full real** projections of orders two and four.
The frequency-zero profiles are invariant under a common phase, so
their full projections of orders two and four are exactly the balanced
bidegrees $(1,1)$ and $(2,2)$. The same balance holds in the transformed
coordinates since the transformed $R$ has bidegree $(2,1)$. Real
orthogonal changes preserve Gaussian measure and each real chaos
(the degree filtration and its orthogonal differences), hence all
norms and inner products used here. The example with $X_{ij}Y_i\bar Z_j$
comes from conjugating the private edge variables and one vertex class
of a bipartite graph. Accordingly we perform the remaining projection
calculations in the initial graph coordinates.

Take $D_0=-0.12r_0$ before maximizing in $x_2$, as in DS.
The remote cost satisfies
$$
 4\mu L\le\|b_0\|^2-\alpha\|r_0\|^2+
                        \|b_2+0.576r_0\|^2.                    \tag{4}
$$
This uses $1+4\mu((p+P-\mu)0.12^2-0.12)<0.791$.

Let $D=(d_{ie})$, and introduce vectors and matrices
$$
 m_e=\mathbb E[v_e g(v)],\quad n_e=\mathbb E[v_e f_2'(v)],\quad
 H_{ef}=\mathbb E[v_e v_f f_0''(v)],\quad C=DH.
$$
Write $\mathbb E_e$ for expectation weighted by $W_e$.
Under this probability law the $T_i$ are independent gammas of
shape $1+d_{ie}$ and rate one. In particular
$$
 \mathbb E_e W_f=\prod_i\binom{d_{ie}+d_{if}}{d_{ie}}\le6 .
$$
For $e\ne f$ this equals $1+\sum_i d_{ie}d_{if}$, and for $e=f$
it is one larger than that formula. Hence, with $A_2=\sum_e a_e^2$,
$$
 J:=\operatorname{Var}v=A_2+\|D(a_e)_e\|^2,\qquad
                 3A_2\le J\le5u^2.                              \tag{5}
$$
The lower bound uses the squared column lengths $2,4$ and
nonnegative entries. The upper bound follows from $\mathbb E v^2\le6u^2$.
The conditional fourth moment is $2v^2$, hence $J=\rho u^2$.
In particular $\rho$ is the sum of $\sum_e |c_e|^4$ and the squared
norm of the vector of weighted vertex degrees $D(|c_e|^2)_e$.
For a star the entry at the common vertex is at least one.

## 3. Accounting for all shared endpoints

Denote the $(1,1)$ and $(2,2)$ projections in $X$ by $P_2,P_4$.
The $X$ parts of $r_0,b_2$ are $P_2 f_0,P_2 f_2$, with diagonal
coefficients $-Dm,Dn$. Their $Y$ parts have diagonal coefficients
$-m,n$. Indeed, given $X$, the degree-two projection in $Y$ of
the radial profile with mean $f_i(v)$ has matrix $f_i'(v)ZZ^*$
in the centered basis $Y_j\bar Y_k-\delta_{jk}$, up to transpose.
This follows by rotating to the single coordinate along $Z$ and
differentiating its variance as in DS §1. Distinct monomials have
different vertex phases, so averaging this matrix gives a diagonal
matrix. Differentiating a vertex variance gives the stated $X$
coefficients. The same differentiation arguments below are justified
by (3), DS (17), and finiteness of all polynomial moments.

Separate $b_0$ orthogonally into degrees $(4,0),(2,2),(0,4)$
in the two blocks, where these pairs now record total degrees.
Its pure $X$ term satisfies
$$
 \|P_4 f_0\|^2\le\operatorname{Var}f_0(v)-\|Dm\|^2.               \tag{6}
$$

**Two degrees in each block.** We need the $P_2$ projection of the
matrix $-g(v)ZZ^*$. On diagonal entry $e$ the coefficient at vertex
$i$ is $-d_{ie}m_e+C_{ie}$, by differentiating the vertex variance.
An off-diagonal entry $e,f$ contributes only if $e=\{i,j\}$ and
$f=\{k,j\}$ with $i\ne k$. The phases then force a single coefficient
against $X_i\bar X_k$ or its conjugate. Its modulus is
$$
 \sqrt{d_{je}d_{jf}a_ea_f}\,\mathbb E_{\{i,j,k\}} g(v).
$$
Here the expectation is weighted by the product of the three
$T$'s divided by its mean, with repetitions counted. This factor
follows by multiplying $Z_e\bar Z_f$ by $\bar X_i X_k$ and taking
the exponential moments. It includes the case of one loop.
Compared to either $\mathbb E_e$ or $\mathbb E_f$ the tilt adds
one independent exponential to one gamma variable. As $v$ increases
coordinatewise and $g$ decreases, the square is at most
$d_{je}d_{jf}m_e m_f$. Summing over ordered pairs gives at most
$\|Dm\|^2-\sum_{i,e}d_{ie}^2m_e^2$. Thus the cross terms in (6)
cancel the cost of these off-diagonal entries. Adding the diagonal
entries as well gives the upper bound
$$
 \operatorname{Var}f_0(v)+
             \sum_{i,e}(C_{ie}^2-2d_{ie}m_e C_{ie})               \tag{7}
$$
for the first two parts together.

**Four degrees in $Y$.** Conditional on $X$, this projection is
$v^2 f_0''(v)/2$ times $L_2$ of the squared modulus of the unit
Gaussian along $Z$. Here $L_2(T)=(T^2-4T+2)/2$. The inner product
of two such normalized polynomials along unit directions $x,y$ is
$|\langle x,y\rangle|^4$, by expanding the two Gaussian moments
or conditioning one coordinate on the other. Using an independent
copy of $X$ gives squared norm
$$
 Y_4=\tfrac14\sum_{e,f,g,h}
   \left|\mathbb E[f_0''(v) Z_e Z_f\bar Z_g\bar Z_h]\right|^2
 \le\tfrac14\sum_{e,f} N_{ef} H_{ef}^2 .                         \tag{8}
$$
Indeed the vertex phases force the multisets $e+f=g+h$ to coincide.
Then Cauchy–Schwarz bounds the square by $H_{ef}H_{gh}$.
Use $2xy\le x^2+y^2$ and let $N_{ef}$ count the ordered
decompositions of $e+f$ into two edges. This includes all the
extra terms around a four-cycle. There are at most six decompositions,
at most three when $e=f$, at most four for multiplicities $(2,1,1)$
and at most two for $(3,1)$.

**Combining the charges.** Put $d=9/16$. By (3),
$v f_0''(v)\le d$, $v f_0''(v)^2\le 2.14$ (the latter envelope is
maximized at $v=1/12$). Thus $H_{ee}\le d a_e$,
$0\le C_{ie}\le2d a_e$, and
$m_e\ge M a_e$ with $M=1.16-1.18\cdot6\cdot0.0676$.
For $d_{ie}>0$ one has $C_{ie}\ge d_{ie}H_{ee}$.
The negative charges $C_{ie}(2d_{ie}m_e-C_{ie})$ at the endpoints
therefore pay at least $2(2M-2d)a_eH_{ee}$ for a nonloop and
at least $(4M-2d)a_eH_{ee}$ for a loop. Both suffice for
$3H_{ee}^2/4$ in (8).

For the remaining terms, fix $e$. Cauchy–Schwarz in the probability
law $\mathbb E_e$, and then with probabilities $v_f/v$, gives
$$
 \sum_{i\notin e} C_{ie}^2+\sum_{f\ne e}\tfrac14 N_{ef}H_{ef}^2
 \le a_e^2\,\mathbb E_e\left[v f_0''(v)^2\sum_{f\ne e} v_f
              \left(\sum_{i\notin e}d_{if}^2+N_{ef}/4\right)\right].
$$
For the $H$ terms use $v_f^2\le v v_f$. The convention at $v=0$
is zero. The following table bounds the factor multiplying $a_f$
after taking out $2.14$. The last column is the product of the second
column with the sum of the next two.

| Distinct edges $e,f$ | $\mathbb E_e W_f$ | $\sum_{i\notin e}d_{if}^2$ | $N_{ef}/4$ | Bound |
|---|---:|---:|---:|---:|
| disjoint | 1 | $\le4$ | $\le1.5$ | 5.5 |
| both nonloops sharing a vertex | 2 | 1 | $\le1$ | 4 |
| $e$ loop sharing a vertex with $f$ | 3 | 1 | $\le0.5$ | 4.5 |
| $f$ loop sharing a vertex with $e$ | 3 | 0 | $\le0.5$ | 1.5 |

This proves $\|b_0\|^2\le\operatorname{Var}f_0(v)+5.5\cdot2.14u A_2$.
In (4) the $Y$ coefficient obeys $|n_e-0.576m_e|\le m_e/2+0.12a_e$,
so its squared contribution less $\alpha m_e^2$ is at most $J_1(u)a_e^2$,
where
$
 M_1(u)=2.025(1-4u/(1+24u)),\qquad
 J_1(u)=(M_1(u)/2+0.12)^2-\alpha M_1(u)^2 .
$
Indeed, the tilt by $W_e$ increases $v$ under the gamma coupling.
Thus $m_e/a_e\le2.025\,\mathbb E(1+4v)^{-1}\le M_1(u)$ by
$\mathbb E[v/(1+4v)]\ge u^2/(u+4\mathbb Ev^2)$ and (5).
The quadratic defining $J_1$ increases on the nonnegative axis.
For the $X$ contribution use
$\|w\|^2-\alpha\|r\|^2\le c\|w+0.4r\|^2$ by completion of a square,
where $w=P_2(f_2+0.576 f_0)$ and $r=P_2 f_0$. Bounding projections
by centered norms yields
$$
 4\mu L\le\mathbb E\|\Phi(v)-\Phi(u)\|^2+
                   (J_1(u)+5.5\cdot2.14u)A_2.                     \tag{9}
$$

## 4. Paying for (9) with the support deficit

Write $\mathcal D=\psi(u)-\mathbb E\psi(v)$.
First, integrating the lower bound on $W$ in (3) twice yields
$$
 \psi(u)+(v-u)\psi'(u)-\psi(v)
       \ge\frac{3.04(s(v)-s(u))^2}{3.2^2 s(u)}.
$$
This follows also by taking the tangent deficit of $6.08s/3.2^2$.
In the $s$ coordinate the speed of $\Phi$ is at most $2/3.2$ times
the last bound in (3). Since $1\le s(u)<1.104$, the average of
that bound between $s(u)$ and any $s(v)\ge1$ is at most
$F(u)=2.127-2.875(s(u)-1)+19(s(u)-1)^2/3$. Indeed the bound
is nonincreasing and the largest average is over $[1,s(u)]$,
where we integrate the displayed quadratic.
Consequently
$$
 \frac{\mathbb E\|\Phi(v)-\Phi(u)\|^2}{4\mu}
       \le X(u)\mathcal D,\qquad X(u)=\frac{s(u)F(u)^2}{3.04\mu}.     \tag{10}
$$

To control the $A_2$ term, put $U_i=\sum_e d_{ie}v_e$. Integration
by parts for the independent exponentials gives
$\mathbb E[(v-u)F_1(v)]=\mathbb E[K F_1'(v)]$ with
$$
 K=\sum_{e=\{i,i\}} a_e(1+T_i/2)U_i+
 \tfrac12\sum_{e=\{i,j\},\,i\ne j} a_e((1+T_j)U_i+(1+T_i)U_j).
$$
Here each edge occurs once. For a loop use
$-(e^{-x}(x+x^2/2))'=e^{-x}(x^2/2-1)$ and $T_i\partial_i v=U_i$.
For a nonloop average the expansions
$T_iT_j-1=(T_i-1)T_j+(T_j-1)$ and its transpose.
In particular $\mathbb EK=J$ by $F_1(v)=v$. Substituting
$F_1(v)=\psi'(u+t'(v-u))$ and integrating $0\le t'\le1$ gives
$$
 \mathcal D=\int_0^1 t'\,\mathbb E[K W(u+t'(v-u))]\,dt'.
$$
All expectations exist by (3) and exponential moments.

Under weight $K/J$, the mean of $v$ is at most $8.4u$.
To see this expand $U_i$ into edges $f$ containing $i$. Under the
base weight $W_f$, the mean of each $W_g$ is at most six. For a
loop summand, the extra factor $1+T_i/2$ mixes this law with its
tilt by $T_i$, with proportion at most $3/5$ for the tilt.
Three unit increments of gamma shapes give mean at most ten for
$W_g$ (at most $4\cdot5/2$ on a loop and $3\cdot2$ on a nonloop).
Thus the mixture gives at most $6+(3/5)(10-6)=8.4$.
In a nonloop summand the extra tilt is by $T_j$ with $j\ne i$.
Since $f$ contains $i$, no exponent exceeds two after the increment,
and the mean is at most six.

Now apply Jensen to the convex decreasing $W_*$ under the product
of this weighted law and density $2t'$ of mean $2/3$. By (5),
$$
 \tfrac12 J W_*(89u/15)\le\mathcal D\le0.8J\le4u^2,\qquad
 L\le(X(u)+Y(u))\mathcal D,\quad
 Y(u)=\frac{J_1(u)+5.5\cdot2.14u}{6\mu W_*(89u/15)}.              \tag{11}
$$

Finally let $B_t(u)$ be the [DS §3 baseline](../coupled-p14-codex-4db8/DIAGONAL.md#3-paying-for-the-response-from-the-law-of-the-support)
with the two scalar defenders set to zero,
$$
 B_t(u)=t^2-2\ell t+2p\beta^2-P\nu^2-\kappa u+\psi(u)
                      +\frac{(f_5(u)-2P\nu)^2}{4\mu}.
$$
The change $f_5(u)\mapsto\mathbb E f_5(v)$ is between
$-\mathcal D$ and $15.5\mathcal D$ by (3) and Taylor's formula.
By Cauchy–Schwarz and $\mathbb Ev^2\le6u^2$,
$\mathbb E[v/(1+7v)]\ge u/(1+42u)$.
The other factor in the difference of squares, after division by
$4\mu$, is at least $-0.03$ as in DS since $f_5(u)\ge0.2$ on
this interval. Therefore the scalar square increases by at most
$S(u)\mathcal D$, where
$$
 S(u)=\max\left(0.03,\frac{15.5}{4\mu}
  \left(0.768-2.4u\left(\frac1{1+7u}+\frac1{1+42u}\right)-4P\nu\right)\right).
$$
Insert (11) in the coupled bound to get
$$
 V-\varepsilon e_R^2
   \le B_t(u)-(1-X(u)-Y(u)-S(u))\mathcal D.                         \tag{12}
$$
This also holds for $u=0$, when all remote charges vanish.

## 5. Interval checks

The [graph replay](../../code/overlap-p14-codex-4db8/graph.py)
recomputes the visible quadrature, interpolation polynomials and
uniform bounds of [DS §4](../coupled-p14-codex-4db8/DIAGONAL.md#4-checking-the-scalar-bounds-on-the-half-line).
It uses the same stored H8GEN curvature input as DS. For (3)
subdivide each interval of width $1/32$ in $\log v$ into 32 parts,
with the DS error $10^{-15}$ per raw bracket. On $[0,e^{-12}]$ use
the endpoint derivative enclosures from DS and the bounds
$|f_i''|\le75$, $|f_0'''|\le9375$, $|f_5'|\le32$.

For $v\ge e^8$, DS gives $|vf_i'|\le1/\sqrt v$ and
$|f_5|\le2/\sqrt v$. Also $|v^2 f_0''|\le2/\sqrt v$ by (23)
there, since $|3-2w^2|e^{-w^2}\le3$, $\sqrt{R_0}\ge A>0.9$
and $[x^2g_{\rm vis}]\le\pi/2$ by Cauchy–Schwarz. Here
$g_{\rm vis}$ is the visible polynomial of DS §4. The replay checks
the resulting tail inequalities at $e^8$ using decreasing upper bounds.

For (12) take cells $[x,y]$ of width $10^{-4}$ in $u$.
Bound $X$ by $s(y)F(x)^2/(3.04\mu)$, $Y$ by replacing $J_1(u)$ by
$J_1(x)$ and the other occurrences of $u$ by $y$, and $S$ by $S(x)$.
Write $d_*$ for one minus the sum of these upper bounds. By (11)
the subtracted term in (12) is bounded below for either sign by
$
 \rho\min\left(\tfrac12 x^2 W_*(89y/15)d_*,\;0.8 y^2 d_*\right).
$
For the baseline use the larger endpoint value in each variable and
add $5(y-x)^2/8$, by convexity in $t$ and $\partial_u^2 B_t\ge-5$
as in DS. Each resulting lower bound on the margin is affine in
$\rho$. At $\rho=0,2,5$ the replay certifies more than $15,105,201$
ppm respectively in every cell. Linear interpolation on the two
intervals proves (1).

Run from the repository root with Python and python-flint.
Neither replay reads cached quadrature values.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/radial.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/graph.py
~~~
