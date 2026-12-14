module

import Mathlib.Analysis.Complex.Basic
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# What does a coupling shared across positions hold?

A kernel is a coupling whose link between two sites depends only on their displacement.
The [layout statements](layout-and-translation.lean) show that a kernel treats every
translate of a field alike. This file adds two finite statements about what a kernel can
store. The first says what a kernel learned from one showing of a field is worth: it is
the dense pair memory of that field shown at every position. The second is a limit: no
kernel holds a one-site mark in both of its states unless it links no two distinct sites.
The [research note](../../docs/research/what-a-shared-kernel-holds.md) scopes both and
reports the counts on the 16×8 grid, which come from a
[separate executable](shared-kernel-grid.lean). Neither statement follows a trajectory or
measures recall.
-/

namespace SharedKernelMemory

variable {G : Type} [Fintype G] [AddCommGroup G]

/-- Rate of turning at site `i` under a kernel. The link from `i` to `j` is `k (j - i)`.
A complex link carries a strength and a lag. -/
private noncomputable def kernelRate (k z : G → ℂ) (i : G) : ℝ :=
  ((starRingEnd ℂ) (z i) * ∑ j, k (j - i) * z j).im

/-- Rate of turning at site `i` under a dense memory with one link for every pair. -/
private noncomputable def denseRate (m : G → G → ℂ) (z : G → ℂ) (i : G) : ℝ :=
  ((starRingEnd ℂ) (z i) * ∑ j, m i j * z j).im

/-- The dense pair memory of a family of fields when each is shown at every position. -/
private noncomputable def shownEverywhere {ι : Type} [Fintype ι] (ξ : ι → G → ℂ) (i j : G) : ℂ :=
  ∑ μ, ∑ s, ξ μ (i + s) * (starRingEnd ℂ) (ξ μ (j + s))

/-- The kernel that pools the pair products of each field by displacement. It needs each
field once, at one position. -/
private noncomputable def pooledKernel {ι : Type} [Fintype ι] (ξ : ι → G → ℂ) (d : G) : ℂ :=
  ∑ μ, ∑ t, ξ μ t * (starRingEnd ℂ) (ξ μ (t + d))

-- The dense memory of fields shown at every position has one value for each
-- displacement, and that value is the pooled kernel.
private theorem shownEverywhere_eq_pooledKernel {ι : Type} [Fintype ι] (ξ : ι → G → ℂ)
    (i j : G) : shownEverywhere ξ i j = pooledKernel ξ (j - i) := by
  unfold shownEverywhere pooledKernel
  refine Finset.sum_congr rfl fun μ _ => ?_
  rw [← Equiv.sum_comp (Equiv.addLeft i)
    (fun t => ξ μ t * (starRingEnd ℂ) (ξ μ (t + (j - i))))]
  refine Finset.sum_congr rfl fun s _ => ?_
  simp only [Equiv.coe_addLeft]
  rw [show i + s + (j - i) = j + s by abel]

-- So the two move every field in the same way. Sharing a coupling across positions
-- is worth exactly as much as showing a dense memory every translate of each field.
private theorem pooled_kernel_moves_fields_as_dense_memory_shown_everywhere {ι : Type}
    [Fintype ι] (ξ : ι → G → ℂ) (z : G → ℂ) (i : G) :
    denseRate (shownEverywhere ξ) z i = kernelRate (pooledKernel ξ) z i := by
  unfold denseRate kernelRate
  simp only [shownEverywhere_eq_pooledKernel]

variable [DecidableEq G]

-- A kernel that links each site only to itself turns every field of unit size at
-- one common rate. This is the only kind of kernel the limit below leaves.
private theorem self_link_turns_unit_fields_rigidly (c : ℂ) (z : G → ℂ)
    (unit : ∀ i, (starRingEnd ℂ) (z i) * z i = 1) (i : G) :
    kernelRate (fun d => if d = 0 then c else 0) z i = c.im := by
  unfold kernelRate
  have own : ∀ j ∈ Finset.univ,
      (if j - i = 0 then c else 0) * z j = if j = i then c * z j else 0 := by
    intro j _
    by_cases h : j = i
    · simp [h]
    · simp [h, sub_eq_zero]
  rw [Finset.sum_congr rfl own, Finset.sum_ite_eq' Finset.univ i]
  simp only [Finset.mem_univ, ↓reduceIte]
  rw [show (starRingEnd ℂ) (z i) * (c * z i) = c * ((starRingEnd ℂ) (z i) * z i) by ring,
    unit i, mul_one]

/-- A uniform field with one site a quarter turn away, to the side given by `σ`. -/
private noncomputable def mark (σ : ℝ) : G → ℂ :=
  fun j => if j = 0 then (σ : ℂ) * Complex.I else 1

-- The coupling felt at site `i` in a marked field: the sum of all links, and a
-- correction from the one link that reaches the mark.
private theorem coupling_at_mark (k : G → ℂ) (σ : ℝ) (i : G) :
    ∑ j, k (j - i) * mark σ j = (∑ d, k d) + k (-i) * ((σ : ℂ) * Complex.I - 1) := by
  have split : ∀ j ∈ Finset.univ, k (j - i) * mark σ j =
      k (j - i) + (if j = 0 then k (-i) * ((σ : ℂ) * Complex.I - 1) else 0) := by
    intro j _
    unfold mark
    by_cases h : j = 0
    · subst h
      simp only [↓reduceIte, zero_sub]
      ring
    · simp [h]
  have reindex : ∑ j, k (j - i) = ∑ d, k d := by
    rw [← Equiv.sum_comp (Equiv.subRight i) k]
    simp only [Equiv.subRight_apply]
  rw [Finset.sum_congr rfl split, Finset.sum_add_distrib, Finset.sum_ite_eq' Finset.univ 0,
    reindex]
  simp only [Finset.mem_univ, ↓reduceIte]

private theorem rate_beside_mark (k : G → ℂ) (σ : ℝ) {i : G} (h : i ≠ 0) :
    kernelRate k (mark σ) i = (∑ d, k d).im + σ * (k (-i)).re - (k (-i)).im := by
  unfold kernelRate
  rw [coupling_at_mark]
  simp [mark, h, Complex.add_im, Complex.mul_im]
  ring

private theorem rate_at_mark (k : G → ℂ) (σ : ℝ) :
    kernelRate k (mark σ) 0 =
      -σ * (∑ d, k d).re + σ * σ * (k 0).im + σ * (k 0).re := by
  unfold kernelRate
  rw [coupling_at_mark]
  simp [mark, Complex.add_im, Complex.mul_im, Complex.mul_re, Complex.add_re]
  ring

-- A sum whose terms agree away from the origin.
private theorem sum_constant_off_origin (f : G → ℝ) (c : ℝ) (h : ∀ d, d ≠ 0 → f d = c) :
    ∑ d, f d = (Fintype.card G : ℝ) * c + (f 0 - c) := by
  have each : ∀ d ∈ Finset.univ, f d = c + (if d = 0 then f 0 - c else 0) := by
    intro d _
    by_cases hd : d = 0
    · subst hd
      simp
    · simp [hd, h d hd]
  rw [Finset.sum_congr rfl each, Finset.sum_add_distrib, Finset.sum_const, Finset.card_univ,
    Finset.sum_ite_eq' Finset.univ 0, nsmul_eq_mul]
  simp only [Finset.mem_univ, ↓reduceIte]

-- The limit. Suppose a kernel turns the marked field rigidly, every site at one
-- common rate, for a mark to either side. On more than two sites the kernel then
-- links no two distinct sites. The two common rates may differ and are not assumed
-- to be zero, so the statement covers kernels with a lag.
private theorem one_site_mark_held_only_without_coupling (k : G → ℂ) (up down : ℝ)
    (large : 2 < Fintype.card G)
    (heldUp : ∀ i, kernelRate k (mark 1) i = up)
    (heldDown : ∀ i, kernelRate k (mark (-1)) i = down) :
    ∀ d, d ≠ 0 → k d = 0 := by
  have off : ∀ d : G, d ≠ 0 →
      (k d).re = (up - down) / 2 ∧ (k d).im = (∑ e, k e).im - (up + down) / 2 := by
    intro d hd
    have hi : -d ≠ 0 := neg_ne_zero.mpr hd
    have h1 := heldUp (-d)
    have h2 := heldDown (-d)
    rw [rate_beside_mark k 1 hi, neg_neg] at h1
    rw [rate_beside_mark k (-1) hi, neg_neg] at h2
    constructor <;> linarith
  have at1 := heldUp 0
  have at2 := heldDown 0
  rw [rate_at_mark] at at1 at2
  have hre : (∑ e, k e).re =
      (Fintype.card G : ℝ) * ((up - down) / 2) + ((k 0).re - (up - down) / 2) := by
    rw [Complex.re_sum]
    exact sum_constant_off_origin (fun d => (k d).re) _ fun d hd => (off d hd).1
  have him : (∑ e, k e).im = (Fintype.card G : ℝ) * ((∑ e, k e).im - (up + down) / 2) +
      ((k 0).im - ((∑ e, k e).im - (up + down) / 2)) := by
    conv_lhs => rw [Complex.im_sum]
    exact sum_constant_off_origin (fun d => (k d).im) _ fun d hd => (off d hd).2
  have sites : (2 : ℝ) < (Fintype.card G : ℝ) := by exact_mod_cast large
  have real : (up - down) / 2 = 0 := by
    have product : (Fintype.card G : ℝ) * ((up - down) / 2) = 0 := by linarith
    rcases mul_eq_zero.mp product with h | h
    · linarith
    · exact h
  have imaginary : (∑ e, k e).im - (up + down) / 2 = 0 := by
    have product :
        ((Fintype.card G : ℝ) - 2) * ((∑ e, k e).im - (up + down) / 2) = 0 := by linarith
    rcases mul_eq_zero.mp product with h | h
    · linarith
    · exact h
  intro d hd
  obtain ⟨h1, h2⟩ := off d hd
  exact Complex.ext (by rw [h1, real]; rfl) (by rw [h2, imaginary]; rfl)

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``shownEverywhere_eq_pooledKernel,
      ``pooled_kernel_moves_fields_as_dense_memory_shown_everywhere,
      ``self_link_turns_unit_fields_rigidly, ``coupling_at_mark, ``rate_beside_mark,
      ``rate_at_mark, ``sum_constant_off_origin,
      ``one_site_mark_held_only_without_coupling] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end SharedKernelMemory
