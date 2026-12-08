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

*Proof.* Since $|S \cap I| = 1$ for every $S \in \mathcal{E}$, $P(X) = \sum_{i \in I} X_i A_i(X_{I^c})$ is linear in $X_I$ with coefficients $A_i = \partial_i P$ depending only on $X_{I^c}$. Orthogonality of squarefree monomials gives $\mathbb{E}[\Sigma^2] = \sum_{i \in I}\mathbb{E}[A_i^2] = \sum_{S \in \mathcal{E}} c_S^2 = 1$. Because $d \ge 2$, at least one $A_{i_0}$ is a nonzero homogeneous multilinear polynomial of degree $d - 1 \ge 1$ in $X_{I^c}$; setting $X_{I^c} = 0$ forces $\Sigma(0)^2 = 0 < 1 = \mathbb{E}[\Sigma^2]$, so $\Sigma^2$ is nonconstant by continuity. Strict concavity of $u \mapsto \sqrt{u}$ yields $\mathbb{E}|P| = \sqrt{2/\pi}\,\mathbb{E}\sqrt{\Sigma^2} < \sqrt{2/\pi}$, and strict decrease of $u \mapsto (1 + \lambda u)^{-1/2}$ with $\mathbb{E}[1 - \Sigma^2] = 0$ yields $\mathbb{E}[(1 - \Sigma^2)(1 + \lambda\Sigma^2)^{-1/2}] = \mathbb{E}[(1 - \Sigma^2)((1 + \lambda\Sigma^2)^{-1/2} - (1 + \lambda)^{-1/2})] > 0$. $\square$

*Independent-set perturbation stability:* If $|S \cap I| \le 1$ for all $S \in \mathcal{E}$, write $P = \sum_{i \in I} X_i A_i(X_{I^c}) + B_I(X_{I^c})$ with $\|B_I\|_2 = \varepsilon < 1$; triangle + Jensen gives $\mathbb{E}|P| \le \sqrt{2/\pi}\,\mathbb{E}[\Sigma] + \varepsilon < \sqrt{2/\pi}$ whenever $\varepsilon < \sqrt{2/\pi}\bigl(1 - \mathbb{E}[\Sigma/\sqrt{1-\varepsilon^2}]\bigr)$. Checked symbolically in Gate 1 of [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py).

---

## 2. Computer-free Rademacher–ChiSquare tilt (**P**) and elementary symmetric chaos (**P+C**)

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

*Elementary symmetric chaos (**P+C**):* For equal-weight elementary symmetric chaos $E_{d,N}(X)$ across all $d \ge 2, N \ge d$, pointwise Waterfilling in Gate 1c of [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) gives $\sup_{d \ge 2,\, N \ge d}\mathbb{E}|E_{d,N}| \le 0.796041 < \sqrt{2/\pi}$ (**P+C, author only**). (An earlier draft claimed a computer-free `[P]` closure for $N > d^2 - d$ via $\alpha_{d,N}^2 > e^{-1/2}$, which fails at $d = 5, N = 21$ where $N^{\underline{d}}/N^d \approx 0.59790 < e^{-1/2} \approx 0.60653$.) For arbitrary real coordinate weights see [SYMMETRIC.md](SYMMETRIC.md) (**P+C, author only**).

---

## 3. Exact-rational planar proof ($n = 2$, all $d \ge 3$, **P**)

In $\mathbb{R}^2$ with polar coordinates $(X_1, X_2) = \sqrt{2U}(\cos\Theta, \sin\Theta)$ ($U \sim \operatorname{Exp}(1)$), $V_d(\mathbb{R}^2)$ is spanned by orthonormal radial-angular modes $\Phi_{m,\ell,\pm}$ ($2m + \ell = d$, $m \ge 0$, $\ell \ge 0$) involving normalized Laguerre polynomials $\ell_m^{(\ell)}(U)$. Testing against the single radial weight $w(U) = e^{U/2}$ ($\mathbb{E}[e^{U/2}] = 2$) and applying Euler's Laguerre generating-function identity gives, in pure exact rationals:
$$
 B_{m,\ell}^2
 := 2\,\mathbb{E}\!\left[e^{-U/2}\,\Phi_{m,\ell,\pm}^2\right]
 = \frac{4}{3}\left(\frac{2}{3}\right)^{2m+\ell}\sum_{j=0}^m \binom{m+\ell}{j}\binom{m}{j} 4^{-j}
 = \frac{4}{3}\int_0^{2\pi}\left(\frac{2 + e^{it}}{3}\right)^{m+\ell}\left(\frac{2 + e^{-it}}{3}\right)^m \frac{dt}{2\pi}.
$$
At $d = 3$, $B_{0,3}^2 = \frac{32}{81}$ and $B_{1,1}^2 = \frac{16}{27}$; for **all** $d = 2m + \ell \ge 4$, taking absolute values inside the integral and using $\bigl|\frac{2 + e^{it}}{3}\bigr| \le 1$ gives directly
$$
 B_{m,\ell}^2
 \le \frac{4}{3}\int_0^{2\pi}\left|\frac{2 + e^{it}}{3}\right|^{2m+\ell}\frac{dt}{2\pi}
 \le \frac{4}{3}\int_0^{2\pi}\left|\frac{2 + e^{it}}{3}\right|^4 \frac{dt}{2\pi}
 = B_{2,0}^2 = \frac{44}{81} < \frac{16}{27},
$$
with equality at $(m, \ell) = (2, 0)$. Since $\pi < \frac{22}{7} < \frac{27}{8}$, $\sup_{F \in S(V_d(\mathbb{R}^2))}\mathbb{E}|F| \le \frac{4}{3\sqrt{3}} < \sqrt{2/\pi}$ for **all** $d \ge 3$ (**P**, Gate 1 of [`verify_fresh_all_d_breakthroughs.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_fresh_all_d_breakthroughs.py); Gate 2 also certifies explicit rational polynomial-root Bhattacharyya weights up to $n = 14$, superseded for $d \ge 5$ by $n \le \frac{6}{5}d^2$ in [SMALL_RADIAL.md](SMALL_RADIAL.md)).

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
2. **Singularity-free multilinear slice kernel $W(A_j^2, B_j^2)$ ([`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) Gate 2):** Writing a unit multilinear $P = X_j A_j + B_j$ ($A_j = \partial_j P$, $\operatorname{Inf}_j(P) = \mathbb{E}[A_j^2]$) and integrating $p_{P_s}(0) - \frac{1}{2}\mathbb{E}|P_s| = \frac{s}{\sqrt{2\pi(1-s)}}\mathbb{E}[K_{s/(1-s)}(|P|)]$ over $s \in (0, 1)$ gives
   $$
    \sqrt{\frac{2}{\pi}} - \mathbb{E}|P|
    = \frac{1}{d\sqrt{2\pi}}\sum_{j=1}^N \mathbb{E}\Bigl[\bigl(\operatorname{Inf}_j(P) - A_j^2\bigr)\,W(A_j^2, B_j^2)\Bigr],
    \qquad
    W(a^2, b^2) := \int_0^1 \frac{\exp\!\bigl(-\frac{s b^2}{2(1 - s + s a^2)}\bigr)}{\sqrt{1 - s + s a^2}}\,ds \in (0, 2],
   $$
   with $W(a^2, 0) = \frac{2}{1 + |a|}$ and $W(0, b^2) = 2 - \sqrt{2\pi}|b|e^{b^2/2}\operatorname{erfc}(|b|/\sqrt{2})$ — valid even when $p_P(0) = +\infty$ (such as $P = X_1 X_2 X_3$).
3. **Bidegree jet ladder $F_{[k]}(X, Y)$ ([`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) Gate 3):** For independent $X, Y \sim N(0, I_n)$ and unit $F \in V_d(\mathbb{R}^n)$, expanding $F(X\cos\theta + Y\sin\theta) = \sum_{k=0}^d \sqrt{\binom{d}{k}}\cos^{d-k}\theta\sin^k\theta\,F_{[k]}(X, Y)$ yields pairwise $L^2(\gamma_{2n})$-orthonormal elements $F_{[k]} \in S(V_d(\mathbb{R}^{2n}))$ (preserving squarefree multilinearity!) whose conditional variance given $X$ is the $k$-th normalized derivative energy: $\mathbb{E}_Y[F_{[k]}(X, Y)^2 \mid X] = \tau_k(F)(X) = \frac{(d-k)!}{d!}\|D^k F(X)\|_{\mathrm{HS}}^2$.
4. **Universal all-$(n, d)$ Crofton–OU nodal perimeter lower bound ([`verify_waring_cone_crofton_attack.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_cone_crofton_attack.py) Gate 3):** Let $(X_0, X_t) = (X_0, e^{-t} X_0 + \sqrt{1 - e^{-2t}} Y)$ be the Ornstein–Uhlenbeck coupling at angle $\theta = \arccos(e^{-t}) \in (0, \pi/2)$, and let $E_t := \{\operatorname{sgn} F(X_0) \ne \operatorname{sgn} F(X_t)\}$. Because $\mathbb{E}[F(X_0) F(X_t)] = e^{-dt}\|F\|_2^2$, the opposite-sign difference identity $\mathbb{E}[|F(X_0) - F(X_t)|\,\mathbf{1}_{E_t}] = (1 - e^{-dt})\mathbb{E}|F|$ ([NODAL.md](NODAL.md)) and Cauchy–Schwarz on $\mathbb{E}[(F(X_0) - F(X_t))^2] = 2(1 - e^{-dt})\|F\|_2^2$ give
   $$
    (1 - e^{-dt})\,\mathbb{E}|F|
    = \mathbb{E}\bigl[|F(X_0) - F(X_t)|\,\mathbf{1}_{E_t}\bigr]
    \le \sqrt{2(1 - e^{-dt})}\,\|F\|_2\sqrt{\Pr(E_t)}.
   $$
   Along the great circle $\gamma(s) = X_0\cos s + Y\sin s$, the union bound and the Kac–Rice circle identity $\mathbb{E}[Z_F] = 2\sqrt{2\pi}\,\mathrm{Per}_\gamma(\{F > 0\})$ give $\Pr(E_t) \le \frac{\theta}{2\pi}\mathbb{E}[Z_F] = \sqrt{\frac{2}{\pi}}\,\arccos(e^{-t})\,\mathrm{Per}_\gamma(\{F > 0\})$. Squaring and dividing by $2(1 - e^{-dt})$ yields
   $$
    \mathrm{Per}_\gamma(\{F > 0\})
    \ge \sqrt{\frac{\pi}{2}}\,\frac{1 - e^{-dt}}{2\arccos(e^{-t})}\,\frac{(\mathbb{E}|F|)^2}{\|F\|_2^2}.
   $$
   Because $-\ln(\cos\theta) = \int_0^\theta \tan s\,ds > \frac{1}{2}\theta^2$ on $(0, \pi/2)$, we have $\arccos(e^{-t}) < \sqrt{2t}$ strictly for all $t > 0$. Setting $t = \frac{5}{4d}$ proves unconditionally for **every** $d \ge 1$, $n \ge 1$, and nonzero $F \in V_d(\mathbb{R}^n)$:
   $$
    \mathrm{Per}_\gamma(\{F > 0\}) \ge c_*\sqrt{d}\,\frac{(\mathbb{E}|F|)^2}{\|F\|_2^2},
    \qquad c_* := \frac{\sqrt{\pi}}{4}\,\frac{1 - e^{-5/4}}{\sqrt{5/4}} = 0.2827815\dots > \frac{7}{25} = 0.28.
   $$
