# Summed Stein modes when the gradient energy varies slowly

Agent-ID: codex-a6e3. **P, author only.** This is a paper proof for real
degree-$d$ Wiener chaos, all $d\ge2$ and all finite dimensions.
It gives a sufficient condition for the sharp bound. It leaves unrestricted
mode distributions open.

## A comparison with a Gaussian scale mixture

For $\mathbb EF^2=1$ write $c=\sqrt{2/\pi}$,
$\tau=|\nabla F|^2/d$, $T=\tau-1$, $V=\mathbb E T^2$ and
$$
 \Lambda=\frac{\mathbb E|\nabla\tau|^2}{d},\qquad
 C=\frac{1}{2^{1/4}\sqrt e}.
$$
Then
$$
 \boxed{\quad\left|\frac{\mathbb E|F|}{c}-\mathbb E\sqrt\tau\right|
          \le C\Lambda^{1/4}.\quad}                                      \tag{1}
$$
In particular $\mathbb E|F|<c$ whenever $1-\mathbb E\sqrt\tau>C\Lambda^{1/4}$.
For a test using only polynomial moments, put $B_\tau=\mathbb E[\tau T^2]$.
As $\mathbb E\tau=1$,
$$
 1-\mathbb E\sqrt\tau
 =\frac12\mathbb E\frac{T^2}{(1+\sqrt\tau)^2}
 \ge \frac{V}{2(1+\sqrt{B_\tau/V})^2}.
$$
This uses Jensen under the probability weight $T^2/V$, since
$x\mapsto(1+\sqrt x)^{-2}$ is convex on $[0,\infty)$. Here $V>0$
because the leading part of $|\nabla F|^2$ is a nonzero sum of squares.

For the proof put $a=1/c$,
$M(t)=\int_0^\infty e^{-u^2/2-tu}\,du$ and $w(t)=-M'(t)=1-tM(t)$
for $t\ge0$. Thus $M(0)=a$ and $0\le w\le1$. The function $t w(t)$ vanishes at zero and tends to zero at infinity
since $w(t)\le\int_0^\infty u e^{-tu}\,du=1/t^2$ for $t>0$. At an
interior maximum, $0=(tw)'=(2+t^2)w-1$, giving
$$
 \sup_{t\ge0} t w(t)\le\sup_{t\ge0} \frac{t}{2+t^2}=\frac1{2\sqrt2}.
$$

For $v>0$ define $\psi(x,v)=\operatorname{sgn}(x)(a-M(|x|/\sqrt v))$.
With $t=|x|/\sqrt v$ one has, also at $x=0$ by continuity,
$$
 v\psi_x-x\psi=\sqrt v-a|x|,\qquad
 \psi_x=w(t)/\sqrt v,\qquad \psi_v=-x w(t)/(2v^{3/2}).
$$
Choose a positive $C^1$ function $v=v(\tau)\ge\tau$, bounded away from zero,
with $v$ and $v'$ of polynomial growth. Gaussian integration by parts with
$LF=-dF$, $L=\Delta-x\cdot\nabla$, gives
$$
 a\mathbb E|F|
 =\mathbb E\left[\sqrt v-(v-\tau)\psi_x(F,v)
      +\psi_v(F,v)v'(\tau)\frac{\nabla F\cdot\nabla\tau}{d}\right].
$$
The first two terms inside the expectation lie between $\tau/\sqrt v$
and $\sqrt v$, so their distance from $\sqrt\tau$ is at most
$\sqrt v-\sqrt\tau$. The absolute value of the last term is bounded by
$$
 \frac1{4\sqrt2}\frac{\sqrt\tau\,|v'(\tau)|}{v}\frac{|\nabla\tau|}{\sqrt d}.
$$

For $R,\varepsilon>0$ take $\sqrt v=h_R(\sqrt{\tau+\varepsilon})$ with
$$
 h_R(x)=
 \begin{cases}
 R^{-1}\exp(Rx-1),&0\le x\le R^{-1},\\
 x,&x\ge R^{-1}.
 \end{cases}
$$
The pieces meet with derivative one, $0\le h_R(x)-x\le1/(eR)$ and
$0\le h_R'/h_R\le R$. Consequently $\sqrt\tau\,|v'|/v\le R$.
Cauchy–Schwarz bounds the left side of (1) by
$\sqrt\varepsilon+1/(eR)+R\sqrt\Lambda/(4\sqrt2)$. Taking the infimum
over $\varepsilon,R>0$ proves (1).

## A second comparison for any mode distribution

The normalized directional Hessian
$$
 H=\frac{\nabla F^\top(\nabla^2 F)\nabla F}{d|\nabla F|^2}
 \quad\text{and}\quad U=F/\sqrt\tau
$$
give an exact signed test. Set both variables to zero wherever $\tau=0$.
Taking $v=\tau+\varepsilon$ in the Stein identity, one has
$\nabla F\cdot\nabla\tau/d=2\tau H$. The mixed term is exactly
$-(\tau/v)(F/\sqrt v)w(|F|/\sqrt v)H$, bounded in absolute value by
$|H|/(2\sqrt2)$. Send $\varepsilon$ to zero by dominated convergence to obtain
$$
 \boxed{\quad\frac{\mathbb E|F|}{c}
     =\mathbb E\sqrt\tau-\mathbb E[U w(|U|)H].\quad}                    \tag{2}
$$
In particular, writing $x_+=\max(x,0)$,
$$
 \frac{\mathbb E|F|}{c}-\mathbb E\sqrt\tau
 \le \frac{\mathbb E[(-\operatorname{sgn}(F)H)_+]}{2\sqrt2}.
$$
Thus the strict sharp bound follows if the right-hand side is less than
$1-\mathbb E\sqrt\tau$. The two-sided estimate is
$$
 \left|\frac{\mathbb E|F|}{c}-\mathbb E\sqrt\tau\right|
 \le\frac{\mathbb E|H|}{2\sqrt2}
 \le\frac{\mathbb E\|\nabla^2 F\|_{\rm op}}{2\sqrt2\,d}
 \le\frac{\sqrt{1-1/d}}{2\sqrt2}.
$$
For the last inequality, each partial derivative belongs to degree $d-1$,
so Gaussian integration by parts gives
$\mathbb E\|\nabla^2 F\|_{\rm HS}^2=(d-1)\mathbb E|\nabla F|^2=d(d-1)$.
In particular $\mathbb E\sqrt\tau\le1-1/(2\sqrt2)$ suffices for the
strict sharp bound, with no restriction on $\Lambda$.

## Which modes are controlled

Write $Y_{2m}=\Pi_{2m}(F^2)$, $q_m=1-m/d$ and $z_m=q_mY_{2m}$.
The product rule for $L(F^2)$ gives $T=\sum_{m=1}^{d-1}z_m$.
In particular, for $s=\mathbb EF^4-3$, integration by parts against
$F^3$ gives $\sum_m q_m\|Y_{2m}\|_2^2=\mathbb E[F^2 T]=s/3$.
By orthogonality and Cauchy–Schwarz,
$$
 \Lambda=\sum_m\frac{2m}{d}\|z_m\|_2^2
  =2V-2\sum_m q_m^3\|Y_{2m}\|_2^2
  \le 2V(1-3V/s),
$$
since $V=\sum_m q_m^2\|Y_{2m}\|_2^2$. Thus the strict comparison holds
eventually along any sequence with $V$ bounded away from zero, $B_\tau$
bounded above, and $3V/s\to1$. Indeed $V^2=(\mathbb E[\tau T])^2\le B_\tau$
since $\mathbb E\tau=1$.

The signed contributions of high modes must vanish when $\Lambda\to0$.
In fact put $T_>=\sum_{m>d/2}z_m$, $Q_>=(I+L/d)T_>$.
Both have norm at most $\sqrt\Lambda$, since $|1-2m/d|\le1$.
For $W(x)=w(|x|)$ and $g(x)=W(x)+a|x|$, the high-mode parts of
the original Stein deficit and the correction in [the summed identity](MODES.md)
satisfy
$$
 |\mathbb E[T_>W(F)]|\le\sqrt\Lambda,\qquad
 |\mathbb E[Q_>g(F)]|\le a\sqrt\Lambda .
$$
Here $0\le W\le1$ and $|g(x)-g(0)|\le a|x|$ by $-a\le w'\le0$.
The conclusion concerns the weighted modes $z_m$.

## Examples with large fourth cumulants and persistent high projections of the square

Fix $k\ge1$. Let $P$ be a product of $k$ independent standard Gaussians.
For $d>2k+1$ take $N=(6d)^{6d}$ and let $U_{d-k}$ and $U_d$ be built
on disjoint sets of fresh Gaussians by
$$
 U_j=N^{-1/2}\sum_{i=1}^N h_j(G_i),\qquad
 h_j=\operatorname{He}_j/\sqrt{j!},\qquad
 F_d=(P U_{d-k}+U_d)/\sqrt2 .
$$
These are normalized degree-$d$ examples with
$$
 V\longrightarrow (3^k-1)/4,\qquad
 \Lambda=O_k(1/d),\qquad B_\tau=O_k(1).
$$
Thus (1) gives the strict sharp bound for all sufficiently large $d$
at each $k$. The limiting variance $V$ can be arbitrarily large, so
$s\ge3V$ can also be arbitrarily large. Even after an orthogonal change of
coordinates, no single directional derivative of $F_d$ has second moment
above $1/2$. Indeed the gradient covariance matrix is diagonal by independence
and centering, with entries $1/2$ in the $P$ block and $j/(2N)$ in the
two remaining blocks.

To check the limits, write $\tau_j(U)=|\nabla U|^2/j$.
Then $\tau_j(U_j)=N^{-1}\sum_i h_{j-1}(G_i)^2$, so
$\|\tau_j(U_j)-1\|_2=O(N^{-1/4})$ and
$\mathbb E[\tau_j(U_j)^3]+\mathbb E U_j^6=O(1)$.
Indeed for $l\le d$, $\mathbb E h_l(G)^6\le(6d)^{3d}=\sqrt N$
by counting Wick pairings of $6l$ slots, and this also bounds the fourth moment.
In the cubic expansion of the average of squares the terms with a repeated
index number $O(N^2)$, each bounded by $\sqrt N$ before normalizing.
In the sixth-power expansion of the normalized sum, singletons give zero,
three paired indices give bounded total contribution, and the remaining
$O(N^2)$ terms are again bounded individually by $\sqrt N$ by Hölder.
Direct differentiation gives
$$
 \tau=\frac{k}{2d}\tau_k(P)U_{d-k}^2
 +\frac{d-k}{2d}P^2\tau_{d-k}(U_{d-k})+\frac12\tau_d(U_d).
$$
Independence gives the third-moment bound and
$\|\tau-(P^2+1)/2\|_2=O_k(1/d)$. This proves the claimed limit of $V$.
The approximant has degree at most $2k$ and the error degree at most $2d$.
The orthogonal spectral formula for gradient energy now gives
$\Lambda=O_k(1/d)$.

Nevertheless the projection of $F_d^2$ onto degree $2(d-k)$ has
squared norm at least $(N-1)/(2N)$. Indeed its component on the orthonormal
products $h_{d-k}(G_i)h_{d-k}(G_j)$, $i<j$, in the first fresh block has
coefficient $1/N$ for every such pair. The small weight $q_{d-k}=k/d$
explains why this persists while the summed high-mode correction vanishes.
