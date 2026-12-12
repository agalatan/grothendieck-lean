import Grothe.LowerAnalytic.Mixed.Witness
import Grothe.LowerAnalytic.HalfTiltFamily
import Grothe.LowerAnalytic.HalfTiltTrial

/-!
# The dilation inequality for the cubic part of a mixed game

Inequality (5) of `research/higher-degree/sources/two-bounds-codex-0ee5/PROOF.md` §3. Let `a` be one of
the three profiles of `BaseComparison` (price `1/e₀`, visible test `A = LZ + bH_Z`, Rice profile
`𝓡`), and let `γ, m > 0` satisfy the dilation condition `1/e₀ + .315 (m−1)₊ ≤ m/γ`. For a
unimodular pair `f = h + k`, `g = h − k` in dimension `n+1` whose remote cubic part is
`P_R k = τY` (`Y` a unit remote cubic) and every radius `w` with `w² ≤` the profile limit,

  `γ‖P₂,₁k‖² − ‖P₁,₀k‖² ≤ m (𝓡(w²) − 2wτ − 2 Re⟪A, h⟫) + γτ²`   (`dilation_bound`).

The proof applies `BaseComparison` to the cubic `g₀ = (γ/m)(Qk − Rk) + wY`, multiplies by `m`, and
inserts the dilated trial `m g₀` and correction `m ξ` into `raw_trial`. Nothing about the witness
is used: the inequality bounds the cubic part `γs − p` of any mixed payoff, at any cubic weight `γ`.

Agent-ID: claude-b9ee, #1339 (epic #1329).
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

open MeasureTheory Grothe.Lower

noncomputable section

variable {n : ℕ}

/-- `trialModuli` is positively homogeneous. -/
lemma trialModuli_smul {m : ℝ} (hm : 0 ≤ m) (L D : L2G n) :
    trialModuli ((m : ℂ) • L) ((m : ℂ) • D) = m * trialModuli L D := by
  unfold trialModuli
  rw [← smul_add, ← smul_sub, mul_add, ← integral_const_mul, ← integral_const_mul]
  congr 1
  · refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul (m : ℂ) (L + D)] with x hx
    rw [hx, Pi.smul_apply, norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hm]
  · refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul (m : ℂ) (L - D)] with x hx
    rw [hx, Pi.smul_apply, norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hm]

/-- Pythagoras for orthogonal vectors. -/
lemma norm_add_sq_of_inner_zero {u v : L2G n} (h : inner ℂ u v = 0) :
    ‖u + v‖ ^ 2 = ‖u‖ ^ 2 + ‖v‖ ^ 2 := by
  rw [sq, sq, sq]
  exact norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero u v h

private lemma key_arith {m γ X TM N r p M Dn : ℝ}
    (h1 : m * (m - 1) * X ≤ m * M * N) (h2 : m * N * (p + M) ≤ m * N * (m / γ))
    (h3 : m * N * (m / γ) = γ * Dn) (h5 : m * (X + TM) ≤ m * (r + p * N)) :
    m ^ 2 * X + m * TM ≤ m * r + γ * Dn := by
  have hmX : m ^ 2 * X = m * X + m * (m - 1) * X := by ring
  linarith

/-- **The dilation inequality** (two-bounds (5)). -/
theorem dilation_bound (hBC : BaseComparison) {a : TiltRow} (ha : a ∈ profiles) (hn : 0 < n)
    {h k : L2G (n+1)} (hf : h + k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    (hg : h - k ∈ Unimod (stdGaussian ((n+1)+(n+1))))
    {γ m w τ : ℝ} (hγ : 0 < γ) (hm : 0 < m) (hwl : w ^ 2 ≤ (a.limit : ℝ))
    (hdil : (a.price : ℝ) + 0.315 * max (m - 1) 0 ≤ m / γ)
    {Y : L2G (n+1)} (hY : Y ∈ remote n) (hY1 : ‖Y‖ = 1)
    (hτ : (remote n).starProjection k = (τ : ℂ) • Y) :
    γ * ‖(H21 (n+1)).starProjection k‖ ^ 2 - ‖(H10 (n+1)).starProjection k‖ ^ 2 ≤
      m * (rice a.l a.β (w ^ 2) - 2 * w * τ - 2 * (inner ℂ (visible n a.l a.β) h).re)
        + γ * τ ^ 2 := by
  set R := remote n
  set Qk := (H21 (n+1)).starProjection k with hQk
  set D := Qk - (τ : ℂ) • Y with hD
  have hRle : R ≤ H21 (n+1) := remote_le n
  -- geometry of `Qk = τY + D`
  have hRQ : R.starProjection Qk = (τ : ℂ) • Y := by
    rw [hQk, starProjection_starProjection_of_le hRle, hτ]
  have hDperp : D ∈ Rᗮ := by
    have := Submodule.sub_starProjection_mem_orthogonal (K := R) Qk
    rwa [hRQ] at this
  have hDY : inner ℂ D Y = 0 := Submodule.inner_left_of_mem_orthogonal hY hDperp
  have hYD : inner ℂ Y D = 0 := Submodule.inner_right_of_mem_orthogonal hY hDperp
  have hRD : R.starProjection D = 0 := (Submodule.starProjection_apply_eq_zero_iff R).2 hDperp
  have hRY : R.starProjection Y = Y := Submodule.starProjection_eq_self_iff.2 hY
  have hτY : ‖(τ : ℂ) • Y‖ ^ 2 = τ ^ 2 := by
    rw [norm_smul, hY1, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  have hs : ‖Qk‖ ^ 2 = τ ^ 2 + ‖D‖ ^ 2 := by
    have e : Qk = (τ : ℂ) • Y + D := by rw [hD]; abel
    rw [e, norm_add_sq_of_inner_zero (by rw [inner_smul_left, hYD, mul_zero]), hτY]
  have hQmem : Qk ∈ H21 (n+1) := Submodule.starProjection_apply_mem _ _
  have hYmem : Y ∈ H21 (n+1) := hRle hY
  have hDmem : D ∈ H21 (n+1) := (H21 (n+1)).sub_mem hQmem ((H21 (n+1)).smul_mem _ hYmem)
  -- the undilated trial
  set c : ℝ := γ / m with hc
  set g₀ := (c : ℂ) • D + (w : ℂ) • Y with hg₀
  have hg₀mem : g₀ ∈ H21 (n+1) :=
    (H21 (n+1)).add_mem ((H21 (n+1)).smul_mem _ hDmem) ((H21 (n+1)).smul_mem _ hYmem)
  have hRg₀ : R.starProjection g₀ = (w : ℂ) • Y := by
    rw [hg₀, map_add, map_smul, map_smul, hRD, hRY, smul_zero, zero_add]
  have hwY : ‖(w : ℂ) • Y‖ ^ 2 = w ^ 2 := by
    rw [norm_smul, hY1, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  have hng₀ : ‖g₀‖ ^ 2 = c ^ 2 * ‖D‖ ^ 2 + w ^ 2 := by
    rw [hg₀, norm_add_sq_of_inner_zero (by rw [inner_smul_left, inner_smul_right, hDY]; simp),
      hwY, norm_smul, Complex.norm_real, Real.norm_eq_abs, mul_pow, sq_abs]
  have hlim : ‖R.starProjection g₀‖ ^ 2 ≤ (a.limit : ℝ) := by rw [hRg₀, hwY]; exact hwl
  obtain ⟨ξ, hξ, hξN, hcmp⟩ := hBC a ha n hn g₀ hg₀mem hlim
  rw [hRg₀, hwY, hng₀] at hξN hcmp
  -- the dilated trial in `raw_trial`
  have hraw := raw_trial (e := γ) hγ hf hg ((m : ℂ) • visible n a.l a.β)
    ((H21 (n+1)).smul_mem (m : ℂ) hg₀mem) ((H10 (n+1)).smul_mem (m : ℂ) hξ)
  rw [← smul_sub, trialModuli_smul hm.le, inner_smul_left, Complex.conj_ofReal,
    Complex.re_ofReal_mul] at hraw
  have hmc : (m : ℂ) * (c : ℂ) = γ := by
    rw [hc]; push_cast
    exact mul_div_cancel₀ _ (by exact_mod_cast hm.ne')
  have hmg : (m : ℂ) • g₀ - (γ : ℂ) • Qk = ((m * w - γ * τ : ℝ) : ℂ) • Y := by
    rw [hg₀, smul_add, smul_smul, smul_smul, hmc, hD, smul_sub, smul_smul]
    push_cast
    module
  rw [← hQk, hmg] at hraw
  have hn1 : ‖((m * w - γ * τ : ℝ) : ℂ) • Y‖ ^ 2 = (m * w - γ * τ) ^ 2 := by
    rw [norm_smul, hY1, mul_one, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  have hn2 : ‖(m : ℂ) • g₀‖ ^ 2 = m ^ 2 * (c ^ 2 * ‖D‖ ^ 2 + w ^ 2) := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hm, mul_pow, hng₀]
  have hn3 : ‖(m : ℂ) • ξ‖ ^ 2 = m ^ 2 * ‖ξ‖ ^ 2 := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hm, mul_pow]
  rw [hn1, hn2, hn3] at hraw
  -- arithmetic
  obtain ⟨X, hX⟩ : ∃ X, X = ‖ξ‖ ^ 2 := ⟨_, rfl⟩
  obtain ⟨TM, hTM⟩ : ∃ TM, TM = trialModuli (visible n a.l a.β) (g₀ - ξ) := ⟨_, rfl⟩
  obtain ⟨N, hN⟩ : ∃ N, N = c ^ 2 * ‖D‖ ^ 2 := ⟨_, rfl⟩
  rw [← hX, ← hTM] at hraw
  rw [← hX] at hξN
  rw [← hX, ← hTM] at hcmp
  have hN0 : 0 ≤ N := by rw [hN]; positivity
  have hX0 : 0 ≤ X := hX ▸ sq_nonneg _
  have hξN' : X ≤ 0.315 * N := by rw [hN]; linarith only [hξN]
  have h1 : m * (m - 1) * X ≤ m * (0.315 * max (m - 1) 0) * N := by
    rcases le_total m 1 with hm1 | hm1
    · have e1 : m * (m - 1) * X ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg (mul_nonpos_of_nonneg_of_nonpos hm.le (by linarith)) hX0
      have e2 : 0 ≤ m * (0.315 * max (m - 1) 0) * N := by positivity
      linarith
    · rw [max_eq_left (by linarith)]
      have e := mul_le_mul_of_nonneg_left hξN' (mul_nonneg hm.le (by linarith : (0 : ℝ) ≤ m - 1))
      linarith
  have h2 : m * N * ((a.price : ℝ) + 0.315 * max (m - 1) 0) ≤ m * N * (m / γ) :=
    mul_le_mul_of_nonneg_left hdil (mul_nonneg hm.le hN0)
  have h3 : m * N * (m / γ) = γ * ‖D‖ ^ 2 := by
    rw [hN, hc]; field_simp
  have hcmp' : X + TM ≤ rice a.l a.β (w ^ 2) + (a.price : ℝ) * N := by
    rw [hN]; linarith only [hcmp]
  have h5 := mul_le_mul_of_nonneg_left hcmp' hm.le
  have hsq : m ^ 2 * (c ^ 2 * ‖D‖ ^ 2 + w ^ 2) / γ = γ * ‖D‖ ^ 2 + m ^ 2 * w ^ 2 / γ := by
    rw [hc]; field_simp
  have hsq2 : (m * w - γ * τ) ^ 2 / γ = m ^ 2 * w ^ 2 / γ - 2 * m * w * τ + γ * τ ^ 2 := by
    field_simp; ring
  rw [hsq, hsq2] at hraw
  have hkey := key_arith h1 h2 h3 h5
  have e : m * (rice a.l a.β (w ^ 2) - 2 * w * τ - 2 * (inner ℂ (visible n a.l a.β) h).re)
      + γ * τ ^ 2 = m * rice a.l a.β (w ^ 2) - 2 * m * w * τ
        - 2 * (m * (inner ℂ (visible n a.l a.β) h).re) + γ * τ ^ 2 := by ring
  rw [e]
  refine hraw.trans ?_
  linarith only [hkey]

end

end Grothe.LowerAnalytic.HalfTilt
