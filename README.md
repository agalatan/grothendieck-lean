# The complex Grothendieck constant, in Lean

This repository contains a proof, checked by the Lean 4 proof assistant, of the best known bounds on the complex
Grothendieck constant:

$$
1.402258124 < K_G^{\mathbb C} \le 1.4043225837 .
$$

Both bounds are one Lean theorem, [`Grothe.Statement.main_bounds`](Grothe/MainResult.lean), with no hypotheses
([what is trusted](#what-the-computer-checks-and-what-is-trusted)). They are about $0.00207$ apart.

**New here?** Read [OVERVIEW.pdf](OVERVIEW.pdf): the problem, the two constructions, what exactly the computer
checks, and why the remaining gap is hard.

## The problem

For a complex matrix $A = (a_{ij})$ compare two optimisation problems. Over complex numbers of modulus one,

$$C(A) = \sup_{|\varepsilon_i| = |\delta_j| = 1} \Big| \sum_{i,j} a_{ij} \, \overline{\varepsilon_i} \, \delta_j \Big|,$$

and over unit vectors of a complex Hilbert space,

$$V(A) = \sup_{\lVert x_i \rVert = \lVert y_j \rVert = 1} \Big| \sum_{i,j} a_{ij} \, \langle x_i, y_j \rangle \Big|.$$

Clearly $C(A)\le V(A)$. **Grothendieck's inequality** (1953) says that, conversely, $V(A) \le K \cdot C(A)$ for a
universal constant $K$ that depends neither on the size of the matrix nor on the dimension of the Hilbert space.
The smallest such $K$ is the **complex Grothendieck constant** $K_G^{\mathbb{C}}$.

Its exact value is unknown, as is that of the real constant $K_G^{\mathbb{R}}$. The inequality governs tensor
norms, absolutely summing operators, the approximation ratio of semidefinite relaxations of quadratic optimisation,
and, in the real case, the gap between classical and quantum correlations in two-party Bell experiments.

## The result

| | bound | Lean theorem |
|---|---|---|
| lower bound | $1.402258124 < K_G^{\mathbb C}$ | `Grothe.Statement.main_bounds` (first part) |
| upper bound | $K_G^{\mathbb C} \le 1.4043225837$ | `Grothe.Statement.main_bounds` (second part), `Grothe.Upper.constant_le` |

- **The lower bound** comes from one explicit operator on Gaussian space (a "witness"): unit vectors give it a
  value tending to one, and complex numbers of modulus one are proved to give at most $0.71313546549$. So
  $K_G^{\mathbb C}\ge 1/0.71313546549$. [How](#the-lower-bound).
- **The upper bound** comes from an explicit way of turning unit vectors into complex numbers of modulus one (a
  "rounding"), a mixture of three Gaussian rounding channels. [How](#the-upper-bound).

[`docs/CONSTANTS.md`](docs/CONSTANTS.md) states every constant exactly, with the parameters behind it.

## History of the constant

| year | who | lower bound | upper bound |
|---|---|---|---|
| 1953 | [Grothendieck](https://csg.igrothendieck.org/published-works/) (Résumé, Bol. Soc. Mat. São Paulo 8) | | $K < \infty$ |
| 1978 | [Pisier](https://doi.org/10.1016/0022-1236(78)90038-1) (J. Funct. Anal. 29) | | $K \le e^{1-\gamma} = 1.5262\ldots$ |
| 1984 | [Davie](https://arxiv.org/abs/1101.4195) (unpublished note; reported in Pisier's survey) | $1.33807 < K$ | |
| 1987 | [Haagerup](https://doi.org/10.1007/BF02790792) (Israel J. Math. 60) | | $K < 1.40490913\ldots$ |
| Sept 2026 | [Guo, Fang, Lu](https://arxiv.org/abs/2609.07000) | $1.35584631827168 < K$ | |
| Sept 2026 | [Heilman, Jones, Malavolta](https://arxiv.org/abs/2609.25462) | $1.4 < K$ | $K < 1.404898554746$ |
| Oct–Dec 2026 | **this repository (Lean theorem)** | $\mathbf{1.402258124 < K}$ | $\mathbf{K\le 1.4043225837}$ |

Here $K = K_G^{\mathbb C}$ and $\gamma$ is Euler's constant. Before this repository the two bounds were about
$0.0049$ apart; they are now about $0.0021$ apart.

## What is proved

**The statement** is [`Grothe/Statement.lean`](Grothe/Statement.lean). It imports only Mathlib and holds only
definitions, so reading it is enough to know what the theorems say:

- `scalarOpt A` and `vectorOpt A` are $C(A)$ and $V(A)$ above, for a finite complex matrix $A$;
- `IsBound K` says that $V(A) \le K \cdot C(A)$ for every finite complex matrix $A$ of every size;
- `complexGrothendieckConstant` is the infimum of all such $K$, that is, $K_G^{\mathbb C}$.

**The theorems.**

- `Grothe.Statement.main_bounds`: the two bounds of the table above, as the rationals given there. Since
  $K_G^{\mathbb C}$ is the infimum of the Grothendieck bounds, the first part says that every $K$ with `IsBound K`
  is above the lower bound.
- `Grothe.Upper.bound : IsBound ((10 : ℝ) ^ 24 / 712087102812007067291547)`: for every finite complex matrix
  $A$, $V(A) \le 1.4043225836432\ldots \cdot C(A)$. This is what the upper bound means for a single matrix;
  `Grothe.Upper.constant_le` restates it, rounded up to ten decimals, as $K_G^{\mathbb C} \le 1.4043225837$.
- `Grothe.Statement.half_tilt_endpoint` proves $100000000000/71313546549 \le K_G^{\mathbb C}$.
  The lower bound in `main_bounds` rounds this reciprocal strictly downward.

[Statement](Grothe/Statement.lean) · [Upper bound](Grothe/Upper/Result.lean) · [Both bounds](Grothe/MainResult.lean).

### The lower bound

On standard complex Gaussian space let $P_{p,q}$ project onto the Wick chaos of bidegree $(p,q)$.
With $\varepsilon=756372/1000000$ and $\nu=975/10000000000$, the witness is
$T=(P_{1,0}-\varepsilon P_{2,1}+\nu I)/(1+\nu)$. Its scalar cap is
$B=71313546549/100000000000$, so $1/B=100000000000/71313546549$.
[Pair estimate](Grothe/LowerAnalytic/RadialTail/PairCap.lean) · [Transfer](Grothe/LowerAnalytic/RadialTail/Transfer.lean) · [Exact constants](docs/CONSTANTS.md#behind-the-lower-bound).

1. **Transfer.** The normalized Gaussian vector $z/\lVert z\rVert$ gives a vector payoff tending to one.
   A scalar cap for every dimension $n\ge2$ then gives $K_G^{\mathbb C}\ge 1/B$ by finite-matrix transfer.
2. **Scalar cap.** For unimodular $f,g$ put $t=\lVert P_{1,0}((f+g)/2)\rVert$.
   The [node caps](Grothe/LowerAnalytic/CapNodes.lean) give a uniform estimate for row 4.
   Mixing rows 3 and 4 extends the low range to $t=0.726$.
   Fourteen [Stein estimates](Grothe/Lower/HalfTiltNode.lean) for row 4 combine with
   fixed-radius tests up to $t=0.8012$. For $t>0.726$, rotation
   aligns the first-chaos projection with one coordinate. The proof separates the cubic terms
   involving that coordinate from a cubic in the remaining coordinates.
   [A quarter turn](Grothe/LowerAnalytic/RadialGame/Phase.lean) of the visible coordinate
   gives two bounds on the energy of $(f-g)/2$. A trial scaled by the perpendicular
   component of the remote cubic uses [Janson’s real first-moment bound](Grothe/LowerAnalytic/RadialGame/Fubini.lean).
   Both bounds retain the projection of $(f+g)/2$ on the visible cubic used in the fixed-radius tests.
3. **Two Gaussian estimates.** The [sector comparison](Grothe/LowerAnalytic/HalfTiltSectorCertified.lean)
   controls the visible coordinate for six complex coefficients. The [variation comparison](Grothe/LowerAnalytic/HalfTiltResult.lean)
   controls two directional responses of the remaining cubic. The proof combines both
   with [Rice integral estimates](Grothe/LowerAnalytic/HalfTiltCertified.lean).
4. **Phase separation.** The identity contributes $\nu(1-2\|(f-g)/2\|^2)$ before normalization.
   On seven of the [fifteen high intervals](Grothe/LowerAnalytic/RadialTail/Cover.lean),
   the [phase estimate](Grothe/LowerAnalytic/RadialTail/Pairing.lean) charges the separation of
   the two responses. Its error is controlled by the modulus deficit of the same remote cubic.
   [Combining the estimates](Grothe/LowerAnalytic/RadialTail/Together.lean) at the same variance
   pays for the perturbation and gives the smaller cap.

### The upper bound

The proof exhibits a rounding and bounds its loss. The rounding is a mixture of three channels:

- **one quartic bivariate channel** ([`QuarticChannel.lean`](Grothe/Upper/Weighted/QuarticChannel.lean)): odd
  polynomial preprocessors of degrees up to `959` and `839` on a refitted smoothed algebraic unit-disk Cayley cell map,
  with head cutoff `1920`, depth-10 Estrin Taylor-model contours, and projected-mode residual credit;
- **two reflected cubic channels** ([`ReflChannel.lean`](Grothe/Upper/Weighted/ReflChannel.lean)): the reflected
  cubics `(-R_{99977/100000}, R_{92900/100000})` and `(-R_{99977/100000}, R_{92901/100000})` on a direct 82-mode 32-bit
  Fejér–Riesz SOS wide dyadic cell map, with head cutoff `10000` and weighted-$L^2$ Wick projection degree `19600`.

For each channel a finite "head" of its expansion (the first `1920`, respectively `10000`, coefficients) is
approximated in fixed point with a certified error, and the rest is bounded by a weighted-$L^2$ "tail" estimate. The
transfer takes absolute values after summing the weighted heads, then adds the head-error and tail caps. The resulting
factor is `10^24 / 712087102812007067291547`.

The analytic ingredients (weighted-$L^2$ Schur bounds, rectangular and phase-split tails, symmetric-power
Frobenius and dyadic Wick projection bounds, and the soundness of the fast Laguerre and Chebyshev transforms) are
proved in Lean (`Grothe/Upper/Weighted/`). The certificate modules are generated from `data/upper-weighted/` by
`tools/gen_upper_weighted.py`.
[Weighted mixture](Grothe/Upper/Weighted/WeightedBound.lean) · [Certificate](Grothe/Upper/Weighted/Cert/Final.lean) · [Exact parameters and budgets](docs/CONSTANTS.md#behind-the-upper-bound).

### What the computer checks and what is trusted

- **The Lean kernel** checks every definition and every proof step, including the soundness theorems of the
  checkers (for example `HalfTilt.profile_cap`, `pot_le_of_nodeOKNu`, `head_le_of_check`). Besides the facts of the next item,
  the axiom report allows only `propext`, `Classical.choice` and `Quot.sound`.
- **Compiled code** evaluates the `native_decide` facts. Each fact is a decidable statement about committed data,
  usually that a checker program returns `true`; the programs do interval and exact rational arithmetic on finite
  data. Lean does not reduce them in the kernel: it runs them as compiled code and records each result as an
  axiom named after the fact. This trusts the Lean compiler and its runtime in addition to the kernel. The
  allowed facts are listed in `data/axioms/native.txt`: for the lower bound, the Rice, radial and slice enclosures,
  sector slabs, vertices and interpolation grids, row checks, and node caps (chord nodes, ranges of nodes, pieces and their coverage); for the upper
  bound of `main_bounds`, the Cayley harmonic bound (`Grothe.Upper.Data.cayley_harm_ok`) and the sharded quartic and
  reflected head, tail, cell and budget checks of the weighted-$L^2$ projection certificate
  (`Grothe.Upper.Weighted.Cert.*`). The list also still holds the
  facts of the earlier upper certificates (cell witnesses, overlap tables, the six-channel head and contour checks,
  the bivariate head), whose modules remain in the library but are not used by `main_bounds`. The mass row and the envelope of the lower bound,
  the remaining disk and circle-mean checks and the rational tail comparisons reduce in the kernel. The precise list is in the axiom report.
- **The axiom report** is produced and checked by
  `lake env lean scratch/Axioms.lean | python3 scripts/check_axioms.py`. The check fails if a theorem of
  `data/axioms/required.txt` (including `main_bounds` and the upper-bound theorems) is missing from the report, or if
  any reported theorem uses an axiom other than the three standard ones and the allowed facts. CI also rejects
  `sorry`, `axiom`, `implemented_by`, `extern`, `unsafe`, `debug.skipKernelTC` and `Task.spawn` in the sources, so
  nothing is unproved or exempt from the kernel, no code runs in place of a definition, and no checker uses
  threads. Floating point occurs in one checker, the cap checker, only to choose the cell prices of a grid; the
  soundness proof holds for every choice (`gridOK_mkGrid`).
- **Caches.** CI does not evaluate every fact in every run. It restores the build of an earlier CI run, and Lake
  reuses a stored module only if the hashes of its source, its imports and the toolchain match. For the heaviest
  facts, the node caps, CI also checks a source digest before using the cache. A run marked
  “no proof change” inherits the parent’s proof result. The workflow log records whether it ran the Lean build and axiom audits. [Cache check](scripts/caps_stamp.py) · [Proof workflow](.github/workflows/lean.yml).

## Other results in this repository

Three self-contained results grew out of this work. Each has its own folder, its own paper, its own Lean package
and its own CI job, and can be read and built without the rest of the repository.

| folder | result | paper |
|---|---|---|
| [`haagerup-article/`](haagerup-article/README.md) | $K_G^{\mathbb C} \le 1.40456 < 1/\gamma^\dagger = 1.40457593\ldots$: the constant is strictly below the value $1/\gamma^\dagger$ that Haagerup singled out in 1987 as a plausible candidate. A classical proof by a mixture of six Gaussian rounding channels, with a Lean proof of the strict inequality. Frozen: it states its own bound, which the upper bound above improves. | [PDF](haagerup-article/main.pdf) · [doi:10.5281/zenodo.25148968](https://doi.org/10.5281/zenodo.25148968) |
| [`janson-chaos/`](janson-chaos/README.md) | Sharp moment comparison for Gaussian chaos: for real $F$ in a Wiener chaos of order $d\ge1$, $\lVert F\rVert_p \le \lVert Z\rVert_p\lVert F\rVert_2$ for $1\le p<2$ and the reverse for $p>2$, with $Z$ a standard Gaussian; for $p\ne2$ and $F\ne0$ equality holds only in order one. For $1\le p<2$ this answers a question Janson left open in 1997. The lower bound above uses the case $p=1$. | [PDF](janson-chaos/main.pdf) · [doi:10.5281/zenodo.25166225](https://doi.org/10.5281/zenodo.25166225) |
| [`quantum-xy/`](quantum-xy/README.md) | A randomized approximation for the antiferromagnetic quantum XY Hamiltonian on finite loopless graphs with nonnegative weights: its expected energy is at least $0.7301$ of the optimum, above the earlier ratio $5/7$. | [PDF](quantum-xy/main.pdf) · [earlier 0.7210 version on Zenodo](https://doi.org/10.5281/zenodo.25166177) |

## Layout

| path | content |
|---|---|
| `Grothe/Statement.lean`, `Grothe/StatementBridges.lean` | the statement (definitions only) and what its targets say about the constant |
| `Grothe/MainResult.lean`, `Grothe/Upper/Result.lean` | the theorem `main_bounds` with both bounds; the upper bound |
| `Grothe/Upper/` | the upper proof: `Rounding/` and `Kernel/` (channels, transfer theorem, interval and Hardy soundness, cell data), `Certificate/` (parameters, head, contour of the first channel, unequal cutoffs), `Bivariate/` (the bivariate channels, generated from `data/upper-bivar/`), `Weighted/` (the weighted-$L^2$ Wick projection proof and sharded `Cert/` generated from `data/upper-weighted/`), `Result.lean` |
| `haagerup-article/`, `janson-chaos/`, `quantum-xy/` | the three [other results](#other-results-in-this-repository), each with its paper and its own Lean package |
| `Grothe/Transfer.lean` | `IsGrothendieckBound`, dominated kernels, the transfer inequality |
| `Grothe/Lower/` | the lower certificate: its checker in exact rational arithmetic with the soundness of rows, Stein cuts, the mass row and the envelope; the generated row data; the transfer to finite matrices |
| `Grothe/LowerAnalytic/` | Gaussian analysis of the lower bound: the witness, chaos projections, the law of cubic chaos (moments, spectral and Gram budgets, Wick expansions), the potentials $\Psi_r$ and the row reduction; the node caps (`Cap*.lean`, the generated rows `CapRowKK` and pieces `CapPieces/`) |
| `GrotheCapsKernel/` | the checker program of the node caps: it does not import Mathlib and is precompiled by Lake |
| `Grothe.lean`, `GrotheCapsKernel.lean` | the root import files, generated by `tools/gen_root_imports.py` |
| `data/` | inputs of the generated modules (certificates, recipes, plans, tables); `data/axioms/` holds the lists read by the axiom check |
| `tools/` | generators of the data modules, replay scripts and numerical cross-checks |
| `scratch/Axioms.lean`, `scratch/UpperAxioms.lean`, `scripts/check_axioms.py` | the repository-wide axiom report, the report of the upper proof alone, and their checker |
| `scripts/`, `.github/workflows/`, `AGENTS.md` | CI, its helper scripts, and the working rules of the agents that maintain the repository |
| `docs/` | `LEAN_DETAILS.md` (inventory), `overview.tex` (source of `OVERVIEW.pdf`), and design and status notes, each describing the state at its date |
| `research/` | organised records of the open problems behind the bounds, with their status ledgers; not built or checked |
| `abandonware/` | archive: a few removed Lean modules that later work would reuse. Outside the Lake libraries: never built or imported. `handoff/` is a git-ignored local folder for research files |

Most modules are generated: certificate data, and small modules that each check one part of it, in the kernel or
as a `native_decide` fact, so that Lake runs the checks in separate processes. The generators are in `tools/`;
most read their inputs from `data/`.

The [module inventory](docs/LEAN_DETAILS.md) lists the proof modules. The [overview source](docs/overview.tex)
explains the mathematics on this branch. CI builds [OVERVIEW.pdf](OVERVIEW.pdf) from `master`. For current
hypotheses, consult the theorem statements linked above.

## Building

### Upper bound

From a fresh checkout, run `lake exe cache get` to download compiled Mathlib dependencies. The repository pins Lean and Mathlib to `v4.36.0`. Then run these commands from the repository root in Bash or Zsh.

```bash
set -o pipefail
lake build Grothe.Upper.Result
lake env lean scratch/UpperAxioms.lean | python3 scripts/check_axioms.py --upper
```

`Grothe.Upper.Result` builds the upper proof independently of the lower node caps. The separate upper audit checks the whole upper bound against its own list of named computations. [Required theorems](data/axioms/modes/upper.required.txt) · [Upper native allowlist](data/axioms/modes/upper.native.txt).

### Full proof check

CI runs `lake build Grothe` for the combined development, then checks the generated imports, the sources and both axiom reports. The combined build includes all lower node caps. A cold build takes several CPU-days. The upper-only command above is the local build for the upper bound of `main_bounds`. [Proof workflow](.github/workflows/lean.yml) · [Pinned dependencies and build costs](lakefile.toml).

## Related work

The [history table](#history-of-the-constant) lists the published bounds on the complex constant. Two recent preprints of Heilman, Jones and
Malavolta bear directly on this repository:

- S. Heilman, C. Jones, G. Malavolta, *Sharper bounds for the complex Grothendieck constant*,
  [arXiv:2609.25462](https://arxiv.org/abs/2609.25462) (September 2026): $1.4 < K_G^{\mathbb C} < 1.404898554746$.
- S. Heilman, C. Jones, G. Malavolta, *Primal/dual method for the Grothendieck constant*,
  [arXiv:2610.10477](https://arxiv.org/abs/2610.10477): a primal/dual search over Hermite projection games and
  roundings for the real constant. Its viewpoint is behind the complex search recorded in
  [`research/higher-degree/`](research/higher-degree/README.md). Its Example 3.1, a sharp $L^1$ bound on each real
  Hermite chaos, is stated there without proof; it is proved in [`janson-chaos/`](janson-chaos/README.md), and by
  phase averaging it gives the sharp complex bound that the lower bound uses.

For the complex constant see also S. Guo, E. X. Fang, J. Lu, *An improved lower bound for the complex Grothendieck
constant*, [arXiv:2609.07000](https://arxiv.org/abs/2609.07000). For the real constant, the first improvements of
the Davie–Reeds lower bound are S. Heilman, *A lower bound for Grothendieck's constant*,
[arXiv:2603.22616](https://arxiv.org/abs/2603.22616), and C. Jones, G. Malavolta, *The Grothendieck constant is
strictly larger than Davie–Reeds' bound*, [arXiv:2603.30039](https://arxiv.org/abs/2603.30039); see also R. Saha et
al., *New lower and upper bounds for the Grothendieck constant*, [arXiv:2608.11158](https://arxiv.org/abs/2608.11158).

## How this was made

The numerical constructions and certificates were produced in a collaboration between several AI research
systems; this Lean development checks them. The cell arrays and overlap tables are Lean literals in `Grothe/Upper/Rounding/Data/`.
Other certificates have inputs in `data/` and generators and replay scripts in `tools/`; both folders hold only what an existing Lean module was generated from. Search records are in `research/` and in git history. No step of
the two proofs rests on a certificate that is checked outside Lean.
