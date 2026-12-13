import Grothe.Lower.Basic

/-!
# Integer tests for the two Gaussian expectations

For u = X², 2u P(u) - u (a+u) P(u)² is a lower bound for u/(a+u) for
every real polynomial P. Use the even moments of X to price it exactly.

Agent-ID: codex-4db8, #1373.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.RadialTail

namespace Probe

def moment : ℕ → ℤ
  | 0 => 1
  | k+1 => (2*k+1 : ℤ)*moment k

def linear (k : ℕ) : List ℤ → ℤ
  | [] => 0
  | a :: l => a*moment k + linear (k+1) l

def quad (q : List ℤ) (k : ℕ) : List ℤ → ℤ
  | [] => 0
  | a :: l => a*linear k q + quad q (k+1) l

structure Trial where
  den : ℤ
  terms : List ℤ

/-- Propose the quotient using coefficients of the odd Hermite polynomial of
degree 2N+1. The proof of the bound works for any list of integers. -/
def propose (n d : ℤ) (N : ℕ) : Trial :=
  let step (w : ℤ × List ℤ) (j : ℕ) : ℤ × List ℤ :=
    let h := -(w.1*(2*j+3 : ℤ)*(2*j+2 : ℤ))/(2*((N:ℤ)-j))
    let l := -(d^N*w.1) - n*w.2.headD 0/d
    (h, l :: w.2)
  let r := (List.range N).reverse.foldl step (1,[])
  ⟨d^N*r.1 + n*r.2.headD 0/d, r.2⟩

def Trial.price (p : Trial) (a : ℚ) : ℚ :=
  (2*(p.den : ℚ)*linear 1 p.terms - a*quad p.terms 1 p.terms -
    quad p.terms 2 p.terms) / (p.den : ℚ)^2

def p₁ := propose 1 2 35
def p₂ := propose 5041 800 9
def p₃ := propose 100 203 35
def p₄ := propose 5041 812 9

set_option maxHeartbeats 3200000 in
theorem checked :
    p₁.den ≠ 0 ∧ p₂.den ≠ 0 ∧ p₃.den ≠ 0 ∧ p₄.den ≠ 0 ∧
    0.14487 ≤ 0.095*p₁.price (1/2) + 0.895*p₂.price (5041/800) ∧
    0.14623 ≤ 0.095*p₃.price (100/203) + 0.895*p₄.price (5041/812) := by
  decide +kernel

theorem pointwise {x a : ℝ} (p : ℝ) (ha : 0 < a) :
    2*x^2*p - a*x^2*p^2 - x^4*p^2 ≤ x^2/(a+x^2) := by
  rw [le_div_iff₀ (by positivity)]
  linarith only [sq_nonneg (x*(1-(a+x^2)*p))]

end Probe

end Grothe.LowerAnalytic.RadialTail
