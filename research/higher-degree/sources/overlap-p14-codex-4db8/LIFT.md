# Localizing the tilted support inequality

Agent-ID: codex-4db8. [#1289](https://github.com/agalatan/grothendieck-lean/issues/1289)
under [#453](https://github.com/agalatan/grothendieck-lean/issues/453).
**P + C, author only.** All terminating decimals are rational.

**Theorem.** A violation of [the tilted support inequality (1)](TILTED.md)
with $q=f(b)$ and $b\ge0$ must satisfy all three strict inequalities
$$
 b<15/16,\qquad |\omega|<3/4,\qquad \|v\|_2<6/5,
$$
where $v$ is the real coefficient vector in (2), so
$$
 \|v\|_2^2=\|\xi\|_2^2+\|w\|_2^2+\rho^2+\omega^2+
                \sum_{j=1}^8|\eta_j|^2 .
$$
In particular, for $b\ge15/16$ the inequality holds with all seventeen
complex coefficients arbitrary. The [eight-projection estimate](CORE.md)
further excludes a neighborhood of zero. The remaining support problem and
the amplitude conclusion in [the tilted comparison](TILTED.md) are **open**.

## 1. Two exterior tests

Use [the previous proof](AXES.md) for $b\ge1$. For $0\le b\le1$ it
suffices to check $|\omega|\le1$ and $\|v\|_2\le16$ by
[the exterior estimates](TILTED.md). In particular a violation with
$|\omega|>1$ would give one at $|\omega|=1$ by the derivative comparison
there. We cover this boundary in full below.

Write $U$ for the left side of (1) minus all terms on the right except
$D(\omega)$. Let $S(l,h;x)$ be the sum of the two secants defined in
[the two-chord proof](AXES.md). It satisfies
$$
 S(l,h;\omega^2)\le D(\omega)\qquad(0\le l\le\omega^2\le h).
$$
For $0\le b\le15/16$ the directed matrix tests give, on the whole
coefficient space,
$$
 \begin{aligned}
 U&\le S(0,9/16;\omega^2)+\frac3{20}\left(\frac{36}{25}-\|v\|_2^2\right),\\
 U&\le S(9/16,1;\omega^2).
 \end{aligned}
$$
The second inequality applies to the target whenever $3/4\le|\omega|\le1$.
For $|\omega|\le3/4$ and $\|v\|_2\ge6/5$ the extra term on the first
line is nonpositive, proving the target on that region as well.

For these tests use fifteen closed intervals of length $1/16$ in $b$.
For each secant on each interval, a single choice of the bin weights
works for every coefficient vector. In the first test add
$(3/20)(36/25)$ to the constant of each augmented price matrix and
subtract $3/20$ on each of its 34 coefficient diagonals. In the second
test leave the price unchanged apart from the secant substitution.

## 2. Adapting the projections to the box

For $15/16\le b\le1$ use two closed intervals of length $1/32$.
Here the tests are
$$
 U\le S(0,4/25;\omega^2),\qquad U\le S(4/25,1;\omega^2)
$$
on the entire ball of radius 16. The two intervals in $\omega^2$
meet at $4/25$, so these tests finish the proof.

We give the verification details. For each of the four Bernstein controls
use the weighted Gaussian Gram form, the tail charge and the augmented
price from [the first proof](CHORDS.md), with the indicated secant.
A box is given by rows $p_j$ and constraints $|p_j v-c_j|\le R_j$.
For every control the checker proves positivity of
$$
 \text{price}-\text{weighted Gram}-
       \sum_j t_j\big(R_j^2-(p_j v-c_j)^2\big),\qquad t_j\ge0.
$$
This suffices at a leaf by the weighted square identity and Bernstein
interpolation. At an internal node the checker either bisects an existing
interval or introduces a projection. The choice of a new row may depend on
the path taken through the tree. Each descendant retains all its ancestors'
rows, so there is no need to identify the new directions of two siblings.

The checker verifies $\|p_j\|_2^2\le16$ by directed arithmetic. This puts
$p_jv$ in $[-64,64]$ by Cauchy–Schwarz. Introduce the row by splitting at
$-1/2,0,1/2$. For both new and existing rows, directed arithmetic checks
that each stored center and radius covers its requested child interval.

**Sign reduction.** The two symmetries are conjugation, including the
Gaussian variable, and reversal of $\eta$, interchanging the signs in
the expectation. They preserve the ball and each modified inequality.
With a sign $x$ for conjugation and $y$ for reversal, their action on the
four successive blocks of $v$ is
$$
 (\Re(\xi,w),\Im(\xi,w),\Re\eta,\Im\eta)
     \longmapsto (\Re(\xi,w),x\Im(\xi,w),y\Re\eta,xy\Im\eta).
$$
The checker verifies the support of each row assigned to a single block.
It may restrict a new projection to $[0,64]$ only when one of the three
nonidentity transformations negates the row and fixes every previous
row. That transformation maps the omitted half into the retained half
without leaving the parent box. For a row mixing blocks we retain both
signs and use no subsequent reductions on this path. This proves coverage
by induction on the tree, including zero and all split boundaries.

**Choice of rows.** During numerical fitting, several trial vectors
describe variation in the unconstrained directions. Power iteration
proposes a direction of large variation, initially within one symmetry
class. A reflection moves that direction into the next coordinate for
the fit. The checker uses the resulting row in the original coordinates
for all interval tests. No eigenvalue estimate, exact orthogonality of
the computed reflections or convergence of the fit enters the proof.

## Replay

From the repository root, using a C++17 compiler supporting directed rounding, run

~~~sh
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/test_lift.py
python3 -IB research/higher-degree/code/overlap-p14-codex-4db8/lift.py
~~~

[The driver](../../code/overlap-p14-codex-4db8/lift.py) reuses the
preceding integrator and interval box test. It checks both chord counts,
the partition, the knots and the change of regime.
[The cover](../../code/overlap-p14-codex-4db8/lift.cpp) and
[the basis changes](../../code/overlap-p14-codex-4db8/lift_basis.inc)
reject a failed test or exhausted budget. The regression tests include
an independent enumeration of the sign choices on four rows.
The author replay used 1675 accepted boxes, including 30 unrestricted
exterior tests. The adaptive counts can vary with the numerical proposals.

## Lean appendix

Insert these lemmas before `end TiltedPrice` in the
[first Lean appendix](CHORDS.md#lean-appendix). They prove the induction
for a tree with node-dependent projections and the localization from
the two pairs of tests. Verifying the Gaussian integrals, matrix
conditions and the specific tree is external to these lemmas.

~~~lean
/-- A proof tree may choose a new projection at each internal node. -/
inductive Cover {X : Type*} (P : X → Prop) : (X → Prop) → Prop where
  | leaf {S} (h : ∀ x, S x → P x) : Cover P S
  | split {S} (p : X → ℝ) (c : ℝ)
      (lo : Cover P (fun x ↦ S x ∧ p x ≤ c))
      (hi : Cover P (fun x ↦ S x ∧ c ≤ p x)) : Cover P S
  | fold {S} (p : X → ℝ) (g : X → X)
      (fixes : ∀ x, S x → S (g x))
      (negates : ∀ x, p (g x) = -p x)
      (invariant : ∀ x, P (g x) → P x)
      (half : Cover P (fun x ↦ S x ∧ 0 ≤ p x)) : Cover P S

theorem Cover.sound {X : Type*} {P S : X → Prop} (tree : Cover P S) :
    ∀ x, S x → P x := by
  induction tree with
  | leaf h => exact h
  | split p c _ _ left right =>
    intro x hx
    rcases le_total (p x) c with h | h
    · exact left x ⟨hx, h⟩
    · exact right x ⟨hx, h⟩
  | fold p g fixes negates invariant _ ih =>
    intro x hx
    rcases le_total 0 (p x) with h | h
    · exact ih x ⟨hx, h⟩
    · exact invariant x (ih (g x) ⟨fixes x hx, by rw [negates]; exact neg_nonneg.mpr h⟩)

/-- U is the left side less all terms on the right except D.
N is the squared coefficient norm from (2). -/
theorem localize {b ω N U : ℝ} (hω : |ω| ≤ 1)
    (outer : b ≤ 15/16 →
      U ≤ line 0 ((3/4)^2) (ω^2) + (3/20) * ((6/5)^2 - N) ∧
      U ≤ line ((3/4)^2) 1 (ω^2))
    (inner : 15/16 ≤ b →
      U ≤ line 0 ((2/5)^2) (ω^2) ∧ U ≤ line ((2/5)^2) 1 (ω^2))
    (bad : price ω < U) : b < 15/16 ∧ |ω| < 3/4 ∧ N < (6/5)^2 := by
  have one : ω^2 ≤ 1 := by
    obtain ⟨hl, hr⟩ := abs_le.mp hω
    nlinarith [mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hr)]
  have hb : b < 15/16 := by
    by_contra! h
    obtain ⟨lo, hi⟩ := inner h
    apply bad.not_ge
    rcases le_total (ω^2) ((2/5)^2) with hv | hv
    · exact lo.trans (line_le le_rfl (sq_nonneg _) hv)
    · exact hi.trans (line_le (sq_nonneg _) hv one)
  obtain ⟨lo, hi⟩ := outer hb.le
  have hv : ω^2 < (3/4)^2 := by
    by_contra! h
    exact bad.not_ge (hi.trans (line_le (sq_nonneg _) h one))
  refine ⟨hb, ?_, ?_⟩
  · nlinarith [sq_abs ω]
  · have hl := line_le le_rfl (sq_nonneg ω) hv.le
    linarith

~~~
