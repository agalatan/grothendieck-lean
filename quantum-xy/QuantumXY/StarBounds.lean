import QuantumXY.Refined
import QuantumXY.CertBase

/-! Integer enclosures for one endpoint of an edge. On [l,h] quadratic polynomials
use their symmetric polar form at (l,l), (l,h), (h,h), while 2K(y)/(1+y) and
4K(y)/(1+y) use the four-point cubic Bernstein form on [l,h]. -/
namespace QuantumXY.Refined.Cert

private def pNum (a b : ℕ) : ℕ :=
  2096209*U*U + 1682349*U*(a+b) + 17398489*a*b

private def bNum (a : ℕ) : ℕ := 538520*U + 2151520*a

private def centerAt (a b : ℕ) : ℕ := 4*pNum a b / (20*(bNum a + bNum b))

private def n3 (a b c : ℕ) : ℕ :=
  20*U*(bNum a * bNum b + bNum a * bNum c + bNum b * bNum c)

private def m3 (a b c : ℕ) : ℕ :=
  4*806500*U*(pNum a b + pNum a c + pNum b c)

private def d3 (a b c : ℕ) : ℕ :=
  (U+a)*pNum b c + (U+b)*pNum a c + (U+c)*pNum a b

private def uAt (a b c : ℕ) : ℕ := 1 + (n3 a b c - m3 a b c) / (2*d3 a b c)
private def lAt (a b c : ℕ) : ℕ := (n3 a b c - m3 a b c) / d3 a b c

def upper (l h : ℕ) : ℕ :=
  min (1 + 2*806500*U/(U+l)) (max (1 + 2*500000*U/(U+l))
    (max (uAt l l l) (max (uAt l l h) (max (uAt l h h) (uAt h h h)))))

def lower (l h : ℕ) : ℕ :=
  max (4*500000*U/(U+h))
    (min (lAt l l l) (min (lAt l l h) (min (lAt l h h) (lAt h h h))))

def mid (l h : ℕ) : ℕ :=
  min (bNum l / 2613000) (min (centerAt l l) (min (centerAt l h) (centerAt h h)))

def midHi (l h : ℕ) : ℕ :=
  min (1 + bNum h / 2613000) (1 + max (centerAt l l) (max (centerAt l h) (centerAt h h)))

def fourZetaLo (h : ℕ) : ℕ := (138624*U - 46208*h) / (U+h)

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

private lemma cubic_in (f : ℝ → ℝ → ℝ → ℝ)
    (sym12 : ∀ a b c, f a b c = f b a c) (sym23 : ∀ a b c, f a b c = f a c b)
    (aff : ∀ a b t u v, f ((1-t)*a+t*b) u v = (1-t)*f a u v+t*f b u v)
    {l h y : ℝ} (hl : l ≤ y) (hh : y ≤ h)
    (h0 : 0 ≤ f l l l) (h1 : 0 ≤ f l l h) (h2 : 0 ≤ f l h h) (h3 : 0 ≤ f h h h) :
    0 ≤ f y y y := by
  have hl_yy : 0 ≤ f y y l := quadratic_in (fun a b ↦ f a b l)
    (fun a b ↦ sym12 a b l) (fun a b t z ↦ aff a b t z l) hl hh
    h0 (by rw [sym23]; exact h1) (by rw [sym23 h h l, sym12 h l h]; exact h2)
  have hh_yy : 0 ≤ f y y h := quadratic_in (fun a b ↦ f a b h)
    (fun a b ↦ sym12 a b h) (fun a b t z ↦ aff a b t z h) hl hh h1 h2 h3
  exact affine_in (fun a ↦ f a y y) (fun a b t ↦ aff a b t y y) hl hh
    (by rw [sym12 l y y, sym23 y l y]; exact hl_yy)
    (by rw [sym12 h y y, sym23 y h y]; exact hh_yy)

private def polar (a b : ℝ) : ℝ :=
  (2096209 + 1682349*(a+b) + 17398489*a*b) / 20000000

private lemma polar_diag (y : ℝ) : polar y y = P y := by
  unfold polar P zzCost tau c α h0 t0 t1 γ L
  ring

private lemma p_cast (a b : ℕ) :
    (pNum a b : ℝ) = polar (val a) (val b) * (2*10^19) := by
  unfold pNum polar
  simp only [val_eq, U]
  push_cast
  ring

private lemma b_cast (a : ℕ) : (bNum a : ℝ) = B (val a) * 10^12 := by
  unfold bNum B c γ L
  simp only [val_eq, U]
  push_cast
  ring

private def B3 (a b c : ℝ) : ℝ := B a * B b + B a * B c + B b * B c
private def P3 (a b c : ℝ) : ℝ := polar a b + polar a c + polar b c
private def D3 (a b c : ℝ) : ℝ := (1+a)*polar b c + (1+b)*polar a c + (1+c)*polar a b

private lemma n3_cast (a b c : ℕ) :
    (n3 a b c : ℝ) = B3 (val a) (val b) (val c) * (2*10^31) := by
  unfold n3 B3
  push_cast
  simp only [b_cast, U]
  push_cast
  ring

private lemma m3_cast (a b c : ℕ) :
    (m3 a b c : ℝ) = 4*L*P3 (val a) (val b) (val c) * (2*10^31) := by
  unfold m3 P3 L
  push_cast
  simp only [p_cast, U]
  push_cast
  ring

private lemma d3_cast (a b c : ℕ) :
    (d3 a b c : ℝ) = D3 (val a) (val b) (val c) * (2*10^25) := by
  unfold d3 D3
  push_cast
  simp only [p_cast, val_eq, U]
  push_cast
  ring

private lemma d3_pos (a b c : ℕ) : 0 < d3 a b c := by
  unfold d3 pNum U
  positivity

private lemma uAt_upper {a b c k : ℕ} (h : uAt a b c ≤ k) :
    0 ≤ 2*D3 (val a) (val b) (val c)*val k -
      (B3 (val a) (val b) (val c) - 4*L*P3 (val a) (val b) (val c)) := by
  have hd : 0 < 2*d3 a b c := Nat.mul_pos (by decide) (d3_pos a b c)
  unfold uAt at h
  have hn := ceil_bound hd h
  have hsub : (n3 a b c : ℝ) - (m3 a b c : ℝ) ≤ ((n3 a b c - m3 a b c : ℕ) : ℝ) := by
    rcases le_total (m3 a b c) (n3 a b c) with hm | hm
    · rw [Nat.cast_sub hm]
    · have hmc : (n3 a b c : ℝ) ≤ (m3 a b c : ℝ) := by exact_mod_cast hm
      have h0 : (0 : ℝ) ≤ ((n3 a b c - m3 a b c : ℕ) : ℝ) := Nat.cast_nonneg _
      linarith only [hmc, h0]
  push_cast at hn
  rw [n3_cast, m3_cast] at hsub
  rw [d3_cast] at hn
  linarith only [hsub, hn]

private lemma lAt_lower {a b c k : ℕ} (hk : 0 < k) (h : k ≤ lAt a b c) :
    0 ≤ (B3 (val a) (val b) (val c) - 4*L*P3 (val a) (val b) (val c)) -
      D3 (val a) (val b) (val c)*val k := by
  unfold lAt at h
  have hpos : 0 < n3 a b c - m3 a b c := by
    by_contra hz
    have h0 : n3 a b c - m3 a b c = 0 := by omega
    rw [h0, Nat.zero_div] at h
    omega
  have hm : m3 a b c ≤ n3 a b c := by omega
  have hn := floor_bound h
  rw [Nat.cast_sub hm, n3_cast, m3_cast, d3_cast] at hn
  linarith only [hn]

private lemma upper_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    2*K y/(1+y) ≤ val (upper l h) := by
  have hy := (val_nonneg l).trans hl
  have hp1 : 0 < 1+y := by linarith
  have hp := P_pos y hy
  let uMax := max (uAt l l l) (max (uAt l l h) (max (uAt l h h) (uAt h h h)))
  let m := max (1 + 2*500000*U/(U+l)) uMax
  change 2*K y/(1+y) ≤ val (min (1 + 2*806500*U/(U+l)) m)
  rcases le_total (1 + 2*806500*U/(U+l)) m with h₁ | h₁
  · rw [min_eq_left h₁]
    have hK := K_upper y hy
    have hn := ceil_bound (x := 1 + 2*806500*U/(U+l)) (n := 2*806500*U)
      (by unfold U; positivity : 0 < U+l) (le_refl _)
    have hm' := mul_le_mul_of_nonneg_left hl (val_nonneg (1 + 2*806500*U/(U+l)))
    refine (div_le_iff₀ hp1).mpr ?_
    unfold L at hK
    simp only [val_eq, U] at hn hm' ⊢
    push_cast at hn hm' ⊢
    linarith only [hn, hm', hK]
  rw [min_eq_right h₁]
  unfold K
  rcases le_total (B y ^ 2 / (4*P y) - L) (1/2) with ht | ht
  · rw [max_eq_left ht]
    refine le_trans ?_ (val_mono (le_max_left _ uMax))
    have hn := ceil_bound (x := 1 + 2*500000*U/(U+l)) (n := 2*500000*U)
      (by unfold U; positivity : 0 < U+l) (le_refl _)
    have hm' := mul_le_mul_of_nonneg_left hl (val_nonneg (1 + 2*500000*U/(U+l)))
    refine (div_le_iff₀ hp1).mpr ?_
    simp only [val_eq, U] at hn hm' ⊢
    push_cast at hn hm' ⊢
    linarith only [hn, hm']
  rw [max_eq_right ht]
  refine le_trans ?_ (val_mono (le_max_right _ uMax))
  have hs : 0 ≤ 2*D3 y y y*val uMax - (B3 y y y - 4*L*P3 y y y) := by
    refine cubic_in (fun a b c ↦ 2*D3 a b c*val uMax - (B3 a b c - 4*L*P3 a b c))
      ?_ ?_ ?_ hl hh
      (uAt_upper (le_max_left _ _))
      (uAt_upper ((le_max_left _ _).trans (le_max_right _ _)))
      (uAt_upper ((le_max_left _ _).trans ((le_max_right _ _).trans (le_max_right _ _))))
      (uAt_upper ((le_max_right _ _).trans ((le_max_right _ _).trans (le_max_right _ _))))
    · intro a b c; unfold D3 B3 P3 polar; ring
    · intro a b c; unfold D3 B3 P3 polar; ring
    · intro a b t u v; unfold D3 B3 P3 polar B; ring
  have hd : D3 y y y = 3*(1+y)*P y := by unfold D3; rw [polar_diag]; ring
  have hb : B3 y y y = 3*(B y)^2 := by unfold B3; ring
  have hP : P3 y y y = 3*P y := by unfold P3; rw [polar_diag]; ring
  rw [hd, hb, hP] at hs
  refine (div_le_iff₀ hp1).mpr ?_
  apply le_of_mul_le_mul_left _ (show 0 < 3*P y by positivity)
  field_simp at hs ⊢
  linarith only [hs]

private lemma lower_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (lower l h) ≤ scale y := by
  have hy := (val_nonneg l).trans hl
  have hp1 : 0 < 1+y := by linarith
  have hp := P_pos y hy
  let lMin := min (lAt l l l) (min (lAt l l h) (min (lAt l h h) (lAt h h h)))
  have hfloor : val (4*500000*U/(U+h)) ≤ scale y := by
    unfold scale
    refine (le_div_iff₀ hp1).mpr ?_
    have hK : (1 : ℝ)/2 ≤ K y := le_max_left _ _
    have hn := floor_bound (x := 4*500000*U/(U+h)) (n := 4*500000*U) (d := U+h) (le_refl _)
    have hm' := mul_le_mul_of_nonneg_left hh (val_nonneg (4*500000*U/(U+h)))
    simp only [val_eq, U] at hn hm' ⊢
    push_cast at hn
    linarith only [hn, hm', hK]
  change val (max (4*500000*U/(U+h)) lMin) ≤ scale y
  rcases le_total lMin (4*500000*U/(U+h)) with h₁ | h₁
  · rw [max_eq_left h₁]; exact hfloor
  rw [max_eq_right h₁]
  rcases Nat.eq_zero_or_pos lMin with hz | hpos
  · rw [hz, val_zero]; exact (scale_pos hy).le
  have hs : 0 ≤ (B3 y y y - 4*L*P3 y y y) - D3 y y y*val lMin := by
    refine cubic_in (fun a b c ↦ (B3 a b c - 4*L*P3 a b c) - D3 a b c*val lMin)
      ?_ ?_ ?_ hl hh
      (lAt_lower hpos (min_le_left _ _))
      (lAt_lower hpos ((min_le_right _ _).trans (min_le_left _ _)))
      (lAt_lower hpos ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _))))
      (lAt_lower hpos ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_right _ _))))
    · intro a b c; unfold D3 B3 P3 polar; ring
    · intro a b c; unfold D3 B3 P3 polar; ring
    · intro a b t u v; unfold D3 B3 P3 polar B; ring
  have hd : D3 y y y = 3*(1+y)*P y := by unfold D3; rw [polar_diag]; ring
  have hb : B3 y y y = 3*(B y)^2 := by unfold B3; ring
  have hP : P3 y y y = 3*P y := by unfold P3; rw [polar_diag]; ring
  rw [hd, hb, hP] at hs
  have hK : B y ^ 2 / (4*P y) - L ≤ K y := le_max_right _ _
  unfold scale
  refine (le_div_iff₀ hp1).mpr ?_
  have hlin : val lMin * (1+y) ≤ 4*(B y ^ 2 / (4*P y) - L) := by
    apply le_of_mul_le_mul_left _ (show 0 < 3*P y by positivity)
    field_simp
    linarith only [hs]
  linarith only [hlin, hK]

private lemma mid_lower {a b k : ℕ} (h : k ≤ centerAt a b) :
    0 ≤ 4*polar (val a) (val b) - (B (val a) + B (val b))*val k := by
  unfold centerAt at h
  have hn := floor_bound h
  push_cast at hn
  rw [b_cast, b_cast, p_cast] at hn
  linarith only [hn]

private lemma mid_upper {a b k : ℕ} (h : centerAt a b + 1 ≤ k) :
    0 ≤ (B (val a) + B (val b))*val k - 4*polar (val a) (val b) := by
  have hd : 0 < 20*(bNum a + bNum b) := by unfold bNum U; positivity
  unfold centerAt at h
  rw [add_comm] at h
  have hn := ceil_bound hd h
  push_cast at hn
  rw [b_cast, b_cast, p_cast] at hn
  linarith only [hn]

private lemma center_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (mid l h) ≤ center y := by
  have hy := (val_nonneg l).trans hl
  have hp := P_pos y hy
  have hb : 0 < B y := by unfold B c γ L; linarith
  have hk := K_pos y
  have hL : 0 < L := by norm_num [L]
  refine (le_div_iff₀ (by positivity : 0 < 2*(L+K y))).mpr ?_
  have hd : mid l h ≤ bNum l / 2613000 := min_le_left _ _
  have hm : mid l h ≤ min (centerAt l l) (min (centerAt l h) (centerAt h h)) :=
    min_le_right _ _
  unfold K
  rcases le_total (B y ^ 2 / (4*P y) - L) (1/2) with ht | ht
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

private lemma center_hi_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    center y ≤ val (midHi l h) := by
  have hy := (val_nonneg l).trans hl
  have hp := P_pos y hy
  have hb : 0 < B y := by unfold B c γ L; linarith
  have hk := K_pos y
  have hL : 0 < L := by norm_num [L]
  let cMax := 1 + max (centerAt l l) (max (centerAt l h) (centerAt h h))
  unfold midHi
  rcases le_total (1 + bNum h / 2613000) cMax with h₁ | h₁
  · rw [min_eq_left h₁]
    have hK : (1 : ℝ)/2 ≤ K y := le_max_left _ _
    have hc1 : center y ≤ B y / (2*(L + 1/2)) := by
      unfold center
      exact div_le_div_of_nonneg_left hb.le (by positivity) (by linarith only [hK])
    refine hc1.trans ?_
    have hn := ceil_bound (x := 1 + bNum h / 2613000) (n := bNum h)
      (by norm_num : 0 < 2613000) (le_refl _)
    rw [b_cast] at hn
    unfold B c γ L at hn ⊢
    norm_num at hn ⊢
    linarith only [hn, hh]
  rw [min_eq_right h₁]
  have hK : B y ^ 2 / (4*P y) - L ≤ K y := le_max_right _ _
  have hc2 : center y ≤ 2*P y / B y := by
    unfold center
    rw [div_le_div_iff₀ (by positivity : 0 < 2*(L+K y)) hb]
    have hK' : B y ^ 2 ≤ 4*P y*(L+K y) := by
      have := (div_le_iff₀ (by positivity : 0 < 4*P y)).mp (sub_le_iff_le_add.mp hK)
      linarith only [this]
    linarith only [hK']
  refine hc2.trans ?_
  have hs : 0 ≤ (B y + B y)*val cMax - 4*polar y y := by
    refine quadratic_in (fun a b ↦ (B a + B b)*val cMax - 4*polar a b) ?_ ?_ hl hh
      (mid_upper (by unfold cMax; omega))
      (mid_upper (by unfold cMax; omega))
      (mid_upper (by unfold cMax; omega))
    · intro a b; unfold polar; ring
    · intro a b t z; unfold polar B; ring
  rw [polar_diag] at hs
  exact (div_le_iff₀ hb).mpr (by linarith only [hs])

private lemma zeta_lo_bound {h : ℕ} {y : ℝ} (hy0 : 0 ≤ y) (hh : y ≤ val h) (hh' : h ≤ U) :
    val (fourZetaLo h) ≤ 4*zeta y := by
  have hp1 : 0 < 1+y := by linarith
  have hsub : 46208*h ≤ 138624*U := by unfold U at hh' ⊢; omega
  have hn := floor_bound (x := fourZetaLo h) (n := 138624*U - 46208*h) (d := U+h) (le_refl _)
  rw [Nat.cast_sub hsub] at hn
  have hm := mul_le_mul_of_nonneg_left hh (val_nonneg (fourZetaLo h))
  have hz : 4*zeta y = (138624/1000000 - 46208/1000000*y)/(1+y) := by
    unfold zeta tau h0 t0 t1
    field_simp
    ring
  rw [hz]
  refine (le_div_iff₀ hp1).mpr ?_
  simp only [val_eq, U] at hn hm hh ⊢
  push_cast at hn
  linarith only [hn, hm, hh]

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

/-- Every dual endpoint in the closed interval satisfies the six one-sided
bounds. The last bound allows the triangle error of the finite algorithm. -/
theorem star_bounds {l h t : ℕ} {y q : ℝ} (hl : val l ≤ y) (hh : y ≤ val h)
    (hh' : h ≤ U) (ht : t ≤ 2*U) (_hq : 0 ≤ q) (hb : 2*q ≤ 1+y)
    (hc : 2*q*(1-y*(val t - 1)) ≤ 1-y^2 + 4/100000) :
    2*K y/(1+y) ≤ val (upper l h) ∧ val (lower l h) ≤ scale y ∧
    val (mid l h) ≤ center y ∧ center y ≤ val (midHi l h) ∧
    val (fourZetaLo h) ≤ 4*zeta y ∧ q ≤ val (cap l h t) :=
  ⟨upper_bound hl hh, lower_bound hl hh, center_bound hl hh, center_hi_bound hl hh,
    zeta_lo_bound ((val_nonneg l).trans hl) hh hh', cap_bound hl hh hh' ht hb hc⟩

end
end QuantumXY.Refined.Cert
