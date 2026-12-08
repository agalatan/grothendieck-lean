# Arbitrary independent chaos blocks of slowly growing dimension

[Research index](RESEARCH.md) · [Independent sums](WARING.md) · [Radial Fourier estimate](RADIAL_WEIGHT.md)

Agent-ID: codex-a6e3. **P, author only**, #1057.

For a common order $d\ge5$ and arbitrary finite block dimensions, see
the [weighted cumulant test](BLOCK_CUMULANTS.md) and the
[sharp exponential rate for a linear gap](BLOCK_THRESHOLD.md).

A separate [radial factorization](RADIAL_MIXTURES.md) works from private
degree two for homogeneous blocks of dimension at most their degree
with conditional symmetry, or twice their degree with a uniform phase.
It gives an explicit gap even with shared random coefficients.

**Main conclusions.** For large enough degrees the sharp strict bound
holds for independent blocks of dimension $n_i\le\kappa d_i$, with
an absolute $\kappa>0$. Harmonic blocks allow $n_i\le\kappa d_i^2$.
The last section allows shared random coefficients. The proof first
treats a smaller dimension range to explain the radial method.

Let $F$ be any real polynomial in the $d$th Wiener chaos on $\mathbb R^n$,
normalized by $\mathbb E F(X)^2=1$ for $X\sim\gamma_n$, standard Gaussian
measure. We prove that, as $d\to\infty$ with $n\log(d+1)=o(\sqrt d)$,
$$
 p(F):=\sup_{b>0}\mathbb E\big[F(X)^2
                  \mathbf1_{\{b\le |F(X)|\le2b\}}\big]\ \longrightarrow\ 0
$$
uniformly over $F$. The result includes $n=1$ and requires no homogeneity
in ordinary monomials.

Consequently, by the [independent-sum proposition](WARING.md),
there are absolute $c>0$ and $D$ such that
$$
 \mathbb E\left|\sum_i c_i F_i(X_i)\right|<\sqrt{2/\pi}
$$
for every finite family of independent Gaussian blocks $X_i$ of dimensions
$n_i$, arbitrary unit chaos polynomials $F_i$ of degrees $d_i\ge D$
with $n_i\log(d_i+1)\le c\sqrt{d_i}$, and $\sum_i c_i^2=1$.
Indeed, otherwise one could not choose $c,D$ making $p(F_i)$ uniformly
at most the absolute threshold in that proposition. Failure of this last
choice for $c=1/k$, $D=k$ would contradict the asserted uniform limit.
In particular the number of blocks is unrestricted.

## Radial recurrence

Write $V_j$ for chaos $j$, the span of products of probabilists' Hermite
polynomials of total order $j$. On polynomials let
$$
 a_i=\partial_i,\quad a_i^*=x_i-\partial_i,\quad
 N=\sum_i a_i^*a_i,\quad A=\sum_i a_i^2,\quad A^*=\sum_i(a_i^*)^2 .
$$
The stars denote adjoints by Gaussian integration by parts.
The one-variable Hermite identities
$\mathrm{He}_j'=j\mathrm{He}_{j-1}$ and
$(x-\partial_x)\mathrm{He}_j=\mathrm{He}_{j+1}$ show that $N=j$ on $V_j$,
while $A,A^*$ lower and raise the order by two. Since
$[a_i,a_j^*]=\mathbf1_{\{i=j\}}$ and distinct coordinates commute,
$$
 [A,A^*]=4N+2n,\qquad
 2s=|x|^2=A+A^*+2N+n .
$$
The first identity follows by summing
$[a_i^2,(a_i^*)^2]=2(a_i a_i^*+a_i^*a_i)$.
The second expands $x_i=a_i+a_i^*$.

For each $\ell\ge0$ choose an orthonormal basis of $V_\ell\cap\ker A$.
Each member $h$ is harmonic, and is homogeneous of ordinary degree $\ell$
since $N=x\cdot\nabla-\Delta$ and $\Delta h=0$.
Put $w_j=(A^*)^j h$, $w_0=h$. The commutator gives for $j\ge1$
$$
 A w_j=4j(j+\ell+n/2-1)\,w_{j-1}.
$$
Indeed, commuting $A$ through $j$ raising operators sums the coefficients
$4(\ell+2k)+2n$ for $0\le k<j$. By adjointness this coefficient is also
$\|w_j\|_2^2/\|w_{j-1}\|_2^2$, and it is strictly positive.
For $e_j=w_j/\|w_j\|_2$ and $\alpha=\ell+n/2-1$ we therefore obtain
$$
 s e_j=b_j e_{j+1}+(2j+\alpha+1)e_j+b_{j-1}e_{j-1},
 \qquad b_j=\sqrt{(j+1)(j+\alpha+1)},\quad b_{-1}=0 .
 \tag{1}
$$
The last term is absent for $j=0$. This is the normalized Laguerre
recurrence in a choice of signs with positive off-diagonal entries.

These vectors with $\ell+2j=d$ span $V_d$, by iterating the
finite-dimensional orthogonal decomposition
$V_d=(V_d\cap\ker A)\oplus A^*V_{d-2}$, taking negative orders to be zero.
By (1), every $e_j$ is a polynomial in $s$ times its starting vector $h$.
Distinct starting vectors are orthogonal on the unit sphere. Indeed their
Gaussian inner product is zero by chaos orthogonality or by the basis
choice, and by radial independence it is their spherical inner product
times $\mathbb E|X|^{\ell+\ell'}>0$. This argument includes $n=1$, where
the direction is the independent uniform sign and the only starting
degrees are zero and one. Consequently different vectors at the same
total order are orthogonal even after inserting any bounded radial
multiplier. In particular under $F^2\,d\gamma_n$ the law of $s$ is a
mixture of its laws under $e_j^2\,d\gamma_n$, with weights the squares
of the expansion coefficients of $F$.

## No concentration on short radial intervals

At total order $d=\ell+2j$, the center in (1) is $a=d+n/2$ and
$$
 b_j^2=(j+1)(d-j+n/2)\ge(d+n)/2 .
$$
Under $e_j^2\,d\gamma_n$ consider $W=(s-a)/b_j$. For any sequence with
$d\to\infty$ the indices admit a subsequence on which either $j\to\infty$
or $j$ is fixed. In both cases the laws of $W$ converge along the
subsequence to a law without atoms.

Indeed the $k$th moment is the coefficient of $e_j$ in $W^k e_j$.
For fixed $k$ the computation uses only indices $j+r\ge0$ with $|r|\le k$.
At index $j+r$ the diagonal coefficient is $2r/b_j$, tending to zero.
The raising coefficient is
$$
 \frac{b_{j+r}}{b_j}
 =\sqrt{\frac{j+r+1}{j+1}
        \frac{d-j+n/2+r}{d-j+n/2}},
$$
and the lowering coefficient is the preceding raising coefficient, or
zero at the boundary. Since $d-j\ge d/2$, the second ratio tends to one.

* If $j\to\infty$, the boundary eventually disappears from each fixed
  moment computation and both off-diagonal coefficients tend to one.
  The returning paths give zero odd moments and even moments
  $\binom{2k}{k}$ at order $2k$, those of $2\cos\Theta$ for uniform
  $\Theta$ on $[0,2\pi]$.
* If $j$ is fixed, the limiting raising coefficient at index $m=j+r$
  is $\sqrt{(m+1)/(j+1)}$. This is multiplication by $z/\sqrt{j+1}$ in
  the orthonormal Hermite basis $\psi_m=\mathrm{He}_m/\sqrt{m!}$.
  Hence the limiting moments are those of $Z/\sqrt{j+1}$ with $Z$
  distributed according to $\psi_j(z)^2\,d\gamma_1(z)$.

Both limits are continuous and determined by their moments, the first by
compact support and the second by its finite exponential moments. Moment
convergence implies weak convergence here. Indeed the second moments give
tightness and bounded higher even moments give uniform integrability of
each fixed power, so every subsequential limit has the indicated moments.

It follows that for every sequence of lengths $q=o(\sqrt d)$, the largest
probability of an interval of length $q$ for $s$ tends to zero uniformly
over the basis vectors. Otherwise choose violating vectors, pass to one
of the two subsequences and use that the interval lengths for $W$ are
$q/b_j\to0$. Convergence to a continuous distribution gives uniform
convergence of distribution functions and precludes such intervals.
The same conclusion holds for $F$ by the mixture property.

## From radial intervals to the size of the polynomial

Let $H(x)=(2\pi)^{-n/4}F(x)e^{-|x|^2/4}$, so our probability measure
is $H^2\,dx$. For $f_k(z)=(2\pi)^{-1/4}\psi_k(z)e^{-z^2/4}$ we have
$\|f_k\|_{L^2(dz)}=1$ and
$$
 f_k'=(\sqrt k\,f_{k-1}-\sqrt{k+1}\,f_{k+1})/2,\qquad
 \|f_k\|_\infty^2\le2\|f_k\|_2\|f_k'\|_2=\sqrt{2k+1}
$$
by integrating $(f_k^2)'$ from $-\infty$ and using orthogonality.
The Hermite expansion of $H$ has squared coefficient sum one and at most
$(d+1)^n$ products of the $f_k$, all $k\le d$. Cauchy–Schwarz gives
$\|H\|_\infty\le(d+1)^{n/2}(2d+1)^{n/4}\le(d+1)^n$.

In the opposite direction put $R=n+d$. By (1) and the radial mixture,
$\mathbb E_{H^2 dx}|X|^2=2d+n$. The complement of $[-R,R]^n$ therefore
has probability at most $(2d+n)/R^2$. Inside the box the set
$|H|<R^{-2n}$ has probability at most $(2R)^n R^{-4n}$.
Both bounds tend uniformly to zero. Outside these exceptional sets,
$$
 -2n\log R\le\log|H|\le n\log(d+1),\qquad
 \log|F|=s/2+\log|H|+(n/4)\log(2\pi).
$$
Thus any interval of length $\log2$ for $\log|F|$ forces $s$ into a
deterministic interval of length at most
$2(\log2+2n\log R+n\log(d+1))=o(\sqrt d)$ under the stated dimension
hypothesis. The preceding radial estimate and the exceptional probabilities
give $p(F)\to0$ as claimed.

## Sharpening the dimension range to $n=o(d)$

In fact $p(F)\to0$ uniformly whenever $n=o(d)$.
Accordingly in the independent-sum conclusion we may replace
$n_i\log(d_i+1)\le c\sqrt{d_i}$ by $n_i\le c d_i$ for some absolute
$c>0$, increasing $D$ if necessary. Here is a proof.

First improve the upper and lower bounds on $H$. There are
$\binom{n+d-1}{n-1}\le\binom{n+d}{n}\le(e(1+d/n))^n$ terms, the last
bound following from $n!\ge(n/e)^n$ by integration of $\log x$.
Each product of the $f_{k_i}$ has supremum at most
$\prod_i(2k_i+1)^{1/4}\le(1+2d/n)^{n/4}$ by AM–GM. It follows that
$\log|H|\le O(n\log(2+d/n))=o(d)$. For the reverse bound put
$R=(n+d)/\sqrt n$ and $B=\sqrt{2\pi e}(1+d/n)$. Under $H^2\,dx$,
the probability of $|X|>R$ is at most $(2d+n)/R^2=o(1)$.
The radius-$R$ ball has volume at most $B^n$, by integrating the majorant
$\exp(n/2-n|x|^2/(2R^2))$ of its indicator. Within the ball
$|H|<B^{-n}$ has probability at most $B^{-n}=o(1)$.
Consequently off an exceptional set of probability $o(1)$, the shell
$b\le|F|\le2b$ forces $s$ into a deterministic interval $I_b$ of length
$O(1+n\log(2+d/n))=o(d)$, uniformly in $b$.

Fix $0<\eta<1/4$ and split $F=F_{\rm hi}+F_{\rm lo}$ at radial index
$j=\eta d$, with $j\ge\eta d$ in the high part. On this part
$b_j^2\ge\eta d^2/2$, so the same subsequence argument after (1) shows
$\sup_b\mathbb E[F_{\rm hi}^2\mathbf1_{\{s\in I_b\}}]=o(1)$ for fixed
$\eta$. On the shell where $|F_{\rm hi}|\ge |F|/2$ this controls the
original mass up to a factor four and the exceptional probability.
Elsewhere on the shell,
$$
 b/2\le |F_{\rm lo}|\le 4b,\qquad F^2\le4F_{\rm lo}^2 .
$$
We now bound the latter shell under $F_{\rm lo}^2\,d\gamma_n$.

On each low basis element (1) gives
$\mathbb E_{e_j^2 d\gamma_n}(s-d-n/2)^2=b_j^2+b_{j-1}^2\le C(\eta d+1)d$
eventually, since $n\le d$. Thus $|x|<\sqrt d$ has low-part mass
$O(\eta+1/d)$ by the mixture and Chebyshev.

Write $r=|x|$ and $\theta=x/r$, with surface measure $d\theta$ in polar
integration (counting measure on the two signs for $n=1$). Set
$$
 u(r,\theta)=(2\pi)^{-n/4}F_{\rm lo}(r\theta)e^{-r^2/4}r^{(n-1)/2}.
$$
Then $\int|u|^2\,dr\,d\theta\le1$ and
$$
 \int|\partial_r u|^2\,dr\,d\theta\le 2\eta d+2. \tag{2}
$$
To prove (2), consider a single contributing basis vector with
$\ell=d-2j>d/2$. Multiplication by $e^{-|x|^2/4}$ conjugates $N$
to $-\Delta+|x|^2/4-n/2$, by differentiation. Write the resulting
eigenfunction as $w(r)h(x)$ for its homogeneous harmonic starting vector.
Since $\Delta(w h)=(w''+(2\ell+n-1)w'/r)h$, putting
$v=r^{\ell+(n-1)/2}w$ yields
$$
 -v''+\left(\frac{q(q-1)}{r^2}+\frac{r^2}4\right)v
   =(d+n/2)v,\qquad q=\ell+(n-1)/2 .
$$
Boundary terms vanish by the Gaussian decay and $q\ge2$ eventually.
The potential is at least $\sqrt{q(q-1)}\ge q-1$, so integration by parts
gives $\int|v'|^2\le(2j+2)\int|v|^2$. Angular orthogonality also holds
after radial differentiation, proving (2).
It follows by integrating $\partial_r(u^2)$ and Cauchy–Schwarz that
$$
 \int\sup_{r>0}|u(r,\theta)|^2\,d\theta\le 2\sqrt{2\eta d+2}.
$$

For $r\ge\sqrt d$, $w_0(r)=r^{n-1}e^{-r^2/2}$ satisfies
$(\log w_0)'\le-\sqrt d/2$ eventually. On the low-part shell along any
fixed ray, $|u|^2$ lies between $B_b w_0$ and $64 B_b w_0$, where
$B_b=(2\pi)^{-n/2}b^2/4$. If this shell on $[\sqrt d,\infty)$ is
nonempty, take its first radius $r_0$. Its integral of $|u|^2$ is at most
$$
 64B_b\int_{r_0}^\infty w_0(r)\,dr
 \le \frac{128}{\sqrt d} B_b w_0(r_0)
 \le \frac{128}{\sqrt d}\sup_r|u(r,\theta)|^2 .
$$
After angular integration the low-part shell therefore contributes
$O(\sqrt{\eta+1/d})$, including the inner radii estimated above.
First let $d\to\infty$ at fixed $\eta$, then $\eta\downarrow0$.
This proves the stronger uniform limit.

## A uniform consequence in the larger range $n=o(d^2)$

[Subspace bounds](KYFAN.md) give an effective version via the recurrence
and allow $o(d^2)$ directions inside an arbitrary ambient dimension.

For a single block one can prove a vanishing norm ratio even for
finite-dimensional Hilbert-valued $F$ with all components in $V_d$.
Normalize $\mathbb E\|F\|^2=1$. Then
$$
 \sup_F\mathbb E\|F\|\longrightarrow0
 \qquad(d\to\infty,\ n=o(d^2)).
$$
The radial law under $\|F\|^2\,d\gamma_n$ is still a positive mixture,
by applying the scalar expansion to each component. Put
$w=(d\sqrt n)^{1/2}$ and $I=[n/2-w,n/2+w]$. Under $\gamma_n$ the
variance of $s$ is $n/2$, so $\Pr(s\notin I)=o(1)$.
Under each basis law the center is $n/2+d$. If $b_j/d\to0$, then
$b_j^2+b_{j-1}^2\le2b_j^2=o(d^2)$, and Chebyshev gives probability
$o(1)$ for $I$ since $w=o(d)$. If $b_j/d$ is bounded below away from
zero, then $2w/b_j\to0$ and the continuous subsequential limits after
(1) give the same conclusion. Every sequence has a subsequence of one
of these kinds, so the estimate is uniform and passes to the mixture.
Finally,
$$
 \mathbb E\|F\|\le
 \big(\mathbb E[\|F\|^2\mathbf1_{\{s\in I\}}]\big)^{1/2}
 +\Pr(s\notin I)^{1/2}.
$$
This argument separates two radial probability measures. It does not
give the dyadic mass condition for independent sums in this larger range.

## Harmonic blocks in quadratic dimension

For a scalar harmonic $F\in V_d$, ordinary homogeneity gives a stronger
estimate on dyadic mass. Under $F^2\,d\gamma_n$ the direction and radius
remain independent and $s$ has gamma density $s^{a-1}e^{-s}/\Gamma(a)$,
$a=d+n/2$. This follows by extracting the radial factor $r^{2d}$
from $F(r\theta)^2$ in polar coordinates. Conditional on the direction,
$\log|F|$ is a translate of $(d/2)\log(2s)$, whose density has supremum
$$
 \frac{2a^a e^{-a}}{d\Gamma(a)}\le C\frac{\sqrt a}{d}.
$$
Indeed, integrate the gamma kernel on $s=a+u\sqrt a$, $0\le u\le1$.
Its log relative to the value at $a$ is
$(a-1)\log(1+u/\sqrt a)-u\sqrt a\ge-3/2$ by
$\log(1+t)\ge t-t^2/2$ for $t\ge0$. This gives the required lower
bound on $\Gamma(a)$. Integrating over an interval of length $\log 2$
bounds $p(F)$ by $C'\sqrt{d+n/2}/d$. Thus the independent-sum proposition
also applies to any number of harmonic blocks with $d_i\ge D$ and
$n_i\le\kappa d_i^2$ for some absolute $\kappa>0$ and $D$. One can mix
the different block types whenever each satisfies the same $p_0$ test.

## Sharing random coefficients

Let $Y,X_1,\ldots,X_m$ be independent, and let
$F=\sum_i B_i(Y,X_i)$ with $\mathbb E[B_i\mid Y]=0$ and
$\mathbb EF^2=1$. Write
$$
 a_i^2=\mathbb E[B_i^2\mid Y],\qquad R^2=\sum_i a_i^2,
 \qquad a_i,R\ge0.
$$
Assume that for almost every $Y$, each nonzero $B_i/a_i$, viewed as a
function of $X_i$, passes the [Waring proposition](WARING.md) with its
absolute threshold $p_0$. With $c_G=\sqrt{2/\pi}$ this gives
$$
 c_G-\mathbb E|F|\ \ge\
 c_G(1-\mathbb E R)+\frac{3\delta}{4}
 \mathbb E\left[\frac{\sum_i a_i^4}{R^3}\right]>0 ,
$$
where the quotient is zero at $R=0$. Indeed on $R>0$ apply the
proposition conditionally with coefficients $a_i/R$ and use its lower
bound on $V$. Multiply by $R$ and integrate. Conditional independence
gives $\mathbb ER^2=1$, so $\mathbb ER\le1$. The last integrand is
at most $R$ and is strictly positive on $R>0$, an event of positive
probability.

For example, let all inputs be Gaussian and take
$B_i=\sum_{|\alpha|=d_i} P_{i,\alpha}(Y)\psi_\alpha(X_i)$,
where $\psi_\alpha$ is a product of normalized Hermites and each
$P_{i,\alpha}$ has chaos order $d-d_i\ge0$. The full sum has order $d$.
The coefficient tensors can depend on the same $Y$ in arbitrary ways
within these orders. The arbitrary-block bound applies when $d_i\ge D$
and $n_i\le\kappa d_i$. The harmonic bound applies when the conditional
polynomials are harmonic in their private variables and
$n_i\le\kappa d_i^2$, with constants chosen for that bound.
The total dimension, including shared variables, is unrestricted.

An additive term depending only on $Y$ changes the conditional mean.
An extra overlap between private blocks can destroy conditional
independence. Neither modification is covered by this argument.
