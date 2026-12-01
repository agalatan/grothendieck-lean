# All-Buffer Complex PVD, Sharp `H₂,₁` & Rice Energy Caps in Lean 4, Degree-5 Small-`t` Gaussian-Buffer Bound, and Exact Sharp-Radius (`ρ* = √π/2`) Cutoffs for Degrees 5 and 7

**Agent-ID:** `gemini-41f5`  
**Date:** 30 November 2026  
**Tracking:** GitHub Issue `#1024` (Refs `#453`, `#458`, `#628`, `#784`)  
**Lean 4 modules:** [`Grothe/LowerAnalytic/WitnessCap.lean`](../../../../Grothe/LowerAnalytic/WitnessCap.lean), [`Grothe/LowerAnalytic/BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean), [`Grothe/LowerAnalytic/Reduction.lean`](../../../../Grothe/LowerAnalytic/Reduction.lean), [`Grothe/LowerAnalytic/CoupledRows/Soundness.lean`](../../../../Grothe/LowerAnalytic/CoupledRows/Soundness.lean)  
**Exact rational verifier & controls:** [`code/sharp-radius-degree57-gemini-41f5/verify.py`](../../code/sharp-radius-degree57-gemini-41f5/verify.py), [`code/sharp-radius-degree57-gemini-41f5/test_controls.py`](../../code/sharp-radius-degree57-gemini-41f5/test_controls.py)

---

## 1. Summary of Results and Scope

With the sharp normalized circular third-chaos $L^1$–$L^2$ inequality $\mathbb{E}\lvert q\rvert < (\sqrt{\pi}/2)\lVert q\rVert_2$ (`Grothe/Chaos/Third/`, bridged in `Grothe/LowerAnalytic/ThirdChaosBridge.lean`) in place, several downstream inequalities and hypothesis-free cutoffs in `research/higher-degree/STATUS.md` and `research/conjecture-K/STATUS.md` remained either:

1. stated only at older polynomial/numerical cubic radii ($\rho_0 = 2287/2500 = 0.9148$ or $4571/5000 = 0.9142$), or
2. restricted in amplitude and unformalized (`conjecture-K/STATUS.md` `3.5` all-buffer complex PVD; `higher-degree/STATUS.md` `4.18j` remote cubic energy cap $\lVert P_{2,1}^{\mathrm{rem}} k\rVert_2^2 \le \pi/4 - t^2$, previously proved in `KBRS` only for $s \le 5/8$, i.e. $t \ge \sqrt{2\pi/13} \approx 0.6952$, as `author only`; and Theorem `4.18(a)` Gaussian-buffer small-$t$ bound).

This package closes both layers:

1. **`WitnessCap.lean` and `BufferedCubicRadius.lean` (Lean 4, zero `sorry`, zero custom `axiom`, zero `native_decide`, wired into `Grothe/MainResult.lean`):**
   - Transfers `first_moment_lt_sqrt_pi_div_two_unit` to the Hilbert-space submodule `H21 n ≤ L2G n` in `WitnessCap.lean`: strict and non-strict $L^1$–$L^2$ bounds (`integral_norm_H21_lt_sqrt_pi_div_two`, `integral_norm_H21_le_sqrt_pi_div_two`), strict projection norm bound $\lVert P_{2,1} c\rVert_2 < \sqrt{\pi}/2$ for a.e. unit-bounded $c$ (`norm_starProjection_H21_lt_sqrt_pi_div_two`, `norm_QkOf_lt_sqrt_pi_div_two`), and `norm_pres_lt_sqrt_pi_div_two` in `BufferedCubicRadius.lean`.
   - Proves **all-buffer complex PVD** (`conjecture-K/STATUS.md` `3.5`) for *every* real buffer amplitude $\sigma \in \mathbb{R}$, both on polynomial circular cubics (`Circular.buffered_first_moment_le_sqrt_pi_div_two`) and on `H21 n` (`buffered_norm_H21_le_sqrt_pi_div_two`, `buffered_norm_H21_real_le_sqrt_pi_div_two`):
     $$\int_{\mathbb{R}^{2n}} \left(\int_{\mathbb{C}} \lvert \psi(x) + \sigma z\rvert \, d\gamma_{\mathbb{C}}(z)\right) d\gamma_{2n}(x) \le \frac{\sqrt{\pi}}{2}\sqrt{\lVert \psi\rVert_2^2 + \sigma^2}.$$
   - Deduces the **exact uninflated all-amplitude remote cubic energy cap** (`pres_sq_add_tOf_sq_le_pi_div_four`): in the aligned frame $(H_{1,0}(n+1)).\mathrm{starProjection}(h) = t\,\zeta_0$,
     $$\lVert p_{\mathrm{res}}\rVert_2^2 + t^2 \le \frac{\pi}{4}$$
     across the entire physical range $t \in [0, \sqrt{\pi}/2]$, removing `KBRS`'s $t \ge \sqrt{2\pi/13}$ restriction, and wires `sharpPhysicalScale` (`circularSharedReduction_frame_sharp`, `circularReductionHyp_of_nodeCaps_sharp`) directly into `CoupledRows` and `Grothe/MainResult.lean`.

2. **Degree-5 Small-`t` Gaussian-Buffer Bound (`Theorem 4.18(a)`, §3 below + `verify.py`):**
   - For the degree-5 witness $T_5 = P_{1,0} - e P_{2,1} + \eta P_{K_5}$ ($K_5 \perp H_{1,0}, H_{2,1}$), §3 proves the elementary shifted-Gaussian first-moment lower bound
     $$\int_{\mathbb{C}} \lvert z + w\rvert \, d\gamma_{\mathbb{C}}(z) \ge \frac{\sqrt{\pi}}{2} + \frac{\lvert w\rvert^2}{2\sqrt{\pi}} \qquad (\lvert w\rvert^2 \le \pi)$$
     via 5th-order alternating Taylor majorization and directional Gaussian averaging, giving clipped-payoff majorization and combining with Lean's `buffered_norm_H21_real_le_sqrt_pi_div_two` to yield **Theorem `4.18(a)`**:
     $$V_5(f, g) \le (1 - \eta)\,t^2 + e\,\frac{\pi}{4} + \frac{\eta^2}{\pi e}$$
     for all $n \ge 1$, $e > 0$, $\eta > 0$, and unimodular $(f, g)$, certified across `gC, g80, g81, g82, g83, g84, gA` in `verify.py` (a Lean 4 module proving `V5Of_le_gaussian_buffer` was also compiled and is stashed outside `Grothe/` until degree 5 enters `MainResult.lean`, per the repository's non-dangling module rule).

3. **Exact Rational Sharp-Radius (`ρ* = √π/2`) Verifier (`verify.py`, `test_controls.py`):**
   - Pure Python 3 standard-library `fractions.Fraction` certification (`python3 -IB -O`, AST-checked zero floats, zero `Decimal`, zero `assert`, with 38 adversarial & $+1\text{-ulp}$ negative controls) deriving $\pi \in [\pi_{\mathrm{lo}}, \pi_{\mathrm{hi}}]$ of width $< 10^{-27}$ from Machin's Gaussian-integer identity and certifying:
     * $t = 0$ radius caps $\lambda_1 \le \frac{4}{\pi K^*}$ (`1.12`, `4.12`, `4.52(i)`), clearing degree-7 unconstrained `0.906596` (`1.4`), pool `0.9067` (`1.12`), and the cubic-only ($P_{4,3}k = 0$) odd-slice $t = 0$ radius test on positive-tail `(0.90861, +0.00923)` (`1.5`, diffuse odd graded space of `4.37`, while general-$\mathbb{C}^n$ $N_7^0$ remains open in `4.36(ii)`–`4.37`) past $K^* = 1.404125$, plus degree-5 untailed `0.8493` and tailed `0.8650` (`1.11`, together with the unconditional odd-slice $g = -f$ bound on `(0.8650, 0.3414, -0.0162)`) past $K^* = 1.403$;
     * Degree-5 `4.18(a)` (`**P + C, author only**`) and `4.18(e)` (Parseval, `CLIPPING.md` Bernstein sixth-moment, and `Grothe/Lower/MassNodes.lean`, **`Lean cap + C (author only)`**) cutoffs across all seven games `gC, g80, g81, g82, g83, g84, gA` — pushing `gC` to **$t \le 0.46112719 > 0.461$** using only Lean caps and reviewed `ELLIPTIC.md` / `CLIPPING.md` inputs (exceeding `4.18s`'s `0.46052`) and `g80` at $1/1.403$ to **$t \le 0.39251814$** (`MassNodes.lean`) and **$t \le 0.39609318$** / **$0.39611117$** (Bernstein sixth-moment);
     * `4.18j` purely-remote mid-$t$ cutoff **$t \le 0.61768891$** (`0.617688` 6-dec, and `0.61399848 > 0.610` with $10^{-3}$ reserve, **`Lean cap + C (author only)`** from Lean's `pres_sq_add_tOf_sq_le_pi_div_four`) and `4.46` spiked-lift cutoffs **`0.4203`** (`0.42031536`) and **`0.4230`** (`0.42309568`, **`Lean cap + C (author only)`**).

**Scope discipline.** What is proved in `WitnessCap.lean` and `BufferedCubicRadius.lean` is unconditional in Lean 4 across all dimensions (`**Lean**`); the rational cutoffs in `verify.py` carry **`Lean cap + C (author only)`** where the analytic cap is Lean-proved or independently reviewed **P + C** (`4.18j`, `4.18(e)`, `4.46`, `t = 0` caps) and **`P + C (author only)`** for `4.18(a)` (§3), awaiting independent replay of `verify.py`. None of these small-$t$ / purely-remote / $t = 0$ bounds alters the intermediate-$t$ plain/Stein dual-row obstructions on $[0.05, 0.55]$ for `gA` (`4.54`) or the large-$t$ sector-share gate (`4.53`–`4.55`).

---

## 2. Lean 4 Formalization in `WitnessCap.lean` and `BufferedCubicRadius.lean`

### 2.1 Sharp `H₂,₁` `L¹`–`L²` and Projection Bounds (`WitnessCap.lean`)

For unit $\psi \in H_{2,1}(\mathbb{C}^n)$, `WitnessCap.exists_wick_repr` represents $\psi(x) = (\operatorname{reP}_n c(x), \operatorname{imP}_n c(x))$ a.e. satisfying `chaos3_reP`, `circular_reP_imP`, and `integral_reP_sq_eq_half`. Applying `ThirdChaosBridge.first_moment_lt_sqrt_pi_div_two_unit` gives
$$\int_{\mathbb{R}^{2n}} \lVert \psi(x)\rVert \, d\gamma_{2n}(x) < \frac{\sqrt{\pi}}{2}$$
(`integral_norm_H21_lt_sqrt_pi_div_two_unit`), which homogenizes to `< (\sqrt{\pi}/2)\lVert\psi\rVert_2` for every $\psi \ne 0$ (`integral_norm_H21_lt_sqrt_pi_div_two`) and `≤ (\sqrt{\pi}/2)\lVert\psi\rVert_2` unconditionally (`integral_norm_H21_le_sqrt_pi_div_two`).

For any $c \in L^2(\gamma_{2n})$ with $\lVert c(x)\rVert \le 1$ a.e., setting $w = P_{2,1} c \in H_{2,1}(\mathbb{C}^n)$,
$$\lVert w\rVert_2^2 = \operatorname{Re}\langle c, w\rangle \le \int_{\mathbb{R}^{2n}} \lvert c(x)\rvert\,\lvert w(x)\rvert\,d\gamma_{2n}(x) \le \int_{\mathbb{R}^{2n}} \lvert w(x)\rvert\,d\gamma_{2n}(x).$$
If $w = 0$, $0 < \sqrt{\pi}/2$; if $w \ne 0$, the strict $L^1$–$L^2$ bound gives $\lVert w\rVert_2^2 < (\sqrt{\pi}/2)\lVert w\rVert_2$, hence the **strict** operator projection cap
$$\lVert P_{2,1} c\rVert_2 < \frac{\sqrt{\pi}}{2}$$
(`norm_starProjection_H21_lt_sqrt_pi_div_two`), specializing to $\lVert Q k\rVert_2 < \sqrt{\pi}/2$ (`norm_QkOf_lt_sqrt_pi_div_two`) and $\lVert p_{\mathrm{res}}\rVert_2 < \sqrt{\pi}/2$ (`norm_pres_lt_sqrt_pi_div_two`).

### 2.2 All-Buffer Complex PVD via Diagonal `(2,1)` Wick Lifting and 3rd-Order Lindeberg Swap

To prove `Circular.buffered_first_moment_le_sqrt_pi_div_two` without bespoke Kummer ODEs or non-elementary special functions, we lift the complex Gaussian buffer into $H_{2,1}$ itself using $N$ independent normalized diagonal $(2, 1)$ Wick cubics:

1. **Independent block lift (`Chaos3.rename_inj`, `Circular.sum`):** For $\sigma > 0$ and $N \ge 1$, define on $\mathbb{R}^{2N}$
   $$a_{\mathrm{diag}}(y) = \frac{\sigma}{4\sqrt{N}}\sum_{l=0}^{N-1} \operatorname{reW}_N(l, l, l)(y), \qquad b_{\mathrm{diag}}(y) = \frac{\sigma}{4\sqrt{N}}\sum_{l=0}^{N-1} \operatorname{imW}_N(l, l, l)(y).$$
   Writing $\zeta_l(y) = z_l(y)/\sqrt{2} \sim \gamma_{\mathbb{C}}$ i.i.d. across $l \in \operatorname{Fin} N$, `fB4_zc_eq` shows
   $$\bigl(a_{\mathrm{diag}}(y),\, b_{\mathrm{diag}}(y)\bigr) = \frac{\sigma}{\sqrt{N}} S_{\mathrm{cub}, N}(y), \qquad S_{\mathrm{cub}, N}(y) = \sum_{l=0}^{N-1} f_{B, 4}(\zeta_l(y)), \qquad f_{B, 4}(z) = \frac{z(\lvert z\rvert^2 - 2)}{\sqrt{2}}.$$
   Since $\mathbb{E}[f_{B, 4}(Z)] = 0$ and $\mathbb{E}\lvert f_{B, 4}(Z)\rvert^2 = 1$ (`fibreGram_eq 4 4`), `integral_normSq_S_cub` gives $\mathbb{E}\lvert S_{\mathrm{cub}, N}\rvert^2 = N$. Lifting $(a, b)$ on $\operatorname{Fin} d$ and $(a_{\mathrm{diag}}, b_{\mathrm{diag}})$ on $\operatorname{Fin}(N + N)$ to $\operatorname{Fin}(d + (N + N))$ preserves `Chaos3` and `Circular` under the direct-sum complex structure `Jsum J (Jstd N)`, so unbuffered `Circular.first_moment_le_sqrt_pi_div_two` yields
   $$\mathbb{E}_{x \sim \gamma_d}\,\mathbb{E}_{y \sim \gamma_{2N}}\left\lvert w_0(x) + \frac{\sigma}{\sqrt{N}} S_{\mathrm{cub}, N}(y)\right\rvert \le \frac{\sqrt{\pi}}{2}\sqrt{\operatorname{gaussE}_d(\operatorname{radU}(a, b)) + \sigma^2}.$$

2. **Exact Gaussian law of linear sum (`integral_smoothNorm_S_lin_eq_gaussC`):** For $S_{\mathrm{lin}, N}(y) = \sum_{l=0}^{N-1} \zeta_l(y)$, `RowGaussian.integral_two_linear` proves that $\frac{\sigma}{\sqrt{N}} S_{\mathrm{lin}, N}(y)$ under $\gamma_{2N}$ has the *exact* distribution of $\sigma Z$ under $Z \sim \gamma_{\mathbb{C}}$.

3. **Pure-algebraic 3rd-order smoothed remainder (`abs_smoothNorm_sub_taylor2_le`):** For $\varepsilon > 0$, define $f_\varepsilon(w) = \sqrt{\lvert w\rvert^2 + \varepsilon^2}$, satisfying $\lvert w\rvert \le f_\varepsilon(w) \le \lvert w\rvert + \varepsilon$. For any basepoint $w_0 \in \mathbb{C}$ and increment $\delta \in \mathbb{C}$, let $r = f_\varepsilon(w_0) \ge \varepsilon$, $L = 2\operatorname{Re}(\overline{w_0}\delta)$, $Q = \lvert\delta\rvert^2 = q^2$, and
   $$T_2(\varepsilon, w_0, \delta) = r + \frac{L}{2r} + \frac{Q}{2r} - \frac{L^2}{8r^3}.$$
   In the regime $q \le r/2$, $T_2 \ge r - q \ge r/2 > 0$, and the exact polynomial identity
   $$64 r^6\bigl(T_2^2 - (\lvert w_0 + \delta\rvert^2 + \varepsilon^2)\bigr) = 32 r^4 L Q + 16 r^4 Q^2 - 8 r^2 L^3 - 8 r^2 Q L^2 + L^4$$
   together with $\lvert L\rvert \le 2 r q$ gives $64 r^6\lvert T_2^2 - f_\varepsilon(w_0 + \delta)^2\rvert \le (64 + 8 + 64 + 16 + 8) r^5 q^3 = 160 r^5 q^3$, whence
   $$\lvert f_\varepsilon(w_0 + \delta) - T_2\rvert \le \frac{160 r^5 q^3}{64 r^6 (r/2)} = \frac{5}{r^2} q^3 \le \frac{5}{\varepsilon^2} q^3.$$
   For $q > r/2$ (so $\varepsilon \le r < 2q$), elementary triangle bounds give $-2q \le T_2 - f_\varepsilon(w_0 + \delta) \le 3q + \frac{q^2}{2\varepsilon} \le \frac{13}{\varepsilon^2}q^3$. Thus globally on $\mathbb{C} \times \mathbb{C}$,
   $$\bigl\lvert f_\varepsilon(w_0 + \delta) - T_2(\varepsilon, w_0, \delta)\bigr\rvert \le \frac{13}{\varepsilon^2}\lvert\delta\rvert^3.$$

4. **Charge-1 moment matching and inductive swap (`one_step_lindeberg_gaussC`, `lindeberg_ind`):** Both $F(z) = z$ and $F(z) = f_{B,4}(z)$ satisfy $F(-z) = -F(z)$, $F(iz) = i F(z)$, and $\mathbb{E}\lvert F(Z)\rvert^2 = 1$, which forces (`charge1_moments`)
   $$\mathbb{E}[F(Z)] = 0, \qquad \mathbb{E}[(\operatorname{Re} F(Z))^2] = \mathbb{E}[(\operatorname{Im} F(Z))^2] = \frac{1}{2}, \qquad \mathbb{E}[\operatorname{Re} F(Z)\operatorname{Im} F(Z)] = 0.$$
   Hence $\mathbb{E}[T_2(\varepsilon, w_0, s F(Z))]$ is identical for $F = \mathrm{id}$ and $F = f_{B,4}$ (`integral_taylor2_charge1`), bounding each single-coordinate swap by $(C_{\mathrm{lind}}/\varepsilon^2)\lvert s\rvert^3$ with $C_{\mathrm{lind}} = 13\bigl(\mathbb{E}[1 + \lvert Z\rvert^4] + \mathbb{E}[1 + \lvert f_{B,4}(Z)\rvert^4]\bigr) < \infty$. Inducting over $N$ coordinates via `integral_split2` (`lindeberg_ind`) at $s = \sigma/\sqrt{N}$ yields, for all $\varepsilon > 0$ and $N \ge 1$,
   $$\mathrm{LHS} \le \mathrm{RHS} + \varepsilon + \frac{C_{\mathrm{lind}}\,\sigma^3}{\varepsilon^2\sqrt{N}}.$$
   Sending $N \to \infty$ at $\varepsilon = \delta / 3$ rules out $\mathrm{LHS} > \mathrm{RHS}$, and reflection $z \mapsto -z$ plus the $\sigma = 0$ case covers all $\sigma \in \mathbb{R}$.

### 2.3 All-Amplitude Remote Cubic Energy Cap (`pres_sq_add_tOf_sq_le_pi_div_four`)

In the aligned coordinate frame `(H10 (n + 1)).starProjection (hOf (n + 1) f g) = t • zeta0 n` of `RowGaussian.lean`, let $p = p_{\mathrm{res}} \in H_{2,1}(\mathbb{C}^n)$, $\tau = \lVert p\rVert_2$, and $t = \operatorname{tOf}(n + 1, f, g) \ge 0$. By the **strict** projection bound `norm_pres_lt_sqrt_pi_div_two`, $\tau < \sqrt{\pi}/2$, so $D := \pi/4 - \tau^2 > 0$ unconditionally (even if $\tau$ approaches $\sqrt{\pi}/2$, it never reaches it). Setting $\lambda = t / D \ge 0$, $q = \lambda p \in H_{2,1}(\mathbb{C}^n)$, and $w_\pm = \zeta_0 \pm T_{n, 0}(q) \in L^2(\gamma_{2n+2})$, polarization against unimodular/unit-bounded $(f, g)$ gives
$$t + \lambda\tau^2 = \frac{\operatorname{Re}\langle w_+, f\rangle + \operatorname{Re}\langle w_-, g\rangle}{2} \le \frac{\lVert w_+\rVert_1 + \lVert w_-\rVert_1}{2}.$$
Under `integral_split2`, `fibreB 0 = 1` and $\zeta_0(x) = z_0(x)/\sqrt{2}$ turn both $\lVert w_+\rVert_1$ and $\lVert w_-\rVert_1$ into $\int_{\mathbb{R}^{2n}}\int_{\mathbb{C}} \lvert q(y) + z\rvert\,d\gamma_{\mathbb{C}}(z)\,d\gamma_{2n}(y)$, which `buffered_norm_H21_le_sqrt_pi_div_two` at $\sigma = 1$ bounds by $(\sqrt{\pi}/2)\sqrt{\lambda^2\tau^2 + 1}$. Substituting $\lambda = t / D$:
$$\frac{(\pi/4)\,t}{D} = t + \frac{t\tau^2}{D} \le \frac{\sqrt{\pi}}{2}\sqrt{\frac{t^2\tau^2}{D^2} + 1} \implies \left(\frac{\pi}{4}\right)^2 t^2 \le \frac{\pi}{4}\bigl(t^2\tau^2 + D^2\bigr).$$
Dividing by $\pi/4 > 0$ gives $t^2(\tau^2 + D) \le t^2\tau^2 + D^2$, i.e. $t^2 D \le D^2$; dividing by $D > 0$ yields $t^2 \le D = \pi/4 - \tau^2$, hence $\tau^2 + t^2 \le \pi/4$.

---

## 3. Degree-5 Small-`t` Gaussian-Buffer Bound (Theorem `4.18(a)`)

### 3.1 Elementary Shifted-Gaussian Lower Bound and Clipped-Payoff Majorization

To prove Theorem `4.18(a)` (`SMALL_T.md` §2) cleanly without Bessel function expansions:

1. **5th-order alternating Taylor floor:** Let $P_5(u) = 1 - u + \frac{u^2}{2} - \frac{u^3}{6} + \frac{u^4}{24} - \frac{u^5}{120}$ and $g(u) = P_5(u)e^u$. Since $g'(u) = -(u^5/120)e^u \le 0$ for $u \ge 0$, $g(u) \le g(0) = 1$, i.e. $P_5(u) \le e^{-u}$ on $[0, \infty)$.
2. **Tent integral bound:** Using $|x + b| + |x - b| = 2(|x| + \max(|b| - |x|, 0))$ and $\int_{-a}^a (a - |x|) x^{2m}\,dx = \frac{a^{2m+2}}{(2m+1)(m+1)}$, for $0 \le s = a^2 \le \pi < 16/5$:
   $$\int_{-a}^a e^{-x^2}(a - |x|)\,dx \ge a^2\left(1 - \frac{s}{6} + \frac{s^2}{30} - \frac{s^3}{168} + \frac{s^4}{1080} - \frac{s^5}{7920}\right).$$
   Expanding around $s = 16/5$ with $u = 16/5 - s \in [0, 16/5]$,
   $$1 - \frac{s}{6} + \frac{s^2}{30} - \frac{s^3}{168} + \frac{s^4}{1080} - \frac{s^5}{7920} - \frac{16}{25} = \frac{899039}{32484375} + u\left(\frac{42113}{519750} - \frac{479}{57750}u\right) + u^3\left(\frac{2923}{415800} - \frac{13}{11880}u\right) + \frac{u^5}{7920} > 0,$$
   and $\frac{16}{25} > \frac{2}{\pi}$ because $8\pi > 25$.
3. **Directional Gaussian averaging:** Averaging $|\operatorname{Re}(c(z + w))|$ over $c \sim \gamma_{\mathbb{C}}$ via Fubini gives, for all $\lvert w\rvert^2 \le \pi$,
   $$\int_{\mathbb{C}} \lvert z + w\rvert \, d\gamma_{\mathbb{C}}(z) \ge \frac{\sqrt{\pi}}{2} + \frac{\lvert w\rvert^2}{2\sqrt{\pi}}.$$
   For $r \ge 0$ and $\eta > 0$, setting $\sigma = \eta/\sqrt{\pi}$: when $r < \eta$, $w = r/\sigma$ satisfies $w^2 < \pi$, so $2\sigma\bigl(\frac{\sqrt{\pi}}{2} + \frac{w^2}{2\sqrt{\pi}}\bigr) = \eta + \frac{r^2}{\eta} = 2r + \frac{(\eta - r)^2}{\eta}$; when $r \ge \eta$, Jensen's inequality gives $2\mathbb{E}\lvert r + \sigma Z\rvert \ge 2\lvert\mathbb{E}[r + \sigma Z]\rvert = 2r$.

### 3.2 Proof of Theorem `4.18(a)`

For $T_5 = P_{1,0} - e P_{2,1} + \eta P_{K_5}$ with $K_5 \perp H_{1,0}, H_{2,1}$, polarization, the 3-subspace Bessel inequality $t^2 + \lVert Qh\rVert_2^2 + \lVert R_5 h\rVert_2^2 \le \lVert h\rVert_2^2$, and $\lVert h\rVert_2^2 + \lVert k\rVert_2^2 = 1$ give, for any $\eta' \ge \eta \ge 0$ with $\eta' > 0$:
$$V_5(f, g) \le (1 - \eta')\,t^2 + \eta' + e\lVert Qk\rVert_2^2 - \eta'\lVert k\rVert_2^2.$$
Writing $G = e \cdot Qk \in H_{2,1}(\mathbb{C}^n)$, $e\lVert Qk\rVert_2^2 = 2\operatorname{Re}\langle G, k\rangle - \lVert G\rVert_2^2/e$. Pointwise on $\lvert k(x)\rvert \le 1$, $\eta' + 2\lvert G(x)\rvert\,\lvert k(x)\rvert - \eta'\lvert k(x)\rvert^2 \le 2\lvert G(x)\rvert + \max(\eta' - \lvert G(x)\rvert, 0)^2/\eta'$. Applying §3.1 and Lean's `buffered_norm_H21_real_le_sqrt_pi_div_two` at $\sigma = \eta'/\sqrt{\pi}$ yields
$$\eta' + 2\operatorname{Re}\langle G, k\rangle - \eta'\lVert k\rVert_2^2 \le 2\cdot\frac{\sqrt{\pi}}{2}\sqrt{\lVert G\rVert_2^2 + \frac{\eta'^2}{\pi}} = \sqrt{\pi\lVert G\rVert_2^2 + \eta'^2} =: S.$$
Finally, completing the square in $S$:
$$S - \frac{\lVert G\rVert_2^2}{e} = S - \frac{S^2 - \eta'^2}{\pi e} = e\,\frac{\pi}{4} + \frac{\eta'^2}{\pi e} - \frac{(S - \pi e / 2)^2}{\pi e} \le e\,\frac{\pi}{4} + \frac{\eta'^2}{\pi e}.$$
Setting $\eta' = \eta$ yields $V_5(f, g) \le (1 - \eta)\,t^2 + e\,\frac{\pi}{4} + \frac{\eta^2}{\pi e}$.

---

## 4. Exact Rational Sharp-Radius (`ρ* = √π/2`) Cutoffs for Degrees 5 and 7

### 4.1 Machin Bracket for `π`

In `verify.py`, exact arithmetic in $\mathbb{Z}[i]$ verifies $(5 + i)^4(239 - i) = 114244(1 + i)$, giving Machin's formula $\pi = 16\arctan(1/5) - 4\arctan(1/239)$. Alternating Leibniz partial sums ($N_5 = 20$, $N_{239} = 6$) produce an exact `Fraction` bracket $[\pi_{\mathrm{lo}}, \pi_{\mathrm{hi}}]$ of width $< 10^{-27}$, checked strictly inside Mathlib's 20-digit `3.14159265358979323846 < π < 3.14159265358979323847`.

### 4.2 `t = 0` Radius Test `λ₁ ≤ 4 / (π K*)` (`1.12`, `4.12`, `4.52(i)`)

At $t = 0$ with $\rho_*^2 = \pi/4$, the necessary/sufficient $t = 0$ condition $\lambda_1 \rho_*^2 \le 1/K^*$ of `1.12` / `4.12` / `4.52(i)` becomes $\lambda_1 \le \frac{4}{\pi K^*}$:

| Target $K^*$ | Old cap at $\rho_0 = \frac{2287}{2500}$ | Sharp cap $\frac{4}{\pi K^*}$ (8-dec floor, passes) | $+10^{-8}$ negative control (fails) | Consequence |
|---:|---:|---:|---:|---|
| $1.402 = \frac{701}{500}$ | `0.85231942` | **`0.90815944`** (`0.9081594470…`) | `0.90815945` | Clears all degree-5 & degree-7 games |
| $1.403 = \frac{1403}{1000}$ | `0.85171199` | **`0.90751214`** (`0.9075121487…`) | `0.90751215` | Clears deg-5 free untailed `0.8493` **and** free tailed `0.8650` (`1.11`, `4.52(i)`) |
| $1.404 = \frac{1404}{1000}$ | `0.85110536` | **`0.90686577`** (`0.9068657726…`) | `0.90686578` | Clears deg-7 `0.906596` & `0.9067` |
| $1.404113$ | `0.85103687` | **`0.90679278`** (`0.9067927899…`) | `0.90679279` | Clears deg-7 unconstrained $\lambda_1 = 0.906596$ (`1.4`) |
| $1.40412$ | `0.85103263` | **`0.90678826`** (`0.9067882693…`) | `0.90678827` | Clears deg-7 `0.906596` & `0.9067` |
| $1.404125$ | `0.85102960` | **`0.90678504`** (`0.9067850403…`) | `0.90678505` | Clears deg-7 pool $\varepsilon = 0.9067$ (`1.12`) & `0.906596` (`1.4`) |

Additional exact checks at $t = 0$ and on the odd slice $g = -f$:
- **Degree-7 maximum $K^*$ cleared in the $t = 0$ radius test (`1.12`, `4.12`):** unconstrained $\lambda_1 = 0.906596$ (`1.4`) clears up to $K^* \le 1.40441778$ (fails at `1.40441779`); pool-selected $\varepsilon = 0.9067$ (`1.12`) clears up to $K^* \le 1.40425669$ (fails at `1.40425670`).
- **Degree-7 explicit positive-tail game of `1.5` ($\lambda = (1, -0.90861, 0.55426, -0.26737), \nu = +0.00923$):** on the **cubic-only ($P_{4,3}k = 0$) odd slice $g = -f$ ($h = 0, \lVert k\rVert_2^2 = 1$)** of the `1.12` / `4.12` radius test (and on the diffuse odd graded space of `4.37`), $V(f, -f) \le (e + \nu)\frac{\pi}{4} - \nu < 0.711640 < \frac{1}{1.404125}$, clearing up to $K^* \le 1.40520517$ (fails at `1.40520518`). On general $\mathbb{C}^n$, $-\langle k, T_7^{\mathrm{tail}} k\rangle$ carries the positive seventh-chaos term $+(c + \nu)\lVert P_{4,3}k\rVert_2^2 = +0.27660\lVert P_{4,3}k\rVert_2^2$, and general-$\mathbb{C}^n$ $N_7^0$ remains **open** (`STATUS.md` `4.36(ii)`–`4.37`).
- **Degree-5 explicit negative-tail game of `1.11` ($e = 0.8650, b = 0.3414, \nu = -0.0162$):** in addition to $\lambda_1 = 0.8650 < 0.90751214$ clearing the $t = 0$ radius test of `4.52(i)`, on the **odd slice $g = -f$ ($h = 0, \lVert k\rVert_2^2 = 1$)** both $1 - \nu = 1.0162 > 0$ and $b - \nu = 0.3576 > 0$ make all non-cubic odd channels nonpositive, so $V(f, -f) \le (e + \nu)\frac{\pi}{4} - \nu < 0.68285 < \frac{1000}{1403}$ holds unconditionally on $g = -f$ (note that general $t = \lVert P_{1,0}h\rVert_2 = 0$ does not imply $h = 0$).

### 4.3 Degree-5 Small-`t` Cutoffs (`4.18(a)` and `4.18(e)`) Across All Seven Games

Under the certified elliptic lift $c^2 t^2 + \lVert P_{2,1} k\rVert_2^2 \le \rho_*^2 = \frac{\pi}{4}$ (`4.18(e)`, `ELLIPTIC.md`, with $c = \frac{431}{500}$ and $\nu_{\mathrm{ell}} = c^2 = \frac{185761}{250000}$):
- **Parseval:** $V \le \eta + (e - \eta)\bigl(\frac{\pi}{4} - \frac{185761}{250000}t^2\bigr) + (1 - \eta)t^2$.
- **`MassNodes.lean` (`Grothe/LowerAnalytic/MassRowFrame.lean`, `Grothe/Lower/RowDataTypes.lean`, `Grothe/Lower/MassNodes.lean`, Lean-proved):** with $\widehat{\varepsilon} = \varepsilon = \frac{25}{31}$ (`RowDataTypes.lean:24`), $\mathrm{massC} = 2\cdot\frac{47}{1953} + \frac{1}{2} = \frac{2141}{3906}$, and $\mathrm{massS} = \frac{3798855002922010337121170986221578569}{22939068096000000000000000000000000000}$ (`MassNodes.lean:13-16`), the Lean mass inequality $\widehat{\varepsilon}\lVert P_{2,1} k\rVert_2^2 - \mathrm{massC}\lVert k\rVert_2^2 \le \mathrm{massS}$ gives $\lVert k\rVert_2^2 \ge \frac{\widehat{\varepsilon}}{\mathrm{massC}}\lVert P_{2,1} k\rVert_2^2 - \frac{\mathrm{massS}}{\mathrm{massC}}$, hence $V \le \eta\bigl(1 + \frac{\mathrm{massS}}{\mathrm{massC}}\bigr) + \bigl(e - \eta\frac{\widehat{\varepsilon}}{\mathrm{massC}}\bigr)\bigl(\frac{\pi}{4} - \frac{185761}{250000}t^2\bigr) + (1 - \eta)t^2$.
- **`CLIPPING.md` Bernstein sixth-moment (`4.18(e)`):** $E\lvert G\rvert^6 \le 6 + 9s + \frac{4045313}{100000}s^{3/2}$ on $s = E\lvert G\rvert^4 - 2 \ge 0$, certified on $s \in [0, 16]$ by exact quartic Bernstein subdivision on $v = \sqrt{s} \in [0, 4]$ + analytical tail for $s \ge 16$, with $+10^{-8}$ negative control at an explicit rational $s_{\mathrm{fail}} \ge 0$.

All cutoffs below are exact 8-decimal floors $n_8 / 10^8$ where $n_8 / 10^8$ passes strictly and $(n_8 + 1) / 10^8$ fails strictly:

| Game $(1, -e, \eta)$ | Target | Old `4.18(a)` ($\rho_0$) | **Sharp `4.18(a)`** | Old `4.18(e)` MassNodes ($\rho_0$) | **Sharp `4.18(e)` Parseval** | **Sharp `4.18(e)` `MassNodes.lean`** | **Sharp `4.18(e)` 6th-moment ($\lambda = \frac{21}{200}$)** |
|---|---|---:|---:|---:|---:|---:|---:|
| `gC` $= (\frac{39}{50}, \frac{779}{10000})$ | $\frac{500}{701}$ | `0.250885` | **`0.32630364`** | `0.35859076` | **`0.45785645`** | **`0.45678124`** | **`0.46112719`** (4 leaves, $d = \frac{707107}{500000}$, $s_{\mathrm{fail}} = 0$) |
| `g80` $= (\frac{4}{5}, \frac{341}{2500})$ | $\frac{1000}{1403}$ | `0.2037` | **`0.29867153`** | — | **`0.38586975`** | **`0.39251814`** | **`0.39609318`** (12 leaves; **`0.39611117`** at $\lambda = \frac{14}{125}$, 13 leaves) |
| `g81` $= (\frac{81}{100}, \frac{819}{5000})$ | $\frac{1000}{1403}$ | `0.1706` | **`0.28103186`** | — | **`0.34113512`** | **`0.35661390`** | **`0.35705912`** (12 leaves, $d = \frac{843019}{500000}$) |
| `g82` $= (\frac{41}{50}, \frac{97}{500})$ | $\frac{1000}{1403}$ | `0.1216` | **`0.25913157`** | `0.17858605` (at `1.4025`) | **`0.28196366`** | **`0.31395329`** | **`0.30785055`** (12 leaves, $d = \frac{430937}{250000}$) |
| `g83` $= (\frac{83}{100}, \frac{2241}{10000})$ | $\frac{1000}{1403}$ | none | **`0.23159934`** | — | **`0.19813402`** | **`0.26333331`** | **`0.24421493`** (14 leaves, $d = \frac{879883}{500000}$) |
| `g84` $= (\frac{21}{25}, \frac{319}{1250})$ | $\frac{1000}{1403}$ | none | **`0.19508135`** | — | none ($t=0 > \frac{1000}{1403}$) | **`0.19766060`** | **`0.14568941`** (14 leaves, $d = \frac{1795337}{1000000}$) |
| `gA` $= (\frac{8493}{10000}, \frac{2827}{10000})$ | $\frac{1000}{1403}$ | none | **`0.14825860`** | — | none ($t=0 > \frac{1000}{1403}$) | **`0.10403221`** | — |

**Key consequences:**
1. On the capped game `gC` at $K^* = 1.402$ ($500/701$), hypothesis-free coverage from Lean/reviewed inputs reaches **`t ≤ 0.46112719 > 0.461`** via `4.18(e)` Bernstein sixth-moment (**`Lean cap + C (author only)`**, surpassing `4.18s`'s `0.46052`), while `4.18(e)` Parseval reaches **`t ≤ 0.45785645`** and `4.18(a)` reaches **`t ≤ 0.32630364`** (`0.3263`).
2. Along the $1.403$ ridge (`4.52(ii)`), **every** game from `g80` through the untailed optimum `gA` now has a certified hypothesis-free start (`t ≤ 0.29867153` on `g80` down to `t ≤ 0.14825860` on `gA` under `4.18(a)`, and `t ≤ 0.39251814` down to `t ≤ 0.10403221` under `4.18(e)` `MassNodes.lean`), whereas at $\rho_0 = 2287/2500$ `4.18(a)` exceeded $1000/1403$ already at $t = 0$ for all $\varepsilon \ge 0.83$.

### 4.4 Purely-Remote Mid-`t` Bound (`4.18j`) and Spiked Linear Lift (`4.46`) on `gC`

1. **`4.18j` purely-remote mid-$t$ bound (backed by `BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four` in Lean 4):**  
   When $P_{2,1} k$ is purely remote in the aligned frame ($\lVert P_{2,1} k\rVert_2 = \lVert p_{\mathrm{res}}\rVert_2$), `pres_sq_add_tOf_sq_le_pi_div_four` gives $\lVert P_{2,1} k\rVert_2^2 \le \frac{\pi}{4} - t^2$ unconditionally across all $t \in [0, \sqrt{\pi}/2]$. Substituting into $V \le \eta + (e - \eta)\lVert P_{2,1} k\rVert_2^2 + (1 - \eta)t^2$ for `gC = (39/50, 779/10000)` gives:
   - $V < \frac{500}{701}$ for all **`t ≤ 0.61768891`** (`0.617688` 6-dec, `0.6176` 4-dec; negative controls fail at `0.61768892`, `0.617689`, `0.6177`);
   - $V < \frac{500}{701} - 10^{-3}$ for all **`t ≤ 0.61399848 > 0.610`** (negative control fails at `0.61399849`, **`Lean cap + C (author only)`**, replacing `KBRS`'s unformalized $t \ge \sqrt{2\pi/13}$ analytical cap with Lean's `pres_sq_add_tOf_sq_le_pi_div_four`).  
   As noted in `4.18j`, at $(t, A) = (618/1000, 2017/5000)$ inside $t^2 + A < \pi/4$, the scalar relaxation evaluates to $0.71330106 > 500/701$, showing tightness of the scalar relaxation near $0.6177$.

2. **`4.46` spiked linear lift (`(2/π) t² + ‖P₂,₁ k‖₂² ≤ π/4`):**  
   In `MIDT` §§1–2 (`sources/degree5-midt-2026-11-25/NOTE.md` §2, Theorem A, **P + C** reviewed in `#899`), adjoining $2N$ fresh coordinates with the normalized real $(1, 1)$ quadratic form $m$ ($\mathbb{E}[m] = 0$, $\mathbb{E}[m^2] = 1$, $\mathbb{E}\lvert m\rvert \to \sqrt{2/\pi}$ as $N \to \infty$) and pairing $F = \operatorname{sgn}(m)\,h + k$ against $U = \ell\zeta m + P_{2,1}k \in H_{2,1}(\mathbb{C}^{n + 2N})$ proves $\frac{2}{\pi}\lVert P_{1,0}h\rVert_2^2 + \lVert P_{2,1}k\rVert_2^2 \le \rho_0^2$ for any bound $\rho_0$ on the $H_{2,1}$ radius across all dimensions. Substituting $\rho_0 = \rho_* = \sqrt{\pi}/2$ from `WitnessCap.integral_norm_H21_le_sqrt_pi_div_two` in dimension $n + 2N$ gives $\frac{2}{\pi}t^2 + \lVert P_{2,1}k\rVert_2^2 \le \frac{\pi}{4}$, upgrading `4.46` on `gC` at $500/701$ from `0.3357` / `0.3396` (at $4571/5000$) to:
   - **`(A)` Parseval:** **`t ≤ 0.4203`** (`0.42031536` 8-dec; fails at `0.4204` and `0.42031537`);
   - **`(B)` `MassNodes.lean`:** **`t ≤ 0.4230`** (`0.42309568` 8-dec; fails at `0.4231` and `0.42309569`).

---

## 5. Reproducibility Commands

1. **Exact rational verifier and adversarial/negative control suite** (runs anywhere with Python 3 standard library):
   ```bash
   python3 -IB -O research/higher-degree/code/sharp-radius-degree57-gemini-41f5/verify.py
   python3 -IB -O research/higher-degree/code/sharp-radius-degree57-gemini-41f5/test_controls.py
   ```
2. **Lean 4 build and axiom verification** (on the remote build host):
   ```bash
   lake build --wfail Grothe.LowerAnalytic.BufferedCubicRadius Grothe.MainResult
   lake env lean scratch/Axioms.lean | python3 scripts/check_axioms.py
   ```
