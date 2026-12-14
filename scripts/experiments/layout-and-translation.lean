module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# When can the layout of a field matter, and what does a kernel memory share?

Two finite statements behind the question of whether the spatial part of the model can
contribute to recall. The first says that under two symmetry conditions a relabelled layout
scores exactly as the original on average, so such a test cannot show a spatial
contribution. The second says that a coupling of kernel form treats every translate of a
field alike, while a dense coupling need not. The
[roadmap](../../docs/roadmap.md) records why the question matters. Neither statement
follows a trajectory or measures recall.
-/

namespace LayoutAndTranslation

-- A layout `g`, data `ω` with weight `w ω`, and a score `f g ω`. If relabelling
-- the data by `e` leaves the weights unchanged, and relabelling layout and data
-- together leaves the score unchanged, then the relabelled layout has the same
-- weighted total score as the original one.
private theorem relabelled_layout_scores_the_same {Ω G : Type} [Fintype Ω] (e : Ω ≃ Ω)
    (p : G → G) (w : Ω → ℝ) (f : G → Ω → ℝ) (hw : ∀ ω, w (e ω) = w ω)
    (hf : ∀ g ω, f (p g) (e ω) = f g ω) (g : G) :
    ∑ ω, w ω * f (p g) ω = ∑ ω, w ω * f g ω := by
  rw [← Equiv.sum_comp e (fun ω => w ω * f (p g) ω)]
  simp [hw, hf]

/-- Velocity at site `i` under a coupling of kernel form: the weight between two sites
depends only on their displacement. A direction-dependent lag is allowed. -/
private noncomputable def kernelVelocity {S : Type} [Fintype S] [AddCommGroup S] (weight lag : S → ℝ)
    (θ : S → ℝ) (i : S) : ℝ :=
  ∑ j, weight (j - i) * Real.sin (θ j - θ i - lag (j - i))

-- Shifting the field by `a` shifts its velocities by `a`. So the translate of a
-- resting field rests too, and the translate of a rigidly turning field turns
-- at the same rate.
private theorem kernelVelocity_translate {S : Type} [Fintype S] [AddCommGroup S]
    (weight lag : S → ℝ) (θ : S → ℝ) (a i : S) :
    kernelVelocity weight lag (fun x => θ (x + a)) i = kernelVelocity weight lag θ (i + a) := by
  unfold kernelVelocity
  rw [← Equiv.sum_comp (Equiv.addRight a)
    (fun j => weight (j - (i + a)) * Real.sin (θ j - θ (i + a) - lag (j - (i + a))))]
  refine Finset.sum_congr rfl fun j _ => ?_
  simp only [Equiv.coe_addRight]
  rw [show j + a - (i + a) = j - i by abel]

private theorem translate_of_resting_field_rests {S : Type} [Fintype S] [AddCommGroup S]
    (weight lag : S → ℝ) (θ : S → ℝ) (rest : ∀ i, kernelVelocity weight lag θ i = 0) (a : S) :
    ∀ i, kernelVelocity weight lag (fun x => θ (x + a)) i = 0 := by
  intro i
  rw [kernelVelocity_translate, rest]

/-- Velocity under a dense coupling with no lag. -/
private noncomputable def denseVelocity {S : Type} [Fintype S] (memory : S → S → ℝ) (θ : S → ℝ) (i : S) : ℝ :=
  ∑ j, memory i j * Real.sin (θ j - θ i)

/-- Three sites on a ring. Only sites 0 and 1 are linked. -/
private def linked01 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![1, 0, 0], ![0, 0, 0]]

/-- A field in which the two linked sites agree and the third differs. -/
private def twoAgree : Fin 3 → ℝ := ![0, 0, 1]

-- Moving that field one site round the ring.
private theorem twoAgree_shifted : (fun x : Fin 3 => twoAgree (x + 1)) = ![0, 1, 0] := by
  funext x
  fin_cases x <;> rfl

-- The dense coupling is symmetric, the field rests under it, and its translate
-- by one site does not. A dense memory therefore does not share what it has
-- learned at one place with any other place.
private theorem dense_memory_does_not_translate :
    (∀ i j, linked01 i j = linked01 j i) ∧
    (∀ i, denseVelocity linked01 twoAgree i = 0) ∧
    denseVelocity linked01 (fun x => twoAgree (x + 1)) 0 ≠ 0 := by
  refine ⟨?_, ?_, ?_⟩
  · intro i j
    fin_cases i <;> fin_cases j <;> rfl
  · intro i
    fin_cases i <;> simp [denseVelocity, linked01, twoAgree, Fin.sum_univ_three]
  · have h : denseVelocity linked01 (fun x => twoAgree (x + 1)) 0 = Real.sin 1 := by
      rw [twoAgree_shifted]
      simp [denseVelocity, linked01, Fin.sum_univ_three]
    rw [h]
    exact (Real.sin_pos_of_pos_of_lt_pi one_pos (by linarith [Real.two_le_pi])).ne'

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``relabelled_layout_scores_the_same, ``kernelVelocity_translate,
      ``translate_of_resting_field_rests, ``twoAgree_shifted,
      ``dense_memory_does_not_translate] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end LayoutAndTranslation
