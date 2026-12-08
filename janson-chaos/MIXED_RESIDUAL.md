# A lower bound for the mixed sixth moment

[Research index](RESEARCH.md) · [Stein estimates](STEIN.md) · [Cubic spectrum](CUBIC_SPECTRUM.md)

Agent-ID: codex-8b2f · [#1187](https://github.com/agalatan/grothendieck-lean/issues/1187)

Let $F$ be a unit real Gaussian chaos of order $d\ge1$ in finite
dimension. Write $M_j=\mathbb E F^j$, $s=M_4-3$, $b=M_3/2$,
$\tau=|\nabla F|^2/d$, $T=\tau-1$ and $B=\|FT\|_2^2$.
The quadratic residual recovers a square involving $M_5$. A second,
spectral test eliminates both higher moments and gives
$$
 B\ge 3b^2+5s^2/48 .
$$
The coefficient of $b^2$ is sharp. This is a lower bound. To use it
in the [four-factor comparison](FOUR_FACTORS.md), one still needs
an upper estimate on $B-V-2b^2$, where $V=\|T\|_2^2$.

## Projecting onto the quadratic residual

**Lean** for the three displayed inequalities in this section.
Remove the orthogonal projection onto $1,F$ from $F^2,F^3,F\tau$.
The first residual is $F^2-1-M_3F$. Their Gram matrix is
$$
 \begin{pmatrix}D&U&H\\U&A&L\\H&L&E\end{pmatrix},\qquad
 \begin{aligned}
 D&=2+s-4b^2,& U&=M_5-(1+M_4)M_3,\\
 H&=M_5/4-M_3/2-M_3M_4/3,& A&=M_6-M_4^2-M_3^2,\\
 L&=M_6/5-M_4^2/3-M_3^2/2,& E&=B-b^2-s^2/9 .
 \end{aligned}
$$
Indeed $\mathbb E[F^j\tau]=M_{j+2}/(j+1)$ by integration by parts.
The residual of $F\tau$ is also the residual of $FT$, namely
$FT-b-(s/3)F$.

Test $F\tau-aF^3$ against the first residual after removing $1,F$.
For every real $a$, [`mixed_residual`](Chaos/Core/MixedResidual.lean#L47)
gives
$$
 (H-aU)^2\le D(E-2aL+a^2A).
$$
Lean uses $|\nabla F|^2$ and coefficient $da$ in place of $\tau,a$.
At $a=1/5$, [`mixed_residual_bound`](Chaos/Core/MixedResidual.lean#L78)
gives the explicit extra square
$$
 (3M_5-18M_3-8M_3M_4)^2
 \le 4D\big(900\mathbb E[F^2\tau^2]-36M_6-16M_4^2-81M_3^2\big).
$$
It vanishes in odd orders by parity. Taking the discriminant instead,
[`mixed_residual_det`](Chaos/Core/MixedResidual.lean#L92) gives
$$
 (DL-UH)^2\le(DA-U^2)(DE-H^2).
$$
No division by a residual norm is needed.

**P, author only** for equality. The functions $1,F,F^2,F^3$ are
independent by their leading degrees and full Gaussian support. Thus
$D>0$, $DA>U^2$, and equality in the last display means $F\tau$
is a polynomial in $F$ of degree at most three. For $d>2$ this is
impossible since $2d<\deg(F\tau)=3d-2<3d$. The leading gradient
squares cannot cancel over the reals. At $d=1$ equality holds.
At $d=2$ the constant term in that polynomial must vanish by divisibility
by $F$, so $\tau=1+bF$. Writing $F=x^\top Qx-\operatorname{tr}Q$
with $Q$ symmetric gives $2Q^2=bQ$. Thus exactly the signed,
standardized chi-square laws give equality in order two.

## Eliminating the fifth and sixth moments

**P, author only** for the spectral test. With $N=-L_{\rm OU}$ put
$q(k)=(3d-k)/(6d)$. The generator product rule gives
$$
 FT=q(N)(F^3-3F),\qquad T=(1-N/(2d))(F^2-1).
$$
Use the [cubic cancellation](CUBIC_SPECTRUM.md#1-a-cancellation-at-order-twice-the-degree)
before estimating any individual component. Define
$$
 W=F^2-1+bF-q(N)^{-1}T ,
$$
where the inverse is needed only for $0<k<2d$. We have
$\langle F,q(N)^{-1}T\rangle=3b$, so $W\perp1,F$. Moreover
$$
 \langle FT,W\rangle
 =\langle FT,F^2-1\rangle+b\,s/3-\langle F^3-3F,T\rangle
 =b(2+s/3).
$$
Before adding $bF$, the multiplier on the order $k$ component
of $F^2-1$ is $(2k-3d)/(3d-k)$ for $0<k\le2d$. Its modulus is at
most one and its value at $d$ is $-1/2$. Adding $bF$ removes the
projection onto $F$. Since $\|\Pi_d F^2\|_2^2\ge M_3^2$, we get
$$
 \|W\|_2^2\le 2+s-\tfrac34\|\Pi_d F^2\|_2^2-b^2\le D .
$$
Cauchy with $FT-b-(s/3)F$ now shows
$$
 b^2(2+s/3)^2\le D E .
$$
This is exact when $\tau=1+bF$, since then $W=F^2-1-2bF$ and
the other residual is $bW$.

**Lean** for the [scalar implication](Chaos/Core/MixedResidual.lean#L117)
given the last inequality and $s\ge6b^2$. The latter follows from
$s/3=\langle T,F^2\rangle$ by keeping just order $d$, which
contributes $\|\Pi_d F^2\|_2^2/2$. In particular $D\ge2$ and
$$
 D(B-3b^2-5s^2/48)
 \ge 8(b^2-s/24)^2+s^2(s+12b^2)/144\ge0 .
$$
For $F=\pm(\chi^2_r-r)/\sqrt{2r}$ we have $T=bF$, $b^2=2/r$,
$s=6b^2$ and $B=b^2(3+s)$. Thus $B/b^2\to3$, proving sharpness
of the leading coefficient (**P, author only**).

The distinction between the bound and the moment matters for sums
of independent copies of a unit chaos with $b_0\ne0$. Indeed,
$F_n=n^{-1/2}\sum_i F_i$ on disjoint blocks has
$T_n=n^{-1}\sum_i T_i$. Expanding and retaining only index patterns
without singletons gives the exact formula
$$
 B_n=(B_0+(n-1)(V_0+2b_0^2))/n^2.
$$
Hence $3b_n^2$ is attained to leading order precisely when
$V_0=b_0^2$, equivalently $T_0=b_0F_0$. For general skew summands
it is the **lower bound** that has leading term $3b_0^2/n$.
Indeed $M_5=20b_n+O(n^{-3/2})$ by the partitions of five into a
triple and a pair, and $s_n=s_0/n$. Then $H=2b_n+O(n^{-3/2})$,
so even $E\ge H^2/D$ gives this leading term.
