import QuantumXY.Menu

/-! A fixed bid when the second endpoint has a small row value.
Its charge is nonpositive even with totalized division at r = 0. -/
noncomputable section
namespace QuantumXY.Refined

lemma small_row_score {t q r y v : ℝ} (ht : 3/10 ≤ t) (ht1 : t ≤ 1) (hq : 4/10 ≤ q) (hr : 0 ≤ r)
    (hy : y ≤ 1) (hv : v ≤ 5/100) : 1/10 ≤ score t q r y v := by
  apply le_trans _ (bid_le 200 t q r y v)
  have hs : lossK 200 = 1/13 := by norm_num [lossK]
  have hb : boostK 200 = 5/13 := by norm_num [boostK]
  have hc : 63/100 ≤ Cert.curve t := by
    unfold Cert.curve
    linarith only [sq_nonneg t, sq_nonneg (t^2), sq_nonneg (t^3),
      sq_nonneg (t^4), sq_nonneg (t^5)]
  have hu : charge (1/13) y / q ≤ 17/100 := by
    apply (div_le_iff₀ (by linarith only [hq] : 0 < q)).mpr
    unfold charge unitCost α
    linarith only [hy, hq]
  have hw : charge (1/13) v / r ≤ 0 := by
    rw [div_eq_mul_inv]
    apply mul_nonpos_of_nonpos_of_nonneg _ (inv_nonneg.mpr hr)
    unfold charge unitCost α
    linarith only [hv]
  have he : 17/1000 ≤ charge (1/13) t := by
    unfold charge unitCost α
    linarith only [ht]
  rw [bid, hs, hb]
  linarith only [hu, hw, he, hc, sq_le_sq' (by linarith only [ht] : -1 ≤ t) ht1]

end QuantumXY.Refined
