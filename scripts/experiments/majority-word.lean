module

import Mathlib.Tactic.DeriveFintype
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# The bitwise majority of three stored words

A memory that records, for every two positions, which ordered pairs of symbols occurred
in the stored words cannot tell a stored word from the bitwise majority of three of them.
The [note on stored fields](../../docs/research/stored-fields-on-the-grid.md) records why
this matters: the two unstored words that the error-driven memory settles on in the third
development library are such majority words. The statement is about symbols only. It says
nothing about any flow.
-/

namespace MajorityWord

/-- The symbol that at least two of three symbols share. -/
private def majority (x y z : Bool) : Bool := (x && y) || (x && z) || (y && z)

-- At any two positions, one of the three words agrees with the majority word
-- at both. So every ordered pair of symbols of the majority word occurs in a
-- stored word.
private theorem majority_pair_occurs (x₁ y₁ z₁ x₂ y₂ z₂ : Bool) :
    (x₁ = majority x₁ y₁ z₁ ∧ x₂ = majority x₂ y₂ z₂) ∨
    (y₁ = majority x₁ y₁ z₁ ∧ y₂ = majority x₂ y₂ z₂) ∨
    (z₁ = majority x₁ y₁ z₁ ∧ z₂ = majority x₂ y₂ z₂) := by
  cases x₁ <;> cases y₁ <;> cases z₁ <;> cases x₂ <;> cases y₂ <;> cases z₂ <;> decide

-- The same for whole words over any index set.
private theorem majority_word_pairs_occur {ι : Type} (a b c : ι → Bool) (i j : ι) :
    let m := fun k => majority (a k) (b k) (c k)
    (a i = m i ∧ a j = m j) ∨ (b i = m i ∧ b j = m j) ∨ (c i = m i ∧ c j = m j) :=
  majority_pair_occurs (a i) (b i) (c i) (a j) (b j) (c j)

/-- Read a printed word, 1 as true. -/
private def word (s : String) : List Bool := s.toList.map (· == '1')

private def majorityWord (a b c : String) : List Bool :=
  (List.zip (word a) (List.zip (word b) (word c))).map fun (x, y, z) => majority x y z

-- Third development library: the majority of words 2, 3 and 4 is the unstored
-- word on which every run of the error-driven memory settled.
#guard majorityWord "0100011001101010" "0101111010101110" "0101010010001001" ==
  word "0101011010101010"

-- Original library: the majority of words 1, 3 and 4 is two symbols from word 1.
#guard majorityWord "0011010011110001" "0001101010100001" "0101000001110001" ==
  word "0001000011110001"

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``majority_pair_occurs, ``majority_word_pairs_occur] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end MajorityWord
