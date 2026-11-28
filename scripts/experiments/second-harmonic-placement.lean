module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# Where a second-harmonic term may act

The [experiment page](../../docs/experiments/one-run-recall-with-a-second-harmonic-term.md)
adds a second-harmonic pull to learned retrieval and records the review findings SH-01
through SH-07. The pull of a site at angle `φ` on a site at angle `θ` is `sin 2(φ - θ)`.
These statements show why the term acts between bit centers only. A bit center at ±90°
feels no such pull from a background site at 0°, but that balance is unstable. Between
two bit centers at ±90° the balance is stable. The
[earlier file](bit-among-fixed-neighbours.lean) relates the same term to the evidence a
bit receives. As there, the other sites are held, shoulder sites are left out, and
nothing here follows a full trajectory.
-/

namespace SecondHarmonicPlacement
noncomputable section

/-- A presented 1 has sign `+1` and a presented 0 has sign `-1`. -/
private def sign (b : Bool) : ℝ := if b then 1 else -1

private theorem sign_true : sign true = 1 := by simp [sign]
private theorem sign_false : sign false = -1 := by simp [sign]

-- SH-01. A background site at 0° exerts no second-harmonic pull on a bit at ±90°.
private theorem background_balance (y : Bool) :
    Real.sin (2 * (0 - Real.pi/2 * sign y)) = 0 := by
  cases y <;> simp only [sign_true, sign_false]
  · rw [show 2 * (0 - Real.pi/2 * (-1 : ℝ)) = Real.pi by ring, Real.sin_pi]
  · rw [show 2 * (0 - Real.pi/2 * (1 : ℝ)) = -Real.pi by ring, Real.sin_neg, Real.sin_pi,
      neg_zero]

-- Displace the bit by `u` from its position `y`. Under the pull of a background
-- site its velocity toward that position is -sin u times 2 cos u. Displaced toward
-- 0° it moves on toward 0°. Displaced past 90° it moves on toward 180°.
private theorem background_toward_position (u : ℝ) (y : Bool) :
    sign y * Real.sin (2 * (0 - sign y * (Real.pi/2 - u))) =
      -(Real.sin u * (2 * Real.cos u)) := by
  cases y <;> simp only [sign_true, sign_false]
  · rw [show 2 * (0 - (-1 : ℝ) * (Real.pi/2 - u)) = Real.pi - 2 * u by ring, Real.sin_pi_sub,
      Real.sin_two_mul]
    ring
  · rw [show 2 * (0 - (1 : ℝ) * (Real.pi/2 - u)) = -(Real.pi - 2 * u) by ring, Real.sin_neg,
      Real.sin_pi_sub, Real.sin_two_mul]
    ring

-- Hence the balance against a background site is unstable on both sides: for a
-- displacement of less than 90° either way, the bit moves further from ±90°.
private theorem background_moves_away (u : ℝ) (y : Bool) (hc : 0 < Real.cos u)
    (hu : Real.sin u ≠ 0) :
    Real.sin u * (sign y * Real.sin (2 * (0 - sign y * (Real.pi/2 - u)))) < 0 := by
  rw [background_toward_position]
  have hsq : 0 < Real.sin u ^ 2 := by positivity
  nlinarith [mul_pos hsq hc]

-- Two bit centers at ±90° exert no second-harmonic pull on each other, whatever
-- their symbols. The term therefore vanishes for a prepared word.
private theorem center_balance (x y : Bool) :
    Real.sin (2 * (Real.pi/2 * sign x - Real.pi/2 * sign y)) = 0 := by
  cases x <;> cases y <;> simp only [sign_true, sign_false]
  · simp
  · rw [show 2 * (Real.pi/2 * (-1 : ℝ) - Real.pi/2 * 1) = -(2 * Real.pi) by ring, Real.sin_neg,
      Real.sin_two_pi, neg_zero]
  · rw [show 2 * (Real.pi/2 * (1 : ℝ) - Real.pi/2 * (-1)) = 2 * Real.pi by ring,
      Real.sin_two_pi]
  · simp

-- A held center at ±90° pulls a free bit at angle `θ` by sin 2θ, whatever the held
-- symbol. This restates `second_harmonic_pull` of the earlier file. At θ = 0, the
-- angle of an omitted bit, the pull vanishes and either side leads away from 0°.
private theorem held_center_pull (x : Bool) (θ : ℝ) :
    Real.sin (2 * (Real.pi/2 * sign x - θ)) = Real.sin (2 * θ) := by
  cases x <;> simp only [sign_true, sign_false]
  · rw [show 2 * (Real.pi/2 * (-1 : ℝ) - θ) = -(2 * θ) - Real.pi by ring, Real.sin_sub_pi,
      Real.sin_neg]
    ring
  · rw [show 2 * (Real.pi/2 * (1 : ℝ) - θ) = Real.pi - 2 * θ by ring, Real.sin_pi_sub]

-- Displace the bit by `u` from its position `y`. Under the pull of another bit
-- center at ±90° its velocity toward that position is sin u times 2 cos u.
private theorem center_toward_position (u : ℝ) (x y : Bool) :
    sign y * Real.sin (2 * (Real.pi/2 * sign x - sign y * (Real.pi/2 - u))) =
      Real.sin u * (2 * Real.cos u) := by
  rw [held_center_pull]
  cases y <;> simp only [sign_true, sign_false]
  · rw [show 2 * ((-1 : ℝ) * (Real.pi/2 - u)) = -(Real.pi - 2 * u) by ring, Real.sin_neg,
      Real.sin_pi_sub, Real.sin_two_mul]
    ring
  · rw [show 2 * ((1 : ℝ) * (Real.pi/2 - u)) = Real.pi - 2 * u by ring, Real.sin_pi_sub,
      Real.sin_two_mul]
    ring

-- Hence the balance between two bit centers is stable: for a displacement of less
-- than 90° either way, the bit moves back toward its position.
private theorem centers_restore (u : ℝ) (x y : Bool) (hc : 0 < Real.cos u)
    (hu : Real.sin u ≠ 0) :
    0 < Real.sin u *
      (sign y * Real.sin (2 * (Real.pi/2 * sign x - sign y * (Real.pi/2 - u)))) := by
  rw [center_toward_position]
  have hsq : 0 < Real.sin u ^ 2 := by positivity
  nlinarith [mul_pos hsq hc]

-- A term over every site would count the two kinds together. Held centers at ±90°
-- and background sites at 0° give the number of centers minus the number of
-- background sites, times sin 2θ.
private theorem population_pull {ι κ : Type} (centers : Finset ι) (background : Finset κ)
    (cue : ι → Bool) (θ : ℝ) :
    ∑ a ∈ centers, Real.sin (2 * (Real.pi/2 * sign (cue a) - θ)) +
        ∑ _b ∈ background, Real.sin (2 * (0 - θ)) =
      ((centers.card : ℝ) - background.card) * Real.sin (2 * θ) := by
  simp only [held_center_pull, Finset.sum_const, nsmul_eq_mul]
  rw [show 2 * (0 - θ) = -(2 * θ) by ring, Real.sin_neg]
  ring

-- With evidence `h` and strength `ε` per site, the velocity toward position `y` has
-- the form of `toward_position` in the earlier file, with total strength ε times
-- (centers minus background). The grid has 15 other centers and 80 background
-- sites, so a term over every site would push each bit off its position.
private theorem population_toward_position {ι κ : Type} (centers : Finset ι)
    (background : Finset κ) (cue : ι → Bool) (h ε u : ℝ) (y : Bool) :
    sign y * (h * Real.cos (sign y * (Real.pi/2 - u)) +
        ε * (∑ a ∈ centers, Real.sin (2 * (Real.pi/2 * sign (cue a) - sign y * (Real.pi/2 - u))) +
          ∑ _b ∈ background, Real.sin (2 * (0 - sign y * (Real.pi/2 - u))))) =
      Real.sin u *
        (sign y * h + 2 * (ε * ((centers.card : ℝ) - background.card)) * Real.cos u) := by
  rw [population_pull]
  cases y <;> simp only [sign_true, sign_false]
  · rw [show (-1 : ℝ) * (Real.pi/2 - u) = -(Real.pi/2 - u) by ring, Real.cos_neg,
      Real.cos_pi_div_two_sub, show 2 * -(Real.pi/2 - u) = -(Real.pi - 2 * u) by ring,
      Real.sin_neg, Real.sin_pi_sub, Real.sin_two_mul]
    ring
  · rw [show (1 : ℝ) * (Real.pi/2 - u) = Real.pi/2 - u by ring, Real.cos_pi_div_two_sub,
      show 2 * (Real.pi/2 - u) = Real.pi - 2 * u by ring, Real.sin_pi_sub, Real.sin_two_mul]
    ring

-- SH-02. The term depends on differences between bit centers only. Turning every
-- bit center by the same angle `r` leaves it unchanged, so it does not tie the
-- bits to the origin that the readout uses.
private theorem common_rotation (φ θ r : ℝ) :
    Real.sin (2 * ((φ + r) - (θ + r))) = Real.sin (2 * (φ - θ)) := by
  rw [show (φ + r) - (θ + r) = φ - θ by ring]

-- The simulator holds the cosine and sine of each angle and forms the pull of one
-- center on another as twice the sine times the cosine of their difference.
private theorem pair_product_form (φ θ : ℝ) :
    Real.sin (2 * (φ - θ)) =
      2 * (Real.sin φ * Real.cos θ - Real.cos φ * Real.sin θ) *
        (Real.cos φ * Real.cos θ + Real.sin φ * Real.sin θ) := by
  rw [Real.sin_two_mul, Real.sin_sub, Real.cos_sub]

-- The separate calculation sums doubled angles over all sixteen centers. A
-- center's own term is zero, so this equals the sum over the other fifteen.
private theorem doubled_angle_form {ι : Type} (s : Finset ι) (angle : ι → ℝ) (θ : ℝ) :
    ∑ a ∈ s, Real.sin (2 * (angle a - θ)) =
      Real.cos (2 * θ) * ∑ a ∈ s, Real.sin (2 * angle a) -
        Real.sin (2 * θ) * ∑ a ∈ s, Real.cos (2 * angle a) := by
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [show 2 * (angle a - θ) = 2 * angle a - 2 * θ by ring, Real.sin_sub]
  ring

private theorem own_term (θ : ℝ) : Real.sin (2 * (θ - θ)) = 0 := by simp

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``background_balance, ``background_toward_position, ``background_moves_away,
      ``center_balance, ``held_center_pull, ``center_toward_position, ``centers_restore,
      ``population_pull, ``population_toward_position, ``common_rotation,
      ``pair_product_form, ``doubled_angle_form, ``own_term] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end SecondHarmonicPlacement
