import QuantumXY.TiltedPacking
import QuantumXY.CertBase

/-! Round down both endpoint shares using the primal row tolerance. -/
namespace QuantumXY.Refined.Cert

private def shareLo (i j u : ℕ) : ℕ :=
  (189*U-89*i)*u / (100*U+890-89*j)

def tiltLo (i j k u w : ℕ) : ℕ := min (shareLo i j u) (shareLo i k w)

private lemma shareLo_le {i j u : ℕ} {t y a q : ℝ}
    (ht : 1+t ≤ val i) (hy : val j ≤ y) (hu : val u ≤ q)
    (ha : y-1/100000 ≤ a) (hi : i ≤ 2*U) (hj : j ≤ U) (ha1 : a ≤ 1) :
    val (shareLo i j u) ≤ q*(100-89*t)/(100-89*a) := by
  have xeq : val (189*U-89*i) = 189-89*val i := by
    rw [val_eq, Nat.cast_sub (show 89*i ≤ 189*U by omega), val_eq]
    norm_num [U]
    ring
  have yeq : val (100*U+890-89*j) = 100+89/100000-89*val j := by
    rw [val_eq, Nat.cast_sub (show 89*j ≤ 100*U+890 by omega), val_eq]
    norm_num [U]
    ring
  have hx : val (189*U-89*i) ≤ 100-89*t := by linarith only [ht, xeq]
  have hd : 100-89*a ≤ val (100*U+890-89*j) := by linarith only [hy, ha, yeq]
  refine (le_div_iff₀ (by linarith only [ha1] : 0 < 100-89*a)).mpr ?_
  refine (mul_le_mul_of_nonneg_left hd (val_nonneg _)).trans (le_trans ?_
    (mul_le_mul hu hx (val_nonneg _) ((val_nonneg _).trans hu)))
  have h := (Nat.cast_le (α := ℝ)).mpr (Nat.div_mul_le_self ((189*U-89*i)*u) (100*U+890-89*j))
  simp only [shareLo, val_eq]
  rw [Nat.cast_mul, Nat.cast_mul] at h
  linarith only [h]

theorem tiltLo_le {i j k u w : ℕ} {t y v a b q r : ℝ}
    (ht : 1+t ≤ val i) (hy : val j ≤ y) (hv : val k ≤ v) (hu : val u ≤ q) (hw : val w ≤ r)
    (ha : y-1/100000 ≤ a) (hb : v-1/100000 ≤ b)
    (hi : i ≤ 2*U) (hj : j ≤ U) (hk : k ≤ U) (ha1 : a ≤ 1) (hb1 : b ≤ 1) :
    val (tiltLo i j k u w) ≤ tiltShare t a b q r :=
  le_min ((val_mono (min_le_left _ _)).trans (shareLo_le ht hy hu ha hi hj ha1))
    ((val_mono (min_le_right _ _)).trans (shareLo_le ht hv hw hb hi hk hb1))

variable {V R : Type*} [Fintype V] [NormedAddCommGroup R] [InnerProductSpace ℝ R]
  (G : Graph V) {v : V → R}

lemma tilt_row_lower (y : V → ℝ) (hv : ∀ i, ‖v i‖ = 1) (i : V) :
    y i-G.err y v i ≤ G.localX v i := by
  have hh := abs_real_inner_le_norm (v i) (G.action y v i)
  rw [hv, one_mul, abs_le] at hh
  have h := hh.2
  unfold Graph.action at h
  rw [inner_add_right, real_inner_smul_right, real_inner_self_eq_norm_sq, hv, G.inner_nbr] at h
  unfold Graph.err Graph.action
  linarith only [h]

end QuantumXY.Refined.Cert
