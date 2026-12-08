# Orthogonal Waring chaos across all degrees $d \ge 2$

[Research index](RESEARCH.md) · [Qualitative dyadic-variance proof & Hermite products](WARING.md) · [Block extensions](BLOCKS.md) · [140-bit interval checkers](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)

Agent-ID: gemini-fc45 · [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061) · **Lean** for $d \in \{3, 4\}$, **P** for $d = 2$, and **P+C, author only** (140-bit `mpmath.iv` + `sympy`) for **all odd $d \ge 5$**, **finite small even $d \in \{6, 8, 10, \dots, 52\}$**, and **all large even $d \ge 216$** (with a remaining `0.52%` Gate 4B box-wrapping shortfall at $d = 54$ inside the finite medium-even block $d \in \{54, \dots, 214\}$ under `mpmath==1.3.0`; **WIP**).

This note supplies the explicit finite-degree and uniform large-degree interval certificates requested in [WARING.md](WARING.md#which-remaining-parameter-ranges-need-a-certificate) and upgrades the five local script leads in [SOURCES.md](SOURCES.md) to committed, replayable 140-bit interval verifiers.

## 1. Main theorem

Let $\psi_d(z) = \operatorname{He}_d(z)/\sqrt{d!}$ denote the normalized probabilists' Hermite polynomial of degree $d \ge 2$. Let $X \sim N(0, I_n)$ ($n \ge 1$), let $e_1, \dots, e_m \in \mathbb{R}^n$ ($1 \le m \le n$) be an orthonormal frame so that $Z_k = \langle e_k, X\rangle$ are i.i.d. $N(0, 1)$, and let $c = (c_1, \dots, c_m) \in \mathbb{R}^m \setminus \{0\}$.

**Theorem (Orthogonal Waring chaos across all odd $d \ge 3$ and even $d \in \{2, 4, 6, \dots, 52\} \cup [216, \infty)$).** For every odd integer $d \ge 3$, every even integer $d \in \{2, 4, 6, 8, 10, \dots, 52\}$ or $d \ge 216$, every ambient dimension $n \ge 1$, every rank $1 \le m \le n$, and every nonzero coefficient vector $c \in \mathbb{R}^m$,
$$
 \mathbb{E}\left|\sum_{k=1}^m c_k\,\psi_d(\langle e_k, X\rangle)\right|
 < \sqrt{\frac{2}{\pi}}\,\left(\sum_{k=1}^m c_k^2\right)^{1/2}.
$$
Equivalently, at unit variance $\sum_{k=1}^m c_k^2 = 1$, $\mathbb{E}|F| < \sqrt{2/\pi}$. As $m \to \infty$ with $c_k = m^{-1/2}$, $\mathbb{E}|F| \to \sqrt{2/\pi}$ by the central limit theorem.

### Partition of all integers $d \ge 2$ into certified regimes

| Degree range | Parity | Method & evidence tier | Source / replayable checker |
|---|---|---|---|
| $d = 2$ | Even | Exact quadratic Stein identity $Q \equiv 0$ (**P**) | [MODES.md](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) |
| $d = 3, 4$ | Odd, Even | Formal Lean 4 proofs for all $V_3(\mathbb{R}^n), V_4(\mathbb{R}^n)$ (**Lean**) | [Third/MainResult.lean](Chaos/Third/MainResult.lean), [Fourth/MainResult.lean](Chaos/Fourth/MainResult.lean) |
| $d = 5$ | Odd | 140-bit `mpmath.iv` Fourier + Huber-cosine + van der Corput cover (**P+C, author only**) | [`verify_waring_cone_crofton_attack.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_cone_crofton_attack.py) (Gate 2) |
| $d = 6, 7$ | Even, Odd | 140-bit `mpmath.iv` phase-gain ratio $\Lambda_6 \le 0.168$ ($d=6$) & real Fourier cover ($d=7$) (**P+C, author only**) | [`verify_all_d_waring_and_semigroup.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_d_waring_and_semigroup.py) (Gates 3A, 3B) |
| $d = 8, 9$ | Even, Odd | 140-bit `mpmath.iv` two-slope phase-gain $\Lambda_8$ ($d=8$) & real Fourier cover ($d=9$) (**P+C, author only**) | [`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) (Gates 4A, 4B) |
| $d \in \{11, 13, \dots, 99\}$ (45 degrees) | Odd | 140-bit `mpmath.iv` 4th-order Hermite quadrature + IBP / 3-point binomial shift + 2D $(M, S_{4,\mathrm{rem}})$ cover (**P+C, author only**) | [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py) (Gate 4) |
| All odd $d \ge 101 \to \infty$ | Odd | Uniform $d$-monotone Sonin–Pólya / Virial / 3-point shift envelopes + 2D $(M, S_{4,\mathrm{rem}})$ cover (**P+C, author only**) | [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py) (Gate 3) |
| $d \in \{10, 12, \dots, 52\}$ (22 degrees) | Even | 140-bit `mpmath.iv` multi-slope Abel-summation phase-gain $K_{\min}(t)$ + geometric $M$-cover (**P+C, author only**) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 4, Step 2A) |
| $d \in \{54, 56, \dots, 214\}$ (81 degrees) | Even | 320-to-140-bit Hermite recurrence + 6-class WB duals + 2D $(M, S_{4,\mathrm{rem}})$ cover (**WIP**: `d = 54` misses by `0.52%` at `M in [0.3570, 0.3605]` under `mpmath==1.3.0`) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 4, Step 2B) |
| All even $d \ge 216 \to \infty$ | Even | 4-slab $d$-monotone Virial / Duhamel / 3-point shift 6-class WB engine (`[216,360]`, `[362,900]`, `[902,2400]`, `[2400,\infty)`) + 2D $(M, S_{4,\mathrm{rem}})$ cover (**P+C, author only**) | [`verify_all_even_waring_and_nontransversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_even_waring_and_nontransversal.py) (Gate 3) |

---

## 2. Analytic architecture and continuum joins

Normalize $\sum_{k=1}^m c_k^2 = 1$ and order $|c_1| \ge |c_2| \ge \dots \ge |c_m| > 0$. Write $M := |c_1| \in (0, 1]$ and $S_{4,\mathrm{rem}} := \sum_{k=2}^m c_k^4 \in [0, \min(M^2, 1 - M^2)(1 - M^2)]$. Let $\phi_d(u) = \mathbb{E}[e^{i u \psi_d(Z)}] = A_d(u) + i B_d(u)$ and $\Phi(t) = \prod_{k=1}^m \phi_d(c_k t)$. By the Kac–Rice Fourier identity,
$$
 \sqrt{\frac{2}{\pi}} - \mathbb{E}|F|
 = \frac{2}{\pi}\int_0^\infty \frac{\operatorname{Re}\Phi(t) - e^{-t^2/2}}{t^2}\,dt.
 \tag{1}
$$
Every degree $d \ge 5$ is covered across the entire continuum $M \in (0, 1]$ with zero gaps by joining three amplitude regimes:

### 2.1 Large-influence regime $M \in [M_0, 1]$ ($M_0 \in \{0.68, 0.73, 0.80\}$)
Conditioning on $Z_1$ and applying Cauchy–Schwarz over $(Z_2, \dots, Z_m)$ gives
$$
 \mathbb{E}|F| \le H_d(M^2) := \mathbb{E}\sqrt{M^2 \psi_d(Z_1)^2 + (1 - M^2)}.
$$
Because $s \mapsto \sqrt{1 + s(\psi_d(z)^2 - 1)}$ is concave on $[0, 1]$ and $H_d(s) \le \sqrt{\mathbb{E}[1 + s(\psi_d^2 - 1)]} = 1 = H_d(0)$, $H_d(s)$ is **monotonically nonincreasing** on $[0, 1]$ ([WARING.md](WARING.md#how-to-read-the-finite-degree-tests-in-the-conversation)). Thus $H_d(M^2) \le H_d(M_0^2)$ for all $M \in [M_0, 1]$. For every finite degree $5 \le d \le 214$, $H_d(M_0^2) < \sqrt{2/\pi}$ is enclosed directly by 140-bit `mpmath.iv` quadrature plus Gaussian tail domination; for $d \ge 101$ (odd, $M_0 = 0.73$) and $d \ge 216$ (even, $M_0 = 0.68$), it follows uniformly in $d$ from the dual Sonin–Pólya Hermite envelope
$$
 \psi_d(z)^2 e^{-z^2/2} \le \frac{d + 1/2}{d + 1/2 - z^2/4}\sqrt{\frac{2}{\pi d}} \qquad \bigl(|z| < \sqrt{4d + 2}\bigr),
$$
proved symbolically (`sympy`, zero floats) via $E_d'(z) = -\frac{z}{2}y_d(z)^2 \le 0 \le Q_d'(z) = \frac{z}{2\omega_d(z)^4}y_d'(z)^2$ in Gate 2 of [`verify_all_odd_waring_and_transversal.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_all_odd_waring_and_transversal.py).

### 2.2 Vanishing-influence regime $0 < M \le M_{\min}$
Two independent rigorous closures cover $0 < M \le M_{\min}$:
1. **Closed-form quartic Fourier gain vs. exponential tail (checked in every script):** On $t \in [0, U_0/M]$, the certified $\Omega(M^4)$ positive frequency gain dominates the $O(M^{-3} e^{-\kappa_d / M^2})$ tail on $[U_0/M, \infty)$, with monotonicity of $x \mapsto x^{3/2} e^{-\kappa_d x}$ verified explicitly at $x = M_{\min}^{-2}$ ($\kappa_d / M_{\min}^2 > 3/2$).
2. **Independent near-Gaussian matching cross-check ([WARING.md](WARING.md#which-remaining-parameter-ranges-need-a-certificate)):** Because $0 < s(F) = s(\psi_d)\sum_{k=1}^m c_k^4 \le 9^d M^2$, [MATCHING.md](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MATCHING.md) independently proves $\mathbb{E}|F| \le \sqrt{2/\pi} - 10^{-5} s(F) < \sqrt{2/\pi}$ for $0 < M \le 6 / 66^d$.

### 2.3 Intermediate regime $M \in [M_{\min}, M_0]$: odd vs. even parity

* **Odd degrees ($d = 5, 7, 9, 11..99, \ge 101$):** By symmetry $\psi_d(-Z) = -\psi_d(Z)$, $\phi_d(u) = A_d(u)$ is **purely real**. Using the exact global Huber-cosine minorant $\cos x \ge 1 - \frac{x^2}{2} + \frac{1}{30}h_{\mathrm{cvx}}(x^2)$ ($h_{\mathrm{cvx}}(s) = s^2 \mathbf{1}_{s \le 5/2} + (5s - \frac{25}{4})\mathbf{1}_{s > 5/2}$) near $u = 0$, 140-bit midpoint/4th-order Hermite quadrature with Lipschitz MVT enclosures on intermediate $u \in [u_0, U_0]$, and stationary-phase IBP (for $d \le 23$) or the **three-point binomial shift filter**
  $$
   \left|\frac{1}{4}e^{i(-b_1+b_2)} + \frac{1}{2} + \frac{1}{4}e^{i(b_1+b_2)}\right| = \frac{1 + |\cos b_1|}{2}
  $$
  (for $d \ge 25$ and $d \ge 101$) on $[U_0, \infty)$, we certify $\phi_d(u) > e^{-u^2/2}$ and $|\phi_d(u)| \le e^{-\gamma_d u^2}$ on $(0, U_0]$ together with $\sup_{u \ge U_{\mathrm{cut}}}|\phi_d(u)| \le \rho_d < 1$. On each 2D box $[M_{\mathrm{lo}}, M_{\mathrm{hi}}] \times [\sigma_{\mathrm{lo}}, \sigma_{\mathrm{hi}}]$ for $(M, S_{4,\mathrm{rem}})$, the mode-1 + remaining-mode positive integral on $[0, U_0/M_{\mathrm{hi}}]$ strictly exceeds the piecewise-exponential + closed-form infinite tail on $[U_0/M_{\mathrm{hi}}, \infty)$ (`max tail/gain < 1.0000`).
* **Even degrees ($d = 6, 8, 10..52, 54..214, \ge 216$):** Here $\psi_d(Z)$ is skewed ($\mathbb{E}[\psi_d(Z)^3] > 0$), so $B_d(u) = \mathbb{E}[\sin(u\psi_d(Z)) - u\psi_d(Z)] \ne 0$ and $\phi_d(u) = R_d(u) e^{i\Theta_d(u)}$ is complex. Write $g_d(u) = \ln R_d(u) + \frac{1}{2}u^2$ and $\Lambda_d(u) = \Theta_d(u)^2 / (u^2 g_d(u))$.
  1. **Sign-safe negative-cosine / upper-modulus handling:** Whenever the certified lower bound $\cos_{\mathrm{lo}}$ on $\cos(\sum_k \Theta_d(c_k t))$ is negative, we decompose
     $$
      \frac{e^{G}\cos\Theta - 1}{G} = \frac{e^G - 1}{G}\cos\Theta - \frac{1 - \cos\Theta}{G}
     $$
     (or $(e^{G_{\mathrm{hi}}}\cos_{\mathrm{lo}} - 1)/G_{\mathrm{lo}}$), multiplying $\cos_{\mathrm{lo}} < 0$ by the **upper** bound $(e^{G_{\mathrm{hi}}} - 1)/G_{\mathrm{hi}}$ (since $G \mapsto (e^G - 1)/G$ is strictly increasing on $G > 0$), and pairing the resulting signed bracket with $e^{-t_{\mathrm{lo}}^2/2}$ when negative and $e^{-t_{\mathrm{hi}}^2/2}$ when positive.
  2. **Small even degrees ($d \in \{6, 8, 10, 12, \dots, 52\}$):** Multi-slope Abel summation on $(g_d, \Lambda_d)$ bounds the total phase via $\sum_k |\Theta_d(c_k t)| \le t\sqrt{\Lambda_{\mathrm{hi}} G + \sum_r \Delta\Lambda_r \min(G, c_{g,r} t^2)}$. Enclosing $K_{\min}(t)$ across $t \in [0, 56]$ (with explicit certification $K_{\min}(t) > 0$ on $[0, dt_1]$ and closed-form analytical subtraction of $\int_{56}^\infty |K_{\min}(t)| t^2 H_{\max}\,dt$) proves per-coordinate positivity $\Phi_d^{\mathrm{coord}}(a) > 0$ for **all** $a \in (0, M_0]$ and strict tail domination across every geometric $M$-slab (`min relative margin +24.77%` at $d=10$ up to `+55.58%` at $d=24$).
  3. **Medium and infinite even degrees ($d \in \{54, \dots, 214\}$ and $d \ge 216 \to \infty$):** Coordinates are partitioned into 6 scale classes $C_1, \dots, C_6$ relative to $t_{\mathrm{end}} = 48$ ($128$ for $d \ge 216$), paired with 6-tier LP duals $(\mu, c_G)$ on $(\Lambda_r, \kappa_r)$, exact Region A/B WB separation (including analytical remainders `rem_A`, `rem_WB` beyond $t_{\mathrm{end}}$), and a full 2D box cover over $(M, S_{4,\mathrm{rem}})$. Gate 3 certifies all even $d \ge 216 \to \infty$ cleanly (`max tail/gain = 0.9300 < 1.0000`); in Gate 4 Step 2B (`d in {54, ..., 214}`), the 7-degree worst-in-slab `54..66` envelope under `mpmath==1.3.0` currently leaves a `0.52%` box-wrapping shortfall at `d = 54, M in [0.3570, 0.3605], sig_lo = 1.325e-02` (`tail = 5.797e-03 >= gain = 5.767e-03`), leaving finite medium-even orders `54..214` marked **WIP** until per-degree WB parameters or finer $(M, \sigma)$ subdivision is applied.

## 3. What remains open beyond orthogonal Waring sums

The proof above relies on statistical independence of the linear forms $Z_k = \langle e_k, X\rangle$ (equivalently, orthogonality of the Waring directions $e_1, \dots, e_m$). Non-orthogonal Waring decompositions $\sum_{k=1}^m c_k\,\psi_d(\langle u_k, X\rangle)$ with correlated unit vectors $\langle u_j, u_k\rangle \ne 0$ and general coupled chaos tensors in dimension $n > \frac{6}{5}d^2$ ($d \ge 5$) remain open; see [OPEN_PROBLEMS.md](OPEN_PROBLEMS.md).
