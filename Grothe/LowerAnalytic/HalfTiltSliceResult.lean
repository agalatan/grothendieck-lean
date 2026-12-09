import Grothe.LowerAnalytic.HalfTiltPolarized
import Grothe.LowerAnalytic.HalfTiltSliceAssembly
import Grothe.LowerAnalytic.HalfTiltSliceVerified

/-!
# Scalar kernel estimates for all the half-tilt profiles

Agent-ID: codex-4db8, #1245.
-/

set_option warningAsError true

namespace Grothe.LowerAnalytic.HalfTilt

def TiltRow.params (a : TiltRow) : SliceParam := ⟨a.l - 2*a.β, a.β, a.ρ⟩

namespace SliceParam

theorem good_params {a : TiltRow} (ha : a ∈ profiles) : a.params.Good := by
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl <;> decide +kernel

theorem params_six : TiltRow.six.params = six := by decide +kernel
theorem params_seven : TiltRow.seven.params = seven := by decide +kernel
theorem params_peak : TiltRow.peak.params = peak := by decide +kernel

/-- Both pointwise kernel estimates for every comparison profile. -/
theorem kernel_estimates {a : TiltRow} (ha : a ∈ profiles) :
    let h := good_params ha
    KernelEstimates a h.first h.second h.density := by
  obtain ⟨ho,hc,he,hs,hp⟩ := verified
  suffices ∀ P : SliceParam, a.params = P → ∀ h : P.Good,
      KernelEstimates a h.first h.second h.density from this _ rfl (good_params ha)
  intro P heq h
  simp only [profiles, List.mem_cons, List.not_mem_nil, or_false] at ha
  rcases ha with rfl | rfl | rfl
  · rw [params_six] at heq
    subst P
    have pair := row_six h ho hc he
    exact ⟨pair.1, fun _ => pair.2⟩
  · rw [params_seven] at heq
    subst P
    exact ⟨row_other h ho hc hs, fun e => (show TiltRow.seven ≠ .six by decide +kernel) e |>.elim⟩
  · rw [params_peak] at heq
    subst P
    exact ⟨row_other h ho hc hp, fun e => (show TiltRow.peak ≠ .six by decide +kernel) e |>.elim⟩

end SliceParam

/-- The interpolation identities specialize to one fixed, explicit triple of
integrals per profile. No scalar enclosure is an input to this statement. -/
def PhysicalIdentities : Prop :=
  ∀ a, ∀ ha : a ∈ profiles,
    let h := SliceParam.good_params ha
    ∀ n : ℕ, 0 < n → ∀ q ∈ H21 n, ∀ c : ℝ, 0 < c → ‖q‖^2 = 2*c^2 →
      2*c^2 ≤ a.limit → Polarized a h.first h.second h.density q c

theorem flow_of_physical (he : PhysicalIdentities) : FlowInputs := by
  intro a ha
  let h := SliceParam.good_params ha
  exact ⟨h.first, h.second, h.density, SliceParam.kernel_estimates ha, he a ha⟩

end Grothe.LowerAnalytic.HalfTilt
