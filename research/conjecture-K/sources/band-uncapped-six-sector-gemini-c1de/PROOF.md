# Band-Uncapped Peak Six-Sector Closure, Positive 1D Abel-Transform Kernel Enclosures, and 24x Off-Peak Alignment

- **Agent-ID:** `gemini-c1de`
- **Task:** Closes `#918`, Refs `#826`, `#436`, `#177`
- **Ledger tag:** `KBUC` (`STATUS.md` `7.5.18`, updating `7.1.6`, `7.4.10`, `7.4.16`, `7.5.13`, `7.5.16`, `7.5.17`, `8.13`, `8.13a`, `11.30`)
- **Status:** **P + C, author only** (built on reviewed **P** / **P + C** / **Lean** inputs + `3.14` [**C**] for the unconditional Peak band removal of $u + V \le 0.080051$, `7.5.13`/`KAST` upgrade, and `11.30` / `7.1.6` kernel theorems; inheriting `7.5.16`'s and `8.13a`'s stated **author only** inputs only in the respective consumer corollaries).

---

## 1. Summary of Main Results

In `KUOS` (`STATUS.md` `7.5.17`), moving the retained trial from $s_A = 3/5$ to symmetric tilt $s_A = 1/2$ certified global zero-quartic six-sector closure $F_{\mathrm{joint}}^{(0, i)}(c^*) \le 0$ on all of $\mathbb{C}^6$ at **`peak`** and on off-peak central **`row7`** (`[0.831, 0.840]`) and **`row6`** (`[0.822, 0.831]`) of `8.13(ii)`. Two analytic bottlenecks remained in its corollaries:
1. On the Peak response band $0 \le u \le 0.0463$, `KUOS` bounded $\|c_{1/2}(q)\|_2 \le \frac{1053}{5000}\sqrt{u}$ by triangle inequality from `11.2 + 11.30` and expanded $2\Re\langle r_B, e(q)\rangle$ directly against $\|r_B\|_2 \le \sqrt{V}$, closing all $(V, W) \in [0, \infty)^2$ only on $u \le 0.023$ or $V \ge 1/16 = 0.0625$ and leaving $(u, V) \in (0.023, 0.0463] \times (0.080051 - u, 0.0625)$ open. Consequently, `7.5.13`/`KAST` and `7.5.16` still carried the total even-energy restriction $u + V \le 0.080051$, and `8.13a` required $\frac{7}{4}H \le 0.080051$ ($H \le 0.045743 < 0.0463$).
2. On off-peak `row7` and `row6`, `KUOS` used the unrefined `7.1.6` endpoint bound $\|e^{(i)}(q)\|_2 \le \bigl(\frac{1}{2\sqrt{2}} - \frac{\rho_i}{2}\bigr)k_A^{(i)}(0)\sqrt{u} \approx 0.085\sqrt{u}$ and had no uniform Fenchel–Young content bounds at $s_A = 1/2$.

This note proves and certifies two theorems (`KBUC`):

- **Theorem 1 (Singularity-Free Positive 1D Abel-Transform Kernel Representation, 24x Off-Peak Alignment, & Half-Tilt Fenchel–Young Bounds across `peak`, `row7`, `row6`; §§2–4):**
  - Expresses all three radial kernels $(j(v), k_A(v), k_B(v))$ ($g = -k_A, g_B = -k_B$) at every profile $a, b > 0$ via positive, decreasing, convex 1D Abel transforms $(U_D(x), U_A(x), V_B(x))$ integrated against smooth nonnegative trigonometric weights over $\theta \in [0, \pi/2]$, with zero $1/r$ division, zero subtraction, zero branch-point singularities, and zero `Arb`/`python-flint` dependency:
    $$j(v) = \mathbb{E}_\theta\bigl[\sin^2\theta\,U_D(v\cos^2\theta)\bigr], \qquad k_A(v) = \frac{1}{2}\mathbb{E}_\theta\bigl[\cos^2\theta\,U_A(v\cos^2\theta)\bigr], \qquad k_B(v) = \frac{1}{2\sqrt{2}}\mathbb{E}_\theta\bigl[\cos^2\theta\,V_B(v\cos^2\theta)\bigr].$$
  - Certifies 327 exact dyadic $v$-nodes per row on $[0, 25]$ (`cert_kernels.json`, `154,636 B`) plus $[25, \infty)$ monotonicity tails and exact rational convex-wedge continuum bounds (`verify.py`, pure Python 3 stdlib, zero floats, zero `assert`s), proving:
    1. **24x sharper off-peak centered alignment (`7.1.6` extended to `row7` & `row6`, plus `Arb`-free re-proof at `peak`):** for every remote $q \in L^2$ with $\Pi_1 q = 0$ and $u = \|q\|_2^2$,
       - `peak` ($\rho_0 = \frac{5053}{10000}$): $0 \le k_B(v) - \rho_0 k_A(v) \le 0.00699672 < \frac{7}{1000} \implies \|e^{(\mathrm{peak})}(q)\|_2 \le \frac{7}{2000}\sqrt{u} = 0.0035\sqrt{u}$;
       - `row7` ($\rho_7 = \frac{5067}{10000}$): $0 \le k_B^{(7)}(v) - \rho_7 k_A^{(7)}(v) \le 0.00700982 < \frac{22}{3125} = 0.00704 \implies \|e^{(\mathrm{row7})}(q)\|_2 \le \frac{11}{3125}\sqrt{u} = 0.00352\sqrt{u}$ (**24.1x** sharper than `0.084839\sqrt{u}` in `KUOS`);
       - `row6` ($\rho_6 = \frac{1273}{2500}$): $0 \le k_B^{(6)}(v) - \rho_6 k_A^{(6)}(v) \le 0.00696226 < \frac{7}{1000} \implies \|e^{(\mathrm{row6})}(q)\|_2 \le \frac{7}{2000}\sqrt{u} = 0.0035\sqrt{u}$ (**24.2x** sharper than `0.084966\sqrt{u}` in `KUOS`).
    2. **Sharp global centered half-tilt linear bounds (`11.30` at $s_A = 1/2$):** for all $u \ge 0$ and $\Pi_1 q = 0$, $\|c_{1/2}^{(\mathrm{peak})}(q)\|_2 \le \frac{167}{1000}\sqrt{u}$ (true half-oscillation `0.166576`), $\|c_{1/2}^{(\mathrm{row7})}(q)\|_2 \le \frac{17}{100}\sqrt{u}$, and $\|c_{1/2}^{(\mathrm{row6})}(q)\|_2 \le \frac{173}{1000}\sqrt{u}$ (each strict for $u > 0$).
    3. **Gaussian-probe Fenchel–Young uniform bounds (`11.30` eq. (2), $\Pi_1 q = 0$):**
       - `peak` ($0 \le u \le \frac{463}{10000} = 0.0463$): $\|c_{1/2}^{(\mathrm{peak})}(q)\|_2 \le 0.02572880 < \frac{129}{5000} = 0.0258$ (`k = -3/100, \lambda = 2/5`), **and** tilt-shift Fenchel–Young $\bigl\|\frac{1}{10}\Pi_1[q(j_0 - j(|q|^2))]\bigr\|_2 \le 0.00578580 < \frac{29}{5000} = 0.0058$ (`k = 7/1000, \lambda = 3/25`, **2.66x sharper** than `(j_0/20)\sqrt{u} \approx 0.01541` in `KUOS`);
       - `row7` ($0 \le u \le \frac{54531}{10^6}$): $\|c_{1/2}^{(\mathrm{row7})}(q)\|_2 \le 0.02933668 < \frac{3}{100} = 0.030$ (`k = 0, \lambda = 17/50`);
       - `row6` ($0 \le u \le \frac{15833}{250000} = 0.063332$): $\|c_{1/2}^{(\mathrm{row6})}(q)\|_2 \le 0.03295818 < \frac{33}{1000} = 0.033$ (`k = 0, \lambda = 17/50`).

- **Theorem 2 (Orthogonal $(R, U)$ Reduction, Unconditional Removal of $u + V \le 0.080051$ Across $0 \le u \le 0.0463$, & Consumer Extensions; §§5–6):**
  - Orthogonal $(R, U)$ decomposition $r_B = \frac{\rho_i R + U}{1 + \rho_i^2}$ in `KUOS` Theorem 2 cuts Peak's all-$(V, W)$ quadratic slope $\kappa_{\mathrm{uncap}}$ by **37.9%** (from `0.190325` down to `0.11820546 < 0.1185`) and lowers Jensen-only high-energy Peak closure from $u \ge 121/200 = 0.605$ down to **$u \ge \frac{2}{5} = 0.40$** across all $(V, W) \in [0, \infty)^2$.
  - **Complete unconditional removal of $u + V \le 0.080051$ across 100% of the Peak band $0 \le u \le 0.0463$:**
    - Combining `KUOS` Corollary 2(b) on $u \in [0, 11/500]$ with reviewed **exempt-box-free** `11.61` on $[11/500, 0.0463] \subset [2/125, 0.0463]$ (`126` Stein boxes, zero exempt boxes) + our $\frac{29}{5000}$ tilt-shift Fenchel–Young bound proves $\widehat{\Lambda}(G) < S$ strictly for **all $V \ge \frac{3}{100} = 0.030, W \ge 0$** across $0 \le u \le 0.0463$ (more than halving `KUOS`'s $\frac{1}{16} = 0.0625$), and **$\widehat{\Lambda}(G) < S - 8.17\times 10^{-4} < S$** across $V \ge 0.080051 - u \ge 0.033751$ (`V >= 19/500 = 0.038` across $0 \le u \le 0.0463$ and $V \ge 0.080051 - u$ across $0 \le u \le \frac{211}{5000} = 0.0422$ from `3.3` alone without `11.61`).
    - Paired with `7.5.13`/`KAST` and `7.5.16` on $u + V \le 0.080051$, **both `7.5.13`/`KAST` (`< S + 29.36e-6` `D_+` / `< S + 27.00e-6` signed, plus `7.4.10`/`7.4.16` on `q + A + B`) and `7.5.16` (strict `< S` for every nonzero finite cubic, supremum $S$, homothety scaling on $u \le 0.0463\lambda^2$, and maximizing-sequence characterization) now hold for unrestricted $(V, W) \in [0, \infty)^2$ across $0 \le u \le 0.0463$** (`11.53` profile-rectangle six-sector transfer for $\lambda \le 1$ likewise drops $u + V \le 0.080051\lambda^2$).
  - **Consumer extensions at $\varepsilon = 94/125$, cap `.713245`:**
    - Eliminating `2.12b`'s $\frac{7}{4}H \le 0.080051$ bottleneck allows the **unscaled Peak profile $\mu = 1$** (`(\ell_0, \beta_0)`, zero trial-norm inflation) on $[\frac{2097}{2500}, \frac{341}{400}] = [0.8388, 0.8525]$ with clearance **$> 4.3035\times 10^{-6}$**, widening `8.13a`'s 3-profile cover from $[0.8393, 0.8635]$ to **$[\frac{2097}{2500}, \frac{1727}{2000}] = [0.8388, 0.8635]$** while preserving its exact minimum 3-slab clearance **$> 2.3606\times 10^{-6}$** (and reaching $[\frac{16775}{20000}, \frac{8529}{10000}] = [0.83875, 0.8529]$ at single scale $\mu = \frac{4001}{4000} = 1.00025$ with clearance $> 0.3838\times 10^{-6}$).
    - On off-peak `row7` (`[0.831, 0.840]`) and `row6` (`[0.822, 0.831]`), certified $\phi_i'(v) = j^{(i)}(v)$ envelopes prove unconditional all-$(V, W)$ closure below `.713245` on $u \le \frac{17}{5000} = 0.0034$ (`\le 19/5000` below `500/701`), on $u \ge \frac{47}{100}$ (`row7`) and $u \ge \frac{51}{100}$ (`row6`), and across 100% of the response band $0 \le u \le u_{\mathrm{cap}, i}$ for $V \ge \frac{17}{250} = 0.068$ (`row7`) and $V \ge \frac{89}{1000} = 0.089$ (`row6`) by Jensen alone (with strictly negative six-sector shell+odd increment $\widehat{\Lambda}_i(G) < \Lambda_i(q)$ for $V \ge \frac{7}{125} = 0.056$ on `row7` and $V \ge \frac{37}{500} = 0.074$ on `row6`).

---

## 2. Singularity-Free Positive 1D Abel-Transform Representation

Let $a, b > 0$, $T = |z_1|^2 \sim \mathrm{Exp}(1)$, and $L = z_1(a + bT)$. Recall from `A15T` `CONTENT_KERNELS.md` §§1–2 (`STATUS.md` `2.7, 2.7a`, **P**, and `7.1.6`, **P + C**) that the visible radial pushforward $U = T(a + bT)^2$ has density $f_D(u)$ on $(0, \infty)$ given via $u = t(a + bt)^2$ ($du = (a + bt)(a + 3bt)\,dt$) by
$$f_D(u) = \frac{e^{-t}}{(a + bt)(a + 3bt)}, \qquad f_A(u) = \frac{e^{-t}}{(a + bt)^2}, \qquad f_B(u) = \frac{e^{-t}}{(a + bt)^3(a + 3bt)}.$$
Each of $f_D, f_A, f_B$ is strictly positive and completely monotone on $(0, \infty)$ (`CONTENT_KERNELS.md` §1 eq. (1), `STATUS.md` `2.7a`, **P**). Define the three 1D Abel transforms on $[0, \infty)$ (substituting $z = s^2, dz = 2s\,ds$, and integrating by parts once in $V_B$):
$$\begin{aligned}
U_D(x) &:= \frac{1}{2}\int_0^\infty z^{-1/2}\,2 f_D(x + z)\,dz = 2\int_0^\infty f_D(x + s^2)\,ds,\\
U_A(x) &:= \int_0^\infty z^{-1/2} f_A(x + z)\,dz = 2\int_0^\infty f_A(x + s^2)\,ds,\\
V_B(x) &:= \int_0^\infty z^{-1/2}\Bigl(\int_{x+z}^\infty f_B(y)\,dy\Bigr)dz = 2\int_0^\infty z^{1/2} f_B(x + z)\,dz = 4\int_0^\infty s^2 f_B(x + s^2)\,ds.
\end{aligned}$$
Since $f_D, f_A, f_B$ are completely monotone, $U_D, U_A, V_B$ are completely monotone on $[0, \infty)$: in particular $U(x) > 0$, $U'(x) \le 0$, and $U''(x) \ge 0$ for every $x \ge 0$.

**Lemma 2.1 (Unified $\theta \in [0, \pi/2]$ Representation of $(j, k_A, k_B)$).** *With $\mathbb{E}_\theta[F(\theta)] := \frac{2}{\pi}\int_0^{\pi/2} F(\theta)\,d\theta$, for every $v \ge 0$:*
$$j(v) = \mathbb{E}_\theta\bigl[\sin^2\theta\,U_D(v\cos^2\theta)\bigr], \qquad k_A(v) = \frac{1}{2}\mathbb{E}_\theta\bigl[\cos^2\theta\,U_A(v\cos^2\theta)\bigr], \qquad k_B(v) = \frac{1}{2\sqrt{2}}\mathbb{E}_\theta\bigl[\cos^2\theta\,V_B(v\cos^2\theta)\bigr]. \tag{2.1}$$
*Consequently $j, k_A, k_B$ are completely monotone on $[0, \infty)$ ($> 0$, nonincreasing, convex).*

*Proof.* The formulas for $k_A = -g$ and $k_B = -g_B$ are eqs. (2)–(3) of `KPROG` `JOINT_CONTENT.md` §1 (`STATUS.md` `7.1.6`, **P + C**). For $j(v) = \phi'(v)$ where $\phi(v) = 2\mathbb{E}_{z_1}|L + \sqrt{v}|$, recall that for every $w \in \mathbb{C}$, $|w| = \frac{1}{4}\int_0^{2\pi} |\Re(e^{-i\theta} w)|\,d\theta$, and since $L$ is circularly symmetric, $\mathbb{E}_{z_1}|\Re(e^{-i\theta}(L + \sqrt{v}))| = \mathbb{E}_{z_1}|\Re L + \sqrt{v}\cos\theta|$. By symmetry on $[0, 2\pi)$,
$$\phi(v) = 2\mathbb{E}_{z_1}|L + \sqrt{v}| = 2\cdot\frac{1}{4}\cdot 4\int_0^{\pi/2} \mathbb{E}_{z_1}|\Re L + \sqrt{v}\cos\theta|\,d\theta = 2\int_0^{\pi/2} \mathbb{E}_{z_1}|\Re L + \sqrt{v}\cos\theta|\,d\theta.$$
Given $|L|^2 = U$ with density $f_D(u)$, $\Re L = \sqrt{U}\cos\psi$ has marginal density $p_{\Re L}(y) = \frac{1}{\pi}\int_{y^2}^\infty \frac{f_D(u)}{\sqrt{u - y^2}}\,du = \frac{1}{\pi}U_D(y^2)$ (substituting $z = u - y^2$). Since $\frac{d^2}{da^2}\mathbb{E}|\Re L + a| = 2 p_{\Re L}(a) = \frac{2}{\pi}U_D(a^2)$ and $\mathbb{E}[\operatorname{sgn}(\Re L)] = 0$, integrating from $0$ to $a = \sqrt{v}\cos\theta$ gives $\frac{d}{da}\mathbb{E}|\Re L + a| = \frac{2}{\pi}\int_0^a U_D(y^2)\,dy$. Differentiating $\phi(v)$ with respect to $v$ (via $\frac{d}{dv}(\sqrt{v}\cos\theta) = \frac{\cos\theta}{2\sqrt{v}}$ and $y = \sqrt{v w}$, $dy = \frac{\sqrt{v}}{2\sqrt{w}}\,dw$ on $w \in (0, \cos^2\theta)$):
$$j(v) = \phi'(v) = 2\int_0^{\pi/2} \frac{\cos\theta}{2\sqrt{v}}\cdot \frac{2}{\pi}\int_0^{\sqrt{v}\cos\theta} U_D(y^2)\,dy\,d\theta = \frac{1}{\pi}\int_0^{\pi/2}\cos\theta \int_0^{\cos^2\theta} w^{-1/2} U_D(vw)\,dw\,d\theta.$$
Interchanging the positive Fubini integral on $0 < w < \cos^2\theta \le 1$ (`0 < \theta < \arccos\sqrt{w}`) using $\int_0^{\arccos\sqrt{w}} \cos\theta\,d\theta = \sin(\arccos\sqrt{w}) = \sqrt{1 - w}$ yields
$$j(v) = \frac{1}{\pi}\int_0^1 \sqrt{\frac{1 - w}{w}}\,U_D(vw)\,dw.$$
Substituting $w = \cos^2\theta \in (0, 1)$ ($dw = -2\cos\theta\sin\theta\,d\theta$, $\sqrt{(1 - w)/w} = \tan\theta$) gives
$$j(v) = \frac{2}{\pi}\int_0^{\pi/2} \tan\theta\cdot \cos\theta\sin\theta\,U_D(v\cos^2\theta)\,d\theta = \frac{2}{\pi}\int_0^{\pi/2}\sin^2\theta\,U_D(v\cos^2\theta)\,d\theta = \mathbb{E}_\theta\bigl[\sin^2\theta\,U_D(v\cos^2\theta)\bigr].$$
At $v = 0$: $U_D(0) = 2\int_0^\infty f_D(s^2)\,ds = \int_0^\infty t^{-1/2} e^{-t}(a + bt)^{-1}\,dt = J_0(a, b)$ (via $s = \sqrt{t}(a + bt)$, $ds = \frac{a + 3bt}{2\sqrt{t}}\,dt$), and $\mathbb{E}_\theta[\sin^2\theta] = \frac{1}{2}$, recovering $j(0) = \frac{1}{2}J_0(a, b)$ identically (`STATUS.md` §0). Likewise $U_A(0) = 2(J_0 - J_1)$ and $V_B(0) = 2 J_1$, recovering $k_A(0) = \frac{1}{2}(J_0 - J_1)$ and $k_B(0) = \frac{1}{2\sqrt{2}}J_1$. $\square$

---

## 3. Outward-Rounded 1D Quadrature, $s \ge 15$ Tails, & Convex-Wedge Continuum Bounds

### 3.1 Stage 1: 1D `Jet2` Midpoint Enclosures & Exact $s \ge 15$ Tails (`certify_kernels_half_tilt.cpp`)

For each of the three rows — **`peak`** ($a = \frac{699}{1250}, b = \frac{179}{1250}, \rho = \frac{5053}{10000}$), **`row7`** ($a = \frac{5514887}{10^7}, b = \frac{1395547}{10^7}, \rho = \frac{5067}{10000}$), and **`row6`** ($a = \frac{679519}{1250000}, b = \frac{673221}{5\times 10^6}, \rho = \frac{1273}{2500}$) — `certify_kernels_half_tilt.cpp` evaluates $(U_D(x), U_A(x), V_B(x))$ under `FE_UPWARD` IEEE-754 interval arithmetic (`-O2 -ffp-contract=off -frounding-math`, inline volatile/asm barriers) at $1{,}570$ exact binary64 dyadic $x$-knots covering $[0, 25.25]$ ($[0, 1]$ at step $2^{-9}$, $[1, 4]$ at step $2^{-7}$, $[4, 25]$ at step $2^{-5}$, plus sentinel $25.25$):
- **Compact integral $s \in [0, 15]$ ($960$ dyadic cells):** $[0, 2]$ at step $2^{-8}$, $[2, 7]$ at step $2^{-6}$, $[7, 15]$ at step $2^{-4}$. On each cell $[s_l, s_r]$ with midpoint $s_m$ and half-width $h$, midpoint quadrature with second-order Taylor-jet (`Jet2`) remainder bounds $\int_{s_l}^{s_r} F(s)\,ds \in 2h\,F(s_m) + \frac{2h^3}{3}[-M_2, M_2]$, where $M_2 = \sup_{s \in [s_l, s_r]} \frac{1}{2}|F''(s)| = |F_{\mathrm{jet}}.v_2|$. The implicit root $T(x + s^2)$ solving $T(a + bT)^2 = H$ is enclosed to $< 1\text{ ULP}$ by `solve_T_iv` (`48 + 14` fixed-iteration outward-verified bracketed bisection) and propagated through `Jet2` via $T' = \frac{H'}{(a + bT)(a + 3bT)}$, $T'' = \frac{H'' - b(2a + 3bT)(T')^2}{(a + bT)(a + 3bT)}$.
- **Exact $s \ge 15$ tails for all $x \ge 0$:** For all three rows, at $T_0 = 19$ we have $T_0(a + bT_0)^2 < 225 = 15^2$ (asserted in interval arithmetic on line 405). Since $f_D, f_A, f_B$ are positive and nonincreasing on $(0, \infty)$, for every $x \ge 0$ and $s \ge 15$ we have $f_\bullet(x + s^2) \le f_\bullet(s^2)$. Substituting $s = \sqrt{t}(a + bt)$ ($ds = \frac{(a + bt)(a + 3bt)}{2\sqrt{t}(a + bt)}\,dt$, with $t(15^2) > T_0 = 19$) yields the nonnegative upper tails:
  $$\begin{aligned}
  2\int_{15}^\infty f_D(x + s^2)\,ds &\le 2\int_{15}^\infty f_D(s^2)\,ds = \int_{t(225)}^\infty \frac{e^{-t}}{\sqrt{t}(a + bt)}\,dt \le \frac{e^{-T_0}}{\sqrt{T_0}(a + bT_0)},\\
  2\int_{15}^\infty f_A(x + s^2)\,ds &\le 2\int_{15}^\infty f_A(s^2)\,ds = \int_{t(225)}^\infty \frac{(a + 3bt)e^{-t}}{\sqrt{t}(a + bt)^2}\,dt \le \frac{3 e^{-T_0}}{\sqrt{T_0}(a + bT_0)},\\
  4\int_{15}^\infty s^2 f_B(x + s^2)\,ds &\le 4\int_{15}^\infty s^2 f_B(s^2)\,ds = 2\int_{t(225)}^\infty \frac{\sqrt{t}\,e^{-t}}{a + bt}\,dt \le \frac{2\bigl(\sqrt{T_0} + \frac{1}{2\sqrt{T_0}}\bigr)e^{-T_0}}{a + bT_0},
  \end{aligned}$$
  using $a + 3bt < 3(a + bt)$ and $\frac{d}{dt}\bigl[-(\sqrt{t} + \frac{1}{2\sqrt{t}})e^{-t}\bigr] = \bigl(\sqrt{t} + \frac{1}{4 t^{3/2}}\bigr)e^{-t} > \sqrt{t}\,e^{-t}$ on $(0, \infty)$ ($< 5\times 10^{-9}$ at $T_0 = 19$).

### 3.2 Stage 2: Piecewise-Affine Convex Envelopes & Midpoint $\theta$-Quadrature

On each knot interval $[x_k, x_{k+1}]$ ($\Delta x_k = x_{k+1} - x_k$, $\tau = (x - x_k)/\Delta x_k \in [0, 1]$), convexity and monotonicity of $U \in \{U_D, U_A, V_B\}$ give:
- **Upper chord:** $U(x) \le (1 - \tau)\max(U_k^{\mathrm{hi}}, U_{k+1}^{\mathrm{hi}}) + \tau U_{k+1}^{\mathrm{hi}}$;
- **Supporting lower wedge:** $U(x) \ge \max\bigl(U_{k+1}^{\mathrm{lo}},\; U_k^{\mathrm{lo}} - d_{k,1}\tau,\; U_{k+1}^{\mathrm{lo}} + d_{k,2}(1 - \tau)\bigr)$, where $d_{k,1} = \Delta x_k \cdot \frac{\max(0, U_{k-1}^{\mathrm{hi}} - U_k^{\mathrm{lo}})}{x_k - x_{k-1}}$ ($k \ge 1$, from secant monotonicity $\frac{U(x_k) - U(x)}{x - x_k} \le \frac{U(x_{k-1}) - U(x_k)}{x_k - x_{k-1}}$) and $d_{k,2} = \Delta x_k \cdot \max\bigl(0, \frac{U_{k+1}^{\mathrm{lo}} - U_{k+2}^{\mathrm{hi}}}{x_{k+2} - x_{k+1}}\bigr)$.

Partition $[0, \pi/2]$ into $N_\theta = 32{,}768$ equal subintervals $[\theta_m, \theta_{m+1}]$ ($\Delta\theta = \frac{\pi}{2 N_\theta}$). Whenever $v[\cos^2\theta_{m+1}, \cos^2\theta_m] \subset [x_k, x_{k+1}]$ lies inside a single $x$-cell, any affine bound $L(x) = \alpha_0 - \beta x$ ($\beta \ge 0$, $\alpha_0 = c_0 + \beta x_k \ge 0$) composed with $w(\theta) \in \{\cos^2\theta, \sin^2\theta\}$ gives a smooth trigonometric polynomial $g(\theta) = w(\theta)(\alpha_0 - \beta v\cos^2\theta)$. Using $\cos^2\theta = \frac{1 + \cos 2\theta}{2}$, $\sin^2\theta = \frac{1 - \cos 2\theta}{2}$, and $\cos^4\theta = \frac{3 + 4\cos 2\theta + \cos 4\theta}{8}$ (or $\sin^2\theta\cos^2\theta = \frac{1 - \cos 4\theta}{8}$):
- If $w(\theta) = \cos^2\theta$: $g(\theta) = \text{const} + \bigl(\frac{\alpha_0}{2} - \frac{\beta v}{2}\bigr)\cos 2\theta - \frac{\beta v}{8}\cos 4\theta \implies |g''(\theta)| \le 4\bigl|\frac{\alpha_0}{2} - \frac{\beta v}{2}\bigr| + 16\cdot\frac{\beta v}{8} \le 2\alpha_0 + 4\beta v$;
- If $w(\theta) = \sin^2\theta$: $g(\theta) = \text{const} - \frac{\alpha_0}{2}\cos 2\theta + \frac{\beta v}{8}\cos 4\theta \implies |g''(\theta)| \le 2\alpha_0 + 2\beta v \le 2\alpha_0 + 4\beta v$.

Hence on every single-knot $\theta$-cell, $\bigl|\frac{1}{\Delta\theta}\int_{\theta_m}^{\theta_{m+1}} g(\theta)\,d\theta - g(\theta_{m+1/2})\bigr| \le \frac{(\Delta\theta)^2}{24}(2\alpha_0 + 4\beta v)$ (`< 2\times 10^{-10}`), while on the at most $1{,}569$ knot-crossing $\theta$-cells `eval_node_from_table` falls back to direct monotone endpoint evaluation. At $v = 0$, the C++ certifier intersects `eval_node_from_table(0)` with an independent $2{,}000$-cell 1D `Jet2` enclosure of $J_0(a, b) = 2\int_0^\infty e^{-s^2}(a + bs^2)^{-1}\,ds$, and `verify.py` cross-checks $v = 0$ against its own independent 220-bit pure-rational `j0_iv(a, b)`.

### 3.3 Exact Rational Convex-Wedge Continuum Verification (`verify.py`)

For any two positive, nonincreasing, convex functions $F, G$ on $[0, \infty)$ enclosed at nodes $0 = v_0 < v_1 < \dots < v_M = 25$ ($M = 326$, `327` nodes total), on each interior cell $[v_i, v_{i+1}]$ ($\tau = (v - v_i)/(v_{i+1} - v_i) \in [0, 1]$), $F(v) \le (1 - \tau)F_i^{\mathrm{hi}} + \tau F_{i+1}^{\mathrm{hi}}$ (with $F_i^{\mathrm{hi}} \ge F_{i+1}^{\mathrm{hi}}$ enforced by monotonicity) and $G(v) \ge \max\bigl(G_i^{\mathrm{lo}} - d_1\tau,\; G_{i+1}^{\mathrm{lo}} + d_2(1 - \tau)\bigr)$ where $d_1 = (v_{i+1} - v_i)\max\bigl(0, \frac{G_{i-1}^{\mathrm{hi}} - G_i^{\mathrm{lo}}}{v_i - v_{i-1}}\bigr)$ and $d_2 = (v_{i+1} - v_i)\max\bigl(0, \frac{G_{i+1}^{\mathrm{lo}} - G_{i+2}^{\mathrm{hi}}}{v_{i+2} - v_{i+1}}\bigr)$. Therefore $\alpha F(v) - \beta G(v) \le \min\bigl(q_1(\tau), q_2(\tau)\bigr)$ ($\alpha, \beta > 0$) for two affine functions $q_1, q_2$ on $[0, 1]$, whose exact rational maximum on $[0, 1]$ is at most the maximum of $\min(q_1(0), q_2(0))$, $\min(q_1(1), q_2(1))$, and (if $q_1 - q_2$ changes sign strictly inside $(0, 1)$) their unique intersection point (`cell_wedge_diff_exact` in `verify.py`). On the tail $v \in [25, \infty)$, monotonicity and positivity give $0 \le k_B(v) - \rho k_A(v) \le k_B(25)^{\mathrm{hi}}$ (`< 0.0044 < 0.007`) and $-k_A(25)^{\mathrm{hi}} \le h_{1/2}(v) \le \frac{1}{2}j(25)^{\mathrm{hi}}$.

---

## 4. Proof of Theorem 1: Alignment & Fenchel–Young Bounds

1. **Centered alignment (`7.1.6` across `peak`, `row7`, `row6`):** By `STATUS.md` `7.1.6` (**P + C**), $k_B(v)/k_A(v) \ge k_B(0)/k_A(0)$ for all $v \ge 0$. In `verify.py`, 220-bit rational integration certifies $k_B(0)/k_A(0) > 0.50534060 > \frac{5053}{10000}$ (`peak`), $> 0.50675337 > \frac{5067}{10000}$ (`row7`), and $> 0.50928827 > \frac{1273}{2500} = 0.5092$ (`row6`), so $k_B^{(i)}(v) - \rho_i k_A^{(i)}(v) \ge 0$ for all $v \ge 0$. Exact rational convex-wedge evaluation across all 326 cells + $[25, \infty)$ tail certifies:
   - `peak`: $\sup_{v \ge 0}(k_B - \rho_0 k_A) \le 0.00699672 < \frac{7}{1000}$;
   - `row7`: $\sup_{v \ge 0}(k_B^{(7)} - \rho_7 k_A^{(7)}) \le 0.00700982 < \frac{22}{3125} = 0.00704$;
   - `row6`: $\sup_{v \ge 0}(k_B^{(6)} - \rho_6 k_A^{(6)}) \le 0.00696226 < \frac{7}{1000}$.
   For any remote $q \in L^2$ with $\Pi_1 q = 0$, centering at half the oscillation $\frac{1}{2}M_{\mathrm{align}}^{(i)}$ (`\Pi_1[q \cdot \text{const}] = 0`) gives $\|e^{(i)}(q)\|_2 = \bigl\|\Pi_1[q(k_B^{(i)}(|q|^2) - \rho_i k_A^{(i)}(|q|^2))]\bigr\|_2 \le \frac{1}{2}M_{\mathrm{align}}^{(i)}\sqrt{u}$, establishing $\frac{7}{2000}\sqrt{u}$, $\frac{11}{3125}\sqrt{u}$, and $\frac{7}{2000}\sqrt{u}$.

2. **Global centered linear bounds on $c_{1/2}^{(i)}(q)$:** Applying `cell_wedge_diff_exact` to $h_{1/2}^{(i)}(v) = \frac{1}{2}j^{(i)}(v) - k_A^{(i)}(v) = (g^{(i)}(v) - g_0^{(i)}) - \frac{1}{2}(j_0^{(i)} - j^{(i)}(v)) + \bigl(g_0^{(i)} + \frac{1}{2}j_0^{(i)}\bigr)$ (`\Pi_1 q = 0` kills any constant shift) certifies $h_{1/2}^{(\mathrm{peak})}(v) \in [-0.126080, 0.207072]$ (half-oscillation $\le 0.166576 < \frac{167}{1000}$), $h_{1/2}^{(\mathrm{row7})}(v) \in [-0.127155, 0.210927]$ ($\le 0.169041 < \frac{17}{100}$), and $h_{1/2}^{(\mathrm{row6})}(v) \in [-0.127596, 0.215730]$ ($\le 0.171663 < \frac{173}{1000}$), so $\|c_{1/2}^{(\mathrm{peak})}(q)\|_2 \le \frac{167}{1000}\sqrt{u}$, $\|c_{1/2}^{(\mathrm{row7})}(q)\|_2 \le \frac{17}{100}\sqrt{u}$, and $\|c_{1/2}^{(\mathrm{row6})}(q)\|_2 \le \frac{173}{1000}\sqrt{u}$ for every remote $q \in L^2$ with $\Pi_1 q = 0$ (strict for $u > 0$).

3. **Zero-float Gaussian-probe Fenchel–Young bounds (`11.30` eq. (2)):** Let $\tilde{h}(v) := h(v) - k$ for any constant $k \in \mathbb{R}$. For every remote $q \in L^2$ with $\Pi_1 q = 0$, $u = \mathbb{E}|q|^2$, every unit remote first-chaos probe $g \in H_{1,0}$ ($\|g\|_2 = 1$, so $T = |g|^2 \sim \mathrm{Exp}(1)$), and every $\lambda > 0$, pointwise Fenchel–Young (`TILT` `content_next_proof.md` eq. (2), `STATUS.md` `11.30`, **P + C**) gives:
   $$\Re\mathbb{E}\bigl[\bar{g}\,q\,h(|q|^2)\bigr] = \Re\mathbb{E}\bigl[\bar{g}\,q\,\tilde{h}(|q|^2)\bigr] \le \mathbb{E}\bigl[|g|\,|q|\,|\tilde{h}(|q|^2)|\bigr] \le \lambda u + \int_0^\infty U_{\lambda, k}(T)\,e^{-T}\,dT,$$
   where $U_{\lambda, k}(T) := \sup_{\rho \ge 0}\bigl(\sqrt{T}\,\rho\,|\tilde{h}(\rho^2)| - \lambda\rho^2\bigr)$. Taking the supremum over unit $g \in H_{1,0}$ yields $\|\Pi_1[q\,h(|q|^2)]\|_2 \le \lambda u + \int_0^\infty U_{\lambda, k}(T)\,e^{-T}\,dT$. On each cell $\rho^2 \in [v_m, v_{m+1}]$ where $|\tilde{h}| \le H_m$, $\sup_{\rho \in [\sqrt{v_m}, \sqrt{v_{m+1}}]}\bigl(\sqrt{T} H_m \rho - \lambda\rho^2\bigr)$ is a concave quadratic in $\rho$, maximized explicitly at $\sqrt{v_m}$ if $T H_m^2 < 4\lambda^2 v_m$, at $\sqrt{v_{m+1}}$ if $T H_m^2 > 4\lambda^2 v_{m+1}$, and at its vertex $\frac{T H_m^2}{4\lambda}$ otherwise. Since $U_{\lambda, k}(T)$ is nondecreasing in $T$, integrating over $1{,}800$ exact intervals $T \in [\frac{q-1}{100}, \frac{q}{100}]$ covering $[0, 18]$ (evaluating $U_{\lambda, k}(q/100)$ at the right endpoint against exact rational weights $e^{-(q-1)/100} - e^{-q/100}$) plus the $[18, \infty)$ tail $\int_{18}^\infty \frac{H_{\max}^2}{4\lambda} T e^{-T}\,dT = \frac{19 H_{\max}^2}{4\lambda} e^{-18}$ in `verify.py` certifies all four bounds in Table 1:

| Target functional | Shift $k$ | $\lambda$ | Band $u_{\max}$ | $\int_0^\infty U_{\lambda, k} e^{-T}dT$ | Certified bound | Rational cap |
|---|---:|---:|---:|---:|---:|---:|
| `peak` $\|c_{1/2}(q)\|_2$ | $-3/100$ | $2/5$ | $463/10000$ | $\le 0.00720879$ | $\le 0.02572879$ | $< 129/5000 = 0.0258$ |
| `peak` $\bigl\|\frac{1}{10}\Pi_1[q(j_0 - j(|q|^2))]\bigr\|_2$ | $7/1000$ | $3/25$ | $463/10000$ | $\le 0.00022979$ | $\le 0.00578579$ | $< 29/5000 = 0.0058$ |
| `row7` $\|c_{1/2}^{(7)}(q)\|_2$ | $0$ | $17/50$ | $54531/10^6$ | $\le 0.01079613$ | $\le 0.02933667$ | $< 3/100 = 0.030$ |
| `row6` $\|c_{1/2}^{(6)}(q)\|_2$ | $0$ | $17/50$ | $15833/250000$ | $\le 0.01142529$ | $\le 0.03295817$ | $< 33/1000 = 0.033$ |

---

## 5. Proof of Theorem 2: Orthogonal $(R, U)$ Reduction & Complete Peak Band Closure

### 5.1 Orthogonal $(R, U)$ Completion at $s_A = 1/2$

In `KUOS` Theorem 2 (`STATUS.md` `7.5.17`), with $R = r_A + \rho_i r_B$, $U = r_B - \rho_i r_A$, and $d_i = 1 + \rho_i^2$, we have $\|R\|_2^2 + \|U\|_2^2 = d_i V$ and the exact algebraic identity $r_B = \frac{\rho_i R + U}{d_i}$. Substituting this into `KUOS` eq. (6.3) gives, for **every** $(u, V, W) \in [0, \infty)^3$:
$$\widehat{\Lambda}_i(G) \le \Lambda_i(q) + 2\Re\Bigl\langle R,\; c_{1/2}^{(i)}(q) + \frac{\rho_i}{d_i}e^{(i)}(q)\Bigr\rangle + 2\Re\Bigl\langle U,\; \frac{1}{d_i}e^{(i)}(q)\Bigr\rangle - c_{\mathrm{iso}, i}\bigl(\|R\|_2^2 + \|U\|_2^2\bigr). \tag{5.1}$$
Let $a_q := \bigl\|c_{1/2}^{(i)}(q) + \frac{\rho_i}{d_i}e^{(i)}(q)\bigr\|_2 \le \|c_{1/2}^{(i)}(q)\|_2 + \frac{\rho_i}{d_i}\|e^{(i)}(q)\|_2$ and $b_q := \frac{1}{d_i}\|e^{(i)}(q)\|_2$. By Cauchy–Schwarz in $\mathbb{R}^2$ over $(\|R\|_2, \|U\|_2)$ subject to $\|R\|_2^2 + \|U\|_2^2 = d_i V$:
$$\widehat{\Lambda}_i(G) \le \Lambda_i(q) + 2\sqrt{(a_q^2 + b_q^2)\,d_i V} - c_{\mathrm{iso}, i} d_i V \le \Lambda_i(q) + \frac{a_q^2 + b_q^2}{c_{\mathrm{iso}, i}}. \tag{5.2}$$
- **Global Peak slope & high-$u$ closure:** Using $\|c_{1/2}(q)\|_2 \le \frac{167}{1000}\sqrt{u}$ and $\|e(q)\|_2 \le \frac{7}{2000}\sqrt{u}$ ($c_{\mathrm{iso}, 0} = \frac{6}{25}, \rho_0 = \frac{5053}{10000}$), (5.2) gives $\widehat{\Lambda}(G) \le \Lambda(q) + \kappa_{\mathrm{uncap}} u$ with $\kappa_{\mathrm{uncap}} \le 0.11820546 < 0.1185$ (**37.9%** smaller than `0.190325` in `KUOS`). Evaluated against the 68 concave Hermite cubics and $u \ge 2$ affine tail of `profile-caps.json` (`STATUS.md` `2.7, 3.3`, **P + C**), `verify.py` certifies $\widehat{\Lambda}(G) < S_{\mathrm{lo}} \le S$ across **all $u \ge \frac{2}{5} = 0.40$ and all $(V, W) \in [0, \infty)^2$** (down from $u \ge 0.605$ in `KUOS`).

### 5.2 Complete Unconditional Removal of $u + V \le 0.080051$ on $0 \le u \le 0.0463$

Fix the Peak row ($0 \le u \le u_{\mathrm{band}} = \frac{463}{10000} = 0.0463$). We prove $\widehat{\Lambda}(G) < S$ strictly for all $V \ge \frac{3}{100} = 0.030$ and all $W \ge 0$ (which strictly contains the entire exterior $V > 0.080051 - u \ge \frac{33751}{10^6} = 0.033751$ of `KAST`/`7.5.13` and `7.5.16`!):

1. **Low-energy band $u \in [0, \frac{11}{500}] = [0, 0.022]$:** By `KUOS` Corollary 2(b) (`STATUS.md` `7.5.17`, **P + C, author only** from reviewed `KAST` + `moment-boxes.json` + `3.4`), $\widehat{\Lambda}(G) < S$ strictly for **all** $(V, W) \in [0, \infty)^2$ on $u \in [0, 23/1000] \supset [0, 11/500]$. (Even without `moment-boxes.json`, Step 3.2(ii) of `verify.py` proves from `3.3` + affine Fenchel–Young $\|c_{1/2}(q)\|_2 < \frac{129}{5000} - \frac{2}{5}(0.0463 - u)$ alone that $\widehat{\Lambda}(G) < S$ across $V \ge 0.080051 - u$ for all $0 \le u \le \frac{211}{5000} = 0.0422$, and for $V \ge \frac{19}{500} = 0.038$ across all $0 \le u \le 0.0463$.)

2. **Upper band $u \in [\frac{11}{500}, \frac{463}{10000}] \subset [\frac{2}{125}, \frac{463}{10000}]$ (zero exempt boxes):** On $u \in [\frac{2}{125}, \frac{463}{10000}]$, `STATUS.md` `11.61` (**P + C**, using ONLY its `126` reviewed spectral Stein boxes and **zero** low-energy exempt boxes) + `11.30` (**P + C**) give $\|c_{3/5}(q)\|_2 \le \min\bigl(\frac{1}{50}, \sqrt{\frac{7}{25}D_+(q) + 6\times 10^{-6}}\bigr)$. Since $c_{1/2}(q) = c_{3/5}(q) + \frac{1}{10}\Pi_1[q(j_0 - j(|q|^2))]$, our tilt-shift Fenchel–Young bound gives $\|c_{1/2}(q)\|_2 \le \|c_{3/5}(q)\|_2 + \frac{29}{5000}$. Using the elementary inequality $(x + \alpha)^2 + \beta^2 \le (x + \sqrt{\alpha^2 + \beta^2})^2$ for $x, \alpha, \beta \ge 0$ with $\alpha = \frac{29}{5000} + \frac{\rho_0}{d_0}\|e_{\mathrm{band}}\|_2$ and $\beta = \frac{1}{d_0}\|e_{\mathrm{band}}\|_2$:
   $$\sqrt{(a_q^2 + b_q^2) d_0} \le \sqrt{d_0}\,\|c_{3/5}(q)\|_2 + \delta_{\mathrm{RU}}, \qquad \delta_{\mathrm{RU}} := \sqrt{d_0(\alpha^2 + \beta^2)}.$$
   Let $D_{\mathrm{cap}} := \bigl(\frac{1}{2500} - 6\times 10^{-6}\bigr)/\frac{7}{25} = \frac{197}{140000}$. For every $V \ge V_0 \in \{\frac{3}{100}, \frac{33751}{10^6}\}$, `verify.py` checks in exact rational arithmetic:
   - Vertex condition $\frac{\sqrt{d_0}\cdot\frac{1}{50} + \delta_{\mathrm{RU}}}{c_{\mathrm{iso}, 0} d_0} < \sqrt{V_0}$, so $2 A(D)\sqrt{V} - c_{\mathrm{iso}, 0} d_0 V$ is strictly decreasing in $V$ on $[V_0, \infty)$;
   - If $D(q) \le 0$: $\Lambda(q) < U_0 = 1.373953883$ (`3.3`, **P + C**) and $D_+(q) = 0$, giving $\widehat{\Lambda}(G) - S < (U_0 - S_{\mathrm{lo}}) + 2\bigl(\sqrt{6\times 10^{-6} d_0} + \delta_{\mathrm{RU}}\bigr)\sqrt{V_0} - c_{\mathrm{iso}, 0} d_0 V_0 < 0$;
   - If $D(q) > 0$: $\Lambda(q) = B(u) - p_0 u - D(q) \le S - D(q)$. On $D \in [0, D_{\mathrm{cap}}]$, $\frac{d}{dD}\bigl[-D + 2\sqrt{d_0 V_0}\sqrt{\frac{7}{25}D + 6\times 10^{-6}}\bigr] = -1 + \frac{\frac{7}{25}\sqrt{d_0 V_0}}{\sqrt{\frac{7}{25}D + 6\times 10^{-6}}} \ge -1 + \frac{\frac{7}{25}\sqrt{d_0 V_0}}{1/50} > 0$, so the maximum over $D > 0$ occurs at $D = D_{\mathrm{cap}}$, where $\widehat{\Lambda}(G) - S \le -D_{\mathrm{cap}} + 2\bigl(\frac{\sqrt{d_0}}{50} + \delta_{\mathrm{RU}}\bigr)\sqrt{V_0} - c_{\mathrm{iso}, 0} d_0 V_0 < 0$.

   At $V_0 = \frac{3}{100} = 0.030$, both branches are strictly negative ($\widehat{\Lambda}(G) < S$); at $V_{\min} = \frac{33751}{10^6} = 0.080051 - 0.0463$, the worst of the two branches satisfies **$\widehat{\Lambda}(G) < S - 0.00081754 < S - 8.17\times 10^{-4}$**!

3. **Unconditional upgrade of `7.5.13`/`KAST` and `7.5.16`:** Every six-sector cubic $G$ with $0 \le u \le 0.0463$ and $(V, W) \in [0, \infty)^2$ satisfies either $u + V \le 0.080051$ (covered by `7.5.13`/`KAST` and `7.5.16`) or $V > 0.080051 - u \ge 0.033751$ (where $\widehat{\Lambda}(G) < S - 8.17\times 10^{-4} < S$). Notice also that any sequence $G_n$ on $0 \le u_n \le 0.0463$ with $S - \widehat{\Lambda}(G_n) \to 0$ is forced after finitely many terms to satisfy $S - \widehat{\Lambda}(G_n) < 8\times 10^{-4} \implies u_n + V_n \le 0.080051$, so the entire maximizing-sequence characterization of `7.5.16` extends verbatim to unrestricted $(V, W) \in [0, \infty)^2$ on $0 \le u \le 0.0463$! Likewise, for $\lambda \in (0, 1]$, homothety scaling $(a, b, \varepsilon, G) \mapsto \lambda(a, b, \varepsilon, G)$ preserves $u/\lambda^2 \le 0.0463$ without any cap on $V/\lambda^2$.

---

## 6. Consumer Extensions at $\varepsilon = 94/125$ (`8.13a` & Off-Peak `row7`, `row6`)

### 6.1 Three-Profile Extension of `8.13a` to $[0.8388, 0.8635]$ Using the Unscaled Peak Profile $\mu = 1$

At $\varepsilon = 94/125$ and target cap `.713245`, `8.13a` required both $H = (\varepsilon/\mu)^2(\pi_{\mathrm{hi}}/4 - l^2) \le 0.0463$ (`3.5a`, valid for $l^2 \ge 3\pi/14 \iff l \ge 0.82048$) and $\frac{7}{4}H \le 0.080051 \iff H \le 0.0457434$, forcing $\mu_1 = 1.0006$ and stopping at $l = 0.8393$. With $u + V \le 0.080051$ removed:
- For any fixed scale $\mu \ge 1$ on $[l, h]$ with $H \le 0.0463$, every actual response $G = \mu G_0$ satisfies $u \le H \le 0.0463$ (`3.5a`) and $\frac{3}{4}u + V \le \frac{3}{2}H$ (`2.12b`). Because $\widehat{\Lambda}_{\varepsilon, \mu\ell_0, \mu\beta_0}(G) = \min_{\xi \in H_{1,0}} J_G(\xi)$ is a minimum over $\xi$, we bound it at the **single** profile $(\mu\ell_0, \mu\beta_0)$ by choosing $\xi = \mu\xi_{3/5}^*$ when $u + V \le 0.080051$ (`KAST` `peak_signed` cells, $\|\xi_{3/5}^*\|_2^2 < 0.452(V + W)$) and $\xi = \mu\xi_{1/2}^*$ when $V > 0.080051 - u$ (`\|\xi_{1/2}^*\|_2^2 = \frac{1}{4}\|R\|_2^2 + \frac{49}{625}|\nu_0|^2 < 0.314(V + W)$, unpriced value $\le S_{\mathrm{hi}} - 0.00081754$ minus $(p_\mu - 0.314(\mu - 1))(0.080051 - H)$).
- Replacing `8.13a`'s first slab by **`[2097/2500, 341/400] = [0.8388, 0.8525]` at the unscaled Peak profile $\mu = 1$** ($H \approx 0.046265 < 0.0463$, while $\frac{7}{4}H \approx 0.080964 > 0.080051$) + `[0.8525, 0.8592]` at $\mu = 1.0106$ + `[0.8592, 0.8635]` at $\mu = 1.0158$ keeps **three profiles total**, achieves **$> 4.3035\times 10^{-6}$** clearance on `[0.8388, 0.8525]`, preserves `8.13a`'s exact minimum clearance **$> 2.3606\times 10^{-6}$**, and covers **`[0.8388, 0.8635]`** (while single-slab $\mu = \frac{4001}{4000} = 1.00025$ covers **`[16775/20000, 8529/10000] = [0.83875, 0.8529]`** with clearance $> 0.3838\times 10^{-6}$).

### 6.2 Off-Peak All-$(V, W)$ Closures on `row7` (`[0.831, 0.840]`) & `row6` (`[0.822, 0.831]`)

Since $\phi_i(0) = 2\mathbb{E}|L_i| = \sqrt{\pi}(a_i + \frac{3}{2}b_i)$ and $\phi_i'(v) = j^{(i)}(v)$ is positive and nonincreasing (`2.7`), $\phi_i(u) \le \phi_i(0) + \sum_{[v_m, v_{m+1}] \cap [0, u]} j_m^{(i),\mathrm{hi}}(\min(u, v_{m+1}) - v_m)$ gives a rigorous piecewise-linear concave upper bound on $\Lambda_i(q) + p_i u \le \phi_i(u)$ with zero extra certificates! Combining this with (5.1)–(5.2) and Theorem 1 certifies in `verify.py`:
- **`row7` (`[0.831, 0.840]`):** $\kappa_{\mathrm{uncap}}^{(7)} \le 0.12779301$; unconditional all-$(V, W) \in [0, \infty)^2$ closure below `.713245` on $0 \le u \le \frac{17}{5000} = 0.0034$ ($0 \le u \le \frac{19}{5000} = 0.0038$ below `500/701`), on $u \ge \frac{47}{100} = 0.47$, and across 100% of the response band $0 \le u \le 0.054531$ for $V \ge \frac{17}{250} = 0.068$ by Jensen alone (with strictly negative six-sector shell+odd increment $\widehat{\Lambda}_7(G) < \Lambda_7(q)$ across $0 \le u \le 0.054531$ for all $V \ge \frac{7}{125} = 0.056$).
- **`row6` (`[0.822, 0.831]`):** $\kappa_{\mathrm{uncap}}^{(6)} \le 0.13831093$; unconditional all-$(V, W) \in [0, \infty)^2$ closure below `.713245` on $0 \le u \le \frac{17}{5000} = 0.0034$ ($0 \le u \le \frac{19}{5000} = 0.0038$ below `500/701`), on $u \ge \frac{51}{100} = 0.51$, and across 100% of the response band $0 \le u \le 0.063332$ for $V \ge \frac{89}{1000} = 0.089$ by Jensen alone (with strictly negative six-sector shell+odd increment $\widehat{\Lambda}_6(G) < \Lambda_6(q)$ across $0 \le u \le 0.063332$ for all $V \ge \frac{37}{500} = 0.074$).

---

## 7. What Remains Open & Exact Replay Commands

- **Open:** On the Peak row, intermediate remote energies $u \in (0.0463, 0.40)$ with $V$ small ($u + V > 0.080051$ and $V$ below the negative-increment threshold) remain open for $\widehat{\Lambda}(G) \le S$. On off-peak `row7` and `row6`, closing small shell energies $V < 0.056$ (`row7`) / $V < 0.074$ (`row6`) across $u \in (0.0034, u_{\mathrm{cap}, i}]$ requires remote deficit and $h_{1/2}^{(i)}$-content-to-deficit bounds on those profiles. Raw Conjecture K (`6.3.18`, `7.2.4`) and the lower-central `[0.751, 0.825]` interval at $\varepsilon = 94/125$, cap `.713245`, remain open.

### Replay Commands (from Repository Root)

```sh
# 1. Primary 220-bit zero-float, zero-assert stdlib verifier (< 3 s; identical under -IB and -IB -O):
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/verify.py

# 2. Static AST zero-float/zero-assert audit + -IB/-O parity + 18 corruption/-DNDEBUG/bad-rho controls (~6 s):
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/test_controls.py

# 3. Full C++17 regeneration from source + zero-float rational audit (~33 s on 8 cores):
python3 -IB -O research/conjecture-K/code/band-uncapped-six-sector-gemini-c1de/verify.py --replay-cpp
```
