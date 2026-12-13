module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Card
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# The well around a stored word when episodes are weighted by their match

The [findings note](../../docs/research/memory-solution.md) records, under review entry MW,
the scope of this file and findings MW-01 through MW-07. The companion file
`block-rotation-energy.lean` shows that an energy linear in the matches has no ridge between
two words. Here each stored episode `μ` contributes `exp (β * match μ)`, and the energy is
`-(1/β) * log` of the sum `partition`. A larger `partition` is a lower energy.

Everything concerns abstract symbols and a finite family of stored words. No trajectory of
the retrieval law is followed. The statement about paths assumes that the energy does not
rise along the path; that the retrieval law has this property is not proved here.
-/

namespace MatchWeighted
noncomputable section

open Finset Real

variable {ι : Type*} [Fintype ι]

/-- Squared length of the sum of the unit phases weighted by `w`. -/
def power (w : ι → ℝ) (θ : ι → ℝ) : ℝ :=
  (∑ i, w i * cos (θ i)) ^ 2 + (∑ i, w i * sin (θ i)) ^ 2

/-- MW-01. The same quantity as a sum over pairs: the stored pair statistic of a word held
a quarter turn either side of a reference, applied to the current state. -/
theorem power_eq_pairs (w θ : ι → ℝ) :
    power w θ = ∑ i, ∑ j, w i * w j * cos (θ i - θ j) := by
  unfold power
  rw [sq, sq, Finset.sum_mul_sum, Finset.sum_mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [cos_sub]
  ring

theorem power_le (w θ : ι → ℝ) : power w θ ≤ (∑ i, |w i|) ^ 2 := by
  rw [power_eq_pairs, sq, Finset.sum_mul_sum]
  refine Finset.sum_le_sum fun i _ => Finset.sum_le_sum fun j _ => ?_
  have h : |w i * w j * cos (θ i - θ j)| ≤ |w i| * |w j| := by
    rw [abs_mul, abs_mul]
    exact mul_le_of_le_one_right (mul_nonneg (abs_nonneg _) (abs_nonneg _)) (abs_cos_le_one _)
  exact (le_abs_self _).trans h

theorem power_nonneg (w θ : ι → ℝ) : 0 ≤ power w θ := by
  unfold power
  positivity

/-- MW-02. A word and its mirror image have the same match with every state. -/
theorem power_neg (w θ : ι → ℝ) : power (fun i => -w i) θ = power w θ := by
  unfold power
  have hc : ∑ i, -w i * cos (θ i) = -∑ i, w i * cos (θ i) := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hs : ∑ i, -w i * sin (θ i) = -∑ i, w i * sin (θ i) := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hc, hs]
  ring

/-- Parallelogram law for two weightings of the same phases. -/
theorem power_add_sub (u v θ : ι → ℝ) :
    power u θ + power v θ =
      (power (fun i => u i + v i) θ + power (fun i => u i - v i) θ) / 2 := by
  unfold power
  have hc : ∑ i, (u i + v i) * cos (θ i) = ∑ i, u i * cos (θ i) + ∑ i, v i * cos (θ i) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hs : ∑ i, (u i + v i) * sin (θ i) = ∑ i, u i * sin (θ i) + ∑ i, v i * sin (θ i) := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hc' : ∑ i, (u i - v i) * cos (θ i) = ∑ i, u i * cos (θ i) - ∑ i, v i * cos (θ i) := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  have hs' : ∑ i, (u i - v i) * sin (θ i) = ∑ i, u i * sin (θ i) - ∑ i, v i * sin (θ i) := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun i _ => by ring
  rw [hc, hs, hc', hs']
  ring

/-- Number of agreements minus number of disagreements of two words. -/
def gram (σ τ : ι → ℝ) : ℝ := ∑ i, σ i * τ i

theorem gram_self (σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) :
    gram σ σ = Fintype.card ι := by
  unfold gram
  have : ∀ i ∈ (Finset.univ : Finset ι), σ i * σ i = 1 := fun i _ => by
    rcases hσ i with h | h <;> rw [h] <;> ring
  rw [Finset.sum_congr rfl this]
  simp

theorem gram_neg_left (σ τ : ι → ℝ) : gram (fun i => -σ i) τ = -gram σ τ := by
  unfold gram
  rw [← Finset.sum_neg_distrib]
  exact Finset.sum_congr rfl fun i _ => by ring

/-- **The matches of two words are tied together.** Whatever the state, the matches with
two words cannot both be large unless the words agree or disagree almost everywhere. -/
theorem two_word_bound (σ τ θ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hτ : ∀ i, τ i = 1 ∨ τ i = -1) :
    power σ θ + power τ θ ≤ (Fintype.card ι : ℝ) ^ 2 + gram σ τ ^ 2 := by
  have hplus : ∑ i, |σ i + τ i| = (Fintype.card ι : ℝ) + gram σ τ := by
    unfold gram
    have : ∀ i ∈ (Finset.univ : Finset ι), |σ i + τ i| = 1 + σ i * τ i := fun i _ => by
      rcases hσ i with h | h <;> rcases hτ i with k | k <;> rw [h, k] <;> norm_num
    rw [Finset.sum_congr rfl this, Finset.sum_add_distrib]
    simp
  have hminus : ∑ i, |σ i - τ i| = (Fintype.card ι : ℝ) - gram σ τ := by
    unfold gram
    have : ∀ i ∈ (Finset.univ : Finset ι), |σ i - τ i| = 1 - σ i * τ i := fun i _ => by
      rcases hσ i with h | h <;> rcases hτ i with k | k <;> rw [h, k] <;> norm_num
    rw [Finset.sum_congr rfl this, Finset.sum_sub_distrib]
    simp
  have h1 := power_le (fun i => σ i + τ i) θ
  have h2 := power_le (fun i => σ i - τ i) θ
  rw [hplus] at h1
  rw [hminus] at h2
  rw [power_add_sub]
  nlinarith [h1, h2]

/-- The phase field of a word: a quarter turn either side of the reference. -/
def wordPhase (σ : ι → ℝ) (i : ι) : ℝ := π / 2 * σ i

theorem cos_quarter {a : ℝ} (ha : a = 1 ∨ a = -1) : cos (π / 2 * a) = 0 := by
  rcases ha with rfl | rfl
  · simp
  · rw [mul_neg, mul_one, cos_neg, cos_pi_div_two]

theorem sin_quarter {a : ℝ} (ha : a = 1 ∨ a = -1) : sin (π / 2 * a) = a := by
  rcases ha with rfl | rfl
  · simp
  · rw [mul_neg, mul_one, sin_neg, sin_pi_div_two]

/-- At a stored word, the match with any word is the square of their overlap. -/
theorem power_at_word (τ σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) :
    power τ (wordPhase σ) = gram τ σ ^ 2 := by
  unfold power gram wordPhase
  have hc : ∑ i, τ i * cos (π / 2 * σ i) = 0 :=
    Finset.sum_eq_zero fun i _ => by rw [cos_quarter (hσ i), mul_zero]
  have hs : ∑ i, τ i * sin (π / 2 * σ i) = ∑ i, τ i * σ i :=
    Finset.sum_congr rfl fun i _ => by rw [sin_quarter (hσ i)]
  rw [hc, hs]
  ring

/-- MW-04. A state whose match with a word is complete has the pair cosines of that word:
it is the word up to a common rotation. -/
theorem full_power_is_word (σ θ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hfull : power σ θ = (Fintype.card ι : ℝ) ^ 2) (i j : ι) :
    cos (θ i - θ j) = σ i * σ j := by
  have hterm : ∀ a b : ι, 0 ≤ 1 - σ a * σ b * cos (θ a - θ b) := fun a b => by
    have h := abs_le.mp (abs_cos_le_one (θ a - θ b))
    rcases hσ a with ha | ha <;> rcases hσ b with hb | hb <;> rw [ha, hb] <;> linarith [h.1, h.2]
  have hsum : ∑ a, ∑ b, (1 - σ a * σ b * cos (θ a - θ b)) = 0 := by
    have : ∑ a, ∑ b, (1 - σ a * σ b * cos (θ a - θ b)) =
        (Fintype.card ι : ℝ) ^ 2 - power σ θ := by
      rw [power_eq_pairs, sq]
      have hc : (Fintype.card ι : ℝ) * (Fintype.card ι : ℝ) = ∑ _a : ι, ∑ _b : ι, (1 : ℝ) := by
        simp
      rw [hc, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun a _ => ?_
      rw [← Finset.sum_sub_distrib]
    rw [this, hfull, sub_self]
  have hrow := (Finset.sum_eq_zero_iff_of_nonneg fun a _ =>
    Finset.sum_nonneg fun b _ => hterm a b).mp hsum i (Finset.mem_univ i)
  have hcell := (Finset.sum_eq_zero_iff_of_nonneg fun b _ => hterm i b).mp hrow j
    (Finset.mem_univ j)
  rcases hσ i with hi | hi <;> rcases hσ j with hj | hj <;> rw [hi, hj] at hcell ⊢ <;> linarith

/-! ## Matches as fractions, and the weighted sum over episodes -/

/-- The match of a state with a word, between zero and one. -/
def matchOf (σ θ : ι → ℝ) : ℝ := power σ θ / (Fintype.card ι : ℝ) ^ 2

/-- The overlap of two words, between minus one and one. -/
def overlap (σ τ : ι → ℝ) : ℝ := gram σ τ / (Fintype.card ι : ℝ)

variable {κ : Type*} [Fintype κ] [DecidableEq κ]

/-- Sum over the stored episodes of the exponential of the sharpness times the match. -/
def partition (β : ℝ) (ξ : κ → ι → ℝ) (θ : ι → ℝ) : ℝ :=
  ∑ μ, exp (β * matchOf (ξ μ) θ)

/-- The energy: a larger `partition` is a lower energy. -/
def energy (β : ℝ) (ξ : κ → ι → ℝ) (θ : ι → ℝ) : ℝ :=
  -(1 / β) * log (partition β ξ θ)

/-- MW-02, MW-03. The bound on `partition` at a state whose match with the target is `x`.
`same` holds the episodes that store the target word or its mirror image. -/
def envelope (β : ℝ) (ξ : κ → ι → ℝ) (ν : κ) (same : Finset κ) (x : ℝ) : ℝ :=
  (same.card : ℝ) * exp (β * x) + ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - x))

variable [Nonempty ι]

theorem card_pos' : (0 : ℝ) < (Fintype.card ι : ℝ) := by
  exact_mod_cast Fintype.card_pos

theorem match_bound (σ τ θ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (hτ : ∀ i, τ i = 1 ∨ τ i = -1) :
    matchOf σ θ ≤ 1 + overlap σ τ ^ 2 - matchOf τ θ := by
  have h := two_word_bound σ τ θ hσ hτ
  have hn : (0 : ℝ) < (Fintype.card ι : ℝ) ^ 2 := pow_pos card_pos' 2
  unfold matchOf overlap
  rw [div_pow, le_sub_iff_add_le, ← add_div, div_le_iff₀ hn]
  have : (1 + gram σ τ ^ 2 / (Fintype.card ι : ℝ) ^ 2) * (Fintype.card ι : ℝ) ^ 2 =
      (Fintype.card ι : ℝ) ^ 2 + gram σ τ ^ 2 := by
    field_simp
  rw [this]
  exact h

omit [Nonempty ι] in
theorem match_at_word (τ σ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1) :
    matchOf τ (wordPhase σ) = overlap τ σ ^ 2 := by
  unfold matchOf overlap
  rw [power_at_word τ σ hσ, div_pow]

theorem overlap_same_sq (σ τ : ι → ℝ) (hσ : ∀ i, σ i = 1 ∨ σ i = -1)
    (h : τ = σ ∨ τ = fun i => -σ i) : overlap τ σ ^ 2 = 1 := by
  have hn : (Fintype.card ι : ℝ) ≠ 0 := ne_of_gt card_pos'
  unfold overlap
  rcases h with rfl | rfl
  · rw [gram_self τ hσ]
    field_simp
  · rw [gram_neg_left, gram_self σ hσ]
    field_simp

omit [Nonempty ι] in
theorem match_same (σ τ θ : ι → ℝ) (h : τ = σ ∨ τ = fun i => -σ i) :
    matchOf τ θ = matchOf σ θ := by
  unfold matchOf
  rcases h with rfl | rfl
  · rfl
  · rw [power_neg]

/-- At every state, `partition` is at most the envelope at that state's match with the
target. -/
theorem partition_le_envelope (β : ℝ) (hβ : 0 ≤ β) (ξ : κ → ι → ℝ)
    (hξ : ∀ μ i, ξ μ i = 1 ∨ ξ μ i = -1) (ν : κ) (same : Finset κ)
    (hsame : ∀ μ ∈ same, ξ μ = ξ ν ∨ ξ μ = fun i => -ξ ν i) (θ : ι → ℝ) :
    partition β ξ θ ≤ envelope β ξ ν same (matchOf (ξ ν) θ) := by
  unfold partition envelope
  rw [← Finset.sum_add_sum_compl same]
  have hin : ∑ μ ∈ same, exp (β * matchOf (ξ μ) θ) =
      (same.card : ℝ) * exp (β * matchOf (ξ ν) θ) := by
    rw [Finset.sum_congr rfl fun μ hμ => by rw [match_same (ξ ν) (ξ μ) θ (hsame μ hμ)]]
    simp
  have hout : ∑ μ ∈ sameᶜ, exp (β * matchOf (ξ μ) θ) ≤
      ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - matchOf (ξ ν) θ)) :=
    Finset.sum_le_sum fun μ _ => exp_le_exp.mpr
      (mul_le_mul_of_nonneg_left (match_bound (ξ μ) (ξ ν) θ (hξ μ) (hξ ν)) hβ)
  rw [hin]
  linarith

/-- At the stored word, `partition` equals the envelope at full match. -/
theorem partition_at_word (β : ℝ) (ξ : κ → ι → ℝ)
    (hξ : ∀ μ i, ξ μ i = 1 ∨ ξ μ i = -1) (ν : κ) (same : Finset κ)
    (hsame : ∀ μ ∈ same, ξ μ = ξ ν ∨ ξ μ = fun i => -ξ ν i) :
    partition β ξ (wordPhase (ξ ν)) = envelope β ξ ν same 1 := by
  unfold partition envelope
  rw [← Finset.sum_add_sum_compl same]
  have hin : ∑ μ ∈ same, exp (β * matchOf (ξ μ) (wordPhase (ξ ν))) =
      (same.card : ℝ) * exp (β * 1) := by
    rw [Finset.sum_congr rfl fun μ hμ => by
      rw [match_at_word (ξ μ) (ξ ν) (hξ ν), overlap_same_sq (ξ ν) (ξ μ) (hξ ν) (hsame μ hμ)]]
    simp
  have hout : ∑ μ ∈ sameᶜ, exp (β * matchOf (ξ μ) (wordPhase (ξ ν))) =
      ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - 1)) :=
    Finset.sum_congr rfl fun μ _ => by
      rw [match_at_word (ξ μ) (ξ ν) (hξ ν)]
      ring_nf
  rw [hin, hout]

omit [Fintype ι] [Nonempty ι] in
theorem exp_chord (a b t : ℝ) (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    exp ((1 - t) * a + t * b) ≤ (1 - t) * exp a + t * exp b := by
  have h := convexOn_exp.2 (Set.mem_univ a) (Set.mem_univ b) (sub_nonneg.mpr ht1) ht0
    (by ring : (1 - t) + t = 1)
  simpa [smul_eq_mul] using h

omit [Nonempty ι] in
/-- The envelope lies below its chord. -/
theorem envelope_chord (β : ℝ) (ξ : κ → ι → ℝ) (ν : κ) (same : Finset κ) (x₀ t : ℝ)
    (ht0 : 0 ≤ t) (ht1 : t ≤ 1) :
    envelope β ξ ν same ((1 - t) * x₀ + t * 1) ≤
      (1 - t) * envelope β ξ ν same x₀ + t * envelope β ξ ν same 1 := by
  unfold envelope
  have hfirst : exp (β * ((1 - t) * x₀ + t * 1)) ≤
      (1 - t) * exp (β * x₀) + t * exp (β * 1) := by
    have h := exp_chord (β * x₀) (β * 1) t ht0 ht1
    rw [show (1 - t) * (β * x₀) + t * (β * 1) = β * ((1 - t) * x₀ + t * 1) by ring] at h
    exact h
  have hrest : ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - ((1 - t) * x₀ + t * 1))) ≤
      (1 - t) * ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - x₀))
        + t * ∑ μ ∈ sameᶜ, exp (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - 1)) := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun μ _ => ?_
    have h := exp_chord (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - x₀))
      (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - 1)) t ht0 ht1
    rw [show (1 - t) * (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - x₀))
        + t * (β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - 1))
        = β * (1 + overlap (ξ μ) (ξ ν) ^ 2 - ((1 - t) * x₀ + t * 1)) by ring] at h
    exact h
  have hcard : (0 : ℝ) ≤ (same.card : ℝ) := Nat.cast_nonneg _
  nlinarith [mul_le_mul_of_nonneg_left hfirst hcard, hrest]

/-- MW-04. **The well.** Suppose the envelope at `x₀` is below the envelope at full match.
Then every state whose match with the target is at least `x₀` and not complete has a
strictly smaller `partition` than the stored word. -/
theorem well (β : ℝ) (hβ : 0 ≤ β) (ξ : κ → ι → ℝ)
    (hξ : ∀ μ i, ξ μ i = 1 ∨ ξ μ i = -1) (ν : κ) (same : Finset κ)
    (hsame : ∀ μ ∈ same, ξ μ = ξ ν ∨ ξ μ = fun i => -ξ ν i) (x₀ : ℝ)
    (hN : envelope β ξ ν same x₀ < envelope β ξ ν same 1) (θ : ι → ℝ)
    (hlow : x₀ ≤ matchOf (ξ ν) θ) (hhigh : matchOf (ξ ν) θ < 1) :
    partition β ξ θ < partition β ξ (wordPhase (ξ ν)) := by
  set x := matchOf (ξ ν) θ with hx
  have hx₀ : x₀ < 1 := lt_of_le_of_lt hlow hhigh
  have hden : 0 < 1 - x₀ := sub_pos.mpr hx₀
  set t := (x - x₀) / (1 - x₀) with ht
  have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.mpr hlow) hden.le
  have ht1 : t < 1 := by
    rw [ht, div_lt_one hden]
    linarith
  have hxt : (1 - t) * x₀ + t * 1 = x := by
    rw [ht]
    field_simp
    ring
  have hchord := envelope_chord β ξ ν same x₀ t ht0 ht1.le
  rw [hxt] at hchord
  have hbound := partition_le_envelope β hβ ξ hξ ν same hsame θ
  rw [partition_at_word β ξ hξ ν same hsame]
  have : (1 - t) * (envelope β ξ ν same 1 - envelope β ξ ν same x₀) > 0 :=
    mul_pos (sub_pos.mpr ht1) (sub_pos.mpr hN)
  linarith

/-- The well, stated for the energy. -/
theorem well_energy (β : ℝ) (hβ : 0 < β) (ξ : κ → ι → ℝ)
    (hξ : ∀ μ i, ξ μ i = 1 ∨ ξ μ i = -1) (ν : κ) (same : Finset κ)
    (hsame : ∀ μ ∈ same, ξ μ = ξ ν ∨ ξ μ = fun i => -ξ ν i) (x₀ : ℝ)
    (hN : envelope β ξ ν same x₀ < envelope β ξ ν same 1) (θ : ι → ℝ)
    (hlow : x₀ ≤ matchOf (ξ ν) θ) (hhigh : matchOf (ξ ν) θ < 1) :
    energy β ξ (wordPhase (ξ ν)) < energy β ξ θ := by
  have hlt := well β hβ.le ξ hξ ν same hsame x₀ hN θ hlow hhigh
  have hpos : 0 < partition β ξ θ := by
    unfold partition
    exact Finset.sum_pos (fun μ _ => exp_pos _) ⟨ν, Finset.mem_univ ν⟩
  have hlog := Real.log_lt_log hpos hlt
  unfold energy
  have hinv : 0 < 1 / β := one_div_pos.mpr hβ
  nlinarith [mul_pos hinv (sub_pos.mpr hlog)]

/-- MW-05. **Trapping.** Take a path of states along which the match with the target varies
continuously and `partition` never decreases, which is to say the energy never rises. If it
starts with match above `x₀` and with `partition` above the envelope at `x₀`, its match with
the target stays above `x₀` for all later time. The hypothesis `hmono` is assumed; this
file does not prove that the retrieval law satisfies it. -/
theorem trapped (β : ℝ) (hβ : 0 ≤ β) (ξ : κ → ι → ℝ)
    (hξ : ∀ μ i, ξ μ i = 1 ∨ ξ μ i = -1) (ν : κ) (same : Finset κ)
    (hsame : ∀ μ ∈ same, ξ μ = ξ ν ∨ ξ μ = fun i => -ξ ν i) (x₀ : ℝ)
    (path : ℝ → ι → ℝ) (hcont : Continuous fun s => matchOf (ξ ν) (path s))
    (hmono : ∀ s t, 0 ≤ s → s ≤ t → partition β ξ (path s) ≤ partition β ξ (path t))
    (hstart : x₀ < matchOf (ξ ν) (path 0))
    (hZ : envelope β ξ ν same x₀ < partition β ξ (path 0)) (t : ℝ) (ht : 0 ≤ t) :
    x₀ < matchOf (ξ ν) (path t) := by
  by_contra hnot
  have hle : matchOf (ξ ν) (path t) ≤ x₀ := not_lt.mp hnot
  have hmem : x₀ ∈ Set.Icc (matchOf (ξ ν) (path t)) (matchOf (ξ ν) (path 0)) :=
    ⟨hle, hstart.le⟩
  obtain ⟨s, hs, hsx⟩ := intermediate_value_Icc' ht hcont.continuousOn hmem
  have h1 := partition_le_envelope β hβ ξ hξ ν same hsame (path s)
  have hsx' : matchOf (ξ ν) (path s) = x₀ := hsx
  rw [hsx'] at h1
  have h2 := hmono 0 s le_rfl hs.1
  linarith

end

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``MatchWeighted.power_eq_pairs, ``MatchWeighted.power_le,
      ``MatchWeighted.power_neg, ``MatchWeighted.power_add_sub,
      ``MatchWeighted.two_word_bound, ``MatchWeighted.power_at_word,
      ``MatchWeighted.full_power_is_word, ``MatchWeighted.match_bound,
      ``MatchWeighted.match_at_word, ``MatchWeighted.partition_le_envelope,
      ``MatchWeighted.partition_at_word, ``MatchWeighted.envelope_chord,
      ``MatchWeighted.well, ``MatchWeighted.well_energy, ``MatchWeighted.trapped] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end MatchWeighted
