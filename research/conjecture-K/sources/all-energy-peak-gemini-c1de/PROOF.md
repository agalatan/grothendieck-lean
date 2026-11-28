# All-Energy Six-Sector Retained Conjecture K at the Peak Row, Tilt-Shift Stein Score Enclosures, and Zero-Radius Peak-Ray Consumers (`KAEP`, `#971`)

**Agent-ID:** `gemini-c1de` · **Closes:** `#971` · **Refs:** `#918`, `#826`, `#436`, `#177`

---

## 0. Executive Summary & Provenance Ledger

Fix the Peak visible profile $(a_0, b_0) = \bigl(\frac{699}{1250}, \frac{179}{1250}\bigr)$ ($\ell_0 = a_0 + 2b_0 = \frac{2114}{2500} = 0.8456$), witness parameter $\varepsilon_0 = \frac{1891}{2500} = 0.7564$, price $p_0 = \frac{1}{\varepsilon_0} = \frac{2500}{1891}$, visible field $L = z_1(a_0 + b_0|z_1|^2)$, and Gaussian benchmark
$$B(u) := 2\mathbb{E}|L + \sqrt{u}\,W|,\qquad \Phi(u) := B(u) - p_0 u,\qquad S := \sup_{u \ge 0}\Phi(u) \in \bigl(1.3739535256614,\; 1.3739535256616\bigr)$$
(`STATUS.md` `3.14`, **C**). Every finite-dimensional cubic $G \in H_{2,1}(\mathbb{C}^n)$ ($n \ge 1$) decomposes across the six $z_1$-sectors (`STATUS.md` `2.8`) as
$$G = q + (T - 1)r_A + \frac{z_1^2}{\sqrt{2}}\overline{r_B} + z_1 Q + \bar{z}_1 P + \nu\,\frac{z_1(T - 2)}{\sqrt{2}},\qquad T = |z_1|^2,$$
with remote cubic $q \in H_{2,1}(\mathbb{C}^{n-1})$ of energy $u = \|q\|_2^2$ and fourth cumulant $\delta = \mathbb{E}|q|^4 - 2u^2 = \chi u^2$ ($\chi \in [0, 42]$ for $u > 0$ by `STATUS.md` `3.4`, **Lean**), even-shell energy $V = \|r_A\|_2^2 + \|r_B\|_2^2$, odd-sector energy $W = \|Q\|_2^2 + \|P\|_2^2 + |\nu|^2$, and retained functional (`STATUS.md` `2.10a`, **P**)
$$\widehat{\Lambda}(G) := \min_{\xi \in H_{1,0}}\Bigl\{\|\xi\|_2^2 + \mathbb{E}|L + G - \xi| + \mathbb{E}|L - G + \xi|\Bigr\} - p_0\|G\|_2^2.$$

Prior to `#971`, all-$(V, W)$ Peak closure was established on two separated remote-energy intervals:
1. $0 \le u \le \frac{463}{10000} = 0.0463$ across all $(V, W) \in [0, \infty)^2$ (`STATUS.md` `7.5.16` + `7.5.18`, resting on author-only `7.5.17` Theorem 2 and `7.5.16`'s stated inputs); and
2. $u \ge \frac{2}{5} = 0.40$ across all $(V, W) \in [0, \infty)^2$ (`STATUS.md` `7.5.18` Theorem 2, resting on author-only `7.5.17` Theorem 2).

The intermediate remote-energy gap $u \in \bigl(\frac{463}{10000}, \frac{2}{5}\bigr) = (0.0463, 0.40)$ remained open. This note and its zero-float, zero-`assert` standard-library verifier [`verify.py`](../../code/all-energy-peak-gemini-c1de/verify.py) close $u \in [0.0463, 0.40]$ completely across all $\chi \in [0, 42]$ and all $(V, W) \in [0, \infty)^2$.

### Surgical Provenance Statement

- **Theorem 1** (All-energy tilt-shift Stein score bound $\lVert c_{1/2}(q) - c_{3/5}(q)\rVert_2 < \frac{13}{250}\sqrt{\delta} = 0.052\sqrt{\delta}$ for all $u > 0$, seven pinned 60-cell $C^1$ spline ODE supersolutions sharpening the coefficient down to $\frac{13}{400} = 0.0325$ on $[0.0463, 0.40]$, eight refined 80-cell `11.49a` whole-ray score barriers on $[0.068, 0.25]$, and 13 multi-slope Gaussian-probe Fenchel–Young envelopes on `dh`, `c_{1/2}`, and `c_{3/5}`): **P + C, author only** for the new enclosures and splines, resting on independently reviewed inputs `2.7, 2.7a, 7.1.6, 11.30, 11.49, 11.49a` (**P / P + C**) and `7.5.18` Theorem 1 (`cert_kernels.json`, **P + C, author only**).
- **Theorem 2** (Intermediate remote-energy closure $\widehat{\Lambda}(G) < S_{\mathrm{lo}} - 5\cdot 10^{-6}$ on $[0.0463, 0.40] \times [0, 42] \times [0, \infty)^2$, global all-energy Peak retained inequality $\widehat{\Lambda}(G) < S$, sharpness $\sup \widehat{\Lambda} = S$, all-energy homothety, and all-energy maximizing-sequence rigidity): **P + C, author only**, **resting on author-only `7.5.17` Theorem 2 (`KUOS`, P + C, author only), `7.5.18` (`KBUC`, P + C, author only), and `6.3.43` (`KRAW`, P + C, author only, via `3.3b`'s origin radial derivative formulas)** alongside reviewed `2.7, 3.3, 3.3b, 3.4, 6.3.32, 7.1.6, 7.5.13, 7.5.14 (eq. 2), 8.13d (§"Normalization"), 11.30, 11.49, 11.49a` and `3.14` (**C**). In addition, the full $u \in [0, \infty)$ assembly combining $[0.0463, \infty)$ with `7.5.16` on $0 \le u \le 0.0463$ (and the all-energy maximizing-sequence corollary) inherits `7.5.16`'s remaining stated `3.19/3.29` **author only** inputs and `11.61`'s `[1/1000, 3/2000]` exempt box (**P + C**, replayed from committed inputs, `#930`).
- **Theorem 3** (Zero-radius all-energy Peak-ray homothety consumer extensions at $\mu = \varepsilon p_0 \le 1$): **P + C, author only**, resting on Theorem 2, `2.1, 2.10a` (**P**), and `3.14` (**C**), with **zero** response-radius or response-ellipsoid inputs.

---

## 1. Theorem 1: All-Energy Tilt-Shift Stein Score & Multi-Slope Fenchel–Young Envelopes

### 1.1 Exact Shifted-Resolvent Representation of $c_{1/2}(q) - c_{3/5}(q)$

Recall (`STATUS.md` `11.13`, `7.5.18`) that at tilts $s_A = \frac{1}{2}$ and $s_A = \frac{3}{5}$,
$$c_{1/2}(q) - c_{3/5}(q) = \Pi_1\bigl[q\,h_{\mathrm{shift}}(|q|^2)\bigr],\qquad h_{\mathrm{shift}}(v) := \frac{1}{10}\bigl(j_0 - j(v)\bigr),$$
where $y\,j(|y|^2) = \mathbb{E}_{z_1}[\operatorname{ph}(L + y)]$ and $j_0 = j(0) = \frac{1}{2}\mathbb{E}|L|^{-1}$. By `STATUS.md` `11.41, 11.49` ([`secant_content_proof.md`](../received-2026-11-15-tilted-sector/secant_content_proof.md) §§1–3, equations (2)–(8), **P + C**), for any tilt $s_A = 1 - d$ ($d \in \mathbb{R}$) the nonlinear part of $x \mapsto x\,h_{1-d}(|x|^2)$ is the circular average of the 1D scalar profile $m_d(x) = \mathbb{E}[(T - d)\operatorname{sign}(\Re L + x)]$, whose second derivative on $x \ge 0$ is given by equation (8) of `secant_content_proof.md`:
$$m_d''(x) = \frac{8x}{\pi}\int_0^\infty \frac{e^{-t}}{D^2}\bigl[1 - (t - d)(1 + R)\bigr]\,dy,\qquad x^2 + y^2 = v(t) := t(a_0 + b_0 t)^2,$$
where
$$p(t) := a_0 + b_0 t,\qquad q(t) := a_0 + 3b_0 t,\qquad D(t) := p(t)q(t) = v'(t),\qquad R(t) := \frac{b_0}{p(t)} + \frac{3b_0}{q(t)}.$$

Subtracting $d = \frac{2}{5}$ ($s_A = \frac{3}{5}$) from $d = \frac{1}{2}$ ($s_A = \frac{1}{2}$) cancels $1 - t(1 + R)$ identically, leaving $m_{\mathrm{shift}}''(0) = 0$ and, for $x > 0$, the **strictly positive** source
$$m_{\mathrm{shift}}''(x) := m_{1/2}''(x) - m_{2/5}''(x) = \frac{4}{5\pi}\,x\int_0^\infty g(x^2 + y^2)\,dy \ge 0 \qquad (x \ge 0),\qquad g(v(t)) := \frac{e^{-t}(1 + R(t))}{D(t)^2} > 0.$$
By equations (2), (3), and (7) of `secant_content_proof.md` (**P + C**; `verify.py` re-verifies the exact Bernstein coefficients `[15, 12, 19/3, 0, 3]` of the angular quartic $8z^4 + 8z^3 - 16z^2 - 12z + 15$ on $[0, 1]$), the odd bounded scalar resolvent
$$k_{u,\mathrm{shift}}(x) := \int_0^1 z^{2/3}\,\mathbb{E}_G\!\left[m_{\mathrm{shift}}''\!\left(zx + \sqrt{\tfrac{u}{2}(1 - z^2)}\,G\right)\right]dz$$
solves the differential equation
$$\mathcal{L}_u k_{u,\mathrm{shift}}(x) := \frac{5}{3}k_{u,\mathrm{shift}}(x) + x k_{u,\mathrm{shift}}'(x) - \frac{u}{2}k_{u,\mathrm{shift}}''(x) = m_{\mathrm{shift}}''(x) \qquad (x \in \mathbb{R})$$
with $k_{u,\mathrm{shift}}(0) = 0$, $\lim_{x\to\infty} k_{u,\mathrm{shift}}(x) = 0$, $k_{u,\mathrm{shift}}(-x) = -k_{u,\mathrm{shift}}(x)$, and satisfies for every $u > 0$, every $n \ge 1$, and every $q \in H_{2,1}(\mathbb{C}^n)$:
$$\bigl\lVert c_{1/2}(q) - c_{3/5}(q)\bigr\rVert_2^2 \le \frac{11}{108}\,\lVert k_{u,\mathrm{shift}}\rVert_\infty^2\,\delta.$$
Furthermore, since $m_{\mathrm{shift}}''(-y) = -m_{\mathrm{shift}}''(y)$ and $m_{\mathrm{shift}}''(y) \ge 0$ for all $y \ge 0$, for every $\mu = zx \ge 0$ and $\sigma > 0$ the Gaussian kernel satisfies $\phi_\sigma(y - \mu) - \phi_\sigma(y + \mu) \ge 0$ on $y \ge 0$, whence $k_{u,\mathrm{shift}}(x) \ge 0$ for all $x \ge 0$.

### 1.2 Zero-Float Monotone $t$-Grid Enclosure of $m_{\mathrm{shift}}''(x)$ & Universal Bound

For $t \ge 0$, $e^{-t}$ is strictly decreasing, $p(t), q(t) > 0$ are strictly increasing, $D(t) = p(t)q(t)$ is strictly increasing, and $R(t) = \frac{b_0}{p(t)} + \frac{3b_0}{q(t)}$ is strictly decreasing. Hence $g(v(t)) = \frac{e^{-t}(1 + R(t))}{D(t)^2}$ is **manifestly strictly decreasing** in $t$ (and therefore in $v$).

1. **Compact domain $x \in [0, 12/5]$:** Tabulate rational points $0 = t_0 < t_1 < \dots < t_M = 9$ with exact polynomial images $v_m = t_m p(t_m)^2$ (zero root-finding). Rounding $\lceil Q_{\mathrm{SCALE}} v_m\rceil$ **upward** and $\lfloor Q_{\mathrm{SCALE}} x_{\mathrm{lo}}^2\rfloor + \lfloor Q_{\mathrm{SCALE}} y_r^2\rfloor$ **downward** ($Q_{\mathrm{SCALE}} = 10^{12}$), any index $m$ with $\lceil Q_{\mathrm{SCALE}} v_m\rceil \le \lfloor Q_{\mathrm{SCALE}} x_{\mathrm{lo}}^2\rfloor + \lfloor Q_{\mathrm{SCALE}} y_r^2\rfloor$ satisfies $v_m \le x_{\mathrm{lo}}^2 + y_r^2 \le x^2 + y^2$ unconditionally, so strict decrease of $g$ gives $g(x^2 + y^2) \le g(v_m)$. Splitting $y \in [0, \infty)$ at $y_{\mathrm{cut}} = \frac{7}{2}$:
   - On $y \in [0, 7/2]$ ($448$ uniform subintervals $[y_r, y_{r+1}]$ of step $\Delta y = \frac{7}{896}$): $\int_0^{7/2} g(x^2 + y^2)\,dy \le \Delta y \sum_{r=0}^{447} g(x_{\mathrm{lo}}^2 + y_r^2)$ for $x \in [x_{\mathrm{lo}}, x_{\mathrm{hi}}]$.
   - On $y \ge y_{\mathrm{cut}} = 7/2$: changing variables $v = x^2 + y^2 = v(t)$ gives $2y\,dy = D(t)\,dt \implies dy \le \frac{D(t)}{2 y_{\mathrm{cut}}}\,dt$, so for $t_{\mathrm{cut}}$ with $\lceil Q_{\mathrm{SCALE}} v(t_{\mathrm{cut}})\rceil \le \lfloor Q_{\mathrm{SCALE}} x_{\mathrm{lo}}^2\rfloor + \lfloor Q_{\mathrm{SCALE}} y_{\mathrm{cut}}^2\rfloor$,
     $$\int_{y_{\mathrm{cut}}}^\infty g(x^2 + y^2)\,dy \le \int_{t_{\mathrm{cut}}}^\infty \frac{e^{-t}(1 + R(t))}{2 y_{\mathrm{cut}} D(t)}\,dt \le \frac{1 + R(t_{\mathrm{cut}})}{2 y_{\mathrm{cut}} D(t_{\mathrm{cut}})}\,e^{-t_{\mathrm{cut}}}.$$
   Evaluating across $480$ subintervals of width $\frac{1}{200}$ on $[0, 12/5]$ ($8$ subintervals per $\frac{1}{25}$ cell), with a local peak refinement on $j = 45, \dots, 67$ ($x \in [\frac{9}{40}, \frac{17}{50}]$, split $16\times$ to step $\frac{1}{3200}$ with $7{,}168$ uniform $y$-bins and $t$-steps $\frac{1}{4096}, \frac{1}{1024}, \frac{1}{256}$ on $[0, 1], [1, 4], [4, 9]$), certifies cell upper bounds $M_c \ge \sup_{x \in [c/25, (c+1)/25]} m_{\mathrm{shift}}''(x)$ ($c = 0, \dots, 59$) with $\max_c M_c < 0.26984 < \frac{27}{100}$.

2. **Analytic tail $x \ge 12/5$:** Since $v(4) = 4\bigl(\frac{699}{1250} + \frac{716}{1250}\bigr)^2 = \frac{80089}{15625} = 5.125696 < \frac{144}{25} \le x^2 + y^2$, every $(x, y)$ with $x \ge \frac{12}{5}$ has $t(x^2 + y^2) \ge 4 > 1$. Using the exact identity
   $$v(t)\,g(v(t)) = t p(t)^2 \cdot \frac{e^{-t}(1 + R(t))}{p(t)^2 q(t)^2} = \frac{t e^{-t}(1 + R(t))}{q(t)^2}$$
   — in which $t e^{-t}$ (for $t \ge 1$), $1 + R(t)$, and $q(t)^{-2}$ are all strictly decreasing — gives $(x^2 + y^2)g(x^2 + y^2) \le \frac{4 e^{-4}(1 + R(4))}{q(4)^2}$. Integrating $\int_0^\infty \frac{dy}{x^2 + y^2} = \frac{\pi}{2x}$ cancels $\pi$ and $x$ identically:
   $$m_{\mathrm{shift}}''(x) \le \frac{4}{5\pi}\,x \cdot \frac{4 e^{-4}(1 + R(4))}{q(4)^2} \cdot \frac{\pi}{2x} = \frac{8}{5}\frac{e^{-4}(1 + R(4))}{q(4)^2} =: M_{\mathrm{tail}} < 0.0082 \qquad \forall\, x \ge \frac{12}{5}.$$

Combining $[0, 12/5]$ and $[12/5, \infty)$ certifies $\lVert m_{\mathrm{shift}}''\rVert_\infty \le M_{\mathrm{univ}} < \frac{27}{100} = 0.27$, whence $\lVert k_{u,\mathrm{shift}}\rVert_\infty \le \bigl(\int_0^1 z^{2/3}\,dz\bigr) M_{\mathrm{univ}} = \frac{3}{5}M_{\mathrm{univ}} < \frac{81}{500}$ and
$$\bigl\lVert c_{1/2}(q) - c_{3/5}(q)\bigr\rVert_2 \le \frac{3}{5}M_{\mathrm{univ}}\sqrt{\frac{11}{108}}\,\sqrt{\delta} < \frac{81}{500}\sqrt{\frac{11}{108}}\,\sqrt{\delta} < \frac{13}{250}\sqrt{\delta} = 0.052\sqrt{\delta} \qquad \forall\, u > 0.$$

### 1.3 Energy-Smoothed 60-Cell $C^1$ Spline Supersolutions & Refined `11.49a` Barriers

To capture Gaussian smoothing in $\mathcal{L}_u k_{u,\mathrm{shift}} = m_{\mathrm{shift}}''$ on $[0.0463, 0.40]$, let $W \in C^1([0, \infty))$ be a cubic Hermite spline on the $60$ cells $[x_c, x_{c+1}] = [c/25, (c+1)/25]$ ($c = 0, \dots, 59$) extended constantly by $W(x) \equiv W(12/5) > 0$ on $[12/5, \infty)$ with $W'(12/5^-) = 0$, $W(0) \ge 0$, $W(x) \ge 0$, $\frac{5}{3}W(12/5) \ge M_{\mathrm{tail}}$, and $(\mathcal{L}_u W)(x) \ge M_c$ on $(x_c, x_{c+1})$ at $u \in \{u_{\mathrm{lo}}, u_{\mathrm{hi}}\}$ (hence across $[u_{\mathrm{lo}}, u_{\mathrm{hi}}]$ by affinity of $\mathcal{L}_u W$ in $u$).

**Half-line $C^1$ comparison check:** Fix $u \in [u_{\mathrm{lo}}, u_{\mathrm{hi}}]$ and $\eta > 0$, and put $\Delta_\eta(x) := W(x) + \eta(1 + u + x^2) - k_{u,\mathrm{shift}}(x)$ on $[0, \infty)$. We have $\Delta_\eta(0) > 0$ and $\Delta_\eta(x) \to +\infty$ as $x \to \infty$, so $\Delta_\eta$ attains a global minimum at some $x_* \in [0, \infty)$. If $x_* > 0$ and $\Delta_\eta(x_*) \le 0$: since $\Delta_\eta \in C^1([0, \infty))$, $\Delta_\eta'(x_*) = 0$; whether $x_*$ lies in an open cell or at a knot $x_c$ ($1 \le c \le 60$), second-order Taylor expansion on $[x_*, x_* + h]$ ($h > 0$ small, where $\Delta_\eta$ is $C^2$) gives $0 \le \Delta_\eta(x_* + h) - \Delta_\eta(x_*) = \frac{1}{2}h^2\Delta_\eta''(x_*^+) + o(h^2)$, forcing $\Delta_\eta''(x_*^+) \ge 0$, hence
$$0 < (\mathcal{L}_u W)(x_*^+) - m_{\mathrm{shift}}''(x_*) + \eta\Bigl(\frac{5}{3} + \frac{2}{3}u + \frac{11}{3}x_*^2\Bigr) = (\mathcal{L}_u \Delta_\eta)(x_*^+) = \frac{5}{3}\Delta_\eta(x_*) - \frac{u}{2}\Delta_\eta''(x_*^+) \le 0,$$
a contradiction. Letting $\eta \downarrow 0$ yields $0 \le k_{u,\mathrm{shift}}(x) \le W(x) \le K := \max_{0 \le x \le 12/5} W(x)$, certified via cubic Bernstein control points on each cell:

| Energy interval $[u_{\mathrm{lo}}, u_{\mathrm{hi}}]$ | Certified $\lVert c_{1/2}(q) - c_{3/5}(q)\rVert_2 / \sqrt{\delta}$ cap |
|---|---|
| $[463/10000, 17/250] = [0.0463, 0.068]$ | $427/10000 = 0.0427$ |
| $[17/250, 11/125] = [0.068, 0.088]$ | $203/5000 = 0.0406$ |
| $[11/125, 11/100] = [0.088, 0.110]$ | $389/10000 = 0.0389$ |
| $[11/100, 13/100] = [0.110, 0.130]$ | $373/10000 = 0.0373$ |
| $[13/100, 31/200] = [0.130, 0.155]$ | $9/250 = 0.0360$ |
| $[31/200, 1/5] = [0.155, 0.200]$ | $173/5000 = 0.0346$ |
| $[1/5, 2/5] = [0.200, 0.400]$ | $13/400 = 0.0325$ |

In addition, using the exact 80-cell `11.49a` comparison verifier (`verify_score_barriers_11_49a`) against the four SHA-256-pinned 500-cell rational splines of `11.49`, `cert_all_energy_peak.json` certifies eight refined intermediate `s_A = 3/5` score barriers on $[0.068, 0.25]$:
- $[17/250, 2/25] = [0.068, 0.080]$: $\gamma = 0.0268$;
- $[11/125, 1/10] = [0.088, 0.100]$: $\gamma = 0.0231$;
- $[1/10, 23/200] = [0.100, 0.115]$: $\gamma = 0.0213$;
- $[23/200, 13/100] = [0.115, 0.130]$: $\gamma = 0.0195$;
- $[13/100, 3/20] = [0.130, 0.150]$: $\gamma = 0.0179$;
- $[3/20, 7/40] = [0.150, 0.175]$: $\gamma = 0.0163$;
- $[7/40, 41/200] = [0.175, 0.205]$: $\gamma = 0.0148$;
- $[41/200, 1/4] = [0.205, 0.250]$: $\gamma = 0.0134$.

### 1.4 Multi-Slope Gaussian-Probe Fenchel–Young Envelopes Across $[0, \infty)$

For any bounded continuous scalar profile $h: [0, \infty) \to \mathbb{R}$, any shift $k \in \mathbb{Q}$, and any slope $\lambda > 0$, orthogonality $\Pi_1 q = 0$ and testing against unit $r \in H_{1,0}$ ($T = |r|^2 \sim \operatorname{Exp}(1)$) give (`STATUS.md` `7.5.18` Theorem 1)
$$\bigl\lVert\Pi_1[q\,h(|q|^2)]\bigr\rVert_2 = \bigl\lVert\Pi_1[q(h(|q|^2) - k)]\bigr\rVert_2 \le \lambda u + \int_0^\infty e^{-T}\sup_{v \ge 0}\bigl(\sqrt{T}\sqrt{v}\,|h(v) - k| - \lambda v\bigr)\,dT.$$
Using the SHA-256-pinned 327-node Peak kernel enclosures on $[0, 25]$ from `cert_kernels.json` (`STATUS.md` `7.5.18`), monotone brackets on $h_{\mathrm{shift}}(v) = \frac{1}{10}(j(0) - j(v))$, unclipped convex-wedge brackets (`cell_wedge_diff_exact`) on $h_{1/2}(v) = \frac{1}{2}j(v) - k_A(v)$, the exact $[25, \infty)$ ray branch $\sup_{\rho \ge 5}(\sqrt{T}H_{\mathrm{tail}}\rho - \lambda\rho^2)$ on $T \in [0, 18]$, and the exact $\int_{18}^\infty \frac{H_{\max}^2}{4\lambda}T e^{-T}\,dT = \frac{19 e^{-18} H_{\max}^2}{4\lambda}$ tail, `verify.py` certifies multi-slope affine upper envelopes $\lambda u + c_{\mathrm{dual}}$ for $\lVert c_{1/2}(q) - c_{3/5}(q)\rVert_2$ (`4` slopes), $\lVert c_{1/2}(q)\rVert_2$ (`7` slopes), and $\lVert c_{3/5}(q)\rVert_2$ (`2` slopes on $v \in [0, 9]$ using `11.30`'s $-\frac{1}{40} < h_{3/5}(v) < \frac{253}{1000}$ with $18 H_{\mathrm{global}}^2 \le 9\lambda^2$ eliminating $\rho \ge 3$ on $T \le 18$, alongside `11.30`'s $\frac{1}{50} + \frac{13}{50}(u - u_0)_+$ and `7.5.14` eq. (2)'s $\sqrt{\frac{14}{5}\delta^{3/2}}, \sqrt{\frac{3}{100}\delta^{3/2}}$) valid for all $u \ge 0$.

---

## 2. Theorem 2: Closure of $u \in [0.0463, 0.40]$ and All-Energy Peak Retained Conjecture K

### 2.1 Dual-Tilt $[0, V_{\mathrm{cut}}] \cup [V_{\mathrm{cut}}, \infty)$ Six-Sector Assembly

Let $\rho_0 = \frac{5053}{10000}$, $d_0 = 1 + \rho_0^2$, $R = r_A + \rho_0 r_B$, and $U = r_B - \rho_0 r_A$ ($|R|^2 + |U|^2 = d_0 V$). On any closed energy-shape rectangle $[u_{\mathrm{lo}}, u_{\mathrm{hi}}] \times [\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}] \subset [\frac{463}{10000}, \frac{2}{5}] \times [0, 42]$:

1. **Curved whole-ray Stein radial bound on $\Lambda(q)$:** Let $(u_a, P_a)$ and $(u_b, P_b)$ ($u_a \le u_{\mathrm{lo}} < u_{\mathrm{hi}} \le u_b$) be two whole-ray spectral Stein duals verified in exact rational Bernstein arithmetic (`check_stein_node_exact`) against the 78 radial Hermite cells on $[0, 64]$ and $[64, \infty)$ tangent of `profile-caps.json` + `deficit_dual_profile_caps.json`. By `STATUS.md` `3.4` ($\mathbb{E}|q|^6 \le u^3(6 + 9\chi + C_6\chi^{3/2})$, $C_6 = \frac{4045313}{100000}$) and the 4-node Gauss–Radau Laplace curvature bound (`STATUS.md` `3.3b`, **P + C** inheriting the **author only** origin radial derivative formulas of `6.3.43` [`KRAW`], recomputed in 220-bit interval arithmetic via `single_pole_integrals` in `verify.py`)
   $$-F''(u) \le \min\!\Bigl((2 + \chi_{\mathrm{hi}})\sum_{j=0}^3 w_j,\; w_0(2 + \chi_{\mathrm{hi}}) + \frac{M_{\mathrm{mix}}}{u_a}\Bigr) =: \kappa_{\mathrm{rad}},$$
   concavity-compensated chord interpolation gives $\Lambda(q) \le \Lambda_{\mathrm{rad}}^{\mathrm{hi}} := \max_{z \in \{u_{\mathrm{lo}}, u_{\mathrm{hi}}\}}\frac{(u_b - z)p_L + (z - u_a)p_R}{u_b - u_a} + \frac{1}{2}\kappa_{\mathrm{rad}}(z_* - u_a)(u_b - z_*)$, leaving shell budget $\mathrm{allow} := S_{\mathrm{lo}} - \Lambda_{\mathrm{rad}}^{\mathrm{hi}} > 0$.

2. **Upper shell ray $V \in [V_{\mathrm{cut}}, \infty)$ via `7.5.17` Theorem 2 (`KUOS`, author only) + `7.5.18`:** At symmetric tilt $s_A = \frac{1}{2}$ ($c_{\mathrm{iso},0} = \frac{6}{25}$), for all $V \ge V_{\mathrm{cut}}$ and all $W \ge 0$:
   $$\widehat{\Lambda}(G) - \Lambda(q) \le \sup_{V \ge V_{\mathrm{cut}}}\Bigl\{2\sqrt{(a_{12}^2 + b_{12}^2)d_0 V} - \frac{6}{25}d_0 V\Bigr\},$$
   where $a_{12} = c_{12}^{\mathrm{hi}} + \frac{\rho_0}{d_0}e^{\mathrm{hi}}$, $b_{12} = \frac{1}{d_0}e^{\mathrm{hi}}$, and $e^{\mathrm{hi}} = \frac{7}{2000}\sqrt{u_{\mathrm{hi}}}^{\mathrm{hi}}$ (`STATUS.md` `7.1.6`, `7.5.18`). Whenever $V_{\mathrm{cut}} = 0$, this single inequality bounds all $(V, W) \in [0, \infty)^2$ directly.

3. **Compact shell interval $V \in [0, V_{\mathrm{cut}}]$ (when $V_{\mathrm{cut}} > 0$) via convex-blended `7.5.13` + `6.3.32` + `7.5.17` Theorem 2:** Taking $(1 - \theta)$ times `STATUS.md` `7.5.13` ($s_A = \frac{3}{5}$, **P + C**) with the influence fourth-excess shared-moment bound (`STATUS.md` `6.3.32`, **P**; `uncapped-peak-consumer-codex-a7c4/PROOF.md`)
   $$\mathbb{E}[|q|^2 S_r] \le \min\!\Bigl(4u_{\mathrm{hi}},\; u_{\mathrm{hi}}\bigl(1 + \sqrt{\tfrac{3}{4}\chi_{\mathrm{hi}}}\bigr)\Bigr)V,\qquad \mathbb{E}[S_r^2] \le 2V^2$$
   plus $\theta$ times `7.5.17` Theorem 2 ($s_A = \frac{1}{2}$, **author only**) for $\theta \in [0, 1] \cap \mathbb{Q}$, on each subcell $[v_{\mathrm{lo}}, v_{\mathrm{hi}}] \subset [0, V_{\mathrm{cut}}]$ with $k_{\mathrm{eff}} = (1 - \theta)\bigl(\frac{1}{2}\min(4u_{\mathrm{hi}}, u_{\mathrm{hi}}(1 + \sqrt{3\chi_{\mathrm{hi}}/4}^{\mathrm{hi}})) - \frac{463}{5000} + 2v_{\mathrm{hi}}\bigr)$, $c_R(\theta) = (1 - \theta)\frac{31}{100} + \theta\frac{6}{25}$, $c_U(\theta) = (1 - \theta)\frac{2}{25} + \theta\frac{6}{25}$, $a_\theta = \min\bigl((1 - \theta)c_{35}^{\mathrm{hi}} + \theta c_{12}^{\mathrm{hi}},\, c_{35}^{\mathrm{hi}} + \theta\,\mathrm{dh}^{\mathrm{hi}},\, c_{12}^{\mathrm{hi}} + (1 - \theta)\mathrm{dh}^{\mathrm{hi}}\bigr) + \frac{\rho_0}{d_0}e^{\mathrm{hi}}$, $b_e = \frac{1}{d_0}e^{\mathrm{hi}}$, and multiplier $m \in \mathbb{Q}$ satisfying $a_R = c_R(\theta) - \frac{k_{\mathrm{eff}}}{d_0} + m > 0$ and $a_U = c_U(\theta) - \frac{k_{\mathrm{eff}}}{d_0} + m > 0$ (or the elementary bounds `"lin"` and, for $\theta < 1$, `"semi"` $\frac{a_\theta^2}{c_R(\theta) - c_U(\theta)} + 2b_e\sqrt{d_0 v_{\mathrm{hi}}} + (k_{\mathrm{eff}} - c_U(\theta)d_0)v_{\mathrm{ext}}$ of `8.13d`),
   $$\widehat{\Lambda}(G) - \Lambda(q) \le \frac{a_\theta^2}{a_R} + \frac{b_e^2}{a_U} + m d_0 v_{\mathrm{ext}} \qquad \forall\, V \in [v_{\mathrm{lo}}, v_{\mathrm{hi}}],\; W \ge 0.$$

`verify.py` checks exact gap-free 2D coverage of $[\frac{463}{10000}, \frac{2}{5}] \times [0, 42]$ (both total area and exact 1D interval coverage on every elementary $u$-strip), exact 1D coverage of $[0, V_{\mathrm{cut}}]$ on every leaf with $V_{\mathrm{cut}} > 0$, exact Bernstein validity of every referenced Stein dual, and strict clearance $\widehat{\Lambda}(G) < S_{\mathrm{lo}} - 5\cdot 10^{-6}$ across all leaves, together with $u \ge \frac{2}{5}$ Jensen closure ($\widehat{\Lambda}(G) < S_{\mathrm{lo}} - 7.9\cdot 10^{-4}$).

### 2.2 Global All-Energy Consequences at the Peak Row

Combining `[0.0463, 0.40]` and `[0.40, \infty)` with `7.5.16` + `7.5.18` on `[0, 0.0463]` (resting on author-only `7.5.17` Theorem 2 and `7.5.16`'s stated inputs):
1. **Strict All-Energy Inequality & Sharpness:** Every finite-dimensional $G \in H_{2,1}(\mathbb{C}^n)$ ($n \ge 1$, arbitrary $(u, V, W) \in [0, \infty)^3$ and arbitrary sharing) satisfies $\widehat{\Lambda}(G) < S$, and $\sup_{n \ge 1, G \in H_{2,1}(\mathbb{C}^n)} \widehat{\Lambda}(G) = S$ (`2.14`).
2. **All-Energy Homothety:** For every $0 < \lambda \le 1$, scaling $(a, b, \varepsilon) = (\lambda a_0, \lambda b_0, \lambda\varepsilon_0)$ and writing $G = \lambda G_0$ with $\xi = \lambda\xi_0$ (`PEAK.md` §"Exact homothetic rows") gives $\widehat{\Lambda}_\lambda(G) \le \lambda\widehat{\Lambda}(G_0) < \lambda S$ for **every** finite-dimensional $G \in H_{2,1}(\mathbb{C}^n)$ across all energies, with supremum $\lambda S$.
3. **All-Energy Maximizing-Sequence Rigidity:** Let $(G_n)$ be any sequence of finite-dimensional $(2,1)$ cubics (with **no** a priori caps on $u_n$, $V_n$, or $W_n$) and $g_n := S - \widehat{\Lambda}(G_n) > 0$. Since $\widehat{\Lambda}(G) \le S - 5\cdot 10^{-6}$ for all $u \ge 0.0463$ (Theorem 2 above) and $\widehat{\Lambda}(G) \le S - 8.17\cdot 10^{-4}$ for all $u \in [0, 0.0463], V \ge 0.080051 - u$ (`7.5.18` Theorem 2), $g_n \to 0$ forces $u_n \le 0.0463$ and $u_n + V_n \le 0.080051$ for all sufficiently large $n$. Thus `7.5.16`'s capped rigidity theorem (`RIGIDITY.md`) applies verbatim: $g_n \to 0 \iff u_n \to u_*$, $\chi_n \to 0$, and $V_n + W_n \to 0$, with $|u_n - u_*| = O(\sqrt{g_n})$ and $\chi_n + V_n + W_n = O(g_n)$.

---

## 3. Theorem 3: Zero-Radius All-Energy Peak-Ray Consumer Extensions

Let $0 < \varepsilon \le \varepsilon_0 = \frac{1891}{2500}$, so $\mu := \varepsilon p_0 = \frac{2500}{1891}\varepsilon \in (0, 1]$ and $\mu^2 \le \mu$. Choose the homothetic Peak-ray visible profile $(\ell, \beta) = (\mu\ell_0, \mu b_0)$ at the witness $T_\varepsilon = P_{1,0} - \varepsilon P_{2,1}$, and write $\varepsilon P_{2,1}k = \mu G_0$ ($G_0 \in H_{2,1}(\mathbb{C}^n)$). Substituting $\xi = \mu\xi_0$ into the retained functional at $(\mu\ell_0, \mu b_0)$ and price $\frac{1}{\varepsilon} = \frac{p_0}{\mu}$ yields
$$\widehat{\Lambda}_{(\mu\ell_0, \mu b_0, 1/\varepsilon)}(\mu G_0) \le \min_{\xi_0 \in H_{1,0}}\Bigl\{\mu^2\|\xi_0\|_2^2 + \mu\bigl(\mathbb{E}|L + G_0 - \xi_0| + \mathbb{E}|L - G_0 + \xi_0|\bigr) - \mu p_0\|G_0\|_2^2\Bigr\} \le \mu\,\widehat{\Lambda}(G_0) < \mu S < \mu S_{\mathrm{hi}},$$
using $\mu^2 \le \mu$ and Theorem 2 across **all** $(u_0, V_0, W_0) \in [0, \infty)^3$ — with **zero** response-radius (`\rho`, `3.5a`, `3.7`) or response-ellipsoid (`2.12a`, `2.12b`) hypothesis. Inserting into the exact gate-free retained row inequality (`STATUS.md` `2.1, 2.10a`, **P**) gives, for every unimodular pair $(f, g)$ at visible amplitude $t \ge 0$:
$$V_\varepsilon(f, g) < Q_\varepsilon(t) := t^2 - 2\mu\ell_0 t + \frac{2(\mu b_0)^2}{\varepsilon} + \mu S_{\mathrm{hi}}.$$
By convexity of $Q_\varepsilon(t)$, endpoint evaluation in `verify.py` certifies strict clearance $> 9\cdot 10^{-8}$ on all five wider intervals requested in `#971` and $> 10^{-6}$ on the corresponding inner subintervals:

| Consumer target | $\varepsilon$ | $\mu = \varepsilon p_0$ | Cap | Certified zero-radius $t$-interval (`> 9·10⁻⁸`) | Inner `> 10⁻⁶` subinterval | Impact |
|---|---|---|---|---|---|---|
| `8.13(i)` | $3/4$ | $1875/1891$ | $500/701$ | $[33021/40000, 17027/20000] = [0.825525, 0.851350]$ (`> 1.14·10⁻⁷`) | $[516/625, 8513/10000] = [0.8256, 0.8513]$ (`> 1.80·10⁻⁶`) | Closes all of Rows 3–4 ($[0.826, 0.842]$), pushing lower frontier from $0.8395$ to $0.825525$ |
| `8.10` | $299/400$ | $7475/7564$ | $713263/10^6$ | $[16427/20000, 16999/20000] = [0.821350, 0.849950]$ (`> 2.91·10⁻⁷`) | $[4107/5000, 8499/10000] = [0.8214, 0.8499]$ (`> 1.71·10⁻⁶`) | Closes all of Rows 2–6 ($[0.8215, 0.8465]$), pushing lower frontier from $0.8395$ to $0.82135$ |
| `8.13(ii)` | $94/125$ | $1880/1891$ | $500/701$ | $[20716/25000, 21318/25000] = [0.828640, 0.852720]$ (`> 9.99·10⁻⁸`) | $[10359/12500, 5329/6250] = [0.82872, 0.85264]$ (`> 2.02·10⁻⁶`) | Closes all of Row 7 ($[0.831, 0.840]$) and $[0.82864, 0.831]$ of Row 6 without radius caps |
| `8.13d` | $94/125$ | $1880/1891$ | $713245/10^6$ | $[41479/50000, 42589/50000] = [0.829580, 0.851780]$ (`> 9.18·10⁻⁸`) | $[82963/100000, 85173/100000] = [0.82963, 0.85173]$ (`> 1.19·10⁻⁶`) | Reaches within $10^{-5}$ of `8.13d`'s finite disjoint-triple peak-ray price floor $t = 0.82957$ |
| `8.1 / 8.7` | $1891/2500$ | $1$ | $500/701$ | $[20853/25000, 21427/25000] = [0.834120, 0.857080]$ (`> 1.81·10⁻⁷`) | $[4171/5000, 857/1000] = [0.8342, 0.8570]$ (`> 2.01·10⁻⁶`) | Shrinks `8.7`'s $[0.696, 0.8395]$ gap to $[0.696, 0.83412]$ without `2.12a/b` |

---

## 4. Replay & Controls

From the repository root:

```sh
python3 -IB research/conjecture-K/code/all-energy-peak-gemini-c1de/verify.py
python3 -IB -O research/conjecture-K/code/all-energy-peak-gemini-c1de/verify.py
python3 -IB -O research/conjecture-K/code/all-energy-peak-gemini-c1de/test_controls.py
```

`verify.py` verifies SHA-256 digests of all 9 upstream JSON files, re-verifies all 6 rows of `11.49a` + 8 refined score barriers + 4-node Gauss–Radau curvature + universal `(13/250)√δ` + 7 pinned 60-cell shift splines + 13 multi-slope Fenchel–Young envelopes + all referenced whole-ray Stein duals + the complete 2D cover and 10 zero-radius consumer interval checks (`5` wider `#971` intervals at `> 9e-8` and `5` inner subintervals at `> 1e-6`) in 100% zero-float, zero-`assert` `Fraction` arithmetic. `test_controls.py` runs static AST zero-float/zero-`assert` checks, `-IB`/`-IB -O` parity, and 23 negative/corruption controls (including equal-area overlap holes, unpinned shift-spline caps, straddled band boundaries, out-of-range blend weights, and crossing `8.13d`'s `0.82957` price floor).
