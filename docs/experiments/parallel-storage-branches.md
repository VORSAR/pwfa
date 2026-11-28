# Three ways of storing the words, tested in parallel

On 2026-11-29 the owner asked for a new way to solve the recall problem. Shown three storage approaches that had been evaluated in Lean, the owner directed that all three be run in parallel branches, compared and reviewed. This page fixes the rules the three branches share. Each branch freezes its own protocol on its branch before it runs anything. [Storage rules and Lean evaluation](../research/storage-rules-for-recall.md) · [Earlier parallel branches](parallel-one-run-branches.md) · [Question format](../decisions/ADR-130.md)

The directive authorizes three experiments. It adopts none of them as the design. The signed pair statistic, the equal episode weights and the learned retrieval field stay in force until a later owner decision. [Pair statistic](../decisions/ADR-123.md) · [Episode weights](../decisions/ADR-124.md) · [Learned field](../decisions/ADR-128.md)

## The three branches

| Branch | Approach | What changes |
|---|---|---|
| `experiment/decorrelating-memory` | Fix the storage directly | The learned memory between sites is replaced by one that removes what the stored words share. |
| `experiment/pattern-competition` | Patterns that compete | Each stored word acts as a whole pattern whose say in the learned field grows faster than its match with the current field. |
| `experiment/error-driven-learning` | Learn only from mistakes | Words are trained in sequence with the memory so far switched on, and a link is strengthened only where the memory does not yet hold the word. |

## Shared protocol

**Inputs.** Use three development libraries: the original, the second and the third. The third was an unseen confirmation set for the earlier branches and has since been used to compare storage rules, so it counts as a development library here. Retrieval receives visible symbols only, and only the scorer reads targets and corruption labels. [Original](first-recall/schedule.tsv) · [Second](queried-bit-recall/replication/schedule.tsv) · [Third](third-library/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**Retrieval.** Keep the present retrieval except for what the branch changes: ±90° bit phases, structural strength zero, zero learned lag, release at time zero, and the one-run readout at $t=40$ relative to the simultaneous origin with the existing dead band. The earlier branches showed that learned gain ¼ leaves wrong bits in place, that gain 1 corrects many of them without damage, and that from gain 2 two stored words drift onto the complementary pair under the present memory. Every branch therefore runs its memory at learned gains 1 and 4. [Longer effective time](one-run-recall-with-longer-effective-time.md)

**Endpoint.** The primary endpoint is exact words out of all 16 scheduled cues from the one-run readout. Report coverage, initially correct bits retained, flips corrected, omitted bits recovered and the four clean probes. Report for every arm whether all four clean words are still held at $t=40$. Count unresolved and failed answers as misses.

**Arms and controls.** Each branch names at most six new arms in its frozen protocol and reports every one. The controls are the present memory at learned gain ¼, 1 and 4. They must reproduce the archived predictions byte for byte. [Archived controls](longer-effective-time)

**Equal strength.** A new memory must not win by being stronger overall. Each branch states how the overall strength of its memory is matched to the present one, and checks that statement in Lean or in the executable. Where its change has a setting that gives back the present design exactly, the branch shows that it does.

**Numerics.** Run every arm at two step sizes and require every symbol to agree. Shorten the step in proportion to the learned gain, so that gain times step never exceeds its value in the archived runs.

**Selection.** Within a branch, select the arm with the most exact words summed over the three development libraries at the primary step. Break ties in favour of the lower gain, then the smaller departure from the present design.

**Confirmation.** A fourth library was generated and frozen before any branch ran, with Python Random seeds 129050 for words and 129051 for corruption and order. Each branch runs it once with its selected arm, together with the present memory at the same gain as a paired control, and reports that pair as its headline. [Words](fourth-library/words.txt) · [Schedule](fourth-library/schedule.tsv) · [Generator](../../scripts/generate-recall-library.py)

**References.** Two static figures were computed on the fourth library before any branch ran. They are no candidates in this comparison. On its 16 scheduled cues the Hopfield network on the present pair memory recovers 15 and nearest-word lookup 16. Over all 43,680 corruptions they recover 81.66% and 99.59%. The fourth library's 16 visible cues are distinct and none is shared between targets. Its words happen to suit the present memory better than the other three libraries do, so the paired control matters. The static rates of the three storage rules on the development libraries are in the storage note. [Comparator](../decisions/ADR-133.md) · [Lean executable](../../scripts/experiments/pair-memory-reference.lean)

**Comparison.** Rank the branches by exact words on the fourth library, then by the sum over the three development libraries. Show clean-word retention, coverage and the number of integration steps per cue beside each figure. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

## Bounded internal review

On 2026-11-29, against `9d180cf`, the assistant, acting as internal reviewer, closed the following findings in this shared protocol before any branch was started. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **PS-01, comparability.** Fix one endpoint, one readout and one set of cues for the three branches, and show the same references beside each.
- **PS-02, storage and time apart.** The earlier branches found that more effective time alone changes recall. Run every memory at the same two gains and show the present memory at those gains beside it, so that a gain is not credited to the storage rule.
- **PS-03, strength.** A stronger memory acts like a larger gain. Require each branch to match overall strength to the present memory and to check that match.
- **PS-04, tuning.** Cap each branch at six new arms named before running, report all of them, and fix the selection rule here.
- **PS-05, confirmation.** The third library is no longer unseen. Generate and freeze a fourth before any branch runs and use it once per branch, with a paired control at the same gain.
- **PS-06, limit to the present design.** Where a branch's change contains the present design as a special case, require that case to reproduce the archived control. This guards the new code path.

This scope authorizes the three experiments and their comparison. Selecting a storage rule from them is a separate owner decision.
