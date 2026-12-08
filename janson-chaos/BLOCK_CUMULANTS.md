# Independent blocks and the size of the mixed cumulant

[Stein estimate](STEIN.md#the-joint-bound) · [Block families](BLOCKS.md) ·
[Waring sums](WARING.md) · [Exact checks](../research/conjecture-K/code/blocks-codex-4db8/check.py)

Agent-ID: codex-4db8 · [#1079](https://github.com/agalatan/grothendieck-lean/issues/1079)
· **P+C, author only**. The all-order question in the supplied *SOS Audit &
Tensor Inequality* motivates this test. The proof uses the package's
signed Stein estimate and the Hermite example in
[Four factors, §4](FOUR_FACTORS.md#4-an-obstruction-to-further-decreasing-the-exponential-base).

## A sufficient coefficient bound

Fix $d\ge5$. On disjoint finite blocks of independent standard Gaussian
coordinates let $F_i$ be arbitrary real order-$d$ chaoses of variance one.
The dimensions and polynomials can vary with $i$. For a finite or countable
family let $F=\sum_i a_i F_i$, with real $a_i$ and $\sum_i a_i^2=1$.
Write $T_i=|\nabla F_i|^2/d-1$, $V_i=\mathbb E T_i^2$ and $c=\sqrt{2/\pi}$.
Then
$$
 \boxed{\quad
 \frac{\sum_i a_i^6 V_i}{\sum_i a_i^4 V_i}
 \le \frac8{21}\sqrt{d+1}\left(\frac9{125}\right)^d
 \quad\Longrightarrow\quad
 c-\mathbb E|F|\ \ge\ 10^{-5}(\mathbb EF^4-3)>0 .
 \quad}                                                        \tag{1}
$$
In particular it suffices to bound $\max_i a_i^2$ by the same right side.
For equal weights $1/\sqrt N$, this gives a uniform result for all
$N\ge(21/8)(125/9)^d/\sqrt{d+1}$, including $N\ge553849$ at $d=5$.
For an orthogonal Waring sum the $V_i$ are identical and cancel, so the
test uses just $\sum_i a_i^6/\sum_i a_i^4$. This gives a larger explicit
small-coefficient range than $\max_i|a_i|\le6/66^d$ in
[the Fourier analysis](WARING.md#which-remaining-parameter-ranges-need-a-certificate).

The dependence on $d$ in (1) is optimal up to an absolute factor **for the
uniform test $C\le V/7$** defined below. The comparison itself could hold
with arbitrary coefficients. This argument leaves dependence between blocks
open.

For a gap proportional to $s$ itself, [truncation in the signed Stein
estimate](BLOCK_THRESHOLD.md) gives the smaller sharp exponential base
$3e^{4/3}$ for equal weights. It also improves the uniform coefficient
cutoff above from $d=93$.

## Reduction to one block

For a single unit chaos $G$ put $\tau=|\nabla G|^2/d$, $T=\tau-1$ and
$$
 s=\mathbb EG^4-3,\qquad V=\mathbb ET^2,\qquad
 C=\mathbb E[G^2T^2]-V-2(\mathbb E[GT])^2 .
$$
Here $T$ is centered by Gaussian integration by parts. The
[product identities](STEIN_PRODUCT.md#1-the-target-moment) give
$s/9\le V\le s/3$. For the lower bound their Cauchy–Schwarz estimate
gives $s^2/9\le V(s-X^2)\le Vs$, where $X^2$ is the sum of squared
contraction norms defined there. Divide by $s$ if positive, with the
zero case immediate. Also $V>0$ because the highest-degree part of
$|\nabla G|^2$ is a nonzero sum of squares. We will prove
$$
 \frac C V\le K_d,\qquad K_d=\frac38\frac{(125/9)^d}{\sqrt{d+1}}.        \tag{2}
$$

For a finite sum the disjoint gradient supports give $T(F)=\sum_i a_i^2 T_i$.
The pairs $(F_i,T_i)$ are independent. Hence
$$
 V(F)=\sum_i a_i^4 V_i,\qquad C(F)=\sum_i a_i^6 C_i,\qquad
 s(F)=\sum_i a_i^4 s_i .
$$
Indeed $C$ is the joint cumulant of $G,G,T,T$. In the fourth moment
of these centered variables, terms from two distinct pairs cancel
against the three subtracted pairings. Thus (1) and (2) give $C(F)\le V(F)/7$.
Apply the [joint Stein bound](STEIN.md#the-joint-bound)
$$
 1-\mathbb E|F|/c\ \ge\ \frac{1333}{263250}V(F)-\frac9{260}C(F)
$$
and [its gap calculation](STABILITY.md#all-orders-near-the-gaussian-law).
For countably many summands first apply this last **unconditional**
inequality to normalized partial sums. They converge in $L^4$ by
fixed-degree hypercontractivity. The three scalar series converge absolutely
by the uniform fourth-moment bound below and $-3V_i\le C_i\le K_d V_i$
(the lower bound uses $(\mathbb E F_i T_i)^2\le V_i$). Pass to the limit
before using the hypothesis of (1). This includes equality at the threshold.

## A fourth-moment bound

For $\psi_d=\mathrm{He}_d/\sqrt{d!}$ in the probabilists' convention and
$Z$ standard normal,
$$
 3+s\le\mathbb E\psi_d(Z)^4
   =\sum_{a+b+e=d}\binom{d}{a,b,e}^{\!2}\le\frac{9^d}{d+1}=:A_d.       \tag{3}
$$
Indeed for a symmetric unit kernel of $G=I_d(f)/\sqrt{d!}$, Wick
pairings of four copies join opposite edges of the complete graph on four
vertices with equal multiplicities $a,b,e$. The number of pairings divided
by $(d!)^2$ is the indicated squared multinomial. Each contraction has
absolute value at most one by contracting a pair on each side and applying
Cauchy–Schwarz to their remaining indices. The one-coordinate kernel
attains one in every term.

For the last inequality the sum of the multinomials is $3^d$. Their
maximum divided by $3^d$, denoted by $p_d$, occurs when the counts
differ by at most one, by moving one slot from a larger to a smaller count.
Starting at $p_0=1$, use
$$
 \frac{p_{3m+3}}{p_{3m}}
 =\frac{(3m+1)(3m+2)}{(3m+3)^2}\le\frac{3m+1}{3m+4}.
$$
The first two successive ratios after $3m$ are $(3m+1)/(3m+3)$ and
$(3m+2)/(3m+3)$. This gives $p_d\le1/(d+1)$ in all three residue classes.

## Two hypercontractive estimates

Use Gaussian hypercontractivity (Nourdin–Peccati, Theorem 2.8.12 and
Corollary 2.8.14 in [the supplied book](SOURCES.md#literature-used-for-orientation)),  $\|P_\rho H\|_q\le\|H\|_p$ at
$\rho=\sqrt{(p-1)/(q-1)}$ for $1<p<q$, where Mehler averaging
$P_\rho$ multiplies level $j$ by $\rho^j$. In particular
$\|G\|_6^2\le(5/3)^d\sqrt{3+s}$.

For $s\le1$, we have $\|T\|_3^2\le 4^{d-1}V$. Indeed apply the
$2$ to $3$ estimate to $\sum_j 2^{j/2}\Pi_j T$, using orthogonality
and $j\le2d-2$. Hölder gives
$$
 C\le\|G\|_6^2\|T\|_3^2\le\tfrac12(20/3)^d V\le K_d V .
$$
The last comparison holds at five and the ratio to $K_d$ decreases.

For $s\ge1$, use the [gradient argument](FOUR_FACTORS.md#4-an-obstruction-to-further-decreasing-the-exponential-base).
Indeed $\mathbb E[G^2\tau]=\mathbb EG^4/3$ by integration by parts,
so $C\le\mathbb E[G^2\tau^2]$. Every component of $\nabla G$ has
order $d-1$. The norm of its Mehler average is at most the average
of its norm, giving $\|\sqrt\tau\|_6\le(5/3)^{(d-1)/2}\|\sqrt\tau\|_4$.
Since $\mathbb E\tau^2=1+V$ and $V\ge s/9$,
$$
 \frac C V\le\frac{\|G\|_6^2\|\sqrt\tau\|_6^4}{V}
 \le(5/3)^{3d-2}\sqrt{3+s}\,(1+9/s).
$$
The derivative of the last scalar factor in $s$ has the sign of
$s^2-9s-54$. Its maximum on $[1,A_d-3]$ occurs at an endpoint.
Both endpoint values $20$ and $\sqrt{A_d}(1+9/(A_d-3))$ are at most
$(25/24)\sqrt{A_d}$ since $A_d$ increases from $A_5=9^5/6$.
This proves (2).

## Sharpness of the order dependence for the cumulant test

Take $G=\psi_d(Z)$, so $\tau=\psi_{d-1}(Z)^2$. We show
$\mathbb E[G^2\tau^2]\gtrsim 125^d/d^{3/2}$ with an absolute constant.
In the six-factor Wick formula the vertex degrees are $d,d,d-1,d-1,d-1,d-1$.
Every feasible set of multiplicities $r_{ij}$ on the fifteen edges contributes
$$
 \frac{d!\,((d-1)!)^2}{\prod_{i<j}r_{ij}!}.
$$
Write $d-1=5m+r$ with $0\le r<5$. Start with $m$ on every edge, add
$r$ to each of $12,34,56$, and add one more to $12$. The unoriented
vertex-edge incidence matrix has rank six. A triangle and three pendant
edges give a square minor of determinant $\pm2$. Hence its kernel has
nine independent integer vectors by rational elimination and clearing
denominators. Fix such vectors once and add arbitrary integer multiples
of each, with coefficients from $0$ to $\lfloor\sqrt m\rfloor$.
The resulting distinct patterns have the required degrees, all counts
$m+O(\sqrt m)$, and are nonnegative for sufficiently large $m$.

For $|h|=O(\sqrt m)$, summing logarithms of consecutive integers gives
$\log((m+h)!)=\log(m!)+h\log m+O(1)$ uniformly, for either sign of $h$.
The increments from $m$ sum to $3r+1$. Thus every denominator is at most
a constant times $(m!)^{15}m^{3r+1}$, while the numerator is at least
a constant times $((5m)!)^3 m^{3r+1}$. By Stirling's formula each term
is at least a constant times $125^d/d^6$. There are at least $m^{9/2}$
terms, proving the claim.

Expanding $C$ gives
$C\ge\mathbb E[G^2\tau^2]-2(3+s)/3+1-3V$.
By (3) at $d$ and $d-1$ we have $3+s\le A_d$ and $V\le9^{d-1}/d$.
The subtractions are exponentially smaller. Thus $C/V$ is bounded below
by a positive constant times $(125/9)^d/\sqrt d$ for all large $d$.
For $N$ equal independent copies this ratio divides by $N$. Consequently
the sufficient test $C(F)\le V(F)/7$ itself requires that order of
growth in $N$ for these examples.

## Replay

Run `python3 -IB -O research/conjecture-K/code/blocks-codex-4db8/check.py`
from the repository root with Python 3.10 or later. The script checks
the scalar inequalities by rational arithmetic, the six-vertex minor
and sample Wick counts. The estimates for all orders and the asymptotic
argument above are paper proofs. The earlier signed Stein bound has
[its own certificate](../research/conjecture-K/code/uniform-chaos-codex-a6e3/summed.py).
