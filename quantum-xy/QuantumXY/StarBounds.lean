import QuantumXY.Deficit
import QuantumXY.CertBase

/-! Integer enclosures for one endpoint of an edge. On [l,h] the three
Bernstein coefficients of each quadratic are its symmetric polar form
at (l,l), (l,h) and (h,h). All rounding is postponed until division. -/
namespace QuantumXY.Refined.Cert

private def pNum (a b : ℕ) : ℕ :=
  64555*U*U + 39610*U*(a+b) + 794665*a*b

private def bNum (a : ℕ) : ℕ := 380220*U + 1940220*a

private def ratioAt (a b : ℕ) : ℕ := bNum a * bNum b / (4*pNum a b)
private def centerAt (a b : ℕ) : ℕ := 4*pNum a b / (bNum a + bNum b)

private def hiK (l h : ℕ) : ℕ :=
  min 780000 (max 250000 (1 + max (ratioAt l l) (max (ratioAt l h) (ratioAt h h)) - 780000))

private def loK (l h : ℕ) : ℕ :=
  max 250000 (min (ratioAt l l) (min (ratioAt l h) (ratioAt h h)) - 780000)

def upper (l h : ℕ) : ℕ := 1 + 2 * hiK l h * U / (U+l)
def lower (l h : ℕ) : ℕ := 4 * loK l h * U / (U+h)
def mid (l h : ℕ) : ℕ :=
  min (bNum l / 2060000) (min (centerAt l l) (min (centerAt l h) (centerAt h h)))

-- Adding one to both numerator and denominator is safe since q ≤ 1.
-- This includes the singular endpoint y = t = 1.
private def den (a b t : ℕ) : ℕ := 2*U*U + (a+b)*U + 1 - (a+b)*t
private def capAt (a b t : ℕ) : ℕ :=
  1 + U * (U*U + 40*U + 1 - a*b) / den a b t

def cap (l h t : ℕ) : ℕ :=
  min (1+(U+h)/2) (max (capAt l l t) (max (capAt l h t) (capAt h h t)))

noncomputable section

private lemma floor_bound {x n d : ℕ} (h : x ≤ n/d) :
    val x * (d : ℝ) * 1000000 ≤ (n : ℝ) := by
  have hn := (Nat.mul_le_mul_right d h).trans (Nat.div_mul_le_self n d)
  rw [val_eq]
  have hc : (x : ℝ) * d ≤ (n : ℝ) := by exact_mod_cast hn
  linarith only [hc]

private lemma ceil_bound {x n d : ℕ} (hd : 0 < d) (h : 1 + n/d ≤ x) :
    (n : ℝ) ≤ val x * (d : ℝ) * 1000000 := by
  have hn : n ≤ x*d := by
    have hu := Nat.mul_le_mul_right d h
    rw [add_mul, one_mul, mul_comm (n/d) d] at hu
    have hm := Nat.mod_lt n hd
    have ht := Nat.div_add_mod n d
    omega
  rw [val_eq]
  have hc : (n : ℝ) ≤ (x : ℝ) * d := by exact_mod_cast hn
  linarith only [hc]

private lemma affine_in (f : ℝ → ℝ)
    (aff : ∀ a b t, f ((1-t)*a+t*b) = (1-t)*f a+t*f b)
    {l h y : ℝ} (hl : l ≤ y) (hh : y ≤ h) (u : 0 ≤ f l) (v : 0 ≤ f h) :
    0 ≤ f y := by
  rcases hl.eq_or_lt with rfl | hs
  · exact u
  have hd := sub_pos.mpr (hs.trans_le hh)
  let t := (y-l)/(h-l)
  have ht : 0 ≤ t := div_nonneg (sub_nonneg.mpr hl) hd.le
  have ht' : t ≤ 1 := (div_le_iff₀ hd).mpr (by linarith)
  have he : (1-t)*l + t*h = y := by unfold t; field_simp; ring
  rw [← he, aff]
  exact add_nonneg (mul_nonneg (sub_nonneg.mpr ht') u) (mul_nonneg ht v)

private lemma quadratic_in (f : ℝ → ℝ → ℝ) (sym : ∀ a b, f a b = f b a)
    (aff : ∀ a b t z, f ((1-t)*a+t*b) z = (1-t)*f a z+t*f b z)
    {l h y : ℝ} (hl : l ≤ y) (hh : y ≤ h)
    (u : 0 ≤ f l l) (v : 0 ≤ f l h) (w : 0 ≤ f h h) : 0 ≤ f y y := by
  have mid' := v
  rw [sym] at mid'
  exact affine_in (fun a ↦ f a y) (fun a b t ↦ aff a b t y) hl hh
    ((sym y l) ▸ affine_in (fun a ↦ f a l) (fun a b t ↦ aff a b t l) hl hh u mid')
    ((sym y h) ▸ affine_in (fun a ↦ f a h) (fun a b t ↦ aff a b t h) hl hh v w)

private def polar (a b : ℝ) : ℝ :=
  (64555 + 39610*(a+b) + 794665*a*b) / 1000000

private lemma polar_diag (y : ℝ) : polar y y = P y := by
  unfold polar P c α γ L
  ring

private lemma p_cast (a b : ℕ) :
    (pNum a b : ℝ) = polar (val a) (val b) * 10^18 := by
  unfold pNum polar
  simp only [val_eq, U]
  push_cast
  ring

private lemma b_cast (a : ℕ) : (bNum a : ℝ) = B (val a) * 10^12 := by
  unfold bNum B c γ L
  simp only [val_eq, U]
  push_cast
  ring

private lemma ratio_lower {a b k : ℕ} (h : k ≤ ratioAt a b) :
    0 ≤ B (val a) * B (val b) - 4*polar (val a) (val b)*val k := by
  unfold ratioAt at h
  have hn := floor_bound h
  push_cast at hn
  rw [b_cast, b_cast, p_cast] at hn
  linarith only [hn]

private lemma ratio_upper {a b k : ℕ} (h : ratioAt a b ≤ k) :
    0 ≤ 4*polar (val a) (val b)*val (1+k) - B (val a) * B (val b) := by
  have hp : 0 < 4*pNum a b := by unfold pNum U; positivity
  unfold ratioAt at h
  have hn := ceil_bound hp (Nat.add_le_add_left h 1)
  push_cast at hn
  rw [b_cast, b_cast, p_cast] at hn
  linarith only [hn]

private lemma mid_lower {a b k : ℕ} (h : k ≤ centerAt a b) :
    0 ≤ 4*polar (val a) (val b) - (B (val a) + B (val b))*val k := by
  unfold centerAt at h
  have hn := floor_bound h
  push_cast at hn
  rw [b_cast, b_cast, p_cast] at hn
  linarith only [hn]

private lemma low_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (loK l h) ≤ K y := by
  let k := min (ratioAt l l) (min (ratioAt l h) (ratioAt h h))
  have hs : 0 ≤ B y * B y - 4*polar y y*val k := by
    refine quadratic_in (fun a b ↦ B a * B b - 4*polar a b*val k) ?_ ?_ hl hh
      (ratio_lower (min_le_left _ _))
      (ratio_lower ((min_le_right _ _).trans (min_le_left _ _)))
      (ratio_lower ((min_le_right _ _).trans (min_le_right _ _)))
    · intro a b; unfold polar; ring
    · intro a b t z; unfold polar B; ring
  rw [polar_diag] at hs
  have hp := P_pos y ((val_nonneg l).trans hl)
  have he : val k ≤ B y ^ 2 / (4*P y) :=
    (le_div_iff₀ (by positivity)).mpr (by linarith only [hs])
  have ha : val 250000 ≤ K y :=
    le_trans (by norm_num [val_eq] : val 250000 ≤ 1/4) (le_max_left _ _)
  change val (max 250000 (k - 780000)) ≤ K y
  rcases le_total (k - 780000) 250000 with h₁ | h₁
  · rw [max_eq_left h₁]; exact ha
  rw [max_eq_right h₁, val_eq, Nat.cast_sub (by omega : 780000 ≤ k)]
  refine le_trans ?_ (le_max_right _ _)
  rw [val_eq] at he
  unfold L
  push_cast
  linarith only [he]

private lemma high_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    K y ≤ val (hiK l h) := by
  let k := max (ratioAt l l) (max (ratioAt l h) (ratioAt h h))
  have hs : 0 ≤ 4*polar y y*val (1+k) - B y * B y := by
    refine quadratic_in (fun a b ↦ 4*polar a b*val (1+k) - B a * B b) ?_ ?_ hl hh
      (ratio_upper (le_max_left _ _))
      (ratio_upper ((le_max_left _ _).trans (le_max_right _ _)))
      (ratio_upper ((le_max_right _ _).trans (le_max_right _ _)))
    · intro a b; unfold polar; ring
    · intro a b t z; unfold polar B; ring
  rw [polar_diag] at hs
  have hy := (val_nonneg l).trans hl
  have hp := P_pos y hy
  have he : B y ^ 2 / (4*P y) ≤ val (1+k) :=
    (div_le_iff₀ (by positivity)).mpr (by linarith only [hs])
  let m := max 250000 (1 + k - 780000)
  change K y ≤ val (min 780000 m)
  rcases le_total 780000 m with h₁ | h₁
  · rw [min_eq_left h₁]
    exact (K_upper _ hy).trans (by norm_num [L, val_eq])
  rw [min_eq_right h₁]
  apply max_le
  · exact le_trans (by norm_num [val_eq] : 1/4 ≤ val 250000) (val_mono (le_max_left _ _))
  have hb : 1+k ≤ m + 780000 := by unfold m; omega
  have ht := he.trans (val_mono hb)
  rw [val_eq] at ht
  rw [val_eq]
  unfold L
  push_cast at ht
  linarith only [ht]

private lemma center_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (mid l h) ≤ center y := by
  have hy := (val_nonneg l).trans hl
  have hp := P_pos y hy
  have hb : 0 < B y := by unfold B c γ L; linarith
  have hk := K_pos y
  have hL : 0 < L := by norm_num [L]
  refine (le_div_iff₀ (by positivity : 0 < 2*(L+K y))).mpr ?_
  have hd : mid l h ≤ bNum l / 2060000 := min_le_left _ _
  have hm : mid l h ≤ min (centerAt l l) (min (centerAt l h) (centerAt h h)) :=
    min_le_right _ _
  unfold K
  rcases le_total (B y ^ 2 / (4*P y) - L) (1/4) with ht | ht
  · rw [max_eq_left ht]
    have hn := floor_bound hd
    rw [b_cast] at hn
    unfold B c γ L at hn ⊢
    push_cast at hn
    linarith only [hn, hl]
  rw [max_eq_right ht]
  have hs : 0 ≤ 4*polar y y - (B y + B y)*val (mid l h) := by
    refine quadratic_in (fun a b ↦ 4*polar a b - (B a + B b)*val (mid l h)) ?_ ?_ hl hh
      (mid_lower (hm.trans (min_le_left _ _)))
      (mid_lower ((hm.trans (min_le_right _ _)).trans (min_le_left _ _)))
      (mid_lower ((hm.trans (min_le_right _ _)).trans (min_le_right _ _)))
    · intro a b; unfold polar; ring
    · intro a b t z; unfold polar B; ring
  rw [polar_diag] at hs
  field_simp
  linarith only [hs, mul_nonneg hb.le hs]

private lemma cap_upper {a b k t : ℕ} (ha : a ≤ U) (hb : b ≤ U) (ht : t ≤ 2*U)
    (h : capAt a b t ≤ k) :
    0 ≤ (2 - (val a+val b)*(val t-1) + 1/10^12) * val k -
      (1 - val a*val b + 4/100000 + 1/10^12) := by
  have hn : a*b ≤ U*U + 40*U + 1 := by
    have := Nat.mul_le_mul ha hb
    omega
  have hd : (a+b)*t < 2*U*U + (a+b)*U + 1 := by
    have hs : a+b ≤ 2*U := by omega
    have hi := Nat.mul_le_mul_right U hs
    have hj := Nat.mul_le_mul_left (a+b) ht
    rw [show (a+b)*(2*U) = 2*((a+b)*U) by ring] at hj
    omega
  unfold capAt den at h
  have he := ceil_bound (Nat.sub_pos_of_lt hd) h
  rw [Nat.cast_mul, Nat.cast_sub hn, Nat.cast_sub hd.le] at he
  simp only [U, val_eq] at he ⊢
  push_cast at he
  linarith only [he]

private lemma cap_bound {l h t : ℕ} {y q : ℝ} (hl : val l ≤ y) (hh : y ≤ val h)
    (hh' : h ≤ U) (ht : t ≤ 2*U) (hb : 2*q ≤ 1+y)
    (hc : 2*q*(1-y*(val t - 1)) ≤ 1-y^2 + 4/100000) :
    q ≤ val (cap l h t) := by
  have hy := (val_nonneg l).trans hl
  have h₁ := hh.trans ((val_mono hh').trans val_one.le)
  have hl' : l ≤ U := by
    have hu := hl.trans h₁
    rw [val_eq] at hu
    have hv : (l : ℝ) ≤ 1000000 := by linarith only [hu]
    unfold U
    exact_mod_cast hv
  let k := max (capAt l l t) (max (capAt l h t) (capAt h h t))
  unfold cap
  rcases le_total (1 + (U+h)/2) k with h₂ | h₂
  · rw [min_eq_left h₂]
    have hn := ceil_bound (n := U+h) (by norm_num : 0 < 2) (le_refl _)
    simp only [U] at hn ⊢
    rw [val_eq] at hh
    push_cast at hn
    linarith only [hn, hh, hb]
  rw [min_eq_right h₂]
  have hs : 0 ≤ (2 - (y+y)*(val t-1) + 1/10^12) * val k -
      (1-y*y+4/100000+1/10^12) := by
    refine quadratic_in (fun a b ↦ (2 - (a+b)*(val t-1) + 1/10^12) * val k -
      (1-a*b+4/100000+1/10^12)) ?_ ?_ hl hh
      (cap_upper hl' hl' ht (le_max_left _ _))
      (cap_upper hl' hh' ht ((le_max_left _ _).trans (le_max_right _ _)))
      (cap_upper hh' hh' ht ((le_max_right _ _).trans (le_max_right _ _)))
    · intro a b; ring
    · intro a b r z; ring
  have ht' : val t ≤ 2 := (val_mono ht).trans (by norm_num [val_eq, U])
  have hd : 0 < 2 - (y+y)*(val t-1) + 1/10^12 := by
    linarith only [mul_le_mul_of_nonneg_left ht' hy, h₁]
  apply le_of_mul_le_mul_left _ hd
  linarith only [hs,hc,hb,h₁]

/-- Every dual endpoint in the closed interval satisfies the four one-sided
bounds. The last bound allows the triangle error of the finite algorithm. -/
theorem star_bounds {l h t : ℕ} {y q : ℝ} (hl : val l ≤ y) (hh : y ≤ val h)
    (hh' : h ≤ U) (ht : t ≤ 2*U) (_hq : 0 ≤ q) (hb : 2*q ≤ 1+y)
    (hc : 2*q*(1-y*(val t - 1)) ≤ 1-y^2 + 4/100000) :
    2*K y/(1+y) ≤ val (upper l h) ∧ val (lower l h) ≤ scale y ∧
    val (mid l h) ≤ center y ∧ q ≤ val (cap l h t) := by
  have hy := (val_nonneg l).trans hl
  refine ⟨(div_le_iff₀ (by positivity)).mpr ?_, (le_div_iff₀ (by positivity)).mpr ?_,
    center_bound hl hh, cap_bound hl hh hh' ht hb hc⟩
  · have hn := ceil_bound (x := upper l h) (n := 2*hiK l h*U)
      (by unfold U; positivity : 0 < U+l) (le_refl _)
    have hm := mul_le_mul_of_nonneg_left hl (val_nonneg (upper l h))
    have hu := high_bound hl hh
    simp only [val_eq, U] at hn hm hu ⊢
    push_cast at hn
    linarith only [hn, hm, hu]
  · have hn := floor_bound (x := lower l h) (n := 4*loK l h*U) (d := U+h) (le_refl _)
    have hm := mul_le_mul_of_nonneg_left hh (val_nonneg (lower l h))
    have hu := low_bound hl hh
    simp only [val_eq, U] at hn hm hu ⊢
    push_cast at hn
    linarith only [hn, hm, hu]

end
end QuantumXY.Refined.Cert
