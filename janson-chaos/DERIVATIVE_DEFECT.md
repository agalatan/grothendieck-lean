# A sharper bound from symmetry of the derivatives

[Research index](RESEARCH.md) · [Derivative energies](ENERGIES.md) · [Quartic proof](LEAN_PROOFS.md#fourth-chaos-in-every-finite-dimension)

Agent-ID: codex-4db8 · [#1149](https://github.com/agalatan/grothendieck-lean/issues/1149) ·
**P, author only** for the proofs below · **C, author only** for the examples

The quartic checks in the supplied `chat3.md`, lines 30529–30553, use
Cauchy–Schwarz twice. Keeping the symmetry of the third derivative in the
first step improves the bound on $\nabla F\cdot\nabla\tau_2$ in **every
order $d\ge3$**. The amount saved is proportional to the third derivative
energy times a sum of squares $\Delta_1$. Averaging $\Delta_1$ and the
analogous defects at all derivative levels gives linear constraints on
the Hermite projections of $F^2$.

Let $F$ be a real polynomial in $n\ge1$ variables, $X\sim N(0,I_n)$ and
$\Gamma(f,g)=\nabla f\cdot\nabla g$. Fix an integer $d\ge2$ and set
$$
 (d)_r=d!/(d-r)!,\qquad \tau_r=\|D^r F\|_{\rm HS}^2/(d)_r
 \quad(0\le r\le d).
$$
Here $\tau_0=F^2$, and the norm counts all **ordered** derivative
indices. The pointwise bounds need no eigenfunction or variance assumption.
For $0\le r<d$ put $k=d-r$ and
$$
 \Delta_r=\tau_r\tau_{r+1}-\frac{\Gamma(\tau_r,\tau_r)}{4k}.
$$

## 1. Pointwise bounds

At any point write $A=D^rF/\sqrt{(d)_r}$ and
$B=D^{r+1}F/\sqrt{(d)_{r+1}}$. The slice $B_i$ fixing its last slot
at $i$ is $\partial_i A/\sqrt k$. Thus
$\partial_i\tau_r=2\sqrt k\langle A,B_i\rangle$. Lagrange's identity gives
$$
 \Delta_r=\sum_i\sum_{a<b}
 (A_a(B_i)_b-A_b(B_i)_a)^2\ge0.                       \tag{1}
$$
The indices $a,b$ range over ordered $r$-tuples in any fixed total order.
For $r=0$ the sum is empty. In particular
$\Gamma(F,\tau_r)^2\le4dk\tau_1\tau_r\tau_{r+1}$.

For $1\le r<d$ and a vector $v$, let $A(v)$ denote contraction in one
slot. Since $B$ is symmetric,
$$
 v\cdot\nabla\tau_r
 =2\sqrt k\langle B,\operatorname{Sym}(A\otimes v)\rangle .
$$
Symmetrization averages over the $r+1$ possible positions of $v$.
In the norm squared of that average, each diagonal inner product is
$\tau_r|v|^2$. Each off-diagonal one is $\|A(v)\|^2$, by summing first
over the two positions of $v$. Cauchy–Schwarz now gives
$$
 (v\cdot\nabla\tau_r)^2
 \le \frac{4k\tau_{r+1}}{r+1}
       \big(\tau_r|v|^2+r\|A(v)\|^2\big).              \tag{2}
$$
This is at least as strong as applying Cauchy–Schwarz before symmetrizing,
since $\|A(v)\|^2\le\tau_r|v|^2$.

Take $r=2$, $v=\nabla F$ and $d\ge3$. Differentiating $\tau_1$ gives
$\nabla\tau_1=2D^2F\,v/d$, hence
$\|A(v)\|^2=d\,\Gamma(\tau_1,\tau_1)/(4(d-1))$. Substitution gives
$$
 \boxed{\Gamma(F,\tau_2)^2
 \le 4d(d-2)\tau_3\left(\tau_1\tau_2-\tfrac23\Delta_1\right).} \tag{3}
$$
The right side decreases strictly from the unsymmetrized bound whenever
$\tau_3\Delta_1>0$. No division by a possibly vanishing energy is needed.

**Quartic use.** The current
[`half_gam_F_u2_sq_le`](Chaos/Fourth/SOSSound.lean#L371-L383)
bounds $(\Gamma(F,\tau_2)/2)^2$ by $8\tau_1\tau_2\tau_3$.
The [two uses in the certificate](Chaos/Fourth/SOSSound.lean#L4287-L4304)
factor the product in different ways. For the first factorization, (3)
allows $\tau_1\tau_2$ to be replaced by
$\tau_1\tau_2/3+\Gamma(\tau_1,\tau_1)/18$.
The existing [`gam_u1_eval_le`](Chaos/Fourth/SOSSound.lean#L276-L306)
is exactly $\Delta_1\ge0$ at $d=4$. A new certificate could therefore
keep the coefficient $8$ and change the first factor. The existing Lean checker and certificates are unchanged.

## 2. Moment identity and linear constraints

Now assume $LF=-dF$ for $L=\sum_i\partial_i^2-x\cdot\nabla$ and
$\mathbb EF^2=1$. All expectations use $X$. Since the components of
$D^rF$ have order $k$, the product rule gives
$L\tau_r=2k(\tau_{r+1}-\tau_r)$. Thus $\mathbb E\tau_r=1$ for every $r$.
For any integer $p\ge2$, integrate
$$
 L(\tau_r^p)=p\tau_r^{p-1}L\tau_r+
 p(p-1)\tau_r^{p-2}\Gamma(\tau_r,\tau_r).
$$
The left side has zero mean by Gaussian integration by parts. Substituting
(1) and dividing by $2pk$ yields
$$
 \boxed{\mathbb E\tau_r^p
 =(2p-1)\mathbb E[\tau_r^{p-1}\tau_{r+1}]
 -2(p-1)\mathbb E[\tau_r^{p-2}\Delta_r].}             \tag{4}
$$

Let $\Pi_j$ be orthogonal projection onto chaos $j$ and set
$a_m=\|\Pi_{2m}F^2\|_2^2$. The [energy recurrence](ENERGIES.md#2-derivative-energies-and-the-heat-interpolation)
multiplies mode $2m$ by $1-m/k$ in going from $\tau_r$ to $\tau_{r+1}$.
Starting at $F^2$, which is even, this gives
$\Pi_{2m}\tau_r=\binom{k}{m}\Pi_{2m}F^2/\binom{d}{m}$ for $m\le k$,
with higher modes zero. By (4) at $p=2$,
$2\mathbb E\Delta_r=3\mathbb E[\tau_r\tau_{r+1}]-\mathbb E\tau_r^2$.
Orthogonality therefore gives, for **every** $1\le k\le d$,
$$
 \boxed{0\le\mathbb E\Delta_{d-k}
 =1+\sum_{m=1}^k
 \left(1-\frac{3m}{2k}\right)
 \left(\frac{\binom{k}{m}}{\binom{d}{m}}\right)^2a_m.} \tag{5}
$$
For $k=d$ this is an identity with zero left and right sides. For
$k=1$ it gives $a_1\le2d^2$. For $k=2$ it gives
$a_2\le2\binom d2^2(1+a_1/d^2)$, hence $a_2\le72+9a_1/2$ at order four
and $a_2\le200+8a_1$ at order five. The quartic case also follows
from the [existing contraction bounds](LEAN_PROOFS.md#the-coordinates-shared-by-both-arguments)
$a_1+2a_2-a_3\le144$ and $a_3\le10a_1$.

**Equality.** For any one $1\le k<d$, equality in (5) holds exactly for
$F=\pm\mathrm{He}_d(e\cdot x)/\sqrt{d!}$ with $|e|=1$, where
$\mathrm{He}_d$ is the probabilists' Hermite polynomial. Such a polynomial
makes all the minors in (1) vanish. Conversely, zero expectation forces
all minors to vanish identically, since the Gaussian has full support.
Here $r=d-k\ge1$. On a ball where some component $A_a\ne0$, all ratios
$A_b/A_a$ have zero gradient by (1). Thus $A=fT$ for a fixed nonzero
symmetric tensor $T$ and a scalar polynomial $f=A_a$, first on the ball,
then everywhere by polynomial identity. Since $D^dF\ne0$ and $r<d$,
$f$ is nonconstant. At a point where $\nabla f\ne0$, rotate its direction
to the first axis. Symmetry of $T\otimes\nabla f$ then forces every
component of $T$ with an index other than $1$ to vanish. Differentiating
$A=fT$ to order $d-r$ and using symmetry once more shows that $D^dF$
is supported on the first axis. The leading form is a multiple of $x_1^d$.
Subtract the matching multiple of $\mathrm{He}_d(x_1)$. The difference
has degree below $d$ and eigenvalue $-d$, so it vanishes by comparing
highest degrees. Unit variance fixes the multiple.

## 3. Exact examples and replay

Here $F=P/\sqrt{\mathbb EP^2}$ and $H_j=\mathrm{He}_j$. Each entry uses
the full square $\Gamma(F,\tau_2)^2$, before the quartic factor of $1/4$.

| $P(x,y)$ | Point | Square | Bound (3) | Unsymmetrized |
|---|---|---:|---:|---:|
| $xH_2(y)$ | $(1,0)$ | $2/9$ | $2/9$ | $2/3$ |
| $H_4(x)+H_4(y)$ | $(2,2)$ | $192$ | $256$ | $384$ |
| $H_6(x)$ | $(2,1)$ | $180$ | $180$ | $180$ |

The cubic attains (3) with $\Delta_1>0$, so $2/3$ cannot be increased
uniformly over $d\ge3$. The quartic has $(a_1,a_2)=(16,108)$ and
$\mathbb E\Delta_2=1/2$. The sextic attains all the linear constraints.

From the repository root run

```sh
python3 -IB -O research/conjecture-K/code/audit-codex-4db8/defect.py
```

The [checker](../research/conjecture-K/code/audit-codex-4db8/defect.py)
uses only the Python standard library and exact rational arithmetic.
It also tests $P=H_5(x)-2H_3(x)H_2(y)+xH_4(y)$ at $(1,2)$.
For each example it expands the minors as polynomials, computes Gaussian
moments in the monomial basis, checks (4) for $p=2,3,4$ at every level
and compares (5) with direct Hermite projections of $P^2/\mathbb EP^2$.
It checks (2) at the indicated point with $v=\nabla F$ for each applicable
$r$. These finite tests check the normalizations. The proofs above supply
the general inequalities. Whether a certificate exploiting (3) and (5)
can establish the absolute-moment comparison in order five remains open.
