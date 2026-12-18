import QuantumXY.Menu

/-! Three physical profiles with the same one-site expectations. -/
noncomputable section
namespace QuantumXY.Refined

def mixRate (k : Fin 270) (b : ℝ) : ℝ := (1-lossK k) * (1+b^2)/(1-b^2)
def mixGain (k : Fin 270) (b D : ℝ) : ℝ :=
  mixRate k b*(2*b/(1+b^2))*|D|+(1-mixRate k b)*(2-D)
def tentGain (k : Fin 270) (D : ℝ) : ℝ :=
  max (boostK k*|D|) (max (mixGain k ((k.val:ℝ)/2000) D) (mixGain k 0 D))

lemma menu_bounds (k : Fin 270) :
    0 ≤ (k.val:ℝ)/1000 ∧ (k.val:ℝ)/1000 ≤ 269/1000 := by
  have hh : (k.val:ℝ) ≤ 269 := by exact_mod_cast Nat.le_of_lt_succ k.isLt
  constructor <;> [positivity; linarith]

private lemma retention (k : Fin 270) :
    1-lossK k = (1-((k.val:ℝ)/1000)^2)/(1+((k.val:ℝ)/1000)^2) := by
  unfold lossK
  field_simp
  ring

lemma mixRate_bounds (k : Fin 270) {b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ (k.val:ℝ)/1000) :
    0 ≤ mixRate k b ∧ mixRate k b ≤ 1 := by
  obtain ⟨hl,hu⟩ := menu_bounds k
  have hm := pow_le_pow_left₀ hb hb' 2
  have hd : 0 < 1-((k.val:ℝ)/1000)^2 := by nlinarith
  have hn : 0 < 1-b^2 := by linarith
  rw [mixRate, retention, div_mul_eq_mul_div]
  refine ⟨by positivity, ?_⟩
  rw [div_le_iff₀ hn, div_le_iff₀ (by positivity)]
  linarith

lemma mixRate_self (k : Fin 270) : mixRate k ((k.val:ℝ)/1000) = 1 := by
  obtain ⟨hl,hu⟩ := menu_bounds k
  have hd : 0 < 1-((k.val:ℝ)/1000)^2 := by nlinarith
  rw [mixRate, retention, div_mul_cancel₀ _ (by positivity), div_self hd.ne']

lemma mixGain_self (k : Fin 270) (D : ℝ) :
    mixGain k ((k.val:ℝ)/1000) D = boostK k*|D| := by
  rw [mixGain, mixRate_self, one_mul, sub_self, zero_mul, add_zero, boostK]
  congr 1
  field_simp
  ring

private lemma mixGain_lipschitz (k : Fin 270) {b : ℝ} (hb : 0 ≤ b)
    (hb' : b ≤ (k.val:ℝ)/1000) (x y : ℝ) :
    |mixGain k b x - mixGain k b y| ≤ |x-y| := by
  obtain ⟨hr,hs⟩ := mixRate_bounds k hb hb'
  have hc : 2*b/(1+b^2) ≤ 1 := (div_le_iff₀ (by positivity)).mpr (by nlinarith [sq_nonneg (1-b)])
  rw [show mixGain k b x - mixGain k b y =
      mixRate k b * (2*b/(1+b^2))*(|x|-|y|) - (1-mixRate k b)*(x-y) by unfold mixGain; ring]
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_mul (1-mixRate k b), abs_of_nonneg (sub_nonneg.mpr hs),
    abs_of_nonneg (by positivity : 0 ≤ mixRate k b * (2*b/(1+b^2)))]
  have he := mul_le_mul (mul_le_of_le_one_right hr hc) (abs_abs_sub_abs_le_abs_sub x y)
    (by positivity) hr
  linarith

theorem tentGain_lipschitz (k : Fin 270) (x y : ℝ) : |tentGain k x - tentGain k y| ≤ |x-y| := by
  have one (x y : ℝ) : tentGain k x ≤ tentGain k y + |x-y| := by
    have row {b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ (k.val:ℝ)/1000) :
        mixGain k b x ≤ mixGain k b y + |x-y| := by
      linarith only [(abs_le.mp (mixGain_lipschitz k hb hb' x y)).2]
    have hm := (menu_bounds k).1
    unfold tentGain
    rw [← mixGain_self, ← mixGain_self, ← max_add_add_right, ← max_add_add_right]
    exact max_le_max (row hm le_rfl) (max_le_max (row (by positivity) (by linarith))
      (row le_rfl hm))
  have h := one y x
  rw [abs_sub_comm y x] at h
  exact abs_le.mpr ⟨by linarith, by linarith [one x y]⟩

theorem tentGain_bounds (k : Fin 270) {d : ℝ} (hd : |d| ≤ 1) :
    0 ≤ tentGain k d ∧ tentGain k d ≤ 1 := by
  obtain ⟨hl,hu⟩ := boostK_bounds k
  have hn := (menu_bounds k).1
  have hm := (menu_bounds k).2
  have row {b : ℝ} (hb : 0 ≤ b) (hb' : b ≤ (k.val:ℝ)/2000) : mixGain k b d ≤ 1 := by
    obtain ⟨hr,hs⟩ := mixRate_bounds k hb (by linarith)
    have ht : 1-lossK k ≤ mixRate k b := by
      have hh := (lossK_bounds k).2
      unfold δ at hh
      rw [mixRate, le_div_iff₀ (by nlinarith : 0 < 1-b^2)]
      nlinarith [mul_nonneg (show 0 ≤ 1-lossK k by linarith) (sq_nonneg b)]
    have hi : 2*b/(1+b^2) ≤ 3/10 :=
      (div_le_iff₀ (by positivity)).mpr (by nlinarith)
    have hj := mul_le_mul ((mul_le_of_le_one_left (by positivity : 0 ≤ 2*b/(1+b^2)) hs).trans hi)
      hd (abs_nonneg d) (show (0:ℝ) ≤ 3/10 by norm_num)
    have he := mul_le_mul_of_nonneg_left (show 2-d ≤ 3 by linarith only [(abs_le.mp hd).1])
      (sub_nonneg.mpr hs)
    have hh := (lossK_bounds k).2
    unfold δ at hh
    unfold mixGain
    linarith only [hj,he,ht,hh]
  exact ⟨le_max_of_le_left (mul_nonneg hl (abs_nonneg _)),
    max_le ((mul_le_of_le_one_left (abs_nonneg d) hu).trans hd)
      (max_le (row (by positivity) le_rfl) (row le_rfl (by positivity)))⟩

lemma tentGain_cont (k : Fin 270) : Continuous (tentGain k) := by
  unfold tentGain mixGain
  fun_prop

end QuantumXY.Refined
