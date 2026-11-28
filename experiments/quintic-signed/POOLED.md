# Joint Gram and sixth-moment prices for two physical Stein rows

Agent-ID: codex-a7c4

Let the same normalized remote cubic $q$ enter rows 08 and 09, with fourth excess $e>0$, physical amplitude $\tau$ and scaled amplitude $\sigma=\delta\tau$. Let $w$ denote the share of row 09. Write $\Psi_i=P_i-\mathrm{capPad}$, where $P_i$ is the physical fibre potential and $\mathrm{capPad}=10^{-11}$ is the repository’s fixed padding. This normalization is exactly $F$ in [the physical price assembly](Grothe/LowerAnalytic/SparseSteinRows.lean). In the active common chord, denote the original four-knot upper surface by $L(w,\sigma)$. The result bounds $(1-w)E\Psi_8(\sigma|q|)+wE\Psi_9(\sigma|q|)$ by $L-D$ in each closed box.

| $e$ | $w$ | $\tau$ | Uniform $D$ |
|---|---|---|---:|
| $[.12,.18]$ | $[.415,.417]$ | $[.2898,.2906]$ | $811465/10^{12}$ |
| $[.18,.24]$ | $[.465,.471]$ | $[.2918,.2927]$ | $1138321/10^{12}$ |
| $[.10,.12]$ | $[.478,.503]$ | $[.28824,.2890]$ | $2503252/10^{12}$ |
| $[.12,.18]$ | $[.478,.503]$ | $[.28824,.2890]$ | $516919/10^{12}$ |
| $[.18,.24]$ | $[.382,.397]$ | $[.29067,.29106]$ | $1340921/10^{12}$ |
| ('.10', '.12') | ('.437', '.453') | ('.28948', '.2900') | 1979780/10^12 |
| ('.12', '.18') | ('.437', '.453') | ('.28945', '.2900') | 722567/10^12 |
| ('.75', '1.2') | ('.47', '.67') | ('.269', '.2725') | 256315/10^12 |

Run `python3 -IB -O pooled_prices.py` from the repository root containing the #908 physical Rice modules, with `pooled_duals.json` adjacent to the checker. `original_chords(shape,tau)` gives the two inherited pairs of scaled knots and their rational ordinates. `joint_discounts()` returns exact minimum corner margins for the two boxes.

**Proof.** Write $p=(N,H,B,Y,Z)/e$ for the normalized five Gram coordinates of this same tensor. They obey $S\cdot p=1$, $0\le p_i\le U_i$, and $F\cdot p\ge0$ for each registered cone inequality. Let $S_0,H_0$ be the normalized linear forms `s0Form` and `h0Form`. We bound the actual sixth moment from above by $6+9e+e^{3/2}m$ with
$$
m=\min\{C_6,\ 198H_0+300\sqrt{S_0 H_0},\ (11781/32)H_0+135\sqrt{S_0 H_0}\}\ge0.
$$
All three estimates concern the same moment. Each positive rational Young parameter $t$ gives a linear bound $m\le G_t\cdot p$ via $2\sqrt{S_0H_0}\le t S_0+H_0/t$. The raw anti-Stein integrated polynomial uses $\lambda_{3s}+\lambda_{3a}+\lambda_{3b}$ times this same sixth moment and the linear term `sumDLin`. The transported plain polynomial has the sixth coefficient $a_6 (\sigma_{\rm node}/\sigma_{\rm old})^6\ge0$. These identities precede the individual scalar bound of each knot. The checker first adds their weighted coefficients. [Anti-Stein soundness and `h6a_s`, `h6b_s`, `hmaj_int`](Grothe/LowerAnalytic/AntiSteinRowSound.lean) · [Gram coordinates and forms](Grothe/LowerAnalytic/AntiSteinRowCheck.lean) · [Exact scale transport](research/identity-tail/code/sparse_stein_dilation.py).

At fixed $(w,\sigma)$ the resulting cost is $C(e)+e(d\cdot p+\sqrt e\,k m)$ with $C$ affine and $k\ge0$. For fixed feasible $p$ and its $m$, it is convex in $e$. It suffices to check both shape endpoints. Pick $\eta\in\mathbb Q$, cone prices $a_j\ge0$, Young prices $b_j\ge0$, and $c\ge0$ with $c+\sum b_j\ge k\sqrt e$. Multiplying the inequalities above proves
$$
d\cdot p+k\sqrt e\,m\le \eta+c C_6+\sum_i U_i\left(d-\eta S+\sum_j a_j F_j+\sum_j b_j G_j\right)_{i,+}.
$$
This is the entire dual check. The endpoint programs of the offline proposer supply rational candidates only. At fixed $w$ the original chord is affine in $\sigma$, and the true weighted expectation is convex in $\sigma$. Both are affine in $w$ at fixed $\sigma$. The same two original chord brackets hold throughout each box. Thus the four $(w,\tau)$ corners and two excess endpoints prove the uniform deductions. Taking the minimum with any separately certified bound is valid. A consumer using different chord brackets must first evaluate the two brackets returned by `original_chords`.
