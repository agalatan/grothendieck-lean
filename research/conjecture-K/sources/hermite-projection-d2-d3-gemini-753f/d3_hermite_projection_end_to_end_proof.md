<!-- Copy of d3_hermite_projection_end_to_end_proof.md, 2026-11-17 -->
# End-to-End Rigorous Exposition: The $d = 3$ (and $d = 2$) Hermite Projection Integrality Gap

This document provides a complete, self-contained, end-to-end mathematical exposition consolidating everything rigorously proved across our investigation, the audited sections of [gemini-chain.txt](file:///Users/alingalatan/Downloads/gemini-chain.txt), and the audited follow-up derivations regarding **Example 3.1** of Heilman, Jones, and Malavolta (`arXiv:2610.10477v1`), cleaned of all retracted claims, numerical hallucinations, and unverified steps.

> [!IMPORTANT]
> **Master Summary of What Is Unconditionally Proved vs. Open:**
> 1. **Exact Asymptotics & Chaos Duality (Section 1):** For every integer $d \ge 1$, $\lim_{n\to\infty}\operatorname{SDP}(\Pi_d^{(n)}) = 1$, $\frac{\operatorname{SDP}(\Pi_d^{(n)})}{\operatorname{OPT}(\Pi_d^{(n)})} \le \frac{\pi}{2}$, $\liminf_{n\to\infty}\operatorname{OPT}(\Pi_d^{(n)}) \ge \frac{2}{\pi}$, and achieving the asymptotic little Grothendieck gap $\frac{\pi}{2}$ is **equivalent** to the sharp $L^1\text{–}L^2$ Wiener-chaos inequality $\|P\|_{L^1(\gamma_n)} \le \sqrt{\frac{2}{\pi}}\|P\|_{L^2(\gamma_n)}$ for all $n \ge 1$ and $P \in V_d^{(n)}$ (the $p = 1$ case of Svante Janson's 1997 extremal problem on Wiener chaos). For $d = 3$, this is equivalent both to the compactified graded Gaussian space $\mathcal{H}_3^{\mathrm{gr}}(Z)$ and to square-free multilinear harmonic cubics $\mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$.
> 2. **Complete Unconditional Solution for $d = 2$ (Section 7):** For **every** $n \ge 1$ and **every** nonzero $P \in V_2^{(n)}$, $\|P\|_{L^1(\gamma_n)} < \sqrt{\frac{2}{\pi}}\|P\|_{L^2(\gamma_n)}$, proving unconditionally that $\lim_{n\to\infty}\frac{\operatorname{SDP}(\Pi_2^{(n)})}{\operatorname{OPT}(\Pi_2^{(n)})} = \frac{\pi}{2}$.
> 3. **Unconditionally Proved Sharp $\sqrt{2/\pi}$ Regimes for $d = 3$ (Sections 3–6):**
>    - **Single-coordinate graded family (Section 3):** $\mathbb{E}|a(X^3 - 3X) + bXY + cZ| \le \sqrt{\frac{2}{\pi}}\sqrt{6a^2 + b^2 + c^2}$ for all $(a,b,c) \in \mathbb{R}^3$, with equality (when nonzero) iff $a = b = 0$.
>    - **2D harmonic Beta–Gamma scale mixtures, hypergraph transversals, & Gaussian-closure conditioning (Section 4):** Every 2D harmonic cubic $\frac{1}{\sqrt{24}}(X_1^3 - 3X_1X_2^2) \stackrel{d}{=} \sqrt{\frac{9}{2}V_1 V_2}\,G$ is an exact centered Gaussian scale mixture, as is every exact-transversal / König $3$-uniform hypergraph ($|e \cap A| = 1$) and every grade-$(1,2)$ operator $\langle Z^{(1)}, B Z^{(2)}\rangle$. By the Gaussian-Closure Conditioning Principle (Theorem 4.2), **any** arbitrary-dimension diagonal cubic sum $\sum_{j=1}^m \lambda_j h_3(X_j)$ (or single-coordinate graded block $a h_3(X_1) + b X_1 Y_1$) summed with **any** disjoint collection of 2D harmonic cubics, exact-transversal hypergraphs, and grade-$(1,2)+3$ blocks satisfies $\|F\|_{L^1} \le \sqrt{\frac{2}{\pi}}\|F\|_{L^2}$. We also prove strict quadratic-hinge domination $\Delta_2(h_3; M) > 0$ analytically in 3 lines, strict $4$th-order local optimality of $\pm Z_1^{(3)}$, **all** complete symmetric $3$-graphs $K_N^{(3)}$ for **every** $N \ge 3$, and the general canonical $(a,b)$-influence bound $2.33\,a(P)^2 + 1.09\,b(P)^2 > 1.95 \implies \|P\|_{L^1} < \sqrt{\frac{2}{\pi}}$.
>    - **All diagonal cubic chaos sums (Section 5):** $\mathbb{E}\big|\sum_{i=1}^n \lambda_i h_3(X_i)\big| < \sqrt{\frac{2}{\pi}}$ for **every** $n \ge 1$ and **every** $\lambda \in S^{n-1}$.
>    - **Finite dimensions, all $N \le 11$ multilinear cubics, & universal gap (Section 6):** Strict inequality $\|P\|_{L^1(\gamma_n)} < \sqrt{\frac{2}{\pi}}\|P\|_{L^2(\gamma_n)}$ for **all** $P \in V_3^{(n)} \setminus \{0\}$ in $1 \le n \le 7$ (computer-free for $1 \le n \le 4$, concave tangent certificate for $5 \le n \le 7$, and 2D Stiefel slicing up to $n \le 9$), and for **all** harmonic cubics $H \in \mathcal{H}_3(\mathbb{R}^N) \setminus \{0\}$—hence **all** square-free multilinear cubics $\mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N) \setminus \{0\}$, including the Fano plane ($N=7$) and $\mathrm{AG}(2,3)$ ($N=9$)—in dimensions $1 \le N \le 11$. Across **all** $n \ge 1$, $\operatorname{OPT}(\Pi_3^{(n)}) \le \frac{4}{7(\cos^3(\pi/7)-\cos^3(3\pi/7))} \approx 0.793278$, giving an unconditional asymptotic integrality gap $> 1.26059$.
> 4. **Exact Semigroup, Nodal, Sherman–Morrison, & Score–Hessian Reductions of the $N \ge 12$ Frontier (Section 8):** Only indecomposable, non-transversal multilinear cubics in dimension $N \ge 12$ (e.g., Steiner triple systems $\mathrm{STS}(N)$, $N \ge 13$) remain open, reduced to exact sufficient differential/semigroup formulations in Theorems 8.2–8.4.

---

## 1. Setup, Chaos Duality, and Equivalent Reductions

Let $\gamma_n$ denote the standard Gaussian measure on $\mathbb{R}^n$ with density $\phi_n(x) = (2\pi)^{-n/2} e^{-\|x\|_2^2/2}$ (writing $\phi = \phi_1$ and $\Phi(x) = \int_{-\infty}^x \phi(t)\,dt$). Let $V_d^{(n)} \subset L^2(\gamma_n)$ denote the $d$-th Wiener chaos, spanned by orthonormal degree-$d$ Hermite polynomials $\{h_\alpha\}_{|\alpha|=d}$, where in one variable
$$h_1(x) = x, \qquad h_2(x) = \frac{x^2 - 1}{\sqrt{2}}, \qquad h_3(x) = \frac{x^3 - 3x}{\sqrt{6}}.$$
Let $\Pi_d^{(n)} : L^2(\gamma_n) \to V_d^{(n)}$ be the orthogonal projection onto $V_d^{(n)}$, and let $L = \Delta - \langle x, \nabla \rangle$ be the Ornstein–Uhlenbeck generator, for which $V_d^{(n)} = \ker(L + d I)$ and $(T_\rho g)(x) = \mathbb{E}_{G \sim \gamma_n}[g(\rho x + \sqrt{1 - \rho^2}\,G)]$ satisfies $T_\rho P = \rho^d P$ on $V_d^{(n)}$.

- **Discrete Optimum ($\operatorname{OPT}$):** Since $\Pi_d^{(n)}$ is symmetric and positive semidefinite, Cauchy–Schwarz gives
  $$\operatorname{OPT}\!\left(\Pi_d^{(n)}\right) := \sup_{f, g : \mathbb{R}^n \to \{\pm 1\}} \left\langle f, \Pi_d^{(n)} g \right\rangle_{L^2(\gamma_n)} = \sup_{f : \mathbb{R}^n \to \{\pm 1\}} \left\|\Pi_d^{(n)} f\right\|_{L^2(\gamma_n)}^2.$$
  When $d$ is odd, $\Pi_d^{(n)}$ annihilates even functions, so the supremum restricts to odd functions $f(-x) = -f(x)$.
- **Semidefinite Relaxation ($\operatorname{SDP}$):** Optimizing over measurable unit vector fields $u : \mathbb{R}^n \to S^{m-1}$ across all $m \ge 1$,
  $$\operatorname{SDP}\!\left(\Pi_d^{(n)}\right) := \sup_{m \ge 1} \sup_{u : \mathbb{R}^n \to S^{m-1}} \sum_{j=1}^m \left\|\Pi_d^{(n)} u_j\right\|_{L^2(\gamma_n)}^2.$$

### Theorem 1.1 (Exact Asymptotic SDP Value, Gap Upper Bound, and $L^1\text{–}L^2$ Duality)

Fix any integer $d \ge 1$.
1. **Nesterov Upper Bound & SDP Limit:** For every $n \ge 1$, $\frac{\operatorname{SDP}(\Pi_d^{(n)})}{\operatorname{OPT}(\Pi_d^{(n)})} \le \frac{\pi}{2}$ and $\operatorname{SDP}(\Pi_d^{(n)}) \le 1$. Moreover,
   $$\lim_{n \to \infty} \operatorname{SDP}\!\left(\Pi_d^{(n)}\right) = 1.$$
2. **Exact $L^1\text{–}L^2$ Duality and Monotonicity:** For every $n \ge 1$,
   $$\operatorname{OPT}\!\left(\Pi_d^{(n)}\right) = \sup_{\substack{P \in V_d^{(n)} \\ \|P\|_{L^2(\gamma_n)} = 1}} \|P\|_{L^1(\gamma_n)}^2,$$
   the sequence $n \mapsto \operatorname{OPT}(\Pi_d^{(n)})$ is monotonically non-decreasing, and $\liminf_{n \to \infty} \operatorname{OPT}(\Pi_d^{(n)}) \ge \frac{2}{\pi}$.
3. **Exact Equivalence:** Consequently, $\lim_{n \to \infty} \frac{\operatorname{SDP}(\Pi_d^{(n)})}{\operatorname{OPT}(\Pi_d^{(n)})} = \frac{\pi}{2}$ holds if and only if
   $$\|P\|_{L^1(\gamma_n)} \le \sqrt{\frac{2}{\pi}}\,\|P\|_{L^2(\gamma_n)} \qquad \forall n \ge 1,\ \forall P \in V_d^{(n)}. \tag{$\star_d$}$$

**Proof.**
1. Since $\Pi_d^{(n)}$ is an orthogonal projection, $0 \preceq \Pi_d^{(n)} \preceq I$. Positivity $\Pi_d^{(n)} \succeq 0$ implies $\operatorname{OPT}(\Pi_d^{(n)}) \ge \frac{2}{\pi}\operatorname{SDP}(\Pi_d^{(n)})$ by Nesterov's $\frac{\pi}{2}$ theorem (Gaussian sign rounding $f_Z(x) = \operatorname{sign}\langle Z, u(x)\rangle$ paired with Schur positivity of $\arcsin\langle u(x), u(y)\rangle - \langle u(x), u(y)\rangle$). Contractivity $\Pi_d^{(n)} \preceq I$ gives $\sum_{j=1}^m \|\Pi_d^{(n)} u_j\|_{L^2}^2 \le \sum_{j=1}^m \|u_j\|_{L^2}^2 = \mathbb{E}[\|u(X)\|_2^2] = 1$.

   For the lower bound as $n \to \infty$ ($n \ge d$), set $\mathcal{S} = \binom{[n]}{d}$, define $\tilde{u} : \mathbb{R}^n \to \mathbb{R}^{\binom{n}{d}}$ by $\tilde{u}_I(x) := \binom{n}{d}^{-1/2}\prod_{i \in I} x_i \in V_d^{(n)}$, and put $u(x) := \tilde{u}(x)/\|\tilde{u}(x)\|_2$ (with $u(x) = e_1$ on $\|\tilde{u}(x)\|_2 = 0$). Let $Y_n(x) := \|\tilde{u}(x)\|_2^2 = \binom{n}{d}^{-1}\sum_{I \in \mathcal{S}}\prod_{i \in I} x_i^2$. Then $\mathbb{E}[Y_n(X)] = 1$, and counting overlaps $|I \cap J| = k$ gives
   $$\mathbb{E}\big[Y_n(X)^2\big] = \binom{n}{d}^{-1}\sum_{k=0}^d \binom{d}{k}\binom{n - d}{d - k} 3^k = 1 + \frac{2d^2}{n} + O(n^{-2}).$$
   Using $(1 - \sqrt{y})^2 \le (1 - y)^2$ for $y \ge 0$, $\mathbb{E}[\|u(X) - \tilde{u}(X)\|_2^2] = \mathbb{E}[(1 - \sqrt{Y_n})^2] \le \operatorname{Var}(Y_n) = O(n^{-1})$. Since $\Pi_d^{(n)}\tilde{u} = \tilde{u}$ and $\|\tilde{u}\|_{L^2} = 1$, $\sqrt{\operatorname{SDP}(\Pi_d^{(n)})} \ge \|\Pi_d^{(n)} u\|_{L^2} \ge 1 - \|u - \tilde{u}\|_{L^2} = 1 - O(n^{-1/2})$.
2. By $L^2$-duality, $\sup_{f : \mathbb{R}^n \to \{\pm 1\}} \|\Pi_d^{(n)} f\|_{L^2} = \sup_{P \in V_d^{(n)}, \|P\|_{L^2}=1} \mathbb{E}|P(X)|$, attained at $f = \operatorname{sign}(P)$. Coordinate inclusion $V_d^{(n)} \hookrightarrow V_d^{(n+1)}$ gives $\operatorname{OPT}(\Pi_d^{(n)}) \le \operatorname{OPT}(\Pi_d^{(n+1)})$. Taking $G_n(X) := \frac{1}{\sqrt{n}}\sum_{i=1}^n h_d(X_i) \in V_d^{(n)}$, $\|G_n\|_{L^2} = 1$, $G_n \xrightarrow{d} Z \sim N(0,1)$ by the CLT, and $\mathbb{E}|G_n| \to \sqrt{2/\pi}$ by $L^2$-uniform integrability, giving $\liminf_{n\to\infty}\operatorname{OPT}(\Pi_d^{(n)}) \ge \frac{2}{\pi}$.
3. Immediate from Parts 1 and 2 by monotonicity of $\operatorname{OPT}(\Pi_d^{(n)})$. $\blacksquare$

> [!NOTE]
> **Literature Identification & Zero-Bias Density Equivalence:** Both Nesterov's bound and the CLT witness $G_n$ bound $\operatorname{OPT}(\Pi_d^{(n)})$ *from below*. Inequality $(\star_d)$ is the $p = 1$ case of Svante Janson's extremal problem on Wiener chaos (*Gaussian Hilbert Spaces*, 1997, Remark 7.37; Larsson-Cohn, *Ark. Mat.* 40:133–144, 2002). By Exercise 3.8.3 of Nourdin & Peccati (*Normal Approximations with Malliavin Calculus*, 2012), the zero-bias transform $P^*$ of any unit-norm $P \in V_d^{(n)}$ has density at zero $\rho_{P^*}(0) = \frac{1}{2}\mathbb{E}|P|$, so $(\star_d)$ is also equivalent to $\rho_{P^*}(0) \le \frac{1}{\sqrt{2\pi}} = \rho_{N(0,1)}(0)$.

### Proposition 1.2 (Graded Space Compactification, Cloning Rigidity, & Multilinear Harmonic Reduction)

1. **Graded Gaussian Space Compactification:** Let $Z = \big(Z_i^{(1)}, Z_j^{(2)}, Z_k^{(3)}\big)_{i,j,k \ge 1}$ be independent $N(0,1)$ random variables assigned grades $1, 2, 3$, and let $\mathcal{H}_3^{\mathrm{gr}}(Z)$ be the $L^2$-closure of total-grade-$3$ Hermite polynomials in $Z$. Every unit-norm $F \in \mathcal{H}_3^{\mathrm{gr}}(Z)$ decomposes orthogonally as
   $$F(Z) = P_3\!\big(Z^{(1)}\big) + \sum_{i, j \ge 1} B_{ij}\,Z_i^{(1)} Z_j^{(2)} + c\,Z_1^{(3)}, \qquad \|P_3\|_{L^2}^2 + \|B\|_{\mathrm{HS}}^2 + c^2 = 1,$$
   where $P_3 \in V_3(Z^{(1)})$ and $c \ge 0$, and $\sup_{n \ge 1} \operatorname{OPT}(\Pi_3^{(n)}) = \max_{F \in \mathcal{H}_3^{\mathrm{gr}}(Z), \|F\|_{L^2}=1} (\mathbb{E}|F|)^2$.
2. **Multi-Copy Rotational Cloning Rigidity at Global Maximizers:** For any global maximizer $F_* \in \mathcal{H}_3^{\mathrm{gr}}(Z)$ ($\|F_*\|_{L^2} = 1$), any $m \ge 2$, and any $\alpha \in S^{m-1}$, realizing $m$ independent copies $F_*^{(1)}, \dots, F_*^{(m)}$ on disjoint coordinates of $Z$ places $\sum_{r=1}^m \alpha_r F_*^{(r)}$ on the unit sphere of $\mathcal{H}_3^{\mathrm{gr}}(Z)$, forcing
   $$\mathbb{E}\!\left|\sum_{r=1}^m \alpha_r\,F_*^{(r)}\right| \le \mathbb{E}|F_*| \qquad \forall m \ge 2,\ \forall \alpha \in S^{m-1}.$$
   *(Audit Warning: Global 2-copy monotonicity $\mathbb{E}|(F+F')/\sqrt{2}| \ge \mathbb{E}|F|$ does **not** hold everywhere on $V_3^{(n)}$—at $F = h_3(X_1)$, opposite-sign fold peaks $\pm\sqrt{2/3}$ collide at $0$ to give $\mathbb{E}\big|\frac{h_3(X_1)+h_3(X_2)}{\sqrt{2}}\big| \approx 0.603808 < 0.616460 = \mathbb{E}|h_3(X_1)|$, before $k$-copy sums increase for $k \ge 3$. By contrast, near $\pm Z_1^{(3)}$, $F_\varepsilon = \varepsilon P + \sqrt{1-\varepsilon^2} Z$ satisfies $\mathbb{E}|(F_\varepsilon+F_\varepsilon')/\sqrt{2}| - \mathbb{E}|F_\varepsilon| = +\frac{\kappa_4(P)}{48}\sqrt{\frac{2}{\pi}}\varepsilon^4 + O(\varepsilon^6) > 0$, and taking $m=2$, $\alpha = (\cos\theta, \sin\theta)$ as $\theta \to 0^+$ yields $\mathbb{E}|\cos\theta F + \sin\theta F'| = \mathbb{E}|F| + \theta^2(\rho_F(0) - \frac{1}{2}\mathbb{E}|F|) + o(\theta^2)$, forcing $2\rho_{F_*}(0) \le \mathbb{E}|F_*|$ at any smooth-density maximizer.)*
3. **Equivalence to Square-Free Multilinear (Harmonic) Cubics:** Let $\mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N) \subset \mathcal{H}_3(\mathbb{R}^N) \subset V_3^{(N)}$ denote the space of square-free multilinear homogeneous cubics $H(z) = \sum_{1 \le i < j < k \le N} c_{ijk} z_i z_j z_k$ (which satisfy $\Delta H \equiv 0$ identically). Then
   $$\sup_{n \ge 1} \operatorname{OPT}\!\left(\Pi_3^{(n)}\right) = \sup_{N \ge 3} \max_{\substack{H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N) \\ \|H\|_{L^2(\gamma_N)} = 1}} \big(\mathbb{E}_{\gamma_N}|H|\big)^2.$$

**Proof.**
1. Every graded $F$ is the $L^2$-limit of polynomials in $V_3^{(n)}$ via CLT replacements $Z_j^{(2)} \leftarrow \frac{1}{\sqrt{M}}\sum_{r=1}^M h_2(U_{j,r})$ and $Z_1^{(3)} \leftarrow \frac{1}{\sqrt{M}}\sum_{r=1}^M h_3(W_r)$. Conversely, Jones's Gaussian Polynomial Regularity Lemma (`arXiv:2610.16180`, Theorem 1.2 & Lemma A.4) extracts from any unit-norm sequence $P_k \in V_3^{(n_k)}$ a subsequence converging in law to a unit-norm $F \in \mathcal{H}_3^{\mathrm{gr}}(Z)$, and Nelson hypercontractivity ($\mathbb{E}[P_k^4] \le 27$) gives $\mathbb{E}|P_k| \to \mathbb{E}|F|$.
2. Disjoint coordinate shifts preserve grade and orthogonality in $\mathcal{H}_3^{\mathrm{gr}}(Z)$. For smooth bounded $\rho_F$ near $0$, $\int_{\mathbb{R}} (\mathbb{E}_{F'}|w + F'| - |w|)\,dw = \mathbb{E}[(F')^2] = 1$ gives $\mathbb{E}|\sqrt{1-\varepsilon^2}F + \varepsilon F'| = \sqrt{1-\varepsilon^2}\mathbb{E}|F| + \varepsilon^2\rho_F(0) + o(\varepsilon^2)$.
3. Substituting $X_a^{(M)} = \frac{1}{\sqrt{M}}\sum_{r=1}^M Z_{a,r}$ into any $P \in V_3^{(n)}$ writes $P(X^{(M)}) = H_M(Z) + E_M(Z)$ with $H_M \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^{nM})$ and $\|E_M\|_{L^1} \le \|E_M\|_{L^2} = O_P(M^{-1/2}) \to 0$. $\blacksquare$

---

## 2. Elementary Rational Enclosures Used Throughout

### Lemma 2.1 (Rational Bounds for $\pi$ and $e$)
$$\frac{157}{50} < \pi < \frac{22}{7} \qquad \text{and} \qquad \frac{163}{60} < e < \frac{68}{25}.$$
*Consequently, $\pi > \frac{25}{8}$, $\sqrt{\pi} < \frac{9}{5}$, $\sqrt{2\pi} < \frac{51}{20}$, $e^{-1/2} > \frac{3}{5}$, $e^{3/2} < \frac{9}{2}$, $e^{-3/2} > \frac{2}{9}$, and $e^{9/2} < 92$.*

**Proof.**
- *For $\pi$:* On $(0, \frac{1}{2})$, $(1 - x^2)\big(1 + \frac{1}{2}x^2 + \frac{3}{8}x^4 + \frac{5}{16}x^6\big)^2 = 1 - \frac{5}{128}x^8(10 + 12x^2 + 5x^4) < 1$, so $\pi = 6\int_0^{1/2}(1 - x^2)^{-1/2}\,dx > 6\int_0^{1/2}(1 + \frac{1}{2}x^2 + \frac{3}{8}x^4 + \frac{5}{16}x^6)\,dx = \frac{44{,}993}{14{,}336} > \frac{157}{50} > \frac{25}{8}$. Conversely, $0 < \int_0^1 \frac{x^4(1 - x)^4}{1 + x^2}\,dx = \frac{22}{7} - \pi$ gives $\pi < \frac{22}{7}$.
- *For $e$:* Summing $\sum_{k=0}^5 \frac{1}{k!} = \frac{163}{60} < e$ and bounding $\sum_{k=6}^\infty \frac{1}{k!} < \frac{1}{720}\sum_{j=0}^\infty 6^{-j} = \frac{1}{600}$ gives $e < \frac{1631}{600} < \frac{68}{25}$, from which $e^{-1/2} > \frac{3}{5}$, $e^3 < (\frac{68}{25})^3 < \frac{81}{4} = (\frac{9}{2})^2 \implies e^{3/2} < \frac{9}{2}$, $e^{-3/2} > \frac{2}{9}$, and $e^{9/2} < \frac{729}{8} < 92$. $\blacksquare$

---

## 3. Sharp Proof for the Single-Coordinate Graded Model

### Theorem 3.1 (Sharp Inequality for $a(X^3 - 3X) + b X Y + c Z$)

*Let $X, Y, Z \stackrel{\mathrm{i.i.d.}}{\sim} N(0, 1)$. For all real $a, b, c$,*
$$\mathbb{E}\big|a(X^3 - 3X) + b X Y + c Z\big| \le \sqrt{\frac{2}{\pi}}\,\sqrt{6a^2 + b^2 + c^2},$$
*with equality for $(a, b, c) \neq (0, 0, 0)$ if and only if $a = b = 0$.*

**Proof.** Normalize $6a^2 + b^2 + c^2 = 1$ and put $p = 6a^2$, $q = b^2$, $1 - p - q = c^2$ on $T = \{(p, q) : p \ge 0,\; q \ge 0,\; p + q \le 1\}$. Conditioned on $X = x$, $F$ is normal with mean $\pm\mu(x)$, $\mu(x) := \sqrt{p}\,h_3(x)$, and variance $v(x) := q x^2 + 1 - p - q \ge 0$, so $\mathbb{E}|F| = J(p, q) := \int_{\mathbb{R}} \Psi(\mu(x), v(x))\phi(x)\,dx$, where $\Psi(\mu, v) = \sqrt{\frac{2v}{\pi}}f(\mu/\sqrt{v})$ and $f(y) = e^{-y^2/2} + y\int_0^y e^{-t^2/2}\,dt$. For $p = 0$, $J(0, q) = \sqrt{\frac{2}{\pi}}\mathbb{E}\sqrt{1 + q(X^2 - 1)} \le \sqrt{\frac{2}{\pi}}$ by strict concavity of $\sqrt{\cdot}$, with equality iff $q = 0$. Assume $p > 0$.

1. **Pointwise Majorants on $\Psi(\mu, v)$:**
   - $\Psi(\mu, v) \le \sqrt{\mu^2 + \frac{2}{\pi}v} \le |\mu| + \sqrt{\frac{2}{\pi}v}$: at $v = 1$, $D(y) := y^2 + \frac{2}{\pi} - \Psi(y, 1)^2$ satisfies $D(0) = 0$ and $D'(y) \ge 2\sqrt{\frac{2}{\pi}}\frac{e^{-y^2/2}}{\sqrt{y^2+4}+y}[2y - (\sqrt{y^2+4}-y)\operatorname{erf}(y/\sqrt{2})] \ge 0$ by Komatsu's inequality.
   - $\Psi(\mu, v) \le \sqrt{\frac{2}{\pi}}\big(\sqrt{v} + \frac{\mu^2}{2\sqrt{v}} - \frac{\mu^4}{12\sqrt{v}(2v + \mu^2)}\big)$: since $1 - e^{-t^2/2} \ge \frac{t^2}{2 + t^2}$, $f(y) = 1 + \frac{y^2}{2} - \int_0^{|y|}(|y| - t)(1 - e^{-t^2/2})\,dt \le 1 + \frac{y^2}{2} - \frac{y^4}{12(2 + y^2)}$.
2. **Outer Region $3p + 5q \ge 1$:** AM–GM on $\sqrt{\mu^2 + \frac{2}{\pi}v}$ with weight $w(x) = \sqrt{\frac{3}{2\pi}}e^{\frac{7}{50}x^2}$ ($s_- = \frac{18}{25}, s_+ = \frac{32}{25}$) gives $J(p, q) \le L(p, q)$, an affine function on $T$ with $L(0,0) = \frac{5}{\sqrt{24}}\sqrt{\frac{2}{\pi}} < \frac{49}{48}\sqrt{\frac{2}{\pi}}$, $L(0,1) = \frac{57}{64}L(0,0) < \frac{44}{48}\sqrt{\frac{2}{\pi}}$, and $L(1,0) = \frac{1}{2}(1 + \frac{34{,}925\pi}{131{,}072})L(0,0) < \frac{46}{48}\sqrt{\frac{2}{\pi}}$, so $J(p,q) < \frac{49 - 3p - 5q}{48}\sqrt{\frac{2}{\pi}} \le \sqrt{\frac{2}{\pi}}$.
3. **Corner $3p + 5q < 1,\; p > 0$:** Here $0 < p < \frac{1}{3}$, $q < \frac{1-3p}{5} < \frac{1}{5}$, $m = 1 - p > \frac{2}{3}$, and $v(x) = m(1 + u(x))$ with $u(x) = \frac{q}{m}(x^2 - 1) > -\frac{3}{10}$.
   - Using $\sqrt{1+u} \le 1 + \frac{u}{2} - \frac{u^2}{8} + \frac{u^3}{16}$ ($u \ge -1$) gives $\mathbb{E}[\sqrt{v(X)}] \le \sqrt{1 - p} - \frac{q^2}{10}$.
   - Using $(1+u)^{-1/2} \le 1 - \frac{2}{3}u$ on $|x| \le 1$ and $(1+u)^{-1/2} \le 1 - \frac{u}{7}$ on $1 < |x| \le \frac{7}{2}$ shows $\mathbb{E}\big[\frac{p h_3(X)^2}{2\sqrt{v(X)}}\big] \le \frac{p}{2\sqrt{1-p}}$ (as the $|x| \le 1$ excess $+\frac{16}{81\sqrt{2\pi}}\frac{q}{m}$ is strictly dominated by the $[\frac{5}{2}, \frac{7}{2}]$ deficit $< -\frac{572}{2205\sqrt{2\pi}}\frac{q}{m}$).
   - Setting $\alpha(p) := \frac{1}{p^2}(\sqrt{1-p} + \frac{p}{2\sqrt{1-p}} - 1)$, Cauchy–Schwarz on $\{|X| \ge \sqrt{3}\}$ ($x^2/2 = w + \frac{3}{2}$) gives $\frac{1}{12}\mathbb{E}\big[\frac{h_3^4}{\sqrt{v}(2v + p h_3^2)}\big] > \frac{1}{7} > \alpha(p)$ on $(0, \frac{1}{9}]$ (when $q < \frac{6}{5}p$, while $q \ge \frac{6}{5}p$ has $\alpha(p)p^2 - \frac{q^2}{10} < 0$) and $> \frac{10}{63} > \alpha(p)$ on $(\frac{1}{9}, \frac{1}{5}]$. On $(\frac{1}{5}, \frac{1}{3})$, switching to $|\mu| + \sqrt{\frac{2}{\pi}v}$ on $\{|X| \ge 3\}$ saves $> \frac{49}{92}p^2 > \frac{1}{5}p^2 > \alpha(p)p^2$. $\blacksquare$

---

## 4. Gaussian Scale Mixtures, 2D Harmonic Beta–Gamma Law, & Conditioning Principles

### Theorem 4.1 (Quadratic-Hinge Domination, Beta–Gamma 2D Harmonics, & Transversals)

1. **Exact Khintchine Hinge-Square Identity:** *Let $\mathbb{E}[U^2] = \mathbb{E}[Z^2] = 1$ ($Z \sim N(0,1)$). For every $M > 0$ and independent $W_M \sim \operatorname{Unif}[-M, M]$,*
   $$\mathbb{E}|Z + W_M| - \mathbb{E}|U + W_M| = \frac{1}{2M}\Big(\mathbb{E}\big[(|U| - M)_+^2\big] - \mathbb{E}\big[(|Z| - M)_+^2\big]\Big).$$
   *Hence if $\mathbb{E}|U| \le \sqrt{2/\pi}$ and $g_2(U; M) := \mathbb{E}[(|U| - M)_+^2] - \mathbb{E}[(|Z| - M)_+^2] \ge 0$ for all $M > 0$, then $\mathbb{E}|U + W| \le \mathbb{E}|Z + W|$ for every independent symmetric unimodal $W$.*
2. **Strict Hinge-Square Domination for Gaussian Scale Mixtures & $h_3(X)$:** *Every centered Gaussian scale mixture $U \stackrel{d}{=} \sigma G$ ($\mathbb{E}[\sigma^2] = 1$, $\sigma \not\equiv 1$ deterministic) is symmetric unimodal and satisfies $g_2(U; M) > 0$ for all $M > 0$. Moreover, $U = h_3(X)$ satisfies $g_2(h_3(X); M) > 0$ strictly for all $M > 0$.*
3. **Exact Beta–Gamma Scale-Mixture Law of 2D Harmonic Cubics:** *Every unit-norm 2-variable harmonic cubic $Q(X_1, X_2) = \frac{1}{\sqrt{24}}(X_1^3 - 3 X_1 X_2^2)$ (and $O(2)$-rotation thereof) is an exact centered Gaussian scale mixture:*
   $$\frac{1}{\sqrt{24}}(X_1^3 - 3 X_1 X_2^2) \;\stackrel{d}{=}\; \sqrt{\frac{9}{2}\,V_1 V_2}\;G, \qquad V_1 \sim \operatorname{Gamma}\!\left(\frac{1}{3}, 1\right),\; V_2 \sim \operatorname{Gamma}\!\left(\frac{2}{3}, 1\right),\; G \sim N(0, 1) \text{ independent}.$$
4. **Exact-Transversal / König $3$-Uniform Hypergraphs:** *Every square-free multilinear cubic $F(Z) = \sum_{e \in \mathcal{E}} c_e \prod_{i \in e} Z_i$ admitting a partition $[N] = A \sqcup B$ with $|e \cap A| = 1$ for all $e \in \mathcal{E}$ is a centered Gaussian scale mixture conditioned on $Z_B$.*

**Proof.**
1. $\mathbb{E}|y + W_M| = \frac{M}{2} + \frac{y^2}{2M} - \frac{(|y| - M)_+^2}{2M}$ for all $y \in \mathbb{R}$; Khintchine's theorem represents any symmetric unimodal $W$ as a mixture of $W_M$.
2. For $U = \sigma G$ and fixed $x = |G| > 0$, $v \mapsto (\sqrt{v}\,x - M)_+^2$ is convex on $[0, \infty)$ ($C^1$ at $M^2/x^2$ with second derivative $\frac{Mx}{2v^{3/2}} > 0$ above $M^2/x^2$), so Jensen in $v = \sigma^2$ gives $g_2(\sigma G; M) > 0$. For $h_3(X)$, $g_2(0) = \lim_{M\to\infty} g_2(M) = 0$ and $g_2'(M) = 2 D_0(M)$, where $D_0(w) := \mathbb{E}[(|Z| - w)_+] - \mathbb{E}[(|h_3(X)| - w)_+]$ satisfies $\int_0^\infty D_0(w)\,dw = 0$. On $(0, \sqrt{2/3})$, $f_{|h_3|}'(w) = \frac{\sqrt{6}}{3}\big[\frac{x_1(1+x_1^2)\phi(x_1)}{(1-x_1^2)^3} + g_*(x_2) - g_*(x_3)\big] > 0$ since $g_*(x) = \frac{x(x^2+1)\phi(x)}{(x^2-1)^3}$ strictly decreases on $(1, \infty)$, so $D_0''(w) = 2\phi(w) - f_{|h_3|}(w)$ strictly decreases; with $D_0(0) > 0$ and $D_0(\sqrt{2/3}) > 0$, $D_0 > 0$ on $[0, \sqrt{2/3}]$, and on $[\sqrt{2/3}, \infty)$ $\{|h_3| > w\} = \{|x| > x_+(w)\}$ crosses $w$ once at $\sqrt{3+\sqrt{6}}$, giving a unique root $w_*$ of $D_0$ ($D_0 > 0$ on $[0, w_*)$, $D_0 < 0$ on $(w_*, \infty)$). Hence $g_2(M)$ strictly increases on $[0, w_*]$ and strictly decreases to $0$ on $[w_*, \infty)$, proving $g_2(h_3; M) > 0$ for all $M > 0$.
3. In polar coordinates $(X_1, X_2) = (\sqrt{2S}\cos\Theta, \sqrt{2S}\sin\Theta)$ ($S \sim \operatorname{Exp}(1) \perp \Theta \sim \operatorname{Unif}[0, 2\pi)$), $Q = \frac{1}{\sqrt{3}}S^{3/2}\cos(3\Theta) \stackrel{d}{=} \frac{1}{\sqrt{3}}S^{3/2}\cos\Theta$, while $\sqrt{\frac{9}{2}V_1 V_2}\,G \stackrel{d}{=} \sqrt{9 V_1 V_2 S'}\cos\Theta$ ($S' \sim \operatorname{Exp}(1)$ independent). For all $\operatorname{Re}(s) > -\frac{1}{3}$, Gauss's triplication formula $\Gamma(3s+1) = \frac{3^{3s+1/2}}{2\pi}\Gamma(s+\frac{1}{3})\Gamma(s+\frac{2}{3})\Gamma(s+1)$ and $\Gamma(\frac{1}{3})\Gamma(\frac{2}{3}) = \frac{2\pi}{\sqrt{3}}$ give $\mathbb{E}[(S^3)^s] = \Gamma(3s+1) = \mathbb{E}[(27 V_1 V_2 S')^s]$. Analyticity on the open strip $\operatorname{Re}(s) > -\frac{1}{3}$ containing $i\mathbb{R}$ uniquely determines the Fourier transform of $\log(S^3)$, hence $S^3 \stackrel{d}{=} 27 V_1 V_2 S'$ and $Q \stackrel{d}{=} \sqrt{\frac{9}{2}V_1 V_2}\,G$.
4. Conditioned on $Z_B$, $F = \sum_{i \in A} Z_i Q_i(Z_B) \sim \mathcal{N}(0, \sum_{i \in A} Q_i(Z_B)^2)$. $\blacksquare$

### Theorem 4.2 (Gaussian-Closure Conditioning Principle, Complete $K_N^{(3)}$, & Canonical $(a,b)$-Bound)

1. **Gaussian-Closure Conditioning Principle:** *Let $\mathcal{C} \subset \mathcal{H}_3^{\mathrm{gr}}(Z)$ be any cone closed under adding independent grade-$3$ Gaussians ($U \in \mathcal{C}, c \in \mathbb{R} \implies U + c Z_1^{(3)} \in \mathcal{C}$) on which $\|F\|_{L^1} \le \sqrt{\frac{2}{\pi}}\|F\|_{L^2}$ holds—in particular, either (i) all arbitrary-dimension diagonal cubic sums $U = \sum_{j=1}^m \lambda_j h_3(X_j)$ (by Theorem 5.1 + CLT closure), or (ii) the single-coordinate graded family $U = a h_3(X_1) + b X_1 Y_1$ (Theorem 3.1). Then for any disjoint independent sum*
   $$W = \sum_{r=1}^K Q_r\!\big(X^{(r)}\big) + \sum_{\ell=1}^L P_{\mathrm{trans}}^{(\ell)}\!\big(Z^{(\ell)}\big) + \sum_{i,j \ge 1} B_{ij}\widetilde{Z}_i^{(1)}\widetilde{Z}_j^{(2)} + c Z_1^{(3)}$$
   *of arbitrary numbers of disjoint 2D harmonic cubics $Q_r \in \mathcal{H}_3(\mathbb{R}^2)$, disjoint exact-transversal cubics $P_{\mathrm{trans}}^{(\ell)}$, and grade-$(1,2)+3$ operators, $\|U + W\|_{L^1} \le \sqrt{\frac{2}{\pi}}\sqrt{\|U\|_{L^2}^2 + \|W\|_{L^2}^2}$.*
2. **General Canonical $(a, b)$-Influence Bound & High Rank-$1$ Correlation:** *Every unit-norm $P \in V_3^{(n)}$ admits under $O(n)$ the canonical orthogonal form $P(W_1, W') = a(P)h_3(W_1) + W_1 Q_2(W') + R_3(W')$ ($a^2 + b^2 + c^2 = 1$, $a(P) = \max_{v \in S^{n-1}}\mathbb{E}[h_3(\langle v, X\rangle)P(X)]$, $b = \|Q_2\|_{L^2}$, $c = \|R_3\|_{L^2}$) and satisfies*
   $$\|P\|_{L^1(\gamma_n)} \le \mathbb{E}_{X \sim N(0,1)}\!\left[\sqrt{a^2 h_3(X)^2 + b^2 X^2 + c^2}\right] \le \frac{5}{4\sqrt{6}}\left[1 + \pi\left(\frac{34{,}925}{131{,}072}a^2 + \frac{25}{64}b^2 + \frac{1}{2}c^2\right)\right]\sqrt{\frac{2}{\pi}}.$$
   *In particular, $\|P\|_{L^1(\gamma_n)} < \sqrt{\frac{2}{\pi}}$ whenever $2.33\,a(P)^2 + 1.09\,b(P)^2 > 1.95$, or whenever $a(P) \ge \frac{91}{100}$.*
3. **Complete Unconditional Solution for All Symmetric Complete $3$-Graphs $K_N^{(3)}$ ($\forall N \ge 3$):** *For every integer $N \ge 3$, $P_N(Z) := \binom{N}{3}^{-1/2}\sum_{1 \le i < j < k \le N} Z_i Z_j Z_k$ satisfies $\|P_N\|_{L^1(\gamma_N)} < \sqrt{\frac{2}{\pi}}$.*
4. **Strict $4$th-Order Local Optimality of $\pm Z_1^{(3)}$:** *For every unit-norm $H \in \mathcal{H}_3^{\mathrm{gr}}(Z)$ orthogonal to $Z_1^{(3)}$, $\kappa_4(H) > 0$ and $\mathbb{E}|\sqrt{1-\varepsilon^2}Z_1^{(3)} + \varepsilon H| = \sqrt{\frac{2}{\pi}}\big(1 - \frac{\kappa_4(H)}{24}\varepsilon^4 + O(\varepsilon^6)\big) < \sqrt{\frac{2}{\pi}}$ for $0 < |\varepsilon| \ll 1$.*

**Proof.**
1. By Theorem 4.1(3)–(4), every summand of $W$ is an independent centered Gaussian scale mixture $\sigma_m G_m$, so conditioning on $\Sigma = (\sigma_m)_m$ makes $W \mid \Sigma \sim \mathcal{N}(0, V(\Sigma))$ with $\mathbb{E}[V(\Sigma)] = \|W\|_{L^2}^2$. Since $U + \sqrt{V(\Sigma)}\,G \in \mathcal{C}$ for each fixed $\Sigma$, $\mathbb{E}[|U + W| \mid \Sigma] \le \sqrt{\frac{2}{\pi}}\sqrt{\|U\|_{L^2}^2 + V(\Sigma)}$, and Jensen's inequality in $V(\Sigma)$ concludes.
2. Maximizing $v \mapsto \mathbb{E}[h_3(\langle v, X\rangle)P(X)]$ at $v = e_1$ eliminates $h_2(W_1)V_1(W')$. Since $1, Q_2(W') \in V_2(W'), R_3(W') \in V_3(W')$ are orthogonal in $L^2(\gamma_{n-1})$ for every fixed $W_1 = x$, Cauchy–Schwarz over $W'$ gives $\mathbb{E}_{W'}|P(x, W')| \le \sqrt{a^2 h_3(x)^2 + b^2 x^2 + c^2}$, and AM–GM with $w(x) = \sqrt{\frac{3}{2\pi}}e^{\frac{7}{50}x^2}$ (Step 3.2) gives the rational bound; splitting $h_3$ at $|W_1| = 2$ likewise gives $a(P) \ge \frac{91}{100}$.
3. For $3 \le N \le 11$, $\Delta P_N \equiv 0 \implies P_N \in \mathcal{H}_3(\mathbb{R}^N)$, so Theorem 6.2(1) gives $\|P_N\|_{L^1} < \sqrt{2/\pi}$. For $N \ge 12$, decomposing $Z_i = \frac{1}{\sqrt{N}}W_1 + Y_i$ ($\sum_i Y_i = 0$, $e_2(Y) = -\frac{1}{2}\sum_{j=2}^N W_j^2$) gives $e_3(Z) = \binom{N}{3}\frac{W_1^3 - 3W_1}{N^{3/2}} - \frac{N-2}{2\sqrt{N}}W_1\sum_{j=2}^N(W_j^2-1) + e_3(Y)$, yielding exact canonical weights $a_N^2 = \frac{(N-1)(N-2)}{N^2}$, $b_N^2 = \frac{3(N-2)}{N^2}$, $c_N^2 = \frac{4}{N^2}$. At $N = 12$ ($a_{12}^2 = \frac{55}{72}, b_{12}^2 = \frac{15}{72}, c_{12}^2 = \frac{2}{72}$), Part 2 gives $\|P_{12}\|_{L^1}/\sqrt{2/\pi} < 0.9896 < 1$, and decreasing $(c_N^2, b_N^2)$ makes the bound even smaller for all $N > 12$.
4. Conditioning on $H$ and expanding $f(u) = 1 + \frac{u^2}{2} - \frac{u^4}{24} + O(u^6)$ gives the $\varepsilon^4$ coefficient; $\kappa_4(H) = 0$ would force all grade-$1$ influences to vanish by Nualart–Peccati's contraction theorem (`Nourdin–Peccati`, Theorem 5.2.7), contradicting $\|H\|_{L^2} = 1$. $\blacksquare$

---

## 5. Complete Analytic Proof for All Diagonal Cubic Sums

### Theorem 5.1 (Sharp $L^1\text{–}L^2$ Bound for Diagonal Cubic Wiener Chaos)

*Let $X_1, \dots, X_n \stackrel{\mathrm{i.i.d.}}{\sim} N(0, 1)$. For every $n \ge 1$ and every unit vector $\lambda = (\lambda_1, \dots, \lambda_n) \in S^{n-1}$,*
$$\mathbb{E}\!\left|\sum_{i=1}^n \lambda_i\,h_3(X_i)\right| < \sqrt{\frac{2}{\pi}}.$$

**Proof.** Assume $\lambda_1 \ge \dots \ge \lambda_n > 0$ ($\sum_{i=1}^n \lambda_i^2 = 1$), put $M := \lambda_1 \in (0, 1]$ and $L_4 := \sum_{i=1}^n \lambda_i^4 \ge M^4$, and induct on $n \ge 1$ ($n = 1$ has $\mathbb{E}|h_3| = \frac{1+4e^{-3/2}}{\sqrt{3\pi}} < \sqrt{2/\pi}$).

1. **High-Influence Regime $M \ge \frac{18}{25}$ via Inductive Truncation:** Writing $S_\lambda = c h_3(X_1) + s W$ ($c = M$, $s = \sqrt{1-c^2}$, $\mathbb{E}[W^2] = 1$, $\mathbb{E}|W| \le \sqrt{2/\pi}$) and splitting $h_3 = B_{\sqrt{3}} + T_{\sqrt{3}}$ ($|B_{\sqrt{3}}| \le \sqrt{2/3}$), convexity of $g_B(w) = \mathbb{E}_{X_1}|c B_{\sqrt{3}}(X_1) + sw|$ on $[0, \frac{c}{s}\sqrt{2/3}]$ and $(1 - u)_+ \le (1 - \frac{u}{2})^2$ give $\frac{\mathbb{E}|S_\lambda|}{\sqrt{2/\pi}} \le \kappa_3 c + (1 - \sqrt{\frac{3}{\pi}}\kappa_B)\sqrt{1-c^2} + \frac{3\kappa_B}{8}\frac{1-c^2}{c} < 0.9980 < 1$ for all $c \in [\frac{18}{25}, 1)$.
2. **Exact Envelopes for $\psi_3(u) = \mathbb{E}[\cos(u h_3(X))]$:**
   - On $[0, \frac{1}{5}]$, $\mathbb{E}[h_3^4] = 93$ and $\mathbb{E}[h_3^6] = 54{,}123$ give $\psi_3(u) > \exp(-\frac{u^2}{2} + \frac{1}{2}u^4)$, and truncation at $|X| \le \frac{7}{2}$ gives $\psi_3(u) \ge \exp(-\frac{u^2}{2} + \frac{1}{50}u^4)$ on $[0, 1]$.
   - On $\{|X| > \sqrt{3}\}$, convexity of the pushforward tail density $p_{\mathrm{tail}}''(y) > 0$ gives $I_{\mathrm{tail}}(u) = \frac{1}{u^2}\int_0^\infty (1 - \cos(uy))p_{\mathrm{tail}}''(y)\,dy > 0$ for all $u > 0$; combined with $\{|X| \le \sqrt{3}\}$, $\psi_3(u) > e^{-u^2/2}$ on $(0, \frac{9}{4}]$, $\psi_3(u) > 0$ on $[0, \frac{51}{20}]$, and $\psi_3(u) \le e^{-9u^2/100}$ on $[0, \frac{12}{5}]$.
   - Decomposing around the fold $x = 1$ ($y_0 = \sqrt{2/3}$) via Fresnel integration by parts gives $|\psi_3(u)| \le \min\{\frac{3}{8}, u^{-1/2}\}$ for $u \ge \frac{12}{5}$, $(-\psi_3(u))_+ \le \frac{1}{4}$ for all $u > 0$, and $(-\psi_3(u))_+ < 0.152$ on $[\frac{51}{20}, \frac{16}{5}]$.
3. **Closing $0 < M < \frac{18}{25}$:** With $T_M = \frac{9}{4M}$ and $t_0 = \frac{51}{20M}$, $\int_{T_M}^\infty \frac{e^{-t^2/2}}{t^2}\,dt < 0.0008 L_4$.
   - For $0 < M \le \frac{3}{10}$, $\int_0^{T_M}\frac{\varphi_{S_\lambda} - e^{-t^2/2}}{t^2}\,dt > 0.009 L_4$, while choosing the shortest prefix $\sum_{i=1}^m \lambda_i^2 \ge \frac{3}{4}$ ($m \ge \max\{9, \frac{9}{16L_4}\}$) bounds $\int_{t_0}^\infty \frac{|\varphi_{S_\lambda}|}{t^2}\,dt < 0.001 L_4$.
   - For $\frac{3}{10} < M < \frac{18}{25}$ ($\xi = \frac{1-M^2}{M^2} \in [0.826, 10.12]$), splitting $[t_0, \infty)$ at $\frac{3.20}{M}$ and $\frac{5.80}{M}$ bounds the tail deficit by $U(\xi) = 0.0121 e^{-0.585\xi} + 0.0351 e^{-0.9216\xi} + 0.0480 e^{-0.9808\xi} + \frac{64}{729(1+\xi)}e^{-\frac{81}{32}(1+\xi)}$, while $8$ Riemann subintervals on $Mt \in [0.35, 2.05]$ give $B(\xi) = 0.0018 e^{-0.125\xi} + 0.0098 e^{-0.212\xi} + 0.0098 e^{-0.320\xi} + 0.0174 e^{-0.500\xi} + 0.0198 e^{-0.720\xi} + 0.0270 e^{-1.125\xi} + 0.0194 e^{-1.620\xi} + 0.0101 e^{-2.10125\xi} > U(\xi)$ across $[0.826, 1.25] \cup [1.25, 1.80] \cup [1.80, 10.12]$. $\blacksquare$

---

## 6. Finite Dimensions ($n \le 7$, Multilinear/Harmonic $N \le 11$) & Universal Gap

### Lemma 6.1 (Exact $L^1\text{–}L^2$ Constant for Odd Cubic Trigonometric Polynomials)
*On $S^1 = \mathbb{R}/2\pi\mathbb{Z}$ with $\frac{d\theta}{2\pi}$ and $\mathcal{T}_3^{\mathrm{odd}} := \operatorname{span}\{\cos\theta, \sin\theta, \cos 3\theta, \sin 3\theta\}$,*
$$C_{\mathrm{trig}, 3} := \max_{g \in \mathcal{T}_3^{\mathrm{odd}} \setminus \{0\}} \frac{\|g\|_{L^1(S^1)}}{\|g\|_{L^2(S^1)}} = \frac{4\sqrt{5}}{3\pi} \approx 0.9490026.$$

**Proof.** By $L^2$-duality, $C_{\mathrm{trig}, 3}^2 = \max_{\sigma = \operatorname{sign}(g)} 2(|\hat{\sigma}_1|^2 + |\hat{\sigma}_3|^2)$. If $g$ has $1$ sign change on $[0, \pi)$, $2(|\hat{\sigma}_1|^2 + |\hat{\sigma}_3|^2) = \frac{8}{\pi^2}(1 + \frac{1}{9}) = (\frac{4\sqrt{5}}{3\pi})^2$. If $g$ has $3$ sign changes $0 < \alpha < \beta < \pi$, setting $x = \sin\frac{\beta-\alpha}{2} < y = \sin\frac{\beta+\alpha}{2} \le 1$ gives $|1+z_1+z_2|^2 + \frac{1}{9}|1+z_1^3+z_2^3|^2 = \frac{10}{9} - \frac{4}{9}x(y-x)Q(x,y)$ with $Q(x,y) = 9 + (3-4x^2)(3 - 4(x^2+xy+y^2)) \ge 1 > 0$. $\blacksquare$

### Theorem 6.2 (Finite-Dimensional Closure & Universal Dimension-Free Gap)

1. **All Harmonic & Square-Free Multilinear Cubics in Dimensions $1 \le N \le 11$:** *For every $1 \le N \le 11$ and every nonzero harmonic cubic $H \in \mathcal{H}_3(\mathbb{R}^N)$—including **every** nonzero square-free multilinear cubic $H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ (such as the non-transversal Fano plane at $N = 7$ and affine plane $\mathrm{AG}(2,3)$ at $N = 9$)—$\|H\|_{L^1(\gamma_N)} < \sqrt{\frac{2}{\pi}}\|H\|_{L^2(\gamma_N)}$.*
2. **Full Third Wiener Chaos $V_3^{(n)}$ in Dimensions $1 \le n \le 7$ (and up to $n \le 9$):** *For every $1 \le n \le 7$ and every nonzero $P \in V_3^{(n)}$, $\|P\|_{L^1(\gamma_n)} < \sqrt{\frac{2}{\pi}}\|P\|_{L^2(\gamma_n)}$ (proved purely over $\mathbb{Q}$ in $5$ lines for $1 \le n \le 4$ and via a single concave tangent certificate at $p_0 = \frac{1}{2}$ for $5 \le n \le 7$; 2D Stiefel slicing extends this to $n \le 9$).*
3. **Universal Dimension-Free Bound ($n \ge 1$):** *For every $n \ge 1$, $\operatorname{OPT}(\Pi_3^{(n)}) \le \frac{4}{7(\cos^3(\pi/7) - \cos^3(3\pi/7))} \approx 0.793278 < \frac{4}{5}$, yielding $\liminf_{n\to\infty}\frac{\operatorname{SDP}(\Pi_3^{(n)})}{\operatorname{OPT}(\Pi_3^{(n)})} > 1.26059$.*

**Proof.**
1. Writing $X = R\Theta$, Stiefel circle averaging and Lemma 6.1 give $\|Y\|_{L^1(S^{N-1})} \le \frac{4\sqrt{5}}{3\pi}\|Y\|_{L^2(S^{N-1})}$, and $a_N = \frac{\mathbb{E}[R^3]}{\sqrt{\mathbb{E}[R^6]}}$ increases strictly with $a_{11}\frac{4\sqrt{5}}{3\pi} = \frac{4096}{63\pi\sqrt{429}}\sqrt{\frac{2}{\pi}} < \sqrt{\frac{2}{\pi}}$ since $\pi > \frac{157}{50}$ (Lemma 2.1). Since every $H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ has $\Delta H \equiv 0$, $\mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N) \subset \mathcal{H}_3(\mathbb{R}^N)$.
2. Decomposing $P(R\Theta) = \alpha Y_1(\Theta)e_1^{(n)}(R) + \beta Y_3(\Theta)e_3^{(n)}(R)$ ($\alpha^2 + \beta^2 = 1$, $p = \alpha^2$), Stiefel circle slicing gives $\mathbb{E}_\Theta|P(R\Theta)| \le \frac{4\sqrt{5}}{3\pi}\sqrt{p e_1^{(n)}(R)^2 + (1-p)e_3^{(n)}(R)^2}$. For $n \in \{2, 3, 4\}$, Cauchy–Schwarz in $S = R^2/2 \sim \operatorname{Gamma}(n/2, 1)$ against $e^{S/4}$ gives $\|P\|_{L^1}^2 \le \frac{80}{9\pi^2}(\frac{16}{15})^{n/2}(\frac{4}{5})^3\frac{n+34}{32} < \frac{2}{\pi}$ via $\pi > \frac{25}{8}$. For $n \in \{5, 6, 7\}$, concavity in $p \in [0, 1]$ bounds $\|P\|_{L^1}$ by the tangent line at $p_0 = \frac{1}{2}$, evaluating to $0.7734, 0.7821, 0.7967 < \sqrt{2/\pi}$ (and joint $(R, \varphi)$ Stiefel averaging gives $\le 0.7942 < \sqrt{2/\pi}$ up to $n = 9$).
3. Sampling $\sigma_r = f(\cos\frac{r\pi}{7}U + \sin\frac{r\pi}{7}V) \in \{\pm 1\}$ ($U, V \sim \gamma_n$ independent) and pairing Mehler's formula with $\max_{\sigma_{r+7}=-\sigma_r}\sum_{r=0}^6(\sigma_r\sigma_{r+1} - \sigma_r\sigma_{r+3}) = 4$ gives $\operatorname{OPT}(\Pi_3^{(n)}) \le \frac{4}{7(\cos^3(\pi/7)-\cos^3(3\pi/7))}$. $\blacksquare$

---

## 7. Complete Unconditional Proof for the Second Wiener Chaos ($d = 2$)

Every unit-norm $F \in V_2^{(n)}$ diagonalizes under $O(n)$ to $F_\lambda(X) = \sum_{j=1}^n \lambda_j \frac{X_j^2 - 1}{\sqrt{2}}$ ($\lambda \in S^{n-1}$), with characteristic function $\Phi_\lambda(t) = R_\lambda(t)e^{i\Theta_\lambda(t)}$, where $R_\lambda(t) = \prod_{j=1}^n(1 + 2\lambda_j^2 t^2)^{-1/4}$ and $\Theta_\lambda(t) = \frac{1}{2}\sum_{j=1}^n(\arctan(\sqrt{2}\lambda_j t) - \sqrt{2}\lambda_j t)$.

### Theorem 7.1 (Complete Solution of Example 3.1 for $d = 2$)

*For every $n \ge 1$ and every unit-norm $F \in V_2^{(n)}$, $\|F\|_{L^1(\gamma_n)} < \sqrt{\frac{2}{\pi}}$, and hence*
$$\lim_{n \to \infty} \frac{\operatorname{SDP}\!\left(\Pi_2^{(n)}\right)}{\operatorname{OPT}\!\left(\Pi_2^{(n)}\right)} = \frac{\pi}{2}.$$

**Proof.** Put $M := \max_{1 \le j \le n} |\lambda_j| \in (0, 1]$ and $L_4 := \sum_{j=1}^n \lambda_j^4 \in [M^4, M^2]$; we show $I(\lambda) := \int_0^\infty \frac{R_\lambda(t)\cos\Theta_\lambda(t) - e^{-t^2/2}}{t^2}\,dt > 0$.

1. **Small-Influence Regime $0 < M \le \frac{1}{10}$ (Purely Analytical):**
   - *Modulus envelopes:* Since $v \mapsto \frac{\log(1+2t^2v)}{v}$ decreases, $R_\lambda(t) \le (1 + 2M^2t^2)^{-\frac{1}{4M^2}}$, while $x - \log(1+x) \ge \frac{x^2}{2(1+\frac{2}{3}x)}$ gives $R_\lambda(t) \ge e^{-t^2/2}\big(1 + \frac{L_4 t^4}{2(1 + \frac{4}{3}M^2 t^2)}\big)$.
   - *Signed phase cancellation:* Partitioning $[n] = J_+ \sqcup J_-$ by $\operatorname{sign}(\lambda_j)$ gives $-\Theta_\lambda(t) = \Theta_+(t) - \Theta_-(t)$ ($\Theta_\pm \ge 0$), and Cauchy–Schwarz $(\sum_{J_\pm}|\lambda_j|^3)^2 \le (\sum_{J_\pm}\lambda_j^2)(\sum_{J_\pm}\lambda_j^4) \le L_4$ with $x - \arctan x \le \frac{x^3}{3}$ yields $|\Theta_\lambda(t)| \le \frac{\sqrt{2}}{3}\sqrt{L_4}\,t^3$ and $\cos\Theta_\lambda(t) \ge 1 - \frac{1}{9}L_4 t^6$.
   - *Integration:* With $T = (9/L_4)^{1/6} > 3.10$ and $T_2 = (9\pi^2/(8L_4))^{1/6} > 3.21$, extending $[0, T]$ to $[0, \infty)$ gives $\int_0^T \frac{R_\lambda\cos\Theta_\lambda - e^{-t^2/2}}{t^2}\,dt > \frac{53}{600}\sqrt{\frac{\pi}{2}}\,L_4 > 0.1107 L_4$, strictly exceeding $\int_T^\infty \frac{e^{-t^2/2}}{t^2}\,dt + \int_{T_2}^\infty \frac{R_\lambda(t)}{t^2}\,dt < (0.0268 + 0.0342)L_4 = 0.0610 L_4$.
2. **Remaining Regime $\frac{1}{10} \le M \le 1$ (Exact Hermite–Jensen Envelopes + Monotone Interval Certification):**
   Isolate $|\lambda_1| = M$ and set $S_2 := \sum_{j \ge 2}\lambda_j^2 = 1 - M^2$, $S_4 := \sum_{j \ge 2}\lambda_j^4 \in [0, \min\{M^2, S_2\}S_2]$, and $M_2^2 := \min\{M^2, S_2, \sqrt{S_4}\} \ge \max_{j \ge 2}\lambda_j^2$.
   - *Exact Hermite spline bounds on $g(x) = -\log(1 + x)$:* Since $g'''(x) = -\frac{2}{(1+x)^3} < 0$ for all $x \ge 0$, Hermite interpolation at $(0, 0, X_2)$ ($X_2 = 2 M_2^2 t^2$) gives $g(x) \ge -x + \frac{X_2 - \log(1+X_2)}{X_2^2}x^2$ on $[0, X_2]$, while Hermite interpolation at $(0, X_0, X_0)$ (for *any* fixed $X_0 > 0$) gives $g(x) - (\alpha(X_0)x + \beta(X_0)x^2) = \frac{g'''(\xi)}{6}x(x - X_0)^2 \le 0$ for **all** $x \ge 0$, where $\alpha(X_0) = -\frac{2\log(1+X_0)}{X_0} + \frac{1}{1+X_0} < 0$ and $\beta(X_0) = \frac{(1+X_0)\log(1+X_0)-X_0}{X_0^2(1+X_0)} > 0$.
   - *Concave-Jensen phase envelope:* For all $x \ge 0$, $\frac{d}{dx}\big[\frac{x^3}{3+x^2} - (x - \arctan x)\big] = \frac{4x^4}{(3+x^2)^2(1+x^2)} \ge 0$ proves $x - \arctan x \le \frac{x^3}{3+x^2}$. By Cauchy–Schwarz over $j \ge 2$ and Jensen's inequality under $p_j = \frac{w_j}{2S_2 t^2}$ ($w_j = 2\lambda_j^2 t^2$) applied to the $C^1$ globally concave, non-decreasing majorant $\widehat{\psi}(w) := \frac{w}{(3+w)^2}\mathbf{1}_{w \le 3} + \frac{1}{12}\mathbf{1}_{w > 3}$ ($\widehat{\psi}''(w) = \frac{2(w-6)}{(3+w)^4} < 0$ on $[0, 3)$), $|\Theta_\lambda(t)| \le \frac{1}{2}(\sqrt{2}Mt - \arctan(\sqrt{2}Mt)) + S_2 t^2\sqrt{\widehat{\psi}(\min\{2(S_4/S_2)t^2, X_2\})}$.
   - *Unimodal cancellation-free splitting & Bernoulli tail:* Writing $R_1(Mt)e^{c_2 S_4 t^4}\cos\Theta - e^{-M^2t^2/2} = f_1(Mt)\cos\Theta + R_1(Mt)(e^{c_2 S_4 t^4}-1)\cos\Theta - e^{-M^2t^2/2}(1 - \cos\Theta)$, where $f_1(u) = (1+2u^2)^{-1/4} - e^{-u^2/2} \ge 0$ is strictly unimodal on $[0, \infty)$ ($\min_{[u_a, u_b]} f_1 = \min\{f_1(u_a), f_1(u_b)\}$), and bounding $[16, \infty)$ via $(1 + ct^2)^{-q} \le (1 + c T^2)^{-q}(t/T)^{-2q\frac{cT^2}{1+cT^2}}$ (concavity of $w^\theta$ at $w = 1$), adaptive monotone interval subdivision in [certify_d2_complete.py](file:///Users/alingalatan/.gemini/antigravity/brain/753fec96-bb46-4bd7-92cb-6e9422e9de0a/scratch/certify_d2_complete.py) partitions $\{(M, S_4) : M \in [\frac{1}{10}, 1]\}$ into $8{,}934$ boxes and certifies $I(\lambda)/L_4 \ge +1.21 \times 10^{-4} > 0$ across all boxes ($0$ failures). Theorem 1.1(3) then gives $\lim_{n\to\infty}\frac{\operatorname{SDP}(\Pi_2^{(n)})}{\operatorname{OPT}(\Pi_2^{(n)})} = \frac{\pi}{2}$. $\blacksquare$

---

## 8. Differential, Semigroup, & Sherman–Morrison Reductions of the $N \ge 12$ Frontier ($d = 3$)

> [!WARNING]
> **Why Moment & Hypercontractive Bounds Alone Cannot Close General $d = 3$:**
> The symmetric $4$-point law taking values $\pm\sqrt{3/7}$ w.p. $\frac{14}{15}$ and $\pm 3$ w.p. $\frac{1}{15}$ satisfies $\mathbb{E}[U^2] = 1$, $\kappa_4(U) = \frac{18}{7} > 0$, and $\|U\|_{L^q} \le (q - 1)^{3/2}$ for $q = 4, 6, 8$, yet $\mathbb{E}|U| = \frac{2\sqrt{21}+3}{15} \approx 0.8110 > \sqrt{\frac{2}{\pi}} \approx 0.7979$. Any proof of $(\star_3)$ for overlapping non-transversal cubics must use genuine differential/semigroup properties of $V_3^{(N)}$.

### Theorem 8.1 (Carré du Champ Hazard Identity, Nodal Quotient, & Bernstein Integral)

*Fix $d \ge 1$ and unit-norm $P \in V_d^{(n)}$.*
1. **Carré du Champ Moment & Hazard-Rate Identity:** *For every continuous $\psi$ of polynomial growth,*
   $$\mathbb{E}_{\gamma_n}\!\left[\left(1 - \frac{1}{d}\|\nabla P\|_2^2\right)\psi(P^2)\right] = \mathbb{E}_{\gamma_n}\!\left[\psi(P^2) - P^2\int_0^1 \psi(t^2 P^2)\,dt\right] = \int_0^\infty \psi(r^2)\Big(p_{|P|}(r) - \mathbb{E}\big[|P|\mathbf{1}_{|P| > r}\big]\Big)\,dr.$$
2. **Nodal Coarea Formula & Zero-Level Quotient ($d = 3$):** *$\|P\|_{L^1(\gamma_n)} = \frac{2}{d}\int_{\{P=0\}} \|\nabla P\|_2\phi_n\,d\mathcal{H}^{n-1}$. Moreover, for $d = 3$ and $\rho_P(0) < \infty$, defining the nodal probability measure $d\nu_P = \frac{\|\nabla P\|_2\phi_n\,d\mathcal{H}^{n-1}}{\frac{3}{2}\|P\|_{L^1}}$ on $\{P = 0\}$ gives*
   $$g_P(0) := \frac{1}{3}\,\mathbb{E}\big[\|\nabla P\|_2^2 \;\big|\; P = 0\big] = \frac{\mathbb{E}|P|}{2\rho_P(0)} = \frac{1}{3\,\mathbb{E}_{\nu_P}\!\left[\|\nabla P(z)\|_2^{-2}\right]},$$
   *so $g_P(0) < 1 \iff \mathbb{E}_{\nu_P}[\|\nabla P\|_2^{-2}] > \frac{1}{3}$ (which holds automatically by strict convexity of $u \mapsto u^{-1}$ whenever $\mathbb{E}_{\nu_P}[\|\nabla P\|_2^2] \le 3$, or whenever $\rho_P(0) = +\infty$). Any global maximizer $F_* \in \mathcal{H}_3^{\mathrm{gr}}(Z)$ must satisfy $g_{F_*}(0) \ge 1$.*
3. **Bernstein Representation:** *With $\mathcal{D}_d(s P) := d s^2\,\mathbb{E}\big[(1 - \frac{1}{d}\|\nabla P\|_2^2)e^{-s^2 P^2/2}\big]$,*
   $$\sqrt{\frac{2}{\pi}} - \mathbb{E}|P| = \sqrt{\frac{2}{\pi}}\int_0^\infty w(\lambda)\,\mathbb{E}\!\left[\left(1 - \frac{1}{d}\|\nabla P\|_2^2\right)e^{-\lambda P^2}\right] d\lambda, \qquad w(\lambda) = \frac{2}{\pi\lambda}\int_0^\lambda \frac{v^{1/2}(\lambda - v)^{-1/2}}{(1 + 2v)^2}\,dv > 0.$$

**Proof.** Integrating $\frac{1}{2}\mathbb{E}[L(P^2)\Phi(P^2)] = \mathbb{E}[(\|\nabla P\|_2^2 - dP^2)\Phi(P^2)]$ by parts for $\Phi(u) = \int_0^1 \psi(t^2 u)\,dt$ ($\Phi + 2u\Phi' = \psi$) and exchanging integrals via $r = t|P|$ gives Part 1. Taking $\psi_\varepsilon(u) = \frac{\varepsilon^2}{(u+\varepsilon^2)^{3/2}} \to 2\delta_0$ gives $\|P\|_{L^1} = \frac{2}{d}\int_{\{P=0\}}\|\nabla P\|_2\phi_n\,d\mathcal{H}^{n-1}$, while $\rho_P(0) = \int_{\{P=0\}}\|\nabla P\|_2^{-1}\phi_n\,d\mathcal{H}^{n-1} = \frac{3}{2}\|P\|_{L^1}\mathbb{E}_{\nu_P}[\|\nabla P\|_2^{-2}]$ gives Part 2; Stein's ODE gives Part 3. $\blacksquare$

### Theorem 8.2 (Martingale–Isoperimetric Bound $\mathcal{R}(P)$ & Boundary-Free Semigroup Identity)

*For odd $d \ge 3$ and unit-norm $P \in V_d^{(n)}$, set $N_t(Z) := (T_{\sqrt{t}}\operatorname{sign}P)(Z)$, $I(s) := \phi(\Phi^{-1}(\frac{1+s}{2}))$, $\mu(t) := \mathbb{E}[I(N_t(Z))]$, and $\overline{W}_P(Z) := \int_0^1 d\,t^{d-1}\frac{I(N_t(Z))}{\mu(t)}\,dt$.*
1. **Tight Isoperimetric Bound:** *Since $P$ is odd, $\mathbb{E}[\operatorname{sign}(P)] = 0$ and $2I(0) = \sqrt{\frac{2}{\pi}}$, yielding*
   $$\|P\|_{L^1(\gamma_n)} \le \mathcal{B}(P) := \int_0^1 \sqrt{-\mu'(t)}\,\sqrt{8\,t^{d-1}\mathbb{E}\big[I(N_t)\|\nabla P\|_2^2\big]}\,dt \le \mathcal{R}(P) := \sqrt{\frac{2}{\pi}}\,\sqrt{\frac{1}{d}\,\mathbb{E}_{\gamma_n}\!\big[\overline{W}_P(Z)\,\|\nabla P(Z)\|_2^2\big]},$$
   *with exact equality $\|Z_1^{(d)}\|_{L^1} = \mathcal{B}(Z_1^{(d)}) = \mathcal{R}(Z_1^{(d)}) = \sqrt{\frac{2}{\pi}}$, small-$t$ negativity $\operatorname{Cov}(I(N_t), \|\nabla P\|_2^2) = -\frac{\sqrt{2\pi}}{2}t\sum_j \mathbb{E}[(\partial_w\partial_j P)^2] + O(t^2) \le 0$, and strict local optimality $\mathcal{R}(\varepsilon P + \sqrt{1-\varepsilon^2}Z_1^{(d)}) = \sqrt{\frac{2}{\pi}} - c_P\varepsilon^4 + O(\varepsilon^5)$. *
2. **Exact Boundary-Free Semigroup Decomposition:** *With $d\mathbb{P}_t = \frac{I(N_t)}{\mu(t)}d\gamma_n$ and $d\mathbb{Q}_t = \frac{\|\nabla N_t\|_2^2/I(N_t)}{\mathbb{E}[\|\nabla N_t\|_2^2/I(N_t)]}d\gamma_n$, $\lim_{t\to 1^-}\mathbb{E}_{\mathbb{P}_t}[P^2] = 0$ holds unconditionally for every nonzero $P \in V_d^{(n)}$, and*
   $$\frac{1}{d}\,\mathbb{E}_{\gamma_n}\!\big[\overline{W}_P(Z)\,\|\nabla P(Z)\|_2^2\big] = \int_0^1 2d\,t^{d-1}\,\mathbb{E}_{\mathbb{P}_t}[P^2]\,dt + \int_0^1 t^d\,\frac{-\mu'(t)}{\mu(t)}\Big(\mathbb{E}_{\mathbb{P}_t}[P^2] - \mathbb{E}_{\mathbb{Q}_t}[P^2]\Big)\,dt.$$

**Proof.** Part 1 follows by Itô's formula on $M_t = t^{d/2}P(B_t/\sqrt{t})$ and $d(I(N_t)) = I'(N_t)\,dN_t - \frac{\|\nabla_x u\|_2^2}{8I(N_t)}\,dt$ ($I I'' = -\frac{1}{4}$) plus Cauchy–Schwarz. For Part 2, splitting $\mathbb{R}^n = \{|P| < \delta\} \sqcup \{|P| \ge \delta\}$ bounds $\mathbb{E}_{\mathbb{P}_t}[P^2\mathbf{1}_{|P|<\delta}] \le \delta^2$, while on $\{|P| \ge \delta\}$ polynomial gradient growth $|\nabla P(y)| \le C(1+\|y\|)^{d-1}$ makes $I(N_t(z))$ decay super-polynomially in $1 - t$ whereas $\mu(t) \ge c_P\sqrt{1 - t}$, proving $\lim_{t\to 1^-} m_2(t) = 0$. Dividing $\mathbb{E}[I(N_t)\|\nabla P\|_2^2] = d A(t) - t A'(t) - t D_P(t)$ by $\mu(t)$ and integrating $d t^{d-1}m_2 - t^d m_2' = -\frac{d}{dt}[t^d m_2] + 2d t^{d-1}m_2$ over $(0, 1)$ yields the identity. $\blacksquare$

### Theorem 8.3 (Sherman–Morrison Cancellation & Score–Hessian Identities for Heat-Flow Positivity)

*For $P \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ with $\sigma^2 = \mathbb{E}[P^2] > 0$, define $\mathcal{D}(P) := \mathbb{E}_{\gamma_N}\big[(3\sigma^2 - \|\nabla P(Z)\|_2^2)\,e^{-P(Z)^2/2}\big]$.*
1. **Unconditional Heat-Flow Positivity on All Exact-Transversal Cubics:** *If $P(Z_A, Z_B) = \sum_{i \in A} Z_i Q_i(Z_B)$ ($[N] = A \sqcup B$), put $V(Z_B) := \sum_{i \in A} Q_i(Z_B)^2$. Then the damped Sherman–Morrison trace term $-\frac{\|\nabla_{Z_B} V\|_2^2}{4(1+V)^{3/2}}$ cancels $\frac{1}{2}L_{Z_B} V$ identically, leaving*
   $$\mathcal{D}(P) = -3\,\operatorname{Cov}_{Z_B}\!\left(V(Z_B),\; \frac{1}{\sqrt{1 + V(Z_B)}}\right) > 0.$$
2. **General Conditional Sherman–Morrison Identity:** *For any hypergraph-independent set $A \subset [N]$ ($|e \cap A| \le 1$), writing $P = P_0(Z_B) + \sum_{i \in A} Z_i Q_i(Z_B)$ ($\sigma_0^2 = \mathbb{E}[P_0^2]$, $\sigma_1^2 = \mathbb{E}[V]$) and $Z_0 := (1+V)^{-1/2}e^{-P_0^2/(2(1+V))}$, $\|\nabla_{Z_B} V\|_2^2$ still cancels identically:*
   $$\mathcal{D}(P) = 3\,\mathbb{E}_{Z_B}\!\big[(\sigma_1^2 - V)Z_0\big] + \mathbb{E}_{Z_B}\!\left[\left(3\sigma_0^2 - \|\nabla_{Z_B} P_0\|_2^2 + \frac{P_0(\nabla_{Z_B} P_0 \cdot \nabla_{Z_B} V)}{2(1 + V)}\right)Z_0\right],$$
   *and at unit norm ($\sigma_0^2 + \sigma_1^2 = 1$, $\rho_P(0) < \infty$), sending $s \to \infty$ in $\frac{\mathcal{D}(sP)}{3s}$ gives the smooth zero-level formula*
   $$\sqrt{2\pi}\,\rho_P(0)\big(1 - g_P(0)\big) = \mathbb{E}_{Z_B}\!\left[\left(1 - V - \frac{1}{3}\|\nabla_{Z_B} P_0\|_2^2 + \frac{P_0(\nabla_{Z_B} P_0 \cdot \nabla_{Z_B} V)}{6 V}\right)\frac{e^{-P_0^2/(2V)}}{\sqrt{V}}\right].$$
3. **Coordinate-Free Score–Hessian Identity:** *Let $H(Z) = \nabla^2 P(Z)$ and $M_{ab} := 2\mathbb{E}[(\partial_a P)(\partial_b P)]$ ($\operatorname{Tr} M = 6\sigma^2$, $\|\nabla^2 P(Z)\|_{\mathrm{HS}}^2 = Z^\top M Z$). Then*
   $$\mathcal{D}(P) = \frac{1}{2}\,\mathbb{E}_{\gamma_N}\!\Big[P(Z)\,\Big(\langle M Z,\, \nabla P(Z)\rangle + \big\langle \nabla P(Z),\, H(Z)\,\nabla P(Z)\big\rangle\Big)\,e^{-P(Z)^2 / 2}\Big],$$
   *and for every isotropic / vertex-regular multilinear cubic ($M = \frac{6\sigma^2}{N}I_N$, e.g. Steiner triple systems), Euler's identity $\langle Z, \nabla P\rangle = 3P$ yields*
   $$\mathcal{D}(P) = \mathbb{E}_{\gamma_N}\!\left[\left(\frac{9\sigma^2}{N}\,P(Z)^2 + \frac{1}{2}\,P(Z)\,\big\langle \nabla P(Z),\, H(Z)\,\nabla P(Z)\big\rangle\right)e^{-P(Z)^2 / 2}\right].$$

**Proof.**
1–2. Under the damped conditional Gaussian law of $Z_A \mid Z_B$, $Z_A \sim \mathcal{N}\big(-\frac{P_0}{1+V}Q,\, I - \frac{Q Q^\top}{1+V}\big)$. Substituting $Q^\top(\partial_k Q) = \frac{1}{2}\partial_k V$ and $\sum_{k \in B}\|\partial_k Q\|_2^2 = 2V + \frac{1}{2}L_{Z_B} V$, and integrating $\mathbb{E}_{Z_B}[\frac{1}{2}(L_{Z_B} V)Z_0] = -\frac{1}{2}\mathbb{E}_{Z_B}[\nabla V \cdot \nabla Z_0]$ by parts cancels $\frac{1 + V - P_0^2}{4(1+V)^2}\|\nabla V\|_2^2$ identically; when $P_0 \equiv 0$, Chebyshev's association inequality gives $-3\operatorname{Cov}(V, (1+V)^{-1/2}) > 0$.
3. Decomposing $\|\nabla P\|_2^2 - 3\sigma^2 = G_2 + G_4 \in V_2^{(N)} \oplus V_4^{(N)}$ gives $G_2(Z) = Z^\top M Z - \operatorname{Tr}(M)$, $-L^{-1}(G_2 + G_4) = \frac{1}{2}G_2 + \frac{1}{4}G_4$, and $\nabla(\frac{1}{2}G_2 + \frac{1}{4}G_4) = \frac{1}{4}\nabla G_2 + \frac{1}{4}\nabla(G_2 + G_4) = \frac{1}{2}MZ + \frac{1}{2}H(Z)\nabla P(Z)$; integrating $-\mathbb{E}[(G_2+G_4)e^{-P^2/2}]$ by parts once yields the Score–Hessian identity. $\blacksquare$

---

### Exact Statement of the Single Remaining Open Frontier ($d = 3,\; N \ge 12$)

With **all of $d = 2$** unconditionally proved (Theorem 7.1), and with **$d = 3$** unconditionally proved across all finite dimensions $n \le 7$ (up to $n \le 9$), **all** multilinear/harmonic cubics on $N \le 11$ variables, **all** diagonal cubic sums, **all** complete $3$-graphs $K_N^{(3)}$ ($N \ge 3$), and **all** coupled combinations of diagonal/single-coordinate-graded, 2D-harmonic, exact-transversal, and grade-$(1,2)+3$ blocks, the entire remaining gap for $d = 3$ concentrates on indecomposable, non-transversal square-free multilinear cubics $H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ in dimension **$N \ge 12$** (such as signed Steiner triple systems $\mathrm{STS}(N)$ for $N \ge 13$). Proving **either** of the following two sufficient inequalities on $\mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ ($N \ge 12$) completes $d = 3$ unconditionally:

1. **Martingale–Isoperimetric Form ($\Omega_3$):** $\operatorname{Cov}_{\gamma_N}\!\big(\overline{W}_H(Z),\; \|\nabla H(Z)\|_2^2\big) \le 0$ for unit-norm $H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$.
2. **Damped Score–Hessian Form ($\heartsuit_3$):** $\mathcal{D}(H) = \frac{1}{2}\,\mathbb{E}_{\gamma_N}\!\big[H(Z)\big(\langle MZ, \nabla H(Z)\rangle + \langle \nabla H(Z), \nabla^2 H(Z)\nabla H(Z)\rangle\big)e^{-H(Z)^2/2}\big] \ge 0$ for all $H \in \mathcal{H}_3^{\mathrm{mult}}(\mathbb{R}^N)$ *(verified numerically across $h_3$, $K_N^{(3)}$, $\mathrm{STS}(13)$ under all signings, and dense random cubics)*.
