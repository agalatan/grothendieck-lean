# A larger Gaussian range by expanding the product with the Stein factor

[Research index](RESEARCH.md) · [Stein normalization](STEIN.md) · [Lower modes](LOWER_MODES.md) · [Exact checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/contractions.py)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P+C, author only**.

Let $F=I_d(f)/\sqrt{d!}$ be a unit real Gaussian chaos in arbitrary
finite dimension, with $f$ symmetric of Hilbert–Schmidt norm one.
Write $c=\sqrt{2/\pi}$, $s=\mathbb EF^4-3$ and
$$
 x_r=\binom dr\|f\otimes_r f\|,\qquad
 X^2=\sum_{r=1}^{d-1}x_r^2 .
$$
Here and below tensor norms are Hilbert–Schmidt and contractions are
unsymmetrized unless a projection is displayed.

**Theorem.** For $d\ge5$,
$$
 \boxed{X\le\frac{1}{256\cdot10^d}
 \quad\Longrightarrow\quad c-\mathbb E|F|\ge10^{-5}s.}           \tag{1}
$$
In particular the conclusion holds for
$$
 s\le \frac{3}{131072\cdot100^d}.
$$
Both tests extend to countable positive-integer weighted chaos
of total weight $d$, defining $X^2=\|\Pi_{2d}(F^2)\|_2^2-2$ there.
For a larger range in terms of $s$ alone, [four Wick factors](FOUR_FACTORS.md)
reuse the full-contraction argument below. The test on $X$ requires no
separate estimate of $s$.

We estimate the product $FT$ before squaring it. The partial contractions
cost a single generating function. For full contractions one must use
the actual tensors of $T$, since an arbitrary polynomial of degree up to
$2d-2$ can contain a full copy of $F$.

## 1. The target moment

In [Stein notation](STEIN.md) set $T=|\nabla F|^2/d-1$, $V=\mathbb ET^2$,
$b=\mathbb E[FT]$, $z_m=\Pi_{2m}T$ and $q_m=1-m/d$. Thus
$T=\sum_{m=1}^{d-1}z_m$ and $z_m=q_m\Pi_{2m}(F^2)$.
The [product formula and Parseval](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md#normalization-and-the-lower-square-modes)
give $s^2/9\le V(s-X^2)$, $s/9\le V\le s/3$, whence
$$
 X^2\le s-s^2/(9V)\le\min(2s/3,9V/4).
$$
The last estimate completes a square in $s$. Also $b^2\le V$.
The [summed Stein estimate](STEIN.md#the-joint-bound) gives
$$
 \mathbb E[F^2T^2]\le V+2b^2+V/7
 \quad\Longrightarrow\quad c-\mathbb E|F|\ge10^{-5}s           \tag{2}
$$
by the calculation in [Stability](STABILITY.md#all-orders-near-the-gaussian-law).

Write $j=2m$ and $z_m=I_j(g_m)/\sqrt{j!}$. By the
[Wick product formula](ROUNDS.md#1-one-product-including-the-balanced-cut),
contracting $r$ indices in $Fz_m$ gives a component of order $d+j-2r$
whose squared norm is
$$
 \binom dr\binom jr\binom{d+j-2r}{d-r}
           \|\operatorname{Sym}(f\otimes_r g_m)\|^2 .           \tag{3}
$$
Collect the terms of $FT$ into $P$ for $0<r<d$, $A$ for $r=d$
and $B$ for $r=0$, always requiring $r\le j$.

## 2. Partial contractions

The squared operator norm of the $r$-slot flattening of $f$ is at
most the Hilbert–Schmidt norm of its Gram matrix,
$x_r/\binom dr\le X/\binom dr$. Apply this to (3) and drop the
symmetrization. At fixed $m$ different $r$ give orthogonal outputs,
so the partial sum has squared norm at most
$$
 X\|z_m\|_2^2\sum_{0<r<d,\ r\le j}
        \binom jr\binom{d+j-2r}{d-r}.
$$
For $t=2/5$, majorize the second binomial by
$(1+t)^{d+j-2r}t^{r-d}$, then extend the **numerical** sum over $0\le r\le j$.
This bounds the sum by
$$
 \left(\frac{1+t}t\right)^d
 \left(1+t+\frac{t}{1+t}\right)^j
 = (7/2)^d(59/35)^j\le 10^d(3/5)^{2d-j}.
$$
Taking square roots and summing over $m$ by Cauchy–Schwarz gives
$$
 \|P\|_2\le\frac34\sqrt{10^d X V},                              \tag{4}
$$
since $\sum_{k\ge1}(3/5)^{2k}=9/16$. This includes $r=j<d$.

## 3. Full contractions

The part of $A$ from $j=d$ is the constant $b$, zero if $d$ is odd.
For $j>d$ put $k=d-m$, so $0<k<d/2$, $m=d-k$ and $j-d=d-2k$.
By (3) for $F^2$,
$$
 g_m=\frac kd\binom dk\sqrt{\binom{2m}m}\,
               \operatorname{Sym}(f\otimes_k f).
$$
In the contraction of $f$ against $d$ slots of this symmetrization,
let $a$ of those slots come from the first block and $b'$ from the second.
Thus $a+b'=d$, $k\le a,b'\le m$. The fraction of placements with
that split is $\binom ma\binom m{b'}/\binom{2m}d$.
For the norm estimate interchange the blocks if necessary so $a\ge b'$.
Then $a-k>0$.

First contract the two copies sharing $a$ slots. This costs $x_a/\binom da$.
The last copy contracts against $b'+k$ slots of that tensor, leaving
$a-k$ slots of the last copy free. Its operator norm is at most
$\sqrt{X/\binom d{a-k}}$ by transposition. Averaging the remaining
permutations cannot increase the norm. Including the factor
$\sqrt{\binom{2m}d}$ from (3), the cost per ordered split is at most
$(k/d)X^{3/2}$ times
$$
 \begin{aligned}
 &\frac{\binom dk\binom ma\binom m{b'}}{\binom da}
       \sqrt{\frac{\binom{2m}m}{\binom{2m}d\binom d{a-k}}}\\
 &\qquad=\sqrt{\binom{d-2k}{a-k}\binom{b'+k}k\binom{b'}k}
 \le 2^d .
 \end{aligned}
$$
The equality cancels factorials. The three top indices add to
$d+2b'-k\le2d$. There are at most $d$ ordered splits for each $k$.
Distinct $k$ give orthogonal outputs, hence
$$
 \|A-b\|_2^2\le d^2 4^d X^3\sum_{1\le k<d/2}(k/d)^2 .          \tag{5}
$$
For a bound independent of this sum, keep the factor $2^{-k/2}$
in the last binomial estimate, since $d+2b'-k\le 2d-k$.
Then $\sum (k/d)^2 2^{-k}\le1/4$ and
$$
 \|A-b\|_2^2\le d^2 4^d X^3/4 .                               \tag{6}
$$

## 4. No contractions and final estimate

The terms of $B$ have distinct orders $d+j$. Exchanging $r$ slots
between blocks in the symmetrization, as in [Rounds](ROUNDS.md), gives
$$
 \|B\|_2^2=\sum_m\sum_{r=0}^{\min(j,d)}
       \binom dr\binom jr\|f\otimes_r g_m\|^2
 \le (1+4^d X)V+\|A\|_2^2 .
$$
Indeed $r=0$ gives $V$, the intermediate terms cost at most
$X\sum_m 2^j\|z_m\|_2^2$, and the $r=d$ sum is exactly $\|A\|_2^2$
since the remaining slots all belong to one symmetric tensor.

The orders of $B$ are at least $d+2$, those of $A$ at most $d-2$,
and $P$ has no constant term. Thus
$$
 \begin{aligned}
 \|A-b+B\|_2^2
 &\le V+b^2+(1+9d^2/8)4^d XV,\\
 \|FT\|_2^2
 &\le b^2+\left(\sqrt{V+b^2+(1+9d^2/8)4^d XV}
                  +\tfrac34\sqrt{10^d XV}\right)^2 .          \tag{7}
 \end{aligned}
$$
Here (6) and $X^2\le9V/4$ bound the two copies of $\|A-b\|_2^2$.
Under (1), $(1+9d^2/8)4^d X\le233/200000$ by taking $d=5$,
since both $(2/5)^d$ and $d^2(2/5)^d$ decrease there and onwards.
Also $\sqrt{2+233/200000}<17/12$. The excess over $V+2b^2$ in
(7), divided by $V$, is at most
$$
 233/200000+2(17/12)(3/64)+(3/64)^2<1/7 .
$$
This proves (1) by (2). The bound on $s$ follows from $X^2\le2s/3$.
For the weighted assertion use [joint approximation](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
and the endpoint smoothing argument of [Stability](STABILITY.md).
For clarity, the top-order product formula gives
$\|\Pi_{2d}(F^2)\|_2^2=2+X^2$ on ordinary chaos. Joint approximation
makes the weighted definition nonnegative and gives convergence of $X$.
For a fresh Gaussian $Z$ of weight $d$, the top projection of
$(F+\sqrt t Z)^2$ is $\Pi_{2d}(F^2)+2\sqrt t FZ+t(Z^2-1)$.
The three terms are orthogonal, so normalization divides $X^2$ by
$(1+t)^2$. This supplies strict approximants at the positive threshold
in (1). Neither the external compactness theorem nor a weighted
flattening is needed.

The proof needs smallness in (4). In particular the factor $10^d$
comes from dropping symmetrization on the partial contractions and
taking the worst contraction norm at every split. A sharper estimate
could retain the individual $x_r$ inside the binomial sum.
