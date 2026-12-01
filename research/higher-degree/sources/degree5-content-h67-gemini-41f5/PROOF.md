# Continuum `(u, χ)` Law-Program (`H7`) and First-Chaos Content (`H6`) Certification across the `g80` Degree-5 Covering Pieces (`#623`, `#453`)

**Agent-ID:** `gemini-41f5`  
**Date:** 1 December 2026  
**Tracking:** Refs `#623`, `#453` (`H6` & `H7` on `g80`)  
**Status:** **`P + C, author only`** (unreviewed; awaiting independent replay)  
**Problem reference:** [`P1-content-law-on-covering-rows.md`](../degree5-attack-2026-11-25/problems/P1-content-law-on-covering-rows.md), [`DESIGN.md`](../degree5-design-2026-11-25/DESIGN.md) §5  
**Code & Verifier:** [`certify_g80_h67.cpp`](../../code/degree5-content-h67-gemini-41f5/certify_g80_h67.cpp), [`g80_cover_spec.json`](../../code/degree5-content-h67-gemini-41f5/g80_cover_spec.json), [`verify.py`](../../code/degree5-content-h67-gemini-41f5/verify.py), [`test_controls.py`](../../code/degree5-content-h67-gemini-41f5/test_controls.py), [`result.json`](../../code/degree5-content-h67-gemini-41f5/result.json)

---

## 1. Executive Summary and Scope Discipline

Fix the degree-5 witness
$$g_{80} = \bigl(1,\; -\varepsilon_1,\; \eta\bigr) = \Bigl(1,\; -\frac{4}{5},\; \frac{341}{2500}\Bigr), \qquad p_1 := \frac{1}{\varepsilon_1} = \frac{5}{4}, \qquad \tau := \frac{1000}{1403} = 0.7127583749\dots$$
(model value $1/N_5 \approx 1.403117$). Across the visible-amplitude range
$$t \in \left[\frac{3}{5},\; \frac{886227}{10^6}\right] \supset \left[\frac{3}{5},\; \frac{\sqrt{\pi}}{2}\right],$$
covered contiguously by **26 exact rational pieces `P03`–`P28`** assigned to **23 exact denominator-$10^6$ rational `g80` rows `0.7000`–`0.8860`** (tabulated in [`g80_cover_spec.json`](../../code/degree5-content-h67-gemini-41f5/g80_cover_spec.json)), this package proves and certifies the **full 2D continuum `(u, χ)` law-program (`H7`) and first-chaos content (`H6`) layer** on
$$(u, \chi) \in \bigl(0,\; u_{\mathrm{cap,hi}}(a_j)\bigr] \times [0, 42], \qquad u_{\mathrm{cap,hi}}(a_j) > \frac{16}{25}\Bigl(\frac{\pi}{4} - a_j^2\Bigr),$$
with **zero $u$-grid discretization gap**, **zero $\chi$-grid gap**, and **zero $U$-quadrature gap** on $U \in [0, \infty)$.

### Headline Results

1. **Gap-Free 2D Continuum `(u, χ)` Cover Matched Directly to Master `G80LC` Caps (`2,260` Certificates across `18` `< 185 KB` Shards, `P + C, author only`):**
   - Covers every piece **`P03`–`P28`** ($t \in [3/5, 886227/10^6] \supset [3/5, \sqrt{\pi}/2]$) continuously over $(u, \chi) \in (0, u_{\mathrm{cap,hi}}(a_j)] \times [0, 42]$ against master's exact certified `G80LC` row law caps (`STATUS.md` row `4.59`: `C_cert_stein_dy` on `0.7000`–`0.7400`, `C_cert_star_dy` at $\rho_* = \sqrt{\pi}/2$ on `0.7600`–`0.8860`, audited live in `verify.py`), with uniform deficit share $\kappa_{AB} = 13/20$ (leaving $1 - \kappa_{AB} = 7/20 = 0.35$ for `H8`) and exact budget split $\eta_{AB} + \eta_h \le \mathrm{room}_{G80LC}$ (`85%`/`15%` on `P03`–`P11`, `95%`/`5%` on `P12`–`P28`): **`26` `LOW_U_DF`** small-$u$ strips, **`0` `INFEAS_R1`** Rice-gate Farkas exclusions, **`664` `KAEP_DF`** unconditional dimension-free closures, and **`1,570` `H7_ALLOW`** single-square Fenchel continuum allowance covers.
   - Outward-rounded zero-`libm` C++17 (`FE_UPWARD`) certifies all `2,260` certificates on $U \in [0, 1024]$ with worst margin **`-0x1.ad8376p-24` $\le -1.0000 \times 10^{-7} \le -10^{-9}$** (`result.json`), while pure-`Fraction` `verify.py` certifies $U \in [1024, \infty)$ cubic tail dominance (with explicit $k_{q,\mathrm{lo}} \ge 0$ check) and exact 2D event-slab gap-free partitioning on every piece.
2. **Unconditional All-Dimension Closure (`θ = +∞`, Zero `H6`) on `P28` ($t \in [0.882990, 0.886227]$):**
   - Using exact monotone rational Stein poles $c_m \in \{1/4, 1/2, 1, 2, 4, 8, 16, 24, 36, 54, 80, 120\}$ ($B_m(U) = c_m - \frac{c_m^2}{c_m + U} - \frac{c_m^2}{(c_m + U)^2}$, whose $v = r = 0$ base specialization $\mathbb{E}_{\mathrm{Exp}(1)}[B_m(U)] = 0$ is audited by both runtime C++17 and pure-`Fraction` self-tests), Coupled-Gram cuts $s_g \in \{2, 3, 9/2, 7, 12, 20, 35, 60, 100\}$, and tail cutoff $U_0 = 1024$, the top piece **`P28` (`1/26` pieces)** closes unconditionally with **zero `H7_ALLOW` certificates** (`1` `LOW_U_DF` + `21` `KAEP_DF`, leaving $\eta_h \ge 35.05\text{ ppm}$ for `H8`).
3. **Structured-Family `H6` Closures & Exact Algebraic Controls (`P + C, author only`):**
   - **Zero-content & Hurwitz–Radon proper-Gaussian cubics (`26/26` pieces):** Global minimum certified allowance across all 26 pieces is $\min_{j=3}^{28} \theta_j = \frac{1}{1000} = 0.0010 > 0$, closing **all 26/26 pieces** for every cubic with $\Pi_1[q h(|q|^2)] = 0$, including $P_{3,1}(q^2) = 0$ (`conjecture-K/STATUS.md` `3.24`), decoupled holomorphic bulks, and the exact Hurwitz–Radon proper-Gaussian cubics $R_c$ ($c \in \{1, 2, 4\}$, exact Wick fourth cumulants $\chi(R_c) = 6/c \in \{6, 3, 3/2\}$).
   - **Reviewed structured classes (`conjecture-K/STATUS.md` `6.3.28, 6.3.36, 6.3.37, 6.3.39`):**
     * `6.3.37` / `6.3.39` $d = 1$ ($\Theta = 5/3$), `6.3.28` $m \ge 4$ ($11/9$), `6.3.36` $m_i \ge 12$ ($91/144$): **`2/26` pieces** (`P27`–`P28`, $[0.877504, 0.886227]$);
     * `6.3.39` $d \ge 2$ ($6/11$), `6.3.36` $m_i \ge 23$ ($16226/43875$), `6.3.28` $m \ge 21$ ($77/216$), `6.3.39` $d \ge 3$ ($173/594$): **`3/26` pieces** (`P26`–`P28`, $[0.872505, 0.886227]$);
     * `6.3.39` $d \ge 4$ ($175/888$): **`4/26` pieces** (`P25`–`P28`, $[0.867501, 0.886227]$);
     * `6.3.39` $d \ge 8$ ($\Theta_8 = 257/4932$): **`5/26` pieces** (`P24`–`P28`, $[0.862498, 0.886227]$).
   - **Low-energy 1D Wick-junta controls ($u = 10^{-6}$):** Exact algebraic limit $\lim_{u \to 0^+} r_{h_X}(q_u) = \frac{256}{63} \approx 4.06349$, with outward-rounded C++17 enclosures at $u = 10^{-6}$: on `0.8000`, $r_{A,T_1} \in [3.686908, 4.466991]$, $r_{A,T_2} \in [3.663973, 4.493695]$; on `0.8650`, $r_{A,T_1} \in [3.641886, 4.519658]$, $r_{A,T_2} \in [3.615724, 4.550703]$; Rice-gate `(R1)` lower bound $\ge 0.884610 > 0.883$ on both rows.

| Piece | Row | Interval $[a_j, b_j]$ | $u_{\mathrm{cap,hi}}$ ($\uparrow$) | $\eta_{AB}$ ppm ($\downarrow$) | Certs | `LOW_U` | `INFEAS` | `KAEP_DF` | `H7_ALLOW` | $\min \theta_{\mathrm{allow}}$ ($\downarrow$) |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---|
| `P03` | `0.7000` | $[0.600000, 0.625000]$ | $0.272255$ | $8160.42$ | 99 | 1 | 0 | 9 | 89 | $1/1000$ ($0.0010$) |
| `P04` | `0.7200` | $[0.625000, 0.649000]$ | $0.252655$ | $6384.69$ | 92 | 1 | 0 | 9 | 82 | $3/1000$ ($0.0030$) |
| `P05` | `0.7400` | $[0.649000, 0.670000]$ | $0.233087$ | $4525.33$ | 85 | 1 | 0 | 9 | 75 | $3/1000$ ($0.0030$) |
| `P06` | `0.7400` | $[0.670000, 0.690000]$ | $0.215359$ | $5688.93$ | 78 | 1 | 0 | 9 | 68 | $1/200$ ($0.0050$) |
| `P07` | `0.7600` | $[0.690000, 0.710000]$ | $0.197951$ | $3530.35$ | 73 | 1 | 0 | 9 | 63 | $1/250$ ($0.0040$) |
| `P08` | `0.7800` | $[0.710000, 0.730000]$ | $0.180031$ | $1385.32$ | 89 | 1 | 0 | 15 | 73 | $1/1000$ ($0.0010$) |
| `P09` | `0.7900` | $[0.730000, 0.750000]$ | $0.161599$ | $1391.70$ | 75 | 1 | 0 | 14 | 60 | $1/250$ ($0.0040$) |
| `P10` | `0.8000` | $[0.750000, 0.770000]$ | $0.142655$ | $1020.09$ | 66 | 1 | 0 | 14 | 51 | $1/1000$ ($0.0010$) |
| `P11` | `0.8100` | $[0.770000, 0.790000]$ | $0.123199$ | $676.16$ | 62 | 1 | 0 | 14 | 47 | $1/1000$ ($0.0010$) |
| `P12` | `0.8200` | $[0.790000, 0.810000]$ | $0.103231$ | $442.45$ | 67 | 1 | 0 | 21 | 45 | $1/500$ ($0.0020$) |
| `P13` | `0.8200` | $[0.810000, 0.814821]$ | $0.082751$ | $563.02$ | 44 | 1 | 0 | 14 | 29 | $1/250$ ($0.0040$) |
| `P14` | `0.8200` | $[0.814821, 0.824892]$ | $0.077738$ | $278.11$ | 67 | 1 | 0 | 21 | 45 | $1/1000$ ($0.0010$) |
| `P15` | `0.8300` | $[0.824892, 0.834936]$ | $0.067169$ | $87.33$ | 175 | 1 | 0 | 41 | 133 | $1/500$ ($0.0020$) |
| `P16` | `0.8400` | $[0.834936, 0.841205]$ | $0.056500$ | $71.98$ | 140 | 1 | 0 | 41 | 98 | $1/1000$ ($0.0010$) |
| `P17` | `0.8425` | $[0.841205, 0.843712]$ | $0.049775$ | $55.74$ | 136 | 1 | 0 | 41 | 94 | $1/250$ ($0.0040$) |
| `P18` | `0.8450` | $[0.843712, 0.846219]$ | $0.047071$ | $45.85$ | 157 | 1 | 0 | 41 | 115 | $1/1000$ ($0.0010$) |
| `P19` | `0.8475` | $[0.846219, 0.848723]$ | $0.044360$ | $42.52$ | 153 | 1 | 0 | 40 | 112 | $1/250$ ($0.0040$) |
| `P20` | `0.8500` | $[0.848723, 0.851232]$ | $0.041644$ | $42.02$ | 135 | 1 | 0 | 40 | 94 | $1/500$ ($0.0020$) |
| `P21` | `0.8525` | $[0.851232, 0.853737]$ | $0.038914$ | $45.24$ | 111 | 1 | 0 | 40 | 70 | $1/1000$ ($0.0010$) |
| `P22` | `0.8550` | $[0.853737, 0.857495]$ | $0.036181$ | $55.17$ | 79 | 1 | 0 | 40 | 38 | $3/500$ ($0.0060$) |
| `P23` | `0.8600` | $[0.857495, 0.862498]$ | $0.032065$ | $75.39$ | 69 | 1 | 0 | 41 | 27 | $1/1000$ ($0.0010$) |
| `P24` | `0.8650` | $[0.862498, 0.867501]$ | $0.026558$ | $135.68$ | 64 | 1 | 0 | 28 | 35 | $133/1000$ ($0.1330$) |
| `P25` | `0.8700` | $[0.867501, 0.872505]$ | $0.021018$ | $223.46$ | 50 | 1 | 0 | 33 | 16 | $61/250$ ($0.2440$) |
| `P26` | `0.8750` | $[0.872505, 0.877504]$ | $0.015446$ | $339.02$ | 43 | 1 | 0 | 34 | 8 | $6/11$ ($0.5454$) |
| `P27` | `0.8800` | $[0.877504, 0.882990]$ | $0.009847$ | $481.33$ | 29 | 1 | 0 | 25 | 3 | $5/3$ ($1.6666$) |
| `P28` | `0.8860` | $[0.882990, 0.886227]$ | $0.003666$ | $665.99$ | 22 | 1 | 0 | 21 | 0 | **$\infty$ (pure DF)** |
| **Total** | **23 rows** | **$[0.600000, 0.886227]$** | — | $\ge 42.02$ | **2,260** | **26** | **0** | **664** | **1,570** | **$1/26$ pure DF; $26/26$ $\theta > 0$** |

### Explicit Scope and Upstream Interface Discipline

1. **What is proved and certified unconditionally here (`P + C, author only`):**
   - For every piece `P_j` ($j \in \{3, \dots, 28\}$) with the exact rational row parameters $(\ell_j, \beta_j, b_{A,j}, b_{B,j}, \nu_{5,j})$, law-cap envelope parameter $C_j$, budget split $(\eta_{AB,j}, \eta_{h,j}, \kappa_{AB,j})$, and tilted secant parameters $(\mu_{0,j}^{(m)}, b_j^{(m)}, \mu_{g,j}^{(m)})$ ($m \in \{1, 2\}$) recorded in [`g80_cover_spec.json`](../../code/degree5-content-h67-gemini-41f5/g80_cover_spec.json), the 2D continuum `(u, χ)` inequality
     $$\frac{\|c_{A,w}(q)\|_2^2 + \|c_{B,w}(q)\|_2^2}{4\,\mu_{\mathrm{eff}}(w; q)} \le \kappa_{AB,j}\Bigl(S_{5,j} - \Phi_{5,j}(q)\Bigr) + \eta_{AB,j}$$
     holds for **every** ambient dimension $n \ge 1$ and **every** remote cubic $q \in \mathcal{H}_{2,1}(\mathbb{C}^n)$ with energy $u = \|q\|_2^2 \in (0, u_{\mathrm{cap,hi}}(a_j)]$, fourth cumulant $\delta(q) = \mathbb{E}|q|^4 - 2 u^2 = \chi u^2$ ($\chi \in [0, 42]$), and Rice gate `(R1)` at $t \ge a_j$:
     - **Unconditionally (zero `H6` hypothesis, `θ_cert = +∞`)** across the entire 2D `(u, χ)` rectangle on the top piece **`P28`** ($t \in [0.882990, 0.886227]$), and on every `LOW_U_DF` and `KAEP_DF` sub-rectangle of `P03`–`P27`.
     - **Conditionally on `H6(θ_cert)`** ($\|c_{X,w}(q)\|_2^2 \le \theta_{\mathrm{cert}}\,\delta(q)\,\widehat{\omega}_{X,w}(q)$ on the active `H7_ALLOW` sub-rectangles of `P03`–`P27`), with exact per-piece certified floor $\theta_j = \min \theta_{\mathrm{cert}} \ge 1/1000 > 0$ — closing in particular **all 26/26 pieces** for every zero-content cubic (including $P_{3,1}(q^2) = 0$, Hurwitz–Radon proper-Gaussian cubics $R_c$ for $c \in \{1, 2, 4\}$, circle-weight fibres, and holomorphic bulks), and closing all reviewed structured-family classes of [`conjecture-K/STATUS.md`](../../../conjecture-K/STATUS.md) `6.3.28, 6.3.36, 6.3.37, 6.3.39` on `P24`–`P28` (`d >= 8`), `P25`–`P28` (`d >= 4`), `P26`–`P28` (`d >= 2, 3, m >= 21, m_i >= 23`), and `P27`–`P28` (`m_i >= 12, m >= 4, 6.3.37, d = 1`).
2. **Upstream inputs and open hypotheses (NOT re-proved here):**
   - **Sharp remote cubic energy cap (Lean):** $u = \varepsilon_1^2 \|p_{\mathrm{res}}\|_2^2 \le (16/25)(\pi/4 - a_j^2)$ is imported from the Lean 4 theorem `Grothe.LowerAnalytic.pres_sq_add_tOf_sq_le_pi_div_four` ([`BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean), `STATUS.md` `4.58` / [`SR57`](../sharp-radius-degree57-gemini-41f5/PROOF.md), **Lean**).
   - **Fourth-cumulant, sixth-moment, radial integration-by-parts, and Coupled-Gram bounds:** $0 \le \chi \le 42$ (`conjecture-K/STATUS.md` `3.4`, **Lean**), $\mathbb{E}[\sqrt{U}] \le \sqrt{\pi}/2 < 886227/10^6$ (`WitnessCap.lean`, **Lean**), $\mathbb{E}[U^3] \le 6 + 9\chi + (4045313/10^5)\chi^{3/2}$ (`conjecture-K/STATUS.md` `3.3`, **P + C**), the rational Stein-pole identity $\mathbb{E}[U f_m(U) - (1 + v)(f_m(U) + U f_m'(U)) - r U f_m'(U)] = 0$ for $f_m(U) = c_m/(c_m + U)$ (which follows from `Grothe.LowerAnalytic.radial_parts` in [`RadialParts.lean`](../../../../Grothe/LowerAnalytic/RadialParts.lean) through the $(v, r)$ reduction of [`RadialCut.lean`](../../../../Grothe/LowerAnalytic/RadialCut.lean); note that the `Exp(1)` zero-expectation self-tests in `certify_g80_h67.cpp` and `verify.py` check the $v = r = 0$ base-function specialization $\mathbb{E}_{\mathrm{Exp}(1)}[B_m(U)] = 0$, since $U = |q|^2/u$ is not $\mathrm{Exp}(1)$), and Coupled-Gram inequalities ($s_j \ge 2$, [`Gram.lean`](../../../../Grothe/Lower/Gram.lean)).
   - **Row law caps (`H4`, matched directly to `G80LC` on `master`):** All 23 row law caps $C_j$ and integer row parameters in [`g80_cover_spec.json`](../../code/degree5-content-h67-gemini-41f5/g80_cover_spec.json) are matched directly to `G80LC` (`STATUS.md` row `4.59`, [`certificate.json`](../../code/degree5-g80-law-caps-gemini-41f5/certificate.json), **P + C, author only** — using `C_cert_stein_dy` on `0.7000`–`0.7400` and `C_cert_star_dy` at $\rho_* = \sqrt{\pi}/2$ on `0.7600`–`0.8860`), and `verify.py` audits `Cj_spec >= C_G80LC` and exact integer row equality on all 23 rows live.
   - **Open hypotheses `H5` and `H8` (and remaining `H2` intermediate-$m$ window):** No package on `master` currently certifies the tilted `(A, B)` secant parameters $(\mu_0, b, \mu_g)$ for $T_1 = (7/20, 1/8)$ and $T_2 = (2/5, 3/20)$ (`H5`) or the finite-amplitude non-AB sector closure and $(\kappa_{AB,j}, \eta_{h,j})$ budget split (`H8`); both **`H5` and `H8` remain OPEN**, and `g80_cover_spec.json` carries their rational values strictly as explicit interface assumptions. (Likewise, `MIDTH2` row `4.60` closes `H2` unconditionally on `[0, 51/125]`, leaving intermediate mixed-sector $m$ on `(51/125, 3/5]` open.)
   - **Unconditional all-dimension `H6` on `P03`–`P27`:** General arbitrary-tensor `H6` inside the `H7_ALLOW` islands of `P03`–`P27` remains **open** in this package; §5 proves the exact algebraic identities of the matched principal-mode `(R, U)` split and charts the `H6`-free follow-up path.

---

## 2. Sharp Remote Energy Cap, Row Potentials, and Zero-`libm` 2D Enclosures

### 2.1 Exact Remote Cubic Energy Cap from Lean (`4.58` / `SR57`)

Let $(f, g)$ be a unimodular pair on $\mathbb{C}^{n+1}$ in the aligned frame $(H_{1,0})\,\mathrm{proj}(h) = t\,\zeta_0$ ($t = \operatorname{tOf}(n+1, f, g) \ge 0$), with $h = \frac{f+g}{2}$, $k = \frac{f-g}{2}$, and remote cubic projection $p_{\mathrm{res}} = P_{2,1}^{\mathrm{rem}} k \in \mathcal{H}_{2,1}(\mathbb{C}^n)$. By `Grothe.LowerAnalytic.pres_sq_add_tOf_sq_le_pi_div_four` ([`BufferedCubicRadius.lean`](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean), **Lean**),
$$\|p_{\mathrm{res}}\|_2^2 + t^2 \le \frac{\pi}{4} \qquad \forall\, t \in \Bigl[0, \frac{\sqrt{\pi}}{2}\Bigr].$$
On `g80` ($\varepsilon_1 = 4/5$), the rescaled remote cubic entering the row functional is $q := \varepsilon_1 p_{\mathrm{res}}$, so for every $t \in [a_j, b_j]$,
$$u := \|q\|_2^2 = \varepsilon_1^2 \|p_{\mathrm{res}}\|_2^2 \le \frac{16}{25}\Bigl(\frac{\pi}{4} - a_j^2\Bigr) < u_{\mathrm{cap,hi}}(a_j),$$
where `verify.py` checks $u_{\mathrm{cap,hi}}(a_j) > \frac{16}{25}(\frac{\pi_{\mathrm{hi}}}{4} - a_j^2)$ in exact `Fraction` arithmetic using Machin's Gaussian-integer enclosure of $\pi$ (width $< 10^{-27}$).

### 2.2 Row Functional $\Phi_5(q)$, Three-Channel Profiles, and Zero-`libm` C++17 Enclosures

For each rationalized row $(\ell, \beta, b_A, b_B, \nu_5)$ (with $c_2 = \nu_5/\sqrt{12}$, $c_1 = \beta - 6 c_2$, $c_0 = \ell - 2\beta + 6 c_2$, $a_{0,D} = 1 + b_A$, $a_{2,C} = -(b_A + b_B/\sqrt{2})$, $a_{2,S} = -(b_A - b_B/\sqrt{2})$), let $z = r e^{i\theta} \sim \mathcal{CN}(0, 1)$, $T = |z|^2 = r^2$, and
$$L(z) = z\bigl(c_0 + c_1 T + c_2 T^2\bigr), \qquad A_-(z; s) = L(z) - s\Bigl(1 - b_A(T - 1) - \frac{b_B}{\sqrt{2}}\,z^2\Bigr),$$
with odd real-analytic root curve $s(r_*) = r_* (c_0 + c_1 r_*^2 + c_2 r_*^4)/(a_{0,D} + a_{2,C} r_*^2)$ along $\theta = 0$ ($s'(r_*) > 0$ certified on every slab). The scalar row potential and three sector channels $(w_A, w_B, w_0)$ are
$$\Psi_5(s; \nu_5) := 2\,\mathbb{E}_z|A_-(z; s)|, \qquad g_\psi(v) := \Psi_5(\sqrt{v}; \nu_5) - k_q v, \qquad k_q := p_1 - \frac{b_A^2 + b_B^2}{\eta},$$
$$\Phi_5(q) := \mathbb{E}_q\bigl[g_\psi(|q|^2)\bigr] - \frac{\nu_5^2}{\eta}, \qquad S_5 := \sup_{u \ge 0}\left(\mathbb{E}_{T \sim \mathrm{Exp}(1)}\bigl[g_\psi(u T)\bigr] - \frac{\nu_5^2}{\eta}\right),$$
$$G_c(s) := -2\,\mathbb{E}_z\Bigl[\operatorname{Re}\bigl(\overline{w_c(z)}\,\operatorname{ph}(A_-(z; s))\bigr)\Bigr] \qquad (c \in \{A, B, 0\}), \qquad h_c(v) := \frac{G_c(\sqrt{v})}{\sqrt{v}}.$$
By $z \mapsto -z$ symmetry, $G_c$ is odd and $C^\infty$ near $s = 0$, so $h_c(v)$ is $C^\infty$ on $[0, \infty)$ with finite $h_c(0), h_c'(0)$ and $O(v^{-1/2})$ decay as $v \to \infty$ (with $h_c'(v) = P_c(1/\sqrt{v}) v^{-3/2}$ on $v \ge 64$).

`certify_g80_h67.cpp` (compiled with `-O3 -std=c++17 -ffp-contract=off -frounding-math -Wall -Wextra -Werror -pthread`, `#ifdef NDEBUG #error`, zero `<cmath>` transcendentals, zero `strtod`, `fesetround(FE_UPWARD)` with `asm volatile` barriers, and runtime FPU/SHA-256 self-tests) encloses all 23 rows from first principles via four overlapping analytic charts:

1. **Origin Taylor–Cauchy jet collar ($0 \le r_* \le r_{s,\mathrm{cap}} = 0.098$, $s \le s_1 = 3/64$):** Computes the exact $1$st and $3$rd radial jets $(c_{1,0}, c_{3,0})$ in `Jet1D<Aff2, 3>` (`1600 × 8` shifted-polar grid, zero singularity at $z = r_*$) and the uniform 5th-order remainder `C5` in `Jet1D<Ival, 5>` (`144 × 36`), bounded on $\rho \ge R_{\max,0} = 8.5$ by an analytic Cauchy-disk tail.
2. **Shifted-vortex three-tier polar slabs ($r_* \in [0.035, r_{s,\max}]$, covering $s \in [s_{0,v}, 8.0]$):** Cancels the $1/|A_-|$ vortex singularity analytically via $z = r_* + \rho e^{i\phi}$ in `Poly3Q` (`Quad1D` quadratic enclosures in $r_*$), with seam-intersection consistency verified across the overlap $[s_{0,v}, s_{\mathrm{cap,lo}}]$ and $[s_1, 8.0]$.
3. **Asymptotic inverse-radius chart ($\varepsilon = 1/s \in [0, 1/8]$, $v \ge 64$):** Encloses $G_c(1/\varepsilon)$ and $P_c(\varepsilon) = s^3 h_c'(s^2)$ across $20$ $\varepsilon$-panels, giving rigorous global caps $H_{\max}, A_{\max}, B_{\max}, M_{h'}$ and $P_\infty$ across all $v \in [0, \infty)$.
4. **Convex-chord `GL3PsiEngine` scalar enclosure for $g_\psi(v)$:** Encloses $\Psi_5(s_m)$ at 631 nodes $s_m \in [0, 8]$ to $< 10^{-9}$ using $3 \times 3$ Polar Gauss–Legendre with 6th-order `Jet<6>` Peano remainders. Since $\Psi_5(s)$ is convex ($\Psi_5''(s) \ge 0$, $\Psi_5'(0) = 0$) and nondecreasing, secant chords upper-bound $\Psi_5$ on $[s_m, s_{m+1}]$ while preceding-panel secant extensions lower-bound $\Psi_5$ on $[s_m, s_{m+1}]$, enclosing $g_\psi(v) = \Psi_5(\sqrt{v}) - k_q v$ via exact quadratic `Quad1D` polynomials; separating exact $-k_q u$ from $\mathbb{E}_{T \sim \mathrm{Exp}(1)}[\Psi_5(\sqrt{u T})]$ via Jensen's inequality on `8,192` exponential panels resolves $S_5 - S_{5,\mathrm{lo}}$ to $< 1\text{ ppm}$ on `0.8475`.

---

## 3. Two-Tilt Concave Blending, Topkis `(T2)`, and Continuum `(u, χ)` Dual Modes

### 3.1 Convex Two-Tilt Blending and Topkis `(T2)` Quadratic Majorant

For each row $j$, let tilts $T_1 = (\sigma_{A,1}, \sigma_{B,1}) = (\frac{7}{20}, \frac{1}{8})$ and $T_2 = (\sigma_{A,2}, \sigma_{B,2}) = (\frac{2}{5}, \frac{3}{20})$ have certified secant parameters $(\mu_{0,m}, b_m, \mu_{g,m})$ ($m \in \{1, 2\}$) satisfying the finite-amplitude `(T2)` lower bound
$$M_m(x) := \max\bigl(\mu_{0,m} - c_3 b_m x,\; \mu_{g,m}\bigr)\,x^2, \qquad c_3 := \Gamma(5/2) = \frac{3\sqrt{\pi}}{4} \le c_{3,\mathrm{hi}} := \frac{1329341}{10^6}.$$
On `g80`, tilt $T_1$ has **$b_1 = 0$ and $\mu_{0,1} = \mu_{g,1}$ globally across all 23 rows `0.7000`–`0.8860`**. For any blend weight $w \in [0, 1]$ with $\sigma_X(w) = (1 - w)\sigma_{X,1} + w\sigma_{X,2}$, $\mu_0(w) = (1-w)\mu_{0,1} + w\mu_{0,2}$, $b(w) = (1-w)b_1 + w b_2$, $\mu_g(w) = (1-w)\mu_{g,1} + w\mu_{g,2}$:

**Proposition 3.1 (Topkis `(T2)` Effective Margin).** *Suppose $\|c_{A,w}(q)\|_2^2 + \|c_{B,w}(q)\|_2^2 \le C_{\mathrm{cap}}^2$ and $x_{\mathrm{cap}} > 0$ satisfies $(x_{\mathrm{cap}}\,\mu_g(w))^2 \ge c_{3,\mathrm{hi}}^2\,C_{\mathrm{cap}}^2$. Putting $\mu_{\mathrm{eff}} := \max(\mu_0(w) - b(w) x_{\mathrm{cap}},\; \mu_g(w))$,*
$$\sup_{x \ge 0}\Bigl(c\,x - M_w(x)\Bigr) \le \frac{c^2}{4\,\mu_{\mathrm{eff}}} \qquad \forall\, 0 \le c \le C_{\mathrm{cap}}.$$

*Proof.* If $x > C_{\mathrm{cap}}/\mu_g(w)$, then $M_w(x) \ge \mu_g(w) x^2 > C_{\mathrm{cap}} x \ge c x$, so $c x - M_w(x) < 0 \le c^2/(4\mu_{\mathrm{eff}})$. If $0 \le x \le C_{\mathrm{cap}}/\mu_g(w)$, then $c_3 x \le c_{3,\mathrm{hi}} C_{\mathrm{cap}} / \mu_g(w) \le x_{\mathrm{cap}}$, whence $\max(\mu_0(w) - c_3 b(w) x, \mu_g(w)) \ge \max(\mu_0(w) - b(w) x_{\mathrm{cap}}, \mu_g(w)) = \mu_{\mathrm{eff}}$ and $c x - M_w(x) \le c x - \mu_{\mathrm{eff}} x^2 \le c^2/(4\mu_{\mathrm{eff}})$. When $b(w) = 0$ (all $w = 0$ certificates on `g80`), $\mu_{\mathrm{eff}} = \mu_0(w) = \mu_g(w)$ unconditionally. $\square$

### 3.2 Four Continuum `(u, χ)` Dual Certificate Modes

Every rectangle $R = [u_{\mathrm{lo}}, u_{\mathrm{hi}}] \times [\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}] \subseteq [0, u_{\mathrm{cap,hi}}(a_j)] \times [0, 42]$ on piece $P_j$ is certified by one of four exact-rational modes (verified simultaneously in `certify_g80_h67.cpp` on $U \in [0, U_0]$ and in pure-`Fraction` `verify.py` on $U \in [U_0, \infty)$, with $U_0 = 1024$):

1. **`LOW_U_DF` (Exact small-$u$ dimension-free strip $u \in [0, u_{\mathrm{hi}}], \chi \in [0, 42]$):**
   Since $\Pi_1[q] = 0$, subtracting $h_{X,w}(0)$ leaves $\Pi_1[q h_{X,w}(|q|^2)] = \Pi_1[q(h_{X,w}(|q|^2) - h_{X,w}(0))]$, so Cauchy–Schwarz and $|h_{X,w}(v) - h_{X,w}(0)| \le M_{h',X} v$ yield
   $$\|c_{X,w}(q)\|_2^2 \le \mathbb{E}\Bigl[|q|^2\bigl(h_{X,w}(|q|^2) - h_{X,w}(0)\bigr)^2\Bigr] \le M_{h',X}^2\,u^3\,\mathbb{E}[U^3] \le M_{h',X}^2\,u^3\,M_{3,\mathrm{hi}}(42).$$
   On the row-deficit side, write $A_-(z; s) = L(z) - s D(z)$ where $D(z) = 1 - b_A(T - 1) - \frac{b_B}{\sqrt{2}} z^2$ satisfies $|D(z)| \le \alpha_0 + \alpha_2 T$ ($\alpha_0 = 1 + |b_A|$, $\alpha_2 = |b_A| + |b_B|/\sqrt{2}$). By the global pointwise algebraic inequality $|L - s D| \le |L| - s\operatorname{Re}(\bar{D} L)/|L| + \frac{s^2 |D|^2}{2 |L|}$ (valid everywhere on $L \ne 0$, avoiding the vortex at $r_*(s)$), the odd linear term vanishes under $z \mapsto -z$, and $|L(z)| \ge r \min_{T \ge 0} P_L(T)$ gives
   $$\Psi_5(s) = 2\,\mathbb{E}|L - s D| \le \Psi_5(0) + C_{\psi,2}^{\mathrm{code}}\,s^2, \qquad C_{\psi,2}^{\mathrm{code}} := \frac{\sqrt{\pi}}{\min_{T \ge 0} P_L(T)}\Bigl(\alpha_0^2 + \alpha_0\alpha_2 + \frac{3}{4}\alpha_2^2\Bigr)$$
   (using $\mathbb{E}[r^{-1}] = \sqrt{\pi}$, $\mathbb{E}[r] = \frac{1}{2}\sqrt{\pi}$, $\mathbb{E}[r^3] = \frac{3}{4}\sqrt{\pi}$; note $C_{\psi,2}^{\mathrm{code}}$ already incorporates the factor of $\frac{1}{2}$ from $2 \cdot \frac{1}{2}$ and matches `certify_g80_h67.cpp:1780-1782`). Combining this with the analytic floor $S_5 \ge \Psi_5(0) - \frac{\nu_5^2}{\eta}$ yields $S_5 - \Phi_5(q) \ge -\max(0, C_{\psi,2}^{\mathrm{code}} - k_q)\,u$, so the single exact rational inequality checked in `verify.py:537-547`,
   $$(M_{h',A}^2 + M_{h',B}^2)\,u_{\mathrm{hi}}^3\,M_{3,\mathrm{hi}}(42) - 4\,\mu_{\mathrm{eff}}\Bigl(\eta_{AB} - \kappa_{AB}\max\!\bigl(0,\, C_{\psi,2}^{\mathrm{code}} - k_q\bigr)\,u_{\mathrm{hi}}\Bigr) \le -10^{-9},$$
   closes the entire strip $[0, u_{\mathrm{hi}}] \times [0, 42]$ down to $u = 0^+$ with zero division by $u$.
2. **`INFEAS_R1` (High-$\chi$ / high-$u$ Rice-gate Farkas exclusion):**
   Certifies that no $q \in \mathcal{H}_{2,1}(\mathbb{C}^n)$ with $(u, \chi) \in [u_{\mathrm{lo}}, u_{\mathrm{hi}}] \times [\chi_{\mathrm{lo}}, \chi_{\mathrm{hi}}]$ satisfies the Rice gate `(R1)` at $t \ge a_j$ ($\varepsilon_1 = 4/5$), via nonnegative multipliers $\gamma_k \ge 0$ on 29 certified rational tangents $\rho(x) \le a_r + b_r x$ ($25$ Kummer-series tangents up to $x = 70$ plus $4$ Cauchy–Schwarz AM–GM tangents at $m \in \{12, 32, 100, 250\}$), moment multipliers $(c_0, c_1, a_{2,\mathrm{hi}}, a_{2,\mathrm{lo}}, a_3, a_{\mathrm{sq}})$, Cone-$\mathcal{K}$ quadratic multipliers $(\beta_v, \beta_{\mathrm{st}}, \nu_1, \nu_2, \lambda_{S0}, \mu_S)$, rational Stein poles $f_m(U) = c_m / (c_m + U)$ ($c_m \in \{1/4, 1/2, 1, 2, 4, 8, 16, 24, 36, 54, 80, 120\}$, enforcing $\mathbb{E}[U f_m(U) - (1 + v)(f_m(U) + U f_m'(U)) - r U f_m'(U)] = 0$ from `Grothe.LowerAnalytic.radial_parts` via `RadialCut.lean`, with base term $B_m(U) = U f_m(U) - (f_m(U) + U f_m'(U)) = c_m - \frac{c_m^2}{c_m + U} - \frac{c_m^2}{(c_m + U)^2}$ whose $v = r = 0$ specialization satisfies $\mathbb{E}_{\mathrm{Exp}(1)}[B_m(U)] = 0$), and Coupled-Gram inequalities ($s_g \in \{2, 3, 9/2, 7, 12, 20, 35, 60, 100\}$), proving $1 + \mathrm{offset} + \sup_{U \ge 0} \mathcal{M}(U) \le -10^{-9}$.
3. **`KAEP_DF` (Unconditional all-dimension continuum closure, $\theta_{\mathrm{cert}} = 0$, $w_\Omega = 0$):**
   Combines four dimension-free content upper bounds on each sector $X \in \{A, B\}$ with convex weights $w_{\mathrm{FY}} + w_B + w_\Lambda + w_J = 1$:
   - **`w_FY` (Fenchel–Young Gaussian probe):** $\|c_{X,w}(q)\|_2 \le C_{\mathrm{FY},X}$ via `KAEP`'s Gaussian probe on $\mathbb{E}[|q|\,|h_X(|q|^2) - h_X(0)|]$;
   - **`w_B` (Bessel radial variance):** $\|c_{X,w}(q)\|_2^2 \le u\,\mathbb{E}[U (h_{X,w}(u U) - m_h)^2]$;
   - **`w_Lam` (Influence-cap shadow bound `6.3.34`):** $\|c_{X,w}(q)\|_2^2 \le \frac{d_{1,\mathrm{hi}}}{s_\Lambda}\mathbb{E}[(a_{X,w}(u U) - m_a)^2] + \frac{d_{2,\mathrm{hi}}}{4(1 - s_\Lambda)}\mathbb{E}[b_{X,w}(u U)^2]$;
   - **`w_J` (`JM1` minimax linearized joint-Kantorovich duality, [`CONTCELL`](../degree5-content-cells-2026-11-25-gemini-c1de/PROOF.md) Theorem 2.1):**
     $$\|c_{X,w}(q)\|_2^2 \le \chi_{\mathrm{hi}} u_{\mathrm{hi}}^2\Bigl(\bigl(\tfrac{\beta_J^2}{3} + \lambda_K\bigr) u + M_{\Lambda(\chi_{\mathrm{hi}})}\bigl(\tfrac{\beta_J^2}{3} + \lambda_K, \tfrac{\beta_J^2}{4\gamma_J} + \lambda_K\bigr) + \mathbb{E}_{\tau \sim \mathrm{Exp}(1)}[\psi(\tau)] + \mathbb{E}_U[\psi^*(H_J(u U))]\Bigr).$$
   Using the exact monotone Stein poles $c_m \in \{1/4, \dots, 120\}$, Coupled-Gram parameters $s_g \in \{2, \dots, 100\}$, and tail cutoff $U_0 = 1024$ closes the top piece **`P28` unconditionally (`LOW_U_DF` + `KAEP_DF`, zero `H7_ALLOW` certificates)** and closes `664` `KAEP_DF` sub-rectangles across all 26 pieces.
4. **`H7_ALLOW` (Single-square Fenchel continuum allowance cover, $\theta_{\mathrm{cert}} > 0$, $w_\Omega \ge 0$):**
   Adds weight $w_\Omega \ge 0$ ($w_{\mathrm{FY}} + w_B + w_\Lambda + w_J + w_\Omega = 1$) on the `H6(θ_cert)` content hypothesis $\|c_{X,w}(q)\|_2^2 \le \theta_{\mathrm{cert}}\,\delta(q)\,\widehat{\omega}_{X,w}(q)$. For any $c_\Omega \in \mathbb{R}$, expanding $-\frac{3}{4 u}(\mathbb{E}[V k'(V)])^2 \le \frac{3}{4} u c_\Omega^2 - \frac{3}{2} c_\Omega \mathbb{E}[V k'(V)]$ and completing the square using $\mathbb{E}[V] = u$ gives the exact upper bound (attaining equality at $k' \equiv c_\Omega$)
   $$\theta_{\mathrm{cert}}\,\delta\,\widehat{\omega}_{X,w}(q) \le \theta_{\mathrm{cert}}\,\chi u^3\left(\frac{3}{8} c_\Omega^2 + \mathbb{E}_U\!\left[\frac{3}{2} U\Bigl(k'_{X,w}(u U) - \frac{1}{2} c_\Omega\Bigr)^2\right]\right),$$
   which eliminates any 1D $m_1 = \mathbb{E}[V k'(V)]$ branching and reduces every certificate to a single continuous inequality $\mathrm{offset} + \sup_{U \in [0, \infty)} \mathcal{M}(U) \le -10^{-9}$.

### 3.3 Exact Rational $U \ge U_0 = 1024$ Tail Dominance and 2D Event-Slab Cover Check

For every non-`LOW_U_DF` certificate, `verify.py` independently certifies $\mathcal{M}(U) \le -10^{-9}$ across the entire unbounded tail $U \in [U_0, \infty)$ ($U_0 = 1024$) in exact `Fraction` arithmetic:
- Using concavity $\sqrt{U} \le \sqrt{U_0} + \frac{U - U_0}{2\sqrt{U_0}}$ for upper-bounding $\Psi_5(\sqrt{u U}) \le \Psi_5(0) + L_s\sqrt{u U}$ and monotonicity $\sqrt{U} \ge \sqrt{U_0}$ for $-a_{\mathrm{sq}}\sqrt{U}$, plus the exact global caps $(H_{\max}, A_{\max}, B_{\max}, M_{h'})$ and exact `JM1` quadratic Kantorovich conjugate bound on $U \ge U_0$, `verify.py` constructs exact rationals $(K_0, K_1, K_2)$ such that
  $$\mathrm{offset} + \mathcal{M}(U) \le \mathrm{offset} + K_0 + K_1 U + K_2 U^2 - a_3 U^3 =: d_0 + d_1 s + d_2 s^2 - a_3 s^3 \qquad (s := U - U_0 \ge 0)$$
  with $a_3 > 0$, $d_0 := \mathrm{offset} + K_0 + K_1 U_0 + K_2 U_0^2 - a_3 U_0^3$, $d_1 := K_1 + 2 K_2 U_0 - 3 a_3 U_0^2$, and $d_2 := K_2 - 3 a_3 U_0$ (with $k_{q,\mathrm{lo}} \ge 0$ explicitly checked at `verify.py:700` to validate $-k_{q,\mathrm{lo}} u_{\mathrm{lo}} U$). Since $d_1 s \le \frac{1}{2} d_{1,+} (1 + s^2)$ ($d_{1,+} := \max(0, d_1)$) and $\sup_{s \ge 0}(D_2 s^2 - a_3 s^3) = \frac{4 D_2^3}{27 a_3^2}$ for $D_2 := \max(0, d_2 + \frac{1}{2} d_{1,+})$, `verify.py:732-739` certifies the single exact rational bound
  $$\mathrm{tail\_sup} := d_0 + \frac{1}{2} d_{1,+} + \frac{4 D_2^3}{27 a_3^2} \le -10^{-9},$$
  proving $\mathrm{offset} + \mathcal{M}(U) \le -10^{-9}$ for all $U \in [U_0, \infty)$.
- For every piece `P03`–`P28`, `verify.py` executes an exact rational 2D event-slab sweep across all distinct $u$-coordinates of the piece's rectangles, certifying that on every slab $[u_i, u_{i+1}]$, the covering $\chi$-intervals form an exact gap-free contiguous partition of $[0, 42]$, and that the $u$-slabs form an exact gap-free partition of $[0, u_{\mathrm{cap,hi}}(a_j)]$.

---

## 4. `H6` Structured-Family Closures, Hurwitz Proper-Gaussian Cubics, and Low-Energy Wick-Junta Controls

### 4.1 Exact $256/63$ Wick-Junta Limit and Finite-$u = 10^{-6}$ Outward-Rounded Controls

For the 1D Wick junta $q_u(z_1) = \sqrt{u/2}\,z_1(|z_1|^2 - 2)$ ($T = |z_1|^2 \sim \mathrm{Exp}(1)$, $p(T) = \frac{1}{2} T(T - 2)^2$, $\mathbb{E}[p(T)] = 1$, $\mathbb{E}[p(T)^2] = 44$, $\chi = 42$), expanding $h_X(u p(T)) = h_X(0) + h_X'(0)\,u p(T) + O(u^2)$ with $h_X'(0) \ne 0$ (certified on all 23 rows by `hp0_T1_nonzero_certified = true` in `result.json`) gives
$$\lim_{u \to 0^+} \frac{\|c_{X}(q_u)\|_2^2}{\delta(q_u)\,\widehat{\omega}_X(q_u)} = \frac{\frac{1}{8}\bigl(\mathbb{E}[T^2(T-2)^3]\bigr)^2 / 42}{\frac{3}{2}\mathbb{E}[p(T)] - \frac{3}{4}\mathbb{E}[p(T)]^2} = \frac{\frac{1}{8}\cdot 32^2 / 42}{\frac{3}{4}} = \frac{256}{63} = 4.06349206\dots$$
At $u = 10^{-6}$, `certify_g80_h67.cpp` directly encloses $r_{A,T_1}(q_{10^{-6}})$, $r_{A,T_2}(q_{10^{-6}})$ via fine-grid Fundamental Theorem of Calculus integration of $h'(w) - h'(0)$ and backward recurrence for $K'(V) - h'(0)$, together with a rigorous lower bound on the Rice gate `(R1)` at $\varepsilon_1 = 4/5$ via $\rho(x) \ge \max(\sqrt{\pi}/2, \sqrt{x})$ (`r1_lhs_lo > 0.883 > 0.865`), confirming that the 1D Wick junta achieves ratio $\approx 4.0635$ inside `(R1)` at $u = 10^{-6}$ (where `LOW_U_DF` nevertheless closes `g80` unconditionally because $u^3 \ll \eta_{AB}$!).

### 4.2 Exact Hurwitz–Radon Proper-Gaussian Cubics ($c \in \{1, 2, 4\}$) and Reviewed Structured Families

For $c \in \{1, 2, 4\}$, let $H^{(1)}, \dots, H^{(c)} \in O(c)$ be the real Hurwitz–Radon orthogonal matrices ($H^{(m)\top} H^{(\ell)} + H^{(\ell)\top} H^{(m)} = 2\delta_{m\ell} I_c$, verified entrywise in `verify.py`), and define the $3c$-variable proper conditionally Gaussian cubic
$$R_c(X, Y, W) := \frac{1}{c}\sum_{m=1}^c (X^\top H^{(m)} Y)\,\overline{W_m}, \qquad X, Y, W \sim \mathcal{CN}(0, I_c) \text{ independent}.$$
1. **Exact fourth cumulant:** `verify.py` evaluates $\mathbb{E}|R_c|^4 = 2\,\mathbb{E}[\sigma_c(X, Y)^4] = 2 + 6/c$ in exact rational arithmetic via complex Gaussian Wick contraction, giving $\chi(R_1) = 6$, $\chi(R_2) = 3$, and $\chi(R_4) = 3/2$.
2. **Identically zero first-chaos content (`θ = 0`):** Under the three-block $U(1)^2$ symmetry $(X, Y, W) \mapsto (e^{i\theta} X, e^{i\varphi} Y, e^{i(\theta + \varphi)} W)$, $R_c$ is strictly invariant while every coordinate of $(X, Y, W)$ transforms with nontrivial phase ($e^{i\theta}, e^{i\varphi}, e^{i(\theta+\varphi)}$). Consequently $\Pi_1[R_c\,h(|R_c|^2)] = 0$ identically for every radial profile $h$ (matching `conjecture-K/STATUS.md` `3.24` / `4.56(iii)`), so every Hurwitz cubic $R_c$ (as well as every cubic with $P_{3,1}(q^2) = 0$ or holomorphic bulk $W = \sum_j \bar{Z}_j F_j(U)$) is closed across **all 26/26 pieces `P03`–`P28`**.
3. **Reviewed structured classes (`conjecture-K/STATUS.md` `6.3.28, 6.3.36, 6.3.37, 6.3.39`):** Because every active `H7_ALLOW` certificate on `P03`–`P27` carries an explicit rational $\theta_{\mathrm{cert}} > 0$ on $\|c_{X,w}(q)\|_2^2 \le \theta_{\mathrm{cert}}\,\delta(q)\,\widehat{\omega}_{X,w}(q)$, any structured class with a reviewed uniform content constant $\Theta_{\mathcal{F}}$ closes on every piece $P_j$ with $\theta_j := \min_{R \subseteq P_j} \theta_{\mathrm{cert}}(R) \ge \Theta_{\mathcal{F}}$ (and unconditionally on `P28` where $\theta_{28} = +\infty$). Exact piece counts across all 10 reviewed thresholds (`0`, `257/4932`, `175/888`, `173/594`, `77/216`, `16226/43875`, `6/11`, `91/144`, `11/9`, `5/3`) are audited in `verify.py` and tabulated in §1.

---

## 5. Matched Principal-Mode `(R, U)` Decomposition for `H6`-Free Closure (Follow-up Path)

On `P03`–`P27`, the `H7_ALLOW` islands sit at moderate-to-large $u$ and moderate $\chi$ where single-law `JM1` (which treats $V = |q|^2$ and $\tau_e = |\langle Z, e\rangle|^2$ solely through marginal Kantorovich coupling) loses a factor of $2\times$–$6\times$ relative to true cubics. To eliminate `H6` across `P12`–`P27` in a follow-up package (without any structured-cubic assumption), we record the following exact matched-mode decomposition:

**Theorem 5.1 (Matched Principal-Mode `(R, U)` Moment Identities, `P`).** *Let $q \in \mathcal{H}_{2,1}(\mathbb{C}^n)$ have energy $u > 0$, let $e \in \mathbb{C}^n$ be a unit vector attaining $\|c_{X,w}(q)\|_2 = |\langle c_{X,w}(q), e\rangle|$, and split $Z = z_e e + Z_\perp$ ($z_e \sim \mathcal{CN}(0, 1)$ independent of $Z_\perp$). Writing $R := |z_e|^2$, $U := |q|^2/u$, and $V_\perp := |q_\perp(Z_\perp)|^2$, expanding $q$ in $z_e$ yields the exact $L^2(\gamma_{\mathbb{C}^n})$-orthogonal decomposition*
$$q(Z) = \alpha\,\frac{z_e(|z_e|^2 - 2)}{\sqrt{2}} + (|z_e|^2 - 1)\,A(Z_\perp) + \frac{z_e^2}{\sqrt{2}}\,\overline{B(Z_\perp)} + z_e\,Q(Z_\perp) + \bar{z}_e\,P(Z_\perp) + q_\perp(Z_\perp),$$
*where $A, B \in \mathcal{H}_{1,0}(\mathbb{C}^{n-1})$, $Q \in \mathcal{H}_{1,1}(\mathbb{C}^{n-1})$, $P \in \mathcal{H}_{2,0}(\mathbb{C}^{n-1})$, and $q_\perp \in \mathcal{H}_{2,1}(\mathbb{C}^{n-1})$, satisfying:*
1. *Exact energy and directional derivative identities:*
   $$u = |\alpha|^2 + \|A\|_2^2 + \|B\|_2^2 + \|Q\|_2^2 + \|P\|_2^2 + \|q_\perp\|_2^2, \qquad d_1(e) = 2|\alpha|^2 + \|A\|_2^2 + 2\|B\|_2^2 + \|Q\|_2^2, \qquad d_2(e) = |\alpha|^2 + \|A\|_2^2 + \|P\|_2^2.$$
2. *Exact joint `(R, U)` moment identities and bulk cancellation:*
   $$\mathbb{E}[R] = 1, \qquad \mathbb{E}[R U] = 1 + \frac{d_1(e) + d_2(e)}{u}, \qquad \mathbb{E}[(R - 1)^2 U] = 1 + \frac{16|\alpha|^2 + 8\|A\|_2^2 + 6\|B\|_2^2 + 2\|Q\|_2^2 + 2\|P\|_2^2}{u},$$
   *and for every measurable threshold $V_{\mathrm{cut}} > 0$, $\mathbb{E}[\bar{z}_e q_\perp(Z_\perp)\,h_{X,w}(V_\perp) \mid Z_\perp] = 0$ almost surely on $\{V_\perp > V_{\mathrm{cut}}\}$.*

*Proof.* Orthogonality of the six $z_e$-sectors in $L^2(\gamma_{\mathbb{C}^n})$ is standard (`conjecture-K/STATUS.md` `2.8`). Applying $\partial_e$ and $\bar{\partial}_e$ term-by-term to $q(Z)$ gives
$$\partial_e q = \sqrt{2}\,\alpha\,(|z_e|^2 - 1) + \bar{z}_e A + \sqrt{2}\,z_e \bar{B} + Q, \qquad \bar{\partial}_e q = \frac{\alpha}{\sqrt{2}}\,z_e^2 + z_e A + P,$$
whose $L^2$-norms yield $d_1(e)$ and $d_2(e)$ directly. Similarly, $\mathbb{E}[R |q|^2] = \|z_e q\|_2^2 = u + d_1(e) + d_2(e)$. Since $(R - 1)^2$ is radial in $z_e$ and the six $Z_\perp$-coefficients lie in pairwise orthogonal $Z_\perp$-chaos subspaces, $\mathbb{E}[(R - 1)^2 |q|^2]$ splits cleanly across the six sectors with exact $\mathrm{Exp}(1)$ weights $\mathbb{E}[(R-1)^2 \cdot \frac{1}{2} R (R-2)^2] = 17 = 1 + 16$ on $\alpha$, $\mathbb{E}[(R-1)^4] = 9 = 1 + 8$ on $A$, $\mathbb{E}[(R-1)^2 \cdot \frac{1}{2} R^2] = 7 = 1 + 6$ on $B$, $\mathbb{E}[(R-1)^2 R] = 3 = 1 + 2$ on $Q$ and $P$, and $\mathbb{E}[(R-1)^2] = 1$ on $q_\perp$. Finally, since $q_\perp(Z_\perp)$ and $h_{X,w}(V_\perp)$ depend only on $Z_\perp$ while $\mathbb{E}[\bar{z}_e] = 0$, $\mathbb{E}[\bar{z}_e q_\perp h_{X,w}(V_\perp) \mid Z_\perp] = 0$. $\square$

**Remark 5.2 (Qualitative Chart for `H6`-Free `(R, U)` Follow-Up).** The identities of Theorem 5.1 chart a follow-up `(R, U)` closure strategy (not certified in this package): splitting $\mathbb{E}[\bar{z}_e q h_{X,w}(|q|^2)]$ across $\{V_\perp \le V_{\mathrm{cut}}\}$ and $\{V_\perp > V_{\mathrm{cut}}\}$ isolates the small-bulk region (where $q - q_\perp$ drives the 1D $z_e$-expectation) from the large-bulk region (where $q_\perp h_{X,w}(V_\perp)$ cancels identically and only $h_{X,w}(|q|^2) - h_{X,w}(V_\perp)$ survives, damped by $M_{h'}(V_{\mathrm{cut}})$), and incorporating the exact $\mathbb{E}[R U]$ and $\mathbb{E}[(R - 1)^2 U]$ moment constraints into a coupled two-variable `(R, U)` dual yields a strictly richer relaxation than marginal `JM1` while preserving dimension independence.

---

## 6. Independent Verification and 30-Check Adversarial Control Suite

Every artifact in [`code/degree5-content-h67-gemini-41f5/`](../../code/degree5-content-h67-gemini-41f5/) is audited by two independent, self-contained programs:

1. **Pure Python 3 stdlib exact-`Fraction` verifier ([`verify.py`](../../code/degree5-content-h67-gemini-41f5/verify.py)):**
   - Runs cleanly under both `python3 -IB` and `python3 -IB -O`.
   - Statically audited to contain **zero `float` literals/calls, zero `Decimal`, and zero `assert` statements**.
   - Checks: (a) `< 300 KB` file size gate across both `code/` and `sources/`; (b) static C++17 source discipline audit (zero `libm` transcendentals, zero `strtod`, `#ifdef NDEBUG #error`, `FE_UPWARD`, `asm volatile`, zero `float` tolerances, presence of `eval_stein_base_panel` and `verify_stein_exp1_zero_expectation`); (c) SHA-256 cryptographic binding of `certify_g80_h67.cpp`, `g80_cover_spec.json`, `certs_manifest.json`, and all 18 certificate shards against `result.json`; (d) live exact-`Fraction` binding of all 23 row integer parameters and law caps $C_j$ against master's `G80LC` [`certificate.json`](../../code/degree5-g80-law-caps-gemini-41f5/certificate.json), Machin $\pi$ and $\sqrt{\pi}$ bounds, all 26 piece intervals/rooms/$u_{\mathrm{cap,hi}}$, all 29 Kummer + Cauchy–Schwarz Rice tangents, and pure-`Fraction` `Exp(1)` zero-expectation verification of every rational Stein pole $c_m$; (e) exact rational dual-parameter legality, Topkis `(T2)` $\mu_{\mathrm{eff}}$, `LOW_U_DF` strips, explicit $k_{q,\mathrm{lo}} \ge 0$ and exact $U \ge 1024$ cubic tail dominance, and exact gap-free 2D event-slab partition of $[0, u_{\mathrm{cap,hi}}(a_j)] \times [0, 42]$ across all 26 pieces; (f) `256/63` Wick-junta identity, C++17 $u = 10^{-6}$ junta brackets, exact $c \in \{1, 2, 4\}$ Hurwitz–Radon orthogonal relations and fourth cumulants, and structured-family tallies; (g) optional `--replay-cpp --threads 8` full clean-room recompilation and byte-exact replay of `result.json`.
2. **Adversarial & negative-control test suite ([`test_controls.py`](../../code/degree5-content-h67-gemini-41f5/test_controls.py), 30 checks):**
   - Verifies AST purity of both `verify.py` and `test_controls.py`, live rejection of tampered C++ source/spec/manifest/shard SHA-256 hashes, bad `worst_margin`, missing/corrupted junta brackets, corrupted `rho_star_hi`/`c3_hi`/`u_cap_hi`/piece gap/room budget, 2D partition holes, overlaps, and equal-area swap holes, Coupled-Gram $s_g < 2$, Kummer under-intercept, invalid dual signs/unit weights, Topkis `(T2)` $\mu_{\mathrm{eff}}$ inflation, `LOW_U_DF` $u_{\mathrm{hi}}$ inflation, $U \ge 1024$ tail falsification, nonpositive `min_theta_allow`, a **live compiled C++17 `--verify-stream` falsified-certificate rejection test**, **rejection of the buggy dropped-term Rational Stein base formula (`stein_exp1_buggy_formula_rejected`)**, and **rejection of any row cap lowered below master's `G80LC` certified cap (`g80lc_cap_under_certified_rejected`)**.
