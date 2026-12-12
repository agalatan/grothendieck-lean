import Grothe.Upper.Rounding.SchurHardy

set_option warningAsError true

/-!
# The Gaussian Schur denominator of a diagonal covariance

For a diagonal complex symmetric covariance `R = diag(a, b)` the Gaussian Schur denominator
`gaussDenominator R j` (`Grothe/Upper/Rounding/SchurHardy.lean`) is `16 j²` times the product of
the two singularity-free one-dimensional factors
`(1 − j − w)(1 + y² − j u) / (1 − j s)` of `a` and of `b`, where for `r = x + i y`
`u = 1 − x² + y²`, `w = y²/u`, `s = u + 4x²w` (`gaussDen_diag_pair`). The one-dimensional
computation is `diag1_core`. This covers reflected channels whose two coordinates carry different
covariances, such as `(−R_p(t), R_r(t))`.

Agent-ID: claude-b9ee
-/

namespace Grothe.Upper

open Complex
open Sym2R SchurKernel SchurMain GaussianAmplitude

/-- The one-dimensional factor of a diagonal entry `r = x + i y`. -/
noncomputable def diag1Factor (r : ℂ) (j : ℝ) : ℝ :=
  (1 - j - r.im ^ 2 / (1 - r.re ^ 2 + r.im ^ 2)) * (1 + r.im ^ 2 - j * (1 - r.re ^ 2 + r.im ^ 2)) /
    (1 - j * ((1 - r.re ^ 2 + r.im ^ 2) +
      4 * r.re ^ 2 * (r.im ^ 2 / (1 - r.re ^ 2 + r.im ^ 2))))

/-- One coordinate of a diagonal covariance: positivity of the reduced quantities and the value of
its contribution to the Schur denominator. -/
theorem diag1_core (r : ℂ) {j : ℝ}
    (hu : 0 < 1 - r.re ^ 2 + r.im ^ 2)
    (hden : 0 < 1 - j * (1 - r.re ^ 2 + r.im ^ 2 +
      4 * r.re ^ 2 * (r.im ^ 2 / (1 - r.re ^ 2 + r.im ^ 2))))
    (ht : 0 < (1 - 2 * j - r.im ^ 2 / (1 - r.re ^ 2 + r.im ^ 2)) +
      j ^ 2 * (1 - r.re ^ 2 + r.im ^ 2 +
        4 * r.re ^ 2 * (r.im ^ 2 / (1 - r.re ^ 2 + r.im ^ 2)))) :
    1 - r ^ 2 ≠ 0 ∧ 0 < ((1 - r ^ 2)⁻¹).re - j ∧
      0 < ((1 - r ^ 2)⁻¹).re - j - ((r * (1 - r ^ 2)⁻¹).re) ^ 2 / (((1 - r ^ 2)⁻¹).re - j) ∧
      Complex.normSq (1 - r ^ 2) * (((1 - r ^ 2)⁻¹).re - j) *
        (((1 - r ^ 2)⁻¹).re - j - ((r * (1 - r ^ 2)⁻¹).re) ^ 2 / (((1 - r ^ 2)⁻¹).re - j) + j) *
        (((1 - r ^ 2)⁻¹).re - j + ((r * (1 - r ^ 2)⁻¹).im) ^ 2 / (((1 - r ^ 2)⁻¹).re - j) + j) =
      diag1Factor r j := by
  unfold diag1Factor
  set x := r.re
  set y := r.im
  set u := 1 - x ^ 2 + y ^ 2
  set w := y ^ 2 / u
  set s := u + 4 * x ^ 2 * w
  have hu' : 0 < u := hu
  set N : ℝ := u ^ 2 + 4 * x ^ 2 * y ^ 2
  have hN_eq : N = u * s := by dsimp only [N, s, w]; field_simp [hu'.ne']
  have hN_pos : 0 < N := by nlinarith [sq_nonneg (2 * x * y)]
  have hre1mr2 : (1 - r ^ 2).re = u := by
    simp only [Complex.sub_re, Complex.one_re, sq, Complex.mul_re, u, x, y]; ring
  have him1mr2 : (1 - r ^ 2).im = -2 * x * y := by
    simp only [Complex.sub_im, Complex.one_im, sq, Complex.mul_im, x, y]; ring
  have hnorm_det : Complex.normSq (1 - r ^ 2) = N := by
    rw [Complex.normSq_apply, hre1mr2, him1mr2]; dsimp only [N]; ring
  have hdet_ne : 1 - r ^ 2 ≠ 0 := fun h0 => by rw [h0, map_zero] at hnorm_det; linarith
  have hinv_re : ((1 - r ^ 2)⁻¹).re = u / N := by
    rw [Complex.inv_re, hnorm_det, hre1mr2]
  have hC_re : (r * (1 - r ^ 2)⁻¹).re = x * (1 - x ^ 2 - y ^ 2) / N := by
    rw [Complex.mul_re, Complex.inv_re, Complex.inv_im, hnorm_det, hre1mr2, him1mr2]
    dsimp only [u, x, y]; ring
  have hC_im : (r * (1 - r ^ 2)⁻¹).im = y * (1 + x ^ 2 + y ^ 2) / N := by
    rw [Complex.mul_im, Complex.inv_re, Complex.inv_im, hnorm_det, hre1mr2, him1mr2]
    dsimp only [u, x, y]; ring
  rw [hinv_re, hC_re, hC_im, hnorm_det]
  set za : ℝ := u / N - j
  set cra : ℝ := x * (1 - x ^ 2 - y ^ 2) / N
  set cia : ℝ := y * (1 + x ^ 2 + y ^ 2) / N
  have hs_pos : 0 < s := by nlinarith [hN_eq]
  have hza_eq : za = (1 - j * s) / s := by
    dsimp only [za]; rw [hN_eq]; field_simp [hu'.ne', hs_pos.ne']
  have hza_pos : 0 < za := by rw [hza_eq]; exact div_pos hden hs_pos
  have hkey1 : u ^ 2 - x ^ 2 * (1 - x ^ 2 - y ^ 2) ^ 2 = (1 - x ^ 2) * N := by
    dsimp only [N, u]; ring
  have hkey2 : u ^ 2 + y ^ 2 * (1 + x ^ 2 + y ^ 2) ^ 2 = (1 + y ^ 2) * N := by
    dsimp only [N, u]; ring
  have h1mx2 : 1 - x ^ 2 = (1 - w) * u := by
    have hu_ne : u ≠ 0 := hu'.ne'
    dsimp only [w]; field_simp; dsimp only [u]; ring
  have hza2_cra2 : N ^ 2 * (za ^ 2 - cra ^ 2) = ((1 - 2 * j - w) + j ^ 2 * s) * u * N := by
    have h1 : N ^ 2 * (za ^ 2 - cra ^ 2) =
        (u ^ 2 - x ^ 2 * (1 - x ^ 2 - y ^ 2) ^ 2) - 2 * j * u * N + j ^ 2 * N ^ 2 := by
      dsimp only [za, cra]; field_simp [hN_pos.ne']; ring
    rw [h1, hkey1, h1mx2, hN_eq]; ring
  have hta_id : (za - cra ^ 2 / za) * za = ((1 - 2 * j - w) + j ^ 2 * s) * u / N := by
    have h1 : (za - cra ^ 2 / za) * za = za ^ 2 - cra ^ 2 := by field_simp [hza_pos.ne']
    rw [h1]
    have hN2 : N ^ 2 ≠ 0 := pow_ne_zero 2 hN_pos.ne'
    have h2 : (za ^ 2 - cra ^ 2) * N ^ 2 = (((1 - 2 * j - w) + j ^ 2 * s) * u / N) * N ^ 2 := by
      rw [mul_comm, hza2_cra2]; field_simp [hN_pos.ne']
    exact mul_right_cancel₀ hN2 h2
  have hta_pos : 0 < za - cra ^ 2 / za := by
    have h1 : 0 < (za - cra ^ 2 / za) * za := by
      rw [hta_id]; exact div_pos (mul_pos ht hu') hN_pos
    exact (pos_iff_pos_of_mul_pos h1).2 hza_pos
  refine ⟨hdet_ne, hza_pos, hta_pos, ?_⟩
  have hfac1 : N * (za ^ 2 - cra ^ 2 + j * za) = (1 - j - w) * u := by
    have h1 : N ^ 2 * (za ^ 2 - cra ^ 2 + j * za) =
        (u ^ 2 - x ^ 2 * (1 - x ^ 2 - y ^ 2) ^ 2) - j * u * N := by
      dsimp only [za, cra]; field_simp [hN_pos.ne']; ring
    have h2 : N * (N * (za ^ 2 - cra ^ 2 + j * za)) = N * ((1 - j - w) * u) := by
      calc N * (N * (za ^ 2 - cra ^ 2 + j * za))
          = N ^ 2 * (za ^ 2 - cra ^ 2 + j * za) := by ring
        _ = (1 - x ^ 2) * N - j * u * N := by rw [h1, hkey1]
        _ = N * ((1 - j - w) * u) := by rw [h1mx2]; ring
    exact mul_left_cancel₀ hN_pos.ne' h2
  have hfac2 : N * (za ^ 2 + cia ^ 2 + j * za) = 1 + y ^ 2 - j * u := by
    have h1 : N ^ 2 * (za ^ 2 + cia ^ 2 + j * za) =
        (u ^ 2 + y ^ 2 * (1 + x ^ 2 + y ^ 2) ^ 2) - j * u * N := by
      dsimp only [za, cia]; field_simp [hN_pos.ne']; ring
    have h2 : N * (N * (za ^ 2 + cia ^ 2 + j * za)) = N * (1 + y ^ 2 - j * u) := by
      calc N * (N * (za ^ 2 + cia ^ 2 + j * za))
          = N ^ 2 * (za ^ 2 + cia ^ 2 + j * za) := by ring
        _ = (1 + y ^ 2) * N - j * u * N := by rw [h1, hkey2]
        _ = N * (1 + y ^ 2 - j * u) := by ring
    exact mul_left_cancel₀ hN_pos.ne' h2
  have hNza : N * za = u * (1 - j * s) := by rw [hza_eq, hN_eq]; field_simp [hs_pos.ne']
  have halg1 : N * za * (za - cra ^ 2 / za + j) * (za + cia ^ 2 / za + j) =
      ((N * (za ^ 2 - cra ^ 2 + j * za)) * (N * (za ^ 2 + cia ^ 2 + j * za))) / (N * za) := by
    field_simp [hza_pos.ne', hN_pos.ne']
  have hfrac : (((1 - j - w) * u) * (1 + y ^ 2 - j * u)) / (u * (1 - j * s)) =
      (1 - j - w) * (1 + y ^ 2 - j * u) / (1 - j * s) := by
    rw [show ((1 - j - w) * u) * (1 + y ^ 2 - j * u) =
          u * ((1 - j - w) * (1 + y ^ 2 - j * u)) by ring,
        mul_div_mul_left _ _ hu'.ne']
  rw [halg1, hfac1, hfac2, hNza, hfrac]

/-- **Schur denominator of a diagonal covariance** `diag(a, b)`: the product of the two
one-dimensional factors. -/
theorem gaussDen_diag_pair (a b : ℂ) {j : ℝ}
    (hua : 0 < 1 - a.re ^ 2 + a.im ^ 2)
    (hdena : 0 < 1 - j * (1 - a.re ^ 2 + a.im ^ 2 +
      4 * a.re ^ 2 * (a.im ^ 2 / (1 - a.re ^ 2 + a.im ^ 2))))
    (hta : 0 < (1 - 2 * j - a.im ^ 2 / (1 - a.re ^ 2 + a.im ^ 2)) +
      j ^ 2 * (1 - a.re ^ 2 + a.im ^ 2 +
        4 * a.re ^ 2 * (a.im ^ 2 / (1 - a.re ^ 2 + a.im ^ 2))))
    (hub : 0 < 1 - b.re ^ 2 + b.im ^ 2)
    (hdenb : 0 < 1 - j * (1 - b.re ^ 2 + b.im ^ 2 +
      4 * b.re ^ 2 * (b.im ^ 2 / (1 - b.re ^ 2 + b.im ^ 2))))
    (htb : 0 < (1 - 2 * j - b.im ^ 2 / (1 - b.re ^ 2 + b.im ^ 2)) +
      j ^ 2 * (1 - b.re ^ 2 + b.im ^ 2 +
        4 * b.re ^ 2 * (b.im ^ 2 / (1 - b.re ^ 2 + b.im ^ 2)))) :
    let R : Sym2C := ⟨a, 0, b⟩
    (Z (Bj R j)).PD ∧ (T (Bj R j) R.Cmat).PD ∧
      gaussDenominator R j = 16 * j ^ 2 * (diag1Factor a j * diag1Factor b j) := by
  intro R
  obtain ⟨hna, hza, hta', hva⟩ := diag1_core a hua hdena hta
  obtain ⟨hnb, hzb, htb', hvb⟩ := diag1_core b hub hdenb htb
  set za := ((1 - a ^ 2)⁻¹).re - j
  set zb := ((1 - b ^ 2)⁻¹).re - j
  set cra := (a * (1 - a ^ 2)⁻¹).re
  set crb := (b * (1 - b ^ 2)⁻¹).re
  set cia := (a * (1 - a ^ 2)⁻¹).im
  set cib := (b * (1 - b ^ 2)⁻¹).im
  have hdetIm : R.detIm = (1 - a ^ 2) * (1 - b ^ 2) := by
    simp only [Sym2C.detIm, Sym2C.sq, R]; ring
  have hA : R.Amat = ⟨(1 - a ^ 2)⁻¹, 0, (1 - b ^ 2)⁻¹⟩ := by
    simp only [Sym2C.Amat, hdetIm]
    simp only [Sym2C.sq, R]
    congr 1
    · field_simp; ring
    · simp
    · field_simp; ring
  have hC : R.Cmat = ⟨a * (1 - a ^ 2)⁻¹, 0, b * (1 - b ^ 2)⁻¹⟩ := by
    simp only [Sym2C.Cmat, hA, R]; congr 1 <;> ring
  have hZ_eq : Z (Bj R j) = ⟨za, 0, zb⟩ := by
    simp only [Z, Bj, SchurKernel.re, hA, za, zb]
    congr 1
  have hreC : SchurKernel.re R.Cmat = ⟨cra, 0, crb⟩ := by
    simp only [SchurKernel.re, hC, cra, crb, Complex.zero_re]
  have himC : SchurKernel.im R.Cmat = ⟨cia, 0, cib⟩ := by
    simp only [SchurKernel.im, hC, cia, cib, Complex.zero_im]
  have hZ_det : (Z (Bj R j)).det = za * zb := by rw [hZ_eq]; simp [det]
  have hKr : Kr (Bj R j) R.Cmat = ⟨cra ^ 2 / za, 0, crb ^ 2 / zb⟩ := by
    simp only [Kr, hZ_eq, hreC, det, adj, sand, smul]
    congr 1 <;> (field_simp; ring)
  have hKi : Ki (Bj R j) R.Cmat = ⟨cia ^ 2 / za, 0, cib ^ 2 / zb⟩ := by
    simp only [Ki, hZ_eq, himC, det, adj, sand, smul]
    congr 1 <;> (field_simp; ring)
  have hT_eq : T (Bj R j) R.Cmat = ⟨za - cra ^ 2 / za, 0, zb - crb ^ 2 / zb⟩ := by
    simp only [T, hZ_eq, hKr, add, smul]; congr 1 <;> ring
  have hE_eq : E (Bj R j) R.Cmat =
      ⟨(cra ^ 2 + cia ^ 2) / (2 * za), 0, (crb ^ 2 + cib ^ 2) / (2 * zb)⟩ := by
    simp only [E, hKr, hKi, add, smul]
    congr 1
    · field_simp
    · ring
    · field_simp
  refine ⟨?_, ?_, ?_⟩
  · rw [hZ_eq]; exact ⟨hza, by simp only [det]; nlinarith [mul_pos hza hzb]⟩
  · rw [hT_eq]; exact ⟨hta', by simp only [det]; nlinarith [mul_pos hta' htb']⟩
  · have hTJ : (shifted (T (Bj R j) R.Cmat) j).det =
        (za - cra ^ 2 / za + j) * (zb - crb ^ 2 / zb + j) := by
      rw [hT_eq]; simp [shifted, det]
    have hTEJ : (shifted (add (T (Bj R j) R.Cmat) (smul 2 (E (Bj R j) R.Cmat))) j).det =
        (za + cia ^ 2 / za + j) * (zb + cib ^ 2 / zb + j) := by
      have hea : za - cra ^ 2 / za + 2 * ((cra ^ 2 + cia ^ 2) / (2 * za)) + j =
          za + cia ^ 2 / za + j := by field_simp; ring
      have heb : zb - crb ^ 2 / zb + 2 * ((crb ^ 2 + cib ^ 2) / (2 * zb)) + j =
          zb + cib ^ 2 / zb + j := by field_simp; ring
      rw [hT_eq, hE_eq]
      simp only [shifted, add, smul, det, mul_zero, add_zero, zero_pow two_ne_zero, sub_zero]
      rw [hea, heb]
    have hnorm : ‖R.detIm‖ ^ 2 = Complex.normSq (1 - a ^ 2) * Complex.normSq (1 - b ^ 2) := by
      rw [hdetIm, norm_mul, mul_pow, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq]
    rw [gaussDenominator, hnorm, hZ_det, hTJ, hTEJ, ← hva, ← hvb]
    ring

end Grothe.Upper
