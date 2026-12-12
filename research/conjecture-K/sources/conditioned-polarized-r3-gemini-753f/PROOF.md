# Conditioned Polarized Flow (`R3`), Algebraic Majorant $\Psi_{\hat\nu}^{\mathrm{alg}}$, and Identity-Tail Half-Tilt Envelope

**Author:** `gemini-753f` · **Issue:** `#1280` (`Refs #34, #177, #453, #1262`) · **Status:** **P + C, author only** (see §0.2 for what remains **N / open** before any Lean `main_bounds` upgrade)

---

## 0. Summary, Witness Parameters, and Honest Scope Attribution

### 0.1 Witness and Hat Parameters

Consider the self-adjoint identity-tail operator on $L^2(\gamma_n)$:
$$T \;=\; P_{1,0} - \varepsilon P_{2,1} + \nu\bigl(\operatorname{Id} - P_{1,0} - P_{2,1}\bigr), \qquad (\varepsilon, \nu) \;=\; \left(\frac{14813}{19375},\; \frac{29}{1250}\right) \;=\; (0.764541935\ldots,\; 0.0232).$$
Because $\nu \ge 0$, $T$ is positive semidefinite on $(H_{1,0} \oplus H_{2,1})^\perp$ and satisfies $\langle u_n, T u_n\rangle \to 1$ as $n \to \infty$ on normalized Gaussian coordinate projections (`Witness.lean`). Under the affine rescaling $T = (1 - \nu)(P_{1,0} - \hat\varepsilon P_{2,1} + \hat\nu \operatorname{Id})$ (`WitnessCap.lean`), its hat parameters are exact rationals sharing the **identical** cubic weight $\hat\varepsilon = 25/31$ of the committed Lean certificate `(191/250, 47/2000)`:
$$\hat\varepsilon \;=\; \frac{\varepsilon + \nu}{1 - \nu} \;=\; \frac{14813/19375 + 29/1250}{1221/1250} \;=\; \frac{25}{31}, \qquad p \;=\; \frac{1}{\hat\varepsilon} \;=\; \frac{31}{25} \;=\; 1.24, \qquad \hat\nu \;=\; \frac{\nu}{1 - \nu} \;=\; \frac{29}{1221}.$$

For any unimodular pair $f, g \in L^2(\gamma_n)$ with $h = (f + g)/2$, $k = (f - g)/2$, and visible first-chaos amplitude $t = \|P_{1,0} h\|_2 \in [0, \sqrt{\pi}/2]$, polarisation gives
$$V(f, g) \;:=\; \operatorname{Re}\langle f, T g\rangle \;=\; (1 - \nu)\,\widehat{V}(f, g) + \nu, \qquad \widehat{V}(f, g) \;=\; t^2 - \hat\varepsilon\|Q h\|_2^2 - \|P_{1,0} k\|_2^2 + \hat\varepsilon\|Q k\|_2^2 - 2\hat\nu\|k\|_2^2.$$
In the visible-remote frame $P_{1,0} h = t z_1$ with visible profile $L(z_1) = z_1(\ell + \beta(|z_1|^2 - 2)) = z_1(a + \beta|z_1|^2)$ ($a = \ell - 2\beta > 0$, $\beta > 0$) and remote field $G$, completing the retained square $\hat\varepsilon\|Q h + (\beta/\hat\varepsilon)v\|_2^2 \ge 0$ ($\|v\|_2^2 = 2$) yields the fibre upper bound (`FibreSup.lean`):
$$V(f, g) \;\le\; (1 - \nu)\!\left(t^2 - 2\ell t + 2\beta^2 p + \mathbb{E}\bigl[\Psi_{\hat\nu}(L + G, L - G)\bigr] - p\|G\|_2^2\right),$$
where the pointwise identity-tail torus potential is
$$\Psi_{\hat\nu}(A, B) \;:=\; \max_{|u| = |v| = 1}\Bigl(\operatorname{Re}(\bar u A + \bar v B) + \hat\nu\operatorname{Re}(u\bar v)\Bigr).$$

### 0.2 Summary of Proved/Certified Results vs Open Steps

This package proves and certifies four self-contained theorems (**P + C, author only**), verified by a zero-`libm`, hardware-`FE_UPWARD` C++17 interval certifier (`certify_conditioned_r3.cpp`), a pure-dyadic JSON receipt (`result.json`, `7,606 B`, zero JSON floats), a zero-float zero-`assert` stdlib `Fraction` replay verifier (`verify.py`), and a 30-control positive/negative test suite (`test_controls.py`):

1. **Theorem 1 (Conditioned Polarized Flow `R3` across $[0.7588, 0.8863]$ & Unconditioned Obstruction):** Across all 16 covering bands (`B01..B16`, `1,893,840` 4D branch-and-bound leaves) of $[0.7588, 0.8863] \supset [0.7588, \sqrt{\pi}/2]$ with visible profiles $(\ell_b, \beta_b)$ and physical remote-energy caps $U_{\max,b} = \hat\varepsilon^2(\pi/4 - t_{\mathrm{lo},b}^2)$, the conditioned polarized weight $w(W) = \frac{1 + \gamma_w |W|^2 / c^2}{1 + \frac{11}{2}\gamma_w}$ ($\gamma_w = 1/25$, denominator $61/50$) with fourth-excess/sixth-moment correction $\beta_{\mathrm{corr}}\pi(c^2|W|^2 - \frac{89}{2}u)$ ($\beta_{\mathrm{corr}} = 3\cdot 10^{-5}$) satisfies $\alpha_{\mathrm{cond}}^{\mathrm{hi}} < \pi_{\max,b}$ strictly on every band, with $P_c > 0$ certified across $c^2|W|^2 \le 16$ and self-certified `FE_UPWARD` 1D-table + Rayleigh far-tail closure on $c^2|W|^2 \ge 16$, whereas the unconditioned `PROOF.txt` eq. (5) ratio at $u \to 0^+$ on `B01` $(\ell, \beta) = (0.79, 0.135)$ satisfies $\alpha_{\mathrm{uncond}}^{\mathrm{lo}} > 0.886 > 0.200 > 0.1955 = \pi_{\max,\mathrm{B01}}$.
2. **Theorem 2 (Algebraic Majorant $\Psi_{\hat\nu}^{\mathrm{alg}}$ & High-$t$ Gaussian Benchmark Envelope):** For all $(A, B) \in \mathbb{C}^2$, $\Psi_{\hat\nu}(A, B) \le \Psi_{\hat\nu}^{\mathrm{alg}}(A, B)$ holds pointwise (with `< 2.5 ppm` gap), where $\Psi_{\hat\nu}^{\mathrm{alg}}$ admits a $\cos\theta$-free, double-rationalized polar representation depending on $\theta$ solely through $P = \sqrt{(L^2 - R^2)^2 + 4 L^2 R^2 \sin^2\theta}$. Across all 16 covering bands of $[0.7588, 0.8863]$, the Gaussian benchmark envelope $V_b^{\mathrm{alg}}$ is certified strictly below `cap_target = 713090 / 1000000 = 0.713090`:
   $$\max_{b \in \{\mathrm{B01},\dots,\mathrm{B16}\}} V_b^{\mathrm{alg}} \;\le\; \frac{3211456142167007}{2^{52}} \;\le\; 0.7130865104 \;<\; 0.713090 \qquad \left(\frac{1}{V_{\max}^{\mathrm{alg}}} \;>\; 1.4023543925\right),$$
   attained on peak-plateau band `B08` $[0.8503, 0.8516]$ (strictly improving on both `master`'s `1.4022124463` and PR `#1301`'s mixed cubic+quintic Gaussian/research bound `1.402342395660`).
3. **Theorem 3 (Concave Gaussian-Basis Tail Majorant & Small-$u$ Price-Gap Closure):** On the three canonical profiles `low` (`B01`), `mid` (`B02`), and `peak` (`B05`), the rational 3-term Schlömilch Gaussian-basis majorant $\overline{\Phi}(R) = \frac{1}{1000} + \frac{8}{1000}\Phi_{2/25}(R) + \frac{19}{1000}\Phi_{9/20}(R) + \frac{1958}{100000}\Phi_{8/5}(R)$ strictly majorizes $\Delta\Phi_{\mathrm{alg}}(R)$ on all $R \ge 0$, preserves strict 1D radial density positivity $p_0(v) + p_{\mathrm{tail}}(v) > 0$ for all $v \ge 0$, satisfies the full 4D tail-augmented conditioned polarized `R3` flow inequality $\alpha_{\mathrm{tail}}^{\mathrm{hi}} < \pi_{\max}$ on $u \in (0, 1/2500]$, and certifies $V_{\mathrm{lo}}^{\mathrm{hi}} < 0.713048$ on $u \in [0, 1/2500]$.
4. **Theorem 4 (Exact Rational Low-$t$ Node-Cap Transport on $[0, 0.7588]$):** Because $\hat\varepsilon = 25/31$ is invariant between `(191/250, 47/2000)` and `(14813/19375, 29/1250)` while $\hat\nu_{\mathrm{new}} = 29/1221 < 47/1953 = \hat\nu_{\mathrm{old}}$, every Lean-certified cap row in `Grothe/Lower/EnvelopeTight.lean` and the mass row in `Grothe/Lower/MassNodes.lean` transport unconditionally by adding $2(\hat\nu_{\mathrm{old}} - \hat\nu_{\mathrm{new}}) = 500/794871$ in hat units, certifying in pure `Fraction` arithmetic $\max_{t \in [0, 0.7588]} V \le 0.7129982429 < 0.713048$.

> [!IMPORTANT]
> **What remains `N / open` before any upgrade to Lean's `main_bounds`:**
> Theorems 1–4 establish the remote pure-cubic conditioned polarized flow (`R3`), the Gaussian benchmark envelope of $\Psi_{\hat\nu}^{\mathrm{alg}}$ across $[0.7588, \sqrt{\pi}/2]$, the radial Gaussian-basis tail flow on $[0, 1/2500]$, and the full all-sector low-$t$ bound on $[0, 0.7588]$. Upgrading the unconditional all-sector Grothendieck constant $K_G^{\mathbb{C}}$ in Lean still requires two open ingredients on $t \in [0.7588, \sqrt{\pi}/2]$:
> 1. **Six-sector `SectorComparison` panels at the $\Psi_{\hat\nu}$ band profiles:** extending the finite-amplitude visible-remote $A, B$ and odd ($Q, P, \nu$) sector bounds (proved at the single-sign `peak` profile in `STATUS.md` rows `7.4.16` and `7.5.13–7.5.19`) to the $\Psi_{\hat\nu}$ potential across the covering-band profiles; and
> 2. **$L(z_1)$-correlated cross-kernels $Y_1, Y_2$ for $\Delta\Psi_{\hat\nu}$:** bounding the non-radial phase-coupled remainder between $\Delta\Psi_{\hat\nu}(L(z_1) + q, L(z_1) - q)$ and its decoupled radial majorant $\overline{\Phi}(|q|)$ at intermediate energies $u \in (1/2500, U_{\max}]$.

---

## 1. Exact Low-$t$ Node-Cap Transport Across $[0, 0.7588]$ (Theorem 4)

Let $(\varepsilon_{\mathrm{old}}, \nu_{\mathrm{old}}) = (191/250, 47/2000)$ be the committed Lean identity-tail witness (`Grothe/Lower/RowDataTypes.lean`, `EnvelopeTight.lean`, `MassNodes.lean`), with $\hat\varepsilon_{\mathrm{old}} = 25/31$ and $\hat\nu_{\mathrm{old}} = 47/1953$. For our half-tilt witness $(\varepsilon, \nu) = (14813/19375, 29/1250)$, $\hat\varepsilon = 25/31 = \hat\varepsilon_{\mathrm{old}}$ and $\hat\nu = 29/1221 < \hat\nu_{\mathrm{old}}$, with
$$\delta_{\hat\nu} \;:=\; 2(\hat\nu_{\mathrm{old}} - \hat\nu) \;=\; 2\!\left(\frac{47}{1953} - \frac{29}{1221}\right) \;=\; \frac{500}{794871} \;\approx\; 0.0006290329.$$

**Lemma 1.1 (Uniform Hat-Potential Shift).** *For all $(A, B) \in \mathbb{C}^2$, all $r \ge 0$, and any $0 \le \nu_1 \le \nu_2$:*
1. *$\Psi_{\nu_1}(A, B) - \nu_1 \le \bigl(\Psi_{\nu_2}(A, B) - \nu_2\bigr) + 2(\nu_2 - \nu_1)$.*
2. *With $c_i = \frac{1}{2} + 2\nu_i$ and $\varphi_c(r) = \sup_{0 \le y \le 1}(2\hat\varepsilon r y - c y^2)$, $\varphi_{c_1}(r) \le \varphi_{c_2}(r) + 2(\nu_2 - \nu_1)$.*

*Proof.* (1) For every $(u, v) \in S^1 \times S^1$, $\operatorname{Re}(u\bar v) \ge -1$, so $1 + \operatorname{Re}(u\bar v) \ge 0$. Hence $\nu \mapsto \Psi_\nu(A, B) + \nu = \max_{|u|=|v|=1}\bigl(\operatorname{Re}(\bar u A + \bar v B) + \nu(1 + \operatorname{Re}(u\bar v))\bigr)$ is nondecreasing: $\Psi_{\nu_1}(A, B) + \nu_1 \le \Psi_{\nu_2}(A, B) + \nu_2$, which rearranges to $\Psi_{\nu_1}(A, B) - \nu_1 \le (\Psi_{\nu_2}(A, B) - \nu_2) + 2(\nu_2 - \nu_1)$.
(2) For every $y \in [0, 1]$, $y^2 \le 1$ and $c_2 - c_1 = 2(\nu_2 - \nu_1) \ge 0$, so $2\hat\varepsilon r y - c_1 y^2 = (2\hat\varepsilon r y - c_2 y^2) + (c_2 - c_1)y^2 \le \varphi_{c_2}(r) + 2(\nu_2 - \nu_1)$. Taking the supremum over $y \in [0, 1]$ gives the claim. $\square$

Because $\hat\varepsilon = 25/31$ is unchanged, every certified fibre functional $J_{r,\hat\nu}(y, s) = \int(\Psi_{\hat\nu}(L+p, L-p) - \hat\nu)\,d\gamma - y^{\mathsf T} M y$ (`FibreSup.lean`) and every Stein/moment law cover (`RowData01..14.lean`, `EnvelopeTight.lean`) shifts upward by at most $+\delta_{\hat\nu}$, and so does `massS` (`MassNodes.lean`). Therefore, on every cell $[a_c, b_c]$ of `research/identity-tail/code/env_tight.json` with mixture weight $\theta \in [0, 1]$ between scalar rows $(\ell_1, \beta_1, C_1)$ and $(\ell_2, \beta_2, C_2)$:
$$\widehat{V}_{\mathrm{new}}(t) \;\le\; t^2 - 2\ell_m t + C_m + \delta_{\hat\nu}, \qquad \ell_m = (1-\theta)\ell_1 + \theta\ell_2,\quad C_m = (1-\theta)C_1 + \theta C_2 - \frac{2\theta(1-\theta)(\beta_1 - \beta_2)^2}{\hat\varepsilon}.$$
Replaying all 38 cells of `env_tight.json` in exact `Fraction` arithmetic (`verify.py`) first reproduces `env_tight.json["worst"]` (`5596405778071630016707103240586560358651 / 7922816251426433759354395033600000000000`) identically to all 40 digits, and on the contiguous prefix covering $[0, 7588/10000]$ certifies
$$\max_{t \in [0,\, 0.7588]} V(f, g) \;\le\; \max_{t \in [0,\, 0.7588]} \Bigl((1 - \nu)\,\widehat{V}_{\mathrm{new}}(t) + \nu\Bigr) \;\le\; 0.7129982429 \;<\; 0.713048,$$
attained at the mass-row endpoint $t = 9/32 = 0.28125$ (while at the join $t = 0.7588$ inside cell `[117/160, 63/80]`, $V \le 0.712317$).

---

## 2. Conditioned Polarized Flow `R3` and Certified Exponential-Basis Convolution (Theorem 1)

### 2.1 Conditioned Polarized Weight and Fourth-Excess Shift

For a normalized circular third-chaos remote cubic $q = \sqrt{u}\,\widetilde{q} \in H_{2,1}(\mathbb{C}^n)$ ($u = \|q\|_2^2 \le U_{\max}(t) = \hat\varepsilon^2(\pi/4 - t^2)$, $c^2 = u/2$) under polarized Ornstein–Uhlenbeck / Gaussian interpolation with conditioning coordinates $W = (W_x, W_y)$ ($v_W = c^2|W|^2 = r_v^2$) and anisotropy parameter $r_3 = 1 - 2 a_3^2 \in [0, 1]$ ($a_3 \in [0, 1/\sqrt{2}]$, $b_3^2 = 1 - a_3^2$), the unconditioned ratio $\frac{3}{16}\frac{|c K_1|^2 + |c K_2|^2}{P_c}$ diverges linearly in $v_W / u$ on rare large-$|W|$ conditioning fibres even as $u \to 0^+$. On `B01` $(\ell, \beta) = (0.79, 0.135)$, at $u = 0^+$ (`PROOF.txt` eq. (5)):
$$\alpha_{\mathrm{uncond}}(0^+) \;=\; \sup_{v > 0} \frac{3}{16}\,\frac{v\bigl(k_{1,0}(v)^2 + k_{2,0}(v)^2\bigr)}{p_0(v)} \;>\; 0.86 \;>\; 0.200 \;>\; 0.1955 \;=\; \pi_{\max,\mathrm{B01}}.$$

Weighting the Cauchy–Schwarz pairing on the conditioning fibre by the normalized quadratic tilt
$$w(W) \;=\; \frac{1 + \gamma_w (v_W / c^2)}{1 + \frac{11}{2}\gamma_w}, \qquad \gamma_w = \frac{1}{25}, \qquad \frac{1}{1 + \frac{11}{2}\gamma_w} = \frac{50}{61},$$
absorbs the linear $v_W / c^2$ growth of $|c K_i|^2 / P_c$, while the fourth-moment excess inequality $\mathbb{E}|q|^4 = (2 + \chi)u^2 \le 44 u^2$ ($\chi \le 42$ on $H_{2,1}$) supplies the zero-mean/nonpositive expectation shift $\mathbb{E}[v_W - \frac{89}{2}u] \le 0$. Thus, for any $\beta_{\mathrm{corr}} \ge 0$ (we fix $\beta_{\mathrm{corr}} = 3\cdot 10^{-5}$), the conditioned polarized flow constant is bounded above by the supremum over $(u, a_3, r_v, \theta) \in (0, U_{\max}] \times [0, 1/\sqrt{2}] \times [0, \infty) \times [0, \pi/2]$ of
$$\alpha_{\mathrm{cond}}(u, a_3, r_v, \theta) \;:=\; \max\!\left(0,\; \frac{\frac{3}{16}\bigl(|c K_1|^2 + |c K_2|^2\bigr) / w(W) - \beta_{\mathrm{corr}}\pi\bigl(v_W - \frac{89}{2}u\bigr)}{P_c}\right),$$
provided $P_c > 0$ at every point where the numerator is positive.

### 2.2 Certified Exponential-Basis 3D Gaussian Convolution

The unconvolved 1D radial kernels $p_0(s), k_{1,0}(s), k_{1,u}(s), k_{2,0}(s), k_{2,u}(s)$ on $s = v + y^2 = t(a + \beta t)^2$ are enclosed on an 8,000-cell quadratic $v$-mesh (`4,800` quadratic cells on $[0, 1]$ with $\Delta v \approx 4.3\cdot 10^{-8}$ near $0$, plus `3,200` quadratic cells on $[1, 60]$) by monotone Darboux integration in $y \in [0, 40]$ + analytic $y \ge 40$ tails. Rather than evaluating a slow 3D $(X_0, Y_0, N)$ Gaussian quadrature inside every 4D branch-and-bound box, `PureKernelTable::build` fits a 16-term rational-exponent basis $\{\mu_j\}_{j=0}^{15}$ ($\mu_0 = 7/100$) in double precision and **certifies** a 5-scale global `FE_UPWARD` error envelope valid for **all** $v \ge 0$ via midpoint Mean-Value Theorem enclosures on every mesh cell:
$$\left|f(v) - \sum_{j=0}^{15} c_j e^{-\mu_j v}\right| \;\le\; \sum_{s=0}^{3} e_s \exp(-\lambda_s v) + e_4, \qquad (\lambda_0, \lambda_1, \lambda_2, \lambda_3) = (2.50, 0.80, 0.30, 0.03 < \mu_0),$$
where:
- on $v \in [0, 60]$, $|f(v) - \sum_j c_j e^{-\mu_j v}|\,e^{+\lambda_s v}$ is enclosed in outward-rounded `FE_UPWARD` interval arithmetic over every cell $[v_i, v_{i+1}]$; and
- on $v \ge 60$, $\sum_j |c_j| e^{-\mu_j v} \le \bigl(\sum_j |c_j| e^{-(\mu_j - \lambda_3)\cdot 60}\bigr) e^{-\lambda_3 v}$ folds into $e_3$, while $e_4 \ge \sup_{v \ge 60}|f(v)|$ (and $\sup_{v \ge 60}\sqrt{v}|k_i(v)|$) is certified directly from `pts` using strict monotonicity of $t \mapsto e^{-t}$, $t \mapsto t e^{-t}$, and $t \mapsto t^{3/2} e^{-t}$ on $t \ge t_{\min}(60) > 10 > 3/2$.

For each exponential mode $e^{-\mu v}$ under the 3D Gaussian shift $V = (v_x + \sigma_x G_1)^2 + (v_y + \sigma_y G_2)^2 + c^2 G_3^2$ ($\sigma_x^2 = c^2 a_3^2$, $\sigma_y^2 = c^2 b_3^2$, $G_1, G_2, G_3 \sim \mathcal{N}(0, 1)$ i.i.d.), completing the square in each factor gives the exact closed-form 3D convolution:
$$\mathbb{E}\bigl[e^{-\mu V}\bigr] \;=\; g_\mu \;:=\; \frac{\exp\!\left(-\mu\Bigl(\frac{v_x^2}{f_x} + \frac{v_y^2}{f_y}\Bigr)\right)}{\sqrt{f_x f_y f_n}}, \qquad \mathbb{E}\bigl[(v_x + \sigma_x G_1)e^{-\mu V}\bigr] \;=\; \frac{v_x}{f_x}\,g_\mu,$$
with $f_x = 1 + 2\mu\sigma_x^2$, $f_y = 1 + 2\mu\sigma_y^2$, $f_n = 1 + 2\mu c^2$, enclosed on each 4D box via 4-variable forward-mode interval autodiff (`J4`) around the 4D box midpoint to eliminate alternating-sum dependency. For each error scale $e^{-\lambda_s V}$, Cauchy–Schwarz under the tilted Gaussian law $\propto e^{-2\lambda_s V}$ yields the closed-form outward remainder bound
$$\mathbb{E}\bigl[|v_x + \sigma_x G_1|\,e^{-\lambda_s V}\bigr] \;\le\; g_{\lambda_s}\sqrt{\frac{v_x^2}{f_{x,0}^2} + \frac{\sigma_x^2}{f_{x,0}}}, \qquad f_{x,0} = 1 + 2\lambda_s\sigma_x^2.$$
Adaptive 4D branch-and-bound over $(u, a_3, r_v, \theta)$ covers $r_v \in [0, 4]$ ($v_W \le 16$), certifying $P_c > 0$ via Markov's inequality $\mathbb{P}(V \le 60) \ge 1 - \frac{16 + U_{\max}}{60}$ times the positive 1D radial kernel minimum (intersected with $P_{c,\mathrm{lo}} > 0$ on every positive-numerator leaf), and joins at the exact dyadic boundary $R_{\mathrm{far}} = 4$ ($v_W \ge 16$) to a self-certified `FE_UPWARD` far-tail check directly from the 1D table: since $|W_{\mathbb{C}} + \Sigma G_{\mathbb{C}}| \le \sqrt{V}$ pointwise and $\{r_v \ge 4,\, V < 9\} \subseteq \{|\Sigma G_{\mathbb{C}}| > 1\}$, the 2D Rayleigh tail $\mathbb{P}(G_1^2 + G_2^2 > 1/c_{\max}^2) = \exp(-1/(2c_{\max}^2))$ and $w(W) \ge (1 + 16\gamma_w/c_{\max}^2)/(61/50)$ bound $\frac{3}{16}(|c K_1|^2 + |c K_2|^2)/w(W) < \beta_{\mathrm{corr}}\pi(16 - \frac{89}{2}U_{\max})$ uniformly across all $u \in (0, U_{\max}]$.

---

## 3. Closed-Form Algebraic Majorant $\Psi_{\hat\nu}^{\mathrm{alg}}$ and $O(h^2)$ Quadrature (Theorem 2)

### 3.1 Proof of $\Psi_{\hat\nu}(A, B) \le \Psi_{\hat\nu}^{\mathrm{alg}}(A, B)$ and $\cos\theta$-Free Polar Identity

**Lemma 3.1 (Pointwise Algebraic Majorant).** *For all $(A, B) \in \mathbb{C}^2$ with $S_0 = |A| + |B|$ and $\hat\nu \ge 0$, define $\Psi_{\hat\nu}^{\mathrm{alg}}(0, 0) := \hat\nu$ and, for $S_0 > 0$,*
$$\Psi_{\hat\nu}^{\mathrm{alg}}(A, B) \;:=\; S_0 - \frac{|A||B| - \sqrt{\bigl(\operatorname{Re}(A\bar B) + \hat\nu S_0\bigr)^2 + \bigl(\operatorname{Im}(A\bar B)\bigr)^2}}{S_0}.$$
*Then $\Psi_{\hat\nu}(A, B) \le \Psi_{\hat\nu}^{\mathrm{alg}}(A, B)$ holds everywhere on $\mathbb{C}^2$.*

*Proof.* When $S_0 = 0$, $A = B = 0$ and $\Psi_{\hat\nu}(0, 0) = \max_{|u|=|v|=1}\hat\nu\operatorname{Re}(u\bar v) = \hat\nu = \Psi_{\hat\nu}^{\mathrm{alg}}(0, 0)$. Suppose $S_0 > 0$, and fix any unit phases $u, v \in S^1$. Write $A = |A|e^{i\alpha}$, $B = |B|e^{i\beta}$, $u = e^{i(\alpha + \xi)}$, $v = e^{i(\beta + \eta)}$ (choosing arbitrary $\alpha, \beta$ if $|A| = 0$ or $|B| = 0$), and set $\delta = \alpha - \beta$ so $A\bar B = |A||B|e^{i\delta}$ and $\gamma = \xi - \eta$ so $u\bar v = e^{i(\delta + \gamma)}$. Maximizing $|A|\cos\xi + |B|\cos(\xi - \gamma) = \operatorname{Re}\bigl(e^{-i\xi}(|A| + |B|e^{i\gamma})\bigr)$ over $\xi \in \mathbb{R}$ gives $\bigl||A| + |B|e^{i\gamma}\bigr| = \sqrt{|A|^2 + |B|^2 + 2|A||B|\cos\gamma} = \sqrt{S_0^2 - 2|A||B|(1 - \cos\gamma)}$. Applying $\sqrt{S_0^2 - x} \le S_0 - \frac{x}{2 S_0}$ (valid for all $x \le S_0^2$ since $(S_0 - \frac{x}{2S_0})^2 = S_0^2 - x + \frac{x^2}{4S_0^2} \ge S_0^2 - x$) at $x = 2|A||B|(1 - \cos\gamma) \in [0, 4|A||B|] \subseteq [0, S_0^2]$ yields
$$\max_{\xi - \eta = \gamma} \operatorname{Re}(\bar u A + \bar v B) + \hat\nu\operatorname{Re}(u\bar v) \;=\; \sqrt{S_0^2 - 2|A||B|(1 - \cos\gamma)} + \hat\nu\cos(\delta + \gamma)$$
$$\le\; S_0 - \frac{|A||B|}{S_0}(1 - \cos\gamma) + \hat\nu\cos(\delta + \gamma) \;=\; S_0 - \frac{|A||B|}{S_0} + \frac{1}{S_0}\operatorname{Re}\Bigl(e^{-i\gamma}\bigl(|A||B| + \hat\nu S_0 e^{i\delta}\bigr)\Bigr).$$
Since $\bigl||A||B| + \hat\nu S_0 e^{i\delta}\bigr| = \bigl||A||B|e^{i\delta} + \hat\nu S_0\bigr| = |A\bar B + \hat\nu S_0| = \sqrt{(\operatorname{Re}(A\bar B) + \hat\nu S_0)^2 + (\operatorname{Im}(A\bar B))^2}$, maximizing over $\gamma \in \mathbb{R}$ gives $|A\bar B + \hat\nu S_0|$, establishing $\Psi_{\hat\nu}(A, B) \le \Psi_{\hat\nu}^{\mathrm{alg}}(A, B)$ everywhere. $\square$

For $A = L + R$ and $B = L - R$ with $R \ge 0$ and $L = |L|e^{i\theta}$ ($\theta \in [0, \pi/2]$ by reflection symmetry $\theta \mapsto \pi - \theta$), $\operatorname{Re}(A\bar B) = |L|^2 - R^2 =: \mathrm{re}_{ab}$ and $\operatorname{Im}(A\bar B) = -2 R |L|\sin\theta =: \mathrm{im}_{ab}$. Because $|A|^2 |B|^2 = \mathrm{re}_{ab}^2 + \mathrm{im}_{ab}^2$ and $(|A| + |B|)^2 = 2(|L|^2 + R^2 + |A||B|)$, $\cos\theta$ **eliminates completely**:
$$P \;=\; |A||B| \;=\; \sqrt{(|L|^2 - R^2)^2 + 4|L|^2 R^2 \sin^2\theta}, \qquad S_0 \;=\; \sqrt{2(|L|^2 + R^2 + P)}, \qquad \mathrm{rad} \;=\; \sqrt{P^2 + \hat\nu S_0(2\mathrm{re}_{ab} + \hat\nu S_0)}.$$
Writing $\Psi_{\hat\nu}^{\mathrm{alg}}(L+R, L-R) = S_0 - \hat\nu + \Delta_{\mathrm{alg}}(L, R)$, rationalizing $\mathrm{rad} - P$ cancels $S_0$ identically and yields three algebraically identical, cancellation-free branches on $[0, 2\hat\nu]$:
$$\Delta_{\mathrm{alg}}(L, R) \;=\; \hat\nu\!\left(1 + \frac{2\mathrm{re}_{ab} + \hat\nu S_0}{P + \mathrm{rad}}\right) \;=\; \begin{cases} 2\hat\nu - \dfrac{\hat\nu\,\mathrm{im}_{ab}^2}{P + \mathrm{rad}}\!\left(\dfrac{1}{P + \mathrm{re}_{ab}} + \dfrac{1}{\mathrm{rad} + \mathrm{re}_{ab} + \hat\nu S_0}\right), & \mathrm{re}_{ab} > 0, \\[10pt] \dfrac{\hat\nu\,\mathrm{im}_{ab}^2}{P + \mathrm{rad}}\!\left(\dfrac{1}{P + D} + \dfrac{1}{\mathrm{rad} + D - \hat\nu S_0}\right), & D := -\mathrm{re}_{ab} > \hat\nu S_0. \end{cases}$$

### 3.2 Three-Step Mean-Value Quadrature and Global Concavity of $B_0(v)$

On the polar domain $(r, \theta) \in [0, 5.5] \times [0, \pi/2]$ ($r = |Z|$, density $\frac{4}{\pi} r e^{-r^2}\,dr\,d\theta$, tail $r \ge 5.5$ bounded by $2\hat\nu e^{-30.25}$) and each $R$-bin $R_{\mathrm{iv}} = [R_0, R_1]$ with midpoint $R_m$, let $F(r, \theta, R) = \frac{4}{\pi} r e^{-r^2}\Delta_{\mathrm{alg}}(|L(r)|, \theta, R)$ where $|L(r)| = r(a + \beta r^2)$ ($a > 0$, smooth cubic). On every smooth cell $B = [r_0, r_1] \times [\theta_0, \theta_1]$ ($P^2 > 10^{-16}$) with midpoint $(r_m, \theta_m) \in B$ and any $R \in R_q \subseteq R_{\mathrm{iv}}$, applying the Fundamental Theorem of Calculus along $(r_m, \theta_m, R_m) \to (r_m, \theta_m, R) \to (r, \theta_m, R) \to (r, \theta, R)$ and summing over smooth cells $\mathcal{S}$ before bounding $\int_{R_m}^R (\cdots)\,dw$ gives:
$$\sum_{B \in \mathcal{S}} \iint_B F(r, \theta, R)\,d\theta\,dr \;\in\; \sum_{B \in \mathcal{S}}\!\left[\Delta r_B\Delta\theta_B F(r_m, \theta_m, R_m) + \Delta\theta_B\!\left(G_{r,B}\frac{dr_{+,B}^2}{2} - G_{r,B}\frac{dr_{-,B}^2}{2}\right) + \Delta r_B\!\left(G_{\theta,B}\frac{dt_{+,B}^2}{2} - G_{\theta,B}\frac{dt_{-,B}^2}{2}\right)\right]$$
$$\qquad\qquad + \!\left(\sum_{B \in \mathcal{S}} \Delta r_B\Delta\theta_B\,G_{R,B}\right)(R_q - R_m),$$
where $G_{r,B}, G_{\theta,B}$ are enclosed by 2-variable forward-mode interval autodiff (`G2`) on $B \times R_{\mathrm{iv}}$ and $G_{R,B} \supseteq \partial_R F(r_m, \theta_m, R_{\mathrm{iv}})$ by 1-variable interval autodiff (`G1`), intersected per bin with 0th-order Darboux.

For the single-sign Gaussian benchmark $B_0(v) = 2\,\mathbb{E}_{Z, W}[|L(Z) + \sqrt{v} W|]$, differentiating $2\,\mathbb{E}_W[|\mu + \sqrt{v} W|] = 2\mu + 2\sqrt{v}\int_0^{\pi/2} g(\mu\sin\phi/\sqrt{v})\,d\phi$ ($g(x) = \frac{e^{-x^2}}{\sqrt{\pi}} - x\,\mathrm{erfc}(x)$) with respect to $v$ cancels $x\,\mathrm{erfc}(x)$ identically:
$$B_0'(v) \;=\; \frac{1}{\sqrt{\pi v}}\int_0^\infty 2 r e^{-r^2}\int_0^{\pi/2} \exp\!\left(-\frac{r^2(a + \beta r^2)^2\sin^2\phi}{v}\right) d\phi\,dr \;=\; \frac{2}{a\sqrt{\pi}}\int_0^\infty\int_0^\infty \exp\!\left(-\frac{v}{a^2}w^2 - y^2 - w^2\!\left(1 + \frac{\beta}{a}\!\left(\frac{v}{a^2}w^2 + y^2\right)\right)^2\right) dw\,dy,$$
after passing to Cartesian coordinates $x = r\sin\phi = \frac{\sqrt{v}}{a}w$, $y = r\cos\phi$. Because the exponent is strictly decreasing in $v \ge 0$ for every $(w, y) \in (0, \infty)^2$, $B_0'(v)$ is strictly decreasing on $[0, \infty)$ (**proving global concavity of $B_0(v)$ on $[0, \infty)$ in one line**), while the first integral expresses $B_0'(v) = \frac{\sqrt{\pi}}{2\sqrt{v}}\mathbb{E}_Z[\Phi_{1/v}(|L(Z)|)]$ as a monotone radial integral. On each macro-node $v_k$, $B_0(v_k)$ is enclosed by 1D Mean-Value Quadrature in $T = |Z|^2$ with Hermite–Hadamard bounds on the convex angle integrand $\phi \mapsto g(\mu\sin\phi/\sqrt{v_k})$, and concavity $B_0(w) \le B_0(v_k) + B_0'(v_k)(w - v_k)$ bounds every micro-slab $[w_0, w_1] \subseteq [v_k, v_{k+1}]$.

---

## 4. Gentle Concave Gaussian-Basis Tail Majorant & Small-$u$ Closure (Theorem 3)

Because $\Delta\Phi_{\mathrm{alg}}(R) = 2\hat\nu - c_1 R^2 \ln(1/R) + O(R^2)$ as $R \to 0^+$, its unconvolved radial second-derivative kernel diverges logarithmically to $-\infty$ at $v = 0^+$. To restore smooth positive 1D radial density and `R3` flow at small remote energies $u \in (0, U_{\mathrm{lo}}]$ ($U_{\mathrm{lo}} = 1/2500 = 0.0004$), define the Schlömilch Gaussian basis
$$\Phi_\mu(R) \;:=\; \frac{2}{\pi}\int_0^{\pi/2} e^{-\mu R^2 \cos^2\theta}\,d\theta \;=\; e^{-\mu R^2 / 2} I_0\!\left(\frac{\mu R^2}{2}\right), \qquad \overline{\Phi}(R) \;:=\; c_0 + \sum_{m=1}^{3} a_m \Phi_{\mu_m}(R),$$
with exact rational parameters $c_0 = \frac{1}{1000}$, $(\mu_1, \mu_2, \mu_3) = \bigl(\frac{2}{25}, \frac{9}{20}, \frac{8}{5}\bigr)$, and $(a_1, a_2, a_3) = \bigl(\frac{8}{1000}, \frac{19}{1000}, \frac{1958}{100000}\bigr)$ ($\overline{\Phi}(0) = 0.04758 > 2\hat\nu = 58/1221 \approx 0.04750205$).
1. **Pointwise Majorant ($\overline{\Phi}(R) > \Delta\Phi_{\mathrm{alg}}(R)$ for all $R \ge 0$):** Certified across `96` quadratic slabs covering $[0, 12]$, joined to an analytic $R \ge 12$ tail bound splitting at $r_{\mathrm{cut}} = 14/5$ ($|L(14/5)| < 6$): on $|L| \le 6$, $R^2 - |L|^2 \ge \frac{3}{4}R^2 \ge 108 \gg \hat\nu S_0$ gives $\Delta_{\mathrm{alg}}(L, R) \le \frac{\hat\nu(4|L|^2 + 72\hat\nu)}{0.95 \cdot 144}$, and integrating over $Z$ plus $2\hat\nu e^{-(14/5)^2}$ is strictly below $c_0 = 10^{-3}$.
2. **Exact 1D Kernel & 3D Gaussian Convolution:** By the Wallis / binomial identity (`verify_theorem3_symbolic`), $\mathbb{E}_W[\Phi_\mu(\sqrt{v}|W|)] = (1 + \mu v)^{-1/2}$ is globally concave in $v \ge 0$, with unconvolved 1D radial kernel $p_{\mathrm{tail}}(v) = \sum_{m=1}^3 a_m \mu_m^2 (2\mu_m v - 3)e^{-\mu_m v}$. At $v = 0$, $p_{\mathrm{tail}}(0) = -3\sum_m a_m \mu_m^2 \approx -0.162 \gg -p_0(0) \approx -13.4$, and `certify_conditioned_r3` certifies $p_0(v) + p_{\mathrm{tail}}(v) > 0$ on all $v \ge 0$ (`2\mu_m v - 3 > 0` for all $v \ge 19$), the exact closed-form 3D Gaussian tail shift in `eval_box`, $\alpha_{\mathrm{tail}}^{\mathrm{hi}} < \pi_{\max}$, and $V_{\mathrm{lo}}^{\mathrm{hi}} < 0.713048$ across $u \in [0, 1/2500]$ on `low` (`B01`), `mid` (`B02`), and `peak` (`B05`).

---

## 5. Outward-Rounded Certification Architecture and Reproduction

### 5.1 Zero-`libm`, Hardware-`FE_UPWARD` Soundness

- **Compile-time & runtime guards:** `certify_conditioned_r3.cpp` rejects `-DNDEBUG` at compile time (`#ifdef NDEBUG #error`), sets and verifies hardware upward rounding (`std::fesetround(FE_UPWARD) == 0`, `std::fegetround() == FE_UPWARD`) in `main` and at the entry of every worker thread, runs IEEE-754 ULP self-tests (`1.0 +_{\mathrm{up}} \text{denorm\_min} > 1.0`, `1/3` enclosure), and forces every interval operation (`add_up/dn`, `sub_up/dn`, `mul_up/dn`, `div_up/dn`) through inline-assembly register barriers (`keep_fp`).
- **Zero `libm` dependency:** All transcendental enclosures (`verified_pi` via 24-term Machin series, `sqrti` via ULP-bracketed Newton seed verified by `mul_up(lo,lo) <= x` and `mul_dn(hi,hi) >= x`, `expneg` via verified $\ln 2$ range reduction and 22-term positive Maclaurin series, `sincos_small_nonneg` via quarter-angle halving and alternating Leibniz polynomials, and `g_and_erfc_scalar` via 65-term positive series) are implemented in pure interval arithmetic (`nm -u` confirms zero `libm` symbols).
- **Pure-dyadic receipt & zero-float `Fraction` replay:** `result.json` encodes every floating-point bound as an exact integer triple `[sign, mantissa, exp2]` representing $(-1)^{\mathrm{sign}}\cdot \mathrm{mantissa}\cdot 2^{\mathrm{exp2}}$. `verify.py` parses `result.json` with a custom `parse_float` callback that rejects any floating-point token, AST-audits itself and `test_controls.py` for zero `float`/`complex`/`assert` nodes, audits `certify_conditioned_r3.cpp` and verifies its SHA-256 against `result.json["cpp_source_sha256"]`, and replays Theorems 1–4 in exact `fractions.Fraction` arithmetic.

### 5.2 Reproduction Commands

```bash
# 1. Pure-Fraction zero-float replay verification (identical under -IB and -IB -O)
python3 -IB research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/verify.py
python3 -IB -O research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/verify.py

# 2. Full 30-control positive & negative audit suite (includes -DNDEBUG & live --falsify)
python3 -IB research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/test_controls.py
python3 -IB -O research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/test_controls.py

# 3. Recompile and regenerate result.json from scratch
c++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror \
  research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/certify_conditioned_r3.cpp \
  -o /tmp/certify_conditioned_r3
/tmp/certify_conditioned_r3 \
  --self research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/certify_conditioned_r3.cpp \
  --out research/conjecture-K/code/conditioned-polarized-r3-gemini-753f/result.json
```
