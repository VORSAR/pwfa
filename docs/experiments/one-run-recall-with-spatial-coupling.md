# One retrieval run with the spatial coupling switched on

On 2026-11-29 the owner directed that four approaches to one-run correction be tried in parallel branches. This page is the frozen protocol of the branch `experiment/spatial-coupling`. It follows the shared protocol. [Shared protocol](parallel-one-run-branches.md) · [Literature and Lean evaluation](../research/one-run-correction-in-the-literature.md)

**This is an authorized experiment and not a design change.** The recovered structural lag $\pi/2-0.1$ and the recovered gain factor ¼ stay in force. A zero structural lag and a learned gain of 4 appear here as experimental settings only. Adopting either needs a separate owner decision. [Structural baseline](../decisions/ADR-076a.md) · [Gain law](../decisions/ADR-093.md) · [Learned field](../decisions/ADR-128.md)

## Why this experiment

The structural coupling is the smooth spatial kernel through which nearby sites influence each other. It is the wave-field part of the design. Every run that has recalled anything so far had it switched off during retrieval. With it on at the recovered lag, every stored word was lost by $t=40$ at full strength, and three of four at quarter strength. The question is whether the spatial coupling can be on without destroying stored words, and whether it helps or harms correction. [Earlier results](structural-coupling-at-retrieval.md#intermediate-strength-results) · [Vision statement](../vision/vision-statement.md)

For a site at phase $\theta$ whose neighbourhood average has phase $\varphi$, the structural pull is proportional to $\sin(\varphi-\theta-\alpha)$, where $\alpha$ is the structural lag. At the recovered lag the pull on a site in phase with its neighbourhood is close to its largest size, so the field turns, and the pull that would restore a displaced site is small. At zero lag the turning vanishes and the whole pull is restoring. A Lean file states these rates exactly before any arm runs. The rates concern one site with a given neighbourhood phase. They motivate the arms and do not predict a trajectory. [Structural phase law](../../PWFA/TorusOscillator.lean) · [Lean statements](../../scripts/experiments/structural-lag-rates.lean) · [Reading of the spatial-memory theory](../research/spatial-memory-theory.md)

## Frozen protocol

**Inputs.** Use the two development libraries with their existing 16 corrupted cues and four clean probes each. Retrieval receives visible symbols only. Only the scorer reads targets and corruption labels. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md)

**Memory.** Train one held matrix per library from the four clamped prepared fields with equal episode weights of ¼, bit phases ±90° and the existing peak-one bump of radius 1/8. Held training uses no dynamics, so the structural settings below act on retrieval only. [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm) · [Episode weights](../decisions/ADR-124.md) · [Bit phases](../decisions/ADR-118.md)

**Retrieval.** On the origin-aligned 16×8 grid the phase velocity is $s$ times the structural contribution with lag $\alpha$, plus the learned gain $g$ times the zero-lag learned field. The structural row is the existing normalized smooth kernel of radius 1/4. Release the cue at time zero and integrate with the existing midpoint step. Decode all sixteen symbols from that single trajectory at $t=40$ relative to the simultaneous origin with the existing dead band. This one-run readout is the only readout in this experiment. [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions) · [Learned lag](../decisions/ADR-129.md)

**Controls.** These three settings are not new arms.

| Control | Structural lag $\alpha$ | Structural strength $s$ | Learned gain $g$ | Archive to reproduce |
|---|---|---:|---:|---|
| Present design | not used | 0 | ¼ | Both libraries, byte for byte |
| Recovered lag, full strength | $\pi/2-0.1$ | 1 | ¼ | Original library, byte for byte |
| Recovered lag, quarter strength | $\pi/2-0.1$ | ¼ | ¼ | Original library, byte for byte |

The second library has no archived run at the recovered lag. Run both recovered-lag controls on it and archive them as control runs. [Present design, original](first-recall/steps-20/structural-off) · [Present design, second](queried-bit-recall/replication/steps-20) · [Recovered lag, full strength](first-recall/steps-20) · [Recovered lag, quarter strength](first-recall/steps-20/held-strengths/quarter)

**New arms.** There are four, all at zero structural lag. No other setting is run.

| Arm | Structural lag $\alpha$ | Structural strength $s$ | Learned gain $g$ | Steps per time unit, primary and refined |
|---|---:|---:|---:|---:|
| A1 | 0 | ¼ | ¼ | 20 and 40 |
| A2 | 0 | 1 | ¼ | 20 and 40 |
| A3 | 0 | ¼ | 4 | 320 and 640 |
| A4 | 0 | 1 | 4 | 320 and 640 |

**Numerics.** Every control and arm runs at a primary and a refined step. The step shrinks in proportion to the learned gain, so that gain times step is 0.25 × 0.05 at the primary size and half that at the refined size. Gain ¼ uses steps 0.05 and 0.025, as archived. Gain 4 uses steps 0.003125 and 0.0015625. One cue therefore takes 800 and 1,600 midpoint steps at gain ¼, and 12,800 and 25,600 at gain 4. Every decoded symbol must agree between the two step sizes. Any disagreement is reported by arm, library, cue and position.

**Endpoint and report.** The primary endpoint is exact words out of all 16 scheduled cues on each development library. For every control and arm report exact clean probes out of four beside the endpoint, with coverage, initially correct bits kept out of 192, flips corrected out of 32, omitted bits recovered out of 32, step agreement, and the weakest anchored score among the decoded positions. Count unresolved and failed answers as misses. Show the Hopfield and nearest-word references on the same cues. [Comparator](../decisions/ADR-133.md)

**Reading fixed in advance.** An arm *keeps stored words* if it returns all four clean probes exactly on both development libraries at both step sizes. An arm *helps correction* if it recovers more exact words than the present-design control, summed over the two development libraries at the primary step, with every gained cue also exact at the refined step. Counts of bits are secondary and are reported as descriptions.

**Selection.** Select the new arm with the most exact words summed over the two development libraries at the primary step. Break ties in favour of the smaller departure from the present design: lower learned gain first, then lower structural strength. The tie order is therefore A1, A2, A3, A4.

**Confirmation.** After selection, run the third library exactly once, with the selected arm only, at both of its step sizes. Report it with the same columns as the headline figure of this branch. No control is run on the third library. [Third library](third-library/schedule.tsv)

**No changes after results.** Make no change of lag, strength, gain, step or readout time after any new arm has run. Report every arm, including negative and partial results. Every figure is a development result. The held-out benchmark stays untouched. [Mission criterion](../decisions/ADR-100.md)

## Bounded internal review

On 2026-11-29, against `db81e1b`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **WF-01, what the comparison can show.** A1 and A2 differ from the recovered-lag controls in the lag alone. A3 and A4 change the lag and the gain together. With the structural coupling on, a larger gain is no longer a pure change of clock, because it also changes the balance between the learned and the structural pull. This branch has no run at gain 4 without structure. Attribute any result of A3 or A4 to the whole setting, and leave the separation of gain from structure to the comparison between branches.
- **WF-02, recovered settings and unchanged controls.** The lag and the gain factor are recovered settings. Make the lag a parameter of the retrieval operator that defaults to the recovered value, and leave every existing mode unchanged. Require the present design to reproduce its archive on both libraries, and both recovered-lag controls to reproduce theirs on the original library, byte for byte at both step sizes. State on this page that the experiment changes no design.
- **WF-03, numerics.** A larger gain with an unchanged step would change the integration error. Tie the step to the gain as the shared protocol requires, and accept only the step counts fixed above for each arm. The structural term never has a larger step than in the archived runs. Require agreement of every symbol between step sizes and list any that differ.
- **WF-04, weak signals.** At zero lag the structural pull draws every bit toward its neighbourhood, so the anchored signal may shrink toward zero as it did at the ±45° alphabet. Keep the frozen dead band and count unresolved symbols as misses. Record the weakest anchored score of every arm and control. Cross-check every decoded symbol of the new arms with a separately written calculation.
- **WF-05, simulator controls.** A wrong sign or a lag applied to the learned field would pass unnoticed in a full run. Extend the executable's check to cover, at zero lag and at the recovered lag: the turning rate $-s\sin\alpha$ of a synchronized field; the rate of one site set a quarter turn ahead of or behind an otherwise uniform field, including its own weight in the row; a learned pull that does not depend on the structural lag; a learned pull that scales in proportion to the gain; and equality of the default operator with the operator built at the recovered lag.
- **WF-06, scope of the Lean statements.** The Lean file treats one site with a given neighbourhood phase. It idealises every site as seeing the same neighbourhood phase and says nothing about a trajectory. State this in its module comment. Derive the sine form from the structural phase law in the library, state the three rates, show that no lag makes them equal, and give explicit bounds at the recovered lag. Check that every statement depends only on the three standard axioms. Finish the file before any new arm runs.
- **WF-07, clean words beside every endpoint.** A setting could correct flipped bits by rearranging every bit. Report clean-probe retention and initially correct bits kept beside every exact-word figure, for controls and arms alike, and fix the two readings above before running.
- **WF-08, tuning and confirmation.** Name four arms and run nothing else. Fix the selection rule and its complete tie order here. Run the third library once, after selection, with the selected arm only. A branch in which every arm scores zero still selects by the tie order and still reports its confirmation run.
- **WF-09, inputs and scoring.** Give retrieval the visible symbols only. Keep targets and corruption labels with the scorer. Count all scheduled cues. Take counts from the archived prediction files with the Lean scorer.
- **WF-10, the literature.** The spatial-memory paper multiplies its stored patterns by the spatial kernel. PWFA adds a memory-free kernel to a dense learned field. Do not present this experiment as a test of that paper, and cite only what the reading note records as opened.

This scope authorizes the experiment and its report. Selecting a structural lag, a gain or a retrieval design from it is a separate owner decision.

**Post-implementation check, recorded before any new arm ran.** The Lean file compiles with warnings treated as errors and contains no admitted proof. Its eleven statements depend only on the three standard axioms. For one site with a given neighbourhood phase they state the following.

- The library's structural phase law gives a pull of the coupling strength, times the size of the neighbourhood average, times $\sin(\varphi-\theta-\alpha)$.
- A site in phase with its neighbourhood turns at $-\sin\alpha$. A site a quarter turn ahead turns at $-\cos\alpha$, and a site a quarter turn behind at $+\cos\alpha$. No lag makes the three rates equal.
- At the recovered lag the three rates are $-\cos(1/10)$, $-\sin(1/10)$ and $+\sin(1/10)$. With $\sin(1/10)$ between 599/6000 and 1/10, and $\cos(1/10)$ between 199/200 and 1, the first is at least nine times the others in size.
- At zero lag the three rates are 0, −1 and +1. A site displaced to either side by the same angle is pulled back at the same rate.

The simulator's check passes with the WF-05 controls. Four planted defects were each caught by it: a reversed sign of the lag, a lag applied to the learned field, a lag parameter that is ignored, and a gain parameter that is ignored. The last two were caught by the new controls alone. The three controls reproduced their archives byte for byte at both step sizes: the present design on both libraries, and both recovered-lag controls on the original library. Two earlier modes were replayed with the new executable and also reproduced their archives. [Lean statements](../../scripts/experiments/structural-lag-rates.lean) · [Simulator](../../scripts/experiments/first-trained-recall.lean)
