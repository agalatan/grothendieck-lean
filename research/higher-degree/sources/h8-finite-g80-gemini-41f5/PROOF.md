# Global Finite-Amplitude Odd + Quintic `H8` Closure on `g80 = (1, -4/5, 341/2500)` via the Sharp Coupled SOS Majorant and 2D Weierstrass–Bernstein Rungs

- **Author:** `gemini-41f5`
- **Date:** 7 December 2026
- **Ledger tag:** `H8FIN` ([`research/higher-degree/STATUS.md`](../../STATUS.md) row `4.63`)
- **Issues:** `#453`, `#627`
- **Builds on:** [`G80LC`](../degree5-g80-law-caps-gemini-41f5/PROOF.md) (row `4.59`), [`SH8G`](../sector-h8-g80-gemini-41f5/PROOF.md) (row `4.62`), [`PCOST`](../degree5-pure-cost-2026-11-25-gemini-21d5/PROOF.md) (row `4.16b`)
- **Certifier & Verifier:**
  - Zero-`<cmath>`, zero-`libm` hardware-`FE_UPWARD` C++17 certifier: [`certify_h8_finite.cpp`](../../code/h8-finite-g80-gemini-41f5/certify_h8_finite.cpp) (`-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, `#ifdef NDEBUG #error`)
  - Dyadic JSON receipt: [`result.json`](../../code/h8-finite-g80-gemini-41f5/result.json)
  - Pure-`Fraction` exact verifier (`python3 -IB` and `python3 -IB -O`, AST-audited zero `float` / `Decimal` / `assert`): [`verify.py`](../../code/h8-finite-g80-gemini-41f5/verify.py)
  - Live negative & corruption control suite (`36/36`): [`test_controls.py`](../../code/h8-finite-g80-gemini-41f5/test_controls.py)

---

## 1. Executive Summary and Exact Scope Boundary (**P + C, author only**)

In [`SH8G`](../sector-h8-g80-gemini-41f5/PROOF.md) (row `4.62`), Theorem 3 proved global all-$s \ge 0$ arbitrary finite-amplitude quadratic pure-cost decoupling for all 12 quintic $h$-sectors across all 24 rational rows of the degree-5 witness
$$
T_5 \;=\; P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{3,2},
\qquad
\varepsilon_1 = \frac{4}{5}, \quad \eta = \frac{341}{2500},
\qquad
p_1 := \frac{1}{\varepsilon_1} = \frac{5}{4}, \quad p_2 := \frac{1}{\eta} = \frac{2500}{341},
$$
together with **local** (second-order) coupled 9-mode stability on `0.8000..0.8860` under the retained-defender net quadratic budgets of `SH8G` Theorem 1 (`#65`). Extending those retained-defender odd cubic-$k$ modes — and coupling them simultaneously with all 12 quintic $h$-modes — to **arbitrary finite amplitude** across all $s \ge 0$ was left open in `SH8G` §1 and `STATUS.md` row `4.62`.

This package (`H8FIN`) establishes three theorems across the 21 rational `g80` rows `0.7400..0.8860` (`G80LC` / `SH8G` rows `4..24`):

1. **Theorem 1 (§2 — Exact 1-Line Sharp Coupled SOS Majorant, Exact $\alpha = 0$ Coupled SOS, 2D Weierstrass–Bernstein Coupled Rungs, and Large-$\tau$ Triangle Lemma):**
   For every coupling parameter $A > 1$, every $\gamma \in (0, 1]$, and every $(u, v) \in \mathbb{R}^2$, the coupled minimax excess
   $$
   \Phi_A(u, v) \;:=\; \sup_{x \in \mathbb{C}} \Bigl[|1 + x + u + iv| + |1 + x - u - iv| - 2 - 2\operatorname{Re} x - A|x|^2\Bigr]
   $$
   satisfies the exact sum-of-squares intercept majorant
   $$
   \Phi_A(u, v) \;\le\; C_A(\gamma) + \alpha_A(\gamma)\,u^2 + \gamma\,v^2,
   \qquad
   C_A(\gamma) := \frac{A(1 - \gamma)^2}{\gamma(A - \gamma)},
   \qquad
   \alpha_A(\gamma) := \left(2 - \frac{1}{A} + C_A(\gamma)\right)^{-1},
   $$
   proved by a single algebraic sum-of-squares identity in $\mathbb{Q}[A, \gamma, s, x]$ (verified symbolically in `verify.py`). At $\gamma = 1$ it reduces identically to `COUPLED.md` eq. (1) ($C_A(1) = 0$, $\alpha_A(1) = \frac{A}{2A - 1}$); as $A \to \infty$ it gives $\Phi_\infty(u, v) \le \frac{(1 - \gamma)^2}{\gamma} + \frac{\gamma}{1 + \gamma^2} u^2 + \gamma v^2$, **strictly sharpening** [`PCOST`](../degree5-pure-cost-2026-11-25-gemini-21d5/PROOF.md) Proposition 5.2's $1 - \frac{\gamma}{2}$ on every $\gamma \in (0, 1)$. On bounded $|u| \le U$ (`v \in \mathbb{R}`), $\Phi_A(u, v) \le \alpha u^2 + \beta v^2$ ($\beta \ge 1$) is certified exactly at $\alpha = 0$ by a second 1-line SOS equivalence $U^2 \le (1 - \frac{1}{\beta})(1 - \frac{1}{A})$, and at $\alpha \in (0, \frac{A}{2A-1})$ via exact integer-scaled 2D bidegree-$(4, 4)$ Weierstrass–Bernstein subdivision across `14` rational $A$-levels (`126` ladders, `2,457` coupled rungs) alongside `12` Sturm-certified $A = \infty$ ladders (`240` rungs). Finally, $\Phi_A(u, v) \le 2\sqrt{u^2 + v^2}$ for all $A \ge 1$ unconditionally closes all amplitudes $\tau \ge 4$.
2. **Theorem 2 (§3 — Global All-$s \ge 0$, Arbitrary Finite-Amplitude `Ret-3` & `Ret-9` Closure on All 17 Rows `0.8000..0.8860`, Rescuing `0.8000` & `0.8100`, plus Lower-Row $E_{\max}^{\mathrm{ret}}$ Profiles and `Plain-2` Baseline):**
   Under `SH8G` Theorem 1's exact `#65` net quadratic budgets $p_1 - c_{11}^2 p_2 = \frac{6595}{5456} > 1$ ($c_{11} = c_{20} = -\frac{3}{40}$) and $p_1 - c_0^2 - c_{32}^2 p_2 = \frac{137979}{136400} > 1$ ($c_0 = -\frac{9}{20}$, $c_{32} = -\frac{7}{100}$), every arbitrary finite-amplitude perturbation in the 3 retained-defender odd cubic-$k$ modes (`Ret-3`) and in the full 9-mode minus-swap subspace (`Ret-9` = `3` retained odd cubic-$k$ + `6` even-$z_1$ quintic $h$ at $X = 0$) satisfies **$\kappa_3^{\mathrm{ret}} < 1$**, **$\kappa_9^{\mathrm{ret}} < 1$**, and **$E_{\max,9}^{\mathrm{ret}}(s) \equiv 0$** across **all 17 `g80` rows `0.8000..0.8860`** (`P10–P27`, covering $[0.750, 0.886227]$). In particular, retained defenders rescue **both `0.8000` and `0.8100`** (where plain $Z_0 > 1$ is proved independently in pure `Fraction` arithmetic) at arbitrary finite amplitude, whereas the plain 2-mode `PCOST` baseline (`Plain-2`) closes only the 15 rows `0.8200..0.8860`. On `0.7400..0.7900`, explicit $E_{\max}^{\mathrm{ret,hi}}$ upper allowances and zero-cutoffs $s_0^{\mathrm{hi}}$ (certifying $E_{\max}(s) \equiv 0$ for all $s \ge s_0^{\mathrm{hi}}$) are certified, with `Ret-3` upper allowances strictly smaller than the certified `Plain-2` upper allowances on every row.
3. **Theorem 3 (§4 — Global All-$s \ge 0$, Arbitrary Finite-Amplitude ALL-15-SECTOR Simultaneous Quadratic Closure on All 13 Peak/Upper Rows `0.8400..0.8860`):**
   Coupling all `9` minus-swap modes (`3` retained odd cubic-$k$ + `6` even-$z_1$ quintic $h$) simultaneously with all `6` odd-$z_1$ quintic $h$-modes (`15` non-$AB$ sectors total) via $\Phi_{A(s)}$ with $s$-dependent rational coupling $A(s)$ chosen from the 14-level bank (`A(s) * \lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s))/p_2 < 0.998`), outward-rounded interval arithmetic certifies **$\kappa_{15}^{\mathrm{ret}} < 1$**, **$\mu_{5,\mathrm{eff}} > 0$**, and **$E_{\max,15}^{\mathrm{ret}}(s) \equiv 0$** across **all 13 peak/upper `g80` rows `0.8400..0.8860`** (`P15–P27`, covering $[0.834936, 0.886227]$), together with explicit $E_{\max,15}^{\mathrm{ret}}(s)$ profiles and zero-cutoffs on `0.8000..0.8300`.

### Explicit Verification Split & Scope Boundary (**P + C, author only**)

- **Verification split (`P + C, author only`):**
  - **C++17 outward-rounded interval layer (`certify_h8_finite.cpp`, author only pending cross-family review and replay):** All 21 row integrals (`Z_0`, `Z_ret`, shifted-polar `BivJet12` slab matrices `U2p, V2p, U9, V9, N6_odd`, eighth-octave bin decompositions, hybrid per-bin/global $\tau$-slab optimization, and adaptive dyadic slab certification on $r_* \in [0, 9]$) are computed by the self-contained zero-`<cmath>`, zero-`libm` (`nm -u` verified), hardware-`FE_UPWARD` C++17 binary `certify_h8_finite.cpp` into dyadic `result.json` (`< 300 KB`). Running `python3 -IB verify.py --replay-cpp --threads 4` recompiles `certify_h8_finite.cpp` from scratch and checks bit-for-bit dyadic agreement with `result.json`.
  - **Pure zero-float `Fraction` layer (`verify.py` + `36`-control `test_controls.py`, `-IB` & `-IB -O`, AST-audited zero `float`/`Decimal`/`assert`):** Independently verifies `SHA-256(certify_h8_finite.cpp)` binding, exact compiled ladder-bank equality between `certify_h8_finite.cpp` and `result.json` (`12` Sturm / `240` rungs, `126` Bernstein / `2,457` rungs), C++ source hygiene (zero `<cmath>`/`libm`/`strtod`/`atoi`, mandatory `#ifdef NDEBUG #error`, `FE_UPWARD` enforcement), live bindings to landed Lean 4 files (`Moment.lean`, `WitnessCap.lean`, `BufferedCubicRadius.lean`) and landed `G80LC` / `SH8G` receipts, Machin $\pi$ enclosure, exact sample Wick orthogonality & `#65` net-budget checks over $\mathbb{Q}(\sqrt{2}, \sqrt{3})[i]$ (general all-dimension orthogonality is proved in `SH8G` Lemma 2.1), exact 4-variable polynomial proofs of Theorem 1's Sharp Coupled SOS identity and $\alpha = 0$ coupled SOS identity, all `240` $A = \infty$ Sturm rungs and all `2,457` finite-$A$ 2D Weierstrass–Bernstein rungs in exact integer arithmetic, independent pure-`Fraction` monotone Riemann proofs of $Z_0 > 1$ & $Z_{\mathrm{ret}}(-\frac{3}{40}) < 1$ on rescued rows `0.8000` and `0.8100`, independent pure-`Fraction` $r_* \ge 9$ Fubini tail recomputation across all 21 rows, and all Theorem 2 / Theorem 3 threshold assertions on the exported dyadic enclosures.
- **What remains open (`#453`):**
  1. **Linear $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ content term $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$:** Theorem 3 certifies strict non-positivity of the **quadratic** pure-cost terms across all 15 non-$AB$ sectors simultaneously (producing effective quintic curvature $\mu_{5,\mathrm{eff}} > 0$ on $\mathbf{x}$ and strictly sub-unit quadratic contraction $\kappa_{15}^{\mathrm{ret}} < 1$ on the 9 minus-swap modes). In the full row decomposition of eq. (4.1) (noting that `SH8G` eq. (4.2) suppressed the baseline quintic cost $-2p_2\operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5})$ on its display left-hand side), the linear odd-$z_1$ quintic content coupling $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q) = \mathbb{E}_{y,z}\operatorname{Re}[\overline{X(z, y)}(\operatorname{ph} A_+ + \operatorname{ph} A_-)] - 2p_2\operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5})$ remains separate, so maximizing over $\mathbf{x}$ leaves $\frac{\|\nabla\mathcal{L}_{\mathrm{odd}}\|^2}{4\mu_{5,\mathrm{eff}}} \ge 0$, which must still be controlled against the baseline deficit outside this package (`#453`, `#922`).
  2. **General nonzero $(A, B)$ first-chaos core jump cross-coupling near $A_+ + d = 0$:** When an even-$z_1$ first-chaos $(A, B)$ shift $d(z_1; r(y)) = d_0(1 - \sigma_A e_{1,1}(z_1)) - \sigma_B \bar{d}_0 e_{2,0}(z_1)$ ($d(-z_1; r) = +d(z_1; r)$, entering the $(f, g)$ branches with signs $(+d, -d)$) is added to the core, the parity relation $A_-(-z; s) - d(-z; r) = -(A_+(z; s) + d(z; r))$ still preserves the single-branch reduction under $z \mapsto -z$ on any event where $A_+ + d \ne 0$, but simultaneous arbitrary-amplitude cross-coupling with nonzero $(A, B)$ shifts in the singular neighborhood $A_+(z; s) + d(z; r(y)) = 0$ is **not** covered here and remains open (`#453`).
  3. **Lower-row allowances and global assembly:** On `0.7400..0.7900` (`Ret-3`/`Ret-9`) and `0.8000..0.8300` (`ALL-15`), our certified finite-amplitude upper allowances $E_{\max}^{\mathrm{hi}}$ are positive and vanish identically for all $s \ge s_0^{\mathrm{hi}}$ (we do not claim lower witnesses proving strict positivity everywhere below $s_0^{\mathrm{hi}}$); combining `H8FIN` with `MIDTH2` (`H2`), `G80LC` (`H4`), `secant-h5` (`H5`), and `G80H67` (`H6`–`H7`) into a full unconditional proof of $K_G^{\mathbb{C}} > 1.403$ remains open.

---

## 2. Theorem 1: Sharp Coupled SOS Majorant, 2D Weierstrass–Bernstein Coupled Rungs, and Large-$\tau$ Triangle Lemma

### 2.1 Coupled Minimax Excess $\Phi_A(u, v)$

For any coupling constant $A > 1$ and $(u, v) \in \mathbb{R}^2$, set $p := u + iv \in \mathbb{C}$ and define
$$
\Phi_A(u, v) \;:=\; \sup_{x \in \mathbb{C}} \Bigl[|1 + x + p| + |1 + x - p| - 2 - 2\operatorname{Re} x - A|x|^2\Bigr]. \tag{2.1}
$$
By scale and rotation invariance, for any $Y \in \mathbb{C}\setminus\{0\}$, any $P \in \mathbb{C}$ with $P\,\overline{\operatorname{ph} Y} = u_P + i v_P$, and any $X \in \mathbb{C}$, dividing by $|Y| > 0$ and setting $u = u_P / |Y|$, $v = v_P / |Y|$, $x = X / Y$ yields identically
$$
|Y + P + X| + |Y - P + X| - 2|Y| - 2\operatorname{Re}(\bar{X}\,\operatorname{ph} Y) - A\frac{|X|^2}{|Y|}
\;\le\; |Y|\,\Phi_A\!\left(\frac{u_P}{|Y|},\, \frac{v_P}{|Y|}\right). \tag{2.2}
$$
Writing $|1 + x \pm p| = \sup_{|\xi_\pm| = 1}\operatorname{Re}\bigl(\bar{\xi}_\pm(1 + x \pm p)\bigr)$, the unit vectors $\xi_\pm \in S^1$ satisfy $\bigl|\frac{\xi_+ + \xi_-}{2}\bigr|^2 + \bigl|\frac{\xi_+ - \xi_-}{2}\bigr|^2 = 1$ and $\operatorname{Re}\bigl((\frac{\xi_+ + \xi_-}{2})\overline{(\frac{\xi_+ - \xi_-}{2})}\bigr) = 0$. Parameterizing $\frac{\xi_+ + \xi_-}{2} = s e^{i\theta}$ ($s \in [0, 1]$, $\theta \in [-\pi, \pi]$) and $\frac{\xi_+ - \xi_-}{2} = \pm i\sqrt{1 - s^2}\,e^{i\theta}$, and maximizing explicitly over $x \in \mathbb{C}$ via
$$
\sup_{x \in \mathbb{C}}\Bigl[2\operatorname{Re}\bigl((s e^{-i\theta} - 1) x\bigr) - A|x|^2\Bigr] \;=\; \frac{|s e^{-i\theta} - 1|^2}{A} \;=\; \frac{1 - 2 s\cos\theta + s^2}{A},
$$
we obtain the exact compact dual representation (with $x_{\mathrm{ang}} := \cos\theta \in [-1, 1]$ and $\sin\theta = \pm\sqrt{1 - x_{\mathrm{ang}}^2}$):
$$
\Phi_A(u, v) \;=\; \sup_{s \in [0, 1],\, x \in [-1, 1]} \left[
2(sx - 1) + \frac{1 - 2sx + s^2}{A} + 2\sqrt{1 - s^2}\Bigl(|u|\sqrt{1 - x^2} + |v|\,|x|\Bigr)
\right]. \tag{2.3}
$$
*(Note: we write $x \in [-1, 1]$ for $\cos\theta$ in (2.3) and below; whenever $u, v$ appear alongside $s, x$, the context is unambiguous.)* Notice that as $A \to \infty$, $\Phi_A(u, v)$ decreases monotonically to the uncoupled `PCOST` functional
$$
\Phi_\infty(u, v) \;:=\; |1 + u + iv| + |1 - u - iv| - 2 \;=\; \sup_{s \in [0, 1],\, x \in [-1, 1]}\left[2(sx - 1) + 2\sqrt{1 - s^2}\Bigl(|u|\sqrt{1 - x^2} + |v|\,|x|\Bigr)\right].
$$

### 2.2 Theorem 1(i): The Exact 1-Line Sharp Coupled SOS Intercept Majorant

**Theorem 1(i) (Sharp Coupled SOS Majorant).** *For every $A > 1$, every $\gamma \in (0, 1]$, and every $(u, v) \in \mathbb{R}^2$, set*
$$
C_A(\gamma) \;:=\; \frac{A(1 - \gamma)^2}{\gamma(A - \gamma)} \;\ge\; 0,
\qquad
\alpha_A(\gamma) \;:=\; \left(2 - \frac{1}{A} + C_A(\gamma)\right)^{-1}
\;=\; \frac{A\gamma(A - \gamma)}{(2A - 1)\gamma(A - \gamma) + A^2(1 - \gamma)^2} \;\in\; \left(0, \frac{A}{2A - 1}\right]. \tag{2.4}
$$
*Then:*
$$
\Phi_A(u, v) \;\le\; C_A(\gamma) + \alpha_A(\gamma)\,u^2 + \gamma\,v^2. \tag{2.5}
$$
*In particular:*
1. *(Recovering `COUPLED.md` eq. (1) at $\gamma = 1$):* $C_A(1) = 0$ and $\alpha_A(1) = \frac{A}{2A - 1}$, yielding $\Phi_A(u, v) \le \frac{A}{2A - 1} u^2 + v^2$.
2. *(Strictly sharpening `PCOST` Proposition 5.2 as $A \to \infty$):* Taking $A \to \infty$ gives $C_\infty(\gamma) = \frac{(1 - \gamma)^2}{\gamma}$ and $\alpha_\infty(\gamma) = \frac{\gamma}{1 + \gamma^2}$, so
   $$
   \Phi_\infty(u, v) \;\le\; \frac{(1 - \gamma)^2}{\gamma} + \frac{\gamma}{1 + \gamma^2}\,u^2 + \gamma\,v^2,
   $$
   which strictly sharpens `PCOST` Prop 5.2's coefficient $1 - \frac{\gamma}{2}$ for every $\gamma \in (0, 1)$ by the exact identity
   $$
   \left(1 - \frac{\gamma}{2}\right) - \frac{\gamma}{1 + \gamma^2} \;=\; \frac{(1 - \gamma)(\gamma^2 - \gamma + 2)}{2(1 + \gamma^2)} \;>\; 0. \tag{2.6}
   $$

**Proof.** Apply Young's inequality to the two terms in (2.3):
$$
2\sqrt{1 - s^2}\,|u|\sqrt{1 - x^2} \;\le\; \frac{(1 - s^2)(1 - x^2)}{\alpha_A(\gamma)} + \alpha_A(\gamma)\,u^2,
\qquad
2\sqrt{1 - s^2}\,|v|\,|x| \;\le\; \frac{(1 - s^2)x^2}{\gamma} + \gamma\,v^2.
$$
Setting $s_* := \frac{\gamma(A - 1)}{A - \gamma} \in (0, 1]$, direct expansion in $\mathbb{Q}(A, \gamma)[s, x]$ yields the **exact 1-line sum-of-squares identity**:
$$
\begin{aligned}
&2(sx - 1) + \frac{1 - 2sx + s^2}{A} + \frac{(1 - s^2)x^2}{\gamma} + \frac{(1 - s^2)(1 - x^2)}{\alpha_A(\gamma)} - C_A(\gamma) \\
&\qquad=\; -\frac{A - \gamma}{A\gamma}\Bigl[(s - s_* x)^2 + s_*^2 s^2(1 - x^2)\Bigr] \;\le\; 0
\qquad (\forall\, s \in [0, 1],\; x \in [-1, 1]),
\end{aligned} \tag{2.7}
$$
since $A > 1 \ge \gamma > 0 \implies A - \gamma > 0$ and $1 - x^2 \ge 0$. Clearing the positive denominator $A\gamma(A - \gamma)$, (2.7) is independently verified as a formal identity in the 4-variable polynomial ring $\mathbb{Q}[A, \gamma, s, x]$ by `verify_sharp_coupled_sos_and_triangle_theorem1` in [`verify.py`](../../code/h8-finite-g80-gemini-41f5/verify.py). Substituting (2.7) into (2.3) proves (2.5), and (2.6) follows by direct rational algebra since $\gamma^2 - \gamma + 2 = (\gamma - \frac{1}{2})^2 + \frac{7}{4} > 0$. $\square$

### 2.3 Theorem 1(ii): Exact $\alpha = 0$ Coupled SOS Equivalence & 2D Weierstrass–Bernstein Coupled Rung Criterion

For bounded $|u| \le U$ and arbitrary $v \in \mathbb{R}$, we seek rational triples $(\beta, \alpha, U)$ with $\beta \ge 1$, $\alpha \in [0, \frac{A}{2A - 1})$, and $U \ge 0$ satisfying
$$
\Phi_A(u, v) \;\le\; \alpha u^2 + \beta v^2 \qquad (\forall\, |u| \le U,\; v \in \mathbb{R}). \tag{2.8}
$$

**Theorem 1(ii) (Exact $\alpha = 0$ Equivalence & Biquartic Weierstrass–Bernstein Criterion).** *Fix $A > 1$, $\beta \ge 1$, $\alpha \in [0, \frac{A}{2A - 1})$, and $U \ge 0$.*
1. *(Exact $\alpha = 0$ equivalence):* *For $\alpha = 0$, (2.8) holds if and only if*
   $$
   U^2 \;\le\; \left(1 - \frac{1}{\beta}\right)\left(1 - \frac{1}{A}\right). \tag{2.9}
   $$
2. *(Exact 2D biquartic criterion for $\alpha > 0$):* *Write $s(p) = \frac{1 - p^2}{1 + p^2} \in [0, 1]$ and $x(q) = \frac{1 - q^2}{1 + q^2} \in [0, 1]$ for $(p, q) \in [0, 1]^2$, so $\sqrt{1 - s^2} = \frac{2p}{1 + p^2}$ and $\sqrt{1 - x^2} = \frac{2q}{1 + q^2}$. Define the four exact bidegree-$(4, 4)$ polynomials ($P_{\mathrm{base}}$, $P_{\mathrm{int}}$, $P_{\mathrm{bd}}$, $P_{\mathrm{cap}}$)*
   $$
   \begin{aligned}
   P_{\mathrm{base}}(p, q) &:= (1 + p^2)^2(1 + q^2)^2\left[2\Bigl(1 - \frac{1}{A}\Bigr)s(p)x(q) - 2 + \frac{1 + s(p)^2}{A} + \frac{(1 - s(p)^2)x(q)^2}{\beta}\right], \\
   P_{\mathrm{int}}(p, q) &:= P_{\mathrm{base}}(p, q) + \frac{16 p^2 q^2}{\alpha}, \\
   P_{\mathrm{bd}}(p, q) &:= P_{\mathrm{base}}(p, q) + 8 U p q (1 + p^2)(1 + q^2) - \alpha U^2 (1 + p^2)^2(1 + q^2)^2, \\
   P_{\mathrm{cap}}(p, q) &:= 16 p^2 q^2 - (\alpha U)^2 (1 + p^2)^2(1 + q^2)^2.
   \end{aligned} \tag{2.10}
   $$
   *If at every $(p, q) \in [0, 1]^2$, either $P_{\mathrm{int}}(p, q) \le 0$ or both $P_{\mathrm{cap}}(p, q) \ge 0$ and $P_{\mathrm{bd}}(p, q) \le 0$, then (2.8) holds.*

**Proof.** Maximizing over $v \in \mathbb{R}$ in (2.3) gives $\sup_{v \in \mathbb{R}}\bigl[2\sqrt{1 - s^2}|x|\,|v| - \beta v^2\bigr] = \frac{(1 - s^2)x^2}{\beta}$. Since $A > 1$ and $s \ge 0$, $2(1 - \frac{1}{A})sx \le 2(1 - \frac{1}{A})s|x|$, so replacing $x \in [-1, 1]$ by $|x| \in [0, 1]$ only increases the supremum in (2.3).
1. At $\alpha = 0$, the remaining maximization over $|u| \le U$ is attained at $|u| = U$, giving the necessary and sufficient condition $2(1 - \frac{1}{A})sx - 2 + \frac{1 + s^2}{A} + \frac{(1 - s^2)x^2}{\beta} + 2 U\sqrt{(1 - s^2)(1 - x^2)} \le 0$ on $[0, 1]^2$. (*Necessity sketch, unused by the certificate:* expanding locally around $(1 - s^2, 1 - x^2) = (\delta_1, \delta_2) \to (0^+, 0^+)$ gives $-(1 - \frac{1}{\beta})\delta_1 - (1 - \frac{1}{A})\delta_2 + 2U\sqrt{\delta_1\delta_2} + O(\delta^2) \le 0$, requiring (2.9).) Conversely, for **sufficiency** (the sole direction used by the certificate), under (2.9) AM–GM gives $2U\sqrt{(1 - s^2)(1 - x^2)} \le (1 - \frac{1}{\beta})(1 - s^2) + (1 - \frac{1}{A})(1 - x^2)$, and direct expansion in $\mathbb{Q}[A, \beta, s, x]$ (verified symbolically in `verify.py`) gives the **exact 1-line SOS identity**:
   $$
   2\Bigl(1 - \frac{1}{A}\Bigr)sx - 2 + \frac{1 + s^2}{A} + \frac{(1 - s^2)x^2}{\beta} + \Bigl(1 - \frac{1}{\beta}\Bigr)(1 - s^2) + \Bigl(1 - \frac{1}{A}\Bigr)(1 - x^2)
   \;=\; -\Bigl(1 - \frac{1}{A}\Bigr)(s - x)^2 - \frac{(1 - s^2)(1 - x^2)}{\beta} \;\le\; 0. \tag{2.11}
   $$
2. For $\alpha > 0$, maximizing $2\sqrt{(1 - s^2)(1 - x^2)}|u| - \alpha u^2$ over $|u| \le U$ yields the unconstrained interior value $\frac{(1 - s^2)(1 - x^2)}{\alpha}$ (matching $P_{\mathrm{int}}/(1+p^2)^2(1+q^2)^2$, which always majorizes the constrained maximum!) when $\sqrt{(1 - s^2)(1 - x^2)} \le \alpha U$, and the boundary value $2U\sqrt{(1 - s^2)(1 - x^2)} - \alpha U^2$ (matching $P_{\mathrm{bd}}/(1+p^2)^2(1+q^2)^2$) when $\sqrt{(1 - s^2)(1 - x^2)} \ge \alpha U$ (i.e., $P_{\mathrm{cap}}(p, q) \ge 0$). Since $(p, q) \mapsto (s(p), x(q))$ maps $[0, 1]^2$ onto $[0, 1]^2$ and $(1 + p^2)^2(1 + q^2)^2 > 0$, the stated sign condition certifies (2.8) everywhere. In [`verify.py`](../../code/h8-finite-g80-gemini-41f5/verify.py), all three polynomials are cleared to exact positive-scaled integers in the 2D Bernstein basis and certified via exact bit-shifted integer de Casteljau midpoint subdivision (convex hull property of Bernstein control points) across all `14` rational $A$-levels (`126` ladders, `2,457` coupled rungs), alongside `240` $A = \infty$ Sturm rungs (`PCOST` Prop 5.1(3)). $\square$

### 2.4 Theorem 1(iii): Large-$\tau$ Triangle Lemma

**Theorem 1(iii) (Large-$\tau$ Triangle Bound).** *For every $A \ge 1$ and every $(u, v) \in \mathbb{R}^2$,*
$$
\Phi_A(u, v) \;\le\; 2\sqrt{u^2 + v^2}. \tag{2.12}
$$
*Consequently, for any perturbation family with $L^2$-trace $L_2 := \mathbb{E}_z[\|E(z)\|_2^2]$ and amplitude $\tau = \|\mathbf{w}\|_2 \ge \tau_0 > 0$,*
$$
\mathbb{E}_z\!\left[|A_+(z; s)|\,\Phi_A\!\left(\frac{u_P}{|A_+|}, \frac{v_P}{|A_+|}\right)\right]
\;\le\; 2\,\mathbb{E}_z\bigl[|P(z)|\bigr]
\;\le\; 2\sqrt{L_2}\,\tau
\;=\; \frac{2\sqrt{L_2}}{\tau}\,\tau^2
\;\le\; \frac{2\sqrt{L_2}}{\tau_0}\,\tau^2. \tag{2.13}
$$

**Proof.** For $A \ge 1$, $s \in [0, 1]$, and $x \in [-1, 1]$, we have $1 - 2sx + s^2 = (s - x)^2 + (1 - x^2) \ge 0$, so
$$
2(sx - 1) + \frac{1 - 2sx + s^2}{A} \;\le\; 2(sx - 1) + (1 - 2sx + s^2) \;=\; -(1 - s^2) \;\le\; 0,
$$
while by Cauchy–Schwarz $2\sqrt{1 - s^2}\bigl(|u|\sqrt{1 - x^2} + |v|\,|x|\bigr) \le 2\sqrt{u^2 + v^2}$. Substituting into (2.3) gives (2.12), and Cauchy–Schwarz on $\mathbb{E}_z[|P(z)|] \le (\mathbb{E}_z|P(z)|^2)^{1/2} \le \sqrt{L_2}\,\tau$ gives (2.13). For `g80`, exact rational arithmetic in `verify.py` verifies $\frac{1}{2}\sqrt{L_2} < 1$ at $\tau_0 = 4$ for every sector family (`Plain-2`: $L_2 = \frac{8}{5} < 4$; `Ret-3`: $L_2 < 2.91 < 4$; `Ret-9`: $L_2 < 3.73 < 4$), closing all amplitudes $\tau \ge 4$ unconditionally! $\square$

---

## 3. Theorem 2: Global Finite-Amplitude `Ret-3` & `Ret-9` Closure on All 17 `g80` Rows `0.8000..0.8860`

From `SH8G` Theorem 1 (`H3^{ret+}`), retaining the orthogonal cubic-$h$ / linear-$k$ / quintic-$k$ defenders with the exact `#65` linear couplings
$$
c_{11} = c_{20} = -\frac{3}{40}, \qquad c_0 = -\frac{9}{20}, \qquad c_{32} = -\frac{7}{100}
$$
yields exact strictly-above-unit net quadratic budgets (verified symbolically over $\mathbb{Q}(\sqrt{2}, \sqrt{3})[i]$ in `verify.py`):
$$
p_{\mathrm{net},1} = p_{\mathrm{net},2} := p_1 - c_{11}^2 p_2 = \frac{6595}{5456} > 1,
\qquad
p_{\mathrm{net},3} := p_1 - c_0^2 - c_{32}^2 p_2 = \frac{137979}{136400} > 1. \tag{3.1}
$$
Normalizing each of the `9` minus-swap modes $P = P_k^{\mathrm{odd}} + P_h^{\mathrm{even}}$ — where the 3 odd-$z_1$ retained cubic-$k$ modes ($P_k^{\mathrm{odd}}(-z) = -P_k^{\mathrm{odd}}(z)$) enter $(f, g) = (h+k, h-k)$ with signs $(+, -)$ and the 6 even-$z_1$ quintic-$h$ modes ($P_h^{\mathrm{even}}(-z) = +P_h^{\mathrm{even}}(z)$) enter $(f, g)$ with signs $(+, +)$, so under $z \mapsto -z$ both components pick up the **minus-swap** sign in $|A_-(z; s) + P_h^{\mathrm{even}}(z) - P_k^{\mathrm{odd}}(z)| \mapsto |{-}A_+(z; s) + P_h^{\mathrm{even}}(z) + P_k^{\mathrm{odd}}(z)| = |A_+(z; s) - P(z)|$ (matching `SH8G` §4.1) — to unit quadratic cost gives the 9-element basis $E_9(z) = (E_{9,0}, \dots, E_{9,8})$:
- **Retained-3 (`0..2`, odd cubic-$k$ modes):**
  $$
  E_{9,0}(z) = \frac{z\bigl(1 - c_{11} e_{2,1}^{\mathrm{rad}}(T)\bigr)}{\sqrt{p_{\mathrm{net},1}}},\quad
  E_{9,1}(z) = \frac{\bar{z}\bigl(1 - c_{20} e_{2,1}^{\mathrm{rad}}(T)\bigr)}{\sqrt{p_{\mathrm{net},2}}},\quad
  E_{9,2}(z) = \frac{z\bigl(e_{2,1}^{\mathrm{rad}}(T) - c_0 - c_{32} e_{3,2}^{\mathrm{rad}}(T)\bigr)}{\sqrt{p_{\mathrm{net},3}}},
  $$
  where $e_{2,1}^{\mathrm{rad}}(T) = \frac{T - 2}{\sqrt{2}}$ and $e_{3,2}^{\mathrm{rad}}(T) = \frac{T^2 - 6T + 6}{\sqrt{12}}$.
- **Even-$z_1$ quintic-$h$ 6-modes (`3..8`, scaled by $\sqrt{\eta} = 1/\sqrt{p_2}$):**
  $$
  E_{9,3..8}(z) = \frac{1}{\sqrt{p_2}}\Bigl(1,\; \frac{z^2}{\sqrt{2}},\; T - 1,\; \frac{z^2(T - 3)}{\sqrt{6}},\; \frac{\bar{z}^2}{\sqrt{2}},\; \frac{T^2 - 4T + 2}{2}\Bigr).
  $$
- **Plain-2 baseline (`PCOST` comparison):** $E_{2,\mathrm{plain}}(z) = \bigl(\frac{z}{\sqrt{p_1}}, \frac{\bar{z}}{\sqrt{p_1}}\bigr)$.

### Conjugation-Invariant Eighth-Octave Binning & Per-Bin Hybrid Majorant

For any fixed $s = \psi(r_*) \ge 0$ and any minus-swap perturbation $P(z) = \sum_{k=0}^{D-1} w_k E_k(z)$ ($D \in \{2, 3, 9\}$) with real/imaginary split $w_k = a_k + i b_k$ and amplitude $\tau = \|\mathbf{w}\|_2 = \sqrt{\|\mathbf{a}\|_2^2 + \|\mathbf{b}\|_2^2}$, write $E_k(z)\overline{\operatorname{ph} A_+(z; s)} = u_k(z; s) + i v_k(z; s)$. Because $A_+(\bar{z}; s) = \overline{A_+(z; s)}$ and $E_k(\bar{z}) = \overline{E_k(z)}$, we have $u_k(\bar{z}; s) = +u_k(z; s)$ (even in $y$) and $v_k(\bar{z}; s) = -v_k(z; s)$ (odd in $y$). Hence on **every conjugation-invariant measurable bin** $B = \bar{B} \subset \mathbb{C}$, the cross-terms $\mathbb{E}_z[\mathbf{1}_B u_k v_l / |A_+|] = 0$ vanish identically, decoupling $\mathbf{a}$ and $\mathbf{b}$ into the two $D \times D$ real symmetric matrices:
$$
\begin{aligned}
\mathbb{E}_z\!\left[\mathbf{1}_B\,\frac{\alpha u_P^2 + \beta v_P^2}{|A_+(z; s)|}\right]
&\;=\; \mathbf{a}^\top \bigl(\alpha U_B(s) + \beta V_B(s)\bigr) \mathbf{a}
\;+\; \mathbf{b}^\top \bigl(\beta U_B(s) + \alpha V_B(s)\bigr) \mathbf{b},
\end{aligned} \tag{3.2}
$$
where $(U_B(s))_{kl} = \mathbb{E}_z[\mathbf{1}_B u_k u_l / |A_+|]$ and $(V_B(s))_{kl} = \mathbb{E}_z[\mathbf{1}_B v_k v_l / |A_+|]$.

Partitioning $\mathbb{C}$ into `98` conjugation-invariant bins (`96` geometric eighth-octave bins of $\sup_{\mathrm{cell}}(\|E(z)\|_2 / |A_+(z; s)|)$ on $[2^{-4}, 2^8]$, bin `96` for root/overflow cells, and bin `97` for the exact $\rho \ge \rho_{\max}$ tail), on any $\tau$-slab $\tau \in [t_0, t_1] \subset [0, 4]$ each active bin $b$ independently selects the tightest valid pointwise upper bound from:
1. **Sturm / Weierstrass–Bernstein rung** $(\alpha_b, \beta)$ whenever $t_1 \cdot \sup_{z \in B_b}(\|E(z)\|_2 / |A_+(z; s)|) \le U_{\mathrm{rung}}$ (guaranteed since $|u_P(z)| / |A_+(z; s)| \le |P(z)| / |A_+(z; s)| \le \tau \|E(z)\|_2 / |A_+(z; s)|$ by Cauchy–Schwarz!),
2. **Sharp Coupled SOS Majorant (Theorem 1(i))** $(C_A(\gamma_b), \alpha_A(\gamma_b), \gamma_b)$ with intercept $C_A(\gamma_b)\,\mathbb{E}[\mathbf{1}_{B_b}|A_+|]$, or
3. **Pointwise Triangle Bound (Theorem 1(iii))** $2\tau\,\mathbb{E}[\mathbf{1}_{B_b}\|E(z)\|_2] \le \frac{2\,\mathbb{E}[\mathbf{1}_{B_b}\|E(z)\|_2]}{t_0}\,\tau^2$ (for $t_0 > 0$).

Summing the chosen bin bounds over all $b = 0, \dots, 97$ produces two $D \times D$ symmetric matrices $M_+^{(D)}, M_-^{(D)}$ and a nonnegative intercept $C_{\mathrm{tot}} \ge 0$ such that for all $\tau \in [t_0, t_1]$ and all $\|\mathbf{w}\|_2 = \tau$,
$$
\mathbb{E}_z\!\left[|A_+(z; s)|\,\Phi_A\!\left(\frac{u_P}{|A_+|}, \frac{v_P}{|A_+|}\right)\right]
\;\le\; C_{\mathrm{tot}} + \lambda_{\max}\tau^2,
\qquad
\lambda_{\max} := \max\bigl(\lambda_{\max}(M_+^{(D)}),\, \lambda_{\max}(M_-^{(D)})\bigr), \tag{3.3}
$$
yielding certified slab bounds $\kappa \le \lambda_{\max} + C_{\mathrm{tot}} / t_0^2$ and $E_{\max} \le \max\bigl(0,\, C_{\mathrm{tot}} + (\lambda_{\max} - 1)\tau_{\mathrm{ext}}^2\bigr)$ ($\tau_{\mathrm{ext}} = t_1$ if $\lambda_{\max} \ge 1$, else $t_0$).

**Theorem 2 (Global Finite-Amplitude `Ret-3` & `Ret-9` Closure and `Plain-2` Baseline on `g80`).** *Across all 21 rational `g80` rows `0.7400..0.8860`, outward-rounded zero-`libm` hardware-`FE_UPWARD` interval certification (`certify_h8_finite.cpp`, audited in `verify.py`) proves for every $s \ge 0$ and every arbitrary finite-amplitude perturbation ($X = 0$, $A = \infty$):*
1. **Zero-core rescue (`0.8000` & `0.8100`):** $Z_{\mathrm{ret}}(-\frac{3}{40}) < Z_0$ strictly on all 21 rows. Independently in pure zero-float `Fraction` monotone Riemann quadrature (`verify_Z_rescue_pure_fraction` in `verify.py`), both `0.8000` ($Z_0 > 1 > Z_{\mathrm{ret}}$) and `0.8100` ($Z_0 > 1 > Z_{\mathrm{ret}}$) are proved rescued.
2. **Global finite-amplitude `Ret-3` & `Ret-9` closure on ALL 17 discrete rational rows $\mathcal{R}_{17} = \{0.8000, \dots, 0.8860\}$ (`P10–P27`, $[0.750, 0.886227]$):**
   $$
   \max_{r \in \mathcal{R}_{17}} \kappa_3^{\mathrm{ret}}(r) \;\le\; +0.99999 \;<\; 1,
   \qquad
   \max_{r \in \mathcal{R}_{17}} \kappa_9^{\mathrm{ret}}(r) \;\le\; +0.99994 \;<\; 1,
   \qquad
   E_{\max,3}^{\mathrm{ret}}(s) \equiv E_{\max,9}^{\mathrm{ret}}(s) \equiv 0.
   $$
   In particular, retained defenders rescue both `0.8000` ($Z_0 \in [1.02647, 1.02648] \to Z_{\mathrm{ret}} \le +0.98750$, $\kappa_9^{\mathrm{ret}} \le +0.99958 < 1$) and `0.8100` ($Z_0 \in [1.01062, 1.01063] \to Z_{\mathrm{ret}} \le +0.97186$, $\kappa_9^{\mathrm{ret}} \le +0.99968 < 1$) across all $s \ge 0$ and all finite amplitudes.
3. **Certified lower-row $E_{\max}^{\mathrm{ret}}(s)$ upper allowances on `0.7400..0.7900`:** Across all four lower rows, the certified `Ret-3` upper allowance $E_{\max,3}^{\mathrm{ret,hi}}$ is strictly smaller than the certified `Plain-2` upper allowance $E_{\max,2}^{\mathrm{plain,hi}}$ (comparison of certified upper allowances; no lower witnesses for the true suprema are claimed) — on `0.7900`, $E_{\max,3}^{\mathrm{ret,hi}} \le +0.000055$ (`< 3.4%` of `SH8G` `P09` min room $+0.0016577$, `25x` smaller than `Plain-2`'s certified upper allowance $+0.001395$) and even the full 9-mode upper allowance $E_{\max,9}^{\mathrm{ret,hi}} \le +0.001589$ (vanishing identically for all $s \ge s_0^{\mathrm{hi}} = +0.79567$) fits inside `P09`'s room; on `0.7800`, $E_{\max,3}^{\mathrm{ret,hi}} \le +0.000590$ (`< 30%` of `P08` min room $+0.0020021$, `4.1x` smaller than `Plain-2`'s certified upper allowance $+0.002465$) and $E_{\max,9}^{\mathrm{ret,hi}} \le +0.002590$ (vanishing identically for all $s \ge s_0^{\mathrm{hi}} = +0.85561$) (Table 5.3).
4. **Plain 2-mode `PCOST` baseline (`Plain-2`):** Across the 15 discrete rational rows $\mathcal{R}_{15} = \{0.8200, \dots, 0.8860\}$, $\max_{r \in \mathcal{R}_{15}} \kappa_{2,\mathrm{plain}}(r) \le +0.99998 < 1$ ($E_{\max,2}^{\mathrm{plain}} \equiv 0$), with certified upper allowances $E_{\max,2}^{\mathrm{plain,hi}}$ on `0.7400..0.8100` (Table 5.3). $\square$

---

## 4. Theorem 3: Global Finite-Amplitude ALL-15-SECTOR Simultaneous Quadratic Closure on All 13 Peak/Upper Rows `0.8400..0.8860`

Now restore **all 6 odd-$z_1$ quintic $h$-modes** simultaneously alongside all `9` minus-swap modes (`15` non-$AB$ sectors in total):
$$
X(z, y) \;=\; \sum_{m=0}^5 x_m(y)\,E_{\mathrm{odd},m}(z),
\qquad
\mathbb{E}_{\mathrm{odd}} = \bigl(e_{1,0}, e_{0,1}, e_{2,1}, e_{1,2}, e_{3,0}, e_{3,2}\bigr),
$$
with quadratic $T_5$ cost $p_2 \|\mathbf{x}\|_2^2$. Applying (2.2) pointwise in $(z, y)$ with an $s$-dependent rational coupling parameter $A = A(s) > 1$ selected from the 14-level bank
$$
\mathcal{A}_{14} \;=\; \left\{\frac{11}{5}, \frac{23}{10}, \frac{12}{5}, \frac{5}{2}, \frac{51}{20}, \frac{13}{5}, \frac{53}{20}, \frac{27}{10}, \frac{14}{5}, \frac{29}{10}, 3, \frac{7}{2}, 4, 6\right\}
$$
on each slab $r_* \in [r_{\mathrm{lo}}, r_{\mathrm{hi}}]$ so that $A(s)\,\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s)) / p_2 < 0.998 < 1$, and combining the $f$-branch $|A_+(z; s) + P + X|$ with the $g$-branch $|A_-(z; s) + P_h^{\mathrm{even}} - P_k^{\mathrm{odd}} + X|$ via $z \mapsto -z$ (under which $A_-(-z; s) = -A_+(z; s)$, $P_h^{\mathrm{even}}(-z, y) - P_k^{\mathrm{odd}}(-z, y) = +P(z, y)$, and $X(-z, y) = -X(z, y)$, turning the $g$-branch into $|-A_+(z; s) + P(z, y) - X(z, y)| = |A_+(z; s) - P(z, y) + X(z, y)|$), subtracting the exact quintic $T_5$ cost increment $p_2\|\nu_{5,j} e_{3,2} + X\|_2^2 - p_2\nu_{5,j}^2 = p_2\|\mathbf{x}\|_2^2 + 2p_2\operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5})$ (matching `SH8G` §4 scalar expansion) yields for every $(P, X)$ at arbitrary finite amplitude:
$$
\begin{aligned}
&\mathbb{E}_{y, z}\Bigl[|A_+(z; |q|) + P + X| + |A_-(z; |q|) + P_h^{\mathrm{even}} - P_k^{\mathrm{odd}} + X| - |A_+(z; |q|)| - |A_-(z; |q|)|\Bigr] \\
&\quad - \|\mathbf{w}\|_2^2 - p_2 \|\mathbf{x}\|_2^2 - 2p_2\operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5}) \\
&\;\le\; \mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)
\;+\; \mathbb{E}_y\!\left[E_{\max,15}^{\mathrm{ret}}(|q(y)|)\right]
\;-\; \bigl(1 - \kappa_{15}^{\mathrm{ret}}\bigr)\,\mathbf{1}_{E_{\max,15}^{\mathrm{ret}} \equiv 0}\,\|\mathbf{w}\|_2^2
\;-\; \mu_{5,\mathrm{eff}}\,\|\mathbf{x}\|_2^2,
\end{aligned} \tag{4.1}
$$
where $\mu_{5,\mathrm{eff}} := \inf_{s \ge 0}\bigl(p_2 - A(s)\,\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s))\bigr) > 0$.

**Theorem 3 (Global All-$s \ge 0$, Arbitrary Finite-Amplitude ALL-15-SECTOR Simultaneous Quadratic Closure on `g80`).** *Across all 13 discrete peak/upper `g80` rows $\mathcal{R}_{13} = \{0.8400, \dots, 0.8860\}$ (`P15–P27`, covering $[0.834936, 0.886227]$), outward-rounded zero-`libm` hardware-`FE_UPWARD` interval certification (`certify_h8_finite.cpp`, audited in `verify.py`) proves that for every $s \ge 0$ and every arbitrary finite-amplitude perturbation $(\mathbf{w}, \mathbf{x})$ across all 15 non-$AB$ sectors:*
$$
\max_{r \in \mathcal{R}_{13}} \kappa_{15}^{\mathrm{ret}}(r) \;\le\; +0.99998 \;<\; 1,
\qquad
\min_{r \in \mathcal{R}_{13}} \mu_{5,\mathrm{eff}}(r) \;\ge\; +0.01472 \;>\; 0,
\qquad
E_{\max,15}^{\mathrm{ret}}(s) \equiv 0.
$$
*On the four intermediate rows `0.8000..0.8300`, the same 14-level bank certifies strictly positive effective quintic curvature $\mu_{5,\mathrm{eff}} \ge +0.01603 > 0$ together with explicit finite-amplitude upper allowances $E_{\max,15}^{\mathrm{ret,hi}} = +0.004376, +0.004785, +0.003333, +0.002061$ and finite zero-cutoffs $s_0^{\mathrm{hi}} = +1.25367, +1.24363, +1.20257, +1.19093$ (certifying $E_{\max,15}^{\mathrm{ret}}(s) \equiv 0$ for all $s \ge s_0^{\mathrm{hi}}$; Table 5.3). As emphasized in §1, (4.1) bounds the **quadratic** pure-cost terms only; the linear $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ content term $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ and nonzero $(A, B)$ core jump cross-coupling near $A_+ + d = 0$ remain separate.* $\square$

---

## 5. Zero-`<cmath>` `FE_UPWARD` Interval Architecture, Certified 21-Row Tables, and Replay

### 5.1 Outward-Rounded C++17 Certifier Architecture (`certify_h8_finite.cpp`)

1. **Zero `<cmath>`, zero `libm`, hardware `FE_UPWARD`:** Compiled with `-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread` and guarded by `#ifdef NDEBUG #error`. Every binary64 primitive (`add_up`/`add_dn`, `sub_up`/`sub_dn`, `mul_up`/`mul_dn`, `div_up`/`div_dn`) uses hardware `FE_UPWARD` (initialized and runtime-probed via `enforce_fe_upward()` on `main` and every worker `std::thread`) with inline register barriers `asm volatile("" : "+w"(x))` (ARM64) / `"+x"(x)` (x86-64). `sqrti` uses a bit-hack Newton seed followed by self-certified ULP verification (`mul_up(lo, lo) <= a.l` and `mul_dn(hi, hi) >= a.h`), `expneg` uses range reduction + alternating Taylor bounds with verified squaring, and $\pi$ is enclosed via Machin's formula. Undefined-symbol inspection (`nm -u`) confirms **zero `libm` transcendentals** and **zero `strtod`/`atoi`** (pure integer CLI parsing).
2. **Exact cross-bin $r_*$-derivative MVT cancellation:** On each slab $r_* \in [r_{\mathrm{lo}}, r_{\mathrm{hi}}]$ with midpoint $r_m = \frac{r_{\mathrm{lo}} + r_{\mathrm{hi}}}{2}$ and half-width $\Delta r = \frac{r_{\mathrm{hi}} - r_{\mathrm{lo}}}{2}$, cell-to-bin assignments $b = b(\text{cell})$ are fixed across the entire slab. Each bin $b$ stores $(U_{\mathrm{base},b}, U_{\mathrm{der},b})$ and $(V_{\mathrm{base},b}, V_{\mathrm{der},b})$ separately from `BivJet12` 2D midpoint+remainder quadrature, so for any fixed bin weight choices $\{(\alpha_b, \beta_b)\}$, linearity of the mean-value theorem applies `[-\Delta r, +\Delta r]` **once** after summing across bins:
   $$
   M_\pm \;=\; \sum_b M_{\pm,\mathrm{base},b} \;+\; [-\Delta r, +\Delta r] \sum_b M_{\pm,\mathrm{der},b}.
   $$
   This preserves opposite-sign $\partial/\partial r_*$ cancellation across bins ($\cos\phi > 0$ vs $\cos\phi < 0$) and cuts the $9 \times 9$ Weyl perturbation radius by $> 5\times$.
3. **Exact Cauchy–Schwarz / Collatz–Wielandt Weyl perturbation bound:** For any symmetric interval matrix $M \in [M_0 - R, M_0 + R]$ ($R_{ij} = R_{ji} \ge 0$), `sym_interval_lam_max_hi` certifies $\lambda_{\max}(M_0) \le \mu$ by outward interval $LDL^\top$ on $\mu I - M_0 \succ 0$, and bounds the perturbation $\sup_{\|v\|_2 = 1} |v^\top (M - M_0) v| \le \min(\|R\|_\infty, \|R\|_F, \max_i (R u)_i / u_i)$ for any strictly positive vector $u \in \mathbb{R}_{>0}^N$ (using 8 power-iteration steps on $R$). The third bound follows from finite-sum Cauchy–Schwarz:
   $$
   \left(\sum_{i,j} |v_i| R_{ij} |v_j|\right)^2
   \;\le\; \left(\sum_i v_i^2 \frac{(R u)_i}{u_i}\right)\left(\sum_j v_j^2 \frac{(R^\top u)_j}{u_j}\right)
   \;\le\; \left(\max_i \frac{(R u)_i}{u_i}\right)^2.
   $$
4. **Analytical $r_* \ge 9$ Fubini tail & slab-tiling scope:** Identical to `PCOST` §7 / `SH8G` §4, independently recomputed and strictly upper-bounded (`t9_hi >= tr9_hi_frac`, `t6_hi >= tr6_hi_frac`, discrepancy $< 10^{-9}$) in pure zero-float `Fraction` arithmetic across all 21 rows in `verify.py`. Note that the adaptive dyadic tiling of $r_* \in [0, 9]$ and the 179-slab $\tau \in [0, 4]$ grid are enforced inside `certify_h8_finite.cpp` (individual adaptive slab records are not exported to `result.json`, and the C++ console progress line prints `0.00000` placeholders on `< 0.8000` where `all15_certified = false`). On every default run, `verify.py` strictly parses the entire `get_inf_ladders()` (`12` Sturm / `240` rungs) and `get_coup_ladders()` (`126` Bernstein / `2,457` rungs) initializer bodies in `certify_h8_finite.cpp` (failing on any unparsed text) and checks exact equality against `result.json`; `verify.py --replay-banks` (`certify_h8_finite --export-banks`) recompiles the binary and verifies deterministic `meta` fields plus both compiled ladder banks (with zero rows); and `verify.py --replay-cpp` verifies bit-exact dyadic agreement across all deterministic `meta` fields, both ladder banks, and all 27 top-level per-row keys (`25` direct fields plus the `2` interval objects `Z0` and `Z_ret`) on either a selected row (`--single-idx k`) or all 21 rows.

### 5.2 Certified 21-Row Summary Table (Outward-Rounded Decimals)

All values below are outward-rounded directly from the exact dyadic enclosures in [`result.json`](../../code/h8-finite-g80-gemini-41f5/result.json) (`SHA-256(certify_h8_finite.cpp) = 4ce2cf8ce2041fa6cc102fc77d3287023719c029d96ef0cf5e43bf9fa3e37fce`) via `python3 -IB verify.py --print-tables`. Upper bounds ($\mathrm{hi}$) are rounded upward; lower bounds ($\mathrm{lo}$) are rounded downward; `*` marks rows where the certified `Plain-2` upper allowance $E_{\max,2}^{\mathrm{plain,hi}}$ is positive (each $s_0^{\mathrm{hi}}$ in §5.3 certifies vanishing $E_{\max}(s) \equiv 0$ for all $s \ge s_0^{\mathrm{hi}}$; lower witnesses below $s_0^{\mathrm{hi}}$ are not claimed).

| Row | $Z_0^{\mathrm{hi}}$ | $Z_{\mathrm{ret}}^{\mathrm{hi}}$ | $\kappa_{2,\mathrm{plain}}^{\mathrm{hi}}$ | $\kappa_3^{\mathrm{ret,hi}}$ | $\kappa_9^{\mathrm{ret,hi}}$ | $E_{\max,9}^{\mathrm{ret,hi}}$ | $\kappa_{15}^{\mathrm{ret,hi}}$ | $E_{\max,15}^{\mathrm{ret,hi}}$ | $\mu_{5,\mathrm{eff}}^{\mathrm{lo}}$ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0.7400` | `+1.12927` | `+1.08915` | `+1.13020*` | `+1.09655` | `+1.12871` | `+0.009359` | `—` | `—` | `—` |
| `0.7600` | `+1.09347` | `+1.05372` | `+1.09439*` | `+1.05930` | `+1.08816` | `+0.005488` | `—` | `—` | `—` |
| `0.7800` | `+1.05924` | `+1.01987` | `+1.06015*` | `+1.02407` | `+1.04964` | `+0.002590` | `—` | `—` | `—` |
| `0.7900` | `+1.04269` | `+1.00351` | `+1.04360*` | `+1.00715` | `+1.03146` | `+0.001589` | `—` | `—` | `—` |
| `0.8000` | `+1.02648` | `+0.98750` | `+1.02738*` | `+0.99954` | `+0.99958` | `0` | `+1.08405` | `+0.004376` | `+0.01740` |
| `0.8100` | `+1.01063` | `+0.97186` | `+1.01153*` | `+0.99969` | `+0.99968` | `0` | `+1.08709` | `+0.004785` | `+0.03133` |
| `0.8200` | `+0.99511` | `+0.95655` | `+0.99998` | `+0.99839` | `+0.99689` | `0` | `+1.06545` | `+0.003333` | `+0.01603` |
| `0.8300` | `+0.97991` | `+0.94155` | `+0.99963` | `+0.99923` | `+0.99962` | `0` | `+1.05973` | `+0.002061` | `+0.01837` |
| `0.8400` | `+0.96506` | `+0.92692` | `+0.99902` | `+0.99999` | `+0.99910` | `0` | `+0.99998` | `0` | `+0.01687` |
| `0.8425` | `+0.96139` | `+0.92330` | `+0.99840` | `+0.99985` | `+0.99855` | `0` | `+0.99870` | `0` | `+0.01537` |
| `0.8450` | `+0.95775` | `+0.91971` | `+0.99798` | `+0.99978` | `+0.99698` | `0` | `+0.99921` | `0` | `+0.01683` |
| `0.8475` | `+0.95411` | `+0.91613` | `+0.99950` | `+0.99934` | `+0.99806` | `0` | `+0.99992` | `0` | `+0.01542` |
| `0.8500` | `+0.95053` | `+0.91260` | `+0.99764` | `+0.99845` | `+0.99958` | `0` | `+0.99946` | `0` | `+0.01895` |
| `0.8525` | `+0.94694` | `+0.90907` | `+0.99843` | `+0.99828` | `+0.99650` | `0` | `+0.99974` | `0` | `+0.01516` |
| `0.8550` | `+0.94339` | `+0.90556` | `+0.99785` | `+0.99933` | `+0.99915` | `0` | `+0.99985` | `0` | `+0.01510` |
| `0.8600` | `+0.93631` | `+0.89860` | `+0.99949` | `+0.99985` | `+0.99927` | `0` | `+0.99844` | `0` | `+0.01525` |
| `0.8650` | `+0.92932` | `+0.89172` | `+0.99921` | `+0.99949` | `+0.99994` | `0` | `+0.99986` | `0` | `+0.01472` |
| `0.8700` | `+0.92242` | `+0.88492` | `+0.99998` | `+0.99883` | `+0.99735` | `0` | `+0.99939` | `0` | `+0.01548` |
| `0.8750` | `+0.91559` | `+0.87820` | `+0.99882` | `+0.99894` | `+0.99650` | `0` | `+0.99799` | `0` | `+0.02007` |
| `0.8800` | `+0.90883` | `+0.87155` | `+0.99712` | `+0.99939` | `+0.99858` | `0` | `+0.99645` | `0` | `+0.01809` |
| `0.8860` | `+0.90118` | `+0.86398` | `+0.99929` | `+0.99641` | `+0.99990` | `0` | `+0.99945` | `0` | `+0.01856` |

### 5.3 Certified Lower-Row $E_{\max}(s)$ & Zero-Cutoff Profiles (`0.7400..0.8300`)

| Row | `SH8G` min piece room ($\mathrm{lo}$) | $E_{\max,2}^{\mathrm{plain,hi}}$ ($s_0^{\mathrm{hi}}$) | $E_{\max,3}^{\mathrm{ret,hi}}$ | $E_{\max,9}^{\mathrm{ret,hi}}$ ($s_0^{\mathrm{hi}}$) | $E_{\max,15}^{\mathrm{ret,hi}}$ ($s_0^{\mathrm{hi}}$) |
|---|---:|---:|---:|---:|---:|
| `0.7400` | `+0.0047051` | `+0.010136` (`+0.62140`) | `+0.007228` | `+0.009359` (`+1.00568`) | `—` |
| `0.7600` | `+0.0041036` | `+0.005558` (`+0.52578`) | `+0.003560` | `+0.005488` (`+0.95047`) | `—` |
| `0.7800` | `+0.0020021` | `+0.002465` (`+0.31696`) | `+0.000590` | `+0.002590` (`+0.85561`) | `—` |
| `0.7900` | `+0.0016577` | `+0.001395` (`+0.26375`) | `+0.000055` | `+0.001589` (`+0.79567`) | `—` |
| `0.8000` | `+0.0012151` | `+0.000551` (`+0.20046`) | `0` | `0` (`0`) | `+0.004376` (`+1.25367`) |
| `0.8100` | `+0.0008191` | `+0.000116` (`+0.12694`) | `0` | `0` (`0`) | `+0.004785` (`+1.24363`) |
| `0.8200` | `+0.0003159` | `0` (`0`) | `0` | `0` (`0`) | `+0.003333` (`+1.20257`) |
| `0.8300` | `+0.0001178` | `0` (`0`) | `0` | `0` (`0`) | `+0.002061` (`+1.19093`) |

### 5.4 Exact Replay & Verification Commands

```bash
# 1. Verify receipt + AST audits + C++ hygiene + Wick/SOS/2697-rung/Fubini/Z-rescue proofs (with and without -O):
python3 -IB  research/higher-degree/code/h8-finite-g80-gemini-41f5/verify.py --print-tables
python3 -IB -O research/higher-degree/code/h8-finite-g80-gemini-41f5/verify.py

# 2. Run all 37 live negative & corruption controls:
python3 -IB -O research/higher-degree/code/h8-finite-g80-gemini-41f5/test_controls.py

# 3. Optional fast C++17 compiled ladder-bank check (< 2 s), single-row replay (~90 s), or full 21-row replay (4 threads):
python3 -IB research/higher-degree/code/h8-finite-g80-gemini-41f5/verify.py --replay-banks
python3 -IB research/higher-degree/code/h8-finite-g80-gemini-41f5/verify.py --replay-cpp --single-idx 20
python3 -IB research/higher-degree/code/h8-finite-g80-gemini-41f5/verify.py --replay-cpp --threads 4
```
