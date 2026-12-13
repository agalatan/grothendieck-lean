import QuantumXY.Deficit

/-! Three comparisons certify an entire box. They suffice simultaneously
for every admissible spin state and for all the graph data in that box. -/
noncomputable section
namespace QuantumXY.Refined

/-- All quantities in this test are independent of the quantum state.
The last two tests cover the two choices in the inner maximum. -/
def Pass (D F A B W S : ℝ) : Prop :=
  B/2+F ≤ W ∧ D-A+F ≤ W ∧ D-A+F+B ≤ W+S

theorem leaf {y v q r W S f g D F A B w s : ℝ}
    (hd : price y q + price v r - 4*c ≤ D)
    (hf : f^2/(4*scale y)+g^2/(4*scale v) ≤ F)
    (ha : A ≤ f*center y+g*center v)
    (hb : q*f+r*g ≤ B)
    (hw : w ≤ W) (hs : s ≤ S) (check : Pass D F A B w s) :
    deficit y v q r W S f g = 0 := by
  obtain ⟨h₀,h₁,h₂⟩ := check
  unfold deficit
  apply max_eq_left
  rw [sub_nonpos, ← le_sub_iff_add_le, ← le_sub_iff_add_le, max_le_iff]
  unfold fee slope
  constructor
  · linarith only [hf,hb,hw,h₀]
  rw [← le_sub_iff_add_le',max_le_iff]
  constructor
  · linarith only [hd,hf,ha,hw,h₁]
  · linarith only [hd,hf,ha,hb,hw,hs,h₂]

/-- Passing rational bounds to the three tests. -/
theorem box {y v q r W S f g Q R W₀ S₀ a b l n x t D F A T : ℝ}
    (hy : 0 ≤ y) (hv : 0 ≤ v) (hq : 0 ≤ q) (hr : 0 ≤ r)
    (hf : 0 ≤ f) (hg : 0 ≤ g)
    (hQ : q ≤ Q) (hR : r ≤ R)
    (ha : 2*K y/(1+y) ≤ a) (hb : 2*K v/(1+v) ≤ b)
    (hl : 0 < l) (hl' : l ≤ scale y) (hn : 0 < n) (hn' : n ≤ scale v)
    (hx : x ≤ center y) (ht : t ≤ center v)
    (hw : W₀ ≤ W) (hs : S₀ ≤ S)
    (hd : a*Q+b*R-4*c ≤ D)
    (hc : f^2/(4*l)+g^2/(4*n) ≤ F) (hp : A ≤ x*f+t*g) (htop : Q*f+R*g ≤ T)
    (check : Pass D F A T W₀ S₀) :
    deficit y v q r W S f g = 0 := by
  apply leaf _ _ _ _ hw hs check
  · have hk := K_pos y
    have hk' := K_pos v
    unfold price
    exact (sub_le_sub (add_le_add
      (mul_le_mul ha hQ hq ((by positivity : 0 ≤ 2*K y/(1+y)).trans ha))
      (mul_le_mul hb hR hr ((by positivity : 0 ≤ 2*K v/(1+v)).trans hb))) le_rfl).trans hd
  · refine le_trans (add_le_add ?_ ?_) hc
    · exact div_le_div_of_nonneg_left (sq_nonneg f) (by positivity) (by linarith only [hl'])
    · exact div_le_div_of_nonneg_left (sq_nonneg g) (by positivity) (by linarith only [hn'])
  · linarith only [hp,mul_le_mul_of_nonneg_right hx hf,mul_le_mul_of_nonneg_right ht hg]
  · exact (add_le_add (mul_le_mul_of_nonneg_right hQ hf)
      (mul_le_mul_of_nonneg_right hR hg)).trans htop

end QuantumXY.Refined
