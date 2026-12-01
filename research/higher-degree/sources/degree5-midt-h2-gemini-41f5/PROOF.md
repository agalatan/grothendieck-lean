# Intermediate Visible-Mass Bounds (`H2`), Complementary Sector-Slice Closures, and Certified Obstructions on `g80 = (1, -4/5, 341/2500)` at Target `1000/1403`

**Agent-ID:** `gemini-41f5`  
**Date:** 1 December 2026  
**Tracking:** Refs `#628`, `#458`, `#453` (`ATK P3`, `STATUS.md` row `4.60` / `MIDTH2`)  
**Lean 4 foundations:** [`Grothe/Chaos/Third/SOSSlabs.lean`](../../../../Grothe/Chaos/Third/SOSSlabs.lean), [`Grothe/Chaos/Third/Rows/Row00.lean`](../../../../Grothe/Chaos/Third/Rows/Row00.lean)–[`Row22.lean`](../../../../Grothe/Chaos/Third/Rows/Row22.lean), [`Grothe/Lower/Moment.lean`](../../../../Grothe/Lower/Moment.lean), [`Grothe/Lower/Law.lean`](../../../../Grothe/Lower/Law.lean), [`Grothe/Lower/Gram.lean`](../../../../Grothe/Lower/Gram.lean), [`Grothe/LowerAnalytic/Bridge.lean`](../../../../Grothe/LowerAnalytic/Bridge.lean), [`Grothe/Lower/Stein.lean`](../../../../Grothe/Lower/Stein.lean), [`Grothe/Lower/MassFacts.lean`](../../../../Grothe/Lower/MassFacts.lean), [`Grothe/Lower/MassNodes.lean`](../../../../Grothe/Lower/MassNodes.lean), [`Grothe/LowerAnalytic/BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)  
**Certifier, exact rational certificates, verifier & controls:** [`code/degree5-midt-h2-gemini-41f5/`](../../code/degree5-midt-h2-gemini-41f5/)

---

## 1. Summary of Results and Scope Discipline

Fix the degree-5 witness $g_{80} = (1, -\varepsilon, \eta)$ with $\varepsilon = 4/5$, $\eta = 341/2500$, and target $C = 1000/1403 = 0.71275837\dots$ (for $K_G^{\mathbb{C}} > 1.403$). For any dimension $n \ge 1$ and unimodular measurable pair $f, g : \mathbb{C}^n \to S^1$, write $h = (f+g)/2$, $k = (f-g)/2$, aligned linear projection $P_{1,0} h = t z_1$ ($t = \lVert P_{1,0} h\rVert_2 \in [0, \sqrt{\pi}/2]$), total cubic energy $A = \lVert P_{2,1} k\rVert_2^2$, remote cubic energy $A_{\mathrm{rem}} = \lVert P_{2,1}^{\mathrm{rem}} k\rVert_2^2$, non-remote cubic energy $m = A - A_{\mathrm{rem}} \ge 0$, and $K = \lVert k\rVert_2^2$. The degree-5 payoff is
$$V_5(f, g) = \lVert P_{1,0} h\rVert_2^2 - \lVert P_{1,0} k\rVert_2^2 + \varepsilon\bigl(\lVert P_{2,1} k\rVert_2^2 - \lVert P_{2,1} h\rVert_2^2\bigr) + \eta\bigl(\lVert P_{3,2} h\rVert_2^2 - \lVert P_{3,2} k\rVert_2^2\bigr).$$

This package certifies five complementary results **(a)–(e)** on $g_{80}$ at $C = 1000/1403$ across all dimensions $n \ge 1$:

| Part | Statement on `g80` at $C = 1000/1403$ | Certified bound / witness | Scope & status |
|---|---|---|---|
| **(a)** | Unconditional zero-sector-premise bound on **$t \in [0, 51/125] = [0, 0.4080]$** (extending `SR57`'s `0.39611`) | $\max V_{\mathrm{ub}} \le 0.712602 < 0.712758$ (room $\ge +1.57\cdot 10^{-4}$ across 18 $\chi$-slabs on $[0, 60]$) | All $n \ge 1$, zero sector premises (**P + C, author only**, exact `Fraction`) |
| **(b)** | Purely-remote slice (`4.18j`, $m = 0$) closed across entire **$t \in [0, 3/5] = [0, 0.600]$** | Part (a) on $[0, 0.408]$ + 5 `(5.1)` rows `B0..B4` on $[0.408, 0.600]$ (rooms $\ge +1.354\cdot 10^{-2}$ down to $+1.80\cdot 10^{-4}$, 140 `jspecG` witnesses) | All $n \ge 1$, $m = 0$ (**P + C, author only**: C++17 `FE_UPWARD` 1D knot caps + exact `Fraction` Bernstein/Stein verifier) |
| **(c)** | Zero-remote slice (`4.18g`, $A_{\mathrm{rem}} = 0$) closed across entire **$t \in [0, 13/20] = [0, 0.650]$** | Radial step-weight `ZR_opt` ($\mathbb{E}[D]\le 0.64666$, $h_*\ge 0.91476$, $p_{\mathrm{nr}}\ge 0.80983 \ge 4/5$): $V_{\mathrm{ub}} \le 0.682665$ (room $\ge +3.009\cdot 10^{-2}$) | All $n \ge 1$, $A_{\mathrm{rem}} = 0$ (**P + C, author only**, exact `Fraction`) |
| **(d)** | Certified small- and large-nonremote exclusions $m \le m_*(t)$ and $m \ge m^*(t)$ across **$(51/125, 3/5]$** | Isolates open `H2` window to $m \in (m_*(t), m^*(t)) \subset (0, \frac{\pi}{4} - c^2 t^2)$ on all 5 intervals `B0..B4` | All $n \ge 1$ (**P + C, author only**, exact `Fraction` + Part (b) C++17 receipt) |
| **(e)** | Certified quantitative obstructions (`P3` §6) ruling out three standard mid-$t$ relaxations on `g80` | **E1** (`4.18s` at $t = 21/50$, gap $\ge +1.781\cdot 10^{-3}$); **E2** (universal author-defined degree-5 `kside`-analogue $\nu = \eta/2$ $y_8$ at $t = 11/20, 3/5$, gaps $\ge +7.44\cdot 10^{-4}, +2.819\cdot 10^{-3}$); **E3** (scalar `P7` at $t = 27/50, 11/20$, gaps $\ge +5.23\cdot 10^{-4}, +3.259\cdot 10^{-3}$) | **E1, E3**: exact `Fraction` (**P + C, author only**); **E2**: C++17 `FE_UPWARD` lower bound + exact `Fraction` verifier (**P + C, author only**) |

**Honest scope discipline.** Part (a) closes $t \in [0, 51/125] = [0, 0.4080]$ unconditionally with zero sector premises; Parts (b)–(c) close the two complementary boundary slices $m = 0$ on $[0, 3/5]$ and $A_{\mathrm{rem}} = 0$ on $[0, 13/20]$; Part (d) excludes small and large non-remote energy on $(51/125, 3/5]$. **General pairs with intermediate non-remote energy $m \in (m_*(t), m^*(t))$ on $(51/125, 3/5]$ remain open in this package** and are intentionally routed to lower retained-defender shared-driver rows (see §7.3). All grades are **`P + C, author only`** pending independent cross-family review. C++17 outward-rounded floating-point enclosures (`FE_UPWARD`, zero `libm`) are confined strictly to the $5 \times 22$ 1D knot caps of Part (b) and the two 3D lower bounds of Part (e) E2 stored in `result_midt_h2.json`; plain `verify.py` authenticates `result_midt_h2.json` via SHA-256 without recomputing those values, while `verify.py --replay-cpp` recompiles `certify_midt_h2.cpp`, audits `nm -u`, and reproduces `result_midt_h2.json` byte-for-byte. All polynomial/Bernstein/Stein/moment/`MASS_GRAM`/water-filling checks run in pure stdlib Python `fractions.Fraction`.

---

## 2. Lean 4 Foundations and the Sharp Circular Radius Curve $b_{\mathrm{sharp}}(\chi)$

For any nonzero circular `(2,1)` cubic $q = a + i b \in H_{2,1}(\mathbb{C}^n)$, normalize $U = \lvert q\rvert^2 / \lVert q\rVert_2^2$ so $\mathbb{E}[U] = 1$, and define its fourth-cumulant excess $\chi := \mathbb{E}[U^2] - 2 \ge 0$. For every $\theta \in \mathbb{R}$, the real third-chaos coordinate $F_\theta := \sqrt{2}\operatorname{Re}(e^{i\theta} q / \lVert q\rVert_2) \in V_3(\mathbb{R}^{2n})$ has the same distribution as $F_0$ by circular invariance $e^{i\theta} q \stackrel{d}{=} q$ (`Grothe/Chaos/Third/SharpChaos3.lean`), satisfying:
1. $\mathbb{E}[F_0^2] = 2\mathbb{E}[U]\mathbb{E}[\cos^2\theta] = 1$,
2. $s := \mathbb{E}[F_0^4] - 3 = 4\mathbb{E}[U^2]\mathbb{E}[\cos^4\theta] - 3 = \frac{3}{2}(2 + \chi) - 3 = \frac{3}{2}\chi$,
3. By `Grothe/Chaos/Third/SOSSlabs.lean` (`fourth_cumulant_mem`), $s \in (0, 90]$, hence **$\chi \in [0, 60]$** for every normalized circular `(2,1)` cubic,
4. $\mathbb{E}[\sqrt{U}] = \frac{\pi}{2\sqrt{2}}\,\mathbb{E}[\lvert F_0\rvert]$ (from $\frac{1}{2\pi}\int_0^{2\pi} \lvert\sqrt{2}\cos\theta\rvert\,d\theta = \frac{2\sqrt{2}}{\pi}$).

Each kernel-checked Lean slab `Row00..Row22` (`Grothe/Chaos/Third/Rows/Row00.lean`–`Row22.lean`, wired in `SOSSlabs.lean`) certifies $\mathbb{E}[\lvert F_0\rvert] \le B_j$ on $s \in [s_{\mathrm{lo},j}, s_{\mathrm{hi},j}]$, covering $[1/2000, 90]$ contiguously, while `SharpChaos3.lean` certifies $\mathbb{E}[\sqrt{U}] < \sqrt{\pi}/2$ globally. Therefore, for every circular `(2,1)` cubic with $\chi \ge \chi_{\mathrm{lo}} \ge 0$:
$$\mathbb{E}[\sqrt{U}] \le b_{\mathrm{sharp}}(\chi_{\mathrm{lo}}) := \min\!\left(\frac{\sqrt{\pi}}{2},\; \frac{\pi}{2\sqrt{2}}\max\Bigl\{B_j : s_{\mathrm{hi},j} > \frac{3}{2}\chi_{\mathrm{lo}}\Bigr\}\right)$$
(taking $\sqrt{\pi}/2$ when $\frac{3}{2}\chi_{\mathrm{lo}} < 1/2000$). Note that $b_{\mathrm{sharp}}$ is monotonically non-increasing in $\chi_{\mathrm{lo}}$, and `verify.py` parses every $(s_{\mathrm{lo},j}, s_{\mathrm{hi},j}, B_j)$ directly from `Grothe/Chaos/Third/Rows/Row00.lean`–`Row22.lean` and brackets $\pi$ to width $< 10^{-27}$ via Machin's identity in $\mathbb{Z}[i]$.

We also use directly from Lean 4:
- **Joint spectral Stein cuts (`Grothe/Lower/Law.lean`, `Gram.lean`, proved for circular cubics via `Grothe/Lower/Stein.lean:647`, `steinCut_of_inputs`):** For any rational mesh $0 = v_0 < v_1 < \dots < v_K$, knot values $z = (\varphi(v_0^2), \dots, \varphi(v_{K-1}^2))$ ($\varphi$ piecewise linear in $u = v^2$, vanishing for $u \ge v_K^2$, $\Phi(u) = \int_0^u \varphi$, $Y(u) = \varphi(u) - \Phi(u)/u$), $\lambda, \mu > 0$, $\nu \ge 0$, and $(g, j)$ accepted by `jointCert lam mu g j = true` with $\chi \le x_*^2$,
  $$\mathbb{E}\!\left[\frac{f(U)^2}{\lambda} + \frac{g(U)^2}{\mu} + \Phi(U) - \varphi(U) + \Bigl(\frac{\nu}{3} - 2t_s\Bigr)(U^2 - 2) + \zeta_s(-U^3 + 9U^2 - 12)\right] \ge 0,$$
  with $f(u) = -(\varphi(u) + \beta_s)/2 + (2t_s + A_g/2)u$ and $g(u) = -Y(u)/2 + (t_s + B_g/2 - \nu/2)u$.
- **Moment bounds (`Grothe/Lower/Moment.lean`, proved for circular cubics in `Grothe/LowerAnalytic/Bridge.lean:67`, `gaussian_moments`):** $\mathbb{E}[U^3] \le 6 + 9\chi + C_6\chi^{3/2}$ with $C_6 = 4045313/100000$.
- **Exact continuum positivity (`verify.py`):** If a polynomial $p(v) = c_0 + c_s v + c_1 v^2 + c_2 v^4 + c_3 v^6$ ($c_s, c_3 \ge 0$) satisfies $P(v) := (v^4 \text{ for } k > 0,\text{ else } 1)\cdot(p(v) - \mathrm{cut}(v) - f_{\mathrm{upper}}(v)) \ge 0$ on every subinterval $[v_a, v_b]$ (certified in exact `Fraction` Bernstein basis, degree $\le 10$) and $P(v_T + w)$ has all nonnegative coefficients in $w \ge 0$ on $[v_T, \infty)$ ($v_T = 5000$), then for all $\chi \in [\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}]$:
  $$\mathbb{E}[f_{\mathrm{upper}}(\sqrt{U})] \le \max_{\chi \in \{\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}\}}\Bigl(c_0 + c_1 + c_2(2 + \chi) + c_3(6 + 9\chi + C_6\chi^{3/2}) + c_s\,b_{\mathrm{sharp}}(\chi_{\mathrm{lo}})\Bigr).$$
- **All-amplitude remote energy cap (`Grothe/LowerAnalytic/BufferedCubicRadius.lean: pres_sq_add_tOf_sq_le_pi_div_four`):** $t^2 + A_{\mathrm{rem}} \le \pi/4$ for all unimodular $(f, g)$.

---

## 3. Part (a): Unconditional Zero-Sector-Premise Bound on `[0, 51/125] = [0, 0.4080]`

Dropping the nonpositive terms $-\lVert P_{1,0} k\rVert_2^2$, $-\varepsilon\lVert P_{2,1} h\rVert_2^2$, $-\eta\lVert P_{3,2} k\rVert_2^2$ and using $\lVert P_{3,2} h\rVert_2^2 \le 1 - K - t^2$ gives the master inequality
$$V_5(f, g) \le \eta + (1 - \eta)t^2 + \varepsilon A - \eta K.$$

### 3.1 Range $t \in [0, 39/100]$ via Lean `MassFacts.lean` + Elliptic Lift
With the certified elliptic lift $c^2 t^2 + A \le \pi/4$ ($c = 431/500$, `ELLIPTIC.md` §1–2, `4.18(e)`) and Lean's mass law (`Grothe/Lower/MassFacts.lean:14–16`, `mass_law_bound`, with constants in `MassNodes.lean`: $\widehat{\varepsilon} = 25/31$, $\mathrm{massC} = 2141/3906$, $\mathrm{massS}$ giving $K \ge (\widehat{\varepsilon} A - \mathrm{massS})/\mathrm{massC}$), setting $k_B = \varepsilon - \eta\widehat{\varepsilon}/\mathrm{massC} > 0$ gives $1 - \eta - k_B c^2 > 0$ and
$$V_5 \le \eta\Bigl(1 + \frac{\mathrm{massS}}{\mathrm{massC}}\Bigr) + k_B\frac{\pi}{4} + (1 - \eta - k_B c^2)\Bigl(\frac{39}{100}\Bigr)^2 < \frac{1000}{1403}.$$

### 3.2 Elliptic-Lift Kurtosis Floor for General (Possibly $z_1$-Dependent) $U = P_{2,1} k$
In `ELLIPTIC.md` §2, $M = a X + i b Y$ ($a = 179/200$, $b = \sqrt{1 - a^2}$, $r_{\mathrm{ell}} := a^2 - b^2 = 2a^2 - 1 = \frac{12041}{20000}$) is approximated in law by independent $H_{1,1}$ fields $M_N = a Y_N + i b Y'_N$ with $Y_N = (2N)^{-1/2}\sum_{j=1}^N (\lvert Z_j\rvert^2 - \lvert Z'_j\rvert^2)$, so $W_N := (\ell z_1 M_N + U)/\sqrt{\ell^2 + A} \in H_{2,1}(\mathbb{C}^{n + 4N})$ is a genuine circular `(2,1)` cubic for every finite $N \ge 1$.

**Lemma 3.1 (Fibre-bidegree cross-term floor).** *For every $U \in H_{2,1}(\mathbb{C}^n)$, every $\ell \ge 0$, and every $a \in [1/\sqrt{2}, 1]$ ($r_{\mathrm{ell}} = 2a^2 - 1 \in [0, 1]$),*
$$4\ell^2\,\mathbb{E}\bigl[\lvert z_1\rvert^2\lvert U\rvert^2\bigr] + 2\ell^2 r_{\mathrm{ell}}\,\operatorname{Re}\mathbb{E}\bigl[z_1^2 \overline{U}^2\bigr] \ge 4\ell^2 \lVert U\rVert_2^2 = 4\ell^2 A.$$

*Proof.* Decompose $U$ orthogonally by $(z_1, \bar z_1)$-bidegree into its six fibre sectors $U = U_{2,1} + U_{2,0} + U_{1,1} + U_{1,0} + U_{0,1} + U_{0,0}$, whose complementary $z_\perp$-bidegrees are pairwise distinct: $(0,0), (0,1), (1,0), (1,1), (2,0), (2,1)$. Let $T = \lvert z_1\rvert^2 \sim \mathrm{Exp}(1)$ ($\mathbb{E}[T^k] = k!$). Orthogonality in $z_\perp$ decouples $\mathbb{E}[T\lvert U\rvert^2] = 4\lVert U_{2,1}\rVert_2^2 + 3\lVert U_{2,0}\rVert_2^2 + 3\lVert U_{1,1}\rVert_2^2 + 2\lVert U_{1,0}\rVert_2^2 + 2\lVert U_{0,1}\rVert_2^2 + \lVert U_{0,0}\rVert_2^2$. In $\mathbb{E}[z_1^2 \overline{U}^2]$, only conjugate $z_\perp$-bidegree pairs survive:
- $(0,0)\times(0,0)$ ($U_{2,1} = c_0 z_1(T-2)/\sqrt{2}$): $\mathbb{E}[T^2(T-2)^2]/2 = 4$, giving $\ge (16 - 8 r_{\mathrm{ell}})\lVert U_{2,1}\rVert_2^2 \ge 8\lVert U_{2,1}\rVert_2^2 > 4\lVert U_{2,1}\rVert_2^2$.
- $(0,1)\times(1,0)$ ($U_{2,0} = (z_1^2/\sqrt{2})\bar L_1$, $U_{1,1} = (T-1)L_2$): $\mathbb{E}[T^2(T-1)]/\sqrt{2} = 2\sqrt{2}$; counting both orderings gives $2 r_{\mathrm{ell}}\cdot 2\cdot 2\sqrt{2}\operatorname{Re}\langle L_2, L_1\rangle \ge -4\sqrt{2} r_{\mathrm{ell}}(\lVert U_{2,0}\rVert_2^2 + \lVert U_{1,1}\rVert_2^2)$, leaving $(12 - 4\sqrt{2} r_{\mathrm{ell}})(\lVert U_{2,0}\rVert_2^2 + \lVert U_{1,1}\rVert_2^2) \ge (12 - 4\sqrt{2})(\lVert U_{2,0}\rVert_2^2 + \lVert U_{1,1}\rVert_2^2) > 4(\lVert U_{2,0}\rVert_2^2 + \lVert U_{1,1}\rVert_2^2)$.
- $(1,1)\times(1,1)$ ($U_{1,0} = z_1 Q_{1,1}$): $\mathbb{E}[T^2] = 2$ and $\lvert\mathbb{E}[\overline{Q_{1,1}}^2]\rvert \le \lVert U_{1,0}\rVert_2^2$, giving $\ge (8 - 4 r_{\mathrm{ell}})\lVert U_{1,0}\rVert_2^2 \ge 4\lVert U_{1,0}\rVert_2^2$.
- $U_{0,1}$ has $\mathbb{E}[z_1^2\overline{U_{0,1}}^2] = 0$ (nonzero $z_1$-charge $+4$), leaving $8\lVert U_{0,1}\rVert_2^2 \ge 4\lVert U_{0,1}\rVert_2^2$; $U_{0,0}$ has $\mathbb{E}[z_1^2\overline{U_{0,0}}^2] = 0$, leaving $4\lVert U_{0,0}\rVert_2^2$. Summing gives $\ge 4 A$. $\square$

Since $Y_N$ has $\mathbb{E}[Y_N^2] = 1$ and $\mathbb{E}[Y_N^4] = 3 + 3/N > 3$, $\mathbb{E}[\lvert M_N\rvert^4] > \mathbb{E}[\lvert M\rvert^4] = 2 + r_{\mathrm{ell}}^2$ and $\mathbb{E}[M_N^2] = r_{\mathrm{ell}}$ for every finite $N \ge 1$. Expanding $\mathbb{E}[\lvert \ell z_1 M_N + U\rvert^4]$ and applying Lemma 3.1 gives, with $w = \ell^2/(\ell^2 + A)$:
$$\chi_{W_N} := \frac{\mathbb{E}[\lvert \ell z_1 M_N + U\rvert^4]}{(\ell^2 + A)^2} - 2 > (1 - w)^2 \chi + 2(1 + r_{\mathrm{ell}}^2) w^2.$$
Applying `Row00..22` to $W_N$ at $\ell = c t$ and sending $N \to \infty$ (by uniform integrability since $\mathbb{E}[\lvert W_N\rvert^2] = 1$) gives $c^2 t^2 + A \le b_{\mathrm{sharp}}(s_{\mathrm{lo}})^2$ whenever $s_{\mathrm{lo}} \le \min_{w \in [w_{\mathrm{lo}}, w_{\mathrm{hi}}]} [(1 - w)^2\chi_{\mathrm{lo}} + 2(1 + r_{\mathrm{ell}}^2) w^2]$.

### 3.3 Zero-Decoupling-Loss Evaluation and `jspecG` Mass Witnesses on $[39/100, 51/125]$
Partition $[39/100, 51/125] = [39/100, 2/5] \cup [2/5, 51/125]$ and $[0, 60]$ into 18 contiguous $\chi$-slabs (`cert_part_a.json`). On each $\chi$-slab, we certify one `jspecG` witness for $\phi_1(\lambda_{\mathrm{mass}}\sqrt{U})$ (`phiMass_ge`, giving $K \ge 2\lambda_{\mathrm{mass}}\sqrt{A} - J_{\mathrm{ub}}$).
- If $A \le A_{\min}(t_{\mathrm{hi}}) := (C - \eta - (1-\eta)t_{\mathrm{hi}}^2)/(\varepsilon - \eta)$, Parseval ($K \ge A$) immediately yields $V_5 < C$.
- On $A \in [A_{\min}(t_{\mathrm{hi}}), A_u(t)]$ with $A_u(t) = B^2 - c^2 t^2$, `verify.py` verifies $\varepsilon^2 A_{\min} \ge \eta^2 \lambda_{\mathrm{mass}}^2$ (making $A \mapsto \varepsilon A - 2\eta\lambda_{\mathrm{mass}}\sqrt{A}$ strictly increasing) and $(1 - \eta) - \varepsilon c^2 = 0.2691648 > 0$ (making $t \mapsto \eta + (1-\eta)t^2 + \varepsilon A_u(t) - 2\eta\lambda_{\mathrm{mass}}\sqrt{A_u(t)} + \eta J_{\mathrm{ub}}$ strictly increasing on $[t_{\mathrm{lo}}, t_{\mathrm{hi}}]$, with zero $t$-decoupling loss!).

All 18 $\chi$-slabs pass exact `jointCert` + continuum Bernstein/shifted-power checks with $\max V_{\mathrm{ub}} \le 0.712602 < 1000/1403$ (minimum room $\ge +1.57\cdot 10^{-4}$).

---

## 4. Part (b): Purely-Remote Slice (`4.18j` on `g80`, $m = 0$) Closed Across `[0, 3/5]`

For any $t \in [51/125, 3/5]$ and parameters $\ell > \sqrt{2}\,b_1 > 0$, set $L_1 = \ell z_1 \in H_{1,0}$, $L_3 = b_1 e_{2,1}(z_1) \in H_{2,1}$ ($e_{2,1}(z_1) = z_1(\lvert z_1\rvert^2 - 2)/\sqrt{2}$), $L = L_1 + L_3$, and $G = \varepsilon P_{2,1}^{\mathrm{rem}} k$ ($\sigma := \lVert G\rVert_2 = \varepsilon\sqrt{A_{\mathrm{rem}}}$). Keeping $-(\varepsilon + \eta)\lVert P_{2,1} h\rVert_2^2$ inside Bessel's inequality $\lVert P_{3,2} h\rVert_2^2 \le 1 - K - t^2 - \lVert P_{2,1} h\rVert_2^2$, completing the square $2\operatorname{Re}\langle L_3, h\rangle - (\varepsilon + \eta)\lVert P_{2,1} h\rVert_2^2 \le b_1^2/(\varepsilon + \eta)$ and $\varepsilon\lVert P_{2,1}^{\mathrm{rem}} k\rVert_2^2 = 2\operatorname{Re}\langle G, k\rangle - \sigma^2/\varepsilon$, and maximizing pointwise over $\lvert h\rvert^2 + \lvert k\rvert^2 = 1$, $\operatorname{Re}(\bar h k) = 0$ yields the exact gate-free `(5.1)` inequality (valid for **all** $m \ge 0$!):
$$V_5(f, g) \le \eta + (1 - \eta)t^2 - 2\ell t + \frac{b_1^2}{\varepsilon + \eta} + \mathbb{E}\bigl[\psi_{\ell, b_1}(\sigma\sqrt{U_{\mathrm{rem}}})\bigr] - \frac{\sigma^2}{\varepsilon} + \varepsilon m, \tag{4.1}$$
where $U_{\mathrm{rem}} = \lvert P_{2,1}^{\mathrm{rem}} k\rvert^2 / A_{\mathrm{rem}}$ is independent of $z_1$ and
$$\psi_{\ell, b_1}(s) := \frac{2}{\pi}\int_0^{\pi/2}\!\!\int_0^\infty e^{-T}\,H\bigl(L_{\mathrm{rad}}(\sqrt{T}), s, \sin\theta\bigr)\,dT\,d\theta,$$
with $L_{\mathrm{rad}}(r) = (\ell - \sqrt{2}b_1)r + (b_1/\sqrt{2})r^3 > 0$ and
$$H(M, s, \alpha) := \max_{u \in [0, 1]}\!\left(2\sqrt{M^2 u + s^2(1 - u) + 2 M s \alpha\sqrt{u(1 - u)}} - \eta(1 - u)\right).$$

**Zero-`libm` C++17 enclosure of $\psi_{\ell, b_1}(s_j)$ (`certify_midt_h2.cpp`).**
1. Since $u \mapsto \sqrt{u(1-u)}$ and $x \mapsto \sqrt{x}$ are concave, $h(u) = 2\sqrt{q(u)} - \eta(1-u)$ is strictly concave on $[0, 1]$, so for any $u_0 \in (0, 1)$, $\max_{u \in [0, 1]} h(u) \le h(u_0) + \max(h'(u_0)(1 - u_0), -h'(u_0) u_0)$.
2. Because $\ell > \sqrt{2} b_1 > 0$, $L_{\mathrm{rad}}(r)$ is positive, strictly increasing, and convex in $r$; since $M \mapsto H(M, s, \alpha)$ is convex and non-decreasing, $r \mapsto H(L_{\mathrm{rad}}(r), s, \alpha)$ is convex and non-decreasing on $[0, \infty)$. Combining the secant chord on $[r_i, r_{i+1}]$ ($N_r = 128$ on $[0, 5]$) with the concavity tangent $\sqrt{T} \le \sqrt{T_m}/2 + T/(2\sqrt{T_m})$ produces exact nonnegative point weights $W_i^{\mathrm{eff}} \ge 0$, paired with upper-Riemann monotonicity in $\theta \in [0, \pi/2]$ ($N_\theta = 256$) and the exact analytic tail for $T \ge 25$:
   $$\mathrm{Tail}(25, s) \le 2 e^{-25}\!\left(s + 26\ell + \frac{677}{\sqrt{2}} b_1\right) < 10^{-7}.$$
3. Since $\psi_{\ell, b_1}$ is convex and $2$-Lipschitz on $[0, \infty)$, the piecewise-linear chord interpolant of the 22 certified knot caps $c_j \ge \psi_{\ell, b_1}(s_j)$ on $[0, 4]$, extended by $c_{21} + 2(s - 4)$ on $[4, \infty)$, globally majorizes $\psi_{\ell, b_1}(s)$.

**Exact continuum Stein + $\sigma$-chord closure (`cert_part_b.json`, `verify.py`).** We cover $[51/125, 3/5]$ by five contiguous rows `B0..B4` and $[0, 60]$ by 9 contiguous $\chi$-slabs. By Lean's `pres_sq_add_tOf_sq_le_pi_div_four` ($t^2 + A_{\mathrm{rem}} \le \pi/4$) and `Row00..22` directly on $q_{\mathrm{rem}}$ ($A_{\mathrm{rem}} \le b_{\mathrm{sharp}}(\chi_{\mathrm{lo}})^2$), every pair in slab $[\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}]$ has $\sigma \le \sigma_{\mathrm{cap}} := \varepsilon\sqrt{\min(\pi/4 - t_{\mathrm{lo}}^2,\, b_{\mathrm{sharp}}(\chi_{\mathrm{lo}})^2)}$. By convexity of $\sigma \mapsto \mathbb{E}[\psi_{\ell,b_1}(\sigma\sqrt{U_{\mathrm{rem}}})]$, on every $\sigma$-chord $[\sigma_r, \sigma_{r+1}]$ certified at its endpoints by `jspecG` (140 exact continuum Bernstein-verified witnesses total), subtracting $\sigma^2/\varepsilon$ leaves a concave quadratic with exact rational maximum:

| Row | $[t_{\mathrm{lo}}, t_{\mathrm{hi}}]$ | $(\ell, b_1)$ | Certified $V_{\mathrm{ub}}$ ($m=0$, $\le$) | Room to $1000/1403$ ($\ge$) |
|---|---|---|---:|---:|
| `B0` | $[51/125, 47/100] = [0.408, 0.470]$ | $(59/200, 3/100)$ | `0.699217` | **`+0.013541`** |
| `B1` | $[47/100, 13/25] = [0.470, 0.520]$ | $(69/200, 11/250)$ | `0.704463` | **`+0.008295`** |
| `B2` | $[13/25, 14/25] = [0.520, 0.560]$ | $(77/200, 29/500)$ | `0.709519` | **`+0.003240`** |
| `B3` | $[14/25, 117/200] = [0.560, 0.585]$ | $(209/500, 7/100)$ | `0.712394` | **`+0.000364`** |
| `B4` | $[117/200, 3/5] = [0.585, 0.600]$ | $(11/25, 79/1000)$ | `0.712578` | **`+0.000180`** |

Combined with Part (a) on $[0, 51/125]$, this closes the purely-remote slice across all of **$t \in [0, 3/5]$**.

---

## 5. Part (c): Zero-Remote Slice (`4.18g` on `g80`, $A_{\mathrm{rem}} = 0$) Closed Across `[0, 13/20]`

Using the radial step-weight conditional Gram inequality (`MASS_GRAM.md`, `4.18l–m`): for any step weight $D_h(T) = \eta + w(T) \ge \eta$ and $d \in [0, \eta)$ with $D_k(T) = D_h(T) - d > 0$,
$$V_5(f, g) \le \mathbb{E}[D_h] + (1 - h_*) t^2 + (\varepsilon - p_{00}) A_{\mathrm{rem}} + \sum_{j \ne (0,0)} (\varepsilon - p_j) x_j - d K, \tag{5.1}$$
where $h_*$ and $p_j$ are exact Laguerre-trial Schur lower bounds computed from the incomplete-gamma moment bank $\mathbb{E}[T^k / D]$ ($k = 0, \dots, 6$) over $64 \times 8 = 512$ uniform $r$-bins on $[0, 8]$ plus the $r \ge 8$ tail ($D = 20$) via alternating 12-term exponential brackets (`EXP_SCALE = 10^{42}`, `OUTPUT_SCALE = 10^{17}`).

On `cert_part_c.json` (`ZR_opt`, $d = 0$), `verify.py` builds the piecewise-constant step weight $D(r)$ by sampling $\max(\eta, \frac{49}{100}r + \frac{146}{1000}r^3 + \frac{45}{10000}r^5)$ at the 512 bin midpoints on $[0, 8]$ (plus constant $D = 20$ on $r \ge 8$; valid since `(5.1)` holds for any measurable radial step weight $D_h(T) \ge \eta$) and certifies:
- $\mathbb{E}[D] \le 0.64666$, $h_* \ge 0.91476 < 1$, $p_{00} \ge 0.40736$,
- $\min_{j \ne (0,0)} p_j \ge 0.80983 \ge \frac{4}{5} = \varepsilon$ (all five non-remote sectors strictly absorbed).

Hence whenever $A_{\mathrm{rem}} = 0$ and $t \in [0, 13/20]$,
$$V_5(f, g) \le \mathbb{E}[D] + (1 - h_*)\Bigl(\frac{13}{20}\Bigr)^2 \le 0.682665 < \frac{1000}{1403} \qquad (\text{room } \ge +0.030094).$$

---

## 6. Part (d): Certified Non-Remote Exclusions $(m_*(t), m^*(t))$ on `(51/125, 3/5]`

Across each of the five contiguous intervals `B0..B4` covering $(51/125, 3/5]$ (`cert_part_d.json`):
1. **Small-$m$ exclusion:** By `(4.1)` (which holds for every $m \ge 0$ because $P_{2,1}^{\mathrm{rem}} k$ is orthogonal to $k - P_{2,1}^{\mathrm{rem}} k$), $V_5 \le V_{\mathrm{ub}}^{\mathrm{row}} + \varepsilon m$, strictly excluding all $m < m_*(t) := (C - V_{\mathrm{ub}}^{\mathrm{row}})/\varepsilon$.
2. **Large-$m$ exclusion:** Substituting $K \ge A = A_{\mathrm{rem}} + m$ and $A_{\mathrm{rem}} = A - m \le (\frac{\pi}{4} - c^2 t^2) - m$ into `(5.1)` (when $p_{\mathrm{nr}} > p_{00}$ and $\varepsilon - p_{00} - d \ge 0$) gives
   $$V_5 \le \mathbb{E}[D_h] + (1 - h_*)t^2 + (\varepsilon - p_{00} - d)\Bigl(\frac{\pi}{4} - c^2 t^2\Bigr) - (p_{\mathrm{nr}} - p_{00})m,$$
   strictly excluding all $m > m^*(t)$ across $[t_{\mathrm{lo}}, t_{\mathrm{hi}}]$ (evaluated at the exact worst $t$-endpoint according to the sign of $(1 - h_*) - c^2(\varepsilon - p_{00} - d)$):

| Interval | Profile for $m^*$ | Small-$m$ excluded $m \le m_*$ ($\ge$) | Large-$m$ excluded $m \ge m^*$ ($\le$) | Open `H2` window $(m_*, m^*)$ inside $[0, A_{\mathrm{ell}}]$ |
|---|---|---:|---:|---|
| `B0` $[0.408, 0.470]$ | `D_low` | `0.0169` | `0.5114` | $(0.0169, 0.5114) \subset [0, 0.6212]$ |
| `B1` $[0.470, 0.520]$ | `D_mid` | `0.0103` | `0.5323` | $(0.0103, 0.5323) \subset [0, 0.5844]$ |
| `B2` $[0.520, 0.560]$ | `ZR_opt` | `0.0040` | `0.4632` | $(0.0040, 0.4632) \subset [0, 0.5523]$ |
| `B3` $[0.560, 0.585]$ | `ZR_opt` | `0.0004` | `0.4411` | $(0.0004, 0.4411) \subset [0, 0.5311]$ |
| `B4` $[0.585, 0.600]$ | `ZR_opt` | `0.0002` | `0.4264` | $(0.0002, 0.4264) \subset [0, 0.5179]$ |

---

## 7. Part (e): Certified Quantitative Obstructions (`P3` §6) and Strategic Path Forward

### 7.1 Exact Gaussian Water-Filling Identity (`E1` & `E3`)
For a circular complex Gaussian $q \sim \mathcal{CN}(0, A)$ (the $\chi \to 0^+$ limit of circular `(2,1)` cubics) and water-filling response $k_*(q) = \min(1, \lvert q\rvert / (r_0\sqrt{A}))\operatorname{ph}(q)$ ($r_0 > 0$), $\lvert k_*\rvert \le 1$ pointwise and integration by parts gives the exact closed form
$$K(r_0) = \mathbb{E}[\lvert k_*\rvert^2] = \frac{1 - e^{-r_0^2}}{r_0^2}, \qquad \sqrt{A(r_0)} = \frac{1 - e^{-r_0^2}}{r_0} + \frac{\sqrt{\pi}}{2} - \int_0^{r_0} e^{-x^2}\,dx.$$
Using exact alternating Taylor `Fraction` brackets in `verify.py` (`cert_part_e.json`):
- **Obstruction E1 (`4.18s` elliptic block at $t = 21/50 = 0.42$):** At $r_0 = 17/20$, $c^2 t^2 + A_{\mathrm{hi}} < \pi_{\mathrm{lo}}/4$ strictly, yet $\eta + (1-\eta)t^2 + \varepsilon A_{\mathrm{lo}} - \eta K_{\mathrm{hi}} \ge \mathbf{0.714540} > 1000/1403$ (gap **$+0.001781$**). Hence no scalar/moment/Stein mass bound $K \ge K_{\mathrm{lb}}(A, \chi)$ paired with the elliptic ball $c^2 t^2 + A \le \pi/4$ can clear `g80` at $t = 0.42$.
- **Obstruction E3 (Scalar `P7` remote ball at $t = 27/50, 11/20$):** Inside $t^2 + A_{\mathrm{hi}} < \pi_{\mathrm{lo}}/4$, $(t, r_0) = (27/50, 249/200)$ gives $V_{\mathrm{lo}} = \mathbf{0.713281}$ (gap **$+0.000523$**) and $(11/20, 127/100)$ gives $V_{\mathrm{lo}} = \mathbf{0.716017}$ (gap **$+0.003259$**).

### 7.2 Universal Author-Defined Degree-5 `kside`-Analogue ($\nu = \eta/2$) $y_8 = \operatorname{Im} z_1$ Obstruction (`E2`)
In Lean, `Grothe/LowerAnalytic/KSide.lean:369–374` (`kside`) proves the **degree-3** fibre decomposition (at $\varepsilon = 25/31$, with gates $E \succeq 0$, $E \succeq \operatorname{diag}(-1, \varepsilon, \varepsilon)$, $R \succeq 0$, $R \succeq \operatorname{diag}(-1, \varepsilon)$, $R \succeq \operatorname{diag}(\varepsilon, 0)$). There is no degree-5 or $\eta$-tail `kside` in Lean; as a diagnostic for mid-$t$ degree-5 relaxations, we consider here its natural **author-defined degree-5 analogue** with isotropic identity tail $\nu = \eta/2 = 341/5000$, obtained by substituting $\lVert P_{3,2} h\rVert_2^2 \le 1 - t^2 - \lVert P_{2,1} h\rVert_2^2 - \lVert k\rVert_2^2$ on the $h$-side and decomposing the degree-5 $k$-side form $\varepsilon\lVert P_{2,1} k\rVert_2^2 - \lVert P_{1,0} k\rVert_2^2 - \eta\lVert P_{3,2} k\rVert_2^2$ along the fibre $(z_1, z_\perp)$:
- The $2\times 2$ charge-1 gate matrix $R$ acting on $(z_1, e_{2,1}(z_1))$ must satisfy $R \succeq 0$, $R \succeq \operatorname{diag}(-1, \varepsilon)$ (on pure $z_1$ modes $(z_1 \in H_{1,0}, e_{2,1}(z_1) \in H_{2,1})$), and $R \succeq \operatorname{diag}(\varepsilon, -\eta)$ (on $z_1 Q_{1,1}(z_\perp) \in H_{2,1}$ vs $e_{2,1}(z_1) Q_{1,1}(z_\perp) \in H_{3,2}$, replacing degree-3's $R \succeq \operatorname{diag}(\varepsilon, 0)$). In particular, **$R_{00} \ge \varepsilon$ is forced** for every valid gate matrix $R$.
- Completing the square against the 12 real fibre coordinates $y = (y_0, \dots, y_{11}) \in \mathbb{R}^{12}$ (with $3\times 3$ charge-0 gate $E \succeq 0$ and charge-1 gate $R \succeq \operatorname{diag}(\varepsilon, -\eta)$) produces the fibre relaxation objective
  $$J_r(y, s) := \mathbb{E}_{z_1}\!\left[\Phi_{\eta}\bigl(L(z_1) + s + \Lambda_{E,R}(z_1, y),\, L(z_1) - s - \Lambda_{E,R}(z_1, y)\bigr)\right] - Q_{E, R}(y),$$
  where for $a, b \in \mathbb{C}$,
  $$\Phi_{\eta}(a, b) := \max_{\substack{\lvert h\rvert^2 + \lvert k\rvert^2 = 1 \\ \operatorname{Re}(\bar h k) = 0}}\!\Bigl(\operatorname{Re}\bigl(\bar a(h+k) + \bar b(h-k)\bigr) - \eta\lvert k\rvert^2\Bigr) = \max_{\lvert f\rvert = \lvert g\rvert = 1}\!\Bigl(\operatorname{Re}(\bar a f + \bar b g) - \frac{\eta}{4}\lvert f - g\rvert^2\Bigr),$$
  $L(z_1) = (\ell - \sqrt{2}\,b_1)z_1 + (b_1/\sqrt{2})\lvert z_1\rvert^2 z_1$, $\Lambda_{E,R}(z_1, y)$ is the linear $k$-side fibre combination, and $Q_{E,R}(y) \ge 0$ is the associated $(E, R)$-quadratic penalty (with $y_8$ indexing the $i z_1$ coordinate: $\Lambda_{E,R}(z_1, y_8 e_8) = i R_{00} y_8 z_1$ and $Q_{E,R}(y_8 e_8) = R_{00} y_8^2$).

Restricting to $y = y_8 e_8$ with $u_8 := R_{00} y_8 \in \mathbb{R}$ gives $Q_{E,R}(y_8 e_8) = u_8^2 / R_{00} \le u_8^2 / \varepsilon$, hence
$$\sup_{y \in \mathbb{R}^{12}} J_r(y, s) \ge \mathbb{E}_{z_1}\!\left[\Phi_{\eta}\bigl(L(z_1) + s + i u_8 z_1,\, L(z_1) - s - i u_8 z_1\bigr)\right] - \frac{u_8^2}{\varepsilon}$$
for **every** valid $R \succeq \operatorname{diag}(\varepsilon, -\eta)$ and **every** $E \succeq 0$. Integrating over $s = \lvert q\rvert$ with $q \sim \mathcal{CN}(0, v_q)$ and adding the `(4.1)` header $\eta + (1-\eta)t^2 - 2\ell t + b_1^2/(\varepsilon + \eta) - v_q/\varepsilon$, we evaluate explicit step functions $u_8(\lvert q\rvert)$ via piecewise-constant stereographic unit-phase fields $(\tilde h_0 e^{i\theta}, \tilde k_0 e^{i\theta})$ in `certify_midt_h2.cpp` (exact to $O(\Delta^2)$ with zero tail assumption since $\Phi_{\eta}(L+B, L-B) \ge 2\operatorname{Re}(\bar L h)\vert_{h=\operatorname{ph}(L), k=0} = 2\lvert L\rvert \ge 0$), on the exact `(5.1)` rows `B2` ($t = 11/20$, where Part (b) passes with $+0.00324$ room) and `B4` ($t = 3/5$, where Part (b) passes with $+0.00018$ room):
- **`y8_t55`** ($t = 11/20$, $v_q = 7/25$): $V_{\mathrm{lo}} = 35675161/50000000 = \mathbf{0.71350322} > 1000/1403$ (gap **$+0.00074484$**);
- **`y8_t60`** ($t = 3/5$, $v_q = 6/25$): $V_{\mathrm{lo}} = 71557741/100000000 = \mathbf{0.71557741} > 1000/1403$ (gap **$+0.00281903$**).

### 7.3 Why Retained-Defender Shared-Driver Rows Bypass the $\nu = \eta/2$ $y_8$ Wall
Obstruction E2 shows that collapsing the quintic term $+\eta(\lVert P_{3,2} h\rVert_2^2 - \lVert P_{3,2} k\rVert_2^2)$ into an isotropic $-\eta\lVert k\rVert_2^2$ identity tail (while merging $z_1$ and $z_1 Q_{1,1}(z_\perp)$ into a single $2\times 2$ charge-1 gate $R \succeq \operatorname{diag}(\varepsilon, -\eta)$) forces $R_{00} \ge \varepsilon$ on the $i z_1$ direction, creating an unphysical $y_8$ spike that violates $1000/1403$ already at $q \sim \mathcal{CN}(0, v_q)$. By contrast, the **retained-defender shared-driver rows** used on $[0.528, \sqrt{\pi}/2]$ (`G80LC` / `4.59`, `S0RG` / `4.57`) and extendable downward to bridge `[0.408, 0.528]` keep the genuine quintic operator $P_{3,2}$ and explicit orthogonal defenders ($-1$ on $P_{1,0} k$ separated from the $z_1 Q_{1,1}(z_\perp)$ cubic/quintic pair), bypassing this degree-5 `kside`-analogue $\nu = \eta/2$ wall completely.

---

## 8. Independent Verification & Replay Commands

Plain `verify.py` checks all Lean bindings, Parts (a)–(e) rational certificates, and SHA-256 receipt integrity without recomputing the $5 \times 22$ Part (b) knot caps or the two E2 values in `result_midt_h2.json`; pass `--replay-cpp` to recompile `certify_midt_h2.cpp`, audit `nm -u`, and reproduce `result_midt_h2.json` byte-for-byte. From the repository root:

```sh
# 1. Exact rational verification (AST-enforced zero float/Decimal/assert; identical under -IB and -IB -O):
python3 -IB research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py
python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py

# 2. Full zero-libm C++17 compile + nm -u audit + byte-exact receipt replay (~15s):
python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/verify.py --replay-cpp

# 3. Full 37-check adversarial & negative control suite (31 Python + 6 C++ --falsify modes):
python3 -IB -O research/higher-degree/code/degree5-midt-h2-gemini-41f5/test_controls.py
```
