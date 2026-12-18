import QuantumXY.Domain

/-! Every binary cut covers its entire parent, including the boundary.
This applies both to encoded subtrees and to the outer assembly. -/
namespace QuantumXY.Refined.Cert

private theorem join_valid {b : Box} (i k : ℕ) (hl : Valid (leftBox b i k))
    (hr : Valid (rightBox b i k)) : Valid b := by
  intro p h
  unfold leftBox at hl
  unfold rightBox at hr
  by_cases h0 : i = 3
  · rw [ite_eq_left h0] at hl hr
    rcases le_total (1+p.t) (val k) with hh | hh
    · exact hl p ⟨h.tl,hh,h.yl,h.yh,h.vl,h.vh,h.ql,h.qh,h.rl,h.rh⟩
    · exact hr p ⟨hh,h.th,h.yl,h.yh,h.vl,h.vh,h.ql,h.qh,h.rl,h.rh⟩
  rw [ite_eq_right h0] at hl hr
  by_cases h1 : i = 4
  · rw [ite_eq_left h1] at hl hr
    rcases le_total p.y (val k) with hh | hh
    · exact hl p ⟨h.tl,h.th,h.yl,hh,h.vl,h.vh,h.ql,h.qh,h.rl,h.rh⟩
    · exact hr p ⟨h.tl,h.th,hh,h.yh,h.vl,h.vh,h.ql,h.qh,h.rl,h.rh⟩
  rw [ite_eq_right h1] at hl hr
  by_cases h2 : i = 5
  · rw [ite_eq_left h2] at hl hr
    rcases le_total p.v (val k) with hh | hh
    · exact hl p ⟨h.tl,h.th,h.yl,h.yh,h.vl,hh,h.ql,h.qh,h.rl,h.rh⟩
    · exact hr p ⟨h.tl,h.th,h.yl,h.yh,hh,h.vh,h.ql,h.qh,h.rl,h.rh⟩
  rw [ite_eq_right h2] at hl hr
  by_cases h3 : i = 6
  · rw [ite_eq_left h3] at hl hr
    rcases le_total p.q (val k) with hh | hh
    · exact hl p ⟨h.tl,h.th,h.yl,h.yh,h.vl,h.vh,h.ql,hh,h.rl,h.rh⟩
    · exact hr p ⟨h.tl,h.th,h.yl,h.yh,h.vl,h.vh,hh,h.qh,h.rl,h.rh⟩
  rw [ite_eq_right h3] at hl hr
  rcases le_total p.r (val k) with hh | hh
  · exact hl p ⟨h.tl,h.th,h.yl,h.yh,h.vl,h.vh,h.ql,h.qh,h.rl,hh⟩
  · exact hr p ⟨h.tl,h.th,h.yl,h.yh,h.vl,h.vh,h.ql,h.qh,hh,h.rh⟩

private theorem check_valid (single : ∀ {b code}, leaf b code = true → Valid b)
    {n : ℕ} {b : Box} {w : ℕ} (h : check n b w = true) : Valid b := by
  induction n generalizing b w with
  | zero => simp [check] at h
  | succ n ih =>
    rw [check] at h
    split at h
    · exact single h
    obtain ⟨hl,hr⟩ := Bool.and_eq_true_iff.mp h
    exact join_valid (w % 8) ((w >>> 3) % 2097152) (ih hl) (ih hr)

theorem Cover.valid (single : ∀ {b code}, leaf b code = true → Valid b)
    {b : Box} (h : Cover b) : Valid b := by
  induction h with
  | verified n w h => exact check_valid single h
  | join i k _ _ hl hr => exact join_valid i k hl hr

theorem ordered (h : Valid root) {t y v q r : ℝ} (ht : -1 ≤ t) (ht' : t ≤ 1)
    (hy : 0 ≤ y) (hy' : y ≤ 1) (hv : 0 ≤ v) (hv' : v ≤ 1)
    (hq : 0 ≤ q) (hr : 0 ≤ r) (ho : r ≤ q) (hm : q*r ≤ y*v)
    (hb : 2*q ≤ 1+y) (hb' : 2*r ≤ 1+v)
    (hc : 2*q*(1-y*t) ≤ 1-y^2 + 4/100000)
    (hc' : 2*r*(1-v*t) ≤ 1-v^2 + 4/100000) : Cleared t y v q r := by
  apply h ⟨t,y,v,q,r,hy,hy',hv,hv',hq,hr,ho,hm,hb,hb',hc,hc'⟩
  constructor <;> norm_num [val_eq,root,U] <;> linarith

end QuantumXY.Refined.Cert
