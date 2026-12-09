import Grothe.LowerAnalytic.HalfTiltHorner

/-!
# Exact radial residual certificates

The common denominator is positive on the half-line. The two polynomial
tests are the upper and lower bounds on the signed residual after
multiplication by this denominator. The damping polynomial is checked
separately, with a strictly positive rational margin.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Grothe.Lower

def jacP (a b : ℚ) : Coeff := mul [a,b] [a,3*b]

def denP (a b : ℚ) : Coeff := 4 :: mul [a,b] [a,b]

def dampP (a b : ℚ) (i j q : ℕ) : Coeff :=
  let U := jacP a b
  let V := addLq U (addLq (scaleL (i*b) [a,3*b]) (scaleL (3*j*b) [a,b]))
  addLq (scaleL 2 (mul (denP a b) V)) (scaleL (-(q : ℚ)) (mul U U))

def residual (a b : ℚ) (i j q : ℕ) (p : Coeff) (ε : ℚ) : Coeff × Coeff :=
  let U := jacP a b
  let W := dampP a b i j q
  let r := pull [4] (denP a b) p
  let E := scaleL ε (mul W r.den)
  let R := addLq (mul W r.num) (scaleL (-2) (mul (mul U U) r.jet))
  (addLq E R, addLq E (negL R))

def check (a b : ℚ) (i j q : ℕ) (p : Coeff) (ε : ℚ) : Bool :=
  let r := residual a b i j q p ε
  decide (|1 / (a^i * a^j) - p.sum| ≤ ε) &&
    positive (addLq (dampP a b i j q) [-(1/100)]) &&
    positive r.1 && positive r.2

@[simp] theorem val_jacP (a b : ℚ) (t : ℝ) :
    val (jacP a b) t = (a+b*t)*(a+3*(b : ℝ)*t) := by
  simp [jacP]
  ring

@[simp] theorem val_denP (a b : ℚ) (t : ℝ) :
    val (denP a b) t = 4+t*((a : ℝ)+b*t)^2 := by
  simp only [denP, val_cons, val_mul, val_nil, mul_zero, add_zero, Rat.cast_ofNat]
  ring

theorem val_dampP (a b : ℚ) (i j q : ℕ) (t : ℝ) :
    val (dampP a b i j q) t =
      2*(4+t*((a : ℝ)+b*t)^2)*(((a : ℝ)+b*t)*(a+3*(b : ℝ)*t)+
        i*(b : ℝ)*(a+3*(b : ℝ)*t)+3*j*(b : ℝ)*(a+b*t)) -
      q*(((a : ℝ)+b*t)*(a+3*(b : ℝ)*t))^2 := by
  simp [dampP]
  ring

private theorem val_one (p : Coeff) : val p 1 = (p.sum : ℝ) := by
  induction p with
  | nil => simp
  | cons a p ih => simp [ih]

@[simp] theorem val_neg (p : Coeff) (x : ℝ) :
    val (negL p) x = -val p x := evalL_negL p x

theorem check_sound {a b ε : ℚ} {i j q : ℕ} {p : Coeff} (h : check a b i j q p ε = true) :
    |1 / ((a : ℝ)^i * (a : ℝ)^j) - val p 1| ≤ ε ∧
    ∀ x : ℝ, 0 ≤ x →
      let W := val (dampP a b i j q) x
      let U := val (jacP a b) x
      let z := 4 / val (denP a b) x
      0 < W ∧ |W * val p z - 2*U^2*(z * slope p z)| ≤ W * ε := by
  simp only [check, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h0,hw⟩,hp⟩,hm⟩ := h
  constructor
  · rw [val_one]
    exact_mod_cast h0
  intro x hx W U z
  have hw' := positive_sound hw hx
  simp only [val_add, val_cons, val_nil, mul_zero, add_zero, Rat.cast_neg,
    Rat.cast_div, Rat.cast_one, Rat.cast_ofNat] at hw'
  refine ⟨by dsimp only [W]; linarith only [hw'], ?_⟩
  have hd : 0 < val (denP a b) x := by rw [val_denP]; positivity
  have hz : val [4] x = val (denP a b) x * z := by
    simp only [val_cons, val_nil, mul_zero, add_zero, Rat.cast_ofNat, z, mul_div_cancel₀ _ hd.ne']
  have hr := pull_spec [4] (denP a b) p x z hz
  obtain ⟨he,hv,hj⟩ := hr
  have hrpos : 0 < val (pull [4] (denP a b) p).den x := he.symm ▸ pow_pos hd p.length
  have h₁ := positive_sound hp hx
  have h₂ := positive_sound hm hx
  simp only [residual, val_add, val_scale, val_mul, val_neg, Rat.cast_neg, Rat.cast_ofNat,
    hv, hj] at h₁ h₂
  rw [abs_le]
  dsimp only [W,U]
  constructor
  · apply le_of_mul_le_mul_left _ hrpos
    linarith only [h₁]
  · apply le_of_mul_le_mul_left _ hrpos
    linarith only [h₂]

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
