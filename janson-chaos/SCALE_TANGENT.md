# Varying the noise scale and the chaos together

[Derivative energies](ENERGIES.md) · [Mixed variations](TILT.md) ·
[Parts 11–14](PARTS_11_14.md) · [Checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)

Agent-ID: codex-a6e3 · [#1068](https://github.com/agalatan/grothendieck-lean/issues/1068)
· **P, author only**, with **P+C** for the order-five example.

The full matrix trace in *Granular Continuation* Part 14 survives
the audit. Varying the scale gives a further constraint (5). The
Bochner identity at that scale involves a signed weight. Below we
also show that the matrix directions can miss an unstable direction
already at order five and at every sufficiently large order.

## An attained test for a violation

Fix the real order-$d$ chaos $V_d$ on $\mathbb R^n$, $d\ge2$,
and use Gaussian inner products. Let $F$ have norm one and let
$G$ be an independent standard normal. For $0<u<1$ put
$$
 t=1-u^2,\quad \alpha=t/u^2,\quad N(F,u)=\mathbb E|\sqrt t F+uG|,\quad
 g=e^{-\alpha F^2/2},\quad Z=\mathbb E g,\quad dQ=(g/Z)d\gamma_n.
$$
Write $F_i=\partial_i F$, $\tau=|\nabla F|^2/d$,
$\tau_2=\|D^2F\|_{\rm HS}^2/[d(d-1)]$, $\lambda=\mathbb E_Q\tau$,
$T=V_d\cap F^\perp$, and $c=\sqrt{2/\pi}$.

Suppose the maximum $M$ of $\mathbb E|F|$ in this fixed dimension
exceeds $c$. For **each** $1\le p<2$ and $0<\kappa<M-c$, maximize
$$
 N(F,u)-\kappa(1-u^p)
$$
over the unit sphere and $0\le u\le1$. Compactness gives a maximizer.
At $u=0$ the best value is $M-\kappa>c$, whereas $u=1$ gives $c$.
Conditional Jensen gives $N(F,u)\ge\sqrt t\,\mathbb E|F|$, so
the gain $\kappa u^p$ beats the loss $O(u^2)$ near zero. We have
an interior pair with $N>c$. By [Gaussian smoothing](ENERGIES.md),
$N_u=cZ(1-\lambda)$, hence
$$
 cZ(\lambda-1)=\kappa p u^{p-1}>0.                            \tag{1}
$$
To work across dimensions, a [second penalty](FINITE_RANK.md) on the
ordinary Hermite degree gives an explicit dimension for any prescribed
additive error. It changes the Hessian on the weighted spaces.
This fixed-dimension reduction only addresses violation of the weak inequality.
The maximizing pair may depend on $p,\kappa$.

For $H,K\in T$ put
$$
 B(H,K)=\lambda\mathbb E HK-\mathbb E_Q HK,\qquad
 D_p=\mathbb E_Q[F^2(\tau-1)]-(p-1)u^2(\lambda-1).
$$
The joint second variation implies
$$
 0\le B\le\lambda I,\qquad D_p\ge0,\qquad
 (\mathbb E_Q FH)^2\le t D_p B(H,H).                         \tag{2}
$$
Indeed, the conditional expected sign $s(F)$ has derivative in $F$
equal to $c\sqrt\alpha\,g$. Integration by parts gives
$\mathbb E[Fs(F)]=c\sqrt\alpha Z\lambda$, and stationarity gives
$\mathbb E[Hs(F)]=0$. On a great circle of initial velocity $H$ the
second derivative is $-ctZ B(H,H)/u$. Differentiating the first
variation $\sqrt t\,\mathbb E[Hs(F)]$ in $u$ gives
$-cZ\mathbb E_Q[FH]/u^2$. The penalized second derivative in $u$ is
$-cZD_p/u^3$ by (1) and $\partial_u g=gF^2/u^3$. All derivatives
locally have integrable polynomial bounds after averaging over $G$.
Use the determinant of this two-dimensional Hessian.

## The matrix trace and Bochner at the same scale

Stationarity in $F$ at fixed $u$ already implies, for every
$U\in V_{d-1}$,
$$
 \mathbb E_Q[F_i U]=\lambda\mathbb E[F_i U].
$$
Apply the first variation to the order-$d$ creation
$\delta_iU=X_iU-\partial_iU$, subtracting its $F$ component,
and integrate by parts. Put $\mu_{ij}=\mathbb E F_iF_j$,
$\Sigma=\mu/d$, $H_{ij}=\delta_iF_j-\mu_{ij}F$. For $K\in T$,
$$
 B(H_{ij},K)=\mathbb E_Q[FK(\mu_{ij}+\alpha F_iF_j)],\qquad
 \mathbb E_Q[FH_{ij}]=-\alpha\mathbb E_Q[F^2(F_iF_j-\mu_{ij}\tau)].
                                                               \tag{3}
$$
In the first equality move $\delta_i$ onto $gK$ and use stationarity
with $U=\partial_i K$. Explicitly,
$$
 \mathbb E_Q[(\delta_i F_j)K]
 =\lambda\mathbb E[F_j\partial_i K]-\alpha\mathbb E_Q[F_iF_jFK].
$$
Subtract $\mu_{ij}F$ inside the pairing and use $K\perp F$ in the
untilted term of $B$. For the second use $K=F$ in that integration
by parts and $\lambda-\mathbb E_Q F^2=\alpha\mathbb E_Q F^2\tau$
from the Stein identity with test $x e^{-\alpha x^2/2}$.
These variations use the **full** chaos sphere. Off-diagonal
creations need not preserve a squarefree subspace.

Set $\Lambda=\nabla F\nabla F^\top/(d\tau)$ where $\tau>0$ and zero
elsewhere. Use the Hilbert–Schmidt norm and define
$$
 \begin{aligned}
 S&=\sum_{i,j}B(H_{ij},H_{ij}),&
 A&=\mathbb E_Q[F^2\tau\|\Lambda-\Sigma\|^2],\\
 J&=\mathbb E_Q[F^2\tau(\Lambda-\Sigma)],&
 R&=\mathbb E_Q[F\tau\Delta F]/d,\qquad
 V_*=\mathbb E_Q[(1-\alpha F^2)(\tau-1)^2].
 \end{aligned}
$$
Then
$$
 S=\alpha d^2(A+R)+d(d-1)(\lambda-\mathbb E_Q\tau_2).         \tag{4}
$$
In (3) take $K=H_{ij}$ and sum. The two centering terms give
$-2\langle\Lambda,\Sigma\rangle+\|\Sigma\|^2$ inside $A$. Use
$$
 \sum_{ij}F_iF_j\delta_iF_j
 =d^2 F\tau+d\tau\Delta F-\tfrac d2\nabla F\cdot\nabla\tau,
 \qquad
 \alpha\mathbb E_Q[F\nabla F\cdot\nabla\tau]
 =-2(d-1)(\lambda-\mathbb E_Q\tau_2).
$$
The first follows from $X\cdot\nabla F=dF+\Delta F$, the second by
pairing $L\tau=2(d-1)(\tau_2-\tau)$ with $g$ for the Gaussian generator
$L=\Delta-X\cdot\nabla$. Pairing instead via
$Lg/d=\alpha g[F^2-(1-\alpha F^2)\tau]$ gives
$$
 \frac{2(d-1)}d(\lambda-\mathbb E_Q\tau_2)
 =\alpha\mathbb E_Q[(1-\alpha F^2)\tau^2-F^2\tau].
$$
Expand the square in $V_*$ and use the Stein relation after (3).
At the joint maximizer,
$$
 \frac{S}{\alpha d^2}
 = A+R+\frac{V_*+(2-p)(\lambda-1)-(1+\alpha)D_p}{2}.
$$
By (2)–(3), $\alpha^2 d^2\|J\|^2\le tD_p S$. Thus
$$
 \boxed{ A+R+\tfrac12[V_*+(2-p)(\lambda-1)]
           \ \ge\ \sqrt2(1+\alpha)\|J\|. }                   \tag{5}
$$
Indeed $S/(\alpha d^2)\ge(1+\alpha)\|J\|^2/D_p$ if $D_p>0$.
Apply AM–GM, or use $J=0$ and $S\ge0$ if $D_p=0$.
The untraced test is stronger in general. For example $B^2\le\lambda B$
implies via (3)
$$
 \sum_{ij}\|\Pi_T[(g/Z)F(\mu_{ij}+\alpha F_iF_j)]\|_2^2\le\lambda S.
$$

**Why the suggested sign argument stops.** In [Energies (6)](ENERGIES.md#3-the-scalar-and-coupled-telescoping-identities)
the test $G_\alpha$ satisfies
$(1+\alpha)G_\alpha(x)=1+(\sqrt\alpha/2)\int_0^\alpha
 (1-e^{-s x^2/2})s^{-3/2}\,ds$, by integration by parts.
Consequently
$$
 \mathbb E[G_\alpha(F)(\tau_2-\tau)]
 =\frac{\sqrt\alpha}{2(1+\alpha)}
 \int_0^\alpha Z_s(\lambda_s-\mathbb E_{Q_s}\tau_2)s^{-3/2}\,ds .
$$
Here the subscript changes the tilt. Both energies have mean one,
and $1-g_s\le sF^2/2$ justifies the exchange at zero. This integral
does not determine the endpoint in (4). Nor is $V_*$ pointwise
nonnegative. Excluding (1)–(2) together with $N>c$ remains open.

## Coupling every derivative split to the same scale

For $1\le j<d$ let $a$ be an ordered $j$-tuple, $U\in V_{d-j}$,
$P=\delta_a U$ the iterated Gaussian creation, and
$H=P-\mu F$ where $\mu=\mathbb E[U\partial_a F]$. Put
$h_\alpha(x)=\int_0^x g_\alpha(v)\,dv$ with
$g_\alpha(x)=e^{-\alpha x^2/2}$. The scale pairing in (2) is
$$
 v(H)=\mathbb E_Q FH
 = Z^{-1}\mathbb E\!\left[U\partial_a
       \{F g_\alpha(F)-h_\alpha(F)\}\right]
     +\alpha\mu\,\mathbb E_Q[F^2\tau].                        \tag{6}
$$
Indeed stationarity gives $\mathbb E[P h_\alpha(F)]=\mu Z\lambda$.
Move the creations onto $F g_\alpha(F)-h_\alpha(F)$ by adjointness
and use the Stein relation after (3). For $a=(i,j)$, for example,
the differentiated expression divided by $g$ is
$$
 -\alpha\{F^2 F_{ij}+F(2-\alpha F^2)F_iF_j\},
 \qquad F_{ij}=\partial_i\partial_j F .
$$
The projected products in [Part 13](PARTS_11_14.md) are linear
combinations of these directions at the corresponding split. Indeed
the top projection of a product $UV$, with $V\in V_j$, is obtained
by replacing the coordinates in the leading homogeneous term of $V$
by creations acting on $U$. Both expressions are in order $d$ and
have identical leading term.

For **one list** $(H_l)$ containing any such splits together, write
$B_{lk}=B(H_l,H_k)$, $v_l=v(H_l)$. Then
$$
 tD_p (B_{lk})-vv^\top\succeq0 .
$$
Apply (2) to each linear combination. In particular for a matrix
direction $H$ and a second split $K$ the necessary cross term is
$$
 (tD_p B(H,K)-v(H)v(K))^2
 \le (tD_p B(H,H)-v(H)^2)(tD_p B(K,K)-v(K)^2).
$$
If $D_p=0$ all pairings vanish and one retains $B\succeq0$ separately.
For the product directions $K_{ab}$ of a single split $j,d-j$,
multiply the diagonal inequalities by $w=j!(d-j)!/(d!)^2$ and sum.
The norm formula in the audit gives the explicit budget
$$
 w\sum_{ab}v(K_{ab})^2
 \le tD_p\left(\lambda\mathcal G_j-w\sum_{ab}\mathbb E_Q K_{ab}^2\right),
 \qquad \mathcal G_j=w\sum_{ab}\mathbb E K_{ab}^2.
$$
Only the unweighted norm sum is determined here by contractions.
Bounding the tilted sum from below at a violating pair is still open.

## Disjoint products

For $F=m^{-1/2}\sum_{b=1}^m\prod_{i=1}^d X_{bi}$ on independent
coordinates, stationarity at every fixed scale follows by symmetry.
Flipping two signs in one block forces the Hermite indices to have
equal parity within that block. Flipping one sign in every block
forces an odd number of all-odd blocks. Total order $d$ leaves just
one block of first powers, and permutations equalize the coefficients.
Here $\Delta F=0$, $\Sigma=I/(md)$ and $J=0$ by the same symmetries.
More explicitly, $F^2\tau\Lambda$
is $F^2\nabla F\nabla F^\top/d$. Flipping a single sign in each block
can reverse the sign of either entry of a cross product while preserving
$F^2$, and the coordinates are transitive.

For fixed $d,\alpha$, both $\tau$ and $\tau_2$ are averages of
independent unit-mean block energies, hence converge to one in $L^2$.
The central limit theorem and boundedness of $x^2e^{-\alpha x^2/2}$
give $\lambda\to1$ and $A\to1/(1+\alpha)$ since
$\|\Lambda-\Sigma\|^2=1-1/(md)$ almost surely. Thus
$S\to\alpha d^2/(1+\alpha)$. No local maximality is assumed here.

## A planar harmonic where the second split matters

For $d\ge5$ on the plane write $z=X+iY=\sqrt{2s}\,e^{i\theta}$.
The radius variable $s$ is exponential of mean one and $\theta$ is
independent uniform. Take
$$
 F=\sqrt{2/d!}\ s^{d/2}\cos(d\theta).
$$
This is a unit harmonic chaos. It is stationary at every scale by
reflection and the sign reversal under rotation by $\pi/d$. Indeed
these symmetries leave only the cosine of frequency $d$ in the
order-$d$ projection of the conditional sign. Direct differentiation
gives $\Sigma=I/2$, $\tau=s^{d-1}/(d-1)!$ and
$\tau_2=s^{d-2}/(d-2)!$. Here $\lambda<1$ by strict negative
covariance of $\tau$ with the angular average of $g$, which decreases
in $s$. This example separates tests at stationary points. It does
not satisfy (1).

The $H_{ij}$ span the sine of frequency $d$ with radial factor $s^{d/2}$
and the two real modes of frequency $d-2$. Indeed the trace vanishes,
the skew part generates rotations and the two symmetric traceless
parts have independent leading terms of frequency $d-2$. In order
$d$ the leading homogeneous term determines the polynomial. The rotation
direction has zero Hessian along the orbit, and its cross terms vanish
by angular orthogonality. For $j=1,2$ the frequency $d-2j$ occurs in
the order-$d$ projection of $z^{d-j}\bar z^j$. This projection equals
$(\bar z-2\partial_z)^j z^{d-j}$, by creation on the harmonic
$z^{d-j}$. It also lies in the complex span of Part 13's projected
products of derivatives of orders $j,d-j$, since the derivatives of
$F$ span $z^{d-j},\bar z^{d-j}$ and $z^j,\bar z^j$ respectively.

Expanding the creations gives multiples of $z^{d-2j}L_j(s)$, where
$$
 L_1=d-1-s,\qquad
 L_2=s^2/2-(d-2)s+(d-2)(d-3)/2 .
$$
By $\int_0^\infty e^{-s}s^k ds=k!$ the normalized real modes are
$\sqrt{2j!/(d-j)!}\,s^{(d-2j)/2} L_j(s)$ times cosine or sine of
frequency $d-2j$. The angular weight has period $\pi/d$. Products
of different frequencies in $V_d$ have no surviving Fourier mode,
and squares at frequencies strictly between zero and $d$ contribute
only their angular mean. Thus the corresponding eigenvalue of $B$ is
$$
 \lambda-\beta_j,\qquad
 \beta_j=\frac{j!}{(d-j)!}\,\mathbb E_Q[s^{d-2j}L_j(s)^2].
$$
In particular $\beta_1<\lambda<\beta_2$ passes all matrix tests
$B(H,H)\ge0$ and $\|BH\|^2\le\lambda B(H,H)$ for matrix directions
$H$, yet fails even the scalar test for a second split.

**Finite instance.** At $d=5,\ \alpha=21/100$ the
[interval checker](../research/conjecture-K/code/uniform-chaos-codex-a6e3/continuation.py)
certifies these strict signs. It integrates the three nonnegative
polynomials $s^4/24$, $s^3(4-s)^2/24$ and $s(s^2/2-3s+3)^2/3$
against $e^{-s}$ times the angular average $e^{-v}I_0(v)$,
$v=\alpha s^5/240$. This is the defining angular integral of the
modified Bessel function after using $2\cos^2 x=1+\cos(2x)$.
On each of 3000 cells of width $1/100$ the decreasing average lies
between its endpoint values. Polynomial masses use integration by
parts, with the remaining mass beyond 30 bounded using the last
average and zero. Arb runs at 180 bits and requires certain signs.

**Every sufficiently large order.** Let $E$ be an independent
mean-one exponential, $Y_0=\log(E/\cos^2\theta)$,
$C_0=\exp(\mathbb E Y_0+1/2)$ and $\alpha_d=C_0 d!/d^d$.
The angular average at $s$ is exactly $\Pr(S_d\ge s)$ with
$S_d=d\exp((Y_0-\log C_0)/d)$, since $\cos^2(d\theta)$ has the
same law as $\cos^2\theta$. Write $f_d(s)=e^{-s}s^{d-1}/(d-1)!$,
$x=s-d$, and
$$
 R_1=1+x,\quad
 R_2=\frac{d^2x+d(x^3+8x^2+13x+10)-x^3-10x^2-18x-12}{2s^2}.
$$
Direct differentiation gives
$$
 (f_dR_j)'=f_d-e^{-s}\frac{j!}{(d-j)!}s^{d-2j}L_j(s)^2.
$$
Both primitives vanish at zero. Integrate first to $S_d$ and then
take expectations to obtain
$Z(\lambda-\beta_j)=\mathbb E[f_d(S_d)R_j(S_d)]$.
With $V=Y_0-\log C_0$, $S_d-d\to V$ and
$\sqrt{2\pi d} f_d(S_d)\to1$ by Stirling's formula. The scaled
density is uniformly bounded by evaluating its maximum at $d-1$.
Also $|S_d-d|\le |V|e^{|V|/d}$ and $d^2/S_d^2\le e^{2|V|/d}$.
For $d\ge20$ the two rational factors are therefore bounded by
a constant times $(1+|V|^3)e^{|V|/4}$, integrable since
$\mathbb E e^{a|Y_0|}<\infty$ for $0<a<1/2$ by the exponential
density and the simple zeros of cosine. Dominated convergence gives
$$
 \lim_{d\to\infty}\sqrt{2\pi d}\,Z(\lambda-\beta_1)
 =\mathbb E(1+V)=\tfrac12,\qquad
 \lim_{d\to\infty}\sqrt{2\pi d}\,Z(\lambda-\beta_2)
 =\mathbb E(V/2)=-\tfrac14 .
$$
Thus the distinction between the first two splits persists with
growing order, even in dimension two.
