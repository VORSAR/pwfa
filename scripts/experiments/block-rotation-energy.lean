module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.LinearCombination
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Energy along the rigid rotation of a block of oscillators

The [findings note](../../docs/research/memory-solution.md) asks why every variant of the
present retrieval law recovers one complementary pair and loses the other stored words. Its
review entry BR fixes the scope of this file with findings BR-01 through BR-08.

The setting is a finite set of phase oscillators with a real coupling `C`, the energy
`E θ = -(1/2) ∑ i j, C i j * cos (θ i - θ j)` and the velocity
`v i = ∑ j, C i j * sin (θ j - θ i)`. This is retrieval with the learned field of
[ADR-128](../../docs/decisions/ADR-128.md), zero learned lag as in
[ADR-129](../../docs/decisions/ADR-129.md) and no structural coupling, up to the positive
factor gain over site count.

Everything here concerns abstract symbols. Nothing follows a trajectory, and nothing
concerns the 128-site grid, its shoulder sites, or a coupling with a lag or a higher harmonic.
-/

namespace BlockRotation
noncomputable section

open Finset Real

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- First-harmonic energy of a pair coupling. -/
def energy (C : ι → ι → ℝ) (θ : ι → ℝ) : ℝ :=
  -(1/2) * ∑ i, ∑ j, C i j * cos (θ i - θ j)

/-- BR-02. The retrieval velocity with structure off, without the factor gain over sites. -/
def velocity (C : ι → ι → ℝ) (θ : ι → ℝ) (i : ι) : ℝ :=
  ∑ j, C i j * sin (θ j - θ i)

/-- Turn every oscillator of `S` by `φ` and leave the others where they are. -/
def rotate (S : Finset ι) (φ : ℝ) (θ : ι → ℝ) (i : ι) : ℝ :=
  θ i + if i ∈ S then φ else 0

/-- One on the block and zero off it. -/
def ind (S : Finset ι) (i : ι) : ℝ := if i ∈ S then 1 else 0

/-- Energy of the pairs that lie on the same side of the block boundary. -/
def within (C : ι → ι → ℝ) (θ : ι → ℝ) (S : Finset ι) : ℝ :=
  -(1/2) * ∑ i, ∑ j, if (i ∈ S ↔ j ∈ S) then C i j * cos (θ i - θ j) else 0

/-- Half the coupling-weighted cosine over the pairs that straddle the block boundary. -/
def across (C : ι → ι → ℝ) (θ : ι → ℝ) (S : Finset ι) : ℝ :=
  (1/2) * ∑ i, ∑ j, if (i ∈ S ↔ j ∈ S) then 0 else C i j * cos (θ i - θ j)

/-- Sum of the velocities of the oscillators in the block. -/
def blockTorque (C : ι → ι → ℝ) (θ : ι → ℝ) (S : Finset ι) : ℝ :=
  ∑ i, ind S i * velocity C θ i

omit [Fintype ι] in
theorem rotate_zero (S : Finset ι) (θ : ι → ℝ) : rotate S 0 θ = θ := by
  funext i
  simp [rotate]

omit [Fintype ι] in
/-- BR-03. Turning a block changes the phase of a member relative to a non-member by the
full angle, so the path is no common rotation of all oscillators. -/
theorem rotate_changes_relative_phase (S : Finset ι) (φ : ℝ) (θ : ι → ℝ) {i j : ι}
    (hi : i ∈ S) (hj : j ∉ S) :
    (rotate S φ θ i - rotate S φ θ j) - (θ i - θ j) = φ := by
  simp [rotate, hi, hj]

omit [Fintype ι] in
/-- The cosine of one pair after the block has turned. No assumption on the coupling. -/
theorem cos_rotate (S : Finset ι) (φ : ℝ) (θ : ι → ℝ) (i j : ι) :
    cos (rotate S φ θ i - rotate S φ θ j) =
      (if (i ∈ S ↔ j ∈ S) then cos (θ i - θ j) else cos (θ i - θ j) * cos φ)
        - (ind S i - ind S j) * sin (θ i - θ j) * sin φ := by
  by_cases hi : i ∈ S <;> by_cases hj : j ∈ S
  · simp only [rotate, ind, hi, hj, ite_true]
    rw [show θ i + φ - (θ j + φ) = θ i - θ j by ring]
    ring
  · simp only [rotate, ind, hi, hj, ite_true, ite_false, iff_false, not_true_eq_false]
    rw [show θ i + φ - (θ j + 0) = (θ i - θ j) + φ by ring, cos_add]
    ring
  · simp only [rotate, ind, hi, hj, ite_true, ite_false, false_iff, not_true_eq_false]
    rw [show θ i + 0 - (θ j + φ) = (θ i - θ j) - φ by ring, cos_sub]
    ring
  · simp only [rotate, ind, hi, hj, ite_false]
    rw [show θ i + 0 - (θ j + 0) = θ i - θ j by ring]
    simp

/-- BR-01. With a symmetric coupling the signed sine sum over the boundary is minus twice
the net torque on the block. This is the only place where symmetry enters. -/
theorem boundary_sine_sum (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (θ : ι → ℝ)
    (S : Finset ι) :
    ∑ i, ∑ j, C i j * ((ind S i - ind S j) * sin (θ i - θ j)) = -2 * blockTorque C θ S := by
  have first : ∑ i, ∑ j, C i j * (ind S i * sin (θ i - θ j)) = -blockTorque C θ S := by
    unfold blockTorque velocity
    rw [← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [show θ i - θ j = -(θ j - θ i) by ring, sin_neg]
    ring
  have second : ∑ i, ∑ j, C i j * (ind S j * sin (θ i - θ j)) = blockTorque C θ S := by
    unfold blockTorque velocity
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [hC j i]
    ring
  have split : ∑ i, ∑ j, C i j * ((ind S i - ind S j) * sin (θ i - θ j)) =
      ∑ i, ∑ j, C i j * (ind S i * sin (θ i - θ j))
        - ∑ i, ∑ j, C i j * (ind S j * sin (θ i - θ j)) := by
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    ring
  rw [split, first, second]
  ring

/-- The energy after a block has turned by `φ`, for any state and any symmetric coupling. -/
theorem energy_rotate (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (θ : ι → ℝ)
    (S : Finset ι) (φ : ℝ) :
    energy C (rotate S φ θ) =
      within C θ S - across C θ S * cos φ - blockTorque C θ S * sin φ := by
  have expand : ∑ i, ∑ j, C i j * cos (rotate S φ θ i - rotate S φ θ j) =
      (∑ i, ∑ j, if (i ∈ S ↔ j ∈ S) then C i j * cos (θ i - θ j) else 0)
        + (∑ i, ∑ j, if (i ∈ S ↔ j ∈ S) then 0 else C i j * cos (θ i - θ j)) * cos φ
        - (∑ i, ∑ j, C i j * ((ind S i - ind S j) * sin (θ i - θ j))) * sin φ := by
    rw [Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i _ => ?_
    rw [Finset.sum_mul, Finset.sum_mul, ← Finset.sum_add_distrib, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [cos_rotate]
    by_cases h : (i ∈ S ↔ j ∈ S)
    · simp only [h, ite_true]
      ring
    · simp only [h, ite_false]
      ring
  unfold energy within across
  rw [expand, boundary_sine_sum C hC θ S]
  ring

/-- At an equilibrium the sine term is absent. -/
theorem energy_rotate_of_equilibrium (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι) (φ : ℝ) :
    energy C (rotate S φ θ) = within C θ S - across C θ S * cos φ := by
  have torque : blockTorque C θ S = 0 := by
    unfold blockTorque
    exact Finset.sum_eq_zero fun i _ => by rw [h0 i, mul_zero]
  rw [energy_rotate C hC θ S φ, torque]
  ring

/-- **Block-rotation identity.** From an equilibrium, the energy along the rotation of any
block is the straight line in `cos φ` between its values at the start and at the half turn. -/
theorem energy_interpolates (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι) (φ : ℝ) :
    energy C (rotate S φ θ) =
      (1 + cos φ) / 2 * energy C θ + (1 - cos φ) / 2 * energy C (rotate S π θ) := by
  have hφ := energy_rotate_of_equilibrium C hC θ h0 S φ
  have hstart := energy_rotate_of_equilibrium C hC θ h0 S 0
  have hhalf := energy_rotate_of_equilibrium C hC θ h0 S π
  rw [rotate_zero, cos_zero] at hstart
  rw [cos_pi] at hhalf
  linear_combination hφ - (1 + cos φ) / 2 * hstart - (1 - cos φ) / 2 * hhalf

/-- BR-03. If the half turn of a block has lower energy, every partial turn already has
lower energy than the equilibrium. The equilibrium is then no local minimum. -/
theorem no_barrier (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι)
    (hlow : energy C (rotate S π θ) < energy C θ) (φ : ℝ) (hφ : cos φ < 1) :
    energy C (rotate S φ θ) < energy C θ := by
  rw [energy_interpolates C hC θ h0 S φ]
  nlinarith [mul_pos (sub_pos.mpr hφ) (sub_pos.mpr hlow)]

/-- BR-03. If the half turn has the same energy, the whole path has that energy. The
equilibrium is then no strict minimum. -/
theorem flat_line (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι)
    (heq : energy C (rotate S π θ) = energy C θ) (φ : ℝ) :
    energy C (rotate S φ θ) = energy C θ := by
  rw [energy_interpolates C hC θ h0 S φ, heq]
  ring

/-- BR-03. If the half turn is no higher, the energy never rises above the start. -/
theorem never_rises (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι)
    (hle : energy C (rotate S π θ) ≤ energy C θ) (φ : ℝ) :
    energy C (rotate S φ θ) ≤ energy C θ := by
  rw [energy_interpolates C hC θ h0 S φ]
  nlinarith [mul_nonneg (sub_nonneg.mpr (cos_le_one φ)) (sub_nonneg.mpr hle)]

/-- If the half turn is no higher, the energy is monotone along the first half turn: a
larger turn never has more energy. There is no ridge to cross. -/
theorem descends_monotonically (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (θ : ι → ℝ) (h0 : ∀ i, velocity C θ i = 0) (S : Finset ι)
    (hle : energy C (rotate S π θ) ≤ energy C θ) {φ₁ φ₂ : ℝ}
    (h1 : 0 ≤ φ₁) (h12 : φ₁ ≤ φ₂) (h2 : φ₂ ≤ π) :
    energy C (rotate S φ₂ θ) ≤ energy C (rotate S φ₁ θ) := by
  have hcos : cos φ₂ ≤ cos φ₁ := cos_le_cos_of_nonneg_of_le_pi h1 h2 h12
  rw [energy_interpolates C hC θ h0 S φ₁, energy_interpolates C hC θ h0 S φ₂]
  nlinarith [mul_nonneg (sub_nonneg.mpr hcos) (sub_nonneg.mpr hle)]

/-! ## Words written as a quarter turn either side of a reference -/

/-- BR-04. A word assigns `1` or `-1` to each symbol; its phase is that sign times 90°. -/
def wordPhase (σ : ι → ℝ) (i : ι) : ℝ := π / 2 * σ i

/-- The Ising energy of a word under the same coupling. -/
def ising (C : ι → ι → ℝ) (σ : ι → ℝ) : ℝ :=
  -(1/2) * ∑ i, ∑ j, C i j * (σ i * σ j)

/-- The word with the symbols of `S` reversed. -/
def flip (S : Finset ι) (σ : ι → ℝ) (i : ι) : ℝ := if i ∈ S then -σ i else σ i

theorem cos_wordPhase {a b : ℝ} (ha : a = 1 ∨ a = -1) (hb : b = 1 ∨ b = -1) :
    cos (π / 2 * a - π / 2 * b) = a * b := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
  · simp
  · rw [show π / 2 * 1 - π / 2 * (-1 : ℝ) = π by ring, cos_pi]
    ring
  · rw [show π / 2 * (-1 : ℝ) - π / 2 * 1 = -π by ring, cos_neg, cos_pi]
    ring
  · simp

theorem sin_wordPhase {a b : ℝ} (ha : a = 1 ∨ a = -1) (hb : b = 1 ∨ b = -1) :
    sin (π / 2 * a - π / 2 * b) = 0 := by
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
  · simp
  · rw [show π / 2 * 1 - π / 2 * (-1 : ℝ) = π by ring, sin_pi]
  · rw [show π / 2 * (-1 : ℝ) - π / 2 * 1 = -π by ring, sin_neg, sin_pi, neg_zero]
  · simp

omit [DecidableEq ι] in
/-- BR-04. Every word is an equilibrium, whatever the coupling. -/
theorem word_equilibrium (C : ι → ι → ℝ) (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (i : ι) : velocity C (wordPhase σ) i = 0 := by
  unfold velocity wordPhase
  exact Finset.sum_eq_zero fun j _ => by rw [sin_wordPhase (hσ j) (hσ i), mul_zero]

omit [DecidableEq ι] in
/-- BR-04. The oscillator energy of a word is its Ising energy. -/
theorem energy_word (C : ι → ι → ℝ) (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) :
    energy C (wordPhase σ) = ising C σ := by
  unfold energy ising wordPhase
  congr 1
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [cos_wordPhase (hσ i) (hσ j)]

/-- BR-04. Turning a block of a word by a half turn gives the energy of the word with that
block reversed. -/
theorem energy_half_turn_word (C : ι → ι → ℝ) (σ : ι → ℝ)
    (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (S : Finset ι) :
    energy C (rotate S π (wordPhase σ)) = ising C (flip S σ) := by
  unfold energy ising
  congr 1
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  rw [cos_rotate, sin_pi, cos_pi]
  have hcos : cos (wordPhase σ i - wordPhase σ j) = σ i * σ j := cos_wordPhase (hσ i) (hσ j)
  rw [hcos]
  by_cases hi : i ∈ S <;> by_cases hj : j ∈ S <;> simp [flip, hi, hj]

/-- **Words along a block rotation.** For any symmetric pair coupling, the energy on the
path that turns the symbols of `S` from a word to the word with `S` reversed is the straight
line in `cos φ` between the two Ising energies. -/
theorem word_path (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (σ : ι → ℝ)
    (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (S : Finset ι) (φ : ℝ) :
    energy C (rotate S φ (wordPhase σ)) =
      (1 + cos φ) / 2 * ising C σ + (1 - cos φ) / 2 * ising C (flip S σ) := by
  rw [energy_interpolates C hC (wordPhase σ) (word_equilibrium C σ hσ) S φ,
    energy_word C σ hσ, energy_half_turn_word C σ hσ S]

/-- The symbols on which two words differ. -/
def differ (σ τ : ι → ℝ) : Finset ι := Finset.univ.filter fun i => σ i ≠ τ i

theorem flip_differ (σ τ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hτ : ∀ i, τ i = 1 ∨ τ i = -1) : flip (differ σ τ) σ = τ := by
  funext i
  by_cases h : σ i = τ i
  · simp [flip, differ, h]
  · have hmem : i ∈ differ σ τ := by simp [differ, h]
    simp only [flip, hmem, ite_true]
    rcases hσ i with hs | hs <;> rcases hτ i with ht | ht
    · exact absurd (hs.trans ht.symm) h
    · rw [hs, ht]
    · rw [hs, ht]
      ring
    · exact absurd (hs.trans ht.symm) h

/-- BR-05. Take any symmetric pair coupling and any two words. For at least one of them,
the energy never rises along the path that turns it into the other. Narrowed after review
(RV-01): for a word and its mirror image the path is a common rotation and this statement
has no content; `distinct_words_not_both_isolated` below states the case that has. -/
theorem not_both_isolated (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (σ τ : ι → ℝ)
    (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (hτ : ∀ i, τ i = 1 ∨ τ i = -1) :
    (∀ φ, energy C (rotate (differ σ τ) φ (wordPhase σ)) ≤ energy C (wordPhase σ)) ∨
    (∀ φ, energy C (rotate (differ τ σ) φ (wordPhase τ)) ≤ energy C (wordPhase τ)) := by
  rcases le_total (ising C τ) (ising C σ) with h | h
  · left
    intro φ
    apply never_rises C hC (wordPhase σ) (word_equilibrium C σ hσ)
    rw [energy_half_turn_word C σ hσ, flip_differ σ τ hσ hτ, energy_word C σ hσ]
    exact h
  · right
    intro φ
    apply never_rises C hC (wordPhase τ) (word_equilibrium C τ hτ)
    rw [energy_half_turn_word C τ hτ, flip_differ τ σ hτ hσ, energy_word C τ hτ]
    exact h

omit [DecidableEq ι] in
/-- RV-01, added after review. Two words that are neither equal nor mirror images differ
on some symbol and agree on some symbol. The block that turns one into the other is then
neither empty nor everything, so by `rotate_changes_relative_phase` the path changes a
relative phase. -/
theorem differ_proper (σ τ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hτ : ∀ i, τ i = 1 ∨ τ i = -1) (hne : σ ≠ τ) (hmirror : σ ≠ fun i => -τ i) :
    (∃ i, i ∈ differ σ τ) ∧ (∃ j, j ∉ differ σ τ) := by
  constructor
  · obtain ⟨i, hi⟩ := Function.ne_iff.mp hne
    exact ⟨i, by simp [differ, hi]⟩
  · obtain ⟨j, hj⟩ := Function.ne_iff.mp hmirror
    have hj' : σ j ≠ -τ j := hj
    have hsame : σ j = τ j := by
      rcases hσ j with hs | hs <;> rcases hτ j with ht | ht
      · rw [hs, ht]
      · exact absurd (by rw [hs, ht]; norm_num) hj'
      · exact absurd (by rw [hs, ht]) hj'
      · rw [hs, ht]
    exact ⟨j, by simp [differ, hsame]⟩

/-- RV-01, added after review. Turning every oscillator is a common rotation and leaves the
energy unchanged for every coupling. For a word and its mirror image the block of
`not_both_isolated` is everything, so that theorem holds for them with equality and
excludes nothing. -/
theorem energy_rotate_all (C : ι → ι → ℝ) (θ : ι → ℝ) (φ : ℝ) :
    energy C (rotate Finset.univ φ θ) = energy C θ := by
  unfold energy
  congr 1
  refine Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => ?_
  simp [rotate]

/-- RV-01, added after review. **The narrowed statement.** For a symmetric pair coupling and
two words that are neither equal nor mirror images, the turning block is neither empty nor
everything, and for at least one of the two words the energy never rises along the path
that turns it into the other. This concerns the energy along one path. It says nothing
about where a trajectory goes. -/
theorem distinct_words_not_both_isolated (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i)
    (σ τ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (hτ : ∀ i, τ i = 1 ∨ τ i = -1)
    (hne : σ ≠ τ) (hmirror : σ ≠ fun i => -τ i) :
    ((∃ i, i ∈ differ σ τ) ∧ (∃ j, j ∉ differ σ τ)) ∧
    ((∀ φ, energy C (rotate (differ σ τ) φ (wordPhase σ)) ≤ energy C (wordPhase σ)) ∨
     (∀ φ, energy C (rotate (differ τ σ) φ (wordPhase τ)) ≤ energy C (wordPhase τ))) :=
  ⟨differ_proper σ τ hσ hτ hne hmirror, not_both_isolated C hC σ τ hσ hτ⟩

/-- A word of strictly higher Ising energy than another is no local minimum: every partial
turn toward the other word already lowers the energy. -/
theorem higher_word_descends (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (σ τ : ι → ℝ)
    (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (hτ : ∀ i, τ i = 1 ∨ τ i = -1)
    (hlow : ising C τ < ising C σ) (φ : ℝ) (hφ : cos φ < 1) :
    energy C (rotate (differ σ τ) φ (wordPhase σ)) < energy C (wordPhase σ) := by
  apply no_barrier C hC (wordPhase σ) (word_equilibrium C σ hσ) _ _ φ hφ
  rw [energy_half_turn_word C σ hσ, flip_differ σ τ hσ hτ, energy_word C σ hσ]
  exact hlow

omit [DecidableEq ι] in
/-- BR-06. A word that the coupling returns exactly has Ising energy minus half the number
of symbols. -/
theorem ising_of_fixed (C : ι → ι → ℝ) (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hfix : ∀ i, ∑ j, C i j * σ j = σ i) :
    ising C σ = -(Fintype.card ι : ℝ) / 2 := by
  unfold ising
  have row : ∀ i, ∑ j, C i j * (σ i * σ j) = 1 := by
    intro i
    have : ∑ j, C i j * (σ i * σ j) = σ i * ∑ j, C i j * σ j := by
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun j _ => by ring
    rw [this, hfix i]
    rcases hσ i with h | h <;> rw [h] <;> ring
  rw [Finset.sum_congr rfl fun i _ => row i]
  simp
  ring

/-- BR-06. **A memory that returns two words exactly joins them by a flat line.** This
covers the decorrelating rule, whose defining property is that it returns each stored word. -/
theorem fixed_words_flat (C : ι → ι → ℝ) (hC : ∀ i j, C i j = C j i) (σ τ : ι → ℝ)
    (hσ : ∀ i, σ i = 1 ∨ σ i = -1) (hτ : ∀ i, τ i = 1 ∨ τ i = -1)
    (fixσ : ∀ i, ∑ j, C i j * σ j = σ i) (fixτ : ∀ i, ∑ j, C i j * τ j = τ i) (φ : ℝ) :
    energy C (rotate (differ σ τ) φ (wordPhase σ)) = energy C (wordPhase σ) := by
  apply flat_line C hC (wordPhase σ) (word_equilibrium C σ hσ)
  rw [energy_half_turn_word C σ hσ, flip_differ σ τ hσ hτ, energy_word C σ hσ,
    ising_of_fixed C σ hσ fixσ, ising_of_fixed C τ hτ fixτ]

/-! ## BR-08. The smallest case, checkable by hand

Two oscillators joined by a coupling of strength one. In phase, they rest. Turning the
second one by `φ` gives the energy `-cos φ`, which is the straight line in `cos φ` between
`-1` in phase and `+1` in antiphase. -/

example (φ : ℝ) :
    energy (fun i j : Fin 2 => if i = j then 0 else 1) (rotate {1} φ fun _ => 0) = -cos φ := by
  simp [energy, rotate, Fin.sum_univ_two]
  ring

end

/-! ## BR-07. The three development sets under the present pair memory

An exact integer calculation, and no theorem. The twelve words repeat the three files
`words.txt` of the development sets. On the sixteen bit centers the present pair memory is
a positive multiple of the sum over the four stored words of the outer product of the word
with itself, so a word has lower Ising energy exactly when the sum of its squared overlaps
with the four stored words is larger. On every set the complementary pair scores highest
and the two other words score strictly lower. By `higher_word_descends` each of those two
words then has a path of falling energy toward the pair. -/

private def signs (w : String) : List Int := w.toList.map fun c => if c == '1' then 1 else -1

private def overlap (a b : String) : Int :=
  ((signs a).zip (signs b)).foldl (fun s p => s + p.1 * p.2) 0

/-- Sum of squared overlaps with the stored words: larger means lower Ising energy. -/
private def score (library : List String) (w : String) : Int :=
  library.foldl (fun s v => s + overlap v w * overlap v w) 0

private def original := ["0011010011110001", "1100101100001110", "0001101010100001", "0101000001110001"]
private def second := ["0010110101010010", "1101001010101101", "0110111001011001", "1100110011000010"]
private def third := ["1011100110010101", "0100011001101010", "0101111010101110", "0101010010001001"]

#guard original.map (score original) == [592, 592, 304, 400]
#guard second.map (score second) == [544, 544, 288, 288]
#guard third.map (score third) == [552, 552, 344, 280]
#guard [original, second, third].all fun l =>
  overlap l[0]! l[1]! == -16 && score l l[2]! < score l l[0]! && score l l[3]! < score l l[0]!

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``BlockRotation.rotate_changes_relative_phase, ``BlockRotation.cos_rotate,
      ``BlockRotation.boundary_sine_sum, ``BlockRotation.energy_rotate,
      ``BlockRotation.energy_rotate_of_equilibrium, ``BlockRotation.energy_interpolates,
      ``BlockRotation.no_barrier, ``BlockRotation.flat_line, ``BlockRotation.never_rises,
      ``BlockRotation.descends_monotonically, ``BlockRotation.word_equilibrium,
      ``BlockRotation.energy_word, ``BlockRotation.energy_half_turn_word,
      ``BlockRotation.word_path, ``BlockRotation.flip_differ,
      ``BlockRotation.not_both_isolated, ``BlockRotation.differ_proper,
      ``BlockRotation.energy_rotate_all, ``BlockRotation.distinct_words_not_both_isolated,
      ``BlockRotation.higher_word_descends,
      ``BlockRotation.ising_of_fixed, ``BlockRotation.fixed_words_flat] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end BlockRotation
