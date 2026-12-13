import QuantumXY.Gaussian
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! A single complex Gaussian vector projects all real SDP vectors at once.
The two-coordinate law is proved by characteristic functions, including
the degenerate correlations at both endpoints. -/
noncomputable section
namespace QuantumXY.Gaussian
open MeasureTheory Real Finset

def source (V : Type*) [Fintype V] : Measure (V → ℂ) := Measure.pi fun _ => gaussC

instance (V : Type*) [Fintype V] : IsProbabilityMeasure (source V) := by
  unfold source
  infer_instance

variable {V : Type*} [Fintype V]

def project (u : EuclideanSpace ℝ V) : (V → ℂ) →L[ℝ] ℂ :=
  LinearMap.toContinuousLinearMap
    { toFun := fun g => ∑ i : V, u i • g i
      map_add' := fun g h => by simp only [Pi.add_apply,smul_add,sum_add_distrib]
      map_smul' := fun r g => by
        simp only [Pi.smul_apply,RingHom.id_apply,Finset.smul_sum]
        exact sum_congr rfl fun _ _ => smul_comm _ _ _ }

lemma project_neg (u : EuclideanSpace ℝ V) (x : V → ℂ) :
    project (-u) x = -project u x := by simp [project,sum_neg_distrib]

lemma project_single [DecidableEq V] (u : EuclideanSpace ℝ V) (i : V) (x : ℂ) :
    project u (Pi.single i x) = u i • x := by
  change (∑ j, u j • (Pi.single i x : V → ℂ) j) = _
  rw [sum_eq_single i]
  · simp
  · intro j _ hj
    simp [hj]
  simp

def correlate (t : ℝ) : ℂ × ℂ →L[ℝ] ℂ × ℂ :=
  ContinuousLinearMap.prod (ContinuousLinearMap.fst ℝ ℂ ℂ)
    (t • ContinuousLinearMap.fst ℝ ℂ ℂ +
      √(1-t^2) • ContinuousLinearMap.snd ℝ ℂ ℂ)

lemma correlate_apply (t : ℝ) (p : ℂ × ℂ) :
    correlate t p = (p.1,t • p.1 + (√(1-t^2)) • p.2) := rfl

variable {a b : EuclideanSpace ℝ V} {t : ℝ}

lemma unit_sq (ha : ‖a‖ = 1) : ∑ i, (a i)^2 = 1 := by
  have hh := real_inner_self_eq_norm_sq a
  simpa only [PiLp.inner_apply,Real.inner_apply,← sq,ha,one_pow] using hh

lemma joint_sq (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = t)
    (u v : ℝ) : ∑ i, (a i*u+b i*v)^2 = (u+t*v)^2 + (√(1-t^2)*v)^2 := by
  have ht := abs_real_inner_le_norm a b
  rw [ha,hb,hab,one_mul] at ht
  have hs : t^2 ≤ 1 := by
    obtain ⟨hl,hu⟩ := abs_le.mp ht
    nlinarith
  have h : ∑ i, a i * b i = t := by simpa only [PiLp.inner_apply,Real.inner_apply] using hab
  have he (i : V) : (a i*u+b i*v)^2 = (a i)^2*u^2+(b i)^2*v^2+a i*b i*(2*u*v) := by ring
  simp_rw [he,sum_add_distrib,← sum_mul,unit_sq ha,unit_sq hb,h]
  rw [mul_pow (√_),Real.sq_sqrt (sub_nonneg.mpr hs)]
  ring

set_option maxHeartbeats 600000 in
theorem pair_law (ha : ‖a‖ = 1) (hb : ‖b‖ = 1) (hab : inner ℝ a b = t) :
    (source V).map (fun g => (project a g,project b g)) = mu2.map (correlate t) := by
  classical
  let Φ := (project a).prod (project b)
  change (source V).map Φ = _
  apply Measure.ext_of_charFunDual
  ext L
  let A : StrongDual ℝ ℂ := L.comp (.inl ℝ ℂ ℂ)
  let B : StrongDual ℝ ℂ := L.comp (.inr ℝ ℂ ℂ)
  have hl (x y : ℂ) : L (x,y) = A x+B y := by
    conv_lhs => rw [show (x,y) = (x,0)+(0,y) by simp]
    rw [map_add]
    rfl
  rw [charFunDual_map,charFunDual_map,source,charFunDual_pi,show mu2 = gaussC.prod gaussC from rfl,
    charFunDual_prod,charFunDual_gaussC,charFunDual_gaussC,← Complex.exp_add]
  simp_rw [charFunDual_gaussC,← Complex.exp_sum]
  congr 1
  have he (i : V) (z : ℂ) : ((L.comp Φ).comp (.single ℝ (fun _ : V => ℂ) i)) z =
      a i * A z + b i * B z := by
    change L (project a (Pi.single i z),project b (Pi.single i z)) = _
    rw [hl,project_single,project_single,map_smul,map_smul]
    rfl
  have hx (z : ℂ) : ((L.comp (correlate t)).comp (.inl ℝ ℂ ℂ)) z = A z+t*B z := by
    change L (correlate t (z,0)) = _
    rw [correlate_apply,hl,smul_zero,add_zero,map_smul]
    rfl
  have hy (z : ℂ) : ((L.comp (correlate t)).comp (.inr ℝ ℂ ℂ)) z = √(1-t^2)*B z := by
    change L (correlate t (0,z)) = _
    rw [correlate_apply,hl,map_zero,zero_add,smul_zero,zero_add,map_smul]
    rfl
  simp_rw [he,hx,hy,← Finset.sum_div,Finset.sum_neg_distrib,← Complex.ofReal_sum,
    Finset.sum_add_distrib,joint_sq ha hb hab]
  push_cast
  ring

end QuantumXY.Gaussian
