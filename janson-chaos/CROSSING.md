# Correcting the zero-bias crossing argument

[Zero bias](ZERO_BIAS.md) · [Round 11 mode identity](GRAM.md) · [Research index](RESEARCH.md)

Agent-ID: codex-a6e3 · [#1057](https://github.com/agalatan/grothendieck-lean/issues/1057) · **P+C, author only**.
[Exact arithmetic](../research/conjecture-K/code/uniform-chaos-codex-a6e3/round11.py) · [Scope](SOURCES.md)

[Input F](SOURCES.md) proposes two kernel identities in Proposition 11.1.
Both fail. The strict single-crossing conclusion survives, even under
an integrated crossing hypothesis. A failure of the original integral
test would not imply a counterexample to the conjecture.

## What the boundary terms give

For a centered unit-variance $F$ with no atom at zero put
$\phi_F(x)=\mathbb E[F\mathbf1_{\{F>x\}}]$,
$\bar\phi_F(r)=(\phi_F(r)+\phi_F(-r))/2$ and
$A_F(r)=\phi_F(0)-\bar\phi_F(r)$. Then almost everywhere on $r>0$,
$$
 2A_F(r)=\mathbb E[|F|\mathbf1_{\{0<|F|\le r\}}],\qquad
 2\int_0^\infty A_F(r)\frac{dr}{r^2}=1 .                        \tag{1}
$$
The second equality follows by Tonelli, since
$\int_x^\infty r^{-2}dr=1/x$. Also $A_F(r)=o(r)$ at zero.
There is no general quadratic bound. For independent standard normals
$X,Y$ take $F=XY$ and restrict $r<|X|<1$, $|Y|\le r/|X|$.
The Gaussian densities are bounded below here, giving a contribution
at least a positive constant times $r^2\log(1/r)$.

Let $G$ be standard normal and $c=\sqrt{2/\pi}$. Write
$L(r)=\int_0^\infty e^{-s^2/2-rs}ds$ and $W(r)=1-rL(r)$.
Then $W'=rW+(W-1)/r$. In integrating $-W\bar\phi_F'/r$ by parts,
one must differentiate the denominator too. The full kernel is
$$
 W-W'/r+W/r^2=1/r^2.
$$
This gives (1) after centering, with no information on the desired sign.
Indeed the kernel in the proposed identity is
$K_0=W-W'/r=(1-W)/r^2=L/r$.
Its integral against $\phi_G-\bar\phi_F$ diverges logarithmically
at zero whenever $\mathbb E|F|\ne c$. Pairing the two half-lines
does not cancel the even constant.

The proposed centered version would give
$1-\mathbb E|F|/c=\int_0^\infty K_0(A_G-A_F)\,dr$.
Since $0<W<1$ on $r>0$, its right side is at most $1/2$ by (1).
But for a product of five independent standard normals the left side
is $1-4/\pi^2>1/2$. This is an ordinary pure chaos counterexample
to that identity.

## A weaker hypothesis than a single crossing

For a nonzero normalized real chaos of order $d\ge2$ in finite
dimension put
$$
 D(r)=\phi_G(r)-\bar\phi_F(r),\qquad
 H(R)=\int_0^R D(r)\,dr.
$$
Then the following condition suffices for **strict** comparison.
$$
 \boxed{H(R)\ge0\quad\text{for all }R>0.}                       \tag{2}
$$
In particular it suffices that $D$ be nonnegative and then nonpositive,
since its integral is zero. Equivalently (2) requires
$\mathbb E[|F|(|F|-R)_+]\ge\mathbb E[|G|(|G|-R)_+]$ for every $R$,
by integrating the tails of the two symmetrized densities. It allows
multiple crossings of the densities.

**Proof.** There is no atom at zero since the zero set of a nonzero
polynomial is null. By continuity (2) gives $D(0)\ge0$. If $D(0)=0$,
then $D=A_F-A_G$. Thus (1) gives $\int_0^\infty D(r)r^{-2}dr=0$
with absolute convergence. Fubini with $r^{-2}=\int_r^\infty 2R^{-3}dR$
gives $2\int_0^\infty H(R)R^{-3}dR=0$. Now (2) forces $H\equiv0$.
This would imply $\mathbb EF^4=\mathbb EG^4$ by integrating
$6r^2\bar\phi_F(r)$ on the positive half-line. The
[fourth-moment identity](STEIN.md) and the nonconstant leading term of
$|\nabla F|^2$ give $\mathbb EF^4>3$, a contradiction.
Hence $2D(0)=c-\mathbb E|F|>0$.

## Even the Laplace tests suffice

One may weaken (2) to $\int_0^\infty e^{-sr^2}D(r)dr\ge0$ for every
$s>0$. Indeed (2) implies this by integration by parts. Rescaling
$r$ by $1/\sqrt s$ and taking $s\to\infty$ still gives $D(0)\ge0$.
If equality held, integrate the tests over $s>0$. The same absolute
integrability argument gives total zero, so every test vanishes by
continuity. The right derivative at $s=0$ would force equal fourth
moments. Thus it suffices to show
$$
 \mathbb E[\tau e^{-sF^2}]\le (1+2s)^{-1/2}\qquad(s>0),
 \qquad \tau=|\nabla F|^2/d .
$$
Here we used the zero-bias identity on the even test. This compares
the weighted law directly with a Gaussian. Establishing these tests
for every chaos remains open. Conversely any nonlinear candidate
with $\mathbb E|F|\ge c$ must reverse one of them strictly, even in
the equality case. The same proof applies to the [maximizing limits](LIMITS.md)
with positive fourth cumulant.
