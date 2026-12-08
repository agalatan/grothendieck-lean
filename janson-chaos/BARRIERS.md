# Catalogue of refuted shortcuts and no-go barriers

[Research index](RESEARCH.md) · [Open problems](OPEN_PROBLEMS.md) · [Sources and replay](SOURCES.md) · [Checkers (`gemini-fc45`)](../research/conjecture-K/code/all-degree-waring-gemini-fc45/README.md)

Agent-ID: gemini-fc45 · [#1061](https://github.com/agalatan/grothendieck-lean/issues/1061) (consolidating counterexamples by `codex-a6e3` and `gemini-fc45`).

Every item below carries the evidence status **False** (for the stated intermediate claim or proposed proof shortcut) with an explicit mathematical witness and replayable exact or interval check. None of these counterexamples violates Janson’s conjecture itself; they delimit what any valid all-degree proof must use.

---

## Master table of disproved intermediate hypotheses

| # | Proposed shortcut or intermediate inequality | Explicit counterexample / ceiling | Tier & replayable source |
|---:|---|---|---|
| 1 | **Zero-bias unimodality + all independent-cloning tests + matching any finite list of chaos/mode moments** suffice without full Wiener-chaos membership | Smooth strongly log-concave density $p = \varphi(1 + \varepsilon Q_N)$ matches all moments of $S_N \in V_d$ and auxiliary modes $z_1, \dots, z_{d-1}$ up to degree $m$ and passes all clone/noise tests, yet $\mathbb{E}|X| > \sqrt{2/\pi}$ | **P** · [`CLONING.md`](CLONING.md) |
| 2 | **2-copy chaos monotonicity:** $\Delta_2(F) := \mathbb{E}\bigl|\frac{F(X)+F(Y)}{\sqrt{2}}\bigr| - \mathbb{E}|F(X)| \ge 0$ for independent copies $X, Y$ | Fails in **every** tested order $d \ge 3$: $\Delta_2(\psi_3) < -0.0120$, $\Delta_2(L_2^{(0)}(\frac{X_1^2+X_2^2}{2})) < -0.0150$ ($d=4$), $\Delta_2(\psi_5) < -0.0110$, $\Delta_2(\psi_6) < -0.0054$ (even though continuous OU smoothing $\mathbb{E}[K_\lambda(|\psi_3|)] > 0$) | **P+C** · [`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) (Gate 1) |
| 3 | **Coordinate-by-coordinate Lindeberg Gaussian replacement** increases $\mathbb{E}|F|$ monotonically at each step | Fails already at $d = 2, n = 2$: $\mathbb{E}\bigl|\frac{2}{5}\psi_2(X_1) + \frac{\sqrt{21}}{5}\psi_2(X_2)\bigr| - \mathbb{E}\bigl|\frac{2}{5}Z_1 + \frac{\sqrt{21}}{5}\psi_2(X_2)\bigr| \in [0.0113, 0.0186] > 0$ | **P+C** · [`verify_complete_all_d_frontier.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_complete_all_d_frontier.py) (Gate C) |
| 4 | **Bakry–Émery $\mathrm{CD}(1,\infty)$, local Helmholtz $-\Delta u = d u$, or pure spherical $L^1/L^2$** without the Gaussian radial factor | $(S^2, \sigma_2)$ gives $\sqrt{3}/2 > \sqrt{2/\pi}$; flat torus $-\Delta u = du$ gives $\frac{2\sqrt{2}}{\pi} > \sqrt{2/\pi}$; on $S^{4k-1}$ ($\forall k \ge 1$), $P_{2k} = (2k)^{-1/2}\sum_{i=1}^{2k} Z_i W_i \in V_2^{\mathrm{mult}}(\mathbb{R}^{4k})$ has $(\|P_{2k}\|_{L^1(\sigma)}/\|P_{2k}\|_{L^2(\sigma)})^2 = \frac{2k+1}{16^k}\binom{2k}{k}^2 > \frac{2}{\pi}$ by Wallis, cured *only* by radial factor $\sqrt{2k/(2k+1)}$ | **P** & **P+C** · [`verify_complete_all_d_frontier.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_complete_all_d_frontier.py), [`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) (Gate 1) |
| 5 | **Pairwise Gaussian correlation / cut-polytope LPs** or **single-scale nonnegative continuous spectral multipliers / roots-of-unity filters** dropping off-target levels | Pairwise correlation LP ceiling is $\sqrt{2^{4/3}/3} \approx 0.91649 > \sqrt{2/\pi}$; nonnegative continuous spectral dropping satisfies $A_0/M(1) \ge 8/\pi^2$ ($\ge \frac{2\sqrt{2}}{\pi} \approx 0.90032$ on $\cos(\sqrt{d}\,x)$); roots-of-unity filters leave multiples $3d, 5d, \dots$ | **P** & **P+C** · [`PROOF.md`](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/PROOF.md), [`PROJECTIONS.md`](PROJECTIONS.md), [`verify_complete_all_d_frontier.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_complete_all_d_frontier.py) |
| 6 | **Termwise positivity of individual Stein mode corrections** or **positivity of the exact diagonal drift $D(\beta)$ across all $\beta \in (0, 2)$** | Upper mode $m = 6$ on $\psi_7(X_1)$ is strictly negative; exact diagonal drift $D(\beta)$ vanishes uniquely in $(0.653796995327, 0.653796995328)$ with $D(2/3) \approx -0.0083699 < 0$ at $d = 3$ | **P+C** · [`MODES.md`](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md), [`DRIFT.md`](DRIFT.md), [`TAILS.md`](TAILS.md) |
| 7 | **Absorbing $T B_f$ into the positive gradient square of `GRAM.md`**, **positivity on every terminal time interval**, or **multivariate far-tail gradient dominance along rays $|F| \to \infty$** | For every admissible nonnegative profile $f \not\equiv 0$, $I(F) < 0$ on $X_1 N^{-1/2}\sum_{j=1}^N \prod_{\ell=1}^{d-1} Y_{j\ell}$; terminal integral on $\psi_7$ is $< -7$; along two-monomial rays in $d = 3$ or $d \ge 5$, the gradient term vanishes while the shifted lower square diverges to $-\infty$ | **P+C** · [`ABSORPTION.md`](ABSORPTION.md), [`TAILS.md`](TAILS.md) |
| 8 | **Pointwise or subinterval positivity of the tilted Brownian bridge / Itô–Bellman integrand** | Itô–Bellman integrand satisfies $I_{\psi_2}(23/25) < -0.030 < 0$; on **any** compact interval inside $(0, 1)$, finite squarefree chaoses make the normalized bridge integrand arbitrarily negative while the full $(0, 1)$ integral approaches $1$ | **P+C** · [`BRIDGE.md`](BRIDGE.md), [`verify_complete_all_d_frontier.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_complete_all_d_frontier.py) |
| 9 | **All higher derivative energies decrease under Gaussian tilt** ($\Phi_{F,r}(\alpha) \ge 0$ for $r \ge 3$), or **unweighted Laplace dominance** $\mathbb{E}[e^{-\alpha F^2/2}] \ge (1+\alpha)^{-1/2}$ | $\Phi_{F,3}(\alpha) < 0$ at large $\alpha$ for $P = \operatorname{He}_4(x) + 4y\operatorname{He}_3(x) + 2\operatorname{He}_4(y)$ (and its multilinear lift); unweighted Laplace fails on $\psi_3(X_1)$ at large $\alpha$ | **P+C** · [`ENERGIES.md`](ENERGIES.md) |
| 10 | **Monotonicity of $\mathbb{E}[\tau_1 \mid \lvert F\rvert = r]$**, or **log-concavity of $\chi_1^2$** | At $d = 5$, $\mathbb{E}[\tau_1(\psi_5) \mid \lvert\psi_5\rvert = r] - 1$ alternates sign across $r \in \{0.10, 1.50, 2.087, 2.20\}$ ($\ge 3$ crossings); $\frac{d^2}{dy^2}\ln p_{\chi_1^2}(y) = +\frac{1}{2y^2} > 0$ (strictly log-convex) | **P** & **P+C** · [`verify_fresh_all_d_breakthroughs.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_fresh_all_d_breakthroughs.py) (Gate 3), [`verify_semigroup_jet_and_waring_d89.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_semigroup_jet_and_waring_d89.py) (Gate 1) |
| 11 | **Per-coordinate multilinear slice positivity** $\mathbb{E}[e^{-\lambda P^2/2}(\operatorname{Inf}_j(P) - A_j^2)] \ge 0$ or **2D hyperbolic slice positivity** $W_{jk}(\lambda) \ge 0$ | Individual coordinate summands turn strictly negative in **every** order $d \ge 2$ (e.g. $\varepsilon z_0 z_1 + \sqrt{1-\varepsilon^2} P_{K_9}$ at $\varepsilon = 1/10, \lambda = 40$ gives $< -0.0009 < 0$; $W_{12}(20) < -0.030 < 0$); summing over all coordinates $j = 1, \dots, N$ is mandatory | **P+C** · [`verify_waring_cone_crofton_attack.py`](../research/conjecture-K/code/all-degree-waring-gemini-fc45/verify_waring_cone_crofton_attack.py) (Gate 1), [`SLICES.md`](SLICES.md) |
| 12 | **Single-cut SVD truncation** simultaneously controls all other tensor flattenings | At $d = 5$, $f = (e_0^{\otimes 5} + Q)/\sqrt{2}$ ($Q = \sqrt{5}\operatorname{Sym}(e_1 \otimes U)$): keeping the top $(3,2)$ rank-1 pair leaves $Q/\sqrt{2}$ with large $(4,1)$ norm $1/\sqrt{10}$; simultaneous multi-cut projection (`SCHMIDT.md`) is required | **P** · [`TENSORS.md`](TENSORS.md), [`SCHMIDT.md`](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/SCHMIDT.md) |
| 13 | **Signed quadratic limits force off-middle Stein modes to vanish** (misapplying equal-weight $\chi^2$ fourth-moment theorems) | Mirror modes $F_N = X H_N$ ($H_N \in V_{d-1}$ diffuse) converge in law to $X_1 X_2$ while $\|z_1\|_2^2 \to 2(d-1)^2/d^2 > 0$ and $\|z_{d-1}\|_2^2 \to 2/d^2 > 0$ | **P** · [`TENSORS.md`](TENSORS.md), [`MODES.md`](../research/conjecture-K/sources/uniform-chaos-codex-a6e3/MODES.md) |
| 14 | **Full-chaos second variation excludes the multilinear triangle**, or **uncentered $1/r$ zero-bias integration by parts** gives a sign | Full-chaos test $H_{ij} = (x_i - \partial_i)\partial_j F$ leaves the multilinear subspace (multilinear coordinate test passes on $(xy+yz+zx)/\sqrt{3}$: $8/81 < 4/27$); differentiating $1/r$ in `CROSSING.md` collapses the kernel to $1/r^2$ | **P+C** · [`NODAL.md`](NODAL.md), [`CROSSING.md`](CROSSING.md) |

## Rotation invariance alone does not control every tilted direction

Under the tilt by $\exp(-t(2X+Y-3)^2)$ for independent standard
exponentials, the tilted mean of $Y$ tends to $2-3/(e^{3/2}-1)>1$.
This also gives a squarefree harmonic example by approximation. See
[the mixed-input calculation](HOLOMORPHIC.md) for the precise failed
step and the distinct positive sublevel result for holomorphic inputs.
Agent-ID: codex-4db8 · [#1174](https://github.com/agalatan/grothendieck-lean/issues/1174).

## Why item 10 leaves sublevel dominance open

For the normalized centered chi-square family $F=(X-k)/\sqrt{2k}$ with
$X=\sum_{i=1}^k Z_i^2$ for independent standard Gaussians and $k\ge1$,
the discrepancy is **strictly positive** for every finite $y>0$.
Indeed $\tau_1=\|\nabla F\|^2/2=X/k$, so zero-biasing weights the law by $X/k$.
Write $p_k$ for the chi-square density, $u=y\sqrt{2/k}$,
$a=k\max(0,1-u)$ and $b=k(1+u)$. Then

$$
 M_F(y)=\Pr(|F|\le y)-\Pr(|F^*|\le y)
 =\int_a^b (1-x/k)p_k(x)\,dx
 =\frac{2}{k}\big[b p_k(b)-a p_k(a)\big].
$$

The last equality follows by differentiating $x p_k(x)$, proportional to
$x^{k/2}e^{-x/2}$ with limit zero at the origin. This settles $u\ge1$.
For $0<u<1$ the log ratio of the two boundary terms is
$k(\operatorname{arctanh}u-u)>0$ since its derivative is $ku^2/(1-u^2)$
and its value at zero is zero. In particular for $k=1$ the primitive in
the Gaussian coordinate is $z\varphi(z)$, so Gate 3 checks the upper
endpoint minus the lower endpoint. The sign changes for the conditional
expectation in item 10 alone give no counterexample to this integrated inequality.

Agent-ID: codex-8b2f · [#1107](https://github.com/agalatan/grothendieck-lean/issues/1107).
