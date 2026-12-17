<!-- Verbatim copy of /Users/alingalatan/workspaces/grothe/handoff/tsirelson-2026-12-13/LITERATURE.md (file date 13 December 2026). -->
# Complex phase Bell games: literature study (13 December 2026)

Written by a Claude research sub-agent. Confidence marks:
**[read]** = I read the theorem or passage in the paper's full text in this session;
**[abstract]** = only the arXiv abstract or listing page;
**[secondary]** = only a survey, another paper's citation, or a search snippet;
**[computed]** = a short computation done in this session (scripts quoted below, scratchpad only).

Notation used below, for an m x n complex matrix M:

- C(M) = classical phase value = max over |a_x| = |b_y| = 1 of Re Σ M_xy conj(a_x) b_y = max_b Σ_x |(Mb)_x|.
- Q(M) = quantum value = sup Re Σ M_xy <ψ, A_x^* B_y ψ>, with A_x, B_y unitary and [A_x, B_y] = 0 (commuting-operator),
  or the tensor-product version. Multiplying all A_x by one phase shows that Q(M) is also the sup of |<ψ, X ψ>|
  (a numerical radius), where X = Σ M_xy A_x^* B_y.
- SDP(M) = the same with complex unit vectors, Re Σ M_xy <u_x, v_y> (Haagerup / H'-norm / γ2*-type norm).
- In every case C(M) ≤ Q(M) ≤ SDP(M) ≤ K_G^C · C(M). The middle inequality holds because <ψ, A^* B ψ> = <Aψ, Bψ>.

---

## 0. Headline: "quantum = classical for first-moment phase games" is false in general. Small explicit counterexamples exist.

This is not from the literature. It is an elementary consequence of Tsirelson's theorem, checked in this session
**[computed]**.

For **real** M, Tsirelson's theorem (Pisier's survey, Thm 12.12, §1 below) gives Q(M) = SDP_R(M) = SDP_C(M).
Self-adjoint ±1 unitaries (Pauli or Clifford observables) attain it. But the complex classical value C(M) of a real
M can be strictly smaller than SDP(M). Complex phases beat ±1 signs; they reach the Tsirelson bound for CHSH, but not
in general. Two small examples follow.

1. **Gisin's elegant Bell expression** (4 x 3, rows = the four even-parity sign vectors (1,1,1), (1,-1,-1), (-1,1,-1),
   (-1,-1,1)). The real classical value is 6. The complex classical value is **C = 2 + 2√5 ≈ 6.472136** (numerical
   global optimisation over the phases). The quantum value is **Q = SDP = 4√3 ≈ 6.928203**: two qubits in Φ+, with
   A_x = p_x·σ (p_x the normalised tetrahedron vector) and B_y = (e_y·σ)^T. The ratio is 1.0705.
2. **Icosahedral 6 x 6 game**, M_xy = <p_x, p_y>, where p_1..p_6 are the six unit axes of the icosahedron (a real
   symmetric PSD matrix with eigenvalues 2, 2, 2, 0, 0, 0). The complex classical value is **C ≈ 11.366563** (numerically equal to 6 + 12/√5) and
   the real classical value is 6 + 2√5 ≈ 10.472136. Then **Q = SDP = 12** (upper
   bound n·λ_max = 6·2; attained by the qubit Pauli strategy on Φ+). The ratio is 1.0557.
3. **Continuum versions.** Take the kernel <x,y> on S^{d-1} x S^{d-1}. SDP = 1/d. C = (sup_{w ∈ C^d, |w|=1}
   E|<w,x>|)² = (E sqrt((x_1²+x_2²)/2))². The maximiser is w = (e_1 + i e_2)/√2: by concavity and unitary
   invariance the optimum has two equal eigenvalues. For d = 3 (qubits), C = π²/32, so the ratio is
   **32/(3π²) ≈ 1.0808**. As d → ∞ the ratio tends to **4/π ≈ 1.2732** (Clifford observables of dimension
   2^{⌊d/2⌋}). This is Grothendieck's classical lower bound K_G^C ≥ 4/π, realised by a *real* game with *±1*
   observables.

**Check with the project's own code.** I ran `bound()` from
/Users/alingalatan/workspaces/grothe/handoff/tsirelson-2026-12-13/npa3.py, unmodified, on these matrices
(script: /private/tmp/claude-501/s/095015765960/scratchpad/icotest.py). The NPA levels 2 and 3 give 6.928203 for the
elegant matrix and 12.000000 for the icosahedral matrix. These are the quantum values, strictly above C. So the NPA
code is fine. "NPA = classical" is a property of the random *complex* instances that were tested, not of the whole
class of games.

So the open question is not "is Q = C always?" (no). It is **"for which complex M does Q = C hold, and what is
Q?"** It is natural to conjecture that random complex M lie in the region Q = C. Sections 1-2 give the operator
algebraic background for this.

---

## 1. What is known: Tsirelson's theorem (real) and its failure for complex coefficients

### 1.1 Pisier, "Grothendieck's Theorem, past and present", Bull. AMS 49 (2012) 237-323, arXiv:1101.4195 (also the "UNCUT" version on Pisier's web page, 21 August 2013)

Setup (§12) **[read]**. Let A = C*(F_∞) with free unitary generators U_j and U_0 = 1. The span of {U_j} is
isometric to ℓ_1. Indeed, (Remark 13.13) it is a completely isometric copy of ℓ_1 with its *maximal* operator space
structure (dual of c_0). For a = (a_jk), (12.5)-(12.6) define:

- ‖a‖_max = sup ‖Σ a_jk u_j v_k‖ over unitaries on any H with u_j v_k = v_k u_j (commuting-operator);
- ‖a‖_min = the same sup restricted to finite-dimensional H (by Choi's residual finite-dimensionality).

Here ‖·‖ is the **operator norm**. It is a two-vector quantity, sup |<X x, y>|, not our single-state value Q. It
satisfies Q ≤ ‖·‖_max.

- **Prop. 12.11** **[read]**: C*(F_∞) ⊗_min C*(F_∞) = C*(F_∞) ⊗_max C*(F_∞) (Kirchberg's conjecture, now known to be
  false by MIP* = RE) holds iff ‖a‖_min = ‖a‖_max for all matrix-valued degree-one a. It is enough to check
  families supported on {0} x {0,1,2} ∪ {0,1,2} x {0}.
- **Thm 12.12 (Tsirelson [Ts 1980, "Quantum generalizations of Bell's inequality", Lett. Math. Phys. 4])**
  **[read]**: for scalar *real* a_jk, ‖a‖_max = ‖a‖_min = ‖a‖_{H'} (the SDP norm). Both equal the sup over
  *self-adjoint* unitary commuting matrices. The proof uses fermionic Fock space (creation-operator) Clifford
  constructions, giving <u v Ω, Ω> = <x, y>.
- **The complex case** (text after Thm 12.12) **[read]**: "The preceding equality ‖a‖_max = ‖a‖_min seems open when
  a_jk ∈ C (i.e. even the case n = 1 in Prop 12.11(ii) is open)." This is the scalar degree-one min = max question
  for complex coefficients. Its status after MIP* = RE (which disproves the matrix-valued version) was not checked
  here.
- **Prop. 12.13** **[read]**: for complex scalar a, ‖a‖_max ≤ K_G^C ‖a‖_min. Indeed ‖a‖_∨ (= the classical phase
  value C) ≤ ‖a‖_min, and |Σ a_jk <u_j v_k x, y>| = |Σ a_jk <v_k x, u_j^* y>| ≤ K_G^C ‖a‖_∨. "Actually this holds
  even without the assumption that the u_j's commute with the v_k's." This is the general fact C ≤ Q ≤ SDP ≤ K_G^C C.
- **Remark after Prop 12.13 (2012 version)** **[read]**: Pisier believed that ‖a‖_{H'} = ‖a‖_min and
  ‖a‖_{H'} = ‖a‖_max fail in the complex case. They do hold for **2 x 2** complex matrices, because the complex
  Grothendieck inequality holds with K = 1 for 2 x 2 matrices (Davie; Tonge — Pisier's refs [27, 154]).
  ⇒ For 2 x 2 complex M, C = Q = SDP.
- **UNCUT version, Prop. 12.14 (Ricard)** **[read]**: for r ≥ 4 the H'-norm on ℓ_1^r ⊗ ℓ_1^r differs from the norm
  induced by C*(F) ⊗_max C*(F). So **complex Tsirelson fails**. The proof is the key structural fact for this
  project. Take the Gram matrix a_jk = <x_j, x_k> of unit vectors in **C²**: x_0 = e_1, x_1 = e_2,
  x_2 = (1, i)/√2, x_3 = (1, 1)/√2. Suppose it were a commuting-unitary correlation a_jk = <u_j h, v_k h>. Then the
  perfect correlations u_j h = v_j h, together with cyclic/separating arguments, force span{u_j} to be 2-dimensional,
  with u_2 = (1 + i u_1)/√2 and u_3 = (1 + u_1)/√2 both unitary. That needs spec(u_1) ⊂ {±1} and spec(u_1) ⊂ {±i}
  at once, a contradiction. Note that the argument works with a *state* (f(U_0 ⊗ U_0) = 1). So it shows directly
  that the **set of single-state unitary correlation matrices <ψ, A_j^* B_k ψ> is strictly smaller than the complex
  SDP (elliptope) set, already for 4 x 4**. By convexity and closedness of the commuting-operator correlation set
  and Hahn-Banach, some complex 4 x 4 M has Q(M) < SDP(M).

### 1.2 Pisier, "Tensor products of C*-algebras and operator spaces: the Connes-Kirchberg problem", LMS Student Texts 96, CUP 2020

The book has a chapter "Equivalence with Tsirelson's problem" (Ch. 16 per the Cambridge Core listing) **[secondary]**.
I could not access its text. I could not confirm whether it reproduces Thm 12.12, Prop 12.13 and Ricard's Prop 12.14
of the survey, so the theorem numbers there are unverified.

### 1.3 Tsirelson's original papers

- B. S. Tsirelson, "Quantum generalizations of Bell's inequality", Lett. Math. Phys. 4 (1980) 93-100. This is the
  real/Hermitian theorem; it is cited as Pisier's [156] for Thm 12.12 **[secondary]**.
- B. S. Tsirelson, "Quantum analogues of the Bell inequalities. The case of two spatially separated domains",
  Zap. Nauchn. Sem. LOMI 142 (1985) 174-194; J. Soviet Math. 36 (1987) 557-570, DOI 10.1007/BF01663472. The abstract
  says the relation between quantum and classical correlation matrices is "expressed in terms of Grothendieck's
  constant" and that "extremal quantum correlations characterize the Clifford algebra" **[abstract]**. I could not
  open the full text (the author's page returned 404). **I could not verify whether Tsirelson treated complex or
  unitary correlations.** I found no "complex Tsirelson theorem" attributed to him.

### 1.4 Things searched for and not found

- No paper titled or framed as "Tsirelson's theorem for unitaries", "complex Tsirelson", or "Grothendieck inequality
  and unitary correlations" by Fritz, Junge, Palazuelos or others. T. Fritz, "Tsirelson's problem and Kirchberg's
  conjecture" (arXiv:1008.1168) and Junge et al., "Connes' embedding problem and Tsirelson's problem"
  (arXiv:1008.1142) treat the min/max (Kirchberg) side, not degree-one complex values **[abstract]**.
- No paper stating "for first-moment unitary-valued Bell expressions entanglement gives no advantage over phase
  strategies". The examples of §0 show that the statement is false as stated.
- Wang, Kumar, Wu, Cho, "Field extension of real values of physical observables in classical theory can help attain
  quantum results", Int. J. Theor. Phys. 57 (2018), arXiv:1612.02211 **[abstract]**. They claim that letting
  classical observables take complex values reaches "the same upper bound of the Bell expression as quantum theory".
  This is true for CHSH (C = 2√2), but **false in general** by §0. Their claim concerns CHSH-type expressions only;
  treat it with caution.
- Guimarães, Roditi, Sorella, "Bell-CHSH inequality and unitary operators", Nucl. Phys. B (2024), arXiv:2403.15276
  **[abstract/secondary]**. They study CHSH with unitary operators and find that for a class with real expectations
  the bounds stay 2 and 2√2. This is not a general result.

---

## 2. Numerical range versus norm; dilation

- Q(M) is a **numerical radius** w(X) over the admissible X = Σ M_xy A_x^* B_y. Pisier's min/max norms are **operator
  norms** ‖X‖ (§1.1). In general w ≤ ‖X‖ ≤ 2w. For our X the supremum of ‖X‖ over strategies is at least Q, and both
  are at most SDP (Pisier Prop 12.13's proof).
- A dilation turning ‖·‖ into a single-state value would need a unitary ancilla on one side. A 2 x 2 ancilla
  W ⊗ A_x on Alice's side with ψ = (x ⊗ e_1 + y ⊗ e_2)/√2 gives ½ Re Tr(W^* G), where G = [<x_a, X x_b>]. This only
  reaches ‖X‖/2-type bounds **[my own remark, not literature]**. I found **no** literature identity of the form
  "quantum value = classical value via the numerical radius or a dilation".
- For the operator-space picture: ℓ_1 ⊂ C*(F_∞) has the maximal o.s.s. Pisier's Cor. 20.1 gives
  ‖t‖_min ≤ K_G ‖t‖_∨ on ℓ_1 ⊗ ℓ_1 **[read]**. The Haagerup tensor norm h equals the H' (SDP) norm on ℓ_1^r ⊗ ℓ_1^r
  (survey §14 and Prop 12.14's statement) **[read]**. Ricard's result is exactly the statement h ≠ max (hence also
  h ≠ min) for complex coefficients.

---

## 3. Where K_G^C appears in quantum information

1. **Classical XOR games, complex bias.** Regev & Vidick, "Quantum XOR games", CCC 2013; ACM ToCT 7 (2015);
   arXiv:1207.4939 **[read]**. They define the "complex bias" ω^C(R) = max over |x_s|, |y_t| ≤ 1 of
   |Σ R_st x_s y_t| (eq. (3)) — exactly our C. Results:
   - Example 3.2: ω^C(CHSH) = √2/2 = ω_sdp.
   - Claim 4.7, via Krivine 1979: for real R, ω^C(R) ≤ √2 ω(R).
   - Theorem 3.4: for real R, ω ≤ ω_sdp ≤ K_G^R ω. For complex R, ω^C ≤ ω_sdp ≤ K_G^C ω^C.

   So here K_G^C bounds SDP/complex-classical. They do **not** define a unitary-observable quantum value for complex
   R.
2. **Quantum XOR games** (questions are quantum states; same paper) **[read]**:
   - the unentangled bias ω_nc is approximated within factor 2 of the complex bias (Thm 4.11), via the
     noncommutative Grothendieck inequality of Pisier 1978 and Haagerup 1985 (their Thm 6.2, constant 2);
   - the entangled bias uses the operator-space Grothendieck inequality of Pisier-Shlyakhtenko 2002 and
     Haagerup-Musat 2008.
   - **Lemma 5.17 (Haagerup-Itoh 1995)**: for games H_n built from matrices C_i, ω_me(H_n)/ω^C(H_n) ≥ … → π/2 as
     n → ∞. The authors stress that this is **strictly larger than K_G^C ≤ 1.405**, which bounds the same ratio for
     diagonal M (= classical XOR games).

   So K_G^C is the threshold that separates classical XOR games from quantum XOR games.
3. **Noncommutative Grothendieck constants** (Pisier survey §11, based on Haagerup-Itoh [53]) **[read]**: the best
   constants in the noncommutative GT and little GT are K'_G = k'_G = 2, in sharp contrast with K_G^C ≈ 1.40. The
   Haagerup-Musat paper "On the best constants in noncommutative Khintchine-type inequalities" (J. Funct. Anal.
   2007) and "The Effros-Ruan conjecture for bilinear forms on C*-algebras" (Invent. Math. 2008) are cited in Regev-Vidick for the operator-space
   version **[secondary]**.
4. **Multipartite XOR games.** Briët, Buhrman, Lee, Vidick, "Multipartite entanglement in XOR games", QIC 13 (2013)
   334-360 (arXiv:0911.4007). Heilman-Jones-Malavolta cite it as *the* quantum-information appearance of K_G^C
   **[secondary]**; I did not read the theorem. As far as I know it uses K_G^C for GHZ-type/Schmidt-type
   (complex-phase) strategies, but this is unverified here.
5. **Werner states and K_G(3).** Acín, Gisin, Toner, "Grothendieck's constant and local models for noisy entangled
   quantum states", PRA 73, 062105 (2006), arXiv:quant-ph/0606138 **[abstract]**: two-qubit Werner states have a
   local model for projective measurements iff p ≤ 1/K_G(3). Here K_G(3) is the *real* order-3 constant, because
   qubit projective measurements are real 3-vectors on the Bloch sphere. Follow-up: Hirsch, Quintino, Vértesi,
   Navascués, Brunner, "Better local hidden variable models for two-qubit Werner states and an upper bound on the
   Grothendieck constant K_G(3)", Quantum 1, 3 (2017), arXiv:1609.06114, K_G(3) ≤ 1.4644 **[secondary]**. **I found
   no analogue with the complex constant** (no "K_G^C(2) and qubits" result). Since qubit observables live in R³,
   the natural constant there is real. The complex constant K_G^C(d) concerns complex d-dimensional vectors, which
   correspond to unitary, not Hermitian, observables.
6. **Rank-one / Hermitian / "complex" games, other.**
   - Bannink, Briët, Labib, Maassen (Quantum 2020): ‖A‖_{∞→1} ≤ ‖A‖_{2→2} ≤ K_G^C ‖A‖_{∞→1} for matrices commuting
     with a transitive permutation group (quoted in HJM's introduction as [BBLM20, Thm 3.1]) **[secondary]**.
   - Ratios for Hermitian quantum XOR games: Regev-Vidick §5 **[read in part]**.
7. **Quantum Max-Cut / XY.** Apte, Parekh, Sud, "Conjectured bounds for 2-local Hamiltonians via token graphs",
   arXiv:2506.03441 (v3, October 2026) **[abstract; full-text grep]**: they relate maximum energies of QMC, XY and EPR
   to spectral radii of token graphs. The full text **never mentions the complex Grothendieck constant**. It cites
   Briët-de Oliveira Filho-Vallentin's rank-constrained positive semidefinite Grothendieck problem, which is real
   and rank-constrained. I found **no 2025-2026 paper linking K_G^C to quantum Max-Cut, XY or Bell inequalities**.

---

## 4. Phase / unitary-observable Bell inequalities in device-independent work (all use all powers A^k)

- **CHSH_q / linear games.** Bavarian & Shor, "Information causality, Szemerédi-Trotter and algebraic variants of
  CHSH", ITCS 2015, arXiv:1311.5186 **[abstract/secondary]**: a + b = xy over F_q, with explicit classical and
  entangled bounds and no asymptotic quantum-classical separation. These games' objectives are
  (1/q) Σ_k E[ω^{k(a+b-xy)}]: they involve **all powers** A_x^k B_y^k of the generalised (Z_q-valued) observables,
  not only the first moment. Liang-Lim-Deng (PRA 80, 052116, 2009) and Ji-Lee-Lim-Nagata-Lee (PRA 78, 052103,
  2008) on multisetting qudit Bell inequalities with complex correlators: **not verified in this session**.
- **Bell inequalities tailored to maximally entangled states.**
  - Salavrakos, Augusiak, Tura, Wittek, Acín, Pironio, PRL 119, 040402 (2017), arXiv:1607.04578 **[abstract]**.
  - Kaniewski, Šupić, Tura, Baccari, Salavrakos, Augusiak, "Maximal nonlocality from maximal entanglement and
    mutually unbiased bases, and self-testing of two-qutrit quantum systems", Quantum 3, 198 (2019),
    arXiv:1807.03332 **[abstract]**.
  - Coladangelo, arXiv:1803.05904 (CHSH generalisation self-testing maximally entangled states in any dimension)
    **[abstract]**.

  These use unitary observables with spectrum in the d-th roots of unity and Bell operators Σ_k c_k A_x^k ⊗ B_y^{-k}
  (all powers k = 1..d-1). They are the known places where *unitary-observable* expressions give quantum advantage
  and self-testing.
- **Continuous outcomes**: Cavalcanti, Foster, Reid, Drummond, "Bell inequalities for continuous-variable
  correlations", PRL 99, 210405 (2007) — known to me, **not verified in this session**.
- I found **no** device-independent or self-testing work that uses a *first-moment* phase expression
  Re Σ M_xy <A_x^* B_y> with arbitrary-spectrum unitaries, apart from the real/Hermitian case (= ordinary
  correlation Bell inequalities, e.g. CHSH, elegant).

**Why the line falls where it does.**
- A first-moment expression with arbitrary-spectrum unitaries lets the classical side use *continuous* phases. That
  makes C(M) as large as possible, which is why Q = C for CHSH (√2 gap removed) and for all 2 x 2 matrices.
- Expressions with all powers (or ±1 / roots-of-unity spectra imposed) restrict the classical side to discrete
  outcomes, where gaps survive.
- Even for first-moment expressions a gap survives once the game needs ≥ 3 real dimensions (§0). The complex unit
  circle is only 2 real dimensions, while Clifford/Pauli strategies realise arbitrary real dimensions.

---

## 5. Recent preprints on K_G^C

- Heilman, Jones, Malavolta, "Sharper bounds for the complex Grothendieck constant", arXiv:2609.25462 (21 September
  2026) **[abstract + intro read]**: 1.4 < K_G^C < 1.404898554746. This improves Haagerup 1987 (1.40490913…) and
  Davie 1984 (1.33807). The abstract does not mention Bell inequalities. The introduction cites [BBLV12] for quantum
  information and [BBLM20] for an L∞→L1 versus L2→L2 application.
- Heilman, Jones, Malavolta, "Primal/dual method for the Grothendieck constant", arXiv:2610.10477 (v1 7 October,
  v2 14 November 2026) **[abstract]**: this is the **real** constant, 1.773 ≤ K_G ≤ 1.7799, with AI-assisted
  search and certification of Hermite projection games and Krivine rounding schemes. No quantum content.
- Guo, Fang, Lu, arXiv:2609.07000: complex lower bound > 1.355846 (cited in search snippets) **[secondary]**.
- Apte-Parekh-Sud arXiv:2506.03441: see §3.7. **Not** about K_G^C.

---

## What this means for our numerics

1. **"Quantum = classical for first-moment phase games" is false as a general statement.** The disproof is
   elementary.
   - For real M, Tsirelson's theorem (Pisier Thm 12.12) gives Q = SDP.
   - Complex phases do not always reach the SDP: the elegant 4 x 3 game gives 6.928 vs 6.472, the icosahedral 6 x 6
     game gives 12 vs 11.367, and the asymptotic ratio is 4/π.
   - The project's own NPA code confirms Q = SDP on both examples (6.928203 and 12.000000).

   So the gap between Q and C over all M is at least 4/π ≈ 1.273 and at most K_G^C < 1.40448. For real M it equals
   sup_R SDP(R)/C(R). I found no literature value for this "complex Grothendieck constant of real matrices"; it lies
   in [4/π, K_G^C]. Krivine's √2 bound in Regev-Vidick Claim 4.7 concerns a different ratio (ω^C/ω).
2. **What *is* known:**
   - the general sandwich C ≤ Q ≤ SDP ≤ K_G^C C (Pisier Prop 12.13);
   - Q = C = SDP for 2 x 2 complex M (Davie/Tonge, Pisier's remark);
   - complex Tsirelson fails: unitary correlations form a strictly smaller set than the complex elliptope, already
     for 4 x 4 (Ricard, Prop 12.14 in Pisier's UNCUT survey). This explains why the SDP value is not attained for
     complex M (41.62 vs 40.16).
   - The scalar degree-one min = max question for complex coefficients was listed as open by Pisier (2012). I did
     not determine its status after MIP* = RE.
3. **What looks new and open:** characterising the M with Q(M) = C(M), and computing Q in general. The random complex
   instances sit in this region, with the NPA-3 bound equal to C to 6 digits. A plausible conjecture to test is
   **Q(M) = max over phases α, β of SDP_R(Re(diag(ᾱ) M diag(β)))**, i.e. "rephase, then play Tsirelson on the real
   part".
   - This lower bound always holds: compose phase-multiplied A_x ↦ α_x A_x with Clifford ±1 observables.
   - It contains both the classical phase strategies (rank-one real vectors) and the real-M Tsirelson strategies.
   - It is cheap to compute (a max over phases of a real SDP). Comparing it with NPA on random complex and on
     real or near-real M would show whether it captures Q.
   - The heuristic reason random complex M give Q = C: for generic complex M the optimal complex SDP vectors use
     genuinely complex 2D directions (like (1, i)). Ricard's argument shows that unitaries cannot realise these,
     while the real-SDP-after-rephasing does not beat the phase optimum.
4. **Most plausible proof idea for "Q = C" on a subclass.** Use Ricard's rigidity mechanism. Perfect or near-perfect
   correlations force A_x ψ ∈ span of few vectors and force linear relations among the unitaries. A unitary that is
   a linear combination of 1 and u with complex coefficients pins spec(u) to two antipodal points, so the strategy
   collapses to a commuting (classical) one. For the general picture: Q is the max-norm of a degree-one element in
   C*(F_m) ⊗ C*(F_n) with ℓ_1 carrying the maximal o.s.s. Q = C would mean that this element's state value equals
   the injective norm ‖·‖_∨. By §0 this cannot hold for all M, so any theorem must use a hypothesis on M (genuinely
   complex, e.g. no real rephasing with an SDP gap). That is a new question as far as this search found.

## Sources consulted (URLs)

- https://arxiv.org/abs/1101.4195 (Pisier survey; full PDF read) and https://webusers.imj-prg.fr/~gilles.pisier/grothendieck.UNCUT.pdf (UNCUT, Prop 12.14)
- https://arxiv.org/abs/1207.4939 (Regev-Vidick; full PDF read)
- https://arxiv.org/abs/2609.25462 (HJM; abstract and introduction), https://arxiv.org/abs/2610.10477 (abstract)
- https://arxiv.org/abs/2506.03441 (Apte-Parekh-Sud; abstract and full-text grep)
- https://arxiv.org/abs/quant-ph/0606138 (Acín-Gisin-Toner), https://arxiv.org/abs/1609.06114
- https://arxiv.org/abs/1311.5186 (Bavarian-Shor)
- https://arxiv.org/abs/1607.04578, https://arxiv.org/abs/1807.03332, https://arxiv.org/abs/1803.05904
- https://arxiv.org/abs/1612.02211, https://arxiv.org/abs/2403.15276
- https://www.mathnet.ru/eng/znsl4332 (Tsirelson 1985/1987 record)
- Cambridge Core listing of Pisier's 2020 book (chapter "Equivalence with Tsirelson's problem")
