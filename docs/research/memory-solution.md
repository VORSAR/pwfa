# Solving the memory problem: findings and log

**Status:** research log in progress, started 2026-12-13 on the branch `research/memory-solution`. Nothing here is adopted as the design, and nothing here is independently reviewed. [Mission statement](memory-solution-mission.md) · [Vision statement](../vision/vision-statement.md)

This page holds the working log, the claims ledger, the internal reviews required before each Lean file, and the findings note.

## Resume here

**Last updated:** 2026-12-13, session 2, entry L7.

**Done**

- Branch `research/memory-solution` checked out with upstream set; shared Lean cache linked (the `.lake` symlink is local and must never be committed).
- Mission statement and vision statement read in full.

**In progress**

- `scripts/experiments/match-weighted-recall.lean`: review MR written, file being written. If it is absent from the branch, it did not yet compile.

**Done so far, in order:** required reading (L1, L3); pencil lead (L2); scouting in C (L4); placement recorded (L5); block-rotation identity proved (L6, C-01 to C-06); well of the match-weighted energy proved (L7, C-08 to C-10). Both Lean files compile clean locally. CI has not been run yet.

**Next three steps**

1. Review, then write `scripts/experiments/match-weighted-recall.lean`: a Lean executable with a `--check` mode, a `--well` mode that evaluates $N(x_0)$ and $N(1)$ on a word file (closes MW-03 and MW-06), and a run mode that writes predictions on the grid for a given sharpness, gain, step count and site set. Sharpness 0 must replay the archived present-design predictions symbol for symbol.
2. Run it on the three development sets at two step sizes, archive predictions under `docs/experiments/memory-solution/`, recount with the project scorer, and add the `--check` line to `scripts/check-lean-experiments.sh`.
3. Open the sources for the modern Hopfield energy and the dense associative memory before citing them; write the findings, the owner questions and the objections; dispatch CI and record the run.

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

**S-1, replay of the present design.** With sharpness 0 the scout is the present design. Exact words on the original, second and third sets: gain ¼ gives 0, 0, 0; gain 1 gives 7, 5, 5; gain 4 gives 8, 8, 8, with 2 of 4 clean words held on each set. These agree with the figures on main.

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

All 12 clean words were held in every cell. The two step sizes agreed in every cell except the one marked. Earlier coarse runs at $\beta=30$ gave 12, 8, 10 at gain 1 and 13, 9, 10 at gain 4 on the three sets.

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

## Owner questions

None yet.

## Objections a hostile reviewer should raise

To be written with the candidate, if one is found.
