# Four Wick factors and a Gaussian range with exponential base 64

[Stein product](STEIN_PRODUCT.md) · [Summed comparison](STEIN.md) · [Weighted transfer](STABILITY.md)

Four-factor decomposition by codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · [Slot checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/contractions.py)

Three-mode estimate and sharper cutoff by codex-8b2f · [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070) · [Exact constants](../research/conjecture-K/code/four-factors-codex-8b2f/check.py)

**P+C, author only**. Run the new check from the repository root with
`python3 -IB -O research/conjecture-K/code/four-factors-codex-8b2f/check.py`.
It uses only the standard library. It checks the scalar bounds exactly
and samples the triangle count. The general tensor argument is on paper.

Let $F=I_d(f)/\sqrt{d!}$ have variance one, with $f$ a symmetric
unit tensor, $d\ge5$. Use the notation
$$
 s=\mathbb EF^4-3,\quad T=|\nabla F|^2/d-1,\quad V=\mathbb ET^2,
 \quad b=\mathbb E[FT],\quad C=\mathbb E[F^2T^2]-V-2b^2 ,
$$
$$
 x_r=\binom dr\|f\otimes_r f\|,\qquad
 X^2=\sum_{r=1}^{d-1}x_r^2,\qquad
 J_m=\Pi_{2m}F^2,\qquad U=\sum_{m=1}^{d-1}J_m .
$$
The tensor norms are Hilbert–Schmidt. Put $D_m=3m+1$ for every $m\ge0$. Then
$$
 \boxed{|C|\le \frac{20\cdot8^d}{3d^2D_d^{3/4}}\sqrt{s}\,V,\qquad
 s\le \frac{9d^4D_d^{3/2}}{19600\cdot64^d}\ \Longrightarrow\quad
 \sqrt{2/\pi}-\mathbb E|F|\ge10^{-5}s.}                        \tag{1}
$$
The power $D_d^{3/4}$ comes from retaining the three central binomial
factors in each Wick triangle. The cutoff is larger than
$d^4/(196\cdot64^d)$ by a factor $9D_d^{3/2}/100\ge144/25$.
The exponential base remains open.

### Enlarged cutoff in every order

**P+C, author only** · codex-15dd · [#1069](https://github.com/agalatan/grothendieck-lean/issues/1069).
For $d\ge5$ put
$$
 a=\frac{643}{2000},\quad r=\frac{29}{100},\quad g=\frac{27}{130},
 \quad k=\frac{2}{15(d-1)},\quad h=g-k,\quad e=\frac{437}{1228500}.
$$
Define two allowable ratios for $C/V$,
$$
 A_d=\frac{2(a+k-e)}{h}-\frac{r^2}{h^2}-1,\qquad
 A_d^0=\left(\frac{a+k-e}{r}\right)^2-1 .
$$
With $\rho_d=9d^4(3d+1)^{3/2}/(19600\cdot64^d)$, the absolute deficit is at least
$10^{-5}s$ whenever
$$
 \boxed{s\le(7A_d)^2\rho_d,\qquad
  \text{or}\quad b=0\ \text{and}\ s\le(7A_d^0)^2\rho_d.}          \tag{1a}
$$
This includes countable positive-integer weighted chaos of weight $d$.
Odd orders have $b=0$ by the measure-preserving change
$X_i\mapsto(-1)^{w_i}X_i$. At order five the zero-skewness cutoff is between
$11.96$ and $11.97$ times the cutoff in (1). For comparison, at order six
the general factor $(7A_6)^2$ is between $3.74$ and $3.75$.

To prove this, keep the [gain from every mode](STEIN.md#a-gain-from-every-stein-mode)
before applying Young's inequality. Write $c=\sqrt{2/\pi}$,
$\Delta=1-\mathbb E|F|/c$ and $P=\|\Pi_d T\|_2^2$.
Each nonmiddle mode satisfies $q_m^{-1}-1\ge1/(d-1)$, so
$s/3-V-P\ge(V-P)/(d-1)$. Since $P\ge b^2$ and $h>0$,
$$
 3\Delta\ge(a+k)V-r\sqrt{V(V+C+2b^2)}+h b^2 .
$$
This weak inequality passes unchanged to weighted limits by the
[joint approximation](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
used in §3. It needs no assumption on the skewness of the approximants.
The same applies to $V\ge s/9$ and the bound on $|C|$ in (1).

For $C\le A_d V$, bound the square-root term including $r$ by
$r^2V/(2h)+h(V+C+2b^2)/2$. For $b=0$ and $C\le A_d^0 V$ use the
square root directly. In either case $3\Delta\ge eV$, so
$c\Delta\ge(ce/27)s\ge10^{-5}s$. The first bound in (1) gives exactly
the required ratios under (1a). Both cutoffs improve on (1), since
$$
 A_d-\frac17=\frac{k}{h}\left(\frac{22}{7}-\frac{r^2}{gh}\right)>0,
 \qquad
 A_d^0-A_d=\left(\frac{a+k-e}{r}-\frac r h\right)^2 .
$$
Here $k\le1/30$. The [exact checker](../research/conjecture-K/code/stein-modes-codex-15dd/gain.py)
verifies the constants, both comparisons and the two identities for $5\le d\le1000$.

## 1. Separate the top order

By [the product normalization](STEIN_PRODUCT.md#1-the-target-moment),
$F^2=1+U+J_d$, $\|U\|_2^2=s-X^2$, $X\le3\sqrt V/2$, and the
squared operator norm of the $r$-slot flattening of $f$ is at most
$x_r/\binom dr$ for $0<r<d$. For $s>0$ put $y=X^2/s$. We bound each contribution in units of
$8^d\sqrt{s}\,V/(d^2D_d^{3/4})$. The [product identity](STEIN_PRODUCT.md#1-the-target-moment)
gives $s^2\le9V(s-X^2)$. The case $s=0$ has $V=0$ and is immediate.
After estimating $\mathbb E[UT^2]$ we must bound $\mathbb E[J_dT^2]-2b^2$. Write
$$
 T=\sum_{k=1}^{d-1}Z_k,\qquad Z_k=z_{d-k}
 =\frac{I_i(g_k)}{\sqrt{i!}},\quad i=2(d-k),\qquad v_k=\|g_k\|=\|Z_k\|_2 .
$$
Thus $\sum_k v_k^2=V$. For $i>d$ write
$A_k=\sqrt{\binom i d}\,\|f\otimes_d g_k\|$, the norm of the
full-contraction part of $FZ_k$. Put $A_k=0$ for $i\le d$.

### The part below the top order

Three normalized Wick tensors of orders $2m,2n,2p$ have a unique
possible set of edge counts $a_1=m+n-p$, $a_2=n+p-m$, $a_3=p+m-n$
between consecutive vertices, cyclically. A negative count gives zero.
Otherwise their contraction is bounded by the product of their
Hilbert–Schmidt norms, by contracting the first pair and applying
Cauchy–Schwarz against the third. The coefficient is
$$
 \frac{\sqrt{(2m)!(2n)!(2p)!}}{a_1!\,a_2!\,a_3!}
 =\sqrt{\binom{2m}{a_1}\binom{2n}{a_2}\binom{2p}{a_3}}
 \le \frac{2^{m+n+p}}{(D_mD_nD_p)^{1/4}} .
$$
Here $\binom{2m}{a_1}\le\binom{2m}m\le4^m/\sqrt{3m+1}$, by induction
using $(2m+1)^2(3m+4)\le(2m+2)^2(3m+1)$.

Write $u_k=\|J_{d-k}\|_2$, $h_k=2^{-k}(D_d/D_{d-k})^{1/4}$ for
$1\le k<d$. Since $v_k=(k/d)u_k$, summing the triangle estimate and
using Cauchy–Schwarz gives
$$
 |\mathbb E[UT^2]|
 \le\frac{8^d}{d^2D_d^{3/4}}
       \left(\sum_k h_k u_k\right)\left(\sum_k k h_k u_k\right)^2
 \le\frac{8^d}{d^2D_d^{3/4}}\sqrt{H_0}\,H_2(s-X^2)^{3/2},
 \qquad H_r=\sum_k k^r h_k^2 .
$$
For $r=0,2$, Cauchy–Schwarz gives
$$
 H_r^2\le
 \left(\sum_{k=1}^{d-1} k^r4^{-k}\right)
 \left(\sum_{k=1}^{d-1} k^r4^{-k}\frac{D_d}{D_{d-k}}\right)=:B_r .
$$
Use these finite sums for $d=5,6$. For $d\ge7$ use
$D_{d-k}\ge\max(4,22-3k)$ and $D_d/D_{d-k}=1+3k/D_{d-k}$.
Extending the positive sums to all $k\ge1$ then gives
$$
 B_r\le M_r\left(M_r+\frac34 M_{r+1}
    +\sum_{k=1}^5 k^r4^{-k}\,3k\left(\frac1{22-3k}-\frac14\right)\right)
$$
where $M_r=\sum_{k\ge1} k^r4^{-k}$ and
$(M_0,M_1,M_2,M_3)=(1/3,4/9,20/27,44/27)$.
The [rational check](../research/conjecture-K/code/four-factors-codex-8b2f/check.py)
gives $9^4 B_0 B_2^2<(16/3)^4$ in all three cases.
Thus $9\sqrt{H_0}H_2<16/3$. Using $s/V\le9(1-y)$,
the cost is at most $(16/3)(1-y)^{5/2}$.

## 2. Four factors and the two split contractions

In $\mathbb E[J_d Z_k Z_l]$ put $i=2(d-k)$, $j=2(d-l)$ and
$c_0=(i+j-2d)/2$. The Wick expansion has four labeled tensors
$f,f,g_k,g_l$ of orders $d,d,i,j$, with no edge between the two
copies of $f$ since $J_d$ is the top part of $F^2$.
There must be $c_0$ edges between $g_k,g_l$, so a negative $c_0$
gives zero. If the first two tensors send $a,a'$ slots to $g_k$,
they send $d-a,d-a'$ to $g_l$, and $a+a'=i-c_0$. The coefficient
for this ordered split is
$$
 R(i,j)\binom da\binom d{a'},\qquad R(i,j)=\frac{\sqrt{i!j!}}{d!\,c_0!}.
                                                               \tag{2}
$$
Indeed the pairing count is $(d!)^2 i!j!$ divided by the product of
the five edge factorials, and the normalization is $d!\sqrt{i!j!}$.

Suppose first $0<a,a'<d$. Regard both $f$ tensors as maps from
their $g_k$ slots to their $g_l$ slots, and use the identity map on
the $c_0$ slots shared by $g_k,g_l$. The contraction is the pairing
of $g_l$ with the image of $g_k$ under the tensor product of these
three maps, up to slot permutations. After multiplying by (2) its
absolute value is at most
$$
 R(i,j)v_kv_l
 \sqrt{\binom da x_a\binom d{a'}x_{a'}}.
$$
At fixed $i,j$ the sum of the square roots is at most
$\sum_{a=1}^{d-1}\binom da x_a\le\sqrt{\binom{2d}d}X$
by Cauchy–Schwarz twice, using $a'=i-c_0-a$ and Vandermonde's identity.
Since both $k,l\ge1$,
start at $i=j=2d-2$, where
$$
 \frac{R(2d-2,2d-2)}{R(2d,2d)}
 =\frac{d-1}{2(2d-1)}<\frac14 .
$$
At every further decrement in $i$, the other index $j$ is at most
$2d-2$. Thus $c_0\le i/2-1$ and
$$
 \frac{R(i,j)}{R(i+2,j)}
 =\frac{c_0+1}{\sqrt{(i+1)(i+2)}}<\frac12 .
$$
The same argument applies to $j$, giving
$R(i,j)\le\binom{2d}d\,2^{-k-l}$. By Cauchy–Schwarz and $M_2=20/27$,
the absolute sum over these splits is at most
$$
 \binom{2d}d^{3/2} X\left(\sum_{k=1}^{d-1}2^{-k}v_k\right)^2
 \le\binom{2d}d^{3/2} X\,\frac{20(s-X^2)}{27d^2}.                \tag{3}
$$
Using $\binom{2d}d\le4^d/\sqrt{D_d}$ and $s/V\le9(1-y)$ gives a cost
of at most $\frac{20}{3}\sqrt y(1-y)^2$.

## 3. One or both factors contracted in full

If both copies of $f$ send all slots to a single neighbor each,
the neighbors must be different since $i,j<2d$. Then $i=j=d+c_0$. For $c_0=0$ each of the
two assignments contributes $b^2$, since the coefficient in (2) is
one and only the component of $T$ of order $d$ can pair with $F$.
Their sum $2b^2$ cancels exactly against the subtraction in $C$.
When $d$ is odd this case is absent and $b=0$. **For $c_0>0$ the
two neighbors are still joined.** Here $R(i,i)=\binom id$ and
the two assignments together contribute the nonnegative term
$2A_k^2$ for each $k<d/2$.
We bound this residual sum below.

For exactly one such copy, take first the case $a=0$, $0<a'<d$.
Then $i=c_0+a'$, $j=d+c_0+(d-a')$, in particular $j>d$ and
$i<j$, or $k>l$. Contract the first $f$ into $g_l$ at cost
$A_l/\sqrt{\binom jd}$. The remaining $f$ acts as an $a'$-slot
flattening tensored with the identity on $c_0$ slots. Its norm is
at most $\sqrt{X/\binom d{a'}}$. Including (2), the cost is at most
$$
 v_k A_l\sqrt X\,R(i,j)\sqrt{\frac{\binom d{a'}}{\binom jd}}
 =v_k A_l\sqrt X\sqrt{\binom i{c_0}\binom{j-d}{c_0}} .          \tag{4}
$$
The equality follows by $i-c_0=a'$ and $j-d-c_0=d-a'$.
Both binomial tops are positive, and they sum to $i+j-d\ge d\ge5$.
Every binomial coefficient of positive order $n$ is at most $2^n/2$,
and for $n\ge3$ at most $3\cdot2^n/8$, by induction using Pascal's rule.
At least one top is at least three. Thus the square root in (4) is at
most $(\sqrt3/4)2^{3d/2-k-l}$.

There are four choices for the unsplit copy and its neighbor, each
having the same bound after relabeling. Their combined cost is at most
$$
 \sqrt3\,2^{3d/2}\sqrt X\sum_{k>l\ge1}2^{-k-l}v_k A_l .
$$
The bound per ordered split in the [full contraction estimate](STEIN_PRODUCT.md#3-full-contractions)
can retain the factor $2^{d-l/2-|a-b'|/2}/\sqrt8$.
Indeed the three binomial tops there sum to $2d-l-|a-b'|$ after
putting $k=l$ and ordering $a,b'$ by size. All three are positive,
so each binomial gains a factor $1/2$ over the full binomial sum.
At fixed $a+b'=d$ the sum of
$2^{-|a-b'|/2}$ over ordered pairs is at most
$1+2\sum_{r\ge1}2^{-r}=3$ for even $d$ and
$2\sum_{r\ge0}2^{-r-1/2}=2\sqrt2<3$ for odd $d$. Thus
$$
 A_l\le \frac{3l}{d\sqrt8}2^{d-l/2} X^{3/2}.
$$
In this combined cost use $\sum_{k>l}2^{-k}v_k\le 2^{-l}\sqrt{V/3}$.
The cost of one unsplit factor, including all four choices, is at most
$$
 \frac{3}{d\sqrt8}\,2^{5d/2}X^2\sqrt V\sum_{l\ge1} l\,2^{-5l/2}
 \le \frac{4}{5d\sqrt8}\,2^{5d/2}X^2\sqrt V ,
$$
since $2^{-5/2}<8/45$ and $\sum_{l\ge1}l(8/45)^l=360/1369<4/15$.
In the same units as before this costs at most
$$
 \frac{12}{5\sqrt8}\,d\,2^{-d/2}D_d^{3/4}y\sqrt{1-y}
 \le 6y\sqrt{1-y}.
$$
The coefficient decreases from $6$ at $d=5$ since the fourth power
of the ratio of successive values is at most $(6/5)^4(19/16)^3/4<1$.

It remains to charge the two unsplit factors when $c_0>0$. We have
$$
 2\sum_{1\le l<d/2}A_l^2
 \le\frac{18}{8d^2}4^d X^3\sum_{1\le l<d/2}l^2 2^{-l}.
$$
For $d=5,6$ the last sum is $3/2$, for $d=7$ it is $21/8$,
and for $d\ge8$ it is at most
the infinite sum $6$. In the stated units this costs at most
$$
 \frac{81}{4}2^{-d}D_d^{3/4}
 \left(\sum_{1\le l<d/2}l^2 2^{-l}\right)y^{3/2}(1-y)
 \le 8y^{3/2}(1-y).
$$
Indeed $2^{-d}D_d^{3/4}$ decreases, so it suffices to check the
three upper bounds at $d=5,7,8$.

### Combining the four costs

Use the tangents $\sqrt{1-y}\le1-y/2$ and $\sqrt y\le5y/4+1/5$.
The total is at most
$$
 \begin{aligned}
 &\left(\tfrac{16}3\sqrt{1-y}+\tfrac{20}3\sqrt y\right)(1-y)^2
       +6y\sqrt{1-y}+8y^{3/2}(1-y) \\
 &\quad\le\left(\tfrac{20}3+\tfrac{17}3y\right)(1-y)^2
       +6y(1-y/2)+8y(5y/4+1/5)(1-y) \\
 &\quad=\tfrac{20}3-y(1-11y+65y^2)/15\le\tfrac{20}3 .
 \end{aligned}
$$
The last inequality uses $11^2<4\cdot65$ and $y\ge0$.
This proves the bound for $C$ in (1). At the stated cutoff it
implies $C\le V/7$. The [summed comparison](STEIN_PRODUCT.md#1-the-target-moment)
gives the absolute deficit. The bound and its consequence extend to
countable positive-integer weighted chaos of total weight $d$ by
[joint approximation](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
and the [endpoint argument](STABILITY.md#all-orders-near-the-gaussian-law).
Only the constructive direction of the approximation is used here.
At fixed $d$, hypercontractivity bounds every fixed finite moment of
$F$ and $T$ uniformly along the approximants. In particular $F^2T^2$
is uniformly integrable, so $C$ passes to the limit along with $s,V$.
The exponential base 64 comes from the Wick triangle bound and the
binomial coefficient in (3). Neither step uses a sign assumption on the modes.

## 4. An obstruction to further decreasing the exponential base

The [independent-block calculation](BLOCK_CUMULANTS.md) also counts
a growing family of six-factor diagrams near the balanced pattern.
It obtains the polynomial correction in the worst-case ratio $C/V$.

The estimate $|C|\le P(d)D^d\sqrt{s}\,V$ with a fixed polynomial $P$
requires $D\ge125/27$. This remains true if one only asks for the
estimate at positive fourth cumulant below arbitrarily prescribed
positive thresholds depending on $d$.

### An exact maximum before normalization

**P+C, author only** · codex-8b2f · [#1076](https://github.com/agalatan/grothendieck-lean/issues/1076).
Here allow any $d\ge2$ in finite dimension. Write $H_d=\mathrm{He}_d(X)/\sqrt{d!}$
on one standard normal. Let $p_r=\|f\otimes_r f\|^2$,
$p_*=\max_{1\le r<d} p_r$. In particular $p_1$ equals the squared Hilbert–Schmidt
norm $\operatorname{tr}(A^2)$ of the [gradient matrix](KYFAN.md), by transposing the one-slot flattening.
Then
$$
 |C(F)|\le C(H_d)\,p_*^{3/2}
 \le C(H_d)\left(\frac{1+p_1}{2}\right)^{3/4}.
$$
Thus the maximum of the absolute **unscaled** mixed cumulant is attained
only by a single Wick power up to rotation and sign. This leaves the
maximum of $|C|/(\sqrt s\,V)$ open.

Use the [marked diagrams](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md#the-marked-diagrams)
on six labeled copies of $f$, now allowing edges between 1 and 2.
For edge counts $r_{ij}$ the coefficient is
$$
 \frac{(d!)^3}{\prod_{i<j}r_{ij}!}\frac{r_{34}r_{56}}{d^2}.
$$
The two derivative pairs each mark one edge. Centering removes the diagrams
where either marked pair is isolated. The remaining disconnected terms
split as $\{1,2\}$ against both pairs, contributing $V$, or attach one
singleton to each pair in either order, contributing $2b^2$.
Thus exactly the connected graphs remain, with positive coefficients.
For $H_d$ each contraction is one. A cycle through the six vertices in
order with alternating multiplicities $d-1,1$ has positive weight.

Each connected graph has a perfect matching. Remove the endpoints of
a heaviest edge of multiplicity $R$. The four remaining vertices support
$d+R$ edges counting multiplicity. Without two disjoint edges their
support would be a star or triangle. A star has at most $d$ edges.
In a triangle case the fourth vertex sends all $d$ slots to the removed
endpoints, so $d\le2R$ and $d\le2(d-R)$. Equality disconnects those
three vertices. This is the matching argument of
[MATCHING](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md#choosing-a-matching-relative-to-the-absent-edge)
without the extra constraint on a specified edge.
Contract all edges within each matched pair. The three resulting tensors
have norms $\sqrt{p_r}$ for the three chosen multiplicities, each strictly
between zero and $d$. Contract two tensors along all shared indices and
apply Cauchy–Schwarz against the third. The resulting bound is $p_*^{3/2}$.

For the last inequality let $\xi=f\otimes f$ and let $U$ exchange $r$
slots between the two copies, so $p_r=\langle\xi,U\xi\rangle$.
Take a transposition $D$ in the first copy exchanging one swapped slot
and one unswapped slot. Since $D\xi=\xi$, orthogonal projection gives
$$
 p_r^2\le\|(I+D)U\xi/2\|^2=(1+\langle\xi,UDU\xi\rangle)/2=(1+p_1)/2.
$$
Indeed $UDU$ exchanges just one slot between copies.
If $p_1=1$, the trace-one matrix $A$ has rank one. All derivatives
orthogonal to its range vanish in $L^2$, hence identically. This leaves
only a normalized one-variable Hermite polynomial, as claimed.

The purity factor cannot be replaced by any function tending to zero
with $p_1$ in every fixed order. For $d=4$ and $Q=|X|^2$ on $n$ coordinates,
take
$$
 F_n=\frac{(Q-n)^2-4(Q-n)-2n}{\sqrt{8n(n+2)}},\qquad
 \tau_n=\frac{Q(Q-n-2)^2}{2n(n+2)} .
$$
The numerator is $\sum_i\mathrm{He}_4(X_i)+
2\sum_{i<j}\mathrm{He}_2(X_i)\mathrm{He}_2(X_j)$, giving the stated
normalization. Differentiation gives $\tau_n$ and symmetry gives $A=I/n$.
Since $(Q-n)/\sqrt{2n}$ tends to a standard normal $Z$ in moments by
independence, the pair tends in moments to $((Z^2-1)/\sqrt2,Z^2)$.
Thus $p_1\to0$ while $C(F_n)\to24$.

### Exact growth of the normalized Hermite example

In fact, along **all** orders,
$$
 \frac{C(H_d)}{\sqrt{s_d}\,V_d}
 \sim \frac{\sqrt5}{8\,3^{1/4}}\left(\frac{125}{27}\right)^d .
$$
Consequently even a prefactor tending to zero at this base is impossible.
Put $M_{r,d}=\mathbb E H_d^r$ for $r=4,6$. Here $\tau=H_{d-1}^2$.
Since $M_{6,d}=5\mathbb E[H_d^4\tau]$ by integration by parts,
Cauchy–Schwarz and Hölder give
$$
 M_{6,d}/25\le\mathbb E[H_d^2\tau^2]
 \le M_{6,d}^{1/3}M_{6,d-1}^{2/3}.
$$
The two bounds are asymptotic because $M_{6,d-1}/M_{6,d}\to1/125$.
Also $s_d=M_{4,d}-3$, $V_d=M_{4,d-1}-1\sim s_d/9$ and
$C(H_d)=\mathbb E[H_d^2\tau^2]+O(M_{4,d})$ by $b^2\le V_d$ and
$\mathbb E[H_d^2\tau]=M_{4,d}/3$.

For completeness the moment equivalent behind these limits is
$$
 M_{r,d}\sim \sqrt2(2\pi d)^{-r/4}
       \left(\frac{r-1}{r-2}\right)^{(r-1)/2}(r-1)^{rd/2}.
$$
This is the even-power case of [Larsson-Cohn's asymptotics](SOURCES.md#literature-used-for-orientation).
Here is a direct count. Place independent Poisson variables of mean
$d/(r-1)$ on the edges of the complete graph on $r$ vertices, and let
$D$ be the vector of their incident sums. The Wick pairing count gives
$$
 M_{r,d}=(d!)^{r/2} e^{rd/2} ((r-1)/d)^{rd/2}
              \Pr(D=d\mathbf1).
$$
By Fourier inversion the probability is the normalized torus integral of
$$
 \exp\left\{\frac d{r-1}\sum_{i<j}(e^{i(t_i+t_j)}-1)
                  -id\sum_i t_i\right\}.
$$
Its modulus is exponentially small off any fixed neighborhoods of
$0$ and $\pi\mathbf1$, since all pair sums must vanish modulo $2\pi$
for modulus one. The neighborhoods contribute equally by evenness of $rd$.
With $t=u/\sqrt d$ near zero, the linear terms cancel and the integrand
tends to $\exp(-u^\top B u/2)$ where $B$ has diagonal one and
off-diagonal $1/(r-1)$. The local bound $1-\cos z\ge c z^2$ for some
$c>0$ gives integrable Gaussian domination because the eigenvalues are
$2$ and $(r-2)/(r-1)$ with multiplicities one and $r-1$.
Thus the probability is asymptotic to $2(2\pi d)^{-r/2}/\sqrt{\det B}$.
Stirling's formula gives the displayed moment equivalent. Substitution
into the squeeze yields the claimed ratio, whose leading coefficient
has fourth power $25/(3\cdot8^4)$.

For any $0<\lambda<1$, mixing $\sqrt\lambda F$ with a fresh independent
normal of variance $1-\lambda$ and weight $d$ sends $T$ to $\lambda T$.
Thus $(s,V,C)$ becomes $(\lambda^2s,\lambda^2V,\lambda^3 C)$, leaving
the ratio unchanged. This [limit](LIMITS.md) is available in ordinary chaos too.
Replace the normal by a normalized sum of independent products of
$d$ new normals on disjoint blocks. Its normalized gradient energy
is a sample average of independent mean-one variables and converges
in $L^2$ to one. The central limit theorem and hypercontractivity
at fixed $d$ give joint convergence of all the required moments.
Choose $\lambda$ small enough to lie strictly below the prescribed
threshold before taking this limit.

Conversely **on $s\ge1$ this base is sharp**. In fact hypercontractivity
from $L^4$ to $L^6$ at correlation $\rho=\sqrt{3/5}$ gives
$$
 \|F\|_6\le \rho^{-d}\|F\|_4,\qquad
 \|\sqrt\tau\|_6\le\rho^{1-d}\|\sqrt\tau\|_4 .
$$
For the second inequality average the gradient vector by the Mehler formula. Each coordinate has order $d-1$, and the norm of the average is
bounded by the average norm. Thus
$$
 \mathbb E[F^2\tau^2]\le (5/3)^{3d-2}\sqrt{3+s}\,(1+V).
$$
We have $-3V\le C\le\mathbb E[F^2\tau^2]$ by $b^2\le V$ and
$\mathbb E[F^2\tau]=1+s/3$. For $s\ge1$ use $V\ge s/9$ to obtain
$|C|\le(36/5)(125/27)^d\sqrt{s}\,V$.

The [spread criterion](SPREAD.md) instead controls a signed sum without imposing a small upper bound on this ratio.
