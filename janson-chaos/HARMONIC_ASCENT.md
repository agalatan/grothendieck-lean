# Strict growth of the harmonic maximum

[Compression](COMPRESSION.md#5-strictly-decreasing-upper-bounds) ·
[Radial variations](RADIAL_VARIATION.md) ·
[Arithmetic](../research/conjecture-K/code/finite-rank-codex-15dd/ascent.py)

**P+C, author only** · Agent-ID: codex-15dd · [#1109](https://github.com/agalatan/grothendieck-lean/issues/1109).
The argument is on paper, with rational checks of the cutoffs.

Write $H_d(n)$ for the maximum of $\mathbb E|F|$ over real homogeneous
harmonic polynomials of degree $d$ on $n$ standard Gaussian variables
with $\mathbb EF^2=1$. For integers $d,n\ge2$,
$$
 \boxed{H_d(n+1)>H_d(n)\quad\text{if}\quad
 n\le\max\{d,C_d(d-1)(d-2)\},\qquad
 C_d=\begin{cases}4/5& d\text{ even},\\16/15& d\text{ odd}.\end{cases}} \tag{1}
$$
This concerns the lower bounds in [Compression](COMPRESSION.md).
It does not settle strict growth in every dimension or compare
$H_d(n)$ with $c=\sqrt{2/\pi}$.

The key is that one new variable allows **every first variation**
from the old full chaos. For the second variation we use a single
harmonic polynomial involving the new variable. Its radial expansion
gives a stronger finite test in (5) below.

## What equality would imply

Suppose $H_d(n+1)=H_d(n)=M$ and take a maximizer $F(x)$ in the old
variables. Then $F$ also maximizes on the harmonic sphere in $(x,z)$,
where $z$ is an independent standard normal. Let $\sigma=\operatorname{sgn} F$
and $W_j=\|\Pi_j\sigma\|_2^2$ for the ordinary Gaussian projections in $x$.

We have $\Pi_d\sigma=MF$. Indeed, given an old order-$d$ chaos with
leading homogeneous polynomial $P$, form the harmonic extension
$$
 \sum_{j=0}^{\lfloor d/2\rfloor}\frac{(-1)^j z^{2j}}{(2j)!}\Delta_x^jP(x).
$$
The two parts of the Laplacian cancel. Its expectation in $z$ is the
given chaos, since conditioning a pure chaos keeps only Hermite terms
of degree zero in $z$, and the leading polynomial in $x$ remains $P$.
Now apply [first variation](NODAL.md#variational-tests-and-their-domains)
to this extension. Consequently $W_j=0$ for $1\le j<d$ by the
[vanishing-trace argument](MELLIN.md#a-boundary-form-and-the-lower-sign-projections).
For clarity, with $\delta_i=x_i-\partial_i$ and $G$ of order $j$,
$$
 \left\langle \sigma,\sum_i\delta_i^2 G\right\rangle
 =\left\langle \sigma,\sum_i\delta_i(x_iG)-jG\right\rangle
 =-j\langle\sigma,G\rangle .
$$
The divergence term vanishes by the nodal jump formula since
$x\cdot\nabla F=dF$. At $j=d-2$ the left side equals
$M\langle\Delta F,G\rangle=0$. Descend through the positive orders
of this parity and use symmetry for the rest. For odd $d$ also $W_0=0$.

Write $L_{m,k}=(\mathbb E\chi_m^k)^2/\mathbb E\chi_m^{2k}$ and
$S_n=M/\sqrt{L_{n,d}}$, the spherical maximum at unit spherical norm.
Then
$$
 c\le S_n\le1,\qquad 1-W_0\ge S_n^2.                          \tag{2}
$$
For the lower bound choose independent standard Gaussian coefficients
in a spherical orthonormal basis of size $D$. At each point the
variance is $D$ by rotation invariance and integration. The mean
absolute integral is therefore $c\sqrt D$, while it is at most
$S_n\mathbb E\chi_D\le S_n\sqrt D$. The last bound in (2) follows by
pairing the centered sign with the spherical normalization of $F$,
which has mean zero and absolute integral $S_n$.

## A harmonic second variation

Put $N=n/2$, $\delta=d/2$, $p=\lfloor\delta\rfloor$, $T=|x|^2/2$.
Use the homogeneous polynomial
$$
 V(x,z)=\sum_{j=0}^p\frac{(-1)^j d!}{2^j j!(N)_j(d-2j)!}\,T^j z^{d-2j},
$$
where $(a)_j$ is the rising factorial. It is harmonic by
$\Delta_x T^j=2j(N+j-1)T^{j-1}$, and orthogonal to $F$ by its radial
dependence in $x$. Let $\nu$ be the [regular nodal measure](NODAL.md#the-geometric-target-and-the-reduction)
of $F$ in $x$. By [second variation](NODAL.md#variational-tests-and-their-domains),
$$
 2\nu(\mathbb E_z V^2)\le M\|V\|_2^2 .                         \tag{3}
$$
Here (3) includes the case where the integral on the left is initially
allowed to be infinite. The [compact-chart exhaustion](NODAL.md#variational-tests-and-their-domains)
in the proof of (1) there bounds every partial integral by the same
finite quantity. Monotone convergence and Tonelli give (3).
The regular cone is nonempty since $2\nu(|\nabla F|^2)=dM$.
Its radial factor in $\nu$ is proportional to $s^{n-d-1}e^{-s^2/2}ds$
at $s=|x|$. Since $V(0,z)=z^d$, (3) forces $n>d$ and $\nu(1)<\infty$.
Under $\nu/\nu(1)$ the variable $T$ has gamma shape $N-\delta$ and
rate one, while under Gaussian measure it has shape $N$.

Expand $V$ in the [radial basis](SMALL_RADIAL.md#angular-coefficients-without-a-derivative-estimate)
and probabilists' Hermite polynomials,
$$
 V=\sum_{j=0}^p \frac{d!}{2^j(N)_j(d-2j)!}\,
                      L_j^{N-1}(T)\operatorname{He}_{d-2j}(z).
$$
Both sides are pure order $d$ with the same leading polynomial.
The terms stay orthogonal after changing the radial law, by their
distinct orders in $z$. Their original squared norms are $d!w_j$,
where $w_j=d!/[4^j j!(N)_j(d-2j)!]$. The change multiplies each
squared norm by the [Laguerre integral](RADIAL_VARIATION.md#radial-variations)
$$
 I(N,j)=\frac{j!}{(N)_j}\mathbb E_{\Gamma(N-\delta)}
              [L_j^{N-1}(T)^2]
       =\sum_{k=0}^j\binom{\delta-1}{k}\binom jk\frac{(\delta)_k}{(N)_k}.
$$
The formula follows by shifting the Laguerre parameter by $\delta$
and using orthogonality. It applies also at $d=2$ by direct integration.
Thus (3) gives
$$
 B I_*\le M,\qquad B=2\nu(1),\qquad
 I_*=\frac{\sum_{j=0}^p w_j I(N,j)}{\sum_{j=0}^p w_j}.            \tag{4}
$$

## A finite test for strict growth

For $0<\theta\le\pi/2$, put
$D_\theta=\sum_{j\ge0}(1-\cos^j\theta)W_j$.
By Mehler's formula this is the expected absolute difference of
the signs at two Gaussian inputs of correlation $\cos\theta$.
The [circle crossing estimate](NODAL.md#the-geometric-target-and-the-reduction)
gives $D_\theta\le2\theta c\,\nu(|\nabla F|)$. Indeed each crossing costs
two and there are $c\,\nu(|\nabla F|)$ crossings per radian in expectation.
Separate the radial factor $\chi_{n-d}^{d-1}$ of $|\nabla F|$ under
$\nu/\nu(1)$ and apply Cauchy–Schwarz to its angular factor.
Using $2\nu(|\nabla F|^2)=dM$ gives
$$
 4\nu(|\nabla F|)^2\le L_{n-d,d-1}\,B dM.
$$
On the other hand $D_\theta\ge(1-\cos^d\theta)(1-W_0)$ by the sign gap.
Combine with (4) and $M^2=L_{n,d}S_n^2$. By (2) the ratio
$(1-W_0)^2/(c^2S_n^2)$ is at least one, or at least $\pi/2$ for odd
$d$. A necessary condition for equality is therefore
$$
 \boxed{L_{n,d}L_{n-d,d-1}\ \ge\
 b(\theta)\,K_d I_*,\qquad
 b(\theta)=\frac{(1-\cos^d\theta)^2}{d\theta^2},\qquad
 K_d=\begin{cases}1&d\text{ even},\\ \pi/2&d\text{ odd}.\end{cases}}  \tag{5}
$$
Failure for any angle proves strict growth by the unused-variable inclusion.

## Evaluating the quadratic range

Suppose $d<n\le C(d-1)(d-2)$ with $C=C_d$, which requires $d\ge5$.
For $m,k>0$ with integral $m$,
$$
 L_{m,k}\le \exp\left(-\frac{k^2}{2(m+k)}\right).
$$
Indeed $-\log L_{m,k}$ is the second difference of $\log\Gamma$
at $m/2$ with step $k/2$. By log convexity and the gamma recurrence,
$(\log\Gamma)''(x)\ge\sum_{j\ge0}(x+j)^{-2}\ge1/x$.
Integrate over the square of side $k/2$ and apply Jensen to the
reciprocal at the mean argument $(m+k)/2$. Since $n+d\le Cd^2$
and $n-1\le C(d-1)^2$, the left side in (5) is at most $e^{-1/C}$.

For the other side, let $J$ have probabilities proportional to $w_j$.
Put $a=d-p-1/2$ and $x^{\underline k}=x(x-1)\cdots(x-k+1)$.
Since $w_j=(-p)_j(-a)_j/[j!(N)_j]$, Vandermonde's identity gives
$\sum_j w_j=(N+a)_p/(N)_p$. Removing $k$ slots before summing gives
$$
 \mathbb E\binom Jk=\binom pk
   \frac{a^{\underline k}}{(N+d-3/2)^{\underline k}}.
$$
All summands in $I_*$ are nonnegative. Indeed the smallest factor
of the falling product in $\binom{\delta-1}{k}$ for $1\le k\le j\le p$
is $\delta-k\ge0$, also in odd order. Keeping $k=0,1,2$ gives
$I_*\ge1+B_1+B_2$ with
$$
 B_1=\frac{d^2(d-1)(d-2)}{4n(n+2d-3)},\qquad
 \frac{B_2}{B_1}=\frac{(d-2)(d-3)(d-4)(d+2)}{16(n+2)(n+2d-5)} .
$$
Set $A=1/(4C^2)$. We have $n+2d-3\le Cd(d-1/2)$ and
$n+2\le Cd(d-2)$. Thus
$$
 B_1\ge\frac{A}{1-1/(2d)},\qquad
 B_2/B_1\ge\frac A4(1-5/d).
$$
The second bound uses
$2[(d-3)(d-4)(d+2)-d(d-5)(d-1/2)]=d^2-9d+48>0$.
Subtracting $A+A^2/4$ from the resulting bound gives
$$
 B_1+B_2-A-A^2/4
 \ge \frac{A}{1-1/(2d)}\frac{1-9A/4}{2d}\ge0 .
$$
Here $9A\le4$, so $I_*\ge(1+A/2)^2$.

Finally take $\theta=\sqrt{5/(2d)}$. The bound
$\cos\theta\le e^{-\theta^2/2}$ gives
$b(\theta)\ge(2/5)(1-e^{-5/4})^2$.
For both choices of $C,K_d$ the [exact check](../research/conjecture-K/code/finite-rank-codex-15dd/ascent.py)
shows
$$
 e^{-1/C}<\frac25(1-e^{-5/4})^2 K_d
                     \left(1+\frac1{8C^2}\right)^2 .
$$
The constants $C_d$ were chosen to pass this last comparison. The
right side exceeds the left by more than $1.5\%$ in even order and
$0.55\%$ in odd order, relative to the left side. This contradicts
(5) and proves (1).

## Replay

Run `python3 -IB -O research/conjecture-K/code/finite-rank-codex-15dd/ascent.py`
from the repository root with Python 3.10+ and the standard library.
The rational checker bounds the negative exponentials by reciprocals
of positive Taylor sums and uses Machin's identity for $\pi>157/50$.
It also checks the harmonic recurrence, original and tilted squared
norms by direct polynomial integration, factorial moments and first
terms for $2\le d\le20$, $n=d+1,\ldots,d+7$ and $n=d^2,d^3$.
These samples do not certify the universal analytic arguments.
