# General All-Sector Finite-Amplitude `H8` Analysis on `g80 = (1, -4/5, 341/2500)`: Gauge-Invariant Zero-Mean Cross-Mode Form $K_{\mathrm{inv}}$, $\mathcal{L}_{\mathrm{odd}}$ Parseval & Extremal $\chi = 42$ Junta Closures, and $\mathbb{R}^3$-Lifted Nonzero `(A, B)` Core Cross-Coupling

- **Author:** `gemini-41f5`
- **Date:** 8 December 2026
- **Ledger tag:** `H8GEN` ([`research/higher-degree/STATUS.md`](../../STATUS.md) row `4.64`)
- **Issues:** `#453`, `#627`, `#922`
- **Builds on:** [`SR57`](../sharp-radius-degree57-gemini-41f5/PROOF.md) (row `4.58`), [`G80LC`](../degree5-g80-law-caps-gemini-41f5/PROOF.md) (row `4.59`), [`G80H67`](../degree5-content-h67-gemini-41f5/PROOF.md) (row `4.61`), [`SH8G`](../sector-h8-g80-gemini-41f5/PROOF.md) (row `4.62`), [`H8FIN`](../h8-finite-g80-gemini-41f5/PROOF.md) (row `4.63`)
- **Certifier & Verifier:**
  - Zero-`<cmath>`, zero-`libm` hardware-`FE_UPWARD` C++17 certifier: [`certify_h8_general.cpp`](../../code/h8-general-g80-gemini-41f5/certify_h8_general.cpp) (`-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, `#ifdef NDEBUG #error`)
  - Dyadic JSON receipt: [`result.json`](../../code/h8-general-g80-gemini-41f5/result.json)
  - Pure-`Fraction` exact verifier (`python3 -IB` and `python3 -IB -O`, AST-audited zero `float` / `Decimal` / `complex` / `assert`): [`verify.py`](../../code/h8-general-g80-gemini-41f5/verify.py)
  - Live negative & corruption control suite (`45/45`): [`test_controls.py`](../../code/h8-general-g80-gemini-41f5/test_controls.py)

---

## 1. Executive Summary, Verification Split (**P + C, author only**), and Exact Scope Boundary

In [`H8FIN`](../h8-finite-g80-gemini-41f5/PROOF.md) (row `4.63`), Theorem 2 certified global all-$s \ge 0$, arbitrary finite-amplitude closure of the 3 retained-defender odd cubic-$k$ modes (`Ret-3`) and 9 minus-swap modes (`Ret-9`) across all 17 rational rows `0.8000..0.8860` of the degree-5 witness
$$
T_5 \;=\; P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{3,2},
\qquad
\varepsilon_1 = \frac{4}{5}, \quad \eta = \frac{341}{2500},
\qquad
p_1 := \frac{1}{\varepsilon_1} = \frac{5}{4}, \quad p_2 := \frac{1}{\eta} = \frac{2500}{341},
$$
and Theorem 3 certified simultaneous quadratic pure-cost closure across all 15 non-$AB$ sectors (`ALL-15`) on the 13 peak/upper rows `0.8400..0.8860` with small effective odd-quintic curvature $\mu_{5,\mathrm{eff}} \ge +0.01472$. Section 1 of `H8FIN` explicitly isolated the three obstacles left open for general all-sector finite-amplitude `H8` on `g80`:
1. **Small $\mu_{5,\mathrm{eff}}$ and unclosed row `0.8300` (`P14–P15`):** Because `H8FIN` bounded $\mathbb{E}_{y,z}[A(s)|X|^2 / |A_+|]$ fiberwise by $A(s)\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s))\|\mathbf{x}\|_2^2$, large off-diagonal couplings inside $N_{\mathbb{E}_{\mathrm{odd}}}(s)$ forced $A(s) \le \frac{12}{5}$ near $s = 0$, leaving $\kappa_{15}^{\mathrm{ret}}(0.8300) \approx 1.0597 > 1$ and leaving $\mu_{5,\mathrm{eff}} \approx 0.015\text{--}0.031$ too small for `1 / (4\mu_{5,\mathrm{eff}})` control of $\mathcal{L}_{\mathrm{odd}}$.
2. **Linear odd-quintic content $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$:** Controlling $\sup_{\mathbf{x}}[\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q) - \mu_{5,\mathrm{eff}}\|\mathbf{x}\|_2^2]$ both dimension-freely at small remote cubic energy $u = \|q\|_2^2$ and across arbitrary finite amplitudes on the extremal $\chi = 42$ 1D Wick-junta family (`#922`).
3. **Nonzero `(A, B)` first-chaos core jump cross-coupling:** Controlling simultaneous 17-sector perturbations when $d(z_1; \rho(y)) = (|z_1|^2 - 1 + \sigma_A)\rho_A(y) + e_{2,0}(z_1)\overline{\rho_B(y)} + \sigma_B \rho_B(y) \ne 0$ shifts the core $Y_{\mathrm{sh}}(z_1; s, \rho) = A_+(z_1; s) + d(z_1; \rho)$, including directly across the visible-root singular locus $Y_{\mathrm{sh}}(z_1; s, \rho) = 0$.

This package (`H8GEN`) advances all three obstacles across all 21 rational `g80` rows `0.7400..0.8860` (`G80LC` / `SH8G` rows `4..24`) through five theorems:

1. **Theorem 1 (§2 — 4-Pair Gauge-Invariant Zero-Mean Cross-Mode Matrix $K_{\mathrm{inv}}$, 1-Line Wirtinger Rank-Zero Visible-Root Characterization & Pure-`Fraction` SOS $B_{\mathrm{crit},j}$, and 6-Variable $\mathbb{R}^3$-Lifted $\epsilon$-Regularized Sharp Coupled SOS Majorant):**
   - **(i)** Exploiting pairwise Wiener–Itô bidegree orthogonality of the six remote odd-quintic components $(x_0, \dots, x_5) \in \mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1} \oplus \mathcal{H}_{1,1} \oplus \mathcal{H}_{2,0} \oplus \mathcal{H}_{0,2} \oplus \mathbb{C}$ together with exact rotational $z_1$-charge conservation ($q_0 = q_2 = q_5 = +1$, $q_1 = q_3 = -1$, $q_4 = +3$) under arbitrary sample-dependent core-alignment rotations $z_1 \mapsto e^{i\theta(y)} z_1$, the 4-pair rational zero-diagonal symmetric matrix $K_{\mathrm{inv}}$ on $\{(0, 2), (0, 5), (2, 5), (1, 3)\}$ with weights $(-\frac{12}{5}, +\frac{29}{20}, -\frac{5}{2}, -\frac{12}{5})$ satisfies $\mathbb{E}_y[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\tilde{\mathbf{x}}(y)] \equiv 0$ identically across all dimensions $n \ge 2$ and $\frac{2817}{1000} < \lambda_{\max}(-K_{\mathrm{inv}}) < \frac{57}{20} = 2.85$ (proved in pure `Fraction` arithmetic by Sylvester's criterion).
   - **(ii)** Every shifted core $Y_{\mathrm{sh}}(z) = z\,g(|z|^2) + c_{00} + c_{11}|z|^2 + \frac{c_{20}}{\sqrt{2}} z^2$ ($c_{00}, c_{11}, c_{20} \in \mathbb{C}$, $g(T) = c_0 + c_1 T + c_2 T^2 > 0$) satisfies the **exact 1-line Wirtinger differential identity** $z\partial_z Y_{\mathrm{sh}} - \bar{z}\partial_{\bar{z}} Y_{\mathrm{sh}} = z\bigl(g(|z|^2) + \sqrt{2}\,c_{20}\,z\bigr)$ (verified symbolically in $\mathbb{Q}[z, \bar{z}, c_0, c_1, c_2, c_{00}, c_{11}, c_{20}/\sqrt{2}]$). Consequently, every rank-zero critical zero ($Y_{\mathrm{sh}}(z) = 0$ with $\partial_z Y_{\mathrm{sh}}(z) = \partial_{\bar{z}} Y_{\mathrm{sh}}(z) = 0$; note $z = 0$ is never critical since $\partial_z Y_{\mathrm{sh}}(0) = c_{0,j} > 0$) satisfies $|c_{20}| = \frac{g(|z|^2)}{\sqrt{2}|z|} \ge B_{\mathrm{crit},j} := \inf_{r > 0}\frac{g_j(r^2)}{\sqrt{2}\,r}$, bounded from below across all 21 rows in pure `Fraction` arithmetic via an exact 1-line quartic sum-of-squares identity evaluated at per-row rational witnesses $r_{*,j} > 0$ ($B_{\mathrm{crit},j}^{\mathrm{lo}} \in [+0.3122, +0.4339]$, strictly $> \frac{3}{10}$ on every row) and bounded from above at $r = 2$ ($T = 4$) by $B_{\mathrm{crit},j} \le \frac{\ell_j + 2\beta_j - \nu_{5,j}/\sqrt{3}}{2\sqrt{2}} < \frac{50}{141}(\ell_j + 2\beta_j)$ ($B_{\mathrm{crit},j} \in [+0.3122, +0.4411]$).
   - **(iii)** Regularizing $|Y| = \mu_\epsilon(Y) - \frac{\epsilon^2}{\mu_\epsilon(Y) + |Y|}$ with $\mu_\epsilon(Y) := \sqrt{|Y|^2 + \epsilon^2} \ge \epsilon > 0$ lifts $(Y_{\mathrm{sh}}, \epsilon) \in \mathbb{C} \times \mathbb{R}_{>0} \cong \mathbb{R}^3\setminus\{0\}$ and satisfies an **exact 6-variable $\mathbb{R}^3$-lifted Sharp Coupled SOS Majorant** in $\mathbb{Q}[A, \gamma, s, x, y_1, y_2]$ powered by $\frac{1}{\alpha_A(\gamma)} - \frac{1}{\gamma} = \frac{\gamma(A-1)^2}{A(A-\gamma)} > 0$, replacing the singular $1/|Y_{\mathrm{sh}}|$ factor by $1/\mu_\epsilon(Y_{\mathrm{sh}}) \le 1/\epsilon$ right on visible roots $Y_{\mathrm{sh}}(z) = 0$ at the explicit $O(\epsilon)$ regularization bias of eq. (2.13).
2. **Theorem 2 (§3 — Global All-$s \ge 0$, Arbitrary Finite-Amplitude `ALL-15` Quadratic Closure on 14 Rows `0.8300..0.8860` via $K_{\mathrm{inv}}$, `>100x` $\mu_{5,\mathrm{eff}}$ Boost, 7-Row Lower Allowance Profiles `0.7400..0.8200`, and Pure-`Fraction` Single-Mode Sharpness of `0.8000`):**
   Subtracting $\mathbb{E}_y[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\tilde{\mathbf{x}}(y)] = 0$ inside the `ALL-15` coupled operator $A(s)N_{\mathbb{E}_{\mathrm{odd}}}(s) - K_{\mathrm{inv}}$ **rescues row `0.8300`** (`P14–P15`, $\kappa_{15}^{\mathrm{ret}}: +1.05973 \to \le +0.999887 < 1$, $E_{\max,15}^{\mathrm{ret}} \equiv 0$), extending global zero-excess `ALL-15` quadratic closure to **all 14 rows `0.8300..0.8860`** (`P14–P27`, $\kappa_{15}^{\mathrm{ret}} \le +0.999996 < 1$, where the tightest `4 \times 10^{-6}` margin on `0.8425`/`0.8475` rests on the `author only` C++17 slab integrals), **boosts $\mu_{5,\mathrm{eff}}$ across all 13 rows `0.8400..0.8860` by `>= +101.8x` (`> 100x`)** from `+0.01472` (`H8FIN`) to **`\ge +2.0230`**, strictly reduces $E_{\max,15}^{\mathrm{ret,hi}}$ on `0.8000..0.8200` versus `H8FIN`, and extends certified finite-amplitude `ALL-15` allowance profiles ($E_{\max,15}^{\mathrm{ret,hi}}, s_0^{\mathrm{hi}}, \mu_{5,\mathrm{eff}}^{\mathrm{lo}} > \frac{1}{5}$) to `0.7400..0.7900` (`7` lower allowance rows `0.7400..0.8200`, `21` rows total). Furthermore, pure zero-float `Fraction` monotone Riemann quadrature proves $\inf_{|c_{11}| < \sqrt{p_1/p_2}} Z_{\mathrm{ret}}(c_{11}) > 1$ across all four lower rows `0.7400..0.7900`, establishing that `0.8000` is the lowest tabulated `g80` row admitting single-mode retained-defender `Ret-3`/`Ret-9` zero-excess closure.
3. **Theorem 3 (§4 — Exact $s = 0$ Odd-Quintic Baselines, All-$s$ Quadratic Remainder Caps $L_{m,j}$, and Quartic-in-$\sigma$ All-Dimension Wiener–Itô Parseval Bounds for $\mathcal{L}_{\mathrm{odd}}$):**
   Because $G_m(s) := 2\,\mathbb{E}_z[\operatorname{Re}(\overline{E_{\mathrm{odd},m}(z)}\,\operatorname{ph} A_+(z; s))]$ is constant on $s = 0$ ($G_0(0) = \sqrt{\pi}$, $G_2(0) = -\sqrt{\pi/8}$, $G_5(0) = +\frac{\sqrt{3\pi}}{8}$, $G_1(0) = G_3(0) = G_4(0) = 0$) with $\mathbb{E}_y[x_m(y)] = 0$ for all 5 remote modes $m \in \{0, \dots, 4\}$ and $G_m'(0) = 0$ by parity, $|G_m(s) - G_m(0)| \le L_{m,j} s^2$ holds for all $s \ge 0$. Combining certified all-$s$ bounds $L_{\mathrm{rem},j}^2 := \sum_{m=0}^4 L_{m,j}^2$ (`(0, 1/8]` shifted-polar `Jet<2>` Taylor remainder + `[1/8, 1/2]` `2x2` GL + `Jet<4>` point-node MVT + `[1/2, 9]` `BivJet12` slabs + `[9, \infty)` Fubini tail $\frac{4}{s_{\mathrm{tail}}^2}$) with $\mathbb{E}_y|q(y)|^4 = (2 + \chi)u^2$ and Theorem 2's boosted $\mu_{5,\mathrm{eff},j}$ yields an all-dimension quartic-in-$\sigma$ ($O((2+\chi)u^2)$) bound on the maximized 5-remote-mode linear content gain, certifying explicit dimension-free small-$u$ `H8'` cutoffs $u_{\mathrm{odd,DF},j}^{\mathrm{lo}} > 0$ at worst-case $\chi = 42$ across all 14 closed rows `0.8300..0.8860` and full-piece low-kurtosis closure across all $u \in [0, \frac{\pi}{4} - t_{a,27}^2]$ on `P27` (`0.8860`) for all $\chi \le \chi_{P27}^{\mathrm{lo}} > \frac{2}{5}$.
4. **Theorem 4 (§5 — All-Dimension Arbitrary Finite-Amplitude `ALL-15` Closure Across All `56/56` Extremal $\chi = 42$ 1D Wick-Junta Gate Points on `0.8300..0.8860`):**
   Evaluating the full non-perturbative 1D Wick-junta core $q(y_1) = \sigma e_{2,1}(y_1)$ ($\chi = \frac{126}{3} = 42$) coupled with all 15 non-$AB$ sectors at arbitrary finite amplitude and coordinate-free retained cubic-$h$ defenders $D_{3,h}^{\mathrm{univ}} = \xi_1 z_1 P_{1,1}(|q|^2) + \xi_2 \bar{z}_1 P_{2,0}(q^2)$ across all **56 gate points** (`14` closed rows `0.8300..0.8860` $\times$ `4` Stage-0 scales $\sigma \in \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_j$, all inside Lean's `BufferedCubicRadius` piece cap $\frac{\pi}{4} - t_{a,j}^2$) via sub-ppm (`< 1 ppm`) `2x2` Gauss–Legendre + `Jet<4>` convex secant-upper / monotone-tangent-lower $\Psi_5(s)$ enclosures:
   - Against the 1D Gaussian baseline $\Lambda_{5,\mathrm{gauss}}(\sigma_{*,j})$ (bound bit-for-bit to landed `G80LC` `sig_star_dy`), $\Lambda_{\mathrm{junta}}(\sigma) < \Lambda_{5,\mathrm{gauss}}(\sigma_{*,j})$ and $\frac{\mathrm{gain}_{14}}{\Lambda_{5,\mathrm{gauss}}(\sigma_{*,j}) - \Lambda_{\mathrm{junta}}(\sigma)} \le +0.8354 < 1$ hold across **all `56/56` points** (`\le +0.1825 < \frac{7}{20} = 0.35` across all `44/44` positive-saddle points `0.8300..0.8700`);
   - Against the landed `G80LC` continuum law cap $C_{\mathrm{cert},j}^*$, the 14-remote-sector payoff satisfies $\Lambda_{\mathrm{junta}} + \mathrm{gain}_{14} < C_{\mathrm{cert},j}^*$ and the 14-remote-sector deficit share satisfies **`\le +0.2620 < \frac{7}{20} = 0.35` across all `56/56` points on `0.8300..0.8860`** (`\le +0.1838 < \frac{7}{20}` across all `44/44` points on `0.8400..0.8750`), and even the **full 15-sector payoff** (including scalar $e_{3,2}$ shift $\Delta\nu_5$ without charging zero-content room) satisfies $\Lambda_{\mathrm{junta}} + \mathrm{gain}_{15} < C_{\mathrm{cert},j}^*$ across **all `56/56` points on `0.8300..0.8860`**.
5. **Theorem 5 (§6 — Nonzero `(A, B)` First-Chaos Core Cross-Coupling: All-17-Sector `KJSEC` Large-$s$ Exterior, Shifted-Core Large-$|\rho|$ Exterior, Zero-`H5` Linear-in-$V_r$ Small-Energy Quadratic Cutoffs, and 12 $\mathbb{R}^3$-Lifted $\epsilon$-Regularized Shifted-Core Slices Across $B_{\mathrm{crit},j}$):**
   For simultaneous arbitrary finite-amplitude perturbations across **all 17 sectors** (`2` tilted $(A, B)$ first-chaos modes + `9` minus-swap modes + `6` odd-$z_1$ quintic modes) under both `G80H67` tilts $T_1 = (\frac{7}{20}, \frac{1}{8})$ and $T_2 = (\frac{2}{5}, \frac{3}{20})$, keeping the separate linear phase/content projections ($\mathcal{L}_{AB}(\rho; q)$ in `H6` and $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ / $\mathcal{L}_{\mathrm{odd}}^\epsilon$) and base `H5` shifted-core cost explicit as in `H8FIN` §4:
   - **(i) Large-$s$ quadratic pure-cost exterior (zero `H5` quadratic margin consumed):** Unshifted two-step `KJSEC` ($L = \frac{6}{5}, \theta = \frac{1}{5} \implies a_L = \frac{6}{7}, A_d = \frac{36}{25}, A_X = \frac{36}{5}$) certifies strict negative 17-sector quadratic pure-cost excess for all $s \ge s_{\mathrm{ext},17,j}^{\mathrm{hi}} \le +7.842 < 10$ across all 21 rows and both tilts (`r_* \ge 9` tail verified independently in pure `Fraction` arithmetic; separate linear terms $\mathcal{L}_{AB}$ and $\mathcal{L}_{\mathrm{odd}}$ remain in `H6` and Theorems 3–4).
   - **(ii) Large-$|\rho|$ shifted-core exterior (consuming $\le \frac{1}{2}$ of `G80H67` $\mu_{g,j}|\rho|^2$):** Applying the branchwise triangle inequality and parallelogram law directly to the shifted core $Y_{\mathrm{sh}}(z; s, \rho)$ certifies that the entire 15-sector cross-excess above $2\mathbb{E}_z|Y_{\mathrm{sh}}|$ is bounded by $C_* - \frac{1}{20}\|\mathbf{w}\|_2^2 - \|\mathbf{x}\|_2^2$ and absorbed by $\frac{1}{2}\mu_{g,j}(|\rho_A|^2 + |\rho_B|^2)$ for all $\sqrt{|\rho_A|^2 + |\rho_B|^2} \ge R_{\mathrm{ext},17,j}^{\mathrm{hi}} := \sqrt{2 C_* / \mu_{g,j}} \le +6.100 < 7$ (`< 5` across `0.8000..0.8860`; $C_* = \frac{20}{19} L_{2,9}^{\mathrm{ret}} < 3.872$), confining any remaining nonzero-`(A, B)` cross-coupling on every row to the compact 5D box $(s, \rho_A, \rho_B) \in [0, s_{\mathrm{ext},17,j}^{\mathrm{hi}}] \times B_{R_{\mathrm{ext},17,j}^{\mathrm{hi}}}(\mathbb{C}^2)$.
   - **(iii) Small-$V_r$ quadratic pure-cost closure (zero `H5` quadratic margin consumed):** On all 14 closed rows `0.8300..0.8860`, carving $\theta_{\mathrm{lo}}(s) = \frac{\mu_{5,\mathrm{slab}}(s)}{2 A_{\mathrm{sel}}(s)\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s))} > 0$ out of Theorem 2's boosted quintic curvature (under global $\mathbb{E}_y[\tilde{\mathbf{x}}^* K_{\mathrm{inv}}\tilde{\mathbf{x}}] = 0$) bounds the 17-sector quadratic pure-cost cross-excess linearly by $2(K_{AB,\mathrm{lin},j}^{\mathrm{hi}} - p_1)V_r$, which lies inside `SH8G` piece room $\mathrm{room}_j$ for all $V_r := \frac{1}{2}\mathbb{E}[|\rho_A|^2 + |\rho_B|^2] \le V_{r,\mathrm{crit},j}^{\mathrm{lo}}$ with zero `H5` margin consumed (retaining the separate linear projections $\mathcal{L}_{AB}$ and $\mathcal{L}_{\mathrm{odd}}$).
   - **(iv) 12 localized-$\mathbb{R}^3$ $\epsilon$-regularized shifted-core slices directly across $B_{\mathrm{crit},j}$:** Across 12 representative $(A_{\mathrm{sh}}, s, \rho_A, \rho_B, \epsilon, r_{\mathrm{cut}})$ points on rows `0.8000, 0.8400, 0.8500, 0.8860` — `4/12` strictly subcritical ($|-b_{B,j} s + \overline{\rho_B}| < B_{\mathrm{crit},j}^{\mathrm{lo}} \le B_{\mathrm{crit},j}$) and **`8/12` strictly supercritical ($|-b_{B,j} s + \overline{\rho_B}| \ge \frac{50}{141}(\ell_j + 2\beta_j) > B_{\mathrm{crit},j}$)** — 4-quadrant `Jet<2>` certification combining $\mathbb{R}^2$ coupled Bernstein ladders away from roots ($|Y_{\mathrm{sh}}|_{\mathrm{lo}} \ge r_{\mathrm{cut}}$, $\epsilon_{\mathrm{loc}}(z) = 0$) with Theorem 1(iii)'s $\mathbb{R}^3$-lifted Sharp Coupled SOS near roots ($|Y_{\mathrm{sh}}|_{\mathrm{lo}} < r_{\mathrm{cut}}$, $\epsilon_{\mathrm{loc}}(z) = \epsilon > 0$) across all $\tau \in [0, \infty)$ ($\lambda_{18,\min}^{\mathrm{hi}} \le +0.2187 \le 1$) certifies global-$y$-expectation effective odd-quintic curvature $\mu_{5,\mathrm{eff}}^\epsilon \ge +1.3401 > 1$ and normalized shifted-core quadratic pure-cost remainder $\delta_{AB}^\epsilon := \mathrm{total\_ex}^\epsilon / (|\rho_A|^2 + |\rho_B|^2) \le +0.4733\,\mu_{g,T_1} < \frac{1}{2}\mu_{g,T_1}$ (`< 47.4%` of `G80H67`'s `H5` quadratic margin, down to `+0.0031\,\mu_{g,T_1}` on `0.8860`; the $\epsilon$-regularized linear term $2\operatorname{Re}\mathbb{E}_z[\bar{X} Y_{\mathrm{sh}}/\mu_\epsilon(Y_{\mathrm{sh}})]$ and base shifted-core cost $2\mathbb{E}_z|Y_{\mathrm{sh}}| - 2\mathbb{E}_z|A_+|$ remain separate).

### Explicit Verification Split (**P + C, author only**) and Remaining Open Gaps

- **Verification split (`P + C, author only`):**
  - **C++17 outward-rounded interval layer (`certify_h8_general.cpp`, author only pending independent cross-family review and replay):** All 21-row integrals (`Z_0`, `Z_ret`, $s=0$ baselines $G_m(0)$, `(0, 1/8]` shifted-polar `Jet<2>` origin Taylor remainders, `[1/8, 1/2]` `2x2` GL + `Jet<4>` point-node MVT bounds, `[0, 9]` `BivJet12` adaptive slab matrices `U2p, V2p, U9, V9, N6_odd, G6_odd, J3_ab, J5_ab`, `98`-bin hybrid $\tau$-slab optimizations, `2x2` GL + `Jet<4>` point-node convex secant/tangent $\Psi_5(s)$ tables with interval-rounded midpoints/half-widths `I(0.5) * (I(a) ± I(b))` and Sterbenz-exact `check_gl2_nodes` assertions, 1D Gauss–Hermite junta integrals, and 4-quadrant `Jet<2>` adaptive enclosures of the 12 localized-$\mathbb{R}^3$ shifted-core slices) are certified by the zero-`<cmath>`, zero-`libm` (`nm -u` verified), hardware-`FE_UPWARD` C++17 binary `certify_h8_general.cpp` into dyadic `result.json` (`113.9 KB`, `< 300 KB`). In particular, the tightest closed Theorem 2 margin ($\kappa_{15}^{\mathrm{ret}} \le +0.999996 < 1$, margin $4 \times 10^{-6}$ on rows `0.8425` and `0.8475`) rests directly on these `author only` C++17 `BivJet12` slab integrals, making those rows the primary target for independent C++ replay.
  - **Pure zero-float `Fraction` layer (`verify.py` + `45`-control `test_controls.py`, `-IB` & `-IB -O`, AST-audited zero `float`/`Decimal`/`complex`/`assert`):** Independently verifies `SHA-256(certify_h8_general.cpp)` binding, canonical non-octal integer parsing of `K_INV_PAIRS`, `K_INV_WEIGHTS`, `get_inf_ladders()` (`12` ladders / `240` rungs), and `get_coup_ladders()` (`126` ladders / `2,457` rungs) from `certify_h8_general.cpp` against `result.json`, C++ source hygiene (including banning scalar-rounded `I(0.5 * ...)` midpoints/half-widths under `FE_UPWARD` and verifying `2x2` GL panel node enclosure in pure-`Fraction` IEEE-754 binary64 `FE_UPWARD` simulation `verify_gl2_panel_enclosure_pure_fraction`), live bindings to landed Lean 4 files (`Moment.lean`, `WitnessCap.lean`, `BufferedCubicRadius.lean`) and landed `G80LC` / `G80H67` / `SH8G` / `H8FIN` receipts, Machin $\pi$ enclosure, symbolic Wick orthogonality, rotational $z_1$-charge conservation, Wiener–Itô zero-mean of $K_{\mathrm{inv}}$, and pure-`Fraction` Sylvester bounds on $\lambda_{\max}(-K_{\mathrm{inv}})$, symbolic polynomial proofs of Theorem 1(ii)'s Wirtinger identity, pure-`Fraction` SOS lower and $r = 2$ upper bounds on $B_{\mathrm{crit},j}$ across all 21 rows, and Theorem 1(iii)'s 6-variable $\mathbb{R}^3$-lifted Sharp Coupled SOS identity, all `240` Sturm + `2,457` 2D Bernstein rungs, pure-`Fraction` monotone Riemann proofs of $\inf_{c_{11}} Z_{\mathrm{ret}}(c_{11}) > 1$ on `0.7400..0.7900` and $Z_0 > 1 > Z_{\mathrm{ret}}(-\frac{3}{40})$ on `0.8000..0.8100`, independent pure-`Fraction` $r_* \ge 9$ Fubini tails (including Tilt 1 & Tilt 2 `(A, B)` tails), and all Theorem 2–5 threshold deductions. `verify.py --replay-banks` recompiles and checks exported banks in `< 1s`, and `verify.py --replay-cpp` checks bit-exact dyadic agreement across all 39 per-row fields (`33` direct keys + `6` interval objects) and all `12` shifted-core slices.
- **Exact remaining gaps to an unconditional all-pair `H8` theorem across $[0.60, \sqrt{\pi}/2]$ (`#453`):**
  1. **Compact 5D `(A, B)` box cover at moderate $V_r > V_{r,\mathrm{crit},j}^{\mathrm{lo}}$:** Theorem 5 closes $s \ge s_{\mathrm{ext},17,j}^{\mathrm{hi}}$ (zero `H5`), $|\rho| \ge R_{\mathrm{ext},17,j}^{\mathrm{hi}}$ ($\le \frac{1}{2}\mu_{g,j}|\rho|^2$), $V_r \le V_{r,\mathrm{crit},j}^{\mathrm{lo}}$ on `0.8300..0.8860` (zero `H5`), and 12 point slices across $B_{\mathrm{crit},j}$; subdividing the remaining compact 5D region $(s, \rho_A, \rho_B) \in [0, s_{\mathrm{ext},17,j}^{\mathrm{hi}}] \times B_{R_{\mathrm{ext},17,j}^{\mathrm{hi}}}(\mathbb{C}^2)$ into a gap-free continuum box cover bounded everywhere below $(1 - \kappa_{AB})\mu_{g,j}|\rho|^2 + \eta_{h,j}$ remains open.
  2. **Non-junta moderate/large-$u$ $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ fourth-chaos content:** Theorem 3 closes small $u \le u_{\mathrm{odd,DF},j}^{\mathrm{lo}}$ across all dimensions (and all $u$ on `P27` for $\chi \le \chi_{P27}^{\mathrm{lo}}$), while Theorem 4 closes all 56 extremal $\chi = 42$ 1D Wick-junta points ($c = 1$) across all dimensions; arbitrary mixed $c \in (0, 1)$ multi-coordinate tensors at $u > u_{\mathrm{odd,DF},j}^{\mathrm{lo}}$ inside `P03–P26` require a general fourth-chaos $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ content-to-deficit inequality (analogous to `H6` for first-chaos content).
  3. **Lower-row (`0.7400..0.8200`) allowances & global `1.403` assembly:** On `0.7400..0.7900` (`Ret-9`) and `0.7400..0.8200` (`ALL-15`), $E_{\max}^{\mathrm{ret}}(s)$ is bounded by explicit finite allowances vanishing for $s \ge s_0^{\mathrm{hi}}$ (and Theorem 2 proves no single-mode $c_{11}$ can make $Z_{\mathrm{ret}} \le 1$ on `0.7400..0.7900`); discharging those lower pieces via law-program integration of $E_{\max}(|q|)$ and assembling `H8GEN` with `MIDTH2` (`H2`), `G80LC` (`H4`), `H5`, and `G80H67` (`H6`–`H7`) remains open.

---

## 2. Theorem 1: 4-Pair Gauge-Invariant $K_{\mathrm{inv}}$, 1-Line Wirtinger Rank-Zero Characterization, and $\mathbb{R}^3$-Lifted $\epsilon$-Regularized Sharp Coupled SOS Majorant

### 2.1 Theorem 1(i): Sample-Dependent Rotational Gauge Invariance & Wiener–Itô Zero-Mean of $K_{\mathrm{inv}}$

In the degree-5 projection $P_{3,2} h(z_1, y_\perp)$ ($y_\perp \in \mathbb{C}^{n-1}$), expanding the odd-$z_1$ component in the orthonormal basis
$$
\mathbb{E}_{\mathrm{odd}}(z_1)
\;=\; \bigl(E_{\mathrm{odd},0}, \dots, E_{\mathrm{odd},5}\bigr)(z_1)
\;:=\; \left(z_1,\; \bar{z}_1,\; z_1\frac{|z_1|^2 - 2}{\sqrt{2}},\; \bar{z}_1\frac{|z_1|^2 - 2}{\sqrt{2}},\; \frac{z_1^3}{\sqrt{6}},\; z_1\frac{|z_1|^4 - 6|z_1|^2 + 6}{\sqrt{12}}\right) \tag{2.1}
$$
gives $X(z_1, y) = \sum_{m=0}^5 x_m(y)\,E_{\mathrm{odd},m}(z_1)$, where total Hermite bidegree $(3, 2)$ forces the six remote coordinate functions $x_m(y)$ into **six pairwise orthogonal Wiener–Itô bidegree spaces** on $(\mathbb{C}^{n-1}, \gamma_\perp)$:
$$
(x_0, x_1, x_2, x_3, x_4, x_5)(y)
\;\in\;
\mathcal{H}_{2,2}(y_\perp) \;\oplus\; \mathcal{H}_{3,1}(y_\perp) \;\oplus\; \mathcal{H}_{1,1}(y_\perp) \;\oplus\; \mathcal{H}_{2,0}(y_\perp) \;\oplus\; \mathcal{H}_{0,2}(y_\perp) \;\oplus\; \mathcal{H}_{0,0}(y_\perp). \tag{2.2}
$$
In particular, $\mathbb{E}_y[x_a(y)\overline{x_b(y)}] = 0$ for **every** $a \ne b \in \{0, \dots, 5\}$, and $\mathbb{E}_y[x_m(y)] = 0$ for all $m \in \{0, \dots, 4\}$ (while $x_5 = \Delta\nu_5 \in \mathbb{C}$ is deterministic).

When aligning the unshifted core $A_+(z_1; q(y))$ along the positive real axis via a **sample-dependent phase rotation** $z_1 = e^{i\theta(y)} \tilde{z}_1$ (chosen measurably in $y$ so that $q(y) = |q(y)| e^{i\alpha(y)}$ maps to real $s = \psi(|q(y)|) \ge 0$, cf. `SH8G` §2.3), each basis function in (2.1) is a rotational eigenmode of charge $q_m \in \mathbb{Z}$:
$$
E_{\mathrm{odd},m}\!\bigl(e^{i\theta(y)}\tilde{z}_1\bigr) \;=\; e^{i q_m \theta(y)}\,E_{\mathrm{odd},m}(\tilde{z}_1),
\qquad
(q_0, q_1, q_2, q_3, q_4, q_5) \;=\; (+1,\; -1,\; +1,\; -1,\; +3,\; +1). \tag{2.3}
$$
Hence the rotated odd-quintic coefficients are $\tilde{x}_m(y) := e^{i q_m \theta(y)} x_m(y)$. For general $a \ne b$ with $q_a \ne q_b$, the random factor $e^{i(q_a - q_b)\theta(y)}$ depends non-polynomially on $y$ and can correlate with $x_a(y)\overline{x_b(y)}$. However, whenever **$q_a = q_b$**, the phase cancels pointwise on every fiber $y$:
$$
\tilde{x}_a(y)\overline{\tilde{x}_b(y)}
\;=\; e^{i(q_a - q_b)\theta(y)}\,x_a(y)\overline{x_b(y)}
\;=\; x_a(y)\overline{x_b(y)}
\qquad (q_a = q_b). \tag{2.4}
$$

**Theorem 1(i) (4-Pair Gauge-Invariant Zero-Mean Cross-Mode Matrix $K_{\mathrm{inv}}$).** *There are exactly four off-diagonal pairs $(a, b)$ ($0 \le a < b \le 5$) with equal rotational $z_1$-charge $q_a = q_b$: namely $(0, 2), (0, 5), (2, 5)$ (charge $+1$) and $(1, 3)$ (charge $-1$). Define the real symmetric zero-diagonal matrix $K_{\mathrm{inv}} \in \mathbb{Q}^{6 \times 6}$ supported on those four pairs with weights*
$$
\bigl(K_{02},\; K_{05},\; K_{25},\; K_{13}\bigr)
\;:=\;
\left(-\frac{12}{5},\; +\frac{29}{20},\; -\frac{5}{2},\; -\frac{12}{5}\right). \tag{2.5}
$$
*Then:*
1. *For **every** dimension $n \ge 2$, **every** $X = \sum_{m=0}^5 x_m(y) E_{\mathrm{odd},m}(z_1)$ satisfying (2.2), and **every** measurable sample-dependent rotation $\theta : \mathbb{C}^{n-1} \to \mathbb{R}$,*
   $$
   \mathbb{E}_y\Bigl[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\,\tilde{\mathbf{x}}(y)\Bigr] \;=\; 0. \tag{2.6}
   $$
2. *The maximum eigenvalue of $-K_{\mathrm{inv}}$ satisfies*
   $$
   \frac{2817}{1000} \;<\; \lambda_{\max}(-K_{\mathrm{inv}}) \;<\; \frac{57}{20} \;=\; 2.85. \tag{2.7}
   $$

**Proof.** Part 1 is immediate from (2.4) and Wiener–Itô orthogonality $\mathbb{E}_y[x_a(y)\overline{x_b(y)}] = 0$ for all $a \ne b$ in (2.2). For Part 2, $-K_{\mathrm{inv}}$ is block-diagonal across $\{4\}$ (eigenvalue $0$), $\{1, 3\}$ (off-diagonal $-K_{13} = +\frac{12}{5}$, eigenvalues $\pm\frac{12}{5} = \pm 2.4$), and $\{0, 2, 5\}$, where $B_3 := (-K_{\mathrm{inv}})|_{\{0, 2, 5\}}$ has characteristic polynomial
$$
M_3(\mu) := \det(\mu I_3 - B_3)
\;=\; \mu^3 - \bigl(K_{02}^2 + K_{05}^2 + K_{25}^2\bigr)\mu + 2 K_{02} K_{05} K_{25}
\;=\; \mu^3 - \frac{1129}{80}\mu + \frac{87}{5}. \tag{2.8}
$$
For $\mu > \frac{12}{5}$, the first two leading principal minors of $\mu I_3 - B_3$ are $\mu > 0$ and $\mu^2 - K_{02}^2 = \mu^2 - \frac{144}{25} > 0$, and $M_3'(\mu) = 3\mu^2 - \frac{1129}{80} \ge \frac{432}{25} - \frac{1129}{80} = \frac{1267}{400} > 0$. Evaluating in exact rationals (`verify.py` lines 710–736) gives $M_3(\frac{2817}{1000}) < 0 < M_3(\lambda_{\mathrm{neg}}^{\mathrm{hi}})$ with $\lambda_{\mathrm{neg}}^{\mathrm{hi}} < \frac{57}{20}$, proving (2.7) by Sylvester's criterion. $\square$

---

### 2.2 Theorem 1(ii): 1-Line Wirtinger Rank-Zero Visible-Root Characterization & Pure-`Fraction` SOS $B_{\mathrm{crit},j}$

When a nonzero first-chaos $(A, B)$ core jump $d(z_1; \rho) = (|z_1|^2 - 1 + \sigma_A)\rho_A + \frac{z_1^2}{\sqrt{2}}\overline{\rho_B} + \sigma_B \rho_B$ ($\rho = (\rho_A, \rho_B) \in \mathbb{C}^2$) shifts $A_+(z; s) = z\,g_j(|z|^2) + s\bigl(1 - b_{A,j}(|z|^2 - 1) - b_{B,j}\frac{z^2}{\sqrt{2}}\bigr)$, the shifted core takes the form
$$
Y_{\mathrm{sh}}(z) \;=\; z\,g_j(|z|^2) + c_{00} + c_{11}|z|^2 + \frac{c_{20}}{\sqrt{2}}\,z^2,
\qquad
c_{20} := -b_{B,j} s + \overline{\rho_B} \in \mathbb{C}, \tag{2.9}
$$
where $g_j(T) = c_{0,j} + c_{1,j} T + c_{2,j} T^2$ has $c_{0,j}, c_{1,j}, c_{2,j} > 0$ across all 21 `g80` rows. As $(\rho_A, \rho_B)$ varies, isolated transverse zeros ($\det D_{\mathbb{R}} Y_{\mathrm{sh}}(z) = |\partial_z Y_{\mathrm{sh}}|^2 - |\partial_{\bar{z}} Y_{\mathrm{sh}}|^2 \ne 0$) have integrable $1/|Y_{\mathrm{sh}}|$ singularities in $\mathbb{R}^2$, whereas **rank-zero critical zeros** ($Y_{\mathrm{sh}}(z) = 0$ with $\partial_z Y_{\mathrm{sh}}(z) = \partial_{\bar{z}} Y_{\mathrm{sh}}(z) = 0$, i.e. $D_{\mathbb{R}} Y_{\mathrm{sh}}(z) = 0$, as distinct from rank-$1$ fold degeneracies $|\partial_z Y_{\mathrm{sh}}| = |\partial_{\bar{z}} Y_{\mathrm{sh}}| > 0$) govern full isotropic quadratic coalescence $|Y_{\mathrm{sh}}(z_* + w)| = O(|w|^2)$ of visible roots.

**Theorem 1(ii) (1-Line Wirtinger Identity & Pure-`Fraction` SOS Threshold $B_{\mathrm{crit},j}$).** *For every polynomial $Y_{\mathrm{sh}}(z)$ of the form (2.9):*
1. *(Exact 1-line Wirtinger differential identity):* *In the formal polynomial ring $\mathbb{C}[z, \bar{z}]$,*
   $$
   z\,\partial_z Y_{\mathrm{sh}}(z) - \bar{z}\,\partial_{\bar{z}} Y_{\mathrm{sh}}(z)
   \;=\; z\Bigl(g_j(|z|^2) + \sqrt{2}\,c_{20}\,z\Bigr). \tag{2.10}
   $$
   *Consequently: at $z = 0$, $\partial_z Y_{\mathrm{sh}}(0) = c_{0,j} > 0$ and $\partial_{\bar{z}} Y_{\mathrm{sh}}(0) = 0$ (so $z = 0$ is never a critical point of $Y_{\mathrm{sh}}$); and at any $z \ne 0$ where $\partial_z Y_{\mathrm{sh}}(z) = \partial_{\bar{z}} Y_{\mathrm{sh}}(z) = 0$ (a rank-zero critical point), $g_j(|z|^2) + \sqrt{2}\,c_{20}\,z = 0$ must hold, forcing*
   $$
   |c_{20}| \;=\; |-b_{B,j} s + \overline{\rho_B}| \;=\; \frac{g_j(|z|^2)}{\sqrt{2}\,|z|} \;\ge\; B_{\mathrm{crit},j} \;:=\; \inf_{r > 0}\frac{g_j(r^2)}{\sqrt{2}\,r}. \tag{2.11}
   $$
2. *(Exact 1-line pure-`Fraction` SOS lower bound and $r = 2$ upper bound for $B_{\mathrm{crit},j}$):* *For any rational $r_* > 0$ satisfying $3 c_{2,j} r_*^4 + c_{1,j} r_*^2 \le c_{0,j}$, every $r > 0$ satisfies the exact quartic sum-of-squares decomposition*
   $$
   g_j(r^2) - \bigl(4 c_{2,j} r_*^3 + 2 c_{1,j} r_*\bigr)\,r
   \;=\; c_{2,j}(r - r_*)^2\bigl(r^2 + 2 r_* r + 3 r_*^2\bigr) + c_{1,j}(r - r_*)^2 + \bigl(c_{0,j} - c_{1,j} r_*^2 - 3 c_{2,j} r_*^4\bigr) \;\ge\; 0, \tag{2.12}
   $$
   *giving $B_{\mathrm{crit},j} \ge \frac{4 c_{2,j} r_*^3 + 2 c_{1,j} r_*}{\sqrt{2}}$. Evaluating at the selected per-row rational witnesses $r_{*,j} > 0$ (`verify.py` lines 1507–1512) certifies $B_{\mathrm{crit},j} \ge B_{\mathrm{crit},j}^{\mathrm{lo}} > \frac{3}{10}$ across all 21 `g80` rows ($B_{\mathrm{crit},j}^{\mathrm{lo}} \in [+0.3122, +0.4339]$ outward-rounded; Table 7.1). Conversely, evaluating $g_j(r^2)/(\sqrt{2}\,r)$ at $r = 2$ ($T = 4$, where $g_j(4) = \ell_j + 2\beta_j - \nu_{5,j}/\sqrt{3}$ with $\nu_{5,j} > 0$ and $(141/50)^2 = 19881/2500 < 8$) yields the pure-`Fraction` upper bound*
   $$
   B_{\mathrm{crit},j} \;\le\; \frac{g_j(4)}{2\sqrt{2}} \;=\; \frac{\ell_j + 2\beta_j - \nu_{5,j}/\sqrt{3}}{2\sqrt{2}} \;<\; \frac{50}{141}\bigl(\ell_j + 2\beta_j\bigr)
   \qquad \bigl(B_{\mathrm{crit},j} \in [+0.3122, +0.4411]\bigr).
   $$

**Proof.** Since $z\partial_z(|z|^{2k}) = k|z|^{2k} = \bar{z}\partial_{\bar{z}}(|z|^{2k})$, the Euler operator $z\partial_z - \bar{z}\partial_{\bar{z}}$ annihilates every radially symmetric term $c_{00}$ and $c_{11}|z|^2$, maps $z\,g_j(|z|^2) \mapsto z\,g_j(|z|^2)$, and maps $\frac{c_{20}}{\sqrt{2}} z^2 \mapsto \sqrt{2}\,c_{20} z^2$, giving (2.10) in one line (verified symbolically in $\mathbb{Q}[z, \bar{z}, c_0, c_1, c_2, c_{00}, c_{11}, c_{20}/\sqrt{2}]$ in `verify.py` lines 794–800). At $z = 0$, $\partial_z Y_{\mathrm{sh}}(0) = g_j(0) = c_{0,j} > 0$ and $\partial_{\bar{z}} Y_{\mathrm{sh}}(0) = 0$. If $z \ne 0$ satisfies $\partial_z Y_{\mathrm{sh}}(z) = \partial_{\bar{z}} Y_{\mathrm{sh}}(z) = 0$, the left-hand side of (2.10) vanishes, forcing $g_j(|z|^2) + \sqrt{2}\,c_{20}\,z = 0$ and hence (2.11). Expanding the right-hand side of (2.12) gives $c_{2,j}(r^4 - 4 r_*^3 r + 3 r_*^4) + c_{1,j}(r^2 - 2 r_* r + r_*^2) + c_{0,j} - c_{1,j} r_*^2 - 3 c_{2,j} r_*^4 = c_{0,j} + c_{1,j} r^2 + c_{2,j} r^4 - (4 c_{2,j} r_*^3 + 2 c_{1,j} r_*)r$ identically; since $c_{1,j}, c_{2,j} > 0$, $r^2 + 2 r_* r + 3 r_*^2 > 0$, and $c_{0,j} - c_{1,j} r_*^2 - 3 c_{2,j} r_*^4 \ge 0$, dividing by $\sqrt{2}\,r > 0$ proves the lower bound for every admissible $r_* > 0$, while substituting $r = 2$ into $\inf_{r > 0} g_j(r^2)/(\sqrt{2}\,r)$ and noting $2\sqrt{2} > \sqrt{19881/2500} = 141/50$ gives the upper bound (`verify.py` lines 1515–1521). $\square$

---

### 2.3 Theorem 1(iii): 6-Variable $\mathbb{R}^3$-Lifted $\epsilon$-Regularized Sharp Coupled SOS Majorant

Right on or near a visible root $Y_{\mathrm{sh}}(z) = 0$ (including rank-zero roots at $|c_{20}| \ge B_{\mathrm{crit},j}$), dividing by $|Y_{\mathrm{sh}}(z)|$ in `H8FIN` eq. (2.2) blows up. We regularize this singularity by lifting $\mathbb{C}$ into $\mathbb{R}^3$: for any $\epsilon > 0$ and any $Y, P, X \in \mathbb{C}$, embed $\vec{Y}_\epsilon := (\operatorname{Re} Y, \operatorname{Im} Y, \epsilon) \in \mathbb{R}^3$ (with norm $\mu_\epsilon(Y) := \|\vec{Y}_\epsilon\|_2 = \sqrt{|Y|^2 + \epsilon^2} \ge \epsilon > 0$), $\vec{P} := (\operatorname{Re} P, \operatorname{Im} P, 0) \in \mathbb{R}^3$, and $\vec{X} := (\operatorname{Re} X, \operatorname{Im} X, 0) \in \mathbb{R}^3$. Because $|Y \pm P + X| \le \|\vec{Y}_\epsilon \pm \vec{P} + \vec{X}\|_2$ and
$$
\mu_\epsilon(Y) - |Y| \;=\; \frac{\epsilon^2}{\mu_\epsilon(Y) + |Y|} \;\in\; \left(0, \epsilon\right], \tag{2.13}
$$
we have the exact pointwise upper bound
$$
\begin{aligned}
&|Y + P + X| + |Y - P + X| - 2|Y| - 2\operatorname{Re}\!\left(\frac{\bar{X}\,Y}{\mu_\epsilon(Y)}\right) - A\frac{|X|^2}{\mu_\epsilon(Y)} \\
&\;\le\; \frac{2\epsilon^2}{\mu_\epsilon(Y) + |Y|}
\;+\; \left[\|\vec{Y}_\epsilon + \vec{P} + \vec{X}\|_2 + \|\vec{Y}_\epsilon - \vec{P} + \vec{X}\|_2 - 2\mu_\epsilon(Y) - 2\frac{\langle \vec{Y}_\epsilon, \vec{X}\rangle}{\mu_\epsilon(Y)} - A\frac{\|\vec{X}\|_2^2}{\mu_\epsilon(Y)}\right].
\end{aligned} \tag{2.14}
$$

**Theorem 1(iii) ($\mathbb{R}^3$-Lifted Sharp Coupled SOS Majorant).** *For every $A > 1$, every $\gamma \in (0, 1]$, every $\epsilon > 0$, and every $Y, P, X \in \mathbb{C}$, set $\mu_\epsilon := \sqrt{|Y|^2 + \epsilon^2} > 0$, $u_\epsilon := \frac{\operatorname{Re}(\bar{Y} P)}{\mu_\epsilon^2}$, and $v_\epsilon := \frac{\sqrt{(\operatorname{Im}(\bar{Y} P))^2 + \epsilon^2 |P|^2}}{\mu_\epsilon^2}$ (so $u_\epsilon^2 + v_\epsilon^2 = \frac{|P|^2}{\mu_\epsilon^2}$ identically). Then with $C_A(\gamma) = \frac{A(1-\gamma)^2}{\gamma(A-\gamma)}$ and $\alpha_A(\gamma) = \bigl(2 - \frac{1}{A} + C_A(\gamma)\bigr)^{-1}$ as in `H8FIN` Theorem 1(i):*
$$
\|\vec{Y}_\epsilon + \vec{P} + \vec{X}\|_2 + \|\vec{Y}_\epsilon - \vec{P} + \vec{X}\|_2 - 2\mu_\epsilon - 2\frac{\langle \vec{Y}_\epsilon, \vec{X}\rangle}{\mu_\epsilon} - A\frac{\|\vec{X}\|_2^2}{\mu_\epsilon}
\;\le\; \mu_\epsilon\Bigl[C_A(\gamma) + \alpha_A(\gamma)\,u_\epsilon^2 + \gamma\,v_\epsilon^2\Bigr]. \tag{2.15}
$$

**Proof.** Divide by $\mu_\epsilon > 0$ and normalize $\hat{e}_1 := \vec{Y}_\epsilon / \mu_\epsilon \in S^2$, $\vec{p} := \vec{P} / \mu_\epsilon = u_\epsilon \hat{e}_1 + v_\epsilon \hat{e}_2$ (for a unit vector $\hat{e}_2 \perp \hat{e}_1$ in $\operatorname{span}(\hat{e}_1, \vec{P})$, since $\|\vec{p}\|_2^2 - \langle \hat{e}_1, \vec{p}\rangle^2 = \frac{|P|^2(|Y|^2 + \epsilon^2) - (\operatorname{Re}(\bar{Y}P))^2}{\mu_\epsilon^4} = \frac{(\operatorname{Im}(\bar{Y}P))^2 + \epsilon^2 |P|^2}{\mu_\epsilon^4} = v_\epsilon^2$), and $\vec{x} := \vec{X} / \mu_\epsilon \in \mathbb{R}^3$. Writing $\|\hat{e}_1 + \vec{x} \pm \vec{p}\|_2 = \sup_{\|\vec{\xi}_\pm\|_2 = 1}\langle \vec{\xi}_\pm, \hat{e}_1 + \vec{x} \pm \vec{p}\rangle$ on $S^2 \subset \mathbb{R}^3$, set $\vec{m} := \frac{\vec{\xi}_+ + \vec{\xi}_-}{2}$ ($s := \|\vec{m}\|_2 \in [0, 1]$) and $\vec{d} := \frac{\vec{\xi}_+ - \vec{\xi}_-}{2}$ ($\|\vec{d}\|_2 = \sqrt{1 - s^2}$, $\langle \vec{m}, \vec{d}\rangle = 0$). Write $\hat{m} := \vec{m}/s$ (for $s > 0$; any unit vector $\perp \hat{d}$ at $s = 0$), $x := \langle \hat{m}, \hat{e}_1\rangle \in [-1, 1]$, $y_1 := \langle \hat{d}, \hat{e}_1\rangle$, and $y_2 := \langle \hat{d}, \hat{e}_2\rangle$. Because $\hat{m} \perp \hat{d}$ are orthonormal in $\mathbb{R}^3$ while $\hat{e}_1 \perp \hat{e}_2$ are orthonormal in $\mathbb{R}^3$, Bessel's inequality on $\hat{e}_1$ and $\hat{d}$ gives the two spherical constraints
$$
x^2 + y_1^2 \;\le\; \|\hat{e}_1\|_2^2 \;=\; 1
\quad (\text{i.e., } 1 - x^2 - y_1^2 \ge 0),
\qquad
y_1^2 + y_2^2 \;\le\; \|\hat{d}\|_2^2 \;=\; 1
\quad (\text{i.e., } 1 - y_1^2 - y_2^2 \ge 0). \tag{2.16}
$$
*(Notice that in $\mathbb{R}^2$ equality $y_1^2 = 1 - x^2$ and $y_2^2 = x^2$ held automatically, whereas in $\mathbb{R}^3$ we only have (2.16). The $\alpha_A(\gamma) < \gamma$ anisotropy continues to hold in $\mathbb{R}^3$ because $\frac{1}{\alpha_A(\gamma)} - \frac{1}{\gamma} = \frac{\gamma(A-1)^2}{A(A-\gamma)} > 0$ has the exact positive sign needed to reward $y_1^2 \le 1 - x^2$.)* Maximizing explicitly over $\vec{x} \in \mathbb{R}^3$ (note enlarging $\vec{X} \in \mathbb{C} \times \{0\}$ to $\vec{x} \in \mathbb{R}^3$ only increases the supremum) gives $\sup_{\vec{x} \in \mathbb{R}^3}[2\langle s\hat{m} - \hat{e}_1, \vec{x}\rangle - A\|\vec{x}\|_2^2] = \frac{1 - 2sx + s^2}{A}$, and applying Young's inequality $2\sqrt{1 - s^2}|u_\epsilon y_1| \le \frac{(1 - s^2)y_1^2}{\alpha_A(\gamma)} + \alpha_A(\gamma) u_\epsilon^2$ and $2\sqrt{1 - s^2}|v_\epsilon y_2| \le \frac{(1 - s^2)y_2^2}{\gamma} + \gamma v_\epsilon^2$ reduces (2.15) to non-positivity of
$$
\Delta_{\mathbb{R}^3}(A, \gamma, s, x, y_1, y_2)
\;:=\; 2(sx - 1) + \frac{1 - 2sx + s^2}{A} + \frac{(1 - s^2)y_1^2}{\alpha_A(\gamma)} + \frac{(1 - s^2)y_2^2}{\gamma} - C_A(\gamma).
$$
Clearing the strictly positive denominator $A\gamma(A - \gamma) > 0$, direct expansion in the 6-variable polynomial ring $\mathbb{Q}[A, \gamma, s, x, y_1, y_2]$ (verified symbolically in `verify.py` lines 803–872) yields the **exact 6-variable sum-of-squares + spherical-slack identity**:
$$
\begin{aligned}
A\gamma(A - \gamma)\,\Delta_{\mathbb{R}^3}
\;=\; &-\Bigl[((A - \gamma)s - \gamma(A - 1)x)^2 + \gamma^2(A - 1)^2 s^2(1 - x^2)\Bigr] \\
&-\; (1 - s^2)\Bigl[\gamma^2(A - 1)^2\bigl(1 - x^2 - y_1^2\bigr) + A(A - \gamma)\bigl(1 - y_1^2 - y_2^2\bigr)\Bigr]
\;\le\; 0,
\end{aligned} \tag{2.17}
$$
by (2.16), $A > 1 \ge \gamma > 0$, and $s \in [0, 1]$. $\square$

---

## 3. Theorem 2: Global `ALL-15` Finite-Amplitude Quadratic Closure on 14 Rows (`0.8300..0.8860`), Lower-Row Allowance Profiles (`0.7400..0.8200`), and Pure-`Fraction` Single-Mode Sharpness of `0.8000`

In `H8FIN` eq. (4.1), on each shifted-polar slab $r_* \in [r_{\mathrm{lo}}, r_{\mathrm{hi}}]$ ($s = \psi(r_*)$) the quadratic cost absorbed from the 6 odd-$z_1$ quintic modes by $\Phi_{A(s)}$ is $\mathbb{E}_y\bigl[A(s)\,\tilde{\mathbf{x}}(y)^* N_{\mathbb{E}_{\mathrm{odd}}}(s)\tilde{\mathbf{x}}(y)\bigr]$, where $(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{ab} = \mathbb{E}_z\bigl[\frac{\operatorname{Re}(\overline{E_{\mathrm{odd},a}(z)} E_{\mathrm{odd},b}(z))}{|A_+(z; s)|}\bigr]$ is real symmetric by conjugation invariance $A_+(\bar{z}; s) = \overline{A_+(z; s)}$. By Theorem 1(i) eq. (2.6), subtracting $0 = \mathbb{E}_y[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\tilde{\mathbf{x}}(y)]$ gives identically across all dimensions $n \ge 2$ and all finite amplitudes:
$$
\begin{aligned}
\mathbb{E}_y\!\left[p_2\|\mathbf{x}(y)\|_2^2 - A(|q(y)|)\,\mathbb{E}_z\!\left[\frac{|X(z, y)|^2}{|A_+(z; |q(y)|)|}\right]\right]
&\;=\; \mathbb{E}_y\!\left[\tilde{\mathbf{x}}(y)^*\Bigl(p_2 I_6 - \bigl(A(|q(y)|)\,N_{\mathbb{E}_{\mathrm{odd}}}(|q(y)|) - K_{\mathrm{inv}}\bigr)\Bigr)\tilde{\mathbf{x}}(y)\right] \\
&\;\ge\; \mu_{5,\mathrm{eff}}\,\mathbb{E}_y\bigl[\|\mathbf{x}(y)\|_2^2\bigr],
\end{aligned} \tag{3.1}
$$
where
$$
\mu_{5,\mathrm{eff}}
\;:=\; \inf_{s \ge 0}\Bigl(p_2 - \lambda_{\max}\!\bigl(A(s)\,N_{\mathbb{E}_{\mathrm{odd}}}(s) - K_{\mathrm{inv}}\bigr)\Bigr). \tag{3.2}
$$
On the $r_* \ge 9$ Fubini tail ($s \ge s_{\mathrm{tail}}$) we fix $A_{\mathrm{tail}} = \frac{11}{5} \in \mathcal{A}_{14}$, where Weyl's inequality and Theorem 1(i) give $\lambda_{\max}(A_{\mathrm{tail}} N_{\mathbb{E}_{\mathrm{odd}}}(s) - K_{\mathrm{inv}}) \le \frac{11}{5}\operatorname{tr} N_{\mathbb{E}_{\mathrm{odd}}}(s) + \lambda_{\max}(-K_{\mathrm{inv}}) < p_2 - \frac{5}{2}$ on all 21 rows (`verify.py` lines 1579–1585). On $r_* \in [0, 9]$, `certify_h8_general.cpp` selects on each adaptive slab the **smallest** feasible coupling $A(s) \in \mathcal{A}_{14}$ (`14`-level bank from `H8FIN` (`2,457` 2D Bernstein rungs + `240` $A=\infty$ Sturm rungs)) that closes $\kappa_{15}^{\mathrm{ret}}(s) < 1, E_{\max,15}^{\mathrm{ret}}(s) = 0$ on `0.8300..0.8860` (maximizing $\mu_{5,\mathrm{eff}}$ via binary search over feasible $A$-levels), and selects the largest feasible $A(s) \in \mathcal{A}_{14}$ with $\mu_{5,\mathrm{slab}} > \frac{1}{4}$ on `0.7400..0.8200` (minimizing $E_{\max,15}^{\mathrm{ret}}(s)$ while preserving $\mu_{5,\mathrm{eff}} > \frac{1}{5}$ across all 21 rows).

Simultaneously, why did `Ret-3` / `Ret-9` zero-excess closure in `H8FIN` Theorem 2 stop at `0.8000`? For **any** single-mode retained cubic-$k$ coupling $c_{11} \in (-\sqrt{p_1/p_2}, \sqrt{p_1/p_2})$ on $z_1\bigl(1 - c_{11}\frac{|z_1|^2 - 2}{\sqrt{2}}\bigr)$, the $s = 0$ local eigenvalue is the rational-in-$c_{11}$ ratio
$$
Z_{\mathrm{ret}}(c_{11})
\;=\; \frac{I_{00} - 2 c_{11} I_{01} + c_{11}^2 I_{11}}{p_1 - c_{11}^2 p_2},
\qquad
I_{pq} := \int_0^\infty \frac{2 r^2 e^{-r^2}}{g_j(r^2)}\left(\frac{r^2 - 2}{\sqrt{2}}\right)^{\!p+q} dr. \tag{3.3}
$$
Hence $Z_{\mathrm{ret}}(c_{11}) > 1$ holds for **every** $|c_{11}| < \sqrt{p_1/p_2}$ if and only if $(I_{00} - p_1) - 2 c_{11} I_{01} + c_{11}^2(I_{11} + p_2) > 0$ for all $c_{11} \in \mathbb{R}$, i.e., if and only if $I_{00} > p_1$ and the quadratic discriminant satisfies $I_{01}^2 < (I_{00} - p_1)(I_{11} + p_2)$, in which case
$$
\inf_{|c_{11}| < \sqrt{p_1/p_2}} Z_{\mathrm{ret}}(c_{11})
\;\ge\; 1 + \frac{(I_{00} - p_1)(I_{11} + p_2) - I_{01}^2}{p_1(I_{11} + p_2)} \;>\; 1. \tag{3.4}
$$

**Theorem 2 (14-Row `ALL-15` Quadratic Closure via $K_{\mathrm{inv}}$, `>100x` $\mu_{5,\mathrm{eff}}$ Boost, 7-Row Lower Allowance Profiles, and Single-Mode Sharpness of `0.8000`).** *Across all 21 rational `g80` rows `0.7400..0.8860`:*
1. **Global zero-excess `ALL-15` quadratic closure rescued on `0.8300` (`14` closed rows $\mathcal{R}_{14} = \{0.8300, \dots, 0.8860\}$, `P14–P27`):**
   $$
   \max_{r \in \mathcal{R}_{14}} \kappa_{15}^{\mathrm{ret}}(r) \;\le\; +0.999996 \;<\; 1,
   \qquad
   E_{\max,15}^{\mathrm{ret}}(s) \equiv 0 \quad (\forall\, s \ge 0),
   \qquad
   \min_{r \in \mathcal{R}_{14}} \mu_{5,\mathrm{eff}}(r) \;\ge\; +0.4842 \;>\; \frac{1}{5},
   $$
   *where the tightest closed margin ($4 \times 10^{-6}$, on `0.8425` and `0.8475`) rests on the `author only` C++17 `BivJet12` slab integrals.*
2. **`>100x` effective odd-quintic curvature boost on `0.8400..0.8860`:** *Across all 13 rows $\mathcal{R}_{13} = \{0.8400, \dots, 0.8860\}$, $\mu_{5,\mathrm{eff}}(r) \ge +2.0230$, achieving at least a **`+101.8x` boost** on every row compared to `H8FIN` (`+0.01472..+0.02008`).*
3. **Sharpened & extended lower-row `ALL-15` allowance profiles (`7` rows `0.7400..0.8200`):** *On `0.8000, 0.8100, 0.8200`, $K_{\mathrm{inv}}$ strictly reduces $E_{\max,15}^{\mathrm{ret,hi}}$ below `H8FIN` on every row (`+0.004376 -> +0.003013`, `+0.004785 -> +0.003379`, `+0.003333 -> +0.002049`), and newly certifies finite-amplitude `ALL-15` allowances $E_{\max,15}^{\mathrm{ret,hi}}$, zero-cutoffs $s_0^{\mathrm{hi}} < s_{\mathrm{tail}}$, and $\mu_{5,\mathrm{eff}}^{\mathrm{lo}} > \frac{1}{5}$ across `0.7400..0.7900` (Table 7.1).*
4. **Pure-`Fraction` single-mode sharpness of `0.8000` among the tabulated `g80` rows:** *9,600-panel pure zero-float `Fraction` monotone Riemann quadrature (`verify_Z_sharpness_and_rescue_pure_fraction` in `verify.py`) proves $I_{01}^2 < (I_{00} - p_1)(I_{11} + p_2)$ on all four lower rows `0.7400, 0.7600, 0.7800, 0.7900` (Table 7.2), establishing $\inf_{|c_{11}| < \sqrt{p_1/p_2}} Z_{\mathrm{ret}}(c_{11}) > 1$ unconditionally, while proving $Z_0 > 1 > Z_{\mathrm{ret}}(-\frac{3}{40})$ on `0.8000` and `0.8100`.* $\square$

---

## 4. Theorem 3: Exact $s = 0$ Baselines, All-$s$ Quadratic Remainder Caps $L_{m,j}$, and Quartic-in-$\sigma$ All-Dimension Wiener–Itô Parseval Bounds for $\mathcal{L}_{\mathrm{odd}}$

Define the six radial-phase odd-quintic profile integrals for $m \in \{0, \dots, 5\}$:
$$
G_m(s) \;:=\; 2\,\mathbb{E}_z\Bigl[\operatorname{Re}\bigl(\overline{E_{\mathrm{odd},m}(z)}\,\operatorname{ph} A_+(z; s)\bigr)\Bigr] \qquad (s \ge 0). \tag{4.1}
$$
At $s = 0$, $A_+(z; 0) = z\,g_j(|z|^2)$ with $g_j(|z|^2) > 0$, so $\operatorname{ph} A_+(z; 0) = z / |z|$ is **independent of the row $j$**. Direct polar Gaussian integration yields the exact closed-form $s = 0$ baselines (verified against C++ `GL3 + Jet<6>` enclosures to `< 10^{-11}` across all 21 rows in `verify.py` lines 1641–1647, including positive sign on $G_5(0)$ tested by negative control `C28`):
$$
G_0(0) = \sqrt{\pi}, \qquad
G_2(0) = -\sqrt{\frac{\pi}{8}}, \qquad
G_5(0) = +\frac{\sqrt{3\pi}}{8}, \qquad
G_1(0) = G_3(0) = G_4(0) = 0. \tag{4.2}
$$
*(Consistency check with `G80LC` / `SH8G`: at $q \equiv 0$, $G_5(0) - 2p_2\nu_{\mathrm{plain}} = 0 \iff \nu_{\mathrm{plain}} = \frac{\eta}{2} G_5(0) = +\frac{\sqrt{3\pi}}{16}\eta$.)*

Furthermore, under $z \mapsto -z$, $A_+(-z; -s) = -A_+(z; s)$ implies $\operatorname{ph} A_+(-z; -s) = -\operatorname{ph} A_+(z; s)$ while $E_{\mathrm{odd},m}(-z) = -E_{\mathrm{odd},m}(z)$, so $G_m(-s) = +G_m(s)$ is **even in $s$** ($G_m'(0) = 0$) and $|G_m(s)| \le 2\|E_{\mathrm{odd},m}\|_{L^2} = 2$ for all $s \ge 0$. For any remote cubic driver $q(y) = s(y) e^{i\alpha(y)}$ ($s(y) := |q(y)| \ge 0$), substituting $z_1 = e^{i\alpha(y)}\tilde{z}$ gives $A_+(e^{i\alpha(y)}\tilde{z}; q(y)) = e^{i\alpha(y)} A_+(\tilde{z}; s(y))$ and hence
$$
\overline{E_{\mathrm{odd},m}(z_1)}\,\operatorname{ph} A_+(z_1; q(y))
\;=\; e^{i(1 - q_m)\alpha(y)}\,\overline{E_{\mathrm{odd},m}(\tilde{z})}\,\operatorname{ph} A_+(\tilde{z}; s(y)). \tag{4.3}
$$
Setting $\hat{x}_m(y) := e^{i(q_m - 1)\alpha(y)} x_m(y)$ (which satisfies $\|\hat{\mathbf{x}}(y)\|_2 = \|\mathbf{x}(y)\|_2$ and preserves $q_a - 1 = q_b - 1 \iff q_a = q_b$ for Theorem 1(i)'s $K_{\mathrm{inv}}$), observe the exact charge dichotomy across all five remote modes $m \in \{0, 1, 2, 3, 4\}$:
- For $m \in \{0, 2\}$, $q_m = +1 \implies \hat{x}_m(y) \equiv x_m(y)$ carries **zero phase rotation**, so $\mathbb{E}_y[\hat{x}_m(y)] = \mathbb{E}_y[x_m(y)] = 0$ and $\mathbb{E}_y[\operatorname{Re}(\overline{\hat{x}_m(y)} G_m(s(y)))] = \mathbb{E}_y[\operatorname{Re}(\overline{x_m(y)}(G_m(s(y)) - G_m(0)))]$.
- For $m \in \{1, 3, 4\}$, $q_m \ne +1 \implies G_m(0) = 0$ identically by (4.2), so $G_m(s(y)) = G_m(s(y)) - G_m(0)$ pointwise without subtracting any baseline.

Defining the all-$s$ quadratic remainder constants (certified on $r_* \in (0, \frac{1}{8}]$ by shifted-polar `Jet<2>` Taylor remainder $\frac{1}{2}|\partial_{r_*}^2 G_m(\psi(r_*))|\cdot(r_*/\psi(r_*))^2$, on $r_* \in [\frac{1}{8}, \frac{1}{2}]$ by `2x2` GL + `Jet<4>` point-node MVT enclosures, on $r_* \in [\frac{1}{2}, 9]$ by `BivJet12` slab enclosures $|G_m(s) - G_m(0)| / s_{\mathrm{lo}}^2$, and on $r_* \ge 9$ by the analytical bound $\frac{|G_m(s)| + |G_m(0)|}{s_{\mathrm{tail}}^2} \le \frac{4}{s_{\mathrm{tail}}^2}$):
$$
L_{m,j} \;:=\; \sup_{s > 0} \frac{|G_m(s) - G_m(0)|}{s^2} \;<\; \infty,
\qquad
L_{\mathrm{rem},j} \;:=\; \sqrt{\sum_{m=0}^4 L_{m,j}^2}, \tag{4.4}
$$
Cauchy–Schwarz in $y$ and $\mathbb{E}_y[s(y)^4] = \mathbb{E}_y[|q(y)|^4] = (2 + \chi)u^2$ ($u := \|q\|_{L^2}^2$) yield across **every dimension $n \ge 2$**:
$$
\begin{aligned}
\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(x_0, \dots, x_4; q)
&\;:=\; \sum_{m=0}^4 \mathbb{E}_y\Bigl[\operatorname{Re}\bigl(\overline{\hat{x}_m(y)}\,G_m(s(y))\bigr)\Bigr]
\;\le\; \sum_{m=0}^4 L_{m,j}\,\|x_m\|_{L^2(\gamma_\perp)}\,\sqrt{(2 + \chi)}\,u, \\
\sup_{x_0, \dots, x_4} \left[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(x_0, \dots, x_4; q) - \mu_{5,\mathrm{eff},j}\sum_{m=0}^4 \|x_m\|_{L^2}^2\right]
&\;\le\; \frac{L_{\mathrm{rem},j}^2\,(2 + \chi)}{4\,\mu_{5,\mathrm{eff},j}}\,u^2.
\end{aligned} \tag{4.5}
$$

**Theorem 3 (All-Dimension Quartic-in-$\sigma$ Parseval Bounds & Small-$u$ / Low-$\chi$ Closures for $\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}$).** *Across all 21 rational `g80` rows `0.7400..0.8860`:*
1. *(Dimension-free worst-kurtosis $\chi = 42$ small-$u$ cutoffs on `0.8300..0.8860`):* *By `Circular.gaussian_fourth_moment_le_44` (`Moment.lean`), $2 + \chi \le 44$ for every remote third-chaos polynomial $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$. On every closed row $j$ from `0.8300` to `0.8860` (`14` rows, where $E_{\max,15,j}^{\mathrm{ret,hi}} = 0 < \mathrm{room}_j$), the combined `ALL-15` quadratic allowance plus 5-remote-mode linear content gain satisfies*
   $$
   E_{\max,15,j}^{\mathrm{ret,hi}} + \frac{11\,L_{\mathrm{rem},j}^2}{\mu_{5,\mathrm{eff},j}}\,u^2 \;\le\; \mathrm{room}_j
   \qquad \forall\, u \in \bigl[0,\, u_{\mathrm{odd,DF},j}^{\mathrm{lo}}\bigr],
   \qquad
   u_{\mathrm{odd,DF},j}^{\mathrm{lo}} := \sqrt{\frac{(\mathrm{room}_j - E_{\max,15,j}^{\mathrm{ret,hi}})\,\mu_{5,\mathrm{eff},j}}{11\,L_{\mathrm{rem},j}^2}} \;>\; 0. \tag{4.6}
   $$
2. *(Full-piece low-kurtosis closure across all admissible $u$ on `P27` / `0.8860`):* *On top piece `P27` ($[0.882990, 0.886227]$, row `0.8860`, where $E_{\max,15}^{\mathrm{ret}} \equiv 0$ and Lean's `BufferedCubicRadius.lean` enforces $u \le u_{\mathrm{cap},27} := \frac{\pi}{4} - t_{a,27}^2$), (4.5) lies strictly below $\mathrm{room}_{27}$ across **all** $u \in [0, u_{\mathrm{cap},27}]$ whenever $\chi \le \chi_{P27}^{\mathrm{lo}} := \frac{4\,\mu_{5,\mathrm{eff},0.8860}\,\mathrm{room}_{27}}{L_{\mathrm{rem},0.8860}^2\,u_{\mathrm{cap},27}^2} - 2 > \frac{2}{5}$.* $\square$

---

## 5. Theorem 4: All-Dimension Arbitrary Finite-Amplitude `ALL-15` Closure on Extremal $\chi = 42$ 1D Wick-Junta Gate Points (`0.8300..0.8860`)

At Stage 0's pure-spike / 1D Wick-junta endpoint ($c = 1$ in `#751` / `#922`, attaining the maximum admissible third-chaos fourth cumulant $\chi(e_{2,1}) = \mathbb{E}|e_{2,1}(y_1)|^4 - 2 = 44 - 2 = 42$), the remote cubic driver is $q(y_1) = \sigma\,e_{2,1}(y_1)$ for $\sigma \in \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_j$. Retaining the coordinate-free cubic-$h$ defenders (`S0RG` / `SH8G` Theorem 1)
$$
D_{3,h}^{\mathrm{univ}}(z_1, y_1)
\;=\; \xi_1\,z_1\bigl(|y_1|^2 - 1\bigr) + \xi_2\,\bar{z}_1\,\frac{y_1^2}{\sqrt{2}}
\qquad (\xi_1, \xi_2 \in 10^{-6}\mathbb{Z}) \tag{5.1}
$$
inside $X_{\mathrm{tot}}(z_1, y) := D_{3,h}^{\mathrm{univ}}(z_1, y_1) + \sum_{m=0}^5 x_m(y)\,E_{\mathrm{odd},m}(z_1)$, note that $z_1 = E_{\mathrm{odd},0}(z_1)$ and $\bar{z}_1 = E_{\mathrm{odd},1}(z_1)$ lie directly in the first two coordinates of $\mathbb{E}_{\mathrm{odd}}(z_1)$, while the 1D remote basis modes $e_m(y_1) := (e_{2,2}, e_{3,1}, e_{1,1}, e_{2,0}, e_{0,2}, 1)(y_1)$ have radial envelopes $(e_{b,0}, \dots, e_{b,5})(T_y) = \bigl(\frac{T_y^2 - 4T_y + 2}{2},\, \frac{T_y(T_y - 3)}{\sqrt{6}},\, T_y - 1,\, \frac{T_y}{\sqrt{2}},\, \frac{T_y}{\sqrt{2}},\, 1\bigr)$ ($T_y = |y_1|^2$) in the $q(y_1)$-aligned frame. Applying Theorem 2 (`\kappa_{15}^{\mathrm{ret}} < 1, E_{\max,15}^{\mathrm{ret}} \equiv 0` across all 14 rows `0.8300..0.8860`) fiberwise at $s = s(y_1) = |q(y_1)|$ to `(P, X_{\mathrm{tot}})`, the 9 minus-swap modes have strictly negative net excess at arbitrary finite amplitude, while expanding $A(s)\mathbb{E}_z[|D_{3,h}^{\mathrm{univ}} + X|^2 / |A_+|] = A(s)\mathbb{E}_z[|D_{3,h}^{\mathrm{univ}}|^2/|A_+|] + 2 A(s)\mathbb{E}_z[\operatorname{Re}(\overline{D_{3,h}^{\mathrm{univ}}} X)/|A_+|] + A(s)\mathbb{E}_z[|X|^2/|A_+|]$ separates $D_{3,h}^{\mathrm{univ}}$ cleanly before applying Theorem 1(i)'s gauge-invariant zero-mean $K_{\mathrm{inv}}$ ($\mathbb{E}_y[K_{\mathrm{inv}}(\mathbf{x}(y))] = 0$) to $X$ alone. Because $e_m(y_1)$ is the unique $y_1$-only Wick basis monomial of $\mathcal{V}_m(\mathbb{C}^{n-1})$, decomposing $x_m(y) = c_m e_m(y_1) + x_m^\perp(y)$ ($x_m^\perp \perp e_m(y_1)$) yields $\mathbb{E}_{y_{\ge 2}}[x_m^\perp(y_1, y_{\ge 2}) \mid y_1] \equiv 0$ for every $y_1 \in \mathbb{C}$, so $x_m^\perp$ has identically zero linear coupling and $\mathbb{E}_{y_{\ge 2}}[|x_m(y)|^2 \mid y_1] = |c_m|^2 e_{b,m}(T_y)^2 + \mathbb{E}_{y_{\ge 2}}[|x_m^\perp|^2 \mid y_1] \ge |c_m|^2 e_{b,m}(T_y)^2$. Defining the fiber-averaged per-mode effective curvature $\mu_{5,m}^{\mathrm{junta}}(\sigma) := \max\bigl(\mu_{5,\mathrm{eff},j},\, \mathbb{E}_{y_1}[\mu_{5,\mathrm{slab}}(s(y_1)) e_{b,m}(T_y)^2]\bigr) \ge \mu_{5,\mathrm{eff},j}$ and maximizing explicitly over arbitrary all-dimension finite-amplitude $(x_0, \dots, x_4)$ (`14` remote non-$AB$ sectors) and $(x_0, \dots, x_5)$ (`15` non-$AB$ sectors) gives
$$
\begin{aligned}
\mathrm{gain}_{14}(\sigma; \xi_1, \xi_2)
&\;:=\; g_{d,0}\xi_1 + g_{d,1}\xi_2 + q_{d,0}\xi_1^2 + 2 q_{d,01}\xi_1\xi_2 + q_{d,1}\xi_2^2 + \sum_{m=0}^4 \frac{\bigl(b_m + a_{m,0}\xi_1 + a_{m,1}\xi_2\bigr)^2}{4\,\mu_{5,m}^{\mathrm{junta}}(\sigma)}, \\
\mathrm{gain}_{15}(\sigma; \xi_1, \xi_2)
&\;:=\; \mathrm{gain}_{14}(\sigma; \xi_1, \xi_2) + \frac{\bigl(b_5 - 2p_2\nu_{5,j} + a_{5,0}\xi_1 + a_{5,1}\xi_2\bigr)^2}{4\,\mu_{5,5}^{\mathrm{junta}}(\sigma)},
\end{aligned} \tag{5.2}
$$
where $q_{d,0} = p_1 + \mathbb{E}_{y_1}[A(s)(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{00}(T_y - 1)^2]$, $q_{d,1} = p_1 + \mathbb{E}_{y_1}[A(s)(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{11}(T_y^2/2)]$, $q_{d,01} = \mathbb{E}_{y_1}[A(s)(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{01}(T_y - 1)(T_y/\sqrt{2})]$, $g_{d,0} = \mathbb{E}_{y_1}[(G_0(s) - G_0(0))(T_y - 1)]$, $g_{d,1} = \mathbb{E}_{y_1}[G_1(s)(T_y/\sqrt{2})]$, $b_m = \mathbb{E}_{y_1}[(G_m(s) - \mathbf{1}_{m \in \{0,2\}} G_m(0)) e_{b,m}(T_y)]$, $a_{m,0} = 2\,\mathbb{E}_{y_1}[(A(s)(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{m,0} - \mathbf{1}_{m \in \{0,5\}} \bar{a}_{m,0}) e_{b,m}(T_y)(T_y - 1)]$, and $a_{m,1} = 2\,\mathbb{E}_{y_1}[(A(s)(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{m,1} - \mathbf{1}_{m=1} \bar{a}_{1,1}) e_{b,m}(T_y)(T_y/\sqrt{2})]$ for all $m \in \{0, \dots, 5\}$ (noting that in the $q(y_1)$-aligned frame, $q_m - 1 \in \{-2, 0, +2\}$ is even for every $m \in \{0, \dots, 5\}$, so $(\operatorname{sgn}(T_y - 2))^{q_m - 1} \equiv +1$ and opposite-charge entries $(N_{\mathbb{E}_{\mathrm{odd}}}(s))_{m,d}$ are nonzero for $s > 0$, while $\mathbb{E}_{T_y \sim \mathrm{Exp}(1)}[e_{b,0}] = \mathbb{E}[e_{b,2}] = \mathbb{E}[e_{b,0} e_{b,2}] = \mathbb{E}[e_{b,1} e_{b,3}] = 0$).

**Theorem 4 (All-Dimension Arbitrary Finite-Amplitude `ALL-15` Closure on All `56/56` Extremal $\chi = 42$ Junta Points).** *Across all `56` gate points (`14` closed rows `0.8300..0.8860` $\times$ `4` scales $\sigma \in \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_j$, all verified to satisfy $(1.1\sigma_j)^2 < \frac{\pi}{4} - t_{a,j}^2$):*
1. *(Strict closure below 1D Gaussian $\Lambda_{5,\mathrm{gauss}}(\sigma_{*,j})$):* *Binding $\sigma_{*,j} \in 4096^{-1}\mathbb{Z}_{\ge 0}$ bit-for-bit to landed `G80LC` `sig_star_dy` (including $\sigma_{*,j} = 0$ on `0.8750, 0.8800, 0.8860`), $\Lambda_{\mathrm{junta}}(\sigma) < \Lambda_{5,\mathrm{gauss}}(\sigma_{*,j})$ and $\frac{\mathrm{gain}_{14}(\sigma; \xi_1, \xi_2)}{\Lambda_{5,\mathrm{gauss}}(\sigma_{*,j}) - \Lambda_{\mathrm{junta}}(\sigma)} \le +0.8354 < 1$ hold across **all `56/56` points** (`\le +0.1825 < \frac{7}{20} = 0.35` across all `44/44` positive-saddle points `0.8300..0.8700`).*
2. *(Strict `< 7/20` 14-sector share & full 15-sector closure below landed `G80LC` $C_{\mathrm{cert},j}^*$):* *Across **all `56/56` points** (`0.8300..0.8860`), $\Lambda_{\mathrm{junta}}(\sigma) + \mathrm{gain}_{14} < C_{\mathrm{cert},j}^*$ and $\frac{\mathrm{gain}_{14}(\sigma; \xi_1, \xi_2)}{C_{\mathrm{cert},j}^* - \Lambda_{\mathrm{junta}}(\sigma)} \le +0.2620 < \frac{7}{20} = 0.35$, while across **all `44/44` points on `0.8400..0.8750`**,*
   $$
   \frac{\mathrm{gain}_{14}(\sigma; \xi_1, \xi_2)}{C_{\mathrm{cert},j}^* - \Lambda_{\mathrm{junta}}(\sigma)}
   \;\le\; +0.1838 \;<\; \frac{7}{20} \;=\; 0.35,
   $$
   *and across **all `56/56` points (`0.8300..0.8860`)**,*
   $$
   \Lambda_{\mathrm{junta}}(\sigma) + \mathrm{gain}_{15}(\sigma; \xi_1, \xi_2) \;<\; C_{\mathrm{cert},j}^*. \tag{5.3}
   $$
   $\square$

---

## 6. Theorem 5: Nonzero `(A, B)` First-Chaos Core Cross-Coupling

When both first-chaos $(A, B)$ modes $d(z_1; \rho) = (|z_1|^2 - 1 + \sigma_A)\rho_A + \frac{z_1^2}{\sqrt{2}}\overline{\rho_B} + \sigma_B \rho_B$ (with `G80H67` tilts $T_1 = (\frac{7}{20}, \frac{1}{8})$ and $T_2 = (\frac{2}{5}, \frac{3}{20})$, variance $V_r := \frac{1}{2}\mathbb{E}_y[|\rho_A(y)|^2 + |\rho_B(y)|^2]$, and linear `T_5` cost $2 p_1 V_r$ compensated by the row linear tilt when $\mathbb{E}_y[\rho_A(y)] = \mathbb{E}_y[\rho_B(y)] = 0$) are active simultaneously alongside all 15 non-$AB$ sectors (`17` sectors total), we keep the quadratic pure-cost cross-excess strictly separated from the companion linear phase/content and base `H5` terms (parallel to `H8FIN` §4):
- On the **unshifted** core $A_+(z_1; q(y))$ (items 1 and 3 below), because $d(-z_1; \rho) = +d(z_1; \rho)$ is even in $z_1$ and enters $(f, g)$ with signs $(+d, -d)$, substituting $z_1 \mapsto -z_1$ on the $g$-branch gives $A_-(-z_1; q) - d(-z_1; \rho) = -(A_+(z_1; q) + d(z_1; \rho))$, so $d + X$ enters both branches with the plus-swap sign ($|A_+(z_1; q) + P + (d + X)| + |A_+(z_1; q) - P + (d + X)|$). Applying `COUPLED.md` eq. (1) / `H8FIN` eq. (2.2) to $(P, d + X)$ bounds the **quadratic pure-cost** cross-excess while leaving the separate linear phase projections
  $$
  \mathcal{L}_{AB}(\rho; q) \;:=\; 2\,\mathbb{E}_{y,z_1}\Bigl[\operatorname{Re}\bigl(\overline{d(z_1; \rho(y))}\,\operatorname{ph} A_+(z_1; q(y))\bigr)\Bigr],
  \qquad
  \mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q) \;:=\; 2\,\mathbb{E}_{y,z_1}\Bigl[\operatorname{Re}\bigl(\overline{X(z_1, y)}\,\operatorname{ph} A_+(z_1; q(y))\bigr)\Bigr].
  $$
  Note that $\mathbb{E}_y[\rho_A(y)] = \mathbb{E}_y[\rho_B(y)] = 0$ does **not** make $\mathcal{L}_{AB}(\rho; q)$ vanish: aligning $q(y) = |q(y)| e^{i\alpha(y)}$ along $\mathbb{R}_{\ge 0}$ multiplies $\rho_A(y), \rho_B(y), \overline{\rho_B(y)}$ by sample-dependent phases $e^{\pm i\alpha(y)}$ that correlate with $|q(y)|$ (for example at $q(y_1) = \sigma e_{2,1}(y_1)$, $\rho_A(y_1) = y_1$). That linear projection $\mathcal{L}_{AB}(\rho; q)$ is precisely the first-chaos content functional controlled by `H6` (`G80H67`), while $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ is the odd-quintic linear content functional studied in Theorems 3–4.
- On the **shifted** core $Y_{\mathrm{sh}}(z_1; s, \rho) = A_+(z_1; s) + d(z_1; \rho)$ (items 2 and 4 below), the base core change $2\mathbb{E}_z|Y_{\mathrm{sh}}| - 2\mathbb{E}_z|A_+|$ plus row linear tilt belongs to `H5` + `H6`; item 2 bounds the full branch excess above $2\mathbb{E}_z|Y_{\mathrm{sh}}|$ directly via the triangle inequality, while item 4 bounds the $\epsilon$-regularized shifted-core **quadratic pure-cost remainder** via eqs. (2.14)–(2.15) (leaving the $\epsilon$-regularized linear term $2\operatorname{Re}\mathbb{E}_z[\bar{X} Y_{\mathrm{sh}} / \mu_\epsilon(Y_{\mathrm{sh}})]$ separate) and records $\mu_{5,\mathrm{eff}}^\epsilon$ under **global $y$-expectation** $\mathbb{E}_y[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\tilde{\mathbf{x}}(y)] = 0$.

Within this decomposition, we establish four complementary regimes:

1. **Unshifted two-step `KJSEC` all-17-sector large-$s$ quadratic pure-cost exterior ($s \ge s_{\mathrm{ext},17,j}^{\mathrm{hi}}$, zero `H5` quadratic margin consumed):**
   Applying `COUPLED.md` eq. (1) on the unshifted core $A_+(z; s)$ to $d + X$ at $L = \frac{6}{5}$ ($a_L = \frac{L}{2L - 1} = \frac{6}{7}$) and splitting $|d + X|^2 \le (1 + \theta)|d|^2 + (1 + \frac{1}{\theta})|X|^2$ at $\theta = \frac{1}{5}$ ($A_d = L(1 + \theta) = \frac{36}{25}$, $A_X = L(1 + \frac{1}{\theta}) = \frac{36}{5}$) decouples the **quadratic pure-cost** terms of all 17 sectors simultaneously with **zero `H5` quadratic margin consumed** on every slab $s \ge s_{\mathrm{ext},17,j}^{\mathrm{hi}}$ where
   $$
   \max\bigl(\lambda_{\max}(\tfrac{6}{7} U_9(s) + V_9(s)),\, \lambda_{\max}(U_9(s) + \tfrac{6}{7} V_9(s))\bigr) < 1, \quad
   \frac{36}{5}\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s)) < p_2, \quad
   \frac{36}{25}\lambda_{\max}(M_{AB}^\pm(s)) < p_1, \tag{6.1}
   $$
   where $M_{AB}^\pm(s)$ are the exact $2 \times 2$ real/imaginary $(A, B)$ Gram matrices $\mathbb{E}_z[|d(z; \rho)|^2 / |A_+(z; s)|] = \rho_x^\top M_{AB}^+(s)\rho_x + \rho_y^\top M_{AB}^-(s)\rho_y$. Across all 21 rows and both tilts, $s_{\mathrm{ext},17,j}^{\mathrm{hi}} \le +7.842 < 10$ (Table 7.1), with the $r_* \ge 9$ tail verified independently in pure `Fraction` arithmetic (`verify.py` lines 1741–1742).
2. **Shifted-core large-$|\rho|$ exterior ($|\rho| \ge R_{\mathrm{ext},17,j}^{\mathrm{hi}}$, consuming $\le \frac{1}{2}\mu_{g,j}|\rho|^2$):**
   Treating $Y_{\mathrm{sh}}(z; s, \rho) = A_+(z; s) + d(z; \rho)$ as the base core, the branchwise triangle inequality $|Y_{\mathrm{sh}} + P + X| - |Y_{\mathrm{sh}}| \le |P + X|$ and $|Y_{\mathrm{sh}} - P + X| - |Y_{\mathrm{sh}}| \le |P - X|$ combined with Cauchy–Schwarz and the parallelogram identity $|P + X|^2 + |P - X|^2 = 2|P|^2 + 2|X|^2$ yields on every fiber $(s, \rho)$:
   $$
   \mathbb{E}_z\Bigl[|Y_{\mathrm{sh}} + P + X| + |Y_{\mathrm{sh}} - P + X| - 2|Y_{\mathrm{sh}}|\Bigr]
   \;\le\; \mathbb{E}_z\Bigl[|P + X| + |P - X|\Bigr]
   \;\le\; 2\Bigl(\mathbb{E}_z|P|^2 + \mathbb{E}_z|X|^2\Bigr)^{1/2}
   \;\le\; 2\Bigl(L_{2,9}^{\mathrm{ret}}\|\mathbf{w}\|_2^2 + \|\mathbf{x}\|_2^2\Bigr)^{1/2}.
   $$
   Applying AM–GM $2\sqrt{U} \le \frac{1}{\lambda} + \lambda U$ at $\lambda := \frac{19/20}{L_{2,9}^{\mathrm{ret}}}$ (where $\lambda < p_2 - 1$ holds by `verify.py` line 894) yields unconditionally
   $$
   \mathbb{E}_z\Bigl[|Y_{\mathrm{sh}} + P + X| + |Y_{\mathrm{sh}} - P + X| - 2|Y_{\mathrm{sh}}|\Bigr] - \|\mathbf{w}\|_2^2 - p_2\|\mathbf{x}\|_2^2
   \;\le\; C_* - \frac{1}{20}\|\mathbf{w}\|_2^2 - \|\mathbf{x}\|_2^2,
   \qquad
   C_* := \frac{20}{19}\,L_{2,9}^{\mathrm{ret}} \;<\; 3.872. \tag{6.2}
   $$
   Hence whenever $|\rho| = \sqrt{|\rho_A|^2 + |\rho_B|^2} \ge R_{\mathrm{ext},17,j}^{\mathrm{hi}} := \sqrt{2 C_* / \mu_{g,j}}$, $C_* \le \frac{1}{2}\mu_{g,j}(|\rho_A|^2 + |\rho_B|^2)$ absorbs the entire 15-sector cross-excess above $2\mathbb{E}_z|Y_{\mathrm{sh}}|$ within at most half of `G80H67`'s `H5` quadratic secant margin.
3. **Zero-`H5` linear-in-$V_r$ small-energy quadratic pure-cost closure on `0.8300..0.8860` ($V_r \le V_{r,\mathrm{crit},j}^{\mathrm{lo}}$):**
   On all 14 closed rows `0.8300..0.8860`, on each slab $r_* \in [r_{\mathrm{lo}}, r_{\mathrm{hi}}]$ where $A_{\mathrm{sel}}(s) \in \mathcal{A}_{14}$ closes `ALL-15` with boosted curvature $\mu_{5,\mathrm{slab}}(s) > 0$ under global $\mathbb{E}_y[\tilde{\mathbf{x}}^* K_{\mathrm{inv}}\tilde{\mathbf{x}}] = 0$, splitting $A_{\mathrm{sel}}(s)|d + X|^2 \le A_{\mathrm{sel}}(s)(1 + \theta_{\mathrm{lo}})|X|^2 + A_{\mathrm{sel}}(s)(1 + \frac{1}{\theta_{\mathrm{lo}}})|d|^2$ with $\theta_{\mathrm{lo}}(s) := \frac{\mu_{5,\mathrm{slab}}(s)}{2 A_{\mathrm{sel}}(s)\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s))} > 0$ preserves $\ge \frac{1}{2}\mu_{5,\mathrm{slab}}(s)\|\mathbf{x}\|_2^2$ on $X$ in $y$-expectation while bounding the net $(A, B)$ quadratic pure-cost excess linearly by $2(K_{AB,\mathrm{lin},j}^{\mathrm{hi}} - p_1)V_r$, where $K_{AB,\mathrm{lin},j}^{\mathrm{hi}} := \sup_{s \ge 0} A_{\mathrm{sel}}(s)(1 + \frac{1}{\theta_{\mathrm{lo}}(s)})\lambda_{\max}(M_{AB}^\pm(s))$. Hence $V_r \le V_{r,\mathrm{crit},j}^{\mathrm{lo}} := \frac{\mathrm{room}_j}{2(K_{AB,\mathrm{lin},j}^{\mathrm{hi}} - p_1)}$ bounds the 17-sector quadratic pure-cost cross-excess inside `SH8G` piece room $\mathrm{room}_j$ with **zero `H5` quadratic margin consumed** (while $\mathcal{L}_{AB}$ and $\mathcal{L}_{\mathrm{odd}}$ remain in their separate `H6` and Theorem 3–4 layers).
4. **12 localized-$\mathbb{R}^3$ $\epsilon$-regularized shifted-core slices directly across $B_{\mathrm{crit},j}$:**
   At 12 representative rational points $(A_{\mathrm{sh}}, s, \rho_A, \rho_B, \epsilon, r_{\mathrm{cut}})$ across rows `0.8000, 0.8400, 0.8500, 0.8860` (Table 7.3) — `4/12` strictly subcritical ($|-b_{B,j} s + \overline{\rho_B}| < B_{\mathrm{crit},j}^{\mathrm{lo}} \le B_{\mathrm{crit},j}$) and `8/12` strictly supercritical ($|-b_{B,j} s + \overline{\rho_B}| \ge \frac{50}{141}(\ell_j + 2\beta_j) > B_{\mathrm{crit},j}$, `verify.py` lines 1803–1817) — `certify_shifted_slice_point` integrates all **4 quadrants** of $\mathbb{C}$ (explicitly verifying that integrated Gaussian mass on $r \in [0, 7.5]$ encloses $1 - e^{-56.25}$ to $< 10^{-4}$, plus analytical $r \ge 7.5$ tail $\frac{2\times 10^8 e^{-56.25}}{\epsilon}$) with piecewise regularization $\epsilon_{\mathrm{loc}}(z) = 0$ on cells where $|Y_{\mathrm{sh}}(z)|_{\mathrm{lo}} \ge r_{\mathrm{cut}} > \epsilon$ (`96` eighth-octave $\mathbb{R}^2$ coupled Bernstein/Triangle/SOS bins) and $\epsilon_{\mathrm{loc}}(z) = \epsilon > 0$ on near-root cells $|Y_{\mathrm{sh}}(z)|_{\mathrm{lo}} < r_{\mathrm{cut}}$ and $r \ge 7.5$ (`9` $\mathbb{R}^3$ Sharp Coupled SOS bins via Theorem 1(iii) eqs. (2.14)–(2.15)). Together with Theorem 1(i)'s $K_{\mathrm{inv}}$ on the real $12 \times 12$ Hermitian lift of $A_{\mathrm{sh}} N_{\mathbb{E}_{\mathrm{odd}}}^{\mathrm{sh},\epsilon} - K_{\mathrm{inv}}$ (recording the effective odd-quintic curvature under global $y$-expectation $\mathbb{E}_y[\tilde{\mathbf{x}}(y)^* K_{\mathrm{inv}}\tilde{\mathbf{x}}(y)] = 0$, rather than pointwise on a single deterministic vector $\mathbf{x} \in \mathbb{C}^6$) and an explicit all-$\tau \in [0, \infty)$ pure-SOS eigenvalue bound $\lambda_{18,\min}^{\mathrm{hi}} := \min_{\gamma \in G_{18}} \lambda_{\max}(\alpha_{A_{\mathrm{sh}}}(\gamma) U_{18} + \gamma V_{18}) \le +0.2187 \le 1$ (closing $\tau \ge 4$ without any uncoupled triangle bound, while 179 $\tau$-slabs close $\tau \in [0, 4]$), this certifies $\mu_{5,\mathrm{eff}}^\epsilon \ge +1.3401 > 1$ and normalized shifted-core quadratic pure-cost remainder $\delta_{AB}^\epsilon := \frac{\mathrm{total\_ex}^\epsilon}{|\rho_A|^2 + |\rho_B|^2} \le +0.4733\,\mu_{g,T_1} < \frac{1}{2}\mu_{g,T_1}$ (with the $\epsilon$-regularized linear term $2\operatorname{Re}\mathbb{E}_z[\bar{X} Y_{\mathrm{sh}} / \mu_\epsilon(Y_{\mathrm{sh}})]$ and base shifted-core cost $2\mathbb{E}_z|Y_{\mathrm{sh}}| - 2\mathbb{E}_z|A_+|$ remaining separate).

---

## 7. Zero-`<cmath>` `FE_UPWARD` Architecture, Certified Outward-Rounded Tables, and Reproducibility

### 7.1 Outward-Rounded C++17 Certifier Architecture (`certify_h8_general.cpp`)

1. **Zero `<cmath>`, zero `libm`, zero `strtod`/`atoi`, hardware `FE_UPWARD`:** Compiled with `-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread` and `#ifdef NDEBUG #error`. Hardware `FE_UPWARD` is enforced and runtime-probed on `main` and every worker `std::thread`, with ARM64/x86-64 inline assembly barriers on all interval operations, ULP-verified `sqrti`, alternating-Taylor `expneg`, Machin $\pi$, closed-form nilpotent `horner_biv12`, and interval-rounded midpoints and half-widths `I(0.5) * (I(a) ± I(b))` throughout (`nm -u` confirms `_fegetround` and `_fesetround` as the sole math-environment imports).
2. **Sub-ppm `2x2` GL + `Jet<4>` point-node convex secant / monotone tangent $\Psi_5(s)$ table:** For Theorem 4's 1D Wick-junta quadrature (and Theorem 3's $r_* \in [\frac{1}{8}, \frac{1}{2}]$ MVT remainder check), `eval_psi_node_gl2_j4` certifies $\Psi_5(s_k) = 2\mathbb{E}_z|A_+(z; s_k)|$, its monotone derivative floor $\Psi_5'(s_k) \ge 0$, and $G_m(s_k)$ at `521` shifted-polar point nodes $r_k \in [0, 25]$ (step $\frac{1}{8192}$ on $[0, \frac{1}{64}]$, $< 0.6\text{ ppm}$ node width), with Sterbenz-exact runtime `check_gl2_nodes` assertions verifying that every 2-point Gauss–Legendre node lies inside its interval enclosure under `FE_UPWARD`. By convexity and monotonicity of $s \mapsto \Psi_5(s)$ on $[0, \infty)$, `lookup_psi5_convex` encloses $\Psi_5([s_{\mathrm{lo}}, s_{\mathrm{hi}}])$ rigorously via monotone tangent lower bound at $s_{\mathrm{lo}}$ and convex secant upper bound at $s_{\mathrm{hi}}$.

### 7.2 Table 7.1: Outward-Rounded All-21-Row `H8GEN` Master Summary

All entries below are outward-rounded directly from [`result.json`](../../code/h8-general-g80-gemini-41f5/result.json) (`SHA-256(certify_h8_general.cpp) = 82a1dbedd911cc86c93aaea1105934424223ef4fc0d6ec5449de8d173a0f13a1`) via `python3 -IB -O verify.py --print-tables`. Upper bounds ($\mathrm{hi}$) are rounded upward (`ceil`); lower bounds ($\mathrm{lo}$) are rounded downward (`floor`); $\mathrm{sh}_{14}^{\mathrm{cert,hi}} := \max_{\sigma \in \{0.5, 0.9, 1, 1.1\}\sigma_j} \frac{\mathrm{gain}_{14}^{\mathrm{hi}}}{C_{\mathrm{cert},j}^* - \Lambda_{\mathrm{junta}}^{\mathrm{hi}}}$.

| Row | $Z_{\mathrm{ret}}^{\mathrm{hi}}$ | $\kappa_9^{\mathrm{ret,hi}}$ | $\kappa_{15}^{\mathrm{ret,hi}}$ | $E_{\max,15}^{\mathrm{ret,hi}}$ | $\mu_{5,\mathrm{eff}}^{\mathrm{lo}}$ | $L_{\mathrm{rem}}^{\mathrm{hi}}$ | $B_{\mathrm{crit}}^{\mathrm{lo}}$ | $s_{\mathrm{ext},17}^{\mathrm{T1,hi}}$ | $R_{\mathrm{ext},17}^{\mathrm{T1,hi}}$ | $\max\,\mathrm{sh}_{14}^{\mathrm{cert,hi}}$ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.7400` | `+1.08915` | `+1.12966` | `+1.210334` | `+0.019795` | `+0.2534` | `+6.922` | `+0.3122` | `+7.135` | `+5.581` | `—` |
| `0.7600` | `+1.05372` | `+1.08903` | `+1.166935` | `+0.013415` | `+0.2507` | `+6.585` | `+0.3281` | `+7.222` | `+5.239` | `—` |
| `0.7800` | `+1.01987` | `+1.05044` | `+1.126669` | `+0.008259` | `+0.2570` | `+6.268` | `+0.3443` | `+7.280` | `+4.967` | `—` |
| `0.7900` | `+1.00351` | `+1.03217` | `+1.106977` | `+0.006324` | `+0.2640` | `+6.117` | `+0.3525` | `+7.507` | `+4.850` | `—` |
| `0.8000` | `+0.98750` | `+0.99967` | `+1.067985` | `+0.003013` | `+0.2513` | `+5.911` | `+0.3607` | `+7.521` | `+4.744` | `—` |
| `0.8100` | `+0.97186` | `+0.99966` | `+1.065672` | `+0.003379` | `+0.2585` | `+5.826` | `+0.3690` | `+7.527` | `+4.646` | `—` |
| `0.8200` | `+0.95655` | `+0.99963` | `+1.064203` | `+0.002049` | `+0.2695` | `+5.687` | `+0.3773` | `+7.526` | `+4.558` | `—` |
| `0.8300` | `+0.94155` | `+0.99967` | `+0.999887` | `0` | `+0.4842` | `+5.551` | `+0.3857` | `+7.517` | `+4.476` | `+0.0629` |
| `0.8400` | `+0.92692` | `+0.99999` | `+0.999963` | `0` | `+2.0393` | `+5.451` | `+0.3942` | `+7.730` | `+4.400` | `+0.0888` |
| `0.8425` | `+0.92330` | `+0.99967` | `+0.999996` | `0` | `+2.0556` | `+5.417` | `+0.3963` | `+7.784` | `+4.382` | `+0.0743` |
| `0.8450` | `+0.91971` | `+0.99968` | `+0.999994` | `0` | `+2.1295` | `+5.384` | `+0.3984` | `+7.603` | `+4.364` | `+0.0796` |
| `0.8475` | `+0.91613` | `+0.99970` | `+0.999996` | `0` | `+2.0373` | `+5.351` | `+0.4006` | `+7.656` | `+4.346` | `+0.0833` |
| `0.8500` | `+0.91260` | `+0.99965` | `+0.999865` | `0` | `+2.0230` | `+5.319` | `+0.4027` | `+7.708` | `+4.329` | `+0.0872` |
| `0.8525` | `+0.90907` | `+0.99959` | `+0.999964` | `0` | `+2.0645` | `+5.287` | `+0.4048` | `+7.761` | `+4.312` | `+0.0934` |
| `0.8550` | `+0.90556` | `+0.99970` | `+0.999926` | `0` | `+2.0778` | `+5.255` | `+0.4070` | `+7.814` | `+4.296` | `+0.0980` |
| `0.8600` | `+0.89860` | `+0.99970` | `+0.999933` | `0` | `+2.1471` | `+5.191` | `+0.4113` | `+7.678` | `+4.264` | `+0.1127` |
| `0.8650` | `+0.89172` | `+0.99981` | `+0.999979` | `0` | `+2.0609` | `+5.129` | `+0.4156` | `+7.781` | `+4.233` | `+0.1313` |
| `0.8700` | `+0.88492` | `+0.99962` | `+0.999801` | `0` | `+2.2082` | `+5.067` | `+0.4199` | `+7.641` | `+4.203` | `+0.1549` |
| `0.8750` | `+0.87820` | `+0.99964` | `+0.999941` | `0` | `+2.0449` | `+5.006` | `+0.4242` | `+7.742` | `+4.174` | `+0.1838` |
| `0.8800` | `+0.87155` | `+0.99970` | `+0.999673` | `0` | `+2.0298` | `+4.946` | `+0.4285` | `+7.842` | `+4.147` | `+0.2227` |
| `0.8860` | `+0.86398` | `+0.99967` | `+0.999758` | `0` | `+2.2125` | `+4.890` | `+0.4338` | `+7.758` | `+4.115` | `+0.2620` |

### 7.3 Table 7.2: Pure-`Fraction` Lower-Row Sharpness ($\inf_{|c_{11}| < \sqrt{p_1/p_2}} Z_{\mathrm{ret}}(c_{11}) > 1$ on `0.7400..0.7900`)

Certified in pure zero-float `Fraction` arithmetic (`9,600` monotone Riemann panels on $[0, 6]$ + analytical $r \ge 6$ tail in `verify_Z_sharpness_and_rescue_pure_fraction`):

| Row | $\inf_{|c_{11}| < \sqrt{p_1/p_2}} Z_{\mathrm{ret}}(c_{11})$ lower bound | Verdict |
|---|---:|---|
| `0.7400` | `+1.084029` | $> 1$ (no single-mode $c_{11}$ closes $s = 0$) |
| `0.7600` | `+1.049902` | $> 1$ (no single-mode $c_{11}$ closes $s = 0$) |
| `0.7800` | `+1.017279` | $> 1$ (no single-mode $c_{11}$ closes $s = 0$) |
| `0.7900` | `+1.001505` | $> 1$ (no single-mode $c_{11}$ closes $s = 0$) |

### 7.4 Table 7.3: Certified Localized-$\mathbb{R}^3$ $\epsilon$-Regularized Shifted-Core Slices Across $B_{\mathrm{crit},j}$

| Row | $A_{\mathrm{sh}}$ | $s$ | $\rho_A$ | $\rho_B$ | $(\epsilon, r_{\mathrm{cut}})$ | $\mu_{5,\mathrm{eff}}^{\epsilon,\mathrm{lo}}$ | $\lambda_{18,\min}^{\mathrm{hi}}$ | $\delta_{AB}^{\epsilon,\mathrm{hi}}$ | $\delta_{AB}^{\epsilon,\mathrm{hi}} / \mu_{g,\mathrm{T1}}$ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.8000` | `11/5` | `0/1` | `(1/10, 0/1)` | `(3/10, 0/1)` | `(1/50, 1/10)` | `+3.3005` | `+0.1228` | `+0.14375` | `+0.4180` |
| `0.8000` | `12/5` | `1/4` | `(-1/4, 0/1)` | `(19/50, 0/1)` | `(3/100, 21/200)` | `+1.7244` | `+0.1822` | `+0.08948` | `+0.2602` |
| `0.8000` | `11/5` | `1/2` | `(0/1, 1/5)` | `(9/20, 0/1)` | `(1/25, 1/5)` | `+2.3803` | `+0.1822` | `+0.12746` | `+0.3707` |
| `0.8400` | `11/5` | `0/1` | `(1/10, 0/1)` | `(7/20, 0/1)` | `(1/50, 1/10)` | `+3.4126` | `+0.1177` | `+0.05323` | `+0.1332` |
| `0.8400` | `12/5` | `1/4` | `(-1/4, 0/1)` | `(21/50, 0/1)` | `(3/100, 21/200)` | `+1.8522` | `+0.1786` | `+0.06310` | `+0.1578` |
| `0.8400` | `11/5` | `1/2` | `(0/1, 1/5)` | `(1/2, 0/1)` | `(1/25, 1/5)` | `+2.4801` | `+0.1786` | `+0.09600` | `+0.2401` |
| `0.8500` | `11/5` | `0/1` | `(1/10, 0/1)` | `(7/20, 0/1)` | `(1/50, 1/10)` | `+3.4686` | `+0.1146` | `+0.03535` | `+0.0856` |
| `0.8500` | `12/5` | `1/4` | `(-1/4, 0/1)` | `(43/100, 0/1)` | `(3/100, 21/200)` | `+1.8871` | `+0.1777` | `+0.05797` | `+0.1404` |
| `0.8500` | `11/5` | `1/2` | `(0/1, 1/5)` | `(1/2, 0/1)` | `(1/25, 1/5)` | `+2.4721` | `+0.1797` | `+0.09480` | `+0.2296` |
| `0.8860` | `11/5` | `0/1` | `(1/10, 0/1)` | `(7/20, 0/1)` | `(1/50, 1/10)` | `+3.6397` | `+0.1050` | `+0.00141` | `+0.0031` |
| `0.8860` | `11/5` | `1/4` | `(0/1, 0/1)` | `(23/50, 0/1)` | `(1/20, 7/40)` | `+1.3401` | `+0.2187` | `+0.21639` | `+0.4733` |
| `0.8860` | `11/5` | `1/2` | `(0/1, 1/5)` | `(11/20, 0/1)` | `(1/25, 1/5)` | `+2.5454` | `+0.1769` | `+0.07468` | `+0.1634` |

### 7.5 Reproducibility Commands

```bash
# 1. Exact pure-Fraction verification (AST-audited zero float/Decimal/complex/assert, -IB and -IB -O):
python3 -IB research/higher-degree/code/h8-general-g80-gemini-41f5/verify.py --print-tables
python3 -IB -O research/higher-degree/code/h8-general-g80-gemini-41f5/verify.py --replay-banks

# 2. Live 45-control negative & corruption suite:
python3 -IB -O research/higher-degree/code/h8-general-g80-gemini-41f5/test_controls.py

# 3. Single-row (~6 min on 1 thread) or full 21-row (~2.0 h on 6 Xeon threads) bit-exact C++17 replay:
python3 -IB -O research/higher-degree/code/h8-general-g80-gemini-41f5/verify.py --replay-cpp --single-idx 20 --threads 1
python3 -IB -O research/higher-degree/code/h8-general-g80-gemini-41f5/verify.py --replay-cpp --threads 6
```
