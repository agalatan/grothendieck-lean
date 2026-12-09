import Grothe.LowerAnalytic.ComplexGaussianCore
import Grothe.LowerAnalytic.HalfTiltSectorPair
import Grothe.LowerAnalytic.HalfTiltSectorPanelBlock

/-!
# Integrating the two blocks of the paired price

The cubic term has multiplicity one on the even block and multiplicity
three on the odd block. Both matrix bounds use the same even direction.
Their right sides add to the common bound times the total squared norm.

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt.Sector.Panel

open MeasureTheory GrotheKernel Finset

noncomputable section

variable {n : ℕ}

/-- The entries are the integrals of the quadratic and symmetric cubic kernels. -/
def Represents (K : ℂ → Kernels) (e : Fin 4 → ℂ → ℂ) (v : Fin n → ℂ → ℂ)
    (fac w : ℝ) (A : Matrices n ℝ) : Prop :=
  (∀ i j, Integrable (fun z ↦ (K z).quad (v i z) (v j z)) gaussC ∧
    (∫ z, (K z).quad (v i z) (v j z) ∂gaussC) = eval (A.M i j) w) ∧
  (∀ k i j, Integrable (fun z ↦ (K z).tri (e k z) (v i z) (v j z)) gaussC ∧
    fac * (∫ z, (K z).tri (e k z) (v i z) (v j z) ∂gaussC) = eval (A.C k i j) w)

def paired (K : ℂ → Kernels) (e : Fin 4 → ℂ → ℂ) (o : Fin 6 → ℂ → ℂ)
    (s : ℝ) (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (z : ℂ) : ℝ :=
  let u := expansion x (fun i ↦ e i z)
  let v := expansion y (fun i ↦ o i z)
  ((K z).worth (s*(u+v)) + (K z).worth (s*(u-v)))/2

private theorem integrate_form (F : Fin n → Fin n → ℂ → ℝ) (M : Mat n ℝ)
    (h : ∀ i j, Integrable (F i j) gaussC ∧ (∫ z, F i j z ∂gaussC) = M i j)
    (y : Fin n → ℝ) :
    Integrable (fun z ↦ form2 (fun i j ↦ F i j z) y) gaussC ∧
      (∫ z, form2 (fun i j ↦ F i j z) y ∂gaussC) = form2 M y := by
  have hi (i : Fin n) : Integrable (fun z ↦ ∑ j, F i j z * y j) gaussC :=
    integrable_finsetSum _ fun j _ ↦ (h i j).1.mul_const (y j)
  unfold form2
  refine ⟨integrable_finsetSum _ (fun i _ ↦ (hi i).const_mul (y i)), ?_⟩
  rw [integral_finsetSum _ (fun i _ ↦ (hi i).const_mul (y i))]
  refine sum_congr rfl fun i _ ↦ ?_
  rw [integral_const_mul, integral_finsetSum _ (fun j _ ↦ (h i j).1.mul_const (y j))]
  congr 1
  refine sum_congr rfl fun j _ ↦ ?_
  rw [integral_mul_const, (h i j).2]

private def part (K : ℂ → Kernels) (e : Fin 4 → ℂ → ℂ) (v : Fin n → ℂ → ℂ)
    (fac s : ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) (z : ℂ) : ℝ :=
  let u := expansion x (fun i ↦ e i z)
  let t := expansion y (fun i ↦ v i z)
  (K z).quad t t + fac*s*(K z).tri u t t

/-- The two integrated forms of a single block before the common factor s². -/
def raw (A : Matrices n ℝ) (w s : ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) : ℝ :=
  form2 (fun i j ↦ eval (A.M i j) w) y +
    s * ∑ k, x k * form2 (fun i j ↦ eval (A.C k i j) w) y

private theorem part_integral {A : Matrices n ℝ}
    {K : ℂ → Kernels} {e : Fin 4 → ℂ → ℂ} {v : Fin n → ℂ → ℂ} {fac w : ℝ}
    (hr : Represents K e v fac w A) (s : ℝ) (x : Fin 4 → ℝ) (y : Fin n → ℝ) :
    Integrable (part K e v fac s x y) gaussC ∧
      (∫ z, part K e v fac s x y z ∂gaussC) = raw A w s x y := by
  let Q (i j : Fin n) (z : ℂ) := (K z).quad (v i z) (v j z)
  let T (k : Fin 4) (i j : Fin n) (z : ℂ) := fac * (K z).tri (e k z) (v i z) (v j z)
  let F (k : Fin 4) (z : ℂ) := form2 (fun i j ↦ T k i j z) y
  have hQ := integrate_form Q (fun i j ↦ eval (A.M i j) w) hr.1 y
  have hT (k : Fin 4) := integrate_form (T k) (fun i j ↦ eval (A.C k i j) w)
    (fun i j ↦ ⟨(hr.2 k i j).1.const_mul fac, by
      unfold T
      rw [integral_const_mul, (hr.2 k i j).2]⟩) y
  have hi : Integrable (fun z ↦ ∑ k, x k * F k z) gaussC :=
    integrable_finsetSum _ fun k _ ↦ (hT k).1.const_mul (x k)
  have he : part K e v fac s x y =
      (fun z ↦ form2 (fun i j ↦ Q i j z) y + s * ∑ k, x k * F k z) := by
    funext z
    simp only [part, Kernels.quad_expansion, Kernels.tri_expansion, F, form2, Q, T, mul_sum]
    congr 1
    refine sum_congr rfl fun k _ ↦ sum_congr rfl fun i _ ↦ sum_congr rfl fun j _ ↦ ?_
    ring
  rw [he]
  refine ⟨hQ.1.add (hi.const_mul s), ?_⟩
  rw [integral_add hQ.1 (hi.const_mul s), hQ.2, integral_const_mul]
  unfold F
  rw [integral_finsetSum _ (fun k _ ↦ (hT k).1.const_mul (x k))]
  unfold raw
  simp_rw [integral_const_mul, fun k ↦ (hT k).2]

theorem paired_integral {A₁ : Matrices 4 ℝ} {A₂ : Matrices 6 ℝ} {K : ℂ → Kernels}
    {e : Fin 4 → ℂ → ℂ} {o : Fin 6 → ℂ → ℂ} {w : ℝ}
    (hr₁ : Represents K e e 1 w A₁) (hr₂ : Represents K e o 3 w A₂)
    (s : ℝ) (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) :
    Integrable (paired K e o s x y) gaussC ∧
      (∫ z, paired K e o s x y z ∂gaussC) = s^2*(raw A₁ w s x x + raw A₂ w s x y) := by
  have he := part_integral hr₁ s x x
  have ho := part_integral hr₂ s x y
  have hp : paired K e o s x y =
      (fun z ↦ s^2 * (part K e e 1 s x x z + part K e o 3 s x y z)) := by
    funext z
    simp only [paired, Kernels.pair, part, one_mul]
  rw [hp]
  refine ⟨(he.1.add ho.1).const_mul (s^2), ?_⟩
  rw [integral_const_mul, integral_add he.1 ho.1, he.2, ho.2]

theorem paired_bound {a b S R : ℚ} {B₁ : Matrices 4 Ival} {B₂ : Matrices 6 Ival}
    {A₁ : Matrices 4 ℝ} {A₂ : Matrices 6 ℝ} {K : ℂ → Kernels}
    {e : Fin 4 → ℂ → ℂ} {o : Fin 6 → ℂ → ℂ} {w s : ℝ}
    (hc₁ : check a b S R B₁ = true) (hc₂ : check a b S R B₂ = true)
    (h₁ : Encloses B₁ A₁) (h₂ : Encloses B₂ A₂)
    (hr₁ : Represents K e e 1 w A₁) (hr₂ : Represents K e o 3 w A₂)
    (hw : w ∈ Set.Icc (a : ℝ) b) (hs : s ∈ Set.Icc (0 : ℝ) S)
    (x : Fin 4 → ℝ) (y : Fin 6 → ℝ) (hxy : (∑ i, x i^2) + (∑ i, y i^2) = 1) :
    Integrable (paired K e o s x y) gaussC ∧
      (∫ z, paired K e o s x y z ∂gaussC) ≤ (R : ℝ)*s^2 := by
  have hx : ∑ i, x i^2 ≤ 1 :=
    (le_add_of_nonneg_right (sum_nonneg fun i _ ↦ sq_nonneg (y i))).trans_eq hxy
  obtain ⟨hi,hp⟩ := paired_integral hr₁ hr₂ s x y
  refine ⟨hi, ?_⟩
  rw [hp, mul_comm (s^2)]
  have he : raw A₁ w s x x ≤ (R : ℝ) * ∑ i, x i^2 := check_sound hc₁ h₁ hw hs x hx x
  have ho : raw A₂ w s x y ≤ (R : ℝ) * ∑ i, y i^2 := check_sound hc₂ h₂ hw hs x hx y
  exact mul_le_mul_of_nonneg_right ((add_le_add he ho).trans_eq
    (by rw [← mul_add, hxy, mul_one])) (sq_nonneg s)

end

end Grothe.LowerAnalytic.HalfTilt.Sector.Panel
