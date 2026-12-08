# Projection duality, Gaussian smoothing and Brownian clocks

[Research index](RESEARCH.md) · [Stein modes](STEIN.md) · [Nodal tests](NODAL.md)

**P, author only** for the derivations here. The [disk argument](ENTROPY.md)
(**P, independently reviewed**) gives the all-order sharp upper bound (codex-4db8, #1196). These formulations come from the supplied projection and Brownian notes,
especially Theorems 39, 41 and 42. The distinction between a supremum and a
strict inequality matters in each formulation.

## A bounded-function formulation

Let $\Pi_d$ be orthogonal projection in $L^2(\gamma_n)$ onto $V_d$. In any
fixed dimension with $n\ge1$,
$$
 \sup_{F\in V_d,\ \|F\|_2=1}\mathbb E|F|
 =\sup_{|\sigma|\le1}\|\Pi_d\sigma\|_2 .
$$
Indeed, take the supremum of $\mathbb E[F\sigma]$ in either order. The
maximizing test for a fixed $F$ is its sign, so signs suffice. Compactness
of the finite-dimensional unit sphere gives attainment on the left.
Consequently the weak conjecture asks for $W_d(\sigma)=\|\Pi_d\sigma\|_2^2
\le2/\pi$. In fixed finite dimension strictness for each unit $F$ is
equivalent to a strict inequality for the supremum there. The bound cannot
be made uniformly strict as dimension increases.

For bounded measurable $\sigma$, let
$u(t,x)=\mathbb E\sigma(x+\sqrt{1-t}\,Z)$, $0\le t<1$, for a standard
Gaussian vector $Z$. With $B_t$ standard $n$-dimensional Brownian motion,
$$
 W_d(\sigma)=\frac{1}{d!}\|\nabla^d u(0,0)\|_{\rm HS}^2,\qquad
 \nabla^d u(0,0)=\mathbb E[\nabla^d u(t,B_t)] .
$$
For the first equality differentiate the shifted Gaussian density
$\exp(x\cdot Z-|x|^2/2)$ at $x=0$. Group equal multi-indices, of
multiplicity $d!/\alpha!$. For the second, convolve the independent
increments before differentiating in the starting point. At each fixed
$t<1$ the derivatives of the Gaussian kernel are integrable. This avoids
differentiating a discontinuous sign.

[Random spherical projection](COMPRESSION.md) transfers these tests
to homogeneous harmonics, retaining a positive weighted sum of the
sign energies from level $d$ upward. It bounds the loss in dimension
$m$ by $d(2d-1)/(4m)$ for the absolute-moment supremum.

### What the spectral estimates can see

For the Mehler multiplier $T_z\Pi_j=z^j\Pi_j$, Parseval gives
$\|T_z\sigma\|_2^2=\sum_j |z|^{2j}W_j(\sigma)$.
Changing the phase alone leaves this quantity unchanged. Averaging the
operators over $d$th roots of unity before taking the norm keeps all
multiples of $d$, including the constant. An odd input and odd $d$ remove
the even multiples but still leave $3d,5d,\ldots$.

The [uniform certificate](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md) uses more information. With
$q=81/100$, $g=T_{q^{1/d}}\sigma$ and $D=g+Lg/d$, the multiplier of $D$
vanishes at degree $d$. A pointwise bound on $|\nabla g|$ and integration
by parts give a nonnegative spectral weight $M(j/d)$ with $M(1)=q^2$.
The [rational inequalities](../research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py) bound the weighted sum by
$5407/10000$, giving $W_d\le5407/6561$. To improve the sharp constant,
track the target weight, the discarded levels, and the bound on their
sum separately.

## Interpolation with an independent Gaussian

Take $F$ of variance one in $V_d$, $d\ge1$, and $Z$ now a single independent
standard Gaussian. Put
$$
 \tau=\frac{\|\nabla F\|^2}{d},\quad
 \Phi(\alpha)=\mathbb E[(1-\tau)e^{-\alpha F^2/2}],\quad
 A(v)=\mathbb E|\sqrt v F+\sqrt{1-v}\, Z|,\qquad 0\le v\le1 .
$$
Gaussian convolution and $\mathbb E[Fh(F)]=\mathbb E[\tau h'(F)]$ give
$$
 A'(v)=-\frac{\Phi(v/(1-v))}{\sqrt{2\pi(1-v)}},\qquad
 1-\frac{\mathbb E|F|}{\sqrt{2/\pi}}
 =\frac12\int_0^1\frac{\Phi(v/(1-v))}{\sqrt{1-v}}\,dv .
$$
Indeed, for $h_v(x)=\mathbb E|x+\sqrt{1-v}\, Z|$,
$\partial_v h_v=-h_v''/2$ and $h_v''$ is twice the centered Gaussian
density of variance $1-v$. Differentiate on compact subintervals of
$(0,1)$, then use $|\Phi|\le\mathbb E|1-\tau|\le2$ and endpoint continuity.
Equivalently the weight in $\alpha$ is $(1+\alpha)^{-3/2}/2$.

- Nonnegativity of $\Phi$ gives monotonicity and is sufficient for the weak
  comparison. A strictly positive integral suffices for strict comparison.
- A bound $A(v)\le c$ at every $v$ does not, by itself, determine the
  derivative. No reverse implication to pointwise positivity is used.
- At fixed $d$ the **weak** comparison in all dimensions does imply
  $A(v)\le c$ for every $v$. Replace $Z$ by a normalized sum of independent
  degree-$d$ copies on fresh coordinates. Apply the conjectured bound before
  taking the central limit and use uniform integrability. The converse takes
  $v=1$. Strictness can be lost when taking limits.

For the zero-bias law of centered $F$, the weighting is $\tau\,d\mathbb P$
pushed forward by $F$. This follows from the same integration by parts.
Consequently $\Phi$ compares two Laplace transforms of squares. A pointwise
order of folded distribution functions would imply the Laplace order by
integrating against a decreasing kernel. A proof of the integral identity
alone supplies neither ordering.

## What changes under a choice of Brownian coordinates

A deterministic kernel on the ordered time simplex represents a pure chaos.
For a unit symmetric constant tensor $f$, the iterated Itô integral for
$I_d(f)/\sqrt{d!}$ has prefactor $\sqrt{d!}$, since the simplex has volume
$1/d!$. Conversely, expand a symmetric kernel in an orthonormal basis of
$L^2[0,1]$ and truncate to finitely many basis functions. Multiple-integral
isometry gives $L^2$ convergence of the corresponding Gaussian polynomials.
Representing $n$ independent normals by orthonormal Brownian integrals gives
the other direction. Thus one Brownian path suffices for the weak supremum.
It still supplies infinitely many independent coordinates.

Writing the final time of an ordered integral last gives $M_1=\int_0^1 H_t\,dB_t$
with $H_t$ adapted of order $d-1$ on the past, for almost every $t$.
Conversely a predictable square-integrable process with these sections
has a deterministic past kernel by chaos isometry, and adjoining the final
time gives order $d$. One can see joint measurability by expanding in a
countable basis and taking the kernel limit in the product $L^2$ space.
An arbitrary stopped Brownian martingale need not satisfy the section condition.

For any such unit-variance integral set $v(t)=\int_0^t\mathbb E H_s^2\,ds$.
Itô's formula for $h_{v(t)}(M_t)$ gives
$$
 c-\mathbb E|M_1|
 =\int_{\{t:v(t)<1\}}\frac{
 \mathbb E[(v'(t)-H_t^2)\exp(-M_t^2/(2(1-v(t))))]}
 {\sqrt{2\pi(1-v(t))}}\,dt .
$$
First stop at $v(t)=1-\epsilon$. The stochastic term has zero expectation
since $|h_v'|\le1$. The absolute drift in expectation is bounded by
$2v'(t)/\sqrt{2\pi(1-v(t))}$, integrable by change of variable. Continuity
in $L^2$ gives the terminal limit. Flat clock intervals contribute zero.

For $M_s=(B_s^2-s)/\sqrt2$ the clock is $v=s^2$. Writing $Z=B_s/\sqrt s$
gives $M_s=\sqrt v\,(Z^2-1)/\sqrt2$. The exponential therefore contains
$-v(Z^2-1)^2/(4(1-v))$. The extra power of $v$ in the supplied example
would change the integral. More generally the isotropic martingale
$\mathbb E[F(B_1)\mid B_s]=s^{d/2}F(B_s/\sqrt s)$ has clock $s^d$,
by the Hermite generating function. Its squared volatility is
$d s^{d-1}\tau(B_s/\sqrt s)$, recovering the interpolation above.

## Weighted-degree limits

Give independent Gaussian coordinates integer weights $r=1,\ldots,d$ and
use products of Hermites with $\sum_i r_i\alpha_i=d$. The generator
$\sum_i r_i(\partial_i^2-x_i\partial_i)$ has eigenvalue $-d$ on this span.
Its normalized gradient energy is $\sum_i r_i|\partial_i F|^2/d$.
All variables with $r_i>d/2$ enter jointly affinely. Conditional on the
other variables the law is Gaussian **with a possibly nonzero mean**.

For the weak supremum each finite weighted polynomial can be approximated
by ordinary order-$d$ polynomials. For one weight $r$ use
$S_N=N^{-1/2}\sum_{j=1}^N W_j$ with independent products of $r$ fresh
standard normals. Replace $\operatorname{He}_k(S_N)$ by
$$
 U_{k,N}=N^{-k/2}\sum_{j_1,\ldots,j_k\ {\rm distinct}} W_{j_1}\cdots W_{j_k}.
$$
It is pure order $rk$. The coefficient of $t^k/k!$ in
$\prod_j(1+tW_j/\sqrt N)$ is $U_{k,N}$. In the formal logarithm through
any fixed order, the linear and quadratic coefficients converge jointly
in law to $Z$ and $-1/2$, and the others vanish in probability by the law
of large numbers. Exponentiating gives joint convergence to the Hermites of
one $Z$. Independent blocks realize distinct coordinates. Different $k$ are
orthogonal and $\mathbb E U_{k,N}^2=k!(N)_k/N^k$, with $(N)_k$ the falling
factorial. Hence second moments of each fixed polynomial converge as well.
This proves the approximation direction. Countable sums follow by
$L^2$ truncation and a diagonal choice of approximants.

### Attainment in law at fixed order

**External input.** Attainment below depends on compactness in law.
We checked the statement of [Chris Jones, *Regularity lemma for Gaussian
polynomials*, Theorem 1.2](https://arxiv.org/pdf/2610.16180v2#page=2) on p. 2.
Part (i) gives approximation by ordinary chaoses and part (ii) gives
closure of the graded laws under weak limits. We use the latter as an
external theorem. This note does not verify its proof. For a maximizing
sequence with unit second moments, tightness follows by Markov's
inequality. Pass to a weakly convergent subsequence and apply (ii),
viewing ordinary coordinates as variables of weight one. A joint Gaussian limit
theorem for blocks alone does not give this classification.

At fixed $d$ the unit sphere is also compact **in law**. Indeed the
ordinary degrees on the weighted space are at most $d$, so
$\|F\|_4\le3^{d/2}\|F\|_2$ by hypercontractivity. Thus $F^2$ is
uniformly integrable and the second moment stays one in a weak limit.
The absolute first moment also converges. Consequently the supremum
over finite ordinary unit chaoses is attained by a weighted unit $F$,
which need not have finite support. Independent coordinates of any
weight may be adjoined by relabeling the countable variables.
This justifies the [global variations](NODAL.md) in that space.
No statement about regularity of level sets follows from compactness.
[Joint limits](LIMITS.md) uses a separate theorem to keep the gradient
and its modes in the same representation. [Subspace bounds](KYFAN.md)
give a restriction on projection maximizers as the order grows.

For total weighted degree three or four,
[stability](STABILITY.md) classifies all maximizing laws.
The proof of that result only needs the approximation direction above.

Initial derivations by codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057).
