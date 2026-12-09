import Grothe.LowerAnalytic.HalfTiltSectorAllowance

/-!
# Every perturbation is represented in the bounded coordinates

Invert the two triangular blocks before choosing the common scale.
The proof separates the zero vector so no division by a vanishing
scale is required.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector

open MeasureTheory Grothe.Lower Real
open scoped ComplexConjugate

noncomputable section

private theorem coordinates (u v p d e : ℂ) :
    ∃ x : Fin 10 → ℝ, pair x 0 2 = u ∧ pair x 1 3 = v ∧
      pair x 4 7 = p ∧ pair x 5 8 = d ∧ pair x 6 9 = e := by
  refine ⟨![u.re, v.re, u.im, v.im, p.re, d.re, e.re, p.im, d.im, e.im], ?_⟩
  exact ⟨Complex.re_add_im u, Complex.re_add_im v, Complex.re_add_im p,
    Complex.re_add_im d, Complex.re_add_im e⟩

private theorem nc {q : ℚ} (h : 0 < q) : (q : ℂ) ≠ 0 := by exact_mod_cast h.ne'

theorem frame_onto {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    ∃ x, rebuild a (d 0) 1 x = d := by
  obtain ⟨ha',hc,hp,hd,he,_⟩ := frame_valid ha
  let m := frame a
  let v := d 2 / (m.ec : ℂ)
  let t := d 4 / (m.oc : ℂ)
  obtain ⟨x,h₁,h₂,h₃,h₄,h₅⟩ := coordinates
    ((d 1 - (m.eb : ℂ)*conj v) / (m.ea : ℂ)) v
    ((d 3 - ((a.α : ℝ) : ℂ)*d 4 - (m.ob : ℂ)*t) / (m.oa : ℂ)) t
    (d 5 / (m.od : ℂ))
  have eq₄ : rebuild a (d 0) 1 x 4 = d 4 := by
    rw [rebuild_four, Complex.ofReal_one, one_mul, h₄]
    exact mul_div_cancel₀ _ (nc hd)
  refine ⟨x, funext fun i => ?_⟩
  fin_cases i <;> dsimp only [Fin.isValue]
  · exact rebuild_zero ..
  · change rebuild a (d 0) 1 x 1 = d 1
    rw [rebuild_one, Complex.ofReal_one, one_mul, h₁, h₂, mul_div_cancel₀ _ (nc ha')]
    exact sub_add_cancel _ _
  · change rebuild a (d 0) 1 x 2 = d 2
    rw [rebuild_two, Complex.ofReal_one, one_mul, h₂]
    exact mul_div_cancel₀ _ (nc hc)
  · have hh := rebuild_three a (d 0) 1 x
    rw [eq₄, Complex.ofReal_one, one_mul, h₃, h₄, mul_div_cancel₀ _ (nc hp), sub_add_cancel] at hh
    exact sub_left_inj.mp hh
  · exact eq₄
  · change rebuild a (d 0) 1 x 5 = d 5
    rw [rebuild_five, Complex.ofReal_one, one_mul, h₅]
    exact mul_div_cancel₀ _ (nc he)

private theorem pair_div (x : Fin 10 → ℝ) (s : ℝ) (i j : Fin 10) :
    pair (fun k => x k / s) i j = pair x i j / (s : ℂ) := by
  simp only [pair, Complex.ofReal_div]
  ring

private theorem scale (a : TiltRow) (w : ℂ) (x : Fin 10 → ℝ) {s : ℝ} (hs : 0 < s) :
    rebuild a w s (fun i => x i/s) = rebuild a w 1 x := by
  have hn := Complex.ofReal_ne_zero.mpr hs.ne'
  funext i
  fin_cases i <;> simp [rebuild, pair_div, map_div₀] <;> field_simp

theorem normalize {a : TiltRow} (ha : a ∈ profiles) (d : Fin 6 → ℂ) :
    ∃ (s : ℝ) (x : Fin 10 → ℝ), 0 ≤ s ∧ (∑ i, x i ^ 2) = 1 ∧
      rebuild a (d 0) s x = d ∧ s^2 ≤ allowance a d := by
  obtain ⟨x,hx⟩ := frame_onto ha d
  have hh := allowance_unit ha (d 0) x
  rw [hx] at hh
  have hn : 0 ≤ ∑ i, x i^2 := Finset.sum_nonneg fun _ _ => sq_nonneg _
  rcases hn.eq_or_lt with hz | hp
  · have he (i : Fin 10) : x i = 0 := by
      have h := Finset.single_le_sum (f := fun j => x j^2) (fun _ _ => sq_nonneg _)
        (Finset.mem_univ i)
      nlinarith only [h, hz, sq_nonneg (x i)]
    refine ⟨0, fun i => if i = 0 then 1 else 0, le_rfl, ?_, ?_, by simpa using hz.le.trans hh⟩
    · simp
    · apply Eq.trans _ hx
      simp [rebuild, pair, he]
  let s := √(∑ i, x i^2)
  have hs : 0 < s := Real.sqrt_pos.mpr hp
  have hs' : s^2 = ∑ i, x i^2 := Real.sq_sqrt hn
  refine ⟨s, fun i => x i/s, hs.le, ?_, (scale a (d 0) x hs).trans hx, hs'.le.trans hh⟩
  simp only [div_pow, ← Finset.sum_div, hs', div_self hp.ne']

end

end Grothe.LowerAnalytic.HalfTilt.Sector
