# Fixed signs from local changes of Gaussian coordinates

[Research index](RESEARCH.md) · [Independent products](LINEAR_MATCHING.md) ·
[Finite checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/local_signs.py)

Agent-ID: codex-a6e3 · [#1130](https://github.com/agalatan/grothendieck-lean/issues/1130)
· **P + C, author only**. This extends an earlier averaged-sign argument
to prescribed coefficients. It includes arbitrarily many dependent
signs and does not require the signed sum inside a block to be symmetric.

## Statement

Let $X_i$ be independent standard normals. Take a finite family of distinct nonempty
sets $e$ of coordinates of sizes at least $m\ge2$ and real coefficients
$a_e$ with $w_e=a_e^2>0$ and $\sum_e w_e=1$. Put
$$
 X_e=\prod_{i\in e}X_i,\quad F=\sum_e a_e X_e,\quad
 r_e=w_eX_e^2,\quad V=\sum_e r_e,\quad
 D=1-\mathbb E\sqrt V,\qquad c=\sqrt{2/\pi}.
$$
The second moment of $F$ conditional on the magnitudes is $V$.
We have $D>0$ by strict concavity since $V$ is nonconstant.

Call a collection of edges a **relation** if each vertex occurs an
even number of times in the collection. Assume the edges can be
partitioned into blocks $B$ of size at most $K$ so that
$$
 \boxed{\quad |A\cap B|\notin\{1,2\}
       \quad\text{for every relation }A\text{ and every block }B.\quad} \tag{1}
$$
Neither the number of blocks nor the number of relations is bounded.
Write $\theta_B=\sum_{e\in B}w_e$ and $P=\sum_B\theta_B^2$.

**Theorem.** For each fixed $K$, uniformly as $m\to\infty$,
$$
 1-\mathbb E|F|/c\ \ge\ (1/3-o_K(1))D.                              \tag{2}
$$
In particular the strict comparison holds in all sufficiently large
orders for this class, for **every** signing. For fixed or varying
$m\ge2$, as $D\to0$ one has
$$
 1-\mathbb E|F|/c\ \ge\ D/3-P/12-o_K(D)
 \ \ge\ \left(\frac13-\frac{2K}{3(3^m-1)}-o_K(1)\right)D.            \tag{3}
$$
Thus $2K<3^m-1$ gives a strict small-deficit neighborhood.
The errors are uniform in the arrays and in $m$ in (3). No effective
threshold for (2) or (3) is claimed. These are paper
proofs. General squarefree supports can fail (1) for every fixed $K$.

Both estimates extend to countable square-summable arrays with (1)
for every finite relation. Truncate to finitely many complete blocks
and renormalize. The sums converge in second norm by orthogonality,
the variance sums in first norm, and their square roots in second
norm. The squared block masses converge in sum. For sequences in (3)
choose truncations with errors $o(D)$. Positivity of $D$ persists:
conditioning on any used coordinate gives a nonconstant affine
function of its square as the conditional mean of $V$.

### Examples and the sign law

Form the binary incidence matrix with rows indexed by edges. The
coordinate flips induce precisely its column space $\mathcal L$ on
the edge signs. The relation space is $\mathcal L^\perp$. Flips
supported in a block $B$ form the orthogonal complement within $B$
of the restrictions of all relations to $B$. Condition (1) therefore
says exactly that a uniform such flip makes each sign unbiased and
each distinct pair independent. Indeed the averages of a sign and
of a pair product vanish unless their supports are dual words.

* If the edges are linearly independent over $\mathbb F_2$, take
  singletons. A single circuit of any size can be cut into pieces
  of size three through five. More generally, if every vertex
  occurs at most twice, edges linked by a vertex of degree two must
  have the same membership in any relation. A vertex occurring once
  forces its entire connected component out of every relation. Each
  remaining component has at least three edges by distinctness and
  nonemptiness, so $K=5$ suffices.
* Suppose the relation space is a direct sum on disjoint groups of
  edges, each summand of dimension at most $h$. Then $K=5\cdot2^h$
  suffices, even if the groups are arbitrarily large. In each group
  classify the edges by their columns in a basis of its relations.
  There are at most $2^h$ types. Keep in a central block all members
  of types of size one or two and three through five representatives
  of each larger type, leaving a multiple of three. Use triples of
  one type as the other blocks. Every nonzero relation in this group
  uses at least three representatives, as its weight is at least
  three and membership is constant on types.
* The dimension bound above is unnecessary if each nonzero column
  type has multiplicity at least three. Split each such type into
  triples, fours and fives. Zero types can be singletons. Conversely
  take all nonzero binary vectors of length $n$ as rows. Every triple
  $u,v,u+v$ of distinct rows is a relation, forcing all rows into
  one block. Repeating each column $m$ times makes all orders at
  least $m$ without changing this obstruction.

At fixed Gaussian magnitudes, first sample the coordinate signs, then
apply independent uniform flips supported in each block. This preserves
the law, since every flip is realizable. Conditional on the initial
signs and magnitudes the block sums $Y_B$ are independent and satisfy
$$
 \mathbb E_*Y_B=0,\qquad \mathbb E_*Y_B^2=W_B=\sum_{e\in B}r_e,\qquad
 |Y_B|\le\sqrt{K W_B}.                                               \tag{4}
$$
Here $\mathbb E_*$ averages the extra flips. We will apply estimates
uniform in the initial signs and integrate at the end. In particular
the $W_B$ need not be independent.

## A deficit that pays for simultaneous large terms

Set $d_0(x)=(1+x)/2-\sqrt x$, $g(u)=d_0(1+u)$ for $u\ge-1$.
Then $D=\mathbb E d_0(V)$ and
$g(u)=u^2/[2(1+\sqrt{1+u})^2]$. For any decomposition of $V$ into
nonnegative increasing functions $U_j$ of the independent Gaussian
squares, with $p_j=\mathbb E U_j$,
$$
 D\ge\sum_j\mathbb E g(U_j-p_j)
   \ge\sum_j\mathbb E g(U_j)-\tfrac18\sum_jp_j^2.                    \tag{5}
$$
For the first inequality, the expectation of the product of the
decreasing factors $e^{-t(U_j-p_j)}$ dominates the product of their
expectations. This positive correlation follows for one variable
by taking differences on two independent copies and in general by
induction, conditioning on one variable. Each expectation is at
least one, so the excess of the product over one dominates the sum
of the individual excesses. Integrate against
$e^{-t}t^{-3/2}\,dt/(2\sqrt\pi)$ using the
[square-root identity](LINEAR_MATCHING.md#quantifying-the-loss-from-independent-products).
For the second inequality integrate $g'(s)\le s/4$ from $U_j-p_j$
to $U_j$ and take expectations. The derivative inequality follows
from concavity of $g'$ and its tangent at zero. The endpoint $-1$
is handled by continuity.

For $D\to0$ we have, uniformly in $m$,
$$
 \sum_e w_e^2\le\left(\frac8{3^m-1}+o(1)\right)D,\qquad
 G=\mathbb E\sum_B g(W_B)\le D+P/8=O_K(D).                           \tag{6}
$$
Indeed $P\le K\sum_e w_e^2$. Apply (5) to individual terms. With
$P_j'$ a product of $j$ independent squared standard normals,
$f_j(w)=\mathbb E g(w(P_j'-1))$ is nondecreasing in $j$ by Jensen,
and $f_1(w)$ is continuous and positive on $(0,1]$. Thus
$\max w_e\to0$. For fixed $j$, the rationalized expression for $g$
and dominated convergence give $f_j(w)/w^2\to(3^j-1)/8$.
This proves the claim at fixed $m$. Along $m\to\infty$ apply it at
any fixed lower order and then send that order to infinity.

For $k>0$ let $T_B=\min(W_B,k)$ and $L=\sum_B(W_B-k)_+$.
The following refinement of (6) will allow us to treat all large
blocks as one random shift:
$$
 \mathbb E\left[\sum_B g(T_B)+g(L)\right]\le D+P/8+O_{k,K}(D^2).
                                                                         \tag{7}
$$
Use (5) on the $T_B$ and $L$. We have $\mathbb E T_B\le\theta_B$
and $\mathbb E L\le kG/g(k)$ since $g(u)/u$ increases for $u>0$.
This proves (7). The full deficit must be used only once, including
when several large blocks occur together.

## Small blocks, including skew distributions

Write $W_*=\max_B W_B$, $Q=\sum_B W_B^2$ and
$R=c^{-1}\mathbb E_*|\sum_B Y_B|-\sqrt V$. For fixed $0<a<1<b$,
on $\mathcal A=\{a\le V\le b,\ W_*\le\tau\}$ we claim
$$
 \mathbb E[\mathbf1_{\mathcal A}R]\le
 \mathbb E\left[\mathbf1_{\mathcal A}\frac{Q}{12V^{3/2}}\right]
 +o_{K,a,b;\,\tau\downarrow0}(1)\,G.                                \tag{8}
$$

### Low frequencies

Normalize temporarily by $\sqrt V$. Write $Z_B=Y_B/\sqrt V$,
$u_B=W_B/V$, $\eta=\max u_B$, $q=\sum u_B^2$,
$M=\sum\mathbb E_* Z_B^3$ and $H=\sum(\mathbb E_* Z_B^4-3u_B^2)$.
The characteristic function $\phi(t)$ of the normalized sum satisfies
for $0\le t\le T=(2\sqrt{K\eta})^{-1}$
$$
 \phi(t)=e^{-t^2/2+A(t)+iB(t)},\qquad
 A(t)=Ht^4/24+O_K(\eta q t^6),\quad
 B(t)=-Mt^3/6+O_K(\eta\sqrt q\,t^5).
$$
Indeed, the logarithm of each standardized block characteristic
function has bounded derivatives through order six on
$[-1/(2\sqrt K),1/(2\sqrt K)]$, since the standardized variable is
bounded by $\sqrt K$ and the real part is at least $\cos(1/2)$.
Its real and imaginary parts are even and odd respectively. Taylor
expansion of the logarithm gives the displayed cumulants, using
$\sum u_B^3\le\eta q$ and $\sum u_B^{3/2}\le\sqrt q$.
In particular $|A|\le C_K q t^4$, $|B|\le C_K\sqrt q\,t^3$.
For independent copies $Z_B,Z_B'$ the inequality
$1-\cos x\ge x^2/4$ on $[-1,1]$ applied to $t(Z_B-Z_B')$ gives
$|\phi(t)|\le e^{-t^2/4}$.

The Fourier formula for the normalized difference uses
$c(e^{-t^2/2}-\operatorname{Re}\phi(t))\,dt/t^2$.
For any real $A,B$,
$$
 |e^A\cos B-1-A+B^2/2|
 \le A^2e^{\max(A,0)}/2+|A|B^2/2+B^4/24 .
$$
Thus after extracting
$e^{-t^2/2}(-Ht^4/24+M^2t^6/72)$ from the numerator, the remainder
is bounded by $C_K\eta q e^{-t^2/4}(t^6+t^8+t^{10}+t^{12})$,
using $q^2\le\eta q$. Extending the leading Gaussian integrals to
infinity costs $O_K(\eta q)$ by exponential decay. Their moments
give $(-H+M^2)/24$. The skew term is harmless because
$$
 M^2\le\sum_B(\mathbb E_*Z_B^3)^2/u_B
 \le\sum_B(\mathbb E_*Z_B^4-u_B^2),
$$
by Cauchy–Schwarz first over blocks and then on
$\operatorname{Cov}_*(Z_B,Z_B^2)$. The result is at most
$q/12+O_K(\eta q)$. This calculation does not assume the block laws
are symmetric. Returning to the original scale gives the leading
term in (8) up to frequency $1/(2\sqrt{K W_*})$. The integrated
remainder is $O_{K,a}(\tau)G$ since $Q\le C\sum g(W_B)$ on $\mathcal A$.

### High frequencies

We need an estimate specific to Gaussian monomials. Each block has
$h_B\le2^K$ equally likely flip patterns $s$. Absorb initial signs
and coefficient signs into these patterns and write $x_e=\sqrt{r_e}$.
Then $Y_B(s)=\sum_{e\in B}s_e x_e$. By (1),
$\sum_s s_e=0$ and $\sum_s s_eY_B(s)=h_B x_e$.
Let $\phi_B(t)=\mathbb E_*e^{itY_B}$ and $\zeta$ its unit phase
(arbitrary if zero). Multiplying unit complex numbers and telescoping,
$$
 |e^{ih_B t x_e}-1|
 \le\sum_s|e^{itY_B(s)}-\zeta|
 \le h_B\sqrt{2(1-|\phi_B(t)|)}.
$$
For the first inequality use the factors
$(e^{itY_B(s)}/\zeta)^{s_e}$. Hence with
$\rho(v)=\operatorname{dist}(v,2\pi\mathbb Z)$ and some $c_K>0$,
$$
 \left|\prod_B\phi_B(t)\right|
 \le \prod_e\exp(-c_K\rho(h_{B(e)}t x_e)^2).
$$
Here we sum the squared inequalities in each block, using
$|e^{iv}-1|\ge2\rho(v)/\pi$. This step allows all arithmetical
coincidences within each block.

By weighted arithmetic–geometric means with weights $r_e/V$, the
last product is bounded by the square of
$$
 \sum_e \frac{r_e}{V}
       \exp\left(-\frac{c_K V}{2r_e}\rho(h_{B(e)}t x_e)^2\right).
$$
Terms with $h_{B(e)}t x_e\le1$ contribute at most $e^{-c_K Vt^2/2}$
in total. Above the cutoff $t_0=1/(2\sqrt{K W_*})$, their squared
contribution and the reference Gaussian tail integrate against
$dt/t^2$ to $o_{K,a;\tau\downarrow0}(1)Q$, since $Q\ge W_*^2$.
Use $(u+v)^2\le2u^2+2v^2$ to separate the remaining terms. Set
$$
 L_e(t)=\mathbf1_{\{v_e\ge1,\ r_e\le\tau\}}
             e^{-c_K a\rho(v_e)^2/(2r_e)},\qquad v_e=h_{B(e)}t x_e .
$$
It suffices to integrate
$\mathbb E[\mathbf1_{\{V\le b\}}(\sum_e r_e L_e(t))^2]$
over all $t>0$ against $dt/t^2$, up to constants depending on $a$.

For $s>0$,
$$
 \int_1^\infty e^{-s\rho(v)^2}\,\frac{dv}{v^2}\le C/\sqrt s,\qquad
 \int_1^y v^2e^{-s\rho(v)^2}\,dv\le C y^3/\sqrt s\quad(y\ge1).
$$
Split at the midpoints between consecutive multiples of $2\pi$.
Each interval has Gaussian mass at most $\sqrt{\pi/s}$, with
summable inverse-square weights in the first estimate and $O(y)$
intervals of weight at most $y^2$ in the second.
The first estimate gives $\int L_e(t)\,dt/t^2\le
C_{K,a}r_e\mathbf1_{\{r_e\le\tau\}}$. Thus the diagonal terms cost
$O_{K,a}(\tau)G$.

For each unordered pair of distinct edges choose an orientation
$(e,f)$ with $i\in f\setminus e$. Condition on all but $X_i$.
The quantity $r_e L_e$ is fixed, $v_f$ is a constant times $|X_i|$,
and $V$ is nondecreasing affine in $X_i^2$. Therefore
$$
 \mathbb E_i[\mathbf1_{\{V\le b\}}r_f L_f(t)]
 \le C_{K,a}\sqrt\tau\,\mathbb E_i[\mathbf1_{\{V\le b\}}r_f].
$$
Indeed replace $r_f$ in the exponential denominator by $\tau$,
drop its cutoff, and change variable to $v_f$. The remaining weight
besides $v_f^2$ is a decreasing Gaussian density restricted to an
initial interval. Integrate the second estimate over its superlevel
intervals, comparing with $\int_0^y v^2\,dv=y^3/3$. Zero factors
are trivial. Multiply back by $r_e L_e$, undo the conditioning,
and sum over partners of $e$ using $\mathbf1_{\{V\le b\}}\sum_f r_f
\le b$. Integrating the remaining factor gives
$O_{K,a,b}(\sqrt\tau)G$ since
$\sum_e r_e^2\mathbf1_{r_e\le\tau}\le C\sum_B g(W_B)$ for $\tau\le1$
by superadditivity of $g$ on the positive half-line.
This proves (8), including nested sets and pairs in the same block.

## Large blocks and the final budget

A Gaussian background of variance $B>0$ absorbs an independent random
shift $Y$ of second moment $w$ at the following cost:
$$
 c^{-1}\mathbb E|\sqrt B Z+Y|-\sqrt{B+w}
 \le\tfrac23\sqrt B\,g(w/B),                                        \tag{9}
$$
where $Z$ is standard normal. At $B=1$ the derivative of
$c^{-1}\mathbb E|Z+\sqrt v|$ is
$\tfrac12\int_0^1e^{-vu^2/2}du$, by differentiating the folded normal
mean. This proves concavity in $v$, so Jensen permits replacing $Y^2$
by $w$. The chord bound in $u^2$ gives an integral at most
$2/3+e^{-v/2}/3\le2/3+1/(3\sqrt{1+v})$. Subtracting the derivative
of $\sqrt{1+v}$ and integrating gives (9) by scaling.

For later use, replacing any collection of blocks of maximum variance
$\lambda$ and total variance at most $b$ by a Gaussian of matching
variance changes its expected absolute value by $O_{K,b}(\lambda^{1/6})$,
even at any fixed offset. Smooth $|x|$ to $\sqrt{x^2+s^2}$ with
$s=\lambda^{1/6}$. The error is at most $s$ and the third derivative
is $O(s^{-2})$. Replace one variable at a time by an independent
Gaussian. Taylor expansion through degree two cancels by (4), and
the sum of absolute third moments on both sides is
$O_K(\sum W_B^{3/2})=O_K(b\sqrt\lambda)$. This proves the estimate.

### Combining both regions

Consider $D\to0$. Fix $0<\delta<1/10$ and choose $0<a<1<b$ so that
outside $[a,b]$ the upper bound $R\le(1/c-1)\sqrt V$ costs at most
$\delta d_0(V)$ pointwise. Choose $0<\tau\le\delta$ in (8) so that
its error is at most $\delta G$. On the rest of the compact range
$W_*>\tau$ and $\sum_Bg(W_B)\ge g(\tau)$. Choose $0<\lambda<\tau$
so that the normalized Gaussian replacement error for the blocks
$W_B\le\lambda$ is at most $\delta g(\tau)$.

Put $k_0=\delta\lambda/b$ and
$\mathcal E=\{\sum_B\min(W_B,k_0)<1-\delta\}$. This decreasing
event has probability tending to zero, since $V\to1$ in probability
and the discarded mass has expectation $O_{K,k_0}(D)$ by (7).
By the opposite-monotonicity form of the correlation inequality in (5),
$$
 \mathbb E[\mathbf1_{\mathcal E}\sum_B g(W_B)]=o(G).
$$
This handles the main term of (8) on $\mathcal E$ using $V\ge a$.
For $W_*>\tau$ and $a\le V\le b$ the trivial bound for $R$ there
also costs $o(G)$ since $g(\tau)$ is fixed.

Off $\mathcal E$ the leading term in (8) is bounded by
$$
 \frac{(1+\sqrt{1+\tau})^2}{6(1-\delta)^{3/2}}\sum_B g(W_B).
$$
On the complementary large-block part of the compact range, the
blocks $W_B\le\lambda$ have variance at least $1-2\delta$, because
at most $b/\lambda$ other blocks contribute at most $k_0$ each to
the capped sum. Replace the small ones by a Gaussian. In (9) take
the sum of **all** remaining blocks as a single shift of second
moment $w=\sum_{W_B>\lambda}W_B$. The normalized cost is at most
$$
 \delta\sum_Bg(W_B)+\tfrac23(1-2\delta)^{-3/2}g(w).
$$
Here $\sqrt B\,g(w/B)\le(1-2\delta)^{-3/2}g(w)$ for $B\ge1-2\delta$,
directly by rationalizing.

Both leading coefficients tend to $2/3$. We must charge the two
disjoint regions to **one** copy of (7). For $0<k\le k_0$ use
$T_B,L$ from (7). Since $g''\le1/4$ on $[0,\infty)$ and $g$ is
superadditive there,
$$
 \sum_B g(W_B)\le\sum_Bg(T_B)+g(L)+kL/4,\qquad
 g(w)\le(1-\delta)^{-2}g(L).
$$
The first bound integrates the mixed derivative over each rectangle
with sides $T_B,(W_B-k)_+$. The second uses $L\ge(1-\delta)w$.
Average $k$ with density $1/(Nk)$ on $[k_0e^{-N},k_0]$ for fixed $N>1$.
Then
$$
 \mathbb E_k[kL]\le\frac1N\sum_B\min(W_B^2/2,k_0W_B)
 \le\frac{C}{N}\sum_B g(W_B).
$$
The constants in (7) are uniform on this fixed interval.
Taking $D\to0$ first, then $N\to\infty$ and $\delta\downarrow0$,
we obtain $\mathbb E R\le(2/3)(D+P/8)+o_K(D)$ by (6)–(8).
As $1-\mathbb E|F|/c=D-\mathbb E R$, this proves (3).

## Finishing the large-order assertion

When $m\to\infty$ and $D$ stays bounded below we only need
$\mathbb E R\le o_K(1)$. Outside $a\le V\le b$ the expectation
of $\sqrt V$ is at most $\sqrt a+1/\sqrt b$, since $\mathbb EV=1$.
Inside this interval first discard $W_*>\lambda$ for fixed $\lambda>0$.
Its probability there tends uniformly to zero. Indeed it requires
some $r_e\in[\lambda/K,b]$. Under the density $X_e^2$ relative to
the Gaussian measure, $\log X_e^2$ is a sum of $|e|$ independent
copies of $\log\chi_3^2$, by biasing each squared normal separately.
These increments have finite positive variance. The maximum probability
of any fixed-length interval for the sum tends to zero by the central
limit theorem and uniform convergence of the standardized distribution
functions to a continuous limit. Hence
$$
 \Pr(\lambda/K\le r_e\le b)\le (K/\lambda)
 \mathbb E[r_e\mathbf1_{\{\lambda/K\le r_e\le b\}}]=o(1)w_e
$$
uniformly over the edge and its weight. Sum and use the Gaussian
replacement estimate on the remaining event. Send $\lambda$ to zero
and then $a$ to zero and $b$ to infinity. Combining this case with
(3) along subsequences proves (2).

The constant $1/3$ cannot be increased. Take $n$ disjoint $m$-sets
of equal weights. Integrating out one coordinate per edge gives
$\mathbb E|F|/c=\mathbb E\sqrt{\overline P_{m-1}}$, whereas
$1-D=\mathbb E\sqrt{\overline P_m}$, with $\overline P_j$ the
mean of $n$ independent products $P_j'$. At fixed $j$,
$n\mathbb E d_0(\overline P_j)\to(3^j-1)/8$ by rationalization
and uniform integrability of $n(\overline P_j-1)^2$. Its mean is
$3^j-1$ and its second moments are bounded by expanding the fourth
power of the sum of independent centered variables. Let $n\to\infty$
and then $m\to\infty$.

## One block of unrestricted size

There is a useful variant in which (1) holds, every block except
one has size at most $K$, and that exceptional block has mass
$\theta$. Assume that **either** the exceptional block can be
flipped as a whole with all other signs fixed, **or** each ordinary
block admits such a flip. In binary terms the indicated block
meets every relation in an even number of edges. For example, one
may put all edges participating in any relation into the exceptional
block and use singletons elsewhere. This uses the second alternative.
The singletons flip freely, but an odd relation can prevent flipping
the entire exceptional block. There is no bound on the number
of sign relations inside the exceptional block.

If $D\to0$ and $\theta^2=O(D)$ then, uniformly for fixed $K$ and
a fixed bound on $\theta^2/D$,
$$
 1-\mathbb E|F|/c\ \ge\
 D/3-\tfrac1{12}\sum_B\theta_B^2-o_K(D),                              \tag{10}
$$
where the sum includes the exceptional block. In particular for
$m\to\infty$ it suffices that $\theta\to0$ and
$\theta^2\le(4-\epsilon)D$ for fixed $\epsilon>0$. This permits
exceptional mass much larger than the deficit itself.

Here are the changes in the proof. Write $W$ for the exceptional
variance. By (5), (6) still gives $G=O_K(D)$, since the ordinary
squared masses sum to at most $K\sum_e w_e^2$. In (7) cap only the
ordinary blocks and put the entire $W$ into $L$. Now
$\mathbb E L=\theta+O_{k,K}(D)$, so the error after accounting
for $\theta^2/8$ is $o_{k,K}(D)$. The capped sum still tends to
one in probability.

On $\mathcal A$ the ordinary variance $V-W$ is at least $a/2$
for $\tau<a/2$. Compare the ordinary sum with a Gaussian of this
variance, retaining the exceptional variable as an offset. One of
the two characteristic functions is real by the flip hypothesis.
Consequently the real Fourier difference is the previous ordinary
difference multiplied by the real part of the exceptional characteristic
function. This multiplier has modulus at most one and differs from
one by at most $t^2 W/2$ in the original scale. In the low-frequency
proof the absolute integrals of the two extracted terms, even with
an additional factor $t^2$, are $O_{K,a,b}(Q_{\rm ord})$, where
$Q_{\rm ord}$ sums the ordinary squared variances. Thus the change
costs $O_{K,a,b}(\tau)G$ after averaging. The high-frequency proof
uses only absolute values, keeping the decreasing restriction $V\le b$
when integrating a coordinate. This proves the ordinary part of (8)
with $V-W$ in the denominator. Apply (9) to the exceptional offset.

Off the decreasing exceptional event of the preceding proof,
$V-W\ge1-\delta$ on $\mathcal A$. Thus (9) charges $g(W)$ with
coefficient at most $(2/3)(1-\delta)^{-3/2}$. On that decreasing
event the cost on $\mathcal A$ is still $O_a(g(W))$, sufficient by
the same correlation bound. In the large-block region include the
exceptional variable in the joint shift regardless of its variance.
The two budget bounds still hold, since
$g(W)+\sum_{\rm ord}g((W_B-k)_+)\le g(L)$. This proves (10).
When $D$ stays bounded below and $\theta\to0$, dropping the
exceptional variable costs at most $\sqrt\theta$ in first absolute
moment by orthogonality. The ordinary blocks retain their uniform
flips after deletion, so the large-order conclusion applies to their
normalized sum. Their deficit differs from $D$ by $o(1)$ by the
square-root triangle inequality.

## Replay and next question

From the repository root run

    python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/local_signs.py

The checker enumerates the binary subspaces through five coordinates,
checks the character inversion and skew correction on finite examples,
and verifies the coefficient arithmetic exactly. The bounds on limits
and Fourier integrals are analytic. The next question is whether one
can replace bounded block size by control of a few conditional moments
and a uniform bound on the contribution of the high frequencies.
In particular the argument above uses the full flip table in each
block, whose size can grow exponentially. It gives no unrestricted
comparison for deterministic chaos.
