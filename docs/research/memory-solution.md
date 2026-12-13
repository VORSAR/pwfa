# Solving the memory problem: findings and log

**Status:** research log in progress, started 2026-12-13 on the branch `research/memory-solution`. Nothing here is adopted as the design, and nothing here is independently reviewed. [Mission statement](memory-solution-mission.md) · [Vision statement](../vision/vision-statement.md)

This page holds the working log, the claims ledger, the internal reviews required before each Lean file, and the findings note.

## Resume here

**Last updated:** 2026-12-13, session 2, after entry L10.

**State.** The workstream has reached the first stop condition of its charter in the narrow sense: a candidate meets points 1 to 3 on the three development sets. By this note's own judgement the candidate is lookup in disguise, or at best a known method in oscillator form, so point 4 is not met. A whole class, merged pair memories under the present retrieval law, is proved unable to make two words isolated resting states on abstract symbols. One wave-field idea was tried and failed. Nothing is half-written.

**Done, in order.** Required reading (L1, L3). Pencil lead (L2). Scouting in C (L4). Placement recorded before any Lean work on the candidate (L5). Block-rotation identity proved (L6; C-01 to C-06). Well of the match-weighted energy proved (L7; C-08 to C-10). Grid executable written, thirteen arms run on three sets at two step sizes, archived and counted with the project scorer (L8; C-11 to C-15). Sources opened (L9). Working directories recorded (L10). Findings, owner questions and objections written.

**Files.** `scripts/experiments/block-rotation-energy.lean`, `scripts/experiments/match-weighted-well.lean`, `scripts/experiments/match-weighted-recall.lean`, one added line in `scripts/check-lean-experiments.sh`, `scripts/scouting/` (two C scouts), `docs/experiments/memory-solution/` (archived predictions), and this note.

**CI.** The Lean workflow was dispatched by hand as run `49133202794` on `babdcb1`, the last commit that changes a Lean file or script. Result: success (green). A second run is dispatched on the branch head after this note is final; its ID is in the hand-back report, since a commit cannot record its own run. Commits after `babdcb1` change this note only.

**Checks not run.** No exhaustive count over all corruptions for the candidate. No proof of C-17. No grid-level theorem. No second-harmonic or phase-keeping simulation. No run on unseen words. No independent review. The documentation workflow has no manual trigger; `python3 scripts/check-docs.py` passes locally.

**Next three steps for whoever continues.**

1. Answer the reviewer's findings on this note one by one; withdraw any claim that does not survive.
2. If the owner answers question 2: scout the chosen option on sixteen symbols first, with the block-rotation path as the test (does a ridge appear between two words?), before any grid run.
3. If the candidate is kept as a yardstick: add an exhaustive count over all 43,680 corruptions for its static form, and prove C-17.

## Findings

**Status: one candidate is nominated, with a low placement. Nothing here declares the problem solved, and nothing here is adopted or independently reviewed.**

**1. Why every variant so far recovers the complementary pair only.** This is now a theorem on abstract symbols (C-01 to C-06). With one merged pair memory and the present pull between oscillators, the energy on the path that turns one word into another is a straight line in the cosine of the turning angle. There is never a ridge between two words. Of any two words the higher one slides toward the lower from the first instant, and two level words are joined by a flat path. On all three development sets the complementary pair is lowest, because a word and its mirror image store the same pair values and so count twice. The same theorem covers every other merged pair memory, including one that returns every stored word exactly: its words are level and nothing holds them apart.

**2. What a barrier needs.** Either each stored word's say must grow faster than its match with the current field, or the pull between oscillators must have more than its first harmonic. The first route is taken by the candidate below. The second was not simulated in this workstream.

**3. The candidate: episodes weighted by their match.** Keep the four episode statistics apart instead of averaging them once. At every instant give episode $\mu$ the weight $p_\mu\propto\exp(\beta J_\mu)$, where $J_\mu$ is the match of the current field with that episode's stored pair statistic; the weights sum to one. Everything else is the present design: the same stored statistic per episode, the same retrieval law, zero lag, structure off, the same readout. Sharpness $\beta=0$ is the present design exactly.

- **Recall on the development sets (C-11).** At sharpness 100 and gain 1, one run decodes 16, 16 and 16 of 16 damaged cues and holds all 12 clean words, at both step sizes. The present design at the same gain and time decodes 7, 5 and 5.
- **The mathematical reason (C-08 to C-10, C-14).** On abstract symbols a stored word is the unique lowest state of a region described by its match alone, under one explicit inequality that holds on all three sets. A path whose energy never rises cannot leave that region once inside it with low enough energy. The damage this certifies is at most two flips, and never the benchmark's two flips with two omissions; for that the evidence is simulation.
- **Against the references (C-13).** On the 48 development cues the run, a static update of the same memory with no oscillator, and nearest-word lookup all give the same answers. The Hopfield network on the present pair memory gives 9, 12 and 10 of 16. An advantage over nearest-word lookup of five points is impossible on these sets, because lookup leaves at most 3.94, 0.82 and 2.06 points to any decoder under this corruption rule. [Earlier Lean enumeration](storage-rules-for-recall.md#limits)

**4. Where the candidate stands under the review rules.** Taking the first description that applies: **lookup in disguise.** Retrieval consults each stored episode's own statistic, and that statistic determines the stored word up to mirror image. If that reading is judged too strict, the next description applies in full: it is a **known method in oscillator form**, the log-sum-exp energy of the modern Hopfield network with a quadratic match, and its static form gives the same answers. The memory is formed by the system from the presented words with the accepted statistic, but it is kept as four statistics where the accepted design keeps one. The sites that carry no bit matter to the run (C-15), but the wave coupling does not: it is tolerated when weak and never helps. Under the vision statement this candidate can serve as a research tool. It does not address the central hypothesis.

**5. Ruled out, with scope.**

| Approach | Outcome | Evidence and scope |
|---|---|---|
| Any merged symmetric pair memory with the present retrieval law, as a way to make two or more words isolated resting states | Cannot work | Proved on abstract symbols at $\pm90°$ with zero lag and no structure (C-03, C-05). Not proved on the grid. Does not exclude correct decoding at a fixed time. |
| The present design given more gain or time | Recovers the pair only | Proved direction of slide on symbols (C-04, C-06); simulation on the grid (L8, sharpness 0). |
| Each training word held on its own background texture, storage and retrieval unchanged | Did not work | One texture family, scouting outside Lean (C-18). Only "not found to work". |
| Switching the wave coupling on | Did not help | Tolerated at strength 0.05, and at 0.25 with gain 4; destroys recall at full strength in scouting (L4, L8). |
| The candidate on the sixteen centres alone | 2, 4 and 0 of 16 | Simulation (C-15). |

**6. Not done.** No exhaustive count over all 43,680 corruptions for the candidate. No proof that the retrieval law never raises its energy (C-17). No theorem on the grid. No simulation of a second-harmonic pair statistic or of a phase-keeping statistic. No run on the fourth or fifth word set, which were never opened. No independent review.

**7. Recommended next step.** Have the reviewer test this note under the fixed rules. Treat the candidate as a yardstick that reaches the lookup ceiling in oscillator form, and put the owner's question 2 below before any further search for a memory carried by the field.

## Log

Entries are numbered `L<n>` in the order the work was done. Each says what was read or tested, what it showed, and what it rules out.

### L0. Setup (2026-12-13)

Fresh start. An earlier session on this branch left no notes. Setup steps completed as listed under "Resume here".

### L1. Required reading, first pass (2026-12-13)

Read in full: the mission and vision statements, `CONTRIBUTING.md`, the roadmap, the review and shared protocol of the four one-run branches, the storage-rules note, the literature note on one-run correction, the time-zero note, the error-correction note, the spatial-memory reading note, the pilot-checks note, the memory and encoding pages, the benchmark and baseline pages, the shared protocol of the three storage branches (the page on main only; no branch was opened), and the simulator source `scripts/experiments/first-trained-recall.lean`. [Roadmap](../roadmap.md) · [Branch review](../experiments/parallel-one-run-review.md) · [Storage rules](storage-rules-for-recall.md) · [Literature note](one-run-correction-in-the-literature.md) · [Time-zero note](learned-retrieval-at-time-zero.md) · [Simulator](../../scripts/experiments/first-trained-recall.lean)

What the simulator does, as read from its source (a reading, not yet re-run):

- 128 sites on a 16×8 grid. Sixteen bit centres, each with two shoulder sites at $\pm(\pi/2)e^{-1/3}$, and 80 background sites at angle 0. The origin is site 0.
- Held memory: $m_{ij}$ is the mean over the four words of $\cos(a_i-a_j)$, where $a$ is the prepared angle field of a word.
- Retrieval with structure off: $\dot\theta_i=(g/N)\sum_j m_{ij}\sin(\theta_j-\theta_i)$. This is a gradient flow of $E=-(g/2N)\sum_{ij}m_{ij}\cos(\theta_i-\theta_j)$.
- Readout at $t=40$: the sign of $\sin(\theta_b-\theta_0)$ at each centre $b$, with a dead band of $10^{-6}$.

Observations from the reading that shape the plan (each is a claim to check, none is checked yet):

1. Because $\cos$ is even, a word and its mirror image give the same $m$. Every library has one complementary pair, so that pair has twice the weight of each other word.
2. Among the bit centres $m$ is the Hopfield matrix of the words. The centres are tied to the background only through the shoulders, because $\cos(\pm\pi/2)=0$.
3. Every state in which all centres are at $\pm 90°$ is an equilibrium of the centre-only dynamics, so a cue with flipped bits and no omitted bits starts exactly on an equilibrium. A wrong bit can move only through what the omitted bits, the shoulders or rounding supply.
4. The project documents treat "no isolated resting states" as a reported property of the Hebbian design. Nothing in the repository proves a statement of that kind, and nothing says whether it also holds for the decorrelating and error-driven pair memories.

### L2. First mathematical lead: energy along a block rotation (2026-12-13, pencil only, not yet in Lean)

Take any real symmetric coupling $C$ on a finite set of oscillators and $E(\theta)=-\tfrac12\sum_{ij}C_{ij}\cos(\theta_i-\theta_j)$. Take an equilibrium $\psi$, a subset $S$, and rotate the oscillators in $S$ rigidly by $\varphi$. Then, by pencil,

$$E(\varphi)=E(0)\,\frac{1+\cos\varphi}{2}+E(\pi)\,\frac{1-\cos\varphi}{2}.$$

The $\sin\varphi$ term is the net torque on the block and vanishes at an equilibrium. If this holds, three things follow for sixteen symbols at $\pm90°$ with any pair memory and first-harmonic coupling:

- Flipping any set of bits of a word gives another equilibrium, and the energy between the two is a straight line in $\cos\varphi$. There is never a barrier between two binary words.
- A word can be a strict energy minimum only if every other binary word that is not its global rotation has strictly higher energy. So at most one word and its mirror image can be isolated resting states, whatever the storage rule.
- Two words of equal energy are joined by a flat line. This would be the "lines of neutrally stable fixed points" reported in the literature, obtained here for every symmetric pair memory and not only the Hebbian one.

This would explain why every variant recovers the complementary pair only (it has twice the weight), and it would say that the decorrelating and error-driven pair memories cannot make four isolated resting states under the present retrieval law either. **Status: conjecture until L3 proves it in Lean and a small exact case confirms it.**

A second pencil result says what would create a barrier. Write $I_\mu=|\tfrac1n\sum_i\xi^\mu_ie^{i\theta_i}|^2$ for the squared overlap with word $\mu$. A pair memory has energy linear in the $I_\mu$. An energy that is convex in the $I_\mu$ (each word's say grows faster than its match) is concave in $\cos\varphi$ along a block rotation, so both ends can be strict minima with a ridge between them. A second-harmonic term does the same by another route. Both are known memory designs in oscillator form and will be reported as such.

### L3. Review rules read; decisions and remaining setup (2026-12-13)

The coordinator reported three things: a fifth word set exists on main and is off limits like the fourth; the three storage branches have resumed under other workers and are not to be read or built on; and the rules for reviewing this work are fixed on main. The rules page was read with `git show origin/main:docs/verification/memory-solution-review-rules.md` after `git fetch origin main`. Main was not merged. Nothing under the fourth or fifth word set was opened, listed or searched, here or in the main checkout.

The decisions ADR-093, 096, 100, 109, 123, 124, 128, 129, 131, 132 and 133 were read (first 24 non-empty lines of each, which covers the decision and its alternatives). ADR-115, 116, 118, 119, 122 and 125 to 127 were read only through the pages that summarise them. The simulator controls ran clean: `lake env lean --run scripts/experiments/first-trained-recall.lean --check` exits 0.

Two facts from the decisions matter below. ADR-123 lists squared alignment (option B) and a directional statistic (option C) as alternatives that were not selected. ADR-124 gives each episode equal weight in one merged pair memory.

### L4. Scouting outside Lean (2026-12-13, exploratory, not citable figures)

No numerical library is installed for Python, so scouting used two small C programs. Their sources are archived so that every setting tried can be rerun. None of the figures in this entry is reproduced in Lean, and none is quoted as a result. Figures that are quoted later come from the Lean executable of L7. [Scout source](../../scripts/scouting/memory-solution-scout.c) · [Texture scout source](../../scripts/scouting/memory-solution-textures.c)

```sh
cc -O2 -o scout scripts/scouting/memory-solution-scout.c -lm
cc -O2 -o tex scripts/scouting/memory-solution-textures.c -lm
# scout MODE BETA GAIN STEPS_PER_UNIT WORDS SCHEDULE [v|q STRENGTH LAG]   MODE 0 = all 128 sites, 1 = the 16 centres only
# tex   EPS GAIN STEPS_PER_UNIT WORDS SCHEDULE TEXTURE_KIND
```

The scout reads the schedule only to build each visible cue and to count hits afterwards. The retrieval function receives the visible cue alone.

**S-1, replay of the present design.** With sharpness 0 the scout is the present design. Exact words on the original, second and third sets: gain ¼ gives 0, 0, 0; gain 1 gives 7, 5, 5, with one clean word lost on the third set; gain 4 gives 8, 8, 8, with 2 of 4 clean words held on each set. These agree with the figures on main.

**S-2, match-weighted episodes (the lead of L2, second paragraph).** Keep the four episode statistics apart and weight episode $\mu$ at each instant by $p_\mu\propto\exp(\beta J_\mu)$, where $J_\mu=z^\dagger m^\mu z/N^2$ is how well the current field matches that episode. $\beta=0$ is the present design. Sum over the three sets, exact words out of 48 and clean words out of 12, at the primary step and at half the step:

| $\beta$ | gain ¼ | gain ½ | gain 1 | gain 2 | gain 4 |
|---|---|---|---|---|---|
| 40 | 0 | 16 | 36 | 44 | 45 |
| 50 | 0 | 26 | 47 | 48 | 48 |
| 60 | 0 | 39 | 48 | 48 | 48 |
| 80 | 2 | 45 | 48 | 48 | 48 |
| 100 | 3 | 45 | 48 | 48 | 48 |
| 150 | 4 | 46 | 48 | 48 | 48 |
| 200 | 8 | 46 | 48 | 48 | 48 |
| 300 | 10 | 46 | 47 | 48 | 48 |
| 500 | 10 | 46 | 46 | 48 | 48 |
| 1000 | 10 | 46 | 46 | 47 | 48 (47 at half step) |
| 3000 | 10 | 46 | 46 | 46 | 46 |

All 12 clean words were held in every cell. The two step sizes agreed in every cell except the one marked. Earlier coarse runs at $\beta=30$ gave 12, 8, 10 at gain 1 with all clean words held, and 13, 9, 10 at gain 4 with one clean word lost on each of the second and third sets.

**S-3, the same with the 112 sites that carry no bit centre removed (MODE 1).** At gain 4: $\beta=30$ gives 5, 7, 5; $\beta=100$ gives 8, 11, 7; $\beta=300$ gives 11, 12, 10; $\beta=1000$ gives 11, 12, 10. At gain 1 the counts are between 0 and 7. All clean words were held. So the shoulders and background change the answer a great deal. The likely reason is observation 3 of L1: without them a wrong bit starts exactly on an equilibrium. This reading is a conjecture.

**S-4, the same with the structural wave coupling switched on.** Sum over the three sets at $\beta=100$ (and the present design at $\beta=0$ in brackets):

| Structural strength and lag | gain 1 | gain 4 |
|---|---|---|
| 0.05, zero lag | 47 (22) | 48 (24) |
| 0.25, zero lag | 12 (24) | 48 (24) |
| 1, zero lag | 0 (0) | 0 (0) |
| 0.05, recovered lag | 48 (13) | 48 (24) |
| 0.25, recovered lag | 0 (0) | 48 (0) |
| 1, recovered lag | 1 (6) | 5 (5) |

Clean words out of 12 at $\beta=100$: 12 wherever the count is 47 or 48, 5 in the cell with 12, and 0 elsewhere. A first attempt at this table passed its arguments wrongly and printed zeros everywhere; it was discarded and rerun. Weak wave coupling is tolerated, more so at the larger gain. Nowhere did it improve recall, and at full strength it destroys recall as it does for the present design.

**S-5, a wave-field idea that failed.** Idea: keep the present storage rule and the present retrieval law unchanged, and hold each training word on its own smooth background phase texture, so that the background can record which word is being recalled. Textures $\varepsilon\sin(2\pi kx/16)$ for $k=1,2,4$ and $\varepsilon\sin(\pi y/4)$ on the rows between the bit rows, with $\varepsilon\in\{0,0.5,1,1.5,1.84,2.4\}$ and gains 1 and 4. Result on the three sets: between 5 and 9 exact words everywhere, never better than the present design by more than one word, and clean words were lost at the larger amplitudes. **Ruled out in this form.** A pencil argument says why: the stored textures enter the memory as real patterns, and two real patterns can always share a phase field in quadrature, so nothing makes one texture win. Only this one family of textures was tried. Winding carriers with a phase-keeping statistic were considered on paper and not run: with a full carrier the origin loses its fixed phase and a word and its mirror image tie exactly.

### L5. Where a candidate of this kind stands under the review rules (2026-12-13)

The review rules place a candidate by the first description that applies. The match-weighted memory of S-2 keeps each episode's statistic apart and consults each one during retrieval. Each episode's statistic determines its word up to mirror image. So the honest placement is **lookup in disguise**, or at best **known method in oscillator form**: its energy is the log-sum-exp energy of the modern Hopfield network applied to quadratic matches, and in the sharp limit it follows the best-matching episode, which is nearest-word lookup. This is recorded now, before any Lean work on it, so that nothing later reads as if it had been discovered afterwards.

### L6. The block-rotation identity is proved (2026-12-13)

The lead of L2 is now a set of Lean theorems, rows C-01 to C-06 of the ledger. What they establish, in plain words, for abstract symbols with first-harmonic coupling and no lag:

- Between any two words there is a path on which the energy is a straight line in $\cos\varphi$. There is never a ridge between two words, whatever pair memory is used.
- Of any two words, the one with the higher Ising energy slides toward the other from the first instant; if the two are level, the path between them is flat. So no pair memory can make two words isolated resting states.
- On all three development sets the complementary pair has the lowest Ising energy under the present memory. The two other words therefore have a downhill path to the pair. This matches what every branch measured from gain 2 upward.
- A memory that returns each stored word exactly, as the decorrelating rule is defined to do, puts the stored words on flat lines. Its words are resting states that nothing holds in place.

**What this rules out, and what it does not.** It rules out isolated resting states for two or more words under *any* symmetric pair memory with the present retrieval law on symbols. It does not rule out correct decoding at a fixed time, and it says nothing yet about the grid, where the prepared fields have shoulders and are no exact equilibria. **What it points to:** a barrier needs either an energy that is not linear in the squared overlaps or a coupling beyond the first harmonic.

### L7. The well of the match-weighted energy is proved (2026-12-13)

Rows C-08 to C-10. In plain words, for abstract symbols: when each episode's say grows exponentially with its match, a stored word sits at the bottom of a region of states, all of which have strictly higher energy than the word, provided one explicit inequality between two finite sums holds. The region is described by the match with that word alone. A word and its mirror image are one pattern for this energy and are counted together. A path whose energy never rises cannot leave the region once it is inside with low enough energy. The proof uses one new inequality, C-08: the matches of a state with two different words cannot both be large.

What is still missing at this point: numbers showing that the hypothesis holds on the development sets (L8), and any link between this symbol-level statement and the grid.

### L8. Lean runs on the grid (2026-12-13, development runs)

The executable of review MR was built to native code and run on the three development sets. Every archived prediction file is counted below with the project scorer. The headline arm, sharpness 100 at gain 1, was chosen from scouting on these same sets (L4), so these are tuned development figures. [Executable](../../scripts/experiments/match-weighted-recall.lean) · [Archived predictions](../experiments/memory-solution)

```sh
run_dir=$(mktemp -d)
lake env lean -c "$run_dir/mwr.c" scripts/experiments/match-weighted-recall.lean
lake env leanc -O2 -o "$run_dir/mwr" "$run_dir/mwr.c"
lake env lean --run scripts/experiments/recall-scoring.lean --export-cues docs/experiments/first-recall/schedule.tsv > "$run_dir/original.tsv"
"$run_dir/mwr" --run 100 1 80 all docs/experiments/first-recall/words.txt "$run_dir/original.tsv" "$run_dir/out"
diff "$run_dir/out/direct.tsv" docs/experiments/memory-solution/original/sharpness-100-gain-1/steps-80/direct.tsv
lake env lean --run scripts/experiments/recall-scoring.lean docs/experiments/first-recall/schedule.tsv docs/experiments/memory-solution/original/sharpness-100-gain-1/steps-80/direct.tsv
```

The arguments of `--run` are sharpness, gain, steps per time unit, site set (`all` or `centres`), words, visible cues and output directory. `--run-structural` takes sharpness, gain, steps, structural strength and lag (`zero` or `recovered`) in place of the site set. The second and third sets use `docs/experiments/queried-bit-recall/replication` and `docs/experiments/third-library`. Directory names under the archive give the arm and the steps. The same command under the interpreter, `lake env lean --run scripts/experiments/match-weighted-recall.lean --run …`, is about 35 times slower; it gave identical bytes on the two arms compared (sharpness 100, gain 1, 80 steps and sharpness 0, gain ¼, 20 steps, both on the original set). Clean probes are counted against `clean-schedule.tsv` in each set's archive directory, which lists the four stored words with no corruption.

**Exact words out of 16 scheduled cues, and clean words held out of 4.** Each arm ran at its primary step and at half that step. The two step sizes agree in every symbol of every arm, so one figure is shown.

| Arm | Original | Second | Third | Clean held |
|---|---:|---:|---:|---|
| Sharpness 0 (the present design), gain ¼ | 0 | 0 | 0 | 4, 4, 4 |
| Sharpness 0, gain 1 | 7 | 5 | 5 | 4, 4, 3 |
| Sharpness 0, gain 4 | 8 | 8 | 8 | 2, 2, 2 |
| Sharpness 100, gain ¼ | 1 | 1 | 1 | 4, 4, 4 |
| **Sharpness 100, gain 1 (headline)** | **16** | **16** | **16** | 4, 4, 4 |
| Sharpness 100, gain 4 | 16 | 16 | 16 | 4, 4, 4 |
| Sharpness 60, gain 1 | 16 | 16 | 16 | 4, 4, 4 |
| Sharpness 200, gain 1 | 16 | 16 | 16 | 4, 4, 4 |
| Sharpness 100, gain 1, the sixteen centres only | 2 | 4 | 0 | 4, 4, 4 |
| Sharpness 100, gain 1, structural strength 0.05, zero lag | 16 | 15 | 16 | 4, 4, 4 |
| Sharpness 100, gain 1, structural strength 0.05, recovered lag | 16 | 16 | 16 | 4, 4, 4 |
| Sharpness 100, gain 4, structural strength 0.25, zero lag | 16 | 16 | 16 | 4, 4, 4 |
| Sharpness 100, gain 4, structural strength 0.25, recovered lag | 16 | 16 | 16 | 4, 4, 4 |

The headline arm corrected 32 of 32 flipped bits and filled 32 of 32 omitted bits on each set. The present design at the same gain corrected 22, 17 and 18 flips. With the centres alone the candidate corrected 7, 8 and 0 flips. Integration steps per cue at the primary step: 3,200 at gain 1 and 12,800 at gain 4, the same as the present design at those gains.

**MR-01, replay of the present design.** At sharpness 0 the executable's `direct.tsv` and `direct-clean.tsv` are identical byte for byte to the archived present-design predictions in all fourteen cases compared: original and second sets at gain ¼ (20 and 40 steps), gain 1 (80 and 160) and gain 4 (320 and 640), and the third set at gain 2 (160 and 320), which is the only archive that exists for it. [Archive](../experiments/longer-effective-time)

**MR-06, what the run adds over a static update.** The static counterpart uses no oscillator: sign updates on sixteen symbols under the same match-weighted field. Nearest-word lookup and the Hopfield network on the present pair memory are the project's references.

| Method on the same 16 cues | Original | Second | Third |
|---|---:|---:|---:|
| Oscillator run, sharpness 100, gain 1 | 16 | 16 | 16 |
| Static counterpart, sharpness 10.8 | 16 | 16 | 16 |
| Static counterpart, sharpness 1000 | 16 | 16 | 16 |
| Nearest stored word | 16 | 16 | 16 |
| Hopfield network on the present pair memory | 9 | 12 | 10 |
| The cue as presented, at time zero | 0 | 0 | 0 |

So on all 48 cues the run, the static update and nearest-word lookup give the same answer, the correct word. **The run does nothing here that a static calculation does not.** Sharpness 10.8 is the grid's 100 scaled by 0.108, the largest word-specific match on the grid as a share of the full symbol match; that correspondence is a rough estimate and no theorem. The static and nearest-word answers are archived beside the runs as `static-10.8`, `static-1000` and `nearest-word`.

```sh
lake env lean --run scripts/experiments/match-weighted-recall.lean --static 10.8 docs/experiments/first-recall/words.txt "$run_dir/original.tsv"
lake env lean --run scripts/experiments/first-trained-recall.lean --visible-lookup docs/experiments/first-recall/words.txt "$run_dir/original.tsv"
lake env lean --run scripts/experiments/pair-memory-reference.lean --roster docs/experiments/first-recall/words.txt docs/experiments/first-recall/schedule.tsv
```

**MR-07, the hypothesis of the well theorem (closes MW-03 and MW-06).** `--well BETA WORDS` evaluates the two sums of the theorem in floating point for each stored word, on sixteen symbols. It prints the lowest match, in thousandths, from which every state has higher energy than the word, and the damage classes that the trapping statement covers (`1F1M` is one flip and one omission).

| Sharpness on symbols | Well starts at match (worst word of each set) | Damage covered by trapping for every word of all three sets | Best case over the twelve words |
|---|---|---|---|
| 5 | 0.425, 0.264, 0.338 | one omission | one flip or two omissions |
| 10 | 0.327, 0.156, 0.231 | one flip or two omissions | one flip and one omission, or three omissions |
| 20 | 0.286, 0.104, 0.181 | one flip or two omissions | one flip and one omission, or three omissions |
| 40 | 0.268, 0.081, 0.159 | one flip and one omission, or three omissions | two flips, or one flip and two omissions, or four omissions |

A cue with two flips and two omissions has match between 0.39 and 0.41 with its target. From sharpness 10 upward that lies inside the well of every stored word of all three sets, meaning that the target has lower energy than the cue and than every other state of at least that match. **The trapping statement never covers two flips and two omissions.** For that damage the evidence is the simulation alone.

```sh
lake env lean --run scripts/experiments/match-weighted-recall.lean --well 10 docs/experiments/first-recall/words.txt
```

### L9. Sources opened for this note (2026-12-13)

| Source | Opened | Used for |
|---|---|---|
| Ramsauer et al., *Hopfield Networks is All You Need*, arXiv:2008.02217 | Abstract page; the HTML rendering at ar5iv, first 100,000 characters, through a reading tool that returns answers and no full text. The section "New energy function for continuous state Hopfield networks" with its equations (2) and (3) was reported from it. | The energy of the candidate has the same form: a log-sum-exp over stored patterns, there of linear similarities and here of quadratic matches. The update there is a softmax-weighted sum of the stored patterns. The paper derives its energy from those of Krotov and Hopfield and of Demircigil and colleagues. |
| Krotov & Hopfield, *Dense Associative Memory for Pattern Recognition*, arXiv:1606.01164 | Abstract page only | A memory in which each stored pattern acts through a rapidly growing function stores many more patterns than neurons. |
| Nägerl & Berloff, *Higher-Order Kuramoto Oscillator Network for Dense Associative Memory*, arXiv:2507.21984 | Abstract page only | Phase oscillators with a four-body term added to the pairwise Hebbian coupling, as a dense associative memory. |
| Taylor, *There is no non-zero stable fixed point for dense networks in the homogeneous Kuramoto model*, arXiv:1109.4451 | Abstract page and pages 3 to 5 of the manuscript | Linear stability of a fixed point is governed by a matrix with entries $A_{ij}\cos$ of the phase differences, and a necessary condition for stability is drawn from it. The lemma that states the condition is on a later page and was not read. |

The sources listed in the project's earlier notes were not reopened and are not cited here for anything new. One web search was made, for the cut condition on stable Kuramoto equilibria; it led to Taylor's paper. No search was made for prior statements of the block-rotation identity of C-01, so nothing is claimed about its novelty. The identity is elementary, and the "lines of neutrally stable fixed points" in the project's literature note are a special case of C-03.

### L10. Working directories (2026-12-13)

The coordinator warned that the session scratchpad is shared. Paths used before the warning, all under that scratchpad: `scout/` (the two C scouting binaries of L4), `cues/` (cue exports and two replays of one control arm) and `native/` (a first native build). The first launch of the roster arms from `native/` failed on an argument-length error before running anything, so no archived prediction came from a shared path. After the warning a private directory `memory-solution-b2f9202a1f19/` was created, the executable was rebuilt there from the committed source at `816b448`, the cues were exported again there, and every arm of L8, every replay and both interpreter comparisons were run from it. The scouting figures of L4 came from the shared `scout/` directory and were not rerun; they are exploratory, and every Lean arm of L8 that repeats a scouting cell agrees with it. No other worker's directory was opened.

## Claims ledger

Every row names its kind, its artifact, the command that reproduces it, what would show it false, what it does not show, and the system it concerns. "Symbols" means a finite set of abstract phase oscillators with no grid. `BR` stands for `scripts/experiments/block-rotation-energy.lean` and `MW` for `scripts/experiments/match-weighted-well.lean`; each is reproduced by `lake lean <file> -- -DwarningAsError=true`.

| ID | Claim | Kind | Artifact | Would be shown false by | Does not show | System |
|---|---|---|---|---|---|---|
| C-01 | For a symmetric pair coupling and an equilibrium, the energy along the rigid rotation of any block is $\tfrac{1+\cos\varphi}{2}E(0)+\tfrac{1-\cos\varphi}{2}E(\pi)$. | Proved in Lean | BR, `energy_interpolates` (general state: `energy_rotate`) | A build failure, or a reading of `energy`, `velocity`, `rotate` that differs from the simulator's law with structure off. | Anything about a coupling with a lag, a higher harmonic or a term that is not pairwise. Anything about trajectories. | Symbols |
| C-02 | Every word at $\pm90°$ is an equilibrium for every pair coupling, and along the turn of a set of symbols the energy is the straight line in $\cos\varphi$ between the Ising energies of the word and of the word with that set reversed. | Proved in Lean | BR, `word_equilibrium`, `word_path` | As C-01. | That the grid's prepared fields are equilibria; they are not, because of the shoulders. | Symbols |
| C-03 | For any symmetric pair coupling and any two words, at least one of the two is no strict energy minimum: the energy never rises on the path that turns it into the other. | Proved in Lean | BR, `not_both_isolated`; path leaves the rotation orbit: `rotate_changes_relative_phase` | As C-01. | That recall at a fixed time fails. A state on a flat line can still decode correctly. | Symbols |
| C-04 | A word with strictly higher Ising energy than another word has falling energy from the first partial turn toward it. | Proved in Lean | BR, `higher_word_descends`, `descends_monotonically` | As C-01. | That the flow goes to that particular word. | Symbols |
| C-05 | A pair coupling that returns two words exactly gives them equal energy and joins them by a path of constant energy. | Proved in Lean | BR, `ising_of_fixed`, `fixed_words_flat` | As C-01. | Anything about a specific decorrelating implementation; the hypothesis is only that the coupling returns each word. | Symbols |
| C-06 | Under the present pair memory on the sixteen centres, the sum of squared overlaps is 592, 592, 304, 400 on the original set, 544, 544, 288, 288 on the second and 552, 552, 344, 280 on the third, so the complementary pair has strictly the lowest Ising energy on all three. | Exact calculation | BR, `#guard` block | A different count from the three `words.txt` files. | Anything about the 112 other sites. | Sixteen symbols |
| C-08 | For two words and any state, the two matches satisfy $I_\sigma+I_\tau\le 1+q^2$, where $q$ is the overlap of the words. | Proved in Lean | MW, `two_word_bound`, `match_bound` | A build failure. | A bound for words that are not at $\pm1$, or for fields with shoulders. | Symbols |
| C-09 | With episodes weighted by $\exp(\beta\cdot\text{match})$: if the explicit number $N(x_0)$ is below $N(1)$, every state whose match with a stored word lies in $[x_0,1)$ has strictly higher energy than that word; and a state with match 1 has the word's pair cosines. | Proved in Lean | MW, `well`, `well_energy`, `full_power_is_word` | A build failure, or a library for which $N(x_0)<N(1)$ fails for every $x_0<1$ (then the theorem says nothing there). | That the hypothesis holds for a given library and $\beta$; see C-11. That a trajectory converges to the word. | Symbols |
| C-10 | A path along which the energy never rises, started above match $x_0$ with `partition` above $N(x_0)$, keeps its match above $x_0$. | Proved in Lean, conditional | MW, `trapped` | A build failure. | That the retrieval law's trajectories have non-rising energy; that is assumed (`hmono`) and rests on a pencil calculation. | Symbols |
| C-07 | Scouting figures S-1 to S-5 of L4. | Simulation outside Lean, exploratory | `scripts/scouting/*.c`, commands in L4 | A rerun that differs. | Not reproduced in Lean; not to be quoted as results. | 128-site grid |
| C-11 | On the 128-site grid, with episodes weighted by match at sharpness 100 and gain 1, one run decodes 16, 16 and 16 of 16 cues and holds 4, 4 and 4 clean words on the three development sets, at both step sizes; the present design at the same gain decodes 7, 5 and 5. Full table in L8. | Simulation, development figures, tuned on these sets | `scripts/experiments/match-weighted-recall.lean`; `docs/experiments/memory-solution/<set>/<arm>/steps-<n>/`; commands in L8 | A rerun whose bytes differ from the archive, or a scorer count that differs. | Anything about unseen words, other word counts or lengths, or stability at later times. The settings were chosen on these three sets. | 128-site grid |
| C-12 | At sharpness 0 the executable reproduces the archived present-design predictions byte for byte in fourteen cases (L8, MR-01). | Exact comparison of files | `diff` of the archive directories named in L8 | Any differing byte. | That the two programs agree to rounding in the phases; only decoded symbols are compared. | 128-site grid |
| C-13 | A static update on sixteen symbols under the same match-weighted field, and nearest-word lookup, give the same 48 answers as the run. The Hopfield network on the present pair memory gives 9, 12 and 10. | Exact calculation | `--static` mode; `first-trained-recall.lean --visible-lookup`; `pair-memory-reference.lean --roster`; archived as `static-10.8`, `static-1000`, `nearest-word` | A differing count. | Agreement beyond these 48 cues. No exhaustive enumeration of the candidate was run. | Sixteen symbols |
| C-14 | The hypothesis of C-09 holds for every stored word of the three sets at symbol sharpness 5, 10, 20 and 40, with the well edges in L8. Trapping (C-10) covers at most two flips, and never two flips with two omissions. | Floating-point calculation | `--well` mode, command in L8 | A different printed table. | It is no proof: the sums are evaluated in floating point on a grid of thousandths. | Sixteen symbols |
| C-15 | With the sites that carry no bit centre removed, the same arm decodes 2, 4 and 0. Weak structural coupling is tolerated and nowhere improves the count. | Simulation | Arms `sharpness-100-gain-1-centres` and `structural-*` in the archive | A rerun that differs. | Why. The explanation offered in L4 (a wrong bit starts on an equilibrium when the shoulders are absent) is a conjecture. | 128-site grid |
| C-16 | The candidate's energy has the log-sum-exp form of the modern Hopfield network; its ancestors are the dense associative memories. | Read in a source | L9 | The sections named in L9 not saying so. | That any result of those papers transfers to phase oscillators. | — |
| C-17 | The retrieval law of the candidate never raises its energy (it is a gradient flow of $\log Z$). | Conjecture (pencil calculation, not in Lean) | L7, MW-05 | A trajectory along which `partition` decreases beyond integration error. | — | Symbols and grid |
| C-18 | Holding each training word on its own smooth background texture, with storage and retrieval unchanged, does not improve recall. | Simulation outside Lean, exploratory | S-5 in L4 | A rerun that differs. | That no texture or carrier can work; one family was tried. | 128-site grid |


## Internal reviews

### BR: block-rotation identity (`scripts/experiments/block-rotation-energy.lean`)

**Reviewed 2026-12-13 against `36004e7`, before the file was written.** The assistant, acting as internal reviewer. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

**Bounded contract.** A finite set of phase oscillators with a real symmetric coupling $C$, energy $E(\theta)=-\tfrac12\sum_{ij}C_{ij}\cos(\theta_i-\theta_j)$ and velocity $v_i=\sum_jC_{ij}\sin(\theta_j-\theta_i)$. The file proves an identity for $E$ along the rigid rotation of a subset, its consequences at an equilibrium, and their specialisation to words written as $\pm90°$. It concerns abstract symbols only. It makes no statement about trajectories, the 128-site grid, shoulders, the readout time, or any coupling that is not first-harmonic with zero lag.

- **BR-01, symmetry is used once and must be visible.** The cosine part of the identity holds for any $C$. Symmetry is needed only to identify the sine coefficient with the net torque on the block. State it as a hypothesis of exactly the theorems that use it. *Closed by* the hypothesis `hC : ∀ i j, C i j = C j i` on those theorems only.
- **BR-02, "equilibrium" must be the simulator's notion.** Define velocity as the simulator does with structure off, up to the positive factor $g/N$, and define equilibrium as every velocity being zero. *Closed by* `velocity` and the hypothesis `h0 : ∀ i, velocity C θ i = 0`.
- **BR-03, do not overstate "not a minimum".** From $E(\varphi)=E(0)$ for all $\varphi$ one gets "not a strict minimum", and from $E(\pi)<E(0)$ one gets "not a minimum". Neither says where a trajectory goes. State the conclusions as inequalities on $E$ along the path, and prove separately that the path changes a relative phase, so that it is no global rotation. *Closed by* `no_barrier`, `flat_line`, `never_rises` and `rotate_changes_relative_phase`.
- **BR-04, words.** A word is a function into $\{1,-1\}$ with phase $\tfrac{\pi}{2}\sigma_i$. Prove that it is an equilibrium for every $C$, that its energy is the Ising energy, and that the half-turn of $S$ gives the energy of the word flipped on $S$. Do not assume anything about how $C$ was learned. *Closed by* `word_equilibrium`, `energy_word`, `energy_half_turn_word`.
- **BR-05, the statement "at most one".** The claim must be a disjunction for two arbitrary distinct words: for at least one of them the energy never rises along the path to the other. It must not be stated for the grid. A word and its mirror image differ on every symbol; whether that path is a global rotation depends on whether a reference symbol is included, so say so in the note. *Closed by* `not_both_isolated` and the note's wording.
- **BR-06, the decorrelating memory.** Any $C$ that returns two words exactly gives them the same Ising energy. Prove that, so that the flat line between them is a theorem and no numerical observation. *Closed by* `ising_of_fixed` and `fixed_words_flat`.
- **BR-07, development sets.** The link to the three sets is an exact integer calculation on the sixteen centres with the present pair memory, checked with `#guard`. Label it a calculation. Hard-code the twelve words and say that they duplicate the three `words.txt` files. *Closed by* the `#guard` block and this label.
- **BR-08, smallest exact case.** Include a two-oscillator instance where everything can be checked by hand. *Closed by* the `example` at the end of the file.

**Post-implementation check, 2026-12-13.** `lake lean scripts/experiments/block-rotation-energy.lean -- -DwarningAsError=true` exits 0 with no output. The file contains no unproved gap. Its closing `run_cmd` collects the dependencies of the nineteen named theorems and fails the build if any lies outside `propext`, `Classical.choice` and `Quot.sound`; it passed. The word filter of the Lean workflow finds nothing in the file. One slip was caught by the compiler and is recorded for honesty: the first draft of the `#guard` block held placeholder scores typed before they were computed, the build rejected them, and they were replaced by values computed separately (592, 592, 304, 400; 544, 544, 288, 288; 552, 552, 344, 280), which the build then confirmed. Statement against sentence: `not_both_isolated` says that for at least one of two words the energy along the rotation toward the other never exceeds its starting value. It does not say that a trajectory follows that path, and it is silent on the grid.


### MW: well of the match-weighted energy (`scripts/experiments/match-weighted-well.lean`)

**Reviewed 2026-12-13 against `fa76cd7`, before the file was written.** The assistant, acting as internal reviewer. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

**Bounded contract.** Abstract symbols again, $n$ of them, and a finite family of stored episodes, each a word in $\{1,-1\}^n$. For a state $\theta$ the match with a word $\sigma$ is $I_\sigma(\theta)=\big[(\sum_i\sigma_i\cos\theta_i)^2+(\sum_i\sigma_i\sin\theta_i)^2\big]/n^2$. The quantity studied is $Z(\theta)=\sum_\mu\exp(\beta I_\mu(\theta))$ with $\beta>0$; the energy is $-\tfrac1\beta\log Z$, so a larger $Z$ is a lower energy. The file proves a bound that ties the matches of two words together, a region around a stored word in which that word alone has the largest $Z$, and a statement that a path of non-increasing energy cannot leave that region. It follows no trajectory of the retrieval law and makes no statement about the grid, the shoulders or the readout time.

- **MW-01, the match must be the stored statistic.** Prove that $n^2I_\sigma(\theta)=\sum_{ij}\sigma_i\sigma_j\cos(\theta_i-\theta_j)$, which is the ADR-123 statistic of a held word at $\pm90°$ applied to the current state. *Closed by* `power_eq_pairs`.
- **MW-02, a word and its mirror image are one episode pattern.** Their matches are equal at every state, so neither can be told from the other by this energy. The well theorem must take the set of episodes that equal the target or its mirror image as an explicit argument and must not pretend they compete. *Closed by* the argument `same` with hypothesis `hsame`, and by `power_neg`.
- **MW-03, the hypothesis must be checkable and satisfiable.** The condition is one explicit inequality between two finite sums of exponentials, $N(x_0)<N(1)$. Show in the note, by a Lean calculation, values of $\beta$ and $x_0$ for which it holds on each development set, so that the theorem is not vacuous. *Closed by* the `--well` mode of the executable in L8 and the table there.
- **MW-04, strict minimum means what.** The conclusion is: every state whose match with the target is at least $x_0$ and below 1 has strictly smaller $Z$ than the stored word. States with match exactly 1 must be characterised separately as the word up to a common rotation. *Closed by* `well` and `full_match_is_word`.
- **MW-05, trapping is conditional.** The statement about paths assumes that $Z$ does not decrease along the path. That the retrieval law has this property is a pencil calculation (it is a gradient flow of $\log Z$) and is not proved in the file. Say so in the theorem's comment, in the ledger and in the note. *Closed by* the hypothesis `hmono` and that wording.
- **MW-06, no claim about the benchmark damage.** Two flips and two omissions leave a match of about 0.39 to 0.41. The bound used here cannot certify a region that large when two stored words overlap by a half. Report the damage that is certified and say that the benchmark damage rests on simulation. *Closed by* the table in L8 and the findings.
- **MW-07, known result.** The energy is the log-sum-exp energy of the modern Hopfield network with a quadratic match. Do not present the well as new mathematics about that energy in general; present it as the statement the mission asks for, in this setting. *Closed by* the wording of the findings and by opening the source before citing it.

**Post-implementation check, 2026-12-13.** `lake lean scripts/experiments/match-weighted-well.lean -- -DwarningAsError=true` exits 0 with no output. The first build failed on one rewriting step in `full_power_is_word` and on two unused-variable warnings; the closing dependency audit reported the unfinished proof, which shows that the audit works. After the fix the audit of the fifteen named theorems passes with only `propext`, `Classical.choice` and `Quot.sound`. The word filter finds nothing. Statement against sentence: `well` compares `partition` at a state with `partition` at the stored word, under the single numeric hypothesis `hN`; it does not say the hypothesis holds for any particular library, which is the job of the calculation in L8. `trapped` assumes `hmono` and continuity of the match along the path. MW-03 and MW-06 stay open until L8.

### MR: grid executable for match-weighted episodes (`scripts/experiments/match-weighted-recall.lean`)

**Reviewed 2026-12-13 against `c27fe8c`, before the file was written.** The assistant, acting as internal reviewer. The review is internal and role-separated. No outside reviewer checked it, and independent Gate 1 remains open. [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md)

**Bounded contract.** A standalone executable on the 128-site grid. It prepares fields, decodes and steps exactly as the project simulator does (same encoder, same midpoint step, same readout at $t=40$ against the origin with the same dead band). It keeps the four held episode statistics apart and weights episode $\mu$ by $p_\mu\propto\exp(\beta J_\mu)$, $J_\mu=z^\dagger m^\mu z/N^2$, $\sum_\mu p_\mu=1$. The runs are exploratory development runs on the three development sets. The executable does not touch the project simulator.

- **MR-01, the control.** At $\beta=0$ the weights are all ¼ and the law must be the present design. Require the executable to reproduce archived present-design predictions symbol for symbol before any other figure is trusted, and list which archives were replayed. *Closed by* the replay table in L8.
- **MR-02, strength and time.** A new memory must not win by being stronger or by running longer. The weights sum to one at every instant, the gain and the readout time are those of the control at the same gain, and gain times step is the archived value. Check the weight sum and the $\beta=0$ velocity against a direct pairwise sum in `--check`. *Closed by* the controls.
- **MR-03, leakage.** The retrieval function receives the visible symbols only. The run mode reads a visible-cue file exported by the project scorer, never the schedule. Targets and corruption labels enter only when the project scorer counts. *Closed by* the command lines in L8.
- **MR-04, two step sizes.** Every arm runs at the primary step (80 times the gain per time unit) and at half that step. Report disagreement cue by cue if any. *Closed by* the tables in L8.
- **MR-05, arms are named before running and all are reported.** Scouting already looked at many settings (L4). The Lean arms are fixed here: sharpness 0 and 100 at gains ¼, 1 and 4 on all sites; sharpness 100 at gain 1 on the sixteen centres only; sharpness 60 and 200 at gain 1 as a sensitivity pair; and, if time allows, sharpness 100 at gain 1 with structural strength 0.05 at zero lag. The headline arm is sharpness 100 at gain 1, chosen from scouting on these same three sets, so it is a tuned development figure and no test. *Closed by* reporting every arm run and naming any arm not run.
- **MR-05a, amendment made after the file compiled and before any roster arm was run.** Compiled to native code the executable is about 35 times faster than under the interpreter and gives the same bytes on the one arm compared (sharpness 0, gain ¼, 20 steps, original set). All arms are therefore run from the native build, and the structural arms are widened to four: strength 0.05 at gain 1 and strength 0.25 at gain 4, each at zero lag and at the recovered lag. Scouting entry S-4 had already shown the likely outcome of these arms, so they are replications in Lean and no predictions.
- **MR-06, what the dynamics add.** Provide a static counterpart on sixteen symbols: repeated sign updates under the same match-weighted field, started from the cue. Compare cue by cue with the run. *Closed by* the `--static` mode and its table.
- **MR-07, the theorem's hypothesis.** Provide a `--well` mode that evaluates $N(x_0)$ and $N(1)$ of the Lean theorem for each stored word of a word file and reports the smallest certified $x_0$ and which damage classes the trapping statement covers. It uses floating point and is a calculation. *Closed by* the table in L8.
- **MR-08, cost of CI.** Add only the `--check` line to the CI script. Roster runs stay out of CI.

**Post-implementation check, 2026-12-13.** `lake lean scripts/experiments/match-weighted-recall.lean -- -DwarningAsError=true` exits 0 and `--check` passes under the interpreter. The first builds failed on a variable named with a reserved word, a missing default instance and three nested-action spellings; all were compile errors and no result predates their fix. MR-01 is closed by the fourteen byte-identical replays of L8. MR-02 is closed by the controls. MR-03: the run mode's inputs are a words file and a visible-cue file exported by the project scorer; the schedule is read only by the scorer. MR-04: no arm differs between its two step sizes. MR-05 and MR-05a: all thirteen named arms were run on all three sets and all are reported in L8; none was dropped. MR-06 and MR-07 are closed by the tables of L8. MR-08: one `--check` line was added to `scripts/check-lean-experiments.sh`. A weakness the check does not remove: the executable repeats the simulator's encoder and readout by copying them, so a shared misreading would not be caught, though the byte-identical replays make a copying slip unlikely.

## Owner questions

Both questions are for the owner. Neither is answered here.

### Question 1. What should happen to the candidate memory?

In plain words: the new memory recalls all four words on the three practice sets, where the present design recalls two. It does so by keeping each stored word apart and letting the best match take over. That is close to looking the word up, and plain lookup gets the same 48 answers.

1. **Keep it as a yardstick, not as the design (recommended).** *For:* it is honest about what the method is; every later idea gets a working oscillator reference that reaches the lookup ceiling; no accepted decision changes. *Against:* the recall milestone stays open for the real design.
2. **Confirm it once on the reserved fifth word set, then keep it as a yardstick.** *For:* shows whether 48 of 48 survives unseen words. *Against:* spends the reserved set on a method the review is likely to place as lookup in disguise.
3. **Adopt it as the design.** *For:* the practice-set milestone is met. *Against:* it replaces the equal-weight merged memory, the matched comparator no longer starts from the same stored information, and the vision statement excludes a database with a different retrieval mechanism. [Equal weights](../decisions/ADR-124.md) · [Comparator](../decisions/ADR-133.md)
4. **Drop it.** *For:* nothing to maintain. *Against:* loses a reproducible reference and the theorems' test bed.

Ranked by fit with the vision, then feasibility, then accuracy. Lean evidence: the counts are rows C-11 and C-13, reproduced by the commands in L8; the placement rests on C-13 and on the definition of the method.

### Question 2. Which fixed rule should give way first in the search for a memory that the field itself carries?

In plain words: Lean now shows that with one merged pair memory and the present pull between oscillators, no two words can both be firm resting states (C-03). So one of the fixed choices has to change before the field can hold four words firmly. Which one should be tried first?

1. **Let the merged memory also record, for each pair of sites, whether they are in line or opposed without saying which (recommended).** This is the squared alignment that was option B when the pair statistic was chosen. *For:* it stays one merged memory learned in the same way; it gives each bit two firm positions relative to the background, which is the known way to create ridges between words. *Against:* on its own it is the published second-harmonic remedy; and with the present storage one word is still not held on two of the three sets, so it would also need a better pair memory. [Pair statistic](../decisions/ADR-123.md)
2. **Let the memory keep the direction of each phase difference.** This was option C. *For:* it is the most wave-like choice, and a word and its mirror image stop being confused. *Against:* a larger change that also touches the zero-lag decision; on paper, a word and its mirror image tie exactly when the background carries a full wave. [Learned lag](../decisions/ADR-129.md)
3. **Change nothing, and judge only by the readout at the fixed time.** *For:* no decision changes; this is what the storage branches measure. *Against:* by C-03 and C-05 the stored words are then not held in place, so a correct readout depends on when it is taken.

**What Lean did and did not check.** Lean checked the reason something must change (C-01 to C-05). Whether option 1 or option 2 would then recall four words was checked neither in Lean nor in simulation. The ranking is judgement, and is offered as such.

## Objections a hostile reviewer should raise

The first list is this note's own view of its weakest points. The second answers each test of the fixed review rules. [Review rules on main](https://github.com/VORSAR/pwfa/blob/main/docs/verification/memory-solution-review-rules.md)

**Strongest objections to the candidate**

1. **Is this a Hopfield network, or another known memory, in oscillator form?** Yes. It is the modern Hopfield energy with a quadratic match, and in the sharp limit it follows the best-matching stored episode, which is nearest-word lookup. Its static form and plain lookup give the same 48 answers (C-13). It is reported as that.
2. **Does the wave field do anything?** The wave coupling does nothing useful: it is off in the headline arm, tolerated when weak, and never raises a count. The sites that carry no bit do matter: without them the count falls to 2, 4 and 0. The reason offered is modest and unproved: on the centres alone a wrong bit starts exactly on an equilibrium, and the shoulders push it off. Whether any small disturbance would serve as well was not tested.
3. **Is the memory learned by the system or computed outside it?** Each episode's statistic is the accepted statistic of a held word, formed from that word alone. Nothing is computed from all words at once. But the candidate keeps four statistics apart and reads each one during retrieval, which is the ground for placing it as lookup in disguise.
4. **Is the success explained by more time, more strength, or these particular words?** Time and strength: the weights sum to one and the gain and readout time equal the control's; at the same gain the present design gets 7, 5 and 5. But gain matters too: at the recovered gain of ¼ the candidate gets 1, 1 and 1, so it needs the same fourfold gain as every earlier branch. These words: the sharpness and gain were chosen from a scouting sweep on these same three sets, every set has one complementary pair, and nothing was run on unseen words or on other sizes.
5. **The theorem and the result are about different systems.** The theorems concern abstract symbols. The 16 of 16 is measured on the grid, where prepared fields have shoulders and are not exact equilibria. No link between the two is proved.
6. **The theorem does not reach the benchmark's damage.** Trapping certifies at most two flips and assumes the energy never rises along a run, which is argued on paper only (C-17).
7. **The run adds nothing.** A static update of the same memory gives the same answers at a tiny fraction of the cost.
8. **The impossibility result may be read too widely.** C-03 says no two words are both isolated minima on symbols. It does not say a pair memory cannot decode correctly at $t=40$, and it does not cover the grid.
9. **Two negative results are only "not found to work".** The texture idea was tried in one family. The wave coupling was tried at three strengths and two lags.

**Answers to the tests of the review rules**

| Test | Answer |
|---|---|
| T-01 rebuild | The three new Lean files compile locally with warnings as errors. The two proof files end with an audit that fails the build on any dependency beyond the three standard ones. The Lean workflow was dispatched by hand on `babdcb1`, the last commit that changed a Lean file or script; its run ID and result are in "Resume here". Later commits change this note only. |
| T-02 statement against sentence | Each ledger row names its theorem; the post-implementation checks say what `not_both_isolated`, `well` and `trapped` do and do not state. `trapped` carries an assumed hypothesis, flagged in three places. |
| T-03 which system | Stated per ledger row. Theorems: symbols. Runs: grid. No proved link. |
| T-04 rerun | Commands are in L4 (scouting) and L8 (Lean). The project simulator was not edited, so its controls are untouched. Sharpness 0 replays fourteen archived present-design files byte for byte. No arm differs between step sizes. |
| T-05 leakage | The fourth and fifth word sets were never opened, listed or searched. Lean runs read visible cues exported by the project scorer. The C scouts read the schedule in the same process, build the cue, and pass only the cue to retrieval. Every setting tried is in L4 and L8, including a discarded buggy run and the failed texture idea. |
| T-06 sources | L9 lists what was opened for each source. Three are abstract only. |
| T-07 simpler explanations | Removing the ingredient (sharpness 0) at the same gain gives 7, 5, 5. Strength and time are matched by construction. The readout is unchanged. "These words" is not excluded. |
| T-08 negative results | Scope of each is in the table of Findings 5. One is a theorem with a narrow scope; two are only "not found to work". |
| M-01 what the dynamics contribute | Nothing on these cues: time zero gives 0 of 16, and the static update gives the same 16 of 16 as the run. |
| M-02 known methods | Same answers as nearest-word lookup on all 48 cues; the mathematics is the modern Hopfield energy with a quadratic match. Hopfield on the present pair memory: 9, 12, 10. |
| M-03 the wave field | Coupling off: 16, 16, 16. On, weak: 15 or 16. Non-bit sites removed: 2, 4, 0. |
| M-04 where the memory comes from | Formed by the system, one held word at a time; kept as four statistics. |
| M-05 lookup in disguise | Retrieval reads each episode's own statistic. This note's own answer is yes. |
| M-06 advantage | None over nearest-word lookup, and five points over it are ruled out on these sets. Above the Hopfield comparator on development cues, at four times the stored numbers (four site-by-site statistics instead of one) and the same number of integration steps, 3,200 per cue at gain 1. |
| M-07 scope | Four words of sixteen bits on three development sets. No claim about capacity, other sizes or unseen words. |
