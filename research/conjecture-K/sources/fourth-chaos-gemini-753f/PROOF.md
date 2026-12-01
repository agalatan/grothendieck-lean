<!-- Copy of fourth_chaos/PROOF.md, 2026-11-30 -->
# Standalone Lean 4 Formalization and Exact Integer Malliavin–Stein SOS Bounds on Fourth Wiener Chaos $V_4(\mathbb{R}^d)$, $H_{3,1}(\mathbb{C}^n)$, and $H_{2,2}(\mathbb{C}^n)$

## 0. Epistemic Summary & Labels

Following the repository's strict labeling rules (`Lean` = machine-checked theorem in `Grothe` with standard axioms `propext`, `Classical.choice`, `Quot.sound` only; `P` = complete mathematical proof; `C, author only` = exact zero-float stdlib certificate replayed in the author's session):

1. **Sharp Fourth-Cumulant, Skewness–Kurtosis, and Sixth-Moment Inequalities on $V_4(\mathbb{R}^d)$ (`[Lean]` in `Grothe/Chaos/Fourth/MainResult.lean`):**
   For every dimension $d \ge 0$ and every real fourth Wiener chaos polynomial $F \in V_4(\mathbb{R}^d)$ (`IsRealFourthChaos F`):
   - **Fourth cumulant range (`real_fourth_chaos_cumulant_bounds`, `real_fourth_chaos_cumulant_ge_div_d`):**
     $$\frac{72}{d}\,(\mathbb{E}[F^2])^2 \le \mathbb{E}[F^4] - 3(\mathbb{E}[F^2])^2 \le 636\,(\mathbb{E}[F^2])^2 \quad (d \ge 1),$$
     with strict positivity $0 < \mathbb{E}[F^4] - 3(\mathbb{E}[F^2])^2$ whenever $\mathbb{E}[F^2] > 0$, and equality $636$ attained at $\operatorname{He}_4(X_1)/\sqrt{24}$.
   - **Sharp skewness–kurtosis inequality (`real_fourth_chaos_skewness_kurtosis_le`, `real_fourth_chaos_skewness_kurtosis_lt`):**
     $$(\mathbb{E}[F^3])^2 \le \frac{2}{3}\bigl(\mathbb{E}[F^4] - 3(\mathbb{E}[F^2])^2\bigr)\,\mathbb{E}[F^2],$$
     with strict inequality $<$ for every nonzero $F \in V_4(\mathbb{R}^d)$ (the constant $\frac{2}{3}$ is sharp as $d \to \infty$ via $\sum_{i=1}^d \operatorname{He}_2(X_i)\operatorname{He}_2(X_{i+1})$ where $J_2, J_6 \to 0$ relative to $J_4$).
   - **Sharp sixth-moment inequality (`real_fourth_chaos_sixth_moment_le`):**
     $$\mathbb{E}[F^6] \le 4{,}464{,}675\,(\mathbb{E}[F^2])^3,$$
     proved by exact 320-orbit Gaussian Wick graph enumeration (`data/fourth-chaos/wick_graphs.json`, 24 loopless 4-regular 6-vertex orbits of total multiplicity $323 - \frac{477}{13{,}824}$, giving exact closed-orbit sum $4{,}464{,}675$, attained at $\operatorname{He}_4(X_1)/\sqrt{24}$ since $\mathbb{E}[\operatorname{He}_4(X_1)^6]/24^3 = 4{,}464{,}675$).

2. **Dimension-Free $L^1$–$L^2$ Inequalities on Real Fourth Wiener Chaos $V_4(\mathbb{R}^d)$ (`[Lean]` + `[P + C, author only]`):**
   Let $s(F) := \frac{\mathbb{E}[F^4] - 3(\mathbb{E}[F^2])^2}{(\mathbb{E}[F^2])^2} \in (0, 636]$ for nonzero $F \in V_4(\mathbb{R}^d)$:
   - **Global bound across all $s \in [0, 636]$ (`real_fourth_chaos_l1_le_829_div_1000`, `real_fourth_chaos_l1_lt_829_div_1000`, `wickQuartic_l1_le_829_div_1000`):**
     $$\mathbb{E}|F| \le \frac{829}{1000}\,\|F\|_2 < \frac{83}{100}\,\|F\|_2 < \frac{5}{6}\,\|F\|_2,$$
     with strict inequality $<$ whenever $\|F\|_2 > 0$ (improving the Mehler–hypercontractive bound $\frac{567}{625} = 0.9072$ by $> 0.078$).
   - **Low- and moderate/high-kurtosis $\frac{\sqrt{17}}{5}$ regime (`real_fourth_chaos_l1_lt_sqrt17_div_5`):**
     $$\mathbb{E}|F| < \frac{\sqrt{17}}{5}\,\|F\|_2 = 0.8246211251\dots\,\|F\|_2 \quad \text{whenever } s(F) \in (0, 45] \cup [146, 636].$$
   - **High-kurtosis sharp Gaussian regime (`real_fourth_chaos_l1_lt_sqrt_two_div_pi`):**
     $$\mathbb{E}|F| < \sqrt{\frac{2}{\pi}}\,\|F\|_2 = 0.7978845608\dots\,\|F\|_2 \quad \text{whenever } s(F) \in [330, 636].$$

3. **Dimension-Free $L^1$–$L^2$ and Cumulant Inequalities on Complex Quartic Chaoses $H_{3,1}(\mathbb{C}^n)$ and $H_{2,2}(\mathbb{C}^n)$ (`[Lean]` + `[P + C, author only]`):**
   Via general $U(1)$ phase projection $F_\theta = \cos\theta\,\operatorname{Re} Q - \sin\theta\,\operatorname{Im} Q \in V_4(\mathbb{R}^{2n})$ (requiring **zero circularity** for global transfer!):
   - **Global bound on both $H_{3,1}(\mathbb{C}^n)$ and non-circular $H_{2,2}(\mathbb{C}^n)$ (`complex_wick31_l1_le`, `complex_wick22_l1_le`, `_lt_461_div_500`):**
     $$\mathbb{E}\|Q\| \le \frac{829\pi}{2000\sqrt{2}}\,\|Q\|_2 = 0.92078726\dots\,\|Q\|_2 < \frac{461}{500}\,\|Q\|_2 = 0.922\,\|Q\|_2.$$
   - **Circular cumulant range and regime bounds on $H_{3,1}(\mathbb{C}^n)$ (`complex_wick31_fourth_moment_bounds`, `complex_wick31_l1_lt_sqrt17_regime`, `complex_wick31_l1_lt_sqrt_pi_div_two`):**
     For nonzero $q \in H_{3,1}(\mathbb{C}^n)$, rotational weight $3 - 1 = 2$ yields $0 < \chi(q) := \frac{\mathbb{E}\|q\|^4 - 2\|q\|_2^4}{\|q\|_2^4} = \frac{2}{3}s(\operatorname{Re} q) \le 424$, giving
     $$\mathbb{E}\|q\| < \frac{\pi\sqrt{17}}{10\sqrt{2}}\,\|q\|_2 < \frac{916}{1000}\,\|q\|_2 \quad (\chi(q) \in (0, 30] \cup [\tfrac{292}{3}, 424]),$$
     $$\mathbb{E}\|q\| < \frac{\sqrt{\pi}}{2}\,\|q\|_2 \quad (\chi(q) \in [220, 424]).$$

---

## 1. Three-Level Ornstein–Uhlenbeck Gradient Tower and Pure Cauchy–Schwarz Contraction Polytope

Let $F \in V_4(\mathbb{R}^d)$ have unit variance $\mathbb{E}[F^2] = 1$ ($LF = -4F$). Define the normalized iterated carré-du-champ tower
$$\tau_1 := \frac{1}{4}\|\nabla F\|^2, \qquad \tau_2 := \frac{1}{12}\|\nabla^2 F\|_{\mathrm{HS}}^2, \qquad \tau_3 := \frac{1}{24}\|\nabla^3 F\|_{\mathrm{HS}}^2, \qquad u_k := \tau_k - 1 \;\;(k = 1, 2, 3),$$
and the Wiener–Itô chaos projections of $F^2 = 1 + 4 J_2 + 6 J_{4c} + 4 J_6 + R_8$:
$$J_2 := \tau_3 - 1 \in V_2, \qquad J_{4c} := \tau_2 - 2\tau_3 + 1 \in V_4, \qquad J_6 := \tau_1 - 3\tau_2 + 3\tau_3 - 1 \in V_6.$$
Because $LF = -4F$, the centered tower satisfies the exact closed ODE-like Ornstein–Uhlenbeck ladder
$$L u_1 = -6(u_1 - u_2), \qquad L u_2 = -4(u_2 - u_3), \qquad L u_3 = -2 u_3,$$
and setting $a_1 := 16\,\mathbb{E}[J_2^2]$, $a_2 := 36\,\mathbb{E}[J_{4c}^2]$, $a_3 := 16\,\mathbb{E}[J_6^2]$ gives:
1. **Exact fourth-cumulant decomposition:** $s := \mathbb{E}[F^4] - 3 = \frac{9}{4}a_1 + \frac{3}{2}a_2 + \frac{3}{4}a_3$.
2. **Pure finite-sum Cauchy–Schwarz contraction polytope (zero spectral diagonalization needed):**
   $$0 \le a_1 \le 32, \qquad 0 \le a_2 \le 216, \qquad 0 \le a_3 \le 10\,a_1, \qquad s \le \frac{9}{4}(32) + \frac{3}{2}(216) + \frac{3}{4}(320) = 636.$$
3. **Exact `Mu` and `Mw` covariance identities:** every entry of $M_u := \mathbb{E}[u u^\top]$ and $M_w := \mathbb{E}[\Gamma(u_i, u_j)]$ is an exact rational linear combination of $(a_1, a_2, a_3)$ (`Moments.lean`: `Chaos4.gE_Mu`, `Chaos4.gE_Mw`), while $\mathbb{E}[F^2 u_1] = \frac{s}{3}$, $\mathbb{E}[F^2 u_2] = \frac{1}{2}a_1 + \frac{1}{6}a_2$, $\mathbb{E}[F^2 u_3] = \frac{1}{4}a_1$.
4. **Quartic tower moments and operator-norm cone:** $\mathbb{E}[u_3^4] \le \frac{15}{256}a_1^2$, $\mathbb{E}[u_2^4] \le \frac{405}{16}a_1^2 + \frac{213}{128}a_2^2$, $0 \le \mathbb{E}[u_3^3] \le \frac{\omega}{4}a_1$, and $\Gamma(u_3, u_3) \le 4\omega\,\tau_3$ pointwise whenever $\omega \ge \sqrt{\frac{a_1}{32}}$ (`Moments.lean`: `u3_fourth_moment_le`, `u2_fourth_moment_le`, `u3_cubed_bounds`, `w33_eval_le`).
5. **Four directional Cauchy–Schwarz cones (`s_k := \frac{1}{2}\operatorname{sgn}(F)\Gamma(F, u_k)`):**
   $$s_1^2 \le 12\,\tau_2\,\tau_1^2, \qquad s_2^2 \le 8\,(\tau_1\tau_2)\,\tau_3 = 8\,(\tau_2\tau_3)\,\tau_1, \qquad s_3^2 \le 4\omega\,\tau_1\,\tau_3.$$

---

## 2. 16-Slab Pure-Integer Malliavin–Stein SOS Certificate (`cert_v4_sos.json`)

Across 16 contiguous slabs $[s_{\mathrm{lo}}, s_{\mathrm{hi}}]$ covering $[0, 636]$ on the 20-interval rational knot mesh $r_m = u_m / 20 \in [0, 24]$ plus the infinite ray $[24, \infty)$, 9 zero-mean Gaussian integration-by-parts brackets (`Stein.lean`: `gauss_ibp_abs_mul_poly` and `gauss_ibp_ouL_prim`) combine with the $4\times 4$ gradient Gram matrix $A(w) \succeq 0$ and the $4\times 4$ diagonal-$(4, 5)$ Schur complement $QT(w) \succeq 0$ / $TT(y) \succeq 0$ of the $6\times 6$ SOS matrix on $(1, u_1, u_2, u_3, u_2^2, u_3^2)$:

| Row | $[s_{\mathrm{lo}}, s_{\mathrm{hi}}]$ | Certified $\mathbb{E}|F|/\|F\|_2$ bound | Decimal | Regime |
|---:|---|---:|---:|---|
| `00` | $[0, 1/2]$ | `2004719 / 2500000` | `0.80188760` | $< \sqrt{17}/5$ |
| `01` | $[1/2, 2]$ | `8048983 / 10000000` | `0.80489830` | $< \sqrt{17}/5$ |
| `02` | $[2, 6]$ | `8093913 / 10000000` | `0.80939130` | $< \sqrt{17}/5$ |
| `03` | $[6, 20]$ | `2043111 / 2500000` | `0.81724440` | $< \sqrt{17}/5$ |
| `04` | $[20, 45]$ | `4120809 / 5000000` | `0.82416180` | $< \sqrt{17}/5$ |
| `05` | $[45, 68]$ | `8279317 / 10000000` | `0.82793170` | $< 829/1000$ |
| `06` | $[68, 92]$ | `4143403 / 5000000` | `0.82868060` | $< 829/1000$ (peak slab) |
| `07` | $[92, 118]$ | `1655879 / 2000000` | `0.82793950` | $< 829/1000$ |
| `08` | $[118, 146]$ | `8262509 / 10000000` | `0.82625090` | $< 829/1000$ |
| `09` | $[146, 195]$ | `8246017 / 10000000` | `0.82460170` | $< \sqrt{17}/5$ |
| `10` | $[195, 260]$ | `4102779 / 5000000` | `0.82055580` | $< \sqrt{17}/5$ |
| `11` | $[260, 330]$ | `811493 / 1000000` | `0.81149300` | $< \sqrt{17}/5$ |
| `12` | $[330, 405]$ | `7954431 / 10000000` | `0.79544310` | $< \sqrt{2/\pi}$ |
| `13` | $[405, 480]$ | `1550423 / 2000000` | `0.77521150` | $< \sqrt{2/\pi}$ |
| `14` | $[480, 560]$ | `752323 / 1000000` | `0.75232300` | $< \sqrt{2/\pi}$ |
| `15` | $[560, 636]$ | `7250941 / 10000000` | `0.72509410` | $< \sqrt{2/\pi}$ |

Every row `Row00.lean`..`Row15.lean` is checked in-kernel in Lean 4 via `decide +kernel` (`Grothe/Chaos/Fourth/SOSCheck.lean`) and linked to the analytic theorems of `Grothe/Chaos/Fourth/MainResult.lean` via `Grothe/Chaos/Fourth/SOSSound.lean`, `Grothe/Chaos/Fourth/SOSSlabs.lean`, and `Grothe/Chaos/Fourth/ComplexTransfer.lean`.
