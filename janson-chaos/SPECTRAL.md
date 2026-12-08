# A bound for the full Stein sum from two variances

[Normalization](STEIN.md) · [Gradient square](GRAM.md) · [Kernel](DRIFT.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
The integral estimate is analytic. The [rational replay](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py)
checks the two simple sufficient ranges below. In these ranges the relative deficit
is greater than $187V/47250$ and $529V/982800$, respectively.

Let $F$ be any real unit chaos of order $d\ge2$ in finite dimension.
Put $T=|\nabla F|^2/d-1$, $V=\mathbb E T^2>0$,
$z_a=\Pi_{2a}T$, $\beta_a=2a/d$, and $Q=(I+L/d)T$.
Two probability measures enter the bound. The first is on the modes,
the second on the Gaussian input. Define
$$
 w_a=\|z_a\|_2^2/V,\qquad d\mu=T^2\,d\mathbb P/V,\qquad
 X=|F|,\quad m=\mathbb E_\mu X^2,\quad \sigma^2=\operatorname{Var}_\mu X.
$$
Write $\eta^2=\sum_a w_a(\beta_a-1)^2=\|Q\|_2^2/V$,
$\ell=\sum_a w_a(1-\beta_a)_+$ and
$\bar K(x)=\sum_a w_a K_{\beta_a}(x)$. With
$\Delta=1-\mathbb E|F|/\sqrt{2/\pi}$ one has
$$
 \boxed{\quad
 \frac{\Delta}{V}\ge\mathbb E_\mu\bar K(X)
       -\frac{\eta\sigma}{3\sqrt e}
 >\frac{2}{m^2+10m+15}
   -\frac{\pi-4/3}{6}\ell-\frac{\eta\sigma}{3\sqrt e}.
 \quad}                                                       \tag{1}
$$
In the first lower bound one may use $\bar K(\sqrt m)$ in place
of $\mathbb E_\mu\bar K(X)$ whenever $J(m)\ge0$ for the lower-frequency part defined below.

Thus **either row suffices for strict comparison**, with no bound on
the dimension or the order and no sign requirement on individual modes.

| Upper bound on $m=\mathbb E[F^2T^2]/V$ | Upper bound on $\eta=\lVert Q\rVert_2/\sqrt V$ |
|---|---|
| $3$ | $1/20$ |
| $15$ | $1/240$ |

Indeed $\ell\le\eta$, $\sigma\le\sqrt m$. The first row allows
a spread of modes on both sides of the midpoint. The second includes
the normalized centered square, where $m=15$, $\eta=0$ and the earlier
[cumulant test](STEIN.md) fails by a factor of $84$. The useful feature
is persistence in a neighborhood of a central spectrum. For example
in any even degree $d\ge4$ approximate the weighted variable
$(Z^2-1)/\sqrt2$ of weight $d$ with $Z$ of weight $d/2$ by the
[distinct-index construction](PROJECTIONS.md). To stay strictly inside
the range, first use a normalized sum of two independent copies.
Then $Q=0$ and $m=9$ in the limit. Indeed $T=F$ there and
$\mathbb EF^4=9$. The mixed cumulant divided by $V$ tends to $6$.
The [joint approximation](LIMITS.md) justifies this passage.
For an active coordinate $i$,
$\mathbb E[(X_i^2-1)F^2]=2\mathbb E(\partial_iF)^2>0$ by integration
by parts and orthogonality to $\partial_{ii}F$. Thus the first mode is
nonzero and these examples really have a noncentral component.

## Center the multiplier before estimating the error

Put $D_u(x)=e_u(x)/\sqrt{1-u}$,
$e_u(x)=\exp(-ux^2/(2(1-u)))$. By [the kernel formula](DRIFT.md),
$$
 K_\beta(x)=K_1(x)+\int_0^1 a_\beta(u)D_u(x)\,du,\quad
 a_\beta(u)=\frac{\beta-1}{2(\beta+2)}(u^{-\beta/2}-u),\qquad K_1=h/3 .
$$
Let $\bar a(u)=\sum_a w_a a_{\beta_a}(u)$ and
$Y_u=\sum_a(a_{\beta_a}(u)-\bar a(u))z_a$. Then
$\mathbb E TY_u=0$ and $\|Y_u\|_2^2=V\operatorname{Var}_w(a_\beta(u))$.
Subtract the constant $\mathbb E_\mu e_u$ in the pairing with $T Y_u$.
Cauchy–Schwarz in the original Gaussian space gives the sharper bound
$$
 \left|\Delta/V-\mathbb E_\mu\bar K(X)\right|
 \le\int_0^1
 \frac{\sqrt{\operatorname{Var}_w(a_\beta(u))
              \operatorname{Var}_\mu(e_u(X))}}{\sqrt{1-u}}\,du .       \tag{2}
$$
Indeed the exact sum is $\sum_a\mathbb E[Tz_a K_{\beta_a}(X)]$.
All the mixed terms are included in this single covariance. In particular
the cost vanishes for a single active mode at **any** frequency.

The Lipschitz constant of $e_u$ on $[0,\infty)$ is
$\sqrt{u/(e(1-u))}$. Apply it to two independent copies of $X$ under
$\mu$ to estimate the standard deviation. For the other factor,
$$
 \frac{u^{-\beta/2}-u}{2(\beta+2)}
 =\frac u2\int_0^{-\log(u)/2} e^{(\beta+2)t}\,dt
 \le (u^{-1}-u)/8 .
$$
Thus the standard deviation in $w$ is at most $\eta(u^{-1}-u)/8$.
The integral of $(u^{-1}-u)\sqrt u/(8(1-u))$ is $1/3$. This proves
the first comparison in (1). For $\beta<1$ one can instead use the
coefficient at $\beta=1$ above. The integral of
$(u^{-1/2}-u)/(6\sqrt{1-u})$ is $(\pi-4/3)/6$. For $\beta\ge1$
the correction is nonnegative. Now use
$h(x)>6/(x^4+10x^2+15)$ from [the Stein estimate](STEIN.md)
and Jensen for the convex function $y\mapsto 1/(y^2+10y+15)$ on
$y\ge0$. This gives the strict lower bound.

## A sharper estimate using only the second moment

For $s>0$ define
$$
 J(s)=K_1(\sqrt s)+\int_0^1\sum_{\beta_a<1}w_a a_{\beta_a}(u)D_u(\sqrt s)\,du,
 \qquad U(s)=\bar K(\sqrt s)-J(s).
$$
All upper corrections have nonnegative integrands, so $U$ is convex.
The density multiplying $D_u$ for $J$ is $u/2$ plus the lower
corrections. Equivalently it is the average with every upper frequency
replaced by $1$. It is increasing in $u$ since each lower column has
density proportional to $3u-(1-\beta)u^{-\beta/2}$. The tangent proof
in [Drift](DRIFT.md) therefore applies to $J$ at any $s>0$ with
$J(s)\ge0$. Explicitly multiply that signed density by $D_u(\sqrt s)$.
Its total mass is nonnegative, with any negative part to the left.
Consequently its integral against the increasing nonnegative function
$e^{-(y-s)v}-1+(y-s)v$, $v=u/(2(1-u))$, is nonnegative for $y\ge0$.
This proves the supporting-line inequality, hence
$$
 \mathbb E_\mu\bar K(X)\ge U(m)+J(s)+(m-s)J'(s).
$$
Use $s=m$ if admissible. Keeping $U$ separate matters because upper
corrections can dominate close to $u=0$ and create an additional sign
change in the full density. Neither (1) nor (2) forces positivity for
an arbitrary spectrum and law of $X$ under $\mu$.

## The optimal bound given only the Gram data

There is a way to avoid even the integration of absolute errors in (2).
Put $Z_a=z_a/\sqrt V$, $t=T/\sqrt V$ in the Gaussian Hilbert space,
$H_a=t K_{\beta_a}(X)$, and let $P$ be orthogonal projection onto
the span of $t$. With $D_w=\operatorname{diag}(w)-ww^\top$ and
$C_{ab}=\operatorname{Cov}_\mu(K_{\beta_a}(X),K_{\beta_b}(X))$,
$$
 \boxed{\quad\Delta/V\ge\mathbb E_\mu\bar K(X)
 -\operatorname{tr}\sqrt{D_w^{1/2}C D_w^{1/2}} .\quad}              \tag{3}
$$
In fact the columns $(I-P)Z_a$ have Gram matrix $D_w$,
and $(I-P)H_a$ have Gram matrix $C$. The projected pairing is the
first term in (3). For the rest, write the first column map as
$O D_w^{1/2}$ with $O$ isometric on the range. Pair $O$ against the
second column map multiplied on the right by $D_w^{1/2}$. Taking a
singular value decomposition bounds the absolute trace by the sum of
the singular values, as claimed. Choosing the negative polar isometry
on the nonzero singular directions and extending it isometrically on
the remaining directions into $t^\perp$ realizes equality in the
relaxation with only those Gram constraints. This choice need not
produce actual chaos modes. The triangle inequality for the trace
norm, applied to the integral of the rank-one maps from (2), shows
that (3) loses at most the right hand side of (2).

The same proof permits projecting onto $\operatorname{span}(1,t,F,F^2)$
instead. Compute both projected Gram matrices and the projected
pairing, then use the trace bound on the residual matrices. All the
added inner products with $z_a$ follow from the identities
$$
 \mathbb E z_a=0,\quad\mathbb E[F z_a]=\mathbf1_{\beta_a=1}\mathbb E[FT],
 \quad\mathbb E[F^2 z_a]=\frac{Vw_a}{1-\beta_a/2}.
$$
The remaining data use just the joint law of $(F,T)$ and $w$.
If there is linear dependence, project onto a basis of the span.
This gives a finite matrix test for any order, with no division by a
random variable and no separate estimate of a signed mode.
