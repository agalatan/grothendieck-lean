import QuantumXY.Refined
import QuantumXY.CertBase

/-! Integer enclosures for one endpoint. The credit and remaining debt are
ratios of quadratics to an affine denominator. Enclose each ratio directly
by testing the symmetric polar form at (l,l), (l,h) and (h,h). -/
namespace QuantumXY.Refined.Cert

def lower (_l h : ℕ) : ℕ := 3560000*U/(U+h)
def mid (l _h : ℕ) : ℕ := (29901*U+118901*l)/178000
def midHi (_l h : ℕ) : ℕ := 1+(29901*U+118901*h)/178000

private def cDen (a b : ℕ) : ℕ := 4450000000*(2*U+a+b)
private def cPlus (a b : ℕ) : ℕ := 1904688279*(U+a)*(U+b)+7921000000*U*U
private def cMinus (a b : ℕ) : ℕ := 3657900000*U*(2*U+a+b)

private def creditAt (a b : ℕ) : ℕ := (cPlus a b - cMinus a b) / cDen a b
private def debtAt (a b q : ℕ) : ℕ :=
  1 + (U*cDen a b + 15842000000*q*U + cMinus a b - cPlus a b) / cDen a b

def creditLo (l h : ℕ) : ℕ :=
  min (creditAt l l) (min (creditAt l h) (creditAt h h))

def debtHi (l h q : ℕ) : ℕ :=
  max (debtAt l l q) (max (debtAt l h q) (debtAt h h q))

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

private lemma lower_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (lower l h) ≤ scale y := by
  have hy := (val_nonneg l).trans hl
  have hm := mul_le_mul_of_nonneg_left hh (val_nonneg (lower l h))
  have hn := floor_bound (x := lower l h) (n := 3560000*U) (d := U+h) (le_refl _)
  unfold scale
  refine (le_div_iff₀ (by positivity)).mpr ?_
  simp only [val_eq, U, L] at hn hm ⊢
  push_cast at hn
  linarith only [hn,hm]

private lemma center_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (_hh : y ≤ val h) :
    val (mid l h) ≤ center y := by
  have hn := floor_bound (x := mid l h) (n := 29901*U+118901*l) (d := 178000) (le_refl _)
  unfold center B c0 γ L
  refine (le_div_iff₀ (by norm_num)).mpr ?_
  simp only [val_eq, U] at hn hl ⊢
  push_cast at hn
  linarith only [hn,hl]

private lemma center_hi_bound {l h : ℕ} {y : ℝ} (_hl : val l ≤ y) (hh : y ≤ val h) :
    center y ≤ val (midHi l h) := by
  have hn := ceil_bound (x := midHi l h) (n := 29901*U+118901*h)
    (by norm_num : 0 < 178000) (le_refl _)
  unfold center B c0 γ L
  refine (div_le_iff₀ (by norm_num)).mpr ?_
  simp only [val_eq, U] at hn hh ⊢
  push_cast at hn
  linarith only [hn,hh]

private def polar (a b : ℝ) : ℝ :=
  1904688279/8900000000*(1+a)*(1+b) - 822/1000*(1+(a+b)/2) + L

private lemma polar_diag {y : ℝ} (hy : 0 ≤ y) : polar y y = (1+y)*credit y := by
  rw [credit_eq y hy]
  unfold polar
  field_simp
  ring

private lemma credit_at {a b k : ℕ} (hk : 0 < k) (h : k ≤ creditAt a b) :
    0 ≤ polar (val a) (val b) - (1+(val a+val b)/2)*val k := by
  unfold creditAt at h
  have hd : cMinus a b ≤ cPlus a b := by
    by_contra ht
    rw [Nat.sub_eq_zero_of_le (le_of_not_ge ht), Nat.zero_div] at h
    exact hk.not_ge h
  have hn := floor_bound h
  rw [Nat.cast_sub hd] at hn
  simp only [val_eq, U, cPlus, cMinus, cDen, polar, L] at hn ⊢
  push_cast at hn
  linarith only [hn]

private lemma credit_bound {l h : ℕ} {y : ℝ} (hl : val l ≤ y) (hh : y ≤ val h) :
    val (creditLo l h) ≤ credit y := by
  have hy := (val_nonneg l).trans hl
  -- The mixed polar value can be negative even though the diagonal is nonnegative.
  rcases Nat.eq_zero_or_pos (creditLo l h) with hz | hp
  · rw [hz, val_zero]
    exact credit_nonneg hy
  have hs : 0 ≤ polar y y - (1+(y+y)/2)*val (creditLo l h) := by
    refine quadratic_in (fun a b ↦ polar a b - (1+(a+b)/2)*val (creditLo l h))
      ?_ ?_ hl hh
      (credit_at hp (min_le_left _ _))
      (credit_at hp ((min_le_right _ _).trans (min_le_left _ _)))
      (credit_at hp ((min_le_right _ _).trans (min_le_right _ _)))
    · intro a b; unfold polar; ring
    · intro a b t z; unfold polar; ring
  rw [polar_diag hy] at hs
  apply le_of_mul_le_mul_left _ (show 0 < 1+y by positivity)
  linarith only [hs]

private lemma debt_at {a b q k : ℕ} (h : debtAt a b q ≤ k) :
    0 ≤ polar (val a) (val b) + (1+(val a+val b)/2)*(val k-1) - 2*L*val q := by
  have hd : 0 < cDen a b := by unfold cDen U; positivity
  unfold debtAt at h
  have hn := ceil_bound hd h
  have hs (m n : ℕ) : (m : ℝ) - n ≤ ((m-n : ℕ) : ℝ) := by
    rcases le_total n m with hm | hm
    · rw [Nat.cast_sub hm]
    · have hmn : (m : ℝ) ≤ n := by exact_mod_cast hm
      exact (sub_nonpos.mpr hmn).trans (Nat.cast_nonneg _)
  have he := (hs _ _).trans hn
  simp only [val_eq, U, cPlus, cMinus, cDen, polar, L] at he ⊢
  push_cast at he
  linarith only [he]

/-- Upper bound on the price after subtracting the vertex credit. The
offset of one keeps the computation in natural numbers. -/
theorem debt_bound {l h a : ℕ} {y q : ℝ} (hl : val l ≤ y) (hh : y ≤ val h)
    (_hh' : h ≤ U) (ha : q ≤ val a) :
    1 + price y q - credit y ≤ val (debtHi l h a) := by
  have hy := (val_nonneg l).trans hl
  have hs : 0 ≤ polar y y + (1+(y+y)/2)*(val (debtHi l h a)-1) - 2*L*val a := by
    refine quadratic_in (fun u v ↦
      polar u v + (1+(u+v)/2)*(val (debtHi l h a)-1) - 2*L*val a)
      ?_ ?_ hl hh
      (debt_at (le_max_left _ _))
      (debt_at ((le_max_left _ _).trans (le_max_right _ _)))
      (debt_at ((le_max_right _ _).trans (le_max_right _ _)))
    · intro u v; unfold polar; ring
    · intro u v t z; unfold polar; ring
  rw [polar_diag hy] at hs
  have hp : 0 < 1+y := by positivity
  have hq : (1+y)*price y q ≤ 2*L*val a := by
    unfold price
    rw [← mul_assoc, mul_div_cancel₀ _ hp.ne']
    exact mul_le_mul_of_nonneg_left ha (by norm_num [L])
  apply le_of_mul_le_mul_left _ hp
  linarith only [hs,hq]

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

/-- Every dual endpoint in the closed interval satisfies these five
bounds. The last bound allows the triangle error of the finite algorithm. -/
theorem star_bounds {l h t : ℕ} {y q : ℝ} (hl : val l ≤ y) (hh : y ≤ val h)
    (hh' : h ≤ U) (ht : t ≤ 2*U) (_hq : 0 ≤ q) (hb : 2*q ≤ 1+y)
    (hc : 2*q*(1-y*(val t - 1)) ≤ 1-y^2 + 4/100000) :
    val (lower l h) ≤ scale y ∧
    val (mid l h) ≤ center y ∧ center y ≤ val (midHi l h) ∧
    val (creditLo l h) ≤ credit y ∧ q ≤ val (cap l h t) :=
  ⟨lower_bound hl hh, center_bound hl hh, center_hi_bound hl hh,
    credit_bound hl hh, cap_bound hl hh hh' ht hb hc⟩

end
end QuantumXY.Refined.Cert
