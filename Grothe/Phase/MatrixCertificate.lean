-- Grothe/Phase/MatrixCertificate.lean
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-!
# A uniform scalar inequality for the matrix-valued problem

The breakpoints and multipliers are integers. On each interval the excess is
a quartic with nonnegative leading coefficient and no cubic term. Replace it
by a quadratic touching at both endpoints and tangent on the left. The
half-line after the last breakpoint needs only one discriminant test.
-/

namespace Grothe.Phase
namespace MatrixCertificate

private lemma quadratic {a b c w h : ℝ} (hw : 0 ≤ w) (hh : w ≤ h)
    (hc : c ≤ 0) (he : a*h^2+b*h+c ≤ 0)
    (hd : b ≤ 0 ∨ 0 ≤ 2*a*h+b ∨ b^2 ≤ 4*a*c) :
    a*w^2+b*w+c ≤ 0 := by
  rcases le_total 0 a with ha | ha
  · rcases (hw.trans hh).eq_or_lt with h0 | h0
    · have : w = 0 := le_antisymm (hh.trans h0.ge) hw
      simpa [this]
    apply nonpos_of_mul_nonpos_right _ h0
    linarith only [mul_nonpos_of_nonpos_of_nonneg he hw,
      mul_nonpos_of_nonpos_of_nonneg hc (sub_nonneg.mpr hh),
      mul_nonneg (mul_nonneg (mul_nonneg ha hw) h0.le) (sub_nonneg.mpr hh)]
  rcases hd with hd | hd | hd
  · exact add_nonpos (add_nonpos (mul_nonpos_of_nonpos_of_nonneg ha (sq_nonneg _))
      (mul_nonpos_of_nonpos_of_nonneg hd hw)) hc
  · linarith only [he, mul_nonneg hd (sub_nonneg.mpr hh),
      mul_nonpos_of_nonpos_of_nonneg ha (sq_nonneg (h-w))]
  · rcases ha.eq_or_lt with h0 | h0
    · rw [h0,mul_zero,zero_mul] at hd
      have hb : b = 0 := by nlinarith
      simpa [h0,hb]
    apply nonpos_of_mul_nonneg_right _ h0
    linarith only [sq_nonneg (2*a*w+b),hd]

private def cell (a b c d l r : ℤ) : Bool :=
  let h := r-l
  let A := b+a*(6*l^2+4*l*h+h^2)
  let B := 4*a*l^3+2*b*l+c
  let C := a*l^4+b*l^2+c*l+d
  decide (C ≤ 0 ∧ A*h^2+B*h+C ≤ 0 ∧ (B ≤ 0 ∨ 0 ≤ 2*A*h+B ∨ B^2 ≤ 4*A*C))

private lemma cell_sound {a b c d l r : ℤ} {x : ℝ} (hl : 0 ≤ (l:ℝ))
    (ha : 0 ≤ (a:ℝ)) (hx : (l:ℝ) ≤ x) (hx' : x ≤ (r:ℝ))
    (h : cell a b c d l r = true) :
    (a:ℝ)*x^4+b*x^2+c*x+d ≤ 0 := by
  simp only [cell, decide_eq_true_eq] at h
  let w := x-l
  let Δ := (r:ℝ)-l
  let A : ℝ := b+(a:ℝ)*(6*(l:ℝ)^2+4*l*Δ+Δ^2)
  let B : ℝ := 4*(a:ℝ)*(l:ℝ)^3+2*b*l+c
  let C : ℝ := (a:ℝ)*(l:ℝ)^4+b*(l:ℝ)^2+c*l+d
  have hw : 0 ≤ w := sub_nonneg.mpr hx
  have hh : w ≤ Δ := by unfold w Δ; linarith
  have hc : C ≤ 0 ∧ A*Δ^2+B*Δ+C ≤ 0 ∧ (B ≤ 0 ∨ 0 ≤ 2*A*Δ+B ∨ B^2 ≤ 4*A*C) := by
    unfold A B C Δ
    exact_mod_cast h
  have he := quadratic hw hh hc.1 hc.2.1 hc.2.2
  have hp := mul_nonneg (mul_nonneg (mul_nonneg ha (sq_nonneg w)) (sub_nonneg.mpr hh))
    (show 0 ≤ 4*(l:ℝ)+Δ+w from add_nonneg
      (add_nonneg (by positivity) (hw.trans hh)) hw)
  unfold A B C w Δ at *
  linarith only [he,hp]

private def ray (b c d l : ℤ) : Bool :=
  decide (b < 0 ∧ (c^2 ≤ 4*b*d ∨ (2*b*l+c ≤ 0 ∧ b*l^2+c*l+d ≤ 0)))

private lemma ray_sound {b c d l : ℤ} {x : ℝ} (hx : (l:ℝ) ≤ x)
    (h : ray b c d l = true) : (b:ℝ)*x^2+c*x+d ≤ 0 := by
  simp only [ray,decide_eq_true_eq] at h
  have hh : (b:ℝ) < 0 ∧ ((c:ℝ)^2 ≤ 4*b*d ∨
      (2*(b:ℝ)*l+c ≤ 0 ∧ (b:ℝ)*(l:ℝ)^2+c*l+d ≤ 0)) := by exact_mod_cast h
  rcases hh with ⟨hb,hd | ⟨hd,he⟩⟩
  · apply nonpos_of_mul_nonneg_right _ hb
    linarith only [sq_nonneg (2*(b:ℝ)*x+c),hd]
  · linarith only [he,mul_nonpos_of_nonpos_of_nonneg hd (sub_nonneg.mpr hx),
      mul_nonpos_of_nonpos_of_nonneg hb.le (sq_nonneg (x-l))]

/-- A breakpoint scaled by 10⁵ and a nonnegative weight scaled by 10¹⁰. -/
abbrev Knots := List (ℕ × ℕ)

private def sorted (l : ℤ) : Knots → Bool
  | [] => true
  | (t,_) :: ks => decide (l ≤ (t:ℤ)) && sorted t ks

private def mass : Knots → ℤ
  | [] => 0
  | (_,p) :: ks => p + mass ks

private def moment : Knots → ℤ
  | [] => 0
  | (t,p) :: ks => (p:ℤ) * (t:ℤ)^2 + moment ks

private lemma mass_nonneg (ks : Knots) : 0 ≤ (mass ks : ℝ) := by
  induction ks with
  | nil => simp [mass]
  | cons k ks ih => simp only [mass, Int.cast_add, Int.cast_natCast]; positivity

private noncomputable def gain (r x : ℝ) : Knots → ℝ
  | [] => 0
  | (t,p) :: ks =>
    let z := max 0 ((t:ℝ)^2-x^2)
    p * (z^2 + 2*r*z - (t:ℝ)^4) + gain r x ks

private lemma gain_front (r : ℝ) {x : ℝ} (hx : 0 ≤ x)
    {l : ℤ} (hxl : x ≤ (l:ℝ)) {ks : Knots} (h : sorted l ks = true) :
    gain r x ks = (mass ks:ℝ)*x^4 -
      2*((moment ks:ℝ)+r*(mass ks:ℝ))*x^2 + 2*r*(moment ks:ℝ) := by
  induction ks generalizing l with
  | nil => simp [gain,mass,moment]
  | cons k ks ih =>
    obtain ⟨t,p⟩ := k
    simp only [sorted,Bool.and_eq_true,decide_eq_true_eq] at h
    have hxt := hxl.trans (show (l:ℝ) ≤ t by exact_mod_cast h.1)
    have hsq : 0 ≤ (t:ℝ)^2-x^2 := sub_nonneg.mpr (pow_le_pow_left₀ hx hxt 2)
    have hh := ih (l := t) (by exact_mod_cast hxt) h.2
    simp only [gain,max_eq_right hsq,hh,mass,moment,Int.cast_add,Int.cast_mul,
      Int.cast_pow,Int.cast_natCast]
    ring

private def interval (a b c d l r : ℤ) : Bool :=
  let m := (l+r)/2
  cell a b c d l r || (decide (0 ≤ m) && cell a b c d l m && cell a b c d m r)

private lemma interval_sound {a b c d l r : ℤ} {x : ℝ} (hl : 0 ≤ (l:ℝ))
    (ha : 0 ≤ (a:ℝ)) (hx : (l:ℝ) ≤ x) (hx' : x ≤ (r:ℝ))
    (h : interval a b c d l r = true) :
    (a:ℝ)*x^4+b*x^2+c*x+d ≤ 0 := by
  simp only [interval,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq] at h
  rcases h with h | ⟨⟨hm,h₁⟩,h₂⟩
  · exact cell_sound hl ha hx hx' h
  rcases le_total x (((l+r)/2:ℤ):ℝ) with h | h
  · exact cell_sound hl ha hx h h₁
  · exact cell_sound (by exact_mod_cast hm) ha h hx' h₂

private def sweep (r b c : ℤ) (l a m d : ℤ) : Knots → Bool
  | [] => ray b c d l
  | (t,p) :: ks =>
    interval a (b-2*(m+r*a)) c (d+2*r*m) l t &&
      sweep r b c t (a-p) (m-(p:ℤ)*t^2) (d-(p:ℤ)*t^4) ks

private lemma sweep_sound (r b c : ℤ) {l d : ℤ} {ks : Knots}
    (hs : sorted l ks = true) (hl : 0 ≤ (l:ℝ)) {x : ℝ} (hx : (l:ℝ) ≤ x)
    (h : sweep r b c l (mass ks) (moment ks) d ks = true) :
    (b:ℝ)*x^2+c*x+d + gain r x ks ≤ 0 := by
  induction ks generalizing l d with
  | nil =>
    rw [gain,add_zero]
    exact ray_sound hx h
  | cons k ks ih =>
    obtain ⟨t,p⟩ := k
    simp only [sorted,Bool.and_eq_true,decide_eq_true_eq] at hs
    rw [sweep,Bool.and_eq_true] at h
    have hx0 := hl.trans hx
    rcases le_total x (t:ℝ) with hxt | htx
    · have hp := interval_sound hl (mass_nonneg _) hx (by exact_mod_cast hxt) h.1
      push_cast at hp
      have hst : sorted (t:ℤ) ((t,p) :: ks) = true := by simp [sorted,hs.2]
      rw [gain_front r hx0 (by exact_mod_cast hxt) hst]
      linarith only [hp]
    · have hh := h.2
      simp only [mass,moment,add_sub_cancel_left] at hh
      have hp := ih hs.2 (by simp) (by exact_mod_cast htx) hh
      have hsq : (t:ℝ)^2 - x^2 ≤ 0 := sub_nonpos.mpr (pow_le_pow_left₀ (by positivity) htx 2)
      simp only [gain,max_eq_left hsq]
      push_cast at hp
      linarith only [hp]

private def endpoint (ks : Knots) (r u v : ℤ) : Bool :=
  let s : ℤ := 10^10
  let b := -2*s*(s+u)
  let c := 2*s*10^5*(2*s-v)
  let d := 2*s*((u+v)*r-s*3754310000)
  decide (d+2*r*moment ks ≤ 0) &&
    sweep r b c 42800 (mass ks) (moment ks) (d-2*s^2*4280000000) ks

noncomputable section

/-- The potential is the
sum of the primitives of the truncated affine functions below. -/
def potential (z : ℝ) : Knots → ℝ
  | [] => 0
  | (t,p) :: ks =>
    let w := (t/10^5 : ℝ)^2
    p/10^10 * (w^2 - (max 0 (w-z))^2)/2 + potential z ks

/-- The nonnegative, decreasing derivative of the potential. -/
def slope (z : ℝ) : Knots → ℝ
  | [] => 0
  | (t,p) :: ks =>
    p/10^10 * max 0 ((t/10^5 : ℝ)^2-z) + slope z ks

private lemma gain_eq (r y : ℝ) (ks : Knots) :
    gain r (10^5*y) ks =
      2*10^30*(r/10^10*slope (y^2) ks - potential (y^2) ks) := by
  induction ks with
  | nil => simp [gain,slope,potential]
  | cons k ks ih =>
    obtain ⟨t,p⟩ := k
    have hm : max 0 ((t:ℝ)^2-(10^5*y)^2) =
        10^10 * max 0 ((t/10^5:ℝ)^2-y^2) := by
      rw [mul_max_of_nonneg _ _ (by norm_num : (0:ℝ) ≤ 10^10),mul_zero]
      congr 1
      ring
    simp only [gain,slope,potential,hm,ih]
    ring

/-- The clipping level is twice the perturbation parameter 214/1000. -/
def clip (y : ℝ) := min (y/(2*(214/1000))) 1

def score (ks : Knots) (r u v y : ℝ) :=
  2*y*clip y - 2*(214/1000)*(clip y)^2 - y^2 +
    r*slope (y^2) ks - potential (y^2) ks + u*(r-y^2) + v*(r-y*clip y)

private lemma high {ks : Knots} {r u v : ℤ}
    (hs : sorted 42800 ks = true) (h : endpoint ks r u v = true)
    {y : ℝ} (hy : 428/1000 ≤ y) :
    score ks (r/10^10) (u/10^10) (v/10^10) y ≤ 375431/1000000 := by
  simp only [endpoint,Bool.and_eq_true] at h
  have hp := sweep_sound _ _ _ hs (by norm_num) (x := 10^5*y) (by push_cast; linarith) h.2
  rw [gain_eq] at hp
  push_cast at hp
  have hclip : clip y = 1 := min_eq_right (by
    rw [le_div_iff₀ (by norm_num)]
    linarith)
  unfold score
  rw [hclip]
  linarith only [hp]

private lemma low {ks : Knots} {r u v : ℤ}
    (hs : sorted 42800 ks = true) (h : endpoint ks r u v = true)
    {y : ℝ} (hy : 0 ≤ y) (hy' : y ≤ 428/1000) :
    score ks (r/10^10) (u/10^10) (v/10^10) y ≤ 375431/1000000 := by
  have he := high hs h (y := 428/1000) le_rfl
  simp only [endpoint,Bool.and_eq_true,decide_eq_true_eq] at h
  have h0 : 2*10^10*(((u:ℝ)+v)*r-10^10*3754310000)+2*r*(moment ks:ℝ) ≤ 0 := by
    exact_mod_cast h.1
  have hm := mass_nonneg ks
  have hfront (x : ℝ) (h0 : 0 ≤ x) (h1 : x ≤ 428/1000) :
      2*10^30*(score ks (r/10^10) (u/10^10) (v/10^10) x - 375431/1000000) =
      (mass ks:ℝ)*(10^5*x)^4 +
      (-2*((moment ks:ℝ)+r*(mass ks:ℝ))*10^10 +
        2*10^30*((1-v/10^10)*1000/428-1-u/10^10))*x^2 +
      (2*10^10*(((u:ℝ)+v)*r-10^10*3754310000)+2*r*(moment ks:ℝ)) := by
    have hp := gain_front r (x := 10^5*x) (by positivity) (by push_cast; linarith) hs
    rw [gain_eq] at hp
    have hclip : clip x = x/(2*(214/1000)) := min_eq_left (by
      rw [div_le_iff₀ (by norm_num)]
      linarith)
    unfold score
    rw [hclip]
    linear_combination hp
  have hleft := hfront y hy hy'
  have hright := hfront (428/1000) (by norm_num) le_rfl
  have hz : 0 ≤ (428/1000:ℝ)^2-y^2 := sub_nonneg.mpr (pow_le_pow_left₀ hy hy' 2)
  linarith only [hleft, congrArg (· * y^2) hright,
    mul_le_mul_of_nonneg_right he (sq_nonneg y), mul_nonpos_of_nonpos_of_nonneg h0 hz,
    mul_nonneg (mul_nonneg hm (sq_nonneg y)) hz]

private theorem endpoint_sound {ks : Knots} {r u v : ℤ}
    (hs : sorted 42800 ks = true) (h : endpoint ks r u v = true)
    (y : ℝ) (hy : 0 ≤ y) :
    score ks (r/10^10) (u/10^10) (v/10^10) y ≤ 375431/1000000 := by
  rcases le_total (428/1000) y with h' | h'
  · exact high hs h h'
  · exact low hs h hy h'

end

private def strips (ks : Knots) (l : ℤ) : List (ℤ × ℤ × ℤ) → Bool
  | [] => decide (10^10 ≤ l)
  | (r,u,v) :: rs => endpoint ks l u v && endpoint ks r u v && strips ks r rs

private theorem strips_sound {ks : Knots} {l : ℤ} {rs : List (ℤ × ℤ × ℤ)}
    (hs : sorted 42800 ks = true) (h : strips ks l rs = true)
    {r : ℝ} (hl : (l:ℝ)/10^10 ≤ r) (hr : r ≤ 1) (hx : (l:ℝ)/10^10 < 1) :
    ∃ u v : ℝ, ∀ y : ℝ, 0 ≤ y → score ks r u v y ≤ 375431/1000000 := by
  induction rs generalizing l with
  | nil =>
    simp only [strips,decide_eq_true_eq] at h
    have hh : (10:ℝ)^10 ≤ l := by exact_mod_cast h
    linarith
  | cons k rs ih =>
    obtain ⟨b,u,v⟩ := k
    simp only [strips,Bool.and_eq_true] at h
    rcases lt_or_ge ((b:ℝ)/10^10) r with hbr | hrb
    · exact ih h.2 hbr.le (hbr.trans_le hr)
    refine ⟨u/10^10,v/10^10,fun y hy => ?_⟩
    have h₁ := endpoint_sound hs h.1.1 y hy
    have h₂ := endpoint_sound hs h.1.2 y hy
    unfold score at *
    rcases le_total 0 (slope (y^2) ks + u/10^10 + v/10^10) with h' | h'
    · linarith only [h₂,mul_nonneg (sub_nonneg.mpr hrb) h']
    · linarith only [h₁,mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hl) h']

-- Begin generated data (tools/gen_matrix_phase.mjs)
/-- The nonnegative truncated powers used in the potential. -/
def knots : Knots := [
  (45000,0), (47000,1159124240), (49000,544413633), (51000,960901091),
  (53000,427693640), (55000,816037561), (57000,340952162), (59000,705188231),
  (61000,267107290), (63000,614814475), (65000,209479405), (67000,522291350),
  (69000,164437021), (71000,432542459), (73000,149488391), (75000,399286099),
  (77000,128768501), (79000,344040024), (81000,115563800), (83000,299799091),
  (85000,102344425), (87000,267960663), (89000,84994564), (91000,239313843),
  (93000,73712864), (95000,211570265), (97000,65288108), (99000,175922691),
  (101000,85801801), (103000,141428494), (105000,69815006), (107000,132665796),
  (109000,61358161), (111000,119849530), (113000,54177029), (115000,108487721),
  (117000,48063707), (119000,98381607), (121000,42026508), (123000,87326884),
  (125000,31906148), (127000,87277259), (129000,28557362), (131000,79695001),
  (133000,25721523), (135000,72862175), (137000,23320531), (139000,66697159),
  (141000,21289737), (143000,61130706), (145000,16730863), (147000,55411622),
  (149000,17931235), (151000,50813771), (153000,16630747), (155000,46647216),
  (157000,15522652), (159000,42873339), (161000,14581761), (163000,35131755),
  (165000,15321333), (167000,33973904), (169000,14385055), (171000,31272237),
  (173000,13561987), (175000,28822589), (177000,12839649), (179000,26605540),
  (182000,30452917), (186000,39912559), (190000,22661934), (194000,36066575),
  (198000,20501868), (202000,31077160), (206000,18899765), (210000,26786557),
  (214000,17127724), (218000,23259162), (222000,14371104), (226000,20803164),
  (230000,13238399), (234000,18136603), (238000,7631356), (242000,22943371),
  (250000,26122210), (258000,20725591), (266000,17763919), (274000,19792980),
  (282000,12889232), (290000,17565496), (305000,29328543), (330000,32555591),
  (350000,18176738), (410000,90378671)]

private def multipliers : List (ℤ × ℤ × ℤ) := [
  (3000000000,1371610267,-1315510793), (5000000000,-7888235991,2079758091),
  (6000000000,-7098926317,724707969), (6500000000,-7454191949,706868737),
  (6800000000,-7659883286,724243727), (6900000000,-7616874772,584913552),
  (6950000000,-7630527000,556204265), (7000000000,-7654552385,530211553),
  (7050000000,-7649072815,514808828), (7100000000,-7657751996,488881706),
  (7150000000,-7665716650,459877386), (7200000000,-7683081946,430840694),
  (7250000000,-7687664276,403277727), (7300000000,-7682221163,366173640),
  (7350000000,-7676491397,327568127), (7400000000,-7670431349,287240927),
  (7450000000,-7663465184,246232862), (7500000000,-7655624934,204804605),
  (7550000000,-7647957456,163993992), (7600000000,-7640728565,124058062),
  (7650000000,-7631751000,79306182), (7700000000,-7613406656,10866905),
  (7750000000,-7594605363,-56532685), (7800000000,-7573637703,-127485388),
  (7850000000,-7556761024,-190948665), (7900000000,-7557311017,-219961750),
  (7950000000,-7491884750,-372103360), (8000000000,-7546916239,-298229467),
  (8050000000,-7430216119,-526879530), (8100000000,-7538007380,-370963018),
  (8150000000,-7338239676,-769138586), (8200000000,-7312162516,-803532278),
  (8250000000,-7267281123,-902146827), (8300000000,-7185042834,-1137497522),
  (8350000000,-7120259339,-1255509838), (8400000000,-7116008776,-1217004028),
  (8450000000,-7060643495,-1327252969), (8500000000,-7002560198,-1440543820),
  (8800000000,-6846540608,-1788183098), (9200000000,-6208163884,-3001706455),
  (9700000000,-4365604189,-6523187839), (10000000000,-7476259225,-1225714405)]
-- End generated data

private theorem ordered : sorted 42800 knots = true := by decide +kernel

set_option maxHeartbeats 6000000 in
set_option maxRecDepth 8192 in
theorem checked : strips knots 0 multipliers = true := by decide +kernel

end MatrixCertificate

open MatrixCertificate in
/-- Uniform envelope for the tracial phase witness. Both multipliers can
depend on the variance parameter, and each pair works for *all* singular values. -/
theorem matrix_envelope {r : ℝ} (h₀ : 0 ≤ r) (h₁ : r ≤ 1) :
    ∃ u v : ℝ, ∀ y : ℝ, 0 ≤ y →
      2*y*clip y - 2*(214/1000)*(clip y)^2 - y^2 +
        r*slope (y^2) knots - potential (y^2) knots +
        u*(r-y^2) + v*(r-y*clip y) ≤ 375431/1000000 :=
  strips_sound ordered checked (by simpa using h₀) h₁ (by norm_num)

end Grothe.Phase
