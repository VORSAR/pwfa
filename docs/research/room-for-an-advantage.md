# How much room does the recall test leave for an advantage?

On 2026-12-13 the owner asked for work on the yardstick: the test that decides whether PWFA has succeeded. The mission criterion asks for at least five percentage points more exact recall than a matched comparator. This note measures, in Lean, how much room the present test leaves for such an advantage and how that room changes when the test is made harder. It decides nothing. [Mission criterion](../decisions/ADR-100.md) · [Benchmark](../decisions/ADR-099.md) · [Comparator](../decisions/ADR-133.md)

**Outcome.** With these figures before the owner, the owner selected three flips and three omissions as the damage level that carries the criterion. [Decision](../decisions/ADR-134.md)

## The question

The comparator is a classical Hopfield network that works from the same stored pair memory as PWFA. Nearest-word lookup is shown beside it. Two things limit what any memory can show on this test.

- **A ceiling.** Some damaged cues fit more than one stored word. No method can recover those reliably, so no method can pass a certain score.
- **A floor that moves.** The comparator uses the same stored memory. A better storage rule lifts PWFA and the comparator together.

The room for an advantage is the ceiling minus the comparator. The mission criterion can be met only where that room is comfortably more than five points. [Storage rules](storage-rules-for-recall.md) · [Earlier references](learned-retrieval-at-time-zero.md#static-references-on-the-two-development-libraries)

## What is calculated

Every row is a static calculation on signed symbols with integer arithmetic. No oscillator is run.

- **Best possible.** A decoder that knows the stored words and the number of flipped bits, and answers with the first stored word that fits the cue. The next section argues that no method can score higher.
- **Nearest stored word.** The stored word with the fewest disagreements on the visible positions. A tie counts as a miss.
- **Hopfield network, present rule.** The pair memory PWFA stores today, with asynchronous sign updates in index order until nothing changes.
- **Hopfield network, decorrelating rule.** The same updates on the pair memory that removes what the stored words share.

The settings varied are the word length, the number of stored words, the amount of damage, and whether a library contains a word together with its mirror image, as every development library does.

## Why the best-possible row is a ceiling

Take one cue. Its hidden positions are the omitted bits. A stored word can have produced this cue only if it disagrees with the cue on exactly the stated number of visible positions, and then the flipped positions are exactly those disagreements. So each stored word that fits the cue produced it in exactly one way. When every target and every corruption is counted once, a cue that fits $k$ stored words therefore appears $k$ times, once for each of them. A method gives one answer for a cue, so it is right in at most one of those $k$ cases. Answering with the first stored word that fits is right in exactly one. Its score is the number of distinct cues divided by the number of cases, and no method exceeds it.

This is an argument and an exact count, and it is not a Lean theorem. The executable checks the count on a full enumeration: the hits of the best-possible decoder equal the number of distinct cues.

## Bounded internal review

On 2026-12-13, against `6b6bfe1`, the assistant, acting as internal reviewer, closed the following findings before the executable was written. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

- **YS-01, one thing varied.** Within a setting every decoder receives the same cues, so that a difference between rows belongs to the decoder.
- **YS-02, the ceiling.** State why the best-possible row bounds every method under the stated corruption rule, and check on a full enumeration that its hits equal the number of distinct cues. Say that the decoder is told the number of flips, which the benchmark fixes.
- **YS-03, anchoring.** A new executable can disagree silently with the earlier one. Require it to reproduce by full enumeration the three counts already recorded for the original library: 41,958 for nearest word, 27,105 for the present rule and 39,338 for the decorrelating rule, out of 43,680.
- **YS-04, exact arithmetic at larger sizes.** The decorrelating rule needs a matrix inverse for up to sixteen patterns. Work in integers with a fraction-free determinant, and check that the scaled matrix returns every stored pattern multiplied by the determinant. A library whose patterns are not independent has no decorrelating memory: count such libraries and report them.
- **YS-05, sampling.** Settings beyond four 16-bit words are too large to enumerate for many libraries. Sample them with a stated seed, number of libraries and number of cues per word, choose damaged positions uniformly without overlap, and label the figures as estimates.
- **YS-06, scope.** These are static calculations. They say what a test allows and nothing about what the oscillator achieves. The libraries are generated inside the executable. The fourth and fifth word sets and the held-out benchmark are not read.
- **YS-07, the generator.** The development libraries contain a word and its mirror image by construction, and the benchmark generator is undecided. Run every setting with and without a mirror pair and label both.
- **YS-08, the comparator's schedule.** The update order, the zero-field rule and the handling of ties follow the earlier references. The final comparator schedule is still open, so every Hopfield figure is a reference. [Comparator decision](../decisions/ADR-133.md)

This scope authorizes the static calculation and its controls. It authorizes no change to the benchmark, the comparator or the criterion.

## Results on the three development word sets

These figures are exact. Every target and every corruption is counted once. [Lean executable](../../scripts/experiments/recall-headroom.lean)

**The present test: four 16-bit words, two flips and two omissions, 43,680 cases per word set.**

| Row | Original | Second | Third |
|---|---:|---:|---:|
| Best possible | 98.37% | 99.59% | 99.04% |
| Nearest stored word | 96.06% | 99.18% | 97.94% |
| Hopfield network, present rule | 62.05% | 76.54% | 63.07% |
| Hopfield network, decorrelating rule | 90.06% | 94.86% | 92.94% |
| Room over the comparator, present rule | 36.31 points | 23.05 points | 35.97 points |
| Room over the comparator, decorrelating rule | 8.31 points | 4.73 points | 6.10 points |

**The same words under heavier damage.**

| Damage | Row | Original | Second | Third |
|---|---|---:|---:|---:|
| Three flips, three omissions | Best possible | 93.88% | 96.11% | 94.69% |
| | Nearest stored word | 83.40% | 89.83% | 86.20% |
| | Hopfield network, present rule | 58.00% | 64.98% | 56.52% |
| | Hopfield network, decorrelating rule | 74.81% | 75.12% | 75.21% |
| | Room over the comparator, decorrelating rule | 19.07 points | 20.99 points | 19.49 points |
| Four flips, four omissions | Best possible | 85.11% | 85.74% | 84.85% |
| | Nearest stored word | 56.72% | 57.96% | 55.93% |
| | Hopfield network, present rule | 52.21% | 53.23% | 50.08% |
| | Hopfield network, decorrelating rule | 45.73% | 41.83% | 43.00% |
| | Room over the comparator, decorrelating rule | 39.38 points | 43.91 points | 41.85 points |

The three-and-three rows count 640,640 cases per word set and the four-and-four rows 3,603,600.

## Results across harder settings

These figures are estimates from a sampled study: 100 libraries per setting and 50 damaged cues per stored word, with seed 20261213. The libraries are generated inside the executable. A difference of a point or two between settings carries no weight. [Raw output](room-for-an-advantage/sampled-study.txt)

Damage is written as flips plus omissions. Rates are exact words. Room is in percentage points over the Hopfield network on the named pair memory. "Left out" counts libraries whose stored patterns were not independent, for which the decorrelating memory does not exist.

**Libraries with a word and its mirror image, as in the development sets.**

| Bits | Stored words | Damage | Left out | Cases | Best possible | Nearest word | Hopfield, present rule | Hopfield, decorrelating rule | Room over present | Room over decorrelating |
|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 16 | 4 | 2+2 | 0 | 20000 | 99.31% | 98.47% | 70.75% | 93.34% | 28.56 | 5.97 |
| 16 | 4 | 3+3 | 0 | 20000 | 95.41% | 88.54% | 63.17% | 73.63% | 32.24 | 21.78 |
| 16 | 4 | 4+4 | 0 | 20000 | 85.99% | 57.57% | 51.63% | 40.37% | 34.36 | 45.62 |
| 16 | 8 | 2+2 | 0 | 40000 | 98.31% | 96.10% | 28.85% | 44.92% | 69.46 | 53.39 |
| 16 | 8 | 3+3 | 0 | 40000 | 88.77% | 72.34% | 25.04% | 20.82% | 63.73 | 67.95 |
| 16 | 8 | 4+4 | 0 | 40000 | 67.22% | 22.64% | 19.37% | 7.14% | 47.85 | 60.08 |
| 16 | 16 | 2+2 | 0 | 80000 | 96.17% | 91.07% | 9.05% | 1.44% | 87.13 | 94.74 |
| 16 | 16 | 3+3 | 1 | 79200 | 78.17% | 49.89% | 7.10% | 0.24% | 71.06 | 77.93 |
| 16 | 16 | 4+4 | 0 | 80000 | 45.21% | 3.86% | 4.23% | 0.06% | 40.98 | 45.15 |
| 32 | 4 | 4+4 | 0 | 20000 | 99.99% | 99.97% | 88.42% | 99.75% | 11.57 | 0.25 |
| 32 | 4 | 6+6 | 0 | 20000 | 99.63% | 98.87% | 78.27% | 93.19% | 21.36 | 6.44 |
| 32 | 4 | 8+8 | 0 | 20000 | 94.61% | 81.62% | 61.87% | 62.45% | 32.74 | 32.17 |
| 32 | 8 | 4+4 | 0 | 40000 | 99.96% | 99.94% | 41.19% | 93.12% | 58.78 | 6.85 |
| 32 | 8 | 6+6 | 0 | 40000 | 98.92% | 97.06% | 31.82% | 60.81% | 67.11 | 38.12 |
| 32 | 8 | 8+8 | 0 | 40000 | 86.47% | 58.78% | 25.57% | 21.26% | 60.91 | 65.22 |
| 32 | 16 | 4+4 | 0 | 80000 | 99.95% | 99.84% | 11.76% | 28.85% | 88.19 | 71.10 |
| 32 | 16 | 6+6 | 0 | 80000 | 97.51% | 93.11% | 11.42% | 6.43% | 86.10 | 91.08 |
| 32 | 16 | 8+8 | 0 | 80000 | 73.55% | 31.03% | 9.33% | 0.94% | 64.22 | 72.60 |

**Libraries of independent words, with no mirror pair.**

| Bits | Stored words | Damage | Left out | Cases | Best possible | Nearest word | Hopfield, present rule | Hopfield, decorrelating rule | Room over present | Room over decorrelating |
|---:|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 16 | 4 | 2+2 | 0 | 20000 | 99.08% | 97.72% | 65.56% | 82.90% | 33.53 | 16.18 |
| 16 | 4 | 3+3 | 0 | 20000 | 95.11% | 87.22% | 48.54% | 55.82% | 46.57 | 39.29 |
| 16 | 4 | 4+4 | 0 | 20000 | 83.01% | 52.33% | 23.34% | 25.56% | 59.67 | 57.45 |
| 16 | 8 | 2+2 | 0 | 40000 | 98.02% | 95.45% | 12.42% | 34.49% | 85.59 | 63.52 |
| 16 | 8 | 3+3 | 0 | 40000 | 88.55% | 71.75% | 8.00% | 13.95% | 80.56 | 74.60 |
| 16 | 8 | 4+4 | 0 | 40000 | 66.30% | 21.50% | 3.08% | 4.60% | 63.23 | 61.71 |
| 16 | 16 | 2+2 | 4 | 76800 | 95.93% | 90.74% | 2.28% | 0.00% | 93.65 | 95.93 |
| 16 | 16 | 3+3 | 4 | 76800 | 77.75% | 49.28% | 1.12% | 0.00% | 76.63 | 77.75 |
| 16 | 16 | 4+4 | 2 | 78400 | 44.91% | 3.92% | 0.85% | 0.00% | 44.06 | 44.91 |
| 32 | 4 | 4+4 | 0 | 20000 | 100.00% | 99.99% | 93.72% | 98.97% | 6.28 | 1.04 |
| 32 | 4 | 6+6 | 0 | 20000 | 99.35% | 98.40% | 78.30% | 85.61% | 21.05 | 13.75 |
| 32 | 4 | 8+8 | 0 | 20000 | 93.47% | 79.25% | 44.55% | 46.64% | 48.92 | 46.83 |
| 32 | 8 | 4+4 | 0 | 40000 | 99.99% | 99.96% | 37.89% | 88.54% | 62.10 | 11.45 |
| 32 | 8 | 6+6 | 0 | 40000 | 98.87% | 96.86% | 18.61% | 51.67% | 80.26 | 47.20 |
| 32 | 8 | 8+8 | 0 | 40000 | 85.17% | 56.61% | 5.96% | 16.05% | 79.21 | 69.13 |
| 32 | 16 | 4+4 | 0 | 80000 | 99.94% | 99.86% | 0.90% | 22.11% | 99.05 | 77.83 |
| 32 | 16 | 6+6 | 0 | 80000 | 97.48% | 93.14% | 0.37% | 4.02% | 97.12 | 93.47 |
| 32 | 16 | 8+8 | 0 | 80000 | 72.80% | 30.61% | 0.12% | 0.52% | 72.67 | 72.27 |

## Reading

- **The present test leaves little room once storage is good.** With the decorrelating rule the comparator reaches 90% to 95% on the development sets, and the ceiling is 98.4% to 99.6%. The room is 4.73 to 8.31 points there and 5.97 points in the sampled study. A five-point advantage with its confidence interval above zero would need nearly all of it.
- **The room exists today only because the present storage rule is poor.** Under the present rule the comparator leaves 23 to 36 points on the development sets.
- **Nearest-word lookup is close to the ceiling at light damage.** It is 0.41 to 2.31 points below on the development sets. Under heavier damage it falls well below, because the best-possible decoder is told how many bits were flipped.
- **Heavier damage opens room.** With three flips and three omissions on the same development sets, the room over the decorrelating comparator is 19.07 to 20.99 points, and the ceiling stays at 94% to 96%.
- **More stored words open more room.** With eight 16-bit words at the present damage the sampled room over the decorrelating comparator is 53.39 points. Both pair-memory networks recover fewer than half of the cues there.
- **A mirror pair makes the test easier for the comparator.** With four independent 16-bit words at the present damage the sampled room over the decorrelating comparator is 16.18 points, against 5.97 with a mirror pair.
- **Longer words alone close the room.** With four 32-bit words at the same share of damage the sampled room over the decorrelating comparator is 0.25 points with a mirror pair and 1.04 without.
- **Sixteen 16-bit words exceed what a pair memory holds.** Both networks recover fewer than one cue in ten.

Room is what a test allows. It is no forecast of what PWFA achieves.

## Limits

- These are static calculations on 16 or 32 signed symbols. No oscillator is run.
- The comparator's final update schedule, budget and tie handling are open, so each Hopfield figure is a reference. [Comparator decision](../decisions/ADR-133.md)
- The best-possible decoder is told the number of flips. A method without that knowledge can fall short of it.
- The sampled figures are estimates. No interval is given, and the spread between libraries was not recorded.
- Libraries with more than four words extend the development rule: one mirror pair and further distinct words. The benchmark generator is undecided. [Benchmark](../experiments/benchmarks.md)
- The 32-bit damage levels keep the same share of the word as the 16-bit ones. The rounding of ten per cent for 32 bits is undecided.
- Only two storage rules are shown. A pattern memory is no pair memory and has no matched Hopfield row here.

## Post-implementation check

On 2026-12-13 the assistant, acting as internal reviewer, checked the executable against the findings above. The check is internal and not independent.

- The file compiles with warnings treated as errors. It states no theorem. Its controls pass in the interpreter and in a native build, with the same output.
- **YS-01.** One function scores all four rows on each cue, so every row of a setting sees the same cues.
- **YS-02.** On the original library the best-possible decoder is right in 42,966 of 43,680 cases, and the cues of those cases number 42,966 when each distinct cue is counted once. No other row exceeds it.
- **YS-03.** The controls reproduce 41,958, 27,105 and 39,338 on the original library. Full enumeration of the second and third libraries reproduces the earlier executable's rows as well: 43,320, 33,431 and 41,434, and 42,780, 27,549 and 40,596.
- **YS-04.** At 32 bits with sixteen words the scaled matrix returns every stored pattern multiplied by the determinant. A set of dependent patterns is reported as having no decorrelating memory. The sampled study left out 11 of 3,600 libraries for that reason, all with sixteen 16-bit words.
- **YS-05.** The seed, the number of libraries and the cues per word are printed with the output. A control checks that sampled positions are distinct and in range.
- **YS-06 to YS-08.** The limits above state the scope, the generator and the open comparator schedule. The executable reads no frozen word set in the sampled study.

## Reproduce

```sh
headroom=scripts/experiments/recall-headroom.lean
lake env lean --run "$headroom" --check
run_dir=$(mktemp -d)
lake env lean -c "$run_dir/headroom.c" "$headroom"
lake env leanc -O3 -o "$run_dir/headroom" "$run_dir/headroom.c"
for lib in docs/experiments/first-recall docs/experiments/queried-bit-recall/replication docs/experiments/third-library; do
  for damage in 2 3 4; do "$run_dir/headroom" --enumerate "$lib/words.txt" "$damage"; done
done
"$run_dir/headroom" --grid 20261213 100 50
```

The sampled study takes several minutes in a native build.
