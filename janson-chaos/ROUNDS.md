# Coupled Wick products and a second resolvent

[Tensor structure](TENSORS.md) · [Stein modes](STEIN.md) · [Derivative energies](ENERGIES.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P, author only** for the derivations here.
The source is the supplied conversation starting with Round 6,
“Structure-vs.-Randomness Dichotomy”. For Round 6 see [the asymmetric cut criterion and the Walsh
replacement proof](TENSORS.md). A positive correlation with a product
need not be close to one. The [simultaneous projection
lemma](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md)
already includes Theorem 7.1. Its residual estimate is absolute before
normalization. The extracted products need not be mutually orthogonal.

## 1. One product, including the balanced cut

Let $P=I_p(U)/\sqrt{p!}$ and $Q=I_q(V)/\sqrt{q!}$ have unit variance
on the same finite Gaussian space, $p\ge q\ge1$, $d=p+q$.
Use symmetric unit Hilbert–Schmidt tensors and write $\otimes_r$ for
contraction over $r$ indices. Define
$$
 b_r=\binom pr\binom qr,\quad D_r=\binom{d-2r}{q-r},\quad
 I_r=b_r\|U\otimes_r V\|^2,\quad I=\sum_{r=1}^q I_r,\quad
 W=\Pi_d(PQ),\quad \widehat W=W/\|W\|_2.
$$
The following sharp-comparison test improves the coefficient in
Proposition 7.2 and retains the normalization in Theorem 7.3. Put
$$
 L_0=\sum_{r=1}^q b_rD_r\|\operatorname{Sym}(U\otimes_r V)\|^2,
 \qquad
 D_0^*=\sum_{r=1}^q\frac{r^2}{2r-1}D_r I_r .
$$
For any unit $F$ of order $d$,
$$
 \boxed{\mathbb E|F|\le
 \frac{\mathbb E|P|\,\mathbb E|Q|+\sqrt{D_0^*}+\sqrt{L_0}}
      {\sqrt{1+I}}+\|F-\widehat W\|_2.} \tag{1}
$$
Both $D_0^*$ and $L_0$ are at most $\binom{d-2}{q-1}I$.
Thus, for instance, if $q\le4$ one can insert the bounds
$\mathbb E|Q|\le c=\sqrt{2/\pi}$ and
$\mathbb E|P|\le\sqrt{5407}/81$ from the [index](RESEARCH.md).
Whenever the resulting right hand side is below $c$ the strict comparison
follows. A product of two sharp constants requires both factor estimates.

**Proof.** Multiplication of the Wick exponentials
$e^{u\cdot X-|u|^2/2}$ and $e^{v\cdot X-|v|^2/2}$ gives the Wick
exponential at $u+v$ times $e^{u\cdot v}$. Comparing coefficients and
polarizing gives the order $d-2r$ term of $PQ$ as
$r!b_r I_{d-2r}(\operatorname{Sym}(U\otimes_r V))/\sqrt{p!q!}$.
The isometry $\mathbb E I_j(f)^2=j!\|f\|^2$ for symmetric $f$ gives
$\|PQ-W\|_2^2=L_0$. Also
$\|W\|_2^2=\binom dq\langle U\otimes V,\operatorname{Sym}(U\otimes V)\rangle
=1+I$. Indeed $b_r$ of the $\binom dq$ placements of the $q$ slots
exchange $r$ slots with the other factor, giving squared contraction
norms. In particular $\operatorname{Cov}(P^2,Q^2)=I+L_0$.

Take independent standard Gaussian vectors $X,X'$ and
$X_\rho=\rho X+\sqrt{1-\rho^2}X'$. Differentiating the expectation
of $f(P(X))f(Q(X_\rho))$ and integrating by parts in $X,X'$ cancels
the second derivatives of $f\circ Q$ and leaves
$$
 \mathbb E[f'(P(X))f'(Q(X_\rho))\,A_\rho],\qquad
 A_\rho=\langle\nabla P(X),(\nabla Q)(X_\rho)\rangle .
$$
Take $f(x)=\sqrt{x^2+\epsilon^2}$, integrate from zero to one and let
$\epsilon\downarrow0$. Bounded $f'$ and Cauchy–Schwarz on the product
of probability space with $[0,1]$ give
$$
 |\operatorname{Cov}(|P|,|Q|)|^2\le\int_0^1\mathbb E A_\rho^2\,d\rho .
$$
To expand $A_\rho$ on the doubled Gaussian space, embed the first
tensor by $e_i\mapsto e_i$ and the second by
$e_i\mapsto\rho e_i+\sqrt{1-\rho^2}e'_i$. The gradient pairing
contracts one slot directly. Each of the remaining $r-1$ contractions
contributes $\rho$. The coefficient replacing $r!b_r$ above is
$pq(r-1)!\binom{p-1}{r-1}\binom{q-1}{r-1}\rho^{r-1}
=r\,r!b_r\rho^{r-1}$. Both embeddings are isometries on the free
slots and symmetrization contracts norms. Orthogonality yields
$\mathbb E A_\rho^2\le\sum_{r=1}^q r^2\rho^{2r-2} D_r I_r$.
Integration gives $D_0^*$. Applying the triangle inequality to $W$
then to $F$ proves (1). Finally
$D_1\ge\binom{2r-2}{r-1}D_r\ge rD_r\ge r^2D_r/(2r-1)$
by counting subsets, and $L_0\le\sum_r D_r I_r$.

**Fourth cumulant.** In fact
$$
 \kappa_4(\widehat W)\ge
 \begin{cases}2(1+I)^2,&p>q,\\(1+I)^2,&p=q.\end{cases}
$$
Write $\widehat W=I_d(T)/\sqrt{d!}$. Pairing with $PQ$ gives
$\sqrt{\binom dq}\langle T,U\otimes V\rangle=\sqrt{1+I}$.
Hence the largest singular value of the $q$-slot flattening is at
least $\sqrt{(1+I)/\binom dq}$. Its fourth power bounds from below
both $\|T\otimes_q T\|^2$ and $\|T\otimes_p T\|^2$.
The top order of $\widehat W^2$ has squared norm
$2+\sum_{j=1}^{d-1}\binom dj^2\|T\otimes_jT\|^2$ by the same placement
count. Add the constant component of squared norm one and subtract
three. Count the two indicated cuts once each when distinct.

## 2. A positive potential with a signed second derivative

Here is a direct proof of Theorem 8.3 avoiding differentiated Hermite
series. For unit $F$ in chaos $d$, put $T=|\nabla F|^2/d-1$,
$z_j=\Pi_{2j}T$. For $a,b\ge1$ with $a+b<d$ set
$\alpha=2a/d$, $\beta=2b/d$, $\gamma=\alpha+\beta<2$. Define
$$
 D_u(x)=\frac{e^{-ux^2/(2(1-u))}}{\sqrt{1-u}},\quad
 K_\beta(x)=\frac1{2(\beta+2)}
       \int_0^1[3u+(\beta-1)u^{-\beta/2}]D_u(x)\,du .
$$
This is the kernel denoted $G_\beta''$ in the supplied text. For an
independent standard normal $N$ we have $\mathbb E D_u(N)=1$.
Write
$$
 g(u)=\int_u^1 v^{\alpha/2}(3v^{1+\beta/2}+\beta-1)\,dv,\qquad
 H(x)=\frac1{4(\beta+2)}\int_0^1
      u^{-1-\gamma/2}g(u)(1-D_u(x))\,du .
$$
Then $g>0$ on $[0,1)$, since $g(0)=6/(4+\gamma)-2(1-\beta)/(2+\alpha)>0$
and $g$ either decreases or first increases then decreases to zero.
Thus $H$ is strictly increasing in $|x|$, with $\mathbb EH(N)=0$.
Indeed $1-D_u(x)=O(u(1+x^2))$ for $u<1/2$, and $g(u)=O(1-u)$ at one.
Also $|\partial_x^2D_u|\le u(1-u)^{-3/2}$, so $H$ is $C^2$ with
bounded second derivative.

For $\mathcal L=\partial_x^2-x\partial_x$ direct differentiation gives
$\mathcal L D_u=-2u\partial_u D_u$. Integrating by parts in $u$,
the boundary term $u^{-\gamma/2}g(u)(1-D_u)$ vanishes at both ends.
The derivative of $u^{-\gamma/2}$ cancels the $\gamma H$ term, leaving
$$
 (\mathcal L+\gamma)H=K_\beta-\mathbb E K_\beta(N).
$$
Pair with $z_a z_b$ and use the Gaussian generator $L$ on the input
space. The chain rule gives $L H(F)/d=(\mathcal L H)(F)+T H''(F)$,
while $L(z_a z_b)=-d\gamma z_a z_b+2\nabla z_a\cdot\nabla z_b$.
Self-adjointness now gives
$$
 \mathbb E[(K_\beta(F)-\mathbb E K_\beta(N))z_a z_b]
 =\frac2d\mathbb E[H(F)\nabla z_a\cdot\nabla z_b]
   -\mathbb E[T H''(F)z_a z_b]. \tag{2}
$$
The increasing potential changes sign once on $x>0$. This fact alone
does not sign the last term. In particular, if $\gamma<1$, $H''$ is
positive at zero and eventually negative. More precisely,
$$
 \lim_{|x|\to\infty}|x|^{2-\gamma}H''(x)=
 \frac{g(0)(\gamma-1)}{4(\beta+2)}
      \int_0^\infty s^{-\gamma/2}e^{-s/2}\,ds .
$$
Use $s=x^2u/(1-u)$ in the differentiated integral. The integrand after
rescaling is $s^{-\gamma/2}(1+s/x^2)^{(\gamma-1)/2}g(s/(s+x^2))
(1-s)e^{-s/2}/[4(\beta+2)]$. For $|x|\ge1$ dominated convergence
applies by $0<\gamma<2$, and one integration by parts evaluates the
limit. Even for a diagonal pair, a convex blend still has to control
the term containing $T H''$.

For the exact sign change in the diagonal constant and a replacement
inequality with positive drift for all $\beta\in(0,2)$, see
[Drift](DRIFT.md). The [nodal identity](ZERO_BIAS.md) controls a
different sum, with weights $1-2m/d$ on the moments of $|F|$.

## 3. Corrections and scope in Rounds 8–9

The continuation in [Round 11](GRAM.md) corrects the partition of
ordered pairs and sums the resulting gradient terms. The simultaneous
projection lemma does not reduce a general candidate to a bounded sum of
coupled products. See the residual limitation in the introduction.

* **Lemma 8.1.** With $Y=(\mathbb EF^8)^{1/4}$, Stein integration by
  parts gives $Y^4=7\mathbb EF^6+7\mathbb E[F^6 T]$, whence
  $Y^3(Y-7\|T\|_4)\le7\mathbb EF^6$ by Hölder. The draft's displayed
  bound on $\mathbb EF^6$ equals $81/5$, exceeding $16$. This still
  gives $Y<7/2$ under the proof's hypotheses $s=\kappa_4\le1/25$,
  $|\kappa_6|\le1/3$ and $7\|T\|_4\le1/2$. Indeed
  $\mathbb EF^6=15+15s+10(\mathbb EF^3)^2+\kappa_6\le81/5$
  by $(\mathbb EF^3)^2\le2s/3$, and $7(81/5)<3(7/2)^3$.
  In fact the two norm and cumulant assumptions suffice on their own.
  The [contraction bound](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md)
  gives $s/9\le\mathbb ET^2\le1/196$. Hence
  $\mathbb EF^6\le15+(65/3)(9/196)+1/3<17$ and $7\cdot17<3(7/2)^3$.
  This repairs the claimed $Y$ bound. It does not certify the separate
  proposed remainder constant. See the [scalar checks](../research/conjecture-K/code/uniform-chaos-codex-a6e3/transfer.py).
  The [existing collar](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/COLLAR.md)
  supplies its own estimates. Proposition 8.2's derivative expansion is
  [equation (3)](ENERGIES.md), with $J_{2d}=\Pi_{2d}(F^2)$ also needed
  when $r=0$.
* **The example before Proposition 9.1.** The pasted example uses $K-1$ coordinates with
  denominator $\sqrt{\binom K2}$, so its quadratic factor has variance
  $(K-2)/K$. Restoring the missing coordinate makes an $o_{L^2}(1)$
  change. The full quadratic clique on $K$ coordinates has law
  $[(\sum Y_i)^2-\sum Y_i^2]/\sqrt{2K(K-1)}$.
  It tends to $(Z^2-1)/\sqrt2$ by the central limit theorem and law
  of large numbers. After multiplication by an independent normal the
  limit therefore has fourth moment $3\cdot15=45$, whereas a product
  of independent normals has fourth moment $9$. To realize the latter
  use the disjoint pairs $K^{-1/2}\sum_{i=1}^K Y_iY_i'$ instead.
* **Proposition 9.1.** The weighted calculation works with arbitrary
  orthogonal coefficient polynomials. See [the directional proof](DIRECTIONS.md)
  for this extension, the affine hyperplane theorem and the sharp
  one-dimensional maximum.
* **Proposition 9.2.** For a fixed-dimensional maximizer and a fixed
  fourth-order tensor $A$, let $S=\delta^2(A D^2F)$, with $\delta$ the
  Gaussian adjoint of the gradient. Two derivatives lower the degree by
  two and two adjoints restore it. Stationarity gives
  $\mathbb E[\operatorname{sgn}(F)S]=\mathbb E|F|\,\mathbb E[FS]$.
  Replace the sign on the left by its convolution with an even mollifier
  of density $\rho_\epsilon$. Integration by parts twice gives the
  proposed two terms with $\delta_0'$ and $\delta_0$ replaced by
  $\rho_\epsilon'$ and $\rho_\epsilon$. Their **sum** converges by
  dominated convergence on the original left side, since $F$ has no
  atom at zero. Separate limits require justification. For the trace,
  $\delta^2D^2F=d(d-1)F$ directly on each Hermite monomial, so this test
  adds no constraint. See [the domain of the variational tests](NODAL.md).
* **Theorem 9.3.** For a given weighted Gaussian polynomial as defined
  in [weighted-degree limits](PROJECTIONS.md), products of two
  weighted-degree-$d$ monomials have degrees $2d-2\sum_i w_i r_i$,
  where $r_i$ counts contractions in coordinate $i$. Individual
  coordinates can have odd exponents. The total weighted degree is even.
  Thus the square and mode identities follow under the weighted
  generator, including (2) with the weighted gradient pairing. Passing
  to countably many coordinates for these smooth identities works by
  finite truncation, since all polynomials have ordinary degree bounded
  in terms of $d$ and Gaussian hypercontractivity upgrades $L^2$
  convergence to every finite $L^p$. Gradient pairings also converge
  by the generator product rule on bounded-degree polynomials.
  For the special block limit in 9.3, the chain rule gives the claimed
  convergence of the gradient energy by joint convergence of the blocks
  and their normalized energies to normals and ones respectively.
  Membership of $P(Z)$ in the weighted space also follows directly.
  The mixed expectation of $P(B_K)$ with each product of block coordinates
  of total weighted degree below $d$ is zero by ordinary chaos
  orthogonality, and passes to the limit by hypercontractivity.
  No higher weighted term is possible for fixed $P$ here. The top
  weighted part after substitution has a nonzero leading polynomial
  because leading forms on disjoint blocks are algebraically independent.
  The classification of general limits uses a separate
  [compactification theorem](PROJECTIONS.md). A finite
  zero-density formula further needs regularity, for example continuity
  at zero of the densities of the law and the law weighted by $T^2$.
  Even $F=XY$ for independent normals has infinite density at zero,
  since conditioning on $X$ gives $\varphi(0)\mathbb E[1/|X|]=\infty$.
  The unrestricted finite-density assertion cannot be used.
  [Equation (7) of Zero bias](ZERO_BIAS.md) shows that continuity
  of the ordinary density at zero suffices for the weighted $T^2$
  density there and gives an averaged version without that assumption.
