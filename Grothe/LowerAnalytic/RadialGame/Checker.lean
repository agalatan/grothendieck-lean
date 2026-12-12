import Grothe.Lower.HalfTiltNode
import Grothe.LowerAnalytic.RadialGame.Annulus

/-!
# A signed annular integral certificate

The input list gives a trial dual variable for each consecutive annulus,
in units of 10⁻⁵. Any list is sound. After its last annulus the estimate
with zero radius and dual variable c/2 gives a uniform tail price c.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialGame

open MeasureTheory Real CapTab Grothe.Lower

def radiusQ (a b t : ℚ) := t*(a+b-b*t/2)^2

def radiusMin (a b u v : ℚ) :=
  if 0 ≤ a+b-b*v/2 then min (radiusQ a b u) (radiusQ a b v) else 0

def trial (i : ℕ) : ℚ := ((i : ℚ) + 1)/100000

/-- The constant trial is always available. On 0 < s ≤ 1 we can also
scale the trial by the remote modulus and use its first moment. -/
def price (c s d : ℚ) :=
  let fixed := d - d*s/(1+d) + c^2/8*(1/d + (1+d)/(d*(1+d)+s))
  if 0 < s ∧ s ≤ 1 then
    min fixed (((1-s)*d + c^2/(8*d)) * TiltPrice.meanCap + (s*d^2 + c^2/(8*s)))
  else fixed

def charge (p u v : ℚ) :=
  let U := expNegEnc u
  let V := expNegEnc v
  rdUp (if 0 ≤ p then p*(U.2-V.1) else p*(U.1-V.2)) 46

def fee (a b c step : ℚ) : ℚ → List ℕ → ℚ
  | u, [] => c*(expNegEnc u).2
  | u, i::is =>
    let v := u + step
    charge (price c (radiusMin a b u v) (trial i)) u v + fee a b c step v is

/-- An upper price for a conditional mean in two frames. -/
def Priced (a b c : ℝ) (G : ℂ → ℝ) : Prop :=
  ∀ᵐ z ∂gaussC, ∀ s d : ℝ, 0 ≤ s → s ≤ R a b (‖z‖^2) → 0 < d →
    G z ≤ base s d + rate c s d ∧
    (0 < s → s ≤ 1 → G z ≤ linearCost c s d * TiltPrice.meanCap + squareCost c s d)

private theorem radiusMin_sound {a b u v : ℚ} {t : ℝ} (hb : 0 ≤ b) (hu : 0 ≤ u)
    (hl : (u : ℝ) ≤ t) (hr : t ≤ (v : ℝ)) :
    0 ≤ (radiusMin a b u v : ℝ) ∧ (radiusMin a b u v : ℝ) ≤ R a b t := by
  have ht := le_trans (Rat.cast_nonneg.mpr hu) hl
  have hv := ht.trans hr
  unfold radiusMin
  split
  next h =>
    have hu' : (0 : ℝ) ≤ u := Rat.cast_nonneg.mpr hu
    unfold radiusQ
    push_cast
    refine ⟨le_min (by positivity) (by positivity), ?_⟩
    exact radius_lower (Rat.cast_nonneg.mpr hb) hu' (by exact_mod_cast h) hl hr
  · rw [Rat.cast_zero]
    unfold R
    exact ⟨le_rfl, by positivity⟩

private theorem charge_sound {p u v : ℚ} (hu : 0 ≤ u) (hv : u ≤ v) (hv' : v ≤ 1024) :
    (p : ℝ) * (exp (-u) - exp (-v)) ≤ (charge p u v : ℝ) := by
  have h := expNegEnc_sound hu (hv.trans hv')
  have k := expNegEnc_sound (hu.trans hv) hv'
  unfold charge
  apply le_rdUp_real
  split
  next hp =>
    push_cast
    exact mul_le_mul_of_nonneg_left (sub_le_sub h.2.1 k.1) (Rat.cast_nonneg.mpr hp)
  next hp =>
    push_cast
    exact mul_le_mul_of_nonpos_left (sub_le_sub h.1 k.2.1)
      (Rat.cast_nonpos.mpr (le_of_not_ge hp))

private theorem tail {a b c : ℝ} {G : ℂ → ℝ} (hc : 0 < c)
    (hg : Priced a b c G) (hi : Integrable G gaussC) {u : ℝ} (hu : 0 ≤ u) :
    (∫ z, outside u z * G z ∂gaussC) ≤ c*exp (-u) := by
  have hh : ∀ᵐ z ∂gaussC, outside u z * G z ≤ outside u z * c := by
    filter_upwards [hg] with z hz
    refine mul_le_mul_of_nonneg_left ?_ (by unfold outside; split <;> norm_num)
    refine (hz 0 (c/2) le_rfl (by unfold R; positivity) (by positivity)).1.trans ?_
    unfold base rate
    apply le_of_eq
    field_simp
    ring
  simpa only [integral_mul_const, outside_mass hu, mul_comm c] using
    integral_mono_ae (outside_mul hi u) ((outside_int u).mul_const c) hh

private theorem fee_sound {a b c step : ℚ} {G : ℂ → ℝ} (hb : 0 ≤ b) (hc : 0 < c)
    (hs : 0 ≤ step) (hg : Priced a b c G) (hi : Integrable G gaussC)
    (ds : List ℕ) {u : ℚ} (hu : 0 ≤ u) (hh : u + ds.length * step ≤ 1024) :
    (∫ z, outside u z * G z ∂gaussC) ≤ (fee a b c step u ds : ℝ) := by
  induction ds generalizing u with
  | nil =>
    simp only [List.length_nil, Nat.cast_zero, zero_mul, add_zero] at hh
    rw [fee, Rat.cast_mul]
    exact (tail (Rat.cast_pos.mpr hc) hg hi (Rat.cast_nonneg.mpr hu)).trans
      (mul_le_mul_of_nonneg_left (expNegEnc_sound hu hh).2.1 (Rat.cast_nonneg.mpr hc.le))
  | cons i is ih =>
    rw [List.length_cons, Nat.cast_add, Nat.cast_one, add_mul, one_mul] at hh
    have hu' : u ≤ u+step := by linarith
    have hv : u+step + is.length*step ≤ 1024 := by linarith
    have hv' : u+step ≤ 1024 := by
      linarith only [hv, mul_nonneg (Nat.cast_nonneg (α := ℚ) is.length) hs]
    rw [fee, Rat.cast_add]
    refine le_trans (split_annulus hi (Rat.cast_nonneg.mpr hu) (Rat.cast_le.mpr hu')
        (B := (price c (radiusMin a b u (u+step)) (trial i) : ℝ)) ?_)
        (add_le_add (charge_sound hu hu' hv') (ih (hu.trans hu') hv))
    filter_upwards [hg] with z hz
    intro hl hr
    obtain ⟨hn,hr'⟩ := radiusMin_sound (a := a) hb hu hl hr
    have h := hz _ (trial i) hn hr' (by unfold trial; positivity)
    unfold price
    dsimp only
    split
    next hp =>
      push_cast
      exact le_min h.1 (h.2 (Rat.cast_pos.mpr hp.1) (by exact_mod_cast hp.2))
    · push_cast
      exact h.1

theorem integral_le_fee {a b c step : ℚ} {G : ℂ → ℝ} (hb : 0 ≤ b) (hc : 0 < c)
    (hs : 0 ≤ step) (hg : Priced a b c G) (hi : Integrable G gaussC)
    (ds : List ℕ) (hh : ds.length * step ≤ 1024) :
    (∫ z, G z ∂gaussC) ≤ (fee a b c step 0 ds : ℝ) := by
  simpa [outside] using fee_sound hb hc hs hg hi ds (u := 0) le_rfl (by simpa using hh)

end Grothe.LowerAnalytic.RadialGame
