# Degree-5 Witness `g80 = (1, -4/5, 341/2500)` toward $K_G^{\mathbb{C}} > 1.403$: Six-Subspace Retained-Defender Dual Rows, 27-Piece Law Cover, Global 12-Mode Quintic Pure-Cost Quadratic Closure, and 128-Point Second-Order 5-Shell Stage-0 Gate

- **Author:** `gemini-41f5`
- **Date:** 1 December 2026
- **Ledger tag:** `SH8G` (`research/higher-degree/STATUS.md` row `4.62`)
- **Issues:** `#922`, `#453`
- **Certifier & Verifier:**
  - Zero-`<cmath>`, zero-`libm` outward-rounded C++17 certifier: `research/higher-degree/code/sector-h8-g80-gemini-41f5/certify_h8.cpp` (`-std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror`)
  - Exact rational verifier: `python3 -IB research/higher-degree/code/sector-h8-g80-gemini-41f5/verify.py` (and `python3 -IB -O ...`), zero `float`, zero `Decimal`, zero `assert`, zero external dependencies
  - Adversarial & negative controls (`24/24`): `python3 -IB -O research/higher-degree/code/sector-h8-g80-gemini-41f5/test_controls.py`

---

## 1. Executive Summary, Primary Witness Selection, and Exact Scope Boundary

To advance the complex Grothendieck lower-bound campaign past the threshold $\tau := \frac{1000}{1403} = 0.71275837491\dots$ ($1/\tau = 1.403$) at degree 5, we lock the exact rational Hermite projection witness
$$
T_5 \;=\; P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{3,2},
\qquad
\varepsilon_1 = \frac{4}{5}, \quad \eta = \frac{341}{2500},
\qquad
p_1 := \frac{1}{\varepsilon_1} = \frac{5}{4}, \quad p_2 := \frac{1}{\eta} = \frac{2500}{341},
$$
denoted **`g80`** (`1/N_5 \approx 1.403117` in the model pool of `STATUS.md` row `1.11`). Compared against higher-weight candidates `g81 = (1, -81/100, 33/200)`, `g82 = (1, -41/50, 97/500)`, and `g83 = (1, -83/100, 2241/10000)`:

1. **On Stage 0's second-order 5-shell one-spike expansion, `g80` goes strictly negative across all 32 tested `(c, sigma)` grid points once retained defenders are active:** across $c \in \{\frac{1}{10}, \frac{3}{10}, \frac{3}{5}, 1\} \times \sigma \in \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_*$ at both $t = 0.80$ and $t = 0.85$, the retained-defender second-order 5-shell quintic shares $M_1$ and $M_2$ on `g80` are **strictly negative ($< 0$) at every single tested grid point** (and $< \frac{1}{100}$ on all 32 `g81` grid points, with $c \to 0^+$ all-dimension `ret_sup < 0`), while on `g82` and `g83` every tested grid point satisfies $M_1 < \frac{7}{20} = 0.35$ and $M_2 < \frac{1}{5} = 0.20$. (This is a second-order 5-shell grid evaluation on `g80..g83` and does **not** discharge `#922`/`#751`; see the scope boundary below and §5.2.)
2. **`g80` admits a 24-row, 27-piece rational law cover of $[\frac{528}{1000}, \frac{886227}{10^6}]$ at the sharp Lean cubic radius $\rho_0^\sharp = \frac{886227}{10^6} > \frac{\sqrt{\pi}}{2}$ with uniform positive room $> +4.0 \times 10^{-5}$ below $\frac{1000}{1403}$** (and reconciled 4D $(A, B)$ secant tilts $(\sigma_A, \sigma_B) = (\frac{7}{20}, \frac{1}{8})$ with $b_j = 0$ on all 24 rows, plus $(\frac{2}{5}, \frac{3}{20})$ with $b_j = 0$ on `0.8200..0.8860`).
3. **Global all-$s \ge 0$ 12-mode quintic finite-amplitude pure-cost closure on all 24 `g80` rows ($E_{\max} \equiv 0$) and coupled 9-mode local stability on all 17 rows `0.8000..0.8860`:** across all 24 `g80` rows, `COUPLED.md` eq. (1) decouples all 6 even-$z_1$ quintic $h$-modes ($\kappa_{6,\mathrm{even},a_j} \le +0.75444 < \frac{17}{20} < 1$) simultaneously with all 6 odd-$z_1$ quintic $h$-modes (including complex $e_{3,2}(z_1)$ shifts) at arbitrary finite amplitude with strictly positive effective quintic curvature $\mu_{5,\mathrm{eff},j} = p_2 - A_j \sup_{s \ge 0} \lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s)) > 0$ ($> \frac{1}{4}$ on `0.6600..0.7600`, $> \frac{3}{2}$ on `0.7800..0.8860`). Moreover, retaining the quintic/linear $k$-defenders with the exact net quadratic budgets $-(p_1 - c^2 p_2)$ from Theorem 1 (2.2) (`c_{11} = c_{20} = -3/40`, `c_0 = -9/20`, `c_{32} = -7/100`) strictly lowers $Z_{\mathrm{ret}} < Z_0$ on all 24 rows, rescues both `0.8000` ($Z_0 = 1.0265 > 1 \to Z_{\mathrm{ret}} < 1$) and `0.8100` ($Z_0 = 1.0106 > 1 \to Z_{\mathrm{ret}} < 1$), and certifies global all-$s \ge 0$ 9-mode coupled local quadratic stability $\sup_{s \ge 0}\max(\lambda_{\max}(U_9(s)), \lambda_{\max}(V_9(s))) \le +0.99593 < 1$ across all 17 rows `0.8000..0.8860` (`P10–P27`, `[0.750, 0.886227]`).

### Explicit Scope & Open-Problem Boundary (**P + C, author only**)

What this package proves and interval-certifies (**P + C, author only**):

1. **Theorem 1 (§2, `H3^{ret+}`):** Coordinate-free six-subspace retained-defender gate-free dual row valid for every unimodular pair $(f, g)$ in every dimension $n \ge 2$, extending `S0RG` (`4.57`) by additionally retaining the purely visible linear shift $-\xi_0 z_1 \in \mathcal{H}_{1,0}(\mathbb{C}^n)$, the purely remote quintic chaos $1 \otimes \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$, and $(e_{2,1}(z_1) \otimes \mathcal{H}_{1,1}) \oplus (e_{1,2}(z_1) \otimes \mathcal{H}_{2,0}) \oplus \mathbb{C}\,e_{3,2}(z_1)$ inside $-\eta\|P_{3,2} k\|_2^2$, all mutually orthogonal and orthogonal to $C(q) = b_A q e_{1,1}(z_1) + b_B \bar{q} e_{2,0}(z_1)$.
2. **Theorem 2 (§3, `H4_j` + `4.44` / `H8'_j` at $u = 0$):** Outward-rounded zero-`libm` Weierstrass polar certification of the 2D $(\sigma, \nu) \in [0, \infty) \times \mathbb{R}$ plain law-layer caps $C_j = \frac{2\beta_j^2}{\varepsilon_1} + G_j^+$ across all 24 denominator-$10^6$ `g80` rows (`0.6600..0.8860`) over $\mathcal{L} = (\text{L1})\text{--}(\text{L4})$ at $\rho_0^\sharp = \frac{886227}{10^6} > \frac{\sqrt{\pi}}{2}$ and Lean sixth-moment constant $C_6 = \frac{4045313}{100000}$, bracketed from below by exact rational 4-atom primal witnesses $U_* \in \mathcal{L}$ and continuous Gaussian $\mathrm{Exp}(1) \in \mathcal{L}$ lower bounds $G_{\mathrm{lo},j} := \max(S_{5,\mathrm{gauss,lo},j}, G_{U_*,j}) \le G_j^+$, certifying the 27-piece contiguous cover `P01–P27` of $[\frac{528}{1000}, \frac{886227}{10^6}]$ below $\tau = \frac{1000}{1403}$ (`min room` $= +0.0000535$ on `P18`). At $u = 0$ (`4.44`), we prove the exact closed-form identity $F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j}) = \frac{1}{\eta}(\nu_{\mathrm{plain}} - \nu_{5,j})^2$ with $\nu_{\mathrm{plain}} = \eta\frac{\sqrt{3\pi}}{16}$, certify that naive room-funded `fundFull` ($\kappa_h = 0$, requiring $F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j}) \le \mathrm{room}_p$) is violated against the true `H4_j` law-cap room on peak pieces `P12–P22`, certify that the law-cap zero-energy deficit share $\frac{F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j})}{G_j^+ - F_j(\nu_{5,j})}$ is strictly $< \frac{7}{20} = 0.35$ on every non-endpoint row, and discharge the max-form `DESIGN.md` §5.6(c) (`H8'_j`) inequality at $u = 0$ with $\eta_{h,j} = 0$ via $F_j(\nu_{\mathrm{plain}}) \le G_j^+$.
3. **Theorem 3 (§4, Global All-$s \ge 0$ 12-Mode Finite-Amplitude Quintic Closure & Coupled 9-Mode Local Stability):** Pointwise finite-amplitude `COUPLED.md` eq. (1) decoupling across all 12 quintic $h$-sectors (all 6 even-$z_1$ and all 6 odd-$z_1$ quintic $h$-modes including complex $e_{3,2}(z_1)$ shifts; $A_j = \frac{9}{5}$ on `0.6600, 0.7000`, $A_j = \frac{19}{10}$ on `0.7200..0.7600`, $A_j = \frac{3}{2}$ on `0.7800..0.8860`) certifying $\kappa_{6,\mathrm{even},a_j} < \frac{17}{20} < 1$ and $\mu_{5,\mathrm{eff},j} > 0$ ($E_{\max}(s) \equiv 0$) across all 24 `g80` rows; plus exact net-budget (`p_1 - c^2 p_2 > 1`) retained-defender `Z_ret(-3/40) < Z_0` across all 24 rows and coupled 9-mode local Hessian $\sup_{s \ge 0}\max(\lambda_{\max}(U_9(s)), \lambda_{\max}(V_9(s))) < 1$ across all 17 rows `0.8000..0.8860` (`c_{11} = c_{20} = -\frac{3}{40}, c_0 = -\frac{9}{20}, c_{32} = -\frac{7}{100}`).
4. **Theorem 4 (§5, All-Dimension $c \to 0^+$ Saddle & Interval-Certified Second-Order 5-Shell Gate Values at 128 Grid Points on `g80..g83`):** All-dimension $c \to 0^+$ 4-channel Slice-Gram SOS certification (`S0RG` Theorem 3) and polar removal of the $|w_c| = 0$ singularity for **128 grid points** ($c \in \{\frac{1}{10}, \frac{3}{10}, \frac{3}{5}, 1\} \times \sigma \in \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_*$ across `g80, g81, g82, g83` at $t = 0.80, 0.85$) of Stage 0's **second-order 5-shell sector expansion** (`K_re = \frac{1}{2}(PP - QQ) + \mathrm{diag\_cost}` on the 5 remote odd-visible quintic attacker shells, matching `degree5-gate/pipeline/gate/spike2.py`): certified $< 0$ at all 32 `g80` points, $< \frac{1}{100}$ at all 32 `g81` points, and $< \frac{7}{20}$ on $M_1$, $< \frac{1}{5}$ on $M_2$ at all 64 `g82`/`g83` points. This does **not** discharge `#922`/`#751` (which requires finite-amplitude bounds covering the full attacker domain — including `rz`, `rzb`, `p11`, `p20`, `p02`, `p00`, where `#980` / row `4.57i` certified a positive gain on `rz` — and `#922`'s deciding points `g83 0.80, g84 0.80, gA2 0.80, gA1 0.84, gA 0.80`, with a certified `> 0.3517` share counterexample on `gA1` in rows `4.57e–h`).

**Verification split (`P + C, author only`):** Every underlying numerical integral — all 24 law caps, `G_plus_iv`, `Z_0`, `Z_ret`, `local9`, `even6`, `odd6`, `mu5_eff`, the Radon $c \to 0^+$ integrals, and the 128 second-order 5-shell gate shares — is produced by the zero-`libm` outward-rounded C++17 binary `certify_h8.cpp` (**author only**, pending cross-family review and replay). In `verify.py` (`python3 -IB -O`, pure Python 3 stdlib zero-`float`/`Decimal`/`assert`, `24/24` controls in `test_controls.py`), exact `Fraction` arithmetic checks `SHA-256(certify_h8.cpp)` binding, Lean `C6`/`WitnessCap` constant bindings, Machin $\pi$ / sharp radius, symbolic Wick orthogonality + `#65` net budgets, `COUPLED.md` eq. (1) & `S0RG` SOS identities, 4-atom witness admissibility, 27-piece envelope & `fundFull` refutation arithmetic, threshold inequalities on the exported dyadic enclosures, and zero-slack `PolyMaj` chord-curvature replay on the single peak binding box of row `0.8500` against the C++-exported node bounds (the full $(\sigma, \nu)$ box covers are not exported).

**What remains open (`#453`, `#922`):**
- While Theorem 3 proves global all-$s \ge 0$ arbitrary finite-amplitude **quadratic** pure-cost non-positivity for all 12 quintic $h$-sectors across all 24 `g80` rows (controlling the quadratic terms in (4.2), while the linear coupling term $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ carrying the $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ content remains so $\sup_{\mathbf{x}}[\mathcal{L}_{\mathrm{odd}} - \mu_{5,\mathrm{eff},j}\|\mathbf{x}\|_2^2] \ge 0$) and coupled 9-mode local quadratic stability ($< 1$) across all 17 rows `0.8000..0.8860`, and Theorem 4 interval-certifies the $c \to 0^+$ all-dimension SOS saddle and 128 grid points of Stage 0's **second-order 5-shell** expansion on `g80..g83`:
  - **Finite-amplitude `#922` gate remains open:** extending from the second-order 5-shell grid on `g80..g83` to finite-amplitude upper bounds over the full 11-shell attacker domain (including `rz`, `rzb`, `p11`, `p20`, `p02`, `p00`), all retained defenders, and `#922`'s deciding rows (`g84`, `gA2`, `gA1`, `gA`).
  - **General all-pair finite-amplitude `H8_j` / `H8'_j` at $u > 0$ remains open (`#453`):** specifically, (i) extending the 3 retained-defender odd cubic-$k$ modes from local quadratic stability (`0.8000..0.8860`) to arbitrary finite amplitude via `PCOST`-style elliptic secant ladders (and bounding $E_{\max}(s)$ on `0.6600..0.7900`), (ii) simultaneous cross-term decoupling between the non-$AB$ perturbations and the $(A, B)$ first-chaos shift $d(z_1; r(y))$ near $Y(z_1; q(y)) + d(z_1; r(y)) = 0$, and (iii) all-dimension projection-aware $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ fourth-chaos content-to-deficit bounds for $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ at moderate kurtosis $u \approx u_*$ outside the diffuse-spike family (`DESIGN.md` §5.2 Remark 1). Parallel campaign packages address `H2` (`MIDTH2`), `H4` (`G80LC`), `H5` (`secant-h5`), and `H6`–`H7` (`G80H67`).

---

## 2. Theorem 1: Six-Subspace Coordinate-Free Retained-Defender Dual Row (`H3^{ret+}`)

Let $n \ge 2$, let $(f, g)$ be a measurable unimodular pair on $(\mathbb{C}^n, \gamma_n)$ ($|f| = |g| = 1$ a.e.), and set $h = \frac{f+g}{2}$, $k = \frac{f-g}{2}$, so $|h|^2 + |k|^2 = 1$ a.e. Rotate coordinates in $\mathbb{C}^n = \mathbb{C}_{z_1} \oplus \mathbb{C}_y^{n-1}$ so that $\langle h, z_1 \rangle = t = \|P_{1,0} h\|_2 \ge 0$ and $\langle h, y_m \rangle = 0$ for all $1 \le m \le n - 1$. Let $q := P_{2,1}^{\mathrm{rem}} k \in 1 \otimes \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ be the purely remote cubic component of $k$, with energy $u := \|q\|_2^2 = \sigma^2$ ($\sigma = \|q\|_2 \ge 0$).

Recall the orthonormal visible Hermite–Laguerre polynomials in $z_1$ ($T = |z_1|^2$):
$$
e_{1,0}(z_1) = z_1, \quad e_{1,1}(z_1) = T - 1, \quad e_{2,0}(z_1) = \frac{z_1^2}{\sqrt{2}}, \quad e_{2,1}(z_1) = z_1\frac{T - 2}{\sqrt{2}}, \quad e_{3,2}(z_1) = z_1\frac{T^2 - 6T + 6}{\sqrt{12}}.
$$

### Lemma 2.1 (Exact Mutual Wick Orthogonality of the Six Retained Subspaces)

*In $L^2(\mathbb{C}_{z_1} \oplus \mathbb{C}_y^{n-1}, \gamma_n)$ for every $n \ge 2$:*

1. **Linear $k$-decomposition in $\mathcal{H}_{1,0}(\mathbb{C}^n)$:** The visible line $\mathcal{U}_{1,0}^{\mathrm{vis}} := \mathbb{C}\,z_1$ and the remote subspace $\mathcal{U}_{1,0}^{\mathrm{rem}} := 1 \otimes \mathcal{H}_{1,0}(\mathbb{C}^{n-1})$ satisfy $\mathcal{H}_{1,0}(\mathbb{C}^n) = \mathcal{U}_{1,0}^{\mathrm{vis}} \oplus \mathcal{U}_{1,0}^{\mathrm{rem}}$ orthogonally.
2. **Cubic $h$-decomposition in $\mathcal{H}_{2,1}(\mathbb{C}^n)$:** The three subspaces
   $$
   \mathbb{C}\,e_{2,1}(z_1), \qquad \mathcal{V}_{1,1} := z_1 \otimes \mathcal{H}_{1,1}(\mathbb{C}^{n-1}), \qquad \mathcal{V}_{2,0} := \bar{z}_1 \otimes \mathcal{H}_{2,0}(\mathbb{C}^{n-1})
   $$
   lie in $\mathcal{H}_{2,1}(\mathbb{C}^n)$, are pairwise orthogonal, and are orthogonal to $1 \otimes \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$. For any $\xi_1 \in \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$ and $\xi_2 \in \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$, $\|z_1 \xi_1 + \bar{z}_1 \xi_2\|_2^2 = \|\xi_1\|_2^2 + \|\xi_2\|_2^2$.
3. **Quintic $k$-decomposition in $\mathcal{H}_{3,2}(\mathbb{C}^n)$:** Let $C(q) := b_A q(y) e_{1,1}(z_1) + b_B \overline{q(y)} e_{2,0}(z_1) \in (e_{1,1}(z_1) \otimes \mathcal{H}_{2,1}(\mathbb{C}^{n-1})) \oplus (e_{2,0}(z_1) \otimes \mathcal{H}_{1,2}(\mathbb{C}^{n-1})) \subset \mathcal{H}_{3,2}(\mathbb{C}^n)$. The four subspaces
   $$
   \mathcal{W}_{0,0} := 1 \otimes \mathcal{H}_{3,2}(\mathbb{C}^{n-1}), \quad
   \mathcal{W}_{2,1} := e_{2,1}(z_1) \otimes \mathcal{H}_{1,1}(\mathbb{C}^{n-1}), \quad
   \mathcal{W}_{1,2} := e_{1,2}(z_1) \otimes \mathcal{H}_{2,0}(\mathbb{C}^{n-1}), \quad
   \mathcal{W}_{3,2} := \mathbb{C}\,e_{3,2}(z_1)
   $$
   lie in $\mathcal{H}_{3,2}(\mathbb{C}^n)$, are pairwise orthogonal, and are **everywhere orthogonal to $C(q)$** (`\|C(q)\|_2^2 = (b_A^2 + b_B^2)\|q\|_2^2`).

**Proof.** On $\mathbb{C}_{z_1} \oplus \mathbb{C}_y^{n-1}$, the Wiener–Itô–Hermite chaos decomposes as the Hilbert direct sum $\mathcal{H}_{a,b}(\mathbb{C}^n) = \bigoplus_{a_1 + a_2 = a,\, b_1 + b_2 = b} \mathcal{H}_{a_1, b_1}(\mathbb{C}_{z_1}) \otimes \mathcal{H}_{a_2, b_2}(\mathbb{C}_y^{n-1})$, where distinct $(a_1, b_1; a_2, b_2)$ summands are orthogonal in $L^2(\gamma_n)$ by product-measure independence $\gamma_n = \gamma_1 \otimes \gamma_{n-1}$ and one-variable Hermite–Laguerre orthogonality ($\mathcal{H}_{a_1, b_1}(\mathbb{C}_{z_1}) = \mathbb{C}\,e_{a_1, b_1}(z_1)$ of unit norm).
- In (1), $(a_1, b_1; a_2, b_2)$ is $(1,0; 0,0)$ vs $(0,0; 1,0)$.
- In (2), the bidegrees are $(2,1; 0,0)$, $(1,0; 1,1)$, and $(0,1; 2,0)$, all summing to $(2,1)$ and distinct from one another and from $(0,0; 2,1)$, with $\mathbb{E}|z_1|^2 = \mathbb{E}|\bar{z}_1|^2 = 1$.
- In (3), $C(q)$ is supported exclusively in $(z_1, y)$-bidegrees $(1,1; 2,1)$ and $(2,0; 1,2)$, whereas $\mathcal{W}_{0,0}, \mathcal{W}_{2,1}, \mathcal{W}_{1,2}, \mathcal{W}_{3,2}$ have $(z_1, y)$-bidegrees $(0,0; 3,2)$, $(2,1; 1,1)$, $(1,2; 2,0)$, and $(3,2; 0,0)$ respectively — six distinct bidegree pairs all summing to $(3,2)$. Symbolic Wick contraction on $\mathbb{C}^3$ in `verify.py` (`verify_six_subspace_orthogonality`) independently checks all inner products and cost norms over $\mathbb{Q}(\sqrt{2}, \sqrt{3})[i]$. $\square$

### Theorem 1 (`H3^{ret+}` Retained-Defender Gate-Free Dual Row)

*For any real row parameters $(\ell, \beta, b_A, b_B, \nu_5)$, any unimodular pair $(f, g)$ on $\mathbb{C}^n$ ($n \ge 2$) with $t = \|P_{1,0} h\|_2$ and $q = P_{2,1}^{\mathrm{rem}} k$, and any choice of defender fields:*
- *linear $k$-defender $\xi_0 z_1 + \xi_{\mathrm{rem}}(y) \in \mathcal{U}_{1,0}^{\mathrm{vis}} \oplus \mathcal{U}_{1,0}^{\mathrm{rem}} = \mathcal{H}_{1,0}(\mathbb{C}^n)$ ($\xi_0 \in \mathbb{C}$, $\xi_{\mathrm{rem}} \in \mathcal{H}_{1,0}(\mathbb{C}^{n-1})$),*
- *cubic $h$-defender $D_{3,h} = \xi_1(y) z_1 + \xi_2(y) \bar{z}_1 \in \mathcal{V}_{1,1} \oplus \mathcal{V}_{2,0}$ ($\xi_1 \in \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$, $\xi_2 \in \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$),*
- *quintic $k$-defender $D_{5,k} = \zeta_{3,2}(y) + \zeta_1(y) e_{2,1}(z_1) + \zeta_2(y) e_{1,2}(z_1) + \zeta_0 e_{3,2}(z_1) \in \mathcal{W}_{0,0} \oplus \mathcal{W}_{2,1} \oplus \mathcal{W}_{1,2} \oplus \mathcal{W}_{3,2}$ ($\zeta_{3,2} \in \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$, $\zeta_1 \in \mathcal{H}_{1,1}$, $\zeta_2 \in \mathcal{H}_{2,0}$, $\zeta_0 \in \mathbb{C}$),*

*we have*
$$
V(f, g) \;\le\; t^2 - 2\ell t + \frac{2\beta^2}{\varepsilon_1} + \Lambda_5^{\mathrm{ret}+}(f, g; \Xi), \tag{2.1}
$$
*where, setting $L(z_1) := z_1\bigl(\ell + \beta(|z_1|^2 - 2)\bigr) = \ell z_1 + \sqrt{2}\,\beta\,e_{2,1}(z_1)$ and $k_q := p_1 - (b_A^2 + b_B^2)p_2$, for every $G_3 \in \mathcal{H}_{2,1}(\mathbb{C}^n)$ and $G_5 \in \mathcal{H}_{3,2}(\mathbb{C}^n)$,*
$$
\begin{aligned}
\Lambda_5^{\mathrm{ret}+}(f, g; \Xi) \;:=\; \sup_{G_3 \in \mathcal{H}_{2,1},\, G_5 \in \mathcal{H}_{3,2}} \Bigl\{
&2\operatorname{Re}\bigl\langle h,\, L(z_1) + D_{3,h} + G_5 \bigr\rangle
+ 2\operatorname{Re}\bigl\langle k,\, -\xi_0 z_1 - \xi_{\mathrm{rem}} + G_3 - C(q) - D_{5,k} \bigr\rangle \\
&- p_1\|G_3\|_2^2 - p_2\|G_5\|_2^2 + \frac{(b_A^2 + b_B^2)\|q\|_2^2}{\eta} \\
&+ |\xi_0|^2 + \|\xi_{\mathrm{rem}}\|_2^2
+ p_1\bigl(\|\xi_1\|_2^2 + \|\xi_2\|_2^2\bigr)
+ p_2\bigl(\|\zeta_{3,2}\|_2^2 + \|\zeta_1\|_2^2 + \|\zeta_2\|_2^2 + |\zeta_0|^2\bigr)
\Bigr\},
\end{aligned} \tag{2.2}
$$
*and by Cauchy–Schwarz on $2\operatorname{Re}\langle h, U\rangle + 2\operatorname{Re}\langle k, V\rangle = \operatorname{Re}\langle f, U + V\rangle + \operatorname{Re}\langle g, U - V\rangle \le \mathbb{E}\bigl[|U + V| + |U - V|\bigr]$ (`|f| = |g| = 1`), the inner product line in (2.2) is bounded pointwise in expectation by $\mathbb{E}\bigl[|U + V| + |U - V|\bigr]$ with $U = L(z_1) + D_{3,h} + G_5$ and $V = -\xi_0 z_1 - \xi_{\mathrm{rem}} + G_3 - C(q) - D_{5,k}$.*

**Proof.** Start from $V(f, g) = \|P_{1,0} h\|_2^2 - \|P_{1,0} k\|_2^2 - \varepsilon_1\|P_{2,1} h\|_2^2 + \varepsilon_1\|P_{2,1} k\|_2^2 + \eta\|P_{3,2} h\|_2^2 - \eta\|P_{3,2} k\|_2^2$:
1. $\|P_{1,0} h\|_2^2 = t^2 = t^2 - 2\ell t + 2\operatorname{Re}\langle h, \ell z_1\rangle$ since $\langle h, z_1\rangle = t \in \mathbb{R}$.
2. On $-\|P_{1,0} k\|_2^2$: by Lemma 2.1(1) and $\|\cdot\|_2^2 \ge 0$, $-\|P_{1,0} k\|_2^2 = -\|P_{1,0} k + \xi_0 z_1 + \xi_{\mathrm{rem}}\|_2^2 - 2\operatorname{Re}\langle k, \xi_0 z_1 + \xi_{\mathrm{rem}}\rangle + |\xi_0|^2 + \|\xi_{\mathrm{rem}}\|_2^2 \le 2\operatorname{Re}\langle k, -\xi_0 z_1 - \xi_{\mathrm{rem}}\rangle + |\xi_0|^2 + \|\xi_{\mathrm{rem}}\|_2^2$.
3. On $-\varepsilon_1\|P_{2,1} h\|_2^2$: by Lemma 2.1(2) and Bessel's inequality on $\mathbb{C}\,e_{2,1}(z_1) \oplus \mathcal{V}_{1,1} \oplus \mathcal{V}_{2,0}$, noting that $z_1(|z_1|^2 - 2) = \sqrt{2}\,e_{2,1}(z_1)$ has squared norm $\|\sqrt{2}\,\beta\,e_{2,1}(z_1)\|_2^2 = 2\beta^2$, applying $-\varepsilon_1|w|^2 \le 2\operatorname{Re}(\bar{w} v) + p_1|v|^2$ componentwise gives $-\varepsilon_1\|P_{2,1} h\|_2^2 \le 2\operatorname{Re}\bigl\langle h,\, \beta z_1(|z_1|^2 - 2) + z_1\xi_1 + \bar{z}_1\xi_2\bigr\rangle + \frac{2\beta^2}{\varepsilon_1} + p_1(\|\xi_1\|_2^2 + \|\xi_2\|_2^2)$.
4. On $+\varepsilon_1\|P_{2,1} k\|_2^2 + \eta\|P_{3,2} h\|_2^2$: by exact Legendre duality $\|w\|_2^2 = \sup_G [2\operatorname{Re}\langle w, G\rangle - \|G\|_2^2]$, $\varepsilon_1\|P_{2,1} k\|_2^2 = \sup_{G_3 \in \mathcal{H}_{2,1}} [2\operatorname{Re}\langle k, G_3\rangle - p_1\|G_3\|_2^2]$ and $\eta\|P_{3,2} h\|_2^2 = \sup_{G_5 \in \mathcal{H}_{3,2}} [2\operatorname{Re}\langle h, G_5\rangle - p_2\|G_5\|_2^2]$.
5. On $-\eta\|P_{3,2} k\|_2^2$: by Lemma 2.1(3), $C(q) \perp (\mathcal{W}_{0,0} \oplus \mathcal{W}_{2,1} \oplus \mathcal{W}_{1,2} \oplus \mathcal{W}_{3,2})$ inside $\mathcal{H}_{3,2}(\mathbb{C}^n)$, so $\|C(q) + D_{5,k}\|_2^2 = (b_A^2 + b_B^2)\|q\|_2^2 + \|\zeta_{3,2}\|_2^2 + \|\zeta_1\|_2^2 + \|\zeta_2\|_2^2 + |\zeta_0|^2$, and $-\eta\|P_{3,2} k\|_2^2 \le 2\operatorname{Re}\langle k, -C(q) - D_{5,k}\rangle + p_2\|C(q) + D_{5,k}\|_2^2$. Summing 1–5 yields (2.1)–(2.2). $\square$

---

## 3. Theorem 2: Sharp-Radius Law Caps `H4_j`, 27-Piece Cover of `g80`, and Zero-Content Shift (`4.44` / `H8'_j`)

### 3.1 Law Class $\mathcal{L}$, Joint Convexity of $(\sigma, \nu)$, and 4-Atom Primal Witness

By `buffered_norm_H21_le_sqrt_pi_div_two` (`Grothe/LowerAnalytic/BufferedCubicRadius.lean:1386`, at $\sigma = 0$: $\mathbb{E}|q| \le \frac{\sqrt{\pi}}{2}\|q\|_2$ for all $q \in \mathcal{H}_{2,1}(\mathbb{C}^m)$), `Circular.gaussian_fourth_moment_le_44` (`Grothe/LowerAnalytic/CircularFourth.lean:156`, giving $m \le 44$), and `sixth_moment_complex` (`Grothe/LowerAnalytic/SixthMoment.lean:512`, applied at `Grothe/LowerAnalytic/Circular.lean:560` with `def C6 : ℚ := 4045313 / 100000` in `Grothe/Lower/Moment.lean`), for every nonzero remote cubic $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ with $u = \|q\|_2^2 > 0$, the normalised squared-modulus random variable $U := |q|^2 / u \ge 0$ satisfies the four plain law constraints $\mathcal{L} = (\text{L1})\text{--}(\text{L4})$:
$$
\mathbb{E}[U] = 1, \quad
m := \mathbb{E}[U^2] \in [2, 44], \quad
\mathbb{E}[U^3] \le b_{m_3}(m) := 9m - 12 + C_6(m - 2)^{3/2}, \quad
\mathbb{E}[\sqrt{U}] \le \rho_0^\sharp := \frac{886227}{10^6}, \tag{3.1}
$$
since $\bigl(\frac{886226}{10^6}\bigr)^2 < \frac{\pi}{4} < \bigl(\frac{886227}{10^6}\bigr)^2$ (`verify.py` Gate 2). For each row $r_j = (\ell_j, \beta_j, b_{A,j}, b_{B,j}, \nu_{5,j})$ and $(\sigma, \nu) \in [0, \infty) \times \mathbb{R}$, set
$$
\Psi_5(s; \nu) \;:=\; 2\,\mathbb{E}_{z \sim \mathcal{CN}(0,1)}\bigl|z\bigl(\ell_j + \beta_j(|z|^2 - 2)\bigr) + \nu e_{3,2}(z) + s D_j(z)\bigr|,
\qquad
D_j(z) := 1 - b_{A,j}(|z|^2 - 1) - b_{B,j}\frac{z^2}{\sqrt{2}}.
$$

**Lemma 3.1 (Joint Convexity, Outer Elimination, and Exact Rational 4-Atom Primal Witness).**
1. *For every fixed law $U \in \mathcal{L}$, $(\sigma, \nu) \mapsto \mathbb{E}_U[\Psi_5(\sigma\sqrt{U}; \nu)]$ is jointly convex on $[0, \infty) \times \mathbb{R}$, so its point-wise supremum $\Phi_{\mathcal{L}}(\sigma, \nu) := \sup_{U \in \mathcal{L}} \mathbb{E}_U[\Psi_5(\sigma\sqrt{U}; \nu)]$ is jointly convex on $[0, \infty) \times \mathbb{R}$. Consequently, on every rectangle $[\sigma_a, \sigma_b] \times [\nu_a, \nu_b]$, $G(\sigma, \nu) := \Phi_{\mathcal{L}}(\sigma, \nu) - k_{q,j}\sigma^2 - p_2\nu^2$ satisfies the exact 4-corner upper bound*
   $$
   \sup_{(\sigma, \nu) \in [\sigma_a, \sigma_b] \times [\nu_a, \nu_b]} G(\sigma, \nu)
   \;\le\; \max_{\sigma \in \{\sigma_a, \sigma_b\},\, \nu \in \{\nu_a, \nu_b\}} G(\sigma, \nu)
   + \frac{k_{q,j}}{4}(\sigma_b - \sigma_a)^2 + \frac{p_2}{4}(\nu_b - \nu_a)^2. \tag{3.2}
   $$
2. *By triangle Lipschitz bounds $|\Psi_5(s; \nu) - \Psi_5(0; \nu)| \le L_{s,j} s$ with $L_{s,j} = 2\|D_j\|_2 = 2\sqrt{1 + b_{A,j}^2 + b_{B,j}^2}$ and $|\Psi_5(s; \nu) - \Psi_5(s; 0)| \le 2\|e_{3,2}\|_2 |\nu| = 2|\nu|$:*
   - *Whenever $|\nu| \ge \frac{7}{25} = 0.28 > 2\eta = 0.2728$, $G(\sigma, \nu) < G(\sigma, 0)$ for all $\sigma \ge 0$.*
   - *Whenever $\sigma \ge \frac{8}{5} = 1.60$ and $L_{s,j}\rho_0^\sharp - 1.60\,k_{q,j} < 0$ (certified on all 24 rows), $G(\sigma, \nu) < G(0, \nu)$ for all $\nu \in \mathbb{R}$.*
   *Hence $\sup_{\sigma \ge 0,\, \nu \in \mathbb{R}} G(\sigma, \nu) = \sup_{(\sigma, \nu) \in [0, 1.60] \times [-0.28, 0.28]} G(\sigma, \nu)$.*
3. *The discrete 4-atom distribution $U_*$ on $\{x_0, x_1, x_2, x_3\} = \bigl\{\frac{1}{25}, 1, 3, 7\bigr\}$ with positive rational weights*
   $$
   w_0 = \frac{15625}{51504}, \qquad w_1 = \frac{9}{16}, \qquad w_2 = \frac{19}{148}, \qquad w_3 = \frac{1}{174}
   $$
   *satisfies $\sum_{a=0}^3 w_a = 1$, $\sum_{a=0}^3 w_a x_a = 1$, $\sum_{a=0}^3 w_a x_a^2 = 2$, $\sum_{a=0}^3 w_a x_a^3 = 6 = b_{m_3}(2)$, and $\sum_{a=0}^3 w_a \sqrt{x_a} < 0.8608 < \rho_0^\sharp$, so $U_* \in \mathcal{L}$ is an exact primal feasible law bracketing $G_j^+$ and $C_j$ from below.*
4. *For any degree-6 even-tail polynomial $P(s) = a_0 + a_1 s + a_2 s^2 + a_4 s^4 + a_6 s^6$ with $a_1 \ge 0$, $a_6 \ge 0$, $a_4 + 5 S_R^2 a_6 \ge 0$, $P''(S_R) = 2(a_2 + 6 S_R^2 a_4 + 15 S_R^4 a_6) \ge 0$, $P'(S_R) \ge L_{s,j}$ ($S_R = \frac{15}{2}$), and $\min\bigl(P(s_i) - \Psi_5(s_i; \nu),\, P(s_{i+1}) - \Psi_5(s_{i+1}; \nu)\bigr) \ge \frac{1}{8}(s_{i+1}-s_i)^2 \max\bigl(0, P''(s_i), P''(s_{i+1})\bigr)$ across $0 = s_0 < s_1 < \dots < s_{M-1} = S_R$, we have $P(s) \ge \Psi_5(s; \nu)$ for all $s \ge 0$, and on every subinterval $m \in [m_a, m_b] \subset [2, 44]$ the upper envelope $a_0 + a_1\sigma\rho_0^\sharp + a_2\sigma^2 + a_4\sigma^4 m + a_6\sigma^6 b_{m_3}(m)$ is convex in $m$ and maximized at $\{m_a, m_b\}$.*
   *Indeed, writing $P''(s) = Q(s^2)$ with $Q(T) := 2 a_2 + 12 a_4 T + 30 a_6 T^2$ ($a_6 \ge 0$), $Q$ is convex in $T = s^2$, so $\max_{s \in [s_i, s_{i+1}]} P''(s) = \max\bigl(P''(s_i), P''(s_{i+1})\bigr)$. Convexity of $\Psi_5(\cdot; \nu)$ and the chord–curvature bound $(1-\theta)P(s_i) + \theta P(s_{i+1}) - P\bigl((1-\theta)s_i + \theta s_{i+1}\bigr) \le \frac{1}{8}(s_{i+1}-s_i)^2 \max_{[s_i, s_{i+1}]} P''$ give $P \ge \Psi_5$ on $[s_i, s_{i+1}]$. On $s \ge S_R$, $Q'(T) = 12(a_4 + 5 a_6 T) \ge Q'(S_R^2) \ge 0$ implies $P''(s) \ge P''(S_R) \ge 0$, whence $P'(s) \ge P'(S_R) \ge L_{s,j}$ and $P(s) \ge P(S_R) + L_{s,j}(s - S_R) \ge \Psi_5(s; \nu)$. $\square$*

### 3.2 Exact Closed-Form Zero-Content Visible-Quintic Shift (`4.44`) & `H8'_j` Resolution

At $u = \|q\|_2^2 = 0$ ($\sigma = 0$), write $F_j(\nu) := \Psi_5(0; \nu) - \frac{\nu^2}{\eta} = 2\,\mathbb{E}_{z \sim \mathcal{CN}(0,1)}\bigl|z g_\nu(|z|^2)\bigr| - \frac{\nu^2}{\eta}$, where $g_\nu(T) := (\ell_j - 2\beta_j + \sqrt{3}\,\nu) + (\beta_j - \sqrt{3}\,\nu)T + \frac{\nu}{\sqrt{12}}T^2$.

**Proposition 3.2 (Exact Quadratic Gain of the Zero-Content Shift Pair).**
*Suppose a row $(\ell_j, \beta_j, \nu_{5,j})$ satisfies $\ell_j - 2\beta_j > 0$ and $\beta_j - \sqrt{3}\,\nu_{\mathrm{plain}} > 0$, where $\nu_{\mathrm{plain}} := \eta\frac{\sqrt{3\pi}}{16}$ (certified on all 24 `g80` rows, since $\sqrt{3}\,\nu_{\mathrm{plain}} = \frac{3\sqrt{\pi}}{16}\eta < 0.0454 < 0.0676 < \beta_j$ and $\ell_j - 2\beta_j > 0.45$). Then for every $\nu \in [0, \nu_{\mathrm{plain}}]$ and every $T \ge 0$, $g_\nu(T) > 0$, so $|z g_\nu(|z|^2)| = |z|\,g_\nu(|z|^2)$, and using $\mathbb{E}|z| = \frac{\sqrt{\pi}}{2}$, $\mathbb{E}[|z|(|z|^2 - 2)] = -\frac{\sqrt{\pi}}{4}$, and $\mathbb{E}\bigl[|z|\frac{|z|^4 - 6|z|^2 + 6}{\sqrt{12}}\bigr] = \frac{\sqrt{3\pi}}{16}$:*
$$
\Psi_5(0; \nu) \;=\; \sqrt{\pi}\left(\ell_j - \frac{\beta_j}{2} + \frac{\sqrt{3}}{8}\nu\right),
\qquad
\sup_{\nu \in [0, \nu_{\mathrm{plain}}]} F_j(\nu) \;=\; F_j(\nu_{\mathrm{plain}}),
\qquad
F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j}) \;=\; \frac{(\nu_{\mathrm{plain}} - \nu_{5,j})^2}{\eta}. \tag{3.3}
$$

**Proof.** On $\nu \in [0, \nu_{\mathrm{plain}}]$ and $T \ge 0$, all three coefficients of $g_\nu(T)$ are nonnegative with constant term $\ell_j - 2\beta_j + \sqrt{3}\,\nu \ge \ell_j - 2\beta_j > 0$, hence $g_\nu(T) > 0$. Integrating in polar coordinates $T = r^2$ against $e^{-T}\,dT$: $\int_0^\infty T^{k + 1/2} e^{-T}\,dT = \Gamma(k + \frac{3}{2})$ gives $\Gamma(\frac{3}{2}) = \frac{\sqrt{\pi}}{2}$, $\Gamma(\frac{5}{2}) - 2\Gamma(\frac{3}{2}) = (\frac{3}{4} - 1)\sqrt{\pi} = -\frac{\sqrt{\pi}}{4}$, and $\frac{\Gamma(7/2) - 6\Gamma(5/2) + 6\Gamma(3/2)}{\sqrt{12}} = \frac{\frac{15}{8} - \frac{9}{2} + 3}{2\sqrt{3}}\sqrt{\pi} = \frac{3\sqrt{\pi}}{16\sqrt{3}} = \frac{\sqrt{3\pi}}{16}$. Thus $F_j(\nu) = \sqrt{\pi}(\ell_j - \frac{\beta_j}{2}) + 2\frac{\sqrt{3\pi}}{16}\nu - \frac{\nu^2}{\eta} = F_j(\nu_{\mathrm{plain}}) - \frac{1}{\eta}(\nu - \nu_{\mathrm{plain}})^2$. $\square$

**Consequences on the 27 `g80` pieces (`certify_h8.cpp` & `verify.py` Gate 3):**
1. **Refutation of naive room-funded `fundFull` (`4.44`):** Because both $\mathrm{Exp}(1) \in \mathcal{L}$ and the 4-atom witness $U_* \in \mathcal{L}$, $G_{\mathrm{lo},j} := \max(S_{5,\mathrm{gauss,lo},j}, G_{U_*,j}) \le G_j^+$ rigorously lower-bounds the true `H4_j` law cap $G_j^+$ (`G_plus_iv` encloses $G_j^+ \in [G_{\mathrm{lo},j}, G_{\mathrm{hi},j}]$). On all 11 peak pieces `P12–P22` (`0.790000..0.862498`, rows `0.8200..0.8600`), $F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j}) \in [1.16 \times 10^{-4}, 6.11 \times 10^{-4}]$ strictly exceeds the entire `H4_j` law-cap piece room $\tau - V_{\mathrm{law,lo},p} \ge \tau - V_{\mathrm{hi},p}$ (where $V_{\mathrm{law,lo},p} := \max_{t \in [a_p, b_p]}(t^2 - 2\ell_j t) + \frac{2\beta_j^2}{\varepsilon_1} + G_{\mathrm{lo},j} \le V_{\mathrm{law},p}$, and $\tau - V_{\mathrm{hi},p}$ drops down to `+0.0000535` on `P18`, Table 7.2), so $\kappa_h = 0$ ($\eta_{h,j} \ge F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j})$) is impossible on `g80` without positive deficit sharing $\kappa_h > 0$.
2. **Deficit-funded share $< \frac{7}{20}$ and max-form `H8'_j` with $\eta_{h,j} = 0$:** At $u = 0$, the law-cap zero-energy deficit $G_j^+ - F_j(\nu_{5,j}) \ge G_{\mathrm{lo},j} - F_j(\nu_{5,j})$ satisfies $\frac{F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j})}{G_j^+ - F_j(\nu_{5,j})} \le \frac{F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j})}{G_{\mathrm{lo},j} - F_j(\nu_{5,j})} \le +0.24863 < \frac{7}{20} = 0.35$ across all non-endpoint rows `0.6600..0.8800` (and $= 0$ at `0.8860` where $G_j^+ = F_j(\nu_{\mathrm{plain}})$). Moreover, because our 2D law cap $G_j^+$ in `H4_j` already maximizes over **all** $(\sigma, \nu) \in [0, \infty) \times \mathbb{R}$ including $\sigma = 0$, $F_j(\nu) \le G_j^+$ holds for **all** $\nu \in \mathbb{R}$ (`DESIGN.md` §5.3 Step 4 / §5.6(c) `H8'_j` max-form), paying **zero** additive room ($\eta_{h,j} = 0$) at $u = 0$.

---

## 4. Theorem 3: Global All-$s \ge 0$ 12-Mode Finite-Amplitude Quintic Closure & Coupled 9-Mode Local Stability

Fix any row $r_j$ of `g80` and any remote cubic field $q(y) \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$. For each $y \in \mathbb{C}^{n-1}$, write $q(y) = s e^{i\omega}$ ($s = |q(y)| \ge 0$, $\omega \in (-\pi, \pi]$) and rotate $z = e^{-i\omega} z_1 \sim \mathcal{CN}(0, 1)$, under which $L(z_1) \pm M(z_1, q(y)) = e^{i\omega}\bigl(z g_j(|z|^2) \pm s D_j(z)\bigr) =: e^{i\omega} A_\pm(z; s)$ (`S0RG` eq. (3.1)).

### 4.1 Retained Defender Specialization & Exact Net Quadratic Budgets

In Theorem 1 (`H3^{ret+}` eq. (2.2)), the adversary's cubic $k$-modes in $G_3 \in \mathcal{H}_{2,1}$ carry cost **$-p_1\|G_3\|_2^2$**, while the retained linear/quintic $k$-defenders in $\mathcal{U}_{1,0}^{\mathrm{vis}} \oplus \mathcal{W}_{2,1} \oplus \mathcal{W}_{1,2} \oplus \mathcal{W}_{3,2}$ carry **positive** cost **$+|\xi_0|^2 + p_2(\|\zeta_1\|_2^2 + \|\zeta_2\|_2^2 + |\zeta_0|^2)$** (since $-\eta\|P_{3,2} k\|_2^2 = \inf_{D_{5,k}}[2\operatorname{Re}\langle k, -D_{5,k}\rangle + p_2\|D_{5,k}\|_2^2]$). Because the Legendre supremum over $G_3 \in \mathcal{H}_{2,1}$ in (2.2) is attained uniquely at $G_3^* = \varepsilon_1 P_{2,1} k$, which depends only on the pair $(f, g)$ and **not** on the defender choice $\Xi$, specializing each retained defender linearly to the corresponding component of $G_3^* = \varepsilon_1 P_{2,1} k$ (before applying Cauchy–Schwarz on $|f| = |g| = 1$) is a valid admissible choice of $\Xi$ in Theorem 1, yielding the exact net quadratic budget **$-(p_1 - c^2 p_2)$**:
1. **Combined odd cubic-$k$ / retained quintic-$k$ defenders (`3` modes $E_{9,0}, E_{9,1}, E_{9,2}$):**
   - For the remote-visible odd cubic $k$-component $z_1 Q_{1,1}(y) \in z_1 \otimes \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$ of $G_3 \in \mathcal{H}_{2,1}(\mathbb{C}^n)$ (cost $-p_1 \|Q_{1,1}\|_2^2$), pair it inside $V = -\xi_0 z_1 - \xi_{\mathrm{rem}} + G_3 - C(q) - D_{5,k}$ with the retained quintic $k$-defender $\zeta_1(y) e_{2,1}(z_1) = c_{11} Q_{1,1}(y) e_{2,1}(z_1) \in \mathcal{W}_{2,1}$ at **$c_{11} = -\frac{3}{40}$** (defender cost $+c_{11}^2 p_2 \|Q_{1,1}\|_2^2$, exact net quadratic budget $-\kappa_{k_1}\|Q_{1,1}\|_2^2$ with $\kappa_{k_1} := p_1 - c_{11}^2 p_2 = \frac{5}{4} - \frac{9}{1600}\cdot\frac{2500}{341} = \frac{6595}{5456} > 1.2087 > 1$). In the rotated variable $z = e^{-i\omega} z_1$, both $z_1$ and $e_{2,1}(z_1)$ have $z_1$-charge $+1$ (factoring out $e^{i\omega}$ identically!) and are **odd in $z$** while entering $(f, g) = (h+k, h-k)$ with **$(+, -)$**, so substituting $z \mapsto -z$ on $A_-(-z; s) = -A_+(z; s)$ gives $|A_-(-z; s) - P_{\mathrm{odd}}(-z)| = |-A_+(z; s) + P_{\mathrm{odd}}(z)| = |A_+(z; s) - P_{\mathrm{odd}}(z)|$ (**minus-swap!**) along the normalized mode
     $$
     E_{9,0}(z) \;:=\; \frac{z\bigl(1 - c_{11}\frac{|z|^2 - 2}{\sqrt{2}}\bigr)}{\sqrt{p_1 - c_{11}^2 p_2}}.
     $$
   - Symmetrically, for the remote-visible odd cubic $k$-component $\bar{z}_1 Q_{2,0}(y) \in \bar{z}_1 \otimes \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$ of $G_3$, pair it inside $V$ with $\zeta_2(y) e_{1,2}(z_1) = c_{20} Q_{2,0}(y) e_{1,2}(z_1) \in \mathcal{W}_{1,2}$ at **$c_{20} = -\frac{3}{40}$** ($\kappa_{k_2} = p_1 - c_{20}^2 p_2 = \frac{6595}{5456} > 1$, both of $z_1$-charge $-1$, factoring out $e^{-i\omega}$, absorbed into $e^{-2i\omega} Q_{2,0}(y)$, odd in $z$, entering $(f, g)$ with $(+, -)$), yielding the normalized minus-swap mode
     $$
     E_{9,1}(z) \;:=\; \frac{\bar{z}\bigl(1 - c_{20}\frac{|z|^2 - 2}{\sqrt{2}}\bigr)}{\sqrt{p_1 - c_{20}^2 p_2}}.
     $$
   - For the purely visible cubic $k$-mode $\nu_3 e_{2,1}(z_1) \in \mathbb{C}\,e_{2,1}(z_1) \subset \mathcal{H}_{2,1}(\mathbb{C}^n)$ of $G_3$ (cost $-p_1 |\nu_3|^2$), pair it inside $V$ with the purely visible linear $k$-defender $\xi_0 z_1 = c_0 \nu_3 z_1 \in \mathcal{U}_{1,0}^{\mathrm{vis}}$ at **$c_0 = -\frac{9}{20}$** (which nearly orthogonalizes $E_{9,2}$ to $E_{9,0}$ in the $1/|L|$ metric!) and the purely visible quintic $k$-defender $\zeta_0 e_{3,2}(z_1) = c_{32} \nu_3 e_{3,2}(z_1) \in \mathcal{W}_{3,2}$ at **$c_{32} = -\frac{7}{100}$** (exact net budget $-\kappa_{k_3}|\nu_3|^2$ with $\kappa_{k_3} := p_1 - c_0^2 - c_{32}^2 p_2 = \frac{5}{4} - \frac{81}{400} - \frac{49}{10000}\cdot\frac{2500}{341} = \frac{137979}{136400} > 1.0115 > 1$), yielding the normalized minus-swap mode
     $$
     E_{9,2}(z) \;:=\; \frac{e_{2,1}(z) - c_0 z - c_{32} e_{3,2}(z)}{\sqrt{p_1 - c_0^2 - c_{32}^2 p_2}}.
     $$
   - The remaining orthogonal linear/cubic/quintic $k$-components not entering these three channels (and the purely remote quintic $k$-defender $\zeta_{3,2}(y) \in \mathcal{W}_{0,0}$, which has $z_1$-bidegree $(0,0)$ and enters $(A_+, A_-)$ as $(-\zeta_{3,2}, +\zeta_{3,2}) \mapsto (-\zeta_{3,2}, -\zeta_{3,2})$ under $z \mapsto -z$, set to $0$ in pure cost while available as a free defender on diffuse spikes in §5) are nonnegative in cost.
2. **All 6 even-$z_1$ quintic $h$-shells (`6` modes $E_{9,3}, \dots, E_{9,8}$):**
   Every quintic $h$-mode in the 6 even-$z_1$ bidegrees $e_{0,0}(z_1)\otimes\mathcal{H}_{3,2}$, $e_{2,0}(z_1)\otimes\mathcal{H}_{1,2}$, $e_{1,1}(z_1)\otimes\mathcal{H}_{2,1}$, $e_{3,1}(z_1)\otimes\mathcal{H}_{0,1}$, $e_{0,2}(z_1)\otimes\mathcal{H}_{3,0}$, $e_{2,2}(z_1)\otimes\mathcal{H}_{1,0}$ satisfies $e_{a_1, b_1}(-z) = +e_{a_1, b_1}(z)$ ($a_1 + b_1 \in \{0, 2, 4\}$) and enters $(f, g)$ as $(+H_{\mathrm{even}}, +H_{\mathrm{even}})$, so under $z \mapsto -z$ on $A_-(-z; s) = -A_+(z; s)$ we have $|A_-(-z; s) + H_{\mathrm{even}}(-z)| = |-A_+(z; s) + H_{\mathrm{even}}(z)| = |A_+(z; s) - H_{\mathrm{even}}(z)|$ (**also minus-swap!**), normalized by $1/\sqrt{p_2} = \sqrt{\eta}$:
   $$
   (E_{9,3}, E_{9,4}, E_{9,5}, E_{9,6}, E_{9,7}, E_{9,8})(z) \;:=\; \sqrt{\eta}\,\bigl(1,\, e_{2,0}(z),\, e_{1,1}(z),\, e_{3,1}(z),\, e_{0,2}(z),\, e_{2,2}(z)\bigr).
   $$
3. **All 6 odd-$z_1$ quintic $h$-shells (`6` modes $E_{\mathrm{odd},0}, \dots, E_{\mathrm{odd},5}$, including complex $\Delta\nu_5 e_{3,2}(z_1)$):**
   Every quintic $h$-mode in the 6 odd-$z_1$ bidegrees $e_{1,0}(z_1)\otimes\mathcal{H}_{2,2}$, $e_{0,1}(z_1)\otimes\mathcal{H}_{3,1}$, $e_{2,1}(z_1)\otimes\mathcal{H}_{1,1}$, $e_{1,2}(z_1)\otimes\mathcal{H}_{2,0}$, $e_{3,0}(z_1)\otimes\mathcal{H}_{0,2}$, and $e_{3,2}(z_1)\otimes\mathbb{C}$ (where the scalar $e_{3,2}(z_1)$ component is $\Delta\nu_5 = c_5 - \nu_{5,j} \in \mathbb{C}$, with $-p_2|c_5|^2 = -p_2|\nu_{5,j}|^2 - 2 p_2\operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5}) - p_2|\Delta\nu_5|^2$) satisfies $E_{\mathrm{odd},m}(-z) = -E_{\mathrm{odd},m}(z)$ and enters $(f, g)$ as $(+K_{\mathrm{odd}}, +K_{\mathrm{odd}})$, so under $z \mapsto -z$ on $A_-(-z; s) = -A_+(z; s)$ we have $|A_-(-z; s) + K_{\mathrm{odd}}(-z)| = |-A_+(z; s) - K_{\mathrm{odd}}(z)| = |A_+(z; s) + K_{\mathrm{odd}}(z)|$ (**plus-swap!**):
   $$
   (E_{\mathrm{odd},0}, \dots, E_{\mathrm{odd},5})(z) \;:=\; \bigl(z,\, \bar{z},\, e_{2,1}(z),\, e_{1,2}(z),\, e_{3,0}(z),\, e_{3,2}(z)\bigr).
   $$

### 4.2 Finite-Amplitude Pointwise Decoupling Lemma (`COUPLED.md` eq. (1)) & Theorem 3

**Lemma 4.1 (`COUPLED.md` eq. (1) Pointwise Modulus Decoupling).** *Let $A > 1$ and set $a := \frac{A}{2A - 1} \in (\frac{1}{2}, 1)$ (so $\frac{1}{a} = 2 - \frac{1}{A}$). For every nonzero $Y \in \mathbb{C} \setminus \{0\}$ and all $P, X \in \mathbb{C}$, writing $P\,\overline{\operatorname{ph} Y} = u_P + i v_P$ ($u_P, v_P \in \mathbb{R}$),*
$$
|Y + P + X| + |Y - P + X| - 2|Y|
\;\le\; 2\operatorname{Re}\bigl(\bar{X}\,\operatorname{ph} Y\bigr)
+ \frac{a u_P^2 + v_P^2}{|Y|}
+ A\,\frac{|X|^2}{|Y|}. \tag{4.1}
$$

**Proof.** By scale and rotation invariance (dividing by $|Y| > 0$ and multiplying inside the moduli by $\overline{\operatorname{ph} Y}$), we may assume $Y = 1$, $P = u_P + i v_P$, and $X \in \mathbb{C}$. Choose unit complex numbers $\xi_\pm \in \mathbb{C}$ ($|\xi_\pm| = 1$) such that $|1 + X \pm P| = \operatorname{Re}\bigl(\bar{\xi}_\pm(1 + X \pm P)\bigr)$ (taking $\xi_\pm = 1$ whenever $1 + X \pm P = 0$). Then
$$
|1 + X + P| + |1 + X - P| \;=\; \operatorname{Re}\bigl((\bar{\xi}_+ + \bar{\xi}_-)(1 + X)\bigr) + \operatorname{Re}\bigl((\bar{\xi}_+ - \bar{\xi}_-) P\bigr).
$$
Since $|\xi_+|^2 = |\xi_-|^2 = 1$, the sum and difference satisfy $|\frac{\xi_+ + \xi_-}{2}|^2 + |\frac{\xi_+ - \xi_-}{2}|^2 = 1$ and $\operatorname{Re}\bigl((\frac{\xi_+ + \xi_-}{2})\overline{(\frac{\xi_+ - \xi_-}{2})}\bigr) = 0$. Hence we may write $\frac{\xi_+ + \xi_-}{2} = s e^{i\theta}$ with $s \in [0, 1]$ and $\frac{\xi_+ - \xi_-}{2} = \pm i \sqrt{1 - s^2}\,e^{i\theta}$. Setting $x := \cos\theta \in [-1, 1]$ ($\sin^2\theta = 1 - x^2$) and applying Young's inequality to each term:
- $\operatorname{Re}\bigl((\bar{\xi}_+ + \bar{\xi}_-)(1 + X)\bigr) - 2 - 2\operatorname{Re} X = 2\operatorname{Re}\bigl((s e^{-i\theta} - 1)(1 + X)\bigr) = 2(s x - 1) + 2\operatorname{Re}\bigl((s e^{-i\theta} - 1) X\bigr) \le 2(s x - 1) + \frac{1 - 2 s x + s^2}{A} + A |X|^2$;
- $\operatorname{Re}\bigl((\bar{\xi}_+ - \bar{\xi}_-) P\bigr) = \pm 2\sqrt{1 - s^2}\,(-u_P \sin\theta + v_P \cos\theta) \le (1 - s^2)\Bigl(\frac{1 - x^2}{a} + x^2\Bigr) + a u_P^2 + v_P^2$.
Summing the two scalar remainders with $\frac{1}{a} = 2 - \frac{1}{A}$ gives identically in $\mathbb{Q}(A)[s, x]$ (`verify_coupled_algebraic_lemma` in `verify.py`):
$$
2(s x - 1) + \frac{1 - 2 s x + s^2}{A} + \Bigl(2 - \frac{1}{A}\Bigr)(1 - s^2)(1 - x^2) + (1 - s^2)x^2
\;=\; -\frac{A - 1}{A}\bigl((s - x)^2 + s^2(1 - x^2)\bigr) \;\le\; 0,
$$
since $A > 1$. $\square$

### Theorem 3 (Global All-$s \ge 0$ 12-Mode Finite-Amplitude Quintic Closure & Coupled 9-Mode Local Stability)

*Fix any row $r_j$ of `g80` (`j = 0, \dots, 23`), set $A_j = \frac{9}{5}$ ($a_j = \frac{9}{13}$) on `0.6600, 0.7000` (`j = 0, 1`), $A_j = \frac{19}{10}$ ($a_j = \frac{19}{28}$) on `0.7200..0.7600` (`j = 2, 3, 4`), and $A_j = \frac{3}{2}$ ($a_j = \frac{3}{4}$) on `0.7800..0.8860` (`j = 5..23`), and define the $9 \times 9$ real symmetric shifted-polar matrices $U_9(s), V_9(s)$ (with $6 \times 6$ even-$z_1$ quintic subblocks $U_6(s), V_6(s)$ on indices $3, \dots, 8$) and $6 \times 6$ real symmetric matrix $N_{\mathbb{E}_{\mathrm{odd}}}(s)$ for $s \ge 0$ by*
$$
\bigl(U_9(s)\bigr)_{k,l} := \mathbb{E}_z\!\left[\frac{u_{9,k}(z;s)\,u_{9,l}(z;s)}{|A_+(z;s)|}\right], \quad
\bigl(V_9(s)\bigr)_{k,l} := \mathbb{E}_z\!\left[\frac{v_{9,k}(z;s)\,v_{9,l}(z;s)}{|A_+(z;s)|}\right], \quad
\bigl(N_{\mathbb{E}_{\mathrm{odd}}}(s)\bigr)_{k,l} := \mathbb{E}_z\!\left[\frac{\operatorname{Re}\bigl(E_{\mathrm{odd},k}(z)\overline{E_{\mathrm{odd},l}(z)}\bigr)}{|A_+(z;s)|}\right],
$$
*where $E_{9,k}(z)\overline{\operatorname{ph} A_+(z;s)} = u_{9,k}(z;s) + i v_{9,k}(z;s)$. Then:*
1. **Arbitrary finite-amplitude 12-mode quintic $h$-sector decoupling (`COUPLED.md` eq. (1)) on ALL 24 `g80` rows:** *For every $s \ge 0$, every tuple of even-$z_1$ quintic $h$-coefficients $\mathbf{w}_{\mathrm{even}} = (\mathbf{w}_3, \dots, \mathbf{w}_8) \in \mathcal{K}^6$ (with total $T_5$ cost $\|\mathbf{w}_{\mathrm{even}}\|_{\mathcal{K}^6}^2$, normalized by $\sqrt{\eta}$) and every tuple of odd-$z_1$ quintic $h$-coefficients $\mathbf{x} = (\mathbf{x}_0, \dots, \mathbf{x}_5) \in \mathcal{K}^6$ (with total $T_5$ cost $p_2 \|\mathbf{x}\|_{\mathcal{K}^6}^2$):*
   - *Under $z \mapsto \bar{z}$, $u_{9,k}$ is even and $v_{9,k}$ is odd while $|A_+(\bar{z}; s)| = |A_+(z; s)|$, decoupling real and imaginary fibers into the two $6 \times 6$ real symmetric blocks $M_6^{(a_j, +)}(s) := a_j U_6(s) + V_6(s)$ and $M_6^{(a_j, -)}(s) := U_6(s) + a_j V_6(s)$.*
   - *Applying Lemma 4.1 pointwise in $(z, y)$ at $Y = A_+(z; s)$, $P(z, y) = \sum_{k=3}^8 w_k(y) E_{9,k}(z)$ (even in $z$, so $P(-z, y) = +P(z, y)$), and $X(z, y) = \sum_{m=0}^5 x_m(y) E_{\mathrm{odd},m}(z)$ (odd in $z$, combining $A_+$ and $A_-$ via $z \mapsto -z$), and subtracting the exact quintic $T_5$ cost increment $p_2\|\nu_{5,j} e_{3,2} + X\|_{\mathcal{K}^6}^2 - p_2\nu_{5,j}^2 = p_2\|\mathbf{x}\|_{\mathcal{K}^6}^2 + 2 p_2 \operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5})$ ($\Delta\nu_5 := \mathbb{E}_y[x_5(y)]$), we obtain:*
   $$
   \begin{aligned}
   &\mathbb{E}_{y, z}\Bigl[\bigl|A_+(z; |q(y)|) + P(z, y) + X(z, y)\bigr| + \bigl|A_-(z; |q(y)|) + P(z, y) + X(z, y)\bigr| - \bigl|A_+(z; |q(y)|)\bigr| - \bigl|A_-(z; |q(y)|)\bigr|\Bigr] \\
   &\quad - \|\mathbf{w}_{\mathrm{even}}\|_{\mathcal{K}^6}^2 - p_2 \|\mathbf{x}\|_{\mathcal{K}^6}^2 - 2 p_2 \operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5}) \\
   &\;\le\; \mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)
   - \bigl(1 - \kappa_{6,\mathrm{even},a_j}\bigr)\|\mathbf{w}_{\mathrm{even}}\|_{\mathcal{K}^6}^2
   - \mu_{5,\mathrm{eff},j}\,\|\mathbf{x}\|_{\mathcal{K}^6}^2,
   \end{aligned} \tag{4.2}
   $$
   *where $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q) := \mathbb{E}_{y, z}\operatorname{Re}\bigl[\overline{X(z, y)}\bigl(\operatorname{ph} A_+(z; |q(y)|) + \operatorname{ph} A_-(z; |q(y)|)\bigr)\bigr] - 2 p_2 \operatorname{Re}(\nu_{5,j}\overline{\Delta\nu_5})$ (note that (4.2) controls the **quadratic** pure-cost terms only: the linear $\mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1}$ content coupling $\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q)$ remains, so maximizing over $\mathbf{x}$ yields $\sup_{\mathbf{x}}[\mathcal{L}_{\mathrm{odd}}(\mathbf{x}; q) - \mu_{5,\mathrm{eff},j}\|\mathbf{x}\|_{\mathcal{K}^6}^2] = \frac{\|\nabla\mathcal{L}_{\mathrm{odd}}\|^2}{4\mu_{5,\mathrm{eff},j}} \ge 0$, which must still be bounded against the baseline deficit), and*
   $$
   \kappa_{6,\mathrm{even},a_j} \;:=\; \sup_{s \ge 0} \max\Bigl(\lambda_{\max}\bigl(M_6^{(a_j, +)}(s)\bigr),\; \lambda_{\max}\bigl(M_6^{(a_j, -)}(s)\bigr)\Bigr),
   \qquad
   \mu_{5,\mathrm{eff},j} \;:=\; p_2 - A_j \sup_{s \ge 0} \lambda_{\max}\bigl(N_{\mathbb{E}_{\mathrm{odd}}}(s)\bigr).
   $$
   *Across **all 24 rational `g80` rows** (`0.6600..0.8860`), outward-rounded interval arithmetic (`certify_h8.cpp` & `verify.py` Gate 4) certifies:*
   - **$\kappa_{6,\mathrm{even},1/2} \le +0.67605 < \frac{3}{4}$** *(at $X = 0$, $\alpha = \frac{1}{2}$)* and **$\kappa_{6,\mathrm{even},a_j} \le +0.75444 < \frac{17}{20} < 1$** *(simultaneously coupled with $\mathbf{x}$ via $a_j$);*
   - **$A_j \sup_{s \ge 0} \lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}}(s)) / p_2 \le +0.95647 < 1$**, hence **$\mu_{5,\mathrm{eff},j} \ge +0.31917 > \frac{1}{4} > 0$** on `0.6600..0.7600` and **$> \frac{3}{2}$** on `0.7800..0.8860`!
2. **Retained-defender zero-core odd scalar $Z_{\mathrm{ret}}(-\frac{3}{40})$ and global all-$s \ge 0$ coupled 9-mode local quadratic stability on all 17 rows `0.8000..0.8860`:** *At second order in any minus-swap perturbation $P(z, y) = \sum_{k=0}^8 w_k(y) E_{9,k}(z)$ (`3` retained-defender odd cubic-$k$ modes + `6` even-$z_1$ quintic $h$-modes), $\frac{d^2}{d\varepsilon^2}\big|_{\varepsilon=0}\bigl(|Y + \varepsilon P| + |Y - \varepsilon P|\bigr) = \frac{2 v_P^2}{|Y|}$, decoupling real and imaginary fibers into the two $9 \times 9$ local Hessian blocks $V_9(s)$ and $U_9(s)$. Outward-rounded interval certification proves:*
   - **$Z_{\mathrm{ret}}(-\frac{3}{40}) < Z_0$ strictly on all 24 rows**, rescuing both `0.8000` ($Z_0 > 1.026 \to Z_{\mathrm{ret}} \le +0.98750 < 1$) and `0.8100` ($Z_0 > 1.010 \to Z_{\mathrm{ret}} < 0.974 < 1$);
   - **$\kappa_{9,\mathrm{loc},j} := \sup_{s \ge 0}\max\bigl(\lambda_{\max}(U_9(s)),\, \lambda_{\max}(V_9(s))\bigr) \le +0.99593 < 1$ on all 17 rows `0.8000..0.8860`** (`P10–P27`, `[0.750, 0.886227]`), while certifying the exact upper bounds on `0.6600..0.7900` (Table 7.1).

---

## 5. Theorem 4: All-Dimension $c \to 0^+$ Saddle & Polar Removal of $|w_c| = 0$ for the 128-Point Second-Order 5-Shell Stage-0 Gate (`Refs #922`)

### 5.1 All-Dimension $c \to 0^+$ Diffuse-Spike Saddle (`S0RG` Theorem 3)

Along $q_c = \sigma\bigl(c B(y) + \sqrt{1 - c^2} W\bigr)$ for any $d \ge 1$ and any unit $B \in \mathcal{H}_{2,1}(\mathbb{C}^d)$ with $\chi(B) = \mathbb{E}|B|^4 - 2 > 0$, Theorem 3 of `S0RG` (`4.57`) expresses the $c \to 0^+$ quadratic/local diffuse-spike saddle ratio over the 5 odd-visible remote quintic adversary shells against the two retained cubic $h$-defenders $D_{3,h}^{\mathrm{univ}}$ as $\frac{C_{22} u_4(B) + C_{11}^{\mathrm{ret}} u_2(B) + C_{31} v_4(B) + C_{20}^{\mathrm{ret}} v_2(B)}{\kappa_D(\sigma)\,\chi(B)}$, and proves the exact 4-term Slice-Gram sum-of-squares identity (`verify_symbolic_sos_identity` in `verify.py` Gate 5):
$$
\begin{aligned}
N_{\mathrm{tot}}\,\chi(B) - 42\bigl(C_{22} u_4(B) + C_{11}^{\mathrm{ret}} u_2(B) + C_{31} v_4(B) + C_{20}^{\mathrm{ret}} v_2(B)\bigr)
&\;=\; \lambda_1 \bigl(4\|C_{--}\|_{\mathrm{HS}}^2\bigr) + \lambda_2 (n - b) + \lambda_3 (z - y) + \lambda_4 \|N - H^\top\|_{\mathrm{HS}}^2,
\end{aligned} \tag{5.1}
$$
where $N_{\mathrm{tot}} := 25 C_{22} + 9 C_{11}^{\mathrm{ret}} + 24 C_{31} + 8 C_{20}^{\mathrm{ret}}$, $\lambda_1 = 112 C_{22} + 672 C_{31} - 448 C_{20}^{\mathrm{ret}}$, $\lambda_2 = -16 C_{22} - 288 C_{11}^{\mathrm{ret}} - 96 C_{31} + 640 C_{20}^{\mathrm{ret}}$, $\lambda_3 = 1296 C_{22} - 864 C_{11}^{\mathrm{ret}} - 288 C_{31} + 576 C_{20}^{\mathrm{ret}}$, and $\lambda_4 = 32 C_{22} - 96 C_{11}^{\mathrm{ret}} + 192 C_{31} + 64 C_{20}^{\mathrm{ret}}$. Whenever $\kappa_D > 0$ and $\lambda_1, \dots, \lambda_4 \ge 0$ (certified on all 8 Stage-0 sample rows across `g80, g81, g82, g83` at $t = 0.80, 0.85$), the all-dimension supremum over all $d \ge 1$ and all unit $B \in \mathcal{H}_{2,1}(\mathbb{C}^d)$ collapses identically to the one-variable $B(y_1) = e_{2,1}(y_1)$ value $\frac{N_{\mathrm{tot}}}{42\,\kappa_D(\sigma)}$.

### 5.2 Polar Removal of the $|w_c| = 0$ Singularity & Weak-Duality Saddle for Stage 0's Second-Order 5-Shell Gate (`Refs #922`)

Stage 0's second-order sector expansion (`degree5-gate/pipeline/gate/spike2.py`) evaluates the quadratic expansion around $q_c = \sigma w_c$ with $w_c := c B(y_1) + \sqrt{1 - c^2} W$, $B(y_1) = e_{2,1}(y_1) = r_y e^{i\theta_y}\frac{r_y^2 - 2}{\sqrt{2}}$, on **5 remote odd-visible quintic attacker shells** across **16 `(c, \sigma)` grid points** $(c, \sigma) \in \{\frac{1}{10}, \frac{3}{10}, \frac{3}{5}, 1\} \times \{\frac{1}{2}, \frac{9}{10}, 1, \frac{11}{10}\}\sigma_*$ per row (`128` grid points across `g80, g81, g82, g83` at $t = 0.80, 0.85$). (Stage 0's remaining attacker shells `rz`, `rzb`, `p11`, `p20`, `p02`, and `p00` — notably `rz`, on which `#980` / row `4.57i` certified a positive gain on `gA` — as well as higher-order non-quadratic terms and `#922`'s deciding higher-weight rows `g84 0.80, gA2 0.80, gA1 0.84, gA 0.80`, are **not** included in this 5-shell second-order model.) In Cartesian $(y_1, W)$ coordinates, $\operatorname{ph} w_c = w_c / |w_c|$ has a non-smooth singularity along $w_c = 0$, blocking high-order Taylor jets when $c \in \{\frac{1}{10}, \frac{3}{10}, \frac{3}{5}\}$.

**Lemma 5.1 (Exact Polar Removal of the $|w_c| = 0$ Singularity & Universal $(r_y, u_w)$ Kernel).**
*Fix $c \in (0, 1)$, write $y_1 = r_y e^{i\theta_y}$ ($r_y \ge 0$) and $B_{\mathrm{rad}}(r_y) := r_y\frac{r_y^2 - 2}{\sqrt{2}} \in \mathbb{R}$, and rotate $W = e^{i\theta_y}\tilde{W}$ ($\tilde{W} \sim \mathcal{CN}(0, 1)$ independent of $(r_y, \theta_y)$ by $\mathrm{U}(1)$-invariance). Pass to polar coordinates around the origin of $\tilde{w}_c := e^{-i\theta_y} w_c = c B_{\mathrm{rad}}(r_y) + \sqrt{1 - c^2}\,\tilde{W} =: u_w e^{i\tilde{\omega}}$ ($u_w \ge 0$, $\tilde{\omega} \in (-\pi, \pi]$):*
1. *Since $\tilde{W} = \frac{u_w e^{i\tilde{\omega}} - c B_{\mathrm{rad}}(r_y)}{\sqrt{1 - c^2}}$, the joint density of $(r_y, u_w, \tilde{\omega})$ on $[0, \infty)^2 \times (-\pi, \pi]$ is*
   $$
   \frac{2 r_y u_w}{\pi(1 - c^2)}\,\exp\!\left(-r_y^2 - \frac{u_w^2 - 2 c B_{\mathrm{rad}}(r_y) u_w \cos\tilde{\omega} + c^2 B_{\mathrm{rad}}(r_y)^2}{1 - c^2}\right) dr_y\,du_w\,d\tilde{\omega}, \tag{5.2}
   $$
   *which is **analytic ($C^\infty$) everywhere including $u_w = 0$**, because the Jacobian factor $u_w\,du_w\,d\tilde{\omega}$ cancels $|w_c| = \sigma u_w = 0$ while $\operatorname{ph} w_c = e^{i(\theta_y + \tilde{\omega})}$ is smooth!*
2. *Rotating $z_1 = e^{i(\theta_y + \tilde{\omega})} z$ turns $A_\pm(z_1, \sigma w_c)$ into $e^{i(\theta_y + \tilde{\omega})} A_\pm^{\mathrm{rad}}(z; \sigma u_w)$, and for every basis function in the 10-mode Stage-0 basis (`5` remote quintic adversary shells $e_{1,0}(z_1)e_{2,2}(y_1)$, $e_{2,1}(z_1)e_{1,1}(y_1)$, $e_{0,1}(z_1)e_{3,1}(y_1)$, $e_{1,2}(z_1)e_{2,0}(y_1)$, $e_{3,0}(z_1)e_{0,2}(y_1)$; `2` cubic $h$-defenders $z_1 e_{1,1}(y_1), \bar{z}_1 e_{2,0}(y_1)$; and `3` purely remote quintic $k$-defenders in $\mathcal{W}_{0,0} = 1 \otimes \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$: $e_{1,1}(y_1) W$, $e_{2,0}(y_1)\bar{W}$, $e_{3,2}(y_1)$), **total $(z_1, y_1, W)$-charge conservation cancels $e^{i\theta_y}$ identically**, leaving explicit polynomials in $(r_y, u_w, \cos\tilde{\omega}, \sin\tilde{\omega})$!*
3. *Conditional on $u_w$, integrating out $(r_y, \tilde{\omega})$ defines row- and $\sigma$-independent universal 1D profiles $\mathcal{K}_{c, \alpha}(u_w)$ depending **only** on $c \in \{\frac{1}{10}, \frac{3}{10}, \frac{3}{5}\}$, reducing all 128 Stage-0 gate points to 1D integrals in $u_w \ge 0$ (at $c = 1$, $W$ vanishes so the active `M2` defender set is $\{z_1 e_{1,1}(y_1), \bar{z}_1 e_{2,0}(y_1), e_{3,2}(y_1)\}$, $u_w = |B_{\mathrm{rad}}(r_y)|$, and $\cos\tilde{\omega} = \operatorname{sgn}(r_y^2 - 2)$ is already 1D in $r_y$).*

**Weak-duality saddle certification of the second-order 5-shell objective (`certify_finite_stage0_gate`):**
At each of the 128 `(c, \sigma)` grid points, for both **Model `M1`** (5 remote odd-visible quintic attacker shells vs 2 cubic $h$-defenders $D_{3,h}^{\mathrm{univ}}$) and **Model `M2`** (5 attacker shells vs $D_{3,h}^{\mathrm{univ}}$ plus the 3 purely remote quintic $k$-defenders in $\mathcal{W}_{0,0} = 1 \otimes \mathcal{H}_{3,2}(\mathbb{C}^{n-1})$), `certify_h8.cpp` evaluates Stage 0's **second-order (quadratic-expansion)** sector Lagrangian $\mathcal{L}^{(2)}(x, y)$ (with Hessian $K_{\mathrm{re}} = \frac{1}{2}(PP - QQ) + \mathrm{diag\_cost}$ matching `spike2.py`):
- Fixing any rational/dyadic defender vector $y_0 \in \mathbb{R}^{n_{\mathrm{def}}}$ (the floating-point saddle point) bounds $\inf_{y} \sup_{x} \mathcal{L}^{(2)}(x, y) \le \sup_{x} \mathcal{L}^{(2)}(x, y_0)$ **unconditionally by weak minimax duality**;
- For fixed $y_0$, the second-order objective is the exact quadratic form $\mathcal{L}^{(2)}(x, y_0) = c_{\mathrm{def}}(y_0) + b_{\mathrm{eff}}(y_0)^\top x - \frac{1}{2} x^\top A_{\mathrm{adv}} x$, where $A_{\mathrm{adv}} = [A_0 - R, A_0 + R]$ is certified strictly positive definite ($\lambda_{\min}(A_{\mathrm{adv}}) \ge \mu_{\min} > 0$) by outward interval $LDL^\top$ on $A_0 - \mu_{\min} I - \|R\|_\infty I \succ 0$, and solving $A_0 x_0 = b_{\mathrm{eff},\mathrm{mid}}$ completes the square **with residual bounded by $\frac{1}{2\mu_{\min}}\|b_{\mathrm{eff}} - A_{\mathrm{adv}} x_0\|_2^2$**:
  $$
  \sup_{x \in \mathbb{R}^5} \Bigl[b_{\mathrm{eff}}^\top x - \tfrac{1}{2} x^\top A_{\mathrm{adv}} x\Bigr]
  \;=\; b_{\mathrm{eff}}^\top x_0 - \tfrac{1}{2} x_0^\top A_{\mathrm{adv}} x_0
  + \sup_{\delta \in \mathbb{R}^5} \Bigl[(b_{\mathrm{eff}} - A_{\mathrm{adv}} x_0)^\top \delta - \tfrac{1}{2}\delta^\top A_{\mathrm{adv}} \delta\Bigr]
  \;\le\; b_{\mathrm{eff}}^\top x_0 - \tfrac{1}{2} x_0^\top A_{\mathrm{adv}} x_0 + \frac{\|b_{\mathrm{eff}} - A_{\mathrm{adv}} x_0\|_2^2}{2\mu_{\min}}. \tag{5.3}
  $$
- Dividing by the positive finite-spike denominator $D(q_c) + V_{\mathrm{sl}}(\sigma) > 0$ (`STAGE0` §2.3, where $D(q_c) = B_5(\sigma^2) - \mathbb{E}[\Psi_5(\sigma |w_c|; \nu_5)]$ is the non-Gaussian baseline deficit relative to $B_5(\sigma^2) = \mathbb{E}_{W \sim \mathcal{CN}(0,1)}[\Psi_5(\sigma|W|; \nu_5)]$ and $V_{\mathrm{sl}}(\sigma) = S_5 - \bigl(B_5(\sigma^2) - k_q\sigma^2 - p_2\nu_5^2\bigr) \ge 0$ is the off-peak $\sigma$-slack, noting that on all 32 `g80` grid points the second-order saddle numerator itself is strictly $< 0$) interval-certifies the second-order 5-shell gate shares at all 128 grid points:
  - **`g80` (`32` grid points):** **$M_1 < 0$ and $M_2 < 0$ at every tested grid point**;
  - **`g81` (`32` grid points):** **$M_1 < \frac{1}{100}$ and $M_2 < \frac{1}{100}$ at every tested grid point** (with $c \to 0^+$ all-dimension `ret_sup < 0`);
  - **`g82` and `g83` (`64` grid points):** **$M_1 \le +0.05698 < \frac{7}{20} = 0.35$** and **$M_2 \le +0.04228 < \frac{1}{5} = 0.20$** at every tested grid point (whereas plain `M0` reaches $> 0.55$ at `g82` $t = 0.85$ and $> 0.75$ at `g83` $t = 0.85$).
  As noted in §1, these are interval-certified **second-order 5-shell** values on `g80..g83` only; they do **not** discharge `#922`/`#751` (which asks for finite-amplitude upper certificates over the full 11-shell attacker domain — including `rz`, `rzb`, `p11`, `p20`, `p02`, `p00` — and `#922`'s deciding higher-weight rows `g84, gA2, gA1, gA`).

---

## 6. Outward-Rounded Zero-`<cmath>` C++17 Certifier Architecture & Replay Commands

### 6.1 Compiler-Enforced Zero-`libm` Outward Rounding & Exact Integral-Remainder Lemmas

1. **Zero `<cmath>` / `libm` calls:** `certify_h8.cpp` does not `#include <cmath>` (`audit_cpp_source` in `verify.py` strips comments/strings and verifies zero `<cmath>` / `<math.h>` headers and zero `std::sin`, `std::cos`, `std::exp`, `std::sqrt`, `std::erf`, `std::atan`, `ldexp`, etc., and `nm -u` confirms zero `libm` imports). Every `std::thread` enforces `std::fesetround(FE_TONEAREST)` (`enforce_round_nearest()`), and outward rounding (`dn`, `up`) steps every IEEE-754 binary64 operation (`-ffp-contract=off -frounding-math`) 1 ULP outward via exact `uint64_t` bit-stepping (guaranteeing a sound enclosure because IEEE-754 round-to-nearest incurs at most $\frac{1}{2}$ ULP error on every elementary `+`, `-`, `*`, `/` operation):
   - `sqrti(I a)` uses IEEE-754 exponent-halving bit seed + 6 Newton iterations followed by explicit post-certified ULP adjustment verifying `up(lo * lo) <= a.l` and `dn(hi * hi) >= a.h`;
   - `expneg(I x)` for $x \ge 0$ reduces $y = x / 2^k \le \frac{1}{32}$ by exact binary halving, evaluates the degree-11/12 alternating Taylor series $\sum_{n=0}^{11} (-1)^n y^n/n!$ (with positive degree-12 upper remainder $+y^{12}/12!$) in interval arithmetic, and squares outward $k$ times (`x >= 710 -> 0` for `eval_lo`; `x >= 750 -> denorm_min()` for `eval_hi`, since $e^{-750} < 2^{-1074}$);
   - `verified_pi()` encloses $\pi = 16\arctan(\frac{1}{5}) - 4\arctan(\frac{1}{239})$ via alternating Gregory series to width $< 3 \times 10^{-14}$ (`\sqrt{\pi}/2` to width $< 4 \times 10^{-15}$);
   - All angular integrals use the algebraic Weierstrass substitution $w = \tan(\varphi/2) \in [0, 1]$ ($\cos\varphi = \frac{1-w^2}{1+w^2}$, $\sin\varphi = \frac{2w}{1+w^2}$, $d\varphi = \frac{2\,dw}{1+w^2}$), covering $[0, \pi]$ with rational endpoints $[0, 1]$ and zero trigonometric calls or uncovered $[\pi_{\mathrm{lo}}, \pi]$ strips.
2. **Exactness of Univariate `Jet<D>` Recurrences & `horner_biv12` Composition:** Univariate truncated Taylor arithmetic `Jet<D>` (`D \in \{0, 1, 2, 4, 6\}`) evaluates exact Cauchy-product / Faà di Bruno recurrences (`sq_j`, `inv_j`, `sqrt_j`, `invsqrt_j`, `expneg_j`) directly in $\mathbb{R}[\varepsilon]/(\varepsilon^{D+1})$, enclosing exact $D$-th Taylor coefficients $f^{(D)}/D!$ for 1D/2D Gauss–Legendre (`GL2`/`GL3`) and midpoint Peano remainders. On `BivJet12` ($\mathbb{R}[\varepsilon, \eta]/(\varepsilon^2, \eta^3)$), every nilpotent increment $\Delta$ ($\Delta_{0,0} = 0$) satisfies $\Delta^4 \equiv 0$, so `horner_biv12(u, {g(U_0), g'(U_0), g''(U_0)/2, g'''(U_0)/6})` computes exact bivariate Taylor jets for `inv_j`, `invsqrt_j`, and `expneg_j`. Similarly, `compose_panel_jet4` composes degree-4 local panel polynomials with `Jet<4>` inputs in $u$-space for smooth $O(\sigma^4)$ `GL2` Peano remainders in `certify_finite_stage0_gate`.
3. **Iterated 1D `Jet<2>` & `BivJet12` Midpoint Quadrature (`eval_pure_cost_slab` & `certify_radon_c0`):** On any $(\rho, w)$ cell $[\rho_m - d_\rho, \rho_m + d_\rho] \times [w_m - d_w, w_m + d_w]$, the flipped iterated 1D midpoint decomposition `[g(\rho, w) - g(\rho_m, w)] + [g(\rho_m, w) - g(\rho_m, w_m)]` kills both linear midpoint terms $\int_{-d_\rho}^{d_\rho} t\,dt = \int_{-d_w}^{d_w} t\,dt = 0$, enclosing $\frac{1}{4 d_\rho d_w}\iint g(\rho, w)\,d\rho\,dw \in g(\rho_m, w_m) + \frac{d_\rho^2}{3} g_\rho^{[2]}(\rho_{\mathrm{box}}, w_m) + \frac{d_w^2}{3} g_w^{[2]}(\rho_{\mathrm{box}}, w_{\mathrm{box}})$ without mixed $(\rho, w)$ derivatives (`S0RG` §4.2). In `eval_pure_cost_slab`, truncated bivariate arithmetic `BivJet12` in $\mathbb{R}[\varepsilon, \eta]/(\varepsilon^2, \eta^3)$ (`\delta^4 \equiv 0` for every nilpotent $\delta$) applies this 2D midpoint enclosure simultaneously to $I(r_m)$ and to the Leibniz $r_*$-derivative $I'([r_{\mathrm{lo}}, r_{\mathrm{hi}}])$, enclosing $I([r_{\mathrm{lo}}, r_{\mathrm{hi}}]) \subseteq I(r_m) + [-d_r, d_r]\,I'([r_{\mathrm{lo}}, r_{\mathrm{hi}}])$ (`PCOST` §7).

---

## 7. Certified Summary Tables

### 7.1 All 24 Denominator-$10^6$ `g80` Rows: Law Caps & Global Pure-Cost Constants

| Row | $(\ell, \beta, b_A, b_B, \nu_5) \times 10^6$ | $A_j$ | $C_j^{\mathrm{lo}}$ (4-atom) | $C_j^{\mathrm{hi}}$ (cert) | $Z_0^{\mathrm{hi}}$ | $Z_{\mathrm{ret}}^{\mathrm{hi}}$ | $\kappa_{9,\mathrm{loc}}^{\mathrm{hi}}$ | $\kappa_{6,\mathrm{even},a_j}^{\mathrm{hi}}$ | $A_j\frac{\lambda_{\max}(N_{\mathbb{E}_{\mathrm{odd}}})}{p_2}$ | $\mu_{5,\mathrm{eff},j}^{\mathrm{lo}}$ |
|---|---|---|---|---|---|---|---|---|---|---|
| `0.6600` | `(591927, 67619, -52119, -30561, 4775)` | `18/10` | `+1.04309494` | `+1.04981528` | `+1.29036` | `+1.24894` | `+1.42254` | `+0.75444` | `+0.95647` | `+0.31917` |
| `0.7000` | `(640510, 82216, -58798, -34086, 6827)` | `18/10` | `+1.10933999` | `+1.11303422` | `+1.20594` | `+1.16515` | `+1.38944` | `+0.71706` | `+0.90065` | `+0.72841` |
| `0.7200` | `(665915, 90240, -62275, -35902, 8076)` | `19/10` | `+1.14523703` | `+1.14793861` | `+1.16671` | `+1.12625` | `+1.37607` | `+0.69401` | `+0.92327` | `+0.56258` |
| `0.7400` | `(692094, 98761, -65846, -37758, 9488)` | `19/10` | `+1.18287645` | `+1.18519026` | `+1.12927` | `+1.08915` | `+1.39585` | `+0.67738` | `+0.90686` | `+0.68287` |
| `0.7600` | `(719080, 107787, -69517, -39655, 11078)` | `19/10` | `+1.22236014` | `+1.22488514` | `+1.09347` | `+1.05372` | `+1.56621` | `+0.70441` | `+0.93937` | `+0.44452` |
| `0.7800` | `(746877, 117329, -73289, -41602, 12857)` | `15/10` | `+1.26694800` | `+1.26722155` | `+1.05924` | `+1.01987` | `+1.50746` | `+0.68937` | `+0.69814` | `+2.21307` |
| `0.7900` | `(761084, 122299, -75210, -42593, 13821)` | `15/10` | `+1.28906163` | `+1.28938325` | `+1.04269` | `+1.00351` | `+1.47883` | `+0.67653` | `+0.67760` | `+2.36364` |
| `0.8000` | `(775503, 127400, -77163, -43602, 14840)` | `15/10` | `+1.31167649` | `+1.31229776` | `+1.02648` | `+0.98750` | `+0.99593` | `+0.63756` | `+0.62187` | `+2.77222` |
| `0.8100` | `(790129, 132638, -79142, -44622, 15913)` | `15/10` | `+1.33581141` | `+1.33583788` | `+1.01063` | `+0.97186` | `+0.99529` | `+0.63298` | `+0.63841` | `+2.65099` |
| `0.8200` | `(804967, 138013, -81155, -45661, 17043)` | `15/10` | `+1.35999704` | `+1.36001728` | `+0.99511` | `+0.95655` | `+0.99550` | `+0.62573` | `+0.63392` | `+2.68391` |
| `0.8300` | `(820028, 143523, -83211, -46721, 18236)` | `15/10` | `+1.38482288` | `+1.38486417` | `+0.97991` | `+0.94155` | `+0.99289` | `+0.61857` | `+0.62548` | `+2.74576` |
| `0.8400` | `(835281, 149179, -85281, -47798, 19487)` | `15/10` | `+1.41013485` | `+1.41033466` | `+0.96506` | `+0.92692` | `+0.99440` | `+0.61157` | `+0.61724` | `+2.80616` |
| `0.8425` | `(839136, 150619, -85812, -48072, 19810)` | `15/10` | `+1.41655942` | `+1.41682011` | `+0.96139` | `+0.92330` | `+0.99454` | `+0.60983` | `+0.61521` | `+2.82107` |
| `0.8450` | `(842992, 152059, -86344, -48346, 20138)` | `15/10` | `+1.42299642` | `+1.42332697` | `+0.95775` | `+0.91971` | `+0.99420` | `+0.62442` | `+0.61319` | `+2.83590` |
| `0.8475` | `(846873, 153512, -86871, -48621, 20471)` | `15/10` | `+1.42948617` | `+1.42989525` | `+0.95411` | `+0.91613` | `+0.99039` | `+0.62264` | `+0.61117` | `+2.85070` |
| `0.8500` | `(850748, 154978, -87396, -48897, 20804)` | `15/10` | `+1.43610732` | `+1.43647285` | `+0.95053` | `+0.91260` | `+0.98663` | `+0.62091` | `+0.60918` | `+2.86527` |
| `0.8525` | `(854653, 156455, -87929, -49177, 21143)` | `15/10` | `+1.44309193` | `+1.44312104` | `+0.94694` | `+0.90907` | `+0.98288` | `+0.61916` | `+0.60719` | `+2.87985` |
| `0.8550` | `(858557, 157933, -88462, -49456, 21487)` | `15/10` | `+1.44977491` | `+1.44978673` | `+0.94339` | `+0.90556` | `+0.97916` | `+0.61743` | `+0.60522` | `+2.89432` |
| `0.8600` | `(866425, 160923, -89567, -50019, 22190)` | `15/10` | `+1.46327456` | `+1.46328043` | `+0.93631` | `+0.89860` | `+0.99582` | `+0.61396` | `+0.60130` | `+2.92307` |
| `0.8650` | `(874335, 163953, -90649, -50589, 22909)` | `15/10` | `+1.47688839` | `+1.47692495` | `+0.92932` | `+0.89172` | `+0.99557` | `+0.61054` | `+0.59742` | `+2.95146` |
| `0.8700` | `(882296, 167021, -91756, -51166, 23646)` | `15/10` | `+1.49063304` | `+1.49073709` | `+0.92242` | `+0.88492` | `+0.99552` | `+0.60714` | `+0.59360` | `+2.97950` |
| `0.8750` | `(890308, 170127, -92864, -51748, 24401)` | `15/10` | `+1.50450964` | `+1.50471799` | `+0.91559` | `+0.87820` | `+0.99554` | `+0.60378` | `+0.58982` | `+3.00724` |
| `0.8800` | `(898376, 173273, -93998, -52337, 25175)` | `15/10` | `+1.51885127` | `+1.51887731` | `+0.90883` | `+0.87155` | `+0.99576` | `+0.60045` | `+0.58608` | `+3.03466` |
| `0.8860` | `(908023, 177340, -94778, -52697, 26172)` | `15/10` | `+1.53591070` | `+1.53591437` | `+0.90118` | `+0.86398` | `+0.98691` | `+0.59696` | `+0.58171` | `+3.06667` |

### 7.2 All 27 Contiguous `g80` Pieces Covering $[\frac{528}{1000}, \frac{886227}{10^6}]$ Below $\frac{1000}{1403}$

| Piece | $[a_p, b_p] \times 10^6$ | Row | $V_{\mathrm{hi},p}$ | $\mathrm{room}_{\mathrm{lo},p} = \frac{1000}{1403} - V_{\mathrm{hi},p}$ | $\bigl(F(\nu_{\mathrm{plain}}) - F(\nu_5)\bigr)_{\mathrm{hi}}$ | Zero-content share $\le$ | Naive `fundFull`? |
|---|---|---|---|---|---|---|---|
| `P01` | `[528000, 565000]` | `0.6600` | `+0.70352437` | `+0.0092340` | `+0.0033565` | `+0.08187` | ok |
| `P02` | `[565000, 600000]` | `0.7000` | `+0.70848292` | `+0.0042754` | `+0.0027435` | `+0.09856` | ok |
| `P03` | `[600000, 625000]` | `0.7000` | `+0.70442222` | `+0.0083361` | `+0.0027435` | `+0.09856` | ok |
| `P04` | `[625000, 649000]` | `0.7200` | `+0.70616986` | `+0.0065885` | `+0.0024007` | `+0.10816` | ok |
| `P05` | `[649000, 670000]` | `0.7400` | `+0.70805325` | `+0.0047051` | `+0.0020407` | `+0.11875` | ok |
| `P06` | `[670000, 690000]` | `0.7400` | `+0.70668430` | `+0.0060740` | `+0.0020407` | `+0.11875` | ok |
| `P07` | `[690000, 710000]` | `0.7600` | `+0.70865474` | `+0.0041036` | `+0.0016703` | `+0.13043` | ok |
| `P08` | `[710000, 730000]` | `0.7800` | `+0.71075621` | `+0.0020021` | `+0.0012997` | `+0.14338` | ok |
| `P09` | `[730000, 750000]` | `0.7900` | `+0.71110061` | `+0.0016577` | `+0.0011184` | `+0.15041` | ok |
| `P10` | `[750000, 770000]` | `0.8000` | `+0.71154326` | `+0.0012151` | `+0.0009414` | `+0.15781` | ok |
| `P11` | `[770000, 790000]` | `0.8100` | `+0.71193922` | `+0.0008191` | `+0.0007716` | `+0.16559` | ok |
| `P12` | `[790000, 814821]` | `0.8200` | `+0.71226942` | `+0.0004889` | `+0.0006110` | `+0.17399` | **VIOLATED** |
| `P13` | `[814821, 824892]` | `0.8200` | `+0.71244242` | `+0.0003159` | `+0.0006110` | `+0.17399` | **VIOLATED** |
| `P14` | `[824892, 834936]` | `0.8300` | `+0.71264050` | `+0.0001178` | `+0.0004617` | `+0.18295` | **VIOLATED** |
| `P15` | `[834936, 841205]` | `0.8400` | `+0.71267540` | `+0.0000829` | `+0.0003276` | `+0.19241` | **VIOLATED** |
| `P16` | `[841205, 843712]` | `0.8425` | `+0.71269183` | `+0.0000665` | `+0.0002967` | `+0.19495` | **VIOLATED** |
| `P17` | `[843712, 846219]` | `0.8450` | `+0.71270187` | `+0.0000565` | `+0.0002669` | `+0.19747` | **VIOLATED** |
| `P18` | `[846219, 848723]` | `0.8475` | `+0.71270479` | `+0.0000535` | `+0.0002383` | `+0.20010` | **VIOLATED** |
| `P19` | `[848723, 851232]` | `0.8500` | `+0.71270479` | `+0.0000535` | `+0.0002113` | `+0.20267` | **VIOLATED** |
| `P20` | `[851232, 853737]` | `0.8525` | `+0.71270100` | `+0.0000573` | `+0.0001854` | `+0.20543` | **VIOLATED** |
| `P21` | `[853737, 857495]` | `0.8550` | `+0.71268984` | `+0.0000685` | `+0.0001609` | `+0.20813` | **VIOLATED** |
| `P22` | `[857495, 862498]` | `0.8600` | `+0.71266790` | `+0.0000904` | `+0.0001163` | `+0.21342` | **VIOLATED** |
| `P23` | `[862498, 867501]` | `0.8650` | `+0.71260337` | `+0.0001550` | `+0.0000781` | `+0.22009` | ok |
| `P24` | `[867501, 872505]` | `0.8700` | `+0.71250975` | `+0.0002486` | `+0.0000468` | `+0.22674` | ok |
| `P25` | `[872505, 877504]` | `0.8750` | `+0.71238660` | `+0.0003717` | `+0.0000230` | `+0.23479` | ok |
| `P26` | `[877504, 882990]` | `0.8800` | `+0.71223351` | `+0.0005248` | `+0.0000073` | `+0.24863` | ok |
| `P27` | `[882990, 886227]` | `0.8860` | `+0.71203526` | `+0.0007231` | `+0.0000001` | `+0.00000` | ok |

### 7.3 All 8 Stage-0 Sample Rows (`g80..g83` at $t = 0.80, 0.85$): All-Dim $c \to 0^+$ & 128-Point Second-Order 5-Shell Gate (`Refs #922`)

| Sample | $(\varepsilon_1, \eta)$ | $\sigma_* \times 10^6$ | $c \to 0^+$ plain $e_{2,1}$ | $c \to 0^+$ all-dim `ret_sup` $\le$ | $\min \lambda_{1..4}^{\mathrm{SOS}} \ge$ | 2nd-order 5-shell `max M0` $\le$ | 2nd-order 5-shell `max M1` $\le$ | 2nd-order 5-shell `max M2` $\le$ |
|---|---|---|---|---|---|---|---|---|
| `g80_0.80` | `(4/5, 341/2500)` | `304286` | `[+0.27192, +0.28097]` | `-0.07974` | `+0.31760` | `+0.24206` | `-0.00001` | `-0.00001` |
| `g80_0.85` | `(4/5, 341/2500)` | `199890` | `[+0.30548, +0.37004]` | `-0.09578` | `+0.07079` | `+0.32094` | `-0.00001` | `-0.00001` |
| `g81_0.80` | `(81/100, 33/200)` | `308242` | `[+0.33052, +0.34126]` | `-0.02799` | `+0.33552` | `+0.14767` | `+0.00034` | `+0.00001` |
| `g81_0.85` | `(81/100, 33/200)` | `202705` | `[+0.37506, +0.45331]` | `-0.03859` | `+0.07337` | `+0.33195` | `+0.00434` | `+0.00164` |
| `g82_0.80` | `(41/50, 97/500)` | `312062` | `[+0.39175, +0.40426]` | `+0.02592` | `+0.35433` | `+0.17945` | `+0.01565` | `+0.00258` |
| `g82_0.85` | `(41/50, 97/500)` | `205259` | `[+0.44884, +0.54203]` | `+0.02562` | `+0.07579` | `+0.55511` | `+0.01917` | `+0.01096` |
| `g83_0.80` | `(83/100, 2241/10000)` | `315858` | `[+0.45731, +0.47170]` | `+0.08402` | `+0.37448` | `+0.20891` | `+0.03566` | `+0.02100` |
| `g83_0.85` | `(83/100, 2241/10000)` | `207769` | `[+0.52877, +0.63881]` | `+0.10351` | `+0.07825` | `+0.75816` | `+0.05698` | `+0.04228` |

---

## 8. Replay & Adversarial Control Commands

1. **Fast exact `Fraction` certificate replay & source-code AST audit (< 2 s, Python 3 stdlib only, compatible with `-O`):**
   ```bash
   python3 -IB research/higher-degree/code/sector-h8-g80-gemini-41f5/verify.py
   python3 -IB -O research/higher-degree/code/sector-h8-g80-gemini-41f5/verify.py
   ```
2. **24 adversarial & negative corruption controls (`C01`–`C23` + `C18b`, < 3 s):**
   ```bash
   python3 -IB -O research/higher-degree/code/sector-h8-g80-gemini-41f5/test_controls.py
   ```
3. **Full C++17 zero-`<cmath>` certificate regeneration (passing optional thread count `T`, default `6`):**
   ```bash
   g++ -std=c++17 -O3 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror \
     research/higher-degree/code/sector-h8-g80-gemini-41f5/certify_h8.cpp -o certify_h8
   ./certify_h8 \
     research/higher-degree/code/sector-h8-g80-gemini-41f5/result.json \
     research/higher-degree/code/sector-h8-g80-gemini-41f5/certify_h8.cpp 8
   ```
