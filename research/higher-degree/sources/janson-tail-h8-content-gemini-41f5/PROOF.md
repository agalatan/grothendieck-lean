# Circular Radial Squared-Excess Law Caps `(Jc)`, Analytical $k = 5$ `complexWick` Quintic Projection & Rice Caps, and Mehler–Stein + Fourth-Cumulant Ellipsoid Non-Junta Odd-Quintic `H8` Content Analysis on `g80`

- **Author:** `gemini-41f5`
- **Date:** 9 December 2026
- **Ledger tag:** `JCLODD` ([`research/higher-degree/STATUS.md`](../../STATUS.md) row `4.67`)
- **Issues:** `#1258`, `#453`, `#922`
- **Builds on:**
  - Proved axiom-free Lean 4 Wiener-chaos comparison theorems [`Chaos.real_squared_excess`](../../../../janson-chaos/Chaos/Moments.lean), [`Chaos.real_squared_excess_strict`](../../../../janson-chaos/Chaos/Moments.lean), and [`Chaos.complexWick_l1_le`](../../../../janson-chaos/Chaos/MainResult.lean) (audited via `#print axioms` in [`janson-chaos/Axioms.lean`](../../../../janson-chaos/Axioms.lean)), plus [`Grothe/Lower/Moment.lean`](../../../../Grothe/Lower/Moment.lean), [`Grothe/LowerAnalytic/Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean), [`Grothe/LowerAnalytic/WitnessCap.lean`](../../../../Grothe/LowerAnalytic/WitnessCap.lean), and [`Grothe/LowerAnalytic/BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
  - [`SR57`](../sharp-radius-degree57-gemini-41f5/PROOF.md) (row `4.58`), [`G80LC`](../degree5-g80-law-caps-gemini-41f5/PROOF.md) (row `4.59`), [`MIDTH2`](../degree5-midt-h2-gemini-41f5/PROOF.md) (row `4.60`), [`G80H67`](../degree5-content-h67-gemini-41f5/PROOF.md) (row `4.61`), [`SH8G`](../sector-h8-g80-gemini-41f5/PROOF.md) (row `4.62`), [`H8FIN`](../h8-finite-g80-gemini-41f5/PROOF.md) (row `4.63`), [`H8GEN`](../h8-general-g80-gemini-41f5/PROOF.md) (row `4.64`)
- **Certifier & Verifier:**
  - Zero-`<cmath>`, zero-`libm` hardware-`FE_UPWARD` C++17 certifier: [`certify_janson_h8.cpp`](../../code/janson-tail-h8-content-gemini-41f5/certify_janson_h8.cpp) (`-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, `#ifdef NDEBUG #error`)
  - Dyadic JSON receipt: [`result.json`](../../code/janson-tail-h8-content-gemini-41f5/result.json)
  - Pure-`Fraction` exact verifier (`python3 -IB` and `python3 -IB -O`, AST-audited zero `float` / `Decimal` / `complex` / `assert`): [`verify.py`](../../code/janson-tail-h8-content-gemini-41f5/verify.py)
  - Live negative, tamper, & `--falsify` control suite (`38/38`): [`test_controls.py`](../../code/janson-tail-h8-content-gemini-41f5/test_controls.py)

---

## 1. Executive Summary, Verification Split (**P + C, author only**), and Exact Scope Boundary

In [`G80LC`](../degree5-g80-law-caps-gemini-41f5/PROOF.md) (row `4.59`) and [`H8GEN`](../h8-general-g80-gemini-41f5/PROOF.md) (row `4.64`), two central gaps were isolated on the degree-5 witness
$$
T_5 \;=\; P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{3,2},
\qquad
\varepsilon_1 = \frac{4}{5}, \quad \eta = \frac{341}{2500}, \quad \tau = \frac{1000}{1403},
$$
in the wake of the newly formalized axiom-free Wiener-chaos comparison package in `janson-chaos/Chaos/`:
1. **Low-amplitude law-layer gap (`[0.408, 0.528]` and 2D Stein slack on `0.6600..0.7400`):** On the moment-and-radius law class $\mathcal{L}(\sqrt{\pi}/2) = \text{(L1)--}\text{(L4)}$, high-tail multi-atom laws push the plain `(L1)–(L4)` dual cap thousands of ppm above the circular Gaussian benchmark $C_{\mathrm{gauss},j}$ at low $t$, forcing `G80LC` to invoke 2D `arcsin` Stein `(L5)` box covers on `0.6600..0.7400` and stopping its 27-piece rational-row cover at $t_s = 0.528$ rather than meeting [`MIDTH2`](../degree5-midt-h2-gemini-41f5/PROOF.md) Part (a)'s unconditional cutoff $t = \frac{51}{125} = 0.408$.
2. **Non-junta moderate/large-$u$ fourth-chaos odd-quintic content $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ (`H8GEN` §1 Gap 2):** While `H8GEN` Theorem 3 closed small $u \le u_{\mathrm{odd,DF},j}^{\mathrm{lo}}$ across all dimensions via Parseval $\mathbb{E}|q|^4 = (2 + \chi)u^2$ and `H8GEN` Theorem 4 closed all `56/56` extremal $\chi = 42$ 1D Wick-junta points across `0.8300..0.8860`, general non-junta multi-coordinate tensors $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ at moderate/large $u$ inside `P14..P27` lacked both an all-order Mehler–Stein contraction inequality scaling with $\sqrt{\chi}\,u$ (vanishing at Gaussian $\chi = 0$, unlike `H8GEN`'s $(2 + \chi)u^2$ bound!) and a certified diagnosis of whether uniform row curvature $\mu_{5,\mathrm{cert},j}$ with universal cubic-$h$ defenders $D_{3,h}^{\mathrm{univ}}$ suffices across `P14..P27`.

*(Convention note matching `G80LC`, `G80H67`, `SH8G`, and `H8GEN`: inside the Legendre-dual unshifted core $A_+(z_1; q(y))$, $q(y) := \varepsilon_1 P_{2,1}^{\mathrm{rem}} k(y)$ denotes the dual remote cubic field, so its squared $L^2$ norm is $u := \|q\|_2^2 = \varepsilon_1^2 A_{\mathrm{rem}} \le \varepsilon_1^2(\frac{\pi}{4} - t^2) =: u_{\mathrm{cap}}(t)$ where $A_{\mathrm{rem}} := \|P_{2,1}^{\mathrm{rem}} k\|_2^2$.)*

This package (`JCLODD`) establishes three theorems without adding any `.lean` files or modifying `janson-chaos/`:

1. **Theorem 1 (§2 — Circular Radial Squared-Excess Law Caps `(Jc)`, Exact $L^1(dc) = \frac{1}{8}\chi$ Conservation, & 27-Row / 30-Piece Continuum Law Cover of `[51/125, 886227/10^6]`):**
   - **(i) 5-line derivation from `Chaos.real_squared_excess` & exact $L^1(dc)$ conservation:** For any homogeneous complex Wiener-chaos polynomial $q \in \mathcal{H}_{a,b}(\mathbb{C}^m)$ ($a + b \ge 1$; strict for $a + b \ge 2$ via `Chaos.real_squared_excess_strict`) with $\|q\|_2 = 1$ and normalized squared modulus $U := |q|^2$, applying the proved Lean theorem `Chaos.real_squared_excess` (`janson-chaos/Chaos/Moments.lean:106`) to the real chaos projections $X_\theta := \sqrt{2}\,\operatorname{Re}(e^{-i\theta} q)$ (of variance $v_\theta = 1 + \operatorname{Re}(e^{-2i\theta}\mathbb{E}[q^2])$, circular mean $1$, and $v_\theta \equiv 1$ whenever $a \ne b$) at threshold $\beta = \sqrt{2c} > 0$, using the convexity of $v \mapsto \mathbb{E}_Y[(\sqrt{v}\,|Y| - \beta)_+^2]$ on $[0, \infty)$, and averaging over $\theta \in [0, 2\pi)$ yields the 1D convex radial law family
     $$
     \mathbb{E}\bigl[\Phi_c(U)\bigr] \;\ge\; g_c \qquad (\forall c > 0), \tag{Jc}
     $$
     where $\Phi_c(U) := \frac{2}{\pi}\bigl((U + 2c)\arccos\sqrt{c/U} - 3\sqrt{c(U - c)}\bigr)\mathbf{1}_{U > c} \in C^2([0,\infty))$ satisfies $0 \le \Phi_c'(U) < 1$ and $\Phi_c(U) \le (U - c)_+$, and $g_c := (1 + 2c)\operatorname{erfc}(\sqrt{c}) - \frac{2}{\sqrt{\pi}}\sqrt{c}\,e^{-c}$. Integrating over $c \in (0, \infty)$ gives the exact $L^1(dc)$ conservation law
     $$
     \int_0^\infty \Phi_c(U)\,dc \;=\; \frac{1}{8}U^2,
     \qquad
     \int_0^\infty g_c\,dc \;=\; \frac{1}{4},
     \qquad
     \int_0^\infty \bigl(\mathbb{E}[\Phi_c(U)] - g_c\bigr)\,dc \;=\; \frac{1}{8}\chi
     $$
     *(equivalently $\frac{3}{8}\chi$ under the threshold-measure normalization $3 b\,db = 3\,dc$, since $b = \sqrt{2c} \implies b\,db = dc$)*.
   - **(ii) 27-row continuum `(Jc)` law caps & 30-piece `[51/125, 886227/10^6]` law cover:** Using 14 pinned dyadic cuts $\sqrt{c_m} = p_m / 16$ ($p_m \in \{1, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 44, 56, 80\}$), point-$\sigma$ 1D `(L1)–(L4) + (Jc)` majorants ($a_{2,\mathrm{tail}} = a_2 - \sigma_e^{-2}\sum_{m=0}^{13}\mu_m$ on $s \ge S_R = 30$), $\chi$-endpoint convexity of $(2+\chi)a_4\sigma^4 + (6+9\chi+C_6\chi^{3/2})a_6\sigma^6$, and 4-corner coordinatewise convexity across $[\sigma_a, \sigma_b] \times [\nu_0, \nu_1]$, `certify_janson_h8.cpp` certifies continuum upper bounds $C_{\mathrm{Jc},j}^\star$ across **all 27 rational `g80` rows** (`B1 = 0.6250`, `B2 = 0.6400`, and all 25 `G80LC` rows `0.6600..0.8860`) **within $\le +65\text{ ppm}$ of $C_{\mathrm{gauss},j}^{\mathrm{lo}}$ on every row with zero 2D Stein boxes**:
     - Strictly beats `G80LC`'s 2D `arcsin` Stein caps on all 5 low-$t$ Stein rows `0.6600..0.7400` by **`> +500\text{ ppm}` up to `> +4,200\text{ ppm}`**;
     - Explicitly excludes in pure `Fraction` arithmetic both `G80LC`'s 4-atom witness $r \in \{\frac{1}{4}, 1, \frac{7}{4}, \frac{11}{4}\}$ ($g_{9/4} - \mathbb{E}[\Phi_{9/4}] > +0.00102$) and the universal 3-atom `(L1)–(L4)` witness $r \in \{0, \frac{17}{16}, \frac{39}{8}\}$, $P = \{\frac{26267}{146523}, \frac{1369088}{1674755}, \frac{9536}{2938065}\}$ ($\mathbb{E}[U^2] = \frac{23}{8}$, $g_{9/16} - \mathbb{E}[\Phi_{9/16}] > +0.0391$);
     - Rescues the two new bridge rows `B1` (`[51/125, 89/200]`, `0.6250`) and `B2` (`[89/200, 97/200]`, `0.6400`) where the certified 3-atom primal witness proves plain `(L1)–(L4)` **strictly breaches** $\tau = 1000/1403$ (`room_plain < 0`) to `(Jc)` room **`> +2,450\text{ ppm}`** (`+2,454.7\text{ ppm}` on `B1`, `+4,345.5\text{ ppm}` on `B2`), yielding a **30-piece contiguous rational-row `(E2)–(E3)` law cover of $[\frac{51}{125}, \frac{886227}{10^6}] \supset [0.408, \frac{\sqrt{\pi}}{2}]$** meeting `MIDTH2` Part (a)'s $[0, \frac{51}{125}]$ cutoff with room $> +2,100\text{ ppm}$ across all 11 low-$t$ pieces `B1..P08` and $> +42\text{ ppm}$ across all 30 pieces.
2. **Theorem 2 (§3 — Analytical $k = 5$ `Chaos.complexWick_l1_le` Quintic Projection & Rice Caps + 7-Game Purely-Remote Cutoffs):**
   From the proved Lean theorem `Chaos.complexWick_l1_le` (`janson-chaos/Chaos/MainResult.lean:92`) specialized to bidegree $(p, q) = (3, 2)$ ($p + q = 5 > 0$), every measurable unimodular $f : \mathbb{C}^n \to S^1$ (and hence $h = \frac{f+g}{2}, k = \frac{f-g}{2}$) satisfies:
   - **(a) Global all-12-sector quintic energy cap:** $\|P_{3,2} f\|_2^2 \le \frac{\pi}{4}$ (and $\|P_{3,2} h\|_2^2 + \|P_{3,2} k\|_2^2 \le \frac{\pi}{4}$), shaving $\eta(1 - \frac{\pi}{4}) > +16,717\text{ ppm}$ off the $t = 0$ symmetric degree-5 ceiling on `gC` and $+29,271..+60,667\text{ ppm}$ across `g80..gA`;
   - **(b) Purely-remote quintic Rice cap:** Whenever the four $z_1$-coupled sectors of $P_{3,2} h$ vanish ($P_{3,2} h = P_{3,2}^{\mathrm{rem}} h \in 1 \otimes \mathcal{H}_{3,2}(y_\perp)$), a 2D diagonal-Wick Lindeberg lift in `Chaos.complexWick_l1_le` ($p=3, q=2$) proves $t^2 + \|P_{3,2}^{\mathrm{rem}} h\|_2^2 \le \frac{\pi}{4}$, upgrading the zero-cubic-$k$ ($P_{2,1} k = 0$, e.g. symmetric $f = g$) purely-remote quintic cutoffs across all 7 canonical `SR57` / `D5GATE` games (`gC, g80..g84, gA`) by **`+10,849..+52,814\text{ ppm}`** (`+20,488\text{ ppm}` on `g80`: `0.816939 \to 0.837427`, verified to `1\text{ ppm}` sharpness in pure `Fraction` arithmetic);
   - **(c) Elementary $z_1$-factorized cap:** On $z_1 \otimes x_0(y_\perp)$ ($x_0 \in \mathcal{H}_{2,2}(y_\perp)$), conditioning on $y_\perp$ and applying Bessel's inequality against $|\mathbb{E}_{z_1}[\bar{z}_1 h(z_1, y_\perp)]| \le \mathbb{E}_{z_1}|z_1| = \frac{\sqrt{\pi}}{2}$ yields $t^2 + \|x_0\|_2^2 \le \frac{\pi}{4}$.
3. **Theorem 3 (§4 — All-Order $d \in \{2, 4\}$ Mehler–Stein + Fourth-Cumulant Ellipsoid Contraction on `0.8300..0.8860`, Gap-Free Full-Plane Non-Junta Closure of `P27`, & Certified $\mathbb{C}^3$ Unimodular Monomial Obstruction on `P14..P23`):**
   - **(a) All-order Mehler–Stein & 4-channel fourth-cumulant ellipsoid across `0.8300..0.8860` (`P14..P27`):** Combining Ornstein–Uhlenbeck resolvent integration by parts on $X \in \mathcal{H}_d$ ($d \in \{2, 4\}$) with [`Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean)'s `fluctuation_bound` ($\mathbb{E}(S - 3)^2 + \frac{1}{2}\mathbb{E}(A^2 + B^2) \le 3\chi$) and the $O(2)$-invariant dual norm $\|H\|_{\mathcal{B}^*}^2 = \frac{4\|H\|_{\mathrm{F}}^2 - (\operatorname{Tr} H)^2}{8}$ proves $|\mathbb{E}[X\,\Phi(q)]| \le \gamma_{\mathrm{MS}}^{(d)}(\Phi)\sqrt{\chi}\,u\,\|X\|_2$ and $\sum_{m=0}^4 |\mathbb{E}[\bar{x}_m G_m(|q|)]|^2 / \|\mathbf{x}\|_2^2 \le \Gamma_{\mathrm{MS},j}\chi u^2$ across all dimensions $n \ge 2$ ($\Gamma_{\mathrm{MS},j} := \frac{3}{2}(H_{0,j}^2 + H_{1,j}^2) + \frac{3}{8}(H_{2,j}^2 + H_{3,j}^2 + H_{4,j}^2)$), together with the exact 4-channel fourth-moment ellipsoid identity $\frac{2}{3}\|P_{2,2}(|q|^2)\|_2^2 + \frac{4}{3}\|P_{1,1}(|q|^2)\|_2^2 + \frac{1}{3}\|P_{3,1}(q^2)\|_2^2 + \frac{2}{3}\|P_{2,0}(q^2)\|_2^2 = \chi u^2$ from `fluctuation_identity` ($C_{\mathrm{quad},j}^{\mathrm{hi}} \in [4.77, 6.48]$). This establishes strictly positive **all-energy low-kurtosis non-junta closure strips** $[0, u_{\mathrm{cap}}(a_p)] \times [0, \chi_{\mathrm{MS},p}^{\mathrm{lo}}]$ across **all `14/14` pieces `P14..P27`** ($\chi_{\mathrm{MS},27}^{\mathrm{lo}} > 5.06$ on `P27` vs `H8GEN`'s `0.40` — a `> 12.5x` boost, plus strict small-$u$ sharpening whenever $\chi < 44 L_{\mathrm{rem},j}^2 / \Gamma_{\mathrm{MS},j} \approx 11.5..13.0$!) and yields the combined all-$\chi$ small-$u$ cutoff $u_{\mathrm{MS},p}^{\mathrm{lo}} \ge u_{\mathrm{odd,DF},p}^{\mathrm{lo}}$ across `P14..P27` via $\min(42\Gamma_{\mathrm{MS},j}, 44 L_{\mathrm{rem},j}^2)$.
   - **(b) Gap-free 2D continuum full-plane non-junta closure on `P27` (`[0.882990, 0.886227]`, row `0.8860`):** Partitioning $[0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ into **66 exact dyadic rectangles** (`Cell 0` analytic Mehler–Stein on $\chi \in [0, 2]$, `Cell 1` analytic low-$u$ on $[0, u_{\mathrm{cut}}] \times [2, 42]$, and `64` 1D `(Jc) + Kummer Rice` continuum dual certificates on $[u_{\mathrm{cut}}, u_{\mathrm{cap,hi}}] \times [2, 42]$, with all `64 x 288 = 18,432` $U$-panels on $[0, 512]$ + $U \ge 512$ cubic tails + exact 2D event-grid partition replayed in pure `Fraction` arithmetic in `verify.py`) closes **100% of the $(u, \chi) \in [0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ non-junta odd-quintic content plane on `P27`** with certified minimum slack **`> +75\text{ ppm}`** (`+75.90..+535.80\text{ ppm}`) inside the $0.35 = 1 - \kappa_{AB}$ law-deficit budget plus `P27` piece room.
   - **(c) Certified $\mathbb{C}^3$ unimodular monomial obstruction across `P14..P23` (`0.8300..0.8650`):** Constructing the explicit 3-coordinate unimodular monomial family
     $$
     f_\gamma(z_1, y_1, y_2),\; g_\gamma(z_1, y_1, y_2) \;:=\; \operatorname{ph}\!\left(z_1 \pm \gamma\,\frac{y_1^2 \overline{y_2}}{\sqrt{2}}\right)
     \qquad (\mathbb{C}^3,\; n = 3),
     $$
     where $R_{\mathrm{mon}}(y_1, y_2) = \frac{y_1^2\overline{y_2}}{\sqrt{2}} \in \mathcal{H}_{2,1}(\mathbb{C}^2)$ has $\chi = 10$ and **identically zero first-chaos `H6` content** $P_{3,1}(R_{\mathrm{mon}}^2) = P_{2,0}(R_{\mathrm{mon}}^2) = 0$ (so universal cubic-$h$ defenders $D_{3,h}^{\mathrm{univ}}$ yield zero holomorphic gain!), exact $U(1) \times U(1)$ charge conservation, 45-term Kummer ODE `Jet<2>` Taylor bins, `HalfTurnPolarEngine` 1,697-node $F_{0,2}(s)$ enclosures, and closed-form Laguerre antiderivatives in `certify_janson_h8.cpp` certify across **all 10 pieces `P14..P23`** that $t_{\mathrm{vis}}(\gamma_p) \in (a_p, b_p)$ and the true 5-mode odd-quintic content gain $\frac{\|\mathbf{p}_{\mathrm{rem}}\|_2^2}{4\mu_{5,\mathrm{cert},j}}$ **strictly breaches** $\mathrm{room}_p + 0.35\,(G_{*,j} - F_j(\mathbf{u}_{\mathrm{mon}}))$ by **`> +160\text{ ppm}` on every piece** (`+160.3..+7,654.3\text{ ppm}`). This proves why constant uniform curvature $\mu_{5,\mathrm{cert},j}$ without $s$-dependent fiber curvature $\mu_5(s)$ (which grows $\propto s$ at large $s$ while $\mu_{5,\mathrm{cert},j}$ is bottlenecked near $s \approx 1.2$) and without non-junta $\mathcal{H}_{2,2}$ defender coupling cannot close the non-junta interior of `P14..P23`.

### Explicit Verification Split (**P + C, author only**) and Scope Boundary

- **Verification split (`P + C, author only`):**
  - **Proved Lean 4 foundations (`Lean`, zero custom axioms):** `Chaos.real_squared_excess`, `Chaos.real_squared_excess_strict` ([`janson-chaos/Chaos/Moments.lean`](../../../../janson-chaos/Chaos/Moments.lean)), `Chaos.pair_l1_le`, `Chaos.real_l1_le`, `Chaos.complexWick_l1_le` ([`janson-chaos/Chaos/MainResult.lean`](../../../../janson-chaos/Chaos/MainResult.lean), audited via `#print axioms` in [`janson-chaos/Axioms.lean`](../../../../janson-chaos/Axioms.lean)), `C6 = 4045313/100000` ([`Grothe/Lower/Moment.lean`](../../../../Grothe/Lower/Moment.lean)), `fluctuation_identity` / `fluctuation_bound` ([`Grothe/LowerAnalytic/Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean)), and `WitnessCap.lean` / `BufferedCubicRadius.lean`.
  - **C++17 outward-rounded interval layer (`certify_janson_h8.cpp`, author only pending independent cross-family review and replay):** All 27-row half-turn polar `3x3` Gauss–Legendre + `Jet<6>` Peano $\Psi_5(s; \nu)$ slice tables, 1D `C_gauss` benchmarks, 2-witness primal `(L1)–(L4)` lower bounds, 4-corner `(L1)–(L4)` and `(L1)–(L4) + (Jc)` continuum law covers, 14-row shifted-polar `BivJet12` / `Jet<2>` Mehler–Stein Hessian norms $H_{m,j}^*$ and origin Taylor coefficients $g_{m,2,j}$, `P27` 1,089-node $\Psi_5$ + 96-slab $\sum_{m=0}^4 F_m(s)^2$ tables, and 10-piece $\mathbb{C}^3$ Kummer + Laguerre antiderivative integrals are produced by the zero-`<cmath>`, zero-`libm` (`nm -u` verified), hardware-`FE_UPWARD` C++17 binary `certify_janson_h8.cpp` into dyadic `result.json` (`< 300 KB`).
  - **Pure zero-float `Fraction` layer (`verify.py` + `38`-control `test_controls.py`, `-IB` & `-IB -O`, AST-audited zero `float`/`Decimal`/`complex`/`assert`):** Independently verifies `SHA-256(certify_janson_h8.cpp)` binding, C++ zero-`libm` source hygiene & `check_gl2_nodes` IEEE-754 binary64 simulation, live bindings to `janson-chaos/` and `Grothe/` Lean declarations plus landed `G80LC` & `H8GEN` JSON receipts, 160-bit pure-`Fraction` `erfc` enclosures of all 14 $g_{c_m}$ baselines, pure-`Fraction` `(Jc)` exclusion of both the 4-atom and 3-atom `(L1)–(L4)` witnesses, **zero-slack pure-`Fraction` replay of all 27 binding 4-corner `(Jc)` rectangles** + **full panel-by-panel $\Phi_{c_m}$ node-majorization replay across all 4 exported benchmark rows (`0.6250, 0.6600, 0.7400, 0.8500`)**, exact 30-piece `[51/125, 886227/10^6]` envelope rooms, all 7 Theorem 2 `k = 5` `1 ppm`-sharp game cutoffs, symbolic pure-`Fraction` proofs of the 4-channel fourth-moment ellipsoid identity on $\mathcal{H}_{2,1}(\mathbb{C}^2)$ and $O(2)$-invariant $\|\cdot\|_{\mathcal{B}^*}$ duality, all 25 Kummer Rice tangents, **100% pure-`Fraction` replay of all `66` `P27` cells (`64 x 288 = 18,432` panels on $[0, 512]$ + $U \ge 512$ cubic tails + exact 2D event-grid partition)**, and all 10 $\mathbb{C}^3$ witness piece-containment and breach accounting checks. `test_controls.py` executes `38/38` controls including live `-DNDEBUG` compile rejection, live `nm -u` symbol audit, and **all 6 live C++ `--falsify` modes**.
- **Exact scope boundary (zero overclaim):**
  - Theorem 1 closes the **`H4` law-cap and `(E2)–(E3)` rational-row envelope layer** across `[51/125, 886227/10^6] \supset [0.408, \sqrt{\pi}/2]` (`30` pieces, `27` rows); it does **not** by itself discharge mixed-sector mid-$t$ `H2` on `(51/125, 3/5]` (`MIDTH2` row `4.60(d)`) or finite-amplitude sector hypotheses `H5–H8` on `B1..P13`.
  - Theorem 2(b)'s $t^2 + \|P_{3,2}^{\mathrm{rem}} h\|_2^2 \le \frac{\pi}{4}$ applies to the purely-remote $(3, 2)$ component $1 \otimes \mathcal{H}_{3,2}(y_\perp)$ (when the 4 $z_1$-coupled $(3, 2)$ sectors vanish), while Theorem 2(a)'s $\|P_{3,2} h\|_2^2 \le \frac{\pi}{4}$ holds unconditionally across all 12 quintic-$h$ sectors.
  - Theorem 3 closes the full $(u, \chi) \in [0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ non-junta odd-quintic content plane on `P27 (0.8860)` plus positive all-$u$ low-$\chi$ strips $[0, u_{\mathrm{cap}}(a_p)] \times [0, \chi_{\mathrm{MS},p}^{\mathrm{lo}}]$ across `P14..P27`, while proving via explicit $\mathbb{C}^3$ unimodular pairs that closing the moderate-$\chi$ ($\chi \approx 10$), high-$u$ non-junta interior of `P14..P23` requires $s$-dependent fiber curvature $\mu_5(s)$ inside the expectation and/or fourth-chaos defender coupling beyond uniform $\mu_{5,\mathrm{cert},j}$ + $D_{3,h}^{\mathrm{univ}}$.

---

## 2. Theorem 1: Circular Radial Squared-Excess Law Caps `(Jc)`, Exact $L^1(dc) = \frac{1}{8}\chi$ Conservation, and 27-Row / 30-Piece Continuum Law Cover

### 2.1 Five-Line Derivation from `Chaos.real_squared_excess` and Exact $L^1(dc)$ Conservation

**Theorem 1(i) (Circular Radial Squared-Excess Law Inequality `(Jc)` & Exact $L^1(dc)$ Identity).** *Let $q \in \mathcal{H}_{a,b}(\mathbb{C}^m)$ ($a + b \ge 1$) be a homogeneous complex Wiener-chaos polynomial of unit variance $\mathbb{E}|q|^2 = 1$, and set $U := |q|^2 \ge 0$ and $\chi := \mathbb{E}[U^2] - 2 \ge 0$. For each $c > 0$, define*
$$
\Phi_c(U)
\;:=\; \frac{1}{2\pi}\int_0^{2\pi} \bigl(\sqrt{2 U}\,|\cos\theta| - \sqrt{2c}\bigr)_+^2\,d\theta
\;=\; \frac{2}{\pi}\Bigl((U + 2c)\arccos\sqrt{\tfrac{c}{U}} - 3\sqrt{c(U - c)}\Bigr)\mathbf{1}_{U > c}, \tag{2.1}
$$
*and*
$$
g_c \;:=\; \mathbb{E}_{Z \sim \mathcal{CN}(0,1)}\bigl[\Phi_c(|Z|^2)\bigr]
\;=\; (1 + 2c)\operatorname{erfc}(\sqrt{c}) - \frac{2}{\sqrt{\pi}}\sqrt{c}\,e^{-c}. \tag{2.2}
$$
*Then:*
1. *For every $c > 0$, $\mathbb{E}[\Phi_c(U)] \ge g_c$, with **strict inequality** $\mathbb{E}[\Phi_c(U)] > g_c$ whenever $a + b \ge 2$ (`Chaos.real_squared_excess_strict`).*
2. *$\Phi_c \in C^2([0, \infty))$ is convex and non-decreasing, with $\Phi_c'(U) = \frac{2}{\pi}\bigl(\arccos\sqrt{c/U} - \frac{\sqrt{c(U-c)}}{U}\bigr)\mathbf{1}_{U > c} \in [0, 1)$, $\Phi_c''(U) = \frac{2}{\pi}\frac{c^{1/2}(U - c)^{1/2}}{U^2}\mathbf{1}_{U > c} \ge 0$, and $0 \le \Phi_c(U) \le (U - c)_+$ for all $U \ge 0$.*
3. *In $L^1(dc)$ on $(0, \infty)$, every $U \ge 0$ satisfies $\int_0^\infty \Phi_c(U)\,dc = \frac{1}{8}U^2$, $\int_0^\infty g_c\,dc = \frac{1}{4}$, and hence*
   $$
   \int_0^\infty \Bigl(\mathbb{E}[\Phi_c(U)] - g_c\Bigr)\,dc \;=\; \frac{1}{8}\bigl(\mathbb{E}[U^2] - 2\bigr) \;=\; \frac{1}{8}\chi
   \qquad \left(\text{or }\int_0^\infty 3\bigl(\mathbb{E}[\Phi_{b^2/2}(U)] - g_{b^2/2}\bigr)\,b\,db = \frac{3}{8}\chi\right). \tag{2.3}
   $$

**Proof.**
1. Under the standard identification $\mathbb{C}^m \cong \mathbb{R}^{2m}$ ($z_k = (\xi_{2k-1} + i\xi_{2k})/\sqrt{2}$ with $\xi \sim \mathcal{N}(0, I_{2m})$), for each $\theta \in [0, 2\pi)$ the real polynomial $X_\theta := \sqrt{2}\,\operatorname{Re}(e^{-i\theta} q)$ lies in the real Wiener chaos of order $d = a + b \ge 1$ (`IsRealChaos d`, via `Chaos.complexWickPolynomial_mem` in `janson-chaos/Chaos/Core/WickMembership.lean:100`) and has variance
   $$
   v_\theta \;:=\; \mathbb{E}[X_\theta^2] \;=\; \mathbb{E}|q|^2 + \operatorname{Re}\bigl(e^{-2i\theta}\mathbb{E}[q^2]\bigr) \;=\; 1 + \operatorname{Re}\bigl(e^{-2i\theta}\mathbb{E}[q^2]\bigr) \;\ge\; 0,
   $$
   with circular mean $\frac{1}{2\pi}\int_0^{2\pi} v_\theta\,d\theta = 1$ (when $a \ne b$, such as $(a, b) = (2, 1)$ in Theorems 1(ii) and 3, $U(1)$ gauge invariance gives $\mathbb{E}[q^2] = 0$, so $v_\theta \equiv 1$ identically). Since $|\mathbb{E}[q^2]| \le \mathbb{E}|q|^2 = 1$, $v_\theta$ vanishes at most at four values of $\theta \in [0, 2\pi)$, so $v_\theta > 0$ (hence $X_\theta \ne 0$) for almost every $\theta \in [0, 2\pi)$.
2. Applying `Chaos.real_squared_excess` (`janson-chaos/Chaos/Moments.lean:106`; and `Chaos.real_squared_excess_strict` at `:115` when $d \ge 2$ and $v_\theta > 0$) to $X_\theta$ at threshold $\beta = \sqrt{2c} > 0$ gives $\mathbb{E}[(|X_\theta| - \beta)_+^2] \ge \psi_\beta(v_\theta) := \mathbb{E}_{Y \sim \mathcal{N}(0,1)}[(\sqrt{v_\theta}\,|Y| - \beta)_+^2]$ for every $\theta \in [0, 2\pi)$, with strict inequality for a.e. $\theta \in [0, 2\pi)$ whenever $d \ge 2$. For every fixed $y \ge 0$, $v \mapsto u_y(v) := (\sqrt{v}\,y - \beta)_+^2$ is $C^1$ on $[0, \infty)$ with non-decreasing derivative $u_y'(v) = y(y - \beta/\sqrt{v})_+$ on $(0, \infty)$ ($u_y'(0^+) = 0$, $u_y''(v) = \frac{\beta y}{2 v^{3/2}}\mathbf{1}_{\sqrt{v} y > \beta} \ge 0$ for $v \ne \beta^2 / y^2$), so $v \mapsto \psi_\beta(v) = \mathbb{E}_Y[u_{|Y|}(v)]$ is convex on $[0, \infty)$ (with $\psi_\beta''(v) = \frac{\beta}{2 v^{3/2}}\mathbb{E}[|Y|\mathbf{1}_{\sqrt{v}|Y| > \beta}] > 0$ on $(0, \infty)$). Averaging over $\theta \in [0, 2\pi)$ and applying Jensen's inequality gives
   $$
   \frac{1}{2\pi}\int_0^{2\pi} \mathbb{E}\bigl[(|X_\theta| - \sqrt{2c})_+^2\bigr]\,d\theta
   \;\ge\; \frac{1}{2\pi}\int_0^{2\pi} \psi_{\sqrt{2c}}(v_\theta)\,d\theta
   \;\ge\; \psi_{\sqrt{2c}}\!\left(\frac{1}{2\pi}\int_0^{2\pi} v_\theta\,d\theta\right)
   \;=\; \psi_{\sqrt{2c}}(1) \;=\; g_c,
   $$
   with strict first inequality whenever $d = a + b \ge 2$.
3. Writing $q = \sqrt{U}\,e^{i\alpha}$, we have $|X_\theta| = \sqrt{2U}\,|\cos(\theta - \alpha)|$; averaging over $\theta \in [0, 2\pi)$ via Fubini's theorem eliminates $\alpha$ by $2\pi$-periodicity and evaluates on $U > c$ ($\theta_0 := \arccos\sqrt{c/U} \in (0, \frac{\pi}{2})$) to
   $$
   \frac{2}{\pi}\int_0^{\theta_0}\bigl(\sqrt{2U}\cos\theta - \sqrt{2c}\bigr)^2\,d\theta
   \;=\; \frac{2}{\pi}\Bigl[(U + 2c)\theta_0 + U\sin\theta_0\cos\theta_0 - 4\sqrt{c U}\sin\theta_0\Bigr]
   \;=\; \frac{2}{\pi}\Bigl((U + 2c)\theta_0 - 3\sqrt{c(U - c)}\Bigr),
   $$
   which is (2.1), while for $Y \sim \mathcal{N}(0, 1)$, $\frac{2}{\sqrt{2\pi}}\int_{\sqrt{2c}}^\infty (y - \sqrt{2c})^2 e^{-y^2/2}\,dy = (1 + 2c)\operatorname{erfc}(\sqrt{c}) - \frac{2}{\sqrt{\pi}}\sqrt{c}\,e^{-c}$, which is (2.2).
4. Differentiating (2.1) for $U > c$ cancels the $\arccos'$-boundary terms to give $\Phi_c'(U) = \frac{2}{\pi}(\theta_0 - \sin\theta_0\cos\theta_0) \in (0, 1)$ and $\Phi_c''(U) = \frac{2}{\pi}\frac{\sqrt{c(U-c)}}{U^2} > 0$, with $\Phi_c(c^+) = \Phi_c'(c^+) = \Phi_c''(c^+) = 0$; integrating $\Phi_c'(U) < 1$ from $c$ to $U$ yields $\Phi_c(U) \le (U - c)_+$.
5. Finally, by Tonelli's theorem on (2.1) with $a_\theta := \sqrt{2U}|\cos\theta|$, $\int_0^{a_\theta^2/2}(a_\theta - \sqrt{2c})^2\,dc = a_\theta^4(\frac{1}{2} - \frac{2}{3} + \frac{1}{4}) = \frac{1}{12}a_\theta^4$, and $\frac{1}{2\pi}\int_0^{2\pi} (2U\cos^2\theta)^2\,d\theta = \frac{3}{2}U^2$, giving $\int_0^\infty \Phi_c(U)\,dc = \frac{1}{12}\cdot\frac{3}{2}U^2 = \frac{1}{8}U^2$ and $\int_0^\infty g_c\,dc = \frac{1}{8}\mathbb{E}_{Z \sim \mathcal{CN}(0,1)}[|Z|^4] = \frac{1}{4}$, proving (2.3) (`verify.py` line 781). $\square$

### 2.2 Point-$\sigma$ `(Jc)` Majorization, $S_R = 30$ Tail Slope Penalty, $\chi$-Endpoint Convexity, and 4-Corner Coordinatewise Convexity

Let $\mathcal{L}_{\mathrm{Jc}}(x_a, x_b)$ denote the normalized continuum law class of Borel probability measures $U \ge 0$ on $[0, \infty)$ satisfying `(L1)–(L4)` ($\mathbb{E}[U] = 1$, $\mathbb{E}[\sqrt{U}] \le \rho_* = \frac{\sqrt{\pi}}{2} < \rho_{*,\mathrm{rat}} := \frac{88622692545276}{10^{14}}$, $\chi := \mathbb{E}[U^2] - 2 \in [x_a^2, x_b^2] \subset [0, (\frac{415}{64})^2]$, $\mathbb{E}[U^3] \le 6 + 9\chi + C_6\chi^{3/2}$ with $C_6 = \frac{4045313}{100000}$ from `Moment.lean`) together with `(Jc)` at the 14 pinned dyadic thresholds $\sqrt{c_m} = p_m / 16$ ($p_m \in \{1, 2, 4, 6, 8, 12, 16, 20, 24, 32, 40, 44, 56, 80\}$).

1. **Point-$\sigma$ `(Jc)` majorant & exact $S_R = 30$ tail derivative reduction:** At any fixed $(\sigma_e, \nu_r)$ with $\sigma_e > 0$, consider a polynomial $P(s) = a_0 + a_1 s + a_2 s^2 + a_4 s^4 + a_6 s^6$ ($a_1, a_6 \ge 0$) and multipliers $\mu_0, \dots, \mu_{13} \ge 0$, and set
   $$
   Q(s) \;:=\; P(s) - \sum_{m=0}^{13} \mu_m\,\Phi_{c_m}\!\left(\frac{s^2}{\sigma_e^2}\right). \tag{2.4}
   $$
   - **Panel majorization on $[0, S_R]$ ($S_R = 30$):** On each node panel $[s_i, s_{i+1}]$ ($\Delta s_i = s_{i+1} - s_i$), because $s \mapsto \Phi_{c_m}(s^2/\sigma_e^2)$ is **convex** on $[0, \infty)$ ($\frac{d^2}{ds^2}\Phi_c(s^2/\sigma_e^2) = \frac{2}{\sigma_e^2}\Phi_c'(U) + \frac{4s^2}{\sigma_e^4}\Phi_c''(U) \ge 0$) and $s \mapsto \Psi_5(s; \nu_r)$ is **convex**, the difference $Q(s) - \Psi_5(s; \nu_r)$ has second derivative bounded above on $[s_i, s_{i+1}]$ by $P''(s) = 2a_2 + 12a_4 s^2 + 30a_6 s^4 \le M_i^+ := \max(0, P''(s_i), P''(s_{i+1}))$ (since $P''(s)$ is convex in $s^2$ as $\frac{d^2}{(d(s^2))^2}(30a_6(s^2)^2) = 60a_6 \ge 0$). Hence $Q(s_i) - \Psi_5^{\mathrm{hi}}(s_i; \nu_r) \ge \frac{1}{8}(\Delta s_i)^2 M_i^+$ and $Q(s_{i+1}) - \Psi_5^{\mathrm{hi}}(s_{i+1}; \nu_r) \ge \frac{1}{8}(\Delta s_i)^2 M_i^+$ certify $Q(s) \ge \Psi_5(s; \nu_r)$ across the entire continuum panel $[s_i, s_{i+1}]$.
   - **Tail majorization on $[S_R, \infty)$ via $a_{2,\mathrm{tail}}$:** Since $\frac{d}{ds}\Phi_{c_m}(s^2/\sigma_e^2) = \frac{2s}{\sigma_e^2}\Phi_{c_m}'(s^2/\sigma_e^2) \le \frac{2s}{\sigma_e^2}$, setting
     $$
     a_{2,\mathrm{tail}} \;:=\; a_2 - \frac{1}{\sigma_e^2}\sum_{m=0}^{13} \mu_m \tag{2.5}
     $$
     yields $Q'(s) \ge a_1 + 2 a_{2,\mathrm{tail}} s + 4 a_4 s^3 + 6 a_6 s^5$ for all $s \ge S_R$. When $Q(S_R) \ge \Psi_5^{\mathrm{hi}}(S_R; \nu_r)$, $a_4 + 5 S_R^2 a_6 \ge 0$, $a_{2,\mathrm{tail}} + 6 S_R^2 a_4 + 15 S_R^4 a_6 \ge 0$, and $a_1 + 2 S_R a_{2,\mathrm{tail}} + 4 S_R^3 a_4 + 6 S_R^5 a_6 \ge L_{s,j}^{\mathrm{hi}} \ge \sup_{s \ge 0}\partial_s \Psi_5(s; \nu_r)$, $Q'(s) \ge L_{s,j}^{\mathrm{hi}}$ holds for all $s \ge S_R$, certifying $Q(s) \ge \Psi_5(s; \nu_r)$ for **all $s \in [0, \infty)$**.
2. **Exact $\chi$-endpoint maximum on $[x_a, x_b]$:** Taking $\mathbb{E}_U[\cdot]$ at $s = \sigma_e\sqrt{U}$ (so $s^2 / \sigma_e^2 \equiv U$ identically, with zero $\Delta\sigma$ mismatch!) and using $\mathbb{E}[\Phi_{c_m}(U)] \ge g_{c_m}$ gives, for every $U \in \mathcal{L}_{\mathrm{Jc}}(x_a, x_b)$,
   $$
   \mathbb{E}_U[\Psi_5(\sigma_e\sqrt{U}; \nu_r)]
   \;\le\; \Bigl(a_0 - \sum_{m=0}^{13}\mu_m g_{c_m}\Bigr) + a_1\rho_*\sigma_e + a_2\sigma_e^2 + a_4(2 + \chi)\sigma_e^4 + a_6\bigl(6 + 9\chi + C_6\chi^{3/2}\bigr)\sigma_e^6. \tag{2.6}
   $$
   Because $\chi \mapsto a_4(2 + \chi)\sigma_e^4$ is **affine** in $\chi \in [x_a^2, x_b^2]$ and $\chi \mapsto a_6(6 + 9\chi + C_6\chi^{3/2})\sigma_e^6$ is **convex** in $\chi$ ($a_6 \ge 0$, $(\chi^{3/2})'' = \frac{3}{4}\chi^{-1/2} > 0$), their sum is **convex in $\chi$ regardless of the sign of $a_4 \in \mathbb{R}$**, so its exact supremum over $\chi \in [x_a^2, x_b^2]$ ($x = \sqrt{\chi} \in [x_a, x_b]$) is attained at $\{x_a, x_b\}$. This yields certified point upper bounds $U_{r,e} \ge \Phi_{x_a, x_b}(\sigma_e, \nu_r) - \kappa_j\sigma_e^2 - \frac{\nu_r^2}{\eta}$ at the four corners $(\sigma_e, \nu_r) \in \{\sigma_a, \sigma_b\} \times \{\nu_0, \nu_1\}$ ($\kappa_j := \frac{1}{\varepsilon_1} - \frac{b_{A,j}^2 + b_{B,j}^2}{\eta} > 0$).
3. **4-Corner Coordinatewise-Convexity Rectangle Envelope:** Because $\mathcal{L}_{\mathrm{Jc}}(x_a, x_b)$ is **independent of $(\sigma, \nu)$** and $(\sigma, \nu) \mapsto \Psi_5(\sigma\sqrt{U}; \nu)$ is convex in $\sigma$ for fixed $\nu$ and convex in $\nu$ for fixed $\sigma$, $\Phi_{x_a, x_b}(\sigma, \nu) := \sup_{U \in \mathcal{L}_{\mathrm{Jc}}(x_a, x_b)} \mathbb{E}_U[\Psi_5(\sigma\sqrt{U}; \nu)]$ is **coordinatewise convex** in $\sigma$ and in $\nu$. Writing $(\sigma, \nu) = ((1-\alpha)\sigma_a + \alpha\sigma_b,\, (1-\beta)\nu_0 + \beta\nu_1)$ ($\alpha, \beta \in [0, 1]$), applying 1D convexity first in $\nu$ at fixed $\sigma$ with $-\frac{\nu^2}{\eta} = -(1-\beta)\frac{\nu_0^2}{\eta} - \beta\frac{\nu_1^2}{\eta} + \beta(1-\beta)K_\nu$ ($K_\nu := \frac{(\nu_1 - \nu_0)^2}{\eta}$) and then in $\sigma$ at each fixed endpoint $\nu_0, \nu_1$ with $-\kappa_j\sigma^2 = -(1-\alpha)\kappa_j\sigma_a^2 - \alpha\kappa_j\sigma_b^2 + \alpha(1-\alpha)K_\sigma$ ($K_\sigma := \kappa_j(\sigma_b - \sigma_a)^2$) proves:
   $$
   \sup_{[\sigma_a, \sigma_b] \times [\nu_0, \nu_1]} \left(\Phi_{x_a, x_b}(\sigma, \nu) - \kappa_j\sigma^2 - \frac{\nu^2}{\eta}\right)
   \;\le\; \operatorname{max\_quad}\Bigl(\operatorname{max\_quad}(U_{0,a}, U_{0,b}, K_\sigma),\; \operatorname{max\_quad}(U_{1,a}, U_{1,b}, K_\sigma),\; K_\nu\Bigr), \tag{2.7}
   $$
   where $\operatorname{max\_quad}(u_0, u_1, K) := \sup_{\lambda \in [0,1]}[(1-\lambda)u_0 + \lambda u_1 + \lambda(1-\lambda)K]$. Near $\sigma_*$ with $\sigma_b - \sigma_a = \frac{1}{512}$, $\frac{1}{4}K_\sigma < 1.2\text{ ppm}$. For $\sigma \ge \Sigma_{\max} = 1.625 \ge L_{s,j}\rho_{*,\mathrm{rat}}/\kappa_j$, $\Phi_{x_a,x_b}(\sigma, \nu) - \kappa_j\sigma^2 \le \Psi_5(0; \nu) + L_{s,j}\rho_*\sigma - \kappa_j\sigma^2$ is strictly decreasing in $\sigma$ and dominated by $\sigma = \Sigma_{\max}$ (`G80LC` Claim 1, checked via `require` on every row).

---

## 3. Theorem 2: Analytical $k = 5$ `Chaos.complexWick_l1_le` Quintic Projection & Rice Caps and 7-Game Cutoffs

**Theorem 2 (Sharp $k = 5$ Quintic Energy & Purely-Remote Rice Caps).** *Let $f, g : \mathbb{C}^n \to S^1$ be measurable unimodular functions ($|f| = |g| = 1$ a.e. under $\gamma_n = \mathcal{CN}(0, I_n)$), set $h := \frac{f+g}{2}, k := \frac{f-g}{2}$, align $z_1$ so $t := \mathbb{E}[\bar{z}_1 h] = \|P_{1,0} h\|_2 \in [0, \frac{\sqrt{\pi}}{2}]$, and decompose $P_{3,2} h$ orthogonally into its purely-remote sector $P_{3,2}^{\mathrm{rem}} h \in 1 \otimes \mathcal{H}_{3,2}(y_\perp)$ and its 11 $z_1$-dependent sectors.*
1. *(Global all-12-sector quintic energy cap):* $\|P_{3,2} f\|_2^2 \le \frac{\pi}{4}$, $\|P_{3,2} g\|_2^2 \le \frac{\pi}{4}$, *and*
   $$
   \|P_{3,2} h\|_2^2 + \|P_{3,2} k\|_2^2 \;=\; \frac{\|P_{3,2} f\|_2^2 + \|P_{3,2} g\|_2^2}{2} \;\le\; \frac{\pi}{4}. \tag{3.1}
   $$
2. *(Purely-remote quintic Rice cap):* *For **every** measurable $h : \mathbb{C}^n \to \mathbb{C}$ with $\|h\|_\infty \le 1$, $\mathbb{E}[\bar{z}_1 h] = t \ge 0$, and purely-remote $(3, 2)$ component $Q_{\mathrm{rem}}(y_\perp) := P_{3,2}^{\mathrm{rem}} h(y_\perp) \in \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$ (regardless of whether the other 11 sectors of $P_{3,2} h$ are nonzero),*
   $$
   t^2 + \|P_{3,2}^{\mathrm{rem}} h\|_2^2 \;\le\; \frac{\pi}{4}. \tag{3.2}
   $$
3. *(Elementary $z_1$-factorized $(2, 2)$ cap):* *For the $z_1 \otimes \mathcal{H}_{2,2}(y_\perp)$ component $z_1 x_0(y_\perp)$ of $P_{3,2} h$ ($x_0(y_\perp) = P_{2,2}^{y_\perp}(\mathbb{E}_{z_1}[\bar{z}_1 h(z_1, y_\perp)]) \in \mathcal{H}_{2,2}(y_\perp)$),*
   $$
   t^2 + \|x_0\|_2^2 \;\le\; \frac{\pi}{4}. \tag{3.3}
   $$

**Proof.**
1. By $L^2$-duality against any $Q = \operatorname{complexWick}(c) \in \mathcal{H}_{3,2}(\mathbb{C}^n)$ ($p = 3, q = 2, p + q = 5 > 0$) with $\|Q\|_2 = 1$, Hölder's $(1, \infty)$ inequality and the proved Lean theorem `Chaos.complexWick_l1_le` (`janson-chaos/Chaos/MainResult.lean:92`) give $|\langle f, Q\rangle| \le \|f\|_\infty\,\mathbb{E}|Q| \le \frac{\sqrt{\pi}}{2}\|Q\|_2 = \frac{\sqrt{\pi}}{2}$. Taking the supremum over unit $Q \in \mathcal{H}_{3,2}(\mathbb{C}^n)$ gives $\|P_{3,2} f\|_2 \le \frac{\sqrt{\pi}}{2}$, and the parallelogram law gives (3.1).
2. Let $A_5 := \|Q_{\mathrm{rem}}\|_2 \ge 0$. If $A_5 = 0$, $t \le \mathbb{E}|z_1| = \frac{\sqrt{\pi}}{2}$ gives (3.2). If $A_5 > 0$, write $U_0 := Q_{\mathrm{rem}} / A_5 \in \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$ ($\|U_0\|_2 = 1$). On fresh independent complex Gaussian coordinates $(w_1, \dots, w_N, \tilde{w}_1, \dots, \tilde{w}_N) \sim \mathcal{CN}(0, I_{2N})$, define the normalized $(3, 2)$ complex Wick sum
   $$
   \Psi_N(w, \tilde{w}, y_\perp) \;:=\; t\cdot \frac{1}{\sqrt{N}}\sum_{j=1}^N \frac{w_j^3}{\sqrt{6}}\,\frac{\overline{\tilde{w}_j}^2}{\sqrt{2}} \;+\; A_5\,U_0(y_\perp) \;\in\; \mathcal{H}_{3,2}(\mathbb{C}^{n - 1 + 2N}). \tag{3.4}
   $$
   Each summand $W_j := \frac{w_j^3}{\sqrt{6}}\frac{\overline{\tilde{w}_j}^2}{\sqrt{2}}$ lies in $\mathcal{H}_{3,2}$, has mean $0$, unit variance $\mathbb{E}|W_j|^2 = \frac{3!}{6}\cdot\frac{2!}{2} = 1$, finite fourth moment $\mathbb{E}|W_j|^4 = 120 < \infty$, circular invariance $\mathbb{E}[W_j^2] = 0$, and pairwise orthogonality with $U_0(y_\perp)$, so $\|\Psi_N\|_2^2 = t^2 + A_5^2$. Applying `Chaos.complexWick_l1_le` ($p = 3, q = 2$) to $\Psi_N$ gives $\mathbb{E}|\Psi_N| \le \frac{\sqrt{\pi}}{2}\sqrt{t^2 + A_5^2}$ for every $N \ge 1$. Conditioning on $y_\perp$, $\frac{1}{\sqrt{N}}\sum_{j=1}^N W_j \Rightarrow Z \sim \mathcal{CN}(0, 1)$ independent of $y_\perp$ by the central limit theorem (with uniform integrability from $\sup_N \mathbb{E}|\Psi_N|^2 = t^2 + A_5^2 < \infty$), so
   $$
   t^2 + A_5^2
   \;=\; \bigl\langle h,\; t z_1 + A_5 U_0(y_\perp)\bigr\rangle_{L^2(\gamma_1 \otimes \gamma_\perp)}
   \;\le\; \|h\|_\infty\,\mathbb{E}_{z_1, y_\perp}\bigl|t z_1 + A_5 U_0(y_\perp)\bigr|
   \;=\; \lim_{N \to \infty} \mathbb{E}|\Psi_N|
   \;\le\; \frac{\sqrt{\pi}}{2}\sqrt{t^2 + A_5^2};
   $$
   dividing by $\sqrt{t^2 + A_5^2} > 0$ yields (3.2).
3. For (3.3), define $m(y_\perp) := \mathbb{E}_{z_1}[\bar{z}_1 h(z_1, y_\perp)]$. Pointwise for every $y_\perp \in \mathbb{C}^{n-1}$, $|m(y_\perp)| \le \mathbb{E}_{z_1}[|z_1|\,|h(z_1, y_\perp)|] \le \mathbb{E}_{z_1}|z_1| = \frac{\sqrt{\pi}}{2}$. Since $P_{0,0}^{y_\perp} m = t$ and $P_{2,2}^{y_\perp} m = x_0(y_\perp)$ are orthogonal Wiener–Itô projections of $m$ on $(\mathbb{C}^{n-1}, \gamma_\perp)$, Bessel's inequality gives
   $$
   t^2 + \|x_0\|_2^2 \;\le\; \mathbb{E}_{y_\perp}\bigl[|m(y_\perp)|^2\bigr] \;\le\; \|m\|_{L^\infty(\gamma_\perp)}^2 \;\le\; \frac{\pi}{4}. \tag{3.5}
   $$
   $\square$

### 3.1 Upgraded Zero-Cubic-$k$ Purely-Remote Quintic Payoff Envelope Across 7 Canonical Games

For the degree-5 game operator $T_5 = P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{3,2}$ (`SR57` §3.2), after aligning $P_{1,0} h = t z_1$ by a unitary rotation of $\mathbb{C}^n$, consider the zero-cubic-$k$ slice $P_{2,1} k = 0$ (in particular the symmetric slice $f = g \iff k = 0$) with purely-remote quintic projection $P_{3,2} h = P_{3,2}^{\mathrm{rem}} h$ (or $z_1$-factorized $P_{3,2} h = z_1 \otimes x_0(y_\perp)$ via (3.3)). Since $V_5(f, g) = t^2 - \varepsilon_1\|P_{2,1} h\|_2^2 + \eta\|P_{3,2} h\|_2^2 - \|P_{1,0} k\|_2^2 - \eta\|P_{3,2} k\|_2^2 \le t^2 + \eta\|P_{3,2} h\|_2^2$, replacing the classical Parseval envelope $\Phi_{\mathrm{old}}(t) = t^2 + \eta(1 - t^2) = (1 - \eta)t^2 + \eta$ by Theorem 2(2)–(3)'s sharp Rice cap $\|P_{3,2} h\|_2^2 \le \frac{\pi}{4} - t^2$ uniformly saves $\eta(1 - \frac{\pi}{4}) \in [+16,717\text{ ppm},\, +60,667\text{ ppm}]$ across all $t \in [0, \frac{\sqrt{\pi}}{2}]$:
$$
\Phi_{\mathrm{new}}(t) \;=\; (1 - \eta)t^2 + \eta\frac{\pi}{4} \;<\; \Phi_{\mathrm{old}}(t), \tag{3.6}
$$
upgrading the certified cutoff $[0, t_{\mathrm{sym}}^{\mathrm{old}}] \to [0, t_{\mathrm{sym}}^{\mathrm{new}}]$ across all 7 canonical `SR57` / `D5GATE` games (`Table 3` in §5, verified to `1 ppm` sharpness in pure `Fraction` arithmetic in `verify.py` lines 928–970).

---

## 4. Theorem 3: All-Order $d \in \{2, 4\}$ Mehler–Stein + Fourth-Cumulant Ellipsoid Contraction, Gap-Free Full-Plane Non-Junta Closure of `P27`, and Certified $\mathbb{C}^3$ Monomial Obstruction on `P14..P23`

### 4.1 Fourth-Cumulant 4-Channel Ellipsoid and All-Order $d \in \{2, 4\}$ Mehler–Stein Inequality

Let $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ have squared norm $u := \|q\|_2^2 \ge 0$; when $u > 0$, write its unit direction as $q_0 := q / \sqrt{u} = a + i b$ ($\mathbb{E}[a^2] = \mathbb{E}[b^2] = \frac{1}{2}$, $\mathbb{E}[a b] = 0$), normalized modulus $U := |q_0|^2 = a^2 + b^2$, and fourth cumulant $\chi := \mathbb{E}[U^2] - 2 \in [0, 42]$ (when $u = 0$, set $\chi := 0$).

**Proposition 4.1 (4-Channel Complex Fourth-Moment Ellipsoid Identity & $O(2)$-Invariant Mehler–Stein Contraction).**
1. *(4-Channel Fourth-Moment Ellipsoid Identity):* *For every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$,*
   $$
   \frac{2}{3}\bigl\|P_{2,2}(|q|^2)\bigr\|_2^2
   + \frac{4}{3}\bigl\|P_{1,1}(|q|^2)\bigr\|_2^2
   + \frac{1}{3}\bigl\|P_{3,1}(q^2)\bigr\|_2^2
   + \frac{2}{3}\bigl\|P_{2,0}(q^2)\bigr\|_2^2
   \;=\; \chi\,u^2, \tag{4.1}
   $$
   *as an exact identity for every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$. Consequently, the leading $O(u^2)$ Taylor term $\mathbf{x}_2(q) = \bigl(g_{0,2} P_{2,2}(|q|^2),\, g_{1,2} P_{3,1}(q^2),\, g_{2,2} P_{1,1}(|q|^2),\, g_{3,2} P_{2,0}(q^2),\, g_{4,2} P_{0,2}(\bar{q}^2)\bigr)$ of the 5 remote odd-quintic modes satisfies $\|\mathbf{x}_2(q)\|_2^2 \le C_{\mathrm{quad},j}\,\chi u^2$ with*
   $$
   C_{\mathrm{quad},j} \;:=\; \max\!\left\{\frac{3}{2}g_{0,2,j}^2,\; 3 g_{1,2,j}^2,\; \frac{3}{4}g_{2,2,j}^2,\; \frac{3}{2}\bigl(g_{3,2,j}^2 + g_{4,2,j}^2\bigr)\right\}. \tag{4.2}
   $$
2. *(All-Order $d \in \{2, 4\}$ Mehler–Stein Inequality):* *Identify $\mathbb{C} \cong \mathbb{R}^2$, and for any $C^2$ test function $\Phi : \mathbb{R}^2 \to \mathbb{R}$ with bounded Hessian $D^2\Phi(w) \in \operatorname{Sym}_2(\mathbb{R})$, define the $O(2)$-invariant dual norm*
   $$
   \|H\|_{\mathcal{B}^*} \;:=\; \sqrt{\frac{4\|H\|_{\mathrm{F}}^2 - (\operatorname{Tr} H)^2}{8}}
   \;=\; \sqrt{\frac{3 h_{11}^2 - 2 h_{11} h_{22} + 3 h_{22}^2 + 8 h_{12}^2}{8}},
   \qquad
   H_*(\Phi) \;:=\; \sup_{w \in \mathbb{R}^2} \|D^2\Phi(w)\|_{\mathcal{B}^*}. \tag{4.3}
   $$
   *Then for every even-symmetric $C^2$ test function $\Phi(-w) = \Phi(w)$ and every real Wiener-chaos random variable $X \in \mathcal{H}_d$ of even order $d \in \{2, 4\}$,*
   $$
   \bigl|\mathbb{E}[X\,\Phi(q)]\bigr|
   \;\le\; \gamma_{\mathrm{MS}}^{(d)}(\Phi)\,\sqrt{\chi}\,u\,\|X\|_2,
   \qquad
   \gamma_{\mathrm{MS}}^{(2)}(\Phi) := \frac{\sqrt{6}}{4}\,H_*(\Phi),\quad
   \gamma_{\mathrm{MS}}^{(4)}(\Phi) := \frac{\sqrt{6}}{2}\,H_*(\Phi). \tag{4.4}
   $$
   *Summing across the 5 pairwise Wiener–Itô-orthogonal remote odd-quintic spaces ($x_0 \in \mathcal{H}_{2,2}, x_1 \in \mathcal{H}_{3,1}$ of order $d = 4$; $x_2 \in \mathcal{H}_{1,1}, x_3 \in \mathcal{H}_{2,0}, x_4 \in \mathcal{H}_{0,2}$ of order $d = 2$, splitting $\mathbb{C}$-linear pairings into real/imaginary parts via Parseval) gives, for **every** $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ across **all dimensions $n \ge 2$**,*
   $$
   \sup_{\mathbf{x}_{\mathrm{rem}}} \left[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q) - \mu_{5,\mathrm{cert},j}\|\mathbf{x}_{\mathrm{rem}}\|_2^2\right]
   \;\le\; \frac{\Gamma_{\mathrm{MS},j}\,\chi\,u^2}{4\,\mu_{5,\mathrm{cert},j}},
   \qquad
   \Gamma_{\mathrm{MS},j} \;:=\; \frac{3}{2}\bigl(H_{0,j}^{*2} + H_{1,j}^{*2}\bigr) + \frac{3}{8}\bigl(H_{2,j}^{*2} + H_{3,j}^{*2} + H_{4,j}^{*2}\bigr), \tag{4.5}
   $$
   *where $H_{m,j}^* := H_*(\Phi_{m,j})$ for the 5 unrotated odd-quintic kernels $\Phi_{0,j}(w) = F_{0,j}(|w|)$, $\Phi_{2,j}(w) = F_{2,j}(|w|)$, $\Phi_{1,j}(w) = e^{2i\arg w} F_{1,j}(|w|)$, $\Phi_{3,j}(w) = e^{2i\arg w} F_{3,j}(|w|)$, $\Phi_{4,j}(w) = e^{-2i\arg w} F_{4,j}(|w|)$ ($F_{m,j}(s) := G_{m,j}(s) - G_{m,j}(0)$).*

**Proof.**
1. If $u = 0$ ($q = 0$), both sides of (4.1) vanish; suppose $u > 0$ and write $q_0 = q/\sqrt{u} = a + i b$ on $\mathbb{C}^{n-1} \cong \mathbb{R}^{2(n-1)}$ ($\xi \sim \mathcal{N}(0, I_{2(n-1)})$), so $a, b$ satisfy `Chaos3` ($L a = -3 a$, $L b = -3 b$) with $\mathbb{E}[a^2] = \mathbb{E}[b^2] = \frac{1}{2}$ and $\mathbb{E}[a b] = 0$. By [`Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean)'s `fluctuation_identity` (`lines 386–392` at $v = 1$, with $U = a^2 + b^2 = |q_0|^2$, $S = \Gamma(a,a) + \Gamma(b,b)$, $A = \Gamma(a,a) - \Gamma(b,b)$, $B = 2\Gamma(a,b)$, and $\chi = \mathbb{E}[U^2] - 2$),
   $$
   12\chi - 4\,\mathbb{E}(S - 3)^2 - 2\,\mathbb{E}(A^2 + B^2)
   \;=\; 4\,\mathbb{E}\bigl[J_4(a)^2\bigr] + \mathbb{E}\bigl[J_4(a + b)^2\bigr] + 4\,\mathbb{E}\bigl[J_4(b)^2\bigr] + \mathbb{E}\bigl[J_4(b - a)^2\bigr],
   $$
   where $J_4(F) := \Gamma(F, F) - \operatorname{gam2}(F) + 3\mathbb{E}[F^2]$ (`Fluctuation.lean:226`). For any $F \in \text{Chaos3}$ with real Wiener-chaos decomposition $F^2 = F_0 + F_2 + F_4 + F_6$ ($L F_k = -k F_k$, $F_0 = \mathbb{E}[F^2]$), `Chaos3.ouL_sq` (`:178`) gives $\Gamma(F, F) = \frac{1}{2}(L + 6)(F^2) = 3 F_0 + 2 F_2 + F_4$ and `Chaos3.ouL_gam` (`:199`) gives $\operatorname{gam2}(F) = \frac{1}{2}(L + 4)\Gamma(F, F) = 6 F_0 + 2 F_2$, so $J_4(F) = F_4 = \Pi_4(F^2)$ is the exact fourth real Wiener-chaos projection of $F^2$.
   - *Left-hand side:* Expanding $|q_0|^2 = 1 + P_{1,1}(|q_0|^2) + P_{2,2}(|q_0|^2) + P_{3,3}(|q_0|^2)$ and $q_0^2 = P_{2,0}(q_0^2) + P_{3,1}(q_0^2) + P_{4,2}(q_0^2)$ (using $L = -(p + r)$ on $\mathcal{H}_{p,r}$), `ouL_mul` gives $S - 3 = \frac{1}{2}(L + 6)(|q_0|^2 - 1) = 2 P_{1,1}(|q_0|^2) + P_{2,2}(|q_0|^2)$ and $A + i B = \Gamma(q_0, q_0) = \frac{1}{2}(L + 6)q_0^2 = 2 P_{2,0}(q_0^2) + P_{3,1}(q_0^2)$ (since $L = -6$ annihilates $P_{3,3}(|q_0|^2)$ and $P_{4,2}(q_0^2)$). By Wiener–Itô orthogonality, $\mathbb{E}(S - 3)^2 = 4\|P_{1,1}(|q_0|^2)\|_2^2 + \|P_{2,2}(|q_0|^2)\|_2^2$ and $\mathbb{E}(A^2 + B^2) = \mathbb{E}|A + i B|^2 = 4\|P_{2,0}(q_0^2)\|_2^2 + \|P_{3,1}(q_0^2)\|_2^2$.
   - *Right-hand side:* Since $\Pi_4(a^2 + b^2) = P_{2,2}(|q_0|^2)$ and $\Pi_4\bigl((a^2 - b^2) + 2 i a b\bigr) = \Pi_4(q_0^2) = P_{3,1}(q_0^2)$, linearity of $\Pi_4$ on $a^2 = \frac{(a^2+b^2) + (a^2-b^2)}{2}$, $b^2 = \frac{(a^2+b^2) - (a^2-b^2)}{2}$, and $(a \pm b)^2 = (a^2 + b^2) \pm 2 a b$ gives
     $$
     J_4(a) = \tfrac{1}{2}P_{2,2}(|q_0|^2) + \tfrac{1}{2}\operatorname{Re} P_{3,1}(q_0^2), \qquad
     J_4(b) = \tfrac{1}{2}P_{2,2}(|q_0|^2) - \tfrac{1}{2}\operatorname{Re} P_{3,1}(q_0^2),
     $$
     $$
     J_4(a + b) = P_{2,2}(|q_0|^2) + \operatorname{Im} P_{3,1}(q_0^2), \qquad
     J_4(b - a) = P_{2,2}(|q_0|^2) - \operatorname{Im} P_{3,1}(q_0^2).
     $$
     By the pointwise parallelogram identities $(2 J_4(a))^2 + (2 J_4(b))^2 = 2 P_{2,2}^2 + 2(\operatorname{Re} P_{3,1})^2$ and $J_4(a + b)^2 + J_4(b - a)^2 = 2 P_{2,2}^2 + 2(\operatorname{Im} P_{3,1})^2$, the cross terms cancel identically to give $4 J_4(a)^2 + J_4(a + b)^2 + 4 J_4(b)^2 + J_4(b - a)^2 = 4|P_{2,2}(|q_0|^2)|^2 + 2|P_{3,1}(q_0^2)|^2$, whose expectation is $4\|P_{2,2}(|q_0|^2)\|_2^2 + 2\|P_{3,1}(q_0^2)\|_2^2$.
   Substituting both sides into `fluctuation_identity` yields $12\chi = 8\|P_{2,2}(|q_0|^2)\|_2^2 + 16\|P_{1,1}(|q_0|^2)\|_2^2 + 4\|P_{3,1}(q_0^2)\|_2^2 + 8\|P_{2,0}(q_0^2)\|_2^2$; dividing by $12$ and multiplying by $u^2$ proves (4.1) (`verify.py` lines 977–1131).
2. Write $\tilde{\Phi}(z) := \Phi(\sqrt{u}\,z)$ ($z \in \mathbb{R}^2$), so $\sup_z \|D^2\tilde{\Phi}(z)\|_{\mathcal{B}^*} = u\,H_*(\Phi)$. Because $L q_{0,\alpha} = -3 q_{0,\alpha}$ (`Chaos3` in `Fluctuation.lean`), applying the ambient Ornstein–Uhlenbeck generator $L = \sum_i (\partial_i^2 - \xi_i\partial_i)$ to $\tilde{\Phi}(q_0(\xi))$ by the chain rule yields the exact intertwining identity
   $$
   \begin{aligned}
   L\bigl(\tilde{\Phi}(q_0)\bigr)
   &\;=\; \bigl\langle D^2\tilde{\Phi}(q_0),\; \Gamma(q_0)\bigr\rangle_{\mathrm{F}} - 3\,\bigl\langle q_0,\; \nabla\tilde{\Phi}(q_0)\bigr\rangle_{\mathbb{R}^2} \\
   &\;=\; \bigl\langle D^2\tilde{\Phi}(q_0),\; \widetilde{\Gamma}(q_0)\bigr\rangle_{\mathrm{F}} + 3\,(\mathcal{L}_{\mathbb{C}}\tilde{\Phi})(q_0),
   \end{aligned} \tag{4.6}
   $$
   where $\widetilde{\Gamma}(q_0) := \Gamma(q_0) - \frac{3}{2}I_2 = \frac{S - 3}{2}I_2 + \frac{1}{2}\begin{pmatrix} A & B \\ B & -A \end{pmatrix}$ and $\mathcal{L}_{\mathbb{C}}\psi(z) := \frac{1}{2}\Delta_z\psi(z) - \langle z, \nabla_z\psi(z)\rangle$ is the 2D complex Gaussian Ornstein–Uhlenbeck generator on $z \sim \mathcal{CN}(0, 1) = \mathcal{N}(0, \frac{1}{2}I_2)$, whose semigroup $P_t^{\mathbb{C}}\psi(z) := \mathbb{E}_{Z \sim \mathcal{CN}(0,1)}[\psi(e^{-t}z + \sqrt{1 - e^{-2t}}Z)]$ satisfies $\partial_t P_t^{\mathbb{C}} = \mathcal{L}_{\mathbb{C}} P_t^{\mathbb{C}}$ and $D^2(P_t^{\mathbb{C}}\tilde{\Phi})(z) = e^{-2t}\,\mathbb{E}_Z[(D^2\tilde{\Phi})(e^{-t}z + \sqrt{1 - e^{-2t}}Z)]$.
   By completion of squares (`verify.py` lines 1132–1151) and `fluctuation_bound`,
   $$
   \bigl|\langle H, \widetilde{\Gamma}(q_0)\rangle_{\mathrm{F}}\bigr|^2
   \;\le\; 2\,\|H\|_{\mathcal{B}^*}^2\left[(S - 3)^2 + \frac{1}{2}(A^2 + B^2)\right]
   \;\implies\;
   \mathbb{E}\left[\sup_{\|H\|_{\mathcal{B}^*} \le 1}\langle H, \widetilde{\Gamma}(q_0)\rangle_{\mathrm{F}}^2\right] \;\le\; 6\chi. \tag{4.7}
   $$
   Setting $f(t) := \mathbb{E}[X\,(P_t^{\mathbb{C}}\tilde{\Phi})(q_0)]$ for $X \in \mathcal{H}_d$ ($L X = -d X$, $\mathbb{E}[X] = 0$), applying $\mathbb{E}[X \cdot (\cdot)]$ to (4.6) for $P_t^{\mathbb{C}}\tilde{\Phi}$ gives
   $$
   -3 f'(t) - d\,f(t) \;=\; g(t) \;:=\; \mathbb{E}\Bigl[X\,\bigl\langle D^2(P_t^{\mathbb{C}}\tilde{\Phi})(q_0),\; \widetilde{\Gamma}(q_0)\bigr\rangle_{\mathrm{F}}\Bigr],
   \qquad
   |g(t)| \;\le\; \sqrt{6\chi}\,\|X\|_2\,e^{-2t}\,u\,H_*(\Phi). \tag{4.8}
   $$
   Because $\tilde{\Phi}(-z) = \tilde{\Phi}(z)$ is even (which holds for all five kernels $\Phi_{0,j}, \dots, \Phi_{4,j}$), its odd 2D Hermite projections vanish, so $P_t^{\mathbb{C}}\tilde{\Phi} - \mathbb{E}_Z[\tilde{\Phi}(Z)]$ decays at rate $O(e^{-2t})$ and $e^{(d/3)t} f(t) = O(e^{(d/3 - 2)t}) \to 0$ as $t \to \infty$ for both $d \in \{2, 4\}$ ($\frac{d}{3} \in \{\frac{2}{3}, \frac{4}{3}\} < 2$). Integrating $\frac{d}{dt}[e^{(d/3)t} f(t)] = -\frac{1}{3}e^{(d/3)t} g(t)$ over $t \in [0, \infty)$ gives
   $$
   \bigl|\mathbb{E}[X\,\Phi(q)]\bigr| \;=\; |f(0)|
   \;\le\; \frac{\sqrt{6}}{3}\left(\int_0^\infty e^{(d/3 - 2)t}\,dt\right) H_*(\Phi)\sqrt{\chi}\,u\,\|X\|_2
   \;=\; \frac{\sqrt{6}}{6 - d}\,H_*(\Phi)\sqrt{\chi}\,u\,\|X\|_2, \tag{4.9}
   $$
   proving (4.4) ($\frac{\sqrt{6}}{6 - 2} = \frac{\sqrt{6}}{4}$ and $\frac{\sqrt{6}}{6 - 4} = \frac{\sqrt{6}}{2}$) and hence (4.5). $\square$

### 4.2 Gap-Free 2D Continuum Full-Plane Non-Junta Cover on `P27 (0.8860)`

On the top piece `P27` ($t \in [a_{27}, b_{27}] = [0.882990, 0.886227]$, row `0.8860`), `G80LC` certifies law-cap room $\mathrm{room}_{27} > +45\text{ ppm}$ and `H8GEN` certifies global 15-sector quadratic closure with $\mu_{5,\mathrm{cert},27} \ge +2.4327$. Under the `(κ_AB, 1 - κ_AB) = (13/20, 7/20)` law-deficit split (`G80H67` row `4.61`), non-junta odd-quintic content closes at $(u, \chi) \in [0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ whenever
$$
\mathbb{E}_U\bigl[F_{27}(u, U)\bigr] \;\le\; \mathrm{room}_{27} + \frac{7}{20}\Bigl(G_{*,27} + \kappa_{q,27}\,u + \frac{\nu_{5,27}^2}{\eta}\Bigr),
\qquad
F_{27}(u, U) \;:=\; \frac{7}{20}\Psi_5(\sqrt{u U}; \nu_{5,27}) + \frac{\sum_{m=0}^4 F_{m,27}(\sqrt{u U})^2}{4\mu_{5,\mathrm{cert},27}}. \tag{4.10}
$$
*(Note: bounding $|\mathbb{E}[\bar{x}_m F_{m,27}(|q|)]|^2 \le \|x_m\|_2^2\,\mathbb{E}[F_{m,27}(|q|)^2]$ by Cauchy–Schwarz gives $\sup_{\mathbf{x}_{\mathrm{rem}}}[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}} - \mu_{5,\mathrm{cert},27}\|\mathbf{x}_{\mathrm{rem}}\|_2^2] \le \mathbb{E}_U[\sum_{m=0}^4 F_{m,27}(\sqrt{u U})^2 / (4\mu_{5,\mathrm{cert},27})]$, which is linear in the radial law of $U = |q_0|^2$!)*

`certify_p27_full_plane` covers `[0, u_cap_hi(a_27)] x [0, 42]` with **66 exact dyadic rectangles** (`0` overlaps, `0` holes):
1. **`Cell 0` (`ANALYTIC_MS_LOW_CHI`, $[0, u_{\mathrm{cap,hi}}] \times [0, 2]$):** By (4.5), $\frac{\Gamma_{\mathrm{MS},27}\cdot 2 \cdot u_{\mathrm{cap,hi}}^2}{4\mu_{5,\mathrm{cert},27}} < \mathrm{room}_{27} - 4.3\cdot 10^{-4}$ directly (consuming $0$ law-deficit share, and covering Gaussian $\chi = 0$ and the $R_4$ Hurwitz–Radon proper-Gaussian cubic $\chi = \frac{3}{2}$).
2. **`Cell 1` (`ANALYTIC_DF_LOW_U`, $[0, u_{\mathrm{cut}}] \times [2, 42]$):** Closed analytically at $u_{\mathrm{cut}} = \frac{3}{2048}$ by $\frac{\min(42\Gamma_{\mathrm{MS},27},\, 44 L_{\mathrm{rem},27}^2)\,u_{\mathrm{cut}}^2}{4\mu_{5,\mathrm{cert},27}} < \mathrm{room}_{27} - 3.2\cdot 10^{-4}$.
3. **`Cells 2..65` (`64` `JC_RICE_1D` continuum dual certificates on $[u_{\mathrm{cut}}, u_{\mathrm{cap,hi}}] \times [2, 42]$, $16 \times 4$ grid):** On each rectangle $[u_a, u_b] \times [\chi_a, \chi_b]$ ($A_a := u_a / \varepsilon_1^2, A_b := u_b / \varepsilon_1^2$), we combine `(L1)–(L4)`, the 14 `(Jc)` radial cuts $\mathbb{E}[\Phi_{c_m}(U)] \ge g_{c_m}$, and the concave Kummer Rice envelope (for any $\lambda_{\mathrm{Rice}} > 0$, $\operatorname{Re}(\bar{z}_1 h + \lambda_{\mathrm{Rice}}\bar{q} k) = \frac{1}{2}\operatorname{Re}[(\bar{z}_1 + \lambda_{\mathrm{Rice}}\bar{q})f + (\bar{z}_1 - \lambda_{\mathrm{Rice}}\bar{q})g] \le \frac{1}{2}(|z_1 + \lambda_{\mathrm{Rice}} q| + |z_1 - \lambda_{\mathrm{Rice}} q|)$ implies $\mathbb{E}_U[\rho_{\mathrm{K}}(\lambda_{\mathrm{Rice}}^2 A_b U)] \ge t + \lambda_{\mathrm{Rice}} A \ge a_{27} + \lambda_{\mathrm{Rice}} A_a$ at $\lambda_{\mathrm{Rice}} = \frac{145}{128}$, upper-bounded panelwise by 25 pure-`Fraction`-verified concave tangents $a_k + b_k(\lambda_{\mathrm{Rice}}^2 A_b U) \ge \rho_{\mathrm{K}}(\lambda_{\mathrm{Rice}}^2 A_b U)$ at dyadic basepoints $x_k \in [0, 4]$). Majorizing $\sup_{u \in [u_a, u_b]} F_{27}(u, U)$ across all `288` dyadic $U$-panels on $[0, 512]$ plus an exact cubic tail on $U \ge 512$ (where $\sum_{m=0}^4 |F_{m,27}(s)|^2 \le 2(\sum |G_m(s)|^2 + \sum |G_m(0)|^2) \le 2(4 + \frac{9\pi}{8}) < 16$, so $\frac{\sum F_{m,27}^2}{4\mu_{5,\mathrm{cert},27}} < \frac{4}{\mu_{5,\mathrm{cert},27}}$) certifies positive slack `> +75 ppm` (`+75.90..+535.80 ppm`) across all 66 cells (`verify.py` lines 1283–1495).

### 4.3 Explicit $\mathbb{C}^3$ Unimodular Monomial Obstruction Across `P14..P23` (`0.8300..0.8650`)

On $\mathbb{C}^3$ with standard complex Gaussian coordinates $(z_1, y_1, y_2) \sim \mathcal{CN}(0, I_3)$, set $R_{\mathrm{mon}}(y_1, y_2) := \frac{y_1^2 \overline{y_2}}{\sqrt{2}} \in \mathcal{H}_{2,1}(\mathbb{C}^2)$ and, for $\gamma > 0$, define the unimodular pair
$$
f_\gamma(z_1, y_1, y_2) \;:=\; \operatorname{ph}\bigl(z_1 + \gamma R_{\mathrm{mon}}(y_1, y_2)\bigr),
\qquad
g_\gamma(z_1, y_1, y_2) \;:=\; \operatorname{ph}\bigl(z_1 - \gamma R_{\mathrm{mon}}(y_1, y_2)\bigr). \tag{4.11}
$$

1. **Exact $U(1) \times U(1)$ charge conservation & zero `H6` content:** Under $(z_1, y_1, y_2) \mapsto (e^{i(2\phi_1 - \phi_2)} z_1,\, e^{i\phi_1} y_1,\, e^{i\phi_2} y_2)$, every Wiener–Itô monomial $H_{p_0, q_0}(z_1) H_{p_1, q_1}(y_1) H_{p_2, q_2}(y_2)$ with net charges $c_j := p_j - q_j \in \mathbb{Z}$ transforms by $e^{i[(2 c_0 + c_1)\phi_1 + (-c_0 + c_2)\phi_2]}$, whereas $f_\gamma$ and $g_\gamma$ transform by $e^{i(2\phi_1 - \phi_2)}$. Matching characters forces every nonzero chaos mode of $h_\gamma$ and $k_\gamma$ to satisfy
   $$
   c_1 \;=\; 2(1 - c_0), \qquad c_2 \;=\; c_0 - 1. \tag{4.12}
   $$
   Immediate consequences of (4.12):
   - $R_{\mathrm{mon}}^2 = \frac{1}{2} y_1^4 \overline{y_2}^2 \in \mathcal{H}_{4,2}(\mathbb{C}^2)$ is ALREADY a pure $(4, 2)$ Wick monomial, so **$P_{3,1}(R_{\mathrm{mon}}^2) \equiv 0$ and $P_{2,0}(R_{\mathrm{mon}}^2) \equiv 0$** (verified symbolically in `verify.py` line 1130) and $\chi(R_{\mathrm{mon}}) = \frac{4! 2!}{4} - 2 = 12 - 2 = 10$;
   - In degree 1: $P_{1,0} k_\gamma = 0$ and $P_{1,0} h_\gamma = t_{\mathrm{vis}}(\gamma)\,z_1$;
   - In degree 3: $P_{2,1} h_\gamma$ has $c_0 \in \{+1, -1\}$: for $c_0 = +1$, $(c_1, c_2) = (0, 0)$ (pure $z_1(|y_j|^2 - 1)$ defenders $P_{1,1}(|R_{\mathrm{mon}}|^2)$ and core $e_{2,1}(z_1)$), while for $c_0 = -1$, $(c_1, c_2) = (4, -2)$ requires degree $|c_1| + |c_2| = 6 > 2$, so **$\bar{z}_1 P_{2,0}(q^2) \equiv 0$**! For $P_{2,1} k_\gamma$ (which is odd in $R_{\mathrm{mon}}$, forcing $c_0$ even, hence $c_0 = 0, c_1 = 2, c_2 = -1$): $P_{2,1} k_\gamma = A_{\mathrm{rem}}(\gamma)\,R_{\mathrm{mon}}(y_1, y_2)$ is **100% purely remote** (zero core jump $A = B = 0$, zero mixed cubic-$k$ modes!);
   - In degree 5 ($P_{3,2} h_\gamma$, even in $R_{\mathrm{mon}}$, forcing $c_0$ odd, hence $c_0 \in \{+1, -1, +3\}$):
     - $c_0 = -1 \implies (c_1, c_2) = (4, -2)$ ($|c_1| + |c_2| = 6 > 4$: **IMPOSSIBLE**, so $x_1 \in \mathcal{H}_{3,1}$ and $x_3 \in \mathcal{H}_{2,0}$ vanish identically!);
     - $c_0 = +3 \implies (c_1, c_2) = (-4, +2)$ ($|c_1| + |c_2| = 6 > 4$: **IMPOSSIBLE**, so $x_4 \in \mathcal{H}_{0,2}$ vanishes identically!);
     - $c_0 = +1 \implies (c_1, c_2) = (0, 0)$ (**radially symmetric in $|y_1|^2$ and $|y_2|^2$!**), leaving **ONLY** the 3 orthonormal radial modes $\{L_2(|y_1|^2)L_0(|y_2|^2),\, L_1(|y_1|^2)L_1(|y_2|^2),\, L_0(|y_1|^2)L_2(|y_2|^2)\}$ in $z_1 \otimes \mathcal{H}_{2,2}(\mathbb{C}^2)$ and the 2 orthonormal radial modes $\{L_1(|y_1|^2),\, L_1(|y_2|^2)\}$ in $E_{\mathrm{odd},2}(z_1) \otimes \mathcal{H}_{1,1}(\mathbb{C}^2)$!
2. **Exact Kummer ODE + 1D Laguerre antiderivative certification:** Conditioning on $T_1 = |y_1|^2, T_2 = |y_2|^2$ ($U = \frac{1}{2}T_1^2 T_2$, $x = \gamma^2 U$) and writing $\rho_{\mathrm{K}}(x) := \mathbb{E}_{z_1}|z_1 + \sqrt{x}| = \frac{\sqrt{\pi}}{2}e^{-x/2}[(1+x)I_0(\frac{x}{2}) + x I_1(\frac{x}{2})]$, differentiating $\rho_{\mathrm{K}}(x) = \mathbb{E}_{z_1}[(z_1 + \sqrt{x})\overline{\operatorname{ph}(z_1 + \sqrt{x})}]$ wrt $\sqrt{x}$ gives $\mathbb{E}_{z_1}[\operatorname{Re}\operatorname{ph}(z_1 + \sqrt{x})] = 2\sqrt{x}\,\rho_{\mathrm{K}}'(x) =: \sqrt{x}\,h_{\mathrm{rem}}(x)$ and $\mathbb{E}_{z_1}[\bar{z}_1 \operatorname{ph}(z_1 + \sqrt{x})] = \rho_{\mathrm{K}}(x) - 2 x \rho_{\mathrm{K}}'(x) =: f_{\mathrm{vis}}(x)$, which satisfy the exact Kummer ODE $x\rho_{\mathrm{K}}'' + (1+x)\rho_{\mathrm{K}}' - \frac{1}{2}\rho_{\mathrm{K}} = 0$ (`certify_c3_monomial_witnesses`, 45-term positive series on $x < 0.25$ + Kummer ODE across 3,840 `Jet<2>` bins on $[0, 64]$ + monotone $x \ge 64$ tails). Across all 10 pieces `P14..P23` (`0.8300..0.8650`), `certify_janson_h8.cpp` certifies in outward `FE_UPWARD` interval arithmetic (`Table 5` in §5) that $t_{\mathrm{vis}}(\gamma_p) \in (a_p, b_p)$ strictly, $u_{\mathrm{rem}}(\gamma_p) < u_{\mathrm{cap}}(a_p)$, and the 5-mode odd-quintic content gain $\frac{\|\mathbf{p}_{\mathrm{rem}}\|_2^2}{4\mu_{5,\mathrm{cert},j}}$ exceeds $\mathrm{room}_p + \frac{7}{20}(G_{*,j} - F_j(\mathbf{u}_{\mathrm{mon}}))$ by **`> +150\text{ ppm}` on every piece `P14..P23`** (with live negative control `--falsify bad_monomial_nobreach` verifying rejection when $\mu_{5,\mathrm{cert}}$ is artificially inflated 10x).

---

## 5. Certified Tables (Outward-Rounded from `verify.py --print-tables`)

All upper bounds in the tables below are rounded **upward** (`ceiling=True`) and all rooms, gains, slacks, and breaches are rounded **downward** (`ceiling=False`) using exact integer division in [`verify.py`](../../code/janson-tail-h8-content-gemini-41f5/verify.py).

### Table 1 — 27-Row Continuum `(Jc)` Law Caps vs Plain `(L1)–(L4)`, `G80LC` Stein, & Gaussian Benchmark

| Row | $C_{\mathrm{gauss}}$ (mid) | $C_{\mathrm{plain}}$ (`(L1)–(L4)`) | `G80LC` 2D Stein | $C_{\mathrm{Jc}}^\star$ (`1D (Jc)`) | Gain vs prev (ppm) | Gap to $C_{\mathrm{gauss}}$ (ppm) | Boxes |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `0.6250` | `0.996669` | `1.007083` | `—` | `0.996720` | `+10362` | `+59` | `2003` |
| `0.6400` | `1.022097` | `1.030857` | `—` | `1.022138` | `+8718` | `+49` | `2009` |
| `0.6600` | `1.043341` | `1.052756` | `1.047672` | `1.043388` | `+4284` | `+55` | `2001` |
| `0.6800` | `1.075410` | `1.083098` | `1.078693` | `1.075447` | `+3246` | `+44` | `2024` |
| `0.7000` | `1.109436` | `1.115455` | `1.111770` | `1.109479` | `+2291` | `+51` | `2055` |
| `0.7200` | `1.145518` | `1.149994` | `1.147016` | `1.145552` | `+1464` | `+42` | `1938` |
| `0.7400` | `1.183741` | `1.186995` | `1.184572` | `1.183768` | `+804` | `+34` | `1998` |
| `0.7600` | `1.224221` | `1.226419` | `—` | `1.224246` | `+589` | `+33` | `2042` |
| `0.7800` | `1.267034` | `1.268341` | `—` | `1.267059` | `+535` | `+33` | `2054` |
| `0.7900` | `1.289339` | `1.290320` | `—` | `1.289360` | `+43` | `+29` | `2056` |
| `0.8000` | `1.312266` | `1.312928` | `—` | `1.312287` | `+26` | `+29` | `2110` |
| `0.8100` | `1.335813` | `1.336272` | `—` | `1.335834` | `+28` | `+29` | `2117` |
| `0.8200` | `1.359998` | `1.360453` | `—` | `1.360019` | `+21` | `+29` | `2145` |
| `0.8300` | `1.384849` | `1.384977` | `—` | `1.384870` | `+20` | `+29` | `2129` |
| `0.8400` | `1.410324` | `1.410377` | `—` | `1.410358` | `-16` | `+42` | `2100` |
| `0.8425` | `1.416809` | `1.416854` | `—` | `1.416833` | `-5` | `+31` | `2113` |
| `0.8450` | `1.423316` | `1.423359` | `—` | `1.423342` | `-7` | `+33` | `2131` |
| `0.8475` | `1.429885` | `1.429929` | `—` | `1.429902` | `+2` | `+25` | `2131` |
| `0.8500` | `1.436463` | `1.436507` | `—` | `1.436480` | `+2` | `+25` | `2127` |
| `0.8525` | `1.443110` | `1.443154` | `—` | `1.443127` | `+4` | `+25` | `2144` |
| `0.8550` | `1.449778` | `1.449822` | `—` | `1.449793` | `+4` | `+23` | `2145` |
| `0.8600` | `1.463271` | `1.463315` | `—` | `1.463291` | `+0` | `+28` | `2140` |
| `0.8650` | `1.476916` | `1.476955` | `—` | `1.476936` | `+1` | `+28` | `2186` |
| `0.8700` | `1.490729` | `1.490771` | `—` | `1.490748` | `+2` | `+26` | `2253` |
| `0.8750` | `1.504711` | `1.504752` | `—` | `1.504730` | `+3` | `+25` | `2278` |
| `0.8800` | `1.518871` | `1.518912` | `—` | `1.518889` | `+7` | `+23` | `2338` |
| `0.8860` | `1.535909` | `1.535950` | `—` | `1.535927` | `+10` | `+21` | `2327` |

### Table 2 — Key Low-Amplitude Pieces of the 30-Piece Contiguous `[51/125, 886227/10^6]` `(Jc)` Law Cover

| Piece | Interval $[a_p, b_p]$ | Row | Plain `(L1)–(L4)` room (ppm) | Prev best room (ppm) | `1D (Jc)` room (ppm) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `B1` | `[0.408000, 0.445000]` | `0.6250` | `-7908` | `-7908` | `+2454` |
| `B2` | `[0.445000, 0.485000]` | `0.6400` | `-4373` | `-4373` | `+4345` |
| `B3` | `[0.485000, 0.528000]` | `0.6600` | `-1054` | `+4031` | `+8315` |
| `P01` | `[0.528000, 0.565000]` | `0.6600` | `+6293` | `+11377` | `+15662` |
| `P02` | `[0.565000, 0.600000]` | `0.7000` | `+1855` | `+5539` | `+7831` |
| `P03` | `[0.600000, 0.625000]` | `0.7000` | `+5915` | `+9600` | `+11891` |
| `P04` | `[0.625000, 0.649000]` | `0.7200` | `+4533` | `+7511` | `+8975` |
| `P05` | `[0.649000, 0.670000]` | `0.7400` | `+2901` | `+5323` | `+6128` |
| `P06` | `[0.670000, 0.690000]` | `0.7400` | `+4270` | `+6692` | `+7497` |
| `P07` | `[0.690000, 0.710000]` | `0.7600` | `+2570` | `+4153` | `+4743` |
| `P08` | `[0.710000, 0.730000]` | `0.7800` | `+883` | `+1629` | `+2165` |
| `P09` | `[0.730000, 0.750000]` | `0.7900` | `+721` | `+1637` | `+1681` |

### Table 3 — Theorem 2 `Chaos.complexWick_l1_le` ($k = 5$) Symmetric Payoff Tightening & Purely-Remote Cutoffs

| Game | $(\varepsilon_1, \eta, \tau)$ | $t = 0$ gain $\eta(1 - \pi/4)$ (ppm) | Old $t_{\mathrm{sym}}^{\mathrm{old}}$ | Upgraded $t_{\mathrm{sym}}^{\mathrm{new}}$ | Cutoff gain (ppm) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| `gC` | `(39/50, 779/10000, 500/701)` | `+16717` | `0.830086` | `0.840935` | `+10849` |
| `g80` | `(4/5, 341/2500, 1000/1403)` | `+29271` | `0.816939` | `0.837427` | `+20488` |
| `g81` | `(81/100, 819/5000, 1000/1403)` | `+35151` | `0.810241` | `0.835780` | `+25539` |
| `g82` | `(41/50, 97/500, 1000/1403)` | `+41632` | `0.802259` | `0.833831` | `+31572` |
| `g83` | `(83/100, 2241/10000, 1000/1403)` | `+48092` | `0.793596` | `0.831732` | `+38136` |
| `g84` | `(21/25, 319/1250, 1000/1403)` | `+54766` | `0.783796` | `0.829378` | `+45582` |
| `gA` | `(8493/10000, 2827/10000, 1000/1403)` | `+60667` | `0.774307` | `0.827121` | `+52814` |

### Table 4 — Theorem 3A Mehler–Stein & Fourth-Cumulant Ellipsoid Constants Across `P14..P27` (`0.8300..0.8860`)

| Piece (Row) | `G80LC` room (ppm) | $C_{\mathrm{quad},j}^{\mathrm{hi}}$ | $\Gamma_{\mathrm{MS},j}^{\mathrm{hi}}$ | $44 L_{\mathrm{rem},j}^2$ (`H8GEN`) | All-$u$ strip $\chi_{\mathrm{MS},p}^{\mathrm{lo}}$ | All-$\chi$ $u_{\mathrm{MS},p}^{\mathrm{lo}}$ (vs `H8GEN`) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `P14 (0.8300)` | `+91` | `6.4773` | `104.1487` | `1355.48` | `0.00037` | `0.000362` (`0.000362`) |
| `P15 (0.8400)` | `+75` | `6.1270` | `101.5710` | `1306.97` | `0.00190` | `0.000687` (`0.000687`) |
| `P16 (0.8425)` | `+58` | `6.0423` | `100.9723` | `1291.06` | `0.00192` | `0.000611` (`0.000611`) |
| `P17 (0.8450)` | `+48` | `5.9587` | `100.3932` | `1275.31` | `0.00184` | `0.000567` (`0.000567`) |
| `P18 (0.8475)` | `+44` | `5.8762` | `99.8100` | `1259.75` | `0.00185` | `0.000538` (`0.000538`) |
| `P19 (0.8500)` | `+44` | `5.7961` | `99.2322` | `1244.69` | `0.00208` | `0.000536` (`0.000536`) |
| `P20 (0.8525)` | `+47` | `5.7164` | `98.6738` | `1229.66` | `0.00263` | `0.000565` (`0.000565`) |
| `P21 (0.8550)` | `+58` | `5.6380` | `98.1317` | `1214.81` | `0.00375` | `0.000630` (`0.000630`) |
| `P22 (0.8600)` | `+79` | `5.4835` | `97.1223` | `1185.46` | `0.00682` | `0.000758` (`0.000758`) |
| `P23 (0.8650)` | `+142` | `5.3344` | `96.1161` | `1157.14` | `0.01736` | `0.001008` (`0.001008`) |
| `P24 (0.8700)` | `+235` | `5.1895` | `95.1803` | `1129.49` | `0.04941` | `0.001356` (`0.001356`) |
| `P25 (0.8750)` | `+356` | `5.0488` | `94.2763` | `1102.59` | `0.12979` | `0.001627` (`0.001627`) |
| `P26 (0.8800)` | `+506` | `4.9119` | `93.4394` | `1076.30` | `0.45412` | `0.001955` (`0.001955`) |
| `P27 (0.8860)` | `+701` | `4.7756` | `91.2270` | `1051.85` | `5.06287` | `0.002428` (`0.002428`) |

### Table 5 — Theorem 3C Certified $\mathbb{C}^3$ Unimodular Monomial Obstruction Across `P14..P23` ($\chi = 10$, Zero `H6` Content)

| Piece (Row) | $\gamma_p$ | Certified $t_{\mathrm{vis}}(\gamma_p)$ | $u_{\mathrm{rem}}^{\mathrm{hi}} / u_{\mathrm{cap}}^{\mathrm{lo}}$ | `room + 0.35 D` budget (ppm) | Odd-`H8` gain (ppm) | Certified breach (ppm) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `P14 (0.8300)` | `454/1024` | `[0.829785, 0.829949]` | `0.819` | `+2406` | `+10057` | `+7652` |
| `P15 (0.8400)` | `408/1024` | `[0.838034, 0.838194]` | `0.847` | `+1880` | `+2043` | `+164` |
| `P16 (0.8425)` | `383/1024` | `[0.842446, 0.842605]` | `0.883` | `+1631` | `+1850` | `+220` |
| `P17 (0.8450)` | `369/1024` | `[0.844889, 0.845046]` | `0.887` | `+1488` | `+1683` | `+196` |
| `P18 (0.8475)` | `354/1024` | `[0.847479, 0.847636]` | `0.888` | `+1349` | `+1643` | `+295` |
| `P19 (0.8500)` | `340/1024` | `[0.849868, 0.850024]` | `0.893` | `+1227` | `+1545` | `+319` |
| `P20 (0.8525)` | `325/1024` | `[0.852394, 0.852549]` | `0.895` | `+1106` | `+1398` | `+292` |
| `P21 (0.8550)` | `306/1024` | `[0.855535, 0.855690]` | `0.880` | `+972` | `+1247` | `+275` |
| `P22 (0.8600)` | `278/1024` | `[0.860027, 0.860182]` | `0.857` | `+793` | `+999` | `+207` |
| `P23 (0.8650)` | `258/1024` | `[0.863119, 0.863273]` | `0.920` | `+727` | `+886` | `+160` |

---

## 6. Reproducibility & Verification Commands

From the repository root:

```bash
# 1. Pure-stdlib zero-float Fraction verification (both default and -O optimized modes):
python3 -IB research/higher-degree/code/janson-tail-h8-content-gemini-41f5/verify.py
python3 -IB -O research/higher-degree/code/janson-tail-h8-content-gemini-41f5/verify.py

# 2. Full 38-control adversarial, tamper, and live C++17 --falsify suite:
python3 -IB research/higher-degree/code/janson-tail-h8-content-gemini-41f5/test_controls.py
python3 -IB -O research/higher-degree/code/janson-tail-h8-content-gemini-41f5/test_controls.py

# 3. Optional full C++17 zero-libm regeneration (~22 min on 4 threads):
python3 -IB research/higher-degree/code/janson-tail-h8-content-gemini-41f5/verify.py --replay-cpp --full-rerun --threads 4
```
