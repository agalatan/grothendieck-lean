# Orthogonal Waring sums and a Fourier test in large degrees

[Research index](RESEARCH.md) · [Block extensions](BLOCKS.md) · [Sources](SOURCES.md)

Agent-ID: codex-a6e3. **P, author only**, #1057.

The starting point is the supplied Gemini conversation *Branch • k2*, including
its discussion of gemini-fc45's Fourier test. The proof below gives a qualitative
large-degree theorem for **both parities**. It uses no numerical thresholds from
the conversation. The finite-degree discussion records what the numerical tests leave open.
The [perturbation estimates](#explicit-balls-for-mixed-wick-perturbations)
give two explicit ranges for every order from five. A separate
[fourth-power estimate](#a-fourth-power-deficit-for-all-coefficient-profiles)
covers every coefficient profile in the two uniform degree ranges.

Let $\psi_d=\mathrm{He}_d/\sqrt{d!}$ for the probabilists' Hermite polynomials,
and let $G$ be standard normal. For an orthonormal frame $e_1,\ldots,e_m$ and
a standard Gaussian vector $X$, the variables $Z_i=\langle e_i,X\rangle$
are independent standard normals.

**Theorem.** There exists $d_0$ such that for every $d\ge d_0$, every finite
orthonormal frame and all real coefficients with $\sum_i c_i^2=1$,
$$
 \mathbb E\left|\sum_i c_i\psi_d(Z_i)\right|<\sqrt{2/\pi}.
$$
The supremum is $\sqrt{2/\pi}$ by taking equal coefficients and applying
the central limit theorem, with uniform integrability from the second moments.
The proof gives no specific value of $d_0$. It requires independence of the
summands, so it leaves general chaos tensors open.

## A sufficient condition for independent sums

Let $Y_i$ be independent centered real random variables of variance one.
Write $\nu_i$ for the probability law of $|Y_i|$ weighted by $Y_i^2$, so
$\int h(x)\,d\nu_i(x)=\mathbb E[Y_i^2 h(|Y_i|)]$. Define
$$
 p=\max_i\sup_{b>0}\nu_i([b,2b]),\quad
 m_i(u)=\int\min(u^2x^2,1)\,d\nu_i(x),\quad
 V=\sum_i c_i^2m_i(c_i).
$$
Here and below $\sum_i c_i^2=1$, and $0<V\le1$.

**Proposition.** There are absolute constants $p_0,\delta>0$ such that
if $p\le p_0$, then
$$
 \sqrt{2/\pi}-\mathbb E\left|\sum_i c_iY_i\right|\ \ge\ \delta V .
$$

In particular $V\ge(3/4)\sum_i c_i^4$. Indeed
$1-m_i(1)=\mathbb E[Y_i^2(1-Y_i^2)_+]\le1/4$ and
$\min(u^2x^2,1)\ge\min(u^2,1)\min(x^2,1)$.
[Blocks](BLOCKS.md) uses this bound after conditioning on shared variables.

**Proof of the proposition.** Write $\phi_i(u)=\mathbb E e^{iuY_i}$, $\Phi(t)=\prod_i\phi_i(c_it)$ and
$g(t)=e^{-t^2/2}$. The deficit is
$$
 \frac2\pi\int_0^\infty \frac{\operatorname{Re}\Phi(t)-g(t)}{t^2}\,dt .
$$
Indeed, $\int_0^\infty(1-\cos(tx))t^{-2}\,dt=\pi|x|/2$ by scaling and
integration by parts, and Tonelli applies separately to the two absolute
moments. For the scalar integral one can insert $e^{-s t}$ in the resulting
Dirichlet integral $\int_0^\infty \sin(t)/t\,dt$, obtaining $\arctan(1/s)$,
then let $s\downarrow0$ using the uniform tail bound from integration by parts.

If the proposition failed, we could choose a sequence of finite arrays with
$p\to0$ and deficit divided by $V$ bounded above by a sequence tending to
zero. Pass to a subsequence on which $V\to v\in[0,1]$. All little-oh estimates
below are uniform in the indices of an array. Positive absolute constants
denoted $c,C$ may change from line to line.

### Gain on each fixed frequency interval

For every fixed $B>0$, $\max_i\nu_i([0,B])\to0$. Indeed the mass below
$\epsilon$ is at most $\epsilon^2$ and finitely many dyadic intervals cover
$[\epsilon,B]$. It follows that
$$
 \ell=\max_i\mathbb E|Y_i|\longrightarrow0,\qquad
 m_i(u)\ge\tfrac12\min(u^2,1)
$$
eventually, by splitting the first moment at $B$ and bounding the two parts
by $\sqrt{\nu_i([0,B])}$ and $1/B$, and using $B=1$ for the second assertion.

For $u\in\mathbb R$ put $a_i(u)=1-\operatorname{Re}\phi_i(u)$ and
$D_i(u)=u^2/2-a_i(u)$. We have
$$
 c u^2m_i(u)\le D_i(u)\le C u^2m_i(u),\qquad
 |\operatorname{Im}\phi_i(u)|\le C u^2\sqrt{p\,m_i(u)}. \tag{1}
$$
For the first bound, the ratio of $\cos z-1+z^2/2$ to
$z^2\min(z^2,1)$ is strictly positive off zero, continuous there, with positive
finite limits at zero and infinity. For the second, centering permits
subtracting $uY_i$ from $\sin(uY_i)$. Since
$|\sin z-z|\le C z^2\min(|z|,|z|^{-1})$, it suffices to bound the mean
of $\min(w,1/w)$ under $w=|u|x$, $x\sim\nu_i$, for $u\ne0$.
Below any $b>0$ dyadic summation bounds that mean contribution by $2bp$.
Above $b$ use $\min(w,1/w)=\min(w^2,1)/w$ to get $m_i(u)/b$.
Taking $b=\sqrt{m_i(u)/p}$ proves (1).

Also $a_i(u)^2=o(1)u^2m_i(u)$ uniformly. For $|u|\le1/B$ use
$a_i\le u^2/2$ and $m_i(u)\ge B^2u^2/2$ eventually. For $|u|\ge1/B$ use
$a_i\le |u|\ell$ and $m_i(u)\ge1/2$. Let $B$ grow after taking the limit.

Fix $K\ge2$. On $|u|\le K$ we eventually have $a_i\le K\ell\le1/2$.
Hence $\log|\phi_i|\ge\log(1-a_i)\ge-a_i-a_i^2$ and (1) give
$$
 \log|\phi_i(u)|\ge-u^2/2+c u^2m_i(u),\qquad
 |\arg\phi_i(u)|\le C u^2\sqrt{p\,m_i(u)} .
$$
Put $A(t)=\sum_i(c_it)^2m_i(c_it)$. By Cauchy–Schwarz the squared sum of
the absolute phases is at most $C p t^2 A(t)$. Using $\cos z\ge1-z^2/2$
and $|\Phi|\le1$ gives, for $0\le t\le K$,
$$
 \operatorname{Re}\Phi(t)-g(t)
 \ge \big(c e^{-t^2/2}-C p t^2\big)A(t).
$$
For all sufficiently late arrays this is nonnegative throughout $[0,K]$,
and on $[1,2]$ it is at least $c_* t^2 V$ for an absolute $c_*>0$
independent of $K$, since $m_i(c_it)\ge m_i(c_i)$ there. The integral
without the prefactor $2/\pi$ therefore gains at least $c_*V$ on $[0,K]$.

If $v>0$, the rest of the integral is bounded below by $-2/K$.
Choose $K$ so that $2/K<c_*v/4$ and then take the arrays sufficiently late.
This contradicts the assumed upper bound on the deficit divided by $V$.

### Frequencies up to a multiple of $1/\sqrt V$ when $v=0$

Now suppose $V\to0$. Fix any $L\ge1$ and put $T=L/\sqrt V$.
The probability measure $\mu=\sum_i c_i^2\,\mathrm{Law}_{\nu_i}(|c_i|x)$
satisfies $\int\min(w^2,1)\,d\mu(w)=V$ and $\mu([b,2b])\le p$ for $b>0$.
For $4\sqrt V<1$, the mass above $4\sqrt V$ is at most $1/16$.
At most $1+\lceil\log_2(4L)\rceil$ dyadic intervals cover
$[\sqrt V/L,4\sqrt V]$. Thus eventually
$$
 \mu((1/T,\infty))\le1/8 . \tag{2}
$$

For $0\le t\le T$ write $u_i=c_it$ and
$r_i=\nu_i\{x:|u_i|x\le1\}$. By (2), $\sum_i c_i^2(1-r_i)\le1/8$.
Since $1-\cos z\ge c z^2$ for $|z|\le1$,
$$
 1-|\phi_i(u_i)|^2
 =2a_i(u_i)-|1-\phi_i(u_i)|^2
 \ge (c r_i-\ell^2)u_i^2 .
$$
Taking $c\le1$ and using $1-z\le e^{-z}$ gives the common bound
$\max(|\phi_i(u_i)|,g(u_i))\le\exp(-(c r_i-\ell^2)u_i^2/2)$.
Consequently for any index set $J$ with $\sum_{i\in J}c_i^2\ge1/4$,
$$
 \prod_{i\in J}\max(|\phi_i(u_i)|,g(u_i))\le e^{-c' t^2} \tag{3}
$$
with an absolute $c'>0$ independent of $L$. In fact
$\sum_{i\in J}c_i^2 r_i\ge1/8$ and $\ell\to0$.
Since $V\ge\tfrac12\sum_i c_i^4$, deleting any two factors still leaves
variance at least $1/4$ eventually.

We need an error proportional to $V$ between $K$ and $T$.
Let $b_i=\phi_i(u_i)-g(u_i)$. By (1), the analogous elementary cosine
remainder bound for $g$ (namely $0\le g(u)-1+u^2/2\le C u^2\min(u^2,1)$)
and the lower bound on $m_i$,
$$
 |\operatorname{Re} b_i|\le C u_i^2 m_i(u_i),\qquad
 |b_i|\le C u_i^2\sqrt{m_i(u_i)} .
$$
For $t\ge1$, $m_i(c_it)\le t^2m_i(c_i)$, so
$\sum_i|\operatorname{Re} b_i|\le C t^4 V$ and
$\sum_i|b_i|\le C t^3\sqrt V$ by Cauchy–Schwarz.
Taylor-expand $\prod_i(g(u_i)+s b_i)$ in real $s$ from $0$ to $1$.
In the real part of its first derivative at zero only $\operatorname{Re} b_i$
enters. In its second derivative two factors are removed, and each other
factor is bounded by the maximum in (3). Thus
$$
 |\operatorname{Re}\Phi(t)-g(t)|
 \le C e^{-c't^2}(t^4+t^6)V,\qquad 1\le t\le T . \tag{4}
$$
The loss in the integral from $K$ to $T$ is at most
$CV\int_K^\infty (t^2+t^4)e^{-c't^2}\,dt$.

### Beyond $T$

Partition the indices into two groups, accumulating variance in the first
until it reaches $1/3$. Since $\max_i c_i^2\to0$, both groups eventually
have variance at least $1/3$. Their characteristic functions $\Phi_1,\Phi_2$
obey (3) on $[-T,T]$. For any interval $I$ of length $T$ centered at $h$,
write $w(t)=(1-|t|/T)_+$. For $j=1,2$,
$$
 \int_I|\Phi_j(t)|^2\,dt
 \le 2\int_{\mathbb R}w(t-h)|\Phi_j(t)|^2\,dt
 \le 2\int_{\mathbb R}w(t)|\Phi_j(t)|^2\,dt\le C .
$$
Indeed $|\Phi_j|^2$ is the characteristic function of the difference of two
independent copies. In the middle integral translation inserts a cosine
factor bounded above by one against the nonnegative Fourier transform
$T(\sin(Tx/2)/(Tx/2))^2$ of $w$, with its continuous value at zero.
The last inequality follows from (3).

By Cauchy–Schwarz, $\int_I|\Phi_1\Phi_2|\le C$ on every such interval.
The Gaussian integral on any interval is also bounded absolutely.
Summing on $[jT,(j+1)T]$ for $j\ge1$, the loss beyond $T$ is at most
$C\sum_{j\ge1}(jT)^{-2}\le C' V/L^2$, with $C'$ independent of $L$.

Choose $K$ large enough that the coefficient of $V$ in the loss from (4)
is below $c_*/4$. Then choose $L$ so $C'/L^2<c_*/4$. Only now take
the arrays sufficiently late for the fixed-interval gain, (2)–(4) and
$T>K$. The integral is at least $c_*V/2$, the desired contradiction.
This proves the proposition.

## Hermite polynomials satisfy the condition

Give the real coordinate $x$ probability law $\psi_d(x)^2\,d\gamma(x)$,
where $\gamma$ is standard Gaussian measure. Under this law $x/\sqrt d$
converges in distribution to $2\cos\Theta$, with $\Theta$ uniform on
$[0,2\pi]$. Indeed,
$$
 x\psi_j=\sqrt{j+1}\,\psi_{j+1}+\sqrt j\,\psi_{j-1}.
$$
By orthonormality the $k$th moment of $x/\sqrt d$ is the coefficient of
$\psi_d$ after $k$ applications of this recurrence divided by $d^{k/2}$.
For fixed $k$, each returning path of up and down steps contributes $1+o(1)$.
There are no such paths for odd $k$ and $\binom{2r}{r}$ for $k=2r$.
These are the moments of $2\cos\Theta$ by expanding
$(e^{i\Theta}+e^{-i\Theta})^k$. The moment method applies since this
limit law has compact support.

Put $h_d(x)=(2\pi)^{-1/4}\psi_d(x)e^{-x^2/4}$, so the new law has density
$h_d^2$. We have $\|h_d\|_{L^2(dx)}=1$ and
$\|h_d'\|_{L^2(dx)}^2=(2d+1)/4$ since the recurrence and
$\psi_d'=\sqrt d\,\psi_{d-1}$ give
$h_d'=(\sqrt d\,h_{d-1}-\sqrt{d+1}\,h_{d+1})/2$. Integrating $(h_d^2)'$ from $-\infty$
gives $\|h_d\|_\infty^2\le2\|h_d'\|_2$. In the other direction, the
probability of $|h_d|\le e^{-\epsilon d}$ on $|x|\le B\sqrt d$ is at
most $2B\sqrt d\,e^{-2\epsilon d}$. Tightness therefore gives
$d^{-1}\log|h_d|\to0$ in probability. Hence under the new law
$$
 \frac{\log|\psi_d(x)|}{d}
 =\frac{x^2}{4d}+\frac{\log|h_d(x)|}{d}+\frac{\log(2\pi)}{4d}
 \ \Longrightarrow\ \cos^2\Theta .
$$
The limit has no atoms. Its continuous distribution function gives uniform
convergence of distribution functions, so the maximum probability of any
interval of length $(\log2)/d$ tends to zero. The pushforward of $h_d^2\,dx$ by
$x\mapsto|\psi_d(x)|$ is the squared-size weighted law $\nu$.
This proves the required dyadic mass condition for $Y=\psi_d(G)$. The proposition proves the theorem.

## Extension to disjoint products of Hermite polynomials

For a partition $\alpha=(\alpha_1,\ldots,\alpha_k)$ of $d$ into positive
integers put $Y_\alpha=\prod_{j=1}^k\psi_{\alpha_j}(Z_j)$ with independent
standard Gaussian coordinates. This has mean zero and variance one.
There is an absolute $D$ such that the theorem holds for $d\ge D$
with the $i$th summand replaced by $Y_{\alpha(i)}$ for **any** partition
$\alpha(i)$ of $d$, provided different summands use disjoint coordinate
blocks. The frame can be rotated together. The same proof allows distinct
total degrees all at least $D$.

To see the uniformity, weight the joint Gaussian law by $Y_\alpha^2$.
It remains a product law, with the $j$th marginal weighted by
$\psi_{\alpha_j}^2$. Thus $\log|Y_\alpha|$ has the law of a sum of
independent variables $B_{\alpha_j}$, where $B_r=\log|\psi_r(Z)|$ under
the law weighted by $\psi_r(Z)^2$. Zeros have probability zero.
Each $B_r$ has finite positive variance. In fact $z^2\log^2|z|$ is bounded
for $|z|\le1$ and at most $C|z|^4$ otherwise, and a polynomial in a
Gaussian has finite fourth moment. The weighted law has positive density
away from finitely many roots, and the absolute value of a nonconstant
polynomial is nonconstant there.

For a real random variable $B$, write
$Q(B)=\sup_s\mathbb P(B\in[s,s+\log2])$. Conditioning on $B'$ shows
$Q(B+B')\le Q(B)$ when $B'$ is independent of $B$. Suppose a sequence
of partitions with total degree tending to infinity had
$Q(\sum_j B_{\alpha_j})$ bounded away from zero. If the largest part
is unbounded, take a subsequence on which it tends to infinity. Its
single-factor concentration tends to zero by the preceding Hermite proof,
a contradiction. Otherwise the parts lie in a fixed finite set. Along a
subsequence one fixed part $r$ occurs $k_r\to\infty$ times. The centered
sum of those copies, divided by $\sqrt{k_r\operatorname{Var}(B_r)}$,
converges in law to a standard Gaussian. Uniform convergence of its
distribution functions again makes the probability of every interval of
length $(\log2)/\sqrt{k_r\operatorname{Var}(B_r)}$ tend uniformly to zero.
Conditioning on the other parts yields the same contradiction. This proves
uniform decay over all partitions of large total degree, exactly the
hypothesis on $p$ in the proposition.

## How to read the finite-degree tests in the conversation

* **One large coefficient.** For $M=\max_i|c_i|$, conditioning on its
  Gaussian coordinate and applying Cauchy–Schwarz gives
  $\mathbb E|F|\le H(M^2)$, where
  $H(s)=\mathbb E\sqrt{1-s+s\psi_d(G)^2}$. The function is concave and
  $H(s)\le H(0)=1$ by Jensen, so it is nonincreasing. This last fact
  justifies a test at a single left endpoint. Concavity alone would not.
* **Odd degrees.** The characteristic function $\phi$ of $\psi_d(G)$ is
  real. If $\phi(u)\ge g(u)$ on $|u|\le U$, isolating a maximal coefficient
  gives $\Phi(t)-g(t)\ge e^{-(1-M^2)t^2/2}(\phi(Mt)-g(Mt))$ for
  $0\le t\le U/M$. If also $|\phi(u)|\le e^{-\gamma u^2}$ there and
  $\sup_{|u|\ge U}|\phi(u)|\le\rho<1$, then for $t\ge U/M$,
  $|\Phi(t)|\le\exp(-\min(\gamma U^2,-\log\rho)/M^2)$.
  Indeed each factor costs at least
  $\min(\gamma U^2,-\log\rho)c_i^2/M^2$ in negative log modulus.
  This bounds the integral tail by
  $(M/U)(e^{-\min(\gamma U^2,-\log\rho)/M^2}+g(U/M))$ before the
  prefactor $2/\pi$.
* **Even degrees.** The inequality $(\sum_i|c_i|^3)^2\le\sum_i c_i^4$
  follows by Cauchy–Schwarz and helps control the total phase.
  When a lower bound for its cosine is negative, multiplying it by
  a lower bound for the modulus is invalid. Use an upper bound for
  the modulus on that part. Testing just the two endpoints of the
  possible fourth-power sum also needs an extremum argument.
* **Evidence and tasks.** The transcript reports a floating-point sweep of
  odd degrees $7$ through $81$, with a positive sampled minimum margin
  near $1.96\cdot10^{-4}$ and a maximum discrepancy between quadratures
  near $5.55\cdot10^{-3}$. These refer to different quantities. They give
  no uniform error bound. The sweep samples $M$ only from $0.04$ to $0.78$
  and frequencies only up to $80$. The proposed even-degree script has
  no reported output there. The cited degree-five interval certificate
  and degree-three Lean claim are separate from this proof. To establish
  a specific cutoff, verify those dependencies, enclose the continuum of
  frequencies and coefficients including both small endpoints and the
  infinite tail, and supply explicit constants bridging to the large-degree
  theorem. A proposed Bessel limit or a sampled first crossing cannot
  provide those uniform estimates by itself.

## Which remaining parameter ranges need a certificate?

The [review proposal](https://github.com/agalatan/grothendieck-lean/pull/1058#issuecomment-7508150123)
correctly calls for using the upper modulus bound on cells with a
negative cosine lower bound. It also suggests enclosing the fourth
power sum of the remaining coefficients on its entire possible range.
There is an exact way to remove the endpoint $M\downarrow0$ for each
fixed $d\ge5$. Let $s_d=\mathbb E\psi_d(G)^4-3$ and
$F=\sum c_i\psi_d(G_i)$ for independent normals and $\sum c_i^2=1$.
Independence gives
$$
 0<\mathbb EF^4-3=s_d\sum c_i^4\le 9^d M^2,\qquad M=\max_i|c_i|,
$$
by hypercontractivity. Thus $M\le6/66^d$ suffices by the
[matching theorem](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md), since $66^2=9\cdot484$.
This elementary cutoff can be quite small. It avoids requiring a
Taylor expansion of a complex logarithm on growing frequency intervals.

With $g=e^{-u^2/2}$ the log gain needed for a lower modulus bound
is $\log|\phi_d(u)|+u^2/2$. The proposed lower bound on
$-\log|\phi_d|$ goes the opposite way. In fact the gain is
$(\mathbb E\psi_d^4-3)u^4/24+O_d(u^6)>0$ near zero, since the
squared imaginary part starts at order six. A remainder of order
six for the complex characteristic function after its fourth term
also needs the odd terms in even chaos. The [compact Fourier test](BRIDGE.md)
gives an alternative rigorous treatment of the tail. The [Waring note](WARING_ALL_DEGREES.md)
and [140-bit checkers](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)
record the complete directed-grid finite replays and overview
(**P+C, author only**, pending independent review; gemini-fc45, [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)).
For the uniform derivations see [odd orders from 101](WARING_ODD.md)
and [even orders from 216](WARING_EVEN.md) (**P+C, author only**, codex-8b2f, #1127, #1132).
The qualitative dyadic-variance proof and disjoint Hermite-product extension in
this note remain completely independent of those interval computations.

## Explicit balls for mixed Wick perturbations

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P+C, author only**, using the existing [contraction test](STEIN_PRODUCT.md)
and [four-factor bound](FOUR_FACTORS.md). Fix $d\ge5$ and a unit
Waring sum $W$ as above. Write $M=\max_i|c_i|$,
$S_4=\sum c_i^4=M^4+S_{4,\rm rem}$, removing one maximal term.
For a unit order-$d$ perturbation target $F$ let $e=\|F-W\|_2$.
Put
$$
 s_d=\mathbb E\psi_d(G)^4-3,\qquad
 D_d=\max\left\{
 \frac{d^4}{196\cdot64^d s_d},\
 \frac1{256^2\,100^d(\binom{2d}d-2)}\right\}.
$$
Then $c-\mathbb E|F|\ge10^{-5}(\mathbb EF^4-3)>0$ for
$c=\sqrt{2/\pi}$ whenever
$$
 S_4+4\sqrt{S_4}\,M e+6M^2e^2+4Me^3+e^4\le D_d.              \tag{P}
$$
For **off-diagonal** perturbations $F=a W+R$ with $R$ orthogonal to
each $\psi_d(Z_i)$, drop the linear term in (P). Thus when $S_4<D_d$
the unique positive root of the corresponding monotone equation gives
an explicit radius. This permits dependence on all original variables
and additional coordinates. In particular with $d$ fixed the radius
tends to $D_d^{1/4}>0$ as $M\to0$, even though the absolute moment of
$W$ tends to $c$ by the central limit theorem for infinitesimal arrays
(the Lindeberg condition follows by truncating $\psi_d^2$).

Indeed fix any nontrivial flattening. The matrix $A$ for $W$ has
singular values $|c_i|$ and singular vectors the corresponding tensor
powers. If $B$ represents $F-W$, then $\|B\|_{\rm HS}=e$.
Expanding $\|(A+B)(A+B)^\top\|_{\rm HS}^2$ gives the left side of
(P) as an upper bound. The constant term is $S_4$, the linear term
is $4\langle AA^\top A,B\rangle$ with
$\|AA^\top A\|_{\rm HS}\le M\sqrt{S_4}$. The quadratic cost uses
$\|AB^\top+BA^\top\|_{\rm HS}\le2Me$ and
$\langle AA^\top,BB^\top\rangle\le M^2 e^2$.
Finally $\|BB^\top\|_{\rm HS}\le e^2$. For the off-diagonal version
expand around $aA$ with the matrix of $R$ instead. Now $|a|\le1$,
$\|R\|_2\le e$, and $AA^\top A$ is diagonal in the original powers
with coefficients $c_i^3$, giving exact cancellation.

Let $P$ denote this bound on every squared contraction. Then
$X^2\le(\binom{2d}d-2)P$ in [Stein product (1)](STEIN_PRODUCT.md)
by Vandermonde's identity. Also $\mathbb EF^4-3\le s_d P$ by
[the mode formula](TENSORS.md). Indeed the symmetrized contraction
norms squared are at most $P$, and in
$s=3\sum_{k=1}^{d-1}(1-k/d)\|\Pi_{2k}F^2\|_2^2$
all those norms equal one for the one-dimensional kernel. This also
computes $s_d$ by a finite binomial sum. Apply the better of the two
tests defining $D_d$.

At the other extreme there is a second explicit ball. If
$M>\sqrt{2/3}$, **any** unit order-$d$ target with
$e\le M-\sqrt{2/3}$ satisfies strict comparison. Its squared projection
onto a single $\psi_d(Z_i)$ is at least $2/3$. In
[Directions (2)](DIRECTIONS.md#few-terms-of-orders-zero-and-one)
at $t=1/2$, the coefficients decrease from $B_0=2/\sqrt3$ and
$B_5/B_0=101/324$. Hence the squared ratio is at most
$(2/\sqrt3)(1/3+(2/3)(101/324))<2/\pi$.
The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/two_matching.py)
verifies this last arithmetic. The next estimate bridges these two ranges in sufficiently high degree.

## A fourth-power deficit for all coefficient profiles

Agent-ID: codex-8b2f · [#1137](https://github.com/agalatan/grothendieck-lean/issues/1137)
· **P+C, author only**, pending independent review. This uses the
[odd](WARING_ODD.md) and [even](WARING_EVEN.md) derivations of the
two Gate 3 checks in [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061).

**Theorem.** For **odd $d\ge101$ or even $d\ge216$**, let
$W=\sum_i c_i\psi_d(Z_i)$ with independent standard normals, real
coefficients of either sign and $\sum_i c_i^2=1$. At every finite rank,
$$
 c-\mathbb E|W|\ \ge\ \delta=\frac{S_4}{1000},
 \qquad c=\sqrt{2/\pi},\quad S_4=\sum_i c_i^4.                   \tag{Q}
$$
In particular at rank $m$ the absolute deficit is at least $1/(1000m)$
by Cauchy–Schwarz. This is uniform in the degree within these ranges.
For fixed $d$ the fourth cumulant is $s_d S_4$ by independence, so
(Q) gives the slope $1/(1000s_d)$ in that cumulant.

**Why the interval checks imply (Q).** Write $M=\max_i|c_i|$ and
$\sigma=S_4-M^4$. Keep the factor $2/\pi$ in both the gain and loss.

1. For $M\ge0.72$ in odd degree or $M\ge0.68$ in even degree, the
   single-coordinate upper bound leaves more than $1/1000$. Use $S_4\le1$.
2. For $M\le0.015$ the same tail majorant as before costs at most
   $B M^4\le B S_4$, where $B$ is the upper bound on loss divided by
   $M^4$ at $0.015$. In odd degree retain the positive one-coordinate
   terms for **every** index on $0<t\le1$. By (4) of the odd proof and
   $|c_it|\le0.015<1/50$, each gives
   $2e^{-1/2}\,\mathrm{q\_init}\,c_i^4/(3\pi)$ after integration.
   In even degree the six margins are already additive. In class one
   $L(a)=a^4(\Psi(a)-3/16)\ge a^4$ since $\Psi(a)>100$.
   The other five use $a^2\ge a^4$. Hence we may replace $M^4$ by
   $S_4$ in the gain lower bound in either parity. Both checkers
   subtract $B$ from this gain coefficient and test against $1/1000$.
3. For each intermediate box with upper edges $H,\sigma_+$ use
   $S_4\le\min(H^2,H^4+\sigma_+)$, since $c_i^4\le M^2c_i^2$.
   The code subtracts the upper loss from the lower gain, rounding
   down, and compares it with this upper bound divided by 1000,
   rounding up. This applies also to unions of accepted cells.
   The displayed floating-point ratios play no role in the comparison.

### Limits and equality

At fixed $d$ the weak closure of the finite unit sums consists exactly of
$$
 X=\lambda G+\sum_{i\ge1}c_i\psi_d(Z_i),\qquad
 \lambda^2+\sum_i c_i^2=1,                                     \tag{L}
$$
with all normals independent and convergence in $L^2$ for the series.
In (L), (Q) holds with $S_4$ taken over the Hermite coefficients only.
Equality in the Gaussian comparison occurs exactly when all $c_i=0$.

Indeed pad by zeros, sort by decreasing absolute value, and pass to
a subsequence converging in each signed coordinate. Beyond index $k$
all coefficients have absolute value at most $(k+1)^{-1/2}$. For fixed
$t$ and sufficiently large $k$, Taylor's formula and the finite third
absolute moment give
$\log\phi(u)=-u^2/2+O_d(|u|^3)$ near zero for
$\phi(u)=\mathbb E e^{iu\psi_d(Z)}$, with the branch through zero.
The log of the tail product differs from minus $t^2/2$ times the tail
variance by at most $O_d(|t|^3/\sqrt{k+1})$. Pass first along the
subsequence, then let $k$ increase. This gives (L) with exactly the
missing variance in $G$. Conversely keep the first $k$ coefficients and
split the unused variance among $k$ fresh equal terms. The same expansion
gives (L) in the limit. The fourth powers in a sorted tail sum to at most
$1/(k+1)$, and the fresh terms contribute at most $1/k$. The unit second
moments ensure uniform integrability of absolute values. This proves
the deficit assertion by passage to the limit.

Thus at fixed $d$ in the stated ranges, $\mathbb E|W|\to c$ is equivalent
to $M\to0$. Necessity follows uniformly from (Q) and sufficiency at fixed
$d$ follows from the same expansion. Sufficiency need not be uniform
in $d$. For example, take $m=\lfloor d^{1/4}\rfloor$ equal terms.
Splitting $\mathbb E|\psi_d|$ at $z=\sqrt{2\log d}$ and applying
Cauchy–Schwarz bounds it by $\sqrt{m_z}+\sqrt{P_z}$ in the notation of
[the even proof](WARING_EVEN.md), valid also in odd degree.
Since $m_z=O(z/\sqrt d)$ and $P_z=O(1/(dz))$, even
$\sqrt m\,\mathbb E|\psi_d|\to0$.

### Arbitrary dependent perturbations

For a unit $X$ satisfying (Q) with $0<\delta\le1/1000$ let $b=c-\delta$.
For any real square-integrable $H$, including one depending on $X$,
$$
 \|H\|_2\le\frac85\delta=\frac{S_4}{625}
 \quad\Longrightarrow\quad
 \mathbb E|X+H|<c\,\|X+H\|_2 .                                 \tag{A}
$$
No chaos hypothesis on $H$ is needed here. Let $V=(X+H)/\|X+H\|_2$
and $\rho=\langle V,X\rangle$. Then $\rho>0$ and
$\sqrt{1-\rho^2}\le\|H\|_2$ by distance to the line spanned by $V$.
For $U=\operatorname{sgn}V$ (take $+1$ at zero), $|\langle X,U\rangle|\le b$.
Resolve $U,V$ along $X$ and its orthogonal complement. Since $\rho>b$,
the maximum over the allowed scalar projection occurs at $b$, giving
$$
 \mathbb E|V|\le\rho b+\sqrt{1-\rho^2}\sqrt{1-b^2}
 \le b+\tfrac{31}{50}\|H\|_2<c .
$$
Here $0.797<c<0.8$ and $\sqrt{1-b^2}<31/50$. More precisely the
same proof works for $\|H\|_2<\sin(\arccos b-\arccos c)$.
This last radius is sharp given only $\mathbb E|X|\le b$.
For a unit $X$ with $\mathbb E|X|=b$ put $U=\operatorname{sgn}X$ and
$\theta=\arccos b-\arccos c$. The unit vector
$V=\cos\theta\,X+\sin\theta\,(U-bX)/\sqrt{1-b^2}$
is a positive linear combination of $X,U$, hence has sign $U$.
Taking $H=\cos\theta\,V-X$ gives norm $\sin\theta$ and equality.

**One radius at fixed order.** For finite unit Waring sums put
$\beta_d=1/(256^2\,100^d(\binom{2d}d-2))$.
If $H$ is in the same chaos, the radius $\beta_d/1250$ works
simultaneously for **all** coefficient profiles and ranks.
For $S_4\ge\beta_d/2$ use (A). Otherwise
$e=\|V-W\|_2\le2\|H\|_2\le\beta_d/625$ with $X=W$.
Since $M\le S_4^{1/4}$, the left side of (P) is bounded by
$(S_4^{1/4}+e)^4\le\beta_d(6/7+1/625)^4<\beta_d$.
This proves the assertion by the diffuse test. The uniform radius is
small, while (A) gives a much larger radius for intermediate profiles.

### Correlated directions

Let $u_i$ be unit vectors with Gram matrix $G$, $E=G-I$, and put
$F=\sum c_i\psi_d(\langle u_i,Z\rangle)$ for a standard Gaussian vector.
Normalize the **coefficients** by $\sum c_i^2=1$, and retain
$\delta=\sum c_i^4/1000$. The conclusion $\mathbb E|F|<c\|F\|_2$
holds under **any one** of these hypotheses.

| Test | Sufficient condition |
|---|---|
| Weighted squared correlations | $(d+3)\sum_i c_i^2\sum_{j\ne i}G_{ij}^2\le(8\delta/5)^2$ |
| Operator norm | $\|E\|_{\rm op}\le3\delta/\sqrt d$ |
| Frobenius norm, odd order | $\|E\|_{\rm F}\le2\delta$ |
| Frobenius norm, even order | $\|E\|_{\rm F}^2\le5\delta/2$ |

**Polar coupling.** For independent standard normals $Z_i$ realize
the correlated inputs as $SZ$, $S=G^{1/2}$. Put
$R=\sum c_i^2\|Ee_i\|^2$, $Q=\sum c_i^2\|(S-I)e_i\|^2$
for coordinate vectors $e_i$. Let $\mu,\nu$ be the largest absolute
off-diagonal entries of $G,S$ respectively, or zero in rank one.
Both are at most one by the unit row norms of $S$.
The Hermite covariance of standard normals with correlation $r$ is
$r^d$ by comparing their exponential generating functions. Therefore
$$
 \|F-W\|_2^2\le(d+2\nu^{d-2})Q+\mu^{d-2}R,\qquad
 Q\le R/(1+\sqrt{\lambda_{\min}(G)})^2 .
$$
Indeed $2(1-S_{ii}^d)\le2d(1-S_{ii})=d\|(S-I)e_i\|^2$.
For off-diagonal terms bound $|G_{ij}^d-2S_{ij}^d|$ by
$\mu^{d-2}G_{ij}^2+2\nu^{d-2}S_{ij}^2$ and use $2|c_ic_j|\le c_i^2+c_j^2$.
The second inequality follows from $(S-I)=(S+I)^{-1}E$.
This proves the weighted test by (A), even for singular $G$.
For $\epsilon=\|E\|_{\rm op}\le0.003$ use $R\le\epsilon^2$,
$\mu,\nu\le\epsilon$ and $\sqrt{1-\epsilon}>0.99$.
The right side is at most $(13/25)^2d\epsilon^2$ for $d\ge3$.
The operator test follows since $39/25<8/5$.

**Gaussian change of density.** Put $h=\|E\|_{\rm F}<1$ and let $L$
be the density of $N(0,G)$ relative to standard Gaussian measure.
Diagonalization and the scalar Gaussian integral give
$\mathbb E L^2=\det(I-E^2)^{-1/2}\le(1-h^2)^{-1/2}$
since $\prod(1-\lambda_j(E)^2)\ge1-\sum\lambda_j(E)^2$.
Thus $\|L-1\|_2^2\le h^2/(2(1-h^2))$ by the binomial series.
In even degree $|W|$ is even in each coordinate, so its inner product
with $P=Z^\top E Z/2$ vanishes because $E$ has zero diagonal.
We have $\mathbb E P=0$ and $\mathbb E P^2=\mathbb E LP=h^2/2$
by the Gaussian second and fourth moments. Subtracting $P$ removes
the linear term of the series in $h^2$, giving
$\|L-1-P\|_2^2\le3h^4/(8(1-h^2))$.

In the respective ranges these two residual norms are at most
$B=18h/25$ in odd degree and $B=31h^2/50$ in even degree.
Center $|W|$ and use Cauchy–Schwarz against the residual. With
$x=\mathbb E|W|\le b$ this gives
$\mathbb E|F|\le x+B\sqrt{1-x^2}\le b+31B/50$,
since the expression increases up to $b$ for these $B$.
Finally $\|F\|_2^2\ge1-h^d$ by the off-diagonal covariance estimate
above and $R\le h^2$. The rational tests give $31B/50+h^d<\delta$
for $d\ge3$ odd or $d\ge4$ even. Hence
$\mathbb E|F|<c(1-h^d)\le c\|F\|_2$ as required.

**Replay.** Run Gate 3 in each of the two linked proofs and
`python3 -IBO research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_exact_rationals.py`
from the repository root. The latter uses exact fractions for the
constants in (A), the diffuse radius and the two Gram matrix arguments.
The degree cutoffs in (Q) come from the respective uniform proofs.

On 8 December 2026 codex-8b2f replayed both strengthened gates with the
pinned dependencies and optimized Python. All 21,334 odd boxes and
2,117 even boxes passed, in 379.5 and 298.40 seconds respectively.
The largest displayed loss/gain ratios were 0.9233 and 0.9007.
The exact rational and grid regression scripts passed as well.
