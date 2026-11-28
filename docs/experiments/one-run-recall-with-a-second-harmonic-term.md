# One retrieval run with a second-harmonic term

On 2026-11-29 the owner directed that four approaches to one-run correction be tried in parallel branches and compared. This page is the branch `experiment/second-harmonic-term`. It follows the shared protocol and freezes its own arms here before any of them is run. [Shared protocol](parallel-one-run-branches.md) · [Literature and Lean evaluation](../research/one-run-correction-in-the-literature.md)

**This is an authorized experiment. It is not a design change.** The second-harmonic term is not part of the recovered design. The gain law in ADR-093 carries the factor ¼, and the new arms use larger gains. Nothing on this page adopts the term or a larger gain. [Gain law](../decisions/ADR-093.md) · [Learned field](../decisions/ADR-128.md) · [Learned lag](../decisions/ADR-129.md)

One run at learned gain ¼ returned every presented bit unchanged, flips included. Lean showed why for one bit among held neighbours: the learned pull vanishes at ±90°, so a wrong bit sits on a tipping point. The literature adds that a finished word has no isolated resting state under this interaction. The published remedy is a second-harmonic pull that gives each bit two firm positions half a turn apart. The same Lean file shows that this pull carries no evidence, that it only resists a wrong bit leaving its position, and that it holds the bit when it is too strong. On its own the term cannot speed correction, so it is paired with a larger learned gain. [One-run results](one-run-recall-at-the-comparison-alphabet.md#results-at-t40) · [Lean statements](../../scripts/experiments/bit-among-fixed-neighbours.lean)

## Frozen protocol

**The added term.** Let $\theta_i$ be the angle of site $i$, $M$ the held memory, $N=128$ the number of sites and $g$ the learned gain. Let $B$ be the sixteen bit centers of the encoder grid. For a bit center $i$ the retrieval velocity becomes

$$
\dot\theta_i=\frac{g}{N}\left[\sum_{j=1}^{N}M_{ij}\sin(\theta_j-\theta_i)+\epsilon\sum_{j\in B,\ j\neq i}\sin 2(\theta_j-\theta_i)\right].
$$

Every other site keeps the first sum alone. The second sum runs over the other fifteen bit centers. All sixteen centers take part, whether their bit was presented or omitted. Shoulder sites and background sites neither feel the term nor exert it. Stored pair values lie in $[-1,1]$, so $\epsilon$ is in the same units as the memory. Write $c=15\epsilon$ for the total strength on one bit. [Encoder and integration settings](first-trained-recall.md#protocol-fixed-before-observing-predictions)

**Arms.** One control and five new arms, named before running.

| Arm | Learned gain | $15\epsilon$ | Steps per time unit, primary and refined |
|---|---:|---:|---:|
| `control` | ¼ | 0 | 20 and 40 |
| `gain-4` | 4 | 0 | 320 and 640 |
| `gain-4-quarter` | 4 | ¼ | 320 and 640 |
| `gain-4-one` | 4 | 1 | 320 and 640 |
| `gain-16-quarter` | 16 | ¼ | 1280 and 2560 |
| `gain-16-one` | 16 | 1 | 1280 and 2560 |

The control is the present design and must reproduce the archived predictions byte for byte. The `gain-4` arm has no added term. It is the reference within this branch for the effect of the term at equal gain. No arm at gain 16 lacks the term. [Archived control, original library](first-recall/steps-20/structural-off) · [Second library](queried-bit-recall/replication/steps-20)

**Everything else stays as in the present design.** Train one held matrix from the four clamped prepared words with equal episode weights of ¼. Use the ±90° bit phases. Retrieve with structural strength zero and zero learned lag on the origin-aligned 16×8 grid. Release the cue at time zero and integrate with the existing midpoint step. Decode at $t=40$ relative to the simultaneous origin with the existing dead band. Use the one-run readout only. The sixteen-run hidden-bit readout is not run. [Held training](held-word-training.md#protocol-fixed-before-running-the-held-arm) · [Episode weights](../decisions/ADR-124.md) · [Bit phases](../decisions/ADR-118.md)

**Numerics.** The steps per time unit are 80 times the gain at the primary size and 160 times the gain at the refined size. Gain times step is then 0.0125 and 0.00625 in every arm, its values in the archived runs. Every symbol must agree between the two sizes. A disagreement is listed symbol by symbol, and the arm is then labelled as not numerically confirmed. Selection still uses the primary step, as the shared rule states.

**Inputs and endpoint.** Use the two development libraries with their existing 16 corrupted cues and four clean probes each. Retrieval receives visible symbols only. The primary endpoint is exact words out of all 16 scheduled cues. For every arm report coverage, initially correct bits retained, flips corrected, omitted bits recovered, exact clean probes and the weakest anchored score among the decoded positions. For every arm also count the flipped bits that still read as presented at $t=40$, beside the same count for the arm without the term at the same gain. Count unresolved and failed answers as misses. Show the Hopfield and nearest-word references on the same cues. [Original library](first-recall/schedule.tsv) · [Second library](queried-bit-recall/replication/schedule.tsv) · [Scoring rule](../decisions/ADR-122.md) · [Comparator](../decisions/ADR-133.md)

**Selection and confirmation.** Among the five new arms select the one with the most exact words summed over the two development libraries at the primary step. Break a tie in favour of the lower gain, then the smaller $\epsilon$. Run the third library once with the selected arm, at both step sizes, and report that result as the headline figure. If the selected arm has $\epsilon=0$, the headline says that the term gave no improvement. Run no setting outside the six named arms. Change nothing after seeing results. The held-out benchmark stays untouched. [Third library](third-library/schedule.tsv)

**Run cost, stated in advance.** The dense simulator took 13 seconds for the 20 cues of one library at 40 steps per unit in a replay of an archived run. Cost grows in proportion to the steps. The costliest run, gain 16 at the refined size, should take about 14 minutes per library, and all five new arms on both libraries about two hours of processor time. Every arm is expected to finish and none will be dropped. Arms may run as separate processes at the same time. An interrupted run is restarted unchanged.

**Records.** Archive the predictions of every new arm at both step sizes, with its clean probes and weakest anchored score, under `docs/experiments/second-harmonic-term/`. Record negative and partial results in full.

**What Lean must state before the simulator is changed.** A new file states, as exact identities for a displacement $u$ in the manner of `toward_position`:

- A background site at 0° exerts no second-harmonic pull on a bit at ±90°. Displaced by $u$, the bit's velocity toward its position is $-\sin u\cdot 2\cos u$, so it moves further away on either side.
- Two bit centers at ±90° exert no second-harmonic pull on each other. Displaced by $u$, the bit's velocity toward its position is $\sin u\cdot 2\cos u$, so it returns.
- With $m$ held centers and $n$ background sites, a term over every site has total strength $\epsilon(m-n)$ in place of $c$.
- The term is unchanged when every bit center turns by a common angle.
- The product form the simulator computes and the doubled-angle form of the separate calculation both equal the sum above.

Every statement must depend only on `propext`, `Classical.choice` and `Quot.sound`.

## Bounded internal review

On 2026-11-29, against `f2f5eaa`, the assistant, acting as internal reviewer, closed the following findings in the design before implementation. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **SH-01, placement.** A term over every site would not give a bit two firm positions. A bit at ±90° feels no second-harmonic pull from a background site at 0°, but that balance is unstable. Between two bit centers at ±90° the balance is stable. A full cue has 15 other centers against 80 background sites. Apply the term between the sixteen bit centers only. State both balances in Lean, with the count for a term over every site. Check in the executable that the term leaves the velocity of every other site unchanged.
- **SH-02, what the term leaves free.** The term depends on differences between bit centers only. Turning all sixteen by a common angle leaves it unchanged, and the readout is taken relative to the origin. On its own the term cannot hold a word in place relative to the origin. An omitted center starts at 0°. There it acts on a presented bit as a background site would, and its own balance is unstable on both sides. Claim no resting state from the identities, which follow no trajectory. Treat clean probes, coverage and the weakest anchored score as outcomes and report them for every arm.
- **SH-03, strength.** A term that is too strong holds a wrong bit. With the other centers held, `second_harmonic_can_freeze` shows that a wrong bit displaced by $u$ returns to its wrong position whenever its evidence is weaker than $2c\cos u$. Between presented centers each stored value is a mean of four products of ±1, so the evidence is a multiple of ½. In that idealisation $c=¼$ holds a wrong bit only when its evidence is zero, and $c=1$ holds one whose opposing evidence is below 2. Keep both strengths as named. The bound leaves out shoulders, background and the motion of the other bits, and it predicts no count. Report the flips still read as presented in each arm beside the arm without the term at equal gain.
- **SH-04, attribution.** Every new arm raises the gain, and four of them also add the term. Only the comparison at gain 4 separates the two. Report the effect of the term as the gain-4 arms with the term against the `gain-4` arm, paired by cue ID. At gain 16 attribute any difference from the control to the gain and the term together.
- **SH-05, numerics.** The gain multiplies the added term as well as the learned term. With structural strength zero the gain still acts as a clock, so an arm at gain 16 reads the gain-4 trajectory of the same strength at four times the time. Tie the step to the gain as the shared protocol requires. The added term changes a center's velocity by at most $2gc/N$ per radian, against a bound of $g$ for the learned term, so it calls for no shorter step. Check in the executable that one step at gain 4 and step 1/320 equals one step at gain ¼ and step 1/20. Require agreement of every symbol between step sizes. Reproduce every symbol of the new arms with a separately written calculation that never forms the matrix.
- **SH-06, unchanged control and a closed set of arms.** Give the new parameters defaults that leave every existing mode unchanged, and skip the term entirely when $\epsilon=0$. The control arm, run through the new mode, must reproduce the archived one-run predictions and clean probes byte for byte on both libraries at both step sizes. The new mode accepts only the six named arms with their two step counts. The run cost is stated above, and no arm is dropped after results are seen.
- **SH-07, inputs, selection and confirmation.** The term reads the sixteen grid positions of the encoder, which are the same for every cue. It never reads a symbol, a target or a corruption label. Keep targets with the scorer and count all scheduled cues. Both development libraries informed the choice of approach, so fix the arms, the selection rule and the tie-break before running. Run the third library once with the selected arm and treat every figure as a development result.

This scope authorizes the five new arms and one confirmation run. Adopting the term, or a learned gain other than ¼, is a separate owner decision. [Mission criterion](../decisions/ADR-100.md)

**Post-implementation check.** The Lean file compiles with warnings treated as errors and contains no admitted proof. Its thirteen statements depend only on the three standard axioms. The simulator's controls pass both compiled and interpreted. They cover SH-01, SH-05 and SH-06: the term vanishes on a prepared word and on a prepared cue, a displaced center returns at the expected rate, no other site changes speed, a zero strength reproduces the learned field exactly, and one step at gain 4 equals one step at gain ¼ with sixteen times the step. Five deliberate faults in the term were each caught by a control: a wrong sign, a missing gain, a missing division by fifteen, a shifted site and a first harmonic in place of the second. Run through the new mode, the control arm reproduced the archived one-run predictions and clean probes byte for byte on both libraries at both step sizes. Four earlier modes, replayed at step 0.05, also reproduced their archives byte for byte. No new arm had been run when this check was made. [Lean statements](../../scripts/experiments/second-harmonic-placement.lean) · [Simulator](../../scripts/experiments/first-trained-recall.lean)

## Results at t=40

**The second-harmonic term changed no decoded symbol of any corrupted cue.** With learned gain 4 and with gain 16, one run recovered 8/16 corrupted words on each development library, with the term at either strength and without it. All five new arms tie at 16 words over the two libraries. The tie-break selects `gain-4`, the arm with the lower gain and no added term. On the third library that arm recovered 8/16 words. At the two named strengths the term gave no improvement. The protocol was frozen at revision `2aa0be3` and the runs used the simulator at revision `cd13e28`.

| Library | Arm | Exact corrupted words | Coverage | Initially correct bits retained | Flips corrected | Flips still as presented | Omitted bits recovered | Exact clean probes | Weakest anchored score |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | `control` | 0/16 | 16/16 | 192/192 | 0/32 | 32 | 30/32 | 4/4 | 0.112 |
| Original | `gain-4` | 8/16 | 16/16 | 162/192 | 25/32 | 7 | 29/32 | 2/4 | 0.581 |
| Original | `gain-4-quarter` | 8/16 | 16/16 | 162/192 | 25/32 | 7 | 29/32 | 2/4 | 0.435 |
| Original | `gain-4-one` | 8/16 | 16/16 | 162/192 | 25/32 | 7 | 29/32 | 3/4 | 0.024 |
| Original | `gain-16-quarter` | 8/16 | 16/16 | 162/192 | 25/32 | 7 | 29/32 | 2/4 | 0.858 |
| Original | `gain-16-one` | 8/16 | 16/16 | 162/192 | 25/32 | 7 | 29/32 | 2/4 | 0.914 |
| Second | `control` | 0/16 | 16/16 | 192/192 | 0/32 | 32 | 29/32 | 4/4 | 0.056 |
| Second | `gain-4` | 8/16 | 16/16 | 157/192 | 27/32 | 5 | 24/32 | 2/4 | 0.520 |
| Second | `gain-4-quarter` | 8/16 | 16/16 | 157/192 | 27/32 | 5 | 24/32 | 2/4 | 0.497 |
| Second | `gain-4-one` | 8/16 | 16/16 | 157/192 | 27/32 | 5 | 24/32 | 2/4 | 0.360 |
| Second | `gain-16-quarter` | 8/16 | 16/16 | 157/192 | 27/32 | 5 | 24/32 | 2/4 | 0.807 |
| Second | `gain-16-one` | 8/16 | 16/16 | 157/192 | 27/32 | 5 | 24/32 | 2/4 | 0.823 |

The table uses the primary step of each arm, and every symbol in it repeated at the refined step. Every answer was complete, and no flip was left unresolved. One cue takes 800 integration steps in the control, 12,800 at gain 4 and 51,200 at gain 16, and twice as many at the refined step. On the same cues the Hopfield reference recovers 9/16 and 12/16 words and nearest-word lookup 16/16 and 16/16. [Predictions, original library](second-harmonic-term/original) · [Second library](second-harmonic-term/second) · [Static references](parallel-one-run-branches.md#shared-protocol)

**Third library, selected arm.** This is the branch's headline figure. It was obtained without the added term.

| Library | Arm | Exact corrupted words | Coverage | Initially correct bits retained | Flips corrected | Flips still as presented | Omitted bits recovered | Exact clean probes | Weakest anchored score |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Third | `gain-4` | 8/16 | 16/16 | 156/192 | 22/32 | 10 | 26/32 | 2/4 | 0.604 |

The third library was run once, with this arm only, at 320 and at 640 steps per time unit. Both sizes gave the same 320 symbols. The run recovered all eight cues of the two complementary words and none of the other eight. On these cues the Hopfield reference recovers 10/16 words and nearest-word lookup 16/16. The control was not run on the third library. [Predictions, third library](second-harmonic-term/third/gain-4)

**The larger gain accounts for every change in the corrupted cues.** At gain ¼ the run ends with every presented bit where it started. In every new arm each corrupted cue has settled on a stored word by $t=40$, and that word is always one of the two complementary words. On each library all eight cues of those two words are recovered and none of the other eight. The cues of the other two words end as a complementary word. That is why retained bits fall from 192 to 162 and 157, and why fewer omitted bits are recovered. The sixteen-run hidden-bit readout at gain ¼ gave the same split of 8/16 on each development library. The two complementary words supply the same pair values, so together they hold half of an equally weighted memory. [Hidden-bit readout](recall-with-queried-bit-hidden.md#results-at-t40) · [Complement weights](complement-balanced-training.md)

**The term at equal gain.** Paired by cue ID, the two gain-4 arms with the term gained no cue and lost none against `gain-4` on either library. The 256 symbols of the corrupted cues are the same in all five new arms on each library. The term did act on the trajectories: at gain 4 on the original library the weakest anchored score moved from 0.581 to 0.435 and to 0.024. It did not change where any cue ended. This branch has no arm at gain 16 without the term. Its two gain-16 arms show that four times the effective time changed no symbol of a corrupted cue.

**Finished words do not all hold.** The control keeps all four clean probes. In the new arms the two complementary words hold and the other two do not. Presented clean, each of them ends as a complementary word. The one exception at $t=40$ is `gain-4-one` on the original library, where the third word still reads correctly, with the weakest anchored score of any arm. In `gain-16-one`, which reads the same trajectory at four times the time, that probe has ended as the second word. The term delayed the loss of a finished word. It did not prevent it. The selected arm kept 2/4 clean probes on the third library in the same way.

**The term held no flip in place.** Flips still read as presented number 7 and 5 in every new arm, with the term and without it. Each lies in a cue that settled on another stored word, at a position where the flip agrees with that word. The single-bit bound in SH-03 predicted no count, and the term held no flip that the arm without it corrected.

### Diagnostic selected after the measurement

A separate calculation, not reproduced in Lean, followed the decoded word of each clean probe through the frozen runs at the primary step, sampled every 0.05 time units. The table gives the first time at which the clean probe of a non-complementary word no longer decodes as itself. Times at gain 16 are multiplied by four to put them on the gain-4 clock.

| Library | Clean probe | `gain-4` | `gain-4-quarter` | `gain-4-one` | `gain-16-quarter` ×4 | `gain-16-one` ×4 |
|---|---|---:|---:|---:|---:|---:|
| Original | Third word | 25.10 | 26.30 | after 40 | 26.4 | 50.0 |
| Original | Fourth word | 13.90 | 14.60 | 17.40 | 14.6 | 17.4 |
| Second | Third word | 10.15 | 10.30 | 10.85 | 10.4 | 11.0 |
| Second | Fourth word | 23.55 | 23.90 | 25.85 | 24.0 | 26.0 |

At strength ¼ a finished word held 1.5 to 5 percent longer than without the term. At strength 1 it held 7 to 25 percent longer in three cases and about twice as long in the fourth. The gain-16 columns agree with the gain-4 columns to within the sampling interval, as a clock requires. In the corrupted cues of the development libraries the last change of any decoded symbol came no later than $t=25.20$ in `gain-4`, 26.15 in `gain-4-quarter`, 32.65 in `gain-4-one` and 8.20 in the gain-16 arms, so every cue had settled before the readout. On the third library the clean probes of the third and fourth words left at $t=7.80$ and $t=26.05$ in the selected arm, and the last change in a corrupted cue came at $t=20.60$. This diagnostic uses the frozen runs after their results were known. It selects nothing.

### What this supports and what it leaves open

- **Negative for the term at these strengths.** Placed between bit centers with total strength ¼ or 1, the term corrected no further bit and did not make the non-complementary words resting states of one run.
- **A stronger term was not tested.** The arms were fixed in advance. The single-bit bound says a stronger term would also hold more wrong bits. Whether any strength holds the other two words without holding flips needs its own frozen experiment.
- **The gain alone moved recall from 0/16 to 8/16** on both development libraries, and gave 8/16 on the third. Without the term it cost two clean probes on each of the three libraries. That finding belongs to the larger gain, which another branch tests directly. A gain other than ¼ remains outside the recovered gain law.
- **Which words survive.** In every new arm the surviving words are the complementary pair, which holds half of an equally weighted memory. The added term does not change that share.

**Verification.** Run through the new mode, the control arm reproduced the archived one-run predictions and clean probes byte for byte on both libraries at both step sizes. Every symbol of every new arm agreed between its two step sizes: 3,200 symbols on the development libraries and 320 on the third. A separately written calculation reproduced all 7,040 symbols of the 22 runs, and their 22 weakest scores to the six decimals recorded. It applies each word's phase features, never forms the matrix, and takes the added term from doubled angles. The Lean scorer reproduced the exact-word, coverage, flip and omitted-bit counts from the archived files, and its paired comparison reported no cue gained or lost between `gain-4` and any other new arm. A separate tally reproduced the retained-bit, still-as-presented, clean-probe and per-target counts. The 20 development runs took 2.0 hours of processor time, as estimated, and the two third-library runs five minutes. No arm was dropped and no setting outside the six named arms was run. These are development results. The held-out benchmark and independent Gate 1 remain open.

## Reproduce the experiment

Check the Lean statements, then build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) with the [native build commands](first-trained-recall.md#reproduce-the-measurement). Each output folder holds one arm at one step size, with its corrupted cues, clean probes and weakest anchored score.

```sh
lake lean scripts/experiments/second-harmonic-placement.lean -- -DwarningAsError=true
"$run_dir/pilot" --check
for lib in docs/experiments/first-recall docs/experiments/queried-bit-recall/replication; do
  out="$run_dir/$(basename "$lib")"
  mkdir -p "$out"
  lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
  for entry in control:20 gain-4:320 gain-4-quarter:320 gain-4-one:320 gain-16-quarter:1280 gain-16-one:1280; do
    arm=${entry%:*}
    primary=${entry#*:}
    for r in "$primary" $((2 * primary)); do
      "$run_dir/pilot" --second-harmonic "$arm" "$r" "$lib/words.txt" "$out/cues.tsv" "$out/$arm/steps-$r"
      lean --run "$scorer" "$lib/schedule.tsv" "$out/$arm/steps-$r/direct.tsv"
      lean --run "$scorer" "$out/clean.tsv" "$out/$arm/steps-$r/direct-clean.tsv"
    done
  done
  for entry in gain-4-quarter:320 gain-4-one:320 gain-16-quarter:1280 gain-16-one:1280; do
    lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
      "$out/gain-4/steps-320/direct.tsv" "$out/${entry%:*}/steps-${entry#*:}/direct.tsv"
  done
done
```

The paired scorer labels its two inputs by training duration. Here the first input is the `gain-4` arm and the second the arm being compared. For the third library use `docs/experiments/third-library` with the `gain-4` arm at 320 and 640 steps. The costliest run, gain 16 at 2560 steps, took about 15 minutes per library.
