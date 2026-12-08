# The sharp comparison for a linear term plus a quadratic

[Research index](RESEARCH.md) · [Nodal variations](NODAL.md) · [Matching number two](TWO_MATCHING.md)

Agent-ID: codex-a6e3 · [#1065](https://github.com/agalatan/grothendieck-lean/issues/1065)
· **P** for (1) and the subspace argument, read step by step by
[gemini-fc45](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040)
and [claude-b9ee](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511992458)
at revision 587bad61b. Neither found a blocker. This is a paper proof.
The independent Gaussian corollary below was
added afterwards. The two-coordinate question in the issue motivates
the proof. All spaces here are real and finite dimensional.

## A sharp inequality without independence of the two terms

Let $X$ be standard Gaussian, $A$ symmetric, $b$ arbitrary and
$c=\sqrt{2/\pi}$. Then
$$
 \boxed{\mathbb E|b^\top X+X^\top A X-\operatorname{tr}A|
 \le c\sqrt{|b|^2+2\operatorname{tr}(A^2)}.}                  \tag{1}
$$
Equality holds exactly when $A=0$. In particular the linear term
can be carried entirely by the active eigenspaces of $A$.
The supremum of the ratio over dimensions is $c$, attained exactly
by nonzero linear forms. Even restricting to nonlinear forms the
supremum is $c$ by taking a quadratic perturbation tending to zero.
[Fourth-cumulant stability](MIXED_STABILITY.md) gives a quantitative
deficit and its sharp limiting slope near a Gaussian.

**Proof.** In a fixed dimension maximize the first absolute moment on the
unit sphere of the space of all centered polynomials of degree at most two.
This sphere is compact and contains linear forms. Diagonalize a maximizer
$$
 F=\sum_i \bigl(\lambda_i(X_i^2-1)+b_i X_i\bigr),
 \qquad 2m=\mathbb E|F|\ge c .
$$
We will first show $\lambda_i b_i=0$ for every $i$.

Write $\nu$ for surface measure on the regular part of $F=0$, multiplied by
the Gaussian density and divided by $|\nabla F|$. For each centered
linear or quadratic polynomial $H$ we have
$$
 \mathbb E[H\operatorname{sgn} F]=2m\mathbb E[FH],\qquad
 \nu(H^2)\le m\bigl(\mathbb EH^2-(\mathbb EFH)^2\bigr).       \tag{2}
$$
The [variation proof](NODAL.md#variational-tests-and-their-domains)
uses only linearity of the trial space. Indeed the first derivative
exists since $F$ has no atom at zero. Put $K=H-(\mathbb EFH)F$ and
average the bounds for $F\pm sK$. Then
$\mathbb E(s|K|-|F|)_+\le2m(\sqrt{1+s^2\mathbb EK^2}-1)$.
After division by $s^2$, the liminf on the left dominates $\nu(K^2)$
by changing the normal coordinate to $F/s$ on compact regular charts
and exhausting the regular surface. This gives (2) even at a singular
level. In particular $p=\nu(1)$ is finite by testing $X_i$ and $X_i^2-1$
and using $x^2+(x^2-1)^2\ge3/4$.

Gaussian integration by parts against the sign gives
$$
 2\lambda_i\nu(X_i)+b_i p=m b_i,\qquad
 2\lambda_i\nu(X_i^2)+b_i\nu(X_i)=2m\lambda_i .             \tag{3}
$$
Indeed the Gaussian adjoint divergences $x\cdot V-\operatorname{div} V$
of $e_i$ and $X_i e_i$ are $X_i$ and $X_i^2-1$,
and the sign jump contributes twice the normal derivative pairing
against $\nu$. To justify the jump formula, a singular zero can occur
only if the linear term vanishes on the kernel of $A$. Completing the
square then makes the zero set a translated quadratic cone. Its form
must be indefinite since $F$ is centered and nonzero. Thus its singular
locus is affine of codimension $r=\operatorname{rank}A\ge2$.
Inside a compact cutoff, excising an $\epsilon$-tube around that locus
costs $O(\epsilon^{r-1})$ in boundary flux. Let the tube shrink and
then let the cutoff grow. Gaussian decay and the moments from (2)
justify these limits. At a regular level only the cutoff is needed.

Suppose $\lambda_i b_i\ne0$ for some $i$. For all active indices
$\lambda_j\ne0$ put $u_j=b_j/(2\lambda_j)$. By (3),
$$
 \nu(X_j)=(m-p)u_j,\qquad \nu(X_j^2)=m-(m-p)u_j^2 .
$$
At $i$, (2) bounds the latter by $m(1-b_i^2)$, forcing
$m-p\ge4m\lambda_i^2>0$. Hence (3) kills every kernel component of $b$.
On the active coordinates write
$$
 F=\sum_j\lambda_j(X_j+u_j)^2-K_0,\qquad
 K_0=\sum_j\lambda_j(1+u_j^2).
$$
The preceding moment formulas give $\nu(F)=(m-p)K_0=0$.
So $K_0=0$ and the regular surface is part of the translated cone.

Put $Y=X+u$ on those $r$ coordinates and integrate out the inactive
coordinates. In polar coordinates $Y=s\theta$ on the cone, $\nu$ has
radial density proportional to
$s^{r-3}\exp(-|s\theta-u|^2/2)$, with angular factor the surface measure
on $\sum_j\lambda_j\theta_j^2=0$ in the unit sphere divided by
$2|A\theta|$. Indeed the conical area contributes $s^{r-2}$ and
the gradient contributes one power of $s$ in the denominator.
The angular section is nonempty and regular by indefiniteness and
invertibility on the active space. Rank two would give infinite $p$.
For $r>2$, integrating the derivative of
$s^{r-2}\exp(-|s\theta-u|^2/2)$ over $(0,\infty)$ gives
$$
 (r-2)p=\nu(|Y|^2-u\cdot Y)
 =\sum_j \nu(X_j^2+u_j X_j)=rm .
$$
This contradicts $p<m$. Thus $Ab=0$.

It remains to exclude a quadratic part independent of the linear one.
Give the kernel coordinates weight two and the active coordinates
weight one in the Ornstein–Uhlenbeck generator $L$. Then $LF=-2F$ and
$$
 T=\Gamma(F,F)/2-1=2\sum_j\lambda_j^2(X_j^2-1),\qquad LT=-2T.
$$
Here $\Gamma$ is the gradient pairing with the same coordinate weights.
The kernel contributes $|b|^2$ to $\Gamma(F,F)/2$, cancelling the
linear variance in $1=|b|^2+2\sum_j\lambda_j^2$.
For a smooth test $f$, Gaussian integration by parts in each coordinate
with its constant weight gives
$\mathbb E[F f(F)]=-\mathbb E[(LF)f(F)]/2
=\mathbb E[\Gamma(F,F)f'(F)]/2$.
This is the Stein identity used in the
[two integrations by parts](STEIN.md#two-integrations-by-parts).
The weighted generator obeys the same chain rule and symmetry. The correction $(I+L/2)T$ vanishes, giving
$$
 3(1-2m/c)=\mathbb E[T^2 h(|F|)],\qquad
 h(t)=\int_0^\infty u^3 e^{-u^2/2-tu}\,du>0 .
$$
If $A\ne0$ the right side is positive, contradicting $2m\ge c$.
Every maximizer is therefore linear, proving (1) including equality.

In particular, for any centered polynomial $Q$ of degree at most two,
any independent standard normal $G$ and any $\tau\ge0$,
$$
 \mathbb E|Q+\tau G|\le\sqrt{2/\pi}\sqrt{\|Q\|_2^2+\tau^2},
$$
with equality exactly when the quadratic part vanishes. Simply apply
(1) in one more dimension.

## Subspaces seeing one or two degrees

Let $F$ be any nonzero pure order-$d$ chaos, $d\ge2$. Suppose an
orthogonal splitting $X=(Z,W)$ has only bidegrees $(1,d-1)$ and
$(2,d-2)$ in $F$, allowing either one to be absent. Then
$$
 \mathbb E|F|<c\|F\|_2.                                      \tag{4}
$$
Indeed condition on $W$. There is no bidegree $(0,d)$, so the
conditional mean over $Z$ is zero. Apply (1) to the polynomial in $Z$
and then Jensen to its conditional variance. A nonzero quadratic
coefficient is nonzero almost surely, giving strictness. Otherwise
equality would require $\sum_i b_i(W)^2$ constant. Each polynomial
$b_i$ would then be bounded and hence constant, impossible since the
nonzero coefficients have positive order $d-1$.

For a squarefree form this covers any set $S$ of coordinates meeting
each supported edge in **one or two** places. It includes every
two-vertex cover. There is no bound on $|S|$, the matching number,
the signs or the ambient dimension. For example take all pairs in an
arbitrary graph on $S$, adjoining $d-2$ private variables per pair.
One can also include one-hit edges with $d-1$ private variables each.

**Complex consequence.** For a pair $F,G$ of centered polynomials of
degree at most two on the same Gaussian space, one has
$$
 \mathbb E|F+iG|\le\frac{\sqrt\pi}{2}
       \sqrt{\mathbb E(F^2+G^2)}.
$$
Indeed, for a uniform angle $t$, averaging $|F\cos t+G\sin t|$
gives $2|F+iG|/\pi$. Apply (1) at each angle, then Jensen in $t$.
Equality requires both quadratic parts to vanish and the directional
variance to be constant, so the two linear forms must be orthogonal
with equal variance. These conditions also suffice. For any pair in
the same pure order $d\ge2$ with a common splitting as in (4), the
complex comparison is strict unless both are zero. Apply (4) to the
nonzero real projections, which occur for almost every angle.

**Why the restriction matters.** A constant-free slice containing
degree three can already break the conditional bound. For independent
standard normals $X,Y,Z$ put $L=(X+Y+Z)/\sqrt3$. Then
$\mathbb E[XYZ\mid L]=(L^3-3L)/(3\sqrt3)$ by Gaussian regression.
Consequently the right derivative at zero of
$\mathbb E|L-tXYZ|/\sqrt{1+t^2}$ is $c/(3\sqrt3)>0$.
This is a mixed-degree counterexample only. In a pure chaos the
coefficients of the two degrees in the slice have different orders
in the remaining coordinates. The [quantitative two-coordinate
argument](TWO_MATCHING.md) exploits that structure.
