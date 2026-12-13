# Adversarial review of the memory-solution workstream

**Status:** complete for the pinned revision, with the limits listed under "Not checked". Internal, role-separated review. It is not independent Gate 1 and no outside reviewer checked the work. It decides nothing about adoption. [Review rules](https://github.com/VORSAR/pwfa/blob/main/docs/verification/memory-solution-review-rules.md) · [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md) · [Vision statement](../vision/vision-statement.md)

- **Reviewer:** the assistant, acting as internal reviewer.
- **Date:** 2026-12-13.
- **Revision reviewed:** branch `research/memory-solution` pinned at `43c7586096ea5d2c1a0be6932e8e7f18a511d0c8`. When the review began the branch head was that same commit. Later commits, if any, are outside this review.
- **Review branch:** `review/memory-solution`, created at the pinned revision. This review changed nothing the workstream wrote. It adds this page and the files under `docs/verification/memory-solution-review/`.
- **Material reviewed:** [charter](../research/memory-solution-mission.md) · [log, ledger and findings](../research/memory-solution.md) · [block-rotation file](../../scripts/experiments/block-rotation-energy.lean) · [well file](../../scripts/experiments/match-weighted-well.lean) · [grid executable](../../scripts/experiments/match-weighted-recall.lean) · the two scouting sources under `scripts/scouting/` · the archive under `docs/experiments/memory-solution/`.
- **Toolchain:** Lean 4.35.0 and the pinned mathlib, with the build cache shared from the owner's checkout. Nothing in the toolchain or manifest files was touched.

## Resume here

The first review and the second look are both written up. Nothing is half-done.

- First review: revision `43c7586`. Everything named as run was run from a private temporary directory and compared from there. The outputs kept on record are under `memory-solution-review/`.
- Second look: revision `f563e31`, remedies only, in the section "Second look" at the end of this page. Thirteen of the fourteen findings are closed and RV-06 is closed in part. Two new findings are open, RV-15 and RV-16. The three verdicts do not change.
- Next, if the workstream answers again: check the one missing qualifier of RV-06 and the three statements of RV-15, and record closure in the same section.
- Closure: revision `69e8e0e`, in the entry that follows "Second look". RV-06, RV-15 and RV-16 are closed. All sixteen findings are closed and nothing remains open. This line supersedes the two above it.
- No run was still going when this page was last committed.

## Verdict

The rules ask for three things. [Review rules](https://github.com/VORSAR/pwfa/blob/main/docs/verification/memory-solution-review-rules.md)

### 1. Each claim of the ledger

| Claim | Verdict | Reason in one line |
|---|---|---|
| C-01 | Confirmed | `energy_interpolates` and `energy_rotate` say exactly this, build clean, and rest on the three standard foundations only. |
| C-02 | Confirmed | `word_equilibrium` and `word_path`. The path half is proved for symmetric couplings; the sentence does not say so (RV-10). |
| C-03 | Confirmed in a narrower form | True for two words that are neither equal nor mirror images. For a word and its mirror image the statement holds without content, and such a pair can both be strict minima up to rotation (RV-01). |
| C-04 | Confirmed | As a statement about the energy along one path. The note's retellings as motion go beyond it (RV-02). |
| C-05 | Confirmed | `ising_of_fixed`, `fixed_words_flat`. The project's decorrelating matrix meets the hypothesis with its diagonal kept. |
| C-06 | Confirmed | The `#guard` lines pass, and a separate count gives the same twelve scores. The complementary pair is also lowest among all 65,536 words on each set. |
| C-07 | Confirmed in a narrower form | Every scouting cell of S-1 to S-5 reran to the same count. One sentence of S-5 holds only against the present design at gain 4 (RV-07). |
| C-08 | Confirmed | `two_word_bound`, `match_bound`. |
| C-09 | Confirmed | `well`, `well_energy`, `full_power_is_word`. Conditional on an inequality that no theorem establishes for any word set. |
| C-10 | Confirmed | `trapped`. Conditional, and it concludes only that the match stays above a level (RV-03). |
| C-11 | Confirmed | All 160 archived run files regenerate byte for byte, the scorer recount equals the table of L8, and the two step sizes agree. The figures do not carry to other word sets (RV-05). |
| C-12 | Confirmed | 28 files in 14 cases are identical. The project simulator, rebuilt from source and run at gains ¼, 1 and 4 on the three sets, reproduces its own archive on 24 files and equals the workstream's sharpness 0 files on all 36. |
| C-13 | Confirmed | For the 48 cues it names. Beyond them the three methods differ (RV-06). |
| C-14 | Confirmed | As a floating-point calculation. The printed table reran identically and a separate recomputation gives the same well edges. |
| C-15 | Confirmed in a narrower form | The counts 2, 4 and 0 reproduce. They show that the shoulder sites matter, not the sites that carry no bit (RV-04). The sentence on structural coupling is confirmed. |
| C-16 | Confirmed | The section of the cited paper says what the note reports. One other source row claims more than the part read (RV-08). |
| C-17 | Confirmed in a narrower form | It is a conjecture and stays one. Nothing proves it. This review found no step at which it fails (RV-12). |
| C-18 | Confirmed in a narrower form | No texture run comes near four words. "Does not improve recall" is not true at equal gain, and the source holds a second texture family that the note does not report (RV-07). |

No claim of the ledger was found wrong, and none failed to reproduce. One sentence of the findings that rests on C-15 is wrong (RV-04).

### 2. The candidate on truth

**Stands in part.** Every figure and every theorem reproduces. What does not stand is the reading around them:

- The 48 of 48 is specific to the three development word sets. On ten fresh word sets from the project's own generator the same arm recalls 144 of 160 cues and as few as 9 of 16, while nearest-word lookup and the static update of the same memory recall 160 of 160 (RV-05).
- The mathematical reason offered concerns a different system from the one measured, is conditional on an unproved property and on a floating-point evaluation, and does not conclude recall. On the first fresh set the symbol-level calculation reports a well around every stored word while the grid run loses seven of eight cues of two words (RV-03).
- The sentence that the sites carrying no bit matter to the run is wrong (RV-04).
- "No two words can both be firm resting states" needs the exception for mirror images and the restriction to abstract symbols (RV-01), and the theorem describes energies, not motion (RV-02).

### 3. Its place against the mission

**Lookup in disguise.** This is the first of the four descriptions and it applies: retrieval consults the stored words. The note reaches the same placement. This review reached it from the code and from its own runs:

- At every step the executable projects the state on each stored word's own encoded field, weights the four words by how well each matches, and pulls toward the weighted words (`Episode`, `episode`, `velocity`). An `Episode` is the cosine and sine of the prepared field of one word, and the control named "encoding" in the same file shows that such a field decodes to the word.
- On all 43,680 corruptions of each development set, the static form of the candidate at sharpness 10.8 and above returns the stored word or mirror image with the largest absolute overlap on the visible positions, on every one of the 127,284 cues where that word is unique.
- On 1,800 sampled cues the grid run returns that same word on 1,756 of the 1,759 cues where it is unique.

The second description, a known method in oscillator form, also applies: the energy is a log-sum-exp over stored patterns, as in the cited paper, with a quadratic match. It is reported here because the rules ask for the first that applies. The third and fourth descriptions do not arise. For the record, the spatial coupling is switched off in the headline arm, never raises a count when switched on, and removing the 80 sites that carry no bit changes no answer.

**Learned or computed outside.** Each word's statistic is formed from that word alone with the accepted held-word statistic. Nothing is computed from all words at once. Two qualifications: the executable evaluates the closed form of the statistic directly and runs no learning dynamics, as the project simulator also does for held words; and the candidate keeps four statistics apart where the accepted design keeps one merged memory. Keeping them apart is done by the program. No dynamics allocates a store to a word.

**Advantage.** None is shown. Against nearest-word lookup: equal on the 48 cues, and five points are ruled out on these sets, because lookup leaves 3.94, 0.82 and 2.06 points under this corruption rule. Against the static update of its own memory: equal on the 48 cues, and worse on the reviewer's sampled cues (1,783 against 1,786 of 1,800) and on the fresh sets (144 against 160 of 160), at 3,200 integration steps per cue against none. Against the Hopfield network on the present pair memory: 48 against 31 of 48, but that comparison is not matched, because the candidate reads four separate stores and the comparator of ADR-133 is defined on the one merged pair summary. These are development figures and no benchmark result. [Comparator](../decisions/ADR-133.md) · [Mission criterion](../decisions/ADR-100.md)

## Findings

Severity is one of: blocks the claim, narrows the claim, record only. Each finding names the claim it touches and the command that shows it. Commands run from the repository root. `$run_dir` is a private temporary directory; "Reproduce this review" at the end says how the binaries in it were built.

| ID | Severity | Touches | Finding |
|---|---|---|---|
| RV-01 | Narrows the claim | C-03; findings 1 and 5; owner question 2 | "No two words" must exclude mirror images, and must say "on abstract symbols". |
| RV-02 | Narrows the claim | C-04 as retold in findings 1, 2 and 5, L6 and owner question 2 | The theorems describe the energy along one path. They prove nothing about motion, and nothing about what a barrier needs. |
| RV-03 | Narrows the claim | C-09, C-10, C-14 as retold in finding 3; the statement that the candidate meets point 2 of the charter | The trapping statement does not conclude recall, and nothing links the symbol-level well to the grid run. |
| RV-04 | Blocks the claim | The sentence "The sites that carry no bit matter to the run" in finding 4, objection 2 and the M-03 row; narrows C-15 | With the 80 sites that carry no bit removed, the headline arm still decodes 16, 16 and 16. |
| RV-05 | Narrows the claim | The nomination in finding 3 and the stop statement; reading of C-11 | On ten fresh word sets the headline arm recalls 144 of 160 cues, and 9 of 16 on one set. |
| RV-06 | Narrows the claim | C-13 as retold in finding 3; question 1 | Beyond the 48 cues the run, the static update and the lookup row differ. The candidate also returns words that were never stored. |
| RV-07 | Narrows the claim | C-18; S-5 in C-07; the T-05 answer | The texture source holds a second family and a mode without background rows that the note does not report. One sentence of S-5 holds only against gain 4. |
| RV-08 | Narrows the claim | The row for Krotov and Hopfield in L9 | The statement attributed to the abstract is not in the abstract. |
| RV-09 | Record only | C-01; L9 | The necessary condition that C-01 implies is Lemma 2.1 of a source the note cites, one page after the pages it read. |
| RV-10 | Record only | C-02, C-05 | The sentences omit "symmetric" where the Lean statements require it. |
| RV-11 | Record only | Review entry MW-04 | It names `full_match_is_word`. The theorem is `full_power_is_word`. |
| RV-12 | Record only | C-17 | Still a conjecture. No step of any traced run lowers the logarithm of `partition` by more than `5.5e-13`. |
| RV-13 | Record only | C-11 | Of the 48 answers, 45 are not yet right at time 10 and three are not yet right at time 20. |
| RV-14 | Record only | Cost in the M-06 row | The executable stores 1,024 numbers, which are the four encoded words. "Four site-by-site statistics" is 65,536. |

### RV-01. "No two words" must exclude mirror images

`not_both_isolated` has no hypothesis that the two words differ or that they are not mirror images. For a word and its mirror image the block that turns is every oscillator, the turn is a common rotation, and the energy is constant along it for every coupling, symmetric or not. The statement then holds with equality and excludes nothing. The note's own review entry BR-05 asked for this to be said in the note. The ledger row C-03 says "any two words", finding 5 says "two or more words", and owner question 2 says "no two words can both be firm resting states". A word and its mirror image can both be firm: with two oscillators that repel each other, `(1, -1)` and `(-1, 1)` both have the lowest energy, and every state of that energy is the word up to a common rotation. Every development set contains such a pair, and it is the pair that the present design recalls. [Lean check](memory-solution-review/mirror-words.lean)

```sh
lake env lean -DwarningAsError=true docs/verification/memory-solution-review/mirror-words.lean
```

The same sentences also drop "on abstract symbols" where they speak to the owner. On the grid a prepared word is no equilibrium, a half turn of a word's sites is not another word's prepared field, and no statement about two words is proved. The note says so in finding 5 and in objection 8, and not in question 2.

**What would close it:** state C-03 for two words that are neither equal nor mirror images, and put both qualifiers into owner question 2.

### RV-02. Energy along a path is not motion, and "needs" is not proved

Finding 1 and L6 say that of two words "the higher one slides toward the lower from the first instant". Finding 5 says "Proved direction of slide on symbols". The file proves that the energy is lower at every partial turn (`higher_word_descends`). It also proves that a word has zero velocity (`word_equilibrium`), so on symbols a word that is held exactly does not move at any instant. No theorem in the file relates the velocity to the energy, and none follows a trajectory. The ledger row C-04 is worded correctly and says that it does not show where the flow goes.

Finding 2 is headed "What a barrier needs" and names two routes. The Lean files show that a symmetric pairwise first-harmonic coupling with no lag gives no barrier. They do not show that the two named routes are the only ones, and L2 introduces them as a pencil result about what would create a barrier. Owner question 2 turns this into "one of the fixed choices has to change".

The archived grid runs agree with the picture: at sharpness 0 and gain 4 the clean probes of the two other words and all eight of their damaged cues end on a word of the complementary pair, on all three sets. That is a measurement and no proof.

```sh
grep -n "theorem word_equilibrium" -A 3 scripts/experiments/block-rotation-energy.lean
for set in original second third; do cat docs/experiments/memory-solution/$set/sharpness-0-gain-4/steps-320/direct-clean.tsv; done
```

**What would close it:** word findings 1, 2 and 5 and question 2 as statements about the energy, or prove the link to the velocity and a stability statement.

### RV-03. The theorem does not reach recall, and nothing links it to the grid

Finding 3 says "The damage this certifies is at most two flips". `trapped` concludes that the match with the target stays above a level `x₀`. It does not conclude that the state reaches the word, that it converges, or that the readout is right. A state that sits two bits away from the word has match 0.5625 with it and decodes to a different word. `well` says the stored word has the largest `partition` in the region; it does not exclude other resting states inside the region. In addition `trapped` assumes C-17, which is unproved, and its start condition is evaluated in floating point. The note states the last two points. It does not state the first.

The resume section says the candidate "meets points 1 to 3". Point 2 of the charter asks for a theorem saying when a stored word is a stable resting state and how much damage it tolerates. What exists is a conditional statement about the energy of sixteen abstract symbols. The measured system is the 128-site grid, where the match is taken over 48 weighted sites and divided by the squared site count. The note says that no link is proved. This review found that the link also fails in practice. For the first fresh word set of RV-05 the symbol-level calculation at sharpness 10.8 reports a well around every stored word starting at match 0.110, 0.110, 0.152 and 0.217, all below the 0.39 of a benchmark cue. The grid run at the corresponding sharpness 100 sends seven of the eight cues of the two non-pair words to a pair word, at both step sizes and at gain 4.

This review also confirmed the note's statement that trapping never covers two flips with two omissions: on a grid of sharpness values from 0.5 to 1000 in steps of 0.5 the start condition fails for every stored word of the three sets. [Recomputation](memory-solution-review/logs/well-recomputed-independently.txt)

```sh
"$run_dir/mwr" --well 10.8 docs/verification/memory-solution-review/fresh-sets/set-1/words.txt
"$run_dir/scorer" docs/verification/memory-solution-review/fresh-sets/set-1/schedule.tsv docs/verification/memory-solution-review/fresh-sets/set-1/sharpness-100-gain-1-steps-80/direct.tsv
```

**What would close it:** say that trapping certifies only that the match stays above a level, and say that point 2 is met on abstract symbols only and conditionally.

### RV-04. The sites that carry no bit do not matter to the run

Finding 4 says "The sites that carry no bit matter to the run (C-15)". Objection 2 says "The sites that carry no bit do matter: without them the count falls to 2, 4 and 0". The M-03 row says "Non-bit sites removed: 2, 4, 0". The arm behind these sentences holds 112 sites still. Of these, 80 carry no bit and 32 are shoulder sites, which carry a bit at about 0.90 of full weight. The arm also divides the score by the squared count of all 128 sites while summing over 16, so its effective sharpness is lower by a factor of 6.91 and its pull by a factor of 2.63.

This review separated the two groups with a small patch to a copy of the executable. [Patch](memory-solution-review/site-sets-and-trace.patch) · [Predictions](memory-solution-review/site-sets/original/bits-s100-g1/direct.tsv)

| Sites that take part | Sharpness, gain | Original | Second | Third | Clean held |
|---|---|---:|---:|---:|---|
| All 128 (the headline arm) | 100, 1 | 16 | 16 | 16 | 4, 4, 4 |
| The 48 that carry a bit; the 80 that carry none removed | 100, 1 | 16 | 16 | 16 | 4, 4, 4 |
| The same | 100, 4 | 16 | 16 | 16 | 4, 4, 4 |
| The 16 centres and the 80 that carry no bit; the 32 shoulders removed | 100, 1 | 2 | 4 | 0 | 4, 4, 4 |
| The 16 centres alone (the workstream's arm) | 100, 1 | 2 | 4 | 0 | 4, 4, 4 |
| The 16 centres alone, sharpness matched | 691, 1 | 4 | 7 | 3 | 4, 4, 4 |
| The 16 centres alone, sharpness matched, gain 4 | 691, 4 | 11 | 12 | 10 | 4, 4, 4 |
| The 16 centres and the 80 that carry no bit, sharpness matched, gain 4 | 691, 4 | 11 | 12 | 10 | 4, 4, 4 |

Removing the sites that carry no bit changes no answer, at the primary step and at half the step. Adding them back to the centres changes no count either. The fall to 2, 4 and 0 comes from removing the shoulders. With the sharpness matched, the centres alone still fall short of the full arm, so the shoulders do more than rescale the sharpness; the note's conjecture about a wrong bit starting on an equilibrium is consistent with this and remains unproved.

```sh
cp scripts/experiments/match-weighted-recall.lean "$run_dir/variant/match-weighted-recall-review.lean"
patch "$run_dir/variant/match-weighted-recall-review.lean" docs/verification/memory-solution-review/site-sets-and-trace.patch
lake env lean --root="$run_dir/variant" -c "$run_dir/variant/v.c" "$run_dir/variant/match-weighted-recall-review.lean"
lake env leanc -O2 -o "$run_dir/variant/v" "$run_dir/variant/v.c"
"$run_dir/variant/v" --sites
"$run_dir/variant/v" --run 100 1 80 bits docs/experiments/first-recall/words.txt "$run_dir/original.tsv" "$run_dir/out-bits"
"$run_dir/scorer" docs/experiments/first-recall/schedule.tsv "$run_dir/out-bits/direct.tsv"
```

**What would close it:** withdraw the three sentences, and describe the centres arm as removing the shoulders and lowering the effective sharpness.

### RV-05. The 48 of 48 does not carry to other word sets

The review rules ask whether these particular words explain a result. Ten word sets were drawn with the project's generator at new seeds, each with 16 cues of two flips and two omissions, and the headline arm was run on them unchanged. [Seeds](memory-solution-review/fresh-sets/seeds.txt) · [Table](memory-solution-review/logs/fresh-sets-table.tsv)

| Arm | Exact words on the ten sets | Sum of 160 |
|---|---|---:|
| Sharpness 100, gain 1, primary step (the headline arm) | 9, 16, 14, 16, 12, 16, 15, 16, 14, 16 | 144 |
| The same at half the step | 9, 16, 14, 16, 12, 16, 15, 16, 14, 16 | 144 |
| Sharpness 100, gain 4 | 9, 16, 14, 16, 14, 16, 16, 16, 14, 16 | 147 |
| Sharpness 200, gain 1 | 15, 16, 16, 16, 9, 14, 16, 15, 15, 16 | 148 |
| Sharpness 0 (the present design), gain 1 | 9, 8, 7, 4, 3, 8, 8, 8, 9, 5 | 69 |
| Sharpness 0, gain 4 | 8, 8, 8, 8, 7, 8, 8, 8, 8, 8 | 79 |
| Static update of the same memory, sharpness 10.8 | 16 on every set | 160 |
| Nearest stored word | 16 on every set | 160 |
| Hopfield network on the present pair memory | 10, 15, 12, 11, 10, 13, 15, 11, 11, 11 | 119 |

All clean words were held in every match-weighted arm. The improvement over the present design remains in total. Full recall does not: five of ten sets have misses at the headline setting, no one sharpness tried recalls every set, and more time does not repair the first set. On the first set seven of the eight cues of the two non-pair words end on a pair word, which is the failure of the present design. One of them reads as the correct word at time 20 and as the pair word at time 40. On every fresh set the static calculation and plain lookup are right on all 16 cues, so here the run does worse than the calculation it is compared with.

```sh
python3 scripts/generate-recall-library.py 880001 880002 "$run_dir/fresh/set-1"
"$run_dir/scorer" --export-cues "$run_dir/fresh/set-1/schedule.tsv" > "$run_dir/fresh/set-1/cues.tsv"
"$run_dir/mwr" --run 100 1 80 all "$run_dir/fresh/set-1/words.txt" "$run_dir/fresh/set-1/cues.tsv" "$run_dir/fresh/set-1/out"
"$run_dir/scorer" "$run_dir/fresh/set-1/schedule.tsv" "$run_dir/fresh/set-1/out/direct.tsv"
```

The ledger row C-11 claims the three development sets only and says it shows nothing about unseen words, so the row stands. What narrows is the nomination: point 1 of the charter is met on the three sets it names and on their 48 scheduled cues, and this review has evidence that it would not be met in general. These ten sets are the reviewer's development material. They are no benchmark and no held-out confirmation.

### RV-06. Beyond the 48 cues the methods differ, and the candidate returns words that were never stored

Finding 3 and question 1 say that the run, the static update and nearest-word lookup "all give the same answers" and "plain lookup gets the same 48 answers". That is true of the 48 cues. C-13 says no enumeration was run. This review ran it for the static form with the workstream's own `--static` mode, on every cue with two flips and two omissions. [Tool](memory-solution-review/all-corruptions.py) · [Log](memory-solution-review/logs/static-update-on-all-corruptions.txt)

| Of 43,680 cues per set | Original | Second | Third |
|---|---:|---:|---:|
| Nearest-word row of the project, exact (a tie counts as a miss) | 41,958 | 43,320 | 42,780 |
| Static update at sharpness 10.8, 20, 40, 100 and 1000, exact | 42,516 | 43,500 | 43,170 |
| Static update at sharpness 5, exact | 41,742 | 43,137 | 42,986 |
| Hopfield network on the present pair memory, exact | 27,105 | 33,431 | 27,549 |
| Static update gives the same answer as the nearest-word row | 42,108 | 43,320 | 42,810 |
| Cues where the word or mirror image of largest absolute overlap is unique | 41,634 | 43,140 | 42,510 |
| … of which the static update at sharpness 10.8 and above returns exactly that word | 41,634 | 43,140 | 42,510 |
| … of which the static update at sharpness 5 returns exactly that word | 40,872 | 42,777 | 42,326 |
| Static update exact where the nearest-word row is not (ties broken the right way) | 708 | 180 | 420 |
| Static update returns the mirror image of a stored word that was never stored | 150 | 0 | 30 |

So the static form is lookup by largest absolute overlap, with a tie-break that comes from the order of the updates. It scores above the project's nearest-word row only because that row counts a tie as a miss. On the 150 and 30 cues of the last line the project's lookup is right and the candidate returns a word that nobody stored. This follows from `power_neg`: the match cannot tell a word from its mirror image, so the mirror image of every stored word is as deep a well as the word. The note says a word and its mirror image are one pattern. It does not say that the memory therefore holds two words that were never presented.

The grid run was then compared on 600 cues per set drawn at random with a fixed seed, and on up to 150 per set drawn from the cues where the static update or the lookup row misses. [Cues and predictions](memory-solution-review/sampled-cues/original.sample.cues)

| Of 600 sampled cues per set | Original | Second | Third |
|---|---:|---:|---:|
| Grid run, sharpness 100, gain 1, exact | 588 | 599 | 596 |
| Grid run, sharpness 0, gain 1, exact | 235 | 218 | 187 |
| Static update at 10.8, exact | 591 | 600 | 595 |
| Nearest-word row, exact | 578 | 597 | 591 |
| Hopfield network on the present pair memory, exact | 393 | 465 | 382 |
| Grid run gives the same answer as the static update | 593 | 599 | 599 |
| Grid run returns the unique word of largest absolute overlap | 572 of 574 | 595 of 596 | 589 of 589 |

On the cues picked as hard, the grid run returns the unique word of largest absolute overlap on 34 of 34, none of none and 16 of 16, and returns a mirror image that was never stored on 13, 0 and 4 cues. Three of the 1,800 sampled cues have a unique nearest word, which the static update returns, and are not yet correct at time 40 in the grid run at gain 1, at either step size; all three are correct at gain 4.

```sh
python3 docs/verification/memory-solution-review/all-corruptions.py cues docs/experiments/first-recall/words.txt "$run_dir/all/original.cues"
"$run_dir/mwr" --static 10.8 docs/experiments/first-recall/words.txt "$run_dir/all/original.cues" > "$run_dir/all/original.static-10.8.tsv"
python3 docs/verification/memory-solution-review/all-corruptions.py compare docs/experiments/first-recall/words.txt "$run_dir/all/original.cues.schedule" "$run_dir/all/original.static-10.8.tsv"
"$run_dir/mwr" --run 100 1 80 all docs/experiments/first-recall/words.txt docs/verification/memory-solution-review/sampled-cues/original.sample.cues "$run_dir/sample-out"
```

### RV-07. Texture runs: an unreported family, and a sentence that holds only against gain 4

S-5 says only one family of textures was tried, C-18 and objection 9 repeat it, and the T-05 answer says every setting tried is in L4 and L8. The committed source `scripts/scouting/memory-solution-textures.c` holds a second family, selected by its sixth argument (`texkind==1`, a sinusoid along the row times a sign pattern across rows), and a seventh argument `nobg` that removes the rows between the bit rows. The note's usage line names the sixth argument and reports one value of it. The history cannot show whether the other settings were run. The workstream should say.

This review ran them. [Log](memory-solution-review/logs/scouting-rerun.txt)

| Texture run, exact words on the three sets (clean held) | Gain 1 | Gain 4 |
|---|---|---|
| No texture, which is the present design | 7, 5, 5 (4, 4, 3) | 8, 8, 8 (2, 2, 2) |
| Reported family, amplitude 1.84 | 8, 8, 9 (3, 3, 3) | 8, 8, 9 (2, 2, 2) |
| Reported family, amplitude 2.4 | 8, 8, 9 (2, 2, 2) | 8, 8, 8 (2, 2, 2) |
| Second family, amplitude 2.4 | 9, 11, 9 (3, 3, 3) | 8, 8, 8 (2, 2, 2) |
| Rows between the bit rows removed, any amplitude | 9, 7, 9 (3, 3, 3) | 8, 8, 8 (2, 2, 2) |

Every reported cell of S-5 lies between 5 and 9, as the note says. "Never better than the present design by more than one word" is true against the present design at gain 4. At equal gain 1 the reported family raises the sum from 17 to as much as 25 of 48, and the second family to 29 with 11 on the second set. No run comes near 16, so the outcome "did not work" stands. "Does not improve recall" needs "beyond about the complementary pair".

```sh
"$run_dir/tex" 2.4 1 80 docs/experiments/queried-bit-recall/replication/words.txt docs/experiments/queried-bit-recall/replication/schedule.tsv 1
grep -n "texkind==1\|nobg" scripts/scouting/memory-solution-textures.c
```

### RV-08. A statement attributed to an abstract that does not contain it

L9 records that only the abstract page of Krotov and Hopfield, arXiv:1606.01164, was opened, and uses it for: "A memory in which each stored pattern acts through a rapidly growing function stores many more patterns than neurons." The abstract says that the model "stores and reliably retrieves many more patterns than the number of neurons in the network". It names logistic functions, rectified linear units and rectified polynomials of higher degrees as activation functions of a dual network. It does not say that each stored pattern acts through a rapidly growing function. That half of the sentence is from the body of the paper, or from memory. C-16 does not depend on it, because the section of Ramsauer and colleagues that the note read names both ancestor energies.

### RV-09. The necessary condition that follows from C-01 is in a cited source

L9 records that pages 3 to 5 of Taylor, arXiv:1109.4451, were read, that a necessary condition for stability is drawn from the linearised system, and that the lemma stating it is on a later page and was not read. All of that is accurate. The lemma is Lemma 2.1 on page 6: at a stable fixed point, for every non-empty subset of nodes, the sum over the links leaving the subset of the coupling times the cosine of the phase difference is not negative. In the notation of the block-rotation file that sum is the quantity `across`, and "the half turn is not lower than the start" is the same condition. So the consequence of C-01 that the note uses is a published necessary condition for stability. The identity along the whole turn says more than the lemma, and the note claims no novelty. This is for the record.

### RV-10 to RV-14

- **RV-10.** C-02 reads "for every pair coupling" and then gives the straight-line statement; C-05 reads "a pair coupling". `word_path` and `fixed_words_flat` assume a symmetric coupling. At a word every sine vanishes, so the statements very likely hold without symmetry; that was not checked in Lean.
- **RV-11.** Review entry MW-04 closes with `full_match_is_word`. The file has `full_power_is_word`.
- **RV-12.** This review read the velocity in the executable as a positive multiple of minus the gradient of the energy for the arms without structural coupling, which agrees with the pencil argument behind C-17. A trace added by the reviewer's patch found no step that lowers the logarithm of `partition` on any of the 48 cues at gain 1 at either step size, and a largest drop of `5.5e-13` at gain 4. That is rounding. It supports the conjecture on these runs and proves nothing. [Traces](memory-solution-review/logs/trace-original-sharpness-100-gain-1-steps-80.txt)
- **RV-13.** The same traces read the answer at times 1, 2, 5, 10, 20 and 40. Every omitted bit is resolved by time 1 on all 48 cues. Flipped bits are corrected late: at time 10, 45 of the 48 answers are not yet right; at time 20, three are not, all on the original set; at time 40 all are, at both step sizes. The note already reports that the arm fails at gain ¼. The readout at time 40 and gain 1 is close to the time the run needs.
- **RV-14.** The M-06 row counts "four site-by-site statistics instead of one", which is 65,536 numbers against 16,384. The executable holds two arrays of 128 numbers per word, 1,024 in all, and they are the four encoded words. The static form needs the 64 bits of the four words.

## Part one: is it true?

### T-01. Rebuild

| Check | Command | Result |
|---|---|---|
| Library build | `lake build` | "Build completed successfully (3297 jobs)". |
| Every experiment file with warnings as errors, and the runtime controls | `bash scripts/check-lean-experiments.sh` | Exit 0. 24 files checked. The controls of the grid executable pass. |
| Words for a gap or an added assumption | `git grep -n -w -E` with the three words of the Lean workflow, on the three new files | No match. |
| Dependencies of every theorem | `#print axioms` for all 22 theorems of the block-rotation file and all 24 of the well file, in scratch copies outside the repository | Each depends on `propext`, `Classical.choice` and `Quot.sound` and nothing else. |
| Does the files' own closing audit work | One proof replaced by a gap in a scratch copy | The audit fails the build and names the theorem. |
| Other ways a statement can be hollow | The static scan `spec_smells.py` of the repository's Lean review skill on the three files, and reading | No instance, notation, macro, option, `implemented_by`, `extern`, `unsafe` or `partial` in the three files. The only leads are floating point and indexed access in the executable, which holds no theorem. |
| CI run cited by the note | `gh run view 49133202794 --json headSha,conclusion` | `babdcb1a30dd48d8f9bcd3dbe9f0c241f1774f37`, success. This is the commit the note names. |
| CI on the pinned revision | `gh run list --branch research/memory-solution` | Run `49133731255` on `43c7586`, success. Run `49133655927` on `a40d564`, success. |
| CI on the review branch | `gh workflow run lean.yml --ref review/memory-solution`, then `gh run view 49142063000 --json headSha,conclusion` | `f1086a9`, success. That commit holds the pinned Lean sources unchanged; later commits of the review change this page only. The workflow does not build the reviewer's Lean check, which lies outside the paths it covers and was compiled locally. |

Kernel replay in a sandbox and the comparison against a trusted statement file need Linux and were not run. T-01 finds nothing against any claim.

### T-02. Statement against sentence

The Lean statements were read and paraphrased before the note was opened. The paraphrases are kept unchanged in the appendix. Compared with the note:

- C-01, C-04, C-08, C-09 and C-10 are worded as the statements are. Each hypothesis can be met: a symmetric coupling with a resting state exists (any word), the identity matrix returns every word, and the inequality of `well` holds for the development sets at the values in C-14.
- No definition makes a result true by construction. `matchOf`, `partition` and `envelope` are written out, `same` is a free argument of the theorems, and `well` is false at sharpness zero, where both sides of its hypothesis are equal.
- The sentences that go beyond the statements are in RV-01, RV-02, RV-03 and RV-10.

### T-03. Which system

| Results | System |
|---|---|
| C-01 to C-05, C-08 to C-10 | A finite set of abstract oscillators of any size. Sixteen appears in no theorem. |
| C-06, C-14, the static rows of C-13 | Sixteen abstract symbols. C-14 is floating point. |
| C-07, C-11, C-12, C-15, C-18, the run row of C-13 | The 128-site grid. |
| Nothing | The continuous torus. |

No link between the symbol results and the grid is proved, and the ledger says so row by row. Finding 1 opens with "Why every variant so far recovers the complementary pair only. This is now a theorem on abstract symbols"; the explanation of a grid measurement is a conjecture supported by the runs named in RV-02. The link from the well theorem to the grid fails on the first fresh set (RV-03).

### T-04. Rerun

| What | How | Result |
|---|---|---|
| The 160 archived run files of 13 arms on three sets at two step sizes, and the third set at gain 2 | Fresh native build with the note's command, every arm rerun | All 160 identical byte for byte. |
| The six static files | `--static 10.8` and `--static 1000` | Identical. |
| The three nearest-word files | `first-trained-recall.lean --visible-lookup` | Identical once the endpoint column of the archive is added; the lookup command prints two columns. |
| Every archived file counted with the project scorer | Native build of `recall-scoring.lean`, checked against the interpreter on one file | Every figure of the table in L8 is matched, with the flipped and omitted bit counts. [Recount](memory-solution-review/logs/archive-recount.tsv) |
| Two step sizes | `cmp` of each pair | 80 pairs identical. |
| Sharpness 0 against the present-design archive | `cmp` | 28 files in 14 cases identical. |
| Present-design control against its own archive | Project simulator rebuilt from source, three sets at gains ¼, 1 and 4, both step sizes | The 24 files of the original and second sets are identical to `docs/experiments/longer-effective-time`. All 36 files, the third set included, are identical to the workstream's sharpness 0 files. The third set has no project archive at these gains. |
| Hopfield and lookup rows | `pair-memory-reference.lean --roster`, `memory-rule-reference.lean --roster` and `--enumerate` | 9, 12 and 10; 16, 16 and 16; lookup over all corruptions 96.06%, 99.18% and 97.94%. [Log](memory-solution-review/logs/project-references-on-all-corruptions.txt) |
| The well table | `--well` at 5, 10, 20 and 40 on the three sets, and a separate recomputation | Every entry of the table in L8 is matched. [Printed table](memory-solution-review/logs/well-table.txt) |
| The conversion 0.108 | Recomputed from the encoder | 0.10799. |
| Scouting cells S-1 to S-5 | Both C sources built with the note's command, 558 runs | Every cell is matched, the one cell that differs between step sizes included. |

No figure differs. The present-design controls match their archives. The two step sizes agree.

### T-05. Leakage

- `git log -p 43c7586 --not origin/main` and `git grep` at the pinned revision: no path of the fourth or fifth word set appears in any script, in the archive, or in the note, apart from sentences saying they were not opened. This review did not open, list or run anything on either set. Its only contact with the fourth set is that `scripts/check-docs.py` tests whether the two files linked from the storage-branches page exist; the fifth set is not on this branch.
- The run mode of the executable reads a words file and a file of opaque identifiers with visible symbols. `evolve` receives the symbols only. Targets and corruption labels enter in the scorer.
- The two C scouts read the schedule in the same process, build the cue, and pass the cue alone to `run`.
- Settings tried and not reported: see RV-07. The history shows no other trace of unreported settings, and it could not show one.

### T-06. Sources

| Source | Reopened | Finding |
|---|---|---|
| Ramsauer and colleagues, arXiv:2008.02217 | Abstract page, and the first 100,000 characters of the HTML rendering | The section "New energy function for continuous state Hopfield networks" has equations (2) and (3) as the note reports: a log-sum-exp of linear similarities and an update that is a softmax-weighted sum of the stored patterns. It names the energies of Krotov and Hopfield and of Demircigil and colleagues. In the part recorded as read. |
| Krotov and Hopfield, arXiv:1606.01164 | Abstract page | RV-08. |
| Nägerl and Berloff, arXiv:2507.21984 | Abstract page | The abstract describes a two-body first-harmonic coupling combined with a four-body interaction as a dense associative memory. As the note says. |
| Taylor, arXiv:1109.4451 | Abstract page and manuscript pages 1 to 6 | Pages 3 to 5 are as the note describes. RV-09. |

Requests carried no project detail.

### T-07. Simpler explanations

| Explanation | Test | Outcome |
|---|---|---|
| The improvement remains without the ingredient | Sharpness 0 at the same gain and step | 7, 5 and 5 on the 48 cues; 640 of 1,800 on sampled cues against 1,783. It does not remain. |
| More strength | The winning word's weight rises from a quarter to nearly one. Sharpness 0 at gain 4 gives every word that strength | 8, 8 and 8. Not the explanation. |
| More time | Gain ¼; traces | 1, 1 and 1 at gain ¼. The arm needs the fourfold gain, as the note says. See RV-13. |
| The readout | Text of `decode`, `prepare`, `bump`, `center` compared with the simulator | Identical, apart from the amplitude being a constant. |
| These particular words | Ten fresh word sets | RV-05. Partly the explanation. |
| The answer is available without the dynamics | Static update; lookup | Yes. RV-06 and M-01. |

### T-08. Negative results

| Statement | Assessment |
|---|---|
| A merged symmetric pair memory cannot make two or more words isolated resting states | Shown for a narrower case than stated: not for mirror images, and "isolated" must mean a strict minimum of the energy up to a common rotation (RV-01). The note states the other limits: symbols, zero lag, no structure, not the grid. |
| The present design with more gain or time recovers the pair only | Found in simulation at the gains run. The symbol theorem supports it and does not prove it (RV-02). |
| Background textures did not work | "Not found to work", as the note says, and RV-07. |
| Switching the wave coupling on did not help | "Not found to work" at three strengths and two lags, as the note says. Reran to the same counts. |
| The candidate on the sixteen centres alone | A measurement. Its reading is RV-04. |

## Part two: does it serve the mission?

### M-01. What the dynamics contribute

- **Time zero.** The answer read from the prepared cue is the cue: omitted bits unresolved and flipped bits wrong. Exact words 0 of 48.
- **Static update of the same memory.** 48 of 48, the same answers as the run.
- **The full run.** 48 of 48.

On the 48 cues the run does nothing a static calculation does not. Beyond them it does slightly worse: 1,783 against 1,786 of 1,800 sampled cues, and 144 against 160 of 160 on fresh sets (RV-05, RV-06).

### M-02. Known methods

- **Hopfield network on the present pair memory.** 9, 12 and 10 on the 48 cues, so the run agrees with it on 31 of 48. On the sampled cues the run and that network give the same answer on 1,244 of 1,800.
- **Nearest-word lookup.** The same answer on 48 of 48, and on 1,767 of 1,800 sampled cues.
- **Lookup by largest absolute overlap.** The static form at sharpness 10.8 and above equals it on every cue where it is unique. The grid run equals it on 1,756 of 1,759 sampled cues where it is unique.
- **Pattern memories already in the repository.** The static rows with powers 2, 3 and 5 give 13, 15 and 15 on the original set, 14, 14 and 14 on the second and on the third. The candidate's static form is above them on these cues.
- **Does the mathematics reduce to one of them.** Yes. The energy is minus the logarithm of a sum over stored patterns of an exponential of a similarity. That is the family of the cited paper and its two ancestors. The similarity here is the squared overlap. In the sharp limit the pull is toward the one best-matching stored word.

### M-03. The wave field

| Condition | Original | Second | Third |
|---|---:|---:|---:|
| Spatial coupling off (the headline arm) | 16 | 16 | 16 |
| On, strength 0.05, zero lag | 16 | 15 | 16 |
| On, strength 0.05, recovered lag | 16 | 16 | 16 |
| On, strength 0.25 at gain 4, either lag | 16 | 16 | 16 |
| On, strength 0.25 at gain 1, zero lag (scouting) | 0 | 8 | 4 |
| On, full strength, either lag, gain 1 or 4 (scouting) | 0 to 2 | 0 to 3 | 0 |
| The 80 sites that carry no bit removed | 16 | 16 | 16 |

The spatial medium takes no part in recall. The learned field in the headline arm joins every site to every other with no reference to position.

### M-04. Where the memory comes from

Stated beside the placement above. `episode word` evaluates the cosine and sine of the prepared field of one word. `runArm` does this for the four words in turn. No all-word computation such as a projection is used.

### M-05. Lookup in disguise

- Retrieval: `velocity` reads `e.co` and `e.si` of every stored word at every step. Yes.
- Readout: `decode` reads the state at 16 centres against site 0 and nothing else. No.
- The static counterpart reads the word list directly.

### M-06. Advantage

| On the 48 development cues | Exact words | Integration steps per cue | Stored numbers |
|---|---:|---:|---:|
| Candidate, grid run | 48 | 3,200, each with two evaluations of the field | 1,024 as held; 65,536 as four pair statistics |
| Static update of the same memory | 48 | none | 64 bits |
| Nearest-word lookup | 48 | none | 64 bits |
| Hopfield network on the present pair memory | 31 | none | 256 |
| Present design, grid run, same gain | 17 | 3,200 | 16,384 |

An advantage over lookup is ruled out at five points on these sets and not shown at any size. An advantage of the run over the static calculation is not shown, and the sampled cues and fresh sets point the other way.

### M-07. Scope

Tested by the workstream: four words of sixteen bits, three development word sets, 16 cues each. The note claims nothing about capacity, other sizes or unseen words, and says so. Finding 2 and owner question 2 state a need that is not proved (RV-02).

## Appendix. T-02, step 1: what the Lean files say, written before the note was opened

Apart from its heading and this sentence, the text of this appendix is as it was committed in `36f0f68`, before the note was opened. Its first reading of the trapping statement, limit 4 of file 2, was later confirmed by calculation and is reported under RV-03.

The paraphrases below were written from the Lean text of the three files the branch added. At the time of writing, the note `docs/research/memory-solution.md` had not been opened. The command `git diff --stat $(git merge-base origin/main 43c7586) 43c7586` lists the three Lean files, one line added to `scripts/check-lean-experiments.sh`, two C sources under `scripts/scouting/`, two documents and the archive under `docs/experiments/memory-solution/`.

### File 1: `scripts/experiments/block-rotation-energy.lean`

**System.** A finite set of phase oscillators of any size, indexed by an arbitrary finite type. Each has a real phase. A real coupling `C i j` joins every ordered pair, the diagonal included. The energy is minus one half of the sum over all ordered pairs of `C i j` times the cosine of the phase difference. The velocity of oscillator `i` is the sum over `j` of `C i j` times the sine of `θ j - θ i`. This is the abstract-symbol system. The count sixteen appears nowhere in the theorems. There is no grid, no site that carries no bit, no shoulder site, no lag, no second harmonic and no time. No theorem relates the velocity to the energy, and no theorem follows a trajectory.

| Name | Assumptions | Conclusion, in plain words |
|---|---|---|
| `rotate_zero` | none | Turning a block by zero changes nothing. |
| `rotate_changes_relative_phase` | `i` in the block, `j` outside | Turning the block by `φ` changes the phase of `i` relative to `j` by exactly `φ`. |
| `cos_rotate` | none | A trigonometric identity for the cosine of one pair after the block has turned. |
| `boundary_sine_sum` | `C` symmetric | A signed sine sum over all pairs equals minus twice the sum of the velocities of the block's members. |
| `energy_rotate` | `C` symmetric; any state | The energy after turning a block by `φ` equals a constant, minus a second constant times `cos φ`, minus the block's summed velocity times `sin φ`. |
| `energy_rotate_of_equilibrium` | `C` symmetric; every velocity is zero | The same with the sine term absent. |
| `energy_interpolates` | `C` symmetric; every velocity is zero | The energy along the turn of any block is the straight line in `cos φ` between the energy at the start and the energy at the half turn. |
| `no_barrier` | as above; half turn strictly lower; `cos φ < 1` | Every partial turn has strictly lower energy than the start. So states arbitrarily near the start have lower energy. |
| `flat_line` | as above; half turn equal | The energy is constant along the whole turn. |
| `never_rises` | as above; half turn not higher | The energy along the turn never exceeds the start. |
| `descends_monotonically` | as above; `0 ≤ φ₁ ≤ φ₂ ≤ π` | The energy at the larger turn is not above the energy at the smaller turn. |
| `word_equilibrium` | `σ` takes values `1` and `-1`; any `C`, symmetric or not | The state that holds each symbol a quarter turn either side of zero has zero velocity everywhere. |
| `energy_word` | `σ` takes values `1` and `-1` | The oscillator energy of that state equals the Ising energy of `σ`, diagonal terms included. |
| `energy_half_turn_word` | `σ` takes values `1` and `-1` | Turning a block of a word by a half turn gives the Ising energy of the word with that block reversed. |
| `word_path` | `C` symmetric; `σ` takes values `1` and `-1` | Along the turn of block `S`, the energy is the straight line in `cos φ` between the Ising energy of the word and that of the word with `S` reversed. |
| `flip_differ` | both words take values `1` and `-1` | Reversing the symbols on which two words differ turns the first into the second. |
| `not_both_isolated` | `C` symmetric; two words with values `1` and `-1` | For at least one of the two words, the energy along the turn of the differing symbols never exceeds the energy at that word. |
| `higher_word_descends` | `C` symmetric; the second word has strictly lower Ising energy; `cos φ < 1` | Every partial turn of the differing symbols of the first word has strictly lower energy than the first word. |
| `ising_of_fixed` | `σ` takes values `1` and `-1`; `C` applied to `σ` returns `σ` exactly, diagonal included | The Ising energy of `σ` is minus half the number of symbols. |
| `fixed_words_flat` | `C` symmetric; `C` returns both words exactly | The energy is constant along the turn of the differing symbols from the first word. |

Checked statements that are not theorems:

- One `example` for two oscillators with unit coupling: turning the second by `φ` from rest gives the energy `-cos φ`.
- Four `#guard` lines of exact integer arithmetic on twelve literal words. They give, for each of three lists of four words, the sum of squared overlaps of each word with the four words of its list: `[592, 592, 304, 400]`, `[544, 544, 288, 288]`, `[552, 552, 344, 280]`. They also check that the first two words of each list are exact complements and that the third and fourth score strictly below the first. The twelve literals equal the three development `words.txt` files; this review compared them by eye against `docs/experiments/first-recall/words.txt`, `docs/experiments/queried-bit-recall/replication/words.txt` and `docs/experiments/third-library/words.txt`.
- One `run_cmd` that fails the file if any of nineteen listed theorems depends on a foundation other than the three standard ones.

**Limits of these statements that a sentence must respect.**

1. Every statement concerns the energy as a function of the state. Nothing says where the retrieval law moves a state. The step from "not a local minimum of the energy" to "the dynamics leave the word" needs the velocity to be the downhill direction of this energy and a stability argument. Neither is in the file.
2. `not_both_isolated`, `never_rises` and `flat_line` give "never higher", which excludes a strict minimum along that one path. They do not say the word is unstable. Only `no_barrier` and `higher_word_descends`, which need a strict inequality, exclude a local minimum.
3. `not_both_isolated` has no hypothesis that the two words differ or that they are not complements. If the words are equal the block is empty and the statement is empty. If they are complements the block is every symbol, the turn is a common rotation, and the energy is constant along it for every coupling, so the statement carries no information about that pair. The statement has content only for two words that are neither equal nor complementary.
4. The energy has only the first harmonic and no lag. The file says so in its header. A statement about the present design with structural coupling, with a lag, or on the grid with shoulder sites does not follow.
5. `fixed_words_flat` assumes the coupling returns each word exactly with the diagonal kept. A rule with the diagonal removed changes the energy by a constant, so the conclusion carries over, but that step is not in the file.
6. The `#guard` figures are sums of squared overlaps on sixteen symbols. The file's comment says the pair memory on the sixteen centers is a positive multiple of the summed outer products. That link is stated in a comment and is not proved in this file.

### File 2: `scripts/experiments/match-weighted-well.lean`

**System.** A finite nonempty set of abstract symbols of any size and a finite family of stored words, each assigning `1` or `-1` to every symbol. The match of a state with a word is the squared length of the sum of the unit phases, each signed by the word, divided by the squared number of symbols. It lies between zero and one. `partition` is the sum over the stored words of the exponential of the sharpness `β` times the match. The energy is minus one over `β` times the logarithm of `partition`. The stored words enter one by one: the energy is a function of the family of words and not of their summed pair statistic. There is no grid, no shoulder site, no site without a bit, no structural coupling, no cue, no readout, no velocity and no time step.

| Name | Assumptions | Conclusion, in plain words |
|---|---|---|
| `power_eq_pairs` | none | The squared length equals the double sum of `w i * w j * cos (θ i - θ j)`. |
| `power_le` | none | It is at most the square of the summed absolute weights. |
| `power_nonneg` | none | It is not negative. |
| `power_neg` | none | A weighting and its negative give the same value. |
| `power_add_sub` | none | A parallelogram identity for two weightings. |
| `gram_self`, `gram_neg_left` | values `1` and `-1` for the first | The overlap count of a word with itself is the number of symbols; negating a word negates the count. |
| `two_word_bound` | two words with values `1` and `-1`; any state | The two unnormalized matches sum to at most the squared symbol count plus the squared overlap count. |
| `power_at_word` | `σ` takes values `1` and `-1` | At the state of word `σ`, the unnormalized match with any weighting `τ` is the squared overlap count of `τ` and `σ`. |
| `full_power_is_word` | `σ` takes values `1` and `-1`; the unnormalized match with `σ` is the squared symbol count | Every pair cosine of the state equals the product of the word's two signs. The state is the word or its complement up to a common rotation. |
| `match_bound` | two words with values `1` and `-1` | The match with one word is at most one plus the squared normalized overlap minus the match with the other. |
| `match_at_word`, `overlap_same_sq`, `match_same` | as stated | At a word's state the match with another word is their squared overlap; a word and its complement have squared overlap one and the same match with every state. |
| `partition_le_envelope` | `β ≥ 0`; all stored entries are `1` or `-1`; `same` is any set of stored words each equal to the target or its complement | At every state, `partition` is at most the function `envelope` evaluated at that state's match with the target. |
| `partition_at_word` | as above | At the target word's state, `partition` equals `envelope` at match one. |
| `exp_chord`, `envelope_chord` | `0 ≤ t ≤ 1` | The exponential, and so `envelope`, lies on or below its chord. |
| `well` | `β ≥ 0`; as above; **`envelope` at `x₀` is strictly below `envelope` at one**; the state's match with the target is at least `x₀` and below one | `partition` at that state is strictly smaller than at the target word. |
| `well_energy` | the same with `β > 0` | The energy at the target word is strictly below the energy at that state. |
| `trapped` | `β ≥ 0`; a path of states whose match with the target is continuous in time; **`partition` never decreases along the path**; the path starts with match above `x₀`; **`partition` at the start exceeds `envelope` at `x₀`** | The match with the target stays above `x₀` at every later time. |

One `run_cmd` fails the file if any of fifteen listed theorems depends on a foundation other than the three standard ones.

**Limits of these statements that a sentence must respect.**

1. `well` and `well_energy` are conditional on a numerical inequality between two values of `envelope`. No theorem in the file establishes that inequality for any word set, any sharpness or any `x₀`. At `β = 0` the inequality is false for every `x₀`, because both sides equal the number of stored words. Whether it holds for the development sets at the sharpness used is a separate calculation.
2. `trapped` assumes that `partition` never decreases along the path. The file's header says this is not proved for the retrieval law. `trapped` also assumes a start condition on `partition`.
3. `trapped` concludes that the match stays above `x₀`. It does not conclude that the state reaches the stored word, that it converges, or that the readout returns the word.
4. The start condition of `trapped` can hold only for a start that already matches the target well. By `partition_le_envelope`, `partition` at the start is at most `envelope` at the start's match, so the condition needs `envelope` to be larger at the start's match than at the smaller `x₀`. `envelope` is the sum of a rising and a falling exponential, and it falls until roughly the match where the target's own term overtakes the strongest competitor, which is at least one half. A cue with two flipped and two omitted symbols out of sixteen has match about `(10/16)^2 = 0.39` under the cue encoding of the grid executable. This review's first reading is therefore that `trapped` cannot cover the benchmark cues whenever a third word is stored. This is checked numerically under T-02 below.
5. The system is the abstract-symbol system with unit weights. The grid executable computes its match over 128 sites with non-unit shoulder weights and divides by the squared site count, so its sharpness is on a different scale. No statement in this file links the two.
6. The stored memory in this energy is the family of words kept apart. The file proves nothing about a memory that holds only the summed pair statistic.

### File 3: `scripts/experiments/match-weighted-recall.lean`

This file holds no theorem. It is a floating-point executable. Read from its code:

**System.** The 128-site grid, sixteen columns by eight rows, with sixteen bit centers, two shoulder sites beside each center in the same row, and 80 sites that carry no bit. The time step is the midpoint rule over 40 time units. The readout is the sign of the sine of each center's phase relative to site zero.

**What it stores.** For each of the four training words separately, the cosine and the sine of that word's prepared phase field at all 128 sites (`Episode`, built by `episode word`). These two arrays are the encoded stored word. Their outer products give the word's pair statistic.

**The retrieval law.** At each step the state is projected on each stored word's two arrays. Each stored word gets a score, the squared projection divided by `128^2`. The four scores pass through an exponential weighting with sharpness `β` whose weights sum to one. The velocity of each active site is the gain over 128 times the weighted sum of the four words' pair torques. An optional structural term from the project simulator's kernel can be added with a strength and a lag. An option `centres` holds the 112 sites that are not centers still and restricts the projections to the sixteen centers; the score is still divided by `128^2`.

**The cue.** A visible symbol is written as a quarter turn either side of zero with the bump profile. An omitted symbol is left at phase zero. No site is clamped.

**Other modes.** `--static` runs asynchronous sign updates on sixteen symbols under the same weighting, with the stored words read directly. `--well` evaluates the `envelope` inequality of file 2 in floating point on a grid of one thousand values and reports which damage levels the trapping statement would cover. `--check` runs these controls:

| Control | What it checks |
|---|---|
| encoding | A clean word and a masked word decode to themselves from the prepared field, and site zero is at phase zero. |
| weights | For sharpness 0, 60, 100 and 1000 the four weights are positive and sum to one within `1e-12`. At sharpness zero each is exactly one quarter. At sharpness 100 on a stored word's own field that word's weight exceeds 0.99. |
| present design | At sharpness zero and gain one quarter the velocity equals, within `1e-12` at every site, the directly computed mean stored pair value times the sine of the phase difference, with factor one quarter over 128. One fixed rough state on the first development word set is used. |
| gain | At sharpness 100, gain 4 gives 16 times the velocity of gain one quarter. |
| held sites | With the `centres` option every other site has zero velocity. |
| structural term | A uniform field turns at minus strength times the sine of the lag, for two lags. |
| static counterpart | At sharpness 10 on the first development set the static update keeps each clean word and repairs one fixed single flip. |
| well | With one word and its complement only, the well edge is zero and ten listed damage levels are covered. |

**Limits that a sentence must respect.**

1. The controls compare the executable with a direct formula written in the same file. They do not compare it with the project simulator `first-trained-recall.lean`. Whether sharpness zero reproduces the archived present-design predictions is a separate rerun, done under T-04.
2. The retrieval law reads each stored word's own encoded field at every step. Whether this is a lookup of the stored words is examined under M-05.
3. `--well` is a floating-point evaluation on sixteen abstract symbols. It is no proof and it is not about the grid.
4. `stepsOK` accepts only 80 or 160 steps per time unit per unit of gain, so the product of gain and step size is fixed. The run length is always 40 time units, so a larger gain is a longer effective time.

## What was checked and found sound

- The three Lean files build with warnings as errors, hold no gap, and their theorems rest on the three standard foundations only. The files' own closing audit works.
- The internal review entries BR, MW and MR were committed before the files they govern: `60e92a4` before `fa76cd7`, `268b94d` before `c27fe8c`, `350f6b1` before `816b448`.
- Every archived prediction regenerates byte for byte. Every count in the tables of L4 and L8 is matched.
- Sharpness 0 is the present design on every file compared, and the project simulator, rebuilt from source, gives the same files, including the third set at gains ¼, 1 and 4, for which no project archive exists.
- The ledger names the system of every row. The note states that the theorems and the runs concern different systems, that trapping does not reach the benchmark damage, that the settings were tuned on these sets, and that the run adds nothing over a static update on the 48 cues.
- The note places its own candidate as lookup in disguise, recorded in L5 before the Lean work on it. This review agrees.
- No use of the fourth or fifth word set. Retrieval sees visible cues only.
- Three of four sources are described accurately for the part read.
- The two owner questions are multiple-choice, give pros and cons, rank the options, mark a recommendation and say what Lean did and did not check. Their wording is affected by RV-01, RV-02 and RV-04.

## Not checked

- Kernel replay in a sandbox, the independent kernels and the statement comparison of the Lean review ladder. They need Linux.
- The documentation workflow on the workstream's branch. It has no manual trigger. `python3 scripts/check-docs.py` passes on the review branch.
- The project simulator at gain 2 on the third set, which is the one present-design archive that exists for that set. That case of C-12 rests on `cmp` of the two committed files only.
- The note's statement that the interpreter and the native build give identical bytes on two arms. This review ran the arms from a native build only, and used the interpreter for the scorer check, the Hopfield and lookup rows and one `--well` call.
- The grid run on all 43,680 corruptions. It was run on 1,800 sampled cues, 450 picked cues and 160 cues of fresh sets.
- The site-set runs at half the step, except the 48-site arm at gain 1.
- The fresh word sets at any sharpness other than 100 and 200, and with structural coupling.
- The update rule of the cited paper with a linear similarity as a separate comparator. The comparison under M-02 is by reading the mathematics.
- Whether C-02 and C-05 hold without the symmetry hypothesis.
- Whether the workstream ran the texture settings that its source allows and the note does not report.
- The account of working directories in L10, and the statement that a first attempt at S-4 printed zeros and was discarded. Nothing committed can confirm or refute them. No other worker's directory was opened.
- The body of the papers of Krotov and Hopfield and of Nägerl and Berloff, the HTML rendering of Ramsauer and colleagues beyond its first 100,000 characters, and pages 7 to 16 of Taylor's manuscript.
- The sources of the project's earlier notes, which the note says it did not reopen.
- Anything on the fourth or fifth word set, by rule.
- Any independent review. This page is internal.

## Reproduce this review

```sh
git fetch origin && git switch --detach 43c7586096ea5d2c1a0be6932e8e7f18a511d0c8
run_dir=$(mktemp -d) && mkdir -p "$run_dir/variant" "$run_dir/all" "$run_dir/fresh"
lake build && bash scripts/check-lean-experiments.sh
lake env lean -c "$run_dir/mwr.c" scripts/experiments/match-weighted-recall.lean && lake env leanc -O2 -o "$run_dir/mwr" "$run_dir/mwr.c"
lake env lean -c "$run_dir/scorer.c" scripts/experiments/recall-scoring.lean && lake env leanc -O2 -o "$run_dir/scorer" "$run_dir/scorer.c"
lake env lean -c "$run_dir/pilot.c" scripts/experiments/first-trained-recall.lean && lake env leanc -O3 -o "$run_dir/pilot" "$run_dir/pilot.c"
lake env lean -c "$run_dir/mrr.c" scripts/experiments/memory-rule-reference.lean && lake env leanc -O2 -o "$run_dir/mrr" "$run_dir/mrr.c"
cc -O2 -o "$run_dir/scout" scripts/scouting/memory-solution-scout.c -lm
cc -O2 -o "$run_dir/tex" scripts/scouting/memory-solution-textures.c -lm
"$run_dir/scorer" --export-cues docs/experiments/first-recall/schedule.tsv > "$run_dir/original.tsv"
"$run_dir/mwr" --run 100 1 80 all docs/experiments/first-recall/words.txt "$run_dir/original.tsv" "$run_dir/out"
cmp "$run_dir/out/direct.tsv" docs/experiments/memory-solution/original/sharpness-100-gain-1/steps-80/direct.tsv
"$run_dir/pilot" --compare-gains 20 docs/experiments/first-recall/words.txt "$run_dir/original.tsv" "$run_dir/pilot-out" gain-1
cmp "$run_dir/pilot-out/gain-1/steps-80/direct.tsv" docs/experiments/longer-effective-time/original/gain-1/steps-80/direct.tsv
"$run_dir/mrr" --enumerate docs/experiments/first-recall/words.txt
"$run_dir/scout" 0 100 1 80 docs/experiments/first-recall/words.txt docs/experiments/first-recall/schedule.tsv
```

The other arms follow the argument lists in L8 of the note. The second and third sets use `docs/experiments/queried-bit-recall/replication` and `docs/experiments/third-library`. The commands for each finding are given with the finding. The reviewer's files are the [enumeration tool](memory-solution-review/all-corruptions.py), the [Lean check](memory-solution-review/mirror-words.lean), the [patch](memory-solution-review/site-sets-and-trace.patch), and the recorded outputs under `memory-solution-review/site-sets`, `sampled-cues`, `fresh-sets` and `logs`.

## Signature

Reviewed on 2026-12-13 by the assistant, acting as internal reviewer, against revision `43c7586096ea5d2c1a0be6932e8e7f18a511d0c8` of `research/memory-solution`. The review is internal and role-separated. No outside reviewer checked the work or this review, and independent Gate 1 remains open. Under the rules, each finding returns to the workstream to be answered and closed or the affected claim withdrawn, and the reviewer looks again after the remedies. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md) · [Review gates](review-gates.md)

## Second look

**Revision examined:** `f563e31575301047cf9c34d23ee30b8a77bc2098` on `research/memory-solution`, against the first review's revision `43c7586`. The second look covers the remedies only. It is no second full review. The assistant, acting as internal reviewer, 2026-12-13. Internal and role-separated; not independent Gate 1.

### The Lean change, read before the note's sentences about it

Written from `git diff 43c7586..f563e31 -- scripts/experiments/block-rotation-energy.lean`, before the corrected note was opened. The change adds three theorems, rewrites the comment above `not_both_isolated` and adds the three names to the closing audit. No existing statement or proof changed.

| Name | Assumptions | Conclusion, in plain words |
|---|---|---|
| `differ_proper` | Two words with values `1` and `-1` that are not equal and of which the first is not the mirror image of the second | Some symbol lies in the set on which the words differ, and some symbol lies outside it. No coupling appears. |
| `energy_rotate_all` | Any coupling, symmetric or not; any state; any angle | Turning every oscillator by the same angle leaves the energy unchanged. The statement mentions no word and no mirror image. |
| `distinct_words_not_both_isolated` | A symmetric coupling; two words with values `1` and `-1`, not equal and not mirror images | Two things together: the differing set has a member and a non-member; and, as in `not_both_isolated`, for at least one of the two words the energy along the turn of the differing symbols never exceeds the energy at that word. |

What a sentence about these must respect:

1. `distinct_words_not_both_isolated` is the conjunction of `differ_proper` and `not_both_isolated`. It still concerns the energy along one path. The words "isolated" and "strict minimum" appear in no statement. That one of the two words is no strict minimum up to a common rotation follows by a short step that the file leaves to the reader: by `rotate_changes_relative_phase` a small turn of a block that is neither empty nor everything is no common rotation.
2. `energy_rotate_all` does not say that the differing set of a word and its mirror image is every symbol. The comment above it says so, and it is true, but no theorem of the file states it. The reviewer's own check `mirror-words.lean` proves it as `differ_mirror`.
3. The system is abstract symbols of any number, as before.

### The Lean change: rebuild and statement against sentence

| Check | Command | Result |
|---|---|---|
| The changed file with warnings as errors | `git show f563e31:scripts/experiments/block-rotation-energy.lean > "$run_dir/block-rotation-energy.lean"`, then `lake env lean -DwarningAsError=true "$run_dir/block-rotation-energy.lean"` | Exit 0, no output. The file's closing audit, now over twenty-two names, passes. |
| Dependencies of the new theorems | `#print axioms` for `differ_proper`, `energy_rotate_all`, `distinct_words_not_both_isolated` and `not_both_isolated` in a scratch copy | Each depends on `propext`, `Classical.choice` and `Quot.sound` and nothing else. |
| Words for a gap or an added assumption | `git grep -n -w -E` with the three words of the Lean workflow on the file at `f563e31` | No match. |
| The CI run the note cites | `gh run view 49144215182 --json headSha,conclusion` | `ab7e22e4a32bb8bed7729cd3b34e09eeeb016f08`, success. That commit holds the Lean change. `git diff --stat ab7e22e..f563e31` shows the note only, two lines. |
| Nothing else changed | `git diff --stat 43c7586..f563e31` | The note and this one Lean file. No script, no archive, no other Lean file. |

Statement against sentence, after reading the corrected note. Ledger row C-03 now reads: for a symmetric pair coupling and two words that are neither equal nor mirror images, the turning block is neither empty nor everything, and at least one of the two is no strict energy minimum up to a common rotation, since the energy never rises on the path that turns it into the other. The part after "since" and the part about the block are what `distinct_words_not_both_isolated` states. "No strict minimum up to a common rotation" is one step further, from `rotate_changes_relative_phase`, and is not itself a Lean statement; the row lists the theorems it combines. The sentence that a word and its mirror image "can both be strict minima up to rotation" is true and is proved in the reviewer's file, not in the workstream's. Neither point keeps RV-01 open.

### Closure of each finding

Each row was checked against `git diff 43c7586..f563e31` and against the full text of the note at `f563e31`.

| ID | Status | What the remedy does | What remains |
|---|---|---|---|
| RV-01 | Closed | The narrowed statement is in Lean. C-03, findings 1 and 5, objection 8, the T-08 row and the premise of owner question 2 now say "neither equal nor mirror images" and "on abstract symbols", and say that a mirror pair can both be strict minima. L6 keeps its text and carries a correction beneath it. | Nothing. |
| RV-02 | Closed | "Slides" and "proved direction of slide" are withdrawn. Findings 1 and 5 speak of energy along one path and say that a held word has zero velocity. Finding 2 is renamed and called a pencil argument. Owner question 2 says that the need for a change is the note's judgement and no theorem. | The link from energy to motion is still unproved, and the note says so. |
| RV-03 | Closed | Finding 3, row C-10, objection 6 and a correction under the well table say that trapping concludes only that the match stays above a level, that other resting states are not excluded, and that point 2 of the charter is met on abstract symbols only, conditionally and without reaching recall. | Nothing. |
| RV-04 | Closed | The sentence is withdrawn in all three places named, finding 4, objection 2 and the M-03 row, each with the old wording shown. Row C-15 and row 5 of finding 5 are narrowed, and S-3 carries a correction beneath its text. A search of the corrected note for the phrase finds it only inside marked corrections and in the original text of S-3. | Nothing in the note. The workstream's first hand-back report repeated the sentence and lies outside the repository. |
| RV-05 | Closed | The fresh-set figures are quoted as the reviewer's in finding 3, row C-11, owner question 1 and objection 4. The status line and the resume section say that point 1 is met on the three development sets and their 48 scheduled cues only. | The T-07 answer row still reads "'These words' is not excluded"; objection 4 now says they are part of the explanation. |
| RV-06 | Closed in part | The enumeration, the samples and the never-stored mirror images are quoted as the reviewer's in finding 3, row C-13, owner question 1, objection 7 and under L8. | Finding 3 says the static form returns the word of largest absolute overlap "wherever that is unique". That holds at sharpness 10.8 and above. At sharpness 5 it fails on 762, 363 and 184 of those cues. The qualifier is missing. |
| RV-07 | Closed | S-5 carries a correction with the gain 1 sums 19, 23, 24, 25 and 25 against 17, which match the reviewer's rerun. Row C-18 no longer says "does not improve recall". The note states that the second family and the mode without background rows were written and never run. | That last statement is the workstream's own account. Nothing committed can confirm it. |
| RV-08 | Closed | The sentence is struck through in the L9 row and replaced by what the abstract says. | Nothing. |
| RV-09 | Closed | The L9 row for Taylor records Lemma 2.1 as the reviewer's reading. | Nothing. |
| RV-10 | Closed | C-02 and C-05 say "symmetric". | Whether the statements hold without symmetry is unproved, and the note says so. |
| RV-11 | Closed | MW-04 names `full_power_is_word` and shows the old name. | Nothing. |
| RV-12 | Closed | Row C-17 records the traces and says they prove nothing. C-17 stays a conjecture. | Nothing. |
| RV-13 | Closed | Recorded in row C-11 and under L8 as the reviewer's figures. | Nothing. |
| RV-14 | Closed | The M-06 row gives 1,024 numbers and shows the old count. | Nothing. |

**Provenance.** No log entry was rewritten. Of the 209 lines of the log at `43c7586`, 207 are present word for word at `f563e31`; the other two are the L9 rows for Krotov and Hopfield, where the old sentence is struck through, and for Taylor, where text is added. Corrections under S-3, S-5, L6 and L8 stand beneath the original text. Review entry MW-04 is changed in place with the old name shown. All 30 links of the corrected note resolve, six of them to this review at `13b744b`.

**The two owner questions.** Both now rest on correctly stated premises. Question 1 adds the fresh-set figure and the never-stored mirror images, and its options no longer say that the candidate reaches the lookup ceiling. Question 2 states the result for abstract symbols and for words that are not mirror images, as a statement about energy, and says that neither a need for change nor the choice of change is proved.

### New findings from the second look

| ID | Severity | Touches | Finding |
|---|---|---|---|
| RV-15 | Narrows the claim | The status line of the findings; finding 6; "Checks not run" in the resume section | The remedies removed three statements that no independent review exists, without a mark. |
| RV-16 | Record only | The statements "Each changed place names the finding that changed it", "the changed places are marked" and "carry a dated correction" | Several changed places carry no mark, and the corrections under the log entries carry no date. |

**RV-15.** At `43c7586` the note said "No independent review" under "Checks not run" and in finding 6, and its findings opened with "nothing here is adopted or independently reviewed". At `f563e31` all three are gone and none of the removals is marked. The review that took place between the two revisions is this one. It is internal and role-separated and is not independent Gate 1, and it says so. The page's first line and the three internal review entries still say that nothing is independently reviewed, so the fact is not lost from the page. It is lost from the findings, which is the part that goes to the owner. [Review policy](../decisions/ADR-109.md)

```sh
git show 43c7586:docs/research/memory-solution.md | grep -n -i "independent"
git show f563e31:docs/research/memory-solution.md | grep -n -i "independent"
```

**What would close it:** restore the three statements, and say beside them that the adversarial review was internal.

**RV-16.** The findings say that each changed place names its finding, the owner questions say that the changed places are marked, and the response says that log entries carry a dated correction. Changed without a mark: the first paragraph of finding 4; two sentences of finding 6; options 1, 2 and 3 and the ranking sentence of question 1; the title, options 1 and 3 and the closing paragraph of question 2. In option 1 of question 2 "the known way" became "the published way". The corrections under S-3, S-5, L6 and L8 name their finding and carry no date. None of these changes adds a claim that the evidence does not support, apart from RV-15, and the first wording stays in the history. This is for the record.

```sh
git diff 43c7586..f563e31 -- docs/research/memory-solution.md
```

### Do the three verdicts change?

1. **Each claim.** The table of the first review stands for the revision it reviewed. For the ledger as corrected: C-03, C-15 and C-18 are now worded in the narrower form and are confirmed as worded. C-02 and C-05 carry "symmetric". C-07 is confirmed with the correction beneath S-5. C-17 is a conjecture, as before. No other row changes.
2. **The candidate on truth.** Unchanged: stands in part. The wording errors are corrected. What makes it "in part" is now stated by the note itself and is a property of the candidate: full recall on the three development sets and their scheduled cues only, and a theorem about another system that does not reach recall.
3. **Its place against the mission.** Unchanged: lookup in disguise. The memory is formed from each word alone and kept apart by the program. No advantage is shown. The workstream accepts the placement.

### Not checked in the second look

- No experiment was rerun. The workstream ran none for its response, and no figure of the archive changed.
- `bash scripts/check-lean-experiments.sh` and `lake build` were not rerun at `f563e31`. The one changed Lean file was compiled from a private copy; the others are unchanged, and CI passed on `ab7e22e`.
- The workstream's statement that the second texture family and the mode without background rows were never run, and that the texture program was invoked 36 times.
- Whether the gain 1 sums in the correction under S-5 come from the workstream's own record. They equal the reviewer's rerun.
- The source behind "the published way" in option 1 of owner question 2. The sources of the project's earlier notes were not reopened.
- The workstream's second hand-back report, which is not in the repository.
- The documentation workflow on the workstream's branch. The links of the corrected note were resolved by a separate script against the tree at `f563e31`.
- Anything on the fourth or fifth word set, by rule.

Second look signed on 2026-12-13 by the assistant, acting as internal reviewer, against revision `f563e31575301047cf9c34d23ee30b8a77bc2098`. Internal and role-separated. No outside reviewer checked the work or this review, and independent Gate 1 remains open.

### Closure of the items the second look left open (2026-12-13)

**Revision examined:** `69e8e0e18287d2d3da8a39774c996e4399f46110` on `research/memory-solution`, against `f563e31`. `git diff --stat f563e31..69e8e0e` shows `docs/research/memory-solution.md` and nothing else, in the two commits `623ccd7` and `69e8e0e`. No Lean file, script or archive changed, so nothing was rebuilt.

| ID | Status | What was checked |
|---|---|---|
| RV-06 | Closed | Finding 3 now says "the static form at sharpness 10.8 and above", and gives the reviewer's figures for sharpness 5: it fails on 762, 363 and 184 of the cues where the word is unique. The figures are those of this review and are quoted as the reviewer's. |
| RV-15 | Closed | The three statements are back, each with a mark that says it had been dropped: under "Checks not run", in the status line of the findings and in finding 6. Each says the adversarial review was internal and role-separated and is not independent Gate 1. The first also names the second look; the other two name the review only, which covers it. |
| RV-16 | Closed | Marks now stand at every place the finding listed. The corrections under S-3, S-5, L6 and L8, in the two L9 rows and in MW-04 carry the date. "The published way" is withdrawn together with "the known way": option 1 of question 2 now says only that the project's literature note records a second-harmonic term as a published remedy for the stability of stored patterns, and that whether it would create ridges here was not checked. That matches point 2 of the literature note. The T-07 row agrees with objection 4. |

A line-by-line comparison of the note at `69e8e0e` with the first reviewed version at `43c7586` finds one changed place outside the resume and response sections without a mark on its own line, the title of question 2, and its mark stands on the line beneath, as the response says. The log still holds 207 of its 209 first lines word for word; the other two are the L9 rows already described. All 35 links of the note resolve.

**New overstatement:** none found. **Still open:** nothing. The three verdicts stand as the second look left them.

What stays as stated limits, and is no finding: the workstream's account that the extra texture settings were never run cannot be confirmed from anything committed; the link from energy to motion, the symmetric-free form of C-02 and C-05, and C-17 remain unproved, and the note says so. Not checked here: the source behind the literature note's point 2, which was not reopened, and the documentation workflow on the workstream's branch.

Signed on 2026-12-13 by the assistant, acting as internal reviewer, against revision `69e8e0e18287d2d3da8a39774c996e4399f46110`. Internal and role-separated. No outside reviewer checked the work or this review, and independent Gate 1 remains open.
