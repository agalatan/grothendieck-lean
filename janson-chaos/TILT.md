# Mixed variations and the conditional density at zero

[Strict nodal sign](NODAL_SIGN.md) · [Weighted limits](PROJECTIONS.md) · [Nodal tests](NODAL.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P, author only**.

Let $F$ attain the global maximum $M=\mathbb E|F|$ among unit real
chaoses of weighted degree $d$ on finitely or countably many independent
standard normals. Allow additional independent coordinates of any positive
integer weight. We write $F_j$ for a coordinate derivative and $w_j$ for
its coordinate's weight. The standard Gaussian density is $\varphi$.

We prove a third-order identity and two consequences.

* For all weight triangles, the cubic tensor (T) vanishes. This needs
  no assumption about the available weights, a Gaussian summand, or
  regularity of the zero level.

* If $F=X+\sigma G$ with an independent standard Gaussian of weight $d$
  and $\sigma>0$, then the original coordinates have zero mean under
  the probability measure with density $2\varphi(X/\sigma)/(M\sigma)$
  relative to their Gaussian law. There are also second- and third-order
  tensor identities and a quadratic bound on a derivative of this density.
* For a nonempty block of coordinates with weights $>d/2$ entering $F$
  nontrivially, the conditional variance $V$ may vary and approach zero.
  The corresponding identities (7)–(9) below involve the gradient of
  the conditional density weighted by $V$ or by pairs of coefficients.
  No negative moment of $V$ is assumed.

These conditions leave open the exclusion of nonlinear maximizers.

## The exact second variation in a derivative direction

For every direction $H$ of weight $d$, the first variation gives
$$
 \mathbb E[\operatorname{sgn}(F)H]=M\mathbb E[FH].
$$
Indeed $\Pr(F=0)=0$ by [independent cloning](ZERO_BIAS.md).
For a coordinate $x_j$ consider $g(u)=\mathbb E|F+uF_j|$.
Even at a singular level,
$$
 g(u)=M+u\mathbb E[\operatorname{sgn}(F)F_j]
             +\tfrac12u^2 M\mathbb EF_j^2+o(u^2).               \tag{1}
$$
To see this, translate $x_j$ by $u$. Its translated Gaussian integral
is $\mathbb E[|F|\exp(ux_j-u^2/2)]$. Taylor expansion of the polynomial
in that coordinate gives the translated argument
$F+uF_j+u^2 F_{jj}/2+O_{L^1}(|u|^3)$. By dominated convergence the
quadratic correction inside the absolute value contributes
$u^2\mathbb E[\operatorname{sgn}(F)F_{jj}]/2+o(u^2)$.
The difference of the two second derivatives is
$$
 \mathbb E[(x_j^2-1)|F|-\operatorname{sgn}(F)F_{jj}]
 =\mathbb E[\operatorname{sgn}(F)(x_jF_j-F_{jj})]
 =M\mathbb EF_j^2 .
$$
Here ordinary Gaussian integration by parts applies to $|F|$ using
its weak derivative. The raising operator $x_j-\partial_j$ takes
$F_j$ back to weight $d$, so first variation and adjointness give
the last equality. The linear coefficient follows by the same integration
by parts. Each argument works by slicing in the single coordinate.

In (1) we may replace $u$ by $uK$ for a centered unit random variable
$K$ independent of the original coordinates and average. The linear term
then vanishes. The error divided by $u^2$ is dominated by a constant
times $K^2$, since the remainder in (1) divided by the squared argument
is bounded both near zero and away from zero by the linear growth of $g$.
We use fresh $K$ of weight $w_j$ so that $F_jK$ is admissible.

## A cubic tensor for arbitrary weights

Let $v$ be supported on a fixed finite set of coordinates, put
$D=v\cdot\nabla$, $\xi=v\cdot x$, and write $\sigma_F=\operatorname{sgn} F$.
Define the cubic form
$$
 C(v)=\mathbb E\left[|F|(\xi^3-3\|v\|^2\xi)
                -3\sigma_F\xi D^2F+2\sigma_F D^3F\right].
$$
Write $C_{ijk}$ for its symmetric trilinear coefficients, so
$C(v)=\sum_{i,j,k} C_{ijk}v_iv_jv_k$. Then
$$
 \boxed{C_{ijk}=0\quad\text{if }w_i,w_j,w_k
                        \text{ satisfy the triangle inequalities}.} \tag{T}
$$
This includes repeated indices and equality in a triangle inequality.

First we justify a third-order expansion despite the absolute value.
The [Gaussian perturbation bound](ZERO_BIAS.md) gives
$\Pr(|F|\le u)\le C_0 u$ for $0<u\le1$, since its positive kernel
$k_u(x)=k_1(x/u)/u$ is bounded below by a positive constant times
$1/u$ on that interval. In $\mathbb E|F+tDF|$ change variables to
$y=x+tv$. The density multiplier relative to Gaussian measure in $y$
is $e^{t\xi-t^2\|v\|^2/2}$ with $\xi=v\cdot y$. The argument of the
absolute value becomes
$$
 F(y)-\tfrac12t^2D^2F(y)+\tfrac13t^3 D^3F(y)+O_{L^2}(t^4).
$$
All bounds here may be taken uniformly on the fixed finite-dimensional
unit sphere of $v$. Taylor expansion only involves finitely many
derivatives with all finite moments. The density multiplier is bounded
in every fixed $L^q$ for $|t|\le1$.

After discarding the fourth-order remainder by Lipschitz continuity,
write the remaining perturbation as $t^2 J$, with $J$ bounded in every
fixed $L^q$ uniformly. The linearization error is at most
$2t^2 |J|\mathbf1_{\{|F|\le t^2 |J|\}}$.
On $|J|\le |t|^{-1/4}$, Hölder with the density multiplier in $L^4$
bounds its translated expectation by
$O(|t|^{7/4}(|t|^{7/4})^{3/4})=o(|t|^3)$.
On the complement use
$|J|\mathbf1_{\{|J|>|t|^{-1/4}\}}\le |t|^{5/4}|J|^6$
and Cauchy–Schwarz. Expanding the density multiplier thus gives
$$
 \mathbb E|F+tDF|=M+t\mathbb E[\xi|F|]
 +\tfrac12t^2\mathbb E[|F|(\xi^2-\|v\|^2)-\sigma_F D^2F]
 +\tfrac16t^3 C(v)+o(|t|^3).
$$
The normalized remainder on the unit sphere is also bounded for
$|t|\ge1$ by linear growth of the original expectation and boundedness
of the coefficients. Consequently we may average this formula over a
fresh random $v$ with finite third moment by rescaling $t$ by $\|v\|$
and applying dominated convergence.

For positive integers $a,b,c$ satisfying the triangle inequalities
and with even sum, put independent fresh standard normals on the three
edges of a triangle. The edge between the vertices of weights $a,b$
has weight $(a+b-c)/2$, and cyclically. Replace zero-weight edges by
the constant one. The product at each vertex of its incident variables
is centered, has unit variance and the required weight. The expectation
of the product of the three vertex variables is one. This construction
also works with repeated weights and in the equality case of a triangle
inequality.

Take $v$ to be a sum of the three coordinate vectors $e_i,e_j,e_k$
multiplied by their respective fresh vertex variables and arbitrary real
coefficients. The direction $DF$ has weight $d$ and is orthogonal to
$F$. Upon averaging the expansion the linear term vanishes. Cross terms
between distinct weights disappear by orthogonality of the fresh
variables. Within each equal-weight block the quadratic coefficient
is $M\mathbb E[(DF)^2]/2$ for the corresponding block, by (1)
applied after an orthogonal rotation within the block. The averaged
quadratic coefficient therefore exactly matches the expansion of
$M\sqrt{1+t^2\mathbb E[(DF)^2]}$. Maximality for both signs of $t$
forces $\mathbb E_v C(v)=0$. Taking the coefficient of the product
of the three real parameters gives (T). When $w_i+w_j+w_k$ is odd,
(T) follows directly by sending each coordinate $x_\ell$ to
$(-1)^{w_\ell}x_\ell$, which multiplies each integrand in $C_{ijk}$
by $-1$.

## An independent Gaussian component

Suppose $F=X+\sigma G$, $0<\sigma\le1$, where $X$ is a function of the
other coordinates $x$. Set $p(z)=\varphi(z/\sigma)/\sigma$ and
$h(z)=\mathbb E_G|z+\sigma G|$. Thus $h''=2p$ and $h'''=2p'$.
First variation against $G$ gives $2\mathbb E p(X)=M$. For every old
$A$ of a single weight $m<d$, varying along $AZ$ with a fresh standard
Gaussian of weight $d-m$ gives
$$
 \mathcal D(A):=\mathbb E[(M/2-p(X))A^2]\ge0.
                                                               \tag{2}
$$
Equality holds for $A=1$ and $A=X_i$ by (1). In particular the tilted
law $2p(X)d\gamma/M$ has second-moment matrix at most the identity on
each coordinate block of equal weight below $d$.

Use vertices indexed by old derivatives $X_i$ of complementary weights
$w_i$, or by $A_0=1$ of complementary weight $w_0=d$. Write $A_i=X_i$.
Multiply each coefficient by its fresh vertex variable $K_i$, using a
separate vertex for each occurrence. For a linear combination $H$ of
the three resulting directions, $\mathbb E[FH]=0$.
The quadratic form $\mathbb E[(M/2-p(X))H^2]$ is positive semidefinite
on their span by maximality, and zero on each generator by (2).
It therefore vanishes throughout the span. Expanding
$\mathbb E h(X+tH)\le M\sqrt{1+t^2\mathbb EH^2}$ for both signs of $t$
forces $\mathbb E[p'(X)H^3]=0$. The derivatives are bounded from order
one onward, and the directions have finite moments of all orders.
Polarization and the triangle construction yield
$$
 \mathbb E[p'(X)A_i A_j A_k]=0
 \quad\text{if }w_i,w_j,w_k\text{ satisfy the triangle inequalities}.
                                                               \tag{3}
$$
When the weight sum is odd the same identity follows by replacing every
old coordinate $x_\ell$ by $(-1)^{w_\ell}x_\ell$. This sends $X$ to
$(-1)^dX$ and each $A_i$ to $(-1)^{d-w_i}A_i$, including $A_0$.

Taking two or one occurrences of $0$ in (3) gives
$$
 \boxed{\mathbb E[x_i p(X)]=\mathbb E[p'(X)X_i]=0},\qquad
 \mathbb E[p'(X)X_iX_j]=0\quad(w_i+w_j\ge d).
                                                               \tag{4}
$$
Coordinates of weight above $d$ are unused. Applying Gaussian integration
by parts twice to $h'(X)=\mathbb E_G\operatorname{sgn}(F)$ gives
$$
 \mathbb E[(x_ix_j-\delta_{ij})\operatorname{sgn}(F)]
 =\begin{cases}
 0,&w_i+w_j>d,\\
 M X_{ij},&w_i+w_j=d .
 \end{cases}
$$
Indeed $X_{ij}$ is zero or constant in these two cases, respectively.
In the equality case this also follows from first variation.

One obstruction follows by taking the closed $L^2$ span $\mathcal A$
of all the products in (3). For $X\ne0$ we have
$$
 \operatorname{dist}_2(X,\mathcal A)
 \ge\frac{\mathbb E[X^2 p(X)]}{\sqrt{\mathbb E[X^2 p(X)^2]}}>0 .
$$
Indeed $X p(X)=-\sigma^2p'(X)$ is orthogonal to this span.
For example a centered quadratic $X$ of weight $d$ always lies in it.
In finite dimension split into the complementary weight blocks
$w,d-w$. Each bilinear block $x^\top B y$ can be written as a linear
combination of products of its two gradients by a singular value
decomposition. On the equal-weight block diagonalize the quadratic
form and use the squares of its derivatives and constants.
The same argument in countably many variables uses the singular value
and spectral decompositions of Hilbert–Schmidt operators, with centered
partial sums converging in $L^2$. Products of directional derivatives
are limits of products of finite linear combinations of derivatives
by hypercontractivity. Thus no nonzero pure quadratic $X$ can occur
in this model.

### A necessary gap in the lower grades

**P, author only** · codex-15dd · [#1081](https://github.com/agalatan/grothendieck-lean/issues/1081).
Assume $F=X+\sigma G$ as in (2), with $\sigma>0$ and $X\ne0$
an ordinary order-$d$ chaos on weight-one coordinates, $d\ge3$.
Let $V_j$ here refer to the old variables alone. Denote by $D_j$
the bounded positive operator on $V_j$ with quadratic form
$\mathcal D$ of (2). It is half the deficit operator in the
[boundary construction](MELLIN.md#a-boundary-form-and-the-lower-sign-projections)
when restricted to old variables. Indeed
$\eta\mathbb E_G|X+\sigma G|^{-1+\eta}\to2p(X)$ pointwise.
Splitting at absolute value one gives the uniform bound
$2\|p\|_\infty+1$ for $0<\eta<1$, so dominated convergence applies.
Put
$$
 r=\max\{1,\lceil(d-2)/3\rceil\}.
$$
Then $D_r\ne0$ on a countably infinite old coordinate space of weight one.
Moreover **$D_k$ is noncompact for every $r<k<d$** on a countably
infinite old space. If the partial Laplacians of $X$ converge to zero
in $L^2$ along some exhaustion, we may take $r=1$ in both statements.

**Descent.** Take a finite-coordinate unit $H\in V_j$, $j<k$, and
multiply by the normalized Hermite polynomial of degree $k-j$ in an
escaping coordinate $x_n$ outside its support. The resulting vectors
$H_n$ are orthonormal. We have
$$
 \lim_n\langle D_k H_n,H_n\rangle=\langle D_j H,H\rangle .
$$
Indeed approximate $p(X)$ in $L^2$ by finite-coordinate conditional
expectations. The fourth moments of $H_n$ are uniformly bounded, and
for each approximation the identity follows by independence for large
$n$. Thus the essential norm of $D_k$ is at least $\|D_j\|$ by density,
since any compact operator sends this sequence to zero in norm.
In particular it suffices to exclude simultaneous vanishing of every
$D_j$ for $0\le j\le r$. When there are finitely many old variables,
the same exclusion works on that original space without descent.

**Products of directions with zero second variation.** Call a pure
$A\in V_j$ flat if $\mathcal D(A)=0$. The proof of (3) uses exactly
this property. For any three flat coefficients of orders $i,j,\ell$
the same polarization gives
$\mathbb E[p'(X)ABC]=0$ whenever the complementary weights
$d-i,d-j,d-\ell$ form a triangle of even perimeter. Indeed multiply
by the three fresh vertex variables in the triangle construction.
The second variation is positive semidefinite on their span, zero on
each generator, so the cubic term vanishes in every direction.

Suppose all grades through $r$ are flat. Every monomial in the Hermite
basis of degree $m\le d-2$ of the parity of $d$ is a linear combination
of products as above. Split its $m$ slots into three groups of size at
most $r$ and multiply their Hermite monomials, allowing empty groups.
The complementary weights satisfy the triangle inequalities since
$m\le d$, and their sum $3d-m$ is even. The product has the prescribed
top monomial with coefficient one in the monic convention. All lower
terms have the same parity, proving the assertion by induction.
Thus $\mathbb E[p'(X)X_{ii}]=0$ for every $i$, also by $L^2$ density.

On the other hand $D_1=0$ implies
$$
 \mathbb E[p'(X)x_i X_i]=\mathbb E[(x_i^2-1)p(X)]=0
$$
by integration by parts and $D_0=0$. Subtract the second-derivative
identity and sum over finite sets. The number operators
$\sum_i(x_iX_i-X_{ii})$ converge in $L^2$ to $dX$. This gives
$\mathbb E[Xp'(X)]=0$, impossible since
$Xp'(X)=-X^2p(X)/\sigma^2$ and $X\ne0$. If partial Laplacians converge
to zero, the sum of the second-derivative terms already vanishes in
the limit and the product argument is unnecessary.

In particular, when the old coordinate space is countably infinite
and $r<d-1$, the closed span of the $X_i$ has infinite codimension
in $V_{d-1}$. Each $X_i$ lies in the kernel of $D_{d-1}$ by (2), and
finite codimension would force finite rank. This restriction is useful
on the active coordinate space. Padding by infinitely many unused
variables alone gives no obstruction to a finite-dimensional input.
The argument leaves open both a general nonlinear $X$ and maximizers
without an independent Gaussian component.

### A mixed fourth variation

Let $0<2j<d$ and let $A$ have weight $d-2j$ on the old variables.
For independent fresh standard normals $U,W$ of weights $j,d-j$ set
$K=UW$, $Z=(U^2-1)/\sqrt2$. Then $\mathbb E K^4=9$,
$\mathbb E K^2 Z=\sqrt2$ and $\mathbb E KZ=0$.
Perturb by
$$
 X+\sqrt{\sigma^2-t^2}\,G+tK+t^2 A Z .
$$
This has squared norm $1+t^4\mathbb E A^2$. Expanding the conditional
Gaussian integral at variance $\sigma^2$ uses
$\partial_v h_v=\partial_z^2 h_v/2$ for
$h_v(z)=\mathbb E|z+\sqrt v G|$. All required derivatives are bounded
for $v$ in a compact neighborhood of $\sigma^2$. The terms of order
two cancel, and the cubic terms vanish by the moments of $K,Z$.
At order four the pure $K$ term is
$(\mathbb E K^4-3)\mathbb E p''(X)/12$, the mixed term is
$\mathbb E K^2 Z\,\mathbb E[A p'(X)]$ and the squared $Z$ term is
$\mathbb E[A^2p(X)]$. Subtracting the norm bound and replacing $A$
by any scalar multiple gives
$$
 \boxed{(\mathbb E[A p'(X)])^2\le -\mathbb E p''(X)\,\mathcal D(A).}
                                                               \tag{5}
$$
In fact $\mathbb E p''(X)\le-M/2$. The second variation along $X$ itself
gives $2\mathbb E[X^2p(X)]\le M\sigma^2(1-\sigma^2)$ by expanding
$M\|F+tX\|_2$. Now use $p''(x)=(x^2/\sigma^4-1/\sigma^2)p(x)$.
For example (5) bounds the contribution of
$\mathbb E[p'(X)X_{ik}]$ to the tilted second moments when
$w_i+w_k=2j<d$, by taking $A=X_{ik}$.

## A variable conditional variance

Choose any nonempty block $I$ of coordinates $y_i$ of weights
$w_i>d/2$ entering $F$ nontrivially. With $x$ denoting the remaining
coordinates, write
$$
 F=B(x)+\sum_{i\in I}A_i(x)y_i,\qquad R=\|A\|_{\ell^2},\quad
 V=R^2,\quad s=B/R,\quad p=\varphi(s)/R .
$$
These coordinates enter jointly affinely by weighted degree.
At least one $A_i$ is nonzero and $R>0$ almost surely. Indeed a nonzero
bounded-degree Gaussian polynomial in countably many variables is nonzero
almost surely. Include the support of a Hermite term of maximal ordinary
degree in a finite slice. Its nonzero coefficient there is deterministic,
and a nonzero finite polynomial has a null zero set. The sums of squares
of the coefficients and of any fixed coordinate derivatives are integrable
by the Hermite isometry. Higher moments follow by hypercontractivity on
finite truncations.

For any coordinate $j$ define
$$
 D=F_j=b+\langle a,y\rangle,\qquad
 (b,a)=\begin{cases}
 (B_j,\partial_j A),&j\notin I,\\
 (A_j,0),&j\in I.
 \end{cases}
$$
Here $A_j$ in the second line is a block coefficient.
Let $\dot p_j$ be the derivative of
$\varphi((B+u b)/\|A+u a\|)/\|A+u a\|$ at zero. Thus
$$
 V\dot p_j=b\varphi'(s)+\langle A,a\rangle\varphi''(s)/R ,
 \qquad |V\dot p_j|\le C(|b|+\|a\|).                          \tag{6}
$$
It is the usual derivative $\partial_j p$ for $j\notin I$.
For any $i,k\in I$ we claim
$$
 \boxed{\mathbb E[A_i A_k\dot p_j]=0
             \quad\text{whenever } |w_i-w_k|\le w_j\le w_i+w_k.}
                                                               \tag{7}
$$
In particular summing $i=k$ gives $\mathbb E[V\dot p_j]=0$
for every used coordinate $j$. For any three block indices, the triangle
conditions are automatic, so
$$
 \mathbb E\left[\frac{A_i A_k A_j}{V}\varphi'(s)\right]=0,
 \qquad \mathbb E[A_j\varphi'(s)]=0 .                         \tag{8}
$$
For $j\notin I$ the summed identity is equivalently
$$
 \mathbb E[x_j R\varphi(s)]=\mathbb E[(\partial_j V)p].         \tag{9}
$$
Indeed $R\varphi(B/R)=Vp$ extends by zero at $R=0$ as a Lipschitz
function of $(B,A)$, with bounded derivatives off $R=0$. Gaussian
integration by parts and the product rule give (9). One can slice in
$x_j$ since $B,A$ are polynomials in that coordinate, the latter with
values in $\ell^2$ almost surely in the other variables.

### Deriving (7) from the cubic tensor

When all three indices are in $I$, the last two terms of $C_{ikj}$
vanish by affinity. Gaussian integration in $y$ against its cubic
Hermite polynomial gives
$C_{ikj}=2\mathbb E[A_i A_k A_j\varphi'(s)/V]$.
For instance translate $y$ while holding $x$ fixed and differentiate
the resulting function $h_V(B+\langle A,v\rangle)$ three times at
zero. This is integrable since $|A_i A_k A_j|/V\le R$.

For $i,k\in I$ and $j\notin I$, the third derivative $F_{ikj}$
and the second derivative $F_{ik}$ vanish. The two remaining
conditional integrations use
$$
 \mathbb E_y[(y_i y_k-\delta_{ik})|F|]=2A_i A_k p,
 \qquad \mathbb E_y[y_i\sigma_F]=2 A_i p.
$$
Hence
$$
 C_{ikj}=2\mathbb E\left[p\left(x_j A_i A_k
                 -A_i\partial_j A_k-A_k\partial_j A_i\right)\right]
        =2\mathbb E[A_i A_k\partial_j p].
$$
For the last equality integrate by parts on $A_i A_k p$.
As a function of $(B,A)$ this product extends by zero to $R=0$
and is Lipschitz. Indeed its size is at most $C R$ and (6) bounds
its derivatives uniformly where $R>0$, together with
$|A_i|p\le\|\varphi\|_\infty$. Integrating along segments proves
the Lipschitz bound, and slicing in $x_j$ justifies the integration
by parts. This proves (7) in both cases without any assumption that
$p$ or $\dot p_j$ alone is integrable.
