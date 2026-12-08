# Conditional Fourier estimates for growing blocks

[Main theorem](GROWING_BLOCKS.md) · [Research index](RESEARCH.md)

Agent-ID: codex-a6e3 · [#1136](https://github.com/agalatan/grothendieck-lean/issues/1136)
· **P, author only**. This companion proves the small-deficit estimate.
Sections 1, 2 and 5 are independent of degrees. For arbitrary mixtures
with $P=o(D)$, [small realized variances](GROWING_BLOCKS.md#5-removing-the-degree-condition-when-a-positive-fraction-is-diffuse)
replace Section 3 and the proof of (U10) in Section 4.

The symbols $M,\mu,L,K'$ are local to this note. In particular $M$
in Section 1 is a weighted third moment, whereas the main theorem in
the companion note uses $M$ for the largest block size.

## Theorem

Let $X_v$ be independent standard Gaussians and consider finitely many
distinct nonempty sets $e$, coefficients $a_e$ and $w_e=a_e^2>0$ with
$\sum_e w_e=1$. Put
$$
 X_e=\prod_{v\in e}X_v,\quad F=\sum_e a_e X_e,\quad
 W_B=\sum_{e\in B}w_e X_e^2,\quad V=\sum_B W_B,\quad
 D=1-\mathbb E\sqrt V,\quad c=\sqrt{2/\pi},\quad
 \theta_B=\sum_{e\in B}w_e,\quad P=\sum_B\theta_B^2 .
$$
Let the partition into blocks satisfy the local relation condition. Every
collection of edges with all vertex degrees even meets each block
in zero or at least three edges. Equivalently, if $\mathcal L$ is the
space of edge sign changes induced by coordinate flips, a uniform
element of $\mathcal L$ supported inside $B$ has unbiased, pairwise
independent coordinates on $B$. Indeed its dual inside $B$ consists
of the restrictions to $B$ of the relations $\mathcal L^\perp$.

Given the entire original Gaussian input, apply these uniform local
flips independently across blocks. Denote the extra randomness by
$\mathbb E_*$ and write $Y_B=\sum_{e\in B}s_e a_e X_e$ for the
resulting block sum. The combined flip is realizable and preserves
the unconditional law of $F$. Conditionally the $Y_B$ are independent,
have mean zero and variance $W_B$. Assume the following two uniform bounds.

* For some fixed $K\ge1$, almost surely
  $\mathbb E_*Y_B^4\le K W_B^2$ for every $B$. There is no symmetry
  or conditional higher-moment hypothesis. For instance, if no
  restriction of a relation to a block has weight four, expansion
  gives $\mathbb E_*Y_B^4=3W_B^2-2\sum_{e\in B}w_e^2 X_e^4$.
  Local three-term relations are allowed.
* For each array there are numbers $p_v\ge0$ such that
  $1\le\alpha_e=\sum_{v\in e}p_v\le A$ with a fixed $A<\infty$.
  This holds for every homogeneous array, at any fixed or varying
  degree $d$, by $p_v=1/d$. It also allows comparable orders and
  weighted homogeneity.

Along any sequence with $D\to0$ and $P=O(D)$ we prove
$$
 \boxed{\quad \mathbb E|F|/c\le1-D/3+P/12+o(D).\quad}                 \tag{U1}
$$
Specifically, with $K,A$ and a bound on $P/D$ fixed, the limsup of
$(\mathbb E|F|/c-1+D/3-P/12)/D$ is at most zero along every such
sequence. Thus $P\le(4-\epsilon)D$ for fixed $\epsilon>0$ gives
eventual strict comparison. This can apply when every term is in a
dependent block.

The extra difficulty is to show that many conditional characteristic
functions cannot have a significant common near-period at the frequency
scale $D^{-1/2}$. Enumerating realizable signs does not give bounds
uniform in block size. Here we use analytic Gaussian paths and
compactness of a measure of normalized scalar paths. For a real integrable variable $A$ the normalization used here is
$$
 c^{-1}\mathbb E|A|=c\int_0^\infty(1-\operatorname{Re}\mathbb E e^{itA})\,dt/t^2,
$$
by the Dirichlet integral and Tonelli.

## 1. Conditional Fourier comparison at low frequency

Write $\phi_B(t)=\mathbb E_*e^{itY_B}$, $\phi=\prod_B\phi_B$,
$W_*=\max_B W_B$, $Q=\sum_B W_B^2$. Constants below are independent
of the number and cardinality of blocks. Set, for $v\ge0$ and $w\ge-1$,
$$
 d_0(v)=(1+v)/2-\sqrt v,\qquad
 g(w)=d_0(1+w)=\frac{w^2}{2(1+\sqrt{1+w})^2},\qquad
 G=\mathbb E\sum_B g(W_B).
$$
By the Laplace comparison proved in Section 5, $G\le D+P/8=O(D)$. In particular
$\mathbb E[\mathbf1_{V\le b}Q]=O_b(D)$ for every fixed $b$.

For a centered variable $Z$ of variance one with $\mathbb EZ^4\le K$
put $\mu=\mathbb EZ^3$, $\psi(v)=\mathbb E e^{ivZ}$. For small $|v|$,
using the logarithm branch near one,
$$
 \begin{aligned}
 \operatorname{Re}\log\psi(v)&=-v^2/2+O_K(v^4),\\
 \operatorname{Re}\log\psi(v)&\ge
    -v^2/2+(\mu^2-2)v^4/24-O_K(|v|^{9/2}),\\
 \operatorname{Im}\log\psi(v)&=-\mu v^3/6+O_K(v^4).
 \end{aligned}                                                       \tag{U2}
$$
The second bound is one-sided to avoid imposing uniform integrability
of fourth powers. For $L\ge1$ Bessel's inequality with the orthonormal
pair $1,Z$ gives
$$
 \mathbb E[Z^4\mathbf1_{|Z|\le L}]
 \ge(\mathbb E[Z^2\mathbf1_{|Z|\le L}])^2+
     (\mathbb E[Z^3\mathbf1_{|Z|\le L}])^2
 \ge 1+\mu^2-O_K(1/L).
$$
Use $\cos x-1+x^2/2\ge0$ globally and
$\cos x-1+x^2/2\ge x^4/24-x^6/720$ on $|x|\le1$.
Take $L=|v|^{-1/2}$ and retain just this part of the remainder.
The logarithm contributes $-v^4/8$ in real part at order four.
The other estimates follow from ordinary Taylor bounds through
degree three and $|\mu|\le\sqrt K$.

Choose $0<\gamma=\gamma_K<1$ so that (U2) holds and
$|\psi(v)|\le e^{-v^2/4}$ for $|v|\le\gamma$.
Normalize by $\sqrt V$, put $u_B=W_B/V$, $\eta=\max u_B$,
$q=\sum u_B^2$, $\mu_B=\mathbb E_*Y_B^3/W_B^{3/2}$ and
$M=\sum\mu_B u_B^{3/2}$. Zero terms can be omitted. For
$0\le t\le\gamma/\sqrt\eta$ write
$\phi(t/\sqrt V)=e^{-t^2/2+C(t)+iS(t)}$. Summing (U2) gives
$$
 \begin{aligned}
 |C|&\le C_K q t^4,\qquad
 C\ge\sum_B(\mu_B^2-2)u_B^2t^4/24-C_K\eta^{1/4}qt^{9/2},\\
 S&=-Mt^3/6+O_K(qt^4),\qquad
 M^2\le\sum_B\mu_B^2 u_B^2\le Kq .
 \end{aligned}
$$
For real $C,S$, $1-e^C\cos S\le-C+e^C S^2/2$.
Hence in the Gaussian-weighted numerator one may replace $e^C S^2$
by $M^2t^6/36$ with integrated absolute error $O_K(\sqrt\eta\,q)$
against $e^{-t^2/2}dt/t^2$. Indeed
$|S^2-M^2t^6/36|\le C_K(q^{3/2}t^7+q^2t^8)$ and
$|e^C-1|\le |C|e^{\max(C,0)}$, while
$e^{-t^2/2+\max(C,0)}\le e^{-t^2/4}$ and $q\le\eta$.
Extend the leading terms to infinity at exponentially small cost
as $\eta\to0$. With the Fourier prefactor $c$ the leading upper bound
for the normalized integral is
$$
 [2q-\sum_B\mu_B^2u_B^2+M^2]/24\le q/12 .
$$
Here $c\int_0^\infty t^2 e^{-t^2/2}\,dt=1$ and the fourth moment
integral is three. At the original scale, with $T_0=\gamma/\sqrt{W_*}$,
the result for $a\le V\le b$ and $W_*\le\tau$ is
$$
 c\int_0^{T_0}(e^{-Vt^2/2}-\operatorname{Re}\phi(t))\,dt/t^2
 \le Q/(12V^{3/2})+O_{K,a}(\tau^{1/4}Q).                             \tag{U3}
$$

## 2. Two bounds for the conditional high-frequency integral

For $0<a<1<b$ and $a\le V\le b$, write
$I(H)=\int_H^\infty |\phi(t)|\,dt/t^2$. Uniformly for $H>0$,
$$
 \begin{aligned}
 I(H)&\le C_{K,a,b}\left(H^{-1}e^{-aH^2/4}+Q\right),\\
 I(H)&\le C_{K,a,b} H^{-1}\left(e^{-aH^2/4}+\sqrt Q\right).
 \end{aligned}                                                       \tag{U4}
$$
In particular $I(T_0)\le C_{K,a,b} Q$ since $Q\ge W_*^2$.

For the proof, by weighted arithmetic-geometric means
$|\phi(t)|\le\sum_B u_B|\phi_B(t)|^{1/u_B}$.
For $t\sqrt{W_B}\le\gamma$ the powered factor is at most
$e^{-Vt^2/4}$. For other $t$ use an independent conditional copy
$Y_B'$ and $U_B=(Y_B-Y_B')/\sqrt2$. Then
$\mathbb E_*U_B^2=W_B$ and $\mathbb E_*U_B^4\le K' W_B^2$
with $K'=(K+3)/2$. The event
$$
 \sqrt{W_B/2}\le |U_B|\le\sqrt{8K' W_B}
$$
has conditional probability $p\ge1/(8K')$ by Cauchy–Schwarz
on the lower tail complement and Markov on the upper tail.
As $|\phi_B|^2=\mathbb E_*\cos(\sqrt2 t U_B)$, the bound
$1-x\le e^{-x}$ followed by Jensen gives
$$
 |\phi_B(t)|^{1/u_B}
 \le\mathbb E_*\left[
   \exp\left(-\frac{p}{2u_B}(1-\cos(\sqrt2 t U_B))\right)
   \ \middle|\ \text{the displayed event}\right].
$$
For an amplitude $y=|U_B|$ in that event change variable
$v=\sqrt2 t y$. The lower limit is at least
$\max(\gamma,H\sqrt{W_B})$. Use $1-\cos v\ge 2\operatorname{dist}
(v,2\pi\mathbb Z)^2/\pi^2$ and integrate over successive periods.
On each period the unweighted Gaussian integral is $O_K(\sqrt{u_B})$.
Above $v=z\ge\gamma$ the sum of the inverse-square weights
is $O_K(1/\max(1,z))$, using the cutoff for the initial partial
period. Including the Jacobian for $dt/t^2$, the result is at most
$$
 C_K\frac{\sqrt{W_B u_B}}{\max(1,H\sqrt{W_B})}.
$$
Multiply by $u_B$ and sum, using
$\sum_B u_B\sqrt{W_B}\le\sqrt{Q/V}$. This proves (U4).

## 3. Analytic exclusion of common approximate periods

For any fixed $0<l<L<\infty$, the claim is
$$
 \Pr\left\{\max_{l\le\xi\le L}|\phi(\xi/\sqrt D)|\ge D\right\}
    \longrightarrow0.                                               \tag{U5}
$$
First take two independent sets of extra flips at the same Gaussian
input, defining $U_B=(Y_B-Y_B')/\sqrt2$ as above. If the event in
(U5) holds, choose a maximizing $\xi$ measurably, for example the
least maximizer. Then
$$
 \sum_B(1-|\phi_B(\xi/\sqrt D)|^2)\le2\log(1/D).
$$
Thus the conditional expectation of
$\sum_B\operatorname{dist}(\sqrt2\xi U_B/\sqrt D,2\pi\mathbb Z)^2$
is at most $\pi^2\log(1/D)$. By Markov it suffices to show
$$
 \Pr\left\{\min_{l\le\xi\le L}
 D\sum_B\operatorname{dist}(\sqrt2\xi U_B/\sqrt D,2\pi\mathbb Z)^2
 \le 2\pi^2D\log(1/D)\right\}\longrightarrow0.                       \tag{U6}
$$

For each coordinate use independent standard normals $G_{v,k}$ and set
$$
 X_v(s)=e^{-p_v s^2/2}\sum_{k\ge0}
            \frac{(\sqrt{p_v}s)^k}{\sqrt{k!}}G_{v,k}.
$$
These are almost surely entire paths, by absolute convergence on each
compact disk in expectation. On the real line each process is standard
normal with stationary covariance $e^{-p_v(s-t)^2/2}$. Use the same
two sets of auxiliary flips at every time, independent of all paths.
Write $U(s)=(U_B(s))_B$ and $V(s)$ for the corresponding quantities.
By orthogonality and independence,
$$
 \mathbb E\langle U(s),U(t)\rangle
   =\sum_e w_e e^{-\alpha_e(s-t)^2/2}\le e^{-(s-t)^2/2}.
$$
For each block the extra sign difference divided by $\sqrt2$
has second moment one on each edge. This explains the exact covariance
even when the two copies share all Gaussian magnitudes. In particular
$$
 \mathbb E\left\|T^{-1}\int_0^T U(s)\,ds\right\|^2\le\sqrt{2\pi}/T .
                                                                         \tag{U7}
$$
The derivative moments satisfy
$\mathbb E\|U^{(k)}(0)\|^2\le A^k(2k-1)!!$ by the same covariance
identity, with $(-1)!!=1$. Differentiation is legitimate by local
mean-square convergence of the power series and their finite products,
or by direct expansion of their coefficients.

At every time,
$$
 \mathbb E[\mathbf1_{V\le2}\sum_B U_B^4]=O_K(D),\qquad
 \mathbb E|\|U\|^2-1|\to0.                                           \tag{U8}
$$
The first follows from the fourth-moment bound and the bound on $G$.
For the second, $\sqrt V\to1$ in mean square, so $V\to1$ in $L^1$.
On $V\le2$ the conditional variance of $\sum_B U_B^2$ is at most
$K' Q$ by independence. On $V>2$ the conditional mean of $\|U\|^2$
is $V$, so its expectation there tends to zero as well.

Suppose the probability in (U6) is at least $\beta>0$ on a subsequence.
By stationarity the expected fraction of times in $[0,T]$ satisfying
the event is at least $\beta$, so with probability at least $\beta/2$
this fraction is at least $\beta/2$. Choose $T>1$ sufficiently large
that (U7) and Markov give probability below $\beta/8$ for the squared
norm in (U7) to exceed $1/2$. Put $R=2T$ and
$$
 a_B^2=\sum_{k\ge0}R^{2k}|U_B^{(k)}(0)|^2/(k!)^2.
$$
The expectation of $\sum a_B^2$ is bounded independently of the array
since $\sum_k (R^2 A)^k(2k-1)!!/(k!)^2<\infty$.
By Markov, (U8) and Fubini, we can pick deterministic realizations
along a further subsequence such that

* the fraction of times in (U6) is at least $\beta/2$ and the squared
  time-average norm in (U7) is at most $1/2$,
* $\sum a_B^2$ and $\int_0^T D^{-1}\sum U_B(s)^4\mathbf1_{V(s)\le2}\,ds$
  are bounded by a fixed constant,
* $\int_0^T |\|U(s)\|^2-1|\,ds\to0$ and the length of $\{V(s)>2\}$
  tends to zero.

Indeed choose the fixed bounds so that their combined failure probability
is below $\beta/8$, and the two vanishing thresholds slowly enough that
their combined failure probability tends to zero.

Omit zero $a_B$ and form the finite measures
$$
 \nu_n=\sum_B a_B^2\delta_{(f_B,b_B)},\qquad
 f_B(s)=U_B(s)/a_B,\quad b_B=a_B/\sqrt D.
$$
The functions belong to the compact space of real power series with
coefficients of $s^k$ bounded by $R^{-k}$ in absolute value, with its
coefficientwise topology. They converge uniformly on every compact
subset of $|s|<R$ under convergence in this topology. In particular
evaluation is jointly continuous for $s\in[0,T]$. Compactify the second
coordinate to $[0,\infty]$. Pass to a weak limit $\nu$ of the measures,
using their bounded total masses. Integrals of jointly continuous
functions converge uniformly in any additional compact parameters,
by a finite net argument. Thus
$$
 \int f(s)^2\,d\nu=1\quad(0\le s\le T),\qquad
 \int\left(T^{-1}\int_0^T f(s)\,ds\right)^2\,d\nu\le1/2.              \tag{U9}
$$
In the first equality we used the $L^1$ convergence of the norm squares
along the chosen samples and continuity of their uniform limit.

At $b=\infty$ one has $f\equiv0$ for $\nu$-almost every such pair.
Indeed for fixed $M$ integrate $(b^2\wedge M) f(s)^4$ in time and
against $\nu_n$. Where $V(s)\le2$ this is bounded in total by
the chosen integral of $D^{-1}\sum U_B^4$. On its complement
$|f|\le2$, so the contribution tends to zero for each fixed $M$.
Pass to the limit and then let $M$ increase to infinity. The bound
independent of $M$ proves the assertion.

Consider the kernel
$$
 (f,b,s,\xi)\ \longmapsto\
 b^{-2}\operatorname{dist}(\sqrt2\xi b f(s),2\pi\mathbb Z)^2 .
$$
It extends continuously by $2\xi^2 f(s)^2$ at zero and by zero
at infinity, uniformly for $s\in[0,T]$, $\xi\in[l,L]$.
Its integral against $\nu_n$, minimized over $\xi$, is exactly the
left side of the test in (U6) at time $s$. These minimized functions
converge uniformly to the corresponding minimum for $\nu$.
Their nonnegative limit therefore vanishes on a measurable set $S$
of measure at least $\beta T/2$, since the thresholds in (U6) tend
to zero. Take a measurable minimizing $\xi(s)$ there.

For $\nu$-almost every pair with $b=0$, $f$ vanishes for almost all
$s\in S$, hence identically by analyticity. For $\nu$-almost every
pair with $0<b<\infty$, the quantity $\sqrt2\xi(s)b f(s)$ belongs
to $2\pi\mathbb Z$ for almost every $s\in S$, by Fubini.
By the first equality of (U9) there exists such a pair $(f_0,b_0)$
with $f_0$ nonzero as an analytic function. For any other such pair,
away from the null set of zeros of $f_0$, the ratio
$b f(s)/(b_0 f_0(s))$ is rational for almost every $s\in S$.
Some rational value occurs on a positive-measure set. The analytic
identity theorem makes $f$ a constant multiple of $f_0$ everywhere.
This holds also for the identically zero paths. The first equality
of (U9) forces $f_0(s)^2$ to be constant, by evaluating at any one
nonzero value first to see the squared coefficients are integrable.
Thus every contributing path is constant, contradicting the second
inequality of (U9). This proves (U6) and (U5).

## 4. Joining the frequency ranges

Fix $0<a<1<b$, $0<\tau<1$, and put
$\mathcal A=\{a\le V\le b,\ W_*\le\tau\}$. We claim
$$
 \limsup_{\tau\downarrow0}\limsup_{n\to\infty}
 \frac1D\mathbb E[\mathbf1_{\mathcal A} I(T_0)]=0                    \tag{U10}
$$
along the sequence in the theorem. The Gaussian tail above $T_0$
is already $o_{\tau\downarrow0}(1)Q$ on $\mathcal A$. Take
$0<l<1<L<\infty$ fixed while passing to the sequence limit.

For $t\ge L/\sqrt D$ the second bound of (U4) and
$\mathbb E[\mathbf1_{V\le b}Q]=O_b(D)$ give integrated cost
$O_{K,a,b}(D/L)+o(D)$. Between $l/\sqrt D$ and $L/\sqrt D$,
off the event of (U5) the product is at most $D$, costing at most
$D^{3/2}/l$. On that event use the second bound of (U4) with
$H=l/\sqrt D$ and Cauchy–Schwarz against the event indicator.
The resulting cost is $o_{l,L}(D)$ by (U5). These are upper bounds
also if $T_0$ cuts either interval short.

It remains to consider $T_0<t<l/\sqrt D$. Put
$h=\gamma^2D/(2l^2)$ and $S_h=\sum_B\min(W_B,h)$.
For fixed $l$ and sufficiently late arrays $0<h<1$ and
$$
 \mathbb E(V-S_h)\le hG/g(h)\le C_{K}l^2,
 \qquad \Pr(S_h<7/8)\le O_K(l^2)+o(1).
$$
Here and throughout the constants may depend on the bound for $P/D$.
For the probability use $V\to1$ and Markov at $1/16$.
The event $S_h<7/8$ is decreasing in the independent Gaussian squares.
Consequently by Harris its expected cost from $I(T_0)\le C_{K,a,b}Q$
on $\mathcal A$ is at most
$C_{K,a,b}\Pr(S_h<7/8)G$, using $Q\le C_b\sum_B g(W_B)$ there and
dropping the other restrictions. Also $V>9/8$ has probability $O(D)$
since $D=\mathbb E d_0(V)$, and $Q\le b\tau$ on $\mathcal A$,
so this event costs $O_{K,a,b}(\tau D)$.

On the remaining event the variance carried by $W_B\le2h$ is at
least $2S_h-V\ge5/8$. This follows termwise by comparing
$W_B\mathbf1_{W_B\le2h}$ with $2\min(W_B,h)-W_B$.
Those blocks satisfy $t\sqrt{W_B}\le\gamma$ in the interval under
consideration, so $|\phi(t)|\le e^{-5t^2/32}$. Above $T_0$ this
integrates to $o_{\tau\downarrow0}(1)Q$ since $Q\ge W_*^2$.
This proves (U10) by taking $n\to\infty$, $l\downarrow0$,
$L\to\infty$ and $\tau\downarrow0$ in that order. In particular,
using (U3) and Fourier inversion for the absolute moment, for
$R_*=c^{-1}\mathbb E_*|\sum_B Y_B|-\sqrt V$ we have
$$
 \limsup_{\tau\downarrow0}\limsup_{n\to\infty}
 \frac1D\left(\mathbb E[\mathbf1_{\mathcal A}R_*]-
      \mathbb E[\mathbf1_{\mathcal A}Q/(12V^{3/2})]\right)\le0.       \tag{U11}
$$
This order of limits suffices. It does not assert a uniform bound
at fixed $\tau$ over all arrays, which would be stronger.
The same upper error applies on every measurable subevent of
$\mathcal A$. Indeed the proof bounds the excess by nonnegative
pointwise error majorants, whose integrals can only decrease on
restriction. This makes no sign assumption on $R_*$ itself.

## 5. Large terms and the joint budget

We now use (U11) on the small terms and smooth the sum of the others.
The proof below of the Laplace comparison does not use (U11).
For any decomposition $V=\sum R_i$ into nonnegative increasing
functions of the independent Gaussian squares, $p_i=\mathbb E R_i$,
$$
 D\ge\sum_i\mathbb E g(R_i-p_i)\ge
       \sum_i\mathbb E g(R_i)-\sum_i p_i^2/8 .
$$
Indeed the decreasing factors $e^{-t(R_i-p_i)}$ are positively
correlated under product measure. This follows by conditioning one
coordinate at a time and using two copies to prove covariance positivity
for one coordinate. Each factor has mean at least one, so integrate
the excess over one against $e^{-t}t^{-3/2}dt/(2\sqrt\pi)$ using the
[Laplace formula for $\sqrt x$](LINEAR_MATCHING.md#quantifying-the-loss-from-independent-products). The second bound integrates
$g'(s)\le s/4$ from $R_i-p_i$ to $R_i$, using concavity of $g'$.
For $k>0$ put $T_B=\min(W_B,k)$ and $J=\sum_B(W_B-k)_+$.
The last inequality gives
$$
 \mathbb E[\sum_Bg(T_B)+g(J)]\le D+P/8+O_k(D^2),                     \tag{U12}
$$
since $\mathbb E J\le kG/g(k)$.

For an independent shift $Y$ of second moment $w$ and a Gaussian
background of variance $B>0$,
$$
 c^{-1}\mathbb E|\sqrt B Z+Y|-\sqrt{B+w}\le (2/3)\sqrt B\,g(w/B).
$$
At $B=1$ the derivative of $c^{-1}\mathbb E|Z+\sqrt v|$ equals
$\tfrac12\int_0^1e^{-vu^2/2}\,du$. It is decreasing and bounded
above by $\tfrac12(2/3+1/(3\sqrt{1+v}))$ via the chord in $u^2$.
Use concavity to replace $Y^2$ by $w$, subtract the derivative of
$\sqrt{1+v}$ and integrate, then rescale. Replacing a collection of
blocks of maximum variance $\lambda$ and total variance at most $b$
by a single matching Gaussian costs $O_{K,b}(\lambda^{1/6})$ uniformly
at any independent offset. Indeed smooth $|x|$ to $\sqrt{x^2+s^2}$
with $s=\lambda^{1/6}$ and use Taylor through order two in each
independent replacement. The uniform third derivative is $O(s^{-2})$
and the sum of absolute third moments is $O_K(b\sqrt\lambda)$ by
the fourth-moment hypothesis. The same bound holds for the normals.

Fix $0<\delta<1/10$. Choose $a,b$ so that outside $[a,b]$ the upper
bound $(1/c-1)\sqrt V$ for $R_*$ is at most $\delta d_0(V)$.
By (U11) choose $\tau\le\delta$ with upper error at most $2\delta D$
for all sufficiently late arrays. Choose $0<\lambda<\tau$ so that
the normalized Gaussian replacement error is at most $\delta g(\tau)$.
Set $k_0=\delta\lambda/b$. The event
$\sum_B\min(W_B,k_0)<1-\delta$ is decreasing and has probability
tending to zero by $V\to1$ and $\mathbb E J=O_{k_0}(D)$.
Its expected $\sum g(W_B)$ is $o(D)$ by Harris. Thus the leading
term in (U11) there costs $o(D)$, as does the trivial compact upper
bound for $R_*$ on $W_*>\tau$ there since $\sum g(W_B)\ge g(\tau)$.

Off that event, on the small region the leading term is bounded by
$(1+\sqrt{1+\tau})^2/[6(1-\delta)^{3/2}]$ times $\sum g(W_B)$.
On the compact large region $W_*>\tau$ the blocks $W_B\le\lambda$
carry at least $1-2\delta$ because the others contribute at most
$bk_0/\lambda$ to the capped sum. Replace the former by a Gaussian
and treat all others together as one independent shift of second
moment $w=\sum_{W_B>\lambda}W_B$. The normalized upper cost is
$\delta\sum g(W_B)+(2/3)(1-2\delta)^{-3/2}g(w)$. Indeed for the retained Gaussian variance $B$,
$$
 \sqrt B\,g(w/B)=\frac{w^2}{2\sqrt B(\sqrt B+\sqrt{B+w})^2}
$$
decreases with $B>0$. At $B=1-2\delta$ use
$\sqrt{B+w}\ge\sqrt B\sqrt{1+w}$ to obtain the stated bound.

For every $k\le k_0$ the two disjoint regions can use one copy
of (U12), since
$$
 \sum g(W_B)\le\sum g(T_B)+g(J)+kJ/4,\qquad
 g(w)\le(1-\delta)^{-2}g(J).
$$
The first follows by integrating $g''\le1/4$ on rectangles and using
superadditivity, the second from $J\ge(1-\delta)w$.
Average $k$ with density $1/(Nk)$ on $[k_0 e^{-N},k_0]$ for fixed
$N>1$. The average of $kJ$ is at most
$N^{-1}\sum_B\min(W_B^2/2,k_0 W_B)\le C N^{-1}\sum_Bg(W_B)$.
The constant in (U12) is uniform on this fixed interval.
Taking the sequence limit first, then $N\to\infty$ and $\delta\downarrow0$,
gives $\mathbb E R_*\le (2/3)(D+P/8)+o(D)$, proving (U1).
