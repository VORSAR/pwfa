# A classical comparison with graded phases on the whole-field memory

The three-and-three test set each oscillator arm beside a classical method that updates one sign at a time, and noted that a network with graded values is an established alternative that had not been run. An outside review then reported that such a network does slightly better than the oscillator on the same memory. A calculation made outside Lean gave 43 of the 48 development cues, against 42 for the oscillator. This page fixes that comparison before it is run in Lean, so that any later decision about the comparator rests on a figure the repository reproduces. It authorizes a measurement. It selects nothing and leaves the comparator as decided. [Three-and-three test](three-and-three-storage-test.md) · [Outside review, as checked](../research/stored-fields-on-the-grid.md) · [Comparator](../decisions/ADR-133.md)

## Frozen protocol

**Method.** A classical network with one unit phase for each of the 128 sites, known in the literature as a phasor network. It starts at the encoded cue, as an oscillator run does. One update applies the memory to the cosine part and to the sine part of the field and gives every site the direction of the result, all sites at once. A site whose result is shorter than $10^{-12}$ keeps its phase. There is no time step, no gain and no structural coupling. [Source](../research/evidence-register.md)

**Memory.** The whole-field decorrelating memory of the arms `field-gain-1` and `field-gain-4`, formed by the same code and passing the same checks. [Decorrelating memory](one-run-recall-with-a-decorrelating-memory.md#frozen-protocol)

**Updates.** Forty, the number the outside review used. Four hundred are run beside them to show whether the answer had settled. The two are reported side by side and need not agree.

**Inputs.** The three development word sets. The primary cue lists have three flips and three omissions, sixteen cues per set. The lists with two flips and two omissions are reported beside them. The method receives the visible symbols only, exported by the project scorer. [Cue lists](three-and-three-cue-lists.md) · [Damage level](../decisions/ADR-134.md)

**Readout and endpoint.** The readout of the oscillator: the sign of each bit centre relative to the origin site, with the existing dead band. Exact words out of 16 scheduled cues per word set, with coverage, flips corrected, omitted bits recovered and clean words held. Unresolved answers count as misses. [Scoring rule](../decisions/ADR-122.md)

**Set beside.** The archived results of `field-gain-1` and `field-gain-4`, the Hopfield network on the decorrelating pair memory, and nearest-word lookup. None of them is rerun.

**Simulator.** The simulator at the commit that adds this page. Its controls must pass. Only 40 or 400 updates can be run.

## Bounded internal review

On 2026-12-14, against `9e1f2a6`, the assistant, acting as internal reviewer, closed the following findings before any run on a word set. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **GP-01, a result was already seen.** The count of 43 from outside Lean is known. Fix the method as that calculation and the outside review defined it, name the number of updates here, and change nothing after the run. If the Lean count differs, report it as it is.
- **GP-02, same memory and same cues.** Form the memory with the code of the oscillator arms and read the same cue files. Let the program accept no other number of updates.
- **GP-03, controls.** On the synthetic word set: no update leaves the cue as encoded, no number of updates moves a clean word or its mirror image, and a cue with one flip and one omission is restored. Two planted faults were tried. A wrong expected answer was caught. An update that never changed the cosine part was not caught by the first version of the control, which compared decoded signs only. The control now compares the settled field with the clean field at every site.
- **GP-04, settling.** The method settles on the stored field turned by a common angle, which the readout ignores, so the control compares phases relative to the origin site. On the synthetic cue the field is still 0.012 from the clean field after 40 updates and within $10^{-6}$ after 400. Forty updates are therefore a fixed budget and not a settled answer. Report 400 beside them.
- **GP-05, what may be claimed.** These are development cues, 16 per set, and the word sets took part in selecting the oscillator arms. The method is a comparison and not a design. If it matches the oscillator, the lead of the oscillator over sign updates belongs to graded phases and not to continuous time. Claim nothing about the mission criterion and change no comparator.
- **GP-06, the reserved word sets.** The fourth word set is used and the fifth is reserved. Neither is read.
- **GP-07, the source.** The entry for the method in the evidence register rests on a search summary. Say so there.

This scope authorizes one method at 40 and 400 updates on three word sets at two damage levels.

## Results

The runs used the simulator at `f97b542`, whose controls passed, with the protocol frozen at the same commit. Exact words out of 16 scheduled cues per word set. These are development results. The rows marked archived were measured earlier and are copied from their pages. [Predictions](graded-phase-comparison) · [Three-and-three test](three-and-three-storage-test.md#results) · [Decorrelating memory at two and two](one-run-recall-with-a-decorrelating-memory.md#results-on-the-development-libraries-at-t40)

**Three flips and three omissions.**

| Row | Original | Second | Third | Sum of 48 |
|---|---:|---:|---:|---:|
| Graded phases, 40 updates | 13 | 15 | 15 | 43 |
| Graded phases, 400 updates | 13 | 15 | 15 | 43 |
| Oscillator `field-gain-4`, archived | 12 | 16 | 14 | 42 |
| Oscillator `field-gain-1`, archived | 12 | 14 | 14 | 40 |
| Hopfield network, decorrelating pair memory, archived | 10 | 7 | 13 | 30 |
| Nearest stored word, archived | 14 | 15 | 13 | 42 |

**Two flips and two omissions.**

| Row | Original | Second | Third | Sum of 48 |
|---|---:|---:|---:|---:|
| Graded phases, 40 updates | 16 | 16 | 16 | 48 |
| Graded phases, 400 updates | 16 | 16 | 16 | 48 |
| Oscillator `field-gain-4`, archived | 16 | 15 | 15 | 46 |
| Oscillator `field-gain-1`, archived | 15 | 15 | 15 | 45 |
| Sign updates, decorrelating pair memory, archived | 14 | 12 | 15 | 41 |
| Nearest stored word, archived | 16 | 16 | 16 | 48 |

| Graded phases, either number of updates | Flips corrected | Omitted bits recovered | Clean words held, of 4 per set |
|---|---|---|---|
| Three flips and three omissions, of 48 per set | 42, 45, 45 | 44, 46, 47 | 4, 4, 4 |
| Two flips and two omissions, of 32 per set | 32, 32, 32 | 32, 32, 32 | 4, 4, 4 |

Coverage was 16/16 in every run. Forty and 400 updates gave the same symbol at every position of every cue and clean probe. On the cues with three flips and three omissions the method gave the same word as `field-gain-4` on 15 of 16 cues in each word set.

**What the figures show.**

- **The count from outside Lean is reproduced.** The method recovers 43 of the 48 cues with three flips and three omissions.
- **A classical network with graded phases does as well as the oscillator on the same memory.** It recovers 43 against 42 and 40 at three and three, and 48 against 46 and 45 at two and two. It needs no time step, no gain and no structural coupling.
- **The lead over sign updates belongs to graded phases.** Sign updates on the same pair memory recover 30 and 41. The oscillator and the graded-phase network both pass them, by about the same amount. Continuous time and the field are therefore not what earns the lead.
- **The answer had settled.** Four hundred updates change no symbol.

**What they do not show.**

- **Not that the classical method is better.** One cue of 48 at three and three and two or three at two and two carry little weight on development cues.
- **Nothing about the mission criterion, and no change of comparator.** The comparator stays as decided until the owner decides otherwise. [Comparator](../decisions/ADR-133.md) · [Mission criterion](../decisions/ADR-100.md)
- **Nothing about other memories.** Pattern competition and the present memory were not run with this method.

## Post-run check

On 2026-12-14 the assistant, acting as internal reviewer, checked the run against the protocol.

- **Scope.** One method, 40 and 400 updates, three word sets, two damage levels. Nothing else was run, and the reserved word sets were not read.
- **Counts.** Every count above was produced by the project scorer, and again by the scorer from the archived files.
- **Archive.** The archived files equal the run output byte for byte.
- **Deviation.** None. The protocol said the two numbers of updates need not agree. They agreed on every symbol.

## Reproduce

```sh
run_dir=$(mktemp -d)
sim=scripts/experiments/first-trained-recall.lean
scorer=scripts/experiments/recall-scoring.lean
lake env lean --run "$sim" --check
for pair in original:docs/experiments/first-recall second:docs/experiments/queried-bit-recall/replication \
    third:docs/experiments/third-library; do
  name=${pair%%:*}; words=${pair#*:}/words.txt
  for level in three-and-three:docs/experiments/three-and-three-cues/$name/schedule.tsv \
      two-and-two:${pair#*:}/schedule.tsv; do
    schedule=${level#*:}; out="$run_dir/${level%%:*}/$name"; mkdir -p "$out"
    lake env lean --run "$scorer" --export-cues "$schedule" > "$out/cues.tsv"
    for updates in 40 400; do
      lake env lean --run "$sim" --phase-iteration "$updates" "$words" "$out/cues.tsv" "$out/updates-$updates"
      lake env lean --run "$scorer" "$schedule" "$out/updates-$updates/direct.tsv"
    done
  done
done
diff -r -x cues.tsv "$run_dir" docs/experiments/graded-phase-comparison
```
