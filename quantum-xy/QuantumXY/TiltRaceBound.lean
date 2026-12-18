import QuantumXY.TiltedPacking
import QuantumXY.CertBase

/-! A lower bound in millionths for the tilted clock marginal. Increasing the
two transition probabilities and decreasing the row weights can only improve
the marginal as long as each individual clock fits inside its row. -/
namespace QuantumXY.Refined.Cert

/-- The upper endpoint i bounds 1+t. The lower endpoints j and k bound the
dual variables, with a row tolerance of 10⁻⁵, and u and w bound the two
transition probabilities from below. -/
def tiltLo (i j k u w : ℕ) : ℕ :=
  let n := (5*U-2*i)*u*w
  n*U / (((3*U+20-2*j)*w+(3*U+20-2*k)*u)*U-n)

private lemma ratio_mono {x y z X Y Z q r u w : ℝ}
    (hx : 0 ≤ X) (xle : X ≤ x) (hy : 0 < y) (yle : y ≤ Y) (hz : 0 < z) (zle : z ≤ Z)
    (hu : 0 < u) (ule : u ≤ q) (hw : 0 < w) (wle : w ≤ r) (hq : q*x ≤ y) (hr : r*x ≤ z) :
    0 < Y*w+Z*u-X*u*w ∧ X*u*w/(Y*w+Z*u-X*u*w) ≤ x*q*r/(y*r+z*q-x*q*r) := by
  have hp := hw.trans_le wle
  have hq' := hu.trans_le ule
  have hXq := mul_le_mul ule xle hx hq'.le
  have hXr := mul_le_mul wle xle hx hp.le
  have hd : 0 < Y*w+Z*u-X*u*w := by
    linarith only [mul_le_mul_of_nonneg_right (hXq.trans (hq.trans yle)) hw.le,
      mul_pos (hz.trans_le zle) hu]
  have hd' : 0 < y*r+z*q-x*q*r := by
    linarith only [mul_le_mul_of_nonneg_right hr hq'.le, mul_pos hy hp]
  refine ⟨hd, (div_le_div_iff₀ hd hd').mpr ?_⟩
  have ha := mul_le_mul hXq yle hy.le (mul_nonneg hq'.le (hx.trans xle))
  have hb := mul_le_mul hXr zle hz.le (mul_nonneg hp.le (hx.trans xle))
  linarith only [mul_le_mul_of_nonneg_right ha (mul_nonneg hw.le hp.le),
    mul_le_mul_of_nonneg_right hb (mul_nonneg hu.le hq'.le)]

private lemma floor_ratio (X Y Z u w : ℕ)
    (hd : 0 < val Y*val w+val Z*val u-val X*val u*val w) :
    val (X*u*w*U / ((Y*w+Z*u)*U-X*u*w)) ≤
      val X*val u*val w/(val Y*val w+val Z*val u-val X*val u*val w) := by
  apply (le_div_iff₀ hd).mpr
  simp only [val_eq] at hd ⊢
  have hnat : X*u*w ≤ (Y*w+Z*u)*U := by
    have h : (X:ℝ)*u*w ≤ ((Y:ℝ)*w+Z*u)*(U:ℝ) := by
      norm_num [U]
      linarith only [hd]
    exact_mod_cast h
  have hm := Nat.div_mul_le_self (X*u*w*U) ((Y*w+Z*u)*U-X*u*w)
  have hc := (Nat.cast_le (α := ℝ)).mpr hm
  rw [Nat.cast_mul, Nat.cast_sub hnat] at hc
  simp only [Nat.cast_add, Nat.cast_mul, show (U:ℝ) = 1000000 by norm_num [U]] at hc
  linarith only [hc]

theorem tiltLo_le {i j k u w : ℕ} {t y v a b q r : ℝ}
    (ht : 1+t ≤ val i) (hy : val j ≤ y) (hv : val k ≤ v) (hu : val u ≤ q) (hw : val w ≤ r)
    (ha : y-1/100000 ≤ a) (hb : v-1/100000 ≤ b)
    (hi : i ≤ 2*U) (hj : j ≤ U) (hk : k ≤ U)
    (ha1 : a ≤ 1) (hb1 : b ≤ 1) (ht1 : t ≤ 1) (hq : 0 ≤ q) (hr : 0 ≤ r)
    (hqa : q*(3-2*t) ≤ 3-2*a) (hrb : r*(3-2*t) ≤ 3-2*b) :
    val (tiltLo i j k u w) ≤ tiltRace t a b q r := by
  have ha' : 0 < 3-2*a := by linarith only [ha1]
  have hb' : 0 < 3-2*b := by linarith only [hb1]
  unfold tiltLo tiltRace
  by_cases hn : (5*U-2*i)*u*w = 0
  · simp only [hn, zero_mul, Nat.zero_div, val_zero]
    apply div_nonneg (mul_nonneg (mul_nonneg (by linarith only [ht1]) hq) hr)
    linarith only [mul_le_mul_of_nonneg_right hqa hr, mul_nonneg hb'.le hq]
  have hu' : 0 < val u := by
    have : 0 < u := Nat.pos_of_ne_zero (fun e => hn (by simp [e]))
    rw [val_eq]
    positivity
  have hw' : 0 < val w := by
    have : 0 < w := Nat.pos_of_ne_zero (fun e => hn (by simp [e]))
    rw [val_eq]
    positivity
  have xeq : val (5*U-2*i) = 5-2*val i := by
    rw [val_eq, Nat.cast_sub (show 2*i ≤ 5*U by omega), val_eq]
    norm_num [U]
    ring
  have roweq (l : ℕ) (hl : l ≤ U) : val (3*U+20-2*l) = 3+2/100000-2*val l := by
    rw [val_eq, Nat.cast_sub (show 2*l ≤ 3*U+20 by omega), val_eq]
    norm_num [U]
    ring
  have hx : val (5*U-2*i) ≤ 3-2*t := by linarith only [ht, xeq]
  have hY : 3-2*a ≤ val (3*U+20-2*j) := by linarith only [hy, ha, roweq j hj]
  have hZ : 3-2*b ≤ val (3*U+20-2*k) := by linarith only [hv, hb, roweq k hk]
  have H := ratio_mono (val_nonneg _) hx ha' hY hb' hZ hu' hu hw' hw hqa hrb
  exact (floor_ratio _ _ _ _ _ H.1).trans H.2

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) {v : V → R}

/-- Each tilted incident clock has rate at most the total tilted rate of its row. -/
lemma tilt_row (hv : ∀ i, ‖v i‖ = 1) (i j : V) :
    G.q i j*(3-2*corr v i j) ≤ 3-2*G.localX v i := by
  have h : mean (G.q i) (fun k => 3-2*corr v i k) = 3-2*G.localX v i := by
    unfold Graph.localX
    rw [mean_sub, mean_const (G.row i), mean_mul]
  rw [← h]
  unfold mean
  refine Finset.single_le_sum (f := fun k => G.q i k*(3-2*corr v i k))
    (fun k _ => mul_nonneg (G.q0 i k) ?_) (Finset.mem_univ _)
  linarith only [(corr_bounds hv i k).2]

lemma tilt_row_lower (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) (i : V) :
    y i-G.err y v i ≤ G.localX v i := by
  have hh := abs_real_inner_le_norm (v i) (G.action y v i)
  rw [hv, one_mul, abs_le] at hh
  have h := hh.2
  unfold Graph.action at h
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hv, G.inner_nbr] at h
  unfold Graph.err Graph.action
  linarith only [h]

end QuantumXY.Refined.Cert
