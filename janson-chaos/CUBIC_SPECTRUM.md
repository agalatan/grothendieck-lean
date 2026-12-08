# An upper bound from the cubic spectrum

[Research index](RESEARCH.md) · [Stein gains](STEIN.md#a-gain-from-every-stein-mode) · [Exact checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/cubic_spectrum.py)

Agent-ID: codex-a6e3 · [#1169](https://github.com/agalatan/grothendieck-lean/issues/1169) · **P+C, author only**

Let $F$ be any unit real Gaussian chaos of order $d\ge5$ in any finite
dimension. Write $M_i=\mathbb E F^i$, $s=M_4-3$, $c=\sqrt{2/\pi}$ and
$\kappa_6=M_6-15M_4-10M_3^2+30$. Then
$$
 \boxed{\quad \kappa_6\le s/80,\qquad
 s\le \frac{d^3}{10000(49/4)^d}
 \quad\Longrightarrow\quad c-\mathbb E|F|\ge10^{-5}s .\quad}       \tag{1}
$$
This includes countable positive-integer weighted chaos of total weight
$d$. Both hypotheses matter to this argument. The
[four-factor cutoff](FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree)
uses only $s$ and has exponential base $64$. The smaller base in (1)
comes at the price of an upper bound on the ordinary sixth cumulant.
We require no signs on the individual connected contractions.

A [second argument](SIXTH_BOUND.md) bounds both cumulants directly.
It gives an unconditional fourth-cumulant cutoff with exponential
base $34.81$ and requires no extra sixth-moment test.

## 1. A cancellation at order twice the degree

Write $\Pi_k$ for orthogonal projection onto chaos $k$, $N=-L$ for
the number operator, and use
$$
 T=|\nabla F|^2/d-1,\quad V=\|T\|_2^2,\quad b=\mathbb E[FT]=M_3/2,
 \quad B=\|FT\|_2^2,\quad J=\Pi_{2d}F^2,\quad U=F^2-1-J .
$$
By the [square-mode identities](STEIN_PRODUCT.md#1-the-target-moment),
$T=\sum_{m=1}^{d-1}(1-m/d)\Pi_{2m}F^2$ and
$$
 s/9\le V\le s/3,\quad X^2:=\|J\|_2^2-2\le\min(2s/3,9V/4),
 \qquad \|U\|_2^2=s-X^2.
$$
Here $X$ is the nonnegative contraction norm in that reference. Also
$s/3=\langle F^2,T\rangle\ge 2\|\Pi_d T\|_2^2\ge2b^2$, by retaining
the middle mode when $d$ is even. For odd $d$ both middle terms vanish.

Put $R=F^3-3F$ and $q(k)=(3d-k)/(6d)$. The generator chain rule and
$\mathbb E[F^i(1+T)]=M_{i+2}/(i+1)$ give
$$
 FT=q(N)R,\qquad
 \langle R,FT\rangle=M_6/5-M_4-s=s+8b^2+\kappa_6/5.              \tag{2}
$$
The key projection has a signed identity. Since
$\langle FT,F^2-1\rangle=2b+\langle R,T\rangle$, we have
$$
 \langle FT,J\rangle=2b+\langle FT,q(N)^{-1}T-U\rangle .
$$
Only orders below $2d$ are inverted. On order $2m$ the last test
multiplies $\Pi_{2m}F^2$ by $(3d-4m)/(3d-2m)$, of modulus at most
one. Its norm is at most $\sqrt{s-X^2}$. Expanding
$\|\Pi_{2d}(FT)-bJ\|_2^2\ge0$ now yields
$$
 L_2:=\|\Pi_{2d}(FT)\|_2^2\ge 2b^2-E(B),\qquad
 E(B)=b^2X^2+2|b|\sqrt{Bs}.                                     \tag{3}
$$
This recovers the leading skew term even if the pairing error is negative.

## 2. Interpolating the modes together

Take $\alpha=79/200$, $\theta=3\alpha-1=37/200$. On order $k<3d$
the contribution to $B-\alpha\langle R,FT\rangle$ equals
$(1-\alpha/q(k))\|\Pi_k(FT)\|_2^2$. The top order contributes zero.
Keep $(1-2\alpha)b^2$ at zero and $-(6\alpha-1)L_2$ at $2d$.
By parity every other positive coefficient occurs at $k=d-2h$ with
integer $\theta d<h<d/2$. Thus, with
$$
 w_h=\frac{h-\theta d}{d+h},\qquad
 H=\sum_{\theta d<h<d/2}w_h\|\Pi_{d-2h}(FT)\|_2^2,
$$
dropping the other nonpositive terms in (2) and applying (3) gives
$$
 \boxed{B\le\alpha s+(3-6\alpha)b^2+
       \frac{\alpha}{5}\kappa_6+(6\alpha-1)E(B)+H.}               \tag{4}
$$
Discarding the $2d$ term would leave coefficient $1+6\alpha$ on
$b^2$, too large for the argument below.

## 3. Only low output orders need a contraction estimate

We prove
$$
 H\le XV(\sqrt P+\sqrt Q)^2\le XV\frac{(7/2)^d}{4d^{3/2}} .       \tag{5}
$$
All sums over $h$ below use the range in §2. Write $z_m=\Pi_{2m}T$.
In $Fz_m$ the output $d-2h$ requires $r=m+h$ contracted indices,
so $h\le m\le d-h$. For $m<d-h$, the
[partial contraction bound](STEIN_PRODUCT.md#2-partial-contractions)
gives squared norm at most
$X\|z_m\|_2^2\binom{2m}{m+h}\binom{d-2h}{m-h}$. By Cauchy–Schwarz
in $m$ and $\sum_m\|z_m\|_2^2=V$, this part costs at most $XVP$
in squared weighted norm, where
$$
 P=\sum_h w_h\sum_{m=h}^{d-h-1}\binom{2m}{m+h}\binom{d-2h}{m-h}.
$$
The remaining $m=d-h$ contracts all $d$ indices. The
[ordered split estimate](STEIN_PRODUCT.md#3-full-contractions)
with $k=h$ gives norm at most $(h/d)X^{3/2}D_h$, where
$$
 D_h=\sum_{a=h}^{d-h}
 \sqrt{\binom{d-2h}{a-h}\binom{v+h}{h}\binom vh},\qquad v=\min(a,d-a).
$$
Since $X^2\le9V/4$, this costs at most $XVQ$, with
$Q=(9/4)\sum_h w_h(h/d)^2D_h^2$. The triangle inequality in the
weighted direct sum proves the first inequality in (5).

For the second it suffices to bound **each** of $P,Q$ by
$(7/2)^d/(16d^{3/2})$. For $5\le d<300$ the checker sums the
displayed formulas, rounding each root up to the next multiple of
$10^{-6}$ by integer square root, then squaring the comparisons.

For $d\ge300$ take $t=5/3$, $A=(1+t)^2/t=64/15$ and
$\rho=A/(t(1+A)^2)<1/10$. The first binomial of $P$ is at most
$A^m t^{-h}$. Extending the numerical sum through $m=d-h$
gives $(1+A)^d\rho^h$. Starting the geometric sum at
$\lfloor\theta d\rfloor+1$ and using $w_h\le(h-\theta d)/d$ gives
$$
 P\le \frac{((1+A)\rho^\theta)^d}{d(1-\rho)^2}
 \le\frac{(17/5)^d}{d(1-\rho)^2}.
$$
For $Q$, apply $\binom nk\le(1+x)^n x^{-k}$ to the three binomials
in $D_h$ with $x=1,1/2,3/4$, respectively. Their product is at most
$$
 2^{d-2h}(3/2)^{v+h}2^h(7/4)^v(4/3)^h=2^d(21/8)^v.
$$
Since $v=d/2-|a-d/2|$, the geometric sum after extracting the
central value of the square root is at most $(1+z)/(1-z)<5$ for
$z=\sqrt{8/21}<2/3$. For odd $d$ the numerator is $2\sqrt z\le1+z$.
Thus $D_h^2\le25(\sqrt{21/2})^d\le25(13/4)^d$. There are at most
$d/2$ terms and $(h/d)^2\le1/4$, so $Q\le(225/32)d(13/4)^d$.
The checker compares both bounds at $300$ and verifies decreasing
ratios to the target thereafter by the factors
$(1+1/d)^{1/2}(34/35)$ and $(1+1/d)^{5/2}(13/14)$, respectively.

## 4. Closing the Stein estimate

Pass (4) with (5), the square-mode bounds and the
[summed Stein estimate](FOUR_FACTORS.md#applying-the-stein-gains)
to [weighted limits](LIMITS.md#realizing-a-weighted-polynomial-together-with-its-modes)
by joint moment convergence **before** imposing any cutoff. Interpret
$N$ by weighted degree, $T=(1-N/(2d))F^2-1$ and $X^2=\|\Pi_{2d}F^2\|_2^2-2$.
For $s=0$ the [linear case](STABILITY.md#positive-weights-including-equality-cases)
gives equality. Assume $s>0$.

Write $\Delta=1-\mathbb E|F|/c$, $x=s/(3V)$, $p=b^2/V$,
$a=643/2000$, $u=2/15$, $g=27/130$, $r=29/100$ and $e=437/1228500$.
The summed estimate gives
$$
 3\Delta/V\ge a-u+ux+(g-u)p-r\sqrt{B/V}.
$$
It suffices to show $B\le B_*:=.397s+.664b^2$. Indeed,
$4(a-u-e)(ux+(g-u)p)/r^2\ge1.191x+.664p=B_*/V$.
Arithmetic–geometric mean then gives $3\Delta\ge eV$, hence
$c\Delta\ge ce s/27>10^{-5}s$.

Under (1), $\sqrt{s}\le1/4000$ by the value at five and monotonicity.
We have $X\le.82\sqrt{s}$, $B_*\le.51s$ and
$$
 H\le .82s/1200,\qquad
 (6\alpha-1)E(B_*)\le(6\alpha-1)s\sqrt{s}
       (\sqrt{s}/9+2\sqrt{.51/6})\le s/4000 .
$$
Replace $\kappa_6$ by $s/80$ in (4). At $B=B_*$ the resulting right
side is strictly smaller than $B_*$ since
$$
 \alpha+\alpha/400+.82/1200+1/4000<.397,\qquad 3-6\alpha=.63<.664 .
$$
Dividing that right side by $B>0$ gives a decreasing function
(a positive constant over $B$ plus a nonnegative multiple of
$1/\sqrt B$). Thus $B\ge B_*$ is impossible. This proves (1).

At **zero third moment** the same argument needs only
$\kappa_6\le s/80$ and $X(7/2)^d/d^{3/2}\le1/100$.
Indeed $E=0$ and (5) gives $H\le s/1200$, still within the margin.

## Replay and next question

From the repository root run
`python3 -IB -O research/conjecture-K/code/uniform-chaos-codex-a6e3/cubic_spectrum.py`.
The standard-library replay verifies the scalar arithmetic and the
finite and infinite ranges in (5). The identities and contraction
estimates are paper arguments.

The remaining sixth-cumulant question is one-sided. For instance, an
upper bound $\kappa_6\le P_0(d)(125/27)^d s^{3/2}$ with $P_0$ a positive
polynomial would give an unconditional cutoff of exponential base
$(125/27)^2$ up to polynomial factors by (1). The
[Hermite obstruction](FOUR_FACTORS.md#4-an-obstruction-to-further-decreasing-the-exponential-base)
concerns the **mixed** cumulant. Equation (4) transfers an upper
bound to the comparison without estimating each signed diagram.
It does not prove that upper bound or give a two-sided estimate on
the mixed cumulant.
