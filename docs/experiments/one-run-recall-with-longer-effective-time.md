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

## Results at t=40

**Headline.** On the third library the selected arm, gain 2, recovered **8/16** corrupted words in one run. Coverage was 16/16. The run kept 161 of 192 initially correct bits, corrected 22 of 32 flips, recovered 26 of 32 omitted bits and kept 3 of 4 clean probes. It used 6,400 integration steps per cue. All eight exact cues have one of the two complementary words as their target. On the same cues the Hopfield reference recovers 10/16 and nearest-word lookup 16/16. The control was not run on the third library, because the shared protocol allows one run there with the selected arm only. [Third-library predictions](longer-effective-time/third/gain-2/steps-160) · [Static references](parallel-one-run-branches.md#shared-protocol)

**Development libraries.** More effective time let one run correct flipped bits. It then settled on the two complementary words. At gain 1 one run recovered 7/16 and 5/16 words, and it kept every initially correct bit and all four clean probes on both libraries. At gain 2 it recovered 8/16 on each library. Gains 4, 8 and 16 recovered the same eight cues and no others. From gain 2 upward the run also overwrote correct bits and lost clean words. The protocol was frozen at `f2e9276` and the simulator at `141f25f` on this branch, before any new arm ran.

| Library | Gain | Present design read at time | Steps per cue | Exact words | Coverage | Initially correct bits kept | Flips corrected | Omitted bits recovered | Exact clean probes |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Original | ¼ | 40 | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 30/32 | 4/4 |
| Original | 1 | 160 | 3,200 | 7/16 | 16/16 | 192/192 | 22/32 | 30/32 | 4/4 |
| Original | 2 | 320 | 6,400 | 8/16 | 16/16 | 164/192 | 25/32 | 29/32 | 3/4 |
| Original | 4 | 640 | 12,800 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 |
| Original | 8 | 1,280 | 25,600 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 |
| Original | 16 | 2,560 | 51,200 | 8/16 | 16/16 | 162/192 | 25/32 | 29/32 | 2/4 |
| Second | ¼ | 40 | 800 | 0/16 | 16/16 | 192/192 | 0/32 | 29/32 | 4/4 |
| Second | 1 | 160 | 3,200 | 5/16 | 16/16 | 192/192 | 17/32 | 27/32 | 4/4 |
| Second | 2 | 320 | 6,400 | 8/16 | 16/16 | 159/192 | 27/32 | 25/32 | 3/4 |
| Second | 4 | 640 | 12,800 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 |
| Second | 8 | 1,280 | 25,600 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 |
| Second | 16 | 2,560 | 51,200 | 8/16 | 16/16 | 157/192 | 27/32 | 24/32 | 2/4 |
| Third, selected arm only | 2 | 320 | 6,400 | 8/16 | 16/16 | 161/192 | 22/32 | 26/32 | 3/4 |

The table uses the primary step. Every symbol of every arm repeated at the refined step, which doubles the steps per cue. Every answer was complete, for the cues and for the clean probes. The control rows equal the archive byte for byte. On the same cues the Hopfield reference recovers 9/16, 12/16 and 10/16 words on the original, second and third library. Nearest-word lookup recovers 16/16 on each. [Predictions, original library](longer-effective-time/original) · [Second library](longer-effective-time/second) · [Third library](longer-effective-time/third)

The column "present design read at time" follows from a Lean identity. A midpoint step at $c$ times the gain and $1/c$ of the step is the same step, so an arm at gain $g$ takes the control's steps $4g$ times over. A larger gain and a later readout are therefore one intervention here, and the experiment cannot tell them apart. The identity needs structural coupling to be off. [Lean identity](../../scripts/experiments/gain-as-step-count.lean)

### Cues gained and bits lost

| Library | Gain | Cue IDs exact at both step sizes | Initially correct bits lost |
|---|---:|---|---:|
| Original | 1 | 002, 005, 008, 009, 010, 011, 014 | 0 |
| Original | 2 | 002, 004, 005, 008, 009, 011, 013, 014 | 28 |
| Original | 4, 8 and 16 | 002, 004, 005, 008, 009, 011, 013, 014 | 30 |
| Second | 1 | 001, 005, 006, 010, 016 | 0 |
| Second | 2 | 001, 005, 006, 007, 009, 010, 014, 016 | 33 |
| Second | 4, 8 and 16 | 001, 005, 006, 007, 009, 010, 014, 016 | 35 |
| Third | 2 | 001, 002, 005, 006, 009, 010, 012, 015 | 31 |

The control has no exact cue, so every listed cue was gained against it. Words 1 and 2 of each library are complements. From gain 2 upward the eight exact cues of each library are the eight cues of those two words. No cue of word 3 or word 4 is exact there, and every lost bit belongs to a cue of word 3 or word 4. One cue was gained and lost again. Cue `010` of the original library has word 4 as its target. It was exact at gain 1 and no longer exact at gain 2 or above.

### Clean probes

| Library | Gain | Clean probes no longer exact |
|---|---:|---|
| Original | 1 | None |
| Original | 2 | `word-4` decoded as `0111010001110001`, with two bits changed |
| Original | 4, 8 and 16 | `word-3` and `word-4` both decoded as word 1, with six and four bits changed |
| Second | 1 | None |
| Second | 2 | `word-3` decoded as word 1, with six bits changed |
| Second | 4, 8 and 16 | `word-3` and `word-4` both decoded as word 1, with six bits changed in each |
| Third | 2 | `word-3` decoded as word 2, with five bits changed |

Words 1 and 2 stayed exact as clean probes at every gain. A clean word outside the complementary pair held at gain 1. As the effective time grew it was replaced by a word of the pair. This matches the warning in the sources that a finished word has no isolated resting state. [Sources](../research/one-run-correction-in-the-literature.md#what-the-sources-say)

### Selection

Summed over the two development libraries at the primary step, the arms recovered 0, 12, 16, 16, 16 and 16 words at gains ¼, 1, 2, 4, 8 and 16. Gains 2 to 16 tie, and the frozen rule takes the smaller gain. The selected arm is gain 2. The third library was then run once with gain 2 at both step sizes. Its result is the headline above. Gain 2 has the most exact words. Gain 1 is the largest gain that lost no correct bit and no clean probe on the development libraries. Gain 1 was not run on the third library.

### Diagnostic fixed in advance

The separately written calculation gave the mean anchored score of each kind of position, signed toward the target. A presented bit starts at ±1 and an omitted bit at 0. The weakest score is the smallest absolute anchored score among all decoded positions of the arm, as recorded by the simulator. All figures are at the primary step. The means are not reproduced in Lean.

| Library | Gain | Correctly presented | Flipped | Omitted | Weakest anchored score |
|---|---:|---:|---:|---:|---:|
| Original | ¼ | +0.9795 | −0.9328 | +0.6166 | 0.112412 |
| Original | 1 | +0.8364 | +0.1079 | +0.7605 | 0.011083 |
| Original | 2 | +0.6848 | +0.5023 | +0.7463 | 0.213287 |
| Original | 4 | +0.6462 | +0.5183 | +0.7699 | 0.581491 |
| Original | 8 | +0.6465 | +0.5195 | +0.7708 | 0.836457 |
| Original | 16 | +0.6465 | +0.5195 | +0.7708 | 0.836470 |
| Second | ¼ | +0.9766 | −0.9761 | +0.4512 | 0.056425 |
| Second | 1 | +0.7633 | −0.0411 | +0.5984 | 0.003263 |
| Second | 2 | +0.5894 | +0.5551 | +0.4578 | 0.020227 |
| Second | 4 | +0.5721 | +0.6290 | +0.4532 | 0.520227 |
| Second | 8 | +0.5737 | +0.6348 | +0.4570 | 0.798031 |
| Second | 16 | +0.5737 | +0.6349 | +0.4571 | 0.800087 |
| Third | 2 | +0.6608 | +0.4114 | +0.6444 | 0.029375 |

Flipped bits sat near −1 at gain ¼. At gain 1 they were near zero on average, and from gain 2 they were on the correct side on average. To three decimal places the means did not change between gain 8 and gain 16, so those runs had nearly come to rest. The weakest score of any arm was 0.003263, about 3,000 times the dead band. No decoded symbol was unresolved. [Recorded score for that arm](longer-effective-time/second/gain-1/steps-80/weakest-score.txt)

### Observations made after the measurement

These points use the frozen runs after their results were known. They select nothing.

- **Where the misses went.** At gain 1 every missed cue was within two bits of its own target on the original library and within four bits on the second. At gains 4, 8 and 16 every cue of word 3 or word 4 decoded exactly as word 1, on both development libraries. On the third library at gain 2, six of the eight missed cues decoded exactly as word 1 or word 2.
- **Same cues as the hidden-bit readout.** The archived sixteen-run hidden-bit readout of the present design is exact on the same eight cues of each development library as one run at gain 2. The Lean scorer paired the two sets of files and found eight cues exact in both and none exact in only one. One run at gain 2 takes 6,400 steps per cue. Sixteen runs at gain ¼ take 12,800. [Hidden-bit readout](recall-with-queried-bit-hidden.md#results-at-t40)
- **Reading.** One run of the present design is not stuck. Read at about $t=160$ it corrected 22 and 17 of 32 flips and lost no correct bit. Read later it moved every cue toward one of the two complementary words. Equal training weights give that pair half of the memory. The two words outside the pair were not held, as corrupted cues or as clean words. More time alone did not reach the Hopfield reference of 9/16, 12/16 and 10/16. [Weight of the pair](recall-with-queried-bit-hidden.md#results-at-t40)

**Verification.** The control arm reproduced the archived one-run predictions byte for byte on both development libraries at both step sizes, for the cues and for the clean probes. Every symbol of every arm agreed between the two step sizes. That covers twelve arm and library pairs on the development libraries and the third-library run, with 320 symbols each. A separately written calculation applies each word's complex phase features and never forms the matrix. It reproduced all 7,040 symbols of the new arms, the 1,280 control symbols and every recorded weakest score. The Lean scorer reproduced the exact-word, coverage, flip and omitted-bit counts from the archived files. A separate tally reproduced them and supplied the retained-bit counts, the lost bits and the clean-probe words. One recorded weakest score differs between step sizes in its last printed digit: 0.020227 against 0.020226 for gain 2 on the second library.

The simulator's `--check` covers ET-02. It confirms that every arm's velocity is the control velocity times the gain ratio, that one step of every arm lands where one control step lands, and that the step counts match the frozen table. Two deliberate faults, an unshortened step and a perturbed gain, made these checks fail. The Lean file compiles with warnings treated as errors and contains no admitted proof. Its four statements depend only on the three standard axioms. The full collection of research checks passed at the simulator revision. These are development results. The third library was run once. The held-out benchmark and independent Gate 1 remain open. [Review gates](../verification/review-gates.md)

## Reproduce the runs

Build the [Lean simulator](../../scripts/experiments/first-trained-recall.lean) with the [native build commands](first-trained-recall.md#reproduce-the-measurement). The mode takes the control's steps per time unit, 20 or 40, and multiplies them by each arm's gain ratio. Each output folder is named after the arm and its steps per time unit, as in the archive. An optional last argument runs one arm, so the arms can run as separate processes.

```sh
lake lean scripts/experiments/gain-as-step-count.lean -- -DwarningAsError=true
"$run_dir/pilot" --check
for lib in docs/experiments/first-recall docs/experiments/queried-bit-recall/replication; do
  out="$run_dir/$(basename "$lib")"
  mkdir -p "$out"
  lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
  awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
  for base in 20 40; do
    "$run_dir/pilot" --compare-gains "$base" "$lib/words.txt" "$out/cues.tsv" "$out"
  done
  for arm in gain-1/steps-80 gain-2/steps-160 gain-4/steps-320 gain-8/steps-640 gain-16/steps-1280; do
    lean --run "$scorer" --compare-durations "$lib/schedule.tsv" \
      "$out/gain-quarter/steps-20/direct.tsv" "$out/$arm/direct.tsv"
    lean --run "$scorer" "$out/clean.tsv" "$out/$arm/direct-clean.tsv"
  done
done
```

The paired scorer labels its two inputs by training duration. Here the first input is the control and the second is the new arm. The confirmation run uses the selected arm only.

```sh
lib=docs/experiments/third-library
out="$run_dir/third"
mkdir -p "$out"
lean --run "$scorer" --export-cues "$lib/schedule.tsv" > "$out/cues.tsv"
awk '{printf "word-%d\t%s\t................\n", NR, $0}' "$lib/words.txt" > "$out/clean.tsv"
for base in 20 40; do
  "$run_dir/pilot" --compare-gains "$base" "$lib/words.txt" "$out/cues.tsv" "$out" gain-2
done
lean --run "$scorer" "$lib/schedule.tsv" "$out/gain-2/steps-160/direct.tsv"
lean --run "$scorer" "$out/clean.tsv" "$out/gain-2/steps-160/direct-clean.tsv"
```
