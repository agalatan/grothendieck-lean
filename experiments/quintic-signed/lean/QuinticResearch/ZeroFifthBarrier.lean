import Grothe.Lower.EnvelopeTight
import Mathlib.Tactic.Linarith

/-! A one-amplitude certificate for every zero-fifth comparison in this fixed
sparse and high-amplitude Rice schedule. Its two prices are affine in the
first-chaos weight and coincide at weight one. Agent-ID: codex-a7c4 -/
set_option warningAsError true
namespace Grothe.Lower.ZeroFifthBarrier

/-- A rational amplitude inside the row-13 plateau of the sparse schedule. -/
def contact : ℚ := 885773796896554/10^15
def barrier : ℚ := 71324854461720/10^14
private def ν : ℚ := 47/2000
private def μ : ℚ := 886226925452759/10^15
private def piUpper : ℚ := 78539816339744831/25000000000000000
private def row : EnvRow := envRowsTight[12]'(by decide)

def sparsePrice : ℚ := (1-ν)*(contact^2-2*row.ell*contact+row.C)+ν
def ricePrice : ℚ := ν+piUpper/4*((1-ν)-(63/80)/8)+(1-ν)*(μ-contact)^2+
  2*(149/1000)*μ*(μ-contact)+1/10^52

/-- Every switch selects at least one of these two prices at the fixed point.
Thus no retuning of the weight or switch within these two formulas can certify
a cap at most `barrier`. This statement concerns the pricing formulas. -/
theorem all_weights {w : ℝ} (hw : 0 ≤ w) :
    (barrier:ℝ) < min ((1-w)*(sparsePrice:ℝ)+w*((contact:ℝ)^2))
                      ((1-w)*(ricePrice:ℝ)+w*((contact:ℝ)^2)) := by
  have evidence : barrier < sparsePrice ∧ barrier < ricePrice ∧
      sparsePrice ≤ contact^2 ∧ ricePrice ≤ contact^2 := by decide +kernel
  obtain ⟨hs,hr,hs',hr'⟩ := evidence
  have aux (p : ℚ) (hp : barrier < p) (hp' : p ≤ contact^2) :
      (barrier:ℝ) < (1-w)*(p:ℝ)+w*((contact:ℝ)^2) := by
    have p₀ := (Rat.cast_lt (K:=ℝ)).mpr hp
    have p₁ : (p:ℝ) ≤ (contact:ℝ)^2 := by exact_mod_cast hp'
    nlinarith only [p₀,mul_nonneg hw (sub_nonneg.mpr p₁)]
  exact lt_min (aux _ hs hs') (aux _ hr hr')

end Grothe.Lower.ZeroFifthBarrier
#print axioms Grothe.Lower.ZeroFifthBarrier.all_weights
