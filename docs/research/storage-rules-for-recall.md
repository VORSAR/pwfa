# Is the limit in how the words are stored?

On 2026-11-29 the owner asked for a new way to solve the recall problem. Three of four parallel branches had reported by then. Each one recovered the complementary pair and failed on the other two words, whatever it did during retrieval. This note tests one explanation in Lean: the limit lies in the rule that stores the words, and a different rule removes it. [Parallel branches](../experiments/parallel-one-run-branches.md) · [Earlier references](learned-retrieval-at-time-zero.md#static-references-on-the-two-development-libraries)

## What the present rule cannot do

The present memory stores, for every two bit positions, how often they agree across the four words. A word and its mirror image give the same agreements, so the complementary pair counts twice. On the original and third libraries one stored word is then not a resting state of that memory at all: presented clean, it is changed. No retrieval method that follows this memory can recover it. The classical Hopfield network on the same memory shows the same per-word pattern as every branch.

## Static rates under different storage rules

The executable enumerates all 43,680 corruptions with two flips and two omissions per library, with exact integer arithmetic. Every row except the first uses the same retrieval: asynchronous sign updates until nothing changes. Only the stored memory differs.

| Memory | Original | Second | Third | Holds all four clean words |
|---|---:|---:|---:|---|
| Nearest stored word, for reference | 96.06% | 99.18% | 97.94% | yes |
| Pair memory, present rule | 62.05% | 76.54% | 63.07% | no on two libraries |
| Pair memory, decorrelating rule | 90.06% | 94.86% | 92.94% | yes |
| Pair memory, error-driven rule, margin 8 | 82.15% | 90.59% | 88.34% | yes |
| Pair memory, error-driven rule, margin 1 | 80.73% | 79.96% | 73.84% | yes |
| Pattern memory, power 2 | 89.01% | 97.26% | 94.63% | yes |
| Pattern memory, power 3 | 91.75% | 97.38% | 95.41% | yes |
| Pattern memory, power 5 | 92.48% | 97.38% | 95.64% | yes |

Under the present rule the per-word rates on the original library are 100%, 100%, 48% and 0%. Under the decorrelating rule they are 89%, 89%, 97% and 86%. On the 16 scheduled cues of each library the present rule recovers 9, 12 and 10 words, the decorrelating rule 14, 12 and 15, and the pattern memory at power 3 recovers 15, 14 and 14. [Lean executable](../../scripts/experiments/memory-rule-reference.lean)

**The rules.**

- **Decorrelating rule.** Keep a memory between pairs of positions, but remove what the stored words share, so that each stored word is returned exactly. Mathematically it is the projection onto the span of the stored patterns.
- **Error-driven rule.** Go through the words in order and strengthen a position's links only while the memory so far does not yet hold that position firmly. The margin says how firmly.
- **Pattern memory.** Keep each stored word as its own pattern. During recall each pattern measures how well it matches the cue, and a better match gains say faster than in proportion. Power one is exactly the present pair memory.

## What the literature says about these rules

- **Decorrelating storage.** Kanter and Sompolinsky study a network that recalls without errors any set of linearly independent patterns. Its energy is the squared distance to the span of the patterns, and learning it requires non-local updates. [Kanter & Sompolinsky (1987)](https://doi.org/10.1103/PhysRevA.35.380)
- **Reaching it by local steps.** Diederich and Opper give two local, iterative storage rules that embed correlated patterns without errors and prove convergence. A 2026 preprint extends their result to complex-valued patterns in oscillator networks and reports better results than Hebbian learning. [Diederich & Opper (1987)](https://doi.org/10.1103/PhysRevLett.58.949) · [Sbravati & Todri-Sanial (2026)](https://arxiv.org/abs/2608.30800)
- **Pattern memory.** Krotov and Hopfield describe a dense associative memory that stores more patterns than it has neurons. Nägerl and Berloff propose phase oscillators with an added four-body interaction as such a memory, and state that their fitted exponents are not capacity laws. [Krotov & Hopfield (2016)](https://arxiv.org/abs/1606.01164) · [Nägerl & Berloff (2025)](https://arxiv.org/abs/2507.21984)

Only abstracts and bibliographic records were checked for these five sources. [Evidence register](evidence-register.md)

## How each rule would enter PWFA

**Decorrelating or error-driven storage** keeps the learned memory a matrix between sites. Retrieval, the simulator and the comparator keep their form, and only training changes. The error-driven form trains each word with the memory so far switched on. Training order then matters, which the recovered design expects: it keeps a reverse-order ablation, and under the present equal-weight mean the order provably cannot matter. [Sequential training](../decisions/ADR-096.md) · [Equal weights](../decisions/ADR-124.md)

**Pattern memory** changes what is stored. By a short calculation that is not yet in Lean, the present learned field is already a sum over stored words, each weighted by its overlap with the current field, together with its mirror image. The pattern memory keeps that sum and makes the weight grow faster than the overlap. The 80 background sites are common to every word, so the overlap would have to be taken where the words differ. That choice is open. This option also changes the stored summary that the comparator decision assumes. [Learned field](../decisions/ADR-128.md) · [Comparator](../decisions/ADR-133.md)

## Limits

- These are static calculations on sixteen symbols. They show what a memory allows. They do not show that the oscillator reaches it in one run.
- The third library was frozen as an unseen confirmation set for the four branches. It has now been used here to compare storage rules, so a later experiment needs a new unseen library.
- With a better pair memory the classical comparator improves as well. Nearest-word lookup still leaves at most 3.94, 0.82 and 2.06 points on these libraries, so the five-point criterion cannot be met against either reference under this corruption rule. That is a question about the benchmark and is left for a separate decision. [Mission criterion](../decisions/ADR-100.md)
- The error-driven rule depends on its margin and on word order. Two margins are shown and neither was tuned.

## Bounded internal review

On 2026-11-29, against `f2f5eaa`, the assistant, acting as internal reviewer, reviewed the executable as an experimental slice. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. A first version of the calculation was run outside the repository the same day to see whether the question was worth asking. The Lean executable was then written and reproduces its figures exactly. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **ST-01, one thing varied.** Use the same retrieval for every memory row, so that a difference between rows belongs to the stored memory. Keep the nearest-word row and the present-rule row equal to the earlier executable's figures.
- **ST-02, exact arithmetic.** The decorrelating rule needs a matrix inverse. Scale it by the determinant of the overlap matrix and work in integers. Check that the scaled matrix returns every stored pattern multiplied by that determinant, and treat a word and its mirror image as one pattern.
- **ST-03, clean words.** A rate over corrupted cues can hide a stored word that is never recovered. Report for every row whether all four clean words are held, and report per-word counts.
- **ST-04, scope and selection.** Label every figure as a static reference. Say that the third library has now been looked at, that two margins and three powers were chosen without tuning, and that the comparator is affected.

**Post-implementation check.** The executable compiles with warnings treated as errors and its controls pass. Its nearest-word and present-rule rows equal the earlier executable on all three libraries. Its other rows equal the first calculation made outside the repository.

## Reproduce

```sh
reference=scripts/experiments/memory-rule-reference.lean
lean --run "$reference" --check
for lib in docs/experiments/first-recall docs/experiments/queried-bit-recall/replication docs/experiments/third-library; do
  lean --run "$reference" --enumerate "$lib/words.txt"
  lean --run "$reference" --roster "$lib/words.txt" "$lib/schedule.tsv"
done
```
