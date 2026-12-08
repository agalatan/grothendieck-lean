# Multilinear slices, heat flow and diagonal resonance

[Stein sum](STEIN.md) · [Derivative energies](ENERGIES.md) · [Diagonal drift](DRIFT.md) · [Gradient squares](GRAM.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Scalar checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/elementary.py) · [Drift checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py)

The source is the supplied Round 11 and *Granular* Parts 1–3
([input G](SOURCES.md)). For the cubic drift and a separate obstruction
at large values see [the ray calculation](TAILS.md).
The slice identities in Theorems 12.1 and 13.2 hold. The covariance
sum admits a quantitative comparison near independence, although its
individual signed terms can go the wrong way in **every** degree.
The last sections correct the resonance coefficient in Proposition 12.3
and determine the global sign pattern of the second derivative in
Proposition 13.1. The [all-order Lean proof](Chaos/Core/EntropyStrict.lean)
gives strict comparison for every nonzero real chaos of order $d\ge2$ in
finite dimension. The covariance criterion below quantifies the gap when
the slice dependence is small.

The [exact coordinate envelope](SLICE_ENVELOPE.md) shows why even the full
scalar Euler identity with simultaneous rescaling and smoothing cannot
substitute for compatibility among the slices.

## 1. A comparison from the squared slice covariances

Let $X_1,\ldots,X_n$ be independent standard normals and
$$
 F=\sum_{|e|=d}c_e\prod_{i\in e}X_i,\qquad
 d\ge2,\qquad \sum_e c_e^2=1,\qquad c=\sqrt{2/\pi}.
$$
Write $F=X_iA_i+B_i$, where $A_i=\partial_i F$ and $B_i$ is the
restriction to $X_i=0$. Neither coefficient uses $X_i$. Put
$$
 p_i=\mathbb E A_i^2=\sum_{e\ni i}c_e^2,\qquad
 C_i=\operatorname{Cov}(A_i^2,B_i^2),\qquad
 b_i=\sqrt{\binom{2d-3}{d-2}C_i}.
$$
Each $C_i\ge0$ as proved below. Choose weights $w_i\ge0$ with
$\sum_{i\in e}w_i=1$ on every edge $e$ with $c_e\ne0$.
One can always take $w_i=1/d$. Define
$$
 D=\sum_i w_i b_i,\quad b_*=\max_{i:w_i>0} b_i,\qquad
 J=\sum_i w_i\left(\sqrt{1+p_i}-\mathbb E\sqrt{1+A_i^2}\right).
$$

**Theorem.** For every $R>0$,
$$
 \boxed{\mathbb E|F|\le c(1-J)+\frac2\pi
 \left[2DR+\min\left(\frac{DR^3}{12},b_* R\right)+\frac2R\right].} \tag{1}
$$
In particular the error in square brackets can be replaced by
$2\sqrt{2(2D+b_*)}$, by optimizing the second alternative.
Thus this optimized version gives strict comparison when
$(4/\pi)\sqrt{2(2D+b_*)}<cJ$. It is useful when $D$ and $b_*$
are small relative to the squared Jensen gain. The alternative with
$DR^3/12$ can still be tried when $b_*$ is large.
The gain $J$ is strictly positive by strict concavity and
$\sum_i w_i p_i=1$. The [uniform bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
also gives
$$
 J\ge \frac{1-0.908}{\sqrt2(1+\sqrt2)^2}\sum_i w_i p_i^2 .
$$
Indeed each difference in $J$ equals
$\mathbb E(\sqrt{1+A_i^2}-\sqrt{1+p_i})^2/(2\sqrt{1+p_i})$.
For $x\ge0$, $0\le a\le1$, the ratio
$(x+a)/(\sqrt{1+x^2}+\sqrt{1+a^2})$ is increasing in $x$.
Use its value at zero with $a=\sqrt{p_i}$ and
$\mathbb E|A_i|\le0.908\sqrt{p_i}$.

### Interpolation estimate

For Lipschitz $f,g$ we use
$$
 |\operatorname{Cov}(f(A_i),g(B_i))|\le
 b_i\,\operatorname{Lip}(f)\operatorname{Lip}(g). \tag{2}
$$
Here are the details of the [product argument](ROUNDS.md) used for (2).
Represent $B_i,A_i$ as $I_p(U)/\sqrt{p!},I_q(V)/\sqrt{q!}$,
respectively, with $p=d$, $q=d-1$, symmetric tensors and the
probabilists' Hermite normalization. Set
$$
 I_r^*=\binom pr\binom qr\|U\otimes_r V\|^2,\qquad
 D_r=\binom{p+q-2r}{q-r}.
$$
The squared norm of the degree $p+q$ part of $A_i B_i$ equals
$\|U\|^2\|V\|^2+\sum_{r=1}^q I_r^*$. Indeed symmetrizing $U\otimes V$
exchanges $r$ slots in $\binom pr\binom qr$ placements, each giving
the indicated contraction norm squared. The other chaos levels add
nonnegative squared norms. Thus $C_i\ge\sum_{r=1}^q I_r^*\ge0$.

Interpolate from independence to identical inputs with
$X_\rho=\rho X+\sqrt{1-\rho^2}X'$, $X'$ an independent copy.
Differentiation and Gaussian integration by parts bound the covariance
by the two Lipschitz constants times
$$
 \left(\int_0^1\mathbb E
 \langle\nabla B_i(X),(\nabla A_i)(X_\rho)\rangle^2\,d\rho\right)^{1/2}.
$$
One may first smooth the two tests. In the Wick product formula for
the inner product, one slot is paired by the gradients and $r-1$
more by Gaussian contraction. The coefficient before division by
$\sqrt{p!q!}$ is
$r\,r!\binom pr\binom qr\rho^{r-1}$. This follows by choosing the
gradient slots first and matching the remaining contracted slots.
Embedding the uncontracted slots in the doubled space preserves their
norms and symmetrization contracts. Orthogonality thus bounds the
integral by $\sum_r r^2D_r I_r^*/(2r-1)$. Counting subsets gives
$D_1\ge\binom{2r-2}{r-1}D_r\ge rD_r$, proving (2).

### Proof of (1)

Use the real characteristic function $\phi(t)=\mathbb E\cos(tF)$ and
$$
 L_i(t)=\mathbb E e^{-t^2A_i^2/2},\qquad L(t)=\prod_i L_i(t)^{w_i},
 \qquad m_i=-L_i'/L_i,\qquad m=\sum_i w_i m_i=-L'/L .
$$
For $t\ge0$, $0\le m_i\le t p_i$ by the negative covariance of a
variable with a decreasing function of itself. Conditioning gives
$\phi(t)=\mathbb E[e^{-t^2 A_i^2/2}\cos(tB_i)]$ for every $i$.
Using $F=\sum_i w_i X_i A_i$ in $\phi'$ and then conditioning yields
$$
 \phi'+m\phi=\sum_i w_i\operatorname{Cov}
 \big((m_i-t A_i^2)e^{-t^2 A_i^2/2},\cos(tB_i)\big).
$$
The first entry has mean zero. As a function of $A_i$ its derivative
has magnitude $|x(x^2-2-tm_i)|e^{-x^2/2}$ at $x=t A_i$,
at most $4+tm_i$ since $|x|e^{-x^2/2}\le1$ and
$|x|^3 e^{-x^2/2}\le2$. By (2) the right side is bounded in
absolute value by $4tD+t^2\sum_i w_i b_i m_i$.
Solve for $\phi-L$ with initial value zero. The kernel $L(t)/L(s)$
on $0\le s\le t$ is at most one. For the last term either use
$\sum w_i b_i m_i(s)\le sD$, or bound it by $b_*m(s)$ and use
$\int_0^t m(s)L(t)/L(s)\,ds=1-L(t)$. This gives
$$
 |\phi(t)-L(t)|\le 2Dt^2+\min(Dt^4/4,b_*t^2).
$$

By Jensen $L_i\ge e^{-p_it^2/2}$. Since $\log(a/b)\ge a-b$
for $0<b\le a\le1$ and $e^x-1\ge x$,
$$
 L(t)-e^{-t^2/2}\ge e^{-t^2/2}
           \sum_i w_i(L_i(t)-e^{-p_i t^2/2}).
$$
Integrate against $2\,dt/(\pi t^2)$ on the positive half-line.
The right side integrates to $cJ$ by the absolute-moment formula
$\mathbb E|Y|=(2/\pi)\int_0^\infty(1-\mathbb E\cos(tY))\,dt/t^2$
applied to conditionally centered normals. The formula follows by
scaling and Tonelli, using $t^{-2}=\int_0^\infty s e^{-st}\,ds$
to evaluate $\int_0^\infty(1-\cos t)t^{-2}\,dt=\pi/2$.
Use the bound on $|\phi-L|$ up to $R$ and $|\phi-L|\le2$ thereafter.
This proves (1).

When $D=0$, the same argument with the complex exponential gives
$\mathbb E e^{itF}=L(t)>e^{-t^2/2}$ for every $t\ne0$.
Strictness follows from a nonconstant $A_i^2$ with $w_i p_i>0$.
This proves $\mathbb E|F|^r<\mathbb E|G|^r$ for every $0<r<2$
and standard normal $G$, by integrating $1-\cos(tF)$ against
$t^{-1-r}\,dt$ and scaling. For the complex identity one can also
condition on $B_i$ and use the independence proved next.

## 2. The zero covariance boundary in the original coordinates

From the first contraction in the proof of (2), $C_i=0$ implies
$$
 \langle\nabla A_i(y),\nabla B_i(z)\rangle=0
 \qquad\text{for all }y,z .
$$
Indeed the coefficients of this polynomial are contractions of one
slot, since the polynomials are squarefree. Conversely this identity
makes the spans of the two gradients orthogonal. Each function depends
only on the projection onto its own span, so $A_i,B_i$ are independent.

**Structure for $d\ge3$.** If every edge meets some index with $C_i=0$,
one can select such indices so that every edge meets **exactly one**.
In particular $F$ is Gaussian conditional on the unselected coordinates.
If all $C_i=0$, the nonzero edges are pairwise disjoint.

To see this consider two indices with zero covariance and write
$F=x_ix_jP+x_iQ+x_jR+S$ in the other variables. The two orthogonality
identities above give, by comparing the coefficients of $y_jz_j$ or
$y_i z_i$ and then the constant terms,
$$
 \nabla P(y)\perp\nabla R(z),\nabla Q(z),\qquad
 P(y)R(z)=-\langle\nabla Q(y),\nabla S(z)\rangle,
$$
and the analogous formula with $Q,R$ interchanged.
If $P\ne0$, choose $y$ in the span of the gradients of $P$ with
$P(y)\ne0$, by orthogonal projection. At this $y$ both gradients of
$Q,R$ vanish since they depend only on the orthogonal variables and
have degree $d-2\ge1$ as homogeneous polynomials. Thus $R=Q=0$.
The incident edge sets of two zero-covariance indices are consequently
identical or disjoint. Pick one index for each distinct nonempty set.
If all indices have the property, any two intersecting edges must
share every index and so coincide.

## 3. The exact heat kernel and its two monotonicity regimes

Put $W(x)=w(|x|)$ with
$w(r)=\int_0^\infty s e^{-s^2/2-rs}\,ds$. For $u,v\ge0$ define
$$
 \begin{aligned}
 K(u,v)&=\mathbb E W(\sqrt v+\sqrt u\,G)\\
 &=\frac12\int_0^1\frac{\exp(-vt/[2(1-t+ut)])}{\sqrt{1-t+ut}}\,dt
 =\frac12\int_0^{1/u}\frac{e^{-vs/2}}{(1+(1-u)s)^{3/2}}\,ds .
 \end{aligned} \tag{3}
$$
At $u=0$ the upper endpoint is infinity. In fact integration by parts
gives $w(r)=1-r\int_0^\infty e^{-z^2/2-rz}\,dz
=\tfrac12\int_0^\infty e^{-\alpha r^2/2}(1+\alpha)^{-3/2}d\alpha$.
For the second equality integrate by parts in $\alpha$ and set
$z=r(\sqrt{1+\alpha}-1)$ when $r>0$. Average the Gaussian exponential,
then substitute $t=\alpha/(1+\alpha)$ and $s=t/(1-t+ut)$.
In particular $K(u,0)=1/(1+\sqrt u)$ and $K_v<0$ for $u>0$.

With $\tau=d^{-1}\sum_i A_i^2$ the [Stein identity](STEIN.md) and
conditioning on all but $X_i$ give the supplied Theorems 12.1 and 13.2,
$$
 1-\mathbb E|F|/c=\mathbb E[(1-\tau)W(F)]
 =-\frac1d\sum_i\operatorname{Cov}(A_i^2,K(A_i^2,B_i^2)). \tag{4}
$$
For the unintegrated Gaussian test replace $K(u,v)$ by
$(1+\alpha u)^{-1/2}\exp(-\alpha v/[2(1+\alpha u)])$ on the right
and $W(F)$ by $e^{-\alpha F^2/2}$ in the middle.
Also $\mathbb E[A_i^2 F^2]=\mathbb EA_i^4+\mathbb E[A_i^2 B_i^2]$.
Summing and using $\mathbb E[\tau F^2]=\mathbb E F^4/3$ gives
$$
 \sum_i C_i=\frac d3(\mathbb E F^4-3)-\sum_i\operatorname{Var}(A_i^2).
$$
Thus the right side is nonnegative, with equality characterized above
for $d\ge3$. When every input is split into $M$ independent copies
with coefficients $M^{-1/2}$, the last sum is exactly divided by $M$.

**Sign theorem.** There is a strictly increasing continuous function
$V:(0,\infty)\to(0,\infty)$ such that $K_u(u,v)$ has the sign of
$v-V(u)$. The ratio $V(u)/u$ decreases strictly from infinity to one.
At fixed $v>0$ the kernel is therefore first increasing and then
decreasing in $u$, with a unique maximum.

First $K(u,x^2)$ solves the heat equation in $(u,x)$.
The distributional second derivative of $W$ is
$w''(|x|)-\sqrt{2\pi}\,\delta_0$ since $w'(0)=-\sqrt{\pi/2}$.
Hence for $u>0$
$$
 2K_u(u,v)=\mathbb E w''(|\sqrt v+\sqrt u\,G|)
                   -u^{-1/2}e^{-v/(2u)} . \tag{5}
$$
Let $Y$ have symmetric density $w''(|y|)/\sqrt{2\pi}$, normalized
by the value of $w'(0)$. After multiplying (5) by $\sqrt u e^{v/(2u)}$
its right side becomes
$$
 \mathbb E\exp\!\left(\frac{\sqrt v\,Y-Y^2/2}{u}\right)-1.
$$
At fixed $u$ this increases strictly from a negative value to infinity
by symmetry, giving $V(u)$ and continuity. At fixed $v>0$ the expression
as a function of $1/u$ is strictly convex, starts at zero with negative
right derivative $-\mathbb E Y^2/2$ and diverges to infinity since
$0<Y<2\sqrt v$ has positive probability. The derivative is justified
by $w''(r)=O((1+r)^{-4})$ and the exponent's bounded numerator from
above. This proves uniqueness in the other direction and shows that
$V$ increases strictly onto $(0,\infty)$.

For the ratio, differentiate the middle formula in (3) and change
variables to $z=ut/(1-t+ut)$. At $v=au$ the derivative has the sign of
$$
 \int_0^1(az-1)\,z[1+(1/u-1)z]^{-3/2}e^{-az/2}\,dz .
$$
For fixed $a>0$, normalize the positive density factor. Its mean of
$z$ increases strictly in $u$ because the ratio for larger $u$ to
smaller $u$ is strictly increasing in $z$, so the derivative threshold
$a=V(u)/u$ decreases strictly. It is always greater than one.
As $u\to\infty$ the normalized measure concentrates at $z=1$ since
the mass diverges there and stays bounded on each $[0,1-\epsilon]$.
Thus each fixed $a>1$ eventually gives positive sign. As $u\downarrow0$
the second term in (5) at $v=au$ diverges while $w''\le2$. This gives
the other limit.

**Splitting at the cusp.** The proposed Taylor expansion at the end of
Part 3 is not uniform near $B_i=0$. Already $K(u,0)-1$ has order
$\sqrt u$. A direct uniform replacement suffices. Since $W$ is
$1/c$-Lipschitz, $|K(u,v)-W(\sqrt v)|\le\sqrt u$. Replacing $K$ by
$W(B_i)$ in a summand of (4) costs at most
$p_i\mathbb E|A_i|+\mathbb E|A_i|^3$ before the factor $1/d$.
This summed error is $O_F(M^{-1/2})$ after splitting. The same bound
holds for replacing $W(B_i)$ by $W(F)$, using independence of $X_i$.
The surviving sum is again the Stein identity.

## 4. A negative coordinate contribution in every order

Although $C_i\ge0$, there exist unit squarefree forms of degree $d$
on $2d+2$ coordinates for which an individual covariance in (4) is
**strictly positive**, so the corresponding contribution to the deficit
is strictly negative. Take independent standard normals $Z,X_1,X_2$,
$Y_1,Y_2,Y_3$ and two disjoint products $U,V$ of $d-2$ additional
normals each, with empty products equal to one. Write
$$
 Q=\frac{Y_1Y_2+Y_2Y_3+Y_3Y_1}{\sqrt3},\quad
 A=U\frac{X_1+X_2}{\sqrt2},\quad
 B_\epsilon=V\frac{Q+\epsilon X_1X_2}{\sqrt{1+\epsilon^2}},
 \qquad F=\sqrt{1-\eta^2}\,B_\epsilon+\eta Z A .
$$
All normalizations follow by orthogonality. After dividing by $\eta^2$,
the $Z$ covariance tends to $\operatorname{Cov}(A^2,W(B_\epsilon))$
as $\eta\downarrow0$ by dominated convergence. This limit vanishes
at $\epsilon=0$ and has derivative there
$$
 \mathbb E[(A^2-1)X_1X_2]\,\mathbb E[V W'(VQ)]
 =\mathbb E[V W'(VQ)]>0 .
$$
Differentiation uses Lipschitz continuity, polynomial moments and
$VQ\ne0$ almost surely. Thus small positive $\epsilon$ followed by
small positive $\eta$ works.

To prove the strict sign, diagonalizing the quadratic form gives
$H=\sqrt3 Q$ the law of $N^2-E$, with $N$ standard normal and $E$
independent exponential of mean one. For every $r>0$,
$$
 \Pr(-r<H<0)>\Pr(0<H<r).
$$
Indeed $\Pr(H<0)=\mathbb E e^{-N^2}=1/\sqrt3$. Its density $f$
satisfies $f(-r)=e^{-r}/\sqrt3$, and
$$
 \frac{f(r)}{f(-r)}
 =\sqrt{\frac{3}{2\pi}}\int_0^\infty
             e^{-3z/2}e^{r/2}(z+r)^{-1/2}\,dz .
$$
The ratio equals one at zero, is strictly convex on the positive
half-line by log convexity of each integrand, and tends to infinity.
It must dip below one since the negative half has more mass.
Thus $f(-r)-f(r)$ changes sign once from positive to negative and
its integral on $(0,\infty)$ is positive, proving the assertion.
For fixed $V\ne0$ weight this density difference by the positive
decreasing function $|V|[-w'(|V|r/\sqrt3)]$. Its integral remains
strictly positive, as required.

In fact these examples satisfy strict comparison directly. They are
linear with zero constant term in the independent Gaussian coordinates
consisting of $Z$ and one factor from $V$ when $d\ge3$. For $d=2$
the [second-chaos identity](STEIN.md) applies.

## 5. The diagonal resonance and its finite remainder

The original Round 11 identities need the corrections in
[CROSSING](CROSSING.md) and [GRAM](GRAM.md). Part 1 recognizes both
errors. Its new partition by the column $b$ is disjoint and valid,
though it transforms fewer pairs than GRAM. The corrected crossing
kernel is exactly $1/r^2$ and the centered integral equals one for
a law with no atom at zero. With an atom at zero it instead gives
$\Pr(F\ne0)$. A large asymmetric correlation alone does not force the
bounded-rank representation proposed in the summary of Round 11,
as explained in [TENSORS](TENSORS.md).

For the [diagonal potential](DRIFT.md) at $\beta=2a/d\in(0,1)$ put
$c_r=4^{-r}\binom{2r}{r}$. Proposition 12.3 misses a factor two in
the first term of the series. The correct drift is
$$
 D(\beta)=\frac{1}{4(2-\beta)}
 -\frac{\beta}{4(4-\beta)(1-\beta)}-T_{\ge2}(\beta),\qquad
 T_{\ge2}(\beta)=\frac\beta4\sum_{r=2}^\infty
 \frac{c_r(2r+1)}{(r+2)(r+1-\beta/2)(r-\beta)} .
$$
Indeed $c_1=1/2$ and $2-\beta/2=(4-\beta)/2$. The unique root lies
between $0.653796995327$ and $0.653796995328$ by the
[existing rational certificate](../research/conjecture-K/code/uniform-chaos-codex-a6e3/drift.py).
In particular the proposed interval $(0.641,0.643)$ is wrong.
The damping identity itself is linear interpolation. If $k=1/[4(2-\beta)]$,
mixing the original diagonal with the transformed diagonal in fractions
$1-\lambda,\lambda$ leaves drift $k-\lambda(k-D(\beta))$.
This only adjusts the constant coefficient. The signed remainder still
needs control, and convex interpolation requires $0\le\lambda\le1$.

The entire finite remainder admits the following sharper exact bound.
By termwise monotonicity,
$$
 T_{\ge2}(\beta)\le T_{\ge2}(1)
 =\frac16\sum_{r=2}^\infty c_r\left(\frac1{r-1}-\frac1{r+2}\right)
 =\frac{\log 2-1/6}{6}<\frac18 .
$$
For the first sum integrate $((1-t)^{-1/2}-1-t/2)/t^2$ on $(0,1)$.
The substitution $x=\sqrt{1-t}$ yields
$\int_0^1(x+2)/(x+1)^2\,dx=\log2+1/2$. For the second sum integrate
$t((1-t)^{-1/2}-1-t/2)$ to obtain $2/3$. Tonelli applies throughout.
For instance $\log 2<3/4$ by the strict trapezoid bound for $1/x$
on $[1,2]$.

## 6. The global sign of the diagonal second derivative

Let $\widehat H_\beta$ denote $H_{a,a}-H_{a,a}(0)$ in
[ROUNDS, section 2](ROUNDS.md), allowing any real $0<\beta<1$.
The sign change at infinity asserted in Proposition 13.1 needs a
separate critical case. In fact there is a number
$$
 \tfrac12<\beta_c<\tfrac{21}{40}
$$
with the following **complete** sign pattern of $\widehat H_\beta''(x)$
on $x>0$.

| Range | Signs in order of increasing $x$ |
|---|---|
| $0<\beta\le1/2$ | Positive, then negative, with one simple zero |
| $1/2<\beta<\beta_c$ | Positive, negative, positive, with two simple zeros |
| $\beta=\beta_c$ | Positive except for one double zero |
| $\beta_c<\beta<1$ | Strictly positive |

Thus the second derivative is strictly positive on the whole range
where the exact drift is nonpositive. This does not sign a term
multiplied by $1-\tau$.

**Proof.** Set $z=x^2/2$, $s=t/(1-t)$ and
$$
 P_\beta(t)=(2\beta+1)t^{1/2-\beta}
               +2(1-\beta)t^{3/2-\beta/2}-3t^{5/2}.
$$
Substitution in the diagonal potential gives
$$
 \widehat H_\beta(x)=\frac{1}{4(\beta+2)^2}
 \int_0^1 \frac{P_\beta(t)}{t^{3/2}\sqrt{1-t}}(1-e^{-zs})\,dt .
$$
Here $P_\beta>0$ on $(0,1)$ by comparing the first two powers to
$t^{5/2}$, and $P_\beta(1)=0$. Differentiating twice gives
$\widehat H_\beta''(0)>0$, since the remaining density after
multiplication by $s$ is integrable at zero and one.
Use $(1-2zs)e^{-zs}=2\sqrt s\,\partial_s(\sqrt s e^{-zs})$
and $ds=dt/(1-t)^2$ to integrate by parts. The boundary factors
$P_\beta(t)\sqrt s$ vanish at both ends. We obtain
$$
 \begin{aligned}
 2(\beta+2)^2\widehat H_\beta''(x)
 &=\int_0^1 \sqrt s\,Q_\beta(t)e^{-zs}\,dt,\\
 Q_\beta(t)=-P_\beta'(t)
 &=\frac{4\beta^2-1}{2}t^{-1/2-\beta}
    -(1-\beta)(3-\beta)t^{(1-\beta)/2}+\frac{15}{2}t^{3/2}.
 \end{aligned} \tag{6}
$$
The sign near zero of $Q_\beta$ gives the eventual sign of the integral
as $z\to\infty$ since the exponential suppresses any interval bounded
away from zero. At $\beta=1/2$ it is the **second** power that controls
the tail. More precisely,
$$
 \widehat H_{1/2}''(x)\sim-\frac{\Gamma(7/4)}{10}(2/x^2)^{7/4}.
$$
Indeed the density in (6) after changing variables to $s$ and dividing
by the prefactor is asymptotic to $-s^{3/4}/10$ at zero. Rescale by
$zs$ on a small interval and use exponential domination for the rest.

The sign of $Q_\beta$ is that of the quadratic
$$
 (4\beta^2-1)/2-(1-\beta)(3-\beta)u+(15/2)u^2,
 \qquad u=t^{1+\beta/2}.
$$
Its value at $u=1$ is positive. For $\beta\le1/2$ the signs are
$-,+$ on the open interval. If the crossing corresponds to $s_0$,
multiply the integral in (6) by $e^{s_0z}$. Its derivative is strictly
negative for $z>0$ because the integrand acquires the factor $s_0-s$.
This gives one simple zero. For $\beta>1/2$ the signs are either
nonnegative throughout or $+,-,+$. In the second case use the first
crossing for $s_0$. The derivative now has density of signs $+,-$.
Multiplying that derivative by the exponential associated with the
second crossing gives a strictly increasing function, by the same
calculation. Thus the original rescaled integral has at most one
stationary point, a strict minimum with positive second derivative
if present. Differentiation for $z>0$ is justified by exponential decay.
Since both endpoint signs are positive, a negative value forces
exactly two simple zeros, and a zero without a negative value is double.

Finally the right side of (6) increases strictly in $\beta\ge1/2$.
Writing $B=(1-\beta)(3-\beta)$, we have
$$
 t^{1/2+\beta}\partial_\beta Q_\beta(t)
 =4\beta-\tfrac{4\beta^2-1}2\log t
     +t^{1+\beta/2}(4-2\beta+\tfrac B2\log t)>0
$$
by $B\le5/4$ and $t^{1+\beta/2}|\log t|\le1$.
At $\beta=21/40$ the discriminant $B^2-15(4\beta^2-1)$ is strictly
negative. At $\beta=1/2$ there is a negative value. By continuity and
strict monotonicity the set of parameters above $1/2$ with a negative
value is an initial open interval. Its upper endpoint $\beta_c$ has
a zero at some finite positive $z$. Indeed fix any smaller parameter
in that interval. Its positive signs near zero and infinity hold
uniformly for larger parameters by monotonicity in (6), so the negative
points must stay in a compact subinterval of $0<z<\infty$. Joint
continuity follows by domination for $\beta$ in compact subintervals
of $(0,1)$. This also rules out $\beta_c=21/40$ and finishes the proof.

### Computed enclosure of the transition

The [Arb interval check](../research/conjecture-K/code/uniform-chaos-codex-a6e3/curvature.py)
with the argument below gives
$$
 0.507281733028<\beta_c<0.507281733029 .
$$
This is a curvature threshold, distinct from the [drift zero](DRIFT.md).
Let $J_\beta(z)$ be the right side of (6), and let $\beta_-,\beta_+$
be the two displayed endpoints. At $z_*=8.337550280397393$ the checker
gives $J_{\beta_-}(z_*)<0$. At $\beta_+$ it verifies
$$
 J(z_*)>0,\qquad
 s_0<1/19<-J'(z_*)/J(z_*)<1/15<s_1 ,
$$
where $s_0<s_1$ are the crossings of the density in the $s$ variable.
For the outer inequalities the quadratic above is negative at both
test points. Here the density has signs $+,-,+$. For $\{i,j\}=\{0,1\}$,
the derivative of $e^{s_jz}(J'+s_iJ)$ inserts the factor
$(s_i-s)(s_j-s)$ in the integral, so is strictly positive for $z>0$.
Consequently $e^{s_0 z}J(z)$ decreases up to $z_*$ and $e^{s_1 z}J(z)$
increases from $z_*$. This certifies positivity everywhere at $\beta_+$
using one point and its derivative. The sign classification then gives
the stated strict bracket.

For reproducibility, changing variables to $s$ expresses $J$ as a sum
of three terms with coefficients from (6) in order. With
$a=1-\beta,2-\beta/2,3$ respectively, their integrals for
$(-\partial_z)^k J$, $k=0,1$, are
$$
 \int_0^\infty s^{a+k-1}(1+s)^{-a-1/2}e^{-zs}\,ds
 =\Gamma(a+k)\,U(a+k,1/2+k,z).
$$
This is the defining positive-real integral for Tricomi's $U$.
The checker evaluates it with 220-bit ball arithmetic and requires
strict separation of each comparison.

## 7. A pointwise obstruction after summing all the other pairs

The nodal ray of Proposition 13.1 compares a bounded core square with
one term diverging to $-\infty$. Other terms can grow at the same
rate on that ray. A modification resolves this issue for both the
Part 1 partition and [GRAM, equation (1)](GRAM.md).

Use the notation of GRAM, $T=\tau-1$, $z_a=\Pi_{2a}T$ and
$R_b(x)=K_{2b/d}(x)-\mathbb E K_{2b/d}(G)$, with $K_\beta$ the
one-dimensional resolvent kernel of [ROUNDS](ROUNDS.md). In the
centered integrand
$$
 \frac{\mathbb EF^4-3}{24}+\sum_{a,b=1}^{d-1}z_a z_b R_b(F)
$$
replace a fixed fraction $\lambda_{ab}\in[0,1]$ of each summand with
$a+b<d$ by its equal-in-expectation expression
$$
 \frac2d H_{ab}(F)\langle\nabla z_a,\nabla z_b\rangle
 -T H_{ab}''(F) z_a z_b .
$$
For $h=\lfloor(d-1)/2\rfloor$ assume only $\lambda_{hh}>0$.
**The resulting full integrand is unbounded below** even on a
single fixed squarefree example in every $d\ge3$. The assertion also
holds if one further transfers the constant diagonal gradient terms
to the drift as in GRAM.

Indeed take
$$
 F=(x_1\cdots x_d+y_1\cdots y_d)/\sqrt2,\qquad
 x=(\rho,\ldots,\rho,0).
$$
In $y$ take $h$ entries equal to $R\to\infty$ and at least two zeros.
For odd $d$ take all remaining entries zero. For even $d=2h+2$ take
exactly two zeros, one entry $\sqrt3$ and $h-1$ entries one besides
the $h$ growing entries. Thus $F=0$ and
$T=\rho^{2d-2}/(2d)-1$ can be any prescribed positive constant.
Writing $S_j(x)=\sum_{|J|=j}\prod_{i\in J}(x_i^2-1)$, counting
the omitted coordinate in each gradient square gives
$$
 z_j=(1-j/d)(S_j(x)+S_j(y))/2.
$$
Every $z_j$ and its gradient are $O(R^{2h})$, and for $j<h$ both
are $o(R^{2h})$. Also $z_h\sim (1-h/d)R^{2h}/2$ and
$\nabla z_h=o(R^{2h})$ since its sole leading product uses only
growing entries. In even degree the coefficient of $R^{2h}$ in
$S_{h+1}(y)$ vanishes because the fixed entries contribute
$-1-1+2=0$ to their sum of centered squares.

Before any replacement the nonconstant part of the integrand is
$T\sum_b z_b R_b(0)=O(R^{2h})$. Among replaced pairs with
$a+b<d$, those with both indices at least $h$ consist only of
$(h,h)$ and, in even degree, $(h,h+1),(h+1,h)$. Thus all gradient
products are $o(R^{4h})$, and the only leading change is
$$
 -\lambda_{hh}\big(R_h(0)+T H_{hh}''(0)\big)z_h^2+o(R^{4h}).
$$
By (6) or the positive integral before it, $H_{hh}''(0)>0$.
Choose $T$ large enough to make the bracket positive. The resulting
negative values also persist on open sets by continuity. The conclusion
concerns these specified pointwise representatives of the expectation.

## 8. Scope of the other proposed tests

* **Scalar inequalities in Proposition 12.2.** For standard normal $G$
  and $a\ne0$, put $x=|b/a|$. The excess over $|b|$ is
  $2|a|(\varphi(x)-x\Pr(G>x))$ with $\varphi$ the standard normal density.
  The derivative of $\Pr(G>x)-x\varphi(x)/(1+x^2)$ is
  $-2\varphi(x)/(1+x^2)^2$ and its limit is zero. This proves the
  proposed upper bound $c|a|e^{-x^2/2}/(1+x^2)$.
  For the second inequality let $s=\mathbb E\operatorname{sgn}(aG+b)$.
  The Gaussian first moment of this sign has magnitude $ce^{-x^2/2}$.
  Squaring $|s|=\Pr(|G|\le x)$ and enclosing the resulting square in
  the disk of radius $\sqrt2 x$ gives $s^2\le1-e^{-x^2}$, strictly
  for $0<x<\infty$. Thus Cauchy gives
  $\mathbb E|aG+b|\le\sqrt{c^2a^2+b^2}$ with the claimed strictness.
  The triangle estimate in the supplied high-influence application has
  the right symbolic root but its quoted $0.97743$ is too small.
  At $p=0.99$ the majorant divided by $c$ is
  $\sqrt{2^{4/3}/3}\sqrt{0.99}+0.1/c>0.9\cdot0.99+0.12>1$
  since $\pi>3$. Thus the upper root exceeds $0.99$.
  The [existing $p_i\ge0.954$ test](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md)
  is stronger.
* **Tilted coordinates.** Under the density proportional to
  $e^{-\alpha F^2/2}$ against the Gaussian law, completing the square
  gives conditional variance $(1+\alpha A_i^2)^{-1}$ and conditional
  mean $-\alpha A_i B_i/(1+\alpha A_i^2)$. The reduction of the
  conditional **second moment** from one is
  $\alpha A_i^2(1-\alpha B_i^2/(1+\alpha A_i^2))/(1+\alpha A_i^2)$.
  It can be negative. Also a diagonal sum of these moments omits the
  off-diagonal entries of the [influence matrix](TENSORS.md).
* **Heat interpolation.** The unweighted integral of the gradient of
  $\tau_{d-1}$ along the tilted Brownian interpolation does compute
  its own tilted deficit. Its occurrence in the interpolation for
  $\tau_1$ carries the additional factor $(d-1)(1-t)^{d-2}$ by
  [the binomial expansion](ENERGIES.md). The sign of the unweighted
  integral alone does not determine that of the weighted summand.
