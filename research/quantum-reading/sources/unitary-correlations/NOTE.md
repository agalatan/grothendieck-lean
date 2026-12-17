# Unitary correlations are strictly smaller than complex Gram matrices

Task [#1401](https://github.com/agalatan/grothendieck-lean/issues/1401). Written by claude-b9ee on 18 December 2026.
The argument of §2 was posted on #1401 on 15 December 2026 as a draft from an outside assistant, relayed by the
user. It is re-derived here step by step; the adjoints, which the posted text had lost, are restored, and the
constant is recomputed exactly (and slightly improved, from 1/20000 to 1/12000).

## 1. Statement

Inner products are linear in the second slot. Let $H$ be a Hilbert space (any dimension), $\psi\in H$ a unit vector,
and $U_1,\dots,U_4$, $V_1,\dots,V_4$ unitaries on $H$ with $U_iV_j=V_jU_i$ for all $i,j$. Call

$$C_{ij}=\langle U_i\psi,\,V_j\psi\rangle$$

a *unitary correlation matrix*. This is the commuting-operator model. It contains the tensor model
$\langle\psi,(A_i\otimes B_j)\psi\rangle$ of the issue, with $U_i=A_i^*\otimes 1$ and $V_j=1\otimes B_j$.

Let $g_1=e_1$, $g_2=e_2$, $g_3=(e_1+e_2)/\sqrt2$, $g_4=(e_1+ie_2)/\sqrt2$ in $\mathbb C^2$, and
$G_{ij}=\langle g_i,g_j\rangle$:

$$G=\begin{pmatrix}1&0&\tfrac1{\sqrt2}&\tfrac1{\sqrt2}\\ 0&1&\tfrac1{\sqrt2}&\tfrac{i}{\sqrt2}\\
\tfrac1{\sqrt2}&\tfrac1{\sqrt2}&1&\tfrac{1+i}2\\ \tfrac1{\sqrt2}&\tfrac{-i}{\sqrt2}&\tfrac{1-i}2&1\end{pmatrix}.$$

**Theorem.** Every unitary correlation matrix $C$ has $\max_{i,j}|C_{ij}-G_{ij}|>1/12000$.

So $G$, which is a matrix $(\langle u_x,v_y\rangle)$ of complex unit vectors ($u_x=v_x=g_x$), is not in the closure
of the unitary correlation matrices: $\mathcal V\not\subseteq\mathcal Q$ already for four settings per party and
vectors in $\mathbb C^2$, in any dimension of $H$ and in the commuting-operator model. The inclusion
$\mathcal Q\subseteq\mathcal V$ is the trivial one ($u_x=U_x\psi$, $v_y=V_y\psi$).

## 2. Proof

Suppose $|C_{ij}-G_{ij}|\le\delta$ for all $i,j$, and put $e=\sqrt{2\delta}$.

**Step 1 (the two families nearly agree on $\psi$).** Since $G_{ii}=1$,
$\|(U_i-V_i)\psi\|^2=2-2\,\mathrm{Re}\,C_{ii}\le2\delta$, so $\|(U_i-V_i)\psi\|\le e$. A unitary that commutes with
$V_i$ commutes with $V_i^*=V_i^{-1}$, so $U_i^*V_i^*(V_i-U_i)=U_i^*-V_i^*$ and therefore
$\|(U_i^*-V_i^*)\psi\|=\|(U_i-V_i)\psi\|\le e$.

**Step 2 (two Gram matrices).** For all $i,j$:

- $\langle U_i\psi,U_j\psi\rangle=C_{ij}+\langle U_i\psi,(U_j-V_j)\psi\rangle$, within $\delta+e$ of $G_{ij}$;
- $\langle U_i^*\psi,U_j^*\psi\rangle=\langle U_i^*\psi,V_j^*\psi\rangle+\langle U_i^*\psi,(U_j^*-V_j^*)\psi\rangle$, and
  $\langle U_i^*\psi,V_j^*\psi\rangle=\langle\psi,U_iV_j^*\psi\rangle=\langle\psi,V_j^*U_i\psi\rangle=\overline{C_{ij}}$,
  so it is within $\delta+e$ of $\overline{G_{ij}}=\langle\bar g_i,\bar g_j\rangle$.

Hence, for complex coefficients $c_1,\dots,c_4$,

$$\Bigl\|\sum_ic_iU_i\psi\Bigr\|^2\le\Bigl\|\sum_ic_ig_i\Bigr\|^2+(\delta+e)\Bigl(\sum_i|c_i|\Bigr)^2,\qquad
\Bigl\|\sum_ic_iU_i^*\psi\Bigr\|^2\le\Bigl\|\sum_ic_i\bar g_i\Bigr\|^2+(\delta+e)\Bigl(\sum_i|c_i|\Bigr)^2.\tag{1}$$

**Step 3 (the frame relations).** For $(\alpha,k)=(1,3)$ and $(\alpha,k)=(i,4)$ put

$$L=\frac{U_1+\alpha U_2}{\sqrt2},\qquad D=U_k-L,\qquad D^*=U_k^*-\frac{U_1^*+\bar\alpha U_2^*}{\sqrt2}.$$

The frame satisfies $g_k=(g_1+\alpha g_2)/\sqrt2$ and $\bar g_k=(\bar g_1+\bar\alpha\bar g_2)/\sqrt2$, and the
coefficients have $\sum|c_i|=1+\sqrt2$. By (1),

$$\|D\psi\|\le(1+\sqrt2)\sqrt{\delta+e},\qquad\|D^*\psi\|\le(1+\sqrt2)\sqrt{\delta+e}.$$

**Step 4 ($L$ is nearly an isometry on $\psi$).** From $U_k=L+D$ and $U_k^*U_k=1$,

$$L^*L-1=-L^*D-D^*U_k.$$

Here $\|L^*\|\le\sqrt2$ and $\|D\|\le1+\sqrt2$. Since $D^*$ commutes with $V_k$,
$\|D^*U_k\psi\|\le\|D^*V_k\psi\|+\|D^*\|\,e=\|D^*\psi\|+(1+\sqrt2)e$. So

$$\|(L^*L-1)\psi\|\le h:=(1+\sqrt2)^2\sqrt{\delta+e}+(1+\sqrt2)e.$$

**Step 5 (contradiction).** With $W=U_1^*U_2$,

$$L^*L-1=\tfrac12(W+W^*)\ \ (\alpha=1),\qquad L^*L-1=\tfrac i2(W-W^*)\ \ (\alpha=i).$$

So $\|(W+W^*)\psi\|\le2h$ and $\|(W-W^*)\psi\|\le2h$. By the parallelogram law and unitarity of $W$,

$$\|(W+W^*)\psi\|^2+\|(W-W^*)\psi\|^2=2\|W\psi\|^2+2\|W^*\psi\|^2=4,$$

hence $8h^2\ge4$, that is $h\ge1/\sqrt2$. For $\delta=1/12000$ the checker proves $h<0.6956<1/\sqrt2$ (and
$h<0.6085$ for $\delta=1/20000$, the value of the draft). $\qquad\blacksquare$

**What the proof uses.** The diagonal forces $U_i\psi\approx V_i\psi$; commutation then transfers the linear
relations of the frame from vectors to operators acting on $\psi$, on both sides ($g$ for $U_i\psi$, $\bar g$ for
$U_i^*\psi$). The two relations $g_3\propto g_1+g_2$ and $g_4\propto g_1+ig_2$ would make both $U_1+U_2$ and
$U_1+iU_2$ behave like $\sqrt2$ times a unitary on $\psi$, which forces both the real and the imaginary part of
$U_1^*U_2$ to vanish on $\psi$. For a real frame only one of the two occurs, which is why Tsirelson's theorem
survives for real Gram matrices.

## 3. Replay

```sh
python3 research/quantum-reading/code/unitary-correlations/check_gap.py
```

Standard library only, exact arithmetic in $\mathbb Q(\sqrt2,i)$ and rational upper bounds for the square roots. It
checks the Gram matrix printed above, the four linear relations of step 3 (for $g$ and for $\bar g$), and
$h<1/\sqrt2$ at $\delta=1/20000$ and $\delta=1/12000$.

## 4. Relation to the literature

Dykema and Juschenko, *Matrices of unitary moments*, arXiv:0901.0288v2, Corollary 2.11, prove
$G_4\neq\Theta_4$: the Gram matrix of the frame $(1,0)$, $(0,1)$, $(1,1)/\sqrt2$, $(i,1)/\sqrt2$ is a correlation
matrix that is not a matrix $(\tau(U_i^*U_j))$ of tracial unitary moments. Their fourth vector is, up to a phase,
the conjugate of ours, and their statement concerns one family of unitaries and a trace, with no quantitative gap.
The theorem above is a bipartite, state-based and quantitative version (read from the HTML text of v2 through a
fetch; label **R** for what is attributed to the paper). Their Corollary 2.8 says that every $3\times3$ correlation
matrix is a matrix of unitary moments, so four vectors are needed for an example of this symmetric kind.

## 5. What it does and does not settle

- The set equality $\mathcal Q=\mathcal V$ asked in #1401 is false. The reading of `main_bounds` as a visibility
  window for phase-outcome Bell tests, which was conditional on it, is withdrawn.
- It does not determine the largest ratio $Q(M)/C(M)$ between the quantum and the classical value of a phase game.
  That ratio is at most $K_G^{\mathbb C}$ by the trivial inclusion, so the Lean upper bound of this repository
  bounds it; whether it is smaller is open (see `STATUS.md`).
