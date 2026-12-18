import Mathlib.Analysis.RCLike.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! A pure two-qubit block. The antisymmetric component uses a square root of the
product of the two azimuths. This choice cancels the interference terms in both
one-site coherences and in the internal edge energy. -/
noncomputable section
namespace QuantumXY.Qubit.Enhanced

open scoped ComplexConjugate

/-- Entries in computational basis order, with the first bit indexing the left site. -/
def block (a b c : ℝ) (z w : ℂ) : Bool → Bool → ℂ
  | false, false => a
  | false, true => b*w + c*Complex.sqrt (z*w)
  | true, false => b*z - c*Complex.sqrt (z*w)
  | true, true => a*(z*w)

private lemma unit_conj {z : ℂ} (hz : ‖z‖ = 1) : conj z*z = 1 := by
  rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq, hz]
  norm_num

private lemma root_sq (x : ℂ) : Complex.sqrt x ^ 2 = x := by
  simp [Complex.sqrt]

variable {z w : ℂ}

private lemma root_unit (hz : ‖z‖ = 1) (hw : ‖w‖ = 1) :
    ‖Complex.sqrt (z*w)‖ = 1 := by
  have he : ‖Complex.sqrt (z*w)‖ ^ 2 = 1 := by
    rw [← norm_pow, root_sq, norm_mul, hz, hw, one_mul]
  nlinarith [norm_nonneg (Complex.sqrt (z*w))]

private lemma root_mul (hz : ‖z‖ = 1) (hw : ‖w‖ = 1) :
    conj (Complex.sqrt (z*w))*(z*w) = Complex.sqrt (z*w) := by
  calc
    _ = conj (Complex.sqrt (z*w))*Complex.sqrt (z*w)*Complex.sqrt (z*w) := by
      rw [mul_assoc, ← sq, root_sq]
    _ = _ := by rw [unit_conj (root_unit hz hw), one_mul]

private lemma cross (hz : ‖z‖ = 1) (hw : ‖w‖ = 1) :
    conj w*Complex.sqrt (z*w) = conj (Complex.sqrt (z*w))*z := by
  calc
    _ = conj w*(conj (Complex.sqrt (z*w))*(z*w)) := by rw [root_mul hz hw]
    _ = conj (Complex.sqrt (z*w))*z*(conj w*w) := by ring
    _ = _ := by rw [unit_conj hw, mul_one]

variable (a b c : ℝ) (hz : ‖z‖ = 1) (hw : ‖w‖ = 1)
include hz hw

lemma block_norm :
    ‖block a b c z w false false‖^2 + ‖block a b c z w false true‖^2 +
    ‖block a b c z w true false‖^2 + ‖block a b c z w true true‖^2 =
    2*(a^2+b^2+c^2) := by
  have h := cross hw hz
  rw [mul_comm w z] at h
  have hp : conj (z*w)*(z*w) = 1 := unit_conj (by rw [norm_mul, hz, hw, one_mul])
  rw [map_mul] at hp
  apply Complex.ofReal_injective
  simp only [Complex.ofReal_add, ← Complex.normSq_eq_norm_sq, Complex.normSq_eq_conj_mul_self,
    block, map_add, map_sub, map_mul, Complex.conj_ofReal, Complex.ofReal_mul,
    Complex.ofReal_pow, Complex.ofReal_ofNat]
  let r := Complex.sqrt (z*w)
  calc
    _ = (a:ℂ)^2*(1+conj z*conj w*(z*w)) + (b:ℂ)^2*(conj w*w+conj z*z) +
        2*(c:ℂ)^2*(conj r*r) + b*(c:ℂ)*((conj w*r-conj r*z)+(conj r*w-conj z*r)) := by
          unfold r
          ring
    _ = _ := by
      unfold r
      rw [hp, unit_conj hw, unit_conj hz, unit_conj (root_unit hz hw), cross hz hw, h]
      ring

lemma block_left :
    conj (block a b c z w false false)*block a b c z w true false +
    conj (block a b c z w false true)*block a b c z w true true = (↑(2*a*b) : ℂ)*z := by
  simp only [block, map_add, map_mul, Complex.conj_ofReal, Complex.ofReal_mul, Complex.ofReal_ofNat]
  let r := Complex.sqrt (z*w)
  calc
    _ = (a:ℂ)*b*z*(1+conj w*w) + (a:ℂ)*c*(conj r*(z*w)-r) := by unfold r; ring
    _ = _ := by unfold r; rw [unit_conj hw, root_mul hz hw]; ring

lemma block_right :
    conj (block a b c z w false false)*block a b c z w false true +
    conj (block a b c z w true false)*block a b c z w true true = (↑(2*a*b) : ℂ)*w := by
  simp only [block, map_sub, map_mul, Complex.conj_ofReal, Complex.ofReal_mul, Complex.ofReal_ofNat]
  let r := Complex.sqrt (z*w)
  calc
    _ = (a:ℂ)*b*w*(1+conj z*z) - (a:ℂ)*c*(conj r*(z*w)-r) := by unfold r; ring
    _ = _ := by unfold r; rw [unit_conj hz, root_mul hz hw]; ring

lemma block_inner :
    -4*(conj (block a b c z w false true)*block a b c z w true false).re =
    4*b^2*(-(conj z*w).re)+4*c^2 := by
  have he : conj (block a b c z w false true)*block a b c z w true false =
      (b:ℂ)^2*(conj w*z)-(c:ℂ)^2 := by
    simp only [block, map_add, map_mul, Complex.conj_ofReal]
    let r := Complex.sqrt (z*w)
    calc
      _ = (b:ℂ)^2*(conj w*z)-(c:ℂ)^2*(conj r*r) + (b:ℂ)*c*(conj r*z-conj w*r) := by
        unfold r
        ring
      _ = _ := by unfold r; rw [unit_conj (root_unit hz hw), cross hz hw]; ring
  rw [he, ← Complex.ofReal_pow, ← Complex.ofReal_pow]
  simp only [Complex.sub_re, Complex.ofReal_re, Complex.mul_re, Complex.ofReal_im, Complex.conj_re,
    Complex.conj_im]
  ring

end QuantumXY.Qubit.Enhanced
