module

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Basic.Complex.Basic
import Mathlib.LinearAlgebra.Matrix.DotProduct
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring
meta import Lean.Elab.BuiltinCommand
meta import Lean.Util.CollectAxioms

/-!
# A memory that returns every stored field exactly

The [decorrelating-memory experiment](../../docs/experiments/one-run-recall-with-a-decorrelating-memory.md)
replaces the held pair memory by a projection onto the span of the stored patterns and
leaves retrieval as it is. Its frozen protocol lists the statements checked here, and its
review findings DM-01, DM-02, DM-04 and DM-05 call for them. A stored field has a cosine
part `a` and a sine part `b`. [ADR-128](../../docs/decisions/ADR-128.md) and
[ADR-129](../../docs/decisions/ADR-129.md) make the learned turning rate of a site the
imaginary part of its conjugate phase times the memory applied to all phases. The
statements are identities about real matrices. They follow no trajectory, and they say
nothing about what a corrupted cue does.
-/

namespace DecorrelatingMemory
noncomputable section
open Matrix

/-- The learned turning rate at site `i`, before the gain and the cell area, for the field
with cosine part `a` and sine part `b`. -/
private def turning {n : Type} [Fintype n] (M : Matrix n n ℝ) (a b : n → ℝ) (i : n) : ℝ :=
  a i * (M *ᵥ b) i - b i * (M *ᵥ a) i

-- The real form above is the imaginary part that ADR-128 and ADR-129 describe.
private theorem turning_eq_im {n : Type} [Fintype n] (M : Matrix n n ℝ) (a b : n → ℝ) (i : n) :
    turning M a b i = ((starRingEnd ℂ) (a i + b i * Complex.I) *
      ∑ j, (M i j : ℂ) * (a j + b j * Complex.I)).im := by
  have field : ∑ j, (M i j : ℂ) * (a j + b j * Complex.I) =
      ((M *ᵥ a) i : ℝ) + ((M *ᵥ b) i : ℝ) * Complex.I := by
    simp [mulVec, dotProduct, mul_add, Finset.sum_add_distrib, Finset.sum_mul, mul_assoc]
  rw [field]
  simp [turning]
  ring

-- DM-01. A memory that returns the cosine part with factor `la` and the sine part with
-- factor `lb` turns site `i` at `(lb - la) * a i * b i`. With unequal factors every site
-- where both parts are present is turned. On the grid those are the shoulders.
private theorem turning_of_two_factors {n : Type} [Fintype n] (M : Matrix n n ℝ)
    (a b : n → ℝ) (la lb : ℝ) (ha : M *ᵥ a = la • a) (hb : M *ᵥ b = lb • b) (i : n) :
    turning M a b i = (lb - la) * (a i * b i) := by
  simp only [turning, ha, hb, Pi.smul_apply, smul_eq_mul]
  ring

-- With one factor for both parts the stored field is at rest at every site.
private theorem returned_field_rests {n : Type} [Fintype n] (M : Matrix n n ℝ)
    (a b : n → ℝ) (lam : ℝ) (ha : M *ᵥ a = lam • a) (hb : M *ᵥ b = lam • b) (i : n) :
    turning M a b i = 0 := by
  rw [turning_of_two_factors M a b lam lam ha hb]
  ring

-- DM-04. A real memory that returns a field returns its mirror image with the same
-- factor, so the mirror image is at rest as well.
private theorem mirror_image_returned {n : Type} [Fintype n] (M : Matrix n n ℝ)
    (b : n → ℝ) (lam : ℝ) (hb : M *ᵥ b = lam • b) : M *ᵥ (-b) = lam • (-b) := by
  rw [mulVec_neg, hb, smul_neg]

private theorem mirror_image_rests {n : Type} [Fintype n] (M : Matrix n n ℝ)
    (a b : n → ℝ) (lam : ℝ) (ha : M *ᵥ a = lam • a) (hb : M *ᵥ b = lam • b) (i : n) :
    turning M a (-b) i = 0 :=
  returned_field_rests M a (-b) lam ha (mirror_image_returned M b lam hb) i

/-- The closed form: the projection onto the span of the columns of `V`. -/
private def projection {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) : Matrix n n ℝ :=
  V * (Vᵀ * V)⁻¹ * Vᵀ

-- With independent patterns the closed form returns every pattern.
private theorem projection_returns {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) : projection V * V = V := by
  rw [projection, Matrix.mul_assoc, Matrix.mul_assoc, nonsing_inv_mul _ h, Matrix.mul_one]

private theorem projection_symmetric {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) : (projection V)ᵀ = projection V := by
  simp only [projection, transpose_mul, transpose_transpose, transpose_nonsing_inv,
    Matrix.mul_assoc]

private theorem projection_idempotent {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) :
    projection V * projection V = projection V := by
  have back : projection V * projection V = projection V * V * ((Vᵀ * V)⁻¹ * Vᵀ) := by
    simp only [projection, Matrix.mul_assoc]
  rw [back, projection_returns V h]
  simp only [projection, Matrix.mul_assoc]

-- DM-02. The trace of the closed form is the number of independent patterns.
private theorem projection_trace {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) :
    (projection V).trace = Fintype.card r := by
  rw [projection, Matrix.mul_assoc, trace_mul_comm, Matrix.mul_assoc, nonsing_inv_mul _ h,
    trace_one]

-- Multiplied by `t / r` it has trace `t`. This is how the strength is matched.
private theorem matched_trace {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) (t : ℝ)
    (hr : (Fintype.card r : ℝ) ≠ 0) : ((t / Fintype.card r) • projection V).trace = t := by
  rw [trace_smul, projection_trace V h, smul_eq_mul]
  field_simp

/-- DM-05. One sequential step: add the part of `v` that the memory does not yet return,
as an outer product with itself divided by its squared length. -/
private def learn {n : Type} [Fintype n] (P : Matrix n n ℝ) (v : n → ℝ) : Matrix n n ℝ :=
  if (v - P *ᵥ v) ⬝ᵥ (v - P *ᵥ v) = 0 then P
  else P + ((v - P *ᵥ v) ⬝ᵥ (v - P *ᵥ v))⁻¹ • vecMulVec (v - P *ᵥ v) (v - P *ᵥ v)

-- A step on a pattern that is already returned changes nothing.
private theorem learn_of_returned {n : Type} [Fintype n] (P : Matrix n n ℝ) (v : n → ℝ)
    (h : P *ᵥ v = v) : learn P v = P := by
  simp [learn, h]

-- DM-04. Nor does a step on the mirror image of such a pattern.
private theorem learn_of_mirror_image {n : Type} [Fintype n] (P : Matrix n n ℝ) (v : n → ℝ)
    (h : P *ᵥ v = v) : learn P (-v) = P := by
  apply learn_of_returned
  rw [mulVec_neg, h]

/-- What one step from the memory `P` on the pattern `v` must deliver. -/
private structure Step {n : Type} [Fintype n] (r : Type) [Fintype r] (P : Matrix n n ℝ)
    (v : n → ℝ) (Q : Matrix n n ℝ) : Prop where
  symmetric : Qᵀ = Q
  idempotent : Q * Q = Q
  returns : Q *ᵥ v = v
  keeps : ∀ u, P *ᵥ u = u → Q *ᵥ u = u
  within : ∀ (V : Matrix n r ℝ) (X : Matrix r n ℝ) (w : r → ℝ), P = V * X → v = V *ᵥ w →
    ∃ Y : Matrix r n ℝ, Q = V * Y

-- From a symmetric memory that is its own square, one step gives such a memory again. It
-- returns the new pattern, keeps every pattern already returned, and stays inside the span
-- of the patterns `V` if the old memory did and the new pattern is one of them.
private theorem learn_step {n : Type} [Fintype n] (r : Type) [Fintype r] (P : Matrix n n ℝ)
    (v : n → ℝ) (hs : Pᵀ = P) (hi : P * P = P) : Step r P v (learn P v) := by
  set e := v - P *ᵥ v with he
  have hPe : P *ᵥ e = 0 := by
    rw [he, mulVec_sub, mulVec_mulVec, hi, sub_self]
  have heP : e ᵥ* P = 0 := by
    rw [← mulVec_transpose, hs, hPe]
  by_cases hz : e ⬝ᵥ e = 0
  · have hv : P *ᵥ v = v := (sub_eq_zero.mp (he ▸ dotProduct_self_eq_zero.mp hz)).symm
    rw [learn_of_returned P v hv]
    exact ⟨hs, hi, hv, fun u hu => hu, fun V X w hP _ => ⟨X, hP⟩⟩
  · have hl : learn P v = P + (e ⬝ᵥ e)⁻¹ • vecMulVec e e := by
      simp only [learn, ← he, hz, ↓reduceIte]
    rw [hl]
    have hev : e ⬝ᵥ v = e ⬝ᵥ e := by
      have split : v = e + P *ᵥ v := by rw [he]; abel
      conv_lhs => rw [split]
      rw [dotProduct_add, dotProduct_mulVec, heP, zero_dotProduct, add_zero]
    refine ⟨?_, ?_, ?_, ?_, ?_⟩
    · rw [transpose_add, transpose_smul, transpose_vecMulVec, hs]
    · rw [Matrix.add_mul, Matrix.mul_add, Matrix.mul_add, hi, Matrix.mul_smul, Matrix.smul_mul,
        Matrix.smul_mul, Matrix.mul_smul, mul_vecMulVec, vecMulVec_mul, vecMulVec_mul_vecMulVec,
        hPe, heP]
      ext i j
      simp only [Matrix.add_apply, Matrix.smul_apply, vecMulVec_apply, Pi.zero_apply,
        Pi.smul_apply, smul_eq_mul]
      field_simp
      ring
    · rw [add_mulVec, smul_mulVec, vecMulVec_mulVec, hev]
      ext i
      have hei : e i = v i - (P *ᵥ v) i := by rw [he]; rfl
      simp only [Pi.add_apply, Pi.smul_apply, MulOpposite.smul_eq_mul_unop, MulOpposite.unop_op,
        smul_eq_mul]
      rw [mul_comm (e i), ← mul_assoc, inv_mul_cancel₀ hz, one_mul, hei]
      ring
    · intro u hu
      have heu : e ⬝ᵥ u = 0 := by
        rw [← hu, dotProduct_mulVec, heP, zero_dotProduct]
      rw [add_mulVec, smul_mulVec, vecMulVec_mulVec, heu, hu]
      simp
    · intro V X w hP hv
      refine ⟨X + (e ⬝ᵥ e)⁻¹ • vecMulVec (w - X *ᵥ v) e, ?_⟩
      have hey : e = V *ᵥ (w - X *ᵥ v) := by
        rw [he, mulVec_sub, mulVec_mulVec, ← hP, ← hv]
      rw [Matrix.mul_add, Matrix.mul_smul, mul_vecMulVec, ← hey, ← hP]

-- A symmetric memory that returns every pattern and stays inside their span is the
-- closed form. No other memory has these three properties.
private theorem projection_unique {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) (P : Matrix n n ℝ) (hs : Pᵀ = P)
    (hr : P * V = V) (X : Matrix r n ℝ) (hX : P = V * X) : P = projection V := by
  have hXt : Xᵀ = V * (Vᵀ * V)⁻¹ := by
    have h1 : Xᵀ * (Vᵀ * V) = V := by
      rw [← Matrix.mul_assoc, ← transpose_mul, ← hX, hs, hr]
    calc Xᵀ = Xᵀ * ((Vᵀ * V) * (Vᵀ * V)⁻¹) := by rw [mul_nonsing_inv _ h, Matrix.mul_one]
      _ = V * (Vᵀ * V)⁻¹ := by rw [← Matrix.mul_assoc, h1]
  calc P = Pᵀ := hs.symm
    _ = Xᵀ * Vᵀ := by rw [hX, transpose_mul]
    _ = projection V := by rw [hXt, projection]

/-- Learn the listed patterns one at a time, starting from the empty memory. -/
private def sequential {n r : Type} [Fintype n] (V : Matrix n r ℝ) (order : List r) :
    Matrix n n ℝ :=
  order.foldl (fun P k => learn P (V.col k)) 0

private theorem sequential_invariant {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (order : List r) :
    (sequential V order)ᵀ = sequential V order ∧
    sequential V order * sequential V order = sequential V order ∧
    (∃ X : Matrix r n ℝ, sequential V order = V * X) ∧
    ∀ k ∈ order, sequential V order *ᵥ V.col k = V.col k := by
  induction order using List.reverseRecOn with
  | nil => exact ⟨by simp [sequential], by simp [sequential], ⟨0, by simp [sequential]⟩, by simp⟩
  | append_singleton l k ih =>
    obtain ⟨hs, hi, ⟨X, hX⟩, hk⟩ := ih
    have unfold : sequential V (l ++ [k]) = learn (sequential V l) (V.col k) := by
      simp [sequential]
    rw [unfold]
    have step := learn_step r (sequential V l) (V.col k) hs hi
    refine ⟨step.symmetric, step.idempotent,
      step.within V X (Pi.single k 1) hX (mulVec_single_one V k).symm, ?_⟩
    intro j hj
    rcases List.mem_append.mp hj with hj | hj
    · exact step.keeps _ (hk j hj)
    · rw [List.mem_singleton.mp hj]
      exact step.returns

-- DM-05. The sequential steps over any list that names every pattern at least once end at
-- the closed form. The order of the list and any repeats in it do not matter.
private theorem sequential_eq_projection {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) (order : List r) (all : ∀ k, k ∈ order) :
    sequential V order = projection V := by
  obtain ⟨hs, _, ⟨X, hX⟩, hk⟩ := sequential_invariant V order
  refine projection_unique V h _ hs ?_ X hX
  ext i k
  have returned := congrFun (hk k (all k)) i
  simpa [mulVec, dotProduct, mul_apply, col_apply] using returned

private theorem sequential_order_free {n r : Type} [Fintype n] [Fintype r] [DecidableEq r]
    (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) (first second : List r)
    (all₁ : ∀ k, k ∈ first) (all₂ : ∀ k, k ∈ second) :
    sequential V first = sequential V second := by
  rw [sequential_eq_projection V h first all₁, sequential_eq_projection V h second all₂]

-- The present pair value of two sites is the weighted sum over the stored words of the
-- products of their cosine parts and of their sine parts.
private theorem present_pair {n r : Type} [Fintype r] (p : r → ℝ) (θ : r → n → ℝ) (i j : n) :
    ∑ w, p w * Real.cos (θ w i - θ w j) =
      ∑ w, p w * (Real.cos (θ w i) * Real.cos (θ w j) + Real.sin (θ w i) * Real.sin (θ w j)) := by
  simp only [Real.cos_sub]

/-- The present memory as a weighted sum of outer products of cosine and sine fields. -/
private def present {n r : Type} [Fintype r] (p : r → ℝ) (θ : r → n → ℝ) : Matrix n n ℝ :=
  ∑ w, p w • (vecMulVec (fun i => Real.cos (θ w i)) (fun i => Real.cos (θ w i)) +
    vecMulVec (fun i => Real.sin (θ w i)) (fun i => Real.sin (θ w i)))

private theorem present_apply {n r : Type} [Fintype r] (p : r → ℝ) (θ : r → n → ℝ) (i j : n) :
    present p θ i j = ∑ w, p w * Real.cos (θ w i - θ w j) := by
  rw [present_pair]
  simp [present, Matrix.sum_apply, vecMulVec_apply, mul_add]

-- DM-02. With weights that sum to one the present memory has trace equal to the number of
-- sites, because every diagonal entry is one.
private theorem present_trace {n r : Type} [Fintype n] [Fintype r] (p : r → ℝ)
    (θ : r → n → ℝ) (hp : ∑ w, p w = 1) : (present p θ).trace = Fintype.card n := by
  simp only [trace, diag_apply, present_apply, sub_self, Real.cos_zero, mul_one, hp,
    Finset.sum_const, Finset.card_univ, nsmul_eq_mul]

-- The projection multiplied by the number of sites over its rank has the trace of the
-- present memory. This is the match used for the whole-field memory.
private theorem matched_to_present {n r k : Type} [Fintype n] [Fintype r] [DecidableEq r]
    [Fintype k] (V : Matrix n r ℝ) (h : IsUnit (Vᵀ * V).det) (hr : (Fintype.card r : ℝ) ≠ 0)
    (p : k → ℝ) (θ : k → n → ℝ) (hp : ∑ w, p w = 1) :
    (((Fintype.card n : ℝ) / Fintype.card r) • projection V).trace = (present p θ).trace := by
  rw [present_trace p θ hp]
  exact matched_trace V h _ hr

run_cmd do
  let allowed := #[`propext, `Classical.choice, `Quot.sound]
  for name in #[``turning_eq_im, ``turning_of_two_factors, ``returned_field_rests,
      ``mirror_image_returned, ``mirror_image_rests, ``projection_returns,
      ``projection_symmetric, ``projection_idempotent, ``projection_trace, ``matched_trace,
      ``learn_of_returned, ``learn_of_mirror_image, ``learn_step, ``projection_unique,
      ``sequential_invariant, ``sequential_eq_projection, ``sequential_order_free,
      ``present_pair, ``present_apply, ``present_trace, ``matched_to_present] do
    let deps ← Lean.collectAxioms name
    unless deps.all (fun dep => allowed.contains dep) do
      throwError "{name} has unexpected dependencies: {deps}"

end
end DecorrelatingMemory
