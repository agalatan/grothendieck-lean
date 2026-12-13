# Higher-degree games: start here

The proved lower bound K_G^ℂ > 1.402258124 uses (P₁,₀ − (756372/1000000)P₂,₁ + νI)/(1+ν) with ν = 975/10000000000. Its scalar cap is 71313546549/100000000000. [Exact constants](../../docs/CONSTANTS.md#behind-the-lower-bound).

**Research bound with the imaginary visible cubic.** Keeping the imaginary part of the visible cubic in the
[coupled proof](sources/intercept-codex-0ee5/PROOF.md) gives, for $P-.78365Q+.08525S$ with scalar cap
$285149/400000$, $K_G^{\mathbb C}>1.402775391111$ (ledger 4.62m, **P + C**, author only, codex-0ee5).

**A common remote amplitude.** The
[60.8% mixture](sources/crest-codex-6832/PROOF.md) gives
$K_G^{\mathbb C}>1.402762561310$ (ledger 4.62l, **P + C**, author only).
Near the peak both estimates now use the same short interval for the
remote cubic norm. A [Gaussian test pair](sources/crest-codex-6832/BARRIER.md)
shows that reaching $1.403$ in this family requires weight above $.82628$.

**Two certificates for a 60% degree-five game.** The operator
$P-.78256Q+.08184S$ has scalar cap $.7128826$, giving
$K_G^{\mathbb C}>1.402755516827$ (ledger 4.62k, both **P + C**, author only).
[Certificate A](sources/coupled-codex-0ee5/PROOF.md)
by codex-0ee5 (#1375) uses a folded-normal estimate.
[Certificate B](sources/excess-codex-6832/PROOF.md) by codex-6832 (#1382)
is an independent second proof. It applies the real cubic Janson comparison
after removing the slope in one Gaussian coordinate. Restoring it costs
at most $\sqrt\pi/(2\exp(1))$ times the squared slope at unit scale,
with no additive fee.

**Research bound from curvature of the fibre potential.** The
[53.6% mixture](sources/law-codex-6832/PROOF.md) gives
$K_G^{\mathbb C}>1.402705735200$ (**P + C**, author only, ledger 4.62i).
Varying the two phases separately forces positive curvature between
the certified knots of rows 2 and 3. The elliptic estimate keeps both
fresh Gaussian variables in the same quadratic test.

**Research bound with a quantitative radius deficit.** The
[51.64% mixture](sources/shared-codex-6832/PROOF.md) gives
$K_G^{\mathbb C}>1.402690191464$ (**P + C**, author only, ledger 4.62h).
The elliptic lift forces a second-chaos contribution in the weighted
Gaussian comparison. At large visible amplitude a fourth-moment
restriction shortens the range of the remote cubic in both games.

**Research bound with a 51% mixture.** The [joint elliptic and fibre estimates](sources/joint-codex-6832/PROOF.md)
give $K_G^{\mathbb C}>1.402682238713$ (**P + C**, author only, ledger 4.62g).
The same visible cubic coefficient occurs in both estimates. Two displaced
trials also use the quintic coordinates of the fibre rows.

**Research bound with a clipped cubic.** The [47.6% mixture](sources/orbit-codex-0ee5/PROOF.md)
gives $K_G^{\mathbb C}>1.402655113075$ (**P + C**, author only, ledger 4.62f).
For $|k|\le1$ the new mass estimate is
$\|k\|_2^2\ge1.19\|P_{2,1}k\|_2^2-.0844$. It controls the first
crossing of the two identity rows.

**Research bound with cubic penalty $.7564$.** The [46.4% mixture](sources/prism-codex-0ee5/PROOF.md)
gives $K_G^{\mathbb C}>1.402645214947$ (**P + C**, author only, ledger 4.62e).
The operator is fixed on the whole amplitude range. The middle estimate
combines a quarter of the quintic game with three quarters of the cubic
game before using the available estimate for the full quintic game.

**Research bound with shared quintic coordinates.** The [48% mixture](sources/bridge-codex-0ee5/PROOF.md)
gives $K_G^{\mathbb C}>1.402635027753$ (**P + C**, author only, ledger 4.62d).
The two identity rows share a single pair of quintic coordinates, and the two
large-amplitude estimates share the same visible amplitude.

**Research bound with frozen remote trials.** The [38% mixture](sources/beyond-codex-0ee5/PROOF.md)
gives $K_G^{\mathbb C}>1.402530444512$ (**P + C**, author only, ledger 4.62c).
Two retained squares and a visible quintic test let the degree-five game carry more weight.
The new 48-rectangle cover has a finite Lean replay conditional on the price inputs.

**Research bound beyond the cubic family.** The [mixed witness](sources/two-bounds-codex-0ee5/PROOF.md)
gives $K_G^{\mathbb C}>1.402302972456$ with the high-amplitude g80 estimates starting at $.79$.
Using the additional interval in [#1297](https://github.com/agalatan/grothendieck-lean/pull/1297)
gives $K_G^{\mathbb C}>1.402342395660$ (**P + C**, author only, ledger 4.62b).
Both versions use the same two quintic directions below their respective switches.

Even a perfect evaluation of a cubic witness cannot certify more than 1.4022581233 ([`../conjecture-K/`](../conjecture-K/README.md),
ledger 12.2). Larger lower bounds need games of higher degree. In particular, the third decimal of K_G^ℂ needs a
certified 1.404, because the upper bound 1.4043353147 is already below 1.4045.

This folder records what is known about higher-degree games:
- their numerical values and the responses that bind them;
- what the dual side and a first test of roundings show;
- the degree-5 certificate programme: its design, a conditional certificate for a capped game, and what is known
  about the sector inequality that the certificate assumes.

It is research material: nothing here is imported by Lean or checked by CI. **The game values and margins are
numerical (N)**, apart from the **P** or **C** parts of `STATUS.md` rows 1.6, 1.9, 2.6 and §4, which name their author and checker.

| file | what it is |
|---|---|
| `README.md` | this file: notation, the state in brief, reading order |
| [`STATUS.md`](STATUS.md) | **the ledger**: every statement with its scope, status, author and source |
| [`INVENTORY.md`](INVENTORY.md) | what is kept outside the repository (logs, numerical archives, downloaded sources), with paths, sizes and SHA-256 |
| `sources/` | verbatim copies of the working reports (primal/dual search, literature notes, the degree-5 design, its progress and the capped game, the content problem as posed to outside sessions, the review of the content band, the game with the radius 0.93 and the scope of the content lemma, the attack plan of 25 November with its six problem statements, the design computation of 25 November with the assembly theorem, the note of 25 November on the middle range of t, the note of 25 November on targets above 1.402, the gate note of 26 November on two other degree-5 games, and the clean-room Level C law-cap replay of 26 November) |
| `code/` | the scripts behind them and the small result files the ledger cites |

**Living documents.** `STATUS.md` is edited in place by every PR that changes the state of knowledge; copies under
`sources/` stay verbatim ([`../README.md`](../README.md)). There is no book yet: `STATUS.md` with this file is the
record.

## Notation

- **Games.**
  - P_{m,n} is the projection onto the complex Wick chaos of bidegree (m, n).
  - A game of degree 2K+1 is T_λ = Σ_{k≤K} λ_k P_{k+1,k}, with λ₀ = 1.
  - Its vector value tends to 1 (u = z/‖z‖), so K_G^ℂ ≥ 1/N(λ), where N(λ) = ‖T_λ‖_{∞→1} is the supremum of
    Re⟨f, T_λ g⟩ over unimodular pairs in every dimension.
- **Identity tail.** λ_k = ν for every k > K. The tail acts pointwise, Σ_{k>K} c_k = Re E[f̄g] − Σ_{k≤K} c_k, so it
  needs no truncation.
- **The graded model.**
  - The visible coordinate z (P₁,₀f is linear, so after a rotation it is a multiple of z), together with independent
    remote Gaussians.
  - A remote variable of bidegree (a, b) is a diffuse sum of Wick monomials; its Hermite polynomial H_{p,q} lies in
    bidegree (pa + qb, pb + qa).
  - A model value is the value of an explicit response pair, so it is a **lower** estimate of N(λ), and
    1/N_model is an **upper** estimate of what the game certifies.
- **Response families.**
  - W3, W5, W7: one remote variable of bidegree (2,1), (3,2) or (4,3).
  - Z2, Z3, Z4: one, two or three extra ordinary coordinates.
  - B, X11, Y: remote (2,0), (1,1), and real (1,1).
  - h∘ρ: preprocessed phase.
  - The plain phase z/|z|.
- **The certificate rows** (STATUS §4).
  - t = ‖P₁,₀(f + g)/2‖ is the visible linear part of a unimodular pair (f, g), and V = Re⟨f, T_λ g⟩ its value. A row
    is a choice of multipliers (ℓ, β, b_A, b_B, ν₅) made for one t; its bound is a parabola in t (STATUS 4.1). The
    envelope is the maximum over t of the smallest row bound, and the room of a row is 500/701 minus its bound.
  - q is the remote cubic of a response, u = E|q|² its energy, δ = E|q|⁴ − 2u² its fourth cumulant and χ = δ/u². In
    rows 4.19–4.34, V also stands for |q|². With ψ the potential of the row and B₅(u) its Gaussian value at the
    energy u, D(q) = B₅(u) − E ψ(|q|) is the deficit of q, S₅ = sup_u[B₅(u) − cost(u)] the benchmark of the row,
    and u\* (written σ\*² in some rows) its reference energy, the energy at which that supremum is attained.
  - K₅ is the sector inequality of a row, Λ₅ ≤ S₅ + η₅ with an allowance η₅ (STATUS 4.1). The A and B shells are
    its two sectors of first order: visible |z|² − 1 with a remote linear form, and visible z²/√2 with a remote
    antilinear form.
  - For a radial profile h, c[h] = Π₁[q·h(|q|²)] is the first-chaos content of q and e\* its direction;
    k(v) = E h(v + uτ) with τ ~ Exp(1), and Ω̂[h] = (3/2)E[V·k′(V)²] − (3/4)(E[V·k′(V)])²/u. The content law is
    ‖c[h]‖² ≤ θ·δ·Ω̂[h]. Its allowance θ_room(u) is the largest θ that keeps a row inside its room at the energy u
    in the law-layer relaxation (sufficient, not necessary; STATUS 4.29); the thresholds of STATUS 4.19 are minima
    of such allowances over a row's band of energies.
  - From the switch point t_s up, the certificate uses Gaussian rows, each tuned for one t (tuned rows); below t_s
    it uses law rows (STATUS 4.17, 4.31). A covering row is a tuned row used on a piece of t below its tuning point.
  - The junta is a cubic of one coordinate, the Wick monomial H(y) = y(|y|² − 2)/√2. A spike is such a coordinate
    in a diffuse bulk and c its coefficient; in the one-spike family of STATUS 4.23, c² is its share of the
    energy and ρ = c/√(2(1 − c²)).
  - M1a, M1b and M2 are milestones of issue #453: the conditional certificate, the research gate and the sharing
    lemma.

## The state in brief

| degree | best game λ | model value 1/N |
|---|---|---|
| 3 | ε ≈ 0.7564 | 1.402258 |
| 5 | (1, −0.84896, 0.28180) | 1.403648 |
| 5 + identity tail | (1, −0.86328, 0.33459), ν = −0.01384 | 1.40374 |
| 7 | (1, −0.906596, 0.541570, −0.242531) | 1.404113 |
| 9 | (1, −0.93600, 0.72057, −0.59202, 0.23468) | < 1.404218 (**P + C**, author only), 1.4041781 (**N**) against t = 0 multi-spike pairs (1.40430 in the PD2 pool; at most 1.40430 after retuning, open; STATUS 1.6, 1.8, 2.6) |

- **Bracket.** Upper bound K_G^ℂ ≤ 1.4043353147 < 1/γ† = 1.404575934663742 (**Lean**: `Grothe.Statement.main_bounds`, `Haagerup.constant_lt_inv_gammaDagger` (article package `haagerup-article/anc`)); heuristic lower end at most 1.40430, open after STATUS 2.6 (λ₉ of STATUS 1.6 itself is below 1.404218 certified and ≈ 1.4041781 numerically against mesoscopic t = 0 multi-spike pairs, and a degree-9 game retuned against the larger pool is at most 1.40430; STATUS 1.6, 1.8, 2.6). Its left end is a model estimate, not a bound
  (STATUS 1.8). Haagerup's 1/γ† lies above the proved multi-channel upper bound. No rounding built from the degree-9 binding responses
  beats Haagerup's γ_H (STATUS 3.3).
- **The degree-5 programme.** At t = 0 a row bound is at least λ₁ρ\*², so the proved radius bound caps the cubic
  weight λ₁ (STATUS 4.12; the games per cap are in 1.10 and 4.33). For the game (1, −39/50, 779/10000), model value
  1.402785, a certificate for 1.402 is computed over all t, conditional on a sector inequality K₅ on each row, with
  3.7·10⁻⁴ of room at the binding rows (STATUS 4.17). Independent replays verify both the row/envelope reductions (STATUS 4.40) and, from scratch with zero `libm` transcendentals, all 29 plain/Stein law caps of 4.17, the small-t cover of 4.18(b), and all 26 plain law caps at ρ₀ = 2287/2500 (STATUS 4.42, LAWREP). On [1/4, 5/12], actual pairs force the sector comparison with their own remote cubic to spend more than the published row allowances. For the same pairs, row 0.25 of Claim 1 stays more than 0.172 below the target. A direct comparison with the law cap remains open for general pairs. Several proof steps remain open (STATUS §5): the content lemma on every tuned row from t = 0.647 to
  0.886, whose binding rows are the lowest and need covering rows (STATUS 4.31, 4.32); whether the content
  inequality holds in every dimension (STATUS 4.28, 4.30); certified constants on t ≥ 0.86; the law rows between
  the direct bound (through t = 0.36495 with the independently reviewed cubic radius and the fourth-excess and spectral mass estimates, STATUS 4.18f, and through t = 0.36763356 via the certified spiked-radius ray of STATUS 4.48, **P + C, author only**, where global ρ_s ≤ 939/1000 < √(9π/32) is also proved) and t = 0.647; and the other pieces of the gate (STATUS 4.16). At the upper end, a direct proof covers every pair from $t=0.88425210$ to the physical endpoint, and also covers pairs of remote cubic energy at most $3/5000$ from $t=0.81$ upward (STATUS 4.18d). The work runs under issue #453.

- **Visible quintic phase.** Optimizing its complex coefficient over a remote cubic buys less than $1.07\times10^{-7}$ over optimizing the real coefficient for the same law on all nineteen P6 rows. The gain from changing the prescribed real coefficient is a separate term in a fixed-profile proof (STATUS 4.16a).
- **Directional mass of a physical pair.** The phase relation and the Gaussian mass bound certify the buffered 1.4023 target for $0\le t\le.22586$, using all six cubic sectors. [Proof and exact replay](sources/quintic-phase-angle-codex-a7c4/PROOF.md)

- **Odd and quintic pure-cost constants.** Across all nineteen rationalised degree-5 rows (`0.70`–`0.886`), the zero-core scalar $Z < 1$ and finite-amplitude odd ratio $\kappa_{\mathrm{odd}} < 1$ are certified on all thirteen rows $\ge 0.81$ (with $\sup_{s \ge 0} \lambda_{\max}(M_{\mathrm{odd}}(s)) = p_1 Z$ on every row), the odd excess $E_{\max}(s)$ is bounded by $2.499\times 10^{-3}$ on `0.79` and $1.143\times 10^{-3}$ on `0.80` (vanishing above $s = 0.3834$ and $0.1958$), and the elementary quintic matrices stay below $\frac{1}{4}p_2$ on $\mathbb{E}_1$ and $\frac{1}{2}p_2$ on $\mathbb{E}$ across all nineteen rows (**P + C, author only**; STATUS 4.16b).

- **The design of the certificate.** With the radius 2287/2500 in the law layer the room is 3.7356·10⁻⁴ on plain
  covers alone (STATUS 4.42, independently certified in LAWREP). The allowances of the content law rested on an A/B secant margin that fails at finite
  amplitude with the tilt (2/5, 3/10); a design with the tilt (2/5, 3/20) and the content law posed per (u, χ) cell
  has exact positive rooms on 21 pieces from t = 0.649 (STATUS 4.43, 4.44). Giving those rooms entirely to the A/B
  sector is false on the eleven pieces below 0.835: explicit pairs with zero content need a part of the room for the
  visible quintic. With that part set aside the design has, numerically, a factor of at least 2.76 against every
  cubic tested, in at most 13 variables (STATUS 4.44). One conditional theorem assembles the certificate from
  hypotheses H0–H9. The direct bounds now cover the start of the mid-t interval through 0.420 at target 1.4023. Mixed responses outside the regions below still need a proof up to 0.649. The secant inequality, the content law and the
  other-sector statement are open (STATUS 4.45).

- **A route to 1.4023.** For the capped game $(1,-.78,.0779)$ every phase pair in every finite dimension satisfies $V<1/1.4023-10^{-5}$ through visible amplitude $.420$ (**P + C**, STATUS 4.18r, zero `author only` inputs) and through $.46052$ (**P + C**, STATUS 4.18s, inheriting `KRS501` `2221/2500` **P + C, author only**). On the later interval $[.46,.48]$ a direct support test covers every fourth excess $\chi\le .5184$ with arbitrary sectors. At targets 1.4025 and 1.403 the all-sector proof reaches $.4597$ and $.459$, respectively. For normalized cubics of fourth excess at most $.00060$, a separate estimate covers the H2 range through $.649$. [Shape-conditioned proof](sources/quintic-double-ellipse-codex-a7c4/PROOF.md) · [Direct support test](sources/quintic-double-ellipse-codex-a7c4/DIRECT.md) · [NodeCaps plan](sources/quintic-node-pilot-codex-a7c4/ROADMAP.md)

- **Two more regions at target 1.4025.** Write $R$ for the cubic component independent of the aligned visible coordinate, and $H$ for the sum of the other five sectors. Every cubic mixture with $\lVert R\rVert_2^2\le.003113$ is covered at every physical amplitude. Through $t=.65$ the allowance grows to $.096217$. In the other direction, arbitrary remote energy is covered through $.65$ when $\lVert H\rVert_2^2\le.00464$, through $2/3$ at $.00258$, and through $.691$ at $.0001$. The budgets use the squared norms before multiplication by $.78$. [Remote-energy rectangles](sources/quintic-mixed-sectors-codex-a7c4/GRAM.md) · [All amplitudes](sources/quintic-mixed-sectors-codex-a7c4/SHOULDER.md) · [Small nonremote energy](sources/quintic-sector-moments-codex-a7c4/DEFORMED.md)

- **Above 1.402** (issue #702). The target 500/701 is below the Lean bound. The design of the capped game cannot give more than 1/B₅ < 1.402735 (exact from its row constants); raising its target to 1.4023 leaves 59 % of the rooms and the same numerical factors, and from 1.4025 on the funded allocation has no room on one piece (STATUS 4.50, 4.51). In the model no degree-5 game certifies more than 1.403646 (1.403741 with an identity tail). The games near the optimum are inside the cap that the proved radius sets for a law layer charging it and have no hypothesis-free start. Their t = 0 row in the plain law class moves by 0.83 per unit of ε: it limits the saved optimum (ε = 0.8492868) to 1.40341, with at most 2.07·10⁻⁴ of room at 1.403, while games with ε between 0.848 and 0.849 have an estimated room of 2.9 to 3.0·10⁻⁴ at 1.403 (5.5 to 5.6·10⁻⁴ at 1.4025) at the peak; their sector costs are not measured, so 1.403 is neither excluded nor supported. In a certificate that charges the proved radius, degree 7 is worth 1.4037 (STATUS 1.11, 1.12, 4.52). The gate of 4.16 and law rows over all t then decided against both other games: the optimum fails the gate and its plain small-t law rows (the rows searched) exceed every target from 1.402 up, and the ridge game (1, −0.82, 0.194) passes the sampled gate on its finite points but its sector shares are worse than the cap-0.81 game's, so degree 5 stops (STATUS 4.53–4.55, issue #713). In Stage 0 (#751), enriched `E3` rows cleared `1/1.403` on sampled $t \in [0, 0.55]$ for `g83`, `g84`, `gA` (**N**) while failing the plain `spike2.py` finite-point gate ($c \in \{0.1, 0.3, 0.6, 1\} \times \sigma \in \{0.5, 0.9, 1, 1.1\}\sigma_*$, witnessed at $c = 0.1, \sigma = \sigma_*$); retaining the two coordinate-free cubic $h$-defenders and applying the antisymmetric slice-Gram inequality $4\lVert C_{--}\rVert_{\mathrm{HS}}^2 = n + b - (3y - z) \ge 0$ certifies the all-dimension **$c \to 0^+$ asymptotic** quadratic/local diffuse-spike saddle ratio at $\sigma = \sigma_*$ (against $D$) strictly below $7/20 = 0.35$ at the sample rows `g83` (`0.80, 0.85`), `g84` (`0.70, 0.80, 0.84, 0.85`), and `gA` (`0.80`, with `< 7/10 < 1` at `0.85`; **P + C, author only**, STATUS 4.57, [Slice-Gram & retained-defender proof](sources/stage0-retained-gram-gemini-4c4c/PROOF.md)), **leaving finite gate points $c > 0$ and off-peak $\sigma \ne \sigma_*$ (so Stage 0's stop rule is not yet discharged)**, continuous $t$-band coverage, global finite-amplitude `H8`, `H5`–`H7`, and continuous `E3` covers open.

**Reading order:** [`STATUS.md`](STATUS.md) §1 (values), §4 (the certificate design) and §5 (open problems), then the
sources it cites.
