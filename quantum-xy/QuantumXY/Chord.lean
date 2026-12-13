import QuantumXY.Primal

/-! A rational unit vector from a near-unit row. Reflect the opposite
coordinate pole about the orthogonal complement of the chord. The pole
is chosen from the sign of the approximate row itself. -/
noncomputable section
namespace QuantumXY.Chord
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℝ H]

def restore (b y : H) := (2 * inner ℝ (y+b) b / ‖y+b‖^2) • (y+b) - b

lemma length {b y : H} (hb : ‖b‖ = 1) (hs : 0 ≤ inner ℝ y b) : 1 ≤ ‖y+b‖ := by
  have he := norm_add_sq_real y b
  rw [hb] at he
  nlinarith [norm_nonneg (y+b),sq_nonneg ‖y‖]

theorem unit {b y : H} (hb : ‖b‖ = 1) (hs : 0 ≤ inner ℝ y b) :
    ‖restore b y‖ = 1 := by
  have hn : 0 < ‖y+b‖ := by linarith [length hb hs]
  have he : ‖restore b y‖ ^ 2 = 1 := by
    unfold restore
    rw [norm_sub_sq_real,norm_smul,Real.norm_eq_abs,mul_pow,sq_abs,
      real_inner_smul_left,hb]
    field_simp
    ring
  nlinarith [norm_nonneg (restore b y)]

theorem repair {b y : H} (hb : ‖b‖ = 1) (hs : 0 ≤ inner ℝ y b) :
    ‖restore b y - y‖ ≤ |1-‖y‖^2| := by
  have hn := length hb hs
  have hp : 0 < ‖y+b‖ := by linarith
  have he : restore b y - y = ((1-‖y‖^2)/‖y+b‖^2) • (y+b) := by
    have hh : 2 * inner ℝ (y+b) b / ‖y+b‖^2 = (1-‖y‖^2)/‖y+b‖^2 + 1 := by
      field_simp
      rw [inner_add_left,real_inner_self_eq_norm_sq,norm_add_sq_real,hb]
      ring
    rw [restore,hh,add_smul,one_smul]
    abel
  rw [he,norm_smul,Real.norm_eq_abs,abs_div,abs_of_pos (pow_pos hp _)]
  field_simp
  nlinarith [abs_nonneg (1-‖y‖^2)]

theorem stable {b y x : H} (hb : ‖b‖ = 1) (hs : 0 ≤ inner ℝ y b) (hx : ‖x‖ = 1)
    {δ : ℝ} (hd : ‖y-x‖ ≤ δ) (hu : δ ≤ 1) : ‖restore b y - x‖ ≤ 4*δ := by
  have hl := (abs_norm_sub_norm_le y x).trans hd
  rw [hx] at hl
  have he : |1-‖y‖^2| ≤ 3*δ := by
    rw [show 1-‖y‖^2 = -(‖y‖-1)*(‖y‖+1) by ring,abs_mul,abs_neg,
      abs_of_nonneg (by positivity : 0 ≤ ‖y‖+1),mul_comm 3]
    exact mul_le_mul hl (by linarith [(abs_le.mp hl).2]) (by positivity) (by linarith [norm_nonneg (y-x)])
  exact (norm_sub_le_norm_sub_add_norm_sub _ y _).trans
    ((add_le_add ((repair hb hs).trans he) hd).trans (by linarith))

end QuantumXY.Chord
