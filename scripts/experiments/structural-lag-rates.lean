module

import PWFA.TorusOscillator
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# How the structural lag splits the pull into turning and restoring

[ADR-076a](../../docs/decisions/ADR-076a.md) recovers the structural lag π/2 − 0.1. The
[experiment](../../docs/experiments/one-run-recall-with-spatial-coupling.md) switches the
structural coupling on during retrieval at that lag and at zero lag, and records the review
findings WF-01 through WF-10. The [reading note](../../docs/research/spatial-memory-theory.md)
compares the design with a published spatial memory.

A site at phase `θ` whose neighbourhood average has phase `φ` is pulled in proportion to
`sin (φ − θ − α)`, where `α` is the structural lag. The first statement derives this from
the structural phase law in `PWFA/TorusOscillator.lean`.

These statements idealise every site as seeing the same neighbourhood phase. In the
simulated field the neighbourhood average of a bit includes the bit itself and its
shoulders, and its size differs from site to site. The statements give instantaneous rates
for one site. They say nothing about a trajectory, and nothing about recall.
-/

namespace StructuralLagRates
noncomputable section

open PWFA.TorusOscillator
open scoped ComplexConjugate

private def phase (a : ℝ) : ℂ := ⟨Real.cos a, Real.sin a⟩

/-- Pull on a site at phase `θ` from a neighbourhood average of phase `φ`, at lag `α`. -/
private def pull (α θ φ : ℝ) : ℝ := Real.sin (φ - θ - α)

-- The library's angular velocity for a neighbourhood mean of size `r` and phase `φ`
-- is the coupling strength times `r` times the pull. Intrinsic frequency is zero.
private theorem pull_from_structural_law (κ α r θ φ : ℝ) :
    angularVelocity ⟨0, κ, α⟩ (phase θ) ((r : ℂ) * phase φ) = κ * r * pull α θ φ := by
  simp [angularVelocity, pull, phase, Complex.mul_im, Complex.mul_re, Real.sin_sub, Real.cos_sub]
  ring

-- The pull has a restoring part, which vanishes when the site is in phase, and a
-- turning part, which is largest then. The lag sets the balance between them.
private theorem pull_split (α θ φ : ℝ) :
    pull α θ φ = Real.cos α * Real.sin (φ - θ) - Real.sin α * Real.cos (φ - θ) := by
  simp only [pull, Real.sin_sub]
  ring

-- A site in phase with its neighbourhood turns at `-sin α`.
private theorem in_phase_rate (α θ : ℝ) : pull α θ θ = -Real.sin α := by
  simp [pull]

-- A site a quarter turn ahead of its neighbourhood turns at `-cos α`.
private theorem quarter_ahead_rate (α φ : ℝ) : pull α (φ + Real.pi/2) φ = -Real.cos α := by
  unfold pull
  rw [show φ - (φ + Real.pi/2) - α = -(α + Real.pi/2) by ring, Real.sin_neg,
    Real.sin_add_pi_div_two]

-- A site a quarter turn behind its neighbourhood turns at `+cos α`.
private theorem quarter_behind_rate (α φ : ℝ) : pull α (φ - Real.pi/2) φ = Real.cos α := by
  unfold pull
  rw [show φ - (φ - Real.pi/2) - α = Real.pi/2 - α by ring, Real.sin_pi_div_two_sub]

-- No lag makes the three rates equal. Equal rates would need `cos α = 0` and
-- `sin α = 0` together. So the structural pull always moves a bit relative to
-- an in-phase site, or the two kinds of bit relative to each other.
private theorem no_lag_equalises (α θ φ : ℝ) :
    ¬ (pull α θ θ = pull α (φ + Real.pi/2) φ ∧
       pull α (φ + Real.pi/2) φ = pull α (φ - Real.pi/2) φ) := by
  rw [in_phase_rate, quarter_ahead_rate, quarter_behind_rate]
  rintro ⟨h₁, h₂⟩
  have hc : Real.cos α = 0 := by linarith
  have hs : Real.sin α = 0 := by linarith
  have h := Real.sin_sq_add_cos_sq α
  rw [hc, hs] at h
  norm_num at h

/-- The recovered structural lag of ADR-076a. -/
private def recoveredLag : ℝ := Real.pi/2 - 1/10

-- At the recovered lag an in-phase site turns at `-cos (1/10)`. The two kinds
-- of bit turn at `-sin (1/10)` and `+sin (1/10)`.
private theorem recovered_rates (θ φ : ℝ) :
    pull recoveredLag θ θ = -Real.cos (1/10) ∧
    pull recoveredLag (φ + Real.pi/2) φ = -Real.sin (1/10) ∧
    pull recoveredLag (φ - Real.pi/2) φ = Real.sin (1/10) := by
  rw [in_phase_rate, quarter_ahead_rate, quarter_behind_rate]
  simp [recoveredLag, Real.sin_pi_div_two_sub, Real.cos_pi_div_two_sub]

-- Explicit bounds on the two numbers. The restoring rate is positive and at
-- most 1/10. The turning rate is at least 199/200.
private theorem recovered_bounds :
    599/6000 ≤ Real.sin (1/10) ∧ Real.sin (1/10) ≤ 1/10 ∧
    199/200 ≤ Real.cos (1/10) ∧ Real.cos (1/10) ≤ 1 := by
  refine ⟨?_, Real.sin_le (by norm_num), ?_, Real.cos_le_one _⟩
  · have h := Real.sin_ge_sub_cube (x := 1/10) (by norm_num)
    norm_num at h ⊢
    linarith
  · have h := Real.one_sub_sq_div_two_le_cos (x := 1/10)
    norm_num at h ⊢
    linarith

-- Hence at the recovered lag the turning of an in-phase site is at least nine
-- times the restoring rate of either kind of bit, in size.
private theorem recovered_turning_dominates (θ φ : ℝ) :
    9 * |pull recoveredLag (φ + Real.pi/2) φ| ≤ |pull recoveredLag θ θ| ∧
    9 * |pull recoveredLag (φ - Real.pi/2) φ| ≤ |pull recoveredLag θ θ| := by
  obtain ⟨h₁, h₂, h₃⟩ := recovered_rates θ φ
  obtain ⟨hlow, hhigh, hcos, -⟩ := recovered_bounds
  have hs : 0 ≤ Real.sin (1/10) := by linarith
  have hc : 0 ≤ Real.cos (1/10) := by linarith
  rw [h₁, h₂, h₃, abs_neg, abs_neg, abs_of_nonneg hs, abs_of_nonneg hc]
  constructor <;> linarith

-- At zero lag an in-phase site does not turn. A site a quarter turn ahead
-- turns back at rate one and a site a quarter turn behind turns forward at rate one.
private theorem zero_lag_rates (θ φ : ℝ) :
    pull 0 θ θ = 0 ∧ pull 0 (φ + Real.pi/2) φ = -1 ∧ pull 0 (φ - Real.pi/2) φ = 1 := by
  rw [in_phase_rate, quarter_ahead_rate, quarter_behind_rate]
  simp

-- More generally, at zero lag a site displaced by `u` to either side is pulled
-- back toward the neighbourhood phase at the same rate `sin u`.
private theorem zero_lag_symmetric (φ u : ℝ) :
    pull 0 (φ + u) φ = -Real.sin u ∧ pull 0 (φ - u) φ = Real.sin u := by
  unfold pull
  constructor
  · rw [show φ - (φ + u) - 0 = -u by ring, Real.sin_neg]
  · rw [show φ - (φ - u) - 0 = u by ring]

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``pull_from_structural_law, ``pull_split, ``in_phase_rate,
      ``quarter_ahead_rate, ``quarter_behind_rate, ``no_lag_equalises, ``recovered_rates,
      ``recovered_bounds, ``recovered_turning_dominates, ``zero_lag_rates,
      ``zero_lag_symmetric] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end StructuralLagRates
