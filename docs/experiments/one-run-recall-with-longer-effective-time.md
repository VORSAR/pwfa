# One retrieval run with longer effective time

On 2026-11-29 the owner directed that four approaches to one-run correction be tried in parallel branches and compared. This page belongs to the branch `experiment/longer-effective-time`. It keeps the present design and raises only the learned gain. The shared protocol fixes the cues, the endpoint, the numerics, the selection rule and the confirmation library for all four branches. [Shared protocol](parallel-one-run-branches.md) · [Literature and Lean evaluation](../research/one-run-correction-in-the-literature.md)

This is an authorized experiment and not a design change. The gain law recovered in ADR-093 carries the factor ¼, and that law stays in force. A larger gain in the design would need a separate owner decision. [Gain law](../decisions/ADR-093.md)

At gain ¼ one run returned every presented bit unchanged at $t=40$, flips included. Lean shows that the gain multiplies the whole learned velocity, so with no structural coupling a larger gain acts as a faster clock. Lean also shows that under the first-harmonic pull a bit that opposes its evidence moves away from its position, so a wrong bit sits on a tipping point. The sources add a warning. This kind of memory recognises patterns on short timescales, and a finished word has no isolated resting state. The test therefore watches two things: whether wrong bits roll over, and whether clean words drift. The Lean statements cover one free bit among held neighbours. They do not predict a trajectory. [Lean statements](../../scripts/experiments/bit-among-fixed-neighbours.lean) · [One-run results at gain ¼](one-run-recall-at-the-comparison-alphabet.md#results-at-t40)

## Frozen protocol

**Inputs.** Use the two development libraries with their existing 16 corrupted cues and four clean probes each. Retrieval receives visible symbols only. Only the scorer reads targets and corruption labels. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**What stays fixed.** Train one held matrix per library from the four clamped prepared words with equal episode weights of ¼. Use the ±90° bit phases, the peak-one bump of radius 1/8 and no stimulus at an omitted position. Retrieve on the origin-aligned 16×8 grid with structural strength zero and zero learned lag. Release the cue at time zero and integrate with the existing midpoint step. Decode all sixteen symbols from the one trajectory at $t=40$ relative to the simultaneous origin, with the existing dead band of 0.000001. The sixteen-run hidden-bit readout is not part of this experiment. [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm) · [Episode weights](../decisions/ADR-124.md) · [Bit phases](../decisions/ADR-118.md) · [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions) · [Learned field](../decisions/ADR-128.md) · [Learned lag](../decisions/ADR-129.md)

**Arms.** Change only the learned gain. The control is the present design at gain ¼. The five new arms use gains 1, 2, 4, 8 and 16. No other gain, readout time or step size is run.

| Arm | Learned gain | Steps per time unit, primary | Steps per time unit, refined | Integration steps per cue, primary | Integration steps per cue, refined |
|---|---:|---:|---:|---:|---:|
| Control | ¼ | 20 | 40 | 800 | 1,600 |
| Gain 1 | 1 | 80 | 160 | 3,200 | 6,400 |
| Gain 2 | 2 | 160 | 320 | 6,400 | 12,800 |
| Gain 4 | 4 | 320 | 640 | 12,800 | 25,600 |
| Gain 8 | 8 | 640 | 1,280 | 25,600 | 51,200 |
| Gain 16 | 16 | 1,280 | 2,560 | 51,200 | 102,400 |

**Numerics.** The step shrinks in proportion to the gain. Gain times step is 0.0125 at the primary size and 0.00625 at the refined size in every arm, as in the archived runs. With structural strength zero, an arm at gain $g$ should then take the same midpoint steps as the control and take $4g$ times as many of them. In that case reading gain $g$ at $t=40$ is the same as reading the present design at $t=160g$. For the five new arms that is $t=160$, 320, 640, 1,280 and 2,560. The implementation must confirm this before any new arm runs, with a Lean statement about the midpoint step and with a control in the executable. Every symbol must agree between the two step sizes. Report any symbol that differs by library, arm, cue ID and position.

**Endpoint and reports.** The primary endpoint is exact words out of all 16 scheduled cues per library from the one-run readout. Compare each new arm with the control, paired by cue ID. Report coverage, initially correct bits retained out of 192, flips corrected out of 32, omitted bits recovered out of 32, exact clean probes out of 4 and integration steps per cue. Count unresolved and failed answers as misses. For each library and gain, list the cue IDs that became exact, the number of initially correct bits lost and the decoded word of every clean probe that is no longer exact. A cue counts as gained only if it is exact at both step sizes. Record the smallest absolute anchored score among the decoded positions of each arm. Show the Hopfield and nearest-word references on the same cues. [Comparator](../decisions/ADR-133.md)

**Diagnostic fixed in advance.** A separately written calculation reports, for each arm, the mean anchored score of the correctly presented, flipped and omitted positions, signed toward the target. It describes how far the bits moved. It selects nothing and is not reproduced in Lean.

**Control.** The control arm must reproduce the archived one-run predictions byte for byte on both libraries at both step sizes, for the corrupted cues and for the clean probes. [Archived control, original library](first-recall/steps-20/structural-off) · [Archived control, second library](queried-bit-recall/replication/steps-20)

**Selection.** Run all six arms on both development libraries at both step sizes first. Then select the arm with the most exact words summed over the two libraries at the primary step. Break ties in favour of the smaller gain. The control counts as an arm, so it is selected if no new arm recovers more words than it does. Selection uses the primary step even if a symbol differs at the refined step. The page then says so beside the headline figure.

**Confirmation.** Run the third library once, with the selected arm only, at both step sizes, on its 16 corrupted cues and four clean probes. Report it under the same columns as the headline figure of this branch. Do not run the third library before the selection is made. [Third library](third-library/schedule.tsv) · [Its words](third-library/words.txt)

**Cost.** The existing simulator takes about 0.4 milliseconds per integration step on the development machine. This was measured on the archived strength sweep, which is an existing mode at gain ¼. The twelve runs on one library need about six million steps, or about 40 minutes of processor time. Every arm is expected to finish, and no arm will be dropped. A run that is interrupted is restarted with the same settings.

Make no change of gain, step, readout time or readout after seeing results. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

## Bounded internal review

On 2026-11-29, against `f2f5eaa`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **ET-01, what the arms can show.** With structural coupling off, a larger gain and a later readout are the same intervention. The experiment cannot tell them apart and must not claim to. Describe each arm by its gain and by the equivalent readout time of the present design. State that the gain law of ADR-093 is unchanged.
- **ET-02, numerics.** A larger gain with an unchanged step would change the integration error and could be mistaken for an effect. Derive the step from the gain inside the executable, so that no arm can run at another step. Prove in Lean that a midpoint step at gain $cg$ and step $h/c$ equals a midpoint step at gain $g$ and step $h$. Check in the executable that the velocity scales with the gain, that one step of every arm equals one control step, and that the step counts match the table.
- **ET-03, unchanged control.** Add a new mode and leave the default behaviour of every existing mode unchanged. Require the control arm to reproduce the archive byte for byte.
- **ET-04, tipping points and rounding.** A flipped center starts where the pull from the other centers vanishes. What happens next could be decided by rounding and not by the memory. Require every symbol to agree between step sizes. Cross-check every symbol of the new arms with a separately written calculation that uses different arithmetic and never forms the matrix. Report every disagreement by position.
- **ET-05, finished words.** The sources say a finished word has no isolated resting state. A long run may also draw all sites toward a common phase and shrink the anchored signal. Run the four clean probes at every gain and report every lost bit. Keep the frozen dead band, count unresolved symbols as misses, and record the weakest anchored score of each arm.
- **ET-06, selection.** Thirty-two development cues and five gains invite a best-of-five reading. Name the arms, the selection rule and its tie rule before running. Report every arm. Take the headline figure from one run of the third library. State the cost in advance and drop no arm.
- **ET-07, inputs and scoring.** Give retrieval the visible symbols only and keep targets and corruption labels with the scorer. Count all scheduled cues. Report the one-run readout only, and keep it apart from the hidden-bit readout of earlier experiments.

This scope authorizes the five new arms, the control replay and one confirmation run. It selects no gain for the design. [Shared review](parallel-one-run-branches.md#bounded-internal-review)
