module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Error-driven site weights for the pair memory

The [experiment page](../../docs/experiments/one-run-recall-with-error-driven-learning.md)
freezes a memory in which every site keeps one learning weight per word, and records the
review findings ED-01 through ED-09. A link stores the signed pair statistic of
[ADR-123](../../docs/decisions/ADR-123.md), weighted by the sum of the weights of its two
sites. Equal weights give the equal episode mean of [ADR-124](../../docs/decisions/ADR-124.md).
The statements below cover the algebra the protocol relies on. The path statement concerns
the sixteen bit centers taken alone, without shoulder and background sites. Nothing here
follows a trajectory of the oscillator.
-/

namespace ErrorDrivenMemory
noncomputable section

/-- Twice the negative pair energy of unit phases with cosine parts `x` and sine parts `y`:
every link counts its stored value times the alignment of its two phases. -/
private def depth {ι : Type} (s : Finset ι) (J : ι → ι → ℝ) (x y : ι → ℝ) : ℝ :=
  ∑ k ∈ s, ∑ l ∈ s, J k l * (x k * x l + y k * y l)

/-- The depth of a word: the same sum with every phase on the bit axis. -/
private def wordDepth {ι : Type} (s : Finset ι) (J : ι → ι → ℝ) (b : ι → ℝ) : ℝ :=
  ∑ k ∈ s, ∑ l ∈ s, J k l * (b k * b l)

-- ED-02. Turn the positions where two words agree one way and the others the opposite
-- way. Every phase keeps unit length along this path.
private theorem path_keeps_unit_length (b c t : ℝ) (hb : b ^ 2 = 1) (hc : c ^ 2 = 1) :
    (Real.cos t * b) ^ 2 + (Real.sin t * c) ^ 2 = 1 := by
  have h := Real.sin_sq_add_cos_sq t
  nlinarith [h, hb, hc]

-- Along the path the depth is the mix of the two word depths, for any stored matrix.
private theorem depth_along_path {ι : Type} (s : Finset ι) (J : ι → ι → ℝ) (b c : ι → ℝ)
    (t : ℝ) :
    depth s J (fun k => Real.cos t * b k) (fun k => Real.sin t * c k) =
      Real.cos t ^ 2 * wordDepth s J b + Real.sin t ^ 2 * wordDepth s J c := by
  simp only [depth, wordDepth, Finset.mul_sum]
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [← Finset.sum_add_distrib]
  exact Finset.sum_congr rfl fun l _ => by ring

-- The squared distance of a phase on the path from its place in the first word.
private theorem path_distance (b c t : ℝ) (hb : b ^ 2 = 1) (hc : c ^ 2 = 1) :
    (Real.cos t * b - b) ^ 2 + (Real.sin t * c) ^ 2 = 2 * (1 - Real.cos t) := by
  have h := Real.sin_sq_add_cos_sq t
  nlinarith [h, hb, hc]

-- A word that is shallower than another is no resting state of the pair energy on the
-- bit centers: within any distance there are unit phases that lie strictly deeper.
private theorem shallower_word_is_not_a_resting_state {ι : Type} (s : Finset ι)
    (J : ι → ι → ℝ) (b c : ι → ℝ) (hb : ∀ k, b k ^ 2 = 1) (hc : ∀ k, c k ^ 2 = 1)
    (deeper : wordDepth s J b < wordDepth s J c) (ε : ℝ) (hε : 0 < ε) :
    ∃ x y : ι → ℝ, (∀ k, x k ^ 2 + y k ^ 2 = 1) ∧
      (∀ k, (x k - b k) ^ 2 + y k ^ 2 ≤ ε ^ 2) ∧
      depth s J b (fun _ => 0) < depth s J x y := by
  let t := min ε 1
  have ht : 0 < t := lt_min hε one_pos
  have ht1 : t ≤ 1 := min_le_right ε 1
  have htε : t ≤ ε := min_le_left ε 1
  have hsin : 0 < Real.sin t :=
    Real.sin_pos_of_pos_of_lt_pi ht (lt_of_le_of_lt ht1 (by linarith [Real.two_le_pi]))
  refine ⟨fun k => Real.cos t * b k, fun k => Real.sin t * c k, ?_, ?_, ?_⟩
  · exact fun k => path_keeps_unit_length (b k) (c k) t (hb k) (hc k)
  · intro k
    have hcos := Real.one_sub_sq_div_two_le_cos (x := t)
    have hd := path_distance (b k) (c k) t (hb k) (hc k)
    simp only at hd ⊢
    nlinarith [hd, hcos, mul_le_mul htε htε ht.le hε.le]
  · rw [depth_along_path]
    have start : depth s J b (fun _ => 0) = wordDepth s J b := by
      simp [depth, wordDepth]
    have turned : Real.cos t ^ 2 = 1 - Real.sin t ^ 2 := by
      linarith [Real.sin_sq_add_cos_sq t]
    have gain := mul_pos (pow_pos hsin 2) (sub_pos.mpr deeper)
    rw [start, turned]
    linarith [gain]

/-- The stored value of a link: every word's pair statistic `C w i j`, weighted by the
learning weights of the two sites of the link. -/
private def memory {ω ι : Type} (words : Finset ω) (d : ω → ι → ℝ) (C : ω → ι → ι → ℝ)
    (i j : ι) : ℝ :=
  ∑ w ∈ words, (d w i + d w j) * C w i j

-- ED-03. Equal weights of one eighth give the equal mean over four words, the
-- present memory. In general equal weights `a` store `2 a` times the summed statistic.
private theorem equal_weights_store_the_sum {ω ι : Type} (words : Finset ω) (a : ℝ)
    (C : ω → ι → ι → ℝ) (i j : ι) :
    memory words (fun _ _ => a) C i j = 2 * a * ∑ w ∈ words, C w i j := by
  simp only [memory, Finset.mul_sum]
  exact Finset.sum_congr rfl fun w _ => by ring

private theorem one_eighth_stores_the_present_mean {ω ι : Type} (words : Finset ω)
    (C : ω → ι → ι → ℝ) (i j : ι) :
    memory words (fun _ _ => 1 / 8) C i j = (∑ w ∈ words, C w i j) / 4 := by
  rw [equal_weights_store_the_sum]
  ring

-- A symmetric statistic gives a symmetric memory, whatever the weights.
private theorem memory_is_symmetric {ω ι : Type} (words : Finset ω) (d : ω → ι → ℝ)
    (C : ω → ι → ι → ℝ) (hC : ∀ w i j, C w i j = C w j i) (i j : ι) :
    memory words d C i j = memory words d C j i := by
  simp only [memory]
  exact Finset.sum_congr rfl fun w _ => by rw [hC w i j]; ring

-- ED-04. Scaling every weight scales the memory, and a scaled memory pulls like a
-- scaled gain. Overall strength is therefore one number, and it has to be matched.
private theorem scaled_weights_scale_the_memory {ω ι : Type} (words : Finset ω) (a : ℝ)
    (d : ω → ι → ℝ) (C : ω → ι → ι → ℝ) (i j : ι) :
    memory words (fun w k => a * d w k) C i j = a * memory words d C i j := by
  simp only [memory, Finset.mul_sum]
  exact Finset.sum_congr rfl fun w _ => by ring

private theorem scaled_memory_acts_as_gain {ι : Type} (s : Finset ι) (g a : ℝ)
    (row angle : ι → ℝ) (here : ℝ) :
    ∑ j ∈ s, g * (a * row j) * Real.sin (angle j - here) =
      (g * a) * ∑ j ∈ s, row j * Real.sin (angle j - here) := by
  rw [Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

-- Dividing the learning counts by eight times their mean hands out one eighth per word
-- and position on average, as the present memory does. With every count equal to one the
-- weight is exactly one eighth.
private theorem matched_total_weight {κ : Type} (s : Finset κ) (n : κ → ℝ)
    (hn : ∑ p ∈ s, n p ≠ 0) (hs : (s.card : ℝ) ≠ 0) :
    ∑ p ∈ s, n p / (8 * ((∑ q ∈ s, n q) / s.card)) = s.card / 8 := by
  simp only [div_eq_mul_inv]
  rw [← Finset.sum_mul]
  field_simp

private theorem equal_counts_give_one_eighth {κ : Type} (s : Finset κ)
    (hs : (s.card : ℝ) ≠ 0) :
    (1 : ℝ) / (8 * ((∑ _q ∈ s, (1 : ℝ)) / s.card)) = 1 / 8 := by
  rw [Finset.sum_const, nsmul_eq_mul, mul_one, div_self hs, mul_one]

-- ED-05. At a bit center the field from another position arrives through that
-- position's center and shoulders. When a link is the site's sine amplitude `a j` times
-- the stored agreement `J l`, and the site's sine is `a j` times the bit `b l`, the
-- reading is the summed squared amplitude times the agreement field of the positions.
private theorem center_reading {π ι : Type} (others : Finset π) (reach : π → Finset ι)
    (a : ι → ℝ) (J b : π → ℝ) (A : ℝ) (hA : ∀ l ∈ others, ∑ j ∈ reach l, a j ^ 2 = A) :
    ∑ l ∈ others, ∑ j ∈ reach l, (a j * J l) * (a j * b l) =
      A * ∑ l ∈ others, J l * b l := by
  rw [Finset.mul_sum]
  refine Finset.sum_congr rfl fun l hl => ?_
  rw [← hA l hl, Finset.sum_mul]
  exact Finset.sum_congr rfl fun j _ => by ring

-- ED-06. One learning step at a position adds the word's agreement to each of its links.
-- The field that holds the position for that word rises by the number of other positions.
private theorem learning_step_raises_the_field {π : Type} (others : Finset π)
    (row b : π → ℝ) (here : ℝ) (hhere : here ^ 2 = 1) (hb : ∀ l ∈ others, b l ^ 2 = 1) :
    here * ∑ l ∈ others, (row l + here * b l) * b l =
      here * ∑ l ∈ others, row l * b l + others.card := by
  have each : ∀ l ∈ others, (row l + here * b l) * b l = row l * b l + here * b l ^ 2 :=
    fun l _ => by ring
  rw [Finset.sum_congr rfl each, Finset.sum_add_distrib, mul_add]
  have ones : ∑ l ∈ others, here * b l ^ 2 = others.card * here := by
    rw [Finset.sum_congr rfl fun l hl => by rw [hb l hl, mul_one], Finset.sum_const,
      nsmul_eq_mul]
  rw [ones]
  nlinarith [hhere]

-- ED-08. Gain times step keeps its archived value: one quarter over 20 steps per time
-- unit at the primary size and over 40 at the refined size.
private theorem arm_steps :
    ((1 : ℚ) / 80 = (1 / 4) / 20) ∧ ((4 : ℚ) / 320 = (1 / 4) / 20) ∧
    ((1 : ℚ) / 160 = (1 / 4) / 40) ∧ ((4 : ℚ) / 640 = (1 / 4) / 40) := by
  norm_num

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``path_keeps_unit_length, ``depth_along_path, ``path_distance,
      ``shallower_word_is_not_a_resting_state, ``equal_weights_store_the_sum,
      ``one_eighth_stores_the_present_mean, ``memory_is_symmetric,
      ``scaled_weights_scale_the_memory, ``scaled_memory_acts_as_gain,
      ``matched_total_weight, ``equal_counts_give_one_eighth, ``center_reading,
      ``learning_step_raises_the_field, ``arm_steps] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end ErrorDrivenMemory
