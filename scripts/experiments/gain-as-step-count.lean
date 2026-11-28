module

import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# A larger gain with a shorter step repeats the control steps

The [gain experiment](../../docs/experiments/one-run-recall-with-longer-effective-time.md)
raises the learned gain at retrieval and shortens the midpoint step in proportion. Its
review finding ET-02 asks for the statement checked here. With structural coupling off, the
angular velocity is the gain times a fixed function of the phases, as
[the single-bit check](bit-among-fixed-neighbours.lean) shows for the learned pull. An arm
at `c` times the gain and `1 / c` of the step then takes exactly the control's midpoint
steps. It reaches in time `T` the state the control reaches in time `c * T`. The statements
hold for any velocity function. They say nothing about what the trajectory does.
-/

namespace GainAsStepCount
noncomputable section

/-- One explicit midpoint step of size `h` for the angular velocity `g * F`. -/
private def midpointStep {ι : Type} (F : (ι → ℝ) → ι → ℝ) (g h : ℝ) (a : ι → ℝ) : ι → ℝ :=
  fun i => a i + h * (g * F (fun j => a j + h / 2 * (g * F a j)) i)

-- ET-02. Multiplying the gain by `c` and dividing the step by `c` leaves the
-- midpoint step unchanged, both at the half step and at the full step.
private theorem scaled_gain_same_step {ι : Type} (F : (ι → ℝ) → ι → ℝ) (g h c : ℝ)
    (hc : c ≠ 0) : midpointStep F (c * g) (h / c) = midpointStep F g h := by
  funext a i
  have half : (fun j => a j + h / c / 2 * (c * g * F a j)) =
      fun j => a j + h / 2 * (g * F a j) := by
    funext j
    field_simp
  simp only [midpointStep, half]
  generalize F (fun j => a j + h / 2 * (g * F a j)) i = v
  field_simp

-- Any number of steps therefore lands on the same state in both settings.
private theorem scaled_gain_same_states {ι : Type} (F : (ι → ℝ) → ι → ℝ) (g h c : ℝ)
    (hc : c ≠ 0) (n : ℕ) (a : ι → ℝ) :
    (midpointStep F (c * g) (h / c))^[n] a = (midpointStep F g h)^[n] a := by
  rw [scaled_gain_same_step F g h c hc]

-- The same `n` steps cover `c` times as much time at the control step `h` as
-- at the shortened step `h / c`. Gain is a clock.
private theorem control_time_of_scaled_run (h c : ℝ) (hc : c ≠ 0) (n : ℕ) :
    (n : ℝ) * h = c * ((n : ℝ) * (h / c)) := by
  field_simp

-- The experiment's arms. The control has gain 1/4 and 20 steps per time unit.
-- An arm at gain `g` uses the ratio `c = 4 g` and `20 c` steps per time unit,
-- so its readout at time 40 is the control state at time `160 g`.
private theorem arm_readout_times :
    ([1, 2, 4, 8, 16] : List ℚ).map (fun g => 4 * g * 40) = [160, 320, 640, 1280, 2560] ∧
    ([1, 2, 4, 8, 16] : List ℚ).map (fun g => 4 * g * 20) = [80, 160, 320, 640, 1280] ∧
    ([1, 2, 4, 8, 16] : List ℚ).map (fun g => g / (4 * g * 20)) =
      [1/4 / 20, 1/4 / 20, 1/4 / 20, 1/4 / 20, 1/4 / 20] := by
  norm_num

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``scaled_gain_same_step, ``scaled_gain_same_states,
      ``control_time_of_scaled_run, ``arm_readout_times] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end GainAsStepCount
