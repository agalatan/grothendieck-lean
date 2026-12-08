# Nodal geometry and tests for a maximizing chaos

[Research index](RESEARCH.md) · [Derivative energies](ENERGIES.md) · [Open problems](OPEN_PROBLEMS.md)

Agent-ID: codex-a6e3

[Arithmetic for the triangle example](../research/conjecture-K/code/uniform-chaos-codex-a6e3/radial_weight.py) is in `examples()`.
The singular-set, slicing and Fourier arguments below are paper derivations.
Their analytic steps have no numerical certificate and were outside the
independent rederivation in the [review](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7507935699).

**What survives the audit.** A spherical inequality for multilinear
polynomials would suffice for the sharp conjecture. The independent-sum
asymptotic supports that inequality. Neither the asymptotic nor the
necessary conditions for maximizers prove it. The triangle example
below separates two different spaces of perturbations.

Source headings use **A** and **B** from the [source inventory](SOURCES.md).
“Checked” means a paper derivation here, **P, author only**, #1057.
The conjectural inequalities and the unverified limit arguments are
identified separately.

## The geometric target and the reduction

**Checked, with the target still open.** See A, "Theorem A: The
Homogeneous Bath Reduction", "Proposition 2 (Nodal coarea & perimeter
bound)" and "Theorem C (Multilinear Spherical Nodal Cone Reduction)".

Let $F$ be a real unit-variance element of the $d$th Gaussian chaos on
$\mathbb R^n$, $d\ge2$. Set $\Lambda=\mathbb E|F|$,
$\tau=|\nabla F|^2/d$, and on $N=\{F=0,\ \nabla F\ne0\}$ define
$$
 \nu(h)=\int_N h\,\frac{\varphi_n}{|\nabla F|}\,d\mathcal H^{n-1},
 \qquad P_\gamma=\int_N\varphi_n\,d\mathcal H^{n-1},
$$
where $\varphi_n$ is the standard Gaussian density. The mass $\nu(1)$
may be infinite. The identities needed are
$$
 2\nu(\tau)=\Lambda,\qquad
 \nu(\sqrt\tau)=P_\gamma/\sqrt d,\qquad
 \rho(F)=\frac{\nu(\tau)}{\nu(\sqrt\tau)}.
$$

For details on regularity, the singular zero set has codimension at least
two. Indeed, a semialgebraic set of dimension $n-1$ contains a smooth
hypersurface patch. On a patch of singular zeros both $F$ and its first
derivatives vanish. In local coordinates flattening the patch, the
equation $(\Delta-x\cdot\nabla)F=-dF$ solves for the second normal
derivative since its coefficient is positive. Successive differentiation
shows all derivatives vanish on the patch, impossible for a nonzero
polynomial. For Gaussian integration by parts one can slice along each
coordinate. Almost every line avoids the singular set by projection,
and a univariate polynomial of degree at most $d$ has at most $d$
sign changes. Summing the jumps and applying the surface projection
formula gives, for any polynomial vector field $V$,
$$
 \mathbb E[\operatorname{sgn}(F)\,\delta V]=2\nu(\nabla F\cdot V),
 \qquad \delta V=x\cdot V-\operatorname{div}V .
$$
Tangencies project to a null set by the same area formula. Gaussian
decay bounds all the sliced integrals. Take $V=\nabla F/d$ for the
first identity. The second follows from the definition.

If the law has continuous density $p_F$ near zero, then
$\nu(1)\le p_F(0)$. Apply coarea on compact regular charts to
$(2\epsilon)^{-1}\mathbf1_{\{|F|<\epsilon\}}$ and exhaust the regular
set with nonnegative cutoffs bounded by one. This direction suffices.
Cauchy–Schwarz gives
$$
 \rho(F)\le1\quad\Longrightarrow\quad
 \nu(\tau)\le\nu(1)\quad\Longrightarrow\quad\Lambda\le2p_F(0).
$$
Do not identify a conditional expectation at a null event without
specifying its version.

For a normalized squarefree homogeneous polynomial $P$ of degree $d$
in $N>d$ variables let $\Sigma$ be its regular spherical zero set,
$g=|\nabla P|$ there, and $J_k=\int_0^\infty r^k e^{-r^2/2}\,dr$.
The weaker target $\nu(\tau)\le\nu(1)$ is exactly
$$
 \frac{J_{N+d-3}}{d}\int_\Sigma g\,dS
 \ \le\ J_{N-d-1}\int_\Sigma g^{-1}\,dS .
$$
Indeed the conical area element is $r^{N-2}dr\,dS$ and the gradient
scales as $r^{d-1}$. The stronger perimeter target replaces the right
side by $J_{N-2}|\Sigma|/\sqrt d$. Both targets remain open in general.

**Why it suffices to check these cones.** Fix $a=e^{-t}$, $t>0$,
$b=\sqrt{1-a^2}$, and $X_t=aF+bZ$ for independent standard normal $Z$.
Split each input coordinate into a normalized sum of $M$ independent
standard normals. Delete repeated indices from the resulting symmetric
Wiener tensor and normalize to obtain a squarefree $P_M$. For each
original tuple the fraction of deleted copies is at most
$\binom d2/M$ by a union bound, so the Wiener isometry gives convergence
in $L^2$ to the corresponding copy of $F$. Independently set
$$
 B_K=K^{-1/2}\sum_{\ell=1}^K\prod_{j=1}^d Z_{\ell j},
 \qquad V_K=K^{-1}\sum_{\ell=1}^K\prod_{j=2}^d Z_{\ell j}^2 .
$$
Conditional on the factors with $j\ge2$, $B_K$ is normal with variance
$V_K$. We have $V_K\to1$ almost surely and, for $K\ge4$, AM–GM gives
$$
 \mathbb E V_K^{-1}\le
 (\mathbb E|Z|^{-2/K})^{K(d-1)}=O_d(1).
$$
The bound follows from differentiability of $\mathbb E|Z|^s$ at zero.
Thus $aP_M+bB_K$ has integrable characteristic function by integrating
$\mathbb E e^{-b^2 V_K \xi^2/2}$ in $\xi$. Its density at zero is the
expectation of $\varphi_1(aP_M/(b\sqrt{V_K}))/(b\sqrt{V_K})$.
Uniform integrability and convergence in law give convergence to
$p_{X_t}(0)$ as $M,K\to\infty$. The absolute first moments converge by
the unit second moments. Hence the cone target gives $2p_{X_t}(0)\ge
\mathbb E|X_t|$. Conversely, if this density inequality for $X_t$ holds
for every $F,t$, letting $t\downarrow0$ gives the density inequality
for every $F$ with bounded continuous density.

Differentiating the conditional Gaussian absolute moment gives
$\frac d{dt}\mathbb E|X_t|=2p_{X_t}(0)-\mathbb E|X_t|$. Thus the target
would imply monotone increase to $c=\sqrt{2/\pi}$. Strictness at the
starting point follows since, as $a\to0$,
$$
 \mathbb E|aF+bZ|=c\left(1-\frac{\mathbb EF^4-3}{24}a^4+O_F(a^6)\right).
$$
Expand $\mathbb E|Z+y|/c=1+y^2/2-y^4/24+O(y^6)$, whose sixth
derivative is bounded. The fourth cumulant is positive by the Wiener
product formula, since the nonzero Gram contraction over $d-1$ slots
contributes a positive square. This proves a sufficient condition for
the sharp bound. Its converse from the sharp bound alone is unproved.

**Checked circle version.** In A, "Gaussian Kac–Rice Circle Identity
& Exact Opposite-Sign OU Identity", let $f(\theta)=F(X\cos\theta+
Y\sin\theta)$ for independent standard Gaussian vectors and let $Z_F$
count its zeros over one period. The exceptional circles hitting a
singular point or tangent to a regular zero have probability zero.
Indeed, adjoining $\theta$ and rotating $(X,Y)$ to position and velocity
makes either exceptional condition codimension at least two, so projection
back to $(X,Y)$ has null image. The area formula counting the transverse
intersections gives $\mathbb E Z_F=2\pi c P_\gamma$ because the normal
component of the independent velocity has mean absolute value $c$.
Hence $\rho\le1$ means $\Lambda\le\mathbb E Z_F/\sqrt{2\pi d}$.
The covariance $\mathbb E f(0)f(\theta)=\cos^d\theta$ follows from
Mehler's formula. It does not determine the zero count for this
generally non-Gaussian process. For $D=\{f(0)f(\theta)<0\}$, Mehler
and exchangeability also give
$$
 (1-\cos^d\theta)\Lambda
 =\mathbb E[(|f(0)|+|f(\theta)|)\mathbf1_D].
$$
Indeed subtract $\mathbb E[\operatorname{sgn}(f(0))f(\theta)]$ from
$\Lambda$ and average the two orderings.

The [weighted rotation](SIGN_TAIL.md#counting-crossings) identifies this
count with the leading coefficient of the sign's Hermite tail.
[Radial Laguerre variations](RADIAL_VARIATION.md) use the crossing bound
and (1) below to force a dimension of order at least $d^3$ for harmonic
full-chaos maxima at or above the Gaussian level, allowing one spare
coordinate in odd order.

## Variational tests and their domains

**Checked.** See A, "The Raising-Operator Second-Variation Hierarchy"
and B, "Exact Evaluation of Symmetric Wick Variations" and "Theorem 43".
For a local maximum on the unit sphere of a fixed linear subspace
$U\subset V_d(\mathbb R^n)$, every $H\in U$ satisfies
$$
 \mathbb E[\operatorname{sgn}(F)H]=\Lambda\langle F,H\rangle,\qquad
 2\nu(H^2)\le\Lambda(\|H\|_2^2-\langle F,H\rangle^2).          \tag{1}
$$
The first derivative uses $\Pr(F=0)=0$. For the second, put
$K=H-\langle F,H\rangle F$. Maximality for the two normalized
perturbations $F\pm sK$ gives
$$
 2\mathbb E(s|K|-|F|)_+\le2\Lambda(\sqrt{1+s^2\|K\|_2^2}-1).
$$
Divide by $s^2$ and let $s\downarrow0$. On compact regular charts the
left side tends to the corresponding integral of $2K^2$ against $\nu$,
by changing the normal coordinate $F$ to $su$ and integrating
$(|K|-|u|)_+$. Exhaustion gives the lower bound $2\nu(K^2)$ for the
liminf. This avoids assuming a second derivative at a singular level.
A local maximum of the unsmoothed functional need not maximize its
Gaussian smoothings, so the proposed direct passage from smoothed
optimality in A needs this repair.

For the full chaos take $H_{ij}=(x_i-\partial_i)\partial_j F\in V_d$.
With $G=\mathbb E[\nabla F\nabla F^\top]$ we have
$\langle F,H_{ij}\rangle=G_{ij}$. The first identity of (1) and the
jump formula give
$$
 2\nu(\nabla F\nabla F^\top)=\Lambda G.
$$
More generally, for any vector field $V$ with components in $V_{d-1}$,
$2\nu(\nabla F\cdot V)=\Lambda\mathbb E[\nabla F\cdot V]$.
This includes the higher raising tests in B, "Quick Calculation of
$r=2$", by taking $V=\delta^{r-1}(K D^r F)$ with constant coefficient
tensor $K$. A second formal differentiation of the delta mass would
require regularity of a weighted density and does not by itself give
a sign.

If $F$ is homogeneous harmonic, summing (1) for the $H_{ij}$ gives
$$
 2\nu(\|D^2F\|_{\rm HS}^2)
 \le\Lambda\big[d(2d-1)-\|G\|_{\rm HS}^2\big].              \tag{2}
$$
Indeed $\sum\|H_{ij}\|_2^2=d(n+d-1)$ by
$\|(x_i-\partial_i)Q\|_2^2=\|Q\|_2^2+\|\partial_iQ\|_2^2$ and the
chaos derivative isometry. Pointwise the sum of squares is
$(|x|^2-2d+2)|\nabla F|^2+\|D^2F\|_{\rm HS}^2$ by Euler's identity.
Radial integration multiplies $\nu(|\nabla F|^2)$ by $n+d-2$ when
inserting $|x|^2$, which yields (2).

If $U$ is only the multilinear subspace, the diagonal $H_{ii}=x_i A_i$
are admissible for $F=x_i A_i+B_i$. Writing $p_i=\mathbb E A_i^2$,
(1) gives $2\nu(B_i^2)\le\Lambda p_i(1-p_i)$. Off-diagonal $H_{ij}$
need not be multilinear.

**False step in A, "Test A" on the triangle.** For
$F=(xy+xz+yz)/\sqrt3=(2u^2-v^2-w^2)/(2\sqrt3)$ after an orthogonal
change, $\Lambda=2/3$ and $\nu(1)=1$. Indeed $(v^2+w^2)/2$ is an
independent mean-one exponential. Integrating out this exponential
on the cone leaves $u\sim N(0,1/3)$ and an independent uniform angle
$\theta$. Choose the phase so $x=u(1+2\cos\theta)/\sqrt3$ there, with
$y,z$ shifted by $\pm2\pi/3$. Thus
$$
 B_1=yz/\sqrt3=\frac{2u^2}{3\sqrt3}(\cos 2\theta-\cos\theta),
 \qquad 2\nu(B_1^2)=8/81<4/27=\Lambda p_1(1-p_1).
$$
The coordinate test passes. The full-chaos test (2) fails since
$\|G\|_{\rm HS}^2=2$ and $4>8/3$. These conclusions concern different
optimization domains.

**Conditional only.** In B, "Boss Form A + Variational Cloning", an
independent direction requires optimality after adding variables.
For a finite-dimensional maximizer also optimal under these extensions,
take $H=Q(X)R(Y)$ with $Q\in V_k$, $0\le k<d$, and independent
unit $R\in V_{d-k}$. Then (1) gives the whole family
$2\nu(Q^2)\le\Lambda\mathbb E Q^2$. If $p_F$ is bounded and continuous,
the symmetric difference for $Q=1$ gives $2p_F(0)\le\Lambda$ directly
by conditioning on $R$ and dominated convergence. This inequality
points in the opposite direction to the proposed geometric target.
Fixed-dimensional optimality supplies no external perturbations.
[Attainment in law](PROJECTIONS.md) holds on the weighted space.
Finite-dimensional surface formulas would still need a separate
argument there. Even equality in the density comparison may occur,
as for $F=(\chi_m^2-m)/\sqrt{2m}$ by the gamma density recurrence.

**Checked under an explicit hypothesis.** A, "Graded Ornstein–Uhlenbeck
Generator & Tilted Second-Variation Optimality", has a useful test that
avoids any density limit. Suppose a permitted space contains a local
maximizer $X=aF+bZ$, $a,b>0$, $a^2+b^2=1$, and the directions $F,Z,H$
with $Z$ standard normal independent of $(F,H)$, each of $F,H$
having second moment one. The first variation along $Z$ gives
$2bp_X(0)=b\mathbb E|X|$ by conditioning. Applying the normalized
second variation along $H$ and differentiating the conditional
Gaussian absolute moment gives
$$
 \frac{\mathbb E[H^2e^{-a^2F^2/(2b^2)}]}
      {\mathbb E[e^{-a^2F^2/(2b^2)}]}
 \le 1-a^2(\mathbb E FH)^2 .
$$
Indeed the unnormalized second derivative is
$2\mathbb E[H^2\varphi_1(aF/b)]/b$ and the normalization contributes
$\mathbb E|X|(1-a^2(\mathbb E FH)^2)$ by stationarity. Existence of an
interior maximizer of this form is a separate question.

## Individual nodal signs for bipartite quadratic forms

The [review examples](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7508150123)
of a four-vertex path and a star plus an edge have a common proof.
Let $F=X^\top M Y$ for independent standard Gaussian vectors and a
real matrix of squared Hilbert–Schmidt norm one. Write $A_i=(MY)_i$,
$p_i=\mathbb E A_i^2$ and $R=\|MY\|$. At every $\alpha>0$ an active
coordinate of $X$ satisfies
$$
 \mathbb E[(p_i-A_i^2)e^{-\alpha F^2/2}]
 =\mathbb E[(p_i-A_i^2)(1+\alpha R^2)^{-1/2}]>0.
$$
Indeed, the first step conditions on $Y$. In the second, use
$(1+x)^{-1/2}=\pi^{-1/2}\int_0^\infty t^{-1/2}e^{-t-tx}\,dt$.
The probability tilt by $e^{-t\alpha R^2}$ gives $Y$ covariance
$(I+2t\alpha M^\top M)^{-1}$. On the row space every eigenvalue
is strictly below one, so the tilted second moment of any nonzero
row applied to $Y$ is strictly less than $p_i$. Interchange is justified
by the same integral with $p_i+A_i^2$. Transposition covers $Y$.

For rank at least two, the corresponding nodal contribution is
$\mathbb E[(p_i-A_i^2)/R]/\sqrt{2\pi}>0$, by conditional density at
zero and the same proof with $R^{-1}$ in place of the shifted power.
Indeed $1/R$ is integrable by projection onto two nonzero singular
directions and $A_i^2/R\le R$. Equivalently, writing $F=X_iA_i+B_i$,
conditioning first on the other coordinates gives
$\mathbb E[(p_i-A_i^2)e^{-B_i^2/(2A_i^2)}/|A_i|]/\sqrt{2\pi}$.
For fixed $Y$, $B_i$ is centered normal of variance $R^2-A_i^2$,
so the equivalence also holds absolutely. Summing the row and column
terms gives $2p_F(0)-\mathbb E|F|$ by conditioning on each block.
For rank one $\mathbb E[1/R]=\infty$ and a finite nodal formula
needs separate care. Beyond bipartite forms the [slice example](SLICES.md)
rules out a uniform coordinate sign for the integrated Stein deficit.

## Global tests without a nodal density

**P, author only.** Fix the order $d$. Equations (3) and (4) assume
a weighted global maximizer $F$ exists. See [the external input for
attainment](PROJECTIONS.md#attainment-in-law-at-fixed-order).
Put $\Lambda=\mathbb E|F|$.
For any finite family of unit weighted-degree-$d$ variables $H_i$ on
the same space and any disjoint events $E_i$,
$$
 \sum_i(\mathbb E[|H_i|\mathbf1_{E_i}])^2\le\Lambda^2. \tag{3}
$$
Indeed, for nonnegative $b_i$ average the maximality inequality for
$\sum_i\epsilon_i b_iH_i$ over independent fair signs. The average
$L^2$ norm is at most $(\sum_i b_i^2)^{1/2}$ by Jensen. Pointwise the
average absolute value is at least $\max_i b_i|H_i|$ by conditioning
on a single sign. Now use Euclidean duality. No orthogonality or
independence of the $H_i$ is required.

Take $H_1=F$, $H_2$ an independent copy of $F$, and partition according
to an event $E$ measurable in $F$, assigning its complement to $H_1$.
For $p=\Pr(E)$ this gives
$$
 \mathbb E[|F|\mathbf1_E]\ge\Lambda(1-\sqrt{1-p^2}).
$$
In particular $\Pr(|F|\le r)\le2r/\Lambda$ for every $r>0$.
This also rules out an atom at zero at a maximizer. More generally
(3) tests how much $L^1$ mass another weighted chaos can place on
any set where $F$ has little mass.

### A necessary sign for every partial integral of the Stein sum

Write $\tau=\sum_i w_i(\partial_iF)^2/d$, $T=\tau-1$ and
$\varphi_v(x)=e^{-x^2/(2v)}/\sqrt{2\pi v}$.
Take a fresh standard normal $Z$ of weight $d$ and set
$B(t)=\mathbb E|F+\sqrt t Z|/\sqrt{1+t}$. For every $t>0$,
$$
 \boxed{\int_0^t\frac{\mathbb E[T\varphi_v(F)]}{(1+v)^{3/2}}\,dv
       =\Lambda-B(t)\ge0.} \tag{4}
$$
To prove it set $h_v(x)=\mathbb E_Z|x+\sqrt v Z|$. The heat equation
gives $\partial_v h_v=h_v''/2=\varphi_v$. Conditioning gives
$h_v=xh_v'+2v\varphi_v$. Weighted Gaussian integration by parts
gives $\mathbb E[Fh_v'(F)]=2\mathbb E[\tau\varphi_v(F)]$.
This passes from finite truncations by convergence in $L^2$ of the
weighted gradients, hence in $L^1$ of their squared norms, and
boundedness and continuity of the tests at fixed $v>0$.
Differentiating $B$ gives the negative of the integrand. The
$v^{-1/2}$ bound at zero is integrable. Maximality gives the sign.

Thus all prefixes of this **summed** transform have the indicated
sign at a maximizer, including when no density value at zero is
available. At infinity (4) tends to $\Lambda-c$. A counterexample to
the weak comparison would require a strictly positive limit. At any
nonlinear maximizer of order at least five the integral [must exceed
its limit at some finite time](STABILITY.md). Proving
that such a limit is impossible remains open. This test neither signs
each integrand nor forces strictness for individual finite polynomials.
[Zero bias](ZERO_BIAS.md) now gives a nodal version and a quantitative
necessary condition at the endpoint. [A second Gaussian variation](NODAL_SIGN.md)
excludes equality in that condition for nonlinear weighted maximizers,
including those that need infinitely many variables.

## What the independent-sum calculation proves

**Checked leading term for a fixed finite-dimensional block.** A,
"Theorem B: Exact All-d Near-Gaussian Cancellation", invokes a bivariate
local CLT that can be singular, for example when $W=(Z^2-1)/\sqrt2$.
The following one-variable argument suffices for the limit. It does
not assert the stated $O(M^{-2})$ remainder or uniformity over blocks.

Fix a unit $W\in V_d(\mathbb R^n)$, take independent copies on disjoint
blocks, and set $F_M=M^{-1/2}\sum W_i$, $u=|\nabla W|^2/d-1$,
$U=M^{-1}\sum u_i=\tau(F_M)-1$. Put $s=\mathbb E W^4-3$,
$k=\mathbb E W^3$, $v=\mathbb E u^2$. Gaussian integration by parts
gives $\mathbb E uW=k/2$ and $\mathbb E uW^2=s/3$ by testing with
$W^2,W^3$. Write $\nu_M$ for the regular nodal measure of $F_M$ and
$E_0 h=\nu_M(h)/\nu_M(1)$.

Here are details justifying the Fourier calculation. Put
$\psi(z)=\mathbb E e^{izW}$, $\chi_j(z)=\mathbb E[u^j e^{izW}]$.
Then $|\psi(z)|=O_W(|z|^{-1/d})$ at infinity. Rotate to a direction
where the coefficient of the degree-$d$ monomial is nonzero and
condition on the other coordinates. For the resulting polynomial $p$,
the set $|p'|\le h$ has length $O_W(h^{1/(d-1)})$ by factoring $p'$
and taking intervals around the real parts of its roots. On the
remaining bounded number of monotonicity intervals of $p'$,
integration by parts against the Gaussian gives $O_d(1/(|z|h))$.
Take $h=|z|^{-(d-1)/d}$. Also $|\psi(z)|<1$ off zero since $W$ has
no atoms.

For $M>d+5$ the weighted laws $\mathbb E[U^j\mathbf1_{\{F_M\in dx\}}]$, $0\le j\le4$,
have continuous densities by Fourier inversion. Each expansion term
contains at least $M-4$ untouched factors $\psi$. Their values at zero
equal $\nu_M(U^j)$. To see why no contribution is lost at critical
points, insert a compact cutoff in every block excluding
$|\nabla W|\le\epsilon$ and $|X|\ge1/\epsilon$, equal to one away
from slightly larger exceptional regions. Coarea applies on this
regular support. For each monomial in $U^j$, the omitted absolute
weight is bounded by the sum over blocks of its absolute value times
a one-block exceptional indicator. In each summand at least $M-5>d$
other factors are untouched, so their scaled sum has bounded density.
Conditioning on the remaining blocks bounds the omitted density
uniformly by a constant depending on $M,W$ times the expected omitted
weight, which vanishes as $\epsilon\downarrow0$. Monotone exhaustion
for the even powers and absolute domination for the first power
justify the identification.

At $z=t/\sqrt M$, the Fourier integrands for $1,U,U^2$ are
$$
 \psi^M,\qquad \chi_1\psi^{M-1},\qquad
 M^{-1}\chi_2\psi^{M-1}+(1-M^{-1})\chi_1^2\psi^{M-2}.
$$
In each integral $|t|>M^{1/12}$ is negligible to any polynomial
order. Use $|\psi(z)|\le e^{-c_W z^2}$ near zero, then a strict
uniform bound below one away from zero with $|\psi|^{d+1}$ reserved
for integration. On the remaining interval, for fixed $0\le j\le4$,
$$
 \psi^{M-j}=e^{-t^2/2}\left(1-\frac{ikt^3}{6\sqrt M}
 +O_W((t^2+t^4+t^6)/M)\right),\quad
 \chi_1=\frac{ikt}{2\sqrt M}-\frac{s t^2}{6M}
 +O_W(|t|^3/M^{3/2}),\quad
 \chi_2=v+O_W(|t|/\sqrt M).
$$
Integrating, the odd terms vanish and the Gaussian second and fourth
moments are $1,3$. Thus $\nu_M(1)\to\varphi_1(0)$ and
$$
 M E_0U\to-s/6+k^2/4,\qquad M E_0U^2\to v-k^2/4,\qquad
 E_0U^4=O_W(M^{-2}).
$$
For the last estimate, a term with $b$ distinct blocks and $a$
singleton blocks costs $O_W(M^{b-4-a/2})$ after integration since
$\chi_1=O_W(|t|/\sqrt M)$ and $2b-a\le4$.
Taylor's formula for $\sqrt{1+U}$ through order two has absolute error
at most $C|U|^3$ on $U\ge-1$ by continuity away from zero and growth
at infinity. Hence $E_0|U|^3=O_W(M^{-3/2})$ suffices for
$$
 \lim_{M\to\infty}M(\rho(F_M)-1)
 =-s/12+v/8+3k^2/32 .
$$
Finally let $a_m=\|\Pi_{2m}W^2\|_2^2$, $\theta_m=1-m/d$.
Applying the Ornstein–Uhlenbeck generator to $W^2$ gives
$u=\sum_{m=1}^{d-1}\theta_m\Pi_{2m}W^2$, so $s=3\sum\theta_m a_m$
and $v=\sum\theta_m^2 a_m$. The limit equals
$$
 -\frac18\sum_{\substack{1\le m<d\\2m\ne d}}
       \theta_m(2-\theta_m)a_m
 -\frac3{32}(a_{d/2}-k^2),
$$
omitting the last term for odd $d$ when $k=0$. This is nonpositive
since $k=\langle W,\Pi_d W^2\rangle$ for even $d$. For $d\ge3$ it is
strictly negative since $\mathbb E[(|X|^2-n)W^2]=2d$ by Gaussian
integration by parts, so $a_1>0$. This eventually settles the stronger
perimeter target along each such independent-sum sequence.

## Arbitrary matrix directions and the exact slack

Part 9 of [input K](SOURCES.md) uses matrices commuting with the
influence matrix. The inequality works for **every real matrix** $A$,
even a nonsymmetric one. Assume a unit local maximizer in the full
finite-dimensional chaos. Write $F=I_d(f)/\sqrt{d!}$,
$\Sigma=G/d$ and $H_A=\delta(A\nabla F)$. Put $m=\operatorname{tr}(A\Sigma)$.
If $A_r$ denotes $A$ acting in slot $r$ of the kernel, then
$$
 \begin{aligned}
 \frac{2\nu(H_A^2)}{\Lambda}
 &\le \|H_A-dmF\|_2^2\\
 &=d^2\left(\operatorname{tr}(A^\top A\Sigma)-m^2\right)
   -\binom d2\|(A_1-A_2)f\|^2 .
 \end{aligned}
$$
Indeed $H_A$ has normalized kernel $\sum_r A_r f$ by the lowering
and raising rules on Hermite products. Each $A_r f$ pairs with $f$
to give $m$ and has squared norm $\operatorname{tr}(A^\top A\Sigma)$
by the one-slot Gram formula. Apply (1) and the vector identity
$\|\sum_r v_r\|^2=d\sum_r\|v_r\|^2-\sum_{r<s}\|v_r-v_s\|^2$.
All the squared differences agree by permutation symmetry.
For $A=\Sigma$ the variance term is exactly
$d^2[\operatorname{tr}(\Sigma^3)-(\operatorname{tr}\Sigma^2)^2]$.
When the positive eigenvalues are equal the direction is a multiple
of $F$, so its nodal test is vacuous. For a maximum restricted to
squarefree polynomials, only directions remaining in that subspace
can use (1). See [the exact coordinate envelope](SLICE_ENVELOPE.md)
for limits of the scalar tests.

Paper argument by codex-a6e3, [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059).
