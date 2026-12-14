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

Exact words out of 16 scheduled cues per word set, from one run, at three flips and three omissions. These are development results on 48 cues. [Archived predictions](three-and-three-storage-test)

| Row | Original | Second | Third | Sum of 48 |
|---|---:|---:|---:|---:|
| `field-gain-1` | 12 | 14 | 14 | 40 |
| `field-gain-4` | 12 | 16 | 14 | 42 |
| Matched comparison: Hopfield network, decorrelating pair memory | 10 | 7 | 13 | 30 |
| `power-5-gain-1` | 13 | 15 | 15 | 43 |
| `power-5-gain-4` | 15 | 15 | 15 | 45 |
| Matched comparison: dense associative memory, power 5 | 13 | 11 | 15 | 39 |
| `gain-1`, present memory | 3 | 5 | 3 | 11 |
| `gain-4`, present memory | 8 | 8 | 8 | 24 |
| Hopfield network, present pair memory | 9 | 9 | 9 | 27 |
| Nearest stored word | 14 | 15 | 13 | 42 |

| Arm | Flips corrected, of 48 per set | Omitted bits recovered, of 48 per set | Clean words held, of 4 per set |
|---|---|---|---|
| `field-gain-1` | 39, 46, 42 | 41, 47, 46 | 4, 4, 4 |
| `field-gain-4` | 39, 48, 42 | 41, 48, 46 | 4, 4, 4 |
| `power-5-gain-1` | 42, 45, 45 | 47, 48, 47 | 4, 4, 4 |
| `power-5-gain-4` | 46, 45, 45 | 47, 48, 47 | 4, 4, 4 |
| `gain-1` | 25, 22, 22 | 45, 37, 47 | 4, 4, 3 |
| `gain-4` | 39, 32, 37 | 41, 35, 43 | 2, 2, 2 |

Coverage was 16/16 in every run. Every symbol of every arm and control agreed between the two step sizes.

**What the figures show.**

- *Note added 2026-12-14.* The lead of the oscillator arms over their matched comparison methods is no evidence of an advantage of the dynamics. A discrete iteration on the same whole-field memory recovers 43 of these 48 cues, one more than the oscillator. The count was first calculated outside Lean and has since been reproduced by the simulator under a protocol frozen beforehand. [Graded-phase comparison](graded-phase-comparison.md) · [Stored fields on the grid](../research/stored-fields-on-the-grid.md)
- **Both rules keep working at the heavier damage.** The four arms recover 40 to 45 of 48 cues and hold every clean word. The present memory recovers 11 at gain 1 and 24 at gain 4, and loses clean words at gain 4.
- **The oscillator is ahead of its matched classical comparison on these cues.** The decorrelating memory recovers 40 and 42 cues where sign updates on the same pair memory recover 30. Pattern competition recovers 43 and 45 where the dense associative memory recovers 39. This is the first test in which an oscillator arm scores above its matched comparison. With the present memory the oscillator stays below its comparison, 11 and 24 against 27.
- **Three of the four arms reach or pass nearest-word lookup,** which recovers 42.

**What they do not show.**

- **Not an advantage in the sense of the criterion.** Forty-eight cues are a small sample, and these word sets took part in selecting the arms. The criterion needs unseen libraries and a statistical protocol. [Mission criterion](../decisions/ADR-100.md)
- **The matched comparison drew unluckily.** Over every three-and-three corruption of these words the Hopfield network on the decorrelating memory recovers 74.81%, 75.12% and 75.21%, which is about 36 of 48. On these cues it recovered 30, with 7 of 16 on the second set. The arms' 40 and 42 would still be ahead of 36, and this sample cannot settle by how much. [Room study](../research/room-for-an-advantage.md#results-on-the-three-development-word-sets)
- **The comparison method may be too weak.** It updates one sign at a time, in index order. A network with graded values is an established classical alternative and may behave much as the oscillator does. It has not been run. The comparator's final schedule is open. [Comparator](../decisions/ADR-133.md)
- **No statement about the wave field.** Structural strength was zero throughout.

**What would settle it.** A large random sample of three-and-three cues for the oscillator, set against the exact static rates. A graded-value classical network on the same memory. Then unseen word sets.

## Post-run check

On 2026-12-14 the assistant, acting as internal reviewer, checked the runs against the findings above. The check is internal and not independent.

- **TS-01.** The four arms and two controls named above ran, and nothing else. All are reported.
- **TS-02.** Every run used the cues exported by the project scorer from the frozen lists.
- **TS-03.** The static references were committed with the protocol at `f328a7f`, before any run.
- **TS-04.** The two step sizes give identical files for every arm and control on every word set, 18 pairs in all.
- **TS-05.** The simulator was built from `f328a7f` in a private directory. Its controls passed, and it regenerated `field-gain-1` and `power-5-gain-1` on the original word set at two flips and two omissions, identical to their archives.
- **One false start.** A first launch stopped before any run began, because the launcher's command line was too long. It produced no output. The second launch ran all 36 runs.
- **TS-06 and TS-07.** The limits are stated above. The fourth and fifth word sets were not read.

## Reproduce

```sh
run_dir=$(mktemp -d)
lean -c "$run_dir/sim.c" scripts/experiments/first-trained-recall.lean
leanc -O3 -o "$run_dir/sim" "$run_dir/sim.c"
"$run_dir/sim" --check
scorer=scripts/experiments/recall-scoring.lean
for pair in original:docs/experiments/first-recall second:docs/experiments/queried-bit-recall/replication \
    third:docs/experiments/third-library; do
  name=${pair%%:*}; words=${pair#*:}/words.txt
  schedule=docs/experiments/three-and-three-cues/$name/schedule.tsv; out="$run_dir/$name"; mkdir -p "$out"
  lean --run "$scorer" --export-cues "$schedule" > "$out/cues.tsv"
  for spec in field-gain-1:80 field-gain-1:160 field-gain-4:320 field-gain-4:640; do
    "$run_dir/sim" --stored-memory "${spec%%:*}" "${spec#*:}" "$words" "$out/cues.tsv" "$out/${spec%%:*}/steps-${spec#*:}"
  done
  for spec in power-5-gain-1:80 power-5-gain-1:160 power-5-gain-4:320 power-5-gain-4:640; do
    "$run_dir/sim" --competing-patterns "${spec%%:*}" "${spec#*:}" "$words" "$out/cues.tsv" "$out/${spec%%:*}/steps-${spec#*:}"
  done
  for base in 20 40; do for arm in gain-1 gain-4; do
    "$run_dir/sim" --compare-gains "$base" "$words" "$out/cues.tsv" "$out" "$arm"
  done; done
  for arm in gain-1:80 gain-4:320 field-gain-1:80 field-gain-4:320 power-5-gain-1:80 power-5-gain-4:320; do
    lean --run "$scorer" "$schedule" "$out/${arm%%:*}/steps-${arm#*:}/direct.tsv"
  done
  lean --run scripts/experiments/memory-rule-reference.lean --roster "$words" "$schedule"
  lean --run scripts/experiments/competing-pattern-reference.lean --roster "$words" "$schedule"
  diff -r -x cues.tsv "$out" "docs/experiments/three-and-three-storage-test/$name"
done
```
