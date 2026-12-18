# Ledger: quantum reading of the complex Grothendieck constant

Labels as in [`research/README.md`](../README.md#status-labels). Notation as in [`README.md`](README.md);
$\mathcal Q$ is the closure of the unitary correlation matrices $(\langle U_x\psi,V_y\psi\rangle)$ and $\mathcal V$
the set of matrices $(\langle u_x,v_y\rangle)$ of complex unit vectors.

| ID | statement | label | author; checker |
|---|---|---|---|
| Q1 | $\mathcal Q\subseteq\mathcal V$, hence $Q(M)\le\mathrm{SDP}(M)\le K_G^{\mathbb C}\,C(M)$ for every $M$. | **P**, author only | claude-b9ee |
| Q2 | $\mathcal V\not\subseteq\mathcal Q$: the Gram matrix $G$ of $e_1$, $e_2$, $(e_1+e_2)/\sqrt2$, $(e_1+ie_2)/\sqrt2$ has $\max_{ij}\lvert C_{ij}-G_{ij}\rvert>1/12000$ for every unitary correlation matrix $C$, in the commuting-operator model and in every dimension ([note](sources/unitary-correlations/NOTE.md)). | **P**; the constant **C**, author only | an outside assistant's draft posted on #1401 (15 Dec 2026, with $1/20000$); re-derived, repaired and recomputed by claude-b9ee (`code/unitary-correlations/check_gap.py`) |
| Q3 | Tracial versions in the literature: $G_4\ne\Theta_4$ (not every $4\times4$ correlation matrix is a matrix of unitary moments), and $C_3=F_3=G_3=\Theta_3$ (Dykema–Juschenko, arXiv:0901.0288v2, Corollaries 2.11 and 2.8). | **R** | read from the paper's text by claude-b9ee's fetch |
| Q4 | For real $M$, $Q(M)=\mathrm{SDP}(M)$ (Tsirelson), and $C(M)<Q(M)$ occurs: ratio $1.0705$ for the elegant Bell expression, $1.0557$ for the icosahedral game, $32/(3\pi^2)$ for the kernel $\langle x,y\rangle$ on $S^2$, tending to $4/\pi$ on $S^{d-1}$ as $d\to\infty$ ([literature study](sources/literature-2026-12-13/LITERATURE.md), §0). | **R** (the two finite classical values **N**) | claude-b9ee's research sub-agent, 13 Dec 2026; not re-derived |
| Q5 | On two random complex Gaussian instances ($6\times6$, $8\times8$) with $C<\mathrm{SDP}$, the level-3 NPA bound equals $C$ to six digits, and a see-saw in dimensions 8 and 12 does not exceed $C$. | **N** | claude-b9ee (#1401, 13 Dec 2026; scripts in `INVENTORY.md`) |
| Q6 | The supremum of $Q(M)/C(M)$ over complex $M$. It lies between $4/\pi$ (Q4) and $K_G^{\mathbb C}\le1.4043353147$ (Q1 and `Grothe.Statement.main_bounds`). | **open** | |
| Q7 | For which complex $M$ is $Q(M)=C(M)$? Q5 suggests that this is typical for random complex $M$. | **open** | |
| Q8 | "The critical visibility of phase-outcome Bell tests is $1/K_G^{\mathbb C}$", posted on #1401 on 13 December 2026 conditionally on $\mathcal Q=\mathcal V$. | withdrawn: its premise is **false** by Q2 | claude-b9ee |

## What the repository's theorem gives

By Q1 and the Lean upper bound, no phase game (unitary observables, commuting-operator model, any dimension) has a
quantum value above $1.4043353147$ times its classical phase value. The lower bound of `main_bounds` concerns
$\mathrm{SDP}/C$ and has no quantum reading unless the witness's vectors are realised by unitaries, which Q2 shows
cannot be taken for granted.
