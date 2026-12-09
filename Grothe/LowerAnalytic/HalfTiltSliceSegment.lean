import Grothe.LowerAnalytic.HalfTiltSliceAverage
import Grothe.LowerAnalytic.HalfTiltSliceDilate
import Grothe.LowerAnalytic.HalfTiltSliceRegular

/-!
# A regular primitive for the divided difference

The derivative of the averaged marginal is the divided-difference
column with its exact normalization. The same average recovers the
undifferentiated marginal by the fundamental theorem of calculus.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

private theorem linear_bound {x y M N : ℝ} (a b : ℝ) (hx : |x| ≤ M) (hy : |y| ≤ N) :
    |a*x + b*y| ≤ |a| * M + |b| * N := by
  refine (abs_add_le _ _).trans ?_
  rw [abs_mul, abs_mul]
  exact add_le_add (mul_le_mul_of_nonneg_left hx (abs_nonneg _))
    (mul_le_mul_of_nonneg_left hy (abs_nonneg _))

def combine (p q : Profile) (a b : ℝ) : Profile where
  h := fun v => a*p.h v + b*q.h v
  d := fun v => a*p.d v + b*q.d v
  d₂ := fun v => a*p.d₂ v + b*q.d₂ v
  d₃ := fun v => a*p.d₃ v + b*q.d₃ v
  first := fun v => ((p.first v).const_mul a).add ((q.first v).const_mul b)
  second := fun v => ((p.second v).const_mul a).add ((q.second v).const_mul b)
  third := fun v => ((p.third v).const_mul a).add ((q.third v).const_mul b)
  cont := (continuous_const.mul p.cont).add (continuous_const.mul q.cont)
  bound := |a| * p.bound + |b| * q.bound
  b₀ := fun v => linear_bound a b (p.b₀ v) (q.b₀ v)
  b₁ := fun v => linear_bound a b (p.b₁ v) (q.b₁ v)
  b₂ := fun v => linear_bound a b (p.b₂ v) (q.b₂ v)
  b₃ := fun v => linear_bound a b (p.b₃ v) (q.b₃ v)

def Good.jet (h : P.Good) (v : ℝ) := ∫ y in Ioi 0, P.divided (h.radius v y)

theorem Good.segment_profile (h : P.Good) :
    ∃ p : Profile, ∀ v, 0 ≤ v →
      p.h v + 2*v*p.d v = h.marginal v ∧ p.d v = -h.jet v / π := by
  obtain ⟨q,hq⟩ := h.marginal_profile
  refine ⟨averageProfile q, fun v hv => ⟨(average_identity q.first q.cont_d v).trans
    (hq v hv).1, ?_⟩⟩
  change average 2 q.d v = _
  rw [average, jet, (h.divided_integral hv).2, ← integral_neg, ← integral_div]
  refine integral_congr_ae (Eventually.of_forall fun z => ?_)
  dsimp only
  rw [(hq (z^2*v) (by positivity)).2]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
