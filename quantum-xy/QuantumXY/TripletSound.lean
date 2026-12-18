import QuantumXY.TripletPay

/-! The three inequalities at the corners of the (z, singlet) triangle
combine the two triplet projections into a bound for one physical edge. -/
noncomputable section
namespace QuantumXY.Refined.Cert

private lemma triangle_sum {b f r a j d w s h x z : ℝ} (hz : 0 ≤ z) (hz1 : z ≤ 1)
    (hx : 2*x ≤ 1+z) (hb : 0 ≤ b+j)
    (h0 : b/2 + f+r ≤ w+h) (h1 : d+f ≤ w+a+j) (h2 : d+f+b ≤ w+s+a) :
    d*z + f + b*x + r*(1-z) ≤
      w + h*(1-z) + s*singlet x z + a*z + j*((1+z-2*x)/2) := by
  obtain ⟨hl,hu,he⟩ := singlet_bounds hx
  rw [max_eq_left hz] at hu
  linarith only [mul_le_mul_of_nonneg_left h0 (sub_nonneg.mpr hz1),
    mul_le_mul_of_nonneg_left h1 (sub_nonneg.mpr hu), mul_le_mul_of_nonneg_left h2 hl,
    mul_le_mul_of_nonneg_left he hb]

private lemma scaled {n m : ℕ} (h : n ≤ m) : val3 n ≤ val3 m :=
  div_le_div_of_nonneg_right (by exact_mod_cast h) (by norm_num)

private lemma vadd (n m : ℕ) : val3 (n+m) = val3 n + val3 m := by
  unfold val3
  rw [Nat.cast_add, add_div]

private lemma vdouble (n : ℕ) : val3 (2*n) = 2*val3 n := by
  rw [two_mul, vadd, two_mul]

private lemma vunit (n : ℕ) : val3 (n*U) = val2 n := by
  simp only [val3, val2, Nat.cast_mul, U]
  push_cast
  ring

theorem triplet_sound {b g : Tile} {D W S Z : ℕ} {y v q r x z V Y : ℝ}
    (hb : Fits b y q) (hg : Fits g v r) (hz : 0 ≤ z) (hz1 : z ≤ 1)
    (hx : 2*x ≤ 1+z) (hv : Project y q x z V) (hu : Project v r x z Y)
    (h : clearsBox b g D W S Z = true) :
    val2 D*z ≤ scale y*V + scale v*Y + val2 Z*(1-z) + val2 W + val2 S*singlet x z +
      (price y (val b.a) - price y q + (price v (val g.a) - price v r))*z := by
  simp only [clearsBox, Bool.and_eq_true, decide_eq_true_eq, Nat.add_eq, Nat.mul_eq] at h
  obtain ⟨⟨⟨⟨⟨hl,hk⟩,hm⟩,ha⟩,hc⟩,hd⟩ := h
  obtain ⟨bl,bu,hb'⟩ := hb.project hl hz hz1 hx hv
  obtain ⟨gl,gu,hg'⟩ := hg.project hk hz hz1 hx hu
  have hh := scaled hm
  have h0 := scaled ha
  have h1 := scaled hc
  have h2 := scaled hd
  simp only [vadd, vdouble, vunit, show ∀ n m, val2 (n+m) = val2 n + val2 m from
    fun n m => by unfold val2; rw [Nat.cast_add,add_div]] at hh h0 h1 h2
  have htri := triangle_sum
    (b := b.bill q + g.bill r) (f := val3 b.cost + val3 g.cost)
    (r := val3 b.risk + val3 g.risk)
    (a := val3 b.pos + val3 g.pos - val3 b.neg - val3 g.neg)
    (j := b.projected y q + g.projected v r)
    (d := val2 D - (price y (val b.a) - price y q + (price v (val g.a) - price v r)))
    (w := val2 W) (s := val2 S) (h := val2 Z)
    hz hz1 hx (by linarith only [bl,gl,hh,hb.bonus_le,hg.bonus_le])
      (by linarith only [bu,gu,h0]) (by linarith only [h1,hb.capBonus_le,hg.capBonus_le])
      (by linarith only [bu,gu,h2,hb.price_mono,hg.price_mono])
  unfold ProjectRow at hb' hg'
  linarith only [htri,hb',hg']

end QuantumXY.Refined.Cert
