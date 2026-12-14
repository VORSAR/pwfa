module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# A decoder that treats mirror images alike must miss some cues

Under a real pair memory with no lag, mirroring every phase reverses every velocity, so
the mirror image of a cue is carried to the mirror image of the answer. An outside review
pointed out that a decoder with this property cannot recall every cue that has a single
correct answer. The [note on stored fields](../../docs/research/stored-fields-on-the-grid.md)
records the review and what has been checked. This file proves the reversal of the
velocities, states the obstruction for any decoder, and checks one instance in the second
development library by evaluation. It follows no trajectory and counts nothing.
-/

namespace MirrorImageDecoders

/-- Velocity of site `i` under a real pair memory with no lag. -/
private noncomputable def velocity {S : Type} [Fintype S] (memory : S → S → ℝ) (θ : S → ℝ)
    (i : S) : ℝ :=
  ∑ j, memory i j * Real.sin (θ j - θ i)

-- Mirroring every phase reverses every velocity. The mirror image of a field
-- therefore moves as the mirror image of the field moves.
private theorem velocity_of_mirror_image {S : Type} [Fintype S] (memory : S → S → ℝ)
    (θ : S → ℝ) (i : S) : velocity memory (fun x => -θ x) i = -velocity memory θ i := by
  unfold velocity
  rw [← Finset.sum_neg_distrib]
  refine Finset.sum_congr rfl fun j _ => ?_
  rw [show -θ j - -θ i = -(θ j - θ i) by ring, Real.sin_neg]
  ring

-- Take any decoder that answers a mirrored cue with the mirrored answer. If the
-- right answer to a cue is `t` and the right answer to its mirror image is `u`,
-- and `u` is not the mirror image of `t`, the decoder is wrong on one of the two.
private theorem mirror_respecting_decoder_misses_one {Cue Word : Type}
    (mirrorCue : Cue → Cue) (mirror : Word → Word) (decode : Cue → Word)
    (respects : ∀ y, decode (mirrorCue y) = mirror (decode y))
    (y : Cue) (t u : Word) (apart : u ≠ mirror t) :
    decode y ≠ t ∨ decode (mirrorCue y) ≠ u := by
  by_cases h : decode y = t
  · right
    rw [respects, h]
    exact fun e => apart e.symm
  · exact Or.inl h

/-- Mirror image of a printed word or cue. An omitted symbol stays omitted. -/
private def opposite (s : String) : String :=
  s.map fun c => if c == '0' then '1' else if c == '1' then '0' else c

/-- Number of shown symbols of a cue that differ from a word. -/
private def mismatches (cue word : String) : Nat :=
  ((cue.toList.zip word.toList).filter fun (a, b) => a != '?' && a != b).length

/-- The stored words a cue fits when exactly three shown symbols are known to be wrong. -/
private def fits (library : List String) (cue : String) : List String :=
  library.filter fun w => mismatches cue w == 3

/-- The second development library. Its first two words are mirror images. -/
private def second : List String :=
  ["0010110101010010", "1101001010101101", "0110111001011001", "1100110011000010"]

/-- Word 3 with three symbols omitted and three flipped. -/
private def cue := "?0110?1?01011001"

-- The cue fits word 3 only. Its mirror image fits word 4 only. Word 4 is not the
-- mirror image of word 3. So no decoder that respects mirroring answers both.
#guard (cue.toList.filter (· == '?')).length == 3
#guard fits second cue == ["0110111001011001"]
#guard fits second (opposite cue) == ["1100110011000010"]
#guard opposite "0110111001011001" != "1100110011000010"
#guard opposite "0010110101010010" == "1101001010101101"

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``velocity_of_mirror_image, ``mirror_respecting_decoder_misses_one] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end MirrorImageDecoders
