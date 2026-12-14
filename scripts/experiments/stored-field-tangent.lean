module

import Mathlib.Analysis.Complex.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Which phase displacements of a stored field stay in the stored subspace?

The [storage note](../../docs/research/storage-rules-for-recall.md) compares memories that
return every stored field. For such a memory the stored fields span a complex subspace `U`.
A stored field `z` is held in place when no small change of its phases stays in `U` except
a common rotation. This file checks that finite statement for the PWFA encoder: one
background anchor, bit centres a quarter turn from it, and shoulder sites at a fixed
angle between the two. It needs no independence of the stored words and no trigonometry.
It says nothing about the flow, the energy or a trajectory.
-/

namespace StoredFieldTangent

/-- Turning each phase of `z` at rate `v` moves the field along `i z v`. -/
private def tangent {ι : Type} (z : ι → ℂ) (v : ι → ℝ) : ι → ℂ :=
  fun j => Complex.I * z j * (v j : ℂ)

-- A common rotation is the field itself times a scalar, so it stays in any
-- complex subspace that contains the field.
private theorem common_rotation_mem {ι : Type} (z : ι → ℂ) (U : Submodule ℂ (ι → ℂ))
    (hz : z ∈ U) (rate : ℝ) : tangent z (fun _ => rate) ∈ U := by
  have h : tangent z (fun _ => rate) = (Complex.I * (rate : ℂ)) • z := by
    funext j
    simp only [tangent, Pi.smul_apply, smul_eq_mul]
    ring
  rw [h]
  exact U.smul_mem _ hz

-- One shoulder `s` of a centre `k`, with the anchor `r`. The shoulder rule of
-- the subspace, applied to the tangent, forces the three rates to be equal.
private theorem shoulder_forces_equal_rates {b c sign vr vk vs : ℝ} (hb : b ≠ 0) (hc : c ≠ 0)
    (hsign : sign ≠ 0)
    (h : Complex.I * ((c : ℂ) + Complex.I * ((b * sign : ℝ) : ℂ)) * (vs : ℂ) =
      (c : ℂ) * (Complex.I * 1 * (vr : ℂ)) +
        (b : ℂ) * (Complex.I * (Complex.I * (sign : ℂ)) * (vk : ℂ))) :
    vs = vr ∧ vk = vr := by
  have hre := congrArg Complex.re h
  have him := congrArg Complex.im h
  simp at hre him
  have hsr : vs = vr := him.resolve_right hc
  have hsk : vs = vk := mul_left_cancel₀ (mul_ne_zero hb hsign) (by rw [hre]; ring)
  exact ⟨hsr, by rw [← hsk, hsr]⟩

-- The finite theorem. Sites are background sites, centres or shoulders. Every
-- vector of `U` is constant on the background and satisfies the shoulder rule
-- `u s = c u r + b u k`. The stored field is 1 on the background, `i σ k` at a
-- centre and `c + i b σ k` at its shoulders. Then a phase displacement stays in
-- `U` exactly when it is the same at every site.
private theorem tangent_mem_iff {ι : Type} (r : ι) (background centre : Set ι)
    (shoulder : ι → ι → Prop) (hr : r ∈ background)
    (cover : ∀ j, j ∈ background ∨ j ∈ centre ∨ ∃ k, shoulder j k)
    (shoulder_of_centre : ∀ s k, shoulder s k → k ∈ centre)
    (has_shoulder : ∀ k ∈ centre, ∃ s, shoulder s k)
    {b c : ℝ} (hb : b ≠ 0) (hc : c ≠ 0) (σ : ι → ℝ) (hσ : ∀ k ∈ centre, σ k ≠ 0)
    (z : ι → ℂ) (z_background : ∀ j ∈ background, z j = 1)
    (z_centre : ∀ k ∈ centre, z k = Complex.I * (σ k : ℂ))
    (z_shoulder : ∀ s k, shoulder s k →
      z s = (c : ℂ) + Complex.I * ((b * σ k : ℝ) : ℂ))
    (U : Submodule ℂ (ι → ℂ)) (hz : z ∈ U)
    (U_background : ∀ u ∈ U, ∀ j ∈ background, u j = u r)
    (U_shoulder : ∀ u ∈ U, ∀ s k, shoulder s k → u s = (c : ℂ) * u r + (b : ℂ) * u k)
    (v : ι → ℝ) :
    tangent z v ∈ U ↔ ∀ j, v j = v r := by
  constructor
  · intro hu
    have at_shoulder : ∀ s k, shoulder s k → v s = v r ∧ v k = v r := by
      intro s k hsk
      have hk := shoulder_of_centre s k hsk
      have h := U_shoulder _ hu s k hsk
      simp only [tangent, z_shoulder s k hsk, z_centre k hk, z_background r hr] at h
      exact shoulder_forces_equal_rates hb hc (hσ k hk) h
    intro j
    rcases cover j with hj | hj | ⟨k, hjk⟩
    · have h := U_background _ hu j hj
      simp only [tangent, z_background j hj, z_background r hr] at h
      have him := congrArg Complex.im h
      simpa using him
    · obtain ⟨s, hs⟩ := has_shoulder j hj
      exact (at_shoulder s j hs).2
    · exact (at_shoulder j k hjk).1
  · intro hv
    have h : v = fun _ => v r := funext hv
    rw [h]
    exact common_rotation_mem z U hz (v r)

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``common_rotation_mem, ``shoulder_forces_equal_rates, ``tangent_mem_iff] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end StoredFieldTangent
