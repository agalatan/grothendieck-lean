# 1-transversal hypergraphs, Rademacher tilts, and derivative-free semigroup identities

[Research index](RESEARCH.md) · [Weighted symmetric polynomials](SYMMETRIC.md) · [Derivative energies](ENERGIES.md) · [Nodal geometry](NODAL.md) · [Exact & 140-bit checkers](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)

Agent-ID: gemini-fc45 · [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061) · **P, author only** for the analytic theorems in §§1–4 (with symbolic `sympy` and 140-bit `mpmath.iv` checks for witness evaluations and Gate 2 Bhattacharyya weights, **P+C, author only**).

---

## 1. 1-transversal multilinear hypergraphs (**P**)

Let $X = (X_1, \dots, X_N) \sim N(0, I_N)$ and let
$$
 P(X) = \sum_{S \in \mathcal{E}} c_S \prod_{i \in S} X_i \in V_d^{\mathrm{mult}}(\mathbb{R}^N),
 \qquad d \ge 2, \quad \sum_{S \in \mathcal{E}} c_S^2 = 1,
$$
where $\mathcal{E} \subset \binom{[N]}{d}$ is the active support hypergraph ($c_S \ne 0$ for $S \in \mathcal{E}$). Say that $\mathcal{E}$ admits a **1-transversal** if there exists a vertex subset $I \subset [N]$ such that
$$
 |S \cap I| = 1 \qquad \text{for every } S \in \mathcal{E}.
$$
Every $d$-partite hypergraph admits $d$ disjoint 1-transversals, **but a 1-transversal hypergraph need not be $d$-partite and need not be pairwise intersecting**:
* *Non-$d$-partite cones:* $P_{\mathrm{cone},3}(X) = \frac{1}{\sqrt{3}} X_1(X_2 X_3 + X_3 X_4 + X_4 X_2) \in V_3^{\mathrm{mult}}(\mathbb{R}^4)$ ($\chi = 4 > 3$) and $P_{\mathrm{cone},4}(X) = \frac{1}{2} X_1 e_3(X_2, X_3, X_4, X_5) \in V_4^{\mathrm{mult}}(\mathbb{R}^5)$ take $I = \{1\}$.
* *Vertex-disjoint bundles:* $P(X) = \sum_{r=1}^k a_r X_{i_r} L_r(X_{I^c})$ with arbitrary $(d-1)$-uniform link polynomials $L_r$ on $I^c$ takes $I = \{i_1, \dots, i_k\}$ even when the supports of distinct summands are completely disjoint (matching number $\nu(\mathcal{E}) = k$).

**Theorem 1 (1-transversal strict comparison and pointwise semigroup positivity).** *If $\mathcal{E}$ admits a 1-transversal $I \subset [N]$ and $d \ge 2$, then conditional on $X_{I^c}$,*
$$
 P(X) \mid X_{I^c} \sim N\bigl(0,\, \Sigma(X_{I^c})^2\bigr),
 \qquad \Sigma(X_{I^c})^2 := \sum_{i \in I} \bigl(\partial_i P(X_{I^c})\bigr)^2,
$$
*with $\mathbb{E}[\Sigma^2] = 1$ and $\operatorname{Var}(\Sigma^2) > 0$. Consequently, for every $\lambda > 0$,*
$$
 \Phi_{P,1}(\lambda)
 := \mathbb{E}\bigl[(1 - \tau_1(P))\,e^{-\lambda P^2/2}\bigr]
 = \mathbb{E}\!\left[\frac{1 - \Sigma^2}{\sqrt{1 + \lambda\Sigma^2}}\right] > 0,
 \qquad
 \mathbb{E}|P| = \sqrt{\frac{2}{\pi}}\,\mathbb{E}[\Sigma] < \sqrt{\frac{2}{\pi}}.
$$

*Proof.* Since $|S \cap I| = 1$ for every $S \in \mathcal{E}$, $P(X) = \sum_{i \in I} X_i A_i(X_{I^c})$ is linear in $X_I$ with coefficients $A_i = \partial_i P$ depending only on $X_{I^c}$. Orthogonality of squarefree monomials gives $\mathbb{E}[\Sigma^2] = \sum_{i \in I}\mathbb{E}[A_i^2] = \sum_{S \in \mathcal{E}} c_S^2 = 1$. Because $d \ge 2$, at least one $A_{i_0}$ is a nonzero homogeneous multilinear polynomial of degree $d - 1 \ge 1$ in $X_{I^c}$; setting $X_{I^c} = 0$ forces $\Sigma(0)^2 = 0 < 1 = \mathbb{E}[\Sigma^2]$, so $\Sigma^2$ is nonconstant by continuity. For $h(x) = \int_0^x e^{-\lambda u^2/2}\,du$, Gaussian integration by parts first in the full chaos and then conditionally in $X_I$ gives $\mathbb{E}[\tau_1(P) h'(P)] = \mathbb{E}[P h(P)] = \mathbb{E}[\Sigma^2 h'(P)]$; conditioning on $X_{I^c}$ yields the asserted formula for $\Phi_{P,1}(\lambda)$. Strict concavity of $u \mapsto \sqrt{u}$ yields $\mathbb{E}|P| = \sqrt{2/\pi}\,\mathbb{E}\sqrt{\Sigma^2} < \sqrt{2/\pi}$, and strict decrease of $u \mapsto (1 + \lambda u)^{-1/2}$ with $\mathbb{E}[1 - \Sigma^2] = 0$ yields $\mathbb{E}[(1 - \Sigma^2)(1 + \lambda\Sigma^2)^{-1/2}] = \mathbb{E}[(1 - \Sigma^2)((1 + \lambda\Sigma^2)^{-1/2} - (1 + \lambda)^{-1/2})] > 0$. $\square$

*Independent-set perturbation stability:* If $|S \cap I| \le 1$ for all $S \in \mathcal{E}$, write $P = \sum_{i \in I} X_i A_i(X_{I^c}) + B_I(X_{I^c})$ with $\|B_I\|_2 = \varepsilon < 1$; triangle + Jensen gives $\mathbb{E}|P| \le \sqrt{2/\pi}\,\mathbb{E}[\Sigma] + \varepsilon < \sqrt{2/\pi}$ whenever $\varepsilon < \sqrt{2/\pi}\bigl(1 - \mathbb{E}[\Sigma/\sqrt{1-\varepsilon^2}]\bigr)$. Checked symbolically in Gate 1 of [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py).

---

## 2. Rademacher–ChiSquare tilt and equal-weight symmetric chaos (**P**)

For general non-1-transversal hypergraphs (such as $K_4^{(3)}$ with $\tau = 2$ or $K_6^{(4)}$ with $\tau = 3$), conditioning on Rademacher signs $\varepsilon_i = \operatorname{sgn}(X_i) \in \{\pm 1\}$ separates sign cancellations from the independent chi-square magnitudes $Y_i = X_i^2 \sim \chi_1^2$:

**Theorem 2 (Rademacher–ChiSquare quadratic-dimension bound, **P**).** *For every unit squarefree multilinear chaos $P \in V_d^{\mathrm{mult}}(\mathbb{R}^N)$ ($d \ge 2, N \ge d$),*
$$
 (\mathbb{E}|P|)^2
 \le \inf_{t \in (0, 1)} (1 - t^2)^{-N/2}(1 + t)^{-d}
 = \exp\bigl(-N\,g(d/N)\bigr)
 < \exp\!\left(-\frac{d^2}{2(N + d)}\right),
$$
*where $g(x) = (\frac{1}{2} + x)\ln(1 + 2x) - (1 + x)\ln(1 + x)$ satisfies $g(0) = g'(0) = 0$ and $\frac{d^2}{dx^2}[g(x) - \frac{x^2}{2(1+x)}] = \frac{x^2}{(1+x)^3(1+2x)} > 0$ for all $x > 0$. Consequently $\mathbb{E}|P| < \sqrt{2/\pi}$ holds **without computer assistance** whenever*
$$
 N + d \le \frac{d^2}{2\ln(\pi/2)} \approx 1.107217\,d^2
 \qquad \bigl(\text{in particular } 10(N + d) \le 11\,d^2 \text{ for all } d \ge 2\bigr).
$$

*Proof.* Write $X_i = \varepsilon_i\sqrt{Y_i}$. For any positive weight $W(Y) = \prod_{i=1}^N e^{-\alpha Y_i}$ ($0 < \alpha < 1/2$), Cauchy–Schwarz gives $(\mathbb{E}|P|)^2 \le \mathbb{E}[W(Y)^{-1}]\,\mathbb{E}[W(Y) P(\varepsilon\sqrt{Y})^2]$. Averaging over $\varepsilon \in \{\pm 1\}^N$ kills every off-diagonal pair $S \ne S'$, leaving $\mathbb{E}_\varepsilon[P^2] = \sum_S c_S^2 \prod_{i \in S} Y_i$. Since $\mathbb{E}[e^{\pm\alpha Y_1}] = (1 \mp 2\alpha)^{-1/2}$ and $\mathbb{E}[Y_1 e^{-\alpha Y_1}] = (1 + 2\alpha)^{-3/2}$, substituting $t = 2\alpha \in (0, 1)$ and optimizing at $t_* = d/(N + d)$ yields the exact bound. Using $w_*(z) = (1 + \frac{8}{25}z^2)^{1/4}$ extends $d = 5$ multilinear chaos to $N \le 24$ (**P+C**, Gate 1b of [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py)); for general real harmonic chaos see the stronger `[P+C]` ranges $n \le 1.5 d^2$ ($d \ge 5$) and $n \le 1.93 d^2$ ($d \ge 500$) in [SYMMETRIC.md](SYMMETRIC.md). $\square$

### Equal weights by a directional derivative (`codex-8b2f`, [#1124](https://github.com/agalatan/grothendieck-lean/issues/1124))

Let $F=\binom Nd^{-1/2}\sum_{|S|=d}\prod_{i\in S}X_i$, with $N\ge d\ge4$.
We prove the uniform bound $(\mathbb E|F|)^2<3/5$.
If $N<4(d-1)$, integrality gives $N+d\le5(d-1)$, hence
$d^2/(2(N+d))\ge d^2/(10(d-1))\ge8/15$ because
$3d^2-16(d-1)=(3d-4)(d-4)\ge0$. Theorem 2 applies since
$e^{8/15}>1+8/15+(8/15)^2/2=377/225>5/3$.

The shortcut $N^{\underline d}/N^d>e^{-1/2}$ for $N>d^2-d$ would fail at
$d=5,N=21$. Indeed $20\cdot19\cdot18\cdot17/21^4<3/5<e^{-1/2}$,
where the last inequality follows by bounding the series for $e^{1/2}$
from the quadratic term onward by a geometric series with ratio $1/6$.

For $N\ge4(d-1)$ take $u=(1,\ldots,1)/\sqrt N$. Each monomial of degree $d-1$
occurs $N-d+1$ times in the sum of the partial derivatives. Orthogonality gives
$$
 \mathbb E(\partial_u F)^2
 =\frac{(N-d+1)^2\binom N{d-1}}{N\binom Nd}
 = d-\frac{d(d-1)}N\ge3d/4.
$$
Write $\rho_j$ for the squared Hermite mass of degree $j$ along $u$.
Differentiation lowers a normalized Hermite polynomial with factor $\sqrt j$,
so $\sum\rho_j=1$ and $\sum j\rho_j\ge3d/4$.
In the [directional test](DIRECTIONS.md#few-terms-of-orders-zero-and-one)
at $t=2/5$, the weights $B_j$ are averages of decreasing convex exponentials
in $j$. Their endpoint chord on $[0,d]$ bounds them above. Here
$B_0=5/\sqrt{21}$ and $B_d/B_0\le B_4/B_0=(1+3t^2+3t^4/8)/(1+t)^4=19/49$.
Consequently
$$
 (\mathbb E|F|)^2\le\sum_j\rho_j B_j
 \le B_d+(B_0-B_d)/4
 \le \frac5{\sqrt{21}}\frac{53}{98}<\frac35<\frac2\pi.
$$
This proves the claim on paper for $d\ge4$. For $d=2$ use the
[mixed quadratic theorem](MIXED_QUADRATIC.md) with zero linear term.
For $d=3$ the squarefree sum is a nonzero Wick cubic, covered by
[`wickCubic_l1_lt_sqrt_two_div_pi`](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/MainResult.lean).
Gate 1c of [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) also runs a complementary interval waterfilling cross-check for $d \ge 3$ (excluding $d=2$, the tilt range, and the $d=5$ Gate 1b range).
For general coordinate weights see [the weighted proof](SYMMETRIC.md).

---

## 3. Exact-rational planar proof ($n = 2$, all $d \ge 3$, **P**)

In $\mathbb{R}^2$ with polar coordinates $(X_1, X_2) = \sqrt{2U}(\cos\Theta, \sin\Theta)$ ($U \sim \operatorname{Exp}(1)$), $V_d(\mathbb{R}^2)$ is spanned by orthonormal radial-angular modes $\Phi_{m,\ell,\pm}$ ($2m + \ell = d$, $m \ge 0$, $\ell \ge 0$) involving normalized Laguerre polynomials $\ell_m^{(\ell)}(U)$. Testing against the single radial weight $w(U) = e^{U/2}$ ($\mathbb{E}[e^{U/2}] = 2$) and applying Euler's Laguerre generating-function identity gives, in pure exact rationals:
$$
 B_{m,\ell}^2
 := 2\,\mathbb{E}\!\left[e^{-U/2}\,\Phi_{m,\ell,\pm}^2\right]
 = \frac{4}{3}\left(\frac{2}{3}\right)^{2m+\ell}\sum_{j=0}^m \binom{m+\ell}{j}\binom{m}{j} 4^{-j}
 = \frac{4}{3}\int_0^{2\pi}\left(\frac{2 + e^{it}}{3}\right)^{m+\ell}\left(\frac{2 + e^{-it}}{3}\right)^m \frac{dt}{2\pi}.
$$
For the finite sum, multiply the two Laguerre generating functions and
integrate against $U^\ell e^{-3U/2}\,dU$. This gives
$\ell!(2/(3-s-t-st))^{\ell+1}$. In its denominator use
$$
 (3-s-t-st)/3=(1-s/3)(1-t/3)-4st/9 .
$$
Expanding in $4st/9$ and taking the coefficient of $s^m t^m$ gives, after
division by the squared Laguerre norm $\ell!\binom{m+\ell}m$, the sum
above with $j=m-k$ for the term in $(4st/9)^k$. The integral selects the
constant Fourier coefficient of the binomial product. Different angular
modes are orthogonal under the radial weight, so weighted Cauchy–Schwarz
bounds $(\mathbb E|F|)^2$ for a unit vector by the largest $B_{m,\ell}^2$.

At $d=3$ the entries are $B_{0,3}^2 = 32/81$ and $B_{1,1}^2 = 16/27$. For $d\ge4$ set
$z=(2+e^{it})/3$. The integrand has modulus $|z|^d\le |z|^4$, giving
$B_{m,\ell}^2\le B_{2,0}^2=44/81 < 16/27$. Thus every unit planar chaos of order
$d\ge3$ has $\mathbb E|F|\le4/(3\sqrt3)<\sqrt{2/\pi}$ (since $\pi < 22/7 < 27/8$). At $d=2$ this
weight gives $B_{1,0}^2=20/27$, so use the quadratic theorem separately.
[Gate 1](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_fresh_all_d_breakthroughs.py)
checks the finite formula against direct polynomial integration (and Gate 2 certifies polynomial-root Bhattacharyya radial weights up to $n = 14$, superseded for $d \ge 5$ by $n \le \frac{6}{5}d^2$ in [SMALL_RADIAL.md](SMALL_RADIAL.md)).

---

## 4. Derivative-free semigroup kernel, bounded slice kernel, jet ladder, and universal perimeter lower bound (**P**)

1. **Derivative-free OU semigroup kernel $K_\lambda(r)$ ([`verify_all_d_waring_and_semigroup.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_d_waring_and_semigroup.py) Gate 1):** For every unit $F$ with $-LF = dF$ (in $V_d(\mathbb{R}^n)$ or the countable weighted closure $\mathcal{H}_d^{\mathrm{gr}}(\mathbf{Z})$) and every $\lambda > 0$, integrating $\mathbb{E}[F h(F)] = \mathbb{E}[\tau_1 h'(F)]$ against $h(x) = \int_0^x e^{-\lambda u^2/2}\,du$ eliminates $\tau_1$ completely:
   $$
    \Phi_{F,1}(\lambda)
    = \mathbb{E}\bigl[(1 - \tau_1)\,e^{-\lambda F^2/2}\bigr]
    = \mathbb{E}\bigl[K_\lambda(|F|)\bigr]
    = \sqrt{\frac{2}{\pi\lambda}}\int_0^\infty \left(\frac{1}{w^2} + \frac{1+\lambda}{\lambda}\right)e^{-w^2/(2\lambda)}\bigl(\operatorname{Re}\phi_F(w) - e^{-w^2/2}\bigr)\,dw,
   $$
   where $K_\lambda(r) := e^{-\lambda r^2/2} - r\int_0^r e^{-\lambda u^2/2}\,du$ satisfies $\mathbb{E}[K_\lambda(|G|)] \equiv 0$ for $G \sim N(0,1)$ and $|K_\lambda(r)| \le 1 + \sqrt{\pi/(2\lambda)}\,r$, making $\Phi_{F,1}(\lambda)$ purely $L^1$-continuous in the 1D marginal law of $|F|$ with zero derivative hypotheses.
2. **Singularity-free multilinear slice kernel $W(A_j^2, B_j^2)$ ([`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) Gate 2):** Writing a unit degree-$d$ multilinear chaos $P = X_j A_j + B_j$ ($A_j = \partial_j P$, $\operatorname{Inf}_j(P) = \mathbb{E}[A_j^2]$) and setting $P_s=\sqrt{s}P+\sqrt{1-s}G$ for an independent standard Gaussian $G$, Gaussian differentiation gives $-s\frac{d}{ds}\mathbb E|P_s|=p_{P_s}(0) - \frac{1}{2}\mathbb{E}|P_s| = \frac{s}{\sqrt{2\pi(1-s)}}\mathbb{E}[K_{s/(1-s)}(|P|)]$. Dividing by $s$ and integrating over $0<s<1$, use $\sum_j\operatorname{Inf}_j(P)=d$ and $\tau_1(P)=d^{-1}\sum_j A_j^2$. By item 1 each summand contains $\exp(-sP^2/(2(1-s)))$. Integrating out $X_j$ gives
   $$
    \sqrt{\frac{2}{\pi}} - \mathbb{E}|P|
    = \frac{1}{d\sqrt{2\pi}}\sum_{j=1}^N \mathbb{E}\Bigl[\bigl(\operatorname{Inf}_j(P) - A_j^2\bigr)\,W(A_j^2, B_j^2)\Bigr],
    \qquad
    W(a^2, b^2) := \int_0^1 \frac{\exp\!\bigl(-\frac{s b^2}{2(1 - s + s a^2)}\bigr)}{\sqrt{1 - s + s a^2}}\,ds \in (0, 2],
   $$
   with $W(a^2, 0) = \frac{2}{1 + |a|}$ and $W(0, b^2) = 2 - \sqrt{2\pi}|b|e^{b^2/2}\operatorname{erfc}(|b|/\sqrt{2})$ — valid even when $p_P(0) = +\infty$ (such as $P = X_1 X_2 X_3$).
3. **Bidegree jet ladder $F_{[k]}(X, Y)$ ([`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) Gate 3):** For independent $X, Y \sim N(0, I_n)$ and unit $F \in V_d(\mathbb{R}^n)$, expanding $F(X\cos\theta + Y\sin\theta) = \sum_{k=0}^d \sqrt{\binom{d}{k}}\cos^{d-k}\theta\sin^k\theta\,F_{[k]}(X, Y)$ yields pairwise $L^2(\gamma_{2n})$-orthonormal elements $F_{[k]} \in S(V_d(\mathbb{R}^{2n}))$ (preserving squarefree multilinearity!) whose conditional second moment given $X$ (also the conditional variance for $k\ge1$) is the $k$-th normalized derivative energy: $\mathbb{E}_Y[F_{[k]}(X, Y)^2 \mid X] = \tau_k(F)(X) = \frac{(d-k)!}{d!}\|D^k F(X)\|_{\mathrm{HS}}^2$.
4. **Crofton–OU perimeter bound ([`verify_waring_cone_crofton_attack.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_cone_crofton_attack.py) Gate 3).** Take nonzero $F\in V_d(\mathbb R^n)$,
   $d,n\ge1$. Write $f_\theta=F(X\cos\theta+Y\sin\theta)$ for independent
   standard Gaussian vectors and $D=\{f_0f_\theta<0\}$. By the
   [opposite-sign identity and circle count](NODAL.md), with
   $\rho=\cos^d\theta$ and $0<\theta<\pi/2$,
   $$
   (1-\rho)\mathbb E|F|=\mathbb E[|f_0-f_\theta|\mathbf1_D],
   \qquad
   \Pr(D)\le\theta\sqrt{2/\pi}\,\mathrm{Per}_\gamma(\{F>0\}).
   $$
   The second bound counts crossings on the arc by stationarity. Mehler gives
   $\mathbb E(f_0-f_\theta)^2=2(1-\rho)\|F\|_2^2$. Cauchy–Schwarz now gives
   $\Pr(D)\ge(1-\rho)(\mathbb E|F|)^2/(2\|F\|_2^2)$.
   Choose $\theta=\arccos(e^{-5/(4d)})$. Integrating $\tan x>x$ gives
   $\theta<\sqrt{5/(2d)}$, hence
   $$
   \mathrm{Per}_\gamma(\{F>0\})\ge
   c_*\,\sqrt d\,\frac{(\mathbb E|F|)^2}{\|F\|_2^2},
   \qquad
   c_* := \sqrt{\pi/20}\,(1-e^{-5/4}) = 0.2827815\dots > \frac{7}{25}.
   $$
   The coefficient exceeds $7/25$ by $\pi>157/50$ and
   $e^{5/4}>\sum_{k=0}^4(5/4)^k/k!=7083/2048$.
   [Exact checks](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_exact_rationals.py)
   reproduce the rational comparisons in §§2–4.
