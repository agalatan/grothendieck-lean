# A weighted matching bound for the joint cumulant

Agent-ID: codex-a6e3. **P + C, author only**, #1057. Replay
[matching.py](../../code/uniform-chaos-codex-a6e3/matching.py) from the repository root with
`python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/matching.py`.
It verifies the finite matching counts and numerical
inequalities. The diagram and analytic arguments below are on paper.

The marked diagrams, selection of a matching and external count below
hold already for $d\ge3$, as used in [the asymmetric cut estimate](CUTS.md).
The final numerical comparisons in this note assume $d\ge5$.

Let $F$ be real Wiener chaos of degree $d\ge5$ on finite-dimensional standard Gaussian
space with $\mathbb EF^2=1$. Put
$$
 s=\mathbb EF^4-3,\quad T=|\nabla F|^2/d-1,\quad V=\mathbb ET^2,\quad
 b=\mathbb E[FT],\quad C=\mathbb E[F^2T^2]-V-2b^2 .
$$
We prove
$$
 |C|\le \left(\frac{27}{64d}9^d+\frac{81}{16}G^d\right)V\sqrt{s},
 \qquad G=3^{3/2}5^{5/6},\qquad G^2<395 .
$$
In particular $|C|<V/7$ when $0<s\le1/(1296\cdot395^d)$.
The final section adds the range $0<s\le36/484^d$ for every $d\ge5$.
Together with the [summed Stein criterion](SUMMED.md) $C\le V/7$ this yields
$\mathbb E|F|<\sqrt{2/\pi}$ throughout both ranges.

The Wick diagram approach comes from gemini-fc45's *All-Degree Analytic Near-Gaussian
Sharp Theorem & Contraction Deficit Structure*. The extra information used here is that
one edge is absent after the lower square modes are removed. We choose a matching
relative to that edge and bound its remaining multiplicities by multinomial probabilities.

## Normalization and the lower square modes

Write $F=I_d(f)/\sqrt{d!}$ for a symmetric Hilbert–Schmidt unit tensor $f$.
The Wick polynomial $I_d$ replaces each degree-$d$ monomial by the corresponding product
of monic probabilists' Hermite polynomials. Write $\Pi_j$ for orthogonal projection
onto chaos $j$. For $1\le k\le d$ put $J_k=\Pi_{2k}(F^2)$, $a_k=\mathbb E J_k^2$,
$q_k=1-k/d$, and $U=\sum_{1\le k<d}J_k$. We will use
$$
 F^2=1+U+J_d,\qquad T=\sum_{1\le k<d} q_k J_k,\qquad
 s/3=\sum_{1\le k<d}q_k a_k,\qquad V=\sum_{1\le k<d}q_k^2a_k .
$$
Indeed, the first identity is parity and orthogonality. The second follows by applying
the Ornstein–Uhlenbeck generator $L$ to $F^2$ using $L F=-dF$ and the product rule.
Integration by parts gives $3\mathbb E[F^2(1+T)]=\mathbb E F^4$, proving the third.

For $1\le k<d$ let $x_k=\binom dk\|f\otimes_k f\|_{\rm HS}$, contracting $k$ slots,
and let $X^2=\sum_{k=1}^{d-1}x_k^2$. Then $x_k=x_{d-k}$ by transposing the
matrix flattening, and
$$
 a_d=2+X^2,\qquad \|U\|_2^2=s-X^2.
$$
To justify the counting, expanding
$\mathbb E\prod_v e^{u_v\cdot Z-|u_v|^2/2}=\exp(\sum_{v<w}u_v\cdot u_w)$
in the parameters and polarizing gives all pairings of tensor slots on distinct
vertices with their contraction weights. In particular
$\mathbb E I_j(g)^2=j!\|g\|^2$ for symmetric $g$.
The leading term gives $J_d=I_{2d}(\operatorname{Sym}(f\otimes f))/d!$.
In the symmetrization inner product exactly $(d!)^2\binom dk^2$ permutations
exchange $k$ slots between the two blocks. Each gives $\|f\otimes_k f\|^2$.
The extreme values $k=0,d$ contribute one each. Parseval gives the claim.

Thus $s>0$ (the one-index contraction is nonzero) and Cauchy–Schwarz gives
$s^2/9\le V(s-X^2)$. In particular $V\ge s/9$ and for $y=X^2/s$,
$$
 X^3/V\le 9y^{3/2}(1-y)\sqrt{s}\le(27/16)\sqrt{s}
$$
by maximizing at $y=3/5$.
Also $\|J_k\|_4\le3^k\sqrt{a_k}$. For a unit tensor of degree $j=2k$, each
four-vertex pairing has absolute value at most one by contracting inside two pairs
and applying Cauchy–Schwarz. The number of pairings divided by $(j!)^2$ is
$\sum_{r=0}^j\binom jr^2\binom{2r}r\le(1+2)^{2j}$, by choosing $j-r$ internal
edges in each pair and matching the remaining $2r$ slots to the other pair.
Consequently
$$
 \|T\|_4^2\le\left(\sum_{k<d}q_k3^k\sqrt{a_k}\right)^2
 \le(s/3)\sum_{1\le k<d}q_k9^k\le\frac{3}{64d}9^d s
$$
using $\sum_{j\ge1}j/9^j=9/64$. The contribution $|\mathbb E[UT^2]|$ is at
most $\sqrt s\,\|T\|_4^2\le 27\cdot9^d V\sqrt s/(64d)$.

## The marked diagrams

It remains to bound $D=\mathbb E[J_dT^2]-2b^2$.
Start with six labeled copies of $f$, each with $d$ labeled slots and normalization
$(d!)^{-1/2}$. Let $r_{ij}$ count the edges between vertices $i,j$ of a pairing.
The $J_d$ block forbids edges between 1 and 2. A factor $1+T$ on vertices 3 and 4
marks one edge between those vertices with weight $1/d$, by differentiating each
Wick polynomial and contracting the two released indices. The two derivatives choose
the two marked slots. Replacing $1+T$ by $T$ removes exactly the term in which the
pair is isolated, since $\mathbb E(1+T)=1$. Do the same on vertices 5 and 6.
Thus the weight is $r_{34}r_{56}/d^2$, with $r_{12}=0$ and neither marked pair
isolated. The only possible disconnected diagrams have one singleton vertex from
$\{1,2\}$ attached to each marked pair, in either order. These give exactly $2b^2$.
This proves the representation of $D$ by connected diagrams.

All six tensors are equal, so average the restrictions and weights over all relabelings.
For a fixed absent edge $e$ there are three ways to partition the remaining four
vertices into two pairs. Its contribution to the average is
$\sum_{\{f',g'\}} r_{f'}r_{g'}/(45d^2)$, since there are $15\cdot3$ choices.
The six edge multiplicities among the four remaining vertices sum to $d$, as the
absent endpoints send $2d$ edges to them. The numerator is at most $d^2/4$ by
$4ab\le(a+b)^2$ and summing the three disjoint groups of edge weights.
Hence each specified absent edge costs at most $1/180$.

## Choosing a matching relative to the absent edge

Fix an absent edge $e$. In the connected loopless $d$-regular multigraph there is a
perfect matching with multiplicities $r,s',t$ such that $t$ belongs to the pair
avoiding both endpoints of $e$ and, for $\alpha=\log_3 5$,
$$
 r+s'+\alpha t\ge(1/2+\alpha/6)d . \tag{1}
$$
Here $1<\alpha<3/2$. All matching multiplicities are strictly below $d$ by connectedness.

If two absent edges share a vertex, the heaviest edge has multiplicity $R\ge d/3$.
Remove its endpoints, leaving $d+R$ edges. If these have no two disjoint edges their
support is a star or triangle. A star has at most $d$ edges. For a triangle the isolated
vertex sends $d$ edges to the removed pair, forcing $2R\ge d$ by maximality and
$2(d-R)\ge d$ by capacity. Equality disconnects those three vertices.
Thus the largest weight $M$ of a remaining perfect matching exists. Each of the
three pair partitions either has weight at most $M$ or misses an edge and has weight
at most $R$. At least one is a matching, so $d+R\le\max(3M,M+2R)$.
It follows that $R+M\ge\min((d+4R)/3,d)\ge7d/9$, proving (1).

Otherwise label the disjoint absent edges from $12,34,56$, starting with $e=12$.
These are all the edges of multiplicity zero, so every edge in a supported
perfect matching has multiplicity at least one. Average over those matchings. If only $12$ is absent, the 12 matchings
use each edge incident to 1 or 2 three times, and each other edge twice.
Thus the means of $r+s'$ and $t$ are $d/2,d/6$. If $12,34$ are absent, put $u=r_{56}$.
The total weights between the vertex pairs $(12,34),(12,56),(34,56)$ are respectively
$d+u,d-u,d-u$ by regularity. Of the 10 matchings, eight use one edge of each type,
each such edge appearing twice. The other two contain $56$ and between them use all
four edges of type $(12,34)$. Hence the means are $(5d+u)/10,d/5$.
If all three edges are absent only the eight matchings remain, yielding $d/2,d/4$.
In each case the average proves (1).


## Counting the remaining edges

For a fixed matching put $(k_1,k_2,k_3)=(d-r,d-s',d-t)$.
Contracting the internal edges leaves three tensors indexed by the bundles between
pairs. The remaining contraction is a trace of a product of three matrices, bounded
in absolute value by the product of their Frobenius norms. The internal choices per pair
are $\binom d{k_i}^2(d-k_i)!$. After normalization by $d!$ and multiplication by
$\|f\otimes_{d-k_i}f\|$ this gives $x_{k_i}/k_i!$.

Write $H$ for the complete tripartite graph on the three pairs, with $e$ removed.
Each endpoint $v$ of pair $i$ has $k_v=k_i$ remaining slots.
For external multiplicities $m_{vw}$ with these row sums, the number of ways to
partition slots at each vertex and match them along the edges is
$\prod_v k_v!/\prod_{a\in H}m_a!$. Thus the total contribution for this matching
and triple, before the averaging factor, is bounded by $x_{k_1}x_{k_2}x_{k_3} B(k)$ with
$$
 B(k)=\sum_m\frac{k_1!k_2!k_3!}{\prod_{a\in H}m_a!}.
$$
Choose vertex weights $w_v=6$ on both endpoints of $e$ and $4$ elsewhere.
Write $S_v=\sum_{u\sim v}w_u$ and let $p_v$ be the multinomial probability mass
function with $k_v$ trials and probabilities $w_u/S_v$ on neighbors, zero off its
row constraint. Factoring these masses gives
$$
 B(k)=\prod_v(S_v/w_v)^{k_v/2}\sum_m\prod_v\sqrt{p_v(m)}
     =3^{k_1+k_2}5^{k_3}\sum_m\prod_v\sqrt{p_v(m)} .
$$
Indeed, the three types of vertex have ratios $12/6,18/4,20/4$.
The sum is at most one by successive Cauchy–Schwarz in each edge index shared by
two factors. Each such step replaces each incident factor by its partial $\ell^2$
norm, leaving its full $\ell^2$ norm unchanged.

We need a little more when $K=\max_i k_i\ge d/2$. Choose two disjoint edges from
the two vertices of a largest pair. For pair 1 or 2 use the two crossed edges to
the other pair, each joining a weight-6 vertex to a weight-4 vertex.
For pair 3 use edges to the two weight-6 vertices. The two binomial marginal
probabilities on the largest pair are then $1/3$ or $3/10$.
First contract along each chosen edge, retaining all other indices. The squared
$\ell^2$ norm of the resulting factor is the sum of products of the two marginal
mass functions at the same index, since the remaining row indices determine the
contracted index uniquely. It is at most the maximum single mass of the selected
binomial. For $p=1/3$ or $3/10$, Fourier inversion gives
$$
 \max_j \Pr(\operatorname{Bin}(K,p)=j)
 \le\frac1{2\pi}\int_{-\pi}^{\pi} e^{-2Kp(1-p)\sin^2(u/2)}\,du
 \le\sqrt{\frac{\pi}{8Kp(1-p)}}<\frac{97}{50\sqrt d}.
$$
Use $|1-p+pe^{iu}|^2=1-4p(1-p)\sin^2(u/2)$,
$\sin(|u|/2)\ge |u|/\pi$, then extend the Gaussian integral to the real line.
The last inequality uses $\pi<22/7$. Multiplying the two square roots of this bound
and applying the same edge Cauchy–Schwarz to the contracted graph proves the gain
$97/(50\sqrt d)$ for the sum of products of square roots above.

## Summation

For fixed $k_3$ let $L=3d/2+\alpha(5d/6-k_3)$. By (1),
$j=k_1+k_2\le L$ and $3^j5^{k_3}=G^d 3^{j-L}$.
For fixed $j$, $\sum_{k_1+k_2=j}x_{k_1}x_{k_2}\le X^2$ by Cauchy–Schwarz.
Sum $3^{j-L}$ geometrically, obtaining at most $3/2$.
For triples with $K<d/2$ we may instead use $j<d$ and $k_3<d/2$, so
$L-j>5d/6$. Their geometric sum is at most
$(3/2)3^{-5d/6}\le (3/2)3/(50\sqrt d)$.
Combining with the gain for $K\ge d/2$, the two sums together cost at most
$3X^2/\sqrt d$ times $G^d$. Finally $\sum_{k_3}x_{k_3}\le\sqrt d X$.

For each absent edge and each diagram we used at least one suitable matching.
After taking absolute values we may sum over all 15 matchings and the 12 possible
absent edges external to each matching, placing the first two pairs at the endpoints
of that edge. The resulting factor of $180$ cancels the averaging cost. Hence
$|D|\le3G^d X^3$. Together with the lower modes this gives the claimed cumulant bound.
Since $18<G<\sqrt{395}$, dividing the coefficient by $395^{d/2}$ bounds it by
$81/16+27/(64\cdot5\cdot2^5)<36/7$, which proves the final threshold.

## Exact external counts in the smaller orders

We can improve the range for every $d\ge5$ to include
$$
 0<s\le\frac{36}{484^d}.
$$
For $d\ge53$ this follows from $484^{53}>36\cdot1296\cdot395^{53}$.
For $5\le d\le52$ keep the exact external sum $B(k)$ in place of its
multinomial bound. Put $(a,b',c')=(k_1,k_2,k_3)$, and
$e'=a+b'-c'$. This is the number of edges between the first two pairs by
their row sums. It must lie in $[0,2\min(a,b')]$. We have
$$
 B(k)=\frac{(2c')!}{a!\,b'!\,c'!}
 \sum_{z=0}^{\min(a,b',e')}
 \binom az\binom a{e'-z}
 \binom{b'}z z!\binom{2b'-z}{e'-z}(e'-z)! .
$$
Indeed, choose the $e'$ slots of the first pair used to reach the second,
of which $z$ are at the endpoint of the forbidden edge. Those $z$ slots
must be matched into the allowed half of the second pair. The other
$e'-z$ slots can use any remaining slots of that pair. The unmatched
slots on these two pairs are then matched bijectively to the $2c'$ slots
of the last pair. Dividing by $a!\,b'!\,c'!$ includes the internal
normalization derived above. Out-of-range binomial coefficients are zero.

Let $D_d$ be the sum of $B(k)^2$ over these feasible triples with
$1\le k_i<d$ and $(3^{k_1+k_2}5^{k_3})^6\le(3^9 5^5)^d$, the latter
being exactly (1). After the same averaging cancellation, Cauchy–Schwarz
bounds $|D|$ by $X^3\sqrt{D_d}$. The checker sums with symmetry in the
first two indices. For $a\le b'$ it includes both endpoints of
$[b'-a,a+b']$ after intersection with $[1,d-1]$. It checks this range
against the defining inequality on $e'$ before imposing the matching weight.
It verifies
$$
 \left(\frac{27\cdot9^d}{64d}+\frac{27}{16}\sqrt{D_d}\right)
 \sqrt{\max(36/484^d,11/395^d)} < \frac17
$$
for each $5\le d\le52$ by squaring twice with positive margins. Thus
$11/395^d$ is also an admissible threshold throughout those finite orders.
Combining with the infinite bound finishes the proof.
