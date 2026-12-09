import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

/-!
# Even and odd blocks of the panel price

A sign reversal cancels precisely the contributions with an odd number
of odd slots. Symmetrizing the cubic form leaves the other two slots
in the same block, with the first slot in the four even coordinates.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open scoped ComplexConjugate
open Finset

noncomputable section

structure Kernels where
  a : ℂ
  b : ℂ
  c : ℂ
  d : ℂ

def Kernels.worth (K : Kernels) (z : ℂ) : ℝ :=
  (K.a*z*conj z + K.b*z^2 + K.c*z^2*conj z + K.d*z^3).re

def Kernels.quad (K : Kernels) (u v : ℂ) : ℝ :=
  (K.a*u*conj v + K.b*u*v).re

def Kernels.tri (K : Kernels) (u v z : ℂ) : ℝ :=
  (K.c*((conj u*v*z + u*conj v*z + u*v*conj z)/3) + K.d*u*v*z).re

theorem Kernels.pair (K : Kernels) (s : ℝ) (u v : ℂ) :
    (K.worth (s*(u+v)) + K.worth (s*(u-v)))/2 =
      s^2 * (K.quad u u + s*K.tri u u u + (K.quad v v + 3*s*K.tri u v v)) := by
  let A (z : ℂ) := K.a*z*conj z + K.b*z^2 + K.c*z^2*conj z + K.d*z^3
  let B (y z : ℂ) := K.a*y*conj z + K.b*y*z
  let T (x y z : ℂ) := K.c*((conj x*y*z + x*conj y*z + x*y*conj z)/3) + K.d*x*y*z
  have he : A (s*(u+v)) + A (s*(u-v)) =
      (2:ℝ) * ((s^2:ℝ) * (B u u + s*T u u u + (B v v + (3*s:ℝ)*T u v v))) := by
    simp only [A, B, T, map_mul, map_add, map_sub, Complex.conj_ofReal]
    push_cast
    ring
  have hh := congrArg Complex.re he
  simp only [Complex.add_re, Complex.re_ofReal_mul] at hh
  exact (div_eq_iff (by norm_num : (2:ℝ) ≠ 0)).mpr (hh.trans (mul_comm _ _))

variable {ι κ : Type*} [Fintype ι] [Fintype κ]

def expansion (x : ι → ℝ) (u : ι → ℂ) : ℂ := ∑ i, (x i : ℂ)*u i

theorem Kernels.quad_expansion (K : Kernels) (x : ι → ℝ) (u : ι → ℂ) :
    K.quad (expansion x u) (expansion x u) =
      ∑ i, x i * ∑ j, K.quad (u i) (u j) * x j := by
  simp only [quad, expansion, map_sum, map_mul, Complex.conj_ofReal, Finset.mul_sum,
    Finset.sum_mul, ← Finset.sum_add_distrib, Complex.re_sum]
  rw [sum_comm]
  refine sum_congr rfl fun i _ ↦ sum_congr rfl fun j _ ↦ ?_
  rw [← Complex.re_mul_ofReal, ← Complex.re_ofReal_mul]
  congr 1
  ring

theorem Kernels.tri_expansion (K : Kernels) (x : κ → ℝ) (y : ι → ℝ)
    (u : κ → ℂ) (v : ι → ℂ) :
    K.tri (expansion x u) (expansion y v) (expansion y v) =
      ∑ e, x e * ∑ i, y i * ∑ j, K.tri (u e) (v i) (v j) * y j := by
  have first (a b : ℂ) : K.tri (expansion x u) a b = ∑ e, x e * K.tri (u e) a b := by
    simp only [tri, expansion, map_sum, map_mul, Complex.conj_ofReal, Finset.mul_sum,
      Finset.sum_mul, ← Finset.sum_add_distrib, div_eq_mul_inv, Complex.re_sum]
    refine sum_congr rfl fun e _ ↦ ?_
    rw [← Complex.re_ofReal_mul]
    congr 1
    ring
  have second (a b : ℂ) : K.tri a (expansion y v) b = ∑ i, y i * K.tri a (v i) b := by
    simp only [tri, expansion, map_sum, map_mul, Complex.conj_ofReal, Finset.mul_sum,
      Finset.sum_mul, ← Finset.sum_add_distrib, div_eq_mul_inv, Complex.re_sum]
    refine sum_congr rfl fun i _ ↦ ?_
    rw [← Complex.re_ofReal_mul]
    congr 1
    ring
  have third (a b : ℂ) : K.tri a b (expansion y v) = ∑ i, K.tri a b (v i) * y i := by
    simp only [tri, expansion, map_sum, map_mul, Complex.conj_ofReal, Finset.mul_sum,
      Finset.sum_mul, ← Finset.sum_add_distrib, div_eq_mul_inv, Complex.re_sum]
    refine sum_congr rfl fun i _ ↦ ?_
    rw [← Complex.re_mul_ofReal]
    congr 1
    ring
  simp_rw [first, second, third]

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
