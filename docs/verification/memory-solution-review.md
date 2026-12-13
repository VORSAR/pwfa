# Adversarial review of the memory-solution workstream

**Status:** in progress. Internal, role-separated review. It is not independent Gate 1 and no outside reviewer checked the work. [Review rules](https://github.com/VORSAR/pwfa/blob/main/docs/verification/memory-solution-review-rules.md) · [Review policy](../decisions/ADR-109.md) · [Reviewer identity](../decisions/ADR-132.md) · [Vision statement](../vision/vision-statement.md)

- **Reviewer:** the assistant, acting as internal reviewer.
- **Date:** 2026-12-13.
- **Revision reviewed:** branch `research/memory-solution` pinned at `43c7586096ea5d2c1a0be6932e8e7f18a511d0c8`. Later commits on that branch, if any, are outside this review.
- **Review branch:** `review/memory-solution`, created at the pinned revision. The only files this review adds are this page and the files under `docs/verification/memory-solution-review/`.
- **Material reviewed:** [charter](../research/memory-solution-mission.md) · [log, ledger and findings](../research/memory-solution.md) · [block-rotation file](../../scripts/experiments/block-rotation-energy.lean) · [well file](../../scripts/experiments/match-weighted-well.lean) · [grid executable](../../scripts/experiments/match-weighted-recall.lean)

## Resume here

Kept current so that a later session can continue.

- Done: setup, reading of the vision statement, review rules, contribution guide, ADR-100, ADR-109, ADR-132, ADR-133 and the Lean review skill. `lake build` completed at the pinned revision.
- Done: step 1 of T-02. The three Lean files were read before the note and each statement is paraphrased below.
- Done, results not yet written up below: the note and ledger were read. T-01: `bash scripts/check-lean-experiments.sh` exits 0 for all 24 files; every theorem of the two proof files depends only on the three standard foundations; CI run `49133202794` ran on `babdcb1` and run `49133731255` on the pinned revision, both successful. T-04: all 160 archived run files regenerate byte for byte from a fresh private build; the six static files and three nearest-word files regenerate; the scorer recount matches the table of L8; the well table matches. T-05: no path of the fourth or fifth word set appears in the branch history or scripts. T-06: the four sources were reopened.
- Running when this was written: the project simulator on the present design, the headline arm on 600 sampled cues per set and on ten fresh reviewer word sets, the scouting reruns.
- Results in hand that the write-up must carry, in case this session stops here:
  1. With the 80 sites that carry no bit removed and the 48 bit-carrying sites kept (reviewer's patch, site set `bits`), the headline arm still decodes 16, 16 and 16 of 16 and holds all clean words. With the 32 shoulder sites removed and the 80 no-bit sites kept (`no-shoulders`) it decodes 2, 4 and 0, the same as the workstream's centres arm. The note's sentence "The sites that carry no bit matter to the run" is therefore wrong; the shoulders, which carry a bit, are what matters.
  2. On all 43,680 corruptions of each set the workstream's static update at sharpness 10.8 returns, on every cue where it is unique, the stored word or mirror image with the largest absolute overlap on the visible positions (41,634, 43,140 and 42,510 cues). It is exact on 42,516, 43,500 and 43,170 cues; the project's nearest-word row is exact on 41,958, 43,320 and 42,780. It returns a mirror image that was never stored on 150, 0 and 30 cues.
  3. For a word and its mirror image the path of `not_both_isolated` is a common rotation, and such a pair can both be strict minima up to rotation (`memory-solution-review/mirror-words.lean`). "No two words" needs "unless they are mirror images".
  4. The Krotov and Hopfield abstract does not contain the statement the note attributes to it. Lemma 2.1 of Taylor's paper, one page after the pages the note read, is the known necessary condition that C-01 implies.
  5. The scouting source for textures has a second texture family and a mode without background rows that the note does not report.
- Not yet done: the write-up of T-01 to T-08 and M-01 to M-07, the verdict.
- Next: write the results into the sections below, then the verdict.

## T-02, step 1: what the Lean files say, written before the note was opened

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

## Findings

To be filled as the tests proceed.

## Not checked

To be filled as the tests proceed.
