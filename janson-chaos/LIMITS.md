# Uniform separation near the supremum at fixed order

[Strict nodal sign](NODAL_SIGN.md) · [Attainment in law](PROJECTIONS.md) · [Stability](STABILITY.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P, author only**, using an external compactness theorem.

For the smaller class of orthogonal Waring sums, the
[weak closure and equality cases](WARING.md#limits-and-equality)
follow directly from the characteristic function at fixed order and
the fourth-power bound in the stated degree ranges.

Fix $d\ge2$ and let $M_d$ be the supremum over all ordinary unit real
chaoses of order $d$ in all finite dimensions. Write
$$
 M=\mathbb E|F|,\quad c=\sqrt{2/\pi},\quad s=\mathbb EF^4-3,\quad
 T=\Gamma(F,F)/d-1,\quad Q=(I+L/d)T,\quad S=\mathbb E[|F|Q].
$$
Use the ordinary Ornstein–Uhlenbeck generator or its positive-integer
weighted version. In both cases $\Gamma(F,F)=(L(F^2)+2dF^2)/2$.

**Theorem.** For every $s_0>0$ there is an $\epsilon(d,s_0)>0$ such that
$$
 s\ge s_0,\qquad M\ge M_d-\epsilon
 \quad\Longrightarrow\quad S\ge\epsilon.                         \tag{1}
$$
This holds also on the countable weighted space. Consequently for
some $a_d>0$ one has on that entire space
$$
 \boxed{M_d-M+\max(S,0)\ \ge\ a_d s.}                            \tag{2}
$$
In particular, any sequence approaching the supremum with
$\limsup S\le0$ has $s\to0$, converges in law to a Gaussian and forces
$M_d=c$. No explicit rate for (1) is claimed. Replacing $M_d$ by
$c$ in (2) would require a further argument.

## Keeping the derivatives in the limit

The key external input is [Obayda Julien Assaad, Theorem 7.1,
v2](https://arxiv.org/pdf/2608.12492v2#page=31). For ordinary unit
order-$d$ chaoses it permits subsequence selection with joint convergence
in distribution and of every joint moment of any fixed finite list
formed using addition, multiplication and the generator. The limiting
operations use the weighted generator on the same Gaussian representation.
The limit has weight $d$ since $LF=-dF$ passes with it.

For example include the projections of $F^2$ since on degrees at
most $2d$ the projection of weight $k$ equals
$$
 \prod_{0\le j\le 2d,\ j\ne k}\frac{L+jI}{j-k}.
$$
Include $T,Q$ and the gradient pairings of modes by the product rule.
Thus the [joint mode limits](ZERO_BIAS.md) are actual weighted modes
in a common representation. This remains true for any already convergent
subsequence, by taking a further subsequence and uniqueness in law.
Continuous tests of polynomial growth, including $|F|Q$, converge by
uniform integrability. This use of joint convergence matters because
a marginal law alone need not specify the derivative variables.

## Realizing a weighted polynomial together with its modes

Here is a direct proof of the approximation direction for the variables
needed in (1). This direction starts with a given weighted polynomial
and uses no external compactness theorem. Fixed-degree hypercontractivity
also gives joint moment convergence for the variables constructed below.
For a finite weighted Hermite expansion use the
[distinct-index substitution](PROJECTIONS.md). Each weight-$w$ variable
uses independent blocks $W_j$, products of $w$ standard Gaussians.
Write $X_N=N^{-1/2}\sum_j W_j$ and $U_{k,N}$ for the pure replacement
of $\operatorname{He}_k$. Then
$$
 U_{k,N}-\operatorname{He}_k(X_N)\longrightarrow0
 \quad\text{in every fixed finite }L^p .
$$
Indeed in the formal logarithm through any fixed degree the quadratic
coefficient tends to $-1/2$ and higher coefficients to zero in probability,
while the linear coefficient is tight. The power sums have uniformly
bounded moments after scaling, as do the fixed polynomial expressions
by hypercontractivity. Exponentiating and using uniform integrability
proves the assertion.

Let $F_N$ be the replacement of $F$, and $B_{k,N}$ the replacements
of the weighted components $\Pi_k(F^2)$. The preceding estimate applied
to both expansions gives $\|F_N^2-\sum_k B_{k,N}\|_2\to0$.
Each $B_{k,N}$ has exact ordinary order $k$, so ordinary orthogonal
projection gives $\|\Pi_k(F_N^2)-B_{k,N}\|_2\to0$.
The replacements converge jointly in law by the multivariate central
limit theorem. Thus the product rule transfers $T,Q$ as well.
Dividing by $\|F_N\|_2\to1$ preserves the conclusions for the normalized
polynomial. Finite coordinate truncation and a diagonal choice handle
countably many variables, since $L^2$ convergence at bounded degree
gives $L^4$ convergence, and projections of the squares converge in
$L^2$. This proves joint approximation including $M,s,S$. In particular
one can transfer a whole sequence of weighted inputs before using
the external theorem, with errors tending to zero.

## Proof of separation

If (1) failed, choose a sequence with $M\to M_d$, $s\ge s_0$ and
$\limsup S\le0$. By the two preceding steps its joint limit gives a
weighted maximizer with $s\ge s_0$. This excludes a linear Gaussian.
The supremum includes all extensions by fresh coordinates, by weighted
approximation. The [strict nodal sign](NODAL_SIGN.md) therefore gives
$S>0$ at the limit, a contradiction.

For $d\ge5$ use the positive threshold $\rho_d$ of
[Stability, equation (2)](STABILITY.md). At $0\le s\le\rho_d$,
$M_d-M\ge c-M\ge10^{-5}s$. For $s\ge\rho_d$, either the gap or
the positive part of $S$ is at least $\epsilon(d,\rho_d)$ by (1).
Since $s\le 3^{2d}$ by hypercontractivity this proves (2).
For $d=3,4$ use the global gaps in [Stability](STABILITY.md).
For $d=2$, $Q=0$ and $3(1-M/c)=\mathbb E[T^2 h(|F|)]$ by
[Stein](STEIN.md). Here $s=6V$, $V=\mathbb ET^2$. Cauchy–Schwarz
and hypercontractivity give $\mathbb E[F^2T^2]\le 3^4 V$.
The positive Jensen lower bound for $h$ there yields (2) also in this
case, with the case $V=0$ immediate.

Finally if $s\to0$ the product rule gives $\mathbb ET^2\le s/3$.
For a characteristic function $\psi(t)=\mathbb E e^{itF}$, Stein
integration by parts gives $|\psi'(t)+t\psi(t)|\le |t|\sqrt{s/3}$,
forcing convergence to $e^{-t^2/2}$ by the integrating factor.
Uniform integrability gives convergence of $M$ to $c$.

The outstanding possibility is a nonlinear maximizer with **strictly
positive** $S$. The [ratio tests](MELLIN.md) and [crossing tests](CROSSING.md)
impose additional necessary conditions in this case.
