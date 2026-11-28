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

## Results at t=40

**No setting with the spatial coupling on kept all four stored words.** The present design, with the coupling off, returned 4/4 clean probes on both development libraries. Every other control and arm returned at most 2/4. The frozen protocol was committed at `db35bff` and the simulator at `ce50c06`, before any new arm ran.

**The selected arm recovered 8/16 words on the third library, and every answer it gave was one of the two complementary words.** The selected arm is A3: zero structural lag, structural strength ¼, learned gain 4. It recovered 8/16 on each development library and 8/16 on the third library. On all three it returned 2/4 clean probes. It recovered all four cues of each complementary word and none of the other eight. It replaced the two other stored words by a member of the complementary pair, even when they were presented clean.

The table uses the primary step. Bit counts treat an unresolved symbol as a miss. The weakest score is the smallest absolute anchored score among all decoded positions of the 16 cues and four clean probes, against a dead band of 0.000001.

| Setting | Library | Exact words | Exact clean probes | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Weakest score |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Present design, $s=0$, $g=¼$ | Original | 0/16 | **4/4** | 16/16 | 192/192 | 0/32 | 30/32 | 0.112412 |
| Present design, $s=0$, $g=¼$ | Second | 0/16 | **4/4** | 16/16 | 192/192 | 0/32 | 29/32 | 0.056425 |
| Recovered lag, $s=1$, $g=¼$ | Original | 0/16 | **0/4** | 16/16 | 107/192 | 17/32 | 17/32 | 0.003005 |
| Recovered lag, $s=1$, $g=¼$ | Second | 0/16 | **0/4** | 16/16 | 87/192 | 15/32 | 16/32 | 0.001553 |
| Recovered lag, $s=¼$, $g=¼$ | Original | 0/16 | **1/4** | 16/16 | 163/192 | 16/32 | 18/32 | 0.002497 |
| Recovered lag, $s=¼$, $g=¼$ | Second | 0/16 | **0/4** | 16/16 | 136/192 | 8/32 | 23/32 | 0.003273 |
| A1, zero lag, $s=¼$, $g=¼$ | Original | 2/16 | **2/4** | 16/16 | 176/192 | 15/32 | 27/32 | 0.000006 |
| A1, zero lag, $s=¼$, $g=¼$ | Second | 0/16 | **1/4** | 16/16 | 168/192 | 18/32 | 20/32 | 0.000018 |
| A2, zero lag, $s=1$, $g=¼$ | Original | 0/16 | **0/4** | 2/16 | 119/192 | 3/32 | 15/32 | 0.000000 |
| A2, zero lag, $s=1$, $g=¼$ | Second | 0/16 | **0/4** | 2/16 | 100/192 | 15/32 | 13/32 | 0.000000 |
| A3, zero lag, $s=¼$, $g=4$ | Original | 8/16 | **2/4** | 16/16 | 162/192 | 25/32 | 29/32 | 0.337699 |
| A3, zero lag, $s=¼$, $g=4$ | Second | 8/16 | **2/4** | 16/16 | 157/192 | 27/32 | 24/32 | 0.305341 |
| A4, zero lag, $s=1$, $g=4$ | Original | 0/16 | **0/4** | 0/16 | 114/192 | 18/32 | 25/32 | 0.000000 |
| A4, zero lag, $s=1$, $g=4$ | Second | 0/16 | **0/4** | 0/16 | 0/192 | 0/32 | 0/32 | 0.000000 |

On the same cues the Hopfield reference recovers 9/16 and 12/16 words, and nearest-word lookup 16/16 and 16/16. One cue takes 800 midpoint steps at gain ¼ and 12,800 at gain 4, and twice as many at the refined step. [Predictions, original library](spatial-coupling/original) · [Second library](spatial-coupling/second) · [Static references](parallel-one-run-branches.md#shared-protocol)

**Step agreement.** Every symbol of every new arm agreed between the two step sizes, on all three libraries. Among the controls, one symbol differed: at the recovered lag with full strength on the original library, position 1 of clean probe `word-3` decoded as 0 at step 0.05 and as 1 at step 0.025. Both files equal the earlier archive, and the earlier page already reported this difference. The weakest score of that control also moved between the step sizes, from 0.003005 to 0.001466 on the original library and from 0.001553 to 0.004232 on the second. [Earlier step refinement](held-word-training.md#results-at-retrieval-time-40)

### Selection and the third library

Summed over the two development libraries at the primary step, the arms A1 to A4 recovered 2, 0, 16 and 0 exact words. A3 was selected without a tie. It was then run once on the third library at both of its step sizes. No other setting was run on that library.

| Selected arm | Library | Exact words | Exact clean probes | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Weakest score |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| A3, zero lag, $s=¼$, $g=4$ | Third | **8/16** | **2/4** | 16/16 | 156/192 | 24/32 | 26/32 | 0.381132 |

Both step sizes gave the same 320 symbols. On the third library the Hopfield reference recovers 10/16 words and nearest-word lookup 16/16. The run took 12,800 midpoint steps per cue at the primary step and 25,600 at the refined step. [Predictions, third library](spatial-coupling/third)

### Reading by the rules fixed in advance

- **Keeps stored words.** No new arm did. A1 returned 2/4 and 1/4 clean probes, A3 returned 2/4 and 2/4, and A2 and A4 returned none. Both recovered-lag controls also failed, with 0/4 at full strength on both libraries and 1/4 and 0/4 at quarter strength.
- **Helps correction.** A1 and A3 recovered more exact words than the present design, which recovered none. A1 gained two cues on the original library, `005` and `009`, and none on the second. A3 gained eight on each. Every gained cue was also exact at the refined step. A2 and A4 gained none.

A3 meets the second reading and fails the first. It corrects cues of two stored words by giving up the other two.

### What the comparisons can and cannot show

**Lag alone, at gain ¼.** A1 and A2 differ from the recovered-lag controls in the lag only. At quarter strength, zero lag kept more presented bits than the recovered lag, 176 and 168 against 163 and 136, and more clean words, 2 and 1 against 1 and 0. Its answers rested on very weak signals. At full strength, zero lag left almost nothing to read: 2/16 answers were complete on each library, against 16/16 at the recovered lag.

**Gain and structure together.** A3 and A4 change the gain as well as the lag. This branch has no run at gain 4 without structural coupling, so it cannot say how much of the A3 result comes from the spatial coupling and how much from the larger gain. That needs the comparison between branches. Within this branch, raising the structural strength from ¼ to 1 at gain 4 took coverage from 16/16 to 0/16.

**Against the present design.** Every setting with the coupling on lost stored words that the present design keeps, and lost presented bits that the present design keeps. The present design corrects no flips.

### Diagnostic selected after the measurement

A separate calculation, not reproduced in Lean, looked at the anchored scores behind the symbols. A presented bit starts at 1 and an omitted position at 0. The median absolute score over all decoded positions at $t=40$ was 0.98 for the present design on both development libraries. It was 0.45 and 0.49 at the recovered lag with full strength, and 0.25 and 0.22 at quarter strength. For A1 it was 0.0042 and 0.0025, and the weakest scores were 6 and 18 times the dead band. For A2 it was 0.0000038 and 0.0000037. For A4 it was 0.0000012 and 0.00000003. So at zero lag and gain ¼ the pattern shrank by a factor of several hundred at quarter strength, and to a few times the dead band at full strength. For A3 the median was 0.75, 0.74 and 0.74 on the three libraries.

All 60 answers of A3 on the three libraries, to corrupted cues and clean probes alike, were one of the two complementary words. The two cues that A1 gained also have complementary words as targets, and the two clean probes it kept on the original library are the complementary pair. The earlier static analysis had found that equal episode weights favour the complementary pair almost completely. This diagnostic uses the frozen runs after their results were known. It selects nothing. [Static analysis](../research/learned-retrieval-at-time-zero.md#static-references-on-the-two-development-libraries)

**Verification.** The three controls reproduced their archives byte for byte at both step sizes: the present design on both libraries, and both recovered-lag controls on the original library. The recovered-lag controls on the second library had no archive and are archived here. A separately written calculation, which applies each word's phase features, applies the structural kernel by offsets and never forms either matrix, reproduced all 5,120 symbols of the four new arms on the development libraries, the 640 symbols of the third-library run, and the 3,840 symbols of the controls. Its weakest scores agreed with the archived ones. The Lean scorer reproduced the exact-word, coverage, flip, omitted-bit and clean-probe counts from the archived files, and its paired comparison gave the gained cue IDs. A separate tally reproduced those counts and supplied the retained-bit and per-target counts. The simulator's `--check` covers WF-05. These are development results. Two of the three libraries informed the choice of experiment, and the third was used once. The held-out benchmark and independent Gate 1 remain open.

**Not done.** The sixteen-run hidden-bit readout was not part of this experiment. No control was run on the third library. No setting outside the three controls and four arms was run.

## Reproduce the experiment

Build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) with the [native build commands](first-trained-recall.md#reproduce-the-measurement). The mode accepts only the seven named settings and the two step counts fixed for each. From the repository root, the block below runs every control and arm, scores each output and compares it with the archive.

```sh
scorer=scripts/experiments/recall-scoring.lean
run_arms() {  # name, library directory, settings at gain 1/4, settings at gain 4
  out="$run_dir/$1"
  mkdir -p "$out"
  lean --run "$scorer" --export-cues "$2/schedule.tsv" > "$run_dir/$1-cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$2/words.txt" > "$run_dir/$1-clean.tsv"
  for arm in $3; do
    for r in 20 40; do
      "$run_dir/pilot" --spatial-coupling "$arm" "$r" "$2/words.txt" "$run_dir/$1-cues.tsv" "$out/$arm/steps-$r"
    done
  done
  for arm in $4; do
    for r in 320 640; do
      "$run_dir/pilot" --spatial-coupling "$arm" "$r" "$2/words.txt" "$run_dir/$1-cues.tsv" "$out/$arm/steps-$r"
    done
  done
  for dir in "$out"/*/steps-*; do
    echo "$dir"
    lean --run "$scorer" "$2/schedule.tsv" "$dir/direct.tsv"
    lean --run "$scorer" "$run_dir/$1-clean.tsv" "$dir/direct-clean.tsv"
  done
  diff -r "$out" "docs/experiments/spatial-coupling/$1"
}
slow="present recovered-lag-one recovered-lag-quarter zero-lag-quarter zero-lag-one"
fast="zero-lag-quarter-gain-4 zero-lag-one-gain-4"
run_arms original docs/experiments/first-recall "$slow" "$fast"
run_arms second docs/experiments/queried-bit-recall/replication "$slow" "$fast"
run_arms third docs/experiments/third-library "" zero-lag-quarter-gain-4
lake lean scripts/experiments/structural-lag-rates.lean -- -DwarningAsError=true
```

For a paired comparison, pass the present-design file first and an arm's file second to `--compare-durations`. The scorer labels its two inputs by training duration, so "25" is the present design and "50" is the arm.
