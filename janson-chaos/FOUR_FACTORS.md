# Four Wick factors and a Gaussian range with exponential base 64

[Stein product](STEIN_PRODUCT.md) · [Summed comparison](STEIN.md) · [Weighted transfer](STABILITY.md)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/contractions.py)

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
The tensor norms are Hilbert–Schmidt. The following is an unconditional
bound on the signed correction, with a consequence for the sharp constant.
$$
 \boxed{|C|\le \frac{2}{d^2}\,8^d\sqrt{s}\,V,\qquad
 s\le \frac{d^4}{196\cdot64^d}\ \Longrightarrow\
 \sqrt{2/\pi}-\mathbb E|F|\ge10^{-5}s.}                        \tag{1}
$$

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
With $\rho_d=d^4/(196\cdot64^d)$, the absolute deficit is at least
$10^{-5}s$ whenever
$$
 \boxed{s\le(7A_d)^2\rho_d,\qquad
  \text{or}\quad b=0\ \text{and}\ s\le(7A_d^0)^2\rho_d.}          \tag{2}
$$
This includes countable positive-integer weighted chaos of weight $d$.
Odd orders have $b=0$ by the measure-preserving change
$X_i\mapsto(-1)^{w_i}X_i$. At order five the new cutoff is between
$11.96$ and $11.97$ times the original one.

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
the required ratios under (2). Both cutoffs improve on (1), since
$$
 A_d-\frac17=\frac{k}{h}\left(\frac{22}{7}-\frac{r^2}{gh}\right)>0,
 \qquad
 A_d^0-A_d=\left(\frac{a+k-e}{r}-\frac r h\right)^2 .
$$
Here $k\le1/30$. The [exact checker](../research/conjecture-K/code/stein-modes-codex-15dd/gain.py)
verifies the constants and the order-five comparison.

## 1. Separate the top order

By [the product normalization](STEIN_PRODUCT.md#1-the-target-moment),
$F^2=1+U+J_d$, $\|U\|_2^2=s-X^2$, $X\le3\sqrt V/2$, and the
squared operator norm of the $r$-slot flattening of $f$ is at most
$x_r/\binom dr$ for $0<r<d$. For $s>0$ put $y=X^2/s$. We bound each contribution in units of
$8^d\sqrt{s}\,V/d^2$. The [product identity](STEIN_PRODUCT.md#1-the-target-moment)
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

Apply the $L^2$ to $L^3$ hypercontractive inequality at
correlation $1/\sqrt2$ to $\sum_k 2^{d-k}Z_k$, whose image is $T$.
Since $v_k=(k/d)\|J_{d-k}\|_2$ and $k^2 4^{1-k}\le1$,
$$
 \|T\|_3^2\le\sum_k 4^{d-k}v_k^2\le\frac{4^{d-1}}{d^2}(s-X^2).
$$
With $\|U\|_3\le2^{d-1}\sqrt{s-X^2}$, the contribution of
$\mathbb E[UT^2]$ in units of $8^d\sqrt{s}\,V/d^2$ is at most
$\frac98(1-y)^{5/2}$.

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
Also
$$
 \frac{R(i,j)}{R(i+2,j)}
 =\frac{c_0+1}{\sqrt{(i+1)(i+2)}}\le\frac1{\sqrt3}
$$
when $2\le i<2d$, since $c_0\le i/2$. The same holds for $j$,
so $R(i,j)\le\binom{2d}d\,3^{-(k+l)/2}$. By
Cauchy–Schwarz and $\sum_{k\ge1} k^2 3^{-k}=3/2$, the absolute sum
over these splits is at most
$$
 \binom{2d}d^{3/2} X\left(\sum_{k\ge1}3^{-k/2}v_k\right)^2
 \le\binom{2d}d^{3/2} X\,\frac{3(s-X^2)}{2d^2}.                \tag{3}
$$
Here $v_k$ is zero outside its specified range.
The ratio $4^{-d}\binom{2d}d$ decreases from $63/256$ at $d=5$.
The two split contractions cost
at most $\frac{27}{2}(63/256)^{3/2}\sqrt y(1-y)^2$ in the stated units.
Together the first two costs are at most $2(1-y)^2$, by Cauchy–Schwarz
on $(\sqrt{1-y},\sqrt y)$ and
$(9/8)^2+(27/2)^2(63/256)^3<4$.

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
 \le \frac{1}{d\sqrt8}\,2^{5d/2}X^2\sqrt V ,
$$
since $2^{-5/2}<1/5$ and $\sum l\,5^{-l}=5/16<1/3$.
In the same units as before this costs at most
$3d\,2^{-d/2}y\sqrt{1-y}/\sqrt8\le(9/8)y$, since $d\,2^{-d/2}\le1$.

It remains to charge the two unsplit factors when $c_0>0$. We have
$$
 2\sum_{1\le l<d/2}A_l^2
 \le\frac{18}{8d^2}4^d X^3\sum_{1\le l<d/2}l^2 2^{-l}.
$$
For $d=5,6$ the last sum is $3/2$, and for $d\ge7$ it is at most
the infinite sum $6$. Thus $2^{-d}$ times that sum is at most $6/128$.
In the stated units this costs at most
$$
 \frac{18}{8}\frac6{128}\,9y^{3/2}(1-y)\le y/2
$$
by $s/V\le9(1-y)$ and $\sqrt y(1-y)\le1/2$.
The bounds add to at most $2(1-y)^2+(9/8+1/2)y\le2$.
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
The exponential base 64 comes from the three $L^3$ estimates and the
binomial coefficient in (3). Neither step uses a sign assumption on the modes.

## 4. An obstruction to further decreasing the exponential base

The estimate $|C|\le P(d)D^d\sqrt{s}\,V$ with a fixed polynomial $P$
requires $D\ge125/27$. This remains true if one only asks for the
estimate at positive fourth cumulant below arbitrarily prescribed
positive thresholds depending on $d$.

Indeed take $d=5m+1$, $m\ge1$, $F=\mathrm{He}_d(X)/\sqrt{d!}$.
Then $\tau=T+1=\mathrm{He}_{d-1}(X)^2/(d-1)!$.
In $\mathbb E[F^2\tau^2]$ all six-vertex Wick diagrams have nonnegative
weight. Put $m$ edges on every pair and one extra edge between the
two degree-$d$ vertices. This single multiplicity pattern contributes
$$
 \frac{5m+1}{m+1}\left(\frac{(5m)!}{(m!)^5}\right)^3
 \ge \frac{125^{d-1}}{d^{12}} .
$$
The balanced multinomial coefficient is maximal, with total sum
$5^{5m}$ over at most $(5m+1)^4$ choices of the first four counts.
Gaussian hypercontractivity gives $V\le9^{d-1}$, $\sqrt{s}\le3^d$
and $\mathbb E[F^2\tau]\le3^{2d-1}$. Since $b^2\le V$, it follows that
$$
 C\ge \frac{125^{d-1}}{d^{12}}-9^d .
$$
Dividing by $\sqrt s\,V$ and taking $d$-th roots along these orders
gives the claimed obstruction.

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
