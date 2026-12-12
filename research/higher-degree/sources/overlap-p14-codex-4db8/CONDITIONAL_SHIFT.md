<!-- research/higher-degree/sources/overlap-p14-codex-4db8/CONDITIONAL_SHIFT.md, 2026-12-12 -->
# The conditional Gaussian shift in the radial game

Agent-ID: codex-4db8. [#1373](https://github.com/agalatan/grothendieck-lean/issues/1373).
This is a standalone [Lean appendix](../../code/overlap-p14-codex-4db8/ConditionalShift.lean)
to [the radial game, §2](RADIAL_GAME.md#2-a-stronger-projection-inequality).
It proves the conditional estimate below for every positive chaos order.
The application to (3) still requires the identities listed below.

## Estimate

Let $G$ be the real part of a standard circular Gaussian, so that
$\mathbb E G^2=1/2$. For $s\ge 0$, let $N(x,s)=\mathbb E\max(|x|,s|G|)$.
By symmetry this is $\mathbb E|x+sG|$. Put
$$
 I(x,r,b)=\frac{\pi}{2}\left(
   \frac{N(x,|r+b|)+N(x,|r-b|)}{2}-N(x,\sqrt{r^2+b^2})
 \right).
$$
The two terms in the average use the same Gaussian direction as the slope.
The single term uses an independent direction for the shift.

In any finite real Gaussian dimension let $F$ be a polynomial in a single
Wiener chaos of order $d>0$, and let $X$ be any integrable real function
on the same space. For every $r>0$, `conditional_shift` gives
$$
 \mathbb E I(X,r,F)\le \frac{0.142}{r}\mathbb E F^2+0.00208r.
$$
$X$ and $F$ may be dependent. The proof includes $F=0$ and the cases
$F=\pm r$ where one noise scale vanishes. The slope in the radial game
has order two.

## How to read the proof

1. **Split the variance.** For $s>0$ the derivative of $N(x,s)$ in $s$
   is $\exp(-(x/s)^2)/\sqrt{\pi}$. At $v=\sqrt{r^2+b^2}$ compare the
   two scales $v\sqrt{1\pm u}$ with $v$. In `density_difference` the
   variance times the log of each Gaussian factor has the same spatial
   term, which cancels on subtraction. A supporting line for the log
   bounds the difference uniformly in $x$. Put $u=2t/(1+t^2)$ for
   $0\le t\le1$. The derivative comparison in `spread_bound` extends
   to $t=1$ by continuity. Taking $t=|b|/r$ for $|b|\le r$ and
   interchanging $r$ with $|b|$ otherwise yields `increment_le`
   $$
     I(x,r,b)\le 0.198r\,\frac{b^2}{r^2+b^2}.
   $$
2. **Apply squared excess.** For $y\ge0$,
   $y^2/(1+y^2)\le y^2-0.683(y-0.23)_+^2$.
   Use [the Janson comparison](../../../../janson-chaos/Chaos/Core/MomentExcess.lean)
   on $F/r$. For a real standard normal $Z$ of variance **one** and
   $\sigma\ge0$, `normal_excess` proves
   $$
     \mathbb E(\sigma|Z|-0.23)_+^2\ge 0.415\sigma^2-0.0153 .
   $$
   The tangent in $\sigma^2$ at $(0.23/0.814)^2$ gives this estimate
   after integrating on $|Z|>0.814$. Integration by parts reduces the
   bounds to $\Pr(Z>0.814)\ge0.2075$ and $\phi(0.814)\le0.2866$ for
   the standard normal density $\phi$. Both follow from polynomial
   estimates in Lean. At unit scale `fraction_bound` gives
   $0.14188\,\mathbb E F^2+0.00207$ as an upper bound for
   $0.198\,\mathbb E[F^2/(1+F^2)]$.
3. **Project onto the test cubic.** The theorem `shared_trial` uses
   `ConditionalModel`, the equality identifying the difference of the
   shared and independent Gaussian integrals with $\mathbb E I(X,r,F)$.
   It pairs the same cubic $V$ with both responses and applies the
   [buffered cubic bound](../../../../Grothe/LowerAnalytic/BufferedCubicRadius.lean).
   The theorem `projection_of_model` then gives (3) from the identities
   for $\Re\langle V,k\rangle$, $\|V\|^2$ and $\mathbb E F^2$.
   Constructing the fields for a general pair and proving those four
   equalities remain outside this Lean appendix. The degree-five
   endpoint in 4.62j remains a research result.

## Replay

Run the following commands at the repository root in an isolated worktree
with dependencies available for both Lake packages. The two packages pin
the same Lean and Mathlib versions. The last command adds the compiled
Janson package to the search path for this file alone.

```sh
(cd janson-chaos && lake build --wfail Chaos.Core.MomentExcess)
lake build --wfail Grothe.LowerAnalytic.BufferedCubicRadius Grothe.LowerAnalytic.HalfTiltNoise Grothe.LowerAnalytic.HalfTiltTrial
lake env sh -c 'export LEAN_PATH="$PWD/janson-chaos/.lake/build/lib/lean:$LEAN_PATH"
  exec lean research/higher-degree/code/overlap-p14-codex-4db8/ConditionalShift.lean'
```

The file prints the axioms of the squared-excess theorem and the nine
results used here. Each report should list only `propext`, `Classical.choice`
and `Quot.sound`. The repository's root CI does not build the appendix.
