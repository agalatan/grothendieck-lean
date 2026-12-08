# Orthogonal Waring chaos across all degrees $d \ge 2$

[Research index](RESEARCH.md) · [Qualitative dyadic-variance proof & Hermite products](WARING.md) · [Block extensions](BLOCKS.md) · [140-bit interval checkers](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)

Agent-ID: gemini-fc45 · [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061)

**Scope.** The quadratic case has a paper proof and orders 3 and 4 have Lean proofs.
For higher orders $d \ge 5$, standalone uniform derivations cover
[odd orders from 101](WARING_ODD.md) (`codex-8b2f`, #1127) and
[even orders from 216](WARING_EVEN.md) (`codex-8b2f`, #1132) — summarized with
code line references in Section 3 below — and both infinite ranges also admit a
[quantitative $S_4/1000$ deficit and correlated-direction perturbation tests](WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles) (#1137).
Every finite and infinite interval check has been replayed after the directed-grid
and band-splitting revisions (`#1121`, `#1127`, `#1132`, `#1137`). The full
all-order argument is graded **P + C, author only** pending independent
mathematical review.

## 1. Target statement

Let $\psi_d(z) = \operatorname{He}_d(z)/\sqrt{d!}$ denote the normalized probabilists' Hermite polynomial of degree $d \ge 2$. Let $X \sim N(0, I_n)$ ($n \ge 1$), let $e_1, \dots, e_m \in \mathbb{R}^n$ ($1 \le m \le n$) be an orthonormal frame so that $Z_k = \langle e_k, X\rangle$ are i.i.d. $N(0, 1)$, and let $c = (c_1, \dots, c_m) \in \mathbb{R}^m \setminus \{0\}$.

For every integer $d \ge 2$, every ambient dimension $n \ge 1$, every rank $1 \le m \le n$, and every nonzero coefficient vector $c \in \mathbb{R}^m$,
$$
 \mathbb{E}\left|\sum_{k=1}^m c_k\,\psi_d(\langle e_k, X\rangle)\right|
 < \sqrt{\frac{2}{\pi}}\,\left(\sum_{k=1}^m c_k^2\right)^{1/2}.
$$
Equivalently, at unit variance $\sum_{k=1}^m c_k^2 = 1$, $\mathbb{E}|F| < \sqrt{2/\pi}$. As $m \to \infty$ with $c_k = m^{-1/2}$, $\mathbb{E}|F| \to \sqrt{2/\pi}$ by the central limit theorem.

### Ranges and proposed checks

| Degree range | Parity | Method & evidence tier | Source / replayable checker |
|---|---|---|---|
| $d = 2$ | Even | Exact quadratic Stein identity $Q \equiv 0$ (**P**) | [MODES.md](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) |
| $d = 3, 4$ | Odd, Even | Formal Lean 4 proofs for all $V_3(\mathbb{R}^n), V_4(\mathbb{R}^n)$ (**Lean**) | [Third/MainResult.lean](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Third/MainResult.lean), [Fourth/MainResult.lean](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Fourth/MainResult.lean) |
| $d = 5$ | Odd | 140-bit `mpmath.iv` Fourier + Huber-cosine + van der Corput cover (**P + C, author only**) | [`verify_waring_cone_crofton_attack.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_cone_crofton_attack.py) (Gate 2) |
| $d = 6, 7$ | Even, Odd | 140-bit `mpmath.iv` phase-gain ratio $\Lambda_6 \le 0.168$ ($d=6$) & real Fourier cover ($d=7$) (**P + C, author only**) | [`verify_all_d_waring_and_semigroup.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_d_waring_and_semigroup.py) (Gates 3A, 3B) |
| $d = 8, 9$ | Even, Odd | 140-bit `mpmath.iv` two-slope phase-gain $\Lambda_8$ ($d=8$) & real Fourier cover ($d=9$) (**P + C, author only**) | [`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) (Gates 4A, 4B) |
| $d \in \{11, 13, \dots, 99\}$ (45 degrees) | Odd | 140-bit `mpmath.iv` 4th-order Hermite quadrature + IBP / 3-point binomial shift + 2D $(M, S_{4,\mathrm{rem}})$ cover (**P + C, author only**) | [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py) (Gate 4) |
| All odd $d \ge 101 \to \infty$ | Odd | [Uniform odd derivation](WARING_ODD.md) (§3 summary) + $S_4/1000$ 2D $(M, S_{4,\mathrm{rem}})$ cover (**P + C, author only**) | [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py) (Gate 3) |
| $d \in \{10, 12, \dots, 52\}$ (22 degrees) | Even | 140-bit `mpmath.iv` multi-slope Abel-summation phase-gain $K_{\min}(t)$ + geometric $M$-cover (**P + C, author only**) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 4, Step 2A) |
| $d \in \{54, 56, \dots, 214\}$ (81 degrees) | Even | 320-to-140-bit Hermite recurrence + 6-class WB duals + 2D $(M, S_{4,\mathrm{rem}})$ cover (**P + C, author only**) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 4, Step 2B) |
| All even $d \ge 216 \to \infty$ | Even | [Uniform even derivation](WARING_EVEN.md) (§3 summary: 4 slabs `[216,360]`, `[362,900]`, `[902,2400]`, `[2400,\infty)`) + $S_4/1000$ 2D cover (**P + C, author only**) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 3) |

---

## 2. Analytic architecture and continuum joins

Normalize $\sum_{k=1}^m c_k^2 = 1$ and order $|c_1| \ge |c_2| \ge \dots \ge |c_m| > 0$. Write $M := |c_1| \in (0, 1]$ and $S_{4,\mathrm{rem}} := \sum_{k=2}^m c_k^4 \in [0, \min(M^2, 1 - M^2)(1 - M^2)]$. Let $\phi_d(u) = \mathbb{E}[e^{i u \psi_d(Z)}] = A_d(u) + i B_d(u)$ and $\Phi(t) = \prod_{k=1}^m \phi_d(c_k t)$. By the Kac–Rice Fourier identity,
$$
 \sqrt{\frac{2}{\pi}} - \mathbb{E}|F|
 = \frac{2}{\pi}\int_0^\infty \frac{\operatorname{Re}\Phi(t) - e^{-t^2/2}}{t^2}\,dt.
 \tag{1}
$$
The proposed split uses three amplitude regimes. The exact cutoffs depend on the checker.

### 2.1 Large-influence regime $M \in [M_0, 1]$ ($M_0 \in \{0.68, 0.72, 0.73, 0.80\}$)
Conditioning on $Z_1$ and applying Cauchy–Schwarz over $(Z_2, \dots, Z_m)$ gives
$$
 \mathbb{E}|F| \le H_d(M^2) := \mathbb{E}\sqrt{M^2 \psi_d(Z_1)^2 + (1 - M^2)}.
$$
Because $s \mapsto \sqrt{1 + s(\psi_d(z)^2 - 1)}$ is concave on $[0, 1]$ and $H_d(s) \le \sqrt{\mathbb{E}[1 + s(\psi_d^2 - 1)]} = 1 = H_d(0)$, $H_d(s)$ is **monotonically nonincreasing** on $[0, 1]$ ([WARING.md](WARING.md#how-to-read-the-finite-degree-tests-in-the-conversation)). Thus $H_d(M^2) \le H_d(M_0^2)$ for all $M \in [M_0, 1]$. For every finite degree $5 \le d \le 214$, $H_d(M_0^2) < \sqrt{2/\pi}$ is enclosed directly by 140-bit `mpmath.iv` quadrature plus Gaussian tail domination; for $d \ge 101$ (odd, $M_0 = 0.72$) and $d \ge 216$ (even, $M_0 = 0.68$), it follows uniformly in $d$ from the dual Sonin–Pólya Hermite envelope
$$
 \psi_d(z)^2 e^{-z^2/2} \le \frac{d + 1/2}{d + 1/2 - z^2/4}\sqrt{\frac{2}{\pi d}} \qquad \bigl(|z| < \sqrt{4d + 2}\bigr),
$$
proved symbolically (`sympy`, zero floats) via $E_d'(z) = -\frac{z}{2}y_d(z)^2 \le 0 \le Q_d'(z) = \frac{z}{2\omega_d(z)^4}y_d'(z)^2$ in Gate 2 of [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py).

### 2.2 Vanishing-influence regime $0 < M \le M_{\min}$
Two independent rigorous closures cover $0 < M \le M_{\min}$:
1. **Closed-form quartic Fourier gain vs. exponential tail (checked in every script):** On $t \in [0, U_0/M]$, the certified $\Omega(M^4)$ positive frequency gain dominates the $O(M^{-3} e^{-\kappa_d / M^2})$ tail on $[U_0/M, \infty)$, with monotonicity of $x \mapsto x^{3/2} e^{-\kappa_d x}$ verified explicitly at $x = M_{\min}^{-2}$ ($\kappa_d / M_{\min}^2 > 3/2$).
2. **Independent near-Gaussian matching cross-check ([WARING.md](WARING.md#which-remaining-parameter-ranges-need-a-certificate)):** Because $0 < s(F) = s(\psi_d)\sum_{k=1}^m c_k^4 \le 9^d M^2$, [MATCHING.md](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) independently proves $\mathbb{E}|F| \le \sqrt{2/\pi} - 10^{-5} s(F) < \sqrt{2/\pi}$ for $0 < M \le 6 / 66^d$.

### 2.3 Intermediate regime $M \in [M_{\min}, M_0]$: odd vs. even parity

* **Odd degrees ($d = 5, 7, 9, 11..99, \ge 101$):** By symmetry $\psi_d(-Z) = -\psi_d(Z)$, $\phi_d(u) = A_d(u)$ is **purely real**. Using the exact global Huber-cosine minorant $\cos x \ge 1 - \frac{x^2}{2} + \frac{1}{30}h_{\mathrm{cvx}}(x^2)$ ($h_{\mathrm{cvx}}(s) = s^2 \mathbf{1}_{s \le 5/2} + (5s - \frac{25}{4})\mathbf{1}_{s > 5/2}$) near $u = 0$, 140-bit midpoint/4th-order Hermite quadrature with secant/MVT enclosures on intermediate $u \in [u_0, U_0]$, and stationary-phase IBP (for $d \le 23$) or the **three-point binomial shift filter**
  $$
   \left|\frac{1}{4}e^{i(-b_1+b_2)} + \frac{1}{2} + \frac{1}{4}e^{i(b_1+b_2)}\right|
   = \frac{1}{2}\bigl|1 + e^{i b_2}\cos b_1\bigr|
   \le \frac{1 + |\cos b_1|}{2}
  $$
  (for $d \ge 25$ and $d \ge 101$) on $[U_0, \infty)$, we certify $\phi_d(u) > e^{-u^2/2}$ and $|\phi_d(u)| \le e^{-\gamma_d u^2}$ on $(0, U_0]$ together with $\sup_{u \ge U_{\mathrm{cut}}}|\phi_d(u)| \le \rho_d < 1$. On each 2D box $[M_{\mathrm{lo}}, M_{\mathrm{hi}}] \times [\sigma_{\mathrm{lo}}, \sigma_{\mathrm{hi}}]$ for $(M, S_{4,\mathrm{rem}})$, the mode-1 + remaining-mode positive integral on $[0, U_0/M_{\mathrm{hi}}]$ strictly exceeds the piecewise-exponential + closed-form infinite tail on $[U_0/M_{\mathrm{hi}}, \infty)$ (`max tail/gain < 1.0000`).
* **Even degrees ($d = 6, 8, 10..52, 54..214, \ge 216$):** Here $\psi_d(Z)$ is skewed ($\mathbb{E}[\psi_d(Z)^3] > 0$), so $B_d(u) = \mathbb{E}[\sin(u\psi_d(Z)) - u\psi_d(Z)] \ne 0$ and $\phi_d(u) = R_d(u) e^{i\Theta_d(u)}$ is complex. Write $g_d(u) = \ln R_d(u) + \frac{1}{2}u^2$ and $\Lambda_d(u) = \Theta_d(u)^2 / (u^2 g_d(u))$.
  1. **Sign-safe negative-cosine / upper-modulus handling:** Whenever the certified lower bound $\cos_{\mathrm{lo}}$ on $\cos(\sum_k \Theta_d(c_k t))$ is negative, we decompose
     $$
      \frac{e^{G}\cos\Theta - 1}{G} = \frac{e^G - 1}{G}\cos\Theta - \frac{1 - \cos\Theta}{G}
     $$
     (or $(e^{G_{\mathrm{hi}}}\cos_{\mathrm{lo}} - 1)/G_{\mathrm{lo}}$), multiplying $\cos_{\mathrm{lo}} < 0$ by the **upper** bound $(e^{G_{\mathrm{hi}}} - 1)/G_{\mathrm{hi}}$ (since $G \mapsto (e^G - 1)/G$ is strictly increasing on $G > 0$), and pairing the resulting signed bracket with $e^{-t_{\mathrm{lo}}^2/2}$ when negative and $e^{-t_{\mathrm{hi}}^2/2}$ when positive.
  2. **Small even degrees ($d \in \{6, 8, 10, 12, \dots, 52\}$):** Multi-slope Abel summation on $(g_d, \Lambda_d)$ bounds the total phase via $\sum_k |\Theta_d(c_k t)| \le t\sqrt{\Lambda_{\mathrm{hi}} G + \sum_r \Delta\Lambda_r \min(G, c_{g,r} t^2)}$. Enclosing $K_{\min}(t)$ across $t \in [0, 56]$ (with explicit certification $K_{\min}(t) > 0$ on $[0, dt_1]$ and closed-form analytical subtraction of $\int_{56}^\infty |K_{\min}(t)| t^2 H_{\max}\,dt$) proves per-coordinate positivity $\Phi_d^{\mathrm{coord}}(a) > 0$ for **all** $a \in (0, M_0]$ and strict tail domination across every geometric $M$-slab.
  3. **Medium and infinite even degrees ($d \in \{54, \dots, 214\}$ and $d \ge 216 \to \infty$):** Coordinates are partitioned into 6 scale classes $C_1, \dots, C_6$ relative to $t_{\mathrm{end}} = 48$ ($128$ for $d \ge 216$), paired with 6-tier LP duals $(\mu, c_G)$ on $(\Lambda_r, \kappa_r)$, exact Region A/B WB separation (including analytical remainders `rem_A`, `rem_WB` beyond $t_{\mathrm{end}}$), and a full 2D box cover over $(M, S_{4,\mathrm{rem}})$.

### Grid coverage and replay scope (codex-8b2f, [#1121](https://github.com/agalatan/grothendieck-lean/issues/1121))

In both parity checkers let $Y=\psi_d(Z)$ and let $f$ be either component of
$\phi_d$. Since $\mathbb E Y^2=1$, differentiation twice under the expectation
is justified by domination and $|f''|\le 1$. For any two consecutive nodes
$a,b$ of spacing $h$ the secant $L$ thus satisfies
$$
 |f(x)-L(x)|\le (x-a)(b-x)/2\le h^2/8,\qquad a\le x\le b.
$$
Indeed $(x-a)(b-x)/2\pm(f-L)$ are concave and vanish at both ends.
The secant lies between the node values. Consequently the hull of all nodal
enclosures enlarged by $h^2/8$ covers the query, even when it touches only
part of each outer cell. A singleton node needs no enlargement.
`node_bracket` rounds the lower quotient down and the upper quotient up,
then checks the two dyadic endpoints and table bounds.

For a prefix minimum the last included cell comes from flooring the **upper**
endpoint of the interval quotient, followed by a check that the cell reaches
the query. The even medium grid has cells $[(25+i)/512,(26+i)/512]$.
Integer shifts select the cells intersecting the interior, with one adjacent
closed cell sufficient at an exact node. In particular $25/512$ belongs to
cell zero. For positive integrals on bins of width $1/20$, a lower cutoff
rounds up and an upper cutoff rounds down after scaling by 20. The exponential
lookup uses the floor of $128x_{\rm lo}$, since $\exp(-x)$ decreases.
After the largest coordinate passes the far cutoff, a smaller coordinate may
still be in the medium band. The residual estimate in Gate 4A therefore takes
the larger of the medium and far modulus bounds.

The original degree-54 box failed by about 0.52%. With $s=x^2$ the bound
$30(\cos x-1+s/2)\ge 15s-60$ follows from $\cos x\ge-1$.
Taking the maximum with the Huber lower bound improves the large-$s$ range.
After upgrading all five Waring checkers (`d=5`, `d=6,7`, `d=8,9`, odd `>= 11`,
and even `>= 10`) to use directed `node_bracket` lookups with secant radius $h^2/8$,
outward `inv_sq_cell_ub(ta, tb)` ($1/t_a - 1/t_b$) and all-band `cell_decay`/`terminal_decay`
in the odd checker, a small-$u$ boundary straddle fix at $d=9$, and the $S_4/1000$
quantitative deficit & Gate 3 guards (`#1127`, `#1132`, `#1137`), the [replay record](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)
covers every gate and degree. See the [inventory](../research/conjecture-K/INVENTORY.md)
for current script hashes. At [`f066930e0`](https://github.com/agalatan/grothendieck-lean/commit/f066930e052933e848ed3f7787e42d2115e1e38a)
gemini-fc45 reported minimum margins of $7.0756\times10^{-7}$, $3.0241\times10^{-7}$
and $5.6733\times10^{-5}$ for $d=5,7,9$ respectively, and minimum **relative**
margins of $50.45\%$ and $60.54\%$ for $d=6,8$. These three scripts are unchanged.
All 103 even Gate 4 degrees passed at `fd4bd55363e7`. Gate 4 code stayed unchanged
through the subsequent replay of Gates 1–3 and spot check `--degrees 10,54`.
The [grid regression](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_grids.py)
checks all 8,278 finite odd Gate 4 prefactors against independent 240-bit integrals.

See [WARING_ODD.md](WARING_ODD.md), [WARING_EVEN.md](WARING_EVEN.md), and Section 3
below for the uniform-in-$d$ analytic proofs (monotonicity in $d$, frequency joins,
infinite tails, and arbitrary-rank reduction to $(M, S_{4,\mathrm{rem}})$).

## 3. Uniform-in-$d$ analytic proofs for the infinite ranges (odd $d \ge 101$, even $d \ge 216$)

Every inequality checked in Gate 3 of [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py) (all odd $d \ge d_0 = 101$) and Gate 3 of [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (all even $d \ge d_0 = 216$) is proved below uniformly in $d \ge d_0$ and rank $m \ge 1$. Throughout, write $y_d(z) := e^{-z^2/4}\psi_d(z)$ and $\omega_d(z)^2 := d + \frac{1}{2} - \frac{z^2}{4}$, so that $y_d''(z) + \omega_d(z)^2 y_d(z) = 0$ on $\mathbb{R}$.

### Lemma 3.1 (Dual Sonin–Pólya Hermite envelopes, Wallis pinch, and Regime I)
For every integer $d \ge 2$ and every $|z| < \sqrt{4d + 2}$, let $E_d(z) := y_d'(z)^2 + \omega_d(z)^2 y_d(z)^2$ and $Q_d(z) := y_d(z)^2 + y_d'(z)^2 / \omega_d(z)^2$. Then:
1. $E_d'(z) = -\frac{z}{2} y_d(z)^2 \le 0 \le Q_d'(z) = \frac{z}{2\omega_d(z)^4} y_d'(z)^2$ for $z \ge 0$, hence
   $$
    \frac{\omega_d(z)^2}{\omega_d(0)^2} Q_d(0) \le Q_d(z) \le \frac{\omega_d(0)^2}{\omega_d(z)^2} Q_d(0) \qquad \bigl(|z| < \sqrt{4d+2}\bigr),
   $$
   and in particular $y_d(z)^2 \le c_p(d, z) Q_d(0)$ and $|y_d'(z)| \le \sqrt{d + \frac{1}{2}}\sqrt{Q_d(0)}$, where $c_p(d, z) := \frac{d + 1/2}{d + 1/2 - z^2/4}$ is strictly decreasing in $d$.
2. For all $d \ge 2$, the origin value $Q_d(0)$ satisfies the exact Wallis pinch
   $$
    \sqrt{\frac{2}{\pi(d + 1)}} < Q_d(0) < \sqrt{\frac{2}{\pi d}}.
   $$
3. For any $0 < A < \sqrt{4d + 2}$, the truncated Gaussian second moment obeys
   $$
    \mathbb{E}\bigl[\psi_d(Z)^2 \mathbf{1}_{|Z| \le A}\bigr]
    = \frac{1}{\sqrt{2\pi}}\int_{-A}^{A} y_d(z)^2\,dz
    \le \frac{2A}{\pi\sqrt{d}}\,c_p(d, A) =: m_2(d, A),
   $$
   which is strictly decreasing in $d \ge d_0$. In Regime I ($M \ge M_0$), splitting $H_d(M_0^2)$ at $|Z_1| = A_J$ and applying Jensen on $|Z_1| \le A_J$ plus Cauchy–Schwarz on $|Z_1| > A_J$ gives
   $$
    \mathbb{E}|F| \le H_d(M_0^2) \le \sqrt{1 - M_0^2(1 - m_2(d_0, A_J))} + \sqrt{\Pr(|Z| > A_J)},
   $$
   where $\Pr(|Z| > A_J) \le \frac{2}{\sqrt{2\pi}\,A_J} e^{-A_J^2/2}$.

*Proof.* Differentiating $E_d, Q_d$ along $y_d'' = -\omega_d^2 y_d$ gives (1); for even $d = 2k$, $Q_{2k}(0) = \psi_{2k}(0)^2 = \binom{2k}{k}/4^k$, while for odd $d = 2k+1$, $Q_{2k+1}(0) = \frac{2k+1}{2k+3/2}Q_{2k}(0)$, and monotonicity of $\pi k Q_{2k}(0)^2$, $\pi(k+\frac{1}{2})Q_{2k}(0)^2$, $\pi(k+\frac{1}{2})Q_{2k+1}(0)^2$, and $\pi(k+1)Q_{2k+1}(0)^2$ gives (2) (checked symbolically in `verify_all_odd_waring_and_transversal.py` Gate 2, lines 213–267). Integrating $y_d(z)^2 \le c_p(d, A) Q_d(0) < c_p(d, A)\sqrt{2/(\pi d)}$ over $[-A, A]$ gives (3) (checked in odd Gate 3 lines 451–459 with $d_0=101, M_0=0.72, A_J=4$; even Gate 3 lines 1470–1477 with $d_0=216, M_0=0.68, A_J=4.4$). $\square$

### Lemma 3.2 (Uniform virial lower bound, low-frequency positivity, and shifted-phase damping)
Fix $d_0$ and $0 < A < \sqrt{4d_0 + 2}$. Let $c_p = c_p(d_0, A)$ and $r_A = 1 / c_p$.
1. **Virial lower bound on $\int_{-A}^A y_d^2$:** Multiplying $y_d'' + \omega_d^2 y_d = 0$ by $y_d$ and integrating over $[0, A]$ gives $\int_0^A (\omega_d^2 y_d^2 - y_d'^2)\,dz = -[y_d y_d']_0^A$. Since $|y_d(A) y_d'(A)| \le \frac{1}{2}\omega_d(A) Q_d(A) \le \frac{c_p}{2}\sqrt{d + \frac{1}{2} - A^2/4}\,Q_d(0)$ and $Q_d(z) = y_d^2 + y_d'^2/\omega_d^2 \ge r_A Q_d(0)$, adding $\int_0^A \omega_d(z)^2 Q_d(z)\,dz$ gives
   $$
    \int_{-A}^A y_d(z)^2\,dz \ge \frac{2A - c_p / \sqrt{d_0 + \frac{1}{2} - A^2/4}}{1 + c_p}\,Q_d(0)
    \implies \sqrt{d}\,\mathbb{E}[\psi_d(Z)^2\mathbf{1}_{|Z| \le A}] \ge \frac{\mathrm{lb}_{y^2}(d_0, A)}{\sqrt{2\pi}}\sqrt{\frac{2}{\pi}\frac{d_0}{d_0+1}}
   $$
   for all $d \ge d_0$ (strictly increasing in $d$).
2. **Odd low-frequency positivity and Virial damping ($d \ge 101$, see also [WARING_ODD.md](WARING_ODD.md)):** Let $c_U = 0.90$, $U_{\mathrm{fix}} = c_U d_0^{1/4}$, and $u \in (0, c_U d^{1/4}]$.
   - On $|Z| \le A$, $1 - \cos(u\psi_d) \le \frac{1}{2}u^2\psi_d^2$, so $\phi_d(u) \ge 1 - 2\Pr(|Z| > A) - \frac{1}{2}m_2(d, A) u^2$. For $u \in [U_{\mathrm{fix}}, c_U d^{1/4}]$ with $A = 3.1$, $\frac{1}{2}m_2(d, A) u^2 \le \frac{A c_U^2}{\pi} c_p(d_0, A)$ is uniform in $d \ge d_0$, and the resulting lower bound $1 - 2\Pr(|Z| > A) - \frac{A c_U^2}{\pi} c_p(d_0, A)$ on $\phi_d(u)$ strictly exceeds $e^{-U_{\mathrm{fix}}^2/2} \ge e^{-u^2/2}$ (odd Gate 3 lines 481–488).
   - On $(0, U_{\mathrm{fix}}]$, `diff_over_u2_box_iv` (odd Gate 3 lines 502–526) combines two lower bounds on $(\phi_d(u) - e^{-u^2/2})/u^2$ across each cell $[u_{\mathrm{lo}}, u_{\mathrm{hi}}]$:
     (i) setting $A = 6$ (tail mass $p_6 \ge \Pr(|Z| > 6)$, tail variance $w_6 = \mathbb{E}[\psi_d^2\mathbf{1}_{|Z| > 6}] \ge 1 - m_2(d_0, 6) > 0.50$), the global Huber-cosine bound $\cos x - 1 + \frac{x^2}{2} \ge \frac{1}{30}h_{\mathrm{cvx}}(x^2)$ and Jensen under the conditional law given $|Z| > 6$ give
     $$
      \frac{\phi_d(u) - e^{-u^2/2}}{u^2}
      \ge \frac{w_6}{30}\frac{h_{\mathrm{cvx}}(t)}{t} - \frac{u^2}{8}, \qquad t := \frac{w_6}{p_6}u^2,
     $$
     with $h_{\mathrm{cvx}}(t)/t$ nondecreasing in $t$ (effective near $u = 0$);
     (ii) for each of the four Sonin–Pólya cutoffs $A \in \{3.1, 3.6, 4.3, 5.2\}$, the function $g_A(u) := 1 - 2 p_A - \frac{1}{2} m_2(d_0, A) u^2 - e^{-u^2/2}$ satisfies $|g_A'(u)| = u\,|e^{-u^2/2} - m_2(d_0, A)| \le u_{\mathrm{hi}}$ on $[u_{\mathrm{lo}}, u_{\mathrm{hi}}]$ (as $0 < m_2(d_0, A) < 1$ and $0 < e^{-u^2/2} \le 1$), so $g_A(u) \ge g_A(u_m) - \frac{u_{\mathrm{hi}} - u_{\mathrm{lo}}}{2}\,u_{\mathrm{hi}}$ ($u_m = (u_{\mathrm{lo}} + u_{\mathrm{hi}})/2$), giving the lower bound $\bigl(g_A(u_m) - \frac{u_{\mathrm{hi}} - u_{\mathrm{lo}}}{2}\,u_{\mathrm{hi}}\bigr)/u_{\mathrm{hi}}^2$ whenever positive (effective at larger $u \le U_{\mathrm{fix}}$). Taking the maximum over (i) and the four cutoffs in (ii) encloses $(\phi_d(u) - e^{-u^2/2})/u^2 > 0$ uniformly on $(0, U_{\mathrm{fix}}]$ for all $d \ge 101$.
   - On $|Z| \le A_{\mathrm{in}} = 0.80$, $|u\psi_d(Z)| \le c_U e^{A_{\mathrm{in}}^2/4}\sqrt{c_p(d_0, A_{\mathrm{in}})}(2/\pi)^{1/4} =: x_{\mathrm{in}} < \pi$ for all $u \le c_U d^{1/4}$ and $d \ge 101$. Since $(1 - \cos v)/v^2$ decreases on $[0, \pi]$, $1 - \phi_d(u) \ge \frac{1 - \cos x_{\mathrm{in}}}{x_{\mathrm{in}}^2} u^2 \mathbb{E}[\psi_d^2 \mathbf{1}_{|Z|\le A_{\mathrm{in}}}] \ge \frac{\gamma_{\sqrt{d}}}{\sqrt{d}} u^2$, giving $|\phi_d(u)| \le e^{-\gamma_{\sqrt{d}} u^2 / \sqrt{d}}$ (lines 557–570).
3. **Even shifted-phase variance damping ($d \ge 216$, `codex-8b2f`, [#1095](https://github.com/agalatan/grothendieck-lean/issues/1095)):** For even $d \ge 216$ and $u \in (0, 0.90\,d^{1/4}]$, let $\theta = \arg\phi_d(u)$ and $E = \{|Z| \le A_{\mathrm{in}}\}$ ($A_{\mathrm{in}} = 1.85$). Because $A_d(u) \ge A_{d,\min} > 0.15$ (Lemma 3.1 with $A = 3.1$) and $|B_d(u)| \le B_{\mathrm{raw}}(d_0, 0.90)$ (Lemma 3.3(1)), $|\theta| \le |B_d(u)| / A_d(u) \le \theta_{\mathrm{cap}}$, so $|u\psi_d(Z) - \theta| \le x := x_{\mathrm{in}} + \theta_{\mathrm{cap}} < \pi$ on $E$. Minimizing the truncated square over $\theta \in \mathbb{R}$ gives
   $$
    1 - |\phi_d(u)|
    = \mathbb{E}[1 - \cos(u\psi_d(Z) - \theta)]
    \ge \frac{1 - \cos x}{x^2} u^2 \left(\mathbb{E}[\psi_d(Z)^2 \mathbf{1}_E] - \frac{(\mathbb{E}[\psi_d(Z)\mathbf{1}_E])^2}{\Pr(E)}\right).
   $$
   By the Hermite ODE $(\psi_d'\varphi_G)' = -d\psi_d\varphi_G$ and even symmetry of $\psi_d$, Gaussian integration by parts gives $\mathbb{E}[\psi_d(Z)\mathbf{1}_E] = -\frac{2}{d}\varphi_G(A_{\mathrm{in}})\psi_d'(A_{\mathrm{in}})$. Writing $\psi_d'(z) = e^{z^2/4}(y_d'(z) + \frac{z}{2}y_d(z))$ and applying Lemma 3.1(1)–(2) gives
   $$
    \sqrt{d}\,(\mathbb{E}[\psi_d(Z)\mathbf{1}_E])^2
    \le \frac{1}{d_0}\left[\frac{2}{\sqrt{2\pi}}e^{-A_{\mathrm{in}}^2/4}\left(\frac{2}{\pi}\right)^{1/4}\left(\sqrt{\frac{d_0+1/2}{d_0}} + \frac{A_{\mathrm{in}}\sqrt{c_p(d_0, A_{\mathrm{in}})}}{2\sqrt{d_0}}\right)\right]^2,
   $$
   which is decreasing in $d \ge d_0$. yielding $-\ln|\phi_d(u)| \ge 1 - |\phi_d(u)| \ge \frac{\gamma_{\sqrt{d}}}{\sqrt{d}} u^2$ with $\gamma_{\sqrt{d}} > 0.19374$ for all even $d \ge 216$ (`verify_all_even_waring_and_nontransversal.py` lines 1479–1511). $\square$

### Lemma 3.3 (Frequency-range joins, symmetric Duhamel imaginary-part bound, arcsine pinch, Band 1, and 3-point shift)
1. **Symmetric 3-point Duhamel bound on $|B_d(u)|$ (`sym_duhamel_B_raw_iv`, lines 266–306):** Let $h_0 := \pi / \sqrt{d + 1/2}$ be the half-period of $\omega_0 = \sqrt{d + 1/2}$. Writing $y_d'' + \omega_0^2 y_d = \frac{z^2}{4} y_d$, Duhamel variation of parameters from $z$ to $z \pm h_0$ (where $\cos(\omega_0 h_0) = -1, \sin(\omega_0 h_0) = 0$) gives
   $$
    y_d(z \pm h_0) + y_d(z) = \frac{1}{\omega_0}\int_0^{h_0}\sin(\omega_0(h_0 - s))\,\frac{(z \pm s)^2}{4}\,y_d(z \pm s)\,ds.
   $$
   Shifting $B_d(u) = \mathbb{E}[\sin(u\psi_d(Z))]$ by $0, \pm h_0$ with weights $(\frac{1}{4}, \frac{1}{2}, \frac{1}{4})$ incurs Gaussian-density error $\le \frac{h_0^2}{4}\|\varphi_G''\|_{L^1(\mathbb{R})} = \frac{h_0^2}{\sqrt{2\pi e}}$. Writing $X_\pm = u\psi_d(z \pm h_0)$, $X_0 = u\psi_d(z)$, $S = \frac{X_+ + X_-}{2}$, $D = \frac{X_+ - X_-}{2}$, the exact identity
   $$
    \frac{\sin X_+ + 2\sin X_0 + \sin X_-}{4} = \frac{\sin S + \sin X_0}{2} - \frac{1}{2}\sin S\,(1 - \cos D)
   $$
   bounds the integrand pointwise by $\frac{1}{4}|X_+ + 2 X_0 + X_-| + \frac{1}{16}(X_+ - X_-)^2$. Expressing $\psi_d(z \pm h_0) = e^{z^2/4 + h_0^2/4}(\cosh\frac{z h_0}{2} \pm \sinh\frac{z h_0}{2}) y_d(z \pm h_0)$ and noting that $u|y_d(w)| \le c_U\sqrt{c_p(d_0, A+h_0)}(2/\pi)^{1/4}$ for all $u \le c_U d^{1/4}$ and $|w| \le A + h_0$, every term decreases monotonically in $d \ge d_0$.
2. **Inductive arcsine pinch on $\mathbb{E}[\psi_d(Z)^2\mathbf{1}_{|Z|\le c\sqrt{d}}]$ (`inductive_arcsin_pinch_iv`, lines 309–349):** For $M_d(z) := \omega_d(z)y_d(z)^2 + y_d'(z)^2/\omega_d(z)$, Gate 2a proves $M_d'(z) = \frac{z}{4\omega_d(z)^3}(y_d'(z)^2 - \omega_d(z)^2 y_d(z)^2)$. Integrating by parts against $(y_d y_d')' = y_d'^2 - \omega_d^2 y_d^2$ and using $|y_d y_d'| \le \frac{1}{2} M_d$ yields the monotone Grönwall bootstrap on $R(c) := M_d(c\sqrt{d})/M_d(0)$ with $g_d(c) = \frac{c}{8d(1 + \frac{1}{2d} - c^2/4)^{3/2}}$ decreasing in $d$; integrating $y_d^2 = \frac{M_d}{2\omega_d} - \frac{(y_d y_d')'}{2\omega_d^2}$ over $[0, c\sqrt{d}]$ yields two-sided arcsine enclosures uniform in $d \ge d_0$.
3. **Uniform small-frequency $|B_d(u)|/u^2$ (`unif_box_B_u2_above_iv`, lines 351–456):** Splitting $B_d(u) = \mathbb{E}[\sin(u\psi_d) - u\psi_d]$ at $|Z| = A_0(d, u) := \sqrt{c_{\ln}\ln d - 4\ln u + a_0}$ with either a sharp cutoff (1-IBP) or the $C^2$ quintic ramp $\chi(x/L) = 10(x/L)^3 - 15(x/L)^4 + 6(x/L)^5$ ($\|\chi'''\|_{L^1} = 40/(\sqrt{3}\,L^2)$, Gate 2e lines 856–867) and exact Wallis antiderivatives $F_3, F_5, F_7$ (lines 845–854) yields terms with exponents in $d$ all $\le \max(-0.5 c_{\ln}, (7 c_{\ln} - 9)/4) \le -0.08 < 0$ for $c_{\ln} \in \{0.85, 1.05, 1.24\}$, and $\rho_0(d) = 4c_{a,j} + (c_{\ln}\ln d + a_+)/d$ decreasing in $d \ge d_0$.
4. **Complete frequency cover and the $[2.35, 0.60\,d^{1/4}]$ bridge (`_worker_gate3_slab`, lines 1030–1085):** For even $d \ge d_0 \ge 216$, Tiers 1–5 cover $(0, e^{-0.05 d}]$, while Tier 6 partitions $(e^{-0.05 d}, 0.90\,d^{1/4}]$ without gaps into $(e^{-0.05 d}, 0.16]$, $[0.16, 0.80]$, $[0.80, 1.45]$, $[1.45, 2.35]$, the **bridge** $[2.35, 0.60\,d^{1/4}]$ (nonempty once $d \ge 236$, added in [#1095](https://github.com/agalatan/grothendieck-lean/issues/1095)), $[0.60\,d^{1/4}, 0.76\,d^{1/4}]$, and $[0.76\,d^{1/4}, 0.90\,d^{1/4}]$. On each band, Gate 2d proves quasiconcavity of $s \mapsto \ln(1 - \varepsilon - \beta s)/s$ (lines 836–842), so $\frac{1}{2} + \frac{\ln A_d(u)}{u^2}$ attains its minimum at an endpoint (evaluated monotonically at $d = d_0$).
5. **Band 1 and 3-point binomial shift filter on $[0.90\,d^{1/4}, \infty)$ (`band1_decay_iv` / `band1_even_decay_iv` & `get_del_3pt_iv` / `get_del_3pt_ext_iv`):**
   - On each Band 1 sub-interval $[v_{\mathrm{lo}} d^{1/4}, v_{\mathrm{hi}} d^{1/4}]$ ($v \in [0.90, 2.95]$), choosing $A_b$ so $x_{\mathrm{top}} = v_{\mathrm{hi}} e^{A_b^2/4}\sqrt{c_p(d_0, A_b)}(2/\pi)^{1/4} < \pi$ gives both $1 - A_d(u) \ge \frac{1-\cos x_{\mathrm{top}}}{x_{\mathrm{top}}^2} v_{\mathrm{lo}}^2 \sqrt{d}\,\mathbb{E}[\psi_d^2\mathbf{1}_{|Z|\le A_b}]$ and $1 + A_d(u) \ge (1 + \cos x_{\mathrm{top}})\Pr(|Z| \le A_b)$, yielding $|\phi_d(u)| \le e^{-\delta}$ (odd) and $|\phi_d(u)|^2 \le (1 - \mathrm{def}_A)^2 + B_{\mathrm{raw}}(d_0, v_{\mathrm{hi}})^2$ (even), monotone in $d \ge d_0$.
   - For all $u \ge U_{\mathrm{sp}} d^{1/4}$ ($U_{\mathrm{sp}} \in \{2.95, 3.60, 4.50, 6.00, 8.00, 16.0\}$), shifting $Z$ by $0, \pm h$ with $h = c_3 / (u d^{1/4}) \le c_3 / (U_{\mathrm{sp}}\sqrt{d_0})$ satisfies $|\phi_d(u)| \le \mathbb{E}[|\frac{1}{4}e^{iu\psi_d(Z-h)} + \frac{1}{2}e^{iu\psi_d(Z)} + \frac{1}{4}e^{iu\psi_d(Z+h)}|] + \frac{h^2}{4}\|\varphi_G''\|_{L^1}$. Expanding $\psi_d(z \pm h) - \psi_d(z) = \pm h\psi_d'(z) + \frac{h^2}{2}\psi_d''(z) + R_{3,\pm}$ cancels the quadratic phase via $|\frac{1}{4}e^{i(-b_1+b_2)} + \frac{1}{2} + \frac{1}{4}e^{i(b_1+b_2)}| \le \frac{1 + |\cos b_1|}{2}$ (odd Gate 2c lines 279–285), where $b_1 = u h \psi_d'(z) = c_3 d^{-1/4}\psi_d'(z)$. On each ring $[a_r, b_r] \subset [0, A_{\mathrm{top}}]$, since $Q_d(z)$ increases and $E_d(z) = \omega_d(z)^2 Q_d(z)$ decreases, $Q_d(a_r) \le Q_d(z) \le (\omega_d(a_r)^2/\omega_d(b_r)^2)\,Q_d(a_r)$, so the ring virial bound gives a lower bound $\mu_0$ on the Gaussian measure where $y_d(z)^2 \le K Q_d(a_r) \le K Q_d(z)$ (odd lines 404–425). On this set, $y_d'(z)^2 \ge \omega_d(A_{\mathrm{top}})^2 (1 - K) Q_d(0)$ and the triangle inequality on $\psi_d' = e^{z^2/4}(y_d' + \frac{z}{2}y_d)$ places $|b_1| \in [c_3 c_{\min}, c_3 c_{\max}] \subset (0, \pi)$ bounded away from $0$ and $\pi$ regardless of the sign of $\psi_d'(z)$. Each individual remainder obeys $|u R_{3,\pm}| \le \frac{c_3^3 c_{p3}}{6 U_{\mathrm{sp}}^2}$, and weighting the $\pm h$ terms by $\frac{1}{4}$ each gives the combined Taylor remainder $\frac{1}{4}|u R_{3,-}| + \frac{1}{4}|u R_{3,+}| \le \frac{c_3^3 c_{p3}}{12 U_{\mathrm{sp}}^2}$; every constant is monotone in $d \ge d_0$. $\square$

### Lemma 3.4 (Weighted Huber-Sine, 6-class WB duals, and unbounded-degree post-$T(d)$ tail closure for even $d \ge 216$)
For even $d \ge 216$, partition $d$ into the four slabs $[216, 360]$, $[362, 900]$, $[902, 2400]$, and $[2400, \infty)$ (`_worker_gate3_slab`, lines 908–1250).
1. **Weighted Huber-Sine & Tier 1 phase cap:** Gate 2c (lines 830–834) certifies $(\sin x - x)^2 \le \frac{1}{36} x^2 h_{\mathrm{cvx}}(x^2)$ for all $x \in \mathbb{R}$ (Taylor on $[0, 1.5]$, 140-bit interval cover on $[1.5, 2\pi]$, and $(x+1)^2 \le \frac{25}{16} x^2 < \frac{5 x^2 - 6.25}{36} x^2$ on $[2\pi, \infty)$). On Tier 1 ($u \le e^{-c_{t1} d}$), splitting $|B_d(u)|$ at $|Z| = c_o\sqrt{d}$ and applying Cauchy–Schwarz on $|Z| > c_o\sqrt{d}$ yields $|B_d(u)|_{\mathrm{tail}}^2 \le \frac{5}{6} u^2 \epsilon_c \mathbb{E}[F(u\psi_d)]$ where $F(x) = \cos x - 1 + \frac{x^2}{2}$, bounding $\Lambda_1$ uniformly in $d \ge d_{\mathrm{lo}}$.
2. **6-tier LP dual phase bound & Region A/B separation:** For each slab, the 6 tiers satisfy $\Lambda_d(u) \le \Lambda_r$ and $g_d(u)/u^2 \le \overline{c}_{g,r}$ (with $\kappa_r = \frac{1}{2\overline{c}_{g,r}} - 1$). For any $\mu \ge 0$ and $c_G = \max_r (\Lambda_r - \mu \kappa_r)$, taking $r$ from the actual frequency $|c_k|t$ of each nonzero term and summing $\Lambda_r g_d(c_k t) \le c_G g_d(c_k t) + \mu(\frac{1}{2} c_k^2 t^2 - g_d(c_k t))$ over all coordinates $k$ and applying Cauchy–Schwarz yields
   $$
    \Theta(t)^2 = \left(\sum_{k=1}^m \Theta_d(c_k t)\right)^2
    \le t^2 \sum_{k=1}^m \Lambda_d(c_k t) g_d(c_k t)
    \le \bigl(c_G \alpha(t) + \mu(\tfrac{1}{2} - \alpha(t))\bigr) t^4,
   $$
   where $\alpha(t) := G(t)/t^2 \in [0, \frac{1}{2} - \gamma_{\mathrm{slab}}]$. For $t \in [0, t_e]$ ($t_e = 512$ on finite slabs, $1232$ on $[2400, \infty)$), every frequency from class $C_r$ ($r = 1,\dots,5$) is at or below the upper edge of Tier $r$ because the exponential boundary gap $g_r > 0.01$ satisfies $e^{g_r d_0} \ge t_e$. On $t \in [1, 2.8]$ where $K(t) > 0$, the actual cosine residual satisfies $F(y)/y^2 \ge (1 - \pi^{-2}) F(x)/x^2$ for all $y \ge x \ge 0$ (since $\operatorname{sinc}$ decreases on $[0, \pi]$ and $|\sin(y/2)| \le 1$ past $2\pi$), giving normalized $C_1$ gain factor $1 - \pi^{-2} - 3 t^2 / 1600$ (since $\Psi_1 > 100$). On negative-$K$ steps, separating $\alpha \le \eta$ (Region A, using that $G \mapsto (c e^G - 1)/G$ has no interior minimum on $G > 0$ for $|c| \le 1$) from $\alpha > \eta$ (Region B, absorbed into classes $C_2,\dots,C_6$ via $\sum_{k \notin C_1}(g_d(c_k t) - \overline{c}_{g,1} c_k^2 t^2) \ge (\alpha - \overline{c}_{g,1}) t^2$) bounds every class margin $m_{C_r}$ on $[0, t_e]$.
3. **Unbounded-degree post-$T(d)$ tail closure (`codex-8b2f`, [#1095](https://github.com/agalatan/grothendieck-lean/issues/1095), lines 1191–1216):** Let $T(d) := \max(t_e, e^{0.01 d})$. Up to $T(d)$, the [class bounds on $g_d(u)/u^2$](WARING_EVEN.md) for $C_1,\dots,C_5$ still apply even when a frequency lies in a lower tier, so Region B on $[t_e, T(d)]$ contributes at most $(1 + e^{-t_e^2/2}) / ((\eta - \overline{c}_{g,1}) t_e)$ to `int_WB`. For all $t \ge t_e$ in Region A, $(\frac{1}{2} - \eta) t^2 \ge ((\frac{1}{2} - \eta) t_e) t$. For all $t \ge T(d)$ in **either** region, $t \ge e^{0.01 d}$ implies $d \le 100\ln t \le 100 t$, so Lemma 3.2(3) gives
   $$
    \gamma_d t^2 \ge \frac{\gamma_{\sqrt{d}}}{\sqrt{d}}\,t^2 \ge \frac{\gamma_{\sqrt{d}}\sqrt{t_e}}{10}\,t > 0.30\,t.
   $$
   Since $\max(0, -K(t)) \le \frac{1}{2}\Lambda_{\max} t^2 e^{-G_{\mathrm{gap}}(t)}$ holds at every $t \in [0, U_{\mathrm{fix}}/M]$ regardless of tier exit, integrating $\frac{1}{2}\Lambda_{\max} t^k e^{-0.30 t}$ over $[t_e, \infty)$ using $t^k \le t_e^k e^{(k/t_e)(t - t_e)}$ bounds both Region A on $[t_e, T(d)]$ and the entire post-$T(d)$ tail uniformly for all $d \ge 216$ (including $d \to \infty$!). $\square$

### Lemma 3.5 (Arbitrary-rank $m \ge 1$ reduction to 2D $(M, S_{4,\mathrm{rem}})$, Regime II, and all-band far tail)
Let $m \ge 1$, $\sum_{k=1}^m c_k^2 = 1$, $M = |c_1| \ge |c_2| \ge \dots \ge |c_m| > 0$, and $\sigma = S_{4,\mathrm{rem}} = \sum_{k=2}^m c_k^4$. Then $M_2 := |c_2| \le \min(M, \sqrt{1 - M^2}, \sigma^{1/4})$ and $\sigma \le \min(M^2, 1 - M^2)(1 - M^2)$.
1. **Low-frequency gain lower bound on $[0, T_*]$ ($T_* = c_U d^{1/4}/M \ge c_U d_0^{1/4}/M = U_{\mathrm{fix}}/M$):**
   - *Odd ($d \ge 101$):* Because $\phi_d(u) > e^{-u^2/2}$ on $(0, c_U d^{1/4}]$, for every $t \in [0, T_*]$ the product identity $\prod_{k=1}^m \phi_d(c_k t) - e^{-t^2/2} \ge e^{-(1-M^2)t^2/2}(\phi_d(Mt) - e^{-M^2 t^2/2}) + e^{-t^2/2}\sum_{k=2}^m (e^{c_k^2 t^2/2}\phi_d(c_k t) - 1)$ lower-bounds the low-frequency integral by `gain_k1_lo + sig_lo * gain_rem_lo` (since $e^{u^2/2}\phi_d(u) - 1 \ge q_{\mathrm{lb}}(M t) u^4$ for all $u \le M t \le U_{\mathrm{fix}}$; lines 725–736).
   - *Even ($d \ge 216$):* By Lemma 3.4, summing the 6-class WB margin over all $m$ coordinates gives low-frequency gain $\ge \frac{2}{\pi} \sum_{k=1}^m m(c_k)$ plus certified extra Sonin–Pólya positive-kernel credit on $[0.012/|c_k|, \min(5.60, U_{\mathrm{fix}}/M_{\mathrm{hi}})]$ for coordinates above $c_{C_6,\min}$. For any cutoff $c_{\mathrm{cut}} \in (c_{C_2,\min}, M_{\mathrm{hi}})$, writing $w_{\ge} := \sum_{k \ge 2: |c_k| \ge c_{\mathrm{cut}}} c_k^2$ gives
     $$
      \sigma = \sum_{k \ge 2} c_k^4 \le M_{\mathrm{hi}}^2 w_{\ge} + c_{\mathrm{cut}}^2 (1 - M_{\mathrm{lo}}^2 - w_{\ge})
      \implies w_{\ge} \ge \frac{\sigma_{\mathrm{lo}} - c_{\mathrm{cut}}^2(1 - M_{\mathrm{lo}}^2)}{M_{\mathrm{hi}}^2 - c_{\mathrm{cut}}^2},
     $$
     producing a rank-independent lower bound on the remaining-coordinate gain (lines 1360–1385).
2. **High-frequency tail upper bound on $[T_*, \infty)$ via rescaled time $\tau := M t / d^{1/4} \ge c_U = 0.90$:**
   On $[T_*, \infty)$, $\frac{2}{\pi}\int_{T_*}^\infty \frac{|\Phi(t)| + e^{-t^2/2}}{t^2}\,dt = \frac{2M}{\pi d^{1/4}}\int_{c_U}^\infty \frac{|\Phi(\tau d^{1/4}/M)| + e^{-\tau^2 \sqrt{d}/(2M^2)}}{\tau^2}\,d\tau$. Since $d \ge d_0$, the prefactor $d^{-1/4}$ and Gaussian term $e^{-\tau^2\sqrt{d}/(2M^2)}$ both decrease with $d$. For each coordinate $k \ge 2$, set $r_k := |c_k|/M \le r_{\mathrm{hi}} := \min(1, M_{2,\mathrm{hi}}/M_{\mathrm{lo}})$.
   - Whenever $r_k \tau \le c_U$, Lemma 3.2 gives $-\ln|\phi_d(c_k t)| \ge \gamma_{\sqrt{d}} \tau^2 (c_k^2 / M^2) = k_0(\tau) (c_k^2 / M^2)$.
   - Whenever $r_k \tau > c_U$, $r_k \tau$ lies in some band $[v_j, v_{j+1}]$ of decay $\delta_j$, so $-\ln|\phi_d(c_k t)| \ge \delta_j \ge \frac{\delta_j}{\min(r_{\mathrm{hi}}^2, (v_{j+1}/\tau)^2)} \frac{c_k^2}{M^2}$ (and in the far tail $\tau \ge t_{\mathrm{end}}$, uniformly $\ge d_{\mathrm{any}} / r_{\mathrm{hi}}^2$ or the explicit per-band minimum across all bands, odd lines 783–797 and even line 1433!).
   - By Markov's inequality on the fourth moment $\sigma = \sum_{k \ge 2} c_k^4$, the total squared weight of coordinates exiting $r_k \tau > c_U$ (or $r_k \tau > 2.60$) satisfies
     $$
      \alpha_1(\tau) := \sum_{k \ge 2:\, |c_k| t > c_U d^{1/4}} c_k^2
      \le \min\!\left(1 - M^2,\; \frac{\sigma \tau^2}{c_U^2 M^2}\right).
     $$
     Hence the total damping exponent $-\sum_{k=2}^m \ln|\phi_d(c_k t)|$ is bounded below solely in terms of $(M_{\mathrm{lo}}, M_{\mathrm{hi}}, \sigma_{\mathrm{hi}})$ with **no dependence on $m$ or $d \ge d_0$**, and integrating $\tau^{-2}$ across each cell $[t_a, t_b]$ gives $\int_{t_a}^{t_b} \tau^{-2}\,d\tau = \frac{1}{t_a} - \frac{1}{t_b}$ (enclosed outwardly via `inv_sq_cell_ub(ta, tb)`).
3. **Regime II ($0 < M \le M_{\min} = 0.015$):** Every coordinate satisfies $-\ln|\phi_d(c_k t)| \ge \kappa_{\mathrm{univ}} (c_k^2 / M^2)$ for all $\tau \ge c_U$ (taking $\kappa_{\mathrm{univ}}$ as the minimum of $\gamma_{\sqrt{d}} c_U^2$ and every band decay), so $|\Phi(t)| \le e^{-\kappa_{\mathrm{univ}}/M^2}$ on $[T_*, \infty)$, giving $\mathrm{Tail}(M)/M^4 \le \frac{2}{\pi d_0^{1/4} c_U M^3}(e^{-\kappa_{\mathrm{univ}}/M^2} + e^{-c_U^2\sqrt{d_0}/(2M^2)})$. Since $\frac{d}{dM}(M^{-3} e^{-\kappa/M^2}) > 0$ whenever $2\kappa / M_{\min}^2 > 3$ (checked explicitly), evaluating at $M = M_{\min}$ closes all $0 < M \le M_{\min}$ across all $m \ge 1$ and $d \ge d_0$. $\square$

## 4. What remains open beyond orthogonal and weakly correlated Waring sums

For odd $d \ge 101$ and even $d \ge 216$, the quantitative $S_4/1000$ deficit extends strict comparison to arbitrary dependent perturbations of norm $\le S_4/625$ and to small nonzero Gram-matrix correlations ([WARING.md](WARING.md#correlated-directions), `codex-8b2f`, #1137). Arbitrary non-orthogonal Waring decompositions $\sum_{k=1}^m c_k\,\psi_d(\langle u_k, X\rangle)$ with large correlations $\langle u_j, u_k\rangle \ne 0$ and general coupled chaos tensors in dimension $n > \frac{6}{5}d^2$ ($d \ge 5$) remain open; see [OPEN_PROBLEMS.md](OPEN_PROBLEMS.md).
