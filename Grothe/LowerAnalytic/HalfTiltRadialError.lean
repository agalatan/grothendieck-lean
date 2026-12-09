import Grothe.LowerAnalytic.HalfTiltODEWeight
import Grothe.LowerAnalytic.HalfTiltResidual

/-!
# Uniform rational approximations to the four radial weights

At each of the three rows the two zero-order projections, the signed
projection and its transverse companion have the same rational argument.
The coefficients need no accuracy assumption. The proof checks their
initial values and the signed residuals over the whole half-line.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Radial

open Real

theorem error_of_check {a b ε : ℚ} {i j q : ℕ} {p : Coeff} (ha : 0 < a) (hb : 0 < b)
    (h : check a b i j q p ε = true) {t : ℝ} (ht : 0 ≤ t) :
    |exp (-t) / (((a : ℝ)+b*t)^i * (a+3*(b : ℝ)*t)^j) -
      val p (z a b t) * (√(z a b t))^q| ≤ (ε : ℝ) * (√(z a b t))^q := by
  obtain ⟨h0,hh⟩ := check_sound h
  simp only [val_jacP, val_denP, val_dampP] at hh
  exact radial_error (by exact_mod_cast ha) (by exact_mod_cast hb) h0
    (fun x hx ↦ (hh x hx).1) (fun x hx ↦ (hh x hx).2) ht

structure Data where
  a : ℚ
  b : ℚ
  mass : Coeff
  jac : Coeff
  inv : Coeff
  width : Coeff

def tolerance : ℚ := 1/2^27

def Data.valid (r : Data) : Bool :=
  decide (0 < r.a ∧ 0 < r.b) &&
    check r.a r.b 0 0 3 r.mass tolerance &&
    check r.a r.b 1 1 3 r.jac tolerance &&
    check r.a r.b 2 0 3 r.inv tolerance &&
    check r.a r.b 3 1 5 r.width tolerance

def coefficients (p : List ℤ) : Coeff := p.map fun k ↦ (k : ℚ) / 2^60

end Grothe.LowerAnalytic.HalfTilt.Sector.Radial
