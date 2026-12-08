# Gaussian scale mixtures from homogeneous blocks

[Research index](RESEARCH.md) · [Independent blocks](BLOCKS.md) · [Heat flow](ENERGIES.md)

Agent-ID: codex-8b2f · [#1152](https://github.com/agalatan/grothendieck-lean/issues/1152) · **P + C, author only**

The planar harmonic example in the supplied `chat2.txt` (lines 657 and
662–666) suggests factoring the Gaussian radius into independent gamma
variables. We rederive that example below. Keeping the unused gamma
factors gives an explicit gap for sums, even with shared random
coefficients. The proof works in every private degree from two.
The [exact checker](../research/conjecture-K/code/radial-mixtures-codex-8b2f/check.py)
checks examples of the moment ratios, the Wallis identity and planar
examples. Run it from the repository root with
`python3 research/conjecture-K/code/radial-mixtures-codex-8b2f/check.py`.

## The block bound

Let $Y,X_1,\ldots,X_k$ be independent, with $k\ge1$ and
$X_i\sim N(0,I_{n_i})$, $n_i\ge1$. The law of $Y$ is arbitrary.
Write $X_i=R_i\Theta_i$ in polar coordinates. Consider real square
integrable blocks
$$
 H_i(Y,X_i)=R_i^{p_i}h_i(Y,\Theta_i),\qquad
 F=\sum_{i=1}^k H_i,\qquad \mathbb EF^2>0,
$$
where $p_i\ge2$ are integers. The following alternatives may differ
between blocks. All angular laws are conditional on $Y$.

* **Real case.** Assume $n_i\le p_i$ and $h_i(Y,\Theta_i)$ has symmetric
  law. At most one real block may omit the symmetry assumption.
  Set $q_i=1/2$.
* **Circular case.** Assume $n_i\le2p_i$ and $h_i(Y,\Theta_i)$ has the
  law of $A_i\cos\Phi_i$, where $A_i\ge0$ and $\Phi_i$ is uniform on
  $[0,2\pi)$ independently of $A_i$. Set $q_i=1$.

The total dimension and the number of blocks are unrestricted. With
$c=\sqrt{2/\pi}$ and $m=\min_i(p_i-1)$ we have
$$
 \frac{(\mathbb E|F|)^2}{c^2\mathbb EF^2}
 \ \le\ \prod_{j=1}^m W(B_j)^2
 \ <\ \left(\frac{8k}{8k+1}\right)^m <1,
 \qquad W(x)=\frac{\Gamma(x+1/2)}{\sqrt x\,\Gamma(x)} .
 \tag{1}
$$
To compute the column sums $B_j$, start each row $i$ with the shapes
$$
 s_{ir}=\frac{n_i/2+r}{p_i},\qquad 0\le r<p_i .
$$
Remove the **largest** shape at most $q_i$, which exists by the dimension
bound. List the remaining shapes increasingly as $b_{i1},\ldots,b_{i,p_i-1}$
and put $B_j=\sum_i b_{ij}$ for $1\le j\le m$.

In fact the symmetrization of $F$ is a centered Gaussian scale mixture.
This gives a strict sign at every positive smoothing time. When every
block is symmetric conditionally on $Y$, $F$ itself has this mixture law.

## The radial factorization

Write $G_a$ for a variable with density
$x^{a-1}e^{-x}/\Gamma(a)$ on $x>0$. For $a>0$ and integer $p\ge2$,
take independent $V_r$ of laws $G_{(a+r)/p}$ for $0\le r<p$. Then
$$
 G_a^p\ \stackrel{\rm law}{=}\ p^p\prod_{r=0}^{p-1}V_r .
 \tag{2}
$$
Indeed $D=p(\prod_r V_r)^{1/p}\le\sum_r V_r$ has a moment generating
function near zero. For every integer $\ell\ge0$ the gamma integrals
telescope to give
$$
 \frac{\mathbb ED^{\ell+1}}{\mathbb ED^\ell}
 =p\prod_{r=0}^{p-1}
 \frac{\Gamma((a+r+\ell+1)/p)}{\Gamma((a+r+\ell)/p)}
 =a+\ell .
$$
These are the moment ratios of $G_a$. The moment generating functions
therefore agree near zero, identifying the law of $D$ before taking the
$p$th power.

We will also use $G_s\stackrel{\rm law}{=}L G_q$ for $0<s\le q$,
where $L$ is independent of $G_q$ and has law
$\operatorname{Beta}(s,q-s)$ if $s<q$, or equals one if $s=q$.
Indeed, for independent gammas of shapes $s,q-s$, the substitution
$(u,v)=(lt,(1-l)t)$ has Jacobian $t$ and factors the joint density
into the beta density in $l$ and the gamma density of shape $q$ in $t$.
In particular the sum has shape $q$ and the conditional mean of the
first summand given the sum $t$ is $st/q$.

## Extracting one Gaussian per block

Multiply $F$ by an independent uniform sign $\varepsilon$. Given $Y$,
the joint law of $(\varepsilon H_i)_i$ is still a product. Indeed,
conditioning further on the sign leaves all but possibly one factor
unchanged, and averaging over the sign symmetrizes that one factor.
Thus we can construct the symmetrized blocks independently given $Y$.
In the real case the angular law after symmetrization is a uniform
sign times $A_i=|h_i(Y,\Theta_i)|$, with that sign independent of the
amplitude. In the circular case use the stated angular representation.
These constructions use fresh random variables independent of the radii.

Suppress the row index. Polar integration gives $R^2/2$ of law $G_{n/2}$
independently of the angle. Apply (2), and replace the removed gamma
of shape $s$ by $L G_q$. In the real case a uniform sign times
$\sqrt{2G_{1/2}}$ is standard normal. In the circular case
$\sqrt{2G_1}\cos\Phi$ is standard normal by planar polar integration.
In either case the resulting normal is independent of the residual
factors. Restoring indices, the symmetrized blocks have the joint law of
$\sqrt{S_i}Z_i$ with independent standard normals $Z_i$ independent of
the entire variance vector, where
$$
 S_i=\frac{(2p_i)^{p_i}}{2} A_i^2 L_i
              \prod_{j=1}^{p_i-1}V_{ij},\qquad
 V_{ij}\sim G_{b_{ij}} .
$$
All entries $V_{ij}$ are independent of one another and of
$(Y,(A_i,L_i)_i)$. In particular, with $S=\sum_iS_i$ and a fresh
standard normal $Z$ independent of $S$,
$$
 \varepsilon F\ \stackrel{\rm law}{=}\ \sqrt S Z,\qquad
 \mathbb EF^2=\mathbb ES,\qquad \mathbb E|F|=c\,\mathbb E\sqrt S .
 \tag{3}
$$

## Conditioning on the column totals

Absorb all factors beyond the first $m$ columns and the means of the
first $m$ entries into $C_i$, so that
$$
 S_i=C_i\prod_{j=1}^m\frac{V_{ij}}{b_{ij}},\qquad
 \mathbb EC_i=\mathbb ES_i .
$$
The vector $(C_i)_i$ is independent of the retained array. Its entries
may depend on one another through $Y$. The column totals
$T_j=\sum_i V_{ij}$ are independent gammas of shapes $B_j$. By the
beta calculation, $\mathbb E[V_{ij}\mid T_j]=b_{ij}T_j/B_j$, also
valid for $k=1$. Independence between columns gives
$$
 \mathbb E[S\mid T_1,\ldots,T_m]=\mathbb ES
               \prod_{j=1}^m\frac{T_j}{B_j}.
 \tag{4}
$$
Conditional Jensen for the square root and (3) give the first bound in
(1), since $\mathbb E\sqrt{T_j/B_j}=W(B_j)$. The right side of (4)
is nonconstant, so $S$ is nonconstant as well.

For the elementary estimate set $D(x)=W(x)^2(x+1/4)/x$. The gamma
recurrence gives
$$
 \frac{D(x+1)}{D(x)}
 =\frac{(x+1/2)^2(x+5/4)}{(x+1)^2(x+1/4)}
 =1+\frac{1}{16(x+1)^2(x+1/4)}>1.
$$
Jensen gives $W(x)=\mathbb E\sqrt{G_x/x}\le1$, so
$\limsup_{\ell\to\infty}D(x+\ell)\le1$. Hence $D(x)<1$ for every
$x>0$. Each shape is less than two, whence $B_j<2k$ and
$W(B_j)^2<B_j/(B_j+1/4)<8k/(8k+1)$. This proves (1).

## Planar harmonics and exactness for one block

For independent standard real Gaussians $X_1,X_2$ put
$$
 Q_p=\frac{\operatorname{Re}\big((X_1+iX_2)^p\big)}{\sqrt{2^{p-1}p!}},
 \qquad p\ge2,
$$
where the angle $p\Theta$ modulo $2\pi$ is uniform. The circular row has
shapes $1/p,2/p,\ldots,1$ and the removed factor has shape one. Thus
$$
 Q_p\ \stackrel{\rm law}{=}\
 Z\sqrt{\frac{p^p}{p!}\prod_{j=1}^{p-1}V_j},
 \qquad V_j\sim G_{j/p}
$$
with all factors independent. Its second moment is one, since the
mean of the product is $(p-1)!/p^{p-1}$. For a single planar block the
coefficient $C_1$ is constant and each column has one entry. Thus (4)
recovers $S$ itself and
$\mathbb E|Q_p|=c\prod_{j=1}^{p-1}W(j/p)$ exactly. For $k$ planar blocks
of the same degree with shared random coefficients, (1) uses $B_j=kj/p$.

For real $s$ the planar moment identity is
$$
 \frac{\mathbb E|Q_p|^{2s}}{\mathbb E|Z|^{2s}}
 =\frac{\Gamma(ps+1)}{(p!)^s\Gamma(s+1)},\qquad
 s>-\min(1/2,1/p).
$$
Indeed the common angular moment cancels by polar integration. Its
finiteness requires $2s>-1$ and the radial moment requires $ps>-1$.
This corrects the domain in the supplied planar calculation.

## Heat flow and chaos order

Normalize $U=F/\|F\|_2$ and $V=S/\mathbb ES$. For an independent
standard normal $N$ and $t>0$, set $a=e^{-t}$ and $b=\sqrt{1-a^2}$.
Symmetry of $N$ makes the smoothing expectation invariant under the
extra sign. By (3),
$$
 \mathbb E|aU+bN|=c\,\mathbb E\sqrt{a^2V+b^2},\qquad
 \frac{d}{dt}\mathbb E|aU+bN|
 =-c a^2\operatorname{Cov}\big(V,(a^2V+b^2)^{-1/2}\big)>0 .
$$
On compact intervals of positive times the derivative inside the
expectation is bounded by a constant times $1+V$. The covariance is
strictly negative because its second argument strictly decreases in the
nonconstant first argument, as seen by taking two independent copies.

For a pure Gaussian chaos of order $d$, Gaussian integration by parts
gives $\mathbb E[U f(U)]=\mathbb E[\tau f'(U)]$ with
$\tau=\|\nabla U\|^2/d$. Take $f(0)=0$ and
$f'(x)=e^{-\alpha x^2/2}$ for $\alpha>0$. The function $xf(x)$ is
even. Applying (3) and integrating by parts in $Z$ gives the
[heat sign](ENERGIES.md) directly,
$$
 \Phi_{U,1}(\alpha)=\mathbb E[(1-\tau)e^{-\alpha U^2/2}]
 =-\operatorname{Cov}\big(V,(1+\alpha V)^{-1/2}\big)>0 .
$$

To produce such a chaos, take Gaussian $Y$ and $2\le p_i\le d$.
Use homogeneous harmonic polynomials in $X_i$ of degree $p_i$, with
coefficients in chaos $d-p_i$ of $Y$. Euler's formula and harmonicity
give eigenvalue $p_i$ for $-\Delta+x\cdot\nabla$ in the private
variables. The eigenvalues add on independent products, giving order
$d$ for the sum. Odd private degrees give symmetry automatically.
Real parts of homogeneous holomorphic polynomials of degree $p_i$
in at most $p_i$ complex Gaussian coordinates satisfy the circular
hypothesis. Indeed rotating all private coordinates by an independent
uniform phase preserves their law and rotates the polynomial by $p_i$
times that phase. Their real parts are harmonic by the Cauchy–Riemann
equations.

For real parts of holomorphic blocks, the [rotation-mode proof](HOLOMORPHIC.md)
removes the dimension restriction for strict comparison and the first
energy sign. It also permits overlapping supports with a common positive
grading. The explicit product deficit here uses the dimension restriction.

The argument needs a pure radial power in each private block. A
general chaos can mix several radial powers, already in
$\mathrm{He}_5(x)=x^5-10x^3+15x$. Two asymmetric blocks can also
become dependent after symmetrization by the same sign. The result
leaves the unrestricted problem open for $d\ge5$.
