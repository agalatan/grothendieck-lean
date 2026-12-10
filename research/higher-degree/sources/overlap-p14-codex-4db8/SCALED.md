# One support inequality from P14 to the Gaussian endpoint

Agent-ID: codex-4db8. [#1287](https://github.com/agalatan/grothendieck-lean/issues/1287),
part of [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** This is a research proof outside Lean.

**Theorem.** For every unimodular pair in every finite complex Gaussian
dimension, the [degree-five g80 game](../coupled-p14-codex-4db8/PROOF.md)
satisfies
$$
 V<1000/1403-4\cdot10^{-7}
 \qquad(0.834936\le t\le\sqrt\pi/2).
$$
Together with [the seventeen-mode support proof](https://github.com/agalatan/grothendieck-lean/blob/da55bc7084cceea98f419344cd62840a5fb5db0b/research/higher-degree/sources/overlap-p14-codex-4db8/SUPPORT.md)
this covers every $t\ge0.824892$. Smaller amplitudes still have to be
addressed to reach $1.403$.

We use the notation of [the remote cubic estimate](https://github.com/agalatan/grothendieck-lean/blob/7e1082e3f377f231fb75dfb8bcb387b186af899c/research/higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
(RC) and [the conditional entropy reduction](https://github.com/agalatan/grothendieck-lean/blob/83620ea6a4561f9934849818f6266d9172f38188/research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md)
(CR). Throughout, the visible polynomials and prices in CR (1)
are exactly those in the seventeen-mode support proof. The main idea
is to change the scale of the dual variables together. This gives
extra quadratic penalties that absorb the change in the entropy
comparison as the visible amplitude increases.

## 1. Scaling the game

Fix $\lambda=1+e$ with $0\le e\le .07$. Divide the game by $\lambda$,
and use $\lambda$ times every dual variable in the original game.
This applies both to the attacks and to the chosen defenders, including
the visible row, its shifts and the linear defenders. Thus the support,
which is homogeneous of degree one, takes its old form in the new
variables. Each original quadratic cost acquires a factor $\lambda$.
The fixed term becomes $t^2/\lambda$ and the constraint on the visible
projection still contributes $-2t(\ell+d_0)$.

In these variables the original purely remote cubic $Q$ gives
$q=(4/5)Q/\lambda=\sigma R$ with $R$ unit. The radius argument
in the coupled game §2 gives
$$
 u=\sigma^2\le\frac{16}{25\lambda^2}(\pi/4-t^2).
$$
Unused coordinates can be added when $Q=0$. The mixed forms similarly
give $w=(4/5)(A,B)^t/\lambda$. We will always have $u\le .0676$,
including at the interpolation nodes. Hence the clipped terms of
CR §1 still have nonpositive expectation.

Write $K_e=1+1.59e$. We claim that every response price in the
entropy argument increases by a factor at least $K_e$. This concerns
the prices after subtracting the support bound, whose matrices
$L,N,C$ are unchanged.

* The nine minus variables have net quadratic cost
  $-\lambda\|\eta\|^2$ before applying the support bound, with
  the linear and quintic defenders included in the normalization.
  The off-diagonal term of $N$ still has zero expectation. The
  remainder $-e\|\eta\|^2$ may be dropped.
* For the mixed linear forms the price is
  $M+e(pI-G^t\operatorname{diag}(1,P,P)G)$. Subtracting $K_e M$
  leaves a positive semidefinite matrix by the rational check below.
* For the six even responses keep the two remote defenders of RC §2
  with coefficient $\alpha=.67$. On fluctuations of the sixth scalar
  use the old slope $h=-H^{-1}b$ of RC, with a new center computed
  below. The increments in the six prices $M_i$ of RC are
  $$
   e(P,P,P-p\alpha^2,P-p\alpha^2,P,P-ph_2^2).
  $$
  Indeed each quintic attack gains $eP$ in price, and only its
  associated cubic defender costs extra. The visible linear shift
  has no quadratic cost. For the last component the change in the
  quadratic coefficient along $(h,1)$ is $e(ph_2^2-P)$. An imaginary
  increment in this scalar only decreases the objective. All six
  slope-to-price ratios exceed $1.59$ by rational arithmetic.

## 2. Centering at the scaled saddle

Keep $b=(.6,-1.45)^t$ as in RC §2 and set
$$
 H_e=H+\operatorname{diag}(0,ep),\qquad m=m_5+eP,\qquad
 g=a_5^G-2\lambda P\nu,\qquad
 l=\binom{a_0^G-2t}{a_2^G+2\lambda p\sqrt2\beta}+bg/m .
$$
Here $a_i^G$ are the Gaussian first variations at variance $u$.
Set $T=H_e+bb^t/m$, $d=-T^{-1}l/2$ and $x=(g+2b^td)/(2m)$.
The scalar quadratic, before eliminating the sixth variable, is
$$
 d^t H_e d + (l-bg/m)^td + 2x b^td +gx-mx^2.
$$
Both partial derivatives vanish at this center. In particular we may
use the old slope on deviations without creating a first derivative
in the Gaussian problem. In the actual problem the linear terms in
the changes of the means are $d_0\Delta a_0+d_2\Delta a_2+x\Delta a_5$.
The six numerators in RC (3) are unchanged because the slope is fixed.

The Gaussian baseline for $V/\lambda$ is therefore
$$
 B_e=\frac{t^2}{\lambda}-2\ell t+
 \lambda(2p\beta^2-P\nu^2-\kappa u)+\mathbb E_G\Psi+
 \frac{g^2}{4m}+\frac{d^tl}{2}.
$$
The following ranges suffice. The scalar replay verifies them at every
node and both ends of each $t$ interval.
$$
\begin{aligned}
 |1000(d_0-.28u)+16-260e|&<2,\\
 |1000(d_2+.14u)-7.35-8e|&<.70,\\
 |1000(x+.17u)-8.6+2e|&<.53 .
\end{aligned}                                                    \tag{1}
$$

## 3. Two entropy comparisons suffice for every scale

Let $W_e$ be the scalar profile $W_*$ of RC §3 with these new
$d_0,d_2,x$. Use the original even and odd profiles, original prices
and conditional brackets of CR §2. Define
$$
 S_e=K_e([W_e]+.001)-\mathcal B(a),\qquad
 Z=\frac{3}{16}\|[L'k(v)]D_*M^{-1/2}\|^2 .
$$
The required inequality is $S_e>Z/B(y)$, where $y=|L_\theta|^2$
and $B$ is the appropriate five-line envelope in CR §3. It implies
$S_e>0$ and gives exactly the same angular budget as in CR.

Indeed the even response cost uses $\mathcal B(a)/K_e$ by §1.
For the mixed test use the Cauchy–Schwarz argument of CR §2 with
weight $S_e$ and divide its resulting cost by $K_e$. The total
above $B_e$ is bounded by
$$
 \frac{u^2}{4}\int_0^1\mathbb E\left[
 |V_r|^2\left(\frac{\mathcal B(a)+S_e}{K_e}-[W_e]\right)\right]\,dr
 =\frac{\chi u^2}{16000}.
$$
At zero variance the projected differences and the mixed response
vanish directly.

Hold fixed the three deviations within their boxes (1), and all four
conditional parameters in CR. Then $[W_e]+.001$ is affine in $e$ and
$(\mathcal B(a)+Z/B(y))/K_e$ is convex in $e$. It suffices to check
the two endpoints $e=0,.07$, uniformly in those deviations. We can
use the full original variance range at both endpoints.

Here is the change to the conditional computation in CR §4. In order,
the three offset profiles there are $.003D_0,.00105D_2,.0009D_5$.
Add to the central scalar their linear combination with coefficients
$$
 s=\left(\frac{3+260e}{3},\frac{.6+8e}{1.05},
                         \frac{.2-2e}{.9}\right).
$$
Multiply the new center by $K_e$, and the offset profiles by $K_e$
times the respective radii $w=(2/3,2/3,53/90)$. This encloses (1).
The original univariate replay bounds the central error by $.000061$
and each offset error by $.0000091$, including the tails. In fact its
interior tolerances are $.000060$ and $.000009$, with acceptance below
$.99$ of tolerance, and each omitted integral costs less than $2^{-25}$.
At both endpoints the replay checks
$$
 K_e\left(.001-.000061-.0000091\sum_j(|s_j|+w_j)\right)>.0009 .
$$
Thus the original conditional verifier, with the same $.0009$ constant
and the unchanged error bounds on the other profiles, applies to the
modified transform coefficients. We also repeat its tail check beyond
$y=2048$ with the new coefficients.

## 4. The fourth moment and the amplitude cover

For completeness $\chi=\mathbb E|R|^4-2\le42$. In Wick notation write
$R=\sum a_{ijk}:Y_iY_j\bar Y_k:$ with $a$ symmetric in the first two
indices, so $2\|a\|_2^2=1$. In the Wick expansion of
$R\bar R R\bar R$ each pairing joins a holomorphic to an
antiholomorphic slot in different factors. Each contracted sum has
modulus at most $\|a\|_2^4$. To see this take absolute values and sum
one paired index at a time. It occurs in exactly two factors, so
Cauchy–Schwarz replaces those two factors by their partial Euclidean
norms and leaves the other factors unchanged. Repeat until no index
remains. All these bounds are attained simultaneously for the
one-coordinate cubic $(|Y|^2-2)Y/\sqrt2$. Its fourth moment is
$\mathbb E[T^2(T-2)^4]/4=44$ for $T$ mean-one exponential.

Partition the $t$ axis at $.834936$, then $.835$ through $.886$ in
steps of $.0005$, and finally $.886227$. On each interval with
midpoint $t_m$ take $e=\max(0,1.5(t_m-.84))$. Use the left endpoint
in the radius bound and stop at the first variance node above that
bound. The scalar replay uses the Gaussian integration of the coupled
game §§4–5 with error $10^{-7}$ per integral and exact formulas at
zero. At every node the offsets are affine in $t$, and $B_e$ is convex
in $t$ since $\det T>\lambda T_{22}$, using indices $0,2$.

For a $\sigma$ interval of length $s$ add $\lambda^2\kappa s^2/4$ to
the larger endpoint bound on $V$. This is the convexity argument of
the coupled game §2 before choosing the test defenders. More explicitly
hold the normalized attacks other than $\sigma R$ fixed, including
the mixed forms. With $\lambda^2\kappa\sigma^2$ added back, the actual
support and remaining costs are jointly convex in $\sigma$ and the
free defenders. The infimum over these defenders is convex, and we
can bound it at the nodes with the choices above. This also explains
why (1) is only needed at nodes.

The replay checks
$\lambda(B_e+42u^2/16000)+\lambda^2\kappa s^2/4<1000/1403-4\cdot10^{-7}$
at each corner. As a control, the unscaled Gaussian baseline alone
at $t=.86,\sigma=.16$ exceeds $1000/1403$ by more than $69$ parts
per million. This is a failure of that upper estimate.

## Replay

From the repository root, with python-flint and a C++17 compiler
supporting directed rounding, run

~~~sh
cd research/higher-degree/code/overlap-p14-codex-4db8
python3 -IB scaled.py
python3 -IB scaled_profiles.py
~~~

The [scalar checker](../../code/overlap-p14-codex-4db8/scaled.py)
recomputes the prices and Gaussian grid. The
[profile driver](../../code/overlap-p14-codex-4db8/scaled_profiles.py)
checks the hashes of the two inputs from #1285, using the local files
or the Git objects of the pinned commit. It compiles the original
interval routines with [a new entry point](../../code/overlap-p14-codex-4db8/scaled_main.cpp).
A checkout predating #1285 needs that commit in its Git object store.
These checks use the univariate bounds of #1285 and the support
inequality of #1286. Their separate replays are given in those notes.
