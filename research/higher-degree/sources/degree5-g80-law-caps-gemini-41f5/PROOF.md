# Sharp-Radius Law-Layer Caps (`H4_j`) and `(E1)–(E3)` Envelope on `g80 = (1, -4/5, 341/2500)` at `τ = 1000/1403`

**Agent-ID:** `gemini-41f5`  
**Refs:** `#453`, `#625` (sharp-radius `g80` counterpart of [`LAWREP`](../degree5-law-replay-2026-11-25-gemini-21d5/PROOF.md) and [`DESIGN.md`](../degree5-design-2026-11-25/DESIGN.md) §§1–5)  
**Code & Receipts:** [`research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/`](../../code/degree5-g80-law-caps-gemini-41f5/) (`certify_g80_law_caps.cpp`, `certificate.json` [`50 KB`], `verify.py`, `test_controls.py`)  
**Status Grade:** **`P + C, author only`** (built on **`Lean`** sharp cubic radius & moment/Stein inputs [`WitnessCap.lean`](../../../../Grothe/LowerAnalytic/WitnessCap.lean), [`BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean), [`Moment.lean`](../../../../Grothe/Lower/Moment.lean), [`Stein.lean`](../../../../Grothe/Lower/Stein.lean), [`MassNodes.lean`](../../../../Grothe/Lower/MassNodes.lean))

---

## 1. Headline Results & Scope

For the rational degree-5 witness
$$T_{g_{80}} = P_{1,0} - \varepsilon_1 P_{2,1} + \eta P_{K_5}, \qquad \varepsilon_1 = \frac{4}{5}, \quad \eta = \frac{341}{2500}, \quad \tau = \frac{1000}{1403} = 0.7127583749\ldots \quad (K^* = 1.403),$$
under the Lean-proved sharp cubic radius $\rho_* = \frac{\sqrt{\pi}}{2} = 0.886226925452758\ldots$ (`WitnessCap.integral_norm_H21_le_sqrt_pi_div_two`) and all-amplitude remote cubic energy cap $\lVert p_{\mathrm{res}}\rVert_2^2 + t^2 \le \frac{\pi}{4}$ (`BufferedCubicRadius.pres_sq_add_tOf_sq_le_pi_div_four`), this package certifies from scratch — with **zero `<cmath>` / `<math.h>` headers**, **zero `libm` calls** (verified both statically and at the ELF symbol table via `nm -u`), hardware `FE_UPWARD` directed rounding in C++17, and **zero-float, zero-`Decimal`, zero-`assert`** stdlib `Fraction` replay in Python — all law-layer hypotheses `H4_j` and envelope obligations `(E1)–(E3)` of `DESIGN.md` §5 on `g80`:

1. **55 Outward-Rounded Continuum Law Covers + 25 Exact-Rational Primal Witnesses in $\mathcal{L}(\sqrt{\pi}/2)$:**
   - Across all **24 active rational `g80` rows** (`0.6600, 0.7000, 0.7200, ..., 0.8860`) plus the auxiliary 25th row `0.6800`, `certify_g80_law_caps.cpp` certifies continuum upper bounds $G_{\mathrm{cert},j}^+$ and $C_{\mathrm{cert},j} = \frac{2\beta_j^2}{\varepsilon_1} + G_{\mathrm{cert},j}^+$ over $(\sigma, \nu) \in [0, \infty) \times \mathbb{R}$ and all laws $U \in \mathcal{L}(\rho)$ (`(L1)–(L4)` with `Moment.lean` $C_6 = \frac{4045313}{100000}$) at **both** the 14-digit Machin rational bracket $\rho_{*,\mathrm{rat}} = \frac{88622692545276}{10^{14}} > \frac{\sqrt{\pi}}{2}$ (`25` covers) and the 6-digit cap $\rho_{0.886227} = \frac{886227}{10^6}$ (`25` covers).
   - Every row is bracketed from below in exact `Fraction` arithmetic by a strictly admissible multi-atom probability law in $\mathcal{L}(\sqrt{\pi}/2)$ ($\sum_k p_k = 1$, $\mathbb{E}[U] = 1$, $2 < \mathbb{E}[U^2] < 44$, $\mathbb{E}[U^3] \le 9 m_2 - 12 + C_6(m_2 - 2)^{3/2}$, and $\mathbb{E}[\sqrt{U}] < \rho_{*,\mathrm{lo}} \le \frac{\sqrt{\pi}}{2}$), achieving primal-to-dual tightness $C_{\mathrm{cert},j}(\rho_*) - C_{\mathrm{lb},j} \le 1.41 \times 10^{-5}$ across the peak band `0.8400..0.8550` (`1.32 \times 10^{-5}` on `0.8500`) and $\le 2.58 \times 10^{-5}$ up to `0.8860`.
   - On the 5 low-$t$ rows `0.6600, 0.6800, 0.7000, 0.7200, 0.7400` where plain `(L1)–(L4)` exhibits a genuine non-Gaussian law gap $d_{\mathrm{LP}} \in [1.0 \times 10^{-3}, 5.8 \times 10^{-3}]$, 5 additional zero-`libm`-`arcsin` `Stein.lean` `(L1)–(L5)` covers certify strict separation $C_{\mathrm{cert,stein},j} < C_{\mathrm{lb},j}$, proving in exact rationals that adding the radial Stein quartet cuts strictly beats every `(L1)–(L4)` law.
   - Extending the primal LP atom support up to $r = 24$ (`u = r^2 \le 576`) also uncovers exact-rational `(L1)–(L4)` witnesses on `0.7000..0.7600` (`C_lb = 1.11254607, 1.14752135, 1.18484298, 1.22468805`) that strictly exceed earlier heuristic floating-point LP estimates (`1.11250598, 1.14746348, 1.18476430, 1.22465814`) whose discrete $r$-grids truncated the high-$u$ extremal atom; our outward dual covers (`C_cert`) and Stein covers (`C_stein < C_lb`) validly bound the full untruncated continuum.

2. **Exact Rational `(E1)–(E3)` Certification at $\tau = 1000/1403$:**
   - **`(E1)` Small-$t$ hypothesis-free range on `g80` at $\rho_* = \sqrt{\pi}/2$:** Theorem `4.18(a)` clears $t \le \frac{29867153}{10^8}$, `4.18(e)` Parseval clears $t \le \frac{38586975}{10^8}$, Lean `MassNodes.lean` clears $t \le \frac{39251814}{10^8}$, and `CLIPPING.md` Bernstein sixth-moment ($\lambda = 14/125$) clears $t \le \frac{39611117}{10^8}$, each paired with an exact $+10^{-8}$ negative control.
   - **`(E2)` & `(E3)` Piece covers & global lower-hull envelope:** Every piece $p_j(t) = t^2 - 2\ell_j t + C_j$ clears $\tau = \frac{1000}{1403}$ across:
     * the **27-piece cover `P01..P27`** on $[\frac{528}{1000}, \frac{886227}{10^6}] \supset [0.528, \frac{\sqrt{\pi}}{2}]$ (preserving sector breakpoints $t_s \in \{0.528, 0.600, 0.649\}$ and $Z_0 < 1$ on `P12..P27`), with minimum certified room **`+4.423 \times 10^{-5}`** (`P19 [0.848723, 0.851232]`, row `0.8500`) at $\rho_*$ and **`+4.186 \times 10^{-5}`** at $\rho_{0.886227}$;
     * the **28-piece cover** including auxiliary row `0.6800` on `[0.565, 0.600]`, with minimum certified room **`+4.423 \times 10^{-5}`** (`P20`);
     * the **exact global lower-hull crossing envelope** $\min_j p_j(t)$ on $[0.528, 0.886227]$, peaking at **$B_{g_{80}} \le 0.7127138691 < \frac{1000}{1403} = 0.7127583749\ldots$** (certified room **`+4.450 \times 10^{-5}`**, vs primal lower bound $0.7127009569$).

3. **Zero-Content Shift (`4.44` / `H8'_j`) & Explicit Unitary-Projection Driver Sanity Checks:**
   - Pure-`Fraction` closed-form analysis of $F_j(\nu) = \Psi_5(0; \nu) - \nu^2/\eta$ proves $g(T; \nu) > 0$ on $[0, \infty)$ at both $\nu_{5,j}$ and $\nu_{\mathrm{plain}} = \frac{\sqrt{3\pi}}{16}\eta = 0.026173939\ldots$ across all 25 rows, establishing the exact identity $\Delta F_j := F_j(\nu_{\mathrm{plain}}) - F_j(\nu_{5,j}) = \frac{(\nu_{\mathrm{plain}} - \nu_{5,j})^2}{\eta}$, verifying $F_j(\nu_{\mathrm{plain}}) \le G_{\mathrm{cert},j}^+$ (`H8'_j` at $u = 0$ with $\eta_{h,j} = 0$), bounding the zero-energy deficit share $\frac{\Delta F_j}{G_{\mathrm{cert},j}^+ - F_j(\nu_{5,j})} \le \mathbf{0.209113 < \frac{7}{20} = 0.35}$ across all non-endpoint rows, and proving that naive $\kappa_h = 0$ `fundFull` addition ($\Delta F_j > \text{room}_p$) fails across `P12..P22` (`0.8200..0.8600`).
   - All 4 explicit unitary-projection driver pairs $c \in \{29/100, 3/5, 13/10, 16/5\}$ satisfy $V_{g_{80}}(c) < p_j(t(c))$ strictly across all 25 plain and Stein covers.

**Scope discipline.** This package discharges the **law-cap (`H4_j`), small-$t$ `(E1)`, and rational-envelope `(E2)–(E3)` layers** on `g80` at $\tau = 1000/1403$ (`**P + C, author only**`). Full unconditional closure of $V_{g_{80}} \le 1000/1403$ additionally requires the mid-$t$ bridge `H2(t_s)` on $[0.39611117, t_s]$ and the finite-amplitude sector hypotheses `H5–H8` on $[t_s, \sqrt{\pi}/2]$, which belong to their respective degree-5 packages and are not claimed here.

---

## 2. Clean-Room Methodology

### 2.1 Zero-`libm` IEEE-754 `FE_UPWARD` Core & Half-Turn Polar Quadrature

1. **Hardware directed rounding without `<cmath>` or `libm`:** `certify_g80_law_caps.cpp` calls `std::fesetround(FE_UPWARD)` at the start of `main` and every `std::thread` worker, verified by `init_and_verify_fe_upward_thread()` (`1.0 + denorm_min > 1.0`, `add_dn(1.0, denorm_min) == 1.0`, `1/3` bracket checks), with compiler-opaque XMM/register barriers preventing algebraic folding under `-O3 -ffp-contract=off -frounding-math`. Outward square roots `sqrti`, exponentials `expneg`, Machin $\pi$, and bracket-verified inverse sine `verified_asin_0_1` (`[0, 1]`, width $< 5 \times 10^{-14}$ via alternating Taylor enclosures of $\sin, \cos$ and monotone Newton bracketing) use pure IEEE-754 arithmetic with exact postcondition checks (`mul_up(lo, lo) <= xl && mul_dn(hi, hi) >= xh`). Every exported scalar in `certificate.json` is written as an exact integer dyadic triple `[sign, mant, exp2]` representing $(-1)^{\text{sign}} \cdot \text{mant} \cdot 2^{\text{exp2}}$.

2. **Half-turn unit-square polar quadrature for $\Psi_5(s; \nu)$:** Substituting $\theta = \pi u$ ($u \in [0, 1]$, $d\theta = \pi\,du$) into
   $$\Psi_5(s; \nu) = \frac{4}{\pi} \int_0^\pi \int_0^\infty r e^{-r^2} \sqrt{\bigl(P(r; \nu) + s U_+(r)\cos\theta\bigr)^2 + \bigl(s U_-(r)\sin\theta\bigr)^2}\,dr\,d\theta$$
   cancels $\pi$ identically to yield
   $$\Psi_5(s; \nu) = 4 \int_0^1 \int_0^\infty r e^{-r^2} \sqrt{W(r, u; s, \nu)}\,dr\,du$$
   over the exact dyadic rectangle $[0, \frac{15}{2}] \times [0, 1]$ (eliminating any uncovered $[\pi_{\mathrm{lo}}, \pi]$ boundary strip) plus an explicit closed-form exponential radial tail on $r \ge \frac{15}{2}$ ($e^{-225/4} < 4 \times 10^{-25}$). Adaptive $3 \times 3$ Gauss–Legendre quadrature with 6th-order univariate interval Taylor jets `Jet<6>` bounds the 2D Peano remainder by $\frac{16}{175}(dr^7\,du\,[F_r]_6 + dr\,du^7\,[F_u]_6)$ whenever $W > 0$, falling back to outward box enclosures near zeros of $W$.

### 2.2 Outer Domain Reduction (Claim 1) & Continuum Covers

For row $r_j = (\ell_j, \beta_j, b_{A,j}, b_{B,j}, \nu_{5,j}) / 10^6$, let $\kappa_j = \frac{1}{\varepsilon_1} - \frac{b_{A,j}^2 + b_{B,j}^2}{\eta} > 0$ and $L_{s,j} = 2\sqrt{1 + b_{A,j}^2 + b_{B,j}^2}$ (the global $s$-Lipschitz constant of $\Psi_5(\cdot; \nu)$):
- Since $\Psi_5(\sigma\sqrt{U}; \nu) \le \Psi_5(0; \nu) + L_{s,j} \sigma \mathbb{E}[\sqrt{U}] \le \Psi_5(0; \nu) + L_{s,j} \rho \sigma$, any $\sigma \ge \frac{L_{s,j}\rho}{\kappa_j}$ satisfies $G_j(\sigma, \nu; U) \le G_j(0, \nu; U)$. Across all 25 `g80` rows at $\rho \le \frac{886227}{10^6}$, $\frac{L_{s,j}\rho}{\kappa_j} < \frac{13}{8} = 1.625 = \sigma_{\max}$.
- Similarly, since $\Psi_5(s; \nu) = 2\mathbb{E}|L + \nu e_{3,2} + s D|$ satisfies $|\Psi_5(s; \nu_1) - \Psi_5(s; \nu_2)| \le 2\lVert e_{3,2}\rVert_2 |\nu_1 - \nu_2| = 2|\nu_1 - \nu_2|$, for any $|\nu| \ge \eta$ with boundary point $\nu_0 = \operatorname{sgn}(\nu)\,\eta$ we have $G_j(\sigma, \nu; U) - G_j(\sigma, \nu_0; U) \le 2(|\nu| - \eta) - (\nu^2 - \eta^2)/\eta = -(|\nu| - \eta)^2/\eta \le 0$, so $|\nu| \ge \eta$ is dominated by $\pm\eta$; our dyadic $\nu$-grids span $[-\frac{144}{1024}, +\frac{144}{1024}] = [-0.140625, +0.140625] \supset [-\eta, +\eta]$.
- By `(L2)` ($\mathbb{E}[U^2] = 2 + x^2 \le 44$), $x \in [0, \sqrt{42}] \subset [0, \frac{415}{64}]$.

On each $\nu$-slab $[\nu_0, \nu_1]$ (by convexity of $\nu \mapsto \Psi_5(s; \nu)$, we have $\Psi_5(s; (1-\lambda)\nu_0 + \lambda\nu_1) - \frac{((1-\lambda)\nu_0 + \lambda\nu_1)^2}{\eta} \le (1-\lambda)u_0 + \lambda u_1 + \lambda(1-\lambda)\frac{(\nu_1 - \nu_0)^2}{\eta}$, maximized exactly by `max_nu_slab_quad`), each $(\sigma, x)$-box $[\sigma_a, \sigma_b] \times [x_a, x_b]$ is bounded via endpoint monotonicity in $x$ (`Moment.MPoly.J_endpoint` since $a_6 \ge 0$) and 16-panel 2nd-order Taylor interval bounds in $\sigma$, both for plain degree-6 polynomial majorants $P(s) = a_0 + a_1 s + a_2 s^2 + a_4 s^4 + a_6 s^6 \ge \Psi_5(s; \nu_i)$ (`(L1)–(L4)`) and for $C^1$ quadratic-spline Stein majorants $A_0(c) + P_{\mathrm{rest}}(s) + \Psi_W(s; c) \ge \Psi_5(s; \nu_i)$ with quartic penalty $+\frac{M_i}{24}x^2\sigma^4$ (`Stein.lean`, `(L1)–(L5)`).

### 2.3 Strictly Interior Dyadic 4-Atom Law in $\mathcal{L}(\sqrt{\pi}/2)$

At $\rho_0 = \frac{2287}{2500} = 0.9148$, `LAWREP` mixed active LP atoms with a 4-atom Gauss–Laguerre law on $\{14/25, 33/25, 53/25, 77/25\}$ whose radial first moment is $\approx 0.89748 > \frac{\sqrt{\pi}}{2}$, making it inadmissible under $\mathcal{L}(\sqrt{\pi}/2)$ (verified as negative control `C15` in `test_controls.py`). Instead, we construct the exact dyadic 4-atom law `INT4` on
$$r \in \left\{\frac{1}{4},\; 1,\; \frac{7}{4},\; \frac{11}{4}\right\}, \qquad p = \left(\frac{1129}{3375},\; \frac{135523}{259875},\; \frac{125}{891},\; \frac{262}{70875}\right),$$
which satisfies:
$$\sum_{k=1}^4 p_k = 1, \quad \mathbb{E}[U] = 1, \quad \mathbb{E}[U^2] = \frac{41}{20} = 2.05 \in (2, 44), \quad \mathbb{E}[U^3] = \frac{123}{20} = 6.15 < 9\left(\frac{41}{20}\right) - 12 = 6.45,$$
and
$$\mathbb{E}[\sqrt{U}] = \frac{191743}{222750} = 0.860799102\ldots < \frac{\sqrt{\pi}}{2} = 0.886226925\ldots.$$
Mixing active simplex atoms with a small weight on `INT4` and solving an exact 128-bit rational two-pivot projection (`QDEN = 10^{10}`) produces exact rational weights $p_k \in \mathbb{Q}_{>0}$ satisfying `(L1)` with equality and `(L2)–(L4)` with strict interior slack on all 25 rows.

---

## 3. Certified Tables (`verify.py --print-tables`)

### 3.1 Certified 25-Row Law-Layer Caps on `g80 = (1, -4/5, 341/2500)`

All upper bounds (`S_5`, `C_cert`, `C_stein`, `G_cert^+`) are formatted with exact outward ceiling rounding; `C_lb` is formatted with exact floor rounding.

| Row | Active27 | `S_5` (Gauss hi) | `C_lb` (exact `L(√π/2)`) | `C_cert` (`ρ*`) | `C_cert` (`0.886227`) | `C_stein` (`(L1)–(L5)`) | `G_cert^+` (`ρ*`) |
|---|---:|---:|---:|---:|---:|---:|---:|
| `0.6600` | yes | `1.03194289` | `1.04911128` | `1.04970476` | `1.04970685` | `1.04767130` | `1.03827394` |
| `0.6800` | aux | `1.06149227` | `1.07977896` | `1.08084570` | `1.08084580` | `1.07869273` | `1.06690369` |
| `0.7000` | yes | `1.09256478` | `1.11254607` | `1.11337419` | `1.11337601` | `1.11176988` | `1.09647551` |
| `0.7200` | yes | `1.12518175` | `1.14752135` | `1.14808803` | `1.14809036` | `1.14701572` | `1.12772989` |
| `0.7400` | yes | `1.15937828` | `1.18484298` | `1.18524751` | `1.18524995` | `1.18457147` | `1.16086318` |
| `0.7600` | yes | `1.19519804` | `1.22468805` | `1.22483542` | `1.22483542` | — | `1.19579033` |
| `0.7800` | yes | `1.23263695` | `1.26708651` | `1.26759393` | `1.26759620` | — | `1.23317870` |
| `0.7900` | yes | `1.25196433` | `1.28937687` | `1.28940372` | `1.28940372` | — | `1.25201110` |
| `0.8000` | yes | `1.27170599` | `1.31229217` | `1.31231276` | `1.31231276` | — | `1.27173586` |
| `0.8100` | yes | `1.29184835` | `1.33583219` | `1.33586156` | `1.33586156` | — | `1.29187946` |
| `0.8200` | yes | `1.31239711` | `1.36001277` | `1.36004050` | `1.36004284` | — | `1.31242152` |
| `0.8300` | yes | `1.33336940` | `1.38486021` | `1.38489012` | `1.38489259` | — | `1.33339299` |
| `0.8400` | yes | `1.35470300` | `1.41033084` | `1.41034187` | `1.41034421` | — | `1.35470593` |
| `0.8425` | yes | `1.36010969` | `1.41681644` | `1.41682799` | `1.41682998` | — | `1.36011278` |
| `0.8450` | yes | `1.36552697` | `1.42332307` | `1.42333521` | `1.42333645` | — | `1.36553036` |
| `0.8475` | yes | `1.37098575` | `1.42989138` | `1.42990408` | `1.42990605` | — | `1.37098924` |
| `0.8500` | yes | `1.37643282` | `1.43646904` | `1.43648220` | `1.43648458` | — | `1.37643675` |
| `0.8525` | yes | `1.38193092` | `1.44311714` | `1.44313080` | `1.44313265` | — | `1.38193538` |
| `0.8550` | yes | `1.38743530` | `1.44978315` | `1.44979719` | `1.44979945` | — | `1.38744011` |
| `0.8600` | yes | `1.39854610` | `1.46327673` | `1.46329155` | `1.46329290` | — | `1.39855102` |
| `0.8650` | yes | `1.40973104` | `1.47692149` | `1.47693713` | `1.47693955` | — | `1.40973567` |
| `0.8700` | yes | `1.42100573` | `1.49073397` | `1.49075049` | `1.49075137` | — | `1.42101046` |
| `0.8750` | yes | `1.43237016` | `1.50471503` | `1.50473290` | `1.50473482` | — | `1.43237491` |
| `0.8800` | yes | `1.44383240` | `1.51887450` | `1.51889550` | `1.51889794` | — | `1.44383667` |
| `0.8860` | yes | `1.45731110` | `1.53591069` | `1.53593645` | `1.53593844` | — | `1.45731276` |

### 3.2 Certified 27-Piece Cover Rooms at `τ = 1000/1403`

Each piece $[a_p, b_p]$ evaluates $p_j(t) = t^2 - 2\ell_j t + C_{\mathrm{cert},j}(\rho_*)$ at its exact rational endpoints; $\Delta F_j = (\nu_{\mathrm{plain}} - \nu_{5,j})^2/\eta$ is the closed-form $u = 0$ zero-content shift (`4.44`).

| Piece | `[a_p, b_p]` | Row | `max_{[a_p, b_p]} p_j(t)` (`ρ*`) | Certified Room `τ - max p_j` | `ΔF_j` (`u = 0` shift) |
|---:|---|---|---:|---:|---:|
| `P01` | `[0.528000, 0.565000]` | `0.6600` | `0.70341385` | `+0.00934453` | `0.00335640` |
| `P02` | `[0.565000, 0.600000]` | `0.7000` | `0.70882289` | `+0.00393549` | `0.00274349` |
| `P03` | `[0.600000, 0.625000]` | `0.7000` | `0.70476219` | `+0.00799619` | `0.00274349` |
| `P04` | `[0.625000, 0.649000]` | `0.7200` | `0.70631928` | `+0.00643910` | `0.00240066` |
| `P05` | `[0.649000, 0.670000]` | `0.7400` | `0.70811050` | `+0.00464787` | `0.00204062` |
| `P06` | `[0.670000, 0.690000]` | `0.7400` | `0.70674155` | `+0.00601682` | `0.00204062` |
| `P07` | `[0.690000, 0.710000]` | `0.7600` | `0.70860502` | `+0.00415335` | `0.00167020` |
| `P08` | `[0.710000, 0.730000]` | `0.7800` | `0.71112859` | `+0.00162978` | `0.00129969` |
| `P09` | `[0.730000, 0.750000]` | `0.7900` | `0.71112108` | `+0.00163730` | `0.00111830` |
| `P10` | `[0.750000, 0.770000]` | `0.8000` | `0.71155826` | `+0.00120011` | `0.00094138` |
| `P11` | `[0.770000, 0.790000]` | `0.8100` | `0.71196290` | `+0.00079548` | `0.00077154` |
| `P12` | `[0.790000, 0.814821]` | `0.8200` | `0.71229264` | `+0.00046574` | `0.00061093` |
| `P13` | `[0.814821, 0.824892]` | `0.8200` | `0.71246563` | `+0.00029275` | `0.00061093` |
| `P14` | `[0.824892, 0.834936]` | `0.8300` | `0.71266645` | `+0.00009192` | `0.00046168` |
| `P15` | `[0.834936, 0.841205]` | `0.8400` | `0.71268261` | `+0.00007576` | `0.00032759` |
| `P16` | `[0.841205, 0.843712]` | `0.8425` | `0.71269970` | `+0.00005867` | `0.00029669` |
| `P17` | `[0.843712, 0.846219]` | `0.8450` | `0.71271011` | `+0.00004827` | `0.00026689` |
| `P18` | `[0.846219, 0.848723]` | `0.8475` | `0.71271362` | `+0.00004475` | `0.00023824` |
| `P19` | `[0.848723, 0.851232]` | `0.8500` | `0.71271414` | `+0.00004423` | `0.00021122` |
| `P20` | `[0.851232, 0.853737]` | `0.8525` | `0.71271075` | `+0.00004763` | `0.00018538` |
| `P21` | `[0.853737, 0.857495]` | `0.8550` | `0.71270030` | `+0.00005808` | `0.00016088` |
| `P22` | `[0.857495, 0.862498]` | `0.8600` | `0.71267902` | `+0.00007936` | `0.00011622` |
| `P23` | `[0.862498, 0.867501]` | `0.8650` | `0.71261556` | `+0.00014282` | `0.00007803` |
| `P24` | `[0.867501, 0.872505]` | `0.8700` | `0.71252315` | `+0.00023522` | `0.00004676` |
| `P25` | `[0.872505, 0.877504]` | `0.8750` | `0.71240151` | `+0.00035686` | `0.00002298` |
| `P26` | `[0.877504, 0.882990]` | `0.8800` | `0.71225171` | `+0.00050667` | `0.00000728` |
| `P27` | `[0.882990, 0.886227]` | `0.8860` | `0.71205733` | `+0.00070104` | `0.00000000` |

Notice on `P12..P22` (`0.8200..0.8600`) that $\Delta F_j > \text{room}_p$ (e.g. `0.00021122 > +0.00004423` on `P19`), proving in exact rationals that naive $\kappa_h = 0$ `fundFull` zero-content addition breaches $\tau = \frac{1000}{1403}$, while $F_j(\nu_{\mathrm{plain}}) \le G_{\mathrm{cert},j}^+$ holds automatically at $u = 0$ (`\eta_{h,j} = 0` in `H8'_j`) and the zero-energy deficit share $\frac{\Delta F_j}{G_{\mathrm{cert},j}^+ - F_j(\nu_{5,j})}$ never exceeds `0.209113 < 0.35`.

---

## 4. Independent Replay & Negative Controls

### 4.1 Pure-`Fraction` Verification & 26-Control Suite (< 2s on Laptop)

```bash
python3 -IB research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/verify.py
python3 -IB -O research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/verify.py --print-tables
python3 -IB -O research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/test_controls.py
```

`verify.py` executes 4 independent gates:
- **Gate 0:** AST audit forbidding `float`, `Decimal`, `complex`, float literals, and `assert`; file-size `< 300 KB` check; `certify_g80_law_caps.cpp` SHA-256 verification; static C++ zero-`libm` & `FE_UPWARD` audit; and regex bindings to `Moment.lean`, `Stein.lean`, `MassNodes.lean`, `WitnessCap.lean`, and `BufferedCubicRadius.lean`.
- **Gate 1:** Machin $\pi$ bracket (`width < 10^{-32}`), sharp-radius ordering $\frac{\sqrt{\pi}}{2} < \frac{88622692545276}{10^{14}} < \frac{886227}{10^6} < \frac{2287}{2500}$, Claim 1 outer-domain bounds across all 25 rows, and Row `0.8500` $s = 0, \nu = 0$ closed-form / 1D / 2D overlap.
- **Gate 2:** Exact `Fraction` verification of all 25 multi-atom primal witnesses in $\mathcal{L}(\sqrt{\pi}/2)$, primal/dual ordering $C_{\mathrm{lb},j} \le C_{\mathrm{cert},j}(\rho_*) \le C_{\mathrm{cert},j}(0.886227)$, strict Stein improvement $C_{\mathrm{cert,stein},j} < C_{\mathrm{lb},j}$ on `0.6600..0.7400`, pure-`Fraction` replay of all 3 exported `sample_plain_box`es (`0.6600, 0.8475, 0.8500`) and `sample_stein_box` (`0.6600`, including pure-`Fraction` Taylor `arcsin` evaluation of $\Psi_W(1/2; c_{\mathrm{lo}})$), and live C++ negative-control receipts.
- **Gate 3:** Exact `Fraction` `(E1)` cutoffs (`4.18(a)`, Parseval, `MassNodes.lean`, Bernstein sixth-moment), `(E2)–(E3)` 27-piece & 28-piece rooms and 24/25-row lower-hull envelopes at $\tau = 1000/1403$, zero-content `4.44` / `H8'_j` checks, and all 4 explicit unitary-projection driver pairs.

`test_controls.py` runs **26 negative & adversarial controls** (`C01–C26`), testing AST & zero-`libm` enforcement, SHA-256 mutation, false sharp radius `88622692545275/10^14 < √π/2`, $+10^{-8}$ steps past all four `(E1)` cutoffs, isolated violations of each `(L1)`, `(L2)`, `(L3)`, and `(L4)` (including rejection of a $\rho_0 = 0.95133$-admissible 3-atom law under $\rho_* = \sqrt{\pi}/2$), plain and Stein box corruptions, broken piece contiguity, peak-row inflation, tightening $K^*$ from `1.403` to `1.4032` (defeated already by the exact `0.8500` primal witness `C_lb`), naive $\kappa_h = 0$ `fundFull` failure on `P19`, and violation of explicit driver pair $c = 29/100$.

### 4.2 Full C++17 Regeneration from Scratch

```bash
g++ -O3 -std=c++17 -ffp-contract=off -frounding-math -pthread -Wall -Wextra -Werror \
  research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/certify_g80_law_caps.cpp \
  -o certify_g80_law_caps
./certify_g80_law_caps \
  --cpp research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/certify_g80_law_caps.cpp \
  --out research/higher-degree/code/degree5-g80-law-caps-gemini-41f5/certificate.json \
  --threads 8
```
