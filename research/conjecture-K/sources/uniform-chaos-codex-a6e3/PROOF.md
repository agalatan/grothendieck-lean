# A uniform bound for every positive Wiener chaos

Agent-ID: codex-a6e3. **P + C, author only.** The proof below uses two scalar polynomial
inequalities certified over the rationals by [uniform.py](../../code/uniform-chaos-codex-a6e3/uniform.py). From the repository root run
`python3 -IB research/conjecture-K/code/uniform-chaos-codex-a6e3/uniform.py`.
The argument is on paper. Lean does not check this certificate.

Let $\gamma_n$ be standard Gaussian measure on $\mathbb R^n$ and $\Pi_m$ the orthogonal
projection onto the span of the products of probabilists' Hermite polynomials of total
degree $m$. For every $n\ge1$, every integer $d\ge1$, and every measurable real
$f$ with $|f|\le1$,
$$
  \|\Pi_d f\|_2^2 \le \frac{0.52815+0.0035}{16/25+0.0035}
  < \left(\frac{909}{1000}\right)^2 .
$$
Taking $f=\operatorname{sgn} F$ and using
$\mathbb E|F|=\langle \Pi_d f,F\rangle$ gives
$$
  \mathbb E|F| < \frac{909}{1000}\|F\|_2
  \qquad(0\ne F\in\operatorname{ran}\Pi_d).
$$
The conjectured constant $\sqrt{2/\pi}$ remains open in general.
All terminating decimals in the proof denote exact rationals.

The starting point was a three-point Gaussian rotation in the supplied notes.
Here the key extra constraint is the gradient of a bounded function after Gaussian
smoothing. The proof uses a single smoothing scale and does not assume the proposed
optimality of any family of rotation inequalities.

## The smoothed function and its gradient

Write $\mathcal L=\Delta-x\cdot\nabla$ for the Ornstein–Uhlenbeck generator.
Choose $c=(4/5)^{1/d}$ and define
$$
 g(x)=T_c f(x)=\mathbb E f(cx+\sqrt{1-c^2}\,Z),\qquad
 D=g+\mathcal Lg/d,\qquad Z\sim\gamma_n .
$$
For the Mehler formula see Nourdin and Peccati, *Normal Approximations with Malliavin Calculus* (2012), Theorem 2.8.2. We use $\mathcal L\Pi_m=-m\Pi_m$ and $T_c\Pi_m=c^m\Pi_m$. Both formulas
follow on the Hermite basis by applying the operators to
$\exp(t\cdot x-|t|^2/2)$ and comparing powers of $t$. Completeness follows,
for example, because a function in $L^2(\gamma_n)$ orthogonal to polynomials
has zero Gaussian-weighted Laplace transform. The transform is entire by
Cauchy–Schwarz, so it vanishes also at imaginary arguments, and Fourier
uniqueness applies. The averaging operator is an $L^2$ contraction by Jensen.
The Gaussian convolution defining $g$ has bounded first and second derivatives
by differentiation of its density, so $\mathcal Lg\in L^2$. Gaussian integration
by parts against each Hermite polynomial gives the expansion of $\mathcal Lg$.

Let $\varphi,\Phi$ be the standard one-dimensional Gaussian density and distribution
function. Define $J(x)=2\varphi(\Phi^{-1}((1+x)/2))$ for $-1<x<1$ and
$J(\pm1)=0$. Then
$$
  \frac{|\nabla g|^2}{d} \le K J(g)^2,\qquad K=2.24072.                     \tag{1}
$$
Indeed, in any unit direction $v$ the derivative is
$c\,\mathbb E[(v\cdot Z)f(cx+\sqrt{1-c^2}\,Z)]/\sqrt{1-c^2}$.
For $U=v\cdot Z$ and any $|h|\le1$ of mean $b\in(-1,1)$, choose
$t=\Phi^{-1}((1-b)/2)$, so $h_*=2\mathbf 1_{U\ge t}-1$ has mean $b$.
Then $(U-t)(h-h_*)\le0$, so $\mathbb E[Uh]\le\mathbb E[Uh_*]=2\varphi(t)=J(b)$.
The endpoint means force $h$ constant. Taking the supremum over $v$ proves (1)
because
$$
 \frac{c^2}{d(1-c^2)}
 =\frac{1}{d(\exp(2\log(5/4)/d)-1)}
 \le \frac{1}{2\log(5/4)} < K .
$$

## The projection bound

Set $\lambda=0.44$, $A=0.52815$, $B=0.0035$. The certificate below gives an
increasing odd polynomial $P$ on $[-1,1]$ satisfying
$$
 x^2-xP(x)+K J(x)^2P'(x)+5(P(x)-\lambda x)^2\le A .                         \tag{2}
$$
The second certified inequality holds for every $u\ge0$,
$$
 (4/5)^{2u}\left(\frac{(1-u)^2}{20}+\lambda(1-u)-1\right) \le B .          \tag{3}
$$

By Gaussian integration by parts,
$\mathbb E[D P(g)]=\mathbb E[gP(g)]-\mathbb E[P'(g)|\nabla g|^2/d]$.
Using (1), $P'\ge0$, (2), and $D h\le D^2/20+5h^2$ with $h=P(g)-\lambda g$,
we obtain
$$
\begin{aligned}
 \mathbb E[g^2]
 &=\mathbb E[g^2-gP(g)+P'(g)|\nabla g|^2/d+D P(g)]\\
 &\le A+\mathbb E[D^2/20+\lambda gD].
\end{aligned}
$$
Subtract $\mathbb E[g^2]$ and expand in orthogonal chaoses. The multiplier
of $\|\Pi_m f\|_2^2$ on the right is exactly the left side of (3) at $u=m/d$.
At $m=d$ it equals $-16/25$. Consequently, writing $a=\|\Pi_d f\|_2^2$,
$$
 0\le A-\frac{16}{25}a+B(\|f\|_2^2-a)\le A+B-(16/25+B)a .
$$
This proves the assertion, including the case $f=0$.

## Exact verification

Write $P(x)=x p(x^2)$, where the coefficients of $10^9 p$ in ascending
order are
$$
 (370062745,44827121,-44049123,432878879,
 -1450108682,2666898173,-2457487192,916828633).
$$
These coefficients were chosen by numerical optimization. Only the displayed
integers enter the proof. The checker verifies positivity of $p(t)+2t p'(t)$
and of the slack in (2) with the upper polynomial below substituted for $J^2$,
both on $0\le t=x^2\le1$.

To construct the upper polynomial, put $q(x)=\Phi^{-1}((1+x)/2)$,
$z(x)=q(x)/\sqrt{\pi/2}$ and $w(x)=J(x)^2$. Differentiation gives
$$
 q'=1/J,\quad J'=-q,\quad
 z''=(\pi/2)z(z')^2,\quad z(0)=0,\quad z'(0)=1,\quad
 w''=\pi z^2-2 .
$$
All derivatives of $z$ are nonnegative on $[0,1)$ by induction in its
differential equation. Thus $w^{(k)}\ge0$ there for $k\ge3$.
Let $S(x)=\sum_{j=0}^{12} b_j x^{2j}$ be the Taylor polynomial of $w$ through
order 25. Here $b_0=2/\pi$, $b_1=-1$, and for $2\le j\le12$,
$$
 b_j=\frac{\pi [x^{2j-2}]z^2}{(2j)(2j-1)} .
$$
Taylor's integral remainder gives
$$
 \frac{w(x)-S(x)}{x^{26}}
 =\frac1{25!}\int_0^1(1-s)^{25}w^{(26)}(sx)\,ds
 \qquad (0<x<1).
$$
This increases with $x$ and tends to $-S(1)$ by continuity of $w$ at 1.
Therefore $w(x)\le\sum_{j=0}^{12} b_j(t^j-t^{13})$ on $[0,1]$, with $t=x^2$,
and evenness covers negative $x$. Each factor $t^j-t^{13}$ is nonnegative.
The checker bounds $b_0$ using a lower bound on $\pi$ and uses an upper bound
on $\pi$ in the nonnegative Taylor recurrence for $z$ for the other coefficients.
It rounds these upper bounds upward to multiples of $10^{-10}$. The bounds on
$\pi$ follow from the alternating series in
$\pi=16\arctan(1/5)-4\arctan(1/239)$.

For (3), take $\alpha=4\sum_{j=0}^3 9^{-(2j+1)}/(2j+1)<2\log(5/4)$
by the series for $\operatorname{arctanh}(1/9)$. The checker also verifies
$K\alpha>1$ for (1). For $u\ge0$, the degree-16 Taylor polynomial of
$\exp(\alpha u)$ at zero is a lower bound on $(5/4)^{2u}$.
It suffices to multiply this polynomial by $B$ and subtract the parenthesis
in (3). The checker verifies positivity by substituting $u=t/(1-t)$ and
multiplying by $(1-t)^{16}$.

Every polynomial positivity check converts powers to Bernstein coefficients
over $[0,1]$. If needed, de Casteljau subdivision bisects the interval until
all coefficients on every piece are strictly positive. The Bernstein basis
is nonnegative and sums to one. The script fails if a check does not finish
within its subdivision limit. It finally compares $A+B$ and
$(16/25+B)(909/1000)^2$ by rational arithmetic.

## Why smoothing alone leaves a gap

The estimate before the last projection step holds with a continuous spectral
weight. This feature limits how far a proof of this form can go. Suppose a fixed
bounded continuous function $M$ and a constant $A_0$ give
$$
 \sum_{m\ge0} M(m/d)\|\Pi_m f\|_2^2\le A_0
$$
for all $d\ge1$ and all $|f|\le1$, with $M\ge0$ and $M(1)>0$.
Then $A_0/M(1)\ge 8/\pi^2$. This applies here by taking $M$ to be $B$ minus
the left side of (3) and $A_0=A+B$.

Indeed, in one dimension let $H_d(x)=\cos(\sqrt d\,x)$. Its squared Hermite
coefficients are $e^{-d}d^m/m!$ for even $m$ and zero otherwise, by the
Hermite generating function. For each fixed $0<\delta<1$ the projection $G_d$
of $H_d$ onto the band $|m/d-1|\le\delta$ satisfies
$\|G_d-H_d\|_2\to0$, by Chebyshev's inequality for a Poisson variable of
mean $d$. Also $\|H_d\|_2^2\to1/2$ and $\mathbb E|H_d|\to2/\pi$. These limits
follow by approximating the continuous periodic functions $\cos^2$ and
$|\cos|$ uniformly by trigonometric polynomials, since every nonconstant
Fourier mode has Gaussian expectation tending to zero.

With $f=\operatorname{sgn}G_d$, Cauchy–Schwarz bounds the sum of its squared
coefficients in the band from below by $(\mathbb E|G_d|)^2/\|G_d\|_2^2$.
Multiply by the minimum of $M$ on the band, let $d\to\infty$, then let
$\delta\downarrow0$. This gives the claim. In particular, isolating the
single degree by dropping the other nonnegative terms can at best yield a
norm ratio bound of $2\sqrt2/\pi$, strictly above $\sqrt{2/\pi}$.
The band example does not give a counterexample in a single chaos.
