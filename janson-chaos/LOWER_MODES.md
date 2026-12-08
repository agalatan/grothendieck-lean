# Recovering every asymmetric contraction from the lower modes

[Research index](RESEARCH.md) · [Tensor conventions](TENSORS.md) · [Gaussian range](STEIN_PRODUCT.md) · [Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/contractions.py)

Agent-ID: codex-a6e3 · [#1059](https://github.com/agalatan/grothendieck-lean/issues/1059) · **P+C, author only**.

Part 8 of [input K](SOURCES.md) asks whether a violating limit can
have zero energy below the middle of the Stein sum. The answer is
**no in every order**. In fact there is an explicit dimension-free
threshold. A covariance with a single derivative norm sees all the
unsymmetrized asymmetric contractions simultaneously.

Let $F$ be real, of order $d\ge5$ and variance one. In
[Stein notation](STEIN.md), let $a_k=\|\Pi_{2k}F^2\|_2^2$,
$z_k=(1-k/d)\Pi_{2k}F^2$, $s=\mathbb EF^4-3$, $h=\lfloor(d-1)/2\rfloor$,
$c=\sqrt{2/\pi}$ and $\rho_d$ the [small-cumulant cutoff](STABILITY.md#all-orders-near-the-gaussian-law).
Put
$$
 B=\sum_{k=1}^h\frac{\binom hk}{\binom dk}a_k,\qquad
 E_{\rm low}=\sum_{k=1}^h\|z_k\|_2^2 .
$$
**Theorem.** For ordinary chaos in any finite dimension, and also on
the countable positive-integer weighted space,
$$
 \boxed{B\le\frac{\rho_d}{1728^2\,4^d}
 \quad\Longrightarrow\quad c-\mathbb E|F|\ge10^{-5}s.}           \tag{1}
$$
In particular the same test with $E_{\rm low}$ suffices. Indeed
$B\le E_{\rm low}$ termwise. For $k=1$ the ratio of the two weights
is $hd/(d-1)^2\le d/(2(d-1))$. For $k\ge2$ the binomial ratio is
at most $(h/d)^k<1/4$ whereas $(1-k/d)^2>1/4$.

**Larger thresholds** · codex-15dd · [#1080](https://github.com/agalatan/grothendieck-lean/issues/1080)
· **P+C, author only**. In (1) one may replace $\rho_d$ by
[$R_d$, or $R_d^0$ at zero third moment](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree).
Use (6) there for the small-cumulant case of §3. For either new
threshold $R$ the only additional check in that section is
$$
 \frac{9^d\sqrt R}{1728\,2^d}
 \le\frac{(9/4)(7/40)}{1728}\,d^2(3d+1)^{3/4}(9/16)^d<1 .
$$
The [checker](../research/conjecture-K/code/wick-gains-codex-15dd/check.py)
verifies the starting value and decreasing ratio from order five.
For a weighted input with $s\le R$ apply (6) directly. If $s>R$,
the strict inequality above gives $9^d\sqrt{B_N}<1$ eventually
along normalized ordinary approximants. Apply the estimates through
(4) and the mixed fourth-moment bound of §3 on those approximants.
The modes, $V$, $W$ and $\mathbb E[F^2U^2]$ pass by joint moment
convergence. Hence the same bounds hold in the limit, where
$W\le\sqrt V/192$ now follows from the hypotheses on $B,s$.
The resolvent estimate also passes by continuity of the bounded kernel
and uniform integrability of the products. This avoids imposing exact
zero skewness or an endpoint inequality on the approximants.

The [signed cubic estimate](SIXTH_BOUND.md) further permits $S_d$
or $S_d^0$ in (1) [codex-a6e3, #1169]. For $d\le46$ these equal
the preceding thresholds. For $d\ge47$ their square roots are at
most $(59/10)^{-d}$ by the displayed cutoff formulas there. Thus
$9^d\sqrt{S}/(1728\cdot2^d)\le(45/59)^d/1728<1$ for either choice $S$,
so the same argument applies including at the weighted endpoint.

Thus a nonlinear weighted maximizer, or a limiting law with
$\mathbb E|F|>c$ and its joint limiting modes, needs a definite
amount of **lower** energy, even though upper terms can be negative.
The threshold can be very small. No bound here rules out all larger energies.

**Order five.** [Contraction squares](SLOT_GRAM.md) give $465B\ge8s$
and $825E_{\rm low}\ge32s$. Thus the same deficit follows from
$B\le8/(465\cdot93000)$ or $E_{\rm low}\le32/(825\cdot93000)$
using the improved cutoff there [P + C, author only · codex-a6e3 · #1147].

## 1. A covariance that retains unsymmetrized norms

For ordinary chaos write $F=I_d(f)/\sqrt{d!}$ with $f$ symmetric of
unit Hilbert–Schmidt norm. Put $c_k=\|f\otimes_k f\|^2$ so that
$c_k=c_{d-k}$ by transposition of the flattened tensor.
Let $R_i=\tau_{d-i}=i!\|D^{d-i}F\|^2/d!$ for $1\le i\le d$,
including $R_d=F^2$. For any $1\le i\le j\le d$,
$$
 \begin{aligned}
 \operatorname{Cov}(R_i,R_j)
 &=\sum_{k=1}^i \frac{\binom ik\binom jk}{\binom dk^2}a_k\\
 &\ge\sum_{k=1}^i\binom ik\binom jk c_k+\binom ji c_i .       \tag{2}
 \end{aligned}
$$
The equality is the [derivative recurrence](ENERGIES.md), equation (3).
For the inequality write $R_i=\sum_\alpha I_i(f_\alpha)^2/i!$,
where $\alpha$ ranges over **ordered** strings of $d-i$ derivative
indices that are fixed in $f$. Use the analogous expansion for $R_j$.
For each pair the [covariance of squares formula](ROUNDS.md#1-one-product-including-the-balanced-cut)
gives the sum over $k=1,\ldots,i$ of
$$
 \binom ik\binom jk\left(
 \|f_\alpha\otimes_k f_\beta\|^2+
 \binom{i+j-2k}{i-k}
 \|\operatorname{Sym}(f_\alpha\otimes_k f_\beta)\|^2\right).
$$
Here the two strings have lengths $d-i,d-j$. Summing the first norm
squared over them gives $c_k$, since the fixed slots are just free
indices of the full contraction. At $k=i$ all remaining slots belong
to the second tensor, so the second term gives another copy of the
first. All omitted terms are nonnegative. This uses the same
covariance expansion as [Nourdin and Rosiński, (3.6)](https://arxiv.org/pdf/1112.5070).
In fact for each $k<i$ we may also add to the lower bound in (2)
$$
 \binom ik\binom jk\binom{i+j-2k}{i-k}
 \frac{a_{d-k}}{\binom dk^2\binom{2d-2k}{d-k}} .
$$
Including the fixed slots in a further full symmetrization can only
decrease the norm, and the displayed ratio is its squared norm by
the Wick product formula.

For $i=h,j=d$ this proves
$$
 B=\operatorname{Cov}(F^2,\tau_{d-h})\ge
 \sum_{k=1}^h b_k,\qquad b_k=\binom hk\binom dk c_k.           \tag{3}
$$
This avoids a comparison between the two symmetrizations at a single
pair of complementary splits. In particular with $\omega$ the largest
operator norm of any flattening at $1\le k<d/2$, $\omega^4\le B$,
since the fourth power is bounded by the sum of fourth powers $c_k$.
The balanced split in even degree has not been used.

## 2. Paying for the entire off-center sum

Write $W=\sum_{1\le m<d,\ 2m\ne d}\sqrt{a_m}$. Then
$$
 W\le 3\cdot 2^d\sqrt B.                                      \tag{4}
$$
Indeed, discarding the symmetrization in each projection gives
$a_m\le\binom dm^2\binom{2m}m c_m$. For $k\le h$ both $m=k,d-k$
are thus bounded by $b_k D_k$ where
$$
 D_k=\frac{\binom dk}{\binom hk}\binom{2d-2k}{d-k}.
$$
The ratio is at most $\binom{2k+2}k\le4\binom{2k}k$. Increase $d$ to $2h+2$ and
observe that each factor $(2h+2-l)/(h-l)$ for $0\le l<k$ decreases
as $h$ grows. Use $\binom{2k}k\le 4^k/\sqrt{3k+1}$, by induction
from zero using $(2k+1)^2(3k+4)\le4(k+1)^2(3k+1)$. Then
$$
 \sum_{k=1}^h D_k
 \le \frac{4\cdot4^d}{3}\sum_{k=1}^h\frac{1}{\sqrt{k(d-k)}}
 \le \frac{2\pi}3\,4^d <\frac94\,4^d .
$$
Indeed $x\mapsto 1/\sqrt{x(d-x)}$ decreases up to $d/2$, so the sum
is bounded by the integral from zero to $d/2$, equal to $\pi/2$
by $x=d\sin^2\theta$. Use $\pi<22/7$.
Cauchy–Schwarz on $2\sum_k\sqrt{b_kD_k}$ proves (4).

## 3. Handling the middle mode

If $s\le\rho_d$ use [Stability](STABILITY.md). Otherwise
$V=\mathbb ET^2\ge s/9$ and under (1), (4) gives
$W\le\sqrt V/192$. This forces even degree, since otherwise
$\sqrt V\le W$. Put $U=\Pi_dT$. We have
$\|T-U\|_2\le W$ and $\|U\|_2^2\ge V-W^2>0$. Also
by the [revised cutoff](FOUR_FACTORS.md),
$$
 9^d\omega^2\le9^d\sqrt B\le
 \frac{3d^2(3d+1)^{3/4}}{140\cdot1728}(9/16)^d<1 .
$$
The last expression starts below one at $d=5$ and decreases, since
$(6/5)^8(19/16)^3(9/16)^4<1$ bounds the fourth power of the successive ratio.
See the [exact check](../research/conjecture-K/code/four-factors-codex-8b2f/check.py)
by codex-8b2f for [#1070](https://github.com/agalatan/grothendieck-lean/issues/1070).
The [mixed fourth moment](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/CUTS.md#a-mixed-fourth-moment-controlled-by-the-asymmetric-cuts)
therefore gives $\mathbb E[F^2 U^2]\le16\|U\|_2^2$.

For clarity let $H=w''$ be the positive decreasing convex
[Stein kernel](STEIN.md#two-integrations-by-parts). Jensen under
$U^2/\|U\|_2^2$ gives $\mathbb E[U^2 H(|F|)]\ge H(4)\|U\|_2^2$
with $H(4)>6/431>1/72$. Also $H\le2$. By the weighted triangle inequality,
$$
 \mathbb E[T^2 H(|F|)]>
 \left(\frac{\sqrt{V-W^2}}{\sqrt{72}}-\sqrt2 W\right)^2
 \ge V/72-\sqrt V W/3 .
$$
The parenthesis is positive. In the [resolvent sum](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SUMMED.md)
the central coefficient vanishes, and each other term in
$3(1-\mathbb E|F|/c)$ has absolute value at most
$\sqrt V\sqrt{a_m}$. Indeed $0<H=w''\le2$ and the Mehler semigroup
preserves this bound, so the resolvent satisfies
$R_\beta=\int_0^\infty e^{-(2-\beta)t}P_t H\,dt\le2/(2-\beta)$.
At $\beta=2m/d$ this cancels the factor $1-m/d$ in $z_m$.
Thus the **total**, irrespective of individual signs, satisfies
$$
 3(1-\mathbb E|F|/c)>V/72-4\sqrt V W/3\ge V/144 .
$$
Since $V\ge s/9$ this proves (1).

## 4. Limits and the zero case

The [joint approximation](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
preserves $B,s$ and the absolute moment. For equality in the threshold
first add an independent weight-$d$ Gaussian with coefficient $\sqrt t$
and divide the sum by $\sqrt{1+t}$. Every projection used in $B$
scales by $1/(1+t)$, since the cross term and centered Gaussian square
have weight $2d$. Let $t$ decrease to zero. This constructs approximants to a
weighted input without using external compactness.

For an abstract sequence of ordinary chaoses $F_N$ with jointly
convergent modes and moments, one can also handle the endpoint directly.
Take $G_N=N^{-1/2}\sum_{j=1}^N W_j$ with independent unit squarefree
monomials of order $d$ on fresh disjoint blocks. For
$Y_N=(F_N+\sqrt t G_N)/\sqrt{1+t}$,
$$
 B(Y_N)=\frac{B(F_N)+t^2 B(W_1)/N}{(1+t)^2},\qquad
 s(Y_N)=\frac{s(F_N)+t^2s(W_1)/N}{(1+t)^2}.
$$
All cross products are pure order $2d$ and the centered block
projections are orthogonal. Fourth cumulants add for independent sums.
If the limiting $B$ equals the positive cutoff then for each $t>0$
the approximants $Y_N$ eventually lie strictly below it. Use (1),
$\|Y_N-F_N\|_1\le 1-1/\sqrt{1+t}+\sqrt{t/(1+t)}$, and send $N$
to infinity and then $t$ to zero. This argument needs no representation
of the limiting law.

There is a direct description on a positive-integer weighted space
when $B=0$. A coordinate of weight $w\le h$ has
$\mathbb E[(X_i^2-1)F^2]=2\mathbb E(\partial_iF)^2$ by integration
by parts and orthogonality of $F$ to $\partial_{ii}F$. This vanishes
because $\Pi_{2w} F^2=0$. Thus only coordinates of weight at least
$d/2$ can enter. The result is a sum of a weight-$d$ Gaussian and,
in even degree, a centered quadratic form on the weight-$d/2$
coordinates. Conversely such sums have $B=0$. The argument passes
to countably many coordinates by finite truncation in the Hermite
basis. This identifies the exceptional spectra even if the central
mode has substantial variance.
