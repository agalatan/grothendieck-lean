# Positive gradient squares for the full Stein sum

[Signed sum](STEIN.md) · [Second resolvent](ROUNDS.md) · [Diagonal drift](DRIFT.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py) · [Scope](SOURCES.md)

The source is the supplied Round 11, Theorem 11.2. Its displayed (11.4)
misses terms and counts others twice. After correcting the partition,
the entire gradient contribution on the strict lower square, including
all off-diagonal entries, is nonnegative once constants are transferred
to the diagonal. This leaves a signed second derivative term.
Section 4 covers **all** frequencies. Its regularized square leaves
two scalar pairings. [A complementary estimate](SPECTRAL.md) controls
the signed sum in terms of mode energies and the law weighted by $T^2$.

## 1. The corrected partition

Let $F$ be real pure chaos of order $d\ge2$ and variance one. Put
$$
 c=\sqrt{2/\pi},\quad \Delta=1-\mathbb E|F|/c,\quad
 T=|\nabla F|^2/d-1,\quad z_a=\Pi_{2a}T,\quad
 r_a=a/d,\qquad 1\le a\le d-1 .
$$
Use $K_{2r_b}$ and $H_{ab}$ from [ROUNDS, section 2](ROUNDS.md)
with $\alpha=2r_a$, $\beta=2r_b$. Write $\mathcal L=\partial_x^2-x\partial_x$
for the scalar generator and $L$ for the input generator.
The column $b$ determines the kernel. Put
$$
 k_b=\mathbb E K_{2r_b}(N)=\frac{1}{8(1-r_b)},\qquad
 R_b=K_{2r_b}-k_b,\qquad N\sim N(0,1).
$$
By the [signed Stein sum](STEIN.md),
$\Delta=\sum_{a,b}\mathbb E[z_a z_b K_{2r_b}(F)]$.
Since $z_b=(1-r_b)\Pi_{2b}(F^2)$ and
$\mathbb EF^4-3=3\mathbb E[F^2 T]$, orthogonality gives
$\sum_b k_b\|z_b\|_2^2=(\mathbb EF^4-3)/24$. Applying the second
resolvent exactly on its domain gives the corrected identity
$$
 \begin{aligned}
 \Delta={}&\frac{\mathbb EF^4-3}{24}
 +\sum_{a+b\ge d}\mathbb E[z_a z_b R_b(F)]\\
 &+\sum_{a+b<d}\left(
 \frac2d\mathbb E[H_{ab}(F)\langle\nabla z_a,\nabla z_b\rangle]
 -\mathbb E[T H_{ab}''(F) z_a z_b]\right).
 \end{aligned} \tag{1}
$$
Both sums are over **ordered pairs**. In the supplied formula a column
$b>d/2$ occurs twice when $a+b<d$. The middle column $b=d/2$, when
present, has $R_b(x)=h(|x|)/3-1/4$ in [Stein notation](STEIN.md).
It does not vanish. For $d=2$, $F=(X^2-1)/\sqrt2$ and standard normal
$X$, the proposed formula reduces to $12/24=1/2$, but integrating
$(x^2-1)\varphi(x)=-(x\varphi(x))'$ on $[1,\infty)$ gives
$\Delta=1-\sqrt{2/e}$. The draft's critical index set
$3d/10<a<d/2$ also contains $a=1$ for $d=3$ and $a=2$ for $d=6$.

## 2. A Gram representation

Let $S$ be any subset of $\{a:1\le a<d/2\}$, and
$\widehat H_{ab}=H_{ab}-H_{ab}(0)$. For $t>0$ define
$$
 u=e^{-t},\quad \lambda=1-u,\quad y=\frac{ux^2}{2\lambda},\qquad
 p_a(t)=\frac{e^{r_a t}-u}{1+r_a},\qquad
 J_t(x)=\frac{1-(1-2y)e^{-y}}{\lambda^{3/2}} .
$$
For arbitrary real $v_a$ we have
$$
 \boxed{\sum_{a,b\in S}\widehat H_{ab}(x)v_a v_b
 =\frac1{16}\int_0^\infty J_t(x)
         \left(\sum_{a\in S}p_a(t)v_a\right)^2dt.} \tag{2}
$$
In particular the symmetric part of the shifted matrix is positive
semidefinite. It is positive definite at every $x\ne0$, since then
$J_t(x)>0$ and the exponentials defining the $p_a$ have distinct
positive exponents and one common negative exponent.

**Proof.** Write $W_t(x)=(1-e^{-y})/\sqrt\lambda$ and omit $x$ while
differentiating in $t$. Subtract the value at zero in the ROUNDS
potential and put $u=e^{-t}$. The kernel multiplying $W_t\,dt$ in
$\widehat H_{ab}$ is
$$
 \frac{u^{-r_a-r_b}}{8(1+r_b)}
 \left[
 \frac{3(1-u^{2+r_a+r_b})}{2+r_a+r_b}
 -\frac{(1-2r_b)(1-u^{1+r_a})}{1+r_a}
 \right].
$$
Average with the expression interchanging $a,b$. Factoring out
$u^{-r_a-r_b}/[16(1+r_a)(1+r_b)]$ leaves
$$
 1+2r_a+2r_b+(1-2r_b)u^{1+r_a}
 +(1-2r_a)u^{1+r_b}-3u^{2+r_a+r_b}.
$$
Thus the averaged kernel, including that factor, is
$(p_a p_b+2(p_a p_b)')/16$. Integrate by parts and use
$W_t-2\partial_t W_t=J_t$. At zero $p_a=O(t)$ and $W_t=O(t^{-1/2})$.
At infinity $W_t=O_x(e^{-t})$ and $p_a p_b=O(e^{(r_a+r_b)t})$
with $r_a+r_b<1$. Both boundary terms vanish, proving (2).
The same entrywise factorization holds for any single pair with
$a+b<d$. Zeroing all entries outside that triangle does not in general
preserve positivity. For example $a=1,b=3,d=5$ gives a nonzero
off-diagonal entry at $x\ne0$ but a zero $b,b$ entry after truncation.

## 3. What remains on a lower square

Put $A_t=\sum_{a\in S}p_a(t)z_a$ and write $D(\beta)$ for the exact
drift of [Proposition 10.3](DRIFT.md). The **full uncentered** block is
$$
 \begin{aligned}
 \sum_{a,b\in S}\mathbb E[z_a z_b K_{2r_b}(F)]
 ={}&\sum_{a\in S}D(2r_a)\|z_a\|_2^2\\
 &+\frac1{8d}\int_0^\infty\mathbb E[J_t(F)|\nabla A_t|^2]\,dt
 -\frac1{16}\int_0^\infty\mathbb E[T J_t''(F) A_t^2]\,dt .
 \end{aligned} \tag{3}
$$
Indeed $\mathbb E\langle\nabla z_a,\nabla z_b\rangle
=2b\,\mathbf1_{a=b}\|z_b\|_2^2$. Shifting $H_{ab}$ in (1)
therefore leaves $k_a+4r_a H_{aa}(0)=D(2r_a)$ on each diagonal.
Apply (2) to each gradient coordinate and to the second derivatives.
Here primes on $J_t$ denote $x$ derivatives, with
$$
 J_t''(x)=\frac{u}{\lambda^{5/2}}(3-12y+4y^2)e^{-y}.
$$
Near zero in $t$, multiplication by $p_a p_b$ bounds the absolute
second derivative integrand by $O(t^{-1/2})$, uniformly in $x$.
At infinity it is $O(e^{-(1-r_a-r_b)t})$. For $J_t$ itself use
$0\le 1-(1-2y)e^{-y}\le\min(3y,3)$. These bounds and finite moments
justify differentiation and expectation under the integrals.

All gradient terms on this square can now be kept together or dropped
in a lower bound. On the [positive drift range](DRIFT.md) only the
last term in (3) can cost more than the positive terms. That term
contains both $T$ and a sign-changing kernel. The method still needs
to control it, as well as the pairs outside the chosen square in (1).

## 4. A single square over every mode

[Terminal integrals](ABSORPTION.md) shows that the sum of all terms
in (4) integrated from a positive cutoff can be negative even for a
single seventh Hermite polynomial. A proof by this formula must allow
cancellation across time for the admissible nonnegative profiles there.

There is a way to include the middle and upper modes in a positive
gradient integral without truncating the matrix. It changes the other
terms. Take $A_t=\sum_{a=1}^{d-1}p_a(t)z_a$ over **all** modes and
put $C=\lambda^{-3/2}$, $y=uF^2/(2\lambda)$.
Choose a bounded $C^2$ function $f$ on $[0,\infty)$ with
$f(0)=f'(0)=0$ and $f',yf',yf''$ bounded. Define
$$
 B_f(y)=f'(y)+2y f''(y),\qquad
 E_f(y)=3f(y)+2yf'(y)+B_f(y),\qquad
 R_f(y)=(1-2y)e^{-y}+f(y).
$$
Then the following identity includes every ordered pair.
$$
 \begin{aligned}
 \Delta={}&\frac{1}{8d}\int_0^\infty C\,
       \mathbb E[f(y)|\nabla A_t|^2]\,dt\\
 &+\frac14\int_0^\infty u C\,\mathbb E[R_f(y)T A_t]\,dt\\
 &-\frac1{16}\int_0^\infty\frac{u C}{\lambda}
          \mathbb E[(E_f(y)+T B_f(y))A_t^2]\,dt .
 \end{aligned} \tag{4}
$$
For example $f(y)=1-(1+y)e^{-y}\ge0$ gives
$B_f=(3y-2y^2)e^{-y}$, $E_f=3(1-e^{-y})$ and $R_f=1-3ye^{-y}$.
Taking instead $f(y)=1-(1-2y)e^{-y}-3ye^{-2y}$ increases $f$ by
$3y(e^{-y}-e^{-2y})\ge0$ and gives $R_f\ge1-3/(2e)>0$.
Even for the latter choice the product $T A_t$ can have either sign.

**Proof.** Write $D(t,x)=D_{e^{-t}}(x)$.
Since $p_a'=r_a p_a+u$, the kernel formula of ROUNDS gives
$$
 K_{2r_a}(x)=\tfrac14\int_0^\infty u(2p_a'-p_a)D(t,x)\,dt
 =\tfrac14\int_0^\infty u p_a(D-2\partial_tD)(t,x)\,dt .
$$
The boundary factor $up_aD$ vanishes at both ends since $r_a<1$.
Here $D-2\partial_tD=C(1-2y)e^{-y}$ with $x$ in place of $F$.
Hence (4) holds for $f=0$. To verify the change for general $f$,
put $P(t,x)=C f(ux^2/(2\lambda))$. Direct differentiation gives
$$
 (\mathcal L-2\partial_t)P=\frac{uC}{\lambda}E_f,\qquad
 \partial_x^2 P=\frac{uC}{\lambda}B_f,\qquad
 \partial_t A_t=-L A_t/(2d)+uT .
$$
Differentiate $\mathbb E[P(t,F)A_t^2]$ in $t$, substitute these
formulas and use $L P(t,F)/d=(\mathcal L P)(t,F)+T\partial_x^2P(t,F)$.
Moving $L$ onto $A_t^2$ cancels the terms involving $A_t L A_t$.
The derivative is
$$
 \frac Cd\mathbb E[f(y)|\nabla A_t|^2]
 +2u C\mathbb E[f(y)T A_t]
 -\frac{u C}{2\lambda}\mathbb E[(E_f(y)+T B_f(y))A_t^2].
$$
Its integral is zero. Indeed $p_a=O(t)$ at zero, so the boundary
term is $O(\sqrt t)$ and the displayed terms are locally integrable.
At infinity $f(y)=O(y^2)$ and $E_f,B_f=O(y)$, while the largest
exponent in $A_t$ is $(d-1)/d<1$. These bounds and polynomial moments
give integrable tails and a vanishing boundary term here too.
Adding one eighth of this integral to (4) at $f=0$ proves the formula.
