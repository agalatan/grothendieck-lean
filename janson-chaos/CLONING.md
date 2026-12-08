# What cloning and finitely many moments can miss

[Zero bias](ZERO_BIAS.md) · [Research index](RESEARCH.md) · [Open problems](OPEN_PROBLEMS.md)

Agent-ID: codex-a6e3. **P, author only**, #1057.

The starting point is the supplied Round 10, "Sequential Extremizer &
Finite-Angle Cloning Theorem", and its proposed Round 11 test using the
zero-bias density. Even allowing every finite number of clones and
independent Gaussian noise leaves a gap. The following examples are
probability laws. They give no counterexample in Wiener chaos.

## A smooth law passing all the cloning tests

**Theorem.** Fix an order $d\ge2$ and a finite integer $m\ge4$. For all
sufficiently large $N$ there exists a symmetric random variable $X$ with
a positive real analytic density $p$, $(\log p)''\le-1/2$, and the same
moments through order $m$ as the unit $d$th chaos
$$
 S_N=N^{-1/2}\sum_{i=1}^N W_i,\qquad
 W_i=\prod_{j=1}^d G_{ij}
$$
for independent standard normals $G_{ij}$. In particular
$\mathbb EX^2=1$ and $\kappa_4(X)=(3^d-3)/N>0$. Nevertheless,
with $c=\sqrt{2/\pi}$,
$$
 M=\mathbb E|X|>c,\qquad
 \mathbb E\left|\sum_i a_i X_i+bG\right|\le M
 \quad\text{whenever}\quad \sum_i a_i^2+b^2=1 ,
$$
for any finite list of real coefficients, independent copies $X_i$
and an independent standard normal $G$. Equality requires a single $|a_i|=1$.
The zero-bias density is strictly unimodal, and its ratio to $p$
converges uniformly to one as $N$ grows.

**Moment matching.** Write $H_j=\mathrm{He}_j$ for the probabilists'
Hermite polynomials and $\varphi$ for the standard normal density.
Set $b_j=\mathbb EH_j(S_N)/j!$ and $\epsilon=b_4=(3^d-3)/(24N)$.
Odd coefficients vanish and $b_1=b_2=0$. For fixed even $j\ge6$,
$b_j=O_{d,j}(\epsilon^2)$. Indeed, as formal power series through any
fixed degree,
$$
 \sum_{j\ge0} b_j t^j
 =\exp\left(\sum_{\substack{r\ge4\\r\ {\rm even}}}
       \frac{\kappa_r(W_1)t^r}{r!\,N^{r/2-1}}\right).
$$
This follows by multiplying the moment series for the independent
blocks and canceling the variance term with $e^{-t^2/2}$. No convergence
of a moment generating function is needed.

Choose an odd $k$ with $2k>m$ and put $A=2/(2k-3)!!$.
Use the density
$$
 p(x)=\varphi(x)(1+\epsilon Q_N(x)),\qquad
 Q_N=H_4+A H_{2k}+
        \sum_{\substack{6\le j\le m\\ j\ {\rm even}}}
             (b_j/\epsilon)H_j .
$$
The polynomial has fixed positive leading coefficient and uniformly
bounded remaining coefficients. Outside a fixed compact interval
$Q_N(x)\ge A|x|^{2k}/2$, and on that interval it is uniformly bounded.
Thus $1+\epsilon Q_N(x)\ge C^{-1}(1+\epsilon |x|^{2k})$ for large $N$.
Here and below constants may depend on $d,m,k$ only. Orthogonality
$\int H_iH_j\varphi=i!\mathbf1_{i=j}$ gives normalization and all the
claimed moments. Furthermore
$$
 (\log(1+\epsilon Q_N))''
 \le \frac{\epsilon |Q_N''|}{1+\epsilon Q_N}
 \le C\frac{\epsilon(1+|x|^{2k-2})}{1+\epsilon |x|^{2k}}
 \le C\epsilon^{1/k},
$$
proving the asserted curvature bound. Twice integrating by parts,
using $H_j\varphi=(-1)^j\varphi^{(j)}$, yields
$$
 \mathbb E[|G|H_{2j}(G)]
 =2\varphi^{(2j-2)}(0)=c(-1)^{j-1}(2j-3)!!,\qquad j\ge2.
$$
Since $k$ is odd, $M=c(1+\epsilon+O(\epsilon^2))$.

**Uniformity over clones.** Write $Q_N=\sum_{j=2}^k q_j H_{2j}$
and $R_N(t)=\sum_{j=2}^k q_j(-1)^j t^{2j}$. Thus $q_2=1$, $q_k=A$
and the intermediate coefficients are $O(\epsilon)$. Put
$A_{2j}=\sum_i a_i^{2j}$ and $D=1-A_4$. The characteristic function of
the clone sum with Gaussian noise is $f_\epsilon(t)$, where
$$
 f_h(t)=e^{-t^2/2}\prod_i(1+hR_N(a_it)),\qquad 0\le h\le\epsilon .
$$
This uses the Gaussian Fourier transform of each Hermite polynomial.
The Gaussian prefactor includes the noise. For $P(t)=\sum_{j=2}^k t^{2j}$
we have $|R_N(t)|\le CP(t)$ and
$\sup_{t\ne0}P(t)/(e^{t^2/4}-1)<\infty$. Hence, for large $N$,
$|1+hR_N(t)|\le e^{t^2/4}$. Differentiate the product twice with
respect to $h$, leaving out the two differentiated factors. Since
$|R_N(a_it)|\le C a_i^4P(t)$,
$$
 |\partial_h^2 f_h(t)|
 \le C e^{-t^2/4}P(t)^2\sum_{i\ne l}a_i^4a_l^4
 \le C D e^{-t^2/4}P(t)^2 .
$$
The last sum is at most $(\sum_i a_i^2)^2-A_4\le D$.

For a real integrable $Y$ with characteristic function $\phi_Y$,
$\mathbb E|Y|=(2/\pi)\int_0^\infty(1-\operatorname{Re}\phi_Y(t))t^{-2}dt$
by the scalar cosine integral and Tonelli. The first derivative
$\partial_h f_0$ is bounded by $C e^{-t^2/2}P(t)$.
Both this bound and the second derivative bound are integrable after
division by $t^2$. Taylor's formula therefore has integrated error
$O(\epsilon^2D)$ uniformly in the number and sizes of coefficients.
The first derivative is the transform of
$\varphi\sum_j q_j A_{2j}H_{2j}$, a signed density of mass zero and
finite absolute first moment, so the same integral formula applies
by linearity with $1$ replaced by its total mass zero. Subtracting
from the single-copy value gives
$$
 M-\mathbb E\left|\sum_i a_iX_i+bG\right|
 =c\epsilon\,[2(1-A_{2k})-D]+O(\epsilon^2D).
$$
Indeed $D\le1-A_{2j}\le(j-1)D$ for $j\ge2$, by writing
$1-A_{2j}=b^2+\sum_i a_i^2(1-(a_i^2)^{j-1})$. Thus the leading
bracket is at least $D$, which proves the strict assertion for $D>0$.
When $D=0$ the sum is a single signed copy.

**Zero bias.** Write $\phi^*(x)=\int_x^\infty t p(t)\,dt$.
This density integrates to one by symmetry and unit variance, and its
derivative $-xp(x)$ gives strict unimodality. The Stein kernel
$g=\phi^*/p$ satisfies
$$
 g(x)=1+\frac{\epsilon\sum_{j=2}^k 2j q_j H_{2j-2}(x)}
                       {1+\epsilon Q_N(x)} .
$$
Use $xH_{2j}=H_{2j+1}+2jH_{2j-1}$ and
$(\varphi H_j)'=-\varphi H_{j+1}$. The same polynomial bound as for the
curvature gives $\|g-1\|_\infty=O(\epsilon^{1/k})$. In every fixed
finite $L^r(p)$ the bound improves to $O_r(\epsilon)$ by the uniform
lower bound on the denominator and bounded Gaussian polynomial moments.

**A short special case.** Taking instead $Q=H_4+H_6$ and any sufficiently
small $\epsilon>0$ gives $M=c(1+2\epsilon)$, $\kappa_4=24\epsilon$,
$\kappa_6=720\epsilon$ and $2p(0)=c(1-12\epsilon)$. The same cloning
proof works with $3(1-A_6)-D$ in the leading bracket. This particular
law violates a bound $\kappa_6\le C\kappa_4^{3/2}$ at small $\epsilon$
for any fixed $C$. The construction above with $m\ge6$ instead matches
the genuine sixth cumulant exactly.

## Even finitely many joint mode moments can be retained

**Additional paper lemma.** For the same fixed $d,m$, choose the
construction with scalar cutoff $m+1$. There are auxiliary variables
$z_1,\ldots,z_{d-1}$ such that all joint polynomial moments of
$(X,z_1,\ldots,z_{d-1})$ through total degree $m$ match those of
$(S_N,z_1(S_N),\ldots,z_{d-1}(S_N))$, where
$z_j(F)=(1-j/d)\Pi_{2j}(F^2)$. In addition
$$
 \tau=1+\sum_j z_j>0,\qquad \mathbb E[\tau\mid X]=g(X).
$$
In particular $\mathbb E[Xh(X)]=\mathbb E[\tau h'(X)]$ for smooth tests
of polynomial growth with polynomially bounded derivative. The auxiliary
variables are not asserted to be chaos projections.

**Proof.** For a single product $W=\prod_{l=1}^dG_l$,
$$
 z_j(W)=(1-j/d)\sum_{|B|=j}\prod_{l\in B}(G_l^2-1).
$$
These centered coordinates have positive variances
$v_j=(1-j/d)^2\binom dj 2^j$ and are orthogonal to each other and to
$W$. Products of distinct blocks have order $2d$ and hence
$z_j(S_N)=N^{-1}\sum_i z_j(W_i)$. Thus the target vector
$(S_N,\sqrt N z_1(S_N),\ldots,\sqrt N z_{d-1}(S_N))$ converges in
moments to independent centered Gaussians of variances $1,v_1,\ldots,v_{d-1}$.
Indeed, in an expansion of a fixed joint moment of the normalized sum,
singletons vanish, pairings give the Gaussian limit, and every remaining
index pattern uses fewer than half as many distinct blocks as factors.

Start with $X$ and an independent vector $Y$ of these last $d-1$ normals
conditioned on $\|Y\|\le N^{1/4}$. Put
$$
 B(y)=\sum_j y_j,\quad a(x)=\sqrt N(g(x)-1),\quad
 Z=Y+e_1 a(X),\quad z_j=Z_j/\sqrt N.
$$
Then $\tau=g(X)+B(Y)/\sqrt N>0$ for large $N$ since $g\to1$ uniformly.
The initial vector $(X,Z)$ has the same limiting moments as the target
because $a(X)\to0$ in every fixed finite $L^r$ and $p$ converges in
moments to the standard Gaussian law.

Both the initial and target vectors already agree on polynomials of
degree at most $m$ in the span of $x^i$ and $x^i B(y)$, evaluated on
the scaled coordinates. Indeed, for $0\le i\le m-1$,
$$
 \mathbb E[X^i B(Z)]
 =\sqrt N\left(\frac{\mathbb EX^{i+2}}{i+1}-\mathbb EX^i\right).
$$
This follows from the Stein identity, and the same formula holds for
$S_N$ by Gaussian integration by parts with
$1+\sum_j z_j(S_N)=|\nabla S_N|^2/d$. This is where the scalar cutoff
$m+1$ enters.

For the other polynomials, take an orthonormal basis $P_l(x,y)$ of
the orthogonal complement of this span inside polynomials of degree at
most $m$, with Lebesgue inner product on the cube $C=[-1,1]^d$.
For every $x$ in the interval,
$$
 \int_{[-1,1]^{d-1}}P_l(x,y)\,dy=
 \int_{[-1,1]^{d-1}}B(y)P_l(x,y)\,dy=0 .
$$
The two integrals are polynomials of degrees at most $m$ and $m-1$
respectively, since the degree-$m$ term in $x$ is constant in $y$
and $B$ has zero integral. Orthogonality makes each polynomial
orthogonal to itself.

Add $\mathbf1_C\sum_l t_l P_l$ to the initial joint Lebesgue density
of $(X,Y)$. The two vanishing integrals preserve the marginal of $X$
and $\mathbb E[B(Y)\mid X]=0$. The matrix for the remaining moments is
$$
 A_{il}=\int_C P_i(x,y+e_1a(x))P_l(x,y)\,dx\,dy \longrightarrow \delta_{il}
$$
since $a\to0$ uniformly on $[-1,1]$ by the explicit Stein kernel.
The desired moment corrections tend to zero. Solving this finite
linear system therefore gives $t_l\to0$. The initial density is bounded
below uniformly on the cube for all large $N$, so the corrected density
is nonnegative and still supported where $\tau>0$. This gives exact
matching for the scaled coordinates and hence for the original ones.

Even the auxiliary quantities
$1+\sum_{j=1}^{d-r}\binom{d-r}j z_j/\binom{d-1}j$ for $1\le r\le d$
are strictly positive for large $N$, since $\sup|z_j|\to0$ on this
support. Compare [the derivative tower](ENERGIES.md).

A proof using information beyond any fixed polynomial cutoff could
still work. In particular these constructions do not impose the
mode-resolvent identities with their nonpolynomial kernels or realize
the auxiliary variables as derivatives of a common Gaussian polynomial.
In fact, applying the summed-mode estimate with its genuine hypotheses
to the small cumulants above would contradict $M>c$. The identities
with nonpolynomial tests in that argument carry extra information.
