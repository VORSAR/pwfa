module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Reviewer's check: a word and its mirror image

This file belongs to the [review](../memory-solution-review.md) of the memory-solution
workstream, finding RV-01. It tests the sentence "no two words can both be firm resting
states" against the Lean statement `not_both_isolated` of
[the reviewed file](../../../scripts/experiments/block-rotation-energy.lean).

The four definitions below repeat that file's `energy`, `rotate`, `wordPhase` and `differ`
word for word, because a standalone experiment file cannot be imported.

Two things are checked.

1. For a word and its mirror image, the path of `not_both_isolated` turns every oscillator
   by the same angle. The energy is constant along it for every coupling, symmetric or not.
   So the reviewed statement holds for such a pair without saying anything about it.
2. There is a symmetric pair coupling on two oscillators for which a word and its mirror
   image both have the lowest energy, and every state of that energy has the word's pair
   cosines, which is to say it is the word up to a common rotation. Two words that are mirror
   images can therefore both be strict minima up to a common rotation.

Run with `lake env lean docs/verification/memory-solution-review/mirror-words.lean`.
-/

namespace MirrorWords
noncomputable section

open Finset Real

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

def energy (C : ι → ι → ℝ) (θ : ι → ℝ) : ℝ :=
  -(1/2) * ∑ i, ∑ j, C i j * cos (θ i - θ j)

def rotate (S : Finset ι) (φ : ℝ) (θ : ι → ℝ) (i : ι) : ℝ :=
  θ i + if i ∈ S then φ else 0

def wordPhase (σ : ι → ℝ) (i : ι) : ℝ := π / 2 * σ i

def differ (σ τ : ι → ℝ) : Finset ι := Finset.univ.filter fun i => σ i ≠ τ i

omit [DecidableEq ι] in
/-- A word differs from its mirror image on every symbol. -/
theorem differ_mirror (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) :
    differ σ (fun i => -σ i) = Finset.univ := by
  ext i
  simp only [differ, Finset.mem_filter, Finset.mem_univ, true_and, iff_true]
  rcases hσ i with h | h <;> rw [h] <;> norm_num

/-- Turning every oscillator by the same angle leaves the energy unchanged. No assumption
on the coupling. -/
theorem energy_common_rotation (C : ι → ι → ℝ) (θ : ι → ℝ) (φ : ℝ) :
    energy C (rotate Finset.univ φ θ) = energy C θ := by
  unfold energy rotate
  congr 1
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  simp only [Finset.mem_univ, ite_true]
  rw [add_sub_add_right_eq_sub]

/-- **The path between a word and its mirror image is flat for every coupling.** The
conclusion of `not_both_isolated` therefore holds for such a pair with equality, whatever
the memory is, and excludes nothing. -/
theorem mirror_path_is_flat (C : ι → ι → ℝ) (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (φ : ℝ) :
    energy C (rotate (differ σ (fun i => -σ i)) φ (wordPhase σ)) = energy C (wordPhase σ) := by
  rw [differ_mirror σ hσ, energy_common_rotation]

/-! ## Two oscillators that repel each other -/

/-- A symmetric pair coupling of strength minus one between two oscillators. -/
def anti : Fin 2 → Fin 2 → ℝ := fun i j => if i = j then 0 else -1

/-- The word `(1, -1)`. Its mirror image is `(-1, 1)`. -/
def up : Fin 2 → ℝ := fun i => if i = 0 then 1 else -1

theorem anti_symm (i j : Fin 2) : anti i j = anti j i := by
  unfold anti
  by_cases h : i = j
  · simp [h]
  · have h' : ¬ j = i := fun e => h e.symm
    simp [h, h']

theorem up_is_word (i : Fin 2) : up i = 1 ∨ up i = -1 := by
  unfold up
  by_cases h : i = 0
  · simp [h]
  · simp [h]

theorem anti_energy (θ : Fin 2 → ℝ) : energy anti θ = cos (θ 0 - θ 1) := by
  have h : cos (θ 1 - θ 0) = cos (θ 0 - θ 1) := by
    rw [show θ 1 - θ 0 = -(θ 0 - θ 1) by ring, cos_neg]
  simp [energy, anti, Fin.sum_univ_two, h]
  ring

theorem up_zero : up 0 = 1 := by simp [up]

theorem up_one : up 1 = -1 := by simp [up]

theorem up_energy : energy anti (wordPhase up) = -1 := by
  rw [anti_energy]
  unfold wordPhase
  rw [up_zero, up_one, show π / 2 * 1 - π / 2 * (-1 : ℝ) = π by ring, cos_pi]

theorem mirror_energy : energy anti (wordPhase fun i => -up i) = -1 := by
  rw [anti_energy]
  unfold wordPhase
  beta_reduce
  rw [up_zero, up_one, show π / 2 * -(1 : ℝ) - π / 2 * -(-1 : ℝ) = -π by ring, cos_neg, cos_pi]

/-- The word and its mirror image both have the lowest energy of all states. -/
theorem both_lowest (θ : Fin 2 → ℝ) :
    energy anti (wordPhase up) ≤ energy anti θ ∧
    energy anti (wordPhase fun i => -up i) ≤ energy anti θ := by
  rw [up_energy, mirror_energy, anti_energy]
  exact ⟨neg_one_le_cos _, neg_one_le_cos _⟩

/-- **Nothing else is as low.** A state with the energy of the word has the word's pair
cosines. This is the reviewed file's own description of "the word up to a common rotation"
(`full_power_is_word` in the companion file), and the mirror image has the same pair
cosines. So both words are strict minima up to a common rotation. -/
theorem lowest_is_the_word (θ : Fin 2 → ℝ)
    (h : energy anti θ = energy anti (wordPhase up)) (i j : Fin 2) :
    cos (θ i - θ j) = up i * up j := by
  rw [up_energy, anti_energy] at h
  have h' : cos (θ 1 - θ 0) = -1 := by
    rw [show θ 1 - θ 0 = -(θ 0 - θ 1) by ring, cos_neg, h]
  fin_cases i <;> fin_cases j <;> simp [up_zero, up_one, h, h']

end

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``MirrorWords.differ_mirror, ``MirrorWords.energy_common_rotation,
      ``MirrorWords.mirror_path_is_flat, ``MirrorWords.anti_symm, ``MirrorWords.up_is_word,
      ``MirrorWords.anti_energy, ``MirrorWords.up_energy, ``MirrorWords.mirror_energy,
      ``MirrorWords.both_lowest, ``MirrorWords.lowest_is_the_word] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end MirrorWords
