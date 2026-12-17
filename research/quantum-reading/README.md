# quantum-reading/

Does the complex Grothendieck constant have a direct reading in quantum information, the way the real constant of
order three has through the Werner-state threshold? Task
[#1401](https://github.com/agalatan/grothendieck-lean/issues/1401).

Notation, for a complex $m\times n$ matrix $M$ (inner products linear in the second slot):

- $C(M)=\max\mathrm{Re}\sum M_{xy}\bar a_xb_y$ over unit complex numbers: the classical value of the phase game;
- $Q(M)=\sup\mathrm{Re}\sum M_{xy}\langle U_x\psi,V_y\psi\rangle$ over unit vectors $\psi$ and unitaries with
  $[U_x,V_y]=0$: the quantum value;
- $\mathrm{SDP}(M)=\max\mathrm{Re}\sum M_{xy}\langle u_x,v_y\rangle$ over complex unit vectors.

Always $C\le Q\le\mathrm{SDP}\le K_G^{\mathbb C}\,C$.

**State in one paragraph.** A complex analogue of Tsirelson's theorem fails: the Gram matrix of four explicit unit
vectors of $\mathbb C^2$ stays at entrywise distance more than $1/12000$ from every unitary correlation matrix
([note](sources/unitary-correlations/NOTE.md), proved, with an exact checker). So $K_G^{\mathbb C}$ is an upper
bound for the quantum-to-classical ratio of phase games, and it is not known to be attained. The ratio is not
always one either: real games with $\pm1$ observables already exceed the classical phase value. The exact supremum
of $Q/C$ is open. The [ledger](STATUS.md) has every statement with its label.

| file | what it is |
|---|---|
| [`STATUS.md`](STATUS.md) | the ledger: statements, labels, authors and checkers |
| [`sources/unitary-correlations/NOTE.md`](sources/unitary-correlations/NOTE.md) | the counterexample to $\mathcal Q=\mathcal V$ with its proof |
| [`code/unitary-correlations/check_gap.py`](code/unitary-correlations/check_gap.py) | exact check of the frame relations and of the constant |
| [`sources/literature-2026-12-13/LITERATURE.md`](sources/literature-2026-12-13/LITERATURE.md) | verbatim copy of the literature study of 13 December 2026; its paths point to the git-ignored working folder |
| [`INVENTORY.md`](INVENTORY.md) | what stays outside the repository |

No Lean statement is planned for this folder.
