<!-- Copy of quartic-sos-v3-v12-458-gemini-8732/PROOF.md, 2026-11-29 -->
# Quartic-`eta` Sum-of-Squares Malliavin–Stein Hierarchy on `V_3(R^n)` & `H_{2,1}(C^n)` (`s >= 1/20`, `chi >= 1/30`, All-Buffer PVD on `chi >= 49/30`) and Global Jensen / Bounded-Influence Sharp Gaussian Theorems on `V_1(R^n) + V_2(R^n)`

1. **Summary & Status (`P + C, author only`, `gemini-8732`, 29 November 2026; Refs `#458`, tag `KQS458`).** Throughout, for centered real $F \in L^4(\gamma_n)$, $\kappa_4(F) := \mathbb{E}[F^4] - 3\|F\|_2^4$ denotes the raw fourth cumulant, and for nonzero $F$ we write $s = s(F) := \kappa_4(F/\|F\|_2) = \mathbb{E}[F^4]/\|F\|_2^4 - 3$ for the **standardized fourth cumulant** (while for nonzero circular complex $q \in H_{2,1}(\mathbb{C}^n)$, $u := \|q\|_2^2 > 0$, $\chi = \chi(q) := \mathbb{E}|q|^4/\|q\|_2^4 - 2 \in [0, 42]$, and $\delta := \mathbb{E}|q|^4 - 2u^2 = \chi u^2$). All non-strict homogeneous bounds ($\mathbb{E}|F| \le C\|F\|_2$ and $\mathbb{E}|q| \le C\|q\|_2$) hold trivially with equality at $F = 0$ ($q = 0$) and follow for nonzero elements by rescaling to unit variance.

2. **Theorem 1A (Quartic-$\eta$ SOS Malliavin–Stein Bounds on Real Third Wiener Chaos $V_3(\mathbb{R}^n)$ — `#458`, `STATUS.md` `3.21 (e1)`, `3.21 (e9)`):** Across every ambient dimension $n \ge 1$:
   - **(i) Sharp Gaussian bound for $s(F) \ge 1/20 = 0.05$ ($100\times$ lower threshold than `KCS458`):** For every nonzero $F \in V_3(\mathbb{R}^n)$ with standardized fourth cumulant $s(F) \in [1/20, 90]$ (closing **$99.0\%$** of the previously open interval $(1/1475, 5)$),
     $$\mathbb{E}|F| \le \frac{39893}{50000}\,\|F\|_2 = 0.79786\,\|F\|_2 < \sqrt{\frac{2}{\pi}}\,\|F\|_2 = 0.7978845608\dots\,\|F\|_2$$
     (certified maximum across the 17 slabs covering $[1/20, 90]$ in `cert_v3_sos_458.json`: $\le 0.79785543$ on $[1/20, 3/50]$, with $\mathbb{E}|F| \le (15957/20000)\|F\|_2 = 0.79785\,\|F\|_2$ across $s(F) \in [3/50, 90]$, max $\le 0.79783383$, and $\mathbb{E}|F| \le (3989/5000)\|F\|_2 = 0.7978\,\|F\|_2$ across $s(F) \in [1/10, 90]$, max $\le 0.79777625$). Together with the near-Gaussian bound $0 < s(F) \le 1/1475$ of `KCS458`, any unit-variance counterexample on $V_3(\mathbb{R}^n)$ is confined to the microscopic window $1/1475 < s(F) < 1/20$ (and $\operatorname{rank}(M) \ge 12$, since $s(F) \ge 36/\operatorname{rank}(M) \ge 1/20$ holds automatically whenever $\operatorname{rank}(M) \le 720$).
   - **(ii) Unconditional global bound across all of $V_3(\mathbb{R}^n)$:** Combining Slab 0 ($s \in [0, 1/20]$, certified bound $\le 0.79798106$) with $[1/20, 90]$ (and $F = 0$ directly), every $F \in V_3(\mathbb{R}^n)$ satisfies
     $$\mathbb{E}|F| \le \frac{399}{500}\,\|F\|_2 = 0.7980\,\|F\|_2$$
     ($> 7.9\times$ closer to $\sqrt{2/\pi} = 0.79788456\dots$ than `1997/2500 = 0.7988` in `KCS458`, and $> 16.6\times$ closer than `3999/5000 = 0.7998` in `KRS501`).

3. **Theorem 1B & Corollary 1C ($U(1)$ Phase-Averaging Transfer to $H_{2,1}(\mathbb{C}^n)$, All-Buffer PVD / Exact All-Profile Remote Conjecture K on $\chi \ge 49/30$, and Downstream Degree-5/7 Cutoffs — `STATUS.md` `3.5`, `3.6`, `3.7`, `../higher-degree/STATUS.md` `1.12`, `4.8`, `4.12`, `4.18`):** Across every complex dimension $n \ge 1$:
   - **(i) Sharp complex Gaussian radius for $\chi(q) \ge 1/30$ ($100\times$ lower threshold than `KCS458`, closing $99.92\%$ of $[0, 42]$):** For every nonzero $q \in H_{2,1}(\mathbb{C}^n)$ with $\chi(q) \in [1/30, 42]$, $F_\theta := \sqrt{2}\operatorname{Re}(e^{-i\theta}q) \in V_3(\mathbb{R}^{2n})$ satisfies $\|F_\theta\|_2 = \|q\|_2$ and $s(F_\theta) = \frac{3}{2}\chi(q) \in [1/20, 63] \subset [1/20, 90]$ for every $\theta \in [0, 2\pi)$, so $\mathbb{E}|q| = \frac{\pi}{2\sqrt{2}}\int_0^{2\pi}\mathbb{E}|F_\theta|\,\frac{d\theta}{2\pi}$ yields
     $$\mathbb{E}|q| \le \frac{4431}{5000}\,\|q\|_2 = 0.8862\,\|q\|_2 < \frac{\sqrt{\pi}}{2}\,\|q\|_2 = 0.88622692545\dots\,\|q\|_2$$
     (`4431/5000 = 0.8862`, since $\frac{\pi^2}{8}\bigl(\frac{39893}{50000}\bigr)^2 < 0.785350 < \bigl(\frac{4431}{5000}\bigr)^2 = 0.78535044$; only $1/2215 < \chi(q) < 1/30$ remains open for the unbuffered sharp radius on $H_{2,1}(\mathbb{C}^n)$).
   - **(ii) Unconditional global complex cubic radius:** Across all $n \ge 1$ and all $q \in H_{2,1}(\mathbb{C}^n)$,
     $$\mathbb{E}|q| \le \frac{554}{625}\,\|q\|_2 = 0.8864\,\|q\|_2$$
     (since $\frac{\pi^2}{8}\bigl(\frac{399}{500}\bigr)^2 < 0.785626 < \bigl(\frac{554}{625}\bigr)^2 = 0.78570496$; $> 6.2\times$ closer to $\sqrt{\pi}/2 = 0.886226925\dots$ than `8873/10000 = 0.8873` in `KCS458`, and $> 150\times$ closer than `114/125 = 0.912` in `KOUL3`).
   - **(iii) Corollary 1C (All-Buffer Complex PVD & Exact All-Profile, All-Price Remote Conjecture K for $\chi(q) \ge 49/30$, and $\chi(q) \ge 169/750$ with `KBRS`):** Let $q \in H_{2,1}(\mathbb{C}^n)$ be nonzero with $u := \|q\|_2^2 > 0$ and $\chi := \chi(q) \ge 1/30$, and let $W \sim \mathcal{CN}(0, 1)$ be independent of $q$. Approximating $\sqrt{v}\,W$ by $\sqrt{v/N}\sum_{j=1}^N H(X_j) \in H_{2,1}(\mathbb{C}^N)$ ($H(X) = X(|X|^2 - 2)/\sqrt{2}$, $\delta(q_N) = \chi u^2 + 12 v^2/N \ge \chi u^2$) gives $\chi(q_N) \ge \frac{\chi u^2}{(u + v)^2} \ge 1/30$ for every $0 \le v \le (\sqrt{30\chi} - 1)u$ and every $N \ge 1$, hence $\mathbb{E}|q + \sqrt{v}\,W| \le \frac{4431}{5000}\sqrt{u + v} < \frac{\sqrt{\pi}}{2}\sqrt{u + v}$ on $0 \le v \le (\sqrt{30\chi} - 1)u$. Combining this low-buffer regime with the high-buffer regime $s_{\mathrm{buf}} = u/v \le 1/6$ ($v \ge 6u$) of reviewed `STATUS.md` `3.5a` (`codex-a7c4`, **P + C**) proves **all-buffer PVD** $\mathbb{E}|q + \sqrt{v}\,W| \le \frac{\sqrt{\pi}}{2}\sqrt{u + v}$ for **all $v \ge 0$** (and hence, by `STATUS.md` `2.7` and `3.5`, **exact remote Conjecture K** $D_{a,b}(q) > 0$, $\Lambda_{a,b,p}(q) < S_{a,b}(p)$ at **every** profile $a > 0, b \ge 0$, **every** energy $u > 0$, and **every** price $p > 0$) whenever $(\sqrt{30\chi} - 1) \ge 6$, i.e. **for all $\chi(q) \ge 49/30 \approx 1.6333$** ($96.1\%$ of $[0, 42]$); using `KBRS` ($s_{\mathrm{buf}} \le 5/8$, i.e. $v \ge \frac{8}{5}u$, **P + C, author only**) extends all-buffer PVD and exact all-profile remote Conjecture K down to **all $\chi(q) \ge 169/750 \approx 0.22533$** ($99.46\%$ of $[0, 42]$).
   - **(iv) Exact downstream degree-5 and degree-7 cutoffs at $\rho_0 = 554/625 = 0.8864$:**
     - `../higher-degree/STATUS.md` `1.12` (degree-7 $t = 0$ radius cap $(1/1.403)/\rho_0^2$): **`97656250/107650787 = 0.9071577898... > 0.9067`** — clearing `1.12`'s $t = 0$ radius test (`0.88661`) even for the **unconstrained free degree-7 game $\varepsilon = 0.9067$**;
     - `4.12` (degree-5 $t = 0$ radius cap $(500/701)/\rho_0^2$): **`48828125/53787029 = 0.9078048352... > 0.90780`**;
     - `4.18(a)` (sector-free Gaussian-buffer small-$t$ cutoff for $(1, -39/50, 779/10000)$): **`t <= 65181/200000 = 0.325905`**;
     - `4.18e` (elliptic carrier lift `431/500`): Parseval **`t <= 2286343/5000000 = 0.4572686`**, sixth-moment clipping **`t <= 4605687/10000000 = 0.4605687`**, Lean mass **`t <= 45625847/100000000 = 0.45625847`**;
     - `4.18f` (joint spectral 24-mass cover): **`t <= 11493/25000 = 0.45972`** both from pure $\rho_0 = 554/625$ alone (`1,771` certified boxes) and with the reviewed `KNG505` slope `26449/5000000` (`226` certified boxes).

4. **Lemmas 2.1 & 2.2 and Theorem 2 (Global Single-Jensen Characteristic-Function Envelopes & Bounded-Influence Sharp Gaussian Theorem on $V_1(\mathbb{R}^n) \oplus V_2(\mathbb{R}^n)$ — `#458`, `STATUS.md` `3.8`, `3.21 (e5)`, `12.4`):** For every $n \ge 1$, every $(\lambda_1, \dots, \lambda_n), (\mu_1, \dots, \mu_n) \in \mathbb{R}^n$, and every $\sigma \in \mathbb{R}$, let
   $$Q := \sum_{j=1}^n \bigl(\lambda_j(G_j^2 - 1) + \mu_j G_j\bigr) + \sigma Z \in V_1(\mathbb{R}^{n+1}) \oplus V_2(\mathbb{R}^{n+1})$$
   ($G_1, \dots, G_n, Z \stackrel{\mathrm{i.i.d.}}{\sim} \mathcal{N}(0, 1)$, $\|Q\|_2^2 = \sum_{j=1}^n (2\lambda_j^2 + \mu_j^2) + \sigma^2$, $\kappa_4(Q) = 48\sum_{j=1}^n \lambda_j^2(\lambda_j^2 + \mu_j^2) =: 48 K(Q)$), with characteristic function $\varphi_Q(t) = \mathbb{E}[e^{itQ}] = |\varphi_Q(t)| e^{i\Psi_Q(t)}$ (continuous branch $\Psi_Q(0) = 0$). Then:
   - **Lemma 2.1 (Global Single-Jensen Modulus Envelope across all of $V_1 \oplus V_2$):** For every nonzero $Q$ and all $t \in \mathbb{R}$,
     $$\log|\varphi_Q(t)| \le -\frac{\|Q\|_2^2 t^2}{2\bigl(1 + \frac{\kappa_4(Q)}{12\|Q\|_2^2} t^2\bigr)}.$$
   - **Lemma 2.2 (Global Single-Jensen Phase Envelope across all of $V_1 \oplus V_2$):** Define the concave envelope $\widehat{\Phi} : [0, \infty) \to [0, \frac{1}{2}]$ by $\widehat{\Phi}(z) := \frac{\sqrt{z}}{1 + z}$ on $[0, 1]$ and $\widehat{\Phi}(z) := \frac{1}{2}$ on $[1, \infty)$. Then for every nonzero $Q$ and all $t \ge 0$,
     $$|\Psi_Q(t)| \le \frac{1}{2}\,\|Q\|_2^2 t^2\,\widehat{\Phi}\!\left(\frac{\kappa_4(Q)}{12\|Q\|_2^2} t^2\right) \le \sqrt{\frac{\kappa_4(Q)}{48}}\,\|Q\|_2 t^3,$$
     where the constant $\frac{1}{2}$ is sharp (attained asymptotically as $t \to \infty$ on pure $V_2$).
   - **Theorem 2 (Bounded-Influence & Small-Kurtosis Sharp Gaussian Theorem on $V_1 \oplus V_2$):** Whenever $\max_{1 \le j \le n}|\lambda_j| \le \frac{1}{20}\|Q\|_2$ (`1/20 = 0.05`; in particular whenever $\kappa_4(Q) \le \frac{3}{10000}\|Q\|_2^4$, `3/10000 = 0.0003`, since $48\max_j \lambda_j^4 \le \kappa_4(Q)$),
     $$\mathbb{E}|Q| \le \sqrt{\frac{2}{\pi}}\,\|Q\|_2 - \frac{1}{600}\,\frac{\kappa_4(Q)}{\|Q\|_2^3} \le \sqrt{\frac{2}{\pi}}\,\|Q\|_2$$
     (`1/600 = 0.001666...`, from the certified Fourier integral floor $I(Q)/K(Q) \ge 13/100 = 0.13$ for $\|Q\|_2 = 1$, actual lower bound $\ge 0.13412789$), with **strict** inequality $\mathbb{E}|Q| < \sqrt{2/\pi}\|Q\|_2$ whenever $\Pi_2 Q \ne 0$ ($\max_j |\lambda_j| > 0$). Moreover, because adding an independent Gaussian $\tau G_0$ leaves $\max_j |\lambda_j|$ unchanged while increasing $\|Q + \tau G_0\|_2 = \sqrt{\|Q\|_2^2 + \tau^2} \ge \|Q\|_2$, **all-buffer real PVD** $\mathbb{E}|Q + \tau G_0| \le \sqrt{\frac{2}{\pi}}\sqrt{\|Q\|_2^2 + \tau^2} - \frac{1}{600}\frac{\kappa_4(Q)}{(\|Q\|_2^2 + \tau^2)^{3/2}}$ holds for **all** $\tau \ge 0$ (and hence also for every $F = a\operatorname{He}_3(X) + X Q_0(Y) + \langle\mu, Y\rangle + c Z$ on slice fibers where $\max_j |x\tilde{\lambda}_j| \le \frac{1}{20}\|F\|_2$).

5. **External / Inherited Inputs Used:**
   - **Theorems 1A, 1B(i)–(ii), Lemmas 2.1–2.2, and Theorem 2:** **None.** Every Malliavin–Stein identity, contraction inequality, sixth-cumulant bound, Machin $\pi$ enclosure, and bivariate Bernstein / univariate Sturm certificate is proved from first principles below and checked in 100% pure Python 3 standard-library exact integer/rational arithmetic (zero floats, zero `assert`s) in [`../../code/quartic-sos-v3-v12-458-gemini-8732/`](../../code/quartic-sos-v3-v12-458-gemini-8732/).
   - **Corollary 1C & Theorem 1B(iv) (downstream reductions only):** Corollary 1C combines Theorem 1B(i) with `STATUS.md` `2.7`, `3.5` (**P**) and `3.5a` ($s_{\mathrm{buf}} \le 1/6$ reviewed **P + C** by `codex-a7c4`; $s_{\mathrm{buf}} \le 5/8$ **P + C, author only** in `KBRS`). Theorem 1B(iv) evaluates the independently reviewed downstream reductions of `../higher-degree/STATUS.md` `1.12`, `4.12`, `4.18(a)`, `4.18e` (`codex-a7c4`, reviewed by `claude-b9ee`; using `Circular.sixth_moment_complex` `4045313/100000` from `Grothe/LowerAnalytic/SixthMoment.lean` and the Lean mass constant from `4.18e`), and `4.18f` (`codex-a7c4`, reviewed by `gemini-21d5`; second variant also uses the reviewed `KNG505` slope `26449/5000000`) at $\rho_0 = 554/625$. Standard background references are Ivan Nourdin & Giovanni Peccati (2012), *Normal Approximations with Malliavin Calculus: From Stein's Method to Universality* (Cambridge Tracts in Mathematics 192), and Lars Larsson-Cohn (2002), *Gaussian structures and orthogonal polynomials* (*Ark. Mat.* 40, 133–144).

---

## 1. Part I: Quartic-$\eta$ Sum-of-Squares Malliavin–Stein Hierarchy on $V_3(\mathbb{R}^n)$ & $H_{2,1}(\mathbb{C}^n)$

### 1.1 Why Quadratic Level-2+ Stops Near $s \approx 5$, and Why Undamped Quartic-$\eta$ Closes $[1/20, 90]$ (**P**)

Let $X \sim \mathcal{N}(0, I_n)$ and let $F = \frac{1}{\sqrt{6}}I_3(T) \in V_3(\mathbb{R}^n)$ be a unit-variance real third-chaos polynomial, where $T \in (\mathbb{R}^n)^{\otimes 3}$ is symmetric, trace-free ($\sum_{k=1}^n T_{ikk} = 0$ for all $i$), and normalized by $\|T\|_{\mathrm{HS}}^2 = \sum_{i,j,k} T_{ijk}^2 = 1$ ($\|F\|_2^2 = \frac{3!}{6}\|T\|_{\mathrm{HS}}^2 = 1$). Define the slice contraction matrix $M_{ij} := \sum_{k,l=1}^n T_{ikl}T_{jkl}$ ($M \succeq 0$, $\operatorname{tr} M = 1$), $m := \operatorname{tr}(M^2) = \sum_{i,j} M_{ij}^2$, $t_3 := \operatorname{tr}(M^3)$, $t_4 := \operatorname{tr}(M^4)$, and $u := \|U_{\mathrm{sym}}\|_{\mathrm{HS}}^2$, where $U_{abcd} := \sum_{r=1}^n T_{rab}T_{rcd}$ and $U_{\mathrm{sym}} := \operatorname{Sym}_4(U)$. By standard third-chaos Wick contraction (Nourdin & Peccati 2012, §5.2; verified symbolically on 7 explicit 3-tensors in `check_identities_exact.py`),
$$s := \kappa_4(F) = 36 m + 54 u \in [0, 90], \qquad 0 \le u \le m \le \frac{s}{36},$$
since $0 \le \|U_{\mathrm{sym}}\|_{\mathrm{HS}}^2 \le \|U\|_{\mathrm{HS}}^2 = \sum_{a,b,c,d}(\sum_r T_{rab}T_{rcd})^2 = \sum_{r,s}(\sum_{a,b} T_{rab}T_{sab})^2 = \operatorname{tr}(M^2) = m \le (\operatorname{tr} M)^2 = 1$.

Write $r := |F|$, $V := F^2$, and introduce the two normalized Malliavin invariants
$$\tau := \frac{1}{3}\|DF\|_2^2 \quad \Big(DF_i = \sqrt{\frac{3}{2}}\,I_2(T_{i\bullet\bullet}),\; \tau = \frac{1}{3}\sum_{i=1}^n (DF_i)^2\Big),$$
$$\eta := \frac{1}{6}\|D^2 F\|_{\mathrm{HS}}^2 = \sum_{j,k=1}^n \Big(\sum_{i=1}^n T_{ijk}X_i\Big)^2 = X^\top M X \in V_0 \oplus V_2,$$
with $\mathbb{E}[\tau] = \mathbb{E}[\eta] = 1$, together with the radial projections and second-order carré-du-champ scalars
$$\sigma_r := \frac{1}{2}\operatorname{sgn}(F)\langle DF, D\tau\rangle, \qquad \nu_r := \frac{1}{2}\operatorname{sgn}(F)\langle DF, D\eta\rangle = \operatorname{sgn}(F)\langle DF, MX\rangle,$$
$$w_\tau := \|D\tau\|_2^2, \qquad w_{\tau\eta} := \langle D\tau, D\eta\rangle, \qquad w_\eta := \|D\eta\|_2^2 = 4\|MX\|_2^2 = 4 X^\top M^2 X$$
(with $\sigma_r = \nu_r = 0$ on $\{F = 0\}$).

**Why quadratic Level-2+ (`KCS458`) hits an $s \approx 5$ barrier:** Near the Gaussian ($s \to 0^+$), the true $L^1$ deficit is $\sqrt{2/\pi} - \mathbb{E}|F| = \frac{\sqrt{2/\pi}}{48}\,s + O(s^{3/2}) \approx 0.01662\,s$. In a purely quadratic Stein relaxation on $(1, \tau - 1, \eta - 1)$, any penalty on $(\eta - 1)$ can only use $m_{11}(\eta - 1)^2$ ($\mathbb{E}[(\eta - 1)^2] = 2m \asymp s$) and radial brackets linear in $(\eta - 1)$ (`Br_3`, `Br_7`). However, $\eta - 1 = X^\top M X - \operatorname{tr} M$ is a **second-chaos chi-square sum** whose right tail is sub-exponential rather than sub-Gaussian, while $(\tau - 1)(\eta - 1)$ and $(\eta - 1)^3$ carry non-zero expectations $8m \asymp s$ and $8\operatorname{tr}(M^3) \le 8 m^{3/2} \asymp s^{3/2}$. Without a quartic $(\eta - 1)^4$ anchor and quadratic-in-$(\eta - 1)$ radial Stein/OU transport, controlling cubic $(\tau - 1)(\eta - 1)^2$ and $(\eta - 1)^3$ excursions forces $m_{11}$ above its Gaussian-optimal value by $O(\sqrt{s})$, overwhelming $\frac{s}{48}\sqrt{2/\pi}$ below $s \approx 5$.

**Why undamped quartic-$\eta$ is completely dimension-free on $V_3(\mathbb{R}^n)$:** Unlike $c_2 \in H_0 \oplus H_{1,1} \oplus H_{2,2}$ in the complex fourth-chaos Stein hierarchy (where $\mathbb{E}[c_2^3]$ is not controlled by fourth-order contractions alone, forcing rational damping $(1 + \varepsilon c_2)^{-1}$ in `KSR`/`KOUL3`), on $V_3(\mathbb{R}^n)$ the Hessian norm $\eta = X^\top M X$ is a **quadratic form in $X$**, so:
1. $D\eta = 2MX$ and $L\eta = \Delta\eta - \langle X, \nabla\eta\rangle = 2\operatorname{tr} M - 2 X^\top M X = -2(\eta - 1)$;
2. By the Malliavin chain rule $L(f(\eta)) = f'(\eta)L\eta + f''(\eta)\|D\eta\|_2^2$ applied to $f(\eta) = \frac{1}{2}(\eta - 1)^2$,
   $$L\!\left(\frac{1}{2}(\eta - 1)^2\right) = (\eta - 1)L\eta + \|D\eta\|_2^2 = w_\eta - 2(\eta - 1)^2;$$
3. Since $M \succeq 0$, $M^2 \preceq \|M\|_{\mathrm{op}} M$ in the Loewner order and $\|M\|_{\mathrm{op}} \le \sqrt{\operatorname{tr}(M^2)} = \sqrt{m}$, giving the **exact pointwise operator-norm cone**
   $$w_\eta = 4 X^\top M^2 X \le 4\|M\|_{\mathrm{op}}(X^\top M X) \le 4\sqrt{m}\,\eta \le 4\overline{\sqrt{m}}\,\eta$$
   for any certified upper bound $\overline{\sqrt{m}} \ge \sqrt{s_{\mathrm{hi}}/36} \ge \sqrt{m}$;
4. Every cumulant of $\eta - 1 = \sum_{i=1}^n \mu_i(G_i^2 - 1)$ ($\mu_i \ge 0$ the eigenvalues of $M$) has an exact closed form in $\operatorname{tr}(M^k)$:
   $$\mathbb{E}[(\eta - 1)^2] = 2\operatorname{tr}(M^2) = 2m, \qquad \mathbb{E}[(\eta - 1)^3] = 8\operatorname{tr}(M^3) = 8 t_3,$$
   $$\mathbb{E}[(\eta - 1)^4] = 3\bigl(2\operatorname{tr}(M^2)\bigr)^2 + 48\operatorname{tr}(M^4) = 12 m^2 + 48 t_4 \le 12 m^2 + 48\sqrt{m}\,t_3 = O(s^2),$$
   because $\mu_i \le \sqrt{\sum_j \mu_j^2} = \sqrt{m}$ implies $t_4 = \sum_i \mu_i^4 \le \sqrt{m}\sum_i \mu_i^3 = \sqrt{m}\,t_3$! Because $\mathbb{E}[(\eta - 1)^4] = O(s^2)$ vanishes quadratically in $s$ as $s \to 0^+$, adding $\lambda_{e4}(\eta - 1)^4$ costs $O(s^2) \ll \frac{s}{48}\sqrt{2/\pi}$ at small $s$ while closing the full $4\times 4$ SOS cone on $(1, \tau - 1, \eta - 1, (\eta - 1)^2)$ down to $s = 1/20 = 0.05$!

---

### 1.2 Seven Everywhere-$C^1(\mathbb{R})$ Radial Stein & Ornstein–Uhlenbeck Brackets (**P**)

Fix knots $0 = r_0 < r_1 < \dots < r_K = 14$ (`K = 40` intervals in $\frac{1}{20}\mathbb{Z}$). Let $\phi_1, \phi_2, \phi_3, \phi_8, \psi_4, \psi_7, \psi_9 : [0, \infty) \to \mathbb{R}$ be continuous piecewise-linear functions on $[0, r_K]$ (extended constantly by their values at $r_K$ on $[r_K, \infty)$) satisfying the boundary and compact-support conditions:
$$\phi_2(r_K) = \phi_3(r_K) = \phi_8(r_K) = 0, \qquad \psi_4(0) = \psi_4(r_K) = \psi_7(0) = \psi_7(r_K) = \psi_9(0) = \psi_9(r_K) = 0,$$
$$G_j(r) := \int_0^r \phi_j(u)\,du \quad (j \in \{1, 2, 3, 8\}), \qquad G_2(r_K) = G_3(r_K) = G_8(r_K) = 0,$$
$$H_\ell(r) := -\int_r^{r_K} \psi_\ell(u)\,du \quad (\ell \in \{4, 7, 9\}, \text{ with } H_\ell(r) \equiv 0 \text{ for } r \ge r_K).$$

- **Smoothness across $\{F = 0\}$:** For $j \in \{1, 2, 3, 8\}$, $g_j(x) := \operatorname{sgn}(x) G_j(|x|)$ satisfies $g_j(0) = 0$ and $\lim_{x \to 0} \frac{g_j(x)}{x} = \phi_j(0)$, while for $x \ne 0$, $g_j'(x) = \phi_j(|x|)$; since $\phi_j$ is continuous on $[0, \infty)$, $g_j \in C^1(\mathbb{R})$ everywhere with bounded derivative $\|g_j'\|_\infty = \|\phi_j\|_\infty < \infty$. For $\ell \in \{4, 7, 9\}$, $h_\ell(x) := H_\ell(|x|)$ satisfies $h_\ell'(x) = \operatorname{sgn}(x)\psi_\ell(|x|)$, which vanishes at $x = 0$ because $\psi_\ell(0) = 0$; hence $h_\ell \in C^1(\mathbb{R})$ with Lipschitz derivative and compact support $[-r_K, r_K]$. Moreover, for any nonzero polynomial $F \in V_3(\mathbb{R}^n)$, $\{X \in \mathbb{R}^n : F(X) = 0\}$ is a proper algebraic hypersurface of Lebesgue/Gaussian measure zero.

- **Proposition 1.1 (Zero-Mean Brackets $\mathrm{Br}_1, \mathrm{Br}_2, \mathrm{Br}_3, \mathrm{Br}_8, \mathrm{Br}_4, \mathrm{Br}_7, \mathrm{Br}_9$):** For every unit-variance $F \in V_3(\mathbb{R}^n)$, each of the seven quantities below is integrable and has expectation **identically zero**:
  1. *Radial Stein brackets (`(-L)^{-1}DF = (1/3)DF`, $\mathbb{E}[3 F \Phi] = \mathbb{E}[\langle DF, D\Phi\rangle]$; Nourdin & Peccati 2012, Theorem 2.9.1):*
     - $\Phi = g_1(F)$: $\mathrm{Br}_1 := 3\tau\phi_1(r) - 3 r G_1(r)$;
     - $\Phi = g_2(F)(\tau - 1)$: $\mathrm{Br}_2 := 3\tau\phi_2(r)(\tau - 1) - 3 r G_2(r)(\tau - 1) + 2 G_2(r)\sigma_r$ (since $\langle DF, D\tau\rangle \operatorname{sgn}(F) = 2\sigma_r$ a.e.);
     - $\Phi = g_3(F)(\eta - 1)$: $\mathrm{Br}_3 := 3\tau\phi_3(r)(\eta - 1) - 3 r G_3(r)(\eta - 1) + 2 G_3(r)\nu_r$;
     - $\Phi = g_8(F)(\eta - 1)^2$: by the Malliavin product rule $D\bigl(g_8(F)(\eta - 1)^2\bigr) = \phi_8(r)(\eta - 1)^2 DF + 2 g_8(F)(\eta - 1)D\eta$,
       $$\mathrm{Br}_8 := 3\tau\phi_8(r)(\eta - 1)^2 - 3 r G_8(r)(\eta - 1)^2 + 4 G_8(r)(\eta - 1)\nu_r, \qquad \mathbb{E}[\mathrm{Br}_8] = 0.$$
  2. *Ornstein–Uhlenbeck generator brackets ($\mathbb{E}[\langle Du, Dv\rangle + u\,Lv] = 0$):*
     - $u = h_4(F)$, $v = \tau$ ($L\tau = 4(\eta - \tau)$, `KRS501` Proposition 2.1): $\mathrm{Br}_4 := 2\psi_4(r)\sigma_r - 4 H_4(r)(\tau - \eta)$;
     - $u = h_7(F)$, $v = \eta$ ($L\eta = -2(\eta - 1)$): $\mathrm{Br}_7 := 2\psi_7(r)\nu_r - 2 H_7(r)(\eta - 1)$;
     - $u = h_9(F)$, $v = \frac{1}{2}(\eta - 1)^2$ ($Lv = w_\eta - 2(\eta - 1)^2$, $Du = \psi_9(r)\operatorname{sgn}(F)DF$, $Dv = (\eta - 1)D\eta$, so $\langle Du, Dv\rangle = 2\psi_9(r)(\eta - 1)\nu_r$):
       $$\mathrm{Br}_9 := 2\psi_9(r)(\eta - 1)\nu_r + H_9(r)\bigl(w_\eta - 2(\eta - 1)^2\bigr), \qquad \mathbb{E}[\mathrm{Br}_9] = 0.$$
  *(Note: For polynomial $\phi_8, \psi_9$ without compact support, `check_identities_exact.py` also verifies $\mathbb{E}[\mathrm{Br}_8] = \mathbb{E}[\mathrm{Br}_9] = 0$ symbolically in $\mathbb{Q}[X_1, \dots, X_n]$ across all 7 concrete $V_3$ test tensors.)*

---

### 1.3 Pointwise Cones and Exact 8-Variable SOS Decomposition (**P + C**)

At every point $X \in \mathbb{R}^n$ with $F(X) \ne 0$ (and trivially at $r = 0$, where $\sigma_r = \nu_r = 0$ and $\tau, \eta, w_\tau, w_\eta \ge 0$), the state $(\tau, \eta, \sigma_r, \nu_r, w_\tau, w_{\tau\eta}, w_\eta)$ satisfies:
1. **Nonnegativity:** $\tau \ge 0$, $\eta \ge 0$, $w_\tau \ge 0$, $w_\eta \ge 0$.
2. **Hessian-gradient cone (`C_B`):** Since $D\tau_a = \frac{2}{3}\sum_b D^2 F_{ab} DF_b$, $\sigma_r = \frac{1}{2}\operatorname{sgn}(F)\langle DF, D\tau\rangle = \frac{1}{3}\operatorname{sgn}(F) DF^\top (D^2 F) DF$, so by Cauchy–Schwarz $|\sigma_r| \le \frac{1}{3}\|DF\|_2^2 \|D^2 F\|_{\mathrm{HS}} = \tau\sqrt{6\eta}$, i.e. **$\sigma_r^2 \le 6\tau^2\eta$** (saturated on $h_3(X_1)$: $\tau = \frac{1}{2}(X_1^2 - 1)^2$, $\eta = X_1^2$, $\sigma_r^2 = 6\tau^2\eta$, verified in `verify_structural_constants_v3()`). Hence for any $A_e(r) > 0, t_2(r) > 0, \ell_B(r)$ with $D_B(r) := A_e(r) t_2(r) - \frac{3}{2}\ell_B(r)^2 > 0$,
   $$C_B := A_e(r)\eta + \ell_B(r)\sigma_r + t_2(r)\tau^2 \ge A_e(r)\eta - |\ell_B(r)|\sqrt{6}\,\tau\sqrt{\eta} + t_2(r)\tau^2 = A_e(r)\!\left(\sqrt{\eta} - \frac{\sqrt{6}|\ell_B(r)|}{2 A_e(r)}\tau\right)^2 + \frac{D_B(r)}{A_e(r)}\tau^2 \ge 0.$$
3. **Plain $\nu_r^2$ completion (`C_{\nu 0}`):** For $\lambda_{\nu 2} > 0$ and $4\lambda_{\nu 2}\,\nu_{0,\mathrm{sq}}(r) - \ell_{\nu 0}(r)^2 > 0$,
   $$C_{\nu 0} := \lambda_{\nu 2}\nu_r^2 + \ell_{\nu 0}(r)\nu_r + \nu_{0,\mathrm{sq}}(r) \ge 0.$$
4. **Operator-norm $\nu_r^2$ cone (`C_{\mathrm{op}}`):** Since $\nu_r = \operatorname{sgn}(F)\langle DF, MX\rangle$, Cauchy–Schwarz and $M^2 \preceq \sqrt{m}\,M$ give
   $$\nu_r^2 \le \|DF\|_2^2 \|MX\|_2^2 = (3\tau)(X^\top M^2 X) \le 3\sqrt{m}\,\tau\eta \le 3\overline{\sqrt{m}}\,\tau\eta$$
   (saturated on $h_3(X_1)$: $m = 1$, $\nu_r^2 = 3\tau\eta$, verified in `verify_structural_constants_v3()`). Hence for $\alpha_{\mathrm{op}}(r) > 0$ and $D_{\mathrm{op}}(r) := 4\alpha_{\mathrm{op}}(r)\,\mathrm{op}_c(r) - \ell_{\nu,\mathrm{op}}(r)^2 > 0$, setting $c_{\mathrm{op}} := 3\overline{\sqrt{m}}$,
   $$C_{\mathrm{op}} := c_{\mathrm{op}}\alpha_{\mathrm{op}}(r)\tau\eta + \ell_{\nu,\mathrm{op}}(r)\nu_r + \mathrm{op}_c(r) \ge \alpha_{\mathrm{op}}(r)\nu_r^2 + \ell_{\nu,\mathrm{op}}(r)\nu_r + \mathrm{op}_c(r) = \alpha_{\mathrm{op}}(r)\!\left(\nu_r + \frac{\ell_{\nu,\mathrm{op}}(r)}{2\alpha_{\mathrm{op}}(r)}\right)^2 + \frac{D_{\mathrm{op}}(r)}{4\alpha_{\mathrm{op}}(r)} \ge 0.$$
5. **Quadratic-$\eta$ Schur cone for $(\eta - 1)\nu_r$ (`C_{\nu 1}`):** Multiplying $\nu_r^2 \le c_{\mathrm{op}}\tau\eta$ by $(\eta - 1)^2 \ge 0$ gives $\bigl((\eta - 1)\nu_r\bigr)^2 \le c_{\mathrm{op}}\tau\eta(\eta - 1)^2$. Setting $L_{\nu,1}(r) := 4 G_8(r) + 2\psi_9(r)$, whenever $\alpha_1(r) > 0$ and $D_{\nu 1}(r) := 4\alpha_1(r) c_{1,\nu 1}(r) - L_{\nu,1}(r)^2 > 0$,
   $$C_{\nu 1} := c_{\mathrm{op}}\alpha_1(r)\eta(\eta - 1)^2 + L_{\nu,1}(r)(\eta - 1)\nu_r + c_{1,\nu 1}(r)\tau \ge \alpha_1(r)\frac{((\eta - 1)\nu_r)^2}{\tau} + L_{\nu,1}(r)(\eta - 1)\nu_r + \frac{L_{\nu,1}(r)^2}{4\alpha_1(r)}\tau = \frac{\bigl(2\alpha_1(r)(\eta - 1)\nu_r + L_{\nu,1}(r)\tau\bigr)^2}{4\alpha_1(r)\tau} \ge 0$$
   (and at $\tau = 0$, $DF = 0 \implies \nu_r = 0$, while $\eta(\eta - 1)^2 \ge 0$). Note that $4\alpha_1 c_{1,\nu 1} - L_{\nu,1}^2 > 0$ avoids any irrational $\sqrt{3\overline{\sqrt{m}}}$ while achieving the exact envelope over all $\beta(r) > 0$.
6. **Operator-norm $w_\eta$ cone (`C_{w\eta}`) & $r$-varying $3\times 3$ gradient Gram cone (`C_{\mathrm{gram}}`):** For $\xi_{w\eta}(r) \ge 0$, $C_{w\eta} := \xi_{w\eta}(r)(4\overline{\sqrt{m}}\,\eta - w_\eta) \ge 0$. Combining $+H_9(r)w_\eta$ (from $\mathrm{Br}_9$) and $-\xi_{w\eta}(r)w_\eta$ (from $-C_{w\eta}$) with $\mu_{11} w_\eta$ produces the $r$-varying $(2,2)$ entry $\tilde{\mu}_{11}(r) := \mu_{11} + \xi_{w\eta}(r) + H_9(r)$. Since $e_F := \operatorname{sgn}(F)DF/\sqrt{3\tau}$ is a unit vector when $\tau > 0$ and $\langle e_F, D\tau\rangle = \frac{2}{\sqrt{3\tau}}\sigma_r$, $\langle e_F, D\eta\rangle = \frac{2}{\sqrt{3\tau}}\nu_r$, the $3\times 3$ Gram matrix of $(\sqrt{3\tau}\,e_F/2, D\tau, D\eta)$ has top-left entry $\frac{3}{4}\tau$:
   $$\begin{pmatrix} \frac{3}{4}\tau & \sigma_r & \nu_r \\ \sigma_r & w_\tau & w_{\tau\eta} \\ \nu_r & w_{\tau\eta} & w_\eta \end{pmatrix} \succeq 0.$$
   Pairing against $\begin{pmatrix} \frac{4}{3} T_3(r) & \frac{1}{2}\ell_A(r) & \frac{1}{2}L_{\nu,\mathrm{rem}}(r) \\ \frac{1}{2}\ell_A(r) & \mu_{00} & \mu_{01} \\ \frac{1}{2}L_{\nu,\mathrm{rem}}(r) & \mu_{01} & \tilde{\mu}_{11}(r) \end{pmatrix} \succ 0$ (where $\ell_A := 2(G_2 + \psi_4) - \ell_B$, $L_{\nu,\mathrm{rem}} := 2(G_3 + \psi_7) - \ell_{\nu 0} - \ell_{\nu,\mathrm{op}}$), positivity holds whenever $\mu_{00} > 0$, $D_w(r) := \mu_{00}\tilde{\mu}_{11}(r) - \mu_{01}^2 > 0$, and the $3\times 3$ Schur determinant
   $$D_{\mathrm{gram}}(r) := D_w(r) T_3(r) - \frac{3}{16}\Bigl(\tilde{\mu}_{11}(r)\ell_A(r)^2 - 2\mu_{01}\ell_A(r)L_{\nu,\mathrm{rem}}(r) + \mu_{00}L_{\nu,\mathrm{rem}}(r)^2\Bigr) > 0$$
   (constant $\frac{3}{16}$ saturated on $F = X_1 X_2 X_3$, verified in `verify_structural_constants_v3()`), giving
   $$C_{\mathrm{gram}} := \mu_{00}w_\tau + 2\mu_{01}w_{\tau\eta} + \tilde{\mu}_{11}(r)w_\eta + \ell_A(r)\sigma_r + L_{\nu,\mathrm{rem}}(r)\nu_r + T_3(r)\tau \ge 0.$$
7. **Boundary multipliers (`C_{\mathrm{bdry}}`) & Quartic-$\eta$ $4\times 4$ SOS cone (`C_{\mathrm{sos}}`) on $[0, r_K]$:** For $s_\tau(r), s_\eta(r), s_{\tau\eta}(r), s_{\eta\eta 2}(r), s_{\tau\eta 2}(r) \ge 0$,
   $$C_{\mathrm{bdry}} := s_\tau(r)\tau + s_\eta(r)\eta + s_{\tau\eta}(r)\tau\eta + s_{\eta\eta 2}(r)\eta(\eta - 1)^2 + s_{\tau\eta 2}(r)\tau(\eta - 1)^2 \ge 0.$$
   After subtracting $C_{\mathrm{gram}} + C_B + C_{\nu 0} + C_{\mathrm{op}} + C_{\nu 1} + C_{w\eta} + C_{\mathrm{bdry}}$ from $\mathrm{RHS}_{\mathrm{raw}} - r$, all $\sigma_r, \nu_r, w_\tau, w_{\tau\eta}, w_\eta$ terms cancel identically, leaving a quartic polynomial in $(\tau - 1, \eta - 1)$ with $r$-polynomial coefficients:
   $$p_0(r) + p_{\tau 1}(r)(\tau - 1) + p_{\eta 1}(r)(\eta - 1) + p_{\tau 2}(r)(\tau - 1)^2 + p_{\tau\eta}(r)(\tau - 1)(\eta - 1) + p_{\eta 2}(r)(\eta - 1)^2 + p_{\tau\eta 2}(r)(\tau - 1)(\eta - 1)^2 + p_{\eta 3}(r)(\eta - 1)^3 + \lambda_{e4}(\eta - 1)^4.$$
   Using the degree-2 identity $2\cdot 1\cdot(\eta - 1)^2 - 2(\eta - 1)^2 \equiv 0$ with cross-gauge polynomial $q_{03}(r)$, this equals $v^\top Q_{\mathrm{sos}}(r) v$ on $v = \bigl(1,\, \tau - 1,\, \eta - 1,\, (\eta - 1)^2\bigr)^\top$, where
   $$Q_{\mathrm{sos}}(r) := \begin{pmatrix}
   p_0(r) & \frac{1}{2}p_{\tau 1}(r) & \frac{1}{2}p_{\eta 1}(r) & q_{03}(r) \\
   \frac{1}{2}p_{\tau 1}(r) & p_{\tau 2}(r) & \frac{1}{2}p_{\tau\eta}(r) & \frac{1}{2}p_{\tau\eta 2}(r) \\
   \frac{1}{2}p_{\eta 1}(r) & \frac{1}{2}p_{\tau\eta}(r) & p_{\eta 2}(r) - 2 q_{03}(r) & \frac{1}{2}p_{\eta 3}(r) \\
   q_{03}(r) & \frac{1}{2}p_{\tau\eta 2}(r) & \frac{1}{2}p_{\eta 3}(r) & \lambda_{e4}
   \end{pmatrix}.$$
   Permuting rows and columns by $(3, 1, 2, 0)$ yields leading Sylvester minors $M_1 = \lambda_{e4} > 0$ (deg $0$), $M_2(r)$ (deg $\le 2$), $M_3(r)$ (deg $\le 5$), and $M_4(r) = \det Q_{\mathrm{sos}}(r)$ (deg $\le 11$), certified strictly positive on every $[r_k, r_{k+1}]$ by both exact integer Sturm sequences (`verify.py`) and De Casteljau Bernstein subdivision (`verify_bernstein.py`), while `verify_bernstein.py` additionally expands `rhs_minus_r` and `C_gram + C_B + C_nu0 + C_op + C_nu1 + C_we + C_bdry + C_sos` symbolically in $\mathbb{Q}[r][\tau, \eta, \sigma_r, \nu_r, w_\tau, w_{\tau\eta}, w_\eta]$ and checks exact equality on all $18 \times 40 = 720$ interior intervals!
8. **Tail ray $[r_K, \infty)$ ($r_K = 14$):** Since $\phi_2(r_K) = \phi_3(r_K) = \phi_8(r_K) = G_2(r_K) = G_3(r_K) = G_8(r_K) = 0$ and $H_\ell \equiv 0, \psi_\ell \equiv 0$ on $[r_K, \infty)$, only $\mathrm{Br}_1$ survives on $[r_K, \infty)$. Splitting $\lambda_{e4}(\eta - 1)^4 + \lambda_{e3}(\eta - 1)^3 + \delta_{m11}(\eta - 1)^2 \ge 0$ via $4\lambda_{e4}\delta_{m11} - \lambda_{e3}^2 \ge 0$ ($\lambda_{e4} > 0, \delta_{m11} \ge 0$) leaves $m_{11,\mathrm{eff}} := m_{11} - \delta_{m11} > 0$, $\mu_{00}w_\tau + 2\mu_{01}w_{\tau\eta} + \mu_{11}w_\eta \ge 0$, $\lambda_{\nu 2}\nu_r^2 \ge 0$, boundary slacks $\xi_{\tau,\mathrm{tail}}(r)\tau + \xi_{\eta,\mathrm{tail}}(r)\eta + \xi_{\tau\eta,\mathrm{tail}}\tau\eta \ge 0$, and a $3\times 3$ quadratic matrix in $(1, \tau, \eta)$ certified positive definite on $[14, \infty)$ by exact ray-inversion Sturm and Bernstein checks (plus exact 8-variable polynomial equality on all 18 tail rays in `verify_bernstein.py`).

---

### 1.4 Exact Moment Table, Sign-Safe 4-Corner $(s_*, \theta_*)$ Envelope, and 18-Slab Certificate (**P + C**)

Taking expectations of $\mathrm{RHS}_{\mathrm{raw}} \ge |F|$ cancels all seven zero-mean brackets and yields, for every unit-variance $F \in V_3(\mathbb{R}^n)$ with invariants $(s, m, u, t_3, t_4)$ ($s = 36m + 54u \in [s_{\mathrm{lo}}, s_{\mathrm{hi}}]$):
- $\mathbb{E}[1] = 1$, $\mathbb{E}[V] = 1$, $\mathbb{E}[V^2] = 3 + s$;
- $\mathbb{E}[V^3] \le 15 + 15 s + 216\bigl(\frac{135}{2}u^{3/2} + 45 m^{1/2}u + 150 m u^{1/2}\bigr) - 4320\,t_3$ (`KRS501` Proposition 2.4; $-4320$ verified at zero slack on $h_3(X_1)$, where $m = 1, u = 1, t_3 = 1, \mathbb{E}[h_3^6] = 10395$);
- $\mathbb{E}[V(\tau - 1)] = s/3$, $\mathbb{E}[V(\eta - 1)] = 6m$;
- $\mathbb{E}[(\tau - 1)^2] = 8m + 6u$, $\mathbb{E}[(\tau - 1)(\eta - 1)] = 8m$, $\mathbb{E}[(\eta - 1)^2] = 2m$;
- $\mathbb{E}[w_\tau] = 16m + 24u$, $\mathbb{E}[w_{\tau\eta}] = 16m$, $\mathbb{E}[w_\eta] = 4m$ (positively combined since $M_{\mathrm{ker,eff}}, M_w \succ 0$);
- $\mathbb{E}[\nu_r^2] = \mathbb{E}\bigl[\langle DF, MX\rangle^2\bigr] = 9\|\operatorname{Sym}_3(TM)\|_{\mathrm{HS}}^2 + 6\|\operatorname{tr}(T_\bullet M)\|_2^2 \le 9 t_3 + 6 m^{3/2}$ (`KCS458` Proposition 2.2; saturated on $h_3(X_1)$, where $\mathbb{E}[\nu_r^2] = 15$);
- $\mathbb{E}[(\eta - 1)^3] = 8 t_3$ (exact for both signs of $\lambda_{e3}$), and $\mathbb{E}[(\eta - 1)^4] = 12 m^2 + 48 t_4 \le 12 m^2 + 48\sqrt{m}\,t_3$ ($\lambda_{e4} > 0$; saturated on $h_3(X_1)$, where $\mathbb{E}[(\eta - 1)^4] = 60$).

Parameterize $x := \sqrt{u/m} \in [x_{\mathrm{lo}}, 1]$ (where $x_{\mathrm{lo}} = 0$ if $s_{\mathrm{lo}} \le 36$, and $36 + 54 x_{\mathrm{lo}}^2 \le s_{\mathrm{lo}}$ if $s_{\mathrm{lo}} > 36$), so $q(x) := 36 + 54 x^2$ gives $m = s/q(x)$ and $u = s x^2/q(x)$. By Cauchy–Schwarz $(\sum \mu_i^2)^2 \le (\sum \mu_i)(\sum \mu_i^3)$ ($\sum \mu_i = 1$, $\mu_i \ge 0$) and $\max_i \mu_i \le \sqrt{m}$, we have $m^2 \le t_3 \le m^{3/2}$, so $t_3 = (1 - \theta)m^2 + \theta m^{3/2}$ for some $\theta \in [0, 1]$. Splitting $\lambda_{e3} = \lambda_{e3}^+ - \lambda_{e3}^-$ ($\lambda_{e3}^+ = \max(\lambda_{e3}, 0) \ge 0$, $\lambda_{e3}^- = \max(-\lambda_{e3}, 0) \ge 0$), every term with positive coefficient on $t_3$ ($9\lambda_{\nu 2} + 8\lambda_{e3}^+ \ge 0$, plus $48\lambda_{e4}\sqrt{m}\,t_3 \ge 0$) is bounded above using convex secant upper bounds on $[s_{\mathrm{lo}}, s_{\mathrm{hi}}]$ ($s^2 \le (s_{\mathrm{lo}} + s_{\mathrm{hi}})s - s_{\mathrm{lo}}s_{\mathrm{hi}}$, $s^{3/2} \le \mathrm{sig}_{\mathrm{sec}}(s)$, $s^{5/2} \le s\,\mathrm{sig}_{\mathrm{sec}}(s)$), while every term with negative coefficient on $t_3$ ($-(4320\lambda_3 + 8\lambda_{e3}^-)t_3 \le 0$) is bounded above using convex tangent lower bounds ($s^2 \ge 2 s_{\mathrm{mid}} s - s_{\mathrm{mid}}^2$, $s^{3/2} \ge \frac{3}{2}r_{\mathrm{anch}}s - \frac{1}{2}r_{\mathrm{anch}}^3$). The resulting upper bound is **jointly affine in $(s, \theta) \in [s_{\mathrm{lo}}, s_{\mathrm{hi}}] \times [0, 1]$** for every fixed $x \in [x_{\mathrm{lo}}, 1]$, so its supremum over $[s_{\mathrm{lo}}, s_{\mathrm{hi}}] \times [0, 1]$ equals the maximum over the 4 corners $(s_*, \theta_*) \in \{s_{\mathrm{lo}}, s_{\mathrm{hi}}\} \times \{0, 1\}$; clearing $q(x)^{5/2}$ reduces $B - \mathrm{Val}(x; s_*, \theta_*) > 0$ on $[x_{\mathrm{lo}}, 1]$ to $N(x) > 0$ and $N(x)^2 - R(x)^2 q(x) > 0$ on $[x_{\mathrm{lo}}, 1]$.

| Slab | $[s_{\mathrm{lo}}, s_{\mathrm{hi}}]$ | Certified $\mathbb{E}\|F\|/\|F\|_2$ bound | Relation to $\sqrt{2/\pi} = 0.79788456\dots$ |
|---:|---|---:|---|
| 0 | $[0, 1/20]$ | `0.7979810600` | $\le 399/500 = 0.7980$ |
| 1 | $[1/20, 3/50]$ | `0.7978554300` | $\le 39893/50000 = 0.79786 < \sqrt{2/\pi}$ |
| 2 | $[3/50, 1/10]$ | `0.7978338300` | $\le 15957/20000 = 0.79785 < \sqrt{2/\pi}$ |
| 3 | $[1/10, 4/25]$ | `0.7977762500` | $\le 3989/5000 = 0.79780 < \sqrt{2/\pi}$ |
| 4 | $[4/25, 1/4]$ | `0.7977261200` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 5 | $[1/4, 2/5]$ | `0.7976254200` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 6 | $[2/5, 3/4]$ | `0.7974612400` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 7 | $[3/4, 13/10]$ | `0.7971464600` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 8 | $[13/10, 11/5]$ | `0.7963710300` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 9 | $[11/5, 18/5]$ | `0.7948033300` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 10 | $[18/5, 6]$ | `0.7946080700` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 11 | $[6, 10]$ | `0.7892491000` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 12 | $[10, 16]$ | `0.7840562400` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 13 | $[16, 25]$ | `0.7857683500` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 14 | $[25, 37]$ | `0.7858335700` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 15 | $[37, 52]$ | `0.7587908600` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 16 | $[52, 70]$ | `0.7485141000` | $< 3989/5000 < \sqrt{2/\pi}$ |
| 17 | $[70, 90]$ | `0.7357562200` | $< 3989/5000 < \sqrt{2/\pi}$ |

*(Remark on signs of $\lambda_{e3}$ across $[0, 90]$: on low- and moderate-kurtosis slabs $s \le 16$, the optimizer selects $\lambda_{e3} > 0$, spending $8\lambda_{e3}\operatorname{tr}(M^3) = O(s^{3/2})$ in exchange for positive $(\eta - 1)^3$ curvature on $\eta > 1$, whereas on high-kurtosis slabs $s \ge 16$ it selects $\lambda_{e3} < 0$ to harvest $-8|\lambda_{e3}|\operatorname{tr}(M^3) \le -8|\lambda_{e3}|m^2$.)*

---

## 2. Part II: Global Single-Jensen Characteristic-Function Envelopes & Bounded-Influence Sharp Gaussian Theorem on $V_1(\mathbb{R}^n) \oplus V_2(\mathbb{R}^n)$

### 2.1 Mode Decomposition and Exact Cumulants on $V_1 \oplus V_2$ (**P**)

Let $Q_{\mathrm{raw}} = A_1(G) + Q_2(G) \in V_1(\mathbb{R}^N) \oplus V_2(\mathbb{R}^N)$ ($G \sim \mathcal{N}(0, I_N)$). Diagonalizing the symmetric matrix of $Q_2$ by an orthogonal transformation of $\mathbb{R}^N$ puts $Q_{\mathrm{raw}}$ into the canonical independent-mode form
$$Q = \sum_{j=1}^n \bigl(\lambda_j(G_j^2 - 1) + \mu_j G_j\bigr) + \sigma Z,$$
where $G_1, \dots, G_n, Z \stackrel{\mathrm{i.i.d.}}{\sim} \mathcal{N}(0, 1)$, $\lambda_j \in \mathbb{R}$, $\mu_j \in \mathbb{R}$, and $\sigma \ge 0$. Completing the square $\lambda_j(g^2 - 1) + \mu_j g = \lambda_j(g + \frac{\mu_j}{2\lambda_j})^2 - \lambda_j - \frac{\mu_j^2}{4\lambda_j}$ on $\mathcal{N}(0, 1)$ gives the exact characteristic function $\varphi_Q(t) = \mathbb{E}[e^{itQ}] = e^{-\sigma^2 t^2/2}\prod_{j=1}^n \varphi_j(t)$, where for each mode $j$:
$$\log|\varphi_j(t)| = -\frac{1}{4}\log(1 + 4\lambda_j^2 t^2) - \frac{\mu_j^2 t^2}{2(1 + 4\lambda_j^2 t^2)}, \qquad \Psi_j(t) = \frac{1}{2}\arctan(2\lambda_j t) - \lambda_j t + \frac{\lambda_j \mu_j^2 t^3}{1 + 4\lambda_j^2 t^2}.$$
Setting $w_j := 2\lambda_j^2 + \mu_j^2 = \operatorname{Var}(Q_j)$ ($\|Q\|_2^2 = \sum_{j=1}^n w_j + \sigma^2$), $\kappa_3(Q) = \sum_{j=1}^n (8\lambda_j^3 + 6\lambda_j\mu_j^2)$, and
$$\kappa_4(Q) = 48\sum_{j=1}^n \lambda_j^2(\lambda_j^2 + \mu_j^2) =: 48 K(Q)$$
(verified symbolically on 6 explicit multi-mode polynomials in `check_identities_exact.py`, along with $\kappa_3(Q)^2 \le \frac{3}{4}\|Q\|_2^2\kappa_4(Q)$).

---

### 2.2 Proof of Lemma 2.1 (Global Single-Jensen Modulus Envelope) (**P + C**)

Normalize $\|Q\|_2 = 1$ (rescaling $t \mapsto t/\|Q\|_2$ gives the general case). For each mode $j$ with $w_j > 0$, put $\theta_j := \frac{2\lambda_j^2}{w_j} \in [0, 1]$ ($1 - \theta_j = \frac{\mu_j^2}{w_j}$) and $y_j := 4\lambda_j^2 t^2 \ge 0$. Notice that
$$w_j y_j\!\left(1 - \frac{\theta_j}{2}\right) = w_j (4\lambda_j^2 t^2)\frac{\lambda_j^2 + \mu_j^2}{2\lambda_j^2 + \mu_j^2} = 4\lambda_j^2(\lambda_j^2 + \mu_j^2)t^2, \qquad \sum_{j=1}^n w_j y_j\!\left(1 - \frac{\theta_j}{2}\right) = 4 K(Q) t^2 = \frac{\kappa_4(Q)}{12}\,t^2.$$
For $y > 0$ and $\theta \in [0, 1]$, using the classical Padé lower bound $\log(1 + y) \ge \frac{2y}{2 + y}$ (whose derivative difference is $\frac{1}{1+y} - \frac{4}{(2+y)^2} = \frac{y^2}{(1+y)(2+y)^2} \ge 0$), we compute
$$-\frac{2}{w_j t^2}\log|\varphi_j(t)| = \theta_j\,\frac{\log(1 + y_j)}{y_j} + \frac{1 - \theta_j}{1 + y_j} \ge \frac{2\theta_j}{2 + y_j} + \frac{1 - \theta_j}{1 + y_j} = \frac{2 + (1 + \theta_j)y_j}{(1 + y_j)(2 + y_j)}.$$
Subtracting $\frac{1}{1 + (1 - \theta_j/2)y_j} = \frac{2}{2 + (2 - \theta_j)y_j}$ gives the exact nonnegative identity
$$\frac{2 + (1 + \theta_j)y_j}{(1 + y_j)(2 + y_j)} - \frac{2}{2 + (2 - \theta_j)y_j} = \frac{\theta_j(1 - \theta_j)y_j^2}{(1 + y_j)(2 + y_j)\bigl(2 + (2 - \theta_j)y_j\bigr)} \ge 0,$$
since $\bigl(2 + (1 + \theta)y\bigr)\bigl(2 + (2 - \theta)y\bigr) - 2(1 + y)(2 + y) = \bigl[4 + 6y + (2 + \theta - \theta^2)y^2\bigr] - (4 + 6y + 2y^2) = \theta(1 - \theta)y^2 \ge 0$ (equivalently, writing $s = 1 - \theta \in [0, 1]$, $2(1+y)(2 + (2-\theta)y) - (2+y)(2 + (3-\theta)y) = (1-\theta)y^2 \ge 0$, checked in `verify.py`). For the Gaussian part $\sigma Z$ ($z_0 = 0$), $1 = \frac{1}{1 + 0}$. Since $z \mapsto \frac{1}{1 + z}$ is **convex** on $[0, \infty)$ and $\sum_{j=1}^n w_j + \sigma^2 = 1$, Jensen's inequality across the probability weights $(w_1, \dots, w_n, \sigma^2)$ gives
$$-\frac{2}{t^2}\log|\varphi_Q(t)| = \sigma^2\cdot 1 + \sum_{j=1}^n w_j\left(-\frac{2}{w_j t^2}\log|\varphi_j(t)|\right) \ge \sigma^2\frac{1}{1 + 0} + \sum_{j=1}^n w_j\frac{1}{1 + y_j(1 - \theta_j/2)} \ge \frac{1}{1 + \sum_{j=1}^n w_j y_j(1 - \theta_j/2)} = \frac{1}{1 + 4 K(Q) t^2},$$
which is Lemma 2.1. $\blacksquare$

---

### 2.3 Proof of Lemma 2.2 (Global Single-Jensen Phase Envelope) (**P + C**)

Normalize $\|Q\|_2 = 1$ and $t \ge 0$. For each mode $j$ with $w_j > 0$, put $x_j := 2|\lambda_j| t \ge 0$, $y_j := x_j^2 = 4\lambda_j^2 t^2$, $\theta_j := \frac{2\lambda_j^2}{w_j} \in [0, 1]$, $s_j := 1 - \theta_j \in [0, 1]$, and $z_j := y_j(1 - \frac{\theta_j}{2}) = \frac{1 + s_j}{2} y_j \ge 0$. Since $w_j t^2 \theta_j = 2\lambda_j^2 t^2 = \frac{1}{2}x_j^2$ and $w_j t^2 (1 - \theta_j) = \mu_j^2 t^2$, we have
$$\Psi_j(t) = \operatorname{sgn}(\lambda_j)\,w_j t^2\left[-\theta_j\,\frac{x_j - \arctan x_j}{x_j^2} + (1 - \theta_j)\frac{x_j}{2(1 + x_j^2)}\right],$$
and therefore, by the triangle inequality,
$$\frac{|\Psi_j(t)|}{w_j t^2} \le \theta_j\,\frac{x_j - \arctan x_j}{x_j^2} + (1 - \theta_j)\frac{x_j}{2(1 + x_j^2)} =: L(\theta_j, x_j).$$

We prove **$L(\theta, x) \le \frac{1}{2}\widehat{\Phi}(z)$** for **all** $\theta \in [0, 1]$ and $x \ge 0$ ($y = x^2$, $z = y(1 - \frac{\theta}{2})$) in exact rational arithmetic:
1. **Gauss `[5/4]` continued-fraction lower bound for $\arctan x$:** For all $x \ge 0$,
   $$\arctan x \ge P_{\mathrm{at}}(x) := \frac{x(105 + 55 x^2)}{105 + 90 x^2 + 9 x^4},$$
   because $P_{\mathrm{at}}(0) = 0$ and $\frac{d}{dx}\bigl(\arctan x - P_{\mathrm{at}}(x)\bigr) = \frac{576 x^8}{(1 + x^2)(105 + 90 x^2 + 9 x^4)^2} \ge 0$ (polynomial identity verified in `verify.py`). Thus $x - \arctan x \le \frac{x^3(35 + 9 x^2)}{105 + 90 x^2 + 9 x^4}$, and $L(\theta, x) \le \frac{x\,N(s, y)}{2\,D(y)}$ ($s = 1 - \theta \in [0, 1]$), where
   $$D(y) := (105 + 90 y + 9 y^2)(1 + y), \qquad N(s, y) := 2(1 - s)(35 + 9 y)(1 + y) + s(105 + 90 y + 9 y^2).$$
2. **Subregime $z \in [0, 1]$ ($\widehat{\Phi}(z) = \frac{\sqrt{z}}{1 + z}$):** Squaring $\frac{x\,N(s, y)}{2\,D(y)} \le \frac{\sqrt{z}}{2(1 + z)}$ with $y = \frac{2z}{1 + s}$ and clearing $(1 + s)^5 > 0$ produces $(1 - s)\,Q_{\le 1}(s, z) \ge 0$, where $Q_{\le 1}(s, z)$ has degree $(6, 6)$ on $[0, 1]^2$ and is certified strictly positive on $[0, 1]^2$ by exact bivariate Bernstein subdivision (`verify.py`, `1` leaf).
3. **Subregime $z = 1 + w \ge 1$ ($w \ge 0$, $\widehat{\Phi}(z) = \frac{1}{2}$, $u = \theta = 1 - s \in [0, 1]$, $y = \frac{2(1 + w)}{2 - u}$):** Clearing $(2 - u)^6 > 0$ in $\frac{x\,N(1 - u, y)}{2\,D(y)} \le \frac{1}{4}$ gives $M_{\ge 1}(u, w) := \tilde{D}_2(u, w)^2 - 8(1 + w)(2 - u)\tilde{N}_2(u, w)^2 \ge 0$. At $u = 0$ ($\theta = 0$), $M_{\ge 1}(0, w) = 576 w^2(68 + 36w + 3w^2)^2 \ge 0$ (exact SOS slice). Writing $M_{\ge 1}(u, w) = 576 w^2(68 + 36w + 3w^2)^2 + u\,R_{\ge 1}(u, w)$, `verify.py` certifies $R_{\ge 1}(u, w) > 0$ on $[0, 1] \times [0, 1/5]$ and (via $w = \frac{1 + 4\xi}{5(1 - \xi)}$, $\xi \in [0, 1]$) $M_{\ge 1}(u, w) > 0$ on $[0, 1] \times [1/5, \infty)$ by exact bivariate Bernstein subdivision.

Finally, $\widehat{\Phi}$ is **concave** on $[0, \infty)$ since $\widehat{\Phi}'(z) = \frac{1 - z}{2\sqrt{z}(1 + z)^2}$ is strictly decreasing from $+\infty$ to $0$ on $(0, 1]$, continuous at $z = 1$, and identically $0$ on $[1, \infty)$, with $\widehat{\Phi}(0) = 0$. Jensen's inequality across $(w_1, \dots, w_n, \sigma^2)$ yields
$$|\Psi_Q(t)| \le \sum_{j=1}^n |\Psi_j(t)| \le \frac{1}{2}t^2\left(\sigma^2\widehat{\Phi}(0) + \sum_{j=1}^n w_j\widehat{\Phi}(z_j)\right) \le \frac{1}{2}t^2\,\widehat{\Phi}\!\left(\sum_{j=1}^n w_j z_j\right) = \frac{1}{2}t^2\,\widehat{\Phi}\bigl(4 K(Q) t^2\bigr) \le \sqrt{K(Q)}\,t^3$$
(as $\widehat{\Phi}(z) \le \sqrt{z}$ on $[0, \infty)$). Along a single mode with $\theta \to 0^+$ and $2|\lambda|t = 1$ ($z \to 1$), $|\Psi_1(t)|/(w_1 t^2) \to \frac{1}{4} = \frac{1}{2}\widehat{\Phi}(1)$, so the prefactor $\frac{1}{2}$ in Lemma 2.2 is sharp. $\blacksquare$

---

### 2.4 Proof of Theorem 2 (Bounded-Influence Sharp Gaussian Theorem on $V_1 \oplus V_2$) (**P + C**)

Normalize $\|Q\|_2 = 1$ and suppose $M_Q := \max_{1 \le j \le n}|\lambda_j| \in (0, 1/20]$ (when $M_Q = 0$, $Q$ is Gaussian, $\kappa_4(Q) = 0$, and $\mathbb{E}|Q| = \sqrt{2/\pi}$). Relabel modes so $|\lambda_1| = M_Q$.
1. **Four-line proof of the uniform modulus bound $|\varphi_Q(t)| \le R_{\mathrm{up}}(t; M)$ for $M_Q \le M \le 1/2$:**
   - For $j = 1$ ($\lambda_1^2 = M_Q^2$, $\mu_1^2 = w_1 - 2 M_Q^2 \ge 0$): $\log|\varphi_1(t)| = -\frac{1}{4}\log(1 + 4 M_Q^2 t^2) - \frac{(w_1 - 2 M_Q^2)t^2}{2(1 + 4 M_Q^2 t^2)}$.
   - For every $j \ge 2$ ($u_j := \lambda_j^2 \le M_Q^2$, $\mu_j^2 = w_j - 2 u_j \ge 0$): since $\log(1 + y) \ge \frac{y}{1 + y}$ for all $y = 4 u_j t^2 \ge 0$, $-\frac{1}{4}\log(1 + 4 u_j t^2) \le -\frac{u_j t^2}{1 + 4 u_j t^2}$, so
     $$\log|\varphi_j(t)| \le -\frac{(2 u_j + \mu_j^2)t^2}{2(1 + 4 u_j t^2)} = -\frac{w_j t^2}{2(1 + 4 u_j t^2)} \le -\frac{w_j t^2}{2(1 + 4 M_Q^2 t^2)}.$$
   - For $\sigma Z$: $-\frac{1}{2}\sigma^2 t^2 \le -\frac{\sigma^2 t^2}{2(1 + 4 M_Q^2 t^2)}$.
   - Summing over $j = 1, \dots, n$ and $\sigma Z$ (using $\sum_{j=1}^n w_j + \sigma^2 = 1$) gives $\log|\varphi_Q(t)| \le g(M_Q^2)$, where $g(u) := -\frac{1}{4}\log(1 + 4 u t^2) - \frac{(1 - 2u)t^2}{2(1 + 4 u t^2)}$ has derivative $g'(u) = \frac{2(1 - 2u)t^4}{(1 + 4 u t^2)^2} \ge 0$ for all $u \in [0, 1/2]$. Hence for all $M_Q \le M \le 1/20$:
     $$|\varphi_Q(t)| \le R_{\mathrm{up}}(t; M_Q) \le R_{\mathrm{up}}(t; 1/20) = \left(1 + \frac{t^2}{100}\right)^{-1/4}\exp\!\left(-\frac{199 t^2}{400 + 4 t^2}\right).$$
2. **Exact Fourier integral lower bound across all $M_Q \in (0, 1/20]$:** By the absolute-value Fourier identity $\sqrt{\frac{2}{\pi}} - \mathbb{E}|Q| = \frac{2}{\pi} I(Q)$, where $I(Q) := \int_0^\infty \frac{\operatorname{Re}\varphi_Q(t) - e^{-t^2/2}}{t^2}\,dt$:
   - Note that $K := K(Q) = \sum_{j=1}^n \lambda_j^2(\lambda_j^2 + \mu_j^2)$ satisfies **both** $K \ge \lambda_1^4 = M_Q^4$ and $K \le M_Q^2\sum_{j=1}^n (2\lambda_j^2 + \mu_j^2) \le M_Q^2 \le \frac{1}{400}$ (so $4 K \le \frac{1}{100}$).
   - For each mode $j$, using $y_j - \log(1 + y_j) \ge \frac{y_j^2}{2(1 + y_j)}$ for $y_j = 4\lambda_j^2 t^2 \ge 0$ (as $\frac{d}{dy}(y - \log(1 + y) - \frac{y^2}{2(1 + y)}) = \frac{y^2}{2(1 + y)^2} \ge 0$):
     $$\log|\varphi_j(t)| + \frac{1}{2}w_j t^2 = \frac{1}{4}\bigl(y_j - \log(1 + y_j)\bigr) + \frac{2\lambda_j^2\mu_j^2 t^4}{1 + y_j} \ge \frac{2\lambda_j^2(\lambda_j^2 + \mu_j^2)t^4}{1 + 4\lambda_j^2 t^2} \ge \frac{2\lambda_j^2(\lambda_j^2 + \mu_j^2)t^4}{1 + 4 M_Q^2 t^2}.$$
     Summing over $j = 1, \dots, n$ (and $0$ for $\sigma Z$) and applying $e^x - 1 \ge x$ ($x \ge 0$) gives
     $$|\varphi_Q(t)| - e^{-t^2/2} = e^{-t^2/2}\Bigl(e^{\log|\varphi_Q(t)| + t^2/2} - 1\Bigr) \ge \frac{2 K t^4 e^{-t^2/2}}{1 + 4 M_Q^2 t^2} \ge K\,\frac{2 t^4 e^{-t^2/2}}{1 + t^2/100}.$$
   - Set $T(M_Q) := \frac{2}{5 M_Q} \ge 8$. Using $\operatorname{Re}\varphi_Q(t) \ge |\varphi_Q(t)| - \frac{1}{2}|\varphi_Q(t)|\Psi_Q(t)^2$ and $|\Psi_Q(t)| \le \sqrt{K}\,t^3$ (Lemma 2.2) on $[0, T(M_Q)]$, together with $|\operatorname{Re}\varphi_Q(t) - e^{-t^2/2}| \le e^{-t^2/2} + R_{\mathrm{up}}(t; M_Q)$ and $K \ge M_Q^4$ on $[T(M_Q), \infty)$, yields
     $$\frac{I(Q)}{K} \ge \int_0^8 \frac{2 t^2 e^{-t^2/2}}{1 + t^2/100}\,dt - \int_0^8 \frac{1}{2} t^4 R_{\mathrm{up}}(t; 1/20)\,dt - \int_8^{T(M_Q)} \frac{1}{2} t^4 R_{\mathrm{up}}(t; M_Q)\,dt - \frac{1}{M_Q^4}\int_{T(M_Q)}^\infty \frac{e^{-t^2/2} + R_{\mathrm{up}}(t; M_Q)}{t^2}\,dt.$$
   - **Analytic tail bounds (`verify.py` lines 953–962):**
     - On $[8, T(M_Q)]$: for $t \le \frac{2}{5 M_Q}$, $4 M_Q^2 t^2 \le \frac{16}{25}$, so $\frac{1 - 2 M_Q^2}{2(1 + 4 M_Q^2 t^2)} \ge \frac{1 - 1/200}{2(1 + 16/25)} = \frac{199}{656} > \frac{3}{10}$; integrating by parts twice gives $\int_8^\infty \frac{1}{2}t^4 e^{-(3/10)t^2}\,dt = \bigl(\frac{5}{6}\cdot 512 + \frac{25}{6}\cdot 8\bigr)e^{-96/5} + \frac{25}{6}\int_8^\infty e^{-(3/10)t^2}\,dt < 461 e^{-32/5} e^{-64/5} < \frac{125}{4} e^{-64/5}$.
     - On $[T(M_Q), \infty)$ ($T = \frac{2}{5 M_Q} \ge 8$): first, $\frac{1}{M_Q^4}\int_T^\infty \frac{e^{-t^2/2}}{t^2}\,dt \le \frac{e^{-T^2/2}}{M_Q^4 T^3} = \frac{125}{8 M_Q} e^{-2/(25 M_Q^2)}$, which is strictly increasing on $(0, 1/20]$ and bounded by $\frac{625}{2} e^{-32}$. Second, for $t \ge T$, $s := M_Q t \ge \frac{2}{5}$ gives $\frac{(1 - 2 M_Q^2)t^2}{2(1 + 4 M_Q^2 t^2)} \ge \frac{199}{400 M_Q^2}\cdot\frac{4/25}{2(41/25)} = \frac{199}{4100 M_Q^2}$ and $(1 + 4 s^2)^{-1/4} < 1$, so $\frac{1}{M_Q^4}\int_T^\infty \frac{R_{\mathrm{up}}(t; M_Q)}{t^2}\,dt \le \frac{1}{M_Q^4 T}\exp\!\left(-\frac{199}{4100 M_Q^2}\right) = \frac{5}{2 M_Q^3}\exp\!\left(-\frac{199}{4100 M_Q^2}\right) \le 20000\,e^{-796/41}$ on $(0, 1/20]$.
   - **Unimodal rational quadrature on $[0, 8]$ (`N_sub = 800`, `h = 1/100` in `verify.py`; `N_sub = 1000` in `verify_bernstein.py`):** Using $f_A(t) = 2 t^2 e^{-t^2/2}$ strictly increasing on $[0, 7/5]$ and strictly decreasing on $[3/2, 8]$, and $f_B(t) = \frac{1}{2}t^4 e^{-199 t^2/(400 + 4 t^2)}$ strictly increasing on $[0, 2]$ and strictly decreasing on $[21/10, 8]$, pure `Fraction` arithmetic certifies
     $$\frac{I(Q)}{K(Q)} \ge 0.1341278973\dots \ge \frac{13}{100} = 0.13,$$
     and therefore $\sqrt{\frac{2}{\pi}} - \mathbb{E}|Q| = \frac{2}{\pi}\,I(Q) \ge \frac{2}{\pi}\cdot\frac{13}{100}\,K(Q) = \frac{13}{2400\pi}\,\kappa_4(Q) > \frac{1}{600}\,\kappa_4(Q)$ (since $\frac{13}{50} = 0.26 > \frac{2\pi_{\mathrm{hi}}}{25} = 0.2513274\dots$). $\blacksquare$

---

## 3. Reproducibility & Zero-Float Verification Suite (`code/quartic-sos-v3-v12-458-gemini-8732/`)

All four verification scripts use **100% Python 3 standard library**, **zero floating-point literals, types, or float clocks**, and **zero `assert` statements** (enforced at startup via `ast.walk`), producing identical exit codes and checks under `python3 -IB` and `python3 -IB -O`:

```sh
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/verify_bernstein.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/check_identities_exact.py
python3 -IB -O research/conjecture-K/code/quartic-sos-v3-v12-458-gemini-8732/test_controls.py
```

- `cert_v3_sos_458.json` (`190,637` bytes $< 300\text{ KB}$, SHA-256 `20f75be159014cc10658a45bf855e0c8e24a7b45c5fc3a08e3aaffe9decd9769`): 18 contiguous Quartic-$\eta$ SOS slabs across $s \in [0, 90]$, `v1v2` parameters, and downstream degree-5/7 cutoffs.
- `verify.py` (~`7.6 s`): Primary integer Sturm + zero-slack structural-constant witness audit + 2D Bernstein Lemma 2.2 proof + `N = 800` rational proof of Theorem 2 + $U(1)$ transfer + downstream degree-5/7 & `PROOF.md` prose constant check.
- `verify_bernstein.py` (~`12.8 s`): Independent De Casteljau Bernstein subdivision (`12,226` leaves, `max_depth = 10`) + generic recursive Laplace `det_mat()` + exact 8-variable symbolic polynomial expansion across all $18 \times 41 = 738$ intervals + independent `N = 1000` / 128-step $V_1 \oplus V_2$ check (`I/K >= 0.1401301568`).
- `check_identities_exact.py` (~`0.25 s`): Symbolic multivariate Gaussian checks on 7 $V_3$ 3-tensors (`30` exact `Br_8`/`Br_9` polynomial IBP checks, `140` cone checks, `18` $\{F = 0\}$ nodal checks) + `6` mixed $V_1 \oplus V_2$ cumulant checks + `35` rational Lemma 2.1/2.2 checks.
- `test_controls.py` (~`35 s`): Static AST zero-float/zero-`assert` audit across all 4 stdlib scripts + `61` dual-verifier mutations (`122` Sturm+Bernstein rejections) + `8` downstream `+1 ulp` rejections + isolated `-IB -O` CLI parity (`137` checks total).
- `make_cert.py`: Standalone certificate generator (`/usr/local/bin/python3 make_cert.py`, `numpy` + `scipy` + `clarabel`).
