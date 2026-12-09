import Grothe.LowerAnalytic.HalfTiltSliceLaws
import Grothe.LowerAnalytic.HalfTiltSliceColumns

/-!
# The pointwise physical kernels

This identifies the actual signed profiles with the same integrals
that appear in the interval estimates. Both identities hold at every
nonnegative squared radius and for every real insertion scale.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.SliceParam

open Holomorphic Set MeasureTheory Real Filter

noncomputable section

variable {P : SliceParam} {v : ℝ} {f g : ℝ → ℝ}

theorem Good.physical₁ (h : P.Good) (p : Profile)
    (he : ∀ t, 0 ≤ t → p.ell t = h.law₁ t)
    (hd : ∀ t, 0 ≤ t → p.d t = (h.project P.invSq' t + h.jet t/2) / π)
    (v u : ℝ) (hv : 0 ≤ v) : h.first v u = p.physical v u := by
  obtain ⟨hl,hr⟩ := h.law₁_derivs p he hv
  have ha := (h.eval_integrable P.radial'_raw hv).const_mul 2
  have hb := h.eval_integrable P.slope_raw hv
  have hc := (h.eval_integrable P.radial''_raw hv).const_mul 2
  have hm := h.eval_integrable P.curvature_raw hv
  have hi := h.eval_integrable P.inv'_raw hv
  have hj := (h.divided_integral hv).1.div_const 2
  have eq (y : ℝ) := h.column₁ (h.radius_nonneg hv y) u
  rw [first, Profile.physical, hl, hr, hd v hv]
  simp_rw [eq]
  unfold project jet
  unfold eval at *
  rw [integral_sub ((ha.sub' hb).sub' ((hc.sub' hm).const_mul u)) (hi.fun_add hj),
    integral_sub (ha.sub' hb) ((hc.sub' hm).const_mul u), integral_add hi hj,
    integral_sub ha hb, integral_const_mul u, integral_sub hc hm]
  simp only [integral_const_mul, integral_div]
  ring

theorem Good.physical₂ (h : P.Good) (q : Profile)
    (he : ∀ t, 0 ≤ t → q.ell t = h.law₂ t)
    (hd : ∀ t, 0 ≤ t → q.d t = (-h.project P.widthWeight t / √2 + P.rho*h.jet t/2) / π)
    (v u : ℝ) (hv : 0 ≤ v) : h.second v u = q.physical v u := by
  obtain ⟨hl,hr⟩ := h.law₂_derivs q he hv
  have ha := (h.eval_integrable P.radial'_raw hv).const_mul 2
  have hb := (h.eval_integrable P.width_raw hv).const_mul 2
  have hc := (h.eval_integrable P.radial''_raw hv).const_mul 2
  have hm := (h.eval_integrable P.width'_raw hv).const_mul 2
  have hi := (h.eval_integrable P.slope_raw hv).const_mul (P.rho : ℝ)
  have hj := (h.eval_integrable P.curvature_raw hv).const_mul (P.rho : ℝ)
  have hw : IntegrableOn (fun y => -(h.eval P.widthWeight v y) / √2) (Ioi 0) :=
    (h.eval_integrable P.width_raw hv).neg.div_const (√2)
  have hz := ((h.divided_integral hv).1.const_mul (P.rho : ℝ)).div_const 2
  have hp := ((ha.fun_add hb).div_const (√2)).fun_add hi
  have hq := ((hc.fun_add hm).div_const (√2)).fun_add hj
  have eq (y : ℝ) := h.column₂ (h.radius_nonneg hv y) u
  rw [second, Profile.physical, hl, hr, hd v hv]
  simp_rw [eq]
  unfold project jet
  unfold eval at *
  rw [integral_sub (hp.sub' (hq.const_mul u)) (hw.fun_add hz), integral_sub hp (hq.const_mul u),
    integral_add hw hz, integral_const_mul u, integral_add ((ha.fun_add hb).div_const (√2)) hi,
    integral_add ((hc.fun_add hm).div_const (√2)) hj]
  simp only [integral_div, integral_add ha hb, integral_add hc hm, integral_const_mul, integral_neg]
  ring

end

end Grothe.LowerAnalytic.HalfTilt.SliceParam
