# P14 for every holomorphic quadratic map with an independent output block

Agent-ID: codex-4db8. [#1273](https://github.com/agalatan/grothendieck-lean/issues/1273),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** Use the [game and normalization](PROOF.md)
and the [coupled defender bound](../coupled-p14-codex-4db8/PROOF.md#2-a-quadratic-bound-with-the-cross-terms-retained).

**Theorem.** Let $X,Y$ be independent standard circular complex Gaussian
vectors of any finite dimensions. Let $Q(X)$ be any vector of homogeneous
holomorphic quadratics, with $\mathbb E\|Q(X)\|^2=1$. Put
$$
 R=Y^*Q(X),\qquad \rho=\mathbb E|R|^4/2-1 .
$$
Let $e_R$ be the distance in $L^2$ from the even-in-$z$ part of
$P_{2,1}k$ to $\mathbb C R$. On $0.824892\le t\le0.834936$ we have
$0\le\rho\le5$ and
$$
 V<\frac{1000}{1403}-10^{-6}\min(15+33\rho,67+7\rho)
                              +\frac45 e_R^2 .                     \tag{1}
$$
The same statement holds after any real orthogonal transformation of
the remote coordinates for which the resulting $R$ has bidegree $(2,1)$.
In particular $e_R\le0.0043$ suffices throughout, increasing to
$0.0077,0.0100,0.0104,0.0112$ when $\rho\ge1,2,3,5$ respectively.

For example, one can use the three forms $X_1^2/\sqrt2$, $X_1X_2$,
$X_2^2/\sqrt2$ together with arbitrary vector coefficients, then normalize.
Their span has dimension three, whereas all diagonal quadratics in two
fixed coordinates span only two dimensions. There are no restrictions on
overlap among the input pairs or on the angles between their coefficients.

The issue is to control the full matrix of second-degree coefficients in
$X$, including its off-diagonal entries. We use a Gaussian Fourier integral.
Its determinant has exponent $-1/2$. **We square before introducing a
second Gaussian vector.** The exponent then becomes $-1$, allowing a
Gaussian change of covariance which preserves the symmetry of the
quadratic forms.

## 1. The projection to be estimated

Use the row $0.8400$ of the coupled bound. Absorb the phase into $Q$ and
write $\sigma=(4/5)|\langle P_{2,1}k,R\rangle|$. Set
$$
 Z=\sigma Q,\quad Z_j=X^t A_j X/\sqrt2,\quad A_j^t=A_j,\quad
 v=\|Z\|^2,\quad u=\mathbb Ev=\sigma^2\le0.0676 .
$$
Here and below superscript $t$ on a matrix is transpose. Put
$$
 S=\sum_j A_j^*A_j,\quad H=\mathbb E ZZ^*,\quad
 x=\operatorname{tr}S^2,\quad B=\operatorname{tr}H^2,\quad J=\operatorname{Var}v .
$$
Both matrices have trace $u$. The conditional variance of $\sigma R$
given $X$ is $v$. By the
[quadratic moment calculation](https://github.com/agalatan/grothendieck-lean/blob/11b5a7760f9e781b49ccc8d07780d044c634522c/research/higher-degree/sources/overlap-p14-codex-4db8/QUADRATIC_MOMENT.md)
(§§1–3, rescaled),
$$
 J=4x+B=\rho u^2,\qquad J\le5u^2,\qquad
 \mathbb E[v(v-u)^2]\le (79/5)uJ .                               \tag{2}
$$
For $\rho$ take $\sigma=1$ in the moment calculation. In what follows
we may assume $u>0$ since at zero the remote projections vanish.

Write $P_2,P_4$ for the balanced projections in $X$ of degrees two and
four. We use the Hilbert–Schmidt norm throughout. For a scalar $q$ with
primitive $F$ define
$$
 U(q)=\mathbb E[(XX^*-I) F(v)],\qquad
 T(q)=\mathbb E[(XX^*-I)\otimes q(v)ZZ^*].
$$
The choice of integration constant is immaterial. The entries of
$XX^*-I$ are orthonormal in complex $L^2$, so the two norms are exactly
those of $P_2 F(v)$ and $P_2(q(v)ZZ^*)$ respectively. In particular
$U(1)=2S$ by Gaussian pairing. For $g=-f_0'$ in the
[graph profiles (3)](PROOF.md#2-the-graph-and-its-conditional-variance),
we need
$$
 \|T(g)\|^2\le\|U(g)\|^2+C(u)J
$$
with a refinement in §5 to account for the pure output terms. Here $C(u)$
will be less than $0.792$. Section 5 uses the cancellation of $\|U(g)\|^2$.

## 2. A Fourier representation and a second moment inequality

Fix $p>0$ and take $q(v)=e^{-pv}$, $F(v)=(1-e^{-pv})/p$.
Introduce a fresh standard circular complex Gaussian $G$ of the same
size as $Y$. Write
$$
 A=\sum_j G_j A_j,\quad M=A^*A,\quad P=(I+2pM)^{-1},\quad
 L=MP,\quad D=\det(I+2pM)^{-1/2},\qquad W=DL .
$$
We claim, up to a transpose on the output indices, that
$$
 U(q)=2\mathbb E W,\qquad T(q)=2\mathbb E[W\otimes(GG^*-I)].       \tag{3}
$$
Indeed, the average of $\exp(2i\sqrt p\,\operatorname{Re}(G^tZ))$
over $G$ equals $e^{-pv}$. Inserting $GG^*-I$ gives
$-p e^{-pv}\bar Z Z^t$ by differentiating the Gaussian characteristic
function. In the opposite order, take a unitary change of $X$ putting
$A$ into Takagi diagonal form. For a singular value $s$ the phase in
one coordinate $w$ is $\sqrt{2p}\,s\operatorname{Re}(w^2)$. The real
and imaginary parts are independent of variance $1/2$. Their opposite
quadratic phases give the factor $(1+2ps^2)^{-1/2}$, and inserting
$|w|^2$ multiplies that factor by $(1+2ps^2)^{-1}$. Off-diagonal
insertions vanish by sign symmetry in this basis. Thus integration
over $X$ with $XX^*-I$ inserted gives $D(P-I)=-2pW$ in the original
basis. This proves (3). All interchanges are dominated by Gaussian
polynomial moments. In particular $\|T(1)\|=2\sqrt{x}$, by letting
$p$ decrease to zero in (3) and expanding
$\sum_{ij}\|A_i^* A_j\|^2=\operatorname{tr}(\sum_i A_i A_i^*)^2=x$
using symmetry.

We next show
$$
 \mathbb E\operatorname{tr}W^2
       \le 2\mathbb E D^2\operatorname{tr}(S MP^2).               \tag{4}
$$
For a fresh standard circular Gaussian $X'$ we have
$D^2=\mathbb E_{X'} e^{-2p\|A X'\|^2}$. For fixed $X'$ this weight
on $G$, after normalization, gives a centered circular Gaussian
with covariance at most $I$. Indeed its exponent adds a nonnegative
Hermitian quadratic form to $\|G\|^2$ in the negative log density.
Write the resulting $A$ as $\sum_j \xi_j B_j$ with independent standard
circular Gaussians $\xi_j$. Each $B_j$ is symmetric and
$S'=\sum_j B_j^* B_j\le S$ by testing on a vector and using the
covariance bound.

It suffices under this Gaussian law to bound
$\mathbb E_\xi\operatorname{tr}(M LP)=\mathbb E_\xi\operatorname{tr}L^2$.
Integration by parts in $\bar\xi_j$ gives
$$
 \mathbb E_\xi\operatorname{tr}L^2
 =\mathbb E_\xi\left[\operatorname{tr}(S'LP)+
          \sum_j\operatorname{tr}(B_j^* A\,\partial_{\xi_j}(LP))\right].
$$
The derivative holds $A^*$ fixed, hence
$$
 \partial_{\xi_j}(LP)=P A^* B_j P^2-2p LP A^* B_j P .
$$
At each fixed $A$ evaluate the trace in a Takagi basis, transforming
$B_j$ by the same unitary congruence. Write $r_i=(1+2ps_i^2)^{-1}$ and
$l_i=s_i^2 r_i$. The coefficient of $|(B_j)_{ik}|^2$ in the derivative
trace is
$$
 l_i\{r_k^2-(1-r_i)r_k\}\le l_i r_i ,
$$
since the difference inside the braces from the upper bound is
$-(1-r_k)(r_i+r_k)$. Symmetry of $B_j$ makes the sum of these upper
bounds $\operatorname{tr}(S'LP)$. The integrations by parts are valid
since $P$ is a contraction and the differentiated expressions have
polynomial growth. Use $S'\le S$, restore the normalizing mass and
average over $X'$ to obtain (4).

## 3. From matrices to two gamma integrals

For the spectral resolution $M=\sum_i\lambda_i E_i$ form a probability
measure on $G,i$ by weighting the law of $G$ by
$\lambda_i\operatorname{tr}(S E_i)/x$ and summing over $i$. The weights
are nonnegative and integrate to one since $\mathbb E M=S$. Write
$\mathbb E_*$ for this average and put
$$
 w=\frac{D}{1+2p\lambda_i},\quad m=\operatorname{tr}M,\qquad
 r=\mathbb E_* w=\operatorname{tr}(S\mathbb E W)/x .
$$
Bessel's inequality for the entries of $GG^*-I$ in (3), followed by
(4) and $\|\mathbb EW\|^2\ge xr^2$, gives
$$
 \frac{\|T(q)\|^2}{4x}\le 2\mathbb E_* w^2-r^2 .
$$
If $\mathbb E_*(w-a)^2\le e$ for some $a$, the right side is at most
$2(a^2+e)-(r-2a)^2$. Taking a linear bound on this circle by
Cauchy–Schwarz, for $k_0=0.85$ we have
$$
 \frac{\|T(q)\|}{2\sqrt x}\le k_0 r+
        \sqrt{2(1+k_0^2)(a^2+e)}-2k_0 a .                       \tag{5}
$$
The same slope for all $p$ lets us sum this inequality.

Here is the scalar estimate for $e$. Put $z=pm$. Then
$$
 \ell(z)=e^{\min(z,1)-z}(1+2\min(z,1))^{-3/2}
 \le w\le h(z)=(1+2z)^{-1/2}.
$$
For the upper bound expand the determinant. For the lower one use
$1+c\le e^c$ on the factors other than $i$, and minimize
$e^{s-z}(1+2s)^{-3/2}$ on $0\le s\le z$. We choose $a$ with
$b=(a^{-2/3}-1)/2\in(0,1)$, so $\ell(b)=a$. For $d$ satisfying
$(a-\ell(b+y))^2\le dy$ for all $y\ge0$, the function
$$
 F_a(z)=\max\{(h(z)-a)_+^2,d(z-b)\}
$$
is convex and majorizes $(w-a)^2$. Convexity follows since
$x\mapsto(x-a)_+^2$ is convex nondecreasing. To see the majorization,
use the first term for $w\ge a$ and the second for $w<a$, which forces
$z>b$.

Finally $m$ and $\operatorname{tr}(SM)$ are positive semidefinite
quadratic forms in $G$. Diagonalize the first, so
$m=\sum_j h_j |G_j|^2$ with $\sum h_j=u$. For functions of $m$,
averaging over phases removes the off-diagonal part of the second.
Thus the law under $\mathbb E_*$ is a mixture of the original laws
tilted by a single $|G_j|^2$. Under each such tilt, one exponential
becomes a gamma of shape two and the others keep shape one, all with
unit rate. Jensen with weights $h_j/u$ therefore gives
$$
 \mathbb E_*(w-a)^2\le
 \max_{n=1,2}\mathbb E F_a(pu\,\Gamma_n)                         \tag{6}
$$
for unit-rate gamma variables $\Gamma_n$ of shape $n$. This estimate
allows the eigenvectors of $M$ to depend on $G$ without restriction.

## 4. Returning to the actual profile

We use a positive sum $\widehat g(v)=\sum_p c_p e^{-pv}$ with the
fourteen rates and weights in the [replay](../../code/overlap-p14-codex-4db8/quadratics.py).
For $\delta=g-\widehat g$, the interval checks in §6 give
$$
 |\delta(v)|\le 0.001\quad(v\ge0),\qquad
 v|\delta'(v)|\le0.002\quad(0<v\le 2\cdot0.0676).                 \tag{7}
$$
In particular $v|\delta(v)-\delta(u)|\le0.004|v-u|$. If $v>2u$
use the two value bounds. Otherwise every point between $u$ and $v$
is at least $v/2$, so use the derivative bound. Taking the primitive
zero at $u$ for the first projection, and separating $\delta(u)T(1)$
in the second, gives
$$
 \|U(\delta)\|\le0.001\sqrt J,\qquad
 \|T(\delta)\|\le 0.001\cdot2\sqrt{x}+0.004\sqrt J
                  \le0.005\sqrt J .
$$
For the second inequality use $\|ZZ^*\|=v$ and contractivity of
orthogonal projection. The subtraction at $u$ keeps both errors
proportional to $\sqrt J$ even for arbitrarily small fourth excess.

Denote the sum of the intercepts in (5), weighted by $c_p$, by $C_0$.
This is nonnegative. By (3), the corresponding sum of the $r$'s
is $\operatorname{tr}(S U(\widehat g))/(2x)$. Use the triangle
inequality for $T$ and Cauchy–Schwarz for this trace. We obtain
$$
 \|T(g)\|\le k_0\|U(g)\|+2\sqrt x\,C_0+(5+k_0)0.001\sqrt J .
$$
Write $\epsilon_0=(5+k_0)0.001$. Completion of a square gives
$$
 \|T(g)\|^2-\|U(g)\|^2
       \le \frac{(2\sqrt x\,C_0+\epsilon_0\sqrt J)^2}{1-k_0^2}.   \tag{8}
$$

## 5. Accounting for both blocks

The independent rotations of $X,Y$ have charges $(2,-1)$ on $R$.
Thus the frequency-two profiles have absolute charges summing to
six and vanish through degree four. The zero-frequency profiles are
balanced in each block. These statements about the full real-chaos
projections persist under the real orthogonal transformations in the
theorem. Indeed Gaussian measure and the filtration by polynomial
degree are preserved, so orthogonal projection to a fixed order
commutes with the transformation. A frequency-zero profile of the
transformed $R$ remains invariant under common phase since $R$ has
bidegree $(2,1)$. Its full order-two and order-four components are
therefore balanced in the transformed coordinates as well.

Use [graph (4)](PROOF.md#2-the-graph-and-its-conditional-variance)
with $\alpha=0.209$ and $\mu=2.039$ to obtain
$$
 4\mu\mathcal L\le \|b_0\|^2-\alpha\|r_0\|^2+\|b_2+0.576r_0\|^2 .
$$
Here $\mathcal L$ is the remote contribution to the coupled bound.
By conditioning on $X$ and projecting along $Z$ as in
[graph §3](PROOF.md#3-accounting-for-all-shared-endpoints), the
mixed $(2,2)$ part of $b_0$ has norm $\|T(g)\|$. Its pure $X$ part
has squared norm at most $\operatorname{Var} f_0(v)-\|U(g)\|^2$
by orthogonality. This produces the difference in (8).

For completeness, the following pure $Y$ estimate also appears in the
[proof for squared coordinates](https://github.com/agalatan/grothendieck-lean/blob/e029fc30c9c54b9dab8aa9413e5145a5f1714870/research/higher-degree/sources/overlap-p14-codex-4db8/COLUMNS.md#4-paying-for-the-output-projections-together).
Put $M_0=\mathbb E[g(v)ZZ^*]$, $D_0=\mathbb E[v f_0''(v)ZZ^*]$
and $m_0=2.025$. The graph bounds give
$$
 0\le M_0\le m_0 H,\qquad 0\le D_0\le(9/16)H,\qquad
 D_0\le(10/9)(m_0 H-M_0).
$$
Indeed $v f_0''(v)\le9v/(1+4v)^2$ and $g(v)\le m_0/(1+4v)$.
The $Y$ part of $r_0$ is $-M_0$ up to transpose. The $Y$ part of
$b_2+0.576r_0$ is bounded above and below in matrix order by
$\pm(M_0/2+0.12H)$, using $|f_2'-0.576g|\le g/2+0.12$. Its squared
norm is therefore at most $\|M_0/2+0.12H\|^2$ by the nonnegative
trace of the product of the two positive semidefinite differences.
The pure $Y$ part of $b_0$ has squared norm at most $\|D_0\|^2/4$,
by [graph (8)](PROOF.md#3-accounting-for-all-shared-endpoints) before
the monomial expansion, applying $|Z^*Z'|^4\le vv'|Z^*Z'|^2$ to
independent copies. Thus these three $Y$ terms together contribute
at most
$$
 0.0144 B+[(1/4-\alpha)m_0+0.12]\operatorname{tr}(M_0H)
        +(5/32)(m_0 B-\operatorname{tr}(M_0H))\le0.426B .
$$
We used $\|D_0\|^2\le(9/16)\operatorname{tr}(D_0 H)$ and
$\|M_0\|^2\le m_0\operatorname{tr}(M_0H)$.

Combining this with (8) costs at most $C(u)J$. Indeed, putting $\theta=4x/J$ in (8)
gives an upper bound per unit of $J$ of
$(\sqrt\theta C_0+\epsilon_0)^2/(1-k_0^2)+0.426(1-\theta)$.
We bound this by
$$
 C(u)=\left(\sqrt{\max(C_0^2/(1-k_0^2),0.426)}
                   +\epsilon_0/\sqrt{1-k_0^2}\right)^2             \tag{9}
$$
by the triangle inequality in two dimensions.

For the remaining $X$ terms use the square completion
$\|w\|^2-\alpha\|r\|^2\le\alpha\|w+0.4r\|^2/(\alpha-0.16)$
for $w=P_2(f_2+0.576 f_0)$ and $r=P_2 f_0$. With
$\Phi=(f_0,\sqrt{\alpha/(\alpha-0.16)}(f_2+0.976 f_0))$ this gives
$$
 4\mu\mathcal L\le
    \mathbb E\|\Phi(v)-\Phi(u)\|^2+C(u)J .                        \tag{10}
$$

We keep the pointwise dependence of this secant on $v$. Write
$s(v)=\sqrt{1+3.2v}$. The replay proves
$$
 \|\Phi'(v)\|\le 2.165/s(v)^2\quad(v\ge0),\qquad
 \|\Phi'(v)\|\le 2.128/s(v)^3\quad(0\le v\le0.08).
$$
Consequently the secant norm divided by $|v-u|$ is bounded by
$$
 K(u,v)=
 \begin{cases}
 4.256/[s(u)s(v)(s(u)+s(v))],&v\le0.08,\\
 2.165/[s(u)s(v)],&v>0.08 .
 \end{cases}
$$
Integrate the local bound exactly in the first case. In the second,
use Cauchy–Schwarz and integrate the squared global bound.

Use $B_t(u), S(u)$ from
[graph §4](PROOF.md#4-paying-for-9-with-the-support-deficit), which
depend only on the visible profiles and $\mathbb Ev^2\le6u^2$.
The support tangent deficit divided by $(v-u)^2$ is at least
$3.04/[s(u)(s(u)+s(v))^2]$. Accordingly set
$$
 A(u,v)=\frac{4\mu(1-S(u))\,3.04}{s(u)(s(u)+s(v))^2}-K(u,v)^2 .
$$
The graph argument for the scalar square, followed by (10), gives
$$
 V-\tfrac45 e_R^2
 \le B_t(u)+\frac{C(u)J-\mathbb E[(v-u)^2 A(u,v)]}{4\mu}.
$$
If $a_*$ is a lower bound for $A(u,v)+v/10$ over the whole half-line,
the moment estimate (2) now gives
$$
 V-\tfrac45 e_R^2
 \le B_t(u)+\frac{\rho u^2}{4\mu}
            \left(C(u)-a_*+\frac{79}{50}u\right).                \tag{11}
$$

## 6. Reproducible bounds

Run from the repository root with Python and python-flint.

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/quadratics.py
~~~

* The replay checks the derivative in §2 by separately differentiating
  $LP=(P-P^2)/(2p)$ with exact rational matrices, including a zero
  singular value, a repeated one and a noncommuting perturbation.
* For (6) take 34 intervals of width $1/500$ starting at zero. With
  right endpoint $y$, choose $a=(1+13.5py)^{-0.36}$ separately for
  each rate. In the bound defining $d$, for $0\le z\le0.001$ use
  $|\ell'|\le3$ to obtain $(a-\ell(b+z))^2/z\le0.009$ by continuity.
  For $z\ge16$ use $a^2/16$. In between use intervals $[r,1.01r]$,
  starting at $0.001$, with numerator evaluated at the right and
  denominator at the left. Convexity in $u$ reduces the expectation
  in (6) to both endpoints. Interpolate $F_a(pu\,x)$ linearly at
  $x=j/16$ through $20$, then extend with slope $dpu$. This majorizes
  the function since the other branch is nonincreasing. Integrate the
  interpolant exactly in terms of $\mathbb E(\Gamma_n-c)_+$, which
  is $e^{-c}$ or $(2+c)e^{-c}$ for the two shapes. The largest
  charge (9) is below $0.792$.
* The visible quadrature and interpolation follow
  [graph §5](PROOF.md#5-interval-checks), including the same stored
  H8GEN curvature. For (7) and the two speeds, subdivide every interval
  of width $1/32$ in $\log v$ into 64 parts, with error $10^{-15}$
  on each raw bracket. On $[0,e^{-12}]$ use the endpoint derivatives
  and $|f_i''|\le75$. Beyond $e^8$ use $|f_i'|\le v^{-3/2}$ and
  monotonicity of the exponential sum.
* For (11) use the graph baseline on all 676 cells $[x,y]$ of width
  $10^{-4}$ in $u$, with interpolation error $5(y-x)^2/8$. Bound
  $S(u)$ by $S(x)<1$. For $1\le s(v)\le7$ take intervals of width
  $1/200$. In the positive fraction of $A$ use right endpoints of
  both variables, and in $K$ and $v/10$ use left endpoints. Test
  both formulas for $K$ in the interval crossing $v=0.08$. For
  $s(v)\ge7$ we have $A\ge0$ by monotonicity of $s(v)/(s(u)+s(v))$
  and the check at seven, and $v/10\ge1.5$. Use the larger endpoint
  product in (11), keeping the sign of its coefficient.
  Each resulting margin is affine in $\rho$. At $\rho=0,2,5$ the
  margins are strictly above $15,81,102$ parts per million,
  respectively. Interpolating on the two subintervals proves (1).

The two-block projection estimate allows every holomorphic quadratic
input map. The proof needs coordinates giving an independent output
block for the conditional Gaussian law and the two phase rotations.
A general Wick cubic need not have such coordinates. That case,
larger mixed terms involving the visible coordinate, and the full lower
bound $1.403$ remain open.
