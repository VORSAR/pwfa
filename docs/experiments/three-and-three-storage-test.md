# The two working storage rules at three flips and three omissions

On 2026-12-14 the owner selected no storage rule and directed that pattern competition and the whole-field decorrelating memory both run at the damage level that carries the criterion, beside their matched comparison methods. This page fixes that test before anything runs. It authorizes a measurement and selects nothing. [Decision](../decisions/ADR-135.md) · [Damage level](../decisions/ADR-134.md) · [Review of the three storage branches](parallel-storage-review.md)

## Frozen protocol

**Inputs.** The three development word sets with their frozen cue lists of three flips and three omissions: sixteen cues each, four for each stored word. Retrieval receives the visible symbols only, exported by the project scorer. Only the scorer reads targets and corruption labels. [Cue lists](three-and-three-cue-lists.md) · [Scoring rule](../decisions/ADR-122.md)

**Arms.** Four arms and two controls, named here. Nothing is added after results are seen, and nothing is selected.

| Arm | Memory | Learned gain | Steps per time unit, primary and refined |
|---|---|---:|---:|
| `field-gain-1` | Whole-field decorrelating memory | 1 | 80 and 160 |
| `field-gain-4` | Whole-field decorrelating memory | 4 | 320 and 640 |
| `power-5-gain-1` | Pattern competition, power 5 | 1 | 80 and 160 |
| `power-5-gain-4` | Pattern competition, power 5 | 4 | 320 and 640 |
| `gain-1` | Present memory, control | 1 | 80 and 160 |
| `gain-4` | Present memory, control | 4 | 320 and 640 |

Each arm is the one its branch defined, with the strength its branch matched. `field-gain-4` and `power-5-gain-1` are the arms the two branches selected at two flips and two omissions. The other two show each rule at the other gain. [Decorrelating memory](one-run-recall-with-a-decorrelating-memory.md#frozen-protocol) · [Pattern competition](one-run-recall-with-competing-patterns.md#the-change-to-the-memory)

**Retrieval.** Unchanged: ±90° bit phases, structural strength zero, zero learned lag, release at time zero, and the one-run readout at $t=40$ relative to the simultaneous origin with the existing dead band.

**Endpoint.** Exact words out of all 16 scheduled cues per word set from one run. Report coverage, flips corrected out of 48, omitted bits recovered out of 48, and whether all four clean words are held at $t=40$. Count unresolved and failed answers as misses.

**Matched comparison.** Each arm is set beside the classical method that starts from the same stored information, on the same cues.

- For the decorrelating memory: the Hopfield network on the decorrelating pair memory at the sixteen bit centers.
- For pattern competition: the dense associative memory at power 5 on the same four words, with the complementary pair counted twice as the arm counts it.

Nearest-word lookup and the Hopfield network on the present pair memory are shown beside both. [Comparator](../decisions/ADR-133.md)

**Numerics.** Run every arm at both step sizes and require every symbol to agree.

**Simulator.** The simulator on main at `d6bb8d7`, built in a private directory. Its controls must pass. Before the new runs it must regenerate, byte for byte, one archived arm of each rule at two flips and two omissions.

## Static references, computed before any run

Exact words out of 16 on the scheduled cues. [Lean references](../../scripts/experiments/memory-rule-reference.lean) · [Dense associative reference](../../scripts/experiments/competing-pattern-reference.lean)

| Row | Original | Second | Third | Sum |
|---|---:|---:|---:|---:|
| Nearest stored word | 14 | 15 | 13 | 42 |
| Hopfield network, present pair memory | 9 | 9 | 9 | 27 |
| Hopfield network, decorrelating pair memory | 10 | 7 | 13 | 30 |
| Dense associative memory, power 5, pair counted twice | 13 | 11 | 15 | 39 |

Every one of the 48 visible cues is distinct and none is shared between targets.

## Bounded internal review

On 2026-12-14, against `d6bb8d7`, the assistant, acting as internal reviewer, closed the following findings before any run. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **TS-01, arms fixed.** Name the four arms and two controls here and run nothing else. With no selection there is no best-of-several reading, and every arm is reported.
- **TS-02, one set of cues.** Every arm, control and reference uses the same 48 cues. Retrieval sees visible symbols only.
- **TS-03, references first.** A reference computed after the runs could be chosen to flatter them. Record the static references on this page before any run.
- **TS-04, numerics.** Require both step sizes to agree on every symbol, with the step shortened in proportion to the gain.
- **TS-05, the merged simulator.** Three branches were merged into one simulator. Before the new runs, show that it still regenerates archived runs of both rules byte for byte.
- **TS-06, what may be claimed.** These word sets took part in selecting the arms at two flips and two omissions, so they are not unseen. Sixteen cues per set are a small sample, and a difference of a few cues carries little weight. The comparator's final schedule and budget are open. Claim nothing about the mission criterion.
- **TS-07, the reserved word sets.** The fourth word set is used and the fifth is reserved. Neither is read here, and no confirmation run belongs to this test.

This scope authorizes four arms, two controls and the static references above on three word sets. It selects no storage rule.

## Results

Pending the runs.
