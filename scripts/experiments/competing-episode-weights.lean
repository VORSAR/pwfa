module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Field
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Episode weights that follow the match with the present field

The [competing-patterns experiment](../../docs/experiments/one-run-recall-with-competing-patterns.md)
keeps the four held episode summaries apart and averages them during retrieval with
weights that add up to one. Its frozen protocol lists the statements checked here and
its review records the findings PC-01 through PC-11. Each summary is the signed pair
alignment of [ADR-123](../../docs/decisions/ADR-123.md), and the learned field keeps the
form of [ADR-128](../../docs/decisions/ADR-128.md). The statements hold for arbitrary
sites, phases and weights unless a line says otherwise. None of them follows a
trajectory, and none says that the oscillator recalls a word.
-/

namespace CompetingEpisodeWeights
noncomputable section

open scoped ComplexConjugate

/-- Stored pair value of one episode between two sites: the signed alignment. -/
private def summary {ι : Type} (ξ : ι → ℂ) (i j : ι) : ℝ := (conj (ξ i) * ξ j).re

-- An episode acts through two overlaps: the overlap of the field with the word
-- and the overlap with its mirror image. The storage note describes this
-- calculation, and the simulator computes the right-hand side.
private theorem episode_field {ι : Type} (s : Finset ι) (ξ z : ι → ℂ) (i : ι) :
    ∑ j ∈ s, (summary ξ i j : ℂ) * z j =
      (ξ i * ∑ j ∈ s, conj (ξ j) * z j + conj (ξ i) * ∑ j ∈ s, ξ j * z j) / 2 := by
  have term (j : ι) : (summary ξ i j : ℂ) * z j =
      (ξ i * (conj (ξ j) * z j) + conj (ξ i) * (ξ j * z j)) / 2 := by
    simp only [summary, Complex.re_eq_add_conj, map_mul, Complex.conj_conj]
    ring
  rw [Finset.sum_congr rfl fun j _ => term j, Finset.mul_sum, Finset.mul_sum,
    ← Finset.sum_add_distrib, Finset.sum_div]

-- The learned field of a weighted memory is the weighted sum of those terms.
private theorem weighted_field {ι κ : Type} (s : Finset ι) (words : Finset κ) (w : κ → ℝ)
    (ξ : κ → ι → ℂ) (z : ι → ℂ) (i : ι) :
    ∑ j ∈ s, ((∑ μ ∈ words, w μ * summary (ξ μ) i j : ℝ) : ℂ) * z j =
      ∑ μ ∈ words, (w μ : ℂ) *
        ((ξ μ i * ∑ j ∈ s, conj (ξ μ j) * z j + conj (ξ μ i) * ∑ j ∈ s, ξ μ j * z j) / 2) := by
  simp only [Complex.ofReal_sum, Complex.ofReal_mul, Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun μ _ => ?_
  rw [← episode_field, Finset.mul_sum]
  exact Finset.sum_congr rfl fun j _ => by ring

/-- The weight of an episode: its powered match divided by the sum over all episodes. -/
private def weight {κ : Type} (words : Finset κ) (x : κ → ℝ) (μ : κ) : ℝ :=
  x μ / ∑ ν ∈ words, x ν

-- PC-03. The weights add up to one whenever the powered matches are not all zero.
private theorem weights_sum_one {κ : Type} (words : Finset κ) (x : κ → ℝ)
    (h : ∑ ν ∈ words, x ν ≠ 0) : ∑ μ ∈ words, weight words x μ = 1 := by
  simp only [weight]
  rw [← Finset.sum_div, div_self h]

private theorem weight_nonneg {κ : Type} (words : Finset κ) (x : κ → ℝ)
    (hx : ∀ ν ∈ words, 0 ≤ x ν) (μ : κ) (hμ : μ ∈ words) : 0 ≤ weight words x μ :=
  div_nonneg (hx μ hμ) (Finset.sum_nonneg hx)

private theorem weight_le_one {κ : Type} (words : Finset κ) (x : κ → ℝ)
    (hx : ∀ ν ∈ words, 0 ≤ x ν) (μ : κ) (hμ : μ ∈ words) : weight words x μ ≤ 1 := by
  refine div_le_one_of_le₀ ?_ (Finset.sum_nonneg hx)
  exact Finset.single_le_sum hx hμ

-- PC-01. At power one the exponent is zero, so every weight of four episodes is
-- one quarter whatever the matches are, a zero match included.
private theorem power_one_weights (m : Fin 4 → ℝ) (μ : Fin 4) :
    weight Finset.univ (fun ν => m ν ^ (1 - 1)) μ = 1 / 4 := by
  simp [weight]

-- With those weights the weighted memory is the present equal-weight mean, entry
-- by entry.
private theorem power_one_is_present (m entry : Fin 4 → ℝ) :
    ∑ μ, weight Finset.univ (fun ν => m ν ^ (1 - 1)) μ * entry μ = (1 / 4) * ∑ μ, entry μ := by
  simp only [power_one_weights, Finset.mul_sum]

-- PC-02. A stored value on which every episode agrees is untouched by any
-- weights that add up to one.
private theorem shared_entry {κ : Type} (words : Finset κ) (w entry : κ → ℝ) (c : ℝ)
    (hw : ∑ μ ∈ words, w μ = 1) (h : ∀ μ ∈ words, entry μ = c) :
    ∑ μ ∈ words, w μ * entry μ = c := by
  rw [Finset.sum_congr rfl fun μ hμ => by rw [h μ hμ], ← Finset.sum_mul, hw, one_mul]

-- The diagonal is such a value: a unit phase is fully aligned with itself.
private theorem diagonal_entry {ι : Type} (ξ : ι → ℂ) (i : ι) (h : Complex.normSq (ξ i) = 1) :
    summary ξ i i = 1 := by
  rw [summary, ← Complex.normSq_eq_conj_mul_self, Complex.ofReal_re, h]

/-- A presented 1 has sign `+1` and a presented 0 has sign `-1`. -/
private def sign (b : Bool) : ℝ := if b then 1 else -1

private def phase (a : ℝ) : ℂ := ⟨Real.cos a, Real.sin a⟩

-- So is every value stored with a background site at angle zero. A site
-- prepared at angle `α` on the side of its bit stores `cos α` with it, and the
-- bit does not enter. At a bit center `α` is a quarter turn and the value is zero.
private theorem background_entry (α : ℝ) (b : Bool) :
    (conj (phase (α * sign b)) * phase 0).re = Real.cos α := by
  cases b <;> simp [phase, sign, Complex.mul_re]

-- Stored values of unit phases lie between -1 and 1.
private theorem summary_bounded {ι : Type} (ξ : ι → ℂ) (i j : ι)
    (hi : ‖ξ i‖ = 1) (hj : ‖ξ j‖ = 1) : |summary ξ i j| ≤ 1 := by
  calc |summary ξ i j| ≤ ‖conj (ξ i) * ξ j‖ := Complex.abs_re_le_norm _
    _ = 1 := by rw [norm_mul, Complex.norm_conj, hi, hj, mul_one]

-- A weighted mean of such values stays between -1 and 1.
private theorem weighted_entry_bounded {κ : Type} (words : Finset κ) (w entry : κ → ℝ)
    (hw : ∀ μ ∈ words, 0 ≤ w μ) (hsum : ∑ μ ∈ words, w μ = 1)
    (h : ∀ μ ∈ words, |entry μ| ≤ 1) : |∑ μ ∈ words, w μ * entry μ| ≤ 1 := by
  calc |∑ μ ∈ words, w μ * entry μ| ≤ ∑ μ ∈ words, |w μ * entry μ| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ μ ∈ words, w μ := by
        refine Finset.sum_le_sum fun μ hμ => ?_
        rw [abs_mul, abs_of_nonneg (hw μ hμ)]
        simpa using mul_le_mul_of_nonneg_left (h μ hμ) (hw μ hμ)
    _ = 1 := hsum

/-- The match before division by the squared number of measured sites: stored
pair alignment times present pair alignment, summed over all pairs. -/
private def pairMatch {ι : Type} (s : Finset ι) (ξ z : ι → ℂ) : ℝ :=
  ∑ k ∈ s, ∑ l ∈ s, summary ξ k l * summary z k l

-- The match is half the squared overlap with the word plus half the squared
-- overlap with its mirror image.
private theorem match_as_overlaps {ι : Type} (s : Finset ι) (ξ z : ι → ℂ) :
    pairMatch s ξ z =
      (Complex.normSq (∑ k ∈ s, conj (ξ k) * z k) + Complex.normSq (∑ k ∈ s, ξ k * z k)) / 2 := by
  have expand (u : ι → ℂ) :
      Complex.normSq (∑ k ∈ s, u k) = ∑ k ∈ s, ∑ l ∈ s, (conj (u k) * u l).re := by
    rw [← Complex.ofReal_re (Complex.normSq _), Complex.normSq_eq_conj_mul_self, map_sum,
      Finset.sum_mul_sum, Complex.re_sum]
    exact Finset.sum_congr rfl fun k _ => Complex.re_sum _ _
  rw [expand, expand, ← Finset.sum_add_distrib, Finset.sum_div, pairMatch]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [← Finset.sum_add_distrib, Finset.sum_div]
  refine Finset.sum_congr rfl fun l _ => ?_
  simp only [summary, map_mul, Complex.conj_conj, Complex.mul_re, Complex.mul_im,
    Complex.conj_re, Complex.conj_im]
  ring

-- PC-04. Replacing the word by its mirror image leaves every stored value and
-- therefore the match unchanged.
private theorem mirror_summary {ι : Type} (ξ : ι → ℂ) (i j : ι) :
    summary (fun k => conj (ξ k)) i j = summary ξ i j := by
  simp only [summary, Complex.conj_conj, Complex.mul_re, Complex.conj_re, Complex.conj_im]
  ring

private theorem mirror_match {ι : Type} (s : Finset ι) (ξ z : ι → ℂ) :
    pairMatch s (fun k => conj (ξ k)) z = pairMatch s ξ z := by
  simp only [pairMatch, mirror_summary]

-- PC-05. Turning every measured site by a common unit phase leaves the match
-- unchanged, so the weights do not see where the word sits relative to the origin.
private theorem turned_match {ι : Type} (s : Finset ι) (ξ z : ι → ℂ) (u : ℂ)
    (hu : Complex.normSq u = 1) : pairMatch s ξ (fun k => u * z k) = pairMatch s ξ z := by
  have turned (k l : ι) : summary (fun k => u * z k) k l = summary z k l := by
    have h : conj (u * z k) * (u * z l) = (Complex.normSq u : ℂ) * (conj (z k) * z l) := by
      rw [Complex.normSq_eq_conj_mul_self, map_mul]
      ring
    rw [summary, h, hu, Complex.ofReal_one, one_mul, summary]
  simp only [pairMatch, turned]

-- At the ±90° alphabet a bit center holds `σ i` with `σ` real. The overlap with
-- the mirror image is then minus the overlap with the word, so the two are
-- equal in size and the match is the squared overlap with the word.
private theorem primary_match {ι : Type} (s : Finset ι) (σ : ι → ℝ) (z : ι → ℂ) :
    pairMatch s (fun k => (σ k : ℂ) * Complex.I) z =
      Complex.normSq (∑ k ∈ s, conj ((σ k : ℂ) * Complex.I) * z k) := by
  have mirror : ∑ k ∈ s, (σ k : ℂ) * Complex.I * z k =
      -∑ k ∈ s, conj ((σ k : ℂ) * Complex.I) * z k := by
    rw [← Finset.sum_neg_distrib]
    exact Finset.sum_congr rfl fun k _ => by
      rw [map_mul, Complex.conj_ofReal, Complex.conj_I]
      ring
  rw [match_as_overlaps, mirror, Complex.normSq_neg]
  ring

-- For a prepared cue with every bit presented, the match is the square of the
-- summed products of stored and presented signs: agreements minus disagreements.
private theorem prepared_match {ι : Type} (s : Finset ι) (σ x : ι → ℝ) :
    pairMatch s (fun k => (σ k : ℂ) * Complex.I) (fun k => (x k : ℂ) * Complex.I) =
      (∑ k ∈ s, σ k * x k) ^ 2 := by
  have overlap : ∑ k ∈ s, conj ((σ k : ℂ) * Complex.I) * ((x k : ℂ) * Complex.I) =
      ((∑ k ∈ s, σ k * x k : ℝ) : ℂ) := by
    rw [Complex.ofReal_sum]
    exact Finset.sum_congr rfl fun k _ => by
      rw [map_mul, Complex.conj_ofReal, Complex.conj_I, Complex.ofReal_mul]
      linear_combination (-(σ k : ℂ) * (x k : ℂ)) * Complex.I_mul_I
  rw [primary_match, overlap, Complex.normSq_ofReal]
  ring

-- A clean word matches its own episode fully: the square of the number of sites.
private theorem clean_word_match {ι : Type} (s : Finset ι) (σ : ι → ℝ)
    (hσ : ∀ k ∈ s, σ k * σ k = 1) :
    pairMatch s (fun k => (σ k : ℂ) * Complex.I) (fun k => (σ k : ℂ) * Complex.I) =
      (s.card : ℝ) ^ 2 := by
  rw [prepared_match, Finset.sum_congr rfl hσ]
  simp

-- Say. With weights proportional to the match to the power `q = p - 1`, the
-- ratio of weight times match between two episodes is the ratio of their
-- matches to the power `p = q + 1`.
private theorem say_ratio {κ : Type} (words : Finset κ) (m : κ → ℝ) (q : ℕ) (μ ν : κ)
    (hν : m ν ≠ 0) (hsum : ∑ ι ∈ words, m ι ^ q ≠ 0) :
    (weight words (fun ι => m ι ^ q) μ * m μ) / (weight words (fun ι => m ι ^ q) ν * m ν) =
      (m μ / m ν) ^ (q + 1) := by
  simp only [weight]
  have hq : m ν ^ q ≠ 0 := pow_ne_zero q hν
  rw [div_pow, pow_succ, pow_succ]
  field_simp

-- PC-03. A weight of at most one at gain `g` never exceeds the present weight
-- of one quarter at four times that gain.
private theorem bracket (w g : ℝ) (hw : w ≤ 1) (hg : 0 ≤ g) : w * g ≤ 1 / 4 * (4 * g) := by
  nlinarith

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``episode_field, ``weighted_field, ``weights_sum_one, ``weight_nonneg,
      ``weight_le_one, ``power_one_weights, ``power_one_is_present, ``shared_entry,
      ``diagonal_entry, ``background_entry, ``summary_bounded, ``weighted_entry_bounded,
      ``match_as_overlaps, ``mirror_summary, ``mirror_match, ``turned_match, ``primary_match,
      ``prepared_match, ``clean_word_match, ``say_ratio, ``bracket] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end CompetingEpisodeWeights
