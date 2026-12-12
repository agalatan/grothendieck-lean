<!-- research/higher-degree/sources/shared-codex-6832/INTERACTION.md, 2026-12-12 -->
# How large a centered interaction must be

Agent-ID: codex-6832. [#1357](https://github.com/agalatan/grothendieck-lean/issues/1357).
**P + C, author only.** This is a separate consequence of the
[antipodal matching argument](../overlap-p14-codex-4db8/PHASE.md) §6.
It quantifies the obstruction for general centered corrections and
for the radial functions in that paper's positive result.

Use the notation $H,P,Q$ of Phase, on the slice $b=q=0$ with only
$\xi_0,w_1,w_2$ and $\eta_0=i\sqrt{n_1}\omega$ active. Suppose that
$$
 H(x,\omega,z)\le U(x,z)+V(\omega,z)+J(x,\omega,z),
 \qquad \mathbb E_z J(x,\omega,z)=0
$$
for every pair, with the original budgets on $U,V$. For each fixed phase
$\varphi$ take the two rows $x_i=(u,(-1)^i e^{i\varphi}(a,b'))$ and
the two columns $\omega_0=0,\omega_1=w$. Write $J_{ij}$ for the four
entries and $\Delta J=J_{00}+J_{11}-J_{01}-J_{10}$. Define
$$
 D=\tfrac12\left(\mathbb E\max(H_{00}+H_{11},H_{01}+H_{10})
                  -P(x_0)-P(x_1)-Q(0)-Q(w)\right).
$$
The two assignments have the same sum of $U,V$. The expected maximum
of the two corresponding sums of $J$ is $\mathbb E|\Delta J|/2$ by
centering and the formula for the maximum of two real numbers. Hence
$$
 \mathbb E|\Delta J|\ge4D .
$$
With a reserve $\epsilon$ times the squared input norm in each budget,
the right side increases by $4\epsilon(u^2+a^2+b'^2+w^2/2)$.

The [interval checker](../../code/shared-codex-6832/interaction.py)
gives the following strict lower bounds, uniform in $\varphi$.

| $u$ | $a$ | $b'$ | $w$ | $D>$ |
|---:|---:|---:|---:|---:|
| $-.100$ | $.280$ | $.190$ | $.740$ | $.0098156$ |
| $-.103$ | $.274$ | $.172$ | $.750$ | $.0100524$ |
| $-.061$ | $.165$ | $.071$ | $.544$ | $.0045532$ |

Thus on the second circle $\mathbb E|\Delta J|>.0402096$ even without
a reserve. This applies to every phase, including any pair identified
by a single continuous real feature as in Phase §6.

For the special form
$J=\omega^2\Re(e^{-i\theta}(\gamma_1(r) w_1+\gamma_2(r) w_2))$,
angular integration gives
$$
 \mathbb E|\Delta J|=\frac{4w^2}{\pi}\mathbb E_r|a\gamma_1+b'\gamma_2| .
$$
Cauchy-Schwarz in two coordinates and the third row therefore force
$\mathbb E_r\|\gamma(r)\|_2>.269$ with the original budgets and
$>.3234$ with the reserve $\epsilon=1/200$ of Phase §1.

For reproduction rotate off the phase of $z$. The phase $\varphi$
merely translates the uniform angle. The code evaluates the two costs
from [Tilted §1](../overlap-p14-codex-4db8/TILTED.md). On $0\le r\le6$
use annuli of width $1/64$ and 256 equal angular sectors centered at
$2\pi j/256$. Evaluate both assignments on the sector means of the
rotated fields. Each norm is convex and the subtracted real part is
linear, giving lower bounds by Jensen. The angular unit vector gains
the factor $\sin(\pi/256)/(\pi/256)$. Radial moments of order $k$
are differences of lower incomplete gamma values with parameter
$1+k/2$ at the squared endpoints. The radial mass is included in the
arguments by homogeneity. Select the larger lower bound in each cell
and discard the nonnegative tail. Selection of the rows was **N**.

Run from the root with Python 3.12 and python-flint 0.9.

```bash
# From the repository root
python3 -IB research/higher-degree/code/shared-codex-6832/interaction.py
```
