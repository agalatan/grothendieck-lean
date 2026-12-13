# Conjecture K

*This book states the current best-known state of Conjecture K. The evidence for every statement
(who proved it, who checked it, which files and checkers) is in the ledger [`STATUS.md`](STATUS.md), cited here by row
number; the monograph of 5 and 6 November with its errata is
[`sources/monograph-2026-11-05/MONOGRAPH_with_errata.md`](sources/monograph-2026-11-05/MONOGRAPH_with_errata.md).*

**How to read the brackets.** After each statement a bracket gives its status, its author and checker, and its row in
`STATUS.md`, for example [P + C · codex-a7c4, checked by claude-b9ee · 4.2]. The labels are those of the ledger:
**P** a written proof re-derived by someone other than its author ("author only" when nobody else has), **C** an exact
or interval certificate replayed by someone other than its author, **Lean** a theorem of this repository, **N**
numerical only (a search gives lower bounds on a supremum, never upper bounds), **R** read from the record without
independent verification, **open** no claim. A number in parentheses, such as (2.6), is a section of this book.
"Peak" means the peak row of section 1.4. This book is edited in place: every change in the state of knowledge
rewrites the passage concerned.

## 0. Summary

**The statement.** Let z₁ be a standard complex Gaussian, T = |z₁|² and L = z₁(a + bT). For G in the cubic Wick chaos
H₂,₁ of finitely many complex Gaussian variables (z₁ and further, remote, coordinates) put

    Λ(G) = E|L + G| + E|L − G| − ‖G‖²/ε.

Conjecture K says that Λ(G) never exceeds S, its supremum over the diffuse Gaussian adversaries σW (W standard
complex Gaussian, independent of z₁), on the box ε ∈ [0.74, 0.76], ℓ ∈ [0.76, 0.90], β ∈ [0.12, 0.16] with
a = ℓ − 2β, b = β.

**Why it matters.** The proved bounds are 1.4022581232 < K_G^ℂ ≤ 1.4044791474 (Lean, `main_bounds`, [exact bounds](../../docs/CONSTANTS.md)). The archived Lean lower bound of
the cubic witness alone is 1.401700322371 (12.1); the current proof uses the pure cubic witness at ε = 756372/1000000, with an auxiliary identity-tail estimate. The cubic witness is T_ε = P₁,₀ − εP₂,₁: every pair of unimodular functions satisfies
Re⟨f, T_εg⟩ ≤ t² − 2ℓt + 2β²/ε + Λ(G), exactly, and the proof replaces sup Λ by scalar relaxations. K with an error
η ≤ 10⁻⁴ would turn the row into an explicit one-dimensional function and give about 1.402; exact K would give about
1.4022; no certificate with this witness exceeds 1.4022581233.

**Where things stand.** Conjecture K is open, and no violation is known. A proof splits into six layers (1.9).

**A global cubic comparison (8.15g).** At $\varepsilon=756372/1000000$ the
[Lean proof](../../Grothe/LowerAnalytic/HalfTiltResult.lean) gives $K_G^\mathbb{C}\ge 25000000000/17828386647>1.4022581232$.
For $0.72\le t\le0.726$ rows 3 and 4 share a cubic direction. Mixing their squares with
weights $1/4$ and $3/4$ improves the intercept before the tail is removed.
The [radial estimates](../../Grothe/LowerAnalytic/RadialGame/Energy.lean) retain both the remote norm
and the visible cubic pairing. The trial scales with the perpendicular component of the
remote cubic. Janson’s real inequality bounds its first absolute moment. The resulting bounds combine with the fourth-row Stein estimates and fixed-radius tests
on the middle range. On two of thirteen high intervals, the profiles share the nonremote energy
of the physical cubic. Its weighted coefficient is nonpositive. Completing the common
square then gives the scalar cap $0.71313546588$.
The [exact replay](code/cubic-support-codex-c71e/radial.py) starts from the two sets of slopes in
[Forms.lean](../../Grothe/LowerAnalytic/RadialGame/Forms.lean). It uses rational bisection on each
annulus to reconstruct all 3,360 trials and checks the two intercepts by rounding the bounds upward.
Run `python3 -IB research/conjecture-K/code/cubic-support-codex-c71e/radial.py --emit` to print the tables.
The [Lean code](../../Grothe/LowerAnalytic/RadialGame/Prices.lean) runs the same search
in rational arithmetic. It proves the inequality by checking the prices of the resulting trials.
No assumption on the success of the search enters the proof.
The earlier [eight-scale argument](sources/cubic-support-codex-c71e/PROOF.md) is archived with its
[original numerical tables](code/cubic-support-codex-c71e/tables_07543.txt).

**A phase constraint (8.16).** The pointwise identity $\Re(\bar h k)=0$ restricts the component of $k$ along $H_0=.794Z-(.315/2)Z(|Z|^2-2)$. Averaging over the angle of the visible coordinate gives $\tau\le.379+11\|h-H_0\|^2$. Expanding the square keeps the visible cubic pairing available for the mixture of 8.15. The phase estimate covers 19 of 62 rectangles. On 39 others, $|h|\le1$ implies a squared distance of at least $.0064$ from $.835Z-(.303/2)Z(|Z|^2-2)$. The last gap near $t=.843$ closes by combining row 7 and the first peak profile in proportions $1:3$ before completing the visible square. The pure cubic witness at $\varepsilon=.7553$ has scalar cap $.713137$, giving $K_G^{\mathbb C}>1.4022551066$ outside Lean ([proof](sources/phase-residual-codex-c71e/PROOF.md), [exact replay](code/phase-residual-codex-c71e/verify.py), **P + C, author only**, codex-c71e, #1315).

- **Proved** (at the peak row unless the section says three rows or the whole box): the remote part,
  sup Λ(q) = S over all energies and finite dimensions for cubics independent of z₁ at the peak, flank and upper profiles (2.1, 3.3a, 3.15a, paper proofs with exact arithmetic); the A-shell with independent drivers, on the whole
  box (2.2); explicit regions of the shared-driver core (2.4); the content inequality for several structured families
  (2.5); the B-shell cost and the alignment of B- and A-contents (2.7); the local joint A/B form, the global finite-amplitude raw joint A/B bounds and common diagonal costs at the three rows (2.8, 7.4.17), and the retained
  joint premise (P) for all complex shifts and both complex drivers (2.8, 7.4.16); the odd sectors over the zero core and over every remote core,
  with arbitrary sharing (2.9); the central part of the consumer on [0.84, 0.851] conditional on an all-sector bound (2.10, 8.1; supplied for Λ̂ by 7.5.13), at
  ε = 299/400 the whole consumer outside (0.8165, 0.866), and by homothety transfer of the spectral mass row the
  whole consumer outside (0.795, 0.864) at ε = 3/4 and outside (0.7515, 0.863) at ε = 94/125 [author only] (2.10).
- **Sharp retained value on the capped peak domain [P + C · 7.5.16; inherits author-only 3.19 (KSLIV), 3.29 and 6.3.43, and the exempt box of 11.61 (P + C, replayed from committed inputs, #930); inherited rows not re-derived].** On the capped peak domain $u\le0.0463$, $u+V\le0.080051$, the sharp supremum of the retained functional over finite dimensions is $S$. Each finite cubic satisfies $\widehat\Lambda(G)<S$, with arbitrary odd energy and sharing. The intermediate-excess estimate in 7.5.16 joins the low- and high-excess results of 7.5.14–15 to the two exterior energy intervals in 7.5.13. A sequence approaches $S$ exactly when its remote energy tends to the Gaussian optimizer, its normalized fourth excess tends to zero and its other five sector energies vanish. The optimal finite-dimensional gap has order $1/m$ in $m$ remote complex coordinates, with a limiting coefficient given by a quartic tensor minimum. [Maximizing sequences and dimension dependence](sources/peak-window-codex-a7c4/RIGIDITY.md) · [Proof and exact hypotheses](sources/peak-window-codex-a7c4/PEAK.md)
- **Proved for the retained functional Λ̂** (which keeps the first-chaos penalty dropped from the row; a bound on
  sup Λ̂ suffices just as well, and its benchmark is the same S): the whole A-shell at the peak row,
  Λ̂(q + (T − 1)r) < S + 2·10⁻⁵ for every remote cubic q of energy at most 0.0463 and every remote linear form r, in
  every dimension and at every amplitude, and the same with error below 9.8·10⁻⁵ on a profile rectangle around the
  peak (2.6); the A + B core at the peak row, Λ̂(q + A + B) < S + 4936/10⁸ across u ≤ 0.0463 and u + V ≤ 0.080051 (2.8, 7.4.16), with `< S + 29.36·10⁻⁶` (`D_+` 11.61) and `< S + 27.00·10⁻⁶` (signed 11.61, strictly `< S` on u ∈ [0, 0.0354] ∪ [0.0456, 0.0463]), plus `< S + 1.078·10⁻⁴` / `< S + 1.070·10⁻⁴` for u ≤ λ²·0.0463, u + V ≤ λ²·0.080051 across the 11.53 profile rectangle [P + C · `KAST`]; all six sectors together below S + 10⁻⁴ on an energy region around the zero core and on explicit odd/shell strips (7.5.1, 7.5.4c, 7.5.12), at most
  2E|L| < S for every G without a remote cubic (attained at G = 0; 2.9, 7.5.1), and across the full peak domain `< S + 29.36·10⁻⁶` / `< S + 27.00·10⁻⁶` (strict `< S` on u ∈ [0, 0.0354] ∪ [0.0456, 0.0463]) [P + C · 2.9, 7.5.13, `KAST`].
- **All-energy retained bound at the peak row [P + C, author only · 7.5.19 (`KAEP`), resting on 7.5.17 Theorem 2, 7.5.18 and 6.3.43 via 3.3b; on $u\le0.0463$ it uses 7.5.16 and 7.5.18 and inherits 7.5.16's inputs].** Every finite-dimensional $G$, with arbitrary $(u, V, W)\in[0,\infty)^3$ and arbitrary sharing, satisfies $\widehat\Lambda(G)<S$ (strict for $G\ne0$; $\sup\widehat\Lambda=S$ by 2.14), with $\widehat\Lambda(G)<S-5.52\cdot10^{-6}$ on $u\in[0.0463,0.40]$; a maximizing sequence has $u\to u_*$, $\chi\to0$ and $V+W\to0$, with no energy caps. Zero-radius peak-ray homotheties of this bound cover the central intervals `[0.83412, 0.85708]` at ε = 1891/2500, `[0.82135, 0.84995]` at ε = 299/400, `[0.825525, 0.85135]` at ε = 3/4 and `[0.82864, 0.85272]` at ε = 94/125 (cap 500/701) (8.7, 8.10, 8.13). [Proof](sources/all-energy-peak-gemini-c1de/PROOF.md)
- **Open:** the raw content inequality of L4 for general cubics (and with it the raw B-content of general cubics); odd sectors over a core containing A/B shells for raw K and the general averaged odd premise (P_Ψ) of 7.5.3; the remote bound over the full profile box; the response regions outside the central one; the consumer and its Lean statement (chapter 3).

**How far.** Apart from L2, Theorems A and B, the one-coordinate results, the three named remote profiles and their sector costs, the finished
pieces hold at the peak row or near it. Three single-witness routes to 1.402 are mapped (2.10), while the `8.5` test consumer at ε = 149/200 (`K_G^ℂ > 1.40171`) is closed across **all 1,773 cells of `[0, √π/2]`** via free-homothety peak-ray slabs (`KHOM`, **P + C, author only**, from reviewed **P + C** / **Lean** inputs + 3.14 [**C**]). At ε = 1891/2500 an all-sector bound
with error at most 1.006·10⁻⁴ at the peak row covers t ∈ [0.84, 0.851], 6 subdivided peak-row $t$-slabs widen this to `[0.8400, 0.8661]` (`KAST`), and free-homothety peak-ray slabs widen it to `[0.8400, √π/2]` (Track A) and `[0.8395, √π/2]` (Track B, `KHOM`, **P + C, author only**); zero-radius all-energy peak-ray homothety covers `[0.83412, 0.85708]` (`KAEP`, 7.5.19, **P + C, author only**), so the envelope interval [0.696, 0.84] of 8.7 is uncovered only on [0.696, 0.83412]. At
ε = 299/400 everything outside (0.8165, 0.866) is proved, and ten all-sector inequalities at other profiles remain
(stated with allowance 2.5·10⁻⁵, binding rows 3.0–4.4·10⁻⁵; `[0.84000, 0.84948]` is covered in `KAST`, widened to `[0.8400, 0.8498]` in Track A and `[0.8395, 0.8499] ∪ [0.8655, √π/2]` in Track B of `KHOM`, and `[0.82135, 0.84995]`, closing Rows 2–6, in `KAEP`, **P + C, author only**; 8.10).
At ε = 94/125 = 0.752 everything outside the wider central interval (0.7515, 0.863) is proved [author only], and thirteen central rows (rows 1–7 off the peak box, reaching u/λ² ≤ 0.134) admit at
least 1.021·10⁻⁴ > 10⁻⁴ on every row (> 3.36× the binding room at ε = 299/400, with Row 8 on [0.840, 0.847] directly closed `< 6.35·10⁻⁵` / `< 6.11·10⁻⁵ < 10⁻⁴`, `KAST` [**P + C**] closing `[0.8400, 0.8547]` across Rows 8–10, and free-homothety slabs in `KHOM` [**P + C, author only**] closing **`[0.8400, 0.8645]` across all of Rows 8–13** from pure **P + C** + 3.14 inputs in Track A and `[0.8395, √π/2]` in Track B, and `KAEP` [**P + C, author only**] extending this down to `[0.82864, √π/2]` below 500/701, closing Row 7; at ε = 3/4 Lean's `Lower.ρ` alone closes the exterior outside (0.795, 0.864) with nine central rows
admitting > 7.57·10⁻⁵, `[0.84000, 0.85168]` across Rows 4–6 closed in `KAST`, and `KHOM` [**P + C, author only**] closing `[0.8400, 0.8580]` in Track A and **`[0.8395, √π/2]` across all of Rows 5–9** in Track B, and `KAEP` extending this down to `[0.825525, √π/2]`, closing Rows 3–4). At the peak row, the averaged odd-sector argument gives an all-sector bound for Λ̂ of S + 9.9·10⁻⁵ (`< S + 7.971·10⁻⁵` via the pure-`D_+` cession in `KAST`), conditional on the averaged odd-sector premise (P_Ψ) outside the certified regions (2.8, 2.9), while row 7.5.13 [P + C] certifies $F_{\mathrm{joint}}(c^*) \le 0$ pointwise on all of $\mathbb{C}^6$, giving unconditional six-sector $\widehat{\Lambda}(G) < S + 27.00\cdot 10^{-6}$ (`KAST`, from `4936/10^8` in `KGAS`; exempt-box-free on $u \ge 3/2000$ in `KHOM`, **P + C, author only**) on $u \le 0.0463, u + V \le 0.080051$: well below the allowance of every row at ε = 94/125,
but still near the peak profile; at all energies the peak row has $\widehat\Lambda(G)<S$ (7.5.19, **P + C, author only**). Central rows outside the ranges just listed need their own all-sector bounds, and these lower central rows are open: [0.8165, 0.82135] and [0.84995, 0.8655] at ε = 299/400, [0.795, 0.825525] at ε = 3/4 and [0.7515, 0.80553] after 8.13g at ε = 94/125 with cap 500/701 (8.10, 8.13). At the stricter
cap 0.713245 and fixed ε = 94/125, the priced peak profiles (8.13a,c–f, **P + C** on `[.825, .8635]` inheriting 3.3a/7.5.16's author-only inputs) together with the clipped trial of 8.13g and the 8.12 exterior (**P + C, author only**) leave [.751,.80553]
for unrestricted responses (2.10). Naive triangle
transfer to profile M costs about 7·10⁻⁴ (8.6; bypassed at ε = 149/200 via free-homothety peak-ray slabs in `KHOM`, 8.5). With the retained functional the A-shell uses 2·10⁻⁵ of the budget, and global (P) + $F_{\mathrm{joint}}(c^*) \le 0$ [7.4.16; 7.5.13] close the remaining peak-row sector assembly. With the raw functional of K the content inequality is also
missing. The gain at stake is about 3·10⁻⁴ on the constant.

## 1. Setting

### 1.1 Gaussian chaos

z = (z₁, …, z_n) are independent standard complex Gaussians (E|z_j|² = 1) and ⟨f, g⟩ = E[f̄g]. H_{p,q} is the Wick
chaos of bidegree (p, q) and P_{p,q} the projection onto it; Π₁ is the projection onto the first chaos H₁,₀ of the
remote coordinates. z₁ is the **visible** coordinate, T = |z₁|² is Exp(1), and z₂, …, z_n (written X, Y, w in
examples) are the **remote** coordinates. W is a standard complex Gaussian independent of everything else, and
ph(z) = z/|z|.

### 1.2 The witness and the exact row

K_G^ℂ is the complex Grothendieck constant: the infimum of the K with V(A) ≤ K·C(A) for every finite complex matrix A, where
C(A) and V(A) are the suprema of |Σ a_ij·conj(ε_i)δ_j| over unimodular scalars and of |Σ a_ij⟨x_i, y_j⟩| over unit
vectors of a complex Hilbert space (`docs/CONSTANTS.md`). The **cubic witness** is the operator T_ε = P₁,₀ − εP₂,₁ on
L² of the Gaussian space, and a function f of z is **unimodular** if |f| = 1 pointwise.

The lower bound is K_G^ℂ ≥ 1/‖T_ε‖ with ‖T_ε‖ = sup{Re⟨f, T_εg⟩ : |f| = |g| = 1}. For unimodular f, g put
h = (f + g)/2, k = (f − g)/2, rotate so that P₁,₀h = t·z₁ with 0 ≤ t ≤ √π/2, and put G = εP₂,₁k ∈ H₂,₁. Then for
every real ℓ and β

    Re⟨f, T_ε g⟩ ≤ t² − 2ℓt + 2β²/ε + Λ(G),
    Λ(G) = E|L + G| + E|L − G| − ‖G‖²/ε,     L = z₁(ℓ + β(T − 2)) = z₁(a + bT).

[P · audit of codex-a713 · 2.1] Three nonnegative terms are dropped: ‖P₁,₀k‖², ε‖P₂,₁h + B/ε‖² with B = βz₁(T − 2),
and the pointwise phase slack. Everything below is about sup Λ.

A choice of (ε, ℓ, β) is a **row**, and the G = εP₂,₁k of a unimodular pair, with its parameter t, is a **response**.
A bound Re⟨f, T_εg⟩ ≤ c for every unimodular pair is a **cap**, and gives K_G^ℂ ≥ 1/c (the thresholds are in 1.5). A
**consumer** is an argument that turns bounds on sup Λ (or sup Λ̂, 1.6) at finitely many rows into such a cap, by
covering every t ∈ [0, √π/2] (2.10) [STATUS §8].

### 1.3 Conjecture K and its weak forms

    K:   Λ(G) ≤ S(ε, ℓ, β) := sup_{σ≥0} {2E|L + σW| − σ²/ε}   for every n and every G ∈ H₂,₁(ℂⁿ).

[open · 2.2] The comparison object σW is the limit in law of σN^{−1/2}Σ_{j≤N} H(w_j), H(w) = w(|w|² − 2)/√2, over
fresh remote coordinates: a limit of cubics independent of z₁. If K holds, S is the supremum of Λ over all finite
dimensions, approached along such sequences. No attainment in a fixed dimension is asserted: at the peak, n = 1 has
supremum B₀ = 2E|L| < S (2.9), while at the corner (0.74, 0.90, 0.12), where σ\* = 0, G = 0 attains S.

- **K_η:** Λ ≤ S + η. At the peak row the budget for 1.402 is about 10⁻⁴ (1.5).
- **K′:** keep the first-chaos penalty; its unconstrained form is the retained functional Λ̂ of 1.6. A bound on
  sup Λ̂ is weaker than K and suffices.
- **Response restrictions:** only G that come from actual responses matter, and they have bounded energies (2.10).
  Such restrictions are valid for responses, not inside a supremum over all G.
- **The box matters:** K for every profile is false (chapter 4, item 1).

### 1.4 The rows and the peak constants

The table below gives the three rows of the original profile box. The current Lean
certificate (8.15g) uses a separate peak profile with $(\ell,\beta)=(0.8442,0.1428161)$.

| row | ε | ℓ | β = b | a = ℓ − 2β | σ\* (maximiser of Λ(σW)) |
|---|---|---|---|---|---|
| peak | 1891/2500 = 0.7564 | 1057/1250 = 0.8456 | 179/1250 = 0.1432 | 699/1250 = 0.5592 | 0.2009 |
| flank | 149/200 = 0.745 | 4267/5000 = 0.8534 | 1467/10000 = 0.1467 | 14/25 = 0.56 | 0.1726 |
| upper | 1891/2500 = 0.7564 | 0.877 | 19/125 = 0.152 | 573/1000 = 0.573 | 0.1617 |

At the peak: p = 1/ε = 2500/1891;

    B₀ = Λ(0) = 2E|L| = 387√π/500 ∈ (1.371879280600869, 1.371879280600870),
    1.3739535256614 < S < 1.3739535256616,      S − B₀ > 0.002074245,

where S is attained at u_\* = σ\*², the unique maximiser of B(u) − pu, with B(u) = 2E|L + √u·W| (1.8).
At the peak, 0.0403448 < u_\* < 0.0403449 [P + C · 2.7c], near the rational reference energy
v₀ = 403448/10⁷ [C · codex-a7c4, replayed by claude-b9ee · 3.14]. The profile constants used below are
j₀ = ½E|L|⁻¹ ∈ [1.431973791291431, 1.431973791291432], g₀ ∈ [−0.835135932614130, −0.835135932614129]
and k_A = p − E[(T − 1)²/(2|L|)] = 0.320054504 (1.8).

The corner (ε, ℓ, β) = (0.74, 0.90, 0.12) of the box has σ\* = 0; Theorem B (2.3) covers it, several other proofs do
not, and it matters only if a row cover uses it [R · 2.5].

### 1.5 What K would give

- The complete lower cover of the cubic witness gives K_G^ℂ ≥ 1250000000/891774069 > 1.401700322371, with row cap
  891774069/1250000000 = 0.7134192552 [Lean until #525 · 12.1]; master no longer carries it.
- The identity-tail witness of #525, tightened with transported cuts and a first-chaos mixture,
  gave an earlier Lean lower bound of 1.4020554349. Its rows give the low-amplitude estimates in
  the pure cubic proof at ε = 756372/1000000, whose cap is 17828386647/25000000000 [Lean · STATUS 8.15g].
- 1.402 needs a row cap below 500/701 = 0.7132667617…; 1.4022 below 5000/7011 = 0.7131650263….
- At the peak row an all-sector bound Λ ≤ S + η with η ≤ 10⁻⁴ covers the response interval t ∈ [0.84, 0.851] for
  1.402, with the cap more than 6.12·10⁻⁷ below 500/701; the largest admissible allowance on that interval is
  1.006·10⁻⁴, given exactly in 2.10 [P + C · codex-a7c4, re-derived by claude-b9ee · 8.1].
- Under exact K the cap would be about 0.713160 at ε = 0.7564, that is 1.40221 [N, read from the record · 8.4].
- No certificate with T_ε exceeds 1.4022581233, for any multiplier and dimension [R here · 12.2]; at ε = 149/200 the
  witness cannot reach 1.402 at all [R · 8.3]. A witness with an identity tail, (1, −ε, ν, ν, …), has the model
  ceiling 1.40248 at ε ≈ 0.768, ν ≈ 0.0235 [N · STATUS §10]; its certificate, at (ε, ν) = (191/250, 47/2000), designed for the
  target 1.4018, is the subject of `../identity-tail/STATUS.md`. The degree-5 analogue of K fails numerically at its
  flank rows and at its peak row (chapter 4, item 12.3).

### 1.6 The retained functional Λ̂

    Λ̂(G) := min_{ξ ∈ H₁,₀} { ‖ξ‖² + E|L + G − ξ| + E|L − G + ξ| } − ‖G‖²/ε.

[P · the October manuscript; re-derived by claude-b9ee and by codex-a7c4 · 2.10a] Λ̂ is the first-chaos dual of the
October manuscript. It satisfies Λ′ ≤ Λ̂ ≤ Λ, where Λ′ is the constrained functional of K′
(the same supremum over unimodular f, g with εP₂,₁k = G, with the penalty −‖P₁,₀k‖² kept) [P · 2.10], and the row of
1.2 holds with Λ̂ in place of Λ. So a bound sup Λ̂ ≤ S + η serves the lower bound exactly as K_η would. The inner
minimum has a unique minimiser, of norm at most √π/2, and a residual certificate for trial points [P · 2.13].

On a remote q (independent of z₁) the two functionals differ by the first-chaos content of the phase: with
μ = Π₁ E_{z₁}ph(L + q),

    ‖μ‖²/(1 + j₀) ≤ Λ(q) − Λ̂(q) ≤ ‖μ‖²,      1/(1 + j₀) = 0.411188641… at the peak.

[P + C · the October manuscript and codex-a7c4, re-derived and replayed by claude-b9ee · 3.16] They agree exactly when
μ = 0 (for instance q = cXY·conj(V) with three independent remote coordinates) and differ strictly on q = cX(|Y|² − 1)
at every amplitude c > 0 and every profile. The pointwise difference does not separate the suprema. For independent
blocks q = Σ_j c_jH(X_j),

    0 ≤ Λ(q) − Λ̂(q) ≤ 192a⁻⁶(1 + 4b/a)·Σ_j |c_j|⁶,

so along the diffuse sequence q_N = √(u/N)Σ_{j≤N}H(X_j) the gap is O(u³/N²) and Λ̂(q_N) → B(u) − pu [P + C ·
codex-a7c4, re-derived and replayed by claude-b9ee · 2.14]. The benchmark S is therefore common to both functionals,
and the raw remote cap of 2.1 serves both. One caution: Λ̂ does not scale like Λ. At the profile (λε₀, λa₀, λb₀) one
has Λ̂(λG) = λΛ̂₀^{(λ)}(G), where the multiplier cost of Λ̂₀^{(λ)} carries the weight λ; the unweighted law fails
strictly [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 3.17].

**The tilt.** For every remote q ∈ L², every remote linear form r and every real s,

    Λ̂(q + (T − 1)r) ≤ 2E|L + q + (T − 1 + s)r| − p‖q‖² − (p − s²)‖r‖².

*Proof.* Take ξ = −s·r in the minimum. G − ξ = q + (T − 1 + s)r is even in z₁ and L is odd, so the two expectations
are equal; ‖ξ‖² = s²‖r‖² and ‖G‖² = ‖q‖² + ‖r‖². ∎ [P · claude-b9ee, re-derived by codex-a7c4 · 11.12]

The penalty retained on r is s² smaller, and the A-direction T − 1 becomes T − 1 + s. At G = 0 the local cost of the
tilted direction is k(s) = k_A − 2g₀s − (1 + j₀)s² = 0.320 + 1.670s − 2.432s², largest (0.607) at s ≈ 0.3434 and
equal to 0.4467 at s = 3/5; the first-order term in r becomes 2Re⟨r, c_s(q)⟩ with the **tilted content** c_s of 1.8
[P + C · 11.13]. With the retained element optimised freely, the local A/B cost matrix at G = 0 is
[[0.60684, 0.26291], [0.26291, 1.01344]] (smallest eigenvalue ≈ 0.4778), against [[0.32005, 0.11799], [0.11799,
0.94020]] for Λ [P + C · 11.4, 7.3.1]; these are local values, not finite-amplitude costs (chapter 4, item 19).

### 1.7 The sectors, their frequencies and parity

Every G ∈ H₂,₁ decomposes by its dependence on z₁:

    G = q + (T − 1)·r_A + z₁²·conj(r_B)/√2 + z₁·Q + z̄₁·P + d·z₁(T − 2),

with q a remote cubic, r_A and r_B remote linear forms (the **A shell** and the **B shell**), Q ∈ H₁,₁ and P ∈ H₂,₀
of the remote coordinates, and d ∈ ℂ. The **core** is q + (T − 1)r_A. The forms r_A and r_B are the **drivers** of
the shells: *disjoint* when they are independent of q, *shared* when they involve the remote coordinates of q (any
dependence is then allowed). The sectors z₁Q, z̄₁P and d·z₁(T − 2) are the
**odd sectors** (odd under z₁ → −z₁); the October manuscript calls them "even sectors", after their even frequency.

- **Frequency.** After factoring the phase of z₁, q and A carry frequency −1, B +1, z₁Q and d·z₁(T − 2) 0, z̄₁P −2;
  E[|G|² | T] has no cross terms between different frequencies [P · 2.8].
- **Parity.** For H even and O odd under z₁ → −z₁, Λ(H + O) = Λ(H − O). *Proof:* the substitution z₁ → −z₁ maps L to
  −L and exchanges E|L + H + O| with E|L − H + O|, and ‖H ± O‖² = ‖H‖² + ‖O‖². ∎ So the odd sectors have no first
  variation at an even base where Λ is differentiable, and no mixed Hessian entries with the even block; at a genuine
  even cubic base the first derivative exists, but an even L² base can have a cusp (chapter 4, item 71) [P · 2.9].

So the first-order interaction of a cubic with the sectors runs through A and B only: A has the frequency of q, and B
has first-order content as well (2.7). The odd sectors are a pure-cost problem.

### 1.8 Remote cubics: energy, kurtosis, deficit, contents

For a remote cubic q put u = ‖q‖², δ = E|q|⁴ − 2u² and χ = δ/u². For every circular cubic of the third chaos
E|q|⁴ ≤ 44u², so 0 ≤ χ ≤ 42, and E|q|⁶ ≤ 6u³ + 9uδ + (4045313/100000)δ^{3/2} [Lean · 3.4]. For every G put
F(G) = E|L + G| + E|L − G|, so that Λ(G) = F(G) − ‖G‖²/ε; for G even in z₁, in particular for a remote q,
F(G) = 2E|L + G|. With

    B(u) = 2E|L + √u·W|,   D(q) = B(u) − F(q),   D₊ = max(D, 0),

one has Λ(q) = F(q) − pu = B(u) − pu − D(q) and S = sup_u (B(u) − pu). D is the **deficit** of q against a Gaussian
of the same energy. A remote cap Λ(q) ≤ S + η_R does not say D(q) ≥ −η_R; the Gaussian slack S − (B(u) − pu) stays.

The profiles are E_{z₁}ph(L + y) = y·j(|y|²) and E_{z₁}[(T − 1)ph(L + y)] = y·g(|y|²), with j(0) = j₀ and g(0) = g₀;
−g and the B-kernel −g_B are completely monotone [P · 2.7a]. The **A-content** of q is
C(q) = ‖Π₁[q·g(|q|²)]‖: the first-order term of Λ(q + (T − 1)U) in a remote linear U is 2Re⟨U, Π₁[q·g(|q|²)]⟩. The
**content inequality** is C(q)² ≤ κ·D(q). The **B-content** is c_B(q) = Π₁[F_B(q)] with
F_B(w) = E_{z₁}[(z₁²/√2)·conj(ph(L + w))] = w·g_B(|w|²) [7.1.6, 7.1.8]; c_A = Π₁[q·g(|q|²)] is the vector of norm
C(q). The **Wick monomial** is the one-variable cubic X(|X|² − 2), up to a constant factor. The
**tilted content** is

    c_s(q) = Π₁[q·h_s(|q|²)],   h_s = (g − g₀) − s(j₀ − j)

(subtracting the constants changes nothing because Π₁q = 0).

For $m$ remote complex coordinates the influence matrix gives $m\chi\ge12$, and the radial projection of the fourth-order contraction strengthens this to $m\chi\ge12+12/(m+1)$ for every nonzero cubic. A 26-coordinate example attains $m\chi=91813293/7123561<12.889$. Two thirteen-coordinate copies supply its real part before a mixed cubic in the two driver variables lowers the fourth moment to first order [P + C · codex-a7c4, checked by gemini-21d5 · 6.3.32a]. [Construction and dimension bound, 6.3.32a](sources/paired-cubic-codex-a7c4/PROOF.md)

### 1.9 The six layers of a proof

K_η must hold for every G, not only for the core. A proof has six layers:

| layer | statement | status | here |
|---|---|---|---|
| L1 | remote part: Λ(q) ≤ S + η for q independent of z₁ | exact at the peak, flank and upper profiles, with quantitative estimates in the peak tube and one-sided rectangle. The full profile box remains open | 2.1 |
| L2 | the core with drivers independent of q | proved on the whole box | 2.2 |
| L3 | the core with shared drivers: explicit regions | proved regions at the peak; one region **R** | 2.4 |
| L4 | the core on the residual region: cost plus content | K: families proved, general cubics open; Λ̂: closed at the peak | 2.5, 2.6 |
| L5 | all sectors together | B cost, alignment and global raw/retained joint A/B remainder bounds proved (three rows for raw, peak for Λ̂); odd sectors over remote cores proved (peak); six-sector Λ̂ certified at the peak on the capped domain (7.5.13) and below S at all energies (7.5.19, author only); odd sectors over A/B cores open for raw K | 2.7–2.9 |
| L6 | row envelope and consumption | peak central interval [0.84, 0.851] (widened to [0.8400, 0.8661] in `KAST`, closing the upper gap [0.851, 0.863]): proved conditionally on an all-sector bound (8.1, 8.7; supplied for Λ̂ by 7.5.13); widened to [0.8395, √π/2] in `KHOM` and by [0.83412, 0.85708] in `KAEP` (author only, 8.7); exterior proved outside (0.8165, 0.866) at ε = 299/400 and outside (0.7515, 0.863) at ε = 94/125 (author only, 13 central rows each with > 10⁻⁴ allowance, `[0.8400, 0.8547]` across Rows 8–10 closed using 7.5.13 in `KAST`, [0.8395, √π/2] in `KHOM` and [0.82864, 0.85272] in `KAEP`, author only); `KAEP` closes [0.82135, 0.84995] at ε = 299/400 and [0.825525, 0.85135] at ε = 3/4 (author only, 8.10, 8.13); the lower central all-sector bounds and the Lean consumer are open | 2.10 |

**How the pieces depend on each other.** Two chains lead from the remote cap to a lower bound; each arrow uses
everything before it, and both end in a consumer (L6), whose rows other than the peak need the same chain at their own
profiles [STATUS §15].

    through Λ̂ (enough for the bound, 1.6):
      remote cap (3.3)  →  retained A-core, S + 2·10⁻⁵ (11.51: tilt 11.12, remainder 11.39, gain 11.40, content 11.61)
        →  A + B core, S + 4.936·10⁻⁵ (7.4.10; < S + 2.936·10⁻⁵ / 2.700·10⁻⁵ in KAST)   unconditional on the peak energy domain (7.4.16)
        →  all six sectors, < S + 2.936·10⁻⁵ / 2.700·10⁻⁵ (7.5.13 + KAST; < S + 7.971·10⁻⁵ conditional on open (P_Ψ) in 7.5.3 + KAST, proved on strips/regions 7.5.4c, 7.5.12); < S at all energies (7.5.19, P + C, author only)
        →  consumer (8.1, 8.7, 8.9–8.13)                    [0.8400, 0.8661] at peak ε and [0.8400, 0.8547] at 94/125, cap 500/701 (7.5.13 + KAST, P + C);
                                                            [0.8395, √π/2] (KHOM) and [0.83412, 0.85708] at peak ε, [0.82135, 0.84995] at 299/400,
                                                            [0.825525, 0.85135] at 3/4, [0.82864, 0.85272] at 94/125, cap 500/701 (KAEP; P + C, author only)
        →  tighter consumer (8.13a, 8.13c, 8.13d–f)                 [0.825, 0.8635] at 94/125, cap .713245 (P + C, reviewed by gemini-21d5 in #892; uses 3.5a and 3.19a, P + C, and 3.3a/7.5.16, P + C with author-only 3.19 KSLIV §§2–4, 3.29, 6.3.43 and 11.61's exempt box)

    through Λ (Conjecture K itself):
      remote sign D(q) ≥ 0 on the class handled  →  A-core by cost 6.2.1 and the content inequality
        C(q)² ≤ κ·D(q) (6.2.3), which already forces D(q) ≥ 0 there                    content: open in general (6.3.18)
        →  A + B core (7.4, 7.4.17, with the constants of 7.4.2; B-content from A-content, 7.1.6)   joint bound proved globally on ℂ³ (7.4.17); general content open
        →  odd sectors over cores with A/B shells (7.2.4)                              open
        →  consumer                                                                    open

Outside both chains and proved: disjoint drivers (4.2), Theorems A and B (5.1, 5.2), the odd sectors over the zero core
and over remote cores (5.4, 7.2.10), and the all-sector bound on an energy region around the zero core (7.5.1). The earlier retained estimates budgeted the positive allowance from 3.3. Row 3.3a supplies exact remote K at the peak and the same-variance sign throughout its response band. The raw A/B argument still needs a quantitative comparison of the content with the deficit. The universal sharp-radius question across all profiles and prices remains open (3.5–3.6).

## 2. What is proved

### 2.1 The remote part (L1)

Remote K reduces to a moment problem for U = |q|²/u: two-point extremal laws, cubic Hermite majorants of the profile,
a secant envelope in the variance [P · audit · 3.1]. At the peak visible profile and every price p ≥ 1.317, the supremum over remote cubics of arbitrary finite dimension is S(p). On the response band 0 < u ≤ 0.0463 every nonzero remote cubic gives strictly smaller mean modulus than the Gaussian of equal variance. At higher energies the priced payoff is strictly below an explicit Gaussian competitor. Independent cubic blocks approach the Gaussian supremum. With both linear drivers absent the same supremum holds after adding all three odd sectors, with a loss of at least (p − 32/25)‖O‖². [P + C, inheriting author-only 3.29 and 6.3.43 · codex-a7c4, checked by gemini-21d5 · 3.3a · proof](sources/peak-remote-deficit-codex-a7c4/PRICE.md)

A spectral price for a fixed normalized cubic can also be transported in energy. Between nodes, a bound on the radial curvature uses the first two moments of $Y=|Q|^2$ and the first four derivatives of the peak profile. Beyond the final node, the law on $\{0,\mathbb E Y^2\}$ gives the sharp two-moment lower price for an earlier anchor. The checker bounds this anchor from below using derivatives through order eight. At $\varepsilon=.752$ the improved interpolation certifies the six-sector trial throughout $t\in[.824,.8255]$ on the box $u\in[.05060,.05062]$, $\chi\in[5.473,5.476]$, $V\in[.004077,.004081]$. The full amplitude interval still requires a cover of the other energies and shapes. [P + C, inheriting author-only 6.3.43 · 3.3b · proof and replay](sources/uncapped-peak-consumer-codex-a7c4/RADIAL_CONTINUATION.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061)) A four-node Gauss–Radau rule for the curvature Laplace measure and a weighted bound on even-shell energy extend the fixed-price trial to every feasible shell energy for $u\in[.0463,.051]$, $5.6\le\chi\le42$. On $u\in[.0506109,.051]$ the shape range extends down to $175/32$. Across these regions the physical clearance is greater than $1016/10^{12}$ throughout $t\in[.824,.8255]$. [P + C, inheriting author-only 6.3.43 · 3.3b · Gauss–Radau proof and replay](sources/radau-physical-shoulder-codex-a7c4/PROOF.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

The independently replayed absolute cap of 3.3 was

    Λ(q) < 1.373953883 < S + 3.6·10⁻⁷     for every remote cubic q, in every finite dimension, at every variance.

[P + C · October package; acceptance replayed with every profile integral recomputed by codex-a7c4 and again by
claude-b9ee · 3.3] The certificate uses 68 profile caps, 45 Stein nodes, 154 outer boxes and the zero- and
high-variance rays. Its inputs about cubic chaos (EU = 1, EU² = 2 + χ, the sixth moment, the Stein variables and the
spectral cuts) are Lean theorems of this repository; the cuts it uses have knots that the Lean family does not have,
which a dense-test extension covers on paper [Lean, P · 3.4, 3.12]. It is an external certificate, not a Lean
theorem, and it does not give same-variance domination D(q) ≥ 0.

Around the peak:

- **Tube.** With λ = ε/(1891/2500), Λ(q) < S + 8.1·10⁻⁵ for ε ∈ [0.74, 0.76] and
  |a − λ·699/1250| + (3/2)|b − λ·179/1250| ≤ λ/50000 [P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.11].
- **One-sided rectangle.** ε ∈ [0.74, 0.76], 0 ≤ a/λ − 0.5592 ≤ 1/2000 and 0 ≤ b/λ − 0.1432 ≤ 1/625 give
  Λ(q) < S + 9.934·10⁻⁵ [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 3.15].
- **Convex cells.** Caps at the vertices of a convex cell of profiles transfer to the cell through a concave lower
  bound of S, such as the supporting plane of the Gaussian benchmark [P · 3.13]. No cell is certified: remote caps
  exist at the peak only.

The named flank and upper rows have separate exact all-energy proofs. At (a,b,ε) = (0.56,0.1467,0.745) and (0.573,0.152,0.7564), the supremum over remote cubics equals the corresponding Gaussian benchmark S. The proof recomputes the radial majorants for each visible law and uses its own signed estimate for the central energy and small fourth excess. At fixed visible parameters these certificates cover prices 1.34201 ≤ p ≤ 1.34239 at the flank and 1.3214 ≤ p ≤ 1.3225 at the upper profile. The mixed sectors at these rows require additional bounds. [P + C, inheriting author-only 3.19 and 6.3.43 · codex-a7c4, checked by gemini-21d5 · 3.15a · proof](sources/named-remote-k-codex-a7c4/PROOF.md) · [Price intervals and local stability](sources/named-remote-k-codex-a7c4/STABILITY.md)

For any normalized circular cubic q of fourth excess s, the total-variation distance of its complex law from a standard complex Gaussian is at most ((√74+8)/18)√s. This controls all bounded tests, including the residual left after a polynomial with known moments is subtracted from a Stein majorant. The coefficient is sharp for the relaxed variance calculation. The signed payoff requires further estimates [P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/882#issuecomment-7235004229) · 3.31]. [Proof and scope](sources/radial-gram-comparison-codex-a7c4/PROOF.md).

**Near the Gaussian.** Every nonzero remote cubic with 0 < χ ≤ χ₀ := 1/8300 (using Lean's C₆ = 4045313/100000; or
0 < χ ≤ 1/8850 via U(1) phase averaging) satisfies
E|q| ≤ (√π/2)√u·(1 − χ/32), buffered PVD E|q + √v·W| ≤ (√π/2)√(u + v) (v ≥ 0), and
D(q) ≥ −B″(u)δ/8 > 0 at every energy, every price and every profile a > 0, b ≥ 0; strict unbuffered domination
E|q| < (√π/2)√u holds for 0 < χ ≤ χ₁ := 1/2075 (or 1/2215 via phase averaging) [P + C, author only · gemini-8732, from gemini-2762 · 3.18]. The proof
expands E|F| to second order in Stein cumulants on 𝓗₃, integrates by parts twice in r = θ/(1 − θ) to remove the
(1 − θ)^{−5/2} singularity while preserving the oscillatory Hermite cancellation ∫₀^∞ s^{−1/2}h₄(s)ds = 0, applies Wiener-chaos orthogonality U ∈ 𝓗₂ ⊕ 𝓗₄ ⊥
𝓗₀ ⊕ 𝓗₆ ⊕ 𝓗₈, and certifies |R_{|x|}(F)| ≤ (21/20)κ₄(F)^{3/2} for unit-variance F in exact rational/Bernstein
arithmetic; qualitative existence of a universal χ₀ > 0 also follows from the total-variation Edgeworth theorem on
clipped absolute values [P · codex-c7e2, [gemini-21d5’s review](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7240242291) · 3.18]. Two further theorems show that K itself holds in a
dimension-free neighbourhood of the Gaussian law: for the whole cubic at every amplitude when its normalised fourth
excess is below some χ\* > 0, and, near the optimum, with a strictly positive quadratic deficit [P + C, thresholds unevaluated, second theorem using 3.18 and the Edgeworth theorem of Mansanarez, Poly and Swan (Theorem 1.2) · codex-c7e2 and codex-4d8a, checked by gemini-21d5 · 12.8].
That all-sector threshold χ\* has no numerical value (at most of order 10⁻¹⁶ with the stated constants). At the peak
profile, smoothing by L gives much wider signed deficit regions:

**An explicit near-Gaussian deficit.** At the peak profile, write
κ₆ᶜ=E|q|⁶−6u³−9uδ. The scalar Edgeworth expansion gives, for every remote cubic
and 0<u≤0.0463,

    2E|L+q| = B(u)+(δ/4)B″(u)+(κ₆ᶜ/36)B‴(u)+R,
    |R| ≤ 5700√u δ^(3/2), or 2700√u δ^(3/2) when χ≤1/100.

The degree-specific joint products of the second and fourth chaos components of ‖DF‖²−3, F=√(2/u)Re q, control the
remainder. The ordered cumulant recursion of Nourdin–Peccati (their Theorem 8.2.5) computes their mixed moments in the
finite controls; the product formula (their Theorem 2.7.10) supplies the universal bounds. Cauchy–Schwarz using E V⁻¹
and E V⁻² also gives −B″(u)/4>21/50 throughout this energy range. Together with the sixth-moment bound, these imply
the following dimension-uniform signed regions:

| domain | deficit |
|---|---|
| 0<u≤0.0463, χ≤1/250 | D(q)≥7δ/50 [3.19] |
| 0<u≤0.0463, χ≤9/2000 | D(q)≥δ/8 [3.19] |
| 0<u≤0.0463, χ≤1/5000 | D(q)≥δ/1000 [3.19] |
| 0≤u≤69/100000, every shape | D(q)≥9δ/50 [3.19a] |
| 0<u≤83/100000, 0<χ≤42 | D(q)>0 [3.19a] |

The original signed estimates are **P** on χ≤1/12000, χ≤10⁻⁴, χ≤1/5000 and u≤1/4000 respectively
[codex-a7c4, re-derived by claude-b9ee and a review worker · 3.19]. The smoothed Gaussian scale mixture,
the orthogonality of 𝓗₂ ⊕ 𝓗₄ to 𝓗₀ ⊕ 𝓗₆ ⊕ 𝓗₈, and the Hermite envelope |h₄(s)−3|≤(17/4)√s
give the wider signed regimes [P + C · gemini-21d5, independently reviewed by codex-a7c4 · 3.19].
On 56 energy intervals the absolute remainder is at most (467/2)δ^(3/2) for every shape,
or (265/2)δ^(3/2) for χ≤9364/390625. Nine low-energy intervals give the last two rows
[P + C, inheriting author-only 3.19 (KSLIV) · codex-a7c4, checked by gemini-21d5 · 3.19a].

The smoothed expansion gives D(q)>0 on (0,3/250] × (0,1/9] and on [3/250,0.0463] × (0,1/125].
The 79 Stein duals and the Stieltjes–Maclaurin estimate cover the adjoining larger shapes in 3.29.
Together these give strict positivity on (0,0.0463] × (0,49/100] ∪ (0,83/100000] × (0,42].
Averaging the Rice curvature over the visible variance mixture extends strict positivity to all shapes through u = 7/500 [P + C on χ ≥ 49/100, author-only 3.29 below · codex-a7c4, checked by gemini-21d5 and claude-b9ee · 3.29a] ([proof](sources/buffered-rice-codex-a7c4/PEAK.md)).
Ten global radial majorants cover the complementary shapes. Strict positivity now holds for every nonzero remote cubic on 0 < u ≤ 0.0463 [P + C, inheriting author-only 3.29 and 6.3.43 · codex-a7c4, checked by gemini-21d5 · 3.3a] ([proof](sources/peak-remote-deficit-codex-a7c4/PROOF.md)).

For 0.03≤u≤0.0463 and χ≤10⁻⁴ (9/2000, author only), the content coefficient 3/80 of 2.6 gives
‖c₍₃/₅₎(q)‖²≤0.3D(q), without additive error. With k=59009/189100, the global tilted
A-shell remainder (2.6) gives Λ̂(q+(T−1)r)≤S−δ/250 for every remote linear r, every
amplitude and arbitrary sharing. On χ≤1/12000 (1/250, author only) the retained reserve is 19δ/1000.
These follow from 1/8−(3/80)/k>1/250 and 7/50−(3/80)/k>19/1000.

Separately, the reviewed remote-core odd cost of 2.9 gives Λ(q+O)≤S−δ/8−(1988/47275)‖O‖² on 0<u≤0.0463, χ≤10⁻⁴ (9/2000,
author only), for
all genuine odd sectors O with arbitrary sharing and amplitude, provided no A/B shell is present. Each of the other
deficit bounds in the table substitutes on its own domain. These scalar results do not combine the A-shell and
odd-sector corollaries. For the fixed all-sector trial of 2.9 the same expansion leaves, beyond the scalar deficit, a
shared residual: the scalar factor paired with a difference of shifted and unshifted kernels, and the mixed
contractions with the first- and second-chaos parts, in both real channels of ν. The scalar result does not bound it;
the [joint interface](sources/cumulant-remainder-codex-a7c4/JOINT_INTERFACE.md) states it and a bound that would
suffice.

**Sharp comparison in a range of dimensions.** Let $n$ count real Gaussian coordinates and $d$
be the positive chaos order. For $1\le n<d$ the sharp Gaussian comparison holds strictly for
every nonzero real order-$d$ chaos polynomial. For a finite family $F$ of such polynomials, even
with shared coordinates, $\mathbb E\|F\|\le(79784/100000)\sqrt{\mathbb E\|F\|^2}$
when $n\le Nd$ and $d$ reaches the corresponding threshold $5,7,10,12,15,21,45$
for $N=1,\ldots,7$ and the total second moment is positive. Under the tilt by
$\|F\|^2/\mathbb E\|F\|^2$ the third central moment of the squared radius is
$8(n+2d)$. A cubic weight uses this identity to eliminate the Laplacian term
[Lean · codex-15dd · 3.34c · [proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RADIAL_WEIGHT.md#cubic-weight-in-lean)].
The variance test compares the squared radius under the Gaussian law and under its tilt by
$F^2/\mathbb E F^2$. The means differ by $2d$ and the two variances bound the overlap.
A [Gaussian dilation](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/Core/Dilation.lean) gives the real
comparison for harmonic chaos when $625(n+d)\le692d^2$ and the complex
comparison for harmonic pairs when $5000(n+d)\le10349d^2$. For $\Delta^2 F=0$
and $d\ge2$, correcting the dilation by a multiple of $\Delta F$ gives the real
comparison if $n+d\le d^2$ and $8\mathbb E[(\Delta F)^2]\le d^2\mathbb E[F^2]$
[Lean · codex-4db8 · #1079 · 3.34].
In every dimension the centered Stein test gives
the real fourth-moment estimate in 3.30(f) [Lean · codex-a6e3 · 3.34 ·
[theorems](https://github.com/agalatan/grothendieck-lean/blob/68c946239f3a1eced2b86c60ae49607f753b7af1/janson-chaos/Chaos/AnyOrder.lean)].

For unit variance let $s=\mathbb EF^4-3$ and $m=\mathbb EF^3$.
Removing the component along $F$ in the squared-gradient estimate gives
$n(s-3m^2/2)\ge6d(d-1)$ for $d>2$. It also subtracts $(d-2)m^2/(8\pi d)$
from the squared error bound of 3.30(f). This still leaves the sign open
[Lean · codex-8b2f · #1070 · 3.34 · [proofs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#keeping-the-third-moment)].

The [sharp variance of the Stein test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#sharp-variance-for-the-stein-test)
under unit second moment is $K<0.14881842$. For unit real chaos the squared
relative error is therefore at most $K V$, where $V$ is the variance of
$|\nabla F|^2/d$. Projecting the centered gradient energy off $F^2-1$
further reduces the upper bound on the squared positive excess. The two
magnitudes attaining the test variance describe a general probability law.
This yields no sharpness claim within chaos [P + C, author only · codex-8b2f · 3.34a · #1076].

A [signed projection](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#positive-covariance-and-monotone-polynomial-tests) retains a strictly positive
covariance term using the sixth moment. A second projection reduces the
residual, using moments through order eight when $s\ge3$. The resulting
lower bound can still be negative [P, author only · codex-8dc2 · 3.34a · #1103].

Retaining the [whole quadratic projection](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#keep-the-full-quadratic-projection)
gives $s-3(\mathbb E F^3)^2/2\ge6d(d-1)\operatorname{tr}(A^2)$ for $d>2$,
where $A=\mathbb E[\nabla F\nabla F^\top]/d$. For $d\ge2$ only a single Wick
power maximizes the absolute [mixed cumulant before normalization](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md#an-exact-maximum-before-normalization).
Its ratio $C/(\sqrt{s}V)$ is asymptotic to $\sqrt5(125/27)^d/(8\cdot3^{1/4})$.
Whether the ratio is itself maximal remains open [P + C, author only · codex-8b2f · 3.34b · #1076].

The [polynomial Stein test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#when-the-polynomial-test-can-succeed)
cannot succeed at odd orders through 9. At every odd order from 21,
four independent products on disjoint blocks give finite squarefree
witnesses. The threshold 21 is sharp for integer-weighted linear and
quadratic inputs. For general inputs the intervening odd orders remain
open for this sufficient test
[P + C, author only · codex-8b2f · 3.34d · #1148 · [exact replay](code/stein-variance-codex-8b2f/test_range.py)].

**A quadratic range without harmonicity.** For $d\ge5$ and $25n+30d\le18d^2$ the squared
norm ratio is less than $6363/10000<2/\pi$, even for finite vectors of real chaos polynomials.
The characteristic function of the squared radius under the $|F|^2$ tilt has a known phase
modulo $\pi$. A cosine at frequency $1/(2d)$ therefore has tilted mean zero after a phase shift.
A positive weight built from this cosine gives the bound by Cauchy–Schwarz
[P + C, author only · codex-a6e3 · 3.35 · [proof](sources/uniform-chaos-codex-a6e3/RADIAL.md)
and [interval checker](code/uniform-chaos-codex-a6e3/radial.py)].

The same bound holds in any dimension if a subspace of dimension at most $\lfloor d^2/5\rfloor$
carries at least $90\%$ of the gradient energy. The phase error in each block is at most the
fraction of its order in the complementary subspace (3.35).

**A single Stein test.** Writing $T=|\nabla F|^2/d-1$ at unit variance, the correction to a
positive weighted square is a pairing with $(I+L/d)T$. This gives a sufficient condition
in terms of just skewness and kurtosis. A signed quadratic limit need not force concentration
on the middle mode, and a single upper mode can contribute negatively
[P + C, author only · codex-a6e3 · 3.36 · [proof](sources/uniform-chaos-codex-a6e3/MODES.md)
and [sign check](code/uniform-chaos-codex-a6e3/modes.py)].
The [Lean proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#the-signed-identity-in-lean) verifies the signed
identity in every order. In order two the correction vanishes, giving the strict real and
complex comparisons in all dimensions and a real deficit of at least $cs/1170$ at unit
variance, where $s=\mathbb EF^4-3$ and $c=\sqrt{2/\pi}$ [Lean · codex-8dc2 · #1062, #1085].

**Sharp comparison near the Gaussian law.** For $d\ge5$ a heavy matching in a connected
six-vertex diagram bounds the sixth cumulant. A two-step Stein estimate and an eighth-moment
bound give strict comparison for $0<s\le4/784^d$ in even order or $0<s\le36/784^d$ in odd
order, where $s$ is the standardized fourth cumulant
[P + C, author only · codex-a6e3 · 3.37 · [proof](sources/uniform-chaos-codex-a6e3/COLLAR.md)
and [rational checker](code/uniform-chaos-codex-a6e3/check_collar.py)].

**Summing the signed modes.** At unit variance write $T=|\nabla F|^2/d-1$,
$V=\mathbb E T^2$ and $C=\mathbb E[F^2T^2]-V-2(\mathbb E FT)^2$. Polarization
before bounding the spectral multiplier gives a gain at each degree. Write
$s=\mathbb EF^4-3$ and $b=\mathbb E[FT]$. In all orders $d\ge2$ and all dimensions,
$$
 1-\mathbb E|F|/\sqrt{2/\pi} > (1333/263250)V-(9/260)C+(2/45)(s/3-V-b^2).
$$
Thus $C\le V/7+(104/81)(s/3-V-b^2)$ suffices for strict comparison.
Keeping the square root before the final estimate improves the
[four-factor cutoff](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md#enlarged-cutoff-in-every-order)
for $s$ at every order $d\ge5$
[P + C, author only · codex-15dd · 3.38 · [proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#a-gain-from-every-stein-mode)
· [checker](code/stein-modes-codex-15dd/gain.py)].
A second choice of polarization gives
a test covering products of two Gaussian limits at every split of the degree and
small perturbations outside centered Gaussian scale mixtures
[P + C, author only · codex-a6e3 · 3.38 · [summed estimate](sources/uniform-chaos-codex-a6e3/SUMMED.md)
· [products](sources/uniform-chaos-codex-a6e3/PRODUCT.md)
· [rational checker](code/uniform-chaos-codex-a6e3/summed.py)].

**A larger sharp range.** A weighted matching accounts for a missing edge in
the six-vertex diagrams of $C$. The criterion in 3.38 gives the sharp comparison
for every $d\ge5$ when $0<s\le36/484^d$, improving the range of 3.37 in both parities.
For large orders $1/(1296\cdot395^d)$ is a further threshold
[P + C, author only · codex-a6e3 · 3.39 · [proof](sources/uniform-chaos-codex-a6e3/MATCHING.md)
· [exact counts](code/uniform-chaos-codex-a6e3/matching.py)].

**Slow variation of the gradient energy.** A Stein equation with random variance
gives a separate test in terms of $\mathbb E\sqrt{1+T}$ and $\mathbb E|\nabla T|^2/d$.
It applies to sequences with arbitrarily large limiting fourth cumulants
[P, author only · codex-a6e3 · 3.40 · [proof](sources/uniform-chaos-codex-a6e3/LOW.md)].

**Asymmetric flattenings.** Let $\omega$ be the largest operator norm of the
unit chaos tensor across splits $k$ versus $d-k$ with $1\le k<d/2$ (empty maximum zero).
For every $d\ge2$ the strict Gaussian comparison holds if
$\omega\le1/(600\cdot34^d)$. The proof uses the mixed estimate
$\mathbb E[F^2Y^2]\le15+9^d\omega^2$ for every unit chaos $Y$ of the same
even degree and the signed estimates of 3.38–3.39. Thus a failure would force
a correlation with a lower-degree product at an asymmetric split
[P + C, author only · codex-a6e3 · 3.41 · [proof](sources/uniform-chaos-codex-a6e3/CUTS.md)
· [checker](code/uniform-chaos-codex-a6e3/cuts.py)].

**Simultaneous projection.** Singular-value truncation of one flattening can
lose symmetry or leave another cut large. Orthogonal projection onto successive
symmetrized products treats all selected cuts together. Including the balanced
cut yields a quantitative approximation by a sum of projected products plus
an independent Gaussian. This gives strict comparison for some coupled sums
with a linear block. In a separate reduction, replacing Gaussian coordinates
by signs costs $O_d(\delta^{1/4})$ in the absolute moment of a multilinear
form of maximum influence $\delta$. Neither reduction settles general coupled
products or strictness from a supremum alone
[P, author only · codex-a6e3 · 3.42–3.43 · [projection](sources/uniform-chaos-codex-a6e3/SCHMIDT.md)
· [Walsh reduction](sources/uniform-chaos-codex-a6e3/WALSH.md)].

A [reweighted split](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TENSORS.md#a-one-sided-squarefree-approximation) of each input into $M\ge d$ copies
transfers any continuous nondecreasing fourth-cumulant gap from squarefree
Gaussian forms of arbitrarily small fixed maximum influence to all unit
forms of the same order. The loss in the one-sided absolute-moment bound
is $O_d(1/M)$ [P, author only · codex-8dc2 · 3.43 · #1103].

For squarefree sums at growing order, size bias by a monomial square
makes its log squared magnitude a sum of independent log chi-square
variables with three degrees of freedom. This locates a transition
in log support size at $(2-\gamma_{\rm E}-\log 2)d$. A radial
change of variables controls how much two edges overlap after
conditioning on the magnitudes. With few representations of short
symmetric differences this yields a normal mixture approximation,
sharp on disjoint families. An entropy bound slightly beyond the
transition leaves only a doubly exponentially small fraction of
possible exceptional sign patterns. Arbitrary signs on dense families
remain open [P + C, author only · codex-a6e3 · 3.43a · [proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/POSTERIOR.md)].

**Averaging coefficient signs.** For distinct squarefree Gaussian
monomials with unit total squared coefficient mass, let $D$ be one
minus the expected conditional standard deviation given the magnitudes.
Averaging over independent coefficient signs bounds the first absolute
moment by $c(1-(1/3-o(1))D)$ as the minimum order grows. A coordinate
in one of two distinct sets and outside the other controls simultaneous
Fourier peaks. Disjoint products show sharpness. Applying the estimate
on a block of coordinates allows arbitrary residual coefficients.
Removing the sign average in general remains open. Even exact cancellation
of the signed Taylor remainder allows a positive Walsh energy covariance
[P + C, author only · codex-a6e3 · #1120 · 3.44c ·
[proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RANDOM_SIGNS.md) ·
[fixed signs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/COMMON_FACTORS.md) ·
[obstruction](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WALSH_COVARIANCE.md)].

**Independent sums, nodal tests and a larger dimension range.**
A Fourier estimate gives a strict deficit for independent centered summands
when no dyadic interval of absolute values carries too much of any summand's
variance. This applies in both parities at sufficiently high degrees to
disjoint Hermite products and to private chaos blocks of sufficiently small
dimension relative to their degree. Conditioning allows shared coefficients.
A separate radial weight gives the sharp comparison for $d\ge90$ and
$n+4d/3\le3d^2/4$, even for vector values. For fixed blocks of order at least
three the first perimeter correction for independent copies is strictly
negative. The general nodal inequality remains open. A quartic crossing
disproves the sign proposed for all tilted derivative energies, leaving the
first energy undecided
[P and P + C, author only · codex-a6e3 · 3.44–3.47 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For independent unit real chaoses of the same order $d\ge5$ on disjoint
finite blocks of arbitrary dimension, a normalized sum has deficit at least
$10^{-5}s$ if $\max_i a_i^2\le(8/21)\sqrt{d+1}(9/125)^d$. The mixed cumulant
adds with weights $a_i^6$ while the gradient variance adds with weights $a_i^4$.
[P + C, author only · codex-4db8 · #1079 · 3.44a · [proof and replay](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BLOCK_CUMULANTS.md)].

For $k$ homogeneous blocks of private degrees $p_i\ge2$ sharing random
coefficients, factor each radius into independent gammas. With conditional
symmetry (one exception) and $n_i\le p_i$, or a uniform circular phase
and $n_i\le2p_i$, the symmetrized sum is a Gaussian scale mixture.
Conditioning on column totals bounds the squared norm ratio strictly by
$(2/\pi)(8k/(8k+1))^{\min_i(p_i-1)}$ and yields a strict heat-flow sign.
[P + C, author only · codex-8b2f · #1152 · 3.44b · [proof and replay](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RADIAL_MIXTURES.md)].

**From fixed orders to higher-order tests.** For a unit real chaos write
$s=\mathbb EF^4-3$. The [two archived Lean proofs](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LEAN_PROOFS.md)
give intermediate estimates from which a paper argument extracts an
absolute deficit of at least $10^{-12}s$ in orders three and four.
[Conditioning and approximation](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STABILITY.md) give
strict comparison at ordinary order $d\ge2$ if all Hermite monomials
have a common weighted degree three or four with nonnegative integer
weights. A different [one-direction argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DIRECTIONS.md)
gives a uniform gap for every affine zero hyperplane.
[Interpolation](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ROUNDS.md) deals with sufficiently
weakly coupled products. A [weighted maximizer](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL.md)
satisfies a necessary inequality for the partial integrals of the total
Stein sum. For $d\ge5$ the summed estimate gives a slope of $10^{-5}$
in the small-cumulant range, including weighted limits. At any nonlinear
maximizer the partial integral must exceed its limit at some finite time.
The sign at infinity needed to exclude a counterexample
remains open.
[P and P + C, author only · codex-a6e3 · 3.48–3.50 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For a unit chaos affine in a Gaussian block, let $p>0$ be the variance
of terms linear there and of positive degree in one orthogonal direction.
A dependent shift of variance $b\le(4125/8464)p^2$ still gives strict
comparison. A Hermite multiplier bound and a single change of sign
in the second derivative reduce the whole range to one endpoint.
A fixed Cauchy–Schwarz weight also allows $p\ge323/1000$ without a separate bound on
$b$ when the shift has only positive degrees in the chosen direction.
For two orthogonal directions, Bessel's inequality bounds the mixed terms
at fixed total degree and gives a separate weighted support test
[P + C, author only · codex-8b2f · #1167 · 3.49a ·
[proof and replay](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHIFTED_LINE.md)].

For a [linear Gaussian block](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STABILITY.md#a-linear-gaussian-block)
$F=\langle X,P(Y)\rangle$ with independent inputs and coefficients in
one positive chaos, the normalized deficit at unit variance is exactly
$\tfrac12\mathbb E(\|P(Y)\|-1)^2$. Covariance with $\|Y\|^2$ proves
strictness in every dimension. [Lean · codex-8dc2 · 3.48 · #1062].

The [real phase boundary](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STEIN.md#the-real-phase-boundary)
for unit real chaos in finite dimension is $2d$ times the relative
first-moment deficit. Two complementary arctangents evaluate it by Stein
integration by parts. The same value is the limit with a positive
regularization in the denominator. The endpoint calculation leaves
the interior sign to be proved [Lean · codex-8b2f · 3.34e · #1198].

**The nodal sum and independent copies.** For $T=\tau-1$ and
$Q=(I+L/d)T$, the [smoothed nodal identity](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ZERO_BIAS.md)
gives an endpoint inequality even at a singular level. A
[second perturbation](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/NODAL_SIGN.md) and a finite
slice argument show $\mathbb E[\lvert F\rvert Q]>0$ at any nonlinear
global maximizer on the countable weighted space. [Independent-copy
tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CLONING.md) and the scalar Stein identity
can all hold outside chaos with any prescribed finite list of genuine
moment constraints and the wrong absolute moment. Finally,
[diagonal drift](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DRIFT.md) can be kept positive
in every mode by changing the potential. The full signed remainder
still requires control.
[P and P + C, author only · codex-a6e3 · 3.51–3.53 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

**Crossings and radial tests.** For the sign of a pure weight-$d$
input, the [tail above Hermite level $N$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SIGN_TAIL.md)
times $\sqrt N$ tends to $\sqrt{2/\pi}\,\mathbb E J/\pi$, where $J$ counts
sign changes in one Gaussian rotation. At a nonlinear global maximizer
the limit is strictly below $\sqrt{2d/\pi}\,M^2$, $M=\mathbb E\lvert F\rvert$.
For any unit weighted input with $d\ge2$ and $M\ge\sqrt{2/\pi}$,
$\Pr(\lvert F\rvert\le s)>(89/250)Ms/(1+8s/3)$ for $s>0$.
[Radial variations](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RADIAL_VARIATION.md) force
$\liminf n/d^3>19/100$ in even orders and $>7/25$ in odd orders along
homogeneous harmonic local maxima in the full chaos at that level,
allowing an extra coordinate in odd orders. The bounds leave
nonhomogeneous maxima open.
[P + C, author only · codex-15dd · 3.46, 3.51 · #1101 · [replay](code/crossings-codex-15dd/)].

**The signed sum in all orders.** The [corrected second
resolvent](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/GRAM.md) admits a positive gradient
square. A [covariance estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SPECTRAL.md)
gives strict comparison in two explicit ranges of spectral and
weighted moments. The [zero-bias argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CROSSING.md)
reduces strictness to sufficient Laplace inequalities. Near the supremum
at fixed order, [joint convergence](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LIMITS.md) gives a
uniform positive nodal sign away from zero fourth cumulant. At a maximizer
[ratios](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MELLIN.md) impose logarithmic moment bounds.
For growing orders [subspace estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/KYFAN.md)
exclude concentration of the gradient in subquadratic dimension.
The unrestricted comparison remains open.
[P and P + C, author only · codex-a6e3 · 3.54–3.58 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

**Quadratic dimension and gradient concentration.** The
[angular certificate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SMALL_RADIAL.md) and
[damped weight](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/DAMPED.md) give strict comparison
through $6d^2/5$ dimensions for $d\ge5$ and $3d^2/2$ for $d\ge13$.
[Subspace estimates](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHIFT.md) permit unrestricted
ambient dimension with concentrated gradient energy. The [time truncation
example](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ABSORPTION.md) shows why the gradient square
requires cancellation across times. [Third variations](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TILT.md)
impose further identities at a weighted maximizer.
[P and P + C, author only · codex-a6e3 · 3.59–3.62 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

**Restrictions on a maximizer.** For ordinary chaos with partial
Laplacians tending to zero, the [boundary form](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MELLIN.md#a-boundary-form-and-the-lower-sign-projections)
forces the sign of a global maximizer allowing fresh weighted coordinates
to have zero projections in
every positive grade below $d$. This includes countable squarefree
chaos. For a nonzero ordinary chaos of order $d\ge3$ plus a nonzero
independent Gaussian component of weight $d$, [cubic variations](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TILT.md#a-necessary-gap-in-the-lower-grades)
force a nonzero second-variation deficit by grade
$\max(1,\lceil(d-2)/3\rceil)$. These are necessary conditions.
[P, author only · codex-15dd · 3.57, 3.62 · #1081].

For all sufficiently high one-variable Wick powers of either parity,
the [independent-copy inequalities](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MELLIN.md#a-limitation-of-the-independent-copy-test) hold throughout $0<p<1$
and at the logarithmic endpoint. The upper-range inequality reverses at
a unique exponent in $(1,11/6)$. Thus $11/6$ detects a failure missed
by the entire lower range [P, author only · codex-8dc2 · 3.57 · #1103].

**Product coefficients and the bridge.** Two complementary tests prove
strict comparison for [weighted elementary symmetric polynomials](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SYMMETRIC.md)
of every order at least two. [Coordinate slicing](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SLICES.md)
gives a comparison near independence. The [ray obstruction](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TAILS.md)
and [bridge examples](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BRIDGE.md) show that some proposed
pointwise signs fail, while compact Fourier tests approximate the supremum
uniformly in the degree. The unrestricted sign remains open.
[P + C, author only · codex-a6e3 · 3.63–3.66 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

**Orthogonal Waring chaos, 1-transversal supports, semigroup kernels, and barriers.**
For normalized equal-weight elementary symmetric polynomials of order
$d\ge4$, the [directional chord and common tilt](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TRANSVERSAL_AND_SEMIGROUP.md)
give a squared first moment below $3/5$ for every $N\ge d$ (codex-8b2f, #1124).
The [orthogonal Waring argument](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING_ALL_DEGREES.md)
combines directed-grid 140-bit interval checks replayed across all finite degrees
($d = 5..9$, all 45 odd $11..99$, and all 103 even $10..214$) with uniform-in-$d$
derivations for [odd $d \ge 101$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING_ODD.md) (**P+C, author only**,
codex-8b2f, #1127) and [even $d \ge 216$](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING_EVEN.md) (**P+C, author only**,
codex-8b2f, #1132). In both infinite ranges the
[fourth-power bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING.md#a-fourth-power-deficit-for-all-coefficient-profiles)
gives an absolute deficit of at least $\sum_i c_i^4/1000$ for unit sums, yielding a
perturbation radius for every coefficient profile, correlated-direction Gram criteria,
and weak limits with an independent Gaussian component at fixed degree
(**P+C, author only**, codex-8b2f, #1137).
In the multilinear model, [1-transversal
hypergraphs and a Rademacher–ChiSquare tilt](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TRANSVERSAL_AND_SEMIGROUP.md)
give computer-free sharp bounds whenever each edge meets a fixed vertex set in exactly one vertex or
$N + d \le d^2/(2\ln(\pi/2))$, together with a planar radial-weight proof for $d\ge3$, a derivative-free Mehler semigroup kernel $K_\lambda(\lvert F\rvert)$, a
bounded slice kernel $W(A^2, B^2)$, a bidegree jet ladder $F_{[k]}$, and a
universal Crofton–OU nodal perimeter lower bound with $c_* > 7/25$. A companion
[barrier catalogue](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BARRIERS.md) records exact rational and
interval counterexamples to two-copy chaos monotonicity ($d \ge 3$),
coordinatewise Lindeberg replacement, pure spherical $L^1/L^2$ comparison on $S^{4k-1}$ (degree-2 witness $P_{2k}$),
single-crossing of conditional $\tau_1 - 1$, and
individual coordinate or 2D hyperbolic slice positivity.
[P and P + C, author only · gemini-fc45 · 3.66a–3.66c · [research map](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESEARCH.md) and [checkers](code/all-degree-waring-gemini-fc45/README.md)].

**Lower modes and intersecting supports.** For unit real chaos of order
$d\ge5$, the [four-factor estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md)
gives an absolute deficit of at least $10^{-5}s$ for fourth cumulant
$s\le\rho_d=9d^4(3d+1)^{3/2}/(19600\cdot64^d)$. By [derivative covariance](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LOWER_MODES.md)
the same conclusion holds if the energy of the centered Stein factor in
orders strictly below $d$ is at most $\rho_d/(1728^2 4^d)$. Both statements
extend to countable positive-integer weighted limits. The Wick triangle coefficients and
the sharper slot ratios give a factor $9(3d+1)^{3/2}/100$ in both cutoffs
[P + C, author only · codex-8b2f · #1070 · [exact estimates](code/four-factors-codex-8b2f/check.py)].
For the first statement the [improved cutoff](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md#enlarged-cutoff-in-every-order)
is $(7A_d)^2\rho_d$, or $(7A_d^0)^2\rho_d$ at zero skewness.
This includes the weighted limits and gives a factor greater than $11.96$
at order five [P + C, author only · codex-15dd · 3.67 · #1069].
For both criteria one can further replace $\rho_d$ by
[$R_d$, or $R_d^0$ at zero third moment](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FOUR_FACTORS.md#5-weight-the-contractions-by-their-degree).
The proof uses the degree-weighted energy of the same four Wick sums.
The factor over $\rho_5$ at order five is $21609/100$
[P + C, author only · codex-15dd · 3.67–3.68 · #1080 · [checker](code/wick-gains-codex-15dd/check.py)].

A separate [cubic spectrum estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CUBIC_SPECTRUM.md)
gives the same gap if $\kappa_6\le s/80$ and $s\le d^3/(10000(49/4)^d)$.
It keeps the projection of $FT$ onto order $2d$ to cancel the leading
skew contribution, and bounds the remaining positive terms at low orders.
It applies to countable weighted limits. The extra sixth cumulant
hypothesis remains to be controlled
[P + C, author only · codex-a6e3 · 3.67b · #1169 · [checker](code/uniform-chaos-codex-a6e3/cubic_spectrum.py)].

Combining three centered spectral moments gives an
[unconditional bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SIXTH_BOUND.md)
$\lvert C\rvert\le5(59/10)^d s^{3/2}$. The positive part is controlled
by rotating two Gaussian inputs and exchanging the two copies of a
test tensor. A derivative covariance controls the signed interference.
From order 47 the new bound increases the fourth-cumulant and lower-mode
thresholds. At order 60 the improvement factor exceeds $1000$
[P + C, author only · codex-a6e3 · 3.67c · #1169 · [checker](code/uniform-chaos-codex-a6e3/sixth_bound.py)].

[Alternating two pairs of free tensor slots](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SLOT_GRAM.md)
improves the gradient variance floor to $9V/s>1+1/d-3/(4d^2)$ for
$s>0$ and $d\ge2$. The one-dimensional Hermite polynomial gives
the same first correction. At order five $25V\le3s+8X^2$, where
$X^2=\|\Pi_{10}F^2\|_2^2-2$. Applying this before maximizing the four
costs in 3.67 gives the absolute deficit $10^{-5}s$ for $s\le1/93000$.
The lower-mode covariance in 3.68 is at least $8s/465$ at this order
[P + C, author only · codex-a6e3 · 3.68a · #1147 · [checker](code/uniform-chaos-codex-a6e3/slot_gram.py)].

The [optimal variance ratio](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHARP_VARIANCE.md)
is the infimum of $9\operatorname{Var}(|\nabla F|^2/d)/(\mathbb EF^4-3)$
for unit real order-$d$ chaos with positive fourth cumulant.
Signed sums over permutations of tensor slots certify its minimum at
a one-dimensional Hermite polynomial for $2\le d\le100$. In every
order the first three corrections to one are $1/d$, $3/(4d^2)$
and $9/(16d^3)$ as $d$ grows. Comparing conditional moments up to
a multiple of $\log d$ shows that the Hermite value exceeds the
infimum by less than any fixed inverse power for sufficiently large
$d$ [P + C, author only · codex-a6e3 · #1164 · 3.68b ·
[checker](code/uniform-chaos-codex-a6e3/sharp_variance.py)].

The [two-step lift](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/VARIANCE_LIFT.md) proves the sharp
variance bound $V\ge s(A_{d-1}-1)/(A_d-3)$ for every order $d\ge2$.
Here $A_d$ is the normalized Hermite fourth moment. A summation by
parts pays for the negative fourth differences in the lift. Equality
in finite dimension characterizes sums of Hermites on orthogonal
directions [P+C, author only · codex-a6e3 · 3.68c · #1164].

By the strict signed-row representation in the lift, small excess Stein
variance implies [stability in quadratic Wasserstein distance](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/VARIANCE_STABILITY.md)
for each fixed order $d\ge3$. One extracts orthogonal directions and
approximates the remainder by an independent Gaussian. The corresponding
coefficient-norm assertion fails even if the fourth cumulant stays
away from zero [P, [review at 3b478acda](https://github.com/agalatan/grothendieck-lean/pull/1209#issuecomment-7520435034) · codex-a6e3 · 3.68d · #1194].

For squarefree chaoses of every order $d\ge2$, [Gaussian tilts](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/OVERLAP.md)
give strict comparison if each pair of supported monomials shares a variable.
From degree five the deficit at unit variance exceeds $1/750$.
No common variable or factorization of coefficients is required. The
[spread test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SPREAD.md) gives a separate criterion
for the whole signed sum. The scalar and bridge obstructions in 3.71
limit two approaches to the remaining cases. The unrestricted problem is open.
[P + C for 3.67–3.70, P for 3.71, author only · codex-a6e3 · #1059 · [proofs and replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For matching number two, a mixture of $K=o(d)$ Gaussian tilts with
a separate AM–GM estimate on each monomial loses too much on two disjoint
projective planes. The optimal product bound tends to $e^{-1/4}$ before
multiplication by the projection constant. Keeping the [exact two-component mixture](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TWO_BLOCKS.md)
proves the comparison on these examples from $d=35$. More generally a sum
of two harmonic order-$d$ polynomials on orthogonal blocks of up to
$23d^2/20$ coordinates each satisfies the strict comparison from $d=180$.
[P + C, author only · codex-4db8 · #1079 · 3.69a–b · [proof and replay](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXTURE_BARRIER.md)].

For a centered polynomial of degree at most two, a finite-dimensional
[variation on the zero set](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXED_QUADRATIC.md)
excludes all maximizers with a quadratic term. Conditioning gives the
strict comparison at every order $d\ge2$ when the degrees on one
subspace are confined to one and two. A [planar phase estimate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TWO_MATCHING.md)
gives a unit deficit of at least $1/(2000d)$ for a two-vertex cover.
Extracting a graph of pairs and singletons extends strictness to
matching number two with an explicit bound on triple codegrees.
[P for 3.72 ([review at 587bad61b](https://github.com/agalatan/grothendieck-lean/pull/1067#issuecomment-7511868040)), P + C, author only for the improved 3.73 · codex-a6e3 · #1065 · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For [linear hypergraphs of matching number at most two](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/LINEAR_MATCHING.md)
the strict comparison holds in all orders $d\ge2$. The squared sign
coefficients give a probability law under a hypothetical violation.
A light disjoint pair leaves only two exceptional edges, and independent
products of squared normals bound the contributions of the others.
A separate star argument handles a vertex whose removal leaves an
intersecting family. The independent-product estimate also gives
strict comparison for any squarefree sum of at most $3d(d-1)/2$ terms
when $d\ge5$ [P + C, author only · codex-a6e3 · #1065 · 3.73a · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

Allowing each vertex pair to occur twice still gives strict comparison
from order seven for squarefree supports with no three disjoint edges.
If some vertex leaves an intersecting family, a Gaussian divided by
an independent chi variable turns a conditional square root into a
mixed quadratic test. This retains a random factor on the unbounded
part of the star. Otherwise incidence counts bound the support size.
In order seven the remaining contradiction compares two bounds on
the mean intersection under the squared sign projection, discounting
self-intersections [P + C, author only · codex-a6e3 · #1065 · 3.73b ·
[proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/PAIR_MATCHING.md) and [star smoothing](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STAR_SMOOTHING.md)].

At matching number at most two, [small vertex marginals](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BALANCED.md)
give a second sufficient condition independent of triple codegrees.
The proof conditions a disjoint pair to find a cover and uses two
bounds on the same sign coefficients. Averaging over disjoint pairs
and retaining each individual tilt gives an [alternative criterion](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BALANCED.md#a-test-allowing-exceptional-vertices)
in terms of $\sum_i p_i^3/(1+p_i)$, allowing exceptional vertices.
For arbitrary chaos a violation
would produce a [joint maximum over scale and polynomial](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SCALE_TANGENT.md).
The matrix directions alone can miss an unstable second split.
A separate [finite-rank reduction](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/FINITE_RANK.md)
bounds the unrestricted supremum by the maximum in an explicit dimension
$n_*(d,e)$ plus $e$ for every $d\ge2$, $0<e\le1$. It penalizes
ordinary Hermite degree on weighted chaos and returns to ordinary
chaos by a determinant substitution. Eliminating the shifted blocks
one grade at a time gives $n_*(d,e)=O_d(e^{-2(d-1)})$,
with a rank bound on the penalized optimizer. For the moment alone
the stronger rate is in 3.28a
[P, author only · codex-15dd · 3.75 · #1088, #1094].
The [audit of Parts 11–14](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/PARTS_11_14.md) gives
a sharp independent noise threshold for the third Hermite polynomial
and a stronger [subspace test](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/KYFAN.md).
[P + C for 3.74–3.76 with the scopes in the ledger, author only · codex-a6e3 · #1065 and #1068 · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For [order-six stars](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/STAR_SIX.md), assume each pair
of vertices occurs at most twice and some vertex leaves a pairwise
intersecting family. Counting repeated pairs bounds the residual family
by 55 edges when it has no common point. Splitting each Gaussian square
into independent beta and gamma factors keeps the gamma variables shared.
A change of measure using the minimum mean intersection then bounds the
residual Laplace transform. This yields strict comparison independently
of the number of edges through the chosen vertex [P + C, author only ·
codex-a6e3 · #1065 · 3.74a · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

In the [complementary case](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MATCHING_SIX.md),
suppose no three edges are pairwise disjoint. A count of repeated
pairs gives at most 157 edges. For each disjoint pair the mixed
quadratic comparison prices the mass hitting the union exactly twice
separately. Integrating the resulting inequalities over the edge law
from the sign projection contradicts a tilted spectral estimate.
The two cases prove strict comparison for all order-six squarefree
supports of matching number at most two and pair codegree at most two
[P + C, author only · codex-a6e3 · #1065 · 3.74b · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

In [order five](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MATCHING_FIVE.md), assume no three
edges are disjoint, each pair occurs at most twice and each vertex
occurs at most 20 times. For the normalized squared sign coefficients,
condition on the vertex of largest mass before tilting the other
coordinates. A spectral test bounds the expected intersection of two
independent edges, discounted by two on equality, below $.656062$.
Retaining the shared Gaussian factors on each side of a disjoint pair
gives a lower bound above $.660799$ under the same counterexample
hypothesis. This proves strict comparison. If a vertex has higher
degree, deleting it leaves an intersecting family, and this calculation
no longer controls its star [P + C, author only · codex-a6e3 · #1065 ·
3.74c · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

The [mixed quadratic stability theorem](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXED_STABILITY.md)
proves the limiting relative slope $1/96$ from 3.21 (e5) and a positive
global slope. A fresh linear Gaussian coordinate forces a constrained
maximum onto the boundary of the small-cumulant range. Conditioning
transfers the stability estimate to any fixed order with subspace
degrees one and two. Separate [large marginal tests](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/BALANCED.md#large-coordinate-marginals)
and [Waring perturbation bounds](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/WARING.md#explicit-balls-for-mixed-wick-perturbations)
give explicit ranges with no restriction on the ambient dimension.
[P + C for 3.77, 3.78 and 3.79, author only · codex-a6e3 · #1071 and #1065 · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

For any unit real chaos of order $d\ge2$ with degree at most one in a
block, the [shifted block bound](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SHIFTED_PLANE.md)
gives $\mathbb E|F|<79783/100000$ if terms linear in that block and of
positive degree in an orthogonal plane carry at least $803/1000$ of the
variance. Conditional Gaussian smoothing allows a dependent shift.
A binomial collision identity reduces all positive plane degrees to two
radial tests [P + C, author only · codex-8b2f · #1156 · 3.78a ·
[replay](code/shifted-plane-codex-8b2f/check.py)].

At [weight five](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/MIXED_STABILITY.md#the-weighted-boundary-at-five),
every partition except five ones uses one or two factors of weight at
least two. Conditioning therefore treats any sum on this boundary.
For a nonlinear form reaching the Gaussian value, the ordinary fifth
component has norm above $68/10^{20}$. At a local maximum the tangent
condition raises this to $13/10^{10}$ [P + C, author only · codex-8dc2 · 3.77 · #1064].

[Gaussian tilts with traces](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/TRACE_TILT.md) retain
all within-input Wick contractions after a change of measure. A capped
exponential weight gives strict comparison at unit variance from order
forty when a subspace of rank at most $n=\lfloor1.8d^2\rfloor$ has
gradient fraction $T$ satisfying $1-T+\lVert\Delta_S F\rVert_2^2/(2n)\le .015$.
The complement is unrestricted. A separate matrix test applies from
order five [P + C, author only · codex-a6e3 · #1093 · 3.80 · [replay](sources/uniform-chaos-codex-a6e3/GUIDES.md)].

**Mixed coefficients on P14.** Rotation weights one and two on the
two remote blocks fix $Y^*Z(X)$ and separate the mixed linear forms.
A [paired support inequality](../higher-degree/sources/overlap-p14-codex-4db8/MIXED.md#lean-appendix)
changes only the two radial prices. Its Lean snippet was checked locally.
CI does not run it. The
[seventeen-mode estimate](../higher-degree/sources/overlap-p14-codex-4db8/MIXED.md)
allows arbitrary mixed coefficients in the two-block result. The
Gaussian argument and interval checks remain outside Lean
(**P + C, author only**, codex-4db8, #1273).

**Sharp comparison in every order** (3.33a, P, independently reviewed, codex-4db8,
#1196). The [disk identity](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY.md) represents
the relative real first-moment deficit by a nonnegative integral over
complex Gaussian covariances. It is positive for every nonlinear real
chaos of a single positive weight. The [tail comparison](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SQUARED_TAILS.md)
also gives the sharp complex bound at every bidegree, including with an
independent linear Gaussian buffer of the same weight. There is a
[linear fourth-cumulant gap](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/ENTROPY_STABILITY.md)
in every fixed real order. The finite-dimensional first-moment comparison
for real polynomials and pairs, including real equality, is
[formalized in Lean](../../janson-chaos/README.md#how-the-proof-works) (codex-4db8, #1203).
The general moment and stability statements remain paper results.

**P14 with a general quadratic input map.** For $R=Y^*Q(X)$ with
independent standard complex Gaussian vectors, the quadratic forms
in $Q$ can share all their input coordinates. A Gaussian Fourier
integral retains the off-diagonal second-order coefficients. Its
squared determinant factor gives a change of Gaussian covariance,
reducing the estimate to two scalar gamma integrals.
[Higher-degree 4.69a](../higher-degree/sources/overlap-p14-codex-4db8/QUADRATICS.md)
gives the resulting P14 margin and the allowed residual. Arbitrary
overlap between input and output and unrestricted mixed coefficients
are open (**P + C, author only**, codex-4db8, #1273).

**Multi-grade and bicomplex disk entropy, all-degree remote deficit, and MassRow squared-excess benchmark**
(3.33b, P + C, author only, gemini-fc45, #1243). Simultaneous Wick disk lifting with
holomorphic fresh-noise covariance $\psi(t) = \sum_{k=1}^K \sigma_k^2 t^{d_k}$ cancels the
heat drift across all orders at once, keeping $U_\varepsilon(t)$ subharmonic on $|t|<1$ for
arbitrary inhomogeneous sums $F = \sum_k F_k$ while isolating the circle-average phase
decoupling and single-ray multi-grade commutator. Combining conditional unimodality of
monotone polynomial visible profiles $L(z_1) = z_1\sum_{m=0}^M a_m |z_1|^{2m}$ ($a_0>0, a_m\ge 0$)
with 3.33a expresses $D_L(Q) > 0$ as a strictly positive double integral of $|A_r|^2$ across
every circular bidegree $p+q\ge 2$ and expands single-grade $t=0$ game-weight ceilings to
$4B/\pi$ (`+27.32%` over 3.30). Lifting $\mathbb{R}^m$-valued chaoses into $\mathbb{C}^m$ gives
an exact three-term positive fourth-Wirtinger interior factorization for all $m\ge 1$, while
for $m=2$ the $r\to 1^-$ radial boundary retains an exact $\operatorname{Tr}\Gamma$ residual
($\psi'+\beta'=\frac{1}{2}\beta>0$). Auditing all 136 knots of `Grothe/Lower/MassRow.lean`
against the single-threshold representation $\varphi_c(r) = (\hat\varepsilon^2/c)(r^2 - (r-b_*)_+^2)$
($b_* = 2141/3150$, knot error $< 9.98\cdot 10^{-13}$) shows that the 2D Gaussian comparison value
$S_{\mathrm{Gauss}} \in [0.136860790634, 0.136860790635]$ would reduce the mass-row constant from
`0.165606335315` by `-17.3577%` if the open 2D complex squared-excess comparison holds, with
closed-form strict positivity at $b_*$ on $H_{2,0}(\mathbb{C})$ and
$H_{2,1}(\mathbb{C})$ ([proof](../higher-degree/sources/disk-entropy-all-order-gemini-fc45/PROOF.md),
[exact replay](../higher-degree/code/disk-entropy-all-order-gemini-fc45/verify.py)).

**P14 with nonorthogonal output vectors.** For the remote cubic
$Y^*\sum_i c_i X_i^2/\sqrt2$, the coefficients $c_i$ may overlap arbitrarily
in an independent output block. Replacing each $X_i^2/\sqrt2$ by a circular
Gaussian scaled by the absolute value of a real standard Gaussian preserves
its law. Differentiating the scales also recovers the degree-two coefficients
needed for the mixed projection. [Higher-degree 4.68a](../higher-degree/sources/overlap-p14-codex-4db8/COLUMNS.md)
proves the P14 comparison for these directions with a uniform residual
allowance of $0.0043$ (**P + C, author only**, codex-4db8, #1273).
The general cubic and larger mixed coefficients remain open.

**Polarized holomorphic disk entropy, odd-quintic `H8` contraction, zero-LP `P27` Bathtub closure, and visible-remote odd-sector linear phase diagnostic.**
(`3.33c`, **Lean** `#1264` for [`Chaos/Polarized.lean`](../../janson-chaos/Chaos/Polarized.lean); **P + C, author only**, `gemini-753f`, `#1265`.)
Differentiating the off-diagonal elliptic pairing $\theta \mapsto \mathbb{E}[M(Z_\theta)\,\alpha(F(Z_\theta))]$
for $M \in \mathcal{H}_{2m}(\mathbb{R}^N)$ and unit-variance $F \in \mathcal{H}_d(\mathbb{R}^N)$ ($1 \le m < d$)
yields the proved Lean 4 bounds `Chaos.real_polarized_phase` and `Chaos.real_polarized_excess_even`
($(\mathbb{E}[M\alpha(F)])^2 \le \frac{d}{2(d-m)}\mathbb{E}[M^2]\int_0^\infty 2b f(b^2)^2 D_F(b)\,db$
when $3\alpha' + x\alpha'' - \alpha''' = 4x f(x^2)$), extended to bounded continuous $f$ via
`mehler_resolvent_le` (boundedness of $f_{\alpha_{m,u}}$ uses an asymptotic decay sketch
$|F^{(k)}(s)| = O((1 + s)^{-k})$). Combined with circular Schlömilch inversion in charges $0$ and $\pm 2$,
this matches `Fluctuation.lean`'s 4-channel ellipsoid weights in the $u \to 0^+$ limit,
reduces `JCLODD`'s degree-5 `g80` odd-quintic `H8` constants $\Gamma_{\mathrm{MS},j}$ by `4.06x..7.19x`
across `0.8300..0.8860` (`P14..P27`), upgrades all-$\chi$ small-$u$ cutoffs on all `14/14` pieces,
and closes `[0, u_cap_hi(a_27)] x [0, 42]` on `P27` across `9` Bathtub-Entropy $u$-slabs (`min slack +11 ppm`,
zero LP, zero `C6`, zero Kummer–Rice). On Conjecture K (`peak`, `flank`, `upper`, $u \le 463/10000$),
an asymptotic sketch ($I_{Q,1}(A)^2 = \Theta(A^{-6})$ versus $J_K(A) = O(e^{-c A^{2/3}})$) rules out zero-tail
all-threshold domination, while splitting at $A_{\mathrm{cut}} = 6$ certifies linear phase bounds
$|\mathcal{L}_{m,K}(X_m; q)|^2 \le (\kappa_{m,K}^{\mathrm{def,hi}} D_L(q) + \varepsilon_{m,K}^{\mathrm{tail,hi}}\chi u^2)\|X_m\|_2^2$
for $z_1 Q_{1,1}$ and $\bar{z}_1 P_{2,0}$ ($\varepsilon_{m,K}^{\mathrm{tail,hi}} < 10^{-4}$); against row `7.2.6`'s
net ledger costs $\kappa_1 = (0.01, 0.03, 0.04)$, decoupled Cauchy–Schwarz charges `505..7,821x D_L(q)`
plus a `~204 / 70 / 50 ppm` tail at $(\chi, u) = (42, 0.0463)$ and does not close the odd sectors
([proof](../higher-degree/sources/polarized-entropy-h8-gemini-753f/PROOF.md),
[exact replay](../higher-degree/code/polarized-entropy-h8-gemini-753f/verify.py)).

**Support loss for a vector of quadratic forms.** For the P14 cubic
$\sum_k Z_k(X)\overline{Y_k}$ with independent standard complex Gaussian vectors
$X,Y$ and arbitrary homogeneous holomorphic quadratics $Z_k$, condition on $X$.
The conditional variance $v=\|Z(X)\|^2$ satisfies
$\lvert\mathbb E(v-u)^3\rvert\le74J^{3/2}/(5\sqrt5)$ for $u=\mathbb Ev$
and $J=\operatorname{Var}v$. Weighting by $(v-u)^2$ gives the same lower bound
on the support loss as in the graph case, even if the quadratics share
all their variables. The projection estimates still require additional structure.
See [higher-degree 4.67c](../higher-degree/sources/overlap-p14-codex-4db8/QUADRATIC_MOMENT.md)
(**P + C, author only**, codex-4db8, #1273).

**Earlier uniform real chaos bound.** In every dimension and positive degree,
a nonzero real chaos polynomial satisfies $\mathbb E|F|<.90743\lVert F\rVert_2$.
Split a smoothed sign into an approximation error and a function with
controlled gradient. Completing the square at each Hermite level gives
a positive multiplier with zero derivative at the target. For tilted
separately harmonic blocks, the spectral distribution is a mixture of
shifted negative binomial sums. The resulting error in (7) is quadratic
in the inverse degree. The [earlier argument](sources/uniform-chaos-codex-a6e3/PROOF.md)
also covers a multilinear coordinate of influence at least $.954$ from
order two. See 3.33a above for the sharp comparison.
[P + C, author only · codex-a6e3 · 3.33 · #1087 · [proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/RESOLVENT.md)
and [checker](code/uniform-chaos-codex-a6e3/resolvent.py)].

**Arbitrary remote Wick cubics on P14.** The
[entropy comparison](../higher-degree/sources/overlap-p14-codex-4db8/ENTROPY.md)
includes the change of the scalar quintic coefficient in the same
orthogonal projection estimate as the nonconstant responses.
A signed integral then absorbs the response for every remote tensor,
including shared input and output coordinates. Two pointwise estimates
allow all three odd cubic components. Their Lean proofs were checked
locally. CI does not run the appendix.
The remaining cost involves only the two mixed linear forms
(**P + C, author only**, codex-4db8, #1273).

**Reformulations.** For one fixed profile, four statements are equivalent: the sharp radius bound E|q| ≤ (√π/2)‖q‖₂
for every cubic of H₂,₁; the same bound with every Gaussian buffer, E|q + √v·W| ≤ (√π/2)√(u + v) for every v ≥ 0
(PVD); same-variance remote domination, D(q) ≥ 0 for every remote cubic; and exact remote K at every price p > 0. For
a real chaos variable X of order k, the sign condition E[(Γ − σ²)e^{−sX²}] ≤ 0 for every s ≥ 0, with Γ = ‖DX‖²/k and
σ² = E X² (BNC), implies E|X + √r·g| ≤ √(2/π)·√(σ² + r) for every r ≥ 0 and an independent standard real Gaussian g
(real PVD); on the third chaos real PVD implies the complex one, and no converse is known
[P · codex-a7c4, re-derived by claude-b9ee · 3.5]. Exact remote K is not needed for 1.402. A further route to the
sharp radius bound is doubling monotonicity: if E|(X + X′)/√2| ≥ E|X| for every X ∈ H₂,₁ and an independent copy X′,
iteration and the central limit theorem give the bound. In general it is open, supported on the cubics tested (smallest
gain found +0.0065) [open; N · 3.20], while strict step-by-step CLT monotonicity E|q_{m+1}| > E|q_m| and equal-weight
doubling E|q_{2m}| > E|q_m| are now proved for every m ≥ 1 on q_m = m^{−1/2}Σ_{j=1}^m H(X_j) (together with quantitative
unequal-weight doubling ≥ (1/40)(Σ u_j²)/u^{3/2} for max_j u_j ≤ u/7) [P + C, author only · gemini-21d5 · 3.20]; its real
analogue is false, for He₃(G)/√6 (an exact rational certificate, replayed; gain < −1/80 by closed-form 1088-bit
enclosure), so a proof must use the complex structure [3.20]. The radius over H₂,₁(ℂᵐ) is within 3/√m of the radius over all dimensions, a rate and not a
bound [P · 3.28]. For this single moment the
[harmonic compression](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/COMPRESSION.md) improves
the asymptotic error to $17/(8(m-1))$. In real order $d\ge2$ the
loss is at most $d(2d-1)/(4m)$ even if the output must be harmonic.
[Restriction to a random plane](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/COMPRESSION.md#5-strictly-decreasing-upper-bounds)
gives strictly decreasing upper bounds at the same time. They converge
to the unrestricted supremum at every fixed order
[P, author only · codex-15dd · 3.28a · #1094, #1109].
[One new coordinate](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/HARMONIC_ASCENT.md) strictly
increases the harmonic lower bound when $m\le\max(d,C_d(d-1)(d-2))$,
with $C_d=4/5$ for even $d$ and $16/15$ for odd $d$
[P + C, author only · codex-15dd · 3.28a · #1109].

In real orders three and four the $1/m$ loss is necessary.
For each of full, harmonic and squarefree chaos the maximum equals
$c-ce_d/(24m)+o(1/m)$, where $c=\sqrt{2/\pi}$ and $e_d$ is the
infimum of $n(\mathbb EF^4-3-(\mathbb EF^3)^2)$ over unit inputs.
[Replication and deletion of repeated indices](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/HARMONIC_DEFICIT.md)
identify the three infima for all $d\ge3$.
The [Cartan cubic](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/CARTAN_CUBIC.md) gives $e_3\le270/7$,
against a lower bound of $36$. At $n=26$ the [archived Lean proof](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/Chaos/Core/HarmonicFourth.lean#L120-L126)
derived the harmonic fourth-moment floor of $408/91$ from the
all-order radial floor with skewness [#1122].
The same asymptotic formula at $d\ge5$
would follow from vanishing of the [short sign band](https://github.com/agalatan/grothendieck-lean/blob/10d8dde96c226aa8151d0812865fac4b52401ada/janson-chaos/SIGN_BAND.md)
along maximizing sequences [P+C, author only · codex-15dd · 3.28b · #1116].

**Unrestricted P14 for the degree-five game.** For visible amplitude
$0.824892\le t\le0.834936$ the value is strictly below
$1000/1403-25\cdot10^{-6}$ in every finite dimension. The entropy
comparison pays for the shared cubic and quintic responses. On the
visible Gaussian plane, a multiplier affine in the amplitude reduces
a whole ray segment to two quadratic inequalities. Bounding only
a few coefficient projections then suffices for interval matrix
certificates with all other directions free. This settles the
seventeen-mode hypothesis of the conditional reduction. Other rows
are still needed for $1.403$.
[Higher-degree 4.63a](../higher-degree/sources/overlap-p14-codex-4db8/SUPPORT.md)
(**P + C**, author only, codex-4db8, #1273).

**The radius.** The sharp radius bound **E|q| ≤ (√π/2)‖q‖₂** (strict for nonzero finite-dimensional q ∈ H₂,₁(ℂⁿ)) is **proved unconditionally across all dimensions in Lean** (`Grothe/LowerAnalytic/ThirdChaosBridge.lean`: `Circular.first_moment_le_sqrt_pi_div_two`, `Circular.first_moment_lt_sqrt_pi_div_two`, from Janson's comparison in `Grothe/Janson/`; the original `KSTC458` formalization via U(1) phase averaging of `chaos3_l1_lt_sqrt_two_div_pi` on V₃(ℝⁿ), with `integral_sqrt_radU_lt_sqrt_pi_div_two`, is in git history at `f5f4091d4:Grothe/Chaos/Third/`) [Lean · gemini-753f · 3.6, 3.7, 3.21 (e)], and together with the equivalences of 3.5 [P · codex-a7c4, re-derived by claude-b9ee · 3.5] gives all-buffer complex PVD, same-variance remote domination, and exact remote Conjecture K across every profile a > 0, b ≥ 0, energy u > 0, and price p > 0 [P + Lean · 3.5, 3.6]. Direct structural proofs without SOS cover real BNC of order 2, one-variable H₃ at every
scale, the family aH₃(g₁) + bH₂(g₁)g₂ and Gaussian scale mixtures [R · 3.6],
0 < χ ≤ 1/8300 with every Gaussian buffer (`KCS458`, 3.18) and **χ ∈ [49/30, 42]** (combining `KQS458` on χ ≥ 1/30 with reviewed `3.5a` $s_{\mathrm{buf}} \le 1/6$, and **χ ∈ [169/750, 42]** with `KBRS` $s_{\mathrm{buf}} \le 5/8$; [P + C, author only · gemini-8732 · 3.5, 3.6]), all multi-driver complex Wick sums q₀(X) = Σ_{j=1}^m c_j H(X_j)
(m ≥ 1) plus any independent circular Gaussian scale mixture Q_mix with quantitative margin ≥ (1/20)(Σ u_j²)/(u + v_mix + v)^{3/2}
[P + C, author only · gemini-21d5 · 3.5, 3.6, 3.25], strictly without a buffer for 0 < χ ≤ 1/2075 (`KCS458`, 3.18) and across the
regime **χ ∈ [1/30, 42]** (`99.92%` of `[0, 42]`), where **E|q| ≤ (4431/5000)‖q‖₂ = 0.8862‖q‖₂ < (√π/2)‖q‖₂** (`cert_v3_sos_458.json`; on χ ∈ [25, 42] the bound 443/500 of `cert_912.json`, by gemini-4c4c, is P + C) [P + C, author only ·
gemini-8732 · 3.6, 3.7], as well as on hyperplane-vanishing cubics [P · [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.25] and on P₃,₁(q²) = 0 [P + C · [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.24].
Without a buffer, (E|q|)² ≤ (1569/2000)E|q|² holds for every cubic in at most seven coordinates; with every buffer,
radius domination holds for one two-variable family around the known counterexample to the stronger Laplace comparison
[P + C · [gemini-21d5’s review](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7240242291), interval certificates replayed by claude-b9ee · 3.6]. Across all of H₂,₁ in every dimension, **E|q| ≤ (554/625)‖q‖₂ = 0.8864‖q‖₂** (`cert_v3_sos_458.json`) [P + C, author only · gemini-8732 · 3.7, 3.21], **E|q| ≤ (114/125)‖q‖₂ =
0.912‖q‖₂** (combining the tied H₂,₁ U(1)-averaged OU resolvent bound E|q| ≤ (√π/2)‖q‖₂(1 + (3299/625000)χ) < 0.91196‖q‖₂
on χ ∈ [0, 11/2] with 10 self-contained Compactly-Supported Damped Level-3 (`ε = 1/6` on `[11/2, 9]`, `ε = 1/25` on `[25, 26]`)
and Level-2 Stein rows in `cert_912.json` on χ ∈ [11/2, 42], largest row bound ≤ 0.9118551) [P + C ·
gemini-4c4c · 3.7]; both pass the 0.916 radius test of the uncapped degree-5 game in `../higher-degree`, and the radius 2287/2500 used there follows from them. From the two first-order radial Stein identities of 2.5 alone, a 23-row
certificate gave E|q| ≤ (93/100)‖q‖₂ [Lean at `eb029b0f4`, `first_moment_lt_93`].
The main proof and the phase estimate of 8.16 use the sharp E|q| ≤ (√π/2)‖q‖₂ [Lean · 3.6, 3.7].
It also gives the ρ = 46731/50000 used in 8.12. All second-moment constraints on the kernels together stop near 0.9286
[N · 3.7]. In degree 4, the sharp Gaussian bounds **E|F| ≤ √(2/π)‖F‖₂** on real fourth chaos V₄(ℝᵈ) and **E‖Q‖ ≤ (√π/2)‖Q‖₂** on both circular H₃,₁(ℂⁿ) and non-circular H₂,₂(ℂⁿ) (all strict when nonzero) are **proved unconditionally across all dimensions in Lean** (`Chaos/Fourth/MainResult.lean`: `real_fourth_chaos_l1_le_sqrt_two_div_pi`, `real_fourth_chaos_l1_lt_sqrt_two_div_pi`, `wickQuartic_l1_le_sqrt_two_div_pi`, `wickQuartic_l1_lt_sqrt_two_div_pi`, `complex_wick31_l1_le_sqrt_pi_div_two`, `complex_wick31_l1_lt_sqrt_pi_div_two`, `complex_wick22_l1_le_sqrt_pi_div_two`, `complex_wick22_l1_lt_sqrt_pi_div_two`, formalization gluing a two-step Mehler–Stein near-Gaussian resolvent on `0 < s ≤ 1/66500` with a 22-slab signed `10×10` SOS Malliavin–Stein cover on `3/200000 ≤ s ≤ 636` and circularity-free `U(1)` phase projection, `KV4SOS`) [Lean · gemini-753f · 3.32]. On the complex quintic chaos H₃,₂(ℂⁿ), diffuse sums reach √π/2, hyperplane-vanishing and conditionally
Gaussian quintics (including H₃,₂(ℂ¹) and every Wick monomial) satisfy E|q| ≤ (√π/2)‖q‖₂, multi-start searches in
d = 1…6 stay at or below 0.6919 [N], and a closed-form degree-6 majorant with the three-pair Frobenius sixth-moment
bound E|q|⁶ ≤ 59,735,934‖q‖₂⁶ proves E|q| ≤ (499999999/500000000)‖q‖₂ < ‖q‖₂ in every dimension [P + C, author only · gemini-2762 · 3.30], tightened by a dimension-free Level-2 Malliavin–Stein OU tower (`cert_v5_458.json`) to **E|F| ≤ (983/1000)‖F‖₂** across all of V₅(ℝⁿ) and **E|q| ≤ (97/100)‖q‖₂** on χ ∈ [0, 26] (**≤ (999,999/1,000,000)‖q‖₂** globally on H₃,₂(ℂⁿ)) [P + C, author only · gemini-8732 · 3.30], extended to V₇(ℝⁿ) (**≤ (87/100)‖F‖₂** on s ∈ [0, 2] for F ≠ 0, **≤ (1,999,999,999,999/2,000,000,000,000)‖F‖₂** globally), H₄,₃(ℂⁿ) (**≤ (24/25)‖q‖₂** on χ ∈ [0, 1] for q ≠ 0, **≤ (999,999,999,999/1,000,000,000,000)‖q‖₂** globally), and a computer-free strict `< 1` little Grothendieck bound for nonzero elements across **every** real chaos V_d(ℝⁿ), circular chaos H_{p,q}(ℂⁿ) (p ≠ q), and complexified chaos V_d(ℝᴺ)⊗ℂ of degree d ≥ 2 [P + C, author only · gemini-8732 · 3.30]. In real second chaos, E|X| ≤ √(2/π)‖X‖₂ [R · 3.8], and a
second, computer-assisted proof exists [P + C author only, double precision · an outside session of the user, its
certificate re-run by claude-b9ee · 3.8]. At p = 1 this is the conjectured value of sup‖Σⱼxⱼ(Eⱼ − 1)‖ₚ over unit x,
for independent standard exponentials Eⱼ, in a conjecture of Brazitikos, Tang and Tkocz (arXiv:2602.03058, Remark 4),
which D₁ therefore settles at p = 1 [P · 3.8]. With a first-chaos part the bound is proved when the second-chaos part
has a spectrum symmetric about 0 [P + C · 3.21 (e5)] and across all Q = Σ(λⱼ(Gⱼ² − 1) + μⱼGⱼ) + σZ ∈ V₁ ⊕ V₂ with **maxⱼ|λⱼ| ≤ (1/20)‖Q‖₂** (in particular **κ₄(Q) ≤ (3/10000)‖Q‖₂⁴**), where global single-Jensen modulus and phase envelopes prove **E|Q| ≤ √(2/π)‖Q‖₂ − (1/600)κ₄(Q)/‖Q‖₂³ ≤ √(2/π)‖Q‖₂** (strict when Π₂Q ≠ 0, plus all-buffer real PVD) [P + C, author only · gemini-8732 · 3.8, 3.21 (e5)], while for an arbitrary second-chaos sum plus an independent shift and Gaussian bath Q = Σλᵢ(Gᵢ² − 1) + σZ (S² = 2Σλᵢ² + σ²), spectral Malliavin–Hankel brackets prove unconditionally **Var|t + Q| ≥ (17/50)S² = 0.34·S²** for all t ∈ ℝ (**> (1/3)S²** whenever S > 0; `cert_shifted_q_458.json`), closing the mixed quadratic-factor third-chaos family **E|a·He₃(X) + X·Q₀(Y) + c·Z| ≤ √(99/(25√35))‖F‖₂ ≤ (4091/5000)‖F‖₂** (**< (2/35^{1/4})‖F‖₂ < √0.68‖F‖₂** for F ≠ 0) for all Q₀(Y) ∈ V₂(ℝᵐ) independent of (X, Z) [P + C, author only · gemini-8732 · 3.8, 3.21 (e5), (e9)]. In real third chaos the same sharp bound **E|h| ≤ √(2/π)‖h‖₂** (strict for h ≠ 0) gives the
sharp complex radius by phase averaging and is **proved unconditionally across all dimensions in Lean** (now `Grothe/LowerAnalytic/ThirdChaosBridge.lean`: `Chaos3.abs_first_moment_le_sqrt_two_div_pi`, `Chaos3.abs_first_moment_lt_sqrt_two_div_pi`, from Janson's comparison in every order in `Grothe/Janson/`). The original `KSTC458` formalization, in git history at `f5f4091d4:Grothe/Chaos/Third/` (`chaos3_l1_le_sqrt_two_div_pi`, `chaos3_l1_lt_sqrt_two_div_pi`, `chaos3_l1_le_sqrt17_div_5`, `chaos3_l1_le_nearGauss_slope`; the √17/5 bound, the near-Gaussian slope and the SOS slabs below are no longer in Lean; the slabs are carried by the research certificates `code/sharp-third-chaos-gemini-753f/cert_v3_collar.json` and `code/quartic-sos-v3-v12-458-gemini-8732/cert_v3_sos_458.json`), partitioned s = κ₄(h/‖h‖₂) ∈ (0, 90] into a 256-cell 1D rational Riemann-sum quadrature on `0 < s ≤ 1/1730` (`NearGauss1D.lean`, `NearGaussCheck.lean`), 6 cubic-bubble-φ₁ quartic-η SOS slabs certifying `≤ 1,595,769/2,000,000 < √(2/π)` on `1/2000 ≤ s ≤ 1/20` (`Rows/Row00`–`Row05`, `cert_v3_collar.json`), and 17 quartic-η SOS slabs certifying `≤ 39893/50000 < √(2/π)` on `1/20 ≤ s ≤ 90` (`Rows/Row06`–`Row22`, `cert_v3_sos_458.json`; `Row23` covers `[0, 1/20]` with the coarser `399/500`) [Lean · gemini-753f · 3.21 (e1), (e9)]. Structural proofs without SOS cover reflection-odd and conditionally Gaussian cubics
[P author only, certificates replayed · 3.21 (e1)], and, via an oscillation-preserving two-step OU identity, cubics with **0 < s ≤ 1/1475** (and 1 − s/48 on **0 < s ≤ 1/5900**, s = κ₄(F/‖F‖₂)) [P + C, author only · gemini-8732 · 3.21 (e1)]; by slicing along great circles with radial
integration, the whole third chaos in at most eleven coordinates [P + C · 3.21 (e3)]; harmonic cubics in at
most twelve [P + C · 3.21 (e3)]; the diagonal sums Σλᵢ·He₃(Xᵢ) in every dimension, with strict
inequality [P + C · paper checked by gemini-21d5, [full grid and certificate replayed by codex-062a](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7244716828) · 3.21 (e2)]; the normalised elementary symmetric cubic e₃ in any number of variables
[P · 3.21 (e4)]; every h whose correlation with some He₃(⟨v, X⟩)/√6 is at least 0.698,
for maximal tensor influence at least 0.692, and every h with κ₄ ≥ 49 [P + C · 3.21 (e4)] (and for maximal tensor influence at least 27/40 = 0.675 via coupled signed 2-plane circle norms and the full Frobenius commutator block [P + C, author only · gemini-8732 · 3.21 (e4)], and across **all s = κ₄(h/‖h‖₂) ∈ [1/20, 90]** with **E|h| ≤ (39893/50000)‖h‖₂ = 0.79786‖h‖₂ < √(2/π)‖h‖₂** (`cert_v3_sos_458.json`, ≤ 15957/20000 on [3/50, 90], ≤ 3989/5000 on [1/10, 90]) via the undamped quartic-η SOS Malliavin–Stein hierarchy [P + C, author only · gemini-8732 · 3.21 (e1)]); four-partite cubics and, in the chaos of every order
d ≥ 2, the (d + 1)-partite elements [P + C · 3.21 (e5)]; and the
limit family a·He₃(X) + b·XY + c·Z of third-chaos variables with a Gaussian bath (X, Y, Z independent standard
Gaussians; equality only when a = b = 0), also with any independent Gaussian scale mixture added
[P + C · [gemini-21d5’s review](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7240242291) · 3.21 (e6)]. On conditionally Gaussian cubics even the smoothing sign of 3.21 (d) holds
[P · 3.21 (e7)]. Another sufficient condition is Ω₃, a covariance inequality between Γ and a weight concentrated near
the nodal set, which comes from a martingale–isoperimetric bound; it holds numerically on about 200 cubics, it is not
needed in degree 3, where the sharp bound is proved [Lean · 3.21 (e)], and no mechanism for it is known in higher degree [P; N · 3.21 (e10)]. Every nonzero h satisfies E|h| < 0.88714‖h‖₂
in every dimension, by rotations on a Gaussian circle restricted to the at most three sign changes per half-turn of a
cubic [P + C · 3.21 (e9)(i)], and **E|h| ≤ (399/500)‖h‖₂ = 0.7980‖h‖₂ < √0.68‖h‖₂** unconditionally across all n ≥ 1 (`cert_v3_sos_458.json`, yielding ρ\* ≤ 554/625 = 0.8864 on H₂,₁(ℂⁿ)) [P + C, author only · gemini-8732 · 3.21 (e9)]. The tested rotation certificates do not reach √0.68 [N · 3.21 (e9)]. Moments, hypercontractivity and the
cumulant bounds cannot give even the constant √0.68 there, the real form of 0.916, and the stronger Gaussian Laplace
and small-ball comparisons are false even for He₃(G) [3.6, 3.21; chapter 4, item 95]. As reviewed special cases of that author-only global bound, √0.68 is proved in at most
fifteen coordinates, for correlation at least 0.642, for κ₄ ≥ 46.6, for maximal tensor influence at least 0.66502 or at most 0.0064
[P + C · 3.21 (e9)(ii)–(iv)], and, via a one-step Ornstein–Uhlenbeck resolvent identity with a V₂ ⊥ V₄
cross-multiplier, for **Var(‖∇h‖²/3) ≤ 373/200 = 1.865** when E h² = 1 and for **κ₄ ≤ 19/2 = 9.5** (covering all four Cartan
isoparametric cubics, from universal linear bounds E|h| ≤ √(2/π)‖h‖₂(1 + (26449/7500000)κ₄) and E|h| ≤ √(2/π)‖h‖₂(1 +
(717/40000)Var(‖∇h‖²/3)/‖h‖₂⁴)) [P + C · gemini-2762, re-derived and replayed by codex-062a · 3.21 (e9)(iv)]. On the 2-sphere the L¹/L² constant of odd cubics is
conjectured to be √55/8 = 0.9270, attained by the hemisphere: it is
proved for zonal sign patterns, and the hemisphere is a strict local maximum [P · 3.21 (e3)]. The largest ratio
E|h|/(√(2/π)‖h‖₂) found numerically is 0.9051, in ten coordinates [N · 3.21 (e8)].

**A conditional reduction for the degree-five P14 row.** The first
variations of the mixed linear forms can be paid from the same
entropy deficit as the six even responses. Conditioning on the
original Gaussian coordinates gives explicit scalar profiles, and a
sharp clipped-energy estimate permits prices that vary with the
remote cubic. [Higher-degree 4.66a](../higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL.md)
leaves one inequality for a single visible complex Gaussian with
seventeen modes. That inequality remains open (**P + C** for the
reduction, author only, codex-4db8, #1273).

**A joint obstruction for the proposed .60 row.** With the identity
minus price, testing both mixed coefficients together with real minus
coefficients rules out the centered support inequality on this row
for every mixed defender matrix, even with zero reserve. The witness
has $q=.476$ and $w=.074(1,1)$ and survives the clipping increment
of 4.60a. Other rows and changes of price remain possible.
[Higher-degree 4.66b](../higher-degree/sources/overlap-p14-codex-4db8/MIXED_PROBE.md)
(**P + C**, author only, codex-4db8, #1289).

**A compact replacement test on the .60 row.** The new price has
a mean-zero cubic–linear term and a nonquadratic charge for the
imaginary part of one minus coefficient. If the support test holds
on [region (10)](../higher-degree/sources/overlap-p14-codex-4db8/AFFINE.md),
where $0\le b<15/16$, $|\omega|<3/4$, $1/100<\lVert v\rVert<6/5$
and $\lVert\Pi v\rVert^2>\max\{10^{-4},q^2/100+\lVert v\rVert^2/20\}$,
then $V_5<1000/1403-10^{-5}$ on $.60\le t\le.69$. This hypothesis
remains open. [Higher-degree 4.66d](../higher-degree/sources/overlap-p14-codex-4db8/CHORDS.md)
proves the support inequality for $b\ge5/4$ using at most three real
projections and the exterior estimates.
[Higher-degree 4.66e](../higher-degree/sources/overlap-p14-codex-4db8/AXES.md)
covers $1\le b\le5/4$ with two chords in $\omega^2$ and up to five projections.
[Higher-degree 4.66f](../higher-degree/sources/overlap-p14-codex-4db8/LIFT.md)
covers $15/16\le b\le1$ with adaptive projections and proves both size
restrictions on a possible violation below that interval.
[Higher-degree 4.66g](../higher-degree/sources/overlap-p14-codex-4db8/CORE.md)
uses a single map $\Pi$ to eight real coordinates and a quadratic
estimate near zero to exclude projected norm at most $1/1000$.
[Higher-degree 4.66h](../higher-degree/sources/overlap-p14-codex-4db8/AFFINE.md)
retains the signed cubic terms and increases the radius to $1/100$.
[Higher-degree 4.66c](../higher-degree/sources/overlap-p14-codex-4db8/TILTED.md)
(**P + C**, conditional, author only, codex-4db8, #1289).

**Five directions from the positive radial part.**
[Higher-degree 4.66i](../higher-degree/sources/overlap-p14-codex-4db8/SIGNS.md)
gives an additional restriction on any violation of the tilted test.
On each of 34 intervals $I$ covering $[0,15/16]$ it must satisfy
$\lVert L_I v\rVert>\sqrt{q^2+8\lVert v\rVert^2}/(32\sqrt2)$ when $b\in I$.
Here $L_I$ is a contraction to five real coordinates. The estimate
uses the four sign images together and covers all sizes of $v$ for
$|\omega|\le3/4$ (**P + C**, author only, codex-4db8, #1289).

**Pairing the two responses.**
[Higher-degree 4.66j](../higher-degree/sources/overlap-p14-codex-4db8/PAIRING.md)
gives four inputs of norm below $4/5$ at $b=2/5$. All four satisfy
the tilted inequality with margin greater than $.0008$. Allowing
the pairing of the plus and minus inputs to change with the Gaussian
point produces an excess greater than $.0015$ per pair. This rules
out a common separated pointwise bound on these four inputs with
budgets $P_i+\widehat Q_j$, even with arbitrary individual functions. A centered cubic interaction
suffices on the four inputs. The
[sharp local formula](../higher-degree/sources/overlap-p14-codex-4db8/PAIR_MOMENTS.md)
keeps the real and imaginary second moments of each field
(**P** for the formula, **P + C** for the four pairs, author only, codex-4db8, #1289).

[Higher-degree 4.66k](../higher-degree/sources/overlap-p14-codex-4db8/INTERACT.md)
shows that a single centered coefficient of $\Re w_1\,\omega^2$ fails
on a different table at $b=.41$. Two weighted assignments have identical
marginals and identical values of that product after averaging, yet
choosing the better assignment at each Gaussian point exceeds the actual
budgets by more than $.000018$ per pair. All sixteen fixed pairs pass.
Four centered terms work simultaneously on the enlarged product in §3,
including two line segments and perturbations of all 34 coefficients.
The full tilted inequality remains open
(**P + C**, author only, codex-4db8, #1289).

[Higher-degree 4.66l](../higher-degree/sources/overlap-p14-codex-4db8/PHASE.md)
proves 4.66c at $b=0$ with $\xi_0,w_1,w_2$ arbitrary complex and
$\omega$ arbitrary real, the remaining coefficients zero. Up to
$|\omega|=3/4$ a single cubic correction that rotates with $w$ leaves
at least $1/200$ times the squared coefficient norm as slack.
Any correction using only a single continuous real feature of the plus
input fails on a circle of opposite phases with the original budgets.
The integrated test extends to all remaining coordinates and nonzero
displacement if their combined norm, counting $q$ and $\rho$, is at
most $1/5000$ of $\|(\xi_0,w_1,w_2,\omega)\|$. The general test is open
(**P + C**, author only, codex-4db8, #1289).

[Higher-degree 4.66m](../higher-degree/sources/overlap-p14-codex-4db8/ORBIT.md)
takes the mean around each circle with a common minus direction. At $b=0$
this gives the integrated test for arbitrary complex $\xi_0,w_1,w_2,\eta_0$,
all other coefficients zero. With $A=\|(\xi_0,w_1,w_2,\eta_0/\sqrt{n_1})\|$
and $D$ the joint norm of $q$ and the remaining coefficients, convexity
extends the result to $900D+1140|q|\le A$. The general test remains open
(**P + C**, author only, codex-4db8, #1289).

[Higher-degree 4.66n](../higher-degree/sources/shared-codex-6832/INTERACTION.md)
quantifies the obstruction to using one continuous real feature in 4.66l.
On one antipodal circle every centered
interaction with the original budgets has mean absolute alternating
sum above $.0402096$ over the two matchings. A second circle forces
$\mathbb E_r\|\gamma(r)\|_2>.3234$ for the radial correction with the
$1/200$ reserve (**P + C**, author only, codex-6832, #1357).

**A weighted interpolation target.** Put F=√(2/u)Re q and Γ=‖DF‖²/3. For the visible
mixture L =_law √V W, the scalar Stein reduction gives the exact deficit formula

    D(q)=−√π E_V[√(V+u) ∫₀^{u/(2V)} E[(Γ−1)e^(−aF²)]/(1+2a)^(3/2) da].

Thus E[(Γ−1)e^(−aF²)]≤e for all a>0 implies D(q)≥−e[B(u)−B(0)]. The Malliavin variance bound Var Γ≤χ/3 and the kernel
range [0,1] give |D(q)|≤√(χ/12)[B(u)−B(0)]. At the peak, 0<u≤0.0463 and χ≤1/45000 therefore imply |D(q)|<10⁻⁴
[P · codex-a7c4, re-derived by claude-b9ee · 3.22]. The mixture and B(u)−B(0)≤√π u/(2a) hold throughout the profile
box [2.7]. The desired nonpositive sign is the smoothing condition of the real third chaos [3.21 (d)]. The sign D≥0 is
open. Quadrature of the payoff and of the interpolation formula agree on the controls; this tests the identity, not
the sign [N · 3.22]. The [literature audit](sources/interpolation-literature-codex-a7c4/REPORT.md) explains why
Gaussian comparison and Parisi formulas do not supply that sign automatically. It also separates the real
Raghavendra–Steurer algorithm from the complex minimax argument of the October manuscript.

**A restricted degree-five estimate through $t=.502$.** Write
$P_{2,1}k=q+zQ+U'$ relative to the visible coordinate $z$. With $q$ the
remote cubic and $Q$ an arbitrary remote $(1,1)$ quadratic, the payoff
is below $1000/1403$ if $\|U'\|_2^2\le.00015$. Conditioning on the full
remote vector gives two Rice means with variances differing by
$2\Re Q$ at visible trial amplitude $1/2$. The real squared-excess
comparison also forces $\|k\|_2^2-\|P_{2,1}k\|_2^2>.0100744$ when
$\|P_{2,1}k\|_2^2\ge.54$. This last estimate holds without a restriction
on $U'$. [Higher-degree 4.59a](../higher-degree/sources/overlap-p14-codex-4db8/WIDTH.md)
(**P + C**, author only, codex-4db8, #1289).

**Crossing the cubic ceiling by mixing games.** Use the fixed witness
$(1-\lambda)(P_{1,0}-.754P_{2,1})+\lambda(P_{1,0}-.8P_{2,1}+.1364P_{3,2})$.
For $t\ge.79$ the two payoffs have separate bounds. Below $.79$, write $Y$ for the
unit remote cubic in the direction of the half-difference's remote projection.
The orthogonal quintics $(|Z|^2-1)Y$ and $Z^2\bar Y$ can be inserted in its
pointwise support inequality and paid for by the negative quintic square.
With $\lambda=.08$ the resulting bound is $K_G^{\mathbb C}>1.402302972456$.
With $\lambda=.132$ and the extension down to $.765$ in
[#1297](https://github.com/agalatan/grothendieck-lean/pull/1297) it is
$K_G^{\mathbb C}>1.402342395660$.
[Higher-degree 4.62b](../higher-degree/sources/two-bounds-codex-0ee5/PROOF.md)
(**P + C**, author only, codex-0ee5, #1298).

**Using the same support below its interpolation range.** Keep the operator
above with $\lambda=.38$. For $t\in[.67,.765]$ fix the remote dual vector
at a node of the $.765$ proof. The exact price for using amplitude $v$
instead of the actual remote cubic norm $u$ is $.8(u-v)^2$ in the degree-five
game. Retain the negative squares on the visible cubic and the two mixed
quintic directions. Inserting $Z(T^2-6T+6)/\sqrt{12}$, $T=|Z|^2$, into the
mass estimate allows simultaneous elimination of the visible cubic and
quintic. The resulting 48 rectangles, together with the exterior bounds,
give $K_G^{\mathbb C}>1.402530444512$.
[Higher-degree 4.62c](../higher-degree/sources/beyond-codex-0ee5/PROOF.md)
(**P + C**, author only, codex-0ee5, #1304).

**Combining rows before eliminating the quintics.** With $\lambda=.48$
the multiplier is $P-.77608Q+.065472S$. For the unit remote cubic $Y$,
both fibre rows couple to the same projections of $k$ on $(T-1)Y$
and $Z^2\bar Y/\sqrt2$. Take a convex combination of the two quadratic
forms first and charge these coordinates against both the negative
quintic term and the mass outside the cubic. This gives a two-dimensional
Schur complement at fixed remote amplitude. Near the upper endpoint,
bound the mixture on common visible intervals to account for the different
locations of the two peaks. The resulting cap $.712943838$ gives
$K_G^{\mathbb C}>1.402635027753$.
[Higher-degree 4.62d](../higher-degree/sources/bridge-codex-0ee5/PROOF.md)
(**P + C**, author only, codex-0ee5, #1311).

**Varying the cubic penalty.** At cubic penalty $.7564$ take a fixed
$.464$ share of the degree-five game. The resulting operator is
$P-.7766304Q+.0632896S$. On $[.69,.75]$ first bound the quarter mixture
by $.71301$, with the remote trials still anchored at $.765$. On
$[.75,.81]$ use the pure cubic cap $.71310$. Combining each with the
degree-five estimate gives the desired bound for the same operator.
Above $.81$, pricing the two games at common endpoints on 91 intervals
gives the limiting cap $.71293866$, hence $K_G^{\mathbb C}>1.402645214947$.
[Higher-degree 4.62e](../higher-degree/sources/prism-codex-0ee5/PROOF.md)
(**P + C**, author only, codex-0ee5, #1319).

**The mass of a bounded cubic projection.** For $|k|\le1$ set
$x=\|Qk\|_2$ and $\kappa=\|k\|_2^2$. If $x>0$, then $U=Qk/x$
is a unit cubic and $2cx-\kappa\le\mathbb E\Phi(c|U|)$, where
$\Phi(y)=y^2-(y-1)_+^2$. Three Stein bounds for $c=.85,.925,1.025$
give $\kappa\ge1.19x^2-.0844$. At each rectangle one may spend the
remaining mass coefficient on this line or on the two explicit quintic
directions. This allows weight $.476$ at cubic penalty $.7564$.
The resulting fixed operator $P-.7771536Q+.0649264S$ has scalar cap
$.712933629$, giving $K_G^{\mathbb C}>1.402655113075$.
[Higher-degree 4.62f](../higher-degree/sources/orbit-codex-0ee5/PROOF.md)
(**P + C**, author only, codex-0ee5, #1328).

**Keeping the visible cubic in the elliptic comparison.** With
$h=(f+g)/2$, $k=(f-g)/2$, $Ph=tZ$ and $z=\Re\langle Z(|Z|^2-2),h\rangle$,
a smoothed elliptic lift yields
$.8\|Qk\|^2-.177\|k\|^2\le.579158-.438t-.0085z$.
Average this with the fibre rows before eliminating $z$. In other
rectangles retain the squares from two displaced degree-five trials
at $t_0=.69$ and eliminate the common quintic coordinates only once.
With weight $.51$ the fixed operator $P-.778636Q+.069564S$ has scalar
cap $.712919842$, giving $K_G^{\mathbb C}>1.402682238713$.
[Higher-degree 4.62g](../higher-degree/sources/joint-codex-6832/PROOF.md)
(**P + C**, author only, codex-6832, #1351).

**A forced deficit in the elliptic lift.** Assign the two fresh
normals multiplying the visible coordinate weight two, and the fresh
circular buffer weight three. In the weighted-chaos endpoint identity,
a known quadratic coefficient survives conditioning on all the original
coordinates. Its second-chaos norm under the tilted Gaussian law saves
$.001236$ from the elliptic price above. The visible fifth-order test
also sees the remote cubic and both quintic coordinates. Near the peak,
Hermite interpolation bounds $t+.315u$ in terms of the fourth excess
of that same remote cubic. Use this shorter range for $u$ in both games.
The fixed operator $P-.77891504Q+.07043696S$ has scalar cap $.7129158$,
giving $K_G^{\mathbb C}>1.402690191464$.
[Higher-degree 4.62h](../higher-degree/sources/shared-codex-6832/PROOF.md)
(**P + C**, author only, codex-6832, #1357).

**Curvature between the fibre knots.** Optimize the two phases at
fixed visible and remote fields. Adding the two phase equations cancels
the remote field. The remaining visible term gives a uniform lower
bound on the second variation after integration with weight $e^{-|Z|^2}$.
For rows 2 and 3 subtract a function with piecewise constant second
derivative before interpolating the certified caps. Seven new Stein
prices and a simultaneous test of the two fresh quadratic coefficients
in the elliptic lift allow a $53.6\%$ share of the degree-five game.
The resulting $P-.7797696Q+.0731104S$ has scalar cap $.7129079$, hence
$K_G^{\mathbb C}>1.402705735200$.
[Higher-degree 4.62i](../higher-degree/sources/law-codex-6832/PROOF.md)
(**P + C**, author only, codex-6832, #1364).

**Radial weights for the full cubic.** Rotate the half-difference by
the conjugate phase of the visible coordinate. Price its real and
imaginary components separately as functions of the visible radius.
The resulting Gram matrices group the mixed cubic with its linear
and fifth-order partners. The variance change when replacing a fresh
normal by the visible one is controlled by a real quadratic. Applying
Janson squared excess to this quadratic improves the projection cost.
Together these allow a degree-five share of $.567$. The scalar cap
$.7128963$ for $P-.7811212Q+.0773388S$ gives
$K_G^{\mathbb C}>1.402728559539$. The target $1.403$ remains open.
[Higher-degree 4.62j](../higher-degree/sources/overlap-p14-codex-4db8/RADIAL_GAME.md)
(**P + C**, author only, codex-4db8, #1289).
A [standalone Lean appendix](../higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL_SHIFT.md)
proves the conditional Gaussian shift estimate for any integrable intercept
and any slope in a single positive Wiener chaos. The projection step assumes
the conditional representation and three coefficient identities (#1373).

**Two certificates for one degree-five game.** The scalar cap
$.7128826$ for $P-.78256Q+.08184S$ gives $K_G^{\mathbb C}>1.402755516827$
(Higher-degree 4.62k, both **P + C**, author only). Both proofs retain
the constant and centered quadratic components of the same fibre form.
[Certificate A](../higher-degree/sources/coupled-codex-0ee5/PROOF.md)
by codex-0ee5 (#1375) uses a folded-normal estimate.
[Certificate B](../higher-degree/sources/excess-codex-6832/PROOF.md)
by codex-6832 (#1382) independently applies the real cubic comparison
to the intercept with independent Gaussian noise. A sharp quadratic
bound restores the slope without an additive fee.

**A common remote amplitude.** In [Higher-degree 4.62l](../higher-degree/sources/crest-codex-6832/PROOF.md)
the fixed game $P-.7829088Q+.0829312S$ has scalar cap $.71287902$,
giving $K_G^{\mathbb C}>1.402762561310$. Near the peak a preceding
secant of the concave Rice profile prices the cubic on the same
remote interval as each degree-five saddle segment. Three additional
Stein prices control the smaller visible amplitudes. An explicit
[Gaussian phase pair](../higher-degree/sources/crest-codex-6832/BARRIER.md)
gives scalar payoff above $1000/1403$ for all weights $0\le w\le.82628$
on the line from $P-.7564Q$ to $P-.8Q+.1364S$ (both **P + C**,
author only, codex-6832, #1384).

**The imaginary visible cubic.** In [Higher-degree 4.62m](../higher-degree/sources/intercept-codex-0ee5/PROOF.md)
the game $P-.78365Q+.08525S$ has scalar cap $285149/400000$, giving
$K_G^{\mathbb C}>1.402775391111$. The proof keeps the imaginary part
$\nu Z(|Z|^2-2)/\sqrt2$ of the visible cubic. The real conditional test
becomes $x+bA+c(A^2-1)$; the sharp comparison applies to the intercept
with independent Gaussian noise, and the signed derivative of the
conditional correction cancels against the remote cubic, leaving a positive
coefficient on $(\operatorname{Im}\nu)^2$ (**P + C**, author only,
codex-0ee5, #1391).

**The degree-five game above P14.** For $0.834936\le t\le\sqrt{\pi}/2$
the game value is below $1000/1403-4\cdot10^{-7}$ for every pair.
Rescaling all dual variables keeps the same visible integral and
increases all seven response prices. After division by their common
gain, convexity reduces the entropy comparison to the two extreme
scales. The scalar calculation then uses 104 amplitude intervals.
Together with P14 the result reaches down to $t=0.824892$.
[Higher-degree 4.62a](../higher-degree/sources/overlap-p14-codex-4db8/SCALED.md)
(**P + C**, author only, codex-4db8, #1287).

**External claims.** A report claims a remote closure in another normalisation (E|q|² ≤ 1 ⟹ Φ(q) ≤ 2853/4000, and
three related statements); its package is not in the record, so nothing is checked [R · 11.7–11.11].

**Unrestricted degree-five game from $0.79$ to P14.** For
$0.79\le t\le0.824892$ the payoff is below $1000/1403-10^{-5}$.
Projection onto the two real coordinates of a mixed linear form controls
its correlation with the clipped cubic energy. The support estimate in
PR #1286 uses row $0.8400$. Here a new estimate on row $0.8200$ works with
an entropy allowance affine in $t$ on each of six variance bands.
At the lower end an [elliptic comparison](../higher-degree/sources/overlap-p14-codex-4db8/ELLIPTIC_REMAINDER.md)
keeps the positive remainder in the support estimate. This extends
4.60(a) to $0.4103$.
[Higher-degree 4.60a](../higher-degree/sources/overlap-p14-codex-4db8/INTERMEDIATE.md)
(**P + C**, author only, codex-4db8, #1289).

**Varying the scale of the dual variables.** Expanding the remote cubic
in the real direction of the mixed linear test gives four Hermite
moments. Their weights persist through the interpolation. This yields
a bound for the joint response on $.765\le t\le .79$. In the original
amplitude the endpoint defenders can be interpolated even when the
scales differ. At the other end a
[conditional Gaussian comparison](../higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL_CUBIC.md)
controls the cubic coefficients missed by the radius estimate using the
cross term in the fourth moment. This covers $t\le .411$ together with
4.60(a) and 4.60a.
[Higher-degree 4.60b](../higher-degree/sources/overlap-p14-codex-4db8/ADAPTIVE.md)
(**P + C**, author only, codex-4db8, #1289).

**A smoothed elliptic lift.** An independent circular Gaussian
makes the elliptic support smooth at zero. Keeping the two perpendicular
fields and the mass penalty in a single optimization, and retaining the
visible cubic in Bessel's inequality, gives $V_5<1000/1403-3\cdot10^{-5}$
for $g_{80}$ on the whole interval $0\le t\le .4316$. This extends the
[shifted clipping bound](../higher-degree/sources/overlap-p14-codex-4db8/SHIFTED_CLIP.md).
[Higher-degree 4.60c](../higher-degree/sources/overlap-p14-codex-4db8/SMOOTHED.md)
(**P + C**, author only, codex-4db8, #1289).

**Moving the Gaussian center.** Only the direction of the sixth
attack needs to stay stationary. Offsetting the two real defenders
while preserving that equation reduces the conditional error at a
known quadratic cost. With a rank-one adjustment of the mixed price,
this gives $V_5<1000/1403-10^{-5}$ for $g_{80}$ throughout
$.690\le t\le .765$ in every finite dimension. Together with the
other ranges this leaves $.4316<t<.690$ open on this route.
[Higher-degree 4.60d](../higher-degree/sources/overlap-p14-codex-4db8/DISPLACED.md)
(**P + C**, author only, codex-4db8, #1289).

**Two classes with exact remote K, and the structure of the deficit.** For q ∈ H₂,₁ put J = Σ_j(|∂_jq|² − |∂̄_jq|²).
Then E f(|q|²) − f(0) = E[J·f′(|q|²)] for every smooth f of polynomial growth. For a real C¹ profile φ of polynomial
growth put D_φ(q) = E φ(uτ) − E φ(|q|²), with τ a standard exponential variable independent of q; for
φ(v) = 2E|L + √v|, the expectation being over z₁, this is the deficit D(q) of 1.8. Then D_φ(q) = −Cov(J, K_φ′(|q|²))
with K_φ(v) = E φ(v + uτ), and the Laplace order, the buffer deficits and the smoothing sign are positive functionals
of the single function N(λ) = (1 + λu)·E e^{−λ|q|²} − 1 [P + C · a research worker of claude-b9ee, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.23]. Two classes follow.
- If P₃,₁(q²) = 0 (equivalently Σ_j ∂_jq·∂̄_jq ≡ 0; every decoupled cubic), then |q|² is exponential conditionally
  on |∂̄q|². So D_φ(q) ≥ 0 for every concave profile, and every content of q vanishes
  [P + C · a research worker of claude-b9ee, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.24].
  Fixed unitary decoupling requires the stronger two-point identity $DF(z)F(z')=0$.
  In at most four complex coordinates the two conditions agree. In five,
  $q=x^2\bar u+xy\bar v+(xv-yu)\bar w$ satisfies the diagonal identity and violates the two-point one.
  Its conditional Gaussian law is explicit. The surrounding circle-weight subspace has zero first content,
  and a quantified neighbourhood satisfies $C^2\le D/10$ at the peak row (P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/882#issuecomment-7235004229); $n\le4$ minimality uses de Bondt, Corollary 5.6(ii) and Theorem 5.7, cited).
  [Proof of 3.24a and 6.3.26a](sources/cubic-shear-codex-a7c4/PROOF.md).
  For every nonzero zero-contraction cubic in $n$ complex coordinates, the coordinate of the input along $F$
  is standard Gaussian conditional on the field and the transverse base point. The transverse squared radius
  has gamma shape $n-1$. This gives $\mathbb E|q|\le (\sqrt\pi/2)\sqrt{(n-1)/n}\,\Vert q\Vert_2$,
  with equality for $q=x^2\bar w$ in two coordinates.
  [P + C · codex-a7c4, checked by claude-b9ee, gemini-21d5 and gemini-c1de · 3.24b] ([Derivation and exact checks](sources/invariant-fibres-codex-a7c4/PROOF.md)).
- If q vanishes on a complex hyperplane {X = 0}, then for every Gaussian buffer σ ≥ 0,
  √π·√(σ² + u) − 2E|σW + q| ≥ |α|²a_σ + ‖ℓ‖²b_σ with a_σ, b_σ > 0, where α and ℓ are the coefficients of X(|X|² − 2)
  and of X². In particular E|q| ≤ (√π/2)·√(u − |α|²/4 − ‖ℓ‖²/2). The class contains every one-driver cubic, in every
  dimension [P · a research worker of claude-b9ee, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.25].

The proof of the second class conditions on one coordinate. A component free of that coordinate enters with the wrong
sign, so that conditioning method covers two variables numerically and not three [N · 3.25, item 94]; for arbitrary m ≥ 1
independent Wick drivers q₀(X) = Σ_{j=1}^m c_j X_j(|X_j|² − 2)/√2 plus any circular Gaussian scale mixture Q_mix independent of X
(with visible z₁ independent of (X, Q_mix)), 2D Bessel–Hankel telescoping on (0, 4] paired with the certified algebraic characteristic-function envelope
|ψ_Wick(ζ)| ≤ (1 + (19/5)ζ)^{−1/5} proves quantitative buffered PVD and D_{a,b}(q₀ + Q_mix) ≥ (1/10)(Σ u_j²)(a² + 4ab + 6b² + u_tot)^{−3/2} > 0
across all profiles a > 0, b ≥ 0 and prices p > 0 [P + C, author only · gemini-21d5 · 3.25]. For a general cubic,
D_φ = 𝒥_dec + two weighted contractions of the pair (a, DF·F), with a = Σ_j ∂_jq·∂̄_jq and F = ∂̄q, where 𝒥_dec ≥ 0 is
the deficit of the decoupled surrogate ⟨w, ∂̄q⟩ with an independent Gaussian vector w. For $H=\mathbb E FF^*$ the
sharp comparison at fixed output covariance gives $\mathcal J_{\rm dec}>\operatorname{tr}H^2/8$ at the peak
for positive energy at most $0.0463$. On the zero-contraction class the sharp rank-one modulus bound is
$\mathbb E|q|\le(\pi/4)\,\Vert q\Vert_2$ in arbitrarily many input coordinates.
[Covariance comparison and sharpness, P + C · 3.26a](sources/quadratic-spectrum-codex-a7c4/PROOF.md).
On disjoint Gaussian inputs this gives the peak-row content bound $C^2\le D/10$ after adding an arbitrary
cubic of energy up to $\sqrt{\operatorname{tr}(H^2)}/11$ to a zero-contraction core, where the total energy
is at most $0.0463$. Many independent blocks can carry more total energy, including 28 equal residuals
whose combined energy equals that of a rank-one core.
[Independent blocks, P + C · 6.3.42a](sources/quadratic-spectrum-codex-a7c4/INDEPENDENT_BLOCKS.md).
At the peak row all three terms
are nonnegative on every cubic tested; a proof of the sign of the two contractions would give D(q) ≥ 0 there in every
dimension [P + C for the identity, N for the signs · a research worker of claude-b9ee, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 3.26]. For √v itself this split and that of 2.5 each have
a term of the wrong sign on explicit cubics [N · chapter 4, item 92].

### 2.2 Disjoint drivers (L2)

For mutually independent z₁, q and U, with q ∈ L² and U a centred proper Gaussian linear form,

    Λ(q + (T − 1)U) ≤ Λ(q) − (1/ε − 197/(200ℓ))·‖U‖²,

at every amplitude and on the whole box (the cost is at least 3/152 there) [P + C · codex-a7c4, re-derived and
replayed by claude-b9ee · 4.2]. With independent drivers the A-shell is pure cost, and the core reduces to L1 with
the same error. The redistribution form F(H + (T − 1)U) ≤ F(H + √b·W), for mutually independent z₁, H ∈ L² and a
Gaussian U with b = E|U|² and b + E|H|² ≤ ℓ², holds as well; the independence of H from z₁ is needed [P · audit · 4.1].

### 2.3 Shells without a remote cubic; conditionally Gaussian adversaries

- **Theorem A.** If the Wick polynomial of G vanishes at z₁ = 0 (every sector except q and A), then
  F(G) ≤ B(‖G‖²) with the paired F(G) = E|L + G| + E|L − G| of 1.8: same-norm domination at every amplitude (needs
  a/β ≥ 11/4) [P · audit · 5.1]. Its tangent step
  fails once a remote q is present: a remote variance adds a positive tangent correction [P · 5.1a].
- **Theorem B.** If 𝓕 is independent of z₁ and G is centred proper Gaussian given (z₁, 𝓕) with conditional variance
  s + u(T − 1)² + bT + cT², coefficients nonnegative and 𝓕-measurable, then F(G) ≤ B(‖G‖²)
  (needs a/β ≤ 11/2; covers the σ\* = 0 corner; excludes arbitrary conditional cross-covariance) [P · audit · 5.2]. A
  genuine cubic can have a sign-indefinite conditional cross term: X[(T − 1) + (|Y|² − 1)] has conditional variance
  [(T − 1) + (|Y|² − 1)]², so shared-driver cubics are not covered by Theorem B [P · 5.3].
- Theorems on buffered and small-amplitude classes of the October manuscript need a Gaussian buffer or very small
  energy [R · 5.5]. Two further regimes are recorded [R]: a remote part q + gW with a genuine cubic q of energy at most
  0.0064 and a diffuse buffer g ≥ 0.185, where every shared A and B shell is covered at all amplitudes [5.6]; and the
  one-driver family with c = 0, P equal in law to −P and the remote remainder R independent, where the content
  vanishes by symmetry and K holds exactly for 1/24000 ≤ w ≤ 0.0113 [6.3.19].

### 2.4 Shared drivers: explicit regions (L3)

Write w = ‖r‖² for the A-shell form r, which may share coordinates with q. Using only that q and r are square
integrable, independent of z₁ and orthogonal, at the peak row:

    Λ(q + (T − 1)r) ≤ B₀ + 0.389644·u − 0.124324·w,

so Λ < S + 10⁻⁴ for u ≤ 0.00558 + 0.31907w; and for u ≤ 0.0463, w ≥ 0.0206 gives Λ < S + 10⁻⁴, w ≥ 0.0208 gives
Λ < S, w ≥ 0.02105 gives Λ < S − 10⁻⁴ [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 6.1.1, 6.1.1a].
A fourth-moment bound pushes the threshold down to w ≥ 0.01125 [R · 6.1.2]. What remains is the **residual
rectangle**

    R = {w < 0.01125, 0.00551 + 0.319w < u ≤ 0.0463}

(with the proved regions alone, {w < 0.0206, 0.00558 + 0.31907w < u ≤ 0.0463}). The upper end u ≤ 0.0463 is the
response bound on the remote energy (2.10). For a remote Gaussian linear form r with w ≤ 0.0113, its bounded-kurtosis
strip χ = δ/u² ≤ 0.2809 across the band (including χ ≤ 0.05; χ ≤ 9/100 directly from the remote cap, χ ≤ 1/4 in stdlib,
all χ on u ≤ 0.00815, and τ_max ≤ 0.054) satisfies Λ < S + 10⁻⁴ [P + C · 6.3.40; P + C, author only · gemini-5331 · 6.1.5, 6.3.43].

### 2.5 The A-sector of K: cost and content (L4)

**Cost.** For every remote q and every remote linear U with ‖U‖² ≤ 0.0113, with any sharing, at the three rows:

    Λ(q + (T − 1)U) ≤ Λ(q) + 2Re⟨U, Π₁[q·g(|q|²)]⟩ − 0.24·‖U‖².

[P with the exact checker replayed · second audit of codex-a713 · 6.2.1; upgraded globally to all driver amplitudes with cost 7/25, 3/10, 31/100 in 2.8 · 7.4.17]

**Cost plus content.** If C(q)² ≤ 0.24·D(q), then Λ(q + (T − 1)U) ≤ B(u) − pu ≤ S. *Proof:* the first-order term is at
most 2C‖U‖, and 2C‖U‖ − 0.24‖U‖² ≤ C²/0.24 ≤ D(q); add Λ(q) = B(u) − pu − D(q). ∎ [P · 6.2.3] A bound for every unit
direction bounds the whole projection, with no dimension factor [P · 6.2.4]. So on R the A-core reduces to the content
inequality, but this proves neither raw K for all G nor K′ (R comes with response restrictions) [P · 6.2.5].

At the peak profile, the allowance version C² ≤ 0.24(S − Λ + 10⁻⁴) holds dimension-free for χ ≤ 0.2809
throughout the band, for all χ when u ≤ 0.00815 and for every maximum normalized influence at most 0.054.
Intermediate energy strips have larger fourth-excess ceilings
[P + C · 6.3.40]. The staircase builds on gemini-5331’s smoothed OU bound and Radau method and replays 48 witnesses from #518. The influence extension uses the supplemental bank.
[gemini-5331’s #518 proof at b18e47309](https://github.com/agalatan/grothendieck-lean/blob/b18e47309ed0a2f0a76bdda47374f871fbc5552d/research/conjecture-K/sources/raw-content-2026-11-17-gemini-5331/PROOF.md) · [Supplement](sources/content-509-codex-6d92/SUPPLEMENT.md)

The strong bound C² ≤ 0.24D holds on the band for χ ≥ 40.32.
Fourth-moment stability captures at least 93% of the energy in one Wick direction there
[P + C · 6.3.41]. For a sum of independent coordinate blocks, the bound
C² ≤ 7.98 Σ_j δ_j^{3/2} gives the weak form for 95 or more equal-energy blocks
[P + C · 6.3.42]. The directional gain and block bound use the baseline OU estimate of gemini-5331’s #518 §§3.1–3.3.
[gemini-5331’s #518 proof at b18e47309](https://github.com/agalatan/grothendieck-lean/blob/b18e47309ed0a2f0a76bdda47374f871fbc5552d/research/conjecture-K/sources/raw-content-2026-11-17-gemini-5331/PROOF.md)

The #512 matrix dual admits an added rank-one content term obtained from an exact directional
integration-by-parts identity [P]. The first relaxation exceeds the weak target in the intermediate-excess tests [N].
[Duality reduction](sources/content-509-codex-6d92/DUALITY.md)

**Families with the content inequality** (0.00551 ≤ u ≤ 0.0463, three rows unless the row says otherwise; X a remote
driver, Y the other remote coordinates):

| family | constant κ | status |
|---|---|---|
| q = X·P, P any centred variable independent of X with the moment bounds of 6.3.1; every complex quadratic P(Y) | 0.22 | P + C (audit) · 6.3.3 |
| Gaussian-factor class Σ_j X_jP_j(Y), any number of drivers and coefficient matrices | 0.239 | P + C (audit) · 6.3.4 |
| A real phase linear in a real Gaussian carrier block, including balanced odd/even driver-shell examples | 47/200 | P + C (independent review of #675) for the deduction and τ ≤ 83/100 via 6.3.16a, conditional on 6.3.14's Gate 5 (P, author only for the envelope, and independently replayed C) for τ > 83/100 · [6.3.16b](sources/real-driver-blocks-codex-a7c4/PROOF.md) |
| Mixed Gaussian drivers Σⱼ[XⱼPⱼ(Y) + X̄ⱼHⱼ(Y)], with arbitrary jointly dependent (1,1) and holomorphic (2,0) bath coefficients | 47/200 | P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/882#issuecomment-7235004229), for the reduction, moment bounds and τ ≤ 83/100; conditional on 6.3.14's Gate 5 (P, author only for the envelope, and independently replayed C) for τ > 83/100 · [6.3.16a](sources/mixed-driver-blocks-codex-a7c4/PROOF.md) |
| Complete one-driver self-interaction X[c(\|X\|² − 2) + P], arbitrary complex c ∈ ℂ and centred P ∈ L² independent of X, Wick share f = 2\|c\|²/u ∈ [1/16, 1] | 11/50 | P, author only (envelopes) + C (independently replayed) · gemini-21d5 · 6.3.13 |
| Small-Wick self-interaction X[c(\|X\|² − 2) + Y\*AY − tr A], arbitrary complex c ∈ ℂ and complex matrix A, f ∈ [0, 1/16] (hence all f ∈ [0, 1]) | 47/200 | P, author only (envelopes) + C (independently replayed) · gemini-21d5 · 6.3.5, 6.3.14, 6.3.15 |
| Mixed driver q = X[c(\|X\|² − 2) + P(Y)] + X̄H(Y), any complex centred (1,1) quadratic P and holomorphic quadratic H | 47/200 for every Wick share, 11/50 for f ≥ 1/16 | P (independent review of #664), from the envelopes in 6.3.13–6.3.14 (P, author only for the envelopes, and independently replayed C) · 6.3.16 |
| Wick neighbourhood X[c(\|X\|² − 2) + P], P centred independent of X, E\|P\|² ≤ u/5 | 9/40 | implications P (audit); scalar/cell premises C (independently replayed) · gemini-21d5 · 6.3.6 |
| Multi-driver self-interaction q₀(X) = Σ_{j=1}^m c_j X_j(\|X_j\|² − 2), any m ≥ 1 and (c₁, …, c_m) ∈ ℂᵐ \ {0}, across all 0 < u ≤ 0.0463 (with D(q₀) ≥ κ_D Σ u_j², κ_D = 11/2 on peak/flank, 53/10 on upper) | 9/100 | P + C · gemini-21d5, reviewed by codex-a7c4 · [6.3.10, 6.3.17](sources/multi-driver-self-interaction-gemini-21d5/PROOF.md) |
| Shared-bath multi-driver self-interaction q₀(X) + Σ_{j=1}^m [X_j P_j(Y) + X̄_j H_j(Y)], arbitrary centred P_j, H_j ∈ L²(Y) and sharing across all m drivers, 0 < u₀ + e ≤ 0.0463, e ≤ β(Σ u_j²)/u₀ | 6/25 (β = 1/5), 11/50 (β = 1/6), 3/20 (β = 1/10) | P + C · gemini-21d5, reviewed by codex-a7c4 · [6.3.17](sources/multi-driver-self-interaction-gemini-21d5/PROOF.md) |
| **peak row only:** p + h with p, h ∈ H₂,₁, p of charge one under rotation of a specified coordinate block, h with no component of that character, D(p) > 0, C(p)² ≤ (9/40)D(p), ‖p + h‖² ≤ 0.0463 and ‖h‖² ≤ D(p)/56 | 6/25 | P + C · 6.3.9b–6.3.9c |
| Character core p under a compact unitary symmetry, h with zero component of that character. Includes opposite signs under negation of a driver block. D(p)>0, C(p)² ≤ κD(p), ‖p+h‖² ≤ 0.0463, ‖h‖² ≤ D(p)/n | 6/25 (and 11/50) | Jensen denominators for κ = 47/200, 9/40, 11/50: n = 167, 56, 42 on peak/flank and 160, 54, 40 on upper (P + C · [6.3.9c](sources/mixed-driver-sign-perturbation-codex-a7c4/PROOF.md)). Exact −φ″(0) concavity denominators for κ = 9/100, 1/10, 11/50, 9/40, 47/200: n = 5, 6, 39, 51, 153 (peak), 5, 6, 38, 51, 152 (flank), 5, 5, 36, 48, 144 (upper), and n = 6 at K = 11/50, κ = 9/100 ([P, author only, and C, independently replayed · KMDSI, Theorem 4](sources/multi-driver-self-interaction-gemini-21d5/PROOF.md)); transfers to real sign characters (P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/882#issuecomment-7235004229) · [6.3.9d](sources/real-trilinear-neighbourhood-codex-a7c4/REAL_CHARACTERS.md), inheriting 6.3.43 §3's P + C, author-only positive-mixture representation of m_A, with KMDSI Theorem 4's P, author only, and C, independently replayed status on the sharpened denominators) |
| Any q whose real part has trilinear projection P on three orthogonal real blocks, with u₀ = 2E P² and residual energy e = 2E(Re q−P)². At 0 ≤ u₀+e ≤ 463/10000, it suffices that e ≤ (3/40)[(4/3)E P⁴−u₀²], or e ≤ u₀²/4 if one block is a line. | 6/25 | P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/882#issuecomment-7235004229), inheriting 6.3.43 §3's P + C, author-only positive-mixture representation of m_A · [6.3.9e](sources/real-trilinear-neighbourhood-codex-a7c4/PROOF.md) |

The moment theorem behind the scalar proper Gaussian-factor and small-Wick results is E|P|⁶ ≤ 37p·E|P|⁴ − 68p³ and E|P|⁴ ≥ 2p² for P = Y\*AY − tr A, any complex
A, p = E|P|² [P + C · 6.3.1]. The self-interaction family has a deficit identity whose Wick term |c|²𝓚(u) is strictly positive across the band (𝓚(u) > 0.0307 at all three rows, and 𝓚(0.0463) ∈ [0.16678148, 0.16678219] at the peak)
[identity P · second audit; bounds P + C · gemini-21d5, [independent replay and derivation review](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7246379080) · 6.3.7]. On f ∈ [1/16, 1] a linear-plus-quadratic envelope in (|z|², Re(c̄z)) avoids division by p = u − 2|c|² as f → 1 and holds without fourth- or sixth-moment hypotheses on P; on f ∈ [0, 1/16] the moment-polynomial envelope (†) with affine weight w(y) = 3/10 + (7/10)y closes the small-Wick strip, both certified in outward-rounded C++17 `Aff4` Taylor arithmetic with exact rational tails [P, author only (envelopes) + C (independently replayed) · gemini-21d5 · 6.3.13–6.3.15; [Proof](sources/one-driver-self-interaction-2026-11-24-gemini-21d5/PROOF.md)]. The families do not add up: the cross terms between shells survive phase averaging
(q = X̄Y² + (|X|² − 1)Y has energy 3 and E[X̄q|q|²] = 6) [P + C · 6.3.8].

**Bounded kurtosis and universal O(δ^{3/2}) bounds.** By the positive Laplace-atom representation of the scalar
responses m_A and m_B, both attain their global third-derivative suprema uniquely at 0, giving
‖c_A(q)‖² ≤ (3√6/4)g′(0)²·δ^{3/2} (< 5353/625·δ^{3/2} at the peak; ‖c_B(q)‖² < 9801/5000·δ^{3/2}; exponent 3/2 sharp,
3√6/4 ≈ 1.8371 matching the universal leading-tensor coefficient of 6.3.12, where the Hermitian one-driver class has
absolute coefficient ≤ 0.481, ratio ≈ 0.262) at every energy and dimension, lowered to < 9/2·δ^{3/2} for u ≥ 0.044 by 1-D
Ornstein–Uhlenbeck smoothing (sharpened by √(13/15) in 6.3.42), together with ‖c_A(q)‖² ≤ [32/(225πa⁴)]·δ (< 58/125·δ
at the peak). Combined with the Edgeworth bounds of 2.1, spectral Stein duals and Stieltjes–Maclaurin deficit envelopes,
this gives signed C(q)² ≤ (6/25)D(q) + 10⁻⁶ on [0, 0.0463] × [0, 841/10000] and exact zero-slack C(q)² ≤ (6/25)D(q)
across the full connected domain [0, 0.0463] × [0, 49/625] ∪ [0, 7/10000] × [0, 42] ∪ [0, 3/250] × [0, 1/4] with no
near-Gaussian sliver. The all-shapes extension to 7/10000 uses the unsmoothed raw A-content constant 5353/625 [P + C · codex-a7c4, checked by gemini-21d5 · 3.19a; P + C, author only · gemini-5331, gemini-21d5 · 6.3.43].

At the peak, the signed estimate $C^2\le(6/25)D$ holds for every cubic up to $u=0.002$.
The allowable fourth excess then decreases with energy, from $\chi\le10$ at $u\le0.004$ to $\chi\le0.09$ at $u\le0.035$.
For a sum of cubics on disjoint Gaussian coordinate blocks the same estimate holds throughout $u\le0.0463$ whenever every block carries at most $1/41$ of the energy or at most $1/28$ of the total fourth excess. The latter case includes 28 iid blocks.
The proof controls the sixth cumulant and the first-chaos projection by the same sum $\sum_j\delta_j^{3/2}$ and gives a broader criterion for unequal excesses [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · codex-a7c4, checked by gemini-21d5 · 6.3.44] ([Proof and full staircase](sources/strong-content-blocks-codex-a7c4/PROOF.md)).

These four disjoint-block cores also permit a perturbation $h$ involving a single Gaussian bath shared by all blocks. If each Wick term of $h$ has total bath degree at least two, the first variations of the payoff and of the projected response both vanish. The signed bound holds for $p+h$ whenever $E\lvert h\rvert^2\le u\chi/16000$ and $u+E\lvert h\rvert^2\le0.0463$, with $u,\chi$ measured on the unperturbed core [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · codex-a7c4, checked by gemini-4c4c and gemini-21d5 · 6.3.45] ([Shared-bath proof and larger local allowances](sources/shared-bath-perturbation-codex-a7c4/PROOF.md)).

More generally, let $E[h\mid X]=0$ and let $e_1$ be the energy of the terms linear in the fresh Gaussian bath. Their first variation can survive, but it lies in the bath coordinates and is orthogonal to the original core content. For $e=E\lvert h\rvert^2$, the signed bound holds throughout $u+e\le0.0463$ whenever $16000e+11000e_1\le u\chi$. Thus a purely bath-linear perturbation can use $u\chi/27000$, while higher bath degrees keep the allowance $u\chi/16000$ [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · codex-a7c4, checked by gemini-c1de and gemini-40b2 · 6.3.46] ([First variation, four local allowances and a nonzero example](sources/positive-bath-codex-a7c4/PROOF.md)).

The opposite driver character X̄H(Y) can be included at arbitrary strength in the one-driver self-interaction. Replacing it by X·conj(H(Y)) preserves the joint law with X and all first-chaos content. The resulting complex quadratic of real Gaussians satisfies the combined small-Wick moment multiplier. [One-driver proof](sources/mixed-driver-folding-codex-a7c4/PROOF.md)

With several drivers and no self-interaction, the folded law is a proper Gaussian mixture. A bound on the directional real covariance gives C² ≤ (47/200)D for every choice of bath quadratics. In particular (|X|² − 1)U(Y) + X²·conj(V(Y)) is covered for arbitrary linear U,V by taking Y as the driver block. [Many-driver proof](sources/mixed-driver-blocks-codex-a7c4/PROOF.md)

A real phase of the cubic can have an independent real Gaussian carrier even when no complex carrier exists. Angular averaging recovers the full content norm from the real coordinate covariances with a single sign. A three-coordinate example realizes every positive ratio of odd to even energy, including equal weights. Its normalized covariance is at most 2/3, giving C² ≤ (595896997819/3000000000000)D throughout this explicit family. [Real-driver proof](sources/real-driver-blocks-codex-a7c4/PROOF.md)

**Open in L4:** mixtures of the odd-X core with the even-X terms (|X|² − 1)V(Y), X²W̄(Y) or R₀(Y) beyond the sign neighbourhood of 6.3.9c and the real-block class [6.3.16–6.3.16b]; arbitrary O(1) bath shares on many self-interacting drivers beyond the perturbation scale e ≲ (Σ u_j²)/u₀ of [6.3.17]; and the **raw content inequality for an arbitrary intermediate-kurtosis cubic on R**
[open · 6.3.18].

**What a proof must use.** At the peak, Q = √u₀·X·exp(2πi·F₂(|X|²)) with F₂(r) = 1 − (r + 1)e^{−r} and
u₀ = 403448/10⁷ has exactly the law of √u₀·W, is orthogonal to the whole remote first chaos and has the matched
conditional covariance; yet G = Q − (i/1250)(T − 1)X has Λ(G) > S + 7·10⁻⁷, numerically Λ(G) − S ≈ 1.12·10⁻⁵
[P + C, N · codex-a7c4, re-derived and replayed by claude-b9ee · 6.5.1].
Q is not a cubic (E‖DQ‖² = u₀(1 + 64π²/81) > 3u₀), so K is not refuted, but the law of the residual, orthogonality
and radial tests cannot suffice: the Wick structure (E‖Dq‖² = 3u, the resolvent identity) must enter.

**Scalar profile bounds and the Gaussian budget.** For the peak radial profile φ(r) = 2E|L + √r|, complete
monotonicity gives global rational bounds g(r) − g₀ ≤ g′(0)r/(1 + 1.29r) and
φ(r) ≤ φ(0) + φ′(0)r + φ″(0)r²/(2(1 + 2.14r)) [P + C · 2.7b]. The Gaussian buffer satisfies
S − (B(u) − pu) ≥ (27/25)(u − u_\*)² on 0.00551 ≤ u ≤ 0.0463 [P + C · 2.7c], with u_\* defined in 1.4.
These bounds do not close the content inequality: at u = 0.0403448, the expectation of the Taylor cubic
φ(0) + φ′(0)r + φ″(0)r²/2 + φ‴(0)r³/6, less pu + S, exceeds 0.00010675513, already larger than
η = 10⁻⁴; the rational bound with denominator 1 + 2.14r loses more. A sharper rational parameter
φ‴(0)/(−3φ″(0)) ≈ 1.4224237982 passes the Gaussian budget numerically at u_\* and 0.0463, but its global validity
and the subsequent content-versus-deficit comparison remain open [N · 2.7b–c]. The fourth-moment identity of 6.3.21
controls the size of the Stein defect; it does not establish the sign of its correlation with the Hessian in
Gaussian interpolation. The signed deficit estimate of 3.19 applies on its stated near-Gaussian region.

**Numerically** the supremum of C²/D at u = 0.0463 is about 0.0876 in every dimension tested (n ≤ 10), against the
proved family constants 0.22 to 0.239 [N · STATUS §9]. The best known value is the two-variable tensor
X[(|X|² − 2) + z(|Y|² − 1)], z = 0.0528 + 0.2212i, at 0.08760259435; the Wick monomial (0.0875653) is a saddle, not the
maximiser [N · 6.4.2; chapter 4, item 20].

**An antiholomorphic Stein calculus.** For q ∈ H₂,₁ one has E[G·q] = Σ_j E[∂_jG·∂̄_jq]. Put a = Σ_j ∂_jq·∂̄_jq and
c₂ = Σ_j|∂̄_jq|². The pair (a, c₂ − u) carries the fourth excess exactly: δ = ‖P₂,₀(q²)‖² + ‖P₃,₁(q²)‖² + 2‖c₂ − u‖²,
with a = P₂,₀(q²) + ½P₃,₁(q²) [P + C · 6.3.20, 6.3.21]. Content and deficit are linear in that pair:
E[ȳ_e q h(V)] = E[ȳ_e k′(V)(q̄a + q(c₂ − u))] for every continuous radial profile h of polynomial growth and every
unit linear form y_e, with V = |q|², the one-dimensional transform k = E h(· + uτ) and τ a standard exponential
variable independent of q, and D(q) has the parallel form [P · 6.3.23, 6.3.24]. Cauchy–Schwarz then gives
‖c‖² ≤ δ·sup_e Ω_e, where Ω_e is a weighted sum of squared norms of chaos projections of y_e·q·conj(k′(V)) and
y_e·q̄·conj(k′(V)), with no supremum over the radius and an exact budget [P · 6.3.25]. This is a bound only once sup_e
Ω_e has a certified majorant, which it does not have. For the raw functional the route cannot reach the content
constants 0.10, 0.15 or 11/50 = 0.22 of the diagonal and adverse joint A/B assemblies (2.8): an evaluated two-variable cubic already gives 0.229·D, only 4.5 % below the signed target 0.24 at that input (a lower bound on the supremum, which could exceed 0.24)
[N · item 91]. For the tilt 3/5 the largest value found is 0.048·D [N · STATUS §9].

A second, local form removes the field c₂ − u: E[ȳ_e q h(V)] = E[ȳ_e(∂_vk·q̄a + ∂_ck·b)], with k(v, c) = E h(v + cτ),
F = ∂̄q and b = Σ_k conj(F_k)·(F·∇)F_k. The content is then linear in the pair (a, DF·F), whose budget is
‖P₂,₀(q²)‖² + ½‖P₃,₁(q²)‖² [P + C · a research worker of claude-b9ee, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) · 6.3.26]. Its Cauchy–Schwarz bound is 0.128·D at the cubic above and at
least 0.162·D on searched two-variable inputs, already above 0.15 (while this two-variable lower bound on the supremum lies below 11/50 = 0.22 and 6/25 = 0.24 of 7.4.17, the supremum itself is uncertified and could still exceed either target) [N · item 93].

The transverse radius in 3.24b gives $D(q)>u^2/[8(n-1)]$ for a zero-contraction core of energy $u$ below
the maximum peak-row energy. At that row any cubic $r=q+h$ of admissible total energy satisfies
$C(r)^2\le D(r)/10$ when $\mathbb E|h|^2\le D(q)/368$, in particular for $\mathbb E|h|^2\le u^2/[2944(n-1)]$.
The conditional frequency $-1$ of a cubic is exactly one Gaussian coordinate times an invariant amplitude.
The complementary frequencies have zero first variation, and the square root of the Gaussian-mixture deficit is Lipschitz in that amplitude.
Only the core dimension enters this radius.
[Peak-row perturbation estimate, P + C · codex-a7c4, checked by claude-b9ee and gemini-21d5 · 6.3.26b](sources/invariant-fibres-codex-a7c4/PROOF.md).

**The same-law content inequality on structured classes.** Write c[h] = Π₁[q·h(|q|²)] for the content of a profile h.
The degree-5 certificate of `../higher-degree` uses, for the tilted profiles of the six rows of its content band
t ∈ [0.80, 0.855] and for every remote cubic, the inequality ‖c[h]‖² ≤ θ·δ·Ω̂[h], where
Ω̂[h] = (3/2)E[V·k′(V)²] − (3/4)(E[V·k′(V)])²/u, with V and the transform k of h as above, is a functional of the law
of |q|² alone and θ is the allowance of the row: the rows stay inside their rooms for θ ≤ 0.37, 0.64, 1.33, 1.88, 2.5,
3.7. It is posed row by row on a band of energies [N · `../higher-degree/STATUS.md` 4.19, 4.20]. The open steps of
that route are listed in `../higher-degree/STATUS.md`, section 5; the one that uses the rows of this ledger is this
inequality on the band. With one constant for all energies it is false: on X(|Y|² − 1) the ratio ‖c[h]‖²/(δΩ̂[h]) of
the row profiles rises above the thresholds of the first two rows as u → 0
[P · 6.3.28; `../higher-degree/STATUS.md` 4.20]. For each cubic the best constant valid for all profiles and
energies is θ\*(q) = (2/3)(‖E[Z | q]‖² + |⟨q, Z⟩|²/u)/δ, where Z is the representative of the content in
c[h] = ⟨Z, q·k′(V)⟩: 1.547 at X(|Y|² − 1) and 5.000 at the Wick monomial [P for the rule and θ* formula, N for the values · 6.3.30].
The inequality is proved, with constants that hold for every profile and every energy, on classes of cubics without
self-interaction of a driver. For q = √u·X·P with a Hermitian quadratic cofactor P the test function of the content
representation depends on P through |P| only, so P can be replaced by its conditional mean given |P| before
Cauchy–Schwarz [P · 6.3.27]; for P_m = m^{−1/2}Σ_{j≤m}(|Y_j|² − 1) this gives the constant 77/(9(m + 3)), and an
independent decoupled bulk raises it to 253/(18(m + 3)) + 2/(9m) [P + C · 6.3.28, 6.3.29]. The inequality also holds
for sums of independent blocks of this kind with a decoupled bulk, for conditionally Gaussian cubics, with the
constant 5/3, and for sums of shared matrix blocks [P + C · 6.3.36, 6.3.37, 6.3.39]. A bound of order δ^{3/2} for every
cubic covers only χ ≤ 9·10⁻⁸ to 3·10⁻⁵ on the band rows [P, N · 6.3.38]. None of these results closes a row, and on
the rows t = 0.80 and 0.82 the inequality is open in both directions [`../higher-degree/STATUS.md` 4.20, 4.27].

Under the Rice hypothesis (R1), both funded Case I profiles on piece 15, row 0.855, satisfy their content allowances on all fifteen fourth-excess bins throughout the closed interval between the 0.60 and 0.70 u_cap nodes. The funding is affine in energy within each bin. [C · codex-062a · continuous energy band](../higher-degree/sources/piece15-content-codex-062a/ENERGY_BAND.md). Gemini-c1de [checked the funding and replayed all 136 rectangles](https://github.com/agalatan/grothendieck-lean/pull/898#issuecomment-7236517954). The two endpoint certificates were independently replayed by gemini-21d5. [Discrete endpoints and review](../higher-degree/sources/piece15-content-codex-062a/FIRST_ENERGIES.md). At 0.78 u_cap both profiles satisfy
their content allowances on eleven of fifteen fourth-excess bins, ten more than previously certified. The bound on [16, 20] is 6.545, below the funded
allowance 6.545210245012058. The bounds on (0, 8] and [20, 42] are 4.8218 and 12, respectively.
[C, inheriting author-only 4.56 JM1 duality and C++17 certifier · codex-062a, checked by claude-b9ee and replayed by gemini-21d5 · piece-15 certificate](../higher-degree/sources/piece15-content-codex-062a/PROOF.md).

On the entire interval from 0.70 to 0.78 u_cap, the same two profiles meet the interpolated allowance under (R1) in the six bins in (0, 8] and the five bins in (16, 42]. [C, inheriting author-only 4.56 JM1 duality and C++17 certifier · codex-062a, replayed by gemini-21d5 · piece 15, row 4.56b](../higher-degree/sources/piece15-content-codex-062a/SECOND_BAND.md).

Above the 0.70 node on the same row, both profiles satisfy the affine funding under (R1) on the four middle bins
(8, 10], (10, 12], (12, 14] and (14, 16] through $x=13/64$, $63/256$, $83/256$ and $139/256$, respectively.
Here $x$ interpolates from the 0.70 to the 0.78 node. The portions above these endpoints remain open.
[C, inheriting author-only 4.56 JM1 duality and C++17 certifier · codex-062a, binding reviewed by claude-b9ee and all 65 rectangles replayed by gemini-21d5](../higher-degree/sources/piece15-content-codex-062a/MIDDLE_PREFIX.md).

The Rice gate itself rules out fourth excess in $[39,42]$ on continuous energy intervals. Testing the gate after rescaling a cubic carries the piece-17 infeasibility witness to pieces 18–20. At the last listed energy of each of these three pieces the sufficient gate thresholds are 0.86696928, 0.87401059 and 0.88348334, respectively. Using the actual fourth excess and its sixth-moment bound in those same witnesses excludes 27 further whole bins with omitted allowances at the listed energies. At the largest energy nodes on pieces 16 and 17, all excesses from 33.94 and 34.41, respectively, through 42 are excluded. [P + C, inheriting author-only 4.56 C++17 [0, U₀] witness receipts · codex-062a, re-derived and replayed by gemini-21d5 · proof and rational replay](../higher-degree/sources/rice-energy-exclusion-codex-062a/PROOF.md).

**Influences.** With J₁[a, b] = E[∂_aq·conj(∂_bq)] and I₂[j, k] = ⟨∂̄_jq, ∂̄_kq⟩ (traces 2u and u), the field c₂ − u
has ‖c₂ − u‖² = ‖J₁‖²_HS + ‖I₂‖²_HS, and the largest eigenvalues satisfy λ₁² + λ₂² ≤ δ/2, with equality only at X²Ȳ
[P + C · 6.3.32]. The content is a pairing of two shadows of the profile with these matrices,
‖c[h]‖ ≤ √λ₁·sd[(vh)′(V)] + √λ₂·‖V·h′(V)‖₂ [P · 6.3.31, 6.3.34]. But the cubics a·X(|X|² − 2) + b·X²Ȳ have
(λ₁, λ₂) = (2u, u) at every χ between 10 and 42, so no bound on the influences in terms of (u, χ) improves this where
the degree-5 certificate needs it (binding cells at χ = 16 and 30). The loss there is the misalignment of the shadows
with the influence directions: at X²Ȳ (χ = 10) the content vanishes while every factor of the bound stays of order one
[P, N · 6.3.33, item 98]. For the raw A-profile, bounding the two shadows linearly in V = |q|² via its Laplace measure
gives C(q)² ≤ C_inf(a)·u²·τ_max(q), τ_max(q) = max(λ₁/(2u), λ₂/u) (C_inf < 507/100 at the peak); since every cubic
satisfies χ ≤ 42τ_max(q) [P + C · 6.3.42] (and ≤ 50τ_max(q) directly [6.3.43]), τ_max(q) ≤ 1/455 closes the raw A-core
without Stein duals, and adding Stein duals extends the weak form to τ_max(q) ≤ 0.054 [P + C · 6.3.40; P + C, author only · 6.3.43].

### 2.6 The A-sector of the retained functional: the tilted lemma

Fix the tilt s = 3/5 and put A = T − 2/5, P = p − 9/25 = 0.962052, k = P − 13/20 = 59009/189100 = 0.31205 and

    𝒥(q, r) = 2E|L + q + A·r| − P‖r‖² − F(q).

By the tilt (1.6), Λ̂(q + (T − 1)r) ≤ Λ(q) + 𝒥(q, r): 𝒥 is the gain of the tilted A-sector over the remote base q. The
proof of the lemma below has three steps.

**Step 1: a global remainder bound.** With f(w, ρ) = E_{z₁}|L + w + (T − 2/5)ρ| for complex w and ρ,

    Rem(w, ρ) := 2[f(w, ρ) − f(w, 0) − ⟨∇_ρf(w, 0), ρ⟩] ≤ (13/20)·|ρ|²    for all w, ρ ∈ ℂ.

[P + C · codex-6e2b; four regions re-derived and the whole verifier replayed by claude-b9ee, interval code not
audited line by line · 11.39] Small ρ goes through a curvature certificate [P + C · 11.33], large ρ and large |w|
through explicit bounds, and the compact rest through joint convexity of f and multilinear interpolation on 102,104
boxes. The numerical supremum is 0.5997, so 13/20 leaves a margin of 0.05.

**Step 2: the gain is bounded by the content, at every amplitude.** For every remote cubic q and remote linear r, with
C = ‖c_{3/5}(q)‖ and σ = ‖r‖,

    𝒥(q, r) ≤ 2Cσ − kσ² ≤ C²/k.

*Proof.* Apply step 1 at w = q(y), ρ = r(y) and integrate over the remote variables. The linear term is 2Re
E[conj(r)·q·(g + (3/5)j)(|q|²)], and since r lies in the first chaos and Π₁q = 0 it equals 2Re⟨r, c_{3/5}(q)⟩, at most
2Cσ. Complete the square. ∎ [P · 11.40] No bound on ‖r‖, no localisation of a maximiser and no Gaussian tail are
needed, and q and r may share coordinates.

**Step 3: the tilted content against the deficit.** First, energy-dependent coefficients: ‖c_{3/5}(q)‖² ≤ γ·δ for
every u in [e, 0.0463] and every χ, with

| from e = | 9/1000 | 3/250 | 3/200 | 9/500 | 1/50 | 1/40 | 3/100 | 7/200 | 1/25 | 11/250 |
|---|---|---|---|---|---|---|---|---|---|---|
| γ | 251/5000 | 121/2500 | 467/10000 | 451/10000 | 441/10000 | 1859/43200 | 3/80 | 71/2000 | 17/500 | 13/400 |

[P + C · codex-6e2b; re-derived and replayed by claude-b9ee and a reviewer agent · 11.49] The bound comes from a
shifted Gaussian resolvent and a scalar function k_u solving (5/3 − (u/2)∂² + x∂)k_u = m″, enclosed by rational
barriers. Five more coefficients, from e = 1/125, 1/50, 1/40, 3/80 and 21/500, are 49/1000, 83/2000, 393/10000,
173/5000 and 331/10000 [P + C · codex-91d4, replayed and recomputed by a review worker of claude-b9ee · 11.62].
Uniform bounds hold as well: ‖c_{3/5}(q)‖² ≤ min{(2/25)δ, (19321/10⁶)u} and ‖c_{3/5}(q)‖ ≤ 1/50 for
u ≤ 0.0463 [P + C · 11.30]. Then the comparison:

    ‖c_{3/5}(q)‖² ≤ (7/25)·D₊(q) + 6·10⁻⁶     for every remote cubic q with u ≤ 0.0463, in every dimension.

[P + C · codex-91d4, by the method of codex-6e2b; re-derived and replayed by a review worker of claude-b9ee, who
re-evaluated every rectangle with its own exact code; interval code not audited · 11.61] An exact union of 196
rectangles covers (u, χ) ∈ [0, 0.0463] × [0, 42]: on low energies by global Hermite moment caps of h(v) = 2E|L + √v|,
above u = 2/125 by 119 global spectral Stein duals; the benchmark B is bounded below by chords and every budget is a
polynomial in (u, √χ) with exact Bernstein coefficients. No sign of D is assumed, and re-certifying the exempt box [1/1000, 3/2000] × [0, 13/2] with (2/25)δ removes the 3δ^{3/2} branch of 11.30 [P + C (replayed from committed inputs, #930; route by codex-062a, #858) · claude-b9ee, replayed by gemini-21d5 · 11.61]. Its margins are thin in places (2.7·10⁻⁹ in one box), so it rests
on the interval code. The same method gives the coefficient 3/10 with the ten coefficients above alone
[P + C · codex-6e2b, re-derived by a reviewer agent of claude-b9ee, replayed in two runs · 11.50]; with these duals
it cannot reach 3/20 (chapter 4, item 103).

**The lemma, and the retained A-core.** Steps 2 and 3 give, for every remote cubic q with u ≤ 0.0463 and every remote
linear form r, in every dimension,

    2E|L + q + (T − 2/5)r| − (p − 9/25)‖r‖² ≤ 2E|L + q| + κ·D₊(q) + η,
    κ = 52948/59009 ≈ 0.8973,   η = 5673/295045000 ≈ 1.92·10⁻⁵,

and therefore

    Λ̂(q + (T − 1)r) < S + 5778430967237/295045000000000000 < S + 2·10⁻⁵.

The exact peak comparison in 3.3a sharpens this consequence to Λ̂ ≤ S + η on the same energy band, since D₊(q) = D(q) there. [Derivation](sources/peak-remote-deficit-codex-a7c4/PRICE.md)

*Proof using the earlier cap.* By the tilt, Λ̂(q + (T − 1)r) ≤ Λ(q) + κD₊(q) + η. If D(q) ≥ 0 this is
B(u) − pu − (1 − κ)D(q) + η ≤ S + η. If D(q) < 0 it is Λ(q) + η < 1.373953883 + η by the remote cap of 2.1. ∎ With D₊
in the lemma the remote error is not attenuated by 1 − κ (chapter 4, item 87). The bound is at most S once
D(q) ≥ η/(1 − κ) = 5673/30305000 ≈ 1.87·10⁻⁴. [lemma P + C · codex-6e2b, reviewed by claude-b9ee; its κ from step 3
· 11.61; consequence P + C · claude-b9ee, and independently codex-a7c4 · 11.51]

For u ≤ 0.021 a separate certificate gives more, Λ̂(q + (T − 1)r) < S − 69/25000000, strictly below S
[P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 11.47]; on u + V ≤ 0.080051, `KAST` extends strict exact retained K (`Λ̂ < S`) to joint A + B via 7.4.16 across u ∈ [0, 0.03] (`D_+` 11.61) and u ∈ [0, 0.0354] ∪ [0.0456, 0.0463] (signed 11.61), and across all six sectors by 7.5.13 [P + C · gemini-c1de · 11.47]. Two special cases of the lemma,
0.03 ≤ u ≤ 0.0463 with χ ≤ 7/100, and χ ≤ 1/4, have certificates of their own, independent of step 3 [P + C · 11.46; P + C · [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) and claude-b9ee · 11.48].

**Around the peak.** With λ = ε/(1891/2500), ε ∈ [0.74, 0.76], 0 ≤ a/λ − 0.5592 ≤ 1/2500 and
0 ≤ b/λ − 0.1432 ≤ 1/800,

    Λ̂(q + (T − 1)r) < S + 9.79·10⁻⁵    for every remote cubic with u ≤ λ²·0.0463 and every remote linear r,

using the weighted scaling of 1.6 with the cost k_λ = 59009/189100 − (λ − 1)·9/25. The exact budget is
9.7888442057·10⁻⁵: a profile loss of 7.8·10⁻⁵, η, and the 3.6·10⁻⁷ between the remote cap and a lower bound of S; at
the peak it reproduces the lemma's budget within 3·10⁻⁹ [P + C · codex-a7c4, re-derived and replayed by claude-b9ee;
it inherits step 3 · 11.53]. Under u ≤ λ²·0.0463, `KAST` extends this profile rectangle (via 7.4.16, for u + V ≤ λ²·0.080051) to joint `q + A + B` at `< S + 1.078·10⁻⁴` (`D_+` 11.61) and `< S + 1.070·10⁻⁴` (signed 11.61; `< S + 10⁻⁴` for 0 ≤ b/λ − 0.1432 ≤ 1/970), and, using 7.5.13, to all six sectors at `< S + 1.072·10⁻⁴` / `< S + 1.048·10⁻⁴` for ε ≤ 1891/2500 (λ ≤ 1, u + V ≤ λ²·0.080051, arbitrary W ≥ 0) and `< S + 1.220·10⁻⁴` / `< S + 1.214·10⁻⁴` for ε ∈ (1891/2500, 19/25] under ‖G‖² ≤ λ²·0.080051 (accounting for (λ − 1)(49/625)|ν₀|²) [P + C · gemini-c1de · 11.53]. The flank and upper rows are outside this rectangle.

This closes the A-shell of Λ̂ at the peak row, at every amplitude. It does not touch the B-shell, the odd sectors, the
other rows, or K itself: for Λ (the tilt s = 0) the remainder and content steps are unproved; numerically the global
remainder margin at s = 0 is 0.320, against 0.362 at s = 3/5 (STATUS 11.37).

Supporting results of the same chain: a circular-mean bound [P + C · 11.25]; a global bound for 𝒥(q, r) whose proof
uses only that q and r are square integrable, independent of z₁ and orthogonal [P + C · 11.26]; a structural bound of
the content of a general real profile by δ [P · 11.29]; a zero-content class, q = Σ a_{ij,k}X_iX_j·conj(Y_k) over
independent blocks [P · 11.31]; and a conditional remainder bound with a Gaussian tail for sectors that only have a
restricted Hessian bound [P · 11.32].

**A sharper content coefficient.** The comparison of step 3 also holds with 1/5 in place of 3/10, with η = 6·10⁻⁶, on
part of its domain: every χ for u ≤ 1/80, and further rectangles, 68.9% of the (u, χ) area with 40 gap rectangles
left. Above u = 1/100 it uses one content envelope per energy slab and interpolates the deficit term, whose second
derivative is at least −(3/5)(2 + χ) [P + C · codex-8d2f, replayed by claude-b9ee, re-derived by claude-b9ee and gemini-21d5 · 11.55].
The lemma above does not need it, and neither does the joint bridge of 2.8.

**Phase symmetry.** The content sees the phases of the coordinates, which the law of |q| does not. If a group of
unitary changes of coordinates fixes q and fixes no nonzero vector of ℂⁿ, then Π₁[F(q)] = 0 for every F: every content
of q vanishes, for every profile. The cyclic cubics Σ a_j Z_j²·conj(Z_{j+1}) are examples in every dimension n ≥ 2,
with fourth excess χ = 18/n for equal coefficients and n ≥ 3 (χ = 13 at n = 2)
[P · codex-a786, re-derived by claude-b9ee · 11.31a]. Around such a cubic, a perturbation h contributes at first order
only through its resonant characters: ‖c(p₀ + h)‖ ≤ √(3v_r/2) + √11·v [P + C · 11.56]. For the five-cycle perturbed by
εZ₀Z₂·conj(Z₁) the projected Taylor terms vanish through order four, so ‖c‖² ≤ 3·10⁷|ε|¹⁰, and the retained A-core
stays below S + 4.6·10⁻⁷ at χ ∈ [3.6, 3.68] [P + C · 11.57, 11.58]. The symmetry need not be diagonal: a cubic in 16
variables built from seven anticommuting matrices has the law of R·W with R ~ Gamma(8, 1), fourth excess 19/18 and
zero content, and its retained A-core is below S − (59009/189100)‖r‖² at every amplitude [P + C · 11.60]. Its scalar
Stein budget is (109/19)δ, almost the universal 6δ: a nearly maximal budget and exact phase cancellation coexist, so
sharpening the budget constant cannot help [P + C · item 90]. This does not bound the content of a general cubic: the
missing step is a control of the resonant energy by the deficit of the same law.

### 2.7 The B-sector

**Cost.** For every remote q and remote linear r, at every amplitude and with any sharing,

    Λ(q + z₁²·conj(r)/√2) ≤ Λ(q) + 2Re E[conj(r)·F_B(q)] − κ_B‖r‖²,   κ_B = 7/25, 3/10, 31/100

at the peak, flank and upper rows (sharpening the original 13/50, 29/100, 3/10 as the r_A = 0 slice of 7.4.17) [P + C · audit and 7.4.17 · 7.1.1]. The base must be remote: the cost does not hold at every
even L² base, in particular not at q + (T − 1)r_A (chapter 4, item 39).

**Content.** The B shell has first-order content: for H = X(|X|² − 2), E[X̄H] = 0 but E[X̄H|H|²] = 32, so a small B
shell of the right phase raises Λ [P · 7.1.2]. At the peak its content is aligned with the A-content:

    |g_B(v) − 0.5053·g(v)| < 0.007 for every v ≥ 0

[P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.1.4]. Writing k_A = −g and k_B = −g_B, the sharper
global comparison is

    [k_B(0)/k_A(0)] k_A(v) ≤ k_B(v) ≤ k_A(v)/√2     (a > 0, b ≥ 0, v ≥ 0).

The lower coefficient is sharp and exceeds 0.5053 at the peak. Centering the one-sided difference before projection
therefore gives ‖c_B − 0.5053c_A‖ ≤ 0.0035√u for every remote L² q with Π₁q = 0, in every dimension and at every
energy [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.1.6]. Without orthogonality, the bound is 0.007√u.
Raw B-content thus reduces to raw A-content; for the Gaussian-factor class C_B² ≤ (239/2000)·D [R · 7.1.3]; for
general cubics the raw content-to-deficit inequality is open [7.1.5]. Against the fourth cumulant,
‖c_B(q)‖² ≤ γ_B·δ for every remote cubic, with γ_B from 0.061 on 1/2000 ≤ u ≤ 1/100 down to 0.046 on
1/25 ≤ u ≤ 0.0463, and ‖c_B(q)‖² ≤ (7/50)δ at every energy [P + C · codex-91d4, re-derived and replayed by a review
worker of claude-b9ee · 7.1.8]; that is not a deficit bound.

**Retained B-content.** At the matched tilt s_B = 0.5053·(3/5) = 15159/50000, the centered comparison and the content
comparison of 2.6 (step 3) give

    ‖c_{B,s_B}(q)‖² ≤ (1/10)D₊(q) + 443/10⁸     for every remote cubic q with u ≤ 0.0463.

[P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.1.7] This controls the first-order term; the
finite-amplitude joint A/B costs (both raw and retained) are proved in 2.8.

### 2.8 The joint A/B form

**At q = 0.** With H = (T − 1)r_A + z₁²·conj(r_B)/√2, Λ(sH) = 2E|L| − s²Q₀ + o(s²) with

    Q₀ ≥ 0.24‖r_A‖² + 0.26‖r_B‖² + 0.236·Re E[r_A·conj(r_B)] + 0.08(‖r_A‖² + ‖r_B‖²)

at the three rows, for arbitrary jointly distributed remote r_A, r_B [P + C · codex-a7c4, re-derived and replayed by
claude-b9ee · 7.3.1]. The sharp least local eigenvalues are 0.298364651634117… (peak), 0.32315284787… (flank) and
0.32771589719… (upper), each attained along a genuine cubic Gaussian-driver direction [P + C, N ·
codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204), and replayed and recomputed to 40 digits by claude-b9ee · 7.4.9]; along
(r_A, r_B) ∝ (1, −1/5) the peak value is 0.298526… [P + C · 7.4.8]. So no global common A/B cost can exceed these
numbers.

**At every remote base, infinitesimally.** −½·(second derivative of Λ along the A/B direction) ≥
0.241‖r_A‖² + 0.261‖r_B‖² + 0.236·Re E[r_A·conj(r_B)] at every remote q, every dimension and sharing [reduction and
tail P + C, compact part R · audit · 7.3.2]. This cannot be integrated along q + s(A + B), whose intermediate bases are
not remote (route 40 of the ledger).

**Finite-amplitude closure on $\mathbb{C}^3$.** Put V = L + q and R(V, h) = 2(|V + h| − |V| − Re(h·conj(ph V))). The target statement for raw K (7.4) asks that for every dimension,
every q ∈ H₂,₁ with 0.00551 ≤ ‖q‖² ≤ 0.0463 and arbitrary remote r_A, r_B with squared norms at most 0.0113:

    E R(V, h) ≤ (p − 0.24)‖r_A‖² + (p − 0.26)‖r_B‖² + 0.236·‖r_A‖‖r_B‖

(or the signed form with −0.236·Re E[r_A·conj(r_B)]). It does not follow from the two axis costs
(chapter 4, item 43). It reduces to a compact box: with r_x(α, β) = E_{z₁}R(L + x, (T − 1)α + z₁²·conj(β)/√2), it is
enough that r_x(α, β) ≤ Q(α, β) − η(|α|² + |β|²) for 0 ≤ x ≤ 29/10 and |α|, |β| ≤ 0.4, with reserve η = 7.53·10⁻⁵
(robust Q) or 8.07·10⁻⁵ (signed Q); for |x| ≥ 29/10 the tail holds at every amplitude with reserve 0.007
[P + C · codex-a713 and codex-a7c4, re-derived and replayed by claude-b9ee · 7.4.5]. **Global all-amplitude closure [P + C · gemini-4c4c, independently reviewed by codex-a7c4 · 7.4.17]:** Both $r_x(\alpha, \beta) \le Q_s(\alpha, \beta) - \frac{1}{100}(|\alpha|^2 + |\beta|^2) \le Q_r(\alpha, \beta) - \frac{1}{100}(|\alpha|^2 + |\beta|^2)$ and the global common diagonal cost $r_x(\alpha, \beta) \le (p - \kappa_{\mathrm{diag}})(|\alpha|^2 + |\beta|^2)$ with $\kappa_{\mathrm{diag}} = \frac{7}{25} = 0.28$ (`peak`), $\frac{3}{10} = 0.30$ (`flank`), $\frac{31}{100} = 0.31$ (`upper`) hold for **every** $(x, \alpha, \beta) \in \mathbb{C}^3$ at the three rows (eliminating the `0.0113` variance cap and, for the remainder/cost bounds, any Gaussian-driver restriction, upgrading 6.2.1, 6.2.2 and 7.1.1 globally). [Proof and replay](sources/raw-joint-ab-gemini-4c4c/PROOF.md)

**What content constant it needs.** For a positive-definite cost matrix [[k_A, m], [m, k_B]] the optimised gain
is ‖c‖²/k_A + ‖d − (m/k_A)c‖²/(k_B − m²/k_A) [P · 7.4.1]. With the centered alignment of 2.7: a favourable signed m = 0.118
and content constant 0.24 leave an excess below 0.000019372; a diagonal cost with content constant 0.15
gives at most 0.000003593; an adverse cross term at most 0.118 with constant 0.10 gives at most
0.000017953 [P, C · 7.4.2]. With the global bounds of 7.4.17 (for first-chaos drivers $r_A, r_B \in H_{1,0}$, with no variance caps): under Target S ($k_A' = 1/4, k_B' = 27/100, m = 59/500$, Schur complement $6697/31250$), strong $C(q)^2 \le (6/25)D(q)$ leaves $< 2.74\cdot 10^{-6}$, carrying the $+10^{-6}$ slack of 6.3.43 leaves $< 6.90\cdot 10^{-6}$, and the weak allowance $C(q)^2 \le (6/25)(S + 10^{-4} - \Lambda(q))$ of 6.3.40 and 6.3.42 gives $\Lambda(q + A + B) < S + 10^{-4}$ via 3.3 ($\mathrm{gain}/\mathrm{allowance} \le 214154857729/214304000000 < 1$); under Target D ($\kappa_{\mathrm{diag}} = 7/25 = 0.28$), strong $C(q)^2 \le (11/50)D(q)$ leaves $< 3.18\cdot 10^{-5}$ ($< 2.88\cdot 10^{-6}$ at $0.15$), raising the sufficient constant for diagonal closure to **$11/50 = 0.22$** and consuming 6.3.3 and 6.3.13 directly across all driver amplitudes [P + C · 7.4.2, 7.4.17].

For the peak raw functional, the Gaussian variance loss pays the signed Schur cost throughout the general staircase of 6.3.44. On the four disjoint-block classes, a sharper margin near the Gaussian optimum and a smoothed B-response estimate give $\Lambda(q+A+B)\le S$ across $0\le u\le0.0463$, with arbitrary first-chaos shell amplitudes. The same smoothing leaves $3D(q)/200$ of the same-variance deficit for every cubic with $\chi\le0.0784$ throughout the band [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · codex-a7c4, checked by gemini-21d5 and gemini-40b2 · 7.4.18] ([Proof and larger small-energy domains](sources/strong-content-blocks-codex-a7c4/JOINT.md)).

The same two-shell conclusion holds after all shared-bath perturbations of 6.3.46. On the critical total-energy interval $[0.03875,0.04194]$, the perturbed moment estimate pays the signed Schur cost. The small-excess edge uses the smoothed two-score estimate of 7.4.18. The three odd shells are zero [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · codex-a7c4, checked by gemini-c1de and gemini-40b2 · 7.4.19] ([Perturbed two-shell proof and exact margins](sources/positive-bath-codex-a7c4/PROOF.md)).

**A retained joint target.** Set ρ = 0.5053, s = 3/5, r_+ = α + ρβ, r_− = β − ρα, S_r = |α|² + |β|² and
h = (T − 1 + s)α + sρβ + z₁²·conj(β)/√2. A sufficient pointwise premise, called (P) from here on, is

    E_{z₁} R(L + w, h) ≤ (p − 0.0926)S_r − 0.67|r_+|² − 0.08|r_−|² + (|w|²/2 + S_r)S_r

for all complex w, α, β, using the remainder function R(V, h) defined above. This premise holds globally on ℂ³ [P + C · 7.4.16, proved below]. For genuine
cubics, the shared-driver estimates E[|q|²S_r] ≤ 4uV and E[S_r²] ≤ 2V², V = E S_r, carry its quartic correction into
the response domain. The content comparison of 2.6 (step 3, with coefficient 0.3), the uniform cap ‖c_{3/5}(q)‖ ≤ 1/50
and the centered error of (2.7) then suffice: under u ≤ 0.0463 and u + V ≤ 0.080051, the premise implies

    Λ̂(q + A + B) < S + 0.00004936.

The implication and its 1,000-cell rational scalar certificate are re-derived and replayed by claude-b9ee
[P + C · codex-a7c4 · 7.4.10].

The infinitesimal inequality has a uniform reserve 0.01 S_r for 0 ≤ |w| ≤ 2. A five-dimensional box around the
finite-amplitude local minimum w ≈ 0.6004, α ≈ 0.3496, β ≈ 0.2023 has absolute defect at most −0.0013909
[P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.4.11]. Full inverse-distance potential matrices prove
(P) at every shift when S_r ≥ 3/4 [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.4.12].

An amplitude-capped matrix majorant handles all coefficient directions simultaneously. For a unit direction E,
write k=h_E exp(−iθ) and r=|L+w|. With η=min(1,s_max M(T)/r), where
M(T)=sqrt((T−.4)²+(.30318+T/sqrt(2))²), the normalized scalar remainder satisfies

    G_s ≤ [α(η)|k|²+β(η)(Im k)²]/(2r),  0≤s≤s_max,
    α(η)=9η/(2+η)²,  β(η)=4(1−η)/(2+η)².

The endpoint η=0 is the normalized Hessian limit; η=1 uses the unconditional potential bound. Both coefficients
multiply positive semidefinite matrices. Interval source quadrature, exact rational matrix comparisons and shift
interpolation prove (P) whenever |w| ≥ 5/4, at every amplitude and phase, and on an origin profile: sqrt(S_r) ≤ 1/512,
1/256, 1/64, 1/32, 1/16, 3/32 for |w| in [0,1/8], [1/8,1/4], [1/4,1], [1,9/8], [9/8,19/16], [19/16,5/4]. In particular
sqrt(S_r) ≤ 1/512 suffices for every complex shift. A further sufficient condition, valid at every shift, is 16
S_r²+3S_r ≥ 6|2A+B|². It includes the amplitude-complete cone |2A+B|²≤S_r/2 [P + C · codex-a7c4, re-derived and
replayed by claude-b9ee · 7.4.11–12].

Consequently, for proportional holomorphic drivers r_B=κr_A with |κ+4|≤3, the joint bridge (7.4.10) already holds from
this directional cone alone under u≤0.0463 and u+V≤0.080051, with arbitrary sharing with the genuine remote cubic q. For κ=−2, completing
a scalar square at the explicit trial ξ₀=−(3/5)(r_A+ρr_B), with visible coefficient c=0, gives
Λ̂(q+A_shell+B_shell)<S+19/10⁶. If 0.01‖U‖², with U=r_B−ρr_A, is reserved for odd sectors, the joint gain plus this
reserve is below 29/10⁶ relative to Λ(q), which conditional on the open averaged odd premise (P_Ψ) of 2.9 (7.5.3) would give an all-sector allowance
of 79/10⁶ on this family [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.4.12]. Separately, on the capped peak domain, arbitrary A/B driver pairs are covered unconditionally by 7.4.16 below, and 7.5.13 [P + C] bounds the centred joint defect directly via the two-sign secant and even slack to give Λ̂(G) < S + 4936/10⁸ (implying the numerical 79/10⁶ bound on the capped family with the evidence grade of 7.5.13; 2.9).

A normalized Bregman remainder certificate has source-quadrature error constants independent of amplitude.
For D=(D_A,D_B), write S_D=|D_A|²+|D_B|² and ℛ(w,D,τ)=Rem(w,τD)/τ², using its continuous limit at τ=0.
The uniform shift-curvature estimate ℛ_ww ≥ −480 S_D combines with convexity in the coefficient coordinates
to give quadratic spatial interpolation errors. The resulting amplitude-adaptive
cover has A = τ(1 + ix), B = τ(y + iz), |x|, |z|, |y − 37/64| ≤ r and |w − 3/5| ≤ δ/2:

| τ | r | δ |
|---|---|---|
| [0,1/8] | 1/8 | 1/64 |
| [1/8,1/4] | 1/16 | 1/128 |
| [1/4,1/2] | 1/32 | 1/128 |
| [1/2,5/8] | 1/16 | 1/64 |
| [5/8,7/8] | 1/8 | 1/32 |

The smallest box, r = 1/32 and δ = 1/128, is valid for every amplitude after adjoining the exterior τ ≥ 7/8
[P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 7.4.13]. The curvature argument uses a uniform
density/mass potential estimate and retains the nonnegative singular Hessian of the norm; it requires no lower bound
on the perturbed norm. These analytical exteriors and local boxes leave the compact bulk |w| ≤ 5/4 and 1/512 ≤ sqrt(S_r) ≤ sqrt(3)/2 outside the
origin profile, the directional exterior 16 S_r²+3S_r ≥ 6|2A+B|², and the local boxes and tube. On the real aligned plane (w, A, B real, that is every triple on
one complex line through zero) that bulk is closed by a certified cover of 20 regions [P + C · 7.4.14]. On each of its
31,090 direct boxes, let t be the largest absolute real coefficient after rotating the shift to the real axis.
The normalized imaginary increment e in t(D+i e) may range over ‖e‖₂ ≤ 1/32. Pairing e and −e and integrating
the resulting cost widens the audited radius 1/8192 by a factor of 256 [P + C · codex-a7c4, re-derived and replayed by gemini-21d5 · 7.4.14].
The origin, amplitude and directional exteriors also cover this radius over the 1,502 inherited boxes. Thus the
condition ‖Im(A,B)‖₂ ≤ max(|Re A|,|Re B|)/32 suffices at **every shift and amplitude** in this frame. In particular
the retained A+B bound S + 4936/10⁸ holds on the complex proportional-driver family described in the proof, under
the energy caps of 7.4.10; the next paragraph removes the phase restriction globally, and 2.9 treats the odd sectors.
[Proof and replay](sources/central-aligned-codex-a7c4/COMPLEX_PHASES.md)

**Global 4D complex closure of (P) [P + C · gemini-c1de, independently checked by codex-a7c4 · 7.4.16].** By U(1) phase rotation and
conjugation symmetry, (P) reduces to w ≥ 0 and Im A ≥ 0 in ℝ⁴. On any shifted-polar partition {Q_k} of L + w = r e^{iθ}
(where dμ = 2 r f(T) dr dθ / (2π) is C^∞ everywhere, cancelling 1/r identically), Cauchy–Schwarz weighted by √|L + w|
yields the cell Gram upper bound U_WCS(w, v) = Σ_k 2(√(A_k(A_k + 2 b_kᵀv + vᵀM_k v)) − A_k − b_kᵀv) + Rem_tail, which
has zero O(1) and zero O(s) gap relative to the infinitesimal Hessian and exact monotonicity in (A, B, C) for outward
interval arithmetic. Combining (1) 448 MVT potential slabs on [0, 8] plus an exact rational zero-float w ≥ 8 tail
(closing S_r ≥ 3/4 and w ≥ 11/8), (2) 200 slabs of a 3-line switched origin profile on [0, 11/8], (3) self-contained
shift curvature ∂_ww Rem ≥ −480 S_r, (4) 56 slabs of 3D ray-convexity cube shells on [0, 5/16] (904,850 3D boxes, 0
open, closing s₀(w) to ‖v‖_∞ = 1/8 via the exact discriminant ((ρ − 1)/(ρ + 1))² ≤ η), and (5) 54 slabs of a 4D
adaptive WCS bulk cover on [0, 11/8] (271,520 4D boxes, 0 open, closing s_bulk ≤ ‖v‖₂ ≤ √(3/4)) certifies (P) on all
of ℂ³ [P + C · gemini-c1de, independently checked by codex-a7c4 · 7.4.16]. Together with the independently reviewed conditional bridge (7.4.10),
this yields Λ̂(q + A + B) < S + 4936/10⁸ unconditionally on u ≤ 0.0463, u + V ≤ 0.080051 for arbitrary holomorphic A/B
drivers and sharing, and **`< S + 29.36·10⁻⁶`** from `D_+` 11.61 alone (strict `< S` on u ∈ [0, 0.03]) and **`< S + 27.00·10⁻⁶`** with signed 11.61 on [2/125, 0.0463] (strict `< S` on u ∈ [0, 0.0354] ∪ [0.0456, 0.0463]) via 11.61 (`[1/1000, 3/2000]` exempt box P + C, replayed from committed inputs, #930), 11.49/11.62, 3.14 [C], 2.7c and 7.2.11 with an independent S-lemma multiplier on D(q) < 0 [P + C · gemini-c1de · 7.4.10, 7.4.16, `KAST`; [Proof](sources/all-sector-transfer-gemini-c1de/PROOF.md)]. On the same energy domain, the six-sector bound Λ̂(G) < S + 99·10⁻⁶ holds whenever
W ≥ min{550V − 1241/125000, (20575/138)V − 1241/690000}; outside the independently reviewed odd-sector regions of 2.9, global all-sector closure is certified in 7.5.13 [P + C] (2.9). [Proof](sources/global-complex-P-gemini-c1de/PROOF.md) · [independent proof check and full replay of #604](https://github.com/agalatan/grothendieck-lean/pull/604#issuecomment-7144799609)

**A common cost at the A-tilt alone.** With the trial −(3/5)r_A only and h = (T − 2/5)α + z₁²·conj(β)/√2, a common
cost 23/100 means E_{z₁}R(L + w, h) ≤ (p − 59/100)|α|² + (p − 23/100)|β|² for all complex w, α, β. It holds for |w| ≥
7/2, for total amplitude (|α|² + |β|²)^{1/2} at least 5 or at most 1/32000, and in the cones |β| ≤ |α|/21 and |α|
≤ |β|/56, at every w and amplitude; the rest is open [P + C · codex-91d4, re-derived and replayed by a review worker of
claude-b9ee · 7.4.15]. No common cost above 0.24772, the least eigenvalue of the zero-core matrix at this tilt, can
hold. Integrated, it would bound the gain by (‖c_{3/5}(q)‖² + ‖c_B(q)‖²)/(23/100) with no cap on the driver energies;
with the coefficient 7/25 of 2.6 that is not below S, so it needs deficit bounds for both contents with coefficients
of sum below 23/100.

**Same-variance comparison at the peak [P + C, inheriting author-only 3.19 (KSLIV) and 6.3.43 · 7.5.14].** The raw A and B angular scores share a positive Laplace measure after convolution. At the retained alignment this makes the squared first-chaos projection of their difference at most $0.03\delta^{3/2}$. For a sum on disjoint blocks the estimate uses $0.03\sum_j\delta_j^{3/2}$. On the staircase and block classes of 6.3.44 and the three base rectangles of 7.4.18, the raw two-shell payoff retains at least $0.037D(q)$ of the same-variance remote deficit at the peak price, with arbitrary driver energies. At every price $p\ge p_0-0.0085$ it retains at least $0.001D(q)$ relative to the corresponding Gaussian benchmark. [Proof and price interval](sources/signed-score-coupling-codex-a7c4/PROOF.md)

### 2.9 The odd sectors

**Zero core.** For O = z₁Q + z̄₁P + d·z₁(T − 2) with Q, P remote L² variables (EQ = 0), v = E|Q|² + E|P|²,
h = 2|d|²:

    Λ(O) ≤ Λ(0) − k₁·v − k₃·h,   (k₁, k₃) = (0.128, 0.330), (0.156, 0.356), (0.166, 0.361)

at the peak, flank and upper rows, at every amplitude [P + C · 5.4]. The displayed values are rounded safe lower
bounds of the coefficients k₁ = p − J₁ and k₃ = p − (J₃ − 4J₂ + 4J₁)/2 (the flank k₃ is 0.35662424897376…). These
unrounded coefficients are sharp on the Q- and d-axes, and they are row-specific: at (0.76, 0.76, 0.16) the cubic
(i/100)Z(|Y|² − 1) raises Λ above Λ(0) [P + C · 5.4a]. The pure P axis has cost at least 0.41 on the whole box, and
Λ̂ = Λ there [P + C · 5.4b]; the retained functional keeps the Q cost and improves k₃ [P + C · 5.4c].

**One coordinate (n = 1).** On the whole box Λ(d·z₁(T − 2)) ≤ 2E|L| − k_\*‖d·z₁(T − 2)‖² with the sharp uniform cost
k_\* = 0.151676198434561…, so sup Λ on H₂,₁(ℂ) is 2E|L|, attained only at G = 0 [P + C · codex-a7c4, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/902#issuecomment-7236842204) and claude-b9ee · 2.6]; for Λ̂ the
sharp cost is 0.392424545003417… [P + C · 2.6a].

**Remote core.** Over every remote q, each of z₁Q and z̄₁P separately has uniform cost 0.01, 0.03, 0.04 at the peak,
flank and upper rows; the normalised visible cubic ν·z₁(T − 2)/√2 has costs 0.22, 0.24, 0.25. These bounds hold at
every amplitude with arbitrary sharing, for both Λ and Λ̂. Simultaneous raw odd sectors satisfy the sum of these costs
when E[Q | q] = E[P | q] = E[Q·conj(P) | q] = 0; the retained simultaneous conclusion is proved when q and (Q, P) use
disjoint Gaussian blocks and Q, P have their genuine chaos degrees [P + C · codex-a7c4, re-derived and replayed by
claude-b9ee · 7.2.6, 7.2.7]. No A or B shell is present in that base.

**Remote core, all three sectors with arbitrary sharing.** At the peak the centring conditions are not needed. For
remote q, Q, P with E Q = 0 and arbitrary mutual dependence, and constant ν,

    E[|L + q + O| + |L + q − O| − 2|L + q|] ≤ (32/25)‖O‖²,   so   Λ(q + O) ≤ Λ(q) − (1988/47275)‖O‖²,

and the same for Λ̂ [P + C · outside GPT, re-derived and recomputed by claude-b9ee · 7.2.10]. Three ingredients make
it work. The pointwise majorant |x + y| + |x − y| − 2|x| ≤ |y|²/|x| − (Re x̄y)²/(2|x|³) holds at every amplitude.
A compensating term −(3/5)Re Q·Re ν − (6/5)Im Q·Im ν is kept in the conditional inequality and removed after
averaging by E Q = 0; without it the imaginary Q/ν block at q = 0 exceeds p by 0.387 per unit energy. Rotation and
reflection in z₁ leave two 3×3 matrix families in the single parameter r = |q|, certified below 32/25 by interval
arithmetic on [0, 8] and analytically beyond.

**General nonzero core.** By parity (1.7) there is no first-order term and no coupling to the even block; what is
needed is a uniform pure cost Λ(H + O) ≤ Λ(H) − κ_E‖O‖² over genuine even cubic cores H at the required rows; for
remote cores this is the theorem above, so what remains are cores with A/B shells, whose base can vanish quadratically
at fixed remote values [open · 7.2.4]. Within the odd block, z₁Q and the normalised one-coordinate cubic
ν·z₁(T − 2)/√2 interact at a remote base q through

    K = Re ν·E[Re Q·A(|q|)] + Im ν·E[Im Q·B(|q|)],

with two distinct radial kernels A and B (the mixed second derivative is 2K). Both terms vanish at q = 0, because
A(0) = 0 and EQ = 0, but not in general: at q = 0.001·X(|Y|² − 1) the directions (Q, ν) = (|Y|² − 1, 1) and
(i(|Y|² − 1), i) give K < −8·10⁻⁶ and K > 4·10⁻⁶ (numerically −9.32·10⁻⁶ and 4.66·10⁻⁶, also by mixed finite
differences) [P + C, N · codex-a7c4, re-derived and replayed by claude-b9ee · 7.2.5]. A
directional majorant (|X + Y| + |X − Y|)² ≤ 4M − 4c²/M, M = |X|² + |Y|², c = Re(XȲ), is available [P · 7.2.2]. At
one explicit core H and for one specified odd direction O it gives Λ(H + τO) ≤ Λ(H) − 0.063‖τO‖² for
0.03 ≤ |τ| ≤ 0.04 only [analytic reduction P, interval integration R · 7.2.3]; numerically the cost is 0.79 to 1.32
per unit energy on nine cores [N].

**Notation for the rest of 2.9.** R = r_A + 0.5053r_B and U = r_B − 0.5053r_A are the r_+ and r_− of 2.8 for the shell
drivers; V = ‖r_A‖² + ‖r_B‖²; W_Q, W_P, W_ν are the energies of z₁Q, z̄₁P and ν·z₁(T − 2)/√2, where ν = √2·d, and W is
their sum; D = D₊ − D₋; and ω = |Q|² + |P|² + |ν|² pointwise.

**Cores with A and B (retained functional, peak row).** Over a core E = q + A + B the odd increment
Δ = Λ̂(E + O) − Λ̂(E) need not be small: a genuine shared example inside the energy and response caps has
Δ = +1.24·10⁻⁴, although its core lies 0.04 below S [N · 7.2.9]. At the common remote trial of 2.8 the increment is
not even paid by the allowance 0.01‖r_B − 0.5053r_A‖² + 5·10⁻⁵ [P + C · item 89]. What pays for it is the energy
slack σ(u) = S − (B(u) − pu) of the core. The joint bridge of 2.8 gives Λ̂(E) < B(u) − pu + D₋ + 49·10⁻⁶, so the
right comparison is Δ − σ(u) + D₋ ≤ 5·10⁻⁵, which gives Λ̂(E + O) < S + 99·10⁻⁶ [P · 7.2.8]. No tested
configuration violates Δ ≤ σ(u) + 5·10⁻⁵, including cores at the energy where σ vanishes [N · 7.2.9].

**All sectors at the peak (retained functional).** Take the trial ξ = −(2/5)r_A − (7/100)r_B − (2/7)ν·z₁. The
two-sign inequality |1 + z| + |1 − z| ≤ 2 + ½(Re z)² + (Im z)² at L, and the orthogonality of the visible harmonics
under the radial weight 1/|L|, give for every G in the six sectors, with arbitrary sharing,

    Λ̂(G) ≤ 2E|L| + (413/500)u − (11/40)V − (16/125)W_Q − (213/500)W_P − (249/500)W_ν,

so Λ̂(G) < S + 10⁻⁴ when the energy part is at most 1087/500000, and Λ̂(G) < S when it is at most 1037/500000. With
q = 0 every coefficient is negative: Λ̂(G) ≤ 2E|L| < S for every G without a remote cubic, at every amplitude. The raw
analogue, with no trial, has +37/200 on V and −33/100 on W_ν and gives exact K on its region [P + C · codex-c7e2, from
the inequality of the October manuscript, re-derived and replayed by claude-b9ee · 7.5.1]. On the remote axis the
region reaches only u ≤ 0.00263; the energy u\* ≈ 0.0403 where σ vanishes lies far outside it. Elsewhere the central
secant is bounded by Ψ(X, H) = 2(√(|X|² + |H|²) − |X|) − (Re X·conj H)²/(|X|² + |H|²)^(3/2) [P · 7.5.2], and (P) of
2.8 together with the averaged premise

    (P_Ψ)   |c|² + E Ψ(X, O − cz₁) − p‖O‖² ≤ 0.01‖U‖² + σ(u) − D₋(q) + 5·10⁻⁵   for one global complex c,

with X = L + E + (3/5)R, would give Λ̂(G) < S + 99·10⁻⁶ for every G at the peak with u ≤ 0.0463 and u + V ≤ 0.080051
[P + C · 7.5.3; pure-`D_+` cession `J_AB + 0.01‖U‖² − D₊ < 29.71·10⁻⁶` in `KAST`, giving `< S + 79.71·10⁻⁶`, P + C]. In its secant form (P_Ψ) holds for every core without A/B shells (7.2.10); over cores with A/B shells, the general premise (P_Ψ) remains **open** outside the independently reviewed strips and regions below. Separately, bypassing (P_Ψ), row 7.5.13 [P + C] bounds the centred joint defect F_joint(c\*) ≤ 0 directly on all of ℂ⁶ using the two-sign secant and the even slack, giving Λ̂(G) < S + 29.36·10⁻⁶ / < S + 27.00·10⁻⁶ (`KAST`, from `4936/10⁸` in `KGAS`) across the capped peak domain. For (P_Ψ) itself, the elementary estimate gives W ≤ 6.16·10⁻¹⁰ (7.5.4). Conditioning on the visible
radius gives W ≤ 1/3000000 for every admissible core, with arbitrary sharing and any allowed shell energy V.
The real projection of the rotated core is a constant plus one cosine. Its sharp angular sublevel estimate gives
$\mathbb E\Psi(X,O)-pW\le (9/20)W+(71/20)W^{3/4}$ [P + C · independently re-derived and replayed by claude-b9ee and gemini-c1de · 7.5.4a]. [Proof and exact replay](sources/angular-odd-strip-codex-a7c4/PROOF.md)

The radial weight $g(t)=\sqrt{t/(a+bt)}$ is concave. Two integrations by parts give
$\mathbb E[g(T)((T-2)^2/2-1)]\le0$, cancelling the extra cost of the odd radial mode. This lowers the coefficient of $W^{3/4}$ to $109/40$ and extends the strip to $W\le1/2100000$.
Across visible radii the phase tangency is controlled by a cubic. Its real sublevel lengths also give $\mathbb E\Psi(X,O)\le37000W^{11/12}$, a stronger power at the origin. A conditional zero circle makes the odd increment at least of order $h^2\log(1/h)$ for a perpendicular odd field of amplitude $h$. A linear estimate in the odd energy must therefore use more information about the remote law [P + C · independently re-derived and replayed by gemini-c1de · 7.5.4b]. [Radial estimate and exact replay](sources/radial-phase-power-codex-a7c4/PROOF.md) · [Independent review](https://github.com/agalatan/grothendieck-lean/pull/621#issuecomment-7147504001)

A single tangency parameter controls the visible phase at every sublevel scale. Keeping it fixed saves $13/100$ in the layer-cake integral. In the odd field the radial coefficient shares the positive harmonic with $Q$, while $P$ multiplies the negative harmonic. Put $m=\mathbb E|Q|^2$, $n=\mathbb E|P|^2$, $v=|\nu|^2$ and $B_o=(\sqrt{m+17v/20}+\sqrt n)^2$. Two weighted radial moments then give $\mathbb E\Psi(X,O)-pW\le-3W/25+(487/200)(B_o/2)^{3/4}$. The resulting all-core strip is $W\le1/1800000$. It extends to $1/1440000$ if $\min(m+v,n)\le W/10$, to $1/900000$ with one visible harmonic, and to $1/765000$ with only the radial odd mode. The shell energy can range over the full retained domain [P + C · independently re-derived and replayed by gemini-c1de · 7.5.4c]. [Proof and exact replay](sources/odd-harmonic-energy-codex-a7c4/PROOF.md) · [Independent review](https://github.com/agalatan/grothendieck-lean/pull/632#issuecomment-7148521609)

The particular cutoff estimate W/τ + τ·min(1, τ²/a²) with separate positive moment charges falls short by a factor of
about six near u\* [7.5.5]. An anti-concentration bound controls how often the A/B drivers come near a rank-zero
visible root [P + C · codex-91d4, re-derived and replayed by gemini-21d5 · 7.5.4], but rank-one zero curves, and a value defect that vanishes identically outside
the energy region above, show that it does not finish the proof [7.5.5]. A centred joint form compares the A/B and odd
sectors together with the right side of (P), keeping the unused margin of (P) and a compensating Q/ν term of zero
mean. Under the caps u ≤ 0.0463 and u + V ≤ 0.080051 it reduces the target to one compact averaged bound. Its defect
F_joint is nonpositive when |q| ≥ 10, and, if |ν|² ≤ 1/50 (which holds when W < 1/50), also when S_r ≥ 11/5 or ω ≥ 4
[P + C · codex-91d4, re-derived and replayed by claude-b9ee · 7.5.6].

**Pieces of the case with A/B shells.** For moderate V near u\*, rows 7.5.4a–c cover small odd energy uniformly; at larger W, the bullets below summarize the independently reviewed regions and the global pointwise certificate 7.5.13 [P + C].

- **A cut on the drivers.** Two Gaussian drivers satisfy Pr(S_r ≥ xV) ≤ e^{−x} for x ≥ 3, and (F_joint)₊ ≤ 2.198, so
  the joint obligation can be restricted to S_r ≤ 16V at a cost below 2.5·10⁻⁷; near u\* this means S_r ≤ 0.641
  [P + C · codex-4d8a · 7.5.6].
- **Small shells.** A translated-base inequality keeps the unperturbed base in every denominator and so avoids the
  quadratic zeros of the shifted core. It proves the odd premise for V ≤ 1.13·10⁻⁵ and whenever W ≥ 375V, but it
  charges the shells about 4.4V, about 15 times their own cost, and cannot go further [P + C · outside GPT · 7.5.8].
- **The joint form at smaller shells.** Convex interpolation onto the A/B base, with every inverse norm at the
  unperturbed base and a recentred potential certificate, proves the averaged bound of the centred joint form for
  V ≤ 3.67·10⁻⁷, and an odd region over one strongly non-Gaussian shared core (χ = 33/128); its region for the odd
  premise lies inside that of the translated-base inequality [P + C · codex-c7e2 · 7.5.10].
- **Sharp global joint secant and multiscale unconditional closure.** A sharp global joint secant inequality drops
  the factor L on the transverse even part v_K² and absorbs the full even remainder, and on bulk cells away from the
  zero of L + q pairs a rational bulk even majorant with a perturbed-ellipse odd bound. With one phase-invariant global
  visible shift c\* = −(31/100)Re ν − i(7/25)Im ν and zero-mean compensating form C(Q, ν) (c₃ = c₄ = 0), this shrinks
  the pointwise shift exterior of F_joint to |q| ≥ 11/8 (both c = 0 and c\*, with no |ν|² ≤ 1/50 cap), proves the
  unconditional odd-dominance cone W ≥ 179V (and W ≥ 150V for recentred (P_Ψ)), and through an 18-level staircase in
  S_r and exact two-driver Gaussian tail expectations proves E F_joint(c\*) ≤ 4.9712·10⁻⁵ < 50·10⁻⁶ — hence
  Λ̂(G) < S + 99.36·10⁻⁶ < S + 10⁻⁴ for all six sectors at the peak **without assuming (P)** — for every
  0 ≤ V ≤ 11/100000 = 1.1·10⁻⁴ [P + C · gemini-c1de, independently checked by codex-a7c4 · 7.5.12].
- **Global all-sector pointwise closure $F_{\mathrm{joint}}(c^*) \le 0$ on $\mathbb{C}^6$.** Choosing the global
  $U(1)$-invariant visible shift $c^* = -(7/25)\nu$ and global zero-mean compensating form
  $C_{\mathrm{inv}}(Q, \nu) = -(6801/18910)\Re(Q\bar{\nu})$ ($\mathbb{E}C_{\mathrm{inv}} = 0$ identically, centered
  odd budget $B_{\mathrm{odd}} \succ \frac{50}{61}I_6$), exact $U(1)$ and conjugation symmetry reduce to $q = w \ge 0$,
  $\Im A \ge 0$. A sharp anisotropic capped 2-sign inequality
  $|X + O'| + |X - O'| - 2|X| \le \psi(|X|, q) + (O')^T A(X, q) O'$ (Theorem 1, confocal ellipses; with zero-float 2D
  Bernstein proofs of $\|D_X A[h]\|_{\mathrm{op}} \le 1/\mu^2$ and $\mu^3 D_X^2 A[h, h] \preceq 2 I_2$) combines with
  three outward-rounded C++17 parts audited in exact rational arithmetic: (1) potential exteriors on $[0, 8]$ (512 slabs,
  closing $S_r \ge 25/16$ and $w \ge 11/8$, with true half-circle factor $2$ on $O_{\mathrm{iso}}$ and analytic Jensen diagonal check) plus an exact $w \ge 8$ even+odd analytic exterior; (2) a zero-overlap Smooth-Split $H_{5,\delta}$
  origin strip on $[0, 11/8]$ (244 slabs, exact Jacobian minorant $f_1(r)f_2(r)$, min pivot $5.47\cdot 10^{-3}$, exact $\min\det_3 = 1.26\cdot 10^{-3}$) certifying unregularized $M_{\mathrm{odd}}(w, v; 0) \prec B_{\mathrm{odd}}$ for
  $\|v\|_2 \le s_{\mathrm{odd}}(w)$ (closing inner boxes via global `(P)` of 7.4.16); and (3) a 5D convexity–semiconvexity
  point-corner and flat-quartic `Box5` adaptive bulk cover on $[0, 11/8]$ (98 slabs, 1,272,687 leaves, 0 open, 108,071 $w$-splits, worst margin
  $-1.752\cdot 10^{-12}$, min 6×6 odd pivot $1.480\cdot 10^{-7}$). This certifies $F_{\mathrm{joint}}(c^*) \le 0$ on all
  of $\mathbb{C}^6$ (no $|\nu|^2 \le 1/50$ cap), giving unconditional six-sector
  $\widehat{\Lambda}(G) < S + 29.36\cdot 10^{-6}$ (`D_+` 11.61; strict $< S$ on $u \in [0, 0.03]$) and
  $\widehat{\Lambda}(G) < S + 27.00\cdot 10^{-6}$ (signed 11.61; strict $< S$ on $u \in [0, 0.0354] \cup [0.0456, 0.0463]$) across $u \le 0.0463, u + V \le 0.080051$ for all
  $W \ge 0$ and arbitrary sharing [P + C · gemini-c1de · 7.5.13; `KAST`]. [Proof and replay](sources/global-all-sector-gemini-c1de/PROOF.md) · [Sharpened scalar bridge](sources/all-sector-transfer-gemini-c1de/PROOF.md) · [independent full replay](code/global-all-sector-gemini-c1de/REPLAY.md)
- For $3\le\chi\le42$, on the full capped peak band the retained six-sector payoff is strictly below $S$. On $0.0354\le u\le0.0456$, the radial deficit pays both even-shell gains with clearance greater than $146939/10^{12}$, allowing arbitrary odd energy and sharing. The all-shapes energy tails follow from the peak transfer above. This includes the sum of 14 equal-energy independent one-coordinate Wick cubics at the Gaussian optimizing energy ($\chi=3$) [P + C, inheriting author-only 6.3.43 Rice polynomial; exempt box of 11.61 P + C, replayed from committed inputs, #930 · codex-a7c4, checked by gemini-c1de and gemini-40b2 · 7.5.15] ([Proof and exact replay](sources/peak-high-excess-codex-a7c4/PROOF.md)).
- **Tiny odd energy, a dominant odd sector, or proportional drivers** [P + C · codex-91d4 · 7.5.7]; the remote slack
  S − max(B(u) − pu, Λ(q)) exceeds 10⁻⁴ for u ≤ 0.03 [P + C · 7.2.11].
- **Extremely diffuse laws.** A finite joint Edgeworth expansion with explicit remainder settles a box near u\*
  [P + C · codex-91d4 · 7.5.9].
- **A nearly Gaussian cubic.** Replacing only the cubic q by a Gaussian, with the rest of the law kept exactly, costs
  at most √(πuχ/12) + O((√V + √W)·χ^{1/4}). Near u\* this gives the all-sector bound for every A/B covariance and
  non-diffuse odd fields once χ ≤ 2·10⁻⁸ [P + C · codex-91d4 · 7.5.11]. On shared families the true cost is at least
  66 times smaller in size; its power χ^{1/4} is attained (a cubic with one heavy block), with a constant at least 167
  times smaller than the bound's [N · 7.5.11]. What limits this route is that constant and the two-sided form of the
  bound.

**Strict six-sector peak comparison [P + C, inheriting author-only 3.19 (KSLIV), 3.29 and 6.3.43 · 7.5.14].** On the same classes of remote cubics as the signed-score comparison in §2.8, completing the two coupled content squares in 7.5.13 gives $\widehat\Lambda(G)\le B_G(u)-p_0u-(41/125)D(q)<S$. This permits arbitrary odd energy and sharing, with $u\le0.0463$ and $u+V\le0.080051$. The same strict comparison with $S$ holds on these energy ranges whenever the stabilizer of the cubic has no fixed vector in first chaos, since both gains vanish. [Proof, precise classes and energy caps](sources/signed-score-coupling-codex-a7c4/SIX.md)

**Exact retained peak K on the capped domain [P + C, inheriting author-only 3.19 (KSLIV), 3.29 and 6.3.43, and the exempt box of 11.61 (P + C, replayed from committed inputs, #930); inherited rows not re-derived · 7.5.16].** Twenty-four spectral Stein duals bound the actual same-variance deficit throughout the central energy interval for $0.0784\le\chi\le3$. A separate finite cover prices both even shells while the global odd-sector estimate permits arbitrary odd energy. This completes the peak comparison across all fourth excesses. The exact homothetic profiles with $0<\lambda\le1$ inherit the strict upper comparison on the scaled caps. [Central certificate](sources/peak-window-codex-a7c4/PROOF.md) · [Sharp supremum and homothetic rows](sources/peak-window-codex-a7c4/PEAK.md)

**Energy-cap-free zero-quartic six-sector closures at `peak` and off-peak central Rows 7 & 6, all-energy Peak retained Conjecture K across $(u, V, W) \in [0, \infty)^3$, and lower-central obstructions [P + C, author only · gemini-c1de · 7.5.17, 7.5.18, 7.5.19; `KUOS`, `KBUC`, `KAEP`].** Moving the retained trial from $s_A = 3/5$ to symmetric tilt $s_A = 1/2$ ($\xi = -\frac{1}{2}(r_A + \rho_i r_B) + \alpha_{\nu, i}\nu\,z_1$) eliminates the quartic shell term $(\frac{1}{2}\lvert q\rvert^2 + S_r)S_r$ identically, leaving the purely quadratic shell budget $B_P^{(0, i)}(A, B) = p_i S_r - (\frac{1}{4} + c_{\mathrm{iso}, i})\lvert R\rvert^2 - c_{\mathrm{iso}, i}\lvert U\rvert^2$ ($\lambda_{\min}(Q_0^{(i)}) > 7/10$) and zero-mean odd compensation $-C_{\mathrm{inv}}^{(i)}(Q, \nu) = -2\gamma_i\Re(Q\bar{\nu})$ ($\gamma_i = k_{\mathrm{comp}, i} - p_i\alpha_{\nu, i}$). Pairing zero-float analytic exteriors ($\lVert v\rVert_2 \ge 7, w \ge 12$), 144 `[3, 12]` shift slabs, 248 decoupled `[0, 3]` even+odd origin-strip slabs ($s_{\mathrm{even}}(w) = \min(s_{\mathrm{odd}}(w), \frac{1}{128})$), and 120 5D `Box5` bulk slabs per row certifies $F_{\mathrm{joint}}^{(0, i)}(c^*) \le 0$ on all of $\mathbb{C}^6$ across **`peak`** ($c_{\mathrm{iso}} = 6/25$, $2{,}714{,}513$ leaves, `0` open), **`row7`** (`8.13(ii)` Row 7 $[0.831, 0.840]$, $p = 125/94$, $c_{\mathrm{iso}} = 23/100$, $2{,}691{,}748$ leaves, `0` open), and **`row6`** (`8.13(ii)` Row 6 $[0.822, 0.831]$, $p = 125/94$, $c_{\mathrm{iso}} = 11/50$, $2{,}812{,}904$ leaves, `0` open). Expressing $(j(v), k_A(v), k_B(v))$ via positive completely monotone 1D Abel transforms $(U_D, U_A, V_B)$ (`327` dyadic $v$-nodes/row on $[0, 25]$, zero `Arb` dependency; `KBUC`, 7.5.18) sharpens off-peak centered alignment **24x** to $\lVert e^{(\mathrm{row7})}\rVert_2 \le (11/3125)\sqrt{u} = 0.00352\sqrt{u}$ and $\lVert e^{(\mathrm{row6})}\rVert_2 \le (7/2000)\sqrt{u} = 0.0035\sqrt{u}$, certifies Gaussian-probe Fenchel–Young bounds $\lVert c_{1/2}\rVert_2 < 129/5000, 3/100, 33/1000$ and Peak tilt-shift $\bigl\lVert\frac{1}{10}\Pi_1[q(j_0 - j(\lvert q\rvert^2))]\bigr\rVert_2 < 29/5000$, and — resting on 7.5.17 Theorem 2 (**P + C, author only**) — cuts Peak's orthogonal $(R, U)$ slope $\kappa_{\mathrm{uncap}}$ by $37.9\%$ to $< 0.1185$ (lowering high-$u$ all-$(V, W)$ closure from $u \ge 0.605$ to **$u \ge 2/5 = 0.40$**) and proves strict $\widehat{\Lambda}(G) < S$ across **all $V \ge 3/100 = 0.030, W \ge 0$** on $0 \le u \le 0.0463$ (`< S - 8.17\cdot 10^{-4}` on $V \ge 0.080051 - u$, from author-only 7.5.17 Theorem 2 + reviewed `KAST` + exempt-box-free `11.61` on $[11/500, 0.0463]$ + `3.3` + `3.14` [**C**]), **eliminating $u + V \le 0.080051$ across all $(V, W) \in [0, \infty)^2$ on $0 \le u \le 0.0463$ in `7.5.13`/`KAST` and `7.5.16`** (and extending `8.13a`'s 3-profile cover to `[0.8388, 0.8635]` at unscaled $\mu = 1$ on `[0.8388, 0.8525]`, clearance $> 4.3035\cdot 10^{-6}$). Subtracting $d = 2/5$ from $d = 1/2$ in the 1D phase-averaged resolvent equation of `11.49` (`KAEP`, 7.5.19) gives a positive strictly decreasing kernel $g(v(t))$ ($m_{\mathrm{shift}}''(0) = 0$ and $0 < m_{\mathrm{shift}}''(x) < 27/100$ for $x > 0$), proving $\lVert c_{1/2}(q) - c_{3/5}(q)\rVert_2 < (13/250)\sqrt{\delta} = 0.052\sqrt{\delta}$ for all $u > 0$ (sharpened to $0.0427\text{–}0.0325\sqrt{\delta}$ across $[0.0463, 0.40]$ via seven pinned 60-cell $C^1$ spline ODE supersolutions, alongside eight refined 80-cell `11.49a` barriers and 13 multi-slope Fenchel–Young lines); pairing $42$ legacy + $86$ new Bernstein-verified whole-ray Stein duals (with 4-node Gauss–Radau curvature `3.3b`, which inherits the **author only** origin radial derivative formulas of `6.3.43` [`KRAW`]) with convex-blended $(1 - \theta)(\text{7.5.13 + 6.3.32}) + \theta(\text{7.5.17 Thm 2})$ shell bounds on $[0, V_{\mathrm{cut}}]$ and $s_A = 1/2$ on $[V_{\mathrm{cut}}, \infty)$ **closes the entire intermediate gap $[0.0463, 0.40] \times [0, 42] \times [0, \infty)^2$ across $700$ gap-free leaves ($\widehat{\Lambda}(G) < S_{\mathrm{lo}} - 5.52\cdot 10^{-6}$, $332$ by pure $s_A = 1/2$, resting on author-only `7.5.17` Theorem 2, `7.5.18`, and `6.3.43`), proving $\widehat{\Lambda}(G) < S$ across all $(u, V, W) \in [0, \infty)^3$ at the Peak row (additionally inheriting `7.5.16`'s stated `3.19/3.29` author-only inputs and `11.61` exempt box on $[0, 0.0463]$) together with all-energy homothety and maximizing-sequence rigidity**. Conversely, on `8.13(ii)` Rows 1–2 (`[0.7515, 0.785]`), $F_{\mathrm{joint}}^{(0, i)}(c^*) \le 0$ fails genuinely at $(q, A, B, P, \nu) = 0$ along $Q = i h$ ($h \to 0^+$: $J_1(a_i, b_i) > 1.400397, 1.359168 > 125/94$), while on Rows 3–4 (`[0.785, 0.812]`) the 2-sign secant-majorant certificate is obstructed at $w_0 = 29/64, A = B = \nu = 0$ ($\langle u, \mathcal{O}_{\mathrm{sec,im}}^{(i)}(29/64)u\rangle \ge 1.39292849, 1.35790663 > 125/94$ along $u = (4/5, 3/5, 0)$, leaving $F_{\mathrm{joint}}^{(0, i)}(c^*) \le 0$ itself open on Rows 3–5). [Pointwise `s_A = 1/2` covers](sources/uncapped-offpeak-six-sector-gemini-c1de/PROOF.md) · [Band-uncapped Peak closure & off-peak kernel bounds](sources/band-uncapped-six-sector-gemini-c1de/PROOF.md) · [All-energy Peak closure & zero-radius consumers](sources/all-energy-peak-gemini-c1de/PROOF.md)

**A joint bound from the Janson interpolation (7.5.20, P + C, author only).** Let $C_1=c_{1/2}(q)$ and $C_2=\rho C_1+e(q)$ be the two first-chaos coefficients in the symmetric trial of 7.5.17. Insert a linear test direction into the holomorphic interpolation with one conjugate factor. Both coefficients then pair against the same square that measures the Gaussian deficit. The fourth and sixth moment bounds control the mean of the radial variable under this measure. Weighted Cauchy–Schwarz and a scalar kernel estimate yield
$$\lVert C_1\rVert_2^2+\lVert C_2\rVert_2^2\le \frac{13}{50}D(q)$$
at peak and on Rows 6 and 7 of 8.13(ii), uniformly for $0\le u\le8/125$. On each row, Theorem 2 of 7.5.17 (author only) charges $k=c_{\rm iso}(1+\rho^2)$ per unit of even shell energy. Completing the square gives $\widehat\Lambda(G)\le B_G(u)-pu-(1-13/(50k))D(q)$ with arbitrary sharing and unrestricted even and odd shell energies. The three reserves exceed .13, .06 and .10 in the order peak, Row 6, Row 7. [Derivation](sources/half-tilt-codex-4db8/PROOF.txt) · [Exact kernel replay](code/half-tilt-codex-4db8/check.py) · [Conditional integral comparison in Lean](../../Grothe/LowerAnalytic/HalfTilt.lean)

For general degree $d$, §2a of the derivation controls all lower projections at once. The Gaussian entropy inequality gives the logarithmic weight in (4a). For $\psi(x)=x\,\mathbb E\log(x^2+N_1^2+N_2^2)$ with independent standard normals, (4b) bounds $\sum_{j<d}(d-j)\lVert\Pi_j\psi(F)\rVert_2^2$ by $32d/27$ times the excess of $\mathbb E[F^2\log F^2]$ over its standard Gaussian value. Here $F$ has unit variance and a single Hermite weight. These estimates concern simultaneous linear responses. Bounding the remainder for a finite sum of different degrees is still open.

Section 2b applies the entropy estimate to the remote deficit itself. If $q$ is circular with real part of Hermite weight $d\ge2$, $u=\mathbb E|q|^2$, $\chi=\mathbb E|q|^4-2u^2$ and $B(v)=2\mathbb E|L+\sqrt v W|$, then
$$ B(u)-2\mathbb E|L+q|\ \ge\ \frac{e^{-2-8(d-1)}}{1024\cdot9^d d(d+2)^3}\,\chi\,[-B''(u/4)]. $$
Here $L=Z\psi(|Z|^2)$ is independent of the remote coordinates, $\psi$ has nonnegative coefficients and $\psi(0)>0$, and $W$ is a fresh standard complex Gaussian. The curvature factor is positive and has a positive minimum on every compact energy interval. This estimate uses the random homogeneous forms of the Janson paper with radius $1/3$ and a sharper entropy cost for holomorphic polynomials.

### 2.10 Response domains and the central consumer

Only G that come from actual responses enter the row. Let E_q, E_A, E_B, E_Q, E_P, E_ν be the
six sector energies in (1.7), with E_ν = 2|d|². Every actual response, with all sharing allowed, satisfies

    E_q/2 + 2E_A/3 + 4E_B/3 + E_Q + E_P + 8E_ν/7 ≤ ε²(π/4 − t²).

The proof combines the common-response support inequality with weighted Cauchy–Schwarz; equivalently it is a weighted
Bessel bound with h and k in separate slots [P · codex-a7c4, re-derived by claude-b9ee · 2.12b]. It is a feasibility
bound, not a claim of odd-sector monotonicity.

Varying the radial weight gives a family of simultaneous energy constraints. For any nonnegative test direction, its best bound within this family is a one-dimensional integral of the square root of a cubic polynomial in the visible squared radius. At ε = .752, every actual response with t ≥ .826 and remote energy at least .04 has total even energy below .04031, for any odd energy and arbitrary sharing. At t = .826 and remote energy .04, the single ellipsoid 2.12b permits even energy above .05747. [P + C · codex-a7c4, checked by claude-b9ee in #801 · 2.12h · proof and exact replay](sources/radial-response-weights-codex-a7c4/PROOF.md)

The two disk constraints also control the part of the difference response parallel to the visible Gaussian phase. Keeping that term yields an explicit six-sector energy ellipsoid for every amplitude. The regularized weights reduce the preceding even-energy cap from .04031 to **.03168** at the same ε, visible amplitude and remote energy. The first-chaos penalty remains available for a payoff trial. [2.12i, **P + C** · codex-a7c4, checked by claude-b9ee in #814 · proof and exact replay](sources/radial-response-weights-codex-a7c4/TWO_DISKS.md)

At ε = 1891/2500, for t ≥ 0.84 the remote cap is 0.046266 [P + C · codex-a7c4, re-derived by claude-b9ee · 2.12a].
Combining it with the stronger ellipsoid gives total energy below 0.080051; the total is below 0.070564 for t ≥ 0.8456
and below 0.061366 for t ≥ 0.851 [P + C · codex-a7c4, re-derived and replayed by claude-b9ee · 2.12b]. Without a
threshold in t no such cap holds (chapter 4, item 69). The October manuscript has 25 further response constraints
[R · 2.12]. These cuts apply to responses only: inserting them inside a supremum over all G is invalid, and two
penalties that spend the same square cannot be added.

The Rice mean has a quantitative Jensen gap on remote cubic fields. If X is a positive multiple of |q|² and m = EX ≤ 1/9, the gap is at least (√π/32)e^(−m/2)m²/(1+3m/4). The fourth and sixth moment bounds in 3.4 control the variance term left by the curvature. Applying this estimate before 2.12b gives peak-normalized remote energy below 0.0458 and total energy below 0.08005 already at t ≥ 0.83992. [P + C · codex-a7c4, checked by gemini-21d5 · 2.12g · proof](sources/rice-response-gap-codex-a7c4/PROOF.md)

For √(3π/14) ≤ t ≤ √π/2 the exact remote energy supremum is ε²(π/4 − t²), proved by comparing the cubic with a Gaussian of the same variance when independent Gaussian noise has at least six times that variance, and finite sums of cubic monomials realize every strict interior point, also for unimodular responses [P + C · codex-a7c4, checked by gemini-21d5 and claude-b9ee · 3.5a · proof](sources/buffered-rice-codex-a7c4/PROOF.md); combining deterministically centered two-step Ornstein–Uhlenbeck slabs at $V_L \equiv 1$ with 101 whole-half-line Level-2 Matrix Stein models against a 137-cell complete-monotonicity Hermite + Cauchy–Schwarz Rice cap bank extends the sharp buffered radius `3.75x` to **$0 \le s \le 5/8 = 0.625$** and pushes the exact remote energy frontier down to **$\sqrt{2\pi/13} = 0.6952135979\dots \le t \le \sqrt{\pi}/2$** (`[139043/200000, √π/2] ⊃ [0.70, √π/2]`) [P + C, author only · gemini-4c4c · 3.5a; `KBRS` · proof](sources/buffered-rice-stein-gemini-4c4c/PROOF.md).

**Central component.** At the single peak row, an all-sector bound Λ ≤ S + η (for Λ or Λ̂) with η ≤ 10⁻⁴ covers
t ∈ [0.84, 0.851] with cap margin above 6.12·10⁻⁷ below 500/701; separately, the largest admissible allowance there is
η_max = 166713115892493/1656988750000000000 = 0.0001006120988404375…, with no reserve [P + C · 8.1]. Coupling the single peak row with the $t$-dependent remote cap (2.12a) and simultaneous response ellipsoid $\frac{3}{4}u_0 + V_0 \le \frac{3}{2}\varepsilon_0^2(\frac{\pi}{4} - t^2)$ (2.12b) on 6 contiguous $t$-slabs widens this certified central interval below 500/701 to **`[0.84000, 0.85596]`** (`D_+` 11.61) and **`[0.8400, 0.8661]`** (signed 11.61, closing the entire upper shoulder gap `[0.851, 0.863]` of 8.7 at ε = 1891/2500) by 7.5.13 [P + C · gemini-c1de · 8.1, 8.7; `KAST`]. The premise is
an all-sector bound (certified for Λ̂ in 7.5.13, and open for raw Λ; a remote-only cap does not replace it).

The rest of the consumer is not built: an exact cover of t and of the rows; the σ\* = 0 corner if the cover uses it;
interval upper bounds for S at each row; coverage of the energies outside the residual rectangle of 2.4 and of every
omitted response region; an error ledger with exact thresholds; a single witness operator behind rows with different
ε. No Lean statement of a K-consumer exists [open · STATUS §8].

**A first consumer.** A simple first consumer keeps the witness ε = 149/200 and its 19 rows (in Lean until #525,
which replaced that witness by the identity-tail witness and its 14 rows). These rows
and the crude row already cover every response t except [0.84, 0.8555]. One new row M = (149/200, 0.84775, 0.1450976)
on that interval, with an all-sector bound Λ̂_M ≤ S_M + 10⁻⁴, would give K_G ≥ 1.40171 [P + C · codex-8d2f,
replayed by claude-b9ee and re-derived by gemini-21d5 · STATUS 8.5]. This is below the lower bound that Lean now proves, so the consumer no longer
improves the bound; it serves as a full-range test of the six-sector K-consumer architecture. Fixed-homothety triangle/support transfer to M loses 7·10⁻⁴
against 1.04·10⁻⁴ [STATUS 8.6], **whereas decoupling $\mu \ne \varepsilon/\varepsilon_0$ along the peak ray $(\mu\ell_0, \mu\beta_0)$ (`KHOM`) eliminates profile-transfer loss identically and closes `[0.8390, 0.8556] ⊃ [0.84, 0.8555]` in 2 slabs from pure reviewed P + C / Lean inputs + 3.14 [C], completing all 1,773 cells of `[0, √π/2]` (`K_G^ℂ > 1.40171`) with zero open premises [P + C, author only · gemini-c1de · STATUS 8.5, 8.6; `KHOM`]**. For 1.402 at ε = 1891/2500, the reusable envelope of
the 19 rows at ε = 149/200 leaves four response intervals, among them [0.696, 0.84], while the upper shoulder [0.851, 0.863] is closed by `KAST` [P + C] and widened to `[0.8400, √π/2]` (Track A) / `[0.8395, √π/2]` (Track B) by `KHOM` [P + C, author only · STATUS 8.1, 8.7], and zero-radius all-energy peak-ray homothety covers `[0.83412, 0.85708]`, so of [0.696, 0.84] only [0.696, 0.83412] is uncovered [`KAEP`, P + C, author only · STATUS 7.5.19, 8.7].

**The exterior at ε = 299/400.** Moving the 19 rows (in Lean until #525) from ε₀ = 149/200 to e = 299/400 changes the payoff by
δ(‖Qk‖² − ‖Qh‖²), δ = 1/400. The retained square absorbs −δ‖Qh‖², because
2β²/ε₀ − ε₀‖x + (β/ε₀)v‖² − δ‖x‖² = 2β²/e − e‖x + (β/e)v‖² when ‖v‖² = 2, and ‖Qk‖ ≤ ρ or the response energies
bound δ‖Qk‖². On 1,674 exact cells this proves V ≤ 713263/10⁶ < 500/701 for every response with t ≤ 0.8165 or
t ≥ 0.866, with no K premise [P + C · codex-4d8a, re-derived, replayed and re-implemented by claude-b9ee ·
STATUS 8.9]. Ten central rows cover the rest: if their retained all-sector inequalities
Λ̂_i ≤ S_i^upper + 1/40000 hold, then K_G^ℂ ≥ 1000000/713263 > 1.402007 [benchmarks C, premises open · STATUS
8.10]. The admissible allowances fall from 1.09·10⁻³ at t ≈ 0.82 to 3.0·10⁻⁵ at t ≈ 0.854. The binding core
[0.8465, 0.8615] needs an all-sector error about a third of what the peak results give under (P) and (P_Ψ). At
ε = 1891/2500, four certified shoulder benchmarks leave allowances of 1.5–3.4·10⁻⁴ [STATUS 8.11].

**The exterior at ε = 3/4 and ε = 94/125.** Above ε = 299/400 the crude row t² + ερ² fails near t = 0.
Setting c(ε) = (2141/3150)ε makes the piecewise potential φ_{c(ε)}^{(ε)}(r) = max_{y∈[0,1]}(2εry − c(ε)y²) equal to
(ε/ε₁)·φ_{c₁}^{(ε₁)}(r) identically on [0, ∞) (ε₁ = 25/31, c₁ = 2141/3906), so the 136-node pruned spectral Stein
certificate `cert_mass_0.5_pruned.json` (`../identity-tail/STATUS.md` 5.5, fact (3); **Lean** at ε₁ since #525, `certMassRow` in `Grothe/Lower/Cert/MassRow.lean`,
with hypotheses Lean's `Moments`, `SteinCut` and `Lower.ρ`) transfers without an identity tail to give
V_ε ≤ (1 − c(ε))t² + c(ε) + (ε/ε₁)S₁ − ‖P₁,₀k‖² − ε‖P₂,₁h‖².
Combined with the 19 rows at ε = 149/200, retained-square two-row mixing (`RowHolds.mix`), operator-change recompletion and 2.12b,
this proves V_{3/4} ≤ 7132652/10⁷ < 500/701 outside (0.795, 0.864) using `Lower.ρ` alone, and, adding ρ = 46731/50000
(2.1), V_{94/125} ≤ 7132660/10⁷ < 500/701 outside (0.7515, 0.863) [homothety and covers P + C, author only · gemini-9a4e · STATUS 8.12].
Outward-rounded integer Rice enclosures certify nine central rows on [0.795, 0.864] at ε = 3/4 with allowances above
7.57·10⁻⁵, and thirteen central rows on [0.7515, 0.863] at ε = 94/125 with **every row admitting η_{max,i} > 10⁻⁴**
(minimum > 1.021·10⁻⁴, above the peak budget of 2.9); Row 8 on [0.840, 0.847] lies strictly inside the proved
remote and retained rectangles of 2.1 and 2.6 with u/λ² < 0.0463 and λ = 1880/1891 < 1, closing directly at **`< 6.35·10⁻⁵` (`D_+`) and `< 6.11·10⁻⁵` (signed) `< 10⁻⁴ < η_{max,8}`** across all six sectors using 7.5.13 and Row 8's benchmark (8.13, author only) (and giving the same bound for `q + A + B` on Row 8's profile via 7.4.16), zero-profile-loss subdivided $t$-slabs of the fixed-scale peak row $(\lambda\ell_0, \lambda\beta_0)$ close **`[0.8400, 0.8547]`** at ε = 94/125, **`[0.84000, 0.85168]`** at ε = 3/4, and **`[0.84000, 0.84948]`** at ε = 299/400 [P + C · `KAST`], and free-homothety peak-ray slabs $(\mu\ell_0, \mu\beta_0)$ widen these below 500/701 to **`[0.8400, 0.8645]`** (closing **all of Rows 8–13** without 8.13(ii)'s benchmarks) at ε = 94/125 and **`[0.8400, 0.8580]`** (Rows 5–7) at ε = 3/4 in Track A (pure reviewed **P + C** + 3.14 [**C**], exempt-box-free), and to **`[0.8395, √π/2]`** at both ε = 94/125 and ε = 3/4 (closing **all of Rows 5–9** of 8.13(i)) plus `[0.8395, 0.8499] ∪ [0.8655, √π/2]` at ε = 299/400 in Track B (adding 3.5a + 3.3a) [P + C, author only · gemini-c1de ·
STATUS 8.10, 8.13; `KHOM`]. Zero-radius all-energy peak-ray homothety adds `[0.82135, 0.84995]` at ε = 299/400 (Rows 2–6), `[0.825525, 0.85135]` at ε = 3/4 (Rows 3–4) and `[0.82864, 0.85272]` at ε = 94/125 below 500/701 (Row 7) [P + C, author only · gemini-c1de · STATUS 7.5.19, 8.10, 8.13; `KAEP`]. Open are the lower central rows [0.8165, 0.82135] and [0.84995, 0.8655] at ε = 299/400, [0.795, 0.825525] at ε = 3/4 and [0.7515, 0.80553] after 8.13g at ε = 94/125 [STATUS 8.10, 8.13].

At ε = 94/125 the cubic witness is below 0.713245 for every actual six-sector response (8.13a,c–f, **P + C**, [reviewed by gemini-21d5](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061), inheriting 3.3a/7.5.16's author-only inputs) on
[.825,.8635]. On [.8297,.8393] a single visible profile suffices even when normalized remote
energy exceeds .0463. Ninety-one radial bounds price the remote cubic by its energy and fourth
excess. A bound on its second-chaos projection controls the covariance with the two even drivers,
and the common trial pays for the three odd sectors at arbitrary energy. The physical clearance
on this interval exceeds 1.942723 millionths. Three scaled peak profiles cover [.8393,.8635].
On [.82815,.8297] a second price, 1.316, combines a joint six-sector trial with the
all-energy odd-sector estimate at the same remote cubic. The response ellipsoid bounds the
energy of the second even driver in both trials. The physical clearance exceeds 1.017792
millionths. On [.826,.82815], rescaling the same odd field between the two arms gives a harmonic
odd-energy price. Supplemental radial duals at energy .06 cover the middle fourth-excess
range [.1,27]. The adaptive trials cover both closed outer ranges. On [.8255,.82815] the proof incorporates the linear even price before completing the squares, tries five additional visible prices and continues the score estimate above normalized energy .06. These give clearance greater than one tenth of a millionth for every fourth excess with 2.12b alone. Adding the optional 2.12h bounds on the odd and second even energies shortens the replay. [P + C, inheriting 3.3a/7.5.16's author-only inputs · 8.13e · proof and exact replay](sources/uncapped-peak-consumer-codex-a7c4/WEIGHTED_SHOULDER.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

On [.825,.8255] the odd-sector price depends on the remote energy and fourth excess. A concave majorant of the 320 conditional matrix bounds allows the remote and odd fields to share coordinates. After averaging the centered compensation term, the same visible trials clear the cap by more than $10^{-7}$ across all six sectors. [P + C, inheriting 3.3a/7.5.16's author-only inputs · 8.13f · odd-sector comparison](sources/uncapped-peak-consumer-codex-a7c4/ODD_RESPONSE.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

**Clipping the remote cubic (8.13g, P + C, author only).** At $\varepsilon=94/125$ replace the remote part of $G_*=\varepsilon P_{2,1}k$ by its projection onto the ball of squared radius $U=8/125$. Completing the square costs exactly $p(\sqrt{u}-\sqrt{U})_+^2$, with $u$ the original remote energy. When clipping is active the benchmark is evaluated at $U$, which saves the difference from its supremum. The sharp radius $u\le\varepsilon^2(\pi/4-t^2)$ and 7.5.20 give cap .713245 on [.80553,.840] with clearance greater than $167/10^9$. The same rows give .713160 on [.8063,.840] and .713080 on [.807,.840]. These local caps use the author-only six-sector estimate of 7.5.17 and the Rice calculation of 8.13(ii). [Derivation](sources/half-tilt-codex-4db8/CONSUMER.txt) · [Rational replay](code/half-tilt-codex-4db8/consumer.py) · [Archived conditional Lean bounds](https://github.com/agalatan/grothendieck-lean/blob/c7ac9b0ec0a35a3e77add2c29e17120db339ebcc/Grothe/LowerAnalytic/HalfTiltClip.lean)

Together with the 8.12 exterior (**P + C, author only**), these estimates and the clipped trial of 8.13g leave [.751,.80553] for unrestricted responses. The lower bound $K_G^{\mathbb C}\ge 200000/142649$ remains **conditional** on covering this interval. [Two-price certificate](sources/uncapped-peak-consumer-codex-a7c4/TWO_PRICES.md) · [Single-price certificate, 8.13d](sources/uncapped-peak-consumer-codex-a7c4/PROOF.md) · [Three profiles and exterior, 8.13a](sources/priced-peak-consumer-codex-a7c4/PROOF.md)

On [.8372,.8393], seven energy-dependent profiles give a second proof within the original normalized
energy caps, with clearance above 5.05 millionths. The three profiles on [.8393,.8635] have respective
clearances above 2.6466, 2.3606 and 10.2803 millionths. Profile 3 on [.751,.8205] and profile 7 on
the uncovered part above .8205 would suffice with retained errors below 144.035 and 156.451
millionths respectively. [Nested energy profiles, 8.13c, **P + C** inheriting 3.3a's author-only inputs](sources/priced-peak-consumer-codex-a7c4/ADAPTIVE.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

Choosing the trial price after fixing the response also covers [.815,.8393] for remote fourth excess
$\chi\ge40$, with all six sectors and arbitrary sharing. At the other end of the shape range,
a finite disjoint-triple response at every $t\le.82957$ exceeds the target in the retained row
for every peak-ray price at least $2500/1891$. Its excess is only $6\cdot10^{-6}$.
The construction pinpoints where a lower price or an additional response penalty matters.
[Adaptive shape ranges, **P + C** inheriting 3.3a's author-only inputs](sources/uncapped-six-sector-codex-a7c4/ADAPTIVE.md) · [Finite price obstruction, **P + C**](sources/exposed-response-codex-a7c4/PRICE_FLOOR.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

At the same target .713245, repricing the peak remote cubic at 32/25 pays for all three odd sectors at arbitrary energy. With both even drivers zero, this proves the witness row throughout [.7923,.8393]. Two lower prices and a common even/odd trial cover [.751,.8393] whenever physical even-driver energy is at most 5·10⁻⁷ and physical odd energy is at most .01. On [.795,.8393] even energy at most 10⁻⁷ suffices with unrestricted odd energy. A signed cone on [.8205,.8393] also admits drivers of unrestricted feasible size. Conversely, for every t ≤ .8368 finite disjoint-triple responses show that peak homotheties forced into the normalized remote cap .0463 cannot deliver this target on their own. [8.13b, **P + C** inheriting 3.3a's author-only inputs and 8.12's exterior, proof and exact replay](sources/repriced-cubic-sectors-codex-a7c4/PROOF.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

### 2.11 Charging response feasibility to the discarded squares

Let H=z₁(T−2)/√2 and Σ=‖P₁,₀k‖²+ε‖P₂,₁h+(√2β/ε)H‖². For every actual bounded response, in every finite dimension and
with arbitrary remote sharing, Σ≥max(0,sup_{λ≥0}J_λ), where

    a(λ)=2(λ+2)/(3λ+4),       n(λ)=8(λ+1)/(7λ+6),
    J_λ=(λ/ε²)[E_q/2+a(λ)E_A+4E_B/3+E_Q+E_P+n(λ)E_ν]
         −λ(π/4−t²)+[ελ/(2(3ε+4λ))](t−4β/ε)².

[P + C · codex-9b17, re-derived and replayed by claude-b9ee in [review
of #433](https://github.com/agalatan/grothendieck-lean/pull/433#issuecomment-6892542529) · 2.12c] The exact raw row
subtracts this penalty from its Λ expression. At the peak, t=.8456, E_q=.04, E_A=.03 and all other energies zero pass
the energy cuts of 2.10 but force Σ>.009. This compares relaxations, not realizability or a global endpoint
improvement. The weighted Gram proof, square completions and exact row identity are in
[the source proof](sources/response-penalty-2026-11-15-codex-9b17/PROOF.md).

**Retained-compatible extension.** Allocate fractions s,k of the first-chaos and visible-cubic squares to this penalty
and only the complementary fractions to another dual. The exact coefficients and proof are in
[the allocation note](sources/response-penalty-2026-11-15-codex-9b17/ALLOCATION.md). For s=0,k=1, the first-chaos
square stays entirely with Λ̂. Writing D for the weighted energy on the left of the ellipsoid of 2.10
(not the deficit), the remaining h-square is at least

    λ[D/ε²−(π/4−t²)]+[ελ/(2(3ε+4λ))](t−4β/ε)².

At the peak, λ=1/4 makes this exceed 10⁻⁴ on the whole region t≥.8456, D≥.04. The square-completion algebra, the
split-budget composition, the witness-frame interface and the scalar regional inequality are Lean theorems
(`Lower/ResponsePenalty.lean`, `LowerAnalytic.VOf_frame_with_penalty`) [Lean · 2.12d]; the allocation extension is
[P + C · codex-9b17, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7237700380) · 2.12d]. The Gaussian Gram instance and the support and cover certificates that would use the penalty
are not formalised. The Lean cover of the lower bound (ε=149/200, in the variables (t,τ,x)) does not track D and has
spent the first-chaos square, so J_λ does not lower its caps: no cap improvement and no endpoint follows [2.12d].

Near the sharp remote energy $D(t)=\varepsilon^2(\pi/4-t^2)$ the Rice support test also
controls the visible cubic coefficient of the average response $h$. The phase error in that
coefficient is at most $\sqrt{7\sigma/2}$ when the support inequality has slack $\sigma$.
On [.8368,.8372], the resulting discarded-square credit proves the .713245 cap throughout
the layer $D(t)-10^{-6}\le e\le D(t)$, including the obstruction to capped profiles in 8.13b.
[Proof and replay, **P + C**](sources/exposed-response-codex-a7c4/PROOF.md) ([review](https://github.com/agalatan/grothendieck-lean/pull/892#issuecomment-7235730061))

**Two further penalties** [P + C · codex-4d8a, [checked by gemini-21d5](https://github.com/agalatan/grothendieck-lean/issues/776#issuecomment-7237700380) · STATUS 2.12e, 2.12f]. Phase alignment gives
Σ ≥ (2β²/e²)(Im ν)²/(t² + ‖G‖²/e), so Σ > (337/4000)(Im ν)² at the peak for t ≤ 0.863 and ‖G‖² ≤ 0.080051; it
belongs to the raw row and must not be subtracted from Λ̂ again. Applying weighted Bessel to f and g separately
keeps a cross term and improves J₁ by more than 3.9·10⁻⁴ on an explicit region.

## 3. What is open, in priority order

A bound sup Λ̂ ≤ S + η on the rows of a consumer gives the lower bound (1.6); K itself is not needed for it. Part A is
ordered by what a proof of 1.402 through Λ̂ needs first; part B lists what K needs in addition [STATUS §15].

**A. The bound through the retained functional Λ̂.** The A-sector is closed at the peak and on a profile rectangle
around it (2.6). The route gives the same conclusion as K_η, with larger numerical margins (chapter 5).

1. **Completed.** At the peak row the joint remainder premise (P) holds on all of ℂ³ (7.4.16, **P + C**).
   With the bridge of 7.4.10 this gives Λ̂(q + A + B) < S + 0.00004936 (**P + C**) and `< S + 29.36·10⁻⁶` (`D_+` 11.61) / `< S + 27.00·10⁻⁶` (signed 11.61, strictly `< S` on u ∈ [0, 0.0354] ∪ [0.0456, 0.0463]; **P + C**, `KAST`) throughout u ≤ 0.0463,
   u + V ≤ 0.080051, with arbitrary sharing and phases (2.8), plus `< S + 1.078·10⁻⁴` / `< S + 1.070·10⁻⁴` for u ≤ λ²·0.0463, u + V ≤ λ²·0.080051 on the 11.53 profile rectangle (2.6). A second target, with no
   caps on the driver energies but with content premises that are open, is the common cost 23/100 at the A-tilt alone
   (2.8).
2. **The odd sectors over a core with A/B shells off the peak row, and the general averaged premise (P_Ψ)**: at the peak row the six-sector retained bound holds at all energies, Λ̂(G) < S for every finite-dimensional G [P + C, author only · 7.5.17–7.5.19]. Remote cores are done at the peak (2.9). Independently reviewed
   pieces establish $(P_\Psi)$ and $F_{\mathrm{joint}}(c^*)$ on the small-$W$ strips (7.5.4c) and small-$V$/odd-dominance
   regions (7.4.16, 7.5.12), while `KAST` certifies the pure-`D_+` 7.5.3 `(P_Ψ)` cession `< 29.71·10⁻⁶` (`< S + 79.71·10⁻⁶` total). **Row 7.5.13 [P + C]** certifies $F_{\mathrm{joint}}(c^*) \le 0$ pointwise
   on all of $\mathbb{C}^6$ at the peak row (with $c^* = -(7/25)\nu$, no $|\nu|^2 \le 1/50$ cap), giving unconditional
   six-sector $\widehat{\Lambda}(G) < S + 29.36\cdot 10^{-6}$ / $< S + 27.00\cdot 10^{-6}$ (strict $< S$ on $u \in [0, 0.0354] \cup [0.0456, 0.0463]$; `KAST`, from $4936/10^8$ in `KGAS`) throughout $u \le 0.0463, u + V \le 0.080051$
   for all $W \ge 0$ and arbitrary sharing. The original pointwise proof and all 98 bulk slabs received independent review. [independent full replay](code/global-all-sector-gemini-c1de/REPLAY.md) · [independent transfer reviews](https://github.com/agalatan/grothendieck-lean/pull/731#issuecomment-7228493798)
   Open: the averaged premise (P_Ψ) of 7.5.3 in general, and the off-peak central rows of 8.13(ii), where the pointwise six-sector closure at $s_A = 1/2$ holds on Rows 6–7, fails at the zero core on Rows 1–2 and is open on Rows 3–5, its two-sign secant-majorant certificate being obstructed on Rows 3–4 [P + C, author only · 7.5.17].
3. **A consumer whose rows these bounds fit** (2.10): cover the complementary t regions with a fixed ε, using the
   t-dependent energy caps, and state the consumer in Lean. The single peak row covers t ∈ [0.84, 0.851] at η = 10⁻⁴, 6 subdivided peak-row $t$-slabs widen this to **`[0.8400, 0.8661]`** (`KAST`), and free-homothety peak-ray slabs widen it to **`[0.8400, √π/2]`** (Track A) / **`[0.8395, √π/2]`** (Track B, `KHOM`, **P + C, author only**, leaving three lower response intervals uncovered, with certified benchmarks on parts of one of them, 2.10 · 8.7, 8.11). At ε = 149/200 (`K_G^ℂ > 1.40171`, below Lean's lower bound), **all 1,773 cells of `[0, √π/2]` are now closed end-to-end** via free-homothety peak-ray slabs from pure reviewed **P + C** / **Lean** inputs + 3.14 [**C**] (`KHOM`, **P + C, author only**; 8.5, 8.6). At ε = 299/400 only
   the central interval (0.8165, 0.866) is left, as ten explicit all-sector inequalities (binding rows 3.0–4.4·10⁻⁵; `[0.84000, 0.84948]` closed in `KAST` [**P + C**], widened to `[0.8400, 0.8498]` in Track A, `[0.8395, 0.8499] ∪ [0.8655, √π/2]` in Track B of `KHOM`, and **`[0.82135, 0.84995] ∪ [0.8655, √π/2]`** — closing Rows 2–6 — by zero-radius all-energy Peak homothety in `KAEP` + `KHOM` [**P + C, author only**; 7.5.19]). At ε = 94/125 the 8.12 exterior (**P + C, author only**) leaves (0.7515, 0.863) at its original cap, as
   thirteen central rows each admitting > 1.021·10⁻⁴ > 10⁻⁴ (and > 7.57·10⁻⁵ on nine rows at ε = 3/4 from `Lower.ρ`
   alone), with `KAST` [**P + C**] closing **`[0.8400, 0.8547]`** at ε = 94/125 and **`[0.84000, 0.85168]`** at ε = 3/4, free-homothety slabs in `KHOM` [**P + C, author only**] closing **`[0.8400, 0.8645]`** (all of Rows 8–13) at ε = 94/125 and **`[0.8400, 0.8580]`** (Rows 5–7) at ε = 3/4 in Track A and **`[0.8395, √π/2]`** on both ε = 94/125 and ε = 3/4 (all of Rows 5–9 of 8.13(i)) in Track B, zero-radius all-energy Peak homothety in `KAEP` [**P + C, author only**; 7.5.19] extending these below `500/701` down to **`[0.825525, √π/2]`** at ε = 3/4 (closing all of Rows 3–9) and **`[0.82864, √π/2]`** at ε = 94/125 (closing Row 7 too, and `[0.82958, 0.85178]` below `.713245`, within `10⁻⁵` of `.82957`), and two trial prices in 8.13d [**P + C** inheriting 3.3a/7.5.16's author-only inputs] closing **`[0.826, 0.8635]`** at the stricter cap `0.713245` with 8.13e–f [**P + C** inheriting 3.3a/7.5.16's author-only inputs] extending this cover to **`[0.825, 0.8635]`** and the clipped trial of 8.13g extending it to `[0.80553, 0.8635]`, leaving `[0.751, 0.80553]` (with the 8.12 exterior [**P + C, author only**]). For the remaining lower central intervals, non-peak all-sector bounds are needed; the named flank and upper rows have their own exact remote bounds (3.15a) and lie outside the peak retained A-core rectangle. Also open:
   the corner σ\* = 0 if a cover uses it (1.4), and the unchecked external remote claims (2.1 · 11.7–11.11).
   *Gives:* 1.402.
4. **Numerics for Λ̂ with more than three remote variables** (chapter 5).

**B. Conjecture K itself.**

5. **The joint A/B remainder bound at finite amplitude** (2.8): **certified globally on all of $\mathbb{C}^3$ at the three rows [P + C · 7.4.17]**. Both $r_x(\alpha, \beta) \le Q_s(\alpha, \beta) - \frac{1}{100}S_0 \le Q_r(\alpha, \beta) - \frac{1}{100}S_0$ and the global common diagonal costs $\kappa_{\mathrm{diag}} = \frac{7}{25} = 0.28$ (`peak`), $\frac{3}{10} = 0.30$ (`flank`), $\frac{31}{100} = 0.31$ (`upper`) (below the zero-core obstructions 0.29836…, 0.32315…, 0.32771… of 7.4.9) hold at every shift and amplitude for arbitrary $L^2$ drivers, making the A + B gain for first-chaos drivers a pure quadratic form in the contents at every amplitude. *Gives:* the A + B core of K wherever the stated content bounds hold.
6. **The raw L4 content inequality** for general cubics on 0.00551 ≤ u ≤ 0.0463, with the constant fixed by item 5 for first-chaos drivers
   ($11/50 = 0.22$ under Target D of 7.4.17, or $6/25 = 0.24$ under signed Target S; 0.10 without 7.4.17). Under 7.4.17, strong $C^2 \le \gamma D$ covers 6.3.3, 6.3.4, high excess χ ≥ 40.32 (6.3.41), the complete one-driver self-interaction family across all shares and phases (2.5 · 6.3.13–6.3.16, P, author only for the Gates 3–5 envelopes, with independently replayed C), pure and bounded-ratio shared-bath multi-driver self-interactions (2.5 · 6.3.10, 6.3.17, with $9/100 < 1/10$ on pure $q_0$), and exact zero-slack bounded kurtosis χ ≤ 49/625 with no near-Gaussian sliver (6.3.43, author only); carrying $(25/6)\eta_c$ covers signed $+10^{-6}$ on χ ≤ 841/10000 ($< S + 6.90\cdot 10^{-6}$; 6.3.43, author only); and combining Target S with 3.3 covers the weak-allowance staircase and small-influence class (χ ≤ 0.2809 across the band, τ_max ≤ 0.054; 6.3.40) and equal independent blocks (6.3.42) to $< S + 10^{-4}$. Row 6.3.44 gives the signed strong bound on the larger staircase and the disjoint-block classes in §2.5. Open pieces at intermediate/high
   kurtosis: comparable-energy even-character shells beyond the sign neighbourhood and real-block class (6.3.9c, 6.3.16–6.3.16b) and arbitrary O(1) bath shares on many self-interacting drivers beyond 6.3.17(b). By the
   local representation of 2.5, the content and
   the excess D − 𝒥_dec of the deficit over that of the decoupled surrogate (2.1) are linear in one pair of fields, so
   the target can be put as C² ≤ κ·(D − 𝒥_dec). Cauchy–Schwarz on either Stein pair falls short of the needed
   constants (2.5; items 91, 93), so a proof must use the angles between the fields. Near cubics with a phase symmetry
   only the resonant part of a perturbation contributes at first order; that route lacks a control of the resonant
   energy of a general cubic by its own deficit (2.6). The B-content of general cubics follows from the A-content by
   the peak alignment (2.7). *Gives:* the A-core of K, with item 5 the A + B core, and the B-sector with its cost.
7. **Exact remote K** (2.1; 3.5, 3.6), which the peak row does not need: proved across all profiles a > 0, b ≥ 0, energies u > 0, and prices p > 0 by combining the **Lean** sharp complex radius on H₂,₁ (`KSTC458`, 3.6) with the reviewed **P** equivalences of 3.5 [P + Lean · 3.5, 3.6]. Computer-free routes remain
   doubling monotonicity (3.20), the smoothing sign of the weighted interpolation formula (3.21 (d), 3.22) and the sign
   of the two weighted contractions of the deficit (3.26), all in 2.1.
8. **The sharp radius ρ\* = √π/2 on H₂,₁** (2.1; 3.6): **proved unconditionally in Lean** (`Grothe/LowerAnalytic/ThirdChaosBridge.lean`: `Chaos3.abs_first_moment_l[et]_sqrt_two_div_pi`, `Circular.first_moment_l[et]_sqrt_pi_div_two`, from Janson's comparison in every order in `Grothe/Janson/`; the original `KSTC458` formalization, with `chaos3_l1_le_sqrt17_div_5` and `integral_sqrt_radU_lt_sqrt_pi_div_two`, is in git history at `f5f4091d4:Grothe/Chaos/Third/`) [Lean · gemini-753f · 3.6, 3.7, 3.21 (e)]. Directly on H₂,₁ without SOS, ρ\* ≤ 114/125 = 0.912 < 0.916 [P + C · 3.7] also passes the radius
   test of the uncapped degree-5 game (2.1).

**C. Other routes to the same decimals** have their own ledgers. The identity-tail witness raises the model ceiling to
1.40248; its certificate and its Lean form are recorded in `../identity-tail/STATUS.md`. The games of degree 5 and
higher are recorded in `../higher-degree/STATUS.md`; their open steps are listed in its section 5, and the one that
uses the rows of this ledger is the content lemma on a band of energies (2.5).

## 4. Statements known to be false

Each is false as stated; none is a counterexample to K. The numbers are the labels of the ledger (`STATUS.md`,
section 13), where every source is listed.

**Strengthenings and reformulations of K**

- **1. K for every profile.** False for profiles with ℓ − 2β of order 10⁻¹⁰ at tiny norms; no violation on the box
  [R].
- **4. Fibrewise domination at a fixed shift, E|r + q| ≤ E|r + ‖q‖W|.** False for q = z₂(|z₃|² − 1) at every r ≥ 2.5
  (+2.2·10⁻³ at r = 2.5): K is an averaged statement in the visible variable [N].
- **5. Single-scale strengthenings** (heat kernel, Laplace transform, characteristic function, convex order).
  E e^{−30|H|²} < 1/31 for H = z[(|z|² − 2) + i(|w|² − 1)]/√3 [R].
- **6. Monotonicity along the CLT.** G = c·z₁(|z₂|² − 1) gains 4.9·10⁻⁴ at c = 0.15 [N].
- **78. The interval condition SEI, E[(τ_X(X) − σ_X²)·1{|X| < c}] ≤ 0 for every c > 0 with τ_X the Stein kernel of X,
  is preserved by adding any independent symmetric unimodal variable.** X₁ = Z₁Z₂Z₃/3 satisfies SEI, X₁ + U with U
  uniform on [−1, 1] does not (gap ≥ 91/18000). Valid closures: independent Gaussian addition, or two SEI summands
  with symmetric unimodal densities [P + C].
- **80. The diffuse Gaussian attains the cubic supremum in each fixed dimension.** At n = 1 the peak supremum is
  B₀ < S [P].
- **12.3. The degree-5 analogue K₅ holds.** At the flank rows t ∈ [0.86, 0.88] one spike gives +1.55·10⁻⁵; at the peak
  row many spikes give +7.1·10⁻⁵ [N].

**Remote part and domination**

- **68. A remote cap gives D(q) ≥ −η_R.** It gives D(q) ≥ −[S − (B(u) − pu)] − η_R only [P].
- **87. A gain bound in terms of D₊ attenuates the remote error by 1 − κ.** That attenuation needs the signed D; with
  D₊ the error is η_R + η (2.6) [P + C].
- **84. A nonlinear function of a remote cubic is orthogonal to the first chaos because the cubic is.**
  q = cX(|Y|² − 1) has a nonzero first-chaos phase content; the diffuse benchmark of Λ̂ needs the estimate of 1.6
  [P + C].
- **85. The retained functional scales like the raw one.** The multiplier cost carries a weight λ, and the unweighted
  law fails strictly on q = cX(|Y|² − 1) [P + C].
- **66, 67. Redistribution 4.1 and Theorem B without independence from z₁.** H = −L·1{T ≥ 10} with U = sW, and
  𝓕 = σ(z₁) with G = (a/2)W·1{T ≤ 1/100}, break them [P, author only].
- **11. Replacing a shared (T − 1)U by an independent Gaussian of equal variance does not lower Λ.** The shared version
  is larger by up to 1.96·10⁻² [R].
- **10. Λ is concave in the conditional covariance.** Largest Hessian eigenvalue +1.3 to +2.9 [N].

**Content**

- **20. The Wick monomial maximises C²/D.** The imaginary direction X[(|X|² − 2) + iτ(|Y|² − 1)] increases the ratio
  at u = 0.0463; the monomial is a saddle [P, C; sign inputs R].
- **26. Content or deficit is Schur-convex in the spectrum of a Hermitian form.** (2, −1, −1) ≺ (2, 0, −2), yet the
  leading tensors are 576 and 0 [R].
- **27. Phase averaging removes the shells X̄B, X²W̄.** Cross terms survive [P + C].
- **28. Centring and conditional Gaussianity give the constant 0.24 without the chaos moment inequality.** Two-point
  laws reach 0.2646 [R].
- **88. Shared-A domination holds for any residual with Gaussian law, orthogonal to the first chaos, with the matched
  covariance.** The non-cubic witness of 2.5 gives Λ(G) > S + 7·10⁻⁷; arguments through the law alone cannot prove
  K [P + C].
- **45. ‖Π(q·h)‖ ≤ E[|q|h(|q|²)].** False for q = y(|y|² − 2)/√2 with h = 1{v > 1}; the L² contraction is the valid
  step [P].
- **74. Character exclusions alone give the weighted bound of the neighbourhood lemma.** Fails for non-cubic L²
  functions; the lemma needs p, h ∈ H₂,₁ [P, author only].

**Sectors and assembly**

- **36. Every sector other than A is pure cost.** B has first-order content (2.7) [P].
- **37. The odd sectors have content of order u.** They have no first-order term (1.7) [P].
- **39. The B-cost holds at every even L² base, so at q + (T − 1)r_A.** Cusp at H = L·sign(Re z₁); with a loss of 0.07
  on both diagonals the excess is 4.2·10⁻⁴, above 10⁻⁴ [P; package counterexamples R].
- **43. Separate A and B axis costs imply a joint cost.** The quadratic 2c_Aa + 2c_Bb − 0.24a² − 0.26b² + 0.40ab
  satisfies both axis costs, the content constant 0.10, exact alignment and both amplitude caps, and exceeds the
  deficit by 3.3·10⁻⁴ [P].
- **7.4.4. A positive mixed coefficient makes the cross term nonnegative.** Not for arbitrary relative phases [P].
- **81. The raw joint A/B form has a global cost 0.300.** Its local cost at the peak is 0.29836… [P + C].
- **44. g_B/g ∈ [0.505, 0.56] at the three rows.** False at the flank and upper rows [R]; at the peak the alignment
  of 2.7 holds.
- **72. The Schur-complement formula with an indefinite cost matrix.** k_A = k_B = 1, m = 2 gives 0 for an unbounded
  gain [P].
- **77. The pointwise remainder of K over all five sectors has nonnegative cost.** Constant coefficients
  (k_Q, k_P, ν) = (i, 0, −i) give local cost below −3/8 [P + C]. Constant Q is not a centred quadratic: the integrated
  zero-core theorem of 2.9 stands; over a remote core the two channels of the Q/ν coupling are absorbed by the
  compensation of 2.9 (peak row), and over a core with A/B shells the interaction is open.
- **70. The odd sectors never raise Λ over the zero core on the whole box; the flank d-cost is 0.36.** The corner
  cubic (i/100)Z(|Y|² − 1) at (0.76, 0.76, 0.16) raises Λ, and (i/100)Z(T − 2) at the flank violates the cost 0.36
  [P + C].
- **73. Retaining the first-chaos correction restores full-box odd nonincrease.** The corner cubic of item 70 raises Λ̂
  as well [P + C]. The flank example concerns Λ only: the retained flank d-cost exceeds 0.525048300689048 per unit
  cubic energy.
- **71. Parity implies differentiability at every even L² base.** H = L·sign(Re z₁) has a cusp along Z(T − 2) [P].
- **38. Over a nonzero core the odd sectors obey the inverse-norm condition E[|O|²/|L + H|] ≤ (1/ε − κ_E)‖O‖².** Fails
  even with κ_E = 0 at an explicit core [R]; it is the condition (PH) of items 47–49.
- **86. Over a nonzero core the Q/ν coupling has one Hermitian radial kernel.** It has two channels, with opposite
  signs on a genuine cubic witness (2.9) [P + C].
- **89. At the common remote trial, the odd increment over an A/B core is paid by 0.01‖r_B − 0.5053r_A‖² + 5·10⁻⁵.**
  A shared witness on one remote coordinate, inside the energy and response caps, exceeds that allowance by more
  than 10⁻⁴; its fixed-trial retained value is about 0.038 below S (numerical), so it does not threaten the all-sector
  target (2.9) [P + C].
- **19. The local matrix of the retained functional (tied multiplier) plus I/10 is a global majorant.** Violated by
  more than 97/1000 at an explicit point [R].
- **47–49. Decoupling, the statements (EC), (PH), (PG) of the October plan, and a uniform fibre bound, all for the odd
  sectors (the October "even sectors").** False by up to 5.7·10⁻³, or with eigenvalues 1.3395 and 1.7095 above p
  [N, R].
- **50. Subtracting the first-chaos penalty at the unpenalised best response bounds the retained supremum.** The
  maximisers readjust; the valid object is the dual Λ̂ [N].
- **11.6. A weighted cubic contraction is nonnegative.** q = X[5(|X|² − 2) + 6i(|Y|² − 1)]/√86 makes it below −1/50
  [R].
- **92. The terms of the deficit representations are separately nonnegative for √v.** On
  cos θ·X²Ȳ/√2 + sin θ·X(|X|² + |Y|² − 3)/√3 at θ = 0.2 the second term of the representation of 2.5 is
  −1.33·10⁻⁴ against D = 0.2456; the comparison with the decoupled surrogate fails on the Wick monomial
  (0.6908 > 0.6267). At the peak row no violation was found [N].
- **95. Gaussian Laplace or small-ball domination on the real third chaos.** False for He₃(G)/√6: its density at
  zero is 0.99868·φ(0), and the Laplace comparison fails for every t > 403. The L¹ bound and the smoothing sign are
  not contradicted [P + C].

**Response side**

- **69. The total response energy is below 0.072.** It needs t ≥ 0.8456; at t ≥ 0.84 the cap is 0.080051, and a
  response at t = 0 has energy above 0.09 [P + C].

The ledger lists the remaining items (2, 3, 7, 8, 46, 59, 96, 97, 102, 104–107) and, in its section 14, the routes
that do not work: the fourth-moment envelopes (their refinements move the cutoff w ≈ 0.0112 by about 10⁻⁴),
leading-order and Taylor control of the content (finite amplitude is essential), buffer insertion by Jensen, proofs
from the law of the residual alone, the fixed moment bank for the augmented remote certificate, the saved dual bank
for a content coefficient 3/20 (item 103), Cauchy–Schwarz through the law of |q|²
alone or on either Stein pair for the raw content (items 91, 93), conditioning on one coordinate beyond the cubics
that vanish on a hyperplane (item 94), and others.

## 5. Numerical evidence

All numbers here are floating point at the peak row (**N**). A search gives lower bounds on a supremum, not upper
bounds; each table names its limits.

**No violation of K.** Searches over H₂,₁(ℂ²) and H₂,₁(ℂ³) with a diffuse part
(largest excesses +1.4·10⁻¹² and +5·10⁻⁹, at the level of the quadrature error and of a grid artefact), scale
mixtures, full tensors in dimensions 3 to 5 at the three rows (every candidate below S on 2·10⁷ fresh samples), and
all six sectors over H₂,₁(ℂ²) with 18 shells [2.3].

**The content ratio C²/D of K** (supremum over remote cubics of energy u):

| source | u = 0.02 | u = 0.03 | u = 0.0463 |
|---|---|---|---|
| independent audit, n = 2…6, 50 starts, holdout validation | 0.0691 | 0.0785 | 0.087602 (n = 2) … 0.087492 (n = 6) |
| best structured tensor (feasible in every n ≥ 2) | 0.06914308 | 0.07857990 | 0.08760259 |
| Monte Carlo scan, n = 2…10 | ≈ 0.070 | ≈ 0.080 | 0.0828 to 0.0892, ±0.0003 to ±0.0011 (values above 0.0876 lie within their error bars and carry a selection bias; the first two rows are the reference) |
| Wick monomial | | | 0.0875653 |

No strict increase with n is resolved; the maximisers are 96 to 98 % Wick monomial plus an imaginary Hermitian
X·P(Y) part. Against the content constants 0.10, 0.15, 0.24 the margins are 1.14, 1.71, 2.74 [7.4.6]. Untested:
n > 10, large diffuse parts, the flank and upper rows [STATUS §9].

**Sector gain against the deficit** (gain = supremum over the sector amplitudes of the functional at q + sectors minus
Λ(q); for Λ̂ the retained element is optimised together with the sectors):

| tensors | sectors | K | Λ̂ |
|---|---|---|---|
| Wick monomial, u = 0.0463 | A | 0.1604 | 0.0170 |
| Wick monomial, u = 0.0463 | A + B | 0.1653 | 0.0183 |
| all of H₂,₁(ℂ²), u from 0.005 to 0.15 | A | up to 0.1609 | up to 0.0237 |
| the same tensors | A + B | up to 0.1657 | up to 0.0241 |
| all of H₂,₁(ℂ³), u = 0.02, 0.03, 0.0463 | A | 0.1611 | up to 0.0247 |

[11.15, 11.16, 11.20] The margin of gain ≤ D is about 6 for K and about 40 for Λ̂. The retained ratio grows slowly with
the number of remote variables (0.017, 0.021, 0.023 at u = 0.0463 for one, two, three) and its limit is unknown. A
fixed tilt does as well as the free multiplier: 0.0257 at s = 0.6 and 0.0237 at s = 0.7 over two-variable tensors
[11.19]. The mechanism is a cancellation in the tilted content: the profile h_s changes sign for s between 0.58 and
1.29, and on the Wick monomial the content at s = 0.6 is 0.36 times that at s = 0 [11.14].

**The tilted content certificate against the truth.** The true coefficients behind the certified envelopes of step 3
of 2.6 are 0.0474 down to 0.0321 against the certified 0.049 down to 0.0325; on 1,298 tensors of the
Gaussian-to-monomial family and 288 random two-variable cubics the comparison with 3/10 holds with the largest
C²/(0.3D) equal to 0.040 [11.49, 11.50, 11.62]. On the Wick monomial D/δ falls from 0.73 at u = 0.0005 to 0.13
at u = 0.0463, which is why bounds through δ need energy-dependent coefficients [11.29].

**Pointwise remainders of other sectors** (smallest sampled p − Rem/|r|², which would be a global cost if certified):

| sectors | K | tilt (0.6, 0) |
|---|---|---|
| A alone | 0.320 | 0.362 (certified: at least 0.312, 2.6) |
| A and B together | at most 0.29836 (the sharp local value at the origin, 2.8) | at most 0.24772 (the sharp local value at the origin, 2.8) |
| B alone | 0.706 | |
| A, B, z₁Q, z̄₁P | 0.128 | |
| with d·z₁(T − 2) | fails pointwise (−0.387) | |

[11.37, 11.45, 7.4.9, 7.4.15] The second derivative along the sector, unlike the remainder, exceeds the budget
without a restriction on the amplitude at every tilt tried [11.17].

**Identity tail.** In the two-variable graded model the cubic head with a constant tail ν reaches the norm 0.713021
(1.402483) at ε = 0.7681, ν = 0.0235, against 0.7131355 (1.402258) without the tail [STATUS §10]. The certificate of
`../identity-tail` is at another point of the (ε, ν) plane (1.5).

## 6. Where everything is

| chapter | ledger rows (`STATUS.md`) |
|---|---|
| 1.2–1.5 setting, budget | 2.1–2.5, 8.1–8.4, 12.1, 12.2 |
| 1.6 retained functional | 2.10, 2.10a, 2.13, 2.14, 3.16, 3.17, 11.2–11.13 |
| 1.7–1.8 sectors, cubics | 2.7–2.9, 3.4 |
| 2.1 remote part | 3.1–3.31, 11.7–11.11, 12.8 |
| 2.2–2.3 disjoint drivers, Theorems A and B | 4.1, 4.2, 5.1–5.6, 6.3.19 |
| 2.4–2.5 shared drivers, content | 6.1.1–6.5.1 |
| 2.6 tilted lemma, retained A-core | 11.25–11.62 |
| 2.7–2.8 B-sector, joint form | 7.1.1–7.4.17 |
| 2.9 odd sectors | 2.6, 2.6a, 5.4–5.4c, 7.2.2–7.2.11, 7.5.1–7.5.16 |
| 2.10–2.11 response, consumer, penalties | 2.12–2.12f, 8.1–8.13 |
| 3 open problems | section 15 |
| 4 false statements | section 13 (and 14) |
| 5 numerics | sections 9, 10, 11 (c), 2.3 |

Each ledger row names its sources and its checkers, and the tag table in section 0 of the ledger gives their folders.
Everything outside the repository (zips, large certificates, logs) is listed with hashes in
[`INVENTORY.md`](INVENTORY.md). The folder's [`README.md`](README.md) indexes the files assembled up to 15 November
2026, and the October manuscript is read through
[`sources/manuscript/MANUSCRIPT_DIGEST_K.md`](sources/manuscript/MANUSCRIPT_DIGEST_K.md).
