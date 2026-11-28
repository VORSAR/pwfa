# Four approaches to one-run correction, tested in parallel

On 2026-11-29 the owner was shown four ways forward after one retrieval run failed to correct presented bits, and directed that all four be carried out in parallel branches, their results compared, and the outcome reviewed. The options had been checked against the literature and evaluated in Lean. This page fixes the rules the four branches share. Each branch freezes its own protocol on its branch before it runs anything. [Literature and Lean evaluation](../research/one-run-correction-in-the-literature.md) · [Question format](../decisions/ADR-130.md) · [Lean rule](../decisions/ADR-131.md)

The directive authorizes four experiments. It adopts none of them as the design. The recovered gain law, the recovered structural lag and the learned retrieval field stay in force until a later owner decision. [Gain law](../decisions/ADR-093.md) · [Structural baseline](../decisions/ADR-076a.md) · [Learned field](../decisions/ADR-128.md)

## The four branches

| Branch | Approach | What changes |
|---|---|---|
| `experiment/longer-effective-time` | Give one run enough time | Larger learned gain with the present first-harmonic interaction. Lean shows the gain acts as a clock. |
| `experiment/second-harmonic-term` | Add firm resting positions | A second-harmonic pull between bit centers, as in the published remedy. |
| `experiment/mirrored-network-reference` | Mirrored two-network design | The published effective equation for that design, simulated as a separate reference model on the same cues. |
| `experiment/spatial-coupling` | Spatial wave medium | The structural coupling switched on with the recovered lag and with zero lag, after a closer reading of the spatial-memory theory. |

## Shared protocol

**Inputs.** Use the two development libraries with their existing 16 corrupted cues and four clean probes each. Retrieval receives visible symbols only, and only the scorer reads targets and corruption labels. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**Endpoint.** The primary endpoint is exact words out of all 16 scheduled cues from the one-run readout: all sixteen symbols from a single trajectory, decoded at $t=40$ relative to the simultaneous origin with the existing dead band. A branch whose model has no origin or readout time states its own fixed stopping rule before running. Report coverage, initially correct bits retained, flips corrected, omitted bits recovered and clean probes. Count unresolved and failed answers as misses.

**Arms.** Each branch names at most six new arms in its frozen protocol and reports every one. The present design at learned gain ¼ is the control in every branch and must reproduce the archived predictions byte for byte. [Archived control](first-recall/steps-20/structural-off)

**Numerics.** Run every arm at two step sizes and require every symbol to agree. When an arm raises the learned gain, shorten the step in proportion, so that gain times step never exceeds its value in the archived runs.

**Selection.** Within a branch, select the arm with the most exact words summed over the two development libraries at the primary step. Break ties in favour of the smaller departure from the present design.

**Confirmation.** A third library was generated and frozen before any branch ran, with Python Random seeds 129048 for words and 129049 for corruption and order. Each branch runs it once, with its selected arm only, and reports that result as its headline figure. [Words](third-library/words.txt) · [Schedule](third-library/schedule.tsv) · [Generator](../../scripts/generate-recall-library.py)

**References.** These static figures need no oscillator and were computed before any branch ran.

| Library | Hopfield network, equal weights | Nearest stored word | Hopfield, all 43,680 corruptions | Nearest word, all 43,680 corruptions |
|---|---:|---:|---:|---:|
| Original | 9/16 | 16/16 | 62.05% | 96.06% |
| Second | 12/16 | 16/16 | 76.54% | 99.18% |
| Third | 10/16 | 16/16 | 63.07% | 97.94% |

The third library's 16 visible cues are distinct and none is shared between targets. [Comparator](../decisions/ADR-133.md) · [Lean executable](../../scripts/experiments/pair-memory-reference.lean)

**Comparison.** Rank the branches by exact words on the third library, then by the sum over the two development libraries. Show clean-probe retention, coverage and the number of integration steps per cue beside each figure. A branch that changes the model class is compared on the same cues and labelled as such. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

## Bounded internal review

On 2026-11-29, against `54bc022`, the assistant, acting as internal reviewer, closed the following findings in this shared protocol before any branch was started. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **PB-01, comparability.** Four branches with different freedoms cannot be compared on their best-looking figure. Fix one endpoint, one readout and one set of cues for all of them, and show the same references beside each.
- **PB-02, tuning.** With 32 development cues, many settings would fit noise. Cap each branch at six new arms named before running, report all of them, and fix the selection rule here.
- **PB-03, confirmation.** Generate and freeze a third library before any branch runs. Use it once per branch with the selected arm. Compute its static references first.
- **PB-04, isolation.** Give each branch its own working copy and branch name. Each freezes its own protocol with a bounded review before implementation. Merge nothing before the comparison has been reviewed.
- **PB-05, numerics.** A larger gain with an unchanged step would change the integration error and could be mistaken for an effect. Tie the step to the gain and keep the two-step agreement check and the control replay.
- **PB-06, reporting.** Record negative and partial results in full. Describe a branch that changes the model class as a reference, and attribute any gain to the whole change it makes.

This scope authorizes the four experiments and their comparison. Selecting a design from them is a separate owner decision.
