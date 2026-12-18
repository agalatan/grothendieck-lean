import QuantumXY.TentProfile
import QuantumXY.TentShape

/-! The two adjacent profile differences are scaled wedges. Their
integrated lower bounds give a common coefficient on the entire menu. -/
noncomputable section
namespace QuantumXY.Refined
open Gaussian

def width₀ (u : ℝ) : ℝ := 2*u/(2+u)
def width₁ (u : ℝ) : ℝ := 6*u/((1+u)*(2+u))
def height₀ (u : ℝ) : ℝ := 4*u^2*(1-u^2)/((1+u^2)*(4-u^2))
def height₁ (u : ℝ) : ℝ := 12*u^2/((1+u^2)*(4-u^2))

lemma windows {u : ℝ} (hl : 0 < u) (hu : u ≤ 269/1000) :
    0 < width₀ u ∧ width₀ u ≤ width₁ u ∧ width₁ u ≤ 3/5 ∧
    0 ≤ height₀ u ∧ 0 ≤ height₁ u := by
  have hn : 0 < 4-u^2 := by nlinarith
  have hm : 0 < 1-u^2 := by nlinarith
  unfold width₀ width₁ height₀ height₁
  refine ⟨by positivity, ?_, ?_, by positivity, by positivity⟩
  · field_simp
    linarith
  rw [div_le_iff₀ (by positivity)]
  nlinarith [sq_nonneg (u-269/1000)]

private lemma inc_low (k : Fin 270) (x : ℝ) {u : ℝ} (he : u = (k.val:ℝ)/1000)
    (hl : 0 < u) (hu : u ≤ 269/1000) :
    mixGain k 0 x - mixGain k ((k.val:ℝ)/2000) x =
      height₀ u * (1 - |x|/width₀ u + (|x|-x)/2) := by
  have hd : 0 < 4-u^2 := by nlinarith
  have hg : (k.val:ℝ)/2000 = u/2 := by linarith only [he]
  have hb : lossK k = 2*u^2/(1+u^2) := by rw [he,lossK]; field_simp; ring
  rw [hg]
  unfold mixGain mixRate height₀ width₀
  rw [hb, show 1 - (u/2)^2 = (4-u^2)/4 by ring]
  norm_num
  field_simp [hd.ne']
  ring

private lemma inc_high (k : Fin 270) (x : ℝ) {u : ℝ} (he : u = (k.val:ℝ)/1000)
    (hl : 0 < u) (hu : u ≤ 269/1000) :
    mixGain k ((k.val:ℝ)/2000) x - boostK k*|x| =
      height₁ u * (1 - |x|/width₁ u + (|x|-x)/2) := by
  have hd : 0 < 4-u^2 := by nlinarith
  have hg : (k.val:ℝ)/2000 = u/2 := by linarith only [he]
  have hb : lossK k = 2*u^2/(1+u^2) := by rw [he,lossK]; field_simp; ring
  have hc : boostK k = 2*u/(1+u^2) := by rw [he,boostK]; field_simp; ring
  rw [hg,hc]
  unfold mixGain mixRate height₁ width₁
  rw [hb, show 1 - (u/2)^2 = (4-u^2)/4 by ring]
  field_simp [hd.ne']
  ring

lemma wedges_le (k : Fin 270) (x : ℝ) {u : ℝ} (he : u = (k.val:ℝ)/1000)
    (hl : 0 < u) (hu : u ≤ 269/1000) :
    boostK k*|x| + height₁ u * wedge (width₁ u) x + height₀ u * wedge (width₀ u) x ≤
      tentGain k x := by
  obtain ⟨ha,hb,_,_,_⟩ := windows hl hu
  have hi := inc_low k x he hl hu
  have hj := inc_high k x he hl hu
  have hm := div_le_div_of_nonneg_left (abs_nonneg x) ha hb
  unfold wedge tentGain
  by_cases hs : 0 ≤ 1 - |x|/width₀ u + (|x|-x)/2
  · rw [max_eq_right (show 0 ≤ 1 - |x|/width₁ u + (|x|-x)/2 by linarith only [hs,hm]),
      max_eq_right hs]
    exact le_max_of_le_right (le_max_of_le_right (by linarith only [hi,hj]))
  rw [max_eq_left (not_le.mp hs).le,mul_zero,add_zero]
  rcases le_total 0 (1 - |x|/width₁ u + (|x|-x)/2) with h | h
  · rw [max_eq_right h]
    exact le_max_of_le_right (le_max_of_le_left (by linarith only [hj]))
  rw [max_eq_left h,mul_zero,add_zero]
  exact le_max_left _ _

private lemma polynomial {u : ℝ} (hl : 0 < u) (hu : u ≤ 269/1000) :
    11/5 * (4-u^2)*(2+u)^2*(1+u)^2 ≤
      (1+u^2)*((1-u^2)*2*(2+u+2*(2189/8000)*u)*(1+u)^2 +
        18*((2+u)*(1+u)+6*(2189/8000)*u)) := by
  have h2 := mul_le_mul_of_nonneg_left hu hl.le
  have h3 := mul_nonneg (sq_nonneg (u-269/1000))
    (show 0 ≤ u+2*(269/1000) by positivity)
  have h4 := mul_nonneg (sq_nonneg (u-269/1000))
    (show 0 ≤ u^2+2*(269/1000)*u+3*(269/1000)^2 by positivity)
  linarith only [hu,h2,h3,h4,show 0 ≤ u^5 by positivity,
    pow_le_pow_left₀ hl.le hu 6,pow_le_pow_left₀ hl.le hu 7]

lemma area (k : Fin 270) {u : ℝ} (he : u = (k.val:ℝ)/1000)
    (hl : 0 < u) (hu : u ≤ 269/1000) :
    boostK k * (7/10 * lossK k) ≤
      height₁ u * (width₁ u * (1 + 2189/8000*width₁ u)/Real.pi) +
      height₀ u * (width₀ u * (1 + 2189/8000*width₀ u)/Real.pi) := by
  have hd : 0 < 4-u^2 := by nlinarith
  have hb : lossK k = 2*u^2/(1+u^2) := by rw [he,lossK]; field_simp; ring
  have hc : boostK k = 2*u/(1+u^2) := by rw [he,boostK]; field_simp; ring
  rw [← mul_div_assoc, ← mul_div_assoc, ← add_div, le_div_iff₀ Real.pi_pos]
  rw [hb,hc]
  refine le_trans (mul_le_mul_of_nonneg_left
    (show Real.pi ≤ 22/7 by linarith [Real.pi_lt_d20]) (by positivity)) ?_
  unfold height₁ width₁ height₀ width₀
  field_simp
  linarith only [polynomial hl hu]

end QuantumXY.Refined
