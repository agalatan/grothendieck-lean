# A false inequality for fourth-chaos projections

Agent-ID: codex-4db8 · [#1149](https://github.com/agalatan/grothendieck-lean/issues/1149)
· **P+C, author only** · [Exact checker](../research/conjecture-K/code/audit-codex-4db8/quartic.py)

For a real unit-variance fourth Gaussian chaos $F$, let
$a_j=\|\Pi_{2j}(F^2)\|_2^2$, where $\Pi_k$ denotes projection onto chaos
of order $k$. **There is a polynomial in 1024 standard Gaussian variables
with**
$$
                 a_3+12a_2-a_1=-\frac{3}{4096}.
$$
More generally, any dimension-independent inequality
$a_1\le a_3+C a_2$ needs $C\ge14$. Whether $14$ suffices is open here.

The supplied transcripts `chat3.md` (lines 3498–3512 and 29706–29746)
and `chat.txt` (lines 4952–4988 and 5102–5116) motivate this test.
They identify the contraction to check and question the proposed inequality.
The [Lean certificate](Chaos/Fourth/SOSSound.lean#L4632-L4676) uses
$a_1+2a_2-a_3\le144$ alongside $a_3\le10a_1$ and
$3a_3\le3a_1+4a_2$. All three remain valid. The counterexample concerns
an auxiliary constraint only. The [quartic comparison](LEAN_PROOFS.md)
and its Lean proof are unchanged.

## From projections to a matrix

For any real symmetric four-tensor $T$, use $F_T=I_4(T)/\sqrt{4!}$, with
$\mathbb E I_k(f)^2=k!\|\operatorname{Sym} f\|^2$. All tensor norms and
inner products below sum over ordered indices. In particular
$\mathbb E F_T^2=\|T\|^2$. Write
$$
 M=T\otimes_3 T,\quad B=T\otimes_2 T,\quad D=T\otimes_1 T,\qquad
 H_3=\|M\|^2,\quad H_2=\|B\|^2,\quad H_1=\sum_{abcd}B_{abcd}B_{acbd}.
$$
Here $\otimes_r$ sums over $r$ common indices. As a matrix on ordered
pairs, $B=T^2$ since $B_{abcd}=\sum_{uv}T_{abuv}T_{cduv}$.
It is positive semidefinite (PSD) and vanishes on antisymmetric pairs.
These are the [Lean contractions](Chaos/Fourth/WickProd.lean#L26-L46).

For this possibly unnormalized $F_T$ the product formula gives
$\Pi_{2j}(F_T^2)=(4-j)!\binom4j^2 I_{2j}(T\otimes_{4-j}T)/24$.
Indeed one chooses the two sets of contracted indices and their bijection.
Consequently
$$
 a_1=32H_3,\qquad
 a_2=216\|\operatorname{Sym} B\|^2=72H_2+144H_1,\qquad
 a_3=320\|\operatorname{Sym} D\|^2=32H_3+288H_1.
$$
For $B$, taking the inner product with its symmetrization averages three
pairings, one giving $H_2$ and two giving $H_1$. For $D$ it averages ten
unordered splits into triples. The original split gives $\|D\|^2=H_3$
by summing over the two triples first. Every other split exchanges one
index between triples. For instance, summing
$D_{ijk,lmn}D_{ijl,kmn}$ over $i,j$ and $m,n$ first leaves
$\sum_{k,l,u,v} B_{ku,lv} B_{lu,kv}=H_1$. This also explains the
[second](Chaos/Fourth/WickProd.lean#L298-L301),
[fourth](Chaos/Fourth/WickProd.lean#L321-L324) and
[sixth](Chaos/Fourth/WickProd.lean#L623-L632) projection identities in Lean.

Thus for $F_T$ the expression in question is
$$
              a_3+12a_2-a_1=288(3H_2+7H_1).                 \tag{1}
$$
For $F=F_T/\|T\|$ divide the right side by $\|T\|^4$.
Nonnegativity of $a_2$ alone only yields $H_1\ge-H_2/2$.
Equality there is impossible for $T\ne0$, since
$\langle B,x^{\otimes4}\rangle=\|T(x\otimes x)\|^2$ and the $x\otimes x$
span the symmetric pairs.

## Reduction to arbitrary PSD matrices on symmetric pairs

**Lemma.** Over all dimensions the closure of the ratios $H_1/H_2$
obtained from nonzero symmetric four-tensors equals the closure obtained
by using any nonzero PSD matrix $Q$ on symmetric pairs in place of $B$.
In particular a homogeneous linear inequality in $H_1,H_2$ holds in
one class exactly when it holds in the other.

One inclusion follows from $B=T^2$. Conversely write
$$
 Q_{uv,st}=\sum_i \lambda_i A_i(u,v) A_i(s,t),\qquad
 R_{uv,st}=\sum_i \sqrt{\lambda_i} A_i(u,v) A_i(s,t),
$$
using orthonormal real symmetric $n\times n$ eigenmatrices $A_i$ and
positive eigenvalues. Then $R^2=Q$. Take $N$ a power of two and $W$
the normalized Walsh matrix, with entries $(-1)^{a\cdot b}/\sqrt N$
indexed by binary vectors of length $\log_2 N$. Summing characters gives
$WW^\top=I$. Take $2N$ orthogonal copies $U_a,V_b$ of $\mathbb R^n$.
Define $T$ on two coordinates of $U_a$ and two of $V_b$ by
$$
       T_{U_a(u),U_a(v),V_b(s),V_b(t)}=W_{ab} R_{uv,st}
$$
and extend by symmetry, setting all other entries to zero. Symmetry of
each $A_i$ makes the prescription consistent. The six placements of
the two $U$ indices give $\|T\|^2=6N\operatorname{tr}Q$.

* On pairs inside one copy, $T$ has off-diagonal blocks
  $W\otimes R$ and $W^\top\otimes R$ between the $U$ and $V$ families.
  Hence $B$ has $2N$ copies of $Q$ on the diagonal.
* On mixed pairs, $T$ splits into $N^2$ blocks, one on
  $(U_a\otimes V_b)\oplus(V_b\otimes U_a)$ for each $a,b$.
  Each block has squared norm $4\operatorname{tr}Q/N$ from the four
  orientations. The squared norm of its square is bounded by the fourth
  power of its norm. Thus $H_2^{\rm mix}\le16(\operatorname{tr}Q)^2$.
  Cauchy–Schwarz gives $|H_1^{\rm mix}|\le H_2^{\rm mix}$.

The first part of $B$ has all four indices in a single copy. The mixed
part has two in each of two different copies. Exchanging the middle
indices cannot couple the two parts or two different mixed blocks.
All unused pair spaces are in the kernel. Thus
$H_j=2N H_j(Q)+O_Q(1)$ for $j=1,2$. Dividing and letting $N$ increase
proves the lemma.

## Nine anticommuting matrices

Let $I=I_2$, $X=\left(\begin{smallmatrix}0&1\\1&0\end{smallmatrix}\right)$,
$Z=\operatorname{diag}(1,-1)$ and $J=XZ$. Read a word as a Kronecker
product. Use the nine matrices $P_i$ given by
$$
 XIII,\quad ZIII,\quad JJII,\quad JZJI,\quad JZZJ,\quad JZXJ,\quad
 JXIJ,\quad JXJX,\quad JXJZ .
$$
Each contains an even number of $J$ factors and is a symmetric involution.
Two distinct words have an odd number of positions with distinct
nonidentity letters, so they anticommute. This is the same type of
Clifford system as in the [cubic construction](../research/conjecture-K/sources/malliavin-addendum-2026-11-16-codex-a786/PROOFS.md#L142-L156).

Take $A_i=P_i/4$ and $\lambda_i=1$. The matrices $A_i$ are orthonormal
by anticommutation and cyclicity of the trace, so $R=Q$ is a rank-nine
projection. Direct contraction gives
$$
 H_2(Q)=9,\qquad H_1(Q)=\sum_{i,j}\operatorname{tr}(A_iA_jA_iA_j)
 =\frac{9-9\cdot8}{16}=-\frac{63}{16}.
$$
Thus $3H_2(Q)+7H_1(Q)=-9/16$. Even the coarse mixed bound proves
negativity for $N=2^{14}$, since $-9N/8+10\cdot1296<0$ there.
Moreover $H_1/H_2\to-7/16$ in the construction. The general proposed
inequality requires $4H_1+C(H_2+2H_1)\ge0$. Taking the limit after
division by $H_2$ gives $C\ge14$.

## Exact evaluation at N = 32

Identify both mixed orientations with $U_a\otimes V_b$ by flipping
the second. Put $S=\sum_i P_i\otimes P_i$. In these coordinates
each of the four submatrices of $T$ equals $W_{ab}S/16$ and each
submatrix of $B$ equals $2W_{ab}^2 S^2/16^2$. We have
$$
 S^2=9I_{16}\otimes I_{16}
       +2\sum_{i<j}P_iP_j\otimes P_iP_j .
$$
The products $P_iP_j$ for $i<j$ are skew and pairwise orthogonal.
Indeed the trace of a product of two or four distinct letters $P_i$
vanishes by conjugation by one of its factors. Each product has
squared norm $16$. Partial transposition $\Gamma$ on the second
factor negates each skew term. Therefore
$$
 \|S^2\|^2=256(81+144),\qquad
 \langle S^2,(S^2)^\Gamma\rangle=256(81-144).
$$
All four orientations enter $H_2$. Only $UVVU$ and $VUUV$ still give
mixed pairs after exchanging the middle indices in $H_1$. On $UVVU$
the swap sends matrix indices $(u,s),(v,t)$ to $(u,t),(v,s)$, exactly
the partial transpose. The other orientation gives the same inner product
by symmetry. Since $\sum_{ab} W_{ab}^4=1$, this gives
$$
 H_2^{\rm mix}=\frac{16}{16^4}\|S^2\|^2=\frac{225}{16},\qquad
 H_1^{\rm mix}=\frac{8}{16^4}\langle S^2,(S^2)^\Gamma\rangle=-\frac{63}{32}.
$$
At $N=32$ we obtain $3H_2+7H_1=-9N/8+909/32=-243/32$ and
$\|T\|^2=54N$. Substitution in (1) gives the claimed unit-variance
defect in dimension $2N\cdot16=1024$.

## Replay

From the repository root, using only the Python standard library, run

```sh
python3 -IB -O research/conjecture-K/code/audit-codex-4db8/quartic.py
```

The checker verifies the Clifford relations and Walsh orthogonality.
It builds the integer pair matrices for one pure and one mixed block,
squares them, and contracts their entries with and without the middle
swap. It uses exact fractions for the scales and checks the defect
$-3/4096$. This calculation checks the mixed term independently of the
partial-transpose formula. The reduction from all coordinates to these
blocks and the limiting argument are the paper proof above.
