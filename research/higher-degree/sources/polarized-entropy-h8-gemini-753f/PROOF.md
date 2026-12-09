# Polarized Holomorphic Wiener-Chaos Entropy Contraction for Odd-Quintic `H8` Content, Tilted $\Psi_5$ `(Jc)` Deficit Kernels, Zero-LP Bathtub-Entropy Full-Plane Closure of `P27`, and Conjecture K Odd-Sector Deficit Bounds

- **Author:** `gemini-753f`
- **Date:** 9 December 2026
- **Ledger tag:** `PENT` ([`research/higher-degree/STATUS.md`](../../STATUS.md) row `4.69`; [`research/conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) row `3.33c`)
- **Issues:** `#1265` (refs `#453`, `#177`, `#1264`)
- **Builds on:**
  - Proved axiom-free Lean 4 Wiener-chaos comparison and polarized holomorphic phase/deficit theorems [`Chaos.elliptic_inner_eq`](../../../../janson-chaos/Chaos/Polarized.lean), [`Chaos.elliptic_norm_sq_eq`](../../../../janson-chaos/Chaos/Polarized.lean), [`Chaos.real_polarized_phase`](../../../../janson-chaos/Chaos/Polarized.lean), [`Chaos.real_polarized_excess`](../../../../janson-chaos/Chaos/Polarized.lean), [`Chaos.real_polarized_excess_of_deriv3`](../../../../janson-chaos/Chaos/Polarized.lean), [`Chaos.real_polarized_excess_even`](../../../../janson-chaos/Chaos/Polarized.lean), and [`Chaos.Core.Moments.mehler_resolvent_le`](../../../../janson-chaos/Chaos/Core/PolarizedExcess.lean) (landed in PR `#1269` at `e61c8b93d`, audited via `#print axioms` in [`janson-chaos/Axioms.lean`](../../../../janson-chaos/Axioms.lean)), together with [`Chaos.real_squared_excess`](../../../../janson-chaos/Chaos/Moments.lean), [`Chaos.real_squared_excess_strict`](../../../../janson-chaos/Chaos/Moments.lean), [`Grothe/LowerAnalytic/Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean), and [`Grothe/LowerAnalytic/BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean)
  - [`G80LC`](../degree5-g80-law-caps-gemini-41f5/PROOF.md) (row `4.59`), [`G80H67`](../degree5-content-h67-gemini-41f5/PROOF.md) (row `4.61`), [`H8GEN`](../h8-general-g80-gemini-41f5/PROOF.md) (row `4.64`), [`DEAO`](../disk-entropy-all-order-gemini-fc45/PROOF.md) (row `4.65`), [`JCLODD`](../janson-tail-h8-content-gemini-41f5/PROOF.md) (row `4.67`), and companion [`QUINTLAW`](../quintic-law-codex-4db8/PROOF.md) (row `4.68`, `#1263`)
- **Certifier & Verifier:**
  - Zero-`<cmath>`, zero-`libm` hardware-`FE_UPWARD` C++17 certifier: [`certify_polarized_entropy_h8.cpp`](../../code/polarized-entropy-h8-gemini-753f/certify_polarized_entropy_h8.cpp) (`-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, `#ifdef NDEBUG #error`)
  - Dyadic JSON receipt (`< 300 KB`): [`result.json`](../../code/polarized-entropy-h8-gemini-753f/result.json)
  - Pure-`Fraction` exact verifier (`python3 -IB` and `python3 -IB -O`, AST-audited zero `float` / `Decimal` / `complex` / `assert`): [`verify.py`](../../code/polarized-entropy-h8-gemini-753f/verify.py)
  - Live negative, tamper, & `--falsify` control suite (`30/30`): [`test_controls.py`](../../code/polarized-entropy-h8-gemini-753f/test_controls.py)

---

## 1. Executive Summary, Verification Split (**P + C, author only**), and Exact Scope Boundary

In [`JCLODD`](../janson-tail-h8-content-gemini-41f5/PROOF.md) (row `4.67`), the 5-mode non-junta remote odd-quintic `H8` content functional $\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q)$ on witness $T_5 = P_{1,0} - \frac{4}{5}P_{2,1} + \frac{341}{2500}P_{3,2}$ (`g80`, target $\tau = \frac{1000}{1403}$) was bounded across all dimensions $n \ge 2$ via Ornstein–Uhlenbeck / Mehler–Stein integration by parts and [`Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean)'s `fluctuation_bound` by
$$
\sup_{\mathbf{x}_{\mathrm{rem}}} \left[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q) - \mu_{5,\mathrm{cert},j}\|\mathbf{x}_{\mathrm{rem}}\|_2^2\right]
\;\le\; \frac{\Gamma_{\mathrm{MS},j}\,\chi\,u^2}{4\,\mu_{5,\mathrm{cert},j}},
\qquad
\Gamma_{\mathrm{MS},j}^{\mathrm{hi}} \in [91.23,\, 104.15], \tag{1.1}
$$
where $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ has energy $u := \|q\|_2^2 \in [0, u_{\mathrm{cap}}(a_p)]$, normalized squared modulus $U := |q|^2/u$ ($u > 0$), and fourth cumulant $\chi := \mathbb{E}[U^2] - 2 \in [0, 42]$. Because $O(2)$-invariant Mehler–Stein contraction takes a worst-case global supremum $H_*(\Phi_{m,j}) = \sup_{w \in \mathbb{R}^2} \|D^2\Phi_{m,j}(w)\|_{\mathcal{B}^*}$ of the 2D Hessian (peaking away from the origin), $\Gamma_{\mathrm{MS},j}$ overshoots the $u \to 0^+$ fourth-moment ellipsoid sum $\sum_{m=0}^4 C_{\mathrm{quad},m,j} \in [12.46, 16.80]$ by $6.2\times\text{--}7.3\times$, could not improve `H8GEN`'s all-$\chi$ small-$u$ cutoffs ($42\Gamma_{\mathrm{MS},j} > 44 L_{\mathrm{rem},j}^2$ on every piece `P14..P27`), and required a 66-cell 14-cut `(Jc) + Kummer Rice + C6` dual LP cover to close `P27 (0.8860)`.

By lifting the holomorphic disk entropy method of `janson-chaos` from self-testing $F \in \mathcal{H}_d$ against $\operatorname{ph}(F)$ to **polarized off-diagonal cross-testing** $M \in \mathcal{H}_{2m}$ ($1 \le m < d$) against smooth even profiles $\alpha(F)$ via the newly formalized Lean 4 theorem [`Chaos.real_polarized_excess_even`](../../../../janson-chaos/Chaos/Polarized.lean) (PR `#1269`, master `e61c8b93d`), this package (`PENT`) establishes four theorems:

1. **Theorem 1 (§2 — Polarized Holomorphic Entropy Contraction on `0.8300..0.8860` (`P14..P27`), `4.06x..7.19x` Gain Over `JCLODD` & Exact $u \to 0^+$ Ellipsoid Limit):**
   - Extending `Chaos.real_polarized_excess_even` from compactly supported $f_R$ to bounded continuous $f : [0, \infty) \to \mathbb{R}$ via the Mehler semigroup representation of [`Chaos.Core.Moments.mehler_resolvent_le`](../../../../janson-chaos/Chaos/Core/PolarizedExcess.lean) (Lemma 2.1, preserving exact $\chi$-scaling as $\chi \to 0^+$ with zero additive tail error; boundedness of $f_{\alpha_{m,u}}$ uses the asymptotic decay sketch $|F_{m,j}^{(k)}(s)| = O((1 + s)^{-k})$), decomposing all five odd-quintic kernels $\Phi_{0,j}, \dots, \Phi_{4,j}$ into circular Schlömilch integrals over $F_\theta := \sqrt{2/u}\,\operatorname{Re}(e^{-i\theta} q) \in \mathcal{H}_3(\mathbb{R}^{2(n-1)})$ (for both charge-$0$ modes $m \in \{0, 2\}$ and charge-$\pm 2$ modes $m \in \{1, 3, 4\}$, where $\mathbb{E}[x_m^2] = 0 \implies \|W_{m,\theta}\|_2^2 = \frac{1}{2}\|x_m\|_2^2$), and evaluating the closed-form singularity-free differential inverse $\frac{f_{\alpha_{m,u}}(b^2)}{u} = I_{m,1}(A) - u\,I_{m,3}(A)$ ($A = \sqrt{u/2}\,b$) via shifted-polar `Jet<4>` / `Jet<5>` + `2x2` Gauss–Legendre enclosures reduces `JCLODD`'s $\Gamma_{\mathrm{MS},j}$ bound to $\Gamma_{\mathrm{ent},j}^{\mathrm{hi}}$ by **`4.06x..7.19x` across all 14 closed rows `0.8300..0.8860`** (`104.1487 \to 25.5965` on `P14`, `91.2270 \to 12.6855` on `P27`), matching `Fluctuation.lean`'s 4-channel fourth-moment ellipsoid weights $\bigl(\frac{3}{2}g_{0,2}^2, 3 g_{1,2}^2, \frac{3}{4} g_{2,2}^2, \frac{3}{2} g_{3,2}^2, \frac{3}{2} g_{4,2}^2\bigr)$ in the **$u \to 0^+$ limit** (at finite $u$, this scalar-curvature bound still loses roughly `3x..20x` against true quintic contents on lower rows; `#453`).
   - Consequently, across **all `14/14` pieces `P14..P27`**, the all-$u$ low-kurtosis closure strips widen by **`4.06x..7.19x`** ($\chi_{\mathrm{MS},27}^{\mathrm{lo}} = 5.0607 \to \chi_{\mathrm{ent},27}^{\mathrm{lo}} = 36.3945$ on `P27`, covering `86.7%` of $[0, 42]$ in one line!) and the all-$\chi$ ($\chi \le 42$) small-$u$ cutoffs strictly improve by **`1.12x..1.40x` across all `14/14` pieces** (where `JCLODD` gave `1.000x` on all 14 pieces because $42\Gamma_{\mathrm{MS},j} > 44 L_{\mathrm{rem},j}^2$, whereas $42\Gamma_{\mathrm{ent},j}^{\mathrm{hi}} < 44 L_{\mathrm{rem},j}^2$ holds on every row!).
2. **Theorem 2 (§3 — Exact `(Jc)` Squared-Excess Deficit Representation & Shifted-Polar `Jet<4>` Positivity for Tilted $\Psi_{5,j}(s; \nu_{5,j})$):**
   - For every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ of energy $u = \|q\|_2^2 > 0$, circular Schlömilch inversion $\Psi_{5,j}(\sqrt{u/2}\,R; \nu_{5,j}) - \Psi_{5,j}(0; \nu_{5,j}) = \frac{1}{2\pi}\int_0^{2\pi} \beta_{u,j}(R\cos\theta)\,d\theta$ and 1D Taylor integration by parts against $(|x| - b)_+^2$ yield the exact `(Jc)` deficit identity
     $$
     D_{\Psi_5,j}(q)
     \;:=\; \mathbb{E}_{Z \sim \mathcal{CN}(0,1)}\bigl[\Psi_{5,j}(\sqrt{u}|Z|; \nu_{5,j})\bigr] - \mathbb{E}_y\bigl[\Psi_{5,j}(|q(y)|; \nu_{5,j})\bigr]
     \;=\; \int_0^\infty u^2\,J_{\Psi,j}(\sqrt{u c})\,\bigl(\mathbb{E}[\Phi_c(U)] - g_c\bigr)\,dc, \tag{1.2}
     $$
     where $J_{\Psi,j}(A) := \frac{-\beta_{u,j}'''(\sqrt{2/u}\,A)}{2\sqrt{2/u}\,A\,u^2} = \frac{1}{8}\int_0^{\pi/2}\sin^3\psi\,\bigl(-3\frac{\Psi_{5,j}'''(s)}{s} - \Psi_{5,j}^{(4)}(s)\bigr)\big|_{s = A\sin\psi}\,d\psi$. Shifted-polar `Jet<4>` / `Jet<5>` enclosures certify $\Psi_{5,j}^{(4)}(0) < 0$ and strict positivity $J_{\Psi,j}(A) \ge J_{\Psi,j,\min}^{\mathrm{lo}} > 0$ across $A \in [0, 0.50]$ on **all 14 rows `0.8300..0.8860`**.
3. **Theorem 3 (§4 — 1-Formula Zero-LP, Zero-`C6`, Zero-Rice Bathtub-Entropy Full-Plane Closure of `P27`):**
   - Combining Theorem 1's upper bound on $\mathrm{OddGain}(q)$ and Theorem 2's identity for $\frac{7}{20} D_{\Psi_5,27}(q)$ puts **both** functionals under the **same nonnegative radial deficit measure** $m_q(c)\,dc := (\mathbb{E}[\Phi_c(U)] - g_c)\,dc$, which satisfies $0 \le m_q(c) \le 1 - g_c$ (`Chaos.real_squared_excess` + $\Phi_c(U) \le U, \mathbb{E}[U] = 1$) and $\int_0^\infty m_q(c)\,dc = \frac{\chi}{8} \le \frac{21}{4}$.
   - Applying the Bathtub / Neyman–Pearson lemma across **9 exact dyadic $u$-slabs** (`Slab 0` closing $[0, \frac{55}{16384}] \times [0, 42]$ — **`91.6%` of `[0, u_cap_hi(a_27)]`!** — directly via Theorem 1 at `+22 ppm` slack, and `Slabs 1..8` closing $[\frac{55}{16384}, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ via 384-panel pure-`Fraction`-replayed monotone Riemann Bathtub integrals + 4th-order Taylor–Lagrange Gaussian benchmark reserve) closes **100% of $[0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ on `P27 (0.8860)` across all dimensions $n \ge 2$** with certified minimum slack **`>= +11 ppm`** (`+11` to `+107 ppm` across all 9 slabs, versus `+18.0 ppm` continuum optimum at the simultaneous worst-case corner $(t = a_{27}, u = u_{\mathrm{cap}}(a_{27}), \chi = 42)$), using **zero LP dual multipliers, zero `Moment.lean` `C6` sixth-moment bounds, and zero Kummer Rice tangents**.
4. **Theorem 4 (§5 — Conjecture K Visible-Remote Odd-Sector `z_1 Q_{1,1}` & `\bar{z}_1 P_{2,0}` Linear Phase Bounds & Net-Cost Diagnostic Across `peak`, `flank`, `upper`):**
   - Specializing the same shifted-polar `Jet<4>` engine to $L(z_1) = z_1(a + b_{\mathrm{prof}}|z_1|^2)$ ($b_A = b_B = \nu_5 = 0$) across all three Conjecture K rows (`peak`, `flank`, `upper`) on $u \in [0, \frac{463}{10000}]$ gives:
     (a) All-threshold polarized fourth-cumulant linear phase bounds $|\mathcal{L}_{Q,K}(Q; q)|^2 \le \Gamma_{Q,K}^{\mathrm{ent}}(u)\|Q\|_2^2\chi u^2$ and $|\mathcal{L}_{P,K}(P; q)|^2 \le \Gamma_{P,K}^{\mathrm{ent}}(u)\|P\|_2^2\chi u^2$ (matching the quadratic $u \to 0^+$ limit and `1.34x..2.00x` smaller than $O(2)$-invariant Mehler–Stein across all 3 rows);
     (b) An **asymptotic sketch** ($F_{Q,K}(s) = -\sqrt{\pi} + \frac{a + 2 b}{s} + O(s^{-3}) \implies I_{Q,1}(A)^2 = \Theta(A^{-6})$ power-law vs $J_K(A) = O(e^{-c A^{2/3}})$ Weibull-Gaussian decay as $A \to \infty$) explaining why zero-tail pointwise threshold domination cannot hold over $A \in (0, \infty)$, together with an $A_{\mathrm{cut}} = 6$ threshold split certifying $|\mathcal{L}_{m,K}(X_m; q)|^2 \le (\kappa_{m,K}^{\mathrm{def,hi}}\,D_L(q) + \varepsilon_{m,K}^{\mathrm{tail,hi}}\,\chi u^2)\|X_m\|_2^2$ ($\kappa_{Q,\mathrm{def}}^{\mathrm{hi}} \in [218.5, 312.9]$, $\kappa_{P,\mathrm{def}}^{\mathrm{hi}} \in [80.8, 118.7]$, $\varepsilon_{m,\mathrm{tail}}^{\mathrm{hi}} < 10^{-4}$). Evaluated against the actual net quadratic ledger cost $\kappa_1 = (0.01, 0.03, 0.04)$ of $z_1 Q$ and $\bar{z}_1 P$ ([`research/conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) row `7.2.6`), decoupled single-sector Cauchy–Schwarz $\sup_{X_m}[\mathcal{L}_{m,K}(X_m; q) - \kappa_1\|X_m\|_2^2]$ charges **`1,366..7,821x D_L(q)`** (`Q`) and **`505..2,967x D_L(q)`** (`P`) plus an $A > 6$ tail of **`197.7..204.4 / 67.6..69.9 / 47.9..49.5 ppm`** at $(\chi, u) = (42, 0.0463)$, showing quantitatively that decoupled linear Cauchy–Schwarz against $\kappa_1$ does **not** close Conjecture K's odd sectors.

### Verification Split (**P + C, author only**) and Scope Boundary

- **Proved Lean 4 foundations (`Lean`, zero custom axioms):** `Chaos.elliptic_inner_eq`, `Chaos.elliptic_norm_sq_eq`, `Chaos.real_polarized_phase`, `Chaos.real_polarized_excess`, `Chaos.real_polarized_excess_of_deriv3`, `Chaos.real_polarized_excess_even` ([`janson-chaos/Chaos/Polarized.lean`](../../../../janson-chaos/Chaos/Polarized.lean)), `Chaos.Core.Moments.mehler_resolvent_le` ([`janson-chaos/Chaos/Core/PolarizedExcess.lean`](../../../../janson-chaos/Chaos/Core/PolarizedExcess.lean)), `Chaos.real_squared_excess` / `Chaos.real_squared_excess_strict` ([`janson-chaos/Chaos/Moments.lean`](../../../../janson-chaos/Chaos/Moments.lean)), `fluctuation_identity` / `fluctuation_bound` ([`Grothe/LowerAnalytic/Fluctuation.lean`](../../../../Grothe/LowerAnalytic/Fluctuation.lean)), and `BufferedCubicRadius.lean`.
- **C++17 outward-rounded interval layer (`certify_polarized_entropy_h8.cpp`, author only pending independent cross-family review and replay):** Zero-`<cmath>`, zero-`libm` (`nm -u` verified), `#ifdef NDEBUG #error`, hardware-`FE_UPWARD` `Jet<4>` + `2x2` Gauss–Legendre `BivJet44` certifier producing dyadic `result.json` (`< 300 KB`).
- **Pure zero-float `Fraction` layer (`verify.py` + `30`-control `test_controls.py`, `-IB` & `-IB -O`):** Verifies Python AST zero-float hygiene, C++ zero-`libm` source hygiene, `SHA-256` source provenance, live bindings to `Chaos/Polarized.lean` + landed `G80LC` / `H8GEN` / `JCLODD` receipts, symbolic pure-`Fraction` polynomial proofs of all charge-$0$, charge-$\pm 2$, and $\Psi_5$ Schlömilch + $f_\alpha$ identities across $F(s) = s^{2k}$ ($k = 1..5$) plus exact $u \to 0^+$ matching of `Fluctuation.lean`'s 4-channel ellipsoid weights, all 14 `g80` row strip/cutoff upgrades and Theorem 2 positivity bounds, **100% pure-`Fraction` replay of all 385 `erfc` $g_{k/64}$ nodes and all 9 `P27` Bathtub-Entropy slabs**, and all 3 Conjecture K row tables. `test_controls.py` passes `30/30` controls including live `-DNDEBUG` compile rejection, `nm -u` symbol audit, and all 4 live `--falsify` modes.
- **Exact scope boundary (zero overclaim):**
  - **Asymptotic steps marked as sketches:** The global decay $|F_{m,j}^{(k)}(s)| = O((1 + s)^{-k})$ ($k = 1..4$, and $|F_\Psi^{(3..4)}(s)| = O((1 + s)^{-2}), O((1 + s)^{-3})$) used to verify boundedness of $f_{\alpha_{m,u}}$ in Theorem 1 and Fubini integrability in Theorem 2, and the $I_{Q,1}(A)^2 = \Theta(A^{-6})$ power-law obstruction in Theorem 4(2), are presented as **sketches** (explicit uniform caps on $[s_{\mathrm{tail}}, \infty)$ for the numerical bounds are given in §2.3(3)).
  - On degree-5 `g80` (`#453`), Theorem 1 cuts `JCLODD`'s $\Gamma_{\mathrm{MS},j}$ bound by `4.06x..7.19x` across `P14..P27` and Theorem 3 gives a 1-formula zero-LP, zero-`C6`, zero-Rice full-plane `[0, u_cap_hi(a_27)] x [0, 42]` non-junta odd-quintic closure on `P27 (0.8860)`. Beyond the $u \to 0^+$ limit, uniform scalar curvature $\mu_{5,\mathrm{cert},j}$ without $s$-dependent fiber curvature $\mu_5(s)$ and fourth-chaos defender coupling still loses roughly `3x..20x` against true quintic contents on `P14..P26` and cannot close the moderate/high-$\chi$, high-$u$ non-junta interior (`JCLODD` Theorem 3C, `M_SEARCH.md` / `#453`).
  - On Conjecture K (`#177`), Theorem 4 certifies linear first-variation phase-projection bounds $|\mathcal{L}_{m,K}(X_m; q)|^2$ for $z_1 Q_{1,1}$ and $\bar{z}_1 P_{2,0}$ over pure remote cubic bases $q \in \mathcal{H}_{2,1}$ on `peak`, `flank`, and `upper` ($u \le 0.0463$). Against row `7.2.6`'s net quadratic ledger costs $\kappa_1 = (0.01, 0.03, 0.04)$, decoupled Cauchy–Schwarz charges `505..7,821x D_L(q)` plus `~48..205 ppm` tail at $A_{\mathrm{cut}} = 6$, so it does **not** close the odd sectors (which remain governed by [`research/conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) §7.5 / §8.13).

---

## 2. Theorem 1: Non-Compact Extension of `Chaos.real_polarized_excess_even`, Charge-$0$/$\pm 2$ Schlömilch Inversion, and 14-Row Polarized Entropy Contraction

### 2.1 Non-Compact Bounded-$f$ Extension via Mehler Resolvent

**Lemma 2.1 (Extension of `Chaos.real_polarized_excess_even` to Bounded Continuous $f$ on $[0, \infty)$).** *Let $F \in \mathcal{H}_d(\mathbb{R}^N)$ have unit variance $\mathbb{E}[F^2] = 1$, let $M \in \mathcal{H}_{2m}(\mathbb{R}^N)$ satisfy $1 \le m < d$, and let $\alpha \in C^3(\mathbb{R})$ have polynomial growth $|\alpha^{(r)}(x)| \le C_\alpha(1 + x^{2 p_\alpha})$ ($r \in \{0, 1, 2\}$) and satisfy*
$$
3\alpha'(x) + x\alpha''(x) - \alpha'''(x) \;=\; 4 x\,f(x^2) \qquad (\forall x \in \mathbb{R}) \tag{2.1}
$$
*for a bounded continuous function $f : [0, \infty) \to \mathbb{R}$ ($|f(s)| \le M_f < \infty$ for all $s \ge 0$). Then*
$$
\bigl(\mathbb{E}[M\,\alpha(F)]\bigr)^2
\;\le\; \frac{d}{2(d - m)}\,\mathbb{E}[M^2]\,\int_0^\infty 2 b\,f(b^2)^2\,D_F(b)\,db,
\qquad
D_F(b) \;:=\; \mathbb{E}\bigl[(|F| - b)_+^2\bigr] - \mathbb{E}_{Y \sim \mathcal{N}(0,1)}\bigl[(|Y| - b)_+^2\bigr]. \tag{2.2}
$$

**Proof.** Integrating (2.1) from $0$ to $x$ (`Chaos.Core.Moments.polarized_op_of_deriv3` in [`PolarizedExcess.lean`](../../../../janson-chaos/Chaos/Core/PolarizedExcess.lean)) gives
$$
\mathcal{T}\alpha(x) \;:=\; 2\alpha(x) + x\alpha'(x) - \alpha''(x) \;=\; c_0 + 2\int_0^{x^2} f(t)\,dt,
\qquad
c_0 := 2\alpha(0) - \alpha''(0). \tag{2.3}
$$
Split $\alpha = \alpha_{\mathrm{even}} + \alpha_{\mathrm{odd}}$ into its even and odd parts. Since $\mathcal{T}$ commutes with $x \mapsto -x$ and the right-hand side of (2.3) is even, $\mathcal{T}\alpha_{\mathrm{odd}} \equiv 0$; applying [`Chaos.Core.Moments.mehler_resolvent_le`](../../../../janson-chaos/Chaos/Core/PolarizedExcess.lean) (`B_max = 0`) to the polynomial-growth $C^2$ function $\alpha_{\mathrm{odd}}$ gives $|\alpha_{\mathrm{odd}}(x)| \le 0$, so $\alpha$ is necessarily even ($\alpha'(0) = 0$).

For each integer $R \ge 1$, choose a smooth cutoff $\chi_R : [0, \infty) \to [0, 1]$ with $\chi_R \equiv 1$ on $[0, R]$ and $\chi_R \equiv 0$ on $[2R, \infty)$, and set $f_R(t) := \chi_R(t)\,f(t)$ (continuous, supported on $[0, 2R]$, $|f_R(t)| \le |f(t)| \le M_f$) and $g_R(x) := c_0 + 2\int_0^{x^2} f_R(t)\,dt \in C^2(\mathbb{R})$. Define the Mehler-resolvent potential
$$
\alpha_R(x) \;:=\; \int_0^1 s\,\mathbb{E}_{Y \sim \mathcal{N}(0,1)}\Bigl[g_R\bigl(s x + \sqrt{1 - s^2}\,Y\bigr)\Bigr]\,ds. \tag{2.4}
$$
Because $g_R \in C^2(\mathbb{R})$ has quadratic growth $|g_R(z)| \le |c_0| + 2 M_f z^2$, $|g_R'(z)| = 4|z f_R(z^2)| \le 4 M_f |z|$, and $g_R'(z) = 0$ for $|z| \ge \sqrt{2R}$ ($g_R''$ compactly supported!), differentiating under the integral sign gives $\alpha_R \in C^3(\mathbb{R})$ with quadratic polynomial growth, and integration by parts in $Y \sim \mathcal{N}(0,1)$ alongside $\partial_s \mathbb{E}_Y[g_R(s x + \sqrt{1-s^2} Y)]$ yields $\mathcal{T}\alpha_R(x) = g_R(x)$ everywhere on $\mathbb{R}$, hence $3\alpha_R'(x) + x\alpha_R''(x) - \alpha_R'''(x) = g_R'(x) = 4 x f_R(x^2)$. Applying the proved Lean theorem [`Chaos.real_polarized_excess_even`](../../../../janson-chaos/Chaos/Polarized.lean) to $\alpha_R$ and $f_R$ yields for every $R \ge 1$:
$$
\bigl(\mathbb{E}[M\,\alpha_R(F)]\bigr)^2
\;\le\; \frac{d}{2(d - m)}\,\mathbb{E}[M^2]\,\int_0^\infty 2 b\,f_R(b^2)^2\,D_F(b)\,db
\;\le\; \frac{d}{2(d - m)}\,\mathbb{E}[M^2]\,\int_0^\infty 2 b\,f(b^2)^2\,D_F(b)\,db, \tag{2.5}
$$
since $D_F(b) \ge 0$ (`Chaos.real_squared_excess`) and $f_R(b^2)^2 \le f(b^2)^2$. Finally, put $\delta_R := \alpha - \alpha_R \in C^2(\mathbb{R})$ and $\Delta g_R(x) := 2\int_0^{x^2}(f(t) - f_R(t))\,dt$. By (2.3) and $\mathcal{T}\alpha_R = g_R$, $\mathcal{T}\delta_R = \Delta g_R$, while the same Mehler formula $\tilde{\delta}_R(x) := \int_0^1 s\,\mathbb{E}_Y[\Delta g_R(s x + \sqrt{1-s^2} Y)]\,ds$ satisfies $\mathcal{T}(\delta_R - \tilde{\delta}_R) \equiv 0$, so `mehler_resolvent_le` gives $\delta_R(x) \equiv \tilde{\delta}_R(x)$. Since $|\Delta g_R(z)| \le 2 M_f z^2$ uniformly in $R$ and $\Delta g_R(z) = 0$ for $|z| \le \sqrt{R}$, we have $|\alpha(x) - \alpha_R(x)| \le \int_0^1 s\,\mathbb{E}_Y[2 M_f(s x + \sqrt{1-s^2} Y)^2]\,ds \le M_f(x^2 + 1)$ uniformly in $R \ge 1$ and $\alpha_R(x) \to \alpha(x)$ pointwise for every $x \in \mathbb{R}$ as $R \to \infty$. Since $|M(X)\,\alpha_R(F(X))| \le |M(X)|\,(|\alpha(F(X))| + M_f(F(X)^2 + 1)) \in L^1(\gamma_N)$, Dominated Convergence gives $\mathbb{E}[M\,\alpha_R(F)] \to \mathbb{E}[M\,\alpha(F)]$; letting $R \to \infty$ in (2.5) proves (2.2). $\square$

---

### 2.2 Charge-$0$ & Charge-$\pm 2$ Schlömilch Decompositions and Closed-Form Differential Inverses

Recall from `H8GEN` §4 (`PROOF.md` eqs. (4.1)–(4.5)) and `JCLODD` §4.1 that for any remote cubic polynomial $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ of squared norm $u = \|q\|_2^2 > 0$ (when $u = 0$, $F_{m,j}(0) = 0$ makes $\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}} \equiv 0$), writing $q_0 := q / \sqrt{u}$, $U := |q_0|^2$, $\chi := \mathbb{E}[U^2] - 2 \in [0, 42]$, and $F_\theta := \sqrt{2}\,\operatorname{Re}(e^{-i\theta} q_0) = \sqrt{\frac{2}{u}}\,\operatorname{Re}(e^{-i\theta} q) \in \mathcal{H}_3(\mathbb{R}^{2(n-1)})$ ($\mathbb{E}[F_\theta^2] = 1$ for every $\theta \in [0, 2\pi)$ since $\mathbb{E}[q_0^2] = 0$), the 5-mode remote odd-quintic linear content functional takes the form
$$
\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q)
\;=\; \sum_{m=0}^4 \mathbb{E}_y\Bigl[\operatorname{Re}\bigl(\overline{x_m(y)}\,\Phi_{m,j}(q(y))\bigr)\Bigr], \tag{2.6}
$$
where $(x_0, x_1, x_2, x_3, x_4) \in \mathcal{H}_{2,2} \oplus \mathcal{H}_{3,1} \oplus \mathcal{H}_{1,1} \oplus \mathcal{H}_{2,0} \oplus \mathcal{H}_{0,2}$, $F_{m,j}(s) := G_{m,j}(s) - G_{m,j}(0)$ ($F_{m,j}(-s) = F_{m,j}(s)$, $F_{m,j}(0) = F_{m,j}'(0) = F_{m,j}'''(0) = 0$), $\Phi_{0,j}(w) = F_{0,j}(|w|)$, $\Phi_{2,j}(w) = F_{2,j}(|w|)$, $\Phi_{1,j}(w) = e^{+2i\arg w} F_{1,j}(|w|)$, $\Phi_{3,j}(w) = e^{+2i\arg w} F_{3,j}(|w|)$, and $\Phi_{4,j}(w) = e^{-2i\arg w} F_{4,j}(|w|)$.

**Theorem 1 (5-Mode Polarized Holomorphic Entropy Contraction & $u \to 0^+$ Ellipsoid Limit).** *Fix any row $j \in \{0.8300, \dots, 0.8860\}$ (`P14..P27`), and for each $m \in \{0, 1, 2, 3, 4\}$ define on $s > 0$ (extended continuously to $s = 0$ via $\lim_{s \to 0^+} \frac{F_{m,j}'(s)}{s} = F_{m,j}''(0)$ and $\lim_{s \to 0^+} \frac{F_{m,j}'''(s)}{s} = F_{m,j}^{(4)}(0)$):*
$$
\Phi_{m,1}(s) \;:=\; \begin{cases}
3\dfrac{F_{m,j}'(s)}{s} + 5 F_{m,j}''(s) + s F_{m,j}'''(s), & m \in \{0, 2\}\text{ (charge }0\text{)}, \\[8pt]
9\dfrac{F_{m,j}'(s)}{s} + 7 F_{m,j}''(s) + s F_{m,j}'''(s), & m \in \{1, 3, 4\}\text{ (charge }\pm 2\text{)},
\end{cases}
\qquad
\Phi_{m,3}(s) \;:=\; \begin{cases}
3\dfrac{F_{m,j}'''(s)}{s} + F_{m,j}^{(4)}(s), & m \in \{0, 2\}, \\[8pt]
5\dfrac{F_{m,j}'''(s)}{s} + F_{m,j}^{(4)}(s), & m \in \{1, 3, 4\},
\end{cases} \tag{2.7}
$$
*and for every $A \ge 0$ set*
$$
I_{m,1}(A) \;:=\; \frac{1}{8}\int_0^{\pi/2} \sin\psi\,\Phi_{m,1}(A\sin\psi)\,d\psi,
\qquad
I_{m,3}(A) \;:=\; \frac{1}{16}\int_0^{\pi/2} \sin^3\psi\,\Phi_{m,3}(A\sin\psi)\,d\psi. \tag{2.8}
$$
*Then:*
1. *(Exact circular Schlömilch + $f_\alpha$ differential-inverse identity):* *For every $u > 0$, define the even $C^4(\mathbb{R})$ profiles ($c_u := \sqrt{u/2}$)*
   $$
   \alpha_{m,u}(x) \;:=\; \begin{cases}
   x\displaystyle\int_0^{\pi/2} c_u\,F_{m,j}'(c_u x\sin\psi)\,d\psi, & m \in \{0, 2\}, \\[10pt]
   x\displaystyle\int_0^{\pi/2} c_u\left(F_{m,j}'(s) + \frac{2 F_{m,j}(s)}{s}\right)\!\Big|_{s = c_u x\sin\psi}\,d\psi, & m \in \{1, 3, 4\}.
   \end{cases} \tag{2.9}
   $$
   *Then for every $q \in \mathbb{C}$ ($F_\theta = \sqrt{2/u}\,\operatorname{Re}(e^{-i\theta} q)$),*
   $$
   \Phi_{m,j}(q) \;=\; \frac{1}{2\pi}\int_0^{2\pi} e^{i\sigma_m\theta}\,\alpha_{m,u}(F_\theta)\,d\theta,
   \qquad
   (\sigma_0, \sigma_1, \sigma_2, \sigma_3, \sigma_4) := (0, +2, 0, +2, -2), \tag{2.10}
   $$
   *and $\alpha_{m,u}$ satisfies $3\alpha_{m,u}'(x) + x\alpha_{m,u}''(x) - \alpha_{m,u}'''(x) = 4 x\,f_{\alpha_{m,u}}(x^2)$ everywhere on $\mathbb{R}$ with the bounded continuous function*
   $$
   f_{\alpha_{m,u}}(b^2) \;=\; u\,\Bigl(I_{m,1}\bigl(\sqrt{\tfrac{u}{2}}\,b\bigr) - u\,I_{m,3}\bigl(\sqrt{\tfrac{u}{2}}\,b\bigr)\Bigr) \qquad (\forall b \ge 0). \tag{2.11}
   $$
2. *(All-dimension polarized radial deficit bound & fourth-cumulant contraction):* *With the weights*
   $$
   \bigl(\gamma_0,\; \gamma_1,\; \gamma_2,\; \gamma_3,\; \gamma_4\bigr)
   \;:=\; \left(\frac{3}{2},\; \frac{3}{4},\; \frac{3}{4},\; \frac{3}{8},\; \frac{3}{8}\right), \tag{2.12}
   $$
   *every dimension $n \ge 2$, every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ of energy $u = \|q\|_2^2 > 0$, and every $\mathbf{x}_{\mathrm{rem}} = (x_0, \dots, x_4)$ satisfy*
   $$
   \sup_{\mathbf{x}_{\mathrm{rem}}} \left[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q) - \mu_{5,\mathrm{cert},j}\|\mathbf{x}_{\mathrm{rem}}\|_2^2\right]
   \;\le\; \int_0^\infty \frac{2\sum_{m=0}^4 \gamma_m\,f_{\alpha_{m,u}}(2c)^2}{4\,\mu_{5,\mathrm{cert},j}}\,\bigl(\mathbb{E}[\Phi_c(U)] - g_c\bigr)\,dc
   \;\le\; \frac{\Gamma_{\mathrm{ent},j}(u)\,\chi\,u^2}{4\,\mu_{5,\mathrm{cert},j}}, \tag{2.13}
   $$
   *where $\Gamma_{\mathrm{ent},j}(u) := \sup_{A \ge 0} \frac{1}{4}\sum_{m=0}^4 \gamma_m\bigl(I_{m,1}(A) - u\,I_{m,3}(A)\bigr)^2$, and $\sup_{u \in [0, u_{\mathrm{cap,hi}}(a_p)]} \Gamma_{\mathrm{ent},j}(u) = \sup_{A \ge 0} \max_{u \in \{0, u_{\mathrm{cap,hi}}(a_p)\}} \frac{1}{4}\sum_{m=0}^4 \gamma_m\bigl(I_{m,1}(A) - u\,I_{m,3}(A)\bigr)^2 \le \Gamma_{\mathrm{ent},j}^{\mathrm{hi}}$ (Table 1 in §6).*
3. *(Exact $u \to 0^+$ limit matching `Fluctuation.lean`'s ellipsoid):* *At $A = 0$ and $u \to 0^+$, $I_{m,1}(0) = 2 g_{m,2,j}$ for $m \in \{0, 2\}$ and $I_{m,1}(0) = 4 g_{m,2,j}$ for $m \in \{1, 3, 4\}$ ($g_{m,2,j} := \frac{1}{2} F_{m,j}''(0)$), so*
   $$
   \Bigl(\tfrac{1}{4}\gamma_m\,I_{m,1}(0)^2\Bigr)_{m=0}^4
   \;=\; \left(\frac{3}{2}g_{0,2,j}^2,\; 3 g_{1,2,j}^2,\; \frac{3}{4}g_{2,2,j}^2,\; \frac{3}{2}g_{3,2,j}^2,\; \frac{3}{2}g_{4,2,j}^2\right), \tag{2.14}
   $$
   *matching every channel coefficient of `Fluctuation.lean`'s 4-channel fourth-moment ellipsoid (`JCLODD` eq. (4.2)) as $u \to 0^+$ (for finite $u > 0$, the uniform-curvature bound (2.13) still loses roughly `3x..20x` against true quintic contents on lower rows; `#453`).*

**Proof.**
1. Write $q = c_u R e^{i\phi}$ ($R \ge 0$, $s = c_u R$), so $F_\theta = R\cos(\theta - \phi)$ and $\widetilde{F}(R) := F_{m,j}(c_u R)$ is smooth and even with $\widetilde{F}(0) = \widetilde{F}'(0) = 0$. Parametrize the positive unit octant $S^2_{\ge 0} = \{(\xi_1, \xi_2, \xi_3) \in S^2 : \xi_1, \xi_2, \xi_3 \ge 0\}$ (total area $\frac{\pi}{2}$) by $(\xi_1, \xi_2, \xi_3) = (\cos\vartheta\cos\psi, \cos\vartheta\sin\psi, \sin\vartheta)$ for $(\vartheta, \psi) \in [0, \frac{\pi}{2}]^2$, with surface-area element $d\Omega = \cos\vartheta\,d\vartheta\,d\psi$. By Archimedes' hat-box theorem, the coordinate $\xi_2 = \cos\vartheta\sin\psi \in [0, 1]$ is uniformly distributed on $[0, 1]$ under the normalized measure $\frac{2}{\pi}\cos\vartheta\,d\vartheta\,d\psi$.
   - *For $m \in \{0, 2\}$ ($\sigma_m = 0$):* Substituting $\theta = \phi + \vartheta$ and using $\alpha_{m,u}(x) = x\int_0^{\pi/2}\widetilde{F}'(x\sin\psi)\,d\psi$ gives
     $$
     \frac{2}{\pi}\int_0^{\pi/2} \alpha_{m,u}(R\cos\vartheta)\,d\vartheta
     \;=\; R \cdot \frac{2}{\pi}\int_0^{\pi/2}\!\!\int_0^{\pi/2} \widetilde{F}'(R\cos\vartheta\sin\psi)\,\cos\vartheta\,d\psi\,d\vartheta
     \;=\; R\int_0^1 \widetilde{F}'(R\xi_2)\,d\xi_2 \;=\; \widetilde{F}(R) - \widetilde{F}(0) \;=\; F_{m,j}(c_u R).
     $$
   - *For $m \in \{1, 3, 4\}$ ($\sigma_m = \pm 2$):* By evenness of $\alpha_{m,u}$, $\frac{1}{2\pi}\int_0^{2\pi} e^{\pm 2i\theta}\alpha_{m,u}(R\cos(\theta - \phi))\,d\theta = e^{\pm 2i\phi}\cdot\frac{2}{\pi}\int_0^{\pi/2}(2\cos^2\vartheta - 1)\alpha_{m,u}(R\cos\vartheta)\,d\vartheta$. Factoring $R\cos\vartheta\,d\vartheta\,d\psi = R\,d\Omega$ from $\alpha_{m,u}(R\cos\vartheta)$ leaves the weight $2\cos^2\vartheta - 1 = 2(\xi_1^2 + \xi_2^2) - 1$; by rotational symmetry of $S^2_{\ge 0}$ in $(\xi_1, \xi_3)$ at fixed $\xi_2 = u_2 \in [0, 1]$, $\mathbb{E}[\xi_1^2 \mid \xi_2 = u_2] = \frac{1 - u_2^2}{2}$ and hence $\mathbb{E}[2(\xi_1^2 + \xi_2^2) - 1 \mid \xi_2 = u_2] = (1 - u_2^2) + 2 u_2^2 - 1 = u_2^2$. Applying Archimedes' hat-box marginal $\xi_2 = u_2 \sim \mathrm{Unif}[0, 1]$ gives
     $$
     \frac{2}{\pi}\int_0^{\pi/2} (2\cos^2\vartheta - 1)\,\alpha_{m,u}(R\cos\vartheta)\,d\vartheta
     \;=\; R\int_0^1 u_2^2\left(\widetilde{F}'(R u_2) + \frac{2\widetilde{F}(R u_2)}{R u_2}\right) du_2
     \;=\; \int_0^1 \frac{d}{du_2}\Bigl[u_2^2\,\widetilde{F}(R u_2)\Bigr]\,du_2
     \;=\; \widetilde{F}(R),
     $$
     proving (2.10) for all $C^4$ even functions $F_{m,j}$ with $F_{m,j}(0) = 0$.
   - *Derivation of (2.11):* Write $\alpha_{m,u}(x) = x\int_0^{\pi/2} H_m(x\sin\psi)\,d\psi$, where $H_m(t) = c_u F_{m,j}'(c_u t)$ for $m \in \{0, 2\}$ and $H_m(t) = c_u\bigl(F_{m,j}'(c_u t) + \frac{2 F_{m,j}(c_u t)}{c_u t}\bigr)$ for $m \in \{1, 3, 4\}$. Since $H_m$ is odd and $C^3$ on $\mathbb{R}$, differentiating under the integral sign gives ($t := x\sin\psi$):
     $$
     \begin{aligned}
     \alpha_{m,u}'(x)  &\;=\; \int_0^{\pi/2}\bigl(H_m(t) + t H_m'(t)\bigr)\,d\psi, \\
     \alpha_{m,u}''(x) &\;=\; \int_0^{\pi/2}\sin\psi\,\bigl(2 H_m'(t) + t H_m''(t)\bigr)\,d\psi, \\
     \alpha_{m,u}'''(x) &\;=\; \int_0^{\pi/2}\sin^2\psi\,\bigl(3 H_m''(t) + t H_m'''(t)\bigr)\,d\psi.
     \end{aligned} \tag{2.15}
     $$
     Hence $\frac{3\alpha_{m,u}'(b) + b\alpha_{m,u}''(b) - \alpha_{m,u}'''(b)}{4 b} = \frac{1}{4}\int_0^{\pi/2}\sin\psi\,\frac{3 H_m(t)}{t}\,d\psi + \frac{1}{4}\int_0^{\pi/2}\sin\psi\,\bigl(5 H_m'(t) + t H_m''(t)\bigr)\,d\psi - \frac{1}{4}\int_0^{\pi/2}\sin^3\psi\,\frac{3 H_m''(t) + t H_m'''(t)}{t}\,d\psi$ (since $\frac{1}{b} = \frac{\sin\psi}{t}$ and $\frac{\sin^2\psi}{b} = \frac{\sin^3\psi}{t}$). Substituting $s = c_u t = \sqrt{u/2}\,b\sin\psi$ ($c_u^2 = \frac{u}{2}$, $c_u^4 = \frac{u^2}{4}$):
     - For $m \in \{0, 2\}$ ($H_m(t) = c_u F'(s)$): $\frac{3 H_m(t)}{t} + 5 H_m'(t) + t H_m''(t) = c_u^2\bigl(3\frac{F'(s)}{s} + 5 F''(s) + s F'''(s)\bigr) = \frac{u}{2}\Phi_{m,1}(s)$, and $\frac{3 H_m''(t) + t H_m'''(t)}{t} = c_u^4\bigl(3\frac{F'''(s)}{s} + F^{(4)}(s)\bigr) = \frac{u^2}{4}\Phi_{m,3}(s)$.
     - For $m \in \{1, 3, 4\}$ ($H_m(t) = c_u(F'(s) + \frac{2 F(s)}{s})$): direct expansion cancels **all** $F(s)/s^2$, $F(s)/s^3$, and $F(s)/s^4$ terms identically:
       $$
       \frac{3}{s}\Bigl(F' + \frac{2F}{s}\Bigr) + 5\Bigl(F'' + \frac{2F'}{s} - \frac{2F}{s^2}\Bigr) + s\Bigl(F''' + \frac{2F''}{s} - \frac{4F'}{s^2} + \frac{4F}{s^3}\Bigr)
       \;=\; 9\frac{F'(s)}{s} + 7 F''(s) + s F'''(s) \;=\; \Phi_{m,1}(s),
       $$
       where the $F$ coefficient is $\frac{6 - 10 + 4}{s^2} = 0$ and the $\frac{F'}{s}$ coefficient is $3 + 10 - 4 = 9$; and similarly
       $$
       \frac{3}{s}\Bigl(F''' + \frac{2F''}{s} - \frac{4F'}{s^2} + \frac{4F}{s^3}\Bigr) + \Bigl(F^{(4)} + \frac{2F'''}{s} - \frac{6F''}{s^2} + \frac{12F'}{s^3} - \frac{12F}{s^4}\Bigr)
       \;=\; 5\frac{F'''(s)}{s} + F^{(4)}(s) \;=\; \Phi_{m,3}(s),
       $$
       where the $F$, $F'$, and $F''$ singular coefficients are $\frac{12 - 12}{s^4} = 0$, $\frac{-12 + 12}{s^3} = 0$, and $\frac{6 - 6}{s^2} = 0$! Multiplying by $\frac{1}{4}\cdot\frac{u}{2} = \frac{u}{8}$ and $-\frac{1}{4}\cdot\frac{u^2}{4} = -\frac{u^2}{16}$ yields (2.11) (also verified symbolically across $F(s) = s^{2k}$, $k = 1..5$, in [`verify.py`](../../code/polarized-entropy-h8-gemini-753f/verify.py) lines 460–545). *Asymptotic decay (sketch):* using the radial bump decomposition of §2.3(3) ($|A_+(z_1; s_0)| \ge \frac{1}{2} a_{0,j} s_0$ on $|z_1| \le R_0 = r_0/2$ and Gaussian suppression $e^{-|z_1|^2}$ on $|z_1| \ge R_0 - 1$), $|F_{m,j}^{(k)}(s)| = O((1 + s)^{-k})$ as $s \to \infty$ ($k = 1..4$), so $\Phi_{m,1}$ and $\Phi_{m,3}$ are bounded and continuous on $[0, \infty)$, $f_{\alpha_{m,u}}$ is bounded and continuous on $[0, \infty)$, and $|\alpha_{m,u}^{(0..2)}(x)|$ has linear/bounded polynomial growth.
2. Substituting (2.10) into $\mathbb{E}[\operatorname{Re}(\overline{x_m}\,\Phi_{m,j}(q))]$ and applying Fubini's theorem gives
   $$
   \mathbb{E}\Bigl[\operatorname{Re}\bigl(\overline{x_m(y)}\,\Phi_{m,j}(q(y))\bigr)\Bigr]
   \;=\; \frac{1}{2\pi}\int_0^{2\pi} \mathbb{E}\Bigl[W_{m,\theta}(y)\,\alpha_{m,u}\bigl(F_\theta(y)\bigr)\Bigr]\,d\theta,
   \qquad
   W_{m,\theta}(y) \;:=\; \operatorname{Re}\bigl(e^{i\sigma_m\theta}\overline{x_m(y)}\bigr). \tag{2.16}
   $$
   Each real polynomial $W_{m,\theta}$ lies in $\mathcal{H}_{2 k_m}(\mathbb{R}^{2(n-1)})$ ($k_0 = k_1 = 2$ for $\mathcal{H}_{2,2}, \mathcal{H}_{3,1}$; $k_2 = k_3 = k_4 = 1$ for $\mathcal{H}_{1,1}, \mathcal{H}_{2,0}, \mathcal{H}_{0,2}$, via `Chaos.complexWickPolynomial_mem`), and satisfies:
   - For $m \in \{0, 2\}$ ($\sigma_m = 0$): $\mathbb{E}[W_{m,\theta}^2] = \mathbb{E}[(\operatorname{Re} x_m)^2] \le \mathbb{E}[|x_m|^2] = \|x_m\|_2^2$;
   - For $m \in \{1, 3, 4\}$ ($x_m \in \mathcal{H}_{p,r}$ with $p - r \in \{+2, -2\} \ne 0$): $U(1)$ gauge invariance $y \mapsto e^{i\phi} y$ gives $\mathbb{E}[x_m^2] = e^{2i(p-r)\phi}\mathbb{E}[x_m^2] \implies \mathbb{E}[x_m^2] = 0$, hence for **every** $\theta \in [0, 2\pi)$,
     $$
     \mathbb{E}\bigl[W_{m,\theta}^2\bigr]
     \;=\; \frac{1}{2}\mathbb{E}|x_m|^2 + \frac{1}{2}\operatorname{Re}\bigl(e^{2i\sigma_m\theta}\overline{\mathbb{E}[x_m^2]}\bigr)
     \;=\; \frac{1}{2}\|x_m\|_2^2. \tag{2.17}
     $$
   Applying Jensen's inequality over $\frac{d\theta}{2\pi}$ to (2.16), invoking Lemma 2.1 at $d = 3, m = k_m$ ($\frac{3}{2(3 - 2)} = \frac{3}{2}$ for $k_m = 2$; $\frac{3}{2(3 - 1)} = \frac{3}{4}$ for $k_m = 1$, multiplied by $\frac{1}{2}$ from (2.17) when $m \in \{1, 3, 4\}$ to give $\gamma_m$ in (2.12)), and identifying $\frac{1}{2\pi}\int_0^{2\pi} D_{F_\theta}(b)\,d\theta = \mathbb{E}[\Phi_{b^2/2}(U)] - g_{b^2/2}$ (`JCLODD` Theorem 1(i)) yields
   $$
   \Bigl|\mathbb{E}\bigl[\operatorname{Re}(\overline{x_m}\,\Phi_{m,j}(q))\bigr]\Bigr|^2
   \;\le\; \gamma_m\,\|x_m\|_2^2\,\int_0^\infty 2 b\,f_{\alpha_{m,u}}(b^2)^2\,\bigl(\mathbb{E}[\Phi_{b^2/2}(U)] - g_{b^2/2}\bigr)\,db. \tag{2.18}
   $$
   Maximizing $\sum_{m=0}^4 \bigl(a_m \|x_m\|_2 - \mu_{5,\mathrm{cert},j}\|x_m\|_2^2\bigr) = \sum_{m=0}^4 \frac{a_m^2}{4\mu_{5,\mathrm{cert},j}}$ and substituting $c = b^2/2$ ($b\,db = dc$) yields the first inequality of (2.13); pulling out $\sup_{c > 0} \sum_{m=0}^4 \gamma_m (f_{\alpha_{m,u}}(2c)/u)^2 = 4\Gamma_{\mathrm{ent},j}(u)$ and using $\int_0^\infty (\mathbb{E}[\Phi_c(U)] - g_c)\,dc = \frac{1}{8}\chi$ (`JCLODD` eq. (2.3)) yields $\frac{2 \cdot 4\Gamma_{\mathrm{ent},j}(u) u^2}{4\mu_{5,\mathrm{cert},j}}\cdot\frac{\chi}{8} = \frac{\Gamma_{\mathrm{ent},j}(u)\,\chi\,u^2}{4\mu_{5,\mathrm{cert},j}}$. Because $u \mapsto (I_{m,1}(A) - u\,I_{m,3}(A))^2$ is convex in $u$ at every fixed $A \ge 0$, $\sum_{m=0}^4 \gamma_m(I_{m,1}(A) - u I_{m,3}(A))^2$ attains its maximum over $u \in [0, u_{\mathrm{cap,hi}}(a_p)]$ at $\{0, u_{\mathrm{cap,hi}}(a_p)\}$.
3. At $A = 0$, $F_{m,j}''(0) = 2 g_{m,2,j}$ gives $\Phi_{m,1}(0) = 8(2 g_{m,2,j}) = 16 g_{m,2,j}$ for $m \in \{0, 2\}$ ($I_{m,1}(0) = \frac{1}{8}\cdot 1\cdot 16 g_{m,2,j} = 2 g_{m,2,j}$) and $\Phi_{m,1}(0) = 16(2 g_{m,2,j}) = 32 g_{m,2,j}$ for $m \in \{1, 3, 4\}$ ($I_{m,1}(0) = \frac{1}{8}\cdot 1\cdot 32 g_{m,2,j} = 4 g_{m,2,j}$), yielding (2.14). $\square$

---

### 2.3 Shifted-Polar `Jet<4>` + `2x2` Gauss–Legendre `BivJet44` Enclosures and $r_* \ge 16$ Tail Caps

In [`certify_polarized_entropy_h8.cpp`](../../code/polarized-entropy-h8-gemini-753f/certify_polarized_entropy_h8.cpp) (§5–§6):
1. **Shifted-polar `Jet<4>` / `Jet<5>` + `2x2` GL quadrature on $r_* \in [0, 16]$:** Writing $z_1 = -r_* + \rho e^{i\phi}$ ($s = \psi_j(r_*) = \frac{r_* g_j(r_*^2)}{a_{0,j} + a_{2,j} r_*^2}$, rational half-angle $w = \tan(\phi/2) \in [0, 1]$), both $A_+(z_1; \psi_j(r_*)) / \rho = A_{t,\mathrm{re}} + i A_{t,\mathrm{im}}$ and $|A_+(z_1; \psi_j(r_*))| = \rho\sqrt{A_{t,\mathrm{re}}^2 + A_{t,\mathrm{im}}^2}$ are $C^\infty$-smooth across $\rho = 0$ with $A_{t,\mathrm{re}}^2 + A_{t,\mathrm{im}}^2 > 0$ everywhere. Using recursive bivariate Taylor jets `JetT<4, JetT<NR, I>>` (with exact algebraic `apos_re` and `mon_re` value intersections on $A_{t,\mathrm{re}}$ and adaptive order-graded per-cell Peano error caps), each $(\rho, w)$ cell is integrated by `2x2` Gauss–Legendre quadrature with exact 4th-order Peano kernel remainder $\frac{4}{45}\bigl(h_\rho^4 |c_{4,\rho}| + h_w^4 |c_{4,w}|\bigr)$ per unit cell area, plus outer radial tail $\rho \ge \rho_{\max}$ where $R_{\mathrm{tail}} = \rho_{\max} - r_b \ge 8.5$ ($e^{-8.5^2} < 4.2\cdot 10^{-32}$). On $r_* \in [0, 16)$, interval wrapping across $[r_a, r_b]$ is eliminated by evaluating `Jet<4>` at the slab midpoint $r_m = \frac{1}{2}(r_a + r_b)$ together with `Jet<5>` on $[r_a, r_b]$ and intersecting with the Lagrange Taylor enclosure $g_k(r_m + \tau) \in \sum_{j=0}^{4-k}\binom{k+j}{k} g_{k+j}(r_m)\tau^j + \binom{5}{k} g_{5,[r_a, r_b]}\tau^{5-k}$ ($|\tau| \le \max(r_b - r_m, r_m - r_a)$, $k = 0..4$).
2. **4th-order triangular series reversion & origin even-symmetry MVT hulls:** On each $r_*$-slab, the `Jet<4>` Taylor coefficients $(g_1, g_2, g_3, g_4)$ of $G_{m,j}(\psi_j(r_*))$ (and $\Psi_{5,j}(\psi_j(r_*))$) and $(s_1, s_2, s_3, s_4)$ of $\psi_j(r_*)$ ($s_1 = \psi_j'(r_*) > 0$) convert to $(F', F'', F''', F^{(4)}) = (f_1, 2 f_2, 6 f_3, 24 f_4)$ via $f_1 = g_1/s_1$, $f_2 = (g_2 - f_1 s_2)/s_1^2$, $f_3 = (g_3 - f_1 s_3 - 2 f_2 s_1 s_2)/s_1^3$, $f_4 = (g_4 - f_1 s_4 - f_2(2 s_1 s_3 + s_2^2) - 3 f_3 s_1^2 s_2)/s_1^4$. On the origin slabs $r_* \in [0, \frac{1}{4}]$ (`64` slabs of step $\frac{1}{256}$ on `P27`, `16` slabs of step $\frac{1}{64}$ on the remaining rows), even symmetry $F(-s) = F(s)$ implies $F'(0) = F'''(0) = 0$, so by the Mean Value Theorem $\frac{F'(s)}{s} = \int_0^1 F''(\tau s)\,d\tau \in \operatorname{hull}_{[0, s]} F''$ and $\frac{F'''(s)}{s} = \int_0^1 F^{(4)}(\tau s)\,d\tau \in \operatorname{hull}_{[0, s]} F^{(4)}$ enclose $\Phi_{m,1}(s), \Phi_{m,3}(s), \Phi_{\Psi,3}(s)$ cleanly with zero $0/0$ division.
3. **Analytical $r_* \ge 16$ ($s \ge s_{\mathrm{tail}} = \psi_j(16) > 180$) fixed-$s_0$ bump caps & 3-zone far-$A$ bound:** To bound $G_{m,j}^{(1..4)}(s_0)$ (and $\Psi_{5,j}^{(3..4)}(s_0)$) at any fixed $s_0 = \psi_j(r_0)$ with $r_0 \ge 16$ ($T_0 = r_0^2 \ge 256$), fix an $s$-independent smooth $C^4$ radial bump $\chi_{R_0}(|z_1|)$ ($R_0 := \frac{1}{2} r_0 \ge 8$) equal to $1$ on $|z_1| \le R_0 - 1$ and $0$ on $|z_1| \ge R_0$, and split $G_{m,j}(s) = G_{m,\mathrm{in},R_0}(s) + G_{m,\mathrm{out},R_0}(s)$ for $s$ near $s_0$:
   - Clearing denominators of $\frac{1}{2}\psi_j(r_0) - \tilde{\psi}_j(r_0/2)$ gives the cubic $q_1 T_0 + q_2 T_0^2 + q_3 T_0^3 > 0$ (verified positive across all 14 rows for all $T_0 \ge 256$), so on $|z_1| \le R_0$ we have $|A_+(z_1; s_0)| \ge s_0 a_{0,j} - a_{0,j}\tilde{\psi}_j(R_0) \ge \frac{1}{2} a_{0,j} s_0 =: M(s_0)$.
   - For any $w(s) = U + s V \in \mathbb{C} \setminus \{0\}$ ($\hat{w}(s) = w(s)/|w(s)| = e^{i\Theta(s)}$), $\Theta'(s) = \frac{\operatorname{Im}(\bar{U} V)}{|w(s)|^2}$ has $s$-independent numerator $\kappa = \operatorname{Im}(\bar{U} V)$, $|N'|/N \le 2|V|/|w|$, $N''/N \le 2|V|^2/|w|^2$, and $N''' \equiv 0$, yielding $|\Theta'| \le |V|/|w|$, $|\Theta''| \le 2(|V|/|w|)^2$, $|\Theta'''| \le 10(|V|/|w|)^3$, $|\Theta^{(4)}| \le 72(|V|/|w|)^4$, and hence
     $$
     |\hat{w}'| \le \frac{|V|}{|w|}, \qquad
     |\hat{w}''| \le \frac{3|V|^2}{|w|^2}, \qquad
     |\hat{w}'''| \le \frac{17|V|^3}{|w|^3}, \qquad
     |\hat{w}^{(4)}| \le \frac{137|V|^4}{|w|^4}, \tag{2.19}
     $$
     while $\frac{d}{ds}|w(s)| = \operatorname{Re}(\overline{\hat{w}(s)}\,V)$ gives $\bigl|\frac{d^3}{ds^3}|w|\bigr| \le \frac{3|V|^3}{|w|^2}$ and $\bigl|\frac{d^4}{ds^4}|w|\bigr| \le \frac{17|V|^4}{|w|^3}$. Bounding $|E_{\mathrm{odd},m}(z_1)| \le \frac{3}{2} + T + T^2$ and $|D_j(z_1)| \le a_{0,j} + a_{2,j} T$ ($\mathbb{E}[T^p] = p!$), while noting that on $\{|z_1| \ge R_0 - 1 \ge 7\}$ the Gaussian factor $e^{-|z_1|^2} \le e^{-36.75} e^{-|z_1|^2/4} < 1.1\cdot 10^{-16} e^{-|z_1|^2/4}$ suppresses $G_{m,\mathrm{out},R_0}^{(1..4)}(s_0)$ below $10^{-11} < 10^{-6}$, yields certified uniform tail caps on $s \ge s_{\mathrm{tail}}$. For $A \ge A_{\mathrm{limit}} \ge 4 s_{\mathrm{tail}} > 720$, splitting $s = A\sin\psi$ into $[0, 8]$, $[8, s_{\mathrm{tail}}]$, and $[s_{\mathrm{tail}}, \infty)$ bounds $I_{m,1}(A), I_{m,3}(A)$ strictly below the $A = 0$ peak on every row.

---

## 3. Theorem 2: Exact `(Jc)` Squared-Excess Deficit Representation & Shifted-Polar `Jet<4>` Positivity for Tilted $\Psi_{5,j}(s; \nu_{5,j})$

**Theorem 2 (Exact `(Jc)` Deficit Representation for Tilted Degree-5 $\Psi_{5,j}$).** *Fix any row $j \in \{0.8300, \dots, 0.8860\}$ (`P14..P27`), where $\Psi_{5,j}(s; \nu_{5,j}) := 2\,\mathbb{E}_{z_1}\bigl[|A_{+,j}(z_1; s)|\bigr]$. For every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ of energy $u = \|q\|_2^2 > 0$ ($U := |q|^2/u$):*
1. *(Exact radial `(Jc)` integral identity):* *Setting $\Phi_{\Psi,3,j}(s) := -3\frac{\Psi_{5,j}'''(s; \nu_{5,j})}{s} - \Psi_{5,j}^{(4)}(s; \nu_{5,j})$ ($\Phi_{\Psi,3,j}(0) = -4\Psi_{5,j}^{(4)}(0; \nu_{5,j})$) and*
   $$
   J_{\Psi,j}(A) \;:=\; \frac{1}{8}\int_0^{\pi/2} \sin^3\psi\,\Phi_{\Psi,3,j}(A\sin\psi)\,d\psi \qquad (A \ge 0), \tag{3.1}
   $$
   *the Gaussian-minus-chaos deficit of $\Psi_{5,j}$ satisfies the exact identity*
   $$
   D_{\Psi_5,j}(q)
   \;:=\; \mathbb{E}_{Z \sim \mathcal{CN}(0,1)}\bigl[\Psi_{5,j}(\sqrt{u}|Z|; \nu_{5,j})\bigr] - \mathbb{E}_y\bigl[\Psi_{5,j}(|q(y)|; \nu_{5,j})\bigr]
   \;=\; \int_0^\infty u^2\,J_{\Psi,j}(\sqrt{u c})\,\bigl(\mathbb{E}[\Phi_c(U)] - g_c\bigr)\,dc. \tag{3.2}
   $$
2. *(Certified kernel positivity across the working threshold range):* *Across **all 14 rows `0.8300..0.8860`**, $\Psi_{5,j}^{(4)}(0; \nu_{5,j}) < 0$ and $J_{\Psi,j}(A) \ge J_{\Psi,j,\min}^{\mathrm{lo}} > 0$ for all $A \in [0, 0.50]$ (Table 1 in §6; on `P27`, $A \in [0, 0.50]$ covers all thresholds $c = A^2/u \in [0, 68.2]$ at $u = u_{\mathrm{cap,hi}}(a_{27})$, over $12\times$ wider than the Bathtub threshold $c_*(42) < 5.6$).*

**Proof.**
1. By the charge-$0$ Schlömilch identity of Theorem 1(1) applied to the even $C^\infty$ function $F_\Psi(s) := \Psi_{5,j}(s; \nu_{5,j}) - \Psi_{5,j}(0; \nu_{5,j})$ ($F_\Psi(0) = F_\Psi'(0) = 0$), the even $C^4(\mathbb{R})$ profile $\beta_{u,j}(x) := x\int_0^{\pi/2} c_u\,F_\Psi'(c_u x\sin\psi)\,d\psi$ ($c_u = \sqrt{u/2}$, $\beta_{u,j}(0) = \beta_{u,j}'(0) = 0$) satisfies
   $$
   \Psi_{5,j}(|w|; \nu_{5,j}) - \Psi_{5,j}(0; \nu_{5,j}) \;=\; \frac{1}{2\pi}\int_0^{2\pi} \beta_{u,j}\!\left(\sqrt{\frac{2}{u}}\,\operatorname{Re}(e^{-i\theta} w)\right) d\theta \qquad (\forall w \in \mathbb{C}). \tag{3.3}
   $$
   For every even $\beta_{u,j} \in C^3(\mathbb{R})$ with $\beta_{u,j}(0) = \beta_{u,j}'(0) = 0$, fundamental theorem of calculus / Taylor's formula with integral remainder gives for all $x \in \mathbb{R}$:
   $$
   \beta_{u,j}(x) \;=\; \frac{1}{2}\beta_{u,j}''(0)\,x^2 \;+\; \frac{1}{2}\int_0^\infty \beta_{u,j}'''(b)\,(|x| - b)_+^2\,db. \tag{3.4}
   $$
   By the asymptotic decay sketch of §2.3(3), $|F_\Psi'''(s)| = O((1 + s)^{-2})$ and $|F_\Psi^{(4)}(s)| = O((1 + s)^{-3})$, while the third line of (2.15) gives
   $$
   \frac{-\beta_{u,j}'''(b)}{2 b}
   \;=\; \frac{1}{2 b}\int_0^{\pi/2}\sin^2\psi\,\Bigl(-3 c_u^3 F_\Psi'''(c_u b\sin\psi) - c_u^4 b\sin\psi\,F_\Psi^{(4)}(c_u b\sin\psi)\Bigr)\,d\psi
   \;=\; u^2\,J_{\Psi,j}\!\left(\sqrt{\tfrac{u}{2}}\,b\right), \tag{3.5}
   $$
   which satisfies $|\beta_{u,j}'''(b)| \le C b / (1 + c_u b)^3$ as $b \to \infty$. Since $\mathbb{E}[|F_\theta|^4] \le 27$ (`MomentEven.lean`), $\int_0^\infty |\beta_{u,j}'''(b)|\,\mathbb{E}[(|F_\theta| - b)_+^2]\,db \le \mathbb{E}\bigl[\int_0^{|F_\theta|} C b(|F_\theta| - b)^2\,db\bigr] = \frac{C}{12}\mathbb{E}[F_\theta^4] < \infty$, justifying Fubini's theorem on (3.4) for both $x = F_\theta(y)$ and $x = Y_\theta := \sqrt{2}\,\operatorname{Re}(e^{-i\theta} Z) \sim \mathcal{N}(0, 1)$. Because $\mathbb{E}[F_\theta^2] = 1 = \mathbb{E}[Y_\theta^2]$ for every $\theta \in [0, 2\pi)$, the quadratic $\frac{1}{2}\beta_{u,j}''(0) x^2$ term cancels identically between $Z$ and $q$, and averaging over $\theta \in [0, 2\pi)$ with $c = b^2/2$ ($b\,db = dc$, $\sqrt{u/2}\,b = \sqrt{u c}$) yields (3.2).
2. Part 2 is certified by `certify_row_entropy` in [`certify_polarized_entropy_h8.cpp`](../../code/polarized-entropy-h8-gemini-753f/certify_polarized_entropy_h8.cpp) and audited in [`verify.py`](../../code/polarized-entropy-h8-gemini-753f/verify.py). *(Diagnostic remark: for $s \in [1.5, 6.0]$, the quartic $\nu_{5,j}|z_1|^4$ and $(b_{A,j}, b_{B,j})$ tilts cause $\Phi_{\Psi,3,j}(s)$ to dip slightly negative to $\approx -0.08$, unlike Conjecture K's untitled $L(z_1) = z_1(a + b_{\mathrm{prof}}|z_1|^2)$ in §5 where $J_K(A) > 0$ globally on $[0, \infty)$. Because (3.2) is an **exact identity** on $(0, \infty)$, Theorem 3 requires **no** sign assumption on $J_{\Psi,27}(A)$ for $A > 0.50$ — see (4.3) below.)* $\square$

---

## 4. Theorem 3: 1-Formula Zero-LP, Zero-`C6`, Zero-Rice Bathtub-Entropy Full-Plane Closure of `P27`

**Lemma 4.1 (Bathtub / Neyman–Pearson Upper Bound on `(Jc)` Radial Deficit Integrals).** *Let $m : (0, \infty) \to \mathbb{R}$ be measurable with $0 \le m(c) \le w(c) := 1 - g_c$ for all $c > 0$ and $\int_0^\infty m(c)\,dc \le M$ ($M \ge 0$). Let $K^{\downarrow} : (0, \infty) \to [0, \infty)$ be measurable and **non-increasing** on $(0, \infty)$, and let $c_*(M) \ge 0$ be the unique threshold with $\int_0^{c_*(M)} (1 - g_c)\,dc = M$ (since $1 - g_c \in (0, 1)$ is continuous and strictly increasing with $\lim_{c \to \infty}(1 - g_c) = 1$). Then for any measurable $K : (0, \infty) \to \mathbb{R}$ satisfying $K(c) \le K^{\downarrow}(c)$ for all $c > 0$,*
$$
\int_0^\infty K(c)\,m(c)\,dc \;\le\; \int_0^{c_*(M)} K^{\downarrow}(c)\,(1 - g_c)\,dc. \tag{4.1}
$$

**Proof.** Set $\kappa_* := K^{\downarrow}(c_*(M)) \ge 0$ (any value in $[K^{\downarrow}(c_*(M)^+), K^{\downarrow}(c_*(M)^-)]$). Since $K^{\downarrow}$ is non-increasing, $(K^{\downarrow}(c) - \kappa_*)\bigl((1 - g_c)\mathbf{1}_{c \le c_*(M)} - m(c)\bigr) \ge 0$ pointwise on both $\{0 < c \le c_*(M)\}$ (where $K^{\downarrow}(c) - \kappa_* \ge 0$ and $1 - g_c - m(c) \ge 0$) and $\{c > c_*(M)\}$ (where $K^{\downarrow}(c) - \kappa_* \le 0$ and $-m(c) \le 0$). Integrating over $(0, \infty)$ gives
$$
\int_0^\infty K(c)\,m(c)\,dc
\;\le\; \int_0^\infty K^{\downarrow}(c)\,m(c)\,dc
\;\le\; \int_0^{c_*(M)} K^{\downarrow}(c)(1 - g_c)\,dc - \kappa_*\!\left(\int_0^{c_*(M)}(1 - g_c)\,dc - \int_0^\infty m(c)\,dc\right)
\;\le\; \int_0^{c_*(M)} K^{\downarrow}(c)(1 - g_c)\,dc,
$$
since $\kappa_* \ge 0$ and $\int_0^{c_*(M)}(1 - g_c)\,dc - \int_0^\infty m(c)\,dc = M - \int_0^\infty m(c)\,dc \ge 0$. $\square$

**Theorem 3 (Zero-LP, Zero-`C6`, Zero-Rice Bathtub-Entropy Full-Plane Non-Junta Closure of `P27`).** *On the top piece `P27` ($t \in [a_{27}, b_{27}] = [0.882990, 0.886227]$, row `0.8860`), across **every dimension $n \ge 2$** and **every** $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ with $(u, \chi) \in [0, u_{\mathrm{cap,hi}}(a_{27})] \times [0, 42]$ ($u_{\mathrm{cap,hi}}(a_{27}) = \frac{961}{262144} \ge \frac{16}{25}(\frac{\pi}{4} - a_{27}^2)$), the non-junta odd-quintic closure inequality (`JCLODD` eq. (4.10))*
$$
\frac{7}{20}\mathbb{E}_y\bigl[\Psi_{5,27}(|q(y)|; \nu_{5,27})\bigr]
+ \sup_{\mathbf{x}_{\mathrm{rem}}}\left[\mathcal{L}_{\mathrm{odd}}^{\mathrm{rem}}(\mathbf{x}_{\mathrm{rem}}; q) - \mu_{5,\mathrm{cert},27}\|\mathbf{x}_{\mathrm{rem}}\|_2^2\right]
\;\le\; \mathrm{room}_{27} + \frac{7}{20}\Bigl(G_{*,27} + \kappa_{q,27} u + \frac{\nu_{5,27}^2}{\eta}\Bigr) \tag{4.2}
$$
*holds with strictly positive certified continuum slack across all 9 exact dyadic $u$-slabs (Table 2 in §6), without invoking `Moment.lean`'s `C6` sixth-moment bound, Kummer Rice envelopes, or LP dual optimization.*

**Proof.**
1. **Slab 0 (`ANALYTIC_ENTROPY_LOW_U`, $u \in [0, \frac{55}{16384}]$, $\chi \in [0, 42]$):** By `G80LC`, $\mathbb{E}_y[\Psi_{5,27}(|q(y)|; \nu_{5,27})] - \kappa_{q,27} u - \frac{\nu_{5,27}^2}{\eta} \le G_{*,27}$ for every admissible law, while Theorem 1(2) bounds the second term of (4.2) by $\frac{42\,\Gamma_{\mathrm{ent},27}^{\mathrm{hi}}\,(55/16384)^2}{4\,\mu_{5,\mathrm{cert},27}} < \mathrm{room}_{27} - 19\cdot 10^{-6}$, closing **`91.57%` of `[0, u_cap_hi(a_27)] x [0, 42]` in one analytic inequality**.
2. **Slabs 1..8 (`BATHTUB_ENTROPY_1D`, $u \in [\frac{55}{16384}, \frac{961}{262144}]$, $\chi \in [0, 42]$):** Substituting $\mathbb{E}_y[\Psi_{5,27}(|q|; \nu_{5,27})] = \mathbb{E}_Z[\Psi_{5,27}(\sqrt{u}|Z|; \nu_{5,27})] - D_{\Psi_5,27}(q)$ and combining Theorem 1 eq. (2.13) with Theorem 2 eq. (3.2) reduces (4.2) to
   $$
   \int_0^\infty K_{\mathrm{net},u}(c)\,m_q(c)\,dc \;\le\; \mathrm{room}_{27} + \frac{7}{20}\bigl(G_{*,27} - F_{\mathrm{gauss},27}(u)\bigr), \tag{4.3}
   $$
   where $m_q(c) := \mathbb{E}[\Phi_c(U)] - g_c$, $F_{\mathrm{gauss},27}(u) := \mathbb{E}_{Z \sim \mathcal{CN}(0,1)}[\Psi_{5,27}(\sqrt{u}|Z|; \nu_{5,27})] - \kappa_{q,27} u - \frac{\nu_{5,27}^2}{\eta}$, and
   $$
   K_{\mathrm{net},u}(c)
   \;:=\; u^2\left[\frac{2\sum_{m=0}^4 \gamma_m\,\bigl(I_{m,1}(\sqrt{u c}) - u\,I_{m,3}(\sqrt{u c})\bigr)^2}{4\,\mu_{5,\mathrm{cert},27}} \;-\; \frac{7}{20}\,J_{\Psi,27}(\sqrt{u c})\right]. \tag{4.4}
   $$
   - *Pointwise and $L^1$ bounds on $m_q(c)$:* By `JCLODD` Theorem 1(i), $m_q(c) \ge 0$, $\Phi_c(U) \le (U - c)_+ \le U \implies \mathbb{E}[\Phi_c(U)] \le \mathbb{E}[U] = 1 \implies m_q(c) \le 1 - g_c$, and $\int_0^\infty m_q(c)\,dc = \frac{1}{8}\chi \le \frac{42}{8} = \frac{21}{4}$.
   - *4th-order Taylor–Lagrange Gaussian benchmark bound:* Because $\Psi_{5,27}(s; \nu_{5,27})$ is even ($\Psi_{5,27}'(0) = \Psi_{5,27}'''(0) = 0$) and satisfies $\Psi_{5,27}^{(4)}(s; \nu_{5,27}) \le M_{4,27}^+$ for all $s \ge 0$ (certified across all $s \in [0, \infty)$ by §2.3), Taylor's theorem gives $\Psi_{5,27}(s) \le \Psi_{5,27}(0) + \frac{1}{2}\Psi_{5,27}''(0) s^2 + \frac{M_{4,27}^+}{24} s^4$ for all $s \ge 0$. Taking $\mathbb{E}_{Z \sim \mathcal{CN}(0,1)}[\cdot]$ at $s = \sqrt{u}|Z|$ ($\mathbb{E}|Z|^2 = 1$, $\mathbb{E}|Z|^4 = 2$) gives
     $$
     F_{\mathrm{gauss},27}(u) \;\le\; \Psi_{5,27}(0) - \frac{\nu_{5,27}^2}{\eta} + \Bigl(\tfrac{1}{2}\Psi_{5,27}''(0) - \kappa_{q,27}\Bigr) u + \frac{M_{4,27}^+}{12}\,u^2. \tag{4.5}
     $$
   - *Pure-`Fraction` Bathtub replay:* On each $u$-slab $[u_a, u_b]$ and the 384-panel dyadic grid $c_k = k / 64$ ($k = 0..384$, covering $[0, 6]$), `certify_polarized_entropy_h8.cpp` encloses $K_{\mathrm{panel},k} \ge \sup_{(u, c) \in [u_a, u_b] \times [c_k, c_{k+1}]} \max(0, K_{\mathrm{net},u}(c))$ and $K_{\mathrm{tail},6} \ge \sup_{u \in [u_a, u_b],\, c \ge 6} \max(0, K_{\mathrm{net},u}(c))$, builds the non-increasing step majorant $K_{\mathrm{mon},k} := \max(K_{\mathrm{tail},6}, \max_{j \ge k} K_{\mathrm{panel},j})$, and [`verify.py`](../../code/polarized-entropy-h8-gemini-753f/verify.py) independently recomputes 112-bit pure-`Fraction` `erfc` enclosures $[g_{c_k}^{\mathrm{lo}}, g_{c_k}^{\mathrm{hi}}]$ across all 385 nodes, verifies $\sum_{k=0}^{k_*(42)} (1 - g_{c_k}^{\mathrm{hi}})\frac{1}{64} \ge \frac{21}{4}$ (ensuring $c_{k_*(42) + 1} \ge c_*(21/4)$), and verifies by Lemma 4.1 that $\sum_{k=0}^{k_*(42)} K_{\mathrm{mon},k}(1 - g_{c_{k+1}}^{\mathrm{lo}})\frac{1}{64}$ lies strictly below the right-hand side of (4.3) across every slab (within a few ppm of the `+18.0 ppm` continuum slack at the simultaneous worst-case corner $(t = a_{27}, u = u_{\mathrm{cap}}(a_{27}), \chi = 42)$). $\square$

---

## 5. Theorem 4: Conjecture K Asymmetric Visible-Remote Odd-Sector (`z_1 Q_{1,1}`, `\bar{z}_1 P_{2,0}`) Bounds Across `peak`, `flank`, `upper`

On the three Conjecture K profile rows (`peak`: $\varepsilon = \frac{1891}{2500}, a = \frac{699}{1250}, b = \frac{179}{1250}$; `flank`: $\varepsilon = \frac{149}{200}, a = \frac{14}{25}, b = \frac{1467}{10000}$; `upper`: $\varepsilon = \frac{1891}{2500}, a = \frac{573}{1000}, b = \frac{19}{125}$), the visible profile is $L(z_1) = z_1(a + b|z_1|^2)$ (`ShiftedRowCtx` at $c_0 = a, c_1 = b, c_2 = b_A = b_B = \nu_5 = 0$). Over any remote cubic $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ of energy $u = \|q\|_2^2 \in (0, \frac{463}{10000}]$, consider the two remote $d = 2$ odd cubic perturbations $z_1 Q(y_\perp)$ ($Q \in \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$) and $\bar{z}_1 P(y_\perp)$ ($P \in \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$) ([`research/conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) rows `7.2.5–7.2.7`), with first-variation linear phase functionals
$$
\mathcal{L}_{Q,K}(Q; q) \;:=\; \mathbb{E}_y\Bigl[\operatorname{Re}\bigl(\overline{Q(y)}\,\Phi_{Q,K}(q(y))\bigr)\Bigr],
\qquad
\mathcal{L}_{P,K}(P; q) \;:=\; \mathbb{E}_y\Bigl[\operatorname{Re}\bigl(\overline{P(y)}\,\Phi_{P,K}(q(y))\bigr)\Bigr], \tag{5.1}
$$
where $\Phi_{Q,K}(w) := 2\mathbb{E}_{z_1}[\operatorname{Re}(\bar{z}_1\operatorname{ph}(L(z_1) + |w|))] - \sqrt{\pi} = F_{Q,K}(|w|)$ (charge $0$, $Q \in \mathcal{H}_{1,1} \implies k_Q = 1, \gamma_Q = \frac{3}{4}$) and $\Phi_{P,K}(w) := e^{2i\arg w}\cdot 2\mathbb{E}_{z_1}[\operatorname{Re}(z_1\operatorname{ph}(L(z_1) + |w|))] = e^{2i\arg w} F_{P,K}(|w|)$ (charge $+2$, $P \in \mathcal{H}_{2,0} \implies k_P = 1, \gamma_P = \frac{3}{8}$), and remote cubic deficit $D_L(q) := 2\mathbb{E}_{z_1,Z}|L(z_1) + \sqrt{u}Z| - 2\mathbb{E}_{z_1,y}|L(z_1) + q(y)| > 0$.

**Theorem 4 (Conjecture K Visible-Remote Odd-Sector Polarized Entropy & Direct `D_L(q)` Deficit Bounds).** *Across all three Conjecture K rows (`peak`, `flank`, `upper`), every dimension $n \ge 2$, every $q \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$ with $u = \|q\|_2^2 \in (0, \frac{463}{10000}]$, and every $Q \in \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$, $P \in \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$:*
1. *(Closed-form globally positive & decreasing deficit kernel $J_K(A)$):* *In (3.2) for $\Psi_K(s) := 2\mathbb{E}_{z_1}|L(z_1) + s|$, $D_L(q) = \int_0^\infty u^2 J_K(\sqrt{u c})\,(\mathbb{E}[\Phi_c(U)] - g_c)\,dc$ holds with the manifestly positive, strictly decreasing 1D Gaussian integral*
   $$
   J_K(A) \;=\; \int_0^\infty e^{-y^2 - x(A,y)^2}\,\frac{1}{a + b y^2 + b x(A,y)^2}\left[\frac{1}{(g_y'(x))^2} + \frac{3 b}{(g_y'(x))^3}\right] dy \;>\; 0 \qquad (\forall A \ge 0), \tag{5.2}
   $$
   *where $g_y(x) := x(a + b y^2 + b x^2)$, $g_y'(x) = a + b y^2 + 3 b x^2 > 0$, and $x(A, y) = g_y^{-1}(A) \ge 0$.*
2. *(Asymptotic obstruction to zero-tail pointwise threshold domination — sketch):* *As $s \to \infty$, $F_{Q,K}(s) = -\sqrt{\pi} + \frac{a + 2 b}{s} + O(s^{-3})$ (since $\operatorname{Im}\operatorname{ph}(L(z_1) + s) = \frac{z_y(a + b|z_1|^2)}{s} + O(s^{-2})$, $\operatorname{Re}(\bar{z}_1(1 + i\frac{\operatorname{Im} L}{s})) = z_x + z_y\frac{\operatorname{Im} L}{s}$, and $2\mathbb{E}_{z_1}[z_y^2(a + b|z_1|^2)] = a + 2 b > 0$), so $\Phi_{Q,1}(s) \sim +\frac{a + 2 b}{s^3}$ and $I_{Q,1}(A)^2 = \Theta(A^{-6})$ as $A \to \infty$, whereas $x(A, y) \ge (A/(2 b))^{1/3}$ for $y^2 \le (A/(2b))^{2/3}$ forces $J_K(A) = O(e^{-c A^{2/3}})$. Hence $\lim_{A \to \infty} \frac{\gamma_Q I_{Q,1}(A)^2}{J_K(A)} = +\infty$: no finite zero-tail threshold ratio can dominate across all $A \in (0, \infty)$.*
3. *(Certified fourth-cumulant & $A_{\mathrm{cut}} = 6$ direct `D_L(q)` linear phase bounds, and evaluation at row `7.2.6` net ledger cost $\kappa_1$):* *Splitting $\int_0^\infty$ at $A_{\mathrm{cut}} = 6$ ($\sqrt{u c} = 6$) yields across each energy sub-band $u \in [u_{\mathrm{lo}}, u_{\mathrm{hi}}] \subset [0, \frac{463}{10000}]$ (Table 3 in §6):*
   $$
   \bigl|\mathcal{L}_{m,K}(X_m; q)\bigr|^2 \;\le\; \Gamma_{m,K}^{\mathrm{ent,hi}}\,\|X_m\|_2^2\,\chi\,u^2,
   \qquad
   \bigl|\mathcal{L}_{m,K}(X_m; q)\bigr|^2 \;\le\; \Bigl(\kappa_{m,K}^{\mathrm{def,hi}}\,D_L(q) + \varepsilon_{m,K}^{\mathrm{tail,hi}}\,\chi\,u^2\Bigr)\,\|X_m\|_2^2 \tag{5.3}
   $$
   *for $(m, X_m) \in \{(Q, Q), (P, P)\}$, matching the quadratic $u \to 0^+$ limit (`1.34x..2.00x` smaller than $O(2)$-invariant Mehler–Stein across every band up to $u = 0.0463$) with raw tail coefficient $\varepsilon_{m,K}^{\mathrm{tail,hi}} < 10^{-4}$ ($\kappa_{Q,K}^{\mathrm{def,hi}} \in [218.5, 312.9]$, $\kappa_{P,K}^{\mathrm{def,hi}} \in [80.8, 118.7]$). Evaluated against the actual net quadratic ledger costs $\kappa_1 = (0.01, 0.03, 0.04)$ of $z_1 Q$ and $\bar{z}_1 P$ on (`peak`, `flank`, `upper`) ([`research/conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) row `7.2.6`), decoupled single-sector Cauchy–Schwarz $\sup_{X_m}[\mathcal{L}_{m,K}(X_m; q) - \kappa_1\|X_m\|_2^2] = \frac{|\mathcal{L}_{m,K}(X_m; q)|^2}{4\kappa_1\|X_m\|_2^2}$ charges $\frac{\kappa_{m,K}^{\mathrm{def,hi}}}{4\kappa_1} D_L(q)$ (`1,365.7x..7,820.9x D_L(q)` for $Q$, `505.1x..2,966.9x D_L(q)` for $P$) plus worst-case ($\chi = 42, u_{\max} = \frac{463}{10000}$) tail $\frac{42 u_{\max}^2 \varepsilon_{m,K}^{\mathrm{tail,hi}}}{4\kappa_1}$ of `197.7..204.4 ppm` (`peak`), `67.6..69.9 ppm` (`flank`), and `47.9..49.5 ppm` (`upper`) — orders of magnitude too large to close Conjecture K's odd sectors without joint cross-coupling.*

**Proof.**
1. By [`DEAO`](../disk-entropy-all-order-gemini-fc45/PROOF.md) Theorem 2.1 (`#1248`, writing $|Z| = \frac{1}{4}\int_0^{2\pi}|\operatorname{Re}(e^{-i\theta} Z)|\,d\theta$ on $Z = L(z_1) + q$, rotating $z_1 \mapsto e^{i\theta} z_1$, and conditioning on $y = \operatorname{Im} z_1$ where $x \mapsto g_y(x) = \operatorname{Re} L(x + i y)$ has inverse $x(s_x, y)$ and conditional density $\rho_y(s_x) = \frac{e^{-x^2}}{\sqrt{\pi} g_y'(x)}$ with $-\rho_y'(s_x) = \frac{e^{-x^2}(2 x g_y'(x) + 6 b x)}{\sqrt{\pi}(g_y'(x))^3} > 0$), $D_L(q) = \frac{\sqrt{\pi}}{2} u \int_{\mathbb{R}} e^{-y^2}\int_0^\infty (-\rho_y'(s_x))\,\frac{1}{2\pi}\int_0^{2\pi} D_{F_\theta}(s_x\sqrt{2/u})\,d\theta\,ds_x\,dy$. Substituting $s_x = A = \sqrt{u c}$ ($ds_x = \frac{\sqrt{u}}{2\sqrt{c}}\,dc$), using $\frac{x(A, y)}{A} = \frac{1}{a + b y^2 + b x(A,y)^2}$, and folding $\int_{-\infty}^\infty (\cdot)\,dy = 2\int_0^\infty (\cdot)\,dy$ yields (5.2) (cross-checked at $A = 0$ against $-\frac{1}{3}\Psi_K^{(4)}(0)$ in `certify_conj_k_row`). Because $x(A, y)$ increases strictly with $A \ge 0$ at every fixed $y \ge 0$, all four positive factors $e^{-y^2 - x^2}$, $(a + b y^2 + b x^2)^{-1}$, $(g_y'(x))^{-2}$, and $3 b(g_y'(x))^{-3}$ decrease strictly with $A$.
2. *(Sketch.)* Expanding $\operatorname{ph}(L(z_1) + s) = \frac{s + \operatorname{Re} L + i\operatorname{Im} L}{\sqrt{(s + \operatorname{Re} L)^2 + (\operatorname{Im} L)^2}} = 1 + i\frac{\operatorname{Im} L}{s} - \frac{(\operatorname{Im} L)^2 + 2i(\operatorname{Re} L)(\operatorname{Im} L)}{2 s^2} + O(s^{-3})$ gives $2\mathbb{E}_{z_1}[\operatorname{Re}(\bar{z}_1\operatorname{ph}(L(z_1) + s))] = 2\mathbb{E}_{z_1}[z_x + z_y\frac{z_y(a + b(z_x^2 + z_y^2))}{s} + O(s^{-3})] = +\frac{a + 2 b}{s} + O(s^{-3})$ (since $\bar{z}_1 = z_x - i z_y$, $\mathbb{E}[z_y^2] = \frac{1}{2}$, $\mathbb{E}[z_y^2 z_x^2] = \frac{1}{4}$, $\mathbb{E}[z_y^4] = \frac{3}{4}$), hence $F_{Q,K}(s) = -\sqrt{\pi} + \frac{a + 2 b}{s} + O(s^{-3})$. Differentiating termwise gives $\Phi_{Q,1}(s) = (-3 + 10 - 6)\frac{a + 2 b}{s^3} + O(s^{-5}) = +\frac{a + 2 b}{s^3} + O(s^{-5})$; meanwhile $\int_0^\infty s\,\Phi_{Q,1}(s)\,ds = \bigl[s^2 F_{Q,K}''(s) + 3 s F_{Q,K}'(s)\bigr]_0^\infty = 0$ cancels the $A^{-2}$ moment in $I_{Q,1}(A) = \frac{1}{8 A}\int_0^A \frac{s\,\Phi_{Q,1}(s)}{\sqrt{A^2 - s^2}}\,ds$, leaving the $O(A^{-3})$ contribution of $(A^2 - s^2)^{-1/2} - A^{-1}$ (numerically nonzero on all three rows), while $J_K(A) = O(e^{-c A^{2/3}})$.
3. By (2.18) with $c = b^2/2$ ($A = \sqrt{u c}$), $|\mathcal{L}_{m,K}(X_m; q)|^2 \le \|X_m\|_2^2 \int_0^\infty 2\gamma_m u^2(I_{m,1}(A) - u I_{m,3}(A))^2 m_q(c)\,dc$. Bounding $2\gamma_m(I_{m,1}(A) - u I_{m,3}(A))^2$ on $A \in [0, 6]$ by $\kappa_{m,K}^{\mathrm{def,hi}}\,J_K(A)$ (using $J_K(A) > 0$ on $(6, \infty)$ to extend the integral to $D_L(q)$) and on $A > 6$ by $8\varepsilon_{m,K}^{\mathrm{tail,hi}}$ (with $\int_{\{A > 6\}} m_q(c)\,dc \le \int_0^\infty m_q(c)\,dc = \frac{1}{8}\chi$) proves both inequalities of (5.3). $\square$

---

## 6. Certified Outward-Rounded Tables (from `verify.py --print-tables`)

*(Tables generated directly by `python3 -IB research/higher-degree/code/polarized-entropy-h8-gemini-753f/verify.py --print-tables`: all upper bounds rounded toward $+\infty$, all lower bounds, gains, strips, cutoffs, and slacks rounded toward $-\infty$ via exact integer division.)*

### Table 1 — Theorems 1 & 2 Polarized Entropy Constants Across `P14..P27` (`0.8300..0.8860`)

| Piece (Row) | $C_{\mathrm{quad},j}^{\mathrm{hi}}$ | $\sum_m C_{\mathrm{quad},m,j}^{\mathrm{hi}}$ | $\Gamma_{\mathrm{ent},j}^{\mathrm{hi}}$ | $\Gamma_{\mathrm{MS},j}^{\mathrm{hi}}$ (`JCLODD`) | Gain | $\chi_{\mathrm{MS},p}^{\mathrm{lo}} \to \chi_{\mathrm{ent},p}^{\mathrm{lo}}$ | $u_{\mathrm{MS},p}^{\mathrm{lo}} \to u_{\mathrm{ent},p}^{\mathrm{lo}}$ | $\min_{[0,0.50]} J_{\Psi,j}$ |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| `P14 (0.8300)` | `6.4576` | `16.7952` | `25.5965` | `104.1487` | `4.06x` | `0.0003 -> 0.0015` | `0.000362 -> 0.000406` | `+0.5350` |
| `P15 (0.8400)` | `6.1080` | `15.9040` | `22.6964` | `101.5710` | `4.47x` | `0.0019 -> 0.0085` | `0.000687 -> 0.000805` | `+0.4809` |
| `P16 (0.8425)` | `6.0234` | `15.6884` | `21.5144` | `100.9723` | `4.69x` | `0.0019 -> 0.0090` | `0.000611 -> 0.000730` | `+0.4771` |
| `P17 (0.8450)` | `5.9400` | `15.4755` | `20.8699` | `100.3932` | `4.81x` | `0.0018 -> 0.0088` | `0.000567 -> 0.000684` | `+0.4675` |
| `P18 (0.8475)` | `5.8577` | `15.2653` | `20.2437` | `99.8100` | `4.93x` | `0.0018 -> 0.0091` | `0.000538 -> 0.000654` | `+0.4598` |
| `P19 (0.8500)` | `5.7777` | `15.0613` | `19.6412` | `99.2322` | `5.05x` | `0.0020 -> 0.0105` | `0.000536 -> 0.000658` | `+0.4502` |
| `P20 (0.8525)` | `5.6982` | `14.8584` | `19.0524` | `98.6738` | `5.17x` | `0.0026 -> 0.0136` | `0.000565 -> 0.000701` | `+0.4373` |
| `P21 (0.8550)` | `5.6199` | `14.6584` | `18.4808` | `98.1317` | `5.30x` | `0.0037 -> 0.0199` | `0.000630 -> 0.000788` | `+0.4323` |
| `P22 (0.8600)` | `5.4658` | `14.2644` | `17.5258` | `97.1223` | `5.54x` | `0.0068 -> 0.0378` | `0.000758 -> 0.000962` | `+0.4094` |
| `P23 (0.8650)` | `5.3170` | `13.8842` | `16.4887` | `96.1161` | `5.82x` | `0.0173 -> 0.1012` | `0.001008 -> 0.001303` | `+0.3973` |
| `P24 (0.8700)` | `5.1724` | `13.5143` | `15.5092` | `95.1803` | `6.13x` | `0.0494 -> 0.3032` | `0.001356 -> 0.001785` | `+0.3799` |
| `P25 (0.8750)` | `5.0321` | `13.1551` | `14.5856` | `94.2763` | `6.46x` | `0.1297 -> 0.8389` | `0.001627 -> 0.002182` | `+0.3565` |
| `P26 (0.8800)` | `4.8954` | `12.8053` | `13.7138` | `93.4394` | `6.81x` | `0.4540 -> 3.0939` | `0.001955 -> 0.002672` | `+0.3368` |
| `P27 (0.8860)` | `4.7593` | `12.4565` | `12.6855` | `91.2270` | `7.19x` | `5.0607 -> 36.3945` | `0.002428 -> 0.003412` | `+0.3153` |

### Table 2 — Theorem 3 Zero-LP / Zero-`C6` / Zero-Rice Bathtub-Entropy Cover of `P27` (`[0, u_cap] x [0, 42]`)

| Slab | Kind | $u$-Interval | Certified LHS (ppm) | Certified RHS (ppm) | Slack (ppm) |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `0` | `ANALYTIC_ENTROPY_LOW_U` | `[0.000000, 0.003357]` | `679` | `701` | `+22` |
| `1` | `BATHTUB_ENTROPY_1D` | `[0.003356, 0.003396]` | `597` | `703` | `+107` |
| `2` | `BATHTUB_ENTROPY_1D` | `[0.003395, 0.003435]` | `610` | `703` | `+93` |
| `3` | `BATHTUB_ENTROPY_1D` | `[0.003434, 0.003473]` | `623` | `703` | `+80` |
| `4` | `BATHTUB_ENTROPY_1D` | `[0.003472, 0.003512]` | `637` | `702` | `+66` |
| `5` | `BATHTUB_ENTROPY_1D` | `[0.003511, 0.003550]` | `650` | `702` | `+53` |
| `6` | `BATHTUB_ENTROPY_1D` | `[0.003549, 0.003589]` | `664` | `702` | `+39` |
| `7` | `BATHTUB_ENTROPY_1D` | `[0.003588, 0.003627]` | `678` | `702` | `+25` |
| `8` | `BATHTUB_ENTROPY_1D` | `[0.003626, 0.003666]` | `692` | `702` | `+11` |

### Table 3 — Theorem 4 Conjecture K Visible-Remote Odd-Sector (`z_1 Q_{1,1}`, `\bar{z}_1 P_{2,0}`) Bounds ($A_{\mathrm{cut}} = 6$, Row `7.2.6` Net Cost $\kappa_1$)

| Row ($\kappa_1$) | Band $u$ | $\Gamma_{Q,\mathrm{ent}}^{\mathrm{hi}}$ (vs MS) | $\Gamma_{P,\mathrm{ent}}^{\mathrm{hi}}$ (vs MS) | $\kappa_{Q,\mathrm{def}}^{\mathrm{hi}}$ ($\frac{\kappa_{Q,\mathrm{def}}^{\mathrm{hi}}}{4\kappa_1}$) | $\kappa_{P,\mathrm{def}}^{\mathrm{hi}}$ ($\frac{\kappa_{P,\mathrm{def}}^{\mathrm{hi}}}{4\kappa_1}$) | Max Tail $\frac{42 u_{\max}^2 \varepsilon_{\mathrm{tail}}}{4\kappa_1}$ (ppm) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `peak` (`0.01`) | `0^+` | `4.1387` (`8.27`) | `2.0719` (`3.30`) | `302.6076` (`7565.2x`) | `114.2934` (`2857.4x`) | `197.7` |
| `peak` (`0.01`) | `[0.0000, 0.0100]` | `4.5398` (`8.27`) | `2.2842` (`3.30`) | `304.8015` (`7620.1x`) | `115.2324` (`2880.9x`) | `199.2` |
| `peak` (`0.01`) | `[0.0100, 0.0250]` | `5.1762` (`8.27`) | `2.6219` (`3.30`) | `308.1074` (`7702.7x`) | `116.6483` (`2916.3x`) | `201.3` |
| `peak` (`0.01`) | `[0.0250, 0.0350]` | `5.6236` (`8.27`) | `2.8600` (`3.30`) | `310.3212` (`7758.1x`) | `117.5970` (`2940.0x`) | `202.7` |
| `peak` (`0.01`) | `[0.0350, 0.0463]` | `6.1515` (`8.27`) | `3.1416` (`3.30`) | `312.8323` (`7820.9x`) | `118.6736` (`2966.9x`) | `204.4` |
| `flank` (`0.03`) | `0^+` | `4.0880` (`8.17`) | `2.0466` (`3.25`) | `275.6960` (`2297.5x`) | `103.2958` (`860.8x`) | `67.6` |
| `flank` (`0.03`) | `[0.0000, 0.0100]` | `4.4885` (`8.17`) | `2.2590` (`3.25`) | `277.7038` (`2314.2x`) | `104.1509` (`868.0x`) | `68.1` |
| `flank` (`0.03`) | `[0.0100, 0.0250]` | `5.1244` (`8.17`) | `2.5973` (`3.25`) | `280.7292` (`2339.5x`) | `105.4402` (`878.7x`) | `68.8` |
| `flank` (`0.03`) | `[0.0250, 0.0350]` | `5.5718` (`8.17`) | `2.8359` (`3.25`) | `282.7552` (`2356.3x`) | `106.3041` (`885.9x`) | `69.3` |
| `flank` (`0.03`) | `[0.0350, 0.0463]` | `6.0998` (`8.17`) | `3.1182` (`3.25`) | `285.0534` (`2375.5x`) | `107.2846` (`894.1x`) | `69.9` |
| `upper` (`0.04`) | `0^+` | `3.7156` (`7.43`) | `1.8602` (`2.95`) | `218.5053` (`1365.7x`) | `80.8156` (`505.1x`) | `47.9` |
| `upper` (`0.04`) | `[0.0000, 0.0100]` | `4.0658` (`7.43`) | `2.0461` (`2.95`) | `220.0871` (`1375.6x`) | `81.4848` (`509.3x`) | `48.2` |
| `upper` (`0.04`) | `[0.0100, 0.0250]` | `4.6205` (`7.43`) | `2.3415` (`2.95`) | `222.4705` (`1390.5x`) | `82.4937` (`515.6x`) | `48.7` |
| `upper` (`0.04`) | `[0.0250, 0.0350]` | `5.0100` (`7.43`) | `2.5495` (`2.95`) | `224.0665` (`1400.5x`) | `83.1697` (`519.9x`) | `49.1` |
| `upper` (`0.04`) | `[0.0350, 0.0463]` | `5.4691` (`7.43`) | `2.7952` (`2.95`) | `225.8769` (`1411.8x`) | `83.9370` (`524.7x`) | `49.5` |
