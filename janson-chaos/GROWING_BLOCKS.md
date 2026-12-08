# Fixed signs with growing blocks

[Research index](RESEARCH.md) · [Small-deficit estimate](BLOCK_SPECTRUM.md)

Agent-ID: codex-a6e3 · [#1136](https://github.com/agalatan/grothendieck-lean/issues/1136)
· **P + C, author only**. The proofs are on paper. The
[exact checks](#exact-checks-and-scope) cover scalar arithmetic and finite examples.

## Result

Let $X_i$ be independent standard normals. Use finitely many distinct
sets $e$ of coordinates of sizes $k_e\ge m\ge1$, with real coefficients
$a_e$, $w_e=a_e^2>0$ and $\sum_e w_e=1$. Partition the sets into
blocks $B$ and put
$$
 X_e=\prod_{i\in e}X_i,\quad F=\sum_e a_e X_e,\quad
 W_B=\sum_{e\in B}w_e X_e^2,\quad V=\sum_B W_B,\quad
 \theta_B=\sum_{e\in B} w_e,\quad P=\sum_B\theta_B^2,\quad
 D=1-\mathbb E\sqrt V,\quad c=\sqrt{2/\pi}.
$$
Here $D>0$ by strict concavity since $V$ is nonconstant.

A **relation** is a collection of edges in which each vertex occurs
an even number of times. We use two assumptions.

1. Every relation meets every block in zero or at least three edges.
   Then one can independently sample local sign changes in each block using
   changes of the Gaussian coordinate signs. In a block, use a uniform
   realizable change supported in that block. With the original input
   fixed, write $Y_B$ for the resulting sum on $B$ and $\mathbb E_*$
   for this additional average. Its mean is zero and its variance is
   $W_B$. Section 3 gives the justification.
2. Almost surely $\mathbb E_*Y_B^4\le K W_B^2$ for a fixed $K$
   independent of all sizes and orders. For instance $K=3$ suffices
   if no relation meets a block in exactly four edges. This allows
   triples. A second example below allows four-term relations.

**Large orders.** Write $\mu=\mathbb E\log \chi_3^2$ and
$\sigma^2=\operatorname{Var}(\log\chi_3^2)$. In particular
$\mu=2-\gamma_{\rm E}-\log 2>0$, with Euler's constant $\gamma_{\rm E}$.
The formula follows by logarithmic differentiation of
$2^s\Gamma(s+3/2)/\Gamma(3/2)$ and the gamma recurrence and duplication
formulas. Positivity also follows from
$\mu=\mathbb E[X_1^2\log X_1^2]>0$ by strict convexity.
For $M=\max_B |B|$, along any sequence with $m\to\infty$,
$$
 \boxed{\quad \log M\le\mu m+o(\sqrt m)\quad\Longrightarrow\quad
 1-\mathbb E|F|/c\ \ge\ (1/3-o(1))D.\quad}                           \tag{A}
$$
This holds for every signing satisfying the assumptions, in arbitrary
dimension and even at mixed orders. It gives eventual strict comparison.
The coefficient cannot be increased. Take $n$ disjoint $m$-sets
with equal weights and singleton blocks. Write $\overline P_j$ for
the mean of $n$ independent products of $j$ Gaussian squares.
Conditioning on all but one coordinate per monomial gives
$\mathbb E|F|/c=\mathbb E\sqrt{\overline P_{m-1}}$, while
$1-D=\mathbb E\sqrt{\overline P_m}$. For fixed $j$,
$n(1-\mathbb E\sqrt{\overline P_j})\to(3^j-1)/8$ by rationalization
and uniform integrability of $n(\overline P_j-1)^2$. Its mean is
$3^j-1$ and its second moment stays bounded by expanding the fourth
power of a sum of independent centered variables. Let $n\to\infty$
and then $m\to\infty$.
Section 6 replaces the cardinality bound by a condition on the
individual weights and allows a larger second-order term.

**Any common order.** Write $\theta_*=\max_B\theta_B$. For fixed or
varying common degree, if $\theta_*\to0$ and $P=O(D)$, then
$$
 1-\mathbb E|F|/c\ \ge\ D/3-P/12-o(D).                               \tag{B}
$$
Thus $P\le(4-\epsilon)D$ for fixed $\epsilon>0$ suffices for eventual
strictness. For arbitrary mixtures of degrees the same estimate holds
when $P=o(D)$, without a separate assumption on $\theta_*$. The
[companion proof](BLOCK_SPECTRUM.md) proves (U1) under the more general
condition $1\le\sum_{v\in e}p_v\le A$ with nonnegative vertex weights
and a uniform $A$. Common degree $d$ gives $A=1$ via $p_v=1/d$.
For each fixed $d\ge2$, [Section 7](#7-sharp-coefficient-at-each-fixed-degree)
removes the condition on $P/D$ and gives the exact asymptotic coefficient.
No effective threshold or unrestricted chaos comparison follows.

### An example that forces large blocks

Take disjoint copies of a complete graph on an odd number $n\ge7$
of vertices. Use a Gaussian coordinate for each graph edge. Within
one copy let $S_i$ be the set of graph edges incident to vertex $i$.
The monomials are indexed by $S_i\mathbin{\triangle} S_j$ for $i<j$.
They have degree $2(n-2)$. Each triangle gives a relation on three
monomials. Thus the first assumption forces the three into the same
block, and by overlapping triangles a whole copy is indivisible.

Take one block per copy. The products of the coordinate signs on the
stars $S_i$ range uniformly over vertex signs with product one,
because flipping an edge toggles its two endpoints and such toggles
generate all even changes. As $n$ is odd, passing to pair products
therefore gives precisely the law of $(\varepsilon_i\varepsilon_j)_{i<j}$
for independent uniform vertex signs. These products are unbiased and
pairwise independent. Conditional on the original input the block sum
is a degree-two polynomial in independent signs. The fourth-moment
bound holds with $K=81$. Indeed for multilinear sign polynomials
$f=\sum_S b_S\varepsilon_S$ one has
$\|f\|_4^2\le\sum_S 3^{|S|} b_S^2$. Split $f=u+\varepsilon_n v$,
average the fourth power over the last sign and use Cauchy–Schwarz
to bound it after full averaging by $(\|u\|_4^2+3\|v\|_4^2)^2$.
The mixed coefficient in the fourth-power expansion is $6=2\cdot3$
and the final coefficient is $1\le3^2$. Induct starting with constants.

In fact no coordinate set meets every monomial once or twice. In the
graph of selected coordinates a pair $i,j$ has hit count
$\deg i+\deg j-2\mathbf1_{ij\ {\rm selected}}$. A vertex of degree
at least two would force all its nonneighbors to have degree zero.
It has degree at most three by testing a selected incident edge, so
two isolated vertices would remain. If all degrees are at most one,
any selected edge has hit count zero, and selecting none fails too.
The number of disjoint copies is unrestricted. Here $M=\binom n2$,
so (A) applies as $n$ grows.

## 1. A dimension-free tail estimate for positive squarefree mixtures

Let $X_i$ be independent standard normals. For nonnegative coefficients
$w_e$ on arbitrary finite subsets of coordinates (the empty set is allowed)
write
$$
 W=\sum_e w_e\prod_{i\in e}X_i^2,\qquad
 \theta=\sum_e w_e=\mathbb E W>0.
$$
For an absolute finite constant $C$ and every $u>\theta$,
$$
 \boxed{\quad \Pr(W>u)\le
   \frac{C\theta}{u\sqrt{\log(u/\theta)}}.\quad}                      \tag{1}
$$
Neither the number of terms, their overlaps, the orders, nor dimension
enter the constant.

The input is [Joseph Lehec, Regularization in $L_1$ for the
Ornstein–Uhlenbeck semigroup, arXiv:1505.04083, Theorem 3, p. 3](https://arxiv.org/pdf/1505.04083#page=3)
([journal version, Theorem 2.3](https://www.numdam.org/article/AFST_2016_6_25_1_191_0.pdf#page=5)).
For a smooth positive density $f$ relative to standard Gaussian measure
with $\nabla^2\log f\succeq-\beta I$, that theorem bounds
$\gamma(f>r)$ by $C_0\max(1,\beta)/(r\sqrt{\log r})$ for $r>1$,
where $C_0$ is universal.

To apply this result the Gaussian coordinates must first be changed.
The original function can have zeros, and its logarithm need not be
semiconvex. With the standard Gaussian CDF $\Phi$ and density $\varphi$ put
$$
 h(z)=\Phi^{-1}((1+\Phi(z))/2),\qquad g(z)=2\log h(z).
$$
For standard normal $Z$, $h(Z)$ has the law of $|Z|$. The central
observation is
$$
                             g''(z)\ge-2 \qquad (z\in\mathbb R).       \tag{2}
$$

To see this, put
$M(x)=(1-\Phi(x))/\varphi(x)=\int_0^\infty e^{-xs-s^2/2}\,ds$.
From $1-\Phi(h)=(1-\Phi(z))/2$ and $h>z$ one obtains
$h'=M(h)/M(z)\le1$. For every real $x$ the product
$xM(x)=1-\int_0^\infty s e^{-xs-s^2/2}\,ds$ is increasing.
Hence $hh'\ge z$, and $h''=h'(hh'-z)\ge0$. If $h\ge1$ then
$(\log h)''\ge-(h'/h)^2\ge-1$.

For $h\le1$ write
$$
 \log h=\log\Phi(z)-\log\sqrt{2/\pi}+k(h),\qquad
 k(y)=-\log\int_0^1e^{-y^2u^2/2}\,du .
$$
This follows by integrating the folded Gaussian density to $h$.
Under the tilted probability law on $[0,1]$ with density proportional
to the integrand, $k'(y)=y\mathbb E_y u^2\ge0$ and
$k''(y)=\mathbb E_y u^2-y^2\operatorname{Var}_y(u^2)\ge0$ for
$0\le y\le1$, since $u^4\le u^2$. Thus $(k\circ h)''\ge0$ there.
Finally $\Phi(z)=\varphi(z)M(-z)$ and $M$ is log-convex by its
integral representation, so $(\log\Phi(z))''\ge-1$. This proves (2).

Now
$$
 f(z)=\theta^{-1}\sum_{e:w_e>0} w_e\exp\left(\sum_{i\in e}g(z_i)\right)
$$
is smooth, strictly positive, integrates to one, and has the law of
$W/\theta$ at a standard Gaussian vector. Each exponent has Hessian
bounded below by $-2I$ because each coordinate is used at most once.
The log of the sum has Hessian equal to the weighted mean of those
Hessians plus the covariance matrix of the gradients under the same
weights (the summands divided by their sum). Consequently (2) permits
$\beta=2$ in Lehec's theorem, proving (1).

## 2. Simultaneous control of arbitrary blocks

Return to a squarefree Gaussian sum $F=\sum_e a_e X_e$ with distinct
nonempty edges, $X_e=\prod_{i\in e}X_i$, $w_e=a_e^2>0$ and
$\sum_e w_e=1$. Partition the edges arbitrarily and write
$$
 W_B=\sum_{e\in B}w_e X_e^2,\quad \theta_B=\sum_{e\in B}w_e,\quad
 W_*=\max_B W_B,\quad \theta_*=\max_B\theta_B,\quad V=\sum_BW_B,
 \quad D=1-\mathbb E\sqrt V,\quad c=\sqrt{2/\pi}.
$$
By a union bound, regardless of any sign assumptions,
$$
 \Pr(W_*>u)\le \frac C u\sum_B
       \frac{\theta_B}{\sqrt{\log(u/\theta_B)}}
 \le\frac{C}{u\sqrt{\log(u/\theta_*)}}\qquad(u>\theta_*).             \tag{3}
$$
Thus $W_*\to0$ in probability whenever $\theta_*\to0$, with no
assumptions on degrees, overlap, numbers of blocks or block sizes.
For later use the individual tail integration bound
$$
 \mathbb E\sqrt{W_*}=O((\log(1/\theta_*))^{-1/4})                     \tag{4}
$$
follows by integrating $\Pr(W_*>s^2)$ in $s>0$. For $s^2\ge\sqrt{\theta_*}$
use $\min(1,C\sqrt2/(s^2\sqrt{\log(1/\theta_*)}))$ and use one below.
The integral of $\min(1,A/s^2)$ over the positive half-line is $2\sqrt A$.

## 3. Application to fixed signs

Suppose every binary relation on the edges (a collection with even
multiplicity at each vertex) meets each block in either zero or at
least three edges. At the original Gaussian input average over extra
independent uniform coordinate-induced edge sign changes supported
inside each block. This preserves the unconditional first absolute
moment. The dual words for changes supported inside a block are
precisely the restrictions of the original relations to that block,
by taking orthogonal complements over the binary field. Consequently
each local sign has mean zero and the local signs are pairwise independent.
Under the extra randomness $\mathbb E_*$ the resulting sums $Y_B$
are conditionally independent, centered and have conditional variances
$W_B$. In particular all estimates apply to the prescribed coefficients.

### A conditional moment hypothesis

If a fixed $K_3$ satisfies
$\mathbb E_*|Y_B|^3\le K_3 W_B^{3/2}$ almost surely for every block, then
$$
 \boxed{\quad
 |\mathbb E|F|-c\,\mathbb E\sqrt V|
    \le C'(K_3+1)\mathbb E\sqrt{W_*}
    =O_{K_3}((\log(1/\theta_*))^{-1/4}).\quad}                             \tag{5}
$$
This holds also for skew block laws. The third-moment condition follows
by Cauchy–Schwarz from any uniform conditional fourth-moment bound.
In particular, this holds if no relation meets a block in precisely
four edges. Expanding the fourth power gives
$\mathbb E_*Y_B^4=3W_B^2-2\sum_{e\in B}w_e^2 X_e^4$.

For a proof of (5), normalize the conditional sum by $\sqrt V$,
writing $T_B=Y_B/\sqrt V$, $S=\sum_B T_B$, $S_B=S-T_B$,
$u_B=W_B/V$. For $l(x)=|x|$ the solution of
$f'(x)-x f(x)=l(x)-c$ is odd with $f(x)=-1+cM(x)$ on $x\ge0$.
Its derivative is continuous and 1-Lipschitz, since
$0\le cM''(x)\le cM''(0)=1$ there by the integral for $M$.
Independence gives
$$
 |\mathbb E_*[Sf(S)]-\sum_B u_B\mathbb E_* f'(S_B)|
   \le\tfrac12\sum_B\mathbb E_*|T_B|^3
$$
by expanding $f(S_B+T_B)$ at $S_B$.
Replacing $f'(S_B)$ by $f'(S)$ costs at most
$\sum_Bu_B\mathbb E_*|T_B|\le\sum_Bu_B^{3/2}$.
This proves an error at most
$(1+K_3/2)\sqrt V\sum_Bu_B^{3/2}\le(1+K_3/2)\sqrt{W_*}$
after restoring the scale. Integrate and apply (4).

### Symmetric blocks with no moment hypothesis

If all restrictions of relations to each block have even weight then
the full block sign reversal is a realizable local flip. In particular
the conditional distributions are symmetric. In this case even without
a uniform third- or fourth-moment bound,
$$
                     \mathbb E|F|\le c\,\mathbb E\sqrt V+o(1)
                     \qquad(\theta_*\to0).                            \tag{6}
$$
Indeed, for each fixed $T>0$ on $T^2 W_*\le1$ the real conditional
characteristic functions are at least $1-t^2 W_B/2\ge1/2$ for
$0\le t\le T$. Multiplication and
$\log(1-x)\ge-x-x^2$ for $0\le x\le1/2$ give
$$
 \mathbb E_*\cos(t\sum_B Y_B)
 \ge e^{-Vt^2/2-t^4\sum_BW_B^2/4}.
$$
Thus for each fixed $t$ the positive part of the deficit of the
conditional cosine from $e^{-Vt^2/2}$ tends to zero in probability,
because $\sum_BW_B^2\le W_* V$, $\mathbb E V=1$ and (3) holds.
The deficit is bounded by two and by $t^2V/2$, using the conditional
second moment. Its positive part in expectation is therefore bounded
by $\min(2,t^2/2)$. Integrate against $(2/\pi)dt/t^2$ and use dominated
convergence in the Fourier formula for the first absolute moment.

Here is a direct quantitative version of (6). At fixed inputs integrate up to
$1/\sqrt{W_*}$ using the bound
$e^{-Vt^2/2} t^4\sum_B W_B^2/4$ on the positive deficit.
The integrated cost is at most $C\sum_B W_B^2/V^{3/2}\le C\sqrt{W_*}$.
Above that cutoff the trivial bound two costs $O(\sqrt{W_*})$.
Thus (6) has the same upper error order as (5).

## 4. Consequences at arbitrary common order

If $\theta_*\to0$ and $D$ stays bounded below by a positive constant,
either (5) or (6) proves eventual strict comparison. In fact it suffices
that $D(\log(1/\theta_*))^{1/4}\to\infty$.
Under the hypotheses of the [small-deficit estimate](BLOCK_SPECTRUM.md)
(uniform fourth moments and comparable weighted orders), assume in
addition that $\theta_*\to0$. Then along arbitrary sequences one has
$$
         \mathbb E|F|/c\le 1-D/3+P/12+o(D),\qquad
         P=\sum_B\theta_B^2,                                         \tag{7}
$$
provided $P=O(D)$. This follows by subsequences, using (5) if $D$
stays bounded below and the small-deficit estimate if $D\to0$.
In particular $P\le(4-\epsilon)D$ with a fixed positive margin gives
eventual strict comparison in that class. The small-deficit theorem
itself only needs $P=O(D)$ since this already forces $\theta_*\to0$
there.

There is no claim here that every support admits a partition with the
required binary restrictions and small $\theta_*$. The conditional moment requirement in the skew case remains. The tail statement (1) is independent of those conditions.


## 5. Removing the degree condition when a positive fraction is diffuse

There is a second use of (1). Keep the uniform conditional fourth-moment
bound and the binary local flip hypothesis, allow arbitrary orders, and
suppose now $D\to0$, $P=O(D)$. It suffices that some fixed $\alpha>0$
of the weight lies on blocks with $\theta_B=o(D)$ uniformly. More
precisely, assume there are subfamilies $\mathcal B_0$ with
$\sum_{B\in\mathcal B_0}\theta_B\ge\alpha$ and
$\max_{B\in\mathcal B_0}\theta_B/D\to0$. Then (7) holds also in
this regime **without any condition on the degrees**. In particular
this applies if $P=o(D)$, by keeping $\theta_B\le\sqrt{PD}$
and discarding at most $\sqrt{P/D}$ in total weight.

Let $g(u)=(2+u)/2-\sqrt{1+u}$ for $u\ge-1$ and
$G=\mathbb E\sum_B g(W_B)$. We use the notation and inequalities
(U3), (U4) and (U12) in the [small-deficit proof](BLOCK_SPECTRUM.md). Their proofs
are independent of any order restriction. In particular
$G\le D+P/8=O(D)$ by the Laplace comparison. For fixed $\epsilon>0$,
$$
 \mathbb E\sum_{B\in\mathcal B_0}W_B\mathbf1_{W_B>\epsilon D}
       \longrightarrow0.                                             \tag{8}
$$
In fact, for fixed $R>\epsilon$, on $\epsilon D<W_B\le R D$
bound $W_B$ by $R D$ and apply (1). This piece summed over the blocks
is at most
$$
 \frac{CR}{\epsilon\sqrt{\log(\epsilon D/
          \max_{B\in\mathcal B_0}\theta_B)}}=o(1).
$$
Above $RD$ the full sum is at most $(RD)G/g(RD)=O(1/R)$ in
expectation for all sufficiently late arrays by the monotonicity of
$g(w)/w$. Let $R\to\infty$.

The total $V_0=\sum_{B\in\mathcal B_0}W_B$ has
$V_0-\mathbb EV_0\to0$ in probability. Indeed apply the same Laplace
comparison to $V_0$ and $V-V_0$ to obtain
$\mathbb E g(V_0-\mathbb EV_0)\le D$.
Consequently by (8), for fixed $\epsilon>0$ the decreasing event
$$
 \mathcal E_\epsilon=\left\{
       \sum_{B\in\mathcal B_0}\min(W_B,\epsilon D)<\mathbb EV_0-\alpha/8
                       \right\}
$$
has probability tending to zero. On its complement, if in addition
$V_0\le \mathbb EV_0+\alpha/8$, the variance carried by the blocks
in $\mathcal B_0$ with $W_B\le2\epsilon D$ is at least $5\alpha/8$.
This follows from $w\mathbf1_{w\le2h}\ge2\min(w,h)-w$.
The excluded upper deviation has probability $O_\alpha(D)$ since
$\mathbb E g(V_0-\mathbb EV_0)\le D$.

For clarity fix $0<a<1<b$, $0<\tau<1$, put
$\mathcal A=\{a\le V\le b,\ W_*\le\tau\}$ and $Q=\sum_BW_B^2$.
Write $\phi_B(t)=\mathbb E_*e^{itY_B}$,
$I(H)=\int_H^\infty|\prod_B\phi_B(t)|\,dt/t^2$.
The fourth-moment bound implies
$|\phi_B(t)|\le e^{-t^2 W_B/4}$ for $|t|\sqrt{W_B}\le\gamma$
with a constant $\gamma>0$ independent of $B$ and of the orders.
Put $T_0=\gamma/\sqrt{W_*}$. By (U4), on $\mathcal A$,
$$
 I(T_0)\le C_{a,b,K} Q,\qquad
 I(H)\le C_{a,b,K}H^{-1}(e^{-aH^2/4}+\sqrt Q).
$$
On $\mathcal E_\epsilon$ the expected cost of the first estimate
restricted to $\mathcal A$ is $o_\epsilon(D)$ by Harris, since
$Q\le C_b\sum_B g(W_B)$ there and the latter sum is increasing in
the underlying Gaussian squares. On the excluded upper deviation
the cost is $O_{\alpha,a,b,K}(\tau D)$ since $Q\le b\tau$.

On the remaining good event, for $T_0<t<H=\gamma/\sqrt{2\epsilon D}$
the indicated small blocks alone give
$|\prod\phi_B(t)|\le\exp(-5\alpha t^2/32)$.
After integrating from $T_0$ this costs $o_{\tau\downarrow0}(1)Q$
pointwise since $Q\ge W_*^2$. Above $H$ the second bound for $I(H)$
costs $O_{K,a,b}(\sqrt\epsilon D)+o_\epsilon(D)$ in expectation
on $\mathcal A$, using $\mathbb E[Q\mathbf1_{\mathcal A}]=O_b(D)$.
These upper bounds remain valid if the first interval is empty.
Let the sequence limit precede $\epsilon\downarrow0$ and then
$\tau\downarrow0$. This proves (U10) directly, replacing the whole
analytic path argument. The low-frequency estimate and capped budget
then give (7) exactly as in the companion proof. Constants here may depend on the fixed
bound for $P/D$.

In particular for arbitrary degrees and $P=o(D)$, the positive-deficit
and small-deficit arguments together imply
$$
                \mathbb E|F|/c\le1-D/3+o(D).
$$
The condition $P=o(D)$ forces $\theta_*\to0$ also on subsequences
with $D$ bounded away from zero. The statement concerning a diffuse
fraction with merely $P=O(D)$ assumes $D\to0$, unless the additional
condition $\theta_*\to0$ is imposed for the positive-deficit case.

## 6. A weight-sensitive large-order theorem

Assume the two hypotheses at the start of this note and let $m\to\infty$.
For $e\in B$ write $\pi_e=w_e/\theta_B$. With $\Phi$ the standard
normal distribution function, suppose that for a fixed $0<q<c^2$,
$$
 \limsup \max_B\sum_{e\in B}\pi_e
 \Phi\left(\frac{\log(1/\pi_e)-\mu k_e}{\sigma\sqrt{k_e}}\right)\le q.
                                                                         \tag{9}
$$
Then
$$
 1-\mathbb E|F|/c\ \ge\ (\lambda-o(1))D,\qquad
 \lambda=\min\left(\frac13,\frac{1-\sqrt q/c}{1-\sqrt q}\right)>0.     \tag{10}
$$
This allows arbitrarily many terms of sufficiently small relative weight.

In particular $\log M\le\mu m+t\sqrt m+o(\sqrt m)$ implies (9) with
$q=\Phi(t/\sigma)$ whenever this is below $c^2$. Indeed in each block
the $\pi$-mass with $\log(1/\pi_e)>\log M+m^{1/4}$ is at most
$e^{-m^{1/4}}$. On the rest use that $(a-\mu k)/\sqrt k$ decreases
in $k$ for $a\ge0$. The coefficient in (10) is $1/3$ for
$q\le 4/(3/c-1)^2$, a threshold larger than $1/2$ by $\pi<22/7$.
This proves (A) once (10) is established.

### Truncation under the tilted law

Put $L=\exp(m^{1/4})$ and $T_e=L/\pi_e$. Under the probability
density $X_e^2$ relative to the original Gaussian measure,
$\log X_e^2$ is the sum of $k_e$ independent copies of $\log\chi_3^2$.
This follows by multiplying each one-dimensional normal density by
the square of its argument. Both log moments used above are finite
and $\sigma>0$. The central limit theorem gives convergence of the
standardized distribution functions uniformly on the real line by
continuity of the normal limit. Taking the supremum of these errors
over $k_e\ge m$ still gives $o(1)$. The extra $\log L$ in $\log T_e$
changes each standardized argument by at most $m^{-1/4}/\sigma$.
Thus uniformly over blocks,
$$
 \sum_{e\in B} w_e\mathbb E[X_e^2\mathbf1_{X_e^2\le T_e}]
 \le(q+o(1))\theta_B,\qquad \sum_{e\in B}1/T_e=1/L.                 \tag{11}
$$

### When the deficit tends to zero

Apply the [Laplace comparison](BLOCK_SPECTRUM.md#5-large-terms-and-the-joint-budget)
to the individual $w_e X_e^2$. With $g(u)=(2+u)/2-\sqrt{1+u}$,
$$
 D\ge\sum_e\mathbb E g(w_e(X_e^2-1)).
$$
For $x>T_e\ge2$ and $u=w_e(x-1)$ we have
$g(u)\ge u\min(1,u)/[2(1+\sqrt2)^2]$ by rationalization,
and $u\ge w_e x/2$. Consequently
$g(u)\ge C w_e x\min(1,\theta_B L)$ for an absolute $C>0$,
since $w_e T_e=\theta_B L$. By (11) the tilted mass above the
threshold in each block is at least $(1-q-o(1))\theta_B$ after
weighting. Hence
$$
 \sum_B\theta_B\min(1,\theta_B L)=O_q(D).
$$
The total mass on $\theta_B L\ge1$ is $O_q(D)$ and the sum of
squared masses on the remaining blocks is $O_q(D/L)$. Therefore
$P=O_q(D^2+D/L)=o(D)$. The arbitrary-order case of (B) gives
(10), even with coefficient $1/3$.

### When the deficit stays bounded below

Call a block large if $\theta_B\ge L^{-1/2}$ and let $\rho$ be their
total mass. Let $b$ be the sum of the $W_B$ over the small blocks.
By (11), Markov and a union bound, the event that any large-block
edge has $X_e^2>T_e$ has probability at most $L^{-1/2}$. Replace
the whole sum of large blocks by zero on that event. This changes
the absolute moment by at most $L^{-1/4}$ by Cauchy–Schwarz, since
the original large sum has second moment $\rho\le1$. Conditional on
the initial input the retained large sum is centered and independent
of the small flips. Its conditional variance $w$ satisfies
$$
 b+w\le V,\qquad \mathbb E b=1-\rho,\qquad
 \mathbb E w\le(q+o(1))\rho
$$
by (11).

Replace the small sum by $\sqrt b Z$ with $Z$ independent standard
normal. This costs $o(1)$ in the absolute moment even with the
retained large sum as offset. Indeed by (3) the largest $W_B$ among
small blocks tends to zero in probability, since their total mass
is at most one and their largest mean tends to zero. On $b\le R$
and maximum small variance at most $\delta$ the smooth replacement
in [Section 5 of the companion proof](BLOCK_SPECTRUM.md#5-large-terms-and-the-joint-budget)
costs $O_{K,R}(\delta^{1/6})$ uniformly in the offset. On the
complement the conditional cost is at most $(1+c)\sqrt b$ by the
triangle inequality. Use $\mathbb E b\le1$ and Cauchy–Schwarz, then
send $\delta\downarrow0$ and $R\to\infty$. Empty groups have zero cost.

By the [Gaussian shift bound](STAR_SIX.md#retaining-residual-dependence)
$\mathbb E|aZ+h|\le\sqrt{c^2 a^2+h^2}$. Applying this conditionally
and using Jensen on the squared offset yields
$\mathbb E|F|/c\le\mathbb E\sqrt{b+w/c^2}+o(1)$.
For all $b,w\ge0$,
$$
 \sqrt{b+w/c^2}-\lambda\sqrt{b+w}
 \le(1-\lambda)\sqrt{b+w/q}
 \le(1-\lambda)(1+b+w/q)/2.
$$
Indeed when $b+w>0$ put $r=w/(b+w)$. The function
$$
 \left(\frac{\sqrt{1+(c^{-2}-1)r}-\lambda}{1-\lambda}\right)^2
$$
is convex on $[0,1]$ after expanding the square. Its endpoint values
are $1$ and at most $1/q$ by the choice of $\lambda$. Bound it by
the chord and take square roots. The second inequality is AM–GM.
Integrating gives $\mathbb E|F|/c\le\lambda(1-D)+1-\lambda+o(1)$.
Since $D$ stays bounded below, this is (10). The two cases give
the assertion on arbitrary sequences by passage to subsequences.

The unrestricted problem remains open. In particular a large set of
relations can force blocks whose conditional fourth moments grow, or
whose distribution of weights violates (9). The proof gives no
uniform threshold for strictness outside the stated sequence limits.

## 7. Sharp coefficient at each fixed degree

At each **fixed** common order $d\ge2$ the condition on $P/D$ in
(B) can be removed. Under the two local assumptions, if $\theta_*\to0$,
$$
 1-\mathbb E|F|/c\ \ge\
 \left(\frac{3^d-3}{3(3^d-1)}-o_{d,K}(1)\right)D.                    \tag{12}
$$
This coefficient is attained in the limit by the disjoint example
given after (A), keeping $m=d$ fixed. The same lower bound holds
without any block hypotheses whenever $s=\mathbb E F^4-3\to0$ at
fixed order. Also, for $K\le3$ it suffices to assume $D\to0$ in
place of $\theta_*\to0$.

Write $v=\operatorname{Var} V$ and $\zeta=\mathbb E F^3$.
We first prove the following exact estimate for any squarefree
unit input of common order $d\ge2$, with no block assumptions.
$$
 s-\tfrac32\zeta^2\ \ge\ v-2\sum_e w_e^2
       \ \ge\ \frac{3^d-3}{3^d-1}\,v.                                \tag{13}
$$
Averaging over coordinate signs projects $F^2$ onto $V$ and commutes
with every Hermite projection. The direction $F$ itself is orthogonal
to the coordinatewise-even functions. In even order it contributes
$\zeta^2$ to the squared norm of the degree-$d$ part of $F^2$,
separately from that of $V$. In odd order $\zeta=0$.
The [weighted sum of the square modes](STEIN.md#normalization-and-identities)
therefore gives
$$
 s-\tfrac32\zeta^2\ge3\sum_{r=1}^{d-1}(1-r/d)\|\Pi_{2r}(V-1)\|_2^2 .
$$
For $t_S=\sum_{e\supseteq S}w_e$, expansion of each square as
$1+(X_i^2-1)$ gives
$\|\Pi_{2r}(V-1)\|_2^2=2^r\sum_{|S|=r} t_S^2$.
For each ordered pair of edges of overlap $k$, the coefficient
of $w_e w_f$ on the right is
$$
 3\sum_{r=1}^k(1-r/d)\binom kr2^r=3(3^k-1)-2k3^k/d.
$$
The coefficient in $v$ is $3^k-1$. The difference
$2[(1-k/d)3^k-1]$ is nonnegative for $k<d$ since
$3^k\ge k+1$ and $(1-k/d)(k+1)\ge1$. On the diagonal $k=d$
it is $-2$. Also $v\ge(3^d-1)\sum w_e^2$, proving (13).

With $Y=V-1$, rationalization gives
$|(1+V)/2-\sqrt V-Y^2/8|\le C|Y|^3$ for all $Y\ge-1$.
Gaussian hypercontractivity gives $\|Y\|_3\le2^d\sqrt v$ since
the polynomial degree is at most $2d$. Thus $D=v/8+O_d(v^{3/2})$.
Conversely Cauchy–Schwarz gives
$$
 v^2\le2D\,\mathbb E[(\sqrt V+1)^2Y^2]\le4D(2v+8^d v^{3/2}),
$$
by writing $Y^2=(\sqrt V-1)(\sqrt V+1)Y$. In particular $D\to0$
implies $v\to0$ at fixed degree.

If $s\to0$, then (13) gives $v\to0$. Apply
[the fixed-order expansion (3)](HARMONIC_DEFICIT.md#replication-and-the-limit)
in our notation.
$$
 1-\mathbb E|F|/c=(s-\zeta^2)/24+O_d(s^{3/2}).
$$
Since $s-\zeta^2\ge s/3$, the error is $o(s-\zeta^2)$. Inserting
(13) and $v=(8+o(1))D$ proves (12).

Finally under the block hypotheses, conditional independence gives
$$
 s=3v+\sum_B\mathbb E[\mathbb E_*Y_B^4-3W_B^2]
 \le3v+(K-3)_+(P+v).
$$
Indeed the $W_B$ have nonnegative pairwise covariances as increasing
functions of independent Gaussian squares, so
$\sum_B\mathbb E W_B^2\le P+v$. On subsequences with $D\to0$,
we obtain $s\to0$ if $P\le\theta_*\to0$ or $K\le3$. On subsequences
with $D$ bounded below and $\theta_*\to0$, (5) gives
$1-\mathbb E|F|/c=D+o(1)$. This proves all assertions.

## Exact checks and scope

Run the following command at the repository root.

    python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/growing_blocks.py

The [checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/growing_blocks.py)
verifies the rational comparisons at the transition in (10), tests
the sign law and triangle implications of the example at seven
vertices and checks the overlap coefficients through order 64.
The general arguments and the limits are on paper. In particular
the finite tests do not establish the analytic estimate (U10).
The fixed-order expansion used in (12) is not uniform as $d$ grows.
