import Grothe.LowerAnalytic.HalfTiltSliceFormula
import Grothe.LowerAnalytic.HalfTiltSliceDecay

/-!
# Pointwise tail bounds for the three slice integrands

Multiplication by the square of the radial level cancels all four inverse factors
of the divided difference. The remaining Gaussian terms cost at most a constant
times the cubic exponential tail.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Real Set

private theorem coefficients {u d R x y z : ℝ} (hu : u ∈ Icc 0 0.098)
    (hd : d ∈ Icc 0 1) (hR : R ∈ Icc 0 3) (hx : x ∈ Icc 0 (1/5))
    (hy : y ∈ Icc 0 (1/5)) (hz : z ∈ Icc 0 1) :
    let θ := 1 + x + y
    let m := (2*θ - 1)*θ + x*x + y*y
    let C := θ + u*d*m
    let L := 1 + θ*(1+R)*(1/2) - z + u*d*(3*θ - 1 + m*(1/2))
    let M := 1 + (3/2)*R + u*d*(3*θ - 1 + (θ+2*x)*R)
    θ ∈ Icc 0 (3/2) ∧ C ∈ Icc 0 2 ∧ L ∈ Icc 0 7 ∧ M ∈ Icc 0 7 := by
  intro θ m C L M
  have ht : 1 ≤ θ := by dsimp [θ]; linarith only [hx.1, hy.1]
  have ht' : θ ≤ 3/2 := by dsimp [θ]; linarith only [hx.2, hy.2]
  have ht0 : 0 ≤ θ := by linarith only [ht]
  have hm : 0 ≤ m := by
    have := mul_nonneg (show 0 ≤ 2*θ - 1 by linarith only [ht]) ht0
    exact add_nonneg (add_nonneg this (mul_self_nonneg _)) (mul_self_nonneg _)
  have hm' : m ≤ 4 := by
    have h := mul_le_mul (show 2*θ - 1 ≤ 2 by linarith only [ht']) ht' ht0 (by norm_num)
    dsimp only [m]
    linarith only [h, mul_le_mul hx.2 hx.2 hx.1 (by norm_num),
      mul_le_mul hy.2 hy.2 hy.1 (by norm_num)]
  have hud := mul_nonneg hu.1 hd.1
  have hud' : u*d ≤ 1/10 := by
    linarith only [mul_le_mul hu.2 hd.2 hd.1 (by norm_num)]
  have hL := mul_nonneg ht0 (add_nonneg zero_le_one hR.1)
  have hL' := mul_le_mul ht' (add_le_add_right hR.2 1)
    (add_nonneg zero_le_one hR.1) (by norm_num)
  have hS : 0 ≤ 3*θ - 1 + m*(1/2) := by linarith only [ht, hm]
  have hS' : 3*θ - 1 + m*(1/2) ≤ 6 := by linarith only [ht', hm']
  have hT : 0 ≤ 3*θ - 1 + (θ+2*x)*R := by
    linarith only [ht, mul_nonneg (show 0 ≤ θ + 2*x by linarith only [ht0, hx.1]) hR.1]
  have hT' : 3*θ - 1 + (θ+2*x)*R ≤ 10 := by
    have h := mul_le_mul (show θ + 2*x ≤ 2 by linarith only [ht', hx.2]) hR.2 hR.1
      (by norm_num)
    linarith only [h, ht']
  refine ⟨⟨ht0, ht'⟩, ⟨add_nonneg ht0 (mul_nonneg hud hm), ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · dsimp only [C]
    linarith only [ht', mul_le_mul hud' hm' hm (by norm_num)]
  · dsimp only [L]
    linarith only [hL, hz.2, mul_nonneg hud hS]
  · dsimp only [L]
    linarith only [hL', hz.1, mul_le_mul hud' hS' hS (by norm_num)]
  · dsimp only [M]
    linarith only [hR.1, mul_nonneg hud hT]
  · dsimp only [M]
    linarith only [hR.2, mul_le_mul hud' hT' hT (by norm_num)]

private theorem column_bounds {t r F J θ C L M ρ s δ : ℝ} (ht : 7 ≤ t)
    (hr : 0 ≤ r) (hf : 0 ≤ F) (hF : F*r*t ≤ δ) (hδ : δ ≤ 1/3)
    (hj : 0 ≤ J) (hJ : J*r ≤ 1) (hθ : θ ∈ Icc 0 (3/2)) (hC : C ∈ Icc 0 2)
    (hL : L ∈ Icc 0 7) (hM : M ∈ Icc 0 7) (hρ : ρ ∈ Icc 0 0.51)
    (hs : s ∈ Icc 0 1) :
    0 ≤ 2*F*θ ∧ 2*F*θ*r ≤ 4*δ + 1/2 ∧
    |2*F*(L - t*C) - J*(1/2)| * r ≤ 4*δ + 1/2 ∧
    |2*s*F*(M - t*C) - ρ*(F*C + J*(1/2))| * r ≤ 4*δ + 1/2 := by
  have ht0 : 0 ≤ t := by linarith only [ht]
  have hfr := mul_nonneg hf hr
  have hfr' : F*r ≤ 1/21 := by
    linarith only [hF, hδ, mul_le_mul_of_nonneg_left ht hfr]
  have hδ0 := (mul_nonneg hfr ht0).trans hF
  have sub (a : ℝ) (ha : a ∈ Icc 0 7) : |a - t*C| ≤ 2*t := by
    rw [abs_le]
    constructor
    · linarith only [ha.1, mul_le_mul_of_nonneg_left hC.2 ht0]
    · linarith only [ha.2, ht, mul_nonneg ht0 hC.1]
  have hc : 0 ≤ F*C + J*(1/2) :=
    add_nonneg (mul_nonneg hf hC.1) (mul_nonneg hj (by norm_num))
  have hc' : (F*C + J*(1/2))*r ≤ 2/3 := by
    linarith only [hJ, mul_le_mul hfr' hC.2 hC.1 (by norm_num)]
  have hc'' : ρ*(F*C + J*(1/2))*r ≤ 1/2 := by
    linarith only [mul_le_mul hρ.2 hc' (mul_nonneg hc hr) (by norm_num)]
  refine ⟨mul_nonneg (by positivity) hθ.1, ?_, ?_, ?_⟩
  · linarith only [hδ0, mul_le_mul hfr' hθ.2 hθ.1 (by norm_num)]
  · refine (mul_le_mul_of_nonneg_right (abs_sub _ _) hr).trans ?_
    rw [abs_mul, abs_of_nonneg (by positivity : 0 ≤ 2*F),
      abs_of_nonneg (by positivity : 0 ≤ J*(1/2))]
    linarith only [mul_le_mul_of_nonneg_left (sub L hL) hfr, hF, hJ]
  · refine (mul_le_mul_of_nonneg_right (abs_sub _ _) hr).trans ?_
    rw [abs_mul, abs_of_nonneg (mul_nonneg (mul_nonneg (by norm_num) hs.1) hf),
      abs_of_nonneg (mul_nonneg hρ.1 hc)]
    have he := mul_le_mul hs.2 (sub M hM) (abs_nonneg _) zero_le_one
    linarith only [mul_le_mul_of_nonneg_left he hfr, hF, hc'']

private theorem weighted_factors {A B t y : ℝ} (ht : 0 < t)
    (hA : 0 < A) (hB : A ≤ B) (hy : y*t ≤ 1) :
    let d := (1/A)*(1/B)
    let F := exp (-t)*d*d
    let J := (sliceJet t + 2*y*exp (-t)*(1/3))*(1/A)*(1/A)*(1/A)*(1/A)
    let r := (t * A^2)^2
    F*r*t ≤ exp (-t)*t^3 ∧ J*r ≤ 1 := by
  intro d F J r
  have hB0 := hA.trans_le hB
  constructor
  · calc
      F*r*t = exp (-t)*t^3*(A/B)^2 := by dsimp only [F, d, r]; field_simp
      _ ≤ exp (-t)*t^3 := mul_le_of_le_one_right (by positivity)
        (pow_le_one₀ (by positivity) ((div_le_one hB0).2 hB))
  · calc
      J*r = 1 - (1+t)*exp (-t) + 2*(y*t)*t*exp (-t)*(1/3) := by
        dsimp only [J, r]
        rw [sliceJet_eq ht.ne']
        field_simp
      _ ≤ 1 := by
        linarith only [mul_le_mul_of_nonneg_right hy (by positivity : 0 ≤ t*exp (-t)),
          exp_pos (-t), mul_pos ht (exp_pos (-t))]

variable {P : SliceParam} {u t : ℝ}

private theorem values_bound (h : P.Good) (hu : u ∈ Icc 0 0.098) (ht : 7 ≤ t)
    {δ K : ℝ} (he : exp (-t)*t^3 ≤ δ) (hδ : δ ≤ 1/3) (hk : 4*δ + 1/2 ≤ K) :
    0 ≤ (P.values u t).density ∧ (P.values u t).density * (P.level t)^2 ≤ K ∧
    |(P.values u t).first| * (P.level t)^2 ≤ K ∧
    |(P.values u t).second| * (P.level t)^2 ≤ K := by
  let a := (P.a : ℝ)
  let b := (P.b : ℝ)
  let A := a + b*t
  let B := a + 3*b*t
  have ha : 0 < a := h.a_pos
  have hb : 0 < b := h.b_pos
  have ht0 : 0 < t := by linarith only [ht]
  have hbt := mul_le_mul_of_nonneg_left ht hb.le
  have hA : 1 ≤ A := by
    have ha' := Rat.cast_le (K := ℝ) |>.mpr h.1
    have hb' := Rat.cast_le (K := ℝ) |>.mpr h.2.2.1
    norm_num at ha' hb'
    dsimp only [A, a, b]
    dsimp only [b] at hbt
    linarith only [ha', hb', hbt]
  have hAB : A ≤ B := by dsimp only [A, B]; linarith only [mul_pos hb ht0]
  have hA0 := zero_lt_one.trans_le hA
  have hB0 := hA0.trans_le hAB
  have hd : (1/A)*(1/B) ∈ Icc (0 : ℝ) 1 :=
    ⟨by positivity, (mul_le_of_le_one_left (by positivity : 0 ≤ 1/B)
      ((div_le_one hA0).2 hA)).trans ((div_le_one hB0).2 (hA.trans hAB))⟩
  have hR : B*(1/A) ∈ Icc (0 : ℝ) 3 := by
    refine ⟨by positivity, ?_⟩
    rw [mul_one_div, div_le_iff₀ hA0]
    dsimp only [A, B]
    linarith only [ha]
  have hx : b*(1/A) ∈ Icc (0 : ℝ) (1/5) := by
    refine ⟨by positivity, ?_⟩
    rw [mul_one_div, div_le_iff₀ hA0]
    dsimp only [A]
    linarith only [hbt, ha, hb]
  have hy : 3*b*(1/B) ∈ Icc (0 : ℝ) (1/5) := by
    refine ⟨by positivity, ?_⟩
    rw [mul_one_div, div_le_iff₀ hB0]
    dsimp only [B]
    linarith only [hbt, ha, hb]
  have hyt : 3*b*(1/B)*t ≤ 1 := by
    rw [mul_one_div, div_mul_eq_mul_div, div_le_one hB0]
    exact le_add_of_nonneg_left ha.le
  have hz : a*b*(1/A)*(1/A) ∈ Icc (0 : ℝ) 1 := by
    refine ⟨by positivity, ?_⟩
    have ha' : a*(1/A) ≤ 1 := by
      rw [mul_one_div, div_le_one hA0]
      exact le_add_of_nonneg_right (by positivity)
    linarith only [mul_le_mul ha' hx.2 hx.1 zero_le_one]
  have hρ : (P.rho : ℝ) ∈ Icc 0 0.51 := by
    have hρ' := Rat.cast_le (K := ℝ) |>.mpr h.2.2.2.2.2
    refine ⟨by exact_mod_cast h.2.2.2.2.1, ?_⟩
    norm_num at hρ' ⊢
    exact hρ'
  have hs : (1 : ℝ)/√2 ∈ Icc 0 1 :=
    ⟨by positivity, (div_le_one (by positivity)).2 (Real.one_le_sqrt.2 (by norm_num))⟩
  obtain ⟨hθ, hC, hL, hM⟩ := coefficients hu hd hR hx hy hz
  obtain ⟨hF, hJ⟩ := weighted_factors ht0 hA0 hAB hyt
  have hj := sliceJet_nonneg t
  obtain ⟨hn, h₁, h₂, h₃⟩ := column_bounds ht (sq_nonneg _) (by positivity) (hF.trans he)
    hδ (by positivity) hJ hθ hC hL hM hρ hs
  simpa only [values, formula, level, max_eq_left ht0.le, Rat.cast_div, Rat.cast_one,
    Rat.cast_ofNat, A, B, a, b] using
    And.intro hn (And.intro (h₁.trans hk) (And.intro (h₂.trans hk) (h₃.trans hk)))

/-- Uniform inverse-square bounds on all unbounded radial cells. -/
theorem Good.values_seven (h : P.Good) (hu : u ∈ Icc 0 0.098) (ht : 7 ≤ t) :
    0 ≤ (P.values u t).density ∧ (P.values u t).density * (P.level t)^2 ≤ 2 ∧
    |(P.values u t).first| * (P.level t)^2 ≤ 2 ∧
    |(P.values u t).second| * (P.level t)^2 ≤ 2 :=
  values_bound h hu ht (cubic_decay_seven ht) le_rfl (by norm_num)

/-- A smaller constant beyond the final radial cutoff. -/
theorem Good.values_large (h : P.Good) (hu : u ∈ Icc 0 0.098) (ht : 24 ≤ t) :
    0 ≤ (P.values u t).density ∧ (P.values u t).density * (P.level t)^2 ≤ 3/4 ∧
    |(P.values u t).first| * (P.level t)^2 ≤ 3/4 ∧
    |(P.values u t).second| * (P.level t)^2 ≤ 3/4 :=
  values_bound h hu (by linarith only [ht]) (cubic_decay_large ht) (by norm_num) (by norm_num)

end Grothe.LowerAnalytic.HalfTilt.SliceParam
